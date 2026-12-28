# -*- coding: utf-8 -*-
"""Muzyka pokazów za Robux: ROYAL ORB (sala tronowa) i strzał MIDAS PAW. Orkiestra to prawdziwe nagrania instrumentów (VSCO 2 CE i VCSL, licencja CC0), chór, wibrafon i dzwonki liczy synteza.py.

    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/krolewskie.py             # zapisuje oryginaly/krol_*.wav
    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/krolewskie.py tron8 brama # tylko wybrane

Tak jak z_filmu.py potrzebuje plików, które leżą tylko na tym komputerze (nagrania instrumentów i podejścia głosów w robocze/), dlatego gra.py samo tego nie liczy: gotowe krol_*.wav zostają w oryginaly/.
Chwile (sekundy od lądowania na tronie) są te same co w zrodla/klient/KulaKrolaCzas.luau: korona 0,50, gest 0,42 albo (od LEGENDARY) 0,92.
"""
import pathlib
import sys

import numpy as np
from scipy.io import wavfile

import synteza as Y
from z_filmu import NOWE, SR, W, _graj, _koniec, _uderz

TU = pathlib.Path(__file__).resolve().parent
KOCIOL_C, KOCIOL_G = 1.458, 1.0925  # kocioł z biblioteki brzmi na 89,7 Hz; tyle razy szybciej daje C3 i G2
JASNO, NISKO = Y.A_JASNO, Y.O_NISKO


def _pusty(dl):
    return np.zeros((int(dl * SR), 2))


def _akord(x, s, dl, sila, glosy, **o):
    """glosy: (instrument, głośność w dB, nuty); róg w bibliotece kończy się na C4, więc wyższe nuty gra oktawę niżej"""
    for co, db, nuty in glosy:
        for n in sorted({n - 12 if co.startswith("rogi") and n > 64 else n for n in nuty}):
            _graj(x, co, n, s, dl, db, sila, **o)


def _chor(x, s, dl, db, nuty, ziarno, formanty=JASNO, wejscie=0.05, gasnie=0.5):
    """chór: ten sam akord śpiewają dwie grupy, trochę inaczej rozstrojone, jedna z lewej, druga z prawej"""
    a = [(Y.midi(n), 0.8 if n < 60 else 1.0) for n in nuty]
    l, p = (Y.chor(a, dl, ziarno + k, wejscie=wejscie, formanty=formanty, gasnie=gasnie) for k in (0, 1))
    y = np.stack([l + 0.45 * p, p + 0.45 * l], 1)
    k = int(0.1 * SR)
    y *= 10 ** (db / 20) / np.sqrt(np.convolve((y ** 2).sum(1), np.ones(k) / k, "valid").max())
    i = int((s + 0.02) * SR)
    n = min(len(y), len(x) - i)
    x[i: i + n] += y[:n]


def _gliss(x, s, dl, nuty, db, co="harfa", rosnie=4, trwa=1.0):
    """harfa przebiega po nutach w dl sekund, coraz głośniej"""
    for i, n in enumerate(nuty):
        _graj(x, co, n, s + dl * i / max(1, len(nuty) - 1), trwa, db + rosnie * i / len(nuty), 0.7, wyl=0.4)


def _dzwonki(x, lista, wyl=0.6):
    """dzwonki orkiestrowe: (nuta, chwila, głośność)"""
    for n, s, db in lista:
        _graj(x, "glock", n, s, 1.1, db, wyl=wyl)


def _tremolo_kotla(x, od, do, db0, db1, tempo=KOCIOL_G, co=0.052):
    """tremolo kotłów narasta od db0 do db1"""
    n = max(2, int((do - od) / co))
    for i in range(n):
        _uderz(x, "kotly", od + (do - od) * i / n, db0 + (db1 - db0) * i / n, 0.8, 0.35, tempo=tempo * (1.0 if i % 2 else 1.004))


def _tutti(x, s, dl, db, bas, srodek, gora, sila=0.85, krotko=False, smyczki=True, akcent=0.0):
    """cała orkiestra na jednym akordzie; krotko: ucięte; akcent: tyle dB dołożone na sam początek długiego akordu (blacha staccato), żeby uderzał, a nie narastał"""
    if akcent:
        _tutti(x, s, 0.09, db + akcent, bas, srodek, gora, sila, True, smyczki)
    r = "_s" if krotko else ""
    o = dict(szybko=0.02, wyl=0.10) if krotko else dict(szybko=0.03, wyl=0.45)
    _akord(x, s, dl, sila, (("tuba" + r, db - 4, bas[:1]), ("puzony" + r, db - 4, bas[1:]), ("rogi" + r, db - 3, srodek), ("trabki" + r, db - 2, gora)), **o)
    if smyczki:
        _akord(x, s, dl, sila, (("wiolonczele" + r, db - 8, bas[:1]), ("altowki" + r, db - 8, srodek[:2]), ("skrzypce" + r, db - 6, [n if n > 78 else n + 12 for n in gora[-2:]])), **o)


