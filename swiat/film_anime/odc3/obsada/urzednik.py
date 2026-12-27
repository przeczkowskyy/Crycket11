# -*- coding: utf-8 -*-
"""urzednik: kapibara z okienka wagi. Stoi na dwóch łapach, czubek głowy na 3,4 studa, z mandarynką 3,9. Śmiertelnie spokojny: ciężkie powieki, płaskie usta, wielki kanciasty pysk.
urzednik_kosmos: ten sam model i te same kości w barwach Cosmic Capybara z gry (granat, róż i fiolet galaktyki, złote łapy), planeta z listkiem zamiast mandarynki, kość Orbita z czterema planetami.
mandarynka: sam owoc, staw na środku spodu (środek kuli jest 0,23 wyżej).
python -B swiat/film_anime/odc3/obsada/urzednik.py → urzednik.luau, urzednik_kosmos.luau, mandarynka.luau

KOŚCI. Tulow, Szyja (wysuwa się w górę do 1 studa, w środku jest zapas szyi), Glowa, Szczeka (minus otwiera), UszL, UszP, Mandarynka, Daszek (cała obręcz z daszkiem), RekaL1 (bark), RekaL2 (łokieć), DlonL (nadgarstek), PalceL,
tak samo P; NogaL, NogaP; Kamizelka (plecy i muszka) oraz KamizelkaL i KamizelkaP (poły na zawiasach w bokach). Ręce wiszą w dół, wnętrze łapy w tył (+Z), jak u goryla.
Galaktyka: łata galaktyki na brzuchu pod kamizelką (do chwili, gdy rozpina kamizelkę). Usmiech: dwa piksele w kącikach ust.
Miny w_lewo i w_prawo: strony postaci (lewo = −X)."""
from pomoc3 import *  # noqa: F401,F403

K = .1
OKO = "2B1510"
VEST, VEST_C, VEST_J, PODSZ = "2F7F68", "1F5B4B", "4FA88C", "F0B84E"
ZLOTO, ZLOTO_C, ZLOTO_J = "FFC840", "E0941E", "FFE79A"
DASZ, DASZ_J, DASZ_C, OBR = "3DB574", "7FE0A4", "237A4E", "1E5E40"
ZAREK, ZAREK_J, ZAREK_C = "3A3663", "5D58A0", "27244A"
MAND, MAND_J, MAND_C, LISC, LISC_C = "FF9A22", "FFBE5C", "EE7A12", "6CD04E", "3C9A3A"
USTA, JEZYK, ZAB = "6B2230", "F08A92", "FFF4DE"
BARWY = dict(futro="C48C4C", futro_c="94643A", futro_j="DBAC6C", pysk="B47E46", pysk_c="8A5C36", pysk_j="CFA064", nos="6B4735", nos_j="8C6244", lapa="6E4A32", powieka="A06E40", powieka_c="7E5232", bialko="FFF3DF", tecz="8A4E26", tecz_j="C47A3C", uszko="6A452C")
KOSMOS = dict(futro="2B3A94", futro_c="1D2670", futro_j="5B34D8", pysk="B79CFF", pysk_c="9A78F2", pysk_j="D3C2FF", nos="4A2FA0", nos_j="6C4CC8", lapa="FFC840", powieka="4A3A9C", powieka_c="33267A", bialko="FFF0DC", tecz="8A3FD0", tecz_j="FF6CD0", uszko="FFC840")
MINY = ("zwykla", "miekka", "w_lewo", "w_prawo", "w_dol", "w_gore", "szok", "zloto", "krzyk", "usmiech", "niesmialy", "pol", "zamkniete")
OX, OY, RX, RY = 4.45, 29.95, 2.0, 1.85
TULOW = [(3.2, 5.2, 4.8, 2.0, 0, .2), (5.0, 7.6, 6.6, 2.7, 0, .1), (8.4, 8.6, 7.5, 3.0), (12.4, 8.3, 7.2, 3.0), (15.6, 7.0, 6.2, 2.6, 0, .2), (18.0, 5.4, 5.0, 2.1, 0, .4), (19.4, 4.2, 4.0, 1.7, 0, .5)]
GLOWA = [(18.8, 5.0, 4.6, 1.9, 0, .5), (20.6, 6.5, 5.8, 2.0, 0, .2), (24.0, 6.9, 6.2, 2.0), (28.4, 6.8, 6.2, 2.2), (32.2, 6.2, 6.1, 2.1), (33.5, 5.6, 5.4, 1.8, 0, .2), (34.2, 4.8, 4.5, 1.6, 0, .4)]
PYSK = [(21.2, 6.7, 4.4, 1.1, 0, -8.6), (21.9, 7.4, 4.8, 1.3, 0, -8.5), (26.0, 7.3, 4.8, 1.3, 0, -8.5), (27.15, 6.5, 4.2, 1.2, 0, -8.2), (27.45, 5.7, 3.4, 1.0, 0, -7.9)]  # skrzynka szersza od czoła
RAMIE = [(10.4, 1.7, 1.8, .8, -8.4, 0), (13.4, 2.4, 2.5, 1.0, -8.2, .1), (16.2, 2.2, 2.4, 1.0, -7.5, .2), (17.6, 1.2, 1.4, .6, -6.8, .3)]


