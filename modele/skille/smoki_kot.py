# -*- coding: utf-8 -*-
"""Strzelec Twin Dragons: bryły rudego kota gracza (model bez zmian) i strój z banera: czarna kurtka kung-fu ze złotą lamówką i zapinkami, złotym smokiem na piersi,
mankiety jadeitowy i karmazynowy, złoty pas z dwoma końcami (kość „Pas” powiewa).
python -B modele/skille/smoki_kot.py  → zrodla/pojedynek/Ataki/smoki/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import C11, b, zapisz  # noqa: E402

CZ, CZ2, CZ3 = "2E2638", "3C3248", "1E1828"
ZL, ZL2, ZL3, BIEL, JAD, JAD2, KAR, KAR2 = "FFD24A", "F0A02C", "B8701C", "FFF4DC", "2ED394", "0C7C62", "F43C40", "980F36"
PRZEMALUJ = {"Koszulka": CZ, "Koszulka rabek": ZL2, "Rekaw": CZ, "Spodenki": CZ3, "Nogawka": CZ3}
HAK = (.34, .98, .66)  # węzeł pasa


def stroj():
    w, T, P = [], "UpperTorso", "LowerTorso"
    # kurtka: stójka, listwa i trzy złote zapinki
    w += [b(T, (0, 1.44, .565), (1.40, .84, .06), CZ), b(T, (0, 1.44, -.565), (1.40, .84, .06), CZ), b(T, (0, 1.88, .06), (1.16, .20, 1.02), CZ2), b(T, (0, 1.98, .06), (1.18, .05, 1.04), ZL)]
    w.append(b(T, (0, 1.44, .61), (.13, .86, .05), ZL))
    for y in (1.70, 1.46, 1.22):
        w += [b(T, (0, y, .65), (.46, .08, .05), ZL2), b(T, (0, y, .67), (.13, .13, .06), ZL)]
        for s in (1, -1):
            w.append(b(T, (.25 * s, y, .65), (.12, .14, .05), ZL))
    # złoty smok na piersi: zawijas z klocków
    for x, y, r in ((.42, 1.74, 30), (.55, 1.68, -20), (.60, 1.55, -80), (.50, 1.44, 20), (.40, 1.34, 60), (.50, 1.24, -20), (.62, 1.22, 30)):
        w.append(b(T, (x, y, .61), (.17, .10, .05), ZL if r > 0 else ZL2, r=(0, 0, r)))
    w += [b(T, (.33, 1.72, .615), (.14, .14, .05), ZL), b(T, (.36, 1.83, .61), (.05, .12, .04), BIEL, r=(0, 0, -30))]
    # na plecach dwa smoki w kole: jadeit i karmazyn
    for i in range(16):
        a = math.tau * i / 16
        w.append(b(T, (.34 * math.cos(a), 1.44 + .34 * math.sin(a), -.61), (.16, .13, .05), (JAD if i < 8 else KAR) if i % 8 else ZL, r=(0, 0, math.degrees(a) + 90)))
    w += [b(T, (.10, 1.44, -.61), (.17, .17, .05), JAD), b(T, (-.10, 1.44, -.61), (.17, .17, .05), KAR)]
    # pas i poły
    w += [b(P, (0, 1.00, 0), (1.56, .22, 1.22), ZL), b(P, (0, .91, 0), (1.57, .05, 1.23), ZL3), b(P, (HAK[0], 1.00, .66), (.30, .30, .14), ZL2), b(P, (HAK[0], 1.00, .71), (.16, .16, .10), ZL)]
    K = "Peleryna1"
    for s, dl in ((1, .62), (-1, .50)):
        for j in range(4):
            q = (j + .5) / 4
            w.append(b(K, (HAK[0] + s * (.07 + .13 * q), HAK[1] - .06 - dl * q, HAK[2] + .02), (.17, dl / 4 + .03, .07), ZL if j < 3 else BIEL, r=(0, 0, 12 * s)))
    for s in (1, -1):
        w += [b(P, (.39 * s, .74, .53), (.72, .40, .07), CZ), b(P, (.39 * s, .74, -.53), (.72, .40, .07), CZ), b(P, (.74 * s, .74, 0), (.07, .40, 1.02), CZ2),
              b(P, (.39 * s, .55, .535), (.74, .06, .08), ZL), b(P, (.39 * s, .55, -.535), (.74, .06, .08), ZL), b(P, (.745 * s, .55, 0), (.08, .06, 1.04), ZL)]
        k = "Left" if s > 0 else "Right"
        J, J2 = (JAD, JAD2) if s > 0 else (KAR, KAR2)  # lewy mankiet jadeitowy, prawy karmazynowy
        w += [b(k + "UpperArm", (.90 * s, 1.60, 0), (.64, .46, .70), CZ, f=.04), b(k + "UpperArm", (.90 * s, 1.77, 0), (.68, .08, .74), ZL),
              b(k + "LowerArm", (.88 * s, 1.31, 0), (.68, .30, .74), J, f=.03), b(k + "LowerArm", (.88 * s, 1.14, 0), (.72, .07, .78), ZL), b(k + "LowerArm", (.88 * s, 1.47, 0), (.72, .07, .78), J2)]
        w += [b(k + "LowerLeg", (.30 * s, .40, 0), (.58, .10, .60), ZL2)]
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    for c in w:
        if max(c["s"]) < .6:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("smoki", "smoki_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, [(1.0, 1.0)], HAK)
    p = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "smoki", "DaneKota.luau")
    s = open(p, encoding="utf-8").read().replace("Peleryna1", "Pas").replace('"Pas", "UpperTorso"', '"Pas", "LowerTorso"')
    s = "\n".join(l for l in s.split("\n") if not l.startswith("\tczlony"))
    open(p, "w", encoding="utf-8", newline="\n").write(s)
