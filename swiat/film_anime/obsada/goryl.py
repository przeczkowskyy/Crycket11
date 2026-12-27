# -*- coding: utf-8 -*-
"""goryl: bramkarz-kolos i czarny charakter (7,5 studa, w filmie do 6 razy większy), groźny i śmieszny naraz: wielkie bary i rękawice, mała głowa z ciężkim czołem, maleńkie spodenki, opaska kapitana.
python -B swiat/film_anime/obsada/goryl.py → goryl.luau
Ręce i nogi wiszą pionowo (łokieć i nadgarstek mają x, z barku), wnętrze dłoni patrzy w tył; palce zginają się przy pochyleniu −60…−90. Szczęka: −25…−45 otwiera; w środku górne i dolne zęby, język i gardło.
Miny: czerwone oczy (warstwa @swieci) to neon, wał nad oczami należy do miny, więc czoło też gra; `zamkniete` (ponad umowę) to groźna twarz, zanim oczy się zapalą."""
from klocki import *  # noqa: F401,F403

FUTRO, FUTRO_C, FUTRO_J, SREBRO, SREBRO_C, SKORA, SKORA_C, SKORA_J = "4B4570", "3B3660", "5D5686", "BDBBDC", "A19ECA", "9A92BC", "6A6290", "ADA5CC"
REKAW, REKAW_C, REKAW_J, MANKIET, DLON = "FFC62E", "F0A01E", "FFDB6A", "2E2748", "F6F2FF"
SPOD, SPOD_C, BUT, BUT_J, OKO, BIALY, USTA, GARDLO, JEZYK, JEZYK_J = "FFC62E", "E89A1C", "2B2744", "4A4478", "1B1838", "FFFFFF", "7A1730", "3E0A20", "F0404E", "FF7A80"
KOK, KOK_C, CZERWONE, ROZ = "FF7EB0", "E0508C", "FF2A22", "FF8FB4"
MINY = ("grozna", "drwiaca", "smiech", "ryk", "szok", "slodka", "oczko", "zamkniete")
OX, OY = 3.35, 52.8  # środek oka


def kosmyk(m, k, a, b, r, barwa=FUTRO, plas=.7):
    """ostry kosmyk futra od a do b"""
    a, b = np.array(a, float), np.array(b, float)
    m.rura(k, barwa, [a - (b - a) * .15, a + (b - a) * .35, b], [(r * .9, r * .9 * plas), (r, r * plas), (.05, .05)], ksztalt=KS)


def wal(m, n, lista, barwa=FUTRO_C):
    """ciężki wał brwiowy: dla każdej strony (x od osi, y, długość, grubość, kąt (+ gniew), wygięcie)"""
    for s, (x, y, dl, gr, kat, luk) in zip((-1, 1), lista):
        c, pkt = math.radians(kat), []
        for f in (-1, -.5, 0, .5, 1):
            u, v = f * dl / 2, luk * (1 - f * f)
            Y = y + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * (x + u * math.cos(c) - v * math.sin(c)), Y, -14.0 + max(0, Y - 56.6) * .75 + abs(f) ** 3 * (.9 if f > 0 else .2)))
        m.rura("Mina_" + n, barwa, pkt, [(gr * q, 1.75 * q) for q in ((.95, 1.05, 1.05, .95, .6) if kat >= 0 else (.8, 1, 1.05, 1, .65))], ksztalt=KS, gora=(0, 1, 0))


