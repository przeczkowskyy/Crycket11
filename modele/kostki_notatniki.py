# -*- coding: utf-8 -*-
"""Jedenaście notatników z małych kostek (styl MIX), wzór: arkusze mix2_ikony, drugi wiersz (notes1–notes3), mix12_rzeczy (notes4–notes6), mix19_rzeczy (notes7–notes9) i mix27_rzeczy (notes10, notes11). Kolejność jak w Katalog.NOTATNIKI.

python -B modele/kostki_notatniki.py [notes1 …]   → zrodla/wspolne/Modele/Notatniki/<id>.luau
Podgląd: podglad_modeli.py <plik.jpg> notatniki (zamknięte), podglad_notatnik.py (otwieranie).
Zawias to oś Y w początku układu; spoczynek = zamknięty, front w −Z, kartki sięgają w −X. Kości: „Lewa” (przednia okładka z połową kartek),
„Prawa” (tylna z drugą połową), „Grzbiet” i „K1” … „K7”: kawałki luźnej kartki, każdy zaczyna się w swoim stawie i idzie w −X (rusza nimi klient/Rzeczy.luau).
Kostka to 1/14 szerokości kartki, więc na kawałek przypadają dwie, a pismo i spoiny zgadzają się ze stronami pod spodem.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403
from kostki_buty import scal  # noqa: E402

KSZER, KILE = 1.44, 7  # luźna kartka: szerokość i liczba kawałków (te same liczby w Rzeczy.luau)
K = KSZER / 14
KH = 0.95 / K  # połowa wysokości kartki, w kostkach
BX, BY = 14.6, 9.6  # blok kartek jest trochę większy niż luźna kartka: jasny brzeg widać spod okładki
GK, NAD = 0.006 / K, 0.004 / K  # połowa grubości luźnej kartki; o tyle nad papierem leży pismo
NIEB = rampa("7cc8ff 56acff 2c8eff 1a6ce0 1450b4 163a80")
FIOL = rampa("d494ff bc70f8 a250e8 803ac4 602a9c 3e1a66")
SREBRO = rampa("ffffff f8f8ff e6e6f6 c4c4de 9c9cc0 74749c")
KRAWEDZ = rampa("fff49c ffe262 ffcc34 f4a81a d08418 985416")
SKORA = rampa("c4863e ac6c2e 945422 78401a 5c3018 3a2014")
RUBIN = rampa("ffa0a8 ff5c6c f02c44 cc1c3c a01638 6c1432")
LAPA = ["..oo.oo..", "..oo.oo..", "oo.....oo", "oo.....oo", "...ooo...", "..ooooo..", ".ooooooo.", "..ooooo.."]
# strony: 14 kolumn tak, jak widzi je czytający; h nagłówek, a pismo; co drugi wiersz, zaczynając od góry
PRAWA = [".hhhhhhh......", ".aaaa.aaa.aa..", ".aa.aaaaa.aaa.", ".aaaaa.aa.aa..", ".aaa.aaaa.....", ".aaaa.aa.aaaa.", ".aa.aaa.aaaa..", ".aaaaa.aaa...."]
LEWA = {7: "..hhhhhh......", 5: "..aaaa.aa.aaa.", 3: "..aa.aaaaa.aa.", 1: "..aaaaa.aaa...", -2: "....aaaaa.....", -3: "...a.h.h.a....", -4: "..a.h...h.a...", -5: "..a...h...a...", -6: "..a..hhh..a...", -7: "...a.hhh.a....", -8: "....aaaaa....."}
PRAWA = {7 - 2 * i: w for i, w in enumerate(PRAWA)}


class Notatnik(Woksele):
    def __init__(self, okladka, papier, brzeg, atrament, akcent):
        super().__init__(K)
        self.wlasne = {}
        self.gladkie = {papier, brzeg, atrament, akcent}  # na kartkach nie ma spoin, żeby było widać pismo
        self.kosc("Lewa").kosc("Prawa").kosc("Grzbiet")
        for i in range(KILE):
            self.kosc("K%d" % (i + 1), staw=(-i * KSZER / KILE, 0, 0))
        self.pudlo("Lewa", okladka, -15, 0, -10, 10, -2, -1).pudlo("Prawa", okladka, -15, 0, -10, 10, 1, 2)
        klucz = {"h": akcent, "a": atrament}
        for k, zn in (("Lewa", 1), ("Prawa", -1)):  # zn: w którą stronę patrzy strona
            dno = -zn
            self.pole(k, papier, (0, 0, zn), -BX, 0, -BY, BY, 0)
            for s in (-1, 1):
                self.pole(k, brzeg, (s, 0, 0), min(dno, 0), max(dno, 0), -BY, BY, -BX if s < 0 else 0)
                self.pole(k, brzeg, (0, s, 0), -BX, 0, min(dno, 0), max(dno, 0), s * BY)
            self.pismo(k, klucz, zn, 0, 14, zn * NAD)
        for i in range(KILE):  # wierzch jak strona po prawej, spód jak strona po lewej: po przewróceniu nic nie przeskakuje
            k, x0, x1 = "K%d" % (i + 1), -2 * i - 2 - (0.12 if i < KILE - 1 else 0), -2 * i  # zakładka, żeby w zgięciu nie było szpar
            for zn in (-1, 1):
                self.pole(k, papier, (0, 0, zn), x0, x1, -KH, KH, zn * GK)
                self.pole(k, papier, (0, zn, 0), x0, x1, -GK, GK, zn * KH)
                self.pismo(k, klucz, zn, 2 * i, 2 * i + 2, zn * (GK + NAD))
            if i == KILE - 1:
                self.pole(k, papier, (-1, 0, 0), -GK, GK, -KH, KH, x0)

    def pole(self, k, barwa, n, a0, a1, b0, b1, g):
        """prostokąt poza siatką kostek; a, b: x i y (n w Z), z i y (n w X), x i z (n w Y); g: miejsce na osi n"""
        if n[2]:
            r = [(a0, b0, g), (a1, b0, g), (a1, b1, g), (a0, b1, g)]
        elif n[0]:
            r = [(g, b0, a1), (g, b0, a0), (g, b1, a0), (g, b1, a1)]
        else:
            r = [(a0, g, b1), (a1, g, b1), (a1, g, b0), (a0, g, b0)]
        self.wlasne.setdefault(k, []).append((r if sum(n) > 0 else r[::-1], n, barwa))

    def pismo(self, k, klucz, zn, c0, c1, z):
        """kolumny od c0 do c1 − 1, licząc od grzbietu"""
        for y, w in (LEWA if zn > 0 else PRAWA).items():
            w = (w[::-1] if zn > 0 else w)[c0:c1] + "."
            od = 0
            for i in range(1, len(w)):
                if w[i] != w[od]:
                    if w[od] in klucz:
                        self.pole(k, klucz[w[od]], (0, 0, zn), -c0 - i, -c0 - od, y, y + 1, z)
                    od = i

    def czworokaty(self, k):
        return super().czworokaty(k) + self.wlasne.get(k, [])

    def lapa(self, barwa, u=-3):
        for r, w in enumerate(LAPA):
            for c, zn in enumerate(w):
                if zn == "o":
                    self.pudlo("Lewa", barwa, u - 1 - c, u - c, 3 - r, 4 - r, -3, -2)
        return self

    def wypustki(self, barwa, *xs):
        for x in xs:
            self.pudlo("Lewa", barwa, x - 1, x + 1, 10, 11, -2, -1).pudlo("Prawa", barwa, x - 1, x + 1, 10, 11, 1, 2)
        return self


def notes1():
    m = Notatnik(NIEB, "FFFAEC", "F6DCB8", "5C86D8", "F0506C").lapa(SREBRO).wypustki(NIEB, -4, -7, -10)
    m.maluj("Lewa", (NIEB, 3), lambda x, y, z: x > -2)
    for y in (6, 2, -3, -7):  # kółka spirali
        m.pudlo("Grzbiet", SREBRO, -2, 2, y, y + 1, -3, 3).usun("Grzbiet", -1, 1, y, y + 1, -2, 2)
    return m


def notes2():
    m = Notatnik(FIOL, "FFF4DC", "F6D8AC", "9468C4", "C844D8").lapa(SREBRO, -2).wypustki(FIOL, -5, -8)
    m.pudlo("Grzbiet", (FIOL, 3), 0, 1, -10, 10, -2, 2)
    m.maluj("Lewa", (FIOL, 3), lambda x, y, z: -2 < x < -1 and z > -2 and y < 10)
    for s in (-1, 1):  # srebrne narożniki
        for x0, x1, a, b in ((-15, -11, 8, 10), (-15, -13, 6, 8)):
            y0, y1 = (a, b) if s > 0 else (-b, -a)
            m.pudlo("Lewa", SREBRO, x0, x1, y0, y1, -3, -1).pudlo("Prawa", SREBRO, x0, x1, y0, y1, 1, 2)
    m.pudlo("Lewa", (FIOL, 1), -16, -12, -2, 2, -3, -2).pudlo("Lewa", (FIOL, 1), -16, -15, -2, 2, -2, 2)  # zapinka
    m.pudlo("Lewa", SREBRO, -15, -13, -1, 1, -4, -3)
    return m


def notes3():
    m = Notatnik(SKORA, "FFECC4", "F2CC8C", "A8743C", "E03A48").wypustki(KRAWEDZ, -3, -7, -11)
    m.pudlo("Prawa", KRAWEDZ, -15, 0, -10, 10, 1, 2)
    m.pudlo("Lewa", KRAWEDZ, -15, 0, -10, 10, -3, -1).usun("Lewa", -13, -2, -8, 8, -3, -2)
    m.maluj("Lewa", SKORA, lambda x, y, z: z > -2 and -13 < x < -2 and abs(y) < 8)
    for x in (-13, -3):  # narożniki z nitami
        for y in (-9, 7):
            m.pudlo("Lewa", KRAWEDZ, x - (x < -9), x + 2 + (x > -9), y - (y > 0), y + 2 + (y < 0), -3, -2)
            m.pudlo("Lewa", (KRAWEDZ, 1), x, x + 2, y, y + 2, -4, -3)
    m.lapa(KRAWEDZ, -3)
    m.pudlo("Grzbiet", (KRAWEDZ, 3), 0, 1, -10, 10, -2, 2).pudlo("Grzbiet", KRAWEDZ, 0, 2, 6, 8, -3, 3).pudlo("Grzbiet", KRAWEDZ, 0, 2, -8, -6, -3, 3)
    m.pudlo("Grzbiet", KRAWEDZ, 0, 2, -2, 2, -3, 3).pudlo("Grzbiet", RUBIN, 2, 3, -1, 1, -2, 1)
    m.pudlo("Lewa", KRAWEDZ, -16, -12, -2, 2, -4, -2).pudlo("Lewa", RUBIN, -15, -13, -1, 1, -5, -4)  # klamra z rubinem
    m.pudlo("Prawa", RUBIN, -5, -2, -13, -10, 0, 1).usun("Prawa", -4, -3, -13, -12, 0, 1)  # zakładka
    return m


MORZE = rampa("88f4e8 50e0d2 22c4bc 169e9e 127a82 105662")
PERLA = rampa("ffffff ffffff f4f0fc d0cae6 a49cc4 7c74a0")
PLAZA = rampa("fff6e0 ffecc8 fad8a4 dcb07c b0845c 785440")
KULKA = rampa("ffffff f0fbff c8e8ff 98c8f4 6c9cdc 4a70b0")
ZLOTO2 = rampa("fff09a ffe058 ffc42c f09c18 c07418 844a18")
BAZALT = rampa("8c869c 6e687e 4c465a 383244 282332 1c1826")
OKUCIE = rampa("bcb8cc 9a96ae 7a768e 5c5870 444056 302c40")
OGNISTY = rampa("ffe07c ffbc48 ff9428 f46c14 c84a10 8c3014")
GALAKTYKA = rampa("b880ff 9654f4 6c2ed0 5020aa 3a1682 260e5a")
PLANETA = rampa("f4b8ff dc84fc bc58f0 9438d0 6e28a4 4a1c78")
LAWA, BLEKITNY = "FF9E30", "50ECFF"
LAPKA = ["..o.o..", "o.o.o.o", "o.....o", "..ooo..", ".ooooo.", ".ooooo."]


class NotatnikS(Notatnik):
    """notes4–notes6. Pod dłońmi (x −17…−12, y −7…−1) okładka jest płaska, żeby otwarta książka na nich leżała."""
    def rzezba(self, u, v, wiersze, klucz, z0, z1, k="Lewa"):
        """rysunek z kostek na okładce, tak jak widać go od przodu; u: kolumna przy grzbiecie, v: górny wiersz; boki bez jaśniejszych brzegów"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    x, y = u - 1 - c, v - r
                    self.pudlo(k, klucz[zn], x, x + 1, y, y + 1, z0, z1)
                    for z in range(z0, z1):
                        for d in KIER[:4]:
                            self.sciany[k][(x, y, z), d] = klucz[zn]
        return self

    def kolka(self, barwa):
        """spirala: kółka wystają za grzbiet, a zaczepy leżą na okładkach, więc po otwarciu nic nie zasłania stron"""
        for y in (6, 2, -3, -7):
            for x in range(2):
                self.rzezba(x + 1, y + 1, ["o", "o"], {"o": barwa}, -3, 3, "Grzbiet")
            self.rzezba(0, y + 1, ["oo", "oo"], {"o": barwa}, -3, -2).rzezba(0, y + 1, ["oo", "oo"], {"o": barwa}, 2, 3, "Prawa")
        return self

    def narozniki(self, barwa, z=-3):
        """ścięte jak na wzorze, przy zewnętrznym brzegu obu okładek"""
        for s in (-1, 1):
            for x0, x1, a, b in ((-16, -11, 8, 11), (-16, -13, 6, 8)):
                y0, y1 = (a, b) if s > 0 else (-b, -a)
                self.pudlo("Lewa", barwa, x0, x1, y0, y1, z, -1).pudlo("Prawa", barwa, x0, x1, y0, y1, 1, 2)
        return self


