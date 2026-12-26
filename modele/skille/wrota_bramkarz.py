# -*- coding: utf-8 -*-
"""Kotek-bramkarz obrony „Golden Gates”: ten sam rudy kot gracza (koty_wg_rzutow, rasa człowiek) + strój strażnika złotych wrót:
biała szata ze złotą lamówką i lazurową podszewką, złote słońce na piersi, wieniec ze złotych liści, białe rękawice ze słońcem na wierzchu, złote sandały.

    python -B modele/skille/wrota_bramkarz.py   # zapisuje zrodla/pojedynek/Obrony/wrota/{DaneBramkarza,DanePlaszcza}.luau
DaneBramkarza ma same zwykłe kości (biorą go też kotek na boisku i kapsuła), a długi płaszcz z czterech członów na zawiasach leży w DanePlaszcza: układa go Bramkarz.luau.
Układ jak w Roblox (przód −Z), wierzchołki względem stawu kości. Bryły rysuje `bryla` z paszcza_bramkarz.py."""
import math, os, sys

sys.dont_write_bytecode = True
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, REPO)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from paszcza_bramkarz import b as _b, bryla  # noqa: E402
from swiat.postacie import koty_wg_rzutow as KW  # noqa: E402
from swiat.postacie.biblioteka.postac import macierz_obrotu  # noqa: E402

BIALY, BIALY2, LILA, LILA2 = "FFFDF8", "EFE8F6", "D3C8EA", "A89AD0"
ZLOTO, ZLOTO2, JASNY, BRAZ = "FFC02E", "D98A1C", "FFE78E", "8A4A24"
LAPIS, LAPIS2 = "3466D8", "22459E"
SWIATLO = "FFE27A"  # świecące
PRZEMALUJ = {"Koszulka": BIALY, "Koszulka rabek": LILA, "Rekaw": BIALY, "Spodenki": BIALY2, "Nogawka": BIALY2, "Lapa": ZLOTO2, "Lapa przod": JASNY}
CZLONY = [(.42, 1.50), (.40, 1.74), (.38, 1.98), (.34, 2.18)]  # człon płaszcza: długość, szerokość
HAK = (0, 1.80, -.62)
O = (0, 0, 0)


def b(kosc, p, s, c, r=O, f=0.0, m="zwykly"):
    return _b("blok", "Strój", kosc, p, r, s, c, m, f)


def slonce(kosc, x, y, z, r, zn=1, swieci=False):
    """tarcza słońca z ośmioma promieniami, przodem do ±Z"""
    w = [b(kosc, (x, y, z), (2 * r, 2 * r * .62, .07), ZLOTO2), b(kosc, (x, y, z), (2 * r * .62, 2 * r, .07), ZLOTO2),
         b(kosc, (x, y, z + .03 * zn), (1.5 * r, 1.5 * r, .06), ZLOTO), b(kosc, (x, y, z + .06 * zn), (.86 * r, .86 * r, .06), SWIATLO if swieci else JASNY, m="swiecacy" if swieci else "zwykly")]
    for i in range(8):
        a = math.pi * i / 4
        d = r * (1.42 if i % 2 == 0 else 1.36)
        w.append(b(kosc, (x + d * math.sin(a), y + d * math.cos(a), z), (.42 * r, .5 * r, .06), ZLOTO if i % 2 == 0 else JASNY, r=(0, 0, -math.degrees(a))))
    return w


