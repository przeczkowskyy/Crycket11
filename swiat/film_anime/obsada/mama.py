# -*- coding: utf-8 -*-
"""mama: wysoka, smukła mama pisklaka (3,6 studa), ciepła i spokojna. Rodzinne z pisklakiem: serce na buzi, niebieskie oczy, podwinięty czub; swoje: żółto-pomarańczowe plamy przy szyi, złocista pierś, rzęsy i koralowa kokarda.
python -B swiat/film_anime/obsada/mama.py → mama.luau"""
from klocki import *  # noqa: F401,F403

GRZBIET, BIALY, POM, POM_C, OKO, ROZ, USTA, JEZYK = "39426E", "FFFFFF", "FF9A2E", "EE7F26", "1B1838", "FFB0C2", "8E2440", "FF8CA0"
ZOLTY, ZOLTY_J, ZOLTY_B, PLAMA, PLAMA_C = "FFC83E", "FFE28C", "FFF4D2", "FFB030", "FF8E2A"
KOK, KOK_C, KOK_J = "FF7A86", "DE4A66", "FFD6DA"
WODA, WODA_J, CIEN_POW = "86D2FF", "DDF5FF", "C7B8F2"
MINY = ("zwykla", "strach", "radosc", "zamkniete")
OX, OY = 3.4, 31.4


def oczy(p, mina):
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę dzioba
        if mina in ("radosc", "zamkniete"):
            if mina == "radosc":
                p.maluj(OKO, p.lin(p.luk(x, y - 1.1, 1.95, 2.1, 10, 170), [.32 + .55 * math.sin(math.pi * i / 24) for i in range(25)]))
                rz = ((-1.75, .1, -2.7, .55), (-1.95, -.55, -2.95, -.45))
                lz = p.el(wn(-2.0), y - 1.95, .55, .62) | p.wiel([(wn(-1.6), y - 1.75), (wn(-2.4), y - 1.75), (wn(-1.9), y - .85)])  # łza szczęścia
                p.maluj(WODA, lz).maluj(BIALY, p.el(wn(-2.0) - .15, y - 1.9, .18, .24))
            else:
                p.maluj(OKO, p.lin(p.luk(x, y + .4, 1.9, 1.6, 188, 352), [.3 + .55 * math.sin(math.pi * i / 24) for i in range(25)]))
                rz = ((-1.45, -.65, -2.35, -1.2), (-.9, -1.05, -1.5, -1.85), (-.2, -1.25, -.45, -2.1))
            for a, b, c, d in rz:
                p.maluj(OKO, p.lin([(wn(a), y + b), (wn(c), y + d)], [.42, .2]))
            continue
        strach = mina == "strach"
        rx, ry = (2.15, 2.8) if strach else (2.05, 2.65)
        p.maluj(OKO, p.el(x, y, rx, ry, 2.3))
        w = p.el(x, y - .1, rx - .33, ry - .38, 2.2)
        if strach:  # małe drżące źrenice w wielkich białkach
            p.maluj(BIALY, w).maluj("3C5BD0", p.el(x, y - .1, .95, 1.1)).maluj("7FB0FF", p.el(x, y - .5, .8, .6)).maluj("14122E", p.el(x, y - .05, .48, .58)).maluj(BIALY, p.el(x - .38, y + .38, .32, .36))
            p.maluj("C9DCFF", w & p.pas(y0=y + 1.5))
        else:
            p.maluj("34409A", w).maluj("4F72E2", w & p.pas(y1=y + .35)).maluj("82B2FF", w & p.pas(y1=y - .9)).maluj("C8ECFF", w & ~p.el(x, y + .6, rx - .3, ry - .4, 2.2) & p.pas(y1=y - .9))
            p.maluj("14122E", p.el(x, y + .05, .85, 1.3)).maluj(BIALY, p.el(x - .68, y + .85, .68, .78, 2.6)).maluj(BIALY, p.el(x + .75, y - 1.05, .36, .42, 2.6)).maluj(BIALY, p.el(x + .15, y - 1.65, .2, .2))
            # łagodna, lekko opuszczona powieka
            po = p.el(x, y, rx, ry, 2.3) & p.wiel([(wn(3), y + 4), (wn(3), y + 1.6), (wn(-3), y + 1.3), (wn(-3), y + 4)])
            p.maluj(CIEN_POW, po).maluj(OKO, p.el(x, y, rx, ry, 2.3) & ~p.el(x, y, rx - .22, ry - .22, 2.3) & p.pas(y0=y + 1.3)).maluj(OKO, p.lin([(wn(1.9), y + 1.45), (wn(0), y + 1.75), (wn(-2.05), y + 1.2)], [.35, .62, .5]))
        for a, b, c, d in ((-1.75, 1.3, -3.0, 2.15), (-1.95, .75, -3.2, 1.15), (-1.35, 1.95, -2.25, 3.05)) if not strach else ((-1.65, 1.75, -2.6, 2.7), (-1.95, 1.05, -3.05, 1.65), (-1.1, 2.4, -1.7, 3.45)):
            p.maluj(OKO, p.lin([(wn(a), y + b), (wn(c), y + d)], [.55, .2]))


