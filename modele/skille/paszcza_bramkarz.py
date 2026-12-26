"""Kotek-bramkarz obrony „Magma Maw”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + strój kowala z kostek:
bordowa bluza z żarzącymi się szwami, skórzany fartuch, młotek przy pasku, czerwona opaska i wielkie jasne rękawice z bazaltem i lawą.

    python -B modele/skille/paszcza_bramkarz.py        # zapisuje zrodla/pojedynek/Obrony/paszcza/DaneBramkarza.luau
Każda kość to najwyżej dwie siatki: zwykła i świecąca. Układ jak w Roblox (przód −Z), wierzchołki względem stawu kości.
Klocki są bez zaokrągleń (12 trójkątów), fazę ma tylko sam kot i duże bryły rękawic.
"""
import math
import os
import sys

sys.dont_write_bytecode = True
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, REPO)
from swiat.postacie import koty_wg_rzutow as KW  # noqa: E402
from swiat.postacie.biblioteka.postac import macierz_obrotu  # noqa: E402

BORDO, BORDO_C, BORDO_J, GRAFIT, GRAFIT_J = "9A2434", "64182C", "C23A3A", "33283F", "4E4160"
SKORA, SKORA_J, SKORA_C, NIC = "7A4A34", "9C6444", "4C2C28", "F0C88C"
REKAW, REKAW_C, BAZALT, BAZALT_J = "F6F0FA", "CFC4DC", "4A3F5E", "6E6286"
STAL, STAL_J, MOSIADZ, LINIA, SADZA = "A9A6BE", "DAD8E8", "F2B544", "3A1A18", "C0641E"
ZAR, ZAR_J, ZAR_C = "FF9A1E", "FFE27A", "FF5A14"  # świecące
PRZEMALUJ = {"Koszulka": BORDO, "Koszulka rabek": BORDO_C, "Rekaw": BORDO, "Spodenki": GRAFIT, "Nogawka": GRAFIT, "Lapa": SKORA_C, "Lapa przod": SKORA, "Ogon koncowka": SKORA_C}
PRZEMALUJ_PO = {"Prega": "8E3A18", "Ogon pasek": "8E3A18"}  # osmalone pręgi


def b(k, n, kosc, p, r, s, c, m="zwykly", f=0.0, **x):
    return dict(k=k, n=n, kosc=kosc, p=p, r=r, s=s, c=c, m=m, f=f, **x)


def sw(n, kosc, p, r, s, c=ZAR):
    return b("blok", n, kosc, p, r, s, c, "swiecacy")


def rysa(w, kosc, x, y, z, zn, piksele, bok=0.075):
    """pęknięcie z pikseli na ścianie prostopadłej do Z: (kolumna, wiersz, barwa)"""
    for kx, ky, c in piksele:
        w.append(sw("Zar", kosc, (x + kx * bok, y + ky * bok, z * zn), (0, 0, 0), (bok, bok, 0.03), c))


