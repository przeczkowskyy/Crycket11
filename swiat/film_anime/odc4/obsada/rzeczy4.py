# -*- coding: utf-8 -*-
"""Rekwizyty odcinka 4. python -B swiat/film_anime/odc4/obsada/rzeczy4.py [id …] → pliki .luau obok. Wymiary w studach.
miarka: składana, cztery drewniane człony po 1 studzie (razem 4), gruba czerwona kreska co 2 study z numerem kroku (1, 2). Leży płasko, biegnie od stawu w −Z. Kości M1 … M4, zawiasy kręcą się lewo–prawo. Składanie liczy A.miarka z ../aktorzy_obsada4.luau.txt.
koszulka_9_rzecz: luźna czerwona 9 na Nine'a (2,0 × 2,7, z rękawkami 3,1): staw na linii ramion, wisi w dół. Kości: Koszulka (góra), KoszulkaB, KoszulkaC, KoszulkaD (coraz niżej), RekL, RekP; zginane góra–dół układają się jak materiał (niesienie, ciągnięcie po śniegu).
tablica_taktyczna: 2,2 × 1,7, staw w środku dolnej krawędzi, przód −Z. Kości: Tablica, Strzalki (plan gry), Rachunek1 … Rachunek4 (kredą: 9, −, 8, =, można pokazywać po kolei), Wynik (1).
kreda: biały kawałek kredy, 0,3 studa, staw w tylnym końcu, pisze końcem −Z."""
import sys
from pomoc4 import *  # noqa: F401,F403
from rekwizyty import MSC_CZ, MSC_CZ_C, NUMER, szer  # noqa: E402

NUMER = dict(NUMER, **{"9": "XXXXXX XXXXXX XX..XX XX..XX XXXXXX XXXXXX ....XX XXXXXX XXXXXX"})
DREWNO, DREWNO_C, DREWNO_J, TUSZ, CZER = "FFD98C", "D9983E", "FFEBB8", "3A2A4A", "E8243C"
METAL, METAL_C = "D6DAEC", "8C90B0"
TAB, TAB_C, TAB_J, RAMA, RAMA_C, KREDA, KREDA_C = "2F7A5A", "235E46", "3C9069", "C98645", "8E5426", "FDFBF2", "DAD6CC"


