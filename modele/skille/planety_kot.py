# -*- coding: utf-8 -*-
"""Strzelec Saturn Slingshot: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój gwiezdnego astronoma: granatowy kaftan z rzędami złotych guzików,
turkusowe wyłogi, obrączki jak orbity na nadgarstkach i kostkach, krótka peleryna z planetą, a na głowie złoty pierścień jak rondo kapelusza: kotek i Saturn z kocimi uszami mają tę samą sylwetkę.
python -B modele/skille/planety_kot.py  → zrodla/pojedynek/Ataki/planety/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: pierścień, peleryna, miny)
Zapis jak w skrzydla_kot.py: siatki z `boisko = true` to nieruchome kopie pierścienia i peleryny dla kotka na boisku (Postac.luau zna tylko kości ciała), w skillu Kot.luau je pomija.
DaneStroju: cz: nazwa części, kosc: przy czym stoi, os: punkt obrotu względem stawu tej kości; człony peleryny są zapisane od własnego zawiasu w dół."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import C11, KW, Siatka, b, krazek, pioro  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "planety")

GRANAT, GRANAT2, NOC, ZLOTO, ZLOTO2, JASNY, KREM, TURKUS, TURKUS2, RUDY = "2B409E", "1F2E7C", "161F5A", "FFC93A", "E09422", "FFF0B0", "FFF6DC", "38D4CE", "1C9AA8", "E8683C"
SK.PRZEMALUJ = {"Koszulka": GRANAT, "Koszulka rabek": ZLOTO, "Rekaw": GRANAT, "Spodenki": NOC, "Nogawka": NOC}
BEZ = {"Dekolt"}
HAK = (0, 1.80, -.60)  # zawias peleryny na plecach
CZLONY = [(.40, 1.24), (.38, 1.44), (.36, 1.62), (.30, 1.76)]  # człon peleryny: długość, szerokość
RING = dict(y=3.17, n=14, wew=1.00, zew=1.66)  # pierścień na głowie: wysokość środka, ile segmentów, promienie


def obraczka(kosc, x, y, r, gr, c, c2, n=8):  # płaski krążek dookoła łapy, jak orbita
    return [dict(k="walec", n="Strój", kosc=kosc, p=(x, y, 0), r=(0, 0, 0), s=(2 * r, gr, 2 * r), c=c, m="zwykly", seg=n),
            dict(k="walec", n="Strój", kosc=kosc, p=(x, y, 0), r=(0, 0, 0), s=(2 * r - .14, gr + .05, 2 * r - .14), c=c2, m="zwykly", seg=n)]


def ubranie():
    w, T = [], "UpperTorso"
    for s in (1, -1):
        w.append(pioro(T, .42 * s, 1.88, .05 * s, 1.30, .552, .26, .05, TURKUS, .16, .05))  # wyłogi ze złotą lamówką
        w.append(pioro(T, .27 * s, 1.88, .02 * s, 1.42, .580, .05, .04, ZLOTO, .05, .04))
        for y in (1.52, 1.34, 1.16):
            w.append(krazek(T, (.47 * s, y, .555), .12, .12, .06, ZLOTO, 6))
    # brosza: turkusowa planeta z przechylonym pierścieniem
    w += [krazek(T, (0, 1.36, .605), .34, .34, .06, TURKUS2), krazek(T, (0, 1.37, .630), .28, .28, .06, TURKUS), b(T, (-.05, 1.43, .664), (.08, .05, .02), KREM)]
    w += [b(T, (0, 1.36, .668), (.52, .060, .03), ZLOTO, r=(0, 0, 18)), b(T, (0, 1.36, .672), (.30, .022, .03), ZLOTO2, r=(0, 0, 18))]
    w += [b(T, (0, 1.03, .590), (.34, .22, .05), ZLOTO2, f=.02), b(T, (0, 1.03, .620), (.16, .16, .06), KREM, r=(0, 0, 45), f=.02)]  # klamra: gwiazdka na pasie
    for s in (1, -1):  # poły kaftana
        w.append(b("LowerTorso", (.36 * s, .78, .535), (.62, .36, .05), GRANAT2, r=(-6, 0, 0)))
        w.append(b("LowerTorso", (.36 * s, .615, .555), (.64, .05, .06), ZLOTO, r=(-6, 0, 0)))
        w.append(b("LowerTorso", (.36 * s, .78, -.535), (.62, .36, .05), GRANAT2, r=(6, 0, 0)))
        w.append(b("LowerTorso", (.36 * s, .615, -.555), (.64, .05, .06), ZLOTO, r=(6, 0, 0)))
        k = "Left" if s > 0 else "Right"
        # naramiennik: złoty łuk z turkusowym wierzchem
        w += [b(T, (.80 * s, 1.80, 0), (.52, .10, .68), ZLOTO, r=(0, 0, -10 * s), f=.03), b(T, (.79 * s, 1.87, 0), (.40, .08, .52), TURKUS, r=(0, 0, -10 * s), f=.03)]
        w += [b(k + "UpperArm", (.86 * s, 1.52, 0), (.53, .32, .53), GRANAT), b(k + "LowerArm", (.86 * s, 1.355, 0), (.51, .38, .51), GRANAT), b(k + "LowerArm", (.86 * s, 1.18, 0), (.55, .08, .55), TURKUS2)]
        w += obraczka(k + "LowerArm", .86 * s, 1.08, .43, .06, ZLOTO, JASNY)
        w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.36, .20, .36), "F28A2E"))  # nadgarstek schowany w łapie: widać go dopiero, gdy ręka się wyciąga
        w += obraczka(k + "LowerLeg", .30 * s, .25, .33, .06, ZLOTO, JASNY)
    return w


def pierscien():  # dwa cienkie kręgi z prawdziwą przerwą między nimi, żeby był pierścieniem planety, a nie rondem kapelusza; co drugi segment odrobinę ciemniejszy i niżej (ścianki nie leżą w jednej płaszczyźnie)
    w, n = [], RING["n"]
    pasy = [(1.50, 1.43, JASNY), (1.43, 1.32, ZLOTO), (1.24, 1.13, ZLOTO2), (1.13, 1.06, TURKUS)]
    for i in range(n):
        a = 2 * math.pi * (i + .5) / n
        for zew, wew, c in pasy:
            r = (zew + wew) / 2
            c2 = c if i % 2 == 0 else {JASNY: "FFE48E", ZLOTO: "F6B830", ZLOTO2: "D08420", TURKUS: "30BEBC", NOC: NOC}[c]
            w.append(b("Korona", (r * math.sin(a), RING["y"] - (.012 if i % 2 else 0), r * math.cos(a)), (2 * zew * math.tan(math.pi / n) + .01, .065, zew - wew), c2, r=(0, math.degrees(a), 0)))
    return w


def czlon(i):  # człon peleryny od zawiasu (zero) w dół; na zewnątrz (−Z) granat ze złotym brzegiem, od środka turkus
    dl, sz = CZLONY[i]
    w = [b("P", (0, -dl / 2, 0), (sz, dl + .03, .07), GRANAT if i % 2 else GRANAT2), b("P", (0, -dl / 2, .045), (sz - .06, dl + .02, .03), TURKUS2)]
    for s in (1, -1):
        w.append(b("P", (s * (sz / 2 + .01), -dl / 2, -.01), (.09, dl + .03, .11), ZLOTO))
    if i == 0:
        w += [b("P", (s * .40, -.02, .02), (.20, .20, .16), ZLOTO, f=.04) for s in (1, -1)]
    if i == 3:
        w.append(b("P", (0, -dl, -.01), (sz + .10, .10, .12), ZLOTO))
    # planeta z pierścieniem na plecach, z pikseli; reszta to gwiazdki
    P = {0: [(0, -.31, .34, .18, ZLOTO)], 1: [(0, -.10, .62, .20, ZLOTO), (0, -.29, .74, .18, ZLOTO2), (-.12, -.10, .20, .10, JASNY)], 2: [(0, -.09, .58, .18, ZLOTO2), (0, -.24, .32, .12, RUDY)]}
    for x, y, a, h, c in P.get(i, ()):
        w.append(b("P", (x, y, -.050), (a, h, .05), c))
    R = {0: [(.52, -.32, .20, .09)], 1: [(.42, -.12, .24, .09), (.16, -.22, .34, .09), (-.18, -.31, .36, .09)], 2: [(-.46, -.02, .26, .09)]}
    for x, y, a, h in R.get(i, ()):
        w.append(b("P", (x, y, -.075), (a, h, .05), KREM))
    G = {0: [(-.42, -.18, .08)], 1: [(-.56, -.10, .09), (.56, -.30, .07)], 2: [(.60, -.18, .10), (-.62, -.26, .07)], 3: [(-.40, -.13, .09), (.30, -.10, .07), (.68, -.16, .08)]}
    for x, y, q in G.get(i, ()):
        w.append(b("P", (x, y, -.045), (q, q, .05), JASNY, r=(0, 0, 45)))
    return w


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}; staw["Korona"] = staw["Head"]
    kosci = ['\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0] + 0, k["staw"][1], -k["staw"][2] + 0) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")]
    kosci.append('\t\t{ "Korona", "Head", %g, %g, %g },' % tuple(staw["Head"]))
    cialo = {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + ubranie():
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])
    ob, os_ob = Siatka(), (0, RING["y"] - 1.85, 0)
    for c in pierscien():
        ob.bryla(c, staw["Head"])
    cz = []
    for i in range(4):
        g = Siatka()
        for c in czlon(i):
            g.bryla(c, (0, 0, 0))
        cz.append(g)
    # nieruchoma peleryna dla kotka na boisku: lekko odchylona od pleców
    stala, y = Siatka(), 0
    kat = math.radians(9)
    for i, (dl, _) in enumerate(CZLONY):
        baza = len(stala.v)
        for (x, yy, z) in cz[i].v:  # układ gry: −Z przód, więc plecy to +Z
            Y0, Z0 = yy / 1000 - y, z / 1000
            stala.v.append((x, round((Y0 * math.cos(kat) - Z0 * math.sin(kat) + HAK[1] - 1.0) * 1000), round((-Y0 * math.sin(kat) + Z0 * math.cos(kat) - HAK[2]) * 1000)))
        stala.t += [(p + baza, q + baza, r + baza, c) for p, q, r, c in cz[i].t]
        y += dl
    lm = SK.miny()
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in SK.KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/planety_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    for k, s in (("UpperTorso", stala), ("Korona", ob)):
        out.append('\t\t{ kosc = "%s", neon = false, boisko = true, %s },' % (k, s.zapis()))
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny; opis pól w generatorze.", "return {",
           "\tHAK = { %g, %g, %g }, czlony = { %s }, -- zawias peleryny od ziemi w spoczynku i długości członów" % (HAK[0], HAK[1], -HAK[2], ", ".join("%g" % c[0] for c in CZLONY)), barwy, "\tsiatki = {"]
    out.append('\t\t{ cz = "Obrecz", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (*os_ob, ob.zapis()))
    for i, s in enumerate(cz):
        out.append('\t\t{ cz = "Peleryna%d", kosc = "UpperTorso", neon = false, os = { 0, 0, 0 }, %s },' % (i + 1, s.zapis()))
    for n, s, p in lm:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, *p, s.zapis()))
    open(os.path.join(CEL, "DaneStroju.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")

    def ile(x):
        return sum(len(s.t) for s in x)
    print("ciało i ubranie: siatek %d, trójkątów %d; pierścień %d, peleryna 4/%d, miny %d/%d" % (len(cialo), ile(cialo.values()), len(ob.t), ile(cz), len(lm), ile(s for _, s, _ in lm)))
    print("barw", len(SK.KOLORY), "znaków", *(os.path.getsize(os.path.join(CEL, n)) for n in ("DaneKota.luau", "DaneStroju.luau")))


if __name__ == "__main__":
    main()
