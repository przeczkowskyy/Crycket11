# -*- coding: utf-8 -*-
"""kal_mlodzik1 … kal_mlodzik4: młodzicy mistrzów, biali jak śnieg: 1 zając, 2 baranek, 3 niedźwiadek, 4 lisek polarny. Ten sam biały strój ze złotem i te same kości ciała co młody Nine (nine6.py), z uszami 3–3,6 studa.
Miny: zwykla, usmiech, szok, zamkniete, zaciecie, smutna, placz, lzy, w_gore, w_dol, w_lewo, w_prawo. Błoto dokłada biblioteka (o.bloto)."""
from pomoc6 import *  # noqa: F401,F403

K = .1
STROJ, PAS, BUT = "FFFAF2", "FFC636", "FFC636"
FUTRO = {1: ("FFFFFF", "E9ECFA", "5B7BE8", "8FB2FF"), 2: ("FFF8EC", "F2E6DA", "8A5A1E", "FFB83C"), 3: ("FFFFFF", "E6EEF8", "3A3560", "6A62A8"), 4: ("F7FBFF", "DCE9FA", "1F7FB8", "6FE0FF")}
ROZ, SKORA = "F8B8C8", "F1D2BE"
LEB = [(14.6, 3.4, 3.2, 1.4, 0, -.5), (16.4, 6.0, 5.1, 2.3, 0, -.4), (19.6, 7.3, 5.9, 2.7, 0, -.3), (23.6, 7.2, 5.8, 2.7, 0, -.2), (26.2, 5.6, 4.8, 2.3), (27.6, 3.2, 3.1, 1.4)]
PYSK = [(15.6, 1.9, 1.3, .7, 0, -5.6), (16.8, 2.7, 1.9, 1.0, 0, -5.7), (18.2, 2.4, 1.7, .9, 0, -5.6), (19.2, 1.2, 1.0, .5, 0, -5.2)]


