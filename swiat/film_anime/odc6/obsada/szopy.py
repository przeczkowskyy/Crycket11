# -*- coding: utf-8 -*-
"""kal_szop1 … kal_szop5: pięć wielkich, rozczochranych szopów z błotnistego boiska (przed skalowaniem ok. 5,2 studa, z uszami 5,8).
1 szef: naderwane ucho i źdźbło trawy w pysku · 2 żółty kapelusz od deszczu · 3 największy brzuch i plaster na nosie · 4 kwiatek za uchem · 5 gogle na czole (jak szop z gry)
KOŚCI: Tulow, Glowa, UchoL/P, Szczeka (−24 mówi, −40 śmieje się na całe gardło), RekaL/P, NogaL/P (obie wiszą na korzeniu, więc rozstawione ±27° dają prześwit 2 × 1,5), Ogon.
Miny: zwykla (przymknięte, zadziorne), szok, zamkniete, usmiech, w_dol (patrzy na małych)."""
from pomoc6 import *  # noqa: F401,F403

K = .1
JAS, CIEMNY, NOS = "EDE9F2", "3B3A4E", "1E1B28"
FUTRO = {1: ("8E93A8", "7B8098"), 2: ("A08F8A", "8B7A76"), 3: ("7F88A6", "6C7594"), 4: ("A39CB0", "8D869C"), 5: ("8A9A98", "768685")}
MINY = ("zwykla", "szok", "zamkniete", "usmiech", "w_dol")
LEB = [(37.6, 8.0, 6.0, 2.6, 0, -1.4), (40.4, 11.8, 8.3, 3.6, 0, -1.9), (45.0, 12.8, 9.0, 3.9, 0, -2.0), (49.6, 11.4, 8.5, 3.6, 0, -1.8), (52.8, 8.6, 7.0, 3.0, 0, -1.2), (54.2, 5.4, 5.0, 2.2, 0, -.8)]
PYSK = [(39.5, 4.3, 3.5, 1.8, 0, -11.3), (41.2, 5.0, 4.3, 2.0, 0, -11.5), (43.2, 4.1, 4.0, 1.8, 0, -11.2), (45.0, 2.2, 3.0, 1.1, 0, -10.4)]
OX, OY = 5.7, 46.4


