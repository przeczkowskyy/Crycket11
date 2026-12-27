# -*- coding: utf-8 -*-
"""Odcinek 3, formularz zgłoszenia małego: plansza tytułu (scena „tytul3”) i ten sam papier w scenie „zapisani”, ujęcie 1.
tytul3: czerwona stopka pieczątki, która w poprzedniej scenie spadła w obiektyw, odjeżdża i zostawia REJECTED; potem w rubrykę UWAGI wbija się tytuł odcinka. zapisani: spod łapy urzędnika (3D, czerwony w masce) wychodzi zielone APPROVED, a w tytule ktoś skreśla „JUST A” i dopisuje „TIMES”.
Małe literki i JAPOŃSKI na formularzu są prawdziwe. Zdjęcie robi zdjecie.py. Miejsce odcisku na kadrze: ODCISK (tam scena stawia stopkę pieczątki)."""
import math, os
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
import odcinek as OD
import scenariusz as SC
from nakladki_pismo import H, PAPIER, W, pam, wklej
from nakladki_os import drganie, gladko, od_do
from nakladki_wspolne import napis_pionowy
DRUK, KREDKA, CZER, ZIEL = (46, 42, 88), (30, 92, 208), (216, 24, 44), (10, 142, 74)  # farba drukarska, kredka małego, tusz pieczątek
ODCISK = dict(x=545, y=905, szer=870, wys=250, kat=-6.0)  # środek i wielkość zielonego odcisku na kadrze, kąt (dodatni: w lewo)
Z = 90  # zapas papieru za kadrem: kartka leży krzywo
S0, Z1 = SC.SCENY["tytul3"], SC.SCENY["zapisani"]


