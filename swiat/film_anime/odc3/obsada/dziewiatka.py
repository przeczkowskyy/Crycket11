# -*- coding: utf-8 -*-
"""dziewiatka: Nine, kapitan mistrzów. Midnight Kitsune z gry na dwóch nogach: granat, fiolet i złoto, korona unosząca się nad głową, dziewięć ogonów jak promienie słońca, biała kurtka kapitana narzucona na ramiona, złota 9.
Czubek głowy na 5,5 studa, uszy na 6,2, korona do 6,9. Ogony po 5 studów.
python -B swiat/film_anime/odc3/obsada/dziewiatka.py → dziewiatka.luau

KOŚCI. Tulow (miednica), Klatka, Glowa, Szczeka (minus otwiera), UszL, UszP, Korona, RekaL1 (bark), RekaL2 (łokieć), DlonL (nadgarstek), PalceL, tak samo P; NogaL1 (biodro), NogaL2 (kolano), StopaL, tak samo P;
Kurtka (na barkach), KurtkaD (dół pleców kurtki), KurtkaL i KurtkaP (puste rękawy). Ogony (wspólny wachlarz) → Ogon1a, Ogon1b, Ogon1c … Ogon9a–c: 1 = skrajny lewy postaci (−X), 9 = prawy.
W spoczynku każdy ogon stoi prosto w górę i ma trzy równe części po 1,68 studa. Wachlarz: Ogony = { 20, 0, 0 } odchyla go w tył, OgonNa = { 0, 0, (5 − N) * kąt } rozkłada (kąt 21: pełne słońce). Czubek ogona: g:gdzie("Ogon4c", V3(0, 1.68, 0)).
Miny w_lewo i w_prawo: strony postaci (lewo = −X)."""
from pomoc3 import *  # noqa: F401,F403

K = .1
GRANAT, GRANAT_C, GRANAT_J = "3D3770", "2A2552", "5A53A0"
FIOLET, FIOLET_C, FIOLET_J = "7A3FE0", "5426B8", "A878FF"
ZLOTO, ZLOTO_C, ZLOTO_J, ZLOTO_B = "FFC636", "E8981C", "FFE07A", "FFF4C4"
BIALY, BIALY_C, OKO, USTA, JEZYK = "FFF8EC", "E4D8EE", "1C1030", "6A1638", "FF8CA8"
KURT, KURT_C, PODSZ = "FFFAF2", "E6DDF2", "8A4CE8"
MINY = ("zwykla", "usmiech", "w_dol", "w_gore", "w_lewo", "w_prawo", "powazna", "zdziwiona", "lagodna", "pol", "zamkniete")
OX, OY = 3.5, 50.4
KLATKA = [(27.0, 3.9, 3.2, 1.4), (30.0, 4.2, 3.4, 1.5), (34.5, 5.6, 4.0, 1.8), (38.4, 6.3, 4.1, 1.9), (40.6, 5.4, 3.6, 1.7), (42.2, 2.8, 2.7, 1.2), (43.6, 2.5, 2.5, 1.1)]
GLOWA = [(42.8, 3.2, 3.2, 1.3, 0, -.8), (44.2, 5.6, 4.8, 2.0, 0, -.5), (46.6, 7.4, 5.7, 2.2, 0, -.1), (50.4, 7.7, 5.9, 2.2), (53.6, 6.7, 5.4, 2.1, 0, .2), (55.4, 4.6, 4.0, 1.7, 0, .4)]
PYSZCZEK = [(45.6, 2.5, 4.1, 1.5, 0, -7.6), (46.6, 2.7, 4.2, 1.6, 0, -7.6), (47.9, 1.9, 3.1, 1.2, 0, -7.0), (48.8, 1.1, 1.6, .7, 0, -6.2)]


