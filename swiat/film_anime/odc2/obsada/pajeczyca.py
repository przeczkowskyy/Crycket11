# -*- coding: utf-8 -*-
"""pajeczyca: Lady Eight, zła diwa, którą się lubi. Wielka krewna pająka z gry: ten sam orchideowy fiolet, pajęczyna i szeroka buzia.
Sylwetka: dwie pętle kokardy z włóczki (w ciemności rogi), szeroka głowa, malutki gorset i okrągły odwłok jak krynolina w koronkową sieć; osiem długich rąk z wielkimi rękawicami bramkarskimi, nóg nie ma: siedzi albo wisi.
python -B swiat/film_anime/odc2/obsada/pajeczyca.py → pajeczyca.luau, rekawica.luau (lewa) i rekawica_p.luau (prawa)

KOŚCI. Ręce: RekaL1a (bark), RekaL1b (łokieć), DlonL1 (nadgarstek), PalceL1 i KciukL1 … do P4; 1 najwyżej. W spoczynku każda wisi prosto w dół (−Y), wnętrze dłoni w tył (+Z), kciuk do środka ciała, jak u goryla.
Zrenica1 i 2: wielkie oczy (nieparzyste po stronie −X), 3–8: małe w diademie, od środka na boki. Oko1–8: te same oczy świecące na czerwono (w mroku i na błysk). KokardaL, KokardaP: pętle, ruszają się jak uszy.
Widać dopiero po widac: Sweter (tułów; razem z nim SweterO na odwłoku i rękawy SweterL1 … SweterP4), DrutL1 … DrutP4 (drut w każdej dłoni), Oko1–8."""
from pomoc2 import *  # noqa: F401,F403

K = .1
CIALO, KAPTUR, SLIWKA, SLIWKA_C, SIEC_C, WNETRZE = "DDB2F8", "A264CC", "6A3398", "57277F", "A868D8", "9C1B5E"
ROZ, ROZ_C, ROZ_J, KREM, KREM_C = "FF4FA3", "DB2C84", "FF9CCB", "FFF1DE", "F0D3C8"
ZLOTO, ZLOTO_C, ZLOTO_J, PERLA, PERLA_C = "FFC840", "E89A20", "FFE79A", "FFF8F4", "E6D2EC"
OKO, BIEL, WINO, JEZYK, CIEN, SZMINKA, SZMINKA_J = "2A1040", "FFFAFE", "6E0F3A", "FF7FA6", "D9C2F2", "FF2F8B", "FF9AC8"
MINY = ("zwykla", "smiech", "zachwyt", "szok", "dama", "hmph", "ciemnosc")
OX, OY, RX, RY = 8.2, 50.6, 5.3, 6.5
MALE = ((3.7, 64.2), (9.6, 62.3), (14.7, 58.3))  # środki małych oczu (po obu stronach)
BARKI = ((6.4, 36.8, .6), (8.3, 33.2, .3), (8.9, 29.2, .3), (7.8, 25.4, .8))
RAMIE, PRZED = 20, 20  # długość ramienia i przedramienia
GLOWA = [(38.6, 8.0, 7.0, 3.6, 0, -2), (40.4, 13.2, 11.6, 5.6, 0, -2), (43.6, 17.4, 15.2, 7.2, 0, -2), (49.0, 19.0, 15.2, 7.6, 0, -2), (57.5, 18.8, 15.2, 7.6, 0, -2), (62.5, 16.6, 13.6, 6.8, 0, -2), (66.5, 12.4, 10.4, 5.4, 0, -2), (69.0, 7.0, 6.0, 3.0, 0, -2)]
TULOW = [(20.0, 5.2, 4.8, 2.2, 0, .8), (24.0, 7.2, 6.2, 2.8, 0, .5), (30.0, 8.2, 6.8, 3.0), (35.0, 7.4, 6.2, 2.8), (38.2, 5.4, 4.8, 2.1), (40.4, 4.2, 3.8, 1.6)]
warga = lambda x: 45.4 + .022 * x * x  # linia ust: tu dzieli się głowa i szczęka
szeroka = lambda y, x: 7.6 * math.sqrt(max(0, 1 - ((warga(x) - y) / 9.0) ** 2))  # pół szerokości szczęki: podkówka
w_szczece = lambda x, y, z: z < -6 and y < warga(x) and abs(x) < szeroka(y, x)


def twarz(x, y, z):  # barwa głowy: jasne serce twarzy, reszta to kaptur
    ax = abs(x)
    if z < -5 and (((ax - 7.8) / 10.4) ** 2 + ((y - 50.8) / 9.6) ** 2 < 1 or (x / 14.5) ** 2 + ((y - 45.0) / 7.4) ** 2 < 1):
        return CIALO
    return KAPTUR