def notes4():  # muszla z perłą
    m = NotatnikS(MORZE, "FFFCF0", "FAE2B8", "2C9CA4", "F0647C").kolka((PERLA, 1.4)).narozniki(PLAZA).wypustki(MORZE, -4, -7)
    k = {"w": (PERLA, 1), "l": (PERLA, 3.6), "p": (KULKA, 2), "j": (KULKA, 0), "c": (KULKA, 3), "o": (ZLOTO2, 1.5)}
    m.rzezba(-3, 8, ["....www....", ".wwlwwwlww.", "wwwlwwwlwww", "wwwwlwlwwww", "lwwwlwlwwwl", ".lwwlwlwwl.", "..lwwwwwl..", "...wwwww...", "..wwwwwww.."], k, -3, -2)
    m.rzezba(-7, 3, ["jpp", "ppp", "ppc"], k, -5, -3)
    return m.rzezba(-5, -3, LAPKA, k, -3, -2)


def notes5():  # skała z żyłami lawy i ognistym kamieniem
    m = NotatnikS(BAZALT, "FFF0D4", "FF9C34", "9C5A3C", "F05A14").kolka((ZLOTO2, 1.4)).narozniki(OKUCIE).wypustki(OKUCIE, -4, -7)
    m.gladkie |= {LAWA}
    zyly = ["........o......", "......ooooo....", "....ooo...ooo..", "..ooo.......ooo", "ooo............", "...............", "...............", "...............", "...............", "...............", ".............oo", "...........ooo.", "...........o...", "...........o...", "ooo............", "..ooo..........", "....o..........", "....ooo........", "......o........"]
    for k, z0, wiersze in (("Lewa", -2, zyly), ("Prawa", 1, [""] * 10 + zyly[10:])):
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn == "o":
                    m.pudlo(k, LAWA, -c - 1, -c, 9 - r, 10 - r, z0, z0 + 1)
                    for d in KIER:
                        m.sciany[k][(-c - 1, 9 - r, z0), d] = LAWA
    k = {"o": (ZLOTO2, 1.4), "j": (OGNISTY, 0), "a": (OGNISTY, 1), "b": (OGNISTY, 2.6), "c": (OGNISTY, 3.6)}
    m.rzezba(-3, 6, LAPA, k, -4, -2)
    return m.rzezba(-4, -3, ["...j...", "..jab..", ".jaabb.", "jaaabbb", ".bbbcc.", "..bbc..", "...c..."], k, -4, -2)


