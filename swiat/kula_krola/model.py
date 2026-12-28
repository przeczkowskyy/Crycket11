# -*- coding: utf-8 -*-
"""Sala tronowa i królewska kula z kostek (styl MIX): kształty do sceny otwierania ROYAL ORB (zrodla/klient/KulaKrola.luau).
Sama kula to ta sama kula, którą widać w sklepie (modele/kostki_krol.py, kapsula_krol), pocięta na sześć płatków, więc otwiera się jak kwiat.

python -B swiat/kula_krola/model.py            → zrodla/klient/KulaKrolaDane.luau (blok <MODELE>) i spis trójkątów
python -B swiat/kula_krola/model.py --geom p   → p.npz dla Blendera (scena.py)
Układ: jak w Roblox, przód sceny (widz) w stronę +Z. Rzeczy barwione w grze (księżyc, sztandary, pierścienie, promienie) są tu białe."""
import math, os, re, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); C11 = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(C11, "modele")]
from kostki import Kostki, okt, rampa, znak  # noqa: E402

DANE = os.path.join(C11, "zrodla", "klient", "KulaKrolaDane.luau")
# rampy: od światła do cienia
KAM = rampa("a99df4 8878e0 6858c0 4c3e98 362b74 251d56")
POS_A = rampa("6c5ec4 5546a8 42358a 32286a 251d54 1a1440")
POS_B = rampa("594bae 463990 362b74 291f5a 1e1746 151034")
ZL = rampa("fff2a0 ffdc58 fcbc30 e0901c a86420 704020")
RUB = rampa("ff8090 f04864 cc2c4c a02044 741a3c 4c1430")
GRAN = rampa("7ca0ff 5078ec 3458cc 2844a4 20347c 1a2458")
SZAF = rampa("b4ecff 78d0ff 40a4fc 2c78d8 2454a4 20386c")
KREM = rampa("fffaf0 fff0dc f4dcc4 d8b8b4 a88ca0 786488")
ROZ = rampa("ffd8e4 ffb0cc fc84ac dc5c90 a83c74 702c58")
CHM = rampa("f2e6ff d2bcfa ac92ea 8670d0 604ea8 40327e")
NOCF = rampa("9068e8 6c44c8 4c2ea0 362078 241654 160e38")
TRAWA = rampa("9cf078 74d85c 50bc50 389848 2a743e 1e5438")
OGN = rampa("e4c4ff b47cff 8a48f0 6630cc 4a20a0 341474")
CZERN = rampa("3a2c6c 2a1e52 1e153e 150f2e 0f0a22 0a0718")
LOD = rampa("dcfcff 90ecff 38ccff 1c9cf4 1a6cd0 224898")
SZARY = rampa("ffffff ececec d6d6d6 bcbcbc a0a0a0 808080")  # do barwienia w grze: bez obrazka cegiełek
LAPA = ["...##.##...", "...##.##...", "##.##.##.##", "##.......##", "##..###..##", "...#####...", "..#######..", "..#######..", "..###.###.."]


def podloga():
    k = Kostki(.5, (-30, 30, -24, 0, -30, 30)); g = Kostki(.5, (-30, 30, -24, 0, -30, 30), swieci=True)
    k.gdzie((KAM, 3), lambda x, y, z: okt(x, z, 30), (-30, 30, -5, 0, -30, 30))
    w = (-30, 30, -1, 0, -30, 30)  # wierzch
    k.maluj((POS_A, 1.6), lambda x, y, z: okt(x, z, 30), w)
    k.maluj((POS_B, 1.8), lambda x, y, z: (np.floor(x / 4) + np.floor(z / 4)) % 2 == 0, w)
    k.maluj((KAM, 2.6), lambda x, y, z: ~okt(x, z, 26), w)
    k.maluj((ZL, 2.4), lambda x, y, z: ~okt(x, z, 28.5), w)
    k.maluj((ZL, 2.6), lambda x, y, z: ~okt(x, z, 25) & okt(x, z, 26), w)
    # chodnik i medalion pod postumentem (z = 5 kostek)
    k.maluj((ZL, 2.4), lambda x, y, z: (abs(x) < 5) & okt(x, z, 28.5), w).maluj((RUB, 2.2), lambda x, y, z: (abs(x) < 4) & okt(x, z, 28.5), w)
    k.maluj((ZL, 2.2), lambda x, y, z: okt(x, z - 5, 12), w).maluj((POS_B, 2.6), lambda x, y, z: okt(x, z - 5, 10.5), w)
    k.maluj((KAM, 2.4), lambda x, y, z: okt(x, z - 5, 9.5) & ((abs(x) < 2) | (abs(z - 5) < 2) | (abs(abs(x) - abs(z - 5)) < 1.6)), w)
    k.maluj((ZL, 3), lambda x, y, z: ~okt(x, z, 29), (-30, 30, -5, -4, -30, 30))
    # spód widać tylko, gdy sala zjeżdża z chmur (potem gra go chowa): odwrócona schodkowa wieża z oknami
    d = Kostki(.5, (-30, 30, -24, 0, -30, 30))
    for r, a, b, t in ((26, -8, -5, 3.2), (21, -11, -8, 3), (16, -14, -11, 3.4), (11, -17, -14, 3), (7, -20, -17, 3.4)):
        d.gdzie((KAM, t), lambda x, y, z: okt(x, z, r), (-30, 30, a, b, -30, 30))
        d.maluj((ZL, 2.8), lambda x, y, z: ~okt(x, z, r - 1.2), (-30, 30, a, a + 1, -30, 30))
        okno = lambda x, y, z: okt(x, z, r) & ~okt(x, z, r - 1) & (np.floor(np.where(abs(x) > abs(z), z, x) + 1) % 5 < 2)
        g.gdzie((ZL, .6), okno, (-30, 30, a + 1, a + 2, -30, 30)); d.usun(okno, (-30, 30, a + 1, a + 2, -30, 30))
    g.gdzie((SZAF, 1), lambda x, y, z: okt(x, z, 4 + (y + 24) * .1), (-30, 30, -24, -20, -30, 30))
    return {"podloga": k, "spod": d, "okna": g}


