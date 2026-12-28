# -*- coding: utf-8 -*-
"""kos_smok: Eclipse Dragon z gry (`zacmienie`: czarny smok ze złotymi brzegami, a za nim całe zaćmienie słońca) w swojej prawdziwej wielkości: 2,2 studa, oczy na tej samej wysokości co u małego (1,456).
Rogi i skrzydła mają obrys olbrzyma z końca odcinka 4 (CIEN4 w ../../odc4/aktorzy_serce4.luau.txt), więc jego cień jest dokładnie tamtym cieniem.
python -B swiat/film_anime/odc5/obsada/smok.py → kos_smok.luau, kos_smok_oczy.luau (złote oczy cienia)

KOŚCI: Tulow, Glowa, Szczeka (−24 mówi, −42 krzyczy), RogL, RogP, UchoL, UchoP (złote płetwy policzków: góra–dół i przechył), RekaL1, RekaL2, DlonL, PalceL (wszystkie pazury; góra–dół zaciska), PalecL1 … PalecL3 (każdy osobno: od zewnątrz do środka) i tak samo P,
LotL1 (bark skrzydła), LotL2 (czubek), LotP1, LotP2, NogaL1, StopaL, NogaP1, StopaP, Ogon1, Ogon2, Kita. W spoczynku skrzydła są rozłożone jak u cienia.
Na plecach: DiodaSlonce (tarcza), DiodaKorona (obręcz i promienie), Pokrywa (czarne wieko z uchwytem), Szelki. W piersi: DiodaIskra, BlaskIskry (ukryte). Koszulki: Kosmiczna, KosmicznaL, KosmicznaP (1) i ukryte Koszulka, KoszulkaL, KoszulkaP (czerwona 3). Megafon wisi na Tulow (ukryty).
Usta_* to kreska na pysku, dobiera ją A.smok (../aktorzy_obsada5.luau.txt)."""
from pomoc5 import *  # noqa: F401,F403

K = .08
LUSKA, LUSKA_C, LUSKA_J, BLONA = "3B3543", "292430", "716879", "251E2C"  # węglowa czerń jak w grze, nie fiolet
ZAR, ZAR_C = "FF8A34", "E2521E"
ZLOTO, ZLOTO_C, ZLOTO_J = "FFDD48", "FFC234", "FFF6C4"  # jaśniejsze niż w grze: cień filmu ciągnie żółty w pomarańczowy
OBRYS, ZREN, OKO_G, OKO, OKO_J, KRESKA = "1B1026", "2A0E2C", "F39A1C", "FFD23A", "FFF0A6", "FFDC6A"
ROZ, USTA, JEZYK, KIEL = "D8587E", "7A1536", "FF7F9C", "FFF8E4"
MINY = ("zwykla", "szok", "zacisniete", "lzy", "wstyd", "usmiech", "radosc", "iskra", "zaciecie", "grozna", "w_dol", "w_gore", "w_lewo", "w_prawo", "pol", "zamkniete")
OX, OY, RX, RY = 4.1, 18.35, 2.6, 3.05
LEB = [(12.3, 4.6, 4.2, 1.8), (13.5, 6.7, 5.8, 2.5), (15.2, 7.5, 6.6, 2.8), (18.6, 7.6, 6.8, 2.8), (21.7, 7.4, 6.6, 2.7), (23.3, 6.3, 5.6, 2.4), (24.3, 4.3, 3.8, 1.7)]
PYSK = [(12.6, 2.6, 2.5, 1.0, 0, -8.2), (13.8, 3.0, 2.9, 1.2, 0, -8.0), (14.9, 2.7, 2.5, 1.0, 0, -7.7), (15.7, 1.6, 1.6, .7, 0, -7.2)]
KORPUS = [(1.7, 3.4, 3.0, 1.4), (3.0, 5.2, 4.6, 2.0), (5.0, 5.9, 5.2, 2.3), (8.0, 5.7, 5.0, 2.2), (11.0, 4.9, 4.4, 1.9), (13.4, 3.9, 3.6, 1.6)]
SL = (0, 19.6)  # środek słońca na plecach
# obrys olbrzyma: x0, x1 (od osi), y0, y1 w komórkach 0,504 × 0,611 studa; olbrzym jest 10,92 raza większy od smoka
CIEN4 = "9,12,41,45 19,24,42,43 18,27,41,42 18,30,40,41 8,12,40,41 17,30,39,40 7,12,36,40 16,30,38,39 16,31,37,38 15,31,36,37 14,31,34,36 4,12,34,36 4,9,33,34 13,32,32,34 0,9,30,33 12,32,31,32 11,33,30,31 0,33,28,30 0,34,25,28 0,31,24,25 0,24,23,24 28,31,22,24 0,23,21,23 0,22,20,21 0,21,19,20 0,20,18,19 18,20,17,18 0,8,11,18 0,7,9,11 0,8,6,9 3,8,0,6"
SKALA = 15.9 / 1.456
KOM = (.504 / SKALA / K, .611 / SKALA / K)  # komórka obrysu w kostkach smoka


