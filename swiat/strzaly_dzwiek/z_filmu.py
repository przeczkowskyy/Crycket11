# -*- coding: utf-8 -*-
"""Dźwięki bohaterów wzięte z filmu (swiat/film_anime): głosy (śmiech Lady Eight, pisk małego, Big One, Nine the Fox, król kotów z Midas Paw, bracia z Red Thread) i ich tematy zagrane na prawdziwych instrumentach.

    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/z_filmu.py            # zapisuje oryginaly/film_*.wav
    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/z_filmu.py pisk       # tylko wybrane

Potrzebuje podejść głosów i nagrań instrumentów, które leżą tylko na tym komputerze (robocze/film_anime, film_anime2, film_anime4, dzwieki_nowe, bracia2),
dlatego gra.py samo tego nie liczy: gotowe pliki film_*.wav zostają w oryginaly/. Skąd są i na jakiej licencji: oryginaly/film.txt.
"""
import os
import pathlib
import sys

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

TU = pathlib.Path(__file__).resolve().parent
FILM = TU.parent / "film_anime"
sys.path.insert(0, str(FILM / "odc2"))
os.environ["ODC"] = "2"
import glosy as G  # noqa: E402  (odc2/glosy.py: aktor, śpiewanie, barwa postaci)

W, SR = G.W, G.R
NOWE = "../../dzwieki_nowe/glosy/"  # podejścia policzone do gry, tym samym modelem co film
ODC4 = "../../film_anime4/glosy_podejscia/"
BRACIA = "../../bracia2/glosy/"  # Red Thread: krzyczy rudy (głos kotka z filmu) i czarny (głos Siódemki); podejścia liczy robocze/bracia2/glosy/nagraj.py


def smiech():
    """„ohohoho”: temat małego od końca (A F E D); samogłoski otwierają się w 0,02 / 0,353 / 0,553 / 0,753 s"""
    x, _ = G.smiech("g04")
    return W.brzegi(x[int((0.1 - 0.02) * SR): int((0.1 + 1.02) * SR)], 0.004, 0.08)


def _pisk(p, od, do, dl, wys, gardlo, drzy=0.03):
    """kawałek okrzyku małego rozciągnięty do dl sekund; wys: (postęp 0–1, Hz) łamana, po której biegnie głos"""
    x = W.wez(p, False)[int(od * SR): int(do * SR)]
    u0, f0 = zip(*wys)

    def hz(u):
        f = np.exp(np.interp(u, u0, np.log(f0)))
        return f * (1 + drzy * np.sin(2 * np.pi * 11 * u * dl) * np.clip((u - 0.35) / 0.2, 0, 1))

    G.NAJW[0] = 1000
    y = W.psola(x, dl / (do - od), 1.0, gardlo, 0.0, hz=hz)
    return G.charakter("pingwin", y[: int(dl * SR)])


def pisk():
    """„pi-piii!”: krótkie „i” i drugie, które skacze w górę; z okrzyku 「えいっ」 z odcinka 1"""
    a = _pisk("../../film_anime/glosy_podejscia/g15p/003", 0.150, 0.270, 0.075, ((0, 760), (0.5, 1020), (1, 980)), 1.16)
    b = _pisk("../../film_anime/glosy_podejscia/g15p/003", 0.120, 0.330, 0.300, ((0, 820), (0.30, 1420), (0.62, 1380), (1, 1050)), 1.18)
    x = np.zeros(int(0.46 * SR))
    for y, s, g in ((a, 0.006, 0.7), (b, 0.112, 1.0)):
        y = W.brzegi(y, 0.005, 0.035)
        i = int(s * SR)
        x[i: i + len(y)] += g * y[: len(x) - i] / abs(y).max()
    return x


# ------------------------------------------------------------------ instrumenty
def _graj(x, co, nuta, s, dl, db, sila=0.6, **o):
    """dokłada nutę do x (stereo); s: chwila uderzenia; db: najgłośniejsze 100 ms tej nuty, tak jak słyszy ucho; co: nazwa zbioru z muzyka_instrumenty albo gotowy dźwięk (mono, policzony w synteza.py)"""
    import muzyka_instrumenty as I
    if isinstance(co, str):
        y, przed = I.zbior(co).nuta(nuta, dl, sila, **o)
    else:
        y, przed = np.stack([co, co], 1), 0.0
    k = I.kwaga(y) ** 2
    n = int(0.1 * SR)
    k = np.convolve(k.sum(1), np.ones(n) / n, "valid").max() if len(k) > n else k.sum(1).mean()
    y = y * 10 ** (db / 20) / np.sqrt(k)
    i = int((s + 0.02 - przed) * SR)
    y = y[max(0, -i):]
    i = max(0, i)
    n = min(len(y), len(x) - i)
    if n > 0:
        x[i: i + n] += y[:n]


