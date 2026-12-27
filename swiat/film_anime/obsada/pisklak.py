# -*- coding: utf-8 -*-
"""pisklak: główny bohater filmu, puchaty pisklak pingwina (2,2 studa bez czuba). Z tyłu ciemny grzbiet, odstające skrzydełka, pomarańczowe stopy i krótki ogonek, z przodu biały brzuszek i biała buzia w kształcie serca.
python -B swiat/film_anime/obsada/pisklak.py → pisklak.luau
Miny leżą na ścianach głowy (także na ściętych rogach, więc oko widać z boku); staw miny jest w środku oczu: skala w pionie to mrugnięcie, drobna skala i przesunięcie to drżenie."""
import klocki
from klocki import *  # noqa: F401,F403

GRZBIET, BIALY, POM, POM_C, OKO, ROZ, USTA, JEZYK = "39426E", "FFFFFF", "FF9A2E", "EE7F26", "1B1838", "FFB0C2", "8E2440", "FF8CA0"
CZERW, CZERW_C, CZERW_J, ZOLTY = "CE263C", "A41A32", "DE2A3E", "F2B544"
WODA, WODA_J = "86D2FF", "DDF5FF"
MINY = ("zwykla", "zaciecie", "smutek", "placz", "zamkniete", "radosc", "szok")
OX, OY = 4.45, 18.2  # środek oka w kostkach (x od osi, y)


def blyski(p, x, y, *lista):  # odblaski zawsze z tej samej strony (słońce z lewej patrzącego), dlatego bez lustra
    for dx, dy, rx, ry in lista:
        p.maluj(BIALY, p.el(x + dx, y + dy, rx, ry, 2.6))


def teczowka(p, x, y, rx, ry, barwy, zren=(1.2, 1.7)):
    """barwy: góra, środek, dół, półksiężyc światła na dnie"""
    m = p.el(x, y - .2, rx, ry, 2.2)
    p.maluj(barwy[0], m).maluj(barwy[1], m & p.pas(y1=y + .5)).maluj(barwy[2], m & p.pas(y1=y - 1.15))
    p.maluj(barwy[3], m & ~p.el(x, y + .75, rx * 1.02, ry, 2.2) & p.pas(y1=y - 1.2))
    if zren:
        p.maluj("14122E", p.el(x, y + .1, *zren))