def skrzydlo():
    """→ {(i, j): barwa}: złote kości i brzeg, ciemna błona, na dole żar"""
    c = set()
    for q in CIEN4.split():
        x0, x1, y0, y1 = map(int, q.split(","))
        for j in range(y0, y1):
            for i in range(x0, x1):
                if j >= 17 and i >= (13 if j >= 31 else 9) and not (j >= 34 and i < 14):
                    c.add((i, j))
    kosci = set()
    for (x0, y0), (x1, y1) in (((20, 41), (29, 22)), ((19, 41), (18, 17))):  # dwa palce skrzydła od przegubu do dolnych czubków
        for j in range(y1, y0 + 1):
            kosci.add((round(x0 + (x1 - x0) * (y0 - j) / (y0 - y1)), j))
    w = {}
    for i, j in c:
        rama = (i, j + 1) not in c or (i, j + 2) not in c or (i + 1, j) not in c and i > 24
        dol = min((d for d in range(1, 7) if (i, j - d) not in c), default=9)
        w[i, j] = ZLOTO if rama or (i, j) in kosci or (i - 1, j) in kosci else ZAR if dol <= 2 else ZAR_C if dol <= 4 else BLONA
    return w


def oczy(p, mina):
    for s in (-1, 1):  # s = 1: prawa strona patrzącego
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę pyska
        if mina == "zacisniete":  # > <
            rz = [(wn(-2.4), y + 1.9), (wn(1.9), y - .2), (wn(-2.4), y - 2.3)]
            p.maluj(OBRYS, p.lin(rz, [1.5, 2.1, 1.5])).maluj(KRESKA, p.lin(rz, [.7, 1.15, .7]))
            continue
        if mina in ("usmiech", "radosc"):
            l = p.luk(x, y - 1.3, 2.4, 2.5, 10, 170)
            rzesa(p, l, 1.7, OBRYS); rzesa(p, l, 1.05, KRESKA)
            continue
        if mina == "zamkniete":
            p.maluj(LUSKA_J, p.el(x, y - .1, RX - .1, RY - .35, 2.3)).maluj(LUSKA_C, p.el(x, y - .1, RX - .1, RY - .35, 2.3) & p.pas(y1=y - 1.2))
            p.maluj(LUSKA_J, p.el(x, y + .5, RX - .1, RY - .7, 2.3))
            rzesa(p, p.luk(x, y - .1, RX - .1, 2.15, 194, 346), .72, KRESKA)
            continue
        rx, ry = (RX + .15, RY + .2) if mina in ("lzy", "szok", "iskra") else (RX, RY)
        p.maluj(OBRYS, p.el(x, y, rx, ry, 2.35))
        w = p.el(x, y, rx - .38, ry - .38, 2.3)
        if mina == "szok":  # oczy jak talerze, źrenice jak szpilki
            p.maluj("FFF9DC", w).maluj(OKO, p.el(x, y - .1, 1.0, 1.15)).maluj(ZREN, p.el(x, y - .1, .5, .62))
            continue
        p.maluj(OKO, w).maluj(OKO_G, w & p.pas(y0=y + 1.35)).maluj(OKO_J, w & ~p.el(x, y + .8, rx - .2, ry - .2, 2.3))
        dx, dy = dict(w_dol=(0, -1.0), w_gore=(0, 1.0), w_lewo=(1.05, 0), w_prawo=(-1.05, 0), wstyd=(.75, -.85), pol=(0, -.1)).get(mina, (-s * .12, 0))  # „lewo” to lewa strona smoka, czyli prawa patrzącego
        zx, zy = dict(grozna=(.55, 2.0), zaciecie=(.95, 1.75), lzy=(1.55, 2.05), iskra=(1.6, 2.1), wstyd=(1.15, 1.6)).get(mina, (1.35, 1.9))
        X, Y = x + dx, y + dy
        p.maluj(ZREN, p.el(X, Y, zx, zy, 2.1) & w)
        if mina == "iskra":  # czteroramienna gwiazda i odblaski
            r = 1.5
            p.maluj(ZLOTO_J, p.wiel([(X, Y + .25 + r), (X + .32, Y + .57), (X + r * .8, Y + .25), (X + .32, Y - .07), (X, Y + .25 - r), (X - .32, Y - .07), (X - r * .8, Y + .25), (X - .32, Y + .57)]) & w)
            p.maluj(BIALY, (p.el(x - 1.0, y + 1.55, .5, .55) | p.el(x + 1.0, y - 1.3, .38, .4)) & w)
        elif mina == "grozna":
            p.maluj(BIALY, p.el(X - .75, Y + .9, .35, .4) & w)
        else:
            p.maluj(BIALY, (p.el(X - .62, Y + .85, .72, .8) | p.el(X + .62, Y - .8, .36, .4)) & w)
        if mina == "lzy":
            fala = y - 1.45 + .25 * np.sin((p.X - x) * 2.6 + .6)
            p.maluj(WODA, w & (p.Y < fala)).maluj(WODA_J, w & (p.Y < fala) & (p.Y > fala - .42)).maluj(BIALY, p.el(x - .9, y - 2.0, .5, .28) & w)
            kr = p.el(wn(-2.0), y - 3.3, .82, .9) | p.wiel([(wn(-1.25), y - 3.0), (wn(-2.75), y - 3.0), (wn(-2.05), y - 1.7)])
            p.maluj(OBRYS, p.el(wn(-2.0), y - 3.3, 1.12, 1.2)).maluj(WODA, kr).maluj(BIALY, p.el(wn(-2.0) - .25, y - 3.2, .26, .34))
        if mina in ("grozna", "zaciecie"):  # powieka tnie oko skosem, jak u cienia
            a, b = (.25, 3.0) if mina == "grozna" else (1.0, 2.9)
            pl = p.wiel([(wn(3.4), y + 6), (wn(3.4), y + a), (wn(-3.4), y + b), (wn(-3.4), y + 6)])
            p.usun(pl).maluj(OBRYS, p.lin([(wn(2.6), y + a + .32), (wn(-2.7), y + b - .3)], [.85, .6]))
        elif mina == "wstyd":
            pl = p.wiel([(wn(3.4), y + 6), (wn(3.4), y + 2.7), (wn(-3.4), y + .7), (wn(-3.4), y + 6)]) & p.el(x, y, rx, ry, 2.35)
            p.maluj(LUSKA_J, pl & p.el(x, y, rx - .3, ry - .3, 2.3)).maluj(OBRYS, p.lin([(wn(2.4), y + 2.45), (wn(-2.6), y + .95)], [.4, .6]) & p.el(x, y, rx, ry, 2.35))
        elif mina == "pol":
            d = -.15
            g = p.pas(y0=y + d) & p.el(x, y, rx, ry, 2.35)
            p.maluj(LUSKA_J, g & p.el(x, y, rx - .3, ry - .3, 2.3)).maluj(OBRYS, p.pas(y0=y + d - .3, y1=y + d + .25) & p.el(x, y, rx, ry, 2.35))
    if mina in ("wstyd", "usmiech", "radosc", "lzy", "zacisniete"):
        for s in (-1, 1):
            p.maluj(ROZ, p.el(s * 5.9, 14.7, 1.5, .8) & ~p.jest(WODA, BIALY, OBRYS))
        if mina == "wstyd":
            for s in (-1, 1):
                for i in (-1, 0, 1):
                    p.maluj("FF9DB4", p.lin([(s * 5.9 + i * .75 + .2, 15.0), (s * 5.9 + i * .75 - .2, 14.1)], .28))
    if mina == "szok":  # kropla potu
        kr = p.el(-6.4, 21.6, .9, 1.0) | p.wiel([(-7.2, 22.0), (-5.6, 22.0), (-6.2, 23.7)])
        p.maluj(WODA_C, kr).maluj(WODA, kr & p.el(-6.3, 21.75, .64, 1.5)).maluj(BIALY, p.el(-6.65, 21.9, .23, .34))