def galaktyka(x, y, z):
    """ukośne smugi jak na zwierzaku z gry: granat, fiolet, róż, znowu granat"""
    q = (y * .62 + z * .55 + abs(x) * .28 + 1.1 * math.sin(x * .55 + z * .3)) % 15.0
    return "2B3A94" if q < 4.6 else "5B34D8" if q < 6.6 else "8A52F0" if q < 8.2 else "C93AC8" if q < 9.9 else "FF62C8" if q < 12.2 else "8A52F0" if q < 13.4 else "3A2FB0"


def siersc(u, y):
    """krótkie pionowe kreski sierści w układzie szachownicy: u to miejsce wszerz"""
    i, j = math.floor(u / 1.5), math.floor((y + (math.floor(u / 1.5) % 2) * 1.75) / 3.5)
    return (i * 7 + j * 5) % 3 != 0 and .5 <= u % 1.5 < 1.0 and .5 <= (y + (i % 2) * 1.75) % 3.5 < 2.0


def oczy(p, mina, B):
    for s in (-1, 1):
        x, y = s * OX, OY
        wn = lambda d: x - s * d  # d w stronę nosa
        rx, ry = RX, RY
        if mina in ("szok", "zloto", "krzyk"):
            rx, ry, y = RX + .15, RY + .45, y + .1
        obr = p.el(x, y, rx, ry, 2.6)
        w = p.el(x, y, rx - .32, ry - .32, 2.5)
        if mina == "zamkniete":
            p.maluj(B["powieka"], obr).maluj(B["powieka_c"], obr & p.pas(y1=y - .1))
            p.maluj(OKO, p.lin(p.luk(x, y + .1, rx, 1.35, 186, 354), [.3 + .42 * math.sin(math.pi * i / 24) for i in range(25)]))
            continue
        p.maluj(OKO, obr).maluj(B["bialko"], w)
        dx, dy = dict(w_lewo=(.62, 0), w_prawo=(-.62, 0), miekka=(0, -.62), w_dol=(0, -.66), w_gore=(0, .55), niesmialy=(-.5, -.5)).get(mina, (0, -.05))  # x patrzącego: jego prawo = −X postaci
        zr = lambda r1, r2: p.el(x + dx, y + dy, r1, r2, 2.2) & w
        if mina == "szok":  # małe źrenice w wielkich białkach
            p.maluj(B["tecz"], zr(.72, .8)).maluj(OKO, zr(.5, .56)).maluj("FFFFFF", p.el(x - .22, y + .3, .2, .2))
        elif mina in ("zloto", "krzyk"):  # złote światło ×2 odbite w oczach
            p.maluj("B4600C", zr(1.62, 1.9)).maluj("FFB52E", zr(1.42, 1.68)).maluj("FFE07A", zr(1.2, 1.4) & p.pas(y1=y - .1)).maluj(OKO, zr(.6, .72))
            p.maluj("FFFFFF", p.el(x - .62, y + .78, .5, .52, 2.4)).maluj("FFFBE0", p.el(x + .66, y - .8, .3, .32)).maluj("FFF3B0", p.lin([(x - 1.0, y - .55), (x - .1, y - 1.3)], .22))
        else:
            p.maluj(B["tecz"], zr(1.2, 1.34)).maluj(B["tecz_j"], zr(1.0, 1.1) & p.pas(y1=y + dy - .35)).maluj(OKO, zr(.74, .86))
            p.maluj("FFFFFF", p.el(x + dx - .42, y + dy + .2, .27, .27))
        # ciężkie powieki: przy nosie a, na zewnątrz b
        po = dict(zwykla=(.32, .32), w_lewo=(.32, .32), w_prawo=(.32, .32), w_dol=(-.05, -.05), w_gore=(1.1, 1.1), miekka=(.75, -.05), usmiech=(.42, .3), niesmialy=(.8, .2), pol=(-.75, -.75)).get(mina)
        if po:
            a, b = po
            m = obr & p.wiel([(wn(3), y + 4), (wn(3), y + a), (wn(-3), y + b), (wn(-3), y + 4)])
            p.maluj(B["powieka"], m).maluj(B["powieka_c"], m & ~p.el(x, y - .5, rx, ry - .1, 2.6))
            p.maluj(OKO, p.lin([(wn(rx - .05), y + a), (wn(-rx + .05), y + b)], .52))
        p.maluj(B["powieka_c"], p.lin(p.luk(x, y + .2, rx - .3, ry + .45, 222, 318, 10), .26))  # worek pod okiem
        if mina == "niesmialy":
            p.maluj("F48A78", p.el(wn(-1.5), y - 2.55, 1.15, .5))


