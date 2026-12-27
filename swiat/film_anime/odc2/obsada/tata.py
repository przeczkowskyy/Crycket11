# -*- coding: utf-8 -*-
"""tata: król pingwinów (Royal Penguin z gry), 4,6 studa z koroną. Z daleka groźny i dostojny, z bliska mięknie: szeroka pierś, sumiasty wąs, ciężkie brwi, gronostajowy kołnierz, czerwona peleryna.
Głowa, oczy i dziób są w tych samych kostkach co u mamy (mama.py), tylko kostka jest większa: miary od stawu Glowa z mamy trzeba pomnożyć przez 11/9 = 1,222.
python -B swiat/film_anime/odc2/obsada/tata.py → tata.luau i korona.luau (sama korona, staw w środku dolnej krawędzi, skala 1:1)

KOŚCI jak u mamy (Tulow, Glowa, Dziob, Szczeka, SkrzL1, SkrzL2, SkrzP1, SkrzP2, NogaL, NogaP, Ogon, Czub), do tego: Korona (pierścień bez dna), Wasy, Peleryna1 (kark) i Peleryna2 (połowa pleców): góra–dół minus unosi pelerynę do tyłu."""
from pomoc2 import *  # noqa: F401,F403

K = .11
GRZBIET, BIALY, POM, POM_C, OKO, ROZ, USTA, JEZYK = "35478A", "FFFFFF", "FF9A2E", "EE7F26", "1B1838", "FFB0C2", "8E2440", "FF8CA0"
ZOLTY, ZOLTY_J, ZOLTY_B, PLAMA, PLAMA_C = "FFC83E", "FFE28C", "FFF4D2", "FFB030", "FF8E2A"
CZERW, CZERW_C, CZERW_P, FUTRO, FUTRO_C, KROPKA = "E8304E", "C21F42", "8E1838", "FFF9F0", "E9DCEB", "2B2450"
ZLOTO, ZLOTO_C, ZLOTO_J, RUBIN, RUBIN_J, SZAFIR = "FFCB3D", "EC9F22", "FFE98F", "FF2F5E", "FF9AB0", "3E8BFF"
WODA, WODA_J = "86D2FF", "DDF5FF"
MINY = ("powazna", "zwykla", "placz", "radosc", "zamkniete")
OX, OY = 3.4, 31.4
TULOW = [(1.8, 4.8, 4.4, 2.0), (3.2, 7.4, 6.6, 2.9), (6.8, 8.7, 7.5, 3.3), (11.0, 9.0, 7.9, 3.4), (16.0, 9.2, 8.0, 3.5, 0, -.3), (20.0, 8.9, 7.5, 3.4, 0, -.5), (23.6, 7.4, 6.2, 2.9, 0, -.2), (27.6, 5.0, 4.6, 2.0)]
SKRZ1 = [(13.2, 1.1, 2.2, .7, -9.8, 0), (14.6, 1.5, 2.95, 1.0, -9.8, 0), (18.6, 1.7, 3.2, 1.1, -9.6, 0), (22.0, 1.8, 2.9, 1.2, -8.9, 0), (24.2, 1.4, 2.1, .9, -7.9, 0), (25.2, .8, 1.2, .5, -7.2, 0)]
GLOWA = [(25.8, 5.2, 4.7, 2.0), (27.2, 6.7, 5.5, 2.4), (28.8, 7.3, 5.7, 2.6), (31.5, 7.1, 5.7, 2.6), (34.6, 6.6, 5.7, 2.5), (36.8, 5.4, 4.8, 2.1), (38.1, 3.7, 3.3, 1.5), (38.6, 2.1, 1.9, .9)]


