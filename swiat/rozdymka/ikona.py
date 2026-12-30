# -*- coding: utf-8 -*-
"""Ikona strzału PUFFERFISH PANIC z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: napuszona, obrażona rozdymka na wprost, na słonecznych turkusowych promieniach; na przycisku zatyka sobą całą bramkę. Układ arkusza, klocki i światło te same co w swiat/midas/ikona.py.
PYTHONUTF8=1 python -B swiat/rozdymka/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (…/grafika/ikona/plasko.png)
→ robocze/strzaly3/rozdymka/grafika/ikona_rozdymka.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini). Blender tylko z zamkiem."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "swiat", "midas"))
import ikona as M  # noqa: E402

GRAF = os.path.join(KOR, "robocze", "strzaly3", "rozdymka", "grafika")
M.ROB = os.path.join(GRAF, "ikona")
M.ARK = os.path.join(GRAF, "ikona_rozdymka.png")
hexy, puste, naloz, zlozenie = M.hexy, M.puste, M.naloz, M.zlozenie
# znak: (barwa, wysokość klocka, świecenie, gładki); barwy z modele/skille/rozdymka.py
M.B = {
    "1": ("FFE07A", 2.9, .16, 0), "2": ("FFC23A", 2.7, .10, 0), "3": ("FFA21E", 2.5, .05, 0), "4": ("E07F1C", 2.2, .02, 0),
    "p": ("C06A2A", 2.5, .02, 0), "P": ("96481F", 2.2, 0, 0),
    "B": ("FFF3D0", 2.7, .14, 0), "b": ("FFE2AE", 2.5, .08, 0), "c": ("EFC48A", 2.2, .02, 0),
    "g": ("FFFFFF", 3.1, .22, 1), "h": ("FFE9BE", 2.9, .08, 1), "o": ("E88A2A", 2.4, .02, 0),
    "W": ("FFFFFF", 3.2, .30, 1), "v": ("D6D8F2", 3.1, .08, 1), "x": ("1B1430", 3.3, 0, 1), "t": ("22A9BC", 3.3, .20, 1), "d": ("7A3A1C", 3.5, 0, 0),
    "r": ("FF9A98", 3.4, .22, 1), "R": ("F0566E", 3.2, .14, 1), "m": ("5A1230", 2.6, 0, 1), "z": ("FF8166", 3.0, .16, 1), "f": ("FF7448", 2.6, .10, 0), "F": ("D2442E", 2.4, .04, 0),
    "S": ("FFFFFF", 3.0, .16, 1), "s": ("CDEFF6", 2.8, .08, 1), "K": ("FF5238", 3.0, .16, 1), "q": ("D8321E", 2.8, .06, 1),
    "y": ("F2FFFF", 2.7, .40, 1), "u": ("8FE6F0", 2.5, .22, 1), "n": ("EAF4FF", 1.6, .10, 1),
    "k": ("0A3448", .8, 0, 0)}

OKO = [  # lewe oko (patrząc na ikonę) z gniewną powieką; prawe to odbicie
    "dd......",
    "Wddd....",
    "WWWddd..",
    "WWWWWddd",
    "WWWxxxWd",
    "WWxWxxWW",
    "WWxxxxWW",
    ".WvxtvW.",
    "..vvvv.."]
DZIOB = [  # nadąsane usta, spod których wystają dwa ząbki
    ".rrrr.",
    "rrRRrr",
    "RmmmmR",
    ".WWvv.",
    ".WWvv."]
PLETWA = ["ff..", ".fff", "FfFf", "ffff", "FfFf", ".fff", "ff.."]  # lewa płetwa: wachlarz na zewnątrz
SKOS = ["gg..", "ghh.", ".hho", "..oo"]  # kolec w lewo i w górę
PROSTY = ["gg", "hh", "oo"]
CZUB = ["...ff...", "..fFFf..", ".ffFFff.", "ffFFFFff"]


def odb(w):
    return [q[::-1] for q in w]


def ryba(a, cx, cy, rx, ry, katy, dl):
    """Okrągła rozdymka na siatce; cx, cy: środek w klockach, rx, ry: półosie, katy: gdzie stoją kolce (stopnie od góry), dl: jak daleko od brzegu jest środek kolca."""
    h, s = a.shape
    w = np.full((h, s), ".")
    for i in [z * q for z in katy for q in (1, -1)]:  # kolce: tępe, z pomarańczową nasadą; ukośne z góry i z dołu, przy 0 i 180 stopniach proste
        f = np.radians(i - 90)
        skos = 22 < abs(i) < 158
        k = SKOS if skos else PROSTY
        if np.cos(f) > 0:
            k = odb(k)
        if np.sin(f) > 0:
            k = k[::-1]
        x, y = cx + np.cos(f) * (rx + dl) - len(k[0]) / 2, cy + np.sin(f) * (ry + dl) - len(k) / 2
        for dy, q in enumerate(k):
            for dx, z in enumerate(q):
                X, Y = int(round(x)) + dx, int(round(y)) + dy
                if z != "." and 0 <= X < s and 0 <= Y < h:
                    w[Y, X] = z
    for i in range(h):
        for j in range(s):
            x, y = (j + .5 - cx) / rx, (i + .5 - cy) / ry
            d = np.hypot(x, y)
            if d > 1:
                continue
            z = np.sqrt(1 - d * d); t = -.55 * x - .62 * y + .55 * z  # światło z lewej, z góry
            brzuch = y > .30 + (.07 if (j // 2) % 2 else 0)
            w[i, j] = ("B" if t > -.12 else "b" if t > -.48 else "c") if brzuch else "1" if t > .84 else "2" if t > .34 else "3" if t > -.25 else "4"
            if not brzuch:
                for px, py, pr in ((0, -.86, .24), (-.80, -.36, .20), (.80, -.36, .20)):
                    if np.hypot(x - px, (y - py) * 1.15) < pr:
                        w[i, j] = "p" if t > 0 else "P"
    naloz(a, w, 0, 0)
    return a


def babel(a, x, y, d):  # jasny pierścień z klocków
    w = {6: ["..yy..", ".y..y.", "y.y..u", "y....u", ".u..u.", "..uu.."], 4: [".yy.", "y..u", "y..u", ".uu."], 3: ["yyy", "y.u", "yuu"]}[d]
    naloz(a, w, x, y, False)


def promienie(h, s, cx, cy, ile, faza, gest):  # słoneczne niebo: kremowe i złote przy rybie, turkus dalej
    b, w, sw = M.promienie(h, s, cx, cy, ile, faza, gest)
    y, x = np.mgrid[:h, :s] + 0.
    m = np.hypot(x - cx, (y - cy) * 1.05) / max(cx, cy) * gest
    st = lambda p, q: np.array([hexy(z) for z in q])[np.searchsorted(p, m)]
    jasny = w > .5; pr = (.55, .78, 1.02, 1.25)
    c, d = st(pr, ("3CC4D0", "24AEC4", "1896B4", "127EA2", "0E688E")), st(pr, ("B8F8EC", "8CEEE4", "5ADCDC", "38C4D0", "28AAC0"))
    return np.where(jasny[..., None], d, c), w, np.where(jasny, .20, .08)


def ramka(a):  # rama z rurki do nurkowania: biało-czerwone pasy
    def k(i, jasny):
        return ("S" if jasny else "s") if (i // 3) % 2 else ("K" if jasny else "q")
    for i in range(3, 29):
        a[2, i], a[3, i], a[28, i], a[29, i] = k(i, 1), k(i, 0), k(i, 1), k(i, 0)
    for i in range(4, 28):
        a[i, 1], a[i, 2], a[i, 29], a[i, 30] = k(i, 1), k(i, 0), k(i, 1), k(i, 0)


def kafel():
    a = puste(32, 32); ramka(a)
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29] = promienie(24, 26, 12.5, 12.5, 20, 9, .74)
    naloz(a, PLETWA, 3, 14); naloz(a, odb(PLETWA), 25, 14); naloz(a, CZUB, 12, 1)
    ryba(a, 16, 15.5, 10.4, 10.2, (29, 52, 74, 128, 166), .8)
    naloz(a, OKO, 7, 8, False); naloz(a, odb(OKO), 17, 8, False)
    naloz(a, ["zzz", "zzz", ".zz"], 6, 17, False); naloz(a, ["zzz", "zzz", "zz."], 23, 17, False)
    naloz(a, DZIOB, 13, 17, False)
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = M.B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


def przycisk():
    """54 × 42: na okrągły przycisk strzału (widać środek, od 30. wiersza obraz się zwęża): ryba zatyka całą bramkę."""
    a = puste(42, 54)
    for y in range(7, 36):  # bramka: słupki i poprzeczka, za nimi rzadka siatka
        for x in range(8, 46):
            if (x % 4 == 0 or y % 4 == 3) and y > 8:
                a[y, x] = "n"
    for x in range(6, 48):
        a[6, x], a[7, x] = "S", "s"
    for y in range(6, 37):
        a[y, 6], a[y, 7], a[y, 46], a[y, 47] = "S", "s", "S", "s"
    naloz(a, PLETWA, 7, 18); naloz(a, odb(PLETWA), 43, 18); naloz(a, CZUB, 23, 3)
    ryba(a, 27, 20.5, 16.5, 13.6, (27, 45, 63, 118, 143, 168), .9)
    naloz(a, OKO, 17, 11, False); naloz(a, odb(OKO), 29, 11, False)
    naloz(a, ["zzz", "zzz", ".zz"], 13, 20, False); naloz(a, ["zzz", "zzz", "zz."], 38, 20, False)
    naloz(a, DZIOB, 24, 20, False)
    for x, y, d in ((1, 12, 4), (49, 9, 4), (2, 24, 3), (50, 22, 3), (12, 0, 4), (39, 0, 4), (1, 3, 3)):
        babel(a, x, y, d)
    return zlozenie(promienie(42, 54, 26.5, 18.5, 28, 6, 1.), a)


MALA = [
    "..g..fFf..g..",
    "...ofFFFfo...",
    "g.322222223.g",
    ".32222222223.",
    ".3dd22222dd3.",
    ".3Wdd222ddW3.",
    "oWWWdd2ddWWWo",
    ".2WxxW2WxxW2.",
    "fzWxxWrWxxWzf",
    "FzzBBrmrBBzzF",
    "..BBBBWBBBB..",
    "g..bbbbbbb..g",
    "...o.....o..."]


def mini():
    a = puste(13, 13); naloz(a, MALA, 0, 0, False)
    return zlozenie(promienie(13, 13, 6, 6.5, 16, 11, .72), a)


M.kafel, M.przycisk, M.mini = kafel, przycisk, mini
if __name__ == "__main__":
    M.main()
