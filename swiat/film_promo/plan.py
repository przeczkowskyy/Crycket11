# -*- coding: utf-8 -*-
"""Plan filmu: co, kiedy i z której kamery. 30 kl./s, muzyka 150 uderzeń na minutę, więc uderzenie = 12 klatek, takt = 48.
Układ boiska: bramka z = −33, środek z = 20, y w górę; w scenach notatnika układ kotka: −Z przed nim, strony w (0; 4,2; −3,66). „pion” to 1080×1920, „poziom” 1920×1080; każda wersja ma własne kamery."""

# ------------------------------------------------------------------ TYTUŁ: zmień tu, potem README „Nowy tytuł” (liczy się tylko ostatnie ujęcie)
# w poziomie dwa pierwsze z trzech wierszy stają obok siebie; „O” w SCORE to piłka, tak jak w logo gry
TYTUL = ["SCORE", "ANIME GOALS", "FOR ANIMALS"]
PODPIS = ["COMING SOON", "ON ROBLOX"]

# część kadru (od góry, do dołu, szerokość), w której mieści się tytuł; z góry i z prawej zostaje miejsce na przyciski telefonu
POLE_TYTULU = {"pion": (0.078, 0.304, 0.88), "poziom": (0.040, 0.235, 0.86)}
POLE_PODPISU = {"pion": (0.337, 0.385), "poziom": (0.292, 0.345, 0.705)}  # środki napisów: w pionie wysokość obu, w poziomie wspólna wysokość i miejsca w bok
TYTUL_WPADA, PODPIS_WPADA, SKOK = [24, 36, 48], 60, 72  # klatki ostatniego ujęcia: kolejne wiersze, podpis, ostatnie mocne uderzenie muzyki

KL = 30
CIEMNO, DZIEN = "noc", "dzien"


def u(od, do, pion, poziom=None, **k):  # puste gra() to też kamera: czysta kamera z gry
    return dict(od=od, do=do, pion=pion, poziom=pion if poziom is None else poziom, **k)


def gra(**k):  # kamera z gry: szerzej (ile razy szerszy kąt), dalej (studów), wyzej (o ile wyżej celuje), unies, bok, skret (o ile w prawo patrzy na 10 studach); liczba albo klucze [(klatka, wartość)]
    return k


def zwierz(f, D, y, fov, bok=0.0, h=2.2):  # klucz kamery patrzącej na zwierzaka z kapsuły (stoi w −1,1; −17,5): D studów od niego, celuje na wysokość y, bok: o ile w prawo
    x, z, bx, bz = -1.1 + 0.455 * D, -17.5 + 0.89 * D, 0.89 * bok, -0.455 * bok
    return (f, (x + bx, h, z + bz), (-1.1 + bx, y, -17.5 + bz), fov)


KRAINY = [("trawa", DZIEN, 12), ("candy", DZIEN, 12), ("pustynia", DZIEN, 12), ("ocean", DZIEN, 6), ("olimp", DZIEN, 6), ("smocza", DZIEN, 6), ("wulkan", DZIEN, 6),  # od jasnych do ciemnych, więc szybkie cięcia nie migają
          ("widmo", CIEMNO, 6), ("kosmos", CIEMNO, 6), ("miasto", CIEMNO, 6), ("lodowiec", CIEMNO, 6)]
_od = [sum(n for *_, n in KRAINY[:i]) for i in range(len(KRAINY))]
_bieg = [(0, (12.0, 2.0, 4.6), (-0.6, 4.4, -2.6), 60)], [(0, (10.2, 2.0, 4.4), (-0.6, 3.5, -0.8), 45)]