def _uderz(x, co, s, db, sila=0.8, dl=1.0, **o):
    """bęben albo talerz bez wysokości"""
    import muzyka_instrumenty as I
    y = I.zbior(co).graj(sila, dl=dl, wyl=0.3 * dl, rr=0, **o)
    e = abs(y).max(1)
    y = y[int(np.argmax(e > 0.05 * e.max())):]
    n = int(0.1 * SR)
    k = np.convolve((I.kwaga(y) ** 2).sum(1), np.ones(n) / n, "valid").max()
    i, y = int((s + 0.02) * SR), y * 10 ** (db / 20) / np.sqrt(k)
    n = min(len(y), len(x) - i)
    x[i: i + n] += y[:n]


def _koniec(x, sala, rt, do, gasnie, wyk=1.4):
    """pogłos i wyciszenie: cisza w chwili do, gaśnie przez gasnie sekund"""
    import muzyka_instrumenty as I
    x = x + I.poglos(x, sala, rt)
    t = np.arange(len(x)) / SR
    return x * np.clip((do - t) / gasnie, 0, 1)[:, None] ** wyk


def akord():
    """D E F i ciepły akord F-dur w 0,30 s (harfa, smyczki, róg, dzwonki), a na końcu brakująca nuta A: temat małego wreszcie dochodzi do domu"""
    x = np.zeros((int(4.2 * SR), 2))
    for i, (nuta, s) in enumerate(((74, 0.0), (76, 0.15), (77, 0.30))):  # D E F: harfa, a dzwonki dwie oktawy wyżej
        _graj(x, "harfa", nuta, s, 1.8, -7 + i, 0.7, wyl=0.5)
        _graj(x, "glock", nuta + 24, s, 1.4, -13 + i, wyl=0.5)
    _graj(x, "harfa", 81, 0.62, 2.4, -3, 0.8, wyl=0.8)  # A: nuta, której temat w filmie szuka
    _graj(x, "glock", 93, 0.62, 2.2, -10, wyl=0.8)
    for i, nuta in enumerate((53, 60, 65, 69, 72, 77)):  # F-dur z harfy, od dołu
        _graj(x, "harfa", nuta, 0.30 + 0.022 * i, 2.6, -13, 0.6, wyl=0.8)
    for co, nuta, db in (("wiolonczele", 53, -17), ("altowki", 60, -16), ("altowki", 65, -15), ("skrzypce", 69, -13), ("skrzypce", 72, -13), ("skrzypce", 77, -13), ("skrzypce", 81, -14), ("rogi", 60, -18), ("rogi", 65, -18)):
        _graj(x, co, nuta, 0.30, 1.7, db, 0.45, szybko=0.06, wyl=1.1)
    return _koniec(x, 0.30, 1.6, 3.4, 1.2)


# ------------------------------------------------------------------ Big One: ogromny bramkarz z miękkim sercem
def _odcinki(x, czesci, ton, gardlo, chrypa, hz=None):
    """czesci: (od, do w sekundach nagrania, ile razy dłużej) → kawałek głosu o nowym rytmie, bez zmiany barwy"""
    a, b = czesci[0][0], czesci[-1][1]
    G.NAJW[0] = 620
    ile = lambda u: next((f for _, d, f in czesci if a + u * (b - a) < d), czesci[-1][2])  # noqa: E731
    return W.psola(x[int(a * SR): int(b * SR)], ile, ton, gardlo, chrypa, hz=hz)


def bo_lap():
    """「つかまえたっ！」: ŁAP, dwie rękawice i okrzyk (0,58 s); „ts” chowa się pod klaśnięciem"""
    x = _odcinki(W.wez(NOWE + "lapa/002", False), ((0.01, 0.12, 0.72), (0.12, 0.155, 0.3), (0.155, 0.505, 0.70), (0.505, 0.55, 0.5), (0.55, 0.795, 0.90)), 0.90, 0.84, 0.20)
    return W.brzegi(W.tnij(G.charakter("goryl", x), zapas=(0.003, 0.03)), 0.003, 0.04)


def bo_nie():
    """「動かねえ！」 z odcinka 4, przez zęby: niecałe pół sekundy, bo w 1,02 s aktu łapy już się zamykają"""
    x = _odcinki(W.wez(ODC4 + "g27a/006", False), ((0.765, 1.60, 0.565),), 0.90, 0.86, 0.13)
    return W.brzegi(W.tnij(G.charakter("goryl", x), zapas=(0.004, 0.02)), 0.004, 0.04)


def bo_huh():
    """„HUH” przy uderzeniu w pierś, na nucie C3: klient gra go trzy razy (A C D nad basem D F G)"""
    y, k = G.huss("goryl", "hgo/006", 0.690, 0.720, 0.815, 0.120, 130.8, 0.86, 0.25, 0.02)
    return W.brzegi(y[max(0, k - int(0.022 * SR)):], 0.002, 0.05)


