# -*- coding: utf-8 -*-
"""Strzelec UFO Invasion: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) w stroju z klubu miłośników kosmitów:
srebrna bluza z granatowymi rękawami i limonkowym brzegiem, naszywka z zielonym kosmitą, pas z klamrą, a na głowie opaska z czułkami na sprężynkach.
python -B modele/skille/ufo_kot.py  → zrodla/pojedynek/Ataki/ufo/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: czułki, świecące kulki, miny)

Podział ten sam co w midas_kot.py (stamtąd i ze skrzydla_kot.py są siatki min i zapis):
  DaneKota czyta także kotek na boisku (wspolne/Postac.luau): zna tylko kości ciała, resztę stawia w stawie głowy, dlatego kość Korona (opaska) leży w stawie głowy, a siatki z `boisko = true`
  to jego nieruchome czułki; w skillu Kot.luau je pomija i bierze ruchome z DaneStroju, zapisane w tych samych miejscach.
  DaneStroju: cz: nazwa części, kosc: przy czym stoi, os: { x, y, z } punkt obrotu względem stawu tej kości."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b  # noqa: E402
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import Siatka, krazek  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "ufo")

SREBRO, SREBRO2, SREBRO3 = "EEF2FF", "C4CEEC", "8E9AC8"
INDYGO, INDYGO2, INDYGO3 = "4C5AE0", "3A44B4", "28297C"
LIMA, LIMA2, ZIEL, ZIEL2 = "B8FF4E", "7ED63A", "8CEB58", "4FB04A"
ZOLTY, ROZ, ROZ2, TUSZ = "FFD84A", "FF6CB4", "D63C8E", "1B1625"
SK.KOLORY.clear()
SK.PRZEMALUJ = {"Koszulka": SREBRO, "Koszulka rabek": LIMA2, "Rekaw": INDYGO, "Spodenki": INDYGO3, "Nogawka": INDYGO3}
BEZ = {"Dekolt"}
KOLORY = SK.KOLORY


# ------------------------------------------------------------------ strój: bryły w układzie modelu (+Z przód, +X lewa strona kotka)
def ubranie():
    w, T = [], "UpperTorso"
    # naszywka na piersi: zielona buzia kosmity z czułkami w srebrnym kółku
    w += [krazek(T, (0, 1.37, .555), .62, .62, .05, INDYGO, 10), krazek(T, (0, 1.36, .585), .48, .48, .05, ZIEL, 8)]
    for s in (1, -1):
        w += [b(T, (.17 * s, 1.58, .590), (.13, .16, .05), ZIEL, r=(0, 0, -14 * s)), b(T, (.10 * s, 1.38, .618), (.12, .16, .03), TUSZ, r=(0, 0, 12 * s)), b(T, (.08 * s, 1.42, .640), (.035, .04, .01), "FFFFFF")]
        w.append(b(T, (.55 * s, 1.40, .50), (.10, .66, .06), LIMA2))  # limonkowe lampasy
    w.append(b(T, (0, 1.245, .618), (.10, .03, .03), TUSZ))
    # pas z klamrą
    w += [b(T, (0, 1.03, .590), (.42, .24, .05), ZOLTY, f=.02), b(T, (0, 1.03, .620), (.28, .13, .05), ROZ2, f=.03)]
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w += [b(T, (.66 * s, 1.80, 0), (.52, .13, .62), SREBRO2, f=.04), b(T, (.66 * s, 1.875, 0), (.30, .07, .34), ZOLTY, f=.02)]  # naramienniki jak małe spodki
        w += [b(k + "UpperArm", (.86 * s, 1.52, 0), (.52, .30, .52), INDYGO), b(k + "LowerArm", (.86 * s, 1.34, 0), (.50, .40, .50), INDYGO), b(k + "LowerArm", (.86 * s, 1.12, 0), (.60, .13, .60), LIMA2, f=.02), b(k + "LowerArm", (.86 * s, 1.24, 0), (.54, .05, .54), SREBRO)]
        w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.36, .20, .36), "F28A2E"))
        w += [b("LowerTorso", (.37 * s, .70, .50), (.10, .26, .05), LIMA2), b(k + "LowerLeg", (.30 * s, .27, 0), (.50, .10, .50), SREBRO, f=.02), b(k + "LowerLeg", (.30 * s, .19, 0), (.52, .06, .52), LIMA2)]
    return w


NAS = .36  # czułki stoją tyle od środka głowy
OSC = (NAS, 3.43, .30)


def opaska():  # łuk na czubku głowy, między uszami
    H, w = "Korona", []
    w.append(b(H, (0, 3.37, .30), (1.04, .10, .20), INDYGO, f=.02))
    w.append(b(H, (0, 3.41, .30), (.80, .05, .13), LIMA))
    for s in (1, -1):
        w += [b(H, (.57 * s, 3.29, .30), (.12, .24, .20), INDYGO2, f=.02), b(H, (NAS * s, 3.42, .30), (.22, .08, .22), SREBRO2)]
    return w


def sprezynka(s):
    w = []
    for i in range(6):
        y = 3.47 + .095 * i
        w.append(b("Korona", (NAS * s + (.045 if i % 2 else -.045), y, .30), (.15, .065, .15), SREBRO if i % 2 else SREBRO3, r=(0, 0, 10 if i % 2 else -10)))
    return w


def kulka(s):
    x, y = NAS * s, 4.13
    return [b("Korona", (x, y, .30), (.36, .36, .36), "FFFFFF", f=.09)]


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}; staw["Korona"] = staw["Head"]
    kosci = ['\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0] + 0, k["staw"][1], -k["staw"][2] + 0) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")]
    kosci.append('\t\t{ "Korona", "Head", %g, %g, %g },' % tuple(staw["Head"]))
    cialo = {}
    for c in [c for c in d["czesci"] if c["n"] not in BEZ] + ubranie() + opaska():
        cialo.setdefault(c["kosc"], Siatka()).bryla(c, staw[c["kosc"]])

    def z_bryl(lista, st):
        g = Siatka()
        for c in lista:
            g.bryla(c, st)
        return g
    wzg = lambda p, st: (-(p[0] - st[0]), p[1] - st[1], -(p[2] - st[2]))  # punkt modelu → układ gry względem stawu
    ruch = []
    for s, l in ((-1, "P"), (1, "L")):  # P: prawa strona kotka
        os_ = wzg((OSC[0] * s, OSC[1], OSC[2]), staw["Head"])
        ruch += [("Czulek" + l, False, z_bryl(sprezynka(s), staw["Head"]), os_), ("Kulka" + l, True, z_bryl(kulka(s), staw["Head"]), os_)]
    stale = Siatka()  # kotek na boisku: nieruchome czułki, kulki w zwykłym różu
    for s in (1, -1):
        for c in sprezynka(s) + [dict(kulka(s)[0], c=ROZ)]:
            stale.bryla(c, staw["Head"])
    lm = [m for m in SK.miny() if m[0] in ("BialkoP", "BialkoL", "ZrenP", "ZrenL", "BrewP", "BrewL", "Pysk", "Dmuch", "Policzki")]
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/ufo_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    out.append('\t\t{ kosc = "Korona", neon = false, boisko = true, %s },' % stale.zapis())
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny; opis pól w generatorze.", "return {", barwy, "\tsiatki = {"]
    for n, neon, s, p in ruch:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = %s, os = { %.3f, %.3f, %.3f }, %s },' % (n, "true" if neon else "false", *p, s.zapis()))
    for n, s, p in lm:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, *p, s.zapis()))
    open(os.path.join(CEL, "DaneStroju.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    ile = lambda x: sum(len(s.t) for s in x)
    print("ciało i ubranie: siatek %d, trójkątów %d" % (len(cialo), ile(cialo.values())))
    print("ruchome:", ", ".join("%s %d" % (n, len(s.t)) for n, _, s, _ in ruch), "| miny", len(lm), ile(s for _, s, _ in lm))


if __name__ == "__main__":
    main()
