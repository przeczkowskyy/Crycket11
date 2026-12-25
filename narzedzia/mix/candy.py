#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas candy (pas 3): lukier, biszkopt, wata cukrowa, sześć barw tęczy oraz obrazki lizaków i kociego pierniczka.

python -B narzedzia/mix/candy.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixCandy.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasCandy.luau
"""
from rysuj import *
atlas("C11AMixCandy", "MieszankaAtlasCandy", h("b69ef4"))

MALINA = rampa("ff9ec4 ff70a8 ee4a8e cc3480 9e2874 70205e")
LILA = rampa("eee2ff dac8ff c2a6fa a688e8 8468c8 624a9e")
JAGODA = rampa("ae90f6 9474e8 785acc 6046b0 4a3492 362470")  # ciemny fiolet: doły murów, cokoły, spody wysp
MIETA = rampa("d6fff0 aef6dc 7ce6c4 52ccb0 3ca49c 347a86")
NIEBO = rampa("ccf0ff a2dcff 74c2fc 529ee8 4078c6 34569a")
PIERNIK = rampa("eab07c d89258 be7642 9a5836 764234 522e36")
WAFEL = rampa("ffeab4 f8d088 e8b264 cc8e48 a46a3e 784836")
LIMONKA = rampa("d2f890 a8ea74 78d664 50ba5c 389458 2c6c54")
WATA_R, WATA_N, WATA_M = rampa("ffe0ee ffc0de ffa0cc f080b6 ca60a0 96488c"), rampa("d4f2ff b0e0ff 8accff 68aaee 5084ce 405ea2"), rampa("dcfff2 bcf8e2 92eccc 68d2b8 4eaca6 427e8e")
ZIEMIA = rampa("e2d2ff cebaff b69ef4 9c84e0 8068c2 624c9c")  # lukier jagodowy
skory([("biel", BIEL, "p", 1, 0), ("krem", KREM, "p", 1, 0), ("wafel", WAFEL, "c", 2, 0), ("piernik", PIERNIK, "k", 2, 0),
       ("malina", MALINA, "p", 2, 0), ("roz", rampa("ffd6e8 ffb6d6 ff92c2 ea70aa c0528e 8a3c76"), "p", 2, 0), ("lila", LILA, "p", 2, 0), ("jagoda", JAGODA, "p", 2, 0),
       ("mieta", MIETA, "p", 2, 0), ("niebo", NIEBO, "p", 2, 0), ("limonka", LIMONKA, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0), ("pomar", POMAR, "p", 2, 0),
       ("wata_r", WATA_R, "l", 2, 0), ("wata_l", LILA, "l", 2, 1), ("wata_n", WATA_N, "l", 2, 0), ("wata_m", WATA_M, "l", 2, 0),
       ("puch_r", WATA_R, "l", 1, 0), ("puch_l", LILA, "l", 1, 0), ("puch_n", WATA_N, "l", 1, 0), ("puch_m", WATA_M, "l", 1, 0),
       ("taras", ZIEMIA, "l", 2, 0), ("taras2", JAGODA, "l", 1, 0)])
wierzchy()
boisko(rampa("ffc6e0 fba8ce f79cc7 ee8dbb c4649a 924c86"), rampa("fcb4d4 f094c0 ea88b8 de7aac b4588e 864680"), rampa("fff6fa ffe8f2 ffd6e8 f6b8d4 da94b8 a86c98"),
       "faa048 fff6e8 7e7696 fad48e 96c4f6 ce9464".split(), "48d6b2 ffc440 7a54e2 fffaf4 f04a8e".split())

# ziemia: spokojny lukier, a na niektórych polach posypka
moj("ziemia1", trawnik(ZIEMIA, 3), "pole", 2); moj("ziemia2", trawnik(ZIEMIA, 8, 2), "pole", 2)
a = trawnik(ZIEMIA, 5, 0)
for (x, y, w, d), k in zip(((2, 2, 2, 1), (10, 3, 1, 2), (5, 10, 1, 2), (12, 11, 2, 1)), (BIEL[0], ROZ[1], MIETA[1], ZLOTO[1])): pr(a, x, y, x + w - 1, y + d - 1, k)
moj("posypka", a, "pole", 2)

def lizak(n, r):  # tarcza 7.5 × 7.5 studa: kwadratowa spirala z małych klocków 2 × 2 piksele
    M, biale, x, y, d = 15, set(), 7, 7, 0
    biale.add((x, y))
    for i, dl in enumerate((2, 2, 4, 4, 6, 6, 8, 8, 10, 10, 11)):
        dx, dy = ((1, 0), (0, 1), (-1, 0), (0, -1))[i % 4]
        for _ in range(dl): x += dx; y += dy; biale.add((x, y))
    a = pusty(2 * M, 2 * M)
    for i in range(M):
        for j in range(M):
            if min(i, M - 1 - i) + min(j, M - 1 - j) < 4: continue
            q, t = (BIEL, 0) if (i, j) in biale else (r, 3 if min(i, j, M - 1 - i, M - 1 - j) == 0 else 2)
            pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, q[t]); pt(a, 2 * i + 1, 2 * j + 1, q[t + 1] if q is r else mie(q[1], q[2], .5))
            if q is r: pt(a, 2 * i, 2 * j, q[t - 1])
    zapisz(n, a, "wycinanka")
lizak("lizak_r", MALINA); lizak("lizak_n", NIEBO); lizak("lizak_l", rampa("ccaafc ac82f4 9a6cee 7c50d4 5c3aa8 40287c"))

KOT_P = [  # lewa połowa pierniczka: b ciasto, w lukier, k oczy, n nos, p policzki, r i g guziki
    "...ww.......", "..wbbw......", "..wbbbw.....", "..wbbbbwwwww", "..wbbbbbbbbb", ".wbbbbbbbbbb", ".wbbbbbbbbbb", ".wbbbwkbbbbb", ".wbbbkkbbbbb", ".wbbbkkbbbnn",
    ".wbppbbbbwbw", ".wbppbbbbbww", "..wbbbbbbbbb", "...wwbbbbbbb", ".wwwbbwwwwww", "wbbbbbbbbbbb", "wbbbbbbbbbrr", "wbbbbbbbbbrr", ".wwwbbbbbbbb", "...wbbbbbbbb", "...wbbbbbbgg", "...wbbbbbbgg", "...wbbbbbbbb", "...wbbbbbbbb", "...wbbbwwwww", "...wwwww....", "...wbbbw....", "...wwwww...."]
kl = {"b": PIERNIK[2], "w": BIEL[0], "k": GRAFIT[4], "n": MALINA[1], "p": rampa("f09a90")[0], "r": MALINA[2], "g": MIETA[2]}
w = [".." + q + q[::-1] + ".." for q in KOT_P]
w = ["." * 28] + w + ["." * 28]
pelne = {(x, y) for y, q in enumerate(w) for x, c in enumerate(q) if c != "."}
a = pusty(28, len(w))
for y, q in enumerate(w):
    for x, c in enumerate(q):
        if c != ".":
            k = kl[c]
            if c == "b": k = PIERNIK[1] if (x * 5 + y * 3) % 17 == 0 else PIERNIK[3] if (x * 3 + y * 7) % 19 == 0 else k
            pt(a, x, y, k, False)
        elif any((x + i, y + j) in pelne for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): pt(a, x, y, PIERNIK[3], False)  # brzeg ciasta dookoła lukru
zapisz("piernik_kot", a, "wycinanka")
def z_klockow(n, wiersze, kl):  # obrazek z małych klocków 2 × 2 piksele; kl: znak → rampa
    a = pusty(2 * len(wiersze[0]), 2 * len(wiersze))
    for j, q in enumerate(wiersze):
        for i, c in enumerate(q):
            if c in kl: pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, kl[c][2]); pt(a, 2 * i, 2 * j, kl[c][1]); pt(a, 2 * i + 1, 2 * j + 1, kl[c][3])
    zapisz(n, a, "wycinanka")
z_klockow("brama_tortu", ["...PPPPPP...", "..PPDDDDPP..", ".PPDDDDDDPP.", ".PDDDDDDDDP.", "PPDDDDDDDDPP", "PPDDDDDDDDPP", "PPDDDDDZDDPP", "PPDDDDDDDDPP", "PPDDDDDDDDPP", "PPDDDDDDDDPP", "PPDDDDDDDDPP"], {"P": PIERNIK, "D": JAGODA, "Z": ZLOTO})
z_klockow("lapa", ["..ZZ.ZZ..", "..ZZ.ZZ..", "ZZ.....ZZ", "ZZ.ZZZ.ZZ", "..ZZZZZ..", ".ZZZZZZZ.", ".ZZZ.ZZZ."], {"Z": ZLOTO})
z_klockow("okno", [".BBBB.", "BNNNNB", "BNNNNB", "BBBBBB", "BNNNNB", "BNNNNB", "BBBBBB"], {"B": BIEL, "N": NIEBO})
zloz()
nastroje()
