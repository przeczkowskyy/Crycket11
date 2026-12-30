# -*- coding: utf-8 -*-
"""Ikona strzału UFO INVASION z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: zielony kotek z czułkami w srebrnym spodku, z którego limonkowy promień porywa piłkę; tło to granatowa noc. Układ arkusza, klocki i światło te same co w swiat/midas/ikona.py.
PYTHONUTF8=1 python -B swiat/ufo/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (…/grafika/ikona/plasko.png)
→ robocze/strzaly3/ufo/grafika/ikona_ufo.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini). Blender tylko z zamkiem."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "swiat", "midas"))
import ikona as M  # noqa: E402

GRAF = os.path.join(KOR, "robocze", "strzaly3", "ufo", "grafika")
M.ROB = os.path.join(GRAF, "ikona")
M.ARK = os.path.join(GRAF, "ikona_ufo.png")
hexy, puste, naloz, zlozenie = M.hexy, M.puste, M.naloz, M.zlozenie
# znak: (barwa, wysokość klocka, świecenie, gładki); barwy z modele/skille/ufo.py
M.B = {
    "h": ("D8FF9C", 3.0, .12, 0), "g": ("8CEA58", 2.8, .08, 0), "G": ("4EB84A", 2.5, .04, 0), "d": ("2C7E46", 2.2, 0, 0),
    "P": ("FF6CB0", 2.4, .10, 0), "o": ("FF9CCC", 3.0, .15, 1), "O": ("FF5AA8", 3.6, .55, 1), "Q": ("FFC2E0", 3.8, .65, 1),
    "e": ("160C34", 3.0, 0, 1), "E": ("3A2A78", 3.0, .05, 1), "w": ("FFFFFF", 3.3, .5, 1), "n": ("1E5A3C", 2.9, 0, 1),
    "1": ("FFFFFF", 3.2, .12, 1), "2": ("D6DEF6", 3.0, .05, 1), "3": ("A2ADD8", 2.8, 0, 1), "4": ("6E78AA", 2.5, 0, 1),
    "i": ("4A57D2", 2.6, .05, 0), "I": ("2A2C7E", 2.3, 0, 0), "Y": ("FFE45A", 3.6, .60, 1), "R": ("FF5AA8", 3.6, .55, 1),
    "L": ("F0FFC0", 2.0, .75, 1), "l": ("C8FF5A", 1.8, .62, 1), "m": ("8CF050", 1.6, .50, 1), "M": ("50C850", 1.4, .36, 1),
    "W": ("FFFFFF", 3.4, .15, 1), "v": ("C9D2F2", 3.2, 0, 1), "u": ("97A2D4", 3.0, 0, 1), "x": ("231C40", 3.4, 0, 1),
    "s": ("FFFFFF", 1.6, .7, 1), "S": ("A8C8FF", 1.4, .45, 1),
    "k": ("0E0A26", .8, 0, 0)}
GLOWA = [  # 17 × 13
    ".h.............h.",
    ".hh...........gg.",
    ".hPh.........gPg.",
    ".hPPhhhhhhhhgPPg.",
    "hhhhhGhhGhhGhgggg",
    "hgeeeegggggeeeegg",
    "geewwee" + "ggg" + "eewweeg",
    "geewwee" + "ggg" + "eewweeg",
    "geeeeee" + "ggg" + "eeeeeeg",
    "gEEeeeE" + "PPP" + "EeeeEEG",
    "ooEEEEngngn" + "EEEEoo",
    "oooggg" + "gngng" + "gggooo",
    ".GGGGGGGGGGGGGGG."]
CZULKI = [  # 15 × 6, nad głową
    "QOO.........QOO",
    "OOO.........OOO",
    "OOO.........OOO",
    "..d.........d..",
    "...d.......d...",
    "....d.....d...."]
PILKA = [q.replace("q", "x").replace("w", "W") for q in M.PILKA]
PILKA9 = ["..WWxWW..", ".WWxxxWW.", "WWWWxWWWv", "xWWWWWWvx", "xxWxxxWxx", "xWWxxxWvx", ".WWWxWvv.", ".WxWWWxv.", "..xxvxx.."]


def spodek(s, krok=3):
    """Talerz z boku: jasny wierzch, granatowy pas z lampkami na przemian żółtymi i różowymi, ciemny spód i świecąca dysza; s: szerokość (parzysta)."""
    w = []
    for r, (sz, z) in enumerate(((s - 10, "1"), (s - 4, "2"), (s, "i"), (s, "i"), (s - 4, "3"), (s - 12, "4"), (s - 20, "l"))):
        q = [z] * sz
        if r == 1:
            q[-4:] = "3333"
        if r in (2, 3):
            q = [("I" if r == 3 else "i")] * sz
            for j, k in enumerate(range((sz - (sz // (krok + 1)) * (krok + 1) + krok - 1) // 2, sz - 1, krok + 1)):
                q[k] = q[k + 1] = "YR"[j % 2]
        w.append("." * ((s - sz) // 2) + "".join(q) + "." * ((s - sz) // 2))
    return w


def promien(a, sr, y0, y1, r0, r1):
    """Stożek z poziomych pierścieni w trzech tonach limonki, jaśniejszy w środku."""
    for y in range(y0, y1):
        u = (y - y0) / max(1, y1 - 1 - y0); r = r0 + (r1 - r0) * u
        for x in range(int(np.ceil(sr - r)), int(np.floor(sr + r)) + 1):
            if 0 <= x < a.shape[1]:
                q = abs(x - sr) / r
                a[y, x] = "M" if q > .86 else ("L" if q < .30 else "l") if (y - y0) % 3 == 0 else "l" if q < .30 else "m"


def noc(h, s, cx, cy, ile, faza, gest):  # promienie jak na innych ikonach, w granacie i indygo
    b, w, sw = M.promienie(h, s, cx, cy, ile, faza, gest)
    st = lambda p, q: np.array([hexy(z) for z in q])[np.searchsorted(p, m)]
    y, x = np.mgrid[:h, :s] + 0.
    m = np.hypot(x - cx, (y - cy) * 1.05) / max(cx, cy) * gest
    jasny = w > .5; pr = (.55, .78, 1.02, 1.25)
    c, d = st(pr, ("2E4CB8", "263C9C", "1E2C80", "182266", "121A50")), st(pr, ("4668DC", "3850C0", "2C3C9E", "222E80", "1A2264"))
    return np.where(jasny[..., None], d, c), w, np.where(jasny, .12, .04)


def kafel():
    """32 × 32: srebrna rama z lampkami jak brzeg spodka; czułki wychodzą ponad ramę."""
    a = puste(32, 32)
    for i in range(3, 29):
        a[2, i], a[3, i], a[28, i], a[29, i] = "1", "i", "I", "3"
    for i in range(4, 28):
        a[i, 1], a[i, 2], a[i, 29], a[i, 30] = "1", "i", "I", "3"
    for x, y in ((3, 2), (28, 2), (3, 29), (28, 29), (2, 3), (29, 3), (2, 28), (29, 28)):
        a[y, x] = "2"
    for s in (5, 14, 23):
        a[s:s + 4, 0], a[s:s + 4, 31] = "1", "3"
        a[30, s:s + 4] = "3"
    for j, s in enumerate((6, 12, 18, 24)):  # lampki na bokach ramy
        a[s:s + 2, 1:3] = "YR"[j % 2]; a[s:s + 2, 29:31] = "RY"[j % 2]
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29] = noc(24, 26, 12.5, 12, 20, 9, .74)
    for x, y, z in ((4, 6, "s"), (27, 8, "s"), (5, 26, "S"), (26, 25, "s"), (4, 11, "S"), (27, 13, "S")):
        a[y, x] = z
    promien(a, 15.5, 21, 30, 5.6, 9.6)
    naloz(a, CZULKI, 8, 0); naloz(a, GLOWA, 7, 3); naloz(a, spodek(28), 2, 16)
    naloz(a, PILKA9, 12, 23)
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = M.B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


def przycisk():
    """54 × 42: na okrągły przycisk strzału (widać środek, od 30. wiersza obraz się zwęża)."""
    a = puste(42, 54)
    for x, y, z in ((5, 6, "s"), (11, 3, "S"), (47, 5, "s"), (42, 10, "S"), (3, 24, "s"), (50, 26, "s"), (9, 31, "S"), (45, 33, "S"), (14, 12, "s"), (39, 2, "s"), (7, 14, "S"), (48, 15, "S")):
        a[y, x] = z
    promien(a, 26.5, 26, 42, 6.6, 15.5)
    naloz(a, CZULKI, 19, 2); naloz(a, GLOWA, 18, 6); naloz(a, spodek(40), 7, 19)
    naloz(a, PILKA, 20, 28)
    return zlozenie(noc(42, 54, 26.5, 18.5, 28, 6, 1.), a)


MALA = [
    "...OO...OO...",
    "....d...d....",
    "...h.....g...",
    "...hhhhggg...",
    "..heeegeeeg..",
    "..hewegeweg..",
    "..geeegeeeg..",
    ".12222222223.",
    "iYYiRRiYYiRRi",
    ".IIIIIIIIIII.",
    "....lLLLl....",
    "...lmWxWml...",
    "..lmmxWxmml.."]


def mini():
    a = puste(13, 13); naloz(a, MALA, 0, 0)
    return zlozenie(noc(13, 13, 6, 6, 14, 13, .72), a)


M.kafel, M.przycisk, M.mini = kafel, przycisk, mini
if __name__ == "__main__":
    M.main()
