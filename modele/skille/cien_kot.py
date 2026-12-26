# -*- coding: utf-8 -*-
"""Strzelec Shadow Swarm: bryły rudego kota gracza (model bez zmian) i strój ninja z banera: czarny kubrak na zakładkę ze srebrną gwiazdką, siatkowe rękawy,
srebrne naramienniki i karwasze, fioletowy pas z węzłem i fioletowy szal (dwa długie końce szala to klocki z Kot.luau).
python -B modele/skille/cien_kot.py  → zrodla/pojedynek/Ataki/cien/DaneKota.luau. Przód postaci: +Z, w grze −Z. zapisz() bierze stąd także pixel_kot.py."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

CZARNY, CZARNY2, CZARNY3, FIOL, FIOL2, FIOL3, SREBRO, SREBRO2, SIATKA = "2A2244", "1B1530", "3A3060", "9A3CF0", "7424C8", "5414A0", "D8DCEC", "9AA0C0", "6E6890"
PRZEMALUJ = {"Koszulka": CZARNY, "Koszulka rabek": CZARNY2, "Rekaw": CZARNY, "Spodenki": CZARNY2, "Nogawka": CZARNY2}


def stroj():
    w = []
    N = 14  # szal na szyi: dwa rzędy fałd
    for r, (y, rx, rz, g) in enumerate(((1.88, .92, .86, .26), (1.70, .98, .84, .20))):
        for i in range(N):
            a = 2 * math.pi * (i + .5 * r) / N
            x, z = rx * math.cos(a), rz * math.sin(a)
            w.append(b("UpperTorso", (x, y - .05 * math.sin(a), z), (.46, g, .24), (FIOL, FIOL, FIOL2)[(i + r) % 3], r=(0, -math.degrees(math.atan2(rz * math.cos(a), -rx * math.sin(a))), 0), f=.05))
    w.append(b("UpperTorso", (.26, 1.80, -.92), (.40, .34, .22), FIOL2, r=(0, 0, 10), f=.06))  # węzeł z tyłu
    # kubrak na zakładkę: dwa ukośne brzegi, srebrna gwiazdka z czterema ramionami
    for s, z in ((-1, .575), (1, .56)):
        w.append(b("UpperTorso", (.14 * s, 1.36, z), (.13, .78, .05), CZARNY3, r=(0, 0, 34 * s)))
    for r in (0, 90):
        w.append(b("UpperTorso", (.36, 1.40, .60), (.30, .10, .05), SREBRO, r=(0, 0, r + 20)))
    w.append(b("UpperTorso", (.36, 1.40, .625), (.12, .12, .05), CZARNY2, r=(0, 0, 20)))
    w.append(b("UpperTorso", (0, 1.36, -.575), (.95, .70, .05), CZARNY3))  # tył kubraka: znak cienia, dwa skośne oczy
    for s in (1, -1):
        w.append(b("UpperTorso", (.24 * s, 1.40, -.61), (.34, .13, .04), FIOL, r=(0, 0, 24 * s)))
        w.append(b("UpperTorso", (.20 * s, 1.37, -.62), (.16, .09, .05), "F0DCFF", r=(0, 0, 24 * s)))
    # pas z węzłem i dwoma końcami
    w.append(b("LowerTorso", (0, 1.02, 0), (1.56, .24, 1.22), FIOL2, f=.03))
    w.append(b("LowerTorso", (0, 1.09, 0), (1.58, .07, 1.24), FIOL, f=.02))
    w.append(b("LowerTorso", (0, 1.02, .64), (.30, .28, .14), FIOL, f=.05))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("LowerTorso", (.12 * s, .76, .66), (.17, .40, .07), FIOL if s > 0 else FIOL2, r=(-6, 0, 14 * s)))
        w.append(b(k + "UpperArm", (.90 * s, 1.72, 0), (.70, .15, .74), SREBRO, r=(0, 0, -12 * s), f=.04))  # naramiennik z dwóch blach
        w.append(b(k + "UpperArm", (.96 * s, 1.60, 0), (.62, .12, .70), SREBRO2, r=(0, 0, -12 * s), f=.03))
        for y in (1.46, 1.36):  # siatka na rękawie
            w.append(b(k + "UpperArm", (.86 * s, y, 0), (.575, .035, .575), SIATKA))
        w.append(b(k + "LowerArm", (.86 * s, 1.19, 0), (.60, .24, .60), SREBRO2, f=.03))
        w.append(b(k + "LowerArm", (.86 * s, 1.19, 0), (.63, .08, .63), SREBRO))
        w.append(b(k + "LowerArm", (.86 * s, 1.05, 0), (.57, .07, .57), FIOL2))
        w.append(b(k + "UpperLeg", (.30 * s, .50, 0), (.60, .08, .62), FIOL2))
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .11, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi z banera
    return w


def zapisz(atak, plik, elementy, przemaluj, bez=(), dodatkowe=()):
    """dodatkowe kości: (nazwa, rodzic, staw w układzie postaci). Zapis taki sam jak w lod_kot.py."""
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    for n, _, s in dodatkowe:
        staw[n] = staw[s] if isinstance(s, str) else s
    siatki, kolory = {}, {}
    for c in [c for c in d["czesci"] if c["n"] not in bez] + elementy:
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
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r, _ in dodatkowe:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", atak, "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print(atak, "siatek", len(siatki), "trojkatow", sum(len(t) for _, t in siatki.values()), "znakow", os.path.getsize(cel))


if __name__ == "__main__":
    zapisz("cien", "cien_kot.py", stroj(), PRZEMALUJ, bez={"Dekolt"})
