# -*- coding: utf-8 -*-
"""Scena banera RED THREAD w Blenderze: płytki (plytki.npz) i dwaj bracia z gładkich brył z grubą kreską, obaj ciągną nitkę. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot,napis]  → nitka.png, nitka_swiatlo.png, …, kot.png i baner_bracia.blend
Narzędzia do brył, płytki, światła i kamera są wzięte wprost ze swiat/midas/scena.py (kawałki przed kotkiem i po nim), żeby wszystkie banery miały ten sam wygląd."""
import os
TU = os.path.dirname(os.path.abspath(__file__))
ZRODLO = open(os.path.join(os.path.dirname(TU), "midas", "scena.py"), encoding="utf-8").read()
PRZED, PO = "BAZA = Matrix.Translation(GLOWA)", "# ------------------------------------------------------------------ światła, kamera, warstwy"
assert ZRODLO.count(PRZED) == 1 and ZRODLO.count(PO) == 1, "swiat/midas/scena.py ma inny układ: popraw podział"
exec(compile(ZRODLO.split(PRZED)[0], "midas_przed", "exec"))

RUDY = dict(n="rudy", futro=FUTRO, ucho=ROZ, k1=toon("biala", "F6F7FC", "B9C0DA", "FFFFFF"), k2=toon("granat r", "2C3F9C", "18225C", "5268C8"), cyfra="11")
CZARNY = dict(n="czarny", futro=toon("futro cz", "433D5A", "26213A", "6A6288"), ucho=toon("roz cz", "80627F", "553F5E"), k1=toon("granat", "2C3F9C", "18225C", "5268C8"), k2=toon("biala cz", "F6F7FC", "B9C0DA", "FFFFFF"), cyfra="7")
CZERW = toon("wloczka", "FF2C40", "B0142C", "FFB0A8"); LAMOWKA = toon("lamowka", "DE2A3E", "96142E", "FF6A74")


def linka(M, p, r=4.6, kr=2.6):  # nitka przez punkty p
    for a, b in zip(p, p[1:]):
        cz("Nitka kota", [(*a, r), (*b, r)], CZERW, M, kr)


def piesc(M, futro, kr=3.0):
    h = [(x, y, z, 11) for x in (-11, 11) for y in (-9, 9) for z in (-7, 6)]; cz("Dlon", h, futro, M, kr)
    for i, x in enumerate((-16.2, -5.4, 5.4, 16.2)):
        cz("Palec", [(x, 12 - .8 * abs(i - 1.5), 12, 5.6), (x, -5, 16, 5.8)], futro, M, 2.7)
    cz("Kciuk", [(17, -14, 13, 6.4), (-3, -16, 20, 6.2)], futro, M, 2.7)


def ramie(CI, B, bark, lok, nadg, dlon, obr):
    cz("Rekaw", [(*bark, 15), (*lok, 13.5)], B["k1"], CI); cz("Reka", [(*lok, 12), (*nadg, 11.4)], B["futro"], CI)
    m = np.array(lok, float); k = np.array(nadg, float) - m; k /= np.linalg.norm(k); cz("Mankiet", [(*(m - k * 1), 14.6), (*(m + k * 3), 14.6)], LAMOWKA, CI, 2.2)
    piesc(CI @ uklad(obr, dlon), B["futro"])


