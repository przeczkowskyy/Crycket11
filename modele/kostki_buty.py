# -*- coding: utf-8 -*-
"""Dwanaście butów z małych kostek (styl MIX), wzór: arkusz mix6_buty. Kolejność jak w Katalog.BUTY.

python -B modele/kostki_buty.py [but01 …]   → zrodla/wspolne/Modele/Buty/<id>.luau
Podgląd: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> buty
But na PRAWĄ łapę, lewy robi Lustro.luau. Kostka 0,095 studa, przód −Z, y = 0 to spód podeszwy, x = z = 0 pod kostką nogi.
Łapa kotka: x ±0,40, z −1,08..0,30, do y 0,29; goleń ±0,34 do y 0,75; wyżej udo ±0,5. W opisie butów x to −5..5, a zapisz() dokłada w środku jedną kolumnę po stronie zewnętrznej. Po wewnętrznej (−X) but kończy się na −5 kostkach, bo zaraz obok stoi druga noga.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

K = 0.095
B = "But"


class But(Woksele):
    """wspólne kopyto: podeszwa z korkami, nosek, podbicie ze schodków, cholewka z otworem, język i sznurówki"""
    def __init__(self, cholewka, podeszwa, korki=None, nosek=None, kolnierz=None, jezyk=None, wnetrze=None, sznur=None, slot=None, ile=3, gora=10):
        super().__init__(K)
        self.kosc(B)
        c = (cholewka, 2)
        podeszwa, tp = podeszwa if len(podeszwa) == 2 else (podeszwa, 2)
        self.gora = gora
        # podeszwa: jasny brzeg u góry, obrys o kostkę większy od noska i pięty
        for z in range(-13, 6):
            w = 4 if z in (-13, 5) else 5
            self.pudlo(B, (podeszwa, tp + 1), -w, w, 0, 1, z, z + 1)
            self.pudlo(B, (podeszwa, tp - .5), -w, w, 1, 2, z, z + 1)
        for z in (-11, -7, -2, 2):
            for x in (-4, 2):
                self.pudlo(B, korki if korki and len(korki) == 2 else (korki or podeszwa, 2.5), x, x + 2, -1, 0, z, z + 2)
        # stopa
        for z in range(-12, 5):
            w = 4 if z in (-12, 4) else 5
            for y in range(2, 6):
                if y == 5 and z < -5:  # wierzch noska schodzi schodkiem
                    if z < -11:
                        continue
                    w = 4
                self.pudlo(B, (cholewka, 3) if y == 2 else c, -w, w, y, y + 1, z, z + 1)
        self.pudlo(B, (cholewka, 3), -3, 3, 2, 3, 5, 6).pudlo(B, c, -3, 3, 3, 5, 5, 6)  # zapiętek
        if nosek:
            n, tn = nosek if len(nosek) == 2 else (nosek, 2)
            self.maluj(B, lambda x, y, z: (n, tn + 1) if y < 3 else (n, tn), lambda x, y, z: y > 2 and z < -8)
        # podbicie
        self.pudlo(B, c, -4, 4, 6, 7, -8, -4)
        self.pudlo(B, c, -4, 4, 7, 8, -6, -4)
        self.pudlo(B, c, -5, 5, 6, 7, -7, -4).pudlo(B, c, -5, 5, 7, 8, -6, -4)  # kryje nogawkę zgiętej nogi
        # cholewka
        for z in range(-5, 5):
            w = 4 if z in (-5, 4) else 5
            self.pudlo(B, c, -w, w, 6, gora - 2, z, z + 1)
            self.pudlo(B, kolnierz or (cholewka, 1), -w, w, gora - 2, gora, z, z + 1)
        # język
        if jezyk != 0:
            self.pudlo(B, jezyk or (cholewka, 1), -2, 2, gora - 2, gora + 1, -6, -4)
        # sznurówki: jasna listwa, za nią ciemna szczelina
        for y, z in ((8, -7), (7, -9), (6, -11))[:ile]:
            self.pudlo(B, sznur or (cholewka, 1), -4, 4, y, y + 1, z, z + 1)
            self.pudlo(B, slot or (cholewka, 4), -4, 4, y, y + 1, z + 1, z + 2)
            self.pudlo(B, slot or (cholewka, 4), -3, 3, y - 1, y, z, z + 1)  # pod listwą pełno, żeby w biegu nie było widać nogawki
        # otwór na nogę
        self.usun(B, -4, 4, 6, gora + 1, -4, 4)
        self.wn = wnetrze or (cholewka, 4)

    def rzezba(self, wiersze, klucz, z0, y0):
        """kostki na boku: wiersze tak, jak widać je z zewnątrz (+X), pięta z lewej; z0, y0: lewa górna kostka. Po wewnętrznej ten sam wzór jest malowany."""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    self.pudlo(B, klucz[zn], 5, 6, y0 - r, y0 - r + 1, z0 - c, z0 - c + 1)
        return self.bok(wiersze, klucz, z0, y0, (-1,))

    def pieta(self, wiersze, klucz, y0, x0=-2):
        """kostki na pięcie: wiersze tak, jak widzi je gracz stojący z tyłu; y0: górny wiersz, x0: lewa kolumna"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    self.pudlo(B, klucz[zn], x0 + c, x0 + c + 1, y0 - r, y0 - r + 1, 5, 7)
        return self

    def bok(self, wiersze, klucz, z0, y0, strony=(1, -1)):
        """malowanie boku tym samym układem co rzezba"""
        for s in strony:
            for r, w in enumerate(wiersze):
                for c, zn in enumerate(w):
                    y, z = y0 - r, z0 - c
                    if zn in ". ":
                        continue
                    linia = [p[0] for p in self.pola[B] if p[1] == y and p[2] == z]
                    if linia:
                        x = max(linia) if s > 0 else min(linia)
                        self.sciany[B][(x, y, z), (s, 0, 0)] = klucz[zn]
        return self

    def zapisz(self, id_):
        pola = self.pola[B]
        for x, y, z in list(pola):  # ściany i dno otworu są ciemne
            if y >= 5:
                for d in KIER:
                    q = (x + d[0], y + d[1], z + d[2])
                    if q not in pola and -4 <= q[0] < 4 and -4 <= q[2] < 4 and 6 <= q[1] < self.gora:
                        self.sciany[B][(x, y, z), d] = self.wn
        for k in self.pola:  # środkowa kolumna podwójna: nogawka spodenek wystaje z boku, więc but jest z zewnątrz o kostkę szerszy
            for pl, x_ in ((self.pola, lambda q: q), (self.sciany, lambda q: q[0])):
                stare = pl[k]
                pl[k] = {}
                for q, barwa in stare.items():
                    x, y, z = x_(q)
                    for n in (x,) if x < 0 else (0, 1) if x == 0 else (x + 1,):
                        pl[k][(n, y, z) if x_(q) is q else ((n, y, z), q[1])] = barwa
        return self.model("Buty/" + id_, dodatki="przesun = { 0, -0.3, 0 }, -- m.CFrame = kość stopy * CFrame.new(przesun)")


