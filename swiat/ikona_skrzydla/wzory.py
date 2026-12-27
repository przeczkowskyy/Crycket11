# -*- coding: utf-8 -*-
"""Rysunki ikony BUTTERFLY EFFECT: motyl, którego skrzydła są pyskiem kota, a piłka nosem. Jeden znak to jeden klocek w Blenderze i jeden piksel w grze.
KAFEL 32 × 32 (ramka jak na innych kaflach strzałów), MALA 13 × 13 (mini ikona). Połówki są prawe: kolumna 0 leży przy osi, lewa strona to odbicie.
Podgląd bez Blendera: python -B swiat/ikona_skrzydla/wzory.py <plik.png>"""
import os, sys
import numpy as np

KOR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

B = {  # znak: (barwa, wysokość klocka, świecenie)
    ".": ("063834", 0, 0), ",": ("0A3330", 0, 0), "k": ("03110F", 1.0, 0), "m": ("2BEBAC", 2.0, .30), "t": ("0E7F78", 1.4, 0), "e": ("17B08A", 1.5, 0), "g": ("45DE80", 1.6, .05), "l": ("B4F64E", 1.7, .12),
    "c": ("F6FFB0", 1.8, .3), "y": ("FFDF3E", 2.2, .5), "o": ("FF9A1E", 2.1, .45), "r": ("F2306E", 2.0, .4), "x": ("0A0710", 2.4, 0), "w": ("FFFFFF", 3.0, .25), "s": ("B9C4EC", 2.8, 0), "b": ("1C1838", 3.0, 0),
    "p": ("FF3D8E", 2.4, .5), "a": ("FFC23A", 2.2, .2), "d": ("8A4A0A", 2.0, 0),
    "R": ("0FA673", 3.2, 0), "J": ("5CF0AA", 3.4, 0), "C": ("06704F", 3.0, 0), "O": ("04343A", 1.2, 0)}  # ramka: barwa główna, światło, cień, ciemna linia

POL = """
.............
...pp.....m..
...pp....mmm.
..a......mtm.
..a.....mttm.
.a.....mttem.
.a...mmtteem.
aa.mmxxxxxem.
aammxxyxyyxem
aamxxywxoyxem
xxxxyooxooxem
wwbxxroxorxgm
wwwsxxrxrxxgm
bbwwxxxxxxlem
bbbwxmmmmmmm.
bbwwxmgllgem.
wwwsxlwwwwem.
wwbxmlcgggem.
xxxmcwwgeem..
ddammlgwwwm..
aaa.mmggeem..
dda...mmmtm..
.a......mm...
.............
"""
MALA = """
.m...p.p...m.
.mm...a...mm.
.mtm..a..mtm.
mttmm.a.mmttm
mxxxxmamxxxxm
xyyoxxaxxoyyx
xyxwoxxxowxyx
xoxxoxwxoxxox
.xxxxwbwxxxx.
.mglxwwwxlgm.
.mlwcmxmcwlm.
..mggm.mggm..
..mm.....mm..
"""


def tab(t):
    return [w for w in t.strip("\n").split("\n")]


def srodek():  # 26 × 24
    p = tab(POL)
    assert len(p) == 24 and all(len(w) == 13 for w in p), [(i, len(w)) for i, w in enumerate(p) if len(w) != 13]
    return [w[::-1] + w for w in p]


def kafel():
    """32 × 32: ramka z klockami i wypustkami dookoła, w środku motyl; spacja = pusto"""
    a = [[" "] * 32 for _ in range(32)]
    for y in range(32):
        for x in range(32):
            u, v = min(x, 31 - x), min(y, 31 - y)
            if u >= 3 and v >= 4:
                continue
    # belki ramki: 2 klocki grubości, ścięte rogi, na zewnątrz po trzy wypustki z każdej strony
    for i in range(3, 29):
        for g, z in ((2, "J"), (3, "R")):
            a[g][i] = z
        for g, z in ((28, "R"), (29, "C")):
            a[g][i] = z
    for i in range(4, 28):
        for g, z in ((1, "J"), (2, "R")):
            a[i][g] = z
        for g, z in ((29, "R"), (30, "C")):
            a[i][g] = z
    for x, y in ((3, 2), (28, 2), (3, 29), (28, 29)):
        a[y][x] = "R"
    for s in (5, 14, 23):  # wypustki na górze i na dole
        for i in range(s, s + 4):
            a[1][i], a[30][i] = "J", "C"
    for s in (5, 14, 23):
        for i in range(s, s + 4):
            a[i][0], a[i][31] = "J", "C"
    w = srodek()
    for y in range(24):
        for x in range(26):
            a[y + 4][x + 3] = w[y][x]
    for x, y in ((3, 4), (4, 4), (3, 5)):  # rogi ramki od środka
        for X in (x, 31 - x):
            for Y in (y, 31 - y):
                a[Y][X] = "R"
    return ["".join(r) for r in a]


