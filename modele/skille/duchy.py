# -*- coding: utf-8 -*-
"""Phantom Parade z kostek: limonkowy i fioletowy duszek z kocimi uszami i opaską, złoty palankin na dwóch drągach, lampion z łapką i jeden ogromny przyjazny duch, którego buzia mieści całą bramkę.
python -B modele/skille/duchy.py  → zrodla/pojedynek/Ataki/duchy/{DaneDuszkaLim,DaneDuszkaFio,DanePalankinu,DaneLampionu,DaneOlbrzyma}.luau
Przód wszystkiego to −Z. Duszek: zero w środku brzucha. Palankin: zero w środku piłki, która w nim siedzi. Lampion: zero na haczyku. Olbrzym: zero na murawie w linii bramki (przód −Z = do boiska)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "duchy")
CIEMNY, ROZ1, ROZ2, JEZYK = "2A1450", "FF9CC8", "FF7FB4", "FF5C92"
ZL, ZL2, ZL3, KREM = "FFD044", "F6AE30", "C47422", "FFECA8"
LAKA, LAKA2, LAKA3, DREWNO1, DREWNO2 = "6A34C8", "4E2298", "34146C", "7A4630", "5A3024"
LIM = ("F2FFE0", "D4FF9E", "A8F060", "78D83C", "4EB02E")
FIO = ("FAF0FF", "E2C4FF", "BE8CFF", "9A5CF2", "6E36CC")


def zapisz(m, nazwa, **x):
    n = m.model(nazwa, plik=os.path.join(CEL, nazwa + ".luau"), **x)
    print(nazwa, "trojkatow", n, {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


LAPKA = ["..#..#..", "#.#..#.#", "#......#", "..####..", ".######.", ".######.", "..#..#.."]


# ------------------------------------------------------------------ DUSZEK: krok 0,2
def duszek(P, opaska, nazwa):
    K = .2
    m = Woksele(K, brzeg=0)
    m.kosc("Cialo", "", (0, 0, 0))
    m.kosc("Ogon1", "Cialo", (0, -4 * K, .5 * K)).kosc("Ogon2", "Ogon1", (0, -8 * K, 1.5 * K))
    m.kosc("RekaL", "Cialo", (-4.5 * K, 0, -1 * K)).kosc("RekaP", "Cialo", (4.5 * K, 0, -1 * K))

    def kol(y):
        return P[0] if y > 3 else P[1] if y > -1 else P[2]

    def cialo(x, y, z):
        if y > 1:
            q = (abs(x) / 5.2) ** 3 + (abs(z) / 4.4) ** 3 + ((y - 1) / 6.2) ** 2.6
        else:
            w = 1 - .10 * max(0, -y - 1) / 3
            q = (abs(x) / (5.2 * w)) ** 3 + (abs(z) / (4.4 * w)) ** 3
        return kol(y) if q <= 1 else None
    m.bryla("Cialo", cialo, -6, 6, -4, 8, -5, 5)
    for s in (1, -1):  # kocie uszy
        for y, a, b in ((6, 2, 5), (7, 2, 5), (8, 3, 5), (9, 3, 4)):
            for x in range(a, b):
                for z in (-1, 0):
                    m.pola["Cialo"][x if s > 0 else -x - 1, y, z] = P[1] if y < 9 else P[2]
        for y in (7, 8):
            m.sciany["Cialo"][(3 if s > 0 else -4, y, -1), (0, 0, -1)] = ROZ1
    # opaska: skręcony sznur
    for (x, y, z) in list(m.pola["Cialo"]):
        if y == 5 and (abs(x + .5) > 3 or abs(z + .5) > 2.4):
            for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                p = (x + d[0], y, z + d[1])
                if p not in m.pola["Cialo"]:
                    m.pola["Cialo"][p] = opaska[(x + z) // 2 % 2]
    for x, y in ((5, 6), (6, 7), (6, 5), (7, 4)):  # węzeł z boku
        m.pudlo("Cialo", opaska[y % 2], x, x + 1, y, y + 1, 0, 2)
    # buzia: roześmiane oczy, policzki, otwarta buźka
    m.obraz("Cialo", "przod", -4, 4, [
        ".#....#.",
        "#.#..#.#",
        "........",
        "r.####.r",
        "..#jj#.."], {"#": CIEMNY, "r": ROZ1, "j": JEZYK})
    # ogonek: dwa człony coraz cieńsze, na końcu zakręcony
    m.bryla("Ogon1", lambda x, y, z: (P[2] if y > -6 else P[3]) if (abs(x) / (4.3 + .5 * (y + 4))) ** 3 + (abs(z - .5) / (3.6 + .5 * (y + 4))) ** 3 <= 1 else None, -5, 5, -8, -4, -4, 5)
    m.pudlo("Ogon2", P[3], -2, 2, -10, -8, 0, 3).pudlo("Ogon2", P[3], -2, 1, -12, -10, 1, 4).pudlo("Ogon2", P[4], -1, 1, -13, -12, 3, 6).pudlo("Ogon2", P[4], -1, 1, -12, -11, 5, 7)
    for n, s in (("RekaL", -1), ("RekaP", 1)):  # krótkie łapki wyciągnięte do przodu
        a, b = (4, 6) if s > 0 else (-6, -4)
        m.pudlo(n, P[1], a, b, -1, 1, -3, 0).pudlo(n, P[0], a, b, -1, 1, -6, -3)
    zapisz(m, nazwa)


# ------------------------------------------------------------------ PALANKIN: krok 0,25; zero w środku piłki
def palankin():
    K = .25
    m = Woksele(K, brzeg=0)
    m.kosc("Dol", "", (0, 0, 0)).kosc("Dach", "Dol", (0, 7 * K, 0))
    for i, (x, z) in enumerate(((-11, -11), (11, -11), (-11, 11), (11, 11))):
        m.kosc("Fredzel%d" % (i + 1), "Dach", (x * K, 8 * K, z * K))
    # skrzynia: laka z łapkami, złote brzegi
    m.pudlo("Dol", LAKA, -8, 8, -8, -4, -8, 8)
    m.maluj("Dol", ZL, lambda x, y, z: y > -5 or (abs(x) > 7 and abs(z) > 7))
    m.maluj("Dol", ZL3, lambda x, y, z: y < -7)
    m.maluj("Dol", LAKA2, lambda x, y, z: y > -5 and abs(x) < 6 and abs(z) < 6)
    m.pudlo("Dol", KREM, -5, 5, -4, -3, -5, 5)  # poduszka pod piłką
    m.usun("Dol", -3, 3, -4, -3, -3, 3)
    m.pudlo("Dol", ZL, -4, 4, -6, -4, -14, -8).pudlo("Dol", ZL2, -4, 4, -7, -6, -11, -8)  # złoty język z przodu: tu piłka staje w siłowaniu
    for s in (-5, 4):
        m.pudlo("Dol", KREM, s, s + 1, -5, -2, -15, -12)
    for x in (-8, 6):  # słupki w limonkowo-fioletowe skręty
        for z in (-8, 6):
            for y in range(-4, 7):
                m.pudlo("Dol", "A8F060" if (y + (x > 0) + (z > 0)) % 4 < 2 else LAKA, x, x + 2, y, y + 1, z, z + 2)
            m.pudlo("Dol", ZL, x - (x < 0), x + 2 + (x > 0), -4, -3, z - (z < 0), z + 2 + (z > 0))
    for a, b in ((-11, -9), (9, 11)):  # drągi ze złotymi końcami i obręczami
        m.pudlo("Dol", DREWNO1, a, b, -7, -5, -19, 21)
        for z0, z1 in ((-19, -16), (-9, -7), (7, 9), (18, 21)):
            m.pudlo("Dol", ZL2, a, b, -7, -5, z0, z1)
    m.pudlo("Dol", DREWNO2, -9, 9, -7, -6, 9, 17)  # pomost dla kotka
    m.maluj("Dol", ZL2, lambda x, y, z: 16 < z < 17 and abs(x) < 9)
    # dach: schodki z laki, złote grzbiety, zadarte rogi, na szczycie złota kocia główka
    r = [(7, 11, ZL2), (8, 12, LAKA), (9, 10, LAKA), (10, 8, LAKA), (11, 6, LAKA2), (12, 4, LAKA2)]
    for y, w, c in r:
        m.pudlo("Dach", c, -w, w, y, y + 1, -w, w)
        for x in range(-w, w):
            for z in (-w, w - 1):
                for p in ((x, y, z), (z, y, x)):
                    if y == 8:
                        m.pola["Dach"][p] = ZL
        for sx in (-w, w - 2):
            for sz in (-w, w - 2):
                m.pudlo("Dach", ZL, sx, sx + 2, y, y + 1, sz, sz + 2)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for d, y in ((12, 9), (13, 10), (13, 11)):
                a, b = (d - 1 if sx > 0 else -d), (d - 1 if sz > 0 else -d)
                m.pudlo("Dach", ZL if y < 11 else KREM, a, a + 1, y, y + 1, b, b + 1)
    m.elipsa("Dach", ZL, (0, 16, 0), (4.4, 3.4, 3.6), 3)
    for s in (-4, 2):
        m.pudlo("Dach", ZL2, s, s + 2, 18, 20, -1, 1).pudlo("Dach", ZL2, s + (s > 0), s + 1 + (s > 0), 20, 21, -1, 1)
    for st in ("przod", "lewo", "prawo"):
        m.obraz("Dach", st, -3, 17, ["##..##", "......", "..##.."], {"#": LAKA3})
    for st in ("przod", "tyl", "lewo", "prawo"):  # tarcza z łapką nad wejściem i łapki na skrzyni
        m.obraz("Dol", st, -4, -5, ["..#..#..", "#......#", "..####..", "..####.."][0:3], {"#": "C8FF8C"})
    for sx, sz, d in ((0, -1, "przod"), (0, 1, "tyl")):
        z0 = -13 if sz < 0 else 12
        m.pudlo("Dach", ZL2, -5, 5, 6, 14, z0, z0 + 1).pudlo("Dach", ZL, -4, 4, 14, 15, z0, z0 + 1)
        m.usun("Dach", -5, -4, 6, 7, z0, z0 + 1).usun("Dach", 4, 5, 6, 7, z0, z0 + 1).usun("Dach", -5, -4, 13, 14, z0, z0 + 1).usun("Dach", 4, 5, 13, 14, z0, z0 + 1)
        m.obraz("Dach", d, -4, 13, LAPKA, {"#": LAKA2})
    for i, (x, z) in enumerate(((-11, -11), (11, -11), (-11, 11), (11, 11))):
        f = "Fredzel%d" % (i + 1)
        m.pudlo(f, ZL, x - 1, x + 1, 6, 8, z - 1, z + 1).pudlo(f, "A8F060", x - 1, x + 1, 3, 6, z - 1, z + 1).pudlo(f, "78D83C", x - 1, x + 1, 1, 3, z - 1, z + 1)
    zapisz(m, "DanePalankinu")


# ------------------------------------------------------------------ LAMPION: krok 0,2; zero na haczyku
def lampion():
    K = .2
    m = Woksele(K, brzeg=0)
    for n in ("Oprawa", "PapierL", "PapierF"):
        m.kosc(n, "" if n == "Oprawa" else "Oprawa", (0, 0, 0), neon=n != "Oprawa")
    m.pudlo("Oprawa", ZL2, -1, 1, -1, 0, -1, 1).pudlo("Oprawa", LAKA2, -3, 3, -3, -1, -3, 3).pudlo("Oprawa", LAKA2, -3, 3, -13, -11, -3, 3)
    m.maluj("Oprawa", ZL, lambda x, y, z: -3 < y < -2 or -12 < y < -11)
    m.pudlo("Oprawa", ZL2, -1, 1, -15, -13, -1, 1)
    for n, p in (("PapierL", ("CCFF62", "A2F03A", "7CDC24")), ("PapierF", ("CE8CFF", "B262FA", "9440EC"))):
        def f(x, y, z):
            w = 5 if -9.6 < y < -4.4 else 4
            if abs(x) > w or abs(z) > w or (abs(x) > w - 1 and abs(z) > w - 1):
                return None
            return p[0] if -8.6 < y < -5.4 else p[1] if int(-y) % 2 else p[2]
        m.bryla(n, f, -5, 5, -11, -3, -5, 5)
        for st in ("przod", "tyl", "lewo", "prawo"):
            m.obraz(n, st, -3, -5, [".#..#.", "#....#", "..##..", ".####."], {"#": "1E6A1C" if n == "PapierL" else "4A1296"})
    zapisz(m, "DaneLampionu")


# ------------------------------------------------------------------ OLBRZYM: krok 0,6; buzia 18,6 × 8,8 studa mieści bramkę
def olbrzym():
    K = .6
    m = Woksele(K, brzeg=0)
    m.kosc("Cialo", "", (0, 0, 0)).kosc("RekaL", "Cialo", (-19 * K, 13 * K, 2 * K)).kosc("RekaP", "Cialo", (19 * K, 13 * K, 2 * K))
    m.kosc("Wnetrze", "Cialo", (0, 0, 0), neon=True).kosc("Jezyk", "Cialo", (0, 0, 0)).kosc("Oczy", "Cialo", (0, 21 * K, 0))
    SR, WYS = 17, 31  # od tej wysokości zwęża się czubek

    def pol(y):
        if y < SR:
            return 20.5 + (1.4 if y < 4 else .7 if y < 8 else 0)
        return 20.5 * max(0, 1 - ((y - SR) / (WYS - SR)) ** 2.5) ** (1 / 2.3)

    def dziura(x, y):
        return abs(x) < 15.6 and y < 14.6 and not (y > 12 and abs(x) > 13.8) and not (y > 13.2 and abs(x) > 12)

    def kol(y, x):
        t = y + 1.2 * math.sin(x * .7)
        return FIO[0] if t > 19 else FIO[1] if t > 10 else FIO[2] if t > 5.5 else LIM[2] if t > 2.5 else LIM[1]

    def przod(x, y):  # przednia ściana jest wypukła
        w = pol(y)
        if abs(x) > w:
            return None
        return round(-3 + 7 * (abs(x) / w) ** 5 + 6 * (max(0, y - 6) / 26) ** 4)

    def cialo(x, y, z):
        p = przod(x, y)
        if p is None or z < p or dziura(x, y):
            return None
        if y < 2 and int(abs(x) + 1) % 6 < 2 and abs(x) > 15:  # falbanka na dole
            return None
        return kol(y, x)
    m.bryla("Cialo", cialo, -23, 23, 0, WYS, -4, 12)
    for (x, y, z) in list(m.pola["Cialo"]):  # wargi: ciemny brzeg buzi
        if z < 1 and any(dziura(x + .5 + a, y + .5 + b) for a, b in ((1, 0), (-1, 0), (0, -1), (1, -1), (-1, -1))):
            del m.pola["Cialo"][x, y, z]
            m.pola["Wnetrze"][x, y, z] = LIM[1]
    for s in (1, -1):  # kocie uszy
        for y in range(25, 36):
            a, b = 6 + .55 * (y - 25), 15.5 - .45 * (y - 25)
            for x in range(4, 17):
                if a <= x + .5 <= b:
                    for z in range(2, 7):
                        sr = z == 2 and a + 1.8 < x + .5 < b - 1.6 and y < 33
                        m.pola["Cialo"][x if s > 0 else -x - 1, y, z] = ROZ1 if sr else FIO[1]
    # opaska ze sznura
    for y in (25, 26):
        w = pol(y + .5) + 1
        for x in range(-23, 23):
            if abs(x + .5) < w:
                p = przod(min(abs(x + .5), pol(y + .5) - .1), y + .5)
                for z in range(p - 1, p + 2):
                    m.pola["Cialo"][x, y, z] = LIM[2] if (x + y) // 2 % 3 else FIO[3]
    # policzki, kły nad bramką
    for s in (1, -1):
        for x in range(13, 17):
            for y in (16, 17):
                q = [z for z in range(-4, 12) if (x if s > 0 else -x - 1, y, z) in m.pola["Cialo"]]
                if q:
                    m.sciany["Cialo"][(x if s > 0 else -x - 1, y, min(q)), (0, 0, -1)] = ROZ2
        for y, a, b in ((13, 8, 11), (12, 8, 11), (11, 9, 10)):
            for x in range(a, b):
                m.pudlo("Cialo", "FFFFFF", *((x, x + 1) if s > 0 else (-x - 1, -x)), y, y + 1, -3, -1)
    # roześmiane oczy: łuki, które widać z daleka
    luk = [".######.", "########", "###..###", "##....##", "##....##"]
    for s in (1, -1):
        for r, w in enumerate(luk):
            for c, zn in enumerate(w):
                if zn == "#":
                    x = 4 + c
                    y = 23 - r
                    p = przod(x + .5, y + .5)
                    m.pudlo("Oczy", CIEMNY, *((x, x + 1) if s > 0 else (-x - 1, -x)), y, y + 1, p - 1, p + 1)
    # wnętrze: jasna ściana za bramką, od środka limonka, dalej fiolet
    def srodek(x, y, z):
        if not dziura(x, y):
            return None
        d = max(abs(x) / 15.6, abs(y - 6.5) / 8.6)
        return "F8FFD8" if d < .30 else LIM[1] if d < .50 else LIM[2] if d < .68 else FIO[2] if d < .84 else FIO[3]
    m.bryla("Wnetrze", srodek, -16, 16, 0, 15, 8, 9)
    # język: różowy dywan od bramki na murawę
    for x in range(-7, 7):
        for z in range(-13, 8):
            if (abs(x + .5) / 7.2) ** 4 + (max(0, -z - 7) / 6.2) ** 3 <= 1:
                m.pola["Jezyk"][x, 0, z] = JEZYK if abs(x + .5) < 1 else ROZ2
    for n, s in (("RekaL", -1), ("RekaP", 1)):  # łapki uniesione na boki
        m.bryla(n, lambda x, y, z: None if (abs(x * s - 22 - .28 * (y - 12)) / (3.6 + .10 * (y - 10))) ** 3 + (abs(z - 2) / 3.6) ** 3 + (max(0, y - 19) / 4) ** 3 + (max(0, 13 - y) / 4) ** 3 > 1 else FIO[0] if y > 17 else FIO[1], -32, 32, 8, 24, -3, 7)
    zapisz(m, "DaneOlbrzyma", spoina=1)


if __name__ == "__main__":
    duszek(LIM, (FIO[3], "FFFFFF"), "DaneDuszkaLim")
    duszek(FIO, (LIM[2], "FFFFFF"), "DaneDuszkaFio")
    palankin()
    lampion()
    olbrzym()
