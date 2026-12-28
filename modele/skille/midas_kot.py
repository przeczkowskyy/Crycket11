# -*- coding: utf-8 -*-
"""Strzelec Midas Paw: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i strój z banera (swiat/midas/scena.py):
śliwkowa tunika ze złotym pasem i guzikami, kołnierz z gronostaja, karmazynowy płaszcz, korona, a w skillu także złota rękawica z rubinowymi opuszkami.
python -B modele/skille/midas_kot.py  → zrodla/pojedynek/Ataki/midas/DaneKota.luau (ciało i ubranie) i DaneStroju.luau (to, co się rusza: płaszcz, korona, rękawica, miny)

Podział ten sam co w skrzydla_kot.py (stamtąd są też siatki min i zapis):
  DaneKota czyta także kotek na boisku (wspolne/Postac.luau): zna tylko kości ciała, resztę stawia w stawie głowy, dlatego kość Korona leży w stawie głowy, a siatki z `boisko = true`
  to nieruchomy płaszcz i korona dla niego; w skillu Kot.luau je pomija i bierze ruchome z DaneStroju, zapisane w tych samych miejscach (nic nie przeskakuje na początku skilla).
  DaneStroju: cz: nazwa części, kosc: przy czym stoi, os: { x, y, z } punkt obrotu względem stawu tej kości."""
import math, os, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.dirname(TU)]
from lod_kot import C11, KW, b  # noqa: E402
import skrzydla_kot as SK  # noqa: E402
from skrzydla_kot import Siatka, elipsa, krazek, plytka  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "midas")

SLIWA, SLIWA2, SLIWA3 = "6A1A5C", "4A1046", "360A36"
ZLOTO, ZLOTO2, ZLOTO3, BLASK = "FFC93A", "E89A22", "B8650F", "FFF0B0"
KARM, KARM2, KARM3 = "D3204F", "A81644", "7C0C38"
GRONO, GRONO2, CETKA = "FFF9F0", "E8D6E0", "2A0F22"
RUBIN, RUBIN2, ROZ, TUSZ = "F23E70", "A8154A", "FFC2D2", "1B1625"
SK.KOLORY.clear()
SK.PRZEMALUJ = {"Koszulka": SLIWA, "Koszulka rabek": ZLOTO, "Rekaw": SLIWA, "Spodenki": SLIWA3, "Nogawka": SLIWA3}
BEZ = {"Dekolt"}
KOLORY = SK.KOLORY


def zab(kosc, p, s, gora, c, r=(0, 0, 0)):  # klocek zwężający się ku górze
    return dict(k="ostroslup", n="Strój", kosc=kosc, p=p, r=r, s=s, c=c, m="zwykly", gora=gora)


# ------------------------------------------------------------------ strój: bryły w układzie modelu (+Z przód, +X lewa strona kotka)
def ubranie():
    w, T = [], "UpperTorso"
    for i in range(12):  # kołnierz z gronostaja: puchate kostki w podkowie, na co drugiej czarny ogonek
        a = 2 * math.pi * (i + .5) / 12
        x, z = .84 * math.sin(a), .70 * math.cos(a)
        kat = math.degrees(math.atan2(.84 * math.sin(a), .70 * math.cos(a)))
        d = .10 * max(0, math.cos(a))  # z przodu opada
        w.append(b(T, (x, 1.76 - d, z), (.45, .36 if i % 2 else .31, .32), GRONO if i % 2 else GRONO2, r=(0, kat, 0), f=.09))
        if i % 2 == 0:
            n = math.hypot(.84 * math.sin(a), .70 * math.cos(a)); ux, uz = .84 * math.sin(a) / n, .70 * math.cos(a) / n
            w.append(b(T, (x + .165 * ux, 1.75 - d, z + .165 * uz), (.08, .15, .03), CETKA, r=(0, kat, 0)))
    # brosza pod kołnierzem, guziki, klamra na złotym pasie (pas to rąbek koszulki)
    w += [krazek(T, (0, 1.50, .72), .30, .30, .10, ZLOTO), krazek(T, (0, 1.50, .775), .19, .19, .06, RUBIN), b(T, (.035, 1.54, .807), (.055, .055, .02), ROZ)]
    w += [b(T, (0, 1.28, .545), (.30, .44, .03), SLIWA2)]
    w += [krazek(T, (0, y, .565), .12, .12, .06, ZLOTO, 6) for y in (1.32, 1.18)]
    w += [b(T, (0, 1.03, .590), (.42, .25, .05), ZLOTO2, f=.02), b(T, (0, 1.03, .620), (.31, .16, .06), RUBIN, f=.04), b(T, (.07, 1.06, .652), (.09, .04, .02), ROZ)]
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        # poły tuniki ze złotym brzegiem: przód, bok i tył
        for x, z, o, sz in ((.37 * s, .515, 0, .60), (.37 * s, -.515, 180, .60), (.70 * s, 0, 90 * s, .86)):
            w.append(b("LowerTorso", (x, .80, z), (sz, .34, .07), SLIWA, r=(0, o, 0)))
            w.append(b("LowerTorso", (x * (1.012 if o else 1), .625, z * 1.012), (sz + .02, .07, .09), ZLOTO, r=(0, o, 0)))
        # rękaw, złoty mankiet, a pod nim nadgarstek (widać go dopiero, gdy ręka się wyciąga)
        w += [b(k + "UpperArm", (.86 * s, 1.52, 0), (.53, .32, .53), SLIWA), b(k + "LowerArm", (.86 * s, 1.34, 0), (.51, .40, .51), SLIWA), b(k + "LowerArm", (.86 * s, 1.105, 0), (.62, .12, .62), ZLOTO, f=.02), b(k + "LowerArm", (.86 * s, 1.185, 0), (.56, .05, .56), KARM2)]
        w.append(b(k + "LowerArm", (.86 * s, .98, 0), (.36, .20, .36), "F28A2E"))
        w.append(b(k + "LowerLeg", (.30 * s, .25, 0), (.48, .08, .48), ZLOTO, f=.02))
    return w