def oczy(p, mina):
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę dzioba
        if mina in ("radosc", "zamkniete"):
            if mina == "radosc":
                p.maluj(OKO, p.lin(p.luk(x, y - 1.1, 2.0, 2.1, 8, 172), [.38 + .62 * math.sin(math.pi * i / 24) for i in range(25)]))
                lz = p.el(wn(-2.1), y - 1.95, .6, .68) | p.wiel([(wn(-1.65), y - 1.75), (wn(-2.55), y - 1.75), (wn(-2.0), y - .8)])
                p.maluj(WODA, lz).maluj(BIALY, p.el(wn(-2.1) - .15, y - 1.9, .2, .26))
            else:
                p.maluj(OKO, p.lin(p.luk(x, y + .5, 1.95, 1.6, 188, 352), [.36 + .6 * math.sin(math.pi * i / 24) for i in range(25)]))
            continue
        pow_ = mina == "powazna"
        rx, ry = (2.05, 2.05) if pow_ else (2.05, 2.55)
        if pow_:
            y -= .35
        obr = p.el(x, y, rx, ry, 2.3)
        w = p.el(x, y - .1, rx - .33, ry - .36, 2.2)
        p.maluj(OKO, obr)
        if pow_:  # spokojne, surowe spojrzenie spod ciężkiej powieki
            p.maluj(BIALY, w).maluj("34409A", p.el(x - .0, y - .15, 1.2, 1.55)).maluj("4F72E2", p.el(x, y - .55, 1.0, 1.05)).maluj("14122E", p.el(x, y, .55, .85)).maluj(BIALY, p.el(x - .5, y + .45, .36, .4))
            po = obr & p.wiel([(wn(3), y + 4), (wn(3), y + .15), (wn(-3), y + 1.35), (wn(-3), y + 4)])
            p.maluj("A9B4E6", po).maluj(OKO, p.lin([(wn(2.0), y + .35), (wn(-2.1), y + 1.2)], [.55, .5])).maluj(OKO, obr & ~p.el(x, y, rx - .24, ry - .24, 2.3))
            p.maluj("C9D2F2", p.lin([(wn(1.2), y - 2.65), (wn(-.9), y - 2.75)], [.2, .28]))
            continue
        p.maluj("34409A", w).maluj("4F72E2", w & p.pas(y1=y + .35)).maluj("82B2FF", w & p.pas(y1=y - .9)).maluj("C8ECFF", w & ~p.el(x, y + .6, rx - .3, ry - .4, 2.2) & p.pas(y1=y - .9))
        p.maluj("14122E", p.el(x, y + .05, .85, 1.25)).maluj(BIALY, p.el(x - .68, y + .85, .68, .76, 2.6)).maluj(BIALY, p.el(x + .75, y - 1.0, .36, .42, 2.6))
        if mina == "placz":  # jezioro łez, które się przelewa
            p.maluj(BIALY, p.el(x + .8, y + .95, .34, .34)).maluj(BIALY, p.el(x - .2, y - .2, .22, .22))
            je = w & (p.Y < y - .95 + .25 * np.sin(p.X * 3.2))
            p.maluj(WODA, je).maluj(WODA_J, je & (p.Y > y - 1.35 + .25 * np.sin(p.X * 3.2)))
            p.maluj(WODA, p.el(wn(-1.7), y - 2.5, .75, .85) | p.el(wn(.4), y - 2.75, .5, .55)).maluj(WODA_J, p.el(wn(-1.7) - .2, y - 2.35, .28, .34))
        else:
            po = obr & p.wiel([(wn(3), y + 4), (wn(3), y + 1.5), (wn(-3), y + 1.5), (wn(-3), y + 4)])
            p.maluj("A9B4E6", po).maluj(OKO, obr & ~p.el(x, y, rx - .22, ry - .22, 2.3) & p.pas(y0=y + 1.2)).maluj(OKO, p.lin([(wn(1.95), y + 1.5), (wn(-2.0), y + 1.5)], [.42, .5]))


def brwi(m, mina):
    """grube, bujne brwi: to one robią powagę"""
    (x, y), dl, gr, kat, luk = dict(powazna=((3.5, 34.1), 4.3, .92, 20, .25), zwykla=((3.6, 35.2), 3.9, .72, -3, .45), placz=((3.4, 35.6), 3.9, .74, -27, .4), radosc=((3.7, 35.1), 3.9, .72, -7, .75), zamkniete=((3.6, 34.7), 3.9, .72, -10, .4))[mina]
    for s in (-1, 1):
        c, pkt = math.radians(kat), []
        for f in (-1, -.55, 0, .5, 1):
            u, v = f * dl / 2, luk * (1 - f * f)
            X, Y = x + u * math.cos(c) - v * math.sin(c), y + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * X, Y, -6.05 + max(0, Y - 34.8) * .5 + max(0, X - 4.3) * .8))
        m.rura("Mina_" + mina, OKO, pkt, [(gr * q, .42) for q in (.75, 1.05, 1.1, .85, .35)], ksztalt=KS, gora=(0, 1, 0))


