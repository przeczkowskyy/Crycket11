# -*- coding: utf-8 -*-
"""THE PUDDLES, mali i duzi: kal_mamut, kal_trzyglowy, kal_osmiornica oraz kal_mamut_d, kal_trzyglowy_d, kal_osmiornica_d (dłuższe nogi, mniejsza głowa, dorosłe szczegóły; wielkość dokłada biblioteka).
Granatowe koszulki jak u kociaków. Mamut i szczeniak mają szkielet dziewiątki (Tulow, Klatka, Glowa, Szczeka, RekaL1, RekaL2, DlonL, NogaL1, NogaL2, StopaL …), więc chodzą i gestykulują jak ona.
mamut: Traba1 … Traba4 (ogniwa trąby, + unosi), UszL, UszP, Ogon.
trzyglowy: głowy Glowa (środek), GlowaL, GlowaP, szczęki Szczeka, SzczekaL, SzczekaP, uszy UszL, UszP (środek), UszLL, UszLP, UszPL, UszPP; miny Mina_*, MinaL_*, MinaP_* (każda głowa osobno).
osmiornica: Macka1a, Macka1b, But1 … Macka8a, Macka8b, But8; numer 1 to przednia prawa (+X), dalej przez prawy bok do tyłu i lewą stroną do przodu (8).
Miny: zwykla, usmiech, szok, zamkniete, zaciecie, smutna, placz (wodospady), lzy (szklą się), w_gore, w_dol, w_lewo, w_prawo."""
import sys
from pomoc6 import *  # noqa: F401,F403

K = .1
TLO, BOK, LAM = GRANAT["tlo"], GRANAT["bok"], GRANAT["lam"]
ROZ = "F7A8C0"
KALOSZE = [("2FA88F", "1F6F66", "7FE0C4", None), ("F4C430", "B98A1C", "FFE58A", None), ("5B7BE8", "3A4FA8", "A9BCFF", "FFFFFF"), ("9A5BD0", "64369A", "D3A8F5", None),
           ("7DBB3C", "4F7F25", "C6E88A", "4F7F25"), ("F08F3C", "A85A1E", "FFC48A", None), ("3E4660", "252B40", "8A94B8", "F4C430"), ("F3A6C8", "B56A8E", "FFD9E8", "FFFFFF")]  # jak A.KALOSZE6


def st(x, y, z):
    return (x * K, y * K, z * K)


