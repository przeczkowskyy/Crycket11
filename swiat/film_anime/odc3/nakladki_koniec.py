# -*- coding: utf-8 -*-
"""Odcinek 3, zakończenie: ostatnie ujęcie to ten sam kadr co klatka 0. Pod wyświetlaczem, między cieniami, małe logo gry; na dole drużyna 8/11 (osiem głów i trzy puste miejsca) i pytanie „WE NEED 3 MORE. WHO'S NEXT?”. Wyświetlacz, znaki zapytania i urzędnik zostają wolne. W ostatnich klatkach wszystko znika, bo film się zapętla.
Tu jest też karta końcowa części 1 („PART 2 →”): rysuje się tylko ze zmienną CZESC=1, na ostatnie 1,3 s sceny „cisza” i jeszcze STOI klatek zatrzymanego obrazu (zloz.py film --zakres 0-(POLOWA + STOI)). Głowy robi zdjecie.py."""
import math, os
import cv2
import numpy as np
from PIL import Image
import nakladki_pismo as P
import odcinek as OD
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import hop, od_do, zwalnia
from nakladki_serial import karta_czesci, logo_gry, uderzaja
from nakladki_wspolne import japonski
KONIEC = SC.SCENY["zapisani"]; UJ6 = KONIEC["od"] + KONIEC["ujecia"][-1]; PYT = SC.ZD["pytanie"]; N = SC.N
TLA = dict(pisklak=(150, 206, 255), kotek=(96, 150, 255), goryl=(196, 170, 255), golab=(150, 236, 214), mama=(255, 196, 214), tata=(255, 206, 150), pajeczyca=(255, 150, 214), urzednik=(66, 52, 160))
PLIK = dict(urzednik="kapibara")  # kto na zdjęciu wygląda inaczej niż na początku filmu


# ------------------------------------------------------------------ drużyna 8/11
@pam
def _okno(kto, b=58):  # miejsce w drużynie: głowa na barwnym tle albo puste ze znakiem zapytania
    S = 3; q = b * S; g = 3 * S
    def pole(o, r):  # kwadrat z zaokrąglonymi rogami, o: odstęp od brzegu
        m = np.zeros((q, q), np.uint8); cv2.rectangle(m, (o + r, o), (q - 1 - o - r, q - 1 - o), 255, -1); cv2.rectangle(m, (o, o + r), (q - 1 - o, q - 1 - o - r), 255, -1)
        for x in (o + r, q - 1 - o - r):
            for y in (o + r, q - 1 - o - r): cv2.circle(m, (x, y), r, 255, -1, cv2.LINE_AA)
        return m
    zewn, biel, srodek = pole(0, 14 * S), pole(g, 11 * S), pole(2 * g, 8 * S)
    p = os.path.join(OD.DOM, "portrety", "glowa_%s.png" % PLIK.get(kto, kto)) if kto else ""
    if kto and os.path.exists(p):
        a = np.asarray(Image.open(p).convert("RGBA").resize((q, q), Image.LANCZOS), np.float32); al = a[..., 3:] / 255; tlo = np.float32(TLA[kto]) * (1.08 - 0.30 * np.linspace(0, 1, q, dtype=np.float32)[:, None, None]); obr = a[..., :3] * al + tlo * (1 - al)
    else:
        obr = np.full((q, q, 3), (52, 46, 96), np.float32); gl, _, _, _ = P.glif("pop", "?", int(q * 0.62)); x, y = (q - gl.shape[1]) // 2, (q - gl.shape[0]) // 2; w = obr[y:y + gl.shape[0], x:x + gl.shape[1]]; w += (np.float32((255, 214, 84)) - w) * (gl[..., None] / 255.0)
    return P.zloz([(zewn, TUSZ), (biel, BIEL if kto else (170, 164, 214)), (srodek, obr.clip(0, 255))], S)


@pam
def _licznik():
    return P.slowo("%d/11" % len(SC.ZAJETE), "anton", 58, "suchy", 3, 0.0, 0.05)

STOI = 20 if os.environ.get("CZESC") == "1" else 0; P1 = SC.POLOWA  # część 1: ostatnia klatka sceny „cisza” stoi jeszcze STOI klatek, a karta w tym czasie żyje dalej

@od_do(UJ6 + 8, N, 4)
def logo(k):
    e = k.f - UJ6 - 8; wklej(k.ob, logo_gry(420), 519, 646 + 14 * (1 - zwalnia((e + 1) / 9)), kryje=min(1, (e + 1) / 6, (N - 1 - k.f) / 6))


@od_do(UJ6 + 4, N, 4)
def druzyna(k):
    e = k.f - UJ6 - 4; kr = min(1.0, (N - 1 - k.f) / 6)  # jeden wiersz nad pytaniem
    for i in range(11):
        q = e - 1.2 * i; kto = SC.ZAJETE[i] if i < len(SC.ZAJETE) else None
        if q < 0: continue
        s = hop(q, 0.5) * (1 + (0.07 * max(0, math.sin((k.f - PYT) * 0.42 - 0.7 * i)) if not kto and k.f >= PYT else 0)); wklej(k.ob, _okno(kto), 101 + 63 * i, 1180, s, kryje=kr)
    if e >= 12:
        o, l, dx, dy, sz = _licznik(); u = zwalnia((e - 11) / 6); a = min(1, (e - 11) / 4) * kr
        for d in (o, l): wklej(k.ob, d, 782 + dx - 20 * (1 - u), 1209 + dy, kryje=a, trzymaj=(0, 0))


# ------------------------------------------------------------------ pytanie do widza
SLOWA = ((0, "WE", 72, 1296, 68, "bialy"), (1, "NEED", 0, 1296, 68, "bialy"), (3, "3", 0, 1296, 84, "czerw"), (5, "MORE.", 0, 1296, 68, "bialy"), (9, "WHO'S", 72, 1424, 108, "bialy"), (11, "NEXT?", 0, 1424, 108, "czerw"))  # klatka od pytania, słowo, x (0: zaraz za poprzednim), linia pisma, wysokość, styl


@od_do(PYT, N, 5)
def pytanie(k):
    e = k.f - PYT; kr = min(1.0, (N - 1 - k.f) / 5); uderzaja(k, SLOWA, PYT, kr)
    for i, t in enumerate(("あと三匹。", "次は、誰？")):  # w pionie, od prawej kolumny
        if e >= 6 * i: wklej(k.ob, japonski(t, "mincho", 40, "pion", 1 + int((e - 6 * i) * 0.9)), 908 - 58 * i, 1228, kryje=kr, trzymaj=(0.5, 0))


# ------------------------------------------------------------------ karta końcowa części 1
if STOI:
    CI = SC.SCENY["cisza"]; G22 = next(g for g in SC.GLOSY if g["id"] == "g22"); OD1 = max(CI["do"] - 39, G22["do"] - 12)  # dopiero gdy „LOST AND FOUND.” już przeczytane; karta stoi nad napisem
    od_do(OD1, P1 + STOI, 5)(lambda k: karta_czesci(k, k.f - OD1))
