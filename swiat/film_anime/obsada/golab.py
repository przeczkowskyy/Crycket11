# -*- coding: utf-8 -*-
"""golab: trener, najpewniejszy siebie ptak świata (3,4 studa bez czubka): wypięta pierś, opalizująca szyja, rozpięta czerwona bluza z dwoma białymi paskami na rękawach, gwizdek, powieki w pół drogi.
python -B swiat/film_anime/obsada/golab.py → golab.luau
Skrzydła wiszą jak ręce, dłoń z lotek jest 0,75 studa pod łokciem. Górny dziób należy do głowy, kość Dziob to dolny: −24 otwiera (mówi). Gwizdek przesunięty o (0, 0,85, −0,25) trafia do dzioba.
Miny: zwykla, pewny (jedna brew w górze, uśmieszek), oczko (mrugnięcie z iskrą)."""
from klocki import *  # noqa: F401,F403

SZARY, SZARY_C, JASNY, GLOWA, POWIEKA = "93A1C2", "6B7AA0", "C6D0E6", "8090B6", "6C7BA3"
FIOL, NIEB, ZIEL = "9A5BE0", "3FA0DC", "3CCB98"
BLUZA, BLUZA_C, PODSZEWKA, BIALY, ZAMEK = "E5323F", "AE1F36", "7E1730", "FFFFFF", "FFD25A"
OKO, TECZ, TECZ_C, TECZ_J, BREW = "1B1838", "FF8A2A", "D9541A", "FFC654", "2B2F4E"
DZIOB, DZIOB_C, WOSK, USTA = "5E5878", "474260", "F6F1FF", "9C2143"
NOGA, NOGA_C, PODUSZKA, PAZUR = "FF8A72", "E86A58", "FFB9A6", "4A4260"
ZLOTO, ZLOTO_C, ZLOTO_J, SZNUR = "FFC83C", "D98A1E", "FFE48A", "2F5FE0"
MINY = ("zwykla", "pewny", "oczko")
LEB = [(24.4, 3.9, 3.9, 1.7, 0, -.4), (27.0, 4.6, 4.5, 2.0, 0, -.6), (29.6, 4.1, 4.1, 1.8, 0, -.7), (31.6, 5.2, 5.0, 2.3, 0, -.8), (34.0, 5.8, 5.4, 2.5, 0, -.8), (36.8, 5.5, 5.1, 2.4, 0, -.7), (38.8, 4.0, 3.9, 1.8, 0, -.4), (39.8, 2.2, 2.2, 1.0, 0, -.1)]
OX, OY = 2.75, 34.7


def zab(x, z, okres=1.7, wys=.9):  # ząbki piór wokół szyi
    a = math.atan2(x, -(z + .5)) * 4.4
    return wys * (abs((a / okres) % 1 - .5) * 2 - .5)


