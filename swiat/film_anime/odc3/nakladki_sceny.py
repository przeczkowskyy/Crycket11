# -*- coding: utf-8 -*-
"""Odcinek 3: podpisy nowych postaci przy pierwszym wejściu (urzędnik, Dziewiątka) i kilka efektów malowanych ręką: kreski przy pięści w ladę, łuki „ping” wokół znaku ×, złote linie w finale. W scenach smutnych (szalik, cisza, pagorek, wspomnienie, jedenascie) nie ma nic.
Klatki pochodzą ze zdarzeń w scenariusz.py, miejsca na kadrze z policzonych scen (nakladki_miejsca.py)."""
import math
import cv2
import numpy as np
import scenariusz as SC
from nakladki_pismo import BIEL, H, TUSZ, W
from nakladki_miejsca import gdzie
from nakladki_os import los, od_do, zwalnia
from nakladki_serial import podpis, ujecie
from nakladki_wspolne import kreski, skup
Z = SC.ZD


# ------------------------------------------------------------------ podpisy postaci
KLERK, NINE = ujecie("waga", 2), ujecie("dziewiec", 1)


@od_do(KLERK[0] + 5, min(KLERK[1], KLERK[0] + 68), 5)
def urzednik(k): podpis(k, KLERK[0] + 5, min(KLERK[1], KLERK[0] + 68), 84, 690, (("THE", 44), ("CLERK", 62)), "teg", "p_druk", "受付係", barwa=(222, 34, 48))  # obok jego twarzy, bo nad nim wisi tablica „MIN. POWER 100”


NINE_DO = min(NINE[1], Z["ogony"] + 70)  # potem korona dojeżdża do napisu


@od_do(Z["ogony"] + 6, NINE_DO, 5)
def dziewiatka(k): podpis(k, Z["ogony"] + 6, NINE_DO, 78, 216, (("NINE", 104),), "abril", "p_zlo", "王者キャプテン・ナイン", "CAPTAIN OF THE CHAMPIONS")


# ------------------------------------------------------------------ pięść w ladę
@od_do(Z["piesc"], Z["piesc"] + 6, 3)
def piesc(k):  # kreski uderzenia w górę od rękawicy, która widać na ladzie z lewej (druga ląduje za głową urzędnika); twarz goryla jest wyżej
    e = k.f - Z["piesc"]; kreski(k, 250, 1440, 170 + 16 * e, 300 + 26 * e, 8, 16, 32, 168, BIEL, 6, 1.0 - 0.15 * max(0, e - 1), 3)


# ------------------------------------------------------------------ „ping”: znak × odsłonięty
def _luk(A, x, y, r, a, b, g):  # łuk o nierównej, odręcznej grubości
    n = 26; t = np.linspace(math.radians(a), math.radians(b), n); q = los(int(r) // 40, int(a), 3); f = 1 + 0.012 * np.sin(5 * t + q.uniform(0, 6)); w = g * np.sin(np.linspace(0.12, math.pi - 0.12, n)) ** 0.6 / 2
    p = [(x + math.cos(u) * (r * v + s), y - math.sin(u) * (r * v + s)) for u, v, s in zip(t, f, w)] + [(x + math.cos(u) * (r * v - s), y - math.sin(u) * (r * v - s)) for u, v, s in zip(t[::-1], f[::-1], w[::-1])]; cv2.fillPoly(A, [np.int32(np.array(p) * 16)], 255, cv2.LINE_AA, 4)


@od_do(Z["RAZY"], min(Z["RAZY"] + 26, ujecie("waga2", 3)[1]), 3)  # gaśnie z cięciem: w następnym ujęciu jest już twarz urzędnika
def ping(k):  # dwa razy po dwa łuki, jak dźwięk trójkąta
    x, y, r = gdzie("waga2", "ZnakRazy", k.f, (400, 430, 90))
    for nr, od in enumerate((2, 10)):
        e = k.f - Z["RAZY"] - od
        if not 0 <= e < 14: continue
        A = np.zeros((H, W), np.uint8); q = 170 + 210 * zwalnia((e + 1) / 14, 2); kr = min(1, (14 - e) / 8)
        for a, b in ((22, 72), (108, 158), (202, 238), (302, 338)): _luk(A, x, y, q, a, b, 13 - 0.6 * e)
        B = cv2.dilate(A, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))); k.linie(B, TUSZ, 0.8 * kr, False); k.linie(A, (255, 232, 130), kr, False)


# ------------------------------------------------------------------ finał: światło zza bramy
@od_do(Z["SWIATLO"], min(Z["SWIATLO"] + 30, SC.SCENY["waga2"]["do"]), 1)
def zloto(k):  # złote linie za postaciami, coraz rzadsze
    e = k.f - Z["SWIATLO"]; skup(k, 540, 820, 300 + 9 * e, 420 + 12 * e, 96 - 2 * e, 0.024, (255, 236, 150), 0.85 * (1 - e / 32), 0.5, 3, za=True)
