#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas placu z klocków w pixel arcie (rysowanie i układanie: mix/rysuj.py).

python -B narzedzia/mieszanka_atlas.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMix.png i zrodla/wspolne/MieszankaAtlas.luau
Potem: tools/asset_wgraj_serie.py C11AMix, a numer obrazu wpisuje się na końcu Mieszanka.luau.
Nowa barwa klocka: dopisz wiersz w SKORY (nazwa, rampa, materiał p/q/d/l/k/c/t/f/g, który ton jest bazą, przesunięcie klucza barwy).
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "mix"))
from rysuj import *
atlas("C11AMix", "MieszankaAtlas")

# ---------------------------------------------------------------- piłka, siatka bramki, kwiaty, kępy, flaga
zapisz("m_biel", gladkie(BIEL, 2, 1)); zapisz("m_grafit", gladkie(GRAFIT, 4))  # piłka
a = pusty(k=h("2c54b0"))
for q in range(N):
    for p in (4, 12): pt(a, q, p, h("20408c")); pt(a, p, q, h("20408c"))
for q in range(N):
    for p in (3, 11): pt(a, q, p, BIEL[1]); pt(a, p, q, BIEL[1])
zapisz("siatka", a)
kwiatek("kw_biel", BIEL); kwiatek("kw_roz", ROZ, True); kwiatek("kw_zloto", ZLOTO, True); kwiatek("kw_fiolet", FIOLET)
kl = {"a": TRAWA[0], "b": TRAWA[1], "c": TRAWA[3], "d": TRAWA[4]}
rysunek("kepa1", ["...a.......a....", "...a...a...ab...", "a..ab..a..ab..a.", "ab..b..ab.ab.ab.", ".b..bb.ab.b..b..", ".bc.bb.bb.bc.bc.", ".cc.bc.bc.cc.cc.", "..cc.cc.cccd.cd.", "..cd.cdcd.cdcd.."], kl)
rysunek("kepa2", ["......a......", ".a....ab...a.", ".ab...bb..ab.", "..bb..bc..bc.", "..bc.bc..bc..", "...ccbc.bcd..", "....cdcdcd..."], kl)
rysunek("flaga", ["aaaaaa..........", "abbbbbbbbb......", "abbbbbbbbbbbbb..", "abbbbbbbbbbbbbbb", "abbbbbbbbbbbbbc.", "bbbbbbbbbbccc...", "bbbbbccccc......", "bccccc..........", "cc.............."], {"a": ZLOTO[0], "b": ZLOTO[2], "c": ZLOTO[4]})

# ---------------------------------------------------------------- skóry klocków i wierzchy
SKORY = [("czerw", CZERW, "p", 2, 0), ("blekit", BLEKIT, "p", 2, 0), ("ziel", ZIEL, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0), ("fiolet", FIOLET, "p", 2, 0),
         ("biel", BIEL, "p", 1, 0), ("grafit", GRAFIT, "p", 2, 0), ("atrament", ATRAMENT, "p", 2, 0), ("roz", ROZ, "p", 2, 0), ("pomar", POMAR, "p", 2, 0),
         ("krem", KREM, "c", 1, 0), ("drewno", DREWNO, "d", 2, 0), ("morski", MORSKI, "d", 1, 0), ("lila", FIOLET, "d", 1, 0),
         ("lisc", LISC, "l", 2, 0), ("lisc2", LISC2, "l", 2, 0), ("sad", SAD, "l", 2, 0), ("igla", IGLA, "l", 2, 0), ("wisnia", WISNIA, "l", 2, 0), ("wisnia2", WISNIA2, "l", 2, 0), ("kamien", KAMIEN, "k", 1, 0),
         ("futro", ZLOTO, "f", 2, 1), ("pregi", ZLOTO, "g", 2, 2), ("jasne", JFUTRO, "f", 1, 0),
         ("t_czerw", CZERW, "t", 2, 1), ("t_ziel", ZIEL, "t", 2, 1), ("t_blekit", BLEKIT, "t", 2, 1), ("t_biel", BIEL, "t", 1, 1)]
SKORY += [("z%d" % (i + 1), r, "q", 2, 0) for i, r in enumerate(ZAGRODY)]
skory(SKORY)
wierzchy()

# ---------------------------------------------------------------- ziemia
moj("trawa1", murawa(TRAWA, 11, WSZ), "pole", 2); moj("trawa2", murawa(TRAWA, 14, WSZ[1:], 1), "pole", 2); moj("trawa3", murawa(TRAWA, 13, WSZ[1:3], 2), "pole", 2)
moj("pasA", murawa(JASNA, 51, WSZ), "pole", 2); moj("pasB", murawa(CIEMNA, 61, WSZ), "pole", 2)
moj("laka1", murawa(TRAWA, 41, (), 0, [ROZ, BIEL]), "pole", 2); moj("laka2", murawa(TRAWA, 47, (), 0, [ZLOTO, FIOLET]), "pole", 2)
for i in range(2): moj("bruk%d" % (i + 1), chodnik(30 + 2 * i), "pole", 2)
a = pusty()  # podłoga zagrody, neutralna: płytki 1 × 1 pole w szachownicę
for y in range(N):
    for x in range(N):
        u, v, t = x % 8, y % 8, (x // 8 + y // 8) % 2
        q = (.99 if t == 0 else .965) * (1 if u and v and u < 7 and v < 7 else .92 if u == 7 or v == 7 else 1.03)  # spokojna: zwierzaki mają się od niej odcinać
        pt(a, x, y, tuple(min(255, int(255 * q * m)) for m in ((1, 1, 1) if q > .9 else (.98, .97, 1.04))))
moj("posadzka", a, "pole", 2)

# pola skór, z których plac nie korzysta (sprawdzone też dla zagród 22 × 24); Mieszanka.bok zastępuje brakujące sąsiednim
NIE = {
    "2b": "atrament fiolet pomar t_biel t_blekit t_czerw t_ziel",
    "2p": "krem lila lisc morski wisnia",
    "4b": "atrament biel drewno grafit jasne pomar roz t_biel t_blekit t_czerw t_ziel z1 z2 z3 z4 z5 z6",
    "4p": "atrament futro grafit igla jasne krem lila lisc morski pomar pregi roz sad t_biel t_blekit t_czerw t_ziel wisnia wisnia2",
}
zloz(NIE)
