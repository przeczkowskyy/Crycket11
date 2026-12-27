# -*- coding: utf-8 -*-
"""Tusz filmu anime: pociągnięcia pędzla, linie skupienia i prędkości, raster mangowy, klatki uderzenia, papier, góry z rozwodnionego tuszu, chlapnięcia i błyski. Używa tego nakladki.py; próbnik: PYTHONUTF8=1 python -B swiat/film_anime/nakladki_tusz.py <wynik.png>
Każda funkcja jest powtarzalna (losowość z ziarna); rzeczy rysowane od nowa co dwie klatki dostają ziarno z numeru klatki // 2."""
import math
import cv2
import numpy as np
from nakladki_pismo import BIEL, CZERW, H, PAPIER, TUSZ, W, pam, szum


# ------------------------------------------------------------------ pędzel
def krzywa(pkt, krok=1.5):  # punkty (x, y, szerokość) → gęsta krzywa Catmulla-Roma
    p = np.float64(pkt); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); w = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]; n = max(2, int(np.hypot(*(c - b)[:2]) / krok)); t = np.linspace(0, 1, n, endpoint=False)[:, None]
        w.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    w.append(p[-2:-1]); return np.vstack(w)


@pam
def pociagniecie(pkt, ziarno=0, sucho=0.5, poczatek=0.5, koniec=0.25, postrzep=0.05, S=2):
    """Pociągnięcie pędzla. pkt: krotka (x, y, szerokość); sucho: 0 mokry, 1 suchy koniec z prześwitami; poczatek, koniec: jak długie są zaokrąglenie na starcie i strzępy na końcu (w szerokościach)
    → maska (uint8), postęp (0–255: kiedy pędzel tu dotarł), lewy górny róg"""
    c = krzywa(pkt, 0.8 / S); xy = c[:, :2]; w = np.maximum(c[:, 2], 0.5); d = np.gradient(xy, axis=0); d /= np.hypot(*d.T)[:, None] + 1e-9; nor = np.stack([-d[:, 1], d[:, 0]], 1)
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(xy, axis=0).T))]); L = s[-1]; wm = w.max(); nu = int(wm * S * 1.25) + 3; u = np.linspace(-1, 1, nu); n = len(xy)
    # włosie: szum długi wzdłuż, krótki w poprzek
    r = np.random.default_rng(ziarno)
    def pas(dl, sz, z):
        q = np.random.default_rng(ziarno * 101 + z).standard_normal((max(4, int(wm / sz) + 3), max(4, int(L / dl) + 4))).astype(np.float32); return cv2.resize(q, (n, nu), interpolation=cv2.INTER_CUBIC)
    wl = 0.55 * pas(wm * 3.2, 5.0, 1) + 0.45 * pas(wm * 1.5, 2.2, 2) + 0.35 * pas(wm * 6, 14.0, 3)
    t = (s / L).astype(np.float32)[None]; uu = np.abs(u).astype(np.float32)[:, None]
    prog = 2.3 - sucho * (0.6 + 2.6 * t ** 1.4) - 0.5 * sucho * uu ** 3
    a = np.clip((prog - wl) * 2.2, 0, 1)
    a *= np.clip((1 - uu - postrzep * (0.6 + np.abs(cv2.resize(r.standard_normal((2, max(6, int(L / (wm * 0.10)) + 4))).astype(np.float32), (n, nu), interpolation=cv2.INTER_LINEAR)))) * wm * S * 0.25, 0, 1)
    pocz = poczatek * wm * (1 - np.sqrt(np.clip(1 - u ** 2, 0, 1))) * 0.9 + 0.10 * wm * cv2.resize(r.random((nu // 4 + 2, 1)).astype(np.float32), (1, nu), interpolation=cv2.INTER_LINEAR)[:, 0]
    kon = koniec * wm * (1.6 * cv2.resize(r.random((nu // 3 + 2, 1)).astype(np.float32), (1, nu), interpolation=cv2.INTER_LINEAR)[:, 0] + 0.9 * u ** 2)
    ss = s.astype(np.float32)[None]; a *= np.clip((ss - pocz[:, None]) * S * 0.6, 0, 1) * np.clip((L - kon[:, None] - ss) * S * 0.4, 0, 1)
    X = xy[:, 0][None] + nor[:, 0][None] * u[:, None] * w[None] / 2; Y = xy[:, 1][None] + nor[:, 1][None] * u[:, None] * w[None] / 2
    x0, y0 = int(np.floor(X.min())) - 2, int(np.floor(Y.min())) - 2; q, h = int((X.max() - x0 + 3) * S), int((Y.max() - y0 + 3) * S)
    i = (np.round((Y - y0) * S).astype(np.int64) * q + np.round((X - x0) * S).astype(np.int64)).ravel(); m = q * h
    il = np.bincount(i, minlength=m); A = np.bincount(i, a.ravel(), m); T = np.bincount(i, np.broadcast_to(t, a.shape).ravel(), m); j = np.maximum(il, 1)
    A, T, M = (A / j).reshape(h, q).astype(np.float32), (T / j).reshape(h, q).astype(np.float32), (il > 0).reshape(h, q).astype(np.uint8)
    dz = cv2.morphologyEx(M, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)) & ~M & 1  # dziury po zewnętrznej stronie łuku
    if dz.any():
        k = np.ones((3, 3), np.float32); il = np.maximum(cv2.filter2D(M.astype(np.float32), -1, k), 1); A = np.where(dz, cv2.filter2D(A, -1, k) / il, A); T = np.where(dz, cv2.filter2D(T, -1, k) / il, T)
    T = np.where(M | dz, T, 0); wy = (q // S, h // S)
    return (np.clip(cv2.resize(A, wy, interpolation=cv2.INTER_AREA), 0, 1) * 255 + 0.5).astype(np.uint8), (np.clip(cv2.resize(T, wy, interpolation=cv2.INTER_AREA), 0, 1) * 255).astype(np.uint8), x0, y0


def odslon(m, T, t, miekko=10):  # ile z pociągnięcia już widać: t od 0 do 1
    if t >= 1:
        return m
    return cv2.multiply(m, np.clip((t * (255 + miekko) - T.astype(np.float32)) * (255 / miekko), 0, 255).astype(np.uint8), scale=1 / 255)


def na_kadr(m, x, y, h=H, w=W):  # maska z lewym górnym rogiem (x, y) → maska całego kadru
    A = np.zeros((h, w), np.uint8); a, b, c, d = max(0, x), max(0, y), min(w, x + m.shape[1]), min(h, y + m.shape[0])
    if a < c and b < d:
        A[b:d, a:c] = m[b - y:d - y, a - x:c - x]
    return A


# ------------------------------------------------------------------ linie
def _wielokaty(A, w, v=255):
    cv2.fillPoly(A, [np.round(np.float64(q) * 16).astype(np.int32) for q in w], v, cv2.LINE_AA, 4)


def skupienie(ziarno, cx, cy, rx, ry, ile=150, grub=0.020, chaos=0.35, od=0.0, do=2 * math.pi, h=H, w=W, wiazki=26):
    """Linie skupienia (集中線): kliny od brzegów kadru do owalu (rx, ry) wokół (cx, cy); rysowane w wiązkach, każda innej grubości i długości → maska"""
    r = np.random.default_rng(ziarno); R = math.hypot(max(cx, w - cx), max(cy, h - cy)) * 1.08; A = np.zeros((h, w), np.uint8); q = []
    sr = r.uniform(od, do, wiazki); wi = r.integers(0, wiazki, ile)
    for i in range(ile):
        a = sr[wi[i]] + r.normal() * 0.085 if r.random() < 0.72 else r.uniform(od, do)
        g = grub * (0.25 + 1.6 * r.random() ** 2.2); c, s = math.cos(a), math.sin(a)
        k = 1 / math.hypot(c / rx, s / ry) * (1 + chaos * (r.random() ** 1.5 * 1.3 - 0.12)); m = k + (R - k) * r.uniform(0.35, 0.6); z = r.normal() * g * 0.22
        n = lambda ro, b: (cx + math.cos(b) * ro, cy + math.sin(b) * ro)
        q.append([n(k, a), n(m, a + g * 0.30 + z), n(R, a + g * 0.5), n(R, a - g * 0.5), n(m, a - g * 0.26 + z)])
    _wielokaty(A, q); return A


def pedowe(ziarno, kat, ile=60, dl=(500, 1500), gr=(2, 16), pas=None, faza=0.0, h=H, w=W, wiazki=14, luk=0.0):
    """Linie prędkości: wrzeciona równoległe do kąta (stopnie, 0 = w prawo, dodatni w górę); pas: (od, do) odległości od środka kadru w poprzek ruchu, faza: przesunięcie wzdłuż w pikselach, luk: wygięcie → maska"""
    r = np.random.default_rng(ziarno); a = math.radians(kat); d, n = np.array([math.cos(a), -math.sin(a)]), np.array([math.sin(a), math.cos(a)]); P0 = np.array([w / 2, h / 2])
    R = (abs(d[0]) * w + abs(d[1]) * h) / 2; Q = (abs(n[0]) * w + abs(n[1]) * h) / 2; p0, p1 = pas or (-Q, Q); A = np.zeros((h, w), np.uint8); q = []
    sr = r.uniform(p0, p1, wiazki); wi = r.integers(0, wiazki, ile)
    for i in range(ile):
        v = sr[wi[i]] + r.normal() * (p1 - p0) * 0.022 if r.random() < 0.7 else r.uniform(p0, p1)
        L = r.uniform(*dl); g = gr[0] + (gr[1] - gr[0]) * r.random() ** 2.4; o = (r.uniform(-R - L / 2, R + L / 2) + faza + R + L) % (2 * R + 2 * L) - R - L
        c = P0 + n * v + d * o; sz = r.uniform(0.15, 0.85)
        t = np.linspace(-0.5, 0.5, 7); pr = np.minimum((t + 0.5) / max(sz, 0.05), (0.5 - t) / max(1 - sz, 0.05)).clip(0, 1) ** 0.8 * g / 2 * (1 + 0.25 * r.normal(size=7))
        s = c + d * (t * L)[:, None] + n * (luk * L * (t ** 2 - 0.25))[:, None]
        q.append(np.vstack([s + n * pr[:, None], (s - n * pr[:, None])[::-1]]))
    _wielokaty(A, q); return A


# ------------------------------------------------------------------ raster
@pam
def pole_kropek(okres, kat):  # ukośna siatka kropek: 0 w środku kropki, 255 najdalej
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); a = math.radians(kat); u, v = (x * math.cos(a) + y * math.sin(a)) * math.pi / okres, (y * math.cos(a) - x * math.sin(a)) * math.pi / okres
    return ((1 - (np.cos(2 * u) + np.cos(2 * v)) * 0.25 - 0.5) * 255).astype(np.uint8)


def raster(ob, prog=0.34, moc=1.0, okres=11, kat=27, kolor=TUSZ, za=None, kryje=0.8, krzywa=1.0):
    """Kropki w cieniach obrazu: im ciemniej (poniżej „prog” jasności), tym większe; za: tych miejsc nie ruszać"""
    m = cv2.resize(cv2.cvtColor(ob, cv2.COLOR_RGB2GRAY), (W // 4, H // 4), interpolation=cv2.INTER_AREA); m = cv2.GaussianBlur(m, (0, 0), 2.2).astype(np.float32) / 255
    c = np.clip((prog - m) / prog, 0, 1) ** krzywa * moc
    c = cv2.resize((c * 190).astype(np.uint8), (W, H), interpolation=cv2.INTER_LINEAR)
    k = cv2.convertScaleAbs(cv2.subtract(c, pole_kropek(okres, kat)), alpha=okres * 0.75)
    k = cv2.bitwise_and(k, cv2.threshold(c, 3, 255, cv2.THRESH_BINARY)[1])
    from nakladki_pismo import barwa
    barwa(ob, k, kolor, kryje, za)


def kropki(c, okres=14, kat=27):  # maska pokrycia 0–255 → maska z kropek (raster o zadanym przejściu)
    return cv2.convertScaleAbs(cv2.subtract(cv2.convertScaleAbs(c, alpha=0.75), pole_kropek(okres, kat)[:c.shape[0], :c.shape[1]]), alpha=okres * 0.8)


# ------------------------------------------------------------------ papier, chlapnięcia, góry
@pam
def papier(barwa=PAPIER, moc=1.0, z=3):  # włókna i chmurki na papierze czerpanym
    r = np.random.default_rng(z); g = 5 * szum(H, W, 260, z) + 3.2 * szum(H, W, 34, z + 1) + 2.0 * r.standard_normal((H, W)).astype(np.float32)
    w = np.zeros((H, W), np.uint8)
    for _ in range(420):
        x, y, a, L = r.uniform(0, W), r.uniform(0, H), r.uniform(0, math.pi), r.uniform(14, 70); k = r.normal() * 0.9
        t = np.linspace(-0.5, 0.5, 8); q = np.stack([x + np.cos(a + k * t) * t * L, y + np.sin(a + k * t) * t * L], 1); cv2.polylines(w, [np.round(q * 16).astype(np.int32)], False, int(r.integers(60, 170)), 1, cv2.LINE_AA, 4)
    g -= w.astype(np.float32) * 0.045
    return np.clip(np.float32(barwa) + g[..., None] * moc * np.float32([1, 1.02, 1.10]), 0, 255).astype(np.uint8)


@pam
def chlapniecie(ziarno, rozm, ile=70, kier=None, rozrzut=0.5, grube=0.055):  # krople tuszu lecące od środka → maska kwadratowa o boku 2 × rozm
    r = np.random.default_rng(ziarno); S = 2; R = rozm * S; A = np.zeros((2 * R, 2 * R), np.uint8)
    for i in range(ile):
        a = r.uniform(0, 2 * math.pi) if kier is None else math.radians(-kier) + r.normal() * rozrzut
        d = R * (0.12 + 0.84 * r.random() ** 0.8); g = R * grube * r.random() ** 3 * (1.25 - d / R) + 1.6; e = 1 + 2.6 * r.random() * d / R
        cv2.ellipse(A, (int((R + math.cos(a) * d) * 16), int((R + math.sin(a) * d) * 16)), (int(g * e * 16), int(g * 16)), math.degrees(a), 0, 360, 255, -1, cv2.LINE_AA, 4)
    from nakladki_pismo import postrzep
    return cv2.resize(postrzep(A, R * 0.012, R * 0.08, 1.2, ziarno), (2 * rozm, 2 * rozm), interpolation=cv2.INTER_AREA)


@pam
def gora_tuszem(ziarno, szczyty, dol, ostro=1.0, gleb=520):
    """Pasmo gór malowane rozwodnionym tuszem: szczyty [(x, y) …] to grzbiet, dol: gdzie znika we mgle → maska krycia całego kadru (ciemny, suchy grzbiet, jaśniejące zbocze)"""
    p = np.float32(szczyty); x = np.arange(W, dtype=np.float32); g = np.interp(x, p[:, 0], p[:, 1])
    r = np.random.default_rng(ziarno)
    for o, a in ((90, 16), (34, 8), (11, 3.4), (4, 1.5)):  # poszarpany grzbiet
        n = r.standard_normal(int(W / o) + 4); g += ostro * a * np.interp(x / o, np.arange(len(n)), n)
    y = np.arange(H, dtype=np.float32)[:, None]; d = y - g[None]
    zb = szum(H, W, 60, ziarno + 1) * 0.5 + szum(H, W, 17, ziarno + 2) * 0.32
    sm = cv2.resize(np.random.default_rng(ziarno + 3).standard_normal((H // 90, W // 5)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC)  # smugi pędzla w dół zbocza
    sz = float(p[p[:, 1].argmin(), 0]); X = np.arange(W, dtype=np.float32)[None]; po = np.tanh((X - sz) / 90) * 0.42; M = cv2.remap(sm, (X - po * np.clip(d, 0, None)).astype(np.float32), np.broadcast_to(y, (H, W)).astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    k = np.exp(-np.clip(d, 0, None) / (gleb * 0.22)) * 0.85 + np.exp(-np.clip(d, 0, None) / gleb) * 0.42
    k *= np.clip(0.95 + 0.42 * zb + 0.40 * M * np.clip(d / 90, 0, 1), 0.05, 1.5); k *= np.clip(d + 0.5, 0, 1) * np.clip((dol - y) / (gleb * 0.55), 0, 1)
    return (np.clip(k, 0, 1) * 255).astype(np.uint8)


def gwiazdka(rx, ry=None, wciecie=0.05, S=3):  # czteroramienny błysk: dwa wrzeciona i jasny środek; wciecie: grubość ramion jako część długości → maska
    ry = ry or rx; w, h = int(2 * rx * S) + 6, int(2 * ry * S) + 6; A = np.zeros((h, w), np.uint8); cx, cy = w / 2, h / 2; t = np.linspace(-1, 1, 41); p = np.abs(1 - np.abs(t)) ** 1.7; g = min(rx, ry) * wciecie * 2.2 * S + S
    for d, (ux, uy) in ((rx, (1, 0)), (ry, (0, 1))):
        o = np.stack([cx + ux * t * d * S, cy + uy * t * d * S], 1); n = np.float64([uy, ux]) * g; _wielokaty(A, [np.vstack([o + n * p[:, None], (o - n * p[:, None])[::-1]])])
    cv2.circle(A, (int(cx), int(cy)), max(1, int(g * 1.55)), 255, -1, cv2.LINE_AA); return cv2.resize(A, (w // S, h // S), interpolation=cv2.INTER_AREA)


# ------------------------------------------------------------------ klatka uderzenia
def _tony(ob, post, z, prosto=5):  # uproszczona jasność i progi osobno w postaciach i w tle, żeby twarz zawsze była czytelna
    g = cv2.cvtColor(cv2.resize(ob, (W // 2, H // 2), interpolation=cv2.INTER_AREA), cv2.COLOR_RGB2GRAY)
    g = cv2.medianBlur(g, prosto); g = cv2.bilateralFilter(g, 9, 34, 7).astype(np.float32)
    wn = None if post is None else cv2.resize(post, (W // 2, H // 2), interpolation=cv2.INTER_AREA) > 128
    if wn is not None and not wn.sum() > 400: wn = None
    if wn is not None:  # jasność postaci rozlana poza jej brzeg: falujący próg nie zostawia na nim przerywanej kreski
        w = wn.astype(np.float32); g = np.where(wn, g, cv2.GaussianBlur(g * w, (0, 0), 4) / (cv2.GaussianBlur(w, (0, 0), 4) + 1e-3))
    v = (g[wn] if wn is not None else g[::2, ::2]).ravel(); h = np.convolve(np.bincount(np.clip(v, 0, 255).astype(np.uint8), minlength=256), (0.25, 0.5, 0.25), "same") / len(v)

    def q(k):  # próg przy k-tym percentylu, ale w najbliższej dolinie jasności: nigdy w środku gładkiej plamy
        p = np.percentile(v[::5], k); t = np.arange(max(2, round(p) - 10), min(253, round(p) + 10) + 1); return float(t[np.argmin(h[t] + 0.0005 * np.abs(t - p))])
    return g, q


def _prog(g, od, do=None):  # miejsca jaśniejsze niż „od” (i nie jaśniejsze niż „do”) → maska wielkości kadru: gładki brzeg, żadnych szarości
    m = cv2.medianBlur((g > od if do is None else (g > od) & (g <= do)).astype(np.uint8) * 255, 5)
    if do is not None: m = cv2.morphologyEx(m, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9)))  # bez wąskich pasków na styku jasnego z ciemnym
    return np.clip((cv2.resize(cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.3), (W, H), interpolation=cv2.INTER_CUBIC) / 255 - 0.5) * 2.8 + 0.5, 0, 1)


def uderzenie(ob, post, kreska, wariant, cx, cy, ziarno, akcent=CZERW, rx=300, ry=460, ile=190, jasne=62, tlo=None, fx=None):
    """Kadr zamieniony na rysunek tuszem. wariant: „bialy” (tusz na papierze), „ciemny” (biała kreska na granacie), „barwny” (czarna sylwetka na barwie akcentu); (cx, cy): skąd biją linie"""
    if post is not None and fx is not None: post = cv2.max(post, fx)
    g, q = _tony(ob, post, ziarno); h2, w2 = g.shape
    x, y = np.meshgrid(np.arange(w2, dtype=np.float32), np.arange(h2, dtype=np.float32)); n = 2.2
    g = cv2.remap(g, x + n * szum(h2, w2, 13, ziarno), y + n * szum(h2, w2, 13, ziarno + 1), cv2.INTER_LINEAR)
    P1 = q(jasne); osw, blask = _prog(g, P1), _prog(g, q(min(97, jasne + 22)))  # osw: oświetlona część postaci, blask: najjaśniejsze miejsca
    M = np.ones((H, W), np.float32) if post is None else post.astype(np.float32) / 255
    kr = np.zeros((H, W), np.float32) if kreska is None else kreska.astype(np.float32) / 255
    L = skupienie(ziarno, cx, cy, rx, ry, ile, 0.034, 0.5).astype(np.float32) / 255 * (1 - M)
    f = ob.astype(np.int16); ak = ((f[..., 0] > 95) & (f[..., 1] * 100 < f[..., 0] * 42) & (f[..., 2] * 100 < f[..., 0] * 62)).astype(np.uint8) * 255  # czerwień szalika i oczu zostaje barwą
    ak = cv2.GaussianBlur(cv2.medianBlur(ak, 5), (0, 0), 1.2).astype(np.float32) / 255
    if fx is not None: ak = np.maximum(ak, fx.astype(np.float32) / 255 * (osw - 0.75 * blask))
    kropa = (pole_kropek(12, 27).astype(np.float32) / 255 < 0.42).astype(np.float32); pol = _prog(g, min(q(jasne - 26), P1 - 1), P1) * cv2.GaussianBlur(kropa, (0, 0), 0.8)
    t, b, a = np.float32(TUSZ), np.float32(BIEL), np.float32(akcent); m3 = lambda A, B, k: A * (1 - k[..., None]) + B * k[..., None]
    if wariant == "bialy":
        c = m3(np.full((H, W, 3), b if tlo is None else tlo, np.float32), t, L); p = m3(np.broadcast_to(t, (H, W, 3)), b, np.maximum(osw, 0.9 * pol)); p = m3(p, a, ak * np.maximum(osw, 0.0) ** 0.5); p = m3(p, t, kr); c = m3(c, p, M)
    elif wariant == "ciemny":
        c = m3(np.full((H, W, 3), t if tlo is None else tlo, np.float32), b, L); p = m3(np.broadcast_to(t, (H, W, 3)), b, blask); p = m3(p, a, ak); p = m3(p, b, kr * (1 - blask)); c = m3(c, p, M)
        if kreska is None and post is not None: c = m3(c, b, cv2.morphologyEx(post, cv2.MORPH_GRADIENT, np.ones((5, 5), np.uint8)).astype(np.float32) / 255)
    else:
        c = m3(np.full((H, W, 3), a if tlo is None else tlo, np.float32), t, L); p = m3(np.broadcast_to(t, (H, W, 3)), b, blask); p = m3(p, a, np.maximum(ak, pol)); c = m3(c, p, M)
    return np.clip(c + 0.5, 0, 255).astype(np.uint8)


if __name__ == "__main__":
    import sys
    from nakladki_pismo import barwa
    A = papier().copy()
    barwa(A, gora_tuszem(4, ((0, 760), (260, 560), (420, 330), (560, 150), (700, 380), (860, 520), (1080, 700)), 1100), TUSZ, 0.8)
    for i, (p, s, b) in enumerate(((((90, 1300, 60), (400, 1210, 90), (700, 1320, 84), (1000, 1180, 60)), 0.5, CZERW), (((120, 1500, 40), (520, 1470, 60), (980, 1530, 30)), 0.9, TUSZ), (((150, 1700, 100), (350, 1640, 120), (800, 1760, 110)), 0.25, TUSZ))):
        m, T, x, y = pociagniecie(p, i + 1, s); barwa(A, na_kadr(odslon(m, T, 1.0), x, y), b)
    B = np.full((H, W, 3), (60, 80, 150), np.uint8); barwa(B, skupienie(1, 540, 800, 330, 480), TUSZ); barwa(B, pedowe(3, 12, pas=(300, 900)), BIEL)
    c = chlapniecie(5, 300); barwa(B[500:1100, 200:800], c, CZERW); g = gwiazdka(200, 260); barwa(B[900:900 + g.shape[0], 500:500 + g.shape[1]], g, BIEL)
    cv2.imwrite(sys.argv[1], cv2.cvtColor(np.hstack([A, B]), cv2.COLOR_RGB2BGR))
