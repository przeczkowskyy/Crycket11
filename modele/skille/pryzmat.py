# -*- coding: utf-8 -*-
"""Prism Overdrive z kostek: wielki kryształ z ośmiu części, krąg barw na murawie, lustro, promienie, belki wiązek, biały promień, klejnoty i łuk tęczy.
python -B modele/skille/pryzmat.py  → zrodla/pojedynek/Ataki/pryzmat/DanePryzmatu.luau i DaneTeczy.luau
Osie: kryształ stoi czołem do +Z, krąg leży w XZ, lustro patrzy w +Z, promień rośnie z zera w +Y (cienki przy zerze), belka i biały promień leżą wzdłuż Z
(środek w zerze), tęcza stoi czołem do +Z, środek łuku w zerze. Wielkość na boisku ustawia Strzal.luau.
Neon z bloomem świeci w grze dużo mocniej niż w podglądzie, dlatego świecą tylko krąg na murawie i rdzenie („Zar”, „Rdzen”): wąski krzyż w środku promienia,
którego rogi („Promien”, „Bialy”) są zwykłymi, cieniowanymi kostkami, oraz przerywane paski w tęczy („Pasy”). Kryształ, lustra, belki i klejnoty nie świecą."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

BIALY, SZRON, LAWENDA, NOC = "FFFFFF", "DDF4FF", "C8B4FF", "1B1150"
# sześć barw od czerwieni do fioletu, każda w czterech tonach od światła do cienia (barwy z arkusza mix15, rząd 3)
TECZA = [
    ["FFC2C6", "FF7C84", "F93F55", "CE2146"],
    ["FFE0B0", "FFB650", "FF8F1C", "DE6A0E"],
    ["FFF8C4", "FFEA6C", "FFD426", "EDA90E"],
    ["D6FFC6", "92F07C", "4FD14C", "2AA544"],
    ["C6F3FF", "6CD8FF", "22AEFA", "1A7CDC"],
    ["F2D0FF", "DA92FF", "B658F4", "8636CC"],
]
# te same barwy dla zwykłych kostek: jaśniejsze i czystsze, bo nocne światło sceny je przyciemnia
ZWYKLE = [
    ["FFB4BC", "FF6676", "FF3A54", "E02848"],
    ["FFDC9E", "FFAC40", "FF8C14", "E8700C"],
    ["FFF6B0", "FFE658", "FFD220", "F2B210"],
    ["CAFFB6", "80F06C", "4AE052", "28B84C"],
    ["BCF2FF", "62D8FF", "20B8FF", "1C90F4"],
    ["F0CCFF", "D688FF", "B860FF", "9448EC"],
]
LICO = {(0, 1, 0): 0, (0, 0, 1): .06, (0, 0, -1): .10, (1, 0, 0): .15, (-1, 0, 0): .19, (0, -1, 0): .32}  # ile cienia (fiolet) dostaje ściana


class Pola(dict):
    """Kostki bryły, która styka się z drugą (ciało i rdzeń promienia): ścian między nimi nie rysujemy."""
    obok = ()

    def __contains__(self, q):
        return dict.__contains__(self, q) or q in self.obok


class Swieci(Woksele):
    """Neon nie łapie światła, więc każda jego ściana dostaje własny ton. `lamowki`: pudełka wywinięte na lewą stronę, z których widać tylko
    dalsze ściany, czyli ciemny brzeg wokół bryły. Dzięki niemu barwy czytają się na jasnym niebie i nie zlewają się, gdy wiązki się krzyżują."""
    def __init__(self, *a, **k):
        super().__init__(*a, brzeg=0, **k)
        self.lamowki, self.bez = {}, {}

    def para(self, cialo, rdzen, staw=(0, 0, 0)):
        self.kosc(cialo, "", staw)
        self.kosc(rdzen, "", staw, neon=True)
        a, b = Pola(), Pola()
        a.obok, b.obok = dict.keys(b), dict.keys(a)
        self.pola[cialo], self.pola[rdzen] = a, b

    def czworokaty(self, k):
        w = []
        for r, d, kol in super().czworokaty(k):
            if d in self.bez.get(k, ()):
                continue
            if k in self.neon:
                kol = _hex(tuple(a + (b - a) * LICO[d] for a, b in zip(_rgb(kol), (58, 26, 132))))
            w.append((r, d, kol))
        for (x0, x1, y0, y1, z0, z1), pomin, kol in self.lamowki.get(k, ()):
            for d in KIER:
                if d in pomin:
                    continue
                o = next(i for i in range(3) if d[i])
                lo, hi = (x0, y0, z0), (x1, y1, z1)
                a, b = [(1, 2), (2, 0), (0, 1)][o]
                rogi = []
                for u, v in ((lo[a], lo[b]), (hi[a], lo[b]), (hi[a], hi[b]), (lo[a], hi[b])):
                    q = [0, 0, 0]
                    q[o], q[a], q[b] = hi[o] if d[o] > 0 else lo[o], u, v
                    rogi.append(tuple(q))
                w.append((rogi[::-1] if d[o] > 0 else rogi, d, kol))
        return w

    def lamowka(self, k, pudlo, pomin=(), kol=NOC):
        self.lamowki.setdefault(k, []).append((pudlo, pomin, kol))


def szum(*p):
    x = math.sin(sum(a * b for a, b in zip(p, (127.1, 311.7, 74.7)))) * 43758.5453
    return x - math.floor(x)


def barwa(nr, t, tony=TECZA):
    """nr: 0–5 (ułamek: ton pośredni z następną barwą), t: 0 światło … 3 cień"""
    t = max(0, min(3, int(t)))
    i = int(nr) % 6
    return tony[i if nr - int(nr) < .5 else (i + 1) % 6][t]


m = Swieci(0.1)  # dziesięć kostek to jednostka

# ================================================================ KRYSZTAŁ: ośmiościan 20 × 24 × 12 kostek, rozcięty na osiem części; każda ma staw we własnym środku
RX, RY, RZ = 10.6, 12.6, 6.4
OSMA = [(sx, sy, sz) for sy in (1, -1) for sz in (1, -1) for sx in (-1, 1)]  # 1–4 góra, 5–8 dół; 1, 2 i 5, 6 to przód


def krysztal(x, y, z):
    q = abs(x) / RX + abs(y) / RY + abs(z) / RZ
    if q > 1:
        return None
    u, v = abs(x) / RX, abs(y) / RY
    s = szum(math.floor(x / 2), math.floor(y / 2), z > 0)
    if u + v > .86 - .02 / max(.1, v + u):  # krawędź obrysu
        return BIALY if s > .25 else SZRON
    if abs(x) < 1:  # pionowa krawędź pośrodku
        return BIALY
    if abs(y) < 1:
        return SZRON if x < 0 else "E6D8FF"
    przod = x if z > 0 else -x
    if y > 0:  # góra: z lewej lód, z prawej fiolet
        L_ = ["DCFAFF", "9CEAFF", "58D6FF", "2CBCFF"] if przod < 0 else ["E6CEFF", "C08EFF", "9C64FF", "7C48F4"]
        return L_[max(0, min(3, int(.6 + 2.3 * (1 - v) * (.55 + .45 * u) + 1.5 * (s - .5) + (0 if u > .4 else .5))))]
    # dół: wachlarz barw rozchodzi się od środka kryształu
    a = math.degrees(math.atan2(-y / RY, przod / RX))  # 0 w prawo … 180 w lewo
    nr = max(0, min(5, int((a - 8) / 164 * 6)))
    nr = [5, 0, 1, 2, 3, 4][nr]
    return barwa(nr, 1.55 + .9 * (s - .5) + (.6 if u + v < .42 else 0) - (.5 if u + v > .72 else 0), ZWYKLE)


for i, (sx, sy, sz) in enumerate(OSMA):
    n = "Kr%d" % (i + 1)
    m.kosc(n, "", (sx * .30, sy * .36, sz * .16))
    m.bryla(n, krysztal, *((0, 11) if sx > 0 else (-11, 0)), *((0, 13) if sy > 0 else (-13, 0)), *((0, 7) if sz > 0 else (-7, 0)))
    # płaszczyzny cięcia w jednej jasnej barwie: widać je dopiero, gdy kryształ pęka
    for (x, y, z) in list(m.pola[n]):
        for d in ((-sx, 0, 0), (0, -sy, 0), (0, 0, -sz)):
            m.sciany[n][(x, y, z), d] = SZRON

# ================================================================ KRĄG na murawie: sześć łuków, każdy przechodzi w następną barwę
RK = 17.5
for i in range(6):
    n = "Luk%d" % (i + 1)
    m.kosc(n, "", (0, 0, 0), neon=True)
    for x in range(-20, 20):
        for z in range(-20, 20):
            a, b = x + .5, z + .5
            r = math.hypot(a, b)
            if not RK - 1.15 < r < RK + 1.15:
                continue
            kat = (math.degrees(math.atan2(b, a)) + 90) % 360 / 60  # 0–6
            if int(kat) != i:
                continue
            q = kat - i
            s = szum(int(kat * 5), i, 3)
            h = 2 if s > .3 else 3
            for y in range(h):
                m.pola[n][x, y, z] = barwa(i + (.6 if q > .78 else 0), (1.1 if y == h - 1 and r > RK else 1.9) + .8 * s + (1 if y == 0 else 0))

# ================================================================ LUSTRO: ośmiokątna tafla w białej ramie, z ciemnym brzegiem i ukośnym odblaskiem
m.kosc("Lustro", "", (0, 0, 0))


def osmiokat(x, y):
    a, b = abs(x), abs(y)
    return max(a, b, (a + b) * .72)


for x in range(-10, 10):
    for y in range(-10, 10):
        a, b = x + .5, y + .5
        r = osmiokat(a, b)
        if r > 9.6:
            continue
        if r > 8.6:
            for z in (-1, 0):
                m.pola["Lustro"][x, y, z] = NOC
        elif r > 6.6:  # rama z obu stron taka sama, więc lustro nigdy nie pokazuje pustego tyłu
            for z in range(-2, 2):
                m.pola["Lustro"][x, y, z] = LAWENDA if (a > 0 and b < 0) == (z >= 0) and abs(a) + abs(b) > 0 and (a > 0) != (b > 0) else BIALY
        else:
            for z, u, d in ((0, a + b, a - b), (-1, b - a, -a - b)):  # tafla: od lewej u góry jasny lód, w dół w błękit i fiolet, dwa ukośne odblaski
                t = "9AF0FF" if d < -4 else "44D2FF" if d < 1.5 else "2CA8FF" if d < 6 else "7A7CFF"
                if -2.4 < u < .4 or 2.4 < u < 3.8:
                    t = BIALY
                m.pola["Lustro"][x, y, z] = t

# ================================================================ PROMIENIE: cienkie i białe przy zerze, dalej coraz grubsze i nasycone, tępy koniec (mix15, 3. klatka)
DP = 24
for i in range(6):
    n, zar = "Promien%d" % (i + 1), "Zar%d" % (i + 1)
    m.para(n, zar)
    for y in range(DP):
        q = (y + .5) / DP
        c = y // 3
        h = 1.05 + 2.1 * q ** 1.15
        for x in range(-4, 4):
            for z in range(-4, 4):
                a, b = x + .5, z + .5
                ha = h + .9 * (szum(c, a > 0, i) - .5)
                hb = h + .9 * (szum(c, b > 0, i + 7) - .5)
                if abs(a) > ha or abs(b) > hb:
                    continue
                if abs(a) < 1 or abs(b) < 1:  # rdzeń: krzyż na dwie kostki
                    m.pola[zar][x, y, z] = BIALY if q < .13 else barwa(i, (1.2 if c % 2 else 2.2) - (1 if q < .3 else 0))
                    continue
                t = 1.9 - 1.0 * (a < 0 and b > 0) + 1.5 * (szum((x + 4) // 3, c, z // 3 + i) - .5) - 3.0 * max(0, .42 - q) / .42 - (1.0 if y == DP - 1 else 0)
                m.pola[n][x, y, z] = BIALY if t < -.35 else barwa(i, t, ZWYKLE)
    for y0, y1 in ((0, 6), (6, 15), (15, 24)):
        g = 1.05 + 2.1 * ((y1 - 1) / DP) ** 1.15 + .95
        m.lamowka(n, (-g, g, y0 if y0 else -.6, y1 if y1 < DP else DP + .7, -g, g), [d for d, j in (((0, -1, 0), y0 > 0), ((0, 1, 0), y1 < DP)) if j])

# ================================================================ BELKI wiązek: 12 kostek długości, cegiełki po 3 kostki przesunięte schodkiem
for i in range(6):
    n = "Belka%d" % (i + 1)
    m.kosc(n, "", (0, 0, 0))
    for z in range(-6, 6):
        c = (z + 6) // 3
        dx, dy = (0, 1, 0, -1)[(c + i) % 4] * .5, (1, 0, -1, 0)[(c + i) % 4] * .5
        for x in range(-2, 2):
            for y in range(-2, 2):
                a, b = x + .5 - dx, y + .5 - dy
                if abs(a) > 1.51 or abs(b) > 1.51:
                    continue
                t = (.9 if b > .4 else 2.0) + (.8 if a > .6 else 0) + 1.2 * (szum(c, i, x > 0) - .5) - (.7 if (z + 6) % 3 == 0 else 0)
                m.pola[n][x, y, z] = barwa(i, max(1, t), ZWYKLE)  # bez pasteli: co trzecia belka świeci (Strzal.luau robi z tych samych danych drugą, neonową)
    m.lamowka(n, (-2.6, 2.6, -2.6, 2.6, -6, 6), [(0, 0, 1), (0, 0, -1)])

# ================================================================ BIAŁY PROMIEŃ: świecący rdzeń, wokół białe kostki i kilka cegiełek w barwach tęczy
m.para("Bialy", "Rdzen")
for z in range(-6, 6):
    c = (z + 6) // 3
    for x in range(-4, 4):
        for y in range(-4, 4):
            a, b = x + .5, y + .5
            r = max(abs(a), abs(b), (abs(a) + abs(b)) * .74)
            if r > 3.6 + (.0 if szum(c, x, y > 0) < .7 else -.9):
                continue
            kat = (math.degrees(math.atan2(b, a)) + 360) % 360 / 60
            brzeg = r > 2.9
            if abs(a) < 1 or abs(b) < 1:
                m.pola["Rdzen"][x, y, z] = SZRON if szum(c, x > 0, y > 0) > .5 else BIALY
                continue
            if brzeg and szum(c, int(kat), 9) > .74:  # kolorowe cegiełki też świecą: zwykłe pastele nocą brązowieją
                m.pola["Rdzen"][x, y, z] = barwa(int(kat), 1.2 + szum(c, int(kat), 2))
            else:
                m.pola["Bialy"][x, y, z] = BIALY
m.lamowka("Bialy", (-4.7, 4.7, -4.7, 4.7, -6, 6), [(0, 0, 1), (0, 0, -1)], "6A32D8")

# ================================================================ KLEJNOTY: kostki z jasnym krzyżem na ścianach i nadgryzionymi rogami
for i in range(6):
    n = "Klejnot%d" % (i + 1)
    m.kosc(n, "", (0, 0, 0))
    for x in range(-3, 3):
        for y in range(-3, 3):
            for z in range(-3, 3):
                p = [abs(q + .5) for q in (x, y, z)]
                if sum(q > 2 for q in p) >= 2 and szum(x * 7 + z, y, i) > .35 or sum(q > 2 for q in p) == 3:
                    continue
                krzyz = sorted(p)[0] < 1 and sorted(p)[1] < 1 or sorted(p)[1] < 2 and szum(x, y * 3 + z, i) > .8
                m.pola[n][x, y, z] = barwa(i, 0 if krzyz else 1.0 + (.9 if y < 0 else 0) + (.5 if x > 0 else 0), ZWYKLE)
    m.lamowka(n, (-3.5, 3.5, -3.5, 3.5, -3.5, 3.5))

# ================================================================ TĘCZA: łuk o promieniu 47 kostek, sześć pasów po dwie kostki, ciemny brzeg z obu stron; dziewięć kawałków
RT, NT_ = 47, 9
pola, swiatla_t = {}, {}
for x in range(-RT - 1, RT + 1):
    for y in range(0, RT + 1):
        a, b = x + .5, y + .5
        r = RT - math.hypot(a, b)
        if not 0 <= r < 14:
            continue
        kat = 180 - math.degrees(math.atan2(b, a))  # od lewej do prawej
        k = min(NT_ - 1, int(kat / 180 * NT_))
        if r < 1 or r >= 13:
            kol = NOC
        else:
            i = int((r - 1) // 2)
            c = int(kat / 180 * 46 + i * .5)
            wew = (r - 1) % 2 >= 1
            if wew and c % 3:  # przerywany pasek w każdej barwie świeci
                swiatla_t.setdefault(k, {})[x, y] = barwa(i, 1.5 + .9 * szum(c, i, 4))
                continue
            kol = barwa(i, (1.7 if wew else .9) + .9 * (szum(c, i, 4) - .5), ZWYKLE)
        pola.setdefault(k, {})[x, y] = kol
for k in range(NT_):
    n, zar = "Tecza%d" % (k + 1), "Pasy%d" % (k + 1)
    f = math.radians(180 - (k + .5) * 180 / NT_)
    m.para(n, zar, (round(40 * math.cos(f)) * .1, round(40 * math.sin(f)) * .1, 0))
    m.bez[n] = m.bez[zar] = [(0, 0, -1)]  # tyłu nikt nie widzi
    for (x, y), kol in swiatla_t[k].items():
        for z in range(-1, 2):
            m.pola[zar][x, y, z] = kol
    for (x, y), kol in pola[k].items():
        for z in (range(-1, 1) if kol == NOC else range(-1, 2)):
            m.pola[n][x, y, z] = kol

if __name__ == "__main__":
    wszystkie = m.kosci
    for nazwa, poczatki in (("DanePryzmatu", ("Kr", "Luk", "Lustro", "Bialy", "Rdzen", "Klejnot")), ("DaneTeczy", ("Promien", "Zar", "Belka", "Tecza", "Pasy"))):  # dwa pliki, bo skrypt ma najwyżej 199 999 znaków
        m.kosci = [k for k in wszystkie if k[0].startswith(poczatki)]
        plik = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "pryzmat", nazwa + ".luau")
        print(nazwa, m.model("", plik=plik), "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci), "| znaków", os.path.getsize(plik))
