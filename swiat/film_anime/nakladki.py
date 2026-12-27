# -*- coding: utf-8 -*-
"""Warstwa 2D filmu anime: naloz(obraz, maska, f) → gotowa klatka. Składa zloz.py, czas co do klatki jest w scenariusz.py.
obraz: uint8 1920 × 1080 × 3 (RGB) albo None (scena „tytul”), maska: ta sama wielkość (czerwony = krycie postaci, zielony = piłka i efekty, niebieski = kreska) albo None, f: klatka FILMU. Bez stanu między klatkami: każdą można policzyć osobno.
Tu są napisy do kwestii. Reszta: nakladki_dzwieki.py (onomatopeje, linie, klatki uderzenia), nakladki_liczby.py (liczby i napisy z gry), nakladki_sceny.py (plansze i tła rysowane w całości), nakladki_koniec.py (od mamy do „ciąg dalszy nastąpi”), a pod spodem nakladki_pismo.py (litery), nakladki_tusz.py (pędzel, raster, papier) i nakladki_os.py (oś czasu)."""
import numpy as np
import nakladki_pismo as P
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import OS, Klatka, glosno, los, wali
import nakladki_dzwieki  # noqa: F401  (rejestrują swoje klatki)
import nakladki_liczby  # noqa: F401
import nakladki_sceny
import nakladki_koniec  # noqa: F401
polacz = nakladki_sceny.polacz
ZATRZYMANE = {**{f: 573 for f in range(574, 582)}, 368: 367, 745: 744, 746: 744, 747: 744}  # klatka filmu → klatka, z której bierze się obraz: stopklatka przy przedstawieniu gołębia, klatki uderzenia trzymają pozę
NAPISY = []


def nap(id, od, do, wiersze, x=500, y=1300, szer=860, wys=None, font="anton", styl="bialy", kat=0.0, jp=None, pochyl=0.0, przerwa=0.24, drzy=0, sila=0.34, odst=0.26, za=False):
    """wiersze: [[(klatka, słowo[, styl]) …][, wysokość liter] …]; bez wysokości wiersz wypełnia całą szerokość (najwyżej „wys”). y: środek całego bloku.
    jp: (tekst, klatka od, klatka do, em, font[, x, y, "pion"]): bez miejsca wiersz staje tuż nad angielskim, kolumna trzyma się górą w (x, y); drzy: drżenie liter tym mocniejsze, im głośniejszy głos"""
    w = [(q[0], q[1]) if isinstance(q, tuple) else (q, wys) for q in wiersze]
    NAPISY.append(dict(id=id, od=od, do=do, wiersze=w, x=x, y=y, szer=szer, font=font, styl=styl, kat=kat, jp=jp, pochyl=pochyl, przerwa=przerwa, drzy=drzy, sila=sila, odst=odst, za=za))