def korona(m, k, s, z0=0):
    """korona w kości k: s = środek dolnej krawędzi; pierścień bez dna, pięć zębów z kulkami, z przodu rubin"""
    x, y, z = s
    R, N = 5.7, 20
    pkt = lambda r, i, h: np.array([x + r * math.sin(2 * math.pi * i / N), y + h, z - r * math.cos(2 * math.pi * i / N)])
    zab = lambda i: (3.0, 4.6, 6.4, 4.6)[i % 4]  # wysokość górnej krawędzi: co czwarty punkt to czubek
    ros = lambda h: 1 + .028 * h  # lekko rozchyla się ku górze
    for i in range(N):
        j = i + 1
        ha, hb = zab(i + 2), zab(j + 2)
        sr = np.array([math.sin(2 * math.pi * (i + .5) / N), 0, -math.cos(2 * math.pi * (i + .5) / N)])
        for r, zn in ((R, 1), (R - .55, -1)):
            m.sciana(k, [pkt(r * ros(1.6), i, 1.6), pkt(r * ros(1.6), j, 1.6), pkt(r * ros(hb), j, hb), pkt(r * ros(ha), i, ha)][:4] if abs(ha - hb) < .01 else [pkt(r * ros(1.6), i, 1.6), pkt(r * ros(1.6), j, 1.6), pkt(r * ros(min(ha, hb)), j if hb <= ha else i, min(ha, hb))], ZLOTO if zn > 0 else ZLOTO_C, n=zn * sr)
            if abs(ha - hb) >= .01:
                g, h = (i, ha) if ha > hb else (j, hb)
                d, l = (j, hb) if ha > hb else (i, ha)
                m.sciana(k, [pkt(r * ros(1.6), g, 1.6), pkt(r * ros(l), d, l), pkt(r * ros(h), g, h)], ZLOTO if zn > 0 else ZLOTO_C, n=zn * sr)
            # obręcz: grubsza, ścięta
        for (r0, h0), (r1, h1), b in (((R - .1, 0), (R + .5, .45), ZLOTO_J), ((R + .5, .45), (R + .5, 1.35), ZLOTO), ((R + .5, 1.35), (R * ros(1.6), 1.9), ZLOTO_J), ((R - .6, 0), ((R - .55) * ros(1.6), 1.6), ZLOTO_C)):
            m.sciana(k, [pkt(r0, i, h0), pkt(r0, j, h0), pkt(r1, j, h1), pkt(r1, i, h1)], b, n=sr if r1 >= R - .3 else -sr)
        m.sciana(k, [pkt(R - .1, i, 0), pkt(R - .1, j, 0), pkt(R - .6, j, 0), pkt(R - .6, i, 0)], ZLOTO_C, n=(0, -1, 0))
        a, b = pkt(R * ros(ha), i, ha), pkt(R * ros(hb), j, hb)
        c, d = pkt((R - .55) * ros(hb), j, hb), pkt((R - .55) * ros(ha), i, ha)
        m.sciana(k, [a, b, c, d], ZLOTO_J, n=(0, 1, 0))
    for i in range(0, N, 4):  # czubki
        kulka(m, k, ZLOTO_J, pkt((R - .25) * ros(6.6), i + 0, 6.9), .85, boki=8, pas=3)
    for i, b, bj, r in ((0, RUBIN, RUBIN_J, 1.15), (4, SZAFIR, "A8D0FF", .8), (16, SZAFIR, "A8D0FF", .8), (8, SZAFIR, "A8D0FF", .8), (12, RUBIN, RUBIN_J, .8)):
        c = pkt(R + (1.0 if i == 0 else .55), i, 2.3 if i == 0 else .9)
        kulka(m, k, b, tuple(c), r, boki=8, pas=3)
    return m


