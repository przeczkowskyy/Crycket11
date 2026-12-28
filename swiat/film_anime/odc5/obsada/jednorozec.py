# -*- coding: utf-8 -*-
"""kos_jednorozec: Star Unicorn z gry (`jednorozec`: mleczna sierść, fioletowa grzywa i ogon ze złotymi gwiazdami, stopniowany złoty róg, fioletowe kopyta). Do czubka rogu 9,9 studa, pod brzuchem 2,5 studa.
python -B swiat/film_anime/odc5/obsada/jednorozec.py → kos_jednorozec.luau

KOŚCI: Tulow (staw w biodrach), Szyja, Glowa, Szczeka, UchoL, UchoP, Rog, DiodaRog (ten sam róg świecący), Grzywka, Grzywa1, Grzywa2, NogaL1, NogaL2, StopaL (przód) i P, TylL1, TylL2, StopaTL (tył) i P, Ogon1, Ogon2, Ogon3, Mina_*."""
from pomoc5 import *  # noqa: F401,F403

K = .156
SIERSC, SIERSC_C, SIERSC_J, KOPYTO, KOPYTO_C = "FFE6EC", "EBC4DC", "FFF6F8", "8456CC", "6A3CB0"
GRZ, GRZ_C, LOK, LOK_J = "7A48DC", "5C30B4", "A468E0", "D48CF4"
ZL, ZL_C, ZL_J, ROZ, UCHO = "FFC828", "F0A020", "FFF4B8", "FF9CBC", "FF94B4"
OKO, TECZA, TECZA_J, NOS, USTA, JEZYK = "241444", "E44CB4", "FF9CDC", "8A3C5C", "5E1236", "FF7F9C"
MINY = ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "zamkniete", "pol", "usmiech", "szok", "zaciecie")
OX, OY = 5.3, 45.4
GLOWA = [(36.4, 5.6, 5.4, 2.3, 0, -12.6), (38.6, 8.0, 7.4, 3.2, 0, -12.6), (44.5, 9.2, 8.3, 3.6, 0, -12.2), (50.0, 8.8, 7.9, 3.5, 0, -12.0), (52.8, 7.0, 6.4, 2.8, 0, -11.6), (53.6, 5.0, 4.6, 2.0, 0, -11.4)]
PYSK = [(35.0, 4.0, 4.0, 1.7, 0, -20.0), (36.6, 5.6, 5.6, 2.3, 0, -19.8), (40.0, 5.8, 5.6, 2.3, 0, -19.0), (42.0, 4.4, 4.2, 1.8, 0, -18.0)]


def gwiazda(m, k, s, r, ku):
    """złota gwiazdka na boku (ku = ±1: strona X)"""
    gwiazda4(m, k, s, r * 1.2, (ku, 0, 0), barwy=(ZL, ZL_C))


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -9.4, 9.4, 39, 52)
    for s in (-1, 1):
        x, y = s * OX, OY
        if n == "zamkniete":
            rzesa(p, p.luk(x, y + .8, 2.3, 1.9, 198, 342), .95, OKO)
            for q in (0, 1):
                p.maluj(OKO, p.lin([(x + s * (1.9 + .4 * q), y + .1 - .5 * q), (x + s * (3.1 + .3 * q), y + .7 - .9 * q)], [.6, .25]))
            continue
        if n == "usmiech":
            rzesa(p, p.luk(x, y - 1.2, 2.3, 2.3, 12, 168), 1.0, OKO)
            continue
        if n == "szok":
            p.maluj(OKO, p.el(x, y, 2.8, 3.3, 2.4)).maluj(BIALY, p.el(x, y, 2.3, 2.8, 2.4)).maluj(TECZA, p.el(x, y, 1.0, 1.25)).maluj(OKO, p.el(x, y, .5, .7))
            continue
        dx, dy = dict(w_gore=(0, .7), w_dol=(0, -.8), w_lewo=(.7, 0), w_prawo=(-.7, 0)).get(n, (0, 0))
        w = p.el(x + dx, y + dy, 2.35, 2.95, 2.6)
        p.maluj(OKO, w).maluj(TECZA, w & p.pas(y1=y + dy - .9) & p.el(x + dx, y + dy - .7, 1.85, 2.0)).maluj(TECZA_J, w & p.el(x + dx, y + dy - 2.0, 1.2, .7))
        gx, gy = x + dx - .7, y + dy + .95  # blik w kształcie gwiazdy
        gw = [(gx + r * math.cos(math.radians(90 + 36 * i)), gy + r * math.sin(math.radians(90 + 36 * i))) for i, r in enumerate((1.5, .68) * 5)]  # pięć ramion: cztery wyglądały jak krzyżyk
        p.maluj(BIALY, p.wiel(gw) | p.el(x + dx + 1.0, y + dy - 1.0, .35, .4))
        if n != "pol":
            p.maluj(OKO, p.lin([(x + dx + s * 1.8, y + dy + 1.8), (x + dx + s * 3.4, y + dy + 2.7)], [.8, .3]) | p.lin([(x + dx + s * 2.1, y + dy + .8), (x + dx + s * 3.5, y + dy + 1.4)], [.65, .25]))
        if n in ("pol", "zaciecie"):
            pch = 1.2 if n == "zaciecie" else 0
            y0 = y + (.2 if n == "pol" else 1.3)
            p.usun(w & p.wiel([(x - s * 3.4, y0 - pch), (x + s * 3.4, y0 + pch * .4), (x + s * 3.4, y + 4), (x - s * 3.4, y + 4)])).maluj(OKO, p.lin([(x - s * 2.5, y0 - pch), (x + s * 2.7, y0 + pch * .4)], .75))
    for s in (-1, 1):
        p.maluj(ROZ, p.el(s * 7.4, 41.4, 1.35, .8))
    m.naklej(k, p, 0, na="Glowa", odsun=.13)


