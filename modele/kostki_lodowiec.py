# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy AURORA GLACIER z małych kostek (styl MIX): mors, sowa, mamut, yeti, narwal, kapsula_lodowiec.
Wzory: górny rząd arkusza mix18_zwierzaki i czwarte pole trzeciego rzędu w mix19_rzeczy. Układ i zasady jak w kostki_ocean.py i kostki_kosmos.py.

python -B modele/kostki_lodowiec.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:mors zwierzak:narwal:diamond kapsula:lodowiec:0.6

RUCH daje nazwa kości (cztery pierwsze litery, wspolne/Zwierzaki/init.luau): UchoTraba to trąba mamuta (kołysze się jak ucho),
Skrz… macha, Oczy… stoi sztywno na rodzicu (zorza i gwiazdy narwala). Kły, rogi i róg są częścią głowy, bo nie mogą się ruszać.
Staw tułowia i głowy leży w środku części: gra liczy pudełko części symetrycznie od stawu (kadry kapsuły, podgląd).
FUTRO mamuta i yeti to kosmyki z kep(): klocki bez ścianek, których nie widać. Rzędy zachodzą na siebie jak dachówki i na zmianę są jaśniejsze i ciemniejsze.
ŚWIECI tylko narwal: zorza na bokach i gwiazdy na grzbiecie.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_kosmos import Gwiezdny  # noqa: E402
from kostki_laka import para  # noqa: E402
from kostki_zwierzaki import LINIA, OKO, PYSZCZEK, buzia  # noqa: E402

MORSOWY = zywa("d89c86 c48069 ae6655 924c44 743a3e 542c36")
BEZOWY = zywa("fff0d8 ffe2c0 f8cea4 e0ae88 b88470 8a6060")
KIEL = zywa("ffffff fffcf6 fcf4ea e6d8d4 c0aebc 9484a0")
SZALIK = zywa("b4f8d8 8cecc4 62d4a6 46b48e 348c7c 28686c")
SNIEZNY = zywa("ffffff fcfcff f0eefa dad6ec b6b0d4 8c86b2")
PLAMKA = zywa("a0a4b8 868a9e 6a6e84 565872 444460 36324e")
LOD = zywa("d4f8ff a8ecff 74d4fc 4cb4f0 388ccc 30669c")
LAPKA = zywa("ffe48c ffd050 fcb424 ec941c c47020 8c5028")
MAMUCI = zywa("d08a74 bc6e5a a4564a 86403e 66303a 462434")
CIOS = zywa("fffaec fff0d8 fce2c0 e8c49c c09c88 907478")
CZAPA = zywa("ffffff f8fcff e8f2ff c8dcfc 9cb4e4 7488bc")
NIEBIESKI = zywa("b4d0ff 98bcfc 7ca2f0 6486d8 4e68b4 3e4c88")
ROGOWY = zywa("a4c0fc 86a6f0 688adc 5270c0 40569c 343f78")
TURKUSOWY = zywa("64b0d4 3a8cb8 22709e 1c5a88 1a4470 1a3258")
BRZUSZEK = zywa("ffffff fcfcff f0f2fc d4dcf0 acb8d8 8490b8")
ZLOTO_R = zywa("fff4a4 ffe468 ffcc34 f0a424 c47c24 8c5428")
# co świeci, ma gotowe barwy zamiast ramp
ZIELEN_Z, ROZ_Z, GWIAZDA_Z = "50FFA2", "E45CFF", "74E0FF"

STRONY = {"f": (0, 0, -1), "t": (0, 0, 1), "p": (1, 0, 0), "l": (-1, 0, 0), "g": (0, 1, 0), "d": (0, -1, 0)}


def kep(m, k, barwa, x0, x1, y0, y1, z0, z1, bez=""):
    """klocek o dowolnych wymiarach bez wskazanych ścianek (f przód, t tył, l lewo −X, p prawo +X, g góra, d dół): tych, które siedzą w ciele"""
    ile = len(m.nakl.get(k, []))
    m.klocek(k, barwa, x0, x1, y0, y1, z0, z1)
    zbedne = {STRONY[b] for b in bez}
    m.nakl[k] = m.nakl[k][:ile] + [q for q in m.nakl[k][ile:] if q[1] not in zbedne]
    return m