def stroj():
    w = []
    t, m = "UpperTorso", "LowerTorso"
    # fartuch: gładka skóra z przodu, kieszeń ze szwem, na plecach paski na krzyż
    w.append(b("blok", "Fartuch", t, (0, 1.30, 0.565), (0, 0, 0), (0.92, 0.66, 0.08), SKORA))
    w.append(b("blok", "Fartuch gora", t, (0, 1.665, 0.555), (0, 0, 0), (0.66, 0.09, 0.08), SKORA_J))
    w.append(b("blok", "Fartuch cien", t, (0, 1.00, 0.59), (0, 0, 0), (0.98, 0.10, 0.08), SKORA_C))
    w.append(b("blok", "Kieszen", t, (0, 1.28, 0.615), (0, 0, 0), (0.50, 0.30, 0.03), SKORA_J))
    w.append(b("blok", "Kieszen rant", t, (0, 1.415, 0.622), (0, 0, 0), (0.54, 0.06, 0.035), SKORA_C))
    for i in range(4):
        w.append(b("blok", "Szew", t, (-0.18 + 0.12 * i, 1.165, 0.634), (0, 0, 0), (0.06, 0.025, 0.01), NIC))
    w.append(sw("Kieszen zar", t, (0, 1.29, 0.636), (0, 0, 45), (0.12, 0.12, 0.01), ZAR))  # iskra na kieszeni
    w.append(b("blok", "Pasek krzyz", t, (0, 1.42, -0.55), (0, 0, 42), (0.16, 1.08, 0.05), SKORA))
    w.append(b("blok", "Pasek krzyz", t, (0, 1.42, -0.56), (0, 0, -42), (0.16, 1.08, 0.05), SKORA_J))
    w.append(b("blok", "Pasek nit", t, (0, 1.42, -0.60), (0, 0, 0), (0.18, 0.18, 0.05), MOSIADZ))
    # pasek z klamrą, dół fartucha, młotek przy boku
    w.append(b("blok", "Pas", m, (0, 0.98, 0), (0, 0, 0), (1.50, 0.13, 1.16), SKORA_C))
    w.append(b("blok", "Klamra", m, (0, 0.98, 0.60), (0, 0, 0), (0.28, 0.20, 0.05), MOSIADZ))
    w.append(b("blok", "Klamra srodek", m, (0, 0.98, 0.622), (0, 0, 0), (0.14, 0.08, 0.02), SKORA_C))
    w.append(b("blok", "Fartuch dol", m, (0, 0.74, 0.555), (0, 0, 0), (0.86, 0.36, 0.07), SKORA))
    w.append(b("blok", "Fartuch dol rant", m, (0, 0.575, 0.565), (0, 0, 0), (0.90, 0.07, 0.07), SKORA_C))
    w.append(b("blok", "Latka", m, (0.24, 0.72, 0.60), (0, 0, 8), (0.20, 0.18, 0.02), SKORA_J))
    w.append(b("blok", "Mlotek trzonek", m, (-0.80, 0.78, 0.12), (12, 0, 0), (0.09, 0.62, 0.09), SKORA_J))
    w.append(b("blok", "Mlotek glowka", m, (-0.80, 1.10, 0.19), (12, 0, 0), (0.17, 0.20, 0.44), STAL))
    w.append(b("blok", "Mlotek obuch", m, (-0.80, 1.147, 0.41), (12, 0, 0), (0.20, 0.23, 0.08), STAL_J))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b("blok", "Szelka", t, (0.34 * s, 1.905, 0.02), (0, 0, 0), (0.17, 0.05, 1.10), SKORA_J))
        w.append(b("blok", "Szelka przod", t, (0.34 * s, 1.78, 0.56), (0, 0, 0), (0.17, 0.26, 0.05), SKORA_J))
        w.append(b("blok", "Szelka nit", t, (0.34 * s, 1.70, 0.60), (0, 0, 0), (0.11, 0.11, 0.03), MOSIADZ))
        # rozżarzony szew na boku bluzy
        for y, z in ((1.68, 0.30), (1.56, 0.20), (1.44, 0.26), (1.32, 0.14), (1.20, 0.20)):
            w.append(sw("Szew zar", t, (0.722 * s, y, z), (0, 0, 0), (0.02, 0.12, 0.09), ZAR if y > 1.4 else ZAR_C))
        # naramiennik z bazaltu: schodki z kostek i żar w szczelinie
        a = k + "UpperArm"
        w.append(b("blok", "Naramiennik", a, (0.90 * s, 1.80, 0), (0, 0, -10 * s), (0.66, 0.16, 0.74), BAZALT))
        w.append(b("blok", "Naramiennik gora", a, (0.86 * s, 1.91, 0), (0, 0, -10 * s), (0.44, 0.12, 0.52), BAZALT_J))
        w.append(sw("Naramiennik zar", a, (0.90 * s, 1.715, 0), (0, 0, -10 * s), (0.62, 0.04, 0.70), ZAR_C))
        w.append(b("blok", "Naramiennik klapa", a, (1.17 * s, 1.60, 0), (0, 0, -10 * s), (0.10, 0.24, 0.56), BAZALT))
        # ciemny rękaw z bordową łatą
        w.append(b("blok", "Rekaw dlugi", k + "LowerArm", (0.86 * s, 1.27, 0), (0, 0, 0), (0.50, 0.40, 0.50), GRAFIT))
        w.append(b("blok", "Rekaw pasek", k + "LowerArm", (0.86 * s, 1.31, 0), (0, 0, 0), (0.52, 0.10, 0.52), BORDO_J))
        # rękawica: skórzany mankiet, jasna dłoń, cztery palce i kciuk; na wierzchu bazaltowa płytka z pęknięciem lawy
        h, x = k + "Hand", 0.86 * s
        w.append(b("blok", "Rekawica mankiet", h, (x, 1.05, 0), (0, 0, 0), (0.68, 0.18, 0.66), SKORA))
        w.append(b("blok", "Rekawica mankiet rant", h, (x, 0.965, 0), (0, 0, 0), (0.60, 0.05, 0.58), SKORA_C))
        w.append(b("blok", "Rekawica", h, (x, 0.74, 0), (0, 0, 0), (0.90, 0.46, 0.62), REKAW, f=0.07))
        for q in range(4):
            fx = (q - 1.5) * 0.232
            w.append(b("blok", "Palec", h, (x + fx, 0.41 - 0.02 * (q in (0, 3)), 0), (0, 0, -7 * (q - 1.5)), (0.214, 0.36, 0.50), REKAW, f=0.045))
            for z in (1, -1):
                w.append(b("blok", "Palec plytka", h, (x + fx, 0.43, 0.255 * z), (0, 0, -7 * (q - 1.5)), (0.14, 0.17, 0.04), BAZALT))
        w.append(b("blok", "Kciuk", h, (x - 0.49 * s, 0.74, 0.06), (0, 0, -34 * s), (0.23, 0.36, 0.42), REKAW, f=0.045))
        for z in (1, -1):
            w.append(b("blok", "Rekawica plytka", h, (x, 0.74, 0.315 * z), (0, 0, 0), (0.62, 0.32, 0.05), BAZALT))
            w.append(b("blok", "Rekawica plytka gora", h, (x - 0.02, 0.83, 0.33 * z), (0, 0, 0), (0.44, 0.13, 0.05), BAZALT_J))
            rysa(w, h, x, 0.74, 0.35, z, [(-4, 1, ZAR_C), (-3, 1, ZAR), (-2, 0, ZAR), (-1, 0, ZAR_J), (0, 0, ZAR_J), (0, 1, ZAR), (1, -1, ZAR_J), (2, -1, ZAR), (3, 0, ZAR), (3, 1, ZAR_C), (0, -1, ZAR), (-1, -2, ZAR_C)])
        # nogawka z żarem przy szwie, skórzane buty
        g = k + "LowerLeg"
        w.append(b("blok", "Cholewka", g, (0.3 * s, 0.29, 0), (0, 0, 0), (0.50, 0.20, 0.50), SKORA))
        w.append(b("blok", "Cholewka rant", g, (0.3 * s, 0.40, 0), (0, 0, 0), (0.54, 0.06, 0.54), SKORA_J))
        w.append(b("blok", "Brew", "Head", (0.42 * s, 2.96, 0.79), (0, 0, 21 * s), (0.44, 0.11, 0.05), LINIA))
    # czerwona opaska na czole: węzeł i dwa końce z tyłu, z przodu blaszka z żarem
    g = "Head"
    w.append(b("blok", "Opaska", g, (0, 3.17, 0), (0, 0, 0), (1.77, 0.19, 1.59), BORDO_J))
    w.append(b("blok", "Opaska cien", g, (0, 3.095, 0), (0, 0, 0), (1.755, 0.05, 1.575), BORDO_C))
    w.append(b("blok", "Opaska blaszka", g, (0, 3.17, 0.81), (0, 0, 0), (0.44, 0.25, 0.05), GRAFIT_J))
    w.append(sw("Opaska zar", g, (0, 3.17, 0.838), (0, 0, 45), (0.15, 0.15, 0.02), ZAR_J))
    for s in (1, -1):
        w.append(sw("Opaska zar bok", g, (0.15 * s, 3.17, 0.838), (0, 0, 45), (0.06, 0.06, 0.02), ZAR))
    w.append(b("blok", "Wezel", g, (0.30, 3.16, -0.86), (0, 0, 0), (0.24, 0.24, 0.16), BORDO_J))
    w.append(b("blok", "Wezel koniec", g, (0.44, 2.92, -0.93), (14, 0, 20), (0.19, 0.44, 0.06), BORDO))
    w.append(b("blok", "Wezel koniec", g, (0.20, 2.88, -0.90), (10, 0, -12), (0.19, 0.50, 0.06), BORDO_J))
    # smugi sadzy na policzku z pikseli
    for x, y in ((0.68, 2.50), (0.60, 2.50), (0.68, 2.42), (-0.70, 2.60), (-0.62, 2.52)):
        w.append(b("blok", "Sadza", g, (x, y, 0.786), (0, 0, 0), (0.08, 0.08, 0.02), SADZA))
    # ogon: na końcu tli się żar
    w.append(sw("Ogon zar", "TailTip", (0.94, 1.17, -0.82), (0, -50, -18), (0.30, 0.10, 0.30), ZAR_C))
    w.append(sw("Ogon zar", "TailTip", (0.985, 1.345, -0.77), (0, -50, -18), (0.17, 0.10, 0.17), ZAR))
    return w


