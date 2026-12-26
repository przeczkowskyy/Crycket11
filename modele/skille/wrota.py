# -*- coding: utf-8 -*-
"""Golden Gates z kostek: dwa skrzydła złotych wrót ze słońcem na środku, zamek z dziurką od klucza, kolumny z marmuru, siedzące koty ze skrzydłami, schody, łuk, światło na murawie i chmury.
python -B modele/skille/wrota.py  → zrodla/pojedynek/Obrony/wrota/{DaneWrot,DaneBudowli,DanePosagu,DaneChmur}.luau; składa je Obrona.luau
Przód wszystkiego to +Z (ku strzelcowi). Skrzydło ma trzy pionowe pasy na zawiasach (A przy kolumnie, B, C przy środku), więc wrota wyginają się pod naporem jak blacha.
Promienie słońca to osobne, świecące kości na każdym pasie: Obrona.luau rozjaśnia je razem z naporem."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "wrota")
ZL = rampa("fff0a0 ffd860 fcb62e e08c1e b0621e 7c4028")  # cieplejsze od ZLOTO: nocne światło sceny robi z żółci cytrynę
BRAZ = rampa("b06a34 96542c 7c4228 643426 4e2a28 3a2028")
MARMUR = rampa("fffef8 f8f2ee e8dee6 cabcd2 a292bc 786a9c")
CHMURA = rampa("fffffc fbf6fc ece4f6 d2c8ec b0a6dc 8a80c0")
KREM_ = rampa("fff4b4 ffe082 fac456 e09a3c b06e36 7c4a34")
LAPIS = rampa("5c8cf0 3a66d8 2a4cb4 203a8c 1a2c68 141f4a")
NOC = "141A48"


class Mieszane(Woksele):
    """świecące kości mają cień ścianek wpisany w barwę, bo Neon sam nie cieniuje"""
    TON = {(0, 0, 1): 1, (0, 1, 0): 1.10, (1, 0, 0): .76, (-1, 0, 0): .82, (0, -1, 0): .60, (0, 0, -1): .62}

    def czworokaty(self, k):
        if k not in self.neon:
            return super().czworokaty(k)
        return [(r, d, _hex(tuple(q * self.TON[d] for q in _rgb(kol)))) for r, d, kol in super().czworokaty(k) if d != (0, 0, -1)]


# ================================================================ skrzydła wrót
W = Mieszane(0.35)
SL = 12  # wysokość środka słońca nad progiem, w kostkach
PASY = {"A": (9, 13), "B": (5, 9), "C": (0, 5)}  # kolumny od środka wrót


def szczyt(a):  # fala jak na wzorze: przy kolumnie niżej, ku środkowi wyżej
    return round(22 + 5 * (.5 - .5 * math.cos(math.pi * min(1, (13 - a) / 12))))


for st, zn in (("L", -1), ("P", 1)):
    for p, (a, b_) in PASY.items():
        W.kosc(st + p, "" if p == "A" else st + chr(ord(p) - 1), (zn * b_ * .35, 0, .35))
        W.kosc("Pr" + st + p, st + p, (zn * b_ * .35, 0, .35), neon=True)
    for p, (a0, a1) in PASY.items():
        for i in range(a0, a1):
            x = i if zn > 0 else -i - 1
            a, h = i + .5, szczyt(i + .5)
            for y in range(h):
                q = math.hypot(a, y + .5 - SL)
                k, n = st + p, "Pr" + st + p
                rama = y < 2 or y >= h - 2 or i >= 12 or i == 0
                if q < 3.7:  # tarcza za piłką: granat, na nim biała piłka jest zawsze czytelna
                    W.pola[k][x, y, 0] = (LAPIS, 3.4 if q > 2.6 else 4)
                elif q < 5.8:  # obręcz słońca: świecący rowek i złoty rant
                    W.pola[k][x, y, 0] = (ZL, 3)
                    if q < 4.75:
                        W.pola[n][x, y, 1] = W.pola[n][x, y, 2] = "FFF3B0"
                    else:
                        W.pola[k][x, y, 1] = W.pola[k][x, y, 2] = (ZL, 1.4 if (i + y) % 4 else 1)
                else:
                    f = math.degrees(math.atan2(y + .5 - SL, a))
                    nr = round(f / 22.5)  # szesnaście ciągłych promieni, na przemian szerokie i wąskie
                    d1 = abs(math.sin(math.radians(f - 22.5 * nr))) * q
                    W.pola[k][x, y, 0] = (BRAZ, 2 if i % 4 < 2 else 2.5)
                    if rama:
                        gr = 3 if (y >= h - 2 or i >= 12) else 2
                        for z in range(1, gr):
                            W.pola[k][x, y, z] = (ZL, 1.3 if (y // 3 + i // 3) % 2 else 1.8)
                    elif d1 < (.98 if nr % 2 == 0 else .62):
                        W.pola[n][x, y, 1] = "FFCC48" if nr % 2 == 0 else "F6A62C"
    # klamka: pionowy drążek na dwóch wspornikach; strzał może się na nim owinąć
    x0 = 7 if zn > 0 else -8
    W.pudlo(st + "B", (ZL, 2.4), x0, x0 + 1, SL - 3, SL - 2, 1, 4)
    W.pudlo(st + "B", (ZL, 2.4), x0, x0 + 1, SL + 2, SL + 3, 1, 4)
    W.pudlo(st + "B", (ZL, 1), x0, x0 + 1, SL - 4, SL + 4, 3, 5)

# ================================================================ budowla: kolumna, schody, zamek, łuk, światło na murawie
B = Mieszane(0.4)
B.kosc("Kolumna")
K = "Kolumna"
B.pudlo(K, (ZL, 2), -4, 4, 0, 1, -4, 4)
B.pudlo(K, (ZL, 1.4), -3, 3, 1, 2, -3, 3)


def trzon(x, y, z):
    if abs(x) + abs(z) > 4.2 or max(abs(x), abs(z)) > 3:
        return None
    return (MARMUR, 1 if int(math.floor(x) + math.floor(z)) % 2 else 2.4) if 3 < y < 22 else (MARMUR, 1.6)


B.bryla(K, trzon, -3, 3, 2, 23, -3, 3)
B.pudlo(K, (ZL, 1.6), -3, 3, 22, 23, -3, 3)
B.pudlo(K, (MARMUR, 1), -4, 4, 23, 25, -3, 3)
for s in (1, -1):  # ślimacznice
    a = 3 if s > 0 else -5
    B.pudlo(K, (ZL, 1.6), a, a + 2, 22, 25, -3, 4)
    B.pudlo(K, (ZL, 3.4), 3 if s > 0 else -4, 4 if s > 0 else -3, 23, 24, 3, 4)
B.pudlo(K, (ZL, 1.6), -5, 5, 25, 26, -4, 4)
B.pudlo(K, (ZL, 2.6), -1, 1, 26, 27, -1, 1)
B.elipsa(K, (ZL, 1.2), (0, 31, 0), (4, 4, 4), 1.6)  # gładka kula na szczycie
B.kosc("Schody")
B.pudlo("Schody", (MARMUR, 1.4), -13, 13, 0, 1, -1, 6)
B.pudlo("Schody", (MARMUR, 1), -12, 12, 1, 2, -1, 4)
for x in range(-13, 13):
    B.pola["Schody"][x, 0, 5] = (ZL, 2 if (x // 2) % 2 else 1.6)
    if -12 <= x < 12:
        B.pola["Schody"][x, 1, 3] = (ZL, 1.2 if (x // 2) % 2 else 1.6)

Z = Mieszane(0.3)
Z.kosc("Zamek")  # okrągła tarcza z dziurką od klucza
for x in range(-5, 5):
    for y in range(-5, 5):
        q = math.hypot(x + .5, y + .5)
        if q < 5:
            for z in range(2):
                Z.pola["Zamek"][x, y, z] = (ZL, 1.2 if q > 3.8 else 2.2)
            if q > 3.8:
                Z.pola["Zamek"][x, y, 2] = (ZL, .8)
Z.obraz("Zamek", "tyl", -3, 2, ["..bb..", ".bbbb.", ".bbbb.", "..bb..", "..bb..", ".bbbb."], {"b": (LAPIS, 5)})
Z.pudlo("Zamek", (ZL, 3), -7, -5, -1, 1, 0, 1)
Z.pudlo("Zamek", (ZL, 3), 5, 7, -1, 1, 0, 1)

S = Mieszane(0.5)
S.kosc("Swiatlo", neon=True)  # smugi światła z wrót na murawie: wachlarz siedmiu promieni, same wierzchy
for x in range(-16, 16):
    for z in range(0, 17):
        q = math.hypot(x + .5, z + 3.5)
        f = math.degrees(math.atan2(x + .5, z + 3.5))
        if q < 19 and abs(f) < 60:
            d = (f + 8.5) % 17 - 8.5
            if abs(d) < 4.6 - .06 * q and (q < 17 or round(f / 17) % 2 == 0):
                S.pola["Swiatlo"][x, 0, z] = "FFD75A" if q < 8 else "F2AE30" if q < 12.5 else "C47A28" if q < 16 else "8A5230"

# ================================================================ posąg: siedzący kot ze skrzydłami, na cokole
P = Mieszane(0.3)
P.kosc("Cialo", "", (0, 0, 0))
P.kosc("Glowa", "Cialo", (0, 18.5 * .3, .3))
P.kosc("Oczy", "Glowa", (0, 18.5 * .3, .3), neon=True)
P.kosc("SkrzL", "Cialo", (-3 * .3, 15 * .3, -.6))
P.kosc("SkrzP", "Cialo", (3 * .3, 15 * .3, -.6))
C = "Cialo"
# cokół
P.pudlo(C, (ZL, 2), -7, 7, 0, 1, -6, 7)
P.pudlo(C, (MARMUR, 1.8), -6, 6, 1, 7, -5, 6)
P.pudlo(C, (ZL, 1.4), -7, 7, 7, 8, -6, 7)
P.pudlo(C, (LAPIS, 2), -4, 4, 2, 6, 5, 6)
P.obraz(C, "tyl", -4, 5, ["b......b", "bb....bb", ".bb..bb.", "..bbbb.."], {"b": (ZL, 1)})
# kot: zad, tułów, pierś, łapy, ogon
P.pudlo(C, (KREM_, 2.2), -4, 4, 8, 12, -5, 2)
P.pudlo(C, (KREM_, 2), -4, 4, 11, 14, -5, 3)
P.pudlo(C, (KREM_, 1.8), -4, 4, 14, 17, -4, 3)
P.pudlo(C, (KREM_, 1.8), -3, 3, 17, 19, -3, 3)
P.pudlo(C, (KREM_, .8), -2, 2, 13, 18, 3, 4)
for s in (0, 1):
    a = 1 if s else -3
    P.pudlo(C, (KREM_, 1.6), a, a + 2, 8, 14, 3, 5)
    P.pudlo(C, (KREM_, .8), a, a + 2, 8, 9, 5, 6)
    P.pudlo(C, (KREM_, 1.8), 3 if s else -5, 5 if s else -3, 8, 11, -4, 3)
    P.pudlo(C, (KREM_, .8), 3 if s else -5, 5 if s else -3, 8, 9, 3, 5)
G = "Glowa"
P.pudlo(G, (KREM_, 1.5), -4, 4, 18, 24, -3, 4)
P.pudlo(G, (KREM_, .6), -2, 2, 18, 20, 4, 5)
P.sciany[G][(-1, 19, 4), (0, 0, 1)] = P.sciany[G][(0, 19, 4), (0, 0, 1)] = "E0705A"
P.sciany[G][(-2, 18, 4), (0, 0, 1)] = P.sciany[G][(1, 18, 4), (0, 0, 1)] = "7C4A34"
for s in (1, -1):
    for i, (x0, x1) in enumerate(((1, 4), (2, 4), (3, 4))):
        P.pudlo(G, (KREM_, 1.8), x0 if s > 0 else -x1, x1 if s > 0 else -x0, 24 + i, 25 + i, -1, 1)
    P.pudlo(G, "E88A78", 2 if s > 0 else -3, 3 if s > 0 else -2, 24, 25, 1, 2)
    for x, y in ((1, 22), (2, 22), (3, 23)):  # groźna brew
        P.sciany[G][(x if s > 0 else -x - 1, y, 3), (0, 0, 1)] = "5A3024"
    P.pudlo("Oczy", "9CEBFF", 1 if s > 0 else -3, 3 if s > 0 else -1, 21, 22, 4, 5)
    P.pola["Oczy"][(1 if s > 0 else -2), 21, 4] = "FFFFFF"
    # skrzydło: pióra rosną w górę i na zewnątrz, każde o stopień krótsze
    k = "SkrzP" if s > 0 else "SkrzL"
    for i, (dlx, y0, y1) in enumerate(((0, 13, 20), (1, 13, 23), (2, 14, 26), (3, 14, 28), (4, 15, 29), (5, 17, 29), (6, 20, 28), (7, 23, 27))):
        x = 3 + dlx if s > 0 else -4 - dlx
        for y in range(y0, y1):
            if dlx >= 6 and y % 3 == 0:  # ząbki piór na zewnętrznym brzegu
                continue
            P.pola[k][x, y, -4] = (ZL, .7) if y >= y1 - 2 else (KREM_, 3 if (y - dlx) % 3 == 0 else 1.2)  # ukośne pióra
            if dlx < 4 and y < y1 - 5:
                P.pola[k][x, y, -3] = (KREM_, 1.4)

# ================================================================ chmury
H = Mieszane(0.5, spod=.5)


def chmura(n, kule):
    H.kosc(n)
    for cx, cy, cz, r in kule:
        lo = lambda c: math.floor(c - r)
        for x in range(lo(cx), math.ceil(cx + r)):
            for y in range(0, math.ceil(cy + r)):
                for z in range(lo(cz), math.ceil(cz + r)):
                    if ((x + .5 - cx) / r) ** 2 + ((y + .5 - cy) / (r * .85)) ** 2 + ((z + .5 - cz) / (r * .8)) ** 2 <= 1:
                        H.pola[n][x, y, z] = (CHMURA, 1 if y >= cy + r * .3 else 1.8 if y >= 1.5 else 2.8)


chmura("Chmura1", ((-3.2, 1.2, 0, 3.3), (1, 2.4, -.5, 4), (4.6, 1, .4, 2.8)))
chmura("Chmura2", ((-1.8, 1, 0, 2.6), (1.6, 1.4, .2, 3)))
chmura("Chmura3", ((0, .8, 0, 2.2), (-2, .3, .5, 1.6)))

if __name__ == "__main__":
    for m, plik in ((W, "DaneWrot"), (B, "DaneBudowli"), (Z, "DaneZamka"), (S, "DaneSwiatla"), (P, "DanePosagu"), (H, "DaneChmur")):
        cel = os.path.join(CEL, plik + ".luau")
        ile = m.model("", plik=cel, gladkie=("Chmura1", "Chmura2", "Chmura3", "Swiatlo"))
        s = open(cel, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/wrota.py")
        open(cel, "w", encoding="utf-8", newline="\n").write(s)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci))
