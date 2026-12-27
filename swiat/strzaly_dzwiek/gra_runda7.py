# -*- coding: utf-8 -*-
"""Tory skilli siódmej rundy: kiedy co gra. Składa je gra.py do czwartego nagrania (crycket11_pojedynki4.ogg); trzy pierwsze zostają bez zmian.

Chwile podali autorzy scen w czasie SCENY. `g(x)` przelicza je na czas gry, a w strzale, który po golu gra dłużej (FINAL w StylAtaku.luau), robi to `c = zeg(id, gol)`.
Każdy strzał ma jeden dźwięk, po którym się go poznaje: tasowanie i trzask kart, szkło, ciężkie stuki figur, wiatr z ostrogą i harmonijką, werbel i chichot duszków, dwa różne ryki,
pozytywka i mruczenie olbrzyma, ołówek i pękająca kartka. Dynia: korzenie, KŁAP i ryk olbrzyma. Dzwon: prawdziwe, długie BONG.
`lew` stoi tu drugi raz: stary tor (gra_nowe.py, drugie nagranie) nie ma ryku w szarży na widza; klient bierze nowszy, gdy ma czwarte nagranie.
Dołożenie skilla: funkcja `nazwa(gol) → lista zdarzeń`, wpis w STRZELCY albo BRAMKARZE na dole, potem `gra.py nazwa`.
"""
import gra
from gra import G, K, KL, KR, L, LAP, NG, NO, P, SM, U, Z1, Z2, Z3, g, glos, lapa, lup, noga, okrzyk, plansze, radosc, siatka, zlapana
from gra_nowe import lew as lew_stary
from gra_nowe import nuty, ogien, rozsyp, ryk_lwa
from gra_runda5 import _final, bum, mruczy, pac, rzenie, smig
from kiedy import w

GS, GB = "glos_strzelca_runda7", "glos_bramkarza_runda7"
FINAL = {n: _final(n) for n in ("karty", "lustro", "szachy", "poludnie", "duchy", "smoki", "sen", "final")}


def zeg(n, gol):
    """chwila sceny → czas gry dla tego strzału i wyniku"""
    return gra.zegar(FINAL[n]) if gol else g


# ------------------------------------------------------------------ stwory z jednego nagrania (stwory_piec)
def chichot(t, db, **o):
    """śmiech jokera: osiem krótkich sylab; szybciej i wyżej: małe duszki"""
    return w(t, "stwory_piec", db, **{"od": 0.44, "do": 1.42, "dol": 180, "gora": 0.4, "wejscie": 0.01, "wyjscie": 0.08, "pan": 0.0, **o})


def duszki(t, db, **o):
    """gromadka duszków chichocze naraz"""
    return w(t, "stwory_piec", db, **{"od": 3.75, "do": 5.16, "dol": 200, "gora": 0.8, "wejscie": 0.02, "wyjscie": 0.12, "pan": 0.0, **o})


def hoho(t, db, **o):
    """dudniące „ho, ho, ho” pustej dyni"""
    return w(t, "stwory_piec", db, **{"od": 7.99, "do": 9.26, "dol": 70, "cieplo": 0.4, "gora": 0.5, "wejscie": 0.01, "wyjscie": 0.1, "pan": 0.0, **o})


def ziewa(t, db, **o):
    return w(t, "stwory_piec", db, **{"od": 11.60, "do": 13.18, "dol": 90, "gora": 0.5, "wejscie": 0.05, "wyjscie": 0.25, "pan": 0.0, **o})


def karmazyn(t, db, **o):
    """karmazynowy smok: chrapliwy, jasny ryk"""
    return w(t, "stwory_piec", db, **{"od": 13.70, "do": 15.3, "dol": 110, "cieplo": 0.4, "gora": 0.7, "wejscie": 0.015, "wyjscie": 0.25, "pan": 0.2, **o})


def jadeit(t, db, **o):
    """jadeitowy smok: niski, okrągły ryk z echem jaskini"""
    return w(t, "tusz_ryk_c", db, **{"od": 0.28, "do": 1.75, "tempo": 0.80, "dol": 60, "cieplo": 0.8, "gora": 0.4, "sala": 0.25, "wejscie": 0.02, "wyjscie": 0.35, "pan": -0.2, **o})


# ------------------------------------------------------------------ Joker's Trick: tasowanie i trzask kart
def karta(t, db, **o):
    return w(t, "syn_karta", db, **{"cieplo": 0.3, "gora": 0.3, "wyjscie": 0.04, "pan": 0.0, **o})


def wielka_karta(t, db, **o):
    """karta wielkości domu: trzask, a pod nim karton"""
    pan, nad = o.pop("pan", 0.0), o.pop("nad", False)
    return [karta(t, db, **{"tempo": 0.5, "cieplo": 0.9, "wyjscie": 0.08, "pan": pan, "nad": nad, **o}), w(t, "karton_uderzenie", db - 2, do=0.5, tempo=1.05, cieplo=1.0, gora=0.6, wyjscie=0.2, pan=pan, nad=nad)]


