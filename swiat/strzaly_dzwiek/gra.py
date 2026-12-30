# -*- coding: utf-8 -*-
"""Dźwięk pojedynków do gry Crycket 11: osobny tor strzelca i osobny bramkarza, od razu w sekundach GRY.

    python swiat/strzaly_dzwiek/gra.py                 # całe piąte nagranie → assets/audio/arkusz/crycket11_pojedynki5.ogg i tabela TORY5 w Dzwiek.luau
    python swiat/strzaly_dzwiek/gra.py bo_lap midas    # tylko te tory od nowa (reszta z podglad/gra_*.wav)
    python swiat/strzaly_dzwiek/gra.py czwarte         # czwarte nagranie; `trzecie`, `drugie`, `stare` (pierwsze). Te cztery są już wgrane, więc tylko po zmianie Tempo.luau albo Czas.luau
    python swiat/strzaly_dzwiek/gra.py sprawdz [karty dzwon]   # bez składania: szczyt i głośność każdej pary (albo tylko par z tymi skillami)

Jest pięć nagrań, bo cztery pierwsze mają już numery w Roblox. Pierwsze: pięć strzałów i cztery obrony z tego pliku. Drugie: skille z gra_nowe.py oraz krótkie dźwięki
kapsuły, notatnika i trybun (pojedyncze.py). Trzecie: skille piątej rundy (gra_runda5.py), klasy DIVINE i SECRET, popisy zwierzaków. Czwarte: skille siódmej rundy
(gra_runda7.py), sceny SECRET w notatniku, TAP TAP TAP i popisy dwóch ostatnich krain, a na końcu Butterfly Effect (gra_runda8.py) i bohaterowie filmu (pojedyncze.py, dw_ i da_). Piąte: dalsi bohaterowie filmu
(pojedyncze.py, bo_ i ni_), otwieranie kul za Robux (kk_), strzał premium Midas Paw (gra_runda9.py) oraz nagroda za 77 goli: strzał Red Thread (gra_runda10.py) i scena starej kartki (rt_), a na końcu cztery strzały z 30.12.2026 (gra_runda11.py). Para może mieszać nagrania.
Ten sam tor może leżeć w dwóch nagraniach (`lew`: stary w drugim, poprawiony w czwartym): klient bierze nowszy, gdy go ma. W czwartym i piątym nowe kawałki dokładają się na końcu
(miejsca z gra4.json, gra5.json), więc to, co już ustawione, się nie przesuwa; tor, który zmienił długość, idzie w pierwszą lukę, w której się mieści, albo na koniec.
FINAL: niektóre strzały po golu grają dłużej w naturalnym tempie (StylAtaku.luau). Ich tory liczy `zegar(FINAL)`, a tor bramkarza klient przesuwa po napisie o tyle samo.
GLOS_PO: w Red Thread strzelec krzyczy drugi raz tam, gdzie bramkarze mają swój okrzyk. Tor bramkarza wtedy milczy, a jego okrzyk rusza po kopnięciu jako osobny kawałek gl_<obrona> (piąte nagranie; `gra.py gl` składa wszystkie).
WOLNO: strzał może zwolnić kawałek siłowania (StylAtaku.luau, Tempo.luau), po golu i po obronie tak samo. Jego tory liczy `zegar(FINAL, WOLNO)`, a tor bramkarza, nagrany w zwykłym
tempie, klient zatrzymuje w ciszy strzału i puszcza dalej o tyle później (PRZESKOK w Dzwiek.luau). Gdy strzał zwalnia i przed pęknięciem planszy, i po nim (`ufo`, `planety`), tor bramkarza przeskakuje dwa razy.

Dlaczego tak: gra skraca scenę (Tempo.luau), a przewijanie odtwarzacza w Roblox to 0,07–0,12 s ciszy. Gdy klient sam kleił
scenę z kawałków jednego nagrania, słowa rwały się co pół sekundy. Teraz każda para to dwa tory puszczone raz od początku do końca.
Chwile biorę z Tempo.luau. Po zmianie PREDKOSC albo Czas.luau trzeba złożyć plik od nowa i wgrać (pilnuje tego test_gry.py).

Porządek w parze: okrzyk strzelca → klaśnięcie → kopnięcie → okrzyk bramkarza w locie piłki → uderzenie → plansze → wynik.
Oba okrzyki nie nachodzą na siebie ani na kopnięcie.
"""
import functools
import json
import pathlib
import re
import subprocess
import sys
import wave
from concurrent.futures import ProcessPoolExecutor

import numpy as np

import miks
from kiedy import nazwa, w
from miks import SR

TU = pathlib.Path(__file__).resolve().parent
TEMPO = TU.parents[1] / "zrodla" / "pojedynek" / "Wspolne" / "Tempo.luau"
ATAKI = TU.parents[1] / "zrodla" / "pojedynek" / "Ataki"
ARKUSZ = TU.parents[1] / "assets" / "audio" / "arkusz"
PLIKI = {1: (ARKUSZ / "crycket11_pojedynki.ogg", TU / "gra.json"), 2: (ARKUSZ / "crycket11_pojedynki2.ogg", TU / "gra2.json"),
         3: (ARKUSZ / "crycket11_pojedynki3.ogg", TU / "gra3.json"), 4: (ARKUSZ / "crycket11_pojedynki4.ogg", TU / "gra4.json"),
         5: (ARKUSZ / "crycket11_pojedynki5.ogg", TU / "gra5.json")}  # nagranie i jego spis
DZWIEK = TU.parents[1] / "zrodla" / "klient" / "Dzwiek.luau"  # tu sama wpisuje się tabela miejsc w nagraniu
CISZA_PRZED = 0.40  # tyle ciszy przed każdym torem w pliku
KONIEC_SCENY = 15.72
L, P = -0.30, 0.30  # strona strzelca i bramkarza
PRZED_STRZALEM = {"klebek": 7, "czas": 2}  # o ile dB głośniej gra przygotowanie strzału (reszta 4), żeby nie ginęło pod okrzykiem
POD_GLOSEM = 0.62  # tyle zostaje z reszty pod okrzykiem: słowa są wyraźne, a przygotowanie strzału dalej słychać


# ------------------------------------------------------------------ czas sceny → czas gry (to samo liczy Tempo.luau)
KLUCZ = r"\{\s*([\d.]+),\s*([\d.]+)\s*\}"  # { chwila sceny, ile sekund sceny mija w sekundę gry }
WOLNO = r"WOLNO = \{(?:\s*\{[^{}]*\},?)+\s*\}"