def tata():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 6.1, 0)).kosc("Glowa", "Tulow", st(0, 26.67, 0)).kosc("Dziob", "Glowa", st(0, 29.1, -5.6)).kosc("Szczeka", "Glowa", st(0, 28.9, -5.3))
    m.pary(("Skrz#1", "Tulow", st(8.0, 23.4, 0)), ("Skrz#2", "Skrz#1", st(9.6, 14.8, 0)), ("Noga#", "Tulow", st(4.0, 3.6, 0)))
    m.kosc("Ogon", "Tulow", st(0, 4.7, 5.6)).kosc("Czub", "Glowa", st(0, 37.8, 0)).kosc("Korona", "Glowa", st(0, 36.2, -.2)).kosc("Wasy", "Glowa", st(0, 29.0, -6.2))
    m.kosc("Peleryna1", "Tulow", st(0, 25.4, 4.6)).kosc("Peleryna2", "Peleryna1", st(0, 14.2, 8.4))

    def tulow(x, y, z):
        if z > -.4 or not ((x / 7.2) ** 2 + ((y - 10.0) / 9.4) ** 2 < 1 or (y > 11 and abs(x) < 6.6 - max(0, y - 18) * .25)):
            return GRZBIET
        y += .5 * math.cos(x * .5)
        return ZOLTY if y > 23.6 else ZOLTY_J if y > 21.0 else ZOLTY_B if y > 18.2 else BIALY
    m.sciete("Tulow", tulow, TULOW, px=.25)

    def glowa(x, y, z):  # serce twarzy i plamy na szyi: rodzinne z mamą i pisklakiem
        ax = abs(x)
        if z < -2.7 and (((ax - 2.95) / 3.15) ** 2 + ((y - 31.7) / 3.55) ** 2 < 1 or (x / 5.4) ** 2 + ((y - 28.8) / 3.0) ** 2 < 1):
            return ROZ if ((ax - 4.5) / 1.1) ** 2 + ((y - 27.8) / .6) ** 2 < 1 else BIALY
        if ax > 3.6 and -5.8 < z < 3.0:
            sz = 3.7 * (1 - (max(0, y - 27.2) / 6.2) ** 1.7) if y < 33.4 else 0
            d = abs(z + 1.3)
            if d < sz:
                return PLAMA if d < sz - 1.1 else PLAMA_C
        if y < 27.2 and z < 3:
            return ZOLTY if z < -1 else PLAMA
        return GRZBIET
    m.sciete("Glowa", glowa, GLOWA, px=.25)

    # dziób jak u mamy, tylko cięższy
    m.sciete("Dziob", lambda x, y, z: USTA if y < 28.92 else POM, [(28.9, 1.6, 2.2, 1.1, 0, -7.4), (29.7, 1.5, 2.05, 1.05, 0, -7.3), (30.7, .85, 1.1, .5, 0, -6.4)])
    m.klocek("Dziob", USTA, -1.0, 1.0, 28.1, 28.9, -6.6, -5.4, bez="gt")
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 28.88 else POM_C, [(27.9, .85, 1.25, .5, 0, -6.8), (28.9, 1.4, 1.95, 1.0, 0, -7.2)])
    m.sciete("Szczeka", JEZYK, [(28.8, .75, 1.2, .5, 0, -7.2), (29.05, .62, 1.0, .4, 0, -7.2)], wieka="g")
    # sumiaste wąsy: z podkręconymi końcami
    for s in (-1, 1):
        pk = krzywa([(s * .7, 29.3, -6.9), (s * 2.6, 28.5, -7.0), (s * 4.7, 28.1, -6.7), (s * 6.4, 28.9, -5.9), (s * 7.0, 30.3, -5.5), (s * 6.3, 31.0, -5.8)], 9)
        m.rura("Wasy", OKO, pk, [(q, q * .8) for q in (.55, 1.0, 1.25, 1.25, 1.1, .9, .7, .5, .34, .12)], ksztalt=KS, gora=(0, 1, 0))

    # skrzydła: szersze niż u mamy
    pletwa = lambda x, y, z: "4C63B6" if x > -9.1 and abs(z) < 1.9 and 6 < y < 20.8 else GRZBIET
    m.sciete("SkrzL1", pletwa, SKRZ1)
    m.sciete("SkrzL2", pletwa, [(3.6, .55, 1.0, .35, -9.8, .3), (5.4, 1.1, 2.0, .7, -9.8, .2), (10, 1.4, 2.85, .95, -9.8, 0), (14.6, 1.45, 2.9, .95, -9.8, 0), (15.9, .95, 2.1, .65, -9.8, 0)])
    for k in ("SkrzL1", "SkrzL2"):
        m.obroc(k, (0, 0, -8), (-8.0, 23.4, 0))
    m.sciete("NogaL", POM_C, [(.8, 1.35, 1.35, .6, -4.0, .1), (5.0, 1.7, 1.7, .7, -4.0, 0)], wieka="")
    m.sciete("NogaL", POM, [(0, 2.8, 3.1, 1.0, -4.0, -1.4), (.8, 2.75, 3.05, 1.0, -4.0, -1.4), (1.7, 1.7, 2.1, .8, -4.0, -.9)])
    for dx, z in ((-1.85, -4.4), (0, -5.1), (1.85, -4.4)):
        m.sciete("NogaL", POM, [(0, .92, 1.25, .46, -4.0 + dx, z), (.85, .88, 1.2, .44, -4.0 + dx, z), (1.4, .45, .7, .3, -4.0 + dx, z + .1)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL")
    m.rura("Ogon", GRZBIET, [(0, 4.2, 5.4), (0, 4.5, 8.0), (0, 5.4, 10.4)], [(1.4, 3.0), (1.1, 2.3), (.4, 1.2)], ksztalt=KS, gora=(0, 1, 0))
    for pkt, r in (([(.4, 37.6, .2), (.5, 39.2, .4), (1.3, 40.6, .5), (2.7, 41.1, .4), (3.7, 40.6, .3)], [1.0, 1.25, 1.1, .75, .06]), ([(-.9, 37.8, .8), (-1.2, 39.0, 1.4), (-.8, 40.0, 2.2), (.1, 40.4, 3.0)], [.9, 1.0, .7, .06])):
        m.rura("Czub", GRZBIET, pkt, [(q, q * .6) for q in r], ksztalt=KS, gora=(1, 0, 0))
    korona(m, "Korona", (0, 36.2, -.2))
    futro(m)
    # sweter w paski galaktyki (widać po o.widac), rękawy na skrzydłach
    m.kosc("Sweter", "Tulow", st(0, 6.1, 0)).pary(("Sweter#", "Skrz#1", st(8.0, 23.4, 0)))
    sweter(m, "Sweter", TULOW, 3.8, 21.8, .6, 1.15, serce=(0, 17.6))
    sweter(m, "SweterL", SKRZ1, 17.4, 24.4, .45, .95)
    m.obroc("SweterL", (0, 0, -8), (-8.0, 23.4, 0)).odbij("SweterL")
    peleryna(m)
    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, 31.4, -5.56), stale=True)
        p = Plotno(.125, -7, 7, 26.5, 37)
        oczy(p, n)
        m.naklej("Mina_" + n, p, -5.7, na="Glowa", odsun=.14)
        brwi(m, n)
    return m