def notes6():  # łapka i planeta z pierścieniem wśród gwiazd
    m = NotatnikS(GALAKTYKA, "FBF4FF", "FFC83C", "7C5CD4", "F0A010").kolka((ZLOTO2, 1.4)).narozniki(ZLOTO2).wypustki(OKUCIE, -4, -7)
    m.gladkie |= {BLEKITNY}
    for k in ("Lewa", "Prawa"):  # złoty brzeg okładek
        m.maluj(k, (ZLOTO2, 2), lambda x, y, z: abs(z) < 2 and -15 < x < 0 and (abs(y) > 9 or x < -14))
    k = {"o": (ZLOTO2, 1.4), "c": BLEKITNY, "j": (PLANETA, .4), "a": (PLANETA, 1.4), "b": (PLANETA, 2.4), "d": (PLANETA, 3.4)}
    m.rzezba(-3, 8, LAPA, k, -4, -2)
    m.obraz("Lewa", "przod", 1, 9, ["..c.........", ".c.........."], k)
    m.obraz("Lewa", "przod", 1, 1, [".c.........c.", "ccc..........", ".c..........."], k)
    m.obraz("Lewa", "przod", 1, -8, ["cc......c.", "cc......c."], k)
    m.rzezba(-4, -1, ["..aaa..", ".aaaab.", "aaaabbb", "aaabbbd", "abbbbdd", ".bbbdd.", "..ddd.."], k, -4, -2)
    m.rzezba(-5, -2, [".jja.", "jjaab", "jaabb", "aabbd", ".bbd."], k, -5, -4)
    m.rzezba(-3, -2, [".......oo", ".....oooo", "..oooo...", "ooooo....", "oo......."], k, -6, -4)
    return m


