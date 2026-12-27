# -*- coding: utf-8 -*-
"""Obrazki kart do Joker's Trick: małe karty (łapka, ryba, błazen, tył w romby) i ogromna karta z kocim jokerem (uśmiechnięty po golu, smutny po obronie).
python -B modele/skille/karty.py [podglad.png]  → zrodla/pojedynek/Ataki/karty/DaneKart.luau
Własne znaki zamiast prawdziwych: bez kolorów kart, liczb i liter. Jeden znak = jeden piksel; kropka = pusto. Bryły robi z tego Talia.luau."""
import os, sys
C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PAL = {
    "K": "F3ECE4", "k": "D8CFE2", "n": "2A2A6E", "R": "E23C5E", "r": "FF8FA4", "B": "2F74E6", "b": "86C6FF", "D": "1B3FA0", "d": "8E1C44", "G": "FFC22E", "g": "D98414", "O": "F28A2E", "o": "CF5A1C",
    "J": "FFD9A6", "c": "1B1625", "p": "F28CA0", "W": "FFFFFF", "w": "CDC6E6", "T": "FFF6EA", "Z": "A81C3C", "L": "6FB4FF",
}


def puste(w, h, z="."):
    return [[z] * w for _ in range(h)]


def wklej(t, x, y, wiersze, zamien=None):
    for j, w in enumerate(wiersze):
        for i, z in enumerate(w):
            if z != "." and 0 <= y + j < len(t) and 0 <= x + i < len(t[0]):
                t[y + j][x + i] = (zamien or {}).get(z, z)


# ------------------------------------------------------------ małe karty 13 × 18
SW, SH = 13, 18
LAPKA = ["..##.##..", "..##.##..", "##.....##", "##.+##.##", "..+####..", ".+######.", ".#######.", "..##.##.."]
RYBA = ["....+###..", "#..+#####.", "##+####c##", ".#########", "##.######.", "#...####..", "....##...."]
BLAZEN = ["..RR...BB..", ".RRRR.BBBB.", "RRrRRRBbBBB", "GRd.RRB.DBG", "...OOOOO...", "..OOOOOOO..", "..OcOOOcO..", "..OJJpJJO..", "...JcccJ...", "..WwWwWwW..", "...w.w.w..."]


def karta(znak, x, y, zamien, rog):
    t = puste(SW, SH, "K")
    for i in range(SW):
        t[SH - 1][i] = "k"
    for j in range(SH):
        t[j][SW - 1] = "k"
    wklej(t, x, y, znak, zamien)
    for a, c in ((2, 2), (3, 2), (2, 3)):  # znaczki w rogach: trzy piksele, a nie liczba
        t[c][a] = rog
        t[SH - 1 - c][SW - 1 - a] = rog
    for a, c in ((0, 0), (SW - 1, 0), (0, SH - 1), (SW - 1, SH - 1)):
        t[c][a] = "."
    return ["".join(w) for w in t]


TYLNA = ["#.#.#", ".....", "#####", "#####", ".#.#."]


def tyl():  # rozsypane łapki; bez rombów, bo to znak z prawdziwych kart
    t = puste(SW, SH, "K")
    for j in range(1, SH - 1):
        for i in range(1, SW - 1):
            t[j][i] = "G" if i in (1, SW - 2) or j in (1, SH - 2) else "B"
    wklej(t, 4, 3, TYLNA, {"#": "b"})
    wklej(t, 4, 10, TYLNA, {"#": "b"})
    for a, c in ((0, 0), (SW - 1, 0), (0, SH - 1), (SW - 1, SH - 1)):
        t[c][a] = "."
    return ["".join(w) for w in t]


# ------------------------------------------------------------ ogromna karta 30 × 37
DW, DH = 30, 37


def el(t, z, cx, cy, rx, ry, warunek=None):
    for j in range(len(t)):
        for i in range(len(t[0])):
            if ((i + .5 - cx) / rx) ** 2 + ((j + .5 - cy) / ry) ** 2 <= 1 and (warunek is None or warunek(i, j)):
                t[j][i] = z


def pr(t, z, x0, y0, x1, y1):
    for j in range(y0, y1):
        for i in range(x0, x1):
            t[j][i] = z


def rog_czapki(t, punkty, z, jasny, ciemny):
    n = 60
    for q in range(n + 1):
        x = q / n * (len(punkty) - 1)
        i = min(int(x), len(punkty) - 2)
        f = x - i
        a, b = punkty[i], punkty[i + 1]
        cx, cy, r = (a[k] + (b[k] - a[k]) * f for k in range(3))
        el(t, z, cx, cy, r, r)
    kopia = [w[:] for w in t]
    for j in range(DH):
        for i in range(DW):
            if kopia[j][i] == z:
                if j == 0 or kopia[j - 1][i] != z:
                    t[j][i] = jasny
                elif j + 1 < DH and kopia[j + 1][i] != z:
                    t[j][i] = ciemny