def oczy(p, mina):
    """wąskie, eleganckie oczy: złota tęczówka, gruba górna rzęsa z ogonkiem na zewnątrz"""
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d
        rx, ry = 2.0, 2.0
        if mina == "zdziwiona":
            rx, ry = 2.1, 2.5
        obr = p.el(x, y, rx, ry, 2.2, kat=0)
        if mina in ("usmiech", "zamkniete"):
            if mina == "usmiech":
                p.maluj(ZLOTO, p.lin(p.luk(x, y - 1.1, 2.1, 1.7, 12, 168), [.3 + .55 * math.sin(math.pi * i / 24) for i in range(25)]))
            else:
                p.maluj(ZLOTO, p.lin(p.luk(x, y + .4, 2.1, 1.3, 190, 350), [.3 + .5 * math.sin(math.pi * i / 24) for i in range(25)]))
            p.maluj(ZLOTO, p.lin([(wn(-1.9), y - .3 if mina == "zamkniete" else y - .7), (wn(-3.0), y + .5 if mina == "zamkniete" else y - .3)], [.5, .2]))
            continue
        w = p.el(x, y, rx - .28, ry - .3, 2.2)
        p.maluj(OKO, obr).maluj(BIALY, w)
        dx, dy = dict(w_lewo=(.6, 0), w_prawo=(-.6, 0), w_dol=(0, -.6), w_gore=(0, .55), lagodna=(0, -.05)).get(mina, (0, -.1))
        zr = lambda a, b: p.el(x + dx, y + dy, a, b, 2.1) & w
        a, b = (.95, 1.1) if mina == "zdziwiona" else (1.25, 1.5)
        p.maluj("C4670E", zr(a, b)).maluj(ZLOTO, zr(a - .18, b - .18)).maluj(ZLOTO_J, zr(a - .22, b - .22) & p.pas(y1=y + dy - .35)).maluj(OKO, zr(.42 if mina != "lagodna" else .6, b - .5))
        p.maluj("FFFFFF", p.el(x + dx - .5, y + dy + .5, .32, .36))
        po = dict(zwykla=(.45, .75), w_lewo=(.45, .75), w_prawo=(.45, .75), w_dol=(-.1, .25), w_gore=(1.2, 1.4), powazna=(.1, 1.15), lagodna=(1.2, .8), pol=(-.8, -.5)).get(mina)
        if po:
            u, v = po
            p.maluj(FIOLET, obr & p.wiel([(wn(3), y + 4), (wn(3), y + u), (wn(-3), y + v), (wn(-3), y + 4)])).maluj(FIOLET_C, obr & p.wiel([(wn(3), y + 4), (wn(3), y + u + .8), (wn(-3), y + v + .8), (wn(-3), y + 4)]))
        else:
            u, v = 1.9, 1.7
        p.maluj(OKO, p.lin([(wn(rx), y + u - .1), (wn(0), y + (u + v) / 2 + .1), (wn(-rx), y + v), (wn(-rx - 1.3), y + v + .75)], [.4, .6, .62, .15]))
        br = dict(powazna=((1.6, 2.7), (-2.0, 3.9)), zdziwiona=((1.4, 4.0), (-2.0, 3.9)), lagodna=((1.6, 3.9), (-2.0, 3.0))).get(mina, ((1.7, 3.2), (-2.0, 3.75)))
        p.maluj(ZLOTO, p.lin([(wn(br[0][0]), y + br[0][1]), (wn((br[0][0] + br[1][0]) / 2), y + (br[0][1] + br[1][1]) / 2 + .3), (wn(br[1][0]), y + br[1][1])], [.3, .5, .18]))


def ogon(m, i, st):
    x0 = (i - 5) * .8
    z0 = 6.0 + .5 * (i % 2)
    y0 = 25.6
    d = 16.8
    for j, l in enumerate("abc"):
        m.kosc("Ogon%d%s" % (i, l), "Ogony" if not j else "Ogon%d%s" % (i, "abc"[j - 1]), st(x0, y0 + d * j, z0))
    czesci = (([(-1.2, .9), (3, 1.5), (9, 2.1), (d + .6, 2.8)], GRANAT), ([(-.6, 2.55), (3, 3.0), (10, 3.7), (d + .4, 4.1)], FIOLET), ([(-.6, 3.9), (3, 4.2), (7.5, 3.9), (12, 2.7), (15.2, 1.3), (d, .12)], ZLOTO))
    for j, (pk, b) in enumerate(czesci):
        k = "Ogon%d%s" % (i, "abc"[j])
        B = y0 + d * j

        def barwa(x, y, z, j=j, B=B):
            q = y - B + 1.1 * abs(((x - x0) * .9) % 2 - 1)
            if j == 0:
                return GRANAT if q < 12.5 else FIOLET_C
            if j == 1:
                return FIOLET if q < 11.6 else ZLOTO_C
            return ZLOTO if q < 9.0 else ZLOTO_B
        m.sciete(k, barwa, [(B + h, r, r * .8, r * .42, x0, z0) for h, r in pk], px=.5, wieka="d" if j else "")


