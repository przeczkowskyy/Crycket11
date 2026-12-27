# -*- coding: utf-8 -*-
"""Strzelec Butterfly Effect: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój z banera (swiat/baner_motyl/scena.py):
szmaragdowa tunika ze złotym brzegiem, brosza, pas z klamrą magenta, naramienniki limonka i mięta, złote mankiety, diadem-motyl, czułki z różowymi perłami i peleryna z pary skrzydeł.
python -B modele/skille/skrzydla_kot.py  → zrodla/pojedynek/Ataki/skrzydla/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: skrzydła, czułki, miny)

DaneKota czyta także kotek na boisku (zrodla/wspolne/Postac.luau). On zna tylko kości ciała, a wszystko inne stawia w stawie głowy, dlatego:
  – kość Korona (diadem) leży dokładnie w stawie głowy;
  – siatki z `boisko = true` to nieruchoma peleryna i czułki dla kotka na boisku; w skillu Kot.luau je pomija i bierze ruchome z DaneStroju.
DaneStroju: każda siatka jest zapisana w tej samym miejscu co jej nieruchoma kopia (skrzydła względem stawu tułowia, reszta względem stawu głowy), więc na początku skilla nic nie przeskakuje.
  cz: nazwa części, kosc: przy czym stoi (skrzydła zapieczone w ułożeniu SPOCZ, które Kot.luau odwraca), os: { x, y, z } punkt obrotu (czułki, miny).
Skrzydło to ten sam kontur co u olbrzyma (baner.PRZOD i TYL) na kratce 22 kolumn, w barwach ROZOWE. Pióra P1/P2 to górne (nasada, koniec), P3/P4 dolne; L tak samo z lewej."""
import math, os, sys
import cv2, numpy as np
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402
import skrzydla as S  # noqa: E402
B = S.B
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "skrzydla")

SZM, SZM2, CSZM, GLEB = "1BAE82", "12906C", "0F7A5F", "0C5650"
ZLOTO, ZLOTO2, BLASK, LIMA, MIETA, MAG, MAG2, ROZ = "FFC93A", "E09422", "FFF0B0", "B4F64E", "B8F7D6", "FF3D8E", "C2247F", "FFD0E4"
TUSZ, MORDKA = "1B1625", "FFD9A6"
PRZEMALUJ = {"Koszulka": CSZM, "Koszulka rabek": ZLOTO, "Rekaw": SZM, "Spodenki": GLEB, "Nogawka": GLEB}
BEZ = {"Dekolt"}


# ------------------------------------------------------------------ strój: bryły w układzie modelu (+Z przód, +X lewa strona kotka)
def pioro(kosc, x0, y0, x1, y1, z, w, gr, c, w2=.05, gr2=.10):  # zwężający się liść od (x0, y0) do (x1, y1) w płaszczyźnie przodu
    dx, dy = x1 - x0, y1 - y0
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=((x0 + x1) / 2, (y0 + y1) / 2, z), r=(0, 0, math.degrees(math.atan2(-dx, dy))), s=(w, math.hypot(dx, dy), gr), c=c, m="zwykly", gora=(w2, gr2))


def krazek(kosc, p, dx, dy, gr, c, seg=8):  # tarcza przodem do patrzącego
    return dict(k="walec", n="Strój", kosc=kosc, p=p, r=(90, 0, 0), s=(dx, gr, dy), c=c, m="zwykly", seg=seg)


def platek(x, z, obr, sz, dl):  # płat spódnicy: szmaragdowy liść na złotym, czubkiem w dół; obr: w którą stronę patrzy (0 = przód)
    w, a = [], math.radians(obr)
    for i, (s, d, od, c) in enumerate(((sz + .07, dl + .07, 0, ZLOTO), (sz, dl, .035, SZM2))):
        w.append(dict(k="ostroslup", n="Strój", kosc="LowerTorso", p=(x + math.sin(a) * (od + .02), .985 - d / 2, z + math.cos(a) * (od + .02)), obr=(obr, 180 - 9), s=(s, d, .06), c=c, m="zwykly", gora=(.16, .05)))
    return w