def karty(gol):
    lista = [okrzyk(0.07, 1.806, plik=GS, t=0.18, zwarcie=1.17), w(0.02, "syn_tasuje", 5, od=0.0, do=0.94, tempo=1.35, cieplo=0.3, wejscie=0.003, wyjscie=0.06, pan=-0.2),
             karta(g(0.60), 2, tempo=0.75, cieplo=0.6, pan=-0.1), w(g(0.62), "syn_furkot", -2, od=0.0, do=1.1, slizg=(1.0, 2.2), wejscie=0.02, wyjscie=0.1, pan=0.1)]
    lista += nuty([g(x) for x in (0.85, 1.05, 1.35, 1.55, 1.85)], "br_dzwonek", -4, (1.7, 2.1, 1.9, 2.4, 2.1), 1, do=0.3, wyjscie=0.15, pan=-0.1)  # dzwonki czapki
    lista += rozsyp([g(2.02 + 0.15 * i) for i in range(6)], "syn_karta", -3, 4, (0.9, 1.45), pan=0.1, gora=0.3, cieplo=0.2, wyjscie=0.04)  # „tędy!”: karty lecą na drogę
    lista += [noga()] + wielka_karta(U, 3, nad=True, pan=-0.1) + [w(U + 0.04, "syn_furkot", -2, od=0.0, do=0.9, slizg=(1.6, 2.4), wejscie=0.02, wyjscie=0.2, pan=0.0)]
    czasy, t = [], U + 0.16  # domino z kart: coraz szybciej, aż do obrony
    while t < K - 0.05:
        czasy.append(t)
        t += 0.165 - 0.125 * (t - U) / (K - U)
    lista += rozsyp(czasy, "syn_karta", 0, 4, (0.8, 1.5), pan=0.05, gora=0.3, cieplo=0.4, wyjscie=0.04) + rozsyp(czasy, "karton_pudlo", -7, 4, (1.6, 2.4), do=0.14, cieplo=0.6, gora=0.5, wyjscie=0.05, pan=0.05)
    lista += [w(K - 0.02, "syn_furkot", -1, od=0.1, do=1.1, slizg=(1.0, 2.6), koniec=True, wejscie=0.2, wyjscie=0.02, pan=0.1)]
    lista += wielka_karta(K, 3, pan=0.05) + [w(K, "br_uderzenie", 1, do=0.7, cieplo=1.0, gora=0.8, wyjscie=0.35, pan=0.05), w(K + 0.05, "syn_tasuje", -3, od=0.55, do=0.94, tempo=0.8, wyjscie=0.1, pan=-0.1)]
    lista += [w(g(5.6) + 0.42 * i, "syn_furkot", -12 + i, od=0.0, do=0.8, tempo=1.2 + 0.1 * i, wejscie=0.1, wyjscie=0.2, pan=L) for i in range(4)] + [chichot(g(8.12), -8, do=0.95, tempo=1.25, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in wielka_karta(x, -4 + i, tempo=0.55 + 0.05 * i, pan=L)]
    if gol:
        lista += [w(KR - 0.02, "syn_furkot", 0, od=0.0, do=1.15, slizg=(0.9, 2.8), koniec=True, wejscie=0.1, wyjscie=0.02, pan=0.0)] + wielka_karta(KR, 4, tempo=0.42, pan=0.1) + [w(KR, "sonic_pekniecie", -2, do=0.7, tempo=1.05, cieplo=0.8, wyjscie=0.35, pan=0.1), siatka(),
                  w(G, "lapa_uderzenie", 4, od=0.09, do=1.4, cieplo=1.0, gora=0.8, wyjscie=0.6, pan=0.2), w(G + 0.02, "syn_harfa", -4, od=0.0, tempo=1.7, wyjscie=0.3, pan=-0.2), chichot(g(11.42), 2, sala=0.2, pan=-0.15, nad=True), karta(NG, 4, tempo=0.7, cieplo=0.8, pan=0.1, nad=True), chichot(NG + 0.30, 0, tempo=0.86, sala=0.2, pan=0.2, nad=True)]
        # fontanna kart i lot na jednej z nich
        lista += [w(g(12.16), "syn_tasuje", 2, od=0.0, do=0.94, tempo=1.0, cieplo=0.3, wejscie=0.003, wyjscie=0.1, pan=0.1), w(g(12.16), "syn_furkot", -3, od=0.0, slizg=(0.9, 1.9), wejscie=0.05, wyjscie=0.3, pan=-0.2)]
        lista += rozsyp([g(12.4 + 0.32 * i) for i in range(7)], "syn_dzyn", -7, -2, (1.0, 1.9), pan=0.1)
        return lista + [smig(g(13.85), -1, tempo=1.1, pan=-0.2), w(8.40, "syn_furkot", -4, od=0.1, do=1.0, slizg=(1.4, 2.2), koniec=True, wejscie=0.1, wyjscie=0.15, pan=0.2), w(NG + 0.62, "miau_b", -4, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    lista += [w(SM - 0.03, "syn_furkot", -2, od=0.0, do=1.1, slizg=(0.9, 2.6), koniec=True, wejscie=0.1, wyjscie=0.02, pan=0.0)] + wielka_karta(SM, 0, pan=0.1) + [chichot(g(11.05), 1, do=1.42, slizg=(1.05, 0.55), pan=-0.1, nad=True)]  # smutny joker: śmiech zjeżdża w dół
    lista += rozsyp([g(11.35 + 0.115 * i) for i in range(10)], "syn_karta", -5, -5, (1.2, 0.8), gora=0.3, wyjscie=0.04, pan=0.1) + [w(g(11.3), "syn_furkot", -8, od=0.0, slizg=(1.6, 0.8), wejscie=0.05, wyjscie=0.3, pan=0.1)]
    return lista + [w(g(12.72), "nitka_zacisk_b", -8, od=0.75, do=1.3, slizg=(0.7, 1.3), koniec=True, cieplo=0.6, wejscie=0.05, wyjscie=0.02, pan=0.1)] + wielka_karta(g(12.74), 0, tempo=0.45, pan=0.15) + [
        w(g(12.74), "br_upadek", -3, tempo=0.9, cieplo=1.0, gora=0.5, pan=0.15), w(g(12.95), "syn_furkot", -11, od=0.2, do=0.9, slizg=(1.0, 0.7), wejscie=0.02, wyjscie=0.3, pan=0.1)]


# ------------------------------------------------------------------ Mirror Maze: szkło
GAMA = (0.667, 0.75, 0.84, 1.0, 1.122, 1.335, 1.5, 1.68)  # osiem luster: pentatonika w górę


def rozprysk(t, db, **o):
    return w(t, "wstawka_szklo", db, **{"cieplo": 0.4, "gora": 0.2, "wyjscie": 0.25, "pan": 0.0, **o})


def w_szklo(t, db, ton, **o):
    """piłka wchodzi w taflę: dźwięk szkła puszczony wspak urywa się równo w chwili t"""
    return w(t, "syn_dzyn", db, **{"tempo": ton, "od": 0.0, "do": 0.45, "wspak": True, "koniec": True, "wejscie": 0.05, "wyjscie": 0.006, "pan": 0.0, "nad": True, **o})


def ze_szkla(t, db, ton, **o):
    """…i wypada z następnej: jasny brzęk i świst"""
    pan = o.pop("pan", 0.0)
    return [w(t, "lustro", db, tempo=1.1 * ton, wyjscie=0.3, pan=pan, nad=True, **o), w(t, "syn_dzyn", db - 1, tempo=ton, sala=0.2, pan=pan, nad=True), smig(t + 0.04, db - 5, tempo=1.7 * ton, pan=pan)]


def lustro(gol):
    lista = [okrzyk(3.24, 4.855, plik=GS, t=0.20, zwarcie=1.10)]
    lista += nuty([g(0.24) + 0.036 * i for i in range(8)], "syn_dzyn", -6, GAMA, 4, sala=0.2, pan=-0.05) + [w(0.10, "syn_szklo", -8, od=0.9, do=2.3, tempo=1.1, wejscie=0.15, wyjscie=0.4, pan=0.1)]
    lista += [w(g(1.20), "syn_plim", -1, tempo=1.0, pan=-0.3), w(g(1.56), "syn_plim", -1, tempo=1.26, pan=0.3)]
    lista += nuty([g(2.08) + 0.030 * i for i in range(6)], "syn_dzyn", -8, GAMA[5::-1], -2, pan=0.0) + nuty([g(2.4 + 0.1 * i) for i in range(6)], "syn_dzyn", -8, GAMA[2:], 5, pan=0.1)  # zapadają się i wyrastają przy drodze
    lista += [w(U - 0.02, "krysztal_spiew", -7, od=0.3, do=1.4, slizg=(0.8, 1.5), koniec=True, wejscie=0.3, wyjscie=0.02, pan=0.0, bez_ciszy=True), noga(), rozprysk(U, -1, tempo=1.3, nad=True)]
    lista += [w(U + 0.06, "krysztal_spiew", -3, od=0.4, do=2.2, tempo=1.1, wejscie=0.08, wyjscie=0.15, pan=0.0), smig(g(3.30), -2, tempo=1.4, pan=-0.2)]
    for i, (a, b) in enumerate(((3.65, 3.73), (4.19, 4.27), (4.64, 4.72))):
        lista += [w_szklo(g(a), 0 + i, (1.0, 1.26, 1.5)[i], pan=-0.45 * (-1) ** i)] + ze_szkla(g(b), 1 + i, (1.0, 1.26, 1.5)[i], pan=0.45 * (-1) ** i)
    lista += [rozprysk(K, 3, tempo=0.8, cieplo=0.7), w(K, "br_uderzenie", 1, do=0.7, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.35, pan=0.05), w(K, "sonic_pekniecie", -5, do=0.6, tempo=1.2, cieplo=0.8, wyjscie=0.3, pan=0.05)]
    lista += nuty([g(5.25), g(5.55)], "syn_dzyn", -7, (1.5, 2.0), 1, sala=0.3, pan=0.2) + [w(g(5.5), "syn_szklo", -12, od=0.6, do=2.8, tempo=1.0, wejscie=0.2, wyjscie=0.3, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (rozprysk(x, -4 + i, do=0.4, tempo=1.25 - 0.1 * i, wyjscie=0.15, pan=L), lapa(x, -9 + i, pan=L), w(x + 0.02, "syn_dzyn", -9 + i, tempo=(1.0, 1.26, 1.5)[i], sala=0.2, pan=L))]
    if gol:
        lista += [rozprysk(KR, 1, tempo=0.75, cieplo=0.7, pan=0.1), w(KR, "sonic_pekniecie", -1, do=0.8, tempo=0.95, cieplo=0.8, wyjscie=0.4, pan=0.1), siatka(), w(G, "lapa_uderzenie", 3, od=0.09, do=1.4, cieplo=1.0, gora=0.8, wyjscie=0.6, pan=0.1)]
        # lustra pękają od środka na boki
        lista += [rozprysk(G + 0.02 + 0.036 * i, 4 - 0.3 * i, tempo=1.05 - 0.05 * i, pan=(0.0, -0.3, 0.3, -0.55, 0.55, -0.8, 0.8)[i], nad=True) for i in range(7)] + [w(G + 0.10, "sonic_odlamki", -5, tempo=0.95, pan=0.0)]
        lista += rozsyp([g(11.85) + 0.075 * i for i in range(11)], "syn_dzyn", -9, -7, (2.0, 1.1), pan=0.0) + [w(g(13.36) - 0.02, "syn_dzyn", -5, tempo=0.75, sala=0.3, pan=0.15), w(g(13.36), "syn_plim", -7, tempo=1.0, pan=0.15)]
        return lista + [radosc(), w_szklo(g(14.10), -3, 1.26, do=0.3, pan=0.2)] + ze_szkla(g(14.26), -2, 1.5, pan=-0.2) + [w(g(14.68), "odbicie", -3, cieplo=0.8, gora=0.6, pan=-0.1)]
    lista += [rozprysk(SM, 1, tempo=0.95, cieplo=0.6, pan=0.1), rozprysk(SM + 0.07, -4, tempo=1.4, pan=-0.3), rozprysk(SM + 0.15, -5, tempo=1.6, pan=0.35), w(g(11.35), "nitka_zacisk_b", -12, od=0.75, do=1.3, tempo=1.9, gora=1.0, wyjscie=0.1, pan=0.1)]
    lista += [w(g(11.42), "sonic_odlamki", 0, tempo=1.0, gora=0.3, pan=0.0), w(g(11.50), "syn_iskry", -4, do=1.4, tempo=1.2, wyjscie=0.5, pan=0.2), rozprysk(g(11.57), -6, tempo=1.5, pan=-0.35), w(g(12.0), "syn_iskry", -12, do=1.2, tempo=0.9, wyjscie=0.5, pan=-0.2)]
    return lista + [z for i, x in enumerate((12.72, 12.88, 13.08)) for z in (w(g(x), "karton_uderzenie", -4 + i, do=0.4, tempo=1.35 - 0.12 * i, cieplo=0.9, gora=0.6, wyjscie=0.15, pan=(-0.3, 0.0, 0.3)[i]), rozprysk(g(x) + 0.01, -10 + i, do=0.3, tempo=1.4 - 0.1 * i, pan=(-0.3, 0.0, 0.3)[i]))]


# ------------------------------------------------------------------ Royal Checkmate: ciężkie stuki figur
def figura(t, db, ton=1.0, **o):
    """kamienna figura staje na polu: „tok” o słyszalnej wysokości, a w nim prawdziwy kamień"""
    pan, nad = o.pop("pan", 0.0), o.pop("nad", False)
    return [w(t, "syn_figura", db, od=0.0, tempo=ton, cieplo=0.5, gora=0.3, wejscie=0.001, wyjscie=0.1, pan=pan, nad=nad, **o), w(t, "skala_klap", db - 2, do=0.3, tempo=1.25 * ton, cieplo=0.9, gora=0.6, wyjscie=0.12, pan=pan, nad=nad)]


def kafle(t, db, **o):
    return w(t, "syn_kafle", db, **{"od": 0.0, "cieplo": 0.2, "gora": 0.2, "wejscie": 0.01, "wyjscie": 0.15, "pan": 0.0, **o})


def szachy(gol):
    c = zeg("szachy", gol)
    lista = [okrzyk(6.81, 8.42, plik=GS, t=0.20, zwarcie=1.09), w(0.03, "skala_tarcie", -12, do=0.7, tempo=1.5, cieplo=0.8, wejscie=0.1, wyjscie=0.15, pan=-0.2), w(g(0.70), "br_uderzenie", 0, do=0.5, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.25, pan=-0.2), kafle(g(0.70), -1, tempo=1.9, pan=0.1)]
    lista += [z for i, x in enumerate((1.02, 1.10, 1.19, 1.27, 1.36, 1.45)) for z in figura(g(x) + 0.012 * i, -4 + 0.6 * i, 0.85 * 1.13 ** i, pan=0.4 * (-1) ** i)]  # figury wyrastają: sześć stuków coraz wyżej
    lista += figura(g(2.46), 3, 0.68, pan=0.05) + [kafle(g(2.50), -8, od=0.35, do=1.0, tempo=1.7, pan=0.1), w(g(2.46), "br_dzwonek", -7, tempo=0.55, wyjscie=0.4, pan=0.05)]
    lista += [noga()] + figura(U, 1, 1.0, nad=True, pan=-0.1) + [rzenie(g(3.30), 0, tempo=1.08, sala=0.15, pan=0.05, nad=True), w(g(3.34), "syn_bonk", -7, tempo=1.1, pan=0.0), smig(g(3.55), -4, tempo=1.0, pan=0.05)]
    # koń skacze literą L: trzy lądowania (tyle wychodzi przy strzale z 24–62 studów), ostatnie w obronę
    for i, x in enumerate((3.947, 4.473)):
        lista += figura(g(x), 4 + i, 0.74 - 0.06 * i, pan=0.25 * (-1) ** i, nad=True) + [w(g(x), "br_uderzenie", 0 + i, do=0.5, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=0.25 * (-1) ** i), kafle(g(x) + 0.02, -6, od=0.3, do=0.9, tempo=1.8, pan=-0.2 * (-1) ** i), smig(g(x) + 0.30, -5 + i, tempo=1.1 + 0.2 * i, pan=0.1)]
    lista += figura(K, 5, 0.58, pan=0.05) + [w(K, "br_uderzenie", 3, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.45, pan=0.05), kafle(K + 0.06, -5, od=0.3, tempo=1.3, pan=-0.1), rzenie(K + 0.30, -6, do=0.8, tempo=1.0, pan=L)]
    lista += [w(g(x), "skala_tarcie", -11, od=0.4, do=1.0, tempo=1.0 + 0.1 * i, cieplo=0.8, gora=0.5, wejscie=0.05, wyjscie=0.15, pan=L) for i, x in enumerate((5.9, 7.2, 8.4))] + [z for i, x in enumerate((Z1, Z2, Z3)) for z in figura(x, -2 + i, (0.95, 0.85, 0.75)[i], pan=L)]
    if gol:
        lista += figura(KR, 3, 0.8, pan=0.1) + [w(KR, "sonic_pekniecie", -1, do=0.8, tempo=0.9, cieplo=0.9, wyjscie=0.35, pan=0.1), w(G - 0.02, "syn_orbita", 1, od=0.05, do=0.5, slizg=(1.6, 0.55), koniec=True, cieplo=0.3, gora=0.3, wejscie=0.15, wyjscie=0.02, pan=0.1)]  # królowa spada: świst z góry w dół
        lista += bum(G, 5, tempo=1.05, pan=0.1) + figura(G, 6, 0.45, pan=0.1, nad=True) + [siatka(), w(G, "syn_gong", 0, od=0.0, tempo=1.0, sala=0.2, wyjscie=1.0, pan=0.0), kafle(G + 0.10, 0, tempo=1.0, pan=-0.2)]
        lista += [w(c(11.95), "syn_harfa", -5, od=0.0, tempo=0.9, sala=0.2, wyjscie=0.5, pan=0.2), kafle(c(12.15), -1, tempo=0.85, pan=0.1), kafle(c(12.45), -5, tempo=1.2, pan=-0.3), rzenie(c(12.55), -3, tempo=1.15, sala=0.2, pan=-0.2), radosc()]
        lista += [z for i, x in enumerate((12.75, 12.98, 13.18)) for z in figura(c(x), -7 - i, 1.1 + 0.15 * i, pan=0.3 * (-1) ** i)]
        return lista + [w(c(13.75), "skala_tarcie", -6, do=0.8, slizg=(1.1, 1.7), cieplo=0.8, gora=0.5, wejscie=0.05, wyjscie=0.2, pan=0.0), kafle(c(13.75), -8, tempo=1.6, pan=0.1), w(c(13.95), "syn_iskry", -6, do=1.3, wyjscie=0.5, pan=0.1)]
    lista += figura(SM, 2, 0.8, pan=0.1) + [rzenie(SM + 0.05, 3, slizg=(1.2, 0.8), pan=0.0, nad=True), kafle(SM + 0.08, -5, od=0.3, tempo=1.5, pan=0.1), smig(g(11.75), -7, tempo=0.9, pan=0.0)]
    lista += figura(g(12.14), 4, 0.62, pan=0.1, nad=True) + [w(g(12.14), "br_upadek", 0, tempo=0.8, cieplo=1.0, gora=0.5, pan=0.1), kafle(g(12.18), -4, od=0.25, tempo=1.4, pan=-0.1)]
    czasy, t, d = [], g(12.14) + 0.13, 0.115  # toczy się: stuki coraz gęściej i ciszej
    while t < g(13.4):
        czasy.append(t)
        t += d
        d = max(0.05, d * 0.86)
    return lista + [z for i, t in enumerate(czasy) for z in figura(t, -5 - 0.9 * i, 0.9 + 0.05 * i, pan=0.1 + 0.03 * i)] + [w(g(12.80), "skala_tarcie", -9, do=0.7, slizg=(1.0, 1.6), cieplo=0.8, wejscie=0.05, wyjscie=0.2, pan=0.0), kafle(g(13.45), -11, tempo=1.8, pan=0.0)]


# ------------------------------------------------------------------ High Noon: wiatr, ostroga, harmonijka i ryk ognia
def wiatr(t, db, **o):
    return w(t, "lod_wiatr", db, **{"od": 0.3, "do": 1.9, "tempo": 0.75, "dol": 120, "gora": 0.4, "wejscie": 0.25, "wyjscie": 0.4, "pan": 0.0, **o})


def krzaki(t, db, **o):
    """kula z krzaków podskakuje: suchy szelest"""
    return w(t, "tusz_strzepniecie", db, **{"tempo": 1.3, "dol": 400, "gora": 0.8, "wyjscie": 0.1, "pan": 0.0, **o})


def poludnie(gol):
    c = zeg("poludnie", gol)
    lista = [okrzyk(10.39, 11.41, plik=GS, t=0.66), wiatr(0.10, -7, do=1.7, tempo=0.95, wejscie=0.08, pan=0.2), w(0.03, "syn_harmonijka", 0, od=0.02, do=0.60, wejscie=0.01, wyjscie=0.14, pan=-0.25), w(g(0.50), "syn_ostroga", 1, od=0.0, tempo=1.0, cieplo=0.6, pan=-0.1, nad=True)]
    lista += [w(g(0.75), "karton_pudlo", -10, do=0.3, tempo=1.3, cieplo=0.7, wyjscie=0.1, pan=0.35), w(g(1.05), "karton_pudlo", -9, do=0.3, tempo=1.1, cieplo=0.7, wyjscie=0.1, pan=-0.35), w(g(1.66), "syn_bong", -5, od=0.0, do=1.6, tempo=1.25, sala=0.3, wyjscie=0.6, pan=0.3),  # w miasteczku bije południe
              krzaki(g(1.3), -12, pan=0.3), krzaki(g(2.0), -13, tempo=1.5, pan=0.1), w(g(2.62), "syn_ostroga", -8, od=0.03, do=0.5, tempo=1.1, gora=0.5, pan=-0.1)]
    lista += [noga(6), w(U, "grom_piorun", 2, do=0.35, tempo=1.15, cieplo=1.0, gora=0.6, wyjscie=0.2, pan=-0.1, nad=True), ogien(U, 4, tempo=0.9, gora=1.2, pan=-0.1, nad=True)]  # huk jak wystrzał w ciszy
    lista += [w(U + 0.10, "lapa_kometa", 4, tempo=0.85, cieplo=0.7, gora=0.6, pan=0.0), w(g(4.05), "lapa_kometa", 5, tempo=1.0, cieplo=0.7, gora=0.7, wejscie=0.1, pan=0.05),
              w(K - 0.02, "lapa_kometa", 1, slizg=(0.8, 2.0), koniec=True, cieplo=0.6, gora=0.6, wejscie=0.2, wyjscie=0.02, pan=0.1)]
    lista += [ogien(K, 4, tempo=0.8, pan=0.05), w(K, "lapa_uderzenie", 1, od=0.09, do=0.9, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), wiatr(g(5.6), -13, tempo=0.8, pan=L), w(g(5.8), "lapa_ogniki", -10, od=0.3, do=2.0, gora=2.0, cieplo=0.5, dol=70, wejscie=0.2, wyjscie=0.3, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (ogien(x, -4 + i, do=0.5, tempo=1.0, wyjscie=0.2, pan=L), w(x - 0.02, "lapa_kometa", -8 + i, od=0.1, do=0.6, tempo=1.2, cieplo=0.7, gora=0.6, wyjscie=0.15, pan=L))]
    if gol:
        lista += [w(KR - 0.01, "lapa_kometa", -1, slizg=(0.8, 2.0), koniec=True, cieplo=0.6, gora=0.6, wejscie=0.2, wyjscie=0.02, pan=0.0), ogien(KR, 2, tempo=0.9, pan=0.1), w(KR, "sonic_pekniecie", -1, do=0.6, tempo=0.9, cieplo=0.9, wyjscie=0.3, pan=0.1)]
        lista += bum(G, 6, tempo=0.95, pan=0.15) + [ogien(G, 5, tempo=0.65, gora=1.2, wyjscie=0.6, pan=0.1, nad=True), siatka(-1)]
        # kapelusz wiruje w powietrzu i siada na głowie; dopiero potem harmonijka gra cały motyw
        lista += [w(g(11.50), "syn_furkot", 1, od=0.0, tempo=0.9, gora=0.4, wejscie=0.05, wyjscie=0.15, pan=0.15, nad=True), w(c(12.24), "syn_furkot", 0, od=0.5, do=1.15, slizg=(1.0, 0.7), gora=0.4, wejscie=0.08, wyjscie=0.03, pan=-0.05, nad=True)]
        lista += [w(c(12.66), "karton_pudlo", 2, do=0.35, tempo=1.05, cieplo=0.8, gora=0.5, wyjscie=0.12, pan=-0.15, nad=True), w(c(12.66) + 0.02, "syn_ostroga", -3, od=0.03, do=0.6, tempo=1.0, gora=0.4, pan=-0.15), wiatr(c(11.9), -9, do=2.3, tempo=0.8, pan=0.2)]
        return lista + [w(c(12.78), "syn_harmonijka", 1, od=0.55, do=2.55, sala=0.3, wejscie=0.02, wyjscie=0.5, pan=-0.1, nad=True), w(c(12.78), "syn_bong", -9, od=0.0, do=2.0, tempo=1.25, sala=0.3, wyjscie=0.9, pan=0.3), wiatr(c(13.60), -8, od=0.6, do=1.6, tempo=1.0, wejscie=0.15, pan=-0.1)]
    lista += [ogien(SM, 0, do=0.6, slizg=(1.1, 0.55), pan=0.1), w(g(11.08), "fala_gasi", 1, cieplo=0.5, gora=0.8, wyjscie=0.5, pan=0.05), wiatr(g(11.40), -7, do=2.3, tempo=0.85, wejscie=0.1, pan=0.1)]  # kometa syczy i gaśnie
    lista += rozsyp([g(x) for x in (11.62, 11.95, 12.25, 12.60, 13.00, 13.40, 13.75)], "tusz_strzepniecie", -5, -5, (1.1, 1.5), dol=400, gora=0.8, wyjscie=0.1, pan=0.0)
    return lista + [w(g(11.75), "syn_harmonijka", 0, od=0.58, do=1.75, slizg=(1.0, 0.86), sala=0.3, wejscie=0.02, wyjscie=0.35, pan=-0.2, nad=True), w(g(12.02), "nitka_zacisk_b", -11, od=0.75, do=1.3, tempo=1.5, gora=0.8, wejscie=0.02, wyjscie=0.1, pan=-0.15),
                    w(g(12.60), "karton_pudlo", -3, do=0.3, tempo=1.2, cieplo=0.8, wyjscie=0.1, pan=-0.15), w(g(13.6), "syn_ostroga", -7, od=0.0, do=0.6, tempo=1.0, cieplo=0.5, pan=-0.2)]


# ------------------------------------------------------------------ Phantom Parade: werbel marszowy i chichot duszków
HOP = [3.52 + 1.48 * (i / 6) ** (1 / 1.3) for i in range(7)]  # podskoki parady (Parada.luau, T.krok): coraz gęściej, szósty w obronę


def werbel(t, db, **o):
    return w(t, "syn_beben", db, **{"od": 0.0, "cieplo": 0.4, "gora": 0.2, "wejscie": 0.001, "wyjscie": 0.08, "pan": 0.0, **o})


def marsz(t, db, ton=1.0, **o):
    """krok parady: wielki bęben z werblem"""
    pan = o.pop("pan", 0.0)
    return [w(t, "syn_kociol", db - 1, od=0.0, do=0.6, tempo=0.85 * ton, cieplo=0.7, gora=0.2, wyjscie=0.25, pan=pan, **o), werbel(t, db, tempo=ton, pan=pan, **o)]


def pyk(t, db, ton=1.0, **o):
    """papierowy lampion zapala się: miękkie „pyk” z nutą"""
    pan = o.pop("pan", 0.0)
    return [w(t, "pop", db, tempo=1.1 * ton, cieplo=0.4, wyjscie=0.08, pan=pan, **o), w(t, "syn_plim", db - 5, tempo=0.6 * ton, do=0.5, wyjscie=0.2, pan=pan, **o)]


def duchy(gol):
    c = zeg("duchy", gol)
    lista = [okrzyk(13.137, 14.47, plik=GS, t=0.30), w(0.06, "karton_pudlo", -6, do=0.3, tempo=1.2, cieplo=0.8, wyjscie=0.1, pan=-0.4), w(g(0.45), "karton_pudlo", -5, do=0.3, tempo=1.1, cieplo=0.8, wyjscie=0.1, pan=0.4), duszki(0.03, -5, tempo=1.5, pan=0.2)]
    lista += [z for i in range(10) for z in pyk(g(0.46 + 0.071 * i), -6 + 0.3 * i, 1.0 * 1.09 ** i, pan=-0.45 + 0.1 * i)]
    lista += [w(g(0.62 + 0.21 * i), "pop", -8, tempo=(1.3, 1.6, 1.2, 1.8, 1.4, 1.9)[i], wyjscie=0.08, pan=0.5 * (-1) ** i) for i in range(6)] + [chichot(g(1.0), -7, od=0.44, do=1.0, tempo=1.75, pan=0.35), chichot(g(1.7), -7, od=0.60, do=1.35, tempo=1.55, pan=-0.35)]
    lista += [w(g(2.10), "syn_gong", -5, od=0.0, do=1.6, tempo=1.1, wyjscie=0.6, pan=0.1), w(g(2.3), "br_dzwonek", -10, tempo=1.3, wyjscie=0.3, pan=0.1)]
    lista += [werbel(U - 0.42 + 0.047 * i, -14 + 1.1 * i, tempo=1.1, pan=0.1) for i in range(7)]  # tremolo przed kopnięciem
    lista += [noga()] + marsz(U, 1, 0.95, nad=True) + [w(g(3.46), "karton_pudlo", -2, do=0.35, tempo=0.9, stlum=1800, cieplo=0.8, wyjscie=0.12, pan=0.0), w(g(3.46), "syn_plim", -6, tempo=0.75, pan=0.0), smig(g(3.30), -4, tempo=1.2, pan=-0.1)]
    for i in range(1, 6):  # „tam-tara-tam”: między podskokami dwa krótkie uderzenia werbla
        a, b = HOP[i - 1], HOP[i]
        lista += marsz(g(b), 1 + 0.6 * i, 0.92 + 0.04 * i, pan=0.12 * (-1) ** i, nad=True) + [werbel(g(a + q * (b - a)), -5 + 0.7 * i, tempo=1.12 + 0.03 * i, pan=-0.12 * (-1) ** i) for q in (0.5, 0.75)]
    lista += [duszki(g(3.75), -1, tempo=1.35, pan=-0.25, nad=True), chichot(g(4.42), 0, do=1.2, tempo=1.6, pan=0.3), w(K - 0.02, "szept_cieni", -8, od=0.8, do=1.7, slizg=(1.0, 1.7), koniec=True, wejscie=0.2, wyjscie=0.02, pan=0.1)]
    lista += marsz(K, 3, 0.85, pan=0.05) + [w(K, "syn_gong", 0, od=0.0, do=2.0, tempo=0.85, wyjscie=0.8, pan=0.05), w(K, "br_uderzenie", 0, do=0.7, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.35, pan=0.05)]
    lista += [z for i in range(1, 9) for z in (marsz(g(5.0 + i / 1.6), -8 + 0.3 * i, 0.95 if i % 2 else 1.08, pan=L))]  # siłowanie: „hej-ho”
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in marsz(x, -2 + i, 0.85, pan=L) + [duszki(x + 0.03, -7 + i, od=3.75, do=4.35, tempo=1.45, pan=L)]]
    if gol:
        lyk = c(11.54)
        lista += marsz(KR, 2, 0.8, pan=0.1) + [w(KR, "sonic_pekniecie", -3, do=0.6, cieplo=0.8, wyjscie=0.3, pan=0.1), siatka(0), w(G, "br_uderzenie", 1, do=0.4, cieplo=1.0, gora=0.8, wyjscie=0.15, pan=0.2),
                                               w(lyk - 0.05, "syn_dziura", 1, od=0.3, do=1.1, slizg=(0.7, 2.6), koniec=True, cieplo=0.8, gora=0.8, wejscie=0.2, wyjscie=0.02, pan=0.1)]  # olbrzym wstaje zza bramki
        lista += bum(lyk, 5, tempo=1.0, pan=0.1) + [w(lyk, "paszcza_bek", 6, od=0.12, do=0.55, tempo=0.7, cieplo=0.9, gora=0.6, wyjscie=0.1, pan=0.1, nad=True), w(lyk, "macka_plask", 3, tempo=0.8, cieplo=0.8, gora=0.5, wyjscie=0.4, pan=0.1, nad=True), w(lyk + 0.14, "syn_gong", 1, od=0.0, tempo=0.75, sala=0.2, wyjscie=1.2, pan=0.0, nad=True)]
        # rozjaśnia się od środka, a duszki wiwatują; parada bębni dalej
        lista += [w(lyk + 0.16, "syn_harfa", -2, od=0.0, tempo=0.9, sala=0.2, wyjscie=0.5, pan=-0.2, nad=True), duszki(c(11.95), 2, tempo=1.25, pan=-0.3), chichot(c(12.20), 1, tempo=1.55, pan=0.35), duszki(c(12.75), 0, tempo=1.45, pan=0.25), chichot(c(13.15), -1, tempo=1.75, pan=-0.35), radosc()]
        lista += [z for i, x in enumerate((12.05, 12.35, 12.65, 12.95, 13.25, 13.65)) for z in marsz(c(x), -3 - 0.5 * i, (0.95, 1.08)[i % 2], pan=0.1)] + [werbel(c(x) + q, -9, tempo=1.15, pan=-0.1) for x in (12.05, 12.65, 13.25) for q in (0.10, 0.20)]
        return lista + [w(c(14.05), "syn_bzum", 0, slizg=(1.6, 0.6), wspak=True, cieplo=0.4, wejscie=0.03, wyjscie=0.1, pan=0.1), w(c(14.75), "pop", -3, tempo=0.7, cieplo=0.6, pan=0.1), duszki(c(14.45), -8, do=4.6, tempo=1.7, pan=0.3)]
    lista += marsz(SM, 0, 0.85, pan=0.1) + [duszki(SM + 0.04, 1, slizg=(1.7, 0.9), pan=0.0, nad=True)] + [z for i in range(10) for z in pyk(g(11.2 + 0.075 * i), -8 - 0.3 * i, 1.7 / 1.09 ** i, pan=0.45 - 0.1 * i)]  # lampiony gasną po kolei
    lista += lup(g(11.52), 1, tempo=1.05, pan=0.1) + [w(g(11.52), "syn_gong", -3, od=0.0, do=1.5, slizg=(1.1, 0.8), wyjscie=0.7, pan=0.1), w(g(11.60), "br_dzwonek", -9, tempo=0.9, wyjscie=0.3, pan=0.2)]
    return lista + [chichot(g(12.35), -8, od=0.44, do=0.80, tempo=1.8, pan=-0.35), chichot(g(12.80), -8, od=0.60, do=0.95, tempo=1.6, pan=0.35), duszki(g(13.15), -8, do=4.6, tempo=1.6, pan=-0.1), w(g(13.62), "pop", -4, tempo=0.9, pan=0.1), w(g(13.62), "syn_plim", -9, tempo=0.6, sala=0.2, pan=0.1),
                    werbel(g(12.25), -11, tempo=0.9), werbel(g(12.70), -13, tempo=0.85)]


# ------------------------------------------------------------------ Twin Dragons: dwa różne ryki
def smoki(gol):
    c = zeg("smoki", gol)
    lista = [okrzyk(15.888, 17.35, plik=GS, t=0.23), w(0.05, "syn_bzum", -7, tempo=1.2, cieplo=0.4, pan=-0.4), w(0.14, "syn_bzum", -7, tempo=1.5, cieplo=0.4, pan=0.4)]
    lista += [z for x, p, m in ((0.67, -0.35, 0.95), (0.77, 0.35, 1.1)) for z in (w(g(x), "br_uderzenie", 0, do=0.6, tempo=m, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=p), w(g(x), "skala_rozpad", -4, do=0.8, tempo=1.2 * m, cieplo=0.8, gora=0.6, wyjscie=0.4, pan=p))]
    lista += [jadeit(g(1.55), -2, do=1.1, tempo=0.85, sala=0, wyjscie=0.2, pan=-0.35), karmazyn(g(2.12), -2, do=14.75, tempo=1.15, wyjscie=0.15, pan=0.35)]
    lista += [noga(), w(U, "br_uderzenie", 2, do=0.7, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=-0.1, nad=True), smig(U + 0.16, 0, tempo=0.9, pan=-0.3), smig(U + 0.30, 0, tempo=1.1, pan=0.3)]
    # podwójna spirala: świsty zamieniają się stronami, coraz szybciej
    for i, x in enumerate((3.72, 4.02, 4.29, 4.53, 4.74, 4.92)):
        lista += [w(g(x) + 0.06, "tusz_lot", -3 + 0.7 * i, od=0.2, do=0.75, tempo=1.0 + 0.08 * i, cieplo=0.5, gora=0.4, koniec=True, wejscie=0.05, wyjscie=0.08, pan=0.55 * (-1) ** i), smig(g(x), -4 + 0.7 * i, tempo=1.1 + 0.12 * i, pan=-0.55 * (-1) ** i)]
    lista += [jadeit(g(3.95), 0, do=1.15, tempo=0.95, sala=0, wyjscie=0.2, pan=-0.35), karmazyn(g(4.38), 1, do=14.6, tempo=1.2, wyjscie=0.1, pan=0.35)]
    lista += [w(K, "br_uderzenie", 4, do=1.0, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.45, pan=0.05), ogien(K, 0, tempo=0.9, pan=0.1), w(K, "lapa_uderzenie", 0, od=0.09, do=0.8, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.0)]
    lista += [w(g(5.6), "tusz_lot", -10, tempo=0.8, cieplo=0.5, wejscie=0.1, pan=L), jadeit(Z1, -4, do=0.85, tempo=1.0, sala=0, wyjscie=0.15, pan=-0.45), karmazyn(Z2, -3, do=14.35, tempo=1.25, wyjscie=0.12, pan=-0.15), jadeit(Z3, -3, do=0.85, tempo=1.05, sala=0, wyjscie=0.15, pan=-0.45), karmazyn(Z3 + 0.03, -4, do=14.3, tempo=1.3, wyjscie=0.12, pan=-0.1)]
    lista += [lapa(x, -7 + i, pan=L) for i, x in enumerate((Z1, Z2, Z3))]
    if gol:
        lista += [w(KR - 0.02, "tusz_lot", -1, od=0.1, do=1.2, slizg=(0.8, 1.9), koniec=True, cieplo=0.5, wejscie=0.2, wyjscie=0.02, pan=0.0), w(KR, "br_uderzenie", 2, do=0.7, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=0.1), ogien(KR, 1, do=0.7, pan=0.1), smig(c(11.24), 0, tempo=1.2, pan=-0.3), smig(c(11.26), 0, tempo=1.0, pan=0.3)]
        lista += bum(G + 0.02, 6, tempo=0.95, pan=0.15) + [siatka(-1), w(G + 0.02, "skala_rozpad", 2, do=1.8, tempo=0.9, cieplo=0.9, gora=0.6, wyjscie=0.7, pan=0.1), ogien(G + 0.06, 3, tempo=0.7, gora=1.2, wyjscie=0.5, pan=0.1, nad=True)]
        lista += [jadeit(NG + 0.12, 4, tempo=0.80, sala=0.3, pan=-0.35, nad=True), karmazyn(NG + 0.50, 4, do=15.6, tempo=1.0, sala=0.2, pan=0.35, nad=True)]
        # oba zieją w bramkę: długi szum ognia
        lista += [w(c(12.42), "lawa", 3, od=0.2, do=2.4, tempo=1.25, cieplo=0.8, gora=1.0, wejscie=0.1, wyjscie=0.4, pan=0.15), w(c(12.42), "lapa_kometa", 1, tempo=0.8, cieplo=0.6, gora=0.6, wejscie=0.1, wyjscie=0.4, pan=-0.2), w(c(13.05), "lapa_kometa", 1, tempo=0.95, cieplo=0.6, gora=0.6, wejscie=0.1, wyjscie=0.4, pan=0.3)]
        return lista + [w(c(12.6), "miau_b", -3, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True), smig(c(14.10), -3, tempo=0.9, pan=-0.4), smig(c(14.30), -3, tempo=1.1, pan=0.4), w(c(14.45), "syn_iskry", -7, do=1.2, wyjscie=0.4, pan=0.0)]
    lista += [w(SM, "br_uderzenie", 0, do=0.6, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.25, pan=0.1), smig(g(11.12), -5, tempo=1.3, pan=0.0), w(g(11.17), "syn_bonk", 1, do=0.10, tempo=1.1, wyjscie=0.05, pan=0.0, nad=True), w(g(11.17), "karton_pudlo", -4, do=0.08, tempo=1.0, cieplo=0.9, wyjscie=0.04, pan=0.0, nad=True), w(g(11.32), "ptaszki", -4, od=0.3, do=1.0, wejscie=0.03, wyjscie=0.2, pan=0.0)]
    lista += [jadeit(g(11.28), -4, do=1.0, slizg=(1.1, 0.6), tempo=1.0, sala=0, pan=-0.3), w(g(11.72), "syn_fwump", 1, od=0.0, tempo=1.3, cieplo=0.4, gora=0.6, pan=-0.2), w(g(11.74), "pop", -1, tempo=0.8, cieplo=0.5, pan=0.2)]  # puf!
    lista += [karmazyn(g(x), -4 - i, do=14.15, tempo=2.3 + 0.2 * i, dol=350, wyjscie=0.08, pan=0.35) for i, x in enumerate((12.15, 13.05))] + [jadeit(g(x), -4 - i, do=0.85, tempo=2.4 + 0.2 * i, dol=300, cieplo=0, sala=0, wyjscie=0.1, pan=-0.35) for i, x in enumerate((12.55, 13.35))]  # dwa małe smoczki ryczą cieniutko
    return lista + [w(g(13.62), "pop", -5, tempo=1.1, pan=-0.3), w(g(13.90), "pop", -5, tempo=1.35, pan=0.3), w(g(13.95), "syn_iskry", -11, do=0.8, wyjscie=0.3, pan=0.0)]


# ------------------------------------------------------------------ Infinite Dream (SECRET): pozytywka i mruczenie olbrzyma
SENNY = (1.0, 0.7937, 0.8909, 0.5946, 0.6674, 0.7937, 0.5297)  # własny motyw pozytywki: E C D G A C F


def pozytywka(czasy, db, spadek=0.0, ton=1.0, tony=SENNY, **o):
    return nuty(czasy, "syn_pozyt", db, [ton * m for m in tony], spadek, **{"od": 0.0, "wejscie": 0.001, "wyjscie": 0.3, **o})


def sen(gol):
    c = zeg("sen", gol)
    lista = [okrzyk(19.05, 20.765, plik=GS, t=0.20, zwarcie=1.16), mruczy(0.12, -7, tempo=0.66, pan=0.1), w(0.02, "syn_szklo", -13, od=0.8, do=2.4, tempo=0.75, sala=0.3, wejscie=0.1, wyjscie=0.5, pan=0.0)]
    lista += pozytywka([0.04, 0.17, 0.30, 0.52, 0.72, 0.92, 1.18], -3, -2, sala=0.3, pan=-0.1) + [w(g(0.62), "miau_b", -11, od=0.55, do=1.35, slizg=(0.75, 0.55), dol=200, wejscie=0.04, wyjscie=0.15, pan=-0.2)]
    lista += rozsyp([g(1.95 + 0.09 * i) for i in range(8)], "karton_pudlo", -13, 5, (1.3, 2.0), do=0.12, cieplo=0.5, wyjscie=0.04, pan=0.0) + [w(g(2.80), "czas_zatrzask", -5, tempo=0.9, cieplo=0.6, pan=0.0)]  # murawa zwija się deska po desce i zatrzaskuje
    lista += [noga(1)] + pac(U, 3, 1.2) + pozytywka([U + 0.16 + 0.135 * i for i in range(8)], -2, 0, tony=(0.5946, 0.7937, 0.8909, 1.0, 1.189, 1.335, 1.587, 1.782), sala=0.3, pan=0.0, nad=True)
    lista += [smig(g(3.42), -4, tempo=0.8, pan=-0.2)] + rozsyp([g(3.46 + 0.052 * i) for i in range(9)], "karton_pudlo", -9, 2, (1.9, 1.2), do=0.14, cieplo=0.5, wyjscie=0.05, pan=0.0)
    lista += [w(g(3.60), "ptaszki", -7, od=0.3, do=1.0, wejscie=0.03, wyjscie=0.2, pan=0.4), w(g(3.90), "fala_otrzasa_b", -8, do=0.5, tempo=1.2, gora=0.6, wejscie=0.03, wyjscie=0.15, pan=-0.4), w(g(4.20), "br_dzwonek", -7, tempo=1.2, wyjscie=0.3, pan=0.3)]  # krainy przelatują po bokach
    lista += [w(g(4.58), "syn_orbita", -1, od=0.0, do=0.5, tempo=0.8, stlum=2500, cieplo=0.5, koniec=True, wejscie=0.2, wyjscie=0.02, pan=0.0), w(g(4.62), "syn_chor_jasny", -2, od=0.05, do=1.0, tempo=0.6, sala=0.3, wejscie=0.15, wyjscie=0.3, pan=0.1), mruczy(g(4.45), 1, od=1.75, do=2.6, tempo=0.55, wejscie=0.05, wyjscie=0.1, pan=0.1)]
    lista += pac(K, 6, 0.85) + [mruczy(g(5.4), -2, tempo=0.62, pan=L), mruczy(g(7.7), -3, tempo=0.66, pan=L)] + pozytywka([g(x) for x in (5.6, 6.3, 6.9, 8.3, 9.3)], -9, 2, tony=SENNY[:5], sala=0.3, pan=L)
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in pac(x, -2 + i, (0.95, 1.06, 1.2)[i], pan=L, do=0.5)] + [w(g(x), "syn_plim", -8, slizg=(1.0, 0.7), do=0.5, wyjscie=0.2, pan=-0.1) for x in (7.02, 9.62)]  # oko mruga
    if gol:
        lista += pac(KR, 4, 1.05, pan=0.1) + [smig(c(11.15), -2, tempo=0.8, pan=0.1), siatka(-1)] + bum(G, 4, tempo=0.9, gora=0.0, stlum=3000) + [
            w(G, "syn_chor_jasny", 5, od=0.05, do=2.2, tempo=0.7, sala=0.4, wejscie=0.005, wyjscie=1.0, nad=True), w(G + 0.02, "syn_harfa", 0, od=0.0, tempo=0.9, sala=0.3, wyjscie=0.6, nad=True, pan=-0.25)] + rozsyp([G + 0.10 + 0.07 * i for i in range(6)], "syn_dzyn", -7, -3, (1.0, 2.0), pan=0.1, sala=0.3)
        lista += [ziewa(c(11.90), 5, tempo=0.62, cieplo=0.6, sala=0.4, wyjscie=0.4, nad=True), mruczy(c(12.75), 0, tempo=0.58, pan=0.1)]  # olbrzym zasypia
        lista += rozsyp([c(12.04 + 0.055 * i) for i in range(10)], "syn_karta", -9, 3, (0.9, 1.4), wyjscie=0.04, pan=0.0) + [w(c(13.46), "syn_harfa", 0, od=0.0, do=1.5, tempo=1.6, wspak=True, koniec=True, sala=0, wejscie=0.2, wyjscie=0.02, pan=0.1), w(c(13.48), "pop", 1, tempo=0.8, cieplo=0.5, pan=0.1, nad=True)]  # świat składa się jak wachlarz i mieści się w bramce
        lista += [ziewa(c(13.62), -1, tempo=1.6, dol=250, cieplo=0, pan=-0.15, nad=True)] + pozytywka([c(13.42), c(13.42) + 0.15, c(13.42) + 0.31, c(13.42) + 0.50, c(13.42) + 0.74], -2, -2, tony=(1.0, 0.7937, 0.8909, 0.5946, 0.7937), sala=0.4, pan=0.0)
        return lista
    lista += pac(SM, 2, 1.0, pan=0.1) + [w(g(11.55), "syn_chor_jasny", -2, od=0.1, do=1.0, slizg=(0.75, 0.5), sala=0.3, wejscie=0.05, wyjscie=0.4, pan=0.0), w(g(11.75), "miau_b", -3, od=0.55, do=1.1, tempo=1.25, dol=300, wejscie=0.01, wyjscie=0.1, pan=-0.2)]
    return lista + pozytywka([g(11.57) + s for s in (0.0, 0.17, 0.36, 0.58, 0.84, 1.14, 1.50)], -2, -5, 0.8909, sala=0.4, pan=0.0) + [mruczy(g(12.10), -1, slizg=(0.66, 0.5), tempo=1.0, wyjscie=0.6, pan=0.1)]


# ------------------------------------------------------------------ Final Chapter (SECRET): ołówek, papier, pękająca kartka
def pisze(t, db, **o):
    return w(t, "syn_olowek", db, **{"od": 0.0, "cieplo": 0.0, "gora": 0.3, "wejscie": 0.002, "wyjscie": 0.03, "pan": 0.0, **o})


def rwie(t, db, **o):
    """papier pęka: krótkie rozdarcie i trzask kartonu"""
    pan, nad = o.pop("pan", 0.0), o.pop("nad", False)
    return [w(t, "syn_rozdarcie", db, **{"od": 0.0, "do": 0.25, "tempo": 1.2, "gora": 0.3, "wejscie": 0.001, "wyjscie": 0.06, "pan": pan, "nad": nad, **o}), karta(t, db - 1, tempo=0.6, cieplo=0.9, pan=pan, nad=nad)]


def final(gol):
    c = zeg("final", gol)
    lista = [okrzyk(22.15, 23.5, plik=GS, t=0.30, wyjscie=0.03), pisze(0.02, 10, pan=-0.2), pisze(0.40, -4, tempo=1.1, pan=-0.2), w(0.02, "tusz_papier", 3, dol=250, do=0.40, tempo=1.3, gora=0.6, wyjscie=0.1, pan=0.1)]
    lista += rozsyp([g(1.45 + 0.17 * i) for i in range(9)], "karton_pudlo", -8, 9, (0.9, 1.9), do=0.18, cieplo=0.6, gora=0.4, wyjscie=0.05, pan=-0.1) + nuty([g(1.45 + 0.17 * i) for i in range(9)], "syn_pozyt", -8, (0.5, 0.5612, 0.63, 0.75, 0.8409, 1.0, 1.122, 1.26, 1.5), 6, od=0.0, do=0.4, wyjscie=0.15, pan=0.1)
    lista += [noga()] + rwie(U, 1, nad=True, pan=-0.1) + [w(U + 0.03, "tusz_papier", 1, dol=250, do=0.9, tempo=1.7, gora=0.6, wejscie=0.02, wyjscie=0.15, pan=0.0)]
    for i, x in enumerate((3.42, 3.68, 3.94, 4.20)):  # przebija kolejne kadry komiksu
        lista += rwie(g(x), 0 + i, tempo=1.0 + 0.12 * i, pan=0.3 * (-1) ** i, nad=True) + [smig(g(x) + 0.10, -5 + i, tempo=1.3 + 0.12 * i, pan=0.0), w(g(x), "br_uderzenie", -5 + i, do=0.3, tempo=1.2 + 0.08 * i, cieplo=1.0, gora=0.6, wyjscie=0.12, pan=0.0)]
    lista += [pisze(g(3.50 + 0.36 * i), -3, tempo=1.0 + 0.05 * i, pan=0.35) for i in range(3)] + [w(g(4.16), "tusz_wstegi", 3, od=0.15, do=1.25, slizg=(1.1, 1.8), cieplo=0.5, gora=0.4, wejscie=0.05, wyjscie=0.1, pan=0.0)]  # ołówek rysuje mur, fala tuszu wstaje
    lista += [w(g(4.77), "skala_klap", 1, do=0.4, tempo=1.1, cieplo=0.8, gora=0.6, wyjscie=0.12, pan=0.1)] + rwie(g(4.77), 1, tempo=0.9, pan=0.1)
    lista += [w(K, "tusz_chlust", 3, do=1.1, cieplo=0.5, gora=0.4, dol=60, wyjscie=0.4, pan=0.05), w(K, "br_uderzenie", 3, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.45, pan=0.05), w(K, "syn_rozdarcie", 0, od=0.0, tempo=1.0, wyjscie=0.1, pan=0.0)]
    lista += [pisze(g(x), -9, tempo=1.1, pan=L) for x in (5.7, 6.7, 7.4, 8.4, 9.3)] + [z for i, x in enumerate((Z1, Z2, Z3)) for z in (w(x, "tusz_pedzel", -3 + i, do=0.45, tempo=1.0 + 0.1 * i, cieplo=0.4, gora=0.5, wyjscie=0.15, pan=L), w(x, "syn_rozdarcie", -6 + i, od=0.0, do=0.2, tempo=1.1, wyjscie=0.05, pan=L), lapa(x, -8 + i, pan=L))]
    if gol:
        kartka = c(11.40)
        lista += rwie(KR, 2, do=0.5, tempo=0.9, pan=0.1) + [w(KR, "sonic_pekniecie", -3, do=0.6, cieplo=0.8, wyjscie=0.3, pan=0.1), w(c(11.24), "tusz_chlust", 0, do=0.8, tempo=1.1, cieplo=0.5, gora=0.4, wyjscie=0.3, pan=0.15), siatka(-1), w(G, "lapa_uderzenie", 3, od=0.09, do=1.2, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=0.1)]
        # kartka pęka na pół, a za nią są kolory: słońce, chór i harfa
        lista += [w(kartka, "syn_rozdarcie", 6, od=0.0, tempo=0.85, cieplo=0.2, gora=0.3, wejscie=0.001, wyjscie=0.1, pan=0.0, nad=True), w(kartka, "sonic_pekniecie", 3, do=1.0, tempo=0.8, cieplo=0.9, gora=0.6, wyjscie=0.5, pan=0.0, nad=True)]
        lista += [w(kartka + 0.12, "syn_chor_jasny", 3, od=1.42, do=3.9, tempo=1.0, sala=0.3, wejscie=0.05, wyjscie=0.9, pan=0.0, nad=True), w(kartka + 0.10, "syn_harfa", 2, od=0.0, tempo=0.85, sala=0.3, wyjscie=0.6, pan=-0.25, nad=True), w(kartka + 0.16, "tusz_kolory", -2, wejscie=0.05, wyjscie=0.6, pan=0.25), w(kartka + 0.12, "syn_kociol", 0, od=0.0, cieplo=0.5, wyjscie=0.6, pan=0.0, nad=True)]
        lista += [w(c(11.98), "miau_b", 2, od=0.55, do=1.62, tempo=0.92, dol=220, gora=0.3, sala=0.2, wejscie=0.01, wyjscie=0.15, pan=-0.1, nad=True), w(c(12.05), "ptaszki", -5, od=0.3, do=1.5, wejscie=0.05, wyjscie=0.3, pan=0.35), w(c(12.62), "ptaszki", -8, od=0.3, do=1.5, tempo=1.12, wejscie=0.05, wyjscie=0.3, pan=-0.35)]
        lista += [w(c(12.27), "tusz_wstegi", -3, od=0.15, do=1.25, tempo=1.35, wejscie=0.05, wyjscie=0.15, pan=-0.2), w(c(13.02), "karton_pudlo", -2, do=0.35, tempo=1.0, cieplo=0.8, wyjscie=0.12, pan=0.0), w(c(13.02), "syn_plim", -4, tempo=0.75, sala=0.3, pan=0.0)]
        return lista + nuty([c(13.15) + 0.14 * i for i in range(6)], "syn_pozyt", -5, (0.5, 0.63, 0.75, 1.0, 1.26, 1.5), 1, od=0.0, sala=0.3, wyjscie=0.4, pan=0.0) + [w(c(14.10), "tusz_papier", -5, dol=250, do=0.8, tempo=1.4, gora=0.6, wejscie=0.02, wyjscie=0.2, pan=0.0), w(c(14.50), "karton_uderzenie", -5, do=0.4, tempo=1.1, cieplo=0.9, wyjscie=0.2, pan=0.0)]  # książka się zamyka
    lista += [w(SM, "tusz_chlust", 1, do=0.9, tempo=1.1, cieplo=0.5, gora=0.4, wyjscie=0.4, pan=0.1), w(SM, "syn_rozdarcie", -2, od=0.0, do=0.4, tempo=1.1, wyjscie=0.1, pan=0.1), w(g(11.12), "tusz_wstegi", -3, od=0.2, do=1.2, slizg=(1.4, 0.8), cieplo=0.4, wejscie=0.03, wyjscie=0.3, pan=0.0)]
    lista += [w(g(x), "karton_tasma", -5 - i, do=0.35, tempo=1.0 + 0.1 * i, gora=0.4, wyjscie=0.1, pan=0.35 * (-1) ** i) for i, x in enumerate((11.55, 11.80, 12.05))] + [w(g(12.0 + 0.27 * i), "tusz_papier", -3 - i, dol=300, do=0.35, tempo=1.6 + 0.1 * i, gora=0.7, wejscie=0.01, wyjscie=0.1, pan=0.2 * (-1) ** i) for i in range(5)]  # kartki przewracają się wstecz
    return lista + [w(g(12.15), "syn_harfa", -7, od=0.0, do=1.2, tempo=1.2, sala=0.2, wyjscie=0.4, pan=-0.2), w(g(12.6), "miau_b", -7, od=0.55, do=1.2, tempo=1.1, dol=300, wejscie=0.01, wyjscie=0.12, pan=-0.2), pisze(g(13.5), -8, pan=-0.1), w(g(14.3), "karton_uderzenie", -9, do=0.3, tempo=1.3, cieplo=0.8, wyjscie=0.12, pan=0.0)]


# ------------------------------------------------------------------ Supernova Lion jeszcze raz: ryk w szarży na widza
def lew(gol):
    """tor z gra_nowe.py i to, co doszło w scenie: krąg klocków (3,50), ryk prosto w kamerę (3,56–3,96) i przelot tuż obok (4,12)"""
    return lew_stary(gol) + ryk_lwa(g(3.56), 1, do=0.95, tempo=1.05, wyjscie=0.15, pan=-0.1) + [w(g(3.50), "sonic_kopula", -8, do=0.4, tempo=1.4, cieplo=0.8, wyjscie=0.2, pan=-0.1), smig(g(4.12), 1, tempo=0.9, pan=-0.1), w(g(4.12), "br_uderzenie", -4, do=0.5, tempo=0.8, cieplo=1.0, gora=0.5, wyjscie=0.25, pan=-0.1)]


# ------------------------------------------------------------------ obrona Pumpkin Reaper: korzenie, KŁAP i olbrzymia dynia
def korzen(t, db, **o):
    return w(t, "syn_korzen", db, **{"od": 0.0, "cieplo": 0.3, "gora": 0.4, "wejscie": 0.001, "wyjscie": 0.12, "pan": P, **o})


def klap(t, db, ton=1.0, **o):
    """KŁAP! puste szczęki dyni"""
    pan, nad = o.pop("pan", 0.15), o.pop("nad", True)
    return [w(t, "syn_klap", db, od=0.0, tempo=ton, cieplo=0.4, gora=0.3, wejscie=0.001, wyjscie=0.1, pan=pan, nad=nad), w(t, "karton_pudlo", db - 3, do=0.4, tempo=0.85 * ton, cieplo=1.0, gora=0.5, wyjscie=0.15, pan=pan, nad=nad), w(t, "br_uderzenie", db - 3, do=0.8, tempo=0.85 * ton, cieplo=1.0, gora=0.6, wyjscie=0.4, pan=pan, nad=nad)]


def dynia(gol):
    lista = plansze(gol) + [w(t, "krok", -12, tempo=1.5 + 0.1 * (i % 3), pan=P) for i, t in enumerate((0.30, 0.38, 0.46, 0.66, 0.74, 0.82))]  # stuka łapkami pod kapturem
    lista += [w(KL, "syn_pstryk", 1, od=0.0, sala=0.3, gora=0.2, pan=P, nad=True), w(KL + 0.03, "syn_bzum", -8, tempo=0.9, cieplo=0.5, gora=0.4, pan=0.2), glos(GB, 2.627, 4.195, zwarcie=1.12)]
    lista += [korzen(g(x), -5 + i, tempo=1.25 - 0.1 * i, pan=0.15 + 0.35 * (i % 2)) for i, x in enumerate((2.52, 2.59, 2.64, 2.70))] + [w(g(x), "pop", -11 + i, tempo=1.0 + 0.2 * i, cieplo=0.4, pan=0.25 + 0.1 * i) for i, x in enumerate((2.93, 3.02, 3.13))]
    lista += [w(g(3.18), "skala_tarcie", 1, do=0.9, tempo=1.1, cieplo=1.0, gora=0.6, wejscie=0.05, wyjscie=0.2, pan=0.2), korzen(g(3.22), -2, tempo=0.7, cieplo=0.7, pan=0.25), w(g(3.60), "br_upadek", -6, tempo=1.3, cieplo=0.9, pan=0.4), w(g(3.68), "syn_fwump", 1, od=0.0, tempo=0.9, cieplo=0.6, gora=0.8, pan=0.2, nad=True),
              w(g(3.74), "czas_klik2", -4, do=0.4, tempo=0.7, cieplo=0.8, gora=0.5, wyjscie=0.15, pan=0.2), hoho(g(3.86), -4, od=8.5, do=9.26, tempo=0.95, pan=0.2), smig(g(4.30), 1, tempo=0.9, pan=0.25)]
    lista += [w(g(4.36), "skala_klap", 1, do=0.35, tempo=1.0, cieplo=1.0, gora=0.6, wyjscie=0.1, pan=0.25, nad=True), w(g(4.36), "katana", -6, od=0.0, do=0.5, tempo=0.7, gora=0.4, wyjscie=0.2, pan=0.25), w(g(4.64), "syn_sprezyna", 2, od=0.0, do=0.75, tempo=1.1, cieplo=0.3, gora=0.4, wyjscie=0.15, pan=0.25, nad=True)]
    lista += [w(K - 0.03, "syn_ssie", -3, tempo=1.9, koniec=True, gora=0.4, wyjscie=0.01, pan=0.15)] + klap(K, 6, 0.85, pan=0.1)
    lista += [w(g(5.35), "lapa_ogniki", -8, od=0.3, do=2.6, gora=2.0, cieplo=0.4, dol=70, wejscie=0.2, wyjscie=0.4, pan=P), hoho(g(6.45), -6, do=8.75, tempo=0.9, pan=P)] + [z for i, x in enumerate((Z1, Z2, Z3)) for z in (korzen(x, -5 + i, do=0.45, tempo=1.0 - 0.08 * i), lapa(x, -5 + i, tempo=0.95), w(x, "syn_klap", -7 + i, od=0.0, do=0.3, tempo=1.15, wyjscie=0.08, pan=P))]
    if gol:
        lista += [w(g(x), "br_pekniecia", -6 + 2 * i, do=0.3, tempo=1.2 - 0.12 * i, cieplo=0.6, gora=0.5, wyjscie=0.06, pan=0.2) for i, x in enumerate((10.46, 10.64, 10.80))]  # skorupa pęka
        lista += [w(KR, "lapa_wybuch", 5, tempo=0.8, cieplo=1.0, gora=1.0, wyjscie=0.4, pan=0.15, nad=True), w(KR, "skala_klap", 5, tempo=0.75, do=0.8, cieplo=1.0, gora=0.6, wyjscie=0.3, pan=0.1, nad=True), w(KR + 0.01, "macka_plask", 1, tempo=0.9, cieplo=0.8, gora=0.5, wyjscie=0.4, pan=0.25), w(KR + 0.06, "skala_rozpad", -3, do=0.9, tempo=1.3, cieplo=0.7, wyjscie=0.4, pan=0.2)]
        lista += [w(g(11.45), "karton_tasma", -9, do=0.5, tempo=0.6, stlum=2500, wejscie=0.05, wyjscie=0.2, pan=P), w(g(11.98), "syn_bonk", 1, tempo=0.75, pan=P, nad=True), w(g(11.98), "karton_pudlo", -2, do=0.25, tempo=1.1, cieplo=0.9, wyjscie=0.08, pan=P, nad=True), w(g(12.36), "skala_klap", -2, do=0.3, tempo=1.3, cieplo=0.8, wyjscie=0.1, pan=0.2), w(g(12.36), "katana", -9, od=0.0, do=0.4, tempo=0.8, wyjscie=0.2, pan=0.2)]
        return lista + [w(g(12.55), "syn_fwump", -5, od=0.0, tempo=1.3, gora=0.8, pan=0.25)] + [w(g(x), "syn_plim", -8, tempo=0.6, do=0.3, wyjscie=0.15, pan=0.25) for x in (12.92, 13.04)] + [w(g(13.75), "tusz_strzepniecie", -8, gora=0.5, pan=P), w(g(13.91), "karton_pudlo", -4, do=0.3, tempo=1.25, cieplo=0.8, wyjscie=0.1, pan=P)]
    lista += klap(SM, 3, 1.0, pan=0.15) + [z for i in range(4) for z in (w(g(11.06 + 0.12 * i), "tusz_strzepniecie", -4, tempo=0.8, dol=150, cieplo=0.6, gora=0.6, wyjscie=0.1, pan=0.1 + 0.25 * (-1) ** i), w(g(11.06 + 0.12 * i), "syn_korzen", -9, od=0.1, do=0.35, tempo=1.1, cieplo=0.4, wejscie=0.01, wyjscie=0.05, pan=0.1 - 0.25 * (-1) ** i))]
    lista += [hoho(g(11.10), -3, od=7.99, do=8.5, tempo=0.62, cieplo=0.8, pan=0.15)] + lup(LAP, 5, spod=-2, tempo=0.85, pan=0.15, nad=True) + [w(LAP, "syn_upadek", 4, od=0.0, do=1.2, tempo=1.15, gora=0.3, wyjscie=0.6, pan=0.15, nad=True), w(LAP, "syn_klap", 2, od=0.0, tempo=0.7, cieplo=0.5, wyjscie=0.1, pan=0.15, nad=True)]  # broda o murawę
    lista += [chichot(NO + 0.05, -3, do=1.2, tempo=1.75, pan=0.45), chichot(NO + 0.38, -5, od=0.6, do=1.35, tempo=1.95, pan=0.05), w(g(11.86) + 0.02, "pop", -6, tempo=1.3, pan=0.3), mruczy(g(12.40), 2, od=1.56, do=2.7, tempo=0.68, wyjscie=0.3, pan=0.2, nad=True), w(NO + 0.55, "miau_b", -3, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=0.3, nad=True)]
    return lista + [w(g(14.33), "br_klasniecie", -5, do=0.25, tempo=1.1, cieplo=1.0, gora=0.6, wyjscie=0.1, pan=0.2), w(g(14.38), "paszcza_bek", 0, od=0.12, do=0.42, tempo=1.35, cieplo=0.5, gora=0.8, wyjscie=0.06, pan=0.1, nad=True), w(g(14.38), "pop", -1, tempo=0.9, cieplo=0.6, pan=0.1)] + rozsyp([g(14.5) + 0.03 * i for i in range(6)], "krok", -8, -3, (1.8, 2.4), pan=0.0) + [w(g(14.62), "skala_tarcie", -5, do=0.9, slizg=(1.1, 0.7), cieplo=1.0, gora=0.4, wejscie=0.05, wyjscie=0.3, pan=0.2)]


# ------------------------------------------------------------------ obrona Temple Bellkeeper: długie BONG
def bong(t, db, ton=1.0, do=3.0, **o):
    """wielki dzwon świątyni; `do`: ile sekund nagrania zostaje"""
    return w(t, "syn_bong", db, **{"od": 0.0, "do": do, "tempo": ton, "cieplo": 0.3, "gora": 0.3, "sala": 0.15, "wejscie": 0.001, "wyjscie": min(1.4, 0.5 * do), "pan": 0.15, **o})


def lina(t, db, **o):
    return w(t, "nitka_zacisk_b", db, **{"od": 0.75, "do": 1.7, "tempo": 0.8, "cieplo": 0.7, "gora": 0.6, "wejscie": 0.04, "wyjscie": 0.15, "pan": P, **o})


def dzwon(gol):
    lista = plansze(gol) + [lina(g(1.10), -6, do=1.2, tempo=1.6), w(g(1.26), "tusz_strzepniecie", -11, tempo=1.2, pan=P), w(g(1.62), "br_upadek", -5, tempo=1.2, cieplo=0.9, gora=0.5, pan=P), lina(KL - 0.02, -4, slizg=(0.8, 1.2)), glos(GB, 4.93, 6.43, zwarcie=1.05)]
    lista += [w(g(2.98), "br_klasniecie", -5, do=0.3, tempo=0.9, cieplo=1.0, wyjscie=0.1, pan=P)] + nuty([g(x) for x in (2.98, 3.07, 3.18)], "syn_misa", -13, (0.75, 0.945, 1.122), 1, od=0.0, do=1.4, wyjscie=0.7, pan=0.2)
    lista += [w(g(3.66), "syn_orbita", -7, od=0.05, do=0.52, slizg=(1.5, 0.6), koniec=True, cieplo=0.4, wejscie=0.1, wyjscie=0.02, pan=0.15), w(g(3.10), "skala_tarcie", -12, do=0.5, tempo=1.2, cieplo=0.9, gora=0.5, wejscie=0.03, wyjscie=0.12, pan=-0.1), w(g(3.24), "skala_tarcie", -12, od=0.5, do=1.0, tempo=1.1, cieplo=0.9, gora=0.5, wejscie=0.03, wyjscie=0.12, pan=0.5)]
    lista += [w(g(3.72), "br_uderzenie", 0, do=0.9, tempo=0.75, cieplo=1.0, gora=1.0, wyjscie=0.4, pan=0.15, nad=True), w(g(3.72), "skala_klap", -2, tempo=0.7, do=0.7, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=0.15, nad=True), bong(g(3.72), -7, 1.0, 1.1, sala=0, wyjscie=0.5)]  # dzwon staje na murawie; głośniej zagłuszyłby okrzyk
    lista += nuty([g(4.02), g(4.06)], "syn_plim", -5, (0.8, 1.0), pan=0.15) + [lina(g(4.62), -3, slizg=(0.7, 1.5), koniec=True, wyjscie=0.03, pan=0.3), smig(g(4.68), 0, tempo=0.9, pan=0.25)]
    lista += [bong(g(4.78), 7, 1.0, 4.4, nad=True), w(g(4.78), "br_uderzenie", 1, do=0.5, tempo=1.0, cieplo=1.0, gora=0.6, wyjscie=0.2, pan=0.2, nad=True)]
    lista += [w(K, "br_uderzenie", 5, do=1.0, tempo=0.9, cieplo=1.0, gora=1.0, wyjscie=0.4, pan=0.1, nad=True), bong(K, 2, 1.335, 1.8, pan=0.1, nad=True)]
    lista += [lapa(x, -5 + i, tempo=0.95) for i, x in enumerate((Z1, Z2, Z3))] + [bong(g(x), -3 + i, (1.0, 1.06, 1.12)[i], 1.6, sala=0, pan=P) for i, x in enumerate((8.18, 9.15, 10.08))]
    if gol:
        lista += [w(g(x), "wrota_trzask", -7 + 3 * i, od=0.0, do=0.35, tempo=1.25 - 0.08 * i, cieplo=0.8, gora=0.6, wejscie=0.002, wyjscie=0.08, pan=0.2) for i, x in enumerate((10.48, 10.66, 10.82))]  # spiż pęka
        # odskakuje na linie: dwa rozstrojone dzwony naraz
        lista += [bong(KR, 5, 0.94, 2.6, pan=0.2, nad=True), bong(KR + 0.012, 3, 1.02, 2.2, sala=0, pan=0.1, nad=True), w(KR, "wrota_trzask", 3, od=0.0, do=1.0, tempo=0.75, cieplo=1.0, gora=0.6, wejscie=0.002, wyjscie=0.4, pan=0.15, nad=True)]
        lista += lup(g(11.60), 0, tempo=1.2, pan=P) + [bong(g(11.72), -1, 0.97, 2.0, sala=0.2, pan=0.3), lina(g(11.86), -5, tempo=1.1, pan=0.2), w(g(12.02), "ptaszki", -7, od=0.3, do=1.0, wejscie=0.03, wyjscie=0.2, pan=P), lina(g(12.6), -8, tempo=1.4, pan=0.2)]
        return lista + [bong(g(12.95), -8, 0.94, 2.2, sala=0.3, pan=0.3), w(g(13.4), "syn_plim", -11, tempo=0.6, pan=P)]
    lista += [lina(g(10.78), -2, slizg=(0.7, 1.6), koniec=True, wyjscie=0.03, pan=0.25), smig(g(10.90), 2, tempo=0.8, pan=0.2), bong(SM, 9, 1.0, 4.6, pan=0.1, nad=True), w(SM, "br_uderzenie", 4, do=1.0, tempo=0.8, cieplo=1.0, gora=0.8, wyjscie=0.45, pan=0.15, nad=True)]
    lista += [w(g(11.42), "br_upadek", -6, tempo=1.2, cieplo=0.8, pan=0.3)] + zlapana(4) + [bong(g(12.45), -5, 1.0, 2.0, pan=0.25), lina(g(13.40), -8, tempo=1.3, pan=0.2), w(g(13.42), "skala_tarcie", -11, do=0.6, tempo=1.3, cieplo=0.8, wejscie=0.05, wyjscie=0.2, pan=0.2)]
    return lista + [smig(g(14.35), -3, tempo=1.2, pan=0.1), w(g(15.20), "br_zlapana", -7, tempo=1.2, cieplo=0.8, pan=-0.2)]


STRZELCY = {"karty": karty, "lustro": lustro, "szachy": szachy, "poludnie": poludnie, "duchy": duchy, "smoki": smoki, "sen": sen, "final": final, "lew": lew}
BRAMKARZE = {"dynia": dynia, "dzwon": dzwon}
KONIEC_OBRONY = {n: 8.45 for n in STRZELCY}
PRZED_STRZALEM = {"karty": -4, "lustro": -3, "szachy": 0, "poludnie": -3, "duchy": -5, "smoki": -4, "sen": 0, "final": -11}  # ile głośniej gra przygotowanie strzału (bez wpisu 4); głośniej niż tu rozpoznawanie mowy przestaje słyszeć nazwę
CEL = {}  # głośność toru, gdy ma być inna niż zwykle (LUFS)
WIELKIE = {  # własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim)
    "duchy": lambda gol: [(zeg("duchy", True)(11.54), 0.05)] if gol else [],
    "final": lambda gol: [(zeg("final", True)(11.40), 0.25)] if gol else [],
    "dzwon": lambda gol: [(g(4.78), 0.10)],
}
WYNIK_GOLA = {"duchy": zeg("duchy", True)(11.54)}  # golem jest dopiero połknięcie bramki (test_gry.py)
WYNIK = {}  # obrona → chwila gry, w której sama rozstrzyga, gdy nikt nie łapie piłki w rękawice
