# -*- coding: utf-8 -*-
"""Strzelec Final Chapter: bryły rudego kota gracza (model bez zmian) i strój z banera: czarna kurtka ze złotym brzegiem, biała koszula na zakładkę, bandaże na łapach,
gruby czerwony szal (dwa długie końce szala to klocki z Kot.luau).
python -B modele/skille/final_kot.py  → zrodla/pojedynek/Ataki/final/DaneKota.luau. Przód postaci: +Z, w grze −Z. Zapis: cien_kot.zapisz() i dopisane do niego:
  manga: te same barwy narysowane tuszem (biel, trzy szarości, czerń), w tej samej kolejności co barwy: kotek w świecie mangi to te same bryły w tych barwach,
  obrys: bryły powiększone o grubość kreski i odwrócone na lewą stronę, więc widać z nich tylko czarny kontur."""
import math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402
from cien_kot import zapisz  # noqa: E402

CZARNY, CZARNY2, CZARNY3, ZLOTO, ZLOTO2, BIEL, BIEL2, CZERW, CZERW2, CZERW3, BANDAZ, BANDAZ2 = "2C2538", "1D1828", "40364F", "FFBE3C", "D88E1E", "FFF8EA", "E4D8C8", "E22C3A", "B81C30", "FF5A54", "F6ECDC", "CDBFB0"
PRZEMALUJ = {"Koszulka": BIEL, "Koszulka rabek": CZARNY2, "Rekaw": CZARNY, "Spodenki": CZARNY2, "Nogawka": CZARNY}
# barwa → tusz
TUSZ = {"F28A2E": "FFFFFF", "D9601C": "4A4656", "FFD9A6": "FFFFFF", "1B1625": "0C0A10", "F4F1EA": "FFFFFF", "F08F8F": "CFCBD6", "E88A78": "8E8A98", "F29AAA": "A8A4B2", "F5879F": "2A2632",
        CZARNY: "34303C", CZARNY2: "1C1922", CZARNY3: "5A5664", ZLOTO: "F2EEF4", ZLOTO2: "B4B0BC", BIEL: "FFFFFF", BIEL2: "D2CED8", CZERW: "2A2630", CZERW2: "17141B", CZERW3: "8A8694", BANDAZ: "FFFFFF", BANDAZ2: "B8B4C0", "5A2408": "0C0A10"}


def stroj():
    w, T = [], "UpperTorso"
    N = 14  # szal na szyi: dwa grube rzędy fałd
    for r, (y, rx, rz, g) in enumerate(((1.90, .94, .88, .30), (1.68, 1.02, .88, .24))):
        for i in range(N):
            a = 2 * math.pi * (i + .5 * r) / N
            x, z = rx * math.cos(a), rz * math.sin(a)
            w.append(b(T, (x, y - .06 * math.sin(a), z), (.48, g, .28), (CZERW, CZERW3, CZERW, CZERW2)[(i + 2 * r) % 4], r=(0, -math.degrees(math.atan2(rz * math.cos(a), -rx * math.sin(a))), 0), f=.06))
    w.append(b(T, (.26, 1.80, -.96), (.42, .36, .24), CZERW2, r=(0, 0, 10), f=.06))  # węzeł z tyłu
    # kurtka rozpięta: dwa czarne boki i plecy, złoty brzeg, w środku biała koszula na zakładkę
    w.append(b(T, (0, 1.36, -.30), (1.52, .80, .62), CZARNY, f=.05))
    w.append(b(T, (0, 1.38, -.625), (.92, .64, .05), CZARNY3))
    for s, gl in ((0, .30), (90, .10)):  # na plecach złoty krzyżyk z pięciu kwadratów: gwiazdka autora
        w.append(b(T, (0, 1.38, -.66), (.30 if s == 0 else .10, .10 if s == 0 else .30, .05), ZLOTO))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(T, (.54 * s, 1.36, .30), (.44, .80, .62), CZARNY, f=.04))
        w.append(b(T, (.325 * s, 1.34, .60), (.08, .78, .09), ZLOTO, r=(0, 0, -5 * s)))
        w.append(b(T, (.12 * s, 1.44, .56), (.10, .52, .05), BIEL2, r=(0, 0, 28 * s)))
        w.append(b(k + "UpperArm", (.88 * s, 1.72, 0), (.70, .18, .72), CZARNY3, r=(0, 0, -8 * s), f=.04))  # krótki rękaw ze złotym mankietem
        w.append(b(k + "UpperArm", (.86 * s, 1.52, 0), (.66, .10, .66), ZLOTO, f=.02))
        for y, c in ((1.30, BANDAZ), (1.20, BANDAZ2), (1.10, BANDAZ)):  # bandaże
            w.append(b(k + "LowerArm", (.86 * s, y, 0), (.50, .10, .50), c, f=.02))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.64, .09, .66), ZLOTO, f=.02))
        w.append(b(k + "LowerLeg", (.30 * s, .30, 0), (.47, .10, .47), BANDAZ, f=.02))
        w.append(b("Head", (.42 * s, 3.02, .79), (.46, .12, .05), "5A2408", r=(0, 0, 25 * s)))  # groźne brwi z banera
    w.append(b("LowerTorso", (0, 1.02, 0), (1.58, .20, 1.24), CZERW2, f=.03))  # czerwony pas z węzłem
    w.append(b("LowerTorso", (0, 1.04, .64), (.28, .24, .14), CZERW, f=.05))
    for s in (1, -1):
        w.append(b("LowerTorso", (.12 * s, .80, .66), (.15, .36, .07), CZERW if s > 0 else CZERW2, r=(-6, 0, 14 * s)))
    return w


