# -*- coding: utf-8 -*-
"""Odcinek 6, zakończenia.
1. Karty części: „PART 2” po grzmocie na końcu droga6 i „PART 3” na końcu komin6, w układzie z odcinków 4 i 5 (../nakladki_serial.py karta_czesci), tylko strzałkę robi czerwona nitka. Pokazują się wyłącznie ze zmienną CZESC=1 albo CZESC=2: karta wchodzi w ostatnich klatkach części i stoi jeszcze STOI klatek na zatrzymanym obrazie (ZATRZYMANE i naloz() w nakladki.py). W całym filmie nie ma ich wcale.
2. Karta końcowa koniec6, na czerni: EPISODE 7, THE MATCH, pod spodem SHOULD TWO TELL HIM? Między tytułem a pytaniem dwa przegryzione końce tej samej nitki: z lewej czerwony (kotka), z prawej wyblakły (brata). Nie dosięgają się. Z pstryknięciem lampy (pstryk2) wszystko gaśnie i film zaczyna się od nowa."""
import math, os
import numpy as np
import nakladki_nitka as N
import nakladki_pismo as P
import nakladki_rozmowa as R
import scenariusz as SC
from nakladki_pismo import pam, wklej
from nakladki_os import gladko, od_do, wali, zwalnia
from nakladki_serial import uderzaja
from nakladki_wspolne import japonski
Z = SC.ZD; CZESC = int(os.environ.get("CZESC") or 0); CZESC = CZESC if 0 < CZESC < len(SC.CZESCI) - 1 else 0
STOI = 32 if CZESC else 0; P1 = SC.CZESCI[CZESC] if CZESC else 0; CZEKA = range(P1, P1 + STOI)  # klatki z zatrzymanym obrazem; w całym filmie puste
WYBLAKLA = ((96, 58, 70), (158, 104, 108), (204, 162, 156))
KARTY = {1: ("PART 2", "第二部へつづく"), 2: ("PART 3", "第三部へつづく")}


# ------------------------------------------------------------------ karty części
@pam
def _od():  # klatka wejścia karty: część 1 po grzmocie i po ostatnim napisie, część 2 gdy kamera stoi już przy bracie
    return max([Z["GRZMOT"] + 2 if CZESC == 1 else P1 - 14] + [w["do"] for w in R.kwestie() if P1 - 40 < w["do"] <= P1 and CZESC == 1])


STRZALKA = [(640, 1322), (690, 1300), (742, 1296), (790, 1318), (788, 1362), (748, 1368), (738, 1328), (780, 1300), (836, 1298), (900, 1302)]; GROT = [(836, 1238), (872, 1268), (902, 1302), (868, 1336), (830, 1364)]  # nitka z pętelką, potem grot


def strzalka(k, e, dx=0.0):  # maluje się w 9 klatkach, potem lekko pulsuje w prawo
    t = zwalnia((e + 1) / 9); x = dx + (10 * math.sin(0.35 * (e - 9)) if e >= 9 else 0)
    if t <= 0: return
    L = lambda p: sum(math.dist(a, b) for a, b in zip(p, p[1:])); l1, l2 = L(STRZALKA) * 1.06, L(GROT) * 1.04; ile = t * (l1 + 0.6 * l2); w = [dict(pkt=STRZALKA, gr=19, do=min(l1, ile))]
    if ile > l1 * 0.92: g = min(1.0, (ile - l1 * 0.92) / (0.6 * l2)); w.append(dict(pkt=GROT, gr=19, od=l2 * 0.5 * (1 - g), do=l2 * (0.5 + 0.5 * g), faza=7))
    N.rysuj_nitki(k, w, dx=x, ob=7.0)


