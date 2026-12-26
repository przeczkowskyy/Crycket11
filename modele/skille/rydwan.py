# -*- coding: utf-8 -*-
"""Solar Chariot z kostek: złoty koń ze stawami, dwukołowy rydwan z dyszlem, słoneczne koło (wielkie za kotkiem i małe w rydwanie) i wschodzące słońce.
python -B modele/skille/rydwan.py  → zrodla/pojedynek/Ataki/rydwan/{DaneKonia,DaneRydwanu,DaneKola,DaneSlonca}.luau
Przód wszystkiego to −Z. Koń: zero modelu na ziemi pod środkiem tułowia; grzywa i ogon z płomieni dochodzą w Strzal.luau (rój), tu są tylko ich nasady.
Koło ma promień 1 i stoi w płaszczyźnie XY (oś obrotu Z); Slonce ma promień 1, też w XY. Skala w Strzal.luau = promień w studach."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "rydwan")
JASNE, ZL, ZL2, ZL3, BRAZ = "FFE68C", "FFCB44", "FFAE3A", "EC8A2E", "9A4E1C"
OGIEN, OGIEN2, ZAR, CZERWIEN, CZERWIEN2 = "FF7A1E", "E84818", "FFE9A0", "C62A2A", "8E1A2A"
KOPYTO, CIEMNY, BIALY = "FFF1CC", "3A1420", "FFFFFF"


def zapisz(m, nazwa):
    n = m.model(nazwa, plik=os.path.join(CEL, nazwa + ".luau"))
    print(nazwa, "trojkatow", n, {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ------------------------------------------------------------------ KOŃ: krok 0,2 studa
K = .2


def kon():
    m = Woksele(K, brzeg=0)
    H = 14  # wysokość środka tułowia w kostkach
    s = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", s(0, H, 0))
    m.kosc("Szyja", "Tulow", s(0, H + 1, -6))
    m.kosc("Glowa", "Szyja", s(0, H + 9, -11))
    for n, x in (("L", -2), ("P", 2)):
        m.kosc("Udo" + n, "Tulow", s(x, H - 1, 6)).kosc("Gol" + n, "Udo" + n, s(x, 7, 7))
        m.kosc("Bark" + n, "Tulow", s(x, H - 2, -5.5)).kosc("Reka" + n, "Bark" + n, s(x, 7, -5.5))

    def tul(x, y, z):  # klatka piersiowa głęboka, brzuch podkasany, zad okrągły
        q = (z + 8.5) / 17  # 0 pierś, 1 zad
        if not 0 <= q <= 1:
            return None
        gr = H + (3.6 if q < .25 else 2.9 if q < .62 else 3.7) - (1.0 if q > .93 or q < .06 else 0)
        do = H - (4.0 if q < .38 else 2.9 if q < .62 else 2.2 if q < .8 else 3.4) + (1.2 if q > .93 or q < .06 else 0)
        sz = 3 if .06 < q < .95 else 2
        if not (do <= y <= gr and abs(x) < sz):
            return None
        if abs(x) > 2 and (y > gr - 1 or y < do + 1):
            return None
        return JASNE if y > gr - 1.2 else ZL if y > H - .8 else ZL2 if y > H - 2.9 else ZL3
    m.bryla("Tulow", tul, -4, 4, 8, 20, -10, 10)
    # czaprak i popręg: czerwień ze złotym brzegiem, na piersi szeroki pas z medalionem
    m.maluj("Tulow", CZERWIEN, lambda x, y, z: -1 < z < 4 and y > H + .2)
    m.maluj("Tulow", JASNE, lambda x, y, z: (-2 < z < -1 or 4 < z < 5) and y > H - .8)
    m.maluj("Tulow", CZERWIEN2, lambda x, y, z: -2 < z < -1 and y < H - .8)
    m.maluj("Tulow", JASNE, lambda x, y, z: z < -5 and H - 1.1 < y < H + .2)
    m.pudlo("Tulow", ZAR, -1, 1, H - 2, H + 1, -10, -9)
    m.pudlo("Tulow", OGIEN, -1, 1, H + 1, H + 4, 8, 10)  # nasada ogona

    def szy(x, y, z):  # szyja: łuk do góry i do przodu
        q = (y - H - 0) / 11
        if not -.1 <= q <= 1:
            return None
        sr = -6.2 - 5.2 * max(0, q) ** 1.15
        gl, sz = 3.8 - 1.3 * q, 2.0 if q < .75 else 1.5
        if abs(x) > sz or not sr - gl <= z <= sr + gl * .8:
            return None
        return ZL if z < sr + gl * .2 else ZL2 if q > .25 else ZL
    m.bryla("Szyja", szy, -3, 3, H - 1, H + 11, -16, -1)
    for p in [p for p in m.pola["Szyja"] if p in m.pola["Tulow"] and p[1] < H + 2 and p[2] > -8]:  # to, co i tak siedzi w tułowiu
        del m.pola["Szyja"][p]
    for i in range(11):  # grzebień grzywy: ogniste zęby
        q = i / 10.5
        z = round(-6.2 - 5.2 * q ** 1.15 + (3.8 - 1.3 * q) * .8)
        m.pudlo("Szyja", OGIEN if i % 2 else OGIEN2, -1, 1, H + i, H + i + 1, z, z + (3 if i % 3 == 0 else 2))

    def glo(x, y, z):  # głowa: policzek szeroki, pysk w dół i do przodu
        q = (-10.2 - z) / 8.2  # 0 potylica, 1 chrapy
        if not 0 <= q <= 1:
            return None
        gr, do = H + 11.9 - 3.6 * q, H + 6.0 - .6 * q + (1.2 if q < .12 else 0) + (1 if .5 < q < .75 else 0)
        sz = 2.0 if q < .55 else 1.5
        if q > .88:
            gr -= .8
        if not (do <= y <= gr and abs(x) <= sz):
            return None
        return KOPYTO if q > .72 else JASNE if y > gr - 1.3 else ZL if q > .3 else ZL
    m.bryla("Glowa", glo, -3, 3, H + 4, H + 13, -20, -9)
    for x in (-2, 1):
        m.pudlo("Glowa", ZL2, x, x + 1, H + 11, H + 14, -12, -11)
        m.pudlo("Glowa", OGIEN, x, x + 1, H + 11, H + 13, -11, -10)
    m.pudlo("Glowa", OGIEN, -1, 1, H + 11, H + 13, -14, -11)  # grzywka
    m.maluj("Glowa", CZERWIEN, lambda x, y, z: -15 < z < -14 or (abs(y - H - 8.5) < .6 and -14 < z < -10))  # kantar
    for st in ("lewo", "prawo"):
        c = 1 if st == "prawo" else -1
        for (y, z, b) in ((H + 9, -13, CIEMNY), (H + 9, -12, CIEMNY), (H + 10, -13, CIEMNY), (H + 10, -12, BIALY), (H + 6, -18, CIEMNY)):
            p = [p for p in m.pola["Glowa"] if p[1] == y and p[2] == z]
            if p:
                p = max(p, key=lambda p: p[0] * c)
                m.sciany["Glowa"][p, (c, 0, 0)] = b
    for n, x in (("L", -3), ("P", 1)):  # nogi: dwie kostki szerokości, kopyta kremowe z ognistą szczotką
        m.pudlo("Udo" + n, ZL2, x, x + 2, 9, H + 1, 4, 9).pudlo("Udo" + n, ZL2, x, x + 2, 7, 9, 5, 9).usun("Udo" + n, x, x + 2, 9, 11, 4, 5)
        m.maluj("Udo" + n, ZL, lambda a, y, z: y > 11)
        m.pudlo("Gol" + n, ZL2, x, x + 2, 6, 8, 6, 9).pudlo("Gol" + n, ZL2, x, x + 2, 2, 6, 6, 8).pudlo("Gol" + n, OGIEN, x, x + 2, 2, 3, 6, 9).pudlo("Gol" + n, KOPYTO, x, x + 2, 0, 2, 5, 8)
        m.pudlo("Bark" + n, ZL, x, x + 2, 9, H, -7, -4).pudlo("Bark" + n, ZL2, x, x + 2, 7, 9, -7, -4)
        m.pudlo("Reka" + n, ZL2, x, x + 2, 6, 8, -7, -4).pudlo("Reka" + n, ZL2, x, x + 2, 2, 6, -6, -4).pudlo("Reka" + n, OGIEN, x, x + 2, 2, 3, -6, -3).pudlo("Reka" + n, KOPYTO, x, x + 2, 0, 2, -7, -4)
    zapisz(m, "DaneKonia")


# ------------------------------------------------------------------ RYDWAN: krok 0,2; zero na ziemi pod osią
def rydwan():
    m = Woksele(K, brzeg=0)
    m.kosc("Kosz", "", (0, 0, 0))
    m.kosc("Dyszel", "Kosz", (0, 7 * K, -7 * K))
    # podłoga i zaokrąglona burta otwarta z tyłu

    def burta(x, y, z):
        r = math.sqrt((x / 7.6) ** 2 + (z / 7.2) ** 2 if z < 0 else (x / 7.6) ** 2)
        if r > 1 or z > 6:
            return None
        if y < 8:
            return BRAZ if y > 7 else ZL3
        wn = math.sqrt((x / 6.4) ** 2 + (z / 6.0) ** 2 if z < 0 else (x / 6.4) ** 2)
        if wn < 1:
            return None
        gr = 14 if z < -1 else 13 if z < 2 else 12
        if y > gr:
            return None
        if y > gr - 1:
            return ZAR
        if y < 9:
            return ZL
        return CZERWIEN if not (z > 5 or (abs(x) < 1 and z < 0)) else ZL
    m.bryla("Kosz", burta, -8, 8, 6, 15, -8, 7)
    for x in (-8, 7):  # ślimacznice z tyłu
        m.pudlo("Kosz", ZL, x, x + 1, 12, 14, 5, 8).pudlo("Kosz", ZL, x, x + 1, 14, 16, 7, 9).pudlo("Kosz", JASNE, x, x + 1, 15, 17, 5, 8).pudlo("Kosz", ZL2, x, x + 1, 14, 15, 5, 6)
    # słońce na przedniej burcie i na bokach
    for a, w in ((0, "#...#...#"), (1, ".#.###.#."), (2, "..#####.."), (3, "#.#####.#"), (4, "..#####.."), (5, ".#.###.#."),):
        for i, zn in enumerate(w):
            if zn == "#":
                for st, d in (("lewo", (-1, 0, 0)), ("prawo", (1, 0, 0))):
                    c = d[0]
                    p = [p for p in m.pola["Kosz"] if p[1] == 13 - a - 0 and p[2] == i - 4]
                    if p and 8 <= 13 - a <= 12:
                        m.sciany["Kosz"][max(p, key=lambda p: p[0] * c), d] = JASNE
    m.pudlo("Kosz", ZL3, -9, 9, 7, 9, -1, 1)  # oś (koła mają promień 1,65)
    # dyszel: belka do koni i poprzeczne jarzmo
    for i in range(20):
        y = 7 + round(3.4 * (i / 19) ** 1.4)
        m.pudlo("Dyszel", ZL if i % 5 else JASNE, -1, 1, y, y + 1 + (i < 17), -8 - i, -7 - i)
    zapisz(m, "DaneRydwanu")


# ------------------------------------------------------------------ KOŁO: promień 1
class Razem(dict):  # kości, które są jedną bryłą: ścianka powstaje tylko tam, gdzie nie ma sąsiada w żadnej z nich
    grupa = []

    def __contains__(self, p):
        return any(dict.__contains__(q, p) for q in Razem.grupa)


def kolo():
    R = 14
    m = Woksele(1 / R, brzeg=0)
    m.kosc("Kolo", "", (0, 0, 0)).kosc("Zar", "Kolo", (0, 0, 0), neon=True)
    m.pola["Kolo"], m.pola["Zar"] = Razem(), Razem()
    Razem.grupa = [m.pola["Kolo"], m.pola["Zar"]]

    def pole(x, y, z):
        r, a = math.hypot(x, y), math.atan2(y, x)
        gr = 2 if r > 11.2 or r < 4.2 else 1
        if abs(z) > gr or r > R + .1:
            return None
        if r > 11.2:
            if r < 12.2:
                return "Zar", "FFD050"
            nit = abs(((a / math.tau * 16) % 1) - .5) < .17
            return "Kolo", (JASNE if nit else ZL if r < 13.2 else ZL2)
        if r < 2.6:
            return "Zar", "FFF0B0"
        if r < 4.2:
            return "Kolo", ZL2
        for i in range(4):  # osiem szprych
            u = math.pi / 4 * i
            if abs(x * math.sin(u) - y * math.cos(u)) < 1.05:
                return "Kolo", ZL if r < 8 else JASNE
        return None
    for x in range(-R - 1, R + 1):
        for y in range(-R - 1, R + 1):
            for z in range(-2, 2):
                q = pole(x + .5, y + .5, z + .5)
                if q:
                    m.pola[q[0]][x, y, z] = q[1]
    zapisz(m, "DaneKola")


# ------------------------------------------------------------------ SŁOŃCE: promień 1, tarcza z twarzą przodem −Z
def slonce():
    R = 20
    m = Woksele(1 / R, brzeg=0)
    m.kosc("Tarcza", "", (0, 0, 0)).kosc("Wieniec", "Tarcza", (0, 0, 0), neon=True)
    m.pola["Tarcza"], m.pola["Wieniec"] = Razem(), Razem()
    Razem.grupa = [m.pola["Tarcza"], m.pola["Wieniec"]]

    def pole(x, y, z):
        r, a = math.hypot(x, y), math.atan2(y, x)
        if r > R:
            return None
        if r > 17.2:  # zewnętrzny pierścień: przerywany, pomarańczowy
            if (a / math.tau * 24) % 1 < .24 or abs(z) > 1:
                return None
            return "Tarcza", OGIEN
        if r > 16.2:
            return None
        if r > 13.2:
            return "Wieniec", "FFD85A" if r < 15 else "FFB030"
        if abs(z) > 1.6:
            return None
        return "Tarcza", ("F79A22" if r > 11 else "FFAE34" if r > 7.5 else "FFC04A")
    for x in range(-R - 1, R + 1):
        for y in range(-1, R + 1):
            for z in range(-2, 2):
                q = pole(x + .5, y + .5, z + .5)
                if q:
                    m.pola[q[0]][x, y, z] = q[1]
    zapisz(m, "DaneSlonca")


kon(), rydwan(), kolo(), slonce()
