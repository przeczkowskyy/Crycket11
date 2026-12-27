# -*- coding: utf-8 -*-
"""Temple Bellkeeper z kostek: olbrzymi spiżowy dzwon z łapką i pęknięciem, belka-taran, lina i kamienny lew-kot na cokole.
python -B modele/skille/dzwon.py  → zrodla/pojedynek/Obrony/dzwon/{DaneDzwonu,DaneBelki,DaneStraznikow}.luau; składa je Obrona.luau
Przód wszystkiego to +Z (ku strzelcowi), zero dzwonu leży na murawie pod jego środkiem. Dzwon jest pusty w środku, bo przy golu widać go od spodu."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "dzwon")
SPIZ = rampa("f2cf84 cf9c48 a57634 7a5630 543a2e 36242e")  # stary spiż: żółtawy brąz, nie drewno
ZL = rampa("ffe89a f6c654 dc9836 b47030 844a2c 58302c")  # złocone pasy
PATYNA = rampa("8ce0c0 58b89c 3c927e 2e6e68 284e56 22363e")  # zielony nalot w rowkach: po nim poznać stary spiż
WNETRZE = rampa("8a5432 6a3c2c 502c2a 3c2229 2e1a28 221422")
KAMIEN_ = rampa("f8f4ee dcd6d2 bcb4b6 98909c 746c80 524a64")
DRZEWO = rampa("a8584a 8a4038 6e3030 54262c 401e2a 2c1624")
SZNUR = rampa("f4d6a4 dcb47c ba8c5a 946844 6e4a3a 4c3030")


class Mieszane(Woksele):
    """świecące kości mają cień ścianek wpisany w barwę, bo Neon sam nie cieniuje"""
    TON = {(0, 0, 1): 1, (0, 1, 0): 1.10, (1, 0, 0): .76, (-1, 0, 0): .82, (0, -1, 0): .60, (0, 0, -1): .62}

    def czworokaty(self, k):
        if k not in self.neon:
            return super().czworokaty(k)
        return [(r, d, _hex(tuple(q * self.TON[d] for q in _rgb(kol)))) for r, d, kol in super().czworokaty(k) if d != (0, 0, -1)]


# ================================================================ dzwon
KR = 0.43
D = Mieszane(KR)
D.kosc("Czasza")
D.kosc("Lapka", "Czasza", neon=True)
# wiersze od dołu: (promień, barwa); u dołu kielich mocno się rozchyla, wyżej jest prawie prosty, u góry kopuła
SP, SP2 = (SPIZ, 1.6), (SPIZ, 1.3)
WIERSZE = [(13, (ZL, 1.8)), (13, (ZL, 1.2)), (12.2, (ZL, 3)), (11.8, "pas"), (11.6, "pas"), (11.8, (ZL, 1.6)), (10.9, (SPIZ, 2.4)), (10.5, "nalot"), (10.2, "nalot"), (10, SP), (9.8, SP), (9.8, SP),
           (9.5, SP), (9.5, SP2), (9.5, SP2), (9.2, SP2), (9.2, SP2), (9.2, SP2), (9, SP2), (9.8, (ZL, 1.8)), (9.8, (ZL, 1.2)), (8.8, "guzy"), (8.8, "guzy"), (8.8, (ZL, 1.6)), (7.6, SP2), (6.2, (SPIZ, 1)), (4.4, (SPIZ, .8))]
WYS = len(WIERSZE)
W_WN = 22  # do tej wysokości dzwon jest pusty


def kolo(x, z, r):
    return math.hypot(x, z) <= r and abs(x) + abs(z) <= 1.36 * r


def wnetrze(y):
    return 11.0 if y < 3 else 9.8 if y < 6 else 8.4 if y < 12 else 7.4


for y, (r, b_) in enumerate(WIERSZE):
    for x in range(-13, 13):
        for z in range(-13, 13):
            a, c = x + .5, z + .5
            if not kolo(a, c, r) or (y < W_WN and kolo(a, c, wnetrze(y))):
                continue
            f = math.degrees(math.atan2(a, c))
            if b_ == "pas":  # rowek z prostych klocków: na zmianę spiż i nalot
                kol = (PATYNA, 2) if int(math.floor((f + 367.5) / 15)) % 2 else (SPIZ, 3)
            elif b_ == "nalot":  # nalot ścieka po ściance
                kol = (PATYNA, 2.4) if math.sin(math.radians(f * 5 + 20)) > (.55 if y == 7 else .85) else (SPIZ, 2)
            elif b_ == "guzy":
                kol = (SPIZ, 2.6)
            else:
                kol = b_
            if isinstance(kol[0], (list, tuple)) and kol[0] is SPIZ and b_ not in ("pas",):  # metal: jasna smuga z lewej, druga słaba z prawej, dalej cień
                kol = (SPIZ, kol[1] + (-1.3 if -52 < f < -34 else -.6 if -66 < f < -24 else -.5 if 30 < f < 42 else .9 if 62 < f < 130 else .3 if 42 <= f else 0))
            D.pola["Czasza"][x, y, z] = kol
# wnętrze: ciemny spiż, jaśniejszy przy brzegu
for (x, y, z), b_ in list(D.pola["Czasza"].items()):
    for d in KIER:
        q = (x + d[0], y + d[1], z + d[2])
        if y > W_WN or d[1] > 0 or q in D.pola["Czasza"]:
            continue
        if d[1] < 0 and y >= 3 and not kolo(x + .5, z + .5, wnetrze(y - 1)):
            continue
        if d[1] < 0 and y >= 3:
            D.sciany["Czasza"][(x, y, z), d] = (WNETRZE, 3.4)
        elif d[1] == 0 and y < W_WN and kolo(q[0] + .5, q[2] + .5, wnetrze(y)):
            D.sciany["Czasza"][(x, y, z), d] = (WNETRZE, .4 if y < 1 else 1 if y < 3 else 2 if y < 6 else 3 if y < 12 else 4)
# guzy na barku
for i in range(16):
    f = math.radians(i * 22.5 + 11.25)
    x, z = math.floor(9.5 * math.sin(f)), math.floor(9.5 * math.cos(f))
    for y in (21, 22):
        D.pola["Czasza"].setdefault((x, y, z), (ZL, 2.2))


def wierzch(x, y, *kosci):  # pierwsza wolna kostka przed ścianą
    return max(p[2] for k in kosci for p in D.pola[k] if p[0] == x and p[1] == y) + 1


# wypukła łapka na brzuchu dzwonu: ciemna obwódka i świecące poduszki
LAPKA = ["..aa..aa..", "..aa..aa..", "aa......aa", "aa.aaaa.aa", "..aaaaaa..", "..aaaaaa..", "..aaaaaa.."]
LX, LY = -5, 16
PIKS = {(LX + c, LY - r) for r, w in enumerate(LAPKA) for c, zn in enumerate(w) if zn == "a"}
for x, y in sorted({(x + i, y + j) for x, y in PIKS for i in (-1, 0, 1) for j in (-1, 0, 1)}):
    if (x, y) not in PIKS:
        for z in range(wierzch(x, y, "Czasza") - 1, wierzch(x, y, "Czasza")):
            D.pola["Czasza"][x, y, z] = (SPIZ, 3.6)
for x, y in PIKS:
    D.pola["Lapka"][x, y, wierzch(x, y, "Czasza")] = "F2B23E"
# ucho dzwonu: gruba pętla z dwojgiem kocich uszu
C = "Czasza"
D.pudlo(C, (ZL, 2.4), -3, 3, WYS, WYS + 1, -2, 2)
for s in (-3, 1):
    D.pudlo(C, (ZL, 1.8), s, s + 2, WYS + 1, WYS + 4, -1, 1)
D.pudlo(C, (ZL, 1.4), -3, 3, WYS + 4, WYS + 6, -1, 1)
for s in (-3, 2):
    D.pudlo(C, (ZL, 1), s, s + 1, WYS + 6, WYS + 7, -1, 1)

# pęknięcie: trzy odcinki od wargi w górę, na wierzchu ściany; każdy to osobna świecąca kość
R = Mieszane(KR)
ODC = [
    ("Rysa1", [(-4, 0), (-4, 1), (-3, 1), (-3, 2), (-3, 3), (-4, 3), (-4, 4), (-5, 4), (-5, 5), (-5, 6), (-4, 6), (-4, 7), (-6, 6), (-3, 7)]),
    ("Rysa2", [(-3, 8), (-3, 9), (-2, 9), (-2, 10), (-1, 10), (-1, 11), (-1, 12), (0, 12), (0, 13), (1, 13), (1, 14), (0, 14), (2, 13), (3, 12), (-4, 9), (-5, 10)]),
    ("Rysa3", [(1, 15), (2, 15), (2, 16), (2, 17), (3, 17), (3, 18), (2, 18), (2, 19), (3, 19), (3, 20), (4, 20), (4, 21), (3, 21), (1, 17), (0, 18), (5, 19)]),
]
SZEROKIE = {"Rysa1": 2, "Rysa2": 1, "Rysa3": 1}
for n, pola in ODC:
    x0, y0 = pola[0]
    R.kosc(n, "", ((x0 + .5) * KR, y0 * KR, 9.5 * KR), neon=True)
    for x, y in pola:
        for q in range(SZEROKIE[n] if (x, y) in pola[:10] else 1):
            R.pola[n][x + q, y, wierzch(x + q, y, C, "Lapka")] = "FFF2B4" if q == 0 else "FFC840"

# ================================================================ belka: leży wzdłuż +Z, w zerze ma czoło, które uderza
B = Mieszane(0.3)
B.kosc("Belka")
for z in range(0, 15):
    for x in range(-3, 3):
        for y in range(-3, 3):
            a, c = x + .5, y + .5
            if abs(a) + abs(c) <= 4.2:
                B.pola["Belka"][x, y, z] = (DRZEWO, 1 + (x % 2) * .6)
for z in (0, 14):
    for x in range(-3, 3):
        for y in range(-3, 3):
            a, c = x + .5, y + .5
            if (x, y, z) in B.pola["Belka"]:
                B.sciany["Belka"][(x, y, z), (0, 0, -1 if z == 0 else 1)] = (SZNUR, 1.6 if max(abs(a), abs(c)) < 1 or 2 < max(abs(a), abs(c)) else 2.8)
for z0 in (1, 5, 11):
    for z in range(z0, z0 + 2):
        for x in range(-4, 4):
            for y in range(-4, 4):
                a, c = x + .5, y + .5
                if abs(a) + abs(c) <= 5.4 and (x, y, z) not in B.pola["Belka"]:
                    B.pola["Belka"][x, y, z] = (ZL, 1.4 if z == z0 else 2)
for z0 in (5, 11):  # uchwyty lin
    B.pudlo("Belka", (ZL, 1.2), -1, 1, 4, 6, z0, z0 + 2)
# lina: skręcony sznur od zera w górę
L_ = Mieszane(0.40)
L_.kosc("Lina")
for y in range(0, 66):
    for x in range(-1, 1):
        for z in range(-1, 1):
            nr = {(-1, 0): 0, (0, 0): 1, (0, -1): 2, (-1, -1): 3}[x, z]
            L_.pola["Lina"][x, y, z] = (SZNUR, 1.2 if ((y + nr) // 7) % 2 else 2.6)

# ================================================================ kamienny lew-kot: siedzi na cokole, grzywa z kędziorów
P = Mieszane(0.36)
P.kosc("Cialo")
P.kosc("Glowa", "Cialo", (0, 17 * .36, .2))
P.kosc("Oczy", "Glowa", (0, 17 * .36, .2), neon=True)
C = "Cialo"
P.pudlo(C, (KAMIEN_, 2.6), -6, 6, 0, 1, -5, 6)
P.pudlo(C, (KAMIEN_, 2), -5, 5, 1, 6, -4, 5)
P.pudlo(C, (KAMIEN_, 1.4), -6, 6, 6, 8, -5, 6)
# prosty kwadratowy wzór na cokole
P.obraz(C, "tyl", -4, 4, ["bbbbbbbb", "b......b", "b.bbbb.b", "b......b"], {"b": (KAMIEN_, 3.8)})
P.pudlo(C, (KAMIEN_, 2.2), -4, 4, 8, 13, -4, 2)
P.pudlo(C, (KAMIEN_, 2), -3, 3, 12, 17, -3, 3)
P.pudlo(C, (KAMIEN_, 1.2), -2, 2, 12, 16, 3, 4)
for s in (0, 1):
    a = 1 if s else -4
    P.pudlo(C, (KAMIEN_, 1.8), a, a + 3, 8, 13, 2, 5)
    P.pudlo(C, (KAMIEN_, 1), a, a + 3, 8, 10, 5, 6)
    for q in (0, 2):
        P.sciany[C][(a + q if False else a + 1, 8, 5), (0, 0, 1)] = (KAMIEN_, 3.8)
    P.pudlo(C, (KAMIEN_, 2), 4 if s else -5, 5 if s else -4, 8, 12, -3, 2)
P.pudlo(C, (KAMIEN_, 1.6), -1, 1, 9, 14, -6, -4)  # ogon
P.pudlo(C, (KAMIEN_, 1.2), -2, 2, 13, 16, -6, -4)
G = "Glowa"
P.pudlo(G, (KAMIEN_, 1.6), -4, 4, 17, 24, -2, 4)
P.pudlo(G, (KAMIEN_, .8), -2, 2, 17, 20, 4, 5)  # pyszczek
P.sciany[G][(-1, 19, 4), (0, 0, 1)] = P.sciany[G][(0, 19, 4), (0, 0, 1)] = "B0506A"
P.sciany[G][(-2, 18, 4), (0, 0, 1)] = P.sciany[G][(1, 18, 4), (0, 0, 1)] = (KAMIEN_, 4)
for s in (1, -1):
    m = lambda a, b: (a, b) if s > 0 else (-b, -a)
    # grzywa: kędziory schodkami wokół twarzy
    for (a, b_), (y0, y1), (z0, z1), t in (((4, 5), (14, 24), (-3, 2), 2.6), ((4, 6), (15, 18), (-2, 3), 2), ((4, 6), (19, 22), (-2, 3), 1.6), ((3, 5), (12, 15), (-1, 4), 2.2), ((0, 3), (13, 16), (3, 5), 1.4)):
        P.pudlo(G, (KAMIEN_, t), *m(a, b_), y0, y1, z0, z1)
    for y in (16, 20):
        P.sciany[G][(4 if s > 0 else -5, y, 2), (0, 0, 1)] = (KAMIEN_, 3.6)
    for i, (x0, x1) in enumerate(((1, 5), (2, 5), (3, 5))):
        P.pudlo(G, (KAMIEN_, 1.4), *m(x0, x1), 24 + i, 25 + i, -1, 1)
    P.pudlo(G, "C88A94", *m(3, 4), 24, 25, 1, 2)
    for x, y in ((1, 22), (2, 22), (3, 23)):  # groźna brew
        P.sciany[G][(x if s > 0 else -x - 1, y, 3), (0, 0, 1)] = "3E3456"
    P.pudlo("Oczy", "FFB93A", *m(1, 3), 21, 22, 4, 5)
    P.pola["Oczy"][(1 if s > 0 else -2), 21, 4] = "6A2A1C"

if __name__ == "__main__":
    for m, plik, sp in ((D, "DaneDzwonu", 2), (R, "DaneRysy", 1), (B, "DaneBelki", 1), (L_, "DaneLiny", 1), (P, "DaneStraznikow", 1)):
        cel = os.path.join(CEL, plik + ".luau")
        ile = m.model("", plik=cel, spoina=sp)
        s = open(cel, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/dzwon.py")
        open(cel, "w", encoding="utf-8", newline="\n").write(s)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci), "wierszy", WYS)
