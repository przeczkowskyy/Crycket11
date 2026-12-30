# -*- coding: utf-8 -*-
"""Saturn Slingshot z kostek: cztery planety z minami (rudy Mars z białą czapką, turkusowy Neptun, pasiasty Jowisz z kocim nosem zamiast plamy, złoty Saturn z kocimi uszami),
segment pierścienia (z takich samych segmentów Strzal.luau układa pierścień, gumę procy i hula-hop) i kępka murawy.
python -B modele/skille/planety.py  → zrodla/pojedynek/Ataki/planety/Dane{Marsa,Neptuna,Jowisza,Saturna,Obreczy,Zabawki}.luau
Planeta ma promień 1 i środek w zerze (skala w Strzal.luau = promień w studach), przód −Z. Miny leżą na twarzy jako osobne kości z tym samym zerem: Strzal.luau pokazuje naraz jedną.
Kości: <Planeta>, <Planeta>Spi, …Oczy, …Wysilek, …Radosc, a Saturn także …Zez i dwa uszy (staw u nasady)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "planety")
TUSZ, BIALY, ROZ1, JEZYK = "1A1440", "FFFFFF", "FF8E9C", "FF7C94"
SWIATLO = (.42, .80, -.43)  # patrzący na twarz widzi +X po lewej: światło z lewej u góry
RUDY = ["FFC09A", "FA9562", "E46C3E", "BE4C2C", "8E3434", "5E2644"]
CZAPA = ["FFFAF0", "FFF1E4", "F0DDDA", "CDB6CC", "A08CB4", "7864A0"]
TURKUS = ["C4FFF4", "80F0E2", "3FD6CE", "24ABBA", "1E7C9E", "20507E"]
MORZE = ["7FD8F0", "46B4E0", "2A8CCB", "2069AC", "204C88", "1E3468"]
KREMOWY = ["FFF8E2", "FFEBC4", "F8D29C", "DCA87A", "B07E70", "7E5A76"]
POMARA = ["FFDCA8", "FFC078", "F69C48", "D47434", "A2503A", "70384C"]
CEGLA = ["F8AC86", "EA8456", "CE623A", "A44632", "783240", "522444"]
ZLOTY = ["FFF6CE", "FFEAA0", "FFD762", "F3B240", "CC8A3C", "8E5C4A"]
BURSZ = ["FFE9A8", "FFD06A", "F9AE38", "DB8428", "AC6030", "784244"]
OKO = {"K": TUSZ, "W": BIALY, "R": ROZ1, "M": "7A1F36", "J": JEZYK, "B": "4A5FC8"}


def cien(n):  # przesunięcie tonu: −1 w świetle, +1 i +2 w cieniu
    s = sum(a * b for a, b in zip(n, SWIATLO))
    return -1 if s > .80 else 0 if s > .05 else 1 if s > -.48 else 2


class Planety(Woksele):
    def __init__(self):
        super().__init__(1, brzeg=0, wierzch=-.5, spod=.5)
        self.R = {}

    def planeta(self, n, R, barwa):  # barwa(x, y, z, n) → (rampa, ton)
        self.kosc(n)
        self.R[n] = R

        def f(x, y, z):
            r = math.sqrt(x * x + y * y + z * z)
            if r > R + .12:
                return None
            if r < R - 2.6:
                return "C08060"  # środek pełny: bez ścianek od wewnątrz
            k = (x / r, y / r, z / r)
            rampa_, t = barwa(x, y, z, k)
            return rampa_[max(0, min(5, t + cien(k)))]
        self.bryla(n, f, -R - 1, R + 1, -R - 1, R + 1, -R - 1, R + 1)

    def naklejka(self, n, k, cx, cy, wiersze, wypukla=1):  # cx, cy: środek rysunku tak, jak widzi go patrzący (w prawo i w górę, w kostkach)
        W, H = len(wiersze[0]), len(wiersze)
        px = {}
        for j, w in enumerate(wiersze):
            for i, zn in enumerate(w):
                if zn != ".":
                    x = -(int(round(cx - W / 2)) + i) - 1  # w prawo patrzącego to −X
                    px[x, int(round(cy + H / 2)) - 1 - j] = OKO[zn]
        przod = {}
        for (x, y, z) in self.pola[n]:
            if (x, y) in px:
                przod[x, y] = min(z, przod.get((x, y), 99))
        z0 = min(przod.values()) - wypukla
        for (x, y), kol in px.items():
            for z in range(z0, przod.get((x, y), z0 + 1)):
                self.pola[k][x, y, z] = kol

    def miny(self, n, rys):  # rys: { nazwa: [(cx, cy, wiersze, czy też w lustrze)] }
        for m, lista in rys.items():
            k = n + m
            self.kosc(k, n)
            for cx, cy, w, lus in lista:
                self.naklejka(n, k, cx, cy, w)
                if lus:
                    self.naklejka(n, k, -cx, cy, [q[::-1] for q in w])


m = Planety()


# ---------------------------------------------------------------- MARS: mały, rudy, z białą czapką i ciemniejszymi lądami
def mars(x, y, z, k):
    a, b_, c = (math.floor(q / 2) for q in (x, y, z))
    if y > 7 * .74 + (.8 if (a + c) % 3 == 0 else 0):
        return CZAPA, 1
    s = math.sin(a * 1.7 + c * 1.1 + 1.2) + math.sin(b_ * 1.9 - a * .9 + c * 1.6)
    return RUDY, 3 if s > 1.05 else 2


m.planeta("Mars", 7, mars)
# ---------------------------------------------------------------- NEPTUN: turkus, spokojne pasy, białe smużki i ciemny wir z boku


def neptun(x, y, z, k):
    a = math.atan2(x, -z)
    w = y + 1.1 * math.sin(2 * a + .8)
    if abs(w - 4.3) < .55 and math.sin(3 * a + 1) > -.1:
        return CZAPA, 1
    if abs(w + 4.6) < .55 and math.sin(2 * a - .4) > .1:
        return CZAPA, 2
    return (MORZE, 2) if -3.4 < w < -1.6 or w > 6.4 else (TURKUS, 1) if 1.4 < w < 3 else (TURKUS, 2)


m.planeta("Neptun", 8, neptun)
# ---------------------------------------------------------------- JOWISZ: szerokie pasy, na środku plama w kształcie kociego nosa
PASY = [(9, POMARA, 3), (7, KREMOWY, 2), (5, CEGLA, 2), (4, KREMOWY, 1), (1, POMARA, 2), (-1, KREMOWY, 1), (-4, CEGLA, 2), (-5, POMARA, 2), (-7, KREMOWY, 2), (-99, POMARA, 3)]


def jowisz(x, y, z, k):
    a = math.atan2(x, -z)
    w = y + (.9 if math.sin(5 * a + math.floor(y / 3)) > .55 else 0)  # brzegi pasów w zęby
    for od, r, t in PASY:
        if w >= od:
            return r, t


m.planeta("Jowisz", 10, jowisz)


def saturn(x, y, z, k):
    w = y
    if 6 <= w < 7 or -6 <= w < -4:
        return BURSZ, 2
    if 2 <= w < 3 or -9 <= w < -8:
        return KREMOWY, 1
    if w >= 9:
        return BURSZ, 2
    return ZLOTY, 2


m.planeta("Saturn", 11, saturn)
USZY = [(1, 8), (1, 8), (2, 8), (2, 8), (3, 8), (4, 8), (5, 8), (6, 7)]  # wiersze od nasady: od której do której kostki od osi (ucho szersze na zewnątrz)
for z, n in ((1, "P"), (-1, "L")):  # uszy: +X to lewa ręka patrzącego; staw u nasady
    k = "SaturnUcho" + n
    m.kosc(k, "Saturn", (0, 0, 0))
    for j, (a, d) in enumerate(USZY):
        for i in range(a, d + 1):
            for g in range(4 if j < 5 else 3):
                X = z * (i + 1.5)
                srodek = a < i < d and 1 < j < 6 and g == 0
                m.pola[k][math.floor(X), 7 + j, -2 + g] = "FF9DA6" if srodek else ZLOTY[1 if j > 5 else 2 if z > 0 else 3]

# ---------------------------------------------------------------- MINY
DUZE = [".KKK.", "KWWKK", "KWWKK", "KKKKK", "KKKWK", ".KKK."]
SREDNIE = [".KK.", "KWKK", "KWKK", "KKKK", ".KK."]
MALE = ["KWK", "KKK", "KKK", ".K."]
SPI5, SPI4, SPI3 = ["K...K", ".KKK."], ["K..K", ".KK."], ["K.K", ".K."]
HEJ5, HEJ4, HEJ3 = [".KKK.", "KK.KK", "K...K"], [".KK.", "K..K"], [".K.", "K.K"]
TRUD5, TRUD4, TRUD3 = ["KK...", "..KK.", "....K", "..KK.", "KK..."], ["KK..", "..KK", "KK.."], ["K..", ".KK", "K.."]
USM = ["K.K.K", ".K.K."]
SMIECH = ["KKKKKK", "KMMMMK", ".KJJK.", "..KK.."]
SMIECH_M = ["KKKK", "KJJK", ".KK."]
ZEBY = ["KKKKKK", "KWWWWK", "KKKKKK"]
ZEBY_M = ["KKKK", "KWWK", "KKKK"]
ZEZ = ["KKKKK", "K...K", "K.K.K", "K.KKK", "K....", ".KKKK"]
m.miny("Mars", {
    "Spi": [(-3, 0.5, SPI3, True), (0, -2.5, ["KK"], False)], "Oczy": [(-3, 0, MALE, True), (0, -3, ["K..K", ".KK."], False), (-5, -2, ["RR"], True)],
    "Wysilek": [(-3, .5, TRUD3, True), (0, -3.5, ZEBY_M, False)], "Radosc": [(-3, 0, HEJ3, True), (0, -3.5, SMIECH_M, False), (-5, -2, ["RR"], True)]})
m.miny("Neptun", {
    "Spi": [(-4, 1, SPI4, True), (0, -2.5, ["KK"], False)], "Oczy": [(-4, .5, SREDNIE, True), (0, -3, ["K..K", ".KK."], False), (-6, -2.5, ["RR"], True)],
    "Wysilek": [(-4, .5, TRUD4, True), (0, -3.5, ZEBY_M, False)], "Radosc": [(-4, 1, HEJ4, True), (0, -3.5, SMIECH_M, False), (-6, -2.5, ["RR"], True)]})
NOS = (0, -1, ["RRRRRR", "RRRRRR", ".RRRR.", "..RR.."], False)
m.miny("Jowisz", {
    "Spi": [(-4.5, 2, SPI5, True), NOS, (0, -4, [".K..K.", "K.KK.K"][::-1], False)], "Oczy": [(-4.5, 2, DUZE, True), NOS, (0, -4, ["K.KK.K", ".K..K."], False)],
    "Wysilek": [(-4.5, 2, TRUD5, True), NOS, (0, -4.5, ZEBY, False)], "Radosc": [(-4.5, 2, HEJ5, True), NOS, (0, -5, SMIECH, False)]})
NOS2 = (0, .5, ["RRRR", ".RR."], False)
m.miny("Saturn", {
    "Spi": [(-4.5, 3, SPI5, True), NOS2, (0, -1.5, ["K.KK.K", ".K..K."], False)], "Oczy": [(-4.5, 3, DUZE, True), NOS2, (0, -1.5, ["K.KK.K", ".K..K."], False)],
    "Wysilek": [(-4.5, 3, TRUD5, True), NOS2, (0, -2, ZEBY, False)], "Radosc": [(-4.5, 3, HEJ5, True), NOS2, (0, -2.5, SMIECH, False)],
    "Zez": [(-4.5, 3, ZEZ, True), NOS2, (0, -2, ["K..K..K", ".KK.KK."], False)]})

# ---------------------------------------------------------------- PIERŚCIEŃ: segment w pasy; długość 1 wzdłuż X, szerokość 1 wzdłuż Z (−Z na zewnątrz), środek w zerze
o = Woksele(.1, brzeg=0, wierzch=0, spod=1)
SZ = 12  # kostek szerokości
PASKI = ["FFF0B4", "FFD766", "FFD766", "FFC23C", "FFC23C", "E8932C", "2A2C78", "FFE9A2", "FFE9A2", "FFCB50", "F5A636", "5CEBDD"]  # od zewnątrz do środka
for typ in (1, 2):  # dwa na przemian: jaśniejszy i ciemniejszy, żeby było widać, że się kręci
    k = "Segment%d" % typ
    o.kosc(k)
    for i, kol in enumerate(PASKI):
        o.pudlo(k, kol if typ == 1 else ton(kol, .7), -5, 5, -1, 1, i - 6, i - 5)
_scianki = o.czworokaty
o.czworokaty = lambda k: [q for q in _scianki(k) if not (k.startswith("Segment") and q[1][0])]  # końce segmentów stykają się ze sobą, więc nigdy ich nie widać: 28 segmentów ma o 1000 trójkątów mniej
o.kosc("Brzeg", neon=True)  # świecący rant (jeden na segment, kładzie się na nim)
o.pudlo("Brzeg", "FFE08A", -5, 5, -1, 1, -7, -6)
# mały Saturn do łapy na planszy strzelca: jedna bryła (ciało, uszy, twarz, pierścień), kostka 1/5 promienia
zab = Woksele(1 / 5, brzeg=0, wierzch=-.5, spod=.5)
zab.kosc("Zabawka")


def zabawka(x, y, z):
    r = math.sqrt(x * x + y * y + z * z)
    if r <= 5.1:
        if r < 3.2:
            return ZLOTY[2]
        return (BURSZ if y > 3.9 or -3 < y < -2 else ZLOTY)[max(0, min(5, 2 + cien((x / r, y / r, z / r))))]
    if -2 < y < -1:
        ro = math.hypot(x, z)
        if 5.9 < ro <= 9.2:
            return "5CEBDD" if ro < 6.6 else "F5A636" if ro < 7.3 else "2A2C78" if ro < 7.9 else "FFD766" if ro < 8.6 else "FFF0B4"
    return None


zab.bryla("Zabawka", zabawka, -10, 10, -6, 6, -10, 10)
for z in (1, -1):
    for a, d_, y in ((1, 4, 4), (2, 4, 5), (3, 4, 6)):
        for i in range(a, d_ + 1):
            zab.pudlo("Zabawka", "FF9DA6" if i == 3 and y == 5 else ZLOTY[2], *((i, i + 1) if z > 0 else (-i - 1, -i)), y, y + 1, -1, 1)
zab.obraz("Zabawka", "przod", -3, 1, ["K....K", "K....K", "..RR.."], {"K": TUSZ, "R": ROZ1})

# kępka murawy, którą porywa grawitacja
o.kosc("Kepka")
o.bryla("Kepka", lambda x, y, z: ("5FC46A" if (math.floor(x) + math.floor(z)) % 2 else "49AC5E") if y > 1 and abs(x) + abs(z) < 5.5 else "8A5A48" if y <= 1 and abs(x) + abs(z) < 4.5 + y else None, -5, 5, -3, 3, -5, 5)


def main():
    # planety: osobna kostka dla każdej (1 / promień) i osobny plik (skrypt w Roblox może mieć najwyżej 199 999 znaków); spoiny co 2 kostki
    for pl, plikn in (("Mars", "DaneMarsa"), ("Neptun", "DaneNeptuna"), ("Jowisz", "DaneJowisza"), ("Saturn", "DaneSaturna")):
        plik = os.path.join(CEL, plikn + ".luau")
        barwy, siatki, opis = [], [], []
        kr = 1 / m.R[pl]
        for k, ro, _ in m.kosci:
            if pl not in (k, ro):
                continue
            st = (0, 0, 0)
            if "Ucho" in k:
                xs = [p[0] for p in m.pola[k]]
                st = ((min(xs) + max(xs) + 1) / 2 * kr, 8 * kr, 0)
            v, t = [], []
            for rogi, d, kol in m.czworokaty(k):
                if kol not in barwy:
                    barwy.append(kol)
                for q in rogi:
                    v += [int(round((q[j] * kr - st[j]) * 1000)) for j in range(3)]
                t.append(barwy.index(kol) + 1)
            siatki.append('\t\t{ kosc = "%s", neon = false, %sv = { %s }, q = { %s } },' % (k, "gladka = true, " if k != pl else "", ",".join(map(str, v)), ",".join(map(str, t))))
            opis.append((k, ro, st, 2 * len(t)))
        w = ["-- Wygenerowane przez modele/skille/planety.py (kostki). Trójkątów: %d. Nie poprawiaj ręcznie." % sum(q[3] for q in opis), "return {",
             "\tkrok = %.4g, -- z niego liczą się spoiny cegiełek: dwa razy większe niż zwykle (kostka ma %.4g)" % (2 * kr, kr),
             "\tbarwy = { %s }," % ", ".join('"%s"' % b_ for b_ in barwy), "\tkosci = {"]
        w += ['\t\t{ "%s", "%s", %.4f, %.4f, %.4f },' % (k, ro, *st) for k, ro, st, _ in opis] + ["\t},", "\tsiatki = {"] + siatki + ["\t},", "}", ""]
        open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(w))
        print(plikn, {q[0]: q[3] for q in opis}, "znaków", os.path.getsize(plik))
    p2 = os.path.join(CEL, "DaneObreczy.luau")
    o.model("DaneObreczy", plik=p2, gladkie=("Brzeg",))
    s = open(p2, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/planety.py (kostki)")
    open(p2, "w", encoding="utf-8", newline="\n").write(s)
    p3 = os.path.join(CEL, "DaneZabawki.luau")
    zab.model("DaneZabawki", plik=p3, gladkie=("Zabawka",))
    s = open(p3, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/planety.py (kostki)")
    open(p3, "w", encoding="utf-8", newline="\n").write(s)
    print("DaneZabawki", {k: 2 * len(zab.czworokaty(k)) for k, _, _ in zab.kosci})
    print("DaneObreczy", {k: 2 * len(o.czworokaty(k)) for k, _, _ in o.kosci})


if __name__ == "__main__":
    main()
