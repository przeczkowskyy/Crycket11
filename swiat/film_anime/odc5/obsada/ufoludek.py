# -*- coding: utf-8 -*-
"""kos_ufoludek: Blobby Alien z gry (`ufoludek`: zielona galaretka z czułkiem, biały skafander z ekranikami, kołnierz jak spodek), bramkarz kosmicznej drużyny. Tu kołnierz jest prawdziwym latającym spodkiem. Od stóp do kulki 3,3 studa; unosi go scena.
python -B swiat/film_anime/odc5/obsada/ufoludek.py → kos_ufoludek.luau

KOŚCI: Tulow (skafander), Spodek (obraca się w lewo–prawo), DiodaLampki1 i DiodaLampki2 (co druga, do migania), Glowa, UchoL, UchoP, Czulek, Kulka, RekaL1, RekaL2, DlonL (łapki leżą na spodku) i P, NogaL1, NogaP1 (dyndają), PoliczekL, PoliczekP.
Buzia: Usta_w (uśmiech z gry), Usta_dziubek (pełna), Usta_krzywe; Szczeka to otwarta buzia: im niżej (−30), tym większa. Czarna dziura: Warga, DiodaDziura, DiodaWir (kręci się przechyłem). Dobiera je A.lalka z ../aktorzy_obsada5.luau.txt (o.dziura, o.policzki)."""
from pomoc5 import *  # noqa: F401,F403

K = .08
GAL, GAL_C, GAL_J, GAL_JJ = "86F08A", "4FC46C", "B4FFA8", "DCFFD0"
BIEL, BIEL_C, BIEL_J, SZYBA, SZYBA_C = "F6F1FF", "CBBDEE", "FFFFFF", "5CD0FF", "2E93E0"
OKO, OKO_D, ROZ, NOS = "1C1536", "3E8C78", "FF93B4", "5A2A3C"
USTA, JEZYK = "5E1236", "FF7F9C"
MINY = ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "szok", "usmiech", "przelyk", "pelny", "niepewna", "pol", "zamkniete")
LEB = [(14.4, 7.6, 6.8, 3.0), (16.4, 10.0, 8.9, 3.8), (19.6, 10.8, 9.6, 4.1), (25.6, 10.5, 9.3, 4.0), (29.6, 8.8, 7.8, 3.4), (31.8, 5.8, 5.2, 2.3), (32.6, 3.2, 2.9, 1.3)]
OX, OY = 4.7, 24.6


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -10.8, 10.8, 16.4, 31)
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d
        if n not in ("pelny",):
            p.maluj(ROZ, p.el(s * 7.6, 20.7, 1.55, .85))
        if n == "przelyk":
            rz = [(wn(-2.0), y + 1.6), (wn(1.5), y), (wn(-2.0), y - 1.6)]
            p.maluj(OKO, p.lin(rz, [.7, 1.1, .7]))
            continue
        if n == "usmiech":
            rzesa(p, p.luk(x, y - 1.2, 2.2, 2.3, 10, 170), 1.0, OKO)
            continue
        if n == "zamkniete":
            rzesa(p, p.luk(x, y + .5, 2.2, 1.7, 195, 345), .9, OKO)
            continue
        if n == "pelny":  # policzki wypychają oczy od dołu
            w = p.el(x, y + .7, 2.3, 2.8, 3.0) & p.pas(y0=y + .1)
            p.maluj(OKO, w | p.lin(p.luk(x, y - 1.2, 2.5, 1.5, 20, 160), .6)).maluj(BIALY, p.el(x - .75, y + 2.0, .75, .7) & w)
            continue
        if n == "szok":
            p.maluj(OKO, p.el(x, y, 2.75, 3.4, 2.4)).maluj(BIALY, p.el(x, y, 2.3, 2.95, 2.4)).maluj(OKO, p.el(x, y - .1, .75, 1.0))
            continue
        dx, dy = dict(w_gore=(0, .9), w_dol=(0, -.9), w_lewo=(.8, 0), w_prawo=(-.8, 0), niepewna=(1.0, .1)).get(n, (0, 0))
        w = p.el(x + dx, y + dy, 2.2, 2.95, 3.2)  # prostokątne oczy z gry, tylko z zaokrąglonymi rogami
        p.maluj(OKO, w)
        p.maluj(OKO_D, w & p.pas(y1=y + dy - 1.3) & p.el(x + dx, y + dy - 1.0, 1.75, 1.7, 2.4)).maluj("8CF0B0", p.el(x + dx + .2, y + dy - 2.05, .8, .38))
        p.maluj(BIALY, p.el(x + dx - .75, y + dy + 1.35, .92, 1.0, 3) | p.el(x + dx + .85, y + dy - .35, .36, .42))
        if n == "pol":
            p.usun(p.el(x, y, 2.5, 3.2, 3.2) & p.pas(y0=y + .1)).maluj(OKO, p.lin([(x - 2.3, y + .15), (x + 2.3, y + .15)], .6))
    if n in ("niepewna", "szok"):  # kropla potu
        kr = p.el(-8.6, 27.4, .95, 1.05) | p.wiel([(-9.45, 27.8), (-7.75, 27.8), (-8.4, 29.7)])
        p.maluj(WODA_C, kr).maluj(WODA, kr & p.el(-8.5, 27.55, .68, 1.6)).maluj(BIALY, p.el(-8.85, 27.7, .25, .36))
    m.naklej(k, p, 0, na="Glowa", odsun=.14)
    if n not in ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "pol", "zamkniete"):  # małe brwi tylko do silnych min
        yb, kat, luk = dict(szok=(29.4, -14, .4), usmiech=(28.4, -4, .5), przelyk=(27.6, 18, 0), pelny=(28.9, -18, .3), niepewna=(28.9, -18, .3))[n]
        for s in (-1, 1):
            c, pkt = math.radians(kat), []
            for f in (-1, 0, 1):
                u, v = f * 1.4, luk * (1 - f * f)
                X, Y = OX + u * math.cos(c) - v * math.sin(c), yb + u * math.sin(c) + v * math.cos(c)
                pkt.append((-s * X, Y, m.przod(LEB, X, Y) - .3))
            m.rura(k, GAL_C, pkt, [(.32, .3), (.42, .3), (.25, .3)], ksztalt=KS, gora=(0, 1, 0))