@functools.cache
def wolne(n):
    """StylAtaku.WOLNO strzału: klucze jego własnego tempa w siłowaniu; () gdy siłuje się jak wszyscy"""
    p = ATAKI / n / "StylAtaku.luau"
    m = re.search(WOLNO, p.read_text(encoding="utf-8")) if p.exists() else None
    return tuple((float(a), float(b)) for a, b in re.findall(KLUCZ, m.group(0))) if m else ()


def styl_luau(p):
    """z pliku stylu (StylAtaku.luau, StylObrony.luau) tylko to, od czego zależy czas pojedynku (Czas.luau), jako tabela Luau do testów"""
    kod = p.read_text(encoding="utf-8")
    return "{ %s }" % ", ".join(m.group(0) for m in (re.search(x, kod) for x in ("PROSTY = true", r"FINAL = [\d.]+", WOLNO)) if m)


@functools.cache
def zegar(final=0.0, wolno=()):
    """→ funkcja: chwila sceny → czas gry; final: StylAtaku.FINAL strzału, tylko po golu; wolno: jego WOLNO, po golu i po obronie"""
    kod = TEMPO.read_text(encoding="utf-8").replace("KONIEC,", f"{KONIEC_SCENY},")
    kod = re.sub(r"([\d.]+) \+ FINAL(?= *,)", lambda m: str(float(m.group(1)) + final), kod)
    klucze = [(float(a), float(b)) for a, b in re.findall(KLUCZ, kod)]
    assert len(klucze) == 14, "Tempo.luau: inna tabela PREDKOSC"
    if wolno:  # te klucze wchodzą zamiast tych, które leżą między pierwszym a ostatnim z nich
        klucze = sorted([k for k in klucze if not wolno[0][0] <= k[0] <= wolno[-1][0]] + list(wolno))
    x, y = np.array(klucze).T
    d = np.diff(y) / np.diff(x)
    m = np.zeros(len(x))
    for j in range(1, len(x) - 1):
        m[j] = 0 if d[j - 1] * d[j] <= 0 else 2 * d[j - 1] * d[j] / (d[j - 1] + d[j])
    t = np.arange(0, KONIEC_SCENY + 1 / 240, 1 / 240)
    i = np.clip(np.searchsorted(x, t, "right") - 1, 0, len(x) - 2)
    h = x[i + 1] - x[i]
    u = np.clip((t - x[i]) / h, 0, 1)
    v = (2 * u**3 - 3 * u**2 + 1) * y[i] + (u**3 - 2 * u**2 + u) * h * m[i] + (-2 * u**3 + 3 * u**2) * y[i + 1] + (u**3 - u**2) * h * m[i + 1]
    c = np.concatenate([[0], np.cumsum((1 / v[1:] + 1 / v[:-1]) / 2 / 240)])
    return lambda s: float(np.interp(s, t, c))


g = zegar()
KL, U, K, ZD, WAL, LI1, LI2, LM, ZERO, PEK = (g(x) for x in (2.45, 3.10, 5.00, 6.12, 6.58, 6.95, 7.10, 7.35, 9.97, 10.35))
Z1, Z2, Z3 = g(7.90), g(8.87), g(9.80)  # trzy pchnięcia w siłowaniu
KR, G, NG = g(10.92), g(11.32), g(11.72)  # gol: obrona pęka, piłka w siatce, napis GOAL!
SM, SM2, LAP, NO = g(11.00), g(11.33), g(11.70), g(12.02)  # obrona: zgniecenie, drugie uderzenie, piłka w rękach, napis SAVED!
KON = g(KONIEC_SCENY)
CHWILE_SCENY = {"KL": 2.45, "U1": 3.10, "KON": 5.00, "ZD": 6.12, "PEK": 10.35, "KR": 10.92, "U2": 11.32, "LAP": 11.70, "NAPIS_GOL": 11.72, "NAPIS_OBRONA": 12.02, "KONIEC": KONIEC_SCENY}
CHWILE = {n: g(t) for n, t in CHWILE_SCENY.items()}


# ------------------------------------------------------------------ strzelcy: przygotowanie, okrzyk, kopnięcie, lot, uderzenie, pchnięcia, gol
def okrzyk(od, do, t=0.18, **o):  # nie wcześniej niż 0,17 s: tyle klient potrzebuje, żeby odtwarzacz ruszył równo ze sceną
    return nazwa(t, od, do, **{"db": 1, "pan": -0.15, "bez_ciszy": True, **o})


def noga(db=4):
    return w(U, "kopniecie", db, od=0.115, cieplo=1.0, gora=1.0, wejscie=0.004, pan=-0.15, nad=True)


def radosc():
    return w(NG + 0.22, "miau_b", -2, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)


def siatka(db=1):
    return w(G, "siatka", db, od=0.30, pan=0.25)


def nitka(t, db, **o):
    """Szarpnięcie nitek: świst warkocza, krótkie skrzypnięcie liny i iskra."""
    pan, tempo = o.pop("pan", L), o.pop("tempo", 1.0)
    return [w(t, "nitka_lapie", db, do=0.55, tempo=tempo, cieplo=0.9, gora=1.2, wyjscie=0.15, pan=pan),
            w(t, "nitka_zacisk_b", db - 5, od=0.75, do=1.35, tempo=1.25 * tempo, gora=0.6, wejscie=0.02, wyjscie=0.2, pan=pan),
            w(t, "nitka_swieci", db - 8, od=0.40, do=1.0, tempo=tempo, wyjscie=0.35, pan=pan)]