def ubranie():
    w = []
    T = "UpperTorso"
    # wyłogi ze złotą lamówką, brosza pod szyją, dwa guziki
    for s in (1, -1):
        w.append(pioro(T, .40 * s, 1.88, .02 * s, 1.36, .552, .24, .05, SZM, .14, .05))
        w.append(pioro(T, .27 * s, 1.88, .00, 1.45, .580, .05, .04, ZLOTO, .05, .04))
    w += [krazek(T, (0, 1.50, .605), .27, .27, .06, ZLOTO), krazek(T, (0, 1.50, .640), .17, .17, .06, MAG), b(T, (.03, 1.53, .672), (.05, .05, .02), ROZ)]
    w += [krazek(T, (0, y, .560), .11, .11, .06, ZLOTO, 6) for y in (1.29, 1.17)]
    # klamra na złotym pasie (pas to rąbek koszulki)
    w += [b(T, (0, 1.03, .590), (.40, .24, .05), ZLOTO2, f=.02), b(T, (0, 1.03, .620), (.30, .16, .06), MAG, f=.04), b(T, (.06, 1.06, .652), (.09, .04, .02), ROZ)]
    # spódnica z płatków
    for x in (.36, -.36):
        w += platek(x, .50, 0, .56, .36) + platek(x, -.50, 180, .56, .36)
    for s in (1, -1):
        w += platek(.68 * s, 0, 90 * s, .66, .34)
        k = "Left" if s > 0 else "Right"
        # naramienniki jak trzy małe skrzydełka: szmaragd, limonka, mięta
        w.append(pioro(T, .56 * s, 1.62, 1.20 * s, 1.50, 0, .17, .62, SZM2, .05, .18))
        w.append(pioro(T, .56 * s, 1.71, 1.32 * s, 1.72, 0, .16, .56, LIMA, .05, .14))
        w.append(pioro(T, .56 * s, 1.79, 1.20 * s, 1.93, 0, .13, .48, MIETA, .05, .12))
        # rękaw, różowy pasek, złoty mankiet
        w += [b(k + "UpperArm", (.86 * s, 1.52, 0), (.53, .32, .53), SZM), b(k + "LowerArm", (.86 * s, 1.355, 0), (.51, .38, .51), SZM), b(k + "LowerArm", (.86 * s, 1.165, 0), (.55, .05, .55), MAG2), b(k + "LowerArm", (.86 * s, 1.095, 0), (.62, .11, .62), ZLOTO, f=.02)]
        w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.36, .20, .36), "F28A2E"))  # nadgarstek schowany w łapie: widać go dopiero, gdy ręka się wyciąga
        # złota obręcz nad kostką i dwa małe skrzydełka
        w.append(b(k + "LowerLeg", (.30 * s, .25, 0), (.48, .08, .48), ZLOTO, f=.02))
        w.append(dict(pioro(k + "LowerLeg", .52 * s, .25, .70 * s, .50, -.10, .13, .05, LIMA, .04, .03)))
        w.append(dict(pioro(k + "LowerLeg", .52 * s, .23, .74 * s, .32, -.10, .11, .05, MIETA, .03, .03)))
    return w


def diadem():
    w, H = [], "Korona"
    w.append(b(H, (0, 3.14, .775), (1.76, .085, .06), ZLOTO))
    for s in (1, -1):
        w.append(b(H, (.872 * s, 3.14, .29), (.05, .085, 1.03), ZLOTO))
        w.append(pioro(H, .05 * s, 3.16, .33 * s, 3.30, .835, .10, .05, LIMA, .26, .04))  # motyl: górne skrzydełka limonkowe, dolne szmaragdowe
        w.append(pioro(H, .05 * s, 3.12, .24 * s, 3.00, .830, .08, .05, SZM, .18, .04))
        w.append(b(H, (.25 * s, 3.25, .865), (.06, .06, .02), BLASK))
    w += [b(H, (0, 3.14, .855), (.16, .27, .06), ZLOTO2, f=.02), b(H, (0, 3.14, .885), (.11, .20, .06), MAG, f=.035), b(H, (.02, 3.19, .918), (.04, .05, .02), ROZ)]
    return w