def kep2(m, k, barwa, x0, x1, y0, y1, z0, z1, bez=""):
    """to samo po obu stronach osi X (podaje się stronę +X)"""
    kep(m, k, barwa, x0, x1, y0, y1, z0, z1, bez)
    return kep(m, k, barwa, -x1, -x0, y0, y1, z0, z1, bez.translate(str.maketrans("lp", "pl")))


def sopel(m, k, x, z, y, wys, gr, barwa=LOD):
    """kryształ lodu ze środkiem podstawy w (x, y, z): słup i dwa coraz węższe, jaśniejsze stopnie"""
    for od, do, g, t in ((0, .74, 1, 2), (.74, .9, .72, 1), (.9, 1, .4, 0)):
        r = gr * g / 2
        kep(m, k, (barwa, t), x - r, x + r, y + wys * od, y + wys * do, z - r, z + r, "d")
    return m


def odbij(m, *kosci):
    """jak para(), ale razem z klockami i naklejkami (NogaL1 → NogaP1)"""
    para(m, *kosci)
    for n in kosci:
        for r, d, b in m.nakl.get(n, []):
            m.nakl.setdefault(n.replace("L", "P"), []).append(([(-x, y, z) for x, y, z in r][::-1], (-d[0], d[1], d[2]), b))


def cetki(m, k, sciana, g, lista, barwa=PLAMKA, px=1.25):
    """ciemne plamki na ściance: lista (a, v) lewych górnych rogów jak w naklejka()"""
    for a, v in lista:
        m.wzorek(k, sciana, a, v, g, ["c"], {"c": barwa}, px)


def mors():
    """gruby leniuch na płetwach: beżowy pysk, dwa długie kły, miętowy szalik z frędzlami"""
    m = Gwiezdny(.125)
    m.kosc("Tulow", "", (0, .55, .1)).kosc("Glowa", "Tulow", (0, 1.45, -.4))
    pary(m, ("Noga#1", "Tulow", (.75, .4, -.35)))
    m.kosc("Ogon", "Tulow", (0, .25, 1.2))
    m.pudlo("Tulow", MORSOWY, -6, 6, 0, 9, -5, 4).pudlo("Tulow", MORSOWY, -5, 5, 0, 6, 4, 7).pudlo("Tulow", MORSOWY, -4, 4, 0, 4, 7, 9)
    # szalik: pas pod brodą i koniec z frędzlami po prawej patrzącego
    m.pudlo("Tulow", SZALIK, -7, 7, 7, 9, -6, 4)
    m.pudlo("Tulow", (SZALIK, 1.6), -7, -4, 4, 7, -7, -5).pudlo("Tulow", (SZALIK, 1.6), -7, -4, 7, 9, -7, -6)
    for x in (-7, -5.9, -4.8):
        kep(m, "Tulow", (SZALIK, 2.4), x, x + .8, 2.8, 4, -6.9, -5.9, "g")
    # głowa: u dołu szersza, na czubku schodki
    m.pudlo("Glowa", MORSOWY, -6, 6, 9, 17, -7, 3).pudlo("Glowa", MORSOWY, -7, 7, 9, 15, -7, 2)
    m.pudlo("Glowa", MORSOWY, -5, 5, 17, 18, -6, 2).pudlo("Glowa", MORSOWY, -3, 3, 18, 19, -5, 1)
    m.pudlo("Glowa", BEZOWY, -3, 3, 9, 12, -9, -7).klocek("Glowa", BEZOWY, -3.6, 3.6, 8.8, 11.4, -8.8, -7).pudlo("Glowa", BEZOWY, -2, 2, 12, 13, -9, -7)
    buzia(m, 15, -7, (MORSOWY, 4), usta=None, x=3)
    m.naklejka("Glowa", "przod", -2, 12.6, -9, PYSZCZEK, {"n": OKO, "k": LINIA}, .5)
    # kły
    kep2(m, "Glowa", KIEL, 1.5, 3.1, 5.2, 9.6, -9.4, -7.8, "g")
    kep2(m, "Glowa", (KIEL, 2.6), 1.7, 2.8, 4.2, 5.2, -9.2, -8.1, "g")
    m.pudlo("NogaL1", MORSOWY, -8, -5, 1, 5, -4, 0).pudlo("NogaL1", MORSOWY, -10, -5, 0, 2, -8, -1).pudlo("NogaL1", MORSOWY, -9, -6, 2, 3, -6, -2)
    para(m, "NogaL1")
    m.pudlo("Ogon", MORSOWY, -2, 2, 0, 3, 8, 11)
    for a, b in ((-5, -1), (1, 5)):
        m.pudlo("Ogon", MORSOWY, a, b, 1, 3, 10, 13)
    return m.srodkuj(-2).zwierzak("mors")


