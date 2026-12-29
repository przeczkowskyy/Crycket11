# -*- coding: utf-8 -*-
"""Odcinek 6: okrzyk strzału. Jeden brat krzyczy RED!! w locie, drugi THREAD!! w klatce kopnięcia; razem to jeden napis przeszyty jedną czerwoną nitką.
Układ jest zawsze ten sam: RED z prawej u góry (rudy stoi w kadrze z prawej), THREAD z lewej na dole (czarny z lewej), blok x 60–940, y 970–1420. RED jest czerwone, THREAD białe: dopiero nitka robi z nich „czerwoną nitkę”.
Nitka wchodzi z prawej, przechodzi przez RED od prawej do lewej, zawraca pętlą i przeszywa THREAD od lewej do prawej. Gdy pada samo RED, jej koniec zwisa luźno w miejscu na THREAD i czeka; w klatce kopnięcia przelatuje przez drugie słowo i cała się napina.
Klatki: PARY i WSPOLNE biorą słowa z ../nakladki_rozmowa.py, więc idą za nagranym głosem; nic nie jest wpisane ręcznie."""
import math
import cv2
import numpy as np
import nakladki_nitka as N
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import drganie, gladko, glosno, los, od_do, wali, zwalnia
from nakladki_rozmowa import WYJATKI, _st, osobno
from nakladki_serial import slowa
from nakladki_wspolne import japonski
Z = SC.ZD
FONT, SW, WYS, GR = "anton", 0.050, 180, 16  # pismo, prześwit, wysokość liter, grubość nitki
PRAWA, LEWA, Y1, Y2, POCHYL = 928, 74, 1172, 1388, 0.10  # prawy brzeg RED, lewy brzeg THREAD, linie pisma, pochylenie
P.STYLE["o_red"] = _st((255, 62, 70), (208, 20, 48), [(0.050, BIEL), (0.133, TUSZ)], 0.45, 0.012, 0.8)
P.STYLE["o_thread"] = _st((255, 250, 240), (224, 216, 238), [(0.133, TUSZ)], 0.45, 0.012, 0.8)
P.STYLE["o_echo"] = _st((250, 214, 212), (236, 178, 180), [(0.05, (150, 150, 172))], 0.45, 0.012, 0.8)
STYL = dict(R="o_red", T="o_thread")


# ------------------------------------------------------------------ litery i miejsca
@pam
def _litery(t, h=WYS):  # → ((znak, środek od lewego brzegu słowa, szerokość) …), szerokość słowa
    em = round(h / P._duza(FONT)); w, sz = P.uloz(t, FONT, em, SW); r = []
    for z, x in w: m, a, _, _ = P.glif(FONT, z, em); r.append((z, x + a + m.shape[1] / 2, m.shape[1] - 4))
    return tuple(r), sz


def miejsce(t, h=WYS): return (PRAWA - _litery(t, h)[1], Y1) if t[0] == "R" else (LEWA, Y2)  # lewy brzeg i linia pisma słowa


def _srodki(t, x, y, h): return [(x + c + POCHYL * h * 0.5, w) for z, c, w in _litery(t, h)[0] if z.isalpha()]  # środki liter w połowie wysokości


def _fala(t, x, y, h, luz): a = h * (0.09 + 0.14 * luz); return [(c, y - h * 0.5 + (a if i % 2 else -a)) for i, (c, _) in enumerate(_srodki(t, x, y, h))]  # raz przez górę litery, raz przez dół


@pam
def _slowo(t, h, styl, z=3): return P.slowo(t, FONT, h, styl, z, POCHYL, SW)


def slowo(k, t, x, y, h, s=1.0, kryje=1.0, kat=0.0, styl=None, z=3, sy=None):
    o, l, ox, oy, sz = _slowo(t, h, styl or STYL[t[0]], z); m = ((sz / 2 - ox) / o.shape[1], (-h / 2 - oy) / o.shape[0]); X = min(max(x + sz / 2, 12 + s * (sz / 2 + 0.16 * h)), 1068 - s * (sz / 2 + 0.24 * h)) if s > 1 else x + sz / 2  # przy uderzeniu większe, ale nigdy ucięte brzegiem
    for d in (o, l): wklej(k.ob, d, X, y - h / 2, s, sy, kat, kryje, trzymaj=m)