# ------------------------------------------------------------------ ROYAL ORB: fanfary na tronie, coraz bogatsze z klasą
def tron3():
    """RARE: trzy ciepłe nuty G C E, na ostatniej otwiera się mały akord C-dur (harfa, dzwonki, pizzicato, rogi, skrzypce)"""
    x = _pusty(2.9)
    for i, (n, s) in enumerate(((67, 0.05), (72, 0.17), (76, 0.30))):
        for co, o, db in (("harfa", 0, -6), ("harfa", 12, -9), ("pizz", 0, -8), ("rogi_s", 0, -11), ("flet_s", 12, -13)):
            _graj(x, co, n + o, s, 0.9 if co == "harfa" else 0.16, db + i, 0.7, wyl=0.3)
        _dzwonki(x, [(n + 24, s, -13 + i)])
    _akord(x, 0.30, 0.85, 0.5, (("wiolonczele", -13, (48,)), ("altowki", -13, (55, 60)), ("rogi", -11, (60, 64, 67)), ("skrzypce", -11, (72, 76, 79))), szybko=0.05, wyl=0.7)
    _gliss(x, 0.30, 0.10, (48, 55, 60, 64, 67, 72), -13, rosnie=1)
    for n, s, db in ((79, 0.86, -12), (84, 0.98, -10)):  # „pim-pim” na do widzenia
        _graj(x, "pizz", n, s, 0.3, db, 0.5, wyl=0.2)
        _dzwonki(x, [(n + 12, s, db - 5)])
    return _koniec(x, 0.24, 1.4, 2.2, 1.0)


def tron4():
    """EPIC: cztery nuty G C E G, trąbki i kocioł, na szczycie pełny akord i krótkie „amen” (F-dur, C-dur)"""
    x = _pusty(3.2)
    for i, (n, s) in enumerate(((67, 0.04), (72, 0.14), (76, 0.24), (79, 0.36))):
        ost = i == 3
        for co, o, db in (("trabki" if ost else "trabki_s", 0, -5), ("rogi" if ost else "rogi_s", -12, -8), ("harfa", 0, -9), ("skrzypce_s", 12, -11)):
            _graj(x, co, n + o, s, 0.62 if ost and co != "harfa" else 0.10, db + 0.7 * i, 0.75, szybko=0.02, wyl=0.25 if ost else 0.06)
        _dzwonki(x, [(n + 17 if n == 79 else n + 24, s, -14 + i)])
    _uderz(x, "kotly", 0.36, -8, 0.9, 0.9, tempo=KOCIOL_C)
    _uderz(x, "talerze", 0.36, -17, 0.4, 1.2)
    _akord(x, 0.36, 0.60, 0.65, (("tuba", -11, (36,)), ("puzony", -10, (48, 55)), ("trabki", -9, (72, 76)), ("skrzypce", -10, (76, 79, 84)), ("altowki", -12, (60, 64))), szybko=0.03, wyl=0.25)
    for s, bas, srodek, gora in ((1.02, (41, 53), (57, 60, 65), (69, 72, 77)), (1.36, (36, 48), (55, 60, 64), (67, 72, 76))):  # amen: rogi i smyczki, już ciszej, bo zaczyna się gest
        _akord(x, s, 0.30 if s < 1.2 else 0.75, 0.5, (("wiolonczele", -13, bas), ("rogi", -12, srodek), ("altowki", -14, srodek[:2]), ("skrzypce", -12, gora)), szybko=0.05, wyl=0.25 if s < 1.2 else 0.8)
        _gliss(x, s, 0.12, (*srodek, *gora), -16, rosnie=1)
    return _koniec(x, 0.26, 1.5, 2.6, 1.1)


def tron5():
    """LEGENDARY: lądowanie to jeden akord całej blachy, trąbki w triolach biegną w górę i razem z koroną (0,50 s) wybucha C-dur; potem rogi odpowiadają F, G, C pod wyciem wilka"""
    x = _pusty(4.2)
    _tutti(x, 0.0, 0.10, -4, (36, 48, 55), (60, 64), (67, 72), krotko=True)
    _uderz(x, "olbrzym", 0.0, -7, 0.9, 0.7)
    for i, (n, d, s) in enumerate(((67, 64, 0.17), (72, 67, 0.26), (76, 72, 0.35), (79, 76, 0.43))):
        _akord(x, s, 0.055, 0.8, (("trabki_s", -5 + i, (n, d)), ("rogi_s", -10 + i, (d - 12,))), szybko=0.015, wyl=0.05)
        _uderz(x, "werbel", s, -17 + 1.5 * i, 0.4, 0.2)
    _tutti(x, 0.50, 0.55, 0, (36, 48, 55), (60, 64, 67), (76, 79, 84), sila=0.9, akcent=2)
    _uderz(x, "talerze", 0.50, -9, 0.75, 2.0)
    _uderz(x, "kotly", 0.50, -5, 0.9, 0.9, tempo=KOCIOL_C)
    _uderz(x, "olbrzym", 0.50, -6, 0.95, 1.0)
    _dzwonki(x, [(96, 0.50, -10), (91, 0.52, -13)])
    for s, dl, bas, srodek, gora, tr in ((1.12, 0.17, (41, 53), (57, 60, 65), (69, 72), 77), (1.32, 0.17, (43, 55), (59, 62, 67), (71, 74), 79), (1.52, 1.35, (36, 48), (60, 64, 67), (72, 76), 84)):  # odpowiedź: rogi i smyczki, trąbka z daleka
        ost = dl > 1
        _akord(x, s, dl, 0.6, (("puzony", -11, bas), ("rogi", -8, srodek), ("skrzypce", -10, (*gora, tr)), ("altowki", -13, srodek[:2])), szybko=0.03, wyl=0.9 if ost else 0.12)
        _graj(x, "trabki", tr - 12, s, dl, -12, 0.5, szybko=0.03, wyl=0.9 if ost else 0.1)
    _uderz(x, "kotly", 1.52, -13, 0.6, 0.9, tempo=KOCIOL_C)
    _gliss(x, 1.52, 0.35, (60, 64, 67, 72, 76, 79, 84, 88), -17, rosnie=3)
    return _koniec(x, 0.26, 1.7, 3.6, 1.5)


