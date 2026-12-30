# -*- coding: utf-8 -*-
"""Strzelec Magma Hammer: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) w stroju kowala: grafitowa koszula z podwiniętymi rękawami,
skórzany fartuch z mosiężnymi sprzączkami i żarzącą się łapką, gruba rękawica na lewej łapie, gogle na czole, a w skillu także mały młotek (ten sam kształt co olbrzym).
python -B modele/skille/mlot_kot.py  → zrodla/pojedynek/Ataki/mlot/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: gogle, młotek w dwóch częściach, miny)

Podział ten sam co w midas_kot.py: DaneKota czyta także kotek na boisku (wspolne/Postac.luau); siatki z `boisko = true` to nieruchome gogle dla niego, w skillu Kot.luau je pomija.
DaneStroju: cz: nazwa części, kosc: przy czym stoi, os: { x, y, z } punkt obrotu względem stawu tej kości.
Młotek leży w prawej łapie tak, że trzonek idzie w przód (−Z w grze), a głowica bije w dół (−Y): przy opuszczonej ręce wystaje przed kotka."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b  # noqa: E402
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import Siatka, elipsa, krazek, plytka  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "mlot")

GRAF, GRAF2, GRAF3 = "4A4258", "342D42", "231E30"
SKORA, SKORA2, SKORA3, SZEW = "A2592F", "7E4224", "57301F", "E0A062"
MOS, MOS2, BLASK = "FFC247", "D98A26", "FFF0B0"
ZAR, ZAR2, ZAR3 = "FF8A1E", "FFCB4A", "E0481A"
BAZ, BAZ2, ZEL, ZEL2 = "4B3A44", "6A535A", "D6CCDA", "9A90AC"
TUSZ = "1B1625"
SK.KOLORY.clear()
SK.PRZEMALUJ = {"Koszulka": GRAF, "Koszulka rabek": GRAF2, "Rekaw": GRAF, "Spodenki": GRAF3, "Nogawka": GRAF3}
BEZ = {"Dekolt"}
KOLORY = SK.KOLORY


# ------------------------------------------------------------------ strój: bryły w układzie modelu (+Z przód, +X lewa strona kotka)
def ubranie():
    w, T, L = [], "UpperTorso", "LowerTorso"
    # fartuch: śliniak na piersi, szerszy pas, dół do kolan w trzech płatach
    w.append(b(T, (0, 1.40, .545), (.86, .62, .07), SKORA, f=.02))
    w.append(b(T, (0, 1.69, .560), (.90, .08, .08), SKORA3))
    for x in (-.40, .40):
        w.append(b(T, (x, 1.40, .585), (.035, .56, .02), SZEW))
    w.append(b(T, (0, 1.075, .555), (1.26, .17, .11), SKORA3, f=.02))
    w.append(b(T, (0, 1.075, .620), (.30, .22, .05), MOS, f=.02)); w.append(b(T, (0, 1.075, .650), (.17, .11, .04), SKORA3))
    for s in (1, -1):  # szelki z mosiężnymi guzikami, idą przez barki na plecy
        w.append(b(T, (.36 * s, 1.78, .44), (.17, .30, .30), SKORA2, r=(38, 0, 0), f=.02))
        w.append(b(T, (.36 * s, 1.55, -.545), (.17, .70, .06), SKORA2, r=(0, 0, 14 * s)))
        w.append(krazek(T, (.33 * s, 1.64, .600), .14, .14, .05, MOS))
        w.append(b(T, (.64 * s, 1.075, .10), (.08, .16, .98), SKORA3))
    w.append(b(T, (0, 1.075, -.545), (1.26, .16, .08), SKORA3))
    # żarząca się łapka na śliniaku
    w.append(b(T, (0, 1.33, .592), (.28, .19, .04), ZAR, f=.01))
    for x, y in ((-.19, 1.44), (-.07, 1.51), (.07, 1.51), (.19, 1.44)):
        w.append(b(T, (x, y, .592), (.095, .11, .04), ZAR2 if abs(x) < .1 else ZAR))
    # dół fartucha: środek i dwa boczne płaty, z ciemnym brzegiem i kieszenią
    w.append(b(L, (0, .72, .565), (.66, .56, .06), SKORA, f=.01)); w.append(b(L, (0, .455, .570), (.68, .06, .07), SKORA3))
    w.append(b(L, (0, .84, .600), (.36, .20, .04), SKORA2)); w.append(b(L, (0, .95, .605), (.38, .04, .05), SZEW))
    for s in (1, -1):
        w.append(b(L, (.47 * s, .74, .53), (.34, .50, .06), SKORA2, r=(0, 20 * s, 0))); w.append(b(L, (.47 * s, .50, .535), (.35, .05, .07), SKORA3, r=(0, 20 * s, 0)))
        w.append(b(L, (.68 * s, .80, .18), (.07, .36, .56), SKORA2)); w.append(b(L, (.68 * s, .63, .18), (.08, .05, .57), SKORA3))
        k = "Left" if s > 0 else "Right"
        # podwinięty rękaw: gruby wałek w żarowym kolorze, pod nim futro
        w.append(b(k + "UpperArm", (.86 * s, 1.52, 0), (.53, .32, .53), GRAF))
        w.append(b(k + "LowerArm", (.86 * s, 1.38, 0), (.62, .15, .62), GRAF2, f=.03)); w.append(b(k + "LowerArm", (.86 * s, 1.30, 0), (.58, .05, .58), ZAR3))
        w.append(b(k + "LowerArm", (.86 * s, 1.13, 0), (.45, .36, .45), "F28A2E")); w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.40, .20, .40), "F28A2E"))
        w.append(b(k + "LowerLeg", (.30 * s, .25, 0), (.50, .09, .50), SKORA3, f=.02))
    # gruba rękawica kowalska na lewej łapie
    w += [b("LeftHand", (.86, 1.02, 0), (.66, .17, .66), SKORA2, f=.03), b("LeftHand", (.86, 1.10, 0), (.68, .05, .68), SZEW), b("LeftHand", (.86, .80, 0), (.62, .40, .58), SKORA, f=.09), b("LeftHand", (.86, .80, .285), (.26, .16, .04), SKORA3)]
    # skórzany pasek na prawym nadgarstku
    w.append(b("RightLowerArm", (-.86, 1.00, 0), (.48, .10, .48), SKORA3)); w.append(b("RightLowerArm", (-.86, 1.00, .245), (.12, .12, .03), MOS))
    return w


OSG = (0, 3.13, .86)  # gogle na czole: środek między szkłami


def gogle():
    w, H, (x0, y0, z0) = [], "Korona", OSG
    w.append(b(H, (0, y0, z0 - .06), (1.80, .13, .06), SKORA3))
    for s in (1, -1):
        w.append(b(H, (.885 * s, y0, .30), (.05, .13, 1.10), SKORA3))
        w.append(krazek(H, (.40 * s, y0, z0 + .02), .60, .54, .16, MOS2, 10)); w.append(krazek(H, (.40 * s, y0, z0 + .09), .54, .48, .08, MOS, 10))
        w.append(krazek(H, (.40 * s, y0, z0 + .115), .43, .38, .06, ZAR3, 10)); w.append(krazek(H, (.40 * s, y0 + .02, z0 + .125), .34, .29, .05, ZAR, 10))
        w.append(b(H, (.33 * s + .02, y0 + .09, z0 + .155), (.13, .07, .02), BLASK, r=(0, 0, 24))); w.append(b(H, (.33 * s + .11, y0 + .02, z0 + .155), (.06, .05, .02), ZAR2, r=(0, 0, 24)))
        w.append(b(H, (.70 * s, y0, z0 - .01), (.08, .17, .12), MOS))
    w.append(b(H, (0, y0, z0 + .04), (.18, .10, .10), MOS2, f=.02))
    w.append(b(H, (0, y0, -.80), (1.80, .13, .06), SKORA3))
    return w


DL = 1.18  # od środka łapy do środka głowicy


def mlotek():  # → trzonek, głowica (układ modelu, łapa w (−.86, .80, 0))
    k, x, y = "RightHand", -.86, .80
    t = [b(k, (x, y, .34), (.17, .19, 1.50), SKORA2, f=.02), b(k, (x, y, -.44), (.25, .27, .14), ZEL2, f=.02), b(k, (x, y, .30), (.20, .22, .10), SZEW), b(k, (x, y, .80), (.21, .23, .09), MOS)]
    z, g = DL, []
    g.append(b(k, (x, y, z), (.52, .56, .52), BAZ, f=.05))
    for s in (1, -1):
        g.append(b(k, (x, y + .32 * s, z), (.60, .14, .60), ZEL, f=.02)); g.append(b(k, (x, y + .42 * s, z), (.46, .09, .46), ZAR3)); g.append(b(k, (x, y + .455 * s, z), (.34, .05, .34), ZAR2))
        g.append(b(k, (x + .262 * s, y - .04, z), (.03, .17, .22), ZAR2))  # łapka po obu stronach
        for dz, dy in ((-.15, .06), (-.05, .12), (.05, .12), (.15, .06)):
            g.append(b(k, (x + .262 * s, y + dy, z + dz), (.03, .09, .075), ZAR))
        g.append(b(k, (x + .12 * s, y + .10 * s, z + .262), (.05, .30, .03), ZAR)); g.append(b(k, (x + .03 * s, y - .02 * s, z + .262), (.17, .05, .03), ZAR3))
    g.append(b(k, (x, y, z + .30), (.24, .26, .12), MOS2, f=.02))
    return t, g


def miny():
    w = [m for m in SK.miny() if m[0] in ("BialkoP", "BialkoL", "ZrenP", "ZrenL", "BrewP", "BrewL", "Pysk", "Dmuch", "Policzki")]
    s = Siatka(); g = .44  # zaciśnięte zęby: dwa rzędy, drżą razem z kotkiem
    plytka(s, 0, g, .66, .30, .835, TUSZ, .05)
    for i in range(5):
        for j in (-1, 1):
            plytka(s, (i - 2) * .118, g + j * .062, .098, .098, .846, "FFFFFF" if (i + j) % 2 else "F1E8E0")
    w.append(("Zeby", s, (0, g, -.82)))
    return w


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
    trz, gl = mlotek()
    ruch = [("Gogle", "Korona", z_bryl(gogle(), staw["Head"]), wzg(OSG, staw["Head"])),
            ("MlTrzon", "RightHand", z_bryl(trz, staw["RightHand"]), wzg((-.86, .80, 0), staw["RightHand"])),
            ("MlGlowa", "RightHand", z_bryl(gl, staw["RightHand"]), wzg((-.86, .80, DL), staw["RightHand"]))]
    lm = miny()
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/mlot_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    out.append('\t\t{ kosc = "Korona", neon = false, boisko = true, %s },' % ruch[0][2].zapis())
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny; opis pól w generatorze.", "return {", "\tDL = %g, -- od łapy do głowicy młotka (skala 1)" % DL, barwy, "\tsiatki = {"]
    for n, k, s, p in ruch:
        out.append('\t\t{ cz = "%s", kosc = "%s", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, k, *p, s.zapis()))
    for n, s, p in lm:
        out.append('\t\t{ cz = "%s", kosc = "Korona", neon = false, os = { %.3f, %.3f, %.3f }, %s },' % (n, *p, s.zapis()))
    open(os.path.join(CEL, "DaneStroju.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    ile = lambda x: sum(len(s.t) for s in x)
    print("ciało i ubranie: siatek %d, trójkątów %d" % (len(cialo), ile(cialo.values())))
    print("ruchome:", ", ".join("%s %d" % (n, len(s.t)) for n, _, s, _ in ruch), "| miny", len(lm), ile(s for _, s, _ in lm))
    print("barw %d, znaków %d i %d" % (len(KOLORY), *(os.path.getsize(os.path.join(CEL, n)) for n in ("DaneKota.luau", "DaneStroju.luau"))))


if __name__ == "__main__":
    main()
