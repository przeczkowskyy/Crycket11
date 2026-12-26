# -*- coding: utf-8 -*-
"""Strzelec Prism Overdrive: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój z banera:
biała bluza karate bez rękawów z tęczą na skos (z przodu i na plecach), srebrne naramienniki, opaski i pas z kwadratową klamrą.
python -B modele/skille/pryzmat_kot.py  → zrodla/pojedynek/Ataki/pryzmat/DaneKota.luau. Bryły i zapis wspólne z lod_kot.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

BIEL, KREM, CIEN, SREBRO, SREBRO2, STAL = "FBFAFF", "F1EFFC", "D5D3EE", "C6CAE8", "E6E9FA", "8E93C4"
TECZA = ["F5384E", "FF8C1A", "FFD422", "46C64A", "24ABF7", "B054F0"]
PRZEMALUJ = {"Koszulka": BIEL, "Koszulka rabek": KREM, "Spodenki": KREM, "Nogawka": KREM}
BEZ = {"Rekaw", "Dekolt"}


def pasek(z, i, x0, x1, y0, y1, kat, w, od):
    """jeden pas tęczy: skośna wstęga przycięta do prostokąta bluzy, zapisana jako płaska bryła na wielokącie"""
    c, s = math.cos(math.radians(kat)), math.sin(math.radians(kat))
    p = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    for zn, gr in ((1, od - i * w), (-1, -(od - (i + 1) * w))):  # odległość w poprzek pasa: −x·s + y·c
        q = []
        for (ax, ay), (bx, by) in zip(p, p[1:] + p[:1]):
            da, db = gr - zn * (-ax * s + ay * c), gr - zn * (-bx * s + by * c)
            if da >= 0:
                q.append((ax, ay))
            if (da >= 0) != (db >= 0):
                t = da / (da - db)
                q.append((ax + (bx - ax) * t, ay + (by - ay) * t))
        p = q
    return dict(k="wielokat", n="Strój", kosc="UpperTorso", p=(0, 0, z), r=(0, 0, 0), s=(1, 1, 1), c=TECZA[i], m="zwykly", pkt=p, gr=.03) if len(p) > 2 else None


def stroj():
    w = []
    for z, zn in ((.545, 1), (-.545, -1)):  # tęcza: tył kotka widać z kamery gracza przez cały rozbieg, więc na plecach jest taka sama
        for i in range(6):
            w.append(pasek(z, i, -.67, .67, 1.08, 1.86, 40 * zn, .108, 1.47 * math.cos(math.radians(40)) + .324))
    # kołnierz bluzy: dwie skośne listwy z przodu, szeroka z tyłu
    for s in (1, -1):
        w.append(b("UpperTorso", (.21 * s, 1.74, .50), (.15, .46, .16), KREM if s > 0 else CIEN, r=(0, 0, -38 * s), f=.03))
    w.append(b("UpperTorso", (0, 1.88, -.30), (.98, .13, .62), KREM, f=.04))
    # pas z klamrą, a pod nim poły bluzy
    w.append(b("LowerTorso", (0, 1.00, 0), (1.56, .17, 1.21), SREBRO, f=.03))
    w.append(b("LowerTorso", (0, 1.00, .62), (.36, .27, .07), SREBRO2, f=.02))
    w.append(b("LowerTorso", (0, 1.00, .665), (.19, .12, .03), STAL))
    w.append(b("LowerTorso", (0, .99, -.64), (.30, .22, .14), SREBRO2, f=.04))  # węzeł z tyłu: z niego wiszą końce pasa (Kot.luau)
    w.append(b("LowerTorso", (0, .80, 0), (1.46, .26, 1.12), BIEL, f=.04))
    w.append(b("LowerTorso", (.20, .78, .575), (.05, .24, .03), CIEN, r=(0, 0, 14)))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(k + "UpperArm", (.86 * s, 1.75, 0), (.64, .30, .64), SREBRO, f=.08))  # naramiennik z dwóch płytek
        w.append(b(k + "UpperArm", (.89 * s, 1.60, 0), (.62, .13, .66), SREBRO2, f=.04))
        w.append(b(k + "LowerArm", (.86 * s, 1.17, 0), (.54, .24, .54), SREBRO2, f=.05))  # opaska
        w.append(b(k + "LowerArm", (.86 * s, 1.17, 0), (.56, .07, .56), STAL, f=.02))
        w.append(b(k + "UpperLeg", (.30 * s, .47, 0), (.63, .09, .65), CIEN, f=.02))
        w.append(b("Head", (.42 * s, 3.03, .79), (.46, .10, .05), "6A2C12", r=(0, 0, 23 * s)))  # zdecydowane brwi
    return [x for x in w if x]


def ksztalt(c):
    if c["k"] != "wielokat":
        return bryla(c)
    n, p = len(c["pkt"]), c["pkt"]
    v = [(x, y, z * c["gr"]) for z in (-1, 1) for x, y in p]
    return v, [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki, kolory = {}, {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + stroj():
        kol = kolory.setdefault(PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = ksztalt(c)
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
    out = ["-- Wygenerowane przez modele/skille/pryzmat_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "pryzmat", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
