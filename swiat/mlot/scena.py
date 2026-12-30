# -*- coding: utf-8 -*-
"""Scena banera MAGMA HAMMER w Blenderze: płytki (plytki.npz) i kotek kowal z gładkich brył z grubą kreską: gogle na czole, skórzany fartuch, mały młotek w górze. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot]  → mlot.png, mlot_swiatlo.png, …, kot.png i baner_mlot.blend
Narzędzia do brył, światła i kamera są wzięte wprost ze swiat/midas/scena.py, a budowa kota ze swiat/bracia/scena.py (kawałki przed kotkiem i po nim), żeby wszystkie banery miały ten sam wygląd."""
import os
TU = os.path.dirname(os.path.abspath(__file__)); SW = os.path.dirname(TU)
MIDAS = open(os.path.join(SW, "midas", "scena.py"), encoding="utf-8").read(); BRACIA = open(os.path.join(SW, "bracia", "scena.py"), encoding="utf-8").read()
PRZED, PO = "BAZA = Matrix.Translation(GLOWA)", "# ------------------------------------------------------------------ światła, kamera, warstwy"
OD, DO = "RUDY = dict(", "# czarny brat z tyłu"
assert MIDAS.count(PRZED) == 1 and MIDAS.count(PO) == 1 and BRACIA.count(OD) == 1 and BRACIA.count(DO) == 1, "sceny banerów midas albo bracia mają inny układ: popraw podział"
exec(compile(MIDAS.split(PRZED)[0], "midas_przed", "exec"))
exec(compile(OD + BRACIA.split(OD)[1].split(DO)[0], "bracia_kot", "exec"))

SKORA = toon("skora", "A8562A", "6A2E16", "D07C40"); CSKORA = toon("ciemna skora", "6E3218", "431B0E", "94502A"); KOSZULA = toon("koszula", "4A4468", "2C2744", "6A6490")
BAZALT = toon("bazalt", "4C3E4A", "281E28", "7A6876"); ZELAZO = toon("zelazo", "C9C2DA", "8078A0", "FFFFFF"); GORACE = toon("gorace", "FF9A26", "F0561A", "FFE27C"); ZARNE = toon("zarne", "FFD23C", "FFA826", "FFF6B8")
MOSIADZ = toon("mosiadz", "F0A830", "A8621A", "FFE9A0"); SZKLO = toon("szklo", "F26A1C", "B83412")
LAMOWKA = SKORA
KOWAL = dict(n="rudy", futro=FUTRO, ucho=ROZ, k1=KOSZULA, k2=KOSZULA, cyfra="7")
BARK, LOK, NADG, DLON = (-42, -88, 8), (-92, -104, 30), (-112, -62, 56), (-114, -46, 72)
CI = kot(KOWAL, (880, 150, 330), .98, ((3, -18, 0), -4), (0, -12, -2), [
    (BARK, LOK, NADG, DLON, (-4, 14, 8)),
    ((44, -90, 6), (84, -122, 8), (60, -150, 30), (48, -156, 40), (10, 24, 66))])
GL = Matrix.Translation((880, 150, 330)) @ Matrix.Scale(.98, 4) @ uklad((3, -18, 0)) @ uklad((0, 0, -4))

# gogle na czole: pasek dookoła głowy, dwa okrągłe szkła w mosiężnych oprawach
GO = GL @ uklad((-16, 0, 0), (0, 47, 66))
for a, b in (((-79, -4, -22), (-62, 0, 3)), ((-62, 0, 3), (62, 0, 3)), ((62, 0, 3), (79, -4, -22))):
    cz("Pasek", [(a[0], a[1] + q, a[2], 3.6) for q in (-5, 5)] + [(b[0], b[1] + q, b[2], 3.6) for q in (-5, 5)], CSKORA, GO, 2.4)
import math as _m
for x in (-27, 27):
    kolo = lambda r, z, g: [(x + r * _m.cos(_m.radians(k)), r * _m.sin(_m.radians(k)), z, g) for k in range(0, 360, 45)]
    cz("Oprawa", kolo(18, 6, 5) + kolo(17, 14, 5), MOSIADZ, GO, 3); cz("Szklo", kolo(12.5, 18, 3), SZKLO, GO, 2)
    cz("Blask", [(x - 6, 5, 21, 1.9), (x - 2, 8, 21, 1.7)], GRONO, GO, 0)
cz("Mostek", [(-7, 0, 14, 4), (7, 0, 14, 4)], MOSIADZ, GO, 2.4)

# skórzany fartuch na szelkach, z kieszenią i klamrą
cz("Fartuch", [(-24, -106, 20, 7), (24, -106, 20, 7), (-36, -190, 24, 8), (36, -190, 24, 8)], SKORA, CI, 3)
for s in (-1, 1):
    cz("Szelka", [(s * 22, -106, 24, 4.6), (s * 34, -78, 16, 4.6)], CSKORA, CI, 2.2); cz("Nit", [(s * 21, -109, 30, 4.2)], MOSIADZ, CI, 1.8)
cz("Kieszen", [(-14, -128, 30, 3.4), (14, -128, 30, 3.4), (-12, -146, 32, 3.4), (12, -146, 32, 3.4)], CSKORA, CI, 2)
for x, y, r in ((0, -140, 4.6), (-7, -132.5, 2.4), (0, -130, 2.5), (7, -132.5, 2.4)):  # łapka na kieszeni
    cz("Lapka", [(x, y, 36, r)], MOSIADZ, CI, 0)

# mały młotek w górze: trzonek w łapie, bazaltowa głowica z żelaznymi okuciami, gorącymi licami i łapką
ML = CI @ uklad((-8, 16, 14), (DLON[0] + 1, DLON[1] + 2, DLON[2] + 6))
cz("Trzonek", [(0, -34, 0, 6.4), (0, 58, 0, 6.4)], CSKORA, ML, 3); cz("Koncowka", [(0, -38, 0, 8.4), (0, -34, 0, 8.4)], ZELAZO, ML, 2.6); cz("Kolnierz", [(0, 46, 0, 9.6), (0, 50, 0, 9.6)], MOSIADZ, ML, 2.6)
bok = lambda x0, x1, h, g, r: [(x, 78 + y, z, r) for x in (x0, x1) for y in (-h, h) for z in (-g, g)]
cz("Glowica", bok(-26, 26, 17, 13, 5), BAZALT, ML, 3)
for s in (-1, 1):
    cz("Lico", bok(s * 38, s * 41, 15, 11, 4), GORACE, ML, 3); cz("Okucie", bok(s * 27, s * 33, 20, 15.5, 4), ZELAZO, ML, 3)
for x, y, r in ((0, 73, 6.6), (-9.5, 83, 3.4), (-3.4, 88, 3.6), (3.4, 88, 3.6), (9.5, 83, 3.4)):
    cz("Znak", [(x, y, 19, r)] if r < 5 else [(-4, y, 19, 5), (4, y, 19, 5), (0, y + 2, 19, 5.4)], ZARNE, ML, 0)

exec(compile(MIDAS.split(PO)[1].replace("baner_midas.blend", "baner_mlot.blend"), "midas_po", "exec"))
