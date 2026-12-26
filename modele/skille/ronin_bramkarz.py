"""Kotek-bramkarz obrony „Neon Ronin”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) w granatowym pancerzu ronina z kostek:
łuski na piersi, naramienniki i płaty ze świecącym rantem, winna szarfa, opaska ze złotym półksiężycem i krótkim nakarczkiem, pochwa miecza na lewym biodrze.

    python -B modele/skille/ronin_bramkarz.py        # zapisuje zrodla/pojedynek/Obrony/ronin/DaneBramkarza.luau
Każda kość to najwyżej dwie siatki: zwykła i świecąca. Układ jak w Roblox (przód −Z), wierzchołki względem stawu kości.
Klocki są bez zaokrągleń (12 trójkątów), fazę ma tylko sam kot i rękawice. Bryły rysuje `bryla` z paszcza_bramkarz.py. Miecz robi ronin.py.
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

NAVY, NAVY_C, NAVY_J, CZERN = "2C2758", "1A163C", "4C4384", "120E2C"
WINO, WINO_C, WINO_J = "8C1E58", "5A1240", "C2347C"
BIALY, BIALY_C, ZLOTY, ZLOTY_J, LINIA = "F6F2FF", "CFC8E8", "F2AE3C", "FFDC86", "1A1030"
CYJ, CYJ_J, ROZ, ROZ_J = "3CE8FF", "B4F8FF", "FF4AB4", "FF9ADC"  # świecące
POCHWA, KAT_P = (0.92, 0.98, 0.10), (-14, -16, 0)  # wylot pochwy i jej obrót (układ modelu: +Z przód, +X lewa strona kota)
PRZEMALUJ = {"Koszulka": WINO_C, "Koszulka rabek": WINO, "Rekaw": WINO, "Spodenki": NAVY_C, "Nogawka": NAVY_C, "Lapa": NAVY_J, "Lapa przod": BIALY, "Ogon koncowka": BIALY}


def sw(n, kosc, p, r, s, c=CYJ):
    return b("blok", n, kosc, p, r, s, c, "swiecacy")


def stroj():
    w = []
    t, m, g, O = "UpperTorso", "LowerTorso", "Head", (0, 0, 0)
    # napierśnik i plecy: trzy rzędy łusek, każdy niżej trochę węższy, świecący sznur między rzędami
    for i, (y, sx, sz, c) in enumerate(((1.60, 1.36, 0.10, NAVY), (1.36, 1.32, 0.13, NAVY_J), (1.12, 1.30, 0.10, NAVY))):
        for z in (1, -1):
            w.append(b("blok", "Luska", t, (0, y, 0.575 * z), O, (sx, 0.21, sz), c))
        if i:
            w.append(sw("Sznur", t, (0, y + 0.12, 0.59), O, (1.24, 0.035, 0.05), ROZ))
            w.append(sw("Sznur", t, (0, y + 0.12, -0.59), O, (1.24, 0.035, 0.05), ROZ))
    for s in (1, -1):
        w.append(b("blok", "Bok pancerza", t, (0.735 * s, 1.36, 0), O, (0.07, 0.66, 1.06), NAVY_C))
        w.append(b("blok", "Szelka", t, (0.42 * s, 1.80, 0.02), O, (0.24, 0.16, 1.20), NAVY_J))
        w.append(b("blok", "Szelka guz", t, (0.42 * s, 1.72, 0.635), O, (0.13, 0.13, 0.05), ZLOTY))
    # godło na piersi: różowa łapka z pikseli
    for x, y, a, c in ((0, 1.30, 0.17, 0.12), (-0.13, 1.42, 0.07, 0.08), (-0.045, 1.46, 0.07, 0.08), (0.045, 1.46, 0.07, 0.08), (0.13, 1.42, 0.07, 0.08)):
        w.append(sw("Lapka", t, (x, y, 0.65), O, (a, c, 0.02), CYJ_J))
    # szarfa pod szyją z węzłem i końcami na plecach
    w.append(b("blok", "Szarfa", t, (0, 1.90, 0.02), O, (1.28, 0.16, 1.24), WINO_J))
    w.append(b("blok", "Szarfa cien", t, (0, 1.80, 0.02), O, (1.20, 0.06, 1.20), WINO))
    w.append(b("blok", "Szarfa wezel", t, (0.30, 1.86, -0.70), O, (0.26, 0.24, 0.16), WINO_J))
    w.append(b("blok", "Szarfa koniec", t, (0.42, 1.50, -0.80), (12, 0, 14), (0.22, 0.66, 0.06), WINO_J))
    w.append(b("blok", "Szarfa koniec", t, (0.16, 1.42, -0.76), (8, 0, -8), (0.20, 0.76, 0.06), WINO))
    # pas ze sznurem i pięć płatów pancerza nad udami
    w.append(b("blok", "Pas", m, (0, 0.96, 0), O, (1.52, 0.15, 1.18), WINO))
    w.append(b("blok", "Pas wezel", m, (0, 0.96, 0.62), O, (0.26, 0.20, 0.08), WINO_J))
    for x, y, z, rz, sx, sz in ((0, 0.70, 0.60, (-10, 0, 0), 0.50, 0.08), (0, 0.70, -0.60, (10, 0, 0), 0.62, 0.08)):
        w.append(b("blok", "Plat", m, (x, y, z), rz, (sx, 0.38, sz), NAVY))
        w.append(sw("Plat rant", m, (x, 0.53, z * 1.06), rz, (sx, 0.05, sz + 0.02), CYJ))
    for s in (1, -1):
        w.append(b("blok", "Plat bok", m, (0.50 * s, 0.71, 0.57), (-10, 0, 7 * s), (0.42, 0.34, 0.08), NAVY_J))
        w.append(sw("Plat rant", m, (0.52 * s, 0.55, 0.60), (-10, 0, 7 * s), (0.42, 0.05, 0.10), CYJ))
        w.append(b("blok", "Plat biodro", m, (0.80 * s, 0.72, 0), (0, 0, 12 * s), (0.08, 0.38, 0.92), NAVY))
        w.append(sw("Plat rant", m, (0.84 * s, 0.55, 0), (0, 0, 12 * s), (0.10, 0.05, 0.92), CYJ))
        k = "Left" if s > 0 else "Right"
        # naramiennik: trzy schodki z jasnym rantem
        a = t  # na barku, nie na ręce: przy uniesionej łapie odstawał od ciała
        for i, c in enumerate((NAVY_J, NAVY, NAVY_J)):
            w.append(b("blok", "Naramiennik", a, ((0.90 + 0.09 * i) * s, 1.86 - 0.15 * i, 0), (0, 0, -14 * s), (0.62 - 0.04 * i, 0.13, 0.80 - 0.04 * i), c))
            w.append(sw("Naramiennik rant", a, ((1.19 + 0.09 * i) * s, 1.76 - 0.15 * i, 0), (0, 0, -14 * s), (0.05, 0.06, 0.80 - 0.04 * i), ROZ if i == 1 else CYJ))
        # rękaw, karwasz, biała rękawica z ciemną płytką
        w.append(b("blok", "Rekaw dlugi", k + "LowerArm", (0.86 * s, 1.27, 0), O, (0.50, 0.40, 0.50), WINO))
        h, x = k + "Hand", 0.86 * s
        w.append(b("blok", "Karwasz", h, (x, 1.04, 0), O, (0.62, 0.22, 0.60), NAVY))
        w.append(sw("Karwasz rant", h, (x, 0.93, 0), O, (0.60, 0.04, 0.58), ROZ))
        w.append(b("blok", "Rekawica", h, (x, 0.74, 0), O, (0.72, 0.38, 0.58), BIALY, f=0.06))
        for q in range(4):
            w.append(b("blok", "Palec", h, (x + (q - 1.5) * 0.185, 0.47, 0), (0, 0, -5 * (q - 1.5)), (0.172, 0.28, 0.48), BIALY, f=0.04))
        w.append(b("blok", "Kciuk", h, (x - 0.40 * s, 0.74, 0.06), (0, 0, -34 * s), (0.19, 0.32, 0.38), BIALY, f=0.04))
        for z in (1, -1):
            w.append(b("blok", "Rekawica plytka", h, (x, 0.78, 0.30 * z), O, (0.50, 0.22, 0.05), NAVY_J))
            w.append(b("blok", "Rekawica guz", h, (x, 0.78, 0.33 * z), O, (0.14, 0.10, 0.03), ZLOTY))
        # nagolennik i bambosz
        l = k + "LowerLeg"
        w.append(b("blok", "Nagolennik", l, (0.3 * s, 0.31, 0.02), O, (0.50, 0.24, 0.52), NAVY_J))
        w.append(b("blok", "Nagolennik sznur", l, (0.3 * s, 0.31, 0.02), O, (0.52, 0.06, 0.54), WINO_J))
        w.append(b("blok", "Brew", g, (0.42 * s, 2.96, 0.79), (0, 0, 21 * s), (0.46, 0.12, 0.05), LINIA))
        # policzki osłania krótki nakarczek z dwóch płytek
        for i in range(2):
            w.append(b("blok", "Nakarczek", g, ((0.97 + 0.09 * i) * s, 2.94 - 0.26 * i, -0.22), (0, 0, 16 * s), (0.09, 0.27, 0.98), NAVY if i else NAVY_J))
            w.append(sw("Nakarczek rant", g, ((1.02 + 0.09 * i) * s, 2.815 - 0.26 * i, -0.22), (0, 0, 16 * s), (0.10, 0.05, 0.98), ROZ if i else CYJ))
        # rogi: złoty półksiężyc z pikseli
        for i, (a, c, d) in enumerate(((0.10, 0.20, ZLOTY_J), (0.25, 0.18, ZLOTY), (0.38, 0.17, ZLOTY), (0.47, 0.15, ZLOTY), (0.54, 0.12, ZLOTY_J), (0.58, 0.08, ZLOTY_J))):
            w.append(sw("Rog", g, (a * s, 3.32 + 0.105 * i, 0.93), O, (c, 0.115, 0.09), d))
    # opaska hełmu z daszkiem; czubek głowy i uszy zostają odkryte
    w.append(b("blok", "Opaska", g, (0, 3.18, 0), O, (1.80, 0.20, 1.62), NAVY))
    w.append(b("blok", "Daszek", g, (0, 3.13, 0.92), (6, 0, 0), (1.66, 0.09, 0.28), NAVY_J))
    w.append(sw("Daszek rant", g, (0, 3.115, 1.07), (6, 0, 0), (1.66, 0.09, 0.05), ROZ))
    w.append(b("blok", "Opaska guz", g, (0, 3.24, 0.90), O, (0.24, 0.20, 0.12), ZLOTY))
    w.append(sw("Opaska lampka", g, (0, 3.24, 0.97), O, (0.11, 0.11, 0.02), CYJ_J))
    w.append(b("blok", "Kark", g, (0, 2.94, -0.86), (-14, 0, 0), (1.70, 0.27, 0.09), NAVY_J))
    w.append(sw("Kark rant", g, (0, 2.81, -0.90), (-14, 0, 0), (1.70, 0.05, 0.10), CYJ))
    w.append(b("blok", "Kark", g, (0, 2.68, -0.93), (-14, 0, 0), (1.76, 0.27, 0.09), NAVY))
    w.append(sw("Kark rant", g, (0, 2.55, -0.97), (-14, 0, 0), (1.76, 0.05, 0.10), ROZ))
    # pochwa miecza na lewym biodrze (rękojeść i klingę rysuje Bramkarz.luau: te same liczby ma jego POCHWA)
    x, y, z = POCHWA
    w.append(b("blok", "Pochwa", m, (x + 0.22, y - 0.20, z - 0.75), KAT_P, (0.20, 0.26, 1.60), WINO_C))
    w.append(b("blok", "Pochwa okucie", m, (x + 0.022, y - 0.02, z - 0.075), KAT_P, (0.24, 0.30, 0.12), ZLOTY))
    w.append(b("blok", "Pochwa koniec", m, (x + 0.43, y - 0.39, z - 1.47), KAT_P, (0.24, 0.30, 0.16), ZLOTY))
    w.append(sw("Pochwa kreska", m, (x + 0.22, y - 0.20, z - 0.75), KAT_P, (0.22, 0.05, 1.20), ROZ))
    # ogon: świecąca obrączka
    w.append(sw("Ogon swiatlo", "TailTip", (0.94, 1.17, -0.82), (0, -50, -18), (0.31, 0.09, 0.31), ROZ))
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
    out = ["-- Wygenerowane przez modele/skille/ronin_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek).",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            continue
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], k["rodzic"] if k["rodzic"] != "HumanoidRootNode" else "", -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    out += ["\t},", "}"]
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "ronin", "DaneBramkarza.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
