# -*- coding: utf-8 -*-
"""Napisy na okładce odcinka 3: rysuj(obraz) → okładka. Woła je ../zloz.py okladka (ODC=3).
Układ jak w odcinku 2, żeby okładki na profilu wyglądały na jedną serię: numer na czerwono, pod nim tytuł jednym wierszem przez x 60–1020, nazwa gry, japoński pędzlem w dół prawego brzegu. Profil TikToka pokazuje środkowe 3:4 (y 240–1680), a na dole kładzie liczbę wyświetleń: blok kończy się przed y 1620. „TWO” jest czerwone jak cyfra na wadze i czyta się na miniaturze szerokiej na 200 px."""
import nakladki_pismo as P
import scenariusz as SC
from nakladki_serial import LEWA, PRAWA, cien_okladki, slowo_okladki, stopka_okladki
WYS, ODST = 176, 62  # wysokość liter, odstęp między „JUST A” i „TWO”


def rysuj(A):
    OK = SC.OKLADKA; A = cien_okladki(A, 1185); a, b = OK["wiersze"]; s = (PRAWA - LEWA - ODST) / sum(P.szer_slowa(t, "anton", WYS, 0.045) for t in (a, b))
    slowo_okladki(A, OK["numer"], 76, LEWA, 1316, "czerw"); x = LEWA + slowo_okladki(A, a, WYS, LEWA, 1550, "bialy", s) + ODST; slowo_okladki(A, b, WYS, x, 1550, "czerw", s)
    stopka_okladki(A, OK["jp"]); return A
