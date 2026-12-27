# -*- coding: utf-8 -*-
"""BOHATEROWIE FILMU jako zwierzaki z małych kostek (styl MIX): dwojka (Two the Penguin, 2. gol) i dama (Lady Eight, 88. gol). Rzadkość HERO, bez wariantów, każdy w jednej wielkości.
Wygląd z filmu na TikToka: swiat/film_anime/obsada (pisklak, pajeczyca); tu są przepisane na kostki, a nie skopiowane siatki.

python -B modele/kostki_bohaterowie.py [id …] [--ile]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau; --ile: trójkąty każdej kości
python -B modele/kostki_bohaterowie.py --render [id …]  → także narzedzia/mix/sekret/<id>.png: 640 × 640, przezroczyste tło (z tego jest ikona)
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:dwojka:zwykly:small zwierzak:dama [--bieg 1 --t 2.3]

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau), a obaj ruszają się po swojemu (wspolne/Zwierzaki/Sekrety.luau, RUCH i ZYCIE):
dwojka: OgonSzalik → OgonSzalik2 koniec szalika na wietrze, UchoCzub trzy piórka, SkrzL/P płetwy, OczyDziob dolna połowa dzioba (otwiera się).
  Trzy pary oczu leżą w tym samym miejscu: Oczy (zwykłe, mrugają), OczySzok (dwie białe kule z kropką), OczySmiech (∩∩). Widać jedną: pozostałe RUCH cofa w głąb głowy (gest.mina).
dama: osiem ramion Reka{L,P}{1–4} (pasiasty rękaw ze złotym mankietem), na każdym rękawica Dlon{L,P}{1–4}; w spoczynku pary 3 i 4 stoją na ziemi jak nogi. UchoL/P pętle kokardy (rogi),
  OgonWstL/P wstążki z pomponami, OczyM1–OczyM6 małe świecące oczy w diademie (od lewej patrzącego), Oczy duże, półprzymknięte, OczySmiech (∩∩) i OczyUsta (otwarte usta) widać przy śmiechu.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_krol import odbij, render  # noqa: E402
from kostki_sekret import Sekret, prostokaty  # noqa: E402
from woksele import C11, ton  # noqa: E402

# dwojka
GRZBIET = zywa("868eae 666f92 4a5278 3a4162 2b3150 1d2140")
BRZUCH = zywa("ffffff fffefc fcfaf8 e4def0 bab2d4 8c86ac")
DZIOB_D = zywa("ffd898 ffbc58 ff9a2e ee7f26 b85820 7c3c24")
SZAL = zywa("ff9088 f8545c e02c40 b81e38 881834 5c142c")
SZAL_C = zywa("f46868 dc3c4c c02038 981830 70142c 4c1026")
PASEK = zywa("fff0a8 ffdc6c f8bc44 d08c30 9c6428 6c4424")
OCZY_D = {"k": "1B1838", "d": "2A3990", "b": "4569DE", "l": "76AAFF", "c": "BFE8FF", "p": "14122E", "w": "FFFFFF"}
# dama
KAPTUR = zywa("cc98ec ac74d8 9056bc 7444a0 54347a 382258")
TWARZ = zywa("fcf4ff f6e4ff ecccff cca4ec 9c78c0 6e5092")
SLIWKA = zywa("a878d8 8854b8 6a3398 57277f 421e62 2e1646")
SLIWKA_C = zywa("8854b8 6c3c9c 57277f 461e68 341850 24103a")
KOKARDA = zywa("ffb4dc ff80c0 ff4fa3 db2c84 a42068 701a4c")
KOKARDA_J = zywa("ffe0f0 ffc0e0 ff9ccb ec74b0 b44c88 803464")
KOKARDA_C = zywa("ff80c0 f84c9c db2c84 b42070 841a54 581440")
KREM_D = zywa("ffffff fffaf0 fff1de ecd4d0 c0a4b8 907a98")
ZLOTO_D = zywa("fff4a8 ffe070 ffc840 e89c28 b07024 7c4a28")
PERLA = zywa("ffffff fffefc fff8f4 e8dce8 b8a8c8 8c7ca4")
NIC = "B884EC"  # nić pajęczyny na sukni
OCZY_L = {"k": "2A1238", "f": "8A3CC0", "F": "A85CDC", "y": "FFC840", "w": "FFFFFF", "r": "FF5F9E", "R": "C21C68", "p": "2A0A24"}


def obrazek(m, k, x, y, z, wiersze, klucz, px=.5, lustro=False):
    """Pikselowy obrazek przodem do patrzącego z najmniejszej liczby prostokątów; różne barwy na siebie nie zachodzą, więc nic nie migocze.
    x: lewy brzeg patrzącego liczony jak w naklejka() (−x to prawa strona świata), y: górny brzeg, z: ścianka; lustro: odbity w poziomie w tym samym miejscu"""
    pola = {}
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w[::-1] if lustro else w):
            if zn != ".":
                pola.setdefault(zn, []).append((c, -r - 1))
    for zn, p in pola.items():
        for a, b, c, d in prostokaty(p):
            x0, x1, y0, y1 = -(x + b * px), -(x + a * px), y + c * px, y + d * px
            m.nakl.setdefault(k, []).append(([(x1, y0, z - .1), (x0, y0, z - .1), (x0, y1, z - .1), (x1, y1, z - .1)], (0, 0, -1), klucz[zn]))
    return m


OKO_D = """
..kkkkk..
.kdddddk.
kdwwwpddk
kdwwwppdk
kdwwwppdk
kbpppppbk
kbpppppbk
kbbppwwbk
klbbbwwlk
kllllbllk
.kcllllk.
..kkkkk..
""".split()
OKO_SZOK = """
..kkkkk..
.kwwwwwk.
kwwwwwwwk
kwwwwwwwk
kwwwwwwwk
kwwwppwwk
kwwwppwwk
kwwwwwwwk
kwwwwwwwk
kwwwwwwwk
.kwwwwwk.
..kkkkk..
""".split()
OKO_SMIECH = """
...kkk...
..kkkkk..
.kkk.kkk.
kkk...kkk
kk.....kk
""".split()
SERCE_D = [  # biała twarz w kształcie serca na przedniej ściance głowy: 12 kolumn, od góry
    ".www....www.",
    "wwwww..wwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    ".wwwwwwwwww.",
]


def dwojka():
    """najmniejszy zwierzak w grze: szary puch w czerwonym szaliku, głowa prawie większa od reszty, wielkie niebieskie oczy, trzy sterczące piórka"""
    m = Sekret(.07)
    K = m.krok
    m.kosc("Tulow", "", (0, 4 * K, 0)).kosc("Glowa", "Tulow", (0, 10.6 * K, 0))
    pary(m, ("Skrz#", "Tulow", (5.4 * K, 8.6 * K, 0)), ("Noga#1", "Tulow", (2.8 * K, 2 * K, -.4 * K)))
    m.kosc("UchoCzub", "Glowa", (0, 21.6 * K, -1 * K)).kosc("OczyDziob", "Glowa").kosc("Ogon", "Tulow", (0, 3.4 * K, 4 * K))
    m.kosc("OgonSzalik", "Tulow", (-4.4 * K, 10 * K, 4.6 * K)).kosc("OgonSzalik2", "OgonSzalik", (-9.4 * K, 11 * K, 6.8 * K))
    # brzuszek: jajko na dwóch łapkach
    m.pudlo("Tulow", GRZBIET, -5, 5, 1, 10, -4, 4).pudlo("Tulow", GRZBIET, -6, 6, 2, 8, -3, 3).pudlo("Tulow", GRZBIET, -4, 4, 2, 8, 4, 5)
    m.pudlo("Tulow", BRZUCH, -4, 4, 1, 9, -5, -4)
    m.obraz("Tulow", "przod", -5, 8, ["w........w"] * 5, {"w": BRZUCH})
    # głowa
    m.pudlo("Glowa", GRZBIET, -7, 7, 12, 20, -6, 5).pudlo("Glowa", GRZBIET, -6, 6, 11, 21, -7, 6).pudlo("Glowa", GRZBIET, -5, 5, 21, 22, -5, 4)
    m.obraz("Glowa", "przod", -6, 19, SERCE_D, {"w": BRZUCH})
    for s, u in (("lewo", -6), ("prawo", 5)):  # biel zachodzi o kostkę na boki
        m.obraz("Glowa", s, u, 17, ["w"] * 5, {"w": BRZUCH})
    # trzy pary oczu w tym samym miejscu i brwi
    m.kosc("Oczy", "Glowa", (0, 16 * K, -7 * K), stale=True).kosc("OczySzok", "Glowa").kosc("OczySmiech", "Glowa")
    for x in (-5.7, 1.2):
        obrazek(m, "Oczy", x, 19, -7, OKO_D, OCZY_D)
        obrazek(m, "OczySzok", x, 19, -7, OKO_SZOK, OCZY_D)
        obrazek(m, "OczySmiech", x, 17.4, -7, OKO_SMIECH, OCZY_D)
    for s in (-1, 1):
        m.klab_plaski("Oczy", s * 3.6, 19.9, -7.1, 1, .3, "1B1838")
        m.klab_plaski("OczySzok", s * 3.6, 20.6, -7.1, 1, .3, "1B1838")
        m.klab_plaski("OczySmiech", s * 3.6, 19.4, -7.1, 1, .3, "1B1838")
        m.klab_plaski("Glowa", s * 5.1, 12.5, -7.1, .9, .5, "FFB0C2")
    # dziób
    m.klocek("Glowa", DZIOB_D, -1.7, 1.7, 13.7, 15.1, -9.4, -7).klocek("Glowa", DZIOB_D, -1.1, 1.1, 15.1, 15.9, -8.6, -7)
    m.klocek("OczyDziob", (DZIOB_D, 3), -1.2, 1.2, 12.9, 13.7, -8.8, -7)
    # trzy piórka
    m.kloc("UchoCzub", GRZBIET, (.3, 23.4, -1), (1.9, 3.8, 1.8), 0, 0, -8).kloc("UchoCzub", (GRZBIET, 1.4), (1.5, 25.7, -1), (1.7, 2.2, 1.5), 0, 0, -38)
    m.kloc("UchoCzub", GRZBIET, (2.5, 22.4, -1), (1.4, 2.6, 1.5), 0, 0, -42).kloc("UchoCzub", GRZBIET, (-2.4, 22.5, -1), (1.4, 2.8, 1.5), 0, 0, 38)
    # szalik: dwa zwoje ze splotem, żółty pasek, supeł z tyłu i powiewający koniec
    m.klocek("Tulow", SZAL, -6.5, 6.5, 8.2, 10.1, -5.9, 5.3).klocek("Tulow", SZAL_C, -5.9, 5.9, 10.1, 11.7, -5.3, 4.9)
    for x in (-4.4, -1.6, 1.4, 5.2):
        m.klab_plaski("Tulow", x, 9.15, -6, .18, .8, "9C1830")
    m.klocek("Tulow", PASEK, 2, 4.6, 8, 10.3, -6.2, -5.4).klocek("Tulow", (PASEK, 2.6), 2.6, 5, 10.2, 11.9, -5.6, -4.8)
    for s in (-1, 1):
        for z in (-3, 0, 3):
            m.nakl["Tulow"].append(([(s * 6.6, 8.35, z + s * .18), (s * 6.6, 8.35, z - s * .18), (s * 6.6, 9.95, z - s * .18), (s * 6.6, 9.95, z + s * .18)], (s, 0, 0), "9C1830"))
    m.klocek("Tulow", (SZAL, 1.4), -6, -2.8, 8.4, 11.6, 4.6, 6.8)
    m.kloc("OgonSzalik", SZAL, (-7, 10.5, 5.8), (5.6, 3.2, 1), 0, 24, -10).kloc("OgonSzalik2", SZAL, (-11.2, 10.7, 7.6), (4.2, 3.3, .9), 0, 24, 12)
    m.kloc("OgonSzalik2", PASEK, (-13.6, 10.1, 8.7), (1.2, 3.4, 1), 0, 24, 14, bez="p").kloc("OgonSzalik2", SZAL, (-14.7, 9.8, 9.2), (1.2, 3.3, .9), 0, 24, 14, bez="p")
    for j in (-1, 1):
        m.kloc("OgonSzalik2", (SZAL, 1.4), (-15.7, 9.6 + .95 * j, 9.6), (1.2, 1.1, .7), 0, 24, 14, bez="p")
    # płetwy, łapki z trzema palcami, kuper
    m.pudlo("SkrzL", GRZBIET, -7, -5, 3, 9, -2, 2).pudlo("SkrzL", GRZBIET, -7, -5, 2, 3, -1, 2)
    m.pudlo("NogaL1", DZIOB_D, -5, -1, 0, 2, -5, 1).usun("NogaL1", -5, -1, 1, 2, -5, -4)
    for x in (-3.72, -2.38):
        m.klocek("NogaL1", "B85820", x, x + .14, .02, 1.03, -5.12, -4)
    m.przesun("NogaL1", -.1, 0, -.6).przesun("NogaP1", .1, 0, -.6)
    odbij(m, "SkrzL", "NogaL1")
    m.obroc("SkrzL", 0, 0, -16, (-5.4, 8.6, 0)).obroc("SkrzP", 0, 0, 16, (5.4, 8.6, 0))
    m.pudlo("Ogon", GRZBIET, -1, 1, 2, 4, 4, 7).pudlo("Ogon", GRZBIET, -1, 1, 3, 5, 6, 8)
    return m


OKO_L = """
kk.........
.kkkkkkk...
kkffffffk..
.kfFFFFffk.
..yyyyyyyyk
.kwRRRRRwwk
.kwRppRRwwk
.kwRppwRwwk
.kwwRrrwwk.
..kwwwwwk..
...kkkkk...
""".split()
TWARZ_L = [  # jasna twarz-serce: 12 kolumn, od góry
    "..ww....ww..",
    ".wwwww.wwww.",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    "wwwwwwwwwwww",
    ".wwwwwwwwww.",
    "..wwwwwwww..",
]
USTA_L = [".rr.rr.", "rrrrrrr", ".RRRRR."]
SMIECH_L = [".kkkkkkk.", "kwwwwwwwk", "kRRRRRRRk", ".kRrrrRk.", "..kkkkk.."]
SERCE_L = [".rr.rr.", "rjjrrrr", "rjrrrrr", "rrrrrrc", ".rrrrc.", "..rrc..", "...c..."]
OSEMKA = [".yy.", "y..y", ".yy.", "y..y", ".yy."]


def petla(m, k, s, pkt, sze, z0, z1):
    """pętla kokardy wzdłuż łuku pkt (x, y) o połowach szerokości sze: z przodu trzy fałdy wzdłuż łuku (ciemna, jasna, zwykła), środkowa wypukła; s: strona, z0 i z1: przód i tył"""
    n = len(pkt)
    brzeg = []
    for i, (x, y) in enumerate(pkt):
        a, b = pkt[max(i - 1, 0)], pkt[min(i + 1, n - 1)]
        w = (b[0] - a[0], b[1] - a[1])
        d = math.hypot(*w)
        brzeg.append(lambda f, z, x=x, y=y, nx=w[1] / d * sze[i], ny=-w[0] / d * sze[i]: (s * (x + nx * f), y + ny * f, z))  # f: 1 na zewnątrz łuku, −1 w środku
    for i in range(n - 1):
        p, q = brzeg[i], brzeg[i + 1]
        for f0, f1, za, zb, bar in ((1, .4, .7, 0, KOKARDA_C), (.4, -.15, 0, 0, KOKARDA_J), (-.15, -1, 0, .7, KOKARDA)):
            m.sc(k, [p(f0, z0 + za), q(f0, z0 + za), q(f1, z0 + zb), p(f1, z0 + zb)], bar, n=(0, 0, -1))
        m.sc(k, [p(1, z1), q(1, z1), q(-1, z1), p(-1, z1)], KOKARDA_C, n=(0, 0, 1))
        for f, bar in ((1, KOKARDA), (-1, KOKARDA_J)):
            sr = tuple((c + e) / 2 for c, e in zip(p(0, 0), q(0, 0)))
            m.sc(k, [p(f, z0 + .7), q(f, z0 + .7), q(f, z1), p(f, z1)], bar, srodek=(sr[0], sr[1], (z0 + .7 + z1) / 2))
    g = brzeg[-1]
    m.sc(k, [g(1, z0 + .7), g(-1, z0 + .7), g(-1, z1), g(1, z1)], KOKARDA_J, n=(0, 1, 0))


def ramie(m, nr, bark, lokiec, nadg, palce, dlon, gr=1.9):
    """Lewe ramię numer nr: pasiasty rękaw od barku przez łokieć do nadgarstka, złoty mankiet i rękawica bramkarska. palce: kierunek palców, dlon: dokąd patrzy wierzch dłoni (z sercem)"""
    K, r, d = m.krok, "RekaL%d" % nr, "DlonL%d" % nr
    m.kosc(r, "Tulow", tuple(q * K for q in bark)).kosc(d, r, tuple(q * K for q in nadg))
    pol = tuple((a + b) / 2 for a, b in zip(lokiec, nadg))
    pas = (KOKARDA, SLIWKA_C)
    for i, (a, b) in enumerate(((bark, lokiec), (lokiec, pol), (pol, nadg))):
        m.pret(r, pas[i % 2], a, b, gr)

    def norm(v):
        n = math.sqrt(sum(q * q for q in v))
        return tuple(q / n for q in v)
    G = norm(palce)
    p = sum(a * b for a, b in zip(dlon, G))
    P = norm(tuple(a - p * b for a, b in zip(dlon, G)))  # przód dłoni
    B = (G[1] * P[2] - G[2] * P[1], G[2] * P[0] - G[0] * P[2], G[0] * P[1] - G[1] * P[0])  # w bok

    def w(b, g, p):  # miejsce względem nadgarstka: w bok, wzdłuż palców, w stronę wierzchu
        return tuple(nadg[i] + b * B[i] + g * G[i] + p * P[i] for i in range(3))
    o = (B, G)
    m.skrzynka(r, ZLOTO_D, w(0, .3, 0), o, (1.5, .75, 1.3), bez=(3,))
    m.skrzynka(d, KOKARDA, w(0, 2.7, 0), o, (2.2, 1.7, .95), bez=(2,))
    for i, h in ((-1, 1.1), (0, 1.35), (1, 1.1)):
        m.skrzynka(d, KREM_D, w(1.5 * i, 4.4 + h, 0), o, (.63, h, .8), bez=(2,))
    zew = 1 if B[0] > 0 else -1  # kciuk do środka ciała
    m.skrzynka(d, KREM_D, w(zew * 2.6, 2.7, .1), (tuple(a * .8 + b * .6 * zew for a, b in zip(B, G)), G), (.6, 1.1, .7), bez=(0 if zew > 0 else 1,))
    for a, b, h in ((0, 2.55, 1.15), (-.58, 3.13, .82), (.58, 3.13, .82)):  # serce na wierzchu dłoni: trzy kwadraty na rogu
        q = [w(a + i * h, b + j * h, 1.05) for i, j in ((0, -1), (1, 0), (0, 1), (-1, 0))]
        m._dokladaj(d, q, P, "FFF6EC")


def dama():
    """złoczyni na obcasach z rękawic: suknia-pajęczyna, wielka różowa kokarda jak rogi, sześć oczu w diademie, dwa pod ciężkimi powiekami i osiem rękawic bramkarskich"""
    m = Sekret(.095)
    K = m.krok
    m.kosc("Tulow", "", (0, 11 * K, 2 * K)).kosc("Glowa", "Tulow", (0, 21 * K, 0))
    pary(m, ("Ucho#", "Glowa", (1.6 * K, 35 * K, -1 * K)), ("OgonWst#", "Glowa", (2 * K, 34 * K, 4 * K)))
    # suknia: kula ze schodków, na niej pajęczyna i serce
    m.pudlo("Tulow", SLIWKA, -8, 8, 6, 12, -3, 8).pudlo("Tulow", SLIWKA, -7, 7, 5, 13, -4, 9).pudlo("Tulow", SLIWKA, -6, 6, 4, 14, -5, 10).pudlo("Tulow", SLIWKA_C, -4, 4, 3, 4, -3, 8).pudlo("Tulow", SLIWKA, -5, 5, 14, 15, -4, 8)
    for x in (-4.6, 0, 4.6):  # nitki pionowe z przodu i z tyłu
        if x:
            m.klab_plaski("Tulow", x, 9, -5.1, .22, 5, NIC)
        m.nakl["Tulow"].append(([(x - .22, 4, 10.1), (x + .22, 4, 10.1), (x + .22, 14, 10.1), (x - .22, 14, 10.1)], (0, 0, 1), NIC))
    for y in (7, 11):
        for a, b in ((-6, -2.6), (2.6, 6)) if y < 8 else ((-6, 6),):
            m.klab_plaski("Tulow", (a + b) / 2, y, -5.12, (b - a) / 2, .22, NIC)
        m.nakl["Tulow"].append(([(-6, y - .22, 10.12), (6, y - .22, 10.12), (6, y + .22, 10.12), (-6, y + .22, 10.12)], (0, 0, 1), NIC))
        for s in (-1, 1):
            q = [(s * 8.1, y - .22, -3), (s * 8.1, y - .22, 8), (s * 8.1, y + .22, 8), (s * 8.1, y + .22, -3)]
            m.nakl["Tulow"].append((q if s < 0 else q[::-1], (s, 0, 0), NIC))
    for z in (-.4, 2.5, 5.4):
        for s in (-1, 1):
            q = [(s * 8.12, 6, z - .22), (s * 8.12, 6, z + .22), (s * 8.12, 12, z + .22), (s * 8.12, 12, z - .22)]
            m.nakl["Tulow"].append((q if s < 0 else q[::-1], (s, 0, 0), NIC))
    obrazek(m, "Tulow", -2.8, 11.2, -5.3, SERCE_L, {"r": "FF4FA3", "j": "FF9CCB", "c": "DB2C84"}, .8)
    # falbana, gorset w paski ze złotą ósemką, perły
    m.klocek("Tulow", KREM_D, -5.6, 5.6, 14.6, 15.8, -4, 6)
    m.bryla("Tulow", lambda x, y, z: KOKARDA if 1 < abs(x) < 3 else SLIWKA_C, -4, 4, 15, 21, -3, 3)
    obrazek(m, "Tulow", -1.2, 19.3, -3, OSEMKA, {"y": "FFC840"}, .6)
    m.klocek("Tulow", PERLA, -4.5, 4.5, 19.6, 21, -3.9, 3.6)
    for x in (-3, -1, 1, 3):  # przerwy między perłami
        m.klab_plaski("Tulow", x, 20.3, -4, .16, .7, "9C84B8")
    # głowa: kaptur, jasna twarz-serce
    m.pudlo("Glowa", KAPTUR, -7, 7, 21, 32, -7, 5).pudlo("Glowa", KAPTUR, -8, 8, 23, 30, -5, 3).pudlo("Glowa", KAPTUR, -6, 6, 32, 33, -5, 4)
    m.obraz("Glowa", "przod", -6, 29, TWARZ_L, {"w": TWARZ})
    m.kosc("Oczy", "Glowa", (0, 25.6 * K, -7 * K), stale=True, neon=True).kosc("OczySmiech", "Glowa").kosc("OczyUsta", "Glowa")
    for x, lu in ((-6.4, False), (.9, True)):
        obrazek(m, "Oczy", x, 28.3, -7, OKO_L, OCZY_L, lustro=lu)
        obrazek(m, "OczySmiech", x + (.6 if lu else .4), 26.6, -7, OKO_SMIECH, OCZY_L)
    obrazek(m, "Glowa", -1.75, 23.2, -7, USTA_L, {"r": "FF2F8B", "R": "C81868"})
    obrazek(m, "OczyUsta", -2.25, 23.8, -7.05, SMIECH_L, {"k": "2A1238", "w": "FFFFFF", "R": "8C1450", "r": "FF6FA8"})
    m.klab_plaski("Glowa", -3.2, 22.2, -7.1, .25, .25, "2A1238")
    for s in (-1, 1):
        m.klab_plaski("Glowa", s * 5, 23.4, -7.1, .9, .45, "FF9CCB")
    # diadem: złota opaska i sześć oczu, każde osobno, żeby otwierały się po jednym
    m.klocek("Glowa", ZLOTO_D, -7.3, 7.3, 30, 31, -7.3, -4)
    for i, (x, y) in enumerate(((6.1, 29.9), (3.75, 30.9), (1.3, 31.6), (-1.3, 31.6), (-3.75, 30.9), (-6.1, 29.9))):
        n = "OczyM%d" % (i + 1)
        m.kloc("Glowa", ZLOTO_D, (x, y, -7.55), (2.3, 2.3, 1.1), bez="t").klab_plaski("Glowa", x, y, -8.2, .8, .8, "7A3CA8")
        m.kosc(n, "Glowa", neon=True)
        m.klab_plaski(n, x, y, -8.3, .8, .8, "FFFFFF").klab_plaski(n, x, y - .05, -8.4, .42, .5, "D81E78").klab_plaski(n, x, y - .05, -8.5, .2, .3, "2A0A24")
    # kokarda jak rogi i wstążki z pomponami
    m.pudlo("Glowa", KOKARDA_C, -2, 2, 33, 37, -3, 1).pudlo("Glowa", KOKARDA_J, -1, 1, 33, 37, -4, 2)
    petla(m, "UchoL", -1, ((1.6, 35), (4.6, 34.5), (8, 35.8), (10.5, 38.8), (11.8, 42.4), (12, 46.4)), (1.7, 2.7, 3.2, 2.8, 1.8, .35), -2.6, 1)
    m.linia("OgonWstL", KOKARDA, ((-1.6, 34.6, 1), (-3.4, 34, 6.4), (-4, 26, 7.6)), 1).klocek("OgonWstL", KOKARDA_J, -5, -3, 24, 26, 6.6, 8.6)
    # osiem ramion
    ramie(m, 1, (-4, 19.4, 0), (-9, 17.6, -1.6), (-12, 22.4, -3.6), (-.25, 1, -.1), (0, .1, -1))
    ramie(m, 2, (-4, 17.4, .6), (-10, 14.4, 0), (-14.2, 16.2, -2.4), (-1, .35, -.15), (0, .1, -1))
    ramie(m, 3, (-7, 9.4, -2), (-12, 11.4, -4.4), (-13.4, 6.9, -6.4), (-.12, -.85, -.42), (0, .5, -1))
    ramie(m, 4, (-7, 9.4, 6.4), (-12.4, 11.6, 8), (-14, 6.9, 9), (-.42, -.85, .2), (-.6, .3, -1))
    for n_, r_, s_ in [q for q in m.kosci if q[0][:5] in ("RekaL", "DlonL")]:
        m.kosc(n_.replace("L", "P"), r_.replace("RekaL", "RekaP"), (-s_[0], s_[1], s_[2]))
    odbij(m, "UchoL", "OgonWstL", *("RekaL%d" % i for i in range(1, 5)), *("DlonL%d" % i for i in range(1, 5)))
    return m.srodkuj(-2)


WSZYSTKIE = {"dwojka": dwojka, "dama": dama}
PROMIEN = {"dwojka": .74}  # koło w zagrodzie i kadr w kapsule liczą się bez powiewającego końca szalika
if __name__ == "__main__":
    arg = sys.argv[1:]
    for n_ in [q for q in arg if q[:2] != "--"] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, m_.zwierzak(n_, r=PROMIEN.get(n_)), "trójkątów", "promień %.2f wys %.2f, najniżej %.3f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1], m_.rozmiar()[0]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if "--render" in arg:
            for k in ("OczySzok", "OczyUsta", "OczySmiech"):  # na obrazku tylko zwykła mina
                m_.nakl[k], m_.pam = [], {}
            render(m_, os.path.join(C11, "narzedzia", "mix", "sekret", n_ + ".png"), kat={"dwojka": -24, "dama": -18}.get(n_, -32))
        if "--ile" in arg:
            print("   ", {k: 2 * len(m_.czworokaty(k)) for k, _, _ in m_.kosci})
