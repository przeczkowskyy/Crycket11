#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas pustyni (pas 2): piaskowiec, terakota i turkus, do tego palmy, kaktusy, woda i piasek w trzech jasnościach.

python -B narzedzia/mix/pustynia.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixPustynia.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasPustynia.luau
"""
from rysuj import *
ZIEMIA = rampa("fff8dc fff0c0 fce4aa eccb8a cca26c 947258")  # najjaśniejszy piasek: dookoła murawy
atlas("C11AMixPustynia", "MieszankaAtlasPustynia", ZIEMIA[2])

PIASKOWIEC = rampa("fff0b4 fddc84 f4c25e e4a84c c4813e 8c5444")
POMARANCZ = rampa("ffcf94 f8b06a e8944a d27a40 a85640 723848")
JASNY = rampa("fffbe6 fff2cc fbe4aa ecce90 cca46a 987058")
TERAKOTA = rampa("f8a886 e47e5a cc5c42 b2483c 86323c 5a243c")
TERAKOTA2 = rampa("ffbc92 f0946a d87048 b4543e 8a3e3e 5e2c40")
WYDMA = rampa("ffeeb4 fddc8c f5ca72 e9b45e cc9450 94624c")
WYDMA2 = rampa("ffe29c f9ce7a eebb64 dfa450 c08648 885848")
TURKUS = rampa("b4f8ec 74e6da 2ec4be 1c9ca8 1a7489 1b4e6a")
KAKTUS = rampa("a8f090 64d070 34a858 218650 18684c 144a46")
PALMA = rampa("a6ec64 72d050 46b048 2c8e46 1f6c48 194c46")
PALMA2 = rampa("d2f87a aae660 7ccc4c 56ae48 3a8848 2a6446")
KORAL = rampa("ffb496 ff8a70 f4604e d2443e a43044 721e40")
WODA = rampa("c8f8ff 8ee8fa 4accf0 2ca8e0 2484c0 225c94")
PIEN = rampa("e6b074 c88c52 a86a3c 885030 683a32 482634")
skory([("piaskowiec", PIASKOWIEC, "k", 2, 0), ("pomar", POMARANCZ, "k", 2, 0), ("jasny", JASNY, "k", 2, 0), ("terak", TERAKOTA, "k", 2, 0), ("terak2", TERAKOTA2, "k", 2, 0),
       ("wydma", WYDMA, "l", 2, 0), ("wydma2", WYDMA2, "l", 2, 0), ("turkus", TURKUS, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0), ("koral", KORAL, "p", 2, 0), ("biel", BIEL, "p", 1, 0),
       ("roz", ROZ, "p", 2, 0), ("grafit", GRAFIT, "p", 3, 0), ("kaktus", KAKTUS, "t", 2, 0), ("palma", PALMA, "l", 2, 0), ("palma2", PALMA2, "l", 2, 0), ("pien", PIEN, "d", 2, 0),
       ("woda", WODA, "q", 2, 0), ("futro", rampa("fff0c8 f2d49c dcb272 bc8c52 926646 66443e"), "f", 2, 0),
       ("dal", rampa("ffe8cc fddcb4 facca0 e8b088 c28c74 8e6460"), "k", 2, 0), ("dal2", rampa("ffd2b0 ffc298 fbae86 e49474 bc7462 864e54"), "k", 2, 0)])  # dalekie pagórki i stoliwa: blade, w róż
wierzchy()
# ubity piasek boiska jest ciemniejszy od piasku dookoła, żeby białe linie było widać z daleka
boisko(rampa("fff0c8 fee6b0 fcdc98 ecc47e c49a62 8e6a50"), rampa("fee2a8 fad694 f4c880 e0ae68 b08052 805a4a"), JASNY, "f49642 faf0e6 786482 c48c5c fad696 625068".split(), "2cbebe f4624e fffaee ffc846 6078e6".split())

def fale(r, z):  # piasek zmarszczony wiatrem: dwa krótkie grzbiety schodkami
    a = trawnik(r, z, 0)
    j, c = mie(r[1], r[2], .75), mie(r[3], r[2], .55)
    for x0, y0, d in ((1, 3, 10), (7, 10, 8)):
        for i in range(d):
            y = y0 + (1 if 2 < i < d - 3 else 0)
            pt(a, x0 + i, y, j); pt(a, x0 + i, y + 1, c)
    return a
def kamyki(r, z):
    a = trawnik(r, z, 2)
    for x, y, k in ((3, 4, POMARANCZ), (11, 10, TERAKOTA2), (12, 3, JASNY)):
        pr(a, x, y, x + 1, y, k[1]); pr(a, x, y + 1, x + 1, y + 1, k[3]); pt(a, x + 2, y + 1, r[3])
    return a
moj("piasek1", trawnik(ZIEMIA, 3), "pole", 2); moj("piasek2", fale(ZIEMIA, 5), "pole", 2); moj("piasek3", kamyki(ZIEMIA, 7), "pole", 2)
kl = {"a": rampa("e8e884")[0], "b": h("c4cc5c"), "c": h("98a848"), "d": h("6c8444")}
rysunek("kepa1", ["...a.......a....", "...a...a...ab...", "a..ab..a..ab..a.", "ab..b..ab.ab.ab.", ".b..bb.ab.b..b..", ".bc.bb.bb.bc.bc.", ".cc.bc.bc.cc.cc.", "..cc.cc.cccd.cd.", "..cd.cdcd.cdcd.."], kl)
zloz()
nastroje()