def bo_broda():
    """„mmm…”: broda drży tak samo szybko jak na ekranie (7,3 raza na sekundę), a głos idzie w górę, bo zaraz pęknie"""
    dl = 0.42
    x = W.wez(NOWE + "drzyb/001", False)[int(0.115 * SR): int(0.545 * SR)]
    G.NAJW[0] = 620
    y = W.psola(x, dl / 0.43, 1.0, 0.88, 0.12, hz=lambda u: 131 * 2 ** (4.0 / 12 * u ** 1.5) * (1 + 0.075 * np.sin(2 * np.pi * 7.3 * dl * u)))
    y = G.charakter("goryl", y)
    t = np.arange(len(y)) / SR
    return W.brzegi(y * (0.62 + 0.38 * np.sin(2 * np.pi * 7.3 * t + 0.4)), 0.02, 0.05)


def bo_tuli():
    """「ぎゅーっ」: przytula bramkarza z całej siły (0,46 s)"""
    x = _odcinki(W.wez(NOWE + "tuli/003", False), ((0.175, 0.36, 0.80), (0.36, 0.92, 0.55)), 1.02, 0.88, 0.10)
    return W.brzegi(W.tnij(G.charakter("goryl", x), zapas=(0.003, 0.02)), 0.004, 0.10)


NUTY_SZLOCHU = ((0.0, 53), (0.08, 57), (0.21, 60), (0.45, 60), (0.51, 58), (0.74, 58), (0.81, 57), (0.92, 57), (1.0, 53))  # F A C … B … A F: płacze w tonacji drużyny, razem z akordami bo_final (zaczyna 0,24 s po nim)


def _placze(dl, od, do, nuty, drzy=0.055, ile=5.4):
    x = W.wez("gpb/002", False)[int(od * SR): int(do * SR)]
    u0, n0 = zip(*nuty)
    G.NAJW[0] = 620

    def hz(u):
        m = np.interp(u, u0, n0)
        return 440 * 2 ** ((m - 69) / 12) * (1 + drzy * np.clip((u - 0.12) / 0.2, 0, 1) * np.sin(2 * np.pi * ile * dl * u))

    y = G.charakter("goryl", W.psola(x, dl / (do - od), 1.0, 0.88, 0.12, hz=hz))
    t = np.arange(len(y)) / SR
    return y * (1 - 0.30 * np.clip(t / 0.35, 0, 1) * (0.5 + 0.5 * np.sin(2 * np.pi * ile * t)))


def bo_szloch():
    """「うおおーん」 z odcinka 2: ryczy ze szczęścia, na nutach akordu F-dur, a na końcu dwa małe chlipnięcia"""
    x = np.zeros(int(2.35 * SR))
    for s, y, g in ((0.0, _placze(1.50, 0.215, 1.80, NUTY_SZLOCHU), 1.0), (1.62, _placze(0.20, 0.30, 0.62, ((0, 58), (0.4, 62), (1, 60)), 0.02), 0.42), (1.92, _placze(0.26, 0.30, 0.75, ((0, 57), (0.35, 60), (1, 53)), 0.02), 0.34)):
        y = W.brzegi(y, 0.012, 0.09)
        i = int(s * SR)
        x[i: i + len(y)] += g * y[: len(x) - i] / abs(y).max()
    return x


def bo_nos():
    """w zagrodzie ociera łzy: krótkie, zawstydzone „mhm”"""
    x = _odcinki(W.wez(NOWE + "nos/002", False), ((0.035, 0.225, 0.75), (0.225, 0.33, 0.6), (0.33, 0.62, 0.8)), 0.92, 0.88, 0.10)
    return W.brzegi(W.tnij(G.charakter("goryl", x), zapas=(0.004, 0.02)), 0.006, 0.06)


def bo_bum():
    """pięść w pierś, a pod nią jego tuba, puzony i wielki bęben na F (klient gra D F G, tak zaczyna się jego marsz z odcinka 5)"""
    x = np.zeros((int(1.0 * SR), 2))
    _uderz(x, "olbrzym", 0.0, -4, 0.9, 0.7)
    for co, nuta, db in (("tuba_s", 41, -5), ("puzony_s", 41, -8), ("puzony_s", 53, -7), ("rogi_s", 60, -10)):
        _graj(x, co, nuta, 0.0, 0.30, db, 0.85, szybko=0.02, wyl=0.12)
    return _koniec(x, 0.16, 0.8, 0.85, 0.4)


