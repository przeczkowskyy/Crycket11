# -*- coding: utf-8 -*-
"""Kotek-bramkarz obrony „Temple Bellkeeper”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + zbroja strażnika świątynnego dzwonu:
bordowy hełm ze złotym rantem, osłoną karku i złotą kocią główką na czole, naramienniki i fartuch z płytek, śliwkowe rękawy, jasne rękawice i buty.

    python -B modele/skille/dzwon_bramkarz.py   # zapisuje zrodla/pojedynek/Obrony/dzwon/DaneBramkarza.luau
Układ jak w Roblox (przód −Z), wierzchołki względem stawu kości. Bryły rysuje `bryla` z paszcza_bramkarz.py."""
import math, os, sys

sys.dont_write_bytecode = True
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, REPO)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from paszcza_bramkarz import b as _b, bryla  # noqa: E402
from swiat.postacie import koty_wg_rzutow as KW  # noqa: E402
from swiat.postacie.biblioteka.postac import macierz_obrotu  # noqa: E402

WINO, WINO2, WINO3 = "A82440", "821A34", "5C1228"
ZLOTO, ZLOTO2, JASNY = "F2B03C", "C07C28", "FFDC84"
SLIWA, SLIWA2, SLIWA3 = "5A3A7C", "44295F", "301C46"
KOSC, KOSC2, KRESKA, JADE = "F6EEE6", "D2C4CE", "3A1C22", "3CC888"
PRZEMALUJ = {"Koszulka": SLIWA2, "Koszulka rabek": SLIWA3, "Rekaw": SLIWA, "Spodenki": SLIWA3, "Nogawka": SLIWA2, "Lapa": KOSC2, "Lapa przod": KOSC}
O = (0, 0, 0)


def b(kosc, p, s, c, r=O, f=0.0, m="zwykly"):
    return _b("blok", "Strój", kosc, p, r, s, c, m, f)


def plytki(w, kosc, x, y, z, szer, gl, ile, wys, r=O, rosnie=.05):
    """rząd zachodzących na siebie płytek zbroi, od góry; pod ostatnią złoty rant. Pochylenie r liczy się wokół górnego brzegu."""
    a = math.radians(r[2])
    for i in range(ile):
        d = wys * (i + .5)
        w.append(b(kosc, (x + d * math.sin(a), y - d * math.cos(a), z), (szer + rosnie * i, wys * .94, gl + rosnie * i), (WINO, WINO2)[i % 2], r=r))
    d = wys * ile + .045
    w.append(b(kosc, (x + d * math.sin(a), y - d * math.cos(a), z), (szer + rosnie * ile, .10, gl + rosnie * ile), ZLOTO, r=r))