def usta(p, B):
    """kapibara: ciemny, szeroki koniec pyska z nozdrzami daleko od siebie, krótka rynienka i całkiem płaska kreska ust; dwa piksele uśmiechu to osobna kość"""
    p.maluj(B["nos_j"], p.wiel([(-6.6, 28.6), (-6.3, 25.6), (-5.2, 24.2), (-1.4, 23.6), (1.4, 23.6), (5.2, 24.2), (6.3, 25.6), (6.6, 28.6)]))
    p.maluj(B["nos"], p.wiel([(-6.1, 28.6), (-5.8, 25.9), (-4.8, 24.75), (-1.2, 24.2), (1.2, 24.2), (4.8, 24.75), (5.8, 25.9), (6.1, 28.6)]))
    for s in (-1, 1):  # wielkie nozdrza przy rogach
        p.maluj(OKO, p.el(s * 3.65, 26.0, 1.15, .78, 2.2) | p.wiel([(s * 2.6, 26.1), (s * 1.75, 25.15), (s * 2.1, 24.9), (s * 3.6, 25.4)]))
        p.maluj(B["nos_j"], p.lin(p.luk(s * 3.65, 26.0, 1.5, 1.2, 35, 145, 10), .34))
    p.maluj(OKO, p.lin([(0, 24.2), (0, 21.9)], .34)).maluj(OKO, p.pas(21.25, 21.95, -3.0, 3.0))
    for s in (-1, 1):  # kropki po wąsach
        for a, b in ((4.7, 23.3), (5.6, 23.8), (5.4, 22.6)):
            p.maluj(B["pysk_c"], p.el(s * a, b, .26, .26))


