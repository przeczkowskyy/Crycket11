# -*- coding: utf-8 -*-
"""Odcinek 2, dźwięki rysowane na obrazie (klatki 30–948): onomatopeje katakaną, linie prędkości i skupienia, klatki uderzenia tuszem, śmiech diwy, kręgi od machnięcia motyla, osiem „HUSS!”. Od taty do końca: nakladki_koniec.py. Rejestruje nakladki_os.od_do, rysuje nakladki.py.
Zasada: małe wydarzenie = malutki napis. Napisy chowają się za postaciami (maska), więc należą do obrazu."""
import math, os
import cv2
import numpy as np
from PIL import Image
import odcinek as OD
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import BIEL, FIOLET, JFIOLET, TUSZ, pam, wklej
from nakladki_os import od_do, los, wali, hop, zwalnia, glosno
from nakladki_wspolne import fala, klatka_tuszem, kreski, ped, rz, serce, skup
from nakladki_kotwice import SPEC, gdzie  # miejsca policzone ze scen: kotwice.py
ROZ, SLIWA = (255, 72, 152), (92, 16, 78)  # królestwo pajęczycy: gorący róż i śliwka
SZM, CSZM, JSZM = (24, 196, 142), (4, 46, 50), (150, 255, 196)  # burza
P.DZWIEKI.update({
    "dama": dict(g=BIEL, d=(255, 150, 204), kr=SLIWA, r=0.028, zew=[(0.050, SLIWA), (0.078, ROZ)], bryla=(0.02, 0.07), nier=1.0, raster=True),
    "burza": dict(g=(246, 255, 226), d=(70, 226, 156), kr=CSZM, r=0.028, zew=[(0.050, CSZM), (0.078, JSZM)], bryla=(0.02, 0.07), nier=1.6, raster=True),
    "cien_b": dict(g=(72, 220, 160), d=(16, 92, 92), kr=(206, 255, 226), r=0.022, zew=[(0.046, CSZM)], bryla=(0.0, 0.04), nier=2.0, raster=True),
    "ogien": dict(g=(255, 246, 170), d=(255, 104, 34), kr=(74, 10, 34), r=0.028, zew=[(0.050, (74, 10, 34)), (0.078, (255, 176, 44))], bryla=(0.03, 0.09), nier=1.6, raster=True),
    "nic": dict(g=BIEL, d=(232, 222, 255), kr=(74, 44, 120), r=0.034, zew=[(0.056, (74, 44, 120))], bryla=(0.0, 0.05), nier=1.0, raster=False),
    "szok": dict(g=(214, 224, 255), d=(96, 104, 196), kr=(20, 20, 70), r=0.030, zew=[(0.052, (20, 20, 70))], bryla=(0.0, 0.08), nier=1.8, raster=True),
    "malyb": dict(g=(236, 255, 214), d=(150, 246, 170), kr=CSZM, r=0.075, zew=[], bryla=(0.0, 0.05), nier=1.0, raster=False),
    "malyz": dict(g=(255, 250, 206), d=(255, 206, 66), kr=TUSZ, r=0.070, zew=[], bryla=(0.0, 0.05), nier=0.9, raster=False),
})


# ------------------------------------------------------------------ 0 samotny, 48 ekipa
@od_do(34, 48, 3)
def skrada_sie(k):  # ktoś idzie za nim: kroki coraz bliżej
    k.dz(34, 42, 176, 1130, "ザッ", "reggae", 92, ((0, 0, 1, 5), (0.80, 0.20, 0.74, -6)), "groza", 6, "hop", z=20)
    k.dz(41, 48, 872, 1040, "ザッ", "reggae", 138, ((0, 0, 1, 5), (0.80, 0.20, 0.74, -6)), "groza", -5, "hop", z=30)


KROKI = ((48, 160, 400, 150, 8), (60, 262, 322, 128, -7), (72, 170, 350, 156, 7), (84, 250, 352, 134, -8))  # niebo po lewej: goryl kołysze się w prawo i zasłaniał tam „ザ”; nisko stoją napisy i twarze


@od_do(48, 96, 3)
def ida(k):  # ciężkie kroki całej ekipy
    for od, x, y, em, kat in KROKI: k.dz(od, od + 9, x, y, "ザッ", "reggae", em, ((0, 0, 1.12, 5), (0.80, 0.20, 0.74, -6)), "jasny", kat, sila=0.7, z=od)


# ------------------------------------------------------------------ 96 gniazdo
@od_do(97, 120, 3)
def groza(k):  # ゴゴゴゴ wisi w ciemności
    for i, (x, y, em, od) in enumerate(((168, 800, 176, 97), (190, 1010, 158, 100), (832, 800, 176, 103), (812, 1010, 158, 106))):
        k.dz(od, 120, x, y, "ゴ", "dela", em, ((0, 0, 1, (-8, 5, -4, 7)[i]),), "groza", wej="hop", sila=0.7, za=False, drzy=4, dryf=(0, -0.7), z=300 + 10 * i, persp=((0.0, 0.05), (1.0, -0.06), (1.05, 1.0), (0.06, 0.95)))


@od_do(106, 120, 3)
def otwiera_oczy(k):
    for od, x, y, _ in SPEC.get("oczy_mrok", ()):  # szóstka małych oczu w kolejności otwierania
        a = k.f - od
        if 0 <= a < 5: r = (70, 96, 70, 44, 24)[a]; k.blysk(x, y, r, r * 0.6, (255, 120, 130), 0.95, 0.05); k.blysk(x, y, r * 0.55, r * 0.34, BIEL, 1.0, 0.07)


