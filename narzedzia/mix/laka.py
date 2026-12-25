#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas łąki (pas 1): te same trawy, drewno i liście co na placu, do tego stodoła, wiatrak, siano.

python -B narzedzia/mix/laka.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixLaka.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasLaka.luau
"""
from rysuj import *
atlas("C11AMixLaka", "MieszankaAtlasLaka")

JDREWNO = rampa("ffe2a8 f6c882 e0a45c bc7c46 90583a 643c34")  # płot i trybuny: jaśniejsze od pni
DACH = rampa("a89ee4 8076c4 5c529e 443c80 302a62 201c46")
DAL = rampa("b0e8b8 98daa6 82cc98 6cb68a 549878 3e766a")  # dalekie pagórki: blade, w miętę
SIANO = rampa("fff0b4 fadc80 ecbc56 cc923e a06836 704632")
skory([("drewno", DREWNO, "d", 2, 0), ("deski", JDREWNO, "d", 2, 0), ("biel", BIEL, "p", 1, 0), ("kamien", KAMIEN, "k", 1, 0), ("krem", KREM, "c", 1, 0),
       ("czerw", CZERW, "p", 2, 0), ("stodola", CZERW, "d", 2, 1), ("dach", DACH, "p", 2, 0), ("siano", SIANO, "f", 2, 0), ("grafit", GRAFIT, "p", 2, 0),
       ("lisc", LISC, "l", 2, 0), ("lisc2", LISC2, "l", 2, 0), ("sad", SAD, "l", 2, 0), ("igla", IGLA, "l", 2, 0), ("igla2", rampa("a4ec90 74cc78 50b068 38945c 287450 1e5448"), "l", 2, 0), ("wisnia", WISNIA, "l", 2, 0), ("wisnia2", WISNIA2, "l", 2, 0),
       ("trawa", TRAWA, "l", 2, 0), ("trawa2", JASNA, "l", 2, 0),
       ("roz", ROZ, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0), ("blekit", BLEKIT, "p", 2, 0), ("dal", DAL, "l", 2, 0)])
wierzchy()
boisko(JASNA, CIEMNA, PIASEK, "faa048 fff6e8 867e96 ce9464 fad48e 706684".split(), "f04c42 3e8ef0 ffc440 fffaf0 46ba5c".split())

moj("jablko", skora("p", CZERW, 5, 5, 2, 9))
# ziemia: taka sama jak na placu, więc nie widać, gdzie kończy się plac
moj("trawa1", murawa(TRAWA, 11, WSZ), "pole", 2); moj("trawa2", murawa(TRAWA, 14, WSZ[1:], 1), "pole", 2); moj("trawa3", murawa(TRAWA, 13, WSZ[1:3], 2), "pole", 2)
moj("laka1", murawa(TRAWA, 41, (), 0, [ROZ, BIEL]), "pole", 2); moj("laka2", murawa(TRAWA, 47, (), 0, [ZLOTO, FIOLET]), "pole", 2)
moj("bruk1", chodnik(30), "pole", 2)
kl = {"a": TRAWA[0], "b": TRAWA[1], "c": TRAWA[3], "d": TRAWA[4]}
rysunek("kepa1", ["...a.......a....", "...a...a...ab...", "a..ab..a..ab..a.", "ab..b..ab.ab.ab.", ".b..bb.ab.b..b..", ".bc.bb.bb.bc.bc.", ".cc.bc.bc.cc.cc.", "..cc.cc.cccd.cd.", "..cd.cdcd.cdcd.."], kl)
zloz()
nastroje()