def bo_dom():
    """tuli bramkarza: ciepłe B-dur, które rośnie od środka (róg, wiolonczele, harfa)"""
    x = np.zeros((int(1.3 * SR), 2))
    for i, nuta in enumerate((46, 53, 58, 62, 65, 70)):
        _graj(x, "harfa", nuta, 0.018 * i, 0.9, -9, 0.6, wyl=0.3)
    for co, nuta, db in (("wiolonczele", 46, -9), ("wiolonczele", 53, -9), ("altowki", 58, -9), ("altowki", 62, -8), ("rogi", 58, -8), ("rogi", 65, -9)):
        _graj(x, co, nuta, 0.0, 0.62, db, 0.5, szybko=0.05, wyl=0.35)
    return _koniec(x, 0.22, 1.2, 1.2, 0.5)


def bo_final():
    """jego motyw do końca: po trzech uderzeniach w pierś (D F G) marsz jeszcze raz mówi szybkie D F G i trafia w brakujące A, razem z napisem „250 GOALS!” (0,22 s); potem to samo miękko: B-dur i dom, F-dur"""
    x, a, b, c = np.zeros((int(4.4 * SR), 2)), 0.22, 0.98, 1.42
    for i, (nuta, s) in enumerate(((50, 0.0), (53, 0.073), (55, 0.147))):  # D F G: puzony, rogi i tuba krótko
        for co, o, db in (("puzony_s", 0, -8), ("rogi_s", 12, -8), ("tuba_s", -12, -11)):
            _graj(x, co, nuta + o, s, 0.062, db + 1.5 * i, 0.8, szybko=0.015, wyl=0.05)
        _graj(x, "glock", nuta + 36, s, 0.4, -14 + i, wyl=0.3)
    _uderz(x, "olbrzym", a, -5, 0.95, 1.1)
    _uderz(x, "talerze", a, -13, 0.5, 1.6)
    for co, nuta, db in (("tuba", 41, -8), ("puzony", 53, -8), ("puzony", 57, -8), ("puzony", 60, -9), ("rogi", 65, -6), ("rogi", 69, -4), ("trabki", 69, -9), ("skrzypce", 72, -9), ("skrzypce", 77, -9), ("skrzypce", 81, -8), ("altowki", 65, -10), ("wiolonczele", 48, -10)):  # A na wierzchu
        _graj(x, co, nuta, a, 0.66, db, 0.75, szybko=0.03, wyl=0.25)
    for i, nuta in enumerate((53, 57, 60, 65, 69, 72, 77, 81)):
        _graj(x, "harfa", nuta, a + 0.016 * i, 1.0, -12, 0.7, wyl=0.4)
    _graj(x, "glock", 93, a, 1.2, -12, wyl=0.5)
    for co, nuta, db in (("rogi", 58, -9), ("rogi", 62, -7), ("wiolonczele", 46, -9), ("wiolonczele", 53, -10), ("altowki", 58, -10), ("skrzypce", 65, -11), ("skrzypce", 70, -10)):  # echo: B-dur …
        _graj(x, co, nuta, b, 0.42, db - 4, 0.45, szybko=0.06, wyl=0.25)
    for co, nuta, db in (("rogi", 57, -10), ("rogi", 60, -8), ("rogi", 65, -7), ("tuba", 41, -13), ("wiolonczele", 41, -10), ("wiolonczele", 53, -10), ("altowki", 60, -10), ("skrzypce", 69, -10), ("skrzypce", 72, -11), ("skrzypce", 77, -11)):  # … i F-dur
        _graj(x, co, nuta, c, 1.15, db - 3, 0.42, szybko=0.07, wyl=1.0)
    for nuta, s, db in ((74, b, -11), (77, b + 0.20, -10), (76, b + 0.32, -12), (77, c, -9), (81, c + 0.24, -10), (84, c + 0.48, -12), (93, c + 0.76, -13)):  # harfa i dzwonki kończą zdanie
        _graj(x, "harfa", nuta, s, 1.2, db - 2, 0.6, wyl=0.6)
        _graj(x, "glock", nuta + 12, s, 1.2, db - 7, wyl=0.6)
    return _koniec(x, 0.26, 1.5, 3.55, 1.3)


# ------------------------------------------------------------------ Nine the Fox: chłodny elegant, wszystko zwala na ogon
def _lis(x):
    x = sosfilt(butter(2, 65, "high", fs=SR, output="sos"), x)
    return W.eq(W.scisnij(x / abs(x).max(), 0.22, 2.4), (100, 240, 2.5), (2400, 6500, 3))


def ni_hm():
    """「ふっ」: krótkie, zadowolone z siebie parsknięcie"""
    return W.brzegi(_lis(W.wez(NOWE + "hm/001", False)[int(0.112 * SR): int(0.262 * SR)]), 0.004, 0.04)


def ni_ogon():
    """「……尻尾が、勝手に。」 z odcinka 4: patrzy w bok i zwala na ogon"""
    return W.brzegi(_lis(W.wez(ODC4 + "g43a/007", False)[int(0.105 * SR): int(1.485 * SR)]), 0.006, 0.05)