def czulek(s, wsp=0):  # → { nasada, koniec }: dwa człony i perła
    A, C, D, E = (.10 * s, 3.33, .50), (.15 * s, 3.70, .57), (.24 * s, 3.92, .61), (.37 * s, 4.02, .63)
    k1 = [dict(k="belka", a=A, b=C, g=.060, c=ZLOTO)]
    k2 = [dict(k="belka", a=C, b=D, g=.055, c=ZLOTO), dict(k="belka", a=D, b=E, g=.050, c=ZLOTO2), dict(b("Korona", E, (.20, .20, .20), MAG, f=.06)), b("Korona", (E[0] - .03 * s, E[1] + .05, E[2] + .10), (.06, .06, .02), ROZ)]
    return (A, k1), (C, k2)


# ------------------------------------------------------------------ siatki w układzie gry (−Z przód, +X prawa strona kotka)
KOLORY = {}


class Siatka:
    def __init__(s):
        s.v, s.t = [], []

    def sciana(s, p, c, n):  # wielokąt wypukły, n: w którą stronę patrzy
        o = len(s.v)
        s.v += [tuple(round(q * 1000) for q in w) for w in p]
        a, e = [p[1][i] - p[0][i] for i in range(3)], [p[2][i] - p[0][i] for i in range(3)]
        m = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
        i = list(range(len(p)))
        if sum(m[k] * n[k] for k in range(3)) < 0:
            i.reverse()
        kol = KOLORY.setdefault(c, len(KOLORY) + 1)
        s.t += [(o + i[0] + 1, o + i[k] + 1, o + i[k + 1] + 1, kol) for k in range(1, len(i) - 1)]

    def bryla(s, c, staw):  # bryła modelu → siatka od stawu
        if c["k"] == "belka":
            a, d = np.array(c["a"]), np.array(c["b"]); y = d - a; L = np.linalg.norm(y); y = y / L
            x = np.cross(y, (0, 0, 1)); x /= np.linalg.norm(x); R = np.stack([x, y, np.cross(x, y)], 1); p = (a + d) / 2
            v, sc = bryla(dict(k="blok", s=(c["g"], L, c["g"])))
        else:
            v, sc = bryla(c); p = np.array(c["p"])
            if "obr" in c:  # najpierw czubkiem w dół i lekko na zewnątrz, potem obrót wokół pionu
                R = np.array(macierz_obrotu(0, c["obr"][0], 0)) @ np.array(macierz_obrotu(c["obr"][1], 0, 0))
            else:
                R = np.array(macierz_obrotu(*c["r"]))
        w = (np.array(v) @ R.T + p - np.array(staw)) * (-1, 1, -1); sr = w.mean(0)
        for f in sc:
            q = w[list(f)]; s.sciana([tuple(k) for k in q], PRZEMALUJ.get(c.get("n"), c["c"]), q.mean(0) - sr)

    def zapis(s):  # wspólne wierzchołki zapisane raz: skrypt w Roblox może mieć najwyżej 199 999 znaków (każdy trójkąt i tak dostaje w grze własne trzy)
        nr = {}
        t = [tuple(nr.setdefault(s.v[i - 1], len(nr) + 1) for i in q[:3]) + q[3:] for q in s.t]
        return "v = { %s }, t = { %s }" % (",".join("%d,%d,%d" % q for q in nr), ",".join("%d,%d,%d,%d" % q for q in t))


