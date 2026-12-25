# -*- coding: utf-8 -*-
"""Cardboard Titan z kostek: pudła wielkiego kota, jego twarz, arkusze tektury, wielkie pudło po obronie, pudło na głowę i resztki włóczki.
python -B modele/tytan.py  → zrodla/pojedynek/Obrony/tytan/DaneTytana.luau i DanePudel.luau (każda kość to osobna część, składa je Obrona.luau)
Kostka ma tu 0,4 studa; wielkość na boisku ustala SiatkiObrony.luau (palce, twarz i pudło na głowę są mniejsze). Przód każdej bryły patrzy w +Z."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

K = 0.4
KART = rampa("ecbc84 d6a068 b8824c 96643c 704632 4e2e2e")
TASMA = rampa("fff4d4 f6e0b4 e6c892 c8a274 9c7458 6e4c48")
MARKER, CZARNY, DZIURA = "3A2624", "241A22", "2E1C24"
UCHO = rampa("f0a898 dc8a82 c26e6e a05260 7c3c50 582c40")
MIETA = ("D2FFE8", "5CF8B4", "34DE98", "14A070")
WLOCZKA = {"r": "FF5CCE", "j": "FFB0EE", "c": "D22AA0", "l": "B468FF", "m": "E0B4FF", "f": "7434D6", "b": "588EFF", "d": "AACEFF", "g": "3048DC"}
JASNOSC = {(0, 0, 1): 2.15, (1, 0, 0): 1.65, (-1, 0, 0): 2.0, (0, 0, -1): 2.4, (0, 1, 0): 2.1, (0, -1, 0): 2.6}  # sąsiednie ściany mają różne tony

m = Woksele(K)


def cegla(p, d):
    """numer klocka, w którym leży ścianka (spoiny z Cegielki.luau, tu dwa razy większe: 8 × 4 kostki, co drugi rząd przesunięty)"""
    if d[1]:
        u, v = p[0], p[2]
    else:
        u, v = (p[2] if d[0] else p[0]), -p[1] - 1
    r = v // 4
    return (u + (4 if r % 2 else 0)) // 8, r, d


def skora(k, rampa_=KART, zmiana=0.30, stale=()):
    """tektura: każda ściana ma swój ton, niektóre cegiełki są o włos jaśniejsze albo ciemniejsze, górny brzeg jasny, dolny ciemny"""
    pola = m.pola[k]
    for p in pola:
        if p in stale:
            continue
        for d in KIER:
            if (p[0] + d[0], p[1] + d[1], p[2] + d[2]) in pola:
                continue
            x = random.Random("%s %s" % (k, cegla(p, d))).random()
            t = JASNOSC[d] + (-zmiana if x < .16 else zmiana if x > .86 else 0)
            if not d[1]:
                if (p[0], p[1] + 1, p[2]) not in pola:
                    t -= .8
                elif (p[0], p[1] - 1, p[2]) not in pola:
                    t += .9
            m.sciany[k][p, d] = (rampa_, max(0, min(5, t)))


def pudlo(k, sx, sy, sz, ubytki=(), dol=False):
    """pudło o środku w stawie kości (dol: staw w środku podstawy); ubytki: rogi, z których wypadła kostka (−1/1 w każdej osi)"""
    x0, y0, z0 = -(sx // 2), 0 if dol else -(sy // 2), -(sz // 2)
    m.kosc(k, "", ((x0 + sx / 2) * K, y0 * K if dol else (y0 + sy / 2) * K, (z0 + sz / 2) * K))
    m.pudlo(k, KART, x0, x0 + sx, y0, y0 + sy, z0, z0 + sz)
    for a, b, c in ubytki:
        x, y, z = [q + (s - 1 if e > 0 else 0) for q, s, e in zip((x0, y0, z0), (sx, sy, sz), (a, b, c))]
        m.pola[k].pop((x, y, z), None)
    return x0, y0, z0


def zewn(k, sciana):
    """najdalej wysunięte kostki od podanej strony: {(kolumna patrzącego, y albo z): kostka}"""
    d, w = SCIANY[sciana], {}
    for p in m.pola[k]:
        a = {"tyl": (p[0], p[1]), "przod": (-p[0] - 1, p[1]), "prawo": (-p[2] - 1, p[1]), "lewo": (p[2], p[1]), "gora": (p[0], p[2]), "dol": (p[0], p[2])}[sciana]
        if a not in w or sum(q * e for q, e in zip(p, d)) > sum(q * e for q, e in zip(w[a], d)):
            w[a] = p
    return w, d


def tasma(k, sciana, u0, u1, v0, v1, ton_=2):
    """pas taśmy od u0 do u1 − 1 i od v0 do v1 − 1; końce o ton ciemniejsze"""
    w, d = zewn(k, sciana)
    for (u, v), p in w.items():
        if u0 <= u < u1 and v0 <= v < v1:
            brzeg = v in (v0, v1 - 1) if v1 - v0 > u1 - u0 else u in (u0, u1 - 1)
            m.sciany[k][p, d] = (TASMA, ton_ + (.7 if brzeg else 0) + (.6 if d == (0, 0, 1) else 0))


def napis(k, sciana, u, v, wiersze, barwa=MARKER):
    m.obraz(k, sciana, u, v, wiersze, {"#": barwa})


def fala(k, y, sciany=("tyl", "prawo", "lewo")):
    """rant tektury: rząd na przemian jasnych i ciemnych pól"""
    for s in sciany:
        w, d = zewn(k, s)
        for (u, v), p in w.items():
            if v == y:
                m.sciany[k][p, d] = (KART, 3.7 if (u // 2) % 2 else 2.9)


def wypustki(k, y, lista):
    for x, z in lista:
        m.pola[k][x, y, z] = KART


STRZALKA = ["..#..", ".###.", "#####", ".###.", ".###."]
MEOW = ["#...#.###..##..#...#",
        "##.##.#...#..#.#...#",
        "#.#.#.##..#..#.#.#.#",
        "#...#.#...#..#.##.##",
        "#...#.###..##..#...#"]

# ---------------------------------------------------------------- tytan
x0, y0, z0 = pudlo("Tulow", 20, 16, 12, [(-1, 1, 1), (1, -1, 1), (1, 1, -1)])
m.usun("Tulow", 9, 10, 6, 8, 5, 6)
skora("Tulow")
fala("Tulow", 6)
napis("Tulow", "tyl", -10, 1, MEOW)
for s in ("prawo", "lewo"):
    tasma("Tulow", s, -1, 1, -4, 8)

pudlo("Biodra", 18, 8, 10, [(-1, 1, 1), (1, 1, 1)])
skora("Biodra")
fala("Biodra", -4)
tasma("Biodra", "tyl", -1, 1, -4, 4)
napis("Biodra", "tyl", 3, 1, STRZALKA)
napis("Biodra", "tyl", -8, 1, STRZALKA)

pudlo("Pas", 16, 12, 9)
skora("Pas")

pudlo("Glowa", 18, 12, 12, [(-1, -1, 1), (1, 1, -1), (-1, 1, -1)])
wypustki("Glowa", 6, [(x, 4) for x in (-3, -1, 1, 3)] + [(-8, 1), (7, 1), (-8, -3), (7, -3)])
for x in (-7, 2):  # oczodoły: wgłębione o jedną kostkę
    m.usun("Glowa", x, x + 5, -1, 3, 5, 6)
skora("Glowa")
for (p, d) in list(m.sciany["Glowa"]):
    if -1 <= p[1] < 3 and (-7 <= p[0] < -2 or 2 <= p[0] < 7) and p[2] == 4 and d == (0, 0, 1):
        m.sciany["Glowa"][p, d] = "123A36"
fala("Glowa", -6)
tasma("Glowa", "prawo", -2, 0, 1, 6)
tasma("Glowa", "lewo", 1, 3, -3, 2)
napis("Glowa", "prawo", 0, 0, STRZALKA)

for i, z in ((1, -1), (2, 1)):
    pudlo("Bark%d" % i, 7, 7, 8, [(z, -1, 1)])
    wypustki("Bark%d" % i, 4, [(-3 if z < 0 else 3, 2), (-3 if z < 0 else 3, -2)])
    skora("Bark%d" % i)
    fala("Bark%d" % i, -3)
    tasma("Bark%d" % i, "gora", -1, 1, -4, 4, 1.6)
    tasma("Bark%d" % i, "tyl", -1, 1, 0, 4)

pudlo("Ramie", 5, 7, 5)
skora("Ramie")
tasma("Ramie", "tyl", -2, 3, -1, 1)
for s in ("prawo", "lewo"):
    tasma("Ramie", s, -3, 3, -1, 1)
pudlo("Przed", 6, 8, 6)
skora("Przed")
for s in ("prawo", "lewo", "tyl", "przod"):
    tasma("Przed", s, -1, 1, -1, 3)
pudlo("Lokiec", 6, 6, 6)
skora("Lokiec")
for s in ("prawo", "lewo", "tyl", "przod"):
    tasma("Lokiec", s, -1, 1, 0, 3)
tasma("Lokiec", "gora", -1, 1, -3, 3, 1.6)
pudlo("Rekaw", 4, 9, 4)
for p in m.pola["Rekaw"]:
    m.pola["Rekaw"][p] = (KART, 3.6)

# dłoń: 8 × 6 × 4, mankiet szerszy o kostkę w głąb; wnętrze ku +Z, palce ku +Y
pudlo("Dlon", 8, 6, 4)
m.pudlo("Dlon", KART, -3, 3, -5, -3, -3, 3)
skora("Dlon")
for (p, d) in list(m.sciany["Dlon"]):
    if p[1] < -3 and not d[1]:
        m.sciany["Dlon"][p, d] = (KART, 3.5)
tasma("Dlon", "przod", -3, 3, -1, 1)
for s in ("prawo", "lewo"):
    tasma("Dlon", s, -1, 1, -2, 2)
pudlo("Palec", 3, 5, 3, dol=True)
skora("Palec")
for (p, d) in list(m.sciany["Palec"]):
    if p[1] == 0:  # ciemny staw oddziela człony
        m.sciany["Palec"][p, d] = (KART, 4)

# ucho: schodkowy trójkąt, wnętrze różowe, wgłębione
m.kosc("Ucho", "", (0, 0, 0))
for y, w in enumerate((4, 4, 4, 3, 3, 2, 2, 1)):
    m.pudlo("Ucho", KART, -w, w, y, y + 1, -2, 2)
for y, w in ((1, 2), (2, 2), (3, 2), (4, 1), (5, 1)):
    m.usun("Ucho", -w, w, y, y + 1, 1, 2)
skora("Ucho", zmiana=0)
for (p, d) in list(m.sciany["Ucho"]):
    if p[2] == 0 and d == (0, 0, 1):
        m.sciany["Ucho"][p, d] = (UCHO, 2 if p[1] < 3 else 2.8)

# twarz
m.kosc("Oko", "", (0, -.5 * K, 0), neon=True)
for x in range(-3, 3):
    for y in range(-3, 2):
        m.pola["Oko"][x, y, 0] = MIETA[3] if y == -3 or x == -3 else MIETA[0] if (x, y) in ((0, 0), (1, 0), (1, -1), (0, -1)) else MIETA[2] if y == -2 else MIETA[1]
def rysunek(k, wiersze, barwa=CZARNY):
    m.kosc(k, "", (.5 * K * (len(wiersze[0]) % 2), 0, 0))
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w):
            if zn != ".":
                m.pola[k][c - len(w) // 2, len(wiersze) // 2 - r, 0] = barwa
rysunek("Usta", ["#.........#", "##...#...##", ".##.###.##.", "..###.###.."])
rysunek("UstaO", [".####.", "##..##", "#....#", "#....#", "##..##", ".####."])
m.kosc("Wasy", "", (0, .5 * K, 0))  # od nasady w prawo
for y, wys in ((3, 1), (0, 0), (-3, -1)):
    m.pudlo("Wasy", CZARNY, 0, 3, y, y + 1, 0, 1)
    m.pudlo("Wasy", CZARNY, 3, 6, y + wys, y + wys + 1, 0, 1)

TYTAN, m = m, Woksele(K)

# ---------------------------------------------------------------- pudła z rozpadu i drobiazgi
pudlo("Duze", 10, 8, 6, [(1, 1, 1)])  # ćwiartka tułowia i głowy: klapa odchylona nad brzegiem
m.pudlo("Duze", KART, 5, 7, 3, 4, -3, 3)
skora("Duze")
fala("Duze", -4)
tasma("Duze", "gora", -1, 1, -3, 3, 1.6)
for s in ("tyl", "przod"):
    tasma("Duze", s, -1, 1, 0, 4)
for s, u in (("tyl", 2), ("przod", -5)):  # naklejka z kreskami
    m.obraz("Duze", s, u, 0, ["ooo", "#o#", "#o#"], {"o": (TASMA, 1.2), "#": MARKER})

for nr in (1, 2):  # zwykłe pudło 5 × 5 × 5: zamknięte z wypustkami albo z odchyloną klapą
    k = "Male%d" % nr
    pudlo(k, 5, 5, 5, [(-1, -1, 1)] if nr == 1 else [(1, -1, 1)])
    if nr == 1:
        wypustki(k, 3, [(-2, 0), (2, 0)])
    else:
        m.pudlo(k, KART, -4, -2, 2, 3, -2, 3)
        m.pudlo(k, KART, -5, -4, 1, 2, -2, 3)
    skora(k)
    for s, u in (("tyl", 0), ("przod", -1)):
        tasma(k, s, u, u + 1, -1, 3)
    tasma(k, "gora", 0, 1, -2, 3, 1.6)

pudlo("Skrawek", 3, 3, 3)
wypustki("Skrawek", 2, [(0, 0)])
skora("Skrawek", zmiana=0)
tasma("Skrawek", "tyl", 0, 1, -1, 2, 1.4)
tasma("Skrawek", "przod", -1, 0, -1, 2, 1.4)

for k, sx, sy in (("Arkusz", 12, 10), ("ArkuszMaly", 6, 6)):
    pudlo(k, sx, sy, 1)
    for p in m.pola[k]:
        m.pola[k][p] = (KART, 3.4 if p[1] in (-sy // 2, sy // 2 - 1) and (p[0] // 2) % 2 else 1.7)
    for s in ("tyl", "przod"):
        tasma(k, s, -1, 1, -sy // 2, -sy // 2 + 3)

for k, sx in (("Oslona", 24), ("OslonaMala", 15)):  # klapy zwisające dookoła wieka
    pudlo(k, sx, 3, 1)
    skora(k)
    fala(k, -1, ("tyl", "przod"))

pudlo("Tasma", 2, 8, 1)
for (x, y, z) in m.pola["Tasma"]:
    m.pola["Tasma"][x, y, z] = (TASMA, 1.8)
m.kosc("Wstazka", "", (0, 0, 0))  # wstążka taśmy: schodkowa fala, widoczna z obu stron
for x, y in zip(range(-5, 5), (0, 1, 1, 0, -1, -1, 0, 1, 1, 0)):
    m.pudlo("Wstazka", (TASMA, 1.4 + .8 * (y < 0)), x, x + 1, y, y + 1, -1, 1)

# ---------------------------------------------------------------- pudło po obronie: 24 × 15 × 14 (kostka 0,36), w przedniej ścianie otwór na oczy
OTWOR = (-6, 6, 2, 6)
def przod(k):
    """to samo malowanie przedniej ściany: na pudle i na ścianie, która potem odpada"""
    fala(k, -7, ("tyl",))
    napis(k, "tyl", -10, 0, MEOW)
    tasma(k, "tyl", -11, -9, 1, 6)
    tasma(k, "tyl", 7, 11, 2, 4)
    w, d = zewn(k, "tyl")
    for (u, v), p in w.items():
        if OTWOR[0] <= u < OTWOR[1] and v == OTWOR[2] - 1:
            m.sciany[k][p, d] = (KART, .7)  # jasny brzeg pod otworem
pudlo("Wielkie", 24, 15, 14, [(-1, -1, 1), (1, -1, 1)])
o = OTWOR
m.usun("Wielkie", o[0], o[1], o[2], o[3], 4, 7)
m.usun("Wielkie", -11, 11, 5, 8, -6, 3)  # puste pod wiekiem
m.usun("Wielkie", -11, 11, 6, 8, -6, 6)
skora("Wielkie")
for (p, d) in list(m.sciany["Wielkie"]):
    x, y, z = p
    if (y < 7 and -11 <= x < 11 and -6 <= z < 6 and d[1] > 0) or (o[0] - 1 <= x <= o[1] and o[2] - 1 <= y <= o[3] and z < 7 and d != (0, 0, 1)) or (z == 3 and d == (0, 0, 1)):
        if not (d[0] and abs(x + .5) > 11):
            m.sciany["Wielkie"][p, d] = CZARNY if z == 3 or y < 7 and d[1] > 0 else DZIURA
przod("Wielkie")
fala("Wielkie", -7, ("prawo", "lewo"))
for s, u in (("prawo", 1), ("lewo", -6)):
    napis("Wielkie", s, u, -1, STRZALKA)
    tasma("Wielkie", s, -2, 0, 1, 7)
pudlo("Sciana", 24, 15, 1)
skora("Sciana")
przod("Sciana")
w, d = zewn("Sciana", "tyl")
for (u, v), p in w.items():
    if o[0] <= u < o[1] and o[2] <= v < o[3]:
        m.sciany["Sciana"][p, d] = CZARNY

# ---------------------------------------------------------------- pudło na głowę: dnem do góry, od spodu puste, klapy rozchylone schodkami (kostka 0,29)
pudlo("Czapka", 12, 8, 11, [(1, 1, 1)])
m.usun("Czapka", -5, 5, -4, 3, -4, 5)
for y, od in ((-5, 1), (-6, 2)):
    m.pudlo("Czapka", KART, -6 - od, -5 - od, y, y + 1, -5, 6)
    m.pudlo("Czapka", KART, 5 + od, 6 + od, y, y + 1, -5, 6)
    m.pudlo("Czapka", KART, -6, 6, y, y + 1, -5 - od, -4 - od)
m.pudlo("Czapka", KART, -6, 6, -5, -4, 6, 7)  # przednia klapa krótsza, żeby było widać pyszczek
skora("Czapka")
for (p, d) in list(m.sciany["Czapka"]):
    if -5 <= p[0] + d[0] < 5 and -4 <= p[1] + d[1] < 3 and -4 <= p[2] + d[2] < 5:
        m.sciany["Czapka"][p, d] = DZIURA
tasma("Czapka", "gora", -1, 1, -5, 6, 1.6)
tasma("Czapka", "tyl", -1, 1, 1, 4)
napis("Czapka", "tyl", 1, 2, STRZALKA[::-1])
tasma("Czapka", "prawo", -2, 0, -2, 2)

# ---------------------------------------------------------------- resztki włóczki po strzale, który leci na nitkach
def nitka(k, punkty, tony):
    m.kosc(k, "", (0, 0, 0), neon=True)
    ost, nr = None, 0
    for p in punkty:
        q = tuple(math.floor(v) for v in p)
        if q != ost:
            m.pola[k][q] = WLOCZKA[tony[nr // 2 % len(tony)]]
            ost, nr = q, nr + 1
for i, tony in ((1, "rjrc"), (2, "lmlf"), (3, "bdbg")):  # zwój w XZ, promień 8 kostek
    nitka("Petla%d" % i, [(8 * math.cos(a), .9 * math.sin(2 * a + i) + .5, 6.6 * math.sin(a)) for a in (q / 200 * 2 * math.pi for q in range(200))], tony)
nitka("Zwis", [(1.6 * math.sin(s * 5.2) * s ** .6, -12 * s, 0) for s in (q / 100 for q in range(100))], "rjrc")
nitka("Lezy", [(16 * s, 0, 2.2 * math.sin(s * 7.5) * (.4 + s)) for s in (q / 200 for q in range(200))], "rjrc")

if __name__ == "__main__":
    for x, plik in ((TYTAN, "DaneTytana"), (m, "DanePudel")):
        cel = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "tytan", plik + ".luau")
        ile = x.model("", plik=cel)
        s = open(cel, encoding="utf-8").read().replace("krok = 0.4, -- bok kostki: z niego liczą się spoiny cegiełek", "krok = 0.8, -- z niego liczą się spoiny: dwa razy większe niż zwykle, bo drobne robią z tektury mur z cegieł (kostka ma 0,4)")
        open(cel, "w", encoding="utf-8", newline="\n").write(s)
        print(plik, ile, "trójkątów:", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci))
