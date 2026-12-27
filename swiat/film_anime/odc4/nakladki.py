# -*- coding: utf-8 -*-
"""Odcinek 4, warstwa 2D: naloz(obraz, maska, f) → gotowa klatka. Składa ../zloz.py (ODC=4), czas co do klatki liczy scenariusz.py obok i nigdzie w grafice nie ma wpisanych klatek.
obraz: uint8 1920 × 1080 × 3 (RGB) albo None (scena „tytul4”), maska: ta sama wielkość (czerwony = krycie postaci, zielony = piłka i efekty, niebieski = kreska) albo None, f: klatka FILMU. Bez stanu między klatkami: każdą można policzyć osobno.
Kto co rysuje: ../nakladki_rozmowa.py (napisy rozmów z danych), nakladki_zdania.py (wyjątki od nich i dwa duże zdania), nakladki_tablica.py (tablica z klapkami: tytuł, przejście, wynik w rogu, koszulki), nakladki_sceny.py (podpisy postaci, kartki HANDBALL, miarka „1.00”, karta strzału), nakladki_koniec.py (pytanie do widza, logo, karta „PART 2”). Wspólne: ../nakladki_serial.py, ../nakladki_miejsca.py, ../nakladki_wspolne.py, ../nakladki_pismo.py, ../nakladki_tusz.py, ../nakladki_os.py."""
from nakladki_os import OS, Klatka
import nakladki_rozmowa as R
import nakladki_koniec, nakladki_sceny, nakladki_zdania  # noqa: F401,E401
ZATRZYMANE = {f: nakladki_koniec.P1 - 4 for f in range(nakladki_koniec.P1 - 3, nakladki_koniec.P1 + nakladki_koniec.STOI)} if nakladki_koniec.STOI else {}  # klatka filmu → klatka, z której bierze się obraz: koniec części 1 stoi pod kartą „PART 2”, a w trzech ostatnich klatkach szatni rodzice znikają już w świetle drzwi
Klatka.POLE = (60, 200, 940, 1420)  # onomatopeje same trzymają się pola wolnego od przycisków TikToka
KOLEJKA = sorted(OS, key=lambda q: q[2])


def naloz(obraz, maska, f):
    k = Klatka(obraz, maska, f)
    for od, do, _, fun in KOLEJKA:
        if od <= f < do and (f not in ZATRZYMANE or do == nakladki_koniec.P1 + nakladki_koniec.STOI): fun(k)
    if f not in ZATRZYMANE: R.rysuj(k)
    return k.ob
