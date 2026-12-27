# -*- coding: utf-8 -*-
"""Royal Checkmate z kostek: białe figury z kocimi uszami (wieża, goniec, król, koń), złoty koń, kolosalna złota królowa i płyta szachownicy.
python -B modele/skille/szachy.py  → zrodla/pojedynek/Ataki/szachy/{DaneFigur,DaneKoniaZ,DaneKrolowej,DanePlanszy}.luau
Przód wszystkiego to −Z, zero na ziemi pod środkiem podstawy. Płyta ma 2 × 2 pola po 1 studzie i leży wierzchem w zerze: Strzal.luau rozciąga ją do wielkości pola.
Zamiast krzyża na koronie króla jest kocia łapka."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "szachy")
# biel: światło, zwykła, cień, głęboki cień (fiolet), wnętrze ucha, oko
BIEL_ = ("FFFBF0", "F8F0F8", "D6C8EC", "A896D2", "F2A0B4", "2A1C48")
ZLOTO_ = ("FFDC6C", "FFC23E", "F09A2C", "C06A22", "FF9FA8", "3A1420")
FIOL, FIOL2, RUBIN = "8E3FE0", "C48CFF", "D8304C"


def zapisz(m, nazwa, **k):
    n = m.model(nazwa, plik=os.path.join(CEL, nazwa + ".luau"), **k)
    print(nazwa, "trojkatow", n, {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


def krag(x, z, r):  # ośmiokąt o promieniu r (w kostkach)
    a, b = abs(x), abs(z)
    return a < r and b < r and a + b < 1.45 * r


def toczona(m, k, profil, p, y0=0):
    """profil: lista (wysokość w kostkach, promień, ton 0–3 albo barwa); środek przodu jaśniejszy, boki ciemniejsze: światło na toczonej figurze"""
    y = y0
    for h, r, t in profil:
        R = math.ceil(r)

        def f(x, yy, z, r=r, t=t):
            if not krag(x, z, r):
                return None
            if isinstance(t, str):
                return t
            return p[min(3, t + (1 if x > .52 * r else 0))]
        m.bryla(k, f, -R, R, y, y + h, -R, R)
        y += h
    return y


def uszy(m, k, p, y, x0, sz, wys, z0, z1):
    """para uszu: x0 najbliżej środka, sz szerokość u podstawy, wys w kostkach"""
    for i in range(wys):
        ub = i * (sz - 1) // max(1, wys - 1)
        for s in (1, -1):
            a, b = x0 + ub // 2, x0 + sz - (ub - ub // 2)
            a, b = (a, b) if s > 0 else (-b, -a)
            m.pudlo(k, p[0], a, b, y + i, y + i + 1, z0, z1)
            if b - a > 2:
                for x in range(a + 1, b - 1):
                    m.sciany[k][(x, y + i, z0), (0, 0, -1)] = p[4]


def oczy(m, k, p, y, x, z, wys=2, sz=2):  # para oczu na płaskim przodzie
    for s in (1, -1):
        for i in range(sz):
            for j in range(wys):
                q = (x + i if s > 0 else -x - 1 - i, y + j, z)
                if q in m.pola[k]:
                    m.sciany[k][q, (0, 0, -1)] = "FFFFFF" if j == wys - 1 and i == (1 if s > 0 else 0) else p[5]


# profil konia: − pysk po lewej (−Z). # ciało, m grzywa, u ucho, e oko, n chrapy, g uzda
KON = """
.......u........
......uuu.......
......uuu.mm....
.....######mm...
...########mmm..
..#####ee###mm..
.######ee###mmm.
############mmm.
#n#####g####mmm.
#######g####mmmm
.sss.##g####mmmm
......#######mmm
.....########mmm
....#########mmm
...##########mm.
..###########mm.
..############m.
.#############..
.#############..
""".strip("\n").split("\n")


def kon(m, k, p, zloty):
    y0 = toczona(m, k, [(2, 6, 1), (1, 6, FIOL if zloty else 2), (1, 5, 0), (1, 5.6, 1)], p)
    H = len(KON)
    for r, w in enumerate(KON):
        y = y0 + H - 1 - r
        for c, zn in enumerate(w):
            z = c - 8
            if zn == ".":
                continue
            if zn == "u":
                for a, b in ((1, 3), (-3, -1)):
                    m.pudlo(k, p[0], a, b, y, y + 1, z, z + 1)
                    if r > 0:
                        for x in range(a, b):
                            m.sciany[k][(x, y, z), (0, 0, -1)] = p[4]
                continue
            sz = 1 if zn == "m" else 2 if (c < 5 and r < 12) else 3
            if zn == "m" and r > 6:
                sz = 2 if c < 13 else 1
            barwa = {"m": p[2] if (r + c) % 3 else p[3], "s": p[2]}.get(zn, p[1])
            if zn == "#" and (r > 13 or c > 9):
                barwa = p[1]
            if zn == "g":
                barwa = RUBIN if zloty else p[2]
            m.pudlo(k, barwa, -sz, sz, y, y + 1, z, z + 1)
            if zn in "en":
                for x, d in ((sz - 1, 1), (-sz, -1)):
                    bl = zn == "e" and r == 5 and c == 7
                    m.sciany[k][(x, y, z), (d, 0, 0)] = "FFFFFF" if bl else p[5]
    if zloty:  # obroża z klejnotem
        m.maluj(k, FIOL, lambda x, y, z: y0 + 1 < y < y0 + 2)
    return m


def figury():
    m, p = Woksele(.4), BIEL_
    m.kosc("Wieza").kosc("Goniec").kosc("Krol").kosc("Kon")
    # WIEŻA: kocie uszy zamiast dwóch zębów
    y = toczona(m, "Wieza", [(2, 6, 1), (1, 5, 0), (1, 5.6, 2), (8, 4, 1), (1, 5, 0), (3, 5.6, 1)], p)
    for a, b, c, d in ((-6, -4, -2, 2), (4, 6, -2, 2), (-2, 2, 4, 6), (-2, 2, -6, -4)):
        m.pudlo("Wieza", p[0], a, b, y, y + 2, c, d)
    uszy(m, "Wieza", p, y, 2, 3, 4, -4, -3)
    oczy(m, "Wieza", p, y - 3, 1, -6)
    # GONIEC: jajowata głowa z nacięciem
    y = toczona(m, "Goniec", [(2, 6, 1), (1, 5, 0), (1, 5.6, 2), (3, 4, 1), (6, 3, 1), (1, 4.6, 0), (1, 3, 2), (2, 4, 1), (4, 4.6, 1), (2, 3.6, 1), (1, 2, 0), (2, 1, 0)], p)
    for i in range(5):
        for x in range(1, 4):
            q = [t for t in m.pola["Goniec"] if t[0] == x - 1 + i // 3 and t[1] == y - 9 + i + x]
            if q:
                m.sciany["Goniec"][min(q, key=lambda t: t[2]), (0, 0, -1)] = p[3]
    uszy(m, "Goniec", p, y - 5, 2, 3, 4, -1, 1)
    # KRÓL: korona, uszy i łapka na czubku
    y = toczona(m, "Krol", [(2, 7, 1), (1, 6, 0), (1, 6.6, 2), (2, 5, 1), (9, 4, 1), (1, 5.6, 0), (1, 4, 2), (3, 5, 1), (2, 6, 1), (1, 5, 0)], p)
    oczy(m, "Krol", p, y - 6, 1, -5, 2, 2)
    uszy(m, "Krol", p, y - 1, 2, 4, 5, -2, 0)
    m.pudlo("Krol", p[1], -1, 1, y, y + 2, -1, 1).pudlo("Krol", p[0], -2, 2, y + 2, y + 4, -1, 1)
    m.pudlo("Krol", p[4], -1, 1, y + 2, y + 4, -2, 2)
    m.pudlo("Krol", p[0], -3, 3, y + 4, y + 5, -1, 1).pudlo("Krol", p[2], -1, 1, y + 5, y + 7, -1, 1).pudlo("Krol", p[2], -3, -2, y + 5, y + 6, -1, 1).pudlo("Krol", p[2], 2, 3, y + 5, y + 6, -1, 1)
    kon(m, "Kon", p, False)
    zapisz(m, "DaneFigur")


def krolowa():
    m, p = Woksele(.55), ZLOTO_
    m.kosc("Krolowa").kosc("Zar", "Krolowa", (0, 0, 0), neon=True)
    k = "Krolowa"
    y = toczona(m, k, [(3, 14, 1), (1, 13, 0), (2, 13.6, 2), (1, 12, 0), (2, 10, 1), (2, 8.6, 1), (3, 7.4, 1), (8, 6.4, 1), (2, 7.4, 1), (1, 10, 0), (1, 9, 2), (1, 10, 0), (1, 7, 1)], p)
    # kielich korony rozszerza się ku górze
    ky = y
    y = toczona(m, k, [(1, 8, 1), (2, 9, 1), (2, 10, 1), (1, 11.4, 0)], p, y)
    for i in range(7):  # siedem wysokich zębów z kulami, rozchylonych na zewnątrz
        a = math.tau * (i + .75) / 7
        for r, h0, h1, s, t in ((9.8, -1, 2, 3, 1), (10.6, 2, 4, 2, 1), (11.4, 4, 7, 1, 2), (12.0, 7, 10, 2, 0)):
            X, Z = round(r * math.cos(a)), round(r * math.sin(a))
            m.pudlo(k, p[t], X - s, X + s, y + h0, y + h1, Z - s, Z + s)
    toczona(m, k, [(2, 8, 1), (2, 7, 0), (2, 5, 1), (1, 3, 1), (3, 2, 0)], p, y)
    uszy(m, k, p, y + 1, 3, 6, 10, -3, 0)
    # rubiny na kielichu, fioletowy klejnot na trzonie i pas przy podstawie
    for i in range(8):
        a = math.tau * i / 8
        for dy in range(2):
            q = [t for t in m.pola[k] if t[1] == ky + 3 + dy]
            for t in sorted(q, key=lambda t: -((t[0] + .5) * math.cos(a) + (t[2] + .5) * math.sin(a)))[:2]:
                for d in ((1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1)):
                    m.sciany[k][t, d] = RUBIN
    for dy, sz in ((0, 1), (1, 2), (2, 3), (3, 2), (4, 1)):
        m.pudlo("Zar", FIOL2 if dy > 2 else FIOL, -sz, sz, 16 + dy, 17 + dy, -8, -6)
    zapisz(m, "DaneKrolowej")


def konZ():
    m = Woksele(.4)
    m.kosc("Kon")
    kon(m, "Kon", ZLOTO_, True)
    zapisz(m, "DaneKoniaZ")


def plansza():
    m = Woksele(.125, wierzch=0, spod=0, brzeg=0)
    m.kosc("Plyta")
    J, J1, J2, C, C1, C2 = "EDE4FA", "FFFAFF", "C6B6E4", "352C6C", "54489A", "241C50"
    m.bryla("Plyta", lambda x, y, z: J if (x > 0) == (z > 0) else C, -8, 8, -1, 0, -8, 8)
    for x in range(-8, 8):
        for z in range(-8, 8):
            jas, a, b = (x >= 0) == (z >= 0), x % 8, z % 8
            if a == 0 or b == 0:
                m.sciany["Plyta"][(x, -1, z), (0, 1, 0)] = J1 if jas else C1
            elif a == 7 or b == 7:
                m.sciany["Plyta"][(x, -1, z), (0, 1, 0)] = J2 if jas else C2
    zapisz(m, "DanePlanszy")


figury(), krolowa(), konZ(), plansza()