def oczy(m, p, q, mina):
    """p: warstwa pod źrenicami, q: nad nimi (powieki, rzęsy, gwiazdki)"""
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę nosa
        szok = mina == "szok"
        rx, ry = (RX + .5, RY + .7) if szok else (RX, RY)
        oko, obr = p.el(x, y, rx, ry, 2.3), p.el(x, y, rx + .6, ry + .6, 2.3)
        if mina in ("smiech", "hmph"):
            # cień do powiek; co najmniej 7 barw, bo przy mniejszej liczbie program filmu bierze zamknięte oko za tęczówkę i robi mu biały dół
            po = q.el(x, y, rx, ry, 2.3)
            for j, c in enumerate(("B55AD6", "A94FCF", "9C44C8", "8D3BC4") if mina == "hmph" else ("8D3BC4", "9843C6", "A44CCB", "B056D0")):
                q.maluj(c, po & q.pas(y1=y + ry - (0, 2.3, 4.6, 6.7)[j] if mina == "hmph" else y + (ry, .4, -2.0, -4.2)[j]))
            nad = q.luk(x, y + 2.5, rx - .5, 3.4, 202, 338) if mina == "hmph" else q.luk(x, y - 1.0, rx + .2, 5.4, 26, 154)
            q.maluj("C85BDD", po & q.lin([(a, b + .55) for a, b in nad], .45)).maluj(ZLOTO, po & q.lin(nad, .35))
            if mina == "smiech":  # ∩
                luk = q.luk(x, y - 2.6, rx + .4, 5.2, 8, 172)
                rz = ((-4.6, 0.2, -7.6, 1.0), (-4.2, 1.5, -6.9, 3.2), (-3.2, 2.4, -4.9, 4.3))
            else:  # ∪
                luk = q.luk(x, y + .8, rx + .4, 3.6, 188, 352)
                rz = ((-4.6, -1.0, -7.2, -1.9), (-3.6, -1.9, -5.7, -3.7), (-2.0, -2.5, -3.0, -4.8))
            q.maluj(OKO, q.lin(luk, [.5 + 1.0 * math.sin(math.pi * i / 24) for i in range(25)]))
            for a, b, c, d in rz:
                q.maluj(OKO, q.lin([(wn(a), y + b), (wn(c), y + d)], [1.0, .3]))
            continue
        p.maluj(OKO, obr).maluj(BIEL, oko).maluj(CIEN, oko & ~p.el(x, y - 1.6, rx, ry, 2.3))
        if szok:
            for a, b, c, d in ((-5.4, 3.6, -8.8, 4.5), (-5.8, 1.8, -9.2, 2.0), (-4.6, 5.0, -6.4, 5.9)):
                q.maluj(OKO, q.lin([(wn(a), y + b), (wn(c), y + d)], [1.0, .3]))
            continue
        if mina == "zachwyt":
            q.maluj(OKO, q.el(x, y, rx + .6, ry + .6, 2.3)).maluj("8E1C78", q.el(x, y, rx - .2, ry - .2, 2.3)).maluj("E0359A", q.el(x, y - 1.0, rx - .9, ry - 1.6, 2.3)).maluj("FF86C8", q.el(x, y - 3.0, rx - 1.6, ry - 3.4, 2.3))
            gw = [(x + r * math.sin(math.radians(36 * i)), y + .5 + r * 1.05 * math.cos(math.radians(36 * i))) for i in range(10) for r in ((4.3, 1.9)[i % 2],)]
            q.maluj("FFE36A", q.wiel(gw)).maluj("FFFFFF", q.el(x - 1.0, y + 1.6, .8, .9)).maluj("FFFFFF", q.el(x + 2.8, y - 4.0, .7, .8)).maluj("FFFFFF", q.el(x - 3.2, y - 3.4, .45, .5))
            a, b = 4.4, 4.6
        else:
            a, b = (1.7, 3.7) if mina == "zwykla" else (-.9, .5)  # powieka: wysokość przy nosie i na zewnątrz
        po = q.el(x, y, rx + .6, ry + .6, 2.3) & q.wiel([(wn(9), y + 12), (wn(9), y + a - .8), (wn(5), y + a), (wn(-5), y + b), (wn(-9), y + b + .8), (wn(-9), y + 12)])
        if mina != "zachwyt":
            for j, c in enumerate(("B55AD6", "A94FCF", "9C44C8", "8D3BC4")):  # te same cztery tony co przy zamkniętych
                q.maluj(c, po & q.pas(y1=y + 7.2 - j * .27 * (7.2 - min(a, b))))
            q.maluj("C85BDD", po & ~q.el(x, y + 3.2, rx + .2, ry - .6)).maluj(ZLOTO, po & q.lin([(wn(5.2), y + a + 1.5), (wn(0), y + (a + b) / 2 + 1.9), (wn(-5.4), y + b + 1.5)], .35))
        q.maluj(OKO, q.lin([(wn(5.2), y + a), (wn(2.4), y + a + .35 * (b - a) + .3), (wn(-2.4), y + a + .75 * (b - a) + .3), (wn(-5.3), y + b), (wn(-8.7), y + b + .9)], [.7, 1.2, 1.5, 1.4, .3]))  # gruba kreska z „kocim” ogonkiem
        for u, v, c, d in ((-6.6, 1.0, -9.9, 2.4), (-6.0, .2, -9.7, -.2)):
            q.maluj(OKO, q.lin([(wn(u), y + b + v - .8), (wn(c), y + b + d)], [.95, .3]))
        p.maluj(OKO, p.lin([(wn(-4.4), y - 4.9), (wn(-6.2), y - 6.1)], [.7, .25]))


def usta(m, p, mina):
    x0 = [-7.0 + 14.0 * i / 28 for i in range(29)]
    if mina == "hmph":  # nadąsany dzióbek: kąciki w dół
        p.maluj(OKO, p.lin([(-3.6, 44.3), (-1.6, 45.5), (0, 45.2), (1.6, 45.5), (3.6, 44.3)], [.3, .75, .8, .75, .3])).maluj(SZMINKA, p.wiel([(-2.5, 45.3), (-1.0, 46.6), (0, 46.1), (1.0, 46.6), (2.5, 45.3), (0, 45.5)]))
    else:
        kon = 1.0 if mina in ("zwykla", "dama", "smiech", "zachwyt") else 0
        p.maluj(OKO, p.lin([(x, warga(x) + .1) for x in x0], [.35 + .4 * math.sin(math.pi * i / 28) for i in range(29)]))
        if kon:
            for s in (-1, 1):
                p.maluj(OKO, p.lin([(s * 6.8, warga(6.8)), (s * 7.9, warga(6.8) + .9), (s * 8.3, warga(6.8) + 1.9)], [.6, .55, .25]))
        p.maluj(SZMINKA, p.wiel([(-3.3, warga(3.3) + .2), (-1.25, 47.0), (0, 46.4), (1.25, 47.0), (3.3, warga(3.3) + .2), (0, 45.75)])).maluj(SZMINKA_J, p.el(-1.3, 46.45, .55, .25))
    for s in (-1, 1):  # rumieniec
        r = 1.25 if mina in ("hmph", "zachwyt") else 1.0
        p.maluj("FF8FC4", p.el(s * 13.4, 45.4, 2.7 * r, 1.35 * r))
        if mina == "hmph":
            for i in (-1, 0, 1):
                p.maluj("FF4F97", p.lin([(s * 13.4 + i * 1.5 + .35, 46.1), (s * 13.4 + i * 1.5 - .35, 44.7)], .4))
    p.maluj(OKO, p.el(8.9, 42.3, .5, .5))  # pieprzyk