def jednorozec():
    m = Aktor(K, wierzch=-.5, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 22.4, 10)).kosc("Szyja", "Tulow", st(0, 26, -5.5)).kosc("Glowa", "Szyja", st(0, 40, -8.6)).kosc("Szczeka", "Glowa", st(0, 36.6, -16.4))
    m.kosc("Rog", "Glowa", st(0, 52.6, -14.6)).kosc("DiodaRog", "Glowa", st(0, 52.6, -14.6)).kosc("Grzywka", "Glowa", st(0, 53.0, -13)).kosc("Grzywa1", "Glowa", st(0, 50, -4)).kosc("Grzywa2", "Szyja", st(0, 36, 0))
    m.kosc("Ogon1", "Tulow", st(0, 26.4, 14.6)).kosc("Ogon2", "Ogon1", st(0, 24.6, 22)).kosc("Ogon3", "Ogon2", st(0, 14.6, 25.6))
    m.pary(("Ucho#", "Glowa", st(6.6, 51.8, -10.6)), ("Noga#1", "Tulow", st(5.4, 24, -5.4)), ("Noga#2", "Noga#1", st(5.6, 13.6, -4.4)), ("Stopa#", "Noga#2", st(5.6, 3.4, -5.6)),
           ("Tyl#1", "Tulow", st(5.4, 24, 11)), ("Tyl#2", "Tyl#1", st(5.8, 13.4, 9.4)), ("StopaT#", "Tyl#2", st(5.8, 3.4, 12)))

    # tułów i szyja
    m.sciete("Tulow", lambda x, y, z: SIERSC_J if y > 25 else SIERSC, [(15.8, 5.0, 9.4, 2.8, 0, 3), (17.8, 7.0, 11.6, 3.8, 0, 3), (23, 7.7, 12.6, 4.2, 0, 3), (27, 6.8, 11.6, 3.8, 0, 3.2), (28.8, 4.4, 9.0, 2.6, 0, 3.4)])
    m.rura("Szyja", SIERSC, [(0, 22, -4.6), (0, 27.5, -6.6), (0, 34, -8.2), (0, 41, -9.4)], [(5.4, 6.0), (5.4, 5.8), (5.0, 5.4), (4.8, 5.4)], ksztalt=KS, gora=(0, 0, 1))
    # głowa: jasna kostka z wysuniętym różowym pyszczkiem
    m.sciete("Glowa", SIERSC, GLOWA)
    m.sciete("Glowa", lambda x, y, z: SIERSC_J if y > 40 else SIERSC, PYSK)
    p = Plotno(.2, -5.4, 5.4, 34.6, 43)
    for s in (-1, 1):
        p.maluj(NOS, p.el(s * 2.0, 40.0, .6, .8))
        p.maluj(NOS, p.lin(p.luk(s * 1.25, 38.1, 1.25, 1.05, 180, 360), .5))
    m.warstwa("Glowa@nos")
    m.naklej("Glowa@nos", p, 0, na="Glowa", odsun=.12)
    m.klocek("Glowa", USTA, -3.0, 3.0, 34.94, 35.6, -22.4, -16.2)
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 35.2 else SIERSC, [(33.2, 2.6, 2.8, 1.1, 0, -19.2), (34.0, 3.6, 3.8, 1.5, 0, -19.4), (35.4, 3.8, 3.9, 1.6, 0, -19.5)])
    m.sciete("Szczeka", JEZYK, [(35.35, 2.2, 2.4, .9, 0, -20.0), (35.7, 2.0, 2.1, .8, 0, -20.0)], wieka="g")
    # uszy i róg z trzech stopni
    m.sciete("UchoL", SIERSC, [(50.6, 2.3, 1.3, .8, -6.7, -10.6), (52.4, 3.0, 1.6, 1.0, -7.1, -10.6), (56.4, 2.6, 1.4, .9, -7.7, -10.6), (59.0, 1.2, .8, .4, -7.9, -10.6)])
    m.sciete("UchoL", UCHO, [(52.2, 1.4, .5, .5, -7.1, -11.9), (53.2, 1.9, .6, .6, -7.2, -12.0), (55.8, 1.6, .6, .5, -7.6, -11.8), (57.2, .8, .4, .3, -7.8, -11.4)])
    for w in ("Rog", "DiodaRog"):
        for i, (y0, y1, r, z) in enumerate(((51.8, 55.4, 2.5, -14.8), (55.2, 58.8, 1.9, -15.5), (58.6, 61.6, 1.35, -16.2), (61.4, 63.6, .8, -16.8))):
            c = (ZL, "FFE04C", ZL, ZL_J)[i] if w == "Rog" else ("FFD84A", "FFE978", "FFD84A", "FFFBD8")[i]
            m.sciete(w, c, [(y0, r * .86, r * .86, r * .35, 0, z), (y0 + .5, r, r, r * .4, 0, z - .1), (y1 - .4, r * .92, r * .92, r * .38, 0, z - .6), (y1, r * .7, r * .7, r * .3, 0, z - .7)])
    # grzywa: schodkowe pukle na grzbiecie szyi, grzywka opada nad jedno oko
    for i, (y, z, a, b, h, c) in enumerate(((50.6, -5.4, 6.4, 5.6, 5.6, GRZ), (45.4, -1.6, 6.8, 5.4, 6.6, GRZ_C), (40.0, 1.4, 6.0, 4.6, 6.4, GRZ))):
        m.sciete("Grzywa1", c, [(y - h * .55, a * .8, b * .8, 1.8, 0, z), (y - h * .3, a, b, 2.2, 0, z), (y + h * .4, a * .96, b * .96, 2.1, 0, z), (y + h * .62, a * .66, b * .66, 1.5, 0, z)])
    for i, (y, z, a, b, h, c) in enumerate(((35.0, 0.6, 5.0, 3.6, 5.6, LOK), (30.6, 2.2, 4.6, 3.4, 5.2, GRZ_C))):
        m.sciete("Grzywa2", c, [(y - h * .55, a * .8, b * .8, 1.4, 0, z), (y - h * .25, a, b, 1.8, 0, z), (y + h * .4, a * .96, b * .96, 1.7, 0, z), (y + h * .62, a * .66, b * .66, 1.2, 0, z)])
    for s in (-1, 1):  # kosmyki przed barkiem
        m.rura("Grzywa1", LOK if s < 0 else GRZ, [(s * 7.4, 49.0, -6.4), (s * 9.4, 43.4, -5.4), (s * 9.2, 37.4, -5.2), (s * 7.8, 32.4, -6.4)], [(3.0, 1.6), (3.2, 1.9), (2.6, 1.7), (.8, .7)], ksztalt=KS, gora=(0, 0, 1))
        gwiazda(m, "Grzywa1", (s * 11.2, 42.4, -5.2), 1.9, s)
    m.sciete("Grzywka", GRZ, [(52.4, 5.8, 5.6, 2.2, -1.0, -12.0), (53.6, 6.2, 6.0, 2.4, -1.0, -12.0), (55.2, 4.6, 4.4, 1.8, -1.0, -11.0)])
    m.rura("Grzywka", GRZ, [(-1.6, 54.2, -16.8), (-4.4, 52.4, -20.0), (-6.8, 48.6, -20.8), (-7.6, 45.6, -20.2)], [(1.2, 2.6), (1.4, 2.7), (1.2, 2.0), (.5, .6)], ksztalt=KS, gora=(0, 0, 1))
    m.rura("Grzywka", LOK_J, [(1.4, 54.4, -16.4), (3.8, 53.2, -19.4), (5.8, 50.4, -20.2)], [(1.1, 1.9), (1.2, 1.8), (.4, .5)], ksztalt=KS, gora=(0, 0, 1))
    # nogi: smukłe, fioletowe kopyta
    m.sciete("NogaL1", SIERSC, [(12.4, 2.8, 3.0, 1.0, -5.6, -4.5), (17, 3.4, 3.9, 1.3, -5.6, -5.0), (23, 3.6, 4.5, 1.4, -5.3, -5.4), (26.4, 2.4, 3.2, 1.0, -4.6, -5.4)])
    m.sciete("TylL1", SIERSC, [(12.2, 2.8, 3.2, 1.1, -5.8, 9.5), (17, 3.6, 4.8, 1.5, -5.6, 10.6), (23, 3.7, 5.6, 1.6, -5.2, 11.2), (26.8, 2.4, 4.0, 1.0, -4.6, 11.2)])
    for k2, st_, x, z, B in (("NogaL2", "StopaL", -5.6, -5.8, [(2.6, 2.5, 2.6, .9, -5.6, -5.6), (8.0, 2.4, 2.6, .9, -5.6, -5.2), (14.2, 2.9, 3.1, 1.0, -5.6, -4.4)]), ("TylL2", "StopaTL", -5.8, 11.8, [(2.6, 2.5, 2.6, .9, -5.8, 12.0), (8.0, 2.4, 2.6, .9, -5.8, 11.2), (14.0, 2.9, 3.4, 1.0, -5.8, 9.4)])):
        m.sciete(k2, SIERSC, B)
        m.opaska(k2, SIERSC_J, B, 3.4, 5.4, .5)
        m.sciete(st_, lambda a_, y, c_: KOPYTO_C if y < .8 else KOPYTO, [(0, 3.4, 3.9, 1.3, x, z - .6), (.8, 3.7, 4.2, 1.4, x, z - .6), (3.6, 2.9, 3.2, 1.1, x, z)])
    m.odbij("UchoL", "NogaL1", "NogaL2", "StopaL", "TylL1", "TylL2", "StopaTL")
    # ogon: trzy wielkie pukle z gwiazdami
    m.rura("Ogon1", GRZ_C, [(0, 26.2, 13.6), (0, 27.8, 18.0), (0, 25.4, 22.4)], [(2.4, 2.6), (3.4, 3.6), (4.0, 4.2)], ksztalt=KS, gora=(1, 0, 0))
    m.sciete("Ogon2", GRZ, [(13.2, 3.4, 3.2, 1.3, 0, 25.4), (15.4, 4.8, 4.6, 1.8, 0, 25.0), (22.4, 5.0, 4.8, 1.9, 0, 23.0), (26.0, 3.6, 3.4, 1.4, 0, 21.8)])
    m.sciete("Ogon3", lambda x, y, z: LOK_J if y < 5.4 else LOK, [(1.6, 2.0, 2.0, .8, 0, 29.4), (3.4, 3.6, 3.6, 1.4, 0, 28.8), (10.4, 4.2, 4.2, 1.6, 0, 26.8), (14.8, 3.2, 3.2, 1.2, 0, 25.6)])
    for s in (-1, 1):
        gwiazda(m, "Ogon2", (s * 5.0, 18.8, 24.0), 2.1, s)
        gwiazda(m, "Ogon3", (s * 4.2, 8.4, 27.2), 1.5, s)

    for q in MINY:
        m.kosc("Mina_" + q, "Glowa", st(0, OY, -20), stale=True)
        twarz(m, q)
    return m


if __name__ == "__main__":
    zapisz5(jednorozec(), "kos_jednorozec", wys=9.9, kod="jednorozec")
