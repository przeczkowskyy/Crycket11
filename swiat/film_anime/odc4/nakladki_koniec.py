# -*- coding: utf-8 -*-
"""Odcinek 4, zakończenia. Scena „cien4”, zdjęcie drużyny: logo gry i pytanie do widza „WHO GETS 3 AND 7?”, w którym zamiast cyfr wiszą dwie koszulki-cienie. Zostaje do cięcia; ostatni kadr (zaćmienie) jest bez napisów, bo film się zapętla.
Karta końcowa części 1 („PART 2 →”): tylko ze zmienną CZESC=1. Obraz z końca sceny „szatnia” stoi jeszcze STOI klatek (która klatka: ZATRZYMANE w nakladki.py), a karta w tym czasie żyje dalej."""
import math, os
import scenariusz as SC
from nakladki_pismo import pam, wklej
from nakladki_os import hop, od_do, zwalnia
from nakladki_serial import karta_czesci, logo_gry, uderzaja, ujecie
from nakladki_tablica import koszulka
from nakladki_wspolne import japonski
ZDJ = ujecie("cien4", 1); PYT = max(ZDJ[0], SC.ZD["zdjecie4"]) + 5  # błysk aparatu, potem pytanie
STOI = 24 if os.environ.get("CZESC") == "1" else 0; P1 = SC.POLOWA


@pam
def _cien(nr): return koszulka(nr, 236, (58, 48, 116), (38, 31, 84), (255, 214, 84), (206, 196, 255))


SLOWA = ((0, "WHO", 72, 1172, 104, "bialy"), (2, "GETS", 0, 1172, 104, "bialy"), (8, "AND", 344, 1342, 96, "bialy"), (15, "?", 806, 1358, 150, "czerw"))


@od_do(PYT, ZDJ[1], 5)
def pytanie(k):
    e = k.f - PYT; kr = k.wyj(ZDJ[1], 4); uderzaja(k, SLOWA, PYT, kr)
    for nr, x, od in (("3", 196, 5), ("7", 664, 11)):
        q = e - od
        if q >= 0: wklej(k.ob, _cien(nr), x, 1298, hop(q, 0.5) * (1 + 0.025 * math.sin(0.30 * q)), kat=3.0 * math.sin(0.22 * q + (nr == "7")), kryje=kr, trzymaj=(0.5, 0.5))
    if e >= 3: wklej(k.ob, japonski("3番と7番は、誰？", "mincho", 40, "poziom", 1 + int((e - 3) * 0.9), 0.62), 72, 1026, kryje=kr, trzymaj=(0, 0.5))


@od_do(ZDJ[0] + 6, ZDJ[1], 4)
def logo(k):  # na trybunach nad gorylem, obok tabliczki „7”
    e = k.f - ZDJ[0] - 6; wklej(k.ob, logo_gry(370), 264, 310 - 14 * (1 - zwalnia((e + 1) / 9)), kryje=min(1, (e + 1) / 6) * k.wyj(ZDJ[1], 4))


if STOI:
    OD1 = P1 - 8  # przedtem mama i tata muszą zdążyć położyć się na brzuchach
    od_do(OD1, P1 + STOI, 5)(lambda k: karta_czesci(k, k.f - OD1, -470))  # u góry, w bieli drzwi: na dole zostają mały i jego rodzice