def brwi(p, mina):
    B = dict(zwykla=((58.2, .5, -14), (59.5, .6, 3)), dama=((59.2, .7, -2), (59.2, .7, -2)), smiech=((59.2, .8, 8), (59.2, .8, 8)), zachwyt=((59.0, .8, 8), (59.0, .8, 8)), hmph=((57.9, .7, -20), (57.9, .7, -20)))
    if mina not in B:
        return
    for s, (y, luk, kat) in zip((-1, 1), B[mina]):
        c, pkt = math.radians(kat), []
        for i in range(9):
            f = i / 4 - 1  # −1 przy nosie
            u, v = f * 3.0, luk * (1 - f * f)
            pkt.append((s * (5.7 + u * math.cos(c) - v * math.sin(c) * -1), y - u * math.sin(c) + v * math.cos(c)))
        p.maluj(OKO, p.lin(pkt, [.35, .8, 1.05, 1.1, 1.05, .95, .8, .6, .35]))


def male(m, k, mina, odsun=.14):
    """sześcioro małych oczu na czole: białko w złotej oprawie; zamknięte: różowe powieki"""
    for i, (x, y) in enumerate(MALE):
        for s in (-1, 1):
            r = (2.15, 2.0, 1.8)[i]
            q = lambda b, rx, ry, dx=0, dy=0, o=0, **kw: krazek_na(m, k, "Glowa", b, s * x, y, rx, ry, odsun + o, dx=dx, dy=dy, **kw)
            if mina in ("smiech", "hmph"):
                q("E070D6", r, r, o=.30)
                w = .55 if mina == "smiech" else -.55
                f, n = sciana_w(m, "Glowa", s * x, y)
                pk = [(s * x + r * 1.05 * math.cos(a), y + w * (-.6 + 1.7 * math.sin(a)) * r * .55) for a in [math.pi * j / 8 for j in range(9)]]
                m.rura(k, OKO, [np.array([u, v, f(u, v)]) + n * (odsun + .42) for u, v in pk], [.2, .34, .42, .46, .48, .46, .42, .34, .2], boki=4)
                continue
            q(OKO, r + .3, r + .3)
            q(BIEL if mina != "zachwyt" else "FFE9F6", r, r, o=.06)
            if mina == "dama":
                f, n = sciana_w(m, "Glowa", s * x, y)
                pk = [(s * x + (r + .3) * math.cos(a), y + .1 + (r + .2) * math.sin(a)) for a in [math.pi * j / 10 for j in range(11)]]
                m.wielokat(k, [np.array([u, v, f(u, v)]) + n * (odsun + .36) for u, v in pk], "C85BDD", n)


def diadem(m):
    """złota opaska, w której siedzi sześcioro małych oczu; na środku serce z perłą"""
    k = "Glowa@diadem"
    m.warstwa(k)
    na = lambda x, y, o: (lambda f, n: np.array([x, y, f(x, y)]) + n * o)(*sciana_w(m, "Glowa", x, y))
    for s in (-1, 1):
        for i, (x, y) in enumerate(MALE):
            r = (2.15, 2.0, 1.8)[i] + .75
            f, n = sciana_w(m, "Glowa", s * x, y)
            pk = [(s * x + r * math.sin(2 * math.pi * j / 14), y + r * math.cos(2 * math.pi * j / 14)) for j in range(14)]
            nitka(m, k, ZLOTO, [np.array([u, v, f(u, v)]) + n * .25 for u, v in pk], .5, boki=4, zamknij=True, gora=n)
        for luk in ([(6.4, 63.5), (7.0, 63.2)], [(12.0, 60.7), (12.6, 60.2)]):
            nitka(m, k, ZLOTO, [na(s * x, y, .25) for x, y in luk], .5, boki=4)
    kulka(m, k, ZLOTO, tuple(na(0, 61.6, .3)), 1.5, boki=8, pas=3)
    kulka(m, k, ROZ, tuple(na(0, 61.6, 1.2)), 1.05, boki=8, pas=3)
    kulka(m, k, PERLA, tuple(na(0, 59.1, .5)), .95, boki=8, pas=3)