def oczy(p, mina):
    for s in (-1, 1):  # s = 1: prawa strona patrzącego
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d kostek w stronę dzioba
        if mina in ("zamkniete", "radosc"):
            if mina == "zamkniete":
                p.maluj(OKO, p.lin(p.luk(x, y + .5, 2.35, 1.95, 188, 352), [.35 + .75 * math.sin(math.pi * i / 24) for i in range(25)]))
                p.maluj(OKO, p.lin([(wn(-1.7), y - .75), (wn(-2.7), y - 1.5)], [.5, .3])).maluj(OKO, p.lin([(wn(-.9), y - 1.3), (wn(-1.5), y - 2.2)], [.5, .3]))
            else:
                p.maluj(OKO, p.lin(p.luk(x, y - 1.3, 2.45, 2.6, 12, 168), [.45 + .75 * math.sin(math.pi * i / 24) for i in range(25)]))
            continue
        if mina == "szok":
            p.maluj(OKO, p.el(x, y, 2.85, 3.45, 2.2)).maluj(BIALY, p.el(x, y, 2.4, 3.0, 2.2)).maluj(OKO, p.el(x + s * -.15, y, .5, .58))
            continue
        duze = mina in ("smutek", "placz")
        rx, ry = (2.85, 3.5) if duze else (2.7, 3.35)
        oko = p.el(x, y, rx, ry, 2.35)
        p.maluj(OKO, oko)
        if mina == "zaciecie":  # ogień w oczach
            p.maluj("5E1024", oko & p.el(x, y - .2, rx - .42, ry - .45, 2.2))
            m = p.el(x, y - .35, rx - .42, ry - .55, 2.2)
            p.maluj("D93A1C", m).maluj("FF7A1E", m & p.pas(y1=y - .1)).maluj("FFB02E", m & p.pas(y1=y - 1.35)).maluj("FFE27A", m & ~p.el(x, y + .55, rx - .38, ry - .5, 2.2) & p.pas(y1=y - 1.4))
            p.maluj("4A0C20", p.el(x, y - .45, 1.5, 2.0))
            pl = [(0, 1.75), (.5, .8), (.62, .25), (.95, .75), (1.12, -.3), (.9, -1.25), (.35, -1.75), (-.35, -1.75), (-.95, -1.2), (-1.1, -.2), (-.62, .55), (-.5, .1), (-.3, .9)]
            p.maluj("FF9A24", p.wiel([(x + a, y - .5 + b) for a, b in pl])).maluj("FFE066", p.wiel([(x + a * .62, y - .85 + b * .62) for a, b in pl])).maluj(BIALY, p.wiel([(x + a * .3, y - 1.2 + b * .32) for a, b in pl]))
            blyski(p, x, y, (-1.3, .75, .5, .55), (1.45, -1.55, .32, .36))
            dol = p.wiel([(wn(3.3), y - 9), (wn(-3.3), y - 9), (wn(-3.3), y - 2.3), (wn(3.3), y - 2.75)])
            p.usun(dol).maluj(OKO, oko & ~dol & p.wiel([(wn(3.3), y - 2.75), (wn(-3.3), y - 2.3), (wn(-3.3), y - 1.9), (wn(3.3), y - 2.35)]))
            powieka = [(wn(3.4), y + .35), (wn(-3.4), y + 2.75)]
            p.usun(p.wiel([(wn(3.4), y + 6), *powieka, (wn(-3.4), y + 6)]))
            p.maluj(OKO, p.lin([(wn(2.75), y + .62), (wn(-3.0), y + 2.55)], [.95, .75]))
            continue
        teczowka(p, x, y, rx - .42, ry - .5, ("2A3990", "4569DE", "76AAFF", "BFE8FF"))
        if not duze:
            blyski(p, x, y, (-.95, 1.35, .98, 1.12), (1.05, -1.45, .52, .58), (.25, -2.2, .28, .26))
            p.maluj(OKO, p.lin(p.luk(x, y - .1, rx - .15, ry - .1, 28, 152), .62))  # górna powieka grubsza
            continue
        # smutek i płacz: wielkie drżące oczy, woda na dolnej powiece
        fala = y - 1.75 + .28 * np.sin((p.X - x) * 2.6 + .6)
        wne = p.el(x, y - .05, rx - .38, ry - .42, 2.35)
        p.maluj(WODA, wne & (p.Y < fala)).maluj(WODA_J, wne & (p.Y < fala) & (p.Y > fala - .42))
        blyski(p, x, y, (-.9, 1.4, 1.1, 1.2), (.95, .15, .62, .7), (-1.35, -.55, .42, .46), (.1, -1.15, .34, .36), (1.35, 1.5, .34, .36))
        p.maluj(BIALY, p.el(x - .8, y - 2.45, .55, .3))
        p.maluj(OKO, p.lin(p.luk(x, y - .05, rx - .15, ry - .1, 30, 150), .66))
        if mina == "smutek":  # łza zbiera się w kąciku
            kr = p.el(wn(-1.9), y - 3.35, .78, .85) | p.wiel([(wn(-1.2), y - 3.05), (wn(-2.6), y - 3.05), (wn(-1.95), y - 1.9)])
            p.maluj(WODA, kr).maluj(BIALY, p.el(wn(-1.9) - .25, y - 3.3, .25, .32))
        else:  # strumienie aż pod brodę
            br = .22 * np.sin(p.Y * 2.1 + s)
            st = (np.abs(p.X - x - s * .2 - br) < 1.45 + .12 * np.sin(p.Y * 3.3)) & (p.Y < y - 2.6) & (p.Y > 12.6)
            st |= p.el(x + s * .2, 12.9, 1.75, .95)
            st &= ~p.el(x, y, rx, ry, 2.35)
            p.maluj(WODA, st).maluj(WODA_J, st & (np.abs(p.X - x - s * .2 - br + .55) < .33)).maluj(BIALY, st & p.el(x - .45, 13.2, .4, .4))
    if mina == "szok":  # wielka kropla potu na skroni
        kr = p.el(-6.9, 22.1, .95, 1.05) | p.wiel([(-7.75, 22.5), (-6.05, 22.5), (-6.7, 24.3)])
        p.maluj("3FA2F0", kr).maluj(WODA, kr & p.el(-6.8, 22.25, .68, 1.6)).maluj(BIALY, p.el(-7.15, 22.4, .24, .36))


