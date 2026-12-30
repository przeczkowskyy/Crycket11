# -*- coding: utf-8 -*-
"""Ikona strzału MAGMA HAMMER z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: czarny młot z żarzącą się kocią łapką, wbity trzonkiem w lawę, na ognistych promieniach. Układ arkusza, klocki i światło te same co w swiat/midas/ikona.py.
PYTHONUTF8=1 python -B swiat/mlot/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (…/grafika/ikona/plasko.png)
→ robocze/strzaly3/mlot/grafika/ikona_mlot.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini). Blender tylko z zamkiem."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "swiat", "midas"))
import ikona as M  # noqa: E402

GRAF = os.path.join(KOR, "robocze", "strzaly3", "mlot", "grafika")
M.ROB = os.path.join(GRAF, "ikona")
M.ARK = os.path.join(GRAF, "ikona_mlot.png")
hexy, puste, naloz, zlozenie = M.hexy, M.puste, M.naloz, M.zlozenie
# znak: (barwa, wysokość klocka, świecenie, gładki); barwy z modele/skille/mlot.py
M.B = {
    "1": ("FFF6B8", 3.4, .70, 1), "2": ("FFD23C", 3.2, .58, 1), "3": ("FF8A1E", 2.9, .42, 1), "4": ("EC4416", 2.6, .28, 1), "5": ("A81E12", 2.2, .12, 1),
    "A": ("6E5C6A", 2.7, 0, 0), "a": ("4A3C46", 2.5, 0, 0), "s": ("362B34", 2.3, 0, 0), "S": ("241B24", 2.0, 0, 0),
    "J": ("DCD6EA", 3.3, .05, 1), "j": ("A8A0BC", 3.1, 0, 1), "i": ("746A8A", 2.8, 0, 1), "G": ("FFC23A", 3.5, .15, 1), "g": ("C07A14", 3.0, .02, 1),
    "H": ("B4602C", 2.6, 0, 0), "h": ("86401C", 2.4, 0, 0), "l": ("5C2814", 2.2, 0, 0),
    "w": ("FFFFFF", 2.6, .15, 1), "v": ("C9D2F2", 2.5, 0, 1), "u": ("97A2D4", 2.4, 0, 1), "x": ("231C40", 2.6, 0, 1),
    "k": ("14090F", .8, 0, 0)}
LAPA = [  # 14 × 10: żarząca się łapka z obucha
    "...11....11...",
    "..2222..2222..",
    "..2222..2222..",
    "22.22....22.22",
    "222..1111..222",
    "222.222222.222",
    "...22222222...",
    "..2222222222..",
    "..2222222222..",
    "...333..333..."]
LAPKA = [  # 18 × 13: na przycisk
    "....111....111....",
    "...22222..22222...",
    "...22222..22222...",
    "...22222..22222...",
    "111.222....222.111",
    "2222....11....2222",
    "2222..111111..2222",
    ".22..22222222..22.",
    "....2222222222....",
    "...222222222222...",
    "...222222222222...",
    "...333322223333...",
    "....333....333...."]


def glowica(s, h, lico, okucie, lapa, dy=0):
    """Obuch z boku: gorące lica na końcach, żelazne okucia z nitami, w środku bazalt z cegieł i łapka."""
    a = np.full((h, s), ".")
    for k in range(lico):
        for i in range(1, h - 1):
            sr = abs(i - (h - 1) / 2) / (h / 2)
            z = "1" if sr < .25 and k == lico - 1 else "2" if sr < .5 else "3" if sr < .8 else "4"
            z = {"1": "2", "2": "3", "3": "4", "4": "5"}[z] if k == 0 else z
            a[i, k] = a[i, s - 1 - k] = z
    for k in range(okucie):
        for i in range(h):
            z = "J" if i == 0 or k == 0 else "i" if i >= h - 2 or k == okucie - 1 else "j"
            if okucie > 2 and k == 1 and i % 4 == 2 and i < h - 1:
                z = "G"
            a[i, lico + k] = z
            a[i, s - lico - okucie + k] = z
    x0, x1 = lico + okucie, s - lico - okucie
    for i in range(1, h - 1):
        for x in range(x0, x1):
            r = (i - 1) // 3; spoina = (i - 1) % 3 == 2 or (x + 4 * (r % 2)) % 8 == 7
            a[i, x] = "A" if i == 1 else "S" if i == h - 2 or spoina else "s" if (r * 5 + (x + 4 * (r % 2)) // 8 * 3) % 4 == 1 else "a"
    q = np.array([list(w) for w in lapa]); H, W = q.shape; y0, xs = (h - H) // 2 + dy, (s - W) // 2
    maska = np.pad(q != ".", 1); obw = maska.copy()
    for d in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        obw |= np.roll(maska, d, (0, 1))
    for i, k in zip(*np.where(obw & ~maska)):  # ciemna kreska dookoła łapki
        if 1 <= y0 + i - 1 < h - 1:
            a[y0 + i - 1, xs + k - 1] = "k"
    for i, k in zip(*np.where(q != ".")):
        a[y0 + i, xs + k] = q[i, k]
    return a


def trzonek(s, h, gora=2):
    """Kołnierz z żelaza, złota obręcz i skóra na skos."""
    a = np.full((h, s + 4), ".")
    a[:gora, :] = "j"; a[0, :] = "J"; a[:gora, -2:] = "i"
    a[gora:gora + 2, 1:-1] = "G"; a[gora + 1, 1:-1] = "g"
    for i in range(gora + 2, h):
        for k in range(s):
            a[i, k + 2] = "l" if k == s - 1 or (i + k) % 4 == 0 else "H" if k == 0 or (i + k) % 4 == 1 else "h"
    return a


def lawa(a, cx, y, luki, krople):
    """Rozbryzg po obu stronach trzonka. luki: (przesunięcie w bok, w górę, barwa); wszystko w odbiciu."""
    for dx, dy, z in luki + krople:
        for x in (int(cx - .5 - dx), int(cx + .5 + dx)):
            if 0 <= y - dy < a.shape[0] and 0 <= x < a.shape[1]:
                a[y - dy, x] = z


def promienie(h, s, cx, cy, ile, faza, gest):  # ogniste: jasne przy młocie, wino na brzegu
    b, w, sw = M.promienie(h, s, cx, cy, ile, faza, gest)
    y, x = np.mgrid[:h, :s] + 0.
    m = np.hypot(x - cx, (y - cy) * 1.05) / max(cx, cy) * gest
    st = lambda q: np.array([hexy(z) for z in q])[np.searchsorted((.50, .74, 1.0, 1.25), m)]
    c, d = st(("E8641E", "C43C18", "8E2218", "5E141A", "3C0C16")), st(("FFC04A", "FF8E2A", "E25A1C", "A8341A", "6A1A1A"))
    ciemniej = (1 - .52 * np.clip((y - .50 * h) / (.40 * h), 0, 1))[..., None]  # u dołu ciemniej, żeby odcinał się rozbryzg lawy
    c, d = c * ciemniej, d * ciemniej
    return np.where((w > .5)[..., None], d, c), w, np.where(w > .5, .20, .06)


def ramka(a):  # rama z bazaltu, w szczelinach świeci lawa
    zar = {(5, 0): "3", (6, 0): "2", (7, 0): "3", (19, 0): "3", (20, 0): "2", (25, 0): "3", (10, 1): "3", (11, 1): "2", (21, 1): "2", (22, 1): "3"}
    def z(i, w):
        return zar.get((i, w)) or ("A" if w == 0 and i % 5 != 4 else "S" if i % 5 == 4 else "a" if i % 10 < 5 else "s")
    for i in range(3, 29):
        a[2, i], a[3, i], a[28, i], a[29, i] = z(i, 0), z(i + 2, 1), z(31 - i + 2, 1), z(31 - i, 0)
    for i in range(4, 28):
        a[i, 1], a[i, 2], a[i, 29], a[i, 30] = z(i, 0), z(i + 2, 1), z(31 - i + 2, 1), z(31 - i, 0)
    for s in (5, 14, 23):
        for q in range(4):
            a[s + q, 0] = a[30, s + q] = a[s + q, 31] = a[1, s + q] = "A" if q < 3 else "S"


def kafel():
    a = puste(32, 32); ramka(a)
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29] = promienie(24, 26, 12.5, 11, 18, 10, .74)
    lawa(a, 15.5, 27, [(d, 0, "2" if d < 7 else "3" if d < 10 else "4") for d in range(3, 12)] + [(d, 1, "1" if d < 5 else "2" if d < 8 else "3") for d in range(3, 10)] + [(d, 2, "2" if d < 5 else "3") for d in range(3, 7)]
         + [(6, 3, "2"), (7, 3, "3"), (7, 4, "2"), (8, 4, "3"), (8, 5, "1"), (8, 6, "2"), (9, 5, "3")], [(11, 4, "2"), (11, 5, "1"), (5, 6, "2")])
    naloz(a, trzonek(4, 11), 12, 17); naloz(a, glowica(30, 15, 2, 3, LAPA), 1, 2)
    for x in range(12, 20):  # trzonek tkwi w lawie
        a[27, x] = "1" if 13 < x < 18 else "2"
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = M.B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


def przycisk():
    """54 × 42: na okrągły przycisk strzału (widać środek, od 30. wiersza obraz się zwęża)."""
    a = puste(42, 54)
    lawa(a, 26.5, 35, [(d, 0, "2" if d < 9 else "3" if d < 13 else "4") for d in range(3, 17)] + [(d, -1, "3" if d < 9 else "4") for d in range(0, 14)] + [(d, 1, "1" if d < 7 else "2" if d < 10 else "3") for d in range(3, 13)] + [(d, 2, "2" if d < 7 else "3") for d in range(3, 9)]
         + [(9, 3, "2"), (10, 3, "3"), (10, 4, "2"), (11, 4, "3"), (11, 5, "1"), (12, 5, "3"), (12, 6, "2"), (12, 7, "2"), (13, 8, "1"), (6, 3, "2"), (6, 4, "2"), (7, 5, "3")],
         [(16, 9, "2"), (17, 6, "3"), (8, 8, "2"), (15, 12, "3"), (19, 3, "2")])
    naloz(a, trzonek(6, 13, 3), 22, 24); naloz(a, glowica(40, 20, 3, 4, LAPKA), 7, 4)
    for x in range(21, 33):
        a[35, x] = "1" if 23 < x < 30 else "2"
    for x, y, z in ((3, 14, "2"), (50, 12, "3"), (4, 24, "3"), (49, 25, "2"), (10, 28, "3"), (43, 29, "2")):
        a[y, x] = z
    return zlozenie(promienie(42, 54, 26.5, 17, 26, 7, 1.), a)


MALA = [
    ".............",
    ".JjAAAAAAAJj.",
    "3Jjaa2a2aaJj3",
    "2Jj2a2a2a2Jj2",
    "2JjaaaaaaaJj2",
    "2Jjaa222aaJi2",
    "3Jia22222aJi3",
    ".JiS22S22SJi.",
    ".....JJi.....",
    ".....Hhl.....",
    ".3.2.hHl.2.3.",
    ".22211111222.",
    "3322222222233"]


def mini():
    a = puste(13, 13); naloz(a, MALA, 0, 0)
    return zlozenie(promienie(13, 13, 6, 4.5, 14, 13, .72), a)


M.kafel, M.przycisk, M.mini, M.promienie_midas = kafel, przycisk, mini, M.promienie
if __name__ == "__main__":
    M.main()
