# -*- coding: utf-8 -*-
"""Warstwy ruchomych banerów sklepu (klient/Interfejs/RobuxBaner.luau). Piksel rysunku = 2 jednostki ekranu, tak jak kula i zwierzaki, które stoją na banerze; samo światło (promienie, łuna, snopy) ma piksel po 4.
kula: sala tronowa w chmurach; grupa: stadion pełen zwierzaków z szalikami. Warstwy midas robi swiat/midas/baner.py, do atlasu bierze je narzedzia/mix/ui_sklep2.py.
Każda warstwa to osobny obrazek, a ruch (obłoki, promienie, monety) liczy klient. Obłoki i trybuny łączą się lewym brzegiem z prawym."""
import math, os, random, sys
import numpy as np
from bryly import *  # noqa: F401,F403
import piksele, zrob as Z

SZ = 468  # szerokość całego banera w pikselach rysunku (936 jednostek)
W = {}    # nazwa → (szerokość, wysokość, funkcja() → (Bryly, ustawienia kamery), ustawienia piksele.rysunek)


def warstwa(n, w, h, kam=None, **pik):
    def d(f):
        W[n] = (w, h, f, kam or {}, pik)
        return f
    return d


# ================================================================ kula: sala tronowa w chmurach
def obloki(szer, bok, los, kepy, wys, gleb=5, skok=1):
    """pas obłoków z kostek, który łączy się sam ze sobą (obrót o szer pikseli)"""
    g, n = random.Random(los), szer // bok
    kule = []
    for i in range(kepy):
        x = (i + g.uniform(-.25, .25)) * n / kepy
        r = g.uniform(.55, 1.0) * wys
        kule.append((x, 0, g.uniform(-.5, .8), r * 1.55, r, r * 1.1))
        kule.append((x + r * 1.1, 0, g.uniform(-.3, 1), r * 1.0, r * .62, r * .8))
        kule.append((x - r * 1.2, 0, g.uniform(-.3, 1), r * .9, r * .52, r * .8))
    pola = set()
    for x in range(n):
        for y in range(0, int(wys) + 2):
            for z in range(-gleb, gleb + 1):
                for cx, cy, cz, a, b, c in kule:
                    dx = (x + .5 - cx + n / 2) % n - n / 2
                    if (dx / a) ** 2 + ((y + .5 - cy) / b) ** 2 + ((z + .5 - cz) / c) ** 2 <= 1:
                        pola.add((x, y, z))
                        break
    return pola, n


def pas_oblokow(szer, bok, los, kepy, wys, mat, dol):
    pola, n = obloki(szer, bok, los, kepy, wys)
    # po jednej kępie zapasu z obu stron: cień i styk na brzegu liczą się tak, jakby pas nie miał końca
    z = 6
    wszystko = pola | {(x - n, y, q) for x, y, q in pola if x >= n - z} | {(x + n, y, q) for x, y, q in pola if x < z}
    b = Bryly()
    if dol:
        wszystko |= {(x, -1, q) for x in range(-z, n + z) for q in range(-5, 5)}
    b.kostki(wszystko, bok, None, mat)
    return b


@warstwa("b_kula_obloki1", SZ, 22, dict(wys=16, srodek=(SZ / 2, 8, 0)), obrys=False, kontur=0, brzeg=.8)
def obloki1():
    return pas_oblokow(SZ, 4, 5, 7, 3.6, "chmura_d", False)


@warstwa("b_kula_obloki2", SZ, 20, dict(wys=20, srodek=(SZ / 2, 5, 0)), obrys=False, kontur=0, brzeg=1.0)
def obloki2():
    return pas_oblokow(SZ, 4, 11, 8, 3.3, "chmura_b", True)


@warstwa("b_kula_kolumna", 30, 70, dict(wys=8), obrys=True)
def kolumna():
    b = Bryly()
    b.pudlo("zloto", -12.5, 12.5, 0, 4, -12.5, 12.5)
    b.obrotowa(["zloto", "zloto", "marmur"], [(11.5, 4), (11.5, 6), (9.4, 8), (9.4, 8.5)], 16)
    for i in range(12):  # żłobkowany trzon
        a = 2 * math.pi * (i + .5) / 12
        b.walec("marmur", 2.6, 44, 6, T(7 * math.sin(a), 8, 7 * math.cos(a)), bez_dna=True)
    b.walec("marmur", 8, 44, 12, T(0, 8, 0))
    b.obrotowa(["zloto", "zloto", "zloto"], [(9.6, 51), (10.6, 52), (10.6, 54), (9, 55)], 16)
    b.obrotowa("zloto", [(8.6, 55), (12, 60)], 16)
    b.pudlo("zloto", -13, 13, 60, 65, -13, 13)
    for s in (-1, 1):
        b.obrotowa("zloto", [(0, -1.5), (3.4, -1.5), (3.4, 1.5), (0, 1.5)], 10, zloz(T(s * 10.6, 57.4, 11.4), Rx(90)))
    return b


