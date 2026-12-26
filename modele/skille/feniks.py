# -*- coding: utf-8 -*-
"""Phoenix Flare z kostek: feniks (25 ruchomych kości) oraz pióra, języki ognia i gniazdo z popiołu.
python -B modele/skille/feniks.py  → zrodla/pojedynek/Ataki/feniks/DaneFeniksa.luau i DaneOgnia.luau
Feniks: przód −Z, zero w środku piersi, skrzydła rozłożone płasko w bok (X), lotki do tyłu (+Z), ogon do tyłu, łapy w dół.
Pióra leżą w XZ i biegną w −Z, języki ognia stoją w zerze i rosną w +Y, gniazdo leży na ziemi wokół zera. Wielkość na boisku ustawia Strzal.luau.
Świecą tylko końcówki lotek i czuba (osobne kości KoncX, LotkiX, CzubKon), płomyki i mniejsze luźne pióra: neon z bloomem zjada rysunek, więc reszta ptaka jest zwykła i cieniowana."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "feniks")
# od białego żaru do głębokiego karminu; barwy z kafla (mix13), banera (mix14) i arkusza efektów (mix15, rząd 4)
ZAR = ["FFF6D2", "FFE88C", "FFDA54", "FFC230", "FFA01C", "FF7018", "F2442A", "CC2236", "8E1238", "5A0C38"]
NEON = ["FFC64A", "FFA41C", "FF7C10", "F2481A", "CE2424"]  # świecące: nasycone i ciemniejsze, bo bloom sam je rozjaśnia; pierwszy ton tylko na małe rdzenie
BIEL_, CIEMNY, MASKA = "FFFFFF", "3A0A30", "6E0E36"
LICO = {(0, 1, 0): 1.0, (0, 0, -1): .98, (0, 0, 1): .90, (1, 0, 0): .90, (-1, 0, 0): .86, (0, -1, 0): .92}  # spód skrzydeł widać z przodu, więc jest prawie tak jasny jak wierzch


class Swieci(Woksele):
    """Zwykłe kości cieniuje klasa Woksele i światło gry. Neon światła nie łapie, więc tam każda ściana dostaje własny ton; cień żółci idzie w pomarańcz."""
    def czworokaty(self, k):
        w = super().czworokaty(k)
        if k not in self.neon:
            return w
        n = []
        for r, d, kol in w:
            x, c = LICO[d], _rgb(kol)
            p = (.45, 1.5, 1.7) if c[0] > 200 and c[2] < 170 else (1.0, 1.1, .8)
            n.append((r, d, _hex(tuple(q * x ** e for q, e in zip(c, p)))))
        return n


def szum(*p):
    x = math.sin(sum(a * b for a, b in zip(p, (127.1, 311.7, 74.7)))) * 43758.5453
    return x - math.floor(x)


def zar(t):
    return ZAR[max(0, min(len(ZAR) - 1, int(t)))]


K = 0.1  # dziesięć kostek to jednostka
m = Swieci(K)


def kosc(n, rodzic, x, y, z, neon=False):
    m.kosc(n, rodzic, (x * K, y * K, z * K), neon=neon)


def lisc(s):
    """szerokość pióra 0–1 wzdłuż długości: wąska nasada, najszersze za połową, ostry koniec"""
    return min(1, .55 + .75 * s) if s < .62 else max(.12, 1 - ((s - .62) / .38) ** 1.7)


def pioro(k, x0, z0, kat, dl, szer, y, tony, konce, od=.72):
    """Płaskie pióro w XZ: od (x0, z0) w kierunku kat (0 = +X, 90 = +Z), y: warstwa. tony: numery w ZAR od nasady do czubka; konce: świecąca kość na końcówkę (od części `od` długości)."""
    a = math.radians(kat)
    dx, dz = math.cos(a), math.sin(a)
    r = int(dl + szer + 2)
    for x in range(math.floor(x0) - r, math.ceil(x0) + r):
        for z in range(math.floor(z0) - r, math.ceil(z0) + r):
            px, pz = x + .5 - x0, z + .5 - z0
            s, o = px * dx + pz * dz, px * -dz + pz * dx
            if not 0 <= s <= dl or abs(o) > szer * lisc(s / dl):
                continue
            q = s / dl + .05 * math.sin(3 * abs(o))
            if q > od:
                m.pola[k].pop((x, y, z), None)
                m.pola[konce][x, y, z] = NEON[0 if q > .93 else 1 if q > od + .24 else 2 if q > od + .08 else 3]
            elif not konce or (x, y, z) not in m.pola[konce]:
                m.pola[k][x, y, z] = zar(tony[max(0, min(len(tony) - 1, int(q / od * len(tony))))])


# ================================================================ FENIKS
# ---------------------------------------------------------------- tułów: pierś jak czerwone serce, grzbiet w łuskach z piór
kosc("Tulow", "", 0, 0, 0)


def tulow(x, y, z):
    q = (z + 7) / 15  # 0 pierś, 1 zad
    hw = 4.6 * math.sin(math.pi * min(1, .30 + .62 * q)) ** .8 if q > .32 else 3.2 + 1.5 * q / .32
    dol, gora = -5.2 + 3.6 * max(0, q - .25) - .8 * (q < .08), 3.6 - 1.2 * max(0, q - .5) - .9 * (q < .08)
    s, h = (dol + gora) / 2, (gora - dol) / 2
    if abs(x) > hw or abs(y - s) > h or abs(x) - hw + abs(y - s) - h > -1.9:
        return None
    rz = math.floor((z + 7) / 3)
    faza = (abs(x) + 1.5 * (rz % 2)) % 3
    luska = (z + 7) % 3 > (1.9 if .8 < faza < 2.2 else 1.1)  # brzeg łuski
    if y < 0 or z < -4.5:  # pierś i brzuch: serce, ku ogonowi złote
        t = 6 if q < .55 else 5
        if abs(x) < 1.2 and q < .5:
            t = 5
        return zar(t + (1 if luska else 0))
    return zar((4 if q < .5 else 5) + (2 if luska else 0))


m.bryla("Tulow", tulow, -6, 6, -7, 5, -7, 8)

# ---------------------------------------------------------------- szyja: złota, ząbkami wchodzi w czerwoną pierś; kryza z piór u nasady
kosc("Szyja", "Tulow", 0, 1.5, -4)


def szyja(x, y, z):
    i = y - 0
    zs, hw = -4.2 - .42 * i, 3.4 - .13 * i
    if abs(x) > hw or abs(z - zs) > hw - .1 or abs(x) + abs(z - zs) > 1.72 * hw:
        return None
    przod = z < zs - .6
    zab = 3.0 + (1.6 if int(abs(x)) % 2 == 0 else 0)
    if i < zab:
        return zar(5 if przod else 6)
    if not przod and int(y + abs(x)) % 4 == 0:
        return zar(5)
    return zar(2 if przod else 3)


m.bryla("Szyja", szyja, -4, 4, 0, 11, -13, 1)
for x, z, d in ((-4, -5, 3), (3, -5, 3), (-4, -3, 2), (3, -3, 2), (-3, -8, 3), (2, -8, 3), (-1, -9, 4), (0, -9, 4)):  # kryza: pióra opadają na pierś
    for i in range(d):
        m.pola["Szyja"][x, 2 - i, z] = zar(1 if i == 0 else 2 if i < d - 1 else 3)

# ---------------------------------------------------------------- głowa: drapieżna, z ciemną maską, żarzącym okiem i hakowatym dziobem
kosc("Glowa", "Szyja", 0, 10, -8.5)
G = "Glowa"


def glowa(x, y, z):
    a, h, q = abs(x), y - 9, z + 15.5  # q: 0 czoło
    if a > (3.0 if h < 1 or h > 6 else 4.0) or (q < 1 and (a > 3 or h > 6)) or (z > -7 and (h > 6 or a > 3)):
        return None
    if h > 5:
        return zar(1 if q < 4 else 2)
    if h < 1.1:
        return zar(3)
    return zar(2 if q < 5 else 3)


m.bryla(G, glowa, -4, 4, 9, 16, -15, -6)
# dziób: gruby u nasady, koniec schodkami zagina się w dół; nozdrza ciemne
for x0, x1, y0, y1, z0, z1, t in ((-2, 2, 11, 14, -17, -15, 1), (-1, 1, 14, 15, -17, -15, 0), (-2, 2, 11, 13, -18, -17, 1), (-1, 1, 13, 14, -19, -17, 0), (-1, 1, 10, 13, -19, -18, 1), (-1, 1, 9, 12, -20, -19, 2), (-1, 1, 8, 11, -21, -20, 3), (-1, 1, 7, 9, -22, -21, 4)):
    m.pudlo(G, zar(t), x0, x1, y0, y1, z0, z1)
m.maluj(G, CIEMNY, lambda x, y, z: y < 12 and z < -15 and z > -19 and abs(x) < 1.6)  # podniebienie
m.obraz(G, "prawo", 16, 13, ["n"], {"n": zar(6)})
m.obraz(G, "lewo", -17, 13, ["n"], {"n": zar(6)})
# oko z boku: maska ciągnie się od dzioba do tyłu, brew opada ku dziobowi; żółta tęczówka, biały żar
KL = {"m": MASKA, "k": CIEMNY, "w": BIEL_, "z": zar(1), "b": zar(0), "r": zar(6)}
MASKA_ = ["r....", "mmr..", "mkkmm", "mwwkm", "mwzkr", ".mmm.", "..r.."]
m.obraz(G, "lewo", -15, 15, MASKA_, KL)
m.obraz(G, "prawo", 10, 15, [w[::-1] for w in MASKA_], KL)
m.obraz(G, "przod", -4, 14, ["m......m", "mm....mm", "wkm..mkw", "wm....mw", "m......m"], KL)
for s in (-1, 1):  # jasny policzek z trzech piórek
    for y, dl, t in ((9, 2, 1), (10, 3, 0), (11, 2, 2)):
        x = 4 if s > 0 else -5
        m.pudlo(G, zar(t), x, x + 1, y, y + 1, -9, -9 + dl)
kosc("Zuchwa", G, 0, 10, -14)
m.pudlo("Zuchwa", zar(3), -2, 2, 9, 11, -17, -13)
m.pudlo("Zuchwa", zar(4), -1, 1, 9, 10, -19, -17)
m.maluj("Zuchwa", "B0184A", lambda x, y, z: y > 10 and abs(x) < 1 and z > -17)  # język

# ---------------------------------------------------------------- czub: pięć piór odchylonych do tyłu, najdłuższe w środku
kosc("Czub", G, 0, 15, -9)
kosc("CzubKon", "Czub", 0, 15, -9, True)


def pioropusz(x0, sz, pkt, tony):
    """pióro w płaszczyźnie YZ: łamana (y, z), z szerokim końcem"""
    n = len(pkt) - 1
    for i in range(n * 6 + 1):
        q = i / (n * 6)
        j = min(n - 1, int(q * n))
        u = q * n - j
        y, z = (pkt[j][w] + (pkt[j + 1][w] - pkt[j][w]) * u for w in (0, 1))
        h = 1.0 + 1.1 * math.sin(math.pi * min(1, q * 1.05)) ** .7 * (q > .3)
        for yy in range(math.floor(y - h / 2 + .5), math.ceil(y + h / 2)):
            for x in range(x0, x0 + sz):
                p = (x, yy, math.floor(z))
                if q > .80:
                    m.pola["Czub"].pop(p, None)
                    m.pola["CzubKon"][p] = NEON[0 if q > .94 else 1]
                elif p not in m.pola["CzubKon"]:
                    m.pola["Czub"][p] = zar(tony[min(len(tony) - 1, int(q * len(tony)))])


pioropusz(-1, 2, [(15, -14), (17, -10), (20, -5), (21, 2), (24, 7)], (3, 4, 6, 5, 3, 1, 0))
for x in (-3, 2):
    pioropusz(x, 1, [(15, -12), (16.5, -8), (18, -1), (20, 4)], (3, 5, 6, 4, 2, 1))
for x in (-4, 3):
    pioropusz(x, 1, [(13, -8), (14, -3), (14, 1), (16, 4)], (4, 6, 5, 3, 2))

# ---------------------------------------------------------------- skrzydła (prawe, lewe to lustro): złota krawędź, czerwone pokrywy, lotki od pomarańczu do żaru
# Warstwy leżą jedna pod drugą (ramię wyżej, dłoń niżej), więc złożone skrzydło nie migoce.
for st, w in ((1, "P"), (-1, "L")):
    kosc("Ramie" + w, "Tulow", 3 * st, 2.5, -2)
    kosc("Przed" + w, "Ramie" + w, 11 * st, 2.5, -2.5)
    kosc("Lotki" + w, "Przed" + w, 11 * st, 2.5, -2.5, True)
    kosc("Dlon" + w, "Przed" + w, 20 * st, 2.5, -2.5)
    kosc("Konc" + w, "Dlon" + w, 20 * st, 2.5, -2.5, True)


def krawedz(k, x0, x1, y0, z0, gl):
    """przednia krawędź: wałek, u góry i z przodu najjaśniejszy"""
    for x in range(x0, x1):
        for z in range(z0, z0 + gl):
            for y in range(y0, y0 + 3):
                if z == z0 + gl - 1 and y == y0 + 2:
                    continue
                m.pola[k][x, y, z] = zar(1 if z == z0 else 2 if z < z0 + 2 else 3)


def pokrywy(k, x0, x1, y, z0, dl):
    """dwa rzędy krótkich czerwonych piór pod krawędzią; rząd wyższy jaśniejszy"""
    for x in range(x0, x1):
        for z in range(z0, z0 + dl):
            i = (x - x0) % 3
            r = z - z0
            if r >= dl - (1 if i == 1 else 2 if i == 2 else 3) + 1:
                continue
            m.pola[k][x, y, z] = zar(6 if r > 2 or i == 2 else 5)
            if r < 2:
                m.pola[k][x, y + 1, z] = zar(4 if i != 2 else 5)


R = "RamieP"
for i in range(4):  # lotki ramienia: krótsze przy ciele
    pioro(R, 3.6 + 2.4 * i, 1, 90 - 2 * i, 9.5 + 1.1 * i, 1.75, 2, (6, 5, 4, 4, 3, 2), None, 2)
pokrywy(R, 3, 12, 2, 0, 6)
krawedz(R, 2, 12, 2, -4, 4)
P = "PrzedP"
for i in range(4):
    pioro(P, 12.4 + 2.5 * i, 0, 88 - 5 * i, 13.2 + .9 * i, 1.85, 1, (6, 5, 4, 4, 3, 2), "LotkiP", .52)
pokrywy(P, 11, 21, 1, -1, 6)
krawedz(P, 11, 21, 1, -5, 4)
D = "DlonP"
for i, (kat, dl) in enumerate(((66, 16), (50, 18), (34, 19), (18, 19), (2, 18))):
    pioro(D, 21.0 + .3 * i, -1.6 - .5 * i, kat, dl, 1.95, 0, (6, 5, 5, 4, 4, 3, 2), "KoncP", .46)
pokrywy(D, 20, 25, 0, -2, 5)
krawedz(D, 20, 25, 0, -5, 3)
m.pudlo(D, zar(1), 25, 28, 0, 2, -5, -3)
for n in ("Ramie", "Przed", "Dlon", "Lotki", "Konc"):
    m.lustro(n + "P", n + "L")

# ---------------------------------------------------------------- ogon: pięć długich piór z okiem na końcu, każde na swojej warstwie
for i, (x, y, dl) in enumerate(((-2.4, -1, 17), (-1.2, 0, 22), (0, 1, 27), (1.2, 0, 22), (2.4, -1, 17))):
    k = "Ogon%d" % (i + 1)
    kosc(k, "Tulow", x, y + .5, 6.5)
    b = round(x)
    for z in range(5, 5 + dl):
        s = (z - 5) / dl
        w = 1.0 if s < .62 else 2.0 if s < .68 else 3.0 if s < .86 else 2.0 if s < .93 else 1.0
        if s < .25:
            w = 2.0 if i == 2 else 1.0
        for xx in range(-int(w), int(w)):
            t = 6 if s < .2 else 5 if s < .4 else 4 if s < .6 else 3
            if s >= .62:
                r = math.hypot(xx + .5, (s - .77) * dl)
                t = 7 if r < 1.2 else 1 if r < 2.3 else 3 if s < .8 else 2
            elif z % 4 == 0 and s > .25:  # krótkie boczne piórka
                m.pola[k][b - 2, y, z] = m.pola[k][b + 1, y, z] = zar(t - 1)
            m.pola[k][b + xx, y, z] = zar(t)

# ---------------------------------------------------------------- łapy: puchate udo i szpony, które chwytają piłkę
for st, w in ((1, "P"), (-1, "L")):
    kosc("Udo" + w, "Tulow", 2.5 * st, -3, 1)
    kosc("Szpon" + w, "Udo" + w, 2.5 * st, -8, 1)
m.bryla("UdoP", lambda x, y, z: None if abs(z - 1) > 2.6 - .28 * max(0, -4 - y) or abs(x - 2.5) > 2.0 - .2 * max(0, -5 - y) else zar(4 if y > -5 else 5 if (int(x) + int(z)) % 2 else 3), 0, 5, -8, -1, -2, 5)
m.lustro("UdoP", "UdoL")
S = "SzponP"
m.pudlo(S, zar(2), 2, 4, -11, -7, 0, 2)
m.pudlo(S, zar(3), 1, 5, -12, -11, -1, 2)
for x, z0 in ((0, -4), (2, -5), (5, -4)):  # trzy palce do przodu, jeden do tyłu, na końcach ciemne pazury
    m.pudlo(S, zar(2), x if x != 2 else 2, x + 1 + (x == 2), -12, -11, z0, 0)
    m.pudlo(S, zar(3), x if x != 2 else 2, x + 1 + (x == 2), -13, -12, z0, z0 + 2)
    m.pudlo(S, MASKA, x if x != 2 else 2, x + 1 + (x == 2), -15, -13, z0, z0 + 1)
m.pudlo(S, zar(2), 2, 4, -12, -11, 2, 4)
m.pudlo(S, MASKA, 2, 4, -14, -12, 3, 4)
m.lustro("SzponP", "SzponL")

# ================================================================ PIÓRA, JĘZYKI OGNIA, GNIAZDO
g = Swieci(K)
# luźne pióra z pikseli: ostre z obu stron, wygięte, z jasną stosiną, jak na arkuszu efektów; czubek w −Z
PIORA = [
    ["....r...", "...rr...", "...ror..", "..rroR..", "..roor..", ".rroor..", ".rooyoR.", ".rooyor.", "rrooyorr", "rooyyoor", "rooyyoor", ".royyor.", ".rryyoR.", "..royor.", "..ryyo..", "...yyr..", "...yw...", "....w...", "....ww..", ".....w.."],
    ["..R...", "..rR..", ".rrr..", ".rorR.", "rroor.", "rroorR", "Rroorr", ".roorr", ".rroor", "..roor", "..roor", "...ooR", "...oo.", "....y.", "....yy", ".....y"],
    ["..o..", "..oy.", ".oyo.", ".oyyo", "ooyyo", "oywyo", "oyywo", ".oyyo", ".oywo", "..yy.", "..yw.", "...w.", "...ww"],
]
ZN = {"w": NEON[0], "y": NEON[1], "o": NEON[2], "r": NEON[3], "R": NEON[4]}
KOL = {"w": zar(0), "y": zar(1), "o": zar(3), "r": zar(5), "R": zar(6)}  # w nocy zwykłe pióra ciemnieją, więc o ton jaśniejsze niż na skrzydłach
for i, w in enumerate(PIORA):
    k = "Pioro%d" % (i + 1)
    g.kosc(k, "", (0, 0, 0), neon=i > 0)  # duże pióro zostaje zwykłe, czerwone i małe złote świecą
    for r, l in enumerate(w):
        for x, zn in enumerate(l):
            if zn != ".":
                g.pola[k][x - len(l) // 2, 0, r - len(w) // 2] = (ZN if i else KOL)[zn]

# języki ognia w XY: szeroki dół, wygięty czubek, w środku złoty żar; środek o kostkę grubszy
JEZYKI = [
    ["......r....", ".....rr....", ".....rr....", "....rrR....", "....rorr...", "...rroor...", "...rooor...", "..rrooorr..", "..rooyoor.r", ".rrooyoorrr", ".rooyyyoorr", "rroyywyoorr", "rooyywwyoor", "rooywwwyyor", ".royywwyor.", "..rooyyor.."],
    ["...r.......", "...rr......", "..rrr...r..", "..rorr..rr.", ".rroor.rrr.", ".rooorrrorr", ".rooyorroor", "rrooyyoooor", "rooyyyyoyor", "rooywwyyyor", "rooywwwyyor", ".royywwyor.", "..rooyyor.."],
]
for i, w in enumerate(JEZYKI):
    k = "Jezyk%d" % (i + 1)
    g.kosc(k, "", (0, 0, 0), neon=True)
    for r, l in enumerate(w):
        for x, zn in enumerate(l):
            if zn != ".":
                gr = 1 if zn in "rR" else 2
                for z in range(-gr, gr):
                    g.pola[k][x - 5, len(w) - 1 - r, z] = ZN[zn]

# gniazdo z popiołu: piłka leży w nim jak jajo; między szarymi klockami świeci żar
POPIOL = ["E4DDF0", "BDB2D2", "9184B0", "655A88", "463A66"]
k = "Gniazdo"
g.kosc(k, "", (0, 0, 0))
for x in range(-14, 14):
    for z in range(-14, 14):
        x_, z_ = 2 * (x // 2) + 1, 2 * (z // 2) + 1  # klocki 2 × 2
        r, n = math.hypot(x_, z_), szum(x_, z_)
        if not 5.2 < r < 12.6 + 1.6 * szum(math.floor(5 * math.atan2(z_, x_)), 3):
            continue
        h = max(1, round(6.0 * math.sin(math.pi * min(1, (r - 3.6) / 10.4)) ** 1.2 + 1.8 * n - .4))
        for y in range(h):
            zarzy = szum(x_ + 40, z_, y // 2) > .80
            g.pola[k][x, y, z] = (zar(4) if n > .5 else zar(5)) if zarzy else POPIOL[0 if y == h - 1 and n > .7 else 1 if y == h - 1 else 2 if y > h / 2 else 3]

def swieci(x):
    """jaka część powierzchni rzeźby to neon"""
    pole = lambda k: sum(math.prod(max(p[i] for p in r) - min(p[i] for p in r) for i in range(3) if not d[i]) for r, d, _ in x.czworokaty(k))
    return sum(pole(k) for k in x.neon) / sum(pole(k) for k, _, _ in x.kosci)


if __name__ == "__main__":
    for x, n in ((m, "DaneFeniksa"), (g, "DaneOgnia")):
        plik = os.path.join(CEL, n + ".luau")
        print(n, x.model("", plik=plik), "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci), "| znaków", os.path.getsize(plik), "| neon %d%% powierzchni" % round(100 * swieci(x)))