MIETA = rampa("a4ffd8 78f6c0 4ee6a4 34c88a 269e76 1c765e")
SNIEG = rampa("ffffff ffffff f6f4ff d6d2ea aaa4cc 827cac")
SZARY = rampa("ece8f8 d2cee4 b2aeca 928eb0 706c92 4e4a70")
ZIELEN = rampa("8cf050 6ada3e 4cc030 34a028 227c28 185828")
LIMONKA = rampa("ccff54 b0f43c 94e42c 7eca34 58a42e 3a7c2c")
SLONCE = rampa("fff05c ffe230 ffd010 ffb410 e48a10 b06010")
OGIEN = rampa("ffb850 ff9430 ff7414 ee5610 c03e14 8c2c18")
NIEBO = rampa("84dcff 5cc8ff 3cacfc 3694f0 2a70d0 2050a0")
LOD = rampa("d0f8ff a4ecff 78d8ff 54bcfa 3c9cec 3478cc")
TOPIEL = rampa("48eeee 20d8e2 14c0d0 0ca0b8 0c7e9c 0c5a7c")
PIANA = rampa("ffffff ffffff f0fcff c4ecfc 8cccf0 5ca4d8")
LUKIER = rampa("ffffff ffecf8 ffd0ee f8aedc dc80bc b05894")
GUMA = rampa("ff98e0 ff70d0 ff4cc0 ea3cae c02a90 8a1c6c")
BISZKOPT = rampa("ffe4b4 ffd09a f8b87c e09860 b87448 885038")
FIOLETY = rampa("d048e8 b428d8 9018c0 74109e 580c7c 3c0858")
MADZENTA = rampa("ff84f4 f45ce4 dc3cd0 b828b0 8c1c8c 601468")
KROL = rampa("ffec74 ffd83c ffc01c f4a41c cc7c18 94541a")
LAWA = rampa("82708c 665670 4c4056 3a3044 2a2232 1c1622")
ZAR = rampa("ffcc50 ffa428 ff7c10 f45c08 c4400c 8c2c10")
BRUN = "7A3A14"


