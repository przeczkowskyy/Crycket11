# -*- coding: utf-8 -*-
"""Dźwięki rysowane na obrazie: onomatopeje katakaną, linie prędkości i skupienia, raster w groźnych ujęciach, klatki uderzenia tuszem. Każda funkcja ma swoje klatki filmu; rejestruje je nakladki_os.od_do, rysuje nakladki.py.
Zasada: małe wydarzenie = malutki napis. Napisy chowają się za postaciami (maska), więc należą do obrazu, a nie leżą na nim."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, CCZERW, CZERW, FIOLET, H, JFIOLET, TUSZ, W, pam
from nakladki_os import od_do, los, gladko

rz = P.rzad


def skup(k, cx, cy, rx, ry, ile=120, grub=0.020, barwa=BIEL, kryje=0.9, chaos=0.35, co=2, za=True, pilka=False, z=0):  # linie skupienia, nowe co „co” klatek
    k.linie(T.skupienie(k.f // co * 7 + z, cx, cy, rx, ry, ile, grub, chaos), barwa, kryje, za, pilka)


def ped(k, kat, ile=60, dl=(500, 1500), gr=(2, 14), pas=None, barwa=BIEL, kryje=0.8, szybko=190, co=2, za=True, pilka=False, luk=0.0, z=0):  # linie prędkości: pędzą wzdłuż kąta
    k.linie(T.pedowe(k.f // co * 5 + z, kat, ile, dl, gr, pas, k.f * szybko, luk=luk), barwa, kryje, za, pilka)


def kreski(k, x, y, r0, r1, ile, gr=7, od=0.0, do=360.0, barwa=BIEL, obw=5, kryje=1.0, z=0, za=False):  # kilka krótkich kresek dookoła punktu, jak przy klaśnięciu
    A, B = np.zeros((H, W), np.uint8), None; r = los(z, k.f // 2, 5); q = []
    for i in range(ile):
        a = math.radians(od + (do - od) * (i + 0.5) / ile + r.normal() * 4); c, s = math.cos(a), -math.sin(a); u, v = r0 * r.uniform(0.92, 1.1), r1 * r.uniform(0.85, 1.12); g = gr * r.uniform(0.7, 1.2) / 2
        q.append([(x + c * u - s * g * 0.5, y + s * u + c * g * 0.5), (x + c * (u * 0.6 + v * 0.4) - s * g, y + s * (u * 0.6 + v * 0.4) + c * g), (x + c * v, y + s * v), (x + c * (u * 0.6 + v * 0.4) + s * g, y + s * (u * 0.6 + v * 0.4) - c * g), (x + c * u + s * g * 0.5, y + s * u - c * g * 0.5)])
    T._wielokaty(A, q)
    if obw:
        x0, y0, x1, y1 = (max(0, int(x - r1 * 1.3 - 20)), max(0, int(y - r1 * 1.3 - 20)), min(W, int(x + r1 * 1.3 + 20)), min(H, int(y + r1 * 1.3 + 20)))
        if x1 > x0 and y1 > y0:
            B = np.zeros((H, W), np.uint8); B[y0:y1, x0:x1] = cv2.dilate(A[y0:y1, x0:x1], cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * obw + 1, 2 * obw + 1))); k.linie(B, TUSZ, kryje, za)
    k.linie(A, barwa, kryje, za)


def fala(k, x, y, r, gr, barwa=BIEL, kryje=1.0, ry=None, za=False):  # rozchodzący się okrąg, nierówny jak odręczny
    A = np.zeros((H, W), np.uint8); a = np.linspace(0, 2 * math.pi, 90); q = los(int(x), int(y), k.f // 2); f = 1 + 0.018 * np.sin(3 * a + q.uniform(0, 6)) + 0.012 * np.sin(7 * a + q.uniform(0, 6))
    p = np.stack([x + np.cos(a) * r * f, y + np.sin(a) * (ry or r) * f], 1); cv2.polylines(A, [np.round(p * 16).astype(np.int32)], True, 255, max(1, round(gr)), cv2.LINE_AA, 4); k.linie(A, barwa, kryje, za)


def klatka_tuszem(k, wariant, cx, cy, z, akcent=CZERW, **r):
    k.ob = T.uderzenie(k.ob, k.post, k.kontur(), wariant, cx, cy, z, akcent, **r)


# ------------------------------------------------------------------ 72 porwanie: pierwszy huk
@od_do(72, 75, 2)
def huk_goryla(k):
    klatka_tuszem(k, ("ciemny", "bialy", "barwny")[k.f - 72], 560, 700, k.f, CCZERW, rx=330, ry=430)


@od_do(75, 84, 1)
def po_huku(k):
    e = k.f - 75; skup(k, 560, 720, 400 + 45 * e, 560 + 60 * e, 110 - 8 * e, 0.018, kryje=0.95 - 0.08 * e)


@od_do(72, 86, 3)
def don(k):
    k.dz(72, 86, 380, 372, "ドン！", "reggae", 350, ((0, 0, 1, 5), (0.86, 0.12, 1.14, -3), (1.60, -0.02, 1.02, -8)), "huk", 6, sila=0.75, srodek=(1.05, 1.5), drzy=4)


@od_do(84, 90, 1)
def oczy_zaplon(k):
    e = k.f - 84; skup(k, 575, 540, 230 + 40 * e, 210 + 40 * e, 90, 0.013, (255, 70, 80), 0.75 - 0.1 * e, 0.5)


@od_do(87, 108, 3)
def groza(k):
    for i, (x, y, em, od) in enumerate(((132, 478, 250, 87), (336, 330, 212, 90), (516, 232, 178, 93), (984, 1040, 200, 96))):  # ゴゴゴゴ wisi w powietrzu i drży
        k.dz(od, 108, x, y, "ゴ", "dela", em, ((0, 0, 1, (-8, 5, -4, 7)[i]),), "groza", wej="hop", sila=0.7, drzy=4, dryf=(0, -0.7), z=300 + 10 * i, persp=((0.0, 0.05), (1.0, -0.06), (1.05, 1.0), (0.06, 0.95)))


@od_do(84, 108, 2)
def raster_goryla(k):
    T.raster(k.ob, 0.30, 0.9, 12, kolor=(10, 8, 34), kryje=0.55)


@od_do(84, 92, 3)
def blask_oczu(k):
    e = k.f - 84; s = (0.35, 1.0, 0.8, 0.55, 0.4, 0.28, 0.18, 0.1)[e]
    for x, y in ((486, 520), (598, 526)):
        k.blysk(x, y, 210 * s, 60 * s, (255, 96, 90), 0.95, 0.03); k.blysk(x, y, 120 * s, 34 * s, BIEL, 1.0, 0.05)


# ------------------------------------------------------------------ 108 kapsuła: mama puka w szybę
@od_do(110, 132, 3)
def puka(k):
    for od, x, y, em, kat in ((110, 186, 900, 150, 13), (114, 812, 890, 150, -11), (118, 500, 676, 168, 4)):  # na szybie, obok buzi mamy
        k.dz(od, od + 11, x, y, "バン", "dela", em, rz(2, 1.0, 1.12, 8, 0.94), "jasny", kat, sila=0.6, za=False, z=od)


# ------------------------------------------------------------------ 132 dwa: maleńkie kopnięcie, wielka cisza
@od_do(138, 170, 3)
def drepcze(k):
    for i, od in enumerate((138, 142, 146, 150)):
        k.dz(od, od + 7, (262, 214, 280, 226)[i], (1236, 1300, 1182, 1262)[i], "トテ", "potta", 58, rz(2, 1.0, 0.86, 6, 0.9), "maly", (9, -7, 6, -9)[i], "hop", za=False, dryf=(-4, -3), z=40 + i)
    k.dz(156, 168, 596, 1150, "ぽふ", "potta", 66, rz(2, 1.0, 0.9, 8, 0.92), "maly", 6, "hop", 0.8, za=False, dryf=(1, -1.6))
    if 156 <= k.f < 160:
        kreski(k, 600, 1290, 74, 74 + 12 * (k.f - 155), 3, 7, 60, 150, obw=4)


@od_do(158, 168, 3)
def cisza_kropki(k):  # シーン… litera po literze
    for i, z in enumerate("シーン…"):
        k.dz(159 + i, 168, 116 + 134 * i, 400 - 8 * i, z, "mincho", 132, ((0, 0, 1, 0),), "cichy", wej="cicho", za=True, dryf=(0.5, 0), z=70 + i)


@od_do(168, 176, 1)
def gemba_z_gory(k):
    ped(k, -90, 46, (500, 1300), (3, 18), kryje=0.8 - 0.09 * (k.f - 168), szybko=260)


@od_do(168, 180, 3)
def nu(k):
    k.dz(168, 180, 128, 1190, "ヌッ", "reggae", 190, ((0, 0, 1.0, 4), (0.08, 0.86, 0.72, -5)), "fiolet", 5, za=False, sila=0.7)


@od_do(168, 204, 2)
def raster_geby(k):
    T.raster(k.ob, 0.27, 0.85, 12, kolor=(10, 8, 34), kryje=0.5)


@od_do(188, 204, 3)
def smiech(k):  # ガッハッハ po obu stronach gęby, w rytm śmiechu
    for i, (od, x, y, t, em, kat) in enumerate(((191, 108, 540, "ガッ", 166, 10), (195, 968, 620, "ハッ", 154, -12), (198, 100, 800, "ハッ", 150, 6), (201, 980, 860, "ハッ", 166, -8))):
        k.dz(od, 204, x, y, t, "reggae", em, ((0, 0, 1.0, 5), (0.60, 0.26, 0.62, -6)), "czerw", kat, za=False, sila=0.6, drzy=4, z=120 + 10 * i)


# ------------------------------------------------------------------ 204 pstryk
@od_do(204, 228, 3)
def pstryk(k):
    if k.f < 208:
        kreski(k, 560, 1262, 90 + 30 * (k.f - 204), 190 + 60 * (k.f - 204), 9, 16, -10, 190, obw=6)
    k.dz(204, 216, 742, 1016, "ピンッ", "reggae", 214, rz(3, 0.86, 1.0, 16, 0.88), "zloty", 4, za=False, sila=0.7)
    k.dz(222, 228, 742, 1262, "ズボッ", "reggae", 236, rz(3, 1.1, 0.78, -12, 0.88), "jasny", 0, za=False, sila=0.6)


@od_do(206, 222, 3)
def leci(k):  # ヒューン za pingwinem
    for i, (z, x, y, kat) in enumerate((("ヒ", 236, 690, 20), ("ュ", 336, 540, 14), ("ー", 474, 424, 34), ("ー", 640, 336, 18), ("ン", 806, 316, -6))):
        k.dz(206 + 2 * i, 222, x, y, z, "potta", (184, 142, 170, 150, 138)[i], ((0, 0, 1, 0),), "jasny", kat, "hop", za=True, z=170 + 10 * i, dryf=(1.5, -1.5))


# ------------------------------------------------------------------ 228 kotek
@od_do(231, 240, 3)
def siaka(k):
    k.dz(231, 240, 176, 818, "グスン", "potta", 58, rz(3, 0.9, 1.0, 10, 0.92), "maly", 6, "hop", za=False, dryf=(-0.6, -1.5))


@od_do(240, 246, 1)
def tup_linie(k):
    skup(k, 700, 1330, 420 + 50 * (k.f - 240), 420 + 50 * (k.f - 240), 90, 0.016, kryje=0.85 - 0.13 * (k.f - 240))


@od_do(240, 252, 3)
def tup(k):
    k.dz(240, 252, 250, 392, "ザッ", "reggae", 316, ((0, 0, 1.12, 5), (0.80, 0.20, 0.74, -6)), "jasny", 8, sila=0.7)


@od_do(264, 277, 3)
def pat(k):
    k.dz(264, 276, 150, 984, "ポン", "potta", 104, rz(2, 1.0, 0.92, 12, 0.94), "maly", 6, "hop", 0.75, za=False, dryf=(-0.4, -0.8))
    if k.f < 268:
        kreski(k, 330, 1160, 150, 180 + 14 * (k.f - 264), 3, 9, 118, 176, obw=4)


@od_do(280, 288, 3)
def szalik(k):
    k.dz(280, 288, 690, 1330, "ふわっ", "potta", 84, rz(3, 1.0, 0.8, 10, 0.88), "maly", 4, "hop", za=False, dryf=(1, -1.5))


@od_do(288, 312, 1)
def podmuch(k):
    e = k.f - 288; ped(k, 4, max(16, 78 - 6 * e), (500, 1600), (2, 13), kryje=max(0.35, 0.9 - 0.06 * e), szybko=210, luk=-0.05)


@od_do(288, 304, 3)
def trzepot(k):
    k.dz(288, 304, 868, 250, "バサッ", "reggae", 172, rz(3, 1.12, 0.84, -10, 0.84, luk=0.1), "jasny", 0, sila=0.6, dryf=(2.4, 0.4))


# ------------------------------------------------------------------ 348 pudło
@od_do(354, 366, 1)
def rozbieg(k):
    e = k.f - 354; skup(k, 600, 640, 470 - 8 * e, 640 - 10 * e, 50 + 6 * e, 0.014 + 0.0006 * e, kryje=0.30 + 0.045 * e)


@od_do(366, 369, 2)
def kopniak(k):
    klatka_tuszem(k, ("bialy", "ciemny", "barwny")[k.f - 366], 600, 1180, k.f, CZERW, rx=360, ry=360)


@od_do(366, 372, 3)
def kopniak_dzwiek(k):
    k.dz(366, 372, 330, 1010, "ドゴォ！", "dela", 236, ((0, 0, 1.0, 6), (0.86, -0.06, 1.14, -2), (1.58, 0.16, 0.70, -5), (2.06, -0.02, 1.0, -9)), "huk", 12, za=False, sila=0.6)


@od_do(372, 378, 1)
def pedzi(k):
    skup(k, 420, 940, 250, 330, 130, 0.022, kryje=0.92, chaos=0.7)


@od_do(378, 396, 3)
def zlapal(k):
    e = k.f - 378
    if e < 6:
        fala(k, 298, 1048, 170 + 46 * e, 9 - 1.4 * e, kryje=0.95 - 0.13 * e)
    k.dz(378, 387, 282, 640, "ピタッ", "dela", 204, rz(3, 1.1, 0.86, 6, 0.95), "jasny", 4, za=False, sila=0.4)
    for i, od in enumerate((388, 391)):  # piłka kręci się na palcu
        k.dz(od, 396, (214, 352)[i], (628, 492)[i], "くる", "potta", 60, rz(2, 1.0, 0.92, (-62, 14)[i], 0.9), "maly", 0, "hop", za=False, dryf=((-1, -2), (2, -1))[i], z=230 + i)


@od_do(372, 396, 2)
def raster_palca(k):
    if k.f >= 378:
        T.raster(k.ob, 0.27, 0.85, 12, kolor=(10, 8, 34), kryje=0.5)


@od_do(396, 408, 1)
def dmucha(k):
    e = k.f - 396; skup(k, 570, 560, 330 + 6 * e, 420 + 8 * e, 90, 0.020, kryje=min(0.85, 0.25 + 0.15 * e), chaos=0.8, co=1)


@od_do(396, 408, 3)
def fu(k):
    k.dz(396, 405, 330, 1280, "フッ", "potta", 128, ((0, 0, 1, 4), (0.66, 0.16, 0.66, -6)), "maly", 8, "hop", za=False, dryf=(5, -9))
    k.dz(405, 408, 340, 1120, "ドサッ", "reggae", 250, rz(3, 1.05, 0.8, 8, 0.86), "jasny", 4, za=False)


@od_do(408, 420, 3)
def serio(k):
    k.dz(409, 420, 292, 420, "チーン", "mincho", 128, rz(3, 1, 1, 0, 1.06), "cichy", 0, "cicho", za=False, dryf=(0, -0.8))


# ------------------------------------------------------------------ 420 trening: krótkie rozbłyski przy każdym kopnięciu są w nakladki_liczby (razem z HUSS)
@od_do(468, 492, 3)
def ciagnie(k):
    for i, od in enumerate((470, 482)):
        k.dz(od, od + 10, (190, 850)[i], (1380, 1330)[i], "ズズ", "dela", 120, rz(2, 0.9, 1.1, (-4, 6)[i], 0.96), "jasny", 0, za=False, drzy=4, z=250 + i)


@od_do(540, 564, 3)
def spi(k):
    for i, z in enumerate("スヤァ…"):
        k.dz(544 + 3 * i, 564, 128 + 86 * i, 716 - 46 * i, z, "potta", (96, 88, 68, 84)[i], ((0, 0, 1, (6, -5, 8, 24)[i]),), "cichy", 0, "cicho", za=False, dryf=(0.5, -1.0), z=260 + i)


# ------------------------------------------------------------------ 564 gołąb
@od_do(564, 574, 3)
def kroki(k):
    for i, od in enumerate((564, 573)):
        k.dz(od, od + 8, (420, 330)[i], (1330, 1290)[i], "コツ", "reggae", 100, rz(2, 1.0, 0.86, 8, 0.9), "jasny", 6, za=False, z=280 + i)


# ------------------------------------------------------------------ 636 technika
@od_do(744, 748, 2)
def fiolet_tuszem(k):
    klatka_tuszem(k, ("ciemny", "bialy", "barwny", "ciemny")[k.f - 744], 540, 960, k.f, FIOLET, rx=330, ry=430, fx=k.fx)


@pam
def _zar(e):  # środek kuli z włóczki: jasny punkt rośnie, brzegi zostają w fiolecie
    y, x = np.mgrid[0:H // 3, 0:W // 3].astype(np.float32); r = np.hypot(x * 3 - 540, (y * 3 - 960) * 0.80) / (1.0 + 0.045 * e); pr, b = zip(*((0, (255, 240, 255)), (110, (255, 206, 255)), (300, (214, 118, 255)), (560, (142, 66, 255)), (900, (84, 34, 190)), (1300, (52, 20, 132))))
    return np.dstack([np.interp(r, pr, [q[i] for q in b]) for i in range(3)]).astype(np.float32)


@od_do(748, 756, 0)
def w_kule(k):  # kula przykrywa cały kadr: zamiast migających łat pęd w jej głąb (barwy rozciągnięte od środka), jasność prawie stała
    s = 1.0 if k.fx is None else gladko((float(k.fx[::8, ::8].mean()) / 255 - 0.62) / 0.25)
    if s <= 0.01: return
    w, h = W // 3, H // 3; m = cv2.resize(k.ob, (w, h), interpolation=cv2.INTER_AREA); R = math.hypot(w, h) / 2; q = cv2.warpPolar(m, (320, 720), (w / 2, h / 2), R, cv2.WARP_POLAR_LINEAR | cv2.INTER_LINEAR)
    q = cv2.blur(cv2.blur(q, (190, 1), borderType=cv2.BORDER_REPLICATE), (120, 5), borderType=cv2.BORDER_REPLICATE).astype(np.float32); n = np.random.default_rng(k.f // 2).normal(size=(180, 1)).astype(np.float32); q *= (1 + 0.16 * cv2.resize(n, (1, 720), interpolation=cv2.INTER_CUBIC)).reshape(720, 1, 1)
    q = cv2.warpPolar(np.clip(q, 0, 255).astype(np.uint8), (w, h), (w / 2, h / 2), R, cv2.WARP_POLAR_LINEAR | cv2.WARP_INVERSE_MAP | cv2.INTER_LINEAR); o = cv2.resize(np.clip(0.42 * q + 0.58 * _zar(k.f - 748), 0, 255).astype(np.uint8), (W, H), interpolation=cv2.INTER_CUBIC)
    k.ob = cv2.addWeighted(o, s, k.ob, 1 - s, 0)


@od_do(748, 756, 1)
def po_strzale(k):
    e = k.f - 748; skup(k, 540, 960, 380 + 20 * e, 520 + 24 * e, 150, 0.026, JFIOLET, 0.95, 0.5)


@od_do(744, 756, 3)
def dogoo(k):
    k.dz(744, 756, 500, 1196, "ドゴォォ！", "dela", 270, ((0, 0, 1.06, 6), (0.88, -0.05, 1.18, -2), (1.62, 0.18, 0.70, -4), (2.08, 0.08, 0.84, -7), (2.58, -0.08, 1.1, -10)), "fiolet", 5, za=False, sila=0.8, drzy=5)


# ------------------------------------------------------------------ 756 starcie
@od_do(756, 780, 1)
def orze(k):
    skup(k, 330, 760, 300, 420, 120, 0.020, JFIOLET, 0.85, 0.7)


@od_do(757, 780, 3)
def orze_dzwiek(k):
    for i, (x, y, em) in enumerate(((150, 330, 190), (330, 262, 210), (536, 214, 236))):
        k.dz(757 + 3 * i, 780, x, y, "ゴ", "dela", em, ((0, 0, 1, (-6, 5, -5)[i]),), "fiolet", 0, "bum", drzy=6, z=310 + 10 * i, persp=((0.0, 0.06), (1.0, -0.05), (1.06, 1.0), (0.05, 0.96)))


@od_do(780, 816, 1)
def trzyma(k):
    n = (k.f - 780) % 6; skup(k, 520, 880, 430 + 26 * n, 590 + 30 * n, 84, 0.015, BIEL, 0.75 - 0.10 * n)


@od_do(816, 840, 3)
def stoi(k):
    k.dz(816, 828, 236, 340, "ピタッ", "dela", 176, rz(3, 1.08, 0.86, 7, 0.95), "jasny", 4, "bum", 0.6)  # w wolnym niebie nad głową


@od_do(816, 840, 2)
def raster_usmiechu(k):
    T.raster(k.ob, 0.27, 0.85, 12, kolor=(10, 8, 34), kryje=0.5)


@od_do(840, 864, 1)
def biegnie(k):
    e = k.f - 840; skup(k, 540, 900, 420 - 3 * e, 600 - 4 * e, 40 + 4 * e, 0.012 + 0.0004 * e, kryje=0.35 + 0.02 * e)


@od_do(840, 864, 3)
def tupot(k):  # od とて do ドド: im bliżej, tym większe
    for i, od in enumerate(range(840, 858, 3)):
        t, fo, em, st = (("とて", "potta", 60, "maly"), ("とて", "potta", 76, "maly"), ("ドド", "dela", 92, "czerw"), ("ドド", "dela", 124, "czerw"), ("ドド", "dela", 158, "czerw"), ("ドド", "dela", 200, "czerw"))[i]
        k.dz(od, min(864, od + 9), (150, 900, 170, 880, 190, 860)[i], (1330, 1290, 1300, 1330, 1290, 1300)[i], t, fo, em, rz(2, 0.94, 1.08, (4, -4)[i % 2], 0.96), st, (6, -6)[i % 2], "hop" if i < 2 else "bum", za=False, z=350 + 10 * i, drzy=0 if i < 2 else 3)


@od_do(864, 876, 3)
def pof(k):
    k.dz(864, 875, 640, 1212, "ぽふ", "potta", 62, rz(2, 1.0, 0.9, 8, 0.92), "maly", 6, "hop", 0.8, za=False, dryf=(0.6, -1.2))
    if k.f < 868:
        kreski(k, 526, 1120, 46, 68 + 12 * (k.f - 864), 3, 7, -52, 52, obw=4)


# ------------------------------------------------------------------ 888 gol
@od_do(888, 892, 2)
def wybuch(k):
    e = k.f - 888; klatka_tuszem(k, ("bialy", "barwny", "barwny", "barwny")[e], 540, 990, k.f, (FIOLET, FIOLET, (206, 40, 150), FIOLET)[e], rx=250, ry=250, ile=230, fx=k.fx)  # biel tylko raz: dalej zmienia się barwa, nie jasność


@od_do(892, 906, 1)
def po_wybuchu(k):
    e = k.f - 892; skup(k, 540, 1000, 330 + 40 * e, 330 + 46 * e, 130 - 6 * e, 0.018, (255, 238, 190), 0.85 - 0.055 * e, 0.6)


@od_do(912, 921, 3)
def gwiazdka(k):  # goryl znika na niebie; zanim kamera zjedzie w dół, błysk gaśnie
    e = k.f - 912; s = (0.35, 1.0, 1.25, 1.0, 0.85, 0.74, 0.62, 0.42, 0.2)[e]
    k.blysk(592, 866, 360 * s, 460 * s, (255, 250, 214), 1.0, 0.032, kat=3 * e)
    k.dz(913, 920, 800, 700, "キラッ", "reggae", 176, rz(3, 1, 0.86, 14, 0.88), "zloty", 4, "hop", za=False, dryf=(0.6, -0.8))


@od_do(921, 932, 3)
def piatka(k):  # wielka łapa i maleńkie skrzydełko (iskry ma już obraz)
    k.dz(922, 931, 628, 548, "ペチッ", "potta", 96, rz(3, 1.0, 0.86, 10, 0.9), "maly", 5, "hop", za=False, dryf=(0.5, -2))


@od_do(921, 936, 3)
def tlum(k):
    for i, (x, y, t, em, od) in enumerate(((742, 330, "ワ", 190, 921), (884, 450, "ァ", 160, 923), (930, 600, "ァ", 142, 925), (884, 736, "ァ", 126, 927))):
        k.dz(od, 936, x, y + 10 * math.sin(0.9 * (k.f - od) + i), t, "reggae", em, ((0, 0, 1, (8, 14, 4, -10)[i]),), "zloty", 0, "hop", drzy=2, z=400 + 10 * i)


@od_do(899, 912, 3)
def gooru(k):  # głos trybun pod naszym GOOOAL!!!
    for i, z in enumerate("ゴーーール！"):
        k.dz(899 + i, 912, 214 + 116 * i, 672 - 7 * i + 9 * math.sin(0.8 * k.f - i), z, "dela", (132, 116, 116, 116, 132, 132)[i], ((0, 0, 1, 8),), "czerw", 0, "hop", z=430 + 10 * i)