def klebek(gol):
    lista = [okrzyk(0.48, 2.20, plik="glos_strzelca_wloczka", wytnij=(1.135, 1.235), zwarcie=1.18),
             w(0.06, "nitka_swieci", -9, od=0.40, do=1.4, tempo=0.95, wejscie=0.05, wyjscie=0.5, pan=-0.2),
             w(g(1.33), "nitka_lapie", -9, tempo=1.35, cieplo=0.4, gora=1.2, pan=-0.2),
             w(U - 0.02, "nitka_nawija_b", -5, slizg=(0.75, 1.5), koniec=True, wejscie=0.35, wyjscie=0.03, pan=-0.2, bez_ciszy=True),
             noga(), w(U, "nitka_lapie", 0, tempo=1.1, cieplo=0.8, gora=1.0, pan=-0.15, nad=True), w(U + 0.03, "nitka_swieci", -6, od=0.35, do=1.5, tempo=1.1, wyjscie=0.5, pan=-0.1),
             w(U + 0.22, "nitka_lot", 3, tempo=1.05, cieplo=0.6, gora=0.8, wejscie=0.08, pan=0.0), w(U + 1.05, "nitka_lot", 4, tempo=1.25, cieplo=0.6, gora=0.8, wejscie=0.1, pan=0.12)]
    lista += nitka(K + 0.02, -2, tempo=0.95, pan=0.0) + nitka(WAL, -6) + nitka(Z1 if not gol else Z2, -5, tempo=1.1)
    if gol:
        lista += nitka(Z3, -3, tempo=1.0) + [
            w(KR, "nitka_zacisk_b", -2, od=0.9, do=1.9, slizg=(1.5, 2.6), koniec=True, cieplo=0.5, gora=0.5, wejscie=0.05, wyjscie=0.01, pan=0.1),
            w(KR, "nitka_lapie", -3, tempo=0.9, cieplo=0.8, gora=1.0, pan=0.1), siatka(), w(G, "lapa_uderzenie", 4, od=0.09, do=1.4, cieplo=1.0, gora=0.8, wyjscie=0.7, pan=0.2),
            w(G + 0.02, "nitka_swieci", -4, od=0.35, tempo=0.9, wyjscie=0.5, pan=0.2), radosc()]
    return lista


def dzwiek_(gol):
    lista = [okrzyk(0.08, 1.43),
             w(U - 0.01, "sonic_ladowanie_b", -4, slizg=(0.8, 2.1), koniec=True, wejscie=0.35, wyjscie=0.012, pan=-0.1, bez_ciszy=True),
             noga(), w(U, "sonic_pekniecie", 3, do=1.2, cieplo=0.7, gora=0.5, wyjscie=0.5, nad=True), w(U + 0.12, "sonic_przelot", 4, cieplo=0.5, pan=0.0),
             w(U + 0.40, "sonic_odlamki", -6, pan=-0.2), w(U + 0.90, "sonic_przelot", 5, tempo=1.0, cieplo=0.5, pan=0.12),
             w(K, "sonic_pekniecie", -4, do=0.7, tempo=1.15, cieplo=0.8, wyjscie=0.3, pan=0.05), w(WAL, "sonic_pekniecie", -7, do=0.45, tempo=1.3, cieplo=0.8, wyjscie=0.2, pan=L),
             w(Z1 if not gol else Z2, "sonic_przelot", -5, do=0.5, tempo=1.35, cieplo=0.6, wyjscie=0.2, pan=L)]
    if gol:
        lista += [w(Z3, "sonic_przelot", -3, do=0.5, tempo=1.2, cieplo=0.6, wyjscie=0.2, pan=L), w(KR, "sonic_pekniecie", -3, do=0.6, tempo=0.9, cieplo=0.9, wyjscie=0.3, pan=0.1),
                  siatka(), w(G, "sonic_kopula", 4, do=2.0, cieplo=1.0, gora=0.6, wyjscie=0.8, pan=0.1), w(G + 0.40, "sonic_odlamki", -12, tempo=0.88, pan=0.2), radosc()]
    return lista


def ryk_lapy(t, db, **o):
    return w(t, "lapa_ryk_c", db, **{"od": 0.42, "do": 1.55, "wejscie": 0.03, "wyjscie": 0.35, "pan": 0.05, **o})


def zycia(gol):
    lista = [okrzyk(3.68, 4.87), w(0.05, "lapa_ogniki", -12, od=0.3, do=1.9, gora=2.0, cieplo=0.4, dol=70, wejscie=0.1, wyjscie=0.4, pan=-0.2),
             noga(), w(U, "lapa_wybuch", 3, cieplo=0.9, gora=1.2, pan=-0.15, nad=True), w(U + 0.12, "lapa_kometa", -4, tempo=0.9, cieplo=0.5, pan=0.0),
             w(U + 0.90, "lapa_kometa", -4, tempo=1.1, cieplo=0.5, pan=0.1), ryk_lapy(K - 0.42, -2),
             w(K, "lapa_wybuch", -4, do=0.9, tempo=0.85, cieplo=0.9, gora=1.0, wyjscie=0.3, pan=0.05), w(WAL, "lapa_wybuch", -6, do=0.5, tempo=1.15, cieplo=0.9, gora=1.0, wyjscie=0.2, pan=L),
             w(Z1 if not gol else Z2, "lapa_wybuch", -5, do=0.5, tempo=1.1, cieplo=0.9, gora=1.0, wyjscie=0.2, pan=L)]
    # dziewięć żyć wpada w piłkę, każde trochę wyżej i głośniej; ostatnie tuż przed kopnięciem
    lista += [w(0.42 + 0.14 * i, "lapa_wpada", -15 + 0.7 * i, tempo=0.85 + 0.075 * i, gora=1.2, cieplo=0.5, pan=-0.2 + 0.15 * (-1) ** i) for i in range(9)]
    if gol:
        lista += [ryk_lapy(Z3, -4, do=1.05, wyjscie=0.2, pan=L), ryk_lapy(KR - 0.08, -1, do=1.05, wyjscie=0.2), siatka(-1), w(G, "lapa_uderzenie", 4, od=0.09, do=2.0, cieplo=1.0, gora=1.0, wyjscie=0.8, pan=0.2),
                  w(G + 0.06, "lapa_wybuch", -6, tempo=0.8, cieplo=0.9, gora=1.2, pan=0.2), radosc()]
    return lista


def ryk_smoka(t, db, **o):
    return w(t, "tusz_ryk_c", db, **{"od": 0.28, "do": 1.75, "cieplo": 0.2, "gora": 0.6, "wejscie": 0.03, "wyjscie": 0.4, "pan": 0.0, **o})


def smok(gol):
    lista = [okrzyk(6.33, 7.68), w(0.08, "tusz_kropla", -5, wyjscie=0.3, pan=-0.2),
             w(U - 0.02, "tusz_wstegi", -4, od=0.15, do=1.25, slizg=(0.7, 1.15), koniec=True, cieplo=0.3, wejscie=0.4, wyjscie=0.03, pan=-0.2, bez_ciszy=True),
             noga(), w(U, "tusz_pedzel", 3, do=0.45, gora=0.4, nad=True), w(U + 0.06, "tusz_lot", -4, tempo=1.1, cieplo=0.4, pan=0.0), w(U + 0.95, "tusz_lot", -3, tempo=1.05, cieplo=0.5, pan=0.1),
             ryk_smoka(K - 0.55, -2, tempo=1.12), w(K, "tusz_chlust", 0, do=1.0, cieplo=0.3, gora=0.3, dol=60, wyjscie=0.4, pan=0.1),
             w(WAL, "tusz_lot", -6, do=0.5, tempo=1.35, cieplo=0.5, wyjscie=0.2, pan=L), w(Z1 if not gol else Z2, "tusz_lot", -5, do=0.5, tempo=1.35, cieplo=0.5, wyjscie=0.2, pan=L)]
    if gol:
        lista += [ryk_smoka(Z3, -4, do=0.85, tempo=1.05, wyjscie=0.2, pan=L), ryk_smoka(KR - 0.05, -3, do=0.85, tempo=0.95, wyjscie=0.2, pan=0.1), siatka(0),
                  w(G, "tusz_chlust", 4, cieplo=0.3, gora=0.3, dol=60, pan=0.2), w(G, "lapa_uderzenie", 0, od=0.09, do=1.0, cieplo=1.0, wyjscie=0.5, pan=0.2),
                  w(G + 0.10, "tusz_kolory", -9, wejscie=0.1, wyjscie=0.6), radosc()]
    return lista