def sowa():
    """śnieżna kulka w szare cętki, z koroną z pięciu kryształów lodu; skrzydłami macha w biegu i z radości"""
    m = Gwiezdny(.13)
    m.kosc("Tulow", "", (0, .75, 0)).kosc("Glowa", "Tulow", (0, 2.2, -.2))
    pary(m, ("Skrz#", "Tulow", (.7, 1.1, .05)), ("Noga#1", "Tulow", (.4, .35, 0)))
    m.kosc("Ogon", "Tulow", (0, .6, .5))
    m.pudlo("Tulow", SNIEZNY, -5, 5, 2, 9, -4, 4).pudlo("Tulow", SNIEZNY, -4, 4, 9, 10, -3, 3).pudlo("Tulow", SNIEZNY, -6, 6, 3, 9, -3, 3)
    m.pudlo("Glowa", SNIEZNY, -6, 6, 9, 18, -6, 4).pudlo("Glowa", SNIEZNY, -7, 7, 10, 16, -6, 3).pudlo("Glowa", SNIEZNY, -5, 5, 18, 19, -5, 3)
    buzia(m, 15, -6, (SNIEZNY, 4), usta=None, x=3)
    # dziób
    kep(m, "Glowa", LAPKA, -1.2, 1.2, 12, 13.8, -7.8, -6, "t")
    kep(m, "Glowa", (LAPKA, 3), -.7, .7, 11.2, 12, -7.4, -6, "tg")
    # korona z lodu
    for x, z, w, g in ((0, -.8, 6.6, 2.9), (-3.4, -.8, 4.4, 2.5), (3.4, -.8, 4.4, 2.5), (-1.45, -3.3, 2.9, 2.5), (1.45, -3.3, 2.9, 2.5)):
        sopel(m, "Glowa", x, z, 19, w, g)
    # cętki
    cetki(m, "Tulow", "przod", -4, ((-3.5, 8), (-.4, 8), (2.4, 8), (-2, 5.6), (1, 5.6), (-3.6, 4), (3, 4.4)))
    cetki(m, "Glowa", "przod", -6, ((-2.6, 17.6), (.8, 17.6)))
    for s, z in (("lewo", 1), ("prawo", -1)):
        cetki(m, "Glowa", s, 7 * -z, tuple((a if z > 0 else -a - 1, v) for a, v in ((-3.4, 15), (.4, 14.6), (-1.6, 12.6), (1.4, 11.8))))
        cetki(m, "Skrz" + ("L" if z > 0 else "P"), s, 10 * -z, tuple((a if z > 0 else -a - 1, v) for a, v in ((-1.6, 7.6), (1.2, 7.2), (-.4, 5.4))))
    cetki(m, "Glowa", "tyl", 4, ((-4, 16), (-.6, 16.6), (3, 15.6), (-2.4, 13.4), (1.2, 13), (-4.4, 11.6), (3.6, 11.4)))
    cetki(m, "Glowa", "gora", 19, ((-4, 1.4), (2.8, 1.4), (-.6, 1.8)))
    # skrzydła jak złożone tarcze, łapki z palcami, szary ogonek
    m.pudlo("SkrzL", SNIEZNY, -9, -6, 4, 9, -3, 3).pudlo("SkrzL", SNIEZNY, -10, -9, 4, 8, -2, 3).pudlo("SkrzL", SNIEZNY, -8, -6, 9, 10, -2, 3).pudlo("SkrzL", (SNIEZNY, 2.7), -9, -6, 3, 7, 3, 5).pudlo("SkrzL", (PLAMKA, 1), -8, -6, 2, 4, 2, 6)
    for a, b in ((-4.6, -2.9), (-2.7, -1)):
        kep(m, "NogaL1", LAPKA, a, b, 0, 1.8, -5.6, -1.6)
    m.pudlo("NogaL1", (LAPKA, 3), -4, -2, 1, 3, -3, 0)
    para(m, "SkrzL")
    odbij(m, "NogaL1")
    m.pudlo("Ogon", SNIEZNY, -3, 3, 3, 6, 4, 6).pudlo("Ogon", PLAMKA, -2, 2, 2, 4, 5, 8)
    return m.skaluj(.9).zwierzak("sowa", r=1.08)  # r większe, niż wychodzi z rogów: skrzydła w biegu sięgają dalej


