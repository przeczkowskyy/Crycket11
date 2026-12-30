# -*- coding: utf-8 -*-
"""Strzelec Pufferfish Panic: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój nurka: morska pianka z żółtym pasem, muszla z perłą na piersi,
maska do nurkowania na czole, fajka z boku głowy i żółte płetwy na łapach.
python -B modele/skille/rozdymka_kot.py  → zrodla/pojedynek/Ataki/rozdymka/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: maska, fajka, miny)

Podział jak w midas_kot.py: siatki z `boisko = true` to nieruchoma maska i fajka dla kotka na boisku (wspolne/Postac.luau); w skillu Kot.luau je pomija i bierze ruchome z DaneStroju,
zapisane w tych samych miejscach. DaneStroju: cz: nazwa części, kosc: przy czym stoi, os: { x, y, z } punkt obrotu względem stawu głowy."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b  # noqa: E402
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import Siatka, elipsa, krazek, plytka  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "rozdymka")

MORZE, MORZE2, GLEBIA = "15A0B4", "0E7C96", "0B4668"
ZOLTY, ZOLTY2, KREMOWY = "FFC22E", "EE9320", "FFF1C8"
KORAL, KORAL2, KORAL3 = "FF6B4E", "D8443A", "FFB09A"
SZKLO, SZKLO2, BLASK, PERLA = "8FE6F4", "4FBEDC", "FFFFFF", "FFF6EE"
TUSZ = "1B1625"
SK.KOLORY.clear()
SK.PRZEMALUJ = {"Koszulka": MORZE, "Koszulka rabek": ZOLTY, "Rekaw": MORZE2, "Spodenki": GLEBIA, "Nogawka": GLEBIA}
BEZ = {"Dekolt"}
KOLORY = SK.KOLORY


# ------------------------------------------------------------------ strój: bryły w układzie modelu (+Z przód, +X lewa strona kotka)
def ubranie():
    w, T = [], "UpperTorso"
    # pianka: jasny środek z suwakiem, żółte lampasy, muszla z perłą
    w += [b(T, (0, 1.42, .545), (.62, .78, .04), MORZE2), b(T, (0, 1.42, .570), (.05, .78, .02), KREMOWY)]
    for s in (1, -1):
        w.append(b(T, (.36 * s, 1.42, .550), (.09, .78, .04), ZOLTY))
        w.append(b(T, (.715 * s, 1.42, 0), (.03, .78, .18), ZOLTY))
        w.append(b(T, (.36 * s, 1.42, -.545), (.09, .78, .03), ZOLTY))
    for i, k in enumerate((-50, -25, 0, 25, 50)):  # muszla: pięć żeber w wachlarzu
        a = math.radians(k)
        w.append(b(T, (.17 * math.sin(a), 1.46 + .17 * math.cos(a), .600), (.115, .30, .06), KORAL if i % 2 else KORAL3, r=(0, 0, -k)))
    w += [b(T, (0, 1.40, .605), (.22, .10, .07), KORAL2), krazek(T, (0, 1.47, .640), .17, .17, .08, PERLA, 8), b(T, (.03, 1.50, .685), (.05, .05, .02), BLASK)]
    w += [b(T, (0, 1.03, .590), (.34, .20, .05), ZOLTY2, f=.02), b(T, (0, 1.03, .620), (.22, .11, .04), KREMOWY)]
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w += [b(k + "UpperArm", (.86 * s, 1.52, 0), (.52, .30, .52), MORZE2), b(k + "LowerArm", (.86 * s, 1.36, 0), (.50, .34, .50), MORZE2), b(k + "LowerArm", (.86 * s, 1.17, 0), (.56, .10, .56), ZOLTY, f=.02)]
        w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.36, .20, .36), "F28A2E"))  # nadgarstek: widać go dopiero, gdy ręka się wyciąga
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.60, .07, .62), ZOLTY))
        # płetwa: but z paskiem i trzy żebra, które rozchodzą się ku przodowi
        f = k + "Foot"
        w += [b(f, (.30 * s, .10, .14), (.56, .20, .60), ZOLTY), b(f, (.30 * s, .205, .10), (.58, .05, .16), KORAL)]
        for q, (dx, c) in enumerate(((-.21, ZOLTY2), (0, ZOLTY), (.21, ZOLTY2))):
            w.append(b(f, (.30 * s + dx, .075, .74 - .05 * abs(dx) / .21), (.215, .10, .76), c, r=(0, 14 * dx / .21, 0)))
        w.append(b(f, (.30 * s, .085, .47), (.60, .13, .10), KORAL2))
    return w


OSM = (0, 3.06, .70)  # maska przechyla się na czole wokół dolnej krawędzi


def maska():
    w, H = [], "Korona"
    y, z, k = 3.33, .72, -16  # środek i pochylenie do tyłu
    def daj(x, dy, dz, s, c, f=0):  # część maski w jej własnym układzie
        a = math.radians(k)
        w.append(b(H, (x, y + dy * math.cos(a) - dz * math.sin(a), z + dy * math.sin(a) + dz * math.cos(a)), s, c, r=(k, 0, 0), f=f))
    daj(0, 0, 0, (1.42, .58, .20), KORAL, .05)
    daj(0, 0, .09, (1.28, .46, .08), TUSZ, .03)
    for s in (1, -1):
        daj(.325 * s, .01, .135, (.54, .36, .05), SZKLO, .03)
        daj(.325 * s, -.115, .150, (.50, .10, .04), SZKLO2)
        daj(.325 * s - .13, .095, .165, (.14, .08, .02), BLASK)
        daj(.325 * s - .04, .02, .165, (.06, .06, .02), BLASK)
        daj(.76 * s, 0, -.06, (.12, .26, .16), KORAL2)
        w.append(b(H, (.872 * s, 3.27, .18), (.05, .15, .96), GLEBIA, r=(8, 0, 0)))  # pasek
    daj(0, -.15, .15, (.16, .20, .10), KORAL2)
    w.append(b(H, (0, 3.19, -.775), (1.74, .15, .06), GLEBIA))
    return w


OSF = (-.98, 3.12, .06)


def fajka():  # po prawej stronie kotka: rurka z koralową końcówką, u dołu zagięta
    w, H, x = [], "Korona", -.98
    w += [b(H, (x, 3.30, .02), (.17, 1.34, .17), KREMOWY, f=.03)]
    w += [b(H, (x, y, .02), (.185, .12, .185), KORAL) for y in (2.86, 3.30)]
    w += [b(H, (x, 4.02, .02), (.22, .26, .22), KORAL, f=.03), b(H, (x, 2.60, .11), (.17, .17, .36), KREMOWY, f=.03), b(H, (x, 2.60, .30), (.20, .20, .10), KORAL2, f=.02)]
    w.append(b(H, (x + .05, 3.16, .02), (.16, .16, .24), GLEBIA))
    return w


def policzki():  # dwa okrągłe, czerwone balony i mały dzióbek z ustami w środku; każdy balon to trzy skrzyżowane klocki
    s, st = Siatka(), (0, 1.85, 0)
    plytka(s, 0, .455, .60, .24, .812, SK.MORDKA)
    for z in (1, -1):
        for w, k in (((.62, .40, .40), "FF8272"), ((.44, .58, .40), "FF8272"), ((.50, .48, .52), "FF9684")):
            s.bryla(dict(b("Korona", (-.53 * z, 2.29, .80), w, k, f=.06)), st)
        elipsa(s, .56 * z, .42, .17, .15, 1.068, "F2584E", 0, 8)
        plytka(s, .56 * z - .10, .60, .10, .09, 1.068, "FFE4DA", .01)
    s.bryla(dict(b("Korona", (0, 2.27, .84), (.26, .24, .20), "E8A27C", f=.05)), st)
    plytka(s, 0, .42, .12, .10, .948, "5A1830", .01)
    return ("Policzki", s, (0, .43, -.76))


def miny():
    return [m for m in SK.miny() if m[0] in ("BialkoP", "BialkoL", "ZrenP", "ZrenL", "BrewP", "BrewL", "Pysk", "Dmuch")] + [policzki()]


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}; staw["Korona"] = staw["Head"]
    kosci = ['\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0] + 0, k["staw"][1], -k["staw"][2] + 0) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")]
    kosci.append('\t\t{ "Korona", "Head", %g, %g, %g },' % tuple(staw["Head"]))
    cialo = {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + ubranie():
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])

    def z_bryl(lista, st):
        g = Siatka()
        for c in lista:
            g.bryla(c, st)
        return g
    wzg = lambda p, st: (-(p[0] - st[0]), p[1] - st[1], -(p[2] - st[2]))  # punkt modelu → układ gry względem stawu
    ruch = [("Maska", "Korona", z_bryl(maska(), staw["Head"]), wzg(OSM, staw["Head"])), ("Fajka", "Korona", z_bryl(fajka(), staw["Head"]), wzg(OSF, staw["Head"]))]

    def zlacz(lista):
        w = Siatka()
        for s in lista:
            o = len(w.v); w.v += s.v; w.t += [(a + o, e + o, f + o, c) for a, e, f, c in s.t]
        return w
    stale = [("Korona", zlacz([s for _, _, s, _ in ruch]))]
    lm = miny()
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/rozdymka_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    for k, s in stale:
        out.append('\t\t{ kosc = "%s", neon = false, boisko = true, %s },' % (k, s.zapis()))
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny; opis pól w generatorze.", "return {", barwy, "\tsiatki = {"]
    for n, k, s, p in ruch:
        out.append('\t\t{ cz = "%s", kosc = "%s", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, k, *p, s.zapis()))
    for n, s, p in lm:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, *p, s.zapis()))
    open(os.path.join(CEL, "DaneStroju.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    ile = lambda x: sum(len(s.t) for s in x)
    print("ciało i ubranie: siatek %d, trójkątów %d" % (len(cialo), ile(cialo.values())))
    print("ruchome:", ", ".join("%s %d" % (n, len(s.t)) for n, _, s, _ in ruch), "| miny", len(lm), ile(s for _, s, _ in lm))
    print("kotek na boisku: %d trójkątów, barw %d, znaków %d i %d" % (ile(cialo.values()) + ile(s for _, s in stale), len(KOLORY), *(os.path.getsize(os.path.join(CEL, n)) for n in ("DaneKota.luau", "DaneStroju.luau"))))


if __name__ == "__main__":
    main()
