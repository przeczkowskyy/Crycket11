# -*- coding: utf-8 -*-
"""Strzelec Genesis Paw: bryły rudego kota gracza (model bez zmian) i strój małego stwórcy świata: biała szata ze złotem, wysoki granatowy kołnierz
z gwiazdami, broszka z galaktyką, peleryna z nocnego nieba, a za głową aureola ze złotych kostek.
python -B modele/skille/geneza_kot.py  → zrodla/pojedynek/Ataki/geneza/DaneKota.luau. Zapis jak w lew_kot.py (przód postaci: +Z, w grze −Z).
Aureola („Korona”, świeci) i człony peleryny to osobne kości: aureola może się zsunąć, pelerynę układa Kot.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

BIEL, BIEL2, ZLOTY, ZLOTY2, JASNY = "FBF6FF", "D9D2F2", "FFC22E", "E68A12", "FFE9A6"
NIEB, NIEB2, NIEB3, FIOLET, ROZ, BLEKIT = "2C3CB8", "1C2478", "11164C", "8C50F0", "FF86C8", "7CB4FF"
PRZEMALUJ = {"Koszulka": BIEL, "Koszulka rabek": ZLOTY, "Rekaw": BIEL, "Spodenki": BIEL2, "Nogawka": BIEL2}
BEZ = {"Dekolt"}
CZLONY = [(.48, 1.46), (.46, 1.70), (.44, 1.92), (.40, 2.10)]  # człon peleryny: długość, szerokość
HAK = (0, 1.80, -.62)  # zawias peleryny na plecach


def stozek(kosc, p, s, c, gora, r=(0, 0, 0)):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=s, c=c, m="zwykly", gora=gora)


def aureola():  # krąg złotych kostek za głową, na przemian duże i małe
    K, w = "Korona", []
    n, R = 16, 1.62
    for i in range(n):
        f = 2 * math.pi * i / n
        x, y = R * math.sin(f), 2.95 + R * math.cos(f)
        if y < 1.75:
            continue
        q = .34 if i == 0 else .26 if i % 2 == 0 else .12
        w.append(b(K, (x, y, -.62), (q, q, q * .8), "FFD24A" if i % 2 == 0 else "FFF0B8", r=(0, 0, 45 if i % 4 == 2 else 0)))
    return w


def stroj():
    w = aureola()
    # wysoki kołnierz: granatowe niebo od środka, złoty brzeg
    for x, z, sz, ob, wy in ((0, -.90, .92, 0, .50), (.68, -.74, .66, -38, .56), (-.68, -.74, .66, 38, .56), (1.02, -.26, .62, -72, .50), (-1.02, -.26, .62, 72, .50)):
        w.append(b("UpperTorso", (x, 1.70 + wy / 2, z), (sz, wy, .12), NIEB2, r=(0, ob, 0)))
        w.append(b("UpperTorso", (x * 1.01, 1.72 + wy, z * 1.01), (sz + .04, .12, .18), ZLOTY, r=(0, ob, 0), f=.03))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.62 * s, 1.87, .10), (.46, .12, .92), BIEL, f=.03))  # ramiona szaty
        w.append(b("UpperTorso", (.385 * s, 1.875, .10), (.07, .14, .94), ZLOTY))
        w.append(b("UpperTorso", (.42 * s, 1.68, .56), (.20, .20, .12), ZLOTY, f=.04))  # guzy, na których wisi peleryna
        w.append(b("UpperTorso", (.42 * s, 1.68, .62), (.10, .10, .06), JASNY))
        w.append(b("UpperTorso", (.52 * s, 1.30, .54), (.30, .62, .06), NIEB2))  # granatowe poły z nieba
        w.append(b("UpperTorso", (.36 * s, 1.30, .55), (.06, .62, .07), ZLOTY))
        w.append(b("UpperTorso", (.52 * s, 1.40 - .16 * s, .575), (.08, .08, .03), JASNY, r=(0, 0, 45)))
        w.append(b("LowerTorso", (.44 * s, .74, .60), (.52, .40, .06), NIEB2))
        w.append(b("LowerTorso", (.44 * s, .54, .605), (.54, .07, .08), ZLOTY))
        w.append(b("LowerTorso", (.44 * s, .76, .635), (.09, .09, .03), JASNY, r=(0, 0, 45)))
        w.append(b(k + "UpperArm", (.86 * s, 1.55, 0), (.60, .07, .60), ZLOTY))
        w.append(b(k + "LowerArm", (.86 * s, 1.18, 0), (.64, .22, .64), BIEL, f=.02))  # szeroki rękaw
        w.append(b(k + "LowerArm", (.86 * s, 1.06, 0), (.68, .08, .68), ZLOTY, f=.02))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .08, .64), ZLOTY))
    # broszka: mała galaktyka
    w.append(b("UpperTorso", (0, 1.62, .57), (.40, .40, .10), ZLOTY, r=(0, 0, 45), f=.04))
    w.append(b("UpperTorso", (0, 1.62, .62), (.32, .32, .08), NIEB3, f=.03))
    w.append(b("UpperTorso", (0, 1.62, .655), (.24, .09, .04), FIOLET, r=(0, 0, 35)))
    w.append(b("UpperTorso", (0, 1.62, .66), (.09, .22, .04), ROZ, r=(0, 0, 35)))
    w.append(b("UpperTorso", (0, 1.62, .675), (.09, .09, .04), JASNY))
    w.append(b("LowerTorso", (0, .99, 0), (1.53, .13, 1.18), ZLOTY, f=.02))
    w.append(b("LowerTorso", (0, .98, .62), (.22, .22, .08), JASNY, r=(0, 0, 45)))
    # peleryna: nocne niebo ze złotym brzegiem, rozszerza się ku dołowi
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        y = HAK[1] - dl / 2
        for j in range(3):
            q = sz / 3
            w.append(b(k, (HAK[0] + (j - 1) * q, y, HAK[2] - (.04 if j == 1 else -.005)), (q + .01, dl + .03, .10), NIEB2 if j == 1 else NIEB))
        w.append(b(k, (HAK[0], y, HAK[2] + .055), (sz - .05, dl + .02, .03), BIEL2))
        for s in (1, -1):
            w.append(b(k, (HAK[0] + s * (sz / 2 + .02), y, HAK[2] - .01), (.10, dl + .03, .14), ZLOTY))
    k, sz = "Peleryna4", CZLONY[3][1]
    for j in range(7):  # dolny brzeg w ząbki
        w.append(b(k, (HAK[0] + (j - 3) * sz / 7, HAK[1] - CZLONY[3][0] - (.05 if j % 2 else 0), HAK[2] - .01), (sz / 7 + .01, .14, .15), ZLOTY if j % 2 else ZLOTY2))
    # odcisk kociej łapy ze złota i kilka gwiazd
    for x, y, a, h, i in ((0, .30, .46, .34, 1), (-.36, .02, .20, .22, 1), (-.13, -.12, .20, .22, 1), (.13, -.12, .20, .22, 1), (.36, .02, .20, .22, 1)):
        w.append(b("Peleryna%d" % (i + 1), (HAK[0] + x, HAK[1] - y, HAK[2] - .10), (a, h, .05), ZLOTY if a > .3 else JASNY))
    for i, x, y, q, c in ((0, -.46, .16, .13, JASNY), (0, .44, .30, .15, FIOLET), (1, -.68, .22, .14, BLEKIT), (1, .66, .30, .12, JASNY), (2, .10, .16, .15, JASNY), (2, -.60, .26, .15, FIOLET), (2, .66, .10, .13, BLEKIT), (3, -.30, .14, .13, BLEKIT), (3, .46, .20, .15, JASNY), (3, -.80, .20, .11, JASNY)):
        for r in (0, 45):  # ośmioramienne gwiazdki
            w.append(b("Peleryna%d" % (i + 1), (HAK[0] + x, HAK[1] - y, HAK[2] - (.10 if r else .095)), (q, q, .05), c, r=(0, 0, r)))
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
    out = ["-- Wygenerowane przez modele/skille/geneza_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {",
           "\tczlony = { %s }, -- długości członów peleryny" % ", ".join("%g" % c[0] for c in CZLONY), "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in [("Korona", "Head")] + [("Peleryna%d" % (i + 1), "UpperTorso") for i in range(len(CZLONY))]:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if kosc == "Korona" else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "geneza", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
