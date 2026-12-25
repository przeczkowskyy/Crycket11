# -*- coding: utf-8 -*-
"""Kłębek z kostek na piłkę Galaxy Yarn: trzy pasy włóczki w trzech tonach, każdy to osobna kość, więc nawijają się po kolei.
python -B modele/klebek.py  → zrodla/pojedynek/Ataki/klebek/DaneKlebka.luau"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

K, R = 0.22, 1.12  # bok kostki, promień kłębka (piłka ma 0,9)
BARWY = [("FFB0EE", "FF5CCE", "D22AA0"), ("E0B4FF", "B468FF", "7434D6"), ("AACEFF", "588EFF", "3048DC")]
OSIE = [(0.35, 0.90, 0.25), (0.88, -0.30, 0.37), (-0.25, -0.20, 0.95)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


m = Woksele(K)
for i in range(3):
    m.kosc("Pas%d" % (i + 1), "", (0, 0, 0), neon=True)
n = math.ceil(R / K) + 1
for x in range(-n, n):
    for y in range(-n, n):
        for z in range(-n, n):
            p = [(q + .5) * K for q in (x, y, z)]
            d = math.sqrt(dot(p, p))
            if R - 1.5 * K < d <= R:
                w = [q / d for q in p]
                i = max(range(3), key=lambda j: abs(dot(w, OSIE[j])) + (.10 if j == 0 else 0))
                s = dot(w, OSIE[(i + 1) % 3]) * R / K / 1.15  # zwoje biegną w poprzek drugiej osi
                m.pola["Pas%d" % (i + 1)][x, y, z] = BARWY[i][(0, 1, 2, 1)[math.floor(s) % 4]]
print(m.model("", plik=os.path.join(C11, "zrodla", "pojedynek", "Ataki", "klebek", "DaneKlebka.luau")), "trójkątów")