def brwi(m, mina):
    """bryły nad oczami: środek (x od osi, y), długość, grubość, kąt (+: gniew, wewnętrzny koniec w dół; −: smutek), wygięcie w górę"""
    (x, y), dl, gr, kat, luk = dict(zwykla=((4.0, 22.5), 2.5, .34, -8, .3), zaciecie=((4.0, 21.75), 5.4, .66, 23, -.35), smutek=((4.1, 22.9), 4.0, .46, -21, .5), placz=((4.1, 22.95), 4.2, .48, -25, .5),
                                    zamkniete=((4.1, 21.7), 2.8, .34, -7, .4), radosc=((4.2, 22.6), 3.0, .38, -3, .55), szok=((4.1, 23.5), 3.1, .42, -14, .6))[mina]
    ks = [(1, .55), (.55, 1), (-.55, 1), (-1, .55), (-1, -.55), (-.55, -1), (.55, -1), (1, -.55)]
    for s in (-1, 1):
        c, pkt = math.radians(kat), []
        for f in (-1, -.55, 0, .55, 1):  # od nosa na zewnątrz
            u, v = f * dl / 2, luk * (1 - f * f)
            X, Y = x + u * math.cos(c) - v * math.sin(c), y + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * X, Y, -7.3 + max(0, Y - 21.8) * .5 + max(0, X - 5.3) * .8))  # czoło cofa się w górę i na bok
        g = (1.0, 1.1, 1.0, .75, .3) if kat > 0 else (.55, .95, 1.05, .85, .4)
        m.rura("Mina_" + mina, OKO, pkt, [(gr * q, .3) for q in g], ksztalt=ks, gora=(0, 1, 0))