def dziewiatka():
    m = Aktor(K, wierzch=-.5, spod=.8, bok=.14)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 25.0, 0)).kosc("Klatka", "Tulow", st(0, 29.0, 0)).kosc("Glowa", "Klatka", st(0, 43.2, .2)).kosc("Szczeka", "Glowa", st(0, 45.4, -4.6))
    m.kosc("UszL", "Glowa", st(-4.6, 53.8, .4)).kosc("UszP", "Glowa", st(4.6, 53.8, .4)).kosc("Korona", "Glowa", st(0, 63.4, 0))
    m.pary(("Reka#1", "Klatka", st(6.6, 39.4, .2)), ("Reka#2", "Reka#1", st(7.7, 31.4, .2)), ("Dlon#", "Reka#2", st(8.0, 23.8, 0)), ("Palce#", "Dlon#", st(8.0, 20.9, 0)))
    m.pary(("Noga#1", "Tulow", st(2.7, 24.6, .1)), ("Noga#2", "Noga#1", st(3.0, 13.8, -.1)), ("Stopa#", "Noga#2", st(3.1, 3.2, .4)))
    m.kosc("Kurtka", "Klatka", st(0, 41.0, .6)).kosc("KurtkaD", "Kurtka", st(0, 32.0, 5.4)).kosc("KurtkaL", "Kurtka", st(-9.0, 39.8, 1.0)).kosc("KurtkaP", "Kurtka", st(9.0, 39.8, 1.0))
    m.kosc("Ogony", "Tulow", st(0, 25.6, 5.0))
    for i in range(1, 10):
        ogon(m, i, st)

    # tułów: strój kapitana (granat ze złotem), spodenki białe ze złotym pasem
    m.sciete("Klatka", lambda x, y, z: ZLOTO if y > 41.4 or 27.0 < y < 27.9 else GRANAT if abs(x) > 5.2 else "2E2A66", KLATKA)
    m.sciete("Tulow", lambda x, y, z: ZLOTO if y > 27.4 or abs(x) > 4.1 and abs(z) < 1.2 else KURT, [(21.6, 2.0, 2.4, 1.0), (23.4, 4.1, 3.3, 1.5), (26.2, 4.3, 3.5, 1.6), (28.2, 4.0, 3.3, 1.5)])
    m.sciete("Tulow", GRANAT, [(22.4, .8, .6, .3, 0, 3.4), (24.0, 2.6, 1.6, .8, 0, 4.4), (27.0, 2.6, 1.6, .8, 0, 4.4), (28.4, .9, .7, .3, 0, 3.6)])  # nasada ogonów

    def glowa(x, y, z):  # złoty dół twarzy, granatowa reszta, półksiężyc na czole
        ax = abs(x)
        if z < -2 and y < 47.6 + max(0, ax - 2.4) * .55 and y > 42:
            return BIALY if ax < 3.0 + (y - 44) * .1 or y < 45 else ZLOTO
        return GRANAT
    m.sciete("Glowa", glowa, GLOWA)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", lambda x, y, z: USTA if y < 45.75 else BIALY, PYSZCZEK)
    kulka(m, "Glowa@pysk", OKO, (0, 47.0, -11.7), .85, boki=8, pas=3, splaszcz=.8)
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 45.45 else BIALY_C, [(43.9, 1.1, 2.6, .8, 0, -7.0), (44.6, 1.9, 3.5, 1.3, 0, -7.3), (45.5, 2.2, 3.8, 1.4, 0, -7.4)])
    for s in (-1, 1):  # futro na policzkach: ostre pióropusze
        for (y, z, dl, op), b in (((46.6, -1.2, 5.0, -1.6), ZLOTO), ((48.6, .2, 4.4, -.2), GRANAT)):
            m.rura("Glowa", b, [(s * 5.4, y, z), (s * (6.6 + dl * .5), y + op * .4, z + .4), (s * (6.6 + dl), y + op, z + 1.0)], [(1.7, 1.3), (1.2, .9), (.08, .08)], ksztalt=KS, gora=(0, 1, 0))
    for s, k in ((-1, "UszL"), (1, "UszP")):
        x = s * 4.7
        m.sciete(k, lambda x, y, z: ZLOTO if y > 59.6 else GRANAT, [(52.6, 2.5, 1.5, .8, x, .5), (55.4, 2.3, 1.3, .7, x + s * .3, .5), (59.4, 1.2, .8, .4, x + s * .8, .5), (62.2, .15, .15, .05, x + s * 1.1, .5)])
        m.wielokat(k, [(x - 1.35, 54.6, -.95), (x + 1.35, 54.6, -.95), (x + s * .8, 59.0, -.42)], ZLOTO, (0, .1, -1))
    korona9(m, st)
    # ręce: granat, białe rękawiczki ze złotym mankietem
    m.sciete("RekaL1", GRANAT, [(30.6, 1.5, 1.6, .7, -7.7, .2), (34.0, 1.8, 1.9, .8, -7.4, .2), (38.6, 2.0, 2.1, .9, -6.9, .2), (40.6, 1.2, 1.4, .6, -6.2, .2)])
    m.sciete("RekaL2", lambda x, y, z: ZLOTO if y < 25.6 else GRANAT, [(23.6, 1.5, 1.6, .7, -8.0, 0), (25.6, 1.6, 1.7, .7, -7.95, .05), (31.8, 1.5, 1.6, .7, -7.7, .2)])
    m.sciete("DlonL", KURT, [(20.4, 1.5, 1.1, .5, -8.0, 0), (21.6, 1.7, 1.2, .5, -8.0, 0), (24.2, 1.25, 1.15, .5, -8.0, 0)])
    for i in range(4):
        x = -9.15 + i * .77
        m.sciete("PalceL", KURT, [(17.6 + .5 * (i in (0, 3)), .24, .3, .1, x, 0), (18.4, .36, .44, .16, x, 0), (21.0, .38, .52, .16, x, 0)])
    m.sciete("DlonL", KURT, [(20.2, .3, .4, .14, -6.0, -.1), (21.0, .45, .52, .2, -6.15, -.1), (22.8, .4, .5, .18, -6.8, 0)])
    # nogi: smukłe, granat, złote getry
    m.sciete("NogaL1", lambda x, y, z: KURT if y > 19.0 else ZLOTO if y > 18.2 else GRANAT, [(13.2, 1.6, 1.8, .7, -3.0, -.1), (18.2, 2.0, 2.3, .9, -2.9, 0), (18.6, 2.5, 2.8, 1.1, -2.9, 0), (25.0, 2.3, 2.8, 1.1, -2.6, .1)])
    m.sciete("NogaL2", lambda x, y, z: ZLOTO if 11.0 < y < 12.2 or y < 4.4 else KURT if y < 12.2 else GRANAT, [(2.8, 1.35, 1.45, .6, -3.1, .4), (8.6, 1.75, 2.0, .8, -3.05, .3), (12.2, 1.7, 1.9, .8, -3.0, 0), (14.4, 1.6, 1.8, .7, -3.0, -.1)])
    m.sciete("StopaL", lambda x, y, z: ZLOTO_C if y < .8 else ZLOTO, [(0, 1.9, 3.6, .9, -3.1, -1.2), (.8, 2.0, 3.7, .9, -3.1, -1.2), (2.2, 1.7, 2.6, .8, -3.1, -.5), (3.8, 1.3, 1.5, .6, -3.1, .3)])
    m.odbij("RekaL1", "RekaL2", "DlonL", "PalceL", "NogaL1", "NogaL2", "StopaL")
    kurtka(m)
    cyfra9(m)
    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, OY, -5.9), stale=True)
        p = Plotno(.125, -8, 8, 46.5, 56)
        oczy(p, n)
        m.naklej("Mina_" + n, p, -5.9, na="Glowa", odsun=.12)
    return m


