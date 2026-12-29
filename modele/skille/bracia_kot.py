# -*- coding: utf-8 -*-
"""Bracia z Red Thread: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian), dwa razy.
Rudy (gracz): biała koszulka z granatową jedenastką i czerwony szalik przerzucony przez barki. Czarny brat: te same bryły w barwach nocy, granatowa koszulka z białą siódemką, oczy jak lód.
python -B modele/skille/bracia_kot.py  → zrodla/pojedynek/Ataki/bracia/DaneKota.luau (rudy) i DaneBrata.luau (czarny)

siatki: ciało i strój, każda kość to jedna siatka; `boisko = true` (szalik) widzi tylko kotek na boisku (zrodla/wspolne/Postac.luau), w skillu szalik rusza się sam (Strzal.luau).
dodatki: miny i szalik leżący na barkach, każdy to osobna część `cz` względem stawu głowy albo tułowia; Kot.luau pokazuje najwyżej jedną parę oczu i jedną buzię naraz.
tusz, obrys: kotek narysowany atramentem (noc w Red Thread). Te same bryły w czerni i bieli (barwy w tej samej kolejności) i biały kontur: bryły powiększone o grubość kreski i wywinięte na lewą stronę.
Szalik wisi luźno: leży na karku i barkach, a końce zwisają z przodu. Niczego nie owija."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b, bryla, macierz_obrotu  # noqa: E402
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import Siatka, boki, elipsa, plytka, prostokaty  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "bracia")

TUSZ = "1B1625"
BIALA, BIALA2, GRANAT, GRANAT2 = "ECEEF6", "C9CEE2", "26326E", "1A2250"
CZERW, BORDO = "DE2A3E", "B01C34"
NOC, NOC2 = "2C3778", "1C2456"
RUDY = {"Koszulka": BIALA, "Koszulka rabek": GRANAT, "Rekaw": BIALA, "Spodenki": GRANAT, "Nogawka": GRANAT}
FUTRO = {"F28A2E": "383345", "D9601C": "1F1B2A", "FFD9A6": "6A637E", "7A3410": "110E18", "E88A78": "5B4660", "F08F8F": "6E5270", "F29AAA": "9A7F9C", "F5879F": "9A7F9C", "1B1625": "120E1A", "F4F1EA": "120E1A"}
CZARNY = {"Koszulka": NOC, "Koszulka rabek": "F4F1FF", "Rekaw": NOC, "Spodenki": NOC2, "Nogawka": NOC2}


# ------------------------------------------------------------------ strój (+Z przód, +X lewa strona kotka)
def belka(p, q, z, gr, c, sz=.17):  # płaska kreska cyfry od p do q na przodzie (z > 0) albo na plecach
    (x0, y0), (x1, y1) = p, q
    return b("UpperTorso", ((x0 + x1) / 2, (y0 + y1) / 2, z), (sz, math.hypot(x1 - x0, y1 - y0), gr), c, r=(0, 0, math.degrees(math.atan2(-(x1 - x0), y1 - y0))), n="Cyfra")


def wielokat(p, z, c):  # cyfra z dowolnego wielokąta: punkty widziane od strony patrzącego
    return dict(k="plyta", n="Cyfra", kosc="UpperTorso", p=p, z=z, c=c)


def jedenastka(c, cien):
    w = []
    for z in (.548, -.548):
        s = 1 if z > 0 else -1
        for x in (-.20, .14):
            w += [b("UpperTorso", (x * s + .03, 1.42, z), (.17, .56, .035), c, n="Cyfra"), b("UpperTorso", ((x - .10) * s + .03, 1.63, z), (.13, .12, .034), c, n="Cyfra"), b("UpperTorso", (x * s + .03 + .035 * s, 1.40, z * .994), (.17, .56, .03), cien, n="Cyfra")]
    return w


def siodemka(c, cien):  # daszek i skośna noga; na plecach obrócona, więc też czyta się jak 7
    w = []
    for s in (1, -1):
        for dx, dy, k, z in ((.03, -.03, cien, .548), (0, 0, c, .556)):
            w += [b("UpperTorso", (dx * s, 1.66 + dy, z * s), (.56, .16, .03), k, n="Cyfra"), belka((s * (.19 + dx), 1.60 + dy), (s * (-.09 + dx), 1.13 + dy), z * s, .03, k, .18)]
    return w


def ubranie(kto):
    w = jedenastka(GRANAT, BIALA2) if kto == "rudy" else siodemka("FFFFFF", "0C0A14")
    lam = GRANAT if kto == "rudy" else "F4F1FF"
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(k + "UpperArm", (.86 * s, 1.545, 0), (.61, .08, .61), lam, f=.02))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .07, .64), "ECEEF6" if kto == "rudy" else "F4F1FF", f=.02))
        w.append(b("LowerTorso", (.695 * s, .875, 0), (.03, .30, .12), "ECEEF6" if kto == "rudy" else "F4F1FF"))
    return w


# szalik przerzucony przez barki: z przodu po lewej, przez kark, z przodu po prawej. Te same punkty czyta Strzal.luau (DaneKota.szal), więc zdejmowany szalik zaczyna dokładnie stąd.
SZAL = [(.50, .98, .68), (.52, 1.28, .70), (.55, 1.56, .66), (.74, 1.78, .42), (.90, 1.86, .02), (.78, 1.86, -.44), (.42, 1.82, -.76), (0, 1.80, -.84)]
SZAL = SZAL + [(-x, y, z) for x, y, z in reversed(SZAL[:-1])]


def szalik(barwy):  # człony między punktami: dłuższe niż odstęp, więc zachodzą na siebie jak oczka
    w = []
    for i in range(len(SZAL) - 1):
        p, q = SZAL[i], SZAL[i + 1]
        w.append(dict(k="czlon", a=p, b=q, c=barwy[i % 2]))
    return w


def czlon(s, c, staw):  # deseczka od a do b, szeroka w poprzek, przodem na zewnątrz ciała
    import numpy as np
    from lod_kot import bryla
    a, d = np.array(c["a"]), np.array(c["b"]); m = (a + d) / 2; y = d - a; L = np.linalg.norm(y); y = y / L
    zew = np.array((m[0], 0, m[2])); zew = zew / np.linalg.norm(zew)
    if m[1] > 1.74:  # na barkach i karku deseczka kładzie się płasko
        zew = zew * .55 + np.array((0, .83, 0))
    x = np.cross(y, zew); x /= np.linalg.norm(x); z = np.cross(x, y); R = np.stack([x, y, z], 1)
    v, sc = bryla(dict(k="blok", s=(.34, L + .07, .15), f=.035))
    w = (np.array(v) @ R.T + m - np.array(staw)) * (-1, 1, -1); sr = w.mean(0)
    for f in sc:
        q = w[list(f)]; s.sciana([tuple(k) for k in q], c["c"], q.mean(0) - sr)


# ------------------------------------------------------------------ miny: przód −Z, od stawu głowy (0; 1,85; 0)
def piksele(s, rysunek, barwy, x, y, k, z, gr=.045):  # rysunek z pikseli o boku k, środek w x, góra w y
    n = len(rysunek[0])
    kr = {(i, -j): barwy[c] for j, r in enumerate(rysunek) for i, c in enumerate(r) if c != "."}
    for x0, y0, x1, y1, c in prostokaty(kr):
        plytka(s, x + ((x0 + x1) / 2 - n / 2) * k, y + ((y0 + y1) / 2 - 1) * k, (x1 - x0) * k, (y1 - y0) * k, z, c)
    for x0, y0, x1, y1, m in boki(kr, kr):
        A, E = (x + (x0 - n / 2) * k, y + (y0 - 1) * k), (x + (x1 - n / 2) * k, y + (y1 - 1) * k)
        s.sciana([(*A, -z), (*E, -z), (*E, -z + gr), (*A, -z + gr)], TUSZ, (*m, 0))


KRZYK = [".KKKKKKKKKKK.",
         "KKWWMMMMMWWKK",
         "KMWWMMMMMWWMK",
         "KMMWMMMMMWMMK",
         "KMMMMMMMMMMMK",
         "KKMMMRRRMMMKK",
         ".KMMRRRRRMMK.",
         ".KKMRRRRRMKK.",
         "..KKKKKKKKK.."]
SMIECH = ["KKKKKKKKKKK",
          "KWWWWWWWWWK",
          "KMMMMMMMMMK",
          ".KMMRRRMMK.",
          ".KKMRRRMKK.",
          "...KKKKK..."]


def buzia(rysunek, y, k, futro):
    s = Siatka()
    plytka(s, 0, .455, .62, .26, .806, futro)  # zakrywa narysowaną buzię
    piksele(s, rysunek, {"K": TUSZ, "W": "FFFFFF", "M": "7A1F36", "R": "FF7C94"}, 0, y, k, .848)
    return s


def kreska(s, a, d, sz, z, c, gr=.02):  # skośna kreska w płaszczyźnie twarzy
    (x0, y0), (x1, y1) = a, d
    L = math.hypot(x1 - x0, y1 - y0); nx, ny = -(y1 - y0) / L * sz / 2, (x1 - x0) / L * sz / 2; ux, uy = (x1 - x0) / L * sz * .3, (y1 - y0) / L * sz * .3
    p = [(x0 - ux + nx, y0 - uy + ny), (x0 - ux - nx, y0 - uy - ny), (x1 + ux - nx, y1 + uy - ny), (x1 + ux + nx, y1 + uy + ny)]
    s.sciana([(*q, -z) for q in p], c, (0, 0, -1))
    for i in range(4):
        u, v = p[i], p[(i + 1) % 4]; m = ((u[0] + v[0]) / 2 - (x0 + x1) / 2, (u[1] + v[1]) / 2 - (y0 + y1) / 2, 0)
        s.sciana([(*u, -z), (*v, -z), (*v, -z + gr), (*u, -z + gr)], c, m)


def powieki(s, futro):
    for z in (1, -1):
        plytka(s, .43 * z, .875, .46, .52, .822, futro, .03)


def zacisniete(futro, kr):  # oczy zaciśnięte od krzyku: > <
    s = Siatka(); powieki(s, futro)
    for z in (1, -1):
        x = .43 * z
        kreska(s, (x + .15 * z, 1.03), (x - .13 * z, .87), .072, .848, kr)
        kreska(s, (x - .13 * z, .87), (x + .15 * z, .73), .072, .848, kr)
        kreska(s, (x + .19 * z, 1.19), (x - .15 * z, 1.12), .085, .860, kr)  # ściągnięta brew
    return s


def luki(futro, kr):  # roześmiane, zamknięte: łuki
    s = Siatka(); powieki(s, futro)
    for z in (1, -1):
        p = [(.43 * z + u * .17, .80 + .15 * (1 - u * u)) for u in (-1, -.6, -.2, .2, .6, 1)]
        for a, d in zip(p, p[1:]):
            kreska(s, a, d, .066, .848, kr)
    return s


def smiale(kr):  # szeroko otwarte oczy z modelu i zdecydowane brwi
    s = Siatka()
    for z in (1, -1):
        kreska(s, (.43 * z + .20 * z, 1.22), (.43 * z - .17 * z, 1.12), .09, .800, kr, .03)
    return s


def lodowe(otw, brew, kol=("0B0912", "E4F6FF", "8FD4F8", "140F22")):  # oczy brata: kontur, biel, lód, wąska źrenica, blask; z góry ścięte powieką
    s = Siatka()
    for z in (1, -1):
        x = .43 * z
        g = (lambda px, z=z, x=x: .87 + otw - .20 * (px - x) * -z)  # niżej ku środkowi twarzy

        def tnij(dx, dy, sr, zz, c, seg=16):
            p = [(x + math.cos(2 * math.pi * (i + .5) / seg) * dx / 2, sr + math.sin(2 * math.pi * (i + .5) / seg) * dy / 2) for i in range(seg)]
            w = []
            for i in range(seg):  # obcięcie wielokąta prostą powieki
                a, d = p[i], p[(i + 1) % seg]; fa, fd = a[1] - g(a[0]), d[1] - g(d[0])
                if fa <= 0: w.append(a)
                if fa * fd < 0:
                    u = fa / (fa - fd); w.append((a[0] + (d[0] - a[0]) * u, a[1] + (d[1] - a[1]) * u))
            if len(w) > 2: s.sciana([(*q, -zz) for q in w], c, (0, 0, -1))
        elipsa(s, x, .87, .42, .50, .822, kol[0], .03)
        tnij(.396, .472, .87, .834, kol[0]); tnij(.350, .426, .87, .840, kol[1]); tnij(.262, .300, .835, .846, kol[2]); tnij(.100, .300, .855, .852, kol[3])
        plytka(s, x + .062, .945 if otw > .1 else .90, .075, .085, .858, "FFFFFF")
        kreska(s, (x + .20 * z, g(x + .20 * z) + .02), (x - .20 * z, g(x - .20 * z) + .02), .07, .864, "0B0912", .03)
        if brew:
            kreska(s, (x + .22 * z, 1.24), (x - .18 * z, 1.11), .10, .800, "0B0912", .04)
    return s


# ------------------------------------------------------------------ atrament: barwa → tusz. Oczy i czerwień zostają w swoich barwach.
BEZ = {"FFF2C8", "FFAE2A", "1A0A04", "E4F6FF", "8FD4F8", "140F22", "0B0912", "DE2A3E", "B01C34", "7A1F36", "FF7C94", "BFE6FF", "FFFFFF"}
ATRAMENT = {
    "rudy": {"F28A2E": "E2E4EE", "D9601C": "34353F", "FFD9A6": "FFFFFF", "1B1625": "0A0910", "F4F1EA": "FFFFFF", "F08F8F": "A9ABB8", "E88A78": "5A5B68", "F29AAA": "8A8C9A", "F5879F": "34353F",
             "ECEEF6": "FFFFFF", "C9CEE2": "9DA0B0", "26326E": "14141C", "7A3410": "0A0910"},
    "czarny": {"383345": "15151C", "1F1B2A": "3A3B48", "6A637E": "2C2D38", "110E18": "0A0910", "5B4660": "2C2D38", "6E5270": "3A3B48", "9A7F9C": "5A5B68", "120E1A": "8A8C9A",
               "2C3778": "23242E", "1C2456": "0C0C12", "F4F1FF": "FFFFFF", "0C0A14": "000000"},
}
GR = .052  # grubość białej kreski


def obrys(czesci, staw):  # jak w final_kot.py: tylko bryły o wyraźnej grubości; płaskie naklejki swojego konturu nie mają
    w = {}
    for c in czesci:
        if min(c["s"]) < .12 or c.get("n", "").startswith(("Prega", "Palec", "Ogon pasek", "Lapa przod", "Cyfra")):
            continue
        c = dict(c, f=0, s=tuple(x + 2 * GR for x in c["s"]))
        if c["k"] == "ostroslup":
            c["gora"] = tuple(x + 2 * GR for x in c["gora"])
        R, (v, sc), o = macierz_obrotu(*c["r"]), bryla(c), staw[c["kosc"]]
        q = [tuple(m * (c["p"][i] - o[i] + sum(R[i][j] * u[j] for j in range(3))) for i, m in enumerate((-1, 1, -1))) for u in v]
        sr = [sum(u[i] for u in q) / len(q) for i in range(3)]
        for f in sc:
            t = [q[i] for i in f]
            w.setdefault(c["kosc"], Siatka()).sciana(t, "FFFFFF", [sr[i] - sum(u[i] for u in t) / len(t) for i in range(3)])  # przodem do środka
    return w


# ------------------------------------------------------------------ zapis
def zapisz(plik, kto, przem, futro, dodatki):
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    SK.KOLORY.clear(); SK.PRZEMALUJ = przem
    cialo = {}
    for c in d["czesci"]:
        if c["n"] == "Dekolt": continue
        c = dict(c, c=futro.get(c["c"], c["c"]))
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])
    for c in ubranie(kto):
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])
    kontur = obrys([c for c in d["czesci"] if c["n"] != "Dekolt"] + [c for c in ubranie(kto) if min(c["s"]) > .2 and c["k"] != "belka"], staw)
    szal, bialy = Siatka(), Siatka()
    for c in szalik((CZERW, BORDO)):
        czlon(szal, c, staw["UpperTorso"])
    for c in szalik(("FFFFFF", "C8C8D2")):  # w skillu barwę nadaje Part.Color: czerwona albo wyblakła
        czlon(bialy, c, staw["UpperTorso"])
    dod = [("Szal", "UpperTorso", bialy)] + [(n, "Head", s) for n, s in dodatki()]
    kosci = ['\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0] + 0, k["staw"][1], -k["staw"][2] + 0) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")]
    out = ["-- Wygenerowane przez modele/skille/bracia_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko kotek na boisku.",
           "-- dodatki: miny i szalik na barkach dla Kot.luau; szal: środek szalika od lewej do prawej, od stawu tułowia. gotowe: siatki już zbudowane, wspólne dla gola i obrony (Kot.luau).",
           "return {", "\tgotowe = {},", "\tkosci = {", *kosci, "\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in SK.KOLORY),
           "\tszal = { %s }," % ", ".join("{ %g, %g, %g }" % (-x + 0, round(y - staw["UpperTorso"][1], 3), -z + 0) for x, y, z in SZAL), "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    if kto == "rudy":
        out.append('\t\t{ kosc = "UpperTorso", neon = false, boisko = true, %s },' % szal.zapis())
    out += ["\t},", "\tdodatki = {"]
    for n, k, s in dod:
        out.append('\t\t{ cz = "%s", kosc = "%s", neon = false, %s%s },' % (n, k, "tylkoTusz = true, " if n.startswith("Zar") else "", s.zapis()))
    out += ["\t},", "\ttusz = { %s }, -- barwy narysowane atramentem" % ", ".join('"%s"' % (k if k in BEZ else ATRAMENT[kto].get(k, k)) for k in SK.KOLORY), "\tobrys = { -- biały kontur"]
    out += ['\t\t{ kosc = "%s", %s },' % (k, s.zapis()) for k, s in kontur.items()]
    os.makedirs(CEL, exist_ok=True)
    cel = os.path.join(CEL, plik)
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print(plik, "siatek %d, trójkątów %d; dodatki: %s; znaków %d" % (len(cialo), sum(len(s.t) for s in cialo.values()), ", ".join("%s %d" % (n, len(s.t)) for n, _, s in dod), os.path.getsize(cel)))


BURSZTYN = ("0B0912", "FFF2C8", "FFAE2A", "1A0A04")


def main():
    R, C = "F28A2E", FUTRO["F28A2E"]
    zapisz("DaneKota.luau", "rudy", RUDY, {}, lambda: [("Zacisk", zacisniete(R, TUSZ)), ("Luki", luki(R, TUSZ)), ("Smiale", smiale("7A3410")), ("Krzyk", buzia(KRZYK, .64, .058, "FFD9A6")), ("Smiech", buzia(SMIECH, .60, .058, "FFD9A6")),
        ("Zar", lodowe(.135, True, BURSZTYN)), ("ZarZ", lodowe(.045, True, BURSZTYN))])  # w atramencie rudy ma oczy z bursztynu, tak jak jego kot z nitki
    zapisz("DaneBrata.luau", "czarny", CZARNY, FUTRO, lambda: [("Lod", lodowe(.135, True)), ("Zmruz", lodowe(.035, True)), ("Zacisk", zacisniete(C, "BFE6FF")), ("Luki", luki(C, "BFE6FF")), ("Krzyk", buzia(KRZYK, .64, .058, FUTRO["FFD9A6"])), ("Smiech", buzia(SMIECH, .60, .058, FUTRO["FFD9A6"]))])


if __name__ == "__main__":
    main()