def owoc(m, k, y0, x=0, z=0, planeta=False):
    """mandarynka z listkiem: dół na y0; planeta ma jeszcze paski"""
    pr = [(0, 1.1), (.4, 2.3), (1.4, 3.3), (2.7, 3.65), (4.0, 3.35), (4.95, 2.4), (5.35, 1.1)]
    pas = (MAND_C, MAND_C, MAND, "FFD27A" if planeta else MAND, MAND, MAND_J, MAND_J)
    m.obrotowa(k, lambda i, j: MAND_J if (i in (9, 10) and j in (2, 3)) else pas[j], [(y0 + a, r) for a, r in pr], boki=12, x=x, z=z)
    m.rura(k, LISC_C, [(x, y0 + 5.2, z), (x + .15, y0 + 6.1, z - .1), (x + .5, y0 + 6.7, z - .1)], [.5, .42, .34], boki=6)
    a, b = np.array([x + .3, y0 + 5.9, z]), np.array([x + 4.5, y0 + 6.9, z - .5])  # listek z żyłką
    sr, bok = (a + b) / 2 + np.array([0, .6, 0]), np.array([.05, -.35, 1.6])
    for u in (1, -1):
        for r in ([a, sr + bok * u, sr], [sr, sr + bok * u, b]):
            r = [np.array(v, float) for v in r]
            n = np.cross(r[1] - r[0], r[2] - r[0]); n = n * (1 if n[1] > 0 else -1)
            m.sciana(k, r, LISC if u > 0 else "5BBC46", n=n).sciana(k, [v - np.array([0, .16, 0]) for v in r], LISC_C, n=-n)


def lapa(m, B):
    m.sciete("DlonL", B["lapa"], [(3.5, 1.7, 1.4, .6, -8.6, -.2), (4.6, 2.0, 1.6, .7, -8.6, -.2), (6.6, 1.7, 1.6, .7, -8.6, -.1), (7.3, 1.2, 1.2, .5, -8.6, 0)])
    for i in range(4):
        x = -10.0 + i * .95
        m.sciete("PalceL", B["lapa"], [(1.9 + .25 * (i in (0, 3)), .3, .34, .14, x, -.2), (2.5, .46, .56, .2, x, -.2), (4.4, .5, .7, .2, x, -.2)])
    m.sciete("DlonL", B["lapa"], [(4.4, .36, .5, .16, -6.35, -.2), (5.0, .55, .66, .24, -6.45, -.2), (6.3, .5, .6, .22, -6.95, -.1)])  # kciuk od strony ciała