def zrenice(m):
    for i in range(1, 9):
        s = -1 if i % 2 else 1
        if i < 3:
            x, y = s * 7.9, OY - .3
            m.kosc("Zrenica%d" % i, "Glowa", (x * K, y * K, -1.76), stale=True)
            k, z = "Zrenica%d" % i, -17.2
            krazek(m, k, "5A0F48", x, y, z - .22, 3.45, 4.8)
            krazek(m, k, "C21C68", x, y - .1, z - .26, 3.0, 4.3)
            krazek(m, k, "FF5F9E", x, y - 2.0, z - .30, 2.3, 2.1)
            krazek(m, k, "240A34", x, y + .2, z - .34, 1.75, 2.8)
            krazek(m, k, "FFFFFF", x + 1.35, y + 2.1, z - .38, 1.25, 1.45)
            krazek(m, k, "FFFFFF", x - 1.4, y - 2.2, z - .38, .6, .7)
        else:
            x, y = MALE[(i - 3) // 2]
            x *= s
            f, n = sciana_w(m, "Glowa", x, y)
            m.kosc("Zrenica%d" % i, "Glowa", tuple(np.array([x, y, f(x, y)]) * K), stale=True)
            k = "Zrenica%d" % i
            krazek_na(m, k, "Glowa", "A3175E", x, y, 1.25, 1.35, .26)
            krazek_na(m, k, "Glowa", "240A34", x, y, .75, .85, .30)
            krazek_na(m, k, "Glowa", "FFFFFF", x, y, .42, .46, .34, dx=.5, dy=.6, os_=(x, y))


def swiecace(m):
    """Oko1–8: rozżarzone na czerwono migdały, jak czerwone oczy z końca odcinka 1"""
    for i in range(1, 9):
        s = -1 if i % 2 else 1
        k = "Oko%d" % i
        if i < 3:
            m.kosc(k, "Glowa", (s * OX * K, OY * K, -1.76), neon=True, stale=True)
            migdal(m, k, s, .62)
        else:
            x, y = MALE[(i - 3) // 2]
            f, n = sciana_w(m, "Glowa", s * x, y)
            m.kosc(k, "Glowa", tuple(np.array([s * x, y, f(s * x, y)]) * K), neon=True, stale=True)
            for b, r, o in (("C2102A", 2.0, .5), ("FF3A2A", 1.65, .56), ("FF8A4A", 1.05, .62), ("FFE9BE", .55, .68)):
                krazek_na(m, k, "Glowa", b, s * x, y, r, r * .8, o, wyk=1.7)


def migdal(m, k, s, o):  # wielkie oko w mroku: migdał pochylony ku nosowi
    for j, (b, r, h) in enumerate((("C2102A", 6.9, 3.7), ("FF2E24", 6.3, 3.1), ("FF7A34", 4.6, 1.95), ("FFE9BE", 2.8, .95))):
        krazek(m, k, b, s * OX, OY, -17.2 - o - .06 * j, r, h, wyk=1.55, kat=-s * 24)


def pajeczyca():
    m = Aktor(K, wierzch=-.5, spod=.9, bok=.12)
    m.kosc("Tulow", "", (0, 3.0, 0)).kosc("Odwlok", "Tulow", (0, 2.5, .5)).kosc("Glowa", "Tulow", (0, 3.9, 0)).kosc("Szczeka", "Glowa", (0, 4.85, -.35)).kosc("Kokarda", "Glowa", (0, 6.75, -.2))
    m.pary(("Kokarda#", "Kokarda", (.25, 6.95, -.25)))
    for i, (x, y, z) in enumerate(BARKI, 1):
        x, y, z = x * K, y * K, z * K
        r, p = RAMIE * K, PRZED * K
        m.pary(("Reka#%da" % i, "Tulow", (x, y, z)), ("Reka#%db" % i, "Reka#%da" % i, (x, y - r, z)), ("Dlon#%d" % i, "Reka#%db" % i, (x, y - r - p, z)), ("Palce#%d" % i, "Dlon#%d" % i, (x, y - r - p - .92, z)), ("Kciuk#%d" % i, "Dlon#%d" % i, (x - .44, y - r - p - .40, z + .05)))
        m.pary(("Drut#%d" % i, "Dlon#%d" % i, (x, y - r - p - .85, z + .3)), ("Sweter#%d" % i, "Reka#%da" % i, (x, y, z)))
    m.kosc("Sweter", "Tulow", (0, 3.0, 0)).kosc("SweterO", "Odwlok", (0, 2.5, .5))

    # głowa i szczęka: ta sama bryła, podzielona linią ust
    m.sciete("Glowa", lambda x, y, z: None if w_szczece(x, y, z) else twarz(x, y, z), GLOWA, px=.25)
    m.sciete("Szczeka", lambda x, y, z: twarz(x, y, z) if w_szczece(x, y, z) else None, GLOWA, px=.25)
    jama(m)
    for P, n in m.fas["Glowa"][:]:  # druga skóra tuż pod spodem: przez szpary cieńsze od piksela widać skórę, a nie pustkę
        w = np.cross(P[1] - P[0], P[2] - P[0])
        w = w / (np.linalg.norm(w) * (1 if w @ np.array(n, float) > 0 else -1))
        c = np.mean(P, 0)
        if not (c[2] < -8 and P[:, 1].min() < 47):
            m.wielokat("Glowa", list(P - w * .1), m._tonuj("Glowa", twarz(*c), w), w)
    # gorset
    m.sciete("Tulow", lambda x, y, z: SLIWKA_C if abs(x) > 3.4 or z > 0 else ROZ, TULOW, px=.5)
    odwlok(m)
    kokarda2(m)
    for i, b in enumerate(BARKI, 1):
        reka(m, i, b)
    KOR = [(20, 8.8, 8.0, 3.2, 0, .3), (30.0, 9.4, 8.5, 3.3), (35.0, 9.8, 9.2, 3.6), (39.5, 7.6, 7.4, 2.9)]
    sweter(m, "Sweter", KOR, 25.0, 38.6, .5, .95, sciagacz=0.0)
    golf(m, "Sweter", [(37.4, 8.0, 7.6, 3.0), (41.4, 6.8, 6.6, 2.7)], 37.4, 41.4, 1.3, 1.1)
    for i in range(8):  # perły idą na wierzch swetra
        a = math.radians(-62 + 124 * i / 7)
        x, y = 9.0 * math.sin(a), 39.2 - 5.0 * math.cos(a)
        kulka(m, "Sweter", PERLA, (x, y, m.przod(KOR, x, y) - 1.2), 1.35, boki=8, pas=3)
    sukienka(m)
    rekaw = [k for k in list(m.w) if k.split("@")[0][-2:] in ("L1", "L2", "L3", "L4") or k.split("@")[0][:4] == "Reka" and k.split("@")[0][4:5] == "L"]
    m.odbij(*rekaw)
    m.odbij(*[k for k in list(m.w) if k.split("@")[0] == "KokardaL"])
    # perły
    for i in range(8):
        a = math.radians(-66 + 132 * i / 7)
        x, y = 7.0 * math.sin(a), 37.6 - 3.6 * math.cos(a)
        kulka(m, "Tulow", PERLA, (x, y, m.przod(TULOW, x, y) - .6), 1.35, boki=8, pas=3)
    for y, r in ((31.7, 1.05), (29.5, 1.3)):  # złota ósemka
        nitka(m, "Tulow", ZLOTO, [(r * math.sin(2 * math.pi * i / 10), y + r * math.cos(2 * math.pi * i / 10), -7.5) for i in range(10)], .42, boki=4, zamknij=True, gora=(0, 0, -1))
    diadem(m)
    zrenice(m)
    swiecace(m)
    for n in MINY:
        k = "Mina_" + n
        m.kosc(k, "Glowa", (0, 5.06, -1.72), stale=True, neon=n == "ciemnosc")
        if n == "ciemnosc":
            for s in (-1, 1):
                migdal(m, k, s, .62)
            continue
        m.warstwa(k + "@gora")
        p, q = Plotno(.25, -18, 18, 40, 64), Plotno(.25, -18, 18, 40, 64)
        oczy(m, p, q, n)
        usta(m, p, n)
        brwi(p, n)
        m.naklej(k, p, -17.2, na="Glowa", odsun=.14)
        m.naklej(k + "@gora", q, -17.2, na="Glowa", odsun=.55)
        male(m, k, n)
    return m


def jama(m):
    """wnętrze ust: podniebienie, boki, tył; na szczęce dno, język i dolna warga. Pierwszy kawałek w głąb ma barwę skóry, więc w szwie zamkniętych ust nic ciemnego nie prześwituje"""
    X = [-7.6 + 15.2 * i / 24 for i in range(25)]
    zt, GR = -6.0, 1.1

    def plat(k, a, b, dol, n):  # a, b: punkty na brzegu otworu (x, y) → pas w głąb
        (xa, ya), (xb, yb) = a, b
        za, zb = m.przod(GLOWA, xa, ya) + .08, m.przod(GLOWA, xb, yb) + .08
        sk = m._tonuj(k, twarz((xa + xb) / 2, (ya + yb) / 2 + dol, -15), (0, 0, -1))
        for c, p, q, r, s in ((sk, za, zb, zb + GR, za + GR), (WINO, za + GR, zb + GR, zt, zt)):
            for w in (((xa, ya, p), (xb, yb, q), (xb, yb, r)), ((xa, ya, p), (xb, yb, r), (xa, ya, s))):
                m.wielokat(k, w, c, n)
    for a, b in zip(X, X[1:]):
        ya, yb = warga(a), warga(b)
        plat("Glowa", (a, ya), (b, yb), .3, (0, -1, 0))
        plat("Szczeka", (a, ya - .02), (b, yb - .02), -.3, (0, 1, 0))
        m.wielokat("Glowa", [(a, ya, zt), (b, yb, zt), (b, 38.6, zt), (a, 38.6, zt)], "4A0A2C", (0, 0, -1))

    def brzeg(y):  # boki jamy: widać je w kącikach, gdy szczęka opada
        x = 7.0
        for _ in range(12):
            x = szeroka(y, x)
        return x
    ys = [38.6, 39.5, 40.4, 41.2, 42.0, 42.8, 43.6, 44.4, 45.2, 46.0, warga(7.6)]
    for s in (-1, 1):
        for y0, y1 in zip(ys, ys[1:]):
            q = [np.array([s * (brzeg(y) + d), y, m.przod(GLOWA, brzeg(y) + d, y) + .08]) for y, d in ((y0, .4), (y0, -.4), (y1, -.4), (y1, .4))]
            for w in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):  # podkładka pod szwem, równoległa do skóry: przez szparę nie widać ścianki pod kątem, więc kreska jej nie zaznacza
                m.sciana("Glowa", w, twarz(q[0][0], q[0][1], -15), n=(0, -.2, -1))
            plat("Glowa", (s * (brzeg(y0) - .4), y0), (s * (brzeg(y1) - .4), y1), 0, (-s, 0, 0))
    m.sciete("Szczeka", JEZYK, [(44.6, 3.6, 4.2, 1.8, 0, -11.6), (45.5, 3.3, 3.9, 1.6, 0, -11.6), (45.9, 2.4, 3.0, 1.2, 0, -11.6)], wieka="g")
    for s in (-1, 1):  # kiełki: schowane, dopóki usta są zamknięte
        m.plyta("Glowa", "FFFFFF", [(s * 2.4, 45.6), (s * 4.4, 45.9), (s * 3.5, 43.4)], -16.4, -15.4)
    p = Plotno(.25, -4, 4, 42, 46)
    p.maluj(SZMINKA, p.el(0, 45.5, 2.7, 1.5) & (p.Y < warga(p.X) - .1)).maluj(SZMINKA_J, p.el(-.8, 44.75, .7, .25))
    m.warstwa("Szczeka@warga")
    m.naklej("Szczeka@warga", p, -17.2, na="Szczeka", odsun=.14)


ODW = [(33.6, 4.0), (32.4, 8.6), (29.4, 14.2), (25.0, 18.8), (20.0, 21.4), (14.5, 21.6), (9.0, 19.4), (4.6, 15.2), (1.6, 10.0), (0.2, 5.0)]  # profil odwłoka od góry: (y, promień), oś w z = 11
OS_Z, BOKI = 11.0, 16
ODW_S = [0.0]
for (_y0, _r0), (_y1, _r1) in zip(ODW, ODW[1:]):
    ODW_S.append(ODW_S[-1] + math.hypot(_y1 - _y0, _r1 - _r0))


def na_odwloku(kat, s, gr=0.0):
    """punkt na odwłoku: kat w ściankach (0 = krawędź na lewo od przodu, 0,5 = środek przodu), s: droga od talii w dół, gr: ile nad powierzchnią"""
    s = min(max(s, 0), ODW_S[-1] - 1e-6)
    j = max(i for i in range(len(ODW_S) - 1) if ODW_S[i] <= s)
    f = (s - ODW_S[j]) / (ODW_S[j + 1] - ODW_S[j])
    (y0, r0), (y1, r1) = ODW[j], ODW[j + 1]
    y, r = y0 + (y1 - y0) * f, r0 + (r1 - r0) * f
    i = math.floor(kat)
    rog = lambda q, y, r: np.array([r * math.sin(2 * math.pi * (q - .5) / BOKI), y, OS_Z - r * math.cos(2 * math.pi * (q - .5) / BOKI)])
    p = rog(i, y, r) * (1 - kat + i) + rog(i + 1, y, r) * (kat - i)
    a = 2 * math.pi * (kat - .5) / BOKI
    n = np.array([math.sin(a) * (y0 - y1), r1 - r0, -math.cos(a) * (y0 - y1)])
    return p + n / np.linalg.norm(n) * gr


def tasma(m, k, barwa, pkt, w, gr=.16):
    """płaska wstążka na odwłoku przez punkty (kat, s); w: szerokość"""
    P = [na_odwloku(a, s, gr) for a, s in pkt]
    N = [na_odwloku(a, s, gr + 1) - p for (a, s), p in zip(pkt, P)]
    L = []
    for i, p in enumerate(P):
        t = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]
        b = np.cross(N[i], t)
        L.append(b / np.linalg.norm(b) * w / 2)
    for i in range(len(P) - 1):
        for q in ((P[i] - L[i], P[i + 1] - L[i + 1], P[i + 1] + L[i + 1]), (P[i] - L[i], P[i + 1] + L[i + 1], P[i] + L[i])):
            m.wielokat(k, q, barwa, N[i] + N[i + 1])


