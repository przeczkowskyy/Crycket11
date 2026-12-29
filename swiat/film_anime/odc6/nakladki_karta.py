# -*- coding: utf-8 -*-
"""Odcinek 6, kaluze6: karta zawodnika przy słowach komentatora. SEVEN, GOALS i PASSES na bębenkach jak w starym liczniku.
Licznik goli rozpędza się, jakby miał pokazać coś wielkiego, i w słowie „ZERO!” staje na zerze. Licznik podań od słowa „PASSES:” pędzi coraz szybciej, przekręca się, trzęsie, a w słowie „ALL” cyfry z niego wyskakują i przybija go wielkie ALL.
Klatki słów z R.kwestie(), więc po nagraniu głosu wszystko trafi samo. Portret: twarze/siodemka.png (twarze.py). Miejsce: x 60–500, y 210–800; komentator stoi z prawej. Bez czerwieni, bo to przeszłość."""
import math, os
import cv2
import numpy as np
from PIL import Image
import litery
import nakladki_pismo as P
import nakladki_rozmowa as R
import scenariusz as SC
from nakladki_pismo import TUSZ, pam, wklej
from nakladki_os import CIECIA, hop, los, od_do, sprez, wali, zwalnia
from nakladki_przeszlosc import szarosc, szary
TU = os.path.dirname(os.path.abspath(__file__)); G = {g["id"]: g for g in SC.GLOSY}
SZER, WYS, X, Y, KAT = 400, 548, 280, 506, 3.5  # karta w pikselach, jej środek w kadrze i przechył
LOD = ((244, 252, 255), (150, 208, 246), (92, 152, 214), (38, 66, 136), (18, 16, 44)); ZGAS = ((74, 88, 138), (54, 66, 112), (44, 54, 96), (30, 36, 74), (18, 16, 44)); ZLOTE = ((255, 244, 176), (255, 200, 64), (232, 152, 32), (146, 82, 22), (30, 18, 44))
GRANAT, KREM = (28, 34, 78), (250, 242, 220)
KOM_W, KOM_H = 56, 76  # komórka bębenka
OKNA = {"gole": (188, 382), "podania": (188, 462)}  # lewy górny róg trzech bębenków na karcie


def _moment(id, slowo):  # klatka, w której pada słowo
    w = next(w for w in R.kwestie() if w["id"] == id); return next(q["f"] for p in w["plansze"] for r in p["wiersze"] for q in r if slowo in q["t"])


@pam
def kiedy(): g = G["g078"]; return dict(od=max(c for c in CIECIA if c <= g["od"] + 3), do=min(c for c in CIECIA if c > g["do"] - 4), zero=_moment("g078", "ZERO"), licz=_moment("g078", "PASSES"), wszystkie=_moment("g078", "ALL"))


# ------------------------------------------------------------------ karta
def _schodki(h, w, k, ile=2):  # prostokąt z rogami w schodkach po k pikseli
    m = np.full((h, w), 255, np.uint8)
    for i in range(ile):
        a, b = (ile - i) * k, i * k
        for y in (slice(b, b + k), slice(h - b - k, h - b)): m[y, :a] = 0; m[y, w - a:] = 0
    return m


def _wstaw(c, q, x, y):  # obraz RGBA (nie przemnożony) na tablicę RGB; (x, y): lewy górny róg
    h, w = q.shape[:2]; a, b, e, f = max(0, x), max(0, y), min(c.shape[1], x + w), min(c.shape[0], y + h)
    if e <= a or f <= b: return
    q = q[b - y:f - y, a - x:e - x]; k = q[..., 3:].astype(np.float32) / 255; c[b:f, a:e] = c[b:f, a:e] * (1 - k) + q[..., :3] * k


def _napis(tekst, barwy, px, g=2): return np.array(litery.slowo(tekst, barwy, px, True, g))


@pam
def _bloto(r, z):  # kleks: maska
    n = int(r * 3.4); A = np.zeros((n, n), np.uint8); g = np.random.default_rng(z); kat = np.linspace(0, math.tau, 120, endpoint=False); pr = r * (0.80 + 0.10 * np.sin(3 * kat + 1) + 0.08 * np.sin(5 * kat + 2) + 0.05 * np.sin(9 * kat)); cv2.fillPoly(A, [np.int32(np.stack([n / 2 + pr * np.cos(kat), n / 2 + pr * np.sin(kat)], 1))], 255, cv2.LINE_AA)
    for i in range(9): a, d, q = math.tau * (i + g.uniform(-0.3, 0.3)) / 9, r * g.uniform(1.05, 1.5), r * g.uniform(0.07, 0.17); cv2.circle(A, (int(n / 2 + d * math.cos(a)), int(n / 2 + d * math.sin(a))), int(q) + 2, 255, -1, cv2.LINE_AA)  # krople dookoła
    return A


