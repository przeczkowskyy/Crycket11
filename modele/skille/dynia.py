# -*- coding: utf-8 -*-
"""Pumpkin Reaper z kostek: dyniowy łeb z grubej skórki (pokrywka, dwie połówki czaszki, dwie połówki żuchwy, w środku żar), oczy, kaptur z kocimi uszami,
płaszcz z rękawami, ogrodowe rękawice, zaokrąglona kosa ogrodowa, człony pnączy i małe dynie z buźką.
python -B modele/skille/dynia.py  → zrodla/pojedynek/Obrony/dynia/Dane{Dyni,Plaszcza,Rekawic,Kosy,Pnaczy}.luau (składa je Obrona.luau; każdy plik ma inny bok kostki)
Układ jak przy bramce: +X w prawo na ekranie, +Y w górę, +Z ku strzelcowi (kamera patrzy od +Z). Strona „L” ma x < 0.
Skórka ma grubość jednego bloku (2 kostki), a każda ścianka cięcia (paszcza, szwy między kawałkami, wnętrze) jest z miąższu: gdy dynia pęka, kawałki wyglądają jak skórka dyni z każdej strony."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "dynia")
SKORKA = rampa("ffa94a f98a2c e86c1c c44c1a 963420 6a2428")
MIAZSZ = rampa("ffe08a ffc650 ffa630 f0801e cc5a1c a0401e")
BRAZ = rampa("6a2c22 562220 441a22 341424 280f22 1c0a1c")
FIOL = rampa("c48cf2 a05ede 7e40c4 5e2c9e 441f7a 2e1658")
MROK = rampa("3a2064 2e1852 241242 1c0e36 160a2c 100722")
LIMA = rampa("dcff8e b6f05c 8ed640 64ae38 42843a 2c5e3c")
KREMR = rampa("fffaec f6ead0 e6d2b4 c8ac9c 9c8290 74607e")
OSTRZE = rampa("ffffff ece8fa cfc8ec a8a0d6 827ab8 5e5694")
PUSTE = "FF00FF"
NIC = {ton(PUSTE, i) for i in (-1, 0, 1)}  # znacznik ścianki, której nie będzie


def los(*a):
    return random.Random(repr(a)).random()


def pol(x):  # tony co pół: mniej barw, większe prostokąty
    return max(0, min(5, round(x * 2) / 2))


class Rzezba(Woksele):
    def __init__(self, krok):
        super().__init__(krok, 0, 0, 0)

    def czworokaty(self, k):
        return [c for c in super().czworokaty(k) if c[2] not in NIC]

    def cien(self, k, bez=(), wnetrze=None, rampa_wn=MIAZSZ, bok=.7, spod=1.4, wierzch=-.9):
        """boki, spód i wierzch dostają własny ton (światło z lewej u góry); wnetrze(sąsiednia kostka) → prawda albo ton: ścianka cięcia z rampy rampa_wn"""
        pola = self.pola[k]
        for p, b in pola.items():
            if isinstance(b, str):
                b = (None, 0, b)
            r, t = b[0], b[1]
            for d in KIER:
                q = (p[0] + d[0], p[1] + d[1], p[2] + d[2])
                if q in pola or (p, d) in self.sciany[k]:
                    continue
                if d in bez:
                    self.sciany[k][p, d] = PUSTE
                    continue
                w = wnetrze and wnetrze(p, q, d)
                e = wierzch if d[1] > 0 else spod if d[1] < 0 else bok if d[0] > 0 else -.1 if d[0] < 0 else 0 if d[2] > 0 else 1
                if w:
                    self.sciany[k][p, d] = (rampa_wn, pol((w if w is not True else 1.2) + .6 * e))
                elif r is not None:
                    self.sciany[k][p, d] = (r, pol(t + e))
        return self

    def przod(self, k, wiersze, x0, y0, klucz):
        """maluje ścianki od kamery: x0 to lewa kolumna, y0 górny wiersz"""
        naj = {}
        for p in self.pola[k]:
            if p[2] > naj.get(p[:2], -999):
                naj[p[:2]] = p[2]
        for i, w in enumerate(wiersze):
            for j, z in enumerate(w):
                q = (x0 + j, y0 - i)
                if z not in ". " and q in naj:
                    self.sciany[k][(q[0], q[1], naj[q]), (0, 0, 1)] = klucz[z]
        return self


# ================================================================ łeb: dynia z rzeźbioną buzią (kostka 0,4)
K = 0.4
RX, RY, RZ, TYL = 12.9, 10.2, 10.2, -6
m = Rzezba(K)
m.kosc("Pokrywa", "", (0, 8 * K, 0))
for n in "LP":
    m.kosc("Skorupa" + n, "", (0, 0, 0))
ZAWIAS = (0, -4 * K, -5 * K)
for n in "LP":
    m.kosc("Zuchwa" + n, "", ZAWIAS)
m.kosc("Zar", "", (0, 0, 0), neon=True)
for n in "LP":
    m.kosc("Oko" + n, "", (0, 0, 0), neon=True)
    m.kosc("Smiech" + n, "", (0, 0, 0), neon=True)
for n, s_ in (("L", -1), ("P", 1)):
    m.kosc("Brew" + n, "", (s_ * 6 * K, 6 * K, 0))
m.kosc("Zrenica", "", (0, 0, 0))


def d_dyni(x, y, z, o=0):
    s = lambda q: q // 2 * 2 + 1
    u, v, w = s(x) / (RX - o), s(y) / (RY - o), s(z) / (RZ - o)
    w_ = abs(u) ** 2.5 + abs(v) ** 2.7 + abs(w) ** 2.5
    if y >= 8 and abs(x) < 4 and abs(z) < 4:
        return 2  # dołek przy ogonku
    return w_


def pelna(x, y, z):
    return z >= TYL and d_dyni(x, y, z) <= 1


def skorka(x, y, z):
    return pelna(x, y, z) and d_dyni(x, y, z, 2.6) > 1


# paszcza w kolumnach |x|: od którego wiersza do którego jest szpara; zęby na zmianę z góry i z dołu
DOL_, GORA_ = [-7, -7, -7, -7, -6, -6, -5, -4, -2, 0], [-3, -3, -3, -3, -2, -2, -1, 0, 1, 2]
ZAB_G, ZAB_D = {0, 1, 6, 7}, {3, 4}
SZEW = -1


def czesc_dyni(x, y, z):
    """→ nazwa kości albo None (wycięte)"""
    a = abs(x + .5) - .5
    s = "L" if x < 0 else "P"
    zab = 8.6 if int(math.atan2(z + .5, x + .5) / math.pi * 8) % 2 else 6.6
    if y >= 8 and math.hypot(x + .5, z + .5) < zab:
        return "Pokrywa"
    if z > 0 and a <= 9:
        a = int(a)
        if y >= GORA_[a]:
            return "Skorupa" + s
        if y < DOL_[a]:
            return "Zuchwa" + s
        if a in ZAB_G and y >= GORA_[a] - 2:
            return "Skorupa" + s
        if a in ZAB_D and y < DOL_[a] + 2:
            return "Zuchwa" + s
        return None
    return ("Skorupa" if y >= SZEW else "Zuchwa") + s


for x in range(-14, 14):
    for y in range(-12, 12):
        for z in range(TYL, 12):
            if skorka(x, y, z):
                k = czesc_dyni(x, y, z)
                if k:
                    xx = abs(x + .5) / max(.35, (1 - min(.98, abs((y + .5) / RY) ** 2.7)) ** .4)  # żebra zbiegają się ku górze i dołowi
                    rowek = min(abs(xx - q) for q in (2.6, 7.4, 11.2)) < .55 and z > -3 and -9 <= y < 8
                    t = 1.6 + .055 * (x + 1) - .05 * (y + 1) + (1.4 if rowek else 0) + (1.0 if y >= 8 else 0) + (.5 if abs(x + .5) > 10 else 0)
                    m.pola[k][x, y, z] = (SKORKA, pol(t))
# grube zęby: wchodzą w głąb paszczy o jeszcze jeden blok
for k in ("SkorupaL", "SkorupaP", "ZuchwaL", "ZuchwaP"):
    for (x, y, z), b in list(m.pola[k].items()):
        a = int(abs(x + .5) - .5)
        if z > 5 and a <= 9 and ((k[0] == "S" and a in ZAB_G and GORA_[a] - 2 <= y < GORA_[a]) or (k[0] == "Z" and a in ZAB_D and DOL_[a] <= y < DOL_[a] + 2)):
            m.pola[k][x, y, z] = (SKORKA, 3)
# ogonek
for i in range(8):
    x0 = (0, 0, 0, 0, 1, 1, 2, 3)[i]
    w = 2 if i < 5 else 1 if i < 7 else 2
    m.pudlo("Pokrywa", (LIMA, 3 if i < 2 else 2.5), x0 - w, x0 + w, 8 + i, 9 + i, -w, w)

front = {}
for k in ("Pokrywa", "SkorupaL", "SkorupaP", "ZuchwaL", "ZuchwaP"):
    for p in m.pola[k]:
        if p[2] > front.get(p[:2], (-99,))[0]:
            front[p[:2]] = (p[2], k)
# oczy: wgłębienie na jedną kostkę, w nim jeden z dwóch kształtów; brew ze skórki zasłania górę oka na skos i podnosi się ze zdziwienia
OKO = {"Oko": [".xxxxxx.", "xxxxxxxx", "xxxxxxxx", "xxxxxxxx", ".xxxxxx."], "Smiech": ["..xxxx..", ".xxxxxx.", "xxx..xxx", "xx....xx", "........"]}
OX, OY = 2, 6  # kolumna przy nosie i górny wiersz
JASNE = ("FFEE9C", "FFCE48", "FFA428", "F47E1A")
gniazdo = {(OX + j, OY - i) for i in range(5) for j in range(8) if OKO["Oko"][i][j] == "x"}
OCZY_Z = 0
for s in (1, -1):
    n = "P" if s > 0 else "L"
    odb = lambda x: x if s > 0 else -x - 1
    for x, y in gniazdo:
        z, k = front[odb(x), y]
        OCZY_Z = max(OCZY_Z, z + 1)
        del m.pola[k][odb(x), y, z]
        m.pola[k][odb(x), y, z - 1] = (BRAZ, 3)
        m.sciany[k][(odb(x), y, z - 1), (0, 0, 1)] = (BRAZ, 2)
    for ksz, w in OKO.items():
        for i, r in enumerate(w):
            for j, c in enumerate(r):
                if c == "x":
                    x, y = OX + j, OY - i
                    od = max(abs(j - 3.5) / 3, abs(i - 2.6) / 1.4)
                    m.pola[ksz + n][odb(x), y, front[odb(x), y][0]] = JASNE[1 if ksz == "Smiech" else 0 if od < .9 else 1 if j < 7 and i < 4 else 2]
    for x in range(OX - 1, OX + 9):  # ciemna obwódka pod okiem i z boku
        for y in range(OY - 5, OY + 2):
            if (x, y) not in gniazdo and (odb(x), y) in front and any((x + a, y + b) in gniazdo for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                z, k = front[odb(x), y]
                if y <= OY:
                    m.sciany[k][(odb(x), y, z), (0, 0, 1)] = (BRAZ, .5)
    for j in range(9):  # brew
        x, y0 = OX - 1 + j, OY - 3 + int(j * .62)
        z = front.get((odb(x), min(OY, y0 + 1)), (8,))[0]
        m.pudlo("Brew" + n, (SKORKA, 4.5), odb(x), odb(x) + 1, y0, y0 + (3 if 0 < j < 7 else 2), min(z, 9) - 1, min(z, 9) + 2)
# nos i ciemny brzeg paszczy
for x, y in ((-2, 1), (-1, 1), (0, 1), (1, 1), (-1, 0), (0, 0)):
    z, k = front[x, y]
    m.sciany[k][(x, y, z), (0, 0, 1)] = (BRAZ, 1)
for x in range(-11, 11):
    a = int(abs(x + .5) - .5)
    if a <= 9:
        for y, w in ((GORA_[a] if a not in ZAB_G else GORA_[a], "S"), (DOL_[a] - 1, "Z")):
            z, k = front[x, y]
            if k[0] == w and not (a in ZAB_G and w == "S") and not (a in ZAB_D and w == "Z"):
                m.sciany[k][(x, y, z), (0, 0, 1)] = (SKORKA, 4.5)
for k in ("Pokrywa", "SkorupaL", "SkorupaP", "ZuchwaL", "ZuchwaP"):
    zeby = lambda p: abs(int(abs(p[0] + .5) - .5)) <= 9
    m.cien(k, wnetrze=lambda p, q, d: (pelna(*q) and (2.4 if d[2] < 0 else 1.0)) if pelna(*p) else None)
# żar: w paszczy jasny środek i ciemniejące brzegi, wyżej prosty rdzeń widoczny dopiero przez szwy
for x in range(-9, 9):
    for y in range(-9, -1):
        u = math.hypot((x // 1 + .5) / 9, (y // 1 + .5 + 6) / 5.6)
        if u <= 1.12:
            for z in (1, 2):
                m.pola["Zar"][x, y, z] = JASNE[0 if u < .42 else 1 if u < .72 else 2 if u < .98 else 3]
m.pudlo("Zar", JASNE[2], -8, 8, -1, 5, -2, 4)
m.pudlo("Zar", JASNE[3], -6, 6, 5, 7, -2, 2)
m.pudlo("Zrenica", (BRAZ, 4), -1, 1, -1, 2, 0, 1)
m.cien("Zrenica", bez=((0, 0, -1),))
m.cien("BrewL", spod=2.6).cien("BrewP", spod=2.6)

# ================================================================ kaptur, płaszcz i rękawy (kostka 0,5)
t = Rzezba(0.5)
t.kosc("Kaptur", "", (0, 0, 0))
t.kosc("Plaszcz", "", (0, 0, 0))
for n in "LP":
    t.kosc("Ramie" + n, "", (0, 0, 0))
    t.kosc("Przed" + n, "", (0, 0, 0))


def nad(u, v, n):
    return (abs(u) ** n + abs(v) ** n) ** (1 / n)


KP = t.pola["Kaptur"]
for x in range(-17, 17):
    for y in range(-13, 20):
        bx, by = x // 2 * 2 + 1, y // 2 * 2 + 1
        for z in range(-11, 7):
            f = (z // 2 * 2 + 1 + 11) / 18  # 0 z tyłu, 1 przy brzegu
            rx, ry = 11.6 + 1.6 * f, 10.0 + 1.6 * f
            if by < 0:  # w dół rozchodzi się w kołnierz
                rx += 1.6 * (-by / 12) ** 1.5
                e = abs(bx) / (rx + 2.0)
                e1 = abs(bx) / (rx - 1.0)
            else:
                e = nad(bx / (rx + 2.0), by / (ry + 6.0), 1.8)
                e1 = nad(bx / (rx - .8), by / (ry + 2.2), 1.75)
            if e > 1 or (e1 <= 1 and z >= -9):
                continue
            if by < 0 and y < -11 + int(3 * los("kap", x // 2, z // 3)):
                continue  # poszarpany dół
            kat = int(math.degrees(math.atan2(by + 4, bx)) // 15)
            KP[x, y, z] = (FIOL, pol((.6 if z >= 4 else 2.0 + (.7 if kat % 2 else 0)) + .045 * x - .03 * y))
UCHO = set()
for s in (-1, 1):  # kocie uszy: schodkowe trójkąty z pomarańczowym środkiem
    for i in range(10):
        w, sr = 4.6 - i * .42, 9.4 + .22 * i
        for x in range(2, 18):
            if abs(x + .5 - sr) <= w:
                X = x if s > 0 else -x - 1
                if nad((x + .5) / 12.4, (9.5 + i) / 13.8, 1.75) < 1:
                    continue  # nie wchodzi w otwór
                for z in range(1, 5):
                    KP.setdefault((X, 9 + i, z), (FIOL, .5 if s < 0 else 1))
                    UCHO.add((X, 9 + i, z))
                if 3 <= i < 8 and abs(x + .5 - sr) <= w - 1.2:
                    t.sciany["Kaptur"][(X, 9 + i, 4), (0, 0, 1)] = (SKORKA, 2)


def wkaptur(p, q, d):  # ścianki w środku kaptura są prawie czarne
    x, y = p[0] + .5, p[1] + .5
    if p in UCHO and nad(q[0] / 12.4, q[1] / 13.8, 1.75) > 1:
        return None
    if d[2] > 0:
        return 2.5 if p[2] < 6 and p not in UCHO else None
    return 2.5 if d[0] * x < 0 or y > 0 and d[1] < 0 else None


t.cien("Kaptur", bez=((0, 0, -1),), wnetrze=wkaptur, rampa_wn=MROK)

PL = t.pola["Plaszcz"]
for x in range(-20, 20):
    for z in range(-10, 10):
        for y in range(0, 21):
            f = 1 - y / 20
            rx = 9 + 6.0 * min(1, f * 3.2) ** .7 + 3.0 * f
            rz = 5 + 3.0 * min(1, f * 3) + 1.0 * f
            bx, bz = x // 2 * 2 + 1, z // 2 * 2 + 1
            kat = int(math.degrees(math.atan2(bz / rz, bx / rx)) // 12)
            fal = 1 + (.045 if kat % 2 else -.045)
            d = nad(bx / rx, bz / rz, 2.5) / fal
            if d <= 1 and y >= int(5 * los("dol", x // 2, z // 2)) - 1:
                PL[x, y, z] = (FIOL, pol(1.4 + (1.0 if kat % 2 else 0) + .03 * (x // 4 * 4) + 1.7 * (y // 5 * 5 / -20 + 1))) if abs(bx) > 4 or y > 17 else (MROK, 2)
t.cien("Plaszcz", bez=((0, 0, -1), (0, -1, 0)))


def rekaw(k, prof, ziarno, dol):
    P_ = t.pola[k]
    for (y0, r0), (y1, r1) in zip(prof, prof[1:]):
        for y in range(y1, y0):
            r = r0 + (r1 - r0) * (y0 - y - .5) / (y0 - y1)
            for x in range(-9, 9):
                for z in range(-9, 9):
                    if nad(x // 2 * 2 + 1, z // 2 * 2 + 1, 2.4) <= r:
                        kat = int(math.degrees(math.atan2(z // 2 * 2 + 1, x // 2 * 2 + 1)) // 40)
                        if y < dol + int(3 * los(ziarno, kat)):
                            continue
                        P_[x, y, z] = (FIOL, pol(1.5 + (.8 if (y // 4) % 2 else 0) + .06 * (x // 4 * 4)))
    dno = min(p[1] for p in P_)
    for x in range(-8, 8):  # wylot rękawa: ciemna dziura
        for z in range(-8, 8):
            for y in range(dno, dno + 5):
                if (x, y, z) in P_ and nad(x // 2 * 2 + 1, z // 2 * 2 + 1, 2.4) <= prof[-1][1] - 1.6 and y < dol + 3:
                    del P_[x, y, z]


rekaw("RamieL", [(4, 4.2), (0, 5.2), (-9, 5.0), (-16, 4.4)], "ra", -20)
rekaw("PrzedL", [(3, 4.4), (-4, 4.6), (-10, 5.6), (-15, 7.0)], "pr", -15)
t.lustro("RamieL", "RamieP").lustro("PrzedL", "PrzedP")
for n in "LP":
    t.cien("Ramie" + n, spod=2)
    t.cien("Przed" + n, spod=3)

# ================================================================ ogrodowe rękawice (kostka 0,35): palce w +Y, dłoń patrzy w −Z, kciuk po stronie +X
r = Rzezba(0.35)
for n in "LP":
    r.kosc("Dlon" + n, "", (0, 0, 0))
    r.kosc("Palce" + n, "", (0, 7 * .35, 0))
D = "DlonL"
r.pudlo(D, (LIMA, 2.5), -5, 5, -2, 1, -3, 4).pudlo(D, (LIMA, 1.5), -4, 4, -3, -2, -2, 3)
r.pudlo(D, (KREMR, 1), -4, 5, 1, 7, -2, 3).pudlo(D, (KREMR, .5), -3, 4, 2, 6, 3, 4)
r.usun(D, -4, -3, 1, 2, -2, 3)
r.pudlo(D, (KREMR, 1.5), 5, 7, 2, 6, -2, 2).pudlo(D, (KREMR, 1), 6, 8, 4, 8, -3, 1)  # kciuk
r.pudlo(D, (SKORKA, 2), -2, 2, 3, 5, 4, 5)  # łatka
F = "PalceL"
for i, (x, dl) in enumerate(((-5, 5), (-2, 6), (1, 6), (4, 5))):
    x0 = x if i else x
    r.pudlo(F, (KREMR, 1 if i % 2 else .5), x0, x0 + 2, 6, 6 + dl - 1, -2, 2)
    r.pudlo(F, (KREMR, 1 if i % 2 else .5), x0, x0 + 2, 4 + dl, 6 + dl, -4, 1)  # zgięty czubek
    if i < 3:
        r.pudlo(F, (KREMR, 3), x0 + 2, x0 + 3, 6, 8, -1, 2)
r.lustro("DlonL", "DlonP").lustro("PalceL", "PalceP")
for k in ("DlonL", "DlonP", "PalceL", "PalceP"):
    r.cien(k)

# ================================================================ kosa ogrodowa (kostka 0,4): drzewce wzdłuż Y, tępe zaokrąglone ostrze w stronę −X
o = Rzezba(0.4)
o.kosc("Kosa", "", (0, 0, 0))
o.pudlo("Kosa", (DREWNO, 2.5), -1, 1, -13, 17, -1, 1)
for y in (-11, -4, 4, 10):
    o.pudlo("Kosa", (DREWNO, 3.5), -1, 1, y, y + 1, -1, 1)
o.pudlo("Kosa", (DREWNO, 1.5), 1, 4, -7, -5, -1, 1).pudlo("Kosa", (DREWNO, 1), 4, 6, -8, -4, -1, 1)  # rączka jak w kosie ogrodowej
for x in range(-16, 1):
    s = max(0, -(x + .5) / 16)
    gora_ = 16.2 + 1.6 * math.sin(math.pi * min(1, s * 1.15)) - 8.0 * s ** 2.2
    w = 4.6 * (1 - .62 * s ** 2) if s < .93 else 1.6
    for y in range(int(round(gora_ - w)), int(round(gora_))):
        e = y - round(gora_ - w)
        o.pola["Kosa"][x, y, 0] = (OSTRZE, 0 if e < 1 else 1.5 if e < 2 else 2.5)
        if e >= 2:
            o.pola["Kosa"][x, y, -1] = (OSTRZE, 2.5)
o.pudlo("Kosa", (LIMA, 2), -2, 2, 11, 13, -2, 2).pudlo("Kosa", (SKORKA, 2), -2, 2, 13, 14, -2, 2).pudlo("Kosa", (LIMA, 1.5), -2, 2, 16, 17, -2, 2)
o.pudlo("Kosa", (LIMA, 1), 2, 5, 11, 13, 0, 1).pudlo("Kosa", (LIMA, 1.5), 3, 6, 13, 14, 0, 1)  # listek
o.cien("Kosa")

# ================================================================ pnącza i małe dynie (kostka 0,35)
v = Rzezba(0.35)
CZLONY = {"Czl1": (3, 7), "Czl1L": (3, 7), "Czl2": (2, 7), "Czl2L": (2, 7), "Czl3": (1.5, 6), "Czub": (1, 5)}
for n, (rr, dl) in CZLONY.items():  # ośmiokątny pęd ze zgrubieniem na końcu, jaśniejszy z lewej
    v.kosc(n, "", (0, 0, 0))
    w = int(rr) if rr != 1.5 else 2
    for x in range(-w, w):
        for z in range(-w, w):
            rog = (x in (-w, w - 1)) + (z in (-w, w - 1)) == 2
            for y in range(-1, dl + 1):
                if rog and (w == 3 or rr == 1.5) or rog and y > dl - 3 and w > 1:
                    continue
                v.pola[n][x, y, z] = (LIMA, 1.5 if y < dl - 2 else .5)
    if w == 3:  # zgrubienie
        v.pudlo(n, (LIMA, .5), -4, 4, dl - 3, dl - 1, -2, 2).pudlo(n, (LIMA, .5), -2, 2, dl - 3, dl - 1, -4, 4)
    if n == "Czub":
        v.pudlo(n, (LIMA, .5), 0, 3, 4, 6, -1, 1).pudlo(n, (LIMA, .5), 2, 4, 2, 5, -1, 1)
    if n.endswith("L"):  # liść: trzy schodki i jaśniejszy nerw
        for x0, x1, w_ in ((0, 1, 1), (1, 3, 3), (3, 5, 4), (5, 7, 2), (7, 8, 1)):
            v.pudlo(n, (LIMA, 2.5), w + x0, w + x1, 4 - w_, 4 + w_, 0, 1)
        v.pudlo(n, (LIMA, .5), w, w + 7, 3, 5, 0, 1)
    v.cien(n, spod=1.8, bok=1.4)
g = Rzezba(0.35)
g.kosc("Dynka", "", (0, 0, 0))
g.kosc("Buzka", "", (0, 0, 0), neon=True)
BUZ = [".y....y.", "yyy..yyy", "........", "y.y..y.y", ".yyyyyy.", "..y..y.."]
for a, y0, y1, c in ((3, 0, 1, 4), (5, 0, 8, 3), (4, 0, 8, 4), (3, 1, 7, 5)):  # trzy nałożone klocki: rogi ścięte
    for x in range(-a - 0, a):
        for y in range(y0, y1):
            for z in range(-c + 1, c):
                if y in (0, 7) and (a == 5 or c == 5):
                    continue
                ax = abs(x + .5)
                g.pola["Dynka"][x, y, z] = (SKORKA, 3 if ax in (1.5, 3.5) and z < 3 else 1.5 if x < 2 else 2)
g.pudlo("Dynka", (LIMA, 2.5), -1, 1, 8, 10, -1, 1).pudlo("Dynka", (LIMA, 1.5), 0, 2, 10, 11, -1, 1)
for i, w in enumerate(BUZ):
    for j, c in enumerate(w):
        if c == "y":
            x, y = j - 4, 6 - i
            z = max(p[2] for p in g.pola["Dynka"] if p[:2] == (x, y))
            g.pola["Buzka"][x, y, z + 1] = JASNE[1 if i > 2 else 0]
g.cien("Dynka", bez=((0, -1, 0),))


if __name__ == "__main__":
    print("oczy: przód na z = %d kostek (%.2f)" % (OCZY_Z, OCZY_Z * K))
    for x, plik in ((m, "DaneDyni"), (t, "DanePlaszcza"), (r, "DaneRekawic"), (o, "DaneKosy"), (v, "DanePnaczy"), (g, "DaneDynek")):
        cel = os.path.join(CEL, plik + ".luau")
        ile = x.model("", plik=cel, spoina=2)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci))
