# -*- coding: utf-8 -*-
"""Strzelec Typhoon Drill: bryły rudego kota gracza (model bez zmian) i strój mistrza wiatru z banera: morska opaska ze spiralą i długimi końcami,
biało-morskie kimono, pas z okrągłą klamrą i biała szarfa na plecach.
python -B modele/skille/wir_kot.py  → zrodla/pojedynek/Ataki/wir/DaneKota.luau. Zapis robi kraken_kot.zapisz (przód postaci: +Z, w grze −Z).
Opaska („Korona”) i człony szarfy to osobne kości: opaska może się zsunąć, szarfę układa Kot.luau."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kraken_kot import zapisz  # noqa: E402
from lod_kot import b  # noqa: E402

BIEL, BIEL2, BIEL3 = "FAFFFF", "D6EEF2", "A9D6DE"
MOR, MOR2, MOR3, MIETA = "14AFA2", "0C8584", "075660", "7DF2DE"
PRZEMALUJ = {"Koszulka": BIEL, "Koszulka rabek": MOR2, "Rekaw": BIEL, "Spodenki": MOR3, "Nogawka": MOR3}
BEZ = {"Dekolt"}
CZLONY = [(.42, .92), (.42, 1.00), (.40, 1.10), (.36, 1.22)]  # człon szarfy: długość, szerokość obu końców razem
HAK = (0, 1.78, -.62)


def spirala(k, x, y, z, s, m=1):
    """okrągłe godło wiatru z kostek: jasny krążek, morski pierścień, jasny środek z ogonkiem"""
    w = [b(k, (x, y, z), (.40 * s, .26 * s, .05), BIEL), b(k, (x, y, z), (.26 * s, .40 * s, .05), BIEL),
         b(k, (x, y, z + .02), (.27 * s, .27 * s, .05), MOR2), b(k, (x, y, z + .04), (.13 * s, .13 * s, .05), BIEL),
         b(k, (x + .10 * s * m, y - .045 * s, z + .04), (.10 * s, .05 * s, .05), BIEL)]
    return w


def opaska():
    K, w = "Korona", []
    w.append(b(K, (0, 3.10, 0), (1.76, .32, 1.70), MOR, f=.03))
    w.append(b(K, (0, 2.96, 0), (1.79, .07, 1.73), MOR3))
    w.append(b(K, (0, 3.24, 0), (1.79, .06, 1.73), MIETA))
    w += spirala(K, 0, 3.12, .87, 1.30)
    for s in (1, -1):
        w.append(b(K, (.40 * s, 3.10, .86), (.05, .20, .04), MIETA))
    # węzeł z tyłu i dwa długie końce, które wiatr odchyla w bok
    w.append(b(K, (-.30, 3.10, -.92), (.34, .34, .22), MOR2, f=.05))
    for (x, y, z, dl, r, c) in ((-.66, 3.20, -1.00, .52, 14, MOR), (-1.12, 3.26, -1.08, .50, 2, MOR2), (-1.56, 3.18, -1.14, .46, -20, MOR), (-1.92, 2.98, -1.18, .34, -34, MIETA),
                                (-.62, 2.94, -1.00, .50, -24, MOR2), (-1.02, 2.72, -1.06, .48, -32, MOR), (-1.42, 2.54, -1.10, .42, -14, MOR2), (-1.76, 2.50, -1.12, .30, 4, MIETA)):
        w.append(b(K, (x, y, z), (dl, .24, .08), c, r=(0, 8, r)))
    return w


def stroj():
    w = opaska()
    # szarfa wokół szyi
    for x, z, sz, ob in ((0, -.74, .92, 0), (.58, -.56, .58, -42), (-.58, -.56, .58, 42), (.82, -.04, .62, -84), (-.82, -.04, .62, 84), (.52, .50, .50, 40), (-.52, .50, .50, -40)):
        w.append(b("UpperTorso", (x, 1.90, z), (sz, .24, .20), BIEL2, r=(0, ob, 0), f=.04))
        w.append(b("UpperTorso", (x * 1.02, 1.79, z * 1.02), (sz + .02, .07, .22), MOR, r=(0, ob, 0)))
    # kołnierz kimona skrzyżowany na piersi
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        z = .575 if s > 0 else .555
        w.append(b("UpperTorso", (.20 * s, 1.50, z), (.17, .84, .07), MOR, r=(0, 0, -30 * s)))
        w.append(b("UpperTorso", (.30 * s, 1.54, z - .015), (.07, .84, .07), MIETA, r=(0, 0, -30 * s)))
        w.append(b("UpperTorso", (.50 * s, 1.20, .565), (.16, .06, .04), MOR2))  # fala na połach
        w.append(b("UpperTorso", (.42 * s, 1.26, .565), (.06, .12, .04), MOR2))
        # szerokie rękawy z morskim brzegiem, owijki na łapach
        w.append(b(k + "UpperArm", (.90 * s, 1.68, 0), (.60, .40, .66), BIEL, f=.05))
        w.append(b(k + "UpperArm", (.92 * s, 1.49, 0), (.66, .10, .72), MOR, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.20, 0), (.52, .26, .52), MOR2, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.20, 0), (.54, .06, .54), MIETA))
        w.append(b(k + "UpperLeg", (.30 * s, .47, 0), (.62, .09, .64), MIETA))
        w.append(b("LowerTorso", (.44 * s, .76, .04), (.52, .36, 1.14), BIEL, r=(0, 0, 8 * s)))  # poły pod pasem
        w.append(b("LowerTorso", (.47 * s, .57, .04), (.55, .08, 1.18), MOR, r=(0, 0, 8 * s)))
        w.append(b("Head", (.42 * s, 2.86, .79), (.44, .10, .05), "5A240C", r=(0, 0, 18 * s)))
    w.append(b("LowerTorso", (0, 1.01, 0), (1.52, .22, 1.18), MOR2, f=.02))
    w.append(b("LowerTorso", (0, 1.09, 0), (1.54, .05, 1.20), MIETA))
    w += spirala("LowerTorso", 0, 1.01, .63, 1.15)
    for x, r in ((-.42, -10), (-.56, -22)):  # końce pasa
        w.append(b("LowerTorso", (x, .72, .62), (.14, .44, .06), MOR if r > -20 else MOR2, r=(0, 0, r)))
    # dwa końce szarfy na plecach: biel z morskimi falami i brzegiem
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        y, q = HAK[1] - dl / 2, sz / 2 - .07
        for s in (1, -1):
            x = HAK[0] + s * (.07 + q / 2)
            w.append(b(k, (x, y, HAK[2]), (q, dl + .03, .08), BIEL if i % 2 else BIEL2))
            w.append(b(k, (HAK[0] + s * (sz / 2), y, HAK[2]), (.08, dl + .03, .11), MOR))
            w.append(b(k, (x - .06 * s, y + .06, HAK[2] - .05), (.17, .07, .03), MOR))
            w.append(b(k, (x + .02 * s, y - .02, HAK[2] - .05), (.07, .17, .03), MOR))
            if i == 3:
                w.append(b(k, (x, HAK[1] - dl, HAK[2]), (q + .10, .12, .11), MOR2))
    return w


if __name__ == "__main__":
    zapisz("wir", "wir_kot.py", stroj(), PRZEMALUJ, BEZ, CZLONY, HAK)