def czas(gol):
    lista = [okrzyk(8.80, 9.80, wyjscie=0.2, t=0.21), w(0.05, "czas_wieczko", -8, od=0.36, pan=-0.2), w(U, "czas_napiecie", -4, do=0.33, koniec=True, wyjscie=0.01, bez_ciszy=True),
             w(U - 0.05, "czas_cofanie", -9, od=0.4, do=1.7, koniec=True, wejscie=0.4, wyjscie=0.05, pan=-0.1),
             noga(), w(U, "czas_dzwon", 1, do=1.6, cieplo=0.3, wyjscie=0.8, nad=True), w(U + 0.02, "czas_pierscienie", -4, pan=0.0), w(U + 0.95, "czas_pierscienie", -3, tempo=1.2, pan=0.12),
             w(K, "czas_klik2", -3, cieplo=0.5), w(K, "czas_rozbicie", -7, do=0.7, tempo=1.2, cieplo=0.8, wyjscie=0.3, pan=0.05),
             w(WAL, "czas_klik2", -6, tempo=1.15, pan=L), w(Z1 if not gol else Z2, "czas_klik2", -5, tempo=1.25, pan=L)]
    lista += [w(t, "czas_tik", -6 + i, tempo=1.0 + 0.06 * i, pan=-0.15) for i, t in enumerate((0.45, 0.80, 1.15, 1.45))]
    n, t = 0, U + 0.30  # tykanie przyspiesza do uderzenia
    while t < K - 0.12:
        lista.append(w(t, "czas_tik", -9 + 5 * (t - U) / (K - U), tempo=1.1 + 0.35 * (t - U) / (K - U), pan=0.15 * (-1) ** n))
        t += 0.22 - 0.12 * (t - U) / (K - U)
        n += 1
    if gol:
        lista += [w(Z3, "czas_dzwon", -6, do=0.5, tempo=1.2, wyjscie=0.3, pan=L), w(KR, "czas_klik2", -2, tempo=0.9, cieplo=0.6), siatka(0),
                  w(G, "czas_rozbicie", 4, do=2.0, cieplo=0.8, gora=0.5, wyjscie=0.7, pan=0.15), w(G + 0.02, "czas_dzwon", -7, do=1.5, tempo=0.9, wyjscie=0.8), radosc()]
    return lista


# ------------------------------------------------------------------ bramkarze: klaśnięcie, obrona rośnie, okrzyk w locie piłki, uderzenie, plansze, wynik
def plansze(gol):
    """To samo w każdej parze: plansze wjeżdżają i zderzają się, liczby spadają, plansza przegranego pęka, napis."""
    lista = [w(g(5.30), "wstawka_wjazd", -5, cieplo=0.7, gora=0.6, pan=L), w(g(5.78), "wstawka_wjazd", -5, tempo=0.9, cieplo=0.7, gora=0.6, pan=P),
             w(ZD, "br_zderzenie", 5, cieplo=1.0, gora=1.5, nad=True), w(ZD, "wstawka_szklo", -11),
             w(LI1, "wstawka_znak", -3, tempo=0.85, cieplo=1.0, gora=0.8, pan=L), w(LI2 + 0.05, "wstawka_znak", -3, tempo=0.95, cieplo=1.0, gora=0.8, pan=P),
             w(PEK, "czas_napiecie", -8, do=0.38, tempo=0.95, koniec=True, wyjscie=0.01, bez_ciszy=True),
             w(PEK, "sonic_pekniecie", 5, do=1.2, cieplo=0.8, gora=0.5, wyjscie=0.5, nad=True, pan=0.2 if gol else -0.2), w(PEK + 0.30, "sonic_odlamki", -13, pan=0.2 if gol else -0.2)]
    n = NG if gol else NO
    lista += [w(n, "wstawka_znak", 5, tempo=0.85 if gol else 0.92, cieplo=1.0, gora=0.8, nad=True), w(n + 0.03, "wstawka_nazwa", -5, tempo=1.0 if gol else 1.1)]
    t, i = LM, 0
    while t < ZERO:  # liczby spadają: jedno tyknięcie co 0,075 s, coraz niżej
        lista.append(w(t, "br_liczby", -13, od=0.19, do=0.31, tempo=1.4 - 0.45 * (t - LM) / (ZERO - LM), wyjscie=0.03, pan=0.35 * (-1) ** i))
        t += 0.075
        i += 1
    return lista


def klasniecie(db=-7, **o):
    return [w(KL, "br_klasniecie", db, do=0.45, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=P, **o), w(KL + 0.02, "wstawka_wjazd", -14, tempo=0.92, cieplo=0.5, gora=0.6, pan=P)]


def glos(plik, od, do, **o):
    return nazwa(U + 0.17, od, do, db=2.5, plik=plik, pan=0.15, bez_ciszy=True, **o)


def zlapana(db=6):
    return [w(LAP, "br_zlapana", db, cieplo=1.0, gora=0.8, pan=0.2, nad=True), w(LAP + 0.02, "wstawka_oczy", -8, od=0.17, pan=0.25),
            w(NO + 0.42, "miau_b", -2, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=0.15, nad=True)]


def lapa(t, db, **o):
    return w(t, "br_uderzenie", db, **{"do": 0.6, "tempo": 1.2, "cieplo": 0.9, "gora": 1.3, "wyjscie": 0.3, "pan": P, **o})


