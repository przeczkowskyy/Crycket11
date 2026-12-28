# -*- coding: utf-8 -*-
"""Odcinek 5, warstwa 2D: naloz(obraz, maska, f) → gotowa klatka. Składa ../zloz.py (ODC=5), czas co do klatki liczy scenariusz.py obok i nigdzie w grafice nie ma wpisanych klatek.
obraz: uint8 1920 × 1080 × 3 (RGB) albo None (scena „tytul5”), maska: ta sama wielkość (czerwony = krycie postaci, zielony = piłka i efekty, niebieski = kreska) albo None, f: klatka FILMU. Bez stanu między klatkami: każdą można policzyć osobno."""
import sys
from nakladki_os import OS, Klatka
import nakladki_rozmowa as R
import chwile, odcinek  # noqa: F401,E401
sys.path.insert(0, odcinek.TU)  # chwile.py stawia na początku ścieżki folder serii, a tam leżą pliki odcinka 1 o tych samych nazwach (nakladki_sceny, nakladki_koniec)
from nakladki_ciecia import po_cieciu  # noqa: E402
import scenariusz as SC  # noqa: E402
import nakladki_koniec, nakladki_pojedynki, nakladki_sceny, nakladki_tablica, nakladki_tytul, nakladki_zdania  # noqa: F401,E402,E401
KONIEC1 = nakladki_koniec.P1 + nakladki_koniec.STOI  # koniec części 1 razem z kartą „PART 2”
CZEKA = range(nakladki_koniec.P1, KONIEC1)  # w całym filmie puste
KOSZULKA = SC.ZD["koszulka3"] + 4  # czerwona trójka spada na smoka i co klatkę zmienia pół ćwiartki kadru; bez tej jednej zmiany czerwień nie miga częściej niż 3 razy na sekundę
ZATRZYMANE = {KOSZULKA: KOSZULKA - 1, **{f: nakladki_koniec.P1 - 1 for f in CZEKA}}  # klatka filmu → klatka, z której bierze się obraz
Klatka.POLE = (60, 200, 940, 1420)  # onomatopeje same trzymają się pola wolnego od przycisków TikToka
KOLEJKA = sorted(OS, key=lambda q: q[2])


def napisy(k):  # jak R.rysuj, tylko ogon napisu (po końcu głosu) zmiata też cięcie, którego nie ma w scenariuszu
    for w in R.kwestie():
        if w["od"] <= k.f < w["do"] and not po_cieciu(k.scena, w["koniec"] - 3, k.f): R.OSOBNE.get(w["id"], R.kwestia)(k, w)


def naloz(obraz, maska, f):
    k = Klatka(obraz, maska, f)
    for od, do, _, fun in KOLEJKA:
        if od <= f < do and (f not in CZEKA or do == KONIEC1): fun(k)
    if f not in CZEKA: napisy(k)
    return k.ob
