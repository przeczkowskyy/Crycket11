# -*- coding: utf-8 -*-
"""Rozdymka do strzału Pufferfish Panic: obrażona rybka z łatami jak na piłce, która puchnie, aż zatka bramkę. Same kostki, bez Blendera.
python -B modele/skille/rozdymka.py [katalog strzału]   → zrodla/pojedynek/Ataki/rozdymka/DaneRyby.luau i DaneRybki.luau

Ryba stoi w zerze, przodem w −Z, a połowa jej szerokości to 1: Ryba.luau mnoży ją przez promień w studach. Każda część (oko, źrenica, powieka, usta, płetwa, kolec)
to osobna siatka z zerem w miejscu zaczepu, bo na rosnącym i zgniatanym ciele Ryba.luau stawia je sama.
  DaneRyby:  Cialo (duża, 28 kostek), Zad (ta sama, naciągnięta siatką bramki: tył korka) i wszystkie części twarzy, płetwy i kolec
  DaneRybki: Cialo (mała, 16 kostek: grubsze kostki, żeby przy małej rybce były tej wielkości co reszta efektów) i Rybka: cała mała ryba w jednym kawałku na planszę kotka"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from woksele import C11, KREM, Woksele, rampa  # noqa: E402

CEL = next((a for a in sys.argv[1:] if not a.startswith("-")), os.path.join(C11, "zrodla", "pojedynek", "Ataki", "rozdymka"))
# jasne, słoneczne barwy: w dzień przód wielkiej ryby stoi pod światło i ciemniejsze żółcie wychodziły brązowe
GRZBIET = rampa("ffeb90 ffda5c ffc53c ffaa32 e07f2c 9c4e42")
BRZUCH = rampa("fffad8 fff1c0 ffe5a6 f5d092 cca082 846a78")
LATA = rampa("d98a3c b8642c 96481f 74321e 562226 3c1a2a")
PLETWA = rampa("ffb28a ff8a62 f8623e d8443a a83040 6e2240")
USTA = rampa("ffb8b0 ff8f8c f26a72 cc4a64 983458 602648")
TUSZ, TUSZ2, TECZ, BIEL, ZAB, BLASK, JEZYK = "231A33", "3A2A52", "1FA0B4", "FFFDF6", "FFF6DC", "FFFFFF", "FF7C8C"
SIEC, SIEC2 = "F4F2FF", "C9C6E8"


def jedn(v):
    d = math.sqrt(sum(q * q for q in v))
    return tuple(q / d for q in v)


def kier(az, el):  # az: 0 przód, 90 prawa ryby (+X), 180 tył; el: w górę
    a, e = math.radians(az), math.radians(el)
    return (math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))


# łaty pięciokątne jak na piłce: kierunek środka, promień, obrót
LATY = [(kier(0, 66), .235, 0), (kier(70, 40), .25, .5), (kier(-70, 40), .25, -.5), (kier(128, 12), .24, .2), (kier(-128, 12), .24, -.2), (kier(180, 40), .27, 0), (kier(122, 74), .16, 0), (kier(-122, 74), .16, 0)]
LATY = [(jedn(c), r, o) for c, r, o in LATY]


def w_lacie(n):
    for c, r, o in LATY:
        k = sum(a * b for a, b in zip(n, c))
        if k < .8:
            continue
        g = (0, 1, 0) if abs(c[1]) < .9 else (0, 0, -1)
        u = jedn((g[1] * c[2] - g[2] * c[1], g[2] * c[0] - g[0] * c[2], g[0] * c[1] - g[1] * c[0]))
        v = (c[1] * u[2] - c[2] * u[1], c[2] * u[0] - c[0] * u[2], c[0] * u[1] - c[1] * u[0])
        x, y = sum(a * b for a, b in zip(n, u)), sum(a * b for a, b in zip(n, v))
        m = max(x * math.cos(o + math.pi / 2 + i * math.tau / 5) + y * math.sin(o + math.pi / 2 + i * math.tau / 5) for i in range(5))
        if m < r:
            return 1 if m < r * .62 else 0
    return None


def skora(n):  # kierunek od środka → barwa
    przod = max(0, min(1, (-n[2] + .35) / 1.0))
    az = math.atan2(n[0], -n[2])
    granica = -.42 + .18 * przod * przod * (3 - 2 * przod) + (.045 if math.floor(az / .30) % 2 else 0)
    if n[1] < granica:
        t = .5 if n[1] > -.42 else 1.5 if n[1] > -.78 else 2.5
        return BRZUCH, t
    l = w_lacie(n)
    if l is not None:
        return LATA, 1.5 + .5 * l
    return GRZBIET, 1 if n[1] > .66 else 1.7 if n[1] > .30 else 2.4


def cialo(m, k, R, siec=0):  # R: kostek w połowie szerokości
    m.c_brzeg = 0
    rx, ry, rz = R, R * .90, R * .94
    n = R + 1

    def f(x, y, z):
        q = (x / rx, y / ry, z / rz)
        d = math.sqrt(sum(a * a for a in q))
        if d > 1.0 + .10 / R:
            return None
        if siec and d > 1 - 1.25 / R:  # nitki siatki: południki i równoleżniki co kilka kostek, na wierzchu ciała
            if math.floor(y + 100) % siec == 0 or math.floor(x + 100) % siec == 0:
                return SIEC if z > 0 or abs(x) + abs(y) > R * .6 else SIEC2
        return skora(tuple(a / max(d, .01) for a in q))
    m.kosc(k)
    m.bryla(k, f, -n, n, -n, n, -n, n)


def tarcza(m, k, rx, ry, z0, z1, barwa, cx=0, cy=0, wyk=2.2):  # okrągły placek w płaszczyźnie przodu
    m.bryla(k, lambda x, y, z: barwa if abs((x - cx) / rx) ** wyk + abs((y - cy) / ry) ** wyk <= 1 else None, math.floor(cx - rx), math.ceil(cx + rx), math.floor(cy - ry), math.ceil(cy + ry), z0, z1)


def plaski(m, k, wiersze, klucz, z0, z1, x0=None, y0=None):  # rysunek z liter: patrzący z przodu widzi go tak, jak jest napisany
    w, h = max(map(len, wiersze)), len(wiersze)
    x0 = w // 2 if x0 is None else x0
    y0 = h // 2 if y0 is None else y0
    for r, s in enumerate(wiersze):
        for c, zn in enumerate(s):
            if zn in klucz:
                m.pudlo(k, klucz[zn], x0 - c - 1, x0 - c, y0 - r - 1, y0 - r, z0, z1)


def twarz(m):
    # OKO: ciemny brzeg, białko, u dołu lekki cień; źrenica osobno
    m.kosc("Oko")
    tarcza(m, "Oko", 5.6, 6.2, -1, 3, LATA[3] and "7A3A24")
    tarcza(m, "Oko", 4.7, 5.3, -2, 0, BIEL)
    m.maluj("Oko", "DCD6EE", lambda x, y, z: z < 0 and y < -3.4)
    m.kosc("Zrenica")
    tarcza(m, "Zrenica", 3.3, 3.8, -1, 0, TUSZ)
    m.obraz("Zrenica", "przod", -3, 3, ["......", ".ww...", ".ww...", "......", "....t.", ".tttt."], {"w": BLASK, "t": TECZ})
    # POWIEKA: zero u góry oka; skala Y mówi, jak nisko schodzi (1 = zamknięte). Ciemna krawędź na dole
    m.kosc("Powieka")
    m.bryla("Powieka", lambda x, y, z: ("8A4326" if y < -10.6 or y < -9.6 and abs(x) > 3 else (GRZBIET, 1.2 if y > -3 else 1.7)) if abs(x / 6.1) ** 2.4 + abs((y + 5.6) / 6.5) ** 2.4 <= 1 else None, -7, 7, -13, 1, -1, 1)
    # wesołe oko: łuk „^” na zamkniętej powiece
    m.kosc("Luk")
    plaski(m, "Luk", ["...kkkk...", "..kkkkkk..", ".kkk..kkk.", ".kk....kk."], {"k": TUSZ}, -1, 0)
    # USTA: obrażony dziobek z dwoma ząbkami, „o” i zadowolony uśmiech
    m.kosc("Dziobek")
    plaski(m, "Dziobek", ["..aaaaaa..", ".aabbbbaa.", "aabbbbbbaa", "akkkkkkkka", ".aabbbbaa.", "..aaaaaa.."], {"a": (USTA, 3), "b": (USTA, 1.5), "k": TUSZ}, -2, 1)
    plaski(m, "Dziobek", ["..bbbbbb..", ".bb....bb."], {"b": (USTA, 1)}, -3, -2, 5, 2)
    m.pudlo("Dziobek", ZAB, -2, 0, -3, 0, -3, -2).pudlo("Dziobek", ZAB, 0, 2, -3, 0, -3, -2)
    for y in range(-3, 0):
        m.sciany["Dziobek"][(0, y, -3), (0, 0, -1)] = "E2D2C4"  # szpara między ząbkami
    m.kosc("Och")
    plaski(m, "Och", ["..aaaa..", ".abbbba.", "abkkkkba", "abkkkkba", "abkkkkba", "abkjjkba", ".abbbba.", "..aaaa.."], {"a": (USTA, 3), "b": (USTA, 1.2), "k": "4A1230", "j": JEZYK}, -2, 1)
    m.usun("Och", -2, 2, -2, 2, -2, -1)
    m.kosc("Smiech")
    plaski(m, "Smiech", ["aa..........aa", "aaaaaaaaaaaaaa", ".akzzzkkzzzka.", ".akzzzkkzzzka.", "..akkkjjkkka..", "...akjjjjka...", "....aaaaaa...."], {"a": (USTA, 3), "k": "4A1230", "z": ZAB, "j": JEZYK}, -2, 1)
    m.kosc("Policzek")
    tarcza(m, "Policzek", 3.6, 2.9, -1, 2, "FF9A5E")
    tarcza(m, "Policzek", 2.6, 2.0, -2, -1, "FF8672")


def reszta(m):
    m.kosc("Pletwa")  # zaczep w zerze, wachlarz w +X
    for x in range(0, 8):
        h = (2, 3, 4, 5, 5, 5, 4, 2)[x]
        m.pudlo("Pletwa", (PLETWA, 2 if x % 2 else 1), x, x + 1, -h + (x > 5), h - (x > 6), -1, 1)
    m.kosc("Grzebien")  # na czubku głowy: trzy schodki do tyłu
    for z, h in ((-3, 2), (-2, 4), (-1, 5), (0, 6), (1, 5), (2, 4), (3, 3), (4, 1)):
        m.pudlo("Grzebien", (PLETWA, 2 if z % 2 else 1), -1, 1, -2, h, z, z + 1)
    m.kosc("Ogon")  # wachlarz w +Z
    for z, h in ((-2, 2), (-1, 2), (0, 2), (1, 3), (2, 4), (3, 5), (4, 6), (5, 6), (6, 5)):
        m.pudlo("Ogon", (PLETWA, 2 if z % 2 else 1), -1, 1, -h, h, z, z + 1)
    m.kosc("Kolec")  # tępy, gumowy; rośnie w +Y
    m.pudlo("Kolec", (LATA, .5), -2, 2, -2, 2, -2, 2)
    m.pudlo("Kolec", (BRZUCH, .3), -1, 1, 2, 5, -1, 1)
    m.kosc("Babel")  # bąbelek: jasny pierścień z pełnych kostek, w środku pusty
    plaski(m, "Babel", ["..aaaa..", ".aa..aa.", "aaw...aa", "a.w....a", "a......c", "aa....cc", ".aa..cc.", "..cccc.."], {"a": "F2FFFF", "c": "8FE6F0", "w": BLASK}, -1, 1)
    m.kosc("Rurka")  # rurka, przez którą kotek dmucha: wzdłuż −Z, długość 14 kostek, białe i czerwone paski
    for z in range(0, 14):
        m.pudlo("Rurka", "FFFFFF" if z // 2 % 2 else "FF4A34", -1, 1, -1, 1, -z - 1, -z)


def flak(m, k, R):  # mała ryba, z której uszło powietrze: gruszka z fałdami od czubka po brzuch
    m.c_brzeg = 0
    n = R + 2

    def f(x, y, z):
        h = y / (R * .90)
        s = 1.0 - .20 * max(0, h) + .10 * max(0, -h)  # u góry wąska, u dołu się rozlewa
        q = (x / (R * s), h, z / (R * .94 * s))
        d = math.sqrt(sum(a * a for a in q))
        nn = tuple(a / max(d, .01) for a in q)
        az = math.atan2(nn[0], -nn[2])
        falda = abs(math.sin(az * 4.5 + .7 * math.sin(3.2 * h) + .5)) < .30 and abs(nn[1]) < .93
        if d > (1.0 - (1.15 / R if falda else 0)) + .10 / R:
            return None
        b = skora(nn)
        if falda and d > 1 - 2.6 / R:
            return (b[0], b[1] + 1.6)
        return b
    m.kosc(k)
    m.bryla(k, f, -n, n, -n, n, -n, n)


PIEN, LISC = rampa("d9a566 c08a4e a06c3c 7c5030 5a3a2a"), rampa("a8e05a 78c84a 4aa848 2f8a4a 1f6a48")


def palma(m):  # stoi w zerze, 18 kostek pnia, pióropusz w siedem stron
    k = "Palma"
    m.kosc(k)

    def cx(y):
        return round(.017 * y * y)
    for y in range(-1, 17):
        g = 2 if y % 3 == 0 or y < 1 else 1
        m.pudlo(k, (PIEN, 1 if y % 3 == 0 else 2), cx(y) - 1 - (g > 1), cx(y) + 1 + (g > 1 and y < 1), y, y + 1, -1, 1)
    X, H = cx(17), 17
    for i in range(7):
        a = i * math.tau / 7 + .3
        for s in range(1, 10):
            y = H + round(2.3 * math.sin(min(1, s / 4) * 1.5) - .085 * max(0, s - 3) ** 2)
            x, z = X + math.cos(a) * s, math.sin(a) * s
            w = 1.5 if 2 < s < 8 else 1
            m.pudlo(k, (LISC, 1 if s % 3 else 2.2), math.floor(x - w + .5), math.floor(x + w + .5), y, y + 1, math.floor(z - w + .5), math.floor(z + w + .5))
    m.pudlo(k, (LISC, 1), X - 1, X + 1, H, H + 2, -1, 1)
    for x, z in ((X - 2, -1), (X + 1, 0), (X - 1, 1)):
        m.pudlo(k, "7A4A2C", x, x + 2, H - 2, H, z - 1, z + 1)


def rybka(m):  # cała mała ryba w jednym kawałku, na łapę kotka na planszy
    k, R = "Rybka", 8
    cialo(m, k, R)
    for s in (1, -1):
        for x in range(4):
            m.pudlo(k, (PLETWA, 2 if x % 2 else 1), s * (7 + x) - (s < 0), s * (7 + x) + (s > 0), -2 - (x in (1, 2)), 2 + (x in (1, 2)), -1, 0)
        cx = s * 3.5
        tarcza(m, k, 2.9, 3.2, -8, -5, "7A3A24", cx, 2.5)
        tarcza(m, k, 2.3, 2.6, -9, -6, BIEL, cx, 2.5)
        m.pudlo(k, TUSZ, min(s * 2, s * 5), max(s * 2, s * 5), 0, 4, -9, -8)
        m.obraz(k, "przod", -5 if s > 0 else 2, 3, ["w.."], {"w": BLASK})
        m.pudlo(k, (GRZBIET, 1.7), min(s * 1, s * 6), max(s * 1, s * 6), 4, 6, -9, -5)
        m.pudlo(k, (GRZBIET, 1.7), min(s * 1, s * 4), max(s * 1, s * 4), 3, 4, -9, -7)
        m.pudlo(k, "FF9A90", min(s * 5, s * 7), max(s * 5, s * 7), -3, -1, -7, -4)
    m.pudlo(k, (USTA, 2), -3, 3, -4, -1, -9, -6).pudlo(k, TUSZ, -2, 2, -3, -2, -9, -8)
    m.pudlo(k, ZAB, -1, 1, -4, -2, -10, -8)
    for z, h in ((-2, 9), (-1, 10), (0, 10), (1, 9)):
        m.pudlo(k, (PLETWA, 1 if z % 2 else 2), -1, 1, 6, h, z, z + 1)


def zapisz(m, nazwa, spoina=1):
    pl = os.path.join(CEL, nazwa + ".luau")
    tr = m.model(nazwa, plik=pl, spoina=spoina)
    s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/rozdymka.py (kostki)")
    open(pl, "w", encoding="utf-8", newline="\n").write(s)
    print(nazwa, "trójkątów", tr, "znaków", len(s), "|", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci))


def duza():
    m = Woksele(1 / 14, wierzch=-.5, spod=.8, brzeg=.35)
    cialo(m, "Cialo", 14)
    twarz(m)
    reszta(m)
    return m


def zad():
    m = Woksele(1 / 9, wierzch=-.5, spod=.8, brzeg=0)
    cialo(m, "Zad", 9, siec=4)
    return m


def mala():
    m = Woksele(1 / 8, wierzch=-.5, spod=.8, brzeg=.35)
    cialo(m, "Cialo", 8)
    flak(m, "Flak", 8)
    rybka(m)
    return m


def plaza():
    m = Woksele(1 / 18, wierzch=-.4, spod=1.0, brzeg=0)
    palma(m)
    return m


if __name__ == "__main__":
    zapisz(duza(), "DaneRyby")
    zapisz(zad(), "DaneZadu")
    zapisz(mala(), "DaneRybki")
    zapisz(plaza(), "DanePlazy")
