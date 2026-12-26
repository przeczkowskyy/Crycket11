# -*- coding: utf-8 -*-
"""Typhoon Drill z kostek: wstęgi wiatru (białe i morskie sierpy skręcone jak sprężyna), ściana wiru, kostka wody i zakręcona buźka małego wiru.
python -B modele/skille/wir.py  → zrodla/pojedynek/Ataki/wir/DaneWiatru.luau
Pierścienie mają promień 1 (dziesięć kostek) i oś +Y, środek w zerze: Strzal.luau skaluje je do promienia i układa na osi trąby, wiertła albo tajfunu.
„Srodek” to ściana widziana tylko od wewnątrz (bliższa połowa sama znika, więc kotek i piłka w środku są zawsze widoczni), „Zewn” ta sama ściana od zewnątrz."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "wir", "DaneWiatru.luau")
WIATR = rampa("d4fff6 98fbe9 52ecd8 2accbe 18a4a0 0e7c82")
ODCIEN = ["F6FFFF", "E6FFFB", "CFF8F2"]


class Wiatr(Woksele):
    strona = {}  # kość → 1 tylko ścianki zewnętrzne, −1 tylko wewnętrzne

    def czworokaty(self, k):
        q = super().czworokaty(k)
        z = self.strona.get(k)
        if k in self.neon:  # świecące wstęgi nie mają cienia, więc bryłę maluje kierunek ścianki
            out = []
            for rogi, d, kol in q:
                sx, sz = sum(p[0] for p in rogi) / 4, sum(p[2] for p in rogi) / 4
                wn = d[1] == 0 and sx * d[0] + sz * d[2] < 0
                out.append((rogi, d, ("FFFFFF", "BDF6EE", "7FE6DA", "A6F0E7")[int((math.degrees(math.atan2(sz, sx)) % 360) / 15) % 4] if d[1] < 0 else "A9F0E8" if wn else "FFFFFF" if d[1] > 0 else kol if d[0] else ton(kol, .5)))
            return out
        if not z:
            return q
        out = []
        for rogi, d, kol in q:
            if d[1]:
                if z > 0:
                    out.append((rogi, d, kol))
                continue
            sx, sz = sum(p[0] for p in rogi) / 4, sum(p[2] for p in rogi) / 4
            if (sx * d[0] + sz * d[2]) * z > 0:
                out.append((rogi, d, kol))
        return out


def szum(a, b, z=0):
    x = math.sin(a * 12.9898 + b * 78.233 + z * 37.719) * 43758.5453
    return x - math.floor(x)


m = Wiatr(0.1, wierzch=0, spod=0, brzeg=0)


def sierp(nazwa, kat, wznios, wys, grub, barwa, r=10.0, neon=False):
    """łuk o rozpiętości kat: gruby pośrodku, zwężony na końcach, wznosi się o `wznios` kostek; barwa(u, h, x) → kolor"""
    m.kosc(nazwa, neon=neon)
    n = int(r + 2)
    for x in range(-n, n):
        for z in range(-n, n):
            a = math.degrees(math.atan2(z + .5, x + .5)) % 360
            if a > kat:
                continue
            u = a / kat
            d = math.hypot(x + .5, z + .5)
            g = math.sin(math.pi * min(1, .06 + .94 * u)) ** .6
            t = max(1.0, grub * g)
            if not (r - t < d <= r + .02):
                continue
            y0 = round(wznios * (u - .5) - wys * g / 2)
            h = max(1, round(wys * g))
            for y in range(h):
                m.pola[nazwa][x, y0 + y, z] = barwa(u, y / max(1, h - 1) if h > 1 else 1, a)


biel = lambda u, h, a: ODCIEN[0] if h > .6 else ODCIEN[1] if h > .2 and int(a / 24) % 3 else ODCIEN[2]
mieta = lambda u, h, a: (WIATR, .7) if h > .6 else (WIATR, 1.2) if int(a / 24) % 3 else (WIATR, 1.9)
mor = lambda u, h, a: (WIATR, 1) if h > .6 else (WIATR, 2) if int(a / 30) % 3 else (WIATR, 3)
sierp("Biala", 318, 6, 2.2, 2.2, biel, neon=True)
sierp("Sierp", 176, 3, 2.4, 2.8, mieta)
sierp("Morska", 236, 4, 2.6, 2.4, mor)


def sciana(nazwa, strona):
    m.kosc(nazwa)
    m.strona[nazwa] = strona
    for x in range(-11, 11):
        for z in range(-11, 11):
            d = math.hypot(x + .5, z + .5)
            if not (8.6 < d <= 9.7):
                continue
            a = math.degrees(math.atan2(z + .5, x + .5)) % 360
            for y in range(-3, 3):
                q = int(((a + 23 * y) % 360) / 40)  # skośne smugi: każdy rząd przesunięty
                s = szum(q, y)
                if y in (-3, 2) and s < .5:
                    continue
                m.pola[nazwa][x, y, z] = (WIATR, 1 if s > .82 else 2 if s > .5 else 3 if s > .2 else 4)


sciana("Srodek", -1)
sciana("Zewn", 1)

# kostka wody: jasna krawędź, w środku morski błękit i błysk
m.kosc("Woda")
m.pudlo("Woda", "2FC4E8", -5, 5, -5, 5, -5, 5)
for p in list(m.pola["Woda"]):
    kr = sum(1 for q in p if q in (-5, 4))
    if kr >= 2:
        m.pola["Woda"][p] = "E4FFFF" if p[1] >= 0 else "9FEFFA"
    elif max(abs(q + .5) for q in p) < 4:
        del m.pola["Woda"][p]
for d, f in (((0, 0, -1), lambda u, v: (u, v, -5)), ((0, 0, 1), lambda u, v: (u, v, 4)), ((1, 0, 0), lambda u, v: (4, v, u)), ((-1, 0, 0), lambda u, v: (-5, v, u)), ((0, 1, 0), lambda u, v: (u, 4, v))):
    for u in (-3, -2):
        for v in (1, 2):
            m.sciany["Woda"][f(u, v), d] = "F4FFFF"

# buźka: dwa zakręcone oczy i falujące usta, przód −Z
m.kosc("Oczy")
OKO = [".bbbbb.", "bggggbb", "bgbbbgb", "bgbgbgb", "bgbgggb", "bgbbbbb", ".bgggb."]
for s in (-1, 1):
    for r, w in enumerate(OKO):
        for c, zn in enumerate(w if s > 0 else w[::-1]):
            if zn != ".":
                x = -(c - 3 + 5 * s) - 1
                m.pola["Oczy"][x, 9 - r, 0] = "FFFFFF"
                m.sciany["Oczy"][(x, 9 - r, 0), (0, 0, -1)] = "FFFFFF" if zn == "b" else "123B52"
for x, y in ((-4, 0), (-3, 1), (-2, 1), (-1, 0), (0, 0), (1, 1), (2, 1), (3, 0)):
    m.pola["Oczy"][x, y - 1, 0] = "123B52"

tr = m.model("", plik=CEL, spoina=2.5)
print("trójkątów", tr, {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci}, "znaków", os.path.getsize(CEL))
