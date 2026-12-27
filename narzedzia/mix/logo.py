#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Logo gry z klocków: SCORE / ANIME GOALS / FOR ANIMALS (nazwa: Paweł, 27.12.2026, C-20).
PYTHONUTF8=1 python -B narzedzia/mix/logo.py [podgląd.png]     → assets/processed/Crycket11/C11Logo.png i pola liter dla zrodla/pierwsze/Wczytywanie.client.luau
Litery to Silkscreen (SIL OFL 1.1, narzedzia/podglad/czcionki) złożona z klocków 16 × 16; „SCORE” jest dwa razy większe, a jego „O” to piłka. Każda litera ma własne pole, więc na ekranie może wpaść osobno.
W pliku słowa stoją w trzech wierszach (najwyżej 1024 px), a na ekranie w jednym rzędzie: „SCORE”, a za nim dwa wiersze jeden nad drugim (RZAD)."""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(C11, "assets", "processed", "Crycket11", "C11Logo.png")
F = ImageFont.truetype(os.path.join(C11, "narzedzia", "podglad", "czcionki", "Silkscreen-Regular.ttf"), 8)
K = 16  # bok klocka w pliku
PRZERWA = 12  # między literami „SCORE” na ekranie
OBRYS, BOK, STUD = 8, 9, 5  # gruby obrys, wysokość ściany pod literą, wypustka nad nią
ATRAMENT = (36, 26, 78)
WIERSZE = [  # tekst, ile razy większy, barwy od góry do dołu
    ("SCORE", 2, ((255, 255, 255), (206, 240, 255), (128, 206, 255))),
    ("ANIME GOALS", 1, ((255, 246, 130), (255, 206, 44), (255, 128, 30))),
    ("FOR ANIMALS", 1, ((214, 255, 120), (112, 232, 84), (32, 178, 96))),
]
PILKA = ("....wkkkw....", "..wwwkkkwww..", ".wwwwwkwwwww.", ".wwwwwwwwwww.", "kkwwwkkkwwwkk", "kkwwkkkkkwwkk", "kwwwkkkkkwwwk", "wwwwwkkkwwwww", "wwwwwwwwwwwww", ".wkkwwwwkkww.", ".wwkkwwwkkww.", "..wwwwwkkww..", "....wwwkk....")


def piksele(tekst):  # → [(kolumna, tablica 0/1)], szerokość; wysokość wielkiej litery to pięć pikseli
    im = Image.new("L", (len(tekst) * 8 + 8, 14), 0)
    d = ImageDraw.Draw(im); d.fontmode = "1"; d.text((2, 0), tekst, font=F, fill=255)
    a = np.array(im) > 128
    w = np.flatnonzero(a.any(1)); a = a[w[0]:w[-1] + 1]
    k = np.flatnonzero(a.any(0)); a = a[:, k[0]:k[-1] + 1]
    o, od = [], None
    for x in range(a.shape[1] + 1):
        pelna = x < a.shape[1] and a[:, x].any()
        if pelna and od is None: od = x
        if not pelna and od is not None: o.append((od, a[:, od:x])); od = None
    return o, a.shape[1]


def mix(a, b, x): return tuple(np.asarray(a, float) * (1 - x) + np.asarray(b, float) * x)


def przejscie(b, x):  # trzy barwy od góry (0) do dołu (1)
    return mix(b[0], b[1], x * 2) if x < 0.5 else mix(b[1], b[2], x * 2 - 1)


def klocek(c):  # jeden klocek: światło z góry i z lewej, cień na dole i z prawej, wąska fuga
    w = np.empty((K, K, 3)); w[:] = c
    w[:3] = mix(c, (255, 255, 255), 0.55); w[:, :2] = mix(c, (255, 255, 255), 0.30); w[:3, :2] = mix(c, (255, 255, 255), 0.75)
    w[-3:] = mix(c, ATRAMENT, 0.24); w[:, -1:] = mix(c, ATRAMENT, 0.34); w[-1:] = mix(c, ATRAMENT, 0.42)
    return w


def litera(a, ile, barwy):  # → obraz RGBA z obrysem; początek siatki klocków w (OBRYS, OBRYS + STUD)
    a = np.kron(a, np.ones((ile, ile), int)).astype(bool)
    h, s = a.shape
    H, S = h * K + 2 * OBRYS + STUD + BOK, s * K + 2 * OBRYS
    k, p = np.zeros((H, S, 3)), np.zeros((H, S), bool)
    y0, x0 = OBRYS + STUD, OBRYS
    for y in range(h - 1, -1, -1):
        c = przejscie(barwy, y / (h - 1))
        for x in np.flatnonzero(a[y]):
            Y, X = y0 + y * K, x0 + x * K
            if y == h - 1 or not a[y + 1, x]:  # ściana pod klockiem
                k[Y + K:Y + K + BOK, X:X + K] = mix(c, ATRAMENT, 0.44); p[Y + K:Y + K + BOK, X:X + K] = True
                k[Y + K + BOK - 3:Y + K + BOK, X:X + K] = mix(c, ATRAMENT, 0.58)
    for y in range(h):
        c = przejscie(barwy, y / (h - 1))
        for x in np.flatnonzero(a[y]):
            Y, X = y0 + y * K, x0 + x * K
            k[Y:Y + K, X:X + K] = klocek(c); p[Y:Y + K, X:X + K] = True
            if y == 0:  # wypustka na samym wierzchu litery
                k[Y - STUD:Y, X + 3:X + K - 3] = mix(c, ATRAMENT, 0.10); k[Y - STUD:Y - STUD + 2, X + 3:X + K - 3] = mix(c, (255, 255, 255), 0.6); p[Y - STUD:Y, X + 3:X + K - 3] = True
    return zObrysem(k, p)


def zObrysem(k, p):
    o = nd.binary_dilation(p, np.ones((2 * OBRYS - 1, 2 * OBRYS - 1), bool))
    w = np.zeros((*p.shape, 4), np.uint8)
    w[o] = (*ATRAMENT, 255)
    w[p, :3] = np.clip(k[p] + 0.5, 0, 255)
    w[~o, :3] = ATRAMENT  # pod przezroczystym ta sama barwa, żeby przy skalowaniu nie było jasnej obwódki
    return w


def pilka(bok):  # „O” ze SCORE; bok w klockach
    n = len(PILKA); q = bok * K // n  # piksel piłki
    H, S = bok * K + 2 * OBRYS + STUD + BOK, bok * K + 2 * OBRYS
    k, p = np.zeros((H, S, 3)), np.zeros((H, S), bool)
    m = (bok * K - n * q) // 2
    y0, x0 = OBRYS + STUD + m, OBRYS + m
    for y, r in enumerate(PILKA):
        for x, z in enumerate(r):
            if z == ".": continue
            c = (52, 44, 78) if z == "k" else (255, 255, 255)
            if y >= 11 or (y >= 9 and (x <= 2 or x >= 10)): c = mix(c, (96, 110, 190), 0.38)
            elif y <= 1 and z == "w": c = (255, 255, 255)
            Y, X = y0 + y * q, x0 + x * q
            w = np.empty((q, q, 3)); w[:] = c
            w[:2] = mix(c, (255, 255, 255), 0.45); w[-1:] = mix(c, ATRAMENT, 0.22); w[:, -1:] = mix(c, ATRAMENT, 0.16)
            k[Y:Y + q, X:X + q] = w; p[Y:Y + q, X:X + q] = True
    d = np.zeros_like(p); d[BOK:] = p[:-BOK]
    k[d & ~p] = mix((150, 160, 214), ATRAMENT, 0.45)
    return zObrysem(k, p | d)


def main():
    pola, bloki, y = [], [], 0
    szer = max(piksele(t)[1] * ile for t, ile, _ in WIERSZE) * K + 2 * OBRYS
    for nr, (t, ile, barwy) in enumerate(WIERSZE):
        lit, s = piksele(t)
        x0 = (szer - 2 * OBRYS - s * ile * K) // 2 if nr else 0  # wiersze są prawie równe; większe słowo stoi od lewej
        wys = 0
        for i, (x, a) in enumerate(lit):
            b = pilka(5 * ile) if nr == 0 and i == 2 else litera(a, ile, barwy)
            if nr == 0 and i == 2 and a.shape[1] * ile * K + 2 * OBRYS != b.shape[1]:  # piłka jest okrągła, a litera węższa: środek w to samo miejsce
                dx = (a.shape[1] * ile * K + 2 * OBRYS - b.shape[1]) // 2
            else: dx = 0
            bloki.append((x0 + x * ile * K + dx, y, b)); pola.append([nr + 1, x0 + x * ile * K + dx, y, b.shape[1], b.shape[0]]); wys = max(wys, b.shape[0])
        y += wys + (2 if nr == 0 else 0)
    # piłka jest szersza od litery: następne litery odsuwają się, żeby pola się nie zakrywały
    for i in range(1, len(pola)):
        if pola[i][0] == pola[i - 1][0]:
            brak = pola[i - 1][1] + pola[i - 1][3] - pola[i][1]
            if brak > 0:
                for j in range(i, len(pola)):
                    if pola[j][0] == pola[i][0]:
                        pola[j][1] += brak; bloki[j] = (bloki[j][0] + brak, *bloki[j][1:])
    lewy = min(p[1] for p in pola)
    for i, p in enumerate(pola):
        p[1] -= lewy; bloki[i] = (bloki[i][0] - lewy, *bloki[i][1:])
    W, H = max(p[1] + p[3] for p in pola), y
    a = np.zeros((H, W, 4), np.uint8); a[..., :3] = ATRAMENT
    for x, yy, b in bloki: a[yy:yy + b.shape[0], x:x + b.shape[1]] = b
    assert W <= 1024 and H <= 1024, (W, H)
    Image.fromarray(a).save(OUT, optimize=True)
    x, rzad = 0, []  # miejsca na ekranie: litery „SCORE” co PRZERWA, reszta w swoich odstępach
    for nr, X, Y, s, w in pola:
        if nr == 1: rzad.append((x, 0)); x += s + PRZERWA
    wys1, dol = pola[0][4], pola[-1][4]
    x += 30 - PRZERWA
    rzad = [(q, (2 * dol - wys1) // 2) for q, _ in rzad] + [(x + p[1], (p[0] - 2) * dol) for p in pola if p[0] > 1]
    RW, RH = max(q[0] + p[3] for q, p in zip(rzad, pola)), 2 * dol
    print("logo %d × %d, %d KB, liter %d, na ekranie %d × %d" % (W, H, os.path.getsize(OUT) // 1024, len(pola), RW, RH))
    print("local LOGO = { W = %d, H = %d, { %s } } -- wiersz; x, y, szerokość, wysokość w C11Logo.png; x, y na ekranie (wypisuje narzedzia/mix/logo.py)" % (RW, RH, " }, { ".join(", ".join(map(str, (*p, *q))) for p, q in zip(pola, rzad))))
    if len(sys.argv) > 1:
        t = Image.new("RGB", (RW + 80, RH + 80), (72, 156, 240))
        for p, q in zip(pola, rzad):
            l = Image.fromarray(a[p[2]:p[2] + p[4], p[1]:p[1] + p[3]]); t.paste(l, (40 + q[0], 40 + q[1]), l)
        t.save(sys.argv[1])


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
