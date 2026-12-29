# -*- coding: utf-8 -*-
"""Napisy na okładce odcinka 6: rysuj(obraz) → okładka. Woła je ../zloz.py okladka (ODC=6). Układ serii: ../nakladki_serial.py; tytuł w dwóch wierszach, „PASS” czerwone.
Zza ostatniego S wychodzi czerwona nitka i urywa się; z prawej brzegu dochodzi do niej druga połowa, wyblakła. Między nimi przerwa: ostatnie podanie (ten sam znak co na karcie końcowej, nakladki_koniec.py).
Obraz: twarze braci na y 260–1060, od y 1080 w dół jest tytuł; po prawej (x 910–1035, y 260–800) japoński tytuł pędzlem."""
import nakladki_nitka as N
import nakladki_pismo as P
import scenariusz as SC
from nakladki_koniec import WYBLAKLA
from nakladki_serial import LEWA, cien_okladki, slowo_okladki, stopka_okladki
WYS, LINIE = 178, (1356, 1552)


def rysuj(A):
    OK = SC.OKLADKA; A = cien_okladki(A, 1040); a, b = OK["wiersze"]; x = LEWA + P.szer_slowa(b, "anton", WYS, 0.045); y = LINIE[1] - 72
    lewa = [(x - 90, y + 34), (x + 6, y + 14), (x + 86, y - 26), (x + 168, y - 6), (x + 226, y + 26)]; prawa = [(1150, y - 40), (1064, y - 24), (984, y + 14), (x + 372, y - 4)]
    N.rysuj_nitki(A, [dict(pkt=prawa, gr=30)] + N.strzepy(*prawa[-1], 164, 30, 4, dl=2.5), barwy=WYBLAKLA, ob=8.0); N.rysuj_nitki(A, [dict(pkt=lewa, gr=30)] + N.strzepy(*lewa[-1], -30, 30, 2, dl=2.5), ob=8.0)
    slowo_okladki(A, OK["numer"], 70, LEWA, 1158, "czerw"); slowo_okladki(A, a, WYS, LEWA, LINIE[0], "bialy"); slowo_okladki(A, b, WYS, LEWA, LINIE[1], "czerw"); stopka_okladki(A, OK["jp"]); return A
