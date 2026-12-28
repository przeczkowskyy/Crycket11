# -*- coding: utf-8 -*-
"""Ikony sklepu: paczki łapek i mocy, prezent, koniczyna na 30 minut, herb klubu, Captain Corgi. Bryły → Blender → piksele (zrob.py)."""
import math, os, random
import numpy as np
from bryly import *  # noqa: F401,F403
import piksele, zrob as Z

W = 48  # ikona paczki: 48 × 48 pikseli rysunku = 96 × 96 jednostek


# ---------------------------------------------------------------- rzeczy, z których składają się ikony
def kopiec(b, x, y, z, rx, rz, h, ile, r=6.0, gr=2.0, los=1, M=None, przod=.55):
    """góra monet: wypełniona złotem kopuła, na niej monety pod różnymi kątami; te z przodu pokazują łapę"""
    g = random.Random(los)
    B = zloz(np.eye(4) if M is None else M, T(x, y, z))
    pr = [(1, 0), (.93, .3), (.76, .58), (.5, .82), (.2, .97), (0, 1)]
    b.obrotowa("zloto_c", [(a, c * h) for a, c in pr], 10, B @ S(rx * .93, .93, rz * .93))
    for i in range(ile):
        u = (i + .5) / ile
        c = 1 - u * .96  # wysokość na kopule
        kat = i * 137.5 + g.uniform(-14, 14)
        q = math.sqrt(max(0, 1 - c * c))
        px, pz = q * math.cos(math.radians(kat)), q * math.sin(math.radians(kat))
        poch = 90 * (1 - q) + g.uniform(-22, 22)  # na szczycie leżą, z boku stoją oparte o kopiec
        b.moneta(r * g.uniform(.92, 1.06), gr, zloz(B, T(px * rx, c * h, pz * rz), Ry(math.degrees(math.atan2(px, pz)) * (1 - przod) + g.uniform(-16, 16)), Rx(-poch * (1 - przod * .55)), Rz(g.uniform(-40, 40))), n=12)


def udko(b, M, r=1.0, m="mieso"):
    """pieczone udko z kością, w górę od 0 do ok. 26 r"""
    b.obrotowa(m, [(0, 0), (4.4, .8), (7.2, 3.6), (8, 7), (7, 10.6), (4.6, 14), (2.6, 16.6), (2.2, 17)], 12, zloz(M, S(r)))
    b.walec("kosc", 1.7 * r, 7.5 * r, 8, zloz(M, T(0, 16 * r)))
    for s in (-1, 1):
        b.kula("kosc", 2.5 * r, 8, 5, zloz(M, T(s * 1.9 * r, 24.2 * r)))


def puszka(b, M, r=5.0, h=15.0, m="blekit"):
    """napój mocy: puszka z piorunem"""
    c = b.nowa()
    b.obrotowa(["stal", m, m, "stal", "stal"], [(r * .84, 0), (r, h * .09), (r, h * .86), (r * .80, h * .95), (r * .80, h), (0, h)], 14, M, c)
    b.plyta("piorun", [(x * r * .72, y * h * .33) for x, y in PIORUN], r - .4, r + .5, zloz(M, T(0, h * .46)))


def miska(b, M, r, h, m="czerwien", rant="zloto", znak=True):
    c = b.nowa()
    b.obrotowa([m, m, m, rant, rant, m], [(r * .62, 0), (r * .74, h * .10), (r * .95, h * .55), (r, h * .78), (r * 1.06, h * .80), (r * 1.06, h), (r * .92, h), (r * .8, h * .7)][:7] + [(0, h * .72)], 18, M, c)
    if znak:
        b.plyta("piorun", [(x * h * .46, y * h * .42) for x, y in PIORUN], r * .93, r * 1.02, zloz(M, T(0, h * .42), Rx(8)), bok="plomien")


