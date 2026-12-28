# -*- coding: utf-8 -*-
"""Odcinek 5: wynik meczu, zawsze z danych (SC.TABLICA; nasi z lewej). Trzy postacie tej samej tablicy:
wisi() – mała tabliczka z klapkami na dwóch sznurkach pod górnym panelem pojedynku, z lewej (rysuje ją nakladki_pojedynki.py razem z panelem); w klatce gola klapka przeskakuje, a tabliczka na chwilę rośnie,
w_rogu() – ta sama tabliczka w lewym górnym rogu, gdy paneli nie ma; znika, jeśli w ujęciu widać tablicę z klocków,
ciemny() – w zupełnej ciemności same cyfry z diod: oprócz oczu to jedyna rzecz, która świeci. Też znika, gdy świeci tablica z klocków.
Klapki i koszulka są przepisane z odc4/nakladki_tablica.py (stamtąd nie da się importować: tamten plik rysuje swoje sceny)."""
import math
import cv2
import numpy as np
import chwile as C
import litery
import nakladki_miejsca as M
import nakladki_pismo as P
import scenariusz as SC
from nakladki_ciecia import ciecia
from nakladki_pismo import PAPIER, TUSZ, pam, wklej
from nakladki_os import drganie, od_do, wali, zwalnia
CZER, PLYTA = (255, 66, 70), (33, 28, 74)  # czerwień naszych cyfr, farba tablicy
Z = SC.ZD; G = {g["id"]: g for g in SC.GLOSY}


# ------------------------------------------------------------------ klapka
@pam
def _prost(w, h, r):  # maska prostokąta z zaokrąglonymi rogami
    m = np.zeros((h, w), np.uint8); cv2.rectangle(m, (r, 0), (w - 1 - r, h - 1), 255, -1); cv2.rectangle(m, (0, r), (w - 1, h - 1 - r), 255, -1)
    for x in (r, w - 1 - r):
        for y in (r, h - 1 - r): cv2.circle(m, (x, y), r, 255, -1, cv2.LINE_AA)
    return m