# ------------------------------------------------------------------ skrzydła
KOL = 22; KR = 250 / KOL * .0075  # bok kratki w jednostkach modelu
BARWY = {B.BRZEG: "3A0F52", B.KROPKA: "FFF4E0", B.OBWODKA: "FFD23F", B.ZYLA: "7A1A78", B.WAS: "FFD25E"}
GRUB, BOK = .05, "2A0A3E"
ZAWIAS = {"g": 10, "d": 9}  # kolumna, w której skrzydło się zgina
KOTW = {"g": (.05, .60, .665), "d": (.05, .56, .605)}  # od stawu tułowia; dolne bliżej pleców
SPOCZ = {"g": (40, 14, 34, 0, .90), "d": (34, 12, 18, 0, .90)}  # φ (do tyłu), zgięcie końca, opadanie, κ (odchylenie od pleców), skala


def maska(p, c, n=8):  # kratki o boku c wypełnione w ponad połowie
    k = B.kontur(p); x0, y0 = k.min(0); x1, y1 = k.max(0)
    i0, i1, j0, j1 = math.floor(x0 / c) - 1, math.ceil(x1 / c) + 1, math.floor(y0 / c) - 1, math.ceil(y1 / c) + 1
    m = np.zeros(((j1 - j0) * n, (i1 - i0) * n), np.uint8)
    q = np.stack([(k[:, 0] / c - i0) * n, (k[:, 1] / c - j0) * n], 1)
    cv2.fillPoly(m, [np.round(q * 16).astype(np.int32)], 1, 8, 4)
    return {(i0 + a, j0 + d) for a in range(i1 - i0) for d in range(j1 - j0) if m[d * n:d * n + n, a * n:a * n + n].mean() > .5}


def wzor():  # → { "g": { (kolumna, wiersz): barwa }, "d": … }
    c = 250 / KOL; w = {}
    U, D = maska(B.PRZOD, c), maska(B.TYL, c)
    U = {p for p in U if p[0] >= 0}; D = {p for p in D if p[0] >= 0} - U
    for nr, (m, zyly) in enumerate(((U, (6, 24, 44)), (D, (-20, -46)))):
        def sas(p):
            return [(p[0] + 1, p[1]), (p[0] - 1, p[1]), (p[0], p[1] + 1), (p[0], p[1] - 1)]

        def r(p):
            return math.hypot((p[0] + .5) * c, (p[1] + .5) * c - 2)
        brzeg = {p for p in m if any(q not in m for q in sas(p)) and (r(p) > 46 or p[0] == -1)}
        zl = {p for p in m - brzeg if r(p) > 120 and any(q in brzeg for q in sas(p))}
        krop = set()
        for p in sorted([p for p in brzeg if r(p) > 125], key=lambda p: math.atan2((p[1] + .5) * c - (60 if nr == 0 else -60), (p[0] + .5) * c - 120)):
            if all(max(abs(p[0] - q[0]), abs(p[1] - q[1])) >= 3 for q in krop):
                krop.add(p)
        x = w["g" if nr == 0 else "d"] = {}
        for p in m:
            a, d = (p[0] + .5) * c, (p[1] + .5) * c - 2; R = math.hypot(a, d); kat = math.degrees(math.atan2(d, a)) + (5 if nr == 0 else -5) * (R / 230) ** 2
            if p in krop: k = BARWY[B.KROPKA]
            elif p in brzeg: k = BARWY[B.BRZEG]
            elif p in zl: k = BARWY[B.OBWODKA]
            elif R > 58 and any(abs(math.radians(kat - z) * R) < c * .52 for z in zyly): k = BARWY[B.ZYLA if nr == 0 else B.WAS]
            else: k = S.pole(round(min(1, max(0, R / 232 - .05 * nr)) * 5) / 5, B.ROZOWE)
            x[p] = k
    return w


