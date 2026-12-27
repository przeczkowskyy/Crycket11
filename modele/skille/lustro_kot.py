# -*- coding: utf-8 -*-
"""Strzelec Mirror Maze: bryły rudego kota gracza (model bez zmian) i strój iluzjonisty z banera: srebrny cylinder z fioletową wstążką, klejnotem i piórem
(kość „Kapelusz”, żeby mógł podskoczyć), wysoki srebrny kołnierz, płaszcz (kość „Plaszcz”), fioletowa kamizelka, klejnot pod szyją.
python -B modele/skille/lustro_kot.py  → zrodla/pojedynek/Ataki/lustro/DaneKota.luau. Przód postaci: +Z, w grze −Z. Zapis: cien_kot.zapisz()."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import b  # noqa: E402
from cien_kot import zapisz  # noqa: E402

SREBRO, SREBRO2, SREBRO3, BIEL, FIOL, FIOL2, FIOL3, KLEJ, KLEJ2, ZLOTY, ZLOTY2 = "D3D8EE", "A6ACD0", "7F84B4", "F6F8FF", "7A3FCC", "4A2196", "B57CFF", "C24DFF", "F0B4FF", "FFC94A", "D9932A"
PRZEMALUJ = {"Koszulka": FIOL2, "Koszulka rabek": FIOL, "Rekaw": SREBRO, "Spodenki": FIOL2, "Nogawka": FIOL2}
KAP, PLA = (0, 3.50, -.02), (0, 1.82, -.60)


def klejnot(k, x, y, z, r):  # romb w złotej oprawie, od przodu
    return [b(k, (x, y, z), (1.9 * r, 1.9 * r, .06), ZLOTY, r=(0, 0, 45)), b(k, (x, y, z + .04), (1.4 * r, 1.4 * r, .06), KLEJ, r=(0, 0, 45)), b(k, (x - .22 * r, y + .3 * r, z + .08), (.5 * r, .5 * r, .03), KLEJ2, r=(0, 0, 45))]


def cylinder():
    K, w = "Kapelusz", []
    w += [b(K, (0, 3.60, -.02), (1.86, .10, 1.90), SREBRO, f=.03), b(K, (0, 3.60, -.02), (2.30, .10, 1.30), SREBRO, f=.03), b(K, (0, 3.55, -.02), (1.80, .06, 1.80), SREBRO3)]
    for s in (1, -1):  # rondo zawija się w górę po bokach
        w.append(b(K, (1.20 * s, 3.68, -.02), (.16, .16, 1.10), BIEL, r=(0, 0, 24 * s), f=.02))
    w.append(b(K, (0, 3.79, -.02), (1.24, .30, 1.24), FIOL, f=.02))
    w.append(b(K, (0, 3.92, -.02), (1.27, .05, 1.27), FIOL3))
    w += [b(K, (0, 4.13, -.02), (1.18, .38, 1.18), SREBRO, f=.03), b(K, (0, 4.45, -.02), (1.26, .28, 1.26), SREBRO, f=.03), b(K, (0, 4.62, -.02), (1.34, .10, 1.34), BIEL, f=.02)]
    for s in (1, -1):  # prążki
        for z in (.61, -.65):
            w.append(b(K, (.30 * s, 4.25, z), (.12, .58, .05), SREBRO2))
    w += klejnot(K, 0, 3.80, .64, .17)
    for i, (x, y, z, dl, q) in enumerate(((-.66, 3.98, -.10, .44, 28), (-.84, 4.26, -.18, .46, 38), (-1.10, 4.52, -.26, .42, 56), (-1.38, 4.66, -.32, .34, 78))):  # pióro
        g = (.20, .30, .28, .18)[i]
        w.append(b(K, (x, y, z), (g, dl, .16), FIOL if i % 2 else KLEJ, r=(0, 0, q), f=.02))
        w.append(b(K, (x, y, z), (.05, dl, .19), KLEJ2, r=(0, 0, q)))
    return w


def stroj():
    w = cylinder()
    T = "UpperTorso"
    # kołnierz: srebro na zewnątrz, fiolet w środku
    w += [b(T, (0, 2.02, -.86), (1.50, .62, .09), SREBRO, r=(-16, 0, 0), f=.02), b(T, (0, 2.03, -.80), (1.36, .54, .05), FIOL, r=(-16, 0, 0)), b(T, (0, 2.32, -.95), (1.58, .08, .12), BIEL, r=(-16, 0, 0))]
    for s in (1, -1):
        w += [b(T, (.98 * s, 2.00, -.34), (.09, .56, .98), SREBRO, r=(0, 10 * s, -26 * s), f=.02), b(T, (.94 * s, 2.00, -.34), (.05, .48, .90), FIOL, r=(0, 10 * s, -26 * s)),
              b(T, (1.10 * s, 2.27, -.34), (.12, .08, 1.02), BIEL, r=(0, 10 * s, -26 * s)),
              b(T, (.80 * s, 1.86, .46), (.50, .16, .34), SREBRO, r=(0, 0, 14 * s), f=.02), b(T, (.98 * s, 2.02, .32), (.12, .30, .24), BIEL, r=(0, 0, -30 * s))]
        # poły płaszcza z przodu, złoty brzeg
        w += [b(T, (.44 * s, 1.36, .57), (.34, .84, .08), SREBRO), b(T, (.27 * s, 1.36, .59), (.05, .84, .08), ZLOTY), b(T, (.40 * s, 1.60, .62), (.22, .26, .05), BIEL, r=(0, 0, 20 * s))]
        k = "Left" if s > 0 else "Right"
        w += [b(k + "UpperArm", (.86 * s, 1.68, 0), (.66, .16, .66), BIEL, f=.02), b(k + "UpperArm", (.86 * s, 1.50, 0), (.60, .14, .60), SREBRO),
              b(k + "LowerArm", (.86 * s, 1.27, 0), (.56, .20, .56), SREBRO), b(k + "LowerArm", (.86 * s, 1.12, 0), (.68, .15, .68), FIOL, f=.02), b(k + "LowerArm", (.86 * s, 1.20, 0), (.71, .04, .71), ZLOTY),
              b(k + "UpperLeg", (.30 * s, .62, 0), (.60, .16, .62), FIOL2), b(k + "UpperLeg", (.30 * s, .49, 0), (.63, .08, .65), SREBRO)]
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .10, .05), "5A2408", r=(0, 0, 18 * s)))
    w += klejnot(T, 0, 1.72, .66, .20)
    for y in (1.40, 1.22):
        w.append(b(T, (0, y, .58), (.09, .09, .06), ZLOTY))
    w.append(b("LowerTorso", (0, .98, 0), (1.52, .13, 1.18), ZLOTY2))
    w += klejnot("LowerTorso", 0, .98, .61, .11)
    # płaszcz na plecach: trzy pasy klinów rozszerzają się w dół, zęby na dole, wielki klejnot pośrodku
    P = "Plaszcz"
    for i, (y, sz) in enumerate(((1.62, 1.30), (1.24, 1.50), (.86, 1.72))):
        w.append(b(P, (0, y, -.68 - .05 * i), (sz, .40, .08), SREBRO if i % 2 == 0 else BIEL, f=0))
        for s in (1, -1):
            w.append(b(P, ((sz / 2 + .01) * s, y, -.67 - .05 * i), (.08, .40, .12), FIOL))
    for i in range(5):
        w.append(b(P, (-.70 + .35 * i, .58, -.80), (.24, .24, .08), FIOL if i % 2 == 0 else SREBRO))
    w += [b(P, (0, 1.24, -.80), (.52, .52, .05), ZLOTY, r=(0, 0, 45)), b(P, (0, 1.24, -.83), (.40, .40, .05), FIOL, r=(0, 0, 45)), b(P, (-.06, 1.31, -.86), (.14, .14, .03), KLEJ2, r=(0, 0, 45))]
    for c in w:  # ścięte brzegi tylko na dużych klockach cylindra i kołnierza
        if max(c["s"]) < 1.1:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("lustro", "lustro_kot.py", stroj(), PRZEMALUJ, bez={"Dekolt"}, dodatkowe=[("Kapelusz", "Head", KAP), ("Plaszcz", "UpperTorso", PLA)])
