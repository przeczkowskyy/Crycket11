# -*- coding: utf-8 -*-
"""Odcinek 6, plansza tytułu (scena „tytul6”): ten sam papier, księżyc, śnieg i to samo czerwone pociągnięcie pędzla co na planszy odcinka 1, tylko że wstęgi nie nosi już pingwin.
Trzymają ją dwa kociaki na dwóch pagórkach, czarny z lewej i rudy z prawej. Wstęga najpierw faluje jak w odcinku 1, potem się napina, drży coraz mocniej i w klatce ZD „peka” pęka dokładnie w połowie; oba siadają na ogonach, każdy ze swoim kawałkiem.
Uderzenia rozkładają się między początkiem sceny a „peka”, więc plansza sama dopasuje się do głosu narratora."""
import math
import cv2
import numpy as np
import nakladki_nitka as N
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import CZERW, H, PAPIER, TUSZ, W, pam, wklej
from nakladki_os import drganie, gladko, los, od_do, przesun, sprez, wali, zwalnia
from nakladki_wspolne import _krople, napis_drukowany, napis_pionowy, pieczec, snieg
S6 = SC.SCENY["tytul6"]; T0 = SC.ZD["TYTUL"]; PEKA = SC.ZD["peka"]; D = PEKA - T0
NAPINA, TYTUL = round(0.24 * D), round(0.36 * D)  # klatki od T0: wstęga się napina, uderza tytuł
LAPA_L, LAPA_P = (206, 936), (874, 936)  # gdzie kociaki trzymają wstęgę


@pam
def _tlo():  # papier z odcinka 1: barwne niebo przechodzące w papier, księżyc, a zamiast góry dwa pagórki z pustką pośrodku
    A = T.papier().copy().astype(np.float32); y = np.arange(H, dtype=np.float32)[:, None]; n = P.szum(H, W, 210, 31)
    k = np.clip(1 - (y + 46 * n) / 640, 0, 1) ** 1.25 * 0.86; A = A * (1 - k[..., None]) + np.float32((62, 74, 146)) * k[..., None]
    k = np.clip((y - 1500 + 40 * n) / 520, 0, 1) ** 1.3 * 0.50; A = A * (1 - k[..., None]) + np.float32((126, 142, 196)) * k[..., None]; A = np.clip(A, 0, 255).astype(np.uint8)
    kr = np.zeros((H, W), np.uint8); cv2.circle(kr, (318, 452), 168, 255, -1, cv2.LINE_AA); kr = P.postrzep(kr, 3.0, 60, 1.0, 9); P.barwa(A, (kr * np.clip(1.15 + 0.35 * P.szum(H, W, 26, 44), 0, 1)).astype(np.uint8), (255, 247, 218), 0.95)
    dal = T.gora_tuszem(21, ((0, 900), (200, 850), (420, 905), (640, 800), (790, 720), (900, 770), (1080, 830)), 1060, 0.6, 380); P.barwa(A, dal, (92, 104, 164), 0.34)
    for z, p in ((12, ((0, 936), (90, 968), (180, 984), (262, 1010), (330, 1062), (400, 1130), (460, 1200), (1080, 1900))), (14, ((0, 1900), (620, 1200), (690, 1120), (756, 1056), (830, 1006), (910, 982), (1000, 964), (1080, 930)))):
        P.barwa(A, T.gora_tuszem(z, p, 1190, 0.25, 210), TUSZ, 0.62)
    return A


@pam
def kociak(h, barwa):  # kociak z profilu patrzy w prawo i trzyma wstęgę w łapkach → duszek; łapki w punkcie (0.80, 0.545) duszka
    S = 5; b = int(1.5 * h * S); A = np.zeros((b, b), np.uint8); q = lambda x, y: (int((0.70 + x) / 1.5 * b * 16), int((1.24 - y) / 1.5 * b * 16)); r = lambda v: int(v / 1.5 * b * 16)
    el = lambda x, y, a, c, kat=0, v=255: cv2.ellipse(A, q(x, y), (r(a), r(c)), kat, 0, 360, v, -1, cv2.LINE_AA, 4); wi = lambda p, v=255: cv2.fillPoly(A, [np.int32([q(*t) for t in p])], v, cv2.LINE_AA, 4)
    def kr(p, g):  # łapa albo ogon: gruba krzywa
        c = T.krzywa([(x, y, w) for x, y, w in p], 0.02)
        for x, y, w in c: cv2.circle(A, q(x, y), r(w * g), 255, -1, cv2.LINE_AA, 4)
    kr([(-0.16, 0.10, 1), (-0.36, 0.06, 1), (-0.52, 0.18, 1), (-0.50, 0.40, 0.9), (-0.38, 0.50, 0.7)], 0.052)
    el(-0.06, 0.29, 0.20, 0.27, 8); el(0.05, 0.075, 0.21, 0.072); el(-0.10, 0.10, 0.16, 0.10)  # tułów, nogi zaparte do przodu
    kr([(0.02, 0.40, 1), (0.16, 0.42, 1), (0.33, 0.43, 0.9)], 0.056); el(0.03, 0.72, 0.265, 0.225, -6)  # łapki, głowa
    wi([(-0.20, 0.80), (-0.20, 1.06), (-0.01, 0.92)]); wi([(0.09, 0.93), (0.25, 1.07), (0.27, 0.80)])
    A = P.postrzep(A, h * S * 0.010, h * S * 0.2, h * S * 0.004, 5); return P.zloz([(P.obwodka(A, h * S * 0.030), PAPIER), (A, barwa)], S)