HAK = (0, 1.80, -.62)  # zawias płaszcza na plecach
CZLONY = [(.44, 1.42), (.42, 1.68), (.38, 1.90)]  # człon płaszcza: długość, szerokość


def plaszcz(nr):  # jeden człon, wisi prosto w dół od HAK
    w, (dl, sz), k = [], CZLONY[nr], "UpperTorso"
    y = HAK[1] - sum(c[0] for c in CZLONY[:nr]) - dl / 2
    for j in range(5):  # pionowe fałdy: na przemian jaśniejsze i ciemniejsze, środkowe trochę cofnięte
        q = sz / 5
        w.append(b(k, ((j - 2) * q, y, HAK[2] - (.045 if j % 2 else 0)), (q + .012, dl + .03, .10), KARM if j % 2 else KARM2))
    w.append(b(k, (0, y, HAK[2] + .06), (sz - .06, dl + .02, .03), KARM3))  # podszewka
    for s in (1, -1):  # gronostajowy brzeg
        w.append(b(k, (s * (sz / 2 + .03), y, HAK[2] - .01), (.13, dl + .03, .17), GRONO))
        w.append(b(k, (s * (sz / 2 + .03), y + .02, HAK[2] - .10), (.05, .13, .02), CETKA))
    if nr == 1:  # odcisk złotej łapy na plecach
        w.append(b(k, (0, y - .03, HAK[2] - .11), (.44, .28, .05), ZLOTO))
        for x, dy in ((-.33, .16), (-.12, .27), (.12, .27), (.33, .16)):
            w.append(b(k, (x, y + dy, HAK[2] - .11), (.17, .19, .05), ZLOTO))
    if nr == 2:
        d = y - dl / 2 - .04
        for j in range(9):
            q = (sz + .14) / 9
            w.append(b(k, ((j - 4) * q, d - (.03 if j % 2 else 0), HAK[2] - .015), (q + .01, .19, .18), GRONO if j % 2 else GRONO2))
            if j % 2:
                w.append(b(k, ((j - 4) * q, d - .03, HAK[2] - .112), (.05, .11, .02), CETKA))
    return w


OSK = (0, 3.35, .06)  # korona stoi na czubku głowy, między uszami


def korona():
    w, H, R = [], "Korona", .43
    for i in range(8):
        a = math.radians(45 * i); s, c = math.sin(a), math.cos(a); o = 45 * i
        x, z = OSK[0] + R * s, OSK[2] + R * c
        w.append(b(H, (x, OSK[1] + .045, z), (.40, .10, .12), ZLOTO2, r=(0, o, 0)))
        w.append(b(H, (x, OSK[1] + .16, z), (.37, .16, .09), ZLOTO, r=(0, o, 0)))
        wys = .30 if i % 2 == 0 else .22
        w.append(zab(H, (x * 1.0 + .01 * s, OSK[1] + .24 + wys / 2, z + .01 * c), (.34, wys, .09), (.07, .07), ZLOTO, r=(0, o, 0)))
        w.append(b(H, (x + .03 * s, OSK[1] + .28 + wys, z + .03 * c), (.13, .13, .13), RUBIN if i % 2 == 0 else BLASK, r=(0, o + 45, 0)))
        w.append(b(H, (x + .055 * s, OSK[1] + .155, z + .055 * c), (.13, .11, .04), RUBIN if i % 2 == 0 else "FFE27C", r=(0, o, 0)))
    w.append(b(H, (0, OSK[1] + .11, OSK[2]), (.70, .20, .70), KARM2))  # aksamit w środku
    return w


