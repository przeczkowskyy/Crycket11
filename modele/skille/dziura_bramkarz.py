"""Kotek-bramkarz obrony „Event Horizon”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + skafander astronauty z kostek:
granatowy kombinezon ze świecącymi cyjanowymi szwami, biały hełm z podniesioną szybą (pyszczek i uszy zostają odkryte), antenka, plecak odrzutowy i białe rękawice.

    python -B modele/skille/dziura_bramkarz.py        # zapisuje zrodla/pojedynek/Obrony/dziura/DaneBramkarza.luau
Każda kość to najwyżej dwie siatki: zwykła i świecąca. Układ jak w Roblox (przód −Z), wierzchołki względem stawu kości.
Klocki są bez zaokrągleń (12 trójkątów), fazę ma tylko sam kot i rękawice. Bryły rysuje `bryla` z paszcza_bramkarz.py.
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

GRANAT, GRANAT_C, GRANAT_J, NOC = "27357E", "18204F", "3D50AE", "10143A"
BIALY, BIALY_C, SZARY, LINIA = "F4F7FF", "C9D0EC", "8E97C4", "1A1838"
SZYBA, SZYBA_J = "3EC4F4", "D8FAFF"
CYJ, CYJ_J, ROZ, FIO = "46DCFF", "C8FAFF", "FF6AE0", "A05CFF"  # świecące
PRZEMALUJ = {"Koszulka": GRANAT, "Koszulka rabek": GRANAT_C, "Rekaw": GRANAT, "Spodenki": GRANAT_C, "Nogawka": GRANAT_C, "Lapa": SZARY, "Lapa przod": BIALY, "Ogon koncowka": BIALY}


def sw(n, kosc, p, r, s, c=CYJ):
    return b("blok", n, kosc, p, r, s, c, "swiecacy")


def stroj():
    w = []
    t, m, g, O = "UpperTorso", "LowerTorso", "Head", (0, 0, 0)
    # pierścień pod szyją i panel na piersi z trzema lampkami
    w.append(b("blok", "Kolnierz", t, (0, 1.86, 0), O, (1.34, 0.14, 1.12), BIALY))
    w.append(b("blok", "Kolnierz cien", t, (0, 1.775, 0), O, (1.42, 0.05, 1.16), SZARY))
    w.append(b("blok", "Panel", t, (0, 1.38, 0.575), O, (0.66, 0.42, 0.10), BIALY))
    w.append(b("blok", "Panel cien", t, (0, 1.155, 0.57), O, (0.66, 0.05, 0.10), BIALY_C))
    w.append(b("blok", "Panel ekran", t, (0, 1.45, 0.625), O, (0.50, 0.18, 0.03), NOC))
    for x, c in ((-0.16, CYJ), (0.0, CYJ_J), (0.16, ROZ)):
        w.append(sw("Lampka", t, (x, 1.45, 0.645), O, (0.10, 0.10, 0.02), c))
    for i, c in enumerate((SZARY, GRANAT_J, SZARY)):
        w.append(b("blok", "Guzik", t, (-0.17 + 0.17 * i, 1.27, 0.635), O, (0.11, 0.08, 0.03), c))
    # świecące szwy: od kołnierza przez pierś na boki
    for s in (1, -1):
        w.append(sw("Szew", t, (0.44 * s, 1.52, 0.542), O, (0.07, 0.40, 0.03)))
        w.append(sw("Szew", t, (0.565 * s, 1.30, 0.542), O, (0.25, 0.07, 0.03)))
        w.append(sw("Szew bok", t, (0.722 * s, 1.30, 0.0), O, (0.02, 0.07, 0.86)))
    # pas z klamrą
    w.append(b("blok", "Pas", m, (0, 0.98, 0), O, (1.50, 0.13, 1.16), BIALY_C))
    w.append(b("blok", "Klamra", m, (0, 0.98, 0.60), O, (0.30, 0.20, 0.05), BIALY))
    w.append(sw("Klamra lampka", m, (0, 0.98, 0.630), O, (0.12, 0.10, 0.02), ROZ))
    # plecak: skrzynia, dwie butle z dyszami, listwa światła
    w.append(b("blok", "Plecak", t, (0, 1.44, -0.76), O, (1.02, 0.86, 0.42), BIALY))
    w.append(b("blok", "Plecak klapa", t, (0, 1.90, -0.76), O, (0.90, 0.08, 0.36), BIALY_C))
    w.append(b("blok", "Plecak spod", t, (0, 1.00, -0.76), O, (0.92, 0.06, 0.36), SZARY))
    w.append(b("blok", "Plecak pole", t, (0, 1.50, -0.985), O, (0.62, 0.44, 0.04), GRANAT))
    w.append(sw("Plecak listwa", t, (0, 1.60, -1.01), O, (0.46, 0.07, 0.02)))
    w.append(sw("Plecak listwa", t, (0, 1.42, -1.01), O, (0.46, 0.07, 0.02), ROZ))
    for s in (1, -1):
        w.append(b("blok", "Butla", t, (0.62 * s, 1.46, -0.78), O, (0.26, 0.80, 0.34), GRANAT_J))
        w.append(b("blok", "Butla czub", t, (0.62 * s, 1.90, -0.78), O, (0.18, 0.10, 0.24), BIALY))
        w.append(b("blok", "Dysza", t, (0.62 * s, 0.99, -0.78), O, (0.34, 0.16, 0.40), SZARY))
        w.append(sw("Dysza zar", t, (0.62 * s, 0.905, -0.78), O, (0.22, 0.03, 0.26)))
        w.append(b("blok", "Szelka", t, (0.44 * s, 1.80, -0.02), O, (0.16, 0.20, 1.08), BIALY_C))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        # naramiennik i dwa świecące pierścienie na rękawie
        a = k + "UpperArm"
        w.append(b("blok", "Naramiennik", a, (0.90 * s, 1.80, 0), (0, 0, -10 * s), (0.62, 0.20, 0.68), BIALY))
        w.append(b("blok", "Naramiennik rant", a, (0.93 * s, 1.68, 0), (0, 0, -10 * s), (0.60, 0.06, 0.66), SZARY))
        w.append(b("blok", "Rekaw dlugi", k + "LowerArm", (0.86 * s, 1.27, 0), O, (0.50, 0.40, 0.50), GRANAT))
        w.append(sw("Rekaw swiatlo", k + "LowerArm", (0.86 * s, 1.33, 0), O, (0.52, 0.07, 0.52)))
        # rękawica: mankiet, dłoń, cztery palce i kciuk; na wierzchu cyjanowa kreska
        h, x = k + "Hand", 0.86 * s
        w.append(b("blok", "Rekawica mankiet", h, (x, 1.05, 0), O, (0.68, 0.18, 0.66), GRANAT_J))
        w.append(sw("Rekawica mankiet swiatlo", h, (x, 0.955, 0), O, (0.62, 0.05, 0.60)))
        w.append(b("blok", "Rekawica", h, (x, 0.74, 0), O, (0.86, 0.44, 0.62), BIALY, f=0.07))
        for q in range(4):
            w.append(b("blok", "Palec", h, (x + (q - 1.5) * 0.222, 0.42 - 0.02 * (q in (0, 3)), 0), (0, 0, -7 * (q - 1.5)), (0.205, 0.34, 0.50), BIALY, f=0.045))
        w.append(b("blok", "Kciuk", h, (x - 0.47 * s, 0.74, 0.06), (0, 0, -34 * s), (0.22, 0.36, 0.42), BIALY, f=0.045))
        for z in (1, -1):
            w.append(b("blok", "Rekawica plytka", h, (x, 0.76, 0.315 * z), O, (0.52, 0.24, 0.04), BIALY_C))
            w.append(sw("Rekawica kreska", h, (x, 0.76, 0.338 * z), O, (0.34, 0.07, 0.02)))
        # buty: gruba cholewka
        l = k + "LowerLeg"
        w.append(b("blok", "Cholewka", l, (0.3 * s, 0.29, 0), O, (0.52, 0.22, 0.52), BIALY))
        w.append(sw("Cholewka swiatlo", l, (0.3 * s, 0.42, 0), O, (0.48, 0.05, 0.48)))
        # hełm z boku: ścianka odsłania policzki, obręcz otworu, nausznik ze światełkiem
        w.append(b("blok", "Helm bok", g, (0.905 * s, 2.62, -0.28), O, (0.10, 1.30, 1.04), BIALY))
        w.append(b("blok", "Helm bok dol", g, (0.915 * s, 2.03, -0.20), O, (0.12, 0.14, 1.20), BIALY_C))
        w.append(b("blok", "Helm obrecz", g, (0.92 * s, 2.62, 0.30), O, (0.13, 1.32, 0.14), GRANAT_J))
        w.append(b("blok", "Nausznik", g, (0.99 * s, 2.52, -0.16), O, (0.14, 0.52, 0.52), GRANAT))
        w.append(sw("Nausznik swiatlo", g, (1.065 * s, 2.52, -0.16), O, (0.02, 0.26, 0.26)))
        w.append(b("blok", "Brew", g, (0.42 * s, 2.96, 0.79), (0, 0, 21 * s), (0.44, 0.11, 0.05), LINIA))
        w.append(b("blok", "Szyba zawias", g, (0.93 * s, 3.17, 0.34), O, (0.14, 0.24, 0.30), SZARY))
    # hełm z tyłu, grzebień między uszami, obręcz nad czołem i podniesiona szyba jak daszek
    w.append(b("blok", "Helm tyl", g, (0, 2.62, -0.83), O, (1.72, 1.36, 0.12), BIALY))
    w.append(b("blok", "Helm tyl dol", g, (0, 2.03, -0.86), O, (1.66, 0.14, 0.12), BIALY_C))
    w.append(sw("Helm tyl swiatlo", g, (0, 2.72, -0.90), O, (0.90, 0.09, 0.03)))
    w.append(b("blok", "Helm gora", g, (0, 3.36, -0.60), O, (1.60, 0.12, 0.42), BIALY))
    w.append(b("blok", "Helm grzebien", g, (0, 3.37, 0.10), O, (0.36, 0.13, 1.40), BIALY))
    w.append(sw("Helm grzebien swiatlo", g, (0, 3.445, 0.04), O, (0.12, 0.03, 1.34)))
    w.append(b("blok", "Helm czolo", g, (0, 3.21, 0.79), O, (1.78, 0.20, 0.12), BIALY))
    w.append(b("blok", "Helm czolo cien", g, (0, 3.09, 0.785), O, (1.74, 0.05, 0.11), GRANAT_J))
    w.append(sw("Helm czolo lampka", g, (0, 3.21, 0.855), O, (0.22, 0.10, 0.02), ROZ))
    w.append(b("blok", "Szyba", g, (0, 3.36, 0.99), (-5, 0, 0), (1.50, 0.09, 0.32), SZYBA))
    w.append(sw("Szyba rant", g, (0, 3.375, 1.17), (-5, 0, 0), (1.50, 0.09, 0.05), CYJ))
    w.append(b("blok", "Szyba odblask", g, (-0.42, 3.41, 0.99), (-5, 0, 0), (0.22, 0.03, 0.26), SZYBA_J))
    w.append(b("blok", "Szyba odblask", g, (-0.20, 3.41, 0.99), (-5, 0, 0), (0.09, 0.03, 0.26), SZYBA_J))
    # antenka z różową kulką
    w.append(b("blok", "Antenka", g, (1.02, 3.02, -0.22), (0, 0, -8), (0.07, 0.62, 0.07), SZARY))
    w.append(sw("Antenka kulka", g, (1.07, 3.40, -0.22), (0, 0, -8), (0.18, 0.18, 0.18), ROZ))
    # ogon: świecąca obrączka
    w.append(sw("Ogon swiatlo", "TailTip", (0.94, 1.17, -0.82), (0, -50, -18), (0.31, 0.09, 0.31)))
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
    out = ["-- Wygenerowane przez modele/skille/dziura_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek).",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            continue
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], k["rodzic"] if k["rodzic"] != "HumanoidRootNode" else "", -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    out += ["\t},", "}"]
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "dziura", "DaneBramkarza.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