def korona9(m, st):
    """korona unosi się nad głową: pierścień z dziewięcioma zębami"""
    N, R = 18, 4.6
    pk = lambda r, i, h: np.array([r * math.sin(math.tau * i / N), 63.4 + h, -r * math.cos(math.tau * i / N)])
    for i in range(N):
        j = i + 1
        sr = np.array([math.sin(math.tau * (i + .5) / N), 0, -math.cos(math.tau * (i + .5) / N)])
        for r, zn, b in ((R, 1, ZLOTO), (R - .6, -1, ZLOTO_C)):
            m.sciana("Korona", [pk(r, i, -1.0), pk(r, j, -1.0), pk(r * 1.05, j, .9), pk(r * 1.05, i, .9)], b, n=zn * sr)
            g, d = (i, j) if i % 2 == 0 else (j, i)
            m.sciana("Korona", [pk(r * 1.05, i, .9), pk(r * 1.05, j, .9), pk(r * 1.13, g, 3.4 if g % 6 else 4.6)], ZLOTO_J if zn > 0 else b, n=zn * sr)
        m.sciana("Korona", [pk(R, i, -1.0), pk(R, j, -1.0), pk(R - .6, j, -1.0), pk(R - .6, i, -1.0)], ZLOTO_C, n=(0, -1, 0))