def mamut():
    """kudłaty olbrzym: grzywka z kosmyków, czapa śniegu, zawinięte ciosy, trąba kołysze się jak ucho"""
    m = Gwiezdny(.125)
    m.kosc("Tulow", "", (0, 1.2, .4)).kosc("Glowa", "Tulow", (0, 1.78, -.72))
    pary(m, ("Ucho#", "Glowa", (.75, 1.75, -.5)), ("Noga#1", "Tulow", (.5, .6, -.35)), ("Noga#2", "Tulow", (.5, .6, .8)))
    m.kosc("UchoTraba", "Glowa", (0, 1.55, -1.1)).kosc("Ogon", "Tulow", (0, 1.2, 1.2))
    m.pudlo("Tulow", (MAMUCI, 3.2), -6, 6, 4, 14, 0, 9).pudlo("Tulow", (MAMUCI, 3.2), -5, 5, 4, 14, -4, 0).pudlo("Tulow", MAMUCI, -5, 5, 14, 16, -1, 8).pudlo("Tulow", MAMUCI, -4, 4, 16, 17, 0, 6)
    # kosmyki na bokach i z tyłu w trzech rzędach: im niżej, tym dłuższe i bardziej odstające; co drugi krótszy
    for r, (y0, y1, gr, t) in enumerate(((2.4, 7, 1.7, 2.6), (6.2, 10.6, 1.4, 1.9), (10, 14.4, 1, 1.4))):
        for i in range(4):
            z, c = -4 + 3.1 * i + 1.5 * (r % 2), (i + r) % 2
            kep2(m, "Tulow", (MAMUCI, t + .5 * c), 5.8, 6 + gr - .5 * c, y0 + .9 * c, y1, z, z + 2.8, "l")
        for i in range(4 if r % 2 == 0 else 3):
            x, c = -6 + 3.1 * i + 1.5 * (r % 2), (i + r) % 2
            kep(m, "Tulow", (MAMUCI, t + .5 * c), x, x + 2.8, y0 + .9 * c, y1, 8.8, 9 + gr - .5 * c, "f")
    # głowa
    m.pudlo("Glowa", MAMUCI, -6, 6, 9, 19, -9, 0).pudlo("Glowa", MAMUCI, -5, 5, 19, 20, -8, 0)
    buzia(m, 15, -9, (MAMUCI, 4), usta=None, x=3)
    for x, y, t in ((-7, 16.2, 2.4), (-4.1, 17, 1.7), (-1.3, 15.4, 2.4), (1.5, 17, 1.7), (4.4, 16.2, 2.4)):  # grzywka
        kep(m, "Glowa", (MAMUCI, t), x, x + 2.6, y, 19.4 if abs(x + 1.3) < 4 else 18.6, -10.6 if t > 2 else -10, -8.8, "t")
    for i, z in enumerate((-8.4, -5.4, -2.4)):
        kep2(m, "Glowa", (MAMUCI, 2.4 if i % 2 else 1.7), 5.8, 7.6 if i % 2 else 7.1, 15.2 + (i + 1) % 2, 18.6, z, z + 2.7, "l")
    for x, y in ((-5.8, 13.4), (-2.8, 12.6), (.2, 13.4), (3.2, 12.6)):  # z tyłu, nad grzbietem
        kep(m, "Glowa", (MAMUCI, 1.7 if y < 13 else 2.4), x, x + 2.6, y + 2, 19, -.2, 1 if y < 13 else 1.4, "f")
    # czapa śniegu: dwa stopnie i grudki, które z niej spływają
    kep(m, "Glowa", (CZAPA, 1.4), -4, 4, 19.8, 21.4, -8.2, -1.4, "d")
    kep(m, "Glowa", (CZAPA, 1), -2.2, 2.4, 21.4, 23, -6.6, -2.4, "d")
    for x, z, y in ((-5.15, -9.6, 19.1), (-1.4, -9.4, 19.5), (2.5, -9.8, 18.6)):
        kep(m, "Glowa", (CZAPA, 2.4), x, x + 2.6, y, y + 1.8, z, z + 2.6)
    kep2(m, "Glowa", (CZAPA, 2.4), 3.8, 6.2, 19, 20.8, -5.6, -3, "l")
    # ciosy: w dół i na bok, w górę, czubek do środka
    kep2(m, "Glowa", (CIOS, 2.4), 2.4, 4.6, 6.8, 9.6, -11, -8.8, "g")
    kep2(m, "Glowa", CIOS, 3.4, 8.6, 5.4, 7.6, -12.6, -10.4)
    kep2(m, "Glowa", (CIOS, 1.6), 7.4, 9.6, 6.8, 11.4, -13, -10.8)
    kep2(m, "Glowa", (CIOS, 1.2), 5.9, 8.4, 10.6, 12.4, -13.2, -11.2)
    # trąba z czterech ogniw
    for x, y0, y1, z0, z1, t in ((2, 10.4, 13.6, -11, -8.8, 2.3), (1.85, 7.6, 10.8, -12, -9.4, 1.6), (1.7, 4.8, 8, -12.4, -10, 2.3), (1.55, 2.6, 5.2, -13.6, -10.6, 1.6)):
        kep(m, "UchoTraba", (MAMUCI, t), -x, x, y0, y1, z0, z1)
    m.pudlo("UchoL", MAMUCI, -11, -6, 9, 16, -5, -3).pudlo("UchoL", MAMUCI, -10, -6, 8, 17, -5, -3)
    m.obraz("UchoL", "przod", 6, 15, ["bbbb.", "bbbb.", "bbbb.", "bbbb.", "bbb..", "bbb.."], {"b": BEZOWY})
    for n, z in (("NogaL1", -6), ("NogaL2", 4)):
        m.pudlo(n, (MAMUCI, 2.6), -6, -2, 0, 6, z, z + 4)
        for a in (-5.8, -3.8):  # pazury
            kep(m, n, BEZOWY, a, a + 1.6, 0, 1.8, z - .5, z, "t")
    para(m, "UchoL")
    odbij(m, "NogaL1", "NogaL2")
    for n in ("NogaL1", "NogaL2"):
        m.przesun(n, .12, 0, .1).przesun(n.replace("L", "P"), -.12, 0, .1)
    m.pudlo("Ogon", MAMUCI, -1, 1, 7, 11, 10, 12).pudlo("Ogon", (MAMUCI, 3), -2, 2, 5, 8, 11, 13)
    return m.skaluj(.96).zwierzak("mamut")