def mlodzik(nr):
    F, F2, T, J = FUTRO[nr]
    m = Aktor(K, wierzch=-.4, spod=.7, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    KL = cialko(m, st, STROJ, PAS, F, BUT, F2)
    m.kosc("Szczeka", "Glowa", st(0, 16.4, -4.6)).kosc("UszL", "Glowa", st(-4.4, 26.0, .3)).kosc("UszP", "Glowa", st(4.4, 26.0, .3)).kosc("Ogon", "Tulow", st(0, 8.6, 3.0))
    twarz = SKORA if nr == 2 else F
    m.sciete("Glowa", (lambda x, y, z: twarz if z < -3 and y < 24.6 else F) if nr == 2 else F, LEB)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", {2: "E8BFA8"}.get(nr, "FFFFFF"), PYSK if nr != 4 else [(a, b * .85, c * 1.35, d * .85, e, f - .9) for a, b, c, d, e, f in PYSK])
    zn = -9.0 if nr == 4 else -7.4
    m.sciete("Glowa", {1: ROZ, 2: "8A5A5A"}.get(nr, OKO), [(18.0, .5, .4, .2, 0, zn), (18.7, 1.0, .7, .35, 0, zn), (19.3, .7, .5, .25, 0, zn + .2)])
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 16.2 else F2, [(14.9, 1.2, 1.2, .6, 0, -5.4), (15.6, 1.8, 1.6, .8, 0, -5.6), (16.3, 2.0, 1.7, .9, 0, -5.7)])
    if nr == 1:  # zając: długie uszy, jedno złamane w pół, dwa zęby
        for s, k in ((-1, "UszL"), (1, "UszP")):
            x = s * 3.6
            m.sciete(k, lambda x, y, z: F2 if y > 38.6 else F, [(25.6, 1.7, 1.2, .6, x, .4), (30.0, 2.2, 1.2, .7, x + s * .5, .5), (36.0, 2.1, 1.1, .7, x + s * 1.0, .6), (40.0, .9, .7, .4, x + s * 1.3, .6)] if s < 0 else
                     [(25.6, 1.7, 1.2, .6, x, .4), (29.0, 2.2, 1.2, .7, x + s * .4, .5), (32.6, 2.2, 1.3, .7, x + s * .8, .2), (34.0, 1.8, 1.2, .6, x + s * 1.0, -.6)])
            u = Plotno(.2, -9, 9, 25, 41)
            u.maluj(ROZ, u.el(-x - s * .7, 31.4 if s < 0 else 29.8, 1.15, 5.2 if s < 0 else 3.0, 2.4))
            m.naklej(k, u, 0, na=k, odsun=.12)
        m.rura("UszP", lambda i, j: (F, F, F2)[i], [(4.6, 33.6, -.2), (5.4, 34.2, -2.0), (6.0, 32.0, -3.6), (6.3, 29.6, -3.9)], [(1.1, 2.0), (1.1, 2.1), (1.0, 1.9), (.4, .8)], ksztalt=KS, gora=(0, 1, 0))
        for x in (-.55, .55):
            m.klocek("Glowa", "FFFFFF", x - .5, x + .5, 14.9, 16.4, -7.3, -6.7)
    elif nr == 2:  # baranek: czapa z loków, uszy w bok
        for x, y, z, r in ((0, 28.2, -1.6, 3.0), (-3.6, 27.4, -2.4, 2.6), (3.6, 27.4, -2.4, 2.6), (-1.9, 26.6, -4.8, 2.3), (2.0, 26.7, -4.8, 2.3), (-6.0, 25.0, -.8, 2.6), (6.0, 25.0, -.8, 2.6), (0, 27.4, 2.6, 3.0), (-4.2, 26.6, 2.4, 2.8), (4.2, 26.6, 2.4, 2.8),
                           (-7.0, 21.6, 1.2, 2.5), (7.0, 21.6, 1.2, 2.5), (-6.4, 18.0, 1.6, 2.3), (6.4, 18.0, 1.6, 2.3), (0, 22.4, 5.2, 3.4), (-3.8, 19.0, 4.6, 2.8), (3.8, 19.0, 4.6, 2.8)):
            kulka(m, "Glowa", F, (x, y, z), r, boki=8, pas=4)
        for s, k in ((-1, "UszL"), (1, "UszP")):
            m.rura(k, lambda i, j: SKORA if j in (5, 6) else F2, [(s * 6.8, 23.6, -1.0), (s * 9.6, 23.0, -1.6), (s * 11.8, 21.2, -2.0), (s * 12.4, 20.0, -2.1)], [(1.0, .8), (1.7, .8), (1.4, .7), (.3, .3)], ksztalt=KS, gora=(0, 1, 0))
    elif nr == 3:  # niedźwiadek: okrągłe uszy, policzki
        for s, k in ((-1, "UszL"), (1, "UszP")):
            x = s * 5.2
            m.sciete(k, F, [(24.8, 2.4, 1.3, .9, x, .2), (27.0, 2.9, 1.4, 1.2, x + s * .4, .2), (29.0, 2.2, 1.2, 1.0, x + s * .5, .2), (29.9, 1.0, .8, .5, x + s * .5, .2)])
            u = Plotno(.2, -10, 10, 24, 31)
            u.maluj(ROZ, u.el(-x - s * .4, 27.2, 1.6, 1.6, 2.4))
            m.naklej(k, u, 0, na=k, odsun=.12)
            kolec(m, "Glowa", F2, (s * 6.4, 18.6, .2), (s * 9.4, 16.8, .8), (1.5, 1.2), gora=(0, 1, 0))
    else:  # lisek polarny
        for s, k in ((-1, "UszL"), (1, "UszP")):
            x = s * 4.6
            m.sciete(k, lambda x, y, z: F2 if y > 32.0 else F, [(24.6, 2.7, 1.5, .9, x, .4), (27.6, 2.6, 1.4, .8, x + s * .4, .4), (31.8, 1.3, .8, .5, x + s * 1.1, .4), (34.8, .15, .15, .05, x + s * 1.5, .4)])
            m.wielokat(k, [(x - 1.5 + s * .2, 26.4, -1.15), (x + 1.5 + s * .2, 26.4, -1.15), (x + s * 1.1, 31.4, -.5)], "9FD8F2", (0, .1, -1))
            kolec(m, "Glowa", F2, (s * 5.6, 18.6, -.6), (s * 11.2, 17.0, 1.0), (1.8, 1.4), gora=(0, 1, 0))
            kolec(m, "Glowa", F, (s * 5.6, 20.8, .2), (s * 10.6, 20.4, 1.4), (1.5, 1.2), gora=(0, 1, 0))
    if nr == 4:
        m.rura("Ogon", lambda i, j: (F, F, F2)[i], [(0, 8.6, 3.0), (-1.0, 10.0, 6.0), (-2.4, 14.6, 8.0), (-3.0, 20.0, 7.2)], [(1.0, 1.0), (2.4, 2.4), (3.0, 3.0), (.1, .1)], ksztalt=KS, gora=(0, 1, .2))
    else:
        kulka(m, "Ogon", F, (0, 9.0, 4.0), 1.7 if nr != 3 else 1.3, boki=8, pas=4)
    cyfra_na(m, "Klatka", KL, "9" if nr == 0 else "%d" % {1: 2, 2: 6, 3: 1, 4: 10}[nr], 0, 11.7, .44 if nr != 4 else .34, "2A2552")
    cyfra_na(m, "Klatka", KL, "%d" % {1: 2, 2: 6, 3: 1, 4: 10}[nr], 0, 12.0, .62 if nr != 4 else .48, "2A2552", tyl=True)
    for n in MINY_D:
        m.kosc("Mina_" + n, "Glowa", st(0, 21.0, -5.9), stale=True)
        buzka(m, "Mina_" + n, n, "Glowa", 3.5, 21.2, 1.75, 2.15, (T, J), "8E93B8", F2, dol=16.0, pysk="Glowa@pysk", usta=(16.9, 2.0), rumien=(5.4, 18.6, 1.1, .7, "FFC2CC"))
    return m


if __name__ == "__main__":
    rekwizyty.NUMER.setdefault("6", "XXXXXX XXXXXX XX.... XX.... XXXXXX XXXXXX XX..XX XXXXXX XXXXXX")
    for nr in range(1, 5):
        zapisz6(mlodzik(nr), "kal_mlodzik%d" % nr, wys=2.8, kod="mlodziki")