def oczy(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -7, 7, 29, 41)
    for s in (-1, 1):  # s: −1 lewa strona kadru
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę dzioba
        if n == "oczko" and s > 0:  # mrugnięcie: gruby łuk i dwie rzęsy
            p.maluj(OKO, p.lin(p.luk(x, y - 1.5, 2.25, 1.9, 6, 174), [.5 + .55 * math.sin(math.pi * i / 24) for i in range(25)]))
            p.maluj(OKO, p.lin([(wn(-2.1), y - .9), (wn(-3.0), y - .55)], [.45, .2]))
            continue
        g = y + {"zwykla": .15, "pewny": .15 if s < 0 else .75, "oczko": .45}[n]  # brzeg powieki
        cale = p.el(x, y, 2.75, 2.85, 2.2)
        p.maluj(OKO, cale)
        bia = p.el(x, y, 2.3, 2.4, 2.2)
        p.maluj("FFF4E2", bia)
        t = p.el(wn(.25), y - .35, 1.65, 1.75) & bia
        p.maluj(TECZ_C, t).maluj(TECZ, t & p.pas(y1=y - .1)).maluj(TECZ_J, t & p.el(wn(.25), y - 1.35, 1.25, .75))
        p.maluj(OKO, p.el(wn(.25), y - .45, .82, .95) & bia)
        p.maluj(BIALY, (p.el(x - .75, y - .1, .52, .5) | p.el(x + .85, y - 1.25, .26, .26)) & bia)
        nad = p.wiel([(wn(4), y + 5), (wn(4), g + .1), (wn(-4), g - .35), (wn(-4), y + 5)])  # ciężka powieka, na zewnątrz niżej
        p.maluj(POWIEKA, cale & nad)
        p.maluj(OKO, p.lin([(wn(2.75), g + .05), (wn(-2.4), g - .15), (wn(-3.35), g - .75)], [.6, .8, .35]))
        p.maluj(GLOWA, p.el(x, y, 2.75, 2.85, 2.2) & ~p.el(x, y + .55, 2.75, 2.85, 2.2) & p.pas(y1=y - 1.2))  # zadowolona dolna powieka
        p.maluj(OKO, p.lin(p.luk(x, y + .55, 2.6, 2.75, 212, 328), .38))
    if n != "zwykla":  # uśmieszek w kąciku dzioba
        p.maluj(OKO, p.lin([(1.55, 30.75), (2.6, 31.0), (3.35, 31.9)], [.3, .5, .25]))
        p.maluj(OKO, p.lin([(3.05, 32.15), (3.75, 31.75)], [.3, .25]))
    m.naklej(k, p, 0, na="Glowa", odsun=.14)
    # brwi z piór, grube i pewne siebie
    for s in (-1, 1):  # s: −1 lewa strona kadru = +X modelu
        yb, kat, luk = {"zwykla": (37.55, -3, .15), "pewny": (37.2, 12, .1) if s < 0 else (38.7, -8, .75), "oczko": (38.5, -6, .6) if s < 0 else (36.6, 10, .2)}[n]
        c, pkt = math.radians(kat), []
        for f in (-1, -.5, 0, .5, 1):  # od dzioba na zewnątrz
            u, v = f * 2.55, luk * (1 - f * f)
            X, Y = OX + .1 + u * math.cos(c) - v * math.sin(c), yb + u * math.sin(c) + v * math.cos(c)
            pkt.append((-s * X, Y, m.przod(LEB, X, Y) - .3))
        m.rura(k, BREW, pkt, [(.62 * q, .42) for q in (.85, 1.1, 1.05, .85, .3)], ksztalt=KS, gora=(0, 1, 0))
    for s in (-1, 1):  # biała woskówka nad dziobem; w kości miny, bo rysownik kładzie oczy na wierzchu i na głowie zostawała z niej pusta obwódka
        m.sciete(k, WOSK, [(31.9, .6, .8, .35, s * .66, -7.4), (32.5, .95, 1.1, .5, s * .7, -7.4), (33.2, .9, 1.0, .46, s * .66, -7.0), (33.7, .45, .55, .25, s * .58, -6.7)])
    if n == "oczko":  # iskra przy oku
        for r, b, z in ((2.1, ZLOTO, 0), (1.25, "FFF7D0", -.35)):
            for i in range(4):
                a, c, d = (math.radians(90 * i + q) for q in (0, 45, -45))
                q = [(0, 0), (r * .3 * math.cos(d), r * .3 * math.sin(d)), (r * math.cos(a), r * 1.15 * math.sin(a)), (r * .3 * math.cos(c), r * .3 * math.sin(c))]
                m.plyta(k, b, [(-6.0 + u, 38.0 + v) for u, v in q], -6.6 + z, -6.0 + z)