# mem z początku roku: zdanie nad górą i pod pingwinem, duże od pierwszej klatki
nap("g01", 0, 48, [[(0, "EVERYONE"), (0, "THOUGHT")]], y=290, szer=880, jp=("誰もが、迷子だと思っていた。", 3, 42, 54, "mincho"))
nap("g01", 6, 48, [[(6, "HE"), (8, "WAS"), (12, "LOST.")]], y=1352, szer=760, sila=0.4)
nap("g02", 52, 72, [[(53, "HE"), (57, "WASN'T.", "czerw")]], y=1310, jp=("違う。", 52, 58, 80, "mincho"))
nap("g03", 77, 108, [[(77, "A"), (79, "GORILLA", "czerw")]], y=1290, jp=("ゴリラが、", 78, 92, 62, "mincho"))
nap("g03", 108, 132, [[(108, "STOLE"), (111, "HIS"), (114, "MOM.", "czerw")]], y=1352, jp=("ママをさらったのだ。", 108, 124, 62, "mincho"))
nap("g04", 170, 204, [[(170, "POWER…"), (181, "2?!", "potwor2")]], y=316, szer=860, font="reggae", styl="potwor", drzy=7, jp=("パワー、ツー？！", 170, 187, 54, "reggae"))
nap("g05", 268, 288, [[(268, "I'LL")], [(271, "TAKE"), (275, "IT")]], x=290, y=330, szer=440, wys=132, pochyl=0.12, jp=("あとは、", 268, 278, 54, "mincho"))
nap("g05", 288, 309, [[(288, "FROM"), (292, "HERE.", "czerw")]], y=1310, szer=800, pochyl=0.12, jp=("俺に任せろ。", 288, 302, 58, "mincho"))
nap("g07", 382, 396, [[(383, "WEAK.")]], y=1300, wys=170, font="reggae", styl="potwor", drzy=8, jp=("弱い。", 382, 388, 72, "reggae"))
nap("bruh", 411, 420, [[(411, "bruh.")]], x=296, y=560, wys=48, styl="maly", font="daruma", sila=0.0)
nap("g08", 420, 468, [([(420, "IN"), (421, "THIS"), (422, "TOWN,")], 76), ([(427, "NOBODY"), (431, "IS"), (433, "LOCKED"), (437, "IN")], 76), ([(446, "EXCEPT", "czerw"), (450, "ME.", "czerw")], 112)], y=618, pochyl=0.12, odst=0.28, jp=("本気なのは、俺だけか。", 424, 462, 44, "mincho"))
nap("g09", 589, 600, [[(589, "USE"), (591, "IT.")]], y=1330, wys=130, styl="suchy", jp=("使え。", 589, 594, 56, "mincho"))
nap("g10", 640, 666, [[(641, "RED", "czerw"), (651, "YARN…")]], y=1318, pochyl=0.12, wys=140, jp=("赤い毛糸。", 640, 660, 58, "mincho"))
nap("g11", 670, 696, [[(671, "BLUE", "nieb"), (680, "YARN…")]], y=1318, pochyl=0.12, wys=140, jp=("青い毛糸。", 670, 690, 58, "mincho"))
nap("g12", 700, 732, [[(703, "TOGETHER…", "fiol")]], y=1366, pochyl=0.12, wys=112)  # po japońsku mówią tu wielkie znaki w tle
nap("g13", 737, 742, [[(737, "…meow.")]], y=1326, wys=44, styl="maly", font="daruma", sila=0.0)
nap("g14", 818, 840, [[(818, "1", "potwor2"), (825, "SHORT!")]], y=1346, wys=154, font="reggae", styl="potwor", drzy=8, jp=("1、足りない！", 818, 832, 56, "reggae"))
nap("g16", 878, 888, [[(878, "…2?")]], x=800, y=1088, wys=80, font="reggae", styl="potwor", drzy=5, sila=0.1)
nap("g18", 967, 985, [[(967, "MOM!")]], y=338, wys=170, font="daruma", styl="maly", drzy=5, jp=("ママーっ！", 967, 978, 68, "potta"))
nap("g19", 1134, 1158, [[(1134, "…WHERE'S"), (1141, "DAD?")]], y=1356, wys=108, font="daruma", styl="maly", przerwa=0.5, jp=("…パパは？", 1134, 1144, 56, "potta", 790, 1248, "poziom"))
P.STYLE["nieb"] = dict(P.STYLE["czerw"], g=(96, 178, 255), d=(30, 98, 238))
P.STYLE["fiol"] = dict(P.STYLE["czerw"], g=(196, 140, 255), d=(132, 58, 240))
P.STYLE["potwor2"] = dict(P.STYLE["potwor"], g=(255, 226, 90), d=(255, 168, 40))


@pam
def _wiersz(font, szer, wys, przerwa, slowa):  # → wysokość liter i miejsca słów
    w1 = [P.szer_slowa(t, font, 100) for t in slowa]; s1 = sum(w1) + przerwa * 100 * (len(slowa) - 1); w = min(wys or 230, 100 * szer / s1); k = w / 100; x, m = -s1 * k / 2, []
    for q in w1:
        m.append((x, q * k)); x += q * k + przerwa * w
    return round(w), m