# ------------------------------------------------------------------ nitka
def droga(r, t=None, luz=1.0, wahanie=0.0, drga=0.0, h=WYS):
    """Punkty całej nitki przez słowo r i (gdy podane) słowo t. luz: 1 luźna, 0 napięta, wahanie: przechył zwisającego końca w pikselach, drga: drganie struny"""
    xr, yr = miejsce(r, h); red = _fala(r, xr, yr, h, luz)[::-1]; a = [(1130, yr - h * 0.80), (xr + _litery(r, h)[1] + 4, yr - h * 0.62 + drga)] + red
    if not t: return a + [(xr - 34, yr - h * 0.34), (xr - 88 + 0.35 * wahanie, yr + h * 0.06), (xr - 116 + 0.7 * wahanie, yr + h * 0.40), (xr - 108 + 1.25 * wahanie, yr + h * 0.76)]
    xt, yt = miejsce(t, h); p = lambda a, b: (a[0] * luz + b[0] * (1 - luz), a[1] * luz + b[1] * (1 - luz)); z = _fala(t, xt, yt, h, luz)
    petla = [p((xr - 42, yr - h * 0.36), (xr - 60, yr - h * 0.28 + drga)), p((xr - 160, yr - h * 0.80), (xr - 170, yr - h * 0.02 - drga)), p((xt + 150, yr - h * 0.74), (xt + 150, yt - h * 0.98 + drga)), p((xt + 4, yr - h * 0.20), (xt + 24, yt - h * 0.84)), p((xt - 16, yt - h * 0.60), (xt - 6, yt - h * 0.60))]
    return a + petla + z + [(xt + _litery(t, h)[1] + 34, yt - h * 0.42 - drga), (1140, yt - h * (0.62 - 0.12 * luz))]


def punkty(pkt):  # gęste punkty drogi i jej długość do każdego z nich
    c = T.krzywa([(a, b, 1) for a, b in pkt], 0.4)[:, :2]; return c, np.r_[0, np.cumsum(np.hypot(*np.diff(c, axis=0).T))]


def sciegi(c, s, srodki, a, b, pol=0.37):  # które odcinki drogi między punktami a i b leżą na literach → [(od, do)]; reszta nitki idzie pod literami
    i, j = (int(np.argmin(np.hypot(c[:, 0] - p[0], c[:, 1] - p[1]))) for p in (a, b)); w = []
    for x, sz in srodki:
        q = np.flatnonzero(np.abs(c[i:j, 0] - x) < sz * pol) + i
        if len(q): w.append((float(s[q[0]]), float(s[q[-1]])))
    return sorted(w)


def dziurki(k, c, s, odc, gr, kryje=1.0):  # ślad igły na obu końcach ściegu
    A = np.zeros(k.ob.shape[:2], np.uint8)
    for q in (q for o in odc for q in o): i = min(len(c) - 1, int(np.searchsorted(s, q))); cv2.circle(A, (int(c[i, 0] * 16), int(c[i, 1] * 16)), int(gr * 0.82 * 16), 255, -1, cv2.LINE_AA, 4)
    P.barwa(k.ob, A, TUSZ, kryje)


@pam
def _chlap(z, r, ile=60, grube=0.050): return P.zloz([(T.chlapniecie(z, r, ile, grube=grube), TUSZ)])