def maska(m, nr):
    """jasny pysk i brwi, czarna maska opadająca na zewnątrz, ciemna strzałka od nosa na czoło"""
    p = Plotno(.25, -14, 14, 37, 55)
    p.maluj(JAS, p.pas(y1=43.6) & p.el(0, 40.5, 13.5, 5.2))
    for s in (-1, 1):
        p.maluj(JAS, p.wiel([(s * 1.6, 48.4), (s * 4.0, 51.2), (s * 8.4, 51.6), (s * 13.5, 48.0), (s * 13.5, 44.0), (s * 9.0, 46.0)]))
        p.maluj(CIEMNY, p.wiel([(s * 1.2, 44.4), (s * 2.6, 48.6), (s * 6.4, 50.0), (s * 9.6, 48.6), (s * 13.8, 44.6), (s * 13.8, 41.2), (s * 10.6, 41.8), (s * 6.8, 42.6), (s * 3.0, 43.2)]))
    p.maluj(CIEMNY, p.wiel([(-1.1, 44.0), (1.1, 44.0), (1.5, 50.0), (.5, 54.0), (-.5, 54.0), (-1.5, 50.0)]))
    m.warstwa("Glowa@maska")
    m.naklej("Glowa@maska", p, 0, na="Glowa", odsun=.10)


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -13, 13, 38, 54)
    for s in (-1, 1):
        x, y = s * OX, OY
        if n == "zamkniete":
            p.maluj(JAS, p.lin(p.luk(x, y + .9, 2.7, 1.9, 195, 345), lukgr(.95)))
        elif n == "usmiech":
            p.maluj(JAS, p.lin(p.luk(x, y - 1.6, 2.8, 2.9, 15, 165), lukgr(1.05)))
        elif n == "szok":
            p.maluj(BIALY, p.el(x, y + .2, 3.2, 3.6, 2.2)).maluj(NOS, p.el(x - s * .3, y + .2, .75, .85))
        else:
            dy = -1.0 if n == "w_dol" else 0
            oko(p, x, y, 2.55, 2.8, "8A5A1E", "FFC23C", dx=-s * .25, dy=dy, obrys=.3, zren=.74)
            if n == "zwykla":  # ciężka powieka: zadziorny
                p.maluj(CIEMNY, p.pas(y0=y + .75) & p.el(x, y, 3.2, 3.4, 2.2)).maluj(NOS, p.lin([(x - 2.7, y + .75), (x + 2.7, y + .75)], .5))
    m.naklej(k, p, 0, na="Glowa", odsun=.24)
    for s in (-1, 1):  # brwi: jasne, grube, każda mina ma swoje (wysokość, kąt: + opada do nosa)
        yb, kat = dict(zwykla=(50.6 if s > 0 else 49.9, 10 if s > 0 else 16), szok=(52.0, -14), zamkniete=(50.0, -4), usmiech=(50.9, -8), w_dol=(50.2, 4))[n]
        c, pkt = math.radians(kat), []
        for f in (-1, -.4, .3, 1):
            u, v = f * 2.7, .55 * (1 - f * f)
            X, Y = OX + .2 + u * math.cos(c) - v * math.sin(c), yb + u * math.sin(c) + v * math.cos(c)
            pkt.append((-s * X, Y, m.przod(LEB, X, Y) - .7))
        m.rura(k, BIALY, pkt, [(.75, .5), (1.05, .55), (.95, .55), (.35, .4)], ksztalt=KS, gora=(0, 1, 0))
    q = Plotno(.2, -5.4, 5.4, 39.4, 45)  # usta na pysku: krzywy uśmieszek, szeroki uśmiech, proste przy szoku
    if n == "szok":
        q.maluj(NOS, q.el(0, 41.0, .9, .95))
    else:
        w = 4.6 if n == "usmiech" else 3.6
        g = 1.5 if n == "usmiech" else .9
        q.maluj(NOS, q.lin([(0, 42.6), (0, 41.1)], .4)).maluj(NOS, q.lin([(-w, 41.0 + (g if n == "usmiech" else .1)), (-w * .5, 40.5), (0, 41.1), (w * .5, 40.5), (w, 41.0 + g)], [.35, .6, .5, .6, .4]))
    m.naklej(k, q, 0, na="Glowa@pysk", odsun=.12)


