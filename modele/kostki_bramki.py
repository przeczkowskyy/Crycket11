# -*- coding: utf-8 -*-
"""Dwadzieścia pięć bramek do treningu z małych kostek (styl MIX), wzór: arkusze mix7_bramki (bramka01–bramka09), mix12_rzeczy (bramka10–bramka15), mix19_rzeczy (bramka16–bramka21) i mix27_rzeczy (bramka22–bramka25), kolejność jak w Katalog.BRAMKI.

python -B modele/kostki_bramki.py [bramka01 …]   → zrodla/wspolne/Modele/Bramki/<id>.luau
Podgląd: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> bramki
Układ: kostka 0,15 studa, otwarta strona w +Z, y = 0 na ziemi, światło bramki 34 × 25 kostek. Trening.luau kopie w x ±2,3 studa, y 1–3,4, z −1,5.
Wspólna rama: dwa słupy, poprzeczka, schodkowe boki do tyłu i siatka z oczek 4 × 4 kostki. Każda bramka daje swoje barwy i ozdoby.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403
from kostki_buty import scal  # noqa: E402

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


KORAL = rampa("ffc0b8 ff9ea0 f87e88 de5c70 b04260 782c50")
RAFA = rampa("ffa4b4 ff7a94 f4567c cc3866 98285a 641c4c")
MANDARYNKA = rampa("ffc070 ffa444 fc8626 e2681a b04c1c 783220")
PLAZA = rampa("fff2d6 ffe4b8 f6cc94 d8a670 ac7c54 78543e")
MUSZLA = rampa("ffffff ffffff f6f4ff d0cae8 a49cc8 7c74a4")
OCEAN = rampa("b0ecff 70d0ff 3caaf8 2486dc 1c66b4 1a4a88")
GLEBIA = rampa("88d4ff 50b4f8 2a90e8 1c70c8 18549c 183c74")
ZLOTO2 = rampa("fff09a ffe058 ffc42c f09c18 c07418 844a18")
BAZALT = rampa("8c869c 6e687e 524c62 3c364a 2a2536 1c1826")
RDZA = rampa("eab48c d09468 b0744c 8c5838 6a402c 4a2c24")
AMETYST = rampa("f8dcff dc9cff b864f8 9444e0 6e2eb4 4a1e80")
STACJA = rampa("ffffff fcfcff ecedf8 c8cae0 9c9ec0 6e7098")
BLACHA = rampa("b4b8d0 989cb8 7a7e9c 5e6280 464a66 32344c")
OGNIWO = rampa("7cb4ff 4c8cf8 2c68e0 204eb8 1c3c90 182c68")
GALAKTYKA = rampa("b880ff 9654f4 7436d8 5824b4 40188c 2a1062")
JOWISZ = rampa("ffe07c ffbe48 fc942c ec6c3c c84858 8c3058")
LAWA, LAWA2, BLEKITNY = "FF6A08", "FFB020", "3CE4FF"


class ObokRamy(dict):
    """kostki jednej kości widziane razem z drugą: ścianka przyklejona do sąsiada jest zakryta, więc się nie rysuje"""
    def __contains__(self, p):
        return dict.__contains__(self, p) or dict.__contains__(self.obok, p)


class BramkaS(Bramka):
    """bramka ze świecącymi częściami (bramka10–bramka15)"""
    def __init__(self, nitka):
        super().__init__(nitka)
        self.kosc("Swiatlo", neon=True)

    def czworokaty(self, k):
        if k == "Siatka":
            return super().czworokaty(k)
        stare, p = self.pola[k], ObokRamy(self.pola[k])
        p.obok = self.pola["Swiatlo" if k == "Rama" else "Rama"]
        self.pola[k] = p
        w = super().czworokaty(k)
        self.pola[k] = stare
        return w

    def zapisz(self, id_):
        self.rowne(-24, 24, 0, 31, -12, 4)  # tył ramy i schodki
        for p in self.pola["Swiatlo"]:  # tam, gdzie świeci, nie ma ramy
            self.pola["Rama"].pop(p, None)
        if not self.pola["Swiatlo"]:
            self.kosci = [q for q in self.kosci if q[0] != "Swiatlo"]
        self.model("Bramki/" + id_)
        return self

    def rowne(self, x0, x1, y0, y1, z0, z1):
        """boki ozdoby bez jaśniejszych i ciemniejszych brzegów: czytelniejszy rysunek i o jedną trzecią mniej trójkątów"""
        for p, b in self.pola["Rama"].items():
            if x0 <= p[0] < x1 and y0 <= p[1] < y1 and z0 <= p[2] < z1:
                for d in KIER[:4]:
                    self.sciany["Rama"].setdefault((p, d), b)
        return self

    def zyla(self, u, v, wiersze, klucz, lustro=False):
        """świecący rysunek wpuszczony w to, co w danym miejscu ramy jest najbliżej gracza"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    for x in (u + c, -u - c - 1) if lustro else (u + c,):
                        z = [p[2] for p in self.pola["Rama"] if p[0] == x and p[1] == v - r]
                        if z:
                            self.pudlo("Swiatlo", klucz[zn], x, x + 1, v - r, v - r + 1, max(z), max(z) + 1)
        return self

    def rzezba(self, u, v, wiersze, klucz, z0, z1, lustro=False):
        """rysunek z kostek o grubości od z0 do z1, tak jak widzi go gracz od przodu; u: lewa kolumna, v: górny wiersz; barwa "RRGGBB" świeci; lustro: drugi taki sam po przeciwnej stronie osi"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    b = klucz[zn]
                    for x in (u + c, -u - c - 1) if lustro else (u + c,):
                        self.pudlo("Swiatlo" if isinstance(b, str) else "Rama", b, x, x + 1, v - r, v - r + 1, z0, z1)
        for a in (u, -u - len(wiersze[0])) if lustro else (u,):
            self.rowne(a, a + len(wiersze[0]), v - len(wiersze) + 1, v + 1, z0, z1)
        return self

    def krysztal(self, x, y, z, w, h, sx=0, r=AMETYST):
        """graniasty słup z ostrym końcem; w kostek szeroki, h wysoki, u góry przesunięty o sx; lewa połowa jasna, prawa ciemna"""
        for i in range(h):
            o = max(0, i - (h - w) + 1) // 2
            a = x + int(round(sx * (i // 3) / max(1, (h - 1) // 3))) + o
            for u in range(a, a + w - 2 * o):
                t = 1 if u < a + w / 2 - o else 2.8
                self.r((r, t - (1 if o else 0)), u, u + 1, y + i, y + i + 1, z + o, z + w - o)
        self.rowne(x - 9, x + w + 9, y, y + h, z, z + w)
        return self


def bramka10():  # muszla między koralami
    m = BramkaS((LINA, 2.4)).rama(KORAL, MANDARYNKA, MANDARYNKA, PLAZA, stopa=PLAZA)
    m.dwa(MANDARYNKA, 16, 23, 22, 25, 4, 11).dwa(MANDARYNKA, 15, 24, 25, 31, 3, 12).maluj("Rama", (MANDARYNKA, 1.5), lambda x, y, z: 17 <= abs(x) < 22 and 15 < y < 22 and z > 5)
    w = {"w": (MUSZLA, 1.6), "l": (MUSZLA, 3.6)}
    m.rzezba(-10, 44, [".......wwwwww.......", "....wwlwwwwwwlww....", "..wwwwlwwwwwwlwwww..", ".wlwwwlwwwwwwlwwwlw.", ".wwlwwwlwwwwlwwwlww.", "wwwwlwwlwwwwlwwlwwww", "lwwwlwwlwwwwlwwlwwwl", ".lwwwlwwlwwlwwlwwwl.", "..lwwwlwlwwlwlwwwl..", "...lwwwlwwwwlwwwl...", "....lwwwwwwwwwwl....", "......wwwwwwww......", "....wwwwwwwwwwww....", "....wwwwwwwwwwww...."], w, 5, 10)
    r = (RAFA, 1.5)
    k = {"r": r}
    m.rzezba(-26, 43, ["....rrr....", "....rrr....", "....rrr..rr", "rr..rrr..rr", "rr..rrr..rr", "rr..rrrrrrr", "rrrrrrrrrr.", ".rrrrrr....", "....rrr....", "....rrr....", "....rrr....", "....rrr....", "....rrr...."], k, 6, 9, lustro=True)
    m.rzezba(-26, 17, ["....rr....", "....rr..rr", "rr..rr..rr", "rr..rrrrrr", "rr..rrrrr.", "rrrrrr....", ".rrrrr....", "....rr....", "....rr....", "....rr....", "....rr....", "....rr...."], k, 10, 12, lustro=True)
    return m.siatka().zapisz("bramka10")


def bramka11():  # trójząb między falami
    m = BramkaS((SNIEG, 2.4)).rama(GLEBIA, OCEAN, (OCEAN, 1.4), (OCEAN, 2), stopa=(OCEAN, 1))
    m.dwa((OCEAN, 1), 15, 24, 24, 31, 3, 12)
    m.maluj("Rama", (SNIEG, 1.5), lambda x, y, z: 17 <= abs(x) < 22 and 13 < y < 17 and z > 5)
    m.maluj("Rama", (OCEAN, 1), lambda x, y, z: 17 <= abs(x) < 22 and 12 < y < 13 and z > 5)
    m.rzezba(-7, 49, ["......zz......", ".....zzzz.....", "zz...zzzz...zz", "zzz..zzzz..zzz", "zz....zz....zz", "zz....zz....zz", "zz....zz....zz", "zz....zz....zz", "zzz...zz...zzz", ".zzzzzzzzzzzz.", "..zzzzzzzzzz..", "......zz......", "......zz......", "......zz......", ".....zzzz.....", ".....zzzz.....", "......zz......", "......zz......", "......zz......"], {"z": (ZLOTO2, 1.6)}, 7, 10)
    m.r((ZLOTO2, 2), -4, 4, 29, 33, 5, 12)
    k = {"w": (SNIEG, 1.5), "b": (GLEBIA, 1.5)}
    m.rzezba(-26, 42, ["....wwwwww......", "..wwwwwwwwww....", ".wwwwwwwwwwww...", ".wwwwbbbbwwwww..", "wwwwbbbbb..wwww.", "wwwbbbbb....www.", "wwwbbbb..ww.www.", "wwbbbbb..wwwwww.", "wwbbbbbb..wwww..", ".wbbbbbbb.......", ".bbbbbbbbbb.....", "..bbbbbbbbbbb..."], k, 5, 10, lustro=True)
    return m.siatka().zapisz("bramka11")


def bramka12():  # skały z żyłami lawy, środkiem spływa lawa
    m = BramkaS((RDZA, 1.6)).rama(BAZALT, BAZALT, BAZALT, (BAZALT, 3), stopa=(BAZALT, 1.4))
    m.dwa((BAZALT, 1.4), 15, 24, 23, 31, 3, 12)
    for x0, x1, y1, z0, z1, t in ((-22, -16, 35, 4, 10, 1.4), (-14, -8, 34, 4, 10, 2), (-7, 3, 43, 3, 11, 1.4), (3, 11, 36, 4, 11, 2), (11, 16, 37, 4, 10, 1.4), (17, 23, 34, 5, 10, 2)):
        m.r((BAZALT, t), x0, x1, 30, y1, z0, z1)
    l = {"o": LAWA, "y": LAWA2}
    for x0, x1, y, z0, z1 in ((-3, 1, 42, 4, 10), (-20, -17, 34, 5, 9), (18, 21, 33, 6, 9), (-13, -9, 33, 5, 9), (4, 9, 35, 5, 10)):  # w skałach stoi lawa
        m.pudlo("Swiatlo", LAWA2 if y > 40 else LAWA, x0, x1, y, y + 1, z0, z1)
    m.zyla(-16, 42, [
        "..............yyyy..............", "..............oyyo..............", "...............yyo..............", "...............oyo..............", "..............oyy...............", "..............oyo...............", "..............oyyo.........oo...",
        "..oo...........oyyo........ooo..", "..ooo..........oyyo..........oo.", "...ooo.........oyyo.........ooo.", ".....oo.......ooyyo........oo...", ".....ooo......oyyyoo.....ooo....", "......oooo..oooyyyooo..oooo.....", "........ooooooyyyyyoooooo.......", ".........ooooyyyyyyyoooo........", "............ooyyyyyoo...........", "..............ooooo............."], l)
    m.zyla(-22, 21, ["...oo", "...oo", "..oo.", ".ooo.", "ooo..", "oo...", "ooo..", ".ooo.", "...oo", "...oo", "..ooo", "..oo.", "...oo", "...oo", "..ooo", "..oo."], l, lustro=True)
    for s in (-1, 1):  # żyły na schodkach z boku
        x = 20 if s > 0 else -21
        for y0, y1, z0, z1 in ((3, 5, -8, -5), (4, 9, -5, -3), (8, 10, -3, 2), (9, 14, 1, 3), (13, 15, 3, 5)):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    if (x, y, z) in m.pola["Rama"]:
                        m.pudlo("Swiatlo", LAWA, x, x + 1, y, y + 1, z, z + 1)
    return m.siatka().zapisz("bramka12")


def bramka13():  # ametysty, złote łańcuchy, świecące słupy
    m = BramkaS((NITKA, 1)).rama(AMETYST, BAZALT, (AMETYST, 2.6), (BAZALT, 3), stopa=(BAZALT, 1.6))
    m.dwa((BAZALT, 1.6), 15, 24, 23, 31, 3, 12).dwa((BAZALT, 2.4), 16, 23, 20, 23, 4, 11).dwa((BAZALT, 2.4), 16, 23, 5, 7, 4, 11)
    m.dwa((BAZALT, 1.4), 16, 22, 31, 33, 5, 10)
    m.pudlo("Swiatlo", "C264FF", 17, 22, 7, 20, 5, 11).pudlo("Swiatlo", "C264FF", -22, -17, 7, 20, 5, 11)
    m.pudlo("Swiatlo", "F0C0FF", 18, 19, 8, 19, 10, 11).pudlo("Swiatlo", "F0C0FF", -21, -20, 8, 19, 10, 11)
    m.krysztal(-4, 30, 4, 8, 20)
    m.krysztal(-10, 30, 5, 6, 14, -3).krysztal(5, 30, 5, 6, 11, 2)
    m.rzezba(-24, 30, ["zz.............zz", "zzz...........zzz", ".zzz.........zzz.", ".z.zzz.....zzz.z.", ".zzz.zzzzzzz.zzz.", "...zzz.zzz.zzz...", ".....zzz.zzz....."], {"z": (ZLOTO2, 1.4)}, 11, 13, lustro=True)
    return m.siatka().zapisz("bramka13")


def bramka14():  # stacja kosmiczna: panele słoneczne i świecące okna
    m = BramkaS((NITKA, 1)).rama(BLACHA, STACJA, STACJA, (STACJA, 3), stopa=STACJA)
    m.dwa(STACJA, 15, 24, 22, 31, 3, 12).dwa((BLACHA, 1), 16, 23, 5, 6, 4, 11)
    m.r(STACJA, -14, 14, 30, 33, 4, 12).r(STACJA, -11, 11, 33, 36, 4, 12).r((STACJA, 1.5), -7, 7, 36, 38, 5, 11)
    m.rzezba(-8, 34, [".cccccccccccccc.", "cccccccccccccccc", "cccccccccccccccc", ".cccccccccccccc."], {"c": BLEKITNY}, 11, 13)
    m.rzezba(-22, 19, ["..c..", "..c..", ".ccc.", ".ccc.", ".ccc.", ".ccc.", "..c..", "..c.."], {"c": BLEKITNY}, 9, 11, lustro=True)
    m.dwa((BLACHA, 1.5), 16, 20, 31, 37, 6, 9).dwa(STACJA, 15, 21, 31, 32, 5, 10)
    for i in range(12):  # panel pochylony do tyłu
        z = 9 - i // 3
        for s in (-1, 1):
            a = s * 18 - 8
            ramka = i in (0, 11)
            m.r(STACJA, a, a + 16, 36 + i, 37 + i, z, z + 2)
            if not ramka:
                m.r((OGNIWO, 1 if i in (4, 7) else 2), a + 1, a + 15, 36 + i, 37 + i, z + 1, z + 2)
                m.r((OGNIWO, 1), a + 5, a + 6, 36 + i, 37 + i, z + 1, z + 2).r((OGNIWO, 1), a + 10, a + 11, 36 + i, 37 + i, z + 1, z + 2)
    return m.siatka().zapisz("bramka14")


def bramka15():  # planeta z pierścieniem, gwiazdy
    m = BramkaS((NITKA, 1)).rama(GALAKTYKA, GALAKTYKA, (GALAKTYKA, 1.5), (GALAKTYKA, 2.5), stopa=ZLOTO2)
    m.dwa((GALAKTYKA, 1.5), 15, 24, 22, 31, 3, 12)
    m.dwa((GALAKTYKA, 1), 16, 22, 31, 33, 5, 10)
    k = {"z": (ZLOTO2, 1), "c": BLEKITNY, "g": "FFC83C"}
    m.rzezba(-23, 30, ["...z...", "...z...", ".zzzzz.", "...z...", "...z..."], k, 12, 13, lustro=True)
    m.zyla(-22, 19, ["...cc", "...cc", ".....", ".g...", "ggg..", ".g...", ".....", "...cc", "...cc"], k, lustro=True)
    m.zyla(-13, 29, ["cc...........", "cc...........", "......cc.....", "......cc....."], k, lustro=True)
    m.rowne(-15, 15, 25, 30, 4, 12)

    def planeta(x, y, z):  # z podwójnych kostek
        x, y, z = [2 * math.floor(q / 2) + 1 for q in (x, y - 40, z - 7)]
        if x * x + y * y + z * z > 88:
            return None
        return (JOWISZ, 1 if y > 3 else 2 if y > -1 else 3.2)
    m.bryla("Rama", planeta, -10, 10, 30, 50, -3, 17)

    def krag(x, y, z):
        a, z = 2 * math.floor(x / 2) + 1, 2 * math.floor((z - 7) / 2) + 1
        return (ZLOTO2, 1.2) if 11.5 < math.hypot(a, z * 1.5) < 16.2 and 0 <= y - 39 - math.floor(x / 4) < 2 else None
    m.bryla("Rama", krag, -18, 18, 32, 48, -8, 22).rowne(-18, 18, 32, 50, -8, 22)
    return m.siatka().zapisz("bramka15")


IGLO = rampa("ffffff eaf7ff c6e6fd 98c8f2 6ca0dc 4a78b8")
SOPEL = rampa("e8fcff a8f0ff 5cd4fa 34a8ec 2478cc 1c4e9c")
WRZOS = rampa("fce8ff f0b4ff d880fc ac58ec 7c3cc4 502488")
AUTOMAT = rampa("b480ff 9450f0 7434dc 5a26b4 421c88 2c125c")
PULPIT = rampa("6c6488 544c70 403a58 322c48 262138 1a1628")
CZERWIEN = rampa("ff9c94 ff5c58 f02c3c c81c38 941834 5c1428")
STAL = rampa("ffffff eef1fb d3d9ec aab2cf 7d86ab 565e84")
MARMUR = rampa("ffffff fdfcff efedf6 cfcce0 a5a1c0 7a769c")
CHMURA = rampa("ffffff ffffff f4faff d2e8fc a4c8f0 789cd4")
WODA = rampa("e4f6ff bce4fe 90ccfa 68aeec 4a8ad0 3464a4")
HOLO, HOLOROZ = "2CE4FF", "FF50D0"


def jeden(barwa):
    """rampa z jednej barwy: płaski kolor, który nadal bierze ton wierzchu i spodu"""
    return rampa(" ".join([barwa] * 6))


class BramkaG(BramkaS):
    """bramka16–bramka21"""
    def sciany_boczne(self, barwa, z1=5):
        """pełne boki ze schodkami zamiast siatki (jak karton w bramka02)"""
        for i, z in enumerate(TYL):
            self.dwa(barwa, 17, 21, 5 * i, 5 * i + 5 + 2 * (i == 4), z, z1)
        return self

    def pietro(self, barwa, hx, y0, y1, z0, z1, c):
        """piętro kopuły: prostokąt z rogami ściętymi o c schodków po dwie kostki"""
        return self.bryla("Rama", lambda x, y, z: barwa if (hx - abs(x)) // 2 + min(z - z0, z1 - z) // 2 >= c else None, -hx, hx, y0, y1, z0, z1)

    def klebek(self, barwa, kule, x0, x1, y0, y1, z0, z1, kratka=2):
        """chmura albo kula z podwójnych kostek; kule: (x, y, z, promień)"""
        def f(x, y, z):
            x, y, z = [kratka * (math.floor(q / kratka) + .5) for q in (x, y, z)]
            if any((x - a) ** 2 + (y - b) ** 2 + (z - c) ** 2 <= r * r for a, b, c, r in kule):
                return barwa(x, y, z) if callable(barwa) else barwa
        return self.bryla("Rama", f, x0, x1, y0, y1, z0, z1)

    def obloki(self, r, kola, dno, jasno):
        """chmura z walców ułożonych jeden przed drugim: (x, y, promień, z od, z do, ton); poniżej jasno cień; schodki po dwie kostki, dół prosty"""
        for a, b, q, z0, z1, ton in kola:
            for x in range(-34, 34, 2):
                for y in range(dno, 56, 2):
                    if (x + 1 - a) ** 2 + max(0, y + 1 - b) ** 2 <= q * q:
                        self.r((r, ton if y >= jasno else max(ton, 2.8)), x, x + 2, y, y + 2, z0, z1)
                        self.rowne(x, x + 2, y, y + 2, z0, z1)
        return self

    def kolumna(self, barwa, y0, y1):
        """żłobkowany trzon: jasne i ciemne pasy idące w górę"""
        self.dwa(barwa, 17, 22, y0, y1, 5, 10)
        r, t = barwa
        for (x, y, z) in list(self.pola["Rama"]):
            if y0 <= y < y1 and (17 <= x < 22 or -22 <= x < -17) and 5 <= z < 10:
                for d in ((0, 0, 1), (1 if x > 0 else -1, 0, 0)):  # z przodu i z zewnątrz
                    q = (x - 17 if x > 0 else x + 22) if d[2] else z - 5
                    self.sciany["Rama"][(x, y, z), d] = (r, t + (1.4 if q % 2 else 0))
        return self


def bramka16():  # iglo: kopuła z lodowych klocków, śnieżny okap i pompon
    m = BramkaG((STAL, 2)).rama((IGLO, 2), (IGLO, 2.4), (IGLO, 2), (IGLO, 2.4))
    m.sciany_boczne((IGLO, 2))
    for hx, y0, y1, z0, z1, c, spoiny in ((23, 30, 35, -7, 10, 1, (-12, 0, 12)), (22, 35, 39, -7, 10, 2, (-15, -5, 5, 15)), (19, 39, 43, -5, 9, 2, (-10, 0, 10)), (14, 43, 46, -3, 8, 3, (-5, 5))):
        t = 2 if y0 == 30 else 1.4 if y0 < 40 else .8
        m.pietro((IGLO, t), hx, y0, y1, z0, z1, c).rowne(-hx, hx, y0, y1, z0, z1)
        for p in list(m.pola["Rama"]):
            if y0 <= p[1] < y1:
                for d in KIER[:2]:
                    if p[1] == y0 or p[0] in spoiny:
                        m.sciany["Rama"][p, d] = (IGLO, 3)
    m.r((SNIEG, 1.4), -4, 4, 46, 51, 0, 6).r((SNIEG, 1.4), -3, 3, 46, 52, -1, 7).r((SNIEG, 1.4), -5, 5, 47, 50, 1, 5).rowne(-5, 5, 46, 52, -1, 7)
    for y in (6, 13, 20):  # spoiny na słupach i bokach
        m.maluj("Rama", (IGLO, 3), lambda x, q, z: int(q) == y and abs(x) > 16)
    k = {"w": (SNIEG, 1.4), "s": (SNIEG, 2.6)}
    m.rzezba(-24, 32, ["...wwwwwwww.....wwwwww..", ".wwwwwwwwwwwwwwwwwwwwww.", "wwwwwwwwwwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwwwwwwwwwws", "swwwwwss.wwwwwwwwwwwwws.", ".sssss....sswwwsssssss..", "............sss........."], k, 10, 13, lustro=True)
    m.dwa((SNIEG, 1.4), 15, 24, 0, 3, 3, 13).dwa((SNIEG, 1.4), 16, 23, 3, 5, 4, 12).dwa((SNIEG, 1.4), 20, 23, 0, 3, -12, 3).dwa((SNIEG, 1.4), 20, 23, 3, 5, -10, -4)
    return m.siatka(strony=()).zapisz("bramka16")


def bramka17():  # zorza zawieszona na kryształach
    m = BramkaG((STAL, 2)).rama((SOPEL, 2), (SOPEL, 3.4), (SOPEL, 2.6), (SOPEL, 3))
    for p in list(m.pola["Rama"]):  # słupy od błękitu do różu, każdy z jasną i ciemną połową
        x, y, z = p
        if (17 <= x < 22 or -22 <= x < -17) and 5 <= y < 25 and z >= 5:
            r = (SOPEL, SOPEL, SOPEL, WRZOS)[(y - 5) // 5] if x < 0 else (WRZOS, WRZOS, SOPEL, SOPEL)[(y - 5) // 5]
            for d in KIER[:4]:
                m.sciany["Rama"][p, d] = (r, 1 if (x % 5 if x < 0 else x - 17) < 2 else 2.4)
    m.krysztal(-28, 0, 3, 6, 15, 1, SOPEL).krysztal(22, 0, 3, 6, 17, 0, WRZOS)
    m.krysztal(-25, 27, 3, 8, 15, -1, WRZOS).krysztal(-15, 30, 3, 8, 16, -2, SOPEL).krysztal(-4, 30, 2, 8, 22, 0, SOPEL).krysztal(9, 30, 3, 6, 15, 3, WRZOS)
    b = {"p": jeden("FF78E0"), "f": jeden("C07CFF"), "n": jeden("4CE8D0"), "g": "3CF078"}
    for a in range(-24, 24, 3):  # wstęga: fala ze schodków
        h = 29 + int(round(2.6 * math.sin((a + 24) / 48 * 4 * math.pi - 1.2)))
        for i, (zn, n) in enumerate((("p", 2), ("f", 2), ("n", 2), ("g", 1))):
            y = h + 3 - 2 * i - (i == 3) * -1
            m.pudlo("Swiatlo" if zn == "g" else "Rama", b[zn], a, a + 3, y - n + 1, y + 1, 10, 13)
    m.rowne(-24, 24, 20, 36, 10, 13)
    return m.siatka().zapisz("bramka17")


def bramka18():  # automat do gier: pulpit z drążkiem i guzikami
    m = BramkaG((STAL, 2)).rama((AUTOMAT, 2), (AUTOMAT, 2), (AUTOMAT, 2), (AUTOMAT, 3))
    m.sciany_boczne((AUTOMAT, 2)).dwa((AUTOMAT, 1.6), 17, 23, 0, 6, -11, 5)
    m.dwa((ZLOTO2, 1.6), 15, 24, 23, 30, 3, 12).dwa((ZLOTO2, 1.6), 15, 24, 0, 6, 4, 12)
    for i in range(9):  # pochyły pulpit
        z = 13 - 2 * i
        m.r((AUTOMAT, 1.4), -24, 24, 30 + i, 31 + i, -8, z)
        if 0 < i < 8:
            m.r((PULPIT, 1.6), -20, 20, 30 + i, 31 + i, z - 3, z)
    m.rowne(-24, 24, 30, 39, -8, 13)
    for x, r in ((-2, ZLOTO2), (6, CYJAN), (14, MAGENTA)):  # guziki
        m.r((r, 1.4), x, x + 6, 32, 38, 2, 6).r((r, 1.4), x + 1, x + 5, 32, 38, 1, 7).rowne(x, x + 6, 32, 38, 1, 7)
    m.r((STAL, 2.4), -15, -7, 34, 37, 3, 7).r((STAL, 2.4), -14, -8, 34, 37, 2, 8).r((STAL, 2.4), -13, -9, 34, 37, 1, 9)  # drążek
    m.r((STAL, 1.4), -12, -10, 37, 45, 4, 6)
    m.klebek(lambda x, y, z: (CZERWIEN, .4 if x < -12 and y > 48 else 1.8), ((-11, 47, 5, 4.6),), -17, -5, 42, 54, 0, 10)
    k = {"z": (ZLOTO2, 1.6), "o": (MANDARYNKA, 2.4)}
    for s in (-1, 1):  # krzyżak na boku
        a, b = (21, 22) if s > 0 else (-22, -21)
        m.r(k["z"], a, b, 13, 16, -5, 4).r(k["z"], a, b, 10, 19, -2, 1).r(k["o"], a, b, 13, 16, -2, 1)
    m.rowne(-22, 22, 10, 19, -5, 4)
    return m.siatka(strony=()).zapisz("bramka18")


def bramka19():  # hologram łapki w pierścieniu nad świecącymi rurami
    m = BramkaG((STAL, 2)).rama((PULPIT, 2), (PULPIT, 2), (jeden("3CC8F4"), 2), (jeden("3CC8F4"), 2))
    roz, nieb, lila = jeden("F868DC"), jeden("48D4FA"), jeden("A890FF")
    m.maluj("Rama", lambda x, y, z: (nieb, lila, roz, roz, roz, lila, nieb)[min(6, int((y - 6) // 2.8))], lambda x, y, z: 17 <= abs(x) < 22 and 5 <= y < 25 and z > 5)
    m.maluj("Rama", lambda x, y, z: (roz, lila, nieb, nieb, lila)[int((x + 15) // 6)], lambda x, y, z: abs(x) < 15 and y > 25 and z > 4)
    m.rowne(-22, 22, 5, 30, 4, 12)
    for a, b in ((17, 22), (-22, -17)):  # jasny rdzeń rur
        m.pudlo("Swiatlo", "F4FCFF", a + 2, a + 3, 6, 24, 9, 11)
    m.pudlo("Swiatlo", "F4FCFF", -15, 15, 27, 28, 10, 12)
    for y in (0, 24):  # kostki w narożach: świecący brzeg, ciemne szkło
        m.dwa((PULPIT, 1), 15, 24, y, y + 7, 3, 12)
        for (x, q, z) in [p for p in m.pola["Rama"] if (15 <= p[0] < 24 or -24 <= p[0] < -15) and y <= p[1] < y + 7 and 3 <= p[2] < 12]:
            u = x - 15 if x > 0 else -x - 16
            for d in KIER:
                a, b, na, nb = (u, q - y, 8, 6) if d[2] else (z - 3, q - y, 8, 6) if d[0] else (u, z - 3, 8, 8)
                if a in (0, na) or b in (0, nb):
                    m.sciany["Rama"][(x, q, z), d] = nieb if y else roz if x < 0 else nieb
                else:
                    m.sciany["Rama"][(x, q, z), d] = (AUTOMAT, 3) if y else (jeden("2468B8"), 2)
    k = {"c": HOLO, "p": jeden(HOLOROZ)}
    m.rzezba(-12, 51, ["......cccc..", ".....cc..cc.", ".....c.pp.cc", "..cccc.pp...", ".cc....pp...", "cc.pp.......", "c.ppp.......", "c.ppp....ppp", "c..p...ppppp", "cc....pppppp", ".ccc..pppppp", "...c..pppppp", "...c..pppppp", "...c........", "...cc.......", "....cccccccc"], k, 6, 8, lustro=True)

    def krag(x, y, z):
        a, z = 2 * math.floor(x / 2) + 1, 2 * math.floor((z - 7) / 2) + 1
        return HOLO if 17.6 < math.hypot(a, z * 2.1) < 21.6 else None
    m.bryla("Swiatlo", krag, -23, 23, 39, 40, -6, 20)
    return m.siatka().zapisz("bramka19")


def slimak(m, r, u, v, z0, z1, wiersze):
    return m.rzezba(u, v, wiersze, {"w": (r, 1.4), "d": (r, 3.4)}, z0, z1, lustro=True)


def bramka20():  # świątynia: jońskie kolumny i złoty fronton
    m = BramkaG((STAL, 2)).rama((MARMUR, 1.6), (MARMUR, 2), (MARMUR, 2), (MARMUR, 2.4), stopa=(ZLOTO2, 1.6))
    m.dwa((ZLOTO2, 1.6), 15, 24, 0, 4, 3, 12).dwa((MARMUR, 1.4), 16, 23, 4, 7, 4, 11).kolumna((MARMUR, 1.2), 7, 25)
    m.dwa((MARMUR, 1.6), 15, 24, 25, 31, 3, 10)
    slimak(m, MARMUR, -26, 31, 10, 12, ["wwwwwwwwwwwww", "wddddwwwddddw", "wdwwdwwwdwwdw", "wdwddwwwddwdw", "wdwwwwwwwwwdw", "wdddw...wdddw", "wwwww...wwwww"])
    m.r((MARMUR, 2), -15, 15, 30, 31, 4, 11).r((MARMUR, 1.2), -25, 25, 31, 33, 1, 11)
    for i in range(7):  # fronton: rząd to dwie kostki w górę i cztery w bok
        h, y = 25 - 4 * i, 33 + 2 * i
        m.r((MARMUR, 3.2), -h, h, y, y + 2, 2, 9)
        for a, b in ((h - 4, h + 1), (-h - 1, 4 - h)) if h > 4 else ((-h - 1, h + 1),):
            m.r((ZLOTO2, 1.5), a, b, y, y + 2, 9, 13)
        for a, b in ((h - 3, h + 1), (-h - 1, 3 - h)) if h > 3 else ((-h - 1, h + 1),):
            m.r((MARMUR, 1), a, b, y + 2, y + 3, 1, 13)
    m.rowne(-27, 27, 33, 50, 1, 13)
    m.rzezba(-16, 36, ["......z..z.", "..z..zz.zz.", ".zz.zz.zz..", "zzzzzzzzzzz"], {"z": (ZLOTO2, 2.2)}, 9, 11, lustro=True)
    return m.siatka().zapisz("bramka20")


def bramka21():  # piorun w chmurze na złotych kolumnach
    m = BramkaG((STAL, 2)).rama((ZLOTO2, 1.6), (ZLOTO2, 1.8), (MARMUR, 2), (MARMUR, 2.4))
    m.dwa((ZLOTO2, 1.4), 15, 24, 0, 5, 3, 12).kolumna((ZLOTO2, 1.2), 5, 22).dwa((ZLOTO2, 1.4), 16, 23, 21, 25, 4, 11).dwa((ZLOTO2, 1.4), 14, 25, 25, 30, 3, 12)
    m.obloki(CHMURA, ((-22, 34, 6.5, -3, 9, 1), (22, 34, 6.5, -3, 9, 1), (-15, 39, 7.6, -3, 11, 2.3), (15, 39, 7.6, -3, 11, 2.3), (0, 42, 11, -3, 13, 1)), 30, 36)
    slimak(m, ZLOTO2, -24, 39, 11, 14, ["..wwwww...", ".wwwwwww..", "wwwddwwww.", "wwdwwdwww.", "wwdwddwww.", "wwdwwwwww.", "wwwdddww..", ".wwwwwwwww", "..wwwwwwww"])
    k = {"b": "FFCC28"}
    m.rzezba(-6, 54, [".....bbbbbbb", ".....bbbbbb.", "....bbbbbb..", "....bbbbbb..", "...bbbbbb...", "...bbbbbb...", "..bbbbbbbbbb", "..bbbbbbbbb.", ".bbbbbbbbb..", "......bbb...", ".....bbbb...", ".....bbb....", "....bbb.....", "....bbb.....", "....bb......", "...bb.......", "...bb.......", "...b........"], k, 15, 18)
    m.obloki(CHMURA, ((-23, 5, 5, 5, 13, 1), (-25, 11, 3.7, 0, 6, 2), (23, 5, 5, 5, 13, 1), (25, 11, 3.7, 0, 6, 2)), 0, 4)
    zawijas = [".dddd.", "d....d", "d.dd.d", "d.d..d", "d..ddd", ".d...."]
    m.przod(-26, 8, zawijas, {"d": (WODA, 2.4)}).przod(20, 8, [w[::-1] for w in zawijas], {"d": (WODA, 2.4)})
    return m.siatka().zapisz("bramka21")


NAGROBEK = rampa("f4f0fc dcd6ec bab2d0 948cae 6e668a 4c4668")
SLUZ = rampa("f0ff9c d0f83c a8e020 80b81c 5c8820 40601c")
LIMONKA = rampa("ecffb0 d4f47c b8de58 90b43e 688830 486024")
DYNIA = rampa("ffb44c ff942c fc7614 dc5a10 ac4010 7c2c14")
MIAZSZ = rampa("8c3420 74241a 5c1a16 481212 340c0e 200808")
PNACZE = rampa("a8ec54 80d440 5cb834 40962c 2c7228 1c5024")
LAKA = rampa("f0647c d43c5c b42446 90183c 6c1236 480c2c")
DACHOWKA = rampa("a87c98 8a607c 6c4864 503450 38243c 261828")
KREM2 = rampa("fffdf4 fff4de f8e6c6 dcc29c b09676 806850")
LAMPION = rampa("ff9470 ff6448 f43c30 d02830 9c1c30 6c1428")
JADEIT = rampa("80f0bc 4cdca0 28bc86 189870 107458 0c5046")
GRZEBIEN = rampa("f4ffd0 dcf8a4 bce87c 8cc45c 649448 446834")
LAPKA = ["..d.d..", "d.d.d.d", "d.....d", "..ddd..", ".ddddd.", ".ddddd."]


class BramkaH(BramkaG):
    """bramka22–bramka25"""
    def czworokaty(self, k):  # spodu, który leży na ziemi, i spodu nitek nikt nie widzi
        return scal([s for s in super().czworokaty(k) if not (s[1][1] < 0 and (s[0][0][1] == 0 or k == "Siatka"))], () if k == "Siatka" else set(self.pola["Rama"]) | set(self.pola["Swiatlo"]))

    def gladko(self, barwa, *p):
        """pudło bez jaśniejszych i ciemniejszych brzegów"""
        return self.r(barwa, *p).rowne(*p)

    def dwag(self, barwa, x0, x1, *p):
        return self.gladko(barwa, x0, x1, *p).gladko(barwa, -x1, -x0, *p)

    def plecy(self, barwa, x0, x1, y0, y1):
        """tył i boki ozdoby w jednej barwie, rysunek zostaje z przodu"""
        for p in self.pola["Rama"]:
            if x0 <= p[0] < x1 and y0 <= p[1] < y1:
                for d in KIER:
                    if d[2] < 1:
                        self.sciany["Rama"][p, d] = barwa
        return self

    def waz(self, punkty, r, z0, z1, barwa, kratka=2, luski=0, brzuch=None, grzbiet=None):
        """gruba wstęga po łamanej (x, y): pnącze albo ciało smoka; barwa: (rampa, ton); brzuch i grzbiet: barwy brzegu po lewej i prawej stronie kierunku; luski: co ile kostek ciemniejszy pasek w poprzek"""
        for a in range(-40, 40, kratka):
            for b in range(0, 60, kratka):
                x, y, naj, s = a + kratka / 2, b + kratka / 2, None, 0
                for (ax, ay), (bx, by) in zip(punkty, punkty[1:]):
                    dx, dy = bx - ax, by - ay
                    dl = math.hypot(dx, dy)
                    q = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / dl / dl))
                    o = math.hypot(x - ax - q * dx, y - ay - q * dy)
                    if naj is None or o < naj[0]:
                        naj = (o, s + q * dl, (dx * (y - ay) - dy * (x - ax)) / dl)
                    s += dl
                if naj[0] <= r:
                    c = barwa
                    if brzuch and naj[2] > r - 2.4:
                        c = brzuch
                    elif grzbiet and naj[2] < 2.4 - r:
                        c = grzbiet
                    if luski and naj[1] % luski < kratka:
                        c = (c[0], c[1] + 1)
                    self.gladko(barwa, a, a + kratka, b, b + kratka, z0, z1)
                    for u in range(a, a + kratka):  # rysunek tylko z przodu
                        for v in range(b, b + kratka):
                            self.sciany["Rama"][(u, v, z1 - 1), (0, 0, 1)] = c
        return self


def bramka22():  # cmentarna brama: śpiący kamienny kot, nagrobki z łapką, szpice i szlam
    n = NAGROBEK
    m = BramkaH((LIMONKA, 1.4)).rama((n, 2), (n, 1.6), (n, 2.6), (n, 3))
    m.rowne(-23, 23, 0, 31, 4, 12)
    m.spoiny((n, 3.6), (11, 18), 17, 22, 5, 10)
    m.dwag((n, 1.4), 15, 24, 23, 30, 3, 12).dwag((n, .8), 16, 23, 30, 31, 4, 11)
    for x0, x1, y0, y1 in ((18, 21, 31, 34), (16, 23, 34, 37), (17, 22, 37, 39), (18, 21, 39, 41), (19, 20, 41, 43)):  # szpice na słupach
        g = (x1 - x0) // 2
        m.dwag((n, 1.4), x0, x1, y0, y1, 7 - g, 8 + g)
    for x, y in ((9, 42), (13, 38)):  # płotek
        m.dwag((n, 2.4), x, x + 2, 30, y, 7, 9).dwag((n, 1.4), x - 1, x + 3, y, y + 2, 6, 10).dwag((n, 1), x, x + 2, y + 2, y + 4, 7, 9)
    m.dwag((n, 2.8), 8, 18, 33, 34, 7, 8).dwag((n, 2.8), 8, 15, 36, 37, 7, 8)
    m.przod(-22, 16, ["..d..", ".dd..", ".d..."], {"d": (n, 4.4)}).przod(17, 9, ["...d", "..dd", ".dd."], {"d": (n, 4.4)}).przod(6, 29, ["..d.", ".dd.", ".d..", "dd.."], {"d": (n, 4)}).przod(-13, 27, ["d..", "dd.", ".d."], {"d": (n, 4)})
    k = {"w": (n, 1.2), "d": (n, 4.6), "s": (n, 2.4)}
    m.gladko((n, .8), -9, 9, 30, 34, 3, 13)
    m.rzezba(-8, 48, ["ww............ww", "wwww........wwww", "wwwwww....wwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wdwwwdwwwwdwwwdw", "wwdddwwwwwwdddww", "wwwwwwwwwwwwwwww", "wwwwwwwddwwwwwww", "wwwwwdwddwdwwwww", "wwwwwwdwwdwwwwww", ".wwwwwwwwwwwwww.", ".ssssssssssssss.", "..ssssssssssss.."], k, 5, 11)
    m.rzezba(15, 14, ["...wwwwww...", ".wwwwwwwwww.", ".wwwdwwdwww.", ".wdwdwwdwdw.", ".wdwwwwwwdw.", ".wwwwddwwww.", ".wwwddddwww.", ".wwwddddwww.", ".wwwwwwwwww.", ".ssssssssss.", "ssssssssssss", "ssssssssssss", "ssssssssssss"], k, 11, 15, lustro=True)
    m.dwag((n, 2.4), 15, 27, 2, 5, 15, 17)
    z = {"z": (SLUZ, 1.4), "c": (SLUZ, 2.6)}
    m.rzezba(-28, 4, ["zzzzz", "zzzzz", "zczzc", "z..z."], z, 16, 18).rzezba(22, 4, ["zzzzzz", "zzzzzz", "czzczz", ".z..z."], z, 16, 18)
    m.rzezba(-24, 19, ["zzzzz", "zzzz.", "zczz.", "c.z.."], z, 9, 11).rzezba(19, 24, ["zzzz", "zzzz", ".zcz", ".c.z"], z, 11, 13)
    m.rzezba(-7, 35, ["zzzzz", "zzcz.", ".z..."], z, 11, 13)
    return m.siatka().zapisz("bramka22")


def bramka23():  # uśmiechnięta dynia w koronie z pnączy
    d = DYNIA
    m = BramkaH((LIMONKA, 1.4)).rama((d, 2), (d, 2), (d, 3), (d, 3.4), stopa=(d, 1.4))
    m.rowne(-23, 23, 0, 31, 4, 12).spoiny((d, 3.2), (12, 19), 17, 22, 5, 10)
    m.dwag((d, 1.4), 15, 24, 0, 5, 3, 13).dwag((d, 1.4), 16, 24, 24, 31, 3, 12)
    for hx, y0, y1, z0, z1, c in ((10, 27, 29, 0, 14, 2), (13, 29, 32, -2, 15, 2), (14, 32, 41, -3, 16, 2), (13, 41, 44, -2, 15, 2), (10, 44, 46, 0, 14, 2)):
        def zebro(x, y, z, t=1.2 if y0 > 40 else 1.8 if y0 > 27 else 2.6, c=c, hx=hx, z0=z0, z1=z1):
            if (hx - abs(x)) // 2 + min(z - z0, z1 - z) // 2 < c:
                return None
            return (DYNIA, t + (1.5 if int(abs(x)) in (5, 10) else 0))
        m.bryla("Rama", zebro, -hx, hx, y0, y1, z0, z1).rowne(-hx, hx, y0, y1, z0, z1)
    k = {"y": "FFD21E", "o": "FF9C10", "k": (MIAZSZ, 2)}
    m.rzezba(-9, 41, ["..kkk........kkk..", ".kkkkk......kkkkk.", "kk...kk....kk...kk", "k.....k....k.....k"], k, 16, 17)
    m.rzezba(-7, 36, ["yy..........yy", "yyyyyyyyyyyyyy", ".yyyyyyyyyyyy.", "..yyyyyyyyyy..", "...oooooooo..."], k, 16, 17)
    p = {"barwa": (PNACZE, 1.8), "grzbiet": (PNACZE, .7)}
    m.gladko((PNACZE, 2), -2, 2, 46, 49, 5, 9).gladko((PNACZE, 1.4), -1, 3, 49, 52, 5, 9).gladko((PNACZE, .8), 1, 6, 52, 54, 5, 9)
    m.waz([(12, 37), (17, 37), (20, 34), (20, 29), (18, 25), (20, 20), (26, 17), (26, 13), (22, 9), (18, 7)], 2.05, 12, 15, **p)
    m.waz([(-12, 36), (-17, 35), (-18, 30), (-18, 26), (-24, 22), (-27, 18), (-25, 14), (-19, 12)], 2.05, 12, 15, barwa=(PNACZE, 1.8), brzuch=(PNACZE, .7))
    l = {"g": (PNACZE, 1), "c": (PNACZE, 2.8)}
    lisc = ["......gg", "...ggggg", ".ggggccg", "ggggcggg", "ggccgggg", "gcggggg.", "cggggg..", ".ggg...."]
    odb = [w[::-1] for w in lisc]
    m.rzezba(-30, 38, odb, l, 8, 11).rzezba(22, 38, lisc, l, 8, 11).rzezba(-22, 46, odb, l, 5, 8).rzezba(14, 47, lisc, l, 5, 8)
    m.rzezba(-31, 8, odb, l, 13, 16).rzezba(23, 9, lisc, l, 13, 16)
    for x, y in ((-30, 38), (22, 38), (-22, 46), (14, 47), (-31, 8), (24, 9)):
        m.plecy((PNACZE, 1.8), x, x + 8, y - 7, y + 1)
    return m.siatka().zapisz("bramka23")


def bramka24():  # brama z dachem o zadartych końcach i świecącymi lampionami
    m = BramkaH((KREM2, 1.4)).rama((LAKA, 2), (LAKA, 1.6), (LAKA, 2.6), (LAKA, 3), stopa=(ZLOTO2, 1.6))
    m.rowne(-23, 23, 0, 31, 4, 12)
    m.dwag((LAKA, 1.4), 23, 25, 25, 30, 4, 12)
    m.maluj("Rama", (LAKA, 2.8), lambda x, y, z: 25 < y < 26 and z > 4)
    m.rowne(-25, 25, 25, 30, 4, 12)
    m.dwag((LAKA, 2), 17, 22, 30, 36, 5, 10)
    for i in range(9):  # dachówki pod okapem
        x = -18 + 4 * i
        m.gladko((DACHOWKA, 1.6 if i % 2 else 2.4), x, x + 4, 30, 39 + (3 if 2 < i < 6 else 0), 5, 9)
    for x0, x1, y in ((0, 6, 42), (6, 11, 40), (11, 16, 38), (16, 24, 36)):  # kalenica i zadarte końce
        m.dwag((LAKA, 1.6), x0, x1, y, y + 5, 1, 13).dwag((LAKA, .6), x0, x1, y + 5, y + 6, 0, 14)
    m.dwag((LAKA, 1.6), 24, 28, 37, 44, 1, 13).dwag((LAKA, 1), 25, 32, 43, 48, 1, 13).dwag((LAKA, .4), 26, 31, 48, 49, 2, 12)
    z = {"z": (ZLOTO2, 1.4), "d": (ZLOTO2, 3.6)}
    m.rzezba(-6, 52, [".zzzzzzzzzz.", "zzzzzzzzzzzz", "zzzzdzzdzzzz", "zzdzdzzdzdzz", "zzdzzzzzzdzz", "zzzzzddzzzzz", "zzzzddddzzzz", "zzzzddddzzzz", "zzzzzzzzzzzz", ".zzzzzzzzzz.", "....zzzz....", "....zzzz...."], z, 11, 16)
    m.rzezba(14, 8, ["zzzzzzzzzzz", "zdddddddddz", "zdzzzzzzzdz", "zdzdddddzdz", "zdzdzzzdzdz", "zdzdzdddzdz", "zdzzzzzzzdz", "zzzzzzzzzzz", "zzzzzzzzzzz"], z, 3, 13, lustro=True)
    # lampiony pod końcami dachu
    for y0, y1, g, b in ((16, 18, 2, (ZLOTO2, 1.4)), (18, 20, 4, (LAMPION, 2.4)), (20, 23, 5, (LAMPION, 1.6)), (23, 27, 5, "FFB428"), (27, 30, 5, (LAMPION, 1.6)), (30, 32, 4, (LAMPION, 1)), (32, 34, 3, (ZLOTO2, 1.2))):
        for s in (-1, 1):
            for x0, x1, z0, z1 in ((-g, g, -g + 1, g - 1), (-g + 1, g - 1, -g, g)) if g > 3 else ((-g, g, -g, g),):
                q = (s * 28 + x0, s * 28 + x1, y0, y1, 7 + z0, 7 + z1)
                if isinstance(b, str):
                    m.pudlo("Swiatlo", b, *q)
                else:
                    m.gladko(b, *q)
    m.dwag((DACHOWKA, 3), 27, 29, 34, 43, 6, 8).dwag((LAMPION, 1.4), 27, 29, 13, 16, 6, 8).dwag((LAMPION, 1.8), 26, 30, 6, 13, 5, 9)
    for s in (-1, 1):  # żebra lampionów, prążki chwostów, złote okucia
        for a, b, c in list(m.pola["Rama"]):
            if abs(a + .5 - s * 28) < 5 and (18 <= b < 23 or 27 <= b < 32) and 1 < c < 13:
                for d, u in ((0, 0, 1), a - s * 28), ((0, 0, -1), a - s * 28), ((1, 0, 0), c - 7), ((-1, 0, 0), c - 7):
                    if u in (-3, 2):
                        m.sciany["Rama"][(a, b, c), d] = (LAMPION, 3.4)
        m.zyla(s * 28 - 5, 26, ["..o....o.."] * 4, {"o": "FF8C14"})
        m.obraz("Rama", "tyl", s * 28 - 2, 11, [".d.d"] * 5, {"d": (LAMPION, 3.4)})
    m.dwag((ZLOTO2, 1.6), 23, 26, 26, 29, 5, 11)
    m.dwag((ZLOTO2, 1.4), 16, 23, 9, 11, 4, 11)
    return m.siatka().zapisz("bramka24")


def bramka25():  # jadeitowy smok owinięty wokół ramy, z głową nad poprzeczką
    j = JADEIT
    m = BramkaH((GRZEBIEN, 1.6)).rama((KREM2, 1.8), (j, 2.4), (j, 2.8), (j, 3.2), stopa=(KREM2, 1.4))
    m.rowne(-23, 23, 0, 31, 4, 12)
    m.dwag((KREM2, 1.2), 16, 23, 29, 34, 4, 11)
    b = {"barwa": (j, 1.8), "luski": 8, "brzuch": (KREM2, 1.8)}
    # szyja łukiem nad prawym słupem i w dół w poprzek słupa; ogon na dole
    m.waz([(4, 41), (12, 42), (20, 41), (26, 36), (28, 30)], 4, 9, 14, (j, 1.8), luski=8, grzbiet=(KREM2, 1.8)).waz([(28, 30), (26, 25), (20, 21), (15, 19)], 3.4, 9, 13, (j, 1.8), luski=8)
    m.waz([(27, 14), (22, 9), (18, 7)], 3.4, 9, 13, (j, 1.8), luski=8)
    m.waz([(-10, 28), (-18, 27), (-26, 22)], 3.4, 9, 13, (j, 1.8), luski=8)
    m.waz([(-15, 17), (-21, 13), (-26, 9)], 3.4, 9, 13, **b)
    m.dwag((j, 2.6), 15, 26, 16, 21, 1, 4)
    for x0, x1, y0, y1 in ((23, 26, 14, 22), (-26, -23, 17, 23)):  # bok oplotu
        m.gladko((j, 2.4), x0, x1, y0, y1, 3, 10)
    k = {"j": (j, 1.8), "J": (j, 0), "d": (j, 3.8), "c": (KREM2, 1.4), "w": (KREM2, 0), "y": "FFC81E", "k": (MIAZSZ, 3.4), "m": (LAKA, 3.6)}
    glowa = [
        "...............jjjjjjj......",
        ".............jjjjjjjjjj.....",
        "............jjjjjjjjjjjj....",
        "....jjjj...jjjjjjjjjjjjjj...",
        "...jjjjjjjjjjyyyyyjjjjjjjj..",
        "..jjddjjjjjjjkkyyyjjjjjjjj..",
        "..jjddjjjjjjjkkyyjjjjjjccjj.",
        "..jjjjjjjjjjjjjjjjjjjccccj..",
        "..cccccccccjjjjjjjjccccjjj..",
        "..cccccccccccccjjjcccccccj..",
        "...w.mmmmwmmmcccccccccjjjj..",
        "...w.mmmmmmmmmmccccccccjj...",
        "......ccccmmmccccccc........",
        "......cccccccccccc..........",
        "........ccccccc............."]
    m.rzezba(-20, 46, glowa, k, 2, 14)
    m.rzezba(-10, 45, ["JJJJ......", "JJJJJJJJ..", "...JJJJJJJ"], k, 14, 15)  # brew
    z = (KRAWEDZ, 2)
    for z0, o in ((10, 0), (3, -8)):  # dalszy róg i wąs są przesunięte, żeby było je widać z przodu
        for x0, x1, y0, y1 in ((-1, 4, 45, 48), (3, 8, 47, 50), (7, 12, 49, 52), (10, 13, 52, 56)):
            m.gladko(z, x0 + o, x1 + o, y0, y1, z0, z0 + 3)
        o = 6 if o else 0
        for x0, x1, y0, y1 in ((-22, -18, 41, 43), (-24, -22, 42, 47), (-23, -19, 47, 49)):  # wąsy
            m.gladko((KREM2, 1), x0 + o, x1 + o, y0 + o // 2, y1 + o // 2, z0 + 1, z0 + 3)
    for x, y in ((10, 46), (18, 45), (25, 40), (30, 33)):  # grzebień
        m.gladko((GRZEBIEN, 1.4), x, x + 4, y, y + 2, 10, 13).gladko((GRZEBIEN, .8), x + 2, x + 5, y + 2, y + 3, 10, 13)
    c = {"w": (KREM2, 1), "d": (KREM2, 3.8)}
    m.rzezba(-31, 10, [
        "......wwwwww....", ".....wwddddww...", ".....wdwwwwdw...", "..wwwwdwddwdw...", ".wwwwwdwdwwdwww.", ".wwddwwddddwwwww", "wwdwwwwwwwwwwddw", "wwdwdwwwwwwwwwdw", ".wwwwwwwwwwwwww."], c, 12, 16)
    m.rzezba(15, 10, [
        "...wwwwww.......", "..wwddddww......", "..wdwwwwdw......", "..wdwddwdwwww...", ".wwdwwdwdwwwww..", "wwwwdddwwwddwww.", "wddwwwwwwdwwdww.", "wdwwwwwwwdwwwww.", ".wwwwwwwwwwwwww."], c, 12, 16)
    m.plecy(c["w"], -31, -15, 2, 11).plecy(c["w"], 24, 31, 2, 11)
    return m.siatka().zapisz("bramka25")


WSZYSTKIE = {"bramka%02d" % i: f for i, f in enumerate((bramka01, bramka02, bramka03, bramka04, bramka05, bramka06, bramka07, bramka08, bramka09, bramka10, bramka11, bramka12, bramka13, bramka14, bramka15, bramka16, bramka17, bramka18, bramka19, bramka20, bramka21, bramka22, bramka23, bramka24, bramka25), 1)}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        m = WSZYSTKIE[n]()
        print(n, m.trojkaty(), "trójkątów, %.2f–%.2f studa" % m.rozmiar()[:2])
