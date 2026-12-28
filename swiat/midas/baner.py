# -*- coding: utf-8 -*-
"""Baner strzału premium MIDAS PAW (黄金の肉球). Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: czego dotknie złota łapa, zamienia się w złoto. Piłka leci w lewo, za nią trawa staje się złotymi klockami, nad boiskiem świeci wielka łapa z rubinowymi opuszkami, a kotek w koronie robi ten sam gest złotą rękawicą.
1. obrazki: płytki i buzia kotka; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: tło, poświata, złożenie i warstwy dla ruchomego banera w sklepie.
PYTHONUTF8=1 python -B swiat/midas/baner.py [obrazki] [blender] [zloz]   (bez słów: wszystko; font do znaków: zmienna C11_REGGAE albo robocze/film_anime/czcionki)
→ robocze/sklep2/midas/baner/ (pośrednie), swiat/midas/warstwy/*.png + warstwy.json (kadr 2048 × 578), assets/raw/Crycket11/mix36_baner_midas.png i assets/processed/Crycket11/C11BanerMixMidas.png
Miary wszędzie w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import json, os, subprocess, sys
import cv2, numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU); sys.path.insert(0, os.path.join(KOR, "swiat", "baner_motyl"))
import ksztalt as K  # noqa: E402
from baner import Plotno, rampa  # noqa: E402  (malowanie gładkich kształtów buzi, wspólne z banerem motyla)

hexy, gladko = K.hexy, K.gladko
WY = os.path.join(KOR, "robocze", "sklep2", "midas", "baner")
WAR = os.path.join(TU, "warstwy")
FONT = os.environ.get("C11_REGGAE", os.path.join(KOR, "robocze", "film_anime", "czcionki", "reggaeone", "ReggaeOne-Regular.ttf"))
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
SZ, WYS, SK = 1024, 289, 2
LX, LY, LU = 604, 163, 116                         # łapa: środek i ile pikseli ma jej jednostka
PX, PY, PR = 508, 74, 9.6                          # piłka: środek, promień w płytkach
NX = 25                                            # lewy brzeg napisów
ZL, RU = [np.array([hexy(b) for b in t]) for t in (K.ZLOTO, K.RUBIN)]
TRAWA = np.array([hexy(b) for b in ("D6F58A", "8FE05A", "3FBE50", "169652", "0C6A4C", "0A443E")])
CIEN = hexy(K.KRESKA)
rng = np.random.default_rng(11)
PLYTKI = {n: [] for n in ("Lapa", "Pilka", "Trawa", "Monety", "Napis", "Iskry", "Osobno")}


def plytka(gr, x, y, z, bok, obr, b, sw=0., wyp=1.):
    PLYTKI[gr].append((x, y, z, bok, obr, *np.clip(b, 0, 1), sw, wyp))


def lapa():
    T = 4.9; n = int(1.12 * LU / T)
    g = (np.arange(-n, n) + .5) * T / LU; X, Y = np.meshgrid(g, g[::-1])
    z, q = K.wysokosc(X, Y); j = .10 + .95 * K.ton(z, X, Y, g[1] - g[0], (-.40, .56, .73), .36); t = K.stopien(j, (1.0, .89, .69, .47, .29))
    for i in range(2 * n):
        for k in range(2 * n):
            x, y, d, o = LX + X[i, k] * LU, LY + Y[i, k] * LU, q["calosc"][i, k], q["opuszki"][i, k]
            if d >= .075:
                continue
            if d >= 0:
                plytka("Lapa", x, y, 4, T, 0, CIEN)
            elif o < 0:
                plytka("Lapa", x, y, 12 + 26 * z[i, k], T, 0, RU[t[i, k]] * (1 + rng.uniform(-.03, .03)), .34 if t[i, k] < 3 else .16)
            else:
                rowek = o < .034
                plytka("Lapa", x, y, 12 + 26 * z[i, k], T, 0, (ZL[5] if rowek else ZL[t[i, k]]) * (1 + rng.uniform(-.045, .045)), 0 if rowek else (.42, .34, .26, .16, .08, .02)[t[i, k]])


def pilka():
    """Piłka z klocków: lewa strona jest jeszcze zwykła, prawa już złota; granica to jasny, nierówny próg."""
    T = 4.9; R = PR; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])
    ob = lambda o, a: (lambda c, s: np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o]))(np.cos(np.radians(a)), np.sin(np.radians(a)))
    v0 = V[np.argmax(V[:, 2])]; V = V @ ob("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T
    V = V @ (ob("z", -14) @ ob("x", -8) @ ob("y", 24)).T
    L = np.array((-.45, .60, .66)); L /= np.linalg.norm(L)
    for i in range(-12, 12):
        prog = -.6 + 1.5 * np.sin(i * 1.9) * .5 + 1.2 * np.sin(i * .7 + 1) * .5 - .12 * i
        for j in range(-12, 12):
            x, y = j + .5, i + .5; d = np.hypot(x, y)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                szew = not czarne and abs(n @ np.cross(v, s1) / np.linalg.norm(np.cross(v, s1))) < .05
                q = np.clip(n @ L, 0, 1) * .85 + .15 * n[2]
                if x > prog + 1:  # złota strona: łaty z ciemnego bursztynu
                    s = min(5, int(K.stopien(np.array(q + .10), (.90, .74, .54, .34, .16))) + (2 if czarne else 1 if szew else 0)); b, sw = ZL[s], (.45, .40, .30, .16, .08, .03)[s]
                elif x > prog:
                    b, sw = hexy("FFFCE4"), .95
                else:
                    q = round(q * 6) / 6
                    b = rampa(np.array(q), [(0, "0B0A20"), (.6, "1A1B38"), (1, "3C4270")]) if czarne else rampa(np.array(q), [(0, "6F78B8"), (.35, "9FAADB"), (.62, "D5DEF6"), (.85, "FFFFFF"), (1, "FFFFFF")]) * (.86 if szew else 1)
                    sw = .04 if czarne else .20
                plytka("Pilka", PX + x * T, PY + y * T, 70 + 22 * n[2], T, 0, b, sw)
            elif d < R + 1.1:
                plytka("Pilka", PX + x * T, PY + y * T, 66, T, 0, CIEN)


def trawa():
    """Pas murawy z klocków: po lewej zielona (pod napisami ciemnieje), za piłką złota; grzbiet fali stoi tuż za piłką, a z niego lecą klocki."""
    T = 7.6
    for k in range(-1, 136):
        x = (k + .5) * T; zl = x > PX - 6
        fala = np.exp(-((x - PX - 62) / 40) ** 2) if zl else 0
        h = int(round(3 + (k * 7 % 5 in (1, 3)) + 7.0 * fala + (k * 5 % 11 == 0)))
        for i in range(h + 1):
            y = (i + .5) * T - 7
            if i == h:
                plytka("Trawa", x, y, 40, T, 0, CIEN); continue
            s = h - 1 - i
            if zl:
                glab = s / max(1, h - 1); s = int(np.floor(glab * (3.2 if fala > .12 else 5))) if fala > .12 else s + 1  # w grzbiecie fali barwa schodzi wolniej, bez brązu w środku
                s = min(3 if fala > .12 else 5, s + (k % 4 == 1 and s > 0)); b, sw = ZL[s] * (1 + rng.uniform(-.05, .05)), (.5, .34, .26, .16, .05, .02)[s]
            else:
                s = min(5, s + 1 - (k % 5 == 2 and s == 0)); b, sw = TRAWA[s] * (.34 + .66 * gladko(60, 450, x)) * (1 + rng.uniform(-.06, .06)), .05
            plytka("Trawa", x, y, 46 + 3 * (k % 2), T, 0, b, sw)


def moneta(x, y, bok, szer, obr=0., z=120, gr="Monety"):
    """szer: ile kolumn z 13 (13 na wprost, 9 i 5 bokiem); przy bocznej widać gruby rant po prawej."""
    kol = [min(12, int((c + .5) / szer * 13)) for c in range(szer)]; rant = {13: 1, 9: 2, 5: 3}[szer]
    m = np.array([[int(K.MONETA[i][c]) if K.MONETA[i][c] != "." else 0 for c in kol] for i in range(13)])
    p = np.zeros((15, szer + rant + 2), int)
    for r in range(rant, -1, -1):  # od tyłu: rant, na końcu przód
        w = np.where(m > 0, 4 if r else m, 0); q = p[1:14, 1 + r:1 + r + szer]; q[w > 0] = w[w > 0]
    obrys = nd.binary_dilation(p > 0, np.ones((3, 3))) & (p == 0)
    c_, s_ = np.cos(np.radians(obr)), np.sin(np.radians(obr))
    for i in range(p.shape[0]):
        for j in range(p.shape[1]):
            if not p[i, j] and not obrys[i, j]:
                continue
            u, v = (j - (p.shape[1] - 1) / 2) * bok, (7 - i) * bok
            if obrys[i, j]:
                b, sw, wys = CIEN, 0, 0
            else:
                jas = (i < 5) * 1 + (j < p.shape[1] / 2) * .5
                b, sw, wys = {1: (ZL[0] if jas >= 1.5 else ZL[1] if jas >= 1 else ZL[2] if i < 10 else ZL[3], .45, 3), 2: (ZL[2] if i < 8 else ZL[3], .32, 1.5), 3: (ZL[5] if i < 8 else hexy("8E3A10"), .04, 1), 4: (ZL[3] if i < 6 else ZL[4], .10, 1)}[p[i, j]]
            plytka(gr, x + c_ * u - s_ * v, y + s_ * u + c_ * v, z + wys, bok, obr, b, sw, 0)


MONETY = [(706, 246, 3.3, 13, -12), (494, 158, 2.7, 13, 14), (478, 236, 2.3, 9, -10), (716, 196, 2.4, 5, 8), (540, 262, 2.0, 5, -16), (668, 36, 3.4, 13, 10), (724, 62, 2.8, 9, -8), (612, 24, 2.6, 5, 12), (640, 276, 1.8, 9, 0)]


def monety():
    for m in MONETY:
        moneta(*m)
    for i, sz in enumerate((13, 9, 5)):  # osobne monety dla sklepu: na wprost, w pół obrotu, prawie bokiem
        moneta(140 + 200 * i, 144, 6, sz, 0, 120, "Osobno")


def iskry():
    """Luźne złote klocki: odrywają się od grzbietu fali i od piłki."""
    for _ in range(74):
        x = PX + rng.uniform(-6, 230) ** 1.0; y = 30 + abs(rng.normal(0, 60)); d = np.hypot(x - PX, y - PY)
        if d < 56 or x > 742 or y > 280 or (abs(x - LX) < 66 and abs(y - (LY - 34)) < 50):  # na rubinowej opuszce iskry wyglądałyby jak brud
            continue
        b = rng.choice([2.6, 3.4, 4.4, 5.4], p=[.35, .35, .2, .1])
        plytka("Iskry", x, y, 110, b, rng.choice([0, 0, 15, -20]), ZL[rng.choice([0, 1, 2, 3], p=[.25, .35, .3, .1])], .8, 0)
    for x, y, r in ((560, 285, 2), (722, 130, 3), (462, 118, 2), (690, 156, 2), (452, 262, 3), (530, 214, 2)):  # krzyżyki z pikseli
        for k in range(-r, r + 1):
            for a, b in ((k, 0), (0, k)):
                plytka("Iskry", x + a * 3.2, y + b * 3.2, 112, 3.2, 0, hexy("FFFCE4") if abs(k) < r else ZL[1], .95, 0)


# ------------------------------------------------------------------ napisy
LITERY = {
    "M": "###.....###/####...####/#####.#####/###########/###.###.###/###..#..###/###.....###/###.....###/###.....###/###.....###/###.....###",
    "I": "/".join(["###"] * 11),
    "D": "#######../########./###..####/###...###/###...###/###...###/###...###/###...###/###..####/########./#######..",
    "A": "..#####../.#######./####.####/###...###/###...###/#########/#########/###...###/###...###/###...###/###...###",
    "S": ".#######./#########/###...###/###....../########./#########/.########/......###/###...###/#########/.#######.",
    "P": "########./#########/###...###/###...###/###...###/#########/########./###....../###....../###....../###......",
    " ": "/".join(["...."] * 11)}
LITERY["W"] = "/".join(LITERY["M"].split("/")[::-1])


def znak(z):  # 24 × 24 z fontu Reggae One, ten sam sposób co znaki w narzedzia/mix/ui.py
    f = ImageFont.truetype(FONT, 25 * 8); im = Image.new("L", (24 * 8, 24 * 8)); d = ImageDraw.Draw(im); a = d.textbbox((0, 0), z, font=f)
    d.text(((192 - a[0] - a[2]) / 2, (192 - a[1] - a[3]) / 2), z, 255, font=f)
    return np.asarray(im, float).reshape(24, 8, 24, 8).mean((1, 3)) / 255 > .42


def napis(maski, x0, y1, T, tony, wyp, grub):
    """maski: litery (tablice bool tej samej wysokości); y1: góra; tony(i, u, ile): barwa wiersza; grub: ile płytek ma ciemny spód."""
    x = 0
    for m in maski:
        h, s = m.shape; p = np.pad(m, ((1, 1 + grub), (1, 1)))
        spod = p.copy()
        for _ in range(grub):
            spod |= np.roll(spod, 1, 0)
        ob = nd.binary_dilation(spod, np.ones((3, 3))) & ~p
        for i in range(p.shape[0]):
            for j in range(p.shape[1]):
                if p[i, j]:
                    gora, dol = not p[i - 1, j], not p[i + 1, j]
                    b, sw = tony(i - 1, h, gora, dol); z = 30
                elif ob[i, j]:
                    bok_ = spod[i, j]; b, sw, z = (hexy("8E1238") if bok_ else CIEN), .03 if bok_ else 0, 20 if bok_ else 14
                else:
                    continue
                plytka("Napis", x0 + (x + j - .5) * T, y1 - (i - .5) * T, z, T, 0, b, sw, wyp if p[i, j] else 0)
        x += s + 1
    return x


def napisy():
    def zloty(i, h, gora, dol):
        s = 0 if gora else 4 if dol else 1 if i < h * .34 else 2 if i < h * .68 else 3
        return ZL[s], (.55, .42, .34, .24, .12)[s]

    def kremowy(i, h, gora, dol):
        b = hexy("FFFFFF") if gora else hexy("FFC65A") if dol else hexy("FFFDF0") if i < h * .46 else hexy("FFF0BC") if i < h * .74 else hexy("FFDE84")
        return b, .42
    napis([znak(z) for z in "黄金の肉球"], NX, 247, 3.22, zloty, 0, 1)
    napis([np.array([[q == "#" for q in w] for w in LITERY[z].split("/")]) for z in "MIDAS PAW"], NX, 149, 4.88, kremowy, 1, 1)


# ------------------------------------------------------------------ buzia kotka: ten sam kotek co na innych banerach, zadziorny uśmiech i złoty odblask w oczach
CIEMNY = "24090F"


def buzia():
    p = Plotno(-75, 75, -64, 64)
    p.a[:] = rampa(np.clip((64 - p.Y) / 128, 0, 1), [(0, "F18A22"), (.45, "F8982E"), (1, "FDB04C")])
    for w in ([(-5, 70), (5, 70), (3.6, 48), (0, 33), (-3.6, 48)], [(-28, 70), (-17, 70), (-14.5, 52), (-15, 40), (-20, 50)], [(28, 70), (17, 70), (14.5, 52), (15, 40), (20, 50)],
              [(-80, 12), (-80, 4), (-66, 4), (-58, 7), (-66, 11)], [(80, 12), (80, 4), (66, 4), (58, 7), (66, 11)]):
        p.kladz(p.maska(w), "D2601A")
    pysk = [(-64, -28), (-52, -17), (-36, -16), (-20, -14), (-10, -4), (0, 1), (10, -4), (20, -14), (36, -16), (52, -17), (64, -28), (66, -50), (58, -74), (0, -80), (-58, -74), (-66, -50)]
    p.kladz(p.maska(pysk), rampa(np.clip((0 - p.Y) / 64, 0, 1), [(0, "FFEBC8"), (.6, "FFE0B2"), (1, "F4BE86")]))
    for s in (-1, 1):
        X = lambda x: s * x
        ob = p.elipsa(X(34), 3, 20.5, 21.5); p.kladz(ob, CIEMNY)
        bi = p.elipsa(X(34), 2.6, 17.8, 18.8); p.kladz(bi, rampa(np.clip((22 - p.Y) / 40, 0, 1), [(0, "C9B6D6"), (.35, "FFFAF4"), (1, "FFFFFF")]))
        te = p.elipsa(X(31.5), 2.5, 14.6, 17.6) * bi; p.kladz(te, rampa(np.clip((18 - p.Y) / 34, 0, 1), [(0, "17060F"), (.45, "4A1810"), (.75, "B8580E"), (1, "FFC030")]))
        p.kladz(p.elipsa(X(31.5), 3.5, 8.6, 11.8) * bi, "0B0308")
        p.kladz(p.elipsa(X(31.5) - 5.2, 9.5, 5.2, 5.8) * bi, "FFFFFF"); p.kladz(p.elipsa(X(31.5) + 5.6, -6.0, 2.9, 3.0) * bi, "FFFFFF")
        luk = p.elipsa(X(31.5), 2.5, 12.6, 15.4) * (1 - p.elipsa(X(31.5), 5.2, 12.4, 15.6)); p.kladz(luk * bi * .95, "FFE27C")  # złoty odblask łapy
        p.kladz(p.maska([(X(9), 11), (X(9.5), 18), (X(22), 25.5), (X(44), 36), (X(62), 42), (X(66), 39), (X(58), 31), (X(42), 23.5), (X(28), 17.5), (X(15), 11.5)]), CIEMNY)
    p.kladz(p.maska([(-9.6, -7.2), (0, -5.8), (9.6, -7.2), (5, -15.5), (0, -18.4), (-5, -15.5)]), CIEMNY)
    p.kladz(p.maska([(-7, -8.8), (0, -7.6), (7, -8.8), (3.4, -14), (0, -16), (-3.4, -14)]), "F77E98"); p.kladz(p.elipsa(-2.6, -9.8, 2.2, 1.1), "FFD0DA")
    # uśmiech wyżej po lewej (od strony piłki), z jednym kłem
    p.kladz(p.linia([(0, -17), (0, -26)], [2.6, 2.8]), CIEMNY)
    p.kladz(p.maska([(-31, -24), (-22, -27.5), (-10, -30), (0, -27.5), (9, -31), (19, -31.5), (17, -35.5), (6, -42.5), (-9, -45.5), (-22, -40), (-29, -31)]), CIEMNY)
    we = p.maska([(-26.5, -27.4), (-19, -30.4), (-9.6, -32.8), (0, -30.4), (8.6, -33.8), (14.5, -34), (5, -40), (-8.6, -42.6), (-19.4, -37.8)])
    p.kladz(we, rampa(np.clip((-26 - p.Y) / 18, 0, 1), [(0, "5A0A18"), (1, "B02440")])); p.kladz(p.elipsa(-6, -43, 10, 5) * we, "FF7F92")
    p.kladz(p.maska([(-23.5, -28), (-13.5, -31.8), (-19.5, -38.6)], False), "FFFFFF")
    p.kladz(p.linia([(-31, -24), (-35.5, -18.5)], [2.8, 1.2]), CIEMNY); p.kladz(p.linia([(18, -32.5), (24, -30)], [2.8, 1.2]), CIEMNY)
    p.zapisz("buzia"); os.replace(os.path.join(sys.modules["baner"].WY, "buzia.png"), os.path.join(WY, "buzia.png"))
    b = Plotno(0, 124, -64, 64)
    b.a[:] = rampa(np.clip((64 - b.Y) / 128, 0, 1), [(0, "F18A22"), (.45, "F8982E"), (1, "F9A33E")])
    for y in (30, 6, -18):
        b.kladz(b.maska([(130, y + 7), (130, y - 7), (90, y - 5), (56, y), (90, y + 5)]), "D2601A")
    b.zapisz("bok"); os.replace(os.path.join(sys.modules["baner"].WY, "bok.png"), os.path.join(WY, "bok.png"))


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    lapa(); pilka(); trawa(); monety(); iskry(); napisy(); buzia()
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


# ------------------------------------------------------------------ złożenie
def czytaj(n):
    a = cv2.imread(os.path.join(WY, n + ".png"), cv2.IMREAD_UNCHANGED).astype(np.float32)
    a /= 65535 if a.max() > 255 else 255
    return a[..., [2, 1, 0]], a[..., 3:4]


W_, H_ = SZ * SK, WYS * SK
X_, Y_ = np.meshgrid((np.arange(W_) + .5) / SK, WYS - (np.arange(H_) + .5) / SK)
roz = lambda a, s: cv2.GaussianBlur(a, (0, 0), s * SK)


def tlo(faza=0.):
    """Winna noc: schodkowe promienie od łapy (jak blask pieczęci), z lewej ciemno i spokojnie, bo stoją tam napisy. faza: o ile stopni obrócone promienie (co 30 wzór się powtarza)."""
    k = 8.3; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2
    d = np.hypot((x - LX) / 1.25, y - LY); kat = (np.degrees(np.arctan2(y - LY, x - LX)) + faza) % 360
    pr = ((kat + 7.5) // 15 % 2)
    a = rampa(np.clip(d / 420, 0, 1), [(0, "D8245A"), (.16, "AE184E"), (.38, "740F42"), (.62, "440A34"), (1, "280624")])
    b = rampa(np.clip(d / 420, 0, 1), [(0, "FF5C7E"), (.16, "E03464"), (.38, "A81C54"), (.62, "601042"), (1, "320A2A")])
    w = np.where(pr[..., None] > 0, b, a)
    w = w * (1 - .30 * gladko(470, 250, X_))[..., None]
    return w * (1 - .35 * gladko(900, 1024, X_))[..., None]


def lagodnie(a):  # jasne zbiegają do bieli bez ucinania
    return np.where(a > .86, .86 + (1 - np.exp(-(a - .86) / .14)) * .14, a)


def zapisz(p, a, al=None):
    a = (np.clip(a, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)
    if al is not None:
        a = np.dstack([a, (np.clip(al, 0, 1) * 255 + .5).astype(np.uint8)])
    cv2.imwrite(p, a, [cv2.IMWRITE_PNG_COMPRESSION, 9])


def zloz():
    os.makedirs(WAR, exist_ok=True)
    N = ("trawa", "lapa", "pilka", "monety", "iskry", "napis", "kot")
    C = {n: czytaj(n) for n in N}; S = {n: czytaj(n + "_swiatlo") for n in N if n != "kot"}
    zar = np.array((1., .74, .34), np.float32)  # poświata złota ciemnieje w bursztyn
    a = tlo(); czyste = a.copy()
    warstwy = {}
    for n in N:
        c, al = C[n]
        if n != "kot":
            s = S[n][0] * S[n][1]; sila = {"lapa": 1., "pilka": .9, "trawa": .7, "monety": .5, "iskry": 1.1, "napis": .32}[n]
            po = (roz(s, 5) * .35 + roz(s, 16) * .45 * zar + roz(s, 42) * .55 * zar * zar) * sila
        else:
            po = np.zeros_like(a)
        cien = {"kot": .55, "napis": .45, "pilka": .5, "monety": .25}.get(n, 0) * roz(al, 5 if n != "napis" else 4)[..., None]
        if n == "kot":
            z = sum(S[q][0] * S[q][1] for q in ("lapa", "pilka", "trawa"))
            c = c + (roz(z, 40) * .55 + roz(z, 14) * .25) * (.18 + c) * zar  # złote światło na kotku od strony łapy
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        a = a * (1 - al) + lagodnie(c + (roz(S[n][0] * S[n][1], 1.6) * .10 if n != "kot" else 0)) * al
        # ta sama warstwa sama: cień i poświata w przezroczystości (poświata jako jej własna barwa z kryciem równym jasności)
        ap = np.clip(po.max(-1, keepdims=True), 0, 1) * (1 - al); ac = cien * (1 - al) * (1 - ap)
        kr = al + ap + ac
        ba = (lagodnie(c) * al + po / np.maximum(po.max(-1, keepdims=True), 1e-4) * ap) / np.maximum(kr, 1e-4)
        warstwy[n] = (np.where(kr > .004, ba, 0), np.clip(kr, 0, 1))
    a = lagodnie(a); a = a + np.random.default_rng(1).normal(0, .005, (H_, W_, 1))
    zapisz(os.path.join(WY, "baner.png"), a)
    maly = cv2.resize((np.clip(a, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8), (SZ, WYS), interpolation=cv2.INTER_AREA)
    cv2.imwrite(os.path.join(WY, "baner_1024.png"), maly)
    # warstwy dla sklepu
    zapisz(os.path.join(WAR, "tlo.png"), czyste)
    opis = {"kadr": [W_, H_], "warstwy": [{"nazwa": "tlo", "plik": "tlo.png", "x": 0, "y": 0, "szer": W_, "wys": H_}]}
    for i in (2, 3):  # te same promienie obrócone o jedną i dwie trzecie wzoru: przenikanie tlo → tlo2 → tlo3 → tlo kręci nimi bez obracania obrazka
        zapisz(os.path.join(WAR, "tlo%d.png" % i), tlo(-10. * (i - 1)))
    for n in N:
        ba, kr = warstwy[n]; ys, xs = np.where(kr[..., 0] > .02); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        zapisz(os.path.join(WAR, n + ".png"), ba[y0:y1, x0:x1], kr[y0:y1, x0:x1])
        opis["warstwy"].append({"nazwa": n, "plik": n + ".png", "x": int(x0), "y": int(y0), "szer": int(x1 - x0), "wys": int(y1 - y0)})
    m = czytaj("monety_osobno"); lab, ile = nd.label(nd.binary_dilation(m[1][..., 0] > .05, iterations=4)); nr = 0
    for sl in sorted(nd.find_objects(lab), key=lambda q: q[1].start):
        nr += 1; zapisz(os.path.join(WAR, "moneta%d.png" % nr), m[0][sl], m[1][sl]); opis["warstwy"].append({"nazwa": "moneta%d" % nr, "plik": "moneta%d.png" % nr, "szer": sl[1].stop - sl[1].start, "wys": sl[0].stop - sl[0].start})
    json.dump(opis, open(os.path.join(WAR, "warstwy.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("złożone", a.shape, "warstw", len(opis["warstwy"]))


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = sys.argv[1:] or ["obrazki", "blender", "zloz"]
    if "obrazki" in co:
        obrazki()
    if "blender" in co:
        r = subprocess.run([BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY] + [x for x in co if x.startswith("tylko=")], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
    if "wydaj" in co:  # do gry: arkusz dla ui.py i gotowy baner 1024 × 289
        a = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
        a.save(os.path.join(KOR, "assets", "raw", "Crycket11", "mix36_baner_midas.png"))
        a.resize((SZ, WYS), Image.LANCZOS).save(os.path.join(KOR, "assets", "processed", "Crycket11", "C11BanerMixMidas.png")); print("wydane")
