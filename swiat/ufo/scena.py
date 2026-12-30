# -*- coding: utf-8 -*-
"""Scena banera UFO INVASION w Blenderze: płytki (plytki.npz) i rudy kotek z klubu miłośników kosmitów z gładkich brył z grubą kreską:
opaska z czułkami na sprężynkach, srebrna bluza z granatowymi rękawami i buzią kosmity, kciuk w górę jak autostopowicz. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot]  → spodek.png, spodek_swiatlo.png, …, kot.png i baner_ufo.blend
Narzędzia do brył, światła i kamera są wzięte wprost ze swiat/midas/scena.py, a budowa kota ze swiat/bracia/scena.py (kawałki przed kotkiem i po nim), żeby wszystkie banery miały ten sam wygląd."""
import os
TU = os.path.dirname(os.path.abspath(__file__)); SW = os.path.dirname(TU)
MIDAS = open(os.path.join(SW, "midas", "scena.py"), encoding="utf-8").read(); BRACIA = open(os.path.join(SW, "bracia", "scena.py"), encoding="utf-8").read()
PRZED, PO = "BAZA = Matrix.Translation(GLOWA)", "# ------------------------------------------------------------------ światła, kamera, warstwy"
OD, DO = "RUDY = dict(", "# czarny brat z tyłu"
assert MIDAS.count(PRZED) == 1 and MIDAS.count(PO) == 1 and BRACIA.count(OD) == 1 and BRACIA.count(DO) == 1, "sceny banerów midas albo bracia mają inny układ: popraw podział"
exec(compile(MIDAS.split(PRZED)[0], "midas_przed", "exec"))
exec(compile(OD + BRACIA.split(OD)[1].split(DO)[0], "bracia_kot", "exec"))

# barwy z modele/skille/ufo_kot.py
SREBRO = toon("srebro", "EEF2FF", "A9B4DC", "FFFFFF"); SREBRO2 = toon("srebro 2", "C4CEEC", "8E9AC8", "F4F7FF"); INDYGO = toon("indygo", "4C5AE0", "28297C", "7C8AF6"); GRANAT = toon("granat ufo", "28297C", "181850", "4C5AE0")
LIMA = toon("lima", "B8FF4E", "6CC63A", "F0FFC4"); ZIEL = toon("zielen", "8CEB58", "4FB04A", "C8FF9A"); ZOLTY = toon("zolty", "FFD84A", "E09A28", "FFF6C0"); ROZOWY = toon("rozowy ufo", "FF6CB4", "D63C8E", "FFC8E4"); TUSZ = toon("tusz", "1B1625", "120E1A", "3A3252"); BIEL = toon("biel", "FFFFFF", "DDE4FF", "FFFFFF")
LAMOWKA = LIMA
FAN = dict(n="rudy", futro=FUTRO, ucho=ROZ, k1=SREBRO, k2=SREBRO, cyfra="7")  # numer jest poniżej brzegu banera i w barwie bluzy
ZWYKLE_RAMIE = ramie


def ramie(CI, B, bark, lok, nadg, dlon, obr):  # granatowe rękawy; pierwsza ręka zamiast pięści pokazuje kciuk
    B = dict(B, k1=INDYGO)
    if obr is not None:
        return ZWYKLE_RAMIE(CI, B, bark, lok, nadg, dlon, obr)
    cz("Rekaw", [(*bark, 15), (*lok, 13.5)], INDYGO, CI); cz("Reka", [(*lok, 12), (*nadg, 11.4)], B["futro"], CI)
    m = np.array(lok, float); k = np.array(nadg, float) - m; k /= np.linalg.norm(k); cz("Mankiet", [(*(m - k * 1), 14.6), (*(m + k * 3), 14.6)], LIMA, CI, 2.2)
    M = CI @ uklad((-6, 14, 10), dlon) @ Matrix.Scale(1.12, 4)
    cz("Dlon", [(x, y, z, 11) for x in (-9, 9) for y in (-9, 8) for z in (-6, 6)], B["futro"], M)
    cz("Kciuk", [(4, 10, 6, 8.2), (1, 25, 7, 7.4), (-3, 37, 7, 7.0)], B["futro"], M, 3)
    for i, y in enumerate((9.5, .5, -8.5, -16.5)):
        cz("Palec", [(-11 + .6 * i, y, 15, 5.4), (9 - 1.4 * i, y, 17, 5.6)], B["futro"], M, 2.6)