def ufoludek():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 8, 0)).kosc("Spodek", "Tulow", st(0, 13, 0)).kosc("DiodaLampki1", "Spodek", st(0, 13, 0)).kosc("DiodaLampki2", "Spodek", st(0, 13, 0)).kosc("Glowa", "Tulow", st(0, 15.6, 0))
    m.kosc("Czulek", "Glowa", st(0, 32.0, 0)).kosc("Kulka", "Czulek", st(.6, 37.2, 0)).kosc("Szczeka", "Glowa", st(0, 20.6, -9.6))
    m.pary(("Ucho#", "Glowa", st(10.4, 25.0, .6)), ("Reka#1", "Tulow", st(9.4, 18.0, -3.0)), ("Reka#2", "Reka#1", st(12.4, 17.6, -5.0)), ("Dlon#", "Reka#2", st(12.0, 17.0, -8.4)), ("Noga#1", "Tulow", st(3.5, 6.0, 0)), ("Policzek#", "Glowa", st(7.6, 20.2, -5.6)))

    # skafander: panel z dwoma ekranikami i złoty guzik
    m.sciete("Tulow", BIEL, [(4.4, 4.4, 3.9, 1.8), (6.0, 6.6, 5.8, 2.6), (9.4, 7.2, 6.3, 2.8), (12.4, 6.6, 5.8, 2.5)])
    m.sciete("Tulow", BIEL_J, [(5.4, 3.5, .9, .3, 0, -6.5), (5.9, 3.9, 1.2, .4, 0, -6.6), (9.6, 3.9, 1.2, .4, 0, -6.8), (10.1, 3.5, .9, .3, 0, -6.7)])
    for s in (-1, 1):
        m.klocek("Tulow", SZYBA, s * 1.55 - 1.3, s * 1.55 + 1.3, 6.5, 9.0, -8.25, -7.6)
        m.klocek("Tulow", SZYBA_C, s * 1.55 - 1.3, s * 1.55 + 1.3, 6.5, 7.1, -8.3, -7.6)
    m.sciete("Tulow", ZLOTO, [(8.7, .7, .6, .25, -5.2, -5.6), (10.1, .7, .6, .25, -5.2, -5.6)])

    # spodek: biały talerz z rzędem lampek
    m.obrotowa("Spodek", lambda i, j: (BIEL_C, BIEL_C, BIEL, BIEL_J, BIEL_J, BIEL)[j], [(10.4, 7.2), (12.0, 13.6), (12.9, 17.2), (14.2, 17.2), (15.0, 14.4), (15.9, 9.4), (15.9, 8.2)], boki=16)
    for i in range(16):
        a = 2 * math.pi * (i + .5) / 16
        for q in [(17.0 * math.sin(a), -17.0 * math.cos(a))]:
            m.kloc("DiodaLampki%d" % (1 + i % 2), ("FFD83C", "3CE6FF")[i % 2], (q[0], 13.55, q[1]), (1.7, 1.0, .9), (0, -math.degrees(a), 0))

    # głowa: kropla galaretki; jaśniejszy wierzch, uszka, czułek z kulką
    m.sciete("Glowa", GAL, LEB)
    for z in ("UchoL",):
        m.sciete(z, GAL, [(22.6, 1.0, 1.4, .5, -11.6, .4), (23.4, 1.7, 2.0, .7, -11.6, .4), (26.4, 1.7, 2.0, .7, -11.7, .4), (27.2, 1.0, 1.4, .5, -11.7, .4)])
    m.rura("Czulek", GAL, [(0, 31.8, 0), (-.2, 34.2, 0), (.6, 37.4, 0)], [(1.3, 1.3), (.95, .95), (.9, .9)], ksztalt=KS, gora=(0, 0, 1))
    m.sciete("Kulka", GAL_J, [(36.8, 1.5, 1.5, .6, .6, 0), (37.8, 2.4, 2.4, .9, .6, 0), (40.2, 2.4, 2.4, .9, .6, 0), (41.2, 1.5, 1.5, .6, .6, 0)])

    # łapki leżą na brzegu spodka, nóżki dyndają pod spodem
    m.rura("RekaL1", GAL, [(-9.0, 18.1, -2.6), (-10.8, 18.2, -3.8), (-12.5, 17.6, -5.1)], [(1.5, 1.5), (1.5, 1.5), (1.35, 1.35)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("RekaL2", GAL, [(-12.4, 17.6, -4.9), (-12.4, 17.3, -6.8), (-12.0, 17.0, -8.6)], [(1.35, 1.35), (1.3, 1.35), (1.2, 1.25)], ksztalt=KS, gora=(0, 1, 0))
    m.sciete("DlonL", GAL_J, [(15.9, 1.2, 1.5, .5, -11.7, -9.6), (16.6, 1.8, 2.2, .8, -11.7, -9.7), (17.8, 1.7, 2.1, .8, -11.7, -9.6), (18.5, 1.0, 1.3, .5, -11.7, -9.4)])
    m.sciete("NogaL1", GAL, [(0, 1.9, 2.5, .8, -3.6, -.8), (.8, 2.4, 3.0, 1.0, -3.6, -.8), (2.0, 2.2, 2.6, .9, -3.6, -.5), (4.6, 1.7, 1.8, .7, -3.5, 0), (6.4, 1.5, 1.6, .6, -3.5, 0)])
    # policzki: rosną skalą kości, na każdym rumieniec
    kulka(m, "PoliczekL", GAL_J, (-7.6, 20.2, -5.6), 6.0, boki=16, pas=7)
    kolo(m, "PoliczekL", ROZ, (-8.6, 19.6), 1.9, -11.45, -1, 14)
    m.odbij("UchoL", "RekaL1", "RekaL2", "DlonL", "NogaL1", "PoliczekL")

    # buzia
    for n in ("w", "dziubek", "krzywe"):
        k = "Usta_" + n
        m.kosc(k, "Glowa", st(0, 20.6, -9.6), stale=True)
        p = Plotno(.15, -3.4, 3.4, 18.4, 22.6)
        if n == "w":
            p.maluj(NOS, p.el(0, 21.6, .85, .5) | p.wiel([(-.75, 21.5), (.75, 21.5), (0, 20.7)]))
            p.maluj(NOS, p.lin(p.luk(-1.0, 20.55, 1.0, .85, 180, 360), .42) | p.lin(p.luk(1.0, 20.55, 1.0, .85, 180, 360), .42) | p.lin([(0, 20.9), (0, 20.5)], .42))
        elif n == "dziubek":  # zaciśnięte usta z fałdkami
            p.maluj(NOS, p.el(0, 20.4, 1.0, .85)).maluj(GAL_C, p.el(0, 20.4, .55, .42))
            for d in (-1, 1):
                p.maluj(NOS, p.lin([(d * 1.35, 20.4 + .9), (d * 1.85, 20.4 + 1.3)], .3) | p.lin([(d * 1.35, 20.4 - .9), (d * 1.85, 20.4 - 1.3)], .3) | p.lin([(d * 1.6, 20.4), (d * 2.3, 20.4)], .3))
        else:
            p.maluj(NOS, p.lin([(-1.9, 20.3), (-1.0, 20.85), (0, 20.25), (1.0, 20.85), (1.9, 20.3)], .42))
        m.naklej(k, p, 0, na="Glowa", odsun=.15)
    p = Plotno(.15, -3.4, 3.4, 18.0, 23.2)
    p.maluj(NOS, p.el(0, 20.6, 1.9, 1.75)).maluj(USTA, p.el(0, 20.6, 1.55, 1.4)).maluj(JEZYK, p.el(0, 19.75, 1.15, .7) & p.el(0, 20.6, 1.55, 1.4))
    m.naklej("Szczeka", p, 0, na="Glowa", odsun=.16)

    # czarna dziura: przy skali 1 zajmuje całą twarz; warga, czerń, trzy ramiona wiru
    D = (0, 21.6)
    for n in ("Warga", "DiodaDziura", "DiodaWir"):
        m.kosc(n, "Glowa", st(*D, -9.8))
    R = 8.4
    walec_z(m, "Warga", GAL_C, D, R + 1.5, -10.7, -9.5, 28, GAL_J, GAL_C, r0=R - .6)
    kolo(m, "DiodaDziura", "07030F", D, R, -10.35, -1, 28)
    kolo(m, "DiodaWir", lambda i: ("6A3BE8", "8A5BFF")[i % 2], D, R, -10.45, -1, 28, R * .9)
    for a in range(3):
        n = 26
        for i in range(n):
            f0, f1 = i / n, (i + 1) / n
            pk = lambda f, d: ((lambda r, t: (D[0] + r * math.cos(t), D[1] + r * math.sin(t), -10.5 - .004 * a))(R * (.93 - .74 * f) + d * R * .15 * (1 - f) ** 1.3, 2 * math.pi * a / 3 + 4.4 * f))
            m.sciana("DiodaWir", [pk(f0, .5), pk(f1, .5), pk(f1, -.5), pk(f0, -.5)], (("3CE6FF", "FF7CDC", "B48CFF")[a] if f0 < .55 else ("1E8FC8", "B4489C", "7048C8")[a]), n=(0, 0, -1))

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, OY, -9.0), stale=True)
        twarz(m, n)
    return m


if __name__ == "__main__":
    zapisz5(ufoludek(), "kos_ufoludek", wys=3.3, kod="ufoludek")