def but01():  # płócienne trampki: biel, szara podeszwa, miętowy pas
    b = But(SNIEG, SZARY, sznur=(SNIEG, 2), wnetrze=(SZARY, 4), slot=(SZARY, 3))
    b.bok(["...mmmm", "..mmmm.", ".mmmm..", ".mmmm..", "mmmm...", "mmmm..."], {"m": (MIETA, 2)}, 0, 7)
    b.maluj(B, (MIETA, 2), lambda x, y, z: y > 2 and z > 5 and abs(x) < 1)
    b.obraz(B, "tyl", -1, 8, ["mm"] * 4, {"m": (MIETA, 2)})
    return b


def but02():  # liść na boku i listek na pięcie
    b = But(ZIELEN, (ZIELEN, 1), nosek=LIMONKA, jezyk=(LIMONKA, 2), wnetrze=(ZIELEN, 5))
    k = {"l": (LIMONKA, 1), "z": (ZIELEN, 3)}
    b.rzezba(["lll......", "lllll....", "lzllll...", "llzllll..", "lllzlll..", ".lllzll..", "..lllzl..", "....llz..", "......zz."], k, 5, 10)
    b.pieta(["...lll", "..lllz", ".lllzl", "lllzll", "llzll.", "lzll..", "z....."], k, 9, -3)
    return b


def but03():  # wysokie kalosze z wywiniętym brzegiem
    b = But(SLONCE, OGIEN, nosek=SLONCE, wnetrze=(OGIEN, 4), gora=11, ile=2, jezyk=0)
    for z in range(-6, 5):
        b.pudlo(B, (SLONCE, 0), -5, 4 if z in (-6, 4) else 5, 9, 11, z, z + 1)
    b.usun(B, -4, 4, 6, 14, -4, 4)
    b.pudlo(B, (SLONCE, 0), -2, 2, 6, 7, -11, -9)
    return b


def but04():  # niskie biegówki: gruba biała podeszwa, dwa pasy, na pięcie takie same
    b = But(NIEBO, PIANA, korki=NIEBO, nosek=(NIEBO, 1), wnetrze=(NIEBO, 5), gora=9, sznur=(NIEBO, 0))
    b.bok(["....www..www", "...www..www.", "..www..www..", ".www..www...", "www..www...."], {"w": (PIANA, 1)}, 3, 6)
    b.pudlo(B, PIANA, -4, 4, 0, 3, 5, 7).pudlo(B, PIANA, -5, 5, 2, 3, 1, 5)
    b.obraz(B, "tyl", -4, 8, ["...ww..w", "..ww..ww", ".ww..ww.", "ww..ww.."], {"w": (PIANA, 1)})
    return b


def but05():  # lodowe kryształy
    b = But(LOD, (LOD, 2), wnetrze=(LOD, 5), sznur=(PIANA, 1), slot=(LOD, 4))
    for x, z, y0, y1 in ((4, -10, 2, 5), (1, -13, 5, 7), (3, -6, 4, 11), (-4, -11, 5, 9), (-3, 5, 2, 8), (2, 5, 2, 5)):
        b.pudlo(B, (NIEBO, 2), x, x + 3, y0, y1, z, z + 3)
        b.maluj(B, "8CF2FF", lambda p, q, r: x < p < x + 1 and y0 < q < y1 and z < r < z + 3)
        b.pudlo(B, (LOD, 1), x, x + 2, y1, y1 + 1, z + 1, z + 3)
        b.pudlo(B, (PIANA, 1), x + 1, x + 2, y1 + 1, y1 + 2, z + 1, z + 2)
    b.usun(B, -4, 4, 6, 14, -4, 4)
    return b


