# -*- coding: utf-8 -*-
"""Obrazki do Mirror Maze: srebrne lustro (rama, plecy, szyba, błyski), odbicia kotka i piłki, pęknięcia, trzy ostre odłamki i krąg na murawie.
python -B modele/skille/lustro.py [podglad.png]  → zrodla/pojedynek/Ataki/lustro/DaneLuster.luau
Jeden znak = jeden piksel; kropka = pusto. Bryły robi z tego Szklo.luau."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from karty import puste, wklej, pr, el, C11  # noqa: E402
PAL = {
    "s": "DDE2F6", "w": "FFFFFF", "W": "FFFFFF", "d": "A2A8D2", "D": "6E70AC", "V": "B048F4", "v": "E8A8FF", "U": "6A22B4", "a": "8FB6F4", "b": "7298E6", "e": "567ACE", "f": "C6E0FF", "N": "3A2A7C", "n": "2A1C5E", "m": "5A45AE",
    "O": "F28A2E", "o": "CF5A1C", "J": "FFD9A6", "c": "1B1625", "p": "F28CA0", "G": "FFC94A", "h": "F2F4FF", "H": "C4CAE6", "i": "FFFFFF", "F": "7A3FCC", "L": "6FB4FF", "I": "E6F2FF", "K": "B2CEFA", "k": "86A4EC", "x": "9A6CF0", "X": "6E44CC",
}
W, H = 24, 46
SZ = (4, 12, 20, 42)  # szyba: x0, y0, x1, y1


def ramy():
    t = puste(W, H)
    x0, y0, x1, y1 = SZ
    pr(t, "s", x0 - 2, y0 - 2, x1 + 2, y1 + 2)
    for j in range(y0 - 2, y1 + 2):  # światło z lewej, cień z prawej
        t[j][x0 - 2], t[j][x1 + 1], t[j][x1] = "w", "D", "d"
    for i in range(x0 - 1, x1 + 1):
        t[y0 - 2][i], t[y0 - 1][i], t[y1 + 1][i] = "w", "d", "D"
    # zwieńczenie: dwa ramiona wznoszą się do klejnotu
    for i in range(3, 12):
        g = 9 - round(3.2 * math.sin((i - 3) / 8 * math.pi / 2))
        for x in (i, W - 1 - i):
            for j in range(g, 10):
                t[j][x] = "s"
            t[g][x] = "w"
            if g + 2 < 10:
                t[g + 2][x] = "d"
    for x, z in ((1, 1), (W - 4, 1)):  # wieżyczki i stopy
        wklej(t, x, 5, [".w.", ".w.", "wsd", "wsd", "sdD", ".s.", "wsd", "sdD"])
        wklej(t, x - 1 if x == 1 else x, 41, ["wssd", "wssd", "sssD", "sddD", "wssd"] if x == 1 else ["wssd", "wssd", "sssD", "sddD", "wssd"])
    for s in (0, 1):  # ćwieki w połowie boków
        x = 1 if s == 0 else W - 4
        wklej(t, x, 25, [".wd", "wVd", "sdD"] if s == 0 else ["wd.", "wVD", "sdD"])
    pr(t, ".", x0, y0, x1, y1)
    kl = puste(9, 11)
    for j in range(11):
        for i in range(9):
            q = abs(i - 4) / 4.5 + abs(j - 5) / 5.5
            if q <= 1:
                kl[j][i] = "w" if q > .70 and i <= 4 else "d" if q > .70 else ("v" if i < 4 and j < 5 else "V" if i <= 4 or j < 5 else "U")
    wklej(t, 8, 0, ["".join(x)[:9] for x in kl])
    # klejnot ma 9 kolumn, a rama 24: druga połowa odbita, żeby był pośrodku
    for j in range(11):
        for i in range(8, 12):
            t[j][W - 1 - i] = {"w": "d", "v": "V", "V": "U"}.get(t[j][i], t[j][i])
    return ["".join(x) for x in t]


def tyl_ramy(r):
    return ["".join("." if z == "." else ("d" if j > 9 else "s") for i, z in enumerate(w)) for j, w in enumerate(r)]


def szyba():
    t = puste(W, H)
    x0, y0, x1, y1 = SZ
    for j in range(y0, y1):
        for i in range(x0, x1):
            t[j][i] = "b" if (j - y0) < 13 else "a" if (j - y0) < 24 else "f"
            u = (i - x0) + (j - y0)
            if 13 <= u <= 15 or 26 <= u <= 31 or u == 34:
                t[j][i] = "f" if t[j][i] != "f" else "i"
    for i in range(x0, x1):
        t[y0][i] = "e"
    for j in range(y0, y1):
        t[j][x0] = "e"
    return ["".join(x) for x in t]


def tyl_szyby():
    t = puste(W, H)
    x0, y0, x1, y1 = SZ
    for j in range(y0, y1):
        for i in range(x0, x1):
            q = abs(i - 11.5) / 6 + abs(j - 26.5) / 10
            t[j][i] = "m" if .72 < q <= 1 else "X" if q < .3 else "N"
    return ["".join(x) for x in t]


def blask():
    t = puste(W, H)
    x0, y0, x1, y1 = SZ
    for j in range(y0 + 1, y1 - 1):
        for i in range(x0 + 1, x1 - 1):
            u = (i - x0) + (j - y0)
            if u in (8, 9) and i < 11 or u == 39 and i > 12 or u in (36, 37) and i > 12:
                t[j][i] = "I"
    for x, y in ((6, 38), (17, 15)):
        wklej(t, x - 1, y - 1, [".I.", "III", ".I."])
    return ["".join(x) for x in t]


POL = ["......hhhh", "......hHHH", "......hHHH", "......hHHH", "..O...FFFF", "..OO..FFFV", ".iiiiiiiii", "..OOOOOOOO", "..OOOOoOOo", "..OOOOoOOo", "..OccOOOOO", "..OOccOOOO", "..OWccOOOO", "..OcccOOJJ", "..OOOOOJJp", "..OOOOJJJJ",
       "...OOOJcJJ", "....OOOJcc", ".i.iiFFFFF", ".iiiHHiFFV", "..HHHHiFFV", ".HH.HHiFFF", ".FF.HHiFFG", ".OO.HHiFFF", "....HHHFFF", "....HHH.FF", ".....FFF..", ".....OOO..", "....OOOO.."]


def kot(smutny):
    w = [list(x + x[::-1]) for x in POL]
    w[12][16], w[12][17] = "W", "c"
    w[12][14] = w[12][15] = "c"
    if smutny:
        for j in (10, 11):
            for i in range(2, 18):
                w[j][i] = "O"
        for a in (3, 16):
            w[11][a] = "c"
        for a in (4, 5, 14, 15):
            w[10][a] = "c"
        for j, i in ((16, 7), (16, 12), (17, 8), (17, 9), (17, 10), (17, 11)):
            w[j][i] = "J"
        for i in (8, 9, 10, 11):
            w[16][i] = "c"
        w[17][7] = w[17][12] = "c"
        for j in (14, 15, 16):
            w[j][4] = "L"
    return ["".join(x) for x in w]


def pilka():
    t = puste(13, 13)
    el(t, "D", 6.5, 6.5, 6.5, 6.5)
    el(t, "w", 6.2, 6.1, 5.9, 5.9)
    for x, y, r in ((6.5, 6.5, 2.1), (1.4, 4.6, 1.6), (11.6, 4.6, 1.6), (3.4, 11.4, 1.6), (9.6, 11.4, 1.6), (6.5, .8, 1.4)):
        el(t, "c", x, y, r, r, lambda i, j: t[j][i] != ".")
    return ["".join(x) for x in t]


def pekniecia():
    los = random.Random(7)
    t = puste(W, H)
    x0, y0, x1, y1 = SZ
    cx, cy = 11.5, 25.0
    for n in range(8):
        a, x, y = n / 8 * 2 * math.pi + los.uniform(-.25, .25), cx, cy
        for k in range(40):
            if k % 6 == 5:
                a += los.uniform(-.7, .7)
            x += .8 * math.cos(a)
            y += .8 * math.sin(a)
            if x0 <= x < x1 and y0 <= y < y1:
                t[int(y)][int(x)] = "I"
    for r in (4, 8.5):
        for q in range(60):
            a = q / 60 * 2 * math.pi
            if int(q / 7) % 3 != 1:
                x, y = cx + r * .8 * math.cos(a), cy + r * 1.1 * math.sin(a)
                if x0 <= x < x1 and y0 <= y < y1:
                    t[int(y)][int(x)] = "I"
    return ["".join(x) for x in t]


def odlamek(nr):
    # wielokąt o ostrych końcach; dwie ścianki o różnej jasności i błysk
    ksz = [((4.5, 0), (7.6, 9), (6.6, 17), (4.2, 25), (1.6, 15), (2, 7)), ((8.5, 0), (8.8, 9), (4.4, 22), (1, 15), (3.6, 6)), ((2.5, 0), (8.6, 8), (6, 19), (1, 11))][nr]
    n, m = 10, (25, 22, 19)[nr]
    t = puste(n, m)
    A, B = [((4.5, 0), (4.2, 25)), ((8.5, 0), (4.4, 22)), ((2.5, 0), (6, 19))][nr]
    for j in range(m):
        for i in range(n):
            x, y, sr = i + .5, j + .5, False
            for k in range(len(ksz)):
                (xa, ya), (xb, yb) = ksz[k], ksz[k - 1]
                if (ya > y) != (yb > y) and x < (xb - xa) * (y - ya) / (yb - ya) + xa:
                    sr = not sr
            if sr:
                bok = (B[0] - A[0]) * (y - A[1]) - (B[1] - A[1]) * (x - A[0])
                t[j][i] = "I" if bok < -14 else "K" if bok < 20 else "k" if bok < 50 else "x"
    return ["".join(x) for x in t]


def krag():
    n = 44
    t = puste(n, n)
    for j in range(n):
        for i in range(n):
            x, y = i - 21.5, j - 21.5
            r, a = math.hypot(x, y), math.degrees(math.atan2(y, x)) % 360
            if 20 <= r < 21.8 and a % 45 < 33 or 14 <= r < 15.4 and (a + 20) % 60 < 44:
                t[j][i] = "x" if r > 18 else "X"
    return ["".join(x) for x in t]


def main():
    r = ramy()
    o = {"rama": r, "ramaTyl": tyl_ramy(r), "szyba": szyba(), "szybaTyl": tyl_szyby(), "blask": blask(), "kot": kot(False), "smutny": kot(True), "pilka": pilka(), "rysy": pekniecia(), "odl1": odlamek(0), "odl2": odlamek(1), "odl3": odlamek(2), "krag": krag()}
    w = ["-- Wygenerowane: python -B modele/skille/lustro.py. Obrazki do Mirror Maze: jeden znak = jeden piksel, kropka = pusto.", "return {", "\tpaleta = { " + ", ".join(f'{k} = "{v}"' for k, v in PAL.items()) + " },"]
    for k, v in o.items():
        w.append(f"\t{k} = {{ " + ", ".join(f'"{x}"' for x in v) + " },")
    w.append("}")
    with open(os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lustro", "DaneLuster.luau"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(w) + "\n")
    if len(sys.argv) > 1:
        from PIL import Image
        im = Image.new("RGB", (1500, 640), (40, 34, 84))
        lus = [list(x) for x in o["szyba"]]
        wklej(lus, 2, 13, o["kot"])
        wklej(lus, 0, 0, o["blask"])
        wklej(lus, 0, 0, r)
        x = 10
        for ob in (["".join(q) for q in lus], r, o["szybaTyl"], o["rysy"], o["kot"], o["smutny"], o["pilka"], o["odl1"], o["odl2"], o["odl3"], o["krag"]):
            K = 9 if len(ob) > 40 and len(ob[0]) < 30 else 8
            K = 4 if len(ob[0]) > 40 else K
            for j, z in enumerate(ob):
                for i, c in enumerate(z):
                    if c != ".":
                        im.paste(tuple(int(PAL[c][q:q + 2], 16) for q in (0, 2, 4)), (x + i * K, 10 + j * K, x + i * K + K, 10 + j * K + K))
            x += len(ob[0]) * K + 6
            if x > 1480: x = 700
        im.save(sys.argv[1])


if __name__ == "__main__":
    main()
