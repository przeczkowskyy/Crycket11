# -*- coding: utf-8 -*-
"""kos_tygrys: Nebula Tiger z gry (`tygrys`: fioletowa mgławica, okrągłe uszy z pomarańczowym środkiem, złota gwiazda na czole, turkusowe pręgi, złoty pierścień z planetami). Duża i spokojna: do uszu 11,8 studa, pod brzuchem 2,9 studa wolnego, więc mały (2,2) przechodzi jej między łapami.
python -B swiat/film_anime/odc5/obsada/tygrys.py → kos_tygrys.luau

KOŚCI: Tulow (staw w biodrach), Szyja, Glowa, Szczeka, UchoL, UchoP, NogaL1, NogaL2, StopaL (przód) i P, TylL1, TylL2, StopaTL (tył) i P, Ogon1, Ogon2, Ogon3, Kula, Pierscien, Planety, Mina_*.
Łapy stoją na ziemi same (o.schyl, o.klek, o.chod): dobiera je A.lalka z ../aktorzy_obsada5.luau.txt."""
from pomoc5 import *  # noqa: F401,F403

K = .2
IND, MG1, MG2, MG3, KREM, KREM_C = "543CA0", "7A46C4", "B052CC", "F47CCC", "FCE4D4", "E8C4C0"
CYJ, CYJ_C, ZL, ZL_C, ZL_J = "3CE6FF", "26B4DC", "FFCC3C", "E89A28", "FFE884"
OKO, TECZA, TECZA_J, POWIEKA, UCHO = "1C1440", "9A52F4", "D8A4FF", "6A3CB4", "FFA878"
NOS, USTA, JEZYK, ROZ = "4A2240", "5E1236", "FF7F9C", "FF8CB4"
MINY = ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "zamkniete", "pol", "usmiech", "szok", "zaciecie")
OX, OY = 6.7, 43.0
GLOWA = [(31.8, 8.2, 7.2, 3.2, 0, -15), (33.8, 11.6, 9.8, 4.3, 0, -15), (40, 13.2, 11.2, 5.0, 0, -15), (48, 12.9, 10.9, 4.9, 0, -15), (51.6, 10.8, 9.2, 4.1, 0, -15), (52.8, 8.4, 7.2, 3.2, 0, -15)]
TUL = [(14.4, 7.4, 14.2, 4.0, 0, 5.5), (16.8, 9.8, 17.0, 5.2, 0, 5.5), (23.4, 10.6, 18.6, 6.0, 0, 5.5), (28.8, 9.4, 17.0, 5.2, 0, 5.8), (31.2, 6.2, 13.0, 3.6, 0, 6.2)]


def los(a, b, c=0):
    v = math.sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453
    return v - math.floor(v)