def schody():
    k = Kostki(.5, (-20, 20, 0, 4, -28, -2))
    for i in range(4):
        s, f = 18 - 2 * i, -4 - 2 * i
        ks = lambda x, z, e: (abs(x) < s - e) & (z < f - e) & (abs(x) + z < s + f - 3 - 1.4 * e)
        p = (-20, 20, i, i + 1, -28, -2)
        k.gdzie((KAM, 1.4), lambda x, y, z: ks(x, z, 0), p).maluj((ZL, 2), lambda x, y, z: ~ks(x, z, 1), p)
        k.maluj((ZL, 2.2), lambda x, y, z: abs(x) < 5, p).maluj((RUB, 1.8), lambda x, y, z: abs(x) < 4, p)
    return {"schody": k}


def tron():
    k = Kostki(.25, (-15, 15, 0, 48, -10, 11))
    k.pudlo((KAM, 1), -14, 14, 0, 2, -10, 11).maluj((ZL, 2), lambda x, y, z: (abs(x) > 13) | (z > 10) | (z < -9), (-15, 15, 1, 2, -10, 11))
    k.pudlo((ZL, 2), -11, 11, 2, 7, -8, 9).pudlo((RUB, 3), -9, 9, 3, 6, 8, 9)
    for x in (-7, -1, 5):
        k.obraz(x, 5, [".#.", "###", ".#."][:3], {"#": (ZL, 1)}, 8)
    k.pudlo((RUB, 1.4), -9, 9, 7, 9, -6, 10).maluj((ZL, 1.6), lambda x, y, z: (abs(x) > 8) & (z > 9), (-15, 15, 7, 9, -10, 11))
    # oparcia na ręce: granat ze złotym wierzchem, z przodu słupki ze złotą kulą i rubinem
    k.oba((GRAN, 2), 9, 13, 7, 12, -6, 7).oba((ZL, 1.6), 9, 13, 12, 13, -6, 7).oba((ZL, 2.2), 9, 13, 2, 13, 7, 9)
    for s in (-1, 1):
        k.gdzie((ZL, 1.4), lambda x, y, z: (x - 11 * s) ** 2 + (y - 15.5) ** 2 + (z - 7.5) ** 2 < 8.6, (-15, 15, 13, 19, 4, 11))
        k.pudlo((RUB, .6), 11 * s - 1, 11 * s + 1, 15, 17, 10, 11)
    # oparcie: złota rama, w środku karmazynowe pikowanie w pasy
    k.pudlo((ZL, 2), -11, 11, 7, 35, -10, -6).usun(lambda x, y, z: abs(x) < 9, (-15, 15, 9, 33, -7, -6))
    k.maluj((RUB, 2.2), lambda x, y, z: abs(x) < 9, (-15, 15, 9, 33, -8, -7)).maluj((RUB, 3), lambda x, y, z: (abs(x) < 9) & (np.floor(x + 9) % 6 >= 3), (-15, 15, 9, 33, -8, -7))
    for y in (13, 20, 27):
        for x in (-9 + 2, -9 + 8, -9 + 14):
            k.pudlo((ZL, .8), x, x + 2, y, y + 2, -8, -6)
    # uszy i godło z łapą na szczycie
    for a, b, y in ((3, 11, 35), (4, 11, 37), (5, 10, 39), (6, 9, 41), (7, 8, 43)):
        k.oba((ZL, 1.6), a, b, y, y + 2, -10, -6)
    for a, b, y in ((5, 10, 35), (6, 10, 37), (7, 9, 39)):
        k.oba((ROZ, 2), a, b, y, y + 2, -7, -6)
    k.gdzie((ZL, 1), lambda x, y, z: okt(x, y - 36, 6.6, 1.45), (-8, 8, 29, 44, -6, -4)).gdzie((GRAN, 2), lambda x, y, z: okt(x, y - 36, 5.4, 1.45), (-8, 8, 29, 44, -5, -4))
    k.obraz(-4, 39, ["..#..#..", "..#..#..", "#......#", "#..##..#", "..####..", ".######.", ".##..##."], {"#": (ZL, .4)}, -5)
    # słupki po bokach oparcia z szafirami
    k.oba((ZL, 2.4), 11, 14, 2, 31, -10, -6).oba((GRAN, 1.8), 12, 13, 8, 27, -7, -6).oba((ZL, 1.4), 10, 15, 29, 31, -10, -5)
    for s in (-1, 1):
        k.gdzie((SZAF, 1), lambda x, y, z: (x - 12.5 * s) ** 2 + (y - 33.4) ** 2 + (z + 7.5) ** 2 < 6.4, (-15, 15, 31, 37, -10, -4))
    return {"tron": k}