def kokarda(b, M, r, m="zloto"):
    for s in (-1, 1):
        w = [(0, 0), (s * .9 * r, .75 * r), (s * 1.5 * r, .62 * r), (s * 1.62 * r, .1 * r), (s * 1.3 * r, -.28 * r)]
        b.plyta(m, w, -.28 * r, .28 * r, M, bok="zloto_c")
        b.plyta(m, [(0, 0), (s * .75 * r, -.95 * r), (s * 1.12 * r, -.62 * r)], -.2 * r, .2 * r, M, bok="zloto_c")
    b.kula(m, .42 * r, 8, 5, M)


CYFRY = {"3": ("###", "..#", ".##", "..#", "###"), "0": ("###", "#.#", "#.#", "#.#", "###"), "2": ("###", "..#", "###", "#..", "###")}


def liczba(b, t, M, px, gr, m="piorun"):
    """cyfry z klocków, środek dołu w (0, 0)"""
    sz = len(t) * 4 - 1
    for i, z in enumerate(t):
        c = b.nowa()
        for y, w in enumerate(CYFRY[z]):
            for x, q in enumerate(w):
                if q == "#":
                    X, Y = (i * 4 + x - sz / 2) * px, (4 - y) * px
                    b.pudlo({"f": m, "*": "plomien"}, X, X + px, Y, Y + px, -gr, 0, M, c)


# ---------------------------------------------------------------- paczki łapek
def lapki1():
    b = Bryly()
    n = b.nowa()
    b.obrotowa("fiolet", [(9, 0), (13, 1.2), (15, 5), (15, 9.5), (13, 14), (9.4, 17.6), (7.6, 19)], 14, None, n)
    b.obrotowa("fiolet", [(7.4, 21), (9.6, 23), (12.8, 25.4), (11.8, 25.8), (8, 23.6)], 14, None, b.nowa())
    b.obrotowa("zloto", [(7.6, 17.8), (9.8, 18.4), (10, 20.8), (7.6, 21.6)], 14)
    for w in lapa(9):
        b.plyta("zloto", w, 0, 1.8, zloz(T(-1, 8, 13.9), Rx(6)), bok="zloto_c")
    for x, y, z, ry, rx, rz in ((-5.6, 29.4, 1.5, -10, -6, 12), (6, 30.4, 0, 12, -6, -10), (.4, 27, 6.5, 0, -16, 0)):
        b.moneta(7.6, 2.4, zloz(T(x, y, z), Ry(ry), Rx(rx), Rz(rz)), 14)
    b.moneta(7, 2.4, zloz(T(17.6, 6.6, 9), Ry(20), Rx(-12), Rz(-10)), 14)
    return b, dict(kat=0, wys=14)


def lapki2():
    b = Bryly()
    X, H, D = 18, 17, 9  # pół szerokości, wysokość, pół głębokości
    b.pudlo("drewno", -X, X, 0, H, -D, D, bez="g")
    for x0, x1 in ((-X - .7, -X + 3.4), (X - 3.4, X + .7)):  # okucia
        b.pudlo("zloto", x0, x1, 0, H + .6, -D - .7, D + .9, bez="g")
    b.pudlo("zloto", -X - .7, X + .7, H - 1.6, H + 1, D - .4, D + 1.4)
    M = zloz(T(0, H + 1, -D), Rx(-80))  # otwarte wieko: widać fioletową wyściółkę w złotej ramie
    w = [(0, 0), (0, 5), (3, 9), (9, 11), (14, 9), (17, 5), (17, 0)]  # (głębokość, wysokość)
    for x0, x1, m in ((-X, X, "drewno"), (-X - .7, -X + 3, "zloto"), (X - 3, X + .7, "zloto")):
        c, g = b.nowa(), .8 if m == "zloto" else 0
        q = [(z, y + (g if y > 0 else 0)) for z, y in w]
        for (z0, y0), (z1, y1) in zip(q, q[1:]):
            b.sciana(m, [(x0, y0, z0), (x0, y1, z1), (x1, y1, z1), (x1, y0, z0)], M, c)
            b.sciana("fiolet" if m == "drewno" else m, [(x0, y0 * .84, z0 * .9 + .8), (x1, y0 * .84, z0 * .9 + .8), (x1, y1 * .84, z1 * .9 + .8), (x0, y1 * .84, z1 * .9 + .8)], M, c)
        for x in (x0, x1):
            b.sciana(m, [(x, y, z) for z, y in q][::1 if x == x0 else -1], M, c)
        b.pudlo("zloto", x0, x1, -.4, 1.6, 15.4, 18, M, c)
    b.obrotowa("zloto", [(1, 0), (.9, .4), (.6, .8), (0, 1)], 12, zloz(T(0, H - 1, 0), S(14.5, 6, 7.5)))
    for x, y, z, ry, rx, rz in ((-9.4, 21, 2, -12, -14, 10), (9.4, 21, 2, 12, -14, -14), (-5, 26, -3, -4, -10, -8), (5.4, 26, -3, 6, -10, 12), (0, 21.4, 5.4, 0, -18, 0)):
        b.moneta(7.6, 2.6, zloz(T(x, y, z), Ry(ry), Rx(rx), Rz(rz)), 14)
    b.pudlo("zloto", -5, 5, H - 9.4, H + 2.4, D, D + 2.6)  # zamek z łapą
    for q in lapa(4.9):
        b.plyta("zloto_l", q, D + 2.6, D + 3.2, T(0, H - 3.4))
    b.moneta(7, 2.4, zloz(T(-16.4, 6.4, D + 5), Ry(8), Rx(-12), Rz(12)), 14)
    return b, dict(kat=20, wys=17)