def stroj():
    w = []
    t, m, g = "UpperTorso", "LowerTorso", "Head"
    # kołnierz: lazur w środku, złoty brzeg, z tyłu wyższy
    for x, z, sz, ob, wy in ((0, -.74, .96, 0, .34), (.64, -.60, .56, -40, .30), (-.64, -.60, .56, 40, .30), (.92, -.14, .56, -82, .22), (-.92, -.14, .56, 82, .22)):
        w.append(b(t, (x, 1.76 + wy / 2, z), (sz, wy, .12), LAPIS, r=(0, ob, 0)))
        w.append(b(t, (x * 1.01, 1.79 + wy, z * 1.01), (sz + .05, .09, .17), ZLOTO, r=(0, ob, 0)))
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(t, (.62 * s, 1.87, .02), (.58, .13, 1.12), BIALY, r=(0, 0, -9 * s), f=.03))  # ramiona płaszcza
        w.append(b(t, (.30 * s, 1.72, .57), (.15, .46, .09), ZLOTO, r=(0, 0, -40 * s)))  # lamówka schodzi się w słońcu
        w.append(b(t, (.50 * s, 1.50, .555), (.36, .80, .07), BIALY2))
        w.append(b(t, (.31 * s, 1.24, .575), (.09, .42, .08), ZLOTO))
        w.append(b(t, (.735 * s, 1.42, -.04), (.05, .92, .86), BIALY2))
        # rękaw: rozszerza się i kończy złotym rąbkiem, w środku lazur
        w.append(b(k + "UpperArm", (.88 * s, 1.60, 0), (.60, .44, .62), BIALY, f=.03))
        w.append(b(k + "LowerArm", (.87 * s, 1.27, 0), (.66, .30, .70), BIALY, f=.03))
        w.append(b(k + "LowerArm", (.87 * s, 1.12, 0), (.72, .10, .76), ZLOTO))
        w.append(b(k + "LowerArm", (.87 * s, 1.06, 0), (.60, .04, .62), LAPIS2))
        # rękawica: mankiet, dłoń, cztery palce i kciuk; na wierzchu małe słońce
        h, x = k + "Hand", .86 * s
        w.append(b(h, (x, 1.02, 0), (.60, .16, .60), ZLOTO2))
        w.append(b(h, (x, .74, 0), (.86, .44, .62), BIALY, f=.07))
        for q in range(4):
            w.append(b(h, (x + (q - 1.5) * .222, .42 - .02 * (q in (0, 3)), 0), (.205, .34, .50), BIALY, r=(0, 0, -7 * (q - 1.5)), f=.045))
        w.append(b(h, (x - .47 * s, .74, .06), (.22, .36, .42), BIALY, r=(0, 0, -34 * s), f=.045))
        for z in (1, -1):
            w.append(b(h, (x, .76, .315 * z), (.40, .24, .05), ZLOTO))
            w.append(b(h, (x, .76, .315 * z), (.24, .40, .05), ZLOTO))
            w.append(b(h, (x, .76, .345 * z), (.20, .20, .03), JASNY))
        # sandały: złote paski
        l = k + "LowerLeg"
        w.append(b(l, (.3 * s, .27, 0), (.50, .10, .50), ZLOTO))
        w.append(b(l, (.3 * s, .43, 0), (.48, .07, .48), ZLOTO2))
        # poły szaty na udach: idą za nogą, więc nic się nie przebija przy skoku i w siadzie
        w.append(b(k + "UpperLeg", (.33 * s, .66, .02), (.70, .34, .94), BIALY, f=.03))
        w.append(b(k + "UpperLeg", (.33 * s, .49, .02), (.74, .09, .98), ZLOTO))
        w.append(b(g, (.42 * s, 2.96, .79), (.44, .11, .05), "7A3410", r=(0, 0, 21 * s)))
        # wieniec: liście od skroni ku czołu, coraz wyżej, każdy odchylony na zewnątrz
        for i, (z, y, dl, kat) in enumerate(((-.52, 3.14, .34, 30), (-.20, 3.20, .38, 20), (.12, 3.26, .38, 12), (.44, 3.30, .36, 4))):
            w.append(b(g, (.93 * s, y, z), (.09, .17, dl), ZLOTO if i % 2 else JASNY, r=(-kat, 0, -14 * s)))
            w.append(b(g, (.95 * s, y - .17, z + .04), (.08, .13, dl * .8), ZLOTO2, r=(24, 0, 10 * s)))
        for i, (x_, y, dl, kat) in enumerate(((.74, 3.30, .34, 26), (.44, 3.33, .34, 18), (.17, 3.33, .28, 10))):
            w.append(b(g, (x_ * s, y, .82), (dl, .17, .09), JASNY if i % 2 else ZLOTO, r=(0, 0, -kat * s)))
            w.append(b(g, (x_ * s, y - .15, .815), (dl * .8, .12, .08), ZLOTO2, r=(0, 0, 18 * s)))
    w += slonce(t, 0, 1.50, .63, .21, swieci=True)
    w.append(b(t, (0, 1.20, .56), (.52, .30, .05), LILA))  # tunika w rozcięciu
    # pas z klamrą i środek szaty
    w.append(b(m, (0, .98, 0), (1.52, .15, 1.18), ZLOTO))
    w.append(b(m, (0, .98, .60), (.30, .24, .06), ZLOTO2))
    w.append(b(m, (0, .98, .635), (.17, .14, .03), LAPIS))
    w.append(b(m, (0, .72, .56), (.34, .40, .06), LAPIS))
    w.append(b(m, (0, .53, .565), (.38, .08, .08), ZLOTO))
    # krótki płaszcz na plecach (na boisku i w kapsule; w skillu zasłania go długi)
    w.append(b(t, (0, 1.42, -.60), (1.40, .80, .07), BIALY))
    w.append(b(t, (0, 1.03, -.60), (1.44, .09, .11), ZLOTO))
    w.append(b(g, (0, 3.22, -.80), (.50, .12, .08), ZLOTO2))  # wiązanie wieńca z tyłu
    w.append(b("TailTip", (.94, 1.17, -.82), (.31, .09, .31), ZLOTO, r=(0, -50, -18)))
    return w