def ni_akcent():
    """kapsuła na głowie i wielki strój: jeden dumny akord Des-dur blachy i wielki bęben"""
    x = np.zeros((int(1.7 * SR), 2))
    _uderz(x, "olbrzym", 0.0, -7, 0.85, 0.7)
    _uderz(x, "talerze", 0.0, -14, 0.4, 1.0)
    for co, nuta, db in (("tuba_s", 37, -8), ("puzony_s", 49, -7), ("puzony_s", 56, -7), ("rogi_s", 61, -7), ("trabki_s", 65, -7), ("trabki_s", 68, -6), ("trabki_s", 73, -7)):
        _graj(x, co, nuta, 0.0, 0.34, db, 0.85, szybko=0.02, wyl=0.22)
    for i, nuta in enumerate((61, 65, 68, 73, 77, 80, 85)):
        _graj(x, "harfa", nuta, 0.05 + 0.02 * i, 0.9, -13, 0.7, wyl=0.4)
    return _koniec(x, 0.22, 1.2, 1.5, 0.8)


def ni_dziewiec():
    """patrzy na swój numer: fortepian w Des-dur jak w cichych scenach filmu i dwie nuty skrzypiec, F i As (on jest szczęśliwy)"""
    x = np.zeros((int(1.4 * SR), 2))
    for i, nuta in enumerate((37, 49, 56, 65)):
        _graj(x, "steinway", nuta, 0.006 * i, 1.0, (-12, -9, -8, -8)[i], 0.35, wyl=0.3)
    for nuta, s, dl, db in ((77, 0.0, 0.24, -6), (80, 0.22, 0.75, -5)):
        _graj(x, "steinway", nuta, s, dl + 0.2, db, 0.4, wyl=0.3)
        _graj(x, "skrzypce", nuta, s, dl, db - 3, 0.4, szybko=0.05, wyl=0.25)
    return _koniec(x, 0.24, 1.3, 1.25, 0.5)


def ni_final():
    """jego motyw F Es C As, ale w tonacji drużyny: A G E C i ciepłe F-dur (wibrafon, pianino, róg, wiolonczele); na końcu nieśmiałe pizzicato C, F i dzwonek"""
    import synteza as Y
    x = np.zeros((int(3.9 * SR), 2))
    for nuta, s, dl, db in ((81, 0.0, 0.5, -3), (79, 0.10, 0.4, -3.5), (76, 0.167, 0.4, -3.5), (72, 0.233, 1.5, -3)):
        _graj(x, Y.wibrafon(Y.midi(nuta), dl, nuta), nuta, s, dl, db)
    for i, nuta in enumerate((41, 53, 57, 60, 64, 67)):  # F-dur z septymą i noną: tak gra elegant, który się rumieni
        _graj(x, Y.pianino(Y.midi(nuta), 1.6), nuta, 0.233 + 0.004 * i, 1.6, (-11, -11, -12, -12, -13, -13)[i])
    for co, nuta, db in (("rogi", 57, -14), ("wiolonczele", 41, -14), ("wiolonczele", 53, -14), ("altowki", 60, -15), ("skrzypce", 69, -15)):
        _graj(x, co, nuta, 0.25, 1.15, db, 0.4, szybko=0.07, wyl=0.5)
    _graj(x, "wiolonczele_p", 41, 0.233, 0.6, -9, 0.6, wyl=0.2)
    for nuta, s, db in ((72, 1.66, -9), (77, 1.84, -8)):  # „pling-plong”
        _graj(x, "pizz", nuta, s, 0.5, db, 0.5, wyl=0.2)
        _graj(x, "pizz", nuta - 12, s, 0.5, db - 4, 0.5, wyl=0.2)
    _graj(x, "wiolonczele_p", 53, 1.84, 0.6, -10, 0.6, wyl=0.2)
    _graj(x, "glock", 89, 2.06, 1.2, -13, wyl=0.5)
    _graj(x, Y.wibrafon(Y.midi(81), 1.1), 81, 2.06, 1.1, -12)
    return _koniec(x, 0.20, 1.3, 3.3, 1.0)


# ------------------------------------------------------------------ Midas Paw: król kotów, ten sam głos, który krzyczy nazwy innych strzałów
def _krol(podejscie, od, do, wej=0.003, wyj=0.03):
    """kawałek podejścia policzonego do gry"""
    return W.brzegi(W.wez(NOWE + podejscie, False)[int(od * SR): int(do * SR)], wej, wyj)


def mi_okrzyk():
    """「黄金の肉球！」 („złota poduszka łapy”); w 0,635 s kończy się 「黄金の」 i tam gra_runda9.py go rozcina: między słowami łapa dotyka piłki"""
    return _krol("midb/002", 0.207, 1.520)


