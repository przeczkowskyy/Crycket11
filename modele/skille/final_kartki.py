# -*- coding: utf-8 -*-
"""Świat mangi z Final Chapter: rysunki na papierze, narysowane tutaj piksel po pikselu (żaden nie jest z prawdziwej mangi).
python -B modele/skille/final_kartki.py [podglad.png]  → zrodla/pojedynek/Ataki/final/DaneKartek.luau
Każdy rysunek to siatka pól w kilku tonach: 1 papier, 2 i 3 szarości, 4 tusz. Sąsiednie pola jednego tonu łączą się w prostokąty, a tony leżą warstwami
(papier na spodzie, tusz na wierzchu), więc prostokąty jaśniejszych tonów mogą wchodzić pod ciemniejsze i jest ich mało.
Zapis: siedem znaków na prostokąt (x // 85, x % 85, y // 85, y % 85, szerokość, wysokość, ton), kod znaku 35 + liczba, bez ] i \\. Czyta to Kartki.luau.
  sciana: płótno za bramką, x −30…30, y 0…44 studów (pole 0,5), wneka: to samo w głębi za bramką, bok: ściana boczna, z od −5,5 w stronę strzelca,
  strzepy: te same ściany podarte na kawałki o ząbkowanym brzegu, kadry: cztery stojące kadry (pole 1/6) od razu rozdarte na dwie połowy, strona: odwrót kartki."""
import math, os, sys
from PIL import Image, ImageDraw
C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "final", "DaneKartek.luau")
P = .5


def los(i, k=0):
    x = math.sin(i * 127.1 + k * 311.7) * 43758.5453
    return x - math.floor(x)


class Plotno:
    """rysowanie jak ołówkiem: współrzędne w polach, y w górę"""
    def __init__(self, w, h, tlo=1):
        self.w, self.h = w, h
        self.im = Image.new("L", (w, h), tlo)
        self.d = ImageDraw.Draw(self.im)

    def pr(self, x0, y0, x1, y1, t):  # prostokąt od x0,y0 do x1,y1 (bez ostatniego)
        x0, y0, x1, y1 = (int(round(q)) for q in (x0, y0, x1, y1))
        if x1 > x0 and y1 > y0:
            self.d.rectangle((x0, self.h - y1, x1 - 1, self.h - y0 - 1), fill=t)

    def ramka(self, x0, y0, x1, y1, t=1, k=4, g=1):
        self.pr(x0, y0, x1, y1, k)
        self.pr(x0 + g, y0 + g, x1 - g, y1 - g, t)

    def wiel(self, p, t):
        self.d.polygon([(x - .5, self.h - y - .5) for x, y in p], fill=t)

    def kolo(self, x, y, r, t, ry=None):
        ry = ry or r
        for j in range(self.h):
            for i in range(self.w):
                if ((i + .5 - x) / r) ** 2 + ((self.h - j - .5 - y) / ry) ** 2 <= 1:
                    self.im.putpixel((i, j), t)

    def pole(self, x, y):
        return self.im.getpixel((x, self.h - 1 - y)) if 0 <= x < self.w and 0 <= y < self.h else 0

    def tab(self):
        return {(x, y): self.pole(x, y) for x in range(self.w) for y in range(self.h) if self.pole(x, y)}


def prostokaty(pole):
    """{(x, y): ton} → [(x, y, w, h, ton)]; ton może wchodzić pod późniejsze (ciemniejsze)"""
    out = []
    for ton in (1, 2, 3, 4):
        zost = {p for p, t in pole.items() if t == ton} if ton > 1 else set(pole)
        wolno = {p for p, t in pole.items() if t >= ton}
        while zost:
            s = min(zost, key=lambda q: (q[1], q[0]))
            naj = None
            for najpierw in (0, 1):  # rośnie najpierw wszerz albo najpierw wzwyż; bierzemy lepszy
                x0, x1, y1 = s[0], s[0] + 1, s[1] + 1
                if najpierw:
                    while (s[0], y1) in wolno:
                        y1 += 1
                while all((x1, y) in wolno for y in range(s[1], y1)):
                    x1 += 1
                while all((x, y1) in wolno for x in range(x0, x1)):
                    y1 += 1
                n = sum((x, y) in zost for x in range(x0, x1) for y in range(s[1], y1))
                if not naj or n > naj[0]:
                    naj = (n, x0, s[1], x1 - x0, y1 - s[1])
            _, x, y, w, h = naj
            for i in range(x, x + w):
                for j in range(y, y + h):
                    zost.discard((i, j))
            out.append((x, y, w, h, ton))
    return out


