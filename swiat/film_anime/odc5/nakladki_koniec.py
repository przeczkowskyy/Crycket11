# -*- coding: utf-8 -*-
"""Odcinek 5, zakończenia. Scena „cien5”, wspólne zdjęcie: pytanie do widza „WHO IS 7?”, w którym siódemką jest ta sama koszulka-cień co w odcinku 4 (trójka ma już właściciela), i logo gry.
Oba napisy świecą jak lampy: mrugają razem z pierwszą i gasną w klatce, w której ona strzela (C.LAMPY5[0]). Potem mówi już tylko kotek, a od złotych oczu do pętli nie ma nic: ostatnia klatka jest bez napisów.
Karta końcowa części 1 („PART 2 →”): tylko ze zmienną CZESC=1. Część kończy się w zupełnej ciemności jednym „pof”; karta wchodzi, gdy wszystkie oczy obracają się w stronę dźwięku, i stoi jeszcze STOI klatek na zatrzymanym obrazie (ZATRZYMANE w nakladki.py)."""
import math, os
import chwile as C
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import TUSZ, pam, wklej
from nakladki_os import hop, od_do, wali, zwalnia
from nakladki_serial import logo_gry, uderzaja, ujecie
from nakladki_tablica import koszulka
from nakladki_wspolne import japonski
ZDJ = ujecie("cien5", 1); GASNIE = C.LAMPY5[0]; PYT = max(ZDJ[0], SC.ZD["zdjecie5"]) + 8  # błysk aparatu, potem pytanie
STOI = 24 if os.environ.get("CZESC") == "1" else 0; P1 = SC.POLOWA


def swieci(f):  # ostatnie cztery klatki mrugają tak samo jak lampa w aktorzy_swiatlo5 (L:moc)
    d = f - GASNIE; return 0.0 if d >= 0 else (0.62, 1.0, 0.5, 1.0)[d + 4] if d >= -4 else 1.0


@pam
def _cien(nr): return koszulka(nr, 204, (58, 48, 116), (38, 31, 84), (255, 214, 84), (206, 196, 255))


WYS, LINIA = 130, 672  # całe pytanie mieści się na lewo od leniwca: gdyby koszulka stała pod jego głową, wyglądałoby, że to on ma siódemkę
SLOWA = ((0, "WHO", 72, LINIA, WYS, "bialy"), (3, "IS", 0, LINIA, WYS, "bialy"), (12, "?", 714, LINIA + 4, 170, "czerw"))


@od_do(PYT, GASNIE, 5)
def pytanie(k):
    e = k.f - PYT; kr = swieci(k.f); uderzaja(k, SLOWA, PYT, kr); q = e - 7
    if q >= 0: wklej(k.ob, _cien("7"), 594, 578, hop(q, 0.5) * (1 + 0.025 * math.sin(0.30 * q)), kat=3.0 * math.sin(0.22 * q + 1), kryje=kr, trzymaj=(0.5, 0.5))
    if e >= 3: wklej(k.ob, japonski("7番は、誰？", "mincho", 40, "poziom", 1 + int((e - 3) * 0.7), 0.62), 72, 500, kryje=kr, trzymaj=(0, 0.5))


@od_do(ZDJ[0] + 8, GASNIE, 4)
def logo(k):  # na niebie nad drużyną, z lewej; z prawej jest łapa leniwca
    e = k.f - ZDJ[0] - 8; wklej(k.ob, logo_gry(370), 264, 310 - 14 * (1 - zwalnia((e + 1) / 9)), kryje=min(1, (e + 1) / 6) * swieci(k.f))


def karta(k, e, pion=260):  # „TO BE CONTINUED / PART 2 →” jak w ../nakladki_serial.py karta_czesci(), tylko bez granatowej zasłony: tło jest już czarne i ma zostać czarne
    for i, (tx, h, X, Y, st, od) in enumerate((("TO BE CONTINUED", 48, 80, 922 + pion, "bialy", 3), ("PART 2", 168, 74, 1130 + pion, "bialy", 6))):
        q = e - od
        if q < 0: continue
        o, l, dx, dy, sz = P.slowo(tx, "anton", h, st, 3, 0.0, 0.05); s = wali(q, 0.22) if i else 1.0; u = zwalnia((q + 1) / 8)
        for d in (o, l): wklej(k.ob, d, X + sz / 2 - (24 * (1 - u) if not i else 0), Y - h / 2, s, kryje=0.92 * min(1, (q + 1) / 4), trzymaj=((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]))
    if e >= 9:  # strzałka pędzlem, lekko pulsuje w prawo
        x = 660 + 10 * math.sin(0.35 * (e - 9)); t = (e - 8) / 7
        for pkt, z, od in ((((0, 0, 22), (110, -8, 34), (220, 2, 26)), 7, 0.0), (((150, -74, 20), (196, -34, 30), (236, 4, 26), (190, 44, 28), (146, 78, 14)), 8, 0.45)):
            a, tt, x0, y0 = T.pociagniecie(pkt, z, 0.42, 0.4, 0.4); m = P.zapas(T.odslon(a, tt, min(1, max(0, (t - od) / 0.55))), 10)
            wklej(k.ob, P.zloz([(P.obwodka(m, 7), TUSZ), (m, (240, 60, 72))]), x + x0 - 10, 1046 + pion + y0 - 10, trzymaj=(0, 0))
    d = japonski("第二部へつづく", "mincho", 42, "poziom", max(1, int((e - 1) * 1.1))); wklej(k.ob, d, 70, 842 + pion, kryje=0.92 * min(1, max(0, e) / 4), trzymaj=(0, 0.5))


if STOI: od_do(C.BIEG_OCZU, P1 + STOI, 5)(lambda k: karta(k, k.f - C.BIEG_OCZU))
