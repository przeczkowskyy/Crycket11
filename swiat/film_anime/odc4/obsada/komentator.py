# -*- coding: utf-8 -*-
"""komentator: kaczor z gry (`kaczka`: żółty sześcian głowy, czerwona opaska z supłem, blady czubek) w wielkich słuchawkach i muszce. Czubek głowy na 3,3 studa.
python -B swiat/film_anime/odc4/obsada/komentator.py → komentator.luau, pioro.luau (jedno żółte pióro, 0,5 studa, do sypania przy krzyku)

KOŚCI jak u gołębia, więc działają te same pozy: Tulow, Klatka, Glowa, Dziob (dolny; −24 mówi, −45 krzyczy na całe gardło), SkrzL1 (bark), SkrzL2 (łokieć, dłoń z lotek), tak samo P, NogaL1, NogaP1, Ogon,
oraz Czub (pióra na głowie), Wezel (supeł opaski, po stronie +X), Sluchawki (można je zsunąć na szyję: { 0, 0, 0, 0, −1.1, 0.1 }).
Miny: zwykla, krzyk (oczy zaciśnięte > <), panika (białe talerze, malutkie źrenice, pot), placz (dwa wodospady łez), w_gore, w_dol, zamkniete."""
from pomoc4 import *  # noqa: F401,F403

K = .085
ZOLTY, ZOLTY_C, ZOLTY_J = "FFF05A", "FFC93A", "FFF9D0"
DZIOB, DZIOB_C, DZIOB_J, USTA, JEZYK = "FF9230", "E06A18", "FFB562", "7A1330", "FF7F96"
OPASKA, OPASKA_C = "F0303E", "B51A33"
SLUCH, SLUCH_C, SLUCH_J, PAD, ZLOTO = "4A3BB8", "2C2178", "7D6CF0", "F6F2FF", "FFC83C"
OKO, TECZ, TECZ_J, BREW, RUMIEN = "1B1838", "8A3A12", "FFA63C", "4A2412", "FF9C9C"
LZA, LZA_J, LZA_C, BIALY = "7FD6FF", "E8FBFF", "3E9BE8", "FFFFFF"
MINY = ("zwykla", "krzyk", "panika", "placz", "w_gore", "w_dol", "zamkniete")
LEB = [(19.6, 4.4, 4.2, 1.8, 0, -.2), (21.4, 6.6, 5.9, 2.5, 0, -.5), (25.0, 7.7, 6.7, 2.7, 0, -.7), (31.0, 7.8, 6.8, 2.7, 0, -.7), (35.0, 7.4, 6.5, 2.6, 0, -.5), (37.6, 5.6, 5.0, 2.2, 0, -.2), (38.7, 3.0, 2.8, 1.2, 0, 0)]
OX, OY = 3.75, 29.3


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -9, 9, 19.4, 38)
    for s in (-1, 1):  # s: −1 lewa strona kadru
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę dzioba
        p.maluj(RUMIEN, p.el(s * 6.3, 25.0, 1.5, 1.0))
        if n == "krzyk":
            p.maluj(OKO, p.lin([(wn(-2.5), y + 2.2), (wn(1.7), y - .1), (wn(-2.5), y - 2.2)], [.75, 1.25, .75]))
        elif n == "placz":
            for dx, sz in ((0, 2.7),):  # wodospad od oka po brodę, na dole szerszy
                w = p.wiel([(wn(1.5), y - .4), (wn(-1.7), y - .4), (wn(-2.5), 21.0), (wn(-2.3), 19.4), (wn(1.1), 19.4), (wn(1.2), 23.0)])
                p.maluj(LZA_J, w).maluj(LZA, w & p.wiel([(wn(1.1), y - .4), (wn(-1.3), y - .4), (wn(-2.0), 19.4), (wn(.7), 19.4)]))
                p.maluj(LZA_J, w & p.wiel([(wn(.3), y - .4), (wn(-.3), y - .4), (wn(-.9), 19.4), (wn(-.2), 19.4)]))
            p.maluj(OKO, p.lin(p.luk(x, y - 1.2, 2.5, 2.0, 8, 172), [.4 + .75 * math.sin(math.pi * i / 24) for i in range(25)]))
            p.maluj(OKO, p.lin([(wn(-2.4), y - .8), (wn(-3.4), y - .5)], [.5, .2]))
        elif n == "zamkniete":
            p.maluj(OKO, p.lin(p.luk(x, y + .6, 2.3, 1.5, 190, 350), [.35 + .6 * math.sin(math.pi * i / 24) for i in range(25)]))
        elif n == "panika":
            p.maluj(OKO, p.el(x, y, 2.95, 3.35, 2.1)).maluj(BIALY, p.el(x, y, 2.5, 2.9, 2.1))
            p.maluj(OKO, p.el(wn(.35), y - .1, .62, .72))
        else:
            dy = dict(w_gore=1.0, w_dol=-.9).get(n, 0)
            obr = p.el(x, y, 2.45, 3.05, 2.2)
            p.maluj(OKO, obr)
            w = p.el(x, y, 2.05, 2.65, 2.2)
            if n in ("w_gore", "w_dol"):  # spojrzenie: widać białko z drugiej strony
                p.maluj("FFF4E2", w)
                w = w & p.el(x, y + dy, 1.75, 2.0, 2.1)
                p.maluj(OKO, w)
            p.maluj(TECZ, w & p.el(x, y - 1.1 + dy, 1.6, 1.5) & p.pas(y1=y - .3 + dy)).maluj(TECZ_J, w & p.el(x, y - 1.55 + dy, 1.05, .75))
            p.maluj(BIALY, (p.el(x - .75, y + 1.0 + dy * .7, .8, .85) | p.el(x + .85, y - .75 + dy * .7, .38, .4)) & p.el(x, y, 2.05, 2.65, 2.2))
    if n == "panika":  # sine czoło w kreski i kropla potu
        for i in range(5):
            x = -2.6 + i * 1.3
            p.maluj("6C8FE8", p.lin([(x + .5, 33.2), (x, 31.7 - .5 * (i % 2))], .32))
        q = p.el(6.7, 30.2, .95, 1.1) | p.wiel([(5.9, 30.7), (7.5, 30.7), (6.9, 32.9)])
        p.maluj(LZA_C, q).maluj(LZA, q & (p.el(6.7, 30.25, .7, .85) | p.wiel([(6.2, 30.8), (7.2, 30.8), (6.85, 32.2)]))).maluj(LZA_J, p.el(6.45, 30.3, .26, .4))
    m.naklej(k, p, 0, na="Glowa", odsun=.14)
    for s in (-1, 1):  # grube brwi na opasce, każda mina ma swoje: (wysokość, kąt: + opada do dzioba, łuk)
        yb, kat, luk = dict(zwykla=(33.6, -4, .5), krzyk=(33.0, 24, .1), panika=(34.5, -20, .5), placz=(33.2, -26, .3), w_gore=(34.3, -8, .7), w_dol=(33.0, 4, .3), zamkniete=(33.2, -6, .5))[n]
        c, pkt = math.radians(kat), []
        for f in (-1, -.5, 0, .5, 1):  # od dzioba na zewnątrz
            u, v = f * 2.2, luk * (1 - f * f)
            X, Y = OX + u * math.cos(c) - v * math.sin(c), yb + u * math.sin(c) + v * math.cos(c)
            pkt.append((-s * X, Y, m.przod(LEB, X, Y) - .75))
        m.rura(k, BREW, pkt, [(.62 * q, .4) for q in (.8, 1.1, 1.05, .9, .4)], ksztalt=KS, gora=(0, 1, 0))


