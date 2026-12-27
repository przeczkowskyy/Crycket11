"""Kotek-bramkarz obrony „Pumpkin Reaper”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + strój ogrodnika-kosiarza z kostek:
fioletowy kaptur z dziurami na uszy, peleryna z poszarpanym brzegiem, spinka w kształcie świecącej dyni, pomarańczowy pas i białe ogrodowe rękawice.

    python -B modele/skille/dynia_bramkarz.py        # zapisuje zrodla/pojedynek/Obrony/dynia/DaneBramkarza.luau
Bryły rysuje `bryla` z paszcza_bramkarz.py, zapis jest taki sam jak w dziura_bramkarz.py (każda kość: siatka zwykła i świecąca, przód −Z).
"""
import os
import sys

sys.dont_write_bytecode = True
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, REPO)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from paszcza_bramkarz import b, bryla  # noqa: E402
from swiat.postacie import koty_wg_rzutow as KW  # noqa: E402
from swiat.postacie.biblioteka.postac import macierz_obrotu  # noqa: E402

FIO, FIO_J, FIO_C, FIO_CC, SLIW, SLIW_C = "7E40C4", "A868E8", "5A2C98", "3C1C6E", "4A1E50", "32143C"
DYN, DYN_J, DYN_C, LIMA, LIMA_C = "F0761E", "FFA040", "B84A1C", "9CDC48", "5C9C38"
REK, REK_C, REK_CC, LINIA = "FFF8EC", "DCD0E4", "B4A4CC", "2A1034"
SW, SW_J = "FFC23C", "FFF0A8"  # świecące
PRZEMALUJ = {"Koszulka": SLIW, "Koszulka rabek": SLIW_C, "Rekaw": SLIW, "Spodenki": SLIW_C, "Nogawka": SLIW_C, "Lapa": REK_C, "Lapa przod": REK, "Ogon koncowka": DYN_J}


def sw(n, kosc, p, r, s, c=SW):
    return b("blok", n, kosc, p, r, s, c, "swiecacy")


def strzepy(w, kosc, z, y, pary, gr=0.06, c=FIO, c2=FIO_C):
    """poszarpany brzeg: (x, szerokość, długość)"""
    for i, (x, sz, dl) in enumerate(pary):
        w.append(b("blok", "Strzep", kosc, (x, y - dl / 2, z), (0, 0, 0), (sz, dl, gr), c if i % 2 else c2))


