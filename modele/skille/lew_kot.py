# -*- coding: utf-8 -*-
"""Strzelec Supernova Lion: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój króla z banera:
czarny kubrak ze złotymi szewronami, złote klamry i mankiety, wysoki malinowy kołnierz, korona z rubinem i peleryna z czterech członów ze znakiem słońca.
python -B modele/skille/lew_kot.py  → zrodla/pojedynek/Ataki/lew/DaneKota.luau. Bryły i zapis wspólne z lod_kot.py (przód postaci: +Z, w grze −Z).
Korona i peleryna to osobne kości: korona siedzi na głowie i może się zsunąć, człony peleryny układa Kot.luau (zawias każdego u góry, w zerze)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

CZARNY, CZARNY2, ZLOTY, ZLOTY2, JASNY = "2A2142", "1C1430", "FFC22E", "E68A12", "FFE58A"
MALINA, MALINA2, MALINA3, RUBIN, ROZ = "C21E4E", "9C1444", "6E0E3C", "FF2F6A", "FFB0C8"
PRZEMALUJ = {"Koszulka": CZARNY, "Koszulka rabek": ZLOTY2, "Rekaw": CZARNY, "Spodenki": CZARNY2, "Nogawka": CZARNY2}
BEZ = {"Dekolt"}
CZLONY = [(.48, 1.52), (.46, 1.72), (.42, 1.90), (.36, 2.06)]  # człon peleryny: długość, szerokość
HAK = (0, 1.80, -.62)  # zawias peleryny na plecach
SLONCE = ["#....#....#", ".#...#...#.", "..#.###.#..", "...#####...", "..#######..", "###########"]
SLONCE += SLONCE[-2::-1]


def kolec(kosc, p, dl, w, c, r=(0, 0, 0)):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=(w, dl, w), c=c, m="zwykly", gora=(.02, .02))


def stroj():
    w = []
    # korona: obręcz z ośmiu blaszek, zęby z klejnotami, w środku malinowy aksamit
    K = "Korona"
    w.append(b(K, (0, 3.46, 0), (.98, .20, .92), MALINA, f=.06))
    w.append(b(K, (0, 3.56, 0), (.50, .10, .48), RUBIN))
    for i in range(8):
        a = math.tau * i / 8  # 0: przód
        x, z = .57 * math.sin(a), .53 * math.cos(a)
        ob = math.degrees(a)
        w.append(b(K, (x, 3.455, z), (.47, .21, .10), ZLOTY, r=(0, ob, 0)))
        w.append(b(K, (x * 1.03, 3.365, z * 1.03), (.49, .07, .12), ZLOTY2, r=(0, ob, 0)))
        dl = .46 if i == 0 else .34 if i % 2 == 0 else .26
        w.append(dict(k="ostroslup", n="Strój", kosc=K, p=(x, 3.555 + dl / 2, z), r=(0, ob, 0), s=(.34, dl, .10), c=ZLOTY if i % 2 == 0 else JASNY, m="zwykly", gora=(.06, .06)))
        w.append(b(K, (x, 3.56 + dl, z), (.12, .12, .12), RUBIN if i % 2 == 0 else ROZ, r=(0, ob, 0)))
        if i % 2 == 0:
            q = .19 if i == 0 else .13
            w.append(b(K, (x * 1.12, 3.50, z * 1.12), (q, q, .06), RUBIN, r=(0, ob, 45)))
    # wysoki kołnierz za głową i na barkach: malina ze złotym brzegiem
    for x, z, sz, ob, wy in ((0, -.92, .92, 0, .62), (.66, -.76, .62, -38, .56), (-.66, -.76, .62, 38, .56), (1.00, -.30, .60, -78, .44), (-1.00, -.30, .60, 78, .44)):
        w.append(b("UpperTorso", (x, 1.70 + wy / 2, z), (sz, wy, .12), MALINA2, r=(0, ob, 0)))
        w.append(b("UpperTorso", (x * 1.01, 1.72 + wy, z * 1.01), (sz + .04, .09, .16), ZLOTY, r=(0, ob, 0)))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.60 * s, 1.87, .10), (.46, .12, .92), MALINA, f=.03))  # pasy peleryny przez ramiona
        w.append(b("UpperTorso", (.385 * s, 1.875, .10), (.07, .14, .94), ZLOTY))
        w.append(b("UpperTorso", (.46 * s, 1.72, .57), (.30, .30, .10), ZLOTY2, f=.04))  # klamry
        w.append(b("UpperTorso", (.46 * s, 1.72, .60), (.20, .20, .10), ZLOTY))
        w.append(b("UpperTorso", (.44 * s, 1.75, .645), (.08, .08, .03), JASNY))
        for y, c in ((1.50, ZLOTY), (1.28, ZLOTY2)):  # szewrony
            w.append(b("UpperTorso", (.20 * s, y, .55), (.46, .10, .05), c, r=(0, 0, 32 * s)))
        w.append(b(k + "UpperArm", (.86 * s, 1.55, 0), (.60, .07, .60), ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.18, 0), (.56, .22, .56), CZARNY))
        w.append(b(k + "LowerArm", (.86 * s, 1.08, 0), (.60, .09, .60), ZLOTY))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .08, .64), ZLOTY))
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "7A3410", r=(0, 0, 24 * s)))  # groźne brwi króla
    w.append(b("LowerTorso", (0, .99, 0), (1.53, .13, 1.18), ZLOTY, f=.02))
    w.append(b("LowerTorso", (0, .98, .60), (.30, .24, .08), ZLOTY2))
    w.append(b("LowerTorso", (0, .98, .65), (.15, .15, .04), RUBIN, r=(0, 0, 45)))
    # peleryna: pionowe fałdy w dwóch tonach, złote boki i dół, na plecach słońce z pikseli
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        n = 7
        for j in range(n):
            x = (j - (n - 1) / 2) * sz / n
            w.append(b(k, (HAK[0] + x, HAK[1] - dl / 2, HAK[2] - (.035 if j % 2 else -.01)), (sz / n + .01, dl + .03, .10), MALINA if j % 2 else MALINA2))
        w.append(b(k, (HAK[0], HAK[1] - dl / 2, HAK[2] + .055), (sz - .05, dl + .02, .03), MALINA3))
        for s in (1, -1):
            w.append(b(k, (HAK[0] + s * (sz / 2 + .02), HAK[1] - dl / 2, HAK[2] - .02), (.11, dl + .03, .15), ZLOTY))
        if i == 3:
            w.append(b(k, (HAK[0], HAK[1] - dl - .02, HAK[2] - .02), (sz + .15, .12, .16), ZLOTY))
        if i < 2:
            q = .068
            for r, l in enumerate(SLONCE[:6] if i == 0 else SLONCE[6:]):
                a = 0
                while a < 11:
                    if l[a] == "#":
                        e = a
                        while e < 11 and l[e] == "#":
                            e += 1
                        w.append(b(k, (HAK[0] + ((a + e) / 2 - 5.5) * q, HAK[1] - (.055 if i == 0 else 0) - (r + .5) * q, HAK[2] - .105), ((e - a) * q, q + .002, .05), ZLOTY if 1 < (r if i == 0 else 4 - r) else JASNY))
                        a = e
                    else:
                        a += 1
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
    out = ["-- Wygenerowane przez modele/skille/lew_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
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
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lew", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