def twierdza(gol):
    lista = plansze(gol) + klasniecie() + [
        glos("glos_bramkarza_jp6", 0.46, 1.75), w(U + 0.10, "br_posag", -8, tempo=0.8, cieplo=1.0, gora=1.0, wejscie=0.1, wyjscie=0.5, pan=0.25),
        w(U + 0.10, "br_monety", -15, od=0.5, wejscie=0.1, wyjscie=0.4, pan=P), w(g(4.28), "br_lapa", -4, cieplo=0.8, gora=0.3, pan=0.2),
        w(K, "br_uderzenie", 6, do=1.4, cieplo=1.0, gora=1.2, wyjscie=0.6, pan=0.1, nad=True), lapa(WAL, -5), lapa(Z2 if not gol else Z1, -4)]
    if gol:
        return lista + [w(PEK + 0.12, "br_pekniecia", -4, gora=0.4, pan=0.15), w(KR, "br_lapa_peka", 1, cieplo=0.9, gora=0.2, wyjscie=0.6, pan=0.2),
                        w(G + 0.45, "br_upadek", -7, cieplo=0.6, pan=P), w(NG + 0.15, "br_deszcz", -10, od=0.4, do=1.7, wejscie=0.1, wyjscie=0.7, pan=0.2)]
    return lista + [lapa(Z3, -2, tempo=1.05), w(SM, "br_zgniecenie", 3, cieplo=0.9, gora=0.5, pan=0.15, nad=True), w(SM, "br_uderzenie", -4, tempo=0.8, do=0.9, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=0.15),
                    w(NO + 0.10, "br_deszcz", -9, od=0.4, do=1.8, wejscie=0.1, wyjscie=0.8, pan=0.2)] + zlapana()


def woda(t, db, **o):
    pan, tempo, do = o.pop("pan", P), o.pop("tempo", 1.0), o.pop("do", 0.8)
    return [w(t, "fala_uderzenie", db, do=do, cieplo=0.8, gora=0.8, wyjscie=0.3, pan=pan, tempo=tempo, **o), w(t, "br_uderzenie", db - 5, do=0.8, tempo=0.85 * tempo, cieplo=1.0, gora=0.3, wyjscie=0.4, pan=pan, **o)]


def fala(gol):
    lista = plansze(gol) + klasniecie(tempo=0.9) + [
        glos("glos_fala", 0.31, 1.24), w(U + 0.05, "fala_rosnie_b", -3, tempo=0.95, cieplo=0.8, gora=0.6, wejscie=0.15, wyjscie=0.4, pan=0.25),
        w(KL + 0.15, "fala_ksiezyc", -13, do=1.2, cieplo=1.0, gora=1.0, wejscie=0.1, wyjscie=0.5, pan=P), w(g(4.55), "fala_rosnie_b", -5, od=0.9, do=1.5, tempo=1.1, cieplo=0.8, wejscie=0.05, wyjscie=0.1, pan=0.2)]
    lista += woda(K, 6, do=1.6, pan=0.1, nad=True) + woda(WAL, -5, do=0.5, tempo=1.2) + woda(Z2 if not gol else Z1, -4, do=0.5, tempo=1.3)
    if gol:
        return lista + [w(PEK + 0.10, "fala_wrze_b", -3, do=0.5, cieplo=0.8, gora=0.6, wejscie=0.05, wyjscie=0.05, pan=0.2), w(KR, "fala_peka", 2, cieplo=0.9, gora=0.6, wyjscie=0.6, pan=0.2),
                        w(KR, "br_uderzenie", -3, do=0.9, tempo=0.8, cieplo=1.0, gora=0.4, wyjscie=0.4, pan=0.15), w(NG + 0.15, "fala_deszcz_b", -8, od=0.7, do=2.0, cieplo=0.4, wejscie=0.05, wyjscie=0.6, pan=0.2),
                        w(g(12.85), "fala_wiadro", -4, cieplo=0.9, gora=0.6, pan=P)]
    return lista + woda(Z3, -2, do=0.5, tempo=1.05) + woda(SM, 2, do=1.4, tempo=0.8, pan=0.15, nad=True) + [
        w(SM, "fala_gasi", -1, cieplo=0.8, gora=0.6, wyjscie=0.4, pan=0.1), w(NO + 0.10, "fala_deszcz_b", -8, od=0.7, do=2.2, cieplo=0.4, wejscie=0.1, wyjscie=0.6, pan=0.2)] + zlapana()


def lup(t, db, **o):
    """Wielkie pudło uderza: karton z góry, dół z uderzenia w złotą łapę."""
    pan, tempo, dol, nad = o.pop("pan", P), o.pop("tempo", 1.0), o.pop("spod", -6), o.pop("nad", False)
    return [w(t, "karton_uderzenie", db, cieplo=0.8, gora=0.8, pan=pan, tempo=tempo, nad=nad, **o), w(t, "br_uderzenie", db + dol, do=0.8, tempo=0.8 * tempo, cieplo=1.0, gora=0.3, wyjscie=0.4, pan=pan, nad=nad)]


def pudla(czasy, db, tempo=1.0, pan=P):
    """Kolejne pudła siadają na miejsce, każde trochę niżej i głośniej."""
    n = max(1, len(czasy) - 1)
    return [w(t, "karton_pudlo", db + 4 * i / n, do=0.6, tempo=tempo * (1.45 - 0.45 * i / n), cieplo=0.6, gora=0.5, pan=pan + 0.12 * (-1) ** i) for i, t in enumerate(czasy)]


def tytan(gol):
    lista = plansze(gol) + klasniecie(tempo=0.95) + [
        glos("glos_karton", 0.50, 1.62), w(KL + 0.25, "tusz_papier", -12, do=1.2, dol=250, wejscie=0.2, wyjscie=0.4, pan=0.25),
        w(g(3.40), "karton_tasma", -9, pan=0.3), w(g(3.60), "karton_tasma", -11, tempo=1.12, pan=0.3), w(g(4.10), "karton_tasma", -9, tempo=0.95, pan=0.3),
        w(g(4.30), "wstawka_oczy", -7, od=0.17, tempo=0.85, pan=0.25), w(g(4.60), "karton_napor", -8, od=0.55, do=1.35, cieplo=0.5, wejscie=0.05, wyjscie=0.1, pan=0.2)]
    lista += pudla([g(2.98), g(3.20)], -6, tempo=0.62) + pudla([g(x) for x in (3.36, 3.44, 3.52, 3.58, 3.66, 3.72, 3.80, 3.86)], -9) + lup(g(4.02), -3, spod=-10, tempo=1.1, pan=0.2)
    lista += lup(K, 6, spod=-4, pan=0.1, nad=True) + [w(K + 0.1, "karton_napor", -11, do=0.7, cieplo=0.5, wejscie=0.05, wyjscie=0.2, pan=0.15)] + lup(WAL, -5, do=0.5, tempo=1.15, wyjscie=0.15) + lup(
        Z2 if not gol else Z1, -4, do=0.5, tempo=1.25, wyjscie=0.15)
    if gol:  # nitki albo piłka rozrywają tytana na pudła
        return lista + lup(KR, 1, tempo=0.85, pan=0.15, nad=True) + [w(KR, "karton_rozpad", 2, cieplo=0.8, gora=0.6, wyjscie=0.5, pan=0.2)] + pudla([g(13.0) - x for x in (0.62, 0.45, 0.33, 0.15)], -8, tempo=1.2) + [
            w(g(12.85), "karton_glowa", 0, cieplo=0.9, gora=0.6, pan=P)]
    return lista + lup(Z3, -2, do=0.6, tempo=1.05, wyjscie=0.15) + pudla([SM + x for x in (0.0, 0.08, 0.16, 0.24)], -4, tempo=1.1, pan=0.15) + lup(SM2, 3, spod=-3, tempo=0.85, pan=0.15, nad=True) + [
        w(g(11.46), "pop", -6, tempo=0.8, pan=0.2), w(LAP + 0.14, "karton_tasma", -8, pan=0.25)] + zlapana()


