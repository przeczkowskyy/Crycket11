# -*- coding: utf-8 -*-
"""Ikona strzału RED THREAD z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: rudy kotek i jego czarny brat na szarych promieniach (świat blaknie), a między nimi jedyny kolor: czerwona kokarda. Układ arkusza, klocki i światło te same co w swiat/midas/ikona.py.
PYTHONUTF8=1 python -B swiat/bracia/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (robocze/bracia/ikona/plasko.png)
→ assets/raw/Crycket11/mix37_bracia.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini), robocze/bracia/ikona/. Blender tylko z zamkiem."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "swiat", "midas"))
import ikona as M  # noqa: E402

M.ROB = os.path.join(KOR, "robocze", "bracia", "ikona")
M.ARK = os.path.join(KOR, "assets", "raw", "Crycket11", "mix37_bracia.png")
hexy, puste, naloz, zlozenie = M.hexy, M.puste, M.naloz, M.zlozenie
# znak: (barwa, wysokość klocka, świecenie, gładki); barwy obu kotów z modele/skille/bracia_kot.py
M.B = {
    "O": ("FFA84E", 2.6, .06, 0), "o": ("F28A2E", 2.3, .04, 0), "p": ("D9601C", 2.0, .02, 0), "P": ("8E3F14", 1.7, 0, 0), "m": ("FFD9A6", 2.5, .06, 0), "b": ("F08F8F", 2.5, .05, 0), "i": ("E88A78", 1.5, 0, 0),
    "C": ("5A5472", 2.6, 0, 0), "c": ("3F3A52", 2.3, 0, 0), "s": ("2A2538", 2.0, 0, 0), "S": ("181422", 1.7, 0, 0), "z": ("7D7594", 2.5, 0, 0), "f": ("7B5E80", 2.5, 0, 0), "I": ("6A4F70", 1.5, 0, 0),
    "e": ("1B1625", 2.7, 0, 1), "h": ("FFFFFF", 3.0, .5, 1), "l": ("8FD4F8", 2.8, .45, 1), "L": ("E4F6FF", 3.0, .6, 1), "n": ("F5879F", 2.8, .1, 1), "N": ("B08AB4", 2.8, .05, 1),
    "j": ("FF9A98", 3.4, .55, 1), "r": ("FF2C40", 3.2, .55, 1), "R": ("C4142E", 2.9, .28, 1), "q": ("7C0A24", 2.5, .08, 1),
    "w": ("FFFFFF", 2.6, .15, 1), "v": ("C9D2F2", 2.5, 0, 1), "u": ("97A2D4", 2.4, 0, 1), "x": ("231C40", 2.6, 0, 1),
    "k": ("120E1A", .8, 0, 0)}
CZARNY = str.maketrans({"O": "C", "o": "c", "p": "s", "P": "S", "m": "z", "b": "f", "i": "I", "e": "l", "h": "L", "n": "N"})  # te same rysunki w barwach brata; „y” to źrenica

GLOWA13 = [  # 13 × 13
    "OO.........OO",
    "OiO.......OiO",
    "OiiOOOOOOOiiO",
    "OOOPOPOPOPOOO",
    "OooPoPoPoPooO",
    "ooooooooooooo",
    "ooheeoooheeoo",
    "ooeyeoooeyeoo",
    "ooeyemmmeyeoo",
    "bbeeemnmeeebb",
    "oommkmmmkmmoo",
    ".ommmkkkmmmo.",
    "..ppmmmmmpp.."]
GLOWA17 = [  # 17 × 16
    ".OO...........OO.",
    ".OiO.........OiO.",
    ".OiiO.......OiiO.",
    ".OiiiOOOOOOOiiiO.",
    "OOOOOPOOPOOPOOOOO",
    "OooooPooPooPooooO",
    "OoooooooPooooooo" + "O",
    "ooohheeooohheeooo",
    "ooohyyeooohyyeooo",
    "oooeyyeoooeyyeooo",
    "oooeyyemmmeyyeooo",
    "obbeeemmnmmeeebbo",
    "obbmmmkmmmkmmmbbo",
    "ooommmmkkkmmmmooo",
    ".ooommmmmmmmmooo.",
    "..pppppppppppppp" + "."]


def glowa(w, brat):
    w = [q.translate(CZARNY).replace("y", "S") if brat else q.replace("y", "e") for q in w]
    assert len({len(q) for q in w}) == 1, [len(q) for q in w]
    return [q.replace("k", "S" if brat else "P") for q in w]


PETLA = [  # lewa pętla kokardy, 9 × 9; prawa to odbicie
    ".jjjj....",
    "jrrrrrr..",
    "jrRRRrrr.",
    "jrRqqRrrr",
    "jrRqqqRrr",
    "jrRqqRrrr",
    "jrRRRrrr.",
    "jrrrrrr..",
    ".rRRR...."]
WSTEGA = ["..rrr", ".rrrR", ".rrR.", "rrrR.", "rrR..", "rR..."]
WEZEL = ["jjjr", "jrrr", "jrrR", "rrrR", "rRRR"]


def kokarda(a, x, y):  # x, y: lewy górny róg całości 22 × 14
    odb = lambda w: [q[::-1].translate(str.maketrans({"j": "r"})) for q in w]
    naloz(a, WSTEGA, x + 4, y + 7); naloz(a, odb(WSTEGA), x + 13, y + 7)
    naloz(a, PETLA, x, y); naloz(a, odb(PETLA), x + 13, y)
    naloz(a, WEZEL, x + 9, y + 2)


def promienie(h, s, cx, cy, ile, faza, gest):  # szare promienie: jaśniejsze przy środku; barwy szarego świata ze strzału
    b, w, sw = M.promienie(h, s, cx, cy, ile, faza, gest)
    st = lambda p, q: np.array([hexy(z) for z in q])[np.searchsorted(p, m)]
    y, x = np.mgrid[:h, :s] + 0.
    m = np.hypot(x - cx, (y - cy) * 1.05) / max(cx, cy) * gest
    jasny = w > .5; pr = (.55, .78, 1.02, 1.25)
    c, d = st(pr, ("9CA0B4", "8488A0", "6C7088", "565A72", "444860")), st(pr, ("CACEDC", "B2B6C8", "989CB2", "7C8098", "626680"))
    return np.where(jasny[..., None], d, c), w, np.where(jasny, .10, .02)


def ramka(a):  # rama skręcona z czerwonej włóczki: ukośne pasy jasny, czerwony, ciemny
    wz = "rrRq"
    for i in range(3, 29):
        for y in (2, 3, 28, 29):
            a[y, i] = wz[(i + y) % 4]
    for i in range(4, 28):
        for x in (1, 2, 29, 30):
            a[i, x] = wz[(i + x) % 4]
    for s in (5, 14, 23):
        for q in range(4):
            a[s + q, 0], a[s + q, 31] = wz[(s + q) % 4], wz[(s + q + 31) % 4]
            a[1, s + q], a[30, s + q] = wz[(s + q + 1) % 4], wz[(s + q + 30) % 4]


def kafel():
    a = puste(32, 32); ramka(a)
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29] = promienie(24, 26, 12.5, 13, 20, 9, .74)
    naloz(a, glowa(GLOWA13, False), 3, 3); naloz(a, glowa(GLOWA13, True), 16, 3)
    kokarda(a, 5, 16)
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = M.B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


PILKA = [q.replace("q", "x") for q in M.PILKA]


def przycisk():
    """54 × 42: na okrągły przycisk strzału (widać środek, od 30. wiersza obraz się zwęża): bracia po bokach, między nimi piłka przewiązana czerwoną kokardą."""
    a = puste(42, 54)
    naloz(a, glowa(GLOWA17, False), 3, 11); naloz(a, glowa(GLOWA17, True), 34, 11)
    naloz(a, PILKA, 20, 15)
    for y in range(15, 28):  # wstążka na piłce
        for q, x in enumerate((25, 26, 27)):
            a[y, x] = "jrR"[q]
    for x in range(20, 33):  # druga wstążka idzie łukiem po kuli: prosty krzyż wyglądałby jak flaga
        y = 23 - int(round(3.4 * ((x - 26) / 6) ** 2))
        for q in (0, 1):
            if a[y + q, x] not in " kjrR":
                a[y + q, x] = "rR"[q]
    kokarda(a, 16, 3)
    return zlozenie(promienie(42, 54, 26.5, 18.5, 28, 6, 1.), a)


MALA = [  # dwie buzie i kokarda
    "o....oc....c.",
    "oo..oocc..cc.",
    "oooooocccccc.",
    "oeooeoclcclc.",
    "oemmeoclzzlc.",
    "oommooccz.cc.",
    ".oooo..cccc..",
    "rrr..rr..rrr.",
    "rRRrrjjrrRRr.",
    "rRqRrjrrRqRr.",
    "rRRrrrrrrRRr.",
    "rrr.rRRr.rrr.",
    "...rr..rr...."]


def mini():
    a = puste(13, 13)
    w = [q.replace("cz.c", "czzc") for q in MALA]
    naloz(a, [q[:12] + "." for q in w], 0, 0, False)
    return zlozenie(promienie(13, 13, 6, 6.5, 16, 11, .72), a)


M.kafel, M.przycisk, M.mini = kafel, przycisk, mini
if __name__ == "__main__":
    M.main()
