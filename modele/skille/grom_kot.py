# -*- coding: utf-8 -*-
"""Strzelec Thunder Pounce: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój z banera:
granatowa koszulka bez rękawów z żółtą błyskawicą na piersi i na plecach, żółte lamówki, opaski i pas, sterczące żółte kępki sierści.
python -B modele/skille/grom_kot.py  → zrodla/pojedynek/Ataki/grom/DaneKota.luau. Bryły i zapis wspólne z lod_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

GRANAT, GRANAT2, ZOLTY, ZOLTY2, JASNY, FUTRO = "2A2150", "1D1740", "FFC61A", "FF9F12", "FFE98A", "F28A2E"
PRZEMALUJ = {"Koszulka": GRANAT, "Koszulka rabek": ZOLTY, "Spodenki": GRANAT2, "Nogawka": GRANAT2}
BEZ = {"Rekaw", "Dekolt"}  # koszulka nie ma rękawów, a dekolt rysuje lamówka
ZNAK = ["..###", ".###.", "###..", "#####", "..##.", ".##..", "##..."]  # błyskawica z pikseli


def kolec(kosc, p, dl, w, c, r):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=(w, dl, w), c=c, m="zwykly", gora=(.02, .02))


def stroj():
    w = []
    # błyskawica na piersi i większa na plecach: tył kotka widać z kamery gracza przez cały rozbieg
    for z, sk, y0, s in ((.545, .070, 1.745, 1), (-.545, .112, 1.79, -1)):
        for i, l in enumerate(ZNAK):
            for a in range(5):
                if l[a] == "#" and (a == 0 or l[a - 1] != "#"):
                    n = len(l[a:]) - len(l[a:].lstrip("#"))
                    w.append(b("UpperTorso", (-s * sk * (a + n / 2 - 2.5), y0 - sk * (i + .5), z), (sk * n, sk, .05), ZOLTY if i < 4 else ZOLTY2))
    # lamówki: dekolt, ramiona, pas ze sprzączką, boki spodenek
    w.append(b("UpperTorso", (0, 1.86, .30), (.92, .09, .52), ZOLTY, f=.03))
    w.append(b("UpperTorso", (0, 1.80, -.40), (.92, .10, .36), ZOLTY, f=.03))
    w.append(b("LowerTorso", (0, .99, 0), (1.52, .13, 1.17), ZOLTY2, f=.02))
    w.append(b("LowerTorso", (0, .97, .60), (.34, .22, .06), JASNY))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.70 * s, 1.52, 0), (.08, .74, .62), ZOLTY, f=.02))  # otwór na rękę
        w.append(b(k + "LowerArm", (.86 * s, 1.15, 0), (.54, .20, .54), ZOLTY, f=.04))  # opaska na nadgarstku
        w.append(b(k + "LowerArm", (.86 * s, 1.15, 0), (.56, .06, .56), GRANAT))
        w.append(b(k + "UpperLeg", ((.30 + .295) * s, .64, 0), (.03, .28, .20), ZOLTY))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .08, .64), ZOLTY, f=.02))
        w.append(b("Head", (.42 * s, 3.03, .79), (.44, .095, .05), "7A3410", r=(0, 0, 21 * s)))  # zdecydowane brwi
        for y, dl, kat, z, c in ((2.74, .30, -62, -.02, FUTRO), (2.48, .42, -80, .06, ZOLTY), (2.20, .36, -104, .02, FUTRO), (2.00, .28, -122, .08, ZOLTY)):  # sterczące policzki
            w.append(kolec("Head", ((.83 + dl / 2 * math.sin(math.radians(-kat))) * s, y + dl / 2 * math.cos(math.radians(kat)), z), dl, .30, c, (0, 0, kat * s)))
    for x, dl, kat, c in ((-.20, .30, 20, FUTRO), (.02, .44, -4, ZOLTY), (.23, .28, -24, FUTRO)):  # czub nad czołem
        w.append(kolec("Head", (x - dl / 2 * math.sin(math.radians(kat)), 3.34 + dl / 2 * math.cos(math.radians(kat)), .42), dl, .26, c, (0, 0, kat)))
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
    out = ["-- Wygenerowane przez modele/skille/grom_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "grom", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
