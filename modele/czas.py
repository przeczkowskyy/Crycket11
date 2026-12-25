# -*- coding: utf-8 -*-
"""Rzeczy z kostek do strzału Zero Hour: wielki zegar w kawałkach, wskazówka-miecz, zwój złotej sprężyny, obręcz, zegarek w łapie, gołąb.
python -B modele/czas.py  → zrodla/pojedynek/Ataki/czas/DaneZegara.luau, DaneCzasu.luau i DaneZegarka.luau (każdy plik ma swój bok kostki)"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "czas")
ZL = rampa("fff6b4 ffe272 ffc640 f2a62e d08428 9c5c2c")  # złoto jaśniejsze niż na budynkach: ma być widać nocą
BRAZ = rampa("a06a42 80502f 643c26 4c2c20 3a2020 2a1820")
TURKUS = rampa("a4ecdc 62cfc0 38a39e 26747c 1d5060 163542")  # zatrzymany czas: sprężyna i obręcze, żeby złota była piłka i wskazówka
TARCZA = rampa("fffcf0 fdf0d6 f2dcb8 e0c094 c09c78 947466")
TAU = 2 * math.pi
PRZOD, TYL = (0, 0, 1), (0, 0, -1)  # lico tarczy patrzy w +Z


def los(i, k):
    x = math.sin(i * 127.1 + k * 311.7) * 43758.5453
    return x - math.floor(x)


def zapisz(m, plik):
    print(plik, m.model("", plik=os.path.join(CEL, plik + ".luau")), "trójkątów,", len(m.kosci), "części")


# ---------------------------------------------------------------- wielki zegar: promień 16,5 kostki po 0,5 studa
K = 0.5
CYFRY = {
    "1": [".#", "##", ".#", ".#", ".#", ".#"],
    "2": ["####", "...#", "...#", "####", "#...", "####"],
    "3": ["####", "...#", ".###", "...#", "...#", "####"],
    "6": ["####", "#...", "####", "#..#", "#..#", "####"],
    "9": ["####", "#..#", "#..#", "####", "...#", "####"],
}
GODZ = {12: (-4, 13), 3: (9, 2), 6: (-2, -9), 9: (-13, 2)}  # lewy górny róg napisu


def napis(n):
    zn = [CYFRY[c] for c in str(n)]
    return [".".join(z[r] for z in zn) for r in range(6)]


zeg = Woksele(K)
pola, malow, tyly = {}, {}, {}  # [kawałek][kostka] = barwa
gdzie = {}  # pole tarczy → kawałek


def do(kaw, x, y, z, b):
    pola.setdefault(kaw, {})[x, y, z] = b


for x in range(-18, 18):
    for y in range(-18, 18):
        a, b = x + .5, y + .5
        r, f = math.hypot(a, b), math.atan2(a, b) / TAU * 12 % 12  # f: godzina
        if r > 16.9:
            continue
        if r > 14.35:  # złota rama: dwanaście łuków, grubsza od tarczy
            kaw = "Rama%d" % (int(f) + 1)
            for z in (-1, 0, 1):
                do(kaw, x, y, z, (ZL, 2))
            continue
        if r > 8.0:
            q = f + 0.55 * (los(int(r), 3) - 0.5) + 0.35 * (los(y, 7) - 0.5)
            kaw = "Godz%d" % ((int(q + 0.5) - 1) % 12 + 1)
            for g, (u, v) in GODZ.items():  # napis nigdy nie pęka
                s = len(napis(g)[0])
                if u - 1 <= x <= u + s and v - 6 <= y <= v + 1:
                    kaw = "Godz%d" % g
        elif r > 3.2:
            kaw = "Srodek%d" % (int((f / 12 * 6 + 0.35 * (los(int(r), 5) - 0.5) + .3) % 6) + 1)
        else:
            kaw = "Srodek7"
        barwa = (ZL, 2) if 7.2 < r <= 8.0 else (TARCZA, 1) if r <= 7.2 else (TARCZA, 0.6)
        gdzie[x, y] = kaw
        do(kaw, x, y, 0, barwa)
        tyly.setdefault(kaw, []).append((x, y, 0))
for n, (u, v) in GODZ.items():
    for r, w in enumerate(napis(n)):
        for c, zn in enumerate(w):
            if zn == "#":
                malow[(u + c, v - r)] = (BRAZ, 1.5)
for h in range(12):  # pozostałe godziny: grube klocki
    if h % 3:
        a, b = 12.2 * math.sin(h / 12 * TAU), 12.2 * math.cos(h / 12 * TAU)
        for i in (0, 1):
            for j in (0, 1):
                malow[(round(a) - 1 + i, round(b) - 1 + j)] = (ZL, 3.4)
for kaw in sorted(pola):
    p = list(pola[kaw])
    s = [(min(q[i] for q in p) + max(q[i] for q in p) + 1) / 2 * K for i in range(3)]
    zeg.kosc(kaw, "", s)
    zeg.pola[kaw].update(pola[kaw])
    for q in p:
        if q[2] == 0 and (q[0], q[1]) in malow and kaw[0] != "R":
            zeg.sciany[kaw][q, PRZOD] = malow[q[0], q[1]]
        if (q[0], q[1], q[2] - 1) not in pola[kaw]:
            zeg.sciany[kaw][q, TYL] = (ZL, 3)


def swieci(m, *kosci, co=(0, 0, 0)):
    """świecące bryły nie mają cieniowania z woksele.py, więc tony ścianek malujemy tutaj; co: wzdłuż których osi co druga kostka jest ciemniejsza"""
    for k in kosci:
        m.neon.add(k)
        for p, (ra, t) in m.pola[k].items():
            for d in ((0, 1, 0), (0, -1, 0), (1, 0, 0), (-1, 0, 0), PRZOD, TYL):
                w = {1: 0.2, -1: 0.5}.get(d[1], 0.9 if d[0] else 0.3)  # woksele.py dodaje jeszcze ton jaśniej u góry i ciemniej u dołu
                m.sciany[k][p, d] = (ra, t + w + 0.35 * (sum(a * b for a, b in zip(p, co)) % 2))


def wzdluz(m, k, wzor, od, legenda, y0, y1):
    """płaski kształt w XZ z obrazka: wiersz = kolejna kostka od czubka (−Z) ku nasadzie, kolumny symetrycznie wokół X = 0,5 kostki"""
    s = len(wzor[0]) // 2
    for r, w in enumerate(wzor):
        for c, zn in enumerate(w):
            if zn in legenda:
                b, h = legenda[zn]
                m.pudlo(k, b, c - s, c - s + 1, y0 - h, y1 + h, od + r, od + r + 1)


# wskazówki na tarczy: ciemne, czubek w +Y tarczy, więc budowane w XZ jak miecz (czubek w −Z)
CIEMNE = {"#": ((BRAZ, 1), 0), "o": ((BRAZ, 0), 1), "g": ((ZL, 2), 1)}
zeg.kosc("Minutowa", "", (.5 * K, 0, .5 * K))
wzdluz(zeg, "Minutowa", ["...#...", "..###..", ".#####.", "..###..", "..###..", "...#...", "..###..", "...#...", "...#...", "...#...", "...#...", "..###..", "..ggg..", "..ggg..", "..ggg..", "..###..", "...#..."], -13, CIEMNE, 0, 1)
zeg.kosc("Godzinowa", "", (.5 * K, 0, .5 * K))
wzdluz(zeg, "Godzinowa", ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "..###..", "..###..", "..###..", "..###..", "..###..", "..###.."], -9, CIEMNE, 0, 1)
zapisz(zeg, "DaneZegara")

# ---------------------------------------------------------------- miecz ze wskazówki, sprężyna, obręcz: kostka 0,36
K = 0.36
c = Woksele(K)
JAS, SRE, CIE, BLA = (ZL, 2.2), (ZL, 1.8), (ZL, 3.8), (ZL, 0)
MIECZ = [
    "....a....", "....a....", "...bab...", "...bab...", "..bbabb..", "..bbabb..", "..bbabb..", "..bbabb..", "..ba.ab..", "..bbabb..", "...bab...",
    "cc.bab.cc", "ccccccccc", ".cc.d.cc.",
    "...eee...", "...ddd...", "...eee...", "...ddd...",
    "..ccccc..", ".cc...cc.", ".cc...cc.", ".cc...cc.", "..ccccc..", "....c....",
]
LEG = {"a": (BLA, 1), "b": (SRE, 0), "c": (JAS, 1), "d": (CIE, 0), "e": ((BRAZ, 0), 0)}
c.kosc("Miecz", "", (.5 * K, 0, .5 * K))
wzdluz(c, "Miecz", MIECZ, -20, LEG, 0, 1)  # środek pierścienia w zerze: tu miecz się obraca
c.kosc("Mala", "", (.5 * K, 0, .5 * K))  # godzinowa na trawie
wzdluz(c, "Mala", ["....c....", "...ccc...", "..ccccc..", ".ccccccc.", "...ccc...", "...ddd...", "...ddd...", "...ddd...", "..ccccc..", "..c...c..", "..c...c..", "..c...c..", "..ccccc.."], -11, LEG, 0, 1)

# zwój sprężyny: oś Z, promień 4,5 kostki, na jeden obrót przesuwa się o SKOK kostek; koniec jednego zwoju to początek następnego
SKOK, R = 7, 4.5
c.kosc("Zwoj")
for x in range(-8, 8):
    for y in range(-8, 8):
        a, b = x + .5, y + .5
        if abs(math.hypot(a, b) - R) < 0.66:
            q = (math.atan2(b, a) / TAU) * SKOK
            z = math.floor(q)
            for i in (0, 1):
                c.pola["Zwoj"][x, y, z + i] = (TURKUS, 1 if i else 2)
swieci(c, "Miecz", "Mala", co=(0, 0, 1))
swieci(c, "Zwoj", co=(0, 1, 0))
zapisz(c, "DaneCzasu")

# ---------------------------------------------------------------- drobne rzeczy: zegarek w łapie (lico +Z), gołąb (przód −Z), obręcz wokół piłki
K = 0.08
d = Woksele(K)
d.kosc("Zegarek")
d.kosc("Wieczko")
for x in range(-7, 7):
    for y in range(-7, 7):
        r = math.hypot(x + .5, y + .5)
        if r < 6.6:
            d.pola["Zegarek"][x, y, 0] = (ZL, 2)
            d.pola["Wieczko"][x, y, 0] = (ZL, 2 if r > 5 else 1 if r > 2.4 else 0)
            if r > 5:
                d.pola["Zegarek"][x, y, 1] = (ZL, 1)
            else:
                d.sciany["Zegarek"][(x, y, 0), PRZOD] = (BRAZ, 2) if (x in (-1, 0) and 0 <= y < 4) or (y in (-1, 0) and 0 <= x < 3) else (TARCZA, 0)
d.pudlo("Zegarek", (ZL, 3), -1, 1, 6, 8, -1, 1)
d.pudlo("Zegarek", (ZL, 2), -2, 2, 8, 9, -1, 1).pudlo("Zegarek", (ZL, 2), -2, 2, 10, 11, -1, 1).pudlo("Zegarek", (ZL, 2), -2, -1, 9, 10, -1, 1).pudlo("Zegarek", (ZL, 2), 1, 2, 9, 10, -1, 1)
B2, B3 = "FFFFFF", "E4E8F4"
d.kosc("Ptak")
d.pudlo("Ptak", B2, -2, 2, -1, 2, -5, 5).pudlo("Ptak", B2, -2, 2, 0, 4, -8, -4).pudlo("Ptak", "FFB43C", -1, 1, 1, 2, -10, -8)
d.pudlo("Ptak", B3, -1, 1, 0, 1, 5, 8).pudlo("Ptak", B3, -3, 3, 0, 1, 7, 10)
d.pudlo("Ptak", "2E2844", -2, 2, 2, 3, -7, -6)
d.kosc("Skrzydlo")  # nasada w zerze, rozpostarte w +X
d.pudlo("Skrzydlo", B2, 0, 6, 0, 1, -3, 4).pudlo("Skrzydlo", B2, 6, 10, 0, 1, -2, 4).pudlo("Skrzydlo", B3, 10, 14, 0, 1, 0, 5)
d.pudlo("Skrzydlo", B3, 0, 10, 0, 1, 4, 5)
d.kosc("Obrecz")
for x in range(-8, 8):
    for y in range(-8, 8):
        r = math.hypot(x + .5, y + .5)
        if abs(r - 6.9) < 0.6:
            d.pola["Obrecz"][x, y, 0] = (TURKUS, 1.4)
for i in range(4):
    d.kosc("Skorupa%d" % (i + 1))
for x in range(-6, 6):  # złota skorupa na piłce: osiem południków i dwa bieguny, każda ćwiartka osobno; w skillu powiększona 2,75 raza
    for y in range(-6, 6):
        for z in range(-6, 6):
            a, b, g = x + .5, y + .5, z + .5
            if 3.7 < math.sqrt(a * a + b * b + g * g) <= 5.2 and (abs(b) > 3.8 or math.atan2(g, a) / TAU * 8 % 1 < 0.52):
                d.pola["Skorupa%d" % (1 + (a > 0) + 2 * (g > 0))][x, y, z] = (ZL, 0 if abs(b) > 3.8 else 1)
swieci(d, "Obrecz", *("Skorupa%d" % i for i in range(1, 5)))
zapisz(d, "DaneZegarka")