def stroj():
    w = []
    t, m, g = "UpperTorso", "LowerTorso", "Head"
    # HEŁM: trzy schodki, złoty rant, daszek, z tyłu i po bokach rozchylona osłona karku
    w.append(b(g, (0, 3.36, -.02), (1.90, .36, 1.78), WINO))
    w.append(b(g, (0, 3.60, -.04), (1.58, .20, 1.46), WINO2))
    w.append(b(g, (0, 3.74, -.04), (1.04, .14, .96), WINO))
    w.append(b(g, (0, 3.84, -.04), (.34, .14, .34), ZLOTO))
    w.append(b(g, (0, 3.18, -.01), (2.00, .14, 1.88), ZLOTO))
    w.append(b(g, (0, 3.17, .98), (1.72, .10, .30), ZLOTO2, r=(12, 0, 0)))
    w.append(b(g, (0, 2.84, -.98), (1.78, .30, .12), WINO, r=(16, 0, 0)))
    w.append(b(g, (0, 2.56, -1.09), (1.98, .28, .12), WINO2, r=(24, 0, 0)))
    w.append(b(g, (0, 2.40, -1.16), (2.08, .10, .15), ZLOTO, r=(24, 0, 0)))
    for s in (1, -1):
        w.append(b(g, (1.02 * s, 2.86, -.36), (.12, .32, 1.10), WINO, r=(0, 0, 14 * s)))
        w.append(b(g, (1.12 * s, 2.57, -.42), (.12, .28, 1.24), WINO2, r=(0, 0, 22 * s)))
        w.append(b(g, (1.18 * s, 2.41, -.42), (.15, .10, 1.32), ZLOTO, r=(0, 0, 22 * s)))
        # odwinięte złote skrzydełka przy skroniach
        w.append(b(g, (1.06 * s, 3.06, .50), (.14, .44, .40), ZLOTO, r=(0, 26 * s, 10 * s)))
        w.append(b(g, (1.10 * s, 3.06, .52), (.10, .26, .22), WINO2, r=(0, 26 * s, 10 * s)))
        # złote żebra hełmu
        w.append(b(g, (.62 * s, 3.52, .36), (.10, .34, .94), ZLOTO2, r=(0, 0, -20 * s)))
        # groźne brwi i ucho w złotej ramce
        w.append(b(g, (.42 * s, 2.97, .79), (.46, .11, .05), "7A3410", r=(0, 0, 21 * s)))
        k = "Left" if s > 0 else "Right"
        # NARAMIENNIKI z płytek
        plytki(w, k + "UpperArm", .74 * s, 2.02, 0, .72, .86, 3, .17, r=(0, 0, 26 * s))
        w.append(b(k + "UpperArm", (.70 * s, 2.03, 0), (.50, .10, .66), ZLOTO, r=(0, 0, 26 * s)))
        # rękaw, karwasz ze złotym rantem
        w.append(b(k + "LowerArm", (.87 * s, 1.30, 0), (.54, .34, .56), SLIWA2))
        w.append(b(k + "LowerArm", (.87 * s, 1.17, .02), (.60, .24, .62), WINO))
        w.append(b(k + "LowerArm", (.87 * s, 1.05, .02), (.66, .08, .68), ZLOTO))
        # rękawica: dłoń, cztery palce, kciuk, na wierzchu złota łapka
        h, x = k + "Hand", .86 * s
        w.append(b(h, (x, .98, 0), (.62, .12, .60), ZLOTO2))
        w.append(b(h, (x, .73, 0), (.88, .44, .64), KOSC, f=.07))
        for q in range(4):
            w.append(b(h, (x + (q - 1.5) * .226, .41 - .02 * (q in (0, 3)), 0), (.208, .34, .52), KOSC, r=(0, 0, -7 * (q - 1.5)), f=.045))
        w.append(b(h, (x - .48 * s, .74, .06), (.22, .36, .42), KOSC, r=(0, 0, -34 * s), f=.045))
        for z in (1, -1):
            w.append(b(h, (x, .70, .335 * z), (.32, .20, .03), ZLOTO))
            for e in (-1, 0, 1):
                w.append(b(h, (x + .15 * e, .87 + (.03 if e == 0 else 0), .335 * z), (.10, .10, .03), ZLOTO))
        # nogi: fartuch z płytek na udach, getry, złote paski
        plytki(w, k + "UpperLeg", .34 * s, .92, .02, .68, .96, 3, .15, r=(0, 0, 8 * s), rosnie=.04)
        l = k + "LowerLeg"
        w.append(b(l, (.3 * s, .32, 0), (.52, .20, .54), KOSC))
        w.append(b(l, (.3 * s, .22, 0), (.55, .07, .57), ZLOTO2))
        # napierśnik: płytki po bokach
        w.append(b(t, (.735 * s, 1.36, 0), (.05, .80, .84), WINO2))
        w.append(b(t, (.44 * s, 1.88, .02), (.20, .08, 1.12), ZLOTO2))
    # złota kocia główka na czole
    z = 1.00
    w.append(b(g, (0, 3.42, z), (.62, .42, .12), ZLOTO))
    w.append(b(g, (0, 3.42, z + .03), (.50, .32, .10), JASNY))
    for s in (1, -1):
        w.append(b(g, (.22 * s, 3.68, z), (.16, .18, .10), ZLOTO))
        w.append(b(g, (.13 * s, 3.46, z + .085), (.12, .05, .02), KRESKA, r=(0, 0, 18 * s)))
        w.append(b(g, (.05 * s, 3.33, z + .085), (.08, .03, .02), KRESKA, r=(0, 0, -20 * s)))
    w.append(b(g, (0, 3.38, z + .085), (.06, .05, .02), WINO))
    # napierśnik: rzędy płytek z rantem, na środku złota łapka
    for i, (y, sz) in enumerate(((1.66, 1.16), (1.46, 1.22), (1.26, 1.28), (1.06, 1.32))):
        w.append(b(t, (0, y, .555 + .012 * i), (sz, .19, .09), (WINO, WINO2)[i % 2]))
        w.append(b(t, (0, y, -.555 - .012 * i), (sz, .19, .09), (WINO, WINO2)[i % 2]))
    w.append(b(t, (0, 1.79, .56), (1.22, .08, .12), ZLOTO))
    w.append(b(t, (0, 1.79, -.56), (1.22, .08, .12), ZLOTO))
    w.append(b(t, (0, 1.38, .62), (.34, .22, .05), ZLOTO))
    for e, y in ((-.21, 1.52), (-.075, 1.60), (.075, 1.60), (.21, 1.52)):
        w.append(b(t, (e, y, .62), (.11, .12, .05), ZLOTO))
    # pas z węzłem i środkowy fartuch
    w.append(b(m, (0, .98, 0), (1.54, .16, 1.22), ZLOTO2))
    w.append(b(m, (0, .98, .63), (.36, .24, .08), ZLOTO))
    w.append(b(m, (0, .98, .675), (.16, .12, .03), JADE))
    plytki(w, m, 0, .92, .58, .46, .08, 3, .15, rosnie=.03)
    plytki(w, m, 0, .92, -.58, .60, .08, 3, .15, rosnie=.03)
    w.append(b("TailTip", (.94, 1.17, -.82), (.31, .09, .31), ZLOTO, r=(0, -50, -18)))
    return w


def siatki_(czesci, staw, kolory):
    siatki = {}
    for c in czesci:
        kol = kolory.setdefault(c["c"] if c["m"] == "swiecacy" else PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault((c["kosc"], c["m"] == "swiecacy"), ([], []))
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
    return siatki


def zapisz(nazwa, naglowek, kosci, siatki, kolory):
    out = ["-- Wygenerowane przez modele/skille/dzwon_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {"] + naglowek + ["\tkosci = {"]
    out += ['\t\t{ "%s", "%s", %g, %g, %g },' % k for k in kosci]
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "dzwon", nazwa + ".luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print(nazwa, "siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    kol = {}
    s = siatki_(d["czesci"] + stroj(), staw, kol)
    zapisz("DaneBramkarza", [], [(k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")], s, kol)


if __name__ == "__main__":
    main()