def obrecz():
    """54 × 42 na okrągły przycisk strzału: drobniejszy wzór z rzeźby skrzydeł (modele/skille/skrzydla.py), więc widać na nim więcej; zwraca (barwy, wysokości, świecenie)"""
    sys.path[:0] = [os.path.join(KOR, "modele", "skille"), os.path.join(KOR, "modele"), os.path.join(KOR, "swiat", "baner_motyl")]
    import baner as Q, skrzydla as K
    hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
    bar, wys, sw = np.zeros((42, 54, 3), int), np.zeros((42, 54)), np.zeros((42, 54))
    bar[:] = hx(B["."][0])
    SR = 20  # wiersz środka piłki

    def daj(x, y, b, z=1., s=0., para=True):  # x od osi w prawo, y od środka piłki w górę
        w = SR - y
        for k in ((27 + x, 26 - x) if para else (27 + x,)):
            if 0 <= w < 42 and 0 <= k < 54:
                bar[w, k], wys[w, k], sw[w, k] = hx(b) if isinstance(b, str) else b, z, s
    STALE = {Q.BRZEG: ("0B4A44", 1.0, 0), Q.KROPKA: ("EFFFE4", 1.8, .3), Q.OBWODKA: ("FFD23F", 1.8, .3), Q.ZYLA: ("0A5A50", 1.0, 0), Q.CZERN: ("0A0710", 1.6, 0), Q.ZLOTO: ("FFE27A", 2.2, .4), Q.BLIK: ("FFFFFF", 3., .6),
             Q.WAS: ("F4FFE0", 1.8, .3), Q.LINIA: ("2BEBAC", 1.8, .3)}
    for (x, y), (c, ton, _) in K.wzor(27, 22, 22, 45 / 27).items():
        if c == Q.POLE:
            daj(x, y, K.pole(max(0, ton * 1.05 - .05), Q.ZIELONE), 1.4, .1)
        elif c == Q.TECZ:
            daj(x, y, K.pole(round(ton * 7) / 7, Q.OKO), 2.2, .5)
        else:
            daj(x, y, *STALE[c])
    for y in range(-12, -1):  # kółko na dolnym skrzydle równo co do klocka
        for x in range(12, 24):
            d = np.hypot(x - 17.5, y + 6.5)
            if d < 4.35:
                daj(x, y, "0A0710" if d < 1.3 or d >= 3.55 else "FF3A5E" if d < 2.6 else "FFE27A", 2.2, 0 if d < 1.3 or d >= 3.55 else .4)
    for i in range(-15, -6):  # odwłok
        for x in range(2 if i > -13 else 1):
            daj(x, i, "8A4A0A" if i % 3 == 0 else "FFC23A" if x == 0 else "E89A20", 2.)
    for i in range(6, 10):  # głowa
        for x in range(3 if i in (7, 8) else 2):
            daj(x, i, "FF2F86" if x == 2 else "FFC23A", 2.4, .2)
    for x, y in ((1, 10), (1, 11), (2, 12), (2, 13), (3, 14), (4, 15), (5, 16)):  # czułki
        daj(x, y, "FFD863", 2., .2)
    for x, y in ((6, 16), (7, 16), (6, 17), (7, 17), (6, 18), (7, 18), (5, 17), (8, 17)):
        daj(x, y, "FF3D8E" if (x, y) != (6, 18) else "FFD0E4", 2.4, .5)
    R = 6.6  # piłka
    for y in range(-8, 8):
        for x in range(-8, 8):
            d = np.hypot(x + .5, y + .5)
            if d >= R + 1.1:
                continue
            u, v = (x + .5) / R, (y + .5) / R
            k = np.degrees(np.arctan2(v, u))
            r5 = np.hypot(u, v) * np.cos(np.radians((k - 90 + 36) % 72 - 36))
            r5b = min(np.hypot(u - np.cos(np.radians(a)) * 1.0, v - np.sin(np.radians(a)) * 1.0) for a in range(90 - 36, 450 - 36, 72))
            b = "03110F" if d >= R else "1C1838" if r5 < .30 or r5b < .33 else "FFFFFF" if u * -.45 + v * .6 > -.28 else "C3CDF0" if u * -.45 + v * .6 > -.5 else "98A4D8"
            daj(x, y, b, 2.6 if d >= R else 3.2, 0 if d >= R else .15, False)
    return bar, wys, sw


def obraz(t, skala=10, tlo=(74, 92, 132)):
    h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
    a = np.zeros((len(t), max(len(w) for w in t), 3), np.uint8); a[:] = tlo
    for y, w in enumerate(t):
        for x, z in enumerate(w):
            if z != " ":
                a[y, x] = h(B[z][0])
    return a.repeat(skala, 0).repeat(skala, 1)


if __name__ == "__main__":
    from PIL import Image
    k, m = obraz(kafel(), 16), obraz(tab(MALA), 16)
    kk = obraz(kafel(), 3); r = np.zeros((k.shape[0], k.shape[1] + m.shape[1] + 180, 3), np.uint8); r[:] = (74, 92, 132)
    r[:k.shape[0], :k.shape[1]] = k; r[20:20 + m.shape[0], k.shape[1] + 20:k.shape[1] + 20 + m.shape[1]] = m
    r[260:260 + kk.shape[0], k.shape[1] + 30:k.shape[1] + 30 + kk.shape[1]] = kk
    o = obrecz()[0].astype(np.uint8).repeat(8, 0).repeat(8, 1)
    q = np.zeros((max(r.shape[0], o.shape[0]), r.shape[1] + o.shape[1] + 20, 3), np.uint8); q[:r.shape[0], :r.shape[1]] = r; q[:o.shape[0], r.shape[1] + 20:] = o
    Image.fromarray(q).save(sys.argv[1])
