# -*- coding: utf-8 -*-
"""Odcinek 2, liczby i napisy z gry: DEFENSE 8M, zero obrażeń, KICK POWER 2, licznik podwajania 2 → 8.4M, który rozbija 8M, BUTTERFLY EFFECT!, rząd ośmiu rękawic 8 → 0, GOOOAL!!!, tytuł gry i COMING SOON ON ROBLOX.
Litery z klocków pochodzą z gry (film_promo/litery.py), skróty K i M jak Liczby.skrot. Rejestruje nakladki_os.od_do, rysuje nakladki.py."""
import math
import cv2
import numpy as np
import litery
import scenariusz as SC
from nakladki_pismo import TUSZ, ZLOTO, pam, wklej
from nakladki_os import od_do, los, wali, hop, gladko, zwalnia, klocki, drganie
from nakladki_kotwice import gdzie
from nakladki_wspolne import NI3, _cien_tytulu, _litera_tytulu, fala, pasek, skup


# ------------------------------------------------------------------ 132 DEFENSE 8M: pasek nie mieści się w kadrze
OBRONA = dict(y=330)  # środek liczby


@od_do(132, 156, 4)
def obrona_8m(k):
    e = k.f - 132; dx, dy = drganie(e, 30, 3); y = OBRONA["y"]; t = zwalnia((e + 1) / 5, 3)
    d = klocki("DEFENSE", "bialy", 4, False); wklej(k.ob, d, 62 + dx, y + 26 + dy, 0.98 * hop(e, 0.4), trzymaj=(0, 0.5))
    wklej(k.ob, pasek(1100, 62, 1.0, NI3), 62 - 1100 * (1 - t) + dx, y + 116 + dy, trzymaj=(0, 0.5))  # wyjeżdża za prawy brzeg
    l = klocki("8M", "blekit", 14); wklej(k.ob, l, 750 + dx, y - 22 + dy, wali(e, 0.55) * (1 + 0.012 * math.sin(0.7 * e) * (e > 8)), kat=3)


# ------------------------------------------------------------------ 240 trafienie za zero
@od_do(240, 247, 4)
def zero(k):  # najmocniejszy kopniak goryla: zero punktów
    e = k.f - 240; x, y, r = gdzie("pilka_g", 240, (187, 561, 150)); wklej(k.ob, klocki("0", ((236, 236, 246), (176, 178, 200), (120, 122, 150), (84, 86, 116), (30, 26, 60)), 7, False), x + 30, y - r - 40 - 70 * zwalnia(e / 7), hop(e, 0.7))


# ------------------------------------------------------------------ 506 KICK POWER 2: żałośnie małe, jak w odcinku 1
DWA = (430, 1010)  # tuż nad głową pingwina, jak podpis w grze


@od_do(506, 528, 4)
def moc_2(k):
    e = k.f - 506; s = hop(e, 0.7); x, y = DWA[0], DWA[1] - 5 * min(e, 4); wklej(k.ob, klocki("KICK POWER", "bialy", 2, False), x - 24, y, s)
    opad = -16 * gladko((e - 8) / 4) * (1 + 0.15 * math.sin(e * 0.9)); wklej(k.ob, klocki("2", "zloty", 2, False), x + 132, y + 2 + 5 * gladko((e - 8) / 4), s, kat=opad)  # dwójka smętnie opada
    if 4 <= e < 18: t = (e - 4) / 14; _kostka(k.ob, x + 152 + 40 * t, y - 26 - 46 * t + 120 * t * t, 9 * (1 - t) + 2, ZLOTO)  # jedna jedyna iskierka i od razu gaśnie


def _kostka(ob, x, y, b, barwa, ram=3):
    x, y, b = int(x), int(y), int(b); cv2.rectangle(ob, (x - b - ram, y - b - ram), (x + b + ram, y + b + ram), TUSZ, -1); cv2.rectangle(ob, (x - b, y - b), (x + b, y + b), barwa, -1)