def kolumna():
    k = Kostki(.25, (-8, 8, 0, 48, -8, 8))
    k.gdzie((KAM, 1.4), lambda x, y, z: okt(x, z, 7), (-8, 8, 0, 2, -8, 8)).gdzie((ZL, 2), lambda x, y, z: okt(x, z, 6), (-8, 8, 2, 4, -8, 8))
    k.gdzie((KAM, 2.2), lambda x, y, z: okt(x, z, 4.2), (-8, 8, 4, 40, -8, 8)).maluj((KAM, 3), lambda x, y, z: (np.floor(x + 8) % 3 == 0) & (np.floor(z + 8) % 3 == 0), (-8, 8, 4, 40, -8, 8))
    for y in (8, 34):
        k.gdzie((ZL, 1.8), lambda x, y_, z: okt(x, z, 5.2), (-8, 8, y, y + 2, -8, 8))
    k.gdzie((KAM, 1), lambda x, y, z: okt(x, z, 5.4), (-8, 8, 39, 41, -8, 8)).gdzie((ZL, 2), lambda x, y, z: okt(x, z, 6.4), (-8, 8, 41, 43, -8, 8))
    k.gdzie((ZL, 1.4), lambda x, y, z: okt(x, z, 7.4), (-8, 8, 43, 46, -8, 8)).usun(lambda x, y, z: okt(x, z, 5.6), (-8, 8, 44, 46, -8, 8)).maluj((POS_B, 4), lambda x, y, z: okt(x, z, 5.6), (-8, 8, 43, 44, -8, 8))
    k.pudlo((RUB, .8), -1, 1, 43, 45, 7, 8)
    return {"kolumna": k}


def sztandar():
    k = Kostki(.25, (-6, 6, -28, 0, 0, 1), cien=(0,) * 6)
    k.pudlo((SZARY, 1.6, 0), -6, 6, -28, 0, 0, 1).maluj((SZARY, 2.6, 0), lambda x, y, z: (np.floor(x + 6) % 4 >= 2) & (abs(x) < 5)).maluj((SZARY, 0, 0), lambda x, y, z: abs(x) > 5)
    k.usun(lambda x, y, z: y < -28 + 1.2 * (6 - abs(x)) - .3)
    d = Kostki(.25, (-9, 9, -1, 3, -2, 3))
    d.pudlo((ZL, 1.6), -7, 7, 0, 2, -1, 2).oba((ZL, 1), 7, 9, -1, 3, -2, 3)
    g = Kostki(.25, (-6, 6, -17, -5, 1, 2))
    g.obraz(-6, -7, [w + "." for w in LAPA], {"#": (ZL, 1)}, 1)
    return {"plotno": k, "drzewce": d, "godlo": g}