def zwykla(gol):
    """Zwykły bramkarz przeciw strzelcowi ze skillem: bez okrzyku i bez magii, tylko rękawice."""
    lista = plansze(gol) + klasniecie(-5) + [
        w(K - 0.42, "wstawka_nazwa", -11, do=0.4, tempo=0.8, wyjscie=0.1, pan=P), w(K, "br_zlapana", 5, tempo=0.85, cieplo=1.0, gora=0.8, pan=0.1, nad=True),
        w(K, "br_uderzenie", 2, do=0.7, cieplo=1.0, gora=1.0, wyjscie=0.4, pan=0.1, nad=True), w(WAL, "br_zlapana", -5, tempo=1.1, cieplo=1.0, gora=0.6, pan=P), w(Z2 if not gol else Z1, "br_zlapana", -4, tempo=1.2, cieplo=1.0, gora=0.6, pan=P)]
    if gol:
        return lista + [w(KR, "kopniecie", -3, od=0.115, tempo=0.85, cieplo=1.0, gora=0.8, pan=0.15), w(G + 0.35, "br_upadek", -5, cieplo=0.7, pan=P)]
    return lista + [w(Z3, "br_zlapana", -3, tempo=1.0, cieplo=1.0, gora=0.6, pan=P), w(SM, "odbicie", 5, cieplo=0.8, gora=0.6, pan=0.15),
                    w(SM2 - 0.15, "wstawka_nazwa", 0, do=0.5, tempo=0.9, wyjscie=0.1, pan=P)] + zlapana()


STRZELCY = {"dzwiek": dzwiek_, "zycia": zycia, "smok": smok, "czas": czas, "klebek": klebek}
BRAMKARZE = {"twierdza": twierdza, "fala": fala, "tytan": tytan, "zwykla": zwykla}
KROTKIE = {  # do krótkiej sceny bez skilli i do strzelca bez skilla: same miauknięcia, zaczynają się po 0,15 s
    "miau": [w(0.15, "miau_b", 2, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, nad=True)],
    "miau_br": [w(0.15, "miau_b", 2, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, nad=True)]}


def skille(ktore=tuple(PLIKI)):
    """(strzelcy, bramkarze) z tych nagrań; skill, który jest w dwóch, bierze nowszą wersję"""
    import gra_nowe as N
    import gra_runda5 as R
    import gra_runda7 as S
    import gra_runda8 as O
    import gra_runda9 as M
    import gra_runda10 as T
    import gra_runda11 as X
    z = {1: (STRZELCY, BRAMKARZE), 2: (N.STRZELCY, N.BRAMKARZE), 3: (R.STRZELCY, R.BRAMKARZE), 4: ({**S.STRZELCY, **O.STRZELCY}, {**S.BRAMKARZE, **O.BRAMKARZE}), 5: ({**M.STRZELCY, **T.STRZELCY, **X.STRZELCY}, {**M.BRAMKARZE, **T.BRAMKARZE, **X.BRAMKARZE})}
    return tuple({n: f for k in sorted(ktore) for n, f in z[k][i].items()} for i in (0, 1))


@functools.cache
def glos_po():
    """strzał → chwila SCENY, w której okrzyk bramkarza rusza jako osobny kawałek gl_<obrona> (GLOS_PO w Dzwiek.luau)"""
    m = re.search(r"(?m)^local GLOS_PO = \{([^}]*)\}", DZWIEK.read_text(encoding="utf-8"))
    return {a: float(b) for a, b in re.findall(r"(\w+) = ([\d.]+)", m.group(1))}


def okrzyk_bramkarza(n):
    """sam okrzyk z toru bramkarza n, z tą samą obróbką i tak samo głośny; pierwsza sylaba od razu na początku. Między kopnięciem a uderzeniem jest na niego mniej miejsca niż w innych strzałach, więc dłuższe są o kilkanaście procent szybsze"""
    lista, wielkie, kon, cel = tory()[f"{n}_Gol"]
    x = miks.suma(14.0, lista, wielkie, przed=0.14, zejscie=0.07)[: int(kon * SR)]
    glosniej = 10 ** ((cel - miks.glosnosc_calosci(np.concatenate([x, np.zeros((SR, 2))]))) / 20)
    szybciej = 1.0
    for _ in range(2):
        y = miks.suma(14.0, [(t, d, db, {**o, "zwarcie": o.get("zwarcie", 1.0) * szybciej}) for t, d, db, o in lista if o.get("glos")], [])
        e = miks.obwiednia(y.mean(1), 0.02)
        i = np.flatnonzero(e > 0.08 * e.max())
        szybciej = min(1.15, max(1.0, (i[-1] - i[0]) / SR / 1.08))
        if szybciej == 1.0:
            break
    i = np.flatnonzero(e > 0.03 * e.max())
    y = y[max(0, i[0] - int(0.02 * SR)): i[-1] + int(0.06 * SR)] * glosniej
    b = int(0.12 * SR)  # pogłos ostatniej sylaby cichnie do zera
    y[-b:] *= (np.cos(np.linspace(0, np.pi, b)) / 2 + 0.5)[:, None]
    return miks.wyrownaj(np.concatenate([y, np.zeros((SR, 2))]), 0, SUFIT)[: len(y)]