def cetka(m, k, q, u, v):
    """gronostajowa kropla leżąca na ścianie q (rogi od dołu), w miejscu u (wszerz) i v (w górę)"""
    s = (q[0] * (1 - u) + q[1] * u) * (1 - v) + (q[3] * (1 - u) + q[2] * u) * v
    x = q[1] - q[0]; x = x / np.linalg.norm(x)
    n = np.cross(q[1] - q[0], q[3] - q[0]); n = n / np.linalg.norm(n)
    if n @ np.array([s[0], 0, s[2]]) < 0:
        n = -n
    y = np.cross(n, x); y = y * (1 if y[1] > 0 else -1)
    m.wielokat(k, [s + n * .08 + x * a + y * b for a, b in ((0, .95), (-.22, .25), (-.36, -.25), (-.24, -.62), (0, -.74), (.24, -.62), (.36, -.25), (.22, .25))], KROPKA, n)


def futro(m):
    """gronostajowy kołnierz: gruby wałek wokół barków w czarne cętki, spięty złotą broszą z rubinem"""
    P = [(22.0, 9.4, 8.2, 3.8, 0, -.2), (22.7, 10.4, 9.0, 4.2, 0, -.2), (24.6, 10.3, 8.8, 4.2, 0, -.1), (26.2, 8.6, 7.3, 3.6, 0, 0), (27.0, 6.4, 5.8, 2.8, 0, 0)]
    ile = len(m.fas["Tulow"])
    m.sciete("Tulow", FUTRO, P, px=.5)
    for pas, gdzie in ((2, {"front": (.13, .34, .66, .87), "bok": (.2, .5, .8), "rog": (.5,)}), (1, {"front": (.22, .78), "bok": (.35, .65), "rog": (.16, .84)})):
        for i in range(8):  # osiem ścian pasa: 0 przód, 4 tył, 2 i 6 boki, nieparzyste to rogi
            q, _ = m.fas["Tulow"][ile + pas * 8 + i]
            for u in gdzie["rog" if i % 2 else "bok" if i in (2, 6) else "front"]:
                cetka(m, "Tulow", q, u, .5 if pas == 2 else .42)
    z = m.przod(P, 0, 23.6)
    m.sciete("Tulow", ZLOTO, [(21.2, 1.0, .5, .4, 0, z), (22.0, 1.9, .8, .6, 0, z), (24.6, 1.9, .8, .6, 0, z), (25.4, 1.0, .5, .4, 0, z)])
    kulka(m, "Tulow", RUBIN, (0, 23.3, z - .7), 1.15, boki=8, pas=3)