def tron6():
    """MYTHIC: gryf spada z hukiem, kotły biją tremolo, trąbki biegną w górę, a z koroną (0,50 s) cała orkiestra: C-dur, potem As, B i jeszcze raz C razem z drugim uderzeniem skrzydeł"""
    x = _pusty(4.9)
    _tutti(x, 0.0, 0.16, -2, (36, 43, 48), (55, 60), (67, 72), krotko=True)
    _uderz(x, "olbrzym", 0.0, -1, 0.99, 1.2)
    _uderz(x, "wielki", 0.0, -4, 0.99, 1.2)
    _uderz(x, "kotly", 0.0, -3, 0.9, 1.0, tempo=KOCIOL_C)
    _uderz(x, "china", 0.0, -15, 0.7, 1.0)
    _tremolo_kotla(x, 0.10, 0.49, -16, -7)
    for i, n in enumerate((67, 69, 71, 74)):
        _akord(x, 0.255 + 0.06 * i, 0.05, 0.85, (("trabki_s", -5 + i, (n,)), ("rogi_s", -9 + i, (n - 12,)), ("skrzypce_s", -9 + i, (n + 12,))), szybko=0.012, wyl=0.04)
    _tutti(x, 0.50, 0.46, 1, (36, 48, 55), (60, 64, 67), (76, 79, 84), sila=0.95, akcent=2)
    _uderz(x, "talerze", 0.50, -7, 0.99, 2.0)
    _uderz(x, "olbrzym", 0.50, -5, 0.99, 1.0)
    _uderz(x, "kotly", 0.50, -4, 0.9, 0.9, tempo=KOCIOL_C)
    _dzwonki(x, [(96, 0.50, -10), (100, 0.53, -13)])
    for s, dl, bas, srodek, gora in ((1.04, 0.40, (44, 56), (60, 63, 68), (72, 75, 80)), (1.50, 0.40, (46, 58), (62, 65, 70), (74, 77, 82)), (2.02, 1.10, (36, 48, 55), (60, 64, 67), (76, 79, 84))):
        ost = dl > 1
        _tutti(x, s, dl, -1 if ost else -4, bas, srodek, gora, sila=0.85, akcent=1.5)
        _uderz(x, "kotly", s, -6 if ost else -9, 0.9, 0.9, tempo=KOCIOL_C * {1.04: 0.794, 1.50: 0.891}.get(s, 1))
        for k, d in enumerate((0.14, 0.27)):
            if not ost:
                _uderz(x, "kotly", s + d, -13 + 2 * k, 0.8, 0.3, tempo=KOCIOL_C * {1.04: 0.794, 1.50: 0.891}[s])
    _uderz(x, "talerze", 2.02, -10, 0.75, 2.2)
    _uderz(x, "olbrzym", 2.02, -7, 0.9, 1.0)
    _dzwonki(x, [(91, 2.06, -14), (96, 2.12, -12), (100, 2.20, -14), (103, 2.30, -16)])
    return _koniec(x, 0.28, 1.9, 4.3, 1.7)


def tron7():
    """DIVINE: harfa wznosi się od lądowania, a z koroną (0,50 s) odzywa się cały chór: C, F, G i znów C, dokładnie z kopytami pegaza (2,02 s); wysoko dzwonki"""
    x = _pusty(5.5)
    _gliss(x, 0.0, 0.47, (48, 52, 55, 60, 62, 64, 67, 72, 74, 76, 79, 84, 86, 88, 91, 96), -14, rosnie=8, trwa=0.9)
    _chor(x, 0.0, 0.62, -13, (53, 57, 60, 65, 69), 1101, wejscie=0.35, gasnie=0.12)
    _akord(x, 0.02, 0.44, 0.5, (("skrzypce", -15, (77, 81)), ("altowki", -15, (65, 69)), ("wiolonczele", -13, (41, 53))), szybko=0.10, wyl=0.10)
    _uderz(x, "olbrzym_m", 0.0, -13, 0.5, 0.8)
    for s, dl, bas, srodek, gora, wys, db in ((0.50, 0.62, (36, 48, 55), (60, 64, 67), (72, 76, 79), 84, 0), (1.12, 0.42, (41, 53), (57, 60, 65), (69, 72, 77), 81, -2), (1.57, 0.42, (43, 55), (59, 62, 67), (71, 74, 79), 83, -1.5), (2.02, 2.6, (36, 48, 55), (60, 64, 67), (72, 76, 79), 84, 0)):
        ost = dl > 2
        _chor(x, s, dl + 0.10, db - 1, (*bas[1:], *srodek, *gora, wys), 1110 + int(100 * s), wejscie=0.035, gasnie=1.6 if ost else 0.13)
        o = dict(szybko=0.05, wyl=1.0 if ost else 0.12)
        _akord(x, s, 1.0 if ost else dl - 0.05, 0.65, (("tuba", db - 11, bas[:1]), ("puzony", db - 12, bas[1:]), ("rogi", db - 9, srodek), ("trabki", db - 9, gora[-2:]), ("skrzypce", db - 9, (gora[-1], wys)), ("wiolonczele", db - 11, bas[:1])), **o)
        if s == 0.50 or ost:
            _tutti(x, s, 0.09, -4, bas, srodek, gora[-2:], 0.8, True)
        _uderz(x, "kotly", s, db - (9 if s == 0.50 or ost else 14), 0.8, 0.9, tempo={36: KOCIOL_C, 41: KOCIOL_C * 0.667, 43: KOCIOL_G}[bas[0]])  # C, F, G
        _dzwonki(x, [(wys + 12, s, db - 11), (wys + 7 if wys == 84 else wys, s + 0.09, db - 15)])
        _gliss(x, s + 0.02, 0.30 if ost else 0.22, [n + 12 for n in (*srodek, *gora)], db - 16, rosnie=2)
    _uderz(x, "talerze", 0.50, -10, 0.75, 2.2)
    _uderz(x, "talerze", 2.02, -13, 0.5, 2.2)
    for k, n in enumerate((79, 84, 88, 91, 96, 100, 103, 108)):  # dzwonki idą do nieba
        _dzwonki(x, [(n, 2.36 + 0.13 * k, -14 - 0.7 * k)])
    return _koniec(x, 0.32, 2.2, 4.9, 2.2)