def odwlok(m):
    """krynolina: okrągła i gładka, z kliny jak parasolka; od talii spływa koronkowa pajęczyna, z przodu wielkie serce"""
    m.obrotowa("Odwlok", lambda i, j: SLIWKA if i % 2 else SLIWKA_C, ODW[::-1], boki=BOKI, z=OS_Z)
    m.warstwa("Odwlok@siec")
    for i in range(BOKI):
        tasma(m, "Odwlok@siec", SIEC_C, [(i, s) for s in np.linspace(2, 47, 16)], .5)
        for s, sag in ((9.0, 1.2), (14.4, 1.7), (20.2, 2.1), (26.4, 2.3), (32.8, 2.2), (38.8, 1.8), (44.0, 1.3)):
            tasma(m, "Odwlok@siec", SIEC_C, [(i + q / 6, s - sag * 4 * q / 6 * (1 - q / 6)) for q in range(7)], .5, .14)
    p = Plotno(.25, -8, 8, 4, 22)
    serce = lambda r: p.el(-.5 * r, 12.9 + .32 * r, .56 * r, .56 * r) | p.el(.5 * r, 12.9 + .32 * r, .56 * r, .56 * r) | p.wiel([(-1.03 * r, 12.9 + .16 * r), (1.03 * r, 12.9 + .16 * r), (.12 * r, 12.9 - 1.05 * r), (-.12 * r, 12.9 - 1.05 * r)])
    p.maluj("3A1458", serce(6.3)).maluj(ROZ, serce(5.4)).maluj(ROZ_J, p.el(-2.5, 15.4, 1.25, .8, kat=35))
    m.naklej("Odwlok@siec", p, 0, na="Odwlok", odsun=.3)
    falbana(m)


