# -*- coding: utf-8 -*-
"""Końcówka filmu anime w 2D: odgłosy przy mamie i kotku (948–1032), „pon!” otwieranych kapsuł, pastelowe zakończenie z naklejkami i żartobliwymi napisami końcowymi (1080–1128), strzałka z szalika „TO BE CONTINUED” i つづく (1158–1188). Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, H, TUSZ, W, pam, wklej
from nakladki_os import od_do, los, wali, hop, sprez, zwalnia
from nakladki_dzwieki import kreski, rz
from nakladki_liczby import serce
SLIWKA, ROZ, MALINA = (88, 52, 150), (255, 150, 196), (226, 62, 132)  # kreska pastelowego zakończenia, wstążki, serca


# ------------------------------------------------------------------ 948 kapsuła, 960 mama, 984 przytulenie, 1024 kotek
@od_do(948, 961, 3)
def laduje(k):
    k.dz(948, 954, 830, 452, "ぽすっ", "potta", 116, rz(3, 1.0, 0.86, 10, 0.86), "cichy", 6, "hop", 0.6)
    k.dz(954, 960, 792, 432, "ピキッ", "reggae", 104, rz(3, 0.86, 1.04, 14, 0.84), "jasny", 8, "bum", 0.5, drzy=2)
    k.dz(957, 960, 300, 470, "ピキッ", "reggae", 120, rz(3, 1.06, 0.86, -12, 0.84), "jasny", -6, "bum", 0.5, drzy=2)


@od_do(960, 969, 3)
def otwiera(k):
    k.dz(960, 968, 500, 330, "パカッ", "dela", 186, rz(3, 1.0, 1.12, 8, 0.90), "zloty", 4, "bum", 0.7)


@od_do(984, 1014, 3)
def przytula(k):
    k.dz(984, 1008, 214, 372, "ぎゅっ", "potta", 138, ((0, 0, 1, -8), (0.80, 0.26, 0.78, 6), (1.44, 0.04, 0.78, 12)), "slodki", 6, "hop", 0.7, dryf=(0, -0.7))
    if k.f < 990: kreski(k, 560, 600, 330, 420, 9, 9, 20, 160, BIEL, 6, 1.0 - 0.13 * (k.f - 984), 4, za=True)
    for i, (q, x, y, s) in enumerate(((988, 800, 520, 0.72), (995, 870, 610, 0.52), (1002, 720, 470, 0.60))):  # serduszka z klocków lecą w górę
        a = k.f - q
        if 0 <= a < 20: wklej(k.ob, serce(9), x + 16 * math.sin(0.35 * a + i), y - 9 * a, s * hop(a, 0.8) * min(1, (20 - a) / 4), kat=9 * math.sin(0.3 * a + i))


@od_do(1023, 1032, 3)
def lezka(k):  # kotek udaje, że nic mu nie wpadło do oka
    k.dz(1024, 1032, 214, 330, "ぐすっ", "potta", 66, ((0, 0, 1, -6), (0.86, 0.05, 0.94, 4), (1.56, 0.12, 0.74, 8)), "cichy", 5, "hop", 0.5, za=False, drzy=1.2)
    a = k.f - 1025
    if 0 <= a < 7: wklej(k.ob, _kropla(26), 330 - 3 * a, 424 + 1.6 * a * a, hop(a, 0.7) * (1 if a < 5 else 0.6), kat=-12, za=None)


@pam
def _kropla(r):
    S = 4; b = 4 * r * S; A = np.zeros((b, b), np.uint8); t = np.linspace(0, 2 * math.pi, 60); x = np.sin(t) * np.sin(t / 2) ** 1.4 * 0.86; y = -np.cos(t) * 1.15
    cv2.fillPoly(A, [np.round(np.stack([b / 2 + x * r * S, b / 2 + y * r * S], 1) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    bl = np.zeros_like(A); cv2.ellipse(bl, (int(b / 2 - r * S * 0.26), int(b / 2 + r * S * 0.42)), (int(r * S * 0.13), int(r * S * 0.24)), 20, 0, 360, 255, -1, cv2.LINE_AA)
    return P.zloz([(P.obwodka(A, r * S * 0.16), TUSZ), (A, (134, 214, 255)), (bl, BIEL)], S)


# ------------------------------------------------------------------ 1032 wszystkie kapsuły naraz
@od_do(1032, 1044, 3)
def pon(k):
    for i, (od, x, y, em, st, kat) in enumerate(((1032, 210, 420, 150, "czerw", 10), (1034, 846, 366, 172, "zloty", -8), (1037, 480, 300, 128, "jasny", 4))):
        k.dz(od, 1043, x, y, "ポンッ", "potta", em, rz(3, 1.05, 0.70, 8 if i != 1 else -6, 0.88), st, kat, "hop", 0.8, z=600 + 10 * i)
        if od <= k.f < od + 5: kreski(k, x, y, em * 1.25, em * 1.6, 11, 8, 0, 360, BIEL, 5, 1 - 0.2 * (k.f - od), i)


# ------------------------------------------------------------------ KAWAII: tło, w które wklejone są postacie
TLA = ((255, 208, 226), (198, 240, 224), (255, 236, 178), (220, 212, 255))  # pastel na każde uderzenie: podobnie jasne, żeby nic nie błyskało


@pam
def _kratka(nr):  # kratka jak na obrusie, ukośna, większa od kadru: przesuwa się przez samo przycięcie
    p = 62.0; n = int(2 * p * math.sqrt(2)) + 2; y, x = np.mgrid[0:H, 0:W + n].astype(np.float32); u, v = (x + y) / math.sqrt(2), (x - y) / math.sqrt(2)
    s = lambda q: np.clip(np.sin(q * math.pi / p) * p * 0.3 + 0.5, 0, 1); m = (s(u) + s(v)) * 0.5 * 0.42
    b = np.float32(TLA[nr]); return np.clip(b * (1 - m[..., None]) + 255 * m[..., None], 0, 255).astype(np.uint8)


@pam
def _pole(cx, cy):
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); return np.arctan2(y - cy, x - cx), np.hypot(x - cx, y - cy)


def _promienie(ob, cx, cy, obrot, n=9, kryje=0.42):  # miękkie promienie zza postaci
    a, r = _pole(cx, cy); m = np.clip(np.sin(n * (a + math.radians(obrot))) * r * 0.16 + 0.5, 0, 1) * np.clip((r - 60) / 420, 0, 1); P.barwa(ob, (m * 255).astype(np.uint8), BIEL, kryje)


@pam
def _serwetka(R):  # koronkowa serwetka za postacią
    S = 2; b = int(2.3 * R * S); c = b // 2; A = np.zeros((b, b), np.uint8); q = lambda r, a: (int((c + r * R * S * math.cos(a)) * 16), int((c + r * R * S * math.sin(a)) * 16)); k = lambda A, r, a, pr, v: cv2.circle(A, q(r, a), int(pr * R * S * 16), v, -1, cv2.LINE_AA, 4)
    cv2.circle(A, (c, c), int(R * S * 0.985), 255, -1, cv2.LINE_AA); n = 28; al = [2 * math.pi * i / n for i in range(n)]; pol = math.pi / n
    for a in al: k(A, 1.0, a, 0.118, 255)
    for a in al:
        k(A, 1.015, a, 0.052, 0); k(A, 0.905, a + pol, 0.026, 0)
        x, y = q(0.795, a); cv2.ellipse(A, (x, y), (int(0.062 * R * S * 16), int(0.030 * R * S * 16)), math.degrees(a), 0, 360, 0, -1, cv2.LINE_AA, 4)
        k(A, 0.695, a + pol, 0.020, 0)
    o = cv2.subtract(P.obwodka(A, R * S * 0.007), A)
    return P.zloz([(o, (214, 170, 226)), (A, (255, 252, 254))], S)


def _obrys(A, r, kreska=0.055, biala=0.15):  # od spodu: kreska, biały brzeg naklejki, cienka kreska kształtu
    return [(P.obwodka(A, r * (kreska + biala + 0.035)), (214, 170, 226)), (P.obwodka(A, r * (kreska + biala)), BIEL), (P.obwodka(A, r * kreska), SLIWKA)]


@pam
def naklejka(co, r, barwa, cien):  # naklejka: serce, gwiazda, kokarda, łapka, kwiatek → duszek
    S = 3; b = int(3.4 * r * S); c = b / 2; A, B, L = np.zeros((b, b), np.uint8), np.zeros((b, b), np.uint8), np.zeros((b, b), np.uint8); R = r * S; pk = lambda p: [np.round((np.float64(p) * R + c) * 16).astype(np.int32)]; f = lambda M, p, v=255: cv2.fillPoly(M, pk(p), v, cv2.LINE_AA, 4)
    kolo = lambda M, x, y, a, h=None, kat=0, v=255: cv2.ellipse(M, (int((c + x * R) * 16), int((c + y * R) * 16)), (int(a * R * 16), int((h or a) * R * 16)), kat, 0, 360, v, -1, cv2.LINE_AA, 4)
    if co == "serce":
        t = np.linspace(0, 2 * math.pi, 90); f(A, np.stack([np.sin(t) ** 3 * 1.02, -(13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t)) / 15.5 - 0.10], 1)); kolo(L, -0.48, -0.42, 0.20, 0.13, -38); kolo(L, -0.72, -0.10, 0.07)
    elif co == "gwiazda":
        t = np.arange(10) * math.pi / 5 - math.pi / 2; q = np.where(np.arange(10) % 2, 0.48, 0.96); f(A, np.stack([q * np.cos(t), q * np.sin(t) + 0.04], 1)); A = P.obwodka(A, R * 0.13); kolo(L, -0.20, -0.34, 0.09, 0.20, 22); kolo(L, -0.34, -0.04, 0.06)
    elif co == "kokarda":
        for z in (-1, 1):
            f(A, [(0.02 * z, 0.05), (0.18 * z, 0.05), (0.72 * z, 0.96), (0.40 * z, 0.86), (0.24 * z, 1.06)])
            f(A, T.krzywa([(0, 0, 1), (0.40 * z, -0.44, 1), (0.98 * z, -0.58, 1), (1.16 * z, -0.04, 1), (0.98 * z, 0.46, 1), (0.40 * z, 0.30, 1), (0, 0, 1)], 0.03)[:, :2]); f(L, [(0.46 * z, -0.36), (0.88 * z, -0.46), (0.90 * z, -0.36), (0.50 * z, -0.26)]); f(B, [(0.10 * z, 0.0), (0.62 * z, -0.10), (0.64 * z, -0.02), (0.10 * z, 0.08)]); f(B, [(0.10 * z, 0.06), (0.54 * z, 0.16), (0.52 * z, 0.24)])
        A = P.obwodka(A, R * 0.05)
    elif co == "lapka":
        kolo(A, 0, 0.36, 0.56, 0.46)
        for x, y, kat in ((-0.74, -0.10, -28), (-0.29, -0.56, -10), (0.29, -0.56, 10), (0.74, -0.10, 28)): kolo(A, x, y, 0.21, 0.28, kat)
        kolo(L, -0.18, 0.20, 0.14, 0.08, -20)
    else:
        for i in range(5): t = 2 * math.pi * i / 5 - math.pi / 2; kolo(A, 0.56 * math.cos(t), 0.56 * math.sin(t), 0.40)
        kolo(L, 0, 0, 0.26)
    y = np.arange(b, dtype=np.float32)[:, None] / R - c / R; lico = np.where((y > 0.22 + 0.10 * P.szum(b, b, R * 0.7, 3))[..., None], np.float32(cien), np.float32(barwa)); w = _obrys(A, R) + [(A, lico)]
    if co == "kokarda": g = np.zeros_like(A); kolo(g, 0, 0, 0.21, 0.24); w += [(cv2.min(B, A), SLIWKA), (P.obwodka(g, R * 0.05), SLIWKA), (g, barwa)]
    return P.zloz(w + [(cv2.min(L, A), (255, 236, 150) if co == "kwiatek" else BIEL)], S)


@pam
def _chmury(z, h, barwa):  # pas pierzastych chmur szerszy od kadru; h: wysokość kłębów
    S = 2; w = W + 320; g = 330; A = np.zeros((560 * S, w * S), np.uint8); r = np.random.default_rng(z); kol = []; x = -60.0
    while x < w + 60:
        q = h * r.uniform(0.62, 1.0); y = g - q * r.uniform(0.05, 0.42); kol.append((x, y, q)); x += q * r.uniform(0.95, 1.25)
    cv2.rectangle(A, (0, g * S), (w * S, 560 * S), 255, -1)
    for x, y, q in kol: cv2.circle(A, (int(x * S), int(y * S)), int(q * S), 255, -1, cv2.LINE_AA)
    c = np.zeros_like(A)
    for x, y, q in kol: cv2.ellipse(c, (int(x * S), int((y + q * 0.10) * S)), (int(q * 0.80 * S), int(q * 0.80 * S)), 0, 200, 262, 255, int(5 * S), cv2.LINE_AA)  # łuk światła na kłębie
    y = np.arange(560 * S, dtype=np.float32)[:, None] / S; t = np.clip((y - g + h * 0.25 + 14 * P.szum(560 * S, w * S, 90 * S, z)) / (h * 1.5), 0, 1)[..., None]; lico = np.float32(barwa) * (1 - t) + np.float32((255, 206, 228)) * t
    return P.zloz([(P.obwodka(A, 5 * S), (190, 160, 226)), (A, lico), (c, BIEL)], S)


@pam
def _koronka(barwa):  # koronkowy brzeg kadru ze wstążką
    S = 2; h = 130; A = np.zeros((h * S, W * S), np.uint8); cv2.rectangle(A, (0, 0), (W * S, 66 * S), 255, -1); n = 18; sz = W / n
    for i in range(n + 1): cv2.circle(A, (int(i * sz * S), 68 * S), int(sz * 0.52 * S), 255, -1, cv2.LINE_AA)
    for i in range(n + 1): cv2.circle(A, (int(i * sz * S), 74 * S), int(sz * 0.20 * S), 0, -1, cv2.LINE_AA); cv2.circle(A, (int((i + 0.5) * sz * S), 58 * S), int(sz * 0.10 * S), 0, -1, cv2.LINE_AA)
    w = np.zeros_like(A); cv2.rectangle(w, (0, 16 * S), (W * S, 42 * S), 255, -1); d = np.zeros_like(A)
    for i in range(0, W, 30): cv2.rectangle(d, (i * S, 28 * S), ((i + 16) * S, 31 * S), 255, -1)
    return P.zloz([(P.obwodka(A, 3 * S), (208, 166, 224)), (A, BIEL), (w, barwa), (d, BIEL)], S)


ROZSYP = {0: ((118, 560, 50, "serce", 0), (1000, 560, 50, "gwiazda", 1), (90, 1010, 58, "kokarda", 2), (996, 1120, 52, "serce", 3), (70, 300, 40, "kwiatek", 1), (1010, 760, 40, "lapka", 0), (140, 1392, 54, "gwiazda", 3), (960, 1420, 46, "kwiatek", 2), (330, 480, 34, "lapka", 3), (770, 470, 34, "serce", 1)),
          1: ((70, 250, 56, "kokarda", 0), (1000, 300, 60, "serce", 1), (1020, 480, 44, "gwiazda", 2), (60, 560, 46, "gwiazda", 3), (850, 200, 42, "kwiatek", 0), (60, 1560, 56, "serce", 2), (1010, 1560, 58, "kokarda", 1), (1010, 760, 40, "lapka", 3), (300, 190, 38, "lapka", 1), (540, 170, 36, "serce", 2))}
FARBY = {"serce": ((255, 122, 172), (244, 84, 146)), "gwiazda": ((255, 226, 104), (255, 192, 70)), "kokarda": ((255, 138, 176), (236, 86, 142)), "lapka": ((190, 160, 255), (158, 122, 244)), "kwiatek": ((255, 255, 255), (232, 226, 255))}


@od_do(1080, 1128, 0)
def kawaii(k):
    e = k.f - 1080; nr = e // 12; uj = e // 24; t = e % 12; bit = math.exp(-0.42 * t); kr = _kratka(nr); n = kr.shape[1] - W; p = (3 * e) % n; ob = kr[:, p:p + W].copy()
    cx, cy = ((540, 860), (540, 600))[uj]; _promienie(ob, cx, cy, 1.4 * e)
    wklej(ob, _serwetka(520), cx, cy, (1.0, 0.98)[uj] * (1 + 0.05 * bit), kat=-1.1 * e, kryje=0.90)
    for x, y, r, co, f in ROZSYP[uj]:
        b, c = FARBY[co]; s = 1 + 0.16 * bit * (1 if (nr + f) % 2 else -0.6); wejscie = hop(e - 24 * uj - f * 0.7, 0.8) if e - 24 * uj < 9 else 1
        wklej(ob, naklejka(co, r, b, c), x + 7 * math.sin(0.26 * e + f * 2), y + 9 * math.cos(0.26 * e + f * 1.7), s * wejscie, kat=(9 if (nr + f) % 2 else -9) * (1 - 0.4 * bit) + 3 * math.sin(0.4 * e + f))
    for i, (z, h, b, y, v) in enumerate(((5, 96, (255, 232, 244), 1490, 1.6), (9, 120, (255, 255, 255), 1600, -2.2))):
        wklej(ob, _chmury(z, h, b), W / 2 + v * (e - 24), y + 60 * uj - 12 * bit * (1 - i) + 190, trzymaj=(0.5, 0.5))
    ko = _koronka(ROZ); wklej(ob, ko, W / 2, 0, trzymaj=(0.5, 0)); wklej(ob, ko[::-1], W / 2, H, trzymaj=(0.5, 1))
    if k.post is not None:  # postacie jak wycięte naklejki: cień, biały brzeg, obraz
        m = k.za(True); d = cv2.resize(cv2.dilate(cv2.resize(m, (W // 2, H // 2), interpolation=cv2.INTER_AREA), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15))), (W, H), interpolation=cv2.INTER_LINEAR)
        P.barwa(ob, cv2.warpAffine(d, np.float32([[1, 0, 12], [0, 1, 16]]), (W, H)), SLIWKA, 0.26); P.barwa(ob, d, BIEL); q = m[..., None].astype(np.uint16); ob = ((ob * (255 - q) + k.ob * q + 127) // 255).astype(np.uint8)
    k.ob[:] = ob


OKO = ((1104, 594, 500), (1108, 580, 513), (1112, 588, 443), (1116, 729, 686), (1120, 702, 580), (1124, 715, 500), (1127, 715, 580))  # gdzie jest mrugające oko goryla


@od_do(1105, 1128, 4)
def mruga(k):  # gwiazdka przy oku na każde uderzenie
    x, y = (float(np.interp(k.f, [q[0] for q in OKO], [q[i] for q in OKO])) for i in (1, 2))
    for i, (od, dx, dy, r) in enumerate(((1105, 118, -84, 150), (1109, 176, 10, 80), (1117, 128, -80, 150), (1121, 184, 14, 80))):
        a = k.f - od
        if 0 <= a < 8:
            s = (0.5, 1.15, 1.0, 0.92, 0.84, 0.7, 0.5, 0.25)[a]; k.blysk(x + dx, y + dy, r * s, r * 1.15 * s, SLIWKA, 0.9, 0.075, kat=6 * a); k.blysk(x + dx, y + dy, r * 0.88 * s, r * 1.02 * s, (255, 250, 206), 1.0, 0.052, kat=6 * a)


# napisy końcowe jak w endingu: rola ♥♥♥, pod nią na wstążce wykonawca i pieczątka od nauczyciela
@pam
def _wstazka(szer, h, barwa, cien):
    S = 2; zak = h * 0.72; w = int(szer + 2 * zak + 40); A, B = np.zeros((int(h * 1.7) * S, w * S), np.uint8), np.zeros((int(h * 1.7) * S, w * S), np.uint8); y0, x0 = h * 0.22, 20 + zak
    q = lambda p: [np.round(np.float64(p) * S * 16).astype(np.int32)]; o = h * 0.24
    for x, s in ((x0, -1), (x0 + szer, 1)):  # końce wstążki z wcięciem, schowane pod spód
        cv2.fillPoly(B, q([(x - s * h * 0.30, y0 + o), (x + s * zak, y0 + o), (x + s * (zak - h * 0.34), y0 + o + h * 0.5), (x + s * zak, y0 + o + h), (x - s * h * 0.30, y0 + o + h)]), 255, cv2.LINE_AA, 4)
    n = 24; g = [(x0 + szer * i / n, y0 - h * 0.045 * math.sin(math.pi * i / n)) for i in range(n + 1)]; cv2.fillPoly(A, q(g + [(x, y + h) for x, y in g[::-1]]), 255, cv2.LINE_AA, 4)
    sc = np.zeros_like(A)
    for i in range(int(szer / 26)):  # przeszycie
        for d in (0.12, 0.88): x = x0 + 14 + 26 * i; y = y0 + h * d - h * 0.045 * math.sin(math.pi * (x - x0) / szer); cv2.line(sc, (int(x * S), int(y * S)), (int((x + 13) * S), int(y * S)), 255, int(3 * S), cv2.LINE_AA)
    U = cv2.max(A, B); return P.zloz([(P.obwodka(U, h * S * 0.115), BIEL), (P.obwodka(U, h * S * 0.045), SLIWKA), (B, cien), (cv2.subtract(P.obwodka(A, h * S * 0.045), A), SLIWKA), (A, barwa), (cv2.min(sc, A), (255, 226, 240))], S)


@pam
def _slodki(tekst, wys, barwa=BIEL, font="wisnia", ob=0.11, kreska=SLIWKA):  # pękate litery z obwódką → duszek, szerokość samych liter
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(tekst, font, em, 0.06); p = int(wys * S * 0.4); A = np.zeros((int(wys * S * 1.5) + 2 * p, int(sz) + 2 * p), np.uint8); r = los(len(tekst), 5)
    for z, x in lit:
        m, a, b, _ = P.glif(font, z, em)
        if m is not None: P._dodaj(A, P.przeksztalc(m, 1, 1, 4 * r.normal()), p + x + a, p + wys * S * 1.1 + b)
    m = int(wys * S * ob * 1.6); A, _, _ = P.przytnij(A, m); return P.zloz([(P.obwodka(A, wys * S * ob), kreska), (A, barwa)], S), (A.shape[1] - 2 * m) / S


@pam
def _pieczatka(tekst, r, barwa):  # kwiatek, jaki nauczyciel stawia za dobrą pracę, z krótkim napisem
    S = 3; b = int(2.6 * r * S); c = b // 2; A = np.zeros((b, b), np.uint8); R = r * S
    for i in range(10): t = 2 * math.pi * i / 10; cv2.circle(A, (int(c + 0.80 * R * math.cos(t)), int(c + 0.80 * R * math.sin(t))), int(0.30 * R), 255, -1, cv2.LINE_AA)
    cv2.circle(A, (c, c), int(0.88 * R), 255, -1, cv2.LINE_AA); k = np.zeros_like(A); cv2.circle(k, (c, c), int(0.76 * R), 255, int(0.05 * R), cv2.LINE_AA); n = len(tekst); em = R * (1.02 if n == 2 else 0.60); t = np.zeros_like(A)
    for i, z in enumerate(tekst):
        g, _, _, _ = P.glif("pop", z, int(em)); P._dodaj(t, g, c + (i - (n - 1) / 2) * em * 0.86 - g.shape[1] / 2, c - g.shape[0] / 2)
    return P.zloz([(P.obwodka(A, R * 0.10), BIEL), (A, barwa), (k, BIEL), (P.obwodka(t, R * 0.02), BIEL)], S)


def _lista(k, od, y, kat, rola, slowa, wys, wstazka, stempel, szer=800, lewo=None):  # rola nad wstążką, słowa wskakują po kolei, na końcu pieczątka
    e = k.f - od; bit = 0.03 * math.exp(-0.5 * (k.f % 12)); wklej(k.ob, _wstazka(szer, 134, *wstazka), 500, y + 8, sprez(e, 0.5, 0.6, 1.2) + bit, kat=kat); a = math.radians(kat); q = lambda x, dy: (500 + (x - 500) * math.cos(a) + dy * math.sin(a), y + dy * math.cos(a) - (x - 500) * math.sin(a))
    r = [(_slodki(t, h, b, f), g) for t, h, b, f, g in rola]; sz = sum(d[1] for d, _ in r) + 26 * (len(r) - 1); x = 500 - sz / 2 if lewo is None else lewo
    for i, ((d, s), g) in enumerate(r):
        if e >= g: wklej(k.ob, d, *q(x + s / 2, -112), hop(e - g, 0.6), kat=kat)
        x += s + 26
    d = [_slodki(t, wys, b) for _, t, b in slowa]; odst = wys * 0.50; sz = sum(s for _, s in d) + odst * (len(d) - 1); x = 500 - sz / 2
    for (g, _, _), (o, s) in zip(slowa, d):
        if e >= g: wklej(k.ob, o, *q(x + s / 2, 0), wali(e - g, 0.42 if g == slowa[0][0] else 0.16) + bit, kat=kat)
        x += s + odst
    g, t, b, sx, sy = stempel
    if e >= g: wklej(k.ob, _pieczatka(t, 58, b), sx, sy, wali(e - g, 1.0), kat=12)


@od_do(1081, 1104, 4)
def lista_zloczynca(k):  # czarny charakter … goryl we własnej osobie
    _lista(k, 1081, 330, 2.0, (("THE VILLAIN", 46, BIEL, "wisnia", 1), ("♥", 34, (255, 122, 172), "pop", 3), ("悪役", 42, BIEL, "pop", 4)), ((8, "GORILLA-CHAN", (255, 246, 170)),), 65, ((255, 126, 176), (222, 78, 140)), (12, "本人", (240, 74, 110), 890, 440), 770)


@od_do(1105, 1128, 4)
def lista_goryl(k):  # goryl … w sumie bardzo miły
    _lista(k, 1105, 1326, -2.0, (("GORILLA-CHAN", 46, BIEL, "wisnia", 1), ("♥", 34, (255, 122, 172), "pop", 3), ("ゴリちゃん", 40, BIEL, "pop", 4)), ((4, "ACTUALLY", BIEL), (7, "VERY", BIEL), (10, "NICE", (255, 246, 170))), 54, ((150, 108, 240), (112, 74, 204)), (15, "いい子", (240, 74, 110), 876, 1042), 876, 104)


@od_do(1082, 1128, 3)
def kyurun(k):
    k.dz(1092, 1104, 180, 1222, "きゅるん", "wisnia", 92, rz(4, 0.86, 1.06, 12, 0.88), "slodki", 4, "hop", 0.7, za=False, dryf=(0.6, -1.0))
    k.dz(1105, 1115, 858, 548, "パチッ", "wisnia", 110, rz(3, 1.0, 0.86, 10, 0.86), "slodki", 6, "hop", 0.7)


# ------------------------------------------------------------------ 1158 TO BE CONTINUED na szaliku, つづく pędzlem
SZ, WS = 890, 172  # szalik: długość i wysokość z grotem


@pam
def _szalik():  # robiony na drutach szalik z grotem w prawo, na nim napis → duszek z zapasem na falowanie
    S = 2; Z = 60; w, h = (SZ + 2 * Z) * S, (WS + 2 * Z) * S; A = np.zeros((h, w), np.uint8); q = lambda p: [np.round((np.float64(p) + Z) * S * 16).astype(np.int32)]; g, d, t = 30, WS - 30, 118
    cv2.fillPoly(A, q([(t, g), (690, g), (680, 2), (SZ - 8, WS / 2), (680, WS - 2), (690, d), (t, d)]), 255, cv2.LINE_AA, 4); fr = np.zeros_like(A); r = np.random.default_rng(4)
    for i in range(9):  # frędzle
        y = g + 7 + (d - g - 14) * i / 8; c = T.krzywa([(t + 6, y, 1), (t - 34, y + r.normal() * 5, 1), (t - 74 - 18 * r.random(), y + (y - WS / 2) * 0.22 + r.normal() * 7, 1)], 2.0)[:, :2]; cv2.polylines(fr, q(c), False, 255, int(9 * S), cv2.LINE_AA, 4)
    A = P.postrzep(A, 2.4 * S, 40 * S, 0.9 * S, 5); y, x = np.mgrid[0:h, 0:w].astype(np.float32); X, Y = x / S - Z, y / S - Z
    ow, os_ = 23.0, 19.0; kol = np.floor(Y / ow); u = np.abs((Y / ow - kol) - 0.5) * 2; v = ((X - 9.5 * (1 - u)) / os_) % 1.0  # oczka: rzędy małych „V” leżących wzdłuż szalika
    ocz = np.clip(1.25 - np.abs(v - 0.5) * 2.5, 0, 1) * np.clip((1 - np.abs(u * 2 - 1.05)) * 2.2, 0, 1); ocz = cv2.GaussianBlur(ocz, (0, 0), 1.0 * S)
    zl = ((X > t + 14) & (X < t + 40) | (X > t + 58) & (X < t + 84) | (X > 648) & (X < 674))[..., None]; jas, cie = np.where(zl, np.float32((255, 208, 92)), np.float32((240, 54, 70))), np.where(zl, np.float32((206, 132, 34)), np.float32((158, 14, 46)))
    lico = cie + (jas - cie) * ocz[..., None]; lico = lico * (1 - 0.22 * np.clip((Y - WS * 0.62) / 40, 0, 1))[..., None]
    U = cv2.max(A, fr); o = P.obwodka(U, 7.5 * S, 3, 0.18); return P.zloz([(P.wyciagnij(o, 3 * S, 9 * S), TUSZ), (o, TUSZ), (fr, np.where((np.floor(Y / 14) % 2 > 0)[..., None], np.float32((240, 54, 70)), np.float32((255, 200, 84)))), (A, lico)], S)


@pam
def _szalik_napis():
    d = _szalik().copy(); o, l, dx, dy, sz = P.slowo("TO BE CONTINUED", "anton", 74, "bialy", 3, 0.10, 0.05); s = 500 / sz; x, y = 60 + 392, 60 + WS / 2 + 1; rgb = d[..., :3].copy()
    for q in (o, l):
        T_ = np.zeros_like(d); a = cv2.resize(q, None, fx=s, fy=s, interpolation=cv2.INTER_AREA if s < 1 else cv2.INTER_LINEAR); X, Y = int(x - sz * s / 2 + dx * s), int(y + 37 * s + dy * s); T_[Y:Y + a.shape[0], X:X + a.shape[1]] = a
        i = 255 - T_[..., 3:].astype(np.uint16); d = ((d * i + 127) // 255).astype(np.uint8) + T_
    return d


@od_do(1158, 1188, 5)
def ciag_dalszy(k):
    f = k.f; e = f - 1158; d = _szalik_napis(); h, w = d.shape[:2]; y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    A = 5.5 + 16 * math.exp(-0.35 * e) + (10 * (f - 1182) / 6 if f > 1182 else 0); y += A * np.sin(x / 92 - 0.72 * f) * np.clip((SZ + 40 - x) / 640, 0.10, 1.15)  # ogon trzepoce, grot leci prosto
    q = cv2.remap(d, x, y, cv2.INTER_LINEAR); dx = -1080 * (1 - zwalnia(e / 6, 3)) + 26 * math.exp(-0.5 * max(0, e - 4)) * (e > 3) + (1500 * ((f - 1182) / 6) ** 2.2 if f > 1182 else 0)
    wklej(k.ob, q, 496 + dx, 1310, kat=3.0)


@pam
def _tsuzuku(z):  # jeden znak pędzlem: biel z granatową obwódką
    m = P.znak_pedzlem(z, 158, 0.42, 7 + ord(z) % 5, "boku", 0.030); m = P.zapas(m, 16); return P.zloz([(P.obwodka(m, 11, 5, 0.12), TUSZ), (m, BIEL)])


@od_do(1161, 1187, 5)
def tsuzuku(k):
    for i, z in enumerate("つづく"):
        e = k.f - 1161 - 3 * i
        if e >= 0: wklej(k.ob, _tsuzuku(z), 134, 716 + 148 * i, wali(e, 0.5) * ((0.9, 0.62)[k.f - 1185] if k.f >= 1185 else 1), kat=(3, -2, 2)[i])
