# -*- coding: utf-8 -*-
"""Całe obrazy rysowane w 2D: plansza odcinka (312–348), przedstawienie gołębia, kadr przecięty mieczem w RUNDZIE 2, wielkie znaki pędzlem w technice. Końcówka jest w nakladki_koniec.py. Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, CZERW, H, PAPIER, TUSZ, W, pam, wklej
from nakladki_os import litery, od_do, los, wali, gladko, zwalnia, przesun, drganie, klocki


# ------------------------------------------------------------------ PLANSZA ODCINKA
@pam
def _tlo_planszy():
    A = T.papier().copy().astype(np.float32); y = np.arange(H, dtype=np.float32)[:, None]; n = P.szum(H, W, 210, 31)
    k = np.clip(1 - (y + 46 * n) / 640, 0, 1) ** 1.25 * 0.86  # barwne niebo przechodzące w papier, jak w drzeworycie
    A = A * (1 - k[..., None]) + np.float32((62, 74, 146)) * k[..., None]
    k = np.clip((y - 1500 + 40 * n) / 520, 0, 1) ** 1.3 * 0.50; A = A * (1 - k[..., None]) + np.float32((126, 142, 196)) * k[..., None]
    A = np.clip(A, 0, 255).astype(np.uint8)
    kr = np.zeros((H, W), np.uint8); cv2.circle(kr, (318, 452), 168, 255, -1, cv2.LINE_AA); kr = P.postrzep(kr, 3.0, 60, 1.0, 9)  # księżyc za szczytem: tam idzie pingwin
    P.barwa(A, (kr * np.clip(1.15 + 0.35 * P.szum(H, W, 26, 44), 0, 1)).astype(np.uint8), (255, 247, 218), 0.95)
    g = T.gora_tuszem(11, ((0, 960), (90, 800), (170, 690), (236, 520), (300, 428), (352, 520), (430, 640), (560, 770), (700, 850), (1080, 990)), 1120, 1.0, 560)
    dal = T.gora_tuszem(21, ((0, 900), (180, 820), (420, 880), (640, 740), (760, 640), (850, 700), (1080, 800)), 1080, 0.7, 420); dal[np.maximum.accumulate(g > 90, 0)] = 0  # dalsze pasmo nie prześwieca przez bliższe
    P.barwa(A, dal, (92, 104, 164), 0.42)
    k = 1 - 0.55 * np.clip((np.arange(W, dtype=np.float32) - 330) / 160, 0, 1)[None] * np.clip((np.arange(H, dtype=np.float32) - 470) / 120, 0, 1)[:, None]  # prawe zbocze jaśniejsze: na nim stoi tytuł
    P.barwa(A, (g * k).astype(np.uint8), TUSZ, 0.94)
    return A


@pam
def pingwin_tuszem(h):  # od tyłu, malutki → maska tuszu; stopy na dole
    S = 6; w = h; A = np.zeros((h * S + 40, w * S), np.uint8); q = lambda p: [np.round(np.float64([(w / 2 + x * h, (1 - y) * h) for x, y in p]) * S * 16).astype(np.int32)]
    f = lambda p, v=255: cv2.fillPoly(A, q(p), v, cv2.LINE_AA, 4)
    f([(-0.27, 0.10), (-0.30, 0.34), (-0.27, 0.56), (-0.235, 0.80), (-0.16, 0.90), (0.0, 0.93), (0.16, 0.90), (0.235, 0.80), (0.27, 0.56), (0.30, 0.34), (0.27, 0.10), (0.16, 0.05), (-0.16, 0.05)])
    f([(-0.05, 0.90), (-0.11, 1.0), (-0.01, 0.95), (0.03, 1.02), (0.05, 0.94), (0.12, 0.97), (0.06, 0.88)])  # czub
    f([(-0.25, 0.56), (-0.43, 0.30), (-0.40, 0.25), (-0.27, 0.36)]); f([(0.25, 0.56), (0.42, 0.36), (0.40, 0.29), (0.27, 0.37)])  # skrzydełka
    f([(-0.20, 0.06), (-0.22, 0.0), (-0.04, 0.0), (-0.05, 0.07)]); f([(0.05, 0.06), (0.04, 0.02), (0.20, 0.02), (0.20, 0.08)])
    return cv2.resize(P.postrzep(A, h * S * 0.010, h * S * 0.2, h * S * 0.004, 3), (w, h + 40 // S), interpolation=cv2.INTER_AREA)


@pam
def napis_pionowy(tekst, em, font, sucho, gruba, barwa, halo=0.0, odstep=1.0, ziarno=0):  # kolumna malowana pędzlem → duszek
    S = 1.5; m = P.litery_pion(tekst, font, int(em * S), odstep); m, _, _ = P.przytnij(m, int(em * S * 0.14)); m = P.pedzlem(m, em * S, sucho, ziarno, gruba)
    return P.zloz(([(P.obwodka(m, em * S * halo), PAPIER)] if halo else []) + [(m, barwa)], S)


@pam
def napis_drukowany(tekst, font, wys, barwa, halo=0.0, swiatlo=0.035, ziarno=0):  # łacińskie litery jak odbite z drewnianego klocka → duszek, dx, dy
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(tekst, font, em, swiatlo); p = int(wys * S * 0.3); A = np.zeros((int(wys * S * 1.3) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(wys * S * 1.05)
    for z, x in lit:
        m, a, b, _ = P.glif(font, z, em)
        if m is not None: P._dodaj(A, m, p + x + a, lin + b)
    A = P.postrzep(A, wys * S * 0.006, wys * S * 0.4, wys * S * 0.005, ziarno); h, w = A.shape; o = P.obwodka(A, wys * S * halo) if halo else None
    dr = np.clip(1.62 + 0.55 * P.szum(h, w, 5.0, ziarno + 9) + 0.55 * P.szum(h, w, 60.0, ziarno + 8), 0, 1); A = (A * dr).astype(np.uint8)  # farba nie wszędzie dobrze przylega
    return P.zloz(([(o, PAPIER)] if halo else []) + [(A, barwa)], S), -p / S, -lin / S


@pam
def pieczec(bok, z=0):  # czerwona pieczęć z odciskiem łapki
    S = 3; b = bok * S; A = np.zeros((b, b), np.uint8); cv2.rectangle(A, (int(b * 0.05), int(b * 0.05)), (int(b * 0.95), int(b * 0.95)), 255, -1)
    for x, y, r, q in ((0.5, 0.64, 0.19, 0.16), (0.24, 0.46, 0.085, 0.11), (0.41, 0.29, 0.085, 0.115), (0.61, 0.29, 0.085, 0.115), (0.78, 0.47, 0.085, 0.11)):
        cv2.ellipse(A, (int(x * b), int(y * b)), (int(r * b), int(q * b)), 0, 0, 360, 0, -1, cv2.LINE_AA)
    A = P.postrzep(A, b * 0.014, b * 0.14, b * 0.007, z); A = (A * np.clip(1.25 + 0.6 * P.szum(b, b, 9.0, z + 3), 0, 1)).astype(np.uint8)
    return P.zloz([(A, (206, 30, 46))], S)


@pam
def _platki(n, z):
    r = np.random.default_rng(z); return np.stack([r.uniform(0, W, n), r.uniform(0, H, n), r.uniform(2.5, 9, n) ** 1.0, r.uniform(0, 6.28, n), r.uniform(0.6, 1.3, n)], 1)


def snieg(ob, f, n=130, z=5, wiatr=-3.0, spad=5.0, kryje=0.95, skala=1.0, barwa=BIEL):  # płatki namalowane jednym dotknięciem pędzla
    A = np.zeros((H, W), np.uint8)
    for x, y, r, a, v in _platki(n, z):
        r *= skala; X = (x + (wiatr * f + 16 * math.sin(a + f * 0.09)) * v * (0.5 + r / 9)) % (W + 40) - 20; Y = (y + spad * f * v * (0.5 + r / 9)) % (H + 40) - 20
        cv2.ellipse(A, (int(X * 16), int(Y * 16)), (int(r * 16), int(r * 0.78 * 16)), math.degrees(a), 0, 360, 255, -1, cv2.LINE_AA, 4)
    P.barwa(ob, A, barwa, kryje)


@pam
def _krople(z, r):
    return P.zloz([(T.chlapniecie(z, r, 80, grube=0.030), TUSZ)])


SZALIK = ((280, 1024, 16), (350, 984, 42), (460, 1004, 70), (610, 1076, 92), (800, 1070, 98), (960, 962, 92), (1130, 856, 84))


def plansza_odcinka(e):  # e: klatka od 312; uderzenia w 0 i 12
    A = _tlo_planszy().copy(); f = e
    # światło stadionu na szczycie
    g = T.gwiazdka(17 + 4 * math.sin(e * 0.8), 26, 0.05); P.barwa(A[424 - g.shape[0] // 2:424 - g.shape[0] // 2 + g.shape[0], 302 - g.shape[1] // 2:302 - g.shape[1] // 2 + g.shape[1]], g, (255, 190, 50))
    snieg(A, f, 150, 5)
    # ślady i pingwin
    for i in range(11):
        t = i / 10; x, y = 268 + 210 * t ** 1.5 + 60 * t, 1078 + 66 * t; cv2.ellipse(A, (int(x + (6 if i % 2 else -6)), int(y)), (5, 2), -15, 0, 360, (112, 122, 168), -1, cv2.LINE_AA)
    # szalik: jedno czerwone pociągnięcie przez cały kadr
    m, t, x, y = T.pociagniecie(SZALIK, 8, 0.62, 0.3, 0.5); q = min(1, 0.30 + (e + 1) / 10) if e < 10 else 1; M = T.na_kadr(T.odslon(m, t, q ** 0.8), x, y)
    P.barwa(A, cv2.warpAffine(M, np.float32([[1, 0, 0], [0, 1, 9]]), (W, H)), (96, 20, 60), 0.30); P.barwa(A, M, CZERW)
    p = pingwin_tuszem(128); P.barwa(A[958:958 + p.shape[0], 190:190 + p.shape[1]], p, TUSZ)
    for q, b in (([(212, 1016), (232, 1027), (262, 1028), (296, 1016), (297, 1030), (264, 1044), (232, 1043), (211, 1031)], CZERW), ([(270, 1030), (296, 1022), (310, 1052), (286, 1060)], CZERW)):  # zwój wokół szyi i krótki koniec
        cv2.fillPoly(A, [np.int32(q)], b, cv2.LINE_AA)
    # japoński tytuł w trzech kolumnach
    s = wali(e, 0.45); wklej(A, napis_pionowy("第一話", 112, "syuku", 0.45, 0.020, TUSZ, 0.05, 1.02, 3), 862, 218 + 170, s, trzymaj=(0.5, 0.5))
    if e >= 12:
        for nr, (t, em, x, y) in enumerate((("ペンギンの", 164, 694, 216), ("行き先", 246, 478, 300))):
            a = e - 12 - nr
            if a >= 0:
                d = napis_pionowy(t, em, "syuku", 0.42, 0.024, TUSZ, 0.035, 0.98, 7 + nr); wklej(A, d, x, y + d.shape[0] / 2, wali(a, 0.30))
        wklej(A, pieczec(92), 862, 640, wali(e - 15, 0.7))
    # angielski
    def wiersz(t, wys, x, y, a, b=TUSZ, sw=0.035, sila=0.22, z=0):
        if a >= 0:
            d, dx, dy = napis_drukowany(t, "anton", wys, b, 0.10, sw, z); s = wali(a, sila); wklej(A, d, x + dx + d.shape[1] / 2, y + dy + d.shape[0] / 2, s)
    wiersz("EPISODE 1", 58, 70, 1206, e, CZERW, 0.10)
    wiersz("WHERE THE PENGUIN", 98, 68, 1326, e - 12, z=1, sila=0.08); wiersz("WAS GOING", 98, 68, 1444, e - 12, z=2, sila=0.08)
    # tusz chlapie przy uderzeniach
    for kiedy, x, y, r, z in ((0, 862, 400, 270, 1), (12, 560, 640, 470, 2)):
        a = e - kiedy
        if 0 <= a:
            wklej(A, _krople(z, r), x, y, min(1, 0.50 + 0.25 * a))
    snieg(A, f + 40, 16, 9, -7, 11, 0.95, 2.4)
    dx, dy = drganie(e, 26, 1) if e < 12 else drganie(e - 12, 34, 2)
    return przesun(A, 1.012 + 0.0011 * e, dx, dy, 500, 800)


@od_do(312, 348, 0)
def odcinek(k):
    k.ob = plansza_odcinka(k.f - 312)


# ------------------------------------------------------------------ GOŁĄB: stopklatka z planszą imienia
@pam
def _tlo_imienia():  # złoto, promienie i raster
    A = np.full((H, W, 3), (255, 200, 52), np.uint8); P.barwa(A, T.skupienie(5, 700, 700, 330, 420, 90, 0.10, 0.25, wiazki=60), (255, 226, 120))
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); c = np.clip((np.hypot(x - 700, (y - 760) * 0.8) - 420) / 900, 0, 1) * 235; P.barwa(A, T.kropki(c.astype(np.uint8), 24, 27), (240, 120, 40)); return A


@pam
def _pas_imienia():
    return T.pociagniecie(((-120, 1330, 150), (240, 1316, 236), (640, 1296, 250), (980, 1272, 220), (1220, 1250, 150)), 12, 0.55, 0.3, 0.4, S=1)


@od_do(573, 588, 2)
def golab_plansza(k):
    f = k.f; e = f - 573
    if f < 582 and k.post is not None:  # stopklatka: gołąb wycięty białą obwódką na złotym tle
        m = k.post; o = P.obwodka(cv2.resize(m, (W // 2, H // 2), interpolation=cv2.INTER_AREA), 9); o = cv2.resize(o, (W, H), interpolation=cv2.INTER_LINEAR); ob = _tlo_imienia().copy()
        P.barwa(ob, cv2.warpAffine(o, np.float32([[1, 0, 22], [0, 1, 26]]), (W, H)), (120, 40, 30), 0.55); P.barwa(ob, o, BIEL)
        a = cv2.merge([m] * 3); post = np.clip((k.ob.astype(np.float32) - 24) * 1.22 + 10, 0, 255).astype(np.uint8); ob = cv2.add(cv2.multiply(ob, cv2.bitwise_not(a), scale=1 / 255), cv2.multiply(post, a, scale=1 / 255))
        z = 1.10 - 0.10 * zwalnia((e + 1) / 3) + 0.004 * e; k.ob = przesun(ob, z, *drganie(e, 26, 9), 700, 760)


@od_do(573, 588, 4)
def golab_imie(k):
    f = k.f; e = f - 573; m, t, x, y = _pas_imienia(); wy = 1.0 if f < 585 else (588 - f) / 4
    P.barwa(k.ob, T.na_kadr(T.odslon(m, t, (e + 1.2) / 4), x, y), CZERW, wy)
    for i, (slowo, x, y) in enumerate((("COACH", 222, 1319), ("PIGEON", 690, 1290))):
        u = e - 1 - 2 * i
        if u >= 0:
            ob, li, dx, dy, sz = P.slowo(slowo, "anton", 146, "bialy", f // 3 % 3 + 5 * i, 0.12); g = ((sz / 2 - dx) / ob.shape[1], (-73 - dy) / ob.shape[0]); s = wali(u, (0.45, 0.14)[i])
            for q in (ob, li): wklej(k.ob, q, x, y, s, s, 3.4, wy, trzymaj=g)
    if 2 <= e and f < 582:
        d = napis_pionowy("ハト先生", 212, "syuku", 0.40, 0.024, TUSZ, 0.05, 0.98, 21); wklej(k.ob, d, 196, 640, wali(e - 2, 0.45))


# ------------------------------------------------------------------ technika z notatnika
@pam
def _nowy_strzal():  # złota tabliczka z gry
    return P.z_rgba(litery.tabliczka("godly", "NEW SHOT!", 4))


@pam
def _galaktyka_jp(z):
    S = 2; em = 196 * S; m = np.zeros((int(em * 1.24), int(em * 4.3)), np.uint8)
    for i, q in enumerate("銀河毛糸"):
        g, a, b, _ = P.glif("dela", q, em); P._dodaj(m, g, em * (0.14 + 1.01 * i) + a, em * 0.98 + b)
    m = P.postrzep(m, em * 0.006, em * 0.4, em * 0.004, z); o = P.obwodka(m, em * 0.034, z, 0.2); o2 = P.obwodka(m, em * 0.064, z + 1, 0.2); y, x = np.mgrid[0:m.shape[0], 0:m.shape[1]].astype(np.float32); t = np.clip((x / m.shape[1] + 0.35 * y / m.shape[0]) / 1.35, 0, 1)[..., None]
    n = P.szum(*m.shape, 60, 4)[..., None]; lico = np.clip(np.float32((255, 120, 214)) * (1 - t) + np.float32((90, 150, 255)) * t + 46 * n + 26, 0, 255); r = los(5); gw = np.zeros_like(m)
    for _ in range(90): cv2.circle(gw, (int(r.uniform(0, m.shape[1])), int(r.uniform(0, m.shape[0]))), int(r.integers(1, 5)), 255, -1, cv2.LINE_AA)
    return P.zloz([(P.wyciagnij(o2, 0, em * 0.05), TUSZ), (o2, TUSZ), (o, BIEL), (m, lico), (cv2.bitwise_and(gw, m), BIEL)], S)


@od_do(588, 600, 4)
def technika_nazwa(k):
    e = k.f - 588; dx, dy = drganie(e, 18, 4)
    wklej(k.ob, _galaktyka_jp(k.f // 3 % 3), 500 + dx, 330 + dy, wali(e, 0.7))
    if e >= 2: wklej(k.ob, klocki("GALAXY YARN", "fiolet", 5), 500 + dx, 506 + dy, 1.12 * wali(e - 2, 0.5))
    if e >= 4: wklej(k.ob, _nowy_strzal(), 500, 616, 1.12 * wali(e - 4, 0.6), kat=-3)


# ------------------------------------------------------------------ RUNDA 2: kadr przecięty mieczem
SKOS = 0.42; KAT = math.degrees(math.atan(SKOS)); _DL = math.hypot(1, SKOS)


@pam
def _odleglosc():  # odległość od linii cięcia: ujemna nad nią
    x = np.arange(W, dtype=np.float32)[None]; y = np.arange(H, dtype=np.float32)[:, None]; return (y - (960 - SKOS * (x - 540))) / _DL


@pam
def _brzeg(z):  # nierówny brzeg cięcia: ile przesuwa się w poprzek
    x = np.arange(W, dtype=np.float32)[None]; y = np.arange(H, dtype=np.float32)[:, None]; u = np.clip((x - SKOS * (y - 960)) / _DL / _DL + 200, 0, 1599).astype(np.int32); return (3.2 * P.szum(1, 1600, 90, 60 + z)[0] + 1.6 * P.szum(1, 1600, 12, 70 + z)[0])[u]


def polacz(a, ma, b, mb, f):  # u góry oczy goryla (b), na dole oczy kotka (a) → obraz, maska
    e = f - 600; c, s = 1 / _DL, -SKOS / _DL; w = (460 * math.exp(-0.62 * e) if e else 0) + 0.9 * (e - 18); szp = 15 + 90 * math.exp(-0.75 * max(0, e - 1)) if e else 0  # połówki zjeżdżają się wzdłuż cięcia i dalej powoli suną
    d = _odleglosc() + _brzeg(f // 3 % 3); przes = lambda im, k: cv2.warpAffine(im, np.float32([[1.04, 0, k * w * c - 0.02 * W], [0, 1.04, k * w * s - 0.02 * H]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    a, b = przes(a, -1), przes(b, 1); kd = cv2.merge([(np.clip(d - szp / 2 + 0.5, 0, 1) * 255).astype(np.uint8)] * 3); kg = cv2.merge([(np.clip(-d - szp / 2 + 0.5, 0, 1) * 255).astype(np.uint8)] * 3)
    ob = cv2.add(cv2.multiply(a, kd, scale=1 / 255), cv2.multiply(b, kg, scale=1 / 255)); m = None if ma is None or mb is None else cv2.add(cv2.multiply(przes(ma, -1), kd, scale=1 / 255), cv2.multiply(przes(mb, 1), kg, scale=1 / 255))
    if e:
        P.barwa(ob, (np.clip(szp / 2 + 9 - np.abs(d), 0, 1) * 255).astype(np.uint8), TUSZ); P.barwa(ob, (np.clip(szp / 2 - np.abs(d), 0, 1) * 255).astype(np.uint8), BIEL)
    return ob, m


@od_do(600, 603, 5)
def ciecie(k):  # błysk ostrza
    e = k.f - 600
    if e == 0:
        k.ob = cv2.convertScaleAbs(k.ob, alpha=0.32)
    x = np.arange(W, dtype=np.float32)[None]; t = np.clip(1 - np.abs(x - (380, 640, 900)[e]) / (520, 760, 620)[e], 0, 1); k.linie((np.clip((22, 16, 7)[e] * t - np.abs(_odleglosc()), 0, 1) * 255).astype(np.uint8), BIEL, 1, False)
    X = (700, 1000, 1070)[e]; k.blysk(X, 960 - SKOS * (X - 540), (330, 240, 120)[e], (330, 240, 120)[e], BIEL, 1, 0.03, kat=KAT)


@od_do(602, 636, 1)
def pedza_polowki(k):  # nad cięciem w prawo, pod cięciem w lewo
    A = T.pedowe(k.f // 2 * 3, KAT, 46, (400, 1300), (2, 11), (-1300, -40), k.f * 170); B = T.pedowe(k.f // 2 * 3 + 1, KAT, 46, (400, 1300), (2, 11), (40, 1300), -k.f * 170); k.linie(A, (255, 120, 110), 0.55); k.linie(B, (170, 216, 255), 0.6)


@pam
def _pas_rundy():  # w wolnym niebie nad gorylem: oczy zostają odkryte
    y = lambda x: 352 - SKOS * (x - 360); return T.pociagniecie(tuple((x, y(x) + d, w) for x, d, w in ((-140, 8, 110), (100, -4, 176), (380, 4, 190), (680, -4, 170), (900, 2, 90))), 31, 0.55, 0.3, 0.5, S=1)


@od_do(612, 636, 4)
def runda_dwa(k):
    e = k.f - 612; m, t, x, y = _pas_rundy(); M = T.na_kadr(T.odslon(m, t, (e + 1) / 3), x, y); P.barwa(k.ob, cv2.warpAffine(M, np.float32([[1, 0, 6], [0, 1, 14]]), (W, H)), TUSZ, 0.85, k.za()); P.barwa(k.ob, M, CZERW, 1, k.za())
    for i, (slowo, w) in enumerate((("ROUND", -78), ("2", 252))):
        u = e - 1 - 2 * i
        if u >= 0:
            wy = (128, 168)[i]; ob, li, dx, dy, sz = P.slowo(slowo, "anton", wy, "bialy", k.f // 3 % 3 + 7 * i, 0.14); g = ((sz / 2 - dx) / ob.shape[1], (-wy / 2 - dy) / ob.shape[0]); s = wali(u, 0.6)
            for q in (ob, li): wklej(k.ob, q, 350 + w / _DL, 356 - w * SKOS / _DL, s, s, KAT, trzymaj=g)


# ------------------------------------------------------------------ TECHNIKA: 赤, 青 i 合 pędzlem za kotkiem
def znak(k, z, x, y, em, barwa, t, kryje=1.0, ziarno=0, s=1.0, za=True):  # wielki znak maluje się od góry; t: ile już namalowane
    m = P.znak_pedzlem(z, em, 0.50, ziarno, "boku", 0.016); h, w = m.shape
    if t < 1:
        g = np.clip(t * 1.25 * h - np.arange(h, dtype=np.float32)[:, None] - 0.18 * np.arange(w, dtype=np.float32)[None] + 0.10 * h * P.szum(h, w, 60, 3), 0, 40) / 40; m = (m * g).astype(np.uint8)
    d = np.dstack([cv2.convertScaleAbs(m, alpha=c / 255) for c in barwa] + [m]); wklej(k.ob, d, x, y, s, s, 0, kryje, k.za() if za else None)


@pam
def _razem(z):  # 合: biel w fioletowej obwódce, bo za nim świeci już cała galaktyka
    m = P.zapas(P.znak_pedzlem("合", 760, 0.50, 3, "boku", 0.016), 40); return P.zloz([(P.obwodka(m, 30, z, 0.12), (92, 34, 214)), (P.obwodka(m, 13, z + 5, 0.12), TUSZ), (m, BIEL)])


@od_do(640, 666, 3)
def czerwony_znak(k):
    e = k.f - 640; znak(k, "赤", 760, 430, 760, (255, 58, 60), (e + 1) / 7, 1, 1, 1 + 0.0016 * e)


@od_do(670, 696, 3)
def niebieski_znak(k):
    e = k.f - 670; znak(k, "青", 320, 430, 760, (52, 140, 255), (e + 1) / 7, 1, 2, 1 + 0.0016 * e)


@od_do(696, 732, 3)
def razem_znak(k):  # oba znaki lecą na siebie i w 714 zlewają się w 合
    f = k.f
    if f < 714:
        t = gladko((f - 698) / 16) ** 2; znak(k, "青", 262 + 278 * t, 440, 470, (52, 140, 255), 1, 1, 2); znak(k, "赤", 818 - 278 * t, 440, 470, (255, 58, 60), 1, 1, 1)
    else:
        e = f - 714; za = k.za()
        if za is not None: za = za.copy(); za[650:] = k.za(True)[650:]  # niżej znak chowa się także za kulą i jej smugami, u góry zostaje przed nimi
        wklej(k.ob, _razem(f // 3 % 3), 540, 440, wali(e, 0.35) * (1 + 0.002 * e), za=za)


@od_do(732, 744, 4)
def pasy_ciszy(k):  # czarne pasy na czas ciszy
    h = round(236 * zwalnia((k.f - 731) / 3)); k.ob[:h] = TUSZ; k.ob[H - round(h * 1.55):] = TUSZ