def tron8():
    """SECRET: najpierw ciemność (gong, chór „ooo” i blacha w c-moll, harfa C–Des jak lisie ognie), z koroną (0,50 s) As-dur, zaraz B-dur i z gestem lisicy (0,92 s) pełny triumf w C-dur;
    pod siedmioma dzwonkami akord stoi, a po nich jeszcze raz: G i najwyższe C"""
    x = _pusty(6.0)
    # ciemno
    _graj(x, Y.syn_gong()[: int(2.0 * SR)] * Y.zanik(2.0, 1.2), 60, 0.0, 2.0, -9)
    _uderz(x, "olbrzym", 0.0, -4, 0.99, 1.2)
    _uderz(x, "wielki", 0.0, -6, 0.99, 1.2)
    _uderz(x, "kotly", 0.0, -6, 0.9, 1.0, tempo=KOCIOL_C)
    _chor(x, 0.0, 0.64, -5, (36, 43, 48, 51, 55, 60, 63), 1201, NISKO, 0.03, 0.14)
    _akord(x, 0.0, 0.44, 0.8, (("tuba", -7, (36,)), ("puzony", -7, (43, 48, 51)), ("rogi", -9, (55, 60, 63)), ("wiolonczele", -11, (36, 48))), szybko=0.02, wyl=0.12)
    for n, s in ((84, 0.16), (85, 0.27), (84, 0.38)):
        _graj(x, "harfa", n, s, 0.5, -11, 0.7, wyl=0.2)
        _dzwonki(x, [(n + 12, s, -17)], 0.2)
    # świta
    for s, dl, bas, srodek, gora, db in ((0.50, 0.19, (44, 56), (60, 63, 68), (72, 75, 80), -5), (0.72, 0.17, (46, 58), (62, 65, 70), (74, 77, 82), -3)):
        _chor(x, s, dl + 0.09, db - 1, (*bas, *srodek, *gora), 1210 + int(100 * s), JASNO, 0.03, 0.09)
        _tutti(x, s, dl, db, bas, srodek, gora, sila=0.8)
    _tremolo_kotla(x, 0.50, 0.90, -17, -8)
    _gliss(x, 0.52, 0.38, (56, 60, 63, 68, 72, 75, 80, 82, 86, 89, 94), -15, rosnie=8, trwa=0.5)
    # triumf
    _chor(x, 0.92, 1.12, 0, (48, 55, 60, 64, 67, 72, 76, 79, 84), 1220, JASNO, 0.03, 0.16)
    _tutti(x, 0.92, 0.94, 1, (36, 48, 55), (60, 64, 67), (76, 79, 84), sila=0.95, akcent=2.5)
    _uderz(x, "talerze", 0.92, -6, 0.99, 2.0)
    _uderz(x, "olbrzym", 0.92, -4, 0.99, 1.1)
    _uderz(x, "kotly", 0.92, -4, 0.9, 1.0, tempo=KOCIOL_C)
    # i jeszcze raz, już po dzwonkach
    _tutti(x, 2.00, 0.10, -3, (43, 55), (59, 62, 67), (71, 74, 79), sila=0.85, krotko=True)
    _tutti(x, 2.17, 1.25, 0, (36, 48, 55), (60, 64, 67), (76, 79, 84), sila=0.9, akcent=2.5)
    _chor(x, 2.17, 2.7, 0, (48, 55, 60, 64, 67, 72, 76, 79, 84, 88), 1230, JASNO, 0.035, 1.8)
    _uderz(x, "talerze", 2.17, -8, 0.75, 2.4)
    _uderz(x, "olbrzym", 2.17, -6, 0.95, 1.1)
    _uderz(x, "kotly", 2.17, -5, 0.9, 1.0, tempo=KOCIOL_C)
    _dzwonki(x, [(96, 2.17, -10), (100, 2.24, -12), (103, 2.32, -13), (108, 2.42, -14)])
    _gliss(x, 2.50, 0.75, (84, 86, 88, 91, 93, 96, 98, 100), -17, rosnie=1)
    return _koniec(x, 0.30, 2.3, 5.4, 2.3)


# ------------------------------------------------------------------ szybkie kule: LEGENDARY i wyższa dostaje własną krótką fanfarę; stopnie F, G, As, B idą razem z klasami do C na tronie
def _duza(akcent, bas, srodek, gora, db=0):
    x = _pusty(1.7)
    for i, s in enumerate((0.05, 0.13)):
        _akord(x, s, 0.05, 0.8, (("trabki_s", akcent + i, (gora[0], gora[1])), ("rogi_s", akcent - 4 + i, srodek[:2])), szybko=0.012, wyl=0.05)
    _tutti(x, 0.23, 0.36, db, bas, srodek, gora, sila=0.8, akcent=2)
    _uderz(x, "olbrzym", 0.23, db - 8, 0.8, 0.7)
    _dzwonki(x, [(gora[-1] + 12, 0.23, db - 11)])
    return x


def duza5():
    """LEGENDARY: „ta-ta-taa” w F-dur"""
    return _koniec(_duza(-6, (41, 53), (57, 60, 65), (69, 72, 77)), 0.20, 1.2, 1.35, 0.6)