def yeti():
    """śnieżny kudłacz z błękitną buzią, zakręconymi rogami i wielkimi łapami, które podnosi z radości"""
    m = Gwiezdny(.12)
    m.kosc("Tulow", "", (0, .9, .05)).kosc("Glowa", "Tulow", (0, 2.1, 0))
    pary(m, ("Reka#", "Tulow", (.85, 1, -.08)), ("Noga#1", "Tulow", (.38, .55, 0)))
    spod = (SNIEZNY, 3.5)  # to, co widać w szparach między kosmykami
    m.pudlo("Tulow", spod, -5, 5, 4, 12, -4, 4)
    m.pudlo("Glowa", spod, -7, 7, 10, 21, -4, 5).pudlo("Glowa", SNIEZNY, -5, 5, 21, 22, -4, 4)
    m.pudlo("Glowa", NIEBIESKI, -6, 6, 11, 20, -6, -4)
    buzia(m, 16, -6, (NIEBIESKI, 4), nos=OKO, x=3)

    def fu(k, c, *q, bez="", obie=False):  # c: 0 jasny, 1 ciemniejszy
        (kep2 if obie else kep)(m, k, (SNIEZNY, 2.4 if c else 1.4), *q, bez)
    # grzywka i broda
    for i, (x, y) in enumerate(((-7.2, 17.8), (-4.3, 18.8), (-1.3, 17.6), (1.7, 18.8), (4.6, 17.8))):
        fu("Glowa", i % 2, x, x + 2.6, y, 21.2 + i % 2 * .5, -7.6 + i % 2 * .6, -3.8, bez="t")
    for i, (x, y) in enumerate(((-6.1, 9), (-3.1, 7.8), (-.0, 8.8), (3.1, 8))):
        fu("Glowa", i % 2, x, x + 2.8, y, 11.6, -7.4 + (i + 1) % 2 * .6, -3.8, bez="t")
    # boki i tył głowy w trzech piętrach, co drugi kosmyk krótszy i ciemniejszy
    for r, y in enumerate((8.6, 12, 15.4)):
        fu("Glowa", (r + 1) % 2, 6, 8 + r % 2 * .5, y + .6, y + 3.6, -7 + r % 2 * .5, -4.2, obie=True)
        for i in range(3):
            c, z = (i + r) % 2, -3.9 + 3 * i + .8 * (r % 2)
            fu("Glowa", c, 6.8, 8.8 - .7 * c, y + .8 * c, y + 4, z, z + 2.7, bez="l", obie=True)
        for i in range(4 if r % 2 else 3):
            c, x = (i + r) % 2, (-5.9 if r % 2 else -4.4) + 3 * i
            fu("Glowa", c, x, x + 2.7, y + .8 * c, y + 4, 4.8, 6.9 - .7 * c, bez="f")
    # czub
    fu("Glowa", 1, -3.8, -.2, 21.6, 23.2, -5.4, -1.6, bez="d")
    fu("Glowa", 0, -.4, 3.4, 21.6, 23.6, -4.4, -.4, bez="d")
    fu("Glowa", 0, -2.4, .8, 22.6, 24.8, -3, .4, bez="d")
    # rogi: na bok, w górę, czubek do środka
    kep2(m, "Glowa", (ROGOWY, 2.6), 5, 8.95, 19, 22.4, -2.8, 1)
    kep2(m, "Glowa", (ROGOWY, 2), 6.8, 10, 21.6, 25.4, -2.6, .7)
    kep2(m, "Glowa", (ROGOWY, 1.2), 6, 8.6, 25, 27.6, -2.2, .2)
    # tułów: kosmyki nad nogami
    for i in range(4):
        x, c = -5.8 + 3 * i, i % 2
        for z0, z1, b in ((-5.6 + .6 * c, -3.8, "tg"), (3.8, 5.6 - .6 * c, "fg")):
            fu("Tulow", c, x, x + 2.7, 3.8 + c * .9, 8.6, z0, z1, bez=b)
    # łapy
    m.pudlo("RekaL", spod, -9, -5, 6, 10, -3, 2)
    fu("RekaL", 0, -10.2, -7.6, 4.8, 9.2, -3.6, -.6)
    fu("RekaL", 1, -9.8, -7.6, 5.4, 9.2, -.3, 2.6)
    fu("RekaL", 1, -7.4, -5.2, 5.2, 9.6, -3.8, 2.2, bez="p")
    m.pudlo("RekaL", NIEBIESKI, -10, -6, 2, 5, -4, 1).pudlo("RekaL", NIEBIESKI, -9, -7, 1, 6, -3, 0)
    m.pudlo("NogaL1", (SNIEZNY, 2.6), -5, -1, 2, 5, -3, 3)
    m.pudlo("NogaL1", NIEBIESKI, -5, -1, 0, 2, -3, 3)
    for a, b in ((-5.3, -3.2), (-2.9, -.8)):
        kep(m, "NogaL1", NIEBIESKI, a, b, 0, 2.2, -6, -2.8, "t")
    odbij(m, "RekaL", "NogaL1")
    m.przesun("NogaL1", .1).przesun("NogaP1", -.1)
    return m.skaluj(1.04).zwierzak("yeti", r=1.15)  # miejsce na łapy uniesione z radości