def sztabka(b, M, s=7.6, w=4.0, g=9.0):
    c = b.nowa()
    d = [(-s / 2, 0), (s / 2, 0), (s * .36, w), (-s * .36, w)]
    b.plyta("zloto", d, -g / 2, g / 2, M, c, przod="zloto")


def lapki3():
    """królewski sejf z otwartymi drzwiami: na półce sztabki, na dole i przed nim monety"""
    b = Bryly()
    X, Y0, H, D, r = 18, 3, 44, 10, 4.2
    b.pudlo("granat", -X, X, Y0, H, -D, D - .1, bez="f")
    c = b.nowa()
    for x0, x1, y0, y1 in ((-X, X, H - r, H), (-X, X, Y0, Y0 + r), (-X, -X + r, Y0 + r, H - r), (X - r, X, Y0 + r, H - r)):
        b.sciana("granat", [(x0, y0, D), (x1, y0, D), (x1, y1, D), (x0, y1, D)], None, c)
    xi, y0, y1 = X - r, Y0 + r, H - r
    b.sciana("noc", [(-xi, y0, -D + 2), (xi, y0, -D + 2), (xi, y1, -D + 2), (-xi, y1, -D + 2)])
    for s in (-1, 1):
        b.sciana("fiolet_c", [(s * xi, y0, D), (s * xi, y0, -D + 2), (s * xi, y1, -D + 2), (s * xi, y1, D)][::-s], None)
        b.pudlo("zloto", *sorted((s * xi, s * (xi - 1.2))), y0, y1, D - 1, D + .8)
        b.pudlo("zloto_c", s * (X - 4) - 3, s * (X - 4) + 3, 0, Y0, -D + 1, D - .5)
        b.walec("zloto", 1.5, 1.2, 8, zloz(T(s * (X - 2.2), H - 2.2, D), Rx(90)), bez_dna=True)
    b.pudlo("zloto", -xi, xi, y1 - 1.2, y1, D - 1, D + .8)
    for x in (-12, 0, 12):
        b.pudlo("granat", x - 3, x + 3, H, H + 2.4, -4, 5)
    b.pudlo("zloto", -xi, xi, 25, 26.6, -D + 2, D - 1)  # półka
    for x, y in ((-8.6, 26.6), (0, 26.6), (8.6, 26.6), (-4.3, 31), (4.3, 31)):
        sztabka(b, T(x, y, 3 if y < 30 else 0), 7.4, 4.2, 9)
    for x, y, z, ry, rx, rz in ((-7.4, 15.6, 4, -8, -8, 14), (7.6, 15.6, 4, 8, -8, -12), (0, 13.4, 9.5, 0, -10, 4), (-12.4, 6.8, 14, -10, -10, -10), (12, 6.8, 14, 10, -10, 12), (19, 6.6, 11, 16, -12, -14)):
        b.moneta(7.4, 2.6, zloz(T(x, y, z), Ry(ry), Rx(rx), Rz(rz)), 14)
    b.moneta(7.2, 2.6, zloz(T(1.4, 1.4, 19), Rx(-76)), 14)
    # drzwi otwarte w lewo: widać ich środek ze złotym kołem
    M = zloz(T(-X, 0, D), Ry(-107))
    b.pudlo("granat", 0, 2 * xi + 2, y0 - 1, y1 + 1, -2.4, 2.4, M)
    b.pudlo("fiolet", 2.4, 2 * xi - .4, y0 + 1.4, y1 - 1.4, -3.4, -2.4, M)
    b.obrotowa("zloto", [(5, 0), (8, 0), (8, 2), (5, 2), (5, 0)], 12, zloz(M, T(xi + 1, 23.5, -3.4), Rx(-90)))
    b.pudlo("zloto", xi - 7.5, xi + 9.5, 22.4, 24.6, -5, -3.4, M)
    b.pudlo("zloto", xi - .1, xi + 2.1, 15, 32, -5, -3.4, M)
    return b, dict(kat=6, wys=12)