def duza6():
    """MYTHIC: to samo w G-dur z kotłami i talerzem"""
    x = _duza(-5, (43, 55), (59, 62, 67), (71, 74, 79), 1)
    _tremolo_kotla(x, 0.04, 0.22, -14, -8)
    _uderz(x, "kotly", 0.23, -6, 0.9, 0.7, tempo=KOCIOL_G)
    _uderz(x, "talerze", 0.23, -11, 0.6, 1.2)
    return _koniec(x, 0.22, 1.3, 1.4, 0.65)


def duza7():
    """DIVINE: As-dur, wchodzi chór i harfa"""
    x = _duza(-7, (44, 56), (60, 63, 68), (72, 75, 80), 0)
    _gliss(x, 0.02, 0.22, (56, 60, 63, 68, 72, 75, 80, 84), -13, rosnie=5, trwa=0.6)
    _chor(x, 0.21, 0.95, 0, (56, 60, 63, 68, 72, 75, 80, 84), 1301, JASNO, 0.03, 0.55)
    _uderz(x, "talerze", 0.23, -12, 0.6, 1.2)
    _dzwonki(x, [(96, 0.31, -13), (99, 0.39, -13), (104, 0.47, -13)])
    return _koniec(x, 0.26, 1.5, 1.45, 0.65)


def duza8():
    """SECRET: ciemne b-moll i zaraz jasne B-dur z chórem"""
    x = _pusty(1.8)
    _uderz(x, "olbrzym", 0.03, -5, 0.99, 0.9)
    _chor(x, 0.02, 0.30, -5, (34, 41, 46, 49, 53, 58), 1311, NISKO, 0.02, 0.09)
    _akord(x, 0.03, 0.17, 0.85, (("tuba_s", -7, (34,)), ("puzony_s", -6, (46, 53)), ("rogi_s", -7, (58, 61))), szybko=0.015, wyl=0.08)
    _tutti(x, 0.27, 0.42, 1, (34, 46, 53), (58, 62, 65), (74, 77, 82), sila=0.9, akcent=2)
    _chor(x, 0.26, 1.05, 0, (46, 53, 58, 62, 65, 70, 74, 77, 82), 1313, JASNO, 0.025, 0.6)
    _uderz(x, "talerze", 0.27, -10, 0.75, 1.3)
    _uderz(x, "kotly", 0.27, -7, 0.9, 0.7, tempo=KOCIOL_C * 0.891)
    _dzwonki(x, [(94, 0.27, -11), (98, 0.35, -13), (101, 0.43, -13), (106, 0.51, -14)])
    return _koniec(x, 0.26, 1.5, 1.5, 0.65)


def brama():
    """DIVINE, piąte uderzenie: niebo się otwiera, As-dur na harfie i w chórze rośnie z każdą chwilą (słychać tylko pierwszą trzecią, bo zaraz wszystko ucicha)"""
    x = _pusty(1.4)
    _gliss(x, 0.0, 0.26, (44, 51, 56, 60, 63, 68, 72, 75, 80, 84, 87, 92, 96), -10, rosnie=6, trwa=0.9)
    _chor(x, 0.0, 1.0, 0, (44, 51, 56, 60, 63, 68, 72, 75, 80), 1320, JASNO, 0.30, 0.35)
    _akord(x, 0.0, 0.75, 0.6, (("wiolonczele", -10, (44, 51)), ("altowki", -11, (60, 63)), ("skrzypce", -9, (68, 72, 75, 80)), ("rogi", -11, (56, 60))), szybko=0.16, wyl=0.3)
    _dzwonki(x, [(96, 0.10, -14), (99, 0.18, -13), (104, 0.26, -12)])
    return _koniec(x, 0.26, 1.6, 1.15, 0.4)


def grupa():
    """wszyscy razem na podium: „ta-da-DAAA” (G, G, C-dur) i małe dzwonki; okrzyk jest osobno"""
    x = _pusty(2.6)
    for s in (0.0, 0.15):
        _tutti(x, s, 0.07, -4, (43, 55), (59, 62, 65), (71, 74, 79), krotko=True)
        _uderz(x, "werbel", s, -14, 0.5, 0.2)
    _tutti(x, 0.32, 0.62, 0, (36, 48, 55), (60, 64, 67), (72, 79, 84), sila=0.85, akcent=2)
    _uderz(x, "talerze", 0.32, -10, 0.75, 1.6)
    _uderz(x, "olbrzym", 0.32, -7, 0.9, 0.8)
    _dzwonki(x, [(84, 0.32, -12), (88, 0.40, -12), (91, 0.48, -12), (96, 0.56, -11), (100, 0.70, -14), (103, 0.84, -15)])
    return _koniec(x, 0.24, 1.4, 2.0, 0.9)


def uklon():
    """pingwin się kłania: „ta” (0,70 s) i „da!” (0,84 s) na małej trąbce, pizzicato i dzwonku, C-dur"""
    x = _pusty(1.6)
    for s, nuty, dl, db in ((0.66, (67, 71, 74), 0.07, -5), (0.84, (67, 72, 76), 0.26, -2)):
        _akord(x, s, dl, 0.7, (("trabki_s" if dl < 0.1 else "trabki", db - 2, nuty), ("pizz", db - 5, [n + 12 for n in nuty]), ("wiolonczele_p", db - 5, (nuty[0] - 24,))), szybko=0.015, wyl=0.10)
        _dzwonki(x, [(nuty[-1] + 12, s, db - 10)], 0.3)
    return _koniec(x, 0.16, 1.0, 1.5, 0.4)


