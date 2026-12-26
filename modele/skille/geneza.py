# -*- coding: utf-8 -*-
"""Genesis Paw z kostek: ogromna złota łapa z gwiazd (galaktyki w poduszkach), kocie oczy na niebie, pyszczek z gwiazd i galaktyka spiralna.
python -B modele/skille/geneza.py  → zrodla/pojedynek/Ataki/geneza/{DaneLapyNieba,DaneOczuNieba,DaneGalaktyki}.luau
ŁAPA: palce ku −Z, grzbiet ku +Y, poduszki od spodu, zero w środku dłoni, 1 kostka = 0,7 studa. Każda kość ma bliźniaczkę „…S” ze świecącymi kostkami
(czubki palców, prążki, poduszki); futro to zwykłe klocki z cieniem. OCZY, PYSK i GALAKTYKA: płaskie tarcze przodem do −Z, bez tyłu. Układa je Strzal.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "geneza")


def los(*a):
    x = math.sin(sum(q * m for q, m in zip(a, (12.9898, 78.233, 37.719)))) * 43758.5453
    return x - math.floor(x)


# ================================================================ ŁAPA
K = .7
FUTRO = ["FFD45C", "FFB62E", "F49324", "C46C2C", "88463C", "522A54"]  # od światła do cienia; cień idzie w fiolet nieba
GWIAZDKA, GWIAZDKA2 = "FFE9A8", "FFB84A"
CZUB = ["FFF0B4", "FFD964", "FFB838", "F08C1C"]
PODU = ["FFF2C4", "FF9ACB", "C060F0", "6A3CE0", "3A24A0", "20124E"]  # galaktyka w poduszce: od środka
m = Woksele(K, brzeg=0)


def para(n, rodzic, staw):
    s = tuple(q * K for q in staw)
    m.kosc(n, rodzic, s)
    m.kosc(n + "S", rodzic + "S" if rodzic else "", s, neon=True)


para("Dlon", "", (0, 0, 0))
PALCE = [(-7.0, -9.0, 2.6), (-2.5, -11.4, 2.7), (2.5, -11.4, 2.7), (7.0, -9.0, 2.6)]  # środek w poprzek, czubek, połowa szerokości
for i, (cx, _, _) in enumerate(PALCE):
    para("Palec%d" % (i + 1), "Dlon", (cx, .5, -3.5))
para("Reka1", "Dlon", (0, .5, 5))
para("Reka2", "Reka1", (0, 1, 17))


def futro(x, y, z, u, prog=.98):  # u: −1 spód … 1 grzbiet
    q = los(math.floor(x), math.floor(y), math.floor(z))
    if q > prog:
        return GWIAZDKA if q > (1 + prog) / 2 else GWIAZDKA2
    return FUTRO[0 if u > .74 else 1 if u > .34 else 2 if u > -.06 else 3 if u > -.42 else 4 if u > -.74 else 5]


def super3(x, y, z, r, w):
    return abs(x / r[0]) ** w + abs(y / r[1]) ** w + abs(z / r[2]) ** w


# dłoń: szeroka poducha, do przodu opada, więc palce stoją przed nią jak cztery kulki
m.bryla("Dlon", lambda x, y, z: futro(x, y, z, y / 3.9) if super3(x, y, z - 1.0, (7.0, 3.9, 6.2), 2.2) <= 1 else None, -8, 8, -5, 5, -6, 8)
# poduszka dłoni: szerokie „serce” z galaktyką
for x in range(-6, 6):
    for z in range(-5, 5):
        a, b = x + .5, z + .5
        hw = 5.2 if b > -1 else 5.2 - .9 * (-1 - b)
        if abs(a) < hw and not (b > 3.2 and (abs(a) < 1.2 or abs(a) > 4)):
            r, f = math.hypot(a, b * 1.15), math.atan2(b, a)
            sp = math.cos(2 * f - 4.0 * math.log(r + .6))
            c = PODU[0] if r < 1.0 else PODU[1] if r < 1.8 else (PODU[1] if sp > .55 else PODU[2] if sp > .1 else PODU[3] if sp > -.5 else PODU[4]) if r < 4.2 else PODU[4 if sp > 0 else 5]
            for y in range(-5, -2):
                m.pola["DlonS"][x, y, z] = c
# trzy świecące pręgi na grzbiecie dłoni
for x0, z0, z1 in ((-4, 1, 6), (0, -1, 6), (3, 1, 6)):
    for x in range(x0, x0 + 1):
        for z in range(z0, z1):
            y = max([y for (a, y, b) in m.pola["Dlon"] if a == x and b == z], default=None)
            if y is not None:
                del m.pola["Dlon"][x, y, z]
                m.pola["DlonS"][x, y, z] = CZUB[1]
# palce: pękate kulki z rozgrzanym czubkiem
for i, (cx, cz, hw) in enumerate(PALCE):
    n = "Palec%d" % (i + 1)
    hl = (-1.6 - cz) / 2
    zs = cz + hl
    for x in range(-11, 11):
        for y in range(-6, 6):
            for z in range(-13, 0):
                a, b, c = x + .5, y + .5, z + .5
                yy = (b + .1) / 3.7
                if abs((a - cx) / hw) ** 2.3 + abs(yy) ** 2.2 + abs((c - zs) / hl) ** 2.4 > 1:
                    continue
                if c < cz + (2.0 if yy > .4 else 3.0):
                    m.pola[n + "S"][x, y, z] = "A84C1A" if abs(a - cx) > hw - 1 and yy < .75 and abs(a) < 7 else CZUB[min(3, (0 if c < cz + 1.1 and yy > -.3 else 1 if yy > .1 else 2 if yy > -.5 else 3) + (los(x, y, z) > .72))]
                else:
                    m.pola[n][x, y, z] = FUTRO[4] if abs(a - cx) > hw - 1 and yy < .5 and abs(a) < 7 else futro(a, b, c, yy, .985)
    for x in range(-11, 11):  # poduszeczka
        for z in range(-11, -3):
            a, b = x + .5 - cx, z + .5 - (cz + 3.8)
            r = math.hypot(a, b / 1.2)
            if r < 1.9:
                for y in range(-5, -2):
                    m.pola[n].pop((x, y, z), None)
                    m.pola[n + "S"][x, y, z] = PODU[(0 if r < .8 else 1 if r < 1.25 else 2) + (los(x, z, i) > .75)]
# ręka: dwa odcinki, świecące pręgi, koniec rozsypuje się w gwiazdy
for n, a, b in (("Reka1", 4, 19), ("Reka2", 16, 34)):
    for x in range(-7, 7):
        for y in range(-6, 7):
            for z in range(a, b):
                px, py = x + .5, y + .5 - .5
                hw, hh = (4.3, 3.7) if z < 11 else (5.0, 4.2) if z < 24 else (5.6, 4.8)
                d = .7 if n == "Reka2" and z < 18 else 0
                if abs(px / (hw - d)) ** 2.5 + abs(py / (hh - d)) ** 2.5 > 1:
                    continue
                if z > 24 and los(x // 2, y // 2, z // 3) < (z - 24) / 9.5:
                    continue
                if z in (8, 13, 19, 25, 30) and d == 0 and py / hh > -.5:
                    m.pola[n + "S"][x, y, z] = CZUB[1 if py / hh > .5 else 2 if py / hh > 0 else 3]
                else:
                    m.pola[n][x, y, z] = futro(px, py, z, py / hh, .992)

# ================================================================ OCZY
LICO = (0, 0, 1)


class Plaskie(Woksele):  # tarcze bez tyłu
    def czworokaty(self, k):
        return [q for q in super().czworokaty(k) if q[1] != LICO]


o = Plaskie(1 / 20, wierzch=0, spod=0, brzeg=0)  # oko ma szerokość 1 = 20 kostek
for n in ("OkoL", "OkoP", "Zrenica", "Blik", "Usmiech"):
    o.kosc(n, "", (0, 0, 0), neon=True)
POSW = ["5A2540", "34163C", "1C0D2A"]  # poświata wokół oka schodzi w czerń nieba


def powieki(a):  # górny i dolny brzeg oka; a > 0: kącik zewnętrzny, wyżej
    q = min(1, abs(a) / 10)
    g = 6.6 * (1 - q ** 2.3) ** .75 + .16 * a
    d = -5.4 * (1 - q ** 1.9) ** .85 + .16 * a
    return g, d


def otocz(kost, zn, warstwy, gl=0):  # warstwy: [(do jakiej odległości, barwa)]
    zas = math.ceil(warstwy[-1][0])
    w = {}
    for (x, y) in kost:
        for i in range(-zas, zas + 1):
            for j in range(-zas, zas + 1):
                p = (x + i, y + j)
                if p not in kost:
                    r = max(math.hypot(i, j), .75 * (abs(i) + abs(j)))
                    w[p] = min(w.get(p, 99), r)
    for (x, y), r in w.items():
        for d, c in warstwy:
            if r <= d:
                o.pola[zn][x, y, gl] = c
                break


oko = {}
for x in range(-10, 10):
    for y in range(-8, 9):
        a, b = x + .5, y + .5
        g, d = powieki(a)
        if d < b < g:
            r = math.hypot(a / 9.5, (b + 1.0) / 6.2)
            c = "FFEE9C" if r < .34 else "FFD650" if r < .56 else "FFB42C" if r < .78 else "F58A1A" if r < .97 else "D0601C"
            if g - b < 1.3:
                c = "A8441E"  # cień powieki
            elif b - d < 1.1 and abs(a) < 7:
                c = "FFE27A"
            oko[x, y] = c
for (x, y), c in oko.items():
    o.pola["OkoP"][-x - 1, y, 0] = c  # przód −Z: patrzący widzi +X modelu po lewej, więc prawe oko (na ekranie) ma kącik zewnętrzny przy −X
    o.pola["OkoL"][x, y, 0] = c
obw = set(oko)
otocz(obw, "OkoL", [(4.2, POSW[1]), (6.2, POSW[2])])
for x in range(-11, 11):  # górna powieka: złoty brzeg i ciepły cień nad nim
    g, _ = powieki(max(-9.99, min(9.99, x + .5)))
    y = math.floor(g + .5)
    for j, c in ((0, "E8A650"), (1, "9C5444"), (2, POSW[0])):
        if (x, y + j) not in oko:
            o.pola["OkoL"][x, y + j, -1 if j < 2 else 0] = c
            if j < 2:
                o.pola["OkoL"][x, y + j, 0] = c
for (x, y, z), c in list(o.pola["OkoL"].items()):
    o.pola["OkoP"][-x - 1, y, z] = c
for x in range(-5, 5):
    for y in range(-6, 6):
        a, b = x + .5, y + .5
        r = (a / 5) ** 2 + (b / 6.1) ** 2
        if r <= 1:
            o.pola["Zrenica"][x, y, -1] = "8C5CF0" if (x, y) in ((1, -3), (-3, -1), (2, 1)) else "3A1E74" if r < .45 and b < 0 else "1A0A2E"
for x, y in ((0, 0), (1, 0), (0, 1), (1, 1), (0, 2), (1, 2), (-3, -4), (-2, -4)):
    o.pola["Blik"][x, y, -2] = "FFF8E4"
usm = {}
for x in range(-10, 10):
    a = abs(x + .5)
    y = 5.2 * (1 - (a / 10) ** 2.1) - 2.4
    for j in range(3 if a < 8.6 else 2):
        usm[x, math.floor(y) - j] = ("FFE88C", "FFC63C", "F5921E")[j]
for (x, y), c in usm.items():
    o.pola["Usmiech"][x, y, 0] = c
otocz(set(usm), "Usmiech", [(1.6, POSW[0]), (3.2, POSW[1]), (4.8, POSW[2])])

# PYSK: głowa kota z gwiazd (jedna kostka = dwie kostki oka), zero między oczami
p_ = Plaskie(1 / 10, wierzch=0, spod=0, brzeg=0)
p_.kosc("Pysk", "", (0, 0, 0), neon=True)
glowa = set()
for x in range(-20, 20):
    for y in range(-16, 21):
        a, b = abs(x + .5), y + .5
        if (a / 16.5) ** 2.6 + (abs(b + 1.5) / 11.5) ** 2.6 <= 1:
            glowa.add((x, y))
        u = (b - 5) / 13
        if 0 <= u <= 1 and abs(a - (9.6 + 2.6 * u)) < 5.6 * (1 - u) + .5:
            glowa.add((x, y))
for (x, y) in glowa:
    brz = any((x + i, y + j) not in glowa for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    a, b = abs(x + .5), y + .5
    u = (b - 6) / 9
    if brz:
        c = "FFC94A" if (x * 3 + y * 5) % 7 < 4 else "B47CF6" if (x + y) % 2 else "FFE9A8"
    elif 0 < u < 1 and abs(a - (9.8 + 2.4 * u)) < 3.2 * (1 - u):
        c = "4A2060"
    elif b > 5.5 and a < 6 and int(a) % 2 == 0 and b < 9.4 - .3 * a:
        c = "4A2A78"  # pręgi na czole
    else:
        q = los(x, y)
        c = "FFE9A8" if q > .985 else "6A48C8" if q > .96 else "1E1138" if b < -1.5 + 2 * math.sin(a * .4) else "170D2E"
    p_.pola["Pysk"][x, y, 0] = c
for x in range(-2, 2):
    p_.pola["Pysk"][x, -6, -1] = "FF9CB8"
for x in range(-1, 1):
    p_.pola["Pysk"][x, -7, -1] = "FF7FA4"
    p_.pola["Pysk"][x, -8, -1] = "FFC94A"
for s in (0, 1):
    for x, y in ((1, -9), (2, -9), (3, -8), (4, -8)):
        p_.pola["Pysk"][x if s else -x - 1, y, -1] = "FFC94A"
    for x in range(9, 13):
        p_.pola["Pysk"][x if s else -x - 1, -6 - x % 2, -1] = "C04A8C"
    for r, (y, sk) in enumerate(((-5, .12), (-8, -.12))):
        for x in range(15, 24):
            p_.pola["Pysk"][x if s else -x - 1, round(y + sk * (x - 14)), -1] = "FFE0A0" if x < 21 else "C08A5A"

# ================================================================ GALAKTYKA
g = Plaskie(1 / 24, wierzch=0, spod=0, brzeg=0)  # promień 1 = 24 kostki
g.kosc("Ramiona", "", (0, 0, 0), neon=True)
g.kosc("Rdzen", "", (0, 0, 0), neon=True)
PAS = [(4, "FFF0BC"), (6.5, "FFD25A"), (9, "FFA24A"), (12, "FF7FA8"), (15.5, "C85CF0"), (19.5, "7A4CF0"), (22.5, "4E7CFF"), (25, "8FE0FF")]
for x in range(-24, 24):
    for y in range(-24, 24):
        a, b = 2 * (x // 2) + 1, 2 * (y // 2) + 1
        if los(a, b, 7) > .55:  # część pól drobniejsza: brzegi ramion strzępią się
            a, b = x + .5, y + .5
        r, f = math.hypot(a, b), math.atan2(b, a)
        if r > 24.4 or r < 3:
            continue
        sp = math.cos(2 * f + 4.4 * math.log(r / 2.0))
        sp += .30 * (los(a, b) - .5) + (.9 if r < 5 else .35 if r < 7.5 else 0)
        i = next(i for i, (d, _) in enumerate(PAS) if r + 1.6 * (los(a, b, 3) - .5) < d or i == len(PAS) - 1)
        if sp > .52:
            c, z = PAS[i][1], -1
        elif sp > .10:
            c, z = PAS[min(i + 1, len(PAS) - 1)][1] if i < 5 else "4A34C8", 0
            c = ton(c, 1.6)
        elif sp > -.45 and r < 21 + 3 * los(a, b, 5):
            c, z = "38206E" if r > 10 else "6A2C5C", 0
        else:
            if r > 17 or los(a, b, 9) > .8:
                continue
            c, z = "1C1240", 0
        if los(x, y, 11) > .985:
            c = "FFFFFF"
        g.pola["Ramiona"][x, y, z] = c
        if z < 0:
            g.pola["Ramiona"][x, y, 0] = c
for x in range(-6, 6):
    for y in range(-6, 6):
        r = max(math.hypot(x + .5, y + .5), .74 * (abs(x + .5) + abs(y + .5)))
        for d, c, z in ((2.6, "FFF8DC", 4), (4.2, "FFE68A", 3), (5.8, "FFBE46", 2)):
            if r < d:
                g.pudlo("Rdzen", c, x, x + 1, y, y + 1, -z, 0)
                break

if __name__ == "__main__":
    for lista, n in (([m], "DaneLapyNieba"), ([o], "DaneOczuNieba"), ([p_], "DanePyskaNieba"), ([g], "DaneGalaktyki")):
        for x in lista:
            pl = os.path.join(CEL, n + ".luau")
            tr = x.model(n, plik=pl)
            s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/geneza.py (kostki)")
            open(pl, "w", encoding="utf-8", newline="\n").write(s)
            print(n, "trójkątów", tr, "znaków", len(s), {k: 2 * len(x.czworokaty(k)) for k, _, _ in x.kosci})