def urzednik(kosmos=False):
    B = KOSMOS if kosmos else BARWY
    m = Aktor(K, wierzch=-.5, spod=.8, bok=.14)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 5.0, 0)).kosc("Szyja", "Tulow", st(0, 16.6, .4)).kosc("Glowa", "Szyja", st(0, 19.2, .4)).kosc("Szczeka", "Glowa", st(0, 20.9, -4.4))
    m.kosc("UszL", "Glowa", st(-5.4, 32.6, 2.0)).kosc("UszP", "Glowa", st(5.4, 32.6, 2.0)).kosc("Daszek", "Glowa", st(0, 32.4, 0)).kosc("Mandarynka", "Glowa", st(0, 34.2, -.3))
    m.pary(("Reka#1", "Tulow", st(7.0, 16.2, .2)), ("Reka#2", "Reka#1", st(8.4, 11.0, 0)), ("Dlon#", "Reka#2", st(8.6, 6.8, -.1)), ("Palce#", "Dlon#", st(8.6, 4.3, -.2)), ("Noga#", "Tulow", st(3.9, 4.8, 0)))
    m.kosc("Kamizelka", "Tulow", st(0, 11.0, 0)).kosc("KamizelkaL", "Kamizelka", st(-8.9, 11.0, 0)).kosc("KamizelkaP", "Kamizelka", st(8.9, 11.0, 0)).kosc("Galaktyka", "Tulow", st(0, 11.0, 0)).kosc("Usmiech", "Glowa", st(0, 21.9, -13.2))

    futro = galaktyka if kosmos else (lambda x, y, z: B["futro_j"] if z < -1 and (x / 6.4) ** 2 + ((y - 9.6) / 7.2) ** 2 < 1 else B["futro_c"] if z > 3.0 and abs(x) < 5.6 and y > 5.5 else B["futro"])
    m.sciete("Tulow", futro, TULOW)
    if not kosmos:
        m.sciete("Galaktyka", galaktyka, [(q[0], q[1] + .22, q[2] + .22, q[3] + .1, *q[4:]) for q in TULOW[1:-1]], wieka="")
    m.sciete("Szyja", B["futro"], [(6.4, 3.0, 2.9, 1.2, 0, .4), (16.6, 3.5, 3.3, 1.4, 0, .4), (20.4, 3.6, 3.4, 1.4, 0, .4)])

    def glowa(x, y, z):
        if z < -3 and abs(x) < 4.7 and y < 21.5:
            return USTA
        if kosmos:
            return galaktyka(x + 3, y + 4, z) if z > -2.5 else B["futro"]
        if z > 4.4 or (z > -4.2 and siersc(z * 1.0 + 40 * (x > 0), y)):
            return B["futro_c"]
        return B["futro_j"] if z < -3.2 and ((abs(x) - OX) / 2.9) ** 2 + ((y - 29.6) / 2.6) ** 2 < 1 else B["futro"]
    m.sciete("Glowa", glowa, GLOWA)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", lambda x, y, z: USTA if y < 21.3 and abs(x) < 5.3 else B["pysk"], PYSK)
    for s in (-1, 1):  # siekacze: widać je dopiero, gdy otworzy pysk
        m.sciete("Glowa@pysk", ZAB, [(19.35, .82, .34, .15, s * .92, -10.9), (21.3, .9, .4, .15, s * .92, -10.9)], wieka="d")
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 21.05 else B["pysk"], [(18.4, 3.9, 3.1, 1.1, 0, -7.4), (19.2, 5.0, 3.8, 1.2, 0, -7.6), (21.1, 5.4, 4.0, 1.2, 0, -7.8)])
    m.sciete("Szczeka", JEZYK, [(20.8, 3.1, 2.9, 1.0, 0, -8.0), (21.25, 2.8, 2.6, .9, 0, -8.0)], wieka="g")
    for s, k in ((-1, "UszL"), (1, "UszP")):
        m.sciete(k, lambda x, y, z, s=s: B["uszko"] if z < 2.3 and y > 33.8 and abs(x - s * 5.8) < .72 else B["futro_c"], [(32.2, .9, .8, .35, s * 5.3, 2.8), (33.9, 1.25, .85, .5, s * 5.7, 2.8), (34.8, 1.05, .7, .45, s * 5.8, 2.8), (35.15, .55, .45, .25, s * 5.8, 2.8)], px=.25)

    # daszek: zielona obręcz i ekran nad oczami
    m.opaska("Daszek", OBR, GLOWA, 32.1, 33.5, .5)
    N = 14
    kat = [math.radians(-82 + 164 * i / N) for i in range(N + 1)]
    we = [np.array([6.5 * math.sin(a), 32.95, -6.3 * math.cos(a) ** .55]) for a in kat]
    ze = [np.array([8.3 * math.sin(a), 32.35 - .35 * math.cos(a), -1.0 - 9.0 * math.cos(a)]) for a in kat]
    d = np.array([0, .3, 0])
    for i in range(N):
        g = [we[i], we[i + 1], ze[i + 1], ze[i]]
        for q, b, n in ((g, DASZ_J if 4 <= i <= 5 else DASZ, (0, 1, -.1)), ([v - d for v in g], DASZ_C, (0, -1, 0))):
            m.sciana("Daszek", [q[0], q[1], q[2]], b, n=n).sciana("Daszek", [q[0], q[2], q[3]], b, n=n)
        m.sciana("Daszek", [ze[i], ze[i + 1], ze[i + 1] - d, ze[i] - d], OBR, n=(math.sin(kat[i]), 0, -math.cos(kat[i])))

    # ręce: ramię w futrze, przedramię w granatowym zarękawku ze ściągaczami, ciemna łapa
    m.sciete("RekaL1", (lambda x, y, z: galaktyka(x + 6, y, z)) if kosmos else B["futro"], RAMIE)
    PRZ = [(6.6, 1.6, 1.6, .7, -8.6, -.1), (7.0, 2.0, 2.0, .85, -8.6, -.1), (8.0, 2.5, 2.5, 1.0, -8.6, -.05), (10.4, 2.6, 2.7, 1.1, -8.4, 0), (11.6, 2.1, 2.2, .9, -8.3, .05)]
    m.sciete("RekaL2", lambda x, y, z: ZAREK_J if y < 7.0 or y > 11.0 else ZAREK, PRZ)
    lapa(m, B)
    # nogi
    m.sciete("NogaL", "2B3A94" if kosmos else B["futro"], [(1.4, 2.6, 2.7, 1.1, -4.0, 0), (5.6, 3.1, 3.2, 1.3, -4.0, 0)], wieka="")
    m.sciete("NogaL", B["lapa"], [(0, 2.9, 3.7, 1.2, -4.1, -1.2), (1.1, 2.8, 3.5, 1.1, -4.1, -1.1), (2.0, 2.0, 2.5, .8, -4.1, -.6)])
    for dx in (-1.8, 0, 1.8):
        z = -4.6 - (dx == 0) * .4
        m.sciete("NogaL", B["lapa"], [(0, .85, 1.2, .4, -4.1 + dx, z), (.9, .8, 1.1, .4, -4.1 + dx, z), (1.4, .45, .7, .3, -4.1 + dx, z + .2)])
    m.odbij("RekaL1", "RekaL2", "DlonL", "PalceL", "NogaL")
    owoc(m, "Mandarynka", 34.2, 0, -.3, planeta=kosmos)
    kamizelka(m)
    # koszulka drużyny z numerem 5, zwykle ukryta: A.widac(g, "Koszulka", "-Kamizelka") wkłada ją zamiast kamizelki
    from koszulki import koszulka_na
    m.kosc("Koszulka", "Tulow", st(0, 11.0, 0)).pary(("Koszulka#", "Reka#1", st(7.0, 16.2, .2)))
    koszulka_na(m, "Koszulka", TULOW, 4.4, 16.4, .6, "5", 9.4, .92, kolnierz=.9, lamowka=.7, tyl=(10.6, 1.05))
    koszulka_na(m, "KoszulkaL", RAMIE, 12.6, 17.0, .5, lamowka=.6)
    m.odbij("KoszulkaL")
    if kosmos:
        orbita(m, st)

    p = Plotno(.125, -7.5, 7.5, 20.5, 28.75)
    usta(p, B)
    m.naklej("Glowa@pysk", p, -13, na="Glowa@pysk", odsun=.1)
    p = Plotno(.25, -7, 7, 20.5, 28.5)
    p.maluj(OKO, p.pas(21.75, 22.5, -3.75, -2.75) | p.pas(21.75, 22.5, 2.75, 3.75))  # cały jego uśmiech
    m.naklej("Usmiech", p, -13, na="Glowa@pysk", odsun=.12)
    for n in MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, OY, -6.2), stale=True)
        p = Plotno(.125, -8, 8, 25.5, 34)
        oczy(p, n, B)
        m.naklej("Mina_" + n, p, -6.2, na="Glowa", odsun=.12)
    return m