def brwi(m, mina):
    """złote łuki nad oczami, jak u smoka z gry: (x od osi, y), długość, grubość, kąt (+: gniew, −: smutek), wygięcie"""
    (x, y), dl, gr, kat, luk = dict(szok=((4.0, 22.7), 3.6, .5, -13, .7), zacisniete=((4.0, 21.2), 4.6, .62, 20, .1), lzy=((4.1, 22.3), 4.2, .52, -24, .4), wstyd=((4.0, 22.0), 4.2, .52, -26, .3), usmiech=((4.1, 21.8), 4.0, .5, -5, .6), radosc=((4.1, 22.2), 4.2, .52, -6, .7),
                                    iskra=((4.0, 22.5), 4.0, .52, -9, .6), zaciecie=((3.9, 20.9), 5.2, .7, 20, -.2), grozna=((3.9, 20.5), 5.6, .78, 27, -.35), w_dol=((4.1, 22.1), 4.0, .5, -11, .4), w_gore=((4.0, 22.5), 4.0, .5, -8, .55), pol=((4.1, 22.0), 4.0, .5, -7, .35), zamkniete=((4.1, 21.7), 4.0, .5, -8, .4)).get(mina, ((4.1, 22.2), 4.2, .52, -8, .45))
    for s in (-1, 1):
        c, pkt = math.radians(kat), []
        for f in (-1, -.55, 0, .55, 1):
            u, v = f * dl / 2, luk * (1 - f * f)
            X, Y = x + u * math.cos(c) - v * math.sin(c), y + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * X, Y, m.przod(LEB, X, Y) - .55))
        m.rura("Mina_" + mina, ZLOTO, pkt, [(gr * q, .34) for q in (.75, 1.1, 1.1, .9, .45)], ksztalt=KS, gora=(0, 1, 0))