def szop(nr):
    F, F2 = FUTRO[nr]
    br = {3: 1.16, 2: 1.05}.get(nr, 1.0)  # brzuch
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 20.5, 0)).kosc("Glowa", "Tulow", st(0, 38.3, -1.0)).kosc("Szczeka", "Glowa", st(0, 39.6, -8.2))
    m.pary(("Ucho#", "Glowa", st(9.5, 52.2, -1.0)), ("Reka#", "Tulow", st(11.6, 35.0, 0)), ("Noga#", "", st(6.2, 21.0, 0)))
    m.kosc("Ogon", "Tulow", st(0, 21.5, 7.0))

    # tułów: gruszka z jasnym brzuchem, kępki futra na piersi i po bokach
    brzuch = lambda x, y, z: JAS if z < -2 and (x / (7.6 * br)) ** 2 + ((y - 25.5) / 9.2) ** 2 < 1 else F
    m.sciete("Tulow", brzuch, [(14.6, 6.6, 5.2, 2.4), (17.4, 10.6 * br, 7.8 * br, 3.6), (24.0, 12.2 * br, 9.2 * br, 4.2), (31.0, 11.2, 8.2, 3.8), (36.4, 8.8, 6.6, 3.0), (39.0, 6.2, 5.2, 2.2)], px=.5)
    for x, y, d in ((0, 36.6, 4.2), (-3.4, 36.2, 3.2), (3.4, 36.2, 3.2), (-1.8, 34.6, 3.4), (2.0, 34.2, 3.4)):
        kolec(m, "Tulow", JAS, (x, y, -6.2), (x * 1.25, y - d, -9.6), (1.5, 1.9), gora=(0, 0, -1))
    for s in (-1, 1):
        for y, d in ((27.0, 2.4), (22.4, 2.8), (18.6, 2.2)):
            kolec(m, "Tulow", F2, (s * 11.4 * br, y + 1.6, 1.5), (s * (13.6 * br + d * .3), y - 1.4, 2.2), (1.3, 1.7), gora=(0, 0, -1))

    # głowa: szeroka, z bokobrodami i czubem
    m.sciete("Glowa", F, LEB)
    maska(m, nr)
    for s in (-1, 1):
        for y, x1, y1, b, r in ((47.0, 16.0, 46.4, F, 1.9), (43.6, 16.8, 41.8, JAS, 2.3), (40.8, 14.4, 37.4, JAS, 2.0)):
            kolec(m, "Glowa", b, (s * 10.6, y, -1.8), (s * x1, y1, -.6), (r, r * .9), gora=(0, 0, -1))
    for x, x1, y1 in ((0, .8, 58.6), (-2.6, -4.2, 57.4), (2.6, 4.6, 57.0)):
        kolec(m, "Glowa", F2, (x, 53.2, -2.6), (x1, y1, -4.6), (1.5, 1.4))
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", JAS, PYSK)
    m.sciete("Glowa", NOS, [(42.6, 1.5, 1.0, .5, 0, -15.6), (43.6, 2.3, 1.5, .7, 0, -15.4), (44.6, 2.0, 1.4, .7, 0, -14.8), (45.2, 1.0, .8, .4, 0, -14.4)])
    m.klocek("Glowa", BIALY, -.35, .35, 44.2, 44.7, -16.6, -16.2)
    m.klocek("Glowa", USTA, -3.6, 3.6, 38.6, 39.7, -14.0, -8.2)  # podniebienie
    for x in ((-2.6, 2.6) if nr != 4 else (2.6,)):  # kły; czwórce jednego brakuje
        m.sciete("Glowa", BIALY, [(37.9, .15, .15, .05, x, -14.1), (39.7, .75, .5, .2, x, -14.0)])
    zuchwa = [(36.6, 2.8, 2.4, 1.2, 0, -10.6), (37.6, 4.0, 3.4, 1.7, 0, -11.0), (39.2, 4.2, 3.6, 1.8, 0, -11.1)]
    m.sciete("Szczeka", JAS, zuchwa, wieka="d")
    m.sciana("Szczeka", [(-2.6, 39.2, -14.6), (2.6, 39.2, -14.6), (4.1, 39.2, -12.8), (4.1, 39.2, -7.6), (-4.1, 39.2, -7.6), (-4.1, 39.2, -12.8)], USTA, n=(0, 1, 0))
    m.rura("Szczeka", JEZYK, [(0, 39.3, -8.4), (0, 39.7, -10.8), (0, 39.5, -13.2), (0, 39.2, -13.9)], [(.4, 1.6), (.55, 2.1), (.45, 1.9), (.1, 1.0)], ksztalt=KS, gora=(0, 1, 0))

    # uszy okrągłe, ciemne od środka z jasnym brzegiem
    m.sciete("UchoL", F2, [(50.6, 3.4, 2.0, 1.2, -9.4, -1.0), (54.0, 3.9, 2.1, 1.5, -10.1, -1.0), (56.8, 3.1, 1.8, 1.4, -10.4, -1.0), (58.2, 1.5, 1.2, .8, -10.5, -1.0)])
    u = Plotno(.25, 5, 15, 50, 60)
    u.maluj(JAS, u.el(10.1, 54.2, 2.9, 3.4, 2.4)).maluj(CIEMNY, u.el(10.1, 53.8, 2.0, 2.6, 2.4))
    m.naklej("UchoL", u, 0, na="UchoL", odsun=.12)

    # łapy: szare rękawy futra, ciemne dłonie z palcami
    X = -12.4
    m.sciete("RekaL", F, [(20.4, 3.3, 3.7, 1.6, X - .6, 0), (26.6, 3.8, 4.1, 1.8, X - .3, 0), (33.2, 3.7, 3.9, 1.8, X + .3, 0), (36.8, 2.4, 2.7, 1.2, X + 1.2, 0)])
    m.sciete("RekaL", CIEMNY, [(16.6, 2.7, 3.2, 1.3, X - .7, 0), (18.4, 3.7, 4.1, 1.7, X - .7, 0), (20.6, 3.6, 4.0, 1.7, X - .6, 0)])
    for z in (-2.3, 0, 2.3):
        m.rura("RekaL", CIEMNY, [(X - .7, 17.6, z), (X - .6, 15.6, z * 1.15), (X - .4, 14.2, z * 1.1)], [(1.05, 1.15), (.95, 1.05), (.35, .4)], ksztalt=KS, gora=(0, 0, -1))
    m.rura("RekaL", CIEMNY, [(X + 1.6, 19.4, -1.6), (X + 3.0, 17.8, -2.8), (X + 3.4, 16.4, -3.2)], [(1.0, 1.1), (.95, 1.0), (.35, .4)], ksztalt=KS, gora=(0, 0, -1))
    kolec(m, "RekaL", F2, (X - 2.6, 27.6, 1.8), (X - 5.4, 24.6, 3.4), (1.3, 1.5), gora=(0, 0, -1))
    m.sciete("NogaL", F, [(3.8, 3.9, 4.2, 1.8, -6.5, 0), (11.0, 4.5, 4.9, 2.1, -6.4, 0), (18.4, 5.0, 5.6, 2.4, -6.1, 0), (22.2, 3.4, 4.0, 1.7, -5.6, 0)])
    m.sciete("NogaL", CIEMNY, [(0, 4.4, 6.4, 2.2, -6.6, -1.8), (1.4, 4.6, 6.7, 2.3, -6.6, -1.9), (3.4, 4.0, 5.2, 2.0, -6.6, -1.0), (4.8, 3.6, 4.0, 1.7, -6.5, -.2)])
    for x in (-8.3, -4.9):
        m.klocek("NogaL", NOS, x - .2, x + .2, .3, 2.6, -8.75, -8.0)
    m.odbij("UchoL", "RekaL", "NogaL")
    if nr == 1:  # naderwane ucho
        m.pola["UchoP"], m.wiel["UchoP"], m.fas["UchoP"] = {}, [], []
        m.sciete("UchoP", F2, [(50.6, 3.4, 2.0, 1.2, 9.4, -1.0), (53.2, 3.8, 2.1, 1.5, 10.0, -1.0), (54.6, 3.4, 1.9, 1.4, 9.8, -1.0)])
        kolec(m, "UchoP", F2, (8.2, 54.2, -1.0), (7.4, 58.0, -1.0), (1.5, 1.7), gora=(0, 0, -1))
        kolec(m, "UchoP", F2, (11.8, 54.0, -1.0), (13.4, 56.2, -1.0), (1.2, 1.3), gora=(0, 0, -1))
        u = Plotno(.25, -15, -5, 50, 60)
        u.maluj(JAS, u.el(-9.9, 52.4, 2.7, 1.9, 2.4)).maluj(CIEMNY, u.el(-9.9, 52.2, 1.9, 1.4, 2.4))
        m.naklej("UchoP", u, 0, na="UchoP", odsun=.12)

    # ogon w pasy, zadarty w bok, żeby było go widać zza brzucha
    og = [(0, 21.0, 7.0), (-1.0, 19.6, 10.6), (-3.4, 19.8, 14.6), (-7.0, 22.4, 17.6), (-11.0, 27.0, 18.8), (-14.0, 32.4, 18.4), (-15.4, 37.0, 17.0)]
    m.rura("Ogon", lambda i, j: (F, CIEMNY, F, CIEMNY, F, CIEMNY)[i], og, [(3.0, 3.0), (4.4, 4.4), (5.1, 5.1), (5.2, 5.2), (4.9, 4.9), (4.0, 4.0), (.5, .5)], ksztalt=KS, gora=(0, 1, .2))

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, OY, -10.5), stale=True)
        twarz(m, n)

    if nr == 1:  # źdźbło trawy w kąciku pyska
        m.rura("Glowa", lambda i, j: ("7DBB3C", "7DBB3C", "A9D85A", "C6E88A")[i], [(3.6, 40.6, -13.0), (6.0, 40.8, -16.4), (8.6, 42.2, -19.2), (10.4, 44.4, -20.8), (11.2, 46.8, -21.2)], [(.35, .35), (.35, .35), (.4, .4), (.9, .7), (.05, .05)], ksztalt=KS)
    elif nr == 2:  # kapelusz od deszczu
        m.warstwa("Glowa@kapelusz")
        kb = lambda x, y, z: "FFC93A" if y < 54.6 else "FFDE5E"
        m.sciete("Glowa@kapelusz", kb, [(52.2, 14.8, 11.8, 5.0, 0, -.6), (53.0, 14.6, 11.6, 5.0, 0, -.8), (54.6, 10.4, 8.6, 3.8, 0, -1.2), (59.6, 8.0, 6.8, 3.0, 0, -1.0), (61.4, 4.6, 4.2, 1.9, 0, -.8)])
        m.opaska("Glowa@kapelusz", "E09A1E", [(54.6, 10.4, 8.6, 3.8, 0, -1.2), (59.6, 8.0, 6.8, 3.0, 0, -1.0)], 54.8, 56.8, .35)
    elif nr == 3:  # plaster na nosie
        for a in (32, -32):
            m.kloc("Glowa", "F6CFA0", (0, 45.6, -13.4), (6.6, 1.7, .5), (-52, 0, a))
    elif nr == 4:  # kwiatek za uchem
        c = (12.6, 51.4, -7.4)
        for i in range(6):
            a = math.pi * i / 3
            m.kloc("Glowa", "FFFFFF", (c[0] + 1.9 * math.cos(a), c[1] + 1.9 * math.sin(a), c[2]), (1.9, 1.9, .7), (0, 0, i * 60 + 45))
        m.kloc("Glowa", "FFCC30", (c[0], c[1], c[2] - .4), (1.9, 1.9, 1.0), (0, 0, 45))
    elif nr == 5:  # gogle na czole
        m.opaska("Glowa", "2A2F78", LEB, 50.6, 52.8, .55)
        for s in (-1, 1):
            m.rura("Glowa", lambda i, j: ("4157B4", "4157B4")[i], [(s * 4.4, 52.0, -8.2), (s * 4.5, 52.4, -11.0), (s * 4.5, 52.5, -11.6)], [(3.4, 3.8), (3.4, 3.8), (3.0, 3.4)], ksztalt=KS, gora=(0, 1, 0))
            m.kloc("Glowa", "7FE0F0", (s * 4.5, 52.5, -11.6), (5.0, 4.4, .5))
            m.kloc("Glowa", "E8FBFF", (s * 4.5 + 1.2, 53.4, -11.9), (1.4, 1.1, .3))
    return m


if __name__ == "__main__":
    for nr in range(1, 6):
        zapisz6(szop(nr), "kal_szop%d" % nr, wys=5.2, kod="szopy")