def golab():
    m = Aktor(.085, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Tulow", "", (0, 1.02, .08)).kosc("Klatka", "Tulow", (0, 1.45, 0)).kosc("Glowa", "Klatka", (0, 2.35, -.06)).kosc("Dziob", "Glowa", (0, 2.72, -.46))
    m.pary(("Skrz#1", "Klatka", (.62, 2.02, 0)), ("Skrz#2", "Skrz#1", (.62, 1.42, 0)), ("Noga#1", "Tulow", (.27, .96, .05)), ("Noga#2", "Noga#1", (.27, .54, .05)), ("Stopa#", "Noga#2", (.27, .12, .05)))
    m.kosc("Ogon", "Tulow", (0, 1.02, .56)).kosc("Gwizdek", "Klatka", (0, 1.86, -.62))

    # tułów i wypięta pierś
    PIERS = [(17.0, 6.2, 6.1, 2.6, 0, -.4), (19.2, 6.7, 7.3, 2.9, 0, -1.6), (21.8, 6.9, 7.9, 3.1, 0, -2.2), (24.4, 6.3, 7.2, 2.9, 0, -1.7), (26.8, 4.9, 5.3, 2.2, 0, -.6)]
    brzuch = lambda x, y, z: JASNY if z < -1.5 and (x / 4.4) ** 2 + ((y - 17.5) / 7.2) ** 2 < 1 else FIOL if y > 24.3 + zab(x, z) else SZARY
    m.sciete("Tulow", brzuch, [(9.6, 3.2, 3.2, 1.4, 0, .9), (11.2, 5.0, 4.8, 2.1, 0, .8), (14, 6.1, 5.8, 2.5, 0, .4), (17.5, 6.3, 5.9, 2.6, 0, .1), (19.4, 5.2, 4.8, 2.1, 0, .1)], px=.25)
    m.sciete("Klatka", brzuch, [(14.8, 4.6, 4.4, 1.9, 0, .2), *PIERS, (28.6, 3.6, 3.7, 1.6, 0, -.4)], px=.25)

    # bluza rozpięta na piersi: skorupa z otworem z przodu, zamek na brzegach, ściągacz, stojący kołnierz
    BL = [(12.6, 6.9, 6.7, 2.9, 0, .3), (13.2, 7.4, 7.2, 3.1, 0, .3), (15.0, 7.4, 7.2, 3.1, 0, .1), (15.8, 7.1, 6.9, 3.0, 0, .0), (17.4, 7.2, 7.1, 3.1, 0, -.5), (19.4, 7.6, 8.2, 3.4, 0, -1.6), (21.8, 7.8, 8.8, 3.5, 0, -2.1), (24.4, 7.2, 8.1, 3.2, 0, -1.6), (27, 5.7, 6.1, 2.6, 0, -.6)]
    rozp = lambda y: float(np.interp(y, [12.6, 15.4, 18, 21.4, 24.4, 27], [4.6, 4.5, 4.35, 4.0, 3.5, 2.7]))  # pół szerokości otworu
    m.warstwa("Klatka@bluza")
    m.sciete("Klatka@bluza", lambda x, y, z: None if z < 0 and abs(x) < rozp(y) else BLUZA_C if y < 15.4 else BLUZA, BL, px=.25, wieka="d")
    kol = [(25.2, 6.6, 7.0, 3.0, 0, -.7), (27.6, 5.9, 6.2, 2.7, 0, -.3), (30.6, 6.8, 6.9, 3.0, 0, .5)]
    wew = [(26.4, 5.2, 5.4, 2.3, 0, -.3), (30.6, 6.1, 6.2, 2.7, 0, .5)]
    szer = lambda y: 2.9 + max(0, y - 26) * .42
    m.sciete("Klatka@bluza", lambda x, y, z: None if z < 0 and abs(x) < szer(y) else BLUZA, kol, px=.25, wieka="")
    m.sciete("Klatka@bluza", lambda x, y, z: None if z < 0 and abs(x) < szer(y) else BLUZA_C, wew, px=.25, wieka="", wewn=True)
    r0, r1 = kol[-1], wew[-1]
    A, B = ([(x, r[0], z) for x, z in ((-r[1] + r[3], -r[2] + r[5]), (-r[1], -r[2] + r[3] + r[5]), (-r[1], r[2] - r[3] + r[5]), (-r[1] + r[3], r[2] + r[5]), (r[1] - r[3], r[2] + r[5]), (r[1], r[2] - r[3] + r[5]), (r[1], -r[2] + r[3] + r[5]), (r[1] - r[3], -r[2] + r[5]))] for r in (r0, r1))
    for i in range(7):  # rant kołnierza (przód otwarty)
        m.sciana("Klatka@bluza", [A[i], A[i + 1], B[i + 1], B[i]], BLUZA_C, n=(0, 1, 0))
    for s in (-1, 1):
        ys = [12.7, 13.3, 15.0, 15.8, 17.4, 19.4, 21.8, 24.4, 26.2]
        m.rura("Klatka@bluza", ZAMEK, [(s * rozp(y), y, m.przod(BL, rozp(y), y) + .32) for y in ys], [(.5, .62)] * len(ys), ksztalt=KS, gora=(0, 0, -1))
        ys = [25.4, 27.6, 30.55]
        m.rura("Klatka@bluza", BLUZA, [(s * szer(y), y, m.przod(kol, szer(y), y) + .5) for y in ys], [(.62, .55)] * 3, ksztalt=KS, gora=(0, 0, -1))
    m.klocek("Klatka@bluza", ZLOTO_C, -rozp(20) - .45, -rozp(20) + .45, 18.6, 20.2, m.przod(BL, 4, 20) - .75, m.przod(BL, 4, 20) - .1)  # suwak
    p = Plotno(.2, 3, 9, 18, 27)  # łapka klubu na piersi
    x, y = 5.75, 21.9
    p.maluj(BIALY, p.el(x, y - .35, .95, .72, 2.3) | p.el(x - 1.15, y + .45, .36, .46) | p.el(x + 1.15, y + .45, .36, .46) | p.el(x - .42, y + 1.0, .38, .5) | p.el(x + .42, y + 1.0, .38, .5))
    m.naklej("Klatka@bluza", p, 0, na="Klatka@bluza", odsun=.12)

    # głowa z szyją w trzech opalizujących pasach, na czubku zaczesane pióra
    m.sciete("Glowa", lambda x, y, z: FIOL if y < 27.0 + zab(x, z) else NIEB if y < 28.6 + zab(x, z) else ZIEL if y < 30.3 + zab(x, z) else GLOWA, LEB, px=.25)
    for x, y0, dy, dz, r in ((0, 38.7, 2.9, 5.6, 1.55), (-1.9, 38.1, 2.0, 4.8, 1.25), (1.9, 38.1, 2.0, 4.8, 1.25)):
        m.rura("Glowa", SZARY_C, [(x * .8, y0 - .6, -3.4), (x, y0 + dy * .72, -1.6), (x * 1.1, y0 + dy, 1.0), (x * 1.15, y0 + dy * .8, dz - 1.6)], [(r * .8, r * .8), (r, r * .9), (r * .8, r * .8), (.08, .08)], ksztalt=KS, gora=(0, 1, 0))
    # górny dziób, w środku czerwono
    m.sciete("Glowa", DZIOB, [(30.35, .45, .45, .2, 0, -9.55), (30.9, .75, .9, .4, 0, -9.0), (31.3, 1.5, 2.1, .95, 0, -7.6), (32.1, 1.5, 2.1, .95, 0, -7.4), (33.0, .9, 1.3, .55, 0, -6.6)])
    m.klocek("Glowa", USTA, -.85, .85, 30.5, 31.4, -7.4, -5.4, bez="gt")
    m.sciete("Dziob", lambda x, y, z: USTA if y > 31.2 else DZIOB_C, [(29.9, .7, .9, .4, 0, -6.7), (30.6, 1.15, 1.6, .7, 0, -7.0), (31.22, 1.3, 1.85, .8, 0, -7.15)])

    # skrzydła jak ręce: rękaw z dwoma paskami, ściągacz, dłoń z lotek
    X = -7.3
    pasy = lambda x, y, z: BIALY if x < X - 1.0 and (-1.15 < z < -.4 or .4 < z < 1.15) else BLUZA
    m.sciete("SkrzL1", pasy, [(15.4, 1.6, 1.8, .7, X, 0), (16.6, 2.05, 2.4, .85, X, 0), (21, 2.35, 2.8, 1.0, X, 0), (24, 2.35, 2.8, 1.0, X + .1, 0), (25.9, 1.6, 2.0, .8, X + .9, 0)], px=.25)
    m.sciete("SkrzL2", pasy, [(11.4, 1.75, 2.1, .75, X, 0), (13, 2.05, 2.45, .85, X, 0), (16.6, 2.1, 2.5, .9, X, 0), (18.0, 1.6, 1.9, .7, X, 0)], px=.25)
    m.opaska("SkrzL2", BLUZA_C, [(10.2, 1.6, 1.9, .7, X, 0), (12.6, 1.8, 2.2, .8, X, 0)], 10.2, 12.4, .4)
    m.sciete("SkrzL2", SZARY, [(7.6, .95, 1.7, .5, X, 0), (8.8, 1.15, 2.1, .6, X, 0), (10.9, 1.15, 1.9, .6, X, 0)])
    for z, y1, r in ((-1.45, 6.3, .78), (0, 5.5, .85), (1.45, 5.9, .78)):  # lotki jak palce
        m.rura("SkrzL2", lambda i, j: SZARY if i < 2 else SZARY_C, [(X, 9.4, z * .7), (X, 7.8, z * 1.0), (X - .05, y1 + 1.0, z * 1.15), (X - .1, y1, z * 1.2)], [(r * .8, r), (r * .9, r * 1.05), (r * .85, r), (r * .4, r * .45)], ksztalt=KS, gora=(1, 0, 0))
    m.rura("SkrzL2", SZARY, [(X + .1, 10.2, -1.4), (X + .2, 9.0, -2.7), (X + .2, 8.0, -3.2)], [(.7, .75), (.75, .8), (.35, .35)], ksztalt=KS, gora=(1, 0, 0))  # kciuk

    # nogi: puch, cienkie różowe golenie, wielkie palce
    X = -3.18
    m.sciete("NogaL1", SZARY, [(5.4, 1.3, 1.3, .55, X, .6), (6.6, 2.1, 2.2, .9, X, .6), (9.2, 2.9, 3.0, 1.2, X, .6), (12.0, 3.0, 3.2, 1.3, X + .1, .7), (13.4, 2.2, 2.4, 1.0, X + .3, .7)])
    m.sciete("NogaL2", lambda x, y, z: NOGA_C if 2.6 < y < 3.3 or 4.2 < y < 4.9 else NOGA, [(.7, .8, .8, .33, X, .6), (1.6, 1.05, 1.05, .43, X, .6), (3, .85, .85, .35, X, .6), (5.4, .85, .85, .35, X, .6), (7.4, 1.0, 1.0, .42, X, .6)], px=.1)
    spod = lambda i, j: PODUSZKA if j == 3 else NOGA
    for a, dl in ((24, 5.0), (0, 5.5), (-24, 5.0), (180, 3.1)):
        c, d = math.sin(math.radians(a)), -math.cos(math.radians(a))
        q = lambda r, y: (X + c * r, y, .5 + d * r)
        m.rura("StopaL", spod, [q(-.5, .95), q(dl * .45, .95), q(dl * .8, .8), q(dl, .72)], [(.95, 1.05), (.95, 1.05), (.8, 1.0), (.7, .72)], ksztalt=KS, gora=(0, 1, 0))
        m.rura("StopaL", PAZUR, [q(dl - .4, .78), q(dl + .5, .66), q(dl + 1.25, .3)], [(.5, .52), (.42, .42), (.06, .06)], ksztalt=KS, gora=(0, 1, 0))
    m.sciete("StopaL", NOGA, [(.05, 1.0, 1.0, .4, X, .4), (.5, 1.5, 1.6, .6, X, .4), (1.4, 1.35, 1.4, .55, X, .4), (2.2, .8, .8, .33, X, .6)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL1", "NogaL2", "StopaL")

    # ogon: wachlarz z ciemną przepaską
    for i, a in ((-2, -34), (2, 34), (-1, -17), (1, 17), (0, 0)):
        c, d, y = math.sin(math.radians(a)), math.cos(math.radians(a)), 12.3 + .12 * (2 - abs(i))
        q = lambda r, h: (c * r * .95, y + h, 5.2 + d * r)
        m.rura("Ogon", lambda i, j: (SZARY, SZARY, SZARY_C, JASNY)[i], [q(-1.8, .5), q(2.4, -1.0), q(5.2, -2.7), q(6.6, -3.6), q(7.5, -4.2)], [(.5, 1.1), (.55, 1.5), (.5, 1.75), (.45, 1.7), (.3, .95)], ksztalt=KS, gora=(0, 1, 0))

    # gwizdek na sznurku (kółko w stawie, ustnik u góry)
    G = (0, 21.9)
    for s in (-1, 1):
        w = [(s * 3.6, 27.2), (s * 2.9, 25.6), (s * 1.7, 23.6), (s * .1, G[1] + .1)]
        m.rura("Klatka", SZNUR, [(x, y, m.przod(PIERS, x, y) - .1) for x, y in w], [.42] * 4, ksztalt=KS)
    z = -10.6
    t = [(.62 * math.cos(math.radians(45 * i)), G[1] - .35 + .62 * math.sin(math.radians(45 * i)), z) for i in range(8)]
    m.rura("Gwizdek", ZLOTO_C, t, .24, obrot=45, zamknij=True, gora=(0, 0, 1))
    c, d = math.cos(math.radians(-62)), math.sin(math.radians(-62))  # oś ustnika: w dół i w bok
    o = lambda u, v: (G[0] - .1 + u * c - v * d, G[1] - .7 + u * d + v * c)
    m.plyta("Gwizdek", ZLOTO, [o(0, -.75), o(3.0, -.75), o(3.0, .75), o(0, .75)], z - .75, z + .75)
    s = o(3.1, .85)
    kolo = lambda r: [(s[0] + r * math.cos(math.radians(22.5 + 30 * i)), s[1] + r * math.sin(math.radians(22.5 + 30 * i))) for i in range(12)]
    m.plyta("Gwizdek", ZLOTO, kolo(1.75), z - 1.0, z + 1.0, brzeg=ZLOTO_C)
    m.plyta("Gwizdek", ZLOTO_J, kolo(1.05), z - 1.12, z - .9)
    m.plyta("Gwizdek", ZLOTO_C, kolo(.5), z - 1.2, z - .9)
    m.plyta("Gwizdek", DZIOB_C, [o(1.35, -.5), o(1.95, -.5), o(1.95, .5), o(1.35, .5)], z - .85, z - .6)

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", (0, 2.98, -.46), stale=True)
        oczy(m, n)
    return m


if __name__ == "__main__":
    golab().zapisz("golab", wys=3.4)