def prostokaty(kr):  # sąsiednie kratki tej samej barwy razem: (x0, y0, x1, y1, barwa)
    zost, w = dict(kr), []
    while zost:
        x, y = min(zost, key=lambda p: (p[1], p[0])); c = zost[x, y]; x1, y1 = x + 1, y + 1
        while zost.get((x1, y)) == c:
            x1 += 1
        while all(zost.get((i, y1)) == c for i in range(x, x1)):
            y1 += 1
        for i in range(x, x1):
            for j in range(y, y1):
                del zost[i, j]
        w.append((x, y, x1, y1, c))
    return w


def boki(kr, calosc):  # brzeg skrzydła: (x0, y0, x1, y1, kierunek)
    w = []
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        br = {p for p in kr if (p[0] + dx, p[1] + dy) not in calosc}
        while br:
            x, y = min(br); n = 0
            while (x + n * abs(dy), y + n * abs(dx)) in br:
                br.remove((x + n * abs(dy), y + n * abs(dx))); n += 1
            w.append((x + (dx > 0), y, x + (dx > 0), y + n, (dx, dy)) if dx else (x, y + (dy > 0), x + n, y + (dy > 0), (dx, dy)))
    return w


def obrot(os_, st):
    a = math.radians(st); c, s = math.cos(a), math.sin(a)
    return np.array({"x": ((1, 0, 0), (0, c, -s), (0, s, c)), "y": ((c, 0, s), (0, 1, 0), (-s, 0, c)), "z": ((c, -s, 0), (s, c, 0), (0, 0, 1))}[os_])


def ulozenie(z, ktore, koniec):  # to samo liczy Kot.luau (ulozenie): miejsce i obrót pióra względem stawu tułowia, w jednostkach modelu
    fi, fi2, ro, ka, sk = SPOCZ[ktore]; k = KOTW[ktore]
    p = np.array((z * k[0], k[1], k[2])); R = obrot("x", ka) @ obrot("y", -z * fi) @ obrot("z", -z * ro)
    if koniec:
        p = p + R @ np.array((z * ZAWIAS[ktore] * KR * sk, 0, 0)); R = R @ obrot("y", -z * fi2)
    return p, R, sk


def skrzydla():  # → [(nazwa, Siatka, miejsce, obrót)]
    w, W = [], wzor()
    for z, l in ((1, "P"), (-1, "L")):
        for nr, (kt, kon) in enumerate((("g", 0), ("g", 1), ("d", 0), ("d", 1))):
            h = ZAWIAS[kt]; kr = {p: c for p, c in W[kt].items() if (p[0] >= h) == bool(kon)}; p0, R, sk = ulozenie(z, kt, kon); s = Siatka(); ox = h if kon else 0

            def punkt(x, y, gl):
                return tuple(p0 + R @ (np.array((z * (x - ox) * KR, y * KR, gl)) * sk))

            def kier(*n):
                return R @ np.array((z * n[0], n[1], n[2]))
            for x0, y0, x1, y1, c in prostokaty(kr):
                for gl in (GRUB / 2, -GRUB / 2):
                    s.sciana([punkt(x0, y0, gl), punkt(x1, y0, gl), punkt(x1, y1, gl), punkt(x0, y1, gl)], c, kier(0, 0, gl))
            for x0, y0, x1, y1, n in boki(kr, W[kt]):
                s.sciana([punkt(x0, y0, GRUB / 2), punkt(x1, y1, GRUB / 2), punkt(x1, y1, -GRUB / 2), punkt(x0, y0, -GRUB / 2)], BOK, kier(n[0], n[1], 0))
            w.append(("Skrz%s%d" % (l, nr + 1), s, p0, R))
    return w