# ------------------------------------------------------------------ 592 LICZNIK PODWAJANIA
BIALE, SZMAR, ZLOTE = litery.P["bialy"], ((240, 255, 232), (96, 240, 160), (26, 184, 124), (10, 108, 86), (6, 40, 46)), litery.P["zloty"]
LX, LY = 500, 360  # środek liczby: to samo miejsce we wszystkich ujęciach łańcucha
MUR = 262  # wysokość napisu DEFENSE 8M w ostatnim ujęciu


def skrot(v):  # jak w grze: do 9999 pełna liczba, dalej K, M z najwyżej czterema cyframi, ucięte w dół
    if v < 10000: return str(v)
    p, l = next((p, l) for p, l in ((10 ** 9, "B"), (10 ** 6, "M"), (10 ** 3, "K")) if v >= p); c = 4 - len(str(v // p)); q = str(v * 10 ** c // p); q = q[:-c] + "." + q[-c:] if c else q; return (q.rstrip("0").rstrip(".") if c else q) + l


@pam
def barwy_licznika(nr):  # od bieli przez szmaragd do złota
    t = nr / 22; a, b, u = (BIALE, SZMAR, t / 0.55) if t < 0.55 else (SZMAR, ZLOTE, (t - 0.55) / 0.45); return tuple(tuple(round(p + (q - p) * u) for p, q in zip(x, y)) for x, y in zip(a, b))


def stan(f):  # → numer potęgi, klatek od ostatniego podwojenia
    nr = max(i for i, (x, _) in enumerate(SC.LICZNIK) if x <= f); return nr, f - SC.LICZNIK[nr][0]


@pam
def _x2(nr):
    return klocki("X2", barwy_licznika(min(22, nr + 3)), 4, False)


@pam
def _odlamki():  # „8M” z obrony pocięte na klocki: (kawałek, x, y względem środka, pęd, obrót)
    d = klocki("8M", "blekit", 12); h, w = d.shape[:2]; b = 48; r = np.random.default_rng(6); q = []
    for y in range(0, h, b):
        for x in range(0, w, b):
            c = d[y:y + b, x:x + b]
            if c[..., 3].any(): X, Y = x + c.shape[1] / 2 - w / 2, y + c.shape[0] / 2 - h / 2; q.append((c, X, Y, X * 0.16 + r.normal() * 7, Y * 0.12 - 22 + r.normal() * 8, r.normal() * 16))
    return q


@od_do(592, 768, 4)
def licznik(k):
    f = k.f; nr, e = stan(min(f, 743)); e += max(0, f - 743); v = SC.LICZNIK[nr][1]; ost = nr == 22; t = "8.4M" if ost else skrot(v); b = barwy_licznika(nr); wys = 132 + 3.3 * nr; px = max(5, round(wys / 16)); d = klocki(t, b, px)
    s = wys / (16 * px) * min(1, 860 / (d.shape[1] * wys / (16 * px))); dx, dy = drganie(e, 3 + 0.9 * nr, nr); y = LY; x = LX
    if f >= 720:  # stadion: liczba podchodzi pod mur DEFENSE 8M i go rozbija
        g = f - 720; y = LY + 156 * gladko(g / 5) if not ost else MUR + 250 - 140 * zwalnia((e + 1) / 3)
        if not ost:
            w = 1 - zwalnia((g + 1) / 5); q = drganie(f - 726, 13, 5) if f >= 726 else (0, 0); wklej(k.ob, klocki("DEFENSE", "bialy", 3, False), 330 + q[0], MUR + 10 - 420 * w + q[1], 0.96); wklej(k.ob, klocki("8M", "blekit", 9), 716 + q[0], MUR - 420 * w + q[1], 0.96)
    if ost:
        s = 860 / d.shape[1] * (1 + 0.022 * math.sin(0.8 * e) * (e > 6))
        if f < 744:
            for c, X, Y, vx, vy, o in _odlamki(): wklej(k.ob, c, 716 + X * 0.75 + vx * (e + 1), MUR + Y * 0.75 + vy * (e + 1) + 4.2 * (e + 1) ** 2, 0.86, kat=o * (e + 1))
            skup(k, x, y, 380 + 30 * e, 230 + 24 * e, 90, 0.022, (255, 240, 170), 0.9 - 0.12 * e)
    sz = d.shape[1] * s
    si = max(0.04, min(0.15 + 0.012 * nr if nr else 0.45, 950 / sz - 1)); sk = wali(e, si)  # wejście nie wystaje poza kadr: każdą liczbę da się przeczytać od pierwszej klatki
    if nr and e < 7 and not ost: fala(k, x, y, sz / 2 + 24 + (20 + nr) * e, max(2, 9 - 1.3 * e), b[1], 0.95 - 0.13 * e, ry=wys * 0.62 + (13 + 0.6 * nr) * e)  # krąg po każdym podwojeniu
    if nr >= 6 and e < 9:  # coraz więcej klocków leci spod liczby
        r = los(nr, 9)
        for i in range(min(18, nr)): a = r.uniform(0, 2 * math.pi); u = r.uniform(13, 26) * (1 + 0.02 * nr); _kostka(k.ob, x + math.cos(a) * (sz * 0.42 + u * e), y + math.sin(a) * (wys * 0.5 + u * e) + 1.1 * e * e, max(1, (9 - e) * r.uniform(0.5, 1.2)), b[1 if i % 2 else 0], 2)
    if not ost: wklej(k.ob, klocki("KICK POWER", b if nr > 3 else "bialy", 2, False), x + dx * 0.4, max(226, y - wys * 0.5 * (sk if f < 720 else 1) - 46) + dy * 0.4, 1.22 if f < 720 else 1.1)  # podpis odskakuje razem z liczbą
    wklej(k.ob, d, x + dx, y + dy, s * sk)
    if 1 <= nr <= 9 and e < 9: wklej(k.ob, _x2(nr), min(888, x + sz / 2 + 66), y + 6 - 7 * e, hop(e, 0.7) * (1 if e < 6 else (0.85, 0.6, 0.35)[e - 6]), kat=8)  # ×2: skąd bierze się następna liczba


# ------------------------------------------------------------------ 774 nazwa techniki, w rytm głosu pingwina
@od_do(774, 792, 4)
def butterfly_effect(k):  # na wolnym lodzie pod nim; znaki 胡蝶乱舞 wchodzą na niebo w 780
    for i, (od, t, y) in enumerate(((774, "BUTTERFLY", 1266), (781, "EFFECT!", 1368))):
        e = k.f - od
        if e >= 0: dx, dy = drganie(e, 9, i); d = klocki(t, "zloty", 6); wklej(k.ob, d, 500 + dx, y + dy, min(1, 860 / d.shape[1], 104 / d.shape[0]) * wali(e, 0.32))


# ------------------------------------------------------------------ 816 osiem rękawic
@pam
def rekawica(px=6, kolor=((255, 120, 188), (255, 176, 216), (255, 206, 70))):  # rękawica bramkarska z pikseli
    g = np.zeros((16, 15), int); g[2:8, 2:4] = g[1:8, 5:7] = g[2:8, 8:10] = 1; g[6:12, 2:11] = 1; g[6:9, 11:13] = g[5, 12:13] = 1; g[8:11, 4:8] = 2; g[12:15, 3:10] = 3; m = g > 0; o = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    a = np.zeros((16, 15, 4), np.uint8); a[o] = (70, 16, 70, 255)
    for i, c in enumerate(kolor): a[g == i + 1] = (*c, 255)
    a[13][g[13] > 0] = (226, 150, 34, 255); return np.kron(a, np.ones((px, px, 1), np.uint8))


@od_do(806, 876, 4)
def osiem_rekawic(k):
    f = k.f; e0 = f - 806; n = sum(f >= r for r in SC.REKAWICE); zost = 8 - n; e = f - SC.REKAWICE[n - 1] if n else e0; dx, dy = drganie(e, 8, n) if n else (0, 0); y = 268 - 300 * (1 - zwalnia((e0 + 3) / 6)) - 300 * gladko((f - 868) / 6)
    for i in range(8):  # od prawej odpadają kolejne
        nr = 7 - i; x = 270 + 85 * i; od = SC.REKAWICE[nr]; a = f - od
        if a < 0: wklej(k.ob, rekawica(), x + dx, y + dy, 0.98)
        elif a < 7: wklej(k.ob, rekawica(), x + 3 * a, y - 34 * zwalnia(a / 5), (1.25, 1.3, 1.1, 0.85, 0.6, 0.38, 0.2)[a], kat=(22 if nr % 2 else -22) * a)  # odskakuje i znika: nic nie leci jej po twarzy
    wklej(k.ob, klocki(str(zost), "roz" if zost > 2 else "ogien" if zost else "zloty", 7), 146 + dx, y + dy, wali(e, 0.3) * (1.2 if not zost else 1.0))


# ------------------------------------------------------------------ 888 GOOOAL!!!
@pam
def _gol_litery():  # litery osobno, żeby falowały: O to motyle barwy burzy
    w, x = [], 0
    for i, z in enumerate("GOOOAL!!!"): d = klocki(z, SZMAR if z == "O" else "zloty", 8); w.append((d, x + d.shape[1] / 2)); x += d.shape[1] - 26
    return w, x + 26


@od_do(892, 912, 4)
def gol(k):
    f = k.f - 892; lit, sz = _gol_litery(); s0 = 880 / sz
    for i, (d, x) in enumerate(lit):
        e = f - 0.45 * i
        if e < 0: continue
        y = 440 - 140 * (1 - gladko((f + 1) / 3)) + 26 * math.sin(0.55 * f - 0.75 * i) * min(1, f / 8) - 26 * math.sin(i / 8 * math.pi); wklej(k.ob, d, 500 + (x - sz / 2) * s0, y, s0 * wali(e, 0.5), kat=5 * math.sin(0.5 * f + i))


# ------------------------------------------------------------------ 1056 tytuł gry
@od_do(1050, 1092, 5)
def tytul(k):
    f = k.f - 1056; lit, LW, LH = litery.tytul(("SCORE", "ANIME GOALS", "FOR ANIMALS"), False); s = min(880 / LW, 340 / LH); x0, y0 = 500 - LW * s / 2, 204
    for pas, (im, x, y, nr, j) in [(p, q) for p in (0, 1) for q in lit]:  # najpierw wszystkie brzegi, potem litery
        e = f - 0.3 * j - 3 * nr
        if e < -4: continue
        d = (_cien_tytulu, _litera_tytulu)[pas](nr, j); h = d.shape[0]; dy = -(1 - ((e + 5) / 5) ** 1.7) * 460 if e < 0 else 0; q = math.exp(-0.30 * max(0, e)) * math.cos(0.87 * max(0, e)) if e >= 0 else 0
        bije = 0.035 * math.exp(-0.5 * (k.f % 12)) if k.f >= 1068 else 0; wklej(k.ob, d, x0 + (x + im.width / 2) * s, y0 + (y + im.height) * s + dy, s * (1 + 0.2 * q + bije), s * (1 - 0.3 * q + bije), trzymaj=(0.5, 1 if pas else (h - 16) / h))
    d = [klocki(t, b, 4) for t, b in (("COMING SOON", "bialy"), ("ON ROBLOX", "luck"))]; s = 826 / (d[0].shape[1] + d[1].shape[1])  # jeden wiersz na niebie, między tytułem a kartą
    for i, x in enumerate((70 + d[0].shape[1] * s / 2, 930 - d[1].shape[1] * s / 2)):
        if k.f >= 1068 + 3 * i: wklej(k.ob, d[i], x, 588, s * min(wali(k.f - 1068 - 3 * i, 0.38), 1.12) * (1 + (0.03 * math.exp(-0.5 * (k.f % 12)) if k.f >= 1080 else 0)))
