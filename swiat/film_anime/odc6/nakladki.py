# -*- coding: utf-8 -*-
"""Odcinek 6, warstwa 2D: naloz(obraz, maska, f) → gotowa klatka. Składa ../zloz.py (ODC=6), czas co do klatki liczy scenariusz.py obok i nigdzie w grafice nie ma wpisanych klatek.
obraz: uint8 1920 × 1080 × 3 (RGB) albo None (sceny „tytul6”, „koniec6”), maska: ta sama wielkość (czerwony = krycie postaci, zielony = piłka i efekty, niebieski = kreska) albo None, f: klatka FILMU. Bez stanu między klatkami: każdą można policzyć osobno."""
import functools, sys
from nakladki_os import OS, Klatka
import nakladki_miejsca as M, nakladki_pismo as P, nakladki_rozmowa as R, nakladki_tusz as T
import odcinek
if odcinek.TU not in sys.path[:1]: sys.path.insert(0, odcinek.TU)  # pliki odcinka 6 przed plikami odcinka 1 o tych samych nazwach (nakladki_sceny, nakladki_koniec)
P.szum = T.szum = functools.lru_cache(maxsize=24)(P.szum.__wrapped__)  # pamięć: wspólne moduły trzymałyby na zawsze każdy policzony szum (po stu klatkach 1,5 GB w każdym procesie)
M.scena = functools.lru_cache(maxsize=1)(M.scena.__wrapped__)  # i każdą wczytaną scenę (do 200 MB); zostają tylko ostatnie, a obraz wychodzi ten sam
from nakladki_ciecia import po_cieciu  # noqa: E402
import nakladki_karta, nakladki_koniec, nakladki_okrzyk, nakladki_przeszlosc, nakladki_sceny, nakladki_tablica, nakladki_tytul, nakladki_zdania  # noqa: F401,E402,E401
ZATRZYMANE = {f: nakladki_koniec.P1 - 1 for f in nakladki_koniec.CZEKA}  # klatka filmu → klatka, z której bierze się obraz: tylko w częściach (CZESC=1 albo 2), pod kartą „PART 2” i „PART 3”
Klatka.POLE = (60, 200, 940, 1420)  # onomatopeje same trzymają się pola wolnego od przycisków TikToka
KOLEJKA = sorted(OS, key=lambda q: q[2])


def napisy(k):  # jak R.rysuj, tylko ogon napisu (po końcu głosu) zmiata też cięcie, którego nie ma w scenariuszu
    for w in R.kwestie():
        if w["od"] <= k.f < w["do"] and not po_cieciu(k.scena, w["koniec"] - 3, k.f): R.OSOBNE.get(w["id"], R.kwestia)(k, w)


def naloz(obraz, maska, f):
    g = ZATRZYMANE.get(f, f); k = Klatka(obraz, maska, g)  # na zatrzymanym obrazie grafika też stoi
    for od, do, _, fun in KOLEJKA:
        if od <= g < do: fun(k)
    if g == f: napisy(k)
    nakladki_koniec.karta_czesci(k, f); return k.ob
