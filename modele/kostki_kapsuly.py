# -*- coding: utf-8 -*-
"""Trzy kapsuły z małych kostek, po jednej na krainę: łąka (trawa), pustynia i candy. Która się pokaże, mówi strefa zwierzaka (klient/Otwieranie.luau).

python -B modele/kostki_kapsuly.py [trawa|pustynia|candy …]   → zrodla/wspolne/Zwierzaki/Dane/kapsula_<strefa>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> kapsula:trawa kapsula:candy:0.6 (0,6: uchylenie wieka w radianach), w scenie: podglad_kapsuly.py

WSPÓLNE dla wszystkich trzech (po tym widać, że to kapsuła z tej gry): kula o średnicy 1 (20 kostek), kocie uszy z różowym środkiem w tym samym miejscu,
zamek z łapką, pas na równiku i te same kości, bo porusza je jeden kod:
  Dol: miska · KrawD i KrawG: połówki pasa · Gora: wieko na zawiasie z tyłu · Uszy: wyskakują przy lądowaniu skalą od środka kuli, razem z ozdobami krainy ·
  Skobel: zamek (staw to jego górna oś) · Zar: krążek światła, scena zmienia jego barwę, krycie i grubość.
W LOCIE widać tylko Dol i Gora, więc barwa i wzór krainy muszą być na nich. Ozdoby wystające z kuli tylko w Uszy, KrawD albo KrawG.
Kapsuła przechyla się na boki o 38°: to, co wystaje, zaczyna się nad równikiem i sięga najwyżej 15 kostek od osi, inaczej wejdzie w ziemię.
RZADKOŚĆ mówi dopiero orb, więc żadna kapsuła nie świeci, nie błyszczy i nie jest bogatsza od pozostałych.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import CZEKO, WISNIA, ZLOTY, Zwierz, zywa  # noqa: E402
from woksele import KIER, ton  # noqa: E402
import numpy as np  # noqa: E402

ROZOWE_UCHO = "FF7CAC"
# łąka
MURAWA = zywa("a4ec5c 74d040 48b030 329030 267430 1c5a30")
KONICZ = zywa("70d048 44b43c 2a9638 1e7c38 186436 144c30")
KREMOWY = zywa("fefff4 f8ffe4 f0fad4 d0e0b0 a8b890 80906c")
PLATKI = zywa("ffffff fffcf8 fcf4f4 e8dce8 c4b4cc 988ca8")
MALINA = zywa("ffb4dc ff8cc8 fc60ac dc4490 b03478 80285c")
SRODEK = zywa("ffec80 ffdc48 ffc424 f09c1c c47420 905020")
# pustynia
PIASEK_K = zywa("ffecb8 ffdc98 f8c878 e0a458 b87c44 885838")
CEGLA = zywa("f8cc88 ecb468 d89850 bc7c40 946038 6c4430")
TURKUS = zywa("88f4e4 50e0d4 20c8c4 14a4ac 14808c 14606c")
LAZUR = zywa("7ca8f8 4c80ec 2c5cd4 2448ac 20388c 1c2c68")
# candy
GUMA = zywa("ffc8e8 ffa4d8 ff7cc4 ec5cac c44490 903470")
LUKIER = zywa("ffffff fffafc fcf0f8 e8d4ec c4acd4 9884b0")
WRZOS = zywa("e8d4ff d4b4ff b88cfc 9c70e4 7c54c0 5c3c94")
MIETA = zywa("c4fff0 98f8e0 68e8cc 48c8b0 3c9c94 347878")
POSYPKA = (SRODEK, MIETA, zywa("a8dcff 74c4ff 44a4fc 3484dc 3066b0 2c4c84"), GUMA)


class Kapsula(Zwierz):
    """Ścianki łączą się w prostokąty także pod tym, co je zasłania: czego nie widać, to nie dzieli prostokąta. Kula ma przez to ok. dwa razy mniej trójkątów."""

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.bez = {}  # kość → funkcja(kostka, kierunek): ścianki, których nigdy nie widać

    def czworokaty(self, k):
        if not hasattr(self, "_gotowe"):
            self._gotowe = {}
        if k not in self._gotowe:
            self._gotowe[k] = self._licz(k)
        return self._gotowe[k]

    def _licz(self, k):
        pola, malow, bez, out = self.pola[k], self.sciany[k], self.bez.get(k, lambda p, d: False), []
        if not pola:
            return out + self.nakl.get(k, [])
        lo = [min(p[i] for p in pola) for i in range(3)]
        hi = [max(p[i] for p in pola) + 1 for i in range(3)]
        for d in KIER:
            o = next(i for i in range(3) if d[i])
            a, b = [(1, 2), (2, 0), (0, 1)][o]
            na, nb = hi[a] - lo[a], hi[b] - lo[b]
            for w in range(lo[o], hi[o]):
                wid, ukryte = {}, np.zeros((na, nb), bool)
                for p, barwa in pola.items():
                    if p[o] != w:
                        continue
                    i, j = p[a] - lo[a], p[b] - lo[b]
                    if (p[0] + d[0], p[1] + d[1], p[2] + d[2]) in pola or bez(p, d):
                        ukryte[i, j] = True
                        continue
                    kol = ton(malow.get((p, d), barwa), self.c_wierzch if d[1] > 0 else self.c_spod if d[1] < 0 else 0)
                    wid.setdefault(kol, np.zeros((na, nb), bool))[i, j] = True
                for kol, trzeba in wid.items():
                    wolno, zostalo = ukryte | trzeba, trzeba.copy()
                    zle = np.zeros((na + 1, nb + 1), int)
                    zle[1:, 1:] = (~wolno).cumsum(0).cumsum(1)
                    while zostalo.any():
                        s = np.zeros((na + 1, nb + 1), int)
                        s[1:, 1:] = zostalo.cumsum(0).cumsum(1)
                        naj = None
                        for i0 in range(na):
                            for i1 in range(i0 + 1, na + 1):
                                wz, wd = zle[i1] - zle[i0], s[i1] - s[i0]
                                for j0 in range(nb):
                                    j1 = int(np.searchsorted(wz, wz[j0], side="right")) - 1  # dokąd nie ma nic zakazanego
                                    ile = wd[j1] - wd[j0]
                                    if ile and (naj is None or (ile, -(i1 - i0) * (j1 - j0)) > naj[0]):
                                        while wd[j1 - 1] == wd[j1]:  # bez zbędnych brzegów
                                            j1 -= 1
                                        naj = ((ile, -(i1 - i0) * (j1 - j0)), i0, i1, j0, j1)
                        _, i0, i1, j0, j1 = naj
                        zostalo[i0:i1, j0:j1] = False
                        rogi = []
                        for u, v in ((i0, j0), (i1, j0), (i1, j1), (i0, j1)):
                            r = [0, 0, 0]
                            r[o], r[a], r[b] = w + (1 if d[o] > 0 else 0), u + lo[a], v + lo[b]
                            rogi.append(tuple(r))
                        out.append((rogi if d[o] > 0 else rogi[::-1], d, kol))
        return out + self.nakl.get(k, [])


def kula(x, y, z, r2=95):
    """Kula o promieniu 10 kostek. Przy równiku warstwy mają po dwie kostki, pod biegunami po jednej: o ćwierć mniej trójkątów, a dalej okrągła.
    r2 = 95, nie 100: przy 100 pojedyncze kostki wychodziłyby równo z pasem i prześwitywały przez niego."""
    h = abs(y - 10)
    return x * x + z * z + (2 * math.floor(h / 2) + 1 if h < 8 else h) ** 2 < r2


def kolo(x, z, r2):  # koło ze schodków po dwie kostki: mniej ścianek na obwodzie
    return (2 * math.floor(x / 2) + 1) ** 2 + (2 * math.floor(z / 2) + 1) ** 2 < r2


def osmiokat(r, b):  # kwadrat bez narożnych kostek
    return lambda x, y, z: b if max(abs(x), abs(y - 10)) < r and abs(x) + abs(y - 10) < 2 * r - 1 else None


def wspolne(skora, pas_d, pas_g, ucho, zamek, ozdoby):
    """skora(x, y, z) → barwa kuli; pas_d, pas_g: połówki pasa i krawędzie misek; ucho: barwa uszu;
    zamek: ramka zamka; ozdoby(m): dokłada do Uszy ozdoby krainy (uszy są przed nimi)"""
    m = Kapsula(.05, brzeg=0)
    m.kosc("Dol", "", (0, .5, 0)).kosc("KrawD", "Dol", (0, .5, 0)).kosc("Gora", "Dol", (0, .5, .59)).kosc("KrawG", "Gora", (0, .5, 0))
    m.kosc("Uszy", "Gora", (0, .5, 0)).kosc("Skobel", "Gora", (0, .74, -.60)).kosc("Zar", "Dol", (0, .475, 0), neon=True)
    for k, y0, y1, srodek in (("Dol", 0, 10, (8, 10)), ("Gora", 10, 20, (10, 14))):  # płytka misa: tyle widać z kamery gracza
        m.bryla(k, lambda x, y, z: skora(x, y, z) if kula(x, y, z) and not (srodek[0] < y < srodek[1] and kolo(x, z, 64)) else None, -10, 10, y0, y1, -10, 10)
    for k, y, d, brzeg in (("Dol", 9, 1, pas_d), ("Gora", 10, -1, pas_g)):  # krawędź w barwie pasa, bo leżą równo
        for p in m.pola[k]:
            if p[1] == y:
                m.sciany[k][p, (0, d, 0)] = brzeg
        for p in list(m.pola[k]):  # ścianki misy od środka
            for q in KIER:
                s = tuple(e + f for e, f in zip(p, q))
                if s not in m.pola[k] and kolo(s[0] + .5, s[2] + .5, 64) and (8 <= s[1] < 10 if k == "Dol" else 10 <= s[1] < 14):
                    m.sciany[k][p, q] = CZEKO
    def pas(barwa):
        return lambda x, y, z: barwa if kolo(x, z, 128) and not kolo(x, z, 64) else None
    m.bryla("KrawD", pas(pas_d), -12, 12, 8, 10, -12, 12).bryla("KrawG", pas(pas_g), -12, 12, 10, 12, -12, 12)
    m.bez["KrawD"] = m.bez["KrawG"] = lambda p, d: not d[1] and kula(p[0] + d[0] + .5, p[1] + .5, p[2] + d[2] + .5)  # wewnętrzna strona pasa leży na kuli
    ozdoby(m)
    for a, b, c, d in ((3, 8, 16, 19), (4, 8, 19, 21), (5, 7, 21, 22)):  # uszy
        for q in ((a, b), (-b, -a)):
            m.bryla("Uszy", lambda x, y, z: None if x * x + (y - 10) ** 2 + z * z < 81 else ucho, q[0], q[1], c, d, -2, 1)
    for u in (-7, 4):
        m.obraz("Uszy", "przod", u, 20, [".r.", "rrr", "rrr"], {"r": ROZOWE_UCHO})
    m.bryla("Skobel", osmiokat(4, zamek), -5, 5, 5, 15, -13, -11).bryla("Skobel", osmiokat(3, ZLOTY), -5, 5, 5, 15, -14, -13)
    m.naklejka("Skobel", "przod", -2.66, 11.7, -14, ["....kk..kk....", "....kk..kk....", "kk..kk..kk..kk", "kk..........kk", "kk...kkkk...kk", "....kkkkkk....", "...kkkkkkkk...", "..kkkkkkkkkk..", "...kkkkkkkk..."], {"k": (CZEKO, 3)}, .38)
    m.bryla("Zar", lambda x, y, z: "FFFFFF" if kolo(x, z, 64) else None, -8, 8, 9, 10, -8, 8)
    return m


def zapisz(m, id_):
    return m.zwierzak(id_, wys=1.1, r=.6, zakres=1.3)


def plaskie(m, k, wiersze, klucz, x, y, z, gr=1, lustro=False):
    """rzeźba z obrazka stojąca przodem do widza: x, y lewy górny róg (patrzącego; x rośnie w jego prawo), z: pierwsza warstwa, gr: grubość"""
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w):
            if zn != ".":
                a = -(x + c) - 1
                m.pudlo(k, klucz[zn], a, a + 1, y - r, y - r + 1, z, z + gr)
                if lustro:
                    m.pudlo(k, klucz[zn], -a - 1, -a, y - r, y - r + 1, z, z + gr)


def zeby(x, z, t):  # t: o ile kostek zwisa kolejny ząb brzegu wieka (co dwie kostki po obwodzie); 0: przerwa, w której widać dolny pas
    i, j = math.floor(x / 2), math.floor(z / 2)
    return t[(i if abs(j + .5) > abs(i + .5) else j + 1) % len(t)]


def zwisa(m, barwa, t):
    """Brzeg wieka zachodzi zębami na dolny pas. Po otwarciu zęby idą w górę z wiekiem, a w dolnym pasie zostają po nich wręby."""
    for p in [p for p in m.pola["KrawD"] if 10 - p[1] <= zeby(p[0] + .5, p[2] + .5, t)]:
        del m.pola["KrawD"][p]
    m.bryla("KrawG", lambda x, y, z: barwa if 10 - y < zeby(x, z, t) and kolo(x, z, 128) and not kolo(x, z, 64) and (y > 8 or not kula(x, y, z)) else None, -12, 12, 5, 10, -12, 12)


KWIAT = [".pp.", "pssp", "pssp", ".pp."]


def trawa():
    """Zielone wieko, z którego trawa zwisa na kremową miskę, między uszami czterolistna koniczyna na łodydze, z boku stokrotka i malinowy kwiat."""
    def ozdoby(m):
        m.pudlo("Uszy", KONICZ, -1, 1, 18, 27, -1, 1)
        plaskie(m, "Uszy", [".jjj..jjj.", "jjjj..jjjj", "jjjj..jjjj", "jjjjggjjjj", "...gggg...", "...gggg...", "jjjjggjjjj", "jjjj..jjjj", "jjjj..jjjj", ".jjj..jjj."], {"g": KONICZ, "j": (MURAWA, .6)}, -5, 31, -2, 2)
        plaskie(m, "Uszy", KWIAT, {"p": PLATKI, "s": SRODEK}, -10, 16, -8, 2)
        plaskie(m, "Uszy", KWIAT, {"p": MALINA, "s": SRODEK}, 6, 18, -7, 2)
    m = wspolne(lambda x, y, z: MURAWA if y > 10 else KREMOWY, KREMOWY, KONICZ, KONICZ, CZEKO, ozdoby)
    zwisa(m, KONICZ, (3, 0, 2, 0))
    return zapisz(m, "kapsula_trawa")


def pustynia():
    """Wieko w turkusowe i piaskowe pasy, miska z warstw piasku i cegły, granatowy pas i uszy, za uszami schodkowa piramida, a po bokach zamka rozłożone skrzydła skarabeusza."""
    def warstwy(x, y, z):
        if y > 10:  # pasy jak na chuście faraona
            return TURKUS if (y - 10) % 4 < 2 else PIASEK_K
        return CEGLA if 4 < y < 6 or y < 2 else PIASEK_K
    def ozdoby(m):
        for r, y, h, b in ((6, 17, 3, CEGLA), (4, 20, 3, CEGLA), (2, 23, 3, CEGLA), (1, 26, 1, SRODEK)):
            m.pudlo("Uszy", b, -r, r, y, y + h, 4 - r, 4 + r)
        plaskie(m, "Uszy", ["...ggggg", "..gttttt", "ggtttttt", "gtttttt.", "ttllll..", "llll...."], {"g": LAZUR, "t": TURKUS, "l": SRODEK}, 5, 17, -11, 1, lustro=True)
    m = wspolne(warstwy, LAZUR, LAZUR, LAZUR, LAZUR, ozdoby)
    return zapisz(m, "kapsula_pustynia")


def candy():
    """Cukierek w papierku: skręcone końce po bokach, różowe wieko z posypką, lukier spływający na miskę w paski, a między uszami kleks śmietany z wisienką."""
    def ozdoby(m):
        for r, y, h in ((4, 18, 2), (3, 20, 2), (2, 22, 1)):
            m.pudlo("Uszy", LUKIER, -r, r, y, y + h, -r, r)
        m.pudlo("Uszy", WISNIA, -1, 1, 23, 25, -1, 1)
        plaskie(m, "Uszy", ["....gww", "...ggww", ".wwggw.", "wwwggww", "wwwggww", ".wwggw.", "...ggww", "....gww"], {"g": GUMA, "w": LUKIER}, 9, 18, -1, 2, lustro=True)
    m = wspolne(lambda x, y, z: GUMA if y > 10 else LUKIER if 4 < y < 6 or 2 > y > 1 else WRZOS, MIETA, LUKIER, WRZOS, WRZOS, ozdoby)
    zwisa(m, LUKIER, (3, 0, 2, 0))
    for i, (u, v) in enumerate(((-7, 13), (-4, 16), (-1, 17), (2, 15), (5, 13), (6, 15), (-7, 15), (0, 15), (3, 17), (-3, 14))):
        m.obraz("Gora", "przod", u, v, ["pp"] if i % 2 else ["p", "p"], {"p": POSYPKA[i % 3]})
    return zapisz(m, "kapsula_candy")


WSZYSTKIE = {"trawa": trawa, "pustynia": pustynia, "candy": candy}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