# ------------------------------------------------------------------ papier i druk
def _druk(A, t, x, y, wys, font="teg", barwa=DRUK, gruba=0.0, sw=0.05, do="lewo", kat=0.0, z=0, sucho=0.0):  # napis odbity na papierze: (x, y) to początek (albo koniec, środek) linii pisma
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(t, font, em, sw); p = int(wys * S * 0.4) + 6; m = np.zeros((int(wys * S * 1.5) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(wys * S * 1.1)
    for zn, u in lit:
        g, a, b, _ = P.glif(font, zn, em)
        if g is not None: P._dodaj(m, g, p + u + a, lin + b)
    if gruba: m = P.obwodka(m, wys * S * gruba)
    m = P.postrzep(m, wys * S * 0.006, wys * S * 0.4, wys * S * 0.005, z + 3); h, w = m.shape
    m = (m * np.clip(1.7 - sucho + 0.5 * P.szum(h, w, 5.0, z + 9) + 0.5 * P.szum(h, w, 60.0, z + 8), 0, 1)).astype(np.uint8); d = P.zloz([(m, barwa)], S)
    u = {"lewo": 0, "prawo": sz, "srodek": sz / 2}[do]; wklej(A, d, x, y, 1.0, kat=kat, trzymaj=((p + u) / w, lin / h)); return sz / S


def _kreski(A, linie, z=1):  # linie druku: (x0, y0, x1, y1, grubość), minimalnie krzywe
    m = np.zeros(A.shape[:2], np.uint8)
    for x0, y0, x1, y1, g in linie: cv2.line(m, (int(x0 * 16), int(y0 * 16)), (int(x1 * 16), int(y1 * 16)), 255, max(1, int(g)), cv2.LINE_AA, 4)
    m = P.postrzep(m, 0.7, 60, 0.5, z); P.barwa(A, (m * 0.86).astype(np.uint8), DRUK)


@pam
def _zdjecie(szer, wys):  # odbitka z białym brzegiem, trochę wyblakła jak z budki
    p = os.path.join(OD.DOM, "portrety", "zdjecie.png"); a = cv2.imread(p, cv2.IMREAD_COLOR_RGB); b = 12
    if a is None: print("UWAGA: brak zdjęcia małego, uruchom odc3/zdjecie.py"); a = np.full((920, 760, 3), (143, 193, 242), np.uint8)
    h = int(a.shape[1] * wys / szer); g = max(0, a.shape[0] - h) // 2; a = cv2.resize(a[g:g + h], (szer * 2, wys * 2), interpolation=cv2.INTER_AREA).astype(np.float32); a = a * 0.90 + np.float32([26, 22, 14]); y, x = np.mgrid[-1:1:a.shape[0] * 1j, -1:1:a.shape[1] * 1j]; a *= (1 - 0.10 * (x * x + y * y))[..., None]
    q = np.full((wys * 2 + 4 * b, szer * 2 + 4 * b, 3), (252, 250, 244), np.float32); q[2 * b:-2 * b, 2 * b:-2 * b] = a; return cv2.resize(np.dstack([q, np.full(q.shape[:2], 255, np.float32)]), None, fx=0.5, fy=0.5, interpolation=cv2.INTER_AREA).astype(np.uint8)


@pam
def _tasma(dl, sz, z):  # kawałek papierowej taśmy z ząbkowanym brzegiem
    S = 3; m = np.zeros((sz * S, dl * S), np.uint8); r = np.random.default_rng(z); n = 9; y = np.linspace(0, sz * S, n); a = [(int(6 + 9 * (i % 2) + 4 * r.random()), int(q)) for i, q in enumerate(y)]; b = [(int(dl * S - 6 - 9 * (i % 2) - 4 * r.random()), int(q)) for i, q in enumerate(y)][::-1]
    cv2.fillPoly(m, [np.int32(a + b)], 255, cv2.LINE_AA); return P.zloz([((m * 0.80).astype(np.uint8), np.dstack([np.full(m.shape, c, np.float32) + 7 * P.szum(*m.shape, 20, z) for c in (250, 224, 150)]).clip(0, 255))], S)


@pam
def _lapka(r, barwa, moc):  # odcisk łapki w rubryce dla urzędu
    S = 3; b = 2 * r * S; m = np.zeros((b, b), np.uint8)
    for x, y, p, q in ((0.5, 0.66, 0.21, 0.17), (0.22, 0.46, 0.09, 0.12), (0.40, 0.27, 0.09, 0.12), (0.62, 0.27, 0.09, 0.12), (0.80, 0.47, 0.09, 0.12)): cv2.ellipse(m, (int(x * b), int(y * b)), (int(p * b), int(q * b)), 0, 0, 360, 255, -1, cv2.LINE_AA)
    m = P.postrzep(m, b * 0.010, b * 0.15, b * 0.006, r); return P.zloz([((m * moc * np.clip(1.3 + 0.6 * P.szum(b, b, 14, r), 0, 1)).astype(np.uint8), barwa)], S)


@pam
def _kartka():  # cały papier z drukiem, zdjęciem i kredką, większy od kadru; współrzędne jak na kadrze plus Z
    A = cv2.copyMakeBorder(T.papier((250, 245, 232), 0.9, 6), Z, Z, Z, Z, cv2.BORDER_REFLECT); o = Z
    cv2.rectangle(A, (o + 24, o + 196), (o + 1056, o + 300), DRUK, -1); g = A[o + 190:o + 306, o + 18:o + 1062].astype(np.float32); g += (3.5 * P.szum(*g.shape[:2], 4, 5) + 5 * P.szum(*g.shape[:2], 50, 6))[..., None]; A[o + 190:o + 306, o + 18:o + 1062] = g.clip(0, 255)
    _druk(A, "EPISODE 3", o + 66, o + 279, 62, "anton", PAPIER, 0, 0.07); _druk(A, "第三話", o + 930, o + 277, 50, "mincho", PAPIER, 0.0, 0.10, "prawo")
    _druk(A, "ANIMAL CUP · ENTRY FORM", o + 62, o + 358, 31, "teg", DRUK, 0.035, 0.07); _druk(A, "出場申込書", o + 934, o + 359, 31, "mincho", DRUK, 0.0, 0.08, "prawo")
    _kreski(A, [(o + q[0], o + q[1], o + q[2], o + q[3], q[4]) for q in ((24, 384, 1056, 384, 6), (24, 902, 1056, 902, 6), (24, 1452, 1056, 1452, 6), (24, 384, 24, 1452, 6), (1056, 384, 1056, 1452, 6), (482, 384, 482, 902, 3), (482, 566, 1056, 566, 3), (482, 716, 1056, 716, 3), (380, 1452, 380, 1700, 3), (720, 1452, 720, 1700, 3), (24, 1700, 1056, 1700, 5), (24, 1452, 24, 1700, 6), (1056, 1452, 1056, 1700, 6))])
    for t, j, y in (("NAME", "名前", 424), ("SPECIES", "種類", 606), ("POWER", "力", 756)): _druk(A, t, o + 504, o + y, 25, "teg", DRUK, 0.045, 0.08); _druk(A, j, o + 934, o + y, 23, "mincho", DRUK, 0.0, 0.08, "prawo")
    _druk(A, "TWO", o + 520, o + 544, 88, "daruma", KREDKA, 0.0, 0.05, kat=1.5, z=1, sucho=0.25); _druk(A, "PENGUIN", o + 516, o + 700, 74, "daruma", KREDKA, 0.0, 0.03, kat=-1.0, z=2, sucho=0.25); _druk(A, "2", o + 650, o + 846, 104, "daruma", KREDKA, 0.0, 0.0, kat=2, z=3, sucho=0.25)
    _rybka(A, o + 886, o + 512)
    _druk(A, "REMARKS", o + 50, o + 944, 25, "teg", DRUK, 0.045, 0.08); _druk(A, "備考", o + 228, o + 944, 23, "mincho", DRUK, 0.0, 0.08)
    for i, (t, j) in enumerate((("CLERK", "係"), ("GATE", "門番"), ("FISH FEE", "魚代"))): _druk(A, t, o + 46 + 350 * i, o + 1488, 21, "teg", DRUK, 0.045, 0.06); _druk(A, j, o + 366 + 338 * i, o + 1488, 20, "mincho", DRUK, 0.0, 0.08, "prawo")
    wklej(A, _lapka(74, (120, 112, 150), 0.55), o + 200, o + 1596, kat=-14); _druk(A, "PAID", o + 890, o + 1630, 58, "teg", (120, 112, 150), 0.03, 0.06, "srodek", 10, sucho=0.7)
    _druk(A, "MINIMUM POWER 100. RULES ARE RULES. MANDARINS ARE NOT HATS.", o + 540, o + 1750, 21, "teg", DRUK, 0.03, 0.05, "srodek")
    d = _zdjecie(366, 440); wklej(A, P.zloz([(cv2.GaussianBlur(cv2.copyMakeBorder(d[..., 3], 24, 24, 24, 24, cv2.BORDER_CONSTANT), (0, 0), 8) // 3, (40, 34, 70))]), o + 272, o + 652, kat=1.6); wklej(A, d, o + 266, o + 644, kat=1.6)
    wklej(A, _tasma(128, 40, 4), o + 104, o + 430, kat=38); wklej(A, _tasma(128, 40, 5), o + 436, o + 416, kat=-40)
    return A


def _rybka(A, x, y):  # rybka narysowana kredką obok imienia
    for pkt, z in ((((x - 92, y + 6, 9), (x - 50, y - 36, 12), (x + 10, y - 34, 11), (x + 52, y + 2, 10), (x + 104, y + 36, 9)), 1), (((x + 104, y - 34, 9), (x + 58, y + 0, 11), (x + 8, y + 34, 12), (x - 50, y + 34, 11), (x - 92, y + 6, 9)), 2), (((x + 104, y - 34, 9), (x + 92, y + 0, 10), (x + 104, y + 36, 9)), 3), (((x - 56, y - 8, 12), (x - 52, y - 4, 13)), 4)):
        a, _, x0, y0 = T.pociagniecie(tuple((x + (u - x) * 0.62, y + (v - y) * 0.62, g * 0.85) for u, v, g in pkt), z, 0.5, 0.3, 0.2); wklej(A, P.zloz([(a, KREDKA)]), x0, y0, trzymaj=(0, 0))


# ------------------------------------------------------------------ odciski
def _tusz(m, z, moc=0.95):  # gumowa pieczątka: tusz schodzi nierówno, brzegi ciemniejsze, środek miejscami pusty
    h, w = m.shape; b = cv2.GaussianBlur(m, (0, 0), 7).astype(np.float32) / 255; p = 1.52 + 0.55 * P.szum(h, w, 6, z) + 0.55 * P.szum(h, w, 90, z + 1) - 0.32 * np.clip(b - 0.75, 0, 1) * 4 * 0.5; return (m * np.clip(p, 0.12, 1) * moc).astype(np.uint8)


@pam
def _odcisk(tekst, jp, szer, wys, z):  # ramka z napisem i małym japońskim → maska
    S = 2; w, h = szer * S, wys * S; g = 14 * S; m = np.zeros((h + 40, w + 40), np.uint8); r = 26 * S
    def ramka(o, gr):
        a, b, c, d = 20 + o, 20 + o, 20 + w - o, 20 + h - o; q = r - o // 2; k = np.zeros_like(m)
        for x0, y0, x1, y1 in ((a + q, b, c - q, d), (a, b + q, c, d - q)): cv2.rectangle(k, (x0, y0), (x1, y1), 255, -1)
        for x, y in ((a + q, b + q), (c - q, b + q), (a + q, d - q), (c - q, d - q)): cv2.circle(k, (x, y), q, 255, -1, cv2.LINE_AA)
        return cv2.subtract(k, cv2.erode(k, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * gr + 1, 2 * gr + 1))))
    m = np.maximum(ramka(0, g), ramka(g + 12 * S, 4 * S)); W1 = w - 2 * (g + 30 * S); cap = int(h - 2 * (g + 34 * S)); em = round(cap / P._duza("anton")); lit, sz = P.uloz(tekst, "anton", em, 0.075); s = min(1.12, W1 / sz)
    q = np.zeros((int(cap * 1.4), int(sz) + 40), np.uint8)
    for zn, u in lit: a, x, y, _ = P.glif("anton", zn, em); P._dodaj(q, a, 20 + u + x, int(cap * 1.15) + y)
    q, _, _ = P.przytnij(q); q = cv2.resize(q, (int(q.shape[1] * s), q.shape[0]), interpolation=cv2.INTER_LINEAR); P._dodaj(m, q, m.shape[1] / 2 - q.shape[1] / 2, m.shape[0] / 2 - q.shape[0] / 2)
    if jp:  # japońska pieczątka w rogu, wycina sobie miejsce w ramce
        em = 40 * S; lit, sz = P.uloz(jp, "mincho", em, 0.10); x0, y0 = int(m.shape[1] - 70 * S - sz), 20 + h - g - 4 * S; cv2.rectangle(m, (x0 - 14 * S, y0 - 20 * S), (int(x0 + sz + 14 * S), m.shape[0]), 0, -1)
        for zn, u in lit: a, x, y, _ = P.glif("mincho", zn, em); P._dodaj(m, a, x0 + u + x, y0 + 26 * S + y)
    m = P.postrzep(m, 1.6 * S, 60 * S, 0.8 * S, z); return cv2.resize(_tusz(m, z), None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


@pam
def _na_kadrze(tekst, jp, x, y, szer, wys, kat, z, skala=100):  # odcisk położony na kadrze → maska kadru
    m = _odcisk(tekst, jp, szer, wys, z); h, w = m.shape; a = math.radians(kat); c, s = math.cos(a) * skala / 100, math.sin(a) * skala / 100; M = np.float32([[c, s, x - c * w / 2 - s * h / 2], [-s, c, y + s * w / 2 - c * h / 2]]); return cv2.warpAffine(m, M, (W, H), flags=cv2.INTER_LINEAR)


def odbij(ob, m, barwa, kryje=1.0, mnozy=1.0):  # tusz na papierze: przepuszcza to, co pod nim (mnozy 1), albo kryje (0)
    y = np.flatnonzero(m.any(1))
    if not len(y): return
    s = slice(y[0], y[-1] + 1); a = m[s].astype(np.float32)[..., None] * (kryje / 255); r = ob[s].astype(np.float32); b = np.float32(barwa); ob[s] = (r * (1 - a) + a * (mnozy * r * (b + 26) / 255 + (1 - mnozy) * b)).clip(0, 255).astype(np.uint8)


# ------------------------------------------------------------------ tytuł w rubryce UWAGI
TYTUL = (("JUST A", 146), ("TWO", 262))


@pam
def _maska_tytulu(ktory):  # „JUST A” albo „TWO” jak odbite z wielkich gumowych liter → maska, środek linii
    t, cap = TYTUL[ktory]; S = 2; em = round(cap * S / P._duza("anton")); lit, sz = P.uloz(t, "anton", em, 0.045); m = np.zeros((int(cap * S * 1.25), int(sz) + 60), np.uint8)
    for zn, u in lit:
        a, x, y, _ = P.glif("anton", zn, em)
        if a is not None: P._dodaj(m, a, 30 + u + x, int(cap * S * 1.1) + y)
    m = P.postrzep(m, 2.4, 90, 1.4, 5 + ktory); return cv2.resize(_tusz(m, 21 + ktory, 0.97), None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


MIEJSCA = ((70, 1158), (64, 1440))  # lewy koniec linii pisma „JUST A” i „TWO”


@pam
def _jp_tytul():
    return napis_pionowy("ただの2", 122, "syuku", 0.30, 0.034, (206, 28, 44), 0.0, 0.94, 5)


@pam
def _ulozona():  # kartka leży na blacie o 2 stopnie krzywo → kadr
    A = _kartka(); a = math.radians(1.6); c, s = math.cos(a), math.sin(a); x, y = A.shape[1] / 2, A.shape[0] / 2; return cv2.warpAffine(A, np.float32([[c, s, W / 2 - c * x - s * y], [-s, c, H / 2 + s * x - c * y]]), (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT)


def _krzywo(m):  # maska albo duszek kadru położone tak samo krzywo jak kartka
    return cv2.warpAffine(m, cv2.getRotationMatrix2D((W / 2, H / 2), 1.6, 1.0), (W, H), flags=cv2.INTER_LINEAR)


# ------------------------------------------------------------------ scena „tytul3”
@od_do(S0["od"], S0["do"], 0)
def tytul3(k):
    e = k.f - SC.ZD["TYTUL"]; k.ob = _ulozona().copy(); u, v = 9, 12  # klatka, w której ląduje „JUST A”, i „TWO”
    if e >= u: _tytul_na_masce(k, e, u, v)
    odbij(k.ob, _na_kadrze("REJECTED", "不合格", 540, 880, 872, 236, 9.5, 7), CZER)
    dx, dy = drganie(e - 2, 16, 1) if e < u else drganie(e - v, 12, 2); s = 1.0 + 0.00055 * e
    M = np.float32([[s, 0, W / 2 * (1 - s) + dx], [0, s, 850 * (1 - s) + dy]]); k.ob = cv2.warpAffine(k.ob, M, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    if e < 4: _stopka(k, (1.05, 0.80, 0.42, 0.10)[max(0, e)])


@pam
def _tytul_maski(i):  # maska kadru: „JUST A” albo „TWO” na swoim miejscu, przed przekrzywieniem
    m = _maska_tytulu(i); A = np.zeros((H, W), np.uint8); cap = TYTUL[i][1]; x, y = MIEJSCA[i]; P._dodaj(A, m, x - 15, y - int(cap * 1.1)); return A


def _tytul_na_masce(k, e, u, v):
    for i, q in ((0, e - u), (1, e - v)):
        if q < 0: continue
        s = (1.16, 1.03, 1.0)[min(2, q)]; m = _tytul_maski(i); cx, cy = 320, MIEJSCA[i][1] - TYTUL[i][1] / 2
        odbij(k.ob, _krzywo(cv2.warpAffine(m, np.float32([[s, 0, cx * (1 - s)], [0, s, cy * (1 - s)]]), (W, H)) if s != 1 else m), DRUK, (0.75, 1, 1)[min(2, q)], 0.0)
    t = gladko((e - v - 3) / 11)
    if t > 0:
        d = _jp_tytul(); y = np.linspace(0, 1, d.shape[0], dtype=np.float32)[:, None, None]; wklej(k.ob, d if t >= 1 else (d * np.clip((t * 1.15 - y) / 0.15, 0, 1)).astype(np.uint8), 836, 1186, kat=1.6)


def _stopka(k, ile):  # czerwona guma pieczątki odjeżdża w górę kadru; ile: jaką część kadru jeszcze zakrywa
    y = min(H, int(H * ile)); g = np.float32([206, 20, 38]) + (6 * P.szum(H, W, 5, 3) + 7 * P.szum(H, W, 140, 4))[..., None]
    if y > 0:
        k.ob[:y] = g[H - y:].clip(0, 255); a = max(0, y - 46) if ile < 1 else y; k.ob[a:y] = (k.ob[a:y] * np.float32([0.55, 0.45, 0.60])).astype(np.uint8)
        c = np.linspace(0.45, 0, 90)[:max(0, min(90, H - y)), None, None]; k.ob[y:y + len(c)] = (k.ob[y:y + len(c)] * (1 - c)).astype(np.uint8)


# ------------------------------------------------------------------ „zapisani”, ujęcie 1: ta sama kartka, zielony odcisk
@pam
def _pod_odcisk():  # jasne pole pod zielonym odciskiem: czerwone litery pod spodem bledną i nie kłócą się z zielonymi
    q = ODCISK; m = np.zeros((H, W), np.uint8); a = math.radians(q["kat"]); c, s = math.cos(a), math.sin(a); r = [(u * (q["szer"] / 2 - 8), v * (q["wys"] / 2 - 8)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    cv2.fillPoly(m, [np.int32([(q["x"] + c * u + s * v, q["y"] - s * u + c * v) for u, v in r])], 255, cv2.LINE_AA); return cv2.GaussianBlur(m, (0, 0), 3)


@pam
def _dopisek():  # „TIMES” zieloną farbą, ręką urzędnika → maska, wielkość jak na kadrze
    S = 1.5; em = round(112 * S / P._duza("reka")); lit, sz = P.uloz("TIMES", "reka", em, 0.05); m = np.zeros((int(em * 1.3), int(sz) + 80), np.uint8)
    for zn, u in lit: a, x, y, _ = P.glif("reka", zn, em); P._dodaj(m, a, 40 + u + x, em + y)
    m, _, _ = P.przytnij(P.pedzlem(m, em, 0.30, 8, 0.030), 4); return cv2.resize(m, None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


@pam
def _stara():  # kartka z tytułem i czerwonym odciskiem, zanim przyszła zielona pieczątka
    A = _ulozona().copy()
    for i in (0, 1): odbij(A, _krzywo(_tytul_maski(i)), DRUK, 1.0, 0.0)
    odbij(A, _na_kadrze("REJECTED", "不合格", 540, 880, 872, 236, 9.5, 7), CZER, 0.85); return A


@od_do(Z1["od"], Z1["od"] + Z1["ujecia"][1], 0)
def przyjety(k):
    e = k.f - SC.ZD["pieczatka2"]; lapa = k.post; pod = k.ob; A = _stara().copy(); q = ODCISK
    if e >= 0: odbij(A, _pod_odcisk(), (250, 246, 234), 0.62, 0.0); odbij(A, _na_kadrze("APPROVED", "合格", q["x"], q["y"], q["szer"], q["wys"], q["kat"], 9), ZIEL, 1.0, 0.0)
    if e >= 13:  # „JUST A TWO” → „TIMES TWO”
        a, tt, x0, y0 = T.pociagniecie(((44, 1112, 18), (200, 1084, 34), (400, 1078, 32), (520, 1050, 14)), 31, 0.40, 0.4, 0.5); wklej(A, P.zloz([(T.odslon(a, tt, min(1, (e - 12) / 5)), ZIEL)]), x0, y0, trzymaj=(0, 0))
    if e >= 18:
        m = _dopisek(); m = (m * np.clip(((e - 17) / 10 * 1.12 - np.linspace(0, 1, m.shape[1], dtype=np.float32)) / 0.10, 0, 1)[None]).astype(np.uint8); wklej(A, P.zloz([(m, ZIEL)]), 756, 1176, kat=5.0)
    k.ob = A
    if lapa is not None: a = lapa.astype(np.float32)[..., None] / 255; k.ob = (A * (1 - a) + pod * a).astype(np.uint8)


P.DZWIEKI["pon"] = dict(g=(236, 255, 226), d=(236, 255, 226), kr=ZIEL, r=0.070, zew=[], bryla=(0.0, 0.05), nier=1.2, raster=False)


@od_do(SC.ZD["pieczatka2"], SC.ZD["pieczatka2"] + 13, 4)
def pon(k):  # „pon!”: stuk zielonej pieczątki, na jej dolnym rogu, na pustym papierze
    k.dz(SC.ZD["pieczatka2"], SC.ZD["pieczatka2"] + 13, 788, 1342, "ポンッ", "potta", 176, P.rzad(3, 1.05, 0.72, 10, 0.88), "pon", 6, "hop", 0.7, za=False, dryf=(0.6, -0.6))
