# -*- coding: utf-8 -*-
"""Liczby i napisy z gry na filmie anime: KICK POWER 2, paski ATTACK i DEFENSE, licznik treningu z planszami DAY n i HUSS!, TAP TAP TAP, +2, 999 → 1001, GOOOAL!!!, tytuł gry. Litery z klocków pochodzą z gry (film_promo/litery.py). Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
from PIL import Image
import litery
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import CZERW, PAPIER, TUSZ, ZLOTO, pam, wklej
from nakladki_os import od_do, los, wali, hop, sprez, gladko, zwalnia, klocki, obrazek, drganie
from nakladki_dzwieki import fala

ZL3, NI3, SZ3 = ((255, 236, 120), (255, 208, 48), (236, 160, 24)), ((170, 226, 255), (84, 176, 255), (40, 110, 230)), ((170, 170, 190), (130, 130, 156), (96, 96, 124))
wej5 = lambda e: 1 - (1 - min(1.0, (e + 1) / 5)) ** 3


# ------------------------------------------------------------------ paski jak w bijatyce, z ramką z gry
@pam
def pasek_ramka(szer, h):
    ram, kon = litery.wycinek("pasek"), litery.wycinek("pasekk"); k = h / 40
    r = Image.new("RGBA", (szer, h)); a = ram.resize((round(688 * k), h), Image.LANCZOS); b = kon.resize((max(1, round(16 * k)), h), Image.LANCZOS); x = 0
    while x < szer - b.width:
        r.paste(a.crop((0 if not x else round(20 * k), 0, a.width - round(20 * k), h)), (x, 0)); x += a.width - round(40 * k)
    r.paste(b, (szer - b.width, 0)); return r


@pam
def pasek(szer, h, ile, barwy, lustro=False, pekniety=False):  # ile: część paska (co pół procent); lustro: rośnie od prawej
    a = np.array(pasek_ramka(szer, h)); z = max(1, round(h * 0.175)); L = round((szer - 2 * z) * ile)
    if L > 0:
        for j in range(3):
            y0, y1 = round(z + (h - 2 * z) * (0, 0.30, 0.72)[j]), round(z + (h - 2 * z) * (0.30, 0.72, 1)[j]); s = slice(szer - z - L, szer - z) if lustro else slice(z, z + L); a[y0:y1, s] = (*barwy[j], 255)
    if pekniety:
        x = z + L; cv2.polylines(a, [np.int32([(x - 4, 0), (x + 5, h * 0.3), (x - 6, h * 0.55), (x + 4, h)])], False, (22, 17, 52, 255), 4, cv2.LINE_AA)
    return P.z_rgba(Image.fromarray(a))


def walka(k, att, dfn, y, wy=0.0, skok=1.0, zl=False, skok_d=1.0, obr=(0, 0)):  # y: góra całości; wy: 0 na miejscu, 1 schowane nad kadrem
    y = y - 420 * wy + obr[1]; dx = obr[0]; pod = y + 78
    lic = klocki("%d" % att, "zloty", 5, False); wklej(k.ob, lic, 56 + dx, y + 55, skok, skok, -5 if zl else 0, trzymaj=(0, 0.5)); wklej(k.ob, klocki("ATTACK", "bialy", 2, False), 72 + lic.shape[1] + dx, pod, 0.80, trzymaj=(0, 0.5))
    ld = klocki("%d" % dfn, "blekit", 5, False); wklej(k.ob, ld, 944 + dx, y + 55, skok_d, trzymaj=(1, 0.5)); wklej(k.ob, klocki("DEFENSE", "bialy", 2, False), 934 - ld.shape[1] + dx, pod, 0.80, trzymaj=(1, 0.5))
    wklej(k.ob, pasek(430, 50, round(att / 1000 * 200) / 200, SZ3 if zl else ZL3, False, zl), 58 + dx, y + 134, trzymaj=(0, 0.5)); wklej(k.ob, pasek(430, 50, 1.0, NI3, True), 942 + dx, y + 134, trzymaj=(1, 0.5))
    wklej(k.ob, klocki("VS", "ogien", 3, False), 500 + dx, y + 132, 1.1, kat=5)


@od_do(348, 392, 4)
def paski_pudlo(k):
    f = k.f; e = f - 348; wy = 1 - wej5(e) if e < 5 else gladko((f - 387) / 5); u = f - 378
    if 366 <= f < 369:  # klatki uderzenia: sam rysunek
        return
    dx, dy = drganie(u, 22, 3)
    walka(k, 100, 1000, 180, wy, wali(e - 3, 0.35) if e >= 3 else 1, u >= 0, 1 + 0.22 * math.exp(-0.6 * u) if u >= 0 else 1, (dx, dy))


# ------------------------------------------------------------------ KICK POWER 2: żałośnie małe
@od_do(178, 204, 4)
def moc_2(k):
    e = k.f - 178; s = hop(e, 0.7); x, y = 366, 1246 - 5 * min(e, 4)
    wklej(k.ob, klocki("KICK POWER", "bialy", 2, False), x - 24, y, s, za=None)
    opad = -16 * gladko((e - 8) / 4) * (1 + 0.15 * math.sin(e * 0.9))  # dwójka smętnie opada
    wklej(k.ob, klocki("2", "zloty", 2, False), x + 132, y + 2 + 5 * gladko((e - 8) / 4), s, kat=opad)
    if 4 <= e < 18:  # jedna jedyna iskierka i od razu gaśnie
        t = (e - 4) / 14; a = 1 - t; b = 9 * a + 2; c = (int(x + 152 + 40 * t), int(y - 26 - 46 * t + 120 * t * t)); cv2.rectangle(k.ob, (int(c[0] - b - 3), int(c[1] - b - 3)), (int(c[0] + b + 3), int(c[1] + b + 3)), TUSZ, -1); cv2.rectangle(k.ob, (int(c[0] - b), int(c[1] - b)), (int(c[0] + b), int(c[1] + b)), ZLOTO, -1)


# ------------------------------------------------------------------ trening
def licznik(f):  # KICK POWER w treningu
    a = SC.LICZNIK
    if f <= a[0][0]:
        return a[0][1]
    for (x, u), (y, v) in zip(a, a[1:]):
        if f < y:
            return round(u + (v - u) * (f - x) / (y - x))
    return a[-1][1]


DNI = [(420, "DAY 1", "1日目"), (468, "DAY 12", "12日目"), (492, "DAY 47", "47日目"), (516, "DAY 99", "99日目")]
KOPY = (426, 438, 450, 462, 474, 486, 498, 510, 528)  # klatki kopnięć, te same co w dzwiek.py


@pam
def ramka_dnia(t, jp, z):  # ramka narratora z mangi: papier, gruba nierówna kreska, cień z rastra → duszek
    S = 2; em = round(112 * S / P._duza("anton")); lit, sz = P.uloz(t, "anton", em, 0.03); w, h = int(sz + 74 * S), 190 * S; p = 26 * S; A = np.zeros((h + 2 * p, w + 2 * p), np.uint8)
    pr = A.copy(); cv2.fillPoly(pr, [np.int32([(p + 8, p), (p + w - 4, p - 6), (p + w, p + h), (p, p + h + 5)])], 255); pr = P.postrzep(pr, 3.0 * S, 60 * S, 0.8 * S, z); ob = P.obwodka(pr, 6 * S, z, 0.35)
    li = np.zeros_like(A)
    for q, x in lit:
        m, a, b, _ = P.glif("anton", q, em)
        if m is not None: P._dodaj(li, m, p + 37 * S + x + a, p + 126 * S + b)
    li = P.postrzep(li, 1.2 * S, 40 * S, 0.8 * S, z + 5)
    j = P.czcionka("mincho", 38 * S); im = Image.new("L", (A.shape[1], A.shape[0])); from PIL import ImageDraw; ImageDraw.Draw(im).text((p + 40 * S, p + 130 * S), jp, font=j, fill=255, stroke_width=S // 2)
    cien = cv2.warpAffine(ob, np.float32([[1, 0, 13 * S], [0, 1, 13 * S]]), (A.shape[1], A.shape[0])); cien = cv2.bitwise_and(cien, T.kropki(np.full_like(A, 180), 9 * S, 27))
    return P.zloz([(cien, TUSZ), (ob, TUSZ), (pr, PAPIER), (li, TUSZ), (np.asarray(im), CZERW)], S)


@od_do(420, 564, 4)
def trening(k):
    f = k.f; v = licznik(f); od = max((q for q in (420, *KOPY) if q <= f), default=420); e = f - od
    if f < 540: s = 1 + 0.13 * math.exp(-0.55 * e) if od > 420 else wali(e, 0.4)
    else: s = sprez(f - 552, 0.30) if f >= 552 else 1.0
    kr = k.wyj(564, 0)
    wklej(k.ob, klocki("KICK POWER", "bialy", 2, False), 940, 228, trzymaj=(1, 0.5), kryje=kr)
    b = "zloty" if f < 552 else "ogien"
    d = klocki(str(v), "zloty", 7); wklej(k.ob, d, 940 - d.shape[1] / 2, 330, s, kryje=kr)
    if f >= 555:  # tyle brakuje
        wklej(k.ob, klocki("/1000", "blekit", 3, False), 940, 440, hop(f - 555, 0.6), trzymaj=(1, 0.5))
    for od, t, jp in DNI:
        do = next((x for x, _, _ in DNI if x > od), 540)
        if od <= f < do:
            q = ramka_dnia(t, jp, f // 3 % 3); wklej(k.ob, q, 60 + q.shape[1] / 2 - 20, 300, wali(f - od, 0.5), kat=(3, -2, 3, -3)[[d[0] for d in DNI].index(od)], kryje=k.wyj(do))


HUSS = ((800, 1200, -9), (770, 1316, 8), (780, 1200, -9), (770, 1316, 8), (238, 1186, 8), (250, 1100, -7), (300, 520, 8), (312, 528, -7), (640, 1356, -6))  # gdzie wyskakuje przy kolejnych kopnięciach: zawsze obok kotka


@od_do(426, 540, 3)
def huss(k):  # HUSS! przy każdym kopnięciu, coraz większe
    for i, kl in enumerate(KOPY):
        e = k.f - kl
        if 0 <= e < 9 and not any(kl < c <= k.f for c in (468, 492, 516)):
            w = 86 + 6 * i if i < 8 else 168; x, y, kat = HUSS[i]; ob, li, dx, dy, sz = P.slowo("HUSS!", "bangers", w, "czerw" if i % 2 else "bialy", 7 * i + e // 3, 0.08); s = wali(e, min(0.55, 2 * min(x - 14, 1066 - x) / sz - 1)) * (1 if e < 7 else (0.9, 0.62)[e - 7]); g = ((sz / 2 - dx) / ob.shape[1], (-w / 2 - dy) / ob.shape[0])
            for q in (ob, li): wklej(k.ob, q, x, y - 3 * e, s, s, kat, trzymaj=g)


# ------------------------------------------------------------------ zderzenie: TAP TAP TAP!!!
STUKI = tuple(range(780, 816, 6)); SILA = (640, 760, 850, 920, 965, 990)


@pam
def serce(r):  # serce z pikseli, takie jak z gry: czerwone, z ciemną obwódką
    w = [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."]; m = np.array([[c == "#" for c in q] for q in w]); m = np.pad(m, 1); o = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    a = np.zeros((9, 9, 4), np.uint8); a[o] = (*TUSZ, 255); a[m] = (*CZERW, 255); a[2, 2] = a[2, 3] = a[3, 2] = (255, 170, 180, 255); return np.kron(a, np.ones((r, r, 1), np.uint8))


def lapa(k, x, y, e, s=1.0, lustro=False):  # łapka stuka w ekran; e: klatki od stuknięcia (ujemne: unosi się)
    d = obrazek("lapka", 2); d = d[:, ::-1] if lustro else d; u = max(0, min(1, -e / 3)) if e < 0 else 0; z = 1 + 0.28 * u - 0.20 * math.exp(-0.9 * max(e, 0)) * (e >= 0)
    wklej(k.ob, d, x, y - 34 * u, z * s * (1.08 if 0 <= e < 2 else 1), z * s * (0.92 if 0 <= e < 2 else 1), (10, -10)[lustro])


@od_do(780, 816, 4)
def stukaj(k):
    f = k.f; n = sum(q <= f for q in STUKI) - 1; e = f - STUKI[n]; v = SILA[n] + round((SILA[min(n + 1, 5)] - SILA[n]) * e / 9) if n < 5 else 990 + (e * 9) // 5
    dx, dy = drganie(e, 9, n); walka(k, min(999, v), 1000, 180, 1 - wej5(f - 780) if f < 785 else 0, 1 + 0.20 * math.exp(-0.7 * e), False, 1, (dx, dy))
    # serca i kręgi spod łapek
    for i, q in enumerate(STUKI):
        a = f - q
        if 0 <= a < 15:
            X = (146, 854)[i % 2]; r = los(i, 3)
            if a < 7: fala(k, X, 1346, 80 + 26 * a, 11 - 1.4 * a, (255, 244, 200), 0.95 - 0.12 * a)
            for j in range(4):
                g = r.uniform(-1, 1); sk = r.uniform(0.8, 1.35); wklej(k.ob, serce(9), X + (g * 13 + (5 if i % 2 == 0 else -5)) * a, 1290 - (24 + 8 * r.random()) * a + 0.8 * a * a, sk * hop(a, 0.8) * min(1, (15 - a) / 4), kat=g * 24)
    for i, (t, x, y, px) in enumerate((("TAP", 318, 1196, 7), ("TAP", 686, 1184, 7), ("TAP!!!", 500, 1346, 8))):
        if f >= 780 + 4 * i:
            bije = 0.13 * math.exp(-0.6 * e) if n % 3 == i or f >= 804 else 0
            wklej(k.ob, klocki(t, "zloty", px), x, y, sprez(f - 780 - 4 * i, 0.45, 0.6, 1.3) + bije, kat=(5, -4, 2)[i] + (3 if n % 2 else -3) * math.exp(-0.5 * e))
    for s in (0, 1):  # dwie łapki na zmianę
        q = [x for i, x in enumerate(STUKI) if i % 2 == s]; p = [f - x for x in q if x <= f]; nast = [f - x for x in q if x > f]; a = max(nast) if nast and max(nast) >= -3 else min(p) if p else -9
        if f >= 780 + 2 * s: lapa(k, (146, 854)[s], 1346, a, 0.86 * hop(f - 780 - 2 * s, 0.7), bool(s))


@od_do(819, 840, 4)
def brakuje(k):  # 999 / 1000: na kuli, tam gdzie nie ma twarzy
    e = k.f - 819; r = los(k.f // 2, 3).normal(size=2) * 1.6
    for i, (t, b, x) in enumerate((("999", "zloty", 236), ("/", "bialy", 474), ("1000", "blekit", 726))):
        if e >= i: wklej(k.ob, klocki(t, b, 7), x + r[i % 2], 1074, 1.06 * wali(e - i, 0.4))


# ------------------------------------------------------------------ +2 i 1001
@od_do(864, 876, 4)
def plus_dwa(k):
    e = k.f - 864; wklej(k.ob, klocki("+2", "zloty", 8, False), 664 + 0.5 * e, 1064 - 80 * zwalnia(e / 12), 0.92 * hop(e, 0.8))


@od_do(876, 888, 4)
def tysiac_jeden(k):  # cyfry przeskakują jak na liczniku: 999 → 1001
    f = k.f; e = f - 880; y = 1270
    if f < 880:
        r = los(f, 8).normal(size=2) * (f - 875) * 1.6; wklej(k.ob, klocki("999", "zloty", 12), 500 + r[0], y + r[1], 1 + 0.02 * (f - 876))
    else:
        s = wali(e, 0.24); wklej(k.ob, klocki("1001", "zloty", 12), 500, y, s)
        if e < 5: fala(k, 500, y, 380 + 50 * e, 14 - 2 * e, ZLOTO, 0.9 - 0.16 * e, 170 + 44 * e)


# ------------------------------------------------------------------ GOOOAL!!!
@pam
def _gol_litery():  # litery osobno, żeby falowały
    w, x = [], 0
    for i, z in enumerate("GOOOAL!!!"):
        d = klocki(z, "zloty", (8, 8, 8, 8, 8, 8, 8, 8, 8)[i]); w.append((d, x + d.shape[1] / 2)); x += d.shape[1] - 26
    return w, x + 26


@od_do(891, 915, 4)
def gol(k):
    f = k.f - 891; lit, sz = _gol_litery(); s0 = 880 / sz
    for i, (d, x) in enumerate(lit):
        e = f - 0.45 * i
        if e < 0: continue
        zn = max(0.0, (k.f - 910) / 4); y = 470 - 140 * (1 - gladko((k.f - 893) / 3)) + 26 * math.sin(0.55 * f - 0.75 * i) * min(1, f / 8) - 26 * math.sin(i / 8 * math.pi) - 620 * zn ** 2
        wklej(k.ob, d, 500 + (x - sz / 2) * s0 * (1 + 0.05 * wali(e, 1) - 0.05), y, s0 * wali(e, 0.5), kat=5 * math.sin(0.5 * f + i))


# ------------------------------------------------------------------ tytuł gry
@pam
def _litera_tytulu(nr, j):
    return next(P.z_rgba(im) for im, _, _, a, b in litery.tytul(("SCORE", "ANIME GOALS", "FOR ANIMALS"), False)[0] if (a, b) == (nr, j))


@pam
def _cien_tytulu(nr, j):  # granatowy brzeg pod literą: tytuł czyta się także na tle zwierzaków
    a = P.zapas(np.ascontiguousarray(_litera_tytulu(nr, j)[..., 3]), 16); return P.zloz([(cv2.GaussianBlur(cv2.dilate(a, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (19, 19))), (0, 0), 1.2), TUSZ)])


@od_do(1038, 1080, 4)
def tytul(k):
    f = k.f - 1044; lit, LW, LH = litery.tytul(("SCORE", "ANIME GOALS", "FOR ANIMALS"), False); s = min(880 / LW, 352 / LH); x0, y0 = 500 - LW * s / 2, 204
    for pas, (im, x, y, nr, j) in [(p, q) for p in (0, 1) for q in lit]:  # najpierw wszystkie brzegi, potem litery
        e = f - 0.3 * j - 3 * nr
        if e < -4:
            continue
        d = (_cien_tytulu, _litera_tytulu)[pas](nr, j); h = d.shape[0]; dy = -(1 - ((e + 5) / 5) ** 1.7) * 460 if e < 0 else 0; q = math.exp(-0.30 * max(0, e)) * math.cos(0.87 * max(0, e)) if e >= 0 else 0
        bije = 0.035 * math.exp(-0.5 * ((k.f - 1056) % 12)) if k.f >= 1056 else 0
        wklej(k.ob, d, x0 + (x + im.width / 2) * s, y0 + (y + im.height) * s + dy, s * (1 + 0.2 * q + bije), s * (1 - 0.3 * q + bije), trzymaj=(0.5, 1 if pas else (h - 16) / h))
    for i, (t, b, y) in enumerate((("COMING SOON", "bialy", 1286), ("ON ROBLOX", "luck", 1374))):  # na fioletowej ściance podium
        if k.f >= 1056 + 3 * i: wklej(k.ob, klocki(t, b, 4), 500, y, (1.12, 1.16)[i] * wali(k.f - 1056 - 3 * i, 0.38) * (1 + (0.03 * math.exp(-0.5 * ((k.f - 1056) % 12)) if k.f >= 1068 else 0)))