def miarka():
    m = Aktor(.05, wierzch=-.25, spod=.6, bok=.15)
    L, w, t = 20, 2.7, .9
    for i in range(4):
        m.kosc("M%d" % (i + 1), "M%d" % i if i else "", (0, .05 * (.6 + i * t), -L * i * .05))
    CYFRY = {1: ("..X", ".XX", "..X", "..X", "..X"), 2: ("XXX", "..X", "XXX", "X..", "XXX")}
    for i in range(4):
        k, z1, y = "M%d" % (i + 1), -L * i, .6 + i * t
        g = 1.5 if i else .2  # koniec zachodzi na poprzedni człon
        z0 = z1 - L - (1.5 if i < 3 else .2)
        obrys = [(-w, z1 + g - 1.0), (-w + 1.0, z1 + g), (w - 1.0, z1 + g), (w, z1 + g - 1.0), (w, z0 + 1.0), (w - 1.0, z0), (-w + 1.0, z0), (-w, z0 + 1.0)]
        for yy, zn in ((y + t / 2, 1), (y - t / 2, -1)):
            m.wielokat(k, [(a, yy, b) for a, b in obrys], DREWNO, (0, zn, 0))
        for (a, b), (c, d) in zip(obrys, obrys[1:] + obrys[:1]):
            m.sciana(k, [(a, y - t / 2, b), (c, y - t / 2, d), (c, y + t / 2, d), (a, y + t / 2, b)], DREWNO_C, n=((a + c) / 2, 0, (b + d) / 2 - (z0 + z1) / 2))
        for yy, zn in ((y + t / 2 + .06, 1), (y - t / 2 - .06, -1)):
            pas = lambda xa, xb, za, zb, b: m.wielokat(k, [(xa, yy, za), (xb, yy, za), (xb, yy, zb), (xa, yy, zb)], b, (0, zn, 0))
            for j in range(1, 8):  # podziałka po 1/8 członu, od strony +X
                dl = 2.0 if j == 4 else 1.2
                pas(w - dl, w, z1 - j * 2.5 - .17, z1 - j * 2.5 + .17, TUSZ)
            if i in (1, 3):  # pełny krok: gruba czerwona kreska i numer
                kon = z1 - L
                pas(-w, w, kon - .55, kon + .55, CZER)
                for r, wiersz in enumerate(CYFRY[(i + 1) // 2]):
                    for c, zn_ in enumerate(wiersz):
                        if zn_ == "X":
                            x, z = -2.1 + c * .95, kon + 2.6 + r * .95  # czyta się, patrząc wzdłuż miarki (−Z w górę kadru)
                            pas(zn * x, zn * (x + .95), z, z + .95, CZER)
            if i == 2:  # tu pełny krok zaczyna człon, który przykrywa poprzedni
                pas(-w, w, z1 - .55, z1 + .55, CZER)
        if i:  # nit zawiasu
            for yy, zn in ((y + t / 2 + .3, 1), (.6 - t / 2 - .3, -1)):
                m.wielokat(k, [(1.15 * math.cos(math.tau * q / 10), yy, z1 + 1.15 * math.sin(math.tau * q / 10)) for q in range(10)], METAL, (0, zn, 0))
            m.obrotowa(k, METAL_C, [(.6 - t / 2 - .3, 1.15), (y + t / 2 + .3, 1.15)], boki=10, z=z1, wieka="")
    return m


def koszulka_9_rzecz():
    """jak koszulka(…) z odcinka 3, tylko większa, z czterema zgięciami i osobnymi rękawkami"""
    m = Aktor(.06, wierzch=-.2, spod=.7, bok=.1)
    PAS = (("Koszulka", [0, -4, -12]), ("KoszulkaB", [-12, -23]), ("KoszulkaC", [-23, -34]), ("KoszulkaD", [-34, -43.5, -45]))
    for i, (k, Y) in enumerate(PAS):
        m.kosc(k, PAS[i - 1][0] if i else "", (0, Y[0] * .06, 0))
    m.kosc("RekL", "Koszulka", (-15 * .06, -5 * .06, 0)).kosc("RekP", "Koszulka", (15 * .06, -5 * .06, 0))
    G = lambda x: 1.3 + 1.1 * max(0, 1 - (x / 18) ** 2)
    X = [-17, -9, 0, 9, 17]
    for k, Y in PAS:
        for y1, y0 in zip(Y, Y[1:]):
            for a, b in zip(X, X[1:]):
                for s in (-1, 1):
                    q = [np.array([a, y0, s * G(a)]), np.array([b, y0, s * G(b)]), np.array([b, y1, s * G(b)]), np.array([a, y1, s * G(a)])]
                    if y1 == 0:  # wycięcie na szyję i spadek ramion
                        for v in q[2:]:
                            v[1], v[2] = -2.6 if v[0] == 0 else -.4 if abs(v[0]) == 9 else -2.2, v[2] * .3
                    barwa = "FFFFFF" if y0 == -45 else MSC_CZ
                    m.sciana(k, q[:3], barwa, n=(0, 0, s)).sciana(k, [q[0], q[2], q[3]], barwa, n=(0, 0, s))
            for s in (-1, 1):
                yy = -2.2 if y1 == 0 else y1
                m.sciana(k, [(s * 17, y0, -G(17)), (s * 17, y0, G(17)), (s * 17, yy, G(17)), (s * 17, yy, -G(17))], MSC_CZ_C, n=(s, 0, 0))
        if Y[0]:  # zakładka pod zgięciem, żeby nic nie prześwitywało
            for a, b in zip(X, X[1:]):
                for s in (-1, 1):
                    m.sciana(k, [(a, Y[0] - .8, s * G(a) * .94), (b, Y[0] - .8, s * G(b) * .94), (b, Y[0] + 1.8, s * G(b) * .94), (a, Y[0] + 1.8, s * G(a) * .94)], MSC_CZ, n=(0, 0, s))
    m.wielokat("KoszulkaD", [(x, -45, s * G(x)) for s, xs in ((-1, X), (1, X[::-1])) for x in xs], MSC_CZ_C, (0, -1, 0))
    for s, k in ((-1, "RekL"), (1, "RekP")):
        m.rura(k, MSC_CZ, [(s * 14.5, -5.0, 0), (s * 18, -6.6, 0), (s * 25, -11.4, 0)], [(5.0, 1.8), (5.6, 2.1), (5.2, 2.2)], ksztalt=KS, gora=(0, 1, 0))
        m.rura(k, "FFFFFF", [(s * 24.6, -11.1, 0), (s * 26.2, -12.2, 0)], [(5.35, 2.35), (5.3, 2.3)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Koszulka", "FFFFFF", [(-8.6, .2, 0), (-5.0, -1.6, -1.6), (0, -3.0, -2.2), (5.0, -1.6, -1.6), (8.6, .2, 0), (5, .4, 1.6), (0, .2, 2.0), (-5, .4, 1.6)], .85, boki=6, zamknij=True)
    q = 2.9
    x0 = -szer("9", q, NUMER) / 2
    for s in (-1, 1):  # wielka dziewiątka z przodu i z tyłu, pocięta na zgięciach
        for k, Y in PAS[1:]:  # na zakładce pod zgięciem też jest biała, żeby nie przecinała jej czerwona kreska
            j = int((-9.0 - Y[0]) // q)
            for i in range(6):
                if 0 <= j < 9 and NUMER["9"].split()[j][i] == "X":
                    a, b = s * (x0 + i * q), s * (x0 + (i + 1) * q)
                    m.sciana(k, [(a, Y[0] - .8, s * (G(a) * .94 + .1)), (b, Y[0] - .8, s * (G(b) * .94 + .1)), (b, Y[0] + 1.8, s * (G(b) * .94 + .1)), (a, Y[0] + 1.8, s * (G(a) * .94 + .1))], "FFFFFF", n=(0, 0, s))
        for j, r in enumerate(NUMER["9"].split()):
            for i, zn in enumerate(r):
                if zn != "X":
                    continue
                ya, yb = -9.0 - (j + 1) * q, -9.0 - j * q
                for k, Y in PAS:
                    lo, hi = max(ya, Y[-1]), min(yb, Y[0])
                    if hi - lo > .01:
                        a, b = s * (x0 + i * q), s * (x0 + (i + 1) * q)
                        m.wielokat(k, [(a, lo, s * (G(a) + .14)), (b, lo, s * (G(b) + .14)), (b, hi, s * (G(b) + .14)), (a, hi, s * (G(a) + .14))], "FFFFFF", (0, 0, s))
    return m


def tablica_taktyczna():
    m = Aktor(.05, wierzch=-.3, spod=.6, bok=.12)
    W, H = 22, 34
    for k in ("Tablica", "Strzalki", "Rachunek1", "Rachunek2", "Rachunek3", "Rachunek4", "Wynik"):
        m.kosc(k, "Tablica" if k != "Tablica" else "", (0, 0, 0))
    m.klocek("Tablica", TAB, -W + 1.6, W - 1.6, 1.6, H - 1.6, -.5, .5)
    for x0, x1, y0, y1 in ((-W, W, 0, 2.2), (-W, W, H - 2.2, H), (-W, -W + 2.2, 2.2, H - 2.2), (W - 2.2, W, 2.2, H - 2.2)):
        m.klocek("Tablica", RAMA, x0, x1, y0, y1, -1.1, 1.1)
    m.klocek("Tablica", RAMA_C, -9, 9, 2.0, 2.9, -2.4, -1.0)  # półeczka na kredę
    m.klocek("Tablica", KREDA, -6.4, -3.4, 2.9, 3.7, -2.1, -1.4)
    Z = -.62
    kot_ = lambda k: [m.wielokat(k, [(x, y, Z), (x + .06 * s, y, Z), (x, y + .06 * s, Z)], TAB, (0, 0, -1)) for x, y, s in ((-W + 2.2, 2.2, 1), (W - 2.2, H - 2.2, -1))]  # to samo pudełko, więc to samo światło co tablica
    pl = lambda: Plotno(.2, -W + 2.2, W - 2.2, 2.4, H - 2.2)

    def kreda(p, pkt, gr=1.5, barwa=KREDA):
        rng = np.random.default_rng(len(pkt) + int(abs(pkt[0][0]) * 10))
        mk = p.lin(pkt, gr)
        p.maluj(barwa, mk & ~(p.lin(pkt, gr) & ~p.lin(pkt, gr * .62) & (rng.random(p.X.shape) < .28)))  # obsypany brzeg
    p = pl()  # plan gry: boisko, czerwone kółka naszych, krzyżyki lisów, strzałki
    boisko = "7FC3A2"
    ram = lambda x0, x1, y0, y1, g=.35: p.pas(y0, y1, x0, x1) & ~p.pas(y0 + g, y1 - g, x0 + g, x1 - g)
    p.maluj(boisko, ram(-18.4, 18.4, 4.6, 30.6) | p.pas(4.6, 30.6, -.2, .2) | (p.el(0, 17.6, 4.6, 4.6) & ~p.el(0, 17.6, 4.25, 4.25)) | ram(-18.4, -13.6, 11.6, 23.6) | ram(13.6, 18.4, 11.6, 23.6))
    for x, y in ((-15.6, 17.6), (-11.4, 25.6), (-11.0, 9.6), (-7.6, 17.4), (-5.2, 27.0), (-4.8, 8.2)):
        p.maluj("FF5468", p.el(x, y, 1.25, 1.25))
    for x, y in ((5.4, 24.6), (5.6, 11.0), (9.6, 17.6), (14.6, 24.8), (15.2, 10.4)):
        for s in (-1, 1):
            p.maluj(KREDA, p.lin([(x - 1.05, y - 1.05 * s), (x + 1.05, y + 1.05 * s)], .5))
    for pkt in ([(-10.0, 26.2), (-3.0, 29.2), (3.4, 28.4), (10.4, 26.6)], [(-6.0, 17.6), (0, 14.2), (4.6, 15.4), (8.0, 21.4)], [(-3.2, 8.0), (3.0, 6.4), (10.4, 7.0)]):
        kk = krzywa([(*q, 0) for q in pkt], 24)
        for a in range(0, 24, 3):
            p.maluj("FFD23A", p.lin([tuple(kk[a][:2]), tuple(kk[min(24, a + 2)][:2])], .75))
        d = kk[-1][:2] - kk[-3][:2]; d = d / np.hypot(*d); n = np.array([-d[1], d[0]]); e = kk[-1][:2]
        p.maluj("FFD23A", p.wiel([tuple(e + d * 1.9), tuple(e + n * 1.35 - d * .5), tuple(e - n * 1.35 - d * .5)]))
    m.naklej("Strzalki", p, Z); kot_("Strzalki")
    y = 17.4
    for k, x, rys in (("Rachunek1", -14.6, "9"), ("Rachunek2", -7.6, "-"), ("Rachunek3", -.6, "8"), ("Rachunek4", 7.2, "="), ("Wynik", 14.6, "1")):
        p = pl()
        if rys == "9":
            kreda(p, p.luk(x, y + 3.6, 2.9, 3.1, 20, 380)); kreda(p, [(x + 2.8, y + 4.2), (x + 2.7, y - 1.6), (x + 1.4, y - 5.4), (x - 1.8, y - 6.6)])
        elif rys == "8":
            kreda(p, p.luk(x, y + 3.6, 2.5, 2.9, 0, 360)); kreda(p, p.luk(x, y - 2.8, 3.1, 3.5, 0, 360))
        elif rys == "-":
            kreda(p, [(x - 2.3, y + .1), (x + 2.3, y + .4)])
        elif rys == "=":
            kreda(p, [(x - 2.6, y + 1.8), (x + 2.6, y + 2.0)]); kreda(p, [(x - 2.5, y - 1.8), (x + 2.7, y - 1.5)])
        else:
            kreda(p, [(x - 2.0, y + 3.6), (x + .3, y + 6.4), (x + .1, y - 6.4)], 1.9, "FFE678"); kreda(p, [(x - 1.9, y - 6.5), (x + 2.1, y - 6.3)], 1.9, "FFE678")
        m.naklej(k, p, Z); kot_(k)
    return m


def kreda():
    m = Aktor(.05, wierzch=-.3, spod=.6, bok=.1).kosc("Kreda", "", (0, 0, 0))
    m.rura("Kreda", lambda i, j: (KREDA_C, KREDA, KREDA)[i], [(0, 0, 0), (0, 0, -.6), (0, 0, -5.4), (0, 0, -6.0)], [(.6, .6), (.8, .8), (.75, .75), (.45, .45)], boki=8, obrot=22.5, gora=(0, 1, 0))
    return m


WSZYSTKIE = {f.__name__: f for f in (miarka, koszulka_9_rzecz, tablica_taktyczna, kreda)}
if __name__ == "__main__":
    for i_ in sys.argv[1:] or WSZYSTKIE:
        zapisz4(WSZYSTKIE[i_](), i_, kod="rzeczy4")