def duza_baza():
    t = puste(DW, DH, "K")
    for i in range(DW):
        t[DH - 1][i] = "k"
    for j in range(DH):
        t[j][DW - 1] = "k"
    for i in range(3, DW - 3):  # ramka z linii, przerwana w rogach
        if 8 <= i < DW - 8:
            t[2][i] = t[DH - 3][i] = "B"
    for j in range(10, DH - 10):
        t[j][2] = t[j][DW - 3] = "R"
    wklej(t, 2, 2, ["#.#.#", "#.#.#", ".....", ".###.", "#####", "#####"], {"#": "R"})
    wklej(t, DW - 7, DH - 8, ["#####", "#####", ".###.", ".....", "#.#.#", "#.#.#"], {"#": "R"})
    wklej(t, DW - 9, 2, ["#..###.", "######c", "#..###."], {"#": "B"})
    wklej(t, 2, DH - 5, [".###..#", "c######", ".###..#"], {"#": "B"})
    for a, c in ((0, 0), (1, 0), (0, 1)):
        for x in (a, DW - 1 - a):
            for y in (c, DH - 1 - c):
                t[y][x] = "."
    return ["".join(w) for w in t]


def joker(smutny):
    t = puste(DW, DH)
    # rogi czapki: czerwony w lewo, niebieski w prawo; dzwonki na końcach
    if smutny:
        rog_czapki(t, [(13, 14, 3.0), (9, 12, 2.8), (5.5, 15, 2.2), (4.2, 20, 1.5)], "R", "r", "Z")
        rog_czapki(t, [(17, 14, 3.0), (21, 12, 2.8), (24.5, 15, 2.2), (25.8, 20, 1.5)], "B", "b", "D")
        dzw = ((4, 22.5), (26, 22.5))
    else:
        rog_czapki(t, [(13, 13, 3.2), (9.5, 8.5, 3.0), (5.5, 8.5, 2.3), (3.6, 13, 1.5)], "R", "r", "Z")
        rog_czapki(t, [(17, 13, 3.2), (20.5, 8.5, 3.0), (24.5, 8.5, 2.3), (26.4, 13, 1.5)], "B", "b", "D")
        dzw = ((3.5, 15.5), (26.5, 15.5))
    # kryza pod głową
    for i in range(6, 24):
        for j in range(29, 34):
            if (j - 29) <= 3 + ((i // 2) % 2) - (1 if i in (6, 7, 22, 23) else 0):
                t[j][i] = "W" if (i // 2) % 2 else "w"
    # głowa: kanciasta jak u kotka
    for s in (0, 1):
        for j, (a, b_) in enumerate(((6, 7), (6, 8), (6, 9), (6, 10), (6, 10))):
            for i in range(a, b_):
                x = i if s == 0 else DW - 1 - i
                t[12 + j][x] = "O"
        for i, j in ((7, 14), (7, 15), (8, 15)):
            t[j][i if s == 0 else DW - 1 - i] = "p"
    pr(t, "O", 7, 16, 23, 29)
    pr(t, "O", 6, 18, 24, 28)
    for x in (6, 23):
        pr(t, "o", x, 24, x + 1, 28)
    pr(t, "o", 7, 28, 23, 29)
    for x in (11, 14, 18):  # paski na czole
        pr(t, "o", x, 16, x + 1, 19)
    # opaska czapki ze złotym zapięciem
    pr(t, "G", 9, 15, 21, 16)
    pr(t, "g", 10, 16, 20, 17) if False else None
    el(t, "J", 15, 25.5, 6.5, 3.2)
    if smutny:
        for s in (0, 1):
            f = (lambda i: i) if s == 0 else (lambda i: DW - 1 - i)
            for i, j in ((8, 20), (9, 20), (10, 19), (11, 19)):  # brwi w daszek
                t[j][f(i)] = "c"
            for j in range(21, 25):
                for i in range(9, 12):
                    t[j][f(i)] = "c"
            t[21][f(9 if s == 0 else 11)] = "W"
            t[22][f(9 if s == 0 else 11)] = "W"
            t[24][f(10)] = "L"
        for j in range(25, 29):
            t[j][8] = "L"  # łza
        t[27][9] = "L"
        for i in range(13, 17):
            t[26][i] = "c"
        t[27][12] = t[27][17] = "c"
    else:
        for s in (0, 1):
            f = (lambda i: i) if s == 0 else (lambda i: DW - 1 - i)
            for i, j in ((7, 22), (8, 22), (8, 21), (9, 21), (9, 20), (10, 20), (10, 21), (11, 21), (11, 22), (12, 22)):  # roześmiane oko: daszek
                t[j][f(i)] = "c"
            t[24][f(7)] = t[24][f(8)] = "p"
        for j, (a, b_) in enumerate(((9, 21), (9, 21), (10, 20), (12, 18))):  # wielki uśmiech
            for i in range(a, b_):
                t[25 + j][i] = "c"
        for i in range(10, 20):
            t[25][i] = "T"
        t[26][11] = t[26][18] = "T"
        for i in range(13, 17):
            t[27][i] = "R"
            t[28][i] = "r"
    pr(t, "p", 14, 22, 16, 24) if not smutny else pr(t, "p", 14, 23, 16, 24)
    t[24][14] = t[24][15] = "c" if smutny else "J"
    # dzwonki na końcu, żeby były na wierzchu
    for x, y in dzw:
        el(t, "G", x, y, 2.3, 2.3)
        t[int(y + 1)][int(x)] = "c"
        t[int(y + 1.6)][int(x)] = "g"
        t[int(y - 1.5)][int(x - 1)] = "T"
    t = puste(DW, 1) + t[:DH - 1]  # niżej, żeby rogi nie zasłaniały łapki w rogu karty
    return ["".join(w) for w in t]


def duzy_tyl():
    t = puste(DW, DH, "K")
    pr(t, "G", 2, 2, DW - 2, DH - 2)
    pr(t, "B", 3, 3, DW - 3, DH - 3)
    for j in range(3, DH - 3):  # ukośne, schodkowe pasy w dwóch błękitach
        for i in range(3, DW - 3):
            if ((i // 2 + j // 2) % 6) < 3:
                t[j][i] = "D"
    L2 = ["..##..##..", "..##..##..", "##......##", "##..##..##", "...####...", "..######..", ".########.", ".########.", "..##..##.."]
    for x, y in ((3, 5), (17, 5), (10, 14), (3, 24), (17, 24)):
        wklej(t, x, y, L2, {"#": "b"})
    for a, c in ((0, 0), (1, 0), (0, 1)):
        for x in (a, DW - 1 - a):
            for y in (c, DH - 1 - c):
                t[y][x] = "."
    return ["".join(w) for w in t]


KARTY = {
    "lapka": karta(LAPKA, 2, 5, {"#": "R", "+": "r"}, "R"), "ryba": karta(RYBA, 2, 6, {"#": "B", "+": "b"}, "B"), "blazen": karta(BLAZEN, 1, 3, {}, "G"), "tyl": tyl(),
    "duza": duza_baza(), "duzyTyl": duzy_tyl(), "wesoly": joker(False), "smutny": joker(True),
}


def main():
    out = ["-- Wygenerowane przez modele/skille/karty.py. Nie poprawiaj ręcznie. Obrazki kart: jeden znak = jeden piksel, kropka = pusto.", "return {", "\tpaleta = { %s }," % ", ".join('%s = "%s"' % k for k in PAL.items())]
    for n, w in KARTY.items():
        assert len({len(x) for x in w}) == 1, n
        out.append("\t%s = { %s }," % (n, ", ".join('"%s"' % x for x in w)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "karty", "DaneKart.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["}"]) + "\n")
    print("zapisane", os.path.getsize(cel))
    if len(sys.argv) > 1:
        from PIL import Image
        S, im = 10, Image.new("RGB", (1500, 860), (60, 40, 110))
        x = y = 10
        def rys(ws, x, y):
            for w in ws:
                for j, r in enumerate(w):
                    for i, z in enumerate(r):
                        if z != ".":
                            im.paste(tuple(int(PAL[z][k:k + 2], 16) for k in (0, 2, 4)), (x + i * S, y + j * S, x + i * S + S, y + j * S + S))
        for q, n in enumerate(("lapka", "ryba", "blazen", "tyl")):
            rys([KARTY[n]], 10 + q * 150, 10)
        rys([KARTY["duza"], KARTY["wesoly"]], 10, 220)
        rys([KARTY["duza"], KARTY["smutny"]], 330, 220)
        rys([KARTY["duzyTyl"]], 650, 220)
        im.crop((0, 0, 970, 640)).save(sys.argv[1])


if __name__ == "__main__":
    main()
