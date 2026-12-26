# -*- coding: utf-8 -*-
"""Strzelec Silent Lotus: bryły rudego kota gracza (model bez zmian) i biały płaszcz z banera: złote lamówki, szerokie rękawy, pas z węzłem, długi tren.
python -B modele/skille/lotos_kot.py  → zrodla/pojedynek/Ataki/lotos/DaneKota.luau. Zapis jak w otchlan_kot.py (przód postaci: +Z, w grze −Z).
Spódnica płaszcza („Spodnica”) i człony trenu („Peleryna1”–„4”) to osobne kości: spódnicę Kot.luau skraca i poszerza, gdy kotek klęka."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

BIEL, BIEL2, LILA, LILA2, ZLOTO, ZLOTO2, JASNY, MROK, CZERW = "FFFDF8", "EFE9F6", "D6CCEA", "B9ACD8", "F0B63C", "C4841C", "FFE6A0", "2A2238", "D2283C"
PRZEMALUJ = {"Koszulka": BIEL, "Koszulka rabek": BIEL2, "Rekaw": BIEL, "Spodenki": BIEL2, "Nogawka": LILA}
BEZ = {"Dekolt"}
CZLONY = [(.52, 1.50), (.50, 1.72), (.52, 1.96), (.56, 2.20)]  # człon trenu: długość, szerokość
HAK = (0, 1.78, -.60)  # zawias trenu na plecach


def trapez(kosc, p, dol, gora, wys, c, r=(0, 0, 0)):  # bryła rozszerzana ku dołowi: dol i gora = (x, z)
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=(dol[0], wys, dol[1]), c=c, m="zwykly", gora=gora)


def stroj():
    w, T, S = [], "UpperTorso", "Spodnica"
    w.append(b(T, (0, 1.70, .52), (.44, .34, .06), MROK))  # ciemna koszula pod szyją
    for s in (1, -1):
        w.append(b(T, (.30 * s, 1.60, .565), (.22, .66, .08), BIEL2, r=(0, 0, -27 * s)))
        w.append(b(T, (.20 * s, 1.56, .585), (.10, .70, .08), ZLOTO, r=(0, 0, -27 * s)))  # złoty brzeg klap
        w.append(b(T, (.66 * s, 1.88, 0), (.62, .12, 1.16), BIEL, r=(0, 0, -10 * s), f=.03))  # szerokie ramiona
        w.append(b(T, (.96 * s, 1.81, 0), (.10, .13, 1.18), ZLOTO, r=(0, 0, -10 * s)))
    w.append(b(T, (0, 1.90, -.50), (.96, .16, .22), ZLOTO, f=.03))  # kołnierz z tyłu
    # pas: dwa złota, węzeł i dwa chwosty
    w.append(b(T, (0, 1.10, 0), (1.56, .22, 1.20), ZLOTO, f=.02))
    w.append(b(T, (0, 1.10, 0), (1.58, .07, 1.22), ZLOTO2))
    w.append(b(T, (0, 1.10, .64), (.26, .26, .14), JASNY, f=.04))
    for s in (1, -1):
        w.append(b(T, (.24 * s, 1.14, .65), (.26, .17, .10), ZLOTO, r=(0, 0, 18 * s), f=.03))
        w.append(b(S, (.11 * s, .78, .70), (.07, .40, .06), ZLOTO2))
        w.append(b(S, (.11 * s, .54, .71), (.13, .18, .11), JASNY))
        k = "Left" if s > 0 else "Right"
        # rękaw: coraz szerszy, u dołu złoty rąbek; łapa wystaje
        w.append(b(k + "UpperArm", (.87 * s, 1.52, 0), (.64, .34, .66), BIEL, f=.03))
        w.append(trapez(k + "LowerArm", (.88 * s, 1.24, -.02), (.80, 1.02), (.62, .66), .42, BIEL))
        w.append(b(k + "LowerArm", (.88 * s, 1.03, -.02), (.84, .10, 1.06), ZLOTO))
        w.append(b(k + "LowerArm", (.88 * s, .97, -.02), (.66, .04, .86), LILA2))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .08, .05), "7A3410", r=(0, 0, 9 * s)))  # spokojne brwi
    # spódnica: rozszerza się do ziemi, z przodu rozcięcie ze złotym brzegiem
    w.append(trapez(S, (0, .59, 0), (1.92, 1.62), (1.46, 1.10), .72, BIEL))
    w.append(b(S, (0, .25, 0), (1.98, .12, 1.68), ZLOTO))
    w.append(b(S, (0, .345, 0), (1.93, .05, 1.63), LILA))
    w.append(trapez(S, (0, .61, .07), (.40, 1.62), (.16, 1.12), .66, LILA))
    for s in (1, -1):
        w.append(b(S, (.15 * s, .60, .705), (.07, .70, .08), ZLOTO, r=(19, 0, 9 * s)))
        w.append(b(S, (.62 * s, .57, .70), (.05, .56, .04), LILA, r=(19, 0, 8 * s)))  # fałdy
    # tren: biały, w środku fałdy, po bokach i u dołu złoto; na plecach mały czerwony płatek (jedyny czerwony ślad na stroju)
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        y = HAK[1] - dl / 2
        for j in range(5):
            q = sz / 5
            w.append(b(k, (HAK[0] + (j - 2) * q, y, HAK[2] - (.045 if j % 2 else 0)), (q + .01, dl + .03, .10), BIEL if j % 2 else BIEL2))
        w.append(b(k, (HAK[0], y, HAK[2] + .055), (sz - .05, dl + .02, .03), LILA))
        for s in (1, -1):
            w.append(b(k, (HAK[0] + s * (sz / 2 + .03), y, HAK[2] - .01), (.10, dl + .03, .15), ZLOTO))
    w.append(b("Peleryna4", (HAK[0], HAK[1] - .56, HAK[2] - .01), (2.34, .13, .17), ZLOTO, f=.02))
    for x, y, a, h, c in ((0, .16, .16, .12, CZERW), (0, .28, .30, .16, CZERW), (0, .42, .24, .14, "A81A30")):
        w.append(b("Peleryna1", (HAK[0] + x, HAK[1] - y, HAK[2] - .11), (a, h, .05), c))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    staw["Spodnica"] = staw["LowerTorso"]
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
    out = ["-- Wygenerowane przez modele/skille/lotos_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {",
           "\tczlony = { %s }, -- długości członów trenu" % ", ".join("%g" % c[0] for c in CZLONY), "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in [("Spodnica", "LowerTorso")] + [("Peleryna%d" % (i + 1), "UpperTorso") for i in range(len(CZLONY))]:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lotos", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trojkatow", sum(len(t) for _, t in siatki.values()), "znakow", os.path.getsize(cel))


if __name__ == "__main__":
    main()
