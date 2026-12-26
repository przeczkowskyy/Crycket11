# -*- coding: utf-8 -*-
"""Strzelec Kraken Crush: bryły rudego kota gracza (model bez zmian) i strój kapitana z banera: granatowy płaszcz ze złotem i bordową podszewką,
żabot, złote epolety, dwurogi kapelusz z kotwicą i czerwona chusta z długimi końcami.
python -B modele/skille/kraken_kot.py  → zrodla/pojedynek/Ataki/kraken/DaneKota.luau. Zapis jak w lod_kot.py (przód postaci: +Z, w grze −Z).
Kapelusz („Korona”) i człony poły płaszcza to osobne kości: kapelusz może się zsunąć, połę układa Kot.luau. `zapisz` bierze stąd też wir_kot.py."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

GRANAT, GRANAT2, GRANAT3, ZLOTY, ZLOTY2, JASNY = "2A2C58", "1E1F44", "14142E", "FFC22E", "E08A14", "FFE9A6"
BORDO, BORDO2, CZERW, CZERW2, BIEL, BIEL2 = "9C1C3C", "6E1230", "E8343C", "B81E34", "FBF7FF", "D4D2EE"
PRZEMALUJ = {"Koszulka": GRANAT, "Koszulka rabek": GRANAT2, "Rekaw": GRANAT, "Spodenki": BIEL2, "Nogawka": BIEL2}
BEZ = {"Dekolt"}
CZLONY = [(.40, 1.36), (.40, 1.48), (.38, 1.62), (.34, 1.78)]  # człon poły: długość, szerokość
HAK = (0, 1.70, -.60)


def kapelusz():
    K, w = "Korona", []
    # chusta pod kapeluszem i jej dwa końce z tyłu po lewej
    w.append(b(K, (0, 3.28, 0), (1.80, .20, 1.60), CZERW, f=.03))
    w.append(b(K, (0, 3.18, .795), (1.72, .06, .03), CZERW2))
    w.append(b(K, (-.86, 3.22, -.60), (.26, .28, .26), CZERW2, r=(0, 0, 12), f=.05))
    for (x, y, z, dl, r) in ((-1.12, 3.20, -.78, .50, -14), (-1.50, 3.06, -.90, .42, -34), (-1.04, 2.98, -.86, .44, -52), (-1.24, 2.66, -.96, .36, -68)):
        w.append(b(K, (x, y, z), (dl, .22, .08), CZERW if x < -1.1 else CZERW2, r=(0, 24, -r)))
    # denko i dwa podniesione boki: schodki coraz węższe ku górze, złoty brzeg; uszy wystają pomiędzy nimi
    w.append(b(K, (0, 3.55, -.06), (1.10, .42, .92), GRANAT2, f=.04))
    for z, zn in ((.62, 1), (-.70, -1)):
        for x, y, sx, sy in ((0, 3.52, 2.36, .34), (0, 3.78, 1.94, .24), (0, 3.99, 1.34, .22), (0, 4.16, .74, .16)):
            w.append(b(K, (x, y, z), (sx, sy, .17), GRANAT if zn > 0 else GRANAT2))
            w.append(b(K, (x, y + sy / 2 + .02, z), (sx + .04, .08, .22), ZLOTY))
            for s in (1, -1):
                w.append(b(K, (s * (sx / 2 + .01), y, z), (.09, sy + .10, .22), ZLOTY if y > 3.6 else ZLOTY2))
        w.append(b(K, (0, 3.36, z), (2.44, .08, .22), ZLOTY2))
    # kotwica
    z = .72
    for x, y, sx, sy, r in ((0, 3.78, .09, .46, 0), (0, 3.90, .28, .08, 0), (0, 3.56, .30, .08, 0), (.17, 3.62, .18, .08, 48), (-.17, 3.62, .18, .08, -48), (0, 4.04, .17, .09, 0)):
        w.append(b(K, (x, y, z), (sx, sy, .05), JASNY if y > 4 else ZLOTY, r=(0, 0, r)))
    return w


def stroj():
    w = kapelusz()
    # stojący kołnierz i klapy, żabot
    for x, z, sz, ob in ((0, -.80, .86, 0), (.60, -.64, .60, -40), (-.60, -.64, .60, 40), (.90, -.16, .60, -80), (-.90, -.16, .60, 80)):
        w.append(b("UpperTorso", (x, 1.86, z), (sz, .34, .11), GRANAT2, r=(0, ob, 0)))
        w.append(b("UpperTorso", (x * 1.01, 2.03, z * 1.01), (sz + .03, .07, .16), ZLOTY, r=(0, ob, 0)))
    for i, (y, sx) in enumerate(((1.80, .34), (1.66, .46), (1.52, .38), (1.38, .28))):
        w.append(b("UpperTorso", (0, y, .60 + .02 * (i % 2)), (sx, .15, .12), BIEL if i % 2 == 0 else BIEL2, f=.03))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.42 * s, 1.52, .56), (.30, .62, .08), BORDO, r=(0, 0, 9 * s)))
        w.append(b("UpperTorso", (.27 * s, 1.50, .575), (.06, .66, .08), ZLOTY, r=(0, 0, 9 * s)))
        for y in (1.62, 1.42, 1.22):
            w.append(b("UpperTorso", (.52 * s, y, .61), (.11, .11, .05), ZLOTY))
        # epolet: złota tarcza i frędzle
        w.append(b(k + "UpperArm", (.88 * s, 1.89, 0), (.62, .11, .66), ZLOTY, f=.03))
        w.append(b(k + "UpperArm", (.92 * s, 1.95, 0), (.34, .06, .40), JASNY))
        for z in (-.24, 0, .24):
            w.append(b(k + "UpperArm", (1.18 * s, 1.76, z), (.08, .20, .15), ZLOTY2 if z else ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.22, 0), (.62, .22, .62), BORDO, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.35, 0), (.65, .06, .65), ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.07, 0), (.52, .10, .52), BIEL, f=.03))
        w.append(b(k + "UpperLeg", (.30 * s, .47, 0), (.62, .09, .64), GRANAT2))
        w.append(b("LowerTorso", (.52 * s, .74, .06), (.44, .42, 1.12), GRANAT, r=(0, 0, 7 * s)))  # boki płaszcza
        w.append(b("LowerTorso", (.55 * s, .52, .06), (.47, .07, 1.16), ZLOTY, r=(0, 0, 7 * s)))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .09, .05), "7A3410", r=(0, 0, 16 * s)))
    w.append(b("LowerTorso", (0, 1.00, 0), (1.50, .15, 1.16), GRANAT3, f=.02))
    w.append(b("LowerTorso", (0, 1.00, .60), (.32, .24, .07), ZLOTY, f=.03))
    w.append(b("LowerTorso", (0, 1.00, .635), (.16, .10, .03), GRANAT3))
    # tylna poła: granat z rozcięciem, złoty brzeg, bordo od środka
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        y = HAK[1] - dl / 2
        for s in (1, -1):
            q = sz / 2 - (.03 if i > 0 else 0)
            w.append(b(k, (HAK[0] + s * (sz / 2 - q / 2), y, HAK[2]), (q, dl + .03, .09), GRANAT if i % 2 else GRANAT2))
            w.append(b(k, (HAK[0] + s * (sz / 2 - q / 2), y, HAK[2] + .055), (q - .04, dl + .02, .03), BORDO if i % 2 else BORDO2))
            w.append(b(k, (HAK[0] + s * (sz / 2 + .01), y, HAK[2] - .01), (.08, dl + .03, .13), ZLOTY))
            if i == 3:
                w.append(b(k, (HAK[0] + s * (sz / 2 - q / 2), HAK[1] - dl, HAK[2] - .01), (q + .04, .09, .13), ZLOTY))
            if i in (0, 1):
                w.append(b(k, (HAK[0] + s * .30, y, HAK[2] - .07), (.12, .12, .05), ZLOTY))
    return w


def zapisz(folder, plik, stroj, przemaluj, bez, czlony, hak):
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    staw["Korona"] = staw["Head"]
    for i in range(len(czlony)):
        staw["Peleryna%d" % (i + 1)] = hak
    siatki, kolory = {}, {}
    for c in [c for c in d["czesci"] if c["n"] not in bez] + stroj:
        kol = kolory.setdefault(przemaluj.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault(c["kosc"], ([], []))
        baza, o = len(g[0]), staw[c["kosc"]]
        for q in v:
            w = [c["p"][i] - o[i] + sum(R[i][j] * q[j] for j in range(3)) for i in range(3)]
            g[0].append((round(-w[0] * 1000), round(w[1] * 1000), round(-w[2] * 1000)))
        sr = [sum(q[i] for q in g[0][baza:]) / len(v) for i in range(3)]
        for s in sc:
            P = [g[0][baza + i] for i in s]
            a, e = [P[1][i] - P[0][i] for i in range(3)], [P[2][i] - P[0][i] for i in range(3)]
            n = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
            if sum(n[i] * (sum(q[i] for q in P) / len(P) - sr[i]) for i in range(3)) < 0:
                s = tuple(reversed(s))
            g[1].extend((baza + s[0] + 1, baza + s[i] + 1, baza + s[i + 1] + 1, kol) for i in range(1, len(s) - 1))
    out = ["-- Wygenerowane przez modele/skille/%s z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie." % plik,
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {",
           "\tczlony = { %s }, -- długości członów z tyłu" % ", ".join("%g" % c[0] for c in czlony), "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in [("Korona", "Head")] + [("Peleryna%d" % (i + 1), "UpperTorso") for i in range(len(czlony))]:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", folder, "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    zapisz("kraken", "kraken_kot.py", stroj(), PRZEMALUJ, BEZ, CZLONY, HAK)
