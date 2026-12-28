# -*- coding: utf-8 -*-
"""Z dwóch obrazów Blendera (numer ścianki, światło) robi rysunek z pikseli w stylu MIX: w każdym pikselu jedna barwa z sześciotonowej rampy materiału,
jasny brzeg u góry i z lewej, ciemna kreska tam, gdzie jedna rzecz zasłania drugą, na końcu ciemny obrys. Bez wygładzania i mieszania barw.
rysunek(plik.npz, …) → tablica H × W × 4."""
import os
import numpy as np
from PIL import Image
from bryly import RAMPY, rampa_z

N = (24, 8, 48)  # obrys, jak w narzedzia/mix/ui.py
LSW = np.array([-.45, .72, .53]) / np.linalg.norm([-.45, .72, .53])
METAL = ("zloto", "zloto_c", "stal", "stal_c")
WAGA = {"zloto_l": 1.25}  # drobne, ważne rzeczy wygrywają piksel łatwiej


def _bloki(a, k):
    h, w = a.shape[0] // k, a.shape[1] // k
    return a.reshape(h, k, w, k, *a.shape[2:]).swapaxes(1, 2).reshape(h, w, k * k, *a.shape[2:])


def sasiad(a, dy, dx, brak):
    w = np.full_like(a, brak)
    h, s = a.shape[:2]
    w[max(0, -dy):h - max(0, dy), max(0, -dx):s - max(0, dx)] = a[max(0, dy):h - max(0, -dy), max(0, dx):s - max(0, -dx)]
    return w  # w[y, x] = a[y + dy, x + dx]