def plaszcz():
    """cztery człony; każdy to pionowe fałdy, złote boki, lazurowa podszewka; na pierwszych dwóch wielkie słońce"""
    w = []
    for i, (dl, sz) in enumerate(CZLONY):
        k = "Peleryna%d" % (i + 1)
        n, y = 5, HAK[1] - dl / 2
        for j in range(n):
            x = (j - (n - 1) / 2) * sz / n
            w.append(b(k, (HAK[0] + x, y, HAK[2] - (.05 if j % 2 else .0)), (sz / n + .01, dl + .03, .10), BIALY if j % 2 else BIALY2))
        w.append(b(k, (HAK[0], y, HAK[2] + .06), (sz - .04, dl + .02, .03), LAPIS if i % 2 else LAPIS2))
        for s in (1, -1):
            w.append(b(k, (HAK[0] + s * (sz / 2 + .03), y, HAK[2] - .01), (.13, dl + .03, .17), ZLOTO))
        if i == 3:
            w.append(b(k, (HAK[0], HAK[1] - dl, HAK[2] - .01), (sz + .18, .14, .18), ZLOTO))
    w += slonce("Peleryna2", 0, HAK[1] - .20, HAK[2] - .12, .27, zn=-1)
    return w


def siatki_(czesci, staw, kolory):
    siatki = {}
    for c in czesci:
        kol = kolory.setdefault(c["c"] if c["m"] == "swiecacy" else PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault((c["kosc"], c["m"] == "swiecacy"), ([], []))
        baza, o = len(g[0]), staw[c["kosc"]]
        for q in v:
            w = [c["p"][i] - o[i] + sum(R[i][j] * q[j] for j in range(3)) for i in range(3)]
            g[0].append((round(-w[0] * 1000), round(w[1] * 1000), round(-w[2] * 1000)))
        sr = [sum(q[i] for q in g[0][baza:]) / len(v) for i in range(3)]
        for s in sc:
            P = [g[0][baza + i] for i in s]
            a, e = [P[1][i] - P[0][i] for i in range(3)], [P[2][i] - P[0][i] for i in range(3)]
            n = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
            if sum(n[i] * (sum(q[i] for q in P) / len(P) - sr[i]) for i in range(3)) < 0:
                s = tuple(reversed(s))
            g[1].extend((baza + s[0] + 1, baza + s[i] + 1, baza + s[i + 1] + 1, kol) for i in range(1, len(s) - 1))
    return siatki


def zapisz(nazwa, naglowek, kosci, siatki, kolory):
    out = ["-- Wygenerowane przez modele/skille/wrota_bramkarz.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {"] + naglowek + ["\tkosci = {"]
    out += ['\t\t{ "%s", "%s", %g, %g, %g },' % k for k in kosci]
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for (kosc, neon), (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = %s, v = { %s }, t = { %s } },' % (kosc, "true" if neon else "false", ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(REPO, "zrodla", "pojedynek", "Obrony", "wrota", nazwa + ".luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print(nazwa, "siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    kol = {}
    s = siatki_(d["czesci"] + stroj(), staw, kol)
    zapisz("DaneBramkarza", [], [(k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]) for k in d["kosci"] if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot")], s, kol)
    n = ["Peleryna%d" % (i + 1) for i in range(len(CZLONY))]
    kol = {}
    s = siatki_(plaszcz(), dict.fromkeys(n, HAK), kol)
    zapisz("DanePlaszcza", ["\tczlony = { %s }, -- długości członów" % ", ".join("%g" % c[0] for c in CZLONY)], [(k, "", -HAK[0], HAK[1], -HAK[2]) for k in n], s, kol)


if __name__ == "__main__":
    main()
