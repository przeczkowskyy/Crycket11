# -*- coding: utf-8 -*-
"""Scena banera SATURN SLINGSHOT w Blenderze: płytki (plytki.npz) i kotek astronom z gładkich brył z grubą kreską: złoty pierścień na głowie jak rondo, granatowy płaszcz z guzikami, turkusowa szarfa,
peleryna; obiema łapami naciąga gumę z pierścienia Saturna. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot]  → saturn.png, saturn_swiatlo.png, …, kot.png i baner_planety.blend
Narzędzia do brył, światła i kamera są wzięte wprost ze swiat/midas/scena.py, a budowa kota ze swiat/bracia/scena.py (kawałki przed kotkiem i po nim), żeby wszystkie banery miały ten sam wygląd."""
import os
TU = os.path.dirname(os.path.abspath(__file__)); SW = os.path.dirname(TU)
MIDAS = open(os.path.join(SW, "midas", "scena.py"), encoding="utf-8").read(); BRACIA = open(os.path.join(SW, "bracia", "scena.py"), encoding="utf-8").read()
PRZED, PO = "BAZA = Matrix.Translation(GLOWA)", "# ------------------------------------------------------------------ światła, kamera, warstwy"
OD, DO = "RUDY = dict(", "# czarny brat z tyłu"
assert MIDAS.count(PRZED) == 1 and MIDAS.count(PO) == 1 and BRACIA.count(OD) == 1 and BRACIA.count(DO) == 1, "sceny banerów midas albo bracia mają inny układ: popraw podział"
exec(compile(MIDAS.split(PRZED)[0], "midas_przed", "exec"))
exec(compile(OD + BRACIA.split(OD)[1].split(DO)[0], "bracia_kot", "exec"))
import math as _m

GRANAT = toon("granat plaszcza", "2E44A8", "1A2462", "5470D8"); CGRANAT = toon("ciemny granat", "1C2766", "10163E", "33458F"); ZLOTY = toon("zloty pas", "FFCB3E", "D88A20", "FFF3B4"); KREM = toon("krem", "FFF3CC", "DDB37C", "FFFFFF")
TURKUS = toon("turkus", "3FDCD0", "1F93A6", "B8FFF6"); BLEKIT = toon("wneka", "2A2C78", "181A50", "4A50B0")
LAMOWKA = ZLOTY
ASTRONOM = dict(n="rudy", futro=FUTRO, ucho=ROZ, k1=GRANAT, k2=GRANAT, cyfra="7")
GDZIE, SKALA = (892, 148, 330), .94
GLOWA_, POCH = (4, -20, 0), -9
TUL = (0, -12, -7)
PELE = Matrix.Translation(GDZIE) @ Matrix.Scale(SKALA, 4) @ uklad(TUL)
# peleryna z tyłu, rozwiana w prawo
cz("Peleryna", [(-34, -82, -34, 12), (40, -80, -34, 12), (-40, -190, -46, 12), (112, -168, -52, 12), (96, -120, -46, 12)], CGRANAT, PELE, 3.4)
for a, b in (((112, -170, -40), (96, -120, -34)), ((96, -120, -34), (44, -78, -24))):
    cz("Rabek", [(*a, 6), (*b, 6)], ZLOTY, PELE, 2.4)
CI = kot(ASTRONOM, GDZIE, SKALA, (GLOWA_, POCH), TUL, [
    ((-42, -88, 8), (-78, -104, 36), (-92, -84, 64), (-98, -76, 82), (-6, 18, 12)),
    ((44, -90, 6), (66, -124, 34), (28, -122, 62), (12, -112, 80), (6, -10, 28))])
GL = Matrix.Translation(GDZIE) @ Matrix.Scale(SKALA, 4) @ uklad(GLOWA_) @ uklad((0, 0, POCH))

# strój: epolety, dwa rzędy guzików, szarfa, pas z klamrą
for s in (-1, 1):
    cz("Epolet", [(s * 34, -70, 6, 8), (s * 52, -78, 4, 8)], ZLOTY, CI, 2.6)
cz("Szarfa", [(30, -84, 22, 7), (-40, -136, 24, 7), (-34, -146, 24, 7), (38, -92, 22, 7)], TURKUS, CI, 2.4)
for y in (-108, -128):
    cz("Guzik", [(24, y, 28, 4.8)], ZLOTY, CI, 2)
cz("Pas", [(-48, -152, 12, 9), (48, -152, 12, 9), (-20, -152, 24, 8), (20, -152, 24, 8)], ZLOTY, CI, 2.6)

# pierścień na głowie: trzy obręcze jedna w drugiej, jak u Saturna
PI_ = GL @ uklad((14, 0, 7), (0, 48, -2))
N_ = 30
for nazwa, r0, r1, grub, mat in (("Obrecz zew", 116, 126, 3.4, KREM), ("Obrecz sr", 104, 114, 3.8, ZLOTY), ("Obrecz ciemna", 98, 102, 3.0, BLEKIT), ("Obrecz wew", 91, 96, 3.2, TURKUS)):
    for i in range(N_):
        p = []
        for a in (i, i + 1):
            f = 2 * _m.pi * a / N_
            p += [(r * _m.cos(f), 0, .90 * r * _m.sin(f), grub) for r in (r0, r1)]
        cz(nazwa, p, mat, PI_, 2.4 if nazwa in ("Obrecz zew", "Obrecz sr") else 1.2)

# guma: od płytek (koniec w baner.py: LX, LY) przez obie łapy; te same barwne pasy
s_ = lambda M, x, y, z: np.array(M @ Vector((x, y, z)))
A, B, C = np.array((800., 92, 400)), s_(CI, -98, -76, 88), s_(CI, 12, -112, 86)
for dy, r, mat in ((10, 5.2, KREM), (3.5, 5.2, ZLOTY), (-3, 4.4, ZLOTY), (-8.5, 3.6, BLEKIT), (-13, 3.8, TURKUS)):
    for p, q in ((A, B), (B, C)):
        cz("Guma kota", [(p[0], p[1] + dy, p[2] - 8, r), (q[0], q[1] + dy, q[2] - 8, r)], mat, Matrix.Identity(4), 2.2)
for m, x, y, z in ((CI, -98, -76, 96), (CI, 12, -112, 94)):  # palce na gumie
    for i in (-1.5, -.5, .5, 1.5):
        cz("Palec na gumie", [(x + 10.8 * i, y + 13, z + 4, 6.0), (x + 10.8 * i, y - 11, z + 6, 6.2)], FUTRO, m, 2.6)

exec(compile(MIDAS.split(PO)[1].replace("baner_midas.blend", "baner_planety.blend"), "midas_po", "exec"))
