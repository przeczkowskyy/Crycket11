# -*- coding: utf-8 -*-
"""Strzelec High Noon: bryły rudego kota gracza (model bez zmian) i strój z banera: brązowy kapelusz z szerokim, zawiniętym rondem i złotą gwiazdą
(kość „Korona”: odlatuje przy golu i zjeżdża na oczy przy obronie), czerwone ponczo ze złotymi frędzlami, pas z gwiazdą, brązowe buty i mankiety; koniec chusty to kości Peleryna1–4.
python -B modele/skille/poludnie_kot.py  → zrodla/pojedynek/Ataki/poludnie/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import b, stozek, zapisz  # noqa: E402

BR, BR2, BR3, BR4 = "8A5230", "6E3E26", "52301F", "A86A3E"
CZERW, CZERW2, CZERW3 = "D6332E", "A8202C", "7A1626"
ZL, ZL2, JASNE = "FFC63C", "E8952A", "FFE68A"
PRZEMALUJ = {"Koszulka": "4A2C24", "Koszulka rabek": BR2, "Rekaw": CZERW2, "Spodenki": "3A4470", "Nogawka": "3A4470"}
CZLONY = [(.46, .86), (.44, .98), (.42, 1.10), (.36, 1.20)]  # koniec chusty: długość, szerokość
HAK = (0, 1.86, -.60)


def gwiazda(k, p, r, c, gl=.10):  # pięć ramion z klocków
    w = [b(k, p, (r * .9, r * .9, gl), c, r=(0, 0, 45))]
    for i in range(5):
        a = math.tau * i / 5
        w.append(stozek(k, (p[0] + math.sin(a) * r * .75, p[1] + math.cos(a) * r * .75, p[2]), (r * .62, r * .95, gl * .9), c, (.03, .03), r=(0, 0, -math.degrees(a))))
    return w


def kapelusz():
    K, w = "Korona", []
    # rondo: szeroka tarcza z klocków, boki zawinięte do góry, przód i tył lekko w dół
    n = 7
    for i in range(n):
        x = (i - 3) * .52
        gl = 2.55 - .16 * abs(i - 3) ** 1.6
        y = 3.40 + (.03, .03, .13, .42)[abs(i - 3)]
        w.append(b(K, (x, y, .04), (.54, .15, gl), BR if i % 2 else BR2, r=(0, 0, (0, 0, 12, 34)[abs(i - 3)] * (1 if x > 0 else -1)), f=.03))
    for s in (1, -1):
        w.append(b(K, (0, 3.35, s * 1.30 + .04), (1.5, .13, .22), BR3, r=(14 * s, 0, 0), f=.02))
        w.append(b(K, (1.80 * s, 3.98, .02), (.14, .20, 1.55), BR4, r=(0, 0, 20 * s), f=.02))
    # główka z zagnieceniem
    w += [b(K, (0, 3.72, -.02), (1.56, .56, 1.44), BR, f=.08), b(K, (0, 4.10, -.04), (1.36, .34, 1.22), BR, f=.07)]
    for s in (1, -1):
        w.append(b(K, (.40 * s, 4.34, -.04), (.46, .24, 1.10), BR4, r=(0, 0, -10 * s), f=.05))
    w += [b(K, (0, 3.56, -.02), (1.64, .20, 1.52), BR3, f=.03), b(K, (0, 3.56, .755), (.9, .10, .03), ZL2)]
    w += gwiazda(K, (0, 3.78, .78), .27, ZL, .12) + [b(K, (0, 3.78, .85), (.16, .16, .05), JASNE, r=(0, 0, 45))]
    return w


def stroj():
    T, w = "UpperTorso", kapelusz()
    n = 12  # ponczo: dwa pierścienie płatów i złote frędzle na dole
    for i in range(n):
        a = math.tau * (i + .5) / n
        ob = -math.degrees(math.atan2(.84 * math.cos(a), -1.04 * math.sin(a)))
        x, z = math.cos(a), math.sin(a)
        w.append(b(T, (.80 * x, 1.84, .64 * z), (.50, .26, .30), CZERW if i % 2 else CZERW2, r=(0, ob, 0), f=.06))
        przod = max(0, z)
        y = 1.60 - .12 * przod
        w.append(b(T, (1.02 * x, y, .82 * z), (.60, .40, .20), CZERW2 if i % 2 else CZERW, r=(0, ob, 0), f=.04))
        w.append(b(T, (1.10 * x, y - .19, .90 * z), (.60, .09, .20), ZL if i % 2 else JASNE, r=(0, ob, 0)))
        for q in (-1, 1):
            aa = a + q * .12
            w.append(b(T, (1.12 * math.cos(aa), y - .32, .92 * math.sin(aa)), (.13, .20, .10), ZL2 if q > 0 else ZL, r=(0, ob, 0)))
    w += [b(T, (0, 1.90, .70), (.42, .30, .22), CZERW, r=(0, 0, 45), f=.04), b(T, (0, 1.90, .80), (.20, .20, .10), ZL, r=(0, 0, 45))]  # węzeł z klamrą
    w += [b("LowerTorso", (0, .99, 0), (1.56, .20, 1.20), BR3, f=.02), b("LowerTorso", (0, .99, .60), (.56, .46, .10), ZL2, f=.03)]
    w += gwiazda("LowerTorso", (0, .99, .67), .15, JASNE, .06)
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w += [b(k + "UpperArm", (.88 * s, 1.60, -.02), (.66, .30, .70), CZERW, r=(0, 0, -10 * s), f=.05), b(k + "UpperArm", (.90 * s, 1.42, -.02), (.69, .09, .73), ZL, r=(0, 0, -10 * s))]
        w += [b(k + "LowerArm", (.86 * s, 1.12, 0), (.60, .26, .60), BR2, f=.03), b(k + "LowerArm", (.86 * s, 1.12, .31), (.12, .12, .04), ZL)]
        w += [b(k + "LowerLeg", (.30 * s, .30, .0), (.66, .30, .70), BR2, f=.04), b(k + "LowerLeg", (.30 * s, .45, .0), (.70, .09, .74), BR4)]
        w.append(b("Head", (.42 * s, 3.00, .79), (.46, .12, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    for i, (dl, sz) in enumerate(CZLONY):  # powiewający koniec chusty
        k = "Peleryna%d" % (i + 1)
        for j in range(3):
            x = (j - 1) * sz / 3
            w.append(b(k, (x, HAK[1] - dl / 2, HAK[2] - (.04 if j % 2 else -.01)), (sz / 3 + .01, dl + .03, .11), CZERW if j % 2 else CZERW2))
        w.append(b(k, (0, HAK[1] - dl / 2, HAK[2] + .06), (sz - .05, dl + .02, .03), CZERW3))
        for s in (1, -1):
            w.append(b(k, (s * (sz / 2), HAK[1] - dl / 2, HAK[2] - .02), (.10, dl + .03, .15), ZL if i % 2 else ZL2))
        if i == 3:
            w.append(b(k, (0, HAK[1] - dl, HAK[2] - .02), (sz + .10, .10, .16), ZL))
            for j in range(-2, 3):
                w.append(b(k, (j * .25, HAK[1] - dl - .14, HAK[2] - .02), (.12, .22, .10), ZL2 if j % 2 else JASNE))
    for c in w:
        if max(c["s"]) < .9:
            c["f"] = 0
    return w


if __name__ == "__main__":
    zapisz("poludnie", "poludnie_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, CZLONY, HAK)
