# -*- coding: utf-8 -*-
"""Infinite Dream z kostek: deski boiska, z których zwija się rura, wyspy-krainy, zapętlone schody, chmury, kolosalny śpiący kot z księżycem i świat złożony w wachlarz z papieru.
python -B modele/skille/sen.py  → zrodla/pojedynek/Ataki/sen/{DaneRurySnu,DaneWyspSnu,DaneKrainSnu,DaneKotaSnu,DaneGlowySnu,DaneWachlarzaSnu}.luau   (jeden plik: … sen.py kot)
RURA: deska ma zero w środku bliższego końca na wewnętrznej (górnej) ścianie, −Z w głąb, +Y do środka rury. WYSPY: zero w środku wierzchu wyspy.
SCHODY: jeden obrót spirali wokół osi Z (w głąb −Z). KOT: płaskorzeźba przodem do −Z, zero na dole w środku, bez tyłu. WACHLARZ: blaszki w płaszczyźnie XY, zero w osi wachlarza."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "sen")


def los(*a):
    x = math.sin(sum(q * m for q, m in zip(a, (12.9898, 78.233, 37.719)))) * 43758.5453
    return x - math.floor(x)


def mieszaj(a, b, x):
    p, q = (tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) for s in (a, b))
    return "%02X%02X%02X" % tuple(round(u + (v - u) * max(0, min(1, x))) for u, v in zip(p, q))


def zapisz(n, krok, kosci):
    """kosci: [(nazwa, neon, [(cztery rogi w studach przeciwnie do zegara patrząc z zewnątrz, "RRGGBB")])]; wszystkie stawy w zerze"""
    barwy, siatki, ile = [], [], 0
    for k, neon, q in kosci:
        v, t = [], []
        for rogi, c in q:
            if c not in barwy:
                barwy.append(c)
            for p in rogi:
                v += [int(round(x * 1000)) for x in p]
            t.append(barwy.index(c) + 1)
        ile += 2 * len(t)
        siatki.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, q = { %s } },' % (k, "true" if neon else "false", ",".join(map(str, v)), ",".join(map(str, t))))
    w = ["-- Wygenerowane przez modele/skille/sen.py. Trójkątów: %d. Nie poprawiaj ręcznie." % ile, "return {", "\tkrok = %.4g," % krok,
         "\tbarwy = { %s }," % ", ".join('"%s"' % b for b in barwy), "\tkosci = {"] + ['\t\t{ "%s", "", 0, 0, 0 },' % k for k, _, _ in kosci] + ["\t},", "\tsiatki = {"] + siatki + ["\t},", "}", ""]
    pl = os.path.join(CEL, n + ".luau")
    open(pl, "w", encoding="utf-8", newline="\n").write("\n".join(w))
    znakow = os.path.getsize(pl)
    assert znakow < 190000, "%s: %d znaków, a skrypt w Roblox mieści 199 999" % (n, znakow)
    print(n, "trójkątów", ile, "znaków", znakow, {k: 2 * len(q) for k, _, q in kosci})


def pudlo(x0, x1, y0, y1, z0, z1, c, bez="", jasny=1, ciemny=1):
    """sześć ścian; bez: litery ścian do pominięcia (g góra, d dół, p przód −Z, t tył +Z, l −X, r +X)"""
    g, d = ton(c, -jasny), ton(c, ciemny)
    s = {"g": ([(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], g), "d": ([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], d),
         "p": ([(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)], c), "t": ([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], c),
         "l": ([(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)], ton(c, .5)), "r": ([(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)], ton(c, .5))}
    return [q for k, q in s.items() if k not in bez]


def z_wokseli(m, k, krok=None, tyl=True):
    """czworokąty kości z Wokseli w studach; tyl=False pomija ściany patrzące w +Z"""
    e = krok or m.krok
    return [([tuple(x * e for x in p) for p in r], c) for r, d, c in m.czworokaty(k) if tyl or d != (0, 0, 1)]


# ================================================================ RURA: 20 desek, z daleka coraz węższych (perspektywa na niby: rura wygląda na trzy razy dłuższą)
N, R0, R1, DL, KAWALKOW = 20, 8.6, 2.5, 24.0, 12
GRUBA = .9
TR = ["43C294", "38AC88"]  # dwa pasy murawy przy wejściu, w głąb schodzą w fiolet
GLAB, LINIA = "3A2C92", "EAF6F0"


def deska(nr, linia=False):
    q = []
    t = math.tan(math.pi / N)
    pol = lambda z: (R0 + (R1 - R0) * z / DL) * t * 1.01  # połowa szerokości na głębokości z
    for j in range(KAWALKOW):
        z0, z1 = DL * j / KAWALKOW, DL * (j + 1) / KAWALKOW
        a, b = pol(z0), pol(z1)
        h = .16 if j % 2 else 0
        g = (j / (KAWALKOW - 1)) ** 1.15
        for s in (-1, 0):  # dwie kolumny pikseli
            c = mieszaj(TR[(j + (s if los(j, nr, s) > .72 else 0)) % 2], GLAB, g * .92)
            if los(j, nr, s, ) > .86:
                c = ton(c, -.7)
            if j == 5:
                c = mieszaj(LINIA, GLAB, g * .7)  # środkowa linia boiska zamyka się w pierścień
            if linia and s == 0:
                c = mieszaj(LINIA, GLAB, g * .9)
            x0, x1, x2, x3 = (s * a, (s + 1) * a, (s + 1) * b, s * b)
            q.append(([(x0, h, -z0), (x1, h, -z0), (x2, h, -z1), (x3, h, -z1)], c))
        if h:  # próg: jasny brzeg od strony wejścia
            q.append(([(-a, 0, -z0), (a, 0, -z0), (a, h, -z0), (-a, h, -z0)], mieszaj("5FD0A0", "7A5CE0", g)))
        else:
            q.append(([(a, 0, -z0), (-a, 0, -z0), (-a, .16, -z0), (a, .16, -z0)], "1A2A5C")) if j else None
    a, b = pol(0), pol(DL)
    q.append(([(-a, -GRUBA, 0), (a, -GRUBA, 0), (a, -.28, 0), (-a, -.28, 0)], ("2B7F5E", "24704F")[nr % 2]))  # gruby brzeg wejścia
    q.append(([(-a, -.28, 0), (a, -.28, 0), (a, 0, 0), (-a, 0, 0)], "A4FFCC"))
    for j in range(4):  # spód: ziemia z fioletowym cieniem
        z0, z1 = DL * j / 4, DL * (j + 1) / 4
        a, b = pol(z0), pol(z1)
        q.append(([(a, -GRUBA, -z0), (-a, -GRUBA, -z0), (-b, -GRUBA, -z1), (b, -GRUBA, -z1)], ("5A3A5E", "4A3058")[(j + nr) % 2]))
    # brzegi desek: widać je, gdy rura rozkwita
    a, b = pol(0), pol(DL)
    for s in (-1, 1):
        r = [(s * a, -GRUBA, 0), (s * b, -GRUBA, -DL), (s * b, 0, -DL), (s * a, 0, 0)]
        q.append((r if s > 0 else r[::-1], "2A4A6A"))
    return q


def drzewo(z, h, barwy):  # na zewnątrz rury: rośnie w −Y
    pien, c1, c2 = barwy
    w = []

    def p(x0, x1, y0, y1, a, b_, c):
        w.extend(pudlo(x0, x1, -y1, -y0, a, b_, c, jasny=0))
    y = GRUBA
    p(-.4, .4, y, y + .34 * h, z - .4, z + .4, pien)
    p(-1.7, 1.7, y + .30 * h, y + .62 * h, z - 1.7, z + 1.7, c2)
    p(-1.25, 1.25, y + .62 * h, y + .84 * h, z - 1.25, z + 1.25, c1)
    p(-.7, .7, y + .84 * h, y + h, z - .7, z + .7, ton(c1, -1))
    return w


def plot():  # sztachety dookoła wejścia, na zewnątrz
    w = pudlo(-.17, .17, -GRUBA - 1.5, -GRUBA, -1.35, -1.0, "9A5A48", "g")
    for y in (.45, 1.0):
        a = 1.36 * (1 + (GRUBA + y) / R0)
        w += pudlo(-a, a, -GRUBA - y - .16, -GRUBA - y + .06, -1.28, -1.1, "7E4644", "lr")
    return w


def bramka_zabawka(z):  # wisi na suficie
    w, C = [], "F2F0FF"
    X, H, D, g = 2.6, 3.2, 1.5, .30
    for s in (-1, 1):
        w += pudlo(s * X - g / 2, s * X + g / 2, 0, H, z - g / 2, z + g / 2, C)
        w += pudlo(s * X - .08, s * X + .08, 0, .16, z - D, z, "A9A4DC")
        w += pudlo(s * X - .08, s * X + .08, 0, H * .8, z - D - .08, z - D + .08, "A9A4DC")
    w += pudlo(-X - g / 2, X + g / 2, H, H + g, z - g / 2, z + g / 2, C)
    for i in range(1, 7):
        x = -X + 2 * X * i / 7
        w += pudlo(x - .05, x + .05, 0, H * .85, z - D - .05, z - D + .05, "8F8ACB", "gdlr")
    for i in range(1, 5):
        y = H * .85 * i / 4
        w += pudlo(-X, X, y - .05, y + .05, z - D - .05, z - D + .05, "8F8ACB", "gdlr")
    return w


def rura():
    D = {"A": deska(1), "B": deska(2), "Linia": deska(3, True)}
    D["PlotA"] = deska(4) + plot()
    D["Drzewo1"] = deska(5) + plot() + drzewo(-3.6, 5.2, ("6E3E54", "46B49A", "2E8C86"))
    D["Drzewo2"] = deska(6) + plot() + drzewo(-3.4, 4.4, ("6E3E54", "5C8CF0", "3E62C8"))
    D["Drzewo3"] = deska(7) + plot() + drzewo(-3.6, 5.6, ("6E3E54", "B07CF2", "7C4CCC"))
    D["Drzewo4"] = deska(8) + plot() + drzewo(-3.4, 4.8, ("6E3E54", "F088B8", "B8508E"))
    D["Bramka"] = deska(9) + bramka_zabawka(-9.0) + plot()
    zapisz("DaneRurySnu", .5, [(k, False, q) for k, q in D.items()])


def cieniuj(q, gora=-.6, bok=.5, dol=1.2):
    """świecąca bryła nie ma cieni, więc ściany dostają tony od razu w barwie: wierzch jaśniejszy, boki i spód ciemniejsze"""
    w = []
    for r, c in q:
        a, b = [r[1][i] - r[0][i] for i in range(3)], [r[2][i] - r[0][i] for i in range(3)]
        n = (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
        i = max(range(3), key=lambda k: abs(n[k]))
        w.append((r, ton(c, gora if i == 1 and n[1] > 0 else dol if i == 1 else bok if i == 0 else 0)))
    return w


# ================================================================ WYSPY
KW = .55


KP = .92  # podstawa wyspy ma większe piksele niż to, co na niej stoi
PODST = {}


def podstawa(m, k, r, gora, bok, skala, gleb, ziarno, krople=None):
    """okrągła wyspa: dwie warstwy wierzchu i skała, która zwęża się w dół; r i gleb w pikselach podstawy"""
    p = PODST[k] = Woksele(KP, brzeg=0)
    p.kosc(k)
    for x in range(-r - 1, r + 1):
        for z in range(-r - 1, r + 1):
            d = math.hypot(x + .5, z + .5)
            if d > r:
                continue
            p.pola[k][x, -1, z] = gora
            p.pola[k][x, -2, z] = bok
            for y in range(3, gleb + 3):
                if d < r * (1 - ((y - 2) / (gleb + 1)) ** 1.5) + .2 * (los(x, z, ziarno) > .8):
                    p.pola[k][x, -y, z] = krople if krople and y == 3 and (x + z) % 3 == 0 and d > r - 1.5 else skala[min(len(skala) - 1, (y - 3) * len(skala) // gleb)]


def wyspy():
    m = Woksele(KW, brzeg=0)
    for n in ("Laka", "Pustynia", "Candy", "Lod", "Miasto", "Wulkan"):
        m.kosc(n)
    for n in ("MiastoS", "WulkanS", "LodS"):
        m.kosc(n, neon=True)
    # łąka: wielkie drzewo i kwiaty
    podstawa(m, "Laka", 6, "7CD84A", "4FA838", ["8A5A3C", "74483C", "5C3A44"], 5, 1)
    m.pudlo("Laka", "8E5A34", -1, 2, 0, 6, -1, 2)
    for s, r in (((.5, 9, .5), (5.8, 3.6, 5.8)), ((.5, 12, .5), (3.6, 2.4, 3.6))):
        m.elipsa("Laka", "58BC3C", s, r, 2.4)
    m.maluj("Laka", "86E254", lambda x, y, z: y > 11.5)
    for i in range(9):
        f = i * 2.4
        m.pudlo("Laka", ("FFF4FA", "FF86C0", "FFD84A")[i % 3], *(lambda x, z: (x, x + 1, 0, 1, z, z + 1))(round(7.6 * math.cos(f)), round(7.6 * math.sin(f))))
    # pustynia: piramida i kaktus
    podstawa(m, "Pustynia", 6, "FFD27A", "E8A64E", ["D89048", "B8703E", "8E5244"], 5, 2)
    for i in range(6):
        m.pudlo("Pustynia", ("F6BE5C", "E8A648")[i % 2], -7 + i, 5 - i, i * 1, i + 1, -5 + i, 7 - i)
        m.pudlo("Pustynia", ("F6BE5C", "E8A648")[i % 2], -7 + i, 5 - i, i * 1, i + 1, -5 + i, 7 - i)
    m.pudlo("Pustynia", "FFE9A0", -2, 0, 6, 8, 0, 2)
    m.pudlo("Pustynia", "5A3A4A", -2, 0, 0, 2, -6, -4)
    m.pudlo("Pustynia", "3FA85A", 6, 8, 0, 7, -3, -1).pudlo("Pustynia", "3FA85A", 8, 10, 3, 4, -3, -1).pudlo("Pustynia", "3FA85A", 9, 10, 4, 6, -3, -1).pudlo("Pustynia", "3FA85A", 4, 6, 2, 3, -3, -1).pudlo("Pustynia", "3FA85A", 4, 5, 3, 5, -3, -1)
    # candy: lizak ze spiralą, laska i ciastko
    podstawa(m, "Candy", 6, "FFC4E4", "FF8CC8", ["B8A0F0", "8CB4F6", "7A6CD0"], 5, 3, "FF8CC8")
    m.pudlo("Candy", "FFF6FF", -3, -2, 0, 7, 0, 1)
    for x in range(-9, 4):
        for y in range(5, 18):
            a, b = x + 2.5 - .5 + .5, y - 10.5
            r, f = math.hypot(a, b), math.atan2(b, a)
            if r < 5.9:
                m.pudlo("Candy", "FF5CB0" if math.sin(f + r * 1.25) > 0 else "FFE4F6", x, x + 1, y, y + 1, -1, 1)
    for i in range(8):
        m.pudlo("Candy", "F04A6A" if i % 4 < 2 else "FFF6FF", 7, 9, i, i + 1, -1, 1)
    m.pudlo("Candy", "F04A6A", 5, 9, 8, 10, -1, 1).pudlo("Candy", "FFF6FF", 4, 6, 6, 9, -1, 1)
    m.pudlo("Candy", "D88A4A", 2, 6, 0, 2, -6, -2).pudlo("Candy", "FFE4F6", 1, 7, 2, 4, -7, -1).pudlo("Candy", "FF9CD0", 2, 6, 4, 5, -6, -2).pudlo("Candy", "F04A6A", 3, 5, 5, 7, -5, -3)
    # lodowiec: kryształy
    podstawa(m, "Lod", 6, "D8F6FF", "A6E0FF", ["8CC4F6", "6C9CE8", "5A74D0"], 5, 4)
    for x, z, r, h in ((-1, 1, 3.4, 15), (-6, 0, 2.4, 9), (4, 2, 2.6, 10.5), (1, -5, 2.2, 6)):
        for y in range(int(h)):
            q = r * (1 - (y // 3 * 3 / h) ** 1.5)
            m.bryla("Lod", lambda a, b, c: ("BFEFFF" if a < x else "7CC4F8") if max(abs(a - x), abs(c - z)) <= max(.5, q) and abs(a - x) + abs(c - z) <= max(.5, q) * 1.5 else None, x - 5, x + 6, y, y + 1, z - 5, z + 6)
    # miasto: wieże i świecące okna
    podstawa(m, "Miasto", 6, "8C5CE0", "6A40C0", ["5A34A8", "46288C", "341E70"], 5, 5)
    for i, (x, z, w_, h, c) in enumerate(((-7, 1, 3, 8, "5A48C8"), (-4, 2, 4, 14, "8A4CD8"), (0, 3, 3, 10, "4A3CB0"), (3, 1, 4, 16, "2E9CC0"), (7, 0, 2, 9, "3E70D0"), (-2, -4, 3, 7, "B04CC0"), (2, -5, 3, 5, "5A48C8"), (-7, -4, 3, 5, "3E70D0"))):
        m.pudlo("Miasto", c, x, x + w_, 0, h, z, z + 3)
        for y in range(1, h - 1, 2):
            for a in range(x, x + w_):
                if los(a, y, i) > .62:
                    m.pudlo("MiastoS", ("FFE27A", "FF8CE0", "7CF4FF")[int(3 * los(a, y, i + 9))], a, a + 1, y, y + 1, z - 1, z)
    # wulkan: stożek i lawa
    podstawa(m, "Wulkan", 6, "4A3A4C", "3A2C40", ["33263C", "2A2036", "221A30"], 5, 6)
    for y in range(9):
        r = 7.4 - 1.24 * (y // 2)
        m.bryla("Wulkan", lambda a, b, c: ("5C4650" if b // 2 % 2 else "4A3844") if math.hypot(a, c) < r else None, -9, 9, y, y + 1, -9, 9)
    for (x, y, z) in list(m.pola["Wulkan"]):
        a, b = x + .5, z + .5
        f, r = math.atan2(b, a), math.hypot(a, b)
        if 0 <= y <= 9 and r > 7.4 - 1.24 * (y // 2) - 1.5 and any(abs((f - f0 + math.pi + .16 * math.sin(y // 2 * 2.2 + f0)) % math.tau - math.pi) < .24 for f0 in (-1.6, -.4, .9, 2.4)):
            del m.pola["Wulkan"][x, y, z]
            m.pola["WulkanS"][x, y, z] = "FFB638" if y // 2 % 2 else "FF8A2A"
        elif y == 8 and r < 1.9:
            m.pola["WulkanS"][x, y + 1, z] = "FFD85A"
    Q = [(k, k in m.neon, z_wokseli(m, k) + (z_wokseli(PODST[k], k) if k in PODST else [])) for k, _, _ in m.kosci if m.pola[k]]
    # schody: wstęga stopni nawinięta na niewidzialną rurę; patrząc w głąb widać wierzchy stopni, a środek zostaje pusty
    s = []
    KROKOW = 22
    for i in range(KROKOW):
        f = math.radians(300) * i / KROKOW
        r, z = 7.0 + .10 * i, -.78 * i
        u, v = (math.cos(f), math.sin(f)), (-math.sin(f), math.cos(f))
        c = ("EFDCFF", "CDAAF8")[i % 2]
        for pu in pudlo(r, r + .85, -1.04, 1.04, z - 3.2, z, c, jasny=-2, ciemny=0):
            s.append(([(p[0] * u[0] + p[1] * v[0], p[0] * u[1] + p[1] * v[1], p[2]) for p in pu[0]], pu[1]))
    Q.append(("Schody", True, s))
    # chmury
    c = Woksele(1.15, brzeg=0)
    C3 = ["F8DEFA", "E2BCF6", "C698F0", "A878E4", "8A5CD4"]
    for n, bryly in (("Chmura1", (((-1, 1, 0), (3.4, 4.6, 2.4)), ((-5, 1, .5), (2.8, 2.6, 2)), ((4, 1, .5), (3.2, 3.2, 2)))), ("Chmura2", (((-2, 1, 0), (3.2, 3.2, 2)), ((3, 1, .5), (3.4, 4.8, 2.4)))), ("Chmura3", (((0, 1, 0), (2.8, 4.0, 2)), ((-4, 1, .5), (2.4, 2.2, 1.8)), ((4, 1, .5), (2.6, 2.6, 1.8))))):
        c.kosc(n)
        for sr, r in bryly:
            c.elipsa(n, "x", sr, r, 2.2)
        c.usun(n, -30, 30, -9, 0, -30, 30)
        for p in c.pola[n]:
            c.pola[n][p] = C3[max(0, min(4, 4 - p[1]))]
        Q.append((n, True, cieniuj(z_wokseli(c, n))))
    druga = ("Miasto", "MiastoS", "Wulkan", "WulkanS", "Chmura1", "Chmura2", "Chmura3")
    zapisz("DaneWyspSnu", KW, [q for q in Q if q[0] not in druga])
    zapisz("DaneKrainSnu", KW, [q for q in Q if q[0] in druga])


# ================================================================ KOLOSALNY KOT: mapa wysokości widziana z przodu (u w prawo patrzącego, y w górę), jedna kostka = 1
PAL = ["FFE2AC", "FFC67A", "FBA04C", "EA7E3C", "CC5C40", "9E4456", "713466", "4C2868", "362058"]
GRUBE = ("Cialo", "Ogon")  # części z pikseli 2 × 2
KSM, KSR = (14.0, 9.0), 12.5  # księżyc: środek i promień


def elip(u, y, c, r, zc, rz, w=2.0, kat=0.0):
    a, b = u - c[0], y - c[1]
    k, s = math.cos(math.radians(kat)), math.sin(math.radians(kat))
    a, b = a * k + b * s, -a * s + b * k
    q = abs(a / r[0]) ** w + abs(b / r[1]) ** w
    return zc + rz * (1 - q) ** .5 if q < 1 else None


OGON = [(-27, 24, 5.6), (-30.5, 15, 6.0), (-27, 7.5, 6.0), (-19, 3.8, 5.6), (-10, 3.2, 5.2), (-2, 4.0, 4.6), (4, 5.6, 3.8)]


def ogon(u, y):
    naj = None
    for (a, b) in zip(OGON, OGON[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        s = max(0, min(1, ((u - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy)))
        r = a[2] + (b[2] - a[2]) * s
        d = math.hypot(u - a[0] - s * dx, y - a[1] - s * dy)
        if d < r:
            z = 7 + r * (1 - (d / r) ** 2) ** .5
            if naj is None or z > naj[0]:
                naj = (z, OGON.index(a) + s)
    return naj


GLOWA = ((-4, 22.5), (16.5, 12.0), -7)  # środek, promienie, pochylenie


def czesci_kota(u, y):
    """→ lista (kość, wysokość ku patrzącemu, rodzaj, dodatek)"""
    w = []
    z = elip(u, y, KSM, (KSR, KSR), 3, 8)
    if z is not None:
        w.append(("Ksiezyc", z, "k", 0))
    z = elip(u, y, (5, 20), (29, 18), -6, 7, 2.3)
    if z is not None:
        w.append(("Cialo", z, "f", 0))
    z = elip(u, y, (24, 13), (12, 15.5), -4, 9, 2.2)  # biodro
    if z is not None:
        w.append(("Cialo", z, "f", 0))
    o = ogon(u, y)
    if o:
        w.append(("Ogon", o[0], "o", o[1]))
    c, r, kat = GLOWA
    z = elip(u, y, c, r, 0, 10.5, 2.7, kat)
    if z is not None:
        w.append(("Glowa", z, "g", 0))
    k, s = math.cos(math.radians(kat)), math.sin(math.radians(kat))
    a, b = (u - c[0]) * k + (y - c[1]) * s, -(u - c[0]) * s + (y - c[1]) * k
    for n, x0, sz, wy, odch in (("UchoL", -10.4, 5.6, 12.5, -2.0), ("UchoP", 9.0, 5.6, 12.5, 2.0)):
        h = (b - 8.0) / wy
        if 0 <= h <= 1 and abs(a - (x0 + odch * h)) < sz * (1 - h) + .6:
            srodek = abs(a - (x0 + odch * h)) < (sz - 2.0) * (1 - h) - .3 and h < .78
            w.append((n, 3.6 - 2 * h - (1.6 if srodek else 0), "r" if srodek else "u", h))
    z = elip(u, y, (3.2, 6.6), (6.6, 5.6), 7, 7.5, 2.5, 14)  # łapa obejmuje księżyc
    if z is not None:
        w.append(("Lapa", z, "l", 0))
    return w


def kot():
    m = Woksele(1, wierzch=0, spod=0, brzeg=0)
    for n in ("Cialo", "Ogon", "Glowa", "UchoL", "UchoP", "Lapa"):
        m.kosc(n)
    for n in ("Ksiezyc", "Oko", "Zrenica", "Blik"):
        m.kosc(n, neon=True)
    m.kosc("Powieka")
    U, H = range(-37, 38), range(0, 44)
    pole = {}
    for u in U:
        for y in H:
            grube = [(n, z, rodz, x) for n, z, rodz, x in czesci_kota(u // 2 * 2 + 1, y // 2 * 2 + 1) if n in GRUBE]
            for n, z, rodz, x in grube + [q for q in czesci_kota(u + .5, y + .5) if q[0] not in GRUBE]:
                if (n, u, y) not in pole or pole[n, u, y][0] < z:
                    pole[n, u, y] = (z, rodz, x)

    def swiatlo(n, u, y, z):  # światło księżyca z prawej u dołu i słabe światło nieba z góry
        def h(a, b):
            p = pole.get((n, a, b))
            return p[0] if p else z - 2.2
        e = 2 if n in GRUBE else 1
        gx, gy = (h(u + e, y) - h(u - e, y)) / 2 / e, (h(u, y + e) - h(u, y - e)) / 2 / e
        nl = math.sqrt(gx * gx + gy * gy + 1)
        nx, ny, nz = -gx / nl, -gy / nl, 1 / nl
        lx, ly, lz = KSM[0] - u, KSM[1] + 1 - y, 15 - z
        d = math.sqrt(lx * lx + ly * ly + lz * lz)
        lam = max(0, (nx * lx + ny * ly + nz * lz) / d)
        return 1.55 * lam / (1 + (d / 24) ** 2) + .30 * max(0, ny) + .20 * nz

    for (n, u, y), (z, rodz, x) in pole.items():
        j = swiatlo(n, u // 2 * 2, y // 2 * 2, pole.get((n, u // 2 * 2, y // 2 * 2), (z,))[0])
        i = max(0, min(8, int((1.12 - j) * 8.2)))
        c = PAL[i]
        if rodz == "k":
            r = math.hypot(u + .5 - KSM[0], y + .5 - KSM[1]) / KSR
            c = "FFF3C6" if r < .45 else "FFE79E" if r < .72 else "FFD676" if r < .9 else "FFBE58"
            for a, b, q in ((-4, 5, 2.4), (4, 1, 3.0), (-1, -5, 2.0), (6, 7, 1.7), (-8, -1, 1.6)):
                if math.hypot(u + .5 - KSM[0] - a, y + .5 - KSM[1] - b) < q:
                    c = "FFD27C" if r < .7 else "F8B658"
        elif rodz == "r":
            c = mieszaj(PAL[min(8, i + 1)], "C2407A", .45)
        elif rodz == "f":  # pręgi na grzbiecie, prostopadle do jego łuku
            f = math.degrees(math.atan2(y // 2 * 2 + 1 - 8, u // 2 * 2 + 1 - 10))
            if math.hypot(u - 10, y - 8) > 17 and (f + 180) % 24 < 8:
                c = PAL[min(8, i + 1)]
        elif rodz == "o":
            if x > 5.25:
                c = mieszaj(c, "FFF2E2", .62)  # jasny koniec ogona
            elif int(x * 1.9) % 2 and i < 8:
                c = PAL[min(8, i + 1)]
        elif rodz == "l":
            c = mieszaj(c, "FFF0E0", .55)
            if y < 6 and (u in (0, 1) or u in (5, 6)) and y > 1:
                c = "B06458"
        elif rodz in "gu":
            k, s = math.cos(math.radians(GLOWA[2])), math.sin(math.radians(GLOWA[2]))
            a, b = (u + .5 - GLOWA[0][0]) * k + (y + .5 - GLOWA[0][1]) * s, -(u + .5 - GLOWA[0][0]) * s + (y + .5 - GLOWA[0][1]) * k
            if rodz == "g":
                if (a / 6.8) ** 2 + ((b + 6.2) / 4.4) ** 2 < 1:
                    c = mieszaj(c, "FFF2E0", .58)  # pyszczek
                if b > 6.2 - .1 * abs(a) and int(abs(a) + 1.5) % 4 < 2 and abs(a) < 8 and b < 11.6 - .25 * abs(a) + (1.5 if abs(a) < 2 else 0):
                    c = PAL[min(8, i + 2)]  # pręgi na czole
                if abs(a) > 12 and int(b + 20) % 4 == 0 and -5 < b < 2:
                    c = PAL[min(8, i + 2)]
        gl = 2 * int(round(z / 2)) + (n in ("Glowa", "Lapa")) if rodz not in "ur" else int(round(z))
        for zz in range(0, 7):  # tylko skorupa: tyle warstw, ile trzeba na uskoki
            m.pola[n][-u - 1, y, -gl + zz] = c
    k, s = math.cos(math.radians(GLOWA[2])), math.sin(math.radians(GLOWA[2]))

    def na(n, a, b, c, wys=1, gr=1):  # rysowanie na głowie w jej pochylonym układzie
        u, y = GLOWA[0][0] + a * k - b * s, GLOWA[0][1] + a * s + b * k
        u, y = math.floor(u), math.floor(y)
        z = pole.get(("Glowa", u, y), (4,))[0]
        for q in range(gr):
            m.pola[n][-u - 1, y, -2 * int(round(z / 2)) - 1 - wys - q] = c
    CIEN = "3A1430"
    for i in range(0, 81):  # zamknięte lewe oko: gruby spokojny łuk
        x = -1 + 2 * i / 80
        for g in (0, .7, 1.4):
            na("Glowa", -8.2 + 4.6 * x, -2.4 + 1.7 * x * x + .5 * g - .2, CIEN)
    for i in range(0, 81):  # to samo na prawym: osobna część, znika, gdy oko się otwiera
        x = -1 + 2 * i / 80
        for g in (0, .7, 1.4):
            na("Powieka", 7.6 + 4.8 * x, -2.0 + 1.7 * x * x + .5 * g - .2, CIEN)
    for a in range(-20, 21):  # nosek i pyszczek
        x = a / 10
        for b in range(0, 18):
            if abs(x) < 1.9 - b * .10:
                na("Glowa", x, -4.0 - b / 10, "E8566E" if b < 9 else "B83A58")
    for i in range(0, 31):
        x = i / 10
        for q in (-1, 1):
            na("Glowa", q * x, -7.2 - .9 * math.sin(x * 1.05), CIEN)
        na("Glowa", 0, -5.8 - min(1.4, x * .6), CIEN)
    # wąsy
    for q in (-1, 1):
        for r, sk in ((-5.2, .10), (-7.4, -.10)):
            for i in range(0, 60):
                na("Glowa", q * (8.4 + i / 10), r + sk * i / 10, "FFE2B8")
    # wielkie złote oko: osobna część, zero w jego środku (rośnie z zera w pionie)
    OK = (7.6, -1.0)

    def oko(a):  # górny i dolny brzeg
        q = min(1, abs(a) / 6.4)
        return 4.6 * (1 - q ** 2.4) ** .8 + .20 * a, -3.6 * (1 - q ** 2.0) ** .85 + .20 * a
    for u in range(-9, 9):
        for y in range(-8, 9):
            a, b = u + .5, y + .5
            g, d = oko(a) if abs(a) < 6.4 else (-9, 9)
            if d < b < g:
                r = math.hypot(a / 6, (b + .4) / 4.4)
                c = "FFF0A0" if r < .42 else "FFDA54" if r < .72 else "FFB52E" if r < .96 else "EE8420"
                if g - b < 1.1:
                    c = "B04A20"
                m.pola["Oko"][-u - 1, y, 0] = c
    tarcza = {(x, y) for (x, y, _) in m.pola["Oko"]}
    for (x, y) in list(tarcza):
        for i in (-1, 0, 1):
            for j in (-1, 0, 1):
                if (x + i, y + j) not in tarcza:
                    m.pola["Oko"][x + i, y + j, 0] = "2E1030"
    for x in range(-2, 2):
        for y in range(-4, 5):
            if (abs(x + .5) / 1.6) ** 2 + ((y + .5) / 4.4) ** 2 <= 1.05:
                m.pola["Zrenica"][x, y, -1] = "24102C"
    for x, y in ((1, 1), (2, 1), (1, 2), (2, 2), (-3, -2)):
        m.pola["Blik"][x, y, -2] = "FFFBEA"
    Q = [(n, n in m.neon, z_wokseli(m, n, 1, tyl=False)) for n, _, _ in m.kosci]
    tulow = ("Cialo", "Ogon", "Lapa", "Ksiezyc")
    zapisz("DaneKotaSnu", 1, [q for q in Q if q[0] in tulow])
    zapisz("DaneGlowySnu", 1, [q for q in Q if q[0] not in tulow])
    na_oko = (GLOWA[0][0] + OK[0] * k - OK[1] * s, GLOWA[0][1] + OK[0] * s + OK[1] * k)
    print("oko w układzie kota: x %.2f y %.2f" % (-na_oko[0], na_oko[1]), "z", max(pole["Glowa", math.floor(na_oko[0] + i), math.floor(na_oko[1])][0] for i in (-4, 0, 4)))
    return pole


# ================================================================ WACHLARZ: niebo z kotem narysowanym złotą nitką, pocięte na blaszki, które składają się do bramki
BLASZEK, RW = 9, 46  # promień w kostkach
KW_KOTA = .50  # ile kostek wachlarza ma jedna kostka kota
KOT_W = (8.0, 3.0)  # gdzie w układzie wachlarza (kostki, u w prawo) stoi środek dołu kota


def wachlarz(pole):
    grupy = {}
    for (n, u, y), (z, rodz, x) in pole.items():
        if (u, y) not in grupy or grupy[u, y][1] < z:
            grupy[u, y] = (n if n not in ("UchoL", "UchoP") else n, z, rodz)

    def rodzaj(a, b):  # co z kota widać w tym miejscu wachlarza
        g = grupy.get((math.floor((a - KOT_W[0]) / KW_KOTA), math.floor((b - KOT_W[1]) / KW_KOTA)))
        return g[0] + ("r" if g[2] == "r" else "") if g else ""
    obraz = {}
    TLO = ["2A2488", "231E76", "1D1964"]
    ZL, ZL2 = "FFD25A", "F2A038"
    for u in range(-RW - 1, RW + 1):
        for y in range(-3, RW + 1):
            a, b = u + .5, y + .5
            r = math.hypot(a, b)
            if r > RW + .4 or r < 2:
                continue
            g = rodzaj(a, b)
            inne = {rodzaj(a + i, b + j) for i, j in ((1, 0), (0, 1), (1, 1))}
            if inne != {g}:
                c = ZL if g != "Ksiezyc" else "FFEFA8"
            elif g == "Ksiezyc":
                c = "F6C45C" if los(u // 3, y // 3) > .3 else "FFDC86"
            elif g:
                c = "4A3AA8" if g in ("Glowa", "Lapa") else "3E3098"
            else:
                c = TLO[0 if r < 18 else 1 if r < 33 else 2]
            obraz[u, y] = c
    k, s = math.cos(math.radians(GLOWA[2])), math.sin(math.radians(GLOWA[2]))

    def na(a, b, c):
        u, y = GLOWA[0][0] + a * k - b * s, GLOWA[0][1] + a * s + b * k
        p = (math.floor(KOT_W[0] + u * KW_KOTA), math.floor(KOT_W[1] + y * KW_KOTA))
        if p in obraz:
            obraz[p] = c
    for i in range(0, 61):
        x = -1 + 2 * i / 60
        for q in (-8.2, 7.6):
            for g in (0, .8):
                na(q + 4.6 * x, -2.8 + 1.7 * x * x + g, "FFF0B0")
    for i in range(-12, 13):
        na(i / 10, -4.6, "FF9AB0"), na(i / 10, -5.4, "FF9AB0"), na(i / 5, -7.2 - .9 * math.sin(abs(i / 5) * 1.05), ZL)
    for i in range(52):  # gwiazdy: krzyżyki z pięciu pikseli
        f, r = math.pi * (.04 + .92 * los(i, 1)), 12 + 31 * los(i, 2)
        u, y = round(r * math.cos(f)), round(r * math.sin(f))
        if rodzaj(u + .5, y + .5) == "" and rodzaj(u + 2.5, y + .5) == "" and rodzaj(u - 2.5, y + .5) == "":
            for p in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)) + (((2, 0), (-2, 0), (0, 2), (0, -2)) if i % 3 == 0 else ()):
                if (u + p[0], y + p[1]) in obraz:
                    obraz[u + p[0], y + p[1]] = "FFF3C0" if p == (0, 0) else ZL
    kat = 196 / BLASZEK  # wachlarz sięga trochę poniżej poziomu po obu stronach
    Q, m = [], Woksele(1, wierzch=0, spod=0, brzeg=0)
    czyja = {}
    for (u, y) in obraz:
        f = math.degrees(math.atan2(y + .5, u + .5)) + 8
        i = int(max(0, min(BLASZEK - 1, f // kat)))
        if f < 0 or f > 196:
            continue
        czyja[u, y] = i
    for i in range(BLASZEK):
        m.kosc("B%d" % (i + 1), neon=True)
    for (u, y), i in czyja.items():
        c = obraz[u, y]
        r = math.hypot(u + .5, y + .5)
        if r > RW - 1.6:
            c = ZL2 if r > RW - .8 else ZL
        elif any(czyja.get(p) != i for p in ((u + 1, y), (u, y + 1))) and c not in ("FFF0B0", "FFF3C0"):
            c = mieszaj(c, "7C6CF0", .38)  # zagięcie papieru
        m.pola["B%d" % (i + 1)][-u - 1, y, 0] = c
    # blaszki kręcą się wokół osi, więc każda ma zero na tej osi; świat widzi je z obu stron
    for i in range(BLASZEK):
        n = "B%d" % (i + 1)
        q = z_wokseli(m, n, 1)
        q = [x for x in q if x[0][0][2] == x[0][1][2] == x[0][2][2]]  # same płaszczyzny, bez boków
        Q.append((n, True, q))
    zapisz("DaneWachlarzaSnu", 1, Q)


if __name__ == "__main__":
    co = sys.argv[1:] or ["rura", "wyspy", "kot"]
    if "rura" in co:
        rura()
    if "wyspy" in co:
        wyspy()
    if "kot" in co:
        wachlarz(kot())