def falbana(m):
    """falbanka w talii: leży na krynolinie, zakrywa styk z gorsetem"""
    pro, wys = [r for _, r in ODW[:5]], [y for y, _ in ODW[:5]]
    h = lambda x, z: float(np.interp(math.hypot(x, z - OS_Z), pro, wys))
    n = 30
    def kolo(rx, rz, dy, fala):
        w = []
        for i in range(n):
            a = 2 * math.pi * i / n
            q = 1 + (.07 if i % 2 else 0) * fala
            x, z = rx * q * math.sin(a), .9 - rz * q * math.cos(a)
            w.append(np.array([x, h(x, z) + dy + (1.3 if i % 2 else 0) * fala, z]))
        return w
    R = [kolo(6.2, 5.2, 1.4, 0), kolo(8.8, 7.0, 1.3, .6), kolo(10.7, 8.6, .8, 1), kolo(11.6, 9.4, .5, 1)]
    for (A, B), b in zip(zip(R, R[1:]), (ROZ_C, ROZ, KREM)):
        for i in range(n):
            j = (i + 1) % n
            for q in ((A[i], A[j], B[j]), (A[i], B[j], B[i])):
                m.sciana("Tulow", q, b, n=(0, 1, 0))
                m.sciana("Tulow", [v - np.array([0, .25, 0]) for v in q], ROZ_C, n=(0, -1, 0))


