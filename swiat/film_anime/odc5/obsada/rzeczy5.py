# -*- coding: utf-8 -*-
"""Rzeczy odcinka 5. python -B swiat/film_anime/odc5/obsada/rzeczy5.py [id …] → pliki .luau obok. Miary w studach.
kos_megafon i kos_pokrywa: te same co w łapach i na plecach smoka, z tym samym stawem, więc można je podmienić w locie: A.lalka("kos_megafon"):ustaw(smok:kosc("Megafon")), kos_pokrywa w smok:kosc("Pokrywa").
kos_pudelko: drewniana skrzynka 1,9 × 0,9 × 1,7, staw w środku spodu; na niej stoi smok.
kos_slonce: tarcza o promieniu 1 ze stawem w środku, przodem w −Z; kości DiodaKorona (kręci się przechyłem), DiodaTarcza, DiodaSrodek, BlaskZarSlonca.
kos_latarka: 1 stud, chwyt w stawie, świeci w −Z; DiodaSzklo i BlaskZLatarki (stożek światła, długość 5).
kos_koszulka3: luźna czerwona 3 w locie, kości jak koszulka_9_rzecz z odcinka 4 (Koszulka, KoszulkaB, KoszulkaC, KoszulkaD zginają się góra–dół, RekL, RekP).
kos_trojka: ta sama koszulka już na głowie smoka, wystają tylko rogi; staw w stawie jego głowy, RekL i RekP to rękawki.
kos_koszulka7: czarna koszulka z białą 7 na kota (kości kotka: UpperTorso, LeftUpperArm, RightUpperArm).
kos_tytan: Cardboard Titan z gry, kot z pudeł, 15 studów. Kości: Biodra, Tulow, Glowa, DiodaOczy, DiodaWysilek, DiodaIksy, RekaL1, RekaL2, DlonL, KlapyL (palce z klap) i P, NogaL1, NogaL2, StopaL i P.
kos_pudla: te same pudła luzem (Tulow, Biodra, Glowa, BarkL, RamieL, LokiecL, DlonL, UdoL, LydkaL, StopaL i P), każde ze stawem w środku; rozsypanie układa ../aktorzy_obsada5.luau.txt."""
import os
import sys
from pomoc5 import *  # noqa: F401,F403
from rekwizyty import NUMER
import rzeczy4 as R4
import importlib.util

_s = importlib.util.spec_from_file_location("smok5", os.path.join(TU5, "smok.py"))  # po ścieżce: modele/smok.py z gry ma tę samą nazwę i przy imporcie zapisuje swoje pliki
S5 = importlib.util.module_from_spec(_s)
_s.loader.exec_module(S5)
megafon, pokrywa, Z1, Z2, Z3 = S5.megafon, S5.pokrywa, S5.ZLOTO, S5.ZLOTO_C, S5.ZLOTO_J

DR, DR_C, DR_J, DR_S, GWOZDZ = "D99A54", "A8682E", "F0BE7C", "7A4620", "5A3A2A"
KART, KART_C, KART_CC, KART_J, TASMA, TASMA_C, MARKER, UCHO, MIETA = "DDA868", "B9824A", "8C5C32", "F2CB92", "FFF4D4", "E6C892", "3A2624", "F0A898", "5CF8B4"


def st_(K):
    return lambda x, y, z: (x * K, y * K, z * K)