def postument():
    k = Kostki(.25, (-9, 9, 0, 11, -9, 9))
    k.gdzie((KAM, 1.2), lambda x, y, z: okt(x, z, 9), (-9, 9, 0, 2, -9, 9)).gdzie((ZL, 1.8), lambda x, y, z: okt(x, z, 8), (-9, 9, 2, 3, -9, 9))
    k.gdzie((GRAN, 2.2), lambda x, y, z: okt(x, z, 6.4), (-9, 9, 3, 6, -9, 9)).gdzie((ZL, 1.6), lambda x, y, z: okt(x, z, 7.4), (-9, 9, 6, 7, -9, 9)).gdzie((RUB, 1.6), lambda x, y, z: okt(x, z, 6.4), (-9, 9, 7, 8, -9, 9))
    for a in (-7, 4):  # cztery złote łapy trzymają kulę
        for b in (-7, 4):
            k.pudlo((ZL, 1.2), a, a + 3, 7, 10, b, b + 3)
            k.pudlo((ZL, .4), a + (1 if a < 0 else 0), a + (3 if a < 0 else 2), 10, 11, b + (1 if b < 0 else 0), b + (3 if b < 0 else 2))
    k.oba((RUB, .6), 0, 1, 4, 6, 6, 7)
    return {"postument": k}


def korona():
    k = Kostki(.14, (-7, 7, 0, 10, -7, 8))
    k.gdzie((ZL, .9), lambda x, y, z: okt(x, z, 6.2) & ~okt(x, z, 5), (-7, 7, 0, 3, -7, 7)).maluj((ZL, .2), lambda x, y, z: x > -99, (-7, 7, 2, 3, -7, 7)).maluj((ZL, 2), lambda x, y, z: x > -99, (-7, 7, 1, 2, -7, 7))
    k.gdzie((RUB, 1), lambda x, y, z: okt(x, z, 5) & (x * x + z * z + .9 * (y - 1) ** 2 < 26), (-7, 7, 1, 7, -7, 7))  # aksamit wystaje między zębami: na złotym tronie sama obręcz ginie
    for a, b in ((-1, 5), (-1, -6), (5, -1), (-6, -1)):  # duże zęby na wprost i po bokach
        dx, dz = (2, 1) if abs(b) > 1 else (1, 2)
        k.pudlo((ZL, 1), a, a + dx, 3, 7, b, b + dz).pudlo((ZL, 0), a, a + dx, 7, 9, b, b + dz)
    for a in (-5, 4):
        for b in (-5, 4):
            k.pudlo((ZL, 1.2), a, a + 1, 3, 6, b, b + 1).pudlo((SZAF, .4), a, a + 1, 6, 7, b, b + 1)
    k.pudlo((RUB, .4), -1, 1, 0, 3, 6, 7).oba((SZAF, .6), 6, 7, 0, 3, -1, 1)
    return {"korona": k}


def obrecz():
    k = Kostki(.12, (-8, 8, -2, 2, -1, 3), staw=(0, 0, .06))
    k.pudlo((ZL, 1.4), -8, 8, -1, 1, -1, 1).maluj((ZL, .4), lambda x, y, z: abs(x) > 6).pudlo((ZL, .8), -2, 2, -1, 1, -1, 2).pudlo((RUB, .6), -1, 1, -1, 1, 2, 3)
    return {"obrecz": k}


