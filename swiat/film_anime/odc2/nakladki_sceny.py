# -*- coding: utf-8 -*-
"""Odcinek 2, całe obrazy rysowane w 2D: plansza odcinka (180–216), znaki 赤 青 合 za kotkiem, okładka pisma „EIGHT” (384–408), szok kotka, 胡蝶乱舞 rzędem na niebie nad motylem, 父 za tatą. Karta strzału i zaproszenie: nakladki_karty.py. Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
from PIL import Image, ImageDraw
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, CZERW, H, PAPIER, TUSZ, W, pam, wklej
from nakladki_os import od_do, los, wali, hop, gladko, zwalnia, przesun, drganie
from nakladki_wspolne import _krople, napis_drukowany, napis_pionowy, pieczec, znak
SZMARAGD, CSZMARAGD, JSZMARAGD = (24, 196, 142), (4, 46, 50), (150, 255, 196)  # burza: barwa, najciemniejszy cień, światło


# ------------------------------------------------------------------ maleńki złoty motyl
SKRZ_G = ((0.05, -0.10), (0.26, -0.62), (0.70, -0.92), (0.99, -0.74), (0.90, -0.30), (0.52, -0.03), (0.05, 0.03))  # prawe górne i dolne skrzydło: obrys w połówkach rozpiętości, y w dół
SKRZ_D = ((0.04, 0.02), (0.48, 0.07), (0.72, 0.32), (0.62, 0.66), (0.44, 0.86), (0.36, 0.62), (0.15, 0.46), (0.03, 0.18))


@pam
def motylek(r, otw=1.0, barwa=(255, 206, 60), cien=(236, 140, 24), kreska=TUSZ, grub=0.07):
    """Motyl malowany tuszem i złotem → duszek z tułowiem w środku. r: pół rozpiętości, otw: 1 skrzydła rozłożone, 0.15 złożone"""
    S = max(1, min(6, round(300 / r))); R = r * S; b = int(2.7 * R); c = b / 2; A, B, L, Z = (np.zeros((b, b), np.uint8) for _ in range(4))
    k = lambda p, z, s=1.0: [np.round(np.float64([(c + z * (x * s + 0.02 * (1 - s)) * otw * R, c + (y * s - 0.02 * (1 - s)) * R) for x, y in T.krzywa([(x, y, 1) for x, y in p], 0.03)[:, :2]]) * 16).astype(np.int32)]
    for z in (-1, 1):
        for p in (SKRZ_G, SKRZ_D): cv2.fillPoly(A, k(p, z), 255, cv2.LINE_AA, 4)
        cv2.fillPoly(L, k(SKRZ_G, z, 0.60), 255, cv2.LINE_AA, 4); cv2.fillPoly(L, k(SKRZ_D, z, 0.55), 255, cv2.LINE_AA, 4)
        for x, y in ((0.86, -0.62), (0.80, -0.40), (0.56, 0.52)): cv2.ellipse(Z, (int((c + z * x * otw * R) * 16), int((c + y * R) * 16)), (max(1, int(0.050 * otw * R * 16)), int(0.055 * R * 16)), 0, 0, 360, 255, -1, cv2.LINE_AA, 4)
        for x, y in ((0.60, -0.70), (0.84, -0.46), (0.52, -0.20), (0.56, 0.40)): cv2.line(B, (int(c + z * 0.05 * R), int(c - 0.04 * R)), (int(c + z * x * otw * R), int(c + y * R)), 255, max(1, round(0.030 * R)), cv2.LINE_AA)
        t = np.linspace(0, 1, 14); q = np.stack([c + z * R * (0.03 + 0.30 * t ** 1.5), c - R * (0.22 + 0.62 * t - 0.10 * t ** 3)], 1); cv2.polylines(B, [np.round(q * 16).astype(np.int32)], False, 255, max(1, round(0.045 * R)), cv2.LINE_AA, 4); cv2.circle(B, (int(q[-1, 0]), int(q[-1, 1])), max(1, round(0.055 * R)), 255, -1, cv2.LINE_AA)
    t = np.zeros_like(A); cv2.ellipse(t, (int(c), int(c + 0.10 * R)), (int(0.070 * R), int(0.40 * R)), 0, 0, 360, 255, -1, cv2.LINE_AA)
    A = P.postrzep(A, R * 0.012, R * 0.3, R * 0.004, 3); y = np.arange(b, dtype=np.float32)[:, None] / R - c / R; lico = np.where((y > -0.30 + 0.12 * P.szum(b, b, R * 0.5, 4))[..., None], np.float32(cien), np.float32(barwa))
    U = cv2.max(A, cv2.max(t, B)); return P.zloz([(P.obwodka(U, R * grub), kreska), (A, lico), (cv2.min(L, A), (255, 244, 176)), (cv2.min(B, A), kreska), (cv2.subtract(B, A), kreska), (Z, BIEL), (t, kreska)], S)


# ------------------------------------------------------------------ PLANSZA ODCINKA: jedno machnięcie, kręgi tuszu, burza
MX, MY = 540, 1040  # gdzie siedzi motyl
KREGI = ((92, 4), (140, 8), (206, 17), (292, 36), (392, 68), (512, 128), (690, 206), (926, 250), (1190, 300))  # promień i grubość: każdy krąg mniej więcej dwa razy mocniejszy


@pam
def _tlo2():  # papier, od góry nadciąga granat
    A = T.papier().copy().astype(np.float32); y, x = np.mgrid[0:H, 0:W].astype(np.float32); r = np.hypot(x - MX, (y - MY) * 1.0); n = P.szum(H, W, 230, 81)
    k = np.clip((r + 60 * n - 300) / 620, 0, 1) ** 1.1 * np.clip((MY + 130 - y) / 420, 0, 1) * 0.90; A = A * (1 - k[..., None]) + np.float32((64, 72, 150)) * k[..., None]
    k = np.clip((y - 1560 + 40 * n) / 460, 0, 1) ** 1.3 * 0.45; A = A * (1 - k[..., None]) + np.float32((126, 142, 196)) * k[..., None]
    k = np.exp(-(r / 170) ** 2) * 0.55; A = A * (1 - k[..., None]) + np.float32((255, 226, 130)) * k[..., None]  # ciepło wokół motyla
    return np.clip(A, 0, 255).astype(np.uint8)


@pam
def _krag(i):  # jeden krąg: łuk nad motylem malowany jednym ruchem od lewej do prawej
    R, g = KREGI[i]; r = np.random.default_rng(40 + i); a0, a1 = ((232, -58), (222, -44), (214, -36), (204, -26), (196, -18), (187, -8), (185, -6), (183, -4), (180, 0))[i]; n = 9 + i; p = []
    for j in range(n + 1):
        t = j / n; a = math.radians(a0 + (a1 - a0) * t); q = R * (1 + 0.010 * r.normal() + 0.06 * (t - 0.5) + 0.018 * math.sin(5 * t + i)); s = g * (0.50 + 0.80 * math.sin(math.pi * min(1, 0.10 + t)) ** 0.8) * (1 + 0.07 * r.normal())
        p.append((MX + q * math.cos(a), MY - q * math.sin(a), max(1.5, s)))
    return T.pociagniecie(tuple(p), 60 + i, 0.62 if i < 5 else 0.46, 0.3, 0.6 if i < 5 else 0.3, 0.035 if i < 5 else 0.018, S=2 if g < 60 else 1)


@pam
def _pilka_tuszem(r):  # piłka jednym ruchem pędzla: jasna, kilka ciemnych łat
    S = 6; b = int(2.6 * r * S); c = b // 2; A, B = np.zeros((b, b), np.uint8), np.zeros((b, b), np.uint8); cv2.circle(A, (c, c), r * S, 255, -1, cv2.LINE_AA)
    pieciokat = lambda x, y, q, o: cv2.fillPoly(B, [np.int32([(c + x * r * S + q * r * S * math.cos(o + 2 * math.pi * i / 5), c + y * r * S + q * r * S * math.sin(o + 2 * math.pi * i / 5)) for i in range(5)])], 255, cv2.LINE_AA)
    pieciokat(0.02, 0.04, 0.34, -1.57)
    for i in range(5): a = -1.57 + 2 * math.pi * i / 5; pieciokat(0.96 * math.cos(a), 0.96 * math.sin(a), 0.32, a); cv2.line(B, (int(c + 0.34 * r * S * math.cos(a)), int(c + 0.38 * r * S * math.sin(a))), (int(c + 0.72 * r * S * math.cos(a)), int(c + 0.72 * r * S * math.sin(a))), 255, int(0.07 * r * S))
    A = P.postrzep(A, r * S * 0.02, r * S * 0.6, r * S * 0.006, 2); return P.zloz([(P.obwodka(A, r * S * 0.13), TUSZ), (A, (255, 253, 246)), (cv2.min(B, A), TUSZ)], S)


@pam
def napis_poziomy(tekst, em, font, sucho, gruba, barwa, halo=0.0, bh=TUSZ, odstep=1.0, ziarno=0):  # znaki w rzędzie malowane pędzlem → duszek
    S = 1.5; e = em * S; A = np.zeros((int(e * 1.5), int(e * (odstep * len(tekst) + 0.6))), np.uint8)
    for i, z in enumerate(tekst):
        m, x, y, _ = P.glif(font, z, int(e))
        P._dodaj(A, m, e * (0.3 + odstep * i) + x, e * 1.12 + y)
    m, _, _ = P.przytnij(A, int(e * 0.14)); m = P.pedzlem(m, e, sucho, ziarno, gruba); return P.zloz(([(P.obwodka(m, e * halo, 5, 0.12), bh)] if halo else []) + [(m, barwa)], S)


def plansza_odcinka(e):  # e: klatka od 180; uderzenia w 0 i 12
    A = _tlo2().copy()
    ile = sum(e * 1.15 + 1.4 >= i for i in range(len(KREGI)))
    for i in range(ile):  # kręgi biegną od motyla na zewnątrz, każdy dwa razy mocniejszy, i dalej powoli wirują
        m, t, x, y = _krag(i); M = T.na_kadr(T.odslon(m, t, min(1, (e * 1.15 + 1.4 - i + 0.4) / 2.6)), x, y); s = 1 + 0.0030 * max(0, e - 9) * (1 + 0.10 * i); M = cv2.warpAffine(M, cv2.getRotationMatrix2D((MX, MY), -0.16 * e * (1.5 - 0.10 * i), s), (W, H))
        P.barwa(A, M, (206, 138, 20) if i == 0 else TUSZ, 0.96)
    z = los(12)  # złoty pył porwany z motyla w burzę
    for i in range(26):
        a = z.uniform(0.1, 3.04) - 0.03 * e; q = 70 + (z.uniform(0, 760) + 26 * e) % 760; g = z.uniform(2, 6.5) * (1.1 - q / 1100)
        if q < 90 + 70 * e: cv2.circle(A, (int((MX + q * math.cos(a)) * 16), int((MY - q * math.sin(a)) * 16)), max(8, int(g * 16)), (255, 208, 80), -1, cv2.LINE_AA, 4)
    m, t, x, y = T.pociagniecie(((MX - 118, MY + 122, 10), (MX - 20, MY + 116, 17), (MX + 96, MY + 121, 11), (MX + 150, MY + 117, 5)), 9, 0.8, 0.4, 0.8); P.barwa(A, T.na_kadr(m, x, y), TUSZ, 0.9)
    wklej(A, _pilka_tuszem(40), MX, MY + 74)
    otw = (0.30, 0.62, 1.0, 0.94)[e] if e < 4 else 1.0 if not 18 <= e < 23 else (0.7, 0.35, 0.2, 0.55, 0.9)[e - 18]
    wklej(A, motylek(54, otw), MX, MY - 8 - 3 * math.sin(e * 0.35), wali(e, 0.5))
    for kiedy, x, y, r, q in ((0, 540, 1000, 250, 1), (12, 520, 470, 520, 2)):  # tusz chlapie przy uderzeniach
        if e >= kiedy: wklej(A, _krople(q, r), x, y, min(1, 0.50 + 0.25 * (e - kiedy)))
    # japoński tytuł w burzy: „maleńkie” malutkie, „machnięcie” wielkie
    wklej(A, napis_pionowy("第二話", 74, "syuku", 0.40, 0.022, TUSZ, 0.06, 1.0, 3), 890, 1304, wali(e, 0.45))
    if e >= 12:
        for i, (t, em, x, y) in enumerate((("小さな", 112, 240, 306), ("羽ばたき", 226, 500, 494))):
            a = e - 12 - i
            if a >= 0: wklej(A, napis_poziomy(t, em, "syuku", 0.36, 0.030 if i else 0.024, PAPIER, 0.050, TUSZ, 0.97, 7 + i), x, y, wali(a, 0.12 if i else 0.30))
        wklej(A, pieczec(84), 890, 1112, wali(e - 15, 0.7), kat=-5)

    def slowo(t, wys, x, y, a, b=TUSZ, sw=0.035, sila=0.22, z=0):  # → prawy koniec słowa
        d, dx, dy = napis_drukowany(t, "anton", wys, b, 0.10, sw, z)
        if a >= 0: wklej(A, d, x + dx + d.shape[1] / 2, y + dy + d.shape[0] / 2, wali(a, sila))
        return x + P.szer_slowa(t, "anton", wys, sw)
    slowo("EPISODE 2", 58, 70, 1222, e, CZERW, 0.10)
    x = slowo("ONE", 158, 68, 1414, e - 12, z=1, sila=0.10); x = slowo("TINY", 70, x + 28, 1414, e - 13, (196, 122, 10), 0.07, 0.5, 2); slowo("FLAP", 158, x + 30, 1414, e - 14, z=3, sila=0.10)
    dx, dy = drganie(e, 24, 1) if e < 12 else drganie(e - 12, 36, 2)
    return przesun(A, 1.030 - 0.0007 * e, dx, dy, MX, MY)


@od_do(180, 216, 0)
def odcinek(k):
    k.ob = plansza_odcinka(k.f - 180)


# ------------------------------------------------------------------ WŁÓCZKA: 赤, 青 i 合, trzy razy szybciej niż w odcinku 1
CZW, NIE = (255, 58, 60), (52, 140, 255)
ZN_CZ, ZN_NI = (215, 345, 310), (792, 322, 290)  # wolne niebo nad kotkiem: środek i wielkość znaku


@od_do(302, 318, 3)
def dwa_znaki(k):
    f = k.f; t = gladko((f - 313) / 5) ** 2
    for od, z, (x, y, em), b, r in ((302, "赤", ZN_CZ, CZW, 1), (310, "青", ZN_NI, NIE, 2)):
        if f >= od: znak(k, z, x + (570 - x) * t, y, em, b, (f - od + 1) / 5, 1, r, 1 + 0.002 * (f - od))


@pam
def _razem(z):  # 合: biel w fioletowej obwódce, za nim świeci już galaktyka
    m = P.zapas(P.znak_pedzlem("合", 380, 0.50, 3, "boku", 0.016), 30); return P.zloz([(P.obwodka(m, 21, z, 0.12), (92, 34, 214)), (P.obwodka(m, 10, z + 5, 0.12), TUSZ), (m, BIEL)])


@od_do(318, 324, 3)
def razem_znak(k):
    e = k.f - 318; wklej(k.ob, _razem(k.f // 3 % 3), 572, 378, wali(e, 0.35) * (1 + 0.004 * e), za=k.za())


@od_do(324, 336, 4)
def pasy_ciszy(k):  # czarne pasy na czas ciszy, jak w odcinku 1
    h = round(236 * zwalnia((k.f - 323) / 3)); k.ob[:h] = TUSZ; k.ob[H - round(h * 1.55):] = TUSZ


# ------------------------------------------------------------------ 384 SWETER: kadr staje się okładką pisma o modzie
@pam
def druk(tekst, font, wys, barwa=BIEL, swiatlo=0.035, cien=(60, 10, 60), moc=0.75, obw=0.0):  # czyste litery z drukarni z miękkim cieniem (obw: do tego twarda obwódka) → duszek, lewy koniec i linia pisma w nim, szerokość
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(tekst, font, em, swiatlo); p = int(wys * S * 0.30) + 12; A = np.zeros((int(wys * S * 1.35) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(wys * S * 1.08)
    for z, x in lit:
        m, a, b, _ = P.glif(font, z, em)
        if m is not None: P._dodaj(A, m, p + x + a, lin + b)
    c = cv2.convertScaleAbs(cv2.GaussianBlur(cv2.warpAffine(P.obwodka(A, wys * S * 0.02), np.float32([[1, 0, 0], [0, 1, wys * S * 0.03]]), A.shape[::-1]), (0, 0), wys * S * 0.035 + 2), alpha=moc)
    return P.zloz([(c, cien)] + ([(P.obwodka(A, wys * S * obw), cien)] if obw else []) + [(A, barwa)], S), p / S, lin / S, sz / S


def linijka(k, tekst, font, wys, x, y, barwa=BIEL, s=1.0, kat=0.0, za=None, prawy=False, **r):  # (x, y): początek (albo koniec) linii pisma
    d, a, b, sz = druk(tekst, font, wys, barwa, **r); wklej(k.ob, d, x, y, s, kat=kat, za=za, trzymaj=(((a + sz) if prawy else a) / d.shape[1], b / d.shape[0]))


@pam
def _kod_kreskowy(w, h):  # kreski i cena w perłach
    A = np.full((h, w, 3), 255, np.uint8); r = np.random.default_rng(8); x = 10
    while x < w - 14: g = int(r.integers(2, 6)); A[8:h - 30, x:min(w - 10, x + g)] = (30, 16, 40); x += g + int(r.integers(2, 6))
    im = Image.fromarray(A); ImageDraw.Draw(im).text((w / 2, h - 15), "8 PEARLS", font=P.czcionka("anton", 20), fill=(30, 16, 40), anchor="mm"); return P.z_rgba(im)


@od_do(384, 408, 1)
def okladka_tytul(k):  # tytuł pisma chowa się za jej głową
    e = k.f - 384; d, a, b, sz = druk("EIGHT", "abril", 262, (255, 246, 250), 0.045); s = 900 / sz * (1 + 0.05 * math.exp(-0.5 * e)); wklej(k.ob, d, 500, 468, s, kryje=min(1, (e + 1) / 2), za=k.za(), trzymaj=((a + sz / 2) / d.shape[1], b / d.shape[0]))


@od_do(384, 408, 3)
def okladka_pisma(k):
    e = k.f - 384; A = k.ob; g = 24; r = (255, 246, 250)  # biały brzeg papieru
    for q in (A[:g], A[-g:], A[:, :g], A[:, -g:]): q[:] = r
    if e >= 2: linijka(k, "THE VILLAIN ISSUE", "anton", 30, 66, 232, r, swiatlo=0.16); linijka(k, "No. 8", "playfair", 34, 938, 232, r, prawy=True)
    for i, (t, fo, w, b) in enumerate((("YOUR BEST", "anton", 52, (255, 232, 120)), ("SHOT? It's a", "playfair", 46, r), ("SWEATER", "anton", 78, (255, 232, 120)), ("now.", "playfair", 46, r))):
        if e >= 4 + i: linijka(k, t, fo, w, 66 - 26 * math.exp(-0.7 * (e - 4 - i)), (918, 980, 1072, 1134)[i], b, obw=0.07)
    if e >= 7: wklej(A, _kod_kreskowy(150, 96), 858, 1196, hop(e - 7, 0.4))


# ------------------------------------------------------------------ 408 szok: kotkowi robi się biało przed oczami
@od_do(408, 420, 2)
def zbladl(k):
    e = k.f - 408; t = gladko((e + 1) / 4); m = cv2.cvtColor(k.ob, cv2.COLOR_RGB2GRAY); b = cv2.merge([cv2.convertScaleAbs(m, alpha=a, beta=c) for a, c in ((0.74, 34), (0.80, 44), (0.90, 78))]); k.ob = cv2.addWeighted(b, 0.72 * t, k.ob, 1 - 0.72 * t, 0)
    y = np.arange(H, dtype=np.float32)[:, None]; m = T.pedowe(5 + k.f // 3 % 3, -90, 74, (700, 1500), (3, 10), None, 0, wiazki=40); c = np.clip((1150 * t - y) / 700, 0, 1) ** 0.8; k.linie((m * c).astype(np.uint8), (52, 58, 140), 0.85, False)  # pionowe kreski zgrozy


# ------------------------------------------------------------------ 780 胡蝶乱舞 w poprzek nieba, nad oczami olbrzyma: jego ryk ma być widać
ZNAKI4 = (("胡", 160, 300, 212), ("蝶", 386, 296, 212), ("乱", 614, 296, 212), ("舞", 840, 300, 212))


@pam
def _wielki(z, em, w):  # znak pędzlem: jasny, u dołu szmaragdowy, w ciemnej i świetlistej obwódce
    m = P.zapas(P.znak_pedzlem(z, em, 0.42, 5 + ord(z) % 7, "boku", 0.026), int(em * 0.09)); h = m.shape[0]; y = np.arange(h, dtype=np.float32)[:, None]; t = np.clip((y / h - 0.42 + 0.10 * P.szum(*m.shape, em * 0.25, 3)) / 0.5, 0, 1)
    kr = np.clip((t * 1.1 - P._kropy(*m.shape, max(9.0, em * 0.030))) * 6 + 0.5, 0, 1)[..., None]; lico = np.float32((255, 255, 240)) * (1 - kr) + np.float32((120, 255, 176)) * kr
    return P.zloz([(P.obwodka(m, em * 0.062, w, 0.14), SZMARAGD), (P.obwodka(m, em * 0.040, w + 5, 0.14), CSZMARAGD), (m, lico)])


@od_do(780, 792, 2)
def przygas(k):  # góra nieba ciemnieje pod znakami, twarz olbrzyma zostaje jasna
    t = np.clip((500 - np.arange(H, dtype=np.float32)) / 170, 0, 1)[:, None, None] * 0.48 * min(1, (k.f - 779) / 2); k.ob = (k.ob * (1 - t)).astype(np.uint8)


@od_do(780, 792, 3)
def cztery_znaki(k):
    for i, (z, x, y, em) in enumerate(ZNAKI4):
        e = k.f - 780 - i
        if e >= 0: q = los(k.f // 2, i).normal(size=2) * 2.5; wklej(k.ob, _wielki(z, em, k.f // 3 % 3), x + q[0], y + q[1], wali(e, 0.42) * (1 + 0.005 * e), kat=(3, -2, -3, 2)[i], za=k.za())


# ------------------------------------------------------------------ 972 tata: 父 na całym niebie
@od_do(972, 984, 1)
def ojciec(k):
    e = k.f - 972; znak(k, "父", 212, 430, 330, (214, 34, 50), (e + 1) / 5, 0.96, 4, 1 + 0.006 * e)