def kos_megafon():
    m = Aktor(.08, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Megafon", "", (0, 0, 0))
    return megafon(m, "Megafon", (0, 0, 0))


def kos_pokrywa():
    m = Aktor(.08, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Pokrywa", "", (0, 0, 0))
    return pokrywa(m, "Pokrywa", (0, 0), 7.75 - 9.2, 10.95 - 9.2)  # u smoka od 7,75 do 10,95, staw w 9,2


def kos_pudelko():
    K = .1
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Pudelko", "", (0, 0, 0))
    k = "Pudelko"
    m.klocek(k, DR_S, -8.6, 8.6, .4, 8.4, -7.6, 7.6)
    for i in range(3):  # deski z przodu, z tyłu i po bokach
        y0 = .5 + 2.75 * i
        b = (DR, DR_J, DR)[i]
        for s in (-1, 1):
            m.klocek(k, b, -8.9, 8.9, y0, y0 + 2.5, *sorted((s * 7.4, s * 8.2)))
            m.klocek(k, b, *sorted((s * 8.4, s * 9.2)), y0, y0 + 2.5, -7.9, 7.9)
    for i in range(5):  # wieko
        z0 = -8.2 + 3.32 * i
        m.klocek(k, DR_J if i % 2 else DR, -9.2, 9.2, 8.3, 9.0, z0, z0 + 3.1)
    for sx in (-1, 1):
        for sz in (-1, 1):  # narożniki i gwoździe
            m.klocek(k, DR_C, *sorted((sx * 7.3, sx * 9.6)), 0, 8.6, *sorted((sz * 7.9, sz * 8.7)))
            m.klocek(k, DR_C, *sorted((sx * 8.9, sx * 9.7)), 0, 8.6, *sorted((sz * 6.4, sz * 8.7)))
            for y in (1.8, 7.2):
                m.klocek(k, GWOZDZ, *sorted((sx * 8.1, sx * 8.8)), y - .35, y + .35, *sorted((sz * 8.6, sz * 8.95)))
    for x in (-5.6, 1.2):  # z przodu wypalone strzałki „tą stroną do góry”
        napis(m, k, -8.2, STRZALKA, x, 6.6, .63, DR_S, .08)
    return m


def kos_slonce():
    K = .1
    m = Aktor(K, wierzch=0, spod=0, bok=0)
    for n in ("BlaskZarSlonca", "DiodaKorona", "DiodaTarcza", "DiodaSrodek"):
        m.kosc(n, "", (0, 0, 0))
    for s in (-1, 1):  # przód i tył takie same: słońce widać z obu stron
        for r, z in ((19, .6), (15.6, .5)):  # dwa stopnie poświaty, jak rysowane
            kolo(m, "BlaskZarSlonca", "FFD560", (0, 0), r, -s * z, s, 24)
        for i in range(16):
            a = 2 * math.pi * i / 16
            r0, r1, g = 10.4, (15.2, 12.8)[i % 2], (2.0, 1.5)[i % 2]
            c, d = math.cos(a), math.sin(a)
            q = lambda r, t: (r * d + t * c, r * c - t * d, 0)
            m.sciana("DiodaKorona", [q(r0, -g), q(r0, g), q(r1, g * .55), q(r1, -g * .55)], (Z1, Z2)[i % 2], n=(0, 0, s))
        kolo(m, "DiodaKorona", Z2, (0, 0), 10.6, s * .05, s, 24)
        kolo(m, "DiodaTarcza", Z1, (0, 0), 9.0, s * .12, s, 24)
        kolo(m, "DiodaSrodek", Z3, (0, 0), 6.8, s * .2, s, 24)
    return m


def kos_latarka():
    K = .1
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Latarka", "", (0, 0, 0)).kosc("DiodaSzklo", "Latarka", (0, 0, -.5)).kosc("BlaskZLatarki", "Latarka", (0, 0, -.5))
    m.rura("Latarka", lambda i, j: ("3B3F6B", "3B3F6B", "FFCC30", "E8463A", "E8463A", "FFCC30")[min(i, 5)], [(0, 0, 4.6), (0, 0, 4.0), (0, 0, -1.4), (0, 0, -2.2), (0, 0, -3.6), (0, 0, -5.0)], [1.0, 1.35, 1.35, 1.9, 2.5, 2.6], boki=10, obrot=18, gora=(0, 1, 0))
    m.klocek("Latarka", "FFF4C8", -.45, .45, 1.3, 1.75, -.6, .9)  # włącznik
    kolo(m, "DiodaSzklo", "FFFBE0", (0, 0), 2.2, -5.1, -1, 10)
    n = 14
    for i in range(n):
        a, b = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
        p = lambda t, r, z: (r * math.sin(t), r * math.cos(t), z)
        m.sciana("BlaskZLatarki", [p(a, 2.2, -5.2), p(b, 2.2, -5.2), p(b, 17, -55), p(a, 17, -55)], "FFF1B8", n=p((a + b) / 2, 1, .3))
    return m


def kos_koszulka3():
    stare = R4.NUMER
    R4.NUMER = dict(stare, **{"9": NUMER["3"]})
    try:
        return R4.koszulka_9_rzecz()
    finally:
        R4.NUMER = stare


def kos_trojka():
    K = .08
    st = st_(K)
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("Trojka", "", st(0, 12.8, 0)).kosc("RekL", "Trojka", st(-9.6, 19.2, -1.6)).kosc("RekP", "Trojka", st(9.6, 19.2, -1.6))
    C, C_C, C_J = R4.MSC_CZ, R4.MSC_CZ_C, "FFFFFF"
    k = "Trojka"
    B = [(5.4, 11.6, 10.6, 3.6, 0, -2.6), (6.6, 11.2, 10.3, 3.6, 0, -2.6), (10.0, 10.8, 9.9, 3.6, 0, -2.6), (14.4, 11.0, 10.2, 3.7, 0, -2.5), (19.8, 10.6, 8.9, 3.5, 0, -1.6), (23.6, 9.0, 7.6, 3.1, 0, -.9), (25.4, 7.0, 5.4, 2.4, 0, -.7), (25.9, 6.6, 4.4, 2.2, 0, -.6)]
    m.sciete(k, lambda x, y, z: C_J if y < 6.5 else C, B, wieka="g")
    m.wielokat(k, [(x, 5.5, z) for x, z in ((-8, -12.6), (8, -12.6), (11, -9.6), (11, 4.6), (8, 7.4), (-8, 7.4), (-11, 4.6), (-11, -9.6))], C_C, (0, -1, 0))
    for x, z, s in ((-7.6, -12.4, 1), (7.8, -12.2, -1), (-11.4, -5.0, 1), (11.3, -4.0, -1), (10.2, -10.6, -1)):  # fałdy na brzegu
        m.rura(k, C_C, [(x, 6.8, z), (x + .3 * s, 10.5, z * .97), (x + .2 * s, 14.0, z * .95)], [(.55, .5), (.45, .4), (.1, .1)], ksztalt=KS, gora=(0, 0, 1))
    # kołnierz: biały owal dookoła rogów, w środku ciemno
    n = 16
    m.rura(k, C_J, [(7.0 * math.sin(2 * math.pi * i / n), 25.9 + .5 * abs(math.sin(2 * math.pi * i / n)), -.7 + 3.4 * math.cos(2 * math.pi * i / n)) for i in range(n)], [(.8, .8)] * n, zamknij=True, ksztalt=KS, gora=(0, 1, 0))
    m.wielokat(k, [(6.4 * math.sin(2 * math.pi * i / n), 25.98, -.7 + 2.9 * math.cos(2 * math.pi * i / n)) for i in range(n)], "6E1026", (0, 1, 0))
    for s, z in ((-1, "RekL"), (1, "RekP")):  # rękawki opadają jak uszy
        m.rura(z, C, [(s * 8.6, 20.0, -1.6), (s * 12.6, 19.4, -1.6), (s * 16.4, 16.4, -1.8)], [(3.0, 2.6), (3.5, 2.7), (3.5, 2.6)], ksztalt=KS, gora=(0, 1, 0))
        m.rura(z, C_J, [(s * 16.0, 16.7, -1.8), (s * 17.4, 15.3, -1.9)], [(3.75, 2.85), (3.75, 2.85)], ksztalt=KS, gora=(0, 1, 0))
    q = 1.45
    p = Plotno(q / 4, -3 * q, 3 * q, 7.4, 7.4 + 9 * q)
    for j, r in enumerate(NUMER["3"].split()):
        for i, c in enumerate(r):
            if c == "X":
                x0, y1 = -3 * q + i * q, 7.4 + (9 - j) * q
                p.maluj("FFFFFF", p.pas(y1 - q + .01, y1 - .01, x0 + .01, x0 + q - .01))
    m.naklej(k, p, 0, na=k, odsun=.14)
    return m


def kos_koszulka7():
    B = dict(tlo="2B2740", bok="1A1728", lam="F4F1FF", cyfra="FFFFFF", cien="0C0A14")
    m = Aktor(.05, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("UpperTorso", "", (0, 1.0, 0)).kosc("LeftUpperArm", "UpperTorso", (-.86, 1.71, 0)).kosc("RightUpperArm", "UpperTorso", (.86, 1.71, 0))
    koszulka_na(m, "UpperTorso", [(16.4, 15.9, 13.7, 3.6), (22, 16.2, 13.9, 3.8), (33, 15.6, 13.4, 3.6)], 16.4, 32.4, .5, barwy=B, lamowka=.9)
    for s in (-1, 1):  # siódemka z dwóch prostych belek na płaskiej tabliczce: numer z pikseli rwał się na załamaniu koszulki i wyglądał jak znak zapytania
        for barwa, d, z in ((B["cien"], .75, 14.6), (B["cyfra"], 0, 14.78)):
            for belka in (((-4.2, 4.6), (4.2, 4.6), (4.2, 2.0), (-4.2, 2.0)), ((1.1, 2.0), (4.2, 2.0), (.5, -4.6), (-2.7, -4.6))):
                m.sciana("UpperTorso", [(s * (x + d), 23.7 + y - d, s * z) for x, y in belka], barwa, n=(0, 0, s))
    X = -18.2
    koszulka_na(m, "LeftUpperArm", [(27.0, 7.6, 7.4, 2.6, X, 0), (31.0, 8.0, 7.8, 2.8, X, 0), (35.6, 7.6, 7.4, 2.8, X, 0), (37.8, 5.0, 5.0, 2.0, X + .6, 0)], 27.4, 37.0, .85, barwy=B, lamowka=1.3)
    for z in [z for z in list(m.w) if z.split("@")[0] == "LeftUpperArm"]:
        m.wiel[z.replace("Left", "Right")] = [([(-x, y, q) for x, y, q in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in m.wiel[z]]
    return m


# ---------------------------------------------------------------- CARDBOARD TITAN
KT = .25
TON = ((KART, KART_J, KART_C), ("CF9A5A", "E6BC80", "A87038"), ("E9BA7E", "FAD8A4", "C6904E"))  # każde pudło z innej paczki
PUDLA = (  # nazwa pudła, kość robota, środek, wymiary w kostkach, taśma (p: przez przód, b: przez boki), odcień
    ("Tulow", "Tulow", (0, 34.0, 0), (22, 16.6, 13), "p", 0), ("Biodra", "Biodra", (0, 22.2, 0), (18.6, 6.6, 10.6), "b", 1), ("Glowa", "Glowa", (0, 49.0, 0), (19, 12.6, 12.6), "p", 2),
    ("BarkL", "RekaL1", (-15.0, 38.6, 0), (7.4, 7.6, 8.4), "p", 1), ("RamieL", "RekaL1", (-15.6, 30.0, 0), (6.0, 10.4, 6.4), "", 0), ("LokiecL", "RekaL2", (-16.2, 20.0, -.3), (7.0, 11.6, 7.4), "b", 2), ("DlonL", "DlonL", (-16.4, 11.8, -.6), (8.0, 6.0, 8.4), "", 0),
    ("UdoL", "NogaL1", (-5.7, 15.6, -.2), (7.4, 8.2, 7.4), "", 2), ("LydkaL", "NogaL2", (-5.8, 7.6, -.2), (6.4, 8.4, 6.8), "b", 0), ("StopaL", "StopaL", (-6.0, 1.75, -1.4), (8.6, 3.4, 11.0), "p", 1))
STRZALKA = "...#... ..###.. .#####. ####### ..###.. ..###.. ..###.."
LAPKA = "..#.#.. #.#.#.# #.....# ..###.. .#####. .#####. ..#.#.."


def pudlo(m, k, s, w, tasma="p", ton=0):
    """pudło o środku s i wymiarach w (kostki): tektura, jaśniejsze krawędzie wieka, ciemny spód, taśma przez wieko i przód (p) albo przez boki (b)"""
    (x, y, z), (a, b, c) = s, [q / 2 for q in w]
    T, J, C = TON[ton]
    m.klocek(k, T, x - a, x + a, y - b, y + b, z - c, z + c)
    m.klocek(k, J, x - a - .12, x + a + .12, y + b - .7, y + b + .05, z - c - .12, z + c + .12)
    m.klocek(k, C, x - a - .1, x + a + .1, y - b - .05, y - b + .6, z - c - .1, z + c + .1)
    if tasma == "p":
        m.klocek(k, TASMA, x - 1.0, x + 1.0, y + b + .02, y + b + .2, z - c - .2, z + c + .2)
        for zn in (-1, 1):
            m.klocek(k, TASMA, x - 1.0, x + 1.0, y + b - min(3.2, b), y + b + .2, *sorted((z + zn * (c + .1), z + zn * (c + .3))))
    elif tasma == "b":
        m.klocek(k, TASMA, x - a - .2, x + a + .2, y + b + .02, y + b + .2, z - 1.0, z + 1.0)
        for zn in (-1, 1):
            m.klocek(k, TASMA, *sorted((x + zn * (a + .1), x + zn * (a + .3))), y + b - min(3.2, b), y + b + .2, z - 1.0, z + 1.0)
    return m


def napis(m, k, z, wiersze, x0, y1, q, barwa=MARKER, odsun=.1):
    """rysunek na płaskiej ściance z = const; x0: lewy brzeg od strony patrzącego, y1: góra, q: bok kratki"""
    r = wiersze.split()
    p = Plotno(q, x0, x0 + q * max(map(len, r)), y1 - q * len(r), y1)
    for j, w in enumerate(r):
        for i, c in enumerate(w):
            if c == "#":
                p.maluj(barwa, p.pas(y1 - (j + 1) * q + .001, y1 - j * q - .001, x0 + i * q + .001, x0 + (i + 1) * q - .001))
    m.naklej(k, p, z, odsun=odsun)


def pudla(m, k):
    """wszystkie pudła z rysunkami; k(nazwa pudła) → kość"""
    for n, _, s, w, t, ton in PUDLA:
        pudlo(m, k(n), s, w, t, ton)
    napis(m, k("Tulow"), -6.5, "#...#.###..##..#...# ##.##.#...#..#.#...# #.#.#.##..#..#.#.#.# #...#.#...#..#.##.## #...#.###..##..#...#", -9.0, 34.6, .9)
    for x in (-7.6, 3.6):
        napis(m, k("Biodra"), -5.3, STRZALKA, x, 24.3, .57)
    # głowa kota: oczodoły ze świecącą miętą, pyszczek i wąsy markerem, uszy z zagiętych klap
    g = k("Glowa")
    for s in (-1, 1):
        m.klocek(g, MARKER, *sorted((s * 2.4, s * 7.6)), 47.8, 52.6, -6.45, -6.2)
        m.klocek("DiodaOczy", MIETA, *sorted((s * 3.1, s * 6.9)), 48.5, 51.9, -6.62, -6.4)
        m.klocek("DiodaOczy", MARKER, *sorted((s * 4.5, s * 5.5)), 49.0, 51.4, -6.8, -6.5)
        for i in range(2):
            m.kloc(g, MARKER, (s * 8.4, 46.8 - 1.3 * i, -6.4), (3.4, .4, .3), (0, 0, s * (6 - 10 * i)))
        m.plyta(g, TON[2][0], [(s * 9.3, 54.8), (s * 3.6, 54.8), (s * 7.6, 61.0)], -1.6, .4)
        m.plyta(g, UCHO, [(s * 8.2, 55.4), (s * 5.2, 55.4), (s * 7.3, 59.0)], -1.85, -1.5)
    for x, wys, iks in ((-6.8, "##.... .##... ..##.. ..##.. .##... ##....", "#...# ##.## .###. ##.## #...#"), (3.2, "....## ...##. ..##.. ..##.. ...##. ....##", "#...# ##.## .###. ##.## #...#")):
        napis(m, "DiodaWysilek", -6.45, wys, x, 51.9, .6, MIETA, .16)
        napis(m, "DiodaIksy", -6.45, iks, x - .05, 52.05, .74, MIETA, .16)
    napis(m, g, -6.3, "...###... ...###... ....#.... #...#...# .###.###.", -2.25, 47.6, .5)
    # dłoń to otwarte pudełko, klapy udają palce
    d = k("KlapyL")
    for dx, dz, w in ((-4.1, 0, (.5, 5.0, 7.2)), (4.1, 0, (.5, 5.0, 7.2)), (0, -4.3, (6.8, 5.0, .5)), (0, 4.3, (6.8, 5.0, .5))):
        m.kloc(d, KART_J if dx else KART, (-16.4 + dx * 1.22, 6.9, -.6 + dz * 1.22), w, (-14 * (1 if dz > 0 else -1) if dz else 0, 0, (14 if dx > 0 else -14) if dx else 0))
    napis(m, k("LokiecL"), -4.0, LAPKA, 14.0, 21.6, .62)
    lewe = [k(n) for n in ("BarkL", "RamieL", "LokiecL", "DlonL", "KlapyL", "UdoL", "LydkaL", "StopaL")]
    m.odbij(*dict.fromkeys(lewe))
    # łaty z taśmy tylko po jednej stronie, bo ktoś to sklejał w pośpiechu
    P = lambda n: k(n[:-1] + "L").replace("L1", "P1").replace("L2", "P2") if n[-1] == "P" and k(n[:-1] + "L")[-1] in "12" else n
    m.kloc(P("BarkP"), TASMA, (15.6, 38.0, -4.3), (6.0, 1.5, .3), (0, 0, 38)).kloc(P("BarkP"), TASMA_C, (15.6, 38.0, -4.36), (6.0, 1.5, .3), (0, 0, -34))
    m.kloc(k("Tulow"), TASMA, (-9.0, 28.0, -6.6), (6.2, 1.5, .3), (0, 0, -24))
    m.kloc(P("UdoP"), TASMA, (5.7, 16.4, -4.0), (5.4, 1.4, .3), (0, 0, 16))
    return m


def kos_tytan():
    st = st_(KT)
    m = Aktor(KT, wierzch=-.45, spod=.9, bok=.12)
    m.kosc("Biodra", "", st(0, 22.4, 0)).kosc("Tulow", "Biodra", st(0, 25.6, 0)).kosc("Glowa", "Tulow", st(0, 42.4, 0))
    for n in ("DiodaOczy", "DiodaWysilek", "DiodaIksy"):
        m.kosc(n, "Glowa", st(0, 50.2, -6.4))
    m.pary(("Reka#1", "Tulow", st(14.6, 39.4, 0)), ("Reka#2", "Reka#1", st(16.0, 25.4, 0)), ("Dlon#", "Reka#2", st(16.4, 14.6, -.6)), ("Klapy#", "Dlon#", st(16.4, 8.6, -.6)),
           ("Noga#1", "Biodra", st(5.6, 19.2, 0)), ("Noga#2", "Noga#1", st(5.8, 11.4, -.4)), ("Stopa#", "Noga#2", st(5.8, 3.4, .2)))
    K = {n: k for n, k, *_ in PUDLA}
    return pudla(m, lambda n: K.get(n, n))


def kos_pudla():
    """te same pudła luzem: każde na własnej kości ze stawem w środku; z tego robi się kupa po rozsypaniu robota"""
    m = Aktor(KT, wierzch=-.45, spod=.9, bok=.12)
    for n, _, s, *_ in PUDLA:
        for q, zn in ((n, 1), (n[:-1] + "P", -1)) if n[-1] == "L" else ((n, 1),):
            m.kosc(q, "", (s[0] * zn * KT, s[1] * KT, s[2] * KT))
    for q, zn in (("L", -1), ("P", 1)):
        m.kosc("Klapy" + q, "Dlon" + q, (16.4 * zn * KT, 8.6 * KT, -.6 * KT))
    for n in ("DiodaOczy", "DiodaWysilek", "DiodaIksy"):
        m.kosc(n, "Glowa", (0, 50.2 * KT, -6.4 * KT))
    return pudla(m, lambda n: n)


KTO = {"kos_megafon": kos_megafon, "kos_pokrywa": kos_pokrywa, "kos_pudelko": kos_pudelko, "kos_slonce": kos_slonce, "kos_latarka": kos_latarka, "kos_koszulka3": kos_koszulka3, "kos_trojka": kos_trojka, "kos_koszulka7": kos_koszulka7, "kos_tytan": kos_tytan, "kos_pudla": kos_pudla}
if __name__ == "__main__":
    for i in sys.argv[1:] or KTO:
        zapisz5(KTO[i](), i, kod="rzeczy5")
