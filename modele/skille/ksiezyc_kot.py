# -*- coding: utf-8 -*-
"""Strzelec Moonfall Howl: bryły rudego kota gracza (model bez zmian) i strój z banera: granatowy kaptur z wilczym łbem (pysk nad czołem, żółte oczy, kły, uszy na kocich uszach),
biały futrzany kołnierz, medalion z księżycem, ciemny kubrak i niebieska peleryna z futrem na dole.
python -B modele/skille/ksiezyc_kot.py  → zrodla/pojedynek/Ataki/ksiezyc/DaneKota.luau. Zapis jak w lew_kot.py (przód postaci: +Z, w grze −Z).
Kaptur to kość „Korona”: może zjechać na oczy. Człony peleryny układa Kot.luau. zapisz() przyda się też innym strojom."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402

NIEB, NIEB2, NIEB3, JASNY = "3D5FC6", "2A4296", "1A2A66", "6E90EC"
FUTRO, FUTRO2, FUTRO3 = "F6F3FF", "D4CCEE", "A99CD0"
CZARNY, KIEL, ZLOTY, ZLOTY2, KSIEZYC, ROZ = "14183A", "FFFBEE", "FFC63C", "DE8A1C", "FFEBB4", "C78BB0"
PRZEMALUJ = {"Koszulka": NIEB3, "Koszulka rabek": NIEB2, "Rekaw": NIEB2, "Spodenki": "161D48", "Nogawka": "161D48"}
CZLONY = [(.48, 1.56), (.46, 1.78), (.42, 1.98), (.36, 2.14)]  # człon peleryny: długość, szerokość
HAK = (0, 1.80, -.62)


def stozek(kosc, p, s, c, gora=(.03, .03), r=(0, 0, 0)):
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=s, c=c, m="zwykly", gora=gora)


def kaptur():
    K, w = "Korona", []
    w.append(b(K, (0, 3.45, -.06), (1.86, .30, 1.62), NIEB, f=.08))  # czapa
    w.append(b(K, (0, 3.60, -.12), (1.20, .16, 1.30), JASNY, f=.05))
    w.append(b(K, (0, 2.72, -.83), (1.84, 1.60, .24), NIEB2, f=.07))  # tył
    for i, (y, x, sz) in enumerate(((3.30, 0, .9), (2.95, .45, .7), (2.95, -.45, .7), (2.55, 0, .8), (2.25, .5, .6), (2.25, -.5, .6))):  # kudły na karku
        w.append(stozek(K, (x, y - .22, -1.02), (sz, .62, .26), NIEB if i % 2 else JASNY, (.08, .06), r=(172, 0, 0)))
    for s in (1, -1):
        w.append(b(K, (.93 * s, 2.80, -.30), (.18, 1.30, 1.00), NIEB, f=.05))  # boki
        w.append(b(K, (.96 * s, 2.35, -.42), (.18, .60, .60), NIEB2, r=(12, 0, 0), f=.05))
        for i, (y, z, a) in enumerate(((3.20, .42, .40), (2.86, .36, .36), (2.54, .30, .38), (2.22, .22, .34))):  # futro wokół twarzy
            w.append(b(K, (.95 * s, y, z), (.24, a, .30), FUTRO if i % 2 == 0 else FUTRO2, r=(10, 0, 4 * s), f=.06))
        # uszy wilka obejmują uszy kota
        w.append(stozek(K, (.86 * s, 3.74, -.19), (.90, 1.10, .74), NIEB, r=(0, 0, -20 * s)))
        w.append(stozek(K, (.855 * s, 3.66, .20), (.56, .74, .06), FUTRO2, r=(0, 0, -20 * s)))
        w.append(stozek(K, (.85 * s, 3.58, .235), (.30, .46, .04), ROZ, r=(0, 0, -20 * s)))
        # oczy: żółte, ukośne, pod ciemną brwią
        w.append(b(K, (.50 * s, 3.64, .76), (.40, .24, .12), CZARNY, r=(0, 0, 16 * s), f=.02))
        w.append(b(K, (.49 * s, 3.63, .81), (.28, .14, .08), ZLOTY, r=(0, 0, 16 * s)))
        w.append(b(K, (.45 * s, 3.62, .845), (.08, .13, .04), CZARNY, r=(0, 0, 16 * s)))
        w.append(b(K, (.50 * s, 3.77, .80), (.48, .10, .16), NIEB2, r=(0, 0, 22 * s)))
        # policzki pyska i kły
        w.append(b(K, (.27 * s, 3.38, 1.12), (.40, .20, .56), FUTRO, f=.05))
        w.append(stozek(K, (.36 * s, 3.19, 1.30), (.13, .28, .13), KIEL, r=(180, 0, 0)))
        w.append(stozek(K, (.62 * s, 3.22, .90), (.12, .22, .12), KIEL, r=(180, 0, 0)))
        w.append(b(K, (.13 * s, 3.60, 1.44), (.07, .08, .03), JASNY))
    w.append(b(K, (0, 3.34, .82), (1.62, .18, .22), FUTRO, f=.06))  # futrzany brzeg nad czołem
    w.append(b(K, (0, 3.52, 1.00), (.80, .30, .72), NIEB, f=.06))  # pysk
    w.append(b(K, (0, 3.68, .92), (.44, .12, .70), JASNY, f=.04))
    w.append(b(K, (0, 3.60, 1.36), (.40, .24, .16), CZARNY, f=.05))  # nos
    return w


def stroj():
    w = kaptur()
    # futrzany kołnierz: dwa rzędy kęp dookoła barków
    N = 12
    for i in range(N):
        a = math.tau * (i + .5) / N
        x, z = 1.02 * math.cos(a), .82 * math.sin(a)
        ob = -math.degrees(math.atan2(.82 * math.cos(a), -1.02 * math.sin(a)))
        w.append(b("UpperTorso", (x, 1.70 + .04 * (i % 2), z), (.56, (.36, .28, .32)[i % 3], .34), FUTRO if i % 2 else FUTRO2, r=(0, ob, 0), f=.08))
    # medalion: złoty krążek z sierpem
    w.append(b("UpperTorso", (0, 1.52, .66), (.50, .50, .10), ZLOTY2, f=.03))
    w.append(b("UpperTorso", (0, 1.52, .69), (.50, .50, .10), ZLOTY, r=(0, 0, 45), f=.03))
    w.append(b("UpperTorso", (0, 1.52, .725), (.36, .36, .08), NIEB3, f=.02))
    for x, y, a, h in ((-.06, 0, .10, .26), (.00, .10, .12, .08), (.00, -.10, .12, .08)):
        w.append(b("UpperTorso", (x, 1.52 + y, .775), (a, h, .03), KSIEZYC))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("UpperTorso", (.42 * s, 1.58, .60), (.40, .09, .06), ZLOTY2, r=(0, 0, 14 * s)))
        w.append(b(k + "LowerArm", (.86 * s, 1.26, 0), (.56, .16, .56), NIEB2))
        w.append(b(k + "LowerArm", (.86 * s, 1.13, 0), (.66, .22, .66), FUTRO, f=.08))
        w.append(b(k + "UpperLeg", (.30 * s, .50, 0), (.66, .14, .68), FUTRO, f=.05))
        w.append(b("Head", (.42 * s, 3.02, .79), (.44, .10, .05), "5A2408", r=(0, 0, 24 * s)))  # groźne brwi
    w.append(b("LowerTorso", (0, .99, 0), (1.53, .13, 1.18), ZLOTY2, f=.02))
    w.append(b("LowerTorso", (0, .98, .62), (.26, .22, .08), ZLOTY))
    # peleryna: fałdy w dwóch błękitach, futro na bokach i na dole, na plecach pełnia z kraterami
    for i, (dl, sz) in enumerate(CZLONY):
        k, n = "Peleryna%d" % (i + 1), 5
        for j in range(n):
            x = (j - (n - 1) / 2) * sz / n
            w.append(b(k, (x, HAK[1] - dl / 2, HAK[2] - (.035 if j % 2 else -.01)), (sz / n + .01, dl + .03, .10), NIEB if j % 2 else NIEB2))
        w.append(b(k, (0, HAK[1] - dl / 2, HAK[2] + .055), (sz - .05, dl + .02, .03), NIEB3))
        for s in (1, -1):
            w.append(b(k, (s * (sz / 2 + .02), HAK[1] - dl / 2, HAK[2] - .02), (.15, dl + .03, .18), FUTRO if i % 2 else FUTRO2, f=.04))
        if i == 3:
            for j in range(6):
                w.append(b(k, ((j - 2.5) * sz / 6, HAK[1] - dl - .02 - .03 * (j % 2), HAK[2] - .02), (sz / 6 + .05, .20, .20), FUTRO if j % 2 else FUTRO2, f=.05))
    wz = ["..###..", ".#####.", "##o##o#", "#######", "#o##o##", ".#####.", "..###.."]  # pełnia: wiersze co 0,15 na członach 2 i 3
    for r, rz in enumerate(wz):
        y = .10 + r * .125  # od góry członu 2
        czl, yy = (2, y) if y < CZLONY[1][0] else (3, y - CZLONY[1][0])
        for q, zn in enumerate(rz):
            if zn != ".":
                w.append(b("Peleryna%d" % czl, ((q - 3) * .13, HAK[1] - yy, HAK[2] - .10), (.135, .13, .04), KSIEZYC if zn == "#" else "D9B27A"))
    for c in w:  # ścięte krawędzie tylko na dużych bryłach: mała z nimi kosztuje cztery razy więcej trójkątów
        if max(c["s"]) < .9:
            c["f"] = 0
    return w


def zapisz(cel, zrodlo, stroj_, przemaluj, bez, czlony, hak):
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    staw["Korona"] = staw["Head"]
    for i in range(len(czlony)):
        staw["Peleryna%d" % (i + 1)] = hak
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
    out = ["-- Wygenerowane przez modele/skille/%s z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie." % zrodlo,
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {",
           "\tczlony = { %s }, -- długości członów peleryny" % ", ".join("%g" % c[0] for c in czlony), "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    for n, r in [("Korona", "Head")] + [("Peleryna%d" % (i + 1), "UpperTorso") for i in range(len(czlony))]:
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (n, r, -staw[n][0], staw[n][1], -staw[n][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    pl = os.path.join(C11, "zrodla", "pojedynek", "Ataki", cel, "DaneKota.luau")
    open(pl, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(pl))


if __name__ == "__main__":
    zapisz("ksiezyc", "ksiezyc_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, CZLONY, HAK)