def kamizelka(m):
    G = .55
    w = lambda y: (lambda q: q[0] - q[2])(przekroj(TULOW, y, G))  # pół szerokości płaskiego przodu
    dek = lambda y: max(.12, (y - 12.4) * .72) / w(y)  # wycięcie w serek
    POZ = [5.6, 8.4, 12.4, 14.4, 16.4, 17.6]
    b = lambda x, y, z: VEST_C if y < 6.3 or (z < -2 and abs(x) < dek(y) * w(y) + .75) else VEST
    plaszcz(m, "KamizelkaL", b, TULOW, POZ, G, lambda y: -2.5, lambda y: -dek(y), spod=PODSZ)
    plaszcz(m, "KamizelkaP", b, TULOW, POZ, G, dek, lambda y: 2.5, spod=PODSZ)
    for a, c in ((-5.0, -2.5), (2.5, 5.0)):
        plaszcz(m, "Kamizelka", VEST, TULOW, POZ, G, lambda y, a=a: a, lambda y, c=c: c, spod=PODSZ)
    przed = lambda y: przekroj(TULOW, y, G)[4] - przekroj(TULOW, y, G)[1]
    for y in (7.0, 9.4, 11.8):  # guziki
        krazek(m, "KamizelkaP", ZLOTO_C, 1.0, y, przed(y) - .12, .62, .62, n=10)
        krazek(m, "KamizelkaP", ZLOTO, 1.0, y, przed(y) - .2, .44, .44, n=10)
    # plakietka: złota łapka
    x, y = -4.0, 13.2
    z = przed(y) - .15
    krazek(m, "KamizelkaL", ZLOTO, x, y - .45, z, 1.15, .92, n=14)
    for dx, dy in ((-1.25, .45), (-.45, 1.05), (.45, 1.05), (1.25, .45)):
        krazek(m, "KamizelkaL", ZLOTO, x + dx, y + dy, z, .4, .5, n=8)
    # muszka pod brodą
    kokarda(m, "Kamizelka", (0, 16.7, przekroj(TULOW, 16.7)[4] - przekroj(TULOW, 16.7)[1] - .9), 2.6, VEST_C, OBR, wstazki=False)


