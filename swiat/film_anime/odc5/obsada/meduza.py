# -*- coding: utf-8 -*-
"""kos_meduza: Comet Jelly z gry (`meduza`: różowy klosz z turkusową kostką na czubku, złote gwiazdy, błękitna falbana, siedem macek). Od końców macek do czubka 7 studów, wisi w powietrzu.
python -B swiat/film_anime/odc5/obsada/meduza.py → kos_meduza.luau

KOŚCI: Tulow (klosz; staw przy falbanie), Glowa (to samo miejsce: obraca klosz z twarzą), Falbana, Usta_w, Szczeka (otwarta buzia, rośnie z kątem), Macka1a, Macka1b, Macka1c … Macka7c, Mina_*. Macki falują same (sterowanie w ../aktorzy_obsada5.luau.txt)."""
from pomoc5 import *  # noqa: F401,F403

K = .14
ROZ_, ROZ_C, ROZ_J, BL, BL_C, BL_J, FI, FI_C = "FD92D2", "E873BC", "FDC8E4", "6CCCFC", "46A6EE", "A8E6FF", "9668F0", "7244D0"
CYJ, ZL, OKO, NOS, RUM, USTA, JEZYK = "4CD8F4", "FFCC30", "1C1440", "5A2350", "FF6FA0", "5E1236", "FF7F9C"
MINY = ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "zamkniete", "pol", "usmiech", "szok", "zacisniete")
OX, OY = 6.0, 34.6
KLOSZ = [(25.4, 11.6, 10.8, 4.8), (27.2, 13.6, 12.6, 5.6), (32.6, 14.2, 13.2, 5.8), (38.0, 13.4, 12.4, 5.4), (42.4, 10.8, 10.0, 4.4), (45.4, 7.4, 6.8, 3.0), (46.8, 4.6, 4.2, 1.8)]


def twarz(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -11, 11, 28, 41)
    for s in (-1, 1):
        x, y = s * OX, OY
        p.maluj(RUM, p.el(s * 9.0, 30.6, 1.5, .85))
        if n == "zamkniete":
            rzesa(p, p.luk(x, y + .6, 2.4, 1.9, 198, 342), 1.0, OKO); continue
        if n == "usmiech":
            rzesa(p, p.luk(x, y - 1.2, 2.4, 2.4, 12, 168), 1.05, OKO); continue
        if n == "zacisniete":
            wn = lambda d: x - s * d
            p.maluj(OKO, p.lin([(wn(-2.1), y + 1.7), (wn(1.6), y), (wn(-2.1), y - 1.7)], [.75, 1.15, .75])); continue
        if n == "szok":
            p.maluj(OKO, p.el(x, y, 2.9, 3.4, 2.4)).maluj(BIALY, p.el(x, y, 2.4, 2.9, 2.4)).maluj(OKO, p.el(x, y, .8, 1.0)); continue
        dx, dy = dict(w_gore=(0, .8), w_dol=(0, -.8), w_lewo=(.8, 0), w_prawo=(-.8, 0)).get(n, (0, 0))
        w = p.el(x + dx, y + dy, 2.35, 3.0, 3.4)
        p.maluj(OKO, w).maluj("7A3C9C", w & p.pas(y1=y + dy - 1.4) & p.el(x + dx, y + dy - .9, 1.85, 1.75, 2.6)).maluj("E88CE0", p.el(x + dx + .1, y + dy - 2.1, .85, .4))
        p.maluj(BIALY, p.el(x + dx - .8, y + dy + 1.35, .95, 1.05, 3.4) | p.el(x + dx + .95, y + dy - .4, .38, .44))
        if n == "pol":
            p.usun(p.el(x, y, 2.6, 3.3, 3.2) & p.pas(y0=y + .1)).maluj(OKO, p.lin([(x - 2.4, y + .15), (x + 2.4, y + .15)], .65))
    m.naklej(k, p, 0, na="Glowa", odsun=.13)