@warstwa("b_kula_dal", SZ, 46, dict(wys=6, srodek=(SZ / 2, 21, 0)), obrys=False, kontur=0, brzeg=.6)
def dal():  # daleka kolumnada: łuki co 52 piksele
    b, k = Bryly(), 52
    for i in range(-1, SZ // k + 2):
        x = i * k
        b.pudlo("mgla", x - 5, x + 5, 0, 3, -5, 5)
        b.walec("mgla", 3.4, 24, 8, T(x, 3, 0))
        b.pudlo("mgla_z", x - 5, x + 5, 26, 29, -5, 5)
        luk = [(math.cos(a) * 21, math.sin(a) * 13) for a in np.linspace(0, math.pi, 9)]
        w = [(k / 2, 0), (k / 2, 17), (-k / 2, 17), (-k / 2, 0)] + luk[::-1]
        b.plyta("mgla", w, -3, 3, T(x + k / 2, 29))
        b.pudlo("mgla_z", x - k / 2, x + k / 2, 45, 48, -5, 5)
    return b


@warstwa("b_kula_podium", 132, 20, dict(wys=17), obrys=True, kontur=0, brzeg=.7)
def podium():
    b = Bryly()
    for r, y in ((64, 0), (54, 4.5), (44, 9)):
        c, sp = b.nowa(), S(1, 1, .42)
        b.walec("marmur", r, 4.5, 40, zloz(sp, T(0, y)), c)
        b.walec("znak_z", r + .5, 1.5, 40, zloz(sp, T(0, y + 2.6)), c, bez_dna=True)
        b.walec("marmur", r - 1.4, .3, 40, zloz(sp, T(0, y + 4.4)), c, bez_dna=True)
    c = b.nowa()
    for y, z0, z1 in ((13.7, -10, 19), (9.2, 19, 23), (4.7, 23, 27)):  # dywan po stopniach
        b.pudlo("dywan", -15, 15, y - 4.4, y + .4, z0, z1 + .6, None, c)
        for x in (-15, 13):
            b.pudlo("znak_z", x, x + 2, y - 4.4, y + .6, z0, z1 + .8, None, c)
    return b


def flaga(faza):
    """królewska chorągiew: granat, złoty brzeg, łapa; faza 0–1 fali"""
    b, w, h, n = Bryly(), 17, 34, 17
    c = b.nowa()
    z = lambda y, x=0: 3.4 * math.sin(2 * math.pi * (faza + y / 26 + x / 60)) * min(1, y / 12 + .1)
    b.pudlo("zloto", -w / 2 - 3, w / 2 + 3, 0, 2.6, -1.6, 1.6)
    for s in (-1, 1):
        b.kula("zloto", 2.5, 8, 5, T(s * (w / 2 + 4), 1.3))
    for i in range(n):
        y0, y1 = i * h / n, (i + 1) * h / n
        for x0, x1, m in ((-w / 2, -w / 2 + 2.2, "znak_z"), (-w / 2 + 2.2, w / 2 - 2.2, "tk_granat"), (w / 2 - 2.2, w / 2, "znak_z")):
            d = lambda x, y: -y - (0 if y < h - 7 else 0)
            b.sciana(m, [(x0, d(x0, y1), z(y1, x0)), (x1, d(x1, y1), z(y1, x1)), (x1, d(x1, y0), z(y0, x1)), (x0, d(x0, y0), z(y0, x0))], None, c)
    for x0, x1 in ((-w / 2, 0), (0, w / 2)):  # dwa ostre końce
        xm = (x0 + x1) / 2
        b.sciana("znak_z", [(x0, -h, z(h, x0)), (xm, -h - 6, z(h + 6, xm)), (x1, -h, z(h, x1))], None, c)
    for q in lapa(6.2):
        m = [(x, -h / 2 - 1 + y, z(h / 2 + 1 - y, x) + .5) for x, y in q]
        b.sciana("znak_z", m, None, 9300)
    return b


KLATEK_FLAGI = 8


@warstwa("b_kula_blask", 150, 64)
def blask():
    return None


# ================================================================ grupa: stadion pełen zwierzaków
KIBICE = {}


def model(n):
    """model zwierzaka gry; część tych funkcji na końcu zapisuje plik gry (m.zwierzak), a tutaj ma tylko oddać model"""
    if n not in KIBICE:
        import importlib
        import woksele
        for q in ("zwierzaki", "laka", "candy", "krol", "ocean", "wulkan", "kosmos", "lodowiec", "miasto", "olimp", "smocza", "klub"):
            m = importlib.import_module("kostki_" + q)
            if n in m.WSZYSTKIE:
                klasy, stare = [woksele.Woksele], {}
                for k in klasy:
                    klasy += [p for p in k.__subclasses__() if p not in klasy]
                    if "zwierzak" in k.__dict__:
                        stare[k] = k.__dict__["zwierzak"]
                        k.zwierzak = lambda self, *a, **r: self
                try:
                    KIBICE[n] = m.WSZYSTKIE[n]()
                finally:
                    for k, f in stare.items():
                        k.zwierzak = f
                break
        assert hasattr(KIBICE.get(n), "kosci"), n
    return KIBICE[n]


def szalik(b, M, sz, i):
    """szalik nad głową: łuk z pasów w barwach klubu, na końcach frędzle"""
    c, n = b.nowa(), 9
    for j in range(n):
        u = (j - (n - 1) / 2) / ((n - 1) / 2)
        x, y = u * sz / 2, (1 - u * u) * sz * .13
        b.pudlo("znak_z" if j % 2 else "tk_fiolet", -sz / n / 2 - .1, sz / n / 2 + .1, -3, 3, -1, 1, zloz(M, T(x, y), Rz(-u * 24)), c)
    for s in (-1, 1):
        b.pudlo("bialy_t", -.9, .9, -2.4, 2.4, -.8, .8, zloz(M, T(s * (sz / 2 + sz / n / 2 + 1.2), -1.4), Rz(-s * 30)), c)


def broda(m):  # najniższy i najwyższy punkt głowy w kostkach
    y = [q[1] for r in m.czworokaty("Glowa") for q in r[0]] if any(k == "Glowa" for k, _, _ in m.kosci) else [8, 22]
    return min(y), max(y)


def kibic(b, n, x, y, z, px, i, zszal):
    """px: ile pikseli ma kostka modelu; y: tu wypada broda (głowy całego rzędu stoją równo); zszal: 0 bez, 1 szalik na szyi, 2 szalik w górze"""
    m = model(n)
    kos = {k for k, _, _ in m.kosci}
    d, g = broda(m)
    y -= d * px
    poza = {}
    if zszal == 2:
        for k, s in (("NogaL1", -1), ("NogaP1", 1), ("RekaL", -1), ("RekaP", 1)):
            if k in kos:
                poza[k] = (-20, 0, s * 158)
    if "Glowa" in kos:
        poza["Glowa"] = (0, 0, (-1) ** i * 5)
    b.model(m, zloz(T(x, y, z), Ry((-1) ** (i // 2) * 9), S(px / m.krok)), poza)
    if zszal == 2:
        szalik(b, T(x, y + (g + 3.4) * px, z + 7 * px), 17 * px, i)
    elif zszal == 1:
        c = b.nowa()
        for j in range(8):
            b.pudlo("znak_z" if j % 2 else "tk_fiolet", (j - 4) * 1.9 * px, (j - 3) * 1.9 * px, (d - 2) * px, (d + .7) * px, 4 * px, 9.8 * px, T(x, y, z), c)


RZEDY = {  # nazwa: (wysokość, piksele na kostkę, odstęp, zwierzaki)
    "rzad1": (50, 2.2, 39, ("lis", "krolik", "panda", "kaczka", "smoczek", "mis", "wilk", "owca", "pingwin", "jelen", "chomik", "lewek")),
    "rzad2": (42, 1.75, 33.43, ("foka", "byk", "szop", "krolik", "ufoludek", "lis", "sowa", "mis", "mysz", "fenek", "panda", "salamandra", "kaczka", "mors")),
    "rzad3": (34, 1.4, 26, ("mis", "lis", "krolik", "owca", "foka", "wilk", "byk", "panda", "chomik", "szop", "fenek", "smoczek", "jelen", "krolik", "mors", "lis", "mysz", "lewek")),
}


def rzad(n, ktory):
    """co drugi zwierzak rzędu (ktory 0 albo 1), żeby sąsiedzi mogli podskakiwać na zmianę; 2: wszystkie"""
    wys, px, od, kto = RZEDY[n]
    b = Bryly()
    for i in range(-1, len(kto) + 1):
        if ktory == 2 or i % 2 == ktory:
            kibic(b, kto[i % len(kto)], (i + .5) * od, 0, 0, px, i, (2, 1, 0, 2, 1, 1)[i % 6] if n != "rzad3" else (2 if i % 5 == 0 else 1 if i % 2 else 0))
    return b


for _n, (_w, _px, _od, _) in RZEDY.items():
    for _k in ((0, 1) if _n != "rzad3" else (2,)):
        W["b_grupa_%s%s" % (_n, "ab "[_k].strip())] = (SZ, _w, (lambda n=_n, k=_k: rzad(n, k)), dict(wys=6, srodek=(SZ / 2, (_w / 2 - 5) / math.cos(math.radians(6)), 0)), dict(obrys=True, kontur=3))  # broda 5 pikseli nad dołem obrazka


@warstwa("b_grupa_trybuna", SZ, 64, dict(wys=14, srodek=(SZ / 2, 30, 0)), obrys=False, kontur=0, brzeg=.6)
def trybuna():
    b = Bryly()
    for r in range(4):
        y, z = 6 + r * 13, -r * 14
        b.pudlo("beton", -20, SZ + 20, y - 20, y, z - 14, z)
        for i in range(-1, SZ // 13 + 2):  # krzesełka
            b.pudlo("fiolet_c" if (i // 6) % 2 else "beton", i * 13 + 1.5, i * 13 + 11.5, y, y + 6.5, z - 9, z - 6)
    return b


@warstwa("b_grupa_bandy", SZ, 12, dict(wys=8, srodek=(SZ / 2, 5.6, 0)), obrys=False, kontur=0, brzeg=.8)
def bandy():
    b = Bryly()
    for i in range(-1, SZ // 39 + 1):
        x = i * 39
        m = "tk_fiolet" if i % 2 else "znak_z"
        b.pudlo(m, x, x + 39, 0, 11, -3, 0)
        b.pudlo("bialy_t", x, x + 39, 11, 12, -3, .4)
        for q in lapa(4.6):
            b.plyta("znak_z" if i % 2 else "tk_fiolet", q, 0, .5, T(x + 19.5, 5.2), tyl=False)
        for u in (7, 32):
            for w in (-2.6, 1):  # pasy szalika po bokach
                b.pudlo("znak_z" if i % 2 else "tk_fiolet", x + u + w - .9, x + u + w + .9, 1.6, 9.4, 0, .4)
    return b


@warstwa("b_grupa_reflektor", 40, 18, dict(wys=-8), obrys=True, kontur=0)
def reflektor():
    b = Bryly()
    b.pudlo("stal", -18.4, 18.4, 0, 15, -3, 2)
    for i in range(4):
        for j in range(2):
            b.pudlo("piorun", -16.8 + i * 8.6, -9.4 + i * 8.6, 1.2 + j * 6.8, 6.8 + j * 6.8, 2, 3, swieci=True)
    return b


def murawa(w, h):
    """trawa w dwóch pasach koszenia, biała linia i cień band u góry"""
    o = np.zeros((h, w, 4), np.uint8)
    j, c, l, d = (112, 200, 76), (92, 180, 66), (240, 250, 236), (62, 138, 56)
    yy, xx = np.mgrid[0:h, 0:w]
    sk = (xx - w / 2) * (1 + yy * .035)  # pasy rozchodzą się do przodu
    o[:] = (*c, 255)
    o[np.floor(sk / 30).astype(int) % 2 == 0] = (*j, 255)
    o[:2] = (*d, 255)
    o[5:7] = (*l, 255)
    g = random.Random(3)
    for _ in range(w // 9):
        x, y = g.randrange(1, w - 2), g.randrange(9, h - 1)
        o[y, x] = o[y - 1, x + 1] = (*d, 255)
    return o


def stozek(w, h, x0, x1, sz0, sz1):
    """snop światła w trzech schodkach: od lampy (góra) szeroki u dołu"""
    o = np.zeros((h, w, 4), np.uint8)
    yy, xx = np.mgrid[0:h, 0:w] + .5
    u = yy / h
    sr, po = x0 + (x1 - x0) * u, (sz0 + (sz1 - sz0) * u) / 2
    for r, a in ((1.0, 34), (.68, 58), (.36, 84)):
        o[np.abs(xx - sr) < po * r] = (255, 255, 255, a)
    return o


def cien(w):
    """ciemnienie od lewej pod napisy, schodkami: pasek o wysokości 4 pikseli, klient rozciąga go w pionie"""
    o = np.zeros((4, w, 4), np.uint8)
    o[..., :3] = (26, 12, 60)
    for x, a in ((0, 208), (.34, 202), (.38, 192), (.415, 182), (.445, 164), (.47, 146), (.493, 128), (.515, 110), (.535, 92), (.555, 74), (.575, 58), (.595, 42), (.615, 28), (.635, 14), (.655, 0)):
        o[:, int(x * w) // 2 * 2:, 3] = a
    return o


# ================================================================ rysowane wprost (światło)
def promienie(w, h, faza, sx, sy, ile=3, klin=24.0, zasieg=1.0):
    """jedna z trzech warstw promieni; klient przenika je po kolei, więc promienie płyną bez obracania obrazka"""
    o = np.zeros((h, w, 4), np.uint8)
    yy, xx = np.mgrid[0:h, 0:w] + .5
    dx, dy = xx - sx, yy - sy
    kat = (np.degrees(np.arctan2(dy, dx)) + 360 - faza * klin / ile) % klin
    od = np.hypot(dx / (w / 2), dy / (w / 2)) / zasieg
    m = kat < klin / ile
    for r, a in ((1.0, 34), (.78, 62), (.56, 96), (.36, 140)):
        o[m & (od < r)] = (255, 255, 255, a)
    return o


def poswiata(w, h, sy=None):  # schodkowa łuna: elipsy coraz jaśniejsze do środka
    o = np.zeros((h, w, 4), np.uint8)
    yy, xx = np.mgrid[0:h, 0:w] + .5
    od = np.hypot((xx - w / 2) / (w / 2), (yy - (sy or h / 2)) / (h * .62))
    for r, a in ((1.0, 40), (.82, 80), (.64, 124), (.46, 170), (.30, 214)):
        o[od < r] = (255, 255, 255, a)
    return o


def niebo(barwy, h):
    """pasy nieba jako słupek szeroki na 4 piksele; klient rozciąga go na całą szerokość"""
    o = np.zeros((h, 4, 4), np.uint8)
    y = 0
    for i, (k, c) in enumerate(barwy):
        y1 = h if i == len(barwy) - 1 else round(sum(q for _, q in barwy[:i + 1]) * h)
        o[y:y1] = (*(int(k[j:j + 2], 16) for j in (0, 2, 4)), 255)
        y = y1
    return o


NIEBO_KULA = [("3a1878", .20), ("4a1e90", .16), ("6028a8", .15), ("7c36bc", .13), ("a04acc", .12), ("cc66d0", .10), ("f08cc4", .08), ("ffb8b4", .06)]


NIEBO_GRUPA = [("1c1450", .14), ("2a1a6c", .14), ("40248c", .13), ("5c30a8", .12), ("8040bc", .11), ("b054c0", .10), ("e070b4", .09), ("ff9ca0", .08), ("ffc890", .09)]


def zrob(tylko=None, bez=False):
    n = [q for q in W if (not tylko or q in tylko) and W[q][2]() is not None]
    for q in n:
        w, h, f, kam, _ = W[q]
        k = dict(kam)
        b = f()
        if "srodek" not in k and "na_dole" not in k:
            k["na_dole"] = 1.0
        b.zapisz(os.path.join(Z.ROB, q + ".npz"), w, h, k=6, **k)
    kl = []
    if not tylko or "b_kula_flaga" in tylko:
        for i in range(KLATEK_FLAGI):
            m = "b_kula_flaga_%02d" % i
            flaga(i / KLATEK_FLAGI).zapisz(os.path.join(Z.ROB, m + ".npz"), 30, 46, wys=4, k=8, srodek=(0, -18.2, 0))
            kl.append(m)
    if not bez:
        Z.swiatlo(n + kl)
    for q in n:
        Z.zapisz(q, piksele.rysunek(os.path.join(Z.ROB, q + ".npz"), **W[q][4]))
    if kl:
        Z.zapisz("b_kula_flaga", np.concatenate([piksele.rysunek(os.path.join(Z.ROB, m + ".npz")) for m in kl], 1))
    if not tylko or "swiatlo" in tylko:
        Z.zapisz("b_grupa_niebo", niebo(NIEBO_GRUPA, 84))
        Z.zapisz("b_grupa_murawa", murawa(SZ, 16))
        Z.zapisz("b_grupa_snop1", stozek(70, 37, 10, 44, 17, 52))
        Z.zapisz("b_grupa_snop2", stozek(70, 37, 60, 26, 17, 52))
        Z.zapisz("b_cien", cien(SZ))
        for i in range(3):
            Z.zapisz("b_promien%d" % (i + 1), promienie(160, 40, i, 80, 18))
        Z.zapisz("b_kula_blask", poswiata(86, 32))
        Z.zapisz("b_kula_niebo", niebo(NIEBO_KULA, 64))
