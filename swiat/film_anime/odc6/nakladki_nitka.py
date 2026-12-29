# -*- coding: utf-8 -*-
"""Odcinek 6: czerwona nitka i czerwona wstęga, wspólny motyw całej grafiki (okrzyk RED THREAD, plansza tytułu, karty części, karta końcowa, okładka).
nitki(lista) – skręcona włóczka wzdłuż dowolnych krzywych, z jedną wspólną obwódką z tuszu; strzepy() – krzywe przerwanego końca, do tej samej listy.
wstega(pkt) – szerokie pociągnięcie pędzla z planszy odcinka 1, ale żywe: smugi włosia trzymają się wstęgi, gdy ta faluje, napina się i pęka.
Sam plik niczego nie rejestruje. Krzywe: [(x, y)] albo [(x, y, grubość)], w pikselach kadru; duszki jak w ../nakladki_pismo.py."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import CCZERW, CZERW, H, TUSZ, W, pam, wklej
JASNA = (255, 126, 118)  # światło na włóczce


def _pole(pkt, R, S, od=0.0, do=None):
    """Krzywa → piksele w zasięgu R: (yy, xx), droga wzdłuż krzywej, przesunięcie od niej (dx, dy) i ze znakiem w poprzek, trzecia liczba z punktów; wszystko w pikselach kadru. od, do: rysowany odcinek drogi"""
    c = T.krzywa([(p[0] * S, p[1] * S, p[2] if len(p) > 2 else 1.0) for p in pkt], 0.8); xy = c[:, :2]
    d = np.gradient(xy, axis=0); d /= np.hypot(*d.T)[:, None] + 1e-9; s = np.r_[0, np.cumsum(np.hypot(*np.diff(xy, axis=0).T))]; L = s[-1] / S; m = int(R * S) + 3
    q = (s >= od * S) & (s <= (L if do is None else do) * S) & (xy[:, 0] > -m) & (xy[:, 0] < W * S + m) & (xy[:, 1] > -m) & (xy[:, 1] < H * S + m)
    if q.sum() < 2: return None
    xy, d, s, g = xy[q], d[q], s[q], c[q, 2]; x0, y0 = ((np.floor(xy.min(0)).astype(int) - m) // S) * S; w, h = ((np.ceil(xy.max(0)).astype(int) + m - (x0, y0)) // S + 1) * S
    Z = np.full((h, w), 255, np.uint8); i = np.round(xy - (x0, y0)).astype(int); Z[i[:, 1], i[:, 0]] = 0
    D, N = cv2.distanceTransformWithLabels(Z, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); nr = np.zeros(int(N.max()) + 1, np.int64); nr[N[i[:, 1], i[:, 0]]] = np.arange(len(xy))
    yy, xx = np.nonzero(D < m - 1); j = nr[N[yy, xx]]; dx, dy = (xx + x0 - xy[j, 0]) / S, (yy + y0 - xy[j, 1]) / S
    return yy, xx, s[j] / S + dx * d[j, 0] + dy * d[j, 1], dx, dy, dy * d[j, 0] - dx * d[j, 1], g[j], (h, w), x0 // S, y0 // S, L


def nitki(lista, ob=5.0, S=2, barwy=(CCZERW, CZERW, JASNA), brzeg=TUSZ, jasny=0.0):
    """lista: [dict(pkt=…, gr=grubość, od=, do=, faza=)] → duszek i jego lewy górny róg. Wspólna obwódka pod wszystkim; jasny: grubość dodatkowej jasnej obwódki na zewnątrz"""
    pola = []
    for q in lista:
        p = _pole(q["pkt"], q["gr"] * 0.5 * max([a[2] for a in q["pkt"] if len(a) > 2] or [1]) + q.get("ob", ob) + jasny + 1, S, q.get("od", 0.0), q.get("do"))
        if p: pola.append((q, p))
    if not pola: return None, 0, 0
    x0, y0 = min(p[8] for _, p in pola), min(p[9] for _, p in pola); w, h = max(p[8] * S + p[7][1] for _, p in pola) - x0 * S, max(p[9] * S + p[7][0] for _, p in pola) - y0 * S
    O, J, C, A = np.zeros((h, w), np.float32), np.zeros((h, w), np.float32), np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32); c0, c1, c2 = np.float32(barwy)
    for q, (yy, xx, s, dx, dy, u, g, _, a, b, _) in pola:
        yy, xx = yy + (b - y0) * S, xx + (a - x0) * S; gr = q["gr"]; r = np.maximum(gr / 2 * g, 0.6); d = np.hypot(dx, dy); t = u / r
        o = q.get("ob", ob); O[yy, xx] = np.maximum(O[yy, xx], np.clip((r + o - d) * S + 0.5, 0, 1).astype(np.float32))
        if jasny: J[yy, xx] = np.maximum(J[yy, xx], np.clip((r + o + jasny - d) * S + 0.5, 0, 1).astype(np.float32))
        k = (s + q.get("faza", 0.0)) / (1.05 * gr) + 0.55 * t; k = np.sin(np.pi * (k - np.floor(k)))  # dwa pasma skręcone ze sobą
        j = 0.72 * k + 0.30 * (-0.5 * dx - 0.85 * dy) / r + 0.10 * np.sqrt(np.clip(1 - t * t, 0, 1)); c = c0 + (c1 - c0) * np.clip((j - 0.24) * 6, 0, 1)[:, None]; c = c + (c2 - c1) * (np.clip((j - 0.80) * 7, 0, 1) * 0.85)[:, None]
        v = np.clip((r - d) * S + 0.5, 0, 1).astype(np.float32)[:, None]; C[yy, xx] = C[yy, xx] * (1 - v) + c * v; A[yy, xx] = np.maximum(A[yy, xx], v[:, 0])
    c = np.zeros_like(C)
    if jasny: c[:] = P.BIEL
    al = np.maximum(O, J); c = c * (1 - O[..., None]) + np.float32(brzeg) * O[..., None]; c = c * al[..., None]; c = c * (1 - A[..., None]) + C; al = np.maximum(al, A)
    d = np.dstack([c, al * 255]); d = cv2.resize(d, (w // S, h // S), interpolation=cv2.INTER_AREA) if S > 1 else d
    return np.clip(d + 0.5, 0, 255).astype(np.uint8), x0, y0


def strzepy(x, y, kat, gr, z=0, ile=6, dl=3.4, rozwarcie=30, ob=3.0):  # przerwany koniec nitki: cienkie włókna w wachlarzu; kat: kierunek w stopniach (0 w prawo, dodatni w górę)
    r = np.random.default_rng(z * 13 + 7); w = []; q = math.radians(kat); cq, sq = math.cos(q), -math.sin(q)
    for i in range(ile):
        u = (i + 0.5) / ile * 2 - 1; L = gr * dl * r.uniform(0.62, 1.1); a = q + math.radians(rozwarcie * u * r.uniform(0.7, 1.15)); b = a + math.radians(26 * u + 14 * r.normal()); n = 0.30 * gr * u; x0, y0 = x - sq * n, y + cq * n; x1, y1 = x0 + cq * L * 0.26, y0 + sq * L * 0.26; x2, y2 = x1 + math.cos(a) * L * 0.40, y1 - math.sin(a) * L * 0.40
        w.append(dict(pkt=[(x0 - cq * gr * 0.5, y0 - sq * gr * 0.5, 1.1), (x1, y1, 1.0), (x2, y2, 0.8), (x2 + math.cos(b) * L * 0.42, y2 - math.sin(b) * L * 0.42, 0.35)], gr=gr * 0.27, ob=ob, faza=gr * i))
    return w


def rysuj_nitki(k, lista, kryje=1.0, dx=0.0, dy=0.0, **o):  # od razu na klatkę
    d, x, y = nitki(lista, **o)
    if d is not None: wklej(k.ob if hasattr(k, "ob") else k, d, x + dx, y + dy, kryje=kryje, trzymaj=(0, 0))


# ------------------------------------------------------------------ wstęga malowana pędzlem
@pam
def _wlosie(z):  # szum pędzla przywiązany do wstęgi: długi wzdłuż, krótki w poprzek
    def pas(a, b, q): return cv2.resize(np.random.default_rng(z * 101 + q).standard_normal((a, b)).astype(np.float32), (1024, 160), interpolation=cv2.INTER_CUBIC)
    r = np.random.default_rng(z * 101 + 9); return 0.55 * pas(22, 7, 1) + 0.45 * pas(46, 12, 2) + 0.35 * pas(9, 5, 3), np.abs(cv2.resize(r.standard_normal((2, 90)).astype(np.float32), (1024, 160), interpolation=cv2.INTER_LINEAR)), r.random(41).astype(np.float32)


def wstega(pkt, z=8, sucho=0.55, od=0.0, do=None, poczatek=0.3, koniec=0.5, S=2, kawalek=(0.0, 1.0), paski=()):
    """Pociągnięcie jak T.pociagniecie(), ale liczone od nowa dla każdej klatki: pkt [(x, y, szerokość)]. od, do: odcinek drogi w pikselach (malowanie), poczatek, koniec: jak długie strzępy (w szerokościach),
    kawalek: jaką część całego włosia zajmuje ten kawałek (połówki pękniętej wstęgi mają te same smugi co cała) → maska, lewy górny róg; paski: ((od, do) …) w ułamkach całej wstęgi, wtedy na końcu jeszcze maska pasków"""
    wm = max(p[2] for p in pkt); p = _pole(pkt, wm / 2 + 2, S, od, do)
    if p is None: return (None, 0, 0, None) if paski else (None, 0, 0)
    yy, xx, s, dx, dy, u, g, (h, w), x0, y0, L = p; t = np.clip(u / np.maximum(g / 2, 0.5), -1.2, 1.2).astype(np.float32); al = np.clip(s / L, 0, 1); al = (kawalek[0] + (kawalek[1] - kawalek[0]) * al).astype(np.float32)
    wl, br, kr = _wlosie(z); mx, my = al * 1023, (np.clip(t, -1, 1) + 1) * 79.5; n = len(mx); sz = 4096; wys = -(-n // sz)
    def probka(T_): a, b = np.zeros(wys * sz, np.float32), np.zeros(wys * sz, np.float32); a[:n] = mx; b[:n] = my; return cv2.remap(T_, a.reshape(wys, sz), b.reshape(wys, sz), cv2.INTER_LINEAR).ravel()[:n]
    uu = np.abs(t); a = np.clip((2.3 - sucho * (0.6 + 2.6 * al ** 1.4) - 0.5 * sucho * np.minimum(uu, 1) ** 3 - probka(wl)) * 2.2, 0, 1) * np.clip((1 - uu - 0.05 * (0.6 + probka(br))) * g * S * 0.25, 0, 1)
    i = (np.clip(t, -1, 1) + 1) * 20; k0, k1 = np.interp(i, np.arange(41), kr), np.interp(i, np.arange(41), kr[::-1]); a0, b0 = od, L if do is None else min(L, do)
    a *= np.clip((s - a0 - wm * poczatek * (1.2 * k0 + 0.7 * t * t)) * 0.6, 0, 1) * np.clip((b0 - s - wm * koniec * (1.6 * k1 + 0.9 * t * t)) * 0.4, 0, 1)
    def maska(v): A = np.zeros((h, w), np.float32); A[yy, xx] = v; return (np.clip(cv2.resize(A, (w // S, h // S), interpolation=cv2.INTER_AREA), 0, 1) * 255 + 0.5).astype(np.uint8)
    if not paski: return maska(a), x0, y0
    k = L * S / max(1e-6, abs(kawalek[1] - kawalek[0])); return maska(a), x0, y0, maska(a * np.max([np.clip(np.minimum(al - p0, p1 - al) * k + 0.5 + 1.5 * (probka(br) - 0.8), 0, 1) for p0, p1 in paski], 0))


# ------------------------------------------------------------------ ruch
def struna(e, sila, t=0.22, w=2.3):  # drganie napiętej nitki po szarpnięciu; e: klatki od niego
    return sila * math.exp(-t * e) * math.cos(w * e) if e >= 0 else 0.0


def zwis(a, b, luz, n=9, fala=0.0, faza=0.0):  # nitka między dwoma punktami: luz = o ile pikseli zwisa w środku; fala: poprzeczne falowanie
    (x0, y0), (x1, y1) = a, b; w = []
    for i in range(n):
        t = i / (n - 1); w.append((x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + luz * 4 * t * (1 - t) + fala * math.sin(faza + 9 * t) * 4 * t * (1 - t)))
    return w
