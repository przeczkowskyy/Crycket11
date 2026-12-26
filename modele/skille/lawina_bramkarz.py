"""Kotek-bramkarz obrony „Avalanche Yeti”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + strój ratownika z lodowca z kostek:
błękitna kurtka z białym futrem przy szyi, rękawach i na dole, granatowe spodnie z pasem, gogle na czole, wielkie białe futrzane rękawice i buty yeti.

    python -B modele/skille/lawina_bramkarz.py        # zapisuje zrodla/pojedynek/Obrony/lawina/DaneBramkarza.luau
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

NIEB, NIEB_C, NIEB_J, GRANAT, GRANAT_C = "2F86E4", "1F5CB4", "5CB4F4", "1C3A7A", "14285A"
FUTRO, FUTRO_C, FUTRO_CC, ZLOTO, ZLOTO_C = "F6FAFF", "D3DEF6", "A9B8E4", "F6C24E", "C08A2C"
LOD, LOD_J, SZKLO, SZKLO_J, LINIA = "6ED2F6", "D2F8FF", "1E9CE0", "B4F6F4", "142A50"
SW, SW_J = "7CF2EA", "E0FFFF"  # świecące
PRZEMALUJ = {"Koszulka": NIEB, "Koszulka rabek": FUTRO, "Rekaw": NIEB, "Spodenki": GRANAT, "Nogawka": GRANAT, "Lapa": FUTRO_C, "Lapa przod": FUTRO, "Ogon koncowka": FUTRO,
             "Palec kreska 0": FUTRO_CC, "Palec kreska 1": FUTRO_CC}


def sw(n, kosc, p, r, s, c=SW):
    return b("blok", n, kosc, p, r, s, c, "swiecacy")


def strzepy(w, kosc, z, y, pary, gr=0.05):
    """postrzępiony brzeg futra: (x, szerokość, długość)"""
    for x, sz, dl in pary:
        w.append(b("blok", "Strzep", kosc, (x, y - dl / 2, z), (0, 0, 0), (sz, dl, gr), FUTRO if sz > .15 else FUTRO_C))


def stroj():
    w = []
    t, m, g, O = "UpperTorso", "LowerTorso", "Head", (0, 0, 0)
    # futrzany kołnierz w dwóch schodkach, z przodu dłuższe kosmyki
    w.append(b("blok", "Kolnierz", t, (0, 1.80, 0), O, (1.62, 0.20, 1.30), FUTRO))
    w.append(b("blok", "Kolnierz dol", t, (0, 1.69, 0), O, (1.52, 0.08, 1.22), FUTRO_C))
    strzepy(w, t, 0.62, 1.68, ((-0.58, .24, .16), (-0.30, .22, .26), (0, .26, .32), (0.30, .22, .26), (0.58, .24, .16)), 0.10)
    w.append(b("blok", "Kaptur", t, (0, 1.66, -0.66), O, (1.20, 0.50, 0.34), NIEB_C))
    w.append(b("blok", "Kaptur futro", t, (0, 1.88, -0.70), O, (1.30, 0.16, 0.42), FUTRO))
    # kurtka: zamek, ciemniejsze boki, znak płatka na piersi
    w.append(b("blok", "Zamek", t, (0, 1.28, 0.545), O, (0.07, 0.46, 0.03), GRANAT))
    for s in (1, -1):
        w.append(b("blok", "Bok kurtki", t, (0.722 * s, 1.36, 0), O, (0.03, 0.60, 0.70), NIEB_C))
        w.append(b("blok", "Kieszen", t, (0.42 * s, 1.17, 0.55), O, (0.36, 0.07, 0.03), NIEB_J))
    for x, y, a, c in ((0, 0, .06, .26), (0, 0, .26, .06), (.075, .075, .06, .06), (-.075, .075, .06, .06), (.075, -.075, .06, .06), (-.075, -.075, .06, .06)):
        w.append(sw("Platek", t, (0.42 + x, 1.40 + y, 0.552), O, (a, c, 0.02), SW_J))
    # pas ze złotą klamrą, na biodrze zwinięta lina
    w.append(b("blok", "Pas", m, (0, 0.98, 0), O, (1.50, 0.13, 1.16), GRANAT_C))
    w.append(b("blok", "Klamra", m, (0, 0.98, 0.60), O, (0.32, 0.20, 0.05), ZLOTO))
    w.append(b("blok", "Klamra srodek", m, (0, 0.98, 0.622), O, (0.16, 0.08, 0.02), ZLOTO_C))
    strzepy(w, m, 0.575, 0.91, ((-0.55, .28, .12), (-0.2, .24, .18), (0.2, .24, .18), (0.55, .28, .12)), 0.06)
    w.append(b("blok", "Lina", m, (-0.80, 0.80, 0.05), O, (0.12, 0.44, 0.44), ZLOTO))
    w.append(b("blok", "Lina srodek", m, (-0.83, 0.80, 0.05), O, (0.10, 0.18, 0.18), ZLOTO_C))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        a = k + "UpperArm"
        # bark kurtki i futrzany brzeg krótkiego rękawa
        w.append(b("blok", "Bark", a, (0.90 * s, 1.83, 0), (0, 0, -10 * s), (0.62, 0.14, 0.66), NIEB_J))
        w.append(b("blok", "Rekaw brzeg", a, (0.87 * s, 1.53, 0), O, (0.70, 0.13, 0.70), FUTRO))
        w.append(b("blok", "Rekaw dlugi", k + "LowerArm", (0.86 * s, 1.27, 0), O, (0.50, 0.40, 0.50), GRANAT))
        # rękawica yeti: puchaty mankiet w dwóch piętrach, dłoń, cztery palce z lodowym pazurem, kciuk
        h, x = k + "Hand", 0.86 * s
        w.append(b("blok", "Mankiet", h, (x, 1.08, 0), O, (0.80, 0.20, 0.78), FUTRO))
        w.append(b("blok", "Mankiet dol", h, (x, 0.95, 0), O, (0.90, 0.10, 0.84), FUTRO_C))
        w.append(b("blok", "Rekawica", h, (x, 0.72, 0), O, (0.90, 0.44, 0.64), FUTRO, f=0.07))
        for q in range(4):
            fx = (q - 1.5) * 0.232
            w.append(b("blok", "Palec", h, (x + fx, 0.41 - 0.02 * (q in (0, 3)), 0), (0, 0, -7 * (q - 1.5)), (0.214, 0.34, 0.52), FUTRO, f=0.045))
            w.append(b("blok", "Pazur", h, (x + fx * 1.06, 0.215 - 0.02 * (q in (0, 3)), 0), (0, 0, -7 * (q - 1.5)), (0.12, 0.10, 0.30), LOD))
        w.append(b("blok", "Kciuk", h, (x - 0.49 * s, 0.74, 0.06), (0, 0, -34 * s), (0.23, 0.36, 0.42), FUTRO, f=0.045))
        for z in (1, -1):
            w.append(b("blok", "Znak", h, (x, 0.76, 0.325 * z), O, (0.40, 0.08, 0.03), LOD))
            for e in (1, -1):
                w.append(b("blok", "Znak", h, (x + 0.16 * e, 0.69, 0.325 * z), O, (0.08, 0.10, 0.03), LOD))
        # buty yeti: futrzana cholewka i lodowe pazurki
        l = k + "LowerLeg"
        w.append(b("blok", "Cholewka", l, (0.3 * s, 0.30, 0), O, (0.60, 0.22, 0.60), FUTRO))
        w.append(b("blok", "Cholewka dol", l, (0.3 * s, 0.175, 0), O, (0.56, 0.06, 0.56), FUTRO_CC))
        for q in (-1, 0, 1):
            w.append(b("blok", "Pazur buta", k + "Foot", (0.3 * s + 0.15 * q, 0.055, 0.70), O, (0.09, 0.08, 0.10), LOD))
        w.append(b("blok", "Brew", g, (0.42 * s, 2.97, 0.79), (0, 0, 21 * s), (0.44, 0.11, 0.05), LINIA))
        # gogle: szkło ze schodkiem odblasku
        w.append(b("blok", "Gogle ramka", g, (0.36 * s, 3.24, 0.83), O, (0.62, 0.34, 0.12), FUTRO_C))
        w.append(b("blok", "Gogle szklo", g, (0.36 * s, 3.24, 0.875), O, (0.50, 0.22, 0.06), SZKLO))
        w.append(b("blok", "Gogle odblask", g, (0.36 * s - 0.13, 3.275, 0.905), O, (0.16, 0.13, 0.02), SZKLO_J))
        w.append(b("blok", "Gogle odblask", g, (0.36 * s + 0.02, 3.225, 0.905), O, (0.06, 0.17, 0.02), SZKLO_J))
        w.append(b("blok", "Szron", g, (0.60 * s, 2.13, 0.775), O, (0.10, 0.08, 0.03), FUTRO))
    w.append(b("blok", "Gogle pasek", g, (0, 3.22, 0), O, (1.77, 0.18, 1.58), GRANAT))
    w.append(b("blok", "Gogle pasek jasny", g, (0, 3.22, 0), O, (1.785, 0.06, 1.595), NIEB_J))
    w.append(b("blok", "Gogle mostek", g, (0, 3.22, 0.84), O, (0.14, 0.14, 0.08), GRANAT))
    # szron na czubku ogona
    w.append(b("blok", "Ogon szron", "TailTip", (0.93, 1.03, -0.85), (0, -50, -18), (0.33, 0.10, 0.33), FUTRO_C))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki, kolory = {}, {}
    for c in d["czesci"] + stroj():
        kol = kolory.setdefault(c["c"] if c["m"] == "swiecacy" else PRZEMALUJ.get(c["n"], c["c"]) if "Hand" not in c["kosc"] else c["c"], len(kolory) + 1)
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
    out = ["-- Wygenerowane przez modele/skille/lawina_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek).",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            continue
        out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], k["rodzic"] if k["rodzic"] != "HumanoidRootNode" else "", -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    out += ["\t},", "}"]
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "lawina", "DaneBramkarza.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("siatek", len(siatki), "trojkatow", sum(len(t) for _, t in siatki.values()), "znakow", os.path.getsize(cel))


if __name__ == "__main__":
    main()