# ------------------------------------------------------------------ MIDAS PAW: królewska blacha w G i prawdziwy gong. Chwile w strzale liczy gra_runda9.py z planu sceny, tu sekunda 0 to pierwsze uderzenie
IDIO = "vcsl/Idiophones/Struck Idiophones/"


def _nagranie(x, plik, s, db, dl, wyl=0.3, **o):
    """pojedyncze nagranie z biblioteki (gong, dzwonki wietrzne, tamburyn); db: najgłośniejsze 100 ms, tak jak w _graj"""
    import muzyka_instrumenty as I
    y = I.plik(IDIO + plik, dl=dl, wyl=wyl, **o)
    k = int(0.1 * SR)
    y = y * 10 ** (db / 20) / np.sqrt(np.convolve((I.kwaga(y) ** 2).sum(1), np.ones(k) / k, "valid").max())
    i = int((s + 0.02) * SR)
    n = min(len(y), len(x) - i)
    x[i: i + n] += y[:n]


def _stopien(n, *nuty):
    return tuple(k + n for k in nuty)


def midas_akord():
    """opuszki na niebie to cztery krótkie nuty C D E Fis (co 0,07 s), a gdy złoto wypełnia całą łapę (0,29 s), wybucha G-dur całej orkiestry z chórem"""
    x = _pusty(2.0)
    for i, n in enumerate((72, 74, 76, 78)):
        _akord(x, 0.07 * i, 0.05, 0.85, (("trabki_s", -1 + i, (n,)), ("rogi_s", -4 + i, (n - 12,)), ("puzony_s", -7 + i, (n - 24,)), ("skrzypce_s", -4 + i, (n + 12,))), szybko=0.012, wyl=0.04)
    _tutti(x, 0.29, 0.38, 1, (43, 55), (59, 62, 67), (74, 79, 83), sila=0.95, akcent=2.5)
    _chor(x, 0.28, 0.95, -1, (43, 50, 55, 59, 62, 67, 71, 74, 79), 1401, JASNO, 0.03, 0.45)
    _uderz(x, "talerze", 0.29, -8, 0.99, 1.6)
    _uderz(x, "kotly", 0.29, -5, 0.9, 0.9, tempo=KOCIOL_G)
    _uderz(x, "olbrzym", 0.29, -6, 0.95, 1.0)
    _gliss(x, 0.29, 0.14, (55, 59, 62, 67, 71, 74, 79, 83, 86, 91), -13, rosnie=2, trwa=0.8)
    _dzwonki(x, [(91, 0.29, -10), (95, 0.34, -12), (98, 0.39, -13)])
    return _koniec(x, 0.28, 1.7, 1.75, 0.9)


def midas_pieczec():
    """pieczęć spada na obrońcę: prawdziwy wielki gong zestrojony na G, wszystkie bębny i blacha na pustej kwincie G–D"""
    x = _pusty(3.2)
    _nagranie(x, "Gong 1/gong_fff.wav", 0.0, 0, 3.0, 1.4, tempo=0.749)  # z C3 na G2
    _tutti(x, 0.0, 0.34, -3, (43, 50, 55), (62, 67), (67, 74, 79), sila=0.95, akcent=3)
    _chor(x, 0.0, 0.70, -7, (43, 50, 55, 62), 1411, NISKO, 0.02, 0.35)
    _uderz(x, "olbrzym", 0.0, -1, 0.99, 1.3)
    _uderz(x, "wielki", 0.0, -3, 0.99, 1.3)
    _uderz(x, "kotly", 0.0, -3, 0.95, 1.0, tempo=KOCIOL_G)
    _uderz(x, "china", 0.0, -12, 0.8, 1.2)
    return _koniec(x, 0.26, 1.7, 2.9, 1.5)


def _pchniecie(n, db=0.0, sila=0.85):
    """krótki akord durowy całej blachy, n półtonów nad G"""
    x = _pusty(1.1)
    _tutti(x, 0.0, 0.11, db, _stopien(n, 43, 55), _stopien(n, 59, 62, 67), _stopien(n, 71, 74, 79), sila=sila, krotko=True)
    _uderz(x, "kotly", 0.0, db - 4, 0.9, 0.5, tempo=KOCIOL_G * 2 ** (n / 12))
    _uderz(x, "olbrzym", 0.0, db - 7, 0.9, 0.5)
    return _koniec(x, 0.20, 1.1, 0.95, 0.5)


def midas_pch1():
    """cztery pchnięcia w siłowaniu, każde o ton wyżej: G, A, H, Cis"""
    return _pchniecie(0)


def midas_pch2():
    return _pchniecie(2)


def midas_pch3():
    return _pchniecie(4)


def midas_pch4():
    return _pchniecie(6)


def midas_zamach():
    """ostatni zamach (0,47 s): kotły, smyczki i blacha rosną na A7 i urywają się, zanim łapa pchnie"""
    dl = 0.47
    x = _pusty(0.70)
    _tremolo_kotla(x, 0.0, dl, -14, -4, tempo=KOCIOL_G * 1.1225)
    _akord(x, 0.0, dl, 0.85, (("tuba", -9, (45,)), ("puzony", -8, (45, 52)), ("rogi", -8, (55, 61, 64)), ("trabki", -7, (69, 73, 76)), ("skrzypce", -8, (79, 81, 85)), ("altowki", -10, (57, 61))), szybko=0.10, wyl=0.02)
    t = np.arange(len(x)) / SR - 0.02
    return x * (0.12 + 0.88 * np.clip(t / dl, 0, 1) ** 1.6)[:, None] * np.clip((dl - t) / 0.006, 0, 1)[:, None]


