# -*- coding: utf-8 -*-
"""Dziewięć bramek do treningu z małych kostek (styl MIX), wzór: arkusz mix7_bramki, kolejność jak w Katalog.BRAMKI.

python -B modele/kostki_bramki.py [bramka01 …]   → zrodla/wspolne/Modele/Bramki/<id>.luau
Podgląd: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> bramki
Układ: kostka 0,15 studa, otwarta strona w +Z, y = 0 na ziemi, światło bramki 34 × 25 kostek. Trening.luau kopie w x ±2,3 studa, y 1–3,4, z −1,5.
Wspólna rama: dwa słupy, poprzeczka, schodkowe boki do tyłu i siatka z oczek 4 × 4 kostki. Każda bramka daje swoje barwy i ozdoby.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

K = 0.15
TYL = (-11, -9, -7, -5, -4)  # gdzie kończy się każdy stopień boku, od dołu; stopień ma 5 kostek wysokości
SIEC = (-8, -7, -6, -5, -4)  # gdzie na tym stopniu wisi siatka: idzie do tyłu o jedną kostkę, więc oczka zostają kwadratowe
KOL = (-13, -8, -3, 2, 7, 12)  # pionowe nitki
KORA = rampa("bc8c5c a87648 94623e 764a32 58362a 40262c")
LINA = rampa("fff0c0 ffe0a0 f4cc88 dcaa68 b88450 8a5c44")
KARTON = rampa("f8c890 ecb070 dc9a58 c07e44 9a6038 74442e")
LATA = rampa("fff0d4 fae0bc eeccA0 d8b088 b48c6c 8c6858")
TASMA = rampa("e6e4f4 d2d0e4 bcb8d2 9c98b8 7c7898 585470")
FARBA = rampa("ffffff fefdff f8f6ff dcd8f0 b8b2d8 8c86b4")
NITKA = rampa("d8d6ea c0bcda a8a4c8 8e8ab2 726e98 58547c")
MAGENTA = rampa("ff8cec ff62dc fa3cc4 d824a4 aa1c88 7a1a6c")
CYJAN = rampa("8cf8ff 50ecfa 14d6ec 16aed4 1a80b4 1c5688")
GRAF = rampa("8c86a4 706a88 585270 443e5a 342e48 242036")
LOD = rampa("d8f4ff b0e2ff 86ccfc 5cb0f2 3e8edc 2e6cb4")
SNIEG = rampa("ffffff fcfeff f2f9ff cfe2f8 a4c0e8 7894c8")
STATEK = rampa("907484 7a6070 665060 524050 403242 2c2434")
KOTWA = rampa("f4f4ff dcdcec c0c0d8 9c9cb8 7c7c9a 5c5c7a")
SZNUR = rampa("e4b480 cc9a64 b48050 966640 764e38 583a34")
CUKIER = rampa("ff9cd0 ff74b8 fa509e e0388a b82a78 861e60")
LUKIER = rampa("fffcfe fff2fa ffe4f2 fcc4e0 e49cc4 b0689a")
KRAWEDZ = rampa("fff49c ffe262 ffcc34 f4a81a d08418 985416")
RUBIN = rampa("ff9a8c fa5a50 e4303a be2038 8e1a38 5e1632")
ZAR = rampa("ffa070 ff7a48 f4522c d63824 a62a26 742028")
SMOK = rampa("7c7694 625c7c 4c4664 3a3450 2c2640 1e1a2e")
KOSC = rampa("fff4b0 ffe27c fac450 dc9c38 b0742c 7c4e2a")


class Pola(dict):
    """kostki siatki: ścianka przyklejona do ramy jest zakryta, więc się nie rysuje"""
    def __contains__(self, p):
        return dict.__contains__(self, p) or p in self.rama


class Bramka(Woksele):
    def __init__(self, nitka, neon=False):
        super().__init__(K)
        self.kosc("Rama")
        self.kosc("Siatka", neon=neon)
        self.pola["Siatka"] = Pola()
        self.pola["Siatka"].rama = self.pola["Rama"]
        self.nitka = nitka

    def czworokaty(self, k):  # nitki są grube na jedną kostkę: bez jaśniejszych brzegów, żeby zostały długimi paskami
        self.c_brzeg = 0 if k == "Siatka" else .5
        return super().czworokaty(k)

    def r(self, barwa, *p):
        return self.pudlo("Rama", barwa, *p)

    def dwa(self, barwa, x0, x1, *p):
        """to samo po obu stronach osi"""
        return self.r(barwa, x0, x1, *p).r(barwa, -x1, -x0, *p)

    def przod(self, u, v, wiersze, klucz):
        return self.obraz("Rama", "tyl", u, v, wiersze, klucz)  # gracz patrzy na otwartą stronę, czyli +Z

    def rama(self, slup, belka, bok, tyl, stopa=None, strony=(-1, 1)):
        """słupy, poprzeczka, schodkowe boki i belki przy ziemi"""
        self.r(tyl, -17, 17, 0, 3, -11, -8)
        for s in strony:
            self.bok(s, bok)
        self.dwa(slup, 17, 22, 0, 25, 5, 10)
        self.dwa(stopa or slup, 16, 23, 0, 5, 4, 11)
        self.r(belka, -23, 23, 25, 30, 4, 11)
        return self

    def bok(self, s, barwa):
        def p(*q):
            self.r(barwa, *((17, 21) if s > 0 else (-21, -17)), *q)
        p(0, 3, -11, 5)
        for i, z in enumerate(TYL):
            p(3 + 5 * i, 8 + 5 * i - (i == 4), z, z + 4)
        p(24, 27, -4, 5)

    def siatka(self, strony=(-1, 1)):
        def n(*q):
            self.pudlo("Siatka", self.nitka, *q)
        for x in KOL:
            for i, z in enumerate(SIEC):
                n(x, x + 1, 2 + 5 * i + (i == 0), 7 + 5 * i, z, z + 1)
            n(x, x + 1, 26, 27, -3, 4)
        for i, z in enumerate(SIEC):  # poziome nitki przechodzą za pionowymi
            n(-17, 17, 7 + 5 * i - (i == 4), 8 + 5 * i - (i == 4), z, z + 1)
        for s in strony:
            x = 19 if s > 0 else -20
            for i in range(4):
                n(x, x + 1, 7 + 5 * i, 8 + 5 * i, TYL[i] + 4, 5)
            for z, y in ((-6, 8), (-1, 23)):
                n(x, x + 1, 3, y, z, z + 1)
        return self

    def wypustki(self, barwa, *xs, y=30):
        for x in xs:
            self.r(barwa, x - 2, x + 2, y, y + 2, 5, 9)
        return self

    def spoiny(self, barwa, ys, x0=17, x1=22, z0=5, z1=10):
        """ciemniejsza linia dookoła słupa: słup z kilku klocków"""
        self.maluj("Rama", barwa, lambda x, y, z: int(y) in ys and x0 <= abs(x) < x1 and z0 <= z < z1)
        return self


def bramka01():
    m = Bramka((SZNUR, 1)).rama(KORA, KORA, (KORA, 3), (KORA, 3), stopa=KORA)
    m.usun("Rama", -23, 23, 0, 5, 4, 11).dwa(KORA, 16, 22, 0, 33, 5, 11)  # okrągłe pnie zamiast klocków: słupy wystają nad poprzeczkę
    m.dwa((KORA, 1), 17, 21, 33, 34, 6, 10)
    m.dwa(KORA, 23, 26, 25, 30, 5, 10).spoiny((KORA, 3), (13, 14), 16, 22, 5, 11)
    for u, v, w in ((-10, 28, ["dddddd"]), (4, 27, ["ddddddd"]), (-4, 26, ["ddddd"])):
        m.przod(u, v, w, {"d": (KORA, 3)})
    m.wypustki(KORA, -8, 8)
    for y in (22, 3):  # skrzyżowana lina na węzłach
        for x in (-23, 15):
            x0 = x - (x > 0)
            for i in range(10):  # każdy wiersz zachodzi na poprzedni, więc lina jest ciągła
                a = round(i * 7 / 9)
                for q in (a, 7 - a):
                    m.pudlo("Siatka", LINA, x0 + q, x0 + q + 2, y + i, y + i + 1, 11, 12)
            m.pudlo("Siatka", (LINA, 1), x0 + 3, x0 + 6, y + 3, y + 7, 11, 13)
    m.siatka().model("Bramki/bramka01")
    return m


def bramka02():
    m = Bramka((SZNUR, 1)).rama(KARTON, KARTON, KARTON, (KARTON, 3), strony=(1,))
    for i, z in enumerate(TYL):  # lewy bok to tekturowa ściana ze schodkami i łatkami
        m.r(KARTON, -21, -18, 5 * i, 5 * i + 5 + 2 * (i == 4), z, 5)
    m.r((KARTON, 3), -21, -18, 0, 1, -11, 5)
    for u, v, sz, wy in ((-8, 6, 5, 5), (-4, 15, 6, 6), (-3, 24, 4, 6)):
        m.r(LATA, -22, -21, v - wy, v, u, u + sz)
    for s in (-1, 1):  # taśma
        m.r(TASMA, 10 * s - 2 if s < 0 else 8, 10 * s + 2 if s < 0 else 12, 24, 31, 3, 12)
    m.usun("Rama", -17, 17, 24, 25, 4, 11)
    m.dwa(TASMA, 16, 23, 20, 24, 4, 11).dwa(TASMA, 16, 23, 5, 9, 4, 11).usun("Rama", 22, 23, 0, 5, 4, 11).usun("Rama", -23, -22, 0, 5, 4, 11)
    m.wypustki(KARTON, -4, 4).wypustki(TASMA, -10, 10, y=31)
    m.siatka(strony=(1,)).model("Bramki/bramka02")
    return m


def bramka03():
    m = Bramka((NITKA, 1)).rama(FARBA, FARBA, (FARBA, 2.5), (FARBA, 3))
    m.spoiny((FARBA, 3.5), (11, 18))
    m.maluj("Rama", (FARBA, 3.5), lambda x, y, z: y > 25 and y < 30 and z > 4 and int(abs(x)) == 9)
    m.wypustki(FARBA, -18, -7, 7, 18)
    m.siatka().model("Bramki/bramka03")
    return m


def bramka04():
    m = Bramka((GRAF, 2)).rama(MAGENTA, MAGENTA, CYJAN, MAGENTA, stopa=GRAF)
    m.dwa(GRAF, 15, 24, 23, 31, 3, 12).dwa(GRAF, 16, 23, 5, 6, 4, 11)
    for y in (8, 11, 17, 20):  # jaśniejsze paski na świecących słupach
        m.maluj("Rama", (MAGENTA, 1), lambda x, q, z: int(q) == y and 17 <= abs(x) < 22 and z > 5)
    m.wypustki(MAGENTA, -5, 5).wypustki(GRAF, -19, 19, y=31)
    m.siatka().model("Bramki/bramka04")
    return m


def bramka05():
    m = Bramka((LOD, 3)).rama(LOD, LOD, LOD, (LOD, 3))
    m.dwa(LOD, 16, 23, 15, 21, 5, 11).spoiny((LOD, 3.5), (5, 14, 21), 16, 23, 4, 11)
    for u, v in ((-20, 12), (18, 19), (-20, 20), (18, 4), (-20, 4), (18, 12)):
        m.przod(u, v, ["jj.", "j..", "..."], {"j": (LOD, 0)})
    # śnieg: dwa kopczyki ze schodków i nawisy
    m.r(SNIEG, -24, 24, 30, 32, 3, 12).r(SNIEG, -23, -2, 32, 34, 4, 11).r(SNIEG, 2, 23, 32, 34, 4, 11)
    m.r(SNIEG, -17, -6, 34, 36, 5, 10).r(SNIEG, 6, 19, 34, 36, 5, 10).r(SNIEG, 10, 16, 36, 38, 6, 9)
    for x0, x1, y in ((-24, -20, 28), (-15, -11, 26), (-11, -7, 28), (-3, 1, 29), (6, 9, 29), (9, 13, 26), (19, 24, 28)):
        m.r(SNIEG, x0, x1, y, 30, 11, 12)
    m.r(SNIEG, -24, -23, 27, 30, 4, 12).r(SNIEG, 23, 24, 28, 30, 3, 12)
    m.siatka().model("Bramki/bramka05")
    return m


def bramka06():
    m = Bramka((SZNUR, 2)).rama(STATEK, STATEK, STATEK, (STATEK, 3))
    m.dwa(STATEK, 23, 25, 25, 31, 4, 11).r(STATEK, -23, 23, 30, 31, 4, 11)
    m.spoiny((STATEK, 3.5), (12, 19))
    m.maluj("Rama", (STATEK, 3), lambda x, y, z: z > 10 and int(y) == 27 and -16 < x < 6 or z > 10 and int(y) == 28 and 6 <= x < 17)
    m.dwa(KOTWA, 18, 21, 26, 29, 11, 12)
    m.wypustki(STATEK, -16, 16, y=31)
    m.r(SZNUR, -7, -4, 31, 46, 6, 9).r(LINA, -8, -3, 31, 34, 5, 10).r(LINA, -8, -3, 43, 46, 5, 10)
    m.r(KORA, -4, 11, 35, 44, 7, 8).usun("Rama", 9, 11, 38, 41, 7, 8).usun("Rama", 10, 11, 43, 44, 7, 8)
    for sc, u in (("tyl", -1), ("przod", -7)):  # łapka po obu stronach flagi
        m.obraz("Rama", sc, u, 42, ["...ll...", "ll.ll.ll", "ll....ll", "..llll..", ".llllll.", ".llllll."], {"l": LINA})
    m.siatka().model("Bramki/bramka06")
    return m


def bramka07():
    m = Bramka((CUKIER, 2)).rama(CUKIER, CUKIER, (CUKIER, 1), (CUKIER, 3))
    m.usun("Rama", -22, -17, 5, 25, 5, 10).usun("Rama", 17, 22, 5, 25, 5, 10)
    m.dwa(CUKIER, 16, 22, 5, 25, 5, 11)

    def paski(x, y, z):  # skos idzie dookoła słupa, w prawo i w górę, kostka na kolumnę: q to numer kolumny, ciągły także na rogach
        x = x if x > 0 else x + 38
        q = z - 10.5 if x < 17 and z < 10 else x - 16.5 if z > 10 else 15.5 - z
        return LUKIER if (int(y) - int(q)) % 8 < 4 else CUKIER
    m.maluj("Rama", paski, lambda x, y, z: 16 <= abs(x) < 22 and 5 <= y < 25 and z > 5)
    m.r(LUKIER, -24, 24, 28, 32, 3, 12).r(LUKIER, -22, 22, 32, 33, 4, 11)  # lukier
    for x0, x1, y in ((-24, -20, 23), (-20, -16, 26), (-14, -9, 22), (-9, -5, 27), (-2, 2, 25), (7, 11, 26), (14, 18, 24), (20, 24, 26)):
        m.r(LUKIER, x0, x1, y, 28, 11, 12)
    m.r(LUKIER, -24, -23, 25, 28, 4, 12).r(LUKIER, 23, 24, 26, 28, 3, 12)
    m.wypustki(LUKIER, -16, 0, 12, y=33)
    m.siatka().model("Bramki/bramka07")
    return m


def bramka08():
    m = Bramka((KRAWEDZ, 3)).rama(KRAWEDZ, KRAWEDZ, (KRAWEDZ, 3), (KRAWEDZ, 3.5))
    m.dwa(KRAWEDZ, 16, 23, 5, 8, 5, 11).dwa(KRAWEDZ, 16, 23, 22, 25, 4, 11).dwa(KRAWEDZ, 15, 24, 25, 31, 3, 12).spoiny((KRAWEDZ, 3), (14,))
    m.maluj("Rama", (KRAWEDZ, 3), lambda x, y, z: 25 <= y < 30 and abs(x) < 15 and z > 4 and int(x + 40) // 5 % 2 == 0)
    m.wypustki(KRAWEDZ, -18, 18, y=31)
    # korona
    m.r(KRAWEDZ, -9, 9, 30, 32, 4, 11).r((KRAWEDZ, 1.5), -8, 8, 32, 36, 5, 10).r((KRAWEDZ, 1.5), -4, 4, 36, 38, 5, 10)
    m.dwa((KRAWEDZ, 1.5), 6, 9, 36, 38, 6, 9).r((KRAWEDZ, 1.5), -2, 2, 38, 40, 6, 9)
    m.dwa(KRAWEDZ, 6, 10, 38, 42, 5, 10).r(KRAWEDZ, -3, 3, 40, 44, 5, 10)
    m.r(RUBIN, -2, 2, 32, 36, 10, 11)
    m.siatka().model("Bramki/bramka08")
    return m


def bramka09():
    m = Bramka("FF7A1E", neon=True).rama(ZAR, SMOK, SMOK, (SMOK, 3), stopa=(ZAR, 3))
    m.spoiny((ZAR, 3.5), (11, 18))
    m.dwa(SMOK, 15, 24, 24, 31, 3, 12)
    for i, z in enumerate(TYL):  # płytki na grzbiecie, schodek po schodku
        m.dwa(ZAR, 18, 21, 5 + 5 * i, 7 + 5 * i, z - 2, z)
    m.wypustki(ZAR, -19, 19, y=31).wypustki(ZAR, -12, 12)
    # głowa smoka na poprzeczce
    m.r(SMOK, -7, 7, 29, 37, 5, 14).r(SMOK, -5, 5, 37, 39, 6, 12)
    m.r(SMOK, -5, 5, 27, 33, 14, 20).r((SMOK, 3), -4, 4, 26, 27, 13, 19)
    m.r(SMOK, -9, -7, 32, 36, 6, 9).r(SMOK, 7, 9, 32, 36, 6, 9)
    m.przod(-3, 31, ["d....d", "d....d"], {"d": (SMOK, 5)})
    for s in (-1, 1):  # rogi schodkami do tyłu
        for i, (y, z) in enumerate(((37, 8), (40, 5), (43, 2))):
            w = 2 if i < 2 else 1
            m.r(KOSC, s * 5 - w, s * 5 + w, y, y + 3, z, z + 4 - (i == 2))
    m.kosc("Oczy", neon=True)
    for s in (-1, 1):
        a, b = (3, 7) if s > 0 else (-7, -3)
        for y, c, u, v in ((35, "FFD22E", 2, 4), (34, "FFD22E", 0, 4), (33, "FF9A1E", 0, 4)):  # skośne, groźne
            m.pudlo("Oczy", c, a + u if s > 0 else b - v, a + v if s > 0 else b - u, y, y + 1, 14, 15)
    m.siatka().model("Bramki/bramka09")
    return m


WSZYSTKIE = {"bramka%02d" % i: f for i, f in enumerate((bramka01, bramka02, bramka03, bramka04, bramka05, bramka06, bramka07, bramka08, bramka09), 1)}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        m = WSZYSTKIE[n]()
        print(n, m.trojkaty(), "trójkątów, %.2f–%.2f studa" % m.rozmiar()[:2])