def pliki_toru(n):
    """w których nagraniach leży tor, od najstarszego"""
    import pojedyncze
    if n.startswith("gl_"):
        return (5,)
    s = n.rsplit("_", 1)[0]
    w_ = tuple(k for k in PLIKI if n.endswith(("_Gol", "_Obrona")) and any(s in z for z in skille((k,))))
    return w_ or ((1,) if n in KROTKIE else (3,) if n in pojedyncze.TRZECIE else (4,) if n in pojedyncze.CZWARTE else (5,) if n in pojedyncze.PIATE else (2,))


def plik(n):
    """najnowsze nagranie, w którym leży tor"""
    return pliki_toru(n)[-1]


def tory(ktore=tuple(PLIKI)):
    """nazwa toru → (zdarzenia, wielkie uderzenia, sekunda końca, cel głośności LUFS); zdarzenia None: krótki dźwięk z pojedyncze.py"""
    import gra_nowe as N
    import gra_runda5 as R
    import gra_runda7 as S
    import gra_runda8 as O
    import gra_runda9 as M
    import gra_runda10 as T
    import gra_runda11 as X
    import pojedyncze
    strzelcy, bramkarze = skille(ktore)
    czwarte, wl4 = {**S.STRZELCY, **O.STRZELCY, **M.STRZELCY, **T.STRZELCY, **X.STRZELCY}, {**S.WIELKIE, **O.WIELKIE, **M.WIELKIE, **T.WIELKIE, **X.WIELKIE}  # skille z czwartego i piątego nagrania
    cele, final = {**R.CEL, **S.CEL, **O.CEL, **M.CEL, **T.CEL, **X.CEL}, {**R.FINAL, **S.FINAL, **O.FINAL, **M.FINAL, **T.FINAL, **X.FINAL}
    out = {}
    for wynik, gol in (("Obrona", False), ("Gol", True)):
        def uderzenia(c):  # przed napisem łagodniej: gol ma wybrzmieć
            return [(c(t), 0.12) for t in [3.10, 5.00, 6.12, 10.35] + ([10.92, 11.32] if gol else [11.00, 11.70])] + [(c(11.72 if gol else 12.02), 0.40)]
        wielkie = uderzenia(g)
        kon = 8.75 if not gol else 8.45
        for n, f in strzelcy.items():
            glosniej = {**PRZED_STRZALEM, **N.PRZED_STRZALEM, **R.PRZED_STRZALEM, **S.PRZED_STRZALEM, **O.PRZED_STRZALEM, **M.PRZED_STRZALEM, **T.PRZED_STRZALEM, **X.PRZED_STRZALEM}.get(n, 4)
            lista = [(t, d, db + (glosniej if t < U - 0.1 or o.get("koniec") and t <= U else 0) * (not o.get("glos")), o) for t, d, db, o in f(gol)]
            nowy = f is czwarte.get(n)  # tor z czwartego albo piątego nagrania, a nie jego starsza wersja
            wl = [x if isinstance(x, tuple) else (x, 0.12) for x in N.WIELKIE.get(n, []) + (wl4 if nowy else R.WIELKIE).get(n, lambda _: [])(gol)] if n in {**R.STRZELCY, **czwarte} else N.WIELKIE.get(n, [])
            c = zegar(final.get(n, 0.0) if gol else 0.0, wolne(n))
            dluzej = c(KONIEC_SCENY) - g(KONIEC_SCENY)
            konczy = kon if gol else {**N.KONIEC_OBRONY, **R.KONIEC_OBRONY, **({**S.KONIEC_OBRONY, **O.KONIEC_OBRONY, **M.KONIEC_OBRONY, **T.KONIEC_OBRONY, **X.KONIEC_OBRONY} if nowy else {})}.get(n, 6.10)
            out[f"{n}_{wynik}"] = (lista, sorted(uderzenia(c) + wl), round(konczy + dluzej, 2), cele.get(f"{n}_{wynik}", -19.0))
        for n, f in bramkarze.items():
            out[f"{n}_{wynik}"] = (f(gol), sorted(wielkie + wl4.get(n, lambda _: [])(gol)), kon, cele.get(f"{n}_{wynik}", -19.0))
    for n, lista in KROTKIE.items():
        out[n] = (lista, [], 1.6, None)
    for n in pojedyncze.NAZWY:
        out[n] = (None, [], 0, None)
    for n, f in skille()[1].items():  # same okrzyki bramkarzy (GLOS_PO)
        if any(o.get("glos") for *_, o in f(True)):
            out[f"gl_{n}"] = (None, [], 0, None)
    return {n: v for n, v in out.items() if set(pliki_toru(n)) & set(ktore)}


SUFIT = 10 ** (-3.5 / 20)  # dwa tory naraz: razem mieszczą się pod ogranicznikiem gry


def wav(n, ktory=None):
    """gotowy tor w podglad/; starsza wersja toru, który jest w dwóch nagraniach, ma numer nagrania w nazwie"""
    return TU / "podglad" / (f"gra_{n}.wav" if ktory in (None, plik(n)) else f"gra_{n}_{ktory}.wav")


def tor(n, ktory=None):
    lista, wielkie, kon, cel = tory((ktory or plik(n),))[n]
    if n.startswith("gl_"):
        y = okrzyk_bramkarza(n[3:])
    elif lista is None:
        import pojedyncze
        y = pojedyncze.zloz(n)
    else:
        D = 14.0  # zapas: ogony nie zawijają się na początek
        s = n.split("_")[0]
        pod = (U + 0.12, U + 1.45) if s in skille()[0] else None  # tu krzyczy bramkarz ze swojego toru
        if s in glos_po():  # a tu dopiero po kopnięciu; ma mało miejsca przed uderzeniem, więc reszta ustępuje mu bardziej
            po = zegar(0.0, wolne(s))(glos_po()[s])
            pod = (po + 0.05, po + 0.85)
        x = miks.suma(D, lista, wielkie, pod=pod, pod_glosem=0.45 if s in glos_po() else POD_GLOSEM, przed=0.14, zejscie=0.07)
        x = x[: int(kon * SR)]
        b = int(0.35 * SR)
        x[-b:] *= (np.cos(np.linspace(0, np.pi, b)) / 2 + 0.5)[:, None]
        if cel is not None:
            x *= 10 ** ((cel - miks.glosnosc_calosci(np.concatenate([x, np.zeros((SR, 2))]))) / 20)
        y = miks.wyrownaj(np.concatenate([x, np.zeros((SR, 2))]), 0, SUFIT)[: len(x)]
    with wave.open(str(wav(n, ktory)), "wb") as f:
        f.setnchannels(2), f.setsampwidth(2), f.setframerate(SR)
        f.writeframes((y * 32767).round().astype("<i2").tobytes())
    return n


