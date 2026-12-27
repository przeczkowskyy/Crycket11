# -*- coding: utf-8 -*-
"""Odcinek 2, końcówka w 2D: kapsuła i tata (948–1044), pastelowe zakończenie z naklejkami i listą „w roli złoczyńcy” (1092–1140), koperta (1144), szalik „TO BE CONTINUED” i つづく (1182–1198; przed 1199 wszystko znika, bo film się zapętla). Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, H, W, pam, wklej
from nakladki_os import od_do, wali, hop, zwalnia
from nakladki_wspolne import FARBY, ROZ, SLIWKA, SZ, _chmury, _koronka, _kratka, _lista, _obrys, _promienie, _serwetka, _szalik_napis, _tsuzuku, kreski, naklejka, rz, serce, skup
from nakladki_sceny import motylek


# ------------------------------------------------------------------ 948 kapsuła, 972 tata, 984 łzy, 996 przytulenie, 1014 korona
KAPS = (540, 900)  # środek kapsuły, gdy się otwiera


@od_do(948, 964, 3)
def niosa(k):
    k.dz(949, 963, 820, 470, "ふわ…", "potta", 92, rz(3, 1.0, 0.86, 10, 0.88), "cichy", 6, "cicho", za=False, dryf=(-0.8, 1.6), z=500)
    k.dz(953, 964, 200, 640, "ひらひら", "potta", 58, rz(4, 1.0, 0.86, 14, 0.90, fala=0.16), "cichy", -6, "cicho", za=False, dryf=(0.9, 1.2), z=504)


@od_do(964, 972, 1)
def swiatlo_kapsuly(k):
    e = k.f - 964; skup(k, *KAPS, 260 + 34 * e, 320 + 40 * e, 84, 0.026, (255, 244, 186), 0.9 - 0.10 * e, 0.5)


@od_do(964, 972, 3)
def otwiera(k):
    k.dz(964, 972, 500, 330, "パカッ", "dela", 186, rz(3, 1.0, 1.12, 8, 0.90), "zloty", 4, "bum", 0.7, z=510)


@od_do(976, 984, 4)
def blysk_korony(k):  # sam błysk jest w obrazie 3D
    k.dz(977, 984, 760, 420, "キラーン", "reggae", 104, rz(4, 0.9, 1.0, 14, 0.86), "zloty", 4, "hop", za=False, z=520)


@od_do(984, 996, 3)
def lzy_i_tuptanie(k):
    k.dz(984, 994, 210, 330, "ドバーッ", "dela", 128, rz(4, 0.92, 1.12, -8, 0.88), "jasny", 0, "bum", 0.6, z=530)
    for i, od in enumerate((986, 989, 992)): k.dz(od, od + 7, (838, 900, 806)[i], (1130, 1060, 1010)[i], "トテ", "potta", 62, rz(2, 1.0, 0.86, 6, 0.9), "maly", (8, -7, 6)[i], "hop", za=False, dryf=(-2, -2), z=540 + i)


@od_do(996, 1018, 3)
def przytula(k):
    k.dz(996, 1008, 214, 372, "ぎゅっ！", "potta", 142, ((0, 0, 1, -8), (0.80, 0.26, 0.78, 6), (1.44, 0.04, 0.78, 12), (2.0, 0.10, 0.9, 10)), "slodki", 6, "hop", 0.7, dryf=(0, -0.7), z=550)
    if k.f < 1002: kreski(k, 540, 800, 380, 480, 11, 9, 0, 360, BIEL, 6, 1.0 - 0.13 * (k.f - 996), 4, za=True)
    for i, (q, x, y, s) in enumerate(((999, 800, 520, 0.72), (1003, 880, 640, 0.52), (1006, 170, 560, 0.60))):  # serduszka z klocków lecą w górę
        a = k.f - q
        if 0 <= a < 12: wklej(k.ob, serce(9), x + 16 * math.sin(0.35 * a + i), y - 9 * a, s * hop(a, 0.8) * min(1, (12 - a) / 4), kat=9 * math.sin(0.3 * a + i))


GORYL = (850, 250)  # goryl, który ryczy ze wzruszenia
GLOWA = (500, 900)  # głowa małego, na której ląduje korona


@od_do(1008, 1030, 3)
def korona_dla_malego(k):  # wszystko malutkie: tu ma być spokojnie
    k.dz(1008, 1022, *GORYL, "うおぉん", "potta", 62, rz(4, 1.0, 0.86, 10, 0.86), "cichy", 5, "hop", 0.6, za=False, drzy=1.6, z=560)
    k.dz(1014, 1020, GLOWA[0] + 170, GLOWA[1] - 120, "ちょこん", "potta", 54, rz(4, 1.0, 0.86, 8, 0.88), "malyz", 5, "hop", za=False, z=564)
    k.dz(1020, 1030, GLOWA[0] + 180, GLOWA[1] - 40, "ずるっ", "potta", 58, rz(3, 1.0, 0.86, -14, 0.86), "maly", -6, "hop", za=False, dryf=(0, 1.4), z=568)


# ------------------------------------------------------------------ KAWAII: pastele, wełna i osiem rąk
@pam
def klebek(r, barwa, cien):  # naklejka: kłębek włóczki z nitką i dwoma drutami → duszek
    S = 3; b = int(3.8 * r * S); c = b / 2; R = r * S; A, B, N, D, G = (np.zeros((b, b), np.uint8) for _ in range(5)); q = lambda p: [np.round((np.float64(p) * R + c) * 16).astype(np.int32)]
    for z in (-1, 1):  # druty wbite na krzyż, z gałkami
        cv2.polylines(D, q([(z * 0.95, -1.20), (-z * 0.80, 0.86)]), False, 255, int(0.13 * R), cv2.LINE_AA, 4); cv2.circle(G, (int(c + z * 0.98 * R), int(c - 1.24 * R)), int(0.17 * R), 255, -1, cv2.LINE_AA)
    cv2.circle(A, (int(c), int(c)), int(0.86 * R), 255, -1, cv2.LINE_AA); n = T.krzywa([(0.60, 0.62, 1), (0.98, 0.92, 1), (1.30, 0.72, 1), (1.42, 0.98, 1)], 0.03)[:, :2]; cv2.polylines(N, q(n), False, 255, int(0.10 * R), cv2.LINE_AA, 4)
    for kat, ile in ((25, 5), (-50, 4), (100, 3)):  # zwoje: łuki w trzech kierunkach
        a = math.radians(kat); t = np.linspace(-1.15, 1.15, 30)
        for i in range(ile):
            o = (i - (ile - 1) / 2) * 0.24 + (0.30 if kat == 100 else 0); x, y = np.sin(t) * 0.80, o + 0.16 * np.cos(t); m = x * x + y * y < 0.66; p = np.stack([x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)], 1)[m]
            if len(p) > 2: cv2.polylines(B, q(p), False, 255, int(0.050 * R), cv2.LINE_AA, 4)
    y = np.arange(b, dtype=np.float32)[:, None] / R - c / R; lico = np.where((y > 0.26 + 0.10 * P.szum(b, b, R * 0.7, 3))[..., None], np.float32(cien), np.float32(barwa)); U = cv2.max(cv2.max(A, N), cv2.max(D, G)); kr = lambda m: (P.obwodka(m, R * 0.055), SLIWKA)
    return P.zloz(_obrys(U, R) + [kr(D), (D, (255, 226, 150)), kr(G), (G, (255, 122, 172)), kr(N), (N, barwa), kr(A), (A, lico), (cv2.min(B, A), SLIWKA)], S)


@pam
def motyl_naklejka(r, barwa, cien):  # motyl z burzy, już pastelowy, z białym brzegiem
    d = motylek(r, 1.0, barwa, cien, SLIWKA, 0.055); a = P.zapas(np.ascontiguousarray(d[..., 3]), 24); q = P.zapas(d[..., 0], 24); n = np.zeros((*a.shape, 4), np.uint8); n[24:-24, 24:-24] = d; w = P.zloz([(P.obwodka(a, r * 0.17), (214, 170, 226)), (P.obwodka(a, r * 0.14), BIEL)]).astype(np.uint16)
    return ((w * (255 - n[..., 3:].astype(np.uint16)) + 127) // 255 + n).clip(0, 255).astype(np.uint8)


WELNA = (((255, 150, 200), (240, 100, 164)), ((196, 160, 255), (154, 114, 240)), ((140, 206, 255), (92, 160, 244)))  # róż, fiolet, błękit: barwy swetrów
ROZSYP = {0: ((104, 560, 54, "klebek", 0), (1000, 540, 50, "serce", 1), (80, 1000, 50, "motyl", 2), (1000, 1080, 56, "klebek", 1), (66, 250, 40, "kwiatek", 1), (1014, 800, 40, "lapka", 0), (120, 1236, 46, "gwiazda", 3), (980, 1240, 44, "kwiatek", 2), (300, 520, 34, "lapka", 3), (760, 500, 34, "motyl", 1)),
          1: ((74, 260, 56, "klebek", 1), (996, 300, 58, "serce", 1), (1016, 520, 46, "motyl", 2), (64, 600, 46, "gwiazda", 3), (820, 200, 44, "klebek", 2), (66, 1540, 56, "serce", 2), (1000, 1560, 58, "kokarda", 1), (1012, 800, 40, "lapka", 3), (290, 200, 40, "motyl", 1), (540, 170, 36, "serce", 2))}


@od_do(1092, 1140, 0)
def kawaii(k):
    e = k.f - 1092; nr = e // 12; uj = e // 24; t = e % 12; bit = math.exp(-0.42 * t); kr = _kratka(nr); n = kr.shape[1] - W; p = (3 * e) % n; ob = kr[:, p:p + W].copy()
    cx, cy = ((540, 860), (540, 700))[uj]; _promienie(ob, cx, cy, 1.4 * e)
    wklej(ob, _serwetka(520), cx, cy, (1.0, 0.98)[uj] * (1 + 0.05 * bit), kat=-1.1 * e, kryje=0.90)
    for x, y, r, co, f in ROZSYP[uj]:
        s = (1 + 0.16 * bit * (1 if (nr + f) % 2 else -0.6)) * (hop(e - 24 * uj - f * 0.7, 0.8) if e - 24 * uj < 9 else 1); d = klebek(r, *WELNA[f % 3]) if co == "klebek" else motyl_naklejka(r, *((186, 246, 214), (110, 214, 176)) if f % 2 else ((255, 186, 218), (246, 130, 186))) if co == "motyl" else naklejka(co, r, *FARBY[co])
        wklej(ob, d, x + 7 * math.sin(0.26 * e + f * 2), y + 9 * math.cos(0.26 * e + f * 1.7), s, kat=(9 if (nr + f) % 2 else -9) * (1 - 0.4 * bit) + 3 * math.sin(0.4 * e + f))
    for i, (z, h, b, y, v) in enumerate(((5, 96, (255, 232, 244), 1490, 1.6), (9, 120, (255, 255, 255), 1600, -2.2))):
        wklej(ob, _chmury(z, h, b), W / 2 + v * (e - 24), y + 60 * uj - 12 * bit * (1 - i) + 190, trzymaj=(0.5, 0.5))
    ko = _koronka(ROZ); wklej(ob, ko, W / 2, 0, trzymaj=(0.5, 0)); wklej(ob, ko[::-1], W / 2, H, trzymaj=(0.5, 1))
    if k.post is not None:  # postacie jak wycięte naklejki: cień, biały brzeg, obraz
        m = k.za(True); d = cv2.resize(cv2.dilate(cv2.resize(m, (W // 2, H // 2), interpolation=cv2.INTER_AREA), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15))), (W, H), interpolation=cv2.INTER_LINEAR)
        P.barwa(ob, cv2.warpAffine(d, np.float32([[1, 0, 12], [0, 1, 16]]), (W, H)), SLIWKA, 0.26); P.barwa(ob, d, BIEL); q = m[..., None].astype(np.uint16); ob = ((ob * (255 - q) + k.ob * q + 127) // 255).astype(np.uint8)
    k.ob[:] = ob


@od_do(1093, 1116, 4)
def lista_zloczyncy(k):  # czarny charakter … panna Osiem
    _lista(k, 1093, 340, 2.0, (("THE VILLAIN", 46, BIEL, "wisnia", 1), ("♥", 34, (255, 122, 172), "pop", 3), ("悪役", 42, BIEL, "pop", 4)), ((6, "LADY EIGHT-CHAN", (255, 246, 170)),), 58, ((206, 112, 226), (160, 70, 196)), (11, "手編み", (240, 74, 110), 872, 478), 690)


@od_do(1092, 1140, 3)
def druty_i_hmph(k):
    for i, od in enumerate(range(1094, 1114, 3)):  # cichutkie druty: przy samej robótce, z dala od buź
        k.dz(od, od + 6, (410, 612)[i % 2] + (i * 37) % 40 - 20, 884 + (i * 29) % 50, "カチ", "wisnia", 50, rz(2, 1.0, 0.92, 6, 0.92), "slodki", (8, -8)[i % 2], "hop", za=False, dryf=(0, -1.4), z=570 + i)
    k.dz(1128, 1139, 844, 470, "ぷいっ", "wisnia", 124, rz(3, 1.0, 0.86, 10, 0.86), "slodki", 6, "hop", 0.7, za=False, z=590)
    if 1128 <= k.f < 1133: kreski(k, 700, 620, 150, 210, 5, 8, 0, 90, BIEL, 5, 1 - 0.18 * (k.f - 1128), 3)


# ------------------------------------------------------------------ 1144 koperta spada na głowę
CZUB = (540, 1010)  # czubek głowy pingwina


@od_do(1144, 1152, 3)
def koperta(k):
    e = k.f - 1144; x, y = CZUB; k.dz(1144, 1152, x + 306, y + 236, "コツン", "potta", 74, rz(3, 1.0, 0.88, 10, 0.88), "maly", 6, "bum", 0.6, za=False, z=600)  # obok głowy, na kurtce gołębia: wyżej zasłaniałoby tatę
    if e < 4: kreski(k, x, y, 60, 96 + 10 * e, 7, 7, 20, 160, BIEL, 5, 1 - 0.2 * e, 2)
    if e >= 2:
        for i in range(3): a = 0.75 * e + i * 2.1; wklej(k.ob, naklejka("gwiazda", 17, *FARBY["gwiazda"]), x + 104 * math.cos(a), y - 4 + 26 * math.sin(a), hop(e - 2, 0.7) * (1 + 0.22 * math.sin(a)), kat=20 * math.sin(a))


# ------------------------------------------------------------------ 1182 TO BE CONTINUED na szaliku, つづく pędzlem
@od_do(1182, 1198, 5)
def ciag_dalszy(k):
    f = k.f; e = f - 1182; d = _szalik_napis(); h, w = d.shape[:2]; y, x = np.mgrid[0:h, 0:w].astype(np.float32); u = max(0, f - 1193) / 5
    A = 5.5 + 16 * math.exp(-0.35 * e) + 10 * u; y += A * np.sin(x / 92 - 0.72 * f) * np.clip((SZ + 40 - x) / 640, 0.10, 1.15)  # ogon trzepoce, grot leci prosto
    q = cv2.remap(d, x, y, cv2.INTER_LINEAR); dx = -1080 * (1 - zwalnia((e + 1) / 5, 3)) + 26 * math.exp(-0.5 * max(0, e - 3)) * (e > 2) + 1600 * u ** 2.0
    wklej(k.ob, q, 496 + dx, 1310, 0.97, kat=3.0)


@od_do(1184, 1197, 5)
def tsuzuku(k):
    for i, z in enumerate("つづく"):
        e = k.f - 1184 - 2 * i
        if e >= 0: wklej(k.ob, _tsuzuku(z), 146, 716 + 148 * i, wali(e, 0.5) * ((0.9, 0.62)[k.f - 1195] if k.f >= 1195 else 1), kat=(3, -2, 2)[i])