def mgla(gwiazdy=True, dz=0):
    """barwa mgławicy: ciemna u góry, w dole i na piersi różowieje plamami; gdzieniegdzie gwiazda z jednej kostki"""
    def f(x, y, z):
        if gwiazdy and los(math.floor(x), math.floor(y), math.floor(z)) > .9935:
            return "FFFFFF"
        v = math.sin(.23 * x + 1.7) * math.cos(.19 * z + .3) + .8 * math.sin(.27 * y + .16 * z + .6) - .055 * (y - 24 - dz) - .012 * z
        return IND if v < .15 else MG1 if v < .95 else MG2 if v < 1.55 else MG3
    return f


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.25, -13, 13, 35.5, 50)
    for s in (-1, 1):
        x, y = s * OX, OY
        if n == "zamkniete":
            rzesa(p, p.luk(x, y + 1.0, 3.1, 2.4, 198, 342), 1.15, OKO)
            p.maluj(OKO, p.lin([(x + s * 2.9, y + .3), (x + s * 4.2, y + 1.2)], [.8, .35]))
            continue
        if n == "usmiech":
            rzesa(p, p.luk(x, y - 1.6, 3.1, 3.0, 12, 168), 1.2, OKO)
            continue
        if n == "szok":
            p.maluj(OKO, p.el(x, y, 3.6, 4.2, 2.4)).maluj(BIALY, p.el(x, y, 3.0, 3.6, 2.4)).maluj(TECZA, p.el(x, y - .1, 1.3, 1.6)).maluj(OKO, p.el(x, y - .1, .7, .9))
            continue
        dx, dy = dict(w_gore=(0, 1.0), w_dol=(0, -1.0), w_lewo=(1.0, 0), w_prawo=(-1.0, 0)).get(n, (0, 0))
        ob = p.el(x, y, 3.3, 3.9, 2.8)
        w = p.el(x, y, 2.75, 3.35, 2.8)
        p.maluj(OKO, ob).maluj(TECZA, w).maluj(TECZA_J, w & p.pas(y1=y - 1.5 + dy * .4)).maluj(OKO, p.el(x + dx, y + .1 + dy, 1.55, 2.3) & w)
        p.maluj(BIALY, (p.el(x + dx - 1.0, y + dy + 1.0, .95, 1.05, 3) | p.el(x + dx + 1.0, y + dy - 1.1, .45, .5)) & w)
        lp, wn = dict(pol=(-.6, 0), zaciecie=(1.6, 1.4), w_gore=(2.9, -.1), w_dol=(.7, 0)).get(n, (1.35, -.2))  # wysokość powieki i o ile niżej schodzi przy nosie
        brzeg = [(x - s * 3.6, y + lp - wn), (x + s * 3.6, y + lp - .1)]
        p.maluj(POWIEKA, ob & p.wiel([brzeg[0], brzeg[1], (x + s * 3.6, y + 5), (x - s * 3.6, y + 5)]))
        p.maluj(OKO, p.lin(brzeg, .85) & p.el(x, y, 3.6, 4.2, 2.8))
        p.maluj(OKO, p.lin([(x + s * 3.0, y + lp), (x + s * 4.5, y + lp + 1.0)], [.95, .35]) | p.lin([(x + s * 3.1, y + lp - 1.0), (x + s * 4.3, y + lp - .4)], [.7, .3]))
    for s in (-1, 1):
        p.maluj(ROZ, p.el(s * 9.6, 38.2, 1.7, .95))
    m.naklej(k, p, 0, na="Glowa", odsun=.12)
    if n in ("szok", "zaciecie", "usmiech"):
        yb, kat = dict(szok=(49.0, -12), zaciecie=(47.0, 16), usmiech=(47.6, -6))[n]
        for s in (-1, 1):
            c, pkt = math.radians(kat), []
            for f in (-1, 0, 1):
                u = f * 2.0
                X, Y = OX + u * math.cos(c), yb + u * math.sin(c) + .4 * (1 - f * f)
                pkt.append((-s * X, Y, m.przod(GLOWA, X, Y) - .4))
            m.rura(k, MG3, pkt, [(.45, .4), (.6, .4), (.32, .4)], ksztalt=KS, gora=(0, 1, 0))


