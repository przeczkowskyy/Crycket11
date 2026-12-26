# -*- coding: utf-8 -*-
"""Strzelec Solar Chariot: bryły rudego kota gracza (model bez zmian) i strój z banera: złoty pancerz ze słońcem na piersi, naramienniki, karwasze, skórzana spódniczka,
czerwona peleryna ze złotym brzegiem i słońcem na plecach oraz złoty wieniec laurowy (kość „Korona”: może zjechać na oczy).
python -B modele/skille/rydwan_kot.py  → zrodla/pojedynek/Ataki/rydwan/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import b, stozek, zapisz  # noqa: E402

JASNE, ZL, ZL2, ZL3 = "FFE68A", "FFC83C", "EE9C24", "B8661C"
CZERW, CZERW2, CZERW3, BIEL, SKORA, ZAR = "D8302C", "A81C2C", "6E1226", "FFF4DC", "7A3418", "FFF2B8"
PRZEMALUJ = {"Koszulka": "8E1A2A", "Koszulka rabek": ZL2, "Rekaw": "5A1424", "Spodenki": "5A1424", "Nogawka": "5A1424"}
CZLONY = [(.48, 1.60), (.46, 1.84), (.42, 2.06), (.36, 2.24)]  # człon peleryny: długość, szerokość
HAK = (0, 1.80, -.62)


def wieniec():
    K, w = "Korona", []
    for s in (1, -1):
        for i in range(8):  # liście od czoła do karku, co drugi wyżej
            a = math.radians(14 + i * 20.5)
            x, z = .99 * math.sin(a) * s, .93 * math.cos(a) - .04
            ob = math.degrees(math.atan2(math.cos(a) * s, -math.sin(a)))
            w.append(b(K, (x, 3.42 + .13 * (i % 2), z), (.15, .20, .40), (JASNE, ZL, ZL2)[i % 3], r=(-24, ob - 90 * 0, 0)))
            w.append(b(K, (x * 1.04, 3.28 + .10 * (i % 2), z * 1.04), (.13, .16, .32), (ZL2, JASNE, ZL)[i % 3], r=(22, ob, 0)))
    w.append(b(K, (0, 3.40, .93), (.34, .34, .12), ZL2))  # klejnot: małe słońce
    w.append(b(K, (0, 3.40, .95), (.34, .34, .12), ZL, r=(0, 0, 45)))
    w.append(b(K, (0, 3.40, 1.00), (.18, .18, .10), CZERW))
    return w


def slonce(k, x, y, z, r, tyl=1, promieni=12):  # płaskie słońce z klocków: tarcza i promienie
    w = []
    for i in range(promieni):
        a = math.tau * i / promieni
        dl = (.52 if i % 2 == 0 else .36) * r
        w.append(b(k, (x + math.cos(a) * (.62 * r + dl / 2), y + math.sin(a) * (.62 * r + dl / 2), z), (dl, .17 * r, .04), JASNE if i % 2 == 0 else ZL2, r=(0, 0, math.degrees(a))))
    w.append(b(k, (x, y, z + .01 * tyl), (1.02 * r, 1.02 * r, .05), ZL3))
    w.append(b(k, (x, y, z + .02 * tyl), (.98 * r, .98 * r, .05), ZL3, r=(0, 0, 45)))
    w.append(b(k, (x, y, z + .04 * tyl), (.76 * r, .76 * r, .05), ZAR))
    w.append(b(k, (x, y, z + .045 * tyl), (.74 * r, .74 * r, .05), ZAR, r=(0, 0, 45)))
    return w


def stroj():
    w = wieniec()
    T = "UpperTorso"
    # pancerz: płyta z przodu i z tyłu, pas, słońce na piersi
    w += [b(T, (0, 1.40, .56), (1.42, .86, .16), ZL2, f=.05), b(T, (0, 1.66, .60), (1.26, .26, .14), ZL), b(T, (0, 1.40, -.56), (1.42, .86, .14), ZL2)]
    w += slonce(T, 0, 1.42, .655, .44)
    w += [b(T, (0, 1.88, .10), (1.30, .16, .96), CZERW2), b("LowerTorso", (0, 1.00, 0), (1.55, .17, 1.20), ZL3, f=.02), b("LowerTorso", (0, 1.00, .62), (.34, .26, .08), JASNE)]
    for i in range(12):  # skórzane paski spódniczki z białym i złotym
        a = math.tau * (i + .5) / 12
        x, z = .76 * math.cos(a), .60 * math.sin(a)
        ob = -math.degrees(math.atan2(.60 * math.cos(a), -.76 * math.sin(a)))
        w.append(b("LowerTorso", (x, .76, z), (.30, .40, .08), BIEL if i % 2 else SKORA, r=(0, ob, 0)))
        w.append(b("LowerTorso", (x * 1.02, .60, z * 1.02), (.30, .10, .09), ZL, r=(0, ob, 0)))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        # naramienniki: dwie łuski i okrągła zapinka
        w += [b(k + "UpperArm", (.92 * s, 1.80, 0), (.70, .22, .82), ZL, r=(0, 0, -16 * s), f=.05), b(k + "UpperArm", (1.02 * s, 1.63, 0), (.60, .18, .74), ZL2, r=(0, 0, -20 * s)),
              b(k + "UpperArm", (1.06 * s, 1.50, 0), (.50, .10, .66), CZERW)]
        w += [b(T, (.56 * s, 1.78, .60), (.30, .30, .12), ZL3), b(T, (.56 * s, 1.78, .64), (.24, .24, .12), JASNE, r=(0, 0, 45))]
        # karwasze i nagolenniki
        w += [b(k + "LowerArm", (.86 * s, 1.24, 0), (.58, .30, .58), ZL, f=.03), b(k + "LowerArm", (.86 * s, 1.40, 0), (.64, .09, .64), JASNE), b(k + "LowerArm", (.86 * s, 1.09, 0), (.64, .09, .64), ZL2)]
        w += [b(k + "LowerLeg", (.30 * s, .34, .26), (.50, .34, .14), ZL), b(k + "LowerLeg", (.30 * s, .50, .02), (.62, .08, .64), JASNE)]
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    # peleryna: fałdy w dwóch czerwieniach, złote brzegi, na plecach słońce, na dole złota lamówka i wieniec
    for i, (dl, sz) in enumerate(CZLONY):
        k, n = "Peleryna%d" % (i + 1), 6
        for j in range(n):
            x = (j - (n - 1) / 2) * sz / n
            w.append(b(k, (x, HAK[1] - dl / 2, HAK[2] - (.04 if j % 2 else -.01)), (sz / n + .01, dl + .03, .10), CZERW if j % 2 else CZERW2))
        w.append(b(k, (0, HAK[1] - dl / 2, HAK[2] + .055), (sz - .05, dl + .02, .03), BIEL))
        for s in (1, -1):
            w.append(b(k, (s * (sz / 2 + .01), HAK[1] - dl / 2, HAK[2] - .02), (.12, dl + .03, .15), ZL if i % 2 else JASNE))
        if i == 3:
            w.append(b(k, (0, HAK[1] - dl - .02, HAK[2] - .02), (sz + .12, .13, .16), ZL))
            for j in range(-4, 5):  # listki lauru nad lamówką
                w.append(b(k, (j * .22, HAK[1] - dl + .15, HAK[2] - .10), (.20, .09, .05), JASNE, r=(0, 0, 32 if j % 2 else -32)))
    # słońce leży na członach 2 i 3: każdy kawałek trafia do swojego członu, żeby peleryna mogła się zginać
    for c in slonce("Peleryna2", 0, HAK[1] - .44, HAK[2] - .115, .50, -1):
        if c["p"][1] < HAK[1] - CZLONY[1][0]:
            c["kosc"] = "Peleryna3"
            c["p"] = (c["p"][0], c["p"][1] + CZLONY[1][0], c["p"][2])
        w.append(c)
    for c in w:
        if max(c["s"]) < .9:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("rydwan", "rydwan_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, CZLONY, HAK)