USTA_K = {  # kreska na przodzie pyska: punkty (x, y), grubość
    "zwykle": ([(-1.9, 13.85), (-1.1, 13.35), (0, 13.2), (1.1, 13.35), (1.9, 13.85)], .38),
    "usmiech": ([(-2.4, 14.35), (-1.6, 13.45), (0, 13.05), (1.6, 13.45), (2.4, 14.35)], .5),
    "smutek": ([(-1.6, 13.05), (-.85, 13.6), (0, 13.75), (.85, 13.6), (1.6, 13.05)], .4),
    "drzy": ([(-1.9, 13.25), (-1.3, 13.75), (-.65, 13.2), (0, 13.75), (.65, 13.2), (1.3, 13.75), (1.9, 13.25)], .4),
    "prosto": ([(-1.3, 13.4), (1.3, 13.4)], .4),
}


def lapa(m, X=-6.7):
    """ramię, przedramię, dłoń i trzy pazury w rzędzie na boki: z podniesioną łapą pazury widać od przodu, na cieniu też"""
    m.sciete("RekaL1", LUSKA, [(7.6, 1.15, 1.25, .5, X, 0), (9.2, 1.5, 1.65, .65, X, 0), (11.4, 1.55, 1.75, .65, X + .35, 0), (12.6, .9, 1.1, .45, X + .9, 0)])
    m.sciete("RekaL2", LUSKA, [(4.8, 1.25, 1.3, .5, X, 0), (6.4, 1.5, 1.5, .6, X, 0), (8.2, 1.15, 1.25, .5, X, 0)])
    m.sciete("DlonL", LUSKA, [(3.0, 1.75, 1.15, .5, X, -.1), (4.2, 1.95, 1.4, .6, X, -.1), (5.6, 1.3, 1.2, .5, X, 0)])
    m.rura("DlonL", lambda i, j: (LUSKA, ZLOTO, ZLOTO_J)[i], [(X + 1.4, 4.7, -.5), (X + 2.5, 4.0, -1.0), (X + 2.8, 3.1, -1.4), (X + 2.6, 2.1, -1.6)], [(.75, .75), (.7, .7), (.5, .5), (.05, .05)], ksztalt=KS, gora=(0, 0, 1))
    for nr, (dx, d) in enumerate(((-1.45, .25), (0, 0), (1.45, .25)), 1):
        m.rura("PalecL%d" % nr, lambda i, j: (LUSKA, LUSKA, ZLOTO, ZLOTO_J)[i], [(X + dx * .85, 3.7, -.1), (X + dx, 2.8 + d * .3, -.25), (X + dx * 1.1, 2.25 + d, -.35), (X + dx * 1.16, 1.75 + d, -.55), (X + dx * 1.16, .85 + d, -1.0)], [(.72, .8), (.8, .85), (.74, .78), (.55, .58), (.05, .05)], ksztalt=KS, gora=(0, 0, 1))


