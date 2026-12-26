# -*- coding: utf-8 -*-
"""Supernova Lion z kostek: ogromna głowa lwa (głowa, żuchwa, kołnierz), promienie grzywy, długie promienie supernowej, tarcza gwiazdy, iskra i planetki.
python -B modele/skille/lew.py  → zrodla/pojedynek/Ataki/lew/DaneLwa.luau (głowa) i DaneGwiazdy.luau (reszta)
Świeci tylko mała część: oczy i znak na czole, zewnętrzna warstwa promieni, jedna trzecia belek, środek gwiazdy i iskra. Reszta to zwykłe klocki z cieniem,
bo w Studio neon z bloomem zlewa jasne ściany w jedną plamę. Dlatego w neonie nie ma też dużych białych ani jasnożółtych ścian.
Lew: przód −Z, zero w środku grzywy, tuż za twarzą. Promienie stoją nasadą w zerze i rosną w +Y, płaską stroną do −Z; tarcza i iskra patrzą w −Z.
Rozkłada je dookoła głowy i zapala Strzal.luau (tam są też wielkości na boisku)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lew")
K = 0.1  # dziesięć kostek to jednostka
# od światła do cienia; barwy z arkuszy mix13 (kafel), mix14 (baner) i mix15 (rząd 5)
ZLO = ["FFEBB0", "FFD05C", "FFB430", "FF9820", "F27818", "CC561A"]  # o ton cieplejsze niż na arkuszu: zwykły żółty wychodzi w Roblox zielonkawo, a krem szaro
MAL = ["FFC4DC", "FF7DB4", "F43F8E", "CF2374", "96175F", "5E1048"]
KRE = ["FFF8EA", "FFEBCB", "FFDAA6", "FFC088", "EE9678", "B45A70"]
OGN = ["FFDC8C", "FFB840", "FF9826", "F87022", "D64A2A", "9A263A"]
CIEN, CZERN, PASZCZA, GARDLO = "8E2C22", "2C0C38", "7C1450", "3E0A3C"
LICO = {(0, 0, -1): 1.0, (0, 1, 0): 1.0, (1, 0, 0): .80, (-1, 0, 0): .86, (0, 0, 1): .74, (0, -1, 0): .66}


class Swieci(Woksele):
    """Kości z neonem nie łapią światła, więc każda ich ściana dostaje własny ton (cień złota idzie w malinę: zieleń gaśnie pierwsza). Reszta jak zwykle."""
    def czworokaty(self, k):
        if k not in self.neon:
            return super().czworokaty(k)
        w = []
        for r, d, kol in super().czworokaty(k):
            x, c = LICO[d], _rgb(kol)
            p = (.45, 1.7, 1.1) if c[0] > 200 and c[2] < 150 else (.8, 1.25, .7)
            w.append((r, d, _hex(tuple(q * x ** e for q, e in zip(c, p)))))
        return w


# ================================================================ GŁOWA
m = Swieci(K)


def kosc(n, rodzic, x, y, z, neon=False):
    m.kosc(n, rodzic, (x * K, y * K, z * K), neon=neon)


kosc("Glowa", "", 0, 0, 0)
kosc("Oczy", "Glowa", 0, 0, 0, True)  # świecące: oczy i znak gwiazdy na czole
G = "Glowa"
KL = {"L": ZLO[1], "l": ZLO[0], "G": ZLO[2], "O": ZLO[3], "D": ZLO[4], "d": ZLO[5], "B": CIEN, "K": CZERN, "W": "FFFFFF", "w": "FFC23A", "C": KRE[1], "c": KRE[2], "e": KRE[3], "N": "D8274E", "n": "8C1240", "S": "FFB62A", "s": MAL[2]}
# lewa połowa twarzy od ucha do środka (druga w lustrze): barwa i jak daleko wystaje do przodu; pierwszy wiersz to y = 12
TWARZ = [
    ("......OGGLLl", "......233444"),
    ("....OOGGLLlS", "....23444555"),
    ("...OOGGLLLSS", "...344555556"),
    ("..OOGGGLLGLS", "..3445555566"),
    ("..OGGGGLLGGL", "..3455566666"),
    ("..OGBBGGLLGD", "..3477766667"),
    ("..OGBBBBGGGD", "..3488887777"),
    ("..OGKBBBBBGL", "..3458888898"),
    ("..OGKwWBBBBL", "..3456688889"),
    ("..OGGKwWWKBL", "..345566679a"),
    (".OGGGOKWWKOL", ".334555669ab"),
    (".OGGGGOKKOLL", ".33455557abb"),
    (".OGGGGGGOLLL", ".3345555 9bc".replace(" ", "8")),
    (".OOGGGGOLNNN", ".33445568cee"),
    ("..OOGGOLLLNN", "..3344 7bcde".replace(" ", "6")),
    ("..DOOGLLlLLn", "..3345 bcddc".replace(" ", "9")),
    ("..DDOGLOLOLn", "..2334 bcddc".replace(" ", "9")),
    ("...DDOCCCCCn", "...233 bcccb".replace(" ", "9")),
    ("....DDcCCCCc", "....23 abbba".replace(" ", "8")),
]
Y0 = 12
for i, (kol, gl) in enumerate(TWARZ):
    assert len(kol) == 12 and len(gl) == 12, (i, kol, gl)
    y = Y0 - i
    for j in range(12):
        if kol[j] == ".":
            continue
        g = int(gl[j], 16)
        tyl = 5 if y < 10 and j > 2 else 4 if j > 1 else 2
        for x in (j - 12, 11 - j):
            for z in range(-g, tyl):  # boki głowy: ukośne pasma sierści, ku tyłowi ciemniejsze
                pas = (z - y // 2) % 5 < 2
                if z == -g and kol[j] in "WwS":
                    m.pola["Oczy"][x, y, z] = KL[kol[j]]
                    continue
                m.pola[G][x, y, z] = CZERN if kol[j] in "Ww" else KL[kol[j]] if z < -g + 2 else ZLO[2 if pas and z < 0 else 3] if y > 3 else ZLO[3 if pas or z < -4 else 4] if y > -3 else OGN[3 if pas else 4]
# podniebienie i gardło: ciemne tło dla piłki w paszczy
m.maluj(G, PASZCZA, lambda x, y, z: y < -6 and abs(x) < 5 and -9 < z)
m.pudlo(G, GARDLO, -5, 5, -15, -6, -1, 3)
m.pudlo(G, PASZCZA, -3, 3, -12, -7, -2, -1)
for s in (-1, 1):
    def p(kos, barwa, x0, x1, *r):
        m.pudlo(kos, barwa, *((x0, x1) if s > 0 else (-x1, -x0)), *r)
    p(G, KRE[0], 3, 5, -9, -6, -11, -9)  # górne kły
    p(G, KRE[0], 4, 5, -11, -9, -11, -9)
    p(G, KRE[1], 5, 6, -8, -6, -8, -5)
    p(G, KRE[0], 1, 2, -7, -6, -11, -10)
    # uszy: zaokrąglone, z ciemnym wnętrzem i malinowym środkiem
    for r, w in enumerate((".OOGG.", "OGGGGG", "OGBBGG", "OBssBG", "OBssBG", "OGBBGO", ".OGGO.")):
        for q, zn in enumerate(w):
            if zn != ".":
                x = 7 + q if s > 0 else -8 - q
                gl = 1 if zn in "Bs" else 2
                for z in range(-gl, 1 if zn == "O" else 2):
                    m.pola[G][x, 15 - r, z] = KL[zn]
# żuchwa: kremowy pysk od spodu, język, dolne kły i broda, która zwęża się w szpic
kosc("Zuchwa", G, 0, -6, 2)
Z = "Zuchwa"
for z in range(-11, 3):
    hw = 3 if z < -10 else 4 if z < -7 else 6
    m.pudlo(Z, KRE[2] if z < -7 else ZLO[3] if z < -2 else ZLO[4], -hw, hw, -10, -7, z, z + 1)
m.maluj(Z, PASZCZA, lambda x, y, z: y > -8 and abs(x) < 4 and z > -9.6)
m.pudlo(Z, "FF5A96", -2, 2, -7, -6, -9, -2)  # język
m.pudlo(Z, "FF8AB6", -1, 1, -7, -6, -9, -6)
for s in (-1, 1):
    a = (2, 3) if s > 0 else (-3, -2)
    m.pudlo(Z, KRE[0], *a, -7, -5, -11, -9)
BRODA = [("cCCC", 5), ("cCCC", 5), ("ecCC", 5), (".ecC", 4), (".ecC", 4), ("..ec", 3), ("..ec", 3), ("...e", 2)]
for r, (w, gl) in enumerate(BRODA):
    for q, zn in enumerate(w):
        if zn != ".":
            for x in (q - 4, 3 - q):
                for z in range(-10 + r // 3, -10 + r // 3 + gl):
                    m.pola[Z][x, -11 - r, z] = KL[zn]
# kołnierz: gęste kępki tuż za twarzą, zakrywają nasady promieni; przy twarzy ciemny cień, potem ogień i złote końce
kosc("Kolnierz", "", 0, 0, 0)


def zab(x):  # trójkątne kępki 0–1
    x -= math.floor(x)
    return 1 - abs(2 * x - 1)


def warstwa(z0, z1, r0, r1, n, faza, barwy, sy=1.0):
    for x in range(-20, 20):
        for y in range(-22, 20):
            px, py = x + .5, (y + .5) * sy
            q, f = math.hypot(px, py), math.atan2(px, py)
            gr = r0 + (r1 - r0) * zab(n * f / math.tau + faza) ** .8
            if q < 7.5 or q > gr:
                continue
            u = (q - 8.5) / (gr - 8.5)
            c = barwy[max(0, min(len(barwy) - 1, int(u * len(barwy))))]
            for z in range(z0, z1):
                m.pola["Kolnierz"][x, y, z] = c


warstwa(0, 2, 10.6, 13.6, 14, .5, [CIEN, CIEN, OGN[4], OGN[3], OGN[2]], .94)
warstwa(2, 4, 11.6, 15.6, 14, 0, [CIEN, CIEN, OGN[4], OGN[3], ZLO[4], ZLO[3]], .94)

# ================================================================ PROMIENIE, SUPERNOWA, GWIAZDA, ISKRA, PLANETY
g = Swieci(K)


def nowa(n, neon=False):
    g.kosc(n, "", (0, 0, 0), neon=neon)
    return n


def promien(n, dl, w, zgiecie, pal, grz=2, neon=False):
    """Kosmyk grzywy: szeroka nasada, ostry czubek, lekki łuk. Lewy brzeg jasny, prawy ciemny, środek o jedną kostkę wyżej, czubek rozgrzany."""
    nowa(n, neon)
    for y in range(dl):
        u = (y + .5) / dl
        sr = zgiecie * u ** 1.8
        hw = w * (1 - u) ** .72 * min(1, .72 + 2.2 * u)
        a, b = math.floor(sr - hw + .5), max(math.floor(sr - hw + .5) + 1, math.ceil(sr + hw - .5))
        for x in range(a, b):
            v = (x - a + .5) / (b - a)
            t = 1 if v < .30 else 2 if v < .66 else 3
            t += 1 if u < .22 else 0
            t -= 1 if u > .74 else 0
            gr = grz if b - a < 4 or v < .22 or v > .80 else grz + 1
            for z in range(-gr, 1):
                g.pola[n][x, y, z] = pal[max(0, min(5, t))]


promien("Zloty1", 16, 4.6, 3.0, ZLO)
promien("Zloty2", 14, 4.3, -2.8, ZLO)
promien("Ognisty1", 20, 4.4, -3.6, OGN)
promien("Ognisty2", 18, 4.2, 3.4, OGN)
# w zewnętrznej warstwie świeci co drugi kosmyk, w środkowej co trzeci. Barwy ciemniejsze i nasycone, bez bieli
MALN = ["FF6AA2", "F43484", "DE1F6C", "BE1660", "8E1250", "661044"]
ZARN = ["FFC63C", "FFA41C", "F88210", "E4600E", "B8401A", "84263A"]
promien("Malina1", 26, 4.0, 3.6, MALN, 2, True)
promien("Malina2", 23, 3.8, -3.4, MAL, 2)  # zwykła: rozdziela świecące
promien("Zar1", 22, 3.6, 2.6, ZARN, 2, True)

# długie promienie supernowej: od środka coraz szersze, na końcu rwą się na klocki
for n, pal, dl, w0, w1 in (("Belka1", ZARN, 44, 1.0, 3.2), ("Belka2", MALN, 38, 1.0, 2.6), ("Belka3", ZLO, 40, 1.0, 2.8)):
    nowa(n, n != "Belka3")  # złote są zwykłe i rozdzielają świecące
    kol = [pal[0], pal[0], pal[1], pal[1], pal[2], pal[2], pal[3], pal[4]]
    for y in range(4, dl):
        u = y / dl
        hw = max(1, round(w0 + (w1 - w0) * u))
        for x in range(-hw, hw):
            if u > .80 and (x // 2 + y // 3) % 2 and abs(x) > 0:
                continue
            c = kol[min(7, int(u * 8))]
            if x == hw - 1 and u > .3:
                c = kol[min(7, int(u * 8) + 1)]
            for z in (-1, 0):
                g.pola[n][x, y, z] = c

# tarcza gwiazdy (na ekranie tylko 0,6–1,2 s i 11,3–12,0 s): mały kremowy rdzeń, złoto, pomarańcz, brzeg z ognia i maliny; przejścia w szachownicę 2 × 2
RDZEN = [(2.4, KRE[0]), (4.2, "FFD44A"), (6.6, "FF9E18")]
BRZEG = [(8.0, "FF9A1A"), (9.6, "F26418"), (11.6, "E42C78"), (12.6, "A81A60")]
nowa("Slonce", True)
nowa("Korona", True)  # brzeg tarczy i rzadkie klocki wokół niej; kręci się osobno
for x in range(-14, 14):
    for y in range(-14, 14):
        a, b_ = abs(2 * (x // 2) + 1), abs(2 * (y // 2) + 1)  # klocki 2 × 2
        r = max(math.hypot(a, b_), .69 * (a + b_)) + (.8 if (x // 2 + y // 2) % 2 else 0)
        for k, lista in (("Slonce", RDZEN), ("Korona", BRZEG)):
            if r < (6.6 if k == "Slonce" else 99) and not (k == "Korona" and r < 6.6):
                for i, (gr, c) in enumerate(lista):
                    if r < gr:
                        for z in range(-(4 - i) if k == "Slonce" else -(3 - i), 1):
                            g.pola[k][x, y, z] = c
                        break
for i in range(28):
    a = math.tau * i / 28
    for q, c in ((14.0, "FF8A1C" if i % 2 else None), (16.2, "E42C78" if i % 4 == 2 else None), (16.2, "FFB82C" if i % 4 == 0 else None)):
        if c:
            x, y = round(q * math.sin(a)), round(q * math.cos(a))
            g.pudlo("Korona", c, x - 1, x + 1, y - 1, y + 1, -1, 1)

# iskra: czteroramienna gwiazdka z pikseli, ciepły środek
nowa("Iskra", True)
for y, w in enumerate(["...o...", "...y...", "..oyo..", "oyywyyo", "..oyo..", "...y...", "...o..."]):
    for x, zn in enumerate(w):
        if zn != ".":
            for z in range(-2 if zn == "w" else -1, 1 if zn == "o" else 2):
                g.pola["Iskra"][x - 3, 3 - y, z] = {"w": KRE[1], "y": "FFB428", "o": "F27A14"}[zn]
g.kosci[-1] = ("Iskra", "", (.05 * 1, .05, 0))
for i, pal in enumerate((ZLO, MAL, KRE)):  # planetki z banera
    n = nowa("Planeta%d" % (i + 1))
    g.bryla(n, lambda x, y, z: pal[1 if y - .5 * x > 1.6 else 2 if y - .5 * x > -1 else 3] if max(math.sqrt(x * x + y * y + z * z), .62 * (abs(x) + abs(y) + abs(z))) < 3.15 else None, -4, 4, -4, 4, -4, 4)

if __name__ == "__main__":
    for x, n in ((m, "DaneLwa"), (g, "DaneGwiazdy")):
        pl = os.path.join(CEL, n + ".luau")
        tr = x.model(n, plik=pl)
        s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/lew.py (kostki)")
        open(pl, "w", encoding="utf-8", newline="\n").write(s)
        print(n, "trójkątów", tr, "znaków", len(s), {k: 2 * len(x.czworokaty(k)) for k, _, _ in x.kosci})