# ------------------------------------------------------------------ miny: leżą na twarzy, względem stawu głowy (0; 1,85; 0)
def elipsa(s, x, y, dx, dy, z, c, gr=0, seg=12):  # przód −Z; gr: głębokość boku
    p = [(x + math.cos(2 * math.pi * (i + .5) / seg) * dx / 2, y + math.sin(2 * math.pi * (i + .5) / seg) * dy / 2) for i in range(seg)]
    s.sciana([(a, d, -z) for a, d in p], c, (0, 0, -1))
    for i in range(seg if gr else 0):
        (a, d), (e, f) = p[i], p[(i + 1) % seg]
        s.sciana([(a, d, -z), (e, f, -z), (e, f, -z + gr), (a, d, -z + gr)], c, ((a + e) / 2 - x, (d + f) / 2 - y, 0))


def plytka(s, x, y, dx, dy, z, c, gr=0):
    s.sciana([(x + i * dx / 2, y + j * dy / 2, -z) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))], c, (0, 0, -1))
    for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if gr else ():
        k = [(x + (i or q) * dx / 2, y + (j or q) * dy / 2) for q in (-1, 1)]
        s.sciana([(*k[0], -z), (*k[1], -z), (*k[1], -z + gr), (*k[0], -z + gr)], c, (i, j, 0))


PYSK = ["KKKKKKKKKKK",
        "KWWMMMMMWWK",
        "KKWMMMMMWKK",
        ".KKMMMMMKK.",
        ".KKMRRRMKK.",
        "..KKRRRKK..",
        "...KKKKK..."]