def brwi(m, mina):
    (x, y), dl, gr, kat, luk = dict(zwykla=((3.5, 35.2), 2.5, .22, -6, .35), strach=((3.4, 35.6), 2.9, .28, -24, .35), radosc=((3.6, 34.9), 2.6, .24, -4, .5), zamkniete=((3.5, 34.4), 2.5, .22, -8, .35))[mina]
    for s in (-1, 1):
        c, pkt = math.radians(kat), []
        for f in (-1, -.5, 0, .5, 1):
            u, v = f * dl / 2, luk * (1 - f * f)
            X, Y = x + u * math.cos(c) - v * math.sin(c), y + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * X, Y, -5.95 + max(0, Y - 34.8) * .5 + max(0, X - 4.3) * .8))
        m.rura("Mina_" + mina, OKO, pkt, [(gr * q, .25) for q in (.6, 1, 1.05, .85, .4)], ksztalt=KS, gora=(0, 1, 0))


def mama():
    m = Aktor(.09, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Tulow", "", (0, .55, 0)).kosc("Glowa", "Tulow", (0, 2.40, 0)).kosc("Dziob", "Glowa", (0, 2.62, -.5)).kosc("Szczeka", "Glowa", (0, 2.60, -.48))
    m.pary(("Skrz#1", "Tulow", (.58, 2.18, 0)), ("Skrz#2", "Skrz#1", (.72, 1.42, 0)), ("Noga#", "Tulow", (.30, .32, 0)))
    m.kosc("Ogon", "Tulow", (0, .42, .5)).kosc("Czub", "Glowa", (0, 3.4, 0)).kosc("Kokarda", "Glowa", (-.44, 3.3, -.15))

    # tułów: smukła gruszka; biały brzuch przechodzi w złocistą pierś
    def tulow(x, y, z):
        if z > -.4 or not ((x / 5.7) ** 2 + ((y - 9.5) / 8.4) ** 2 < 1 or (y > 10 and abs(x) < 4.9 - max(0, y - 18) * .05)):
            return GRZBIET
        y += .5 * math.cos(x * .55)  # przejścia lekko w łuk
        return ZOLTY if y > 24.6 else ZOLTY_J if y > 22.3 else ZOLTY_B if y > 19.8 else BIALY
    m.sciete("Tulow", tulow, [(1.8, 3.8, 3.5, 1.6), (3.2, 6.0, 5.4, 2.4), (6.8, 7.3, 6.4, 2.9), (11.0, 7.4, 6.5, 2.9), (16.0, 6.6, 5.8, 2.6), (20.5, 6.1, 5.3, 2.4), (24.0, 5.9, 4.9, 2.3), (27.6, 4.5, 4.1, 1.8)], px=.25)

    # głowa: serce na buzi, po bokach żółto-pomarańczowe plamy, które schodzą na szyję
    def glowa(x, y, z):
        ax = abs(x)
        if z < -2.7 and (((ax - 2.95) / 3.15) ** 2 + ((y - 31.7) / 3.75) ** 2 < 1 or (x / 5.1) ** 2 + ((y - 29.0) / 3.0) ** 2 < 1):
            return ROZ if ((ax - 3.95) / 1.15) ** 2 + ((y - 28.0) / .62) ** 2 < 1 else BIALY
        if ax > 3.6 and -5.8 < z < 3.0:  # łezka: szeroka na dole, zwężona ku górze
            sz = 3.7 * (1 - (max(0, y - 27.2) / 6.2) ** 1.7) if y < 33.4 else 0
            d = abs(z + 1.3)
            if d < sz:
                return PLAMA if d < sz - 1.1 else PLAMA_C
        if y < 27.2 and z < 3:
            return ZOLTY if z < -1 else PLAMA
        return GRZBIET
    m.sciete("Glowa", glowa, [(25.8, 4.6, 4.2, 1.8), (27.2, 5.9, 5.2, 2.2), (28.8, 6.7, 5.7, 2.5), (31.5, 6.8, 5.7, 2.5), (34.6, 6.5, 5.7, 2.5), (36.8, 5.4, 4.8, 2.1), (38.1, 3.7, 3.3, 1.5), (38.6, 2.1, 1.9, .9)], px=.25)

    m.sciete("Dziob", lambda x, y, z: USTA if y < 28.92 else POM, [(28.9, 1.35, 1.95, 1.0, 0, -7.2), (29.6, 1.25, 1.8, .95, 0, -7.1), (30.45, .7, 1.0, .45, 0, -6.4)])
    m.klocek("Dziob", USTA, -.85, .85, 28.1, 28.9, -6.6, -5.4, bez="gt")
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 28.88 else POM_C, [(28.05, .7, 1.1, .45, 0, -6.7), (28.9, 1.15, 1.7, .85, 0, -7.0)])
    m.sciete("Szczeka", JEZYK, [(28.8, .6, 1.0, .4, 0, -7.0), (29.05, .5, .85, .35, 0, -7.0)], wieka="g")

    pletwa = lambda x, y, z: "D9E2FF" if x > -6.3 and abs(z) < 1.7 and 7 < y < 21.5 else GRZBIET
    m.sciete("SkrzL1", pletwa, [(14.2, .9, 1.9, .6, -7.3, 0), (15.6, 1.25, 2.5, .85, -7.3, 0), (19.5, 1.4, 2.7, .95, -7.2, 0), (22.8, 1.5, 2.5, 1.0, -6.7, 0), (25.0, 1.2, 1.8, .75, -6.0, 0), (26.0, .7, 1.0, .4, -5.4, 0)])
    m.sciete("SkrzL2", pletwa, [(5.2, .45, .8, .3, -7.3, .3), (6.8, .9, 1.7, .6, -7.3, .2), (11, 1.15, 2.4, .8, -7.3, 0), (15.6, 1.2, 2.45, .8, -7.3, 0), (16.9, .8, 1.8, .55, -7.3, 0)])
    for k in ("SkrzL1", "SkrzL2"):
        m.obroc(k, (0, 0, -10.5), (-6.44, 24.2, 0))

    m.sciete("NogaL", POM_C, [(.8, 1.15, 1.15, .5, -3.33, .1), (4.6, 1.4, 1.4, .6, -3.33, 0)], wieka="")
    m.sciete("NogaL", POM, [(0, 2.4, 2.8, .9, -3.33, -1.4), (.7, 2.35, 2.75, .9, -3.33, -1.4), (1.5, 1.5, 1.9, .7, -3.33, -.9)])
    for dx, z in ((-1.6, -4.1), (0, -4.7), (1.6, -4.1)):
        m.sciete("NogaL", POM, [(0, .8, 1.15, .42, -3.33 + dx, z), (.75, .76, 1.1, .4, -3.33 + dx, z), (1.25, .4, .65, .25, -3.33 + dx, z + .1)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL")
    m.rura("Ogon", GRZBIET, [(0, 4.2, 4.6), (0, 4.5, 7.2), (0, 5.6, 9.8)], [(1.3, 2.8), (1.05, 2.2), (.4, 1.1)], ksztalt=KS, gora=(0, 1, 0))

    # czub: podwinięty jak u pisklaka, ale mniejszy i zaczesany
    for pkt, r in (([(1.0, 37.6, .2), (1.2, 39.2, .4), (2.2, 40.6, .5), (3.8, 41.0, .4), (5.0, 40.4, .3)], [1.0, 1.25, 1.1, .75, .06]), ([(-.6, 37.8, .8), (-.8, 39.0, 1.6), (-.2, 40.0, 2.6), (.8, 40.3, 3.6)], [.9, 1.0, .7, .06])):
        m.rura("Czub", GRZBIET, pkt, [(q, q * .6) for q in r], ksztalt=KS, gora=(1, 0, 0))
    kokarda(m, "Kokarda", (-4.4, 36.9, -2.3), 4.3, KOK, KOK_C, KOK_J, kat=26, wstazki=False)

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", (0, 2.826, -.5), stale=True)
        p = Plotno(.125, -7, 7, 26.5, 37)
        oczy(p, n)
        m.naklej("Mina_" + n, p, -5.7, na="Glowa", odsun=.14)
        brwi(m, n)
    return m


if __name__ == "__main__":
    mama().zapisz("mama")
