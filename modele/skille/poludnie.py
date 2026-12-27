# -*- coding: utf-8 -*-
"""High Noon z kostek: dwa drewniane domki miasteczka (świecące okna osobno), kaktus, kula z krzaków, płyta zakurzonej ulicy i ogromne słońce.
python -B modele/skille/poludnie.py  → zrodla/pojedynek/Ataki/poludnie/{DaneMiasta,DaneKuli,DaneUlicy,DaneSlonca}.luau
Domki i słońce patrzą w −Z, zero na ziemi pod środkiem fasady. Ulica leży wierzchem w zerze. Słońce ma promień 1 i środek w zerze."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "poludnie")
DR, DR2, DR3, DR4 = "A8693C", "8A5230", "6A3C28", "4A2824"  # deski: jasne … ciemne
DACH, DACH2, BELKA = "7A3A2C", "5C2A28", "C98A50"
OKNO, OKNO2, SZYLD, SZYLD2 = "FFC648", "FF9A34", "E8B66C", "B24A2C"


def zapisz(m, nazwa, **k):
    n = m.model(nazwa, plik=os.path.join(CEL, nazwa + ".luau"), **k)
    print(nazwa, "trojkatow", n, {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


def okno(m, k, kn, x0, x1, y0, y1, z):  # rama i świecąca szyba z krzyżem ramy
    m.pudlo(k, BELKA, x0 - 1, x1 + 1, y0 - 1, y1 + 1, z - 1, z)
    m.usun(k, x0, x1, y0, y1, z - 1, z)
    m.pudlo(kn, OKNO, x0, x1, y0, y1, z - 1, z)
    s = (x0 + x1) // 2
    m.usun(kn, s, s + 1, y0, y1, z - 1, z).pudlo(k, BELKA, s, s + 1, y0, y1, z - 1, z)


def miasto():
    m = Woksele(.5)
    for n in ("DomA", "DomB", "Kaktus"):
        m.kosc(n)
    m.kosc("OknaA", "DomA", neon=True).kosc("OknaB", "DomB", neon=True)
    # DOM A: piętrowy saloon z wysoką fasadą, gankiem i szyldem z łapką
    k = "DomA"
    m.pudlo(k, DR2, -10, 10, 0, 16, 0, 11)
    for y in range(0, 16, 4):  # pasy desek
        m.maluj(k, DR, lambda x, yy, z, y=y: y + 2 <= yy < y + 4 and yy < 16)
    m.pudlo(k, DR3, -11, 11, 16, 20, 0, 2).pudlo(k, DR3, -7, 7, 20, 23, 0, 2).pudlo(k, BELKA, -8, 8, 23, 24, -1, 2)
    m.pudlo(k, BELKA, -12, -7, 20, 21, -1, 2).pudlo(k, BELKA, 7, 12, 20, 21, -1, 2)
    m.pudlo(k, SZYLD, -6, 6, 17, 22, -1, 0)
    m.obraz(k, "przod", -3, 21, [".#.##.#.", "#......#", "..####..", ".######."][0:4], {"#": SZYLD2})
    okno(m, k, "OknaA", -7, -2, 10, 14, 0)
    okno(m, k, "OknaA", 2, 7, 10, 14, 0)
    m.pudlo(k, DACH, -11, 11, 8, 9, -6, 0).pudlo(k, DACH2, -11, 11, 7, 8, -6, -5)  # daszek ganku
    for x in (-10, -4, 3, 9):
        m.pudlo(k, BELKA, x, x + 1, 0, 7, -6, -5)
    m.pudlo(k, DR3, -11, 11, 0, 1, -6, 0)
    m.pudlo(k, DR4, -2, 2, 1, 6, -1, 0).pudlo(k, BELKA, -2, 2, 6, 7, -1, 0)
    m.pudlo("OknaA", OKNO2, -8, -5, 2, 5, -1, 0).pudlo("OknaA", OKNO2, 5, 8, 2, 5, -1, 0)
    # DOM B: niższy, ze spadzistym dachem
    k = "DomB"
    m.pudlo(k, DR3, -8, 8, 0, 11, 0, 10)
    m.maluj(k, DR2, lambda x, y, z: int(y) % 4 >= 2)
    for i in range(6):
        m.pudlo(k, DR2, -8 + i + 1, 8 - i - 1, 11 + i, 12 + i, 0, 10)
        for s in (1, -1):
            a, b = (8 - i - 1, 10 - i - 1) if s > 0 else (-10 + i + 1, -8 + i + 1)
            m.pudlo(k, DACH if i % 2 else DACH2, a, b, 11 + i, 12 + i, -2, 11)
    m.pudlo(k, DACH, -2, 2, 17, 18, -2, 11)
    okno(m, k, "OknaB", -2, 3, 11, 14, 0)
    okno(m, k, "OknaB", -7, -3, 3, 7, 0)
    m.pudlo(k, DR4, 1, 5, 1, 8, -1, 0).pudlo(k, BELKA, 0, 1, 1, 9, -1, 0).pudlo(k, BELKA, 5, 6, 1, 9, -1, 0).pudlo(k, BELKA, 1, 5, 8, 9, -1, 0)
    m.pudlo(k, DR3, -9, 9, 0, 1, -4, 0).pudlo(k, DR2, -7, -4, 1, 3, -3, -1)
    m.pudlo(k, BELKA, 7, 8, 0, 8, -4, -3).pudlo(k, BELKA, 6, 7, 7, 8, -4, -3).pudlo("OknaB", OKNO, 5, 7, 5, 7, -4, -3)  # latarnia
    # KAKTUS
    k = "Kaktus"
    for d, (x, z) in enumerate(((0, 0),)):
        m.pudlo(k, "4E9A3E", -1, 1, 0, 11, -1, 1)
    m.pudlo(k, "4E9A3E", 1, 4, 4, 6, -1, 1).pudlo(k, "4E9A3E", 3, 5, 5, 9, -1, 1)
    m.pudlo(k, "4E9A3E", -4, -1, 3, 5, -1, 1).pudlo(k, "4E9A3E", -5, -3, 4, 7, -1, 1)
    m.maluj(k, "7CC84E", lambda x, y, z: z < 0 and abs(x) < 1)
    m.pudlo(k, "FF7AA8", -1, 1, 11, 12, -1, 0)
    zapisz(m, "DaneMiasta")


def kula():
    """splątane gałązki: skorupa z dziurami, ciemny środek"""
    m = Woksele(.32)
    m.kosc("Kula")
    los = random.Random(5)
    R = 5.2
    for x in range(-6, 6):
        for y in range(-6, 6):
            for z in range(-6, 6):
                d = math.dist((x + .5, y + .5, z + .5), (0, 0, 0))
                if d < 4.2:
                    m.pola["Kula"][x, y, z] = "5A3420"
                elif d < R and ((x + 2 * y) % 4 == 0 or (y - 2 * z) % 5 == 0 or los.random() < .12):
                    m.pola["Kula"][x, y, z] = "E2B066" if (x + y + z) % 3 else "B97C3E"
    zapisz(m, "DaneKuli")


def ulica():
    m = Woksele(.5, wierzch=0, spod=0, brzeg=0)
    m.kosc("Ulica")
    los = random.Random(3)
    ZIEM = ["B8794A", "C68A56", "A86A40", "D49C66"]
    m.pudlo("Ulica", "B07244", -8, 8, -1, 0, -8, 8)
    x = -8
    while x < 8:  # koleiny i smugi kurzu wzdłuż ulicy
        for z0, z1 in ((-8, los.randint(-3, 3)), (0, 8)):
            c = los.choice(ZIEM)
            for z in range(z0, z1):
                for xx in range(x, min(8, x + 2)):
                    m.sciany["Ulica"][(xx, -1, z), (0, 1, 0)] = c
        x += 2
    for _ in range(5):
        a, c = los.randint(-8, 6), los.randint(-8, 6)
        for q in ((a, c), (a + 1, c)):
            m.sciany["Ulica"][(q[0], -1, q[1]), (0, 1, 0)] = "8A5434"
    zapisz(m, "DaneUlicy")


def slonce():
    m = Woksele(1 / 18, wierzch=0, spod=0, brzeg=0)
    m.kosc("Slonce", neon=True)
    PASY = ["FFF0A0", "FFE070", "FFCE4C", "FFB43A", "FF9430", "FF742C", "FA5630"]

    def f(x, y, z):
        d = math.hypot(x, y)
        if d > 18:
            return None
        i = min(6, max(0, int((18 - y) / 36 * 7)))
        # poziome smugi chmur na tle tarczy
        if (int(y), 0) in ((-3, 0), (-4, 0)) and -14 < x < -3 or int(y) == -8 and 2 < x < 13 or int(y) == 3 and 8 < x < 18 or int(y) == -12 and -9 < x < 4:
            i = min(6, i + 2)
        return PASY[i]
    m.bryla("Slonce", f, -18, 18, -18, 18, -1, 0)
    m.pola["Slonce"] = dict(m.pola["Slonce"])
    m.kosc("Zar", "Slonce", neon=True)  # poszarpana łuna za tarczą
    los = random.Random(9)

    szum = {(i, j): los.random() for i in range(-9, 9) for j in range(-9, 9)}

    def g(x, y, z):  # kwadraty 3 × 3
        i, j = x // 3, y // 3
        d = math.hypot(i * 3 + 1.5, j * 3 + 1.5)
        if d > 22.5 or d < 14.5:
            return None
        return "F05A2C" if d < 19.5 else "D8402E" if szum[i, j] < .6 else None
    m.bryla("Zar", g, -24, 24, -24, 24, 0, 1)
    zapisz(m, "DaneSlonca")


miasto(), kula(), ulica(), slonce()