def bryla(c):
    """wierzchołki i ściany (wielokąty) w układzie bryły"""
    k, (sx, sy, sz) = c["k"], c["s"]
    if k == "blok":
        f = min(c.get("f", 0), 0.45 * min(sx, sy, sz))
        h = (sx / 2, sy / 2, sz / 2)
        if f < 0.004:
            v = [(x * h[0], y * h[1], z * h[2]) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
            return v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        v, nr = [], {}
        for x in (-1, 1):
            for y in (-1, 1):
                for z in (-1, 1):
                    for o in range(3):  # w ścianie prostopadłej do osi o
                        nr[x, y, z, o] = len(v)
                        v.append(tuple(q * h[i] if i == o else q * (h[i] - f) for i, q in enumerate((x, y, z))))
        s = []
        for o in range(3):
            a, d = [i for i in range(3) if i != o]
            for q in (-1, 1):
                r = []
                for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    t = [0, 0, 0]
                    t[o], t[a], t[d] = q, i, j
                    r.append(nr[(*t, o)])
                s.append(tuple(r))
            for i in (-1, 1):  # krawędzie wzdłuż osi o
                for j in (-1, 1):
                    t = [0, 0, 0]
                    t[a], t[d] = i, j
                    p, q = list(t), list(t)
                    p[o], q[o] = -1, 1
                    s.append((nr[(*p, a)], nr[(*q, a)], nr[(*q, d)], nr[(*p, d)]))
        s += [tuple(nr[x, y, z, o] for o in range(3)) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
        return v, s
    if k == "ostroslup":
        (tx, tz), (dx, dz) = c["gora"], c.get("pg", (0, 0))
        v = [(x * sx / 2, -sy / 2, z * sz / 2) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        v += [(dx + x * tx / 2, sy / 2, dz + z * tz / 2) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        return v, [(0, 1, 2, 3), (4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
    if k == "walec":
        n = c.get("seg", 12)
        v = [(math.cos(2 * math.pi * (i + 0.5) / n) * sx / 2, y * sy / 2, math.sin(2 * math.pi * (i + 0.5) / n) * sz / 2) for y in (-1, 1) for i in range(n)]
        return v, [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    raise ValueError(k)


def barwa(c):
    if c["m"] == "swiecacy":
        return c["c"]
    for p, k in PRZEMALUJ_PO.items():
        if c["n"].startswith(p):
            return k
    return PRZEMALUJ.get(c["n"], c["c"])


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki, kolory = {}, {}
    for c in d["czesci"] + stroj():
        kol = kolory.setdefault(barwa(c), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault((c["kosc"], c["m"] == "swiecacy"), ([], []))
        baza = len(g[0])
        o = staw[c["kosc"]]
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
    out = ["-- Wygenerowane przez modele/skille/paszcza_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek).",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            continue
        r = k["rodzic"] if k["rodzic"] != "HumanoidRootNode" else ""
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], r, -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    out += ["\t},", "}"]
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "paszcza", "DaneBramkarza.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