def zapis(pr):
    s = []
    for r in pr:
        x, y, w, h, t = r
        while w > 0:  # liczby mieszczą się w jednym znaku 0–89, dłuższe dzielimy
            a = min(w, 85)
            b, yy = h, y
            while b > 0:
                c = min(b, 85)
                for q in (x // 85, x % 85, yy // 85, yy % 85, a, c, t):
                    s.append(chr(126 if 35 + q == 92 else 125 if 35 + q == 93 else 35 + q))
                b -= c
                yy += c
            w -= a
            x += a
    return "".join(s)


# ------------------------------------------------------------ krajobraz
def drzewo(p, x, y, s):
    """drzewo z klocków: pień i korona z czterech pięter; prawy bok i spód w tuszu, na granicy cienia kreskowanie"""
    q = lambda v: max(1, round(v * s))
    p.ramka(x - q(1.6), y, x + q(1.6), y + q(8), 1)
    p.pr(x + q(.2), y + 1, x + q(1.6) - 1, y + q(8), 4)
    KOR = ((7, 5, 10), (9.5, 8, 14), (7, 13, 18), (3.6, 17, 21))
    for w, a, b in KOR:
        p.pr(x - q(w), y + q(a), x + q(w), y + q(b), 4)
    for w, a, b in KOR:
        p.pr(x - q(w) + 1, y + q(a) + 1, x + q(w) - 1, y + q(b) - 1, 1)
    p.pr(x - q(7) + 1, y + q(5) + 1, x + q(7) - 1, y + q(6.6), 4)  # spód
    for w, a, b in KOR[:3]:  # bok w cieniu: tusz przy krawędzi, dalej poziome kreski
        p.pr(x + q(w - 2.2), y + q(a), x + q(w), y + q(b), 4)
        for j in range(y + q(a) + 1, y + q(b) - 1, 3):
            p.pr(x + q(w - 4.4 - 1.6 * los(j, w)), j, x + q(w - 2.2), j + 1, 4)
    for i, (u, v) in enumerate(((-7.5, 11.6), (-4, 9.4), (-1, 12.4))):  # liście: krótkie schodki
        p.pr(x + q(u) if u > 0 else x - q(-u), y + q(v), (x - q(-u)) + q(1.8), y + q(v) + 1, 4)
        p.pr(x - q(-u) + q(1.8), y + q(v) - 2, x - q(-u) + q(1.8) + 1, y + q(v) + 1, 4)
    p.pr(x - q(5), y + q(15), x - q(2), y + q(15) + 1, 4)


def chmura(p, x, y, s):
    b = ((-9, 0, 9, 4), (-6, 3, 4, 7), (0, 3, 7, 6))
    for g, t in ((0, 4), (1, 1)):
        for x0, y0, x1, y1 in b:
            p.pr(x + x0 * s + g, y + y0 * s + g, x + x1 * s - g, y + y1 * s - g, t)
    p.pr(x - 9 * s + 1, y + 1, x + 9 * s - 1, y + 1 + s, 2)
    for i, (a, b_) in enumerate(((-8, 5), (-5, 8), (-7, 2))):  # kreski pod chmurą
        p.pr(x + a * s, y - 2 - 2 * i, x + b_ * s, y - 1 - 2 * i, 4)


def plot(p, x0, x1, y=0):
    for h in (2, 6):
        p.ramka(x0, y + h, x1, y + h + 3, 1)
    for x in range(x0 + 4, x1, 14):
        p.ramka(x, y, x + 4, y + 11, 1)
        p.pr(x + 2, y + 1, x + 3, y + 10, 3)


def krzaki(p, x0, x1, y, wys, ziarno, ton=1):
    x, i = x0, 0
    while x < x1:
        w = 6 + int(8 * los(i, ziarno))
        h = wys * (.55 + .6 * los(i, ziarno + 1))
        p.pr(x, y, min(x1, x + w), y + h, 4)
        p.pr(x + 1, y, min(x1, x + w - 1), y + h - 1, ton)
        x += w - 1
        i += 1


def krajobraz(w, h, drzewa, chmury, z=1):
    p = Plotno(w, h)
    krzaki(p, 0, w, 0, 27, z, 2)
    krzaki(p, 0, w, 0, 16, z + 5, 1)
    for x, s in sorted(drzewa, key=lambda q: q[1]):
        drzewo(p, x, 4, s)
    for x, y, s in chmury:
        chmura(p, x, y, s)
    plot(p, 0, w)
    p.pr(0, 0, w, 1, 4)
    return p


W, H = 120, 88
SCIANA = krajobraz(W, H, ((9, 1.7), (28, 1.15), (92, 1.2), (110, 1.8)), ((26, 60, 2), (98, 66, 2), (62, 74, 1)))
BOK = krajobraz(130, H, ((10, 1.3), (32, 2.0), (55, 1.2), (78, 1.8), (100, 1.3), (120, 1.9)), ((22, 62, 2), (66, 70, 2), (108, 60, 2)), 9)
WN0, WN1, WNH = 38, 82, 29  # wnęka za bramką: kolumny i wysokość otworu
wneka = Plotno(44, 40)
krzaki(wneka, 0, 44, 0, 20, 4, 3)
krzaki(wneka, 0, 44, 0, 11, 7, 1)
for i_ in range(12):
    wneka.pr(2 + 40 * los(i_, 3), 2 + i_ % 5, 5 + 40 * los(i_, 3), 3 + i_ % 5, 4)
wneka.pr(0, 0, 44, 1, 4)


# ------------------------------------------------------------ darcie: kawałki o ząbkowanym brzegu
def kawalki(tab, srodki, ziarno, skok=3):
    """{pole: ton} → lista kawałków; brzeg każdego (jedno pole) to czysty papier: tak wygląda rozdarta kartka"""
    kto = {}
    for x, y in tab:
        a, b_ = x // skok, y // skok
        dx, dy = 5 * (los(a * 7 + b_ * 131, ziarno) - .5), 5 * (los(a * 17 + b_ * 57, ziarno + 3) - .5)
        kto[x, y] = min(range(len(srodki)), key=lambda i: (x + dx - srodki[i][0]) ** 2 + (y + dy - srodki[i][1]) ** 2)
    out = []
    for i in range(len(srodki)):
        k = {p: t for p, t in tab.items() if kto[p] == i}
        for (x, y) in list(k):
            if any(kto.get((x + a, y + c), i) != i for a, c in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                k[x, y] = 1
        if k:
            out.append(k)
    return out


# ------------------------------------------------------------ cztery kadry: 60 × 72 pola po 1/6 studa
KW, KH = 60, 72


def promienie(p, cx, cy, n, r, ton, ziarno=0):
    """linie prędkości: ostre kliny od brzegu do środka"""
    for i in range(n):
        a = 2 * math.pi * (i + .5 * los(i, ziarno)) / n
        g = .035 + .06 * los(i, ziarno + 1)
        r0 = r * (.85 + .5 * los(i, ziarno + 2))
        p.wiel([(cx + math.cos(a) * r0, cy + math.sin(a) * r0), (cx + math.cos(a - g) * 90, cy + math.sin(a - g) * 90), (cx + math.cos(a + g) * 90, cy + math.sin(a + g) * 90)], ton)


def kadr(f):
    p = Plotno(KW, KH)
    f(p)
    q = Plotno(KW, KH)  # czarna krawędź, biały margines kartki, czarna kreska, rysunek
    q.pr(0, 0, KW, KH, 4)
    q.pr(1, 1, KW - 1, KH - 1, 1)
    q.pr(4, 4, KW - 4, KH - 4, 4)
    for x in range(6, KW - 6):
        for y in range(6, KH - 6):
            q.im.putpixel((x, KH - 1 - y), p.pole(x, y))
    return q


def krzyk(p):  # cały łeb kotka z rozwartą paszczą, za nim kliny
    promienie(p, 30, 34, 30, 27, 4, 1)
    for z in (-1, 1):  # uszy
        u = lambda x: 30 + z * x
        p.wiel([(u(20), 46), (u(19), 64), (u(6), 52)], 4), p.wiel([(u(18), 47), (u(17.5), 60), (u(8), 51)], 1), p.wiel([(u(16.5), 48), (u(16.2), 56), (u(10), 51)], 3)
    p.pr(10, 14, 50, 50, 4), p.pr(13, 11, 47, 53, 4)
    p.pr(12, 15, 48, 49, 1), p.pr(14, 13, 46, 51, 1)
    for x, h in ((22, 6), (28, 8), (34, 6)):  # pasy na czole
        p.pr(x, 51 - h, x + 4, 51, 4)
    for z in (-1, 1):
        c = 30 + z * 10.5
        p.pr(c - 5.5, 31, c + 5.5, 40, 4), p.pr(c - 4 - (z > 0), 36, c - 1 - (z > 0), 39, 1), p.pr(c + 2 - z, 32, c + 4 - z, 34, 2)
        p.wiel([(c + z * 8, 46), (c + z * 8, 42), (c - z * 7, 36), (c - z * 7, 40)], 4)
        for j in (28, 24):  # wąsy
            p.pr(min(30 + z * 14, 30 + z * 25), j, max(30 + z * 14, 30 + z * 24), j + 1, 4)
    p.pr(27, 30, 33, 33, 4)
    p.pr(18, 15, 42, 29, 4), p.pr(20, 13, 40, 30, 4)  # paszcza
    p.wiel([(20, 30), (26, 30), (23, 22)], 1), p.wiel([(34, 30), (40, 30), (37, 22)], 1)
    p.pr(23, 14, 37, 19, 3), p.pr(29, 14, 31, 18, 4)


def oczy(p):  # zbliżenie: dwoje oczu w pasie światła
    p.pr(0, 0, KW, KH, 4)
    p.wiel([(0, 20), (60, 13), (60, 55), (0, 62)], 1)
    for z in (-1, 1):
        c = 30 + z * 13
        p.pr(c - 8, 23, c + 8, 45, 4), p.pr(c - 6, 25, c + 6, 45, 1)
        p.pr(c - 4 - z, 25, c + 5 - z, 43, 4)
        p.pr(c - 3 - z, 36, c + 1 - z, 41, 1), p.pr(c + 1 - z, 27, c + 4 - z, 30, 3)
        p.wiel([(c + z * 13, 57), (c + z * 13, 48), (c - z * 10, 37), (c - z * 10, 46)], 4)
    p.wiel([(27, 24), (33, 24), (30, 20)], 4)
    for i in range(14):
        p.pr(4 * i + 2, 66 - 2 * (i % 3), 4 * i + 4, 72, 1), p.pr(4 * i + 1, 0, 4 * i + 3, 7 + 2 * (i % 3), 1)


def lapa(p):  # biała łapka na czarnym kole jak pieczęć (odwrotnie, czarna na białym, wyglądała z daleka jak czaszka)
    promienie(p, 30, 36, 30, 27, 4, 5)
    p.kolo(30, 36, 23.5, 4), p.kolo(30, 36, 22, 1), p.kolo(30, 36, 20.5, 4)
    p.kolo(30, 30, 10.5, 1, 7), p.pr(20, 23, 40, 29, 1), p.pr(22, 21.5, 38, 24, 1)
    p.pr(28, 21, 32, 23, 4)
    for x, y in ((15.5, 38.5), (24.2, 47), (35.8, 47), (44.5, 38.5)):
        p.kolo(x, y, 3.9, 1, 5.4)


def pilka(p):  # piłka i linie prędkości
    for i in range(17):
        y = 6 + 3.6 * i
        g = 1 + (i % 3 == 0)
        p.pr(0, y, 22 + 16 * los(i, 3), y + g, 4)
    p.kolo(34, 36, 19.5, 4), p.kolo(34, 36, 18, 1)
    r5 = [(math.cos(math.radians(90 + 72 * i)), math.sin(math.radians(90 + 72 * i))) for i in range(5)]
    p.wiel([(34 + 7.5 * c, 36 + 7.5 * s) for c, s in r5], 4)
    for c, s in r5:
        p.d.line([(34 + c * 6, KH - 36 - s * 6), (34 + c * 13, KH - 36 - s * 13)], fill=4, width=2)
        p.wiel([(34 + c * 18.5 + s * 6, 36 + s * 18.5 - c * 6), (34 + c * 18.5 - s * 6, 36 + s * 18.5 + c * 6), (34 + c * 12.5 - s * 3, 36 + s * 12.5 + c * 3), (34 + c * 12.5 + s * 3, 36 + s * 12.5 - c * 3)], 4)


KADRY = [kadr(f) for f in (krzyk, oczy, lapa, pilka)]


def polowy(p, nr):  # rozdarcie: zygzak od góry do dołu przez miejsce trafienia
    ciecie, x = [], KW / 2
    for j in range(KH // 4 + 1):
        x = KW / 2 + (1 if j % 2 else -1) * (2 + 6.5 * los(j, nr))
        ciecie.append(int(round(x)))
    a, b_ = {}, {}
    for (x, y), t in p.tab().items():
        c = ciecie[y // 4]
        if abs(x + .5 - c) < 1.3:
            t = 1
        (a if x < c else b_)[x, y] = t
    return a, b_


def strona():  # odwrót kartki z podłogi: 24 × 24 pól po 0,5: małe kadry, łapka i piłka
    p = Plotno(28, 28)
    for x0, y0, x1, y1 in ((2, 15, 13, 26), (15, 17, 26, 26), (2, 2, 11, 13), (13, 2, 26, 15)):
        p.ramka(x0, y0, x1, y1)
    p.pr(15, 17, 26, 21, 3)
    p.kolo(7.5, 20, 3, 4, 2.4)
    for x, y in ((4, 22), (6.5, 24), (9, 24), (11, 22)):
        p.pr(x - .5, y - 1, x + 1, y + 1, 4)
    p.kolo(19.5, 8.5, 4.6, 4), p.kolo(19.5, 8.5, 3.6, 1), p.pr(18, 7, 21, 10, 4)
    for i in range(4):
        p.pr(3, 3 + 2.5 * i, 6 + 3 * los(i, 2), 4 + 2.5 * i, 4)
    return p


def main():
    sc = {(x, y): t for (x, y), t in SCIANA.tab().items() if not (WN0 <= x < WN1 and y < WNH)}
    # środki kawałków: dwa wieńce wokół miejsca trafienia (60, 8)
    sr = [(60 + 30 * math.cos(math.radians(a)), 8 + 30 * math.sin(math.radians(a))) for a in (4, 40, 74, 106, 140, 176)]
    sr += [(60 + 57 * math.cos(math.radians(a)), 10 + 60 * math.sin(math.radians(a))) for a in (12, 38, 62, 88, 116, 142, 168)] + [(4, 80), (116, 80)]
    strz = [("sciana", k) for k in kawalki(sc, sr, 1)] + [("wneka", k) for k in kawalki(wneka.tab(), [(8, 12), (34, 10), (14, 32), (32, 30)], 2)]
    strz += [("bok", k) for k in kawalki(BOK.tab(), [(12, 20), (10, 66), (42, 22), (44, 68), (78, 20), (80, 66), (114, 40)], 3)]
    licz, w = 0, ["-- Wygenerowane przez modele/skille/final_kartki.py (opis zapisu jest tam). Nie poprawiaj ręcznie.", "return {"]

    def daj(pole):
        nonlocal licz
        r = prostokaty(pole)
        licz += len(r)
        return "[[%s]]" % zapis(r), len(r)
    for n, t in (("sciana", sc), ("wneka", wneka.tab()), ("bok", BOK.tab()), ("strona", strona().tab())):
        s, ile = daj(t)
        print(n, 2 * ile)
        w.append("\t%s = %s," % (n, s))
    w.append("\tstrzepy = {")
    ile_ = {}
    for n, k in strz:
        s, ile = daj(k)
        ile_[n] = ile_.get(n, 0) + 2 * ile
        x0, x1, y0, y1 = min(p[0] for p in k), max(p[0] for p in k) + 1, min(p[1] for p in k), max(p[1] for p in k) + 1
        w.append('\t\t{ "%s", %g, %g, %g, %s },' % (n, (x0 + x1) / 2, (y0 + y1) / 2, max(x1 - x0, y1 - y0) / 2, s))
    print("strzępy", ile_)
    w += ["\t},", "\tkadry = {"]
    for i, k in enumerate(KADRY):
        a, b_ = polowy(k, i + 1)
        sa, na = daj(a)
        sb, nb = daj(b_)
        print("kadr", i + 1, 2 * (na + nb))
        w.append("\t\t{ %s, %s }," % (sa, sb))
    w += ["\t},", "}", ""]
    s = "\n".join(w)
    open(CEL, "w", encoding="utf-8", newline="\n").write(s)
    print("prostokątów", licz, "znaków", len(s))
    if len(sys.argv) > 1:
        PAL = {0: (255, 0, 255), 1: (246, 242, 234), 2: (207, 202, 210), 3: (140, 135, 148), 4: (21, 18, 26)}
        A = Image.new("RGB", (1300, 1500), (90, 120, 200))

        def wklej(p, x, y, s):
            q = Image.new("RGB", (p.w, p.h))
            q.putdata([PAL[v] for v in p.im.getdata()])
            A.paste(q.resize((p.w * s, p.h * s), 0), (x, y))
        wklej(SCIANA, 0, 0, 5), wklej(BOK, 610, 0, 5), wklej(wneka, 0, 450, 5), wklej(strona(), 250, 450, 7)
        for i, k in enumerate(KADRY):
            wklej(k, i * 325, 670, 8)
        for i, (n, k) in enumerate(strz):
            for (x, y), t in k.items():
                c = PAL[t]
                if t == 1:
                    c = tuple(int(q * (.7 + .3 * los(i, 9))) for q in c)
                ox = {"sciana": 0, "bok": 610, "wneka": 480}[n]
                A.paste(c, (ox + x * 5, 1500 - y * 5 - 5, ox + x * 5 + 5, 1500 - y * 5)) if n != "wneka" else None
        A.save(sys.argv[1])


if __name__ == "__main__":
    main()