def smok():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 4.6, 0)).kosc("Glowa", "Tulow", st(0, 12.8, 0)).kosc("Szczeka", "Glowa", st(0, 13.0, -6.2))
    m.pary(("Rog#", "Glowa", st(4.8, 23.4, -.6)), ("Ucho#", "Glowa", st(7.2, 17.2, .8)), ("Reka#1", "Tulow", st(5.5, 11.6, 0)), ("Reka#2", "Reka#1", st(6.7, 8.0, 0)), ("Dlon#", "Reka#2", st(6.7, 5.0, 0)), ("Palce#", "Dlon#", st(6.7, 3.4, -.1)),
           ("Lot#1", "Tulow", st(3.0, 13.4, 5.2)), ("Lot#2", "Lot#1", st(11.5, 24.0, 5.2)), ("Noga#1", "Tulow", st(2.7, 4.8, 0)), ("Stopa#", "Noga#1", st(2.8, 1.6, .2)))
    for q in "LP":
        for nr, dx in enumerate((-1.45, 0, 1.45), 1):
            m.kosc("Palec%s%d" % (q, nr), "Palce" + q, st((-6.7 + dx * .85) * (1 if q == "L" else -1), 3.9, -.1))
    m.kosc("Ogon1", "Tulow", st(0, 3.8, 4.0)).kosc("Ogon2", "Ogon1", st(0, 2.9, 8.2)).kosc("Kita", "Ogon2", st(0, 5.6, 11.6))
    for n in ("DiodaSlonce", "DiodaKorona", "Pokrywa", "Szelki", "Kosmiczna", "Koszulka", "DiodaIskra", "BlaskIskry", "Megafon"):
        m.kosc(n, "Tulow", dict(DiodaSlonce=st(*SL, 9.2), DiodaKorona=st(*SL, 9.2), Pokrywa=st(*SL, 9.2), DiodaIskra=st(0, 9.2, -5.4), BlaskIskry=st(0, 9.2, -5.6), Megafon=st(0, 12.4, -10.4)).get(n, st(0, 8.0, 0)))
    for z in "LP":
        for n in ("Kosmiczna", "Koszulka"):
            m.kosc(n + z, "Reka%s1" % z, st((-1 if z == "L" else 1) * 5.5, 11.6, 0))

    # tułów, złote prążki brzucha (z gry) widać na szyi i pod koszulką
    brzuch = lambda x, y, z: (ZLOTO_C if int(y * 1.0) % 2 else ZLOTO) if z < -.5 and abs(x) < 2.9 else LUSKA
    m.sciete("Tulow", brzuch, KORPUS, px=.5)

    # głowa: czarny sześcian o ściętych rogach, jaśniejszy pysk ze złotym rożkiem i dwoma mlecznymi kiełkami
    m.sciete("Glowa", lambda x, y, z: LUSKA, LEB)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", lambda x, y, z: USTA if y < 12.65 else LUSKA_J, PYSK, px=.25)
    m.warstwa("Glowa@noz")
    p = Plotno(.125, -3.2, 3.2, 12.3, 15.8)
    for s in (-1, 1):
        p.maluj(LUSKA_C, p.el(s * 1.45, 14.75, .42, .3, 2.2, -s * 18))
    m.naklej("Glowa@noz", p, 0, na="Glowa@pysk", odsun=.06)
    m.klocek("Glowa", USTA, -2.1, 2.1, 11.6, 12.6, -7.4, -6.2, bez="gt")
    m.sciete("Glowa", ZLOTO, [(15.2, 1.2, 1.15, .5, 0, -8.8), (16.3, .9, .85, .4, 0, -8.8), (17.9, .22, .22, .1, 0, -8.6)])
    for s in (-1, 1):
        m.sciete("Glowa", KIEL, [(11.75, .12, .12, .05, s * 1.75, -10.05), (12.3, .34, .32, .13, s * 1.75, -10.0), (12.8, .42, .4, .16, s * 1.75, -9.95)])
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 12.5 else LUSKA_J, [(11.2, 1.8, 1.8, .75, 0, -7.7), (11.9, 2.3, 2.2, .9, 0, -7.9), (12.6, 2.4, 2.3, .95, 0, -8.0)])
    m.sciete("Szczeka", JEZYK, [(12.55, 1.25, 1.45, .6, 0, -8.1), (12.85, 1.05, 1.25, .55, 0, -8.1)], wieka="g")
    # małe zaćmienie na czole
    m.warstwa("Glowa@znak")
    p = Plotno(.25, -2.5, 2.5, 19.4, 23.4)
    p.maluj(ZLOTO, p.el(0, 21.75, 1.25, 1.25)).maluj(OBRYS, p.el(0, 21.75, .65, .65))
    m.naklej("Glowa@znak", p, 0, na="Glowa", odsun=.12)

    # rogi: szara nasada, złoty środek, kremowy czubek (obrys jak u olbrzyma)
    m.sciete("RogL", LUSKA_J, [(22.8, 2.1, 1.7, .6, -4.7, -.9), (25.0, 2.1, 1.6, .6, -4.8, -.7), (25.9, 1.45, 1.4, .5, -5.45, -.6), (27.6, 1.45, 1.35, .5, -5.45, -.5)])
    m.sciete("RogL", ZLOTO, [(27.6, 1.4, 1.3, .5, -5.45, -.5), (29.5, 1.35, 1.2, .5, -5.5, -.4)])
    m.sciete("RogL", ZLOTO_J, [(29.5, .9, .9, .35, -6.0, -.4), (31.5, .75, .75, .3, -6.05, -.3)])
    # płetwy policzków
    m.plyta("UchoL", ZLOTO, [(-6.9, 19.4), (-8.6, 20.6), (-10.2, 19.6), (-9.3, 17.6), (-9.9, 15.6), (-8.4, 14.2), (-6.9, 14.6)], .1, 1.5)
    m.plyta("UchoL", LUSKA_J, [(-6.9, 18.6), (-8.4, 19.3), (-9.1, 18.9), (-8.5, 17.5), (-8.9, 15.9), (-8.2, 15.1), (-6.9, 15.4)], -.25, 1.85)

    # skrzydła
    kom = skrzydlo()
    for z, lu in (("L", False), ("P", True)):
        plytka(m, lambda i, j, z=z: "Lot%s%d" % (z, 1 if i < 20 else 2), kom, KOM, 4.7, 5.7, lustro=lu)
        m.kloc("Lot%s1" % z, LUSKA_J, ((-1 if z == "L" else 1) * 4.6, 16.4, 5.2), (1.9, 8.6, 1.6), (0, 0, 28 if z == "L" else -28))

    # łapy, nogi ze złotymi pazurami, ogon ze złotą kitą
    lapa(m)
    m.sciete("NogaL1", LUSKA, [(1.3, 1.5, 1.5, .6, -2.8, .2), (4.4, 2.0, 2.2, .85, -2.8, .1), (6.4, 1.5, 1.8, .7, -2.6, .1)])
    m.sciete("StopaL", LUSKA, [(0, 2.0, 2.6, .8, -2.9, -.9), (1.1, 2.05, 2.65, .8, -2.9, -.9), (2.1, 1.3, 1.6, .6, -2.9, -.4)])
    for dx, z in ((-1.35, -3.3), (0, -3.75), (1.35, -3.3)):
        m.sciete("StopaL", lambda x, y, zz: ZLOTO if y > .6 else ZLOTO_C, [(0, .62, 1.0, .25, -2.9 + dx, z), (.9, .6, .9, .25, -2.9 + dx, z), (1.5, .35, .5, .15, -2.9 + dx, z + .25)])
    m.odbij("RogL", "UchoL", "RekaL1", "RekaL2", "DlonL", "PalecL1", "PalecL2", "PalecL3", "NogaL1", "StopaL")
    m.rura("Ogon1", LUSKA, [(0, 4.2, 3.6), (0, 3.3, 6.0), (0, 2.9, 8.6)], [(1.7, 1.9), (1.35, 1.5), (1.15, 1.25)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Ogon2", LUSKA, [(0, 2.9, 7.9), (0, 3.2, 10.2), (0, 4.4, 11.5), (0, 5.8, 11.7)], [(1.15, 1.25), (1.05, 1.1), (.95, 1.0), (.9, .95)], ksztalt=KS, gora=(0, 1, .2))
    # płomyk: zwęża się ku górze, bo kostka z cienkim czubkiem miała w cieniu kształt krzyżyka
    m.sciete("Kita", lambda x, y, z: ZLOTO if y < 7.5 else ZLOTO_J, [(5.3, 1.3, 1.5, .4, 0, 11.7), (5.9, 1.9, 2.1, .5, 0, 11.7), (6.9, 1.95, 2.15, .5, 0, 11.7), (7.5, 1.75, 1.95, .5, 0, 11.7), (8.4, 1.25, 1.4, .4, 0, 11.75), (9.3, .7, .8, .25, 0, 11.85), (10.0, .3, .35, .1, 0, 11.95)])

    # koszulki: kosmiczna 1 i czerwona 3
    for n, nr, barwy in (("Kosmiczna", "1", KOSMOS), ("Koszulka", "3", CZERWONA)):
        koszulka_na(m, n, KORPUS, 3.7, 12.0, .5, nr, 7.9, .62, barwy, kolnierz=.9, lamowka=.8, tyl=(7.9, .6))
        r = [(q[0], *q[1:]) for q in ((8.6, 1.45, 1.6, .6, -6.7, 0), (9.2, 1.5, 1.65, .65, -6.7, 0), (11.4, 1.55, 1.75, .65, -6.35, 0), (12.6, .9, 1.1, .45, -5.8, 0))]
        koszulka_na(m, n + "L", r, 8.7, 12.4, .5, barwy=barwy, lamowka=.75)
        for z in [z for z in list(m.w) if z.split("@")[0] == n + "L"]:
            m.wiel[z.replace(n + "L", n + "P")] = [([(-x, y, q) for x, y, q in P][::-1], (-w[0], w[1], w[2]), b) for P, w, b in m.wiel[z]]

    # zaćmienie na plecach: słońce, obręcz z promieniami, czarna pokrywa z uchwytem, szelki
    walec_z(m, "DiodaSlonce", "FFE27A", SL, 7.6, 8.1, 10.3, 24, "FFF6D2", "FFF6D2")
    for z, n in ((8.02, -1), (10.38, 1)):
        kolo(m, "DiodaSlonce", "FFEDA6", SL, 7.6, z, n, 24, 5.9)
    walec_z(m, "DiodaKorona", lambda i: ("FFAE22", "FFD23A")[i % 2], SL, 9.4, 8.0, 10.4, 16, r0=7.5)
    for i in range(-5, 6):
        a, dl = math.radians(i * 27), 3.1 if i % 2 == 0 else 1.9
        s, c = math.sin(a), math.cos(a)
        f = lambda u, v: (SL[0] + u * c + v * s, SL[1] - u * s + v * c)
        m.plyta("DiodaKorona", "FFAE22", [f(-1.25, 9.1), f(1.25, 9.1), f(1.25, 9.4 + dl * .4), f(-1.25, 9.4 + dl * .4)], 8.6, 9.8)
        m.plyta("DiodaKorona", "FFF2A0", [f(-.6, 9.3 + dl * .4), f(.6, 9.3 + dl * .4), f(.6, 9.4 + dl), f(-.6, 9.4 + dl)], 8.7, 9.7)
    pokrywa(m, "Pokrywa", SL, 7.75, 10.95)
    for s in (-1, 1):
        x = s * 3.7
        m.rura("Szelki", "8A5A34", [(x, 7.2, 5.5), (x, 10.6, 5.3), (x * .95, 12.9, 3.2), (x * .9, 13.5, 0), (x * .95, 12.6, -3.6), (x, 10.6, -5.2), (x * 1.1, 7.6, -5.75), (x * 1.35, 5.2, -5.4)], [(.3, .5)] * 8, ksztalt=KS, gora=(0, .3, -1))
        m.klocek("Szelki", ZLOTO, x - .6, x + .6, 9.9, 10.9, -5.95, -5.2)

    m.klocek("Szelki", LUSKA_C, -1.6, 1.6, 15.2, 18.4, 5.6, 8.2)  # kołek, na którym siedzi słońce

    # iskra w piersi (ukryta): czteroramienna gwiazda z poświatą
    r, q = 2.3, .62
    gw = [(0, r), (q, q), (r, 0), (q, -q), (0, -r), (-q, -q), (-r, 0), (-q, q)]
    m.wielokat("DiodaIskra", [(x, 9.2 + y, -6.6) for x, y in [(1.0 * math.cos(math.pi * i / 6), 1.0 * math.sin(math.pi * i / 6)) for i in range(12)]], "FFFBE0", (0, 0, -1))
    for i in range(4):
        a = math.pi / 2 * i
        m.wielokat("DiodaIskra", [(r * math.cos(a), 9.2 + r * math.sin(a), -6.55), (q * math.cos(a) - q * math.sin(a), 9.2 + q * math.sin(a) + q * math.cos(a), -6.55), (0, 9.2, -6.55), (q * math.cos(a) + q * math.sin(a), 9.2 + q * math.sin(a) - q * math.cos(a), -6.55)], "FFE46A", (0, 0, -1))
    kolo(m, "BlaskIskry", "FFC45A", (0, 9.2), 3.3, -5.95, -1, 20)

    megafon(m, "Megafon", (0, 12.4, -15.4))

    for n, (pkt, gr) in USTA_K.items():
        m.kosc("Usta_" + n, "Glowa", st(0, 14, -11), stale=True)
        p = Plotno(.125, -3.2, 3.2, 12.3, 15.4)
        g = krzywa(pkt, 24) if len(pkt) > 2 else pkt
        p.maluj(ZLOTO, p.lin([tuple(q)[:2] for q in g], gr))
        m.naklej("Usta_" + n, p, 0, na="Glowa@pysk", odsun=.08)

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", (0, 1.456, -.57), stale=True)
        p = Plotno(.125, -7.7, 7.7, 12.9, 24.2)
        oczy(p, n)
        m.naklej("Mina_" + n, p, -6.8, na="Glowa", odsun=.14)
        brwi(m, n)
    return m


def pokrywa(m, k, s, z0, z1, r=7.9):
    """czarne wieko słońca: płytki bęben, złota obwódka, z tyłu uchwyt jak od garnka"""
    walec_z(m, k, "2B2140", s, r, z0, z1 - .5, 24, "171024", "221935")
    walec_z(m, k, "3A2D55", s, r - 1.6, z1 - .5, z1, 24, "3A2D55", "2B2140")
    x, y = s
    m.rura(k, ZLOTO, [(x - 2.2, y, z1 - .1), (x - 2.2, y, z1 + 1.3), (x - 1.2, y, z1 + 1.9), (x + 1.2, y, z1 + 1.9), (x + 2.2, y, z1 + 1.3), (x + 2.2, y, z1 - .1)], [(.5, .42)] * 6, ksztalt=KS, gora=(0, 1, 0))
    return m


def megafon(m, k, s, sk=1.0):
    """za duży megafon: ustnik w stronę +Z (do pyska), dzwon w −Z; środek chwytu w punkcie s"""
    x, y, z = s
    B, B_C, POM, POM_C, CIEM = "F4F0FF", "C9BEEA", "FF7A2C", "D9481E", "3B2F63"
    q = lambda *zz: [(x, y, z + sk * v) for v in zz]
    m.rura(k, lambda i, j: (CIEM, POM, POM, B, B, POM, POM_C)[i], q(5.2, 4.3, 3.6, 2.4, -1.5, -5.6, -6.9, -7.4), [sk * v for v in (1.35, 1.25, 1.5, 1.55, 2.4, 4.3, 5.2, 5.2)], boki=12, obrot=15, gora=(0, 1, 0), wieka=False)
    kr = lambda r, zz: [(x + r * math.sin(math.radians(30 * i)), y + r * math.cos(math.radians(30 * i)), z + sk * zz) for i in range(12)]
    A_, B_ = kr(sk * 4.7, -7.4), kr(sk * .9, -3.4)  # wnętrze dzwonu
    for i in range(12):
        j = (i + 1) % 12
        m.sciana(k, [A_[i], A_[j], B_[j], B_[i]], "D9CEF6" if i % 2 else "C7BAEC", n=(x - A_[i][0], y - A_[i][1], -.5))
    kolo(m, k, CIEM, (x, y), sk * .95, z - sk * 3.42, -1, 12)
    kolo(m, k, CIEM, (x, y), sk * 1.35, z + sk * 5.2, 1, 12)
    kolo(m, k, "FFB07A", (x, y), sk * 5.2, z - sk * 7.38, -1, 12, sk * 4.6)
    m.klocek(k, CIEM, x - .55 * sk, x + .55 * sk, y - 4.2 * sk, y - 1.2 * sk, z + .1 * sk, z + 1.7 * sk)  # uchwyt
    m.klocek(k, ZLOTO, x - .4 * sk, x + .4 * sk, y - 2.6 * sk, y - 1.8 * sk, z - .4 * sk, z + .2 * sk)  # spust
    return m


OCZY_C = {  # oczy cienia: osiem na osiem pikseli, zwykla dokładnie jak w cien4
    "zwykla": "##...... ####.... ######.. ###..### ###..### ###..### .##..##. ..####..", "szok": "..####.. .######. ###..### ##....## ##....## ###..### .######. ..####..",
    "wstyd": "......## ....#### ..###### ######## ###..### ###..### .##..##. ..####..", "zamkniete": "........ ........ ........ ........ ##....## .##..##. ..####.. ........",
    "zacisniete": "##...... ####.... ..####.. ....#### ....#### ..####.. ####.... ##......", "usmiech": "........ ..####.. .######. ###..### ##....## ##....## ........ ........",
    "pol": "........ ........ ........ ######## ###..### ###..### .##..##. ..####.."}
ZAMIEN_C = dict(lzy="wstyd", iskra="szok", radosc="usmiech", zaciecie="zwykla", grozna="zwykla", w_dol="pol", w_gore="zwykla", w_lewo="zwykla", w_prawo="zwykla")


def oczy_cienia():
    """same złote oczy na szkielecie smoka: po spłaszczeniu leżą na cieniu, z przodu i z tyłu mgły"""
    m = Aktor(K, wierzch=0, spod=0, bok=0)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 4.6, 0)).kosc("Glowa", "Tulow", st(0, 12.8, 0))
    a, ox = 100 / 23.56 / SKALA / K, 146 / 2 / 23.56 / SKALA / K  # bok oka i odległość od osi, przeliczone z kadru odcinka 4
    for n in (*OCZY_C, *ZAMIEN_C):
        k = "Mina_" + n
        m.kosc(k, "Glowa", st(0, 18.2, 0), stale=True)
        w = OCZY_C[ZAMIEN_C.get(n, n)].split()
        for s in (-1, 1):
            for j, r in enumerate(w):
                i = 0
                while i < 8:
                    e = i
                    while e < 8 and r[e] == "#":
                        e += 1
                    if e > i:
                        x0, x1 = (i / 8 - .5) * a, (e / 8 - .5) * a
                        x0, x1 = (x0 - ox, x1 - ox) if s < 0 else (ox - x1, ox - x0)  # wzór to oko po lewej stronie kadru
                        for z, nn in ((-7.1, -1), (-7.1, 1)):  # w płaszczyźnie twarzy, dwustronnie; przed cień i za cień wysuwa je biblioteka
                            m.sciana(k, [(-x0, 18.2 + (.5 - (j + 1) / 8) * a, z), (-x1, 18.2 + (.5 - (j + 1) / 8) * a, z), (-x1, 18.2 + (.5 - j / 8) * a, z), (-x0, 18.2 + (.5 - j / 8) * a, z)], "FFC21E", n=(0, 0, nn))
                    i = max(e, i + 1)
    return m


if __name__ == "__main__":
    zapisz5(smok(), "kos_smok", wys=2.2, kod="smok")
    zapisz5(oczy_cienia(), "kos_smok_oczy", wys=2.2, kod="smok")
