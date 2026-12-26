# -*- coding: utf-8 -*-
"""Magma Maw z kostek: lwia paszcza z bazaltu (głowa z grzywą ze słupów, żuchwa, kły, oczy, żyły lawy), skały po bokach, pęknięcia murawy i drobiazgi.
python -B modele/skille/paszcza.py  → zrodla/pojedynek/Obrony/paszcza/DanePaszczy.luau i DaneSkal.luau (składa je Obrona.luau)
Kostka ma 0,5 studa, zero to środek linii bramki, +Z ku strzelcowi: paszcza stoi tu zamknięta, z bramką w środku pyska.
Każda kość to osobny kawał skały, bo po golu paszcza rozpada się właśnie na te kawałki. Strona „L” ma x < 0 (na ekranie z lewej)."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

K = 0.5
CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "paszcza")
BAZALT = rampa("a8a0be 7d7595 5a526f 413a54 2f293f 211c2f")
KIEL = rampa("fffdf4 fff3d6 ffe3b4 efc08e c08a7e 8a627a")
NOSEK = rampa("6e6488 4c435f 352e46 272135 1d1829 15111f")
WNETRZE, GARDLO = "B23C22", rampa("8e2c38 6c2032 4e182c 3a1326 2a0e20 1e0a1a")
LAWA = ("FFF6B0", "FFE066", "FFC23A", "FF9A20", "FF7412")  # w grze przyciemnia je żar (Obrona.luau)


NIC = {ton("FF00FF", i) for i in (-1, 0, 1)}  # znacznik ścianki, której nie będzie


class Pole(dict):
    """kostki kości, która wypełnia rowek w innej kości: ścianki zasłonięte sąsiednim kawałkiem nie powstają"""
    zajete = ()

    def __contains__(self, p):
        return dict.__contains__(self, p) or p in self.zajete


class Skala(Woksele):
    """kostki z własnym tonem każdego głazu; malowanie ścian robi skora()"""
    def __init__(self, krok):
        super().__init__(krok)
        self.baza = {}

    def glaz(self, k, x0, x1, y0, y1, z0, z1, t=2.4, faza=1, r=BAZALT):
        """pudło bez krawędzi (faza: ile kostek ścięte); t: ton przodu"""
        b = self.baza.setdefault(k, {})
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    e = sorted((min(x - x0, x1 - 1 - x), min(y - y0, y1 - 1 - y), min(z - z0, z1 - 1 - z)))
                    if e[0] + e[1] < faza:
                        continue
                    self.pola[k][x, y, z] = "000000"
                    b[x, y, z] = (r, t)
        return self

    def wytnij(self, k, *g):
        self.usun(k, *g)
        for p in [p for p in self.baza.get(k, {}) if p not in self.pola[k]]:
            del self.baza[k][p]
        return self

    def zajete(self):
        w = {}
        for k in self.pola:
            for p in self.pola[k]:
                w.setdefault(p, set()).add(k)
        return w

    def czworokaty(self, k):
        return [c for c in super().czworokaty(k) if c[2] not in NIC]

    def skora(self, paszcza=None, razem=()):
        """przód ma ton głazu, wierzch jest jasny, boki i spód ciemniejsze; ścianki styku z innym kawałkiem są rozżarzone od środka
        (między kośćmi `razem`, które nigdy się nie rozchodzą, i na bokach rowków z lawą nie ma ich wcale)"""
        zaj = self.zajete()
        for k, b in self.baza.items():
            pola = self.pola[k]
            for p, (r, t) in b.items():
                if p not in pola:
                    continue
                for d in KIER:
                    q = (p[0] + d[0], p[1] + d[1], p[2] + d[2])
                    if q in pola or (p, d) in self.sciany[k]:
                        continue
                    if q in zaj:
                        rowek = zaj[q] & self.neon and tuple(a + b for a, b in zip(q, d)) in zaj
                        kol = "FF00FF" if rowek or k in razem and zaj[q] & razem else (KIEL, 2) if r is KIEL else WNETRZE
                    elif paszcza and r is not KIEL and paszcza(*q):
                        kol = (GARDLO, 1.5 if d[1] < 0 else 2.5 if d[0] else 3)
                    elif d == (0, 0, -1):
                        kol = (r, 4.5)
                    elif d[1] < 0:
                        kol = (r, 5)
                    else:
                        x = t - 1.4 if d[1] > 0 else t + (.8 if d[0] > 0 else .5 if d[0] < 0 else 0)
                        if not d[1]:
                            if (p[0], p[1] + 1, p[2]) not in pola:
                                x -= .9
                            elif (p[0], p[1] - 1, p[2]) not in pola:
                                x += .8
                        kol = (r, max(0, min(5, round(x * 2) / 2)))
                    self.sciany[k][p, d] = kol

    def zaslon(self, *kosci):
        zaj = self.zajete()
        for k in kosci:
            self.pola[k] = Pole(self.pola[k])
            self.pola[k].zajete = zaj

    def lawa(self, do, kosci, punkty, tony=(2, 3, 2, 1, 3), oś="z"):
        """strużka lawy: w najbardziej wysuniętej kostce od przodu (z) albo z boku (x, −x) zamienia skałę na świecącą kostkę kości `do`"""
        for i, (u, v) in enumerate(punkty):
            naj = None
            for k in kosci:
                for p in self.pola[k]:
                    if oś == "z":
                        ok, w = p[0] == u and p[1] == v, p[2]
                    else:
                        ok, w = p[2] == u and p[1] == v, p[0] * (1 if oś == "x" else -1)
                    if ok and (naj is None or w > naj[0]):
                        naj = (w, k, p)
            if naj:
                _, k, p = naj
                del self.pola[k][p]
                self.baza[k].pop(p, None)
                self.pola[do][p] = LAWA[tony[i % len(tony)]]


def strona(s, x0, x1):
    return (x0, x1) if s > 0 else (-x1, -x0)


def zygzak(x, y0, y1, ziarno, szer=2, krok=(2, 4), luz=2):
    """pionowa strużka: schodzi z y0 do y1 i co kilka kostek skacze w bok"""
    r, out, x0 = random.Random(ziarno), [], x
    y = y0
    while y > y1:
        n = r.randint(*krok)
        for _ in range(n):
            if y <= y1:
                break
            out += [(x + i, y) for i in range(szer)]
            y -= 1
        nx = max(x0 - luz, min(x0 + luz, x + r.choice((-1, 1))))
        if y > y1:
            out += [(q, y + 1) for q in range(min(x, nx), max(x, nx) + szer)]
        x = nx
    return list(dict.fromkeys(out))


# ================================================================ paszcza
m = Skala(K)
m.kosc("Glowa", "", (0, 4.5, -7.0))
for s, n in ((-1, "L"), (1, "P")):
    m.kosc("Pysk" + n, "Glowa", (s * 3.2, 8.0, 4.0))
    m.kosc("Policzek" + n, "Glowa", (s * 7.6, 6.5, 0.0))
    m.kosc("Grzywa" + n, "Glowa", (s * 8.0, 7.5, -4.5))
m.kosc("Czolo", "Glowa", (0, 12.5, 0.0))
m.kosc("Korona", "Glowa", (0, 14.0, -4.0))
m.kosc("Nos", "Glowa", (0, 9.5, 5.5))
for s, n in ((-1, "L"), (1, "P")):
    m.kosc("Brew" + n, "Glowa", (s * 3.6, 12.0, 4.0))
    m.kosc("Oko" + n, "Glowa", (s * 3.75, 10.5, 3.5), neon=True)
    m.kosc("Smiech" + n, "Glowa", (s * 3.75, 10.5, 3.5), neon=True)
ZEBY_G = [("G1", -11, 6), ("G2", -5, 4), ("G3", 1, 4), ("G4", 7, 6)]
ZEBY_D = [("D1", -11, 3), ("D2", -5, 3), ("D3", 1, 3), ("D4", 7, 3)]
for n, x, h in ZEBY_G:
    m.kosc("Kiel" + n, "Glowa", ((x + 2) * K, 13 * K, 10.5 * K))
m.kosc("LawaG", "Glowa", (0, 4.5, -7.0), neon=True)
m.kosc("Zar", "Glowa", (0, 0, -4.0), neon=True)
m.kosc("Szczeka", "", (0, 0, 0))
for n, x, h in ZEBY_D:
    m.kosc("Kiel" + n, "Szczeka", ((x + 2) * K, 3 * K, 9.5 * K))
m.kosc("LawaD", "Szczeka", (0, 0, 0), neon=True)

# czaszka: dach nad bramką i ściana za nią
m.glaz("Glowa", -13, 13, 17, 23, -14, 4, 2.6, 0)
m.glaz("Glowa", -13, 13, 1, 17, -14, -9, 3, 0)
for s, n in ((-1, "L"), (1, "P")):
    # pysk: fafla z wystającą wargą, ku górze schodkami do nosa i kości pod okiem
    m.glaz("Pysk" + n, *strona(s, 0, 13), 14, 18, 2, 12, 2.8, 1)
    m.glaz("Pysk" + n, *strona(s, 2, 11), 14, 19, 10, 14, 2.2, 1)
    m.glaz("Pysk" + n, *strona(s, 1, 13), 13, 15, 3, 13, 1.8, 0)
    m.glaz("Pysk" + n, *strona(s, 2, 12), 17, 20, 2, 11, 2.5, 1)
    # policzek: trzy głazy od żuchwy po oko
    P = "Policzek" + n
    m.glaz(P, *strona(s, 13, 18), 5, 11, -7, 6, 2.9, 1)
    m.glaz(P, *strona(s, 13, 17), 10, 17, -7, 9, 2.3, 1)
    m.glaz(P, *strona(s, 11, 17), 16, 22, -7, 8, 2.7, 1)
    m.glaz(P, *strona(s, 10, 15), 21, 26, -7, 6, 2.2, 1)
    # oko: trapez opadający ku nosowi, wpuszczone pod brew
    for y, (u, v) in zip((20, 21, 22, 23), ((4, 9), (3, 10), (4, 10), (6, 10))):
        x0, x1 = strona(s, u, v)
        for x in range(x0, x1):
            w = abs(x + .5)
            m.pola["Oko" + n][x, y, 7] = LAWA[0] if 5 < w < 8 and y in (21, 22) else LAWA[1] if 4 < w < 9 and y < 23 else LAWA[3]
    for x, y in ((3, 20), (4, 20), (4, 21), (5, 21), (5, 22), (6, 22), (7, 22), (8, 21), (8, 22), (9, 20), (9, 21), (10, 20)):  # po udanej obronie: roześmiane oko
        m.pola["Smiech" + n][x if s > 0 else -x - 1, y, 7] = LAWA[1]
    # brew: skośna belka, nisko przy nosie, wysoko przy uchu
    for i, x in enumerate(range(1, 13, 2)):
        y = 22 + (0, 0, 1, 2, 2, 3)[i]
        m.glaz("Brew" + n, *strona(s, x, x + 2), y, y + (3 if i < 5 else 2), 4, 11 - (i > 2) - (i > 4), 1.8 if i % 2 else 2.0, 0)
    # grzywa: słupy bazaltu, coraz niższe ku bokom
    for x0, x1, y0, y1, z0, z1, t in ((12, 16, 18, 31, -12, -7, 2.4), (15, 19, 0, 25, -13, -8, 2.9), (14, 18, 12, 28, -9, -5, 2.0), (16, 19, 0, 20, -9, -4, 2.5), (16, 19, 0, 13, -6, -3, 2.1)):
        m.glaz("Grzywa" + n, *strona(s, x0, x1), y0, y1, z0, z1, t, 1)
    # ucho: okrągłe, z ciemnym środkiem
    m.glaz("Korona", *strona(s, 8, 14), 25, 32, -5, -2, 1.9, 2)
    m.wytnij("Korona", *strona(s, 10, 12), 27, 30, -3, -2)
# czoło: gruba kość między brwiami i dwa garby
m.glaz("Czolo", -2, 2, 19, 25, 2, 10, 2.9, 0)
m.glaz("Czolo", -9, 0, 23, 30, -5, 5, 2.4, 1)
m.glaz("Czolo", 0, 9, 23, 30, -5, 5, 2.7, 1)
m.glaz("Czolo", -4, 4, 25, 28, 3, 7, 2.1, 1)
# nos: szeroki u góry, ku wardze węższy
m.glaz("Nos", -3, 3, 18, 21, 8, 15, 2, 1, NOSEK)
m.glaz("Nos", -2, 2, 16, 18, 11, 15, 2.6, 0, NOSEK)
m.glaz("Nos", -1, 1, 13, 16, 12, 14, 3, 0, NOSEK)
# słupy za czołem: środek najwyższy
for x0, x1, y1, z0, z1, t in ((-3, 1, 36, -10, -6, 2.2), (1, 4, 34, -10, -5, 2.7), (-7, -3, 34, -9, -5, 2.6), (4, 8, 35, -11, -6, 2.1), (-11, -7, 32, -11, -6, 2.2), (8, 12, 33, -10, -6, 2.5)):
    m.glaz("Korona", x0, x1, 23, y1, z0, z1, t, 1)
# kły: pełna nasada, dalej ścięte rogi, na końcu szpic z czterech kostek
def kiel(n, x, z, y0, y1, dol):
    """od nasady y0 do czubka y1 (dol: rośnie w górę); y0 < y1 liczone w głąb od nasady"""
    dl = abs(y1 - y0)
    for i in range(dl):
        y = y0 + i if dol else y0 - 1 - i
        t = (.6 if dol else 1.0) + .25 * i * (0 if dol else 1)
        if i >= dl - (1 if dl < 4 else 2):
            pudla = [(1, 3, 1, 3)]
        elif i == 0 or dl > 4 and i == 1:
            pudla = [(0, 4, 0, 4)]
        else:
            pudla = [(0, 4, 1, 3), (1, 3, 0, 4)]
        for a, b, c, d in pudla:
            m.glaz("Kiel" + n, x + a, x + b, y, y + 1, z + c, z + d, t, 0, KIEL)


for n, x, h in ZEBY_G:
    kiel(n, x, 9, 13, 13 - h, False)
for n, x, h in ZEBY_D:
    kiel(n, x, 7, 3, 3 + h, True)
# żuchwa: podkowa z szeroką brodą
m.glaz("Szczeka", -15, 15, 0, 3, 5, 12, 2.3, 1)
m.glaz("Szczeka", -9, 9, 0, 2, 11, 14, 1.9, 1)
for s in (-1, 1):
    m.glaz("Szczeka", *strona(s, 13, 17), 0, 5, -8, 9, 2.5, 1)
    m.glaz("Szczeka", *strona(s, 12, 16), 2, 5, 6, 11, 2.1, 1)

# żar w gardle: schodkowy stos lawy na tylnej ścianie
for y, w, b in ((0, 13, 1), (1, 13, 0), (2, 12, 1), (3, 11, 2), (4, 10, 2), (5, 8, 3), (6, 7, 3), (7, 5, 4), (8, 3, 4)):
    m.pudlo("Zar", LAWA[b], -w, w, y, y + 1, -9, -8)

# żyły lawy: łzy spod oczu, szczeliny grzywy, pęknięte czoło, krople na żuchwie
for s, n in ((-1, "L"), (1, "P")):
    def lustro(pary):
        return [(x if s > 0 else -x - 1, y) for x, y in pary]
    m.lawa("LawaG", ["Policzek" + n, "Pysk" + n], lustro([(12, 21), (12, 20), (12, 19), (13, 19), (13, 18), (13, 17), (14, 17), (14, 16), (14, 15), (13, 15), (13, 14), (13, 13), (13, 12), (14, 12), (14, 11), (14, 10), (15, 10), (15, 9), (15, 8), (14, 8), (14, 7), (14, 6), (14, 5), (15, 17), (16, 17), (16, 18), (12, 8), (13, 8)]))
    m.lawa("LawaG", ["Grzywa" + n], lustro([(17, 24), (17, 23), (17, 22), (16, 22), (16, 21), (16, 20), (17, 20), (17, 19), (17, 18), (18, 18), (18, 17), (18, 16), (17, 16), (17, 15), (17, 14), (17, 13), (17, 12), (18, 12), (18, 11), (18, 10), (18, 9)]))
    m.lawa("LawaG", ["Pysk" + n], lustro([(10, 19), (10, 18), (9, 18), (9, 17), (8, 17)]))
    m.lawa("LawaD", ["Szczeka"], lustro([(14, 4), (13, 4), (13, 3), (13, 2), (12, 2), (12, 1), (11, 1), (11, 0), (10, 0), (14, 1), (14, 0), (6, 1), (6, 0), (7, 0), (5, 1)]))
m.lawa("LawaG", ["Czolo", "Korona"], [(0, 35), (0, 34), (0, 33), (-1, 33), (-1, 32), (-1, 31), (0, 31), (0, 30), (0, 29), (1, 29), (1, 28), (1, 27), (0, 27), (0, 26), (0, 25), (2, 29), (3, 29), (3, 30), (-1, 28), (-2, 28), (-3, 28), (-3, 29)])
m.lawa("LawaG", ["Korona"], [(6, 34), (6, 33), (5, 33), (5, 32), (5, 31), (-9, 31), (-9, 30), (-8, 30), (-5, 33), (-5, 32), (-4, 32), (-4, 31)])


def w_pysku(x, y, z):
    return -13 <= x < 13 and 0 <= y < 17 and -9 <= z < (5 if y < 4 else 10)


m.skora(w_pysku, {"Glowa", "Czolo", "Korona", "GrzywaL", "GrzywaP", "LawaG"})
m.zaslon("LawaG", "LawaD", "Zar", "OkoL", "OkoP")

# ================================================================ skały po bokach pyska (tylko przed linią bramki, bo za nią |x| < 9,5), lawa i pęknięcia
o = Skala(K)
for s, n in ((-1, "L"), (1, "P")):
    a, b = "Skala" + n + "1", "Skala" + n + "2"
    o.kosc(a, "", (s * 10.0, 0, 1.5))
    o.kosc("Zyla" + n + "1", a, (s * 10.0, 0, 1.5), neon=True)
    o.kosc(b, "", (s * 12.7, 0, 2.0))
    o.kosc("Zyla" + n + "2", b, (s * 12.7, 0, 2.0), neon=True)
    for x0, x1, y1, z0, z1, t in ((18, 22, 17, -3, 1, 2.5), (17, 21, 11, 1, 5, 2.1), (21, 24, 12, -2, 3, 2.9), (19, 23, 6, 4, 8, 2.4)):
        o.glaz(a, *strona(s, x0, x1), 0, y1, z0, z1, t, 1)
    for x0, x1, y1, z0, z1, t in ((23, 27, 8, -2, 2, 2.3), (23, 26, 5, 2, 6, 2.7), (26, 29, 4, 0, 3, 2.0)):
        o.glaz(b, *strona(s, x0, x1), 0, y1, z0, z1, t, 1)

    def lustro(pary):
        return [(x if s > 0 else -x - 1, y) for x, y in pary]
    o.lawa("Zyla" + n + "1", [a], lustro([(20, 16), (20, 15), (20, 14), (19, 14), (19, 13), (19, 12), (19, 11), (21, 13), (21, 12), (21, 11), (21, 10), (22, 10), (22, 9), (22, 8), (22, 7), (18, 10), (18, 9), (18, 8), (19, 8), (19, 7), (19, 6), (20, 5), (20, 4), (21, 4), (21, 3), (21, 2), (20, 2), (20, 1), (20, 0)]))
    o.lawa("Zyla" + n + "2", [b], lustro([(24, 7), (24, 6), (25, 6), (25, 5), (25, 4), (24, 4), (24, 3), (24, 2), (24, 1), (25, 1), (25, 0), (27, 3), (27, 2), (27, 1)]))
o.skora(None, set(o.pola))
o.zaslon("ZylaL1", "ZylaL2", "ZylaP1", "ZylaP2")


class Plaskie(dict):
    """rysunek na murawie: zostają same wierzchy"""
    def __contains__(self, p):
        return p[1] <= 0


# jezioro lawy pod pyskiem: jaśniejsze nurty, ciemniejszy brzeg
o.kosc("Jezioro", "", (0, 0, 0), neon=True)
for x in range(-13, 13):
    for z in range(-9, 6):
        u, v = abs(x + .5) / 13, abs(z + 1.5) / 7.6
        d = max(u, v) + .12 * math.sin(x * 1.3 + z * .8)
        if d > 1:
            continue
        nurt = math.sin(x * .55 + 1.8 * math.sin(z * .5)) + .4 * math.sin(z * .9 + x * .2)
        o.pola["Jezioro"][x, 0, z] = LAWA[4] if d > .86 else LAWA[1] if nurt > .75 else LAWA[2] if nurt > -.1 else LAWA[3]
# pęknięcia: gałęzie od łap bramkarza, pięć pierścieni wyskakuje po kolei
RYSY = 5
gal, brzeg = {}, set()
r = random.Random(12)


def galaz(x, z, kat, dl, od, gr):
    i = 0.0
    while i < dl:
        kat += r.uniform(-.55, .55)
        n = r.randint(2, 4)
        for _ in range(n * 2):
            x, z, i = x + .5 * math.cos(kat), z + .5 * math.sin(kat), i + .5
            w = od + i
            for q in ((0, 0), (1, 0), (0, 1), (1, 1)) if gr and w < 9 else ((0, 0), (1, 0)) if gr and w < 15 else ((0, 0),):
                c = (math.floor(x) + q[0], math.floor(z) + q[1])
                gal[c] = min(gal.get(c, 99), w)
        if gr and od + i > 6 and r.random() < .55:
            galaz(x, z, kat + r.choice((-1, 1)) * r.uniform(.6, 1.1), r.uniform(5, 9), od + i, False)


for i in range(9):
    galaz(0, 0, (i + .35 * r.random()) / 9 * 2 * math.pi, r.uniform(20, 27), 0, True)
for i in range(1, RYSY + 1):
    o.kosc("Rysa%d" % i, "", (0, 0, 0), neon=True)
o.kosc("Brzeg1", "", (0, 0, 0))
o.kosc("Brzeg2", "", (0, 0, 0))
for (x, z), w in gal.items():
    i = min(RYSY, 1 + int(w / 6))
    o.pola["Rysa%d" % i][x, 0, z] = LAWA[1] if w < 5 else LAWA[2] if w < 13 else LAWA[3] if w < 21 else LAWA[4]
    for q in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        if (x + q[0], z + q[1]) not in gal:
            o.pola["Brzeg%d" % (1 if w < 12 else 2)][x + q[0], 0, z + q[1]] = "3A2836"
for k in ["Jezioro", "Brzeg1", "Brzeg2"] + ["Rysa%d" % i for i in range(1, RYSY + 1)]:
    o.pola[k] = Plaskie(o.pola[k])

if __name__ == "__main__":
    for x, plik in ((m, "DanePaszczy"), (o, "DaneSkal")):
        cel = os.path.join(CEL, plik + ".luau")
        ile = x.model("", plik=cel, spoina=2)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci))