def narwal():
    """najrzadszy: na bokach płynie świecąca zorza, nad nią gwiazdy, kręcony złoty róg i ogon wysoko w górze"""
    m = Gwiezdny(.13)
    m.kosc("Tulow", "", (0, .85, .9)).kosc("Glowa", "Tulow", (0, 1.6, -.5))
    pary(m, ("Skrz#", "Tulow", (.75, .6, -.15)))
    m.kosc("Ogon", "Tulow", (0, .95, 1.5))
    m.kosc("OczyZorza", "Tulow", neon=True).kosc("OczyZorzaG", "Glowa", neon=True).kosc("OczyZorzaO", "Ogon", neon=True)
    m.pudlo("Glowa", TURKUSOWY, -6, 6, 3, 12, -8, 1).pudlo("Glowa", TURKUSOWY, -5, 5, 12, 13, -7, 1).pudlo("Glowa", TURKUSOWY, -3, 3, 13, 14, -6, 0)
    m.pudlo("Glowa", BRZUSZEK, -5, 5, 1, 3, -9, 1).pudlo("Glowa", BRZUSZEK, -6, 6, 2, 4, -8, 1).pudlo("Glowa", BRZUSZEK, -4, 4, 0, 1, -7, 1)
    buzia(m, 9, -8, (TURKUSOWY, 4), nos=OKO, x=3)
    m.pudlo("Tulow", TURKUSOWY, -6, 6, 3, 12, 1, 5).pudlo("Tulow", TURKUSOWY, -5, 5, 3, 11, 5, 8).pudlo("Tulow", TURKUSOWY, -4, 4, 4, 10, 8, 11).pudlo("Tulow", TURKUSOWY, -3, 3, 5, 10, 11, 13)
    m.pudlo("Tulow", TURKUSOWY, -5, 5, 12, 13, 1, 4)
    # szyja schowana w głowie: gdy głowa się obraca, w szparze widać ją, a nie tło
    m.klocek("Tulow", TURKUSOWY, -5.8, 5.8, 3.8, 11.7, -2, 1.2).klocek("Tulow", BRZUSZEK, -5.7, 5.7, 2.2, 3.8, -2, 1.2).klocek("Tulow", BRZUSZEK, -3.8, 3.8, .3, 2.2, -2, 1.2)
    m.pudlo("Tulow", BRZUSZEK, -6, 6, 2, 4, 1, 5).pudlo("Tulow", BRZUSZEK, -4, 4, 0, 2, 1, 5).pudlo("Tulow", BRZUSZEK, -5, 5, 1, 4, 5, 8).pudlo("Tulow", BRZUSZEK, -4, 4, 3, 5, 8, 11).pudlo("Tulow", BRZUSZEK, -3, 3, 4, 6, 11, 13)
    # róg: każde piętro cieńsze i bardziej wysunięte do przodu
    y, z = 13.6, -3.6
    for i, (r, h) in enumerate(((2, 2.9), (1.75, 2.8), (1.45, 2.7), (1.15, 2.5), (.8, 2.3))):
        kep(m, "Glowa", (ZLOTO_R, 2.2 if i % 2 else 1.4), -r, r, y, y + h, z - r, z + r, "d" if not i else "")
        y, z = y + h - .5, z - .95
    # ogon w górę, płetwy w literę V
    m.pudlo("Ogon", TURKUSOWY, -2, 2, 6, 10, 12, 15).pudlo("Ogon", TURKUSOWY, -1, 1, 9, 17, 14, 16)
    for s in (-1, 1):
        for x0, x1, y0, y1 in ((1, 4, 16, 19), (3, 7, 17, 21)):
            m.pudlo("Ogon", TURKUSOWY, *sorted((s * x0, s * x1)), y0, y1, 13, 16)
    # zorza: wstęga z kostek na boku; (z, y zielonej, y różowej), falą w dół i w górę ku ogonowi; zaczyna się zaraz za okiem, żeby było ją widać z przodu
    def bok(z):
        return 6 if z < 5 else 5 if z < 8 else 4 if z < 11 else 3
    for z, yz, yr in ((-5, 11, 7.2), (-3, 10.4, 6.8), (-1, 9.6, 6), (1, 8.8, 5.2), (3, 8, 4.6), (5, 7.6, 4.6), (7, 7.8, 5), (9, 8.2, 5.8), (11, 8.6, 6.4)):
        n, g = ("OczyZorzaG" if z < 1 else "OczyZorza"), bok(z)
        for y0, h, b in ((yz, 2, ZIELEN_Z), (yr, 1.7, ROZ_Z)):
            kep2(m, n, b, g - .2, g + .45, y0 - h / 2, y0 + h / 2, z + .07, z + 2.07, "l")
    kep2(m, "OczyZorzaO", ZIELEN_Z, 1.8, 2.45, 8.4, 10.4, 12.6, 14.6, "l")
    kep2(m, "OczyZorzaO", ROZ_Z, 1.8, 2.45, 6.4, 8, 12.6, 14.6, "l")
    for y0, y1, b in ((10.6, 12.6, ZIELEN_Z), (13, 14.6, ROZ_Z)):  # dwie obręcze na trzonie ogona
        kep(m, "OczyZorzaO", b, -1.4, 1.4, y0, y1, 13.6, 16.4)
    # gwiazdy
    for z, yg, n in ((2, 11, "OczyZorza"), (6, 9.9, "OczyZorza")):
        kep2(m, n, GWIAZDA_Z, bok(z) - .2, bok(z) + .4, yg - .75, yg + .75, z, z + 1.5, "l")
    for n, x, zz, g in (("OczyZorzaG", -4.6, -4, 13), ("OczyZorzaG", 3.2, -2, 13), ("OczyZorza", -2.4, 2, 13), ("OczyZorza", 1.8, 3.4, 12), ("OczyZorza", -.6, 6, 11)):
        kep(m, n, GWIAZDA_Z, x, x + 1.5, g - .2, g + .5, zz, zz + 1.5, "d")
    for s in (-1, 1):  # świecące końce płetw ogona
        kep(m, "OczyZorzaO", ZIELEN_Z, *sorted((s * 4.8, s * 7.2)), 20, 21.4, 12.8, 16.2)
    m.pudlo("SkrzL", TURKUSOWY, -9, -5, 2, 5, -5, -1).pudlo("SkrzL", TURKUSOWY, -11, -7, 1, 3, -6, -2).pudlo("SkrzL", TURKUSOWY, -12, -9, 0, 2, -7, -3)
    para(m, "SkrzL")
    return m.srodkuj(-3).skaluj(.95).zwierzak("narwal")