def mamut(duzy=False):
    F, F2, KREM, PAZ = "B08A72", "8E6A56", "E9CDB2", "F6E8CF"
    m = Aktor(K, wierzch=-.5, spod=.8, bok=.12)
    m.kosc("Tulow", "", st(0, 6.6, 0)).kosc("Klatka", "Tulow", st(0, 10.0, 0)).kosc("Glowa", "Klatka", st(0, 18.0, -.5)).kosc("Szczeka", "Glowa", st(0, 20.6, -5.4))
    m.pary(("Reka#1", "Klatka", st(6.4, 15.8, 0)), ("Reka#2", "Reka#1", st(8.6, 11.4, 0)), ("Dlon#", "Reka#2", st(9.0, 7.6, 0)))
    m.pary(("Noga#1", "Tulow", st(3.6, 6.4, 0)), ("Noga#2", "Noga#1", st(3.8, 3.6, 0)), ("Stopa#", "Noga#2", st(3.9, 1.3, 0)))
    m.pary(("Usz#", "Glowa", st(8.4, 26.4, .6)))
    m.kosc("Traba1", "Glowa", st(0, 23.8, -8.2)).kosc("Traba2", "Traba1", st(0, 20.4, -10.9)).kosc("Traba3", "Traba2", st(0, 16.8, -11.9)).kosc("Traba4", "Traba3", st(0, 13.6, -12.0))
    m.kosc("Ogon", "Tulow", st(0, 9.0, 6.4))
    # brzuch wystaje spod koszulki, kudły na dole
    m.sciete("Tulow", F, [(4.4, 4.8, 4.4, 2.0), (6.2, 7.2, 6.4, 2.9), (9.2, 7.9, 7.0, 3.1), (10.8, 7.4, 6.5, 3.0)])
    for x, z, d in ((-5.6, -4.6, 3.4), (-2.0, -6.2, 2.8), (2.0, -6.2, 3.4), (5.6, -4.6, 2.8), (-6.8, 0, 3.0), (6.8, 0, 3.0), (-4.6, 5.2, 3.2), (0, 6.0, 3.4), (4.6, 5.2, 2.8)):
        kolec(m, "Tulow", F2, (x, 7.6, z), (x * 1.12, 7.6 - d, z * 1.12), (1.7, 1.2), gora=(1, 0, 0) if abs(x) < 4.7 else (0, 0, 1))
    KL = [(9.2, 8.2, 7.3, 3.2), (12.2, 8.1, 7.1, 3.2), (15.6, 6.9, 6.0, 2.8), (17.8, 4.9, 4.5, 2.1), (19.2, 3.4, 3.4, 1.5)]
    m.sciete("Klatka", lambda x, y, z: LAM if y < 10.0 or y > 18.4 else TLO, KL)
    cyfra_na(m, "Klatka", KL, "1", 0, 13.4, .8, "FFFFFF", tyl=True)
    m.sciete("RekaL1", lambda x, y, z: LAM if y < 11.8 else TLO, [(10.8, 2.4, 2.6, 1.1, -8.7, 0), (13.4, 2.6, 2.8, 1.2, -8.2, 0), (16.0, 2.1, 2.3, 1.0, -7.1, 0), (17.2, 1.1, 1.2, .5, -6.0, 0)])
    m.sciete("RekaL2", F, [(6.8, 2.1, 2.3, 1.0, -9.0, 0), (9.2, 2.3, 2.5, 1.1, -8.9, 0), (11.6, 1.9, 2.1, .9, -8.6, 0)])
    kolec(m, "RekaL2", F2, (-10.6, 9.6, .8), (-12.4, 7.2, 1.8), (1.1, 1.3), gora=(0, 0, -1))
    m.sciete("DlonL", F2, [(4.6, 1.5, 1.7, .8, -9.1, 0), (5.7, 2.4, 2.5, 1.1, -9.1, 0), (7.8, 2.3, 2.4, 1.1, -9.0, 0)])
    m.sciete("NogaL1", F, [(3.0, 2.9, 3.1, 1.3, -3.8, 0), (5.4, 3.2, 3.4, 1.5, -3.7, 0), (7.2, 2.5, 2.9, 1.2, -3.5, 0)])
    m.sciete("NogaL2", F, [(1.0, 2.8, 3.0, 1.3, -3.9, 0), (3.9, 2.8, 3.0, 1.3, -3.8, 0)])
    m.sciete("StopaL", F2, [(0, 3.1, 3.7, 1.5, -3.9, -.5), (1.5, 2.95, 3.3, 1.4, -3.9, -.2)])
    for x in (-5.7, -3.9, -2.1):
        m.klocek("StopaL", PAZ, x - .6, x + .6, 0, 1.0, -4.5, -3.6)
        m.klocek("DlonL", PAZ, x - 5.2 + x * -.25 - 1.0 - .4, x - 5.2 + x * -.25 - 1.0 + .4, 4.7, 5.6, -2.6, -1.9)
    # głowa z grzywką
    LEB = [(18.0, 5.6, 5.0, 2.3, 0, -.6), (20.4, 8.4, 7.0, 3.2, 0, -.9), (25.0, 9.2, 7.6, 3.5, 0, -1.0), (29.6, 8.2, 6.9, 3.2, 0, -.7), (32.6, 5.4, 4.9, 2.3, 0, -.2), (33.6, 3.0, 2.9, 1.3)]
    m.sciete("Glowa", F, LEB)
    for i, x in enumerate((-6.4, -3.9, -1.3, 1.3, 3.9, 6.4)):
        kolec(m, "Glowa", F2 if i % 2 else F, (x * .72, 32.2, -4.6), (x * 1.12, 27.9 if i % 2 else 28.8, -9.6 + abs(x) * .22), (1.7, 1.3), gora=(1, 0, 0), srodek=.85)
    for x, x1, y1 in ((0, 1.4, 38.4), (-2.0, -3.6, 37.0), (2.2, 4.6, 36.8)):
        kolec(m, "Glowa", "FFFFFF" if duzy else F2, (x, 32.8, -.4), (x1, y1, -2.0), (1.6, 1.4))
    for s in (-1, 1):
        for y, d in ((22.4, 4.2), (20.0, 3.6)):
            kolec(m, "Glowa", F2, (s * 7.8, y, .4), (s * (9.6 + d * .2), y - d, 1.2), (1.5, 1.7), gora=(0, 0, -1))
    if duzy:  # czapa śniegu i broda: dorosły
        for x, y, z, r in ((0, 33.6, -.6, 3.4), (-3.4, 32.6, -1.8, 2.5), (3.4, 32.6, -1.8, 2.5), (0, 32.6, -4.2, 2.3), (-2.4, 32.4, 2.6, 2.6), (2.4, 32.4, 2.6, 2.6)):
            kulka(m, "Glowa", "FFFFFF", (x, y, z), r, boki=8, pas=4)
        for x in (-2.8, 0, 2.8):
            kolec(m, "Szczeka", F2, (x, 18.8, -5.2), (x * 1.1, 13.8 - 1.2 * (x == 0), -6.4), (1.5, 1.4), gora=(1, 0, 0))
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 20.2 else F2, [(18.2, 2.2, 1.6, .8, 0, -5.4), (19.4, 3.0, 2.3, 1.1, 0, -5.8), (20.4, 3.1, 2.4, 1.1, 0, -5.9)])
    m.rura("Szczeka", JEZYK, [(0, 20.5, -4.4), (0, 20.8, -6.4), (0, 20.5, -7.8)], [(.3, 1.4), (.4, 1.6), (.1, .8)], ksztalt=KS, gora=(0, 1, 0))
    # uszy: wielkie klapy
    m.sciete("UszL", F, [(17.6, 1.6, .5, .3, -11.4, 1.6), (20.2, 3.8, .75, .4, -12.2, 1.5), (25.4, 4.4, .85, .4, -12.0, 1.2), (28.8, 2.9, .7, .35, -10.6, .8), (29.8, 1.6, .5, .3, -10.0, .8)])
    u = Plotno(.25, 6, 18, 16, 32)
    u.maluj(KREM, u.el(12.2, 23.4, 2.9, 4.4, 2.4))
    m.naklej("UszL", u, 0, na="UszL", odsun=.14)
    m.odbij("RekaL1", "RekaL2", "DlonL", "NogaL1", "NogaL2", "StopaL", "UszL")
    # trąba z czterech ogniw
    c = lambda i, j: F if i % 2 == 0 else "A27C66"
    m.rura("Traba1", c, [(0, 24.6, -7.2), (0, 22.6, -9.6), (0, 20.0, -11.0)], [(2.7, 2.9), (2.6, 2.7), (2.3, 2.4)], ksztalt=KS, gora=(0, 0, -1))
    m.rura("Traba2", c, [(0, 20.8, -10.7), (0, 18.8, -11.6), (0, 16.4, -12.0)], [(2.35, 2.4), (2.25, 2.3), (2.0, 2.05)], ksztalt=KS, gora=(0, 0, -1))
    m.rura("Traba3", c, [(0, 17.2, -11.9), (0, 15.2, -12.1), (0, 13.2, -12.0)], [(2.0, 2.05), (1.95, 2.0), (1.7, 1.75)], ksztalt=KS, gora=(0, 0, -1))
    m.rura("Traba4", lambda i, j: (F, "A27C66", F2)[min(i, 2)], [(0, 14.0, -12.0), (0, 12.2, -12.2), (0, 10.8, -13.2), (0, 10.9, -14.8)], [(1.7, 1.75), (1.6, 1.65), (1.5, 1.55), (1.35, 1.4)], ksztalt=KS, gora=(0, 0, -1))
    # ciosy: u małego dwa mleczne kikuty, u dużego wielkie łuki
    for s in (-1, 1):
        if duzy:
            m.rura("Glowa", lambda i, j: KREM if i < 1 else PAZ, [(s * 4.0, 21.6, -6.8), (s * 5.6, 18.6, -9.6), (s * 7.4, 16.4, -13.4), (s * 7.8, 17.6, -17.4), (s * 6.4, 21.0, -19.6), (s * 4.6, 24.0, -19.8)], [(1.7, 1.7), (1.7, 1.7), (1.55, 1.55), (1.3, 1.3), (.95, .95), (.1, .1)], ksztalt=KS, gora=(0, 1, 0))
        else:
            m.rura("Glowa", PAZ, [(s * 4.0, 21.4, -6.8), (s * 4.7, 19.9, -8.7), (s * 5.0, 20.1, -10.3 if s < 0 else -9.3)], [(.95, .95), (.9, .9), (.25, .25)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Ogon", lambda i, j: (F, F, F2)[i], [(0, 9.4, 6.0), (0, 8.4, 8.4), (0, 6.0, 9.6), (0, 3.4, 10.0)], [(.9, .9), (.7, .7), (1.3, 1.3), (.1, .1)], ksztalt=KS, gora=(1, 0, 0))
    for n in MINY_D:
        m.kosc("Mina_" + n, "Glowa", st(0, 25.2, -8.6), stale=True)
        buzka(m, "Mina_" + n, n, "Glowa", 5.0, 25.4, 1.65, 2.05, ("5A3A22", "C98A4A"), "6E4E3E", F2, dol=19.4, rumien=(6.9, 22.4, 1.3, .8, "E8A08C"))
    if duzy:
        dorosly(m, ("NogaL1", "NogaP1"), .64, .75, ("Glowa",), .80)
    return m


def glowa_psa(m, k, X, Y, Z, s, F, F2, z):
    """jedna z trzech głów: k = "" (środek), "L", "P"; X, Y, Z: przesunięcie podstawy szyi, s: skala; z: cechy"""
    q = lambda L: [(Y + (y - 15.6) * s, a * s, b * s, c * s, X + x * s, Z + zz * s) for y, a, b, c, x, zz in L]
    P = lambda x, y, zz: (X + x * s, Y + (y - 15.6) * s, Z + zz * s)
    G, SZ = "Glowa" + k, "Szczeka" + k
    m.kosc(SZ, G, st(*P(0, 18.0, -4.4))).kosc("Usz%sL" % k, G, st(*P(-3.6, 25.4, 0))).kosc("Usz%sP" % k, G, st(*P(3.6, 25.4, 0)))
    LEB = q([(15.4, 2.8, 2.7, 1.2, 0, -.4), (17.2, 4.9, 4.2, 1.9, 0, -.4), (20.0, 5.9, 4.9, 2.3, 0, -.3), (23.4, 5.7, 4.7, 2.2, 0, -.2), (25.6, 4.4, 3.8, 1.8, 0, 0), (26.6, 2.4, 2.4, 1.1, 0, 0)])
    m.sciete(G, F, LEB)
    if z.get("lata"):  # ciemna łata wokół jednego oka
        p = Plotno(.16, -X - 7, -X + 7, Y - 2, Y + 14)
        p.maluj(F2, p.el(-X + z["lata"] * 2.7 * s, Y + 6.2 * s, 2.7 * s, 3.1 * s, 2.3))
        m.warstwa(G + "@lata"); m.naklej(G + "@lata", p, 0, na=G, odsun=.08)
    m.warstwa(G + "@pysk")
    m.sciete(G + "@pysk", "FFF4EA", q([(16.4, 1.8, 1.4, .7, 0, -5.0), (17.6, 2.7, 2.2, 1.0, 0, -5.4), (19.0, 2.4, 2.0, .9, 0, -5.2), (20.2, 1.2, 1.0, .5, 0, -4.6)]))
    m.sciete(G, OKO, q([(18.7, .6, .5, .2, 0, -7.4), (19.4, 1.15, .8, .4, 0, -7.3), (20.1, .8, .6, .3, 0, -7.0)]))
    m.sciete(SZ, lambda x, y, zz: USTA if y > Y + (17.55 - 15.6) * s else "EADCE4", q([(15.8, 1.1, 1.1, .5, 0, -5.0), (16.6, 1.8, 1.7, .8, 0, -5.4), (17.7, 2.1, 1.9, .9, 0, -5.5)]))
    m.rura(SZ, JEZYK, [P(0, 17.8, -4.6), P(0, 18.0, -6.0), P(0, 17.8, -7.1)], [(.25 * s, 1.0 * s), (.35 * s, 1.15 * s), (.1, .6 * s)], ksztalt=KS, gora=(0, 1, 0))
    for zn, n in ((-1, "L"), (1, "P")):
        kk = "Usz%s%s" % (k, n)
        if z["uszy"][(zn + 1) // 2] == "stoi":
            m.sciete(kk, F2, [(Y + (y - 15.6) * s, a * s, b * s, c * s, X + (zn * 3.5 + zn * x) * s, Z + zz * s) for y, a, b, c, x, zz in ((24.6, 1.9, 1.2, .7, 0, 0), (27.4, 1.8, 1.1, .6, .4, 0), (30.4, .9, .7, .35, .9, 0), (31.8, .15, .15, .05, 1.1, 0))])
            m.wielokat(kk, [P(zn * 3.6 - 1.05, 26.0, -1.18), P(zn * 3.6 + 1.05, 26.0, -1.18), P(zn * 4.3, 30.2, -.72)], "FFB45A", (0, .1, -1))
        else:  # klapnięte
            m.rura(kk, F2, [P(zn * 3.4, 25.6, 0), P(zn * 5.8, 25.6, -.2), P(zn * 7.0, 23.0, -.5), P(zn * 6.9, 19.8, -.7), P(zn * 6.7, 18.6, -.7)], [(.7 * s, 1.5 * s), (.8 * s, 1.7 * s), (.8 * s, 2.0 * s), (.75 * s, 1.9 * s), (.3 * s, .8 * s)], ksztalt=KS, gora=(0, 1, 0))
    if z.get("czub"):
        for x, x1, y1 in ((0, .6, 30.0), (-1.2, -2.0, 29.0), (1.2, 2.4, 28.8)):
            kolec(m, G, F2, P(x, 26.0, -.6), P(x1, y1, -2.0), (.9 * s, .8 * s))
    if z.get("plaster"):
        for a in (30, -30):
            m.kloc(G, "FFE9C8", P(-1.6, 24.1, -4.72), (3.0 * s, .9 * s, .35), (26, 0, a))
    for n in MINY_D:
        ko = "Mina%s_%s" % (k, n)
        m.kosc(ko, G, st(*P(0, 21.2, -5.0)), stale=True)
        buzka(m, ko, n, G, 2.75 * s, Y + (21.7 - 15.6) * s, 1.4 * s, 1.75 * s, ("4A2E1C", "D08A3C"), F2 if not z.get("lata") else "4A4360", F, x0=X, px=.14, dol=Y + (16.4 - 15.6) * s, pysk=G + "@pysk", usta=(Y + (17.35 - 15.6) * s, 1.75 * s), rumien=(4.3 * s, Y + (19.2 - 15.6) * s, .9 * s, .6 * s, ROZ), gr=.42, wys=2.6)


def trzyglowy(duzy=False):
    F, F2 = "8D83AC", "655C82"
    m = Aktor(K, wierzch=-.45, spod=.75, bok=.12)
    KL = cialko(m, st, TLO, LAM, "FFF4EA", "FFF4EA", F)
    m.kosc("GlowaL", "Klatka", st(-2.4, 14.4, -.2)).kosc("GlowaP", "Klatka", st(2.4, 14.4, -.2)).kosc("Ogon", "Tulow", st(0, 8.8, 3.0))
    BARKI = [(12.0, 3.9, 3.2, 1.4), (13.8, 5.0, 3.3, 1.5), (15.4, 4.2, 2.9, 1.3), (16.2, 3.0, 2.4, 1.1)]  # szersze barki pod trzy szyje
    m.sciete("Klatka", TLO, BARKI)
    for s, k in ((-1, "GlowaL"), (1, "GlowaP")):
        m.rura(k, F, [(s * 1.8, 13.8, -.2), (s * 5.4, 15.4, -.6), (s * 8.2, 17.6, -1.0)], [(1.7, 1.7), (1.7, 1.7), (1.8, 1.8)], ksztalt=KS, gora=(0, 0, -1))
        m.rura(k, "FFC636", [(s * 4.5, 14.9, -.5), (s * 5.7, 15.6, -.65)], [(2.05, 2.05), (2.05, 2.05)], ksztalt=KS, gora=(0, 0, -1))
    glowa_psa(m, "", 0, 16.6, 0, 1.0, F, F2, dict(uszy=("stoi", "stoi"), plaster=True))
    m.rura("Glowa", "FFC636", [(0, 15.9, 0), (0, 16.9, 0)], [(2.9, 3.0), (3.2, 3.3)], ksztalt=KS, gora=(0, 0, -1))
    glowa_psa(m, "L", -9.4, 15.6, -1.2, .84, F, F2, dict(uszy=("klapa", "stoi"), lata=1))
    glowa_psa(m, "P", 9.4, 15.6, -1.2, .84, F, F2, dict(uszy=("stoi", "klapa"), czub=True))
    m.rura("Ogon", lambda i, j: (F, F, F2)[i], [(0, 8.6, 2.8), (0, 9.6, 5.0), (0, 12.2, 6.6), (0, 15.4, 6.6)], [(.9, .9), (1.0, 1.0), (.9, .9), (.1, .1)], ksztalt=KS, gora=(1, 0, 0))
    cyfra_na(m, "Klatka", KL, ("trzy",), 0, 11.5, .5, "FFFFFF", wierzchnie=(BARKI,)), cyfra_na(m, "Klatka", KL, ("trzy",), 0, 11.38, .62, "FFFFFF", tyl=True, wierzchnie=(BARKI,))  # dół barków (12.0) wypada równo między rzędami cyfry
    if duzy:
        dorosly(m, ("NogaL1", "NogaP1"), .78, .55, ("Glowa", "GlowaL", "GlowaP"), .86)
    return m


def osmiornica(duzy=False):
    F, F2, SSAWKA = "B07CF2", "8A56D8", "FFA6CC"
    m = Aktor(K, wierzch=-.45, spod=.75, bok=.12)
    m.kosc("Tulow", "", st(0, 6.4, 0)).kosc("Klatka", "Tulow", st(0, 7.0, 0)).kosc("Glowa", "Klatka", st(0, 10.0, 0)).kosc("Szczeka", "Glowa", st(0, 12.0, -6.2))
    KL = [(4.6, 4.4, 4.2, 2.0), (5.8, 5.6, 5.3, 2.5), (8.6, 5.4, 5.1, 2.4), (10.6, 4.4, 4.2, 2.0)]
    m.sciete("Klatka", lambda x, y, z: LAM if y < 5.6 or y > 10.0 else TLO, KL)
    cyfra_na(m, "Klatka", KL, "8", 0, 7.9, .44, "FFFFFF"), cyfra_na(m, "Klatka", KL, "8", 0, 7.9, .44, "FFFFFF", tyl=True)
    LEB = [(9.8, 4.4, 4.2, 2.0, 0, 0), (11.2, 6.7, 6.3, 3.0, 0, -.1), (14.4, 7.8, 7.2, 3.5, 0, -.2), (19.2, 7.8, 7.2, 3.5, 0, 0), (23.2, 6.4, 6.0, 2.9, 0, .4), (25.8, 3.8, 3.6, 1.7, 0, .8)]
    m.sciete("Glowa", lambda x, y, z: F2 if (x * 1.1 - 3.0) ** 2 + (y - 22.4) ** 2 < 2.6 or (x * 1.1 + 4.6) ** 2 + (y - 20.4) ** 2 < 1.2 or (x * 1.1 + 2.6) ** 2 + (y - 23.6) ** 2 < 1.0 else F, LEB)
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 11.95 else F2, [(10.8, .7, .5, .25, 0, -6.6), (11.4, 1.2, .8, .4, 0, -6.8), (12.05, 1.3, .8, .4, 0, -6.8)])
    for i in range(1, 9):
        a = math.radians(22.5 + 45 * (i - 1))
        dx, dz = math.sin(a), -math.cos(a)
        r = lambda q, y: (dx * q, y, dz * q)
        A_, B_, C_ = "Macka%da" % i, "Macka%db" % i, "But%d" % i
        m.kosc(A_, "Tulow", st(*r(3.4, 6.0))).kosc(B_, A_, st(*r(7.4, 4.8))).kosc(C_, B_, st(*r(8.8, 2.2)))
        boki = lambda i_, j: SSAWKA if j in (3, 4) else F  # spód różowy
        m.rura(A_, lambda i_, j: F2 if j in (3,) else F, [r(3.0, 6.2), r(5.4, 6.4), r(7.6, 4.7)], [(1.55, 1.75), (1.45, 1.6), (1.3, 1.35)], ksztalt=KS, gora=(0, 1, 0))
        m.rura(B_, lambda i_, j: F, [r(7.1, 5.3), r(8.4, 3.6), r(8.8, 1.9)], [(1.3, 1.35), (1.2, 1.25), (1.0, 1.05)], ksztalt=KS, gora=(dx, 0, dz))
        m.rura(B_, SSAWKA, [r(8.75, 2.2), r(9.2, .75), r(10.6, .6), r(11.2, .8)], [(1.0, 1.05), (.7, .9), (.55, .75), (.1, .15)], ksztalt=KS, gora=(dx, .2, dz))
        b, pod, brz, wz = KALOSZE[i - 1]
        q = C_ + "@but"
        m.warstwa(q)
        kb = (lambda x, y, z, b=b, wz=wz, brz=brz, i=i: brz if y > 4.3 else wz if wz and (i in (5, 8) and (1.6 < y < 2.2 or 3.0 < y < 3.6) or i in (3, 7) and (int(math.floor(x * 1.4)) + int(math.floor(y * 1.4)) + int(math.floor(z * 1.4))) % 3 == 0 and y > 1.2) else b)
        m.sciete(q, pod, [(0, 1.75, 2.75, .8, 0, -.9), (.5, 1.75, 2.75, .8, 0, -.9)])
        m.sciete(q, b, [(.5, 1.6, 2.55, .8, 0, -.85), (1.5, 1.5, 2.2, .75, 0, -.6), (2.2, 1.3, 1.5, .6, 0, -.1)])
        m.sciete(q, kb, [(1.4, 1.35, 1.4, .6, 0, .15), (3.6, 1.5, 1.55, .65, 0, .15), (4.3, 1.55, 1.6, .7, 0, .15), (4.9, 1.65, 1.7, .7, 0, .15)], px=.35)
        m.obroc(q, (0, -math.degrees(a), 0), (0, 0, 0))
        m.obr[q].append((np.eye(3), np.zeros(3)))
        # obrócony but trzeba jeszcze odstawić na miejsce
        splaszcz_warstwe(m, q, r(8.8, 0))
    for n in MINY_D:
        m.kosc("Mina_" + n, "Glowa", st(0, 15.4, -7.2), stale=True)
        buzka(m, "Mina_" + n, n, "Glowa", 3.6, 15.6, 1.9, 2.3, ("3A2A86", "8C7CFF"), F2, F2, dol=11.2, usta=(12.6, 1.5), rumien=(5.7, 12.9, 1.2, .75, "FF8FC0"))
    if duzy:
        dorosly(m, (), 1, .1, ("Glowa",), .86)
    return m


def splaszcz_warstwe(m, k, o):
    """jedna warstwa: obroty policzone, przesunięta o o (kostki)"""
    m.pam.pop(k, None)
    kr = m.w[k][1]
    m.wiel[k] = [([tuple(np.asarray(q) / kr + np.asarray(o, float)) for q in r], tuple(d), b) for r, d, b in m.scianki(k)]
    m.pola[k], m.sciany[k] = {}, {}
    m.obr.pop(k, None)
    m.pam.pop(k, None)


KTO = dict(mamut=mamut, trzyglowy=trzyglowy, osmiornica=osmiornica)
if __name__ == "__main__":
    rekwizyty.NUMER["trzy"] = "XXXXXX XXXXXX ....XX ....XX ..XXXX ..XXXX ....XX ....XX XXXXXX XXXXXX"
    rekwizyty.NUMER.setdefault("8", "XXXXXX XXXXXX XX..XX XX..XX XXXXXX XX..XX XX..XX XXXXXX XXXXXX")
    kto = [a for a in sys.argv[1:] if a in KTO] or list(KTO)
    for n in kto:
        zapisz6(KTO[n](), "kal_" + n, wys=2.8, kod="kaluze")
        zapisz6(KTO[n](True), "kal_" + n + "_d", wys=3.2, kod="kaluze")