def rysunek(plik, prog=.5, obrys=True, kontur=2.0, brzeg=1.0, progi=None, polysk=1.0, jasnosc=1.0, czysc=True, spoina=None, spoina_mat=None, waga=None, tony=None, ciemne_kontury=True, kulisto=None, zwroc=False):
    """kontur: od jakiej różnicy głębi (w pikselach) rzecz z tyłu dostaje ciemną kreskę (0: nigdy); brzeg: siła jasnego brzegu;
    spoina: (szer, wys) cegiełki w jednostkach sceny, spoina_mat: tylko na tych rampach; tony: {rampa: stały ton albo (najjaśniejszy, najciemniejszy)};
    kulisto: (środek x, y, promień, siła) w pikselach rysunku: dokłada światło gładkiej kuli, bo bryła z klocków ma same płaskie ścianki"""
    z = np.load(plik)
    n0 = plik[:-4]
    im = np.asarray(Image.open(n0 + "_nr.png").convert("RGBA")).astype(np.int64)
    nr = im[..., 0] + im[..., 1] * 256 + im[..., 2] * 65536 - 1
    nr[im[..., 3] < 128] = -1
    k, W, H, sk = int(z["k"]), int(z["W"]), int(z["H"]), float(z["skala"])
    nr[nr >= len(z["mat"])] = -1
    sw = np.asarray(Image.open(n0 + "_sw.png").convert("RGBA")).astype(np.float32)
    sw = np.where(sw[..., 3] > 8, sw[..., 1] / 255 * jasnosc, 0)
    mats = [str(q) for q in z["mats"]]
    ram = np.array([RAMPY[q] if q in RAMPY else rampa_z(q) for q in mats], float)
    F_mat, F_cz, F_n, F_s, F_sw = z["mat"], z["cz"], z["n"], z["srodki"], z["swieci"]
    # punkt sceny w środku próbki, głębia z równania płaszczyzny
    ys, xs = np.mgrid[0:H * k, 0:W * k].astype(np.float32)
    X, Y = float(z["x0"]) + (xs + .5) / k * sk, float(z["y0"]) - (ys + .5) / k * sk
    q = np.maximum(nr, 0)
    nn, sr = F_n[q], F_s[q]
    nz = np.where(np.abs(nn[..., 2]) < .05, .05 * np.sign(nn[..., 2] + 1e-9), nn[..., 2])
    Z = sr[..., 2] - (nn[..., 0] * (X - sr[..., 0]) + nn[..., 1] * (Y - sr[..., 1])) / nz
    # ton próbki: 0 najjaśniejszy … 5 najciemniejszy
    p = progi or (([0, .13, .30, .47, .66, .86, 1.05], [5, 4.5, 3.6, 2.8, 2.0, 1.0, .4]))
    t = np.interp(sw, *p)
    metal = np.isin(F_mat, [i for i, m in enumerate(mats) if m in METAL])[q]
    if polysk:  # metal odbija światło pasem, który wędruje po ściance razem z obrotem
        w = np.stack([X - sr[..., 0], Y - sr[..., 1]], -1) / (max(W, H) * sk) * .9
        m = nn + np.concatenate([w, np.zeros(w.shape[:2] + (1,), np.float32)], -1)
        m /= np.linalg.norm(m, axis=-1, keepdims=True)
        o = 2 * m[..., 2:3] * m - np.array([0, 0, 1], np.float32)
        s = (o @ LSW.astype(np.float32))
        t = np.where(metal, t * .68 + .35 - polysk * np.interp(s, [.55, .8, .93, 1], [0, .4, 1.1, 1.6]) + polysk * np.interp(s, [-1, -.35, .1], [.45, .3, 0]), t)
    ow = ~np.isin(F_mat, [i for i, m in enumerate(mats) if m in RAMPY])[q]  # barwy modeli gry mają już swoje cienie: światło działa na nie słabiej
    t = np.where(ow, 2 + np.clip((t - 1.7) * .62, -1, 2.2), t)
    t = np.where(F_sw[q], np.where(ow, 2, 1 + .9 * (1 - nn[..., 1]) - .5), t)
    for m, v in (tony or {}).items():
        if m in mats:
            g = F_mat[q] == mats.index(m)
            t = np.where(g, np.clip(t, *(v if isinstance(v, tuple) else (v, v))), t)
    # piksel: najczęstsza para (część, materiał), ton uśredniony tylko z jej próbek
    kod = np.where(nr >= 0, F_cz[q].astype(np.int64) * len(mats) + F_mat[q], -1)
    B = _bloki(kod, k)
    wg = np.ones(len(mats) + 1)
    for m, v in {**WAGA, **(waga or {})}.items():
        if m in mats:
            wg[mats.index(m)] = v
    por = np.sort(B, -1)
    idx = np.arange(por.shape[-1])
    pocz = np.maximum.accumulate(np.where(np.concatenate([np.ones(por.shape[:2] + (1,), bool), por[..., 1:] != por[..., :-1]], -1), idx, 0), -1)
    ile = (idx - pocz + 1) * np.where(por >= 0, wg[np.where(por >= 0, por % len(mats), 0)], 0)
    kto = np.take_along_axis(por, ile.argmax(-1)[..., None], -1)[..., 0]
    pelny = ((B >= 0).mean(-1) >= prog) & (kto >= 0)
    M = B == kto[..., None]
    suma = np.maximum(M.sum(-1), 1)
    ton = (_bloki(t, k) * M).sum(-1) / suma
    gl = (_bloki(Z.astype(np.float32), k) * M).sum(-1) / suma / sk
    gl[~pelny] = -1e6
    mat, cz = np.where(pelny, kto % len(mats), 0), np.where(pelny, kto // len(mats), -1)
    ow = np.array([m not in RAMPY for m in mats])[mat]
    neon = (_bloki(F_sw[q] & (nr >= 0), k) & M).any(-1)
    if spoina:  # cegiełki: ciemniejsza kreska tam, gdzie zmienia się numer cegły
        A = z["uvA"][q]
        u = A[..., 0, 0] * X + A[..., 0, 1] * Y + A[..., 0, 2]
        v = A[..., 1, 0] * X + A[..., 1, 1] * Y + A[..., 1, 2]
        sr_ = k // 2
        u, v = u[sr_::k, sr_::k], v[sr_::k, sr_::k]
        rz = np.floor(v / spoina[1] + 1e-3)
        ko = np.floor(u / spoina[0] + (rz % 2) * .5 + 1e-3)
        ma = (np.abs(A).sum((-1, -2)) > 0)[sr_::k, sr_::k] & pelny & ~neon
        if spoina_mat:
            ma &= np.isin(mat, [i for i, m in enumerate(mats) if m in spoina_mat])
        for a in (rz, ko):
            b = sasiad(a, 1 if a is rz else 0, 0 if a is rz else 1, 1e9)
            ton = np.where(ma & (sasiad(cz, 1 if a is rz else 0, 0 if a is rz else 1, -1) == cz) & (a != b) & (np.abs(b) < 1e8), ton + .8, ton)
    if kulisto:
        cx, cy, R_, sila = kulisto
        yy, xx = np.mgrid[0:H, 0:W]
        nx, ny = (xx + .5 - cx) / R_, (cy - yy - .5) / R_
        ton = ton + sila * np.interp(nx * LSW[0] + ny * LSW[1] + np.sqrt(np.clip(1 - nx ** 2 - ny ** 2, 0, 1)) * LSW[2], [-.5, -.1, .25, .55, .8, .95], [.7, 1.0, .6, .1, -.5, -1.6])
    # jasny brzeg u góry i z lewej, ciemny u dołu i z prawej; ciemna kreska za rzeczą, która zasłania
    kr = np.zeros(ton.shape)
    if brzeg:
        for dy, dx, w in ((-1, 0, -.9), (0, -1, -.45), (1, 0, .6), (0, 1, .45)):
            s_cz, s_gl = sasiad(cz, dy, dx, -1), sasiad(gl, dy, dx, -1e6)
            kr += np.where(pelny & (s_cz != cz) & (gl - s_gl > 1.2), w * brzeg, 0)
    ton = np.where(neon, ton + np.clip(kr, -.6, .3), ton + np.where(ow, kr * .6, kr))
    kon = np.zeros(ton.shape, bool)
    if kontur:
        for dy, dx in ((-1, 0), (0, -1), (1, 0), (0, 1)):
            s_cz, s_gl = sasiad(cz, dy, dx, -1), sasiad(gl, dy, dx, -1e6)
            kon |= pelny & (s_cz != cz) & (s_cz >= 0) & (s_gl - gl > kontur)
    c = np.clip(np.floor(ton * (2 if not czysc else 1) + .5) / (2 if not czysc else 1), 0, 5)
    if czysc:  # samotny piksel, którego trzech sąsiadów ma jeden ton, przyjmuje ich ton
        for _ in range(2):
            S_ = np.stack([np.where((sasiad(cz, a, b, -2) == cz) & (sasiad(mat, a, b, -1) == mat), sasiad(c, a, b, -1), -1) for a, b in ((-1, 0), (1, 0), (0, -1), (0, 1))], -1)
            for i in range(4):
                g = (S_ == S_[..., i:i + 1]).sum(-1)
                c = np.where((S_[..., i] >= 0) & (g >= 3) & (S_[..., i] != c), S_[..., i], c)
    i0 = np.floor(c).astype(int)
    i1 = np.minimum(i0 + 1, 5)
    R = ram[mat, i0] + (ram[mat, i1] - ram[mat, i0]) * (c - i0)[..., None]
    if kontur and ciemne_kontury:
        R = np.where(kon[..., None], ram[mat, 5] * .55 + np.array(N) * .45, R)
    o = np.zeros((H, W, 4), np.uint8)
    o[pelny] = np.concatenate([np.clip(R[pelny] + .5, 0, 255), np.full((pelny.sum(), 1), 255)], 1).astype(np.uint8)
    if obrys:
        o = obrysuj(o)
    return (o, dict(cz=cz, gl=gl, mat=mat, mats=mats)) if zwroc else o


def obrysuj(o, barwa=N):
    """ciemny obrys o grubości jednego piksela, płótno zostaje tej samej wielkości"""
    a = o[..., 3] > 0
    s = np.zeros_like(a)
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        s |= sasiad(a, dy, dx, False)
    w = o.copy()
    w[s & ~a] = (*barwa, 255)
    return w


def bryla(plik):
    """gładki obraz bryły w pełnej rozdzielczości, do ustawiania póz i kadrów"""
    z = np.load(plik)
    im = np.asarray(Image.open(plik[:-4] + "_nr.png").convert("RGBA")).astype(np.int64)
    nr = im[..., 0] + im[..., 1] * 256 + im[..., 2] * 65536 - 1
    sw = np.asarray(Image.open(plik[:-4] + "_sw.png").convert("RGB")).astype(float)[..., 1] / 255
    kol = np.array([(RAMPY[q] if q in RAMPY else rampa_z(q))[2] for q in map(str, z["mats"])], float)[z["mat"][np.clip(nr, 0, len(z["mat"]) - 1)]]
    o = np.clip(kol * (.35 + 1.0 * sw)[..., None], 0, 255)
    o[nr < 0] = (74, 60, 120)
    return Image.fromarray(o.astype(np.uint8))


def powieksz(o, k, tlo=None):
    im = Image.fromarray(o).resize((o.shape[1] * k, o.shape[0] * k), 0)
    if tlo is None:
        return im
    t = Image.new("RGBA", im.size, tlo + (255,))
    t.alpha_composite(im)
    return t


def plansza(lista, plik, k=4, kol=6, tla=((62, 26, 120), (36, 26, 78))):
    """[(nazwa, rysunek)] → arkusz do obejrzenia"""
    from PIL import ImageDraw
    w, h = max(o.shape[1] for _, o in lista) * k + 12, max(o.shape[0] for _, o in lista) * k + 24
    t = Image.new("RGB", (w * min(kol, len(lista)), h * -(-len(lista) // kol)), (20, 12, 40))
    for i, (n, o) in enumerate(lista):
        x, y = i % kol * w, i // kol * h
        q = powieksz(o, k)
        t.paste(tla[(i + i // kol) % len(tla)], (x, y, x + w, y + h))
        t.paste(q, (x + (w - q.width) // 2, y + 6), q)
        ImageDraw.Draw(t).text((x + 6, y + h - 14), n, fill=(255, 255, 255))
    t.save(plik)
