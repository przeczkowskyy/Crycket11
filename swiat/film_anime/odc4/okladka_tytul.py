# -*- coding: utf-8 -*-
"""Napisy na okładce odcinka 4: rysuj(obraz) → okładka. Woła je ../zloz.py okladka (ODC=4). Układ serii: ../nakladki_serial.py; tytuł w dwóch wierszach, „SHORT” czerwone."""
import scenariusz as SC
from nakladki_serial import LEWA, cien_okladki, slowo_okladki, stopka_okladki


def rysuj(A):
    OK = SC.OKLADKA; A = cien_okladki(A, 1040); a, b = OK["wiersze"]
    slowo_okladki(A, OK["numer"], 70, LEWA, 1158, "czerw"); slowo_okladki(A, a, 178, LEWA, 1356, "bialy"); slowo_okladki(A, b, 178, LEWA, 1552, "czerw")
    stopka_okladki(A, OK["jp"]); return A