def miny():  # → [(nazwa, Siatka, punkt obrotu)]
    w = []; oko = .87
    for z, l in ((1, "P"), (-1, "L")):
        x = .43 * z
        s = Siatka(); elipsa(s, x, oko, .425, .505, .826, TUSZ, .05); elipsa(s, x, oko, .355, .435, .838, "FFFFFF"); w.append(("Bialko" + l, s, (x, oko, -.82)))
        # źrenica to kopia oka z modelu: dwa blaski w tych samych miejscach
        s = Siatka(); elipsa(s, x, oko, .36, .44, .852, TUSZ, .02); plytka(s, x + .05, oko + .10, .11, .12, .862, "F4F1EA", .01); plytka(s, x - .06, oko - .10, .05, .06, .862, "F4F1EA", .01); w.append(("Zren" + l, s, (x, oko, -.85)))
        s = Siatka(); plytka(s, x, 1.19, .46, .09, .895, "6A2A0C", .06); w.append(("Brew" + l, s, (x, 1.19, -.87)))
    s, k = Siatka(), .062; n = len(PYSK[0]); g, d = .555, len(PYSK)  # rozdziawiony uśmiech z kłami
    kr = {(i, -j): {"K": TUSZ, "W": "FFFFFF", "M": "7A1F36", "R": "FF7C94"}[c] for j, r in enumerate(PYSK) for i, c in enumerate(r) if c != "."}
    for x0, y0, x1, y1, c in prostokaty(kr):
        plytka(s, ((x0 + x1) / 2 - n / 2) * k, g + ((y0 + y1) / 2 - 1) * k, (x1 - x0) * k, (y1 - y0) * k, .845, c)
    for x0, y0, x1, y1, m in boki(kr, kr):
        A, E = ((x0 - n / 2) * k, g + (y0 - 1) * k), ((x1 - n / 2) * k, g + (y1 - 1) * k)
        s.sciana([(*A, -.845), (*E, -.845), (*E, -.80), (*A, -.80)], TUSZ, (*m, 0))
    w.append(("Pysk", s, (0, g - d * k / 2, -.82)))
    s = Siatka(); plytka(s, 0, .455, .60, .24, .812, MORDKA); elipsa(s, 0, .44, .24, .25, .885, "E8A27C", .08, 8); elipsa(s, 0, .44, .13, .15, .892, "5A1830", 0, 8); w.append(("Dmuch", s, (0, .44, -.81)))
    s = Siatka(); plytka(s, 0, .455, .60, .24, .812, MORDKA); plytka(s, 0, .43, .15, .035, .825, TUSZ, .02)  # wstrzymany oddech: dwa balony policzków i zaciśnięte usta
    for z in (1, -1):
        s.bryla(dict(b("Korona", (-.47 * z, 2.28, .80), (.50, .44, .32), MORDKA, f=.13)), (0, 1.85, 0)); elipsa(s, .53 * z, .50, .22, .12, .964, "F08F8F", 0, 8)
    w.append(("Policzki", s, (0, .43, -.76)))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}; staw["Korona"] = staw["Head"]
    kosci = ['\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0] + 0, k["staw"][1], -k["staw"][2] + 0) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")]
    kosci.append('\t\t{ "Korona", "Head", %g, %g, %g },' % tuple(staw["Head"]))
    cialo = {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + ubranie() + diadem():
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])
    skrz, cz = skrzydla(), []
    for s, l in ((-1, "P"), (1, "L")):  # w modelu +X to lewa strona kotka
        for i, (os_, br) in enumerate(czulek(s)):
            g = Siatka()
            for c in br:
                g.bryla(c, staw["Head"])
            cz.append(("Czul%s%d" % (l, i + 1), g, (-os_[0], os_[1] - 1.85, -os_[2])))

    def zlacz(lista):
        w = Siatka()
        for s in lista:
            o = len(w.v); w.v += s.v; w.t += [(a + o, e + o, f + o, c) for a, e, f, c in s.t]
        return w
    stale = [("UpperTorso", zlacz([s for _, s, _, _ in skrz])), ("Korona", zlacz([s for _, s, _ in cz]))]
    lm = miny()
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/skrzydla_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    for k, s in stale:
        out.append('\t\t{ kosc = "%s", neon = false, boisko = true, %s },' % (k, s.zapis()))
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny. Skrzydła względem stawu tułowia, reszta względem stawu głowy; opis pól w generatorze.", "return {",
           "\tKR = %.5f, ZAWIAS = { g = %d, d = %d }, -- bok kratki skrzydła i kolumna zgięcia" % (KR, ZAWIAS["g"], ZAWIAS["d"]),
           "\tKOTW = { g = { %g, %g, %g }, d = { %g, %g, %g } }, -- zaczep na plecach" % (*KOTW["g"], *KOTW["d"]),
           "\tSPOCZ = { g = { %g, %g, %g, %g, %g }, d = { %g, %g, %g, %g, %g } }, -- ułożenie zapieczone w siatkach: do tyłu, zgięcie, opadanie, odchylenie, skala" % (*SPOCZ["g"], *SPOCZ["d"]), barwy, "\tsiatki = {"]
    for n, s, p, R in skrz:
        out.append('\t\t{ cz = "%s", kosc = "UpperTorso", neon = false, %s },' % (n, s.zapis()))
    for n, s, p in cz + lm:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, *p, s.zapis()))
    open(os.path.join(CEL, "DaneStroju.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")

    def ile(x):
        return sum(len(s.t) for s in x)
    print("ciało i ubranie: siatek %d, trójkątów %d" % (len(cialo), ile(cialo.values())))
    print("ruchome: skrzydła %d/%d, czułki %d/%d, miny %d/%d" % (len(skrz), ile(s for _, s, _, _ in skrz), len(cz), ile(s for _, s, _ in cz), len(lm), ile(s for _, s, _ in lm)))
    print("kotek w skillu bez min: %d siatek, %d trójkątów; na boisku %d siatek, %d trójkątów" % (len(cialo) + len(skrz) + len(cz), ile(cialo.values()) + ile(s for _, s, _, _ in skrz) + ile(s for _, s, _ in cz), len(cialo) + 2, ile(cialo.values()) + ile(s for _, s in stale)))
    print("barw", len(KOLORY), "znaków", *(os.path.getsize(os.path.join(CEL, n)) for n in ("DaneKota.luau", "DaneStroju.luau")))


if __name__ == "__main__":
    main()
