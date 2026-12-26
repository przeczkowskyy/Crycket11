# -*- coding: utf-8 -*-
"""Kraken Crush z kostek: człony macek, głowa krakena i biała chorągiewka.
python -B modele/skille/kraken.py  → zrodla/pojedynek/Ataki/kraken/DaneMacki.luau i DaneKrakena.luau
MACKI: człon ma szerokość 1 (połowa 0,5) i długość 0,5, przód −Z ku czubkowi, grzbiet +Y, przyssawki −Y. Macka.luau układa człony na krzywej i skaluje je do grubości.
GŁOWA: przód −Z, zero na dole pośrodku (linia wody), kostka 0,5 studa przy skali 1. Brwi, oczy i źrenice to osobne kości: gniew, mruganie i spojrzenie robi Strzal.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "kraken")
FI = rampa("ffb8ff e88cff c860f4 a040dc 7a2cb8 541c8c")  # skóra: od światła do cienia
KREM, KREM2, SROD = "FFDCD2", "F0AEB8", "A03C74"  # przyssawki

# ================================================================ MACKI
m = Woksele(0.125)
W = {8: 0.125, 6: 1 / 6, 4: 0.25}


def czlon(nazwa, n, ton_, ssawki):
    """n: kostek w przekroju; bok kostki 1/n, ale siatka liczy wszystko krokiem 1/8, więc przelicza to Macka.luau"""
    m.kosc(nazwa)
    h = n // 2
    sc = {8: 2, 6: 1, 4: 1}[n]  # ścięcie rogów
    for x in range(-h, h):
        for y in range(-h, h):
            a, c = abs(x + .5), abs(y + .5)
            if (h - a - .5) + (h - c - .5) < sc:
                continue
            u = (y + .5) / h
            t = 1 if u > .55 else 2 if u > -.1 else 3 if u > -.6 else 4
            for z in range(-3, 3):
                m.pola[nazwa][x, y, z] = (FI, min(5, t + ton_))
    for (x0, y0, r) in ssawki:  # przyssawka: jasny kwadratowy wieniec z ciemnym środkiem, wystaje poza spód
        for x in range(x0, x0 + r):
            for z in range(-2 if r > 2 else -1, 1):
                m.pola[nazwa][x, y0, z] = KREM
        sx = x0 + r // 2 if r > 2 else x0
        m.sciany[nazwa][(sx, y0, -1), (0, -1, 0)] = SROD
        if r > 2:
            for q in range(3):
                m.sciany[nazwa][(x0 + q, y0, 0), (0, -1, 0)] = KREM2


czlon("G1", 8, 0, [(-4, -5, 3), (1, -5, 3)])
czlon("G2", 8, .3, [(-1, -5, 2)])
czlon("S1", 6, 0, [(-3, -4, 3), (1, -4, 2)])
czlon("S2", 6, .3, [(-1, -4, 2)])
czlon("C1", 4, 0, [(-1, -3, 2)])
czlon("C2", 4, .3, [(-1, -3, 2)])
m.kosc("Czub")
for x in range(-2, 2):
    for y in range(-2, 2):
        for z in range(-4, 3):
            r = 2.4 if z > -1 else 1.6 if z > -3 else 1.0
            if abs(x + .5) + abs(y + .5) < r + .7 and max(abs(x + .5), abs(y + .5)) < r:
                m.pola["Czub"][x, y, z] = (FI, 1 if y > 0 else 2 if y > -2 else 3)

# chorągiewka: drzewce od zera w górę i biały płat w bok
m.kosc("Drzewce")
m.pudlo("Drzewce", DREWNO, -1, 1, 0, 22, -1, 1)
m.kosc("Flaga")
for x in range(1, 17):
    for y in range(11, 22):
        f = int(round(1.2 * math.sin(x * .55)))
        if (x, y) in ((16, 21), (16, 11)):
            continue
        for z in range(f, f + 2):
            m.pola["Flaga"][x, y, z] = "FFFDF6" if (x // 4) % 2 == 0 else "E4E2F2"

# ================================================================ GŁOWA
g = Woksele(0.5)
for n, r, a in (("Glowa", "", (0, 0, 0)), ("BrewL", "Glowa", (-1.0, 8.6, -6.6)), ("BrewP", "Glowa", (1.0, 8.6, -6.6))):
    g.kosc(n, r, tuple(q for q in a))
for s, n in ((-1, "L"), (1, "P")):
    g.kosc("Oko" + n, "Glowa", (3.75 * s, 6.5, -6.25), neon=True)
    g.kosc("Zrenica" + n, "Glowa", (3.25 * s, 6.5, -6.9))
    g.kosc("Blik" + n, "Glowa", (3.25 * s, 6.5, -6.9), neon=True)
PROFIL = [(0, 13.4, 11.4), (3, 12.2, 10.8), (6, 11.4, 10.6), (9, 11.8, 11.0), (12, 13.4, 12.0), (16, 14.6, 13.0), (20, 14.6, 13.0), (24, 13.2, 12.0), (27, 10.6, 9.6), (29, 7.4, 6.8), (31, 3.6, 3.4)]  # wysokość, pół szerokości, pół głębokości (kostki)


def prof(y):
    for (a, p, q), (b_, r, s) in zip(PROFIL, PROFIL[1:]):
        if y <= b_:
            u = (y - a) / (b_ - a)
            return p + (r - p) * u, q + (s - q) * u
    return 0, 0


def w_glowie(x, y, z):
    x, y, z = (2 * math.floor(q / 2) + 1 for q in (x, y, z))  # bryła z podwójnych kostek: czytelne klocki i cztery razy mniej ścian
    a, c = prof(y)
    zz = z - 1.5 * max(0, (y - 14) / 16)  # płaszcz lekko odchylony do tyłu
    return a > 0 and (abs(x) / a) ** 2.6 + (abs(zz) / c) ** 2.6 <= 1


def ton_glowy(x, y, z):
    x, y, z = (2 * math.floor(q / 2) + 1 for q in (x, y, z))
    t = 1.0 if y > 25 else 1.6 if y > 20 else 2.0 if y > 11 else 2.6 if y > 5 else 3.4
    if x > 9 or z > 6:
        t += .8
    if y > 22 and x < -2 and z < 4:
        t -= .6
    return max(0, min(5, round(t * 2) / 2))


g.bryla("Glowa", lambda x, y, z: (FI, ton_glowy(x, y, z)) if w_glowie(x, y, z) else None, -16, 16, 0, 32, -16, 18)


def przod(x, y):  # numer pierwszej kostki od przodu
    z = -16
    while z < 10 and not w_glowie(x + .5, y + .5, z + .5):
        z += 1
    return z


# oczodoły: ciemna obwódka, w niej oko (osobna kość)
for s in (1, -1):
    for x in range(3, 13):
        for y in range(8, 18):
            u, v = (x + .5 - 7.6) / 5.2, (y + .5 - 12.6) / 4.6
            if abs(u) ** 3 + abs(v) ** 3 <= 1:
                xx = x if s > 0 else -x - 1
                z = przod(xx, y)
                for zz in range(z, -10):
                    g.pola["Glowa"].pop((xx, y, zz), None)
                g.pola["Glowa"][xx, y, max(z, -10)] = "2A0E52"
# plamy na czole i boczne guzki
for cx, cy, r in ((-6, 25, 2.4), (-1, 27, 1.6), (6, 24, 1.8), (2, 22, 1.3), (-9, 21, 1.5), (9, 20, 1.3)):
    for x in range(-14, 14):
        for y in range(17, 31):
            if abs(x + .5 - cx) + abs(y + .5 - cy) < r + .6:
                z = przod(x, y)
                if z < 9 and (x, y, z) in g.pola["Glowa"]:
                    g.sciany["Glowa"][(x, y, z), (0, 0, -1)] = (FI, 0) if cy > 23 else (FI, 1)
# nasada nosa i zmarszczka między oczami
for y in range(7, 17):
    for x in range(-2, 2):
        z = przod(x, y)
        g.pola["Glowa"][x, y, z - 1] = (FI, 1.5 if x < 0 else 2.5)
# brwi: grube wały opadające do środka
for s, n in ((-1, "BrewL"), (1, "BrewP")):
    for x in range(1, 13):
        y0 = 12.4 + x * .55
        for y in range(math.floor(y0), math.floor(y0) + (5 if 2 < x < 11 else 4)):
            xx = x if s > 0 else -x - 1
            for z in range(-15 + max(0, x - 8), -9):
                g.pola[n][xx, y, z] = (FI, 0.5 if y >= math.floor(y0) + 3 else 1.5 if y > math.floor(y0) else 3.5)
# oczy: złote, u góry pomarańczowe w cieniu brwi
for s, n in ((-1, "L"), (1, "P")):
    for x in range(4, 12):
        for y in range(9, 17):
            u, v = (x + .5 - 8) / 4.2, (y + .5 - 13) / 4.2
            if abs(u) ** 3 + abs(v) ** 3 <= 1:
                xx = x if s > 0 else -x - 1
                c = "FF8A1C" if y > 14 else "FFB01E" if y > 11 else "FFD24A"
                g.pudlo("Oko" + n, c, xx, xx + 1, y, y + 1, -13, -11)
    for x in range(5, 8):
        for y in range(9, 14):
            if x != 6 and y in (9, 13):
                continue
            xx = x if s > 0 else -x - 1
            g.pola["Zrenica" + n][xx, y, -14] = "1C0838"
    for xx, yy in (((6, 12),) if s > 0 else ((-7, 12),)):
        g.pola["Blik" + n][xx, yy, -15] = "FFF6D8"

if __name__ == "__main__":
    for x, n in ((m, "DaneMacki"), (g, "DaneKrakena")):
        pl = os.path.join(CEL, n + ".luau")
        tr = x.model(n, plik=pl)
        s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/kraken.py (kostki)")
        open(pl, "w", encoding="utf-8", newline="\n").write(s)
        print(n, "trójkątów", tr, "znaków", len(s), {k: 2 * len(x.czworokaty(k)) for k, _, _ in x.kosci})