def midas_pch5():
    """ostatnie pchnięcie: D-dur całej orkiestry, talerze i chór"""
    x = _pusty(1.6)
    _tutti(x, 0.0, 0.26, 1, (38, 50, 57), (62, 66, 69), (74, 78, 81), sila=0.95, akcent=2)
    _chor(x, 0.0, 0.45, -3, (50, 57, 62, 66, 69, 74, 78, 81), 1421, JASNO, 0.02, 0.18)
    _uderz(x, "talerze", 0.0, -8, 0.99, 1.4)
    _uderz(x, "kotly", 0.0, -4, 0.95, 0.8, tempo=KOCIOL_G * 0.749)
    _uderz(x, "olbrzym", 0.0, -3, 0.99, 1.0)
    return _koniec(x, 0.22, 1.3, 1.35, 0.6)


def midas_gol():
    """gol: chór i smyczki rosną pod szronieniem (Es, od 0,20 s F), a razem z napisem GOAL! (0,40 s) pełna blacha w G-dur"""
    x = _pusty(1.9)
    for s, dl, bas, srodek, gora, db in ((0.0, 0.18, (39, 51), (58, 63, 67), (70, 75, 79), -8), (0.20, 0.18, (41, 53), (60, 65, 69), (72, 77, 81), -5)):
        _chor(x, s, dl + 0.09, db, (*bas[1:], *srodek, *gora), 1430 + int(100 * s), JASNO, 0.05, 0.08)
        _akord(x, s, dl, 0.6, (("wiolonczele", db - 4, bas), ("altowki", db - 4, srodek[:2]), ("skrzypce", db - 2, gora[-2:]), ("rogi", db - 3, srodek)), szybko=0.04, wyl=0.08)
    _tremolo_kotla(x, 0.0, 0.39, -20, -9)
    _tutti(x, 0.40, 0.42, 0, (43, 55), (59, 62, 67), (71, 74, 79), sila=0.9, akcent=2.5)
    _chor(x, 0.39, 0.62, -4, (55, 59, 62, 67, 71, 74, 79, 83), 1433, JASNO, 0.02, 0.25)
    _uderz(x, "talerze", 0.40, -9, 0.75, 1.3)
    _uderz(x, "kotly", 0.40, -5, 0.9, 0.8, tempo=KOCIOL_G)
    _uderz(x, "olbrzym", 0.40, -6, 0.9, 0.9)
    return _koniec(x, 0.24, 1.4, 1.6, 0.7)


def midas_final():
    """wszystko pęka w deszcz monet: największy G-dur tego strzału, chór, harfa i dzwonki biegną w górę; po 0,55 s robi się cicho i zostaje sam kwintowy cień, żeby było słychać monety"""
    x = _pusty(2.4)
    _tutti(x, 0.0, 0.44, 2, (43, 55), (59, 62, 67), (74, 79, 83), sila=0.95, akcent=2.5)
    _chor(x, 0.0, 1.05, 0, (43, 50, 55, 59, 62, 67, 71, 74, 79, 83), 1441, JASNO, 0.025, 0.65)
    _uderz(x, "talerze", 0.0, -6, 0.99, 1.8)
    _uderz(x, "kotly", 0.0, -4, 0.95, 1.0, tempo=KOCIOL_G)
    _uderz(x, "olbrzym", 0.0, -3, 0.99, 1.1)
    _gliss(x, 0.03, 0.34, (55, 59, 62, 67, 69, 71, 74, 79, 81, 83, 86, 91, 93, 95), -12, rosnie=3, trwa=0.7)
    _dzwonki(x, [(91, 0.0, -9), (95, 0.08, -11), (98, 0.16, -12), (103, 0.24, -12)])
    _akord(x, 0.30, 1.05, 0.35, (("skrzypce", -17, (74, 79, 86)), ("altowki", -19, (59, 62)), ("wiolonczele", -19, (43, 50))), szybko=0.15, wyl=0.5)
    return _koniec(x, 0.28, 1.8, 2.0, 1.1)


def midas_kling():
    """jedna moneta spada mu prosto na łapę: prawdziwa miseczka (dzwonek z Nepalu) na G6 i cichutkie pizzicato G z harfą"""
    x = _pusty(1.5)
    _nagranie(x, "Hand Bells, Nepalese/HB_1.wav", 0.0, -3, 1.3, 0.6, tempo=1.494)  # z C6 na G6
    _dzwonki(x, [(103, 0.0, -12)])
    _graj(x, "harfa", 79, 0.0, 0.9, -15, 0.5, wyl=0.5)
    _graj(x, "pizz", 67, 0.0, 0.4, -17, 0.5, wyl=0.2)
    return _koniec(x, 0.22, 1.4, 1.35, 0.6)


def midas_dzwonki():
    """złote kostki zlatują się do łapy: drzewko dzwonków orkiestrowych szybko w górę (0,24 s)"""
    x = _pusty(1.0)
    _nagranie(x, "Bell Tree/Stroke/BellTree_Stroke_3_Mid.wav", 0.0, -5, 0.24, 0.05, od=0.08, tempo=1.15)
    for i, n in enumerate((79, 83, 86, 88, 91, 95, 98)):
        _dzwonki(x, [(n, 0.034 * i, -10 + 0.8 * i)], 0.15)
    return _koniec(x, 0.16, 0.9, 0.85, 0.5)


def midas_szron():
    """siatka robi się złota: prawdziwe dzwonki wietrzne przejechane jednym ruchem (0,40 s), z drżeniem na końcu"""
    x = _pusty(1.5)
    _nagranie(x, "Mark Trees/Legacy/windchimes_fastAsc1.wav", 0.0, -4, 1.25, 0.8, od=0.06, tempo=1.05)
    return _koniec(x, 0.12, 1.0, 1.35, 0.8)