def mi_smiech():
    """「にゃははっ！」: ląduje po golu i śmieje się jak ktoś, kto wszystko tak zaplanował (0,49 s)"""
    return _krol("midsa/001", 0.112, 0.600)


def mi_nya():
    """「にゃっ？」: w obronie ląduje na łapach i nie wie, co się stało"""
    return _krol("midn/002", 0.100, 0.372, 0.008)


def mi_au():
    """「ふぎゃっ！」: kawałek skorupy spada mu na koronę"""
    return _krol("mido/003", 0.036, 0.305, 0.004)


def mi_wzdech():
    """「はぁ……」: poprawia koronę i wzdycha"""
    return _krol("midw/002", 0.215, 0.545, 0.006, 0.06)


# ------------------------------------------------------------------ Red Thread: dwóch braci, dwa słowa. Na ekranie stoi „RED!!” i „THREAD!!”, więc krzyczą po angielsku, z japońskim akcentem
def _siodemka(x):  # barwa Siódemki z odcinka 6
    x = sosfilt(butter(2, 60, "high", fs=SR, output="sos"), x)
    return W.eq(W.scisnij(x / abs(x).max(), 0.2, 2.4), (90, 220, 2), (2000, 5200, 3.5))


def _zszyj(kawalki, k=0.005):
    x, n = kawalki[0], int(k * SR)
    for y in kawalki[1:]:
        q = np.linspace(0, 1, n)
        x = np.concatenate([x[:-n], x[-n:] * np.sqrt(1 - q) + y[:n] * np.sqrt(q), y[n:]])
    return x


def _wspolnie(p, granice, rytm):
    """okrzyk 「スレェッド！！」 ułożony w podany rytm, żeby dwa głosy krzyczały równo. granice: koniec „s”, koniec „u”, koniec „e”, wybuch „d”, koniec nagrania;
    rytm: ile sekund ma mieć „th”, „u”, „re”, cisza przed „d” i „d”. Syczenie i ciszę tylko się przycina, samogłoski zmieniają długość bez zmiany barwy"""
    x, (a, b, c, d, e) = W.wez(BRACIA + p, False), granice
    G.NAJW[0] = 900

    def glos(od, do, dl, zapas=0.02):
        f = dl / (do - od)
        return W.psola(x[int((od - zapas) * SR): int((do + zapas) * SR)], f, 1.0, 1.0, 0.0)[int(zapas * f * SR):][: int(dl * SR)]

    th = x[int((a - rytm[0]) * SR): int(a * SR)]
    return _zszyj([th * np.clip(np.arange(len(th)) / (0.03 * SR), 0, 1), glos(a, b, rytm[1]), glos(b, c, rytm[2]), x[int((d - rytm[3]) * SR): int(d * SR)], glos(d, e, rytm[4])])


def br_red():
    """„RED!!”: rudy, sam, z całej siły; cisza przed „d” skrócona, żeby słowo zmieściło się przed napięciem nitki"""
    x = W.wez(BRACIA + "r2/003", False)
    return W.brzegi(W.charakter("kotek", _zszyj([x[int(0.045 * SR): int(0.300 * SR)], x[int(0.370 * SR): int(0.540 * SR)]])), 0.004, 0.03)


def br_thread():
    """„THREAD!!”: obaj naraz, czarny na wierzchu. Równo 0,48 s: „th” wchodzi jeszcze w czerni, samogłoska z literami, a „d” kończy się przed kopnięciem"""
    rytm = (0.13, 0.050, 0.115, 0.075, 0.13)
    a, b = _siodemka(_wspolnie("t6/009", (0.155, 0.203, 0.300, 0.388, 0.540), rytm)), W.charakter("kotek", _wspolnie("k6/002", (0.150, 0.222, 0.330, 0.433, 0.560), rytm))
    n = min(len(a), len(b))
    x = a[:n] / np.sqrt((a[:n] ** 2).mean()) + 10 ** (-3 / 20) * b[:n] / np.sqrt((b[:n] ** 2).mean())
    return W.brzegi(x / abs(x).max(), 0.004, 0.03)


# ------------------------------------------------------------------ cztery strzały z 30.12.2026: ten sam strzelec, za każdym razem w innym humorze (podejścia liczy robocze/strzaly3/dzwiek/glosy/nagraj.py)
STRZALY3 = "../../strzaly3/dzwiek/glosy/"


def _strzelec(x, obecnosc=4.0):
    """wyrównane sylaby i trochę więcej spółgłosek, żeby słowa było słychać z głośnika telefonu"""
    x = sosfilt(butter(2, 100, "high", fs=SR, output="sos"), x)
    return W.eq(W.scisnij(x / abs(x).max(), 0.2, 2.6), (2200, 5500, obecnosc))


