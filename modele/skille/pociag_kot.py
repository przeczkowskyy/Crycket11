# -*- coding: utf-8 -*-
"""Strzelec Bullet Express: bryły rudego kota gracza (model bez zmian) i strój zawiadowcy z banera: czapka z czerwonym otokiem i złotą głową kota,
granatowy dwurzędowy mundur ze złotymi guzikami i paskami na rękawach, czerwony krawat, a w prawej łapie zielony lizak do odprawiania pociągów.
python -B modele/skille/pociag_kot.py  → zrodla/pojedynek/Ataki/pociag/DaneKota.luau. Zapis jak w lod_kot.py (przód postaci: +Z, w grze −Z).
Czapka („Korona”) i lizak („Lizak”) to osobne kości: czapka podskakuje i zsuwa się na oczy, lizak znika w siłowaniu."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

GRAN, GRAN2, CZERN, ZLOTY, ZLOTY2, JASNY = "2B2F66", "1D2048", "14142E", "FFC22E", "E68A12", "FFE9A6"
CZERW, CZERW2, BIEL, SZARY, ZIEL, ZIEL2, DREWNO = "E22A3C", "A81838", "FAF7FF", "D6D3EC", "35C46A", "1E8C4E", "C98648"
PRZEMALUJ = {"Koszulka": GRAN, "Koszulka rabek": GRAN2, "Rekaw": GRAN, "Spodenki": GRAN2, "Nogawka": GRAN2}
BEZ = {"Dekolt"}


def czapka():
    K, w = "Korona", []
    w.append(b(K, (0, 3.50, .04), (1.50, .30, 1.44), CZERW, f=.04))  # czerwony otok
    w.append(b(K, (0, 3.37, .04), (1.54, .08, 1.48), ZLOTY))
    w.append(b(K, (0, 3.64, .04), (1.54, .06, 1.48), ZLOTY2))
    w.append(b(K, (0, 3.84, .02), (1.86, .38, 1.80), GRAN, r=(-7, 0, 0), f=.12))  # szerokie denko, wyżej z przodu
    w.append(b(K, (0, 4.02, -.02), (1.50, .14, 1.44), GRAN2, r=(-7, 0, 0), f=.05))
    w.append(b(K, (0, 3.35, .92), (1.30, .09, .56), CZERN, r=(16, 0, 0), f=.03))  # daszek
    w.append(b(K, (0, 3.33, 1.17), (1.22, .07, .08), ZLOTY2, r=(16, 0, 0)))
    # złota głowa kota zamiast godła
    w.append(b(K, (0, 3.66, .90), (.46, .34, .10), ZLOTY, f=.03))
    for s in (1, -1):
        w.append(b(K, (.15 * s, 3.87, .90), (.15, .16, .09), ZLOTY, r=(0, 0, 45)))
        w.append(b(K, (.11 * s, 3.68, .955), (.07, .09, .03), CZERN))
    w.append(b(K, (0, 3.58, .955), (.08, .05, .03), CZERW))
    return w


def lizak():
    K, w = "Lizak", []
    x, y, z = -.86, .90, .02  # dłoń prawej łapy; trzonek idzie do przodu, tarcza na końcu, przodem do góry dłoni
    w.append(b(K, (x, y, z + .52), (.13, .13, 1.10), BIEL))
    w.append(b(K, (x, y, z + .10), (.17, .17, .22), CZERW))
    for r in (0, 45):
        w.append(b(K, (x, y, z + 1.44), (.86, .14, .86), BIEL, r=(0, r, 0)))
        w.append(b(K, (x, y, z + 1.44), (.68, .19, .68), ZIEL, r=(0, r, 0)))
    for s in (1, -1):  # odcisk łapki po obu stronach
        w.append(b(K, (x, y + .10 * s, z + 1.36), (.30, .03, .24), BIEL))
        for dx, dz in ((-.20, .18), (0, .27), (.20, .18)):
            w.append(b(K, (x + dx, y + .10 * s, z + 1.40 + dz), (.13, .03, .14), BIEL))
    return w


def stroj():
    w = czapka() + lizak()
    U = "UpperTorso"
    w.append(b(U, (0, 1.62, .54), (.50, .40, .06), BIEL))  # koszula
    w.append(b(U, (0, 1.72, .59), (.17, .14, .07), CZERW2, f=.02))  # krawat
    w.append(b(U, (0, 1.50, .585), (.15, .34, .05), CZERW))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(U, (.33 * s, 1.60, .57), (.24, .50, .07), GRAN2, r=(0, 0, -24 * s), f=.02))  # klapy ze złotym brzegiem
        w.append(b(U, (.215 * s, 1.60, .585), (.05, .50, .06), ZLOTY, r=(0, 0, -24 * s)))
        for y in (1.36, 1.17):  # dwa rzędy guzików
            w.append(b(U, (.25 * s, y, .575), (.12, .12, .06), ZLOTY, f=.02))
        w.append(b(U, (.66 * s, 1.85, .02), (.42, .10, .66), GRAN2, f=.03))  # naramienniki
        w.append(b(U, (.66 * s, 1.91, .02), (.34, .05, .58), ZLOTY))
        w.append(b(k + "UpperArm", (.92 * s, 1.72, 0), (.56, .10, .66), ZLOTY2, f=.03))
        for y in (1.18, 1.06):
            w.append(b(k + "LowerArm", (.86 * s, y, 0), (.60, .06, .60), ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.27, 0), (.56, .14, .56), GRAN2))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .07, .64), CZERW2))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .09, .05), "7A3410", r=(0, 0, 15 * s)))
    # sznur od gwizdka
    for x, y in ((.44, 1.62), (.50, 1.52), (.46, 1.42)):
        w.append(b(U, (x, y, .62), (.07, .12, .05), ZLOTY, r=(0, 0, 20 if x > .45 else -20)))
    w.append(b(U, (.40, 1.33, .64), (.16, .11, .10), JASNY, f=.02))
    w.append(b("LowerTorso", (0, .99, 0), (1.53, .13, 1.18), CZERN, f=.02))
    w.append(b("LowerTorso", (0, .99, .60), (.24, .18, .06), ZLOTY))
    # rozcięte poły munduru z tyłu
    for s in (1, -1):
        w.append(b("LowerTorso", (.37 * s, .78, -.57), (.68, .40, .08), GRAN, r=(-8, 0, 2 * s), f=.02))
        w.append(b("LowerTorso", (.37 * s, .59, -.60), (.70, .06, .10), ZLOTY2, r=(-8, 0, 2 * s)))
    w.append(b(U, (0, 1.22, -.56), (.62, .10, .05), GRAN2))
    for s in (1, -1):
        w.append(b(U, (.25 * s, 1.22, -.59), (.11, .11, .05), ZLOTY))
    return w


def zapisz(id_, stroj_, dodatkowe, przemaluj, bez, komentarz):
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    for n, r in dodatkowe:
        staw[n] = staw[r]
    siatki, kolory = {}, {}
    for c in [c for c in d["czesci"] if c["n"] not in bez] + stroj_:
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
    out = ["-- Wygenerowane przez modele/skille/%s_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie." % id_,
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy. " + komentarz, "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in dodatkowe:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", id_, "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    zapisz("pociag", stroj(), [("Korona", "Head"), ("Lizak", "RightHand")], PRZEMALUJ, BEZ, "Korona to czapka zawiadowcy.")