def midas_blaszki():
    """garść prawdziwych blaszek (tamburyn i talerzyki na palce): przykleja się do policzonych monet, żeby brzmiały jak metal, który ktoś nagrał"""
    x = _pusty(0.9)
    _nagranie(x, "Tambourine 1/Tamb1_Hit_v2_rr1_Mid.wav", 0.0, -5, 0.55, 0.2)
    _nagranie(x, "Finger Cymbals/Fing_Cymb.wav", 0.004, -8, 0.7, 0.4, od=0.036)
    y = Y.pasmo(x[:, 0], 1200, 16000), Y.pasmo(x[:, 1], 1200, 16000)  # w nagraniu talerzyków jest szum sali
    return _koniec(np.stack(y, 1), 0.10, 0.9, 0.8, 0.35)


def midas_ojej():
    """obrona: korona na oczach i mina zrzednie; fagot schodzi po półtonie H, B, A, a na koniec jedno skromne pizzicato G (chwile: 0 / 0,15 / 0,30 / 0,96 s)"""
    x = _pusty(1.9)
    for i, n in enumerate((59, 58, 57)):
        _akord(x, 0.15 * i, 0.10 if i < 2 else 0.24, 0.6, (("fagot", -5, (n - 12,)), ("fagot", -8, (n,))), szybko=0.02, wyl=0.06 if i < 2 else 0.15)
        _graj(x, "wiolonczele_p", n - 24, 0.15 * i, 0.25, -9, 0.6, wyl=0.1)
    _graj(x, "pizz", 67, 0.96, 0.4, -7, 0.5, wyl=0.2)
    _graj(x, "wiolonczele_p", 43, 0.96, 0.5, -7, 0.6, wyl=0.2)
    return _koniec(x, 0.16, 1.0, 1.7, 0.5)


# ------------------------------------------------------------------ głosy
def _maly(sciezka, od, do, wyzej):
    """mały głos: kawałek podejścia zagrany szybciej, czyli wyżej i z mniejszym gardłem"""
    y = W.wez(NOWE + sciezka, False)[int(od * SR): int(do * SR)]
    n = int(len(y) / wyzej)
    y = np.interp(np.arange(n) * wyzej, np.arange(len(y)), y)
    return W.brzegi(y / abs(y).max(), 0.006, 0.05)


def okrzyk():
    """wszystkie zwierzaki naraz: 「わーい！」, osiem małych głosów, każdy innej wysokości i trochę kiedy indziej"""
    x = _pusty(1.35)
    for k, (p, od, wyzej, s, g, pan) in enumerate((("hura1/001", 0.055, 1.00, 0.000, 1.0, -0.1), ("hura2/001", 0.065, 1.12, 0.020, 0.9, 0.5), ("hura4/001", 0.060, 1.26, 0.035, 0.8, -0.6), ("hura1/003", 0.055, 0.89, 0.030, 0.8, 0.2),
                                                   ("hura2/003", 0.065, 1.35, 0.055, 0.7, 0.8), ("hura4/003", 0.080, 1.06, 0.050, 0.7, -0.8), ("hura1/002", 0.055, 1.50, 0.075, 0.6, 0.35), ("hura2/002", 0.115, 0.94, 0.070, 0.6, -0.4))):
        y = _maly(p, od, od + 0.72, wyzej)
        i = int(s * SR)
        n = min(len(y), len(x) - i)
        a = (pan + 1) * np.pi / 4
        x[i: i + n] += g * y[:n, None] * np.array([np.cos(a), np.sin(a)])
    return _koniec(x, 0.10, 1.0, 1.3, 0.2)


def chichot():
    """lisica chichocze za łapką: 「うふふっ」, przerwa przed ostatnim oddechem skrócona"""
    a, b = _maly("lisa/001", 0.100, 0.600, 1.12), _maly("lisa/001", 0.755, 0.925, 1.12)
    x = np.zeros(int(0.68 * SR))
    x[: len(a)] += a
    i = len(a) - int(0.01 * SR)
    n = min(len(b), len(x) - i)
    x[i: i + n] += 0.5 * b[:n]
    return x


NAZWY = dict(tron3=tron3, tron4=tron4, tron5=tron5, tron6=tron6, tron7=tron7, tron8=tron8, duza5=duza5, duza6=duza6, duza7=duza7, duza8=duza8, brama=brama, grupa=grupa, uklon=uklon, okrzyk=okrzyk, chichot=chichot,
             midas_akord=midas_akord, midas_pieczec=midas_pieczec, midas_pch1=midas_pch1, midas_pch2=midas_pch2, midas_pch3=midas_pch3, midas_pch4=midas_pch4, midas_zamach=midas_zamach, midas_pch5=midas_pch5, midas_gol=midas_gol, midas_final=midas_final, midas_kling=midas_kling, midas_dzwonki=midas_dzwonki, midas_szron=midas_szron, midas_blaszki=midas_blaszki, midas_ojej=midas_ojej)

if __name__ == "__main__":
    for n in sys.argv[1:] or NAZWY:
        x = NAZWY[n]()
        x = 0.7 * x / abs(x).max()
        for k, y in ({"": x} if x.ndim == 1 else {"_l": x[:, 0], "_p": x[:, 1]}).items():  # lewa i prawa strona osobno, pojedyncze.py składa je z powrotem
            wavfile.write(str(TU / "oryginaly" / f"krol_{n}{k}.wav"), SR, (y * 32767).round().astype("<i2"))
        print(f"krol_{n}: {len(x) / SR:.2f} s", flush=True)