def oczy(m, n):
    k, sw = "Mina_" + n, "Mina_" + n + "@swieci"
    p, q = Plotno(.125, -8, 8, 44, 60), Plotno(.125, -8, 8, 44, 60)
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę nosa
        if n in ("grozna", "ryk"):
            d = .35 if n == "ryk" else 0
            ksz = [(wn(2.25), y - 1.5 - d), (wn(1.5), y - 2.05 - d), (wn(-1.2), y - 1.55 - d), (wn(-2.6), y + .2), (wn(-2.75), y + 1.9), (wn(1.0), y + .75), (wn(2.35), y - .2)]
            p.maluj(OKO, p.wiel(ksz) | p.lin(ksz + ksz[:1], 1.0))
            r = q.wiel(ksz)
            if n == "ryk":
                q.maluj("FF2A22", r).maluj("FF8A3C", r & q.el(x + s * .1, y - .5, 2.3, 1.75)).maluj("FFF0C8", r & q.el(x + s * .1, y - .6, 1.65, 1.15))
                continue
            q.maluj("C40A1C", r).maluj(CZERWONE, r & q.el(x - s * -.2, y - .3 - d, 1.75, 1.9)).maluj("FFB070", r & q.el(x + s * .1, y - .35 - d, .85, .95)).maluj("FFF6E0", r & q.el(x + s * .1, y - .35 - d, .42, .5))
        elif n == "zamkniete":  # groźna twarz z zamkniętymi oczami, zanim się zapalą
            p.maluj(OKO, p.lin([(wn(2.1), y - 1.25), (wn(.3), y - 1.35), (wn(-2.6), y - .2)], [.5, .95, .4]))
        elif n == "drwiaca":  # patrzy z góry spod ciężkich powiek
            g = y + (.55 if s < 0 else 1.15)
            oko = p.el(x, y - .1, 2.45, 2.1, 2.3)
            p.maluj(OKO, p.el(x, y - .1, 2.85, 2.5, 2.3)).maluj("F3ECFF", oko).maluj("D21F38", p.el(x + .25, y - .75, 1.15, 1.25) & oko).maluj(OKO, p.el(x + .25, y - .8, .55, .65) & oko).maluj(BIALY, p.el(x - .2, y - .2, .3, .3) & oko)
            pow_ = p.el(x, y - .1, 2.85, 2.5, 2.3) & p.wiel([(wn(4), y + 5), (wn(4), g - .35), (wn(-4), g + .45), (wn(-4), y + 5)])
            p.maluj(SKORA_C, pow_).maluj(OKO, p.lin([(wn(2.9), g - .25), (wn(-3.0), g + .4)], .62))
            p.maluj(SKORA_C, p.lin(p.luk(x, y - .9, 2.4, 2.3, 215, 325), .35))
        elif n == "smiech":  # zaciśnięte ze śmiechu „∩ ∩”, w kącikach łzy
            p.maluj(OKO, p.lin(p.luk(x, y - 1.7, 2.35, 2.9, 8, 172), [.9 + .75 * math.sin(math.pi * i / 24) for i in range(25)]))
            lz = p.el(wn(-2.55), y - 3.0, .82, .92) | p.wiel([(wn(-1.9), y - 2.7), (wn(-3.2), y - 2.7), (wn(-2.35), y - 1.3)])
            p.maluj("4FB4FF", lz).maluj("C9EEFF", p.el(wn(-2.55) - .22, y - 2.9, .32, .42))
        elif n == "szok":  # źrenice jak kropki
            p.maluj(OKO, p.el(x, y + .2, 3.0, 3.35, 2.2)).maluj(BIALY, p.el(x, y + .2, 2.5, 2.85, 2.2)).maluj(OKO, p.el(x - s * .1, y + .1, .42, .46))
        elif n == "oczko" and s > 0:  # mrugnięcie
            p.maluj(OKO, p.lin(p.luk(x + .1, y - 1.4, 2.7, 2.7, 8, 172), [.55 + .7 * math.sin(math.pi * i / 24) for i in range(25)]))
            for a in (22, 48, 74):
                c = math.radians(a)
                p.maluj(OKO, p.lin([(x + 2.6 * math.cos(c), y - 1.3 + 2.8 * math.sin(c)), (x + 3.75 * math.cos(c), y - 1.3 + 3.9 * math.sin(c))], [.5, .25]))
        else:  # słodkie: ogromne, z iskrami; w „oczko” zamiast źrenicy gwiazdka
            y += .35
            p.maluj(OKO, p.el(x, y, 3.15, 4.0, 2.25))
            t = p.el(x, y - .2, 2.7, 3.45, 2.2)
            p.maluj("5A2AA8", t).maluj("A24BE0", t & p.pas(y1=y + .5)).maluj("E57AF0", t & p.pas(y1=y - 1.4)).maluj("FFD0F6", t & ~p.el(x, y + .8, 2.75, 3.45, 2.2) & p.pas(y1=y - 1.4))
            if n == "oczko":
                gw = lambda r, ry: [(x + r * f * math.cos(math.radians(90 + 36 * i)), y - .1 + ry * f * math.sin(math.radians(90 + 36 * i))) for i, f in enumerate([1, .47] * 5)]
                p.maluj("FFB52E", p.wiel(gw(2.35, 2.6))).maluj("FFE94A", p.wiel(gw(1.9, 2.1))).maluj(BIALY, p.wiel(gw(.95, 1.05)))
                p.maluj(BIALY, p.el(x - 1.55, y + 2.1, .55, .6))
            else:
                p.maluj("231040", p.el(x, y + .1, 1.35, 1.95))
                for dx, dy, rx, ry in ((-.95, 1.6, 1.15, 1.35), (1.15, -1.55, .68, .78), (1.2, 1.55, .42, .48), (-1.25, -1.0, .42, .46), (.1, -2.5, .36, .34)):
                    p.maluj(BIALY, p.el(x + dx, y + dy, rx, ry, 2.5))
            p.maluj(OKO, p.lin(p.luk(x, y, 2.95, 3.8, 25, 155), .75))
            for a in (28, 50):  # rzęsy
                c = math.radians(a)
                p.maluj(OKO, p.lin([(x + s * 2.8 * math.cos(c), y + 3.6 * math.sin(c)), (x + s * 4.2 * math.cos(c), y + 4.7 * math.sin(c))], [.7, .25]))
        if n in ("slodka", "oczko"):  # rumieniec: pulchne różowe policzki po bokach pyska
            m.sciete(k, ROZ, [(47.6, 1.0, .7, .45, s * 5.9, -13.6), (48.2, 1.75, 1.1, .75, s * 6.1, -13.7), (49.2, 1.75, 1.1, .75, s * 6.1, -13.7), (49.8, 1.0, .7, .45, s * 5.9, -13.6)])
            for a in (-1, 0, 1):
                m.kloc(k, "FF5F94", (s * 6.3 + a * .72, 48.7, -14.75), (.26, 1.1, .2), (0, 0, -24), bez="t")
    m.naklej(k, p, -14.1, odsun=.16)
    if q.jest().any():
        m.warstwa(sw, neon=True)
        m.naklej(sw, q, -14.1, odsun=.34)
    s1 = lambda *a: (a, a)
    if n in ("grozna", "ryk", "zamkniete"):
        wal(m, n, s1(3.5, 55.4, 7.6, 1.55, 24 if n == "ryk" else 20, -.25))
        for x, h in ((-.62, 1.5), (.62, 1.5)):  # zmarszczki nad nosem
            m.klocek(k, FUTRO_C, x - .3, x + .3, 52.2, 52.2 + h, -14.9, -14)
    elif n == "drwiaca":
        wal(m, n, ((3.5, 55.0, 7.0, 1.4, 7, .1), (3.6, 57.0, 7.0, 1.35, -6, .9)))
    elif n == "smiech":
        wal(m, n, s1(3.6, 56.8, 6.8, 1.25, -10, .9))
    elif n == "szok":
        wal(m, n, s1(3.6, 58.0, 6.0, 1.05, -14, .9))
    else:
        wal(m, n, s1(3.7, 58.5, 3.4, .55, -8, .6))
    if n == "ryk":  # żyłka złości na czole
        w = Plotno(.125, -9, -2, 54, 63)
        for a in range(4):
            c, d = math.cos(math.radians(45 + 90 * a)), math.sin(math.radians(45 + 90 * a))
            w.maluj("FF3B2E", w.lin([(-5.2 + 1.45 * (c - .45 * d), 56.5 + 1.45 * (d + .45 * c)), (-5.2 + .55 * c, 56.5 + .55 * d), (-5.2 + 1.45 * (c + .45 * d), 56.5 + 1.45 * (d - .45 * c))], [.3, .62, .3]))
        m.naklej(k, w, -15.75)
    if n == "szok":  # wielka kropla potu na skroni (bryła, żeby było ją widać z każdej strony)
        m.sciete(k, "7CCBFF", [(52.6, .5, .5, .2, -8.0, -12.2), (53.2, 1.15, 1.0, .5, -8.0, -12.2), (54.4, 1.2, 1.05, .5, -8.0, -12.2), (55.8, .7, .6, .3, -7.8, -12.0), (57.6, .08, .08, .03, -7.5, -11.7)])
        m.klocek(k, BIALY, -8.6, -8.1, 53.7, 54.5, -13.4, -13.1)


