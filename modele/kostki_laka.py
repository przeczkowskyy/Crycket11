# -*- coding: utf-8 -*-
"""Zwierzaki łąki i dwa pierwsze z pustyni z małych kostek (styl MIX): krolik, kaczka, jelen, jez, fenek, skarabeusz. Lis jest w kostki_zwierzaki.py.

python -B modele/kostki_laka.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Kostka 0,14 studa. Stawy są takie jak w dawnych gładkich modelach, bo chód i skoki prowadzi ten sam kod. Część po prawej patrzącego leży przy x < 0.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_zwierzaki import *  # noqa: E402,F403
from kostki_zwierzaki import Kostki, buzia, LINIA  # noqa: E402

SNIEG = rampa("ffffff ffffff fcf8ff e6dcfc c4b4f0 9c88d6")
KURCZAK = rampa("fff4ac ffea7c ffd648 f8b632 e08a24 b06428")
DZIOB = rampa("ffc070 ffa040 ff8018 e86414 c04a18 8c3420")
SARNA = rampa("fff8e8 ffedcc ffdeb0 f4c698 d8a884 b08070")
KOPYTO = rampa("c88a5c b87448 a05e38 844828 64341f 4a2820")
KONICZ = rampa("a6ec50 84d838 5cba22 469c1e 347a22 245a26")
SELEDYN = rampa("f0ffba e2fb98 cef27e aad860 86b64e 5e8c44")
KRZAK = rampa("8ed854 6cbe40 4ca234 3a882e 2a6c2c 1e5030")
PLATEK = rampa("ffcce8 ffa6d6 ff7ec0 ee589f c83c84 962c68")
WYDMA = rampa("ffeec8 ffe2ae ffd296 f0b878 d0945c a87050")
SMIETANA = rampa("fffdf6 fff8ea fff0de f0d8c4 d0b4a4 a48c86")
TURKUS = rampa("90f8e6 62eeda 36dcca 1cbcb4 149c9e 127a86")
SKARB = rampa("fff28c ffe256 ffcb2c f0a61e cc7e1c 9a5a20")
WSTAZKA = rampa("ff8a7c ff5c58 f4303c cc2038 9c1c3c 70183c")
ROZOWE = rampa("ffc4cc ffaab6 ff929f ea7488 c85c78 984864")
LISTKI, KL = ("..gg..", "..gg..", "ggccgg", "ggccgg", "..gg..", "..gg.."), {"g": KONICZ, "c": (KONICZ, 3.5)}  # czterolistna koniczyna


def stawy(m, tulow, glowa, **reszta):
    """tułów, głowa i kości parami: nazwa = (rodzic, x, y, z) zakłada L i P; „Noga1” daje NogaL1 i NogaP1"""
    m.kosc("Tulow", "", tulow).kosc("Glowa", "Tulow", glowa)
    for n, (ro, x, y, z) in reszta.items():
        if x == 0:
            m.kosc(n, ro, (0, y, z))
            continue
        a, nr = (n[:-1], n[-1]) if n[-1].isdigit() else (n, "")
        for s, q in ((-1, "L"), (1, "P")):
            m.kosc(a + q + nr, ro, (s * x, y, z))


def para(m, *kosci):
    """odbija w lustrze kości lewe na prawe: UchoL → UchoP, NogaL1 → NogaP1"""
    for n in kosci:
        m.lustro(n, n.replace("L", "P"))


def plaskorzezba(m, k, wiersze, klucz, x, y, z0, z1):
    """obrazek z kostek ustawiony przodem; x: najmniejszy x (prawy brzeg patrzącego), y: górny brzeg"""
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(reversed(w)):
            if zn != ".":
                m.pudlo(k, klucz[zn], x + c, x + c + 1, y - r - 1, y - r, z0, z1)


def krolik():
    m = Kostki()
    stawy(m, (0, .5540, .1511), (0, .8664, -.0806), Ucho=("Glowa", .3023, 1.7530, -.1411), Noga1=("Tulow", .3123, .3223, -.2620), Noga2=("Tulow", .3123, .3223, .4836), Ogon=("Tulow", 0, .6044, .7053))
    m.pudlo("Tulow", SNIEG, -3, 3, 2, 7, -4, 4)
    m.pudlo("Glowa", SNIEG, -5, 5, 7, 14, -6, 2).pudlo("Glowa", SNIEG, -4, 4, 6, 7, -6, 1).pudlo("Glowa", SNIEG, -1, 1, 14, 15, -4, -2)
    buzia(m, 11, -6, (SNIEG, 4), nos="FF7E96")
    # koniczyna przy uchu, po prawej patrzącego
    x, y = -5.2, 14.4
    for dx, dy in ((0, 1.35), (0, -1.35), (1.35, 0), (-1.35, 0)):
        m.klocek("Glowa", KONICZ, x + dx - .95, x + dx + .95, y + dy - .95, y + dy + .95, -7.1, -5.6)
    m.klocek("Glowa", (KONICZ, 3), x - .5, x + .5, y - .5, y + .5, -7.3, -6)
    # uszy z różowym środkiem
    m.pudlo("UchoL", SNIEG, -5, -1, 13, 18, -3, 0).pudlo("UchoL", SNIEG, -4, -1, 18, 19, -3, 0)
    m.obraz("UchoL", "przod", 2, 17, ["rr"] * 4, {"r": ROZOWE})
    # przednie łapy, tylne z udem
    m.pudlo("NogaL1", SNIEG, -3, -1, 1, 3, -5, -2).pudlo("NogaL1", (SNIEG, 3), -3, -1, 0, 1, -5, -2)
    m.pudlo("NogaL2", SNIEG, -4, -1, 1, 5, 0, 4).pudlo("NogaL2", (SNIEG, 3), -4, -1, 0, 1, -1, 4)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.pudlo("Ogon", SNIEG, -3, 1, 3, 6, 4, 7).pudlo("Ogon", SNIEG, -2, 0, 6, 7, 4, 6)
    return m.zwierzak("krolik")


def kaczka():
    m = Kostki()
    stawy(m, (0, .5603, .0467), (0, 1.0085, -.0187), Skrz=("Tulow", .5789, .9151, -.0187), Noga1=("Tulow", .2334, .2801, 0))
    m.pudlo("Tulow", KURCZAK, -3, 3, 2, 7, -4, 4).pudlo("Tulow", KURCZAK, -2, 2, 4, 7, 4, 5).pudlo("Tulow", KURCZAK, -1, 1, 5, 8, 5, 6)
    m.pudlo("Glowa", KURCZAK, -5, 5, 7, 14, -5, 3).pudlo("Glowa", KURCZAK, -4, 4, 6, 7, -5, 2)
    m.maluj("Glowa", WSTAZKA, lambda x, y, z: 12 < y < 14)
    m.obraz("Glowa", "gora", -4, 4, ["." * 8] + ["yyyyyyyy"] * 6, {"y": (KURCZAK, 3)})
    m.pudlo("Glowa", KURCZAK, -3, 3, 14, 15, -4, 1).pudlo("Glowa", KURCZAK, -2, 2, 15, 16, -3, 0).pudlo("Glowa", KURCZAK, -1, 1, 16, 17, -2, 0)
    m.pudlo("Glowa", WSTAZKA, -7, -5, 13, 15, 0, 2).pudlo("Glowa", WSTAZKA, -8, -5, 11, 13, 1, 3)  # węzeł opaski
    buzia(m, 10, -5, (KURCZAK, 4), usta=None)
    m.pudlo("Glowa", DZIOB, -2, 2, 7, 8, -7, -5).pudlo("Glowa", DZIOB, -1, 1, 8, 9, -6, -5)
    m.pudlo("SkrzL", KURCZAK, -5, -3, 4, 7, -2, 4).pudlo("SkrzL", (KURCZAK, 3), -5, -3, 3, 4, 0, 5)
    m.pudlo("NogaL1", (DZIOB, 3), -3, -1, 1, 2, -2, 0).pudlo("NogaL1", DZIOB, -3, -1, 0, 1, -5, 0)
    para(m, "SkrzL", "NogaL1")
    return m.zwierzak("kaczka")


def jelen():
    m = Kostki()
    stawy(m, (0, .7310, .1667), (0, 1.0866, -.1334), Ucho=("Glowa", .5557, 1.6868, -.1778), Noga1=("Tulow", .2667, .4865, -.2223), Noga2=("Tulow", .2667, .4865, .5557), Ogon=("Tulow", 0, .9310, .7335))
    m.pudlo("Tulow", SARNA, -3, 3, 3, 8, -4, 5)
    m.pudlo("Glowa", SARNA, -5, 5, 8, 15, -6, 2).pudlo("Glowa", SARNA, -4, 4, 7, 8, -6, 1).pudlo("Glowa", SARNA, -1, 1, 15, 16, -5, -2)
    buzia(m, 12, -6, (SARNA, 4))
    m.naklejka("Tulow", "przod", -1.5, 6.4, -4, LISTKI, KL)
    # poroże z listkami
    for s in (-1, 1):
        def p(b, x0, x1, *q):
            m.pudlo("Glowa", b, *((x0, x1) if s > 0 else (-x1, -x0)), *q)
        p(SKARB, 2, 4, 15, 17, -3, -1), p(SKARB, 3, 5, 16, 20, -3, -1)
        p(KONICZ, 5, 7, 17, 19, -3, -1), p(KONICZ, 1, 3, 18, 19, -3, -1)
    m.pudlo("UchoL", SARNA, -7, -4, 10, 13, -3, -1).pudlo("UchoL", SARNA, -9, -6, 11, 14, -3, -1)
    m.obraz("UchoL", "przod", 5, 12, [".rr", "rr."], {"r": ROZOWE})
    m.pudlo("NogaL1", SARNA, -3, -1, 1, 4, -5, -2).pudlo("NogaL1", KOPYTO, -3, -1, 0, 1, -5, -2)
    m.pudlo("NogaL2", SARNA, -4, -1, 3, 7, 1, 5).pudlo("NogaL2", SARNA, -4, -1, 1, 3, 2, 5).pudlo("NogaL2", KOPYTO, -4, -1, 0, 1, 2, 5)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.naklejka("NogaL2", "lewo", 1.5, 6.5, -4, LISTKI, KL)
    m.naklejka("NogaP2", "prawo", -4.5, 6.5, 4, LISTKI, KL)
    m.pudlo("Ogon", SARNA, -1, 1, 6, 8, 5, 6).pudlo("Ogon", SARNA, -2, 1, 7, 10, 6, 8)
    return m.zwierzak("jelen")


def jez():
    m = Kostki(.13, brzeg=0)  # bez jaśniejszych brzegów: krzak ma dużo klocków, a każdy brzeg to dodatkowe trójkąty
    stawy(m, (0, .5996, .1002), (0, .8602, -.2004), Reka=("Tulow", .5011, .7800, -.6615), Noga1=("Tulow", .3207, .2588, -.4009), Noga2=("Tulow", .3207, .2588, .4410))
    # krzak: kula z klocków 2 × 2 × 2, co drugi wystaje o kostkę
    c, r = (0, 7.5, 2), (8.1, 7.6, 6.6)
    for i in range(-4, 4):
        for j in range(0, 8):
            for k in range(-2, 6):
                p = (i * 2 + 1, j * 2 + 2, k * 2)
                d = [(a - b) / e for a, b, e in zip(p, c, r)]
                q = sum(a * a for a in d)
                if q > 1.02 or (k == -2 and j < 5):
                    continue
                los = (i * 7 + j * 5 + k * 3) % 5
                b = (KRZAK, (1.6, 1, 2.4, 1.6, 3)[los])
                x, y, z = i * 2, j * 2 + 1, k * 2 - 1
                m.pudlo("Tulow", b, x, x + 2, y, y + 2, z, z + 2)
                if q > .5 and (i + j + k) % 2 == 0:
                    o = max(range(3), key=lambda a: abs(d[a]))
                    s = 1 if d[o] > 0 else -1
                    a = [x, y, z]
                    a[o] += 2 if s > 0 else -1
                    e = [2, 2, 2]
                    e[o] = 1
                    m.pudlo("Tulow", b, a[0], a[0] + e[0], a[1], a[1] + e[1], a[2], a[2] + e[2])
    m.pudlo("Tulow", SELEDYN, -3, 3, 2, 6, -5, -2)
    m.pudlo("Glowa", SELEDYN, -5, 5, 5, 11, -7, -2).pudlo("Glowa", SELEDYN, -4, 4, 4, 5, -7, -2)
    buzia(m, 9, -7, (SELEDYN, 4), dol=.1)
    for x in (-6, 3):
        m.pudlo("Glowa", SELEDYN, x, x + 3, 10, 13, -6, -4)
    m.obraz("Glowa", "przod", -5, 11, ["r"], {"r": ROZOWE}); m.obraz("Glowa", "przod", 4, 11, ["r"], {"r": ROZOWE})
    # kwiat z pięciu płatków, po prawej patrzącego
    plaskorzezba(m, "Tulow", ("..pp..", "..pp..", "ppzzpp", "ppzzpp", ".pddp.", "pp..pp"), {"p": PLATEK, "d": (PLATEK, 3), "z": SKARB}, -8, 17, -5, -3)
    m.pudlo("Tulow", (KRZAK, 3), -6, -4, 12, 15, -3, 1)
    m.pudlo("RekaL", SELEDYN, -6, -4, 2, 5, -5, -3)
    m.pudlo("NogaL1", SELEDYN, -4, -1, 0, 3, -6, -2)
    m.pudlo("NogaL2", SELEDYN, -4, -1, 0, 2, 2, 6)
    para(m, "RekaL", "NogaL1", "NogaL2")
    return m.zwierzak("jez")


def fenek():
    m = Kostki()
    stawy(m, (0, .5486, .1544), (0, .8574, -.1103), Ucho=("Glowa", .3970, 1.6072, -.1323), Noga1=("Tulow", .2536, .3722, -.2426), Noga2=("Tulow", .2536, .3722, .4631), Ogon=("Tulow", 0, .5486, .6065))
    m.pudlo("Tulow", WYDMA, -3, 3, 2, 7, -4, 4)
    m.pudlo("Tulow", SMIETANA, -3, 3, 5, 6, -5, -4).pudlo("Tulow", SMIETANA, -2, 2, 4, 5, -5, -4)
    m.pudlo("Glowa", WYDMA, -5, 5, 7, 13, -6, 2).pudlo("Glowa", SMIETANA, -4, 4, 6, 7, -6, 1).pudlo("Glowa", WYDMA, -1, 1, 13, 14, -4, -1)
    m.pudlo("Glowa", SMIETANA, -6, 6, 7, 9, -6, -4).pudlo("Glowa", SMIETANA, -5, 5, 7, 9, -4, -2)
    m.obraz("Glowa", "przod", -5, 9, ["s..ssss..s"], {"s": SMIETANA}); m.obraz("Glowa", "przod", -1, 10, ["ss"], {"s": SMIETANA})
    buzia(m, 11, -6, (WYDMA, 4))
    # wielkie uszy: rysunek od przodu, od wewnętrznej krawędzi na zewnątrz
    U = ["....####", "...##PP#", "..##PPP#", ".##PPPP#", "##PPPPP#", "##PssPP#", "...ssPP#", "....sPP#", "....#P#.", "....##.."]
    for r, w in enumerate(U):
        for c, zn in enumerate(w):
            if zn != ".":
                m.pudlo("UchoL", WYDMA, -2 - c, -1 - c, 18 - r, 19 - r, -3, -1)
    m.obraz("UchoL", "przod", 1, 18, [w.replace("#", ".") for w in U], {"P": ROZOWE, "s": SMIETANA})
    m.pudlo("NogaL1", WYDMA, -3, -1, 1, 3, -5, -2).pudlo("NogaL1", (WYDMA, 3), -3, -1, 0, 1, -5, -2)
    m.pudlo("NogaL2", WYDMA, -4, -1, 1, 6, 0, 4).pudlo("NogaL2", (WYDMA, 3), -4, -1, 0, 1, 0, 4)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.pudlo("Ogon", WYDMA, -2, 1, 3, 5, 4, 6).pudlo("Ogon", WYDMA, -5, -1, 4, 8, 5, 9).pudlo("Ogon", KOPYTO, -6, -2, 8, 10, 6, 10).pudlo("Ogon", KOPYTO, -5, -3, 10, 11, 7, 9)
    return m.zwierzak("fenek")


def skarabeusz():
    m = Kostki()
    stawy(m, (0, .7068, .3069), (0, .7477, -.1637), Ucho=("Glowa", .3887, 1.2182, -.5114), Noga1=("Tulow", .5319, .4204, -.63), Noga2=("Tulow", .5319, .4204, .2864), Noga3=("Tulow", .5319, .4204, .8183))
    # pancerz schodkami, złota obręcz i rant
    m.pudlo("Tulow", TURKUS, -5, 5, 2, 8, -1, 8).pudlo("Tulow", TURKUS, -4, 4, 8, 10, -1, 8).pudlo("Tulow", TURKUS, -3, 3, 10, 11, -1, 7).pudlo("Tulow", TURKUS, -4, 4, 3, 8, 8, 9)
    m.pudlo("Tulow", SKARB, -6, 6, 3, 4, -2, 9)
    for x, y in ((6, 8), (5, 10), (4, 11)):
        m.pudlo("Tulow", SKARB, -x, x, 3, y, -2, -1)
    m.pudlo("Glowa", TURKUS, -5, 5, 2, 9, -7, -2)
    m.pudlo("Glowa", TURKUS, -1, 1, 9, 10, -4, -2)
    buzia(m, 7, -7, (TURKUS, 4))
    R = ["##..", ".##.", "..##", "..##", ".##.", "##.."]
    for r, w in enumerate(R):
        for c, zn in enumerate(w):
            if zn == "#":
                m.pudlo("UchoL", SKARB, -3 - c, -2 - c, 14 - r, 15 - r, -5, -3)
    for n, x, z in (("NogaL1", -5, -5), ("NogaL2", -6, 1), ("NogaL3", -6, 5)):  # przednie całe pod głową, żeby nie odstawały, gdy się rozgląda
        m.pudlo(n, TURKUS, x, x + 2, 1, 3, z, z + 2).pudlo(n, (TURKUS, 3), x, x + 2, 0, 1, z, z + 2)
    para(m, "UchoL", "NogaL1", "NogaL2", "NogaL3")
    return m.zwierzak("skarabeusz")


WSZYSTKIE = {"krolik": krolik, "kaczka": kaczka, "jelen": jelen, "jez": jez, "fenek": fenek, "skarabeusz": skarabeusz}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
