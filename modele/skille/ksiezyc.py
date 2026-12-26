# -*- coding: utf-8 -*-
"""Moonfall Howl z kostek: ogromny księżyc z kraterami (osobno świecące rąbki kraterów i pęknięcia), a do tego płyty rozłupanej murawy, skały i kłęby pyłu.
python -B modele/skille/ksiezyc.py  → zrodla/pojedynek/Ataki/ksiezyc/DaneKsiezyca.luau i DaneGruzu.luau
Księżyc ma promień 1 (skala w Strzal.luau = promień w studach) i środek w zerze; kręci się tylko wokół pionu, dlatego dół ma wpisany lila cień.
Świecą rąbki kraterów i rzadkie kostki (ok. jedna szósta powierzchni) oraz pęknięcia, widoczne dopiero po upadku. Płyty i skały mają środek w zerze; płyta rośnie w +Y."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "ksiezyc")
R = 15  # promień w kostkach
KREM = ["FFF4D2", "FFE8B6", "FAD59A", "E8B88C", "C49496", "9074A0"]  # od światła do cienia
DNO = ["CFA892", "B28E92", "947492", "74588A"]  # dno kratera
BLASK = "FFD67A"



class Razem(dict):  # kości, które są jedną bryłą: ścianka powstaje tylko tam, gdzie nie ma sąsiada w żadnej z nich
    grupa = []

    def __contains__(self, p):
        return any(dict.__contains__(q, p) for q in Razem.grupa)


m = Woksele(1 / R, brzeg=0)
m.kosc("Ksiezyc", "", (0, 0, 0))
m.kosc("Blask", "Ksiezyc", (0, 0, 0), neon=True)
m.pola["Ksiezyc"], m.pola["Blask"] = Razem(), Razem()
Razem.grupa = [m.pola["Ksiezyc"], m.pola["Blask"]]
m.kosc("Pekniecia", "Ksiezyc", (0, 0, 0), neon=True)

# kratery: kierunek (długość, szerokość geograficzna w stopniach; 0 = przód −Z), promień kątowy, głębokość w kostkach
KRATERY = [(-32, 32, 19, 1), (36, 46, 12, 1), (24, 2, 22, 2), (-44, -14, 13, 1), (-8, -36, 14, 1), (62, -30, 14, 1), (-80, 14, 17, 2), (78, 24, 12, 1),
           (112, -8, 22, 2), (-124, 34, 18, 1), (-112, -24, 14, 1), (152, 32, 17, 1), (150, -30, 13, 1), (-158, -2, 21, 2)]


def kier(dl, sz):
    a, c = math.radians(dl), math.radians(sz)
    return (math.sin(a) * math.cos(c), math.sin(c), -math.cos(a) * math.cos(c))


KR = [(kier(a, c), math.radians(r), g) for a, c, r, g in KRATERY]


def szum(x, y, z):  # duże plamy, równe w klockach 3 × 3
    x, y, z = (math.floor(q / 3) for q in (x, y, z))
    return math.sin(x * 1.9 + y * 2.7 + z * 1.3) + .7 * math.sin(x * .8 - y * 1.7 + z * 2.9 + 2)


def pole(x, y, z):
    """→ (barwa, świeci) albo None"""
    r = math.sqrt(x * x + y * y + z * z)
    if r > R + .1:
        return None
    if r < R - 4:
        return KREM[3], False
    n = (x / r, y / r, z / r)
    gl, dno, rabek = 0, None, False
    for k, pr, g in KR:
        a = math.acos(max(-1, min(1, sum(p * q for p, q in zip(n, k)))))
        if a < pr:
            gl, dno = g, a / pr
        elif a < pr + .06:
            rabek = (n[1] - k[1]) < -.02  # świeci dolny brzeg: światło pada z góry
    if r > R + .1 - gl:
        return None
    cien = 1 if n[1] < -.38 else 0
    cien += 1 if n[1] < -.72 else 0
    if dno is not None and r > R - gl - 1.3:
        return DNO[min(3, (0 if dno < .55 else 1) + cien )], False
    t = 1 + cien
    s = szum(x + 40, y, z)
    t += 1 if s < -.75 else -1 if s > 1.0 else 0
    if rabek:
        return BLASK, True
    return KREM[max(0, min(5, t))], False


for x in range(-R - 1, R + 1):
    for y in range(-R - 1, R + 1):
        for z in range(-R - 1, R + 1):
            q = pole(x + .5, y + .5, z + .5)
            if q:
                m.pola["Blask" if q[1] else "Ksiezyc"][x, y, z] = q[0]


# pęknięcia: łamane biegnące po powierzchni od dołu ku górze
def pekniecie(dl, sz0, sz1, ziarno):
    r = random.Random(ziarno)
    sz = sz0
    while sz < sz1:
        k = kier(dl, sz)
        for q in range(R + 1, R - 5, -1):
            p = tuple(math.floor(c * (q - .5)) for c in k)
            if p in m.pola["Ksiezyc"] or p in m.pola["Blask"]:
                p = tuple(math.floor(c * (q + .45)) for c in k)
                m.pola["Pekniecia"][p] = "FFB43C" if r.random() < .6 else "FF8A2A"
                break
        sz += 2.2
        dl += r.choice((-4.5, -3, 3, 4.5)) if r.random() < .75 else 0


for i, (dl, a, c) in enumerate(((-50, -40, 40), (-14, -46, 60), (20, -44, 30), (56, -40, 44))):
    pekniecie(dl, a, c, i)

# ================================================================ PŁYTY, SKAŁY, PYŁ
g = Woksele(0.25, brzeg=0)
KAM = ["F2EAF2", "DACDDF", "B0A0C0", "8878A4", "685888", "4C3E6C"]
KSI = ["FFF2D2", "F6D8AE", "DDB398", "B48C98", "866A92", "5E4A7A"]


def wielokat(rogi):
    def w(x, z):
        n = len(rogi)
        return all((rogi[(i + 1) % n][0] - rogi[i][0]) * (z - rogi[i][1]) - (rogi[(i + 1) % n][1] - rogi[i][1]) * (x - rogi[i][0]) >= 0 for i in range(n))
    return w


for i, rogi in enumerate(([(-7, -4), (2, -6), (8, -2), (6, 5), (-3, 6), (-8, 2)], [(-5, -6), (5, -5), (7, 3), (0, 7), (-7, 3)], [(-9, -3), (-2, -5), (7, -4), (9, 2), (1, 5), (-7, 4)])):
    n = "Plyta%d" % (i + 1)
    g.kosc(n, "", (0, 0, 0))
    f = wielokat(rogi)

    def pl(x, y, z):  # krawędź w schodkach po dwie kostki, jasny wierzch, pod nim ciemna ziemia
        x, z = 2 * math.floor(x / 2) + 1, 2 * math.floor(z / 2) + 1
        return (KAM[1] if y > 1 else KAM[3]) if f(x, z) else None
    g.bryla(n, pl, -10, 10, -2, 2, -8, 8)
for i, (kule, pal) in enumerate((([(0, 0, 0, 3.6), (2, 1, -1, 2.6)], KSI), ([(0, 0, 0, 3.4), (-1.6, -1, 1.4, 2.8)], KSI), ([(0, 0, 0, 3.2), (1, -1.4, 1, 2.8)], KAM))):  # skały: grube klocki 2 × 2
    n = "Skala%d" % (i + 1)
    g.kosc(n, "", (0, 0, 0))

    def f(x, y, z):
        x, y, z = (2 * math.floor(q / 2) + 1 for q in (x, y, z))
        if any((x - a) ** 2 + (y - b_) ** 2 + (z - c) ** 2 <= r * r + .5 for a, b_, c, r in kule):
            return pal[1 if y > 1 else 2 if y > -1 else 4]
    g.bryla(n, f, -6, 6, -6, 6, -6, 6)
# kłęby pyłu: kopa z kilku kul, krem na wierzchu, lila w cieniu (bez spoin)
PYL = ["FAECE6", "E6D2DE", "C4AED0", "9A86BA", "7868A4"]
for i, kule in enumerate(([(1, 0, 0, 6.4), (-7, -2, 1, 4.6), (8, -1.5, 0, 5), (3, 6, 0, 4.4)], [(0, 0, 0, 5.8), (-6, 3, 0, 4.6), (6, -2, 1, 4.4)], [(-1, 1, 0, 5.6), (6, -1, 1, 4.8), (11, -3, 0, 3.2), (-7, -2.5, 0, 3.8)])):
    n = "Pyl%d" % (i + 1)
    g.kosc(n, "", (0, 0, 0))

    def f(x, y, z):
        x, y, z = 2 * math.floor(x / 2) + 1, 2 * math.floor(y / 2) + 1, 2 * math.floor(z / 2) + 1  # klocki 2 × 2: grube schodki, mało trójkątów
        w = None
        for a, b_, c, r in kule:
            d = math.sqrt((x - a) ** 2 + (y - b_) ** 2 + (z - c) ** 2)
            if d <= r + .3:
                u = (y - b_) / r
                t = 0 if u > .45 else 1 if u > -.05 else 2 if u > -.5 else 3
                w = t if w is None else min(w, t)
        return None if w is None else PYL[w + (1 if y < -2 else 0)]
    g.bryla(n, f, -14, 16, -8, 12, -8, 8)

if __name__ == "__main__":
    for x, n, gl in ((m, "DaneKsiezyca", ()), (g, "DaneGruzu", ("Pyl1", "Pyl2", "Pyl3"))):
        pl = os.path.join(CEL, n + ".luau")
        tr = x.model(n, plik=pl, gladkie=gl)
        s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/ksiezyc.py (kostki)")
        open(pl, "w", encoding="utf-8", newline="\n").write(s)
        print(n, "trojkatow", tr, "znakow", len(s), {k: 2 * len(x.czworokaty(k)) for k, _, _ in x.kosci})
