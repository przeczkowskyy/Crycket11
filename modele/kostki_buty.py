# -*- coding: utf-8 -*-
"""Dwadzieścia cztery buty z małych kostek (styl MIX), wzór: arkusze mix6_buty (but01–but12), mix12_rzeczy (but13–but18) i mix19_rzeczy (but19–but24). Kolejność jak w Katalog.BUTY.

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


KORAL = rampa("ffc8c0 ffaaa8 fa8e94 e66c7c ba4a66 782c50")
RAFA = rampa("ff9cb4 ff6c94 f8447c d02c6c 9c2060 681850")
MANDARYNKA = rampa("ffb860 ff9c38 fc7e1c e06414 b04818 783220")
PLAZA = rampa("fff2d6 ffe4b8 f6cc94 d8a670 ac7c54 78543e")
REKIN = rampa("6c90f4 4a6ce0 3450c0 28409c 1e3078 162054")
BRZUCH = rampa("ffffff eef2ff ccd4ec a4aed0 7c86ac 586084")
OBSYDIAN = rampa("827c96 625c76 443e56 322c40 241f30 18141f")
AMETYST = rampa("f8dcff dc9cff b864f8 9444e0 6e2eb4 4a1e80")
SMOCZY = rampa("ff9088 f85a5e dc3044 b61e3c 881838 5a1430")
KSIEZYC = rampa("ffffff f8f8ff e4e4f2 c2c2da 9898ba 6c6c94")
GALAKTYKA = rampa("b880ff 9654f4 7436d8 5824b4 40188c 2a1062")
BLEKITNY, ISKRA, PLOMYK = "3CE4FF", "C8FCFF", "1C9CFF"


class ZaButem(dict):
    """kostki jednej kości widziane razem z drugą: ścianka przyklejona do sąsiada jest zakryta, więc się nie rysuje"""
    def __contains__(self, p):
        return dict.__contains__(self, p) or dict.__contains__(self.obok, p)


class ButS(But):
    """but ze świecącą częścią i kryształami (but13–but18). Od tyłu, z kamery gracza, widać piętę i bok zewnętrzny do ok. 8 kostek w górę: wyżej są spodenki."""
    def __init__(self, *a, **b):
        super().__init__(*a, **b)
        self.kosc("Ogien", neon=True)

    def czworokaty(self, k):
        stare, p = self.pola[k], ZaButem(self.pola[k])
        p.obok = self.pola["Ogien" if k == B else B]
        self.pola[k] = p
        w = super().czworokaty(k)
        self.pola[k] = stare
        return w

    def zapisz(self, id_):
        for p in self.pola["Ogien"]:  # tam, gdzie świeci, nie ma buta
            self.pola[B].pop(p, None)
        if not self.pola["Ogien"]:
            self.kosci = [q for q in self.kosci if q[0] != "Ogien"]
            self.pola["Ogien"] = {}
        return super().zapisz(id_)

    def swiatlo(self, barwa, *p):
        return self.pudlo("Ogien", barwa, *p)

    def walek(self, k, barwa, x0, x1, y0, y1, z0, z1, c=1):
        """pudło ze ściętymi kantami wzdłuż Z: z tyłu widać ośmiokąt"""
        return self.bryla(k, lambda x, y, z: barwa if min(x - x0, x1 - x) + min(y - y0, y1 - y) > c else None, x0, x1, y0, y1, z0, z1)

    def kolnierz(self, barwa, y0, y1, w, c):
        """dookoła cholewki, z rogami ściętymi o c kostek; po wewnętrznej tylko do −5"""
        return self.bryla(B, lambda x, y, z: barwa if abs(x) + abs(z + .5) <= 2 * w - c else None, -5, w, y0, y1, -w - 1, w)

    def krysztal(self, x, y, z, w, h, sx=0, sz=0, r=AMETYST):
        """graniasty słup z ostrym końcem: w kostek szeroki, h wysoki, u góry przesunięty o sx, sz; ściana do tyłu jasna, na zewnątrz ciemna, czubek najjaśniejszy"""
        for i in range(h):
            q = w if i < h - 2 else max(1, w - 1) if i == h - 2 else max(1, w - 2)
            o, g = (w - q + 1) // 2, i // 3 * 3 / max(1, (h - 1) // 3 * 3)
            a, c = x + int(round(sx * g)) + o, z + int(round(sz * g)) + o
            for u in range(a, a + q):
                for v in range(c, c + q):
                    p = (u, y + i, v)
                    self.pola[B][p] = (r, 2)
                    self.sciany[B][p, (0, 0, 1)] = (r, 0 if i >= h - 2 else 1.2)
                    self.sciany[B][p, (1, 0, 0)] = (r, .6 if i >= h - 2 else 2.6)
        return self


def but13():  # koral na pięcie, muszla na boku
    b = ButS(KORAL, PLAZA, korki=(MANDARYNKA, 1.5), nosek=MANDARYNKA, wnetrze=(KORAL, 4), sznur=(KORAL, 0.4), slot=(KORAL, 3.4), jezyk=(KORAL, .6), kolnierz=(KORAL, .8))
    k = {"w": (PIANA, 1), "l": (SNIEG, 4)}
    b.maluj(B, (MANDARYNKA, 2), lambda x, y, z: 2 < y < 6 and z < -4 - y / 2 or 6 < y < 7 and z < -9)
    b.rzezba(["...www...", ".wlwwwlw.", "wwlwwwlww", "wwwlwlwww", ".wwlwlww.", "...www...", "..wwwww.."], k, 3, 9)
    for p in list(b.pola[B]):  # ciemna pięta, żeby koral odcinał się także z daleka
        if p[1] >= 2 and p[1] < 8:
            b.sciany[B][p, (0, 0, 1)] = (KORAL, 4.2)
    r = (RAFA, 1.2)
    b.pudlo(B, r, 0, 2, 2, 11, 6, 8)  # pień
    b.pudlo(B, r, 2, 8, 5, 7, 6, 8).pudlo(B, r, 6, 8, 7, 10, 6, 8)
    b.pudlo(B, r, -5, 0, 3, 5, 6, 8).pudlo(B, r, -5, -3, 5, 8, 6, 8)
    b.pudlo(B, r, 0, 2, 4, 6, 8, 12).pudlo(B, r, 0, 2, 6, 9, 10, 12)
    return b


def but14():  # rekin: płetwa na pięcie, oko i zęby na boku
    b = ButS(REKIN, (BRZUCH, 2), korki=(BRZUCH, 2.5), wnetrze=(REKIN, 5), sznur=(REKIN, 0.6), slot=(REKIN, 3), jezyk=(REKIN, 1), kolnierz=(REKIN, 1.5))
    k = {"w": (PIANA, 1), "k": (REKIN, 5), "g": (BRZUCH, 2), "c": "141A3C"}
    b.maluj(B, (BRZUCH, 2), lambda x, y, z: 2 < y < 3 or 3 < y < 4 and z > 1)
    b.bok(["....kk....", "....wwkk..", "....wwcwkk", "..........", "ggg.wwwwwwwwwwwww", "gggkkwkkwkkwkkwkk", "ggggkkkkkkkkkkkkk"], k, 4, 8)
    b.obraz(B, "przod", -4, 4, ["wwwwwwwww", "kwkkwkkwk", "kkkkkkkkk"], k)
    b.obraz(B, "tyl", -4, 5, ["..gggg...", ".gggggg.."], k)
    for y, z0, z1 in ((4, 5, 8), (5, 5, 9), (6, 5, 10), (7, 5, 11), (8, 6, 12), (9, 7, 12), (10, 8, 13), (11, 10, 13), (12, 11, 14)):
        b.pudlo(B, (BRZUCH, 1 if y > 6 else 2), -1, 2, y, y + 1, z0, z1)
    for x0, x1, y, z0, z1 in ((5, 7, 3, 0, 5), (7, 9, 2, 2, 7), (9, 11, 2, 5, 8)):  # płetwa boczna
        b.pudlo(B, (REKIN, 1.5), x0, x1, y, y + 2, z0, z1)
    return b


def but15():  # obsydian z ametystami
    b = ButS(OBSYDIAN, AMETYST, korki=(AMETYST, 2.5), wnetrze=(OBSYDIAN, 5), sznur=(OBSYDIAN, 0.6), slot=(OBSYDIAN, 4), ile=1)
    b.pudlo(B, (OBSYDIAN, .6), -4, 4, 6, 7, -11, -9)
    b.krysztal(1, 3, 5, 4, 11, 2, 2)
    b.krysztal(-4, 2, 6, 3, 7, -1, 1)
    b.krysztal(5, 2, 0, 3, 8, 2, 1)
    b.krysztal(5, 2, -5, 3, 10, 1, 0)
    b.krysztal(5, 2, -9, 2, 5, 1, -1)
    return b


def but16():  # smok: złote łuski, płomień na pięcie
    b = ButS(SMOCZY, KROL, korki=(SMOCZY, 2), wnetrze=(SMOCZY, 5), sznur=(SMOCZY, 0.6), jezyk=(KROL, 1.5), kolnierz=(SMOCZY, 1.5))
    k = {"z": (KROL, 1.2), "d": (KROL, 3)}
    b.rzezba([".zzz.........", ".zzd.........", "...zzz.......", "...zzd.......", "z....zzz.....", "zz...zzd.zzz.", "zzz......zzd."], k, 4, 9)
    b.pudlo(B, KROL, -3, 3, 2, 4, 5, 7)
    for barwa, bryly in (("FF5A08", ((-4, 5, 3, 7, 6, 8), (-4, -2, 7, 10, 6, 8), (3, 5, 7, 9, 6, 8), (-1, 2, 7, 11, 6, 9), (0, 1, 11, 14, 8, 10))), ("FF9A10", ((-3, 4, 3, 6, 8, 10), (-2, 0, 6, 9, 8, 10), (2, 3, 6, 8, 8, 10))), ("FFDC3A", ((-1, 2, 3, 6, 10, 12), (0, 1, 6, 8, 10, 11)))):
        for p in bryly:
            b.swiatlo(barwa, *p)
    return b


def but17():  # księżycowe: kratery, gruby kołnierz, świecące paski z przodu i na pięcie
    b = ButS(KSIEZYC, (KSIEZYC, 2.6), korki=(KSIEZYC, 3.5), wnetrze=(OBSYDIAN, 3), sznur=(OBSYDIAN, 1), slot=(OBSYDIAN, 2), ile=2, jezyk=(KSIEZYC, 1))
    k = {"s": (KSIEZYC, 3.2), "d": (KSIEZYC, 4.4)}
    b.bok(["......dd.......", ".....dsss......", "dd...dsss......", "ds....ss..dd...", "..........ds.dd", ".............ds"], k, 4, 7)
    b.kolnierz((KSIEZYC, 1.5), 8, 9, 6, 3).kolnierz((KSIEZYC, .8), 9, 10, 7, 4).kolnierz((KSIEZYC, .8), 10, 11, 6, 3)
    b.usun(B, -4, 4, 6, 14, -4, 4)
    b.pudlo(B, (OBSYDIAN, 1), -3, 4, 2, 7, 5, 8).pudlo(B, (KSIEZYC, 2), -2, 3, 7, 8, 5, 7)
    for y in (3, 5):
        b.swiatlo(BLEKITNY, -2, 3, y, y + 1, 7, 9)
    for x, y, z in list(b.pola[B]):  # świeci też spód podeszwy
        if y == 0:
            b.swiatlo(BLEKITNY, x, x + 1, 0, 1, z, z + 1)
    for y, z in ((8, -8), (7, -10)):
        b.swiatlo(BLEKITNY, -4, 4, y, y + 1, z, z + 1)
    return b


def but18():  # rakieta: złoty pierścień, gwiazdy, błękitny odrzut
    b = ButS(GALAKTYKA, (GALAKTYKA, 1), korki=(GALAKTYKA, 1.5), wnetrze=(GALAKTYKA, 5), sznur=(GALAKTYKA, 0.4), ile=2, jezyk=(GALAKTYKA, 0.6), kolnierz=(GALAKTYKA, 1), gora=11)
    k = {"z": (KROL, 1), "c": BLEKITNY}
    b.rzezba(["...z", "...z", ".zzzzz", "...z", "...z"], k, 3, 6)
    b.bok(["............c..", "...............", ".........z.....", "............c..", "z..........ccc.", "......c.....c.."], k, 4, 7, (1,))
    for p in ((6, 8, -4, 4), (5, 7, 4, 6), (-3, 5, 6, 8), (-5, -3, 5, 7), (5, 7, -6, -4), (-3, 5, -8, -6), (-5, -3, -7, -5)):  # pierścień planety, z odstępem od cholewki
        b.pudlo(B, (KROL, 1.2), p[0], p[1], 8, 10, *p[2:])
    b.walek(B, (KROL, 1.4), -4, 5, 0, 8, 5, 8)
    b.walek("Ogien", PLOMYK, -3, 4, 1, 7, 8, 10).walek("Ogien", BLEKITNY, -2, 3, 2, 6, 10, 12).swiatlo(ISKRA, -1, 2, 3, 5, 12, 14)
    b.swiatlo(BLEKITNY, -3, 3, 2, 5, -14, -12).swiatlo(ISKRA, -1, 1, 3, 4, -15, -14)
    return b


LODOWIEC = rampa("74c0ff 4ca4ff 2c88f4 1f6cd4 184ea4 14387a")
SOPEL = rampa("ffffff dcf8ff a4e6ff 6ccaf8 44a4e6 2c74c0")
GRAFITY = rampa("78748c 5c586e 464256 343142 262332 1a1824")
NEONROZ = rampa("ff90d4 ff60c0 ff34a4 dc1f88 a8186c 701650")
STAL = rampa("ffffff eef1fb d3d9ec aab2cf 7d86ab 565e84")
MARMUR = rampa("ffffff fdfcff efedf6 cfcce0 a5a1c0 7a769c")
KOBALT = rampa("64b0ff 3c90fc 1f6eea 1856c0 144294 102c68")
CYJAN, ROZNEON, PRZEBITKA = "22E6F0", "FF3CAC", "FFD23C"


class ButG(ButS):
    """but19–but24. Pole d.wys w pliku modelu: o ile studów kotek stoi wyżej (płoza i silniczki są niższe niż korki)."""
    wys = None

    def bez_korkow(self):
        return self.usun(B, -6, 6, -1, 0, -14, 7)

    def plasko(self, k, barwa, *p):
        """pudło bez jaśniejszych i ciemniejszych brzegów: mniej trójkątów i spokojniejszy rysunek"""
        self.pudlo(k, barwa, *p)
        for x in range(p[0], p[1]):
            for y in range(p[2], p[3]):
                for z in range(p[4], p[5]):
                    for d in KIER[:4]:
                        self.sciany[k][(x, y, z), d] = barwa
        return self

    def plaskorzezba(self, wiersze, klucz, z0, y0, x0=5, x1=6):
        """jak rzezba, ale o dowolnej grubości i bez cieniowanych brzegów; barwa "RRGGBB" świeci"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    b = klucz[zn]
                    self.plasko("Ogien" if isinstance(b, str) else B, b, x0, x1, y0 - r, y0 - r + 1, z0 - c, z0 - c + 1)
        return self

    def tarcza(self, wiersze, klucz, y0, x0, z0, z1):
        """to samo na pięcie albo z przodu: wiersze tak, jak widzi je gracz stojący z tyłu; kolumna x = 0 jest potem podwójna"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn not in ". ":
                    b = klucz[zn]
                    self.plasko("Ogien" if isinstance(b, str) else B, b, x0 + c, x0 + c + 1, y0 - r, y0 - r + 1, z0, z1)
        return self

    def sopel(self, x, y, z, w, h, sx=0, sz=0, r=SOPEL):
        """ostry kryształ: każda ściana ma jasną i ciemną połowę, czubek jest najjaśniejszy"""
        for i in range(h):
            o = max(0, i - (h - w) + 1) // 2 if w > 3 else (i >= h - 2) + 0
            q = w - 2 * o
            if q < 1:
                continue
            g = min(i, h - 3) // 3 * 3 / max(1, (h - 3) // 3 * 3)  # czubek stoi prosto na ostatnim schodku
            a, c = x + int(round(sx * g)) + o, z + int(round(sz * g)) + o
            j = -1.3 if o else 0
            for u in range(a, a + q):
                for v in range(c, c + q):
                    p = (u, y + i, v)
                    if i == h - (4 if w > 3 else 3) and w > 2 and u in (a, a + q - 1) and v in (c, c + q - 1):
                        continue  # ścięte rogi pod czubkiem
                    self.pola[B][p] = (r, 1.4)
                    self.sciany[B][p, (1, 0, 0)] = self.sciany[B][p, (-1, 0, 0)] = (r, (1.5 if v >= c + q / 2 else 2.8) + j)
                    self.sciany[B][p, (0, 0, 1)] = self.sciany[B][p, (0, 0, -1)] = (r, (1.5 if u < a + q / 2 else 2.8) + j)
        return self

    def rzemien(self, barwa, z0, z1, skos=0):
        """pasek w poprzek stopy: idzie po wierzchu i zewnętrznym boku o kostkę nad butem, po wewnętrznej jest malowany; skos: o ile kostek dół jest bliżej pięty"""
        nowe, pola = [], self.pola[B]
        for z in range(z0, z1):
            for x in range(-5, 5):
                s = [p[1] for p in pola if p[0] == x and p[2] == z]
                if s:
                    nowe.append((x, max(s) + 1, z))
        for y in range(2, 9):
            for z in range(z0, z1):
                v = z + int(round(skos * max(0, 5 - y) / 3))
                s = [p[0] for p in pola if p[1] == y and p[2] == v]
                if s:
                    nowe.append((max(s) + 1, y, v))
                    self.sciany[B][(min(s), y, v), (-1, 0, 0)] = barwa
        for p in nowe:
            pola[p] = barwa
        return self

    def zyla(self, sciana, u, v, wiersze):
        """szare żyłki marmuru"""
        k = {"s": (MARMUR, 3.4), "d": (MARMUR, 4.4)}
        return self.bok(wiersze, k, u, v, (1,)) if sciana == "bok" else self.obraz(B, sciana, u, v, wiersze, k)

    def zapisz(self, id_):
        n = super().zapisz(id_)
        if self.wys:
            plik = os.path.join(C11, "zrodla", "wspolne", "Modele", "Buty", id_ + ".luau")
            t = open(plik, encoding="utf-8").read()
            t = t.replace("\tprzesun = ", "\twys = %.3g, -- o ile studów kotek stoi wyżej\n\tprzesun = " % self.wys, 1)
            open(plik, "w", encoding="utf-8", newline="\n").write(t)
        return n


def but19():  # kępa lodowych kryształów przy pięcie
    b = ButG(LODOWIEC, (MARMUR, 1.6), korki=(SOPEL, 2), nosek=(SOPEL, 3), wnetrze=(LODOWIEC, 5), sznur=(SOPEL, 2.4), slot=(LODOWIEC, 4), jezyk=(SOPEL, 2), kolnierz=(SOPEL, 1.6))
    b.sopel(5, 2, 0, 4, 10)
    b.sopel(5, 2, 4, 3, 7, 0, 2)
    b.sopel(5, 2, -4, 3, 7, 0, -2)
    b.sopel(5, 2, -7, 2, 5, 0, -1)
    b.sopel(-2, 2, 6, 3, 8, 0, 1)
    b.sopel(-5, 2, 6, 2, 5)
    return b


def but20():  # łyżwy: zorza na boku i pięcie, stalowa płoza
    b = ButG(MARMUR, (MARMUR, 2.4), wnetrze=(MARMUR, 4), sznur=(MARMUR, 1), slot=(MARMUR, 4), jezyk=(rampa("7cf4a8 48e082 28c468 1c9c54 187444 145038"), 2), kolnierz=(MARMUR, 1.4))
    k = {"p": "FF5CD6", "f": "A858F8", "n": "5C7CFF", "g": "3CE070", "l": "8CF890"}
    k = {q: rampa(" ".join([w] * 6)) for q, w in k.items()}
    b.rzezba(["pppppp...........", "ffffpppp..........", "nnnnfffppp.........", "ggggnnnfffppp......", "llggggnnnfffpppppp", "...llgggggnnnfffff"], k, 5, 7)
    b.obraz(B, "tyl", -5, 7, ["pppppppppp", "ffffffffff", "nnnnnnnnnn", "gggggggggg", "llgggggggl"], k)
    b.obraz(B, "przod", -5, 3, ["pppppppppp", "ffffffffff"], k)
    b.pudlo(B, (rampa("7cf4a8 48e082 28c468 1c9c54 187444 145038"), 2), -2, 2, 10, 13, -6, -4)
    b.bez_korkow()
    for z in (-11, -5, 2):
        b.plasko(B, (STAL, 3), -1, 1, -2, 0, z, z + 2)
    b.plasko(B, (STAL, 1.6), -1, 1, -3, -2, -15, 8).plasko(B, (STAL, 1.6), -1, 1, -2, -1, -16, -14)
    b.wys = 0.3
    return b


def but21():  # neonowe zygzaki na graficie
    b = ButG(GRAFITY, NEONROZ, korki=(NEONROZ, 2.5), nosek=(GRAFITY, 1.4), wnetrze=(GRAFITY, 5), sznur=(NEONROZ, 1.6), slot=(GRAFITY, 4), kolnierz=(GRAFITY, 1), jezyk=(GRAFITY, .6))
    k = {"c": CYJAN, "m": ROZNEON}
    w = ["cccc..............", "...ccc............", "mm...ccccc........", "mmmmm....ccc......", "....mmmm...ccc....", ".......mmmmm.cc..."]
    b.plaskorzezba(w, k, 4, 7).bok(w, {"c": (rampa(" ".join([CYJAN] * 6)), 2), "m": (NEONROZ, 1.6)}, 4, 7, (-1,))
    b.tarcza(["cccccccccc", "..........", "mmmm..mmmm", "mmmmmmmmmm"], k, 7, -5, 5, 6)
    return b


def but22():  # silniczki pod podeszwą, świecący krąg na boku
    b = ButG(STAL, KROL, wnetrze=(STAL, 5), sznur=(KROL, 1.6), slot=(STAL, 4.4), jezyk=0, nosek=(STAL, 1.6), kolnierz=(STAL, 1))
    b.bok(["......ddddd......", "..........ddd....", "......ddd...ddd..", "........ddd...dd."], {"d": (STAL, 3.2)}, 4, 5)
    k = {"z": (KROL, 1.4), "d": (KROL, 2.6), "c": CYJAN}
    b.plaskorzezba(["..zzz..", ".zdddz.", "zdcccdz", "zdcccdz", "zdcccdz", ".zdddz.", "..zzz.."], k, 5, 8, 5, 7)
    b.plaskorzezba(["ccc", "ccc", "ccc"], k, 3, 6, 7, 8)
    b.tarcza([".zzzz.", "zzcczz", "zzcczz", ".zzzz."], k, 6, -3, 5, 7)
    b.pudlo(B, (KROL, 1.4), -2, 2, 8, 13, -6, -4).usun(B, -1, 1, 10, 12, -7, -3)
    b.bez_korkow()
    for z in (-12, -5, 1):
        b.swiatlo(CYJAN, -4, 4, -1, 0, z, z + 4).swiatlo(CYJAN, -3, 3, -2, -1, z + 1, z + 3).swiatlo("8CFCFF", -1, 1, -3, -2, z + 1, z + 3)
    b.wys = 0.32
    return b


def but23():  # marmurowy sandał: złote skrzydło ze ślimakiem i rzemienie
    b = ButG(MARMUR, (MARMUR, 1.6), korki=(MARMUR, 2.6), wnetrze=(MARMUR, 4), ile=0, jezyk=(MARMUR, 2), kolnierz=(MARMUR, 1))
    b.maluj(B, (MARMUR, 3), lambda x, y, z: 2 < y < 8 and z < -5)
    b.rzemien((KROL, 1.6), -8, -6, 1).rzemien((KROL, 1.6), -12, -10, 1)
    b.pudlo(B, (KROL, 1.6), -4, 4, 8, 9, -7, -5)
    k = {"z": (KROL, 1.2), "d": (KROL, 3.2)}
    skrzydlo = ["zz...........", "zzzz.........", ".zzzzz.......", "z..zzzzz.....", "zzz..zzzzzz..", ".zzzz.zzddzz.", "...zzzzdzzdz.", "zz...zzdzddz.", ".zzzzzzzdzzz.", "...zz..zzzz.."]
    b.plaskorzezba(["....." + w[5:] for w in skrzydlo], k, 10, 11, 5, 7).plaskorzezba([w[:5] for w in skrzydlo], k, 10, 11, 6, 8)  # pióra za piętą odchylone na zewnątrz
    b.tarcza(["zzzzzzzzzz"], k, 7, -5, 5, 6)
    b.zyla("bok", 0, 1, ["..ss.......d", ".sd.......dd"]).zyla("tyl", -4, 6, [".ss.....", "..ds....", "...ss..s"])
    return b


def but24():  # piorun w wieńcu laurowym, szafir w złocie
    b = ButG(KOBALT, KROL, korki=(KROL, 2.6), wnetrze=(KROL, 4), sznur=(SOPEL, 2.4), slot=(KOBALT, 4), jezyk=0, nosek=(KOBALT, 1.2), kolnierz=(KROL, 1.6))
    b.kolnierz((KROL, 1.4), 8, 10, 6, 1)
    b.usun(B, -4, 4, 6, 14, -4, 4)
    k = {"z": (KROL, 1.2), "d": (KROL, 3), "b": PRZEBITKA, "j": (SOPEL, 1.6), "c": (KOBALT, 1.6)}
    b.plaskorzezba([".z.z............", "zz.zz.......z.z.", ".zzz........zzz.", "..zz.......zzz..", "...zz.....zz...."], k, 6, 6)
    b.plaskorzezba(["..bbb", ".bbb.", "bbbbb", "..bb.", ".bb..", ".b..."], k, 1, 7, 5, 7)
    b.tarcza(["..zz..", ".zjcz.", "zjjccz", ".zjcz.", "..zz.."], k, 13, -3, -8, -6)
    b.tarcza(["z......z", "zz.zz.zz", ".zzjczz.", "..zjcz..", "...zz..."], k, 6, -4, 5, 7)
    return b


WSZYSTKIE = {"but%02d" % i: globals()["but%02d" % i] for i in range(1, 25)}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n]().zapisz(n), "trójkątów")
