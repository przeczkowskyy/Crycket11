# -*- coding: utf-8 -*-
"""Strzelec Glitch Break: bryły rudego kota gracza (model bez zmian) i strój z banera: cyjanowo-granatowe słuchawki z equalizerem, granatowa bluza z kapturem,
cyjanowe sznurki i paski, equalizer na piersi i na plecach.
python -B modele/skille/pixel_kot.py  → zrodla/pojedynek/Ataki/pixel/DaneKota.luau. Przód postaci: +Z, w grze −Z. Zapis: cien_kot.zapisz()."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import b  # noqa: E402
from cien_kot import zapisz  # noqa: E402

BLUZA, BLUZA2, BLUZA3, CYJAN, CYJAN2, CYJAN3, ROZ, CZARNY = "2E2250", "1E1538", "43336E", "4FE6FF", "1FA8E0", "C8FAFF", "FF3CAA", "140E28"
PRZEMALUJ = {"Koszulka": BLUZA, "Koszulka rabek": CYJAN2, "Rekaw": BLUZA, "Spodenki": BLUZA2, "Nogawka": BLUZA2}


def equalizer(w, kosc, os_, z, x0, y0, bok, krok, slupki, gl=.04):
    """słupki z kwadratów; os_: 'z' przód albo tył, 'x' bok słuchawki"""
    for i, n in enumerate(slupki):
        for j in range(n):
            u, y = x0 + i * krok, y0 + j * krok
            c = ROZ if j == n - 1 and n > 2 else (CYJAN if (i + j) % 2 else CYJAN2)
            p, s = ((u, y, z), (bok, bok, gl)) if os_ == "z" else ((z, y, u), (gl, bok, bok))
            w.append(b(kosc, p, s, c))


def stroj():
    w = []
    # słuchawki: pałąk nad głową, między uszami a czołem, i dwa kwadratowe nauszniki
    for x, y, sx, sy in ((0, 3.47, 1.30, .20), (.80, 3.40, .36, .22), (-.80, 3.40, .36, .22), (.98, 3.14, .20, .52), (-.98, 3.14, .20, .52)):
        w.append(b("Head", (x, y, .28), (sx, sy, .40), CYJAN, f=.05))
        w.append(b("Head", (x * 1.02, y + (.05 if abs(x) < .9 else 0), .28), (sx + .03, sy * .92, .16), CYJAN3 if abs(x) < .1 else CYJAN2, f=.02))
    for s in (1, -1):
        w.append(b("Head", (.97 * s, 2.66, .10), (.24, .86, .86), BLUZA2, f=.07))
        w.append(b("Head", (1.10 * s, 2.66, .10), (.16, .92, .92), CYJAN, f=.08))
        w.append(b("Head", (1.17 * s, 2.66, .10), (.08, .68, .68), CZARNY, f=.03))
        equalizer(w, "Head", "x", 1.215 * s, .10 - .20, 2.44, .115, .135, (2, 4, 3, 1))
        w.append(b("Head", (.42 * s, 3.03, .79), (.46, .12, .05), "5A2408", r=(0, 0, 25 * s)))  # groźne brwi
    # kaptur: gruby zwój na karku i barkach, z cyjanową podszewką
    for x, y, z, sx, sy, sz, ry in ((0, 1.76, -.70, 1.30, .42, .52, 0), (.72, 1.78, -.36, .42, .38, .70, 24), (-.72, 1.78, -.36, .42, .38, .70, -24), (.66, 1.76, .34, .34, .30, .62, -30), (-.66, 1.76, .34, .34, .30, .62, 30)):
        w.append(b("UpperTorso", (x, y, z), (sx, sy, sz), BLUZA3, r=(0, ry, 0), f=.09))
    w.append(b("UpperTorso", (0, 1.98, -.60), (1.02, .06, .34), CYJAN2, f=.02))
    for s in (1, -1):
        w.append(b("UpperTorso", (.34 * s, 1.80, .58), (.44, .12, .10), CYJAN, r=(0, 0, 26 * s), f=.02))  # brzeg kaptura w literę V
        w.append(b("UpperTorso", (.24 * s, 1.52, .60), (.09, .42, .07), CYJAN))
        w.append(b("UpperTorso", (.24 * s, 1.29, .60), (.13, .10, .10), CYJAN3))
        k = "Left" if s > 0 else "Right"
        w.append(b(k + "UpperArm", (.86 * s, 1.58, 0), (.61, .08, .61), CYJAN))
        w.append(b(k + "LowerArm", (.86 * s, 1.27, 0), (.52, .34, .52), BLUZA, f=.04))
        w.append(b(k + "LowerArm", (.86 * s, 1.10, 0), (.56, .12, .56), CYJAN, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.33, 0), (.54, .06, .54), ROZ))
        w.append(b(k + "UpperLeg", (.30 * s, .50, 0), (.61, .09, .63), CYJAN2))
        w.append(b(k + "UpperLeg", (.595 * s, .66, 0), (.03, .24, .16), ROZ))
    equalizer(w, "UpperTorso", "z", .555, -.27, 1.13, .115, .135, (1, 2, 3, 2, 1))
    equalizer(w, "UpperTorso", "z", -.565, -.48, 1.12, .14, .16, (1, 2, 3, 3, 2, 3, 1))
    return w


if __name__ == "__main__":
    zapisz("pixel", "pixel_kot.py", stroj(), PRZEMALUJ, bez={"Dekolt"})
