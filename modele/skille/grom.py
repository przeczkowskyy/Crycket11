# -*- coding: utf-8 -*-
"""Thunder Pounce z kostek: tygrys z błyskawic (14 ruchomych kości) oraz błyskawice, cięcia pazurów, odłamki i burzowa chmura.
python -B modele/skille/grom.py  → zrodla/pojedynek/Ataki/grom/DaneTygrysa.luau i DaneGromu.luau
Tygrys: przód −Z, zero w środku barków. Błyskawice stoją czubkiem w zerze i rosną w +Y, cięcia biegną z zera w prawo i w dół (Tnie…) albo w lewo i w dół (Tnij…),
odłamki leżą w XZ i biegną w −Z, chmura wisi spodem w zerze. Wielkość na boisku ustawia Strzal.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "grom")
# od światła do cienia; barwy z arkuszy mix13 (kafel) i mix15 (rząd 2)
ZOL = ["FFF6BE", "FFE562", "FFD02A", "FFB910", "F59A0A", "D9740C"]
PAS, PASJ = "2A1868", "46289C"  # pasy: granat z fioletem
BIEL_, KREM_, SZARY = "FFFFFF", "FFF3DC", "E6D6EE"
OKO, OKOJ, ROZOWY, PASZCZA, JEZYK, NOS = "22E4FF", "C8FBFF", "FFB4E0", "7A1590", "F04CC8", "3A1A72"
LICO = {(0, 1, 0): 1.0, (0, 0, -1): .97, (0, 0, 1): .93, (1, 0, 0): .90, (-1, 0, 0): .86, (0, -1, 0): .72}


class Swieci(Woksele):
    """Świecące kostki: neon nie łapie światła, więc każda ściana dostaje własny ton. Cień żółci idzie w pomarańcz: błękit i zieleń gasną pierwsze."""
    def czworokaty(self, k):
        w = []
        for r, d, kol in super().czworokaty(k):
            x, c = LICO[d], _rgb(kol)
            zolty = c[0] > 200 and c[2] < 140
            p = (.55, 1.5, 1.7) if zolty else (1.0, 1.1, .6)
            w.append((r, d, _hex(tuple(q * x ** e for q, e in zip(c, p)))))
        return w


def szum(*p):
    x = math.sin(sum(a * b for a, b in zip(p, (127.1, 311.7, 74.7)))) * 43758.5453
    return x - math.floor(x)


def zol(t):
    return ZOL[max(0, min(len(ZOL) - 1, int(t)))]


# ================================================================ TYGRYS
K = 0.1  # dziesięć kostek to jednostka
m = Swieci(K)


def kosc(n, rodzic, x, y, z):
    m.kosc(n, rodzic, (x * K, y * K, z * K), neon=True)


def pasek(z, y, gora, od, krok, skos=.45, gr=1.05, dl=(8.5, 5.0, 7.0)):
    """czy w tym miejscu jest pręga: pionowa, szeroka na grzbiecie, ku brzuchowi coraz węższa i odchylona do tyłu"""
    d = gora - y
    n = round((z - od - skos * d) / krok)
    ile = dl[n % len(dl)]
    if d > ile:
        return False
    return abs(z - od - skos * d - n * krok) < gr * (1 - .62 * d / ile)


def futro(x, y, z, gora, dol, od=0.0, krok=3.4, **q):
    if pasek(z, y, gora, od, krok, **q):
        return PAS
    u = (gora - y) / (gora - dol)  # 0 grzbiet, 1 brzuch
    if u > .80:
        return KREM_
    return zol(1.2 if u < .30 else 2.3 if u < .58 else 3.2)


def beczka(k, hw, y0, y1, z0, z1, f, sc=1.6):
    """bryła o przekroju ośmiokąta; hw, y0, y1: funkcje z; sc: jak mocno ścięte rogi"""
    def g(x, y, z):
        w, a, b = hw(z), y0(z), y1(z)
        if abs(x) > w or not a < y < b:
            return None
        s, h = (a + b) / 2, (b - a) / 2
        if abs(x) - w + abs(y - s) - h > -sc:
            return None
        return f(x, y, z)
    m.bryla(k, g, -9, 9, -9, 9, z0, z1)


# ---------------------------------------------------------------- tułów: przednia część z klatką i tylna z biodrami; w pasie zachodzą na siebie
kosc("Tulow", "", 0, 0, 0)
beczka("Tulow", lambda z: 4.6 if z < 1 else 4.0, lambda z: -4.6 if z < 0 else -3.8, lambda z: 4.6 if z < 1 else 4.0, -6, 4, lambda x, y, z: futro(x, y, z, 4.6, -4.6, od=-3.6))
m.maluj("Tulow", KREM_, lambda x, y, z: z < -4 and y < 1.5 and abs(x) < 3)  # jasna pierś
for x in range(-3, 3):  # kępka na piersi
    h = (2, 3, 4, 4, 3, 2)[x + 3]
    m.pudlo("Tulow", BIEL_, x, x + 1, -1 - h // 2, 1, -7, -6)
kosc("Zad", "Tulow", 0, .6, 3)
beczka("Zad", lambda z: 3.6 if z < 4 else 4.4 if z < 11 else 3.6, lambda z: -3.4 if z < 6 else -3.0, lambda z: 3.6 if z < 4 else 4.2 if z < 11 else 3.4, 2, 13, lambda x, y, z: futro(x, y, z, 4.2, -3.4, od=-3.6 + 10.2))

# ---------------------------------------------------------------- głowa: szeroka, z postrzępionymi policzkami; staw w karku, tył głowy wchodzi w tułów
kosc("Glowa", "Tulow", 0, 2.6, -5)
HY, HZ = 1, -6  # dół głowy (y) i jej tył (z) w kostkach modelu
G = "Glowa"


def glowa(x, y, z):
    a, h = abs(x), y - HY
    if a > (6.0 if 1 < h < 8 else 5.0 if h < 9 else 4.0):
        return None
    if z < HZ - 7 and (h > 8 or a > 5):
        return None
    if a > 4.9 and h > 7 and z < HZ - 6:
        return None
    # pręgi na ciemieniu: trzy z przodu do tyłu, na bokach głowy ukośne
    if h > 7.9 and (a < 1 or (2.2 < a < 3.1 and z > HZ - 6)):
        return PAS
    if a > 4.9 and h > 2 and abs((z - HZ) + 3.6 + .5 * (h - 5)) < .8 and h < 8:
        return PAS
    return zol(1.5 if h > 6 else 2.4 if h > 3 else 3.2)


m.bryla(G, glowa, -7, 7, HY, HY + 10, HZ - 8, HZ + 1)
# twarz: pół obrazka od zewnątrz do środka, druga połowa w lustrze
O_, J, S, W, C, c, P, k_ = "o", "j", "s", "w", "C", "c", "p", "k"
POL = [
    "..jsjs",  # czoło: trzy pręgi
    ".ojsjs",
    "SSojjs",  # brew: ciemna, opada ku nosowi, stąd groźna mina
    "jSSSoo",
    "wCCSSo",  # oko
    "owCCkS",
    "oSSSwj",
    "owwwww",
    "swwwww",
    ".wwwww",
]
KL = {"o": ZOL[2], "j": ZOL[1], "s": PAS, "S": PASJ, "w": BIEL_, "C": OKO, "c": OKOJ, "k": "1A0F4A"}
m.obraz(G, "przod", -6, HY + 9, [w + w[::-1] for w in POL], KL)
# pysk
for x in range(-4, 4):
    for y in range(HY, HY + 4):
        for z in range(HZ - 11, HZ - 7):
            if (x in (-4, 3) and (y == HY + 3 or z == HZ - 11)) or (y == HY + 3 and z == HZ - 11 and x not in (-1, 0)):
                continue
            m.pola[G][x, y, z] = BIEL_ if y > HY else SZARY
m.pudlo(G, ZOL[1], -1, 1, HY + 4, HY + 5, HZ - 10, HZ - 7)  # grzbiet nosa
m.pudlo(G, NOS, -1, 1, HY + 2, HY + 4, HZ - 11, HZ - 10)
m.pudlo(G, NOS, -2, 2, HY + 3, HY + 4, HZ - 11, HZ - 10)
m.obraz(G, "przod", -4, HY + 1, ["wSwSSwSw", "wwSwwSww"], KL)
m.maluj(G, PASZCZA, lambda x, y, z: y < HY + 1 and abs(x) < 3 and HZ - 10 < z < HZ - 1)  # podniebienie
for s in (-1, 1):
    def p(kos, barwa, x0, x1, *r):
        m.pudlo(kos, barwa, *((x0, x1) if s > 0 else (-x1, -x0)), *r)
    p(G, BIEL_, 2, 4, HY - 2, HY, HZ - 11, HZ - 9)  # górne kły
    p(G, BIEL_, 2, 3, HY - 4, HY - 2, HZ - 11, HZ - 10)
    p(G, KREM_, 3, 4, HY - 1, HY, HZ - 8, HZ - 5)
    # uszy: zaokrąglone, z jasnym wnętrzem i ciemnym brzegiem
    p(G, ZOL[2], 3, 7, HY + 9, HY + 12, HZ - 4, HZ - 2)
    p(G, PAS, 4, 6, HY + 12, HY + 13, HZ - 4, HZ - 2)
    p(G, PAS, 6, 7, HY + 11, HY + 12, HZ - 4, HZ - 2)
    p(G, ROZOWY, 4, 6, HY + 9, HY + 12, HZ - 5, HZ - 4)
    p(G, ZOL[2], 3, 7, HY + 8, HY + 10, HZ - 4, HZ - 1)
    # policzki: trzy schodkowe kępki, białe z pręgą
    for y, w, z0, b in ((0, 2, -5, BIEL_), (1, 3, -5, KREM_), (2, 2, -5, PAS), (3, 3, -4, ZOL[1]), (4, 2, -4, ZOL[2]), (5, 1, -4, PAS)):
        p(G, b, 5 if y == 0 else 6, 6 + w, HY + y, HY + y + 1, HZ + z0, HZ + z0 + 3)
kosc("Zuchwa", G, 0, HY + .5, HZ - 2)
Z = "Zuchwa"
for z in range(HZ - 10, HZ - 1):
    hw = 3 if z < HZ - 8 else 4
    m.pudlo(Z, BIEL_ if z < HZ - 5 else KREM_, -hw, hw, HY - 3, HY - 1, z, z + 1)
m.maluj(Z, PASZCZA, lambda x, y, z: y > HY - 2 and abs(x) < 3 and z > HZ - 9)
m.pudlo(Z, JEZYK, -1, 1, HY - 1, HY, HZ - 9, HZ - 3)
m.pudlo(Z, BIEL_, -2, 2, HY - 4, HY - 3, HZ - 9, HZ - 6)  # broda
for s in (-1, 1):
    a = (2, 3) if s > 0 else (-3, -2)
    m.pudlo(Z, BIEL_, *a, HY - 1, HY + 1, HZ - 10, HZ - 9)  # dolne kły

# ---------------------------------------------------------------- łapy: bark albo udo, a pod nimi przedramię z wielką stopą i pazurami


def konczyna(gora, dol, st, x, y, z, przod):
    """st: znak strony; (x, y, z): staw u góry"""
    kosc(gora, "Tulow" if przod else "Zad", st * x, y, z)
    a0, a1 = (x - 1.5, x + 1.9)
    x0, x1 = (math.floor(st * a0 if st > 0 else -a1), math.ceil(st * a1 if st > 0 else -a0))
    dl = 6 if przod else 5
    hz = 2.3 if przod else 3.4

    def udo(px, py, pz):
        u = y + 1.6 - py  # 0 u góry
        w = hz - (.0 if u < 4 else .5) - (0 if przod else .28 * max(0, u - 2))
        if abs(pz - z) > w or u < 0:
            return None
        if u < 1 and abs(pz - z) > w - 1:
            return None
        if abs(u - 3.0 + .35 * (pz - z)) < .75 or (not przod and abs(u - 5.6 + .35 * (pz - z)) < .6):
            return PAS
        return zol(1.6 if u < 2 else 2.4 if u < 5 else 3.2)
    m.bryla(gora, udo, x0, x1, math.floor(y) - dl, math.ceil(y) + 2, math.floor(z) - 4, math.ceil(z) + 4)
    ys = math.floor(y) - dl
    kosc(dol, gora, st * x, ys + .5, z)
    b0, b1 = min(x0, x1 - 4), max(x1, x0 + 4)

    def goln(px, py, pz):
        u = ys + 1 - py
        if abs(pz - z) > 1.9:
            return None
        if 1.0 < u < 2.1 or 3.0 < u < 3.9:
            return PAS if abs(pz - z) > -.4 and u < 2.1 or pz > z - 1 else zol(2.4)
        return zol(2.4 if u < 3 else 3.2)
    m.bryla(dol, goln, b0, b1, ys - 4, ys + 1, math.floor(z) - 2, math.ceil(z) + 2)
    zs = math.floor(z)
    m.pudlo(dol, ZOL[1], b0 - (st < 0), b1 + (st > 0), ys - 6, ys - 3, zs - 4, zs + 2)  # stopa: szersza od nogi
    m.pudlo(dol, BIEL_, b0 - (st < 0), b1 + (st > 0), ys - 6, ys - 4, zs - 5, zs - 3)
    lo, hi = b0 - (st < 0), b1 + (st > 0)
    for i, l in enumerate(("ppp", "ppp", "...", "p.p")):  # poduszki od spodu: widać je, gdy tygrys leci od kamery
        for j in range(3):
            if l[j] == "p":
                m.sciany[dol][(lo + 1 + j, ys - 6, zs - i), (0, -1, 0)] = "8E5CF0"
    for i in range(lo, hi):  # palce rozdzielają ciemne szpary
        if (i - lo) % 2 == 1:
            m.sciany[dol][(i, ys - 6, zs - 5), (0, 0, -1)] = PASJ
        else:
            m.pudlo(dol, BIEL_, i, i + 1, ys - 6, ys - 5, zs - 7, zs - 5)  # pazury
            m.pudlo(dol, SZARY, i, i + 1, ys - 7, ys - 6, zs - 7, zs - 6)


konczyna("BarkL", "LapaL", -1, 3.5, -1, -3, True)
konczyna("BarkP", "LapaP", 1, 3.5, -1, -3, True)
konczyna("UdoL", "StopaL", -1, 3.3, 0, 9, False)
konczyna("UdoP", "StopaP", 1, 3.3, 0, 9, False)

# ---------------------------------------------------------------- ogon: gruby, w pierścienie, z ciemną końcówką
kosc("Ogon1", "Zad", 0, 2.5, 12.5)
kosc("Ogon2", "Ogon1", 0, 2.5, 18)
kosc("Ogon3", "Ogon2", 0, 2.5, 23.5)
for n, a, b in (("Ogon1", 12, 19), ("Ogon2", 18, 24), ("Ogon3", 23, 29)):
    for z in range(a, b):
        w = 1 if n != "Ogon3" or z > 27 else 2
        kol = PAS if z % 4 == 0 or z > 26 else None
        for x in range(-w - (w == 1 and z < 27), w + (w == 1 and z < 27)):
            for y in range(1, 4):
                if w == 2 and abs(x + .5) > 1 and y != 2:
                    continue
                m.pola[n][x, y, z] = kol or zol(1.2 if y == 3 else 2.4 if y == 2 else 3.4)

# ================================================================ BŁYSKAWICE, CIĘCIA, ODŁAMKI, CHMURA
g = Swieci(K)
RDZEN = ["FFFFFF", "FFF9C8", "FFE75A", "FFC81C", "F79A0E"]


def lamana(k, punkty, szer, gl=1, z0=0, kon=1.0):
    """Gruba łamana ze schodków w XY: punkty (x, y), szer(q) pół szerokości wzdłuż drogi 0–1. Biały rdzeń, żółte ciało, pomarańczowy brzeg po prawej i u dołu."""
    dl = [0]
    for a, b in zip(punkty, punkty[1:]):
        dl.append(dl[-1] + math.dist(a, b))
    pola = {}
    xs, ys = [p[0] for p in punkty], [p[1] for p in punkty]
    for x in range(int(min(xs)) - 8, int(max(xs)) + 9):
        for y in range(int(min(ys)) - 8, int(max(ys)) + 9):
            px, py, naj = x + .5, y + .5, None
            for i, (a, b) in enumerate(zip(punkty, punkty[1:])):
                d = (b[0] - a[0], b[1] - a[1])
                l2 = d[0] ** 2 + d[1] ** 2
                q = max(0, min(1, ((px - a[0]) * d[0] + (py - a[1]) * d[1]) / l2))
                o = math.hypot(px - a[0] - q * d[0], py - a[1] - q * d[1])
                s = (dl[i] + q * math.sqrt(l2)) / dl[-1]
                w = szer(s)
                if o <= w and (naj is None or o / w < naj[0]):
                    naj = (o / w, s, w)
            if naj:
                pola[x, y] = naj
    for (x, y), (o, s, w) in pola.items():
        brzeg = (x + 1, y) not in pola or (x, y - 1) not in pola
        jasny = (x - 1, y) not in pola or (x, y + 1) not in pola
        if w < 1.1:
            c = RDZEN[2] if jasny else RDZEN[3]
        elif o < .42:
            c = RDZEN[0]
        elif brzeg:
            c = RDZEN[4] if w > 1.5 else RDZEN[3]
        else:
            c = RDZEN[2] if jasny else RDZEN[3]
        for z in range(z0 - gl, z0 + gl):
            g.pola[k][x, y, z] = c


# wielka błyskawica: czubek w zerze, wysokość 32 kostki; schodkowe zygzaki jak na kaflu skilla, z odnogami
def pion(k, pkt, w, odnogi, gl=1):
    g.kosc(k, "", (0, 0, 0), neon=True)
    lamana(k, pkt, lambda s: w * (.34 + .66 * min(1, s / .30)), gl)
    for o in odnogi:
        lamana(k, o, lambda s: max(.62, w * .62 * (1 - .7 * s)), gl)


pion("Grom1", [(0, 0), (4, 7), (-2, 9), (3, 18), (-3, 20), (2, 32)], 1.75, [[(-1, 9), (-6, 4), (-5, 3), (-8, 0)], [(2, 18), (7, 13), (6, 12), (9, 8)]])
pion("Grom2", [(0, 0), (-3, 6), (3, 8), (-2, 16), (3, 19), (-1, 26), (2, 32)], 1.55, [[(2, 8), (6, 4), (5, 3), (7, 0)]])
pion("Grom3", [(0, 0), (3, 5), (-1, 7), (3, 15), (-2, 17), (2, 25), (-1, 27), (2, 32)], 1.25, [])

# cięcia pazurów: z lewej u góry w prawo w dół; najgrubsze za połową, ostre końce, lekki łuk. Trzy różne długości
for i, (dl, w) in enumerate(((26, 1.7), (32, 2.2), (25, 1.6))):
    k = "Tnie%d" % (i + 1)
    g.kosc(k, "", (0, 0, 0), neon=True)
    pkt = []
    for j in range(13):
        q = j / 12
        pkt.append((dl * .74 * q + 2 * math.sin(math.pi * q), -dl * .68 * q + 2 * math.sin(math.pi * q)))
    lamana(k, pkt, lambda s, w=w: .55 + w * math.sin(math.pi * s ** 1.25) ** .8, 1)
    g.kosc("Tnij%d" % (i + 1), "", (0, 0, 0), neon=True)
    g.lustro(k, "Tnij%d" % (i + 1))

# odłamki wyładowań: leżą w XZ i biegną w −Z, krótkie błyskawice jak na kaflu skilla; trzecia fioletowa
FIO = ["FFFFFF", "D9C2FF", "A87CFF", "7C4EEC"]
for i, (w, gl) in enumerate(((["....aa", "...aab", "..aab.", ".aaabb", "...aab", "..aab.", ".aab..", ".ab...", "ab...."], 2), (["...aa", "..aab", ".aabb", "..aab", ".aab.", ".ab..", "ab..."], 1), (["...aa", "..aab", ".aabb", "..ab.", ".ab..", "ab..."], 1))):
    k = "Iskra%d" % (i + 1)
    g.kosc(k, "", (0, 0, 0), neon=True)
    for r, l in enumerate(w):
        for x, zn in enumerate(l):
            if zn != ".":
                for y in range(gl):
                    g.pola[k][x - 3, y, len(w) // 2 - r] = (FIO[1 if zn == "a" else 3]) if i == 2 else RDZEN[1 if zn == "a" else 3]

# burzowa chmura: dwie połowy, płaski spód, kłęby u góry; od spodu świeci
CHM = ["D9D5F2", "BDB6E2", "9D94CC", "7C71B2", "5B4F92"]
for i, kleby in enumerate(([(0, 5, 0, 10), (-9, 3, 1, 7), (9, 4, -1, 8), (-15, 1, 0, 5), (3, 2, 5, 7), (-4, 2, -5, 7)], [(0, 4, 0, 8), (8, 3, 1, 7), (-8, 3, 0, 7), (14, 1, 0, 5), (-2, 2, 4, 6), (3, 2, -5, 6)])):
    k = "Chmura%d" % (i + 1)
    g.kosc(k, "", (0, 0, 0), neon=True)

    def f(x, y, z):
        x, z = 3 * (x // 3) + 1.5, 3 * (z // 3) + 1.5  # kłęby z klocków 3 × 3
        if y < 2 and szum(x, z, i) > (.45 if y < 1 else .8):  # postrzępiony spód
            return None
        n = max((r - max(abs(x - a), 1.25 * abs(z - c), 1.6 * abs(y - b)) - .55 * min(abs(x - a), 1.25 * abs(z - c)) for a, b, c, r in kleby))
        if n < 0:
            return None
        return CHM[4 if y < 1 else 3 if y < 3 else 2 if y < 5 else 1 if y < 8 else 0]
    g.bryla(k, f, -24, 24, 0, 13, -16, 16)
    for a, c in ((-10, -2), (-3, 2), (5, -1), (11, 1)):  # rozświetlone dziury, z których biją pioruny
        g.maluj(k, RDZEN[2], lambda x, y, z, a=a, c=c: y < 1 and abs(x - a) < 2 and abs(z - c) < 1.5)

if __name__ == "__main__":
    for x, n in ((m, "DaneTygrysa"), (g, "DaneGromu")):
        plik = os.path.join(CEL, n + ".luau")
        print(n, x.model("", plik=plik), "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci), "| znaków", os.path.getsize(plik))
