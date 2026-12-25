# -*- coding: utf-8 -*-
"""Woda i piana obrony Tidal Claw z kostek: łapa z piany, kłęby piany, mała fala, wiadro wody i mokra czapka.
python -B modele/fala.py  → zrodla/pojedynek/Obrony/fala/DaneLapy.luau, DanePiany.luau i DaneWody.luau (przód modeli patrzy w +Z)"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

GDZIE = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "fala")
PIANA = rampa("ffffff f6fafe e6eefc c9d6f4 a4b0e2 8286c6")
WODA = rampa("c8fff6 86f2ea 3cd6da 18a8bc 0e789a 0c5078")
KOSC = rampa("fff6c8 ffe89a ffd060 e6a04e b0707a 80608a")


def kula(m, k, s, r, barwa, w=2.0):
    r = r if isinstance(r, tuple) else (r, r, r)
    f = barwa if callable(barwa) else (lambda *p: barwa)
    lo, hi = [math.floor(a - b) for a, b in zip(s, r)], [math.ceil(a + b) for a, b in zip(s, r)]
    m.bryla(k, lambda *p: f(*p) if sum(abs((a - b) / c) ** w for a, b, c in zip(p, s, r)) <= 1 else None, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2])


def nakladka(m, k, s, r, barwa, wyp=1):
    """poduszka: maluje kostki od strony +Z w elipsie (x, y) i wysuwa je o `wyp` kostek"""
    p = m.pola[k]
    for x in range(math.floor(s[0] - r[0]), math.ceil(s[0] + r[0])):
        for y in range(math.floor(s[1] - r[1]), math.ceil(s[1] + r[1])):
            d = abs((x + .5 - s[0]) / r[0]) ** 2.4 + abs((y + .5 - s[1]) / r[1]) ** 2.4
            kol = [q[2] for q in p if q[0] == x and q[1] == y]
            if d <= 1 and kol:
                z = max(kol)
                p[x, y, z] = barwa
                for i in range(1, wyp + 1):
                    if d <= 1 - .35 * (i - 1):
                        p[x, y, z + i] = barwa


# ---------------------------------------------------------------- łapa: nadgarstek w zerze, palce w +Y, poduszki ku +Z, wysokość 2 (w grze × 4,4)
K = 0.1
PALCE = [(-9, 9.5, 22), (-3.1, 12, 7), (3.1, 12, -7), (9, 9.5, -22)]  # staw palca w kostkach; rozchylenie (stopnie) jest w Obrona.luau
m = Woksele(K)
m.kosc("Dlon", "", (0, 0, 0))
b = (PIANA, 1)
kula(m, "Dlon", (0, 6.6, -.5), (9.2, 6.6, 3.6), b, 3)
random.seed(4)
for i in range(9):  # kłęby piany na bokach dłoni
    f = (-.10 + 1.2 * i / 8) * math.pi
    kula(m, "Dlon", (-math.cos(f) * 8.6, 5.4 + math.sin(f) * 5.2, -1), 2.2 + .7 * random.random(), b)
for i in range(9):  # mankiet
    f = i / 9 * 2 * math.pi
    kula(m, "Dlon", (math.cos(f) * 7.0, .2 + .8 * random.random(), math.sin(f) * 3.2 - .3), 2.6 + .8 * random.random(), b)
for s, r in (((0, 7.4), (4.6, 3.0)), ((-3.6, 4.6), (2.6, 2.4)), ((3.6, 4.6), (2.6, 2.4))):  # wielka poduszka z trzech płatów
    nakladka(m, "Dlon", s, r, (WODA, 2), 1)
for x in range(-3, 0):
    for z in range(9):
        if m.pola["Dlon"].get((x, 8, z)) == (WODA, 2):
            m.pola["Dlon"][x, 8, z] = (WODA, 0)
for i, (x, y, _) in enumerate(PALCE):
    k = "Palec%d" % (i + 1)
    m.kosc(k, "Dlon", (x * K, y * K, 0))
    ox, oy = math.floor(x), math.floor(y)
    kula(m, k, (ox + .5, oy + 3.2, -.2), (2.9, 4.8, 2.9), b, 3)
    nakladka(m, k, (ox + .5, oy + 2.8), (1.8, 2.2), (WODA, 2), 1)
    zc = max(q[2] for q in m.pola[k] if q[1] == oy + 6 and q[0] == ox)  # pazur: wychodzi z czubka i zagina się w dół
    for dy, dz in ((6, 0), (6, 1), (7, 1), (6, 2), (5, 2), (5, 3), (4, 3)):
        m.pola[k][ox, oy + dy, zc + dz] = (KOSC, 0 if dz < 3 else 2)
print("łapa", m.model("", plik=os.path.join(GDZIE, "DaneLapy.luau"), spoina=2))

# ---------------------------------------------------------------- reszta: każda „kość” to osobna bryła do kopiowania (Mix.czesc)


def kepa(k, ziarno, ramp, t):
    random.seed(ziarno)
    m.kosc(k)
    kula(m, k, (0, 0, 0), (2.3, 2.0, 2.2), (ramp, t), 2.6)
    for i in range(5):
        f = (i + .5 * random.random()) / 5 * 2 * math.pi
        kula(m, k, (math.cos(f) * 1.75, -.4 + 1.9 * (random.random() - .3), math.sin(f) * 1.6), 1.35 + .45 * random.random(), (ramp, t if i % 2 else t + 1), 2.6)


m = Woksele(0.36)
kepa("Piana1", 3, PIANA, 1)
kepa("Piana2", 8, PIANA, 1)
kepa("Para1", 5, rampa("ffffff f2effc dcd8f4 bcb4e6 9a8ed4 7c70be"), 1)
print("piana", m.model("", plik=os.path.join(GDZIE, "DanePiany.luau"), gladkie=("Piana1", "Piana2", "Para1")), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
K = 0.26
m = Woksele(K)
m.kosc("Kula")  # wiadro wody: promień ok. 1
kula(m, "Kula", (0, 0, 0), 4.1, lambda x, y, z: (WODA, 0 if (x < -.5 and 1 < y < 3 and z > 1) else 2 if y > -1.5 else 3), 2.3)
m.kosc("Grzbiet")  # mała fala: grzywa ku +Z, w studach 6,2 × 1,6 × 6
PR = [(-3.7, 0), (-2.9, .24), (-2.1, .63), (-1.2, 1.08), (-.2, 1.4), (.75, 1.5), (1.5, 1.4), (1.84, 1.17), (1.56, .99), (.95, .93), (.41, .75), (.27, .51), (.6, .27), (1.36, .1), (2.45, 0)]
for x in range(-12, 12):
    e = (1 - abs((x + .5) / 12.2) ** 2.6) ** .75
    pk = [(z * (.45 + .55 * e) / K, y * 1.12 * e / K) for z, y in PR]
    for z in range(-16, 11):
        for y in range(0, 7):
            w, j = False, len(pk) - 1
            for i in range(len(pk)):
                (za, ya), (zb, yb) = pk[i], pk[j]
                if (ya > y + .5) != (yb > y + .5) and z + .5 < (zb - za) * (y + .5 - ya) / (yb - ya) + za:
                    w = not w
                j = i
            if w:
                smuga = (x * 5 + (z // 2) * 3 + x // 3) % 11
                m.pola["Grzbiet"][x, y, z] = (PIANA, 1) if y >= 4 and z >= 0 else (WODA, 1) if smuga == 0 else (WODA, 2 if y >= 2 else 3)
    if e > .3:
        for z in (round(2.45 * (.45 + .55 * e) / K) - 2, round(2.45 * (.45 + .55 * e) / K) - 1):  # piana u stóp
            if (x + z) % 3:
                m.pola["Grzbiet"][x, 0, z] = (PIANA, 1)
m.kosc("Czapka")  # woda na głowie po wiadrze: środek nad czołem, jednostka = kość głowy kota × 1,6; nos (−Z) zostaje odkryty
for x in range(-7, 7):
    for z in range(-7, 7):
        d = abs((x + .5) / 7.1) ** 4 + abs((z + .5) / 6.8) ** 4
        if d <= 1:
            m.pola["Czapka"][x, 0, z] = (WODA, 2)
            if d < .45:
                m.pola["Czapka"][x, 1, z] = (WODA, 1)
        if .62 < d <= 1:
            przod = z < -4 and abs(x + .5) < 5
            dl = (1 if (x // 2) % 2 else 0) if przod else (4, 2, 5, 3, 6, 2)[((x + z) // 2) % 6]
            for y in range(1, dl + 1):
                m.pola["Czapka"][x, -y, z] = (WODA, 1 if y == dl else 2)
print("woda", m.model("", plik=os.path.join(GDZIE, "DaneWody.luau")), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