def karta_czesci(k, f):  # f: prawdziwa klatka (k.f stoi na ostatniej klatce części)
    if not CZESC or not _od() <= f < P1 + STOI: return
    e = f - _od(); t = gladko((e + 1) / 10); y = np.linspace(0, 1920, 1920, dtype=np.float32)[:, None, None]; c = t * 0.72 * np.clip((y - 900) / 230, 0, 1); k.ob = (k.ob * (1 - c) + np.float32((14, 12, 40)) * c).astype(np.uint8); napis, jp = KARTY[CZESC]  # przyciemnia się tylko dół
    for i, (tx, h, X, Y, od) in enumerate((("TO BE CONTINUED", 48, 80, 1182, 1), (napis, 168, 74, 1390, 3))):
        q = e - od
        if q < 0: continue
        o, l, dx, dy, sz = P.slowo(tx, "anton", h, "bialy", 3, 0.0, 0.05); s = wali(q, 0.22) if i else 1.0; u = zwalnia((q + 1) / 8)
        for d in (o, l): wklej(k.ob, d, X + sz / 2 - (24 * (1 - u) if not i else 0), Y - h / 2, s, kryje=min(1, (q + 1) / 4), trzymaj=((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]))
    if e >= 6: strzalka(k, e - 6)
    d = japonski(jp, "mincho", 42, "poziom", max(1, int((e + 1) * 1.4))); wklej(k.ob, d, 70, 1102, kryje=min(1, (e + 1) / 4), trzymaj=(0, 0.5))


# ------------------------------------------------------------------ karta końcowa
SRODEK = 500; K7 = SC.SCENY["koniec6"]


def _wiersz(slowa, h, y):  # [(klatka, słowo, styl)] → lista dla uderzaja(), wyśrodkowana w polu wolnym od przycisków
    sz = [P.szer_slowa(t, "anton", h, 0.045) for _, t, _ in slowa]; x = SRODEK - (sum(sz) + 0.34 * h * (len(sz) - 1)) / 2; w = []
    for (od, t, st), s in zip(slowa, sz): w.append((od, t, x, y, h, st)); x += s + 0.34 * h
    return w


@pam
def _slowa(): return tuple(_wiersz([(0, "EPISODE 7", "czerw")], 76, 676) + _wiersz([(3, "THE", "bialy"), (5, "MATCH", "bialy")], 184, 908) + _wiersz([(15, "SHOULD", "bialy"), (18, "TWO", "r_pingwina")], 122, 1250) + _wiersz([(21, "TELL", "bialy"), (24, "HIM?", "bialy")], 122, 1404))


def konce(k, e, Y=1016):  # dwie połówki szalika wpływają z boków i zatrzymują się o włos od siebie
    u = 1 - zwalnia((e + 1) / 16); w, b = 0.07 * e, 6 * math.sin(0.11 * e); r = 5 * gladko((e - 18) / 30)  # powoli, uparcie do siebie, ale nie dosięgają
    a = [(-60, Y - 14), (110, Y + 8 + 5 * math.sin(w)), (270, Y - 12 + 6 * math.sin(w + 1)), (366, Y + 1 + b), (420 + r, Y + 14 + 1.4 * b)]; c = [(1140, Y + 6), (930, Y - 12 + 5 * math.sin(w + 2)), (760, Y + 12 + 6 * math.sin(w + 3)), (656, Y - 2 - b), (596 - r, Y + 12 - 1.2 * b)]
    for p, z, barwy, dx in ((c, 4, WYBLAKLA, 620 * u), (a, 2, (N.CCZERW, N.CZERW, N.JASNA), -620 * u)):
        (x0, y0), (x1, y1) = p[-2], p[-1]; kat = math.degrees(math.atan2(-(y1 - y0), x1 - x0)); N.rysuj_nitki(k, [dict(pkt=p, gr=24)] + N.strzepy(x1, y1, kat, 24, z, dl=2.6), dx=dx, barwy=barwy, ob=4.0)


@od_do(Z["KARTA7"], K7["do"], 5)
def koniec(k):
    k.ob[:] = 0; e = k.f - Z["KARTA7"]
    if k.f >= Z["pstryk2"]: return  # ciemno: stąd film wraca do pierwszej lampy
    if e >= 4: konce(k, e - 4)
    uderzaja(k, _slowa(), Z["KARTA7"])
    if e >= 2: d = japonski("第七話「決勝戦」", "mincho", 42, "poziom", 1 + int((e - 2) * 1.2)); q = japonski("第七話「決勝戦」", "mincho", 42, "poziom", 99); wklej(k.ob, d, SRODEK - q.shape[1] / 2, 546, trzymaj=(0, 0.5))