def stroj():
    w = []
    t, m, g, O = "UpperTorso", "LowerTorso", "Head", (0, 0, 0)
    # kaptur: tył, boki, góra z dziurami na uszy, jaśniejszy brzeg wokół buzi i czubek
    w.append(b("blok", "Kaptur tyl", g, (0, 2.66, -0.84), O, (1.84, 1.50, 0.16), FIO_C))
    w.append(b("blok", "Kaptur gora", g, (0, 3.50, -0.10), O, (0.70, 0.18, 1.66), FIO))
    w.append(b("blok", "Kaptur gora tyl", g, (0, 3.42, -0.62), O, (1.80, 0.16, 0.60), FIO))
    w.append(b("blok", "Kaptur czubek", g, (0, 3.66, -0.30), O, (0.50, 0.18, 1.10), FIO_J))
    w.append(b("blok", "Kaptur czubek tyl", g, (0, 3.36, -1.00), O, (0.50, 0.36, 0.22), FIO_C))
    w.append(b("blok", "Kaptur rant", g, (0, 3.43, 0.72), O, (1.44, 0.24, 0.34), FIO_J))
    w.append(b("blok", "Kaptur rant srodek", g, (0, 3.61, 0.72), O, (0.86, 0.16, 0.32), FIO_J))
    for s in (1, -1):
        w.append(b("blok", "Kaptur bok", g, (0.93 * s, 2.70, -0.14), O, (0.14, 1.46, 1.40), FIO if s < 0 else FIO_C))
        w.append(b("blok", "Kaptur rant bok", g, (0.95 * s, 2.64, 0.68), O, (0.20, 1.14, 0.28), FIO_J if s < 0 else FIO))
        w.append(b("blok", "Kaptur rog", g, (0.82 * s, 3.27, 0.70), O, (0.26, 0.24, 0.30), FIO_J if s < 0 else FIO))
        w.append(b("blok", "Kaptur rant dol", g, (0.86 * s, 2.02, 0.70), O, (0.26, 0.22, 0.28), FIO_J if s < 0 else FIO))
        w.append(b("blok", "Brew", g, (0.42 * s, 2.97, 0.79), (0, 0, 21 * s), (0.44, 0.11, 0.05), LINIA))
    # kołnierz peleryny i dyniowa spinka
    w.append(b("blok", "Kolnierz", t, (0, 1.79, 0), O, (1.66, 0.22, 1.34), FIO))
    w.append(b("blok", "Kolnierz dol", t, (0, 1.655, 0.02), O, (1.80, 0.10, 1.38), FIO_C))
    strzepy(w, t, 0.68, 1.62, ((-0.72, .30, .28), (-0.44, .26, .16), (0.44, .26, .16), (0.72, .30, .28)), 0.08)
    w.append(b("blok", "Dynia", t, (0, 1.43, 0.72), O, (0.50, 0.40, 0.18), DYN))
    w.append(b("blok", "Dynia srodek", t, (0, 1.43, 0.74), O, (0.24, 0.44, 0.18), DYN_J))
    w.append(b("blok", "Dynia ogonek", t, (0.03, 1.69, 0.74), O, (0.10, 0.10, 0.10), LIMA_C))
    for s in (1, -1):
        w.append(sw("Dynia oko", t, (0.13 * s, 1.5, 0.835), O, (0.10, 0.09, 0.03), SW_J))
        w.append(sw("Dynia buzia", t, (0.13 * s, 1.37, 0.835), O, (0.09, 0.08, 0.03)))
    w.append(sw("Dynia buzia", t, (0, 1.33, 0.837), O, (0.24, 0.07, 0.03)))
    # peleryna na plecach: trzy płaty coraz ciemniejsze w dół, brzeg w strzępach
    w.append(b("blok", "Peleryna", t, (0, 1.32, -0.70), (-5, 0, 0), (1.72, 0.80, 0.12), FIO))
    w.append(b("blok", "Peleryna dol", m, (0, 0.72, -0.76), (-4, 0, 0), (1.84, 0.66, 0.12), FIO_C))
    strzepy(w, m, -0.79, 0.42, ((-0.74, .34, .16), (-0.40, .34, .30), (-0.04, .38, .12), (0.34, .38, .32), (0.72, .36, .18)), 0.12, FIO_C, FIO_CC)
    for s in (1, -1):
        w.append(b("blok", "Peleryna bok", m, (0.83 * s, 0.74, -0.42), O, (0.12, 0.60, 0.60), FIO if s < 0 else FIO_C))
        w.append(b("blok", "Peleryna bok strzep", m, (0.83 * s, 0.36, -0.52), O, (0.12, 0.20, 0.30), FIO_CC))
    # pas z klamrą i liść
    w.append(b("blok", "Pas", m, (0, 0.98, 0), O, (1.50, 0.14, 1.16), DYN))
    w.append(b("blok", "Klamra", m, (0, 0.98, 0.60), O, (0.32, 0.22, 0.05), LIMA))
    w.append(b("blok", "Klamra srodek", m, (0, 0.98, 0.622), O, (0.16, 0.10, 0.02), LIMA_C))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        a = k + "UpperArm"
        w.append(b("blok", "Bark", a, (0.92 * s, 1.80, 0), (0, 0, -10 * s), (0.66, 0.20, 0.72), FIO))
        w.append(b("blok", "Bark strzep", a, (0.94 * s, 1.62, 0.12), (0, 0, -10 * s), (0.64, 0.18, 0.36), FIO_C))
        w.append(b("blok", "Rekaw dlugi", k + "LowerArm", (0.86 * s, 1.27, 0), O, (0.52, 0.40, 0.52), SLIW))
        w.append(b("blok", "Rekaw rant", k + "LowerArm", (0.86 * s, 1.16, 0), O, (0.60, 0.10, 0.60), FIO))
        # ogrodowa rękawica: zielony ściągacz, dłoń, cztery palce i kciuk, na grzbiecie listek
        h, x = k + "Hand", 0.86 * s
        w.append(b("blok", "Mankiet", h, (x, 1.04, 0), O, (0.76, 0.20, 0.74), LIMA))
        w.append(b("blok", "Mankiet dol", h, (x, 0.945, 0), O, (0.70, 0.06, 0.68), LIMA_C))
        w.append(b("blok", "Rekawica", h, (x, 0.72, 0), O, (0.90, 0.44, 0.64), REK, f=0.07))
        for q in range(4):
            w.append(b("blok", "Palec", h, (x + (q - 1.5) * 0.232, 0.40 - 0.02 * (q in (0, 3)), 0), (0, 0, -7 * (q - 1.5)), (0.214, 0.36, 0.52), REK, f=0.045))
        w.append(b("blok", "Kciuk", h, (x - 0.49 * s, 0.74, 0.06), (0, 0, -34 * s), (0.23, 0.36, 0.42), REK, f=0.045))
        for z in (1, -1):
            w.append(b("blok", "Znak", h, (x, 0.74, 0.325 * z), O, (0.30, 0.20, 0.03), DYN))
            w.append(b("blok", "Znak", h, (x, 0.88, 0.325 * z), O, (0.08, 0.08, 0.03), LIMA_C))
        l = k + "LowerLeg"
        w.append(b("blok", "Cholewka", l, (0.3 * s, 0.30, 0), O, (0.54, 0.20, 0.54), FIO_C))
        w.append(b("blok", "Cholewka rant", l, (0.3 * s, 0.41, 0), O, (0.58, 0.07, 0.58), DYN))
    w.append(b("blok", "Ogon obraczka", "TailTip", (0.94, 1.17, -0.82), (0, -50, -18), (0.33, 0.10, 0.33), LIMA))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki, kolory = {}, {}
    for c in d["czesci"] + stroj():
        kol = kolory.setdefault(c["c"] if c["m"] == "swiecacy" else PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault((c["kosc"], c["m"] == "swiecacy"), ([], []))
        baza, o = len(g[0]), staw[c["kosc"]]
        for q in v:
            w = [c["p"][i] - o[i] + sum(R[i][j] * q[j] for j in range(3)) for i in range(3)]
            g[0].append((round(-w[0] * 1000), round(w[1] * 1000), round(-w[2] * 1000)))
        srodek = [sum(q[i] for q in g[0][baza:]) / len(v) for i in range(3)]
        for s in sc:
            P = [g[0][baza + i] for i in s]
            a, e = [P[1][i] - P[0][i] for i in range(3)], [P[2][i] - P[0][i] for i in range(3)]
            n = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
            m = [sum(q[i] for q in P) / len(P) - srodek[i] for i in range(3)]
            if sum(n[i] * m[i] for i in range(3)) < 0:
                s = tuple(reversed(s))
            for i in range(1, len(s) - 1):
                g[1].append((baza + s[0] + 1, baza + s[i] + 1, baza + s[i + 1] + 1, kol))
    out = ["-- Wygenerowane przez modele/skille/dynia_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek).",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            continue
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], k["rodzic"] if k["rodzic"] != "HumanoidRootNode" else "", -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    out += ["\t},", "}"]
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "dynia", "DaneBramkarza.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("siatek", len(siatki), "trojkatow", sum(len(t) for _, t in siatki.values()), "znakow", os.path.getsize(cel))


if __name__ == "__main__":
    main()
