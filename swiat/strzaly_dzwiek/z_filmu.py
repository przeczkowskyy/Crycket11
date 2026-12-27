# -*- coding: utf-8 -*-
"""Dźwięki bohaterów wzięte z filmu (swiat/film_anime): śmiech Lady Eight, radosny pisk małego i temat małego rozwiązany w dur.

    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/z_filmu.py            # zapisuje oryginaly/film_*.wav
    PYTHONUTF8=1 python -B swiat/strzaly_dzwiek/z_filmu.py pisk       # tylko wybrane

Potrzebuje podejść głosów i nagrań instrumentów, które leżą tylko na tym komputerze (robocze/film_anime, robocze/film_anime2),
dlatego gra.py samo tego nie liczy: gotowe pliki film_*.wav zostają w oryginaly/. Skąd są i na jakiej licencji: oryginaly/film.txt.
"""
import os
import pathlib
import sys

import numpy as np
from scipy.io import wavfile

TU = pathlib.Path(__file__).resolve().parent
FILM = TU.parent / "film_anime"
sys.path.insert(0, str(FILM / "odc2"))
os.environ["ODC"] = "2"
import glosy as G  # noqa: E402  (odc2/glosy.py: aktor, śpiewanie, barwa postaci)

W, SR = G.W, G.R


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


def akord():
    """D E F i ciepły akord F-dur w 0,30 s (harfa, smyczki, róg, dzwonki), a na końcu brakująca nuta A: temat małego wreszcie dochodzi do domu"""
    import muzyka_instrumenty as I
    x = np.zeros((int(4.2 * SR), 2))

    def graj(co, nuta, s, dl, db, sila=0.6, **o):  # db: najgłośniejsze 100 ms tej nuty, tak jak słyszy ucho
        y, przed = I.zbior(co).nuta(nuta, dl, sila, **o)
        k = I.kwaga(y) ** 2
        n = int(0.1 * SR)
        k = np.convolve(k.sum(1), np.ones(n) / n, "valid").max() if len(k) > n else k.sum(1).mean()
        y = y * 10 ** (db / 20) / np.sqrt(k)
        i = int((s + 0.02 - przed) * SR)
        y = y[max(0, -i):]
        i = max(0, i)
        n = min(len(y), len(x) - i)
        x[i: i + n] += y[:n]

    for i, (nuta, s) in enumerate(((74, 0.0), (76, 0.15), (77, 0.30))):  # D E F: harfa, a dzwonki dwie oktawy wyżej
        graj("harfa", nuta, s, 1.8, -7 + i, 0.7, wyl=0.5)
        graj("glock", nuta + 24, s, 1.4, -13 + i, wyl=0.5)
    graj("harfa", 81, 0.62, 2.4, -3, 0.8, wyl=0.8)  # A: nuta, której temat w filmie szuka
    graj("glock", 93, 0.62, 2.2, -10, wyl=0.8)
    for i, nuta in enumerate((53, 60, 65, 69, 72, 77)):  # F-dur z harfy, od dołu
        graj("harfa", nuta, 0.30 + 0.022 * i, 2.6, -13, 0.6, wyl=0.8)
    for co, nuta, db in (("wiolonczele", 53, -17), ("altowki", 60, -16), ("altowki", 65, -15), ("skrzypce", 69, -13), ("skrzypce", 72, -13), ("skrzypce", 77, -13), ("skrzypce", 81, -14), ("rogi", 60, -18), ("rogi", 65, -18)):
        graj(co, nuta, 0.30, 1.7, db, 0.45, szybko=0.06, wyl=1.1)
    x = x + I.poglos(x, 0.30, 1.6)
    t = np.arange(len(x)) / SR
    return x * np.clip((3.4 - t) / 1.2, 0, 1)[:, None] ** 1.4


NAZWY = dict(smiech=smiech, pisk=pisk, akord=akord)

if __name__ == "__main__":
    for n in sys.argv[1:] or NAZWY:
        x = NAZWY[n]()
        x = 0.7 * x / abs(x).max()
        for k, y in {"": x} if x.ndim == 1 else {"_l": x[:, 0], "_p": x[:, 1]}.items():  # akord: lewa i prawa strona osobno, pojedyncze.py składa je z powrotem w stereo
            wavfile.write(str(TU / "oryginaly" / f"film_{n}{k}.wav"), SR, (y * 32767).round().astype("<i2"))
            print(f"film_{n}{k}.wav: {len(y) / SR:.2f} s")