@pam
def _klapka(znak, w, h, barwa=PAPIER, z=0):  # cała klapka ze znakiem → duszek (w + 12) × (h + 12); h parzyste, zawias w połowie
    S, k = 2, 6; w2, h2, q = w * S, h * S, k * S; m = np.zeros((h2 + 2 * q, w2 + 2 * q), np.uint8); m[q:-q, q:-q] = _prost(w2, h2, max(6, int(h2 * 0.045))); ob = P.obwodka(P.postrzep(m, 1.4, 90, 0.8, z + 2), 4.2 * S, z, 0.10)
    y = (np.arange(m.shape[0], dtype=np.float32)[:, None, None] - q) / h2; g, d = np.float32((92, 84, 158)) * (1 - y) + np.float32((56, 49, 112)) * y, np.float32((60, 53, 118)) * (1 - y) + np.float32((34, 29, 76)) * y; lico = np.where(y < 0.5, g, d) + (3.5 * P.szum(*m.shape, 60, z + 4) + 2.5 * P.szum(*m.shape, 5, z + 5))[..., None]
    if znak.strip():
        em = round(0.70 * h2 / P._duza("anton")); a, _, b, _ = P.glif("anton", znak, em); L = np.zeros_like(m); P._dodaj(L, a, (m.shape[1] - a.shape[1]) / 2, q + h2 * 0.85 + b); L = P.postrzep(L, h2 * 0.004, h2 * 0.3, h2 * 0.003, z + 7)
        c = np.float32(barwa) * np.where(y < 0.5, 1.0, 0.90) - 6 * np.clip(P.szum(*m.shape, 70, z + 8), 0, 1)[..., None]; L = L.astype(np.float32)[..., None] / 255; lico = lico * (1 - L) + c * L
    c = q + h2 // 2; lico[c - S:c + S] = TUSZ; lico[c + S:c + 8 * S] *= np.linspace(0.66, 1, 7 * S, dtype=np.float32)[:, None, None]  # szpara i cień pod nią
    lico[q:q + 2 * S] = lico[q:q + 2 * S] * 0.6 + np.float32((190, 184, 236)) * 0.4  # jasny górny brzeg
    d = P.zloz([(ob, TUSZ), (m, lico.clip(0, 255))], 1)
    for x in (q, q + w2 - 5 * S): cv2.rectangle(d, (x, c - 8 * S), (x + 5 * S, c + 8 * S), (*TUSZ, 255), -1); cv2.rectangle(d, (x + S, c - 5 * S), (x + 4 * S, c + 5 * S), (150, 142, 206, 255), -1)  # zawiasy
    return cv2.resize(d, None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


@pam
def _w_ruchu(a, b, t, w, h, barwa, z):  # t: 0 stary znak, 1 nowy; po drodze górna połówka opada i odsłania następny
    A, B = _klapka(a, w, h, barwa, z), _klapka(b, w, h, barwa, z); c = A.shape[0] // 2; d = np.vstack([B[:c], A[c:]]).copy(); k = math.cos(math.pi * t)
    cien = lambda q, ile: np.dstack([(q[..., :3] * ile).astype(np.uint8), q[..., 3]])
    if k >= 0: d[:c] = cien(d[:c], 0.55 + 0.45 * t); q = A[:c]; y = c - max(1, round(c * k)); ile = 0.62 + 0.38 * k
    else: d[c:] = cien(d[c:], 0.60 + 0.40 * -k); q = B[c:]; y = c; ile = 0.66 + 0.34 * -k
    n = max(1, round(c * abs(k))); q = cien(cv2.resize(q, (q.shape[1], n), interpolation=cv2.INTER_AREA), ile); e = slice(0, min(3, n)) if k >= 0 else slice(max(0, n - 3), n); q[e, 8:-8] = (212, 206, 246, 255)  # jasna krawędź opadającej połówki
    r = d[y:y + n]; r[:] = (r * (1 - q[..., 3:].astype(np.float32) / 255) + q).clip(0, 255).astype(np.uint8); return d


def ruch(ob, a, b, t, x, y, w, h, barwa=PAPIER, z=0):  # klapka z lewym górnym rogiem (x, y) wprost na obrazie
    P.nalej(ob, _klapka(b, w, h, barwa, z) if t >= 1 else _klapka(a, w, h, barwa, z) if t <= 0 else _w_ruchu(a, b, round(t, 3), w, h, barwa, z), x - 6, y - 6)


def chwila(znaki, od, e, dl=3):  # gdzie jest klapka: znaki po kolei, od której klatki rusza, ile klatek trwa jedno przeskoczenie → (stary, nowy, postęp)
    if e < od or len(znaki) < 2: return znaki[0], znaki[0], 1.0
    i = int((e - od) // dl); return (znaki[-1], znaki[-1], 1.0) if i >= len(znaki) - 1 else (znaki[i], znaki[i + 1], (e - od - i * dl + 1) / dl)


# ------------------------------------------------------------------ koszulka
KROJ = ((.335, .05), (.40, .115), (.50, .14), (.60, .115), (.665, .05), (.81, .11), (.995, .37), (.835, .485), (.765, .40), (.77, .97), (.23, .97), (.235, .40), (.165, .485), (.005, .37), (.19, .11))


@pam
def koszulka(nr, h, lico, cien, barwa, brzeg=None, kryje=1.0):  # koszulka z numerem → duszek; brzeg: barwa ściegu dookoła (koszulka, na którą jeszcze nikogo nie ma)
    S = 3; b = h * S; q = 12 * S; m = np.zeros((b + 2 * q, b + 2 * q), np.uint8); cv2.fillPoly(m, [np.int32([(q + x * b, q + y * b) for x, y in KROJ])], 255); m = np.clip(cv2.GaussianBlur(m, (0, 0), b * 0.012).astype(np.float32) * 6 - 640, 0, 255).astype(np.uint8); m = P.postrzep(m, b * 0.004, b * 0.3, b * 0.002, h); ob = P.obwodka(m, 5 * S if brzeg is None else 7 * S, h, 0.10)
    y, x = (np.mgrid[0:m.shape[0], 0:m.shape[1]].astype(np.float32) - q) / b; f = np.clip((np.abs(x - 0.5) - 0.20 + 0.03 * np.sin(9 * y)) * 14, 0, 1) * (y > 0.3) + np.clip((y - 0.90) * 12, 0, 1) + np.clip((0.028 - np.abs(np.hypot(x - 0.5, (y + 0.03) * 1.5) - 0.235)) * 60, 0, 1); f = np.clip(f, 0, 1)[..., None]; L = np.float32(lico) * (1 - f) + np.float32(cien) * f
    em = round(0.50 * b / P._duza("anton")); g, _, o, _ = P.glif("anton", nr, em); n = np.zeros_like(m); P._dodaj(n, g, (m.shape[1] - g.shape[1]) / 2, q + 0.82 * b + o); n = P.postrzep(n, b * 0.003, b * 0.1, b * 0.002, 3); w = [((ob * kryje).astype(np.uint8), TUSZ), ((m * kryje).astype(np.uint8), L), (P.obwodka(n, 3 * S), TUSZ), (n, barwa)]
    if brzeg:
        c = max(cv2.findContours(cv2.erode(m, np.ones((5, 5), np.uint8), iterations=2 * S // 2), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], key=len)[:, 0].astype(np.float32); s = np.r_[0, np.cumsum(np.hypot(*np.diff(c, axis=0).T))]; ile = round(s[-1] / (h * S * 0.125)); d = np.zeros_like(m)
        for i in range(ile): t = np.linspace(s[-1] * i / ile, s[-1] * (i + 0.60) / ile, 8); cv2.polylines(d, [np.int32(np.stack([np.interp(t, s, c[:, 0]), np.interp(t, s, c[:, 1])], 1))], False, 255, round(h * S * 0.024), cv2.LINE_AA)
        w.insert(2, (d, brzeg))
    return P.zloz(w, S)


# ------------------------------------------------------------------ jaki jest wynik
def stan(f):  # → (stary „a:b”, nowy „a:b”, klatka zmiany)
    i = max(i for i, (od, _) in enumerate(SC.TABLICA) if f >= od); od, w = SC.TABLICA[i]; return (SC.TABLICA[i - 1][1] if i else w), w, od


@pam
def _blacha(w, h):  # maska pustej tabliczki i jej obwódki, środek płyty: (szerokość, wysokość, margines)
    sz, wy = round(2 * w + 1.15 * w), round(1.37 * h); m = P.zapas(P.postrzep(_prost(sz, wy, round(0.14 * h)), 1.4, 90, 0.8, 3), 8); return m, P.obwodka(m, 6), sz, wy


def tabliczka(f, w=78, h=118):  # tablica z dwiema klapkami w klatce f → duszek
    m, ob, sz, wy = _blacha(w, h); stary, nowy, od = stan(f); d = np.zeros((*m.shape, 3), np.uint8); d[:] = PLYTA; y = 8 + (wy - h) // 2; r = round(0.23 * w)
    for i, (a, b) in enumerate(zip(stary.split(":"), nowy.split(":"))): ruch(d, *chwila((a, b) if a != b else (b,), od, f, 5), 8 + (r if not i else sz - r - w), y, w, h, PAPIER if i else CZER, 20 + i)
    for v in (0.36, 0.64): cv2.circle(d, (8 + sz // 2, 8 + round(wy * v)), max(3, round(0.09 * w)), PAPIER, -1, cv2.LINE_AA)
    return P.zloz([(ob, TUSZ), (m, (168, 158, 222)), (cv2.erode(m, np.ones((7, 7), np.uint8)), d)])  # jasny brzeg, żeby tabliczka nie ginęła na ciemnym niebie


# ------------------------------------------------------------------ pod górnym panelem pojedynku
XW, WW, HW = 150, 54, 82  # środek tabliczki, klapka


@pam
def _sznurek(dl): m = np.zeros((dl + 8, 14), np.uint8); cv2.line(m, (7, 4), (7, dl + 4), 255, 5, cv2.LINE_AA); return P.zloz([(P.obwodka(m, 2.5), TUSZ), (m, (214, 206, 246))])


def wisi(k, brzeg, dx=0.0, spada=None):  # brzeg: na jakiej wysokości jest krawędź panelu nad tabliczką; spada: klatki od rozpadu panelu
    f = k.f; _, _, od = stan(f); e = f - od; d = tabliczka(f, WW, HW); t = spada or 0; s = 1 + (0.5 * math.exp(-max(0, e - 5) / 4) * min(1, (e + 1) / 3) if od and e < 26 else 0); kat = 1.6 * math.sin(0.11 * f) - 0.35 * dx + (5 * math.exp(-e / 7) * math.sin(0.9 * e) if od and e < 30 else 0); y = brzeg + 20 + 0.5 * d.shape[0] * s + 2.6 * t * t
    if spada is None:
        for x in (-46, 46): wklej(k.ob, _sznurek(58), XW + x * s + dx, brzeg - 34, trzymaj=(0.5, 0))
    wklej(k.ob, d, XW + dx + 5 * t, y - 6 * t, s, kat=kat - 6 * t, kryje=max(0, 1 - t / 14))


# ------------------------------------------------------------------ w lewym górnym rogu
@pam
def _cyfry(sc):  # kreski cyfr na tablicy z klocków: diody stadionu bez lamp (lampy to kwadraty 2,5 na 2,6)
    d = M.scena(sc); roz = {q: next((e[2] for e in d["ruch"][q] if e[1] is not None), None) for q in M._ktore(sc, "swiatelka/BC_Dioda")} if d else {}
    return tuple(q for q, w in roz.items() if w is not None and abs(w[0] - 2.5) + abs(w[1] - 2.6) > 0.1)


CIECIA = sorted({s["od"] + u for s in SC.SCENY.values() for u in s["ujecia"]} | {SC.N})


@pam
def klockowa(od, do, ile=80):  # czy w tych klatkach widać tablicę z klocków
    sc = SC.gdzie(od)[0]; q = _cyfry(sc); return bool(q) and any(M.widac(sc, q, f, ile) for f in range(od, do, 6))


def w_rogu(od, do, x=66, y=212, dod=None, ujec=99):  # przy golu tabliczka już wisi ze starym wynikiem; dod(k, x, y): coś doklejone; ujec: przez ile ujęć wisi, potem znika
    do = min(do, SC.gdzie(od)[0] and SC.SCENY[SC.gdzie(od)[0]]["do"])

    def rysuj(k):
        if klockowa(od, do) or sum(od + 3 < c <= k.f for c in ciecia(SC.gdzie(od)[0])) >= ujec: return
        e = k.f - od; kr = k.wyj(do, 3); _, _, zm = stan(k.f); q = k.f - zm; dy = -330 * (1 - zwalnia((e + 1) / 6)); s = 1 + (0.32 * math.exp(-max(0, q - 5) / 4) * min(1, (q + 1) / 3) if od <= zm and q < 26 else 0); d = tabliczka(k.f); a, b = drganie(q, 10, 4) if od <= zm else (0, 0); wklej(k.ob, d, x + a, y + dy + b, s, kryje=kr, trzymaj=(0, 0))
        if dod: dod(k, x + d.shape[1], y + d.shape[0] + dy)
    od_do(od, do, 5)(rysuj)


@pam
def _plus2():
    import nakladki_panel as PA; return PA.klocki("+2", "lew", 6, 1, True, ((255, 255, 255), (255, 128, 108), (255, 74, 74), (190, 20, 50), (48, 6, 26)))


def _dopisek(k, x, y):  # „…BY TWO?!”: na „TWO” podskakuje „+2” z ostatniego kopnięcia
    a = next((q["f"] for q in _slowa("g46") if "TWO" in q["t"]), None)
    if a is not None and k.f >= a: wklej(k.ob, _plus2(), x - 34, y - 26, wali(k.f - a, 0.9), kat=-6)


def _slowa(i):
    from nakladki_rozmowa import kwestie; from nakladki_serial import slowa; return [q for w in kwestie() if w["id"] == i for q in slowa(w)]  # noqa: E702


W3 = C.WYMIANA[3]["koniec"] + 6
if SC.SCENY["pojedynki"]["do"] - W3 > 20: w_rogu(W3, SC.SCENY["pojedynki"]["do"], ujec=3)  # po wymianie dalej 1:1; ostatnie ujęcie to samo oko komentatora i tabliczka weszłaby na nie
w_rogu(G["g36"]["od"] - 6, G["g36"]["do"] + 8)  # „TWO–TWO?! SINCE WHEN?!”
w_rogu(Z["GOL_D"] - 8, SC.SCENY["final5"]["do"])
w_rogu(SC.SCENY["trzy"]["od"], G["g47"]["do"] + 6, dod=_dopisek, ujec=1)  # na następnym ujęciu „+2” ze złotych klocków wisi już na niebie


# ------------------------------------------------------------------ same cyfry w ciemności
@pam
def _dioda(stary, nowy, t, barwa, px=15):  # cyfra z osobnych kwadratów; t: ile wierszy pokazuje już nową
    g = [(nowy if i < 8 * t else stary) for i in range(8)]; w = len(litery.ZNAKI[nowy][0]); m = np.zeros((8 * px + 60, w * px + 60), np.uint8)
    for j, z in enumerate(g):
        for i, q in enumerate(litery.ZNAKI[z][j]):
            if q == "#": cv2.rectangle(m, (30 + i * px + 1, 30 + j * px + 1), (30 + (i + 1) * px - 3, 30 + (j + 1) * px - 3), 255, -1)
    return P.zloz([((cv2.GaussianBlur(m, (0, 0), 9) * 0.45).astype(np.uint8), barwa), (m, barwa)])


@pam
def _dwukropek(px=15):
    m = np.zeros((8 * px + 60, 2 * px + 60), np.uint8)
    for j in (2, 5): cv2.rectangle(m, (30 + px // 2, 30 + j * px + 1), (30 + px // 2 + px - 3, 30 + (j + 1) * px - 3), 255, -1)
    return P.zloz([(m, PAPIER)])


GC, DWA2, NOC1, NOC2 = Z["GOL_C"], C.DWA2, SC.SCENY["zgaslo"], SC.SCENY["nogi"]; CISZA = Z["pofA"] - 14; MROK = C.U("zgaslo", 2)


def jasnosc(f):  # przy golu cyfry błyskają, potem ledwo się tlą; przed „pof” gasną zupełnie
    if GC + 1 <= f < CISZA + 8: return (0.45 + 0.52 * math.exp(-(f - GC - 1) / 9) if f < MROK else 0.30) * min(1, (f - GC) / 2) * min(1, (CISZA + 8 - f) / 8)
    a = C.U("nogi", 2); b = Z["KULISY"]
    if a <= f < b: return min(1, (f - a + 1) / 8) * (0.30 + (0.30 * min(1, (f - DWA2 + 1) / 3) * (0.55 + 0.45 * math.exp(-(f - DWA2) / 14)) if f >= DWA2 else 0))
    return 0


@od_do(GC, Z["KULISY"], 4)
def ciemny(k):
    j = jasnosc(k.f)
    if j <= 0: return
    sc = SC.gdzie(k.f)[0]; q = _cyfry(sc)
    if q and M.widac(sc, q, k.f, 60): return
    stary, nowy, od = stan(k.f); t = min(1, (k.f - od + 1) / 6); X, Y = (200, 300) if sc == "nogi" else (540, 312)  # w „nogi” u góry pośrodku stoi kosmita, więc cyfry są w rogu, tam gdzie zwykle wynik
    for a, b, x, barwa in ((stary[0], nowy[0], X - 78, CZER), (stary[2], nowy[2], X + 78, PAPIER)): wklej(k.ob, _dioda(a, b, 1.0 if a == b else round(t, 2), barwa), x, Y, kryje=j)
    wklej(k.ob, _dwukropek(), X, Y, kryje=0.8 * j)