# ---------------------------------------------------------------- paczki mocy
def moc1():
    b = Bryly()
    miska(b, None, 13.5, 11)
    udko(b, zloz(T(-3, 9, 0), Rz(20)), .98)
    b.plyta("piorun", [(x * 9.5, y * 9.5) for x, y in PIORUN], -1.7, 1.7, zloz(T(8.6, 20.5, 2), Ry(-10), Rz(-14)), bok="plomien")
    return b, dict(kat=0, wys=18)


def moc2():
    b = Bryly()
    miska(b, None, 17, 13)
    udko(b, zloz(T(-5.5, 10, 2), Ry(8), Rz(30)), 1.02)
    udko(b, zloz(T(6, 10, 1), Ry(-8), Rz(-26)), 1.0, "mieso_j")
    puszka(b, zloz(T(-.4, 14, -4), Rz(-3)), 6.4, 21)
    b.plyta("piorun", [(x * 9, y * 9) for x, y in PIORUN], -1.6, 1.6, zloz(T(0, 15, 12), Rx(-12), Rz(4)), bok="plomien")
    return b, dict(kat=0, wys=18)


def moc3():
    b = Bryly()
    c = b.nowa()  # złoty kocioł z fioletowym pasem
    r, h = 18, 15
    b.obrotowa(["zloto", "zloto", "fiolet", "zloto", "zloto", "zloto", "zloto", "mieso"], [(r * .6, 0), (r * .8, 1.6), (r * .95, 5), (r, 10.4), (r * 1.0, 11.6), (r * 1.09, 11.8), (r * 1.09, h), (r * .94, h), (0, h * .8)], 18, None, c)
    b.plyta("piorun", [(x * 6.4, y * 6) for x, y in PIORUN], r * .96, r * 1.05, zloz(T(0, 7), Rx(6)), bok="plomien")
    for s in (-1, 1):
        puszka(b, zloz(T(s * 9, 14, -6), Rz(-s * 8)), 6, 24, "blekit" if s < 0 else "czerwien")
        udko(b, zloz(T(s * 9.6, 11, 4), Ry(-s * 8), Rz(-s * 27)), 1.0, "mieso_j" if s > 0 else "mieso")
    udko(b, zloz(T(0, 15, -2), Rz(3)), 1.12, "mieso")
    b.plyta("piorun", [(x * 14, y * 14) for x, y in PIORUN], -2.4, 2.4, zloz(T(.5, 24, 13), Rx(-8), Rz(-4)), bok="plomien")
    return b, dict(kat=0, wys=16)