@pam
def japonski(tekst, font, em, uklad, ile):  # pierwsze „ile” znaków japońskiego napisu → duszek całej wielkości (miejsce nie skacze, gdy znaków przybywa)
    S = 2; e = em * S; calosc = tekst; tekst = tekst[:ile]
    if uklad == "pion":
        A = P.litery_pion(calosc, font, e); m = np.zeros_like(A); q = P.litery_pion(tekst, font, e); m[:q.shape[0]] = q[:m.shape[0]]
    else:
        kr = lambda z: 0.52 if z in "、。" else 1.0
        A = np.zeros((int(e * 1.5), int(e * (sum(map(kr, calosc)) + 0.6))), np.uint8); m = A; x = e * 0.3
        for z in tekst:
            g, a, b, _ = P.glif(font, z, e)
            if g is not None: P._dodaj(m, g, x + a, e * 1.12 + b)
            x += e * kr(z)
    m = P.postrzep(m, e * 0.010, e * 0.5, e * 0.007, 5); o = P.obwodka(m, e * 0.125, 3, 0.12)
    return P.zloz([(P.wyciagnij(o, 0, e * 0.05), TUSZ), (m, BIEL)], S)


def rysuj_napis(k, n):
    f = k.f; wys, bloki = [], []
    for w, wy in n["wiersze"]:
        h, m = _wiersz(n["font"], n["szer"], wy, n["przerwa"], tuple(q[1] for q in w)); wys.append(h); bloki.append(m)
    odst = n["odst"] * min(wys); y = n["y"] - (sum(wys) + odst * (len(wys) - 1)) / 2; gora = y; kr = k.wyj(n["do"]); lista = []; za = k.za() if n["za"] else None
    gl = glosno(n["id"], f) if n["drzy"] else 0
    for (w, _), h, m in zip(n["wiersze"], wys, bloki):
        for nr, (q, (x, sz)) in enumerate(zip(w, m)):
            e = f - q[0]
            if e >= 0:
                ob, li, dx, dy, _ = P.slowo(q[1], n["font"], h, q[2] if len(q) > 2 else n["styl"], (f // 3) % 3 + 11 * nr, n["pochyl"]); X, Y = n["x"] + x + sz / 2, y + h / 2
                if n["drzy"]:
                    r = los(f, nr, 31).normal(size=2) * n["drzy"] * (0.2 + gl); X += r[0]; Y += r[1]
                si = max(0.05, min(n["sila"], 2 * n["przerwa"] * h / sz if nr else 9, 2 * min(X - 16, 1064 - X) / sz - 1))  # wejście nie przykrywa poprzedniego słowa i nie wychodzi za kadr
                lista.append((ob, li, X, Y, (wali(e, si) if f else 1.0) * (1 + 0.05 * gl), ((sz / 2 - dx) / ob.shape[1], (-h / 2 - dy) / ob.shape[0])))
        y += h + odst
    for nr in (0, 1):
        for q in lista:
            wklej(k.ob, q[nr], q[2], q[3], q[4], None, n["kat"], kr, za, q[5])
    if n["jp"] and f >= n["jp"][1]:
        t, a, b, em, fo = n["jp"][:5]; ile = min(len(t), 1 + int((f - a) * len(t) / max(1, b - a))); x, y, uk = n["jp"][5:] or (n["x"], gora - 0.17 * wys[0] - 0.62 * em, "poziom")
        wklej(k.ob, japonski(t, fo, em, uk, ile), x, y, kryje=kr, trzymaj=(0.5, 0) if uk == "pion" else (0.5, 0.5))


def naloz(obraz, maska, f):
    k = Klatka(obraz, maska, f)
    for od, do, _, fun in KOLEJKA:
        if od <= f < do:
            fun(k)
    for n in NAPISY:
        if n["od"] <= f < n["do"]:
            rysuj_napis(k, n)
    return k.ob


KOLEJKA = sorted(OS, key=lambda q: q[2])
