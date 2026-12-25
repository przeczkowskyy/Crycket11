#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Mały obrazek cegiełek dla modeli z kostek (modele/woksele.py): spoiny i drobne piksele, bez barwy. Powtarza się na całym modelu.

python -B narzedzia/mix/cegielki.py  → assets/processed/Crycket11/C11Cegielki.png (256 × 256; 16 × 16 kostek, kostka = 4 × 4 piksele wzoru)
Potem: tools/asset_wgraj_serie.py C11Cegielki, a numer obrazu wpisuje się w zrodla/pojedynek/Wspolne/Cegielki.luau.
"""
import os, random
import numpy as np
from PIL import Image

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
N, S = 64, 4  # pikseli wzoru na bok, powiększenie
W, H = 16, 8  # cegiełka: 4 × 2 kostki, kostka to 4 × 4 piksele
SRODEK, JASNY, SPOINA, KROPKA = .985, 1.0, .925, .96  # spoiny ledwo widać: na jasnej twarzy nie mogą konkurować z oczami. Te same liczby w Zwierzaki/Siatka.luau


def rysuj():
    a, R = np.full((N, N), SRODEK), random.Random(7)
    for y in range(N):
        rz = y // H
        for x in range(N):
            u, v = (x + (W // 2) * (rz % 2)) % W, y % H
            if v == H - 1 or u == W - 1:
                a[y, x] = SPOINA
            elif v == 0 or u == 0:
                a[y, x] = JASNY
    for _ in range(N * N // 64):  # drobne piksele 2 × 2: pół kostki
        x, y = R.randrange(N // 2) * 2, R.randrange(N // 2) * 2
        if x < 12 and y < 6:  # środek pierwszej cegiełki zostaje gładki: stąd biorą barwę gładkie ścianki (Cegielki.GLADKO)
            continue
        for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            if a[y + dy, x + dx] == SRODEK:
                a[y + dy, x + dx] = KROPKA
    return a


if __name__ == "__main__":
    a = rysuj()
    k = np.stack([a, a * np.where(a == SPOINA, .98, 1), np.minimum(1, a * np.where(a == SPOINA, 1.03, 1))], 2)  # spoina lekko w fiolet
    wy = os.path.join(C11, "assets", "processed", "Crycket11", "C11Cegielki.png")
    Image.fromarray((k * 255 + .5).astype(np.uint8)).resize((N * S, N * S), Image.NEAREST).save(wy, optimize=True)
    print(os.path.basename(wy), "średnia jasność %.3f" % a.mean())