def _postac(x, ton=1.0, gardlo=1.0, chrypa=0.0, drzy=0.0, ile=6.0):
    """charakter bez zmiany tempa: ton (wyżej, niżej), gardło (mniejsza, większa głowa), chrypa, drżenie głosu ile razy na sekundę"""
    G.NAJW[0] = 1000
    dl = len(x) / SR
    return W.psola(x, 1.0, (lambda u: ton * (1 + drzy * np.sin(2 * np.pi * ile * dl * u))) if drzy else ton, gardlo, chrypa)[: len(x)]


def _slowa(x, *odcinki, odstep=0.02):
    """okrzyk rozcięty na słowa: odcinki (od, do) w sekundach podejścia, między nimi odstep ciszy, żeby gra_runda11.py mogła je położyć w różnych chwilach"""
    wyn = []
    for a, b in odcinki:
        wyn += [W.brzegi(x[int(a * SR): int(b * SR)], 0.004, 0.012), np.zeros(int(odstep * SR))]
    return np.concatenate(wyn)


def mh_okrzyk():
    """Magma Hammer, kowal o szerokiej piersi: „MAGMA” (0–0,40 s) i „HAMMER!!” (0,42–0,89 s); między słowami spada KLANG"""
    return _slowa(_strzelec(_postac(W.wez(STRZALY3 + "mhb/008", False), 0.90, 0.93, 0.05)), (0.185, 0.585), (0.565, 1.035))


def _sceny(plik, od, do, ton=0.94, gardlo=0.95, wyjscie=0.03):
    """głos kowala bez słów: ten sam charakter, co w okrzyku, tylko trochę lżejszy"""
    x = _postac(W.wez(STRZALY3 + plik, False), ton, gardlo)[int(od * SR): int(do * SR)]
    x = sosfilt(butter(2, 140, "high", fs=SR, output="sos"), x)
    return W.brzegi(x / abs(x).max(), 0.003, wyjscie)


def mh_smiech():
    """„he-heh!”: kowal zadowolony z siebie, dwie sylaby w 0,27 s (zaraz potem spada młot)"""
    return _sceny("mxh/004", 0.205, 0.485)


def mh_ulga():
    """„fuu…”: westchnienie ulgi, gdy młot przestaje drżeć"""
    return _sceny("mxf/002", 0.205, 0.56, 1.0, 1.0, 0.08)


def mh_mjau():
    """„MJAAAu!”: główka młotka spadła na łapę; ton leci w górę i wraca, jak w kreskówce"""
    return _sceny("mxa/004", 0.215, 0.63, 1.0, 0.97, 0.04)


def uf_okrzyk():
    """UFO Invasion, kosmita-amator: „U-F-O” (0–0,53 s) i „INVASION!!” (0,55–1,22 s); głos lekko faluje, a pod spodem idzie cichutki „blaszany” głos przybysza"""
    x = _postac(W.wez(STRZALY3 + "ufb/007", False), 1.06, 1.05, 0.0, 0.035, 7.0)
    t = np.arange(len(x)) / SR
    y = sosfilt(butter(2, (500, 4500), "band", fs=SR, output="sos"), x * np.sin(2 * np.pi * 57 * t))
    return _slowa(_strzelec(x + 0.35 * y), (0.19, 0.72), (0.77, 1.44))


def pl_okrzyk():
    """Saturn Slingshot, zachwycony astronom: „SATURN” (0–0,54 s) i „SLINGSHOT!!” (0,56–1,26 s)"""
    return _slowa(_strzelec(_postac(W.wez(STRZALY3 + "slb/008", False), 1.0, 1.0)), (0.20, 0.735), (0.725, 1.45))


def ry_okrzyk():
    """Pufferfish Panic, spanikowany nurek: „PUFFERFISH” (0–0,56 s) i „PANIC!!” (0,58–1,13 s); głos wyżej i drży"""
    return _slowa(_strzelec(_postac(W.wez(STRZALY3 + "pfb/003", False), 1.10, 1.05, 0.0, 0.03, 9.0)), (0.21, 0.77), (0.82, 1.37))


def _glos(plik, od, do, ton=1.0, gardlo=1.0, wyjscie=0.03, statek=0.0, tnij=140, chrypa=0.0):
    """głos w scenie bez słów; statek: ile blaszanego falowania (głos olbrzyma z maszyny)"""
    x = _postac(W.wez(STRZALY3 + plik, False), ton, gardlo, chrypa)[int(od * SR): int(do * SR)]
    if statek:
        t = np.arange(len(x)) / SR
        x = x * (1 + 0.25 * np.sin(2 * np.pi * 13 * t)) + statek * sosfilt(butter(2, (250, 3500), "band", fs=SR, output="sos"), x * np.sin(2 * np.pi * 61 * t))
    x = sosfilt(butter(2, tnij, "high", fs=SR, output="sos"), x)
    return W.brzegi(x / abs(x).max(), 0.003, wyjscie)