DLON = (-.86, 1.07, 0)


def rekawica():  # prawa dłoń w spoczynku wisi; wnętrze dłoni z opuszkami patrzy do tyłu modelu (gdy ręka w górze: na widza); kształt jak ogromna łapa: szeroka dłoń i cztery osobne palce
    w, k, x = [], "RightHand", -.86
    w.append(b(k, (x, 1.095, 0), (.70, .13, .66), ZLOTO2, f=.03))
    w.append(b(k, (x, 1.010, 0), (.60, .06, .56), RUBIN))
    w.append(b(k, (x, .785, 0), (.82, .42, .48), ZLOTO, f=.10))
    for i, (dx, y, r) in enumerate(((-.325, .545, 15), (-.112, .475, 5), (.112, .475, -5), (.325, .545, -15))):  # cztery palce, rozstawione
        w.append(b(k, (x + dx, y, 0), (.20, .30, .42), ZLOTO if i % 2 else "FFD65E", f=.06, r=(0, 0, r)))
        w.append(b(k, (x + dx * 1.03, y - .015, -.215), (.115, .165, .06), RUBIN, r=(0, 0, r)))
    w.append(b(k, (x, .82, -.250), (.34, .20, .07), RUBIN))
    w += [b(k, (x + .15 * s, .745, -.250), (.15, .15, .07), RUBIN) for s in (1, -1)]
    w.append(b(k, (x - .08, .865, -.288), (.11, .045, .02), ROZ))
    w.append(b(k, (x, .82, .255), (.24, .19, .05), RUBIN, r=(0, 0, 45)))  # klejnot na wierzchu dłoni
    w.append(b(k, (x, .82, .240), (.34, .28, .04), ZLOTO3, r=(0, 0, 45)))
    return w


# ------------------------------------------------------------------ miny: z motyla, a do tego złote monety zamiast źrenic i korona w oczach
def miny():
    w = [m for m in SK.miny() if m[0] in ("BialkoP", "BialkoL", "ZrenP", "ZrenL", "BrewP", "BrewL", "Pysk", "Dmuch")]
    for z, l in ((1, "P"), (-1, "L")):
        x, oko = .43 * z, .87
        s = Siatka()
        elipsa(s, x, oko, .37, .40, .855, ZLOTO3, .03, 10); elipsa(s, x, oko, .30, .33, .864, ZLOTO, 0, 10)
        plytka(s, x, oko - .045, .15, .10, .874, ZLOTO3, .01)
        for dx, dy in ((-.095, .045), (0, .085), (.095, .045)):
            plytka(s, x + dx, oko + dy, .055, .06, .874, ZLOTO3, .01)
        plytka(s, x + .10, oko + .115, .06, .05, .880, "FFFFFF", .01)
        w.append(("Moneta" + l, s, (x, oko, -.855)))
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
    ruch = []
    for i in range(3):
        g = (0, HAK[1] - sum(c[0] for c in CZLONY[:i]), HAK[2])
        ruch.append(("Plaszcz%d" % (i + 1), "UpperTorso", z_bryl(plaszcz(i), staw["UpperTorso"]), wzg(g, staw["UpperTorso"])))
    ruch.append(("Korona", "Korona", z_bryl(korona(), staw["Head"]), wzg(OSK, staw["Head"])))
    ruch.append(("Rekawica", "RightHand", z_bryl(rekawica(), staw["RightHand"]), (0, 0, 0)))

    def zlacz(lista):
        w = Siatka()
        for s in lista:
            o = len(w.v); w.v += s.v; w.t += [(a + o, e + o, f + o, c) for a, e, f, c in s.t]
        return w
    stale = [("UpperTorso", zlacz([s for n, _, s, _ in ruch if n.startswith("Plaszcz")])), ("Korona", zlacz([s for n, _, s, _ in ruch if n == "Korona"]))]
    lm = miny()
    barwy = "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in KOLORY)
    nagl = "-- Wygenerowane przez modele/skille/midas_kot.py. Nie poprawiaj ręcznie."
    out = [nagl, "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy; boisko = true: tylko dla kotka na boisku (w skillu te części rusza Kot.luau z DaneStroju).", "return {", "\tkosci = {", *kosci, "\t},", barwy, "\tsiatki = {"]
    for k, s in cialo.items():
        out.append('\t\t{ kosc = "%s", neon = false, %s },' % (k, s.zapis()))
    for k, s in stale:
        out.append('\t\t{ kosc = "%s", neon = false, boisko = true, %s },' % (k, s.zapis()))
    open(os.path.join(CEL, "DaneKota.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    out = [nagl, "-- Ruchome części stroju strzelca i miny; opis pól w generatorze.", "return {", "\tDL = { %s }, -- długości członów płaszcza" % ", ".join("%g" % c[0] for c in CZLONY), barwy, "\tsiatki = {"]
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
