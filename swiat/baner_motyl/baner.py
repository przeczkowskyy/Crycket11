# -*- coding: utf-8 -*-
"""Szkic banera wymyślonego strzału BUTTERFLY EFFECT (胡蝶乱舞). Wszystko z kodu i brył w Blenderze: nic nie jest wygenerowane ani wzięte z innych banerów.
Pomysł: mały motylek siada kotkowi na pięści, a z jednego machnięcia skrzydeł rodzi się olbrzym, którego skrzydła są pyskiem wielkiego kota (czubki to uszy, plamy to oczy, piłka to nos).
1. obrazki: ten plik maluje skrzydła i buzię kotka i układa płytki; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: tło, poświata, ziarno.
PYTHONUTF8=1 python -B swiat/baner_motyl/baner.py [obrazki] [blender] [zloz]   (bez słów: wszystko) → robocze/baner_motyl/baner.png (2048 × 578) i baner_1024.png (1024 × 289, jak banery w grze)
Miary wszędzie w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import os, subprocess, sys
import cv2, numpy as np

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
WY = os.path.join(KOR, "robocze", "baner_motyl")
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
SZ, WYS, SK = 1024, 289, 2
T = WYS / 52                                      # bok płytki
CX, CY = 84 * T, 21 * T                           # środek motyla i piłki, w którym rysują go funkcje niżej
SKALA, CX2, CY2 = .74, 562, 133                   # na banerze: mniejszy i z prawej, bo lewe 385 pikseli zajmują znaki i nazwa skilla, a pysk ma być widać cały
KOL, RZ = 45, 52                                  # płytki jednego skrzydła
TLO = "072A2B"
rng = np.random.default_rng(7)
hexy = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
gladko = lambda a, b, x: (lambda u: u * u * (3 - 2 * u))(np.clip((x - a) / (b - a), 0, 1))


def rampa(t, stopnie):  # t: tablica 0–1, stopnie: [(miejsce, "RRGGBB")]
    m = np.array([s[0] for s in stopnie]); b = np.array([hexy(s[1]) for s in stopnie])
    return np.stack([np.interp(t, m, b[:, i]) for i in range(3)], -1)


def kontur(p, n=14):  # zamknięta krzywa przez punkty
    p = np.array(p, float); t = np.linspace(0, 1, n, endpoint=False)[:, None]; w = []
    for i in range(len(p)):
        a, b, c, d = p[i - 1], p[i], p[(i + 1) % len(p)], p[(i + 2) % len(p)]
        w.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.concatenate(w)


# ------------------------------------------------------------------ skrzydło: klasy i tony
PRZOD = [(2, 10), (18, 38), (56, 63), (96, 80), (130, 108), (160, 148), (180, 167), (194, 148), (203, 112), (220, 80), (234, 44), (226, 13), (190, -2), (130, -10), (70, -13), (18, -8)]
TYL = [(4, -6), (60, -15), (120, -12), (178, -7), (208, -24), (211, -56), (192, -88), (166, -106), (156, -134), (130, -138), (110, -116), (82, -119), (54, -106), (26, -76), (6, -40)]
BRZEG, KROPKA, OBWODKA, POLE, ZYLA, CZERN, ZLOTO, TECZ, BLIK, WAS, LINIA = range(1, 12)
ZIELONE = [(0, "FFFDE6"), (.13, "F6FF96"), (.28, "B4F64E"), (.44, "45DE80"), (.62, "12B488"), (.80, "0B8490"), (1, "0C5C80")]
ROZOWE = [(0, "FFF3C8"), (.15, "FFD25E"), (.32, "FF8A4A"), (.50, "F53C7E"), (.72, "B21E9A"), (1, "5A1690")]
OKO = [(0, "FFFDD0"), (.22, "FFE94A"), (.45, "FFA51E"), (.70, "FF4A3C"), (1, "D9106E")]


def barwy(kl, ton, pole):
    w = np.zeros(kl.shape + (3,), np.float32)
    for k, b in ((BRZEG, "03110F"), (KROPKA, "EFFFE4"), (OBWODKA, "FFD23F"), (ZYLA, "06453F"), (CZERN, "0A0710"), (ZLOTO, "FFE27A"), (BLIK, "FFFFFF"), (WAS, "F4FFE0"), (LINIA, "22E2A4")):
        w[kl == k] = hexy(b)
    m = kl == POLE; w[m] = rampa(ton[m], pole)
    m = kl == TECZ; w[m] = rampa(ton[m], OKO)
    return w


def skrzydlo(sk, oko=True):  # prawe skrzydło, sk pikseli na jednostkę; początek układu w środku motyla
    w, h = round(KOL * T * sk), round(RZ * T * sk)
    X, Y = np.meshgrid((np.arange(w) + .5) / sk, (RZ * T - CY) - (np.arange(h) + .5) / sk)
    kl, ton = np.zeros((h, w), np.uint8), np.zeros((h, w), np.float32)
    r = np.hypot(X, Y - 2); kat = np.degrees(np.arctan2(Y - 2, X))
    for p, zyly, znak in ((TYL, (-90, -72, -59, -46, -33, -20, -7, 4), -1), (PRZOD, (-16, -5, 5, 15, 25, 35, 45, 56, 72), 1)):
        k = kontur(p); q = np.stack([k[:, 0] * sk, (RZ * T - CY - k[:, 1]) * sk], 1)
        m = np.zeros((h + 80, w + 80), np.uint8); cv2.fillPoly(m, [np.round((q + 40) * 16).astype(np.int32)], 1, 8, 4)  # margines, żeby ucięcie dołem nie robiło obwódki
        dl = np.zeros((h + 400, w + 400), np.uint8); cv2.fillPoly(dl, [np.round((q + 200) * 16).astype(np.int32)], 1, 8, 4)
        d = cv2.distanceTransform(dl, cv2.DIST_L2, 5)[200:200 + h, 200:200 + w] / sk; w_ = m[40:40 + h, 40:40 + w] > 0
        z = np.array(zyly, float); th = kat + znak * 5 * (r / 230) ** 2
        i = np.clip(np.searchsorted(z, th), 1, len(z) - 1); a, b = z[i - 1], z[i]
        u = np.clip((th - a) / (b - a), 0, 1); bok = np.abs(2 * u - 1); do_zyly = r * np.radians(np.minimum(np.abs(th - a), np.abs(b - th)))
        daleko = gladko(40, 130, r)
        lin, gr = T * .98, T * (.35 + 1.35 * daleko) + T * 1.5 * daleko * bok ** 3
        t = np.clip(r / 232 + .10 * daleko * bok ** 2 - .07 * daleko * (1 - bok) - .05 * (znak < 0), 0, 1)
        kl[w_], ton[w_] = POLE, t[w_]
        kl[w_ & (do_zyly < T * (.52 - .16 * r / 230)) & (r > 40)] = ZYLA
        if znak < 0:  # trzy jasne żyłki dolnego skrzydła to wąsy
            for g, od, do in ((-20, 70, 196), (-33, 74, 190), (-46, 78, 168)):
                kl[w_ & (np.abs(th - g) * r * np.pi / 180 < T * .62 * (1.15 - gladko(od, do, r))) & (r > od) & (r < do)] = WAS
        kl[w_ & (d < lin + gr + T * .95) & (r > 46)] = OBWODKA
        kl[w_ & (d < lin + gr)] = BRZEG
        kl[w_ & (d < lin)] = LINIA
        dr = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(k, axis=0).T))])  # kropki w czarnym brzegu
        for s in np.arange(0, dr[-1], T * 4.3):
            j = min(np.searchsorted(dr, s), len(k) - 2); e = k[j + 1] - k[j]; e = e / (np.hypot(*e) + 1e-9); n = np.array([-e[1], e[0]]) * (1 if znak else 1)
            for zn in (1, -1):
                c = k[j] + zn * n * T * 1.85
                xi, yi = int(c[0] * sk), int((RZ * T - CY - c[1]) * sk)
                if 0 <= xi < w and 0 <= yi < h and dl[yi + 200, xi + 200] and np.hypot(*c) > 122:
                    kl[w_ & (np.hypot(X - c[0], Y - c[1]) < T * .56)] = KROPKA
        if znak < 0 and oko:  # pawie oczko na policzku
            o = np.hypot(X - 166, (Y + 62)) / T
            for g, c in ((3.9, CZERN), (3.0, ZLOTO), (2.2, TECZ), (1.0, CZERN)):
                kl[o < g] = c
            ton[(o < 2.2) & (o >= 1.0)] = .8
    if oko:  # wielkie kocie oko, zewnętrzny kącik wyżej: patrzy groźnie
        A, B = np.array((44., 15.)), np.array((178., 82.)); C, L = (A + B) / 2, np.hypot(*(B - A)) / 2; e = (B - A) / (2 * L)
        s, v = (X - C[0]) * e[0] + (Y - C[1]) * e[1], -(X - C[0]) * e[1] + (Y - C[1]) * e[0]
        mig = lambda L, g, d: (np.abs(s) < L) & (v < g * np.sqrt(np.clip(1 - (s / L) ** 2, 0, 1)) ** .9) & (v > -d * np.clip(1 - (s / L) ** 2, 0, 1) ** .75)
        kl[mig(L + 9, 33, 35)] = CZERN; w0 = mig(L, 20, 29); w1 = mig(L - 9, 14.5, 23.5); kl[w0] = ZLOTO
        P = C + e * 4 + np.array((-e[1], e[0])) * -4
        kl[w1] = TECZ; ton[w1] = np.clip(np.hypot((X - P[0]) / 46, (Y - P[1]) / 34), 0, 1)[w1]
        x, y = X - P[0] - .16 * (Y - P[1]), Y - P[1]
        kl[w1 & (np.abs(x) < 8.4 * (1 - (y / 27) ** 2))] = CZERN
        kl[np.hypot(X - P[0] + 15, Y - P[1] - 6) < 5.6] = BLIK; kl[np.hypot(X - P[0] - 15, Y - P[1] + 9) < 3.0] = BLIK
    return X, Y, r, kl, ton


# ------------------------------------------------------------------ płytki: x, y, wierzch z, bok, obrót, r, g, b, świecenie, wypustka
PLYTKI = []


def plytka(x, y, z, bok, obr, b, sw=0., wyp=1.):
    PLYTKI.append((x, y, z, bok, obr, *np.clip(b, 0, 1), sw, wyp))


WAGI = {BRZEG: 1, KROPKA: 2.2, OBWODKA: 1.15, POLE: 1, ZYLA: 1.5, CZERN: 1.05, ZLOTO: 1.25, TECZ: 1, BLIK: 1.9, WAS: 1.6, LINIA: 1.3}
WYSOKO = {BRZEG: 8, KROPKA: 10, OBWODKA: 10, POLE: 5, ZYLA: 2, CZERN: 12, ZLOTO: 16, TECZ: 17, BLIK: 22, WAS: 9, LINIA: 9}
SWIECI = {KROPKA: .35, OBWODKA: .35, POLE: .16, ZLOTO: .55, TECZ: .75, BLIK: 1, WAS: .5, LINIA: .30}


def motyl():
    n = 12; X, Y, r, kl, ton = skrzydlo(n / T); prawe = {}
    for i in range(RZ):
        for j in range(KOL):
            wy = np.s_[i * n:i * n + n, j * n:j * n + n]; k = kl[wy]; ile = {c: (k == c).sum() * WAGI[c] for c in WAGI}; pelne = (k > 0).mean()
            if pelne < .45:
                continue
            c = max(ile, key=ile.get); t = ton[wy][k == c].mean() if c in (POLE, TECZ) else 0
            krok = 13 if c == POLE else 7
            b = barwy(np.array([[c]], np.uint8), np.array([[round(t * krok) / krok]], np.float32), ZIELONE)[0, 0]
            rr = r[wy].mean(); z = WYSOKO[c] + (12 * (1 - rr / 235) if c == POLE else 6 * (1 - t) if c == TECZ else 0)
            sw = SWIECI.get(c, 0) + (.55 * (1 - gladko(50, 120, rr)) if c == POLE else 0)
            prawe[i, j] = (c, b, z, sw)
    for (i, j), (c, b, z, sw) in prawe.items():
        for s in (1, -1):
            g = 1 + rng.uniform(-.06, .06) * (c in (POLE, BRZEG, ZYLA, TECZ))
            plytka(CX + s * (j + .5) * T, WYS - (i + .5) * T, z, T, 0, b * g, sw)


def tulow():
    for i in range(-21, -8):  # odwłok: złote i ciemne pasy, zwęża się w dół
        szer = 2 if i > -17 else 1
        for j in range(-szer, szer):
            pas = i % 3 == 0; g = 1 - .16 * (j == szer - 1) + .10 * (j == -szer)
            plytka(CX + (j + .5) * T, CY + (i + .5) * T, 24 + 2 * (j in (-1, 0)), T, 0, (hexy("4A2306") if pas else hexy("FFC23A")) * g, .1 if pas else .3)
    for i, sz in ((10, 2), (11, 3), (12, 3), (13, 2)):  # głowa nad piłką
        for j in range(-sz, sz):
            plytka(CX + (j + .5) * T, CY + (i + .5) * T, 30, T, 0, hexy("FF2F86") if i in (11, 12) and j in (-3, -2, 1, 2) else hexy("FFC23A") * (1.05 if j < 0 else .9), .5 if i in (11, 12) else .2)
    for k in range(60):  # czułki
        u = k / 59; x, y = 1.2 + 9.2 * u ** 1.5, 14 + 13.2 * u ** .8
        for s in (1, -1):
            CZULKI.add((s, int(np.floor(x)), int(np.floor(y))))
    for s, x, y in CZULKI:
        plytka(CX + s * (x + .5) * T, CY + (y + .5) * T, 26, T, 0, hexy("FFD863"), .5)
    for s in (1, -1):
        for x, y in ((9, 27), (10, 27), (11, 27), (9, 28), (10, 28), (11, 28), (10, 29), (10, 26), (9, 26), (11, 26)):
            plytka(CX + s * (x + .5) * T, CY + (y + .5) * T, 30, T, 0, hexy("FFF6C8") if (x, y) in ((10, 28), (9, 28)) else hexy("FF3D8E"), .9)


CZULKI = set()


def pilka():
    R = 9.6; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])
    obr = lambda o, a: (lambda c, s: np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o]))(np.cos(np.radians(a)), np.sin(np.radians(a)))
    v0 = V[np.argmax(V[:, 2])]; V = V @ obr("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T  # pięciokąt na wprost
    V = V @ (obr("z", 8) @ obr("x", -9) @ obr("y", -11)).T
    L = np.array((-.45, .60, .66)); L /= np.linalg.norm(L)
    for i in range(-12, 12):
        for j in range(-12, 12):
            x, y = j + .5, i + .5; d = np.hypot(x, y)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                szew = not czarne and abs(n @ np.cross(v, s1) / np.linalg.norm(np.cross(v, s1))) < .05
                q = round((np.clip(n @ L, 0, 1) * .85 + .15 * n[2]) * 6) / 6
                b = rampa(np.array(q), [(0, "0B0A20"), (.6, "1A1B38"), (1, "3C4270")]) if czarne else rampa(np.array(q), [(0, "6F78B8"), (.35, "9FAADB"), (.62, "D5DEF6"), (.85, "FFFFFF"), (1, "FFFFFF")]) * (.86 if szew else 1)
                plytka(CX + x * T, CY + y * T, 40 + 22 * n[2], T, 0, b, .05 if czarne else .22)
            elif d < R + 1.05:
                plytka(CX + x * T, CY + y * T, 40, T, 0, hexy("0A0818"), 0)


def wybuch():
    kolce = [(a + rng.uniform(-5, 5), rng.uniform(14.5, 21)) for a in range(0, 360, 24)]
    for i in range(-22, 22):
        for j in range(-22, 22):
            x, y = j + .5, i + .5; d = np.hypot(x, y); k = np.degrees(np.arctan2(y, x)) % 360
            if d < 10.4:
                continue
            g = max(11.6 + (dl - 11.6) * max(0, 1 - abs((k - a + 180) % 360 - 180) / 9.5) for a, dl in kolce)
            oczy = k < 62 or 118 < k < 180  # w stronę oczu promienie są krótkie, żeby było widać całe oczy
            g = min(g, 11.7 if oczy else 13.6 if k > 180 and abs(k - 270) > 38 else 30)
            if d < g:
                u = (d - 10.4) / (g - 10.4 + .01) * .55 + (d - 10.4) / 8.6 * .45
                plytka(CX + x * T, CY + y * T, 34 - 6 * u, T, 0, rampa(np.array(round(np.clip(u, 0, 1) * 5) / 5), [(0, "FFF7B0"), (.35, "FFE45C"), (.7, "FFC02E"), (1, "FF9A1F")]), .62 - .2 * u)


# małe motylki: połowa skrzydeł (od brzegu do środka) i kolumna tułowia
WZORY = [["ab....", "acb...", "abcb.t", "aabcbt", ".aabct", "..abbt", ".abcbt", ".acb.t", ".aa..."], ["ab..", "abb.", ".acbt", ".abct", "..abt", ".abbt", ".aa.."], ["a..", "abt", ".bt", "ab."]]
STADO = [  # x, y, bok płytki, obrót, wzór, ściśnięcie w poziomie, barwa; tylko na prawo od napisów
    (416, 258, 4.4, 24, 0, .92, "z"), (404, 34, 4.4, -18, 1, 1, "r"), (470, 18, 3.4, 16, 1, .9, "z"), (486, 272, 3.0, -14, 1, .9, "r"), (636, 270, 4.0, -20, 1, .9, "z"), (700, 250, 4.8, 22, 0, .85, "r"),
    (640, 20, 3.4, 30, 1, .9, "z"), (706, 40, 4.6, 18, 1, .9, "z"), (740, 206, 3.4, -24, 1, 1, "z")]
BARWY_M = {"z": {"a": "17C08A", "b": "7DF06A", "c": "F8FFB0", "t": "FFC23A"}, "r": {"a": "E0187C", "b": "FF7A4E", "c": "FFF0A8", "t": "FFFDE0"}, "o": {"a": "FFB01F", "b": "FFE04A", "c": "FFFFFF", "t": "FF3D8E"}}


def motylek(x, y, bok, obr, wzor, sc, kolor, z=60):
    w = WZORY[wzor]; c, s = np.cos(np.radians(obr)), np.sin(np.radians(obr)); sr = len(w[0]) - 1 if wzor == 0 else max(len(q) for q in w) - 1
    for i, q in enumerate(w):
        for j, zn in enumerate(q):
            if zn == ".":
                continue
            jt = zn == "t"
            for st in ((0,) if jt else (1, -1)):
                px, py = st * (sr - j) * bok * sc, ((len(w) - 1) / 2 - i) * bok
                plytka(x + c * px - s * py, y + s * px + c * py, z + (4 if jt else abs(px) * .3), bok, obr, hexy(BARWY_M[kolor][zn]), .75)


def drobiny():
    for _ in range(64):  # luźne płytki lecą od lewej, gęściej bliżej motyla
        x = 392 + 360 * rng.random(); y = rng.uniform(6, 284); d = np.hypot((x - CX2) / 1.5, y - CY2)
        if d < 100 or x > 745:
            continue
        b = rng.choice([2.6, 3.4, 4.4]) * (1 if x > 180 else .75)
        plytka(x, y, 50, b, rng.uniform(-30, 30), hexy(rng.choice(["2FE09A", "B4F64E", "FFE25A", "0FA07E", "FF3D8E"], p=[.34, .24, .18, .18, .06])), .8, 0)


# ------------------------------------------------------------------ buzia kotka: malowanie gładkich kształtów
class Plotno:
    def __init__(s, x0, x1, y0, y1, sk=8, ss=2):
        s.x0, s.y1, s.k, s.ss = x0, y1, sk * ss, ss; s.w, s.h = round((x1 - x0) * s.k), round((y1 - y0) * s.k)
        s.a = np.zeros((s.h, s.w, 3), np.float32); s.X, s.Y = np.meshgrid((np.arange(s.w) + .5) / s.k + x0, y1 - (np.arange(s.h) + .5) / s.k)

    def maska(s, p, krzywa=True):
        p = kontur(p) if krzywa else np.array(p, float); m = np.zeros((s.h, s.w), np.uint8)
        cv2.fillPoly(m, [np.round(np.stack([(p[:, 0] - s.x0) * s.k, (s.y1 - p[:, 1]) * s.k], 1) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
        return m.astype(np.float32) / 255

    def elipsa(s, x, y, rx, ry, obr=0):
        t = np.linspace(0, 2 * np.pi, 90, endpoint=False); c, q = np.cos(np.radians(obr)), np.sin(np.radians(obr)); a, b = rx * np.cos(t), ry * np.sin(t)
        return s.maska(np.stack([x + c * a - q * b, y + q * a + c * b], 1), False)

    def kladz(s, m, b):  # b: "RRGGBB" albo obraz
        b = hexy(b) if isinstance(b, str) else b
        s.a += (b - s.a) * m[..., None]; return m

    def linia(s, p, g):  # p: punkty, g: grubość w kolejnych punktach
        m = np.zeros((s.h, s.w), np.float32); p = np.array(p, float); n = 40
        t = np.linspace(0, len(p) - 1, n * (len(p) - 1) + 1); q = np.stack([np.interp(t, np.arange(len(p)), p[:, i]) for i in (0, 1)], 1); w = np.interp(t, np.arange(len(p)), g)
        for (x, y), r in zip(q, w):
            x0, x1, y0, y1 = int((x - r - s.x0) * s.k), int((x + r - s.x0) * s.k) + 2, int((s.y1 - y - r) * s.k), int((s.y1 - y + r) * s.k) + 2; o = np.s_[max(0, y0):max(0, y1), max(0, x0):max(0, x1)]
            m[o] = np.maximum(m[o], np.clip((r / 2 - np.hypot(s.X[o] - x, s.Y[o] - y)) * s.k + .5, 0, 1))
        return m

    def zapisz(s, n, kr=None):
        a = cv2.resize(s.a, (s.w // s.ss, s.h // s.ss), interpolation=cv2.INTER_AREA)
        a = np.clip(a, 0, 1)[..., ::-1] * 255
        cv2.imwrite(os.path.join(WY, n + ".png"), np.dstack([a, np.clip(cv2.resize(kr, (a.shape[1], a.shape[0]), interpolation=cv2.INTER_AREA), 0, 1) * 255]) if kr is not None else a)


CIEMNY = "24090F"


def buzia():
    p = Plotno(-75, 75, -64, 64)
    p.a[:] = rampa(np.clip((64 - p.Y) / 128, 0, 1), [(0, "F18A22"), (.45, "F8982E"), (1, "FDB04C")])
    for w in ([(-5, 70), (5, 70), (3.6, 48), (0, 33), (-3.6, 48)], [(-28, 70), (-17, 70), (-14.5, 52), (-15, 40), (-20, 50)], [(28, 70), (17, 70), (14.5, 52), (15, 40), (20, 50)],
              [(-80, 12), (-80, 4), (-66, 4), (-58, 7), (-66, 11)], [(80, 12), (80, 4), (66, 4), (58, 7), (66, 11)]):
        p.kladz(p.maska(w), "D2601A")
    pysk = [(-64, -28), (-52, -17), (-36, -16), (-20, -14), (-10, -4), (0, 1), (10, -4), (20, -14), (36, -16), (52, -17), (64, -28), (66, -50), (58, -74), (0, -80), (-58, -74), (-66, -50)]
    p.kladz(p.maska(pysk), rampa(np.clip((0 - p.Y) / 64, 0, 1), [(0, "FFEBC8"), (.6, "FFE0B2"), (1, "F4BE86")]))
    for s in (-1, 1):
        X = lambda x: s * x
        ob = p.elipsa(X(34), 3, 20.5, 21.5); p.kladz(ob, CIEMNY)
        bi = p.elipsa(X(34), 2.6, 17.8, 18.8); p.kladz(bi, rampa(np.clip((22 - p.Y) / 40, 0, 1), [(0, "C9B6D6"), (.35, "FFFAF4"), (1, "FFFFFF")]))
        te = p.elipsa(X(31.5), 2.5, 14.6, 17.6) * bi; p.kladz(te, rampa(np.clip((18 - p.Y) / 34, 0, 1), [(0, "17060F"), (.5, "3A0F14"), (.8, "8A3A1C"), (1, "D97B2A")]))
        p.kladz(p.elipsa(X(31.5), 3.5, 8.6, 11.8) * bi, "0B0308")
        p.kladz(p.elipsa(X(31.5) - 5.2, 9.5, 5.2, 5.8) * bi, "FFFFFF"); p.kladz(p.elipsa(X(31.5) + 5.6, -6.0, 2.9, 3.0) * bi, "FFFFFF")
        luk = p.elipsa(X(31.5), 2.5, 12.6, 15.4) * (1 - p.elipsa(X(31.5), 5.2, 12.4, 15.6)); p.kladz(luk * bi * .9, "B8F53C")  # zielony odblask olbrzyma w oczach
        p.kladz(p.maska([(X(9), 10), (X(9.5), 17), (X(22), 25.5), (X(44), 38), (X(62), 45), (X(66), 42), (X(58), 33), (X(42), 24.5), (X(28), 17.5), (X(15), 10.5)]), CIEMNY)
        p.kladz(p.linia([(X(5.5), 9), (X(8), 17)], [2.2, .8]), "C25416")  # zmarszczka gniewu
    p.kladz(p.maska([(-9.6, -7.2), (0, -5.8), (9.6, -7.2), (5, -15.5), (0, -18.4), (-5, -15.5)]), CIEMNY)
    p.kladz(p.maska([(-7, -8.8), (0, -7.6), (7, -8.8), (3.4, -14), (0, -16), (-3.4, -14)]), "F77E98"); p.kladz(p.elipsa(-2.6, -9.8, 2.2, 1.1), "FFD0DA")
    usta = [(-27, -27), (-14, -22.5), (0, -25.5), (14, -22.5), (27, -27), (25, -41), (13, -53.5), (0, -56.5), (-13, -53.5), (-25, -41)]
    p.kladz(p.linia([(0, -17), (0, -25)], [2.6, 2.6]), CIEMNY); p.kladz(p.maska(usta), CIEMNY)
    we = p.maska([(-23.6, -28.8), (-13.5, -25.4), (0, -28.4), (13.5, -25.4), (23.6, -28.8), (22, -40), (11.5, -50.8), (0, -53.4), (-11.5, -50.8), (-22, -40)])
    p.kladz(we, rampa(np.clip((-24 - p.Y) / 30, 0, 1), [(0, "4A0814"), (1, "A81E36")])); p.kladz(p.elipsa(0, -52, 13.5, 9.5) * we, "FF7F92"); p.kladz(p.elipsa(-3, -47.5, 6, 2.2) * we, "FFB3BE")
    for s in (-1, 1):
        p.kladz(p.maska([(s * 21.5, -27.6), (s * 11.5, -25.4), (s * 15.5, -38.5)], False), CIEMNY); p.kladz(p.maska([(s * 19.6, -28.6), (s * 13, -27.0), (s * 15.7, -35.6)], False), "FFFFFF")
        p.kladz(p.linia([(s * 27, -27), (s * 30.5, -23.5)], [2.6, 1.2]), CIEMNY)
    p.zapisz("buzia")
    b = Plotno(0, 124, -64, 64)  # bok głowy: x od przodu do tyłu
    b.a[:] = rampa(np.clip((64 - b.Y) / 128, 0, 1), [(0, "F18A22"), (.45, "F8982E"), (1, "F9A33E")])
    for y in (30, 6, -18):
        b.kladz(b.maska([(130, y + 7), (130, y - 7), (90, y - 5), (56, y), (90, y + 5)]), "D2601A")
    b.zapisz("bok")


def peleryna():  # to samo skrzydło, ale gładkie i w barwach oczu olbrzyma
    X, Y, r, kl, ton = skrzydlo(8, oko=False); a = barwy(kl, ton, ROZOWE)
    for k, b in ((ZYLA, "4A0A50"), (BRZEG, "1A0620"), (LINIA, "1A0620"), (WAS, "FFD25E")):
        a[kl == k] = hexy(b)
    a = cv2.resize(a, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA); m = cv2.resize((kl > 0).astype(np.float32), (a.shape[1], a.shape[0]), interpolation=cv2.INTER_AREA)
    cv2.imwrite(os.path.join(WY, "peleryna.png"), np.dstack([a[..., ::-1], m]) * 255)


def obrazki():
    motyl(); tulow(); wybuch(); pilka()
    PLYTKI[:] = [(CX2 + (x - CX) * SKALA, CY2 + (y - CY) * SKALA, z * SKALA, bok * SKALA, *r) for x, y, z, bok, *r in PLYTKI]
    drobiny()
    for m in STADO:
        motylek(*m)
    n = len(PLYTKI); motylek(741, 122, 3.1, -10, 0, .9, "o", 260); przod = np.zeros(len(PLYTKI)); przod[n:] = 1  # ten na pięści, od niego wszystko się zaczyna
    np.savez(os.path.join(WY, "plytki.npz"), p=np.array(PLYTKI, np.float32), przod=przod); buzia(); peleryna()
    print("płytek", len(PLYTKI))


# ------------------------------------------------------------------ złożenie
def czytaj(n):
    a = cv2.imread(os.path.join(WY, n + ".png"), cv2.IMREAD_UNCHANGED).astype(np.float32)
    a /= 65535 if a.max() > 255 else 255
    return a[..., [2, 1, 0]], a[..., 3:4]


def zloz():
    w, h = SZ * SK, WYS * SK; X, Y = np.meshgrid((np.arange(w) + .5) / SK, WYS - (np.arange(h) + .5) / SK); roz = lambda a, s: cv2.GaussianBlur(a, (0, 0), s * SK)
    tl = np.zeros((h, w, 3), np.float32) + hexy(TLO)
    for x0, x1, y0, y1, g in ((108, 312, 278, 290, 0), (128, 346, 267, 278, 0), (90, 268, 256, 267, 0), (146, 230, 245, 256, 0), (250, 300, 256, 267, 1), (300, 390, 267, 278, 1), (118, 160, 234, 245, 1),
                              (190, 330, 0, 11, 0), (150, 292, 11, 22, 0), (206, 268, 22, 33, 0), (120, 176, 22, 33, 1), (60, 150, 0, 11, 1)):
        k = 5.56 * 2; xs = (np.floor(X / k) * k + k / 2); m = (Y > y0) & (Y < y1) & (xs > x0) & (xs < x1); tl[m] = hexy(TLO) * (1.36 if g == 0 else 1.18)  # schodkowe chmury po lewej, jak na innych banerach
    d = np.hypot((X - CX2) / 1.55, Y - CY2); tl += np.exp(-(d / 120) ** 2)[..., None] * hexy("0B6A50") * .75 + np.exp(-(np.hypot(X - 880, Y - 120) / 130) ** 2)[..., None] * hexy("0A4A44") * .6
    p, pa = czytaj("plytki"); s, sa = czytaj("swiatlo"); k, ka = czytaj("kot"); m, ma = czytaj("motylek"); ms, msa = czytaj("motylek_swiatlo")
    sw = s * sa
    zi = np.array((.35, 1., .72), np.float32)
    a = tl + roz(sw, 7) * .5 + roz(sw, 22) * .5 * zi + roz(sw, 55) * .5 * zi * zi
    a = a * (1 - pa) + p * pa
    a = a + roz(sw, 2.2) * .07 + roz(sw, 9) * .07
    a = a * (1 - .55 * roz(ka, 5)[..., None] * (1 - ka))  # ciemny oddech dookoła kotka
    mg = ms * msa
    k = k + (roz(mg, 26) * 1.0 + roz(mg, 9) * .6) * (.25 + k)  # światło motylka na futrze
    a = a * (1 - ka) + k * ka
    a = a + roz(mg, 4) * .8 + roz(mg, 14) * .9
    a = a * (1 - ma) + m * ma + roz(mg, 1.6) * .15
    a = np.where(a > .86, .86 + (1 - np.exp(-(a - .86) / .14)) * .14, a)
    lewo = gladko(20, 150, X)[..., None]; a = hexy(TLO) * (1 - lewo) + a * lewo * 1.0 if False else a
    a = a + np.random.default_rng(1).normal(0, .006, (h, w, 1))
    a = (np.clip(a, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)
    cv2.imwrite(os.path.join(WY, "baner.png"), a); cv2.imwrite(os.path.join(WY, "baner_1024.png"), cv2.resize(a, (SZ, WYS), interpolation=cv2.INTER_AREA)); print("złożone", a.shape)


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = sys.argv[1:] or ["obrazki", "blender", "zloz"]
    if "obrazki" in co:
        obrazki()
    if "blender" in co:
        r = subprocess.run([BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