def but06():  # fala zawija się od pięty
    b = But(TOPIEL, (NIEBO, 0), korki=TOPIEL, nosek=(TOPIEL, 1), wnetrze=(TOPIEL, 5), sznur=(NIEBO, 0), ile=2)
    b.pudlo(B, (NIEBO, 0), -3, 3, 6, 7, -11, -9)
    b.rzezba(["...wwwwww..........", ".wwwwwwwww.........", "wwwww..bww.........", "wwb..w..ww.........", "wwb..wwwww....ww...", "bwwb..www...bwwwww.", "bbwwwwwwwwwwwwb.www"], {"w": (PIANA, 1), "b": (NIEBO, 1)}, 7, 9)
    b.pudlo(B, (PIANA, 1), -4, 5, 7, 9, 5, 7).pudlo(B, (PIANA, 1), 2, 5, 9, 10, 5, 7).pudlo(B, (PIANA, 1), -4, -2, 5, 7, 5, 7).pudlo(B, (PIANA, 1), 1, 5, 5, 7, 5, 7)
    b.pudlo(B, (NIEBO, 1), 2, 5, 3, 5, 5, 7)
    b.pudlo(B, (PIANA, 1), -1, 0, 4, 5, 6, 7)
    return b


def but07():  # lukier, posypka, biszkoptowa podeszwa
    b = But(GUMA, BISZKOPT, wnetrze=(GUMA, 5), sznur=(LUKIER, 1.5), ile=2, jezyk=(LUKIER, 1.5), kolnierz=(LUKIER, 1.5))
    k = {"i": (LUKIER, 1.5)}
    b.rzezba(["iiiiiiiii", "iiiiiiiii", "ii.iii.ii", "i..iii..i", "....i....", "....i...."], k, 4, 9)
    for x, w, y in ((-4, 8, 8), (-4, 2, 6), (0, 3, 5)):
        b.pudlo(B, (LUKIER, 1.5), x, x + w, y, 10, 5, 6)
    b.pudlo(B, (LUKIER, 1.5), -3, 3, 6, 7, -11, -9)
    for i, (x, y, z) in enumerate(((5, 5, 3), (5, 3, 1), (5, 4, -3), (5, 5, -6), (5, 3, -7), (5, 4, -10), (-3, 5, -13), (1, 4, -13), (-4, 6, -9), (3, 6, -12), (-3, 3, 5), (2, 3, 5))):
        b.pudlo(B, ((SLONCE, 1), (NIEBO, 1), (LIMONKA, 1))[i % 3], x, x + 1, y, y + 1, z, z + 1)
    return b


def but08():  # dwa silniki z ogniem na pięcie
    b = But(GUMA, (GUMA, 0), korki=GUMA, nosek=(GUMA, 2), wnetrze=(GUMA, 5), sznur=(GUMA, 0), ile=2)
    b.kosc("Ogien", neon=True)
    b.pudlo(B, (GUMA, 0), -3, 3, 6, 7, -11, -9)
    for z, y, w in ((-2, 3, 3), (2, 6, 2), (-1, 7, 1), (-6, 4, 1)):  # bąbelki
        b.rzezba(["b" * w] * w, {"b": (GUMA, 0)}, z + w - 1, y + w - 1)
    for y in (1, 6):
        b.pudlo(B, (OGIEN, 2), -2, 2, y, y + 4, 5, 6).pudlo(B, (OGIEN, 3), -3, 3, y, y + 4, 6, 8)
        b.pudlo("Ogien", "FFCE2A", -2, 2, y, y + 4, 8, 10)
        b.pudlo("Ogien", "FF9A10", -2, 2, y + 1, y + 3, 10, 12).pudlo("Ogien", "FF9A10", -1, 1, y, y + 4, 10, 12)
        b.pudlo("Ogien", "FF6A08", -1, 1, y + 1, y + 3, 12, 14)
    return b