def meduza():
    m = Aktor(K, wierzch=-.5, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 25, 0)).kosc("Glowa", "Tulow", st(0, 25.4, 0)).kosc("Falbana", "Tulow", st(0, 24, 0)).kosc("Szczeka", "Glowa", st(0, 30.6, -12.8))
    m.sciete("Glowa", lambda x, y, z: ROZ_C if y < 27.6 else ROZ_J if y > 40.4 else ROZ_, KLOSZ)
    m.sciete("Glowa", CYJ, [(46.0, 2.6, 2.6, .9), (46.8, 3.3, 3.3, 1.1), (49.2, 3.3, 3.3, 1.1), (50.2, 2.2, 2.2, .8)])
    # ozdoby z gry: złote gwiazdki, turkusowe kostki
    for x, y, r, (gora, bok) in ((-5.6, 41.0, 3.0, (36, -8)), (10.6, 37.0, 2.2, (8, 44))):
        z = m.przod(KLOSZ, abs(x), y) - .1
        a, b = math.radians(gora), math.radians(bok)
        gwiazda4(m, "Glowa", (x, y, z - .15), r, (math.sin(b) * math.cos(a), math.sin(a), -math.cos(b) * math.cos(a)), gr=1.1)
    for s, y, z in ((-1, 35.6, -3.0), (-1, 30.6, 4.4), (1, 33.0, 2.0), (1, 38.6, -2.6)):
        m.kloc("Glowa", CYJ, (s * 13.9, y, z), (1.4, 3.0, 3.0))
    for x, y in ((3.6, 41.6), (-3.0, 35.0), (6.4, 31.0)):
        m.kloc("Glowa", CYJ if x > 0 else ZL, (x, y, 13.0 - max(0, y - 38) * .75), (2.6, 2.6, 1.2))
    # falbana z dwunastu klocków
    for i in range(12):
        a = 2 * math.pi * (i + .5) / 12
        x, z = 13.0 * math.sin(a), -12.2 * math.cos(a)
        for b, r0, y0, y1 in ((BL if i % 2 else BL_C, 1.0, 20.6 - .8 * (i % 2), 26.2),):
            kr = math.degrees(a)
            m.kloc("Falbana", b, (x, (y0 + y1) / 2, z), (6.0, y1 - y0, 3.4), (0, -kr, 0)).kloc("Falbana", BL_J if i % 2 else BL, (x * 1.02, y0 + .4, z * 1.02), (5.0, 1.4, 3.6), (0, -kr, 0))
    m.sciete("Falbana", BL_C, [(21.8, 9.6, 8.8, 4.0), (25.8, 11.6, 10.8, 4.8)])
    # siedem macek: trzy człony, na końcu grubsza stopka
    for i in range(7):
        a = 2 * math.pi * i / 7 + math.pi / 7
        sx, sz = math.sin(a), -math.cos(a)
        r = [(sx * q, y, sz * q) for q, y in ((7.6, 22.6), (9.2, 16.2), (10.4, 9.6), (11.2, 2.6))]
        b, c = ((ROZ_, ROZ_C), (BL, BL_C), (FI, FI_C))[i % 3]
        n = "Macka%d" % (i + 1)
        m.kosc(n + "a", "Tulow", st(*r[0])).kosc(n + "b", n + "a", st(*r[1])).kosc(n + "c", n + "b", st(*r[2]))
        for q, (p0, p1, g) in enumerate(((r[0], r[1], 2.0), (r[1], r[2], 1.9), (r[2], r[3], 1.9))):
            m.rura(n + "abc"[q], b if q != 1 else c, [p0, tuple(np.array(p1) - (0, .2, 0))], [(g, g), (g, g)], ksztalt=KS, gora=(sx, 0, sz))
        x, y, z = r[3]
        m.sciete(n + "c", b, [(0, 1.9, 1.9, .7, x, z), (.8, 2.7, 2.7, 1.0, x, z), (4.6, 2.6, 2.6, 1.0, x * .99, z * .99), (5.6, 1.8, 1.8, .7, x * .98, z * .98)])

    m.kosc("Usta_w", "Glowa", st(0, 30.6, -12.8), stale=True)
    p = Plotno(.2, -4, 4, 28, 33)
    p.maluj(NOS, p.el(0, 31.9, 1.0, .6) | p.wiel([(-.9, 31.8), (.9, 31.8), (0, 30.8)])).maluj(NOS, p.lin(p.luk(-1.2, 30.7, 1.2, 1.0, 180, 360), .5) | p.lin(p.luk(1.2, 30.7, 1.2, 1.0, 180, 360), .5))
    m.naklej("Usta_w", p, 0, na="Glowa", odsun=.14)
    p = Plotno(.2, -4, 4, 27, 34)
    p.maluj(NOS, p.el(0, 30.6, 2.2, 2.1)).maluj(USTA, p.el(0, 30.6, 1.75, 1.65)).maluj(JEZYK, p.el(0, 29.6, 1.3, .8) & p.el(0, 30.6, 1.75, 1.65))
    m.naklej("Szczeka", p, 0, na="Glowa", odsun=.16)
    for q in MINY:
        m.kosc("Mina_" + q, "Glowa", st(0, OY, -12.8), stale=True)
        twarz(m, q)
    return m


if __name__ == "__main__":
    zapisz5(meduza(), "kos_meduza", wys=7.0, kod="meduza")