def lotki(m, k, X, y):  # dłoń z czterech piór: trzy palce i kciuk
    m.sciete(k, ZOLTY, [(y + 1.5, .95, 1.9, .5, X, 0), (y + 3.2, 1.25, 2.4, .65, X, 0), (y + 5.4, 1.35, 2.1, .65, X, 0), (y + 7.0, 1.0, 1.5, .5, X, 0)])
    for z, y1, r in ((-1.55, .7, .8), (0, -.2, .88), (1.55, .3, .8)):
        m.rura(k, lambda i, j: (ZOLTY, ZOLTY, ZOLTY_J, ZOLTY_J)[i], [(X, y + 2.6, z * .7), (X, y + 1.6, z), (X - .05, y + y1 + .2, z * 1.2), (X - .1, y + y1 - 1.4, z * 1.35)], [(r * .8, r), (r * .9, r * 1.1), (r * .85, r * 1.05), (r * .3, r * .4)], ksztalt=KS, gora=(1, 0, 0))
    m.rura(k, ZOLTY, [(X + .1, y + 3.9, -1.5), (X + .2, y + 2.8, -2.9), (X + .25, y + 1.6, -3.5)], [(.7, .8), (.75, .85), (.3, .35)], ksztalt=KS, gora=(1, 0, 0))


