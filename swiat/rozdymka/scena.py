# -*- coding: utf-8 -*-
"""Scena banera PUFFERFISH PANIC w Blenderze: płytki (plytki.npz) i kotek nurek z gładkich brył z grubą kreską: maska na czole, morska pianka z muszlą, w pyszczku długa biało-czerwona rurka, przez którą pompuje rybę.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot]  → bramka.png, bramka_swiatlo.png, …, kot.png i baner_rozdymka.blend
Narzędzia do brył, światła i kamera są wzięte wprost ze swiat/midas/scena.py, a budowa kota ze swiat/bracia/scena.py (kawałki przed kotkiem i po nim), żeby wszystkie banery miały ten sam wygląd."""
import math, os
TU = os.path.dirname(os.path.abspath(__file__)); SW = os.path.dirname(TU)
MIDAS = open(os.path.join(SW, "midas", "scena.py"), encoding="utf-8").read(); BRACIA = open(os.path.join(SW, "bracia", "scena.py"), encoding="utf-8").read()
PRZED, PO = "BAZA = Matrix.Translation(GLOWA)", "# ------------------------------------------------------------------ światła, kamera, warstwy"
OD, DO = "RUDY = dict(", "# czarny brat z tyłu"
assert MIDAS.count(PRZED) == 1 and MIDAS.count(PO) == 1 and BRACIA.count(OD) == 1 and BRACIA.count(DO) == 1, "sceny banerów midas albo bracia mają inny układ: popraw podział"
exec(compile(MIDAS.split(PRZED)[0], "midas_przed", "exec"))
exec(compile(OD + BRACIA.split(OD)[1].split(DO)[0], "bracia_kot", "exec"))

MORZE = toon("morze", "15A0B4", "0B6480", "5CD6DC"); GLEBIA = toon("glebia", "0E7C96", "0A4E6C"); ZOLTY = toon("zolty", "FFC22E", "DE8418", "FFF0A8")
KORAL = toon("koral", "FF6B4E", "C83A30", "FFC2AC"); KORAL2 = toon("koral jasny", "FFB09A", "E47A66", "FFE4DA"); PERLA = toon("perla", "FFF6EE", "D8C8DC", "FFFFFF")
SZKLO = toon("szklo", "8FE6F4", "46B4D4", "FFFFFF"); BIALA = toon("biala rurka", "FFFFFF", "BFD8E6", "FFFFFF"); CZERWONA = toon("czerwona rurka", "FF4A34", "C22418", "FFA898")
LAMOWKA = ZOLTY
NUREK = dict(n="rudy", futro=FUTRO, ucho=ROZ, k1=MORZE, k2=MORZE, cyfra="7")
GDZIE, SK, GLOWA_K, TULOW_K = (892, 152, 330), .98, ((2, -12, 0), 5), (0, -14, 2)
TRZYMA = (-66, -72, 92)  # łapa, która trzyma rurkę
CI = kot(NUREK, GDZIE, SK, GLOWA_K, TULOW_K, [
    ((-42, -88, 8), (-84, -118, 36), (-72, -88, 70), TRZYMA, (-6, 20, 40)),
    ((44, -90, 6), (84, -122, 8), (60, -150, 30), (48, -156, 40), (10, 24, 66))])
BAZA = Matrix.Translation(GDZIE) @ Matrix.Scale(SK, 4)
GL = BAZA @ uklad(GLOWA_K[0]) @ uklad((0, 0, GLOWA_K[1]))

# maska na czole: pasek dookoła głowy, żółta oprawa, jedna szeroka szyba z odblaskiem
MA = GL @ uklad((-16, 0, 0), (0, 46, 64))
for a, b in (((-79, -4, -22), (-60, 0, 3)), ((60, 0, 3), (79, -4, -22))):
    cz("Pasek", [(a[0], a[1] + q, a[2], 3.6) for q in (-5, 5)] + [(b[0], b[1] + q, b[2], 3.6) for q in (-5, 5)], GLEBIA, MA, 2.4)
cz("Oprawa", [(x, y, 7, 11) for x in (-42, 42) for y in (-8, 9)], ZOLTY, MA, 3.2)
cz("Szyba", [(x, y, 17, 7) for x in (-39, 39) for y in (-6, 7)], SZKLO, MA, 2.2)
for x0, x1, r in ((-34, -24, 2.6), (-22, -15, 1.9)):
    cz("Blask", [(x0, -6, 24, r), (x1, 9, 24, r)], BIALA, MA, 0)

# pianka: jasny pas z suwakiem, lampasy, muszla z perłą, żółty pas
cz("Suwak", [(0, -92, 24, 2.4), (0, -190, 27, 2.4)], PERLA, CI, 1.4)
for s in (-1, 1):
    cz("Lampas", [(s * 34, -80, 17, 4.2), (s * 36, -190, 19, 4.2)], ZOLTY, CI, 2)
for i, k in enumerate((-56, -28, 0, 28, 56)):
    f = math.radians(k); cz("Muszla", [(0, -128, 32, 4.4), (22 * math.sin(f), -128 + 22 * math.cos(f), 32, 5.4)], KORAL if i % 2 else KORAL2, CI, 2.2)
cz("Nasada", [(-7, -130, 35, 4), (7, -130, 35, 4)], KORAL, CI, 2); cz("Perla", [(0, -121, 40, 6.2)], PERLA, CI, 1.8)

# rurka: z pyszczka łukiem w dół przez łapę i za bok ryby; pasy białe i czerwone na przemian
s = lambda M, x, y, z: np.array(M @ Vector((x, y, z)))
P = [s(GL, 0, -34, 60), s(GL, -8, -38, 84), s(GL, -34, -58, 104), s(CI, TRZYMA[0] + 4, TRZYMA[1] - 2, TRZYMA[2] + 16), np.array((776, 92, 420)), np.array((744, 116, 400)), np.array((700, 140, 390))]


def krzywa(p, n=9):  # Catmull-Rom przez punkty
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]; w = []
    for i in range(1, len(p) - 2):
        for u in np.linspace(0, 1, n, endpoint=False):
            a, b, c, d = p[i - 1:i + 3]; w.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return w + [p[-2]]


K = krzywa(P); dl = np.concatenate([[0], np.cumsum([np.linalg.norm(b - a) for a, b in zip(K, K[1:])])]); PAS = 17.
n = int(dl[-1] // PAS); na = lambda d: np.array([np.interp(d, dl, [q[i] for q in K]) for i in range(3)])
for i in range(n):
    d0 = i * PAS; pk = [na(d0 + PAS * u) for u in (0, .5, 1)]
    for a, b in zip(pk, pk[1:]):
        cz("Rurka", [(*a, 8.2), (*b, 8.2)], CZERWONA if i % 2 else BIALA, Matrix.Identity(4), 3)
cz("Ustnik", [(*na(0), 9.6), (*na(5), 9.2)], GLEBIA, Matrix.Identity(4), 2.6)
# palce na rurce: dłoń z bracia/scena.py jest pod rurką, więc palce kładą się jeszcze raz, przed nią
D = CI @ uklad((-6, 20, 40), TRZYMA)
for i, x in enumerate((-16.2, -5.4, 5.4, 16.2)):
    cz("Palec", [(x, 13 - .8 * abs(i - 1.5), 20, 5.6), (x, -6, 27, 5.8)], FUTRO, D, 2.7)

exec(compile(MIDAS.split(PO)[1].replace("baner_midas.blend", "baner_rozdymka.blend"), "midas_po", "exec"))