LODOWIEC = rampa("a4dcff 74c4ff 46a8fa 2c86e4 1f64b8 184a8c")
SOPEL = rampa("ffffff ecfbff bcecff 84d0f8 54a8e4 347cc0")
GRAFITY = rampa("78748c 5c586e 464256 343142 262332 1a1824")
NEONROZ = rampa("ff90d4 ff60c0 ff34a4 dc1f88 a8186c 701650")
NEONCYJ = rampa("b4fcff 78f4fc 28e0ee 14b4cc 1484a4 145c7c")
MARMUR = rampa("ffffff fdfcff efedf6 cfcce0 a5a1c0 7a769c")
SZAFIR = rampa("d4f4ff 7cd0ff 3498fc 1c6ce4 1850b4 143880")
ROZNEON, CYJAN, LILA = "FF46B4", "28E6F4", "A868F8"


class NotatnikG(NotatnikS):
    """notes7–notes9"""
    def rysunek(self, wiersze, klucz, v, k="Lewa", tyl=False):
        """płaskie barwy na okładce, kolumna 0 przy grzbiecie; linia przechodzi też przez brzeg okładki"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    p = (-c - 1, v - r, 1 if tyl else -2)
                    if p in self.pola[k]:
                        for d in KIER:
                            self.sciany[k][p, d] = klucz[zn]
        return self


def notes7():  # lód: kryształy w narożach, płatek śniegu, góry
    m = NotatnikG(LODOWIEC, "F8FDFF", "C8E8FA", "4C8CD0", "2C9CF0").kolka((PERLA, 1.4)).narozniki((SOPEL, 1.4)).wypustki(LODOWIEC, -4, -7)
    for k in ("Lewa", "Prawa"):  # każdy kryształ ma jasną i ciemną połowę
        m.maluj(k, (SOPEL, 2.8), lambda x, y, z: abs(y) > 6 and x < -11 and (abs(z) > 2 if k == "Lewa" else True) and -x - 11 > abs(y) - 6 and (x < -13 or abs(y) > 8))
    k = {"o": (ZLOTO2, 1.4), "w": (PERLA, 1), "l": (SOPEL, 2)}
    m.rzezba(-3, 8, LAPA, k, -4, -2)
    m.rzezba(-4, -1, ["...w...", "w..w..w", ".w.w.w.", "..www..", ".w.w.w.", "w..w..w", "...w..."], k, -3, -2)
    return m.rysunek(["...l...........", "..lll....l.....", ".lllll..lll....", "lllllllllllllll"], k, -7)


def notes8():  # grafit z neonowymi ścieżkami i pikselami
    m = NotatnikG(GRAFITY, "F6F4FF", "D8C8FF", "6C64A0", "F0309C").kolka((ZLOTO2, 1.4)).wypustki(GRAFITY, -4, -7)
    m.narozniki((NEONROZ, 1.4))
    for k in ("Lewa", "Prawa"):
        m.maluj(k, (NEONCYJ, 2), lambda x, y, z: y < -6 and (x < -15 or y < -10 or abs(z) > 2 or k == "Prawa" and (x < -13 or x < -11 and y < -8)))
    m.gladkie |= {ROZNEON, CYJAN, LILA}
    k = {"c": CYJAN, "m": ROZNEON, "f": LILA, "o": (ZLOTO2, 1.4)}
    linie = ["....cccccc.....", "...cc..........", "..cc...........", "..c............", ".............mm", ".............m.", ".............m.", ".............m.", ".............m.", "............mm.", "............m..", "...m.c......m..", "....c....mmmm..", "...c....mm.....", ".......mm......", "......mm.......", "..mmmmm........", "...............", "ffffffffff....."]
    m.rysunek(linie, k, 9).rysunek([""] * 4 + linie[4:], k, 9, "Prawa", True)
    return m.rzezba(-3, 7, LAPA, k, -4, -2)


def notes9():  # marmur w złocie, wieniec z szafirem
    m = NotatnikG(MARMUR, "FFFDF6", "FFD868", "8C84B4", "E8A010").kolka((ZLOTO2, 1.4)).narozniki((ZLOTO2, 1.4)).wypustki(ZLOTO2, -4, -7)
    for k in ("Lewa", "Prawa"):  # złota rama
        m.maluj(k, (ZLOTO2, 2), lambda x, y, z: abs(z) < 2 and -15 < x < 0 and (abs(y) > 9 or x < -14 or x > -1))
        for p in list(m.pola[k]):  # pod kartkami jedna barwa: tego i tak nie widać
            m.sciany[k][p, (0, 0, 1 if k == "Lewa" else -1)] = (ZLOTO2, 2)
    k = {"o": (ZLOTO2, 2.3), "z": (ZLOTO2, 2.6), "s": (MARMUR, 3.4), "j": (SZAFIR, .8), "c": (SZAFIR, 2), "d": (SZAFIR, 3.2)}
    m.rysunek([".........ss....", "........ss.....", "...............", "..ss...........", "...ss..........", "...............", "............ss.", "...........ss.."], k, 8)
    m.rysunek(["...............", "...sss.........", ".....sss.......", ".......s.......", "...............", "...............", "...............", ".........sss...", "...........sss."], k, 5, "Prawa", True)
    m.rzezba(-3, 7, LAPA, k, -4, -2)
    return m.rzezba(-2, -1, ["z........z", "zz......zz", ".zz....zz.", "zz..zz..zz", ".zzzjczzz.", "..zzcdzz..", "....zz...."], k, -4, -2)


OBERZYNA = rampa("a488d8 8464bc 644898 4c3478 38265c 261a42")
LILIA = rampa("ffffff ece6fa ccc4e4 a69cc6 7e749e 5a5278")
KREM = rampa("fffdf4 fff2da f6e2c0 d8bc94 ac9072 806850")
SLUZ = rampa("f0ff9c d0f83c a8e020 80b81c 5c8820 40601c")
SZKARLAT = rampa("f0647c d43c5c b82848 941a3c 701238 4c0c2c")
JADEIT = rampa("80f0bc 4cdca0 28bc86 189870 107458 0c5046")
CHWOST = rampa("ff9470 ff6448 f43c30 d02830 9c1c30 6c1428")


class NotatnikH(NotatnikG):
    """notes10 i notes11"""
    def czworokaty(self, k):
        return scal(Woksele.czworokaty(self, k), self.pola[k]) + self.wlasne.get(k, [])

    def spod(self, barwa):
        """pod kartkami jedna barwa: tego i tak nie widać"""
        for k, zn in (("Lewa", 1), ("Prawa", -1)):
            for p in self.pola[k]:
                self.sciany[k][p, (0, 0, zn)] = barwa
        return self

    def pajeczyna(self, barwa):
        """sieć w dolnym rogu przy grzbiecie, z pikseli o połowę mniejszych niż kostka"""
        promienie = [(0, 15), (7, 13), (13, 7), (15, 0)]
        linie = [((0, 0), p) for p in promienie] + [((a * q, b * q), (c * q, d * q)) for (a, b), (c, d) in zip(promienie, promienie[1:]) for q in (.5, .85)]
        piksele = set()
        for (a, b), (c, d) in linie:
            n = int(max(abs(c - a), abs(d - b))) + 1
            piksele |= {(-int(round(a + (c - a) * i / n)) - 1, int(round(b + (d - b) * i / n))) for i in range(n + 1)}
        d = (0, 0, -1)
        for rogi, _, kol in scal([([(x, y + 1, 0), (x + 1, y + 1, 0), (x + 1, y, 0), (x, y, 0)], d, barwa) for x, y in piksele]):
            self.wlasne["Lewa"].append(([(x / 2 - 1, y / 2 - 9.5, -2 - 10 * NAD) for x, y, _ in rogi], d, kol))
        return self


SZEW = ["..s.s", "...s.", "s.s.s", ".s...", "s.s.."]


def notes10():  # szwy, szlam spod okucia, pajęczyna i kocie oko w zapince
    m = NotatnikH(OBERZYNA, "FBF6E6", "D9CCF2", "6A4E9C", "6FA81A").kolka((ZLOTO2, 1.4)).narozniki((LILIA, 1.6)).wypustki((LILIA, 2), -4, -7)
    for k in ("Lewa", "Prawa"):  # jaśniejszy brzeg okładek
        m.maluj(k, (OBERZYNA, 1), lambda x, y, z: abs(z) < 2 and -15 < x < 0 and (abs(y) > 9 or x < -14 or x > -1))
    k = {"w": (KREM, 1), "s": (KREM, 1.6), "n": (LILIA, 1.4), "z": (SLUZ, 1), "c": (SLUZ, 2.4), "v": (OBERZYNA, 1), "V": (OBERZYNA, 0), "k": "181226", "o": (KREM, 1)}
    m.gladkie |= {ton((LILIA, 1.6))} | {ton((SLUZ, 1), q) for q in (-1, 0, 1)} | {"181226"}
    m.rysunek(["...." + w for w in SZEW], k, 6, "Prawa", True).pajeczyna(ton((LILIA, 1.6)))
    m.rzezba(-2, 9, SZEW, k, -3, -2).rysunek(["........" + w for w in SZEW], k, -4)
    m.rzezba(-8, 10, ["zzz....", "zzzz...", "z.zzz..", "c.zzzzz", "..z.zzz", "..c.z.z", "....z.z", "....c.c"], k, -3, -2)
    m.narozniki((LILIA, 1.6), -4)
    m.rzezba(-2, 5, LAPA, k, -4, -2)
    return m.rzezba(-10, 2, ["..VVVV.", ".vzkzvv", "vzzkzzv", ".vzkzvv", "..vvvv."], k, -3, -2).spod((OBERZYNA, 2))


def notes11():  # smocze łuski, obłok, złoty węzeł z chwostem
    m = NotatnikH(SZKARLAT, "FFF9E6", "FFD868", "A8543C", "1C9C70").kolka((ZLOTO2, 1.4)).wypustki(ZLOTO2, -4, -7)
    for k in ("Lewa", "Prawa"):
        m.maluj(k, (SZKARLAT, 1), lambda x, y, z: abs(z) < 2 and -15 < x < 0 and (abs(y) > 9 or x > -1))
        m.maluj(k, (ZLOTO2, 2), lambda x, y, z: abs(z) < 2 and x < -14)
    k = {"o": (KREM, 1), "w": (KREM, 1), "d": (KREM, 3.8), "g": (ZLOTO2, 1.4), "G": (ZLOTO2, 3.4), "r": (CHWOST, 1.4), "R": (CHWOST, 3)}

    def luski(kosc, x0, x1, y0, y1, gdzie, z0, z1):  # rzędy łusek, co druga jaśniejsza, z cieniem pod zaokrągleniem
        for x in range(x0, x1):
            for y in range(y0, y1):
                if gdzie(-x - 1, y):
                    u = x + 40 + (2 if (y + 20) // 2 % 2 else 0)
                    b = (JADEIT, 3.8) if y % 2 == 0 and u % 4 in (0, 3) else (JADEIT, .6 if u // 4 % 2 else 1.8)
                    m.pudlo(kosc, b, x, x + 1, y, y + 1, z0, z1)
                    for z in range(z0, z1):
                        for d in KIER[:4]:
                            m.sciany[kosc][(x, y, z), d] = b
    gora = lambda c, y: c + (9 - y) * 1.2 < 12 and c > 1  # noqa: E731
    dol = lambda c, y: c - 6 > (y + 10) * .9  # noqa: E731
    luski("Lewa", -11, 0, 4, 10, gora, -3, -2)
    luski("Lewa", -15, 0, -10, -3, dol, -2, -1)
    luski("Prawa", -15, 0, -10, 0, lambda c, y: c > 4 + (y + 10) * .9, 1, 2)
    m.rzezba(-8, 10, ["gggggggg", "gggGGGGg", "..gGggGg", "..gGgGGg", "..gggggg", ".....ggg"], k, -4, -2)
    m.rzezba(-8, 10, ["gggggggg", "gggGGGGg", "..gGggGg", "..gGgGGg", "..gggggg", ".....ggg"], k, 1, 2, "Prawa")
    m.rzezba(-1, -4, ["..wwwww...", ".wwdddww..", ".wdwwwdw..", ".wdwddwwww", "wwwdwwwwwg", "ggggggggg."], k, -4, -2)
    m.rzezba(-2, 5, LAPA, k, -4, -2)
    m.pudlo("Lewa", (SZKARLAT, 1), -16, -15, -2, 2, -2, 2)  # zapinka
    m.rzezba(-10, 3, ["..ggg..", ".gg.gg.", "gg.g.gg", "g.gGg.g", "gg.g.gg", ".gg.gg.", "..ggg.."], k, -3, -2)
    return m.rzezba(-11, -4, [".ggg.", ".ggg.", ".rRr.", ".rRr.", "rRrRr", "rRrRr", "rRrRr"], k, -3, -2).spod((SZKARLAT, 2))


WSZYSTKIE = {"notes1": notes1, "notes2": notes2, "notes3": notes3, "notes4": notes4, "notes5": notes5, "notes6": notes6, "notes7": notes7, "notes8": notes8, "notes9": notes9, "notes10": notes10, "notes11": notes11}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        m = WSZYSTKIE[n]()
        print(n, m.model("Notatniki/" + n), "trójkątów")