# ---------------------------------------------------------------- nagrody
def prezent():
    b = Bryly()
    X, H, D = 15, 18, 12
    b.pudlo("fiolet", -X, X, 0, H, -D, D)
    b.pudlo("zloto", -3.2, 3.2, 0, H, -D - .5, D + .8)
    b.pudlo("zloto", -X - .8, X + .8, 0, H, -3.2, 3.2, bez="gd")
    M = zloz(T(0, H + .6, -D - 1), Rx(-13))
    b.pudlo("piorun", -X + 1, X - 1, H - .5, H + 1.4, -D + 1, D - .8, swieci=True)
    b.pudlo("fiolet", -X - 2, X + 2, 0, 6.5, 0, 2 * D + 3.5, M)
    b.pudlo("zloto", -3.6, 3.6, -.3, 7.2, -.4, 2 * D + 4.3, M)
    b.pudlo("zloto", -X - 2.6, X + 2.6, -.3, 7.2, D - 1.8, D + 5, M)
    kokarda(b, zloz(M, T(0, 11.6, D + 1.6)), 7.4)
    b.walec("zloto", 6.4, 1.6, 12, zloz(T(0, 9, D + .6), Rx(90)), bez_dna=True)  # pieczęć z łapą
    for q in lapa(5.6):
        b.plyta("zloto_l", q, D + 2.2, D + 2.7, T(0, 9))
    return b, dict(kat=18, wys=20)


def szczescie30():
    b = Bryly()
    n = b.nowa()
    for i in range(4):
        M = zloz(T(-1, 24, 0), Rz(45 + 90 * i), T(0, 1.2))
        b.plyta("zielen", serce(17.5), -3.5, 1.5, zloz(M, Rx(-9)), b.nowa())
        b.plyta("zielen", [(x, y + 2.4) for x, y in serce(12.6)], 1.5, 3.4, zloz(M, Rx(-5)), b.nowa())
    b.kula("zielen", 2.4, 8, 5, T(-1, 24, 3))
    b.plyta("zielen", [(-2, 20), (.5, 20), (-2, 10), (-6.5, 2.4), (-9.5, 4), (-5.6, 11)], -1.6, 1.6)
    liczba(b, "30", T(9, 0, 12), 3.4, 4.5)
    return b, dict(kat=0, wys=12)


TARCZA = [(-1, .92), (-.52, 1), (0, .90), (.52, 1), (1, .92), (1, .05), (.82, -.48), (.44, -.88), (0, -1.12), (-.44, -.88), (-.82, -.48), (-1, .05)]


def klub():
    b = Bryly()
    M = T(0, 21, 0)
    b.plyta("zloto", [(x * 17.5, y * 18.5) for x, y in TARCZA], -3.5, 2.4, M, bok="zloto_c")
    b.plyta("fiolet", [(x * 14.4, y * 15.2) for x, y in TARCZA], 2, 3.2, M)
    for x in (-9.2, 9.2):  # pasy barw klubu
        b.plyta("fiolet_c", [(x - 2.3, -9), (x + 2.3, -9), (x + 2.3, 12), (x - 2.3, 12)], 3, 3.7, M)
    for q in lapa(11.2):
        b.plyta("zloto", q, 3.2, 6.6, zloz(M, T(0, .2)), bok="zloto_c")
    for i, (x, h) in enumerate(((-9.6, 7), (-4.8, 5.4), (0, 9), (4.8, 5.4), (9.6, 7))):  # korona nad tarczą
        b.pudlo("zloto", x - 2.4, x + 2.4, 0, h, -2.6, 1.8, zloz(M, T(0, 17.5)), 9100)
    for x, m in ((-7.2, "blekit"), (0, "czerwien"), (7.2, "blekit")):
        b.pudlo(m, x - 1.5, x + 1.5, 1.4, 4.4, 1.6, 3, zloz(M, T(0, 17.5)))
    return b, dict(kat=10, wys=8)


