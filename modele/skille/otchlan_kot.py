# -*- coding: utf-8 -*-
"""Strzelec Abyss Breaker: bryły rudego kota gracza (model bez zmian) i strój władcy gwiezdnego morza:
czarny kubrak ze złotem i białą pianą na kołnierzu, na głowie mały kot-wieloryb, a peleryna zwęża się i kończy ogonem wieloryba (zapowiedź całego strzału).
python -B modele/skille/otchlan_kot.py  → zrodla/pojedynek/Ataki/otchlan/DaneKota.luau. Zapis jak w lew_kot.py (przód postaci: +Z, w grze −Z).
Wielorybek („Korona”) i człony peleryny to osobne kości: wielorybek może się zsunąć, pelerynę układa Kot.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

CZARNY, CZARNY2, ZLOTY, ZLOTY2, JASNY = "20203E", "14142A", "FFC22E", "E68A12", "FFE9A6"
NIEB, NIEB2, NIEB3, BLEKIT, MIETA, BIEL, BIEL2, ROZ = "3A62EC", "2B3CC0", "1E2470", "6FA4FF", "7CF0E8", "F6F4FF", "CFD6F6", "FF8FB4"
PRZEMALUJ = {"Koszulka": CZARNY, "Koszulka rabek": ZLOTY2, "Rekaw": CZARNY, "Spodenki": CZARNY2, "Nogawka": CZARNY2}
BEZ = {"Dekolt"}
CZLONY = [(.48, 1.52), (.46, 1.30), (.44, 1.04), (.44, .80)]  # człon peleryny: długość, szerokość
HAK = (0, 1.80, -.62)  # zawias peleryny na plecach


def stozek(kosc, p, s, c, gora, r=(0, 0, 0)):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=s, c=c, m="zwykly", gora=gora)


def wielorybek():
    K, w = "Korona", []
    w.append(b(K, (0, 3.70, .02), (1.16, .52, 1.20), NIEB, f=.10))  # głowa i grzbiet
    w.append(b(K, (0, 3.92, -.02), (.80, .16, .92), BLEKIT, f=.05))
    w.append(b(K, (0, 3.50, .08), (1.20, .22, 1.18), BIEL, f=.06))  # biały brzuch
    w.append(b(K, (0, 3.66, .64), (.20, .13, .10), ROZ))  # nos
    w.append(b(K, (0, 4.02, .10), (.20, .08, .20), ZLOTY, r=(0, 45, 0)))  # gwiazda na czole
    w.append(b(K, (0, 4.02, .10), (.20, .08, .20), JASNY))
    for s in (1, -1):
        w.append(b(K, (.34 * s, 3.74, .625), (.27, .27, .06), CZARNY2))  # oczy
        w.append(b(K, (.34 * s, 3.74, .645), (.20, .20, .05), ZLOTY))
        w.append(b(K, (.33 * s, 3.73, .668), (.10, .18, .04), CZARNY2))
        w.append(b(K, (.37 * s, 3.79, .682), (.06, .06, .03), BIEL))
        w.append(stozek(K, (.40 * s, 4.10, .16), (.34, .36, .20), NIEB2, (.06, .06), r=(0, 0, -14 * s)))  # kocie uszy
        w.append(stozek(K, (.40 * s, 4.07, .25), (.18, .22, .05), ROZ, (.03, .03), r=(0, 0, -14 * s)))
        w.append(b(K, (.76 * s, 3.52, .02), (.46, .10, .34), NIEB2, r=(0, 18 * s, -24 * s), f=.02))  # płetwy
    # ogonek w górę i dwa płaty
    w.append(b(K, (0, 3.74, -.70), (.56, .36, .42), NIEB, r=(20, 0, 0), f=.05))
    w.append(b(K, (0, 3.98, -.96), (.30, .46, .26), NIEB2, r=(-24, 0, 0), f=.03))
    for s in (1, -1):
        w.append(b(K, (.24 * s, 4.28, -1.06), (.46, .24, .16), NIEB, r=(-16, 0, 30 * s), f=.02))
        w.append(b(K, (.50 * s, 4.45, -1.10), (.26, .18, .14), BIEL, r=(-16, 0, 42 * s), f=.02))
    return w


def stroj():
    w = wielorybek()
    # kołnierz-fala: biała piana na granatowym brzegu
    for x, z, sz, ob, wy in ((0, -.92, .92, 0, .46), (.66, -.76, .62, -38, .42), (-.66, -.76, .62, 38, .42), (1.00, -.30, .60, -78, .32), (-1.00, -.30, .60, 78, .32)):
        w.append(b("UpperTorso", (x, 1.70 + wy / 2, z), (sz, wy, .12), NIEB2, r=(0, ob, 0)))
        w.append(b("UpperTorso", (x * 1.01, 1.73 + wy, z * 1.01), (sz + .04, .16, .22), BIEL, r=(0, ob, 0), f=.04))
        w.append(b("UpperTorso", (x * 1.05, 1.60 + wy, z * 1.05), (sz * .5, .12, .16), BIEL2, r=(0, ob, 0), f=.03))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.60 * s, 1.87, .10), (.46, .12, .92), BIEL, f=.03))
        w.append(b("UpperTorso", (.385 * s, 1.875, .10), (.07, .14, .94), ZLOTY))
        w.append(b("UpperTorso", (.46 * s, 1.72, .57), (.28, .28, .10), ZLOTY2, r=(0, 0, 45), f=.04))
        w.append(b("UpperTorso", (.46 * s, 1.72, .60), (.18, .18, .10), JASNY, r=(0, 0, 45)))
        w.append(b("UpperTorso", (.24 * s, 1.24, .55), (.36, .09, .05), ZLOTY, r=(0, 0, -26 * s)))  # płaty złotego ogona na piersi
        w.append(b(k + "UpperArm", (.86 * s, 1.55, 0), (.60, .07, .60), ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.20, 0), (.56, .20, .56), CZARNY))
        w.append(b(k + "LowerArm", (.86 * s, 1.08, 0), (.62, .11, .62), BIEL, f=.03))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .08, .64), ZLOTY))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .09, .05), "7A3410", r=(0, 0, 15 * s)))
    w.append(b("UpperTorso", (0, 1.38, .55), (.13, .44, .05), ZLOTY))
    w.append(b("LowerTorso", (0, .99, 0), (1.53, .13, 1.18), ZLOTY, f=.02))
    w.append(b("LowerTorso", (0, .98, .62), (.22, .22, .08), JASNY, r=(0, 0, 45)))
    # peleryna: grzbiet wieloryba, ciemniejszy środek z gwiazdami, białe boki, na dole dwa płaty ogona
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        y = HAK[1] - dl / 2
        for j in range(3):
            q = sz / 3
            w.append(b(k, (HAK[0] + (j - 1) * q, y, HAK[2] - (.04 if j == 1 else -.005)), (q + .01, dl + .03, .10), NIEB2 if j == 1 else NIEB))
        w.append(b(k, (HAK[0], y, HAK[2] + .055), (sz - .05, dl + .02, .03), NIEB3))
        for s in (1, -1):
            w.append(b(k, (HAK[0] + s * (sz / 2 + .02), y, HAK[2] - .01), (.10, dl + .03, .14), BIEL))
    for i, x, y, q, c in ((0, -.42, .20, .15, ZLOTY), (0, .16, .30, .11, JASNY), (0, .50, .14, .09, MIETA), (1, -.14, .12, .17, ZLOTY), (1, .34, .26, .11, JASNY), (1, -.40, .34, .09, MIETA), (2, .10, .16, .14, ZLOTY), (2, -.22, .32, .10, JASNY)):
        for r in (0, 45):  # ośmioramienne gwiazdki
            w.append(b("Peleryna%d" % (i + 1), (HAK[0] + x, HAK[1] - y, HAK[2] - (.10 if r else .095)), (q, q, .05), c, r=(0, 0, r)))
    k = "Peleryna4"
    for s in (1, -1):  # płaty ogona: schodki coraz dalej na bok i w dół
        for j, (x, y, a, h) in enumerate(((.26, .40, .50, .34), (.62, .50, .40, .34), (.94, .62, .34, .30), (1.20, .76, .24, .24))):
            w.append(b(k, (HAK[0] + s * x, HAK[1] - y, HAK[2] - .02), (a, h, .14), NIEB if j % 2 else NIEB2, f=.02))
            w.append(b(k, (HAK[0] + s * x, HAK[1] - y - h / 2, HAK[2] - .02), (a + .02, .09, .17), BIEL))
        w.append(b(k, (HAK[0] + s * 1.35, HAK[1] - .80, HAK[2] - .02), (.10, .22, .17), BIEL))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    staw["Korona"] = staw["Head"]
    for i in range(len(CZLONY)):
        staw["Peleryna%d" % (i + 1)] = HAK
    siatki, kolory = {}, {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + stroj():
        kol = kolory.setdefault(PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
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
    out = ["-- Wygenerowane przez modele/skille/otchlan_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {",
           "\tczlony = { %s }, -- długości członów peleryny" % ", ".join("%g" % c[0] for c in CZLONY), "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in [("Korona", "Head")] + [("Peleryna%d" % (i + 1), "UpperTorso") for i in range(len(CZLONY))]:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "otchlan", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