def sukienka(m):
    """dół swetra na odwłoku: paski w dół krynoliny, ściągacz, białe zygzaki i serduszko z oczek"""
    k = "SweterO"
    KOL = (GAL_BLEKIT, GAL_FIOLET_C, GAL_FIOLET, GAL_ROZ)
    s, i, KON = 1.0, 0, 34.5
    GR = lambda q: float(np.interp(q, [18, 26], [2.7, .9]))  # u góry grubszy, żeby zakrył falbankę
    pier = lambda q, gr: [na_odwloku(j + 1e-9, q, gr) for j in range(BOKI)]
    def pas(s0, s1, b, g0, g1):
        A, B = pier(s0, g0), pier(s1, g1)
        for j in range(BOKI):
            q = [A[j], A[(j + 1) % BOKI], B[(j + 1) % BOKI], B[j]]
            sr = (q[0] + q[2]) / 2
            for w in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):
                m.sciana(k, w, b, n=sr - np.array([0, 16.0, OS_Z]))
    while s < KON - .1:
        e = min(s + 3.1, KON)
        for q0, q1 in zip([s] + [q for q in ODW_S if s + .05 < q < e - .05], [q for q in ODW_S if s + .05 < q < e - .05] + [e]):
            pas(q0, q1, KOL[i % 4], GR(q0), GR(q1))
        if i % 2 and s > 5:
            tasma(m, k, GAL_NITKA, [(j / 6, s + (.55 if j % 2 else -.55)) for j in range(6 * BOKI + 1)], .7, GR(s) + .2)
        s, i = e, i + 1
    pas(KON, KON + .4, GAL_FIOLET_C, .9, 1.3); pas(KON + .4, KON + 2.6, GAL_FIOLET_C, 1.3, 1.3); pas(KON + 2.6, KON + 3.2, GAL_FIOLET_C, 1.3, 0)
    for j in range(4 * BOKI):  # prążki ściągacza
        tasma(m, k, "9050EA", [((j + .5) / 4, KON + .5), ((j + .5) / 4, KON + 2.5)], .95, 1.42)
    w = 1.15
    p = Plotno(w, -4.5 * w, 4.5 * w, 0, 8 * w)
    a = np.zeros((p.w, p.n), bool)
    for j, rz in enumerate(SERCE):
        for i, c in enumerate(rz):
            a[j + 1, i + 1] = c == "X"
    p.maluj(GAL_NITKA, a)
    p.y1 += 16.2 - 4 * w
    m.naklej(k, p, 0, na="Odwlok", odsun=1.7)


def kokarda2(m):
    """ogromna kokarda z włóczki: dwie pętle ze zwojów i supeł; końce pętli idą w górę, więc w ciemności wyglądają jak rogi. Z tyłu dwa luźne końce z pomponami"""
    n = 14
    C = krzywa([(-1.5, 69.0), (-8.5, 67.3), (-17.0, 68.6), (-23.4, 73.2), (-26.4, 80.4), (-26.8, 87.2), (-25.4, 92.6), (-22.6, 87.0), (-18.6, 81.2), (-13.0, 76.8), (-6.8, 73.9), (-1.5, 72.2)], 33)  # obrys pętli; czubek (punkt 18) jest ostry i patrzy w górę, bo to on robi rogi
    GR = [1.95 - 1.1 * math.exp(-((i - 18) / 2.4) ** 2) for i in range(34)]
    pol = lambda i0, i1: [C[int(q)] * (1 - q % 1) + C[min(int(q) + 1, 33)] * (q % 1) for q in np.linspace(i0, i1, n + 1)]
    A, B = pol(0, 18), pol(33, 18)  # oba brzegi od supła do czubka
    S = [(a + b) / 2 for a, b in zip(A, B)]
    zw = lambda f, z, do: [(*(s + (a - s) * (1 - f)), z) for a, s in list(zip(A, S))[:do]] + [(*(s + (b - s) * (1 - f)), z) for b, s in list(zip(B, S))[:do][::-1]]
    for z, b in ((-6.6, ROZ), (-3.4, ROZ_J), (-.2, ROZ)):
        nitka(m, "KokardaL", b, [(*q, z) for q in C], GR, boki=6, gora=(0, 0, -1))
    for z, b in ((-5.6, ROZ_C), (-1.4, ROZ_C)):
        nitka(m, "KokardaL", b, zw(.52, z, n - 1), 1.6, boki=6, gora=(0, 0, -1))
    for i in range(n):  # wnętrze pętli
        for z, d in ((-4.2, -1), (-2.6, 1)):
            m.wielokat("KokardaL", [(*A[i], z), (*A[i + 1], z), (*B[i + 1], z), (*B[i], z)] if i < n - 1 else [(*A[i], z), (*A[i + 1], z), (*B[i], z)], WNETRZE, (0, 0, d))
    kulka(m, "Kokarda", ROZ_C, (0, 70.4, -3.4), 4.2, boki=10, pas=5)
    for x, r, b in ((-2.7, 4.3, ROZ_C), (0, 4.9, ROZ), (2.7, 4.3, ROZ_C)):  # trzy zwoje supła
        nitka(m, "Kokarda", b, [(x, 70.4 + r * math.cos(2 * math.pi * i / 12), -3.4 - 1.12 * r * math.sin(2 * math.pi * i / 12)) for i in range(12)], 1.55, boki=6, zamknij=True, gora=(1, 0, 0))
    for s, dl in ((-1, 1.0), (1, .86)):  # luźne końce na plecach
        pk = krzywa([(s * 2, 71.0, 0), (s * 6, 71.6, 7), (s * 10.2, 67.0, 13.4), (s * 11.6, 69 - 11 * dl, 16.2), (s * 11.0, 69 - 21 * dl, 16.6), (s * 9.6, 69 - 27 * dl, 16.0)], 14)
        nitka(m, "Kokarda", ROZ, pk, 1.35, boki=6)
        kulka(m, "Kokarda", ROZ_J, tuple(pk[-1] - np.array([0, 2.2, 0])), 3.1, boki=10, pas=5)


