# -*- coding: utf-8 -*-
"""Napisy na okładce odcinka 5: rysuj(obraz) → okładka. Woła je ../zloz.py okladka (ODC=5). Układ serii: ../nakladki_serial.py; tytuł w dwóch wierszach, „SEE YOU” czerwone, a oba „E” mają oczy, te same co na planszy tytułu."""
import cv2
import numpy as np
import scenariusz as SC
import nakladki_oczy as E
import nakladki_pismo as P
from nakladki_serial import LEWA, cien_okladki, slowo_okladki, stopka_okladki
from nakladki_zdania import _miejsca_e
WYS, LINIE, CZYJE = 178, (1356, 1552), "siodemka"


def rysuj(A):
    OK = SC.OKLADKA; A = cien_okladki(A, 1040); a, b = OK["wiersze"]
    slowo_okladki(A, OK["numer"], 70, LEWA, 1158, "czerw"); slowo_okladki(A, a, WYS, LEWA, LINIE[0], "bialy"); slowo_okladki(A, b, WYS, LEWA, LINIE[1], "czerw")
    for x, bok in zip(_miejsca_e(b, WYS, 0.045)[:2], (1, -1)):  # oko z ciemną obwódką w schodkach stoi na środkowej kresce litery, więc „SEE” dalej się czyta
        d = E.oko(CZYJE, 7.4, bok, 1.0, 0.0, 0.0); m = cv2.dilate(cv2.copyMakeBorder(d[..., 3], 14, 14, 14, 14, cv2.BORDER_CONSTANT), np.ones((15, 15), np.uint8))
        for q in (P.zloz([(m, (14, 8, 30))]), d): P.wklej(A, q, LEWA + x, LINIE[1] - WYS / 2)
    stopka_okladki(A, OK["jp"]); return A