def kula():
    """kula ze sklepu → sześć płatków, sześć złotych płatków w środku, ziarno i zwykła mała kula z krążącego orszaku"""
    import kostki_krol as K
    m = K.kapsula_krol()
    SK = 3.1; kr = .05 * SK
    barwy, poz = {}, {}
    for n in ("Dol", "Gora", "KrawD", "KrawG", "Uszy", "Skobel"):  # kula z modeli patrzy w −Z, scena w +Z: obrót o pół koła
        for (x, y, z), b in m.pola[n].items():
            if n == "Uszy" and y >= 19 and max(abs(x + .5), abs(z + .5)) < 5 and abs(x + .5) < 4.1:
                continue  # małej korony nie ma: na jej miejscu siedzi duża, która potem odlatuje
            poz[-x - 1, y - 10, -z - 1] = n, b
    for (x, y, z), _ in m.sciany["Uszy"]:  # różowe wnętrze uszu
        poz[-x - 1, y - 10, -z - 1] = "Uszy", (ROZ, 1.8)

    def rmp(b):
        r, t = b if isinstance(b, tuple) and len(b) == 2 and not isinstance(b[0], (int, float)) else (b, 1.6)
        return tuple(tuple(int(round(q)) for q in c) for c in r), t
    wyn = {}
    W = (-16, 16, -11, 14, -16, 16)
    pl = [Kostki(kr, W, staw=(0, 0, 0)) for _ in range(6)]
    for (x, y, z), (n, b) in poz.items():
        a = math.degrees(math.atan2(x + .5, z + .5)) % 360
        if n == "Uszy":
            a = 60 if x >= 0 else 300
        if n == "Skobel":
            a = 0
        d2 = (x + .5) ** 2 + (y + .5) ** 2 + (z + .5) ** 2
        if n in ("Dol", "Gora") and d2 < 62:
            continue  # wydrążone
        i = int(((a + 30) % 360) // 60)
        if isinstance(b, str):
            b = (tuple(int(b[q:q + 2], 16) for q in (0, 2, 4)),) * 6, 0
        t = rmp(b)
        if n in ("Dol", "Gora") and d2 < 80 and y > -8:  # od środka płatki są złote
            t = ZL, 1.2
        k = pl[i]; k.g[x + 16, y + 11, z + 16] = k.nr(t)
    BRAZ = rampa("8a5a34 744628 5c3424 482820 381e1c 281616")
    la = Kostki(.07, (-6, 6, -5, 5, 0, 1), staw=(-.035, -.035, 0))  # łapka na skoblu przedniego płatka; drobniejsza kostka, więc osobna siatka (stoi w (0, 0, 14 · krok) kuli)
    wyn["lapka"] = la.obraz(-6, 4, [x + "." for x in LAPA], {"#": (BRAZ, 1)}, 0)
    for i, k in enumerate(pl):
        wyn["platek%d" % i] = k
    # złoty kwiat w środku: jeden płatek, sześć kopii
    k = Kostki(kr, (-6, 6, -9, 9, 0, 9))

    def lisc(x, y, z):
        r = np.sqrt(x * x + y * y + z * z); szer = np.where(y < 2, 4.6 - .02 * (y - 2) ** 2, 4.6 - .115 * (y - 2) ** 2)
        return (r > 6.2) & (r < 7.7) & (abs(x) < np.minimum(szer, .62 * np.maximum(z, 0) + 1.2))
    k.gdzie((KREM, .6), lisc).maluj((ZL, .6), lambda x, y, z: y < 3).maluj((ROZ, 1.4), lambda x, y, z: y > 5)
    wyn["lisc"] = k
    g = Kostki(kr, (-6, 6, -6, 6, -6, 6), swieci=True, cien=(.8, .2, 0, 1.2, .3, .8))
    g.gdzie((SZARY, 0), lambda x, y, z: x * x + y * y + z * z < 27)
    wyn["ziarno"] = g
    # mała kula: ta sama barwa i korona, dwa razy większe kostki
    q = Kostki(kr * 2, (-8, 8, -6, 10, -8, 8))
    q.gdzie((GRAN, 1.4), lambda x, y, z: x * x + y * y + z * z < 27).maluj((ZL, 1.6), lambda x, y, z: (y < -3) | ((y > 1) & (abs(x) < 1)))
    q.gdzie((KREM, .4), lambda x, y, z: okt(x, z, 6) & ~okt(x, z, 4), (-8, 8, -1, 0, -8, 8)).gdzie((ZL, 1), lambda x, y, z: okt(x, z, 6) & ~okt(x, z, 4), (-8, 8, 0, 1, -8, 8))
    q.oba((GRAN, 1), 2, 4, 3, 6, -1, 1).oba((ROZ, 1.4), 2, 4, 4, 5, 0, 1)
    q.pudlo((ZL, .8), -2, 2, -2, 2, 5, 6).pudlo((BRAZ, 1), -1, 1, -1, 1, 5, 6)
    wyn["kulka"] = q
    return wyn


def ksiezyc():
    out = {}
    KR = ((-5.5, 4.5, 3.2), (4.5, 6, 2.2), (2, -1.5, 3.6), (-7, -4.5, 2.2), (8, -3.5, 2.4), (-1, -8.5, 2.4), (-1.5, 9.5, 1.4))
    for n, s in (("ksiezycL", -1), ("ksiezycP", 1)):
        k = Kostki(1, (-15, 15, -15, 15, 0, 2), swieci=True, cien=(1, .4, .2, 1.4, 0, 2))
        k.gdzie((SZARY, 1), lambda x, y, z: (x * x + y * y < 14.6 ** 2) & (x * s > 0))
        k.maluj((SZARY, .1), lambda x, y, z: (x * x + y * y > 12.8 ** 2) & (y - x > 1)).maluj((SZARY, 2.2), lambda x, y, z: (x * x + y * y > 13 ** 2) & (y - x < -3))
        k.usun(lambda x, y, z: x * x + y * y > 13.8 ** 2, (-15, 15, -15, 15, 1, 2))
        for a, b, r in KR:
            k.usun(lambda x, y, z: (x - a) ** 2 + (y - b) ** 2 < r * r, (-15, 15, -15, 15, 1, 2)).maluj((SZARY, 2.6), lambda x, y, z: (x - a) ** 2 + (y - b) ** 2 < r * r, (-15, 15, -15, 15, 0, 1))
        out[n] = k
    return out


def chmury():
    out = {}  # kłęby na płaskim spodzie: (x, z, promień, wysokość)
    for n, l in (("chmura1", ((0, 0, 6, 9), (-7, 1, 5, 6), (7, 0, 5.4, 7), (-12.5, 0, 3.4, 3.6), (13, 1, 3.4, 4), (3, 2.4, 4, 5))), ("chmura2", ((-4, 0, 6.4, 8), (4, .5, 5.6, 10), (11, 0, 4.4, 5), (-11.5, .5, 4, 4.6), (0, 2.6, 4.4, 5.4))), ("chmura3", ((-2, 0, 4.4, 6), (4, 0, 3.8, 4.2), (-7, .4, 2.8, 3)))):
        k = Kostki(.7, (-18, 18, 0, 11, -7, 7))
        for x0, z0, r, h in l:
            k.gdzie((CHM, 1.6), lambda x, y, z: ((x - x0) / r) ** 2 + ((z - z0) / (.8 * r)) ** 2 + (y / h) ** 2.4 < 1)
        k.maluj((CHM, 2.8), lambda x, y, z: y < 1).maluj((CHM, 2.1), lambda x, y, z: (y > 1) & (y < 3)).maluj((CHM, 1), lambda x, y, z: y > 5)
        out[n] = k
    return out


def stadion():
    k = Kostki(1, (-32, 32, 0, 10, -25, 25)); los = np.random.default_rng(4)
    prost = lambda x, z, a, b, c: (abs(x) < a) & (abs(z) < b) & (abs(x) + abs(z) < a + b - c)
    k.gdzie((KAM, 3.4), lambda x, y, z: prost(x, z, 32, 25, 9))
    for i, h in enumerate((8, 6, 4, 2)):
        k.usun(lambda x, y, z: prost(x, z, 30 - 2 * i, 23 - 2 * i, 8) & (y > h))
    k.maluj((GRAN, 2.6), lambda x, y, z: prost(x, z, 30, 23, 8))
    tlum = los.random((64, 50))
    for q, r in ((.10, ZL), (.18, ROZ), (.26, SZAF)):  # kibice: jasne piksele na trybunach
        k.maluj((r, 1.6), lambda x, y, z: prost(x, z, 30, 23, 8) & (y > 2) & (tlum[(x + 31.5).astype(int), (z + 24.5).astype(int)] < q) & (tlum[(x + 31.5).astype(int), (z + 24.5).astype(int)] >= q - .08))
    k.usun(lambda x, y, z: prost(x, z, 22, 15, 5) & (y > 1))
    m = (-32, 32, 0, 1, -25, 25)
    k.maluj((TRAWA, 1.4), lambda x, y, z: prost(x, z, 22, 15, 5), m).maluj((TRAWA, 2.2), lambda x, y, z: prost(x, z, 22, 15, 5) & (np.floor((x + 32) / 4) % 2 == 0), m)
    b = lambda x, z, a, c: (abs(x) < a) & (abs(z) < c) & ~((abs(x) < a - 1) & (abs(z) < c - 1))
    k.maluj((KREM, 0), lambda x, y, z: b(x, z, 20, 13) | ((abs(x) < 1) & (abs(z) < 13)) | (okt(x, z, 5) & ~okt(x, z, 4)) | ((abs(x) > 13) & (abs(x) < 20) & (abs(z) < 7) & ~((abs(x) > 14) & (abs(z) < 6))), m)
    s = Kostki(.5, (-6, 6, 0, 40, -2, 3))
    s.pudlo((KAM, 2.4), -1, 1, 0, 32, -1, 1).pudlo((KAM, 3), -6, 6, 32, 40, -1, 1)
    p = Kostki(.5, (-6, 6, 32, 40, 1, 2), swieci=True)
    p.gdzie((KREM, 0, 0), lambda x, y, z: (np.floor(x + 6) % 4 < 3) & (np.floor(y) % 4 > 0))
    return {"stadion": k, "maszt": s, "lampy": p}


def niebianskie():
    k = Kostki(1, (-15, 15, -15, 15, -6, 0), swieci=True, cien=(.5, .5, 0, 1, 0, 0))
    BL = rampa("fffdf0 fff2b8 b8f8f0 6ce0f0 40b4f0 2c78dc")
    for i, r in enumerate((14.6, 12.4, 10, 7.6, 5.2)):  # studnia światła: im bliżej środka, tym głębiej i jaśniej
        k.gdzie((BL, 4.6 - i), lambda x, y, z: x * x + y * y < 14.6 ** 2, (-15, 15, -15, 15, -1 - i, -i)).usun(lambda x, y, z: x * x + y * y < (12.4, 10, 7.6, 5.2, 0)[i] ** 2, (-15, 15, -15, 15, -1 - i, -i))
    p = Kostki(.15, (-3, 3, 0, 15, 0, 1), staw=(0, 1.1, .07))
    for y, a in enumerate((1, 1, 1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1, 1)):
        p.pudlo((KREM, .2 if y > 3 else 1.6), -a, a, y, y + 1, 0, 1)
    p.pudlo((ZL, .6), 0, 1, 0, 11, 0, 1)
    return {"wrota": k, "pioro": p}


def polnocne():
    d = Kostki(1, (-15, 15, -15, 15, 0, 2), cien=(.5, -.2, -.5, 1, 0, 1))
    d.gdzie((CZERN, 1.6), lambda x, y, z: x * x + y * y < 14.2 ** 2).maluj((CZERN, .4), lambda x, y, z: (x * x + y * y > 12.4 ** 2) & (y - x > 2))
    u = Kostki(1, (-1, 9, 0, 13, 0, 2), cien=(.5, -.2, -.5, 1, 0, 1), staw=(0, 2, 0))
    for a, b, y in ((0, 9, 0), (0, 9, 1), (0, 9, 2), (0, 9, 3), (1, 9, 4), (1, 8, 5), (2, 8, 6), (2, 7, 7), (3, 7, 8), (3, 6, 9), (4, 6, 10), (4, 5, 11)):
        u.pudlo((CZERN, 1.4), a, b, y, y + 1, 0, 2)
    for a, b, y in ((3, 7, 3), (3, 7, 4), (3, 6, 5), (4, 6, 6), (4, 5, 7)):
        u.pudlo((OGN, 3), a, b, y, y + 1, 0, 2)  # jaśniejsze wnętrze z obu stron: drugie ucho jest odwrócone
    e = Kostki(.5, (-6, 6, -4, 4, 0, 1), swieci=True, cien=(0,) * 6)  # lewe oko lisa: zewnętrzny kącik wysoko, pionowa źrenica w środku złota
    e.obraz(-6, 3, ["aaa.........", "aaaaaa......", ".aaabPaaa...", ".aabbPPbbbb.", "..bbbPPbbbbb", "...bbbPbbbbb", "....cccccccc", "......cccc.."], {"a": (ZL, .3), "b": (ZL, 1.1), "c": (ZL, 2.2), "P": (CZERN, 4)}, 0)
    # olbrzymi ogon z nocnego nieba: świeci fioletem, ma jaśniejszy brzeg, gwiazdy i złoty czub; staw u nasady
    o = Kostki(.75, (-5, 5, 0, 27, -1, 2), swieci=True, cien=(.4, .2, 0, .8, 0, 1))
    szer = [1.2, 1.4, 1.6, 2, 2.4, 2.8, 3.2, 3.6, 4, 4.3, 4.6, 4.8, 4.9, 4.9, 4.8, 4.6, 4.4, 4.1, 3.8, 3.4, 3, 2.6, 2.2, 1.8, 1.4, 1.1, .8]
    sr = lambda y: 1.1 * np.sin(y * .23)
    pol = lambda y: np.interp(y, np.arange(27) + .5, szer)
    o.gdzie((OGN, 1), lambda x, y, z: abs(x) < pol(y), (-5, 5, 0, 27, 0, 1)).gdzie((OGN, 3), lambda x, y, z: abs(x) < pol(y) - 1.4, (-5, 5, 0, 27, 1, 2)).maluj((OGN, 2.4), lambda x, y, z: y > 12, (-5, 5, 0, 27, 1, 2))
    o.maluj((ZL, 1.6), lambda x, y, z: y > 20 + 1.6 * (np.floor(x + 5) % 2)).maluj((ZL, .2), lambda x, y, z: y > 23)
    for x, y in ((-2, 8), (1, 11), (-1, 15), (2, 17), (0, 5), (-3, 13)):
        o.pudlo((KREM, .2), x, x + 1, y, y + 1, 1, 2)
    return {"zacmienie": d, "ucho": u, "slepie": e, "ogon": o}


def drobne():
    k = Kostki(.25, (-4, 4, 0, 24, -4, 4))
    for r, a, b, t in ((3.4, 0, 9, 3), (2.7, 9, 16, 2.2), (1.7, 16, 21, 1.3), (.9, 21, 24, 0)):
        k.gdzie((LOD, t), lambda x, y, z: okt(x, z, r, 1.5), (-4, 4, a, b, -4, 4))
    k.maluj((LOD, .7), lambda x, y, z: (x < -1) & (z > 0) & (y < 18))
    p = Kostki(.5, (-4, 4, -8, 0, -4, 4))
    p.pudlo((KAM, 1.4), -4, 4, -8, 0, -4, 4).maluj((ZL, 1.8), lambda x, y, z: ((abs(x) > 3) | (abs(z) > 3)) & (y > -1)).maluj((KAM, 2.4), lambda x, y, z: (abs(x) < 3) & (y < -1) & (np.floor(y) % 2 == 0))
    r = Kostki(.05, (-20, 20, 0, 1, -20, 20), swieci=True, cien=(1, .4, 0, 2, .6, 1))  # cienki krąg światła
    r.gdzie((SZARY, .2), lambda x, y, z: okt(x, z, 20) & ~okt(x, z, 18.2))
    w = Kostki(1, (-6, 6, 0, 70, 0, 1), swieci=True, cien=(0,) * 6)
    for i in range(10):
        w.gdzie((SZARY, 0, 0), lambda x, y, z: abs(x) < 1 + .5 * i + .01, (-6, 6, 12 + 5 * i, 17 + 5 * i, 0, 1))
    w.tylko = 4  # sama ścianka przednia: przez przezroczystą kostkę widać by było jej boki
    o = []
    for l in ((1.6, 2.6, 3.2, 3.4, 3.2, 2.8, 2.4, 1.9, 1.5, 1.1, .8, .8), (1.2, 1.8, 2.2, 2, 1.7, 1.3, 1, .7)):  # płomień i jego jasny środek
        f = Kostki(.25, (-4, 4, 0, 12, -4, 4), swieci=True, cien=(.7, .1, 0, 1, .3, .8))
        for y, q in enumerate(l):
            f.gdzie((SZARY, .2 * (y % 2)), lambda x, y_, z: okt(x - .7 * math.sin(y * .7), z, q, 1.5), (-4, 4, y, y + 1, -4, 4))
        o.append(f)
    return {"krysztal": k, "podest": p, "pierscien": r, "promien": w, "ogien": o[0], "zar": o[1]}


BEZ = {"chmura1", "chmura2", "chmura3", "plotno", "ksiezycL", "ksiezycP", "pierscien", "promien", "ziarno", "ogien", "zar"}  # barwione w grze: bez obrazka cegiełek


def wszystkie():
    w = {}
    for f in (podloga, schody, tron, kolumna, sztandar, postument, korona, obrecz, kula, ksiezyc, chmury, stadion, niebianskie, polnocne, drobne):
        w.update(f())
    return w


def luau(w):
    o = ["-- Kształty: swiat/kula_krola/model.py. Siedem znaków na ściankę (barwa, kierunek, x, y, z, boki), czyta to KulaKrolaSiatki.luau. Nie poprawiaj ręcznie.", "local MODELE = {"]
    for n, k in w.items():
        b, _ = k.scianki()
        pola = ["krok = %.4g" % k.krok, "lo = Vector3.new(%d, %d, %d)" % tuple(k.lo)]
        if any(k.staw):
            pola.append("staw = Vector3.new(%.4g, %.4g, %.4g)" % tuple(k.staw))
        if k.swieci:
            pola.append("neon = true")
        if n in BEZ:
            pola.append("bez = true")
        o.append("\t%s = { %s, barwy = \"%s\", q = [[%s]] }," % (n, ", ".join(pola), "".join(b), k.zapis()))
    return "\n".join(o + ["}"]) + "\n"


def wloz(blok, tresc):  # podmienia blok między -- <NAZWA> i -- </NAZWA>
    s = open(DANE, encoding="utf-8").read() if os.path.exists(DANE) else "-- Dane sceny ROYAL ORB (KulaKrola.luau): kształty i ruch z Blendera. Pisze je swiat/kula_krola/ (model.py, zapiecz.py).\n-- <MODELE>\n-- </MODELE>\n-- <RUCH>\n-- </RUCH>\n-- <UKLAD>\n-- </UKLAD>\nreturn { MODELE = MODELE, RUCH = RUCH, UKLAD = UKLAD }\n"
    s, n = re.subn(r"-- <%s>\n.*?-- </%s>" % (blok, blok), lambda _: "-- <%s>\n%s-- </%s>" % (blok, tresc, blok), s, flags=re.S)
    assert n == 1
    open(DANE, "w", encoding="utf-8", newline="\n").write(s)
    return len(s)


if __name__ == "__main__":
    w = wszystkie(); suma = 0
    for n, k in w.items():
        print("%-11s %5d trójkątów, barw %2d" % (n, k.ile(), len(k.scianki()[0]))); suma += k.ile()
    if "--geom" in sys.argv:
        p = sys.argv[sys.argv.index("--geom") + 1]; d = {}
        for n, k in w.items():
            r = k.rogi(); d[n + "_v"] = np.array([q[0] for q in r], np.float32); d[n + "_b"] = np.array([q[2] for q in r]); d[n + "_s"] = np.array([k.swieci, n in BEZ]); d[n + "_k"] = np.array(k.krok)
        np.savez_compressed(p, **d); print("geometria", p)
    print("razem %d trójkątów; KulaKrolaDane.luau %d znaków" % (suma, wloz("MODELE", luau(w))))
