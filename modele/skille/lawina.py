# -*- coding: utf-8 -*-
"""Avalanche Yeti z kostek: łeb z grzywą, żuchwa z brodą, brwi, oczy, tułów, ręce i dłonie z lodowymi pazurami, do tego śnieg, sople, gwiazda pękniętego lodu i bryła lodu na piłkę.
python -B modele/skille/lawina.py  → zrodla/pojedynek/Obrony/lawina/Dane{Yeti,Tulowia,Rak,Dloni,Sniegu,Bryly,Pekniec}.luau (składa je Obrona.luau; każdy plik ma inny bok kostki)
Układ jak przy bramce: +X w prawo na ekranie, +Y w górę, +Z ku strzelcowi (kamera patrzy od +Z). Strona „L” ma x < 0.
Futro to piętra: każde rozszerza się ku dołowi i kończy postrzępionym brzegiem, który rzuca cień na następne."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "lawina")
FUTRO = rampa("f6fcff e0eeff bcd6fa 92b4ee 5f82d4 3a539f")
CIEN = rampa("dfe9ff a9c2f2 6f8fdc 4a64b8 33468f 232f6a")  # futro w cieniu za piłką
LOD = rampa("f2ffff c4f4fc 8adcf6 55b4ee 3a84d8 2a5cb0")
NOC = rampa("3a4c94 2c3a7c 212c66 1a2354 141b44 101638")
KIEL = rampa("ffffff f4f6ff dfe6fa bcc8ee 98a6dc 7888c8")
JEZYK = rampa("ff9ab0 f0708c d24e74 a83a66 84305c 602850")
NOSEK = rampa("d684c8 a85aa8 5c4690 3a3474 2a285e 20204c")
OKO = ("F4FFFF", "9CF6FF", "46DCFF", "1EA8F0")
PUSTE = "FF00FF"
NIC = {ton(PUSTE, i) for i in (-1, 0, 1)}  # znacznik ścianki, której nie będzie


def los(*a):
    return random.Random(repr(a)).random()


class Futro(Woksele):
    def __init__(self, krok):
        super().__init__(krok, -1, 1, 0)
        self.bez = {}

    def czworokaty(self, k):
        return [c for c in super().czworokaty(k) if c[2] not in NIC]

    def futro(self, k, profil, pietra, r=FUTRO, t0=.6, dt=1.6, n=2.6, ile=16, jag=3, flar=.16, bl=2, ziarno=0):
        """profil: [(y, rx, rz, cx, cz)] od góry do dołu; pietra: y górnych granic, ostatnia liczba to dół; jag: jak długie strzępy; ile: ile kosmyków dookoła; bl: z ilu kostek są schodki w poziomie"""
        def w(y):
            for a, b in zip(profil, profil[1:]):
                if b[0] <= y <= a[0]:
                    x = (a[0] - y) / (a[0] - b[0])
                    x = x * x * (3 - 2 * x)
                    return [p + (q - p) * x for p, q in zip(a[1:], b[1:])]
            return profil[0][1:] if y > profil[0][0] else profil[-1][1:]
        gora, dol = pietra[0], pietra[-1]
        R = max(max(p[1], p[2]) + abs(p[3]) + abs(p[4]) for p in profil) * 1.3
        R = int(R) + 2
        for y in range(dol - jag - 1, gora):
            rx, rz, cx, cz = w(y // 2 * 2 + 1)
            for x in range(-R, R):
                for z in range(-R, R):
                    u, v = (x // bl * bl + bl / 2 - cx) / rx, (z // bl * bl + bl / 2 - cz) / rz
                    d = (abs(u) ** n + abs(v) ** n) ** (1 / n)
                    if d > 1.4:
                        continue
                    kos = int((math.atan2(v, u) / (2 * math.pi) + .5) * ile)
                    naj = None
                    for i, (a, b) in enumerate(zip(pietra, pietra[1:])):
                        j = int(los(ziarno, i, kos) * (jag + 1))
                        if b - j <= y < a:
                            f = min(1, (a - y - .5) / (a - b))
                            q = 1 - flar * .35 + flar * f
                            if d <= q and (naj is None or q > naj[0]):
                                naj = (q, i, f)
                    if naj:
                        _, i, f = naj
                        t = t0 + dt * (gora - (a + b) / 2) / (gora - dol) + (.9 if f < .3 and i else 0) 
                        self.pola[k][x, y, z] = (r, round(max(0, min(4.5, t)) * 2) / 2)
        return self

    def skora(self, bez=(), kosci=None, spod=.8, bok=.5):
        """boki i spód ciemniejsze niż przód, wierzch jasny (światło z lewej u góry); bez: kierunki, których nigdy nie widać"""
        for k in kosci or list(self.pola):
            if k in self.neon:
                continue
            pola = self.pola[k]
            for p, b in pola.items():
                if isinstance(b, str):
                    continue
                r, t = b
                for d in KIER:
                    if (p, d) in self.sciany[k] or (p[0] + d[0], p[1] + d[1], p[2] + d[2]) in pola:
                        continue
                    if d in bez:
                        self.sciany[k][p, d] = PUSTE
                        continue
                    x = t + (bok if d[0] > 0 else 0 if d[0] < 0 else 0 if d[2] > 0 else 1) if not d[1] else t - .2 if d[1] > 0 else t + spod  # woksele samo dodaje ton wierzchowi i spodowi
                    self.sciany[k][p, d] = (r, max(0, min(5, round(x * 2) / 2)))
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


def strona(s, x0, x1):
    return (x0, x1) if s > 0 else (-x1, -x0)


# ================================================================ łeb i tułów
m = Futro(0.4)
K = 0.4
m.kosc("Glowa", "", (0, 0, 0))
m.kosc("Szczeka", "Glowa", (0, -5 * K, -1 * K))
for s, n in ((-1, "L"), (1, "P")):
    m.kosc("Brew" + n, "Glowa", (s * 5.5 * K, 6 * K, 7 * K))
    m.kosc("Oko" + n, "Glowa", (0, 0, 0), neon=True)
    m.kosc("Smiech" + n, "Glowa", (0, 0, 0), neon=True)
# czaszka z grzywą
m.futro("Glowa", [(12, 6, 5, 0, -1), (8, 10, 7.5, 0, -1), (2, 11.6, 8, 0, -1), (-4, 11.4, 7.6, 0, -2), (-10, 9.5, 6.5, 0, -3)], [12, 7, 2, -3, -8], t0=1.1, dt=1.6, ile=22, jag=4, flar=.2, ziarno=3)
for x, h in ((-8, 1), (-6, 3), (-4, 2), (-2, 4), (0, 5), (2, 3), (4, 4), (6, 2), (8, 1)):  # czub
    for y in range(9, 12 + h):
        b = max(0, (y - 11) // 2)
        for q in range(2):
            for z in range(-5 + b, 4 - 2 * b):
                m.pola["Glowa"].setdefault((x + q, y, z), (FUTRO, 0 if x % 4 else .5))
# miejsce na twarz: płaska maska, w niej oczodoły i otwarte gardło
m.usun("Glowa", -10, 10, -13, 7, 6, 20)
m.pudlo("Glowa", (FUTRO, 2.5), -9, 9, -4, 6, 5, 7)
m.usun("Glowa", -6, 6, -13, -4, 1, 20)
m.pudlo("Glowa", (NOC, 3), -6, 6, -11, -4, -1, 1)
for s in (-1, 1):
    m.pudlo("Glowa", (NOC, 2), *strona(s, 2, 9), 0, 5, 6, 7)
    m.pudlo("Glowa", (NOC, 3), *strona(s, 2, 9), 0, 5, 5, 6)
    # pysk: dwie poduchy, z boków zwisa wąs jak sopel
    m.pudlo("Glowa", (FUTRO, .5), *strona(s, 0, 6), -4, 0, 6, 10)
    m.pudlo("Glowa", (FUTRO, 0), *strona(s, 1, 5), -3, 0, 10, 11)
    for x0, x1, y0, z1 in ((5, 7, -9, 9), (6, 8, -7, 8), (4, 5, -6, 10)):
        m.pudlo("Glowa", (FUTRO, 0 if x0 != 6 else 1), *strona(s, x0, x1), y0, -1, 6, z1)
    # górny kieł
    m.pudlo("Glowa", (KIEL, .5), *strona(s, 2, 4), -6, -4, 7, 9)
    m.pudlo("Glowa", (KIEL, 1), *strona(s, 2, 3) if s > 0 else strona(s, 2, 3), -8, -6, 7, 8)
    # brew: gruba belka futra, nisko przy nosie
    n = "L" if s < 0 else "P"
    for i, x in enumerate(range(1, 11, 2)):
        y = 3 + (0, 1, 1, 2, 3)[i]
        m.pudlo("Brew" + n, (FUTRO, 0), *strona(s, x, x + 2), y, y + (4 if 0 < i < 4 else 3), 6, 10 - (i > 2) - (i > 3) + (i == 1))
    # oko: jasny środek, ku nosowi niżej
    for y, (a, b) in zip((1, 2, 3), ((3, 6), (3, 8), (5, 8))):
        x0, x1 = strona(s, a, b)
        for x in range(x0, x1):
            w = abs(x + .5)
            m.pola["Oko" + n][x, y, 7] = OKO[0] if 4 < w < 6 and y < 3 else OKO[1] if w < 7 else OKO[2]
    for x, y in ((3, 1), (3, 2), (4, 2), (4, 3), (5, 3), (6, 3), (7, 3), (7, 2), (8, 2), (8, 1)):  # zadowolone oko
        m.pola["Smiech" + n][x if s > 0 else -x - 1, y, 7] = OKO[1]
m.pudlo("Glowa", (NOSEK, 2.5), -2, 2, 0, 2, 7, 11)
m.pudlo("Glowa", (NOSEK, 1.5), -1, 1, -1, 0, 10, 12)
m.pudlo("Glowa", (NOSEK, 0), -1, 1, 1, 2, 10, 12)
m.pudlo("Glowa", (NOC, 1), -5, 5, -5, -4, 5, 9)
# żuchwa: broda w strzępach, język, dolne kły
m.pudlo("Szczeka", (FUTRO, 1), -6, 6, -9, -6, 1, 9)
m.pudlo("Szczeka", (FUTRO, .5), -5, 5, -8, -6, 8, 10)
for i, x in enumerate(range(-6, 6, 2)):
    h = (1, 2, 1, 3, 2, 1)[i]
    m.pudlo("Szczeka", (CIEN, .5 if i % 2 else 1), x, x + 2, -9 - h, -9, 3, 8 - (i % 2))
m.pudlo("Szczeka", (JEZYK, 1), -3, 3, -6, -5, 0, 7)
m.pudlo("Szczeka", (JEZYK, .5), -2, 2, -5, -4, 0, 5)
m.pudlo("Szczeka", (NOC, 2), -5, 5, -6, -5, -1, 0)
for s in (-1, 1):
    m.pudlo("Szczeka", (KIEL, 1), *strona(s, 4, 6), -6, -4, 6, 8)
m.skora(bez=((0, 0, -1),))

# ================================================================ tułów (kostka 0,5): plecy jak zaspa, brzuch w cieniu za siatką bramki
t = Futro(0.5)
t.kosc("Tulow", "", (0, 0, 0))
t.futro("Tulow", [(26, 7, 5, 0, 1), (22, 14, 8, 0, 1), (16, 18, 9, 0, 0), (8, 18.5, 8.5, 0, 0), (0, 19, 8, 0, 0)], [26, 21, 16, 10, 5, 0], t0=.3, dt=1.6, n=3, ile=22, jag=3, flar=.16, ziarno=5)
for q in t.pola["Tulow"]:
    if q[1] < 17 and abs(q[0]) < 14 - max(0, q[1] - 12):
        t.pola["Tulow"][q] = (CIEN, 2 if q[1] > 12 else 3 if q[1] > 6 else 4)
t.usun("Tulow", -40, 40, -9, 0, -40, 40)
t.skora(bez=((0, 0, -1), (0, -1, 0)))

# ================================================================ ręce: zwisają wzdłuż −Y od stawu
r = Futro(0.5)
for n in "LP":
    r.kosc("Ramie" + n, "", (0, 0, 0))
    r.kosc("Przed" + n, "", (0, 0, 0))
r.futro("RamieL", [(5, 4, 4, 0, 0), (2, 6.8, 6.6, 0, 0), (-3, 7, 6.6, 0, 0), (-10, 5.2, 5.2, 0, 0), (-18, 4.2, 4.2, 0, 0)], [6, 0, -8, -17], t0=.2, dt=1.3, n=2.1, ile=12, jag=2, flar=.24, ziarno=8)
r.futro("PrzedL", [(4, 3.4, 3.4, 0, 0), (0, 4.4, 4.4, 0, 0), (-8, 4.4, 4.4, 0, 0), (-16, 5, 4.8, 0, 0)], [4, -2, -7, -12, -16], t0=.6, dt=.5, n=2.1, ile=12, jag=1, flar=.26, ziarno=9)
for k, zn in (("RamieL", -1), ("PrzedL", 1)):  # która strona jest u góry, gdy ręka trzyma piłkę: u ramienia −X, u przedramienia +X
    for (x, y, z), (rr, tt) in r.pola[k].items():
        q = (x + .5) * zn
        r.pola[k][x, y, z] = (rr, max(0, tt + (-.5 if q > 1.6 else .4 if q > -2 else 1.6)))
r.lustro("RamieL", "RamieP").lustro("PrzedL", "PrzedP")
r.skora(spod=-.6, bok=0)

# dłoń (kostka 0,3): nadgarstek w zerze, palce w stronę piłki (+X u lewej), piłka ma środek 4,2 studa od nadgarstka
d = Futro(0.3)
Q = 0.3
for n, s in (("L", 1), ("P", -1)):
    d.kosc("Dlon" + n, "", (0, 0, 0))
    d.kosc("PalecG" + n, "Dlon" + n, (s * 7 * Q, 3 * Q, 0))
    d.kosc("PalecD" + n, "Dlon" + n, (s * 7 * Q, -3 * Q, 0))
    d.kosc("Szron" + n, "Dlon" + n, (0, 0, 0))


def dlon(x, y, z):
    a = (abs((x - 4) / 6.4) ** 2.8 + abs(y / 6.4) ** 2.8 + abs((z + .5) / 4.8) ** 2.8)
    if a > 1:
        return None
    if x > 8.6 and abs(y) < 4:
        return (CIEN, 3.5)  # wnętrze dłoni w cieniu
    return (FUTRO, 0 if y > 2 else .5 if y > -3 else 1.5)


d.bryla("DlonL", dlon, -3, 11, -7, 7, -6, 5)
d.usun("DlonL", 9, 11, -4, 4, -4, 3)


def palec(k, gora, z0, z1, t):
    """łuk z kostek: wychodzi z dłoni, unosi się i schodzi do piłki lodowym pazurem; rowki na stawach oddzielają go od dłoni"""
    zn = 1 if gora else -1
    for i, (x, x1, a, b) in enumerate([(3, 5, 2, 8), (5, 6, 4, 9), (6, 8, 5, 10), (8, 9, 5, 9), (9, 11, 5, 9)]):
        rowek = i == 3
        y0, y1 = (a, b) if zn > 0 else (-b, -a)
        d.pudlo(k, (CIEN, 1.5) if rowek else (FUTRO, t), x, x1, y0, y1, z0 + rowek, z1 - rowek)
    y0, y1 = (4, 8) if zn > 0 else (-8, -4)
    d.pudlo(k, (LOD, 2), 11, 12, y0, y1, z0 + 1, z1 - 1)
    d.pudlo(k, (LOD, 1.5), 12, 13, *((3, 7) if zn > 0 else (-7, -3)), z0 + 1, z1 - 1)
    d.pudlo(k, (LOD, .5), 13, 14, *((3, 5) if zn > 0 else (-5, -3)), z0 + 1, z1 - 2)


palec("PalecGL", True, 0, 5, 0)
palec("PalecGL", True, -6, -1, 1)
palec("PalecDL", False, 0, 5, 0)
palec("PalecDL", False, -6, -1, 1)
# rowek między palcami i poduszka kciuka w środku dłoni
d.przod("DlonL", ["cccccc"], 4, 0, {"c": (CIEN, 1.5)})


def kolec(o, k, x, y, z, h, w, kier=(0, 0), r=LOD, t=1.0, dol=False):
    """kryształ: schodkowy szpic, lewa połowa jasna, prawa ciemniejsza"""
    for i in range(h):
        b = max(1, round(w * (1 - (i / h) ** 1.4)))
        cx, cz = x + round(kier[0] * i), z + round(kier[1] * i)
        for a in range(-b, b):
            for c in range(-b, b):
                if b > 2 and abs(a + .5) > b - 1 and abs(c + .5) > b - 1:
                    continue
                yy = y - i if dol else y + i
                o.pola[k][cx + a, yy, cz + c] = (r, t + (1 if a >= 0 else 0) - (.5 if i > h * .7 else 0))


for x, y, z, h, w, kx in ((1, 5, 0, 6, 2, .3), (4, 5, 1, 5, 2, .5), (-2, 4, 1, 4, 2, 0), (3, 5, -3, 4, 1, .2)):
    kolec(d, "SzronL", x, y, z, h, w, (kx, 0))
d.pudlo("SzronL", (LOD, 1), 0, 6, -2, 2, 4, 5)
d.pudlo("SzronL", (LOD, 1.5), 2, 8, 1, 4, 4, 5)
d.pudlo("SzronL", (LOD, .5), 1, 4, 0, 3, 5, 6)
d.pudlo("SzronL", (LOD, 2), 3, 7, -5, -2, 4, 5)
for n in ("Dlon", "PalecG", "PalecD", "Szron"):
    d.lustro(n + "L", n + "P")
d.skora()

# ================================================================ śnieg i lód wokół bramki
o = Futro(0.5)
for n, s in (("L", -1), ("P", 1)):
    o.kosc("Sople" + n + "1", "", (s * 10.5, 0, 4.0))
    o.kosc("Sople" + n + "2", "", (s * 14.0, 0, 2.5))
    o.kosc("Zaspa" + n, "", (s * 11.5, 0, 2.5))
for n, s in (("L", -1), ("P", 1)):
    f = lambda x: x if s > 0 else -x
    for x, z, h, w, kx in ((20, 7, 11, 3, .1), (24, 9, 7, 2, .3), (17, 9, 6, 2, -.2)) if s < 0 else ((22, 6, 9, 3, .15), (18, 8, 5, 2, -.1), (25, 9, 5, 2, .3)):
        kolec(o, "Sople" + n + "1", f(x), 0, z, h, w, (s * kx, 0))
    for x, z, h, w, kx in ((28, 4, 15, 4, .25), (32, 7, 8, 3, .4)) if s < 0 else ((28, 4, 17, 4, .22), (33, 6, 9, 3, .4)):
        kolec(o, "Sople" + n + "2", f(x), 0, z, h, w, (s * kx, 0))
    for x0, x1, z0, z1, y1 in ((17, 34, -2, 12, 1), (18, 31, 0, 10, 2), (21, 29, 1, 8, 3), (10, 18, 0, 5, 1)):
        for x in range(x0, x1):
            for z in range(z0, z1):
                if los(s, y1, x // 2, 0) * 2 > z1 - 1 - z or los(s, y1, z // 2, 1) * 3 > x1 - 1 - x or los(s, y1, z // 2, 2) * 2 > x - x0:
                    continue
                for y in range(y1):
                    o.pola["Zaspa" + n].setdefault((f(x) if s > 0 else f(x) - 1, y, z), (FUTRO, .5 if y == y1 - 1 else 1.5))
# lawina: trzy garby śniegu za bramką; ten sam śnieg zostaje potem jako wał u stóp yeti
for i in (1, 2, 3):
    o.kosc("Fala%d" % i, "", (0, 0, 0))
    h = (15, 18, 14)[i - 1]
    o.futro("Fala%d" % i, [(h, 3, 2, 0, 1), (h - 4, 8, 4, 0, 1), (5, 11, 6, 0, 0), (0, 12.5, 7, 0, 0)], [h, h - 5, h - 10, 0], t0=.3, dt=1.9, n=2.4, ile=16, jag=2, flar=.22, ziarno=20 + i)
    o.usun("Fala%d" % i, -40, 40, -9, 0, -40, 40)
# kopczyk na bramkarza (dziura w środku) i czapa śniegu
o.kosc("Kopczyk", "", (0, 0, 0))
for x in range(-6, 6):
    for z in range(-6, 6):
        q = math.hypot(x + .5, z + .5)
        h = 4 if q < 3.6 else 3 if q < 4.6 else 2 if q < 5.4 else 1 if q < 6.4 else 0
        h -= 1 if h > 1 and los("kop", x // 2, z // 2) > .7 else 0
        for y in range(h):
            if not (abs(x + .5) < 2 and abs(z + .5) < 1.6 and y > 2):
                o.pola["Kopczyk"][x, y, z] = (FUTRO, .5 if y == h - 1 else 1 + .5 * (3 - y))
o.skora(bez=((0, -1, 0),))
for i in (1, 2, 3):
    for q in [q for q in o.sciany["Fala%d" % i] if q[1] == (0, 0, -1)]:
        o.sciany["Fala%d" % i][q] = PUSTE

# drobne: kula śniegu, czapa, bryła lodu z oknami na piłkę
c = Futro(0.25)
c.kosc("Kula", "", (0, 0, 0))
c.elipsa("Kula", (FUTRO, 1), (0, 0, 0), (3.1, 3.1, 3.1), 2.6)
c.kosc("Czapa", "", (0, 0, 0))
c.pudlo("Czapa", (FUTRO, .5), -5, 5, 0, 1, -5, 5).pudlo("Czapa", (FUTRO, .5), -4, 4, 1, 3, -4, 4).pudlo("Czapa", (FUTRO, 0), -2, 2, 3, 4, -2, 2)
c.pudlo("Czapa", (FUTRO, 1), -5, -2, -1, 0, 4, 5).pudlo("Czapa", (FUTRO, 1), 1, 3, -1, 0, 4, 5).pudlo("Czapa", (FUTRO, 1), 4, 5, -2, 0, -2, 1).pudlo("Czapa", (FUTRO, 1), -5, -4, -1, 0, -3, 1)
c.kosc("Bryla", "", (0, 0, 0))
G = 7  # pół boku: 1,75 studa
for x in range(-G, G):
    for y in range(-G, G):
        for z in range(-G, G):
            e = sorted(min(q + G, G - 1 - q) for q in (x, y, z))  # odległość od ścian
            u = sorted((abs(x + .5), abs(y + .5), abs(z + .5)))
            if e[0] == 0 and e[1] == 0:
                continue  # ścięte krawędzie
            if e[0] <= 1 and e[1] <= 2 or e[0] <= 1 and u[0] + u[1] > 6.6:  # rama, w rogach okien schodki
                t_ = 2 if (x + y + z) % 5 == 0 and los(x // 2, y // 2, z // 2) > .5 else .5 if y > 2 or x < -3 else 1 if y > -4 else 1.5
                c.pola["Bryla"][x, y, z] = (LOD, t_)
c.pudlo("Bryla", (FUTRO, .5), -6, 6, G, G + 1, -6, 6).pudlo("Bryla", (FUTRO, 0), -4, 3, G + 1, G + 2, -4, 4)
for x, h in ((-5, 2), (-4, 3), (-1, 1), (2, 2), (4, 1)):
    c.pudlo("Bryla", (FUTRO, 1), x, x + 1, G - h, G, G - 1, G)
c.skora()


class Plaskie(dict):
    """rysunek na murawie: bez spodu"""
    def __contains__(self, p):
        return p[1] < 0 or dict.__contains__(self, p)


# gwiazda pękniętego lodu: osiem ramion jak w płatku śniegu, z odnogami; pierścienie wyskakują po kolei
g = Futro(0.6)
g.c_wierzch = 0
RYSY = 5
pola = {}


def ramie(x, z, kat, dl, od, sz, odnogi=True):
    i, k0 = 0.0, kat
    rr = random.Random(int(kat * 1000) + int(dl * 10))
    while i < dl:
        kat = k0 + rr.uniform(-.38, .38)
        for _ in range(rr.randint(3, 5) * 2):
            x, z, i = x + .5 * math.cos(kat), z + .5 * math.sin(kat), i + .5
            w = max(0, round(sz * (1 - i / dl)))
            for a in range(-w, w + 1):
                for b in range(-w, w + 1):
                    if abs(a) + abs(b) <= w:
                        q = (math.floor(x) + a, math.floor(z) + b)
                        v = (od + i, abs(a) + abs(b), w)
                        if q not in pola or v[1] < pola[q][1]:
                            pola[q] = v
        if odnogi and i > 5 and dl - i > 3:
            for s_ in (-1, 1):
                if rr.random() < .5:
                    ramie(x, z, k0 + s_ * rr.uniform(.7, .95), rr.uniform(3, 6), od + i, .6, False)


for i in range(9):
    ramie(0, 0, (i + .22 * math.sin(i * 2.1)) / 9 * 2 * math.pi + .16, (20, 16, 19, 14, 21, 15, 20, 17, 14)[i], 0, 2.6)
for i in range(1, RYSY + 1):
    g.kosc("Rysa%d" % i, "", (0, 0, 0))
for (x, z), (w, a, sz) in pola.items():
    i = min(RYSY, 1 + int(w / 4.6))
    g.pola["Rysa%d" % i][x, 0, z] = (LOD, .0 if a == 0 and (x * 7 + z * 3) % 5 else .5 if a <= 1 else 1.5 if a < sz else 2.5)
for i in range(1, RYSY + 1):
    k = "Rysa%d" % i
    g.pola[k] = Plaskie(g.pola[k])
g.skora(bez=((0, 0, -1),))


if __name__ == "__main__":
    for x, plik in ((m, "DaneYeti"), (t, "DaneTulowia"), (r, "DaneRak"), (d, "DaneDloni"), (o, "DaneSniegu"), (c, "DaneBryly"), (g, "DanePekniec")):
        cel = os.path.join(CEL, plik + ".luau")
        ile = x.model("", plik=cel, spoina=2)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci))