BARK, LOK, NADG, DLON = (-42, -88, 8), (-92, -112, 30), (-110, -74, 54), (-112, -58, 70)
GDZIE, SKALA, OBR, PRZE = (886, 146, 330), .96, (3, -18, 0), -5
CI = kot(FAN, GDZIE, SKALA, (OBR, PRZE), (0, -12, -2), [(BARK, LOK, NADG, DLON, None), ((44, -90, 6), (84, -122, 8), (60, -150, 30), (48, -156, 40), (10, 24, 66))])
GL = Matrix.Translation(GDZIE) @ Matrix.Scale(SKALA, 4) @ uklad(OBR) @ uklad((0, 0, PRZE))

# opaska przez czubek głowy i czułki na sprężynkach z kulkami: różową i limonkową
L = [(-77, 6, 8), (-73, 40, 12), (-52, 61, 16), (-22, 68, 18), (22, 68, 18), (52, 61, 16), (73, 40, 12), (77, 6, 8)]
for a, b in zip(L[2:5], L[3:6]):
    cz("Opaska", [(a[0], a[1], a[2] + q, 4.6) for q in (-7, 7)] + [(b[0], b[1], b[2] + q, 4.6) for q in (-7, 7)], INDYGO, GL, 2.6)
cz("Pasek opaski", [(-20, 72, 22, 2.6), (20, 72, 22, 2.6)], LIMA, GL, 0)
for s, barwa, dx, dy in ((-1, ROZOWY, -9, 44), (1, LIMA, 13, 40)):
    x0, y0, z0 = s * 14, 72, 22
    cz("Podstawka", [(x0 - 4, y0, z0, 5), (x0 + 4, y0, z0, 5)], SREBRO2, GL, 2.4)
    n = 5
    for i in range(n):
        u = (i + .7) / n; x, y = x0 + dx * u * u, y0 + 4 + dy * u * .82
        cz("Sprezynka", [(x - 5.4, y - 2, z0 + (3 if i % 2 else -1), 2.5), (x + 5.4, y + 2, z0 + (3 if i % 2 else -1), 2.5)], SREBRO, GL, 2)
    x, y = x0 + dx * 1.1, y0 + dy + 6
    cz("Kulka", [(x, y, z0 + 2, 11.5)], barwa, GL, 3); cz("Blask", [(x - 4, y + 4, z0 + 13, 2.7)], BIEL, GL, 0)

# naszywka: zielona buzia kosmity z czułkami w granatowym kółku; naramienniki jak małe spodki
KOLO = [(20 * math.cos(math.radians(k)), -121 + 20 * math.sin(math.radians(k)), 22, 4) for k in range(0, 360, 30)]
cz("Naszywka", KOLO, INDYGO, CI, 2.4)
for s in (-1, 1):
    cz("Uszko", [(s * 7, -112, 27, 4), (s * 11, -105, 27, 2.4)], ZIEL, CI, 1.6)
cz("Kosmita", [(-7, -118, 28, 7.6), (7, -118, 28, 7.6), (-3.5, -127, 28, 6.4), (3.5, -127, 28, 6.4)], ZIEL, CI, 1.8)
cz("Usmiech", [(-3, -127.4, 34.4, 1.1), (0, -128.8, 34.6, 1.1)], TUSZ, CI, 0); cz("Usmiech", [(3, -127.4, 34.4, 1.1), (0, -128.8, 34.6, 1.1)], TUSZ, CI, 0)
for s in (-1, 1):
    cz("Oko", [(s * 7.2, -116.5, 35, 3.5), (s * 6.4, -120, 35.2, 3.3)], TUSZ, CI, 0); cz("Oczko", [(s * 7 - 1.4, -115.6, 39, 1.25)], BIEL, CI, 0)
    cz("Naramiennik", [(s * 40, -74, 6, 5), (s * 58, -82, 6, 5)], ZOLTY, CI, 2.4)

exec(compile(MIDAS.split(PO)[1].replace("baner_midas.blend", "baner_ufo.blend"), "midas_po", "exec"))