def reka(m, i, b):
    x, y, z = -b[0], b[1], b[2]
    A, B = "RekaL%da" % i, "RekaL%db" % i
    kulka(m, A, KAPTUR, (x, y, z), 2.9, boki=8, pas=4)
    m.rura(A, KAPTUR, [(x, y, z), (x, y - 7, z), (x, y - 14, z), (x, y - RAMIE, z)], [2.5, 2.3, 1.9, 1.6], boki=8, obrot=22.5)
    kulka(m, B, KAPTUR, (x, y - RAMIE, z), 2.0, boki=8, pas=4)
    y1 = y - RAMIE
    n = 8
    m.rura(B, lambda j, k_: ROZ if j % 2 else SLIWKA, [(x, y1 - PRZED * j / n, z) for j in range(n + 1)], [1.6, 1.85, 2.0, 2.05, 2.0, 1.9, 1.75, 1.6, 1.5], boki=8, obrot=22.5)
    m.rura(B, KREM, [(x, y1 + .5, z), (x, y1 - .1, z), (x, y1 - 1.3, z), (x, y1 - 1.9, z)], [1.7, 2.45, 2.45, 1.7], boki=8, obrot=22.5)
    rekawica(m, "DlonL%d" % i, "PalceL%d" % i, "KciukL%d" % i, x, y1 - PRZED, z)
    # drut w dłoni: idzie w poprzek palców
    D = "DrutL%d" % i
    yd = y1 - PRZED - 8.5
    m.rura(D, ZLOTO, [(x + 16, yd, z + 3), (x - 9, yd, z + 3)], .55, boki=6)
    kulka(m, D, ROZ, (x - 9.4, yd, z + 3), 1.3, boki=8, pas=3)
    # rękaw swetra: do łokcia, ściągacz na dole
    REK = [(y - RAMIE - .5, 2.0, 2.0, .8, x, z), (y - 12, 2.5, 2.5, 1.0, x, z), (y - 4, 3.0, 3.0, 1.2, x, z), (y + 1.5, 3.0, 3.0, 1.2, x, z), (y + 3.4, 1.6, 1.6, .7, x, z)]
    sweter(m, "SweterL%d" % i, REK, y - 18.6, y + 2.4, .55, .95)


def rekawica(m, D, P, C, x, y, z):
    """rękawica bramkarska; nadgarstek w (x, y, z), palce w dół, wnętrze w tył, kciuk w stronę +X. Na wnętrzu serduszko, na wierzchu kremowe ochraniacze"""
    m.sciete(D, ZLOTO, [(y - 2.6, 3.5, 2.7, 1.3, x, z), (y - .4, 3.1, 2.4, 1.1, x, z), (y + 1.2, 2.5, 2.0, .9, x, z)])
    kol = lambda u, v, w: KREM if w > z + .2 else ROZ
    m.warstwa(D + "@dlon")
    m.sciete(D + "@dlon", kol, [(y - 9.8, 5.0, 1.9, .9, x, z), (y - 8.4, 5.4, 2.3, 1.0, x, z), (y - 5.0, 5.2, 2.5, 1.1, x, z), (y - 2.4, 3.7, 2.2, 1.0, x, z)])
    for dx, dl in ((-3.95, 4.9), (-1.32, 5.9), (1.32, 5.7), (3.95, 4.6)):
        kn = y - 9.2 - dl * .5
        m.sciete(P, lambda u, v, w: KREM if w > z + .2 or abs(v - kn) < .95 and w < z - .9 else ROZ, [(y - 9.2 - dl, .8, .9, .4, x + dx, z), (y - 9.2 - dl + .9, 1.22, 1.35, .5, x + dx, z), (y - 8.6, 1.28, 1.5, .5, x + dx, z)])
    m.rura(C, KREM, [(x + 3.8, y - 3.6, z + .5), (x + 6.2, y - 6.0, z + .8), (x + 7.4, y - 9.0, z + .8)], [1.5, 1.5, 1.05], boki=8, obrot=22.5)
    p = Plotno(.25, -4, 4, y - 10, y - 3)
    ser = lambda X, Y, r: p.el(X - .5 * r, Y + .32 * r, .56 * r, .56 * r) | p.el(X + .5 * r, Y + .32 * r, .56 * r, .56 * r) | p.wiel([(X - 1.03 * r, Y + .16 * r), (X + 1.03 * r, Y + .16 * r), (X, Y - 1.05 * r)])
    naklej_tyl(m, D + "@dlon", p.maluj(ROZ_J, ser(0, y - 6.5, 2.7)), D + "@dlon", dx=x)
    p = Plotno(.25, -4, 4, y - 10, y - 3)
    p.maluj(KREM, ser(0, y - 6.4, 2.5))
    p.x0 -= x
    m.naklej(D + "@dlon", p, 0, na=D + "@dlon", odsun=.1)


def sama_rekawica(prawa=False):
    """nadgarstek w punkcie (0, 0, 0), więc r:ustaw(p:kosc("DlonL1")) kładzie ją dokładnie na dłoni pajęczycy"""
    m = Aktor(K, wierzch=-.5, spod=.9, bok=.12)
    q = -1 if prawa else 1
    m.kosc("Dlon", "", (0, 0, 0)).kosc("PalceL", "Dlon", (0, -.92, 0)).kosc("Kciuk", "Dlon", (q * .44, -.40, .05))
    if not prawa:
        rekawica(m, "Dlon", "PalceL", "Kciuk", 0, 0, 0)
        return m
    m2 = sama_rekawica()  # prawa: lustro lewej
    for k in list(m2.w):
        if k not in m.w:
            m.warstwa(k, m2.w[k][1], k in m2.neon)
        m.wiel[k] = [([(-x, y, z) for x, y, z in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in m2.wiel[k]]
    return m


if __name__ == "__main__":
    zapisz2(pajeczyca(), "pajeczyca")
    zapisz2(sama_rekawica(), "rekawica", kod="pajeczyca")
    zapisz2(sama_rekawica(True), "rekawica_p", kod="pajeczyca")