def kapsula_lodowiec():
    """Kula z płyt ubitego śniegu, złoty pas i zamek; między uszami wielki oszlifowany kryształ, po bokach zamka po jednym mniejszym, od dołu wtopiona bryła lodu."""
    def skora(x, y, z):
        h = abs(y - 10)
        if y < 6 and abs(x) < (4 if y > 2 else 3) and z < 0:  # lód w misce, pod zamkiem
            return LOD, 1 if x > 0 else 2.2
        return SNIEZNY, 3.2 if 4 < h < 5 or (h < 4 and 5 < abs(x) < 6 and z < 0) else 1.8

    def ozdoby(m):
        k = {"b": (LOD, .2), "j": (LOD, 1), "l": (LOD, 2), "c": (LOD, 2.9)}
        for r, y0, y1 in ((3, 18, 25), (2, 25, 27), (1, 27, 28)):  # słup z czubkiem w schodki; lewa ścianka jasna, prawa ciemna
            m.bryla("Uszy", lambda x, y, z: k["b" if x > 1 else "c" if x < -1 else "j" if y > 25 else "l"], -r, r, y0, y1, -r, r)
        plaskie(m, "Uszy", [".bl.", "jbll", "jblc", "jblc", "jblc", ".blc"], k, 6, 18, -9, 3, lustro=True)
    m = wspolne(skora, (ZLOTO_R, 2.6), ZLOTO_R, LOD, (ZLOTO_R, 3.7), ozdoby)
    return zapisz(m, "kapsula_lodowiec")


WSZYSTKIE = {"kapsula_lodowiec": kapsula_lodowiec, "mors": mors, "sowa": sowa, "mamut": mamut, "yeti": yeti, "narwal": narwal}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
