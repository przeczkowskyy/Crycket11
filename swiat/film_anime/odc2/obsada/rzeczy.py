# -*- coding: utf-8 -*-
"""Rekwizyty odcinka 2: kokon (miękki, z grubej białej włóczki) i koperta (zaproszenie na turniej).
python -B swiat/film_anime/odc2/obsada/rzeczy.py [kokon] [koperta] → kokon.luau, koperta.luau

kokon: stoi na y = 0, wysokość 4, u góry otwór na głowę (środek (0, 3,72, 0), promień 0,72, głęboki na 1,3), wokół niego wałek jak golf swetra, z przodu różowa kokardka. Kości: Kokon (staw w środku, y = 2), Nitka (krótki zaczep pod spodem, staw (0, 0, 0)): w filmie wisi do góry nogami.
koperta: 1,6 × 1,1 studa, leży w XY, przodem do −Z, środek w (0, 0,55, 0). Kości: Koperta, Klapa (staw na górnej krawędzi; góra–dół +170 otwiera ją do góry), Pieczec (na klapie), List (kartka w środku, wysuwa się w górę)."""
import sys
from pomoc2 import *  # noqa: F401,F403

NITKA, NITKA_C, NITKA_CC, ROZ, ROZ_C = "FFFDF8", "EFE6F6", "D8CBEA", "FF4FA3", "DB2C84"


def kokon():
    m = Aktor(.1, wierzch=-.3, spod=.8, bok=.1)
    m.kosc("Kokon", "", (0, 2.0, 0)).kosc("Nitka", "Kokon", (0, 0, 0))
    # wnętrze: gładki owal, na nim zwoje grubej nitki, każdy przekrzywiony trochę inaczej
    R = lambda y: 11.6 * math.sin(math.pi * min(1, max(0, (y + 1.2) / 41.5)) ** .92) ** .62
    pr = [(0.4, 3.0)] + [(y, max(1, R(y) - .9)) for y in range(2, 37, 3)] + [(37.0, 7.4)]
    m.obrotowa("Kokon", NITKA_C, pr, boki=16, wieka="d")
    m.obrotowa("Kokon", NITKA_CC, [(24.5, 6.2), (37.0, 7.4)], boki=16, wieka="")  # otwór: ścianki od środka
    for i in range(16):
        a0, a1 = [(6.2 + 1.2 * t) for t in (0, 1)]
        k0, k1 = 2 * math.pi * (i + .5) / 16, 2 * math.pi * (i + 1.5) / 16
        q = [np.array([r * math.sin(k), y, -r * math.cos(k)]) for r, y, k in ((a0, 24.5, k0), (a0, 24.5, k1), (a1, 37.0, k1), (a1, 37.0, k0))]
        m.sciana("Kokon", q, NITKA_CC, n=-np.mean(q, 0) * (1, 0, 1))
    n = 14
    for j in range(n):
        y = 2.6 + 33.0 * j / (n - 1)
        kat = (7, -9, 4, -5, 10, -7)[j % 6]
        pk = []
        for i in range(18):
            a = 2 * math.pi * i / 18
            yy = y + math.tan(math.radians(kat)) * math.sin(a + j * 1.3) * R(y) * .9
            r = max(2.2, R(min(36.5, max(1, yy))) - .1)
            pk.append((r * math.sin(a), yy, -r * math.cos(a)))
        nitka(m, "Kokon", (NITKA, NITKA_C, NITKA)[j % 3], pk, 1.45, boki=6, zamknij=True, gora=(0, 1, 0))
    for y, r, g, b in ((37.2, 8.4, 1.7, NITKA), (39.2, 8.0, 1.5, NITKA_C)):  # golf
        nitka(m, "Kokon", b, [(r * math.sin(2 * math.pi * i / 18), y, -r * math.cos(2 * math.pi * i / 18)) for i in range(18)], g, boki=8, zamknij=True, gora=(0, 1, 0))
    kokarda(m, "Kokon", (0, 33.6, -12.0), 6.2, ROZ, ROZ_C, None, wstazki=True)
    nitka(m, "Nitka", NITKA, [(0, 1.6, 0), (.2, -1.6, 0), (0, -5.0, 0)], [1.6, 1.0, .9], boki=8)
    kulka(m, "Nitka", NITKA_C, (0, .4, 0), 2.4, boki=10, pas=4, splaszcz=.7)
    return m


def koperta():
    m = Aktor(.05, wierzch=-.4, spod=.8, bok=.1)
    ZL, ZL_C, ZL_J, ZL_CC, CZ, CZ_C, PAP = "FFCB3D", "F0AC2A", "FFE48A", "D88A1E", "E8263F", "B3142C", "FFF9EC"
    m.kosc("Koperta", "", (0, .55, 0)).kosc("Klapa", "Koperta", (0, 1.10, .025)).kosc("Pieczec", "Klapa", (0, .50, -.10)).kosc("List", "Koperta", (0, .55, .0))
    W, H = 16, 22
    m.klocek("Koperta", ZL_C, -W, W, 0, H, .1, .9)  # tył
    for s in (-1, 1):  # przednie klapki
        m.plyta("Koperta", ZL, [(s * W, 0), (s * W, H), (0, 10.0)], -.5, .1)
    m.plyta("Koperta", ZL_J, [(-W, 0), (W, 0), (0, 12.6)], -.9, -.4)
    for a, b in (((-W, 0), (0, 12.6)), ((W, 0), (0, 12.6))):  # ciemna linia zagięcia
        m.rura("Koperta", ZL_CC, [(a[0], a[1] + .1, -.92), (b[0], b[1], -.92)], .22, boki=4)
    m.plyta("Klapa", ZL_J, [(-W, H), (W, H), (0, 8.8)], -1.5, -.95)
    m.klocek("Klapa", ZL_J, -W, W, H, H + .35, -1.5, .7)  # grzbiet zagięcia: zawias jest z tyłu, więc otwarta klapa staje za listem
    for s in (-1, 1):
        m.rura("Klapa", ZL_CC, [(s * W, H, -1.5), (0, 8.8, -1.5)], .26, boki=4)
    # pieczęć: czerwony lak z łapką
    pk = [((3.9 + .35 * math.sin(5 * a)) * math.cos(a), 10.0 + (3.9 + .35 * math.sin(5 * a)) * math.sin(a)) for a in [2 * math.pi * i / 28 for i in range(28)]]
    m.plyta("Pieczec", CZ, pk, -2.5, -1.4, brzeg=CZ_C)
    p = Plotno(.125, -4, 4, 6, 14)
    p.maluj(CZ_C, p.el(0, 10, 3.1, 3.1) & ~p.el(0, 10, 2.8, 2.8)).maluj("FFB3A8", p.el(0, 9.1, 1.25, 1.0))
    for x, y in ((-1.55, 10.2), (-.6, 11.4), (.6, 11.4), (1.55, 10.2)):
        p.maluj("FFB3A8", p.el(x, y, .5, .62))
    m.naklej("Pieczec", p, -2.5, odsun=.08)
    m.klocek("List", PAP, -W + 1.4, W - 1.4, 1.2, H - .6, -.28, -.02)
    return m


if __name__ == "__main__":
    for k in sys.argv[1:] or ("kokon", "koperta"):
        zapisz2({"kokon": kokon, "koperta": koperta}[k](), k, kod="rzeczy")