def okrzyk(k, r, er, t=None, et=None, jp=None, kryje=1.0, gl=0.0, luz0=1.0, glosy=1):
    """Cały napis w jednej klatce. r, t: słowa („RED!!”, „THREAD!!”), er, et: klatki od ich wejścia (duże er: RED stoi od poprzedniego ujęcia). gl: głośność, glosy: ile gardeł (trybuny: echo za literami)"""
    h = WYS; pada = t is not None and et is not None and et >= 0; (xr, yr) = miejsce(r); q = et if pada else 0
    luz = luz0 * (1 - gladko((q - 1) / 3)) if pada else 1.0; drga = N.struna(q - 4, 16, 0.24, 2.4) if pada else 0.0; wah = 46 * math.exp(-0.11 * er) * math.cos(0.55 * er) + 5 * math.sin(0.16 * k.f)
    pkt = droga(r, t if pada else None, luz, wah, drga); c, s = punkty(pkt); L = float(s[-1]); n1 = 2 + len(_srodki(r, xr, yr, h)); o1 = sciegi(c, s, _srodki(r, xr, yr, h), pkt[1], pkt[n1])
    if pada:
        xt, yt = miejsce(t); o2 = sciegi(c, s, _srodki(t, xt, yt, h), pkt[n1 + 4], pkt[-2]); a = o2[0][0]; do = a + (L - a) * min(1.0, (0.10, 0.52, 0.86)[q] if q < 3 else 1.0)
    else: o2 = []; do = L * min(1.0, (er + 1) / 4)
    if er < 9: d = _chlap(1, 300); wklej(k.ob, d, xr + 0.5 * _litery(r)[1], yr - h * 0.5, 0.62 + 0.38 * zwalnia((er + 1) / 4), kryje=kryje * 0.9 * min(1, (9 - er) / 5))
    if pada and et < 10: d = _chlap(2, 420, 80); wklej(k.ob, d, xt + 0.5 * _litery(t)[1], yt - h * 0.5, 0.62 + 0.38 * zwalnia((et + 1) / 4), kryje=kryje * 0.9 * min(1, (10 - et) / 5))
    cale = dict(pkt=pkt, gr=GR, do=do); koniec = [] if pada or do < L - 1 else N.strzepy(*pkt[-1], math.degrees(math.atan2(pkt[-2][1] - pkt[-1][1], pkt[-1][0] - pkt[-2][0])), GR, 2)
    N.rysuj_nitki(k, [cale] + koniec, kryje)
    s1 = wali(er, 0.42) * (1 + 0.03 * gl * (not pada)) + (0.05 * math.exp(-0.7 * et) if pada else 0); dx, dy = drganie(er, 12, 3); sz = -9 * math.exp(-0.35 * (q - 4)) if pada and q >= 4 else 0.0  # szarpnięcie, gdy nitka się napina
    if glosy > 1 and not pada:  # trybuny: za słowem to samo z dalszych rzędów, mniejsze, bledsze i o dwie klatki spóźnione
        for i in (2, 1):
            if er >= 2 * i: slowo(k, r, xr + 14 * i, yr - 52 * i, h, (0.90, 0.78)[i - 1] * wali(er - 2 * i, 0.2) * (1 + 0.03 * math.sin(0.8 * k.f + 2 * i)), kryje * (0.80, 0.50)[i - 1])
    slowo(k, r, xr + dx + sz, yr + dy - 0.6 * sz, h, s1, kryje)
    if pada: dx, dy = drganie(et, 16, 5); slowo(k, t, xt + dx - sz, yt + dy + 0.4 * sz, h, wali(et, 0.40) * (1 + 0.03 * gl), kryje)
    na = [(a, min(b, do)) for a, b in (o1 if er >= 2 or pada else []) + (o2 if pada and et >= 1 else []) if a < do - 4]
    dziurki(k, c, s, na, GR, kryje); N.rysuj_nitki(k, [dict(pkt=pkt, gr=GR, od=a, do=b) for a, b in na], kryje, ob=4)
    if jp: d = japonski(jp[0], "mincho", 48, "poziom", jp[1]); wklej(k.ob, d, 96, 1118, kryje=kryje, trzymaj=(0, 0.5))


# ------------------------------------------------------------------ które kwestie to okrzyk
# RED: [kwestia]; THREAD: kwestia → to, co krzyknął rudy (RED stoi nad nim od pierwszej klatki)
JP_RED, JP_CALE = "赤い！！", "赤い糸ーっ！！"
SAMO_RED = {"g030": 1, "g032": 1, "g034": 3, "g043": 1, "g047": 1, "g067": 1}  # liczba gardeł
Z_NITKA = {"g031": 1, "g033": 1, "g035": 3, "g044": 1}