def kot(B, gdzie, skala, glowa, tulow, rece):
    BAZA = Matrix.Translation(gdzie) @ Matrix.Scale(skala, 4)
    GL, CI = BAZA @ uklad(glowa[0]) @ uklad((0, 0, glowa[1])), BAZA @ uklad(tulow)
    n = B["n"]
    v, f, nr, uv, idx = skrzynka((75, 64, 62), 30); pokaz("Glowa " + n, v, f, nr, [toon("buzia " + n, obraz="buzia_%s.png" % n, prog=(.30, .36)), toon("bok " + n, obraz="bok_%s.png" % n), B["futro"]], GL, uv, idx)
    v, f, nr, uv, idx = skrzynka((78.4, 67.4, 65.4), 33.4); pokaz("Glowa kreska " + n, v, f, nr, KRESKA, GL, odwroc=True)
    for s in (-1, 1):
        a, b, c, t = (s * 65, 44, 14, 8), (s * 30, 54, 18, 8), (s * 48, 46, -24, 8), (s * 64, 102, -4, 4.5); cz("Ucho", [a, b, c, t], B["futro"], GL, 3.4)
        g = np.mean([a[:3], b[:3], t[:3]], 0); cz("Srodek ucha", [(*(g + (np.array(q[:3]) - g) * .60 + (0, -2, 6.5)), 3.4) for q in (a, b, t)], B["ucho"], GL, 0)
        for y0, y1, x1 in ((-13, -5, 99), (-23, -23, 100)):  # wąsy
            m = 9; u = np.linspace(0, 1, m); x = s * (55 + (x1 - 55) * u); y = y0 + (y1 - y0) * u - 3 * np.sin(u * 3.14); z = np.full(m, 69.); g_ = 1.7 * (1 - u) + .35
            v = np.concatenate([np.stack([x, y + g_, z], 1), np.stack([x, y - g_, z], 1)]); m2 = [(i, i + m, i + m + 1, i + 1) if s > 0 else (i + 1, i + m + 1, i + m, i) for i in range(m - 1)]; pokaz("Was", v, m2, np.tile((0., 0, 1), (2 * m, 1)), KRESKA, GL)
    # koszulka: tułów, lamówka przy szyi i numer
    cz("Tulow", [(-30, -84, 0, 22), (30, -84, 0, 22), (-30, -190, 0, 25), (30, -190, 0, 25)], B["k1"], CI)
    for s in (-1, 1):
        cz("Lamowka", [(s * 26, -66, 18, 4), (0, -80, 25, 4)], LAMOWKA, CI, 1.6)
    if B["cyfra"] == "11":
        for x in (-13, 13):
            cz("Numer", [(x - 14, -140, 25, 5.4), (x - 14, -190, 26, 5.4)], B["k2"], CI, 0); cz("Numer", [(x - 23, -147, 25, 4.2), (x - 14, -140, 25, 4.6)], B["k2"], CI, 0)
    else:
        cz("Numer", [(6, -153, 24, 5.4), (36, -153, 22, 5.4)], B["k2"], CI, 0); cz("Numer", [(36, -153, 22, 5.4), (22, -192, 26, 5.6)], B["k2"], CI, 0)  # przesunięty, bo środek zasłania łapa
    for q in rece:
        ramie(CI, B, *q)
    return CI


# czarny brat z tyłu, bliżej piłki: obie łapy na nitce; rudy z przodu, bliżej brzegu
CC = kot(CZARNY, (742, 172, 190), .92, ((4, -14, 0), 7), (0, -10, 3), [
    ((-44, -88, 8), (-78, -112, 34), (-88, -92, 60), (-92, -84, 78), (-6, 20, 14)),
    ((44, -90, 6), (52, -128, 34), (14, -128, 58), (2, -122, 72), (6, -10, 30))])
CR = kot(RUDY, (902, 166, 330), .96, ((3, -20, 0), -5), (0, -14, -2), [
    ((-42, -88, 8), (-74, -116, 36), (-80, -94, 64), (-84, -84, 82), (-6, 18, 12)),
    ((44, -90, 6), (62, -128, 34), (30, -132, 60), (18, -126, 76), (6, -10, 28))])
# nitka w łapach: od głowy z nitki, przez obie pary łap, za prawy brzeg
s = lambda M, x, y, z: tuple(np.array(M @ Vector((x, y, z))))
P = [(592, 70, 262), s(CC, -92, -86, 78), s(CC, 2, -124, 74), s(CR, -84, -86, 82), s(CR, 18, -128, 78), (1040, 56, 330)]
linka(Matrix.Identity(4), P[:3], 4.8); linka(Matrix.Identity(4), P[2:], 4.8)

exec(compile(ZRODLO.split(PO)[1].replace("baner_midas.blend", "baner_bracia.blend"), "midas_po", "exec"))