ZAPAS = 60  # wokół karty: wystające uszy, cień, kleks


@pam
def _karta():  # wszystko, co się nie rusza → (barwy, krycie) z zapasem na brzegach
    h, w = WYS + 2 * ZAPAS, SZER + 2 * ZAPAS; c = np.zeros((h, w, 3), np.float32) + np.float32(TUSZ); m = np.zeros((h, w), np.uint8); z = ZAPAS; m[z:z + WYS, z:z + SZER] = _schodki(WYS, SZER, 10)
    c[z:z + WYS, z:z + SZER] = KREM; yy, xx = np.mgrid[0:h, 0:w]; c += (5 * P.szum(h, w, 90, 4) * (m > 0))[..., None]; ramka = z + 16; ow, oh = SZER - 32, 298
    ok = np.zeros((h, w), np.uint8); ok[ramka:ramka + oh, ramka:ramka + ow] = _schodki(oh, ow, 8, 1); pas = ((xx + (yy // 8) * 8) // 44) % 2 == 0; tlo = np.where(pas[..., None], np.float32((104, 160, 222)), np.float32((124, 180, 236)))
    r = np.hypot(xx // 8 * 8 - (z + 200), yy // 8 * 8 - (z + 178)); tlo = np.where((r < 148)[..., None], np.float32((206, 232, 252)), tlo); tlo = np.where((r < 116)[..., None], np.float32((234, 246, 255)), tlo); obr = cv2.dilate(ok, np.ones((13, 13), np.uint8)); c[obr > 0] = GRANAT; c[ok > 0] = tlo[ok > 0]
    im = Image.open(os.path.join(TU, "twarze", "siodemka.png")).convert("RGBA"); s = 430; im = np.array(im.resize((s, s), Image.LANCZOS)).astype(np.float32); x0, y0 = z + SZER // 2 - s // 2 - 2, z - 44; dol = ramka + oh; q = im[:dol - y0].copy()  # uszy wystają ponad ramkę, dół ucina okno
    maska = np.zeros((h, w), np.uint8); a = q[..., 3].astype(np.uint8); xs = slice(x0, x0 + s); maska[y0:dol, xs] = a; bok = np.zeros((h, w), np.uint8); bok[:ramka, :] = 255; bok[ramka:dol, ramka:ramka + ow] = 255; maska = cv2.min(maska, bok); ob = cv2.min(P.obwodka(maska, 5), bok)
    c = np.where((ob > 90)[..., None], np.float32(TUSZ), c); k = maska[..., None].astype(np.float32) / 255; pel = np.zeros((h, w, 3), np.float32); pel[y0:dol, xs] = q[..., :3]; c = c * (1 - k) + pel * k; m = cv2.max(m, ob)
    y1 = ramka + 254; b = np.zeros((h, w), np.uint8); b[y1:y1 + 92, z - 12:z + SZER + 12] = _schodki(92, SZER + 24, 8, 1); o = cv2.dilate(b, np.ones((9, 9), np.uint8)); c[o > 0] = TUSZ; c[b > 0] = GRANAT; g = (b > 0) & ((yy < y1 + 8) | (yy >= y1 + 84)); c[g] = (112, 176, 238); m = cv2.max(m, o)  # płyta z imieniem, szersza niż karta
    n = _napis("SEVEN", LOD, 5); _wstaw(c, n, z + SZER // 2 - n.shape[1] // 2, y1 + 46 - n.shape[0] // 2)
    for tekst, k2 in (("GOALS", "gole"), ("PASSES", "podania")):
        _, _y = OKNA[k2]; maska2, _, dx, dy, sz = P.slowo(tekst, "anton", 46, "bialy", 3, 0.0, 0.05); lico = P.slowo(tekst, "anton", 46, "bialy", 3, 0.0, 0.05)[1][..., 3:]; q2 = np.dstack([np.zeros((*lico.shape[:2], 3), np.uint8) + np.uint8(GRANAT), lico]); _wstaw(c, q2, round(z + 24 + dx), round(z + _y + KOM_H / 2 + 23 + dy))
    bl = _bloto(34, 5); o = P.obwodka(bl, 4); a, b2 = z - 52, z + WYS - 52; hh, ww = bl.shape
    for q3, bar in ((o, TUSZ), (bl, (112, 82, 60))): A = np.zeros((h, w), np.uint8); yb, xb = slice(max(0, b2), min(h, b2 + hh)), slice(max(0, a), min(w, a + ww)); A[yb, xb] = q3[yb.start - b2:yb.stop - b2, xb.start - a:xb.stop - a]; k3 = A[..., None].astype(np.float32) / 255; c = c * (1 - k3) + np.float32(bar) * k3; m = cv2.max(m, A)
    return c.clip(0, 255), m


@pam
def _bebenek(jasny):  # taśma cyfr 0–9, każda w swojej komórce → RGB
    t = np.zeros((10 * KOM_H, KOM_W, 3), np.float32) + np.float32((16, 18, 46))
    for i in range(10): q = _napis(str(i), LOD if jasny else ZGAS, 4); _wstaw(t, q, KOM_W // 2 - q.shape[1] // 2, i * KOM_H + KOM_H // 2 - q.shape[0] // 2)
    return t


def _licznik(c, x, y, v0, v1, puste=False):  # trzy bębenki; v0, v1: wartość na początku i na końcu klatki (rozmycie ruchu)
    h = KOM_H; cv2.rectangle(c, (x - 7, y - 7), (x + 3 * KOM_W + 6, y + h + 6), TUSZ, -1); wart = int(v1 + 1e-6)
    for i, dz in enumerate((100, 10, 1)):
        t = _bebenek(wart >= dz or dz == 1); poz = lambda v: (v / dz // 1) + max(0.0, (v / dz % 1) * dz - (dz - 1)) if dz > 1 else v
        a, b = poz(v0), poz(v1); n = 1 if abs(b - a) < 0.05 else 7; s = np.zeros((h, KOM_W, 3), np.float32)
        if not puste:
            for j in range(n): o = int(round((a + (b - a) * (j + 0.5) / n) * h)) if n > 1 else int(round(b * h)); s += t[(np.arange(h) + o) % (10 * h)] / n
        else: s += np.float32((16, 18, 46))
        u = np.abs(np.arange(h) - h / 2) / (h / 2); s *= (1 - 0.55 * np.clip(u - 0.45, 0, 1) ** 1.5 * 2)[:, None, None]; c[y:y + h, x + i * KOM_W:x + (i + 1) * KOM_W] = s.clip(0, 255)
        if i: c[y:y + h, x + i * KOM_W - 1:x + i * KOM_W + 1] = TUSZ


def _podania(q, n):  # ile podań naliczył po q klatkach, gdy ma ich n: najpierw po jednym, potem bez opamiętania
    return 1400 * max(0.0, min(1.25, q / max(1, n))) ** 3.2 if q > 0 else 0.0


# ------------------------------------------------------------------ klatka
_K = kiedy


def _rysuj(k):
    K = _K(); e = k.f - K["od"]
    if not K["od"] <= k.f < K["do"]: return
    c0, m = _karta(); c = c0.copy(); z = ZAPAS; ze, li, ws = K["zero"], K["licz"], K["wszystkie"]
    x, y = z + OKNA["gole"][0], z + OKNA["gole"][1]; d = k.f - ze
    if d < 0: v = 37 * e + 211; _licznik(c, x, y, v - 26, v)  # kręci się i kręci, a wynik…
    else: b = 0.42 * math.exp(-0.45 * d) * abs(math.cos(1.1 * d)); _licznik(c, x, y, b, b)  # …zero
    x, y = z + OKNA["podania"][0], z + OKNA["podania"][1]; d, n = k.f - li, max(6, ws - li); drzy = max(0.0, min(1.0, (d - 0.45 * n) / (0.5 * n))) if k.f < ws else 0.0; r = los(k.f, 78)
    if k.f < ws: _licznik(c, x + round(7 * drzy * r.normal()), y + round(5 * drzy * r.normal()), _podania(d - 1, n), _podania(d, n))
    else: _licznik(c, x, y, 0, 0, True)
    if 3 <= e < 17:  # błysk po folii, raz, przy wejściu
        hh, ww = m.shape; yy, xx = np.mgrid[0:hh, 0:ww]; u = (xx + 0.5 * yy) - (e - 3) / 14 * (ww + 0.5 * hh); c += (46 * np.exp(-(u / 34) ** 2))[..., None]
    A = np.dstack([c.clip(0, 255).astype(np.uint8), m]); A[..., :3] = (A[..., :3].astype(np.uint16) * A[..., 3:] + 127) // 255; il = szarosc(k.f)
    if il: A = szary(A, il)
    u = 1 - zwalnia((e + 1) / 8); wst = 0.05 * math.exp(-0.4 * (k.f - ze)) if k.f >= ze else 0.0; hu = 0.09 * math.exp(-0.42 * (k.f - ws)) * math.cos(1.2 * (k.f - ws)) if k.f >= ws else 0.0; kat = KAT + 9 * u - 5 * math.exp(-0.28 * e) * math.sin(0.6 * e) * (e > 4) - 4 * math.exp(-0.2 * max(0, k.f - ze)) * math.sin(0.5 * max(0, k.f - ze)) * (k.f >= ze)
    px, py = X - 560 * u + 3 * drzy * r.normal(), Y + 40 * u + 2 * drzy * r.normal(); s = 1 - wst + hu; cien = _cien(); wklej(k.ob, cien, px + 12, py + 16, s, kat=kat); wklej(k.ob, A, px, py, s, kat=kat)
    if k.f < ws: return
    d = k.f - ws; C, S = math.cos(math.radians(kat)), math.sin(math.radians(kat)); na = lambda a, b: (px + s * (C * a + S * b), py + s * (-S * a + C * b)); bx, by = OKNA["podania"][0] + 1.5 * KOM_W - SZER / 2, OKNA["podania"][1] + KOM_H / 2 - WYS / 2
    for i in range(3):  # trzy cyfry wyskakują z bębenków
        r = los(i, 5); q = _luzna(int(r.integers(1, 10))); vx, vy = (-13 + 15 * i) + 3 * r.normal(), -23 - 5 * r.random(); X0, Y0 = na(bx + (i - 1) * KOM_W, by); xx, yy = X0 + vx * d, Y0 + vy * d + 0.5 * 4.6 * d * d
        if yy < 1110: wklej(k.ob, q, xx, yy, 1.0, kat=(17 if i != 1 else -21) * d)
    X0, Y0 = na(bx - 4, by + 26); wklej(k.ob, _wszystkie(), X0, Y0, wali(d, 0.75) * sprez(max(0, d - 3), 0.03, 0.10, 0.5), kat=6)


@pam
def _cien(): _, m = _karta(); q = cv2.GaussianBlur(m, (0, 0), 5); return P.zloz([(cv2.convertScaleAbs(q, alpha=0.42), TUSZ)])


@pam
def _luzna(n): return P.z_rgba(litery.slowo(str(n), LOD, 4, True, 2))


@pam
def _wszystkie():  # ALL z klocków, na granatowym rozprysku pędzla
    q = P.z_rgba(litery.slowo("ALL", ZLOTE, 7, True, 2)); h, w = q.shape[:2]; k = 34; A = np.zeros((h + 2 * k, w + 2 * k), np.uint8); g = np.random.default_rng(3); cx, cy = A.shape[1] / 2, A.shape[0] / 2; p = []
    for i in range(26): a = math.tau * i / 26; r = (1.0 if i % 2 else 0.80) + 0.07 * g.normal(); p.append((cx + r * (w / 2 + k * 0.95) * math.cos(a), cy + r * (h / 2 + k * 0.55) * math.sin(a)))
    cv2.fillPoly(A, [np.int32(p)], 255, cv2.LINE_AA); d = P.zloz([(A, (112, 176, 238)), (cv2.erode(A, np.ones((13, 13), np.uint8)), GRANAT)]); wklej_na(d, q, k, k); return d


def wklej_na(d, q, x, y):  # duszek q na duszku d (oba przemnożone)
    h, w = q.shape[:2]; r = d[y:y + h, x:x + w].astype(np.uint16); r = (r * (255 - q[..., 3:].astype(np.uint16)) + 127) // 255 + q; d[y:y + h, x:x + w] = r.clip(0, 255).astype(np.uint8)


od_do(SC.SCENY["kaluze6"]["od"], SC.SCENY["kaluze6"]["do"], 4)(_rysuj)  # dokładne klatki zna dopiero kiedy(), bo słowa układa nakladki_rozmowa przy pierwszej klatce