SCENY = {
    # HAK: oko z głębiny otwiera się pod murawą, kotek kopie piłkę prosto w obiektyw
    "hak": dict(n=48, typ="skill", atak="otchlan", obrona="dziura", strefa="kosmos", G=(0, 14), swiatlo=CIEMNO,
                czas=[(0, 1.74), (10, 2.10), (14, 2.50), (22, 2.72), (28, 3.06), (30, 3.10), (48, 3.28)],
                w_kamere=(30, 47),
                drga=[(12, 0.25), (30, 0.4)],
                ujecia=[u(0, 48, [(0, (0, 21, -10), (0, 0, 10.6), 60), (28, (0, 17, -9), (0, 0.8, 11.2), 58), (47, (0, 14, -7), (0, 2.6, 12.0), 58)],
                          [(0, (0, 19, -12), (0, 0, 5.4), 56), (28, (0, 17, -12), (0, 0.3, 6.4), 56), (47, (0, 14, -11), (0, 1.6, 8.6), 54)])]),
    # BIEG: kotek prowadzi piłkę na kamerę, obrońca jedzie wślizgiem, ruletka
    "bieg": dict(n=48, typ="bieg", strefa="trawa", swiatlo=DZIEN, ukryj=("szyld",), drga=[(38, 0.2)],
                 czas=[(0, 0.10), (24, 1.02), (26, 1.24), (44, 1.78), (48, 1.94)],
                 ujecia=[u(0, 24, [(0, (3.2, 1.2, -10), (0.3, 4.1, 0), 58), (23, (2.0, 1.0, -8.4), (0.2, 4.1, 0), 58)], [(0, (4.5, 1.2, -9), (2.6, 2.9, 0), 44), (23, (3.5, 1.0, -8.0), (2.2, 2.9, 0), 44)], za="kot"),
                         u(24, 48, [(24, (-7, 5, -15), (3.4, 1.8, 0), 58), (38, (-4.0, 3.6, -13.0), (1.4, 2.0, 0), 58), (47, (-2.0, 2.6, -10.5), (-0.2, 2.4, 0), 56)],
                           [(24, (-7.5, 4, -14), (4.4, 1.6, 0), 44), (38, (-4.5, 3.2, -12.0), (1.6, 1.8, 0), 44), (47, (-2.5, 2.4, -10), (-0.4, 2.2, 0), 44)], za="kot")]),
    # NOTATNIKI: dwa błyskawiczne otwierania, potem jedno całe: smok, strony, tabliczki, dwa smoki, wybuch, godło
    "nb_neon": dict(n=24, typ="notatnik", strefa="lobby", kto=("notes8", "lotos", 0, 8, 180), swiatlo=DZIEN,
                    czas=[(0, 0.30), (24, 1.95)], ujecia=[u(0, 24, gra(szerzej=1.5), gra())]),
    "nb_divine": dict(n=24, typ="notatnik", strefa="lobby", kto=("notes9", "geneza", 0, 8, 180), swiatlo=DZIEN,
                      czas=[(0, 0.25), (24, 1.95)], ujecia=[u(0, 24, gra(szerzej=1.5), gra())]),
    "nb_smoki": dict(n=192, typ="notatnik", strefa="lobby", kto=("notes11", "smoki", 0, 8, 180), swiatlo=DZIEN, drga=[(96, 0.10), (108, 0.12), (132, 0.25), (144, 0.6), (156, 0.12)],
                     noc=[(92, 0), (104, 1), (192, 1)], barwa=[(0, 0.9), (94, 0.9), (106, 0.3), (192, 0.3)],  # noc: niebo i plac gasną na czas własnej sceny skilla; barwa: ile zostaje z przygaszenia z gry
                     czas=[(0, 0.10), (40, 2.02), (48, 3.133), (54, 3.473), (60, 3.833), (66, 4.273), (72, 5.273), (84, 6.723), (96, 7.673), (104, 8.30), (108, 8.48), (120, 9.47), (130, 9.95), (132, 10.03), (139, 10.77), (144, 11.22), (152, 11.72), (164, 12.70), (170, 13.27), (192, 14.40)],
                     ujecia=[u(0, 42, gra(szerzej=1.5, bok=[(0, 0), (10, 0), (17, 1.6), (27, 1.6), (36, 0)]), gra()), u(42, 96, gra(szerzej=1.4), gra()),
                             u(96, 144, gra(szerzej=1.7, dalej=[(96, 0), (108, 4), (143, 4)]), gra()), u(144, 192, gra(szerzej=1.7, dalej=[(144, 3), (150, 4.5), (164, 4.5), (184, 3), (191, 3)]), gra())]),
    # ZDOBYTY STRZAŁ OD RAZU W MECZU
    "smoki": dict(n=72, typ="skill", atak="smoki", obrona="dzwon", strefa="smocza", G=(-4, 6), swiatlo=CIEMNO,
                  czas=[(0, 1.60), (11, 2.40), (12, 3.06), (13, 3.12), (35, 4.98), (36, 10.60), (46, 10.96), (47, 11.10), (48, 12.10), (72, 13.20)],
                  drga=[(13, 0.2), (36, 0.4), (48, 0.6)],
                  ujecia=[u(0, 12, gra(szerzej=1.75, bok=3.2, dalej=2), gra(bok=2)), u(12, 36, gra(szerzej=1.75, bok=[(12, 1.5), (17, 1.0), (24, -4.5), (35, -3.0)], dalej=2), gra(szerzej=[(12, 0.72), (20, 0.72), (29, 1.0)])), u(36, 48, gra(szerzej=1.7, bok=-0.5), gra()),
                          u(48, 72, gra(szerzej=1.7, bok=2.2, dalej=[(48, 1), (71, -1)]), gra(szerzej=0.8, bok=2.0))]),
    "lew": dict(n=24, typ="skill", atak="lew", obrona="paszcza", strefa="wulkan", G=(-4, 6), swiatlo=CIEMNO,
                czas=[(0, 2.10), (9, 2.96), (10, 3.46), (24, 4.10)], drga=[(0, 0.25), (10, 0.3)],
                ujecia=[u(0, 10, gra(szerzej=1.6, bok=0.4), gra(bok=2.5)), # lew leci prosto na widza: kamera wychodzi mu naprzeciw i obraca się do niego
                         u(10, 24, gra(szerzej=[(10, 1.5), (18, 1.45), (23, 1.08)], bok=[(10, -3.2), (23, 5)], skret=[(10, 0), (16, -3.0), (23, -8.2)], wyzej=[(10, 0), (23, 1.0)], dalej=[(10, 1), (23, -8)]),
                           gra(szerzej=[(10, 1.05), (17, 1.0), (23, 0.78)], bok=[(10, 0), (23, 5)], skret=[(10, 0), (16, -3), (23, -8)], wyzej=[(10, 0.4), (23, 1.3)], dalej=[(10, 0), (23, -9)]))]),
    "duchy": dict(n=36, typ="skill", atak="duchy", obrona="dynia", strefa="widmo", G=(-4, 6), swiatlo=CIEMNO,
                  czas=[(0, 3.70), (11, 4.40), (12, 11.10), (24, 11.54), (28, 11.70), (36, 12.10)], drga=[(12, 0.35), (24, 0.4)],
                  ujecia=[u(0, 12, gra(szerzej=1.6, bok=0.5)), u(12, 36, gra(szerzej=1.75, bok=[(12, 0), (24, 2.6), (35, 3.0)], dalej=2), gra(bok=2))]),
    "sen": dict(n=36, typ="skill", atak="sen", obrona="lawina", strefa="lodowiec", G=(-4, 6), swiatlo=CIEMNO, osobno=True, ciemniej=(("Chmura", "Schody"), (0.44, 0.33, 0.78)),  # jasne chmury i łuki lecą tuż przed kamerą: w pełnym świetle kadr by migał
                czas=[(0, 2.86), (6, 3.10), (13, 3.60), (14, 4.10), (24, 4.80), (36, 5.24)], drga=[(6, 0.2), (24, 0.3)],
                ujecia=[u(0, 14, gra(szerzej=1.6, bok=1.4), gra(szerzej=0.85)), u(14, 36, gra(szerzej=1.6, bok=[(14, 0.5), (24, 1.0)]), gra(szerzej=[(14, 1), (18, 0.95), (28, 0.68), (35, 0.64)]))]),
    "nb_final": dict(n=24, typ="notatnik", strefa="lobby", kto=("notes11", "final", 0, 8, 180), swiatlo=DZIEN,
                     noc=1, czas=[(0, 12.60), (24, 14.60)], ujecia=[u(0, 24, gra(szerzej=1.5), gra())]),
    "kartka": dict(n=72, typ="skill", atak="final", obrona="ronin", strefa="miasto", G=(-4, 6), swiatlo=CIEMNO,
                   czas=[(0, 3.02), (4, 3.14), (28, 4.30), (40, 5.00), (41, 10.90), (47, 11.38), (48, 11.48), (54, 12.00), (72, 13.00)],
                   drga=[(4, 0.2), (41, 0.35), (48, 0.6)], ujecia=[u(0, 41, gra(szerzej=1.6, bok=[(0, 2.6), (5, 2.2), (12, 0.4), (40, 0.4)]), gra()), u(41, 72, gra(szerzej=1.6, bok=[(41, 0), (48, 0.8)]), gra())]),
    "tap": dict(n=60, typ="skill", atak="mech", obrona="ronin", strefa="miasto", G=(-4, 6), swiatlo=CIEMNO, drga=[(0, 0.10), (12, 0.14), (24, 0.2), (40, 0.4), (48, 0.6)],
                czas=[(0, 9.90), (36, 10.60), (40, 10.92), (46, 11.20), (48, 11.32), (60, 11.95)], ujecia=[u(0, 60, gra(szerzej=1.6, dalej=[(0, 2), (38, -3), (48, 1), (59, 2)]), gra(dalej=[(0, 1), (38, -5), (48, 0), (59, 1)]))]),
    # ZWIERZAKI: sekretny z własną sceną, potem sześć wielkości
    "motyl": dict(n=72, typ="kapsula", strefa="candy", kto=("motyl", "zwykly", "huge"), swiatlo=DZIEN, osobno=True, drga=[(12, 0.25), (36, 0.5)], barwa=[(0, 0.35), (12, 0.35), (20, 0.0), (72, 0.0)],
                  czas=[(0, 19.05), (6, 19.22), (12, 19.55), (24, 20.02), (36, 20.96), (37, 21.07), (48, 21.80), (60, 22.36), (72, 22.62)], ujecia=[u(0, 72, gra(szerzej=1.45, bok=[(0, -2.4), (10, -2.4), (20, 0)], wyzej=[(0, -1.6), (10, -1.6), (20, 0)], dalej=[(0, -3), (10, -3), (20, 0), (48, 0), (58, -7), (71, -10)]),
                                    gra(szerzej=1.1, bok=[(0, -1.0), (10, -1.0), (20, 1.5), (48, 1.5), (56, 3.2)], wyzej=[(0, -1.4), (10, -1.4), (20, 0)], dalej=[(0, -3), (10, -3), (20, 0), (48, 0), (58, -7), (71, -10)]))]),
    "rosnie": dict(n=72, typ="kapsula", strefa="trawa", kto=("kaczka", "zwykly", "infinite"), swiatlo=DZIEN, osobno=True, czerwien=0.77, drga=[(0, 0.2), (12, 0.3), (24, 0.45), (30, 0.55), (36, 0.7), (48, 1.4)], barwa=[(0, 0), (38, 0), (42, 0.5), (47, 0.5), (48, 0), (72, 0)],  # noc zapada tylko w ciszy przed INFINITE
                   czas=[(0, 12.50), (1, 12.54), (9, 12.80), (12, 13.25), (21, 13.60), (24, 14.21), (27, 14.50), (30, 15.31), (33, 15.62), (36, 16.50), (40, 16.85), (47, 18.40), (48, 18.70), (72, 20.0)],
                   ujecia=[u(0, 72, [zwierz(0, 14, 3.7, 58), zwierz(11, 14.5, 4.2, 58), zwierz(15, 17, 5.4, 58), zwierz(23, 17.5, 6.0, 58), zwierz(27, 21, 7.6, 58), zwierz(29, 21, 8.2, 58), zwierz(32, 24.5, 9.6, 58), zwierz(35, 24.5, 10.2, 58),
                                     zwierz(39, 27.5, 11.4, 58), zwierz(47, 25, 10.8, 58), zwierz(48, 25, 11.4, 58), zwierz(52, 31, 13.7, 58), zwierz(71, 29.5, 13.4, 58)],
                             [zwierz(0, 12, 2.6, 50, 2.8), zwierz(11, 12.4, 3.0, 50, 2.8), zwierz(15, 14.5, 4.1, 50, 3.4), zwierz(23, 15, 4.6, 50, 3.4), zwierz(27, 18, 6.0, 50, 4.2), zwierz(29, 18, 6.4, 50, 4.2), zwierz(32, 21, 7.6, 50, 4.9), zwierz(35, 21, 8.0, 50, 4.9),
                              zwierz(39, 23.5, 9.2, 50, 5.5), zwierz(47, 21.5, 8.6, 50, 5.0), zwierz(48, 21.5, 9.2, 50, 5.0), zwierz(52, 26.5, 11.2, 50, 6.2), zwierz(71, 25.5, 11.0, 50, 6.0)])]),
    # KRAINY: kotek biegnie bez przerwy w tym samym miejscu kadru, a świat zmienia się pod nim jedenaście razy
    **{"kraina_" + k: dict(n=n, typ="kraina", strefa=k, kto=(str(od),), swiatlo=s, fstop=1.0, ujecia=[u(0, n, *_bieg, za="kot")]) for (k, s, n), od in zip(KRAINY, _od)},
    "zagroda": dict(n=48, typ="zagroda", strefa="lobby", swiatlo=DZIEN, ukryj=("brama3",), czas=[(0, 0.0), (48, 1.9)],  # brama tej zagrody stoi tuż za kamerą
                    ujecia=[u(0, 48, [(0, (2.0, 14, -29), (0, 7.8, 6), 58), (47, (-1, 12, -26), (0, 8.2, 6), 58)], [(0, (3.0, 9, -27), (0, 9.6, 6), 48), (47, (-1, 8, -25), (0, 9.8, 6), 48)], za="kot")]),
    # FINAŁ: tłum zwierzaków i tytuł z klocków
    "final": dict(n=120, typ="final", strefa="trawa", swiatlo=DZIEN, ukryj=("chmura",), fstop=1.4, drga=[(12, 0.4), (24, 0.12), (36, 0.12), (48, 0.12), (72, 0.35)],
                  ujecia=[u(0, 120, [(0, (0, 5, 56), (0, 11.0, 25.5), 53), (12, (0, 5, 54), (0, 11.0, 25.5), 53), (119, (0, 5, 52), (0, 11.0, 25.5), 53)],
                            [(0, (0, 5, 65), (0, 11.1, 25.5), 39), (12, (0, 5, 63.5), (0, 11.1, 25.5), 39), (119, (0, 5, 62), (0, 11.0, 25.5), 39)])]),  # stopy kotka i piłka mieszczą się do końca
}
KOLEJ = list(SCENY)
START, _f = {}, 0
for _k in KOLEJ:
    START[_k] = _f
    _f += SCENY[_k]["n"]
OKLADKA = ("final", 106)  # klatka na okladka2.jpg i okladka2_poziom.jpg: nazwa stoi, błysk już przeszedł
RAZEM = _f

ROZMIAR = {"pion": (1080, 1920), "poziom": (1920, 1080)}
