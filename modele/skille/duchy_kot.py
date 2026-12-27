# -*- coding: utf-8 -*-
"""Strzelec Phantom Parade: bryły rudego kota gracza (model bez zmian) i strój z banera: fioletowa yukata w białe kwiaty z szerokimi rękawami, sznur w pasie,
skręcona biało-fioletowa opaska z wielkim węzłem (kość „Korona”: może zjechać na oczy) i limonkowy lampion z łapką (kość „Latarenka”, wisi pod lewą łapą).
python -B modele/skille/duchy_kot.py  → zrodla/pojedynek/Ataki/duchy/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import C11, b, zapisz  # noqa: E402

FIO, FIO2, FIO3, JASNY = "7A3CD8", "5A28AE", "38186E", "B48CFF"
BIEL, BIEL2, LIM, LIM2, LIM3, ZLOTY, CIEMNY = "FFF8FF", "D8C8F4", "C4FF6A", "9AEE40", "ECFFB4", "F0A028", "2A1450"
PRZEMALUJ = {"Koszulka": FIO, "Koszulka rabek": BIEL, "Rekaw": FIO, "Spodenki": FIO3, "Nogawka": FIO3}
HAK = (.86, .62, .10)  # haczyk lampionu: pod lewą łapą


def opaska():
    K, w, n = "Korona", [], 18
    for i in range(n):  # sznur: skręcone człony na zmianę
        a = math.tau * (i + .5) / n
        x, z = 1.00 * math.sin(a), .93 * math.cos(a) - .04
        w.append(b(K, (x, 3.36, z), (.40, .27, .24), BIEL if i % 2 else FIO, r=(0, math.degrees(a), 26)))
    # węzeł z boku głowy: dwie pętle i dwa końce
    X = 1.12
    w.append(b(K, (X, 3.42, .30), (.30, .34, .34), BIEL2))
    for i, (y, z, r) in enumerate(((3.74, .52, 38), (3.74, .06, -38), (3.10, .50, -30), (3.06, .10, 24))):
        for j in range(3):
            q = (j - 1) * .17
            w.append(b(K, (X + .06 + .05 * i % 2, y + q * math.cos(math.radians(r)), z + q * math.sin(math.radians(r)) * (1 if y > 3.4 else -1)), (.24, .19, .26), (BIEL, FIO, BIEL2)[(j + i) % 3], r=(r, 0, 0)))
    return w


def kwiat(k, x, y, z, r, kat=0, bok=False):  # biały kwiatek z pięciu klocków
    w = []
    for dx, dy in ((r, 0), (-r, 0), (0, r), (0, -r)):
        p, s = ((x, y + dy, z + dx), (.04, r * 1.05, r * 1.05)) if bok else ((x + dx, y + dy, z), (r * 1.05, r * 1.05, .04))
        w.append(b(k, p, s, BIEL))
    w.append(b(k, (x, y, z), (.05, r, r) if bok else (r, r, .05), LIM2))
    return w


def lampion():
    k, (x, y, z), w = "Peleryna1", HAK, []
    w.append(b(k, (x, y + .02, z), (.07, .24, .07), CIEMNY))
    w.append(b(k, (x, y - .13, z), (.44, .12, .44), FIO3))
    for i, (s, c) in enumerate(((.62, LIM2), (.76, LIM), (.80, LIM3), (.80, LIM3), (.76, LIM), (.62, LIM2))):
        w.append(b(k, (x, y - .25 - .13 * i, z), (s, .125, s), c))
    w.append(b(k, (x, y - 1.02, z), (.44, .12, .44), FIO3))
    w.append(b(k, (x, y - 1.14, z), (.10, .16, .10), ZLOTY))
    for q in (1, -1):  # łapka z przodu i z tyłu
        zz = z + q * .41
        w.append(b(k, (x, y - .64, zz), (.26, .20, .03), "2E8A1E"))
        for dx, dy in ((-.20, .10), (-.07, .19), (.07, .19), (.20, .10)):
            w.append(b(k, (x + dx, y - .60 + dy, zz), (.10, .11, .03), "2E8A1E"))
    return w


def stroj():
    w, T = opaska() + lampion(), "UpperTorso"
    # yukata: poły złożone na skos, biały brzeg, w środku limonkowa koszula
    w.append(b(T, (0, 1.72, .56), (.40, .34, .05), LIM2))
    for s in (1, -1):
        w.append(b(T, (.36 * s, 1.44, .575), (.62, .80, .05), FIO if s > 0 else FIO2))
        w.append(b(T, (.13 * s, 1.58, .61 + .012 * s), (.15, .84, .05), BIEL, r=(0, 0, -24 * s)))
        w.append(b(T, (.55 * s, 1.86, .06), (.30, .12, 1.10), BIEL, r=(0, 0, 10 * s)))
    w += kwiat(T, .46, 1.36, .62, .13) + kwiat(T, -.48, 1.62, .62, .10)
    w += [b(T, (0, 1.40, -.57), (1.42, .86, .06), FIO)]
    w.append(b(T, (0, 1.42, -.62), (.40, .30, .04), BIEL))  # wielka łapka na plecach
    for dx, dy in ((-.33, .14), (-.12, .30), (.12, .30), (.33, .14)):
        w.append(b(T, (dx, 1.44 + dy, -.62), (.17, .18, .04), BIEL))
    # sznur w pasie i kokarda
    P = "LowerTorso"
    for i in range(14):
        a = math.tau * (i + .5) / 14
        w.append(b(P, (.79 * math.sin(a), 1.00, .62 * math.cos(a)), (.36, .20, .13), BIEL if i % 2 else JASNY, r=(0, math.degrees(math.atan2(math.sin(a) / .79, math.cos(a) / .62)), 18)))
    for s in (1, -1):
        w.append(b(P, (.20 * s, 1.04, .72), (.32, .17, .10), BIEL, r=(0, 0, 24 * s)))
        w.append(b(P, (.14 * s, .78, .72), (.12, .34, .08), BIEL2, r=(0, 0, 12 * s)))
        # dół yukaty: poły sięgają nad kolana
        w.append(b(P, (.38 * s, .74, .53), (.74, .42, .08), FIO if s > 0 else FIO2)), w.append(b(P, (.38 * s, .74, -.53), (.74, .42, .08), FIO))
        w.append(b(P, (.74 * s, .74, 0), (.08, .42, 1.04), FIO2)), w.append(b(P, (.38 * s, .55, .54), (.76, .07, .09), BIEL)), w.append(b(P, (.38 * s, .55, -.54), (.76, .07, .09), BIEL))
        k = "Left" if s > 0 else "Right"
        # szerokie rękawy
        w += [b(k + "UpperArm", (.90 * s, 1.60, 0), (.66, .46, .74), FIO, f=.04), b(k + "LowerArm", (.88 * s, 1.30, 0), (.76, .36, .84), FIO, f=.04), b(k + "LowerArm", (.88 * s, 1.11, 0), (.80, .08, .88), BIEL)]
        w += kwiat(k + "UpperArm", 1.245 * s, 1.58, .02, .11, bok=True) + kwiat(k + "LowerArm", .88 * s, 1.30, .43, .09)
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    w += kwiat(P, .46, .76, .585, .09)
    for c in w:
        if max(c["s"]) < .6:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("duchy", "duchy_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, [(1.0, 1.0)], HAK)
    p = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "duchy", "DaneKota.luau")
    s = open(p, encoding="utf-8").read().replace("Peleryna1", "Latarenka").replace('"Latarenka", "UpperTorso"', '"Latarenka", "LeftHand"')
    s = "\n".join(l for l in s.split("\n") if not l.startswith("\tczlony"))
    open(p, "w", encoding="utf-8", newline="\n").write(s)
