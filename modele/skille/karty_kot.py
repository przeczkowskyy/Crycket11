# -*- coding: utf-8 -*-
"""Strzelec Joker's Trick: bryły rudego kota gracza (model bez zmian) i strój błazna z banera: czapka z dwoma rogami i złotymi dzwonkami (kości „RogL”, „RogP”, żeby
mogły się kołysać), biała kryza, czerwono-niebieska kratka na kubraku, złote mankiety i dzwonki.
python -B modele/skille/karty_kot.py  → zrodla/pojedynek/Ataki/karty/DaneKota.luau. Przód postaci: +Z, w grze −Z. Zapis: cien_kot.zapisz()."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import b  # noqa: E402
from cien_kot import zapisz  # noqa: E402

CZERW, CZERW2, CZERW3, NIEB, NIEB2, NIEB3, ZLOTY, ZLOTY2, JASNY, BIEL, CIEN = "E23650", "AE1E3E", "FF7086", "2F6FE4", "1D479E", "6FB0FF", "FFC22E", "DE8A16", "FFF0B8", "FAF6FF", "CFC8EA"
PRZEMALUJ = {"Koszulka": NIEB2, "Koszulka rabek": ZLOTY2, "Rekaw": NIEB2, "Spodenki": CZERW2, "Nogawka": CZERW2}
ROG = (.34, 3.52, -.02)  # staw rogu czapki po lewej stronie kotka


def dzwonek(k, x, y, z, r):
    return [b(k, (x, y, z), (2 * r, 1.5 * r, 2 * r), ZLOTY, f=.3 * r), b(k, (x, y, z), (1.5 * r, 2 * r, 1.5 * r), ZLOTY, f=.3 * r), b(k, (x, y - .25 * r, z), (2.08 * r, .22 * r, 2.08 * r), ZLOTY2),
            b(k, (x, y - .45 * r, z + 1.0 * r), (.34 * r, .5 * r, .14 * r), "1B1625"), b(k, (x - .4 * r, y + .45 * r, z + .98 * r), (.4 * r, .4 * r, .12 * r), JASNY)]


def czapka():
    w = [b("Head", (0, 3.50, .02), (1.28, .20, 1.30), ZLOTY, f=.03), b("Head", (0, 3.52, .02), (1.32, .07, 1.34), JASNY)]  # opaska między uszami
    for s, k, (c1, c2, c3) in ((1, "RogL", (NIEB, NIEB2, NIEB3)), (-1, "RogP", (CZERW, CZERW2, CZERW3))):
        w.append(b("Head", (.32 * s, 3.66, 0), (.64, .26, 1.16), c2, f=.05))
        # róg z klocków: w górę, na bok i w dół, coraz cieńszy
        for i, (x, y, g, q) in enumerate(((.36, 3.86, .74, 0), (.62, 4.10, .72, 24), (.96, 4.20, .64, 0), (1.28, 4.08, .54, -34), (1.48, 3.82, .42, -62))):
            w.append(b(k, (x * s, y, -.04), (g, g * .92, g * 1.12), c1 if i % 2 == 0 else c2, r=(0, 0, q * s), f=.09))
            w.append(b(k, (x * s, y + g * .40, -.04), (g * .7, .09, g * .9), c3, r=(0, 0, q * s), f=.02))
        w += dzwonek(k, 1.54 * s, 3.46, -.04, .27)
    w += dzwonek("Head", 0, 3.50, .72, .13)
    return w


def stroj():
    w = czapka()
    T, N = "UpperTorso", 16
    for r, (y, rx, rz, g) in enumerate(((1.86, .98, .88, .13), (1.72, 1.10, .98, .15))):  # kryza: dwa rzędy fałd
        for i in range(N):
            a = 2 * math.pi * (i + .5 * r) / N
            x, z = rx * math.cos(a), rz * math.sin(a)
            ob = -math.degrees(math.atan2(rz * math.cos(a), -rx * math.sin(a)))
            w.append(b(T, (x * .84, y - .06 * (i % 2), z * .84), (.44, g, .56), BIEL if i % 2 else CIEN, r=(0, ob, 0), f=.03))
    for i in range(4):  # kratka na kubraku, z przodu i z tyłu
        for j in range(3):
            for z in (.555, -.555):
                w.append(b(T, (-.51 + .34 * i, 1.12 + .22 * j, z), (.33, .21, .05), CZERW if (i + j) % 2 else NIEB))
    for y in (1.52, 1.30):
        w += dzwonek(T, 0, y, .60, .085)
    w.append(b("LowerTorso", (0, .98, 0), (1.55, .15, 1.20), ZLOTY, f=.02))
    w += dzwonek("LowerTorso", 0, .96, .62, .11)
    for s in (1, -1):
        k, (c1, c2) = ("Left", (NIEB, CZERW)) if s > 0 else ("Right", (CZERW, NIEB))
        for i, y in enumerate((1.66, 1.54, 1.42)):  # rękaw w pasy
            w.append(b(k + "UpperArm", (.86 * s, y, 0), (.60 + .04 * (1 - i), .11, .60 + .04 * (1 - i)), c1 if i % 2 == 0 else c2, f=.02))
        w.append(b(k + "LowerArm", (.86 * s, 1.29, 0), (.54, .20, .54), c1, f=.02))
        w.append(b(k + "LowerArm", (.86 * s, 1.14, 0), (.66, .12, .66), ZLOTY, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.06, 0), (.60, .05, .60), JASNY))
        w.append(b(k + "UpperLeg", (.30 * s, .64, 0), (.605, .20, .63), c2, f=.02))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.63, .08, .65), ZLOTY))
        for x in (-.2, .0, .2):  # zęby z tyłu i z przodu kubraka
            for z in (.58, -.58):
                w.append(b("LowerTorso", ((.38 + x) * s, .83, z), (.18, .18 if x else .26, .05), c1 if x else c2))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .10, .05), "5A2408", r=(0, 0, 18 * s)))
    for c in w:  # ścięte brzegi (44 trójkąty zamiast 12) tylko na rogach czapki
        if max(c["s"]) < .5 or c["kosc"] not in ("RogL", "RogP"):
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("karty", "karty_kot.py", stroj(), PRZEMALUJ, bez={"Dekolt"}, dodatkowe=[("RogL", "Head", ROG), ("RogP", "Head", (-ROG[0], ROG[1], ROG[2]))])