# ---------------------------------------------------------------- Captain Corgi: siedzi i macha
def poza_kapitana(t=0.0):
    """t w obrotach (0–1): machanie łapą, kiwanie głową, uszy, ogon i szalik; koniec łączy się z początkiem"""
    s = lambda f, p=0.0: math.sin(2 * math.pi * (f * t + p))
    return {"Tulow": (34, 0, 0), "Glowa": (-30 + 2.0 * s(1), 0, 5 + 3 * s(1, .1)), "UchoL": (3 * s(2, .1), 0, 4 * s(2, .25)), "UchoP": (3 * s(2, .1), 0, -4 * s(2, .15)),
            "NogaL1": (-34, 0, -5), "NogaP1": (-30, 0, 150 + 20 * s(2)), "NogaL2": (56, 14, 0), "NogaP2": (56, -14, 0),
            "Ogon": (0, 26 * s(2, .3), 0), "OgonSzalik": (-34, 0, 4 * s(1, .4)), "OgonWiatr": (-20, 9 * s(1, .2), 7 * s(2, .55))}


def kapitan(t=0.0, W_=69, H_=82):
    from kostki_klub import kapitan as model
    b = Bryly()
    b.model(model(), Ry(-22), poza_kapitana(t), przesun={"NogaP1": (.40, .30, -.16), "NogaL1": (-.02, 0, -.06)})
    return b, dict(kat=0, wys=12, dal=9)


# ---------------------------------------------------------------- zakładki, 16 × 16 pikseli
def z_lapa():
    b = Bryly()
    for q in lapa(10):
        b.plyta("zloto", [(x * 1.12, y * 1.16) for x, y in q], -2.4, 2.4, Ry(-8), bok="zloto_c")
    return b, dict(wys=8)


def z_prezent():
    b = Bryly()
    b.pudlo("fiolet", -8, 8, 0, 9, -6, 6)
    b.pudlo("fiolet", -9.4, 9.4, 9, 13, -7.2, 7.2)
    b.pudlo("zloto", -2, 2, 0, 13.4, 6, 8)
    b.pudlo("zloto", -2, 2, 12.6, 13.8, -7.2, 7.6)
    for s in (-1, 1):
        b.plyta("zloto", [(0, 0), (s * 3.4, 5), (s * 7.4, 4.6), (s * 6.6, .6)], -1.4, 1.4, T(0, 13.4, 1), bok="zloto_c")
    return b, dict(wys=14, kat=0)


ZAKL = {"zakl_strike": z_lapa, "zakl_free": z_prezent}  # pozostałe ikonki zakładek rysuje piksel po pikselu narzedzia/mix/ui_sklep2.py
IKONY = {"lapki1": lapki1, "lapki2": lapki2, "lapki3": lapki3, "moc1": moc1, "moc2": moc2, "moc3": moc3, "prezent": prezent, "szczescie30": szczescie30, "klub": klub}
SKALA = {"lapki1": .98, "moc1": .98}  # małe paczki są mniejsze także na obrazku


def zrob(tylko=None, bez=False):
    n = [q for q in IKONY if not tylko or q in tylko]
    for q in n:
        b, k = IKONY[q]()
        b.zapisz(os.path.join(Z.ROB, q + ".npz"), W, W, k=10, dopasuj=True, zapas=1, **k)
    if not tylko or "kapitan" in tylko:
        b, k = kapitan()
        b.zapisz(os.path.join(Z.ROB, "kapitan.npz"), 58, 60, k=10, dopasuj=True, zapas=1, **k)
        n.append("kapitan")
    for q in ZAKL:
        if not tylko or q in tylko:
            b, k = ZAKL[q]()
            b.zapisz(os.path.join(Z.ROB, q + ".npz"), 16, 16, k=16, dopasuj=True, zapas=1, **k)
            n.append(q)
    if n and not bez:
        Z.swiatlo(n)
    for q in n:
        o = piksele.rysunek(os.path.join(Z.ROB, q + ".npz"), spoina=(7, 4.5) if q == "lapki2" else None, spoina_mat=("drewno",))
        Z.zapisz("zw_kapitan" if q == "kapitan" else q, o)