def orbita(m, st):
    """planety krążące wokół owocu: kość Orbita ma staw w jego środku, kręci się w poziomie (lewo–prawo)"""
    m.kosc("Orbita", "Mandarynka", st(0, 36.5, -.3)).warstwa("Orbita@s", neon=True)
    for a, r, h, wiel, barwy, kolko in ((200, 9.6, -.6, 2.3, ("2FA8E8", "46E8DC", "7CF03C", "46E8DC", "2FA8E8"), False), (330, 10.2, 1.4, 2.0, ("C93AC8", "FF6CC0", "FF8CD0", "FF6CC0", "C93AC8"), True), (95, 9.8, 2.2, 1.9, ("E8A070", "FFD28A", "FFAA70", "FFD28A", "E8A070"), False), (30, 7.8, -.9, 1.1, ("C93AC8", "FF6CC0", "FFE08A", "FF6CC0", "C93AC8"), False)):
        t = math.radians(a)
        x, y, z = r * math.sin(t), 36.5 + h, -.3 - r * math.cos(t)
        m.obrotowa("Orbita", lambda i, j, barwy=barwy: barwy[j], [(y + wiel * math.sin(q), max(.05, wiel * math.cos(q))) for q in [math.radians(-90 + 36 * i) for i in range(6)]], boki=10, x=x, z=z)
        if kolko:
            R = [np.array([x + math.sin(u) * q, y + math.sin(u) * .45 * q, z + math.cos(u) * q]) for u in np.arange(12) / 12 * math.tau for q in (wiel * 1.3, wiel * 1.75)]
            for i in range(12):
                a0, a1, b0, b1 = R[2 * i], R[2 * i + 1], R[(2 * i + 2) % 24], R[(2 * i + 3) % 24]
                for n, bb in (((0, 1, 0), ZLOTO), ((0, -1, 0), ZLOTO_C)):
                    m.sciana("Orbita", [a0, a1, b1], bb, n=n).sciana("Orbita", [a0, b1, b0], bb, n=n)
    for i in range(12):  # świecące kropki toru
        t = math.tau * i / 12 + .2
        x, y, z = 9.7 * math.sin(t), 36.9 + 1.2 * math.sin(t * 2), -.3 - 9.7 * math.cos(t)
        kulka(m, "Orbita@s", "FFD84E", (x, y, z), .42, boki=4, pas=2)


def sama_mandarynka():
    m = Aktor(K, wierzch=-.5, spod=.8, bok=.14)
    m.kosc("Mandarynka", "", (0, 0, 0))
    owoc(m, "Mandarynka", 0)
    return m


if __name__ == "__main__":
    zapisz3(urzednik(), "urzednik")
    zapisz3(urzednik(True), "urzednik_kosmos", kod="urzednik")
    zapisz3(sama_mandarynka(), "mandarynka", kod="urzednik")