GR = .045  # grubość kreski


def obrys():
    """bryły o wyraźnej grubości, powiększone o kreskę i wywinięte; płaskie naklejki (pręgi, oczy, brwi) swojego konturu nie mają"""
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki = {}
    for c in [c for c in d["czesci"] if c["n"] != "Dekolt"] + [c for c in stroj() if min(c["s"]) > .2]:
        if min(c["s"]) < .12 or c["n"].startswith(("Prega", "Palec", "Ogon pasek", "Lapa przod")):
            continue
        c = dict(c, f=0)
        if c["k"] == "ostroslup":
            c["gora"] = tuple(x + 2 * GR for x in c["gora"])
        c["s"] = tuple(x + 2 * GR for x in c["s"])
        R, (v, sc) = macierz_obrotu(*c["r"]), bryla(c)
        g, o = siatki.setdefault(c["kosc"], ([], [])), staw[c["kosc"]]
        baza = len(g[0])
        for q in v:
            w = [c["p"][i] - o[i] + sum(R[i][j] * q[j] for j in range(3)) for i in range(3)]
            g[0].append((round(-w[0] * 1000), round(w[1] * 1000), round(-w[2] * 1000)))
        sr = [sum(q[i] for q in g[0][baza:]) / len(v) for i in range(3)]
        for s in sc:
            P = [g[0][baza + i] for i in s]
            a, e = [P[1][i] - P[0][i] for i in range(3)], [P[2][i] - P[0][i] for i in range(3)]
            n = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
            if sum(n[i] * (sum(q[i] for q in P) / len(P) - sr[i]) for i in range(3)) > 0:  # do środka
                s = tuple(reversed(s))
            g[1].extend((baza + s[0] + 1, baza + s[i] + 1, baza + s[i + 1] + 1, 1) for i in range(1, len(s) - 1))
    return siatki


if __name__ == "__main__":
    zapisz("final", "final_kot.py", stroj(), PRZEMALUJ, bez={"Dekolt"})
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "final", "DaneKota.luau")
    s = open(cel, encoding="utf-8").read()
    barwy = re.findall(r'"([0-9A-F]{6})"', re.search(r"\tbarwy = \{(.*?)\}", s).group(1))
    ob = obrys()
    dod = "\tmanga = { %s }, -- te same barwy tuszem\n\tobrys = { -- czarny kontur kotka w mandze\n%s\n\t},\n" % (
        ", ".join('"%s"' % TUSZ[k] for k in barwy),
        "\n".join('\t\t{ kosc = "%s", v = { %s }, t = { %s } },' % (k, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)) for k, (v, t) in ob.items()))
    i = s.index("\tsiatki = {")
    open(cel, "w", encoding="utf-8", newline="\n").write(s[:i] + dod + s[i:])
    print("obrys trojkatow", sum(len(t) for _, t in ob.values()), "znakow", os.path.getsize(cel))
