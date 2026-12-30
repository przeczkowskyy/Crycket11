# -*- coding: utf-8 -*-
"""Ikona strzału SATURN SLINGSHOT z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: złoty Saturn z kocimi uszami i buzią, przepasany szerokim pierścieniem, który wystaje poza ramę; za nim granatowe niebo z gwiazdami. Układ arkusza, klocki i światło te same co w swiat/midas/ikona.py.
PYTHONUTF8=1 python -B swiat/planety/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (…/grafika/ikona/plasko.png)
→ robocze/strzaly3/planety/grafika/ikona_planety.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini). Blender tylko z zamkiem."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "swiat", "midas"))
import ikona as M  # noqa: E402

GRAF = os.path.join(KOR, "robocze", "strzaly3", "planety", "grafika")
M.ROB = os.path.join(GRAF, "ikona")
M.ARK = os.path.join(GRAF, "ikona_planety.png")
hexy, puste, naloz, zlozenie = M.hexy, M.puste, M.naloz, M.zlozenie
# znak: (barwa, wysokość klocka, świecenie, gładki); barwy z modele/skille/planety.py
M.B = {
    "0": ("FFF6CE", 3.0, .20, 0), "1": ("FFE28A", 2.8, .14, 0), "2": ("FFC94C", 2.6, .10, 0), "3": ("F5A838", 2.4, .05, 0), "4": ("D07E30", 2.2, 0, 0), "5": ("8E5240", 2.0, 0, 0),  # Saturn
    "n": ("FF8E9C", 3.0, .10, 1), "e": ("1A1440", 3.0, 0, 1), "h": ("FFFFFF", 3.4, .5, 1), "r": ("FF9AA6", 2.8, .08, 1),  # uszy i nos, oczy, blask, policzki
    "A": ("FFF6D2", 3.9, .45, 1), "B": ("FFD24A", 3.8, .32, 1), "C": ("F29A2C", 3.7, .18, 1), "D": ("2A2C78", 3.6, 0, 1), "E": ("4CE6DA", 3.8, .45, 1),  # pierścień: od zewnątrz do środka
    "a": ("D9A04A", 1.9, .06, 1), "b": ("B0722E", 1.9, .04, 1), "c": ("8A5030", 1.9, 0, 1), "d": ("1C1E58", 1.8, 0, 1), "f": ("2A9AA8", 1.9, .08, 1),  # ten sam pierścień za planetą
    "m": ("FFB48E", 2.8, .10, 0), "M": ("EE7440", 2.6, .05, 0), "o": ("B04A30", 2.4, 0, 0), "t": ("B8F6F2", 2.8, .10, 0), "T": ("46B8DC", 2.6, .05, 0), "u": ("24789E", 2.4, 0, 0),  # Mars i Neptun
    "G": ("FFE08A", 2.4, .35, 1), "g": ("E8A83A", 2.2, .20, 1), "N": ("3A54C0", 2.2, 0, 0), "P": ("24368E", 2.1, 0, 0), "R": ("182260", 1.9, 0, 0),  # rama
    "*": ("FFF4CE", 2.0, .80, 1), "+": ("4CE6DA", 1.8, .60, 1),
    "w": ("FFFFFF", 4.2, .15, 1), "v": ("C9D2F2", 4.1, 0, 1), "z": ("97A2D4", 4.0, 0, 1), "x": ("231C40", 4.2, 0, 1),
    "k": ("0A0E34", .8, 0, 0)}
BUZIA = [  # 13 × 7: oczy z blaskiem, różowy nos, koci uśmiech
    "ehe.......ehe",
    "hhe.......hhe",
    "eee..nnn..eee",
    "eee...n...eee",
    "eee.......eee",
    "rr.e..e..e.rr",
    "....ee.ee...."]


def saturn(h, s, cx, cy, r, pr, sr, kat, uszy, buzia, by, ps=0., pl=.44):
    """Kula w pasy z uszami; pierścień: promień zewnętrzny pr i wewnętrzny sr (w promieniach planety), spłaszczenie pl, obrót kat, ps: o ile promieni niżej od środka."""
    a = puste(h, s); y, x = np.mgrid[:h, :s] + 0.
    c, q = np.cos(np.radians(kat)), np.sin(np.radians(kat)); dx, dy = (x - cx) / r, (y - cy) / r
    u, v = dx * c - dy * q, dx * q + dy * c - ps
    ro = np.hypot(u, v / pl); kula = np.hypot(dx, dy) <= 1.02; jest = (ro <= pr) & (ro >= sr); przod = v > 0
    w = (pr - ro) / (pr - sr)
    pas = np.searchsorted((.20, .52, .66, .82), w)
    # uszy: trójkąty za kulą
    for z in (-1, 1):
        for i in range(uszy):
            for k in range(-(i * 2 // 3) - 1, i // 2 + 1):
                X, Y = int(round(cx + z * (.66 * r) + z * -k * 1.)), int(round(cy - .60 * r - uszy + i))
                if 0 <= X < s and 0 <= Y < h:
                    a[Y, X] = "n" if i > uszy * .38 and -(i * 2 // 3) + 1 <= k < i // 2 - 1 else "2" if z < 0 else "3"
    z3 = np.sqrt(np.clip(1 - dx * dx - dy * dy, 0, 1)); j = np.clip(-.42 * dx - .62 * dy + .66 * z3, 0, 1)
    ton = np.searchsorted((.18, .36, .58, .84), j); pasy = np.isin(np.floor((dy * c + dx * q * .6 + 1) * 5.4).astype(int), (2, 6, 8))
    ton = np.clip(4 - ton + pasy, 0, 5)
    tyl = np.array([list("abcdf")[i] for i in range(5)]); prz = np.array(list("ABCDE"))
    obr = puste(h, s); tylny = jest & ~przod; przedni = jest & przod
    a[tylny & (a == " ")] = tyl[pas[tylny & (a == " ")]]
    pelne = a != " "
    a[kula] = np.array(list("012345"))[ton[kula]]; pelne |= kula
    if buzia:
        for i, l in enumerate(buzia):
            for k, z in enumerate(l):
                if z != ".":
                    a[by + i, int(round(cx)) - len(l) // 2 + k] = z
    # ciemna szpara nad pierścieniem, żeby odcinał się od kuli
    nad = np.zeros_like(kula); nad[:-1] = przedni[1:]; a[nad & ~przedni & kula] = "5"
    a[przedni] = prz[pas[przedni]]; pelne |= przedni
    g = pelne.copy()
    for d in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        w_ = np.zeros_like(g); yy, xx = np.where(pelne); yy, xx = yy + d[0], xx + d[1]; o = (yy >= 0) & (yy < h) & (xx >= 0) & (xx < s); w_[yy[o], xx[o]] = True; g |= w_
    a[g & ~pelne] = "k"
    return a


def planetka(r, tony, nr):
    """Mała planeta z zamkniętymi oczami."""
    n = 2 * r + 1; a = np.full((n, n), "."); y, x = np.mgrid[:n, :n] - r + 0.
    d = np.hypot(x, y) <= r + .3; j = -.5 * x - .7 * y
    a[d] = np.array(list(tony))[np.searchsorted((-.45 * r, .42 * r), -j[d])]
    for k in (-2, -1, 1, 2):
        a[r, r + k + (1 if k > 0 else -1) * (r > 3)] = "e"
    return a


def niebo(h, s, cx, cy, ile, faza, gest):  # granatowe promienie, turkusowa łuna przy planecie
    b, w, sw = M.promienie(h, s, cx, cy, ile, faza, gest)
    y, x = np.mgrid[:h, :s] + 0.
    m = np.hypot(x - cx, (y - cy) * 1.05) / max(cx, cy) * gest
    st = lambda q: np.array([hexy(z) for z in q])[np.searchsorted((.50, .74, 1.0, 1.25), m)]
    c, d = st(("2A86C8", "1F5EAE", "183F8C", "122A6C", "0D1A50")), st(("56C4E4", "3488D0", "245CB2", "1A3C8E", "12265F"))
    return np.where((w > .5)[..., None], d, c), w, np.where(w > .5, .16, .05)


def gwiazdy(a, lista):
    for x, y, z in lista:
        if z == "X":  # krzyżyk
            for i, k in ((0, 0), (0, 1), (1, 0), (0, -1), (-1, 0)):
                if 0 <= y + i < a.shape[0] and 0 <= x + k < a.shape[1] and a[y + i, x + k] == " ":
                    a[y + i, x + k] = "*"
        elif a[y, x] == " ":
            a[y, x] = z


def ramka(a):  # rama jak orbita: złoty tor na granacie, w rogach i w połowie boków przerwy z turkusem
    def z(i):
        return "+" if i in (9, 22) else "G"
    for i in range(3, 29):
        a[2, i], a[3, i], a[28, i], a[29, i] = z(i), "N" if i % 2 else "P", "P" if i % 2 else "N", "g" if z(i) == "G" else "+"
    for i in range(4, 28):
        a[i, 1], a[i, 2], a[i, 29], a[i, 30] = z(i), "N" if i % 2 else "P", "P" if i % 2 else "N", "g" if z(i) == "G" else "+"
    for s in (5, 14, 23):
        for q in range(4):
            a[s + q, 0] = a[1, s + q] = "N"; a[30, s + q] = a[s + q, 31] = "P"


def kafel():
    a = puste(32, 32); ramka(a)
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29] = niebo(24, 26, 12.5, 11, 18, 10, .74)
    q = saturn(32, 32, 15.5, 14.0, 9.4, 1.72, 1.10, 13, 6, BUZIA, 9, .26)
    a[q != " "] = q[q != " "]
    gwiazdy(a, [(5, 7, "X"), (25, 25, "X"), (4, 12, "+"), (27, 6, "*"), (6, 26, "*"), (15, 5, "+"), (27, 11, "*")])
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = M.B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


PILKA = [q.replace("q", "x").replace("u", "z") for q in M.PILKA]
BUZIA2 = [  # 17 × 10
    "eeee.........eeee",
    "ehhe.........ehhe",
    "ehhe.........ehhe",
    "eeee..nnnnn..eeee",
    "eeee...nnn...eeee",
    "eeee.........eeee",
    "rrr.e...e...e.rrr",
    "rrr.ee.eee.ee.rrr",
    ".....eee.eee....."]


def przycisk():
    """54 × 42: na okrągły przycisk strzału (widać środek, od 30. wiersza obraz się zwęża): Saturn, na pierścieniu piłka, z boków Mars i Neptun."""
    a = puste(42, 54)
    q = saturn(42, 54, 26.5, 17.0, 12.6, 1.76, 1.12, 12, 8, BUZIA2, 11, .26)
    a[q != " "] = q[q != " "]
    naloz(a, planetka(4, "mMo", 4), 3, 5); naloz(a, planetka(3, "tTu", 3), 43, 4)
    naloz(a, PILKA, 34, 21)
    gwiazdy(a, [(8, 34, "X"), (26, 3, "*"), (39, 3, "+"), (30, 38, "*"), (20, 37, "+"), (3, 19, "*"), (50, 15, "*"), (13, 3, "+"), (46, 37, "+")])
    return zlozenie(niebo(42, 54, 26.5, 17, 26, 7, 1.), a)


MALA = [
    ".............",
    "...2.....3...",
    "...22...33...",
    "...2111122...",
    "..211111223..",
    "..1ee112ee3..",
    ".b1ee1n2ee3b.",
    "AA21112223.AA",
    "BBAA22233AABB",
    ".CCBBAAAABBCC",
    "...EECCCCEE..",
    "....443344...",
    "............."]


def mini():
    a = puste(13, 13); naloz(a, [w.replace(".b1", ".a1").replace("3b.", "3a.") for w in MALA], 0, 0)
    gwiazdy(a, [(1, 2, "*"), (11, 11, "*"), (11, 3, "+")])
    return zlozenie(niebo(13, 13, 6, 5.5, 14, 13, .72), a)


M.kafel, M.przycisk, M.mini = kafel, przycisk, mini
if __name__ == "__main__":
    M.main()