def tygrys():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 23, 15)).kosc("Szyja", "Tulow", st(0, 28.5, -6.5)).kosc("Glowa", "Szyja", st(0, 37, -13)).kosc("Szczeka", "Glowa", st(0, 35.4, -24.6))
    m.kosc("Ogon1", "Tulow", st(0, 28.5, 23)).kosc("Ogon2", "Ogon1", st(0, 31.4, 31.6)).kosc("Ogon3", "Ogon2", st(0, 40.6, 34)).kosc("Kula", "Ogon3", st(0, 47.6, 33.2))
    m.kosc("Pierscien", "Tulow", st(0, 22.6, 5)).kosc("Planety", "Pierscien", st(0, 22.6, 5))
    m.pary(("Ucho#", "Glowa", st(9.4, 50.6, -14)), ("Noga#1", "Tulow", st(8, 25, -6)), ("Noga#2", "Noga#1", st(8.4, 14.5, -4.6)), ("Stopa#", "Noga#2", st(8.4, 3.6, -6.4)),
           ("Tyl#1", "Tulow", st(8, 25, 17)), ("Tyl#2", "Tyl#1", st(8.6, 14, 14.4)), ("StopaT#", "Tyl#2", st(8.6, 3.6, 18)))
    m.warstwa("Glowa@pysk")

    # tułów i szyja
    m.sciete("Tulow", mgla(), TUL, px=1)
    for i, z in enumerate((-3.5, 4.0, 11.5, 18.6)):
        for s in (-1, 1):
            h = (0, 1.2, 1.0, -.4)[i]
            m.rura("Tulow", CYJ if i % 2 == 0 else CYJ_C, [(s * 10.9, 18.6 - h, z), (s * 11.1, 23.6, z + .5), (s * 10.0, 28.8, z + .5), (s * 6.4, 31.2, z + .2), (s * 2.6, 31.9, z)], [(.3, .3), (1.25, .55), (1.3, .55), (1.0, .5), (.25, .3)], ksztalt=KS, gora=(0, 0, 1))
    m.rura("Szyja", lambda i, j: (MG1, IND)[(i + j) % 2] if j not in (3,) else MG2, [(0, 23.5, -6.5), (0, 29.0, -8.6), (0, 34.5, -12.6), (0, 38.5, -14.5)], [(6.2, 8.0), (6.8, 8.2), (6.8, 7.8), (6.2, 7.2)], ksztalt=KS, gora=(0, 0, 1))

    # głowa: duża kostka, uszy, gwiazda na czole, po trzy pręgi na policzkach
    m.sciete("Glowa", mgla(dz=18), GLOWA, px=1)
    for dx, dy in ((0, 0),):
        z = m.przod(GLOWA, 0, 48) - .1
        gwiazda4(m, "Glowa", (0, 48.2, z - .2), 3.5, (0, 0, -1), gr=1.2, barwy=(ZL, ZL_C))
    for s in (-1, 1):
        for y, dl, x in ((37.4, 6.4, 12.9), (41.8, 8.0, 13.3), (46.2, 6.6, 13.1)):
            m.kloc("Glowa", CYJ, (s * x, y, -17.5 + dl * .12), (1.3, 2.0, dl), (0, 0, 0))
    m.sciete("UchoL", IND, [(49.6, 3.3, 1.7, 1.0, -9.6, -14), (51.4, 4.3, 2.1, 1.3, -9.9, -14), (56.6, 4.2, 2.0, 1.5, -10.3, -14), (58.8, 2.7, 1.4, 1.1, -10.3, -14)])
    m.sciete("UchoL", UCHO, [(51.2, 2.0, .7, .7, -9.9, -15.7), (52.6, 2.8, .8, .9, -10.0, -15.8), (55.8, 2.6, .8, 1.0, -10.2, -15.7), (57.2, 1.4, .6, .6, -10.2, -15.4)])
    m.sciete("Glowa@pysk", KREM, [(34.4, 4.6, 2.2, 1.4, 0, -26.8), (35.8, 5.7, 3.2, 2.0, 0, -27.0), (38.4, 5.2, 2.9, 1.8, 0, -26.8), (40.2, 3.4, 1.9, 1.1, 0, -26.4)])
    m.sciete("Glowa@pysk", NOS, [(37.9, .9, .7, .35, 0, -29.8), (38.7, 1.9, 1.1, .6, 0, -29.6), (40.0, 2.1, 1.1, .6, 0, -29.2), (40.6, 1.3, .8, .4, 0, -28.8)])
    m.klocek("Glowa@pysk", NOS, -.28, .28, 34.6, 38.0, -30.35, -29.6)
    m.klocek("Glowa@pysk", USTA, -3.4, 3.4, 33.6, 34.5, -28.4, -25.4)
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 34.2 else KREM_C, [(32.4, 3.0, 1.7, 1.0, 0, -26.4), (33.2, 4.2, 2.4, 1.5, 0, -26.7), (34.3, 4.5, 2.7, 1.6, 0, -26.8)])
    m.sciete("Szczeka", JEZYK, [(34.25, 2.6, 1.8, .9, 0, -26.9), (34.6, 2.3, 1.6, .8, 0, -26.9)], wieka="g")

    # łapy: przednie zgina łokieć w tył, tylne kolano w przód; turkusowa opaska, różowe stopy
    nk = mgla(gwiazdy=False, dz=-2)
    m.sciete("NogaL1", nk, [(13.0, 4.2, 4.3, 1.5, -8.4, -4.7), (17.5, 4.8, 5.0, 1.8, -8.4, -5.2), (24, 5.0, 5.6, 1.9, -8.0, -5.8), (28.0, 3.4, 4.0, 1.3, -7.0, -5.8)], px=1)
    m.sciete("TylL1", nk, [(12.6, 4.2, 4.6, 1.6, -8.6, 14.6), (17.5, 5.2, 6.6, 2.1, -8.4, 16.2), (24, 5.2, 7.4, 2.2, -7.9, 17.0), (28.4, 3.4, 5.4, 1.5, -7.0, 17.2)], px=1)
    for k2, st_, x, dz, B in (("NogaL2", "StopaL", -8.4, 0, [(2.6, 3.7, 3.9, 1.3, -8.4, -6.4), (8.4, 3.8, 3.9, 1.4, -8.4, -5.8), (15.2, 4.3, 4.4, 1.5, -8.4, -4.6)]), ("TylL2", "StopaTL", -8.6, 24.4, [(2.6, 3.6, 3.8, 1.3, -8.6, 18.0), (8.4, 3.6, 3.8, 1.3, -8.6, 17.0), (15.0, 4.3, 4.8, 1.6, -8.6, 14.6)])):
        m.sciete(k2, MG1, B)
        m.opaska(k2, CYJ, B, 6.0, 8.2, .5)
        z = -7.6 + dz
        m.sciete(st_, lambda px_, y, z_: MG2 if y < .9 else MG3, [(0, 4.3, 5.2, 1.7, x, z), (1.2, 5.1, 6.2, 2.1, x, z - .2), (3.4, 4.8, 5.5, 1.9, x, z + .2), (4.8, 3.5, 4.0, 1.4, x, z + .8)])
        for d in (-1.7, 1.7):
            m.klocek(st_, MG2, x + d - .22, x + d + .22, .9, 3.3, z - 6.6, z - 5.6)
    m.odbij("UchoL", "NogaL1", "NogaL2", "StopaL", "TylL1", "TylL2", "StopaTL")

    # ogon do góry, na końcu turkusowa kostka
    m.rura("Ogon1", MG1, [(0, 28.0, 21.5), (0, 28.6, 26.4), (0, 31.6, 31.8)], [(2.7, 2.7), (2.5, 2.5), (2.4, 2.4)], ksztalt=KS, gora=(1, 0, 0))
    m.rura("Ogon2", lambda i, j: CYJ if i == 1 else IND, [(0, 31.0, 31.4), (0, 34.6, 33.4), (0, 36.8, 33.8), (0, 41.0, 34.0)], [(2.4, 2.4)] * 4, ksztalt=KS, gora=(1, 0, 0))
    m.rura("Ogon3", IND, [(0, 40.2, 34.0), (0, 48.4, 33.2)], [(2.4, 2.4), (2.4, 2.4)], ksztalt=KS, gora=(1, 0, 0))
    m.sciete("Kula", CYJ, [(46.8, 3.0, 3.0, 1.0, 0, 33.2), (47.8, 4.1, 4.1, 1.4, 0, 33.2), (53.2, 4.1, 4.1, 1.4, 0, 33.2), (54.4, 3.0, 3.0, 1.0, 0, 33.2)])

    # pierścień (przodem niżej, jak w grze) i trzy planety
    R, P0 = 21.0, np.array((0, 22.6, 5.0))
    a, b = math.radians(-11), math.radians(5)  # pochylenie w przód i na bok; te same liczby ma sterowanie planetami
    def na_kole(t, r=R, h=0.0):
        x, y, z = r * math.sin(t), h, -r * math.cos(t)
        y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
        x, y = x * math.cos(b) - y * math.sin(b), x * math.sin(b) + y * math.cos(b)
        return tuple(P0 + (x, y, z))
    norm = tuple(np.array(na_kole(0, 0, 1.0)) - P0)
    n = 32
    m.rura("Pierscien", lambda i, j: ZL_C if i % 8 == 0 else ZL, [na_kole(2 * math.pi * i / n) for i in range(n)], [(.6, 1.7)] * n, zamknij=True, ksztalt=KS, gora=norm)
    for t, r, bw in ((38, 3.2, "FF8CC8"), (152, 4.3, "50E4B4"), (268, 2.7, "4C8CFC")):
        kulka(m, "Planety", bw, na_kole(math.radians(t)), r, boki=10, pas=6)

    for q in MINY:
        m.kosc("Mina_" + q, "Glowa", st(0, OY, -25.5), stale=True)
        twarz(m, q)
    return m


if __name__ == "__main__":
    zapisz5(tygrys(), "kos_tygrys", wys=11.8, kod="tygrys")