def but09():  # królewskie: złote lamówki, tarcza z łapką, korona na kołnierzu
    b = But(FIOLETY, KROL, wnetrze=(FIOLETY, 5), sznur=(KROL, 2), ile=2, kolnierz=(KROL, 2), jezyk=(KROL, 2), nosek=(MADZENTA, 3))
    b.pudlo(B, (MADZENTA, 1), -3, 3, 6, 7, -11, -9)
    z = {"z": (KROL, 2)}
    b.bok(["........z......", "........z......", "........zzz....", "zz........z....", ".zz.......z....", "..z.......z...."], z, 4, 7)
    b.rzezba([".zzkzz.", "zkzzzkz", "zzzkzzz", "zzkkkzz", ".zkkkz.", "..zzz..", "...z..."], {"z": (KROL, 1.5), "k": BRUN}, 4, 8)
    for x in (-5, -1, 3):
        b.pudlo(B, (KROL, 2), x, x + 2, 10, 11, 4, 5)
    b.pudlo(B, (KROL, 2), -2, 2, 4, 8, 5, 7).pudlo(B, (MADZENTA, 1), -1, 1, 5, 7, 7, 8)
    return b


def but10():  # piorun
    b = But(SLONCE, OGIEN, wnetrze=(OGIEN, 5), sznur=(SLONCE, 1), kolnierz=(SLONCE, 1))
    k = {"p": (OGIEN, 2), "c": (OGIEN, 4.4)}
    b.rzezba(["cpppp....", "cpppp....", ".cpppp...", ".cppppppp", "cppppppcc", ".ccccppp.", "....cppp.", ".....cppp", "......cpp"], k, 4, 10)
    b.pieta([".pp...", ".pp...", "..pp..", "..pppp", "pppp..", "...p..", "....p."], {"p": (OGIEN, 2.6)}, 9, -3)
    return b


def but11():  # zastygła lawa ze świecącymi pęknięciami
    b = But(LAWA, (LAWA, 1), korki=ZAR, wnetrze=(ZAR, 3), sznur=(LAWA, 0))
    k = {"o": (ZAR, 2)}
    b.bok([".....o..........", "o....o..........", "ooo.ooo.........", "..ooo.o.........", "..o...oo....ooo.", "ooo....ooo.oo.oo", "..oo..oo.ooo....", "...oooo...o....."], k, 4, 9)
    b.obraz(B, "tyl", -4, 9, ["..o.....", "..oo....", "...ooo..", "ooo..ooo", "..o..o..", ".oo..oo.", ".o....o."], k)
    b.obraz(B, "przod", -4, 5, ["...o....", "oooooo..", ".....ooo"], k)
    for x, y, z, w, h, g in ((-3, 6, -11, 3, 1, 2), (1, 6, -12, 2, 1, 2), (5, 3, -10, 1, 2, 3), (-3, 2, 6, 5, 3, 1), (-5, 10, 1, 2, 1, 3), (3, 10, -1, 2, 1, 4), (-1, 10, 4, 3, 1, 1)):  # odłamki skały
        b.pudlo(B, (LAWA, 1), x, x + w, y, y + h, z, z + g)
    return b


def but12():  # skrzydła
    b = But(SNIEG, KROL, wnetrze=(KROL, 4), sznur=(KROL, 2), nosek=(KROL, 2), jezyk=(KROL, 2))
    b.pudlo(B, (KROL, 2), -4, 4, 2, 5, 4, 6)
    s = {"w": (PIANA, 1), "l": (SNIEG, 4)}
    b.rzezba(["wwwwww..", "wwwwwwww", "wwllllww", "wwlwwlww", "wwlwllww", ".wwwwww.", "...www.."], s, 4, 9)
    for x, w, y0, y1, z0, z1 in ((5, 2, 3, 11, 3, 7), (6, 3, 8, 12, 6, 9), (8, 3, 9, 13, 8, 11), (10, 2, 11, 14, 10, 13), (6, 3, 5, 7, 6, 9), (8, 3, 6, 8, 8, 11), (6, 3, 2, 4, 6, 9)):  # trzy pióra odchylone na zewnątrz
        b.pudlo(B, (PIANA, 1), x, x + w, y0, y1, z0, z1)
        b.maluj(B, (SNIEG, 3), lambda p, q, r: x < p < x + w and y0 < q < y0 + 1 and z0 < r < z1)
    return b


WSZYSTKIE = {"but%02d" % i: globals()["but%02d" % i] for i in range(1, 13)}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n]().zapisz(n), "trójkątów")