def czytaj(n, ktory=None):
    with wave.open(str(wav(n, ktory))) as f:
        return np.frombuffer(f.readframes(f.getnframes()), "<i2").reshape(-1, 2) / 32768


def para(a, o, wynik):
    """Suma dwóch torów tak, jak gra je klient."""
    x, y = czytaj(f"{a}_{wynik}"), czytaj(f"{o}_{wynik}")
    if wolne(a):  # ten strzał zwalnia siłowanie: tor bramkarza milknie, a dalszy ciąg rusza tam, gdzie scena (`przeskocz` w Dzwiek.luau)
        c, juz = zegar(0.0, wolne(a)), 0.0
        for od, do, t in ((8.30, 9.35, 10.35), (10.62, 10.90, 10.92)):  # raz przed pęknięciem planszy, a gdy scena zwalnia jeszcze po nim, drugi raz
            ile = c(t) - g(t) - juz
            if ile >= 0.03:
                i, j = round(c(od) * SR), round(c(do) * SR)
                y, juz = np.concatenate([y[:i], np.zeros((j - i, 2)), y[j - round(ile * SR):]]), juz + ile
    z = np.zeros((max(len(x), len(y)), 2))
    z[: len(x)] += x
    z[: len(y)] += y
    return z


def sprawdz(tylko=()):
    strzelcy, bramkarze = skille()
    for a in strzelcy:
        for o in bramkarze:
            if tylko and not {a, o} & set(tylko):
                continue
            print(f"{a:7} {o:9}", "  ".join(f"{wy}: {miks.glosnosc_calosci(z):6.1f} LUFS, szczyt {20 * np.log10(abs(z).max()):5.1f} dB, ponad 0 dB {100 * (abs(z) > 1).mean():.3f}%"
                                           for wy in ("Obrona", "Gol") for z in [para(a, o, wy)]))


def uklad(dlugosci, dawne):
    """tor → próbka, od której leży w pliku. Tor, który ma tę samą długość co w `dawne` (spis poprzedniego pliku), zostaje na swoim miejscu.
    Inny idzie w pierwszą lukę, w której zmieści się z ciszą po obu stronach, a gdy takiej nie ma, za ostatni."""
    cisza = int(CISZA_PRZED * SR)
    miejsca = {n: round(od * SR) for n, (od, dl) in dawne.items() if n in dlugosci and round(dlugosci[n] / SR, 3) == dl}
    for n in dict.fromkeys([*dawne, *dlugosci]):
        if n in dlugosci and n not in miejsca:
            t = 0
            for od, m in sorted((od, m) for m, od in miejsca.items()):
                if od - t >= dlugosci[n] + 2 * cisza:
                    break
                t = od + dlugosci[m]
            miejsca[n] = t + cisza
    return dict(sorted(miejsca.items(), key=lambda x: x[1]))


def zloz(ktory):
    cel, spis = PLIKI[ktory]
    cel.parent.mkdir(parents=True, exist_ok=True)
    dlugosci = {}
    for n in tory((ktory,)):
        with wave.open(str(wav(n, ktory))) as f:
            dlugosci[n] = f.getnframes()
    od_probki = uklad(dlugosci, json.loads(spis.read_text(encoding="utf-8"))["tory"] if ktory in (4, 5) and spis.exists() else {})
    ile = max(od + dlugosci[n] for n, od in od_probki.items())
    dane = np.zeros((ile + int(CISZA_PRZED * SR), 2), "<i2")
    for n, od in od_probki.items():
        dane[od: od + dlugosci[n]] = (czytaj(n, ktory) * 32767).round()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(cel)], input=dane.tobytes(), check=True)
    miejsca = {n: [round(od / SR, 3), round(dlugosci[n] / SR, 3)] for n, od in od_probki.items()}
    wlasne = {n: {k: round(zegar(0.0, wolne(n))(t), 4) for k, t in CHWILE_SCENY.items()} for n in skille((ktory,))[0] if wolne(n)}  # te strzały mają własny zegar
    spis.write_text(json.dumps({"plik": f"assets/audio/arkusz/{cel.name}", "chwile_gry": {k: round(v, 4) for k, v in CHWILE.items()}, **({"chwile_wolno": wlasne} if wlasne else {}), "tory": miejsca}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"{cel.name}: {len(dane) / SR:.1f} s, {cel.stat().st_size / 1e6:.2f} MB")
    kod = DZWIEK.read_text(encoding="utf-8")
    nazwa_tabeli = {1: "TORY", 2: "TORY2", 3: "TORY3", 4: "TORY4", 5: "TORY5"}[ktory]
    tabela = "".join(f"\t{n} = {{ {od:g}, {dl:g} }},\n" for n, (od, dl) in miejsca.items())
    nowy, ile = re.subn(rf"(?m)^(local {nazwa_tabeli} = {{[^\n]*\n)(?:\t\w+ = .*\n)*}}", lambda m: m.group(1) + tabela + "}", kod)
    if ile != 1:
        sys.exit(f"W {DZWIEK.name} nie ma tabeli {nazwa_tabeli}; wpisz ręcznie:\n{tabela}")
    if nowy != kod:
        DZWIEK.write_text(nowy, encoding="utf-8", newline="\n")
    print(f"tabela {nazwa_tabeli} w {DZWIEK.name}: {'zmieniona' if nowy != kod else 'bez zmian'}, wpisów {len(miejsca)}")


def main():
    a = sys.argv[1:]
    if a[:1] == ["sprawdz"]:
        return sprawdz(a[1:])
    sys.path.insert(0, str(TU.parents[1] / "narzedzia"))
    import gdzie_luau  # noqa: F401  gdy ktoś gra, samo ustawia niski priorytet
    (TU / "podglad").mkdir(exist_ok=True)
    ktory = {"stare": 1, "drugie": 2, "trzecie": 3, "czwarte": 4}.get(a[0] if a else "", 5)
    if ktory != 5:
        a = a[1:]
    robic = [n for n in tory((ktory,)) if not a or n in a or n.rsplit("_", 1)[0] in a or not wav(n, ktory).exists()]
    zle = [x for x in a if not any(x in (n, n.rsplit("_", 1)[0]) for n in robic)]
    if zle:
        sys.exit(f"Nie ma takich torów w tym nagraniu ({ktory}): {', '.join(zle)}")
    with ProcessPoolExecutor(2) as pula:  # komputer bywa zajęty: gra, Studio, inni agenci
        list(pula.map(tor, robic, [ktory] * len(robic)))
    zloz(ktory)


if __name__ == "__main__":
    main()