@od_do(120, 123, 2)
def bum_dama(k):
    klatka_tuszem(k, ("ciemny", "barwny", "barwny")[k.f - 120], 540, 700, k.f, (ROZ, ROZ, (206, 40, 150))[k.f - 120], rx=330, ry=430)


@od_do(123, 134, 1)
def po_bum(k):
    e = k.f - 123; skup(k, 540, 700, 430 + 40 * e, 560 + 50 * e, 110 - 7 * e, 0.018, (255, 214, 236), 0.9 - 0.07 * e)


@od_do(120, 132, 3)
def babaan(k):
    k.dz(120, 132, 176, 640, "ババーン！", "dela", 196, ((0, 0, 1.0, 5), (0.05, 0.94, 1.08, -4), (0.02, 1.86, 0.96, 0), (0.06, 2.74, 1.06, 5), (0.02, 3.56, 1.0, -4)), "dama", 3, sila=0.6, drzy=4, pion=True)


SMIECH = dict(x=500, y=1350, wys=138, sylaby=(122, 132, 138, 144))  # O · HO · HO · HO!: w tych klatkach zaczynają się sylaby


@od_do(122, 150, 4)
def smiech_damy(k):  # OHOHOHO!: litery wskakują sylabami i falują w rytm śmiechu
    s = SMIECH; f = k.f; t = "OHOHOHO!"; syl = (0, 1, 1, 2, 2, 3, 3, 3); x = [P.szer_slowa(z, "playfair", 100, 0.0) for z in t]; w = round(min(s["wys"], 100 * 830 / (sum(x) + 70))); przer = 0.10 * w; x = [q * w / 100 for q in x]; sz = sum(x) + przer * (len(t) - 1); X = s["x"] - sz / 2; gl = glosno("g04", f); od = max((q for q in s["sylaby"] if q <= f), default=122); e = f - od; lista = []
    for i, z in enumerate(t):
        a = f - s["sylaby"][syl[i]]
        if a >= 0:
            o, l, dx, dy, z_ = P.slowo(z, "playfair", w, "dama2", 7 * i + f // 3 % 3, 0.0, 0.0); fa = 26 * math.exp(-0.30 * e) * math.cos(0.9 * i - 0.6 * e); y = s["y"] - 34 * abs(math.sin(0.52 * (f - 122) - 0.65 * i)) - 0.4 * fa - 24 * gl
            lista.append((o, l, X + x[i] / 2, y, wali(a, 0.5) * (1 + 0.10 * gl), 7 * math.sin(0.52 * f - 0.8 * i), ((z_ / 2 - dx) / o.shape[1], (-w / 2 - dy) / o.shape[0])))
        X += x[i] + przer
    for nr in (0, 1):
        for q in lista: wklej(k.ob, q[nr], q[2], q[3], q[4], None, q[5], k.wyj(150), None, q[6])


@od_do(156, 180, 3)
def tuli(k):  # przytula kapsułę, tata udaje, że go tu nie ma
    k.dz(156, 174, 800, 330, "ぎゅっ", "potta", 128, ((0, 0, 1, -8), (0.80, 0.26, 0.78, 6), (1.44, 0.04, 0.78, 12)), "slodki", 6, "hop", 0.7, dryf=(0, -0.7))
    for i, (q, x, y, s) in enumerate(((158, 690, 470, 0.72), (164, 900, 520, 0.56), (170, 780, 480, 0.62))):
        a = k.f - q
        if 0 <= a < 18: wklej(k.ob, serce(9), x + 16 * math.sin(0.35 * a + i), y - 8 * a, s * hop(a, 0.8) * min(1, (18 - a) / 4), kat=9 * math.sin(0.3 * a + i), za=k.za())
    x, y, r = gdzie("tata_g", k.f, (790, 775, 100)); k.dz(165, 180, x + 104, y - 104, "ツーン", "mincho", 58, rz(3, 1.0, 0.92, -6, 1.0), "cichy", 0, "cicho", za=False, dryf=(0.8, 0.2), z=90)


# ------------------------------------------------------------------ 216 goryl
@od_do(218, 234, 3)
def ryk(k):  # ウオオオ！ rośnie razem z głosem
    for i, (z, x, y, em) in enumerate((("ウ", 126, 330, 190), ("オ", 300, 268, 220), ("オ", 506, 246, 240), ("オ", 726, 268, 252), ("！", 900, 340, 230))):
        k.dz(218 + 2 * i, 234, x, y, z, "reggae", em, ((0, 0, 1, (8, 4, 0, -5, -10)[i]),), "czerw", 0, "bum", 0.6, drzy=3 + 5 * glosno("g07", k.f), z=140 + 10 * i)


@od_do(228, 234, 1)
def rozbieg(k):
    e = k.f - 228; skup(k, 540, 960, 430 - 10 * e, 620 - 14 * e, 70 + 8 * e, 0.016, kryje=0.45 + 0.08 * e)


PILKA_G = (330, 1500)


@od_do(234, 237, 2)
def kop(k):  # promienie z piłki
    klatka_tuszem(k, ("bialy", "ciemny", "barwny")[k.f - 234], *PILKA_G, k.f, (255, 120, 30), rx=330, ry=330, fx=k.fx)


@od_do(237, 240, 1)
def po_kopie(k):
    e = k.f - 237; skup(k, 540, 1100, 300 + 60 * e, 380 + 70 * e, 130, 0.024, (255, 226, 150), 0.9, 0.7)


@od_do(234, 240, 3)
def zudon(k):
    k.dz(234, 240, 480, 420, "ズドン！", "dela", 256, ((0, 0, 1.0, 6), (0.92, -0.04, 1.16, -2), (1.86, 0.06, 1.06, -5), (2.62, -0.04, 1.12, -9)), "ogien", 8, za=False, sila=0.6, drzy=5)


@od_do(240, 247, 3)
def zlapala(k):
    e = k.f - 240; x, y, _ = gdzie("pilka_g", k.f, (190, 560, 150)); fala(k, x, y, 150 + 54 * e, max(2, 10 - 1.6 * e), kryje=0.95 - 0.13 * e)
    k.dz(240, 247, 480, 300, "ピタッ", "dela", 150, rz(3, 1.1, 0.86, 6, 0.95), "jasny", 4, za=False, sila=0.4)


@od_do(247, 264, 3)
def zip_goryl(k):
    k.dz(247, 254, 560, 1340, "シュルルル", "reggae", 140, rz(5, 1.1, 0.62, -10, 0.80, luk=0.2), "nic", 0, "bum", 0.6, za=False, dryf=(3, 1), z=160)
    if k.f >= 254:  # huśta się: litery razem z nim
        a = k.f - 254; q = math.sin(a * 0.52); k.dz(254, 264, 850 + 26 * q, 400, "ぶら〜ん", "potta", 84, ((0, 0, 1, 0), (0.1, 0.92, 0.94, 0), (0.0, 1.8, 0.94, 0), (0.0, 2.64, 0.86, 0)), "maly", 16 * q, "hop", za=False, pion=True, z=170)


# ------------------------------------------------------------------ 264 gołąb
@od_do(264, 280, 3)
def kroki_golebia(k):
    for i, od in enumerate((264, 270)): k.dz(od, od + 8, (300, 220)[i], (1390, 1330)[i], "コツ", "reggae", 100, rz(2, 1.0, 0.86, 8, 0.9), "jasny", 6, za=False, z=280 + i)


@od_do(274, 284, 3)
def blask_notatnika(k):
    e = k.f - 274; s = (0.4, 1.05, 1.0, 0.92, 0.84, 0.76, 0.70, 0.64, 0.58, 0.5)[e]; x, y, _ = gdzie("notes", k.f, (860, 1030, 200)); k.blysk(x, y - 60, 270 * s, 340 * s, (255, 246, 190), 0.95, 0.03, kat=3 * e)
    k.dz(275, 284, 800, 1270, "キラーン", "reggae", 92, rz(4, 0.9, 1.0, 16, 0.86), "zloty", 4, "hop", za=False, z=290)


@od_do(284, 300, 3)
def zip_golab(k):
    k.dz(284, 289, 330, 320, "シュルッ！", "reggae", 160, rz(5, 1.08, 0.80, -8, 0.82), "nic", 0, "bum", 0.6, za=False, z=180)
    k.dz(292, 300, 560, 1385, "ぽすっ", "potta", 78, rz(3, 1.0, 0.86, 8, 0.88), "maly", 5, "hop", za=False, dryf=(-0.4, -1.4), z=190)


# ------------------------------------------------------------------ 336 strzał kotka, 354 druty
@od_do(336, 340, 2)
def fiolet_tuszem(k):
    klatka_tuszem(k, ("ciemny", "bialy", "barwny", "ciemny")[k.f - 336], 540, 960, k.f, FIOLET, rx=330, ry=430, fx=k.fx)


@od_do(340, 354, 1)
def po_strzale(k):
    e = k.f - 340; skup(k, 540, 860, 380 + 12 * e, 520 + 14 * e, 150 - 4 * e, 0.024, JFIOLET, 0.95 - 0.03 * e, 0.5)


@od_do(336, 350, 3)
def dogoo(k):
    k.dz(336, 350, 500, 318, "ドゴォォ！", "dela", 212, ((0, 0, 1.06, 6), (0.88, -0.05, 1.18, -2), (1.62, 0.18, 0.70, -4), (2.08, 0.08, 0.84, -7), (2.58, -0.08, 1.1, -10)), "fiolet", 5, za=False, sila=0.8, drzy=5)


@od_do(354, 360, 3)
def blysk_w_oku(k):
    e = k.f - 354; s = (0.4, 1.1, 1.0, 0.8, 0.6, 0.4)[e]
    for q in ("zrenica1_w", "zrenica2_w"): x, y, _ = gdzie(q, k.f, (430, 690, 100)); k.blysk(x, y, 200 * s, 260 * s, (255, 246, 200), 1.0, 0.04, kat=5 * e)


@od_do(360, 384, 1)
def robi_na_drutach(k):
    e = k.f - 360; skup(k, 540, 820, 470 - 4 * e, 600 - 5 * e, 60 + 4 * e, 0.014 + 0.0005 * e, (255, 206, 240), 0.45 + 0.02 * e)


@od_do(360, 384, 3)
def kachi(k):  # カチカチ: stuk drutów co dwie klatki, na zmianę z obu stron
    for i, od in enumerate(range(360, 384, 2)):
        a = k.f - od
        if 0 <= a < 7:
            r = los(i, 12); lewa = i % 2 == 0; x = 60 if lewa else 940; y = 300 + (i * 211) % 800 + r.uniform(-20, 20)  # przy samych brzegach: twarz i druty zostają wolne
            k.dz(od, od + 7, x, y, "カチ", "dela", 82 + 3 * i, rz(2, 1.0, 0.92, (10, -8)[i % 2], 0.92), ("jasny", "dama")[i // 2 % 2], (8, -8)[i % 2], "bum", 0.5, za=False, z=210 + i)


@od_do(384, 408, 3)
def tada(k):
    for i, (od, x, y, r) in enumerate(((384, 860, 330, 170), (388, 140, 620, 130), (392, 900, 760, 150), (398, 180, 330, 120), (403, 820, 560, 130))):  # błyski aparatów
        a = k.f - od
        if 0 <= a < 5: s = (0.6, 1.15, 0.85, 0.5, 0.25)[a]; k.blysk(x, y, r * s, r * 1.2 * s, BIEL, 1.0, 0.05, kat=10 * i)
    k.dz(389, 395, 170, 640, "パシャッ", "potta", 66, rz(4, 1.0, 0.86, 8, 0.84), "maly", 5, "hop", za=False, z=230); k.dz(400, 407, 868, 590, "パシャッ", "potta", 66, rz(4, 1.0, 0.86, 8, 0.84), "maly", -5, "hop", za=False, z=240)


@od_do(408, 432, 3)
def szok_kotka(k):
    for i, (z, x, y, em) in enumerate((("ガ", 230, 1270, 250), ("ー", 500, 1290, 220), ("ン", 770, 1270, 250))): k.dz(408 + i, 420, x, y + 3 * max(0, k.f - 410), z, "dela", em, ((0, 0, 1, (6, 0, -6)[i]),), "szok", 0, "bum", 0.5, za=False, z=250 + 10 * i)
    k.dz(420, 430, 700, 372, "シュルッ！", "reggae", 160, rz(5, 1.08, 0.80, -8, 0.82), "nic", 0, "bum", 0.6, z=182)


# ------------------------------------------------------------------ 432 sam
@od_do(434, 456, 3)
def skrzypia(k):  # trzy kokony skrzypią na sieci
    for i, (od, x, y) in enumerate(((434, 236, 640), (442, 806, 330), (449, 420, 930))): k.dz(od, od + 9, x, y, "キィ…", "potta", 56, rz(3, 1.0, 0.8, 10, 0.9), "cichy", (6, -5, 4)[i], "cicho", za=False, dryf=(0.6, -0.5), z=260 + i)
    k.dz(436, 456, 640, 1190, "ヒュウウ…", "mincho", 84, rz(5, 1.0, 0.86, 5, 1.02, fala=0.10), "cichy", 0, "cicho", za=True, dryf=(5.0, -0.6), z=264, kryje=0.9)


@od_do(456, 504, 3)
def staje(k):
    k.dz(462, 468, 316, 1330, "ザッ", "reggae", 128, ((0, 0, 1.0, 5), (0.76, 0.18, 0.72, -6)), "jasny", 6, "bum", 0.6, za=False, z=270)
    k.dz(468, 484, 690, 1300, "バサッ", "reggae", 160, rz(3, 1.12, 0.84, -8, 0.84, luk=0.1), "jasny", 0, sila=0.5, za=False, dryf=(2.4, 0.2), z=272)  # szalik na wietrze


@od_do(468, 504, 1)
def podmuch(k):
    e = k.f - 468; ped(k, 4, max(14, 78 - 4 * e), (500, 1600), (2, 13), kryje=max(0.30, 0.9 - 0.05 * e), szybko=210, luk=-0.05)


# ------------------------------------------------------------------ 504 pof
@od_do(504, 512, 1)
def gemba_z_gory(k):
    ped(k, -90, 46, (500, 1300), (3, 18), kryje=0.8 - 0.09 * (k.f - 504), szybko=260)


@od_do(504, 516, 3)
def nu(k):
    k.dz(504, 515, 150, 700, "ヌッ", "reggae", 176, ((0, 0, 1.0, 4), (0.08, 0.86, 0.72, -5)), "dama", 5, za=False, sila=0.7)


@od_do(518, 528, 3)
def ohoho(k):  # オホホホ po obu stronach
    for i, (od, x, y, t, em, kat) in enumerate(((518, 120, 270, "オ", 132, 8), (520, 890, 250, "ホ", 128, -10), (523, 120, 880, "ホ", 120, 6), (526, 885, 860, "ホ", 130, -8))): k.dz(od, 528, x, y, t, "reggae", em, ((0, 0, 1.0, 5),), "dama", kat, za=False, sila=0.6, drzy=3, z=120 + 10 * i)


@od_do(530, 552, 3)
def drepcze(k):
    for i, od in enumerate((530, 532, 534, 536)): k.dz(od, od + 6, (262, 214, 280, 226)[i], (1236, 1300, 1182, 1262)[i], "トテ", "potta", 56, rz(2, 1.0, 0.86, 6, 0.9), "maly", (9, -7, 6, -9)[i], "hop", za=False, dryf=(-4, -3), z=40 + i)
    x, y, r = gdzie("glowa_malego_p", k.f, (357, 1026, 150)); k.dz(538, 546, x + 40, y - 0.85 * r - 10, "えいっ！", "potta", 80, rz(4, 1.0, 0.92, 10, 0.86), "maly", 4, "hop", 0.7, za=False, dryf=(0, -1), z=46)
    x, y, r = gdzie("pilka_p", k.f, (620, 1200, 100)); x0, y0, _ = gdzie("pilka_p", 540, (560, 1200, 100)); k.dz(540, 552, x0 + 30, y0 - r - 34, "ぽふ", "potta", 66, rz(2, 1.0, 0.9, 8, 0.92), "maly", 6, "hop", 0.8, za=False, dryf=(0, -1.6), z=50)
    if 540 <= k.f < 544: kreski(k, x0, y0, r, r + 12 * (k.f - 539), 3, 7, 60, 150, obw=4)
    k.dz(545, 552, x + 30, y + r + 40, "ころ…", "potta", 48, rz(3, 1.0, 0.8, 0, 0.9), "maly", 0, "hop", za=False, dryf=(2, 0), z=52)


@od_do(552, 588, 3)
def motylek_leci(k):
    m = lambda f: gdzie("motylek_p", f, (640, 1100, 100)); x, y, r = m(554); k.dz(553, 560, x - 40, y - 150, "ぴょこ", "potta", 50, rz(3, 1.0, 0.86, 10, 0.88), "malyz", 5, "hop", za=False, dryf=(0.5, -1.2), z=54)
    for i, od in enumerate((558, 562, 566)): x, y, r = m(od); k.dz(od, od + 6, x + 150, y - 90, "ぱた", "potta", 44, rz(2, 1.0, 0.92, 8, 0.92), "malyz", (8, -6, 7)[i], "hop", za=False, dryf=(0.6, -1), z=56 + i)
    k.dz(558, 572, 640, 250, "ふわぁ〜", "potta", 76, rz(4, 1.0, 0.8, 12, 0.9), "cichy", 0, "cicho", za=False, dryf=(0.6, -0.8), z=60, kryje=0.8)  # pajęczyca w głębi ziewa
    e = k.f - 570; x, y, r = m(max(570, k.f))
    if 0 <= e < 9: fala(k, x, y + 0.7 * r, 90 + 30 * e, 5 - 0.5 * e, (255, 236, 150), 0.95 - 0.1 * e, ry=30 + 10 * e)
    k.dz(570, 580, x + 190, y - 90, "チリン", "potta", 50, rz(3, 1.0, 0.9, 10, 0.9), "malyz", 6, "hop", za=False, dryf=(0.4, -0.9), z=62)


# ------------------------------------------------------------------ 588 ŁAŃCUCH: każdy odgłos większy od poprzedniego; ujęcia trwają pół sekundy, więc żaden napis nie leży na tym, co się w nich dzieje
SKRZ = (540, 930)  # motylek na zbliżeniu


@od_do(592, 612, 1)
def kregi(k):  # od jednego machnięcia rozchodzą się kręgi, coraz większe, jak na planszy odcinka
    for i in range(4):
        a = k.f - 592 - 4 * i
        if a >= 0: r = 60 * 1.34 ** a + 30; fala(k, *SKRZ, r, 2.5 + 0.02 * r, (255, 250, 226), max(0.0, 0.9 - 0.06 * a), za=True)


@od_do(592, 612, 3)
def pata(k):
    k.dz(592, 604, 236, 520, "パタ…", "potta", 56, rz(3, 1.0, 0.8, 8, 0.9), "maly", 5, "hop", 0.7, za=False, dryf=(0.8, -1.0), z=64)


@od_do(614, 636, 3)
def kichanie(k):
    k.dz(612, 617, 866, 640, "ちょこん", "potta", 50, ((0, 0, 1, 0), (0.05, 0.86, 1, 0), (0.0, 1.70, 1, 0), (0.05, 2.56, 1, 0)), "maly", 0, "hop", za=False, pion=True, z=66)
    k.dz(617, 624, 866, 570, "ハ", "dela", 92, ((0, 0, 1, -6),), "jasny", 0, "hop", za=False, drzy=3, z=68); k.dz(620, 624, 880, 750, "ハ", "dela", 134, ((0, 0, 1, 7),), "jasny", 0, "hop", za=False, drzy=6, z=69)  # „ha… ha…” jak w głosie
    k.dz(624, 635, 500, 1300, "ハクション！", "dela", 172, rz(6, 0.90, 1.16, 6, 0.86, luk=0.1), "jasny", 0, "bum", 0.7, za=False, drzy=4, z=70)  # pod pyszczkiem: rozdziawiona buzia ma być widoczna


@od_do(624, 632, 1)
def kich_linie(k):
    e = k.f - 624; skup(k, 600, 980, 260 + 40 * e, 300 + 46 * e, 110 - 8 * e, 0.020, kryje=0.9 - 0.09 * e)


@od_do(636, 654, 3)
def laka(k):
    k.dz(636, 649, 440, 1300, "ブワァッ", "reggae", 184, rz(4, 0.84, 1.16, 10, 0.86, luk=0.1), "burza", 0, "bum", 0.6, dryf=(4, -1), z=72)  # po trawie, nie po niebie
    x, y, r = gdzie("kaczka", k.f, (636, 690, 150)); k.dz(642, 649, x - 30, y + 210, "グワッ！？", "potta", 66, rz(5, 1.0, 0.9, 8, 0.86), "maly", 6, "hop", za=False, z=74)  # leci razem z kaczką


@od_do(636, 654, 1)
def wiatr(k):
    ped(k, 6, 40, (500, 1500), (2, 11), kryje=0.6, szybko=230, luk=-0.06)


@od_do(654, 672, 3)
def domino(k):  # każdy słup bliżej, każde „DON” większe; na piasku, żeby widać było, jak padają, a potem pod twarzą posągu
    for i, (od, x, y, em) in enumerate(((654, 156, 1225, 100), (658, 386, 1250, 134), (662, 690, 1280, 170), (666, 250, 1290, 200))): k.dz(od, 666 if i < 3 else 672, x, y, "ドン", "dela", em, rz(2, 1.0, 1.06, -8, 0.94), "ogien", (6, -4, 5, -6)[i], "bum", 0.6, za=False, z=80 + 10 * i)


@od_do(672, 690, 3)
def fala_morska(k):
    k.dz(672, 689, 500, 655, "ザッパーン！", "reggae", 190, rz(6, 0.86, 1.18, 12, 0.84, luk=0.24), "jasny", 0, "bum", 0.7, dryf=(0.8, -3), z=130)


@od_do(690, 692, 2)
def wulkan_tuszem(k):
    klatka_tuszem(k, ("ciemny", "barwny")[k.f - 690], 540, 960, k.f, (255, 104, 24), rx=300, ry=340, fx=k.fx)


@od_do(690, 702, 3)
def wulkan(k):
    k.dz(690, 702, 500, 1300, "ドッカーン！", "dela", 196, rz(6, 0.92, 1.18, 6, 0.84, luk=0.12), "ogien", 0, "bum", 0.8, za=False, drzy=6, z=140)  # pod motylem z lawy (y 1180–1420)


@od_do(702, 720, 3)
def planeta(k):
    for i, (od, x, y, em) in enumerate(((704, 124, 590, 128), (707, 888, 600, 128))): k.dz(od, 720, x, y, "ゴ", "dela", em, ((0, 0, 1, (-8, 7)[i]),), "cien_b", 0, "hop", 0.6, drzy=3, z=150 + 10 * i)  # w rogach: wir na planecie ma być cały
    x, y, r = gdzie("kapibara", k.f, (507, 1255, 232)); k.dz(708, 720, min(790, x + 60), y - 300, "ぷかぷか", "potta", 60, rz(4, 1.0, 0.92, 4, 0.9, fala=0.14), "maly", 0, "hop", za=False, z=156)


@od_do(720, 744, 3)
def nadciaga(k):
    for i, (x, y, em, od) in enumerate(((120, 700, 190, 720), (960, 720, 190, 723), (130, 930, 220, 726), (950, 950, 220, 729))): k.dz(od, 744, x, y, "ゴ", "dela", em, ((0, 0, 1, (-8, 7, 5, -6)[i]),), "cien_b", 0, "hop", 0.7, drzy=5, dryf=(0, -0.8), z=160 + 10 * i, persp=((0.0, 0.05), (1.0, -0.06), (1.05, 1.0), (0.06, 0.95)))


# ------------------------------------------------------------------ 744 osiem oczu
@od_do(744, 758, 3)
def cichnie_smiech(k):  # śmieje się jeszcze, a światło już zielenieje: każde „ho” mniejsze, a na końcu maleńkie „ho?”
    for i, (od, x, y, em) in enumerate(((744, 136, 640, 132), (747, 890, 600, 108), (750, 140, 800, 82))): k.dz(od, min(754, od + 7), x, y, "ホ", "reggae", em, ((0, 0, 1, (6, -8, 5)[i]),), "dama" if k.f < 748 else "cien_b", 0, "hop", 0.6, za=False, z=170 + 10 * i)
    e = k.f - 754
    if 0 <= e < 4:
        o, l, dx, dy, sz = P.slowo("ho?", "playfair", 42, "dama", k.f // 3, 0.0, 0.13)
        for q in (o, l): wklej(k.ob, q, 500, 1397, hop(e, 0.4), trzymaj=((sz / 2 - dx) / o.shape[1], (-21 - dy) / o.shape[0]))


@od_do(752, 768, 3)
def patrzy(k):
    k.dz(752, 758, 160, 720, "パチッ", "potta", 74, rz(3, 1.0, 0.86, 10, 0.88), "maly", 6, "hop", za=False, z=174)
    for od, i in SPEC.get("zrenice", ()):  # kurczą się po jednej: przy każdej krąg też się zaciska
        a = k.f - od
        if 0 <= a < 5: x, y, _ = gdzie("zrenica%d" % i, k.f); r = 150 if i < 3 else 62; fala(k, x, y, r * (1.3 - 0.2 * a), 7 - 1.1 * a, JSZM, 0.9 - 0.15 * a)


@od_do(768, 780, 1)
def olbrzym_linie(k):
    e = k.f - 768; skup(k, 540, 1180, 330 + 10 * e, 420 + 12 * e, 90, 0.016, (206, 255, 226), 0.75 - 0.03 * e)


@od_do(774, 780, 3)
def oczy_skrzydel(k):
    e = k.f - 774; s = (0.4, 1.15, 1.0, 0.8, 0.6, 0.4)[e]
    for q in ("oko_o_l", "oko_o_p"): x, y, _ = gdzie(q, max(777, k.f), (209, 491, 0)); k.blysk(x, y, 250 * s, 300 * s, (255, 250, 190), 1.0, 0.035, kat=4 * e)
    k.dz(774, 780, 500, 270, "カッ！", "dela", 150, rz(3, 1.0, 0.92, 8, 0.90), "burza", 4, "bum", 0.6, za=False, z=176)


# ------------------------------------------------------------------ 792 BURZA
@od_do(792, 797, 2)
def najwiekszy_huk(k):  # największa klatka tuszem w filmie: granat, papier, szmaragd, złoto, szmaragd
    e = k.f - 792; klatka_tuszem(k, ("ciemny", "bialy", "barwny", "barwny", "barwny")[e], 540, 960, k.f, (JSZM, SZM, SZM, (255, 196, 40), SZM)[e], rx=250, ry=330, ile=240, fx=k.fx)


@od_do(792, 806, 3)
def dogooon(k):
    k.dz(792, 806, 500, 1070, "ドゴォォォン！！", "dela", 214, ((0, 0, 1.0, 7), (0.86, -0.06, 1.16, 3), (1.58, 0.14, 0.72, 0), (2.04, 0.06, 0.82, -2), (2.54, -0.02, 0.94, -4), (3.20, -0.06, 1.16, -6), (3.86, -0.12, 1.1, -9), (4.24, -0.16, 1.1, -11)), "burza", 4, za=False, sila=0.5, drzy=6)


@od_do(797, 816, 1)
def leci_pocisk(k):
    e = k.f - 797; skup(k, 540, 900, 300 + 4 * e, 400 + 5 * e, 140, 0.022, (214, 255, 232), 0.92, 0.7, co=1)


PORT = os.path.join(OD.DOM, "portrety")  # krzyczące buzie: portrety.py
KRZYCZA = (  # kolejność z głosów; kadr: (kto, tło jasne, tło ciemne)
    ("goryl", (255, 164, 204), (222, 70, 142)), ("szary", (156, 200, 255), (64, 104, 210)), ("golab", (160, 244, 196), (36, 158, 116)), ("kotek", (255, 214, 104), (244, 124, 36)),
    ("tata", (255, 236, 140), (236, 160, 36)), ("mama", (255, 212, 228), (240, 120, 170)), ("pisklak", (255, 184, 100), (230, 70, 44)), ("wszyscy", (170, 255, 206), (24, 168, 126)))
KROJ = dict(goryl=(37, 130, 485), golab=(70, 84, 400), kotek=(37, 128, 462), szary=(37, 128, 462), mama=(12, 132, 452), pisklak=(52, 128, 452), tata=(8, 74, 520))  # część portretu: lewy górny róg i szerokość
GRUPY = ((("goryl", 80, -14, 200), ("szary", -6, 96, 176), ("kotek", 160, 104, 176)), (("tata", 88, -18, 200), ("golab", -6, 58, 176), ("mama", 158, 102, 176)))  # na koniec wszyscy naraz, po obu stronach


@pam
def _buzia(kto, w, odb):  # wycięty portret szerokości w
    im = Image.open(os.path.join(PORT, "k_%s.png" % ("kotek" if kto == "szary" else kto))).convert("RGBA")
    if kto == "szary":  # szary kot to nasz kotek w innych barwach
        a = np.asarray(im).astype(np.float32); c = a[..., :3]; j = c @ np.float32((0.30, 0.59, 0.11)); rud = (c[..., 0] - c[..., 2] > 50)[..., None]; szal = (rud[..., 0] & (c[..., 2] > c[..., 1] - 14))[..., None]
        c = np.where(szal, j[..., None] * np.float32((0.5, 1.7, 1.3)), np.where(rud, j[..., None] * np.float32((0.86, 0.94, 1.16)) + 8, c)); im = Image.fromarray(np.dstack([np.clip(c, 0, 255), a[..., 3]]).astype(np.uint8), "RGBA")
    x, y, s = KROJ[kto]; d = im.crop((x, y, x + s, y + round(s * 0.80))).resize((w, round(w * 0.80)), Image.LANCZOS); return P.z_rgba(d.transpose(Image.FLIP_LEFT_RIGHT) if odb else d)


@pam
def _kadr(nr, strona):  # skośny kadr z krzyczącą buzią, jak w anime, gdy drużyna dodaje sił → duszek
    S = 2; w, h, p, sk = 300 * S, 236 * S, 18 * S, 38 * S; kto, jas, cie = KRZYCZA[nr]; y, x = np.mgrid[0:h, 0:w].astype(np.float32); t = (y / h)[..., None]; A = np.float32(jas) * (1 - t) + np.float32(cie) * t
    k_ = np.arctan2(y - 0.5 * h, x - 0.5 * w) * 9 / math.pi; r = np.hypot((x - 0.5 * w) / w, (y - 0.5 * h) / h); A += (255 - A) * (0.55 * np.clip((np.abs((k_ * 1.0) % 1 - 0.5) - 0.24) * 9, 0, 1) * np.clip((r - 0.24) * 5, 0, 1))[..., None]
    for q, a, b, sz in (GRUPY[strona] if kto == "wszyscy" else ((kto, 0, 0, 300),)):
        d = _buzia(q, sz * S, strona == 0); a, b = a * S, b * S; a0, b0, a1, b1 = max(0, a), max(0, b), min(w, a + d.shape[1]), min(h, b + d.shape[0]); q = d[b0 - b:b1 - b, a0 - a:a1 - a].astype(np.float32); A[b0:b1, a0:a1] = A[b0:b1, a0:a1] * (1 - q[..., 3:] / 255) + q[..., :3]
    M = np.zeros((h + 2 * p, w + 2 * p), np.uint8); r = [(sk, 0), (w, 0), (w - sk, h), (0, h)] if strona == 0 else [(0, 0), (w - sk, 0), (w, h), (sk, h)]; cv2.fillPoly(M, [np.int32(r) + p], 255, cv2.LINE_AA); T_ = np.zeros((*M.shape, 3), np.float32); T_[p:-p, p:-p] = np.clip(A, 0, 255)
    return P.zloz([(P.obwodka(M, 13 * S), CSZM), (P.obwodka(M, 7 * S), BIEL), (M, T_)], S)


@od_do(816, 864, 1)
def pedzi_pilka(k):
    skup(k, 540, 820, 330, 430, 100, 0.017, (214, 255, 232), 0.7, 0.6, z=3)


@od_do(816, 868, 3)
def osiem_ciosow(k):
    if k.f >= 864: return  # gwiazdy uderzeń są już w obrazie 3D
    for i, od in enumerate(SC.REKAWICE):  # kadr wjeżdża z boku i stoi, aż zakryje go następny z tej samej strony: twarz widać 12 klatek
        e = k.f - od; ost = i == 7
        if 0 <= e < (9 if i == 6 else 15):
            for st in ((0, 1) if ost else (i % 2,)): z = (-1, 1)[st]; wklej(k.ob, _kadr(i, st), ((206, 794)[st] if not ost else (192, 808)[st]) + z * 420 * (1 - zwalnia((e + 1) / 3, 2)), 1194 - 6 * ost, 1 + 0.05 * math.exp(-0.6 * e), kat=-z * 2.0)
    for i, od in enumerate(SC.REKAWICE):  # pod kadrem okrzyk; ostatni raz krzyczą wszyscy naraz
        e = k.f - od; ost = i == 7
        if 0 <= e < (6 if i == 6 else 8):
            w = 150 if ost else 108 + 4 * i; x, y, kat = (500, 1328, -3) if ost else ((236, 764)[i % 2], 1342, (5, -5)[i % 2]); o, l, dx, dy, sz = P.slowo("HUSS!", "bangers", w, ("burzan", "bialy")[i % 2] if not ost else "burzan", 7 * i + e // 3, 0.08)
            x = min(max(x, 72 + sz / 2), 928 - sz / 2); s = wali(e, min(0.32, 2 * min(x - 14, 1066 - x) / sz - 1)) * (1 if e < 6 else (0.86, 0.5)[e - 6]); g = ((sz / 2 - dx) / o.shape[1], (-w / 2 - dy) / o.shape[0])
            for q in (o, l): wklej(k.ob, q, x, y, s, s, kat, trzymaj=g)


@od_do(864, 888, 3)
def naciaga_siec(k):
    for i, (od, x, y, em) in enumerate(((864, 150, 540, 140), (867, 320, 430, 166), (870, 520, 350, 192), (873, 750, 330, 214))): k.dz(od, 876, x, y, "ギ", "dela", em, ((0, 0, 1, (8, 3, -3, -8)[i]),), "nic", 0, "bum", 0.4, drzy=3 + 2 * i, z=400 + 10 * i)
    k.dz(883, 888, 850, 470, "プツ…", "potta", 44, rz(3, 1.0, 0.86, 6, 0.9), "maly", 5, "hop", za=False, z=440)  # w zupełnej ciszy pęka jedna nitka


# ------------------------------------------------------------------ 888 gol
@od_do(888, 892, 2)
def wybuch(k):
    e = k.f - 888; klatka_tuszem(k, ("bialy", "barwny", "barwny", "barwny")[e], 540, 900, k.f, (SZM, SZM, ROZ, SZM)[e], rx=230, ry=250, ile=230, fx=k.fx)


@od_do(888, 897, 3)
def biri(k):
    k.dz(888, 897, 480, 1240, "ビリィッ！", "dela", 226, ((0, 0, 1.0, 7), (0.90, -0.05, 1.12, 2), (1.62, 0.16, 0.72, -3), (2.14, 0.20, 0.72, -5), (2.72, -0.06, 1.14, -9)), "burza", 4, za=False, sila=0.7, drzy=5)


@od_do(892, 908, 1)
def po_wybuchu(k):
    e = k.f - 892; skup(k, 540, 900, 300 + 40 * e, 330 + 46 * e, 130 - 6 * e, 0.018, (230, 255, 236), 0.85 - 0.05 * e, 0.6)


@od_do(897, 912, 3)
def gooru(k):  # głos trybun pod naszym GOOOAL!!!
    for i, z in enumerate("ゴーーール！"): k.dz(897 + i, 912, 214 + 116 * i, 640 - 7 * i + 9 * math.sin(0.8 * k.f - i), z, "dela", (132, 116, 116, 116, 132, 132)[i], ((0, 0, 1, 8),), "czerw", 0, "hop", z=430 + 10 * i)


WIR = (540, 760)


@od_do(912, 930, 3)
def kreci_sie(k):  # くるくる dookoła niej, coraz szybciej i ciaśniej
    for i in range(6):
        od = 912 + 2 * i
        if k.f >= od: a = 0.5 * (k.f - 912) * (1 + 0.03 * (k.f - 912)) + i * math.pi / 3; r = 400 - 7 * (k.f - 912); k.dz(od, 930, WIR[0] + r * 0.98 * math.cos(a), WIR[1] - r * math.sin(a), "くる", "potta", 92, rz(2, 1.0, 0.9, 0, 0.92), ("nic", "dama")[i % 2], math.degrees(a) - 90, "hop", za=False, z=450 + i)


@od_do(930, 948, 3)
def klebek(k):
    k.dz(930, 937, 520, 292, "ドサァッ！", "reggae", 190, rz(5, 1.0, 0.86, 6, 0.82), "jasny", 0, "bum", 0.8, za=False, z=460)  # nad uszami kotka i kokardą
    if k.f < 935: e = k.f - 930; fala(k, 540, 1180, 330 + 80 * e, 12 - 2 * e, kryje=0.9 - 0.16 * e, ry=90 + 24 * e, za=True)
    x, y, r = gdzie("oczy_kotka", k.f, (366, 770, 200)); k.dz(936, 942, 740, 400, "キュピーン", "reggae", 92, rz(5, 0.9, 1.0, 12, 0.84), "zloty", 0, "hop", za=False, z=470)
    e = k.f - 936
    if 0 <= e < 5: s = (0.5, 1.1, 0.9, 0.6, 0.3)[e]; k.blysk(x + 0.46 * r, y + 0.06 * r, 190 * s, 230 * s, (255, 250, 214), 1.0, 0.04, kat=6 * e)
    k.dz(942, 948, 700, 330, "ぴょーん", "potta", 110, rz(4, 0.9, 1.06, 26, 0.88, luk=0.3), "maly", 0, "hop", za=False, z=480)
