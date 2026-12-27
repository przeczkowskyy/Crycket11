# -*- coding: utf-8 -*-
"""Strzelec Royal Checkmate: bryły rudego kota gracza (model bez zmian) i strój z banera: złota korona z ametystami (kość „Korona”: może zjechać na oczy),
czerwony płaszcz z białym futrem w czarne cętki, czarny kubrak ze złotymi szamerunkami i pas z klejnotem.
python -B modele/skille/szachy_kot.py  → zrodla/pojedynek/Ataki/szachy/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import b, stozek, zapisz  # noqa: E402

JASNE, ZL, ZL2, ZL3 = "FFE68A", "FFC83C", "EE9C24", "B8661C"
CZERW, CZERW2, FUTRO, FUTRO2, CETKA = "D0283A", "A01C34", "FFFAF2", "E2D8EC", "241A38"
CZARNY, CZARNY2, FIOL, FIOL2 = "2A2036", "1E1630", "9A48EA", "D09CFF"
PRZEMALUJ = {"Koszulka": CZARNY, "Koszulka rabek": ZL2, "Rekaw": CZARNY, "Spodenki": CZARNY2, "Nogawka": CZARNY2}
CZLONY = [(.48, 1.62), (.46, 1.88), (.42, 2.12), (.36, 2.32)]  # człon płaszcza: długość, szerokość
HAK = (0, 1.80, -.62)


def korona():
    K, w = "Korona", []
    n = 10
    for i in range(n):  # obręcz i zęby dookoła, ząb nad czołem najwyższy
        a = math.tau * i / n
        x, z = .86 * math.sin(a), .72 * math.cos(a) + .02
        ob = math.degrees(math.atan2(.72 * math.sin(a), .86 * math.cos(a)))
        w.append(b(K, (x, 3.38, z), (.58, .26, .16), ZL if i % 2 else ZL2, r=(0, ob, 0)))
        w.append(b(K, (x * 1.03, 3.27, z * 1.03), (.56, .08, .18), JASNE, r=(0, ob, 0)))
        h = .62 if i == 0 else .46 if i % 2 == 0 else .30
        w.append(stozek(K, (x * 1.04, 3.50 + h / 2, z * 1.04), (.46, h, .16), ZL if i % 2 == 0 else ZL2, (.10, .10), r=(0, ob, 0)))
        if i % 2 == 0:
            w.append(b(K, (x * 1.06, 3.54 + h, z * 1.06), (.17, .17, .17), JASNE, r=(0, ob, 45)))
            w.append(b(K, (x * 1.13, 3.39, z * 1.13), (.17, .17, .08), FIOL if i else FIOL2, r=(0, ob, 0)))
    w.append(b(K, (0, 3.50, .92), (.30, .30, .10), FIOL, r=(0, 0, 45)))  # wielki ametyst
    w.append(b(K, (0, 3.52, .96), (.15, .15, .06), FIOL2, r=(0, 0, 45)))
    return w


def stroj():
    T, w = "UpperTorso", korona()
    n = 12  # kołnierz z gronostaja
    for i in range(n):
        a = math.tau * (i + .5) / n
        x, z = 1.04 * math.cos(a), .84 * math.sin(a)
        ob = -math.degrees(math.atan2(.84 * math.cos(a), -1.04 * math.sin(a)))
        w.append(b(T, (x, 1.68 + .04 * (i % 2), z), (.58, .40, .32), FUTRO if i % 2 else FUTRO2, r=(0, ob, 0), f=.08))
        w.append(b(T, (x * 1.17, 1.66 + .10 * (i % 2), z * 1.19), (.09, .19, .06), CETKA, r=(0, ob, 0)))
    # kubrak: złota listwa, trzy szamerunki, pas z ametystem
    w += [b(T, (0, 1.30, .55), (.12, .62, .06), ZL), b(T, (0, 1.62, .74), (.30, .30, .12), ZL2, r=(0, 0, 45)), b(T, (0, 1.62, .80), (.17, .17, .08), FIOL2, r=(0, 0, 45))]
    for y in (1.18, 1.36, 1.52):
        for s in (1, -1):
            w += [b(T, (.24 * s, y, .56), (.34, .06, .05), JASNE), b(T, (.42 * s, y, .57), (.10, .12, .06), ZL2)]
    w += [b("LowerTorso", (0, .99, 0), (1.54, .16, 1.19), ZL2, f=.02), b("LowerTorso", (0, .99, .62), (.40, .34, .08), ZL), b("LowerTorso", (0, .99, .67), (.18, .18, .06), FIOL, r=(0, 0, 45))]
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w += [b(T, (.52 * s, 1.72, .78), (.28, .28, .12), ZL2), b(T, (.52 * s, 1.72, .83), (.20, .20, .10), JASNE, r=(0, 0, 45))]  # zapinki płaszcza
        w += [b(k + "UpperArm", (.88 * s, 1.62, -.02), (.68, .34, .72), CZERW, r=(0, 0, -10 * s), f=.05), b(k + "UpperArm", (.90 * s, 1.42, -.02), (.72, .14, .76), FUTRO, r=(0, 0, -10 * s))]
        w += [b(k + "LowerArm", (.86 * s, 1.14, 0), (.62, .20, .62), ZL), b(k + "LowerArm", (.86 * s, 1.27, 0), (.56, .08, .56), JASNE)]
        w += [b(k + "UpperLeg", (.30 * s, .50, 0), (.66, .10, .68), ZL2)]
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    # płaszcz: fałdy w dwóch czerwieniach, futro w cętki na bokach i szeroki pas na dole, na plecach złota łapka
    for i, (dl, sz) in enumerate(CZLONY):
        k, n = "Peleryna%d" % (i + 1), 6
        for j in range(n):
            x = (j - (n - 1) / 2) * sz / n
            w.append(b(k, (x, HAK[1] - dl / 2, HAK[2] - (.04 if j % 2 else -.01)), (sz / n + .01, dl + .03, .10), CZERW if j % 2 else CZERW2))
        w.append(b(k, (0, HAK[1] - dl / 2, HAK[2] + .055), (sz - .05, dl + .02, .03), "6A2A8A"))
        for s in (1, -1):
            w.append(b(k, (s * (sz / 2 + .03), HAK[1] - dl / 2, HAK[2] - .02), (.24, dl + .03, .18), FUTRO if i % 2 else FUTRO2))
            w.append(b(k, (s * (sz / 2 + .03), HAK[1] - dl / 2, HAK[2] - .12), (.08, .17, .04), CETKA))
        if i == 3:
            w.append(b(k, (0, HAK[1] - dl - .06, HAK[2] - .02), (sz + .30, .30, .20), FUTRO))
            for j in range(-4, 5):
                w.append(b(k, (j * .27, HAK[1] - dl - .06 + (.05 if j % 2 else -.05), HAK[2] - .13), (.08, .16, .04), CETKA))
    wz = ["..##.##..", "..##.##..", "##.....##", "##.###.##", "..#####..", ".#######.", ".#######.", "..##.##.."]  # łapka na członach 2 i 3
    for r, rz in enumerate(wz):
        y = .06 + r * .10
        czl, yy = (2, y) if y < CZLONY[1][0] - .04 else (3, y - CZLONY[1][0])
        q = 0
        while q < len(rz):
            if rz[q] == ".":
                q += 1
                continue
            e = q
            while e < len(rz) and rz[e] == "#":
                e += 1
            w.append(b("Peleryna%d" % czl, (((q + e) / 2 - 4.5) * .115, HAK[1] - yy, HAK[2] - .11), ((e - q) * .115, .105, .05), JASNE if r < 4 else ZL))
            q = e
    for c in w:
        if max(c["s"]) < .9:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("szachy", "szachy_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, CZLONY, HAK)