def kurtka(m):
    """biała kurtka kapitana na ramionach: plecy, dwie poły, stojący kołnierz, puste rękawy, złote lamówki"""
    P = [(28.0, 8.4, 5.6, 2.6, 0, 1.4), (32.0, 8.5, 5.4, 2.5, 0, 1.2), (37.0, 8.6, 5.0, 2.4, 0, .8), (40.4, 7.6, 4.4, 2.2, 0, .6), (42.0, 4.6, 3.6, 1.7, 0, .6)]
    lam = lambda x, y, z: ZLOTO if z < -2.4 and abs(x) < 6.2 else KURT
    otw = lambda y: 1.0 if y < 38 else .85
    for a, c in ((-5.0, -1.0), (1.0, 5.0)):
        plaszcz(m, "Kurtka", KURT, P, [32.0, 37.0, 40.4, 42.0], .1, lambda y, a=a: a, lambda y, c=c: c, spod=PODSZ)
        plaszcz(m, "KurtkaD", lambda x, y, z: ZLOTO if y < 29.0 else KURT, P, [28.0, 29.0, 32.2], .1, lambda y, a=a: a, lambda y, c=c: c, spod=PODSZ)
    KOL = [(41.4, 3.6, 3.4, 1.5, 0, .5), (45.2, 5.2, 4.6, 2.0, 0, .9)]
    for a, c in ((-5.0, -1.2), (1.2, 5.0)):
        plaszcz(m, "Kurtka", lambda x, y, z: ZLOTO if y > 44.3 else KURT, KOL, [41.4, 44.3, 45.2], .1, lambda y, a=a: a, lambda y, c=c: c, spod=PODSZ)
    for k, s in (("KurtkaL", -1), ("KurtkaP", 1)):
        m.sciete(k, lambda x, y, z: ZLOTO if y < 27.4 else KURT, [(25.4, 1.7, 2.1, .8, s * 10.4, 1.2), (27.4, 1.8, 2.2, .9, s * 10.3, 1.2), (36.0, 1.9, 2.4, .9, s * 9.8, 1.0), (40.0, 1.5, 2.0, .8, s * 8.8, .8)])


def cyfra9(m):
    """złota dziewiątka na piersi i wielka na plecach kurtki"""
    WZ = ("XXXXX", "XX.XX", "XX.XX", "XXXXX", "...XX", "...XX", "XXXXX")
    for k, bryla, x0, y0, q, tyl in (("Klatka", KLATKA, 0, 37.8, .86, False),):
        for j, w in enumerate(WZ):
            for i, c in enumerate(w):
                if c == "X":
                    x, y = (i - 2) * q, y0 - j * q
                    z = m.przod(bryla, x, y) - .12
                    m.wielokat(k, [(-(x - q / 2), y - q / 2, z), (-(x + q / 2), y - q / 2, z), (-(x + q / 2), y + q / 2, z), (-(x - q / 2), y + q / 2, z)], ZLOTO, (0, 0, -1))


if __name__ == "__main__":
    zapisz3(dziewiatka(), "dziewiatka")
