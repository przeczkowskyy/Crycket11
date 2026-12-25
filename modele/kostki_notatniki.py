# -*- coding: utf-8 -*-
"""Trzy notatniki z małych kostek (styl MIX), wzór: arkusz mix2_ikony, drugi wiersz. Kolejność jak w Katalog.NOTATNIKI.

python -B modele/kostki_notatniki.py [notes1 …]   → zrodla/wspolne/Modele/Notatniki/<id>.luau
Podgląd: podglad_modeli.py <plik.jpg> notatniki (zamknięte), podglad_notatnik.py (otwieranie).
Zawias to oś Y w początku układu; spoczynek = zamknięty, front w −Z, kartki sięgają w −X. Kości: „Lewa” (przednia okładka z połową kartek),
„Prawa” (tylna z drugą połową), „Grzbiet” i „K1” … „K7”: kawałki luźnej kartki, każdy zaczyna się w swoim stawie i idzie w −X (rusza nimi klient/Rzeczy.luau).
Kostka to 1/14 szerokości kartki, więc na kawałek przypadają dwie, a pismo i spoiny zgadzają się ze stronami pod spodem.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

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


WSZYSTKIE = {"notes1": notes1, "notes2": notes2, "notes3": notes3}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        m = WSZYSTKIE[n]()
        print(n, m.model("Notatniki/" + n), "trójkątów")