# UFO Invasion: kotek, statek-matka (ten sam głos niżej, z falowaniem) i mały kosmita. Pufferfish Panic: ryba. Saturn Slingshot: wielki Saturn, małe planety
SCENY = {
    "uf_wola": ("uxm/004", 0.10, 0.71), "uf_mru": ("uxn/002", 0.11, 0.37), "uf_wzdech": ("uxw/004", 0.205, 0.62, 1.0, 1.0, 0.08), "uf_mjau": ("uxn/001", 0.11, 0.30),
    "uf_ciagnie": ("uxi/001", 0.205, 0.61, 0.60, 0.70, 0.02, 0.35, 90), "uf_wdech": ("uxh/002", 0.21, 0.50, 0.8, 0.75, 0.01), "uf_ptu": ("uxp/003", 0.06, 0.22, 0.75, 0.80, 0.02, 0.2),
    "uf_ble": ("uxb/004", 0.09, 0.57, 0.62, 0.75, 0.04, 0.35, 90), "uf_hik": ("uxk/003", 0.02, 0.46, 0.62, 0.72, 0.02, 0.3, 90), "uf_nuci": ("uxf/002", 0.085, 1.04, 0.60, 0.72, 0.05, 0.3, 90),
    "uf_hmm": ("uxq/003", 0.0, 0.26, 1.35, 1.25), "uf_papa": ("uxy/002", 0.0, 0.70, 1.30, 1.25),
    "ry_mwep": ("rxm/002", 0.03, 0.42, 2.0, 1.35), "ry_hmf": ("rxh/002", 0.09, 0.37, 1.8, 1.35), "ry_burczy": ("rxg/001", 0.02, 0.66, 1.9, 1.35), "ry_mmm": ("rxn/002", 0.02, 0.70, 1.9, 1.30, 0.08),
    "ry_hik": ("uxk/001", 0.0, 0.27, 1.35, 1.20), "ry_hihi": ("rxi/002", 0.205, 0.50), "ry_wdech": ("uxh/002", 0.21, 0.52, 1.0, 1.0, 0.01), "ry_miaaa": ("uxm/003", 0.05, 0.86),
    "pl_chrapie": ("pxs/002", 0.205, 0.89, 0.80, 0.72, 0.06, 0.0, 70), "pl_mrr": ("pxq/001", 0.11, 0.61, 0.62, 0.70, 0.04, 0.0, 70), "pl_kreci": ("pxd/002", 0.205, 1.04, 0.55, 0.68, 0.06, 0.0, 70),
    "pl_hura": ("pxw/004", 0.05, 0.68, 1.7, 1.30), "pl_juhu": ("pxy/003", 0.05, 0.84), "pl_mruk": ("rxn/002", 0.24, 0.72, 1.4, 1.0, 0.10), "pl_wysilek": ("uxi/001", 0.205, 0.61, 0.55, 0.66, 0.02, 0.0, 70),
}
NAZWY = dict(smiech=smiech, pisk=pisk, akord=akord, bo_lap=bo_lap, bo_nie=bo_nie, bo_huh=bo_huh, bo_broda=bo_broda, bo_tuli=bo_tuli, bo_szloch=bo_szloch, bo_nos=bo_nos, bo_bum=bo_bum, bo_dom=bo_dom, bo_final=bo_final,
             ni_hm=ni_hm, ni_ogon=ni_ogon, ni_akcent=ni_akcent, ni_dziewiec=ni_dziewiec, ni_final=ni_final,
             mi_okrzyk=mi_okrzyk, mi_smiech=mi_smiech, mi_nya=mi_nya, mi_au=mi_au, mi_wzdech=mi_wzdech, br_red=br_red, br_thread=br_thread,
             mh_okrzyk=mh_okrzyk, mh_smiech=mh_smiech, mh_ulga=mh_ulga, mh_mjau=mh_mjau, uf_okrzyk=uf_okrzyk, pl_okrzyk=pl_okrzyk, ry_okrzyk=ry_okrzyk)
NAZWY.update({n: (lambda o=o: _glos(*o)) for n, o in SCENY.items()})

if __name__ == "__main__":
    for n in sys.argv[1:] or NAZWY:
        x = NAZWY[n]()
        x = 0.7 * x / abs(x).max()
        for k, y in ({"": x} if x.ndim == 1 else {"_l": x[:, 0], "_p": x[:, 1]}).items():  # orkiestra: lewa i prawa strona osobno, pojedyncze.py składa je z powrotem w stereo
            wavfile.write(str(TU / "oryginaly" / f"film_{n}{k}.wav"), SR, (y * 32767).round().astype("<i2"))
            print(f"film_{n}{k}.wav: {len(y) / SR:.2f} s")
