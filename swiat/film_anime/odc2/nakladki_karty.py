# -*- coding: utf-8 -*-
"""Odcinek 2, karty: karta strzału BUTTERFLY EFFECT z gry (1045–1092: wylatuje z notatnika, potem wisi pod tytułem) i zaproszenie na ANIMAL CUP (1152–1182: jedenastka na boisku, siedem portretów i cztery znaki zapytania).
Karta: karta_strzalu.png obok, wycięta z obrazu, który rysuje kod gry (napisy leżą wprost na banerze, bez tła pod spodem); portrety: robocze/film_anime2/portrety (robi je portrety.py). Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math, os
import cv2
import numpy as np
from PIL import Image
import nakladki_pismo as P
import nakladki_tusz as T
import odcinek as OD
from nakladki_pismo import BIEL, H, TUSZ, W, pam, wklej
from nakladki_os import od_do, wali, hop, gladko, zwalnia, drganie, klocki
from nakladki_wspolne import pieczec
PORT = os.path.join(OD.DOM, "portrety")


# ------------------------------------------------------------------ KARTA STRZAŁU
@pam
def karta_strzalu():  # gotowa karta z gry: karta_strzalu.png, 1402 × 469 → duszek z miękkim cieniem
    k = 50; d = cv2.copyMakeBorder(P.z_rgba(Image.open(os.path.join(OD.TU, "karta_strzalu.png")).convert("RGBA")), k, k, k, k, cv2.BORDER_CONSTANT); c = cv2.GaussianBlur(cv2.warpAffine(d[..., 3], np.float32([[1, 0, 6], [0, 1, 20]]), d.shape[1::-1]), (0, 0), 13)
    b = P.zloz([((c * 0.7).astype(np.uint8), (16, 24, 70))], 1).astype(np.uint16); return ((b * (255 - d[..., 3:].astype(np.uint16)) + 127) // 255 + d).astype(np.uint8)


KARTA = dict(ksiazka=(500, 1170, 0.10), duza=(506, 474, 0.70), mala=(500, 780, 0.627))  # środek i skala: z notatnika, sama na niebie, pod tytułem gry nad twarzami


@od_do(1045, 1092, 3)
def karta(k):
    e = k.f - 1045; u = k.f - 1056; mix = lambda a, b, t: [p + (q - p) * t for p, q in zip(KARTA[a], KARTA[b])]
    if u < 0: t = zwalnia((e + 1) / 5, 2.2); x, y, s = mix("ksiazka", "duza", t); o = max(0, e - 3); s *= 1 + 0.15 * math.exp(-0.5 * o) * math.cos(1.2 * o) * (e >= 3); kat = -40 * (1 - t) + 2.0 * math.cos(0.5 * o)
    else: t = zwalnia((u + 1) / 5, 2.6); x, y, s = mix("duza", "mala", t); kat = 2 * (1 - t) - 7 * math.exp(-0.42 * u) * math.sin(1.1 * u + 0.6) - 1.5 * t; y += 34 * math.exp(-0.45 * u) * math.sin(1.0 * u) + 5 * math.sin(0.21 * u); s *= 1 + 0.022 * math.exp(-0.5 * (k.f % 12)) * (u >= 12)  # tytuł gry spada w 1056 i spycha kartę niżej
    if e < 15: _promienie_karty(k, x, y, e)
    wklej(k.ob, karta_strzalu(), x, y, s, kat=kat)


def _promienie_karty(k, x, y, e):  # złote promienie zza karty
    m = T.skupienie(e // 2 * 5 + 3, x, y, 420 + 30 * e, 260 + 30 * e, 46, 0.075, 0.3, wiazki=40); k.linie(m, (255, 226, 120), 0.62 * min(1, (15 - e) / 6))


# ------------------------------------------------------------------ ANIMAL CUP
JED = (  # jedenastka na boisku: rząd od ataku, miejsce w rzędzie (0 = środek), kto; „?1” zapala się pierwszy
    (0, -1, "?1"), (0, 0, "pisklak"), (0, 1, "?2"), (1, -1, "mama"), (1, 0, "kotek"), (1, 1, "golab"), (2, -1.5, "?3"), (2, -0.5, "goryl"), (2, 0.5, "tata"), (2, 1.5, "?4"), (3, 0, "pajeczyca"))
TLA_P = dict(pisklak=((255, 176, 86), (240, 110, 60)), kotek=((120, 190, 255), (60, 120, 236)), goryl=((255, 170, 206), (232, 92, 156)), golab=((150, 226, 170), (62, 172, 126)), mama=((255, 214, 226), (246, 150, 184)), tata=((255, 226, 130), (238, 166, 44)), pajeczyca=((240, 160, 240), (164, 70, 190)))
IMIONA = dict(pisklak="PENGUIN", kotek="CAT", goryl="GORILLA", golab="COACH", mama="MOM", tata="DAD", pajeczyca="LADY 8")
KADRY = dict(pisklak=(10, 20, 540), kotek=(36, 96, 500), goryl=(0, 0, 560), golab=(6, 62, 500), mama=(0, 10, 540), tata=(0, 0, 560), pajeczyca=(0, 0, 560))  # która część portretu trafia do okienka: lewy górny róg i szerokość
OW, OH = 178, 186  # okienko
ZAPAL = {"?1": 1164, "?2": 1168, "?3": 1172, "?4": 1176}


def miejsce(rzad, i):
    return 504 + 204 * i, 482 + 194 * rzad


@pam
def _okno(kto, jasne=False):  # jedno okienko jak karta postaci: ramka, tło w kropki, portret, imię; puste: znak zapytania
    S = 2; w, h, p = OW * S, OH * S, 16 * S; A = np.zeros((h + 2 * p, w + 2 * p), np.uint8); r = 16 * S
    cv2.rectangle(A, (p + r, p), (p + w - r, p + h), 255, -1); cv2.rectangle(A, (p, p + r), (p + w, p + h - r), 255, -1)
    for a, b in ((r, r), (w - r, r), (r, h - r), (w - r, h - r)): cv2.circle(A, (p + a, p + b), r, 255, -1, cv2.LINE_AA)
    ob = P.obwodka(A, 6 * S); bi = A; wn = cv2.erode(A, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15 * S // 2 * 2 + 1,) * 2)); y, x = np.mgrid[0:A.shape[0], 0:A.shape[1]].astype(np.float32); t = np.clip((y - p) / h, 0, 1)[..., None]; pus = kto[0] == "?"
    g, d = TLA_P.get(kto, ((255, 246, 176), (255, 190, 50)) if jasne else ((74, 82, 128), (44, 48, 90))); lico = np.float32(g) * (1 - t) + np.float32(d) * t
    kr = np.clip((np.clip(t[..., 0] * 1.1, 0, 1) - P._kropy(*A.shape, 9.0 * S)) * 5 + 0.5, 0, 1)[..., None] * (0.0 if pus and not jasne else 0.16); lico = lico * (1 - kr) + 255 * kr
    w_ = [(cv2.warpAffine(ob, np.float32([[1, 0, 5 * S], [0, 1, 8 * S]]), A.shape[::-1]), (30, 60, 60)), (ob, TUSZ), (bi, (255, 196, 60) if not pus or jasne else (120, 128, 170)), (wn, lico)]
    if pus:
        q = klocki("?", "zloty" if jasne else ((110, 118, 168), (92, 100, 150), (70, 76, 124), (50, 56, 100), (30, 32, 66)), 8, False); n = np.zeros((*A.shape, 4), np.uint8); a, b = p + (w - q.shape[1]) // 2, p + (h - q.shape[0]) // 2; n[b:b + q.shape[0], a:a + q.shape[1]] = q
    else:
        f = os.path.join(PORT, kto + ".png"); n = np.zeros((*A.shape, 4), np.uint8); a, b, c = KADRY[kto]; hh = int(h * 0.80); im = Image.open(f).crop((a, b, a + c, b + round(c * hh / w))).resize((w, hh), Image.LANCZOS); q = Image.new("RGBA", A.shape[::-1]); q.paste(im, (p, p + int(h * 0.02))); n = P.z_rgba(q); n = cv2.multiply(n, cv2.merge([wn] * 4), scale=1 / 255)
    d_ = P.zloz(w_, 1).astype(np.uint16); d_ = (d_ * (255 - n[..., 3:].astype(np.uint16)) + 127) // 255 + n
    if not pus:  # pasek z imieniem
        m = np.zeros_like(A); cv2.rectangle(m, (p, int(p + h * 0.79)), (p + w, p + h), 255, -1); m = cv2.min(m, wn); b_ = P.zloz([(m, TUSZ)], 1).astype(np.uint16); d_ = (d_ * (255 - b_[..., 3:]) + 127) // 255 + b_
        em = round(27 * S / P._duza("anton")); li, sz = P.uloz(IMIONA[kto], "anton", em, 0.05); m = np.zeros_like(A)
        for z, X in li:
            q, a, b, _ = P.glif("anton", z, em)
            if q is not None: P._dodaj(m, q, p + (w - sz) / 2 + X + a, p + h * 0.79 + 27 * S + 5 * S + b)
        b_ = P.zloz([(m, BIEL)], 1).astype(np.uint16); d_ = (d_ * (255 - b_[..., 3:]) + 127) // 255 + b_
    return cv2.resize(np.clip(d_, 0, 255).astype(np.uint8), None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


@pam
def _zaproszenie():  # papier ze złotym brzegiem, na nim boisko namalowane tuszem i farbą
    w, h = 1000, 1130; k = 40; A = T.papier()[300:300 + h, 40:40 + w].astype(np.float32).copy(); y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    b = np.minimum.reduce([x, w - x, y, h - y]); zl = lambda od, do: np.clip(np.minimum(b - od, do - b) + 0.5, 0, 1)[..., None]
    for od, do, c in ((0, 14, (222, 150, 34)), (3, 9, (255, 222, 110)), (20, 23, (222, 150, 34))): m = zl(od, do); A = A * (1 - m) + np.float32(c) * m
    # boisko
    g, d, lw, pr = 178, h - 36, 40, w - 40; m = np.zeros((h, w), np.uint8); cv2.rectangle(m, (lw, g), (pr, d), 255, -1); m = P.postrzep(m, 5, 70, 1.6, 4); q = (np.floor((y - g) / 100) % 2)[..., None]; far = np.float32((84, 190, 128)) * (1 - q) + np.float32((66, 172, 114)) * q; far *= (1 + 0.05 * P.szum(h, w, 40, 6))[..., None]; a = (m / 255.0)[..., None].astype(np.float32); A = A * (1 - a) + far * a
    li = np.zeros((h, w), np.uint8); X = w // 2; cv2.rectangle(li, (lw + 18, g + 18), (pr - 18, d - 18), 255, 6, cv2.LINE_AA); cv2.line(li, (lw + 18, (g + d) // 2), (pr - 18, (g + d) // 2), 255, 6, cv2.LINE_AA); cv2.circle(li, (X, (g + d) // 2), 118, 255, 6, cv2.LINE_AA)
    for a_, b_ in ((g + 18, g + 118), (d - 118, d - 18)): cv2.rectangle(li, (X - 230, a_), (X + 230, b_), 255, 6, cv2.LINE_AA)
    li = P.postrzep(li, 2.5, 60, 1.2, 9); a = (li / 255.0 * 0.78)[..., None].astype(np.float32); A = A * (1 - a) + 255 * a
    ma = np.zeros((h + 2 * k, w + 2 * k), np.uint8); ma[k:-k, k:-k] = 255; ma = P.postrzep(ma, 2.0, 90, 0.8, 5); ob = np.zeros((*ma.shape, 3), np.float32); ob[k:-k, k:-k] = A
    ob[:k + 3] = ob[k + 3]; ob[-k - 3:] = ob[-k - 4]; ob[:, :k + 3] = ob[:, k + 3:k + 4]; ob[:, -k - 3:] = ob[:, -k - 4:-k - 3]
    return P.zloz([(cv2.GaussianBlur(cv2.warpAffine(ma, np.float32([[1, 0, 8], [0, 1, 18]]), ma.shape[::-1]), (0, 0), 10), (60, 34, 60)), (ma, ob)])


@pam
def _tlo_turnieju():  # ciepłe niebo z promieniami, żeby papier świecił
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); t = (y / H)[..., None]; A = np.float32((255, 202, 104)) * (1 - t) + np.float32((240, 120, 96)) * t; a, r = np.arctan2(y - 760, x - 500), np.hypot(x - 500, y - 760); m = np.clip(np.sin(11 * a) * r * 0.10 + 0.5, 0, 1)[..., None] * 0.30
    A = A * (1 - m) + np.float32((255, 240, 180)) * m; A = np.clip(A, 0, 255).astype(np.uint8); c = np.clip((r - 620) / 900, 0, 1) * 200; P.barwa(A, T.kropki(c.astype(np.uint8), 22, 27), (200, 70, 80), 0.6); return A


@pam
def _walek(r):  # zwinięty brzeg plakatu
    w, m = 1024, 8; h = 2 * r; a = np.zeros((h + 2 * m, w + 2 * m), np.uint8); cv2.rectangle(a, (m, m), (m + w - 1, m + h - 1), 255, -1); y = (np.arange(h + 2 * m, dtype=np.float32)[:, None, None] - m - r) / r
    c = np.float32((255, 236, 196)) * (0.62 + 0.38 * np.sqrt(np.clip(1 - (y + 0.35) ** 2 / 1.9, 0, 1))); ob = np.repeat(c, w + 2 * m, 1); x = np.arange(w + 2 * m)[None, :, None]; ob = np.where((x < m + 16) | (x >= m + w - 16), ob * np.float32((0.92, 0.66, 0.22)), ob)
    return P.zloz([(P.obwodka(a, 6), TUSZ), (a, ob)], 1)


def _rozwin(ob, t, x, y, s, kat):  # plakat rozwija się od środka w górę i w dół
    d = _zaproszenie(); c = d.shape[0] // 2; p = int(round(565 * t))
    if t > 0.995: wklej(ob, d, x, y, s, kat=kat); return
    wklej(ob, d[c - p:c + p], x, y, s, kat=kat); r = int(round(10 + 40 * math.sqrt(1 - t)))
    for z in (-1, 1): wklej(ob, _walek(r), x, y + z * p * s, s, kat=kat)


@od_do(1152, 1182, 0)
def turniej(k):  # w 1152 i 1153 pod spodem stoi jeszcze klatka 1151 (nakladki.ZATRZYMANE): złote światło rozlewa się od koperty na cały kadr
    e = k.f - 1152; ob = cv2.warpAffine(_tlo_turnieju(), cv2.getRotationMatrix2D((500, 760), 0.25 * e, 1.12), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE); dx, dy = drganie(e, 20, 3); t = zwalnia((e + 1) / 5, 2.4)
    if e == 0: r = np.hypot(np.arange(W)[None] - 508.0, np.arange(H)[:, None] - 790.0)[..., None].astype(np.float32); m = 0.94 * np.exp(-(r / 520) ** 2); ob = np.clip(k.ob * (1 - m) + np.float32((255, 214, 104)) * m, 0, 255).astype(np.uint8); P.barwa(ob, T.skupienie(3, 508, 790, 330, 200, 40, 0.10, 0.3, wiazki=30), (255, 244, 190), 0.8)
    if e == 1: m = np.zeros((H, W), np.uint8); cv2.circle(m, (508, 790), 1010, 255, -1); m = cv2.GaussianBlur(P.postrzep(m, 16, 60, 2.0, 6), (0, 0), 3)[..., None].astype(np.float32) / 255; ob = np.clip(k.ob * (1 - m) + ob * m, 0, 255).astype(np.uint8)
    _rozwin(ob, t, 504 + dx, 790 - 64 * t + dy, 0.95 * (1 + 0.05 * math.exp(-0.6 * e) * math.cos(1.1 * e)), -3.0 * math.exp(-0.5 * e))
    if e >= 2: wklej(ob, klocki("ANIMAL CUP", "zloty", 6), 504 + dx, 290 + dy, 0.98 * min(1.1, wali(e - 2, 0.30)))
    if e >= 6: wklej(ob, klocki("7/11", "bialy", 4, False), 818 + dx, 1100 + dy, 0.9 * hop(e - 6, 0.6)); wklej(ob, pieczec(92), 192 + dx, 1092 + dy, wali(e - 7, 0.6), kat=-8)
    for nr, (rz, i, kto) in enumerate(JED):  # blask pod okienkami, żeby nie szedł po twarzach
        v = k.f - ZAPAL.get(kto, 9999)
        if 0 <= v < 9:
            x, y = miejsce(rz, i); m = np.zeros((H, W), np.uint8); a, b, c, d = max(0, int(x - 230)), max(0, int(y - 230)), min(W, int(x + 230)), min(H, int(y + 230)); m[b:d, a:c] = T.skupienie(k.f // 2 + nr, x - a, y - b, 96 + 8 * v, 100 + 8 * v, 26, 0.12, 0.3, h=d - b, w=c - a, wiazki=24); P.barwa(ob, m, (255, 240, 150), 1.0 - 0.1 * v)
    for nr, (rz, i, kto) in enumerate(JED):
        x, y = miejsce(rz, i); od = 1.0 + 0.45 * nr; u = e - od
        if u < 0: continue
        zap = ZAPAL.get(kto, 9999); v = k.f - zap; ja = v >= 0; s = hop(u, 0.7) * (wali(v, 0.38) if ja else 1); s *= 1 + (0.035 * math.sin(0.9 * (k.f - zap)) if ja and v > 6 else 0)
        wklej(ob, _okno(kto, ja), x + dx, y + dy, s, kat=(3 if nr % 2 else -3) * (1 - gladko(u / 5)) + (4 * math.sin(1.3 * v) * math.exp(-0.25 * v) if ja else 0))
    k.ob = ob