CZARNY, RUDY = TUSZ, (226, 128, 44)


def _kot(A, h, barwa, x, y, kat, lustro=False):  # (x, y): łapki
    d = kociak(h, barwa); wklej(A, d if not lustro else np.ascontiguousarray(d[:, ::-1]), x, y, 1.0, 1.0, kat, trzymaj=(1.03 / 1.5 if not lustro else 1 - 1.03 / 1.5, 0.81 / 1.5))


# ------------------------------------------------------------------ wstęga
FALA = ((0, 0, 20), (0.10, 20, 46), (0.27, -4, 74), (0.46, 74, 94), (0.64, 86, 92), (0.82, 8, 74), (0.93, -26, 44), (1, 0, 20))  # (ułamek drogi między łapkami, o ile niżej, szerokość): kształt z odcinka 1
STRUNA = ((0, 0, 18), (0.10, 1, 32), (0.27, 2, 40), (0.46, 3, 42), (0.64, 3, 42), (0.82, 1, 38), (0.93, 0, 32), (1, 0, 18))


def _cala(e):  # punkty wstęgi, zanim pęknie
    q = e - NAPINA; luz = 1 - gladko(e / max(1, NAPINA) * 0.15) if q < 0 else 0.85 * math.exp(-0.75 * q) * math.cos(1.25 * q); nap = max(0.0, q / max(1, D - NAPINA)); d = N.struna(q, 10, 0.10, 2.5) + (0.8 + 4.5 * nap ** 2) * math.sin(2.7 * e) * (q >= 0)
    p = []
    for (t, y, w), (_, y1, w1) in zip(FALA, STRUNA):
        u = max(0.0, min(1.0, luz if q >= 0 else luz)); szyja = 1 - 0.42 * nap ** 1.6 * math.exp(-((t - 0.5) / 0.16) ** 2)  # przed pęknięciem wstęga robi się w środku cienka
        p.append((LAPA_L[0] + (LAPA_P[0] - LAPA_L[0]) * t, LAPA_L[1] + y * luz + y1 * (1 - luz) + d * math.sin(math.pi * t) + (0 if q >= 0 else 7 * math.sin(0.5 * e + 7 * t) * math.sin(math.pi * t)), (w * u + w1 * (1 - u)) * szyja))
    return p


# lewa połówka: prosta, w odrzucie, leżąca na pagórku; prawa jest jej lustrem
POLOWKA = (((0, 0, 18), (70, 1, 32), (150, 2, 40), (236, 3, 38), (334, 3, 26)), ((-4, 2, 18), (46, -52, 34), (112, -84, 44), (186, -64, 44), (236, -4, 34)), ((-8, 6, 18), (28, 30, 34), (74, 78, 46), (136, 122, 48), (196, 150, 40)))


def _polowka(q, bok):  # q: klatki od pęknięcia; bok: 1 lewa, −1 prawa
    a, b, c = POLOWKA; u, v = zwalnia((q + 1) / 4, 2), gladko((q - 2) / 9); w = []
    for i, (p, r, s) in enumerate(zip(a, b, c)):
        x, y, g = (p[j] * (1 - u) + (r[j] * (1 - v) + s[j] * v) * u for j in range(3)); y += 10 * math.exp(-0.18 * q) * math.sin(1.1 * q - 1.3 * i) * i / 4; w.append(((LAPA_L[0] + x) if bok > 0 else (LAPA_P[0] - x), LAPA_L[1] + y + (3 if bok < 0 else 0) * i, g))
    return w


PASKI = ((0.420, 0.435), (0.492, 0.508), (0.565, 0.580))  # trzy złote paski szalika: pęka dokładnie na środkowym, a po latach obie połówki zejdą się właśnie tu


def _maluj(A, m, x, y, zl):  # czerwień z cieniem niżej, jak w odcinku 1, i złote paski
    if m is None: return
    M = T.na_kadr(m, x, y); P.barwa(A, cv2.warpAffine(M, np.float32([[1, 0, 0], [0, 1, 8]]), (W, H)), (96, 20, 60), 0.28); P.barwa(A, M, CZERW); P.barwa(A, T.na_kadr(zl, x, y), (255, 202, 84))


