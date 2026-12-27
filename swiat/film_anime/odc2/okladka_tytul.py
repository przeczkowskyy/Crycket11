# -*- coding: utf-8 -*-
"""Napisy na okładce odcinka 2: rysuj(obraz) → okładka. Woła je ../zloz.py okladka (ODC=2).
Profil TikToka pokazuje środkowe 3:4 (y 240–1680), a na dole tego wycinka kładzie liczbę wyświetleń: blok tytułu kończy się przed y 1620. Tytuł idzie jednym wierszem przez całą szerokość x 60–1020, żeby czytał się na miniaturze szerokiej na 200 px."""
import numpy as np
import nakladki_pismo as P
import scenariusz as SC
from nakladki_os import klocki
from nakladki_pismo import BIEL, H, TUSZ
LEWA, PRAWA = 60, 1020


def _wiersz(A, t, wys, y, styl, szer=None, wyzej=1.0):  # y: linia pisma; szer: rozciąga wiersz dokładnie na tyle
    o, l, dx, dy, sz = P.slowo(t, "anton", wys, styl, 3, 0.0, 0.045); s = 1 if szer is None else szer / sz
    for d in (o, l): P.wklej(A, d, LEWA + dx * s, y + dy * s * wyzej, s, s * wyzej, trzymaj=(0, 0))


def rysuj(A):
    OK = SC.OKLADKA; y = np.arange(H, dtype=np.float32)[:, None, None]; k = np.clip((y - 1235) / 190, 0, 1) ** 1.2 * 0.80 * (1 - 0.35 * np.clip((y - 1640) / 220, 0, 1)); A = np.clip(A * (1 - k) + np.float32(TUSZ) * k, 0, 255).astype(np.uint8)  # granatowy cień pod blokiem tytułu
    _wiersz(A, OK["numer"], 62, 1350, "czerw"); _wiersz(A, " ".join(OK["wiersze"]), 158, 1552, "bialy", PRAWA - LEWA, 1.14)
    d = klocki("SCORE ANIME GOALS FOR ANIMALS", "zloty", 3, False); P.wklej(A, d, (LEWA + PRAWA) / 2, 1594, (PRAWA - LEWA) / d.shape[1])
    for i, z in enumerate(OK["jp"]): m = P.zapas(P.znak_pedzlem(z, 118, 0.35, 21 + i, "syuku", 0.030), 16); P.wklej(A, P.zloz([(P.obwodka(m, 10, 3, 0.12), TUSZ), (m, BIEL)]), 972, 316 + 116 * i)  # pędzlem w dół prawego brzegu
    return A