def komentator():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 9.6, .5)).kosc("Klatka", "Tulow", st(0, 13.0, .2)).kosc("Glowa", "Klatka", st(0, 20.4, -.2)).kosc("Dziob", "Glowa", st(0, 24.9, -6.4))
    m.kosc("Czub", "Glowa", st(0, 37.6, -2.6)).kosc("Wezel", "Glowa", st(7.3, 34.8, 2.6)).kosc("Sluchawki", "Glowa", st(0, 29.0, .2))
    m.pary(("Skrz#1", "Klatka", st(6.5, 18.4, 0)), ("Skrz#2", "Skrz#1", st(7.5, 12.8, 0)), ("Noga#1", "Tulow", st(2.7, 7.6, .4)))
    m.kosc("Ogon", "Tulow", st(0, 9.4, 5.6))

    brzuch = lambda x, y, z: ZOLTY_J if z < -1.5 and (x / 4.3) ** 2 + ((y - 12.0) / 6.0) ** 2 < 1 else ZOLTY
    m.sciete("Tulow", brzuch, [(5.6, 3.0, 3.0, 1.3, 0, .8), (7.6, 5.5, 5.3, 2.3, 0, .6), (11.0, 6.7, 6.4, 2.8, 0, .3), (14.6, 5.4, 5.0, 2.2, 0, .1)], px=.25)
    m.sciete("Klatka", brzuch, [(11.2, 5.7, 5.3, 2.3, 0, .2), (13.2, 6.7, 6.2, 2.7, 0, .1), (16.6, 6.4, 5.9, 2.6, 0, -.1), (19.4, 4.9, 4.7, 2.0, 0, -.1), (21.2, 3.6, 3.6, 1.5, 0, -.2)], px=.25)
    kokarda(m, "Klatka", (0, 18.7, -6.2), 2.0, SLUCH_J, SLUCH_C, None, wstazki=False)

    # głowa: sześcian z gry o ściętych rogach, opaska z supłem, blady czubek
    m.sciete("Glowa", ZOLTY, LEB)
    m.opaska("Glowa", OPASKA, LEB, 33.6, 36.4, .55)
    kulka(m, "Wezel", OPASKA, (7.9, 34.9, 2.9), 1.15, boki=8, pas=4)
    m.rura("Wezel", lambda i, j: (OPASKA, OPASKA, OPASKA_C)[i], [(8.0, 35.1, 3.0), (10.0, 36.3, 4.4), (11.8, 36.2, 5.8), (13.2, 37.4, 6.8)], [(.7, .35), (1.15, .35), (1.3, .35), (1.45, .3)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Wezel", lambda i, j: (OPASKA, OPASKA_C, OPASKA_C)[i], [(8.0, 34.6, 3.0), (9.6, 33.0, 4.2), (10.6, 31.2, 5.4), (12.0, 29.6, 6.0)], [(.7, .35), (1.1, .35), (1.25, .35), (1.4, .3)], ksztalt=KS, gora=(0, 1, 0))
    for x, y1, z1, r in ((0, 6.6, -3.6, 1.6), (-2.2, 4.6, -2.8, 1.35), (2.2, 4.6, -2.8, 1.35)):
        m.rura("Czub", lambda i, j: (ZOLTY_J, ZOLTY_J, BIALY)[i], [(x * .6, 37.0, -2.0), (x, 37.4 + y1 * .45, -2.4), (x * 1.5, 37.4 + y1 * .78, -2.6 + z1 * .45), (x * 2.2, 37.4 + y1, -2.6 + z1)], [(r * .8, r * .8), (r, r), (r * .72, r * .75), (.06, .06)], ksztalt=KS, gora=(0, 0, 1))

    # dziób: szeroki, kaczy, z zadartym końcem; w środku ciemna czerwień i język
    gora = lambda i, j: USTA if j == 3 else DZIOB if i < 3 else DZIOB_J
    m.rura("Glowa", gora, [(0, 26.6, -6.2), (0, 26.2, -8.4), (0, 25.7, -10.6), (0, 25.6, -12.6), (0, 25.8, -13.9)], [(1.9, 2.5), (1.5, 2.8), (1.0, 3.6), (.85, 3.8), (.4, 2.5)], ksztalt=KS, gora=(0, 1, 0))
    for s in (-1, 1):
        m.klocek("Glowa", DZIOB_C, s * 1.0 - .3, s * 1.0 + .3, 27.2, 27.9, -9.3, -8.2)
    m.klocek("Glowa", USTA, -2.3, 2.3, 23.5, 25.6, -7.75, -6.6, bez="t")
    dol = lambda i, j: USTA if j == 1 else DZIOB_C
    m.rura("Dziob", dol, [(0, 24.1, -6.6), (0, 24.15, -8.4), (0, 24.15, -10.4), (0, 24.25, -12.2), (0, 24.55, -13.3)], [(1.0, 2.35), (.85, 2.6), (.7, 3.3), (.6, 3.45), (.3, 2.2)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Dziob", JEZYK, [(0, 24.85, -7.4), (0, 24.95, -9.4), (0, 24.9, -11.2), (0, 24.8, -12.1)], [(.3, 1.2), (.4, 1.75), (.35, 1.6), (.12, .9)], ksztalt=KS, gora=(0, 1, 0))

    # słuchawki: pałąk przez głowę, dwie wielkie muszle
    luk = [(-9.0, 29.4), (-9.2, 34.0), (-8.0, 38.2), (-4.8, 41.0), (0, 41.8), (4.8, 41.0), (8.0, 38.2), (9.2, 34.0), (9.0, 29.4)]
    m.rura("Sluchawki", lambda i, j: SLUCH if 1 < i < 6 else SLUCH_C, [(x, y, .4) for x, y in luk], [(1.35, .55)] * 9, ksztalt=KS, gora=(0, 0, 1))
    m.rura("Sluchawki", PAD, [(x * .9, y - .85, .4) for x, y in luk[2:7]], [(1.0, .5)] * 5, ksztalt=KS, gora=(0, 0, 1))
    for s in (-1, 1):
        q = lambda *xs: [(s * x, 27.6, .2) for x in xs]
        m.rura("Sluchawki", PAD, q(7.2, 7.6, 8.7), [(3.3, 3.1), (3.8, 3.6), (3.8, 3.6)], boki=12, obrot=15, gora=(0, 1, 0))
        m.rura("Sluchawki", lambda i, j: (SLUCH_C, SLUCH, SLUCH_J)[i], q(8.6, 9.0, 10.4, 11.0), [(4.1, 3.9), (4.3, 4.1), (3.9, 3.7), (3.0, 2.8)], boki=12, obrot=15, gora=(0, 1, 0))
        m.rura("Sluchawki", ZLOTO, q(10.9, 11.5), [(1.9, 1.8), (1.6, 1.5)], boki=12, obrot=15, gora=(0, 1, 0))

    # skrzydła, nogi, ogon
    X = -7.6
    m.sciete("SkrzL1", ZOLTY, [(11.6, 1.2, 1.5, .55, X, 0), (13.4, 1.7, 2.3, .8, X, 0), (17.0, 1.9, 2.5, .9, X + .2, 0), (19.2, 1.2, 1.7, .7, X + .9, 0)])
    lotki(m, "SkrzL2", X, 6.0)
    m.sciete("NogaL1", DZIOB, [(1.0, .9, .9, .35, -2.7, .4), (5.6, .95, .95, .4, -2.7, .4), (7.6, 1.5, 1.5, .6, -2.7, .4)])
    m.sciete("NogaL1", DZIOB, [(0, 2.3, 3.2, 1.1, -2.8, -1.3), (.7, 2.4, 3.3, 1.1, -2.8, -1.3), (1.6, 1.2, 1.7, .6, -2.7, -.3)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL1")
    for x, h in ((-1.9, 3.6), (1.9, 3.6), (0, 5.2)):
        m.rura("Ogon", lambda i, j: (ZOLTY, ZOLTY, ZOLTY_J)[i], [(x * .5, 9.0, 4.6), (x * .8, 10.2, 7.0), (x * 1.1, 10.4 + h * .5, 8.8), (x * 1.3, 10.4 + h, 9.0)], [(1.2, 1.4), (1.2, 1.5), (.95, 1.2), (.1, .1)], ksztalt=KS, gora=(0, 1, 0))
    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, OY, -7.5), stale=True)
        twarz(m, n)
    return m


def pioro():
    m = Aktor(.05, wierzch=-.4, spod=.6, bok=.1).kosc("Pioro", "", (0, 0, 0))
    m.rura("Pioro", lambda i, j: (BIALY, ZOLTY, ZOLTY, ZOLTY_J)[i], [(0, -5, .6), (0, -3.2, .1), (0, -.6, -.2), (0, 2.6, .1), (0, 5, .8)], [(.12, .16), (.16, .5), (.2, 1.5), (.18, 1.4), (.06, .1)], ksztalt=KS, gora=(0, 0, 1))
    return m


if __name__ == "__main__":
    zapisz4(komentator(), "komentator", wys=3.3)
    zapisz4(pioro(), "pioro", kod="komentator")