def pisklak():
    m = Aktor(.08, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Tulow", "", (0, .4, 0)).kosc("Glowa", "Tulow", (0, 1.02, 0)).kosc("Dziob", "Glowa", (0, 1.32, -.56)).kosc("Szczeka", "Glowa", (0, 1.30, -.54))
    m.pary(("Skrz#1", "Tulow", (.46, .94, 0)), ("Skrz#2", "Skrz#1", (.60, .62, 0)), ("Noga#", "Tulow", (.24, .28, 0)))
    m.kosc("Ogon", "Tulow", (0, .34, .42)).kosc("Czub", "Glowa", (0, 2.06, 0)).kosc("Szalik", "Tulow", (0, 1.0, 0))

    # tułów: gruszka, biały brzuszek
    brzuch = lambda x, y, z: BIALY if z < -.5 and ((x / 5.5) ** 2 + ((y - 6.9) / 5.6) ** 2 < 1 or (y > 8 and abs(x) < 4.6)) else GRZBIET
    m.sciete("Tulow", brzuch, [(1.7, 3.6, 3.2, 1.5), (2.9, 5.7, 5.0, 2.2), (4.8, 6.9, 6.0, 2.7), (7.4, 6.9, 6.0, 2.7), (10.4, 6.0, 5.3, 2.4), (13.8, 4.9, 4.3, 1.9)], px=.25)

    # głowa: prawie połowa wzrostu, policzki nisko; buzia w kształcie serca
    def buzia(x, y, z):
        if z > -3.4:
            return GRZBIET
        if ((abs(x) - 6.3) / 1.45) ** 2 + ((y - 14.55) / .82) ** 2 < 1:
            return ROZ
        if ((abs(x) - 3.75) / 4.0) ** 2 + ((y - 18.7) / 4.75) ** 2 < 1 or (x / 7.75) ** 2 + ((y - 15.2) / 4.4) ** 2 < 1:
            return BIALY
        return GRZBIET
    m.sciete("Glowa", buzia, [(11.7, 5.0, 4.3, 2.0), (13.0, 7.3, 6.1, 2.6), (14.5, 8.5, 7.0, 3.0), (18.2, 8.6, 7.0, 3.0), (21.8, 8.2, 7.0, 3.0), (24.3, 6.8, 5.75, 2.6), (25.8, 4.7, 3.9, 1.9), (26.4, 2.7, 2.2, 1.1)], px=.25)

    # dziobek z dwóch części; w środku czerwono, na dolnej leży język
    m.sciete("Dziob", lambda x, y, z: USTA if y < 16.32 else POM, [(16.3, 1.95, 1.75, 1.15, 0, -8.05), (17.1, 1.8, 1.6, 1.05, 0, -7.95), (17.95, .95, .95, .5, 0, -7.35)])
    m.klocek("Dziob", USTA, -1.15, 1.15, 15.3, 16.3, -7.5, -6.6, bez="gt")
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 16.28 else POM_C, [(15.25, .95, .95, .5, 0, -7.55), (16.3, 1.6, 1.5, .95, 0, -7.95)])
    m.sciete("Szczeka", JEZYK, [(16.2, .85, .95, .5, 0, -8.0), (16.48, .7, .8, .45, 0, -8.0)], wieka="g")

    # skrzydełka: grube płetwy, od spodu jaśniejsze
    pletwa = lambda x, y, z: "D3DEFF" if x > -5.6 and abs(z) < 1.05 and y > 3.6 else GRZBIET
    m.sciete("SkrzL1", pletwa, [(6.3, .9, 1.7, .6, -6.7, 0), (7.1, 1.3, 2.3, .85, -6.7, 0), (9.6, 1.4, 2.45, .9, -6.7, 0), (11.7, 1.2, 2.0, .75, -6.5, 0), (12.7, .7, 1.1, .45, -6.2, 0)])
    m.sciete("SkrzL2", pletwa, [(2.2, .55, .95, .35, -6.7, .2), (3.2, 1.0, 1.75, .65, -6.7, .1), (5.4, 1.25, 2.3, .8, -6.7, 0), (7.6, 1.25, 2.2, .8, -6.7, 0), (8.5, .8, 1.5, .5, -6.7, 0)])
    for k in ("SkrzL1", "SkrzL2"):
        m.obroc(k, (0, 0, -22), (-5.8, 11.8, 0))

    # stópki: trzy palce z błoną
    m.sciete("NogaL", POM_C, [(.8, 1.15, 1.15, .5, -3, .1), (4.4, 1.35, 1.35, .6, -3, 0)], wieka="")
    m.sciete("NogaL", POM, [(0, 2.35, 2.7, .9, -3, -1.3), (.7, 2.3, 2.65, .9, -3, -1.3), (1.5, 1.5, 1.9, .7, -3, -.9)])
    for dx, z in ((-1.55, -3.9), (0, -4.45), (1.55, -3.9)):
        m.sciete("NogaL", POM, [(0, .78, 1.1, .42, -3 + dx, z), (.75, .75, 1.05, .4, -3 + dx, z), (1.25, .4, .65, .25, -3 + dx, z + .1)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL")

    ks = [(1, .6), (.6, 1), (-.6, 1), (-1, .6), (-1, -.6), (-.6, -1), (.6, -1), (1, -.6)]  # ścięty prostokąt
    m.rura("Ogon", GRZBIET, [(0, 3.7, 4.4), (0, 4.3, 6.5), (0, 5.5, 8.3)], [(1.25, 2.7), (1.05, 2.2), (.45, 1.15)], ksztalt=ks, gora=(0, 1, 0))

    # czub: trzy podwinięte piórka, spłaszczone i ostre
    def pioro(pkt, r):
        m.rura("Czub", GRZBIET, pkt, [(q, q * .6) for q in r], ksztalt=ks, gora=(1, 0, 0))
    pioro([(.1, 25.0, .4), (-.5, 26.5, .2), (-.9, 28.0, -.1), (-.7, 29.4, -.5), (.4, 30.5, -.9), (1.9, 30.9, -1.2)], [1.3, 1.75, 1.75, 1.45, .95, .06])
    pioro([(-1.4, 24.9, .7), (-2.6, 26.3, .7), (-3.8, 27.6, .5), (-5.4, 28.4, .3)], [1.3, 1.55, 1.15, .06])
    pioro([(1.6, 24.9, .8), (2.8, 26.0, .8), (4.0, 26.9, .7), (5.5, 27.2, .6)], [1.25, 1.4, 1.0, .06])

    # szalik: dwa rzędy pulchnych fałd jak u kotka, z przodu żółty pasek, z tyłu supeł (stąd wychodzą końce)
    n = 12
    osmio = [(math.cos(math.radians(22.5 + 45 * i)), math.sin(math.radians(22.5 + 45 * i))) for i in range(8)]
    for rz, (y, rx, rzz, gr, faza) in enumerate(((10.75, 6.7, 6.1, 1.35, 0), (12.85, 6.95, 6.3, 1.35, .5))):
        for i in range(n):  # każda fałda osobno: cienka przy końcach, gruba w środku, zachodzi na sąsiadkę
            t0 = 90 + 360 * (i + faza) / n
            pkt = []
            for d in (-.56, -.38, 0, .38, .56):
                t = math.radians(t0 + 360 * d / n)
                pkt.append((rx * math.cos(t), y + (.16 if (i + rz) % 2 else -.10), rzz * math.sin(t)))
            nr = i if rz == 0 else i + .5
            zolty = nr in (7, 7.5)
            m.rura("Szalik", ZOLTY if zolty else (CZERW, CZERW_C, CZERW_J, CZERW_C)[(i * 2 + rz) % 4 if i % 3 else (i + rz) % 4], pkt, [(gr * q, gr * w) for q, w in ((.55, .6), (.92, .92), (1.04, 1.08), (.92, .92), (.55, .6))], ksztalt=osmio, gora=(0, 1, 0))
    m.sciete("Szalik", CZERW_J, [(9.9, 1.4, 1.0, .5, 0, 7.0), (10.7, 2.1, 1.5, .8, 0, 7.2), (12.9, 2.1, 1.5, .8, 0, 7.3), (13.8, 1.3, 1.0, .5, 0, 7.1)])

    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", (0, 1.456, -.57), stale=True)
        p = Plotno(.125, -8.75, 8.75, 11.75, 24.5)
        oczy(p, n)
        m.naklej("Mina_" + n, p, -7, na="Glowa", odsun=.14)
        brwi(m, n)
    return m


def bez_szpar(W, zszyj0=klocki.zszyj):
    """klocki.zszyj wstawia w krawędź punkt sąsiada, gdy leży na niej z dokładnością 1,1 jednostki zapisu. Na ściętych rogach głowy zaokrąglenia dają trochę więcej i zostawała włosowata szpara,
    z której kreska filmu robiła ciemne kropki na czole. Tutaj trójkąt z taką krawędzią a–c dostaje brakujący punkt b i dzieli się na dwa; reszta siatki jest bez zmian."""
    w = [(np.asarray(P), [tuple(map(int, q)) for q in t]) for P, t in zszyj0(W)]
    while True:
        E, sas = {}, {}
        for i, (P, t) in enumerate(w):
            for q in t:
                for a, c in zip(q, q[1:] + q[:1]):
                    A, C = tuple(map(int, P[a])), tuple(map(int, P[c]))
                    if A != C:
                        E.setdefault((min(A, C), max(A, C)), []).append((i, q, a, c))
        E = {k: v for k, v in E.items() if len(v) % 2}  # brzeg: krawędź bez pary
        for A, C in E:
            sas.setdefault(A, set()).add(C); sas.setdefault(C, set()).add(A)
        for (A, C), v in E.items():
            d = np.subtract(C, A); dl = np.linalg.norm(d)
            b = [B for B in sas[A] & sas[C] if 0 < np.dot(np.subtract(B, A), d) < dl * dl and np.linalg.norm(np.cross(np.subtract(B, A), d)) / dl < 3]
            if b:
                break
        else:
            return w
        i, q, a, c = v[0]; P, t = w[i]; x = next(j for j in q if j not in (a, c)); n = len(P)
        w[i] = (np.vstack([P, b[0]]), [j for j in t if j != q] + [(a, n, x), (n, c, x)])


if __name__ == "__main__":
    klocki.zszyj = bez_szpar
    pisklak().zapisz("pisklak")
