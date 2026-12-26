# -*- coding: utf-8 -*-
"""Frost Comet z kostek: dwa lodowe kolce, kryształek, liść lodowej gwiazdy, płyta lodowej drogi (trzy odmiany), obręcz na łapy, sople na poprzeczkę i dwa płatki śniegu.
python -B modele/skille/lod.py  → zrodla/pojedynek/Ataki/lod/DaneLodu.luau
Kolce, kryształek i liść rosną z zera w +Y (liść leży, wierzchem do +Z), płyta biegnie w −Z, sople zwisają z zera w −Y, płatki leżą w XY. Wielkość na boisku ustawia Strzal.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

# od światła do cienia, barwy z arkusza mix15 (rząd 1)
LOD = ["FFFFFF", "DDF7FF", "A6E8FF", "64CDFC", "36A2F2", "2170DC", "1B4CB4"]
LICO = {(0, 1, 0): 1.0, (0, 0, 1): .97, (0, 0, -1): .93, (1, 0, 0): .88, (-1, 0, 0): .85, (0, -1, 0): .70}


class Swieci(Woksele):
    """Świecące kostki: neon nie łapie światła, więc każda ściana dostaje własny ton. Cień lodu idzie w błękit: czerwień gaśnie pierwsza."""
    def czworokaty(self, k):
        w = []
        for r, d, kol in super().czworokaty(k):
            x, c = LICO[d], _rgb(kol)
            w.append((r, d, _hex((c[0] * x ** 2.2, c[1] * x ** .9, c[2] * x ** .25))))
        return w


def szum(*p):
    x = math.sin(sum(a * b for a, b in zip(p, (127.1, 311.7, 74.7)))) * 43758.5453
    return x - math.floor(x)


def lod(x):
    return LOD[max(0, min(len(LOD) - 1, int(x)))]


m = Swieci(0.1)  # dziesięć kostek to jednostka


def kolec(k, dl, r, dryf, ziarno, od=0, x0=0, z0=0):
    """Kryształ: cztery lica w czterech tonach, jasna krawędź z lewej, biały ścięty czubek, ciemna podstawa. dl: wysokość, r: pół grubości, dryf: o ile czubek odchodzi w bok"""
    def f(x, y, z):
        q = y / dl
        w = r * (0.78 + 1.0 * q if q < .22 else 1 - max(0, q - .24) / .76 * .93)
        a, b = x - x0 - dryf * q, z - z0
        if y > dl - 2.2 * r * .45 + a * 1.1:  # ścięty czubek
            return None
        if max(abs(a), abs(b)) > w or (w > 1.6 and abs(a) + abs(b) > 1.52 * w):
            return None
        u, v = a / w, b / w
        t = 1.35 if u < -.45 else 2.35 if u < .12 else 3.45 if u < .62 else 4.45  # lica: jasne, średnie, błękit, cień
        if abs(v) > .72 and u > -.2:
            t += .4
        t += 1.5 * max(0, .20 - q) / .20 - 1.6 * max(0, q - .80) / .20  # podstawa ciemna, czubek biały
        t += .9 * (szum((x // 2) + ziarno, y // 3, z // 2) - .5)
        return lod(t)
    m.bryla(k, f, math.floor(x0 - r - abs(dryf)) - 1, math.ceil(x0 + r + abs(dryf)) + 1, od, int(dl) + 1, math.floor(z0 - r) - 1, math.ceil(z0 + r) + 1)


m.kosc("KolecA", "", (0, 0, 0), neon=True)
kolec("KolecA", 22, 2.7, 1.2, 1)
m.kosc("KolecB", "", (0, 0, 0), neon=True)  # z młodszym kryształem u nasady
kolec("KolecB", 18, 2.5, -1.0, 5)
kolec("KolecB", 8, 1.7, 2.2, 9, x0=2.6, z0=.4)
m.kosc("Krysztal", "", (0, 0, 0), neon=True)
kolec("Krysztal", 9, 1.6, .5, 3)

# ---------------------------------------------------------------- liść gwiazdy: długi, postrzępiony, z grzbietem; jasny szron na brzegach, błękit przy grzbiecie
m.kosc("Lisc", "", (0, 0, 0), neon=True)
DL = 27
for y in range(DL):
    q = (y + .5) / DL
    w = 3.9 * (q / .34) ** .55 if q < .34 else 3.9 * (1 - ((q - .34) / .66) ** 1.35)
    for x in range(-5, 5):
        a = abs(x + .5)
        ww = w + 1.5 * (szum(y // 3, x > 0, 4) - .5) * (1 if q < .85 else 0)  # zęby
        if a > max(.6, ww):
            continue
        b = a / max(1, ww)
        h = 3 if b < .35 and .06 < q < .72 else 2 if b < .75 and q < .9 else 1
        t = .2 if ww - a < 1 else 1.6 if h == 1 else (2.7 if x < 0 else 3.8) if h == 2 else (1.4 if x < 0 else 2.6)  # brzeg biały, lewy stok jasny, prawy w cieniu
        t += 1.1 * (szum(x, y // 4, 6) - .5) + 1.6 * max(0, .16 - q) / .16 - 2.2 * max(0, q - .74) / .26
        for z in range(h):
            m.pola["Lisc"][x, y, z] = lod(t + (.9 if z < h - 1 else 0))

# ---------------------------------------------------------------- lodowa droga: kawałek o długości 8 kostek, wierzch na wysokości 0, smugi wzdłuż lotu
for nr in (1, 2, 3):
    k = "Droga%d" % nr
    m.kosc(k, "", (0, 0, 0), neon=True)
    for x in range(-4, 4):
        a = abs(x + .5)
        p0 = -5 - round(1.4 * szum(x, nr)) + (1 if a > 3 else 0)  # postrzępione końce: kawałki zachodzą na siebie zębami
        p1 = 4 + round(1.4 * szum(x, nr, 3)) - (2 if a > 3 else 0)
        gr = 3 if a < 2 else 2 if a < 3.2 else 1
        gr += round(1.2 * szum(x, nr, 8) - .3)
        s = (1.1 if a > 3 else 2.2 if a > 2 else 3.0) + 1.1 * (szum(x, nr, 5) - .5)
        for z in range(p0, p1):
            for y in range(-gr, 0):
                m.pola[k][x, y, z] = lod(s + (0 if y == -1 else 1.4) + (.9 * (szum(x, z // 3, nr) - .5)))
        if a > 3 and szum(nr, x) > .35:  # brzeg wystaje w górę jak zamarznięta fala
            for z in range(p0 + 2, p0 + 5):
                m.pola[k][x, 0, z] = lod(.4)

# ---------------------------------------------------------------- obręcz na łapę obrony: dziura 8 × 8 kostek, wysokość 6, z niej rosną kryształki
m.kosc("Obrecz", "", (0, 0, 0), neon=True)
for x in range(-6, 6):
    for z in range(-6, 6):
        a, b = x + .5, z + .5
        if max(abs(a), abs(b)) < 4 or abs(a) + abs(b) > 10.2:
            continue
        g, d = 2 + round(2.2 * szum(x // 2, z // 2, 2)), -3 - round(1.8 * szum(x // 2, z // 2, 6))
        for y in range(d, g):
            m.pola["Obrecz"][x, y, z] = lod(1.0 + 2.6 * (g - 1 - y) / (g - d) + .8 * (szum(x // 2, y // 2, z // 2) - .5) + (.6 if a > 0 else 0))

# ---------------------------------------------------------------- sople: 62 kostki wzdłuż poprzeczki, śniegowa czapa u góry
m.kosc("Sople", "", (0, 0, 0), neon=True)
x = -31
nr = 0
while x < 31:
    s = 2 + int(2 * szum(nr, 4))
    dl = 3 + int(9 * szum(nr, 7) ** 1.5) if nr % 2 == 0 else 1 + int(2 * szum(nr, 2))
    for i in range(min(s, 31 - x)):
        d = dl - (0 if i == s // 2 else max(1, dl // 3))
        for y in range(-d, 0):
            for z in (0, 1):
                m.pola["Sople"][x + i, y, z] = lod(1.4 + 3.4 * (-y) / max(4, d) + (.9 if i == s - 1 else 0))
    x += s
    nr += 1
for x in range(-31, 31):
    g = 3 + round(1.5 * math.sin(x * .33) + .9 * math.sin(x * .9 + 1))
    for y in range(0, max(2, g)):
        for z in range(-1, 4):
            m.pola["Sople"][x, y, z] = lod(.3 if y >= max(2, g) - 1 else 1.3)

# ---------------------------------------------------------------- płatki śniegu: sześć ramion byłoby w kostkach krzywe, więc osiem (cztery długie i cztery krótkie)
PLATKI = {
    "Platek1": """
.....b.....
...b.b.b...
..c.bbb.c..
.b.c.b.c.b.
..b.ccc.b..
bbbbcacbbbb
..b.ccc.b..
.b.c.b.c.b.
..c.bbb.c..
...b.b.b...
.....b.....""",
    "Platek2": """
...b...
.c.b.c.
..bab..
bbabaBb
..bab..
.c.b.c.
...b...""",
}
for n, w in PLATKI.items():
    w = w.strip().split("\n")
    m.kosc(n, "", (0, 0, 0), neon=True)
    s = len(w)
    for r, l in enumerate(w):
        for c, zn in enumerate(l):
            if zn != ".":
                for z in range(-1, 1):
                    m.pola[n][c - s // 2, s // 2 - r, z] = {"a": LOD[2], "b": LOD[0], "c": LOD[1], "B": LOD[0]}[zn]

if __name__ == "__main__":
    plik = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lod", "DaneLodu.luau")
    print(m.model("", plik=plik), "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci), "| znaków", os.path.getsize(plik))