def goryl():
    m = Aktor(.125, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Tulow", "", (0, 2.3, .1)).kosc("Klatka", "Tulow", (0, 3.4, .1)).kosc("Glowa", "Klatka", (0, 5.7, -.5)).kosc("Szczeka", "Glowa", (0, 5.85, -.95))
    m.pary(("Reka#1", "Klatka", (2.45, 5.35, 0)), ("Reka#2", "Reka#1", (2.45, 3.65, 0)), ("Dlon#", "Reka#2", (2.45, 2.05, 0)))
    m.pary(("Palec#", "Dlon#", (2.05, 1.05, -.1)), ("Kciuk#", "Dlon#", (1.75, 1.75, -.2)), ("Palce#", "Dlon#", (2.65, 1.05, 0)))
    m.pary(("Noga#1", "Tulow", (.85, 2.1, .1)), ("Noga#2", "Noga#1", (.85, 1.35, .1)), ("Stopa#", "Noga#2", (.85, .62, .1)))
    m.kosc("Kokarda", "Glowa", (0, 7.4, -.6))

    # brzuch zwisa nad maleńkimi spodenkami
    m.sciete("Tulow", FUTRO, [(14, 6.5, 5.5, 2.2, 0, .8), (18, 9.4, 7.4, 3, 0, .8), (23.5, 11.3, 9.3, 3.6, 0, .2), (28, 11.2, 9.0, 3.6, 0, .3), (33, 9.8, 7.4, 3, 0, .8)])
    m.warstwa("Tulow@skora").sciete("Tulow@skora", SKORA, [(20.3, 4.4, 1.4, 1.1, 0, -7.6), (22.6, 6.4, 1.6, 1.3, 0, -8.3), (28.0, 6.6, 1.6, 1.3, 0, -8.2), (33.4, 5.6, 1.4, 1.1, 0, -6.5)])
    m.sciete("Tulow@skora", SKORA_C, [(23.4, .5, .3, .2, 0, -9.9), (24.0, .8, .3, .2, 0, -9.9), (24.5, .5, .3, .2, 0, -9.9)])  # pępek
    m.warstwa("Tulow@spodenki")
    m.sciete("Tulow@spodenki", SPOD, [(13.4, 7.4, 6.2, 2.4, 0, .8), (16.5, 9.9, 7.9, 3, 0, .8), (19.6, 10.6, 8.3, 3.2, 0, .8)])
    m.opaska("Tulow@spodenki", BIALY, [(18.5, 10.35, 8.17, 3.13, 0, .8), (21.3, 10.52, 8.52, 3.35, 0, .45)], 18.5, 21.3, .6)
    p = Plotno(.25, -8, 8, 13, 20)  # numer 1: bramkarz
    p.maluj(MANKIET, p.pas(14.3, 18.6, 3.5, 5.0) | p.pas(14.3, 15.2, 2.7, 5.8) | p.wiel([(3.6, 18.6), (2.6, 17.6), (2.6, 16.9), (3.6, 17.5)]))
    m.naklej("Tulow@spodenki", p, -7.1, na="Tulow@spodenki")

    # klatka: litera V, z przodu skóra na piersiach, z tyłu srebrny grzbiet w kosmykach
    def grzbiet(x, y, z):
        if z > 5.5 and abs(x) < 12.5 - max(0, 33 - y) * .7:
            w = (y - 26) / 4.4
            nr = math.floor(w)
            zab = abs(((x + (2.2 if nr % 2 else 0)) % 4.4) - 2.2) / 2.2  # ząbkowany dół każdego rzędu
            if w - nr < .42 * zab:
                nr -= 1
            if 0 <= nr < 5:
                return SREBRO if nr % 2 else SREBRO_C
        return FUTRO
    m.sciete("Klatka", grzbiet, [(26, 9.8, 7.4, 3, 0, .8), (31, 13.2, 9.2, 3.8, 0, .8), (37, 16.8, 10.6, 4.4, 0, .8), (42, 18.0, 10.6, 4.4, 0, .8), (46.5, 15.0, 9.2, 4, 0, 1.4), (50, 9.0, 6.6, 3, 0, 2.2)], px=.5)
    m.warstwa("Klatka@skora")
    for s in (-1, 1):
        m.sciete("Klatka@skora", SKORA, [(34.4, 4.4, 1.5, 1.1, s * 6.1, -9.2), (36.4, 6.0, 2.0, 1.5, s * 6.5, -9.8), (41.4, 6.3, 2.0, 1.5, s * 6.8, -9.8), (44.2, 5.0, 1.3, 1.0, s * 6.4, -8.6)])
    for i in range(2):  # żebra mięśni brzucha
        m.sciete("Klatka@skora", SKORA, [(27.0 + 3.6 * i, 5.0, 1.2, .9, 0, -7.0 - i * .9), (28.0 + 3.6 * i, 5.8, 1.5, 1.1, 0, -7.3 - i * .9), (29.6 + 3.6 * i, 5.8, 1.5, 1.1, 0, -7.6 - i * .9), (30.6 + 3.6 * i, 5.0, 1.2, .9, 0, -7.7 - i * .9)])

    # głowa: mała, z grzebieniem futra i bokobrodami
    m.sciete("Glowa", FUTRO, [(43.5, 5.4, 5.2, 2, 0, -4.4), (46.5, 7.3, 7.0, 2.6, 0, -5), (53, 7.7, 7.4, 2.8, 0, -5), (56.5, 7.2, 7.0, 2.6, 0, -4.8), (59, 5.2, 5.8, 2.2, 0, -4.2), (60.6, 2.6, 4.2, 1.4, 0, -3.6)])
    for s in (-1, 1):
        kosmyk(m, "Glowa", (s * 6.6, 50, -8.6), (s * 10.2, 45.6, -9.0), 2.3)
        kosmyk(m, "Glowa", (s * 6.8, 47.2, -6.6), (s * 9.6, 42.6, -7.0), 2.1)
        m.sciete("Glowa", SKORA, [(50.2, .9, 1.4, .5, s * 8.1, -4.6), (51.4, 1.4, 2.1, .8, s * 8.3, -4.6), (54.4, 1.4, 2.1, .8, s * 8.3, -4.6), (55.6, .9, 1.4, .5, s * 8.1, -4.6)])  # uszy
    for a, b, r in (((0, 59.4, -5.4), (.5, 63.4, -4.2), 2.0), ((2.6, 58.8, -5.2), (4.6, 62.0, -4.0), 1.8), ((-2.6, 58.8, -5.2), (-4.2, 61.6, -4.0), 1.8), ((0, 59.2, -1.6), (-.4, 62.0, .8), 1.9)):
        kosmyk(m, "Glowa", a, b, r)
    # twarz: jaśniejsza skóra, ciemniej wokół oczu
    m.warstwa("Glowa@twarz")
    twarz = lambda x, y, z: SKORA if y < 50.2 else SKORA_C if ((abs(x) - 3.3) / 3.7) ** 2 + ((y - 52.6) / 4.7) ** 2 < 1 else FUTRO  # wokół oczu serce, nad nosem klin futra
    m.sciete("Glowa@twarz", twarz, [(45.6, 4.6, 1.5, 1.1, 0, -12.2), (48, 6.3, 1.9, 1.5, 0, -12.2), (55.8, 6.4, 1.9, 1.5, 0, -12.2), (57.4, 5.4, 1.5, 1.1, 0, -12.1), (59.0, 3.6, .9, .7, 0, -10.9)], px=.25)
    # pysk z nosem; pod spodem gardło i górne zęby (przy zamkniętej buzi schowane w szczęce)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", SKORA_J, [(46.7, 5.0, 2.7, 1.9, 0, -13.6), (47.6, 5.3, 3.0, 2.1, 0, -13.6), (49.4, 4.5, 2.7, 1.9, 0, -13.5), (50.9, 2.7, 1.7, 1.2, 0, -13.4)])
    m.sciete("Glowa@pysk", SKORA_C, [(48.4, 2.3, 1.0, .8, 0, -16.0), (49.6, 2.7, 1.2, .9, 0, -15.7), (50.9, 1.5, .9, .6, 0, -15.0)])  # nos
    for s in (-1, 1):
        m.klocek("Glowa@pysk", OKO, s * 1.2 - .55, s * 1.2 + .55, 48.8, 49.6, -17.05, -16.4)
    m.warstwa("Glowa@zeby")
    m.klocek("Glowa@zeby", GARDLO, -4.4, 4.4, 42.6, 46.9, -12.6, -6.6, bez="g")
    for i in range(6):
        x, z = (i - 2.5) * 1.55, -15.6 + abs(i - 2.5) ** 2 * .16
        d = 2.7 if i in (0, 5) else 2.15
        m.sciete("Glowa@zeby", BIALY, [(46.8 - d, .62, .5, .15, x, z), (46.8 - d + .35, .73, .62, .2, x, z), (46.9, .73, .62, .2, x, z)], wieka="d")

    # szczęka: szeroka, z wystającymi kłami
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 46.65 and z < -6 else SKORA_J if z < -5.2 else FUTRO, [(41.6, 3.8, 4.4, 1.9, 0, -11.2), (43.2, 5.4, 5.6, 2.5, 0, -11.4), (46.7, 5.9, 6.0, 2.7, 0, -11.2)], px=.5)
    m.warstwa("Szczeka@zeby")
    m.sciete("Szczeka@zeby", JEZYK, [(46.5, 2.9, 3.6, 1.4, 0, -11.6), (47.6, 2.6, 3.3, 1.3, 0, -11.7), (48.0, 1.9, 2.6, 1.0, 0, -11.8)], wieka="g")
    m.klocek("Szczeka@zeby", JEZYK_J, -.35, .35, 47.9, 48.1, -13.8, -9.8, bez="d")
    for i in range(4):
        x = (i - 1.5) * 1.6
        m.sciete("Szczeka@zeby", BIALY, [(46.4, .74, .6, .2, x, -16.5 + abs(i - 1.5) * .15), (47.9, .74, .6, .2, x, -16.5 + abs(i - 1.5) * .15), (48.25, .62, .48, .15, x, -16.5 + abs(i - 1.5) * .15)], wieka="g")
    for s in (-1, 1):
        m.sciete("Szczeka@zeby", BIALY, [(46.2, 1.0, .8, .3, s * 4.25, -15.9), (48.6, .95, .75, .3, s * 4.3, -16.1), (50.4, .2, .18, .06, s * 4.4, -16.3)])

    # ręka: bark jak kula, gruby biceps, przedramię z kosmykami
    X = -19.6
    ramie = [(26.0, 4.2, 4.4, 1.6, X, 0), (28.6, 5.4, 5.6, 2.0, X, 0), (33.5, 6.2, 6.3, 2.3, X, 0), (37.5, 7.4, 7.4, 2.8, X, 0), (42.6, 8.4, 8.3, 3.2, X, 0), (47.0, 7.2, 7.2, 2.8, X + .5, 0), (49.8, 4.2, 4.6, 1.8, X + 1.4, 0)]
    m.sciete("RekaL1", FUTRO, ramie)
    for a, b, r in (((X - 6.6, 41, -2.5), (X - 10.4, 36.4, -3.2), 2.2), ((X - 6.6, 41, 2.6), (X - 10.0, 35.6, 3.6), 2.2), ((X - 6.4, 45.4, 0), (X - 11.0, 42.0, .4), 2.4)):
        kosmyk(m, "RekaL1", a, b, r)
    m.sciete("RekaL2", FUTRO, [(14.6, 4.6, 4.6, 1.8, X, 0), (18, 5.8, 5.8, 2.2, X, 0), (23, 7.2, 7.2, 2.8, X, 0), (27.6, 6.6, 6.6, 2.6, X, 0), (31.2, 4.6, 4.8, 1.8, X, 0)])
    for a, b, r in (((X - 5.2, 26.5, 2.0), (X - 9.8, 22.4, 3.2), 2.2), ((X - 5.4, 22.6, 1.2), (X - 9.2, 18.2, 2.2), 2.0), ((X - 1.5, 26.5, 6.0), (X - 2.4, 21.4, 9.8), 2.2)):
        kosmyk(m, "RekaL2", a, b, r)

    # rękawica bramkarska: ciemny mankiet z rzepem, żółty grzbiet z poduszkami, białe wnętrze (patrzy w tył)
    mank = [(13.0, 5.6, 5.0, 1.9, X, 0), (14.4, 6.4, 5.9, 2.2, X, 0), (18.6, 7.2, 6.9, 2.6, X, 0), (19.7, 6.1, 5.9, 2.2, X, 0)]
    m.sciete("DlonL", MANKIET, mank).opaska("DlonL", BIALY, mank, 15.0, 17.6, .5)
    m.sciete("DlonL", REKAW_C, [(14.9, 2.4, .8, .5, X + 2.4, -6.6), (17.5, 2.4, .8, .5, X + 2.4, -6.9)])  # rzep
    m.warstwa("DlonL@dlon")
    m.sciete("DlonL@dlon", lambda x, y, z: DLON if z > .6 else REKAW, [(6.8, 5.6, 3.0, 1.4, X - .4, 0), (8.4, 6.2, 3.7, 1.7, X - .4, 0), (12.0, 6.2, 4.0, 1.8, X - .4, 0), (14.2, 5.2, 3.9, 1.7, X - .2, 0)], px=.5)
    for dx in (3.3, -.4, -4.1):  # poduszki nad palcami
        m.sciete("DlonL@dlon", REKAW_J, [(8.2, 1.3, .8, .55, X - .4 + dx, -3.6), (9.4, 1.5, 1.0, .65, X - .4 + dx, -3.7), (11.6, 1.5, 1.0, .65, X - .4 + dx, -3.9), (12.6, 1.1, .7, .5, X - .4 + dx, -3.8)])
    m.sciete("DlonL@dlon", REKAW_J, [(9.6, 3.4, .5, .4, X - .6, 3.9), (12.8, 3.4, .5, .4, X - .6, 3.9)])  # poduszka we wnętrzu

    def palec(k, x, z, y0, r, pion=1.0):
        kol = lambda a, b, c: DLON if c > z + .5 else REKAW
        d = y0 + .6
        m.sciete(k, kol, [(d - 9.4 * pion, r * .5, r * .5, r * .22, x, z + .15), (d - 8.6 * pion, r * .88, r * .9, r * .4, x, z + .1), (d - 5.6 * pion, r, r, r * .45, x, z), (d - 4.9 * pion, r * .9, r * .9, r * .4, x, z), (d - 4.2 * pion, r, r, r * .45, x, z), (d - 1.0, r, r, r * .45, x, z), (d + .4, r * .8, r * .8, r * .36, x, z)], px=.5)
    palec("PalecL", -16.1, -.4, 8.4, 1.95, 1.0)
    palec("PalceL", -20.0, -.1, 8.4, 1.95, 1.05)
    palec("PalceL", -23.8, .1, 8.4, 1.8, .92)
    m.rura("KciukL", REKAW, [(-15.2, 15.0, -1.0), (-13.6, 12.6, -2.6), (-12.7, 9.8, -3.9), (-12.5, 7.6, -4.5), (-12.7, 6.7, -4.6)], [(1.7, 1.7), (2.05, 2.0), (2.0, 1.95), (1.65, 1.6), (.8, .8)], ksztalt=KS)

    # nogi: krótkie; getry i korki
    X = -6.8
    m.sciete("NogaL1", FUTRO, [(9.4, 3.3, 3.5, 1.3, X, .8), (12, 4.3, 4.5, 1.7, X, .8), (16, 4.9, 5.2, 1.9, X, .8), (19, 3.8, 4.2, 1.6, X, .8)])
    nogawka = [(13.2, 5.5, 5.8, 2.2, X, .8), (18.4, 5.3, 5.8, 2.1, X, .8)]
    m.warstwa("NogaL1@spodenki").sciete("NogaL1@spodenki", SPOD, [(14.0, 5.5, 5.8, 2.2, X, .8), nogawka[1]]).opaska("NogaL1@spodenki", SPOD_C, nogawka, 13.2, 15.2, .55)
    m.sciete("NogaL2", lambda x, y, z: REKAW if 8.0 < y < 9.2 else MANKIET if y < 8.0 else FUTRO, [(4.0, 3.0, 3.1, 1.2, X, .8), (6.6, 4.1, 4.3, 1.6, X, .8), (9.2, 4.3, 4.5, 1.7, X, .8), (10.2, 4.0, 4.2, 1.6, X, .8), (12.4, 3.1, 3.3, 1.2, X, .8)], px=.4)
    m.sciete("StopaL", REKAW, [(.9, 4.8, 8.3, 2.4, X, -2.2), (1.9, 5.1, 8.6, 2.5, X, -2.2), (2.6, 4.4, 7.8, 2.15, X, -2.2)])  # podeszwa
    m.sciete("StopaL", lambda x, y, z: REKAW_C if z < -7.2 + (y - 2) * .5 and y < 4.3 else BUT, [(1.9, 4.5, 7.9, 2.2, X, -2.2), (3.6, 4.4, 7.7, 2.2, X, -2.2), (5.2, 3.9, 5.6, 1.9, X, -.6), (7.0, 3.5, 3.9, 1.5, X, .7)])  # but, nosek jaśniejszy
    for i in range(4):  # sznurowadła na języku buta
        y, z = 4.35 + i * .62, -6.6 + i * 1.02
        m.kloc("StopaL", BIALY, (X, y, z), (3.4 - .2 * i, .5, .6), (34, 0, 9 if i % 2 else -9))
    for x, z in ((-2.6, -7.6), (2.6, -7.6), (-3.0, -3.0), (3.0, -3.0), (-2.4, 3.6), (2.4, 3.6)):  # korki
        m.sciete("StopaL", BIALY, [(0, .65, .65, .25, X + x, z), (1.0, .9, .9, .35, X + x, z)], wieka="d")
    m.odbij(*[k for k in list(m.w) if k.split("@")[0] in ("RekaL1", "RekaL2", "DlonL", "PalecL", "PalceL", "KciukL", "NogaL1", "NogaL2", "StopaL")])

    # opaska kapitana na lewym ramieniu
    X = -19.6
    m.warstwa("RekaL1@opaska").sciete("RekaL1@opaska", BIALY, m.na_bryle(ramie, [(29.4, .6), (33.5, .6), (35.2, .6)]))
    m.sciete("RekaL1@opaska", REKAW, m.na_bryle(ramie, [(28.0, -.05), (29.2, 1.15), (30.1, 1.15), (30.7, .55)]))
    m.sciete("RekaL1@opaska", REKAW, m.na_bryle(ramie, [(33.9, .55), (34.5, 1.15), (35.4, 1.15), (36.6, -.05)]))
    p = Plotno(.25, 14, 26, 28, 36)
    p.maluj("D21F38", p.lin(p.luk(19.6, 32.1, 1.35, 1.35, 42, 318), .95))
    m.naklej("RekaL1@opaska", p, -6.8, na="RekaL1@opaska")

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", (0, 6.6, -1.75), stale=True)
        oczy(m, n)

    kokarda(m, "Kokarda", (0, 63.2, -5), 9.4, KOK, KOK_C, "FFD9E8")  # tylko w słodkim zakończeniu
    return m


if __name__ == "__main__":
    goryl().zapisz("goryl", wys=7.5)
