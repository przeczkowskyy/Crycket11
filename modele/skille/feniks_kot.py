# -*- coding: utf-8 -*-
"""Strzelec Phoenix Flare: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój z banera:
karminowa kurtka mistrza kung-fu ze złotymi zapięciami, stójką i mankietami, czarny pas ze złotą klamrą, naramienniki ze złotych piór, na plecach złoty feniks.
python -B modele/skille/feniks_kot.py  → zrodla/pojedynek/Ataki/feniks/DaneKota.luau. Bryły i zapis wspólne z lod_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

KARMIN, KARMIN2, WINO, CZARNY, ZLOTO, ZLOTO2, JASNY, BRAZ = "B41E30", "8E142C", "3A0E22", "24101E", "FFC224", "F09410", "FFE890", "C8660E"
PRZEMALUJ = {"Koszulka": KARMIN, "Koszulka rabek": KARMIN2, "Rekaw": KARMIN, "Spodenki": WINO, "Nogawka": WINO}
BEZ = {"Dekolt"}  # kurtka jest zapięta pod szyję
ZNAK = [".#.........#.", "##....#....##", "###..##...###", "#####.#.#####", ".###########.", "..#########..", "....#####....", "...#.###.#...", "..#..#.#..#.."]  # feniks z pikseli


def pioro(kosc, p, dl, w, c, r, gr=.10):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=(w, dl, gr), c=c, m="zwykly", gora=(.05, .05))


def stroj():
    w = []
    # złoty feniks na plecach: tył kotka widać z kamery gracza przez cały rozbieg
    sk, y0 = .098, 1.76
    for i, l in enumerate(ZNAK):
        for a in range(len(l)):
            if l[a] == "#" and (a == 0 or l[a - 1] != "#"):
                n = len(l[a:]) - len(l[a:].lstrip("#"))
                w.append(b("UpperTorso", (sk * (a + n / 2 - len(l) / 2), y0 - sk * (i + .5), -.545), (sk * n, sk, .05), JASNY if i < 2 else ZLOTO if i < 6 else ZLOTO2))
    # przód: złota listwa i trzy zapięcia z węzełkami
    w.append(b("UpperTorso", (0, 1.44, .545), (.07, .80, .04), ZLOTO2))
    for y in (1.26, 1.44, 1.62):
        w.append(b("UpperTorso", (0, y, .565), (.46, .060, .05), ZLOTO))
        w.append(b("UpperTorso", (0, y, .580), (.12, .12, .06), JASNY))
        for s in (1, -1):
            w.append(b("UpperTorso", (.23 * s, y, .570), (.10, .11, .05), ZLOTO2))
    # stójka, pas z klamrą i poły kurtki ze złotym brzegiem
    w.append(b("UpperTorso", (0, 1.86, .30), (.96, .12, .54), ZLOTO, f=.03))
    w.append(b("UpperTorso", (0, 1.82, -.40), (.96, .14, .38), ZLOTO, f=.03))
    w.append(b("LowerTorso", (0, 1.02, 0), (1.54, .18, 1.19), CZARNY, f=.02))
    w.append(b("LowerTorso", (0, 1.02, .61), (.32, .24, .07), ZLOTO, f=.02))
    w.append(b("LowerTorso", (0, 1.02, .645), (.14, .12, .04), CZARNY))
    for x, sz in ((-.42, .60), (.42, .60)):
        w.append(b("LowerTorso", (x, .74, .555), (sz, .42, .08), KARMIN))
        w.append(b("LowerTorso", (x, .55, .560), (sz + .02, .08, .10), ZLOTO))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("LowerTorso", (.735 * s, .74, 0), (.08, .42, 1.06), KARMIN2))
        w.append(b("LowerTorso", (.740 * s, .55, 0), (.10, .08, 1.08), ZLOTO))
        w.append(b(k + "LowerArm", (.86 * s, 1.27, 0), (.60, .24, .60), KARMIN, f=.03))  # szeroki mankiet
        w.append(b(k + "LowerArm", (.86 * s, 1.14, 0), (.66, .10, .66), ZLOTO, f=.03))
        w.append(b(k + "UpperLeg", (.30 * s, .47, 0), (.62, .07, .64), ZLOTO2, f=.02))
        w.append(b("Head", (.42 * s, 3.03, .79), (.46, .10, .05), "7A3410", r=(0, 0, 23 * s)))  # zdecydowane brwi, jak na banerze
        # naramiennik: dwa rzędy złotych piór, dolne dłuższe
        for z, dl, kat, y, c in ((-.34, .62, -112, 1.60, ZLOTO2), (-.10, .74, -100, 1.62, ZLOTO), (.14, .70, -92, 1.63, ZLOTO2), (.36, .56, -84, 1.62, ZLOTO), (-.24, .50, -86, 1.76, JASNY), (.02, .56, -76, 1.79, ZLOTO), (.27, .48, -70, 1.77, JASNY)):
            a = math.radians(kat)
            w.append(pioro("UpperTorso", ((.62 - dl / 2 * math.sin(a)) * s, y + dl / 2 * math.cos(a), z), dl, .27, c, (0, 0, kat * s), gr=.24))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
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
    out = ["-- Wygenerowane przez modele/skille/feniks_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "feniks", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