def spada(k, t, e):  # próba pierwsza kończy się buzią w błocie: litery lecą na dół i siadają krzywo, każda osobno; e: klatki od puszczenia, na ziemi po ośmiu
    x, y = miejsce(t); off = [min(1.0, max(0.0, (e - 0.55 * i) / 8)) ** 2 for i in range(len(t))]; sr = sum(off) / len(off); pkt = [(a, min(b + (Y2 - Y1) * sr, Y2 - 14 + 5 * math.sin(0.021 * a))) for a, b in droga(t, luz=1.0)]; N.rysuj_nitki(k, [dict(pkt=pkt, gr=GR)] + N.strzepy(*pkt[-1], -80, GR, 2))
    for i, (z, sx, _) in enumerate(_litery(t)[0]):
        e2 = e - 0.55 * i - 8; o, l, ox, oy, sz = P.slowo(z, FONT, WYS, "o_red", 3 + i, POCHYL, 0.0); ka = ((-7, 5, -12, 9, 16)[i % 5]) * off[i]; zg = 0.42 * math.exp(-0.55 * e2) * math.cos(1.1 * e2) if e2 >= 0 else 0.0; m = ((sz / 2 - ox) / o.shape[1], -oy / o.shape[0])
        for d in (o, l): wklej(k.ob, d, x + sx + (-74, -44, -10, 22, 34)[i % 5] * off[i], y + (Y2 - Y1) * off[i], 1 + 0.5 * zg, 1 - zg, ka, trzymaj=m)


def _red(k, w):
    q = slowa(w)[0]; e = k.f - q["f"]; PADA = Z["plaskA"] - 8
    if e < 0: return
    if w["id"] == "g030" and k.f > PADA: spada(k, q["t"], k.f - PADA); return
    ile = max(1, sum(f <= k.f for f in w["jk"])); okrzyk(k, q["t"], e, jp=(JP_RED, ile), kryje=k.wyj(w["do"], 3), gl=glosno(w["id"], k.f), glosy=SAMO_RED[w["id"]])


def _thread(k, w):
    q = slowa(w)[0]; e = k.f - w["od"]; ile = 2 + max(1, sum(f <= k.f for f in w["jk"]))  # wprost od klatki kopnięcia, nie od pierwszego głośnego dźwięku
    okrzyk(k, "RED!!", 99, q["t"], e, (JP_CALE, ile), k.wyj(w["do"], 3), glosno(w["id"], k.f), glosy=Z_NITKA[w["id"]])


for _i in SAMO_RED: osobno(_i)(_red)
for _i in Z_NITKA: osobno(_i)(_thread)


@osobno("g027")
def razem(k, w):  # w kartonie obaj naraz: pierwszy raz pada cała nazwa
    a, b = slowa(w)[:2]; e = k.f - a["f"]
    if e >= 0: okrzyk(k, a["t"], e, b["t"], k.f - b["f"], (JP_CALE, max(1, sum(f <= k.f for f in w["jk"]))), k.wyj(w["do"], 3), glosno(w["id"], k.f))


@od_do(Z["echo1"], Z["opada"], 5)
def echo(k):  # nikt6: okrzyk wraca z pustych trybun, coraz słabszy i coraz dalej; miejsce na THREAD zostaje puste
    for od, do, sk, kr in ((Z["echo1"], Z["echo2"], 0.86, 0.62), (Z["echo2"], Z["opada"], 0.70, 0.36)):
        if od <= k.f < do: e = k.f - od; u = (e + 1) / (do - od); x, y = miejsce("RED!!"); slowo(k, "RED!!", x + 26 + 20 * u, y - 46 * (1.9 - 2 * sk) - 24 * u, WYS, sk * (1 + 0.05 * u), kr * min(1, (e + 1) / 3) * min(1, 1.35 * (1 - u) + 0.05), styl="o_echo")