def _wlokna(A, q):  # włókna w powietrzu po pęknięciu: cienkie kreski, nie krople
    if q > 13: return
    r = los(66); K = np.zeros((H, W), np.uint8); cx, cy = (LAPA_L[0] + LAPA_P[0]) / 2, LAPA_L[1] + 3
    for i in range(18):
        a, v, w = r.uniform(0, 2 * math.pi), r.uniform(8, 30), r.uniform(-0.5, 0.5); t = q + 1; x, y = cx + math.cos(a) * v * 9 * (1 - math.exp(-t / 5)), cy + math.sin(a) * v * 5 * (1 - math.exp(-t / 5)) + 0.55 * t * t; L = r.uniform(10, 26); b = a + w * t
        p = np.float64([(x + math.cos(b) * L * s, y + math.sin(b) * L * s + 5 * (s * s * 4 - 0.5)) for s in (-0.5, -0.25, 0, 0.25, 0.5)]); cv2.polylines(K, [np.round(p * 16).astype(np.int32)], False, 255, int(r.integers(2, 5)), cv2.LINE_AA, 4)
    P.barwa(A, K, CZERW, min(1, (14 - q) / 6))


# ------------------------------------------------------------------ plansza
def plansza(f):
    e = f - T0; q = f - PEKA; A = _tlo().copy(); snieg(A, e, 120, 5)
    if q < 0:
        L = 0.24 + 0.76 * zwalnia((e + 1) / max(2, NAPINA - 1), 2); p = _cala(e); dl = float(np.sum(np.hypot(*np.diff(np.float64(p)[:, :2], axis=0).T)))
        _maluj(A, *N.wstega(p, 8, 0.62, do=None if L >= 1 else dl * L, poczatek=0.2, koniec=0.25 if L >= 1 else 0.7, paski=PASKI)); kl = kp = 7 + 5 * gladko((e - NAPINA) / 4) + 1.2 * math.sin(2.7 * e) * (e >= NAPINA); dxl = dxp = 0.0
    else:
        for bok in (1, -1): _maluj(A, *N.wstega(_polowka(q, bok), 8, 0.62, poczatek=0.2, koniec=1.1, kawalek=(0, 0.5) if bok > 0 else (1.0, 0.5), paski=PASKI))
        kl = kp = 12 + 13 * zwalnia((q + 1) / 3) + 9 * math.exp(-0.28 * q) * math.sin(0.9 * q); dxl = dxp = 12 * zwalnia((q + 1) / 5)  # oba siadają na ogonach
    _kot(A, 176, CZARNY, LAPA_L[0] - dxl, LAPA_L[1] + (0 if q < 0 else 3), kl); _kot(A, 156, RUDY, LAPA_P[0] + dxp, LAPA_P[1] + (0 if q < 0 else 3), -kp, True)
    if q >= 0: _wlokna(A, q)
    wklej(A, napis_pionowy("第六話", 112, "syuku", 0.45, 0.020, TUSZ, 0.05, 1.02, 3), 862, 388, wali(e, 0.45))
    a = e - TYTUL
    if a >= 0:
        for nr, (t, em, x, y) in enumerate((("最後の", 164, 690, 216), ("パス", 246, 470, 286))):
            if a - nr >= 0: d = napis_pionowy(t, em, "syuku", 0.42, 0.024, TUSZ, 0.035, 0.98, 7 + nr); wklej(A, d, x, y + d.shape[0] / 2, wali(a - nr, 0.30))
        if a >= 3: wklej(A, pieczec(92), 862, 640, wali(a - 3, 0.7))
    for t, wys, x, y, b, ba, sw, sila, z in (("EPISODE 6", 58, 70, 1236, e, CZERW, 0.10, 0.22, 0), (" ".join(SC.OKLADKA["wiersze"]), 134, 66, 1398, a, TUSZ, 0.035, 0.08, 1)):
        if b >= 0: d, dx, dy = napis_drukowany(t, "anton", wys, ba, 0.10, sw, z); wklej(A, d, x + dx + d.shape[1] / 2, y + dy + d.shape[0] / 2, wali(b, sila))
    for kiedy, x, y, r, z in ((0, 862, 400, 270, 1), (TYTUL, 560, 560, 470, 2)):
        if e >= kiedy: wklej(A, _krople(z, r), x, y, min(1, 0.50 + 0.25 * (e - kiedy)))
    snieg(A, e + 40, 14, 9, -7, 11, 0.95, 2.4); dx, dy = drganie(q, 30, 6) if q >= 0 else drganie(e, 26, 1) if a < 0 else drganie(a, 34, 2); return przesun(A, 1.010 + 0.0009 * e, dx, dy, 500, 900)


@od_do(S6["od"], S6["do"], 0)
def tytul(k): k.ob = plansza(k.f)