def peleryna(m):
    """dwie części płaszcza: łuk wokół pleców, im niżej, tym szerszy; na dole gronostaj, z tyłu złota korona"""
    def luk(y):  # punkty przekroju od lewego brzegu przez plecy do prawego
        t = (25.8 - y) / 24.6
        w, g = 8.6 + 4.6 * t, 7.0 + 4.6 * t
        return [np.array([s * w * a, y, g * b + 1.2]) for s, a, b in ((-1, 1.02, -.18), (-1, 1.0, .30), (-1, .80, .70), (-1, .44, .93), (-1, 0, 1.0), (1, .44, .93), (1, .80, .70), (1, 1.0, .30), (1, 1.02, -.18))]

    def pas(k, y0, y1, b, gr=.5, w0=1.0, w1=1.0):
        A, B = ([v * np.array([w, 1, w]) for v in luk(y)] for y, w in ((y0, w0), (y1, w1)))
        sr = np.array([0, (y0 + y1) / 2, 0])
        for i in range(len(A) - 1):
            q = [A[i], A[i + 1], B[i + 1], B[i]]
            n = np.mean(q, 0) - sr
            for r in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):
                m.sciana(k, r, b(np.mean(q, 0)) if callable(b) else b, n=n)
                m.sciana(k, [v - n / np.linalg.norm(n) * gr for v in r], CZERW_P, n=-n)
        for i in (0, -1):  # brzegi
            n0 = np.array([A[i][0], 0, -3.0])
            w = lambda v: v - np.array([v[0], 0, v[2]]) / np.linalg.norm([v[0], v[2]]) * gr
            m.sciana(k, [A[i], B[i], w(B[i])], CZERW_C, n=n0).sciana(k, [A[i], w(B[i]), w(A[i])], CZERW_C, n=n0)
    pas("Peleryna1", 24.0, 20.0, CZERW); pas("Peleryna1", 20.0, 14.0, CZERW)
    pas("Peleryna1", 14.0, 10.4, CZERW, w1=.93)  # zakładka pod dolną częścią: przy machaniu nie robi się szpara
    pas("Peleryna2", 14.4, 8.8, CZERW); pas("Peleryna2", 8.8, 3.4, CZERW); pas("Peleryna2", 3.4, .6, FUTRO, gr=.9)


def sama_korona():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Korona", "", (0, 0, 0))
    korona(m, "Korona", (0, 0, 0))
    return m


if __name__ == "__main__":
    zapisz2(tata(), "tata")
    zapisz2(sama_korona(), "korona", kod="tata")
