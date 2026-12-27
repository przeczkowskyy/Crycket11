# -*- coding: utf-8 -*-
"""Grafika, która w każdym odcinku od 3 wygląda tak samo: podpis postaci, słowa ułożone poza napisami rozmów, karta strzału z gry, logo gry, karta „PART 2” na końcu części 1 i napisy na okładce.
Sam plik niczego nie pokazuje: klatki, teksty i miejsca podają pliki odcinka (odc<numer>/nakladki_*.py, okladka_tytul.py)."""
import math, os
import cv2
import numpy as np
from PIL import Image
import litery
import nakladki_pismo as P
import nakladki_tusz as T
import odcinek as OD
import scenariusz as SC
from nakladki_pismo import BIEL, H, TUSZ, pam, wklej
from nakladki_os import gladko, klocki, wali, zwalnia
from nakladki_rozmowa import _poswiata, _st
from nakladki_wspolne import japonski
P.STYLE.update({"p_zlo": _st((255, 236, 150), (232, 156, 36), [(0.022, (255, 250, 224)), (0.100, (12, 16, 62))], 0.0), "p_druk": _st((250, 250, 246), (232, 234, 240), [(0.120, TUSZ)], 1.1, 0.010, 0.4, 0.030), "p_rola": _st(BIEL, (236, 232, 250), [(0.17, (12, 16, 62))], 0.0)})


def ujecie(scena, nr):  # klatki filmu: początek i koniec ujęcia (od 1)
    s = SC.SCENY[scena]; u = [*s["ujecia"], s["n"]]; return s["od"] + u[nr - 1], s["od"] + u[nr]


# ------------------------------------------------------------------ podpisy postaci
@pam
def _pion(wys, barwa, z):  # pionowa kreska pędzla przy podpisie → duszek z postępem malowania
    a, t, x0, y0 = T.pociagniecie(((20, 0, 9), (17, wys * 0.4, 14), (21, wys * 0.8, 12), (18, wys, 7)), z, 0.45, 0.4, 0.5); return P.zapas(a, 8), P.zapas(t, 8), x0 - 8, y0 - 8


def podpis(k, od, do, x, y, imie, font, styl, jp, rola="", barwa=(236, 172, 52)):  # (x, y): lewy górny róg; kreska, japońskie, wiersze imienia (tekst, wysokość liter), rola
    e = k.f - od; kr = k.wyj(do, 5); calosc = 28 + sum(18 + w for _, w in imie) + (64 if rola else 0); wiersze, yy = [], y + 28
    for i, (t, w) in enumerate(imie): yy += 18 + w; wiersze.append((4 + 2 * i, t, font, styl, w, 0.06, yy))
    if rola: wiersze.append((9, rola, "abril", "p_rola", 36, 0.07, yy + 62))
    a, t, dx, dy = _pion(calosc, barwa, 3); m = T.odslon(a, t, min(1, (e + 1) / 7)); wklej(k.ob, P.zloz([(P.obwodka(m, 5), TUSZ), (m, barwa)]), x + dx - 18, y + dy, kryje=kr, trzymaj=(0, 0))
    X = x + 26
    if e >= 2: d = japonski(jp, "mincho", 30, "poziom", 99); wklej(k.ob, d, X - 6, y + 14, kryje=min(1, (e - 1) / 4) * kr, trzymaj=(0, 0.5))
    for od2, t2, f2, s2, h2, sw, yy in wiersze:
        q = e - od2
        if q < 0: continue
        u = zwalnia((q + 1) / 8); o, l, ox, oy, sz = P.slowo(t2, f2, h2, s2, 3, 0.0, sw); g, gx, gy = _poswiata(t2, f2, h2, s2, sw)
        for d, a2, b2 in ((g, gx, gy), (o, ox, oy), (l, ox, oy)): wklej(k.ob, d, X + a2 - 26 * (1 - u), yy + b2, kryje=min(1, (q + 1) / 5) * kr, trzymaj=(0, 0))


# ------------------------------------------------------------------ słowa poza napisami rozmów
def slowa(w):  # kwestia → jej słowa po kolei
    return [q for p in w["plansze"] for r in p["wiersze"] for q in r]


def wklej_slowo(k, d, dx, dy, sz, h, X, Y, s=1.0, kryje=1.0, kat=0.0, sy=None):  # X: środek słowa, Y: linia pisma; skala od środka liter
    wklej(k.ob, d, X, Y - h / 2, s, sy, kat, kryje, trzymaj=((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]))


def samotnie(k, w, q, tekst, X=500, Y=1372):  # „…ALONE.”: małe, rzadkie litery wypływają z ciemności po kolei i zostają do końca kwestii w
    e = k.f - q["f"]
    if e < 0: return
    o, l, dx, dy, sz = P.slowo(tekst, "kanit", 42, "z_sam", 3, 0.0, 0.30); x = np.linspace(0, 1, o.shape[1], dtype=np.float32)[None, :, None]; a = np.clip((e + 1) / 8 - 1.2 * x, 0, 1); a = a * a * (3 - 2 * a)
    for d in (o, l): wklej_slowo(k, (d * a).astype(np.uint8), dx, dy, sz, 42, X, Y, kryje=k.wyj(w["do"], 5))


P.STYLE["z_sam"] = _st((236, 241, 250), (236, 241, 250), [(0.090, TUSZ)], 0.1)


def uderzaja(k, lista, od, kr=1.0):  # duże słowa wbijają się po kolei; lista: (klatka od „od”, słowo, x albo 0: zaraz za poprzednim, linia pisma, wysokość, styl)
    e = k.f - od; wa = ([], [], []); x = 0
    for od, t, x0, y, h, st in lista:
        sz = P.szer_slowa(t, "anton", h, 0.045); x = x0 or x; q = e - od
        if q >= 0:
            o, l, dx, dy, _ = P.slowo(t, "anton", h, st, 3, 0.0, 0.045); g, gx, gy = _poswiata(t, "anton", h, st, 0.045); s = wali(q, 0.26)
            for i, (d, a, b) in enumerate(((g, gx, gy), (o, dx, dy), (l, dx, dy))): wa[i].append((d, x + sz / 2, y - h / 2, s, ((sz / 2 - a) / d.shape[1], (-h / 2 - b) / d.shape[0])))
        x += sz + 0.34 * h
    for r in wa:
        for d, X, Y, s, t in r: wklej(k.ob, d, X, Y, s, kryje=kr, trzymaj=t)


@pam
def karta_strzalu(plik="karta_strzalu.png"):  # karta strzału wycięta z obrazu, który rysuje kod gry (odc<numer>/karta_strzalu.png) → duszek z miękkim cieniem
    k = 50; d = cv2.copyMakeBorder(P.z_rgba(Image.open(os.path.join(OD.TU, plik)).convert("RGBA")), k, k, k, k, cv2.BORDER_CONSTANT); c = cv2.GaussianBlur(cv2.warpAffine(d[..., 3], np.float32([[1, 0, 6], [0, 1, 20]]), d.shape[1::-1]), (0, 0), 13)
    b = P.zloz([((c * 0.7).astype(np.uint8), (16, 24, 70))], 1).astype(np.uint16); return ((b * (255 - d[..., 3:].astype(np.uint16)) + 127) // 255 + d).astype(np.uint8)


@pam
def logo_gry(szer):  # logo gry w trzech wierszach z granatowym brzegiem, pod nim „COMING SOON ON ROBLOX” → duszek tej szerokości
    lit, w, h = litery.tytul(("SCORE", "ANIME GOALS", "FOR ANIMALS"), False); z = 26; A = Image.new("RGBA", (w + 2 * z, h + 2 * z))
    for im, x, y, _, _ in lit: A.alpha_composite(im.convert("RGBA"), (int(x) + z, int(y) + z))
    d = klocki("COMING SOON ON ROBLOX", "bialy", 3, False); d = cv2.resize(d, (w, round(d.shape[0] * w / d.shape[1])), interpolation=cv2.INTER_AREA); q = P.z_rgba(A); B = np.zeros((q.shape[0] + d.shape[0] + 14, q.shape[1], 4), np.uint8); B[:q.shape[0]] = q
    o = P.zloz([(P.obwodka(B[..., 3], 13), TUSZ)]).astype(np.float32); o = B + o * (1 - B[..., 3:] / 255.0); r = np.zeros_like(o); r[q.shape[0] - 4:q.shape[0] - 4 + d.shape[0], z:z + w] = d; o = r + o * (1 - r[..., 3:] / 255)
    return cv2.resize(o.clip(0, 255).astype(np.uint8), (szer, round(o.shape[0] * szer / o.shape[1])), interpolation=cv2.INTER_AREA)


# ------------------------------------------------------------------ karta końcowa części 1
def karta_czesci(k, e, pion=0):  # e: klatki od wejścia; obraz ciemnieje od strony napisu, druga część kadru zostaje widoczna: górna, a gdy napis jest przesunięty w górę (pion < 0), dolna
    t = gladko((e + 1) / 14); y = np.linspace(0, 1, H, dtype=np.float32)[:, None, None]; c = t * (0.30 + 0.45 * np.clip((y - 0.40) / 0.12 if pion >= 0 else (0.52 + 0.30 * pion / H - y) / 0.12, 0, 1)); k.ob = (k.ob * (1 - c) + np.float32((14, 12, 40)) * c).astype(np.uint8)
    for i, (tx, h, X, Y, st, od) in enumerate((("TO BE CONTINUED", 48, 80, 922 + pion, "bialy", 3), ("PART 2", 168, 74, 1130 + pion, "bialy", 6))):
        q = e - od
        if q < 0: continue
        o, l, dx, dy, sz = P.slowo(tx, "anton", h, st, 3, 0.0, 0.05); s = wali(q, 0.22) if i else 1.0; u = zwalnia((q + 1) / 8)
        for d in (o, l): wklej(k.ob, d, X + sz / 2 - (24 * (1 - u) if not i else 0), Y - h / 2, s, kryje=min(1, (q + 1) / 4), trzymaj=((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]))
    if e >= 9:  # strzałka pędzlem, lekko pulsuje w prawo
        x = 660 + 10 * math.sin(0.35 * (e - 9)); t = (e - 8) / 7
        for pkt, z, od in ((((0, 0, 22), (110, -8, 34), (220, 2, 26)), 7, 0.0), (((150, -74, 20), (196, -34, 30), (236, 4, 26), (190, 44, 28), (146, 78, 14)), 8, 0.45)):
            a, tt, x0, y0 = T.pociagniecie(pkt, z, 0.42, 0.4, 0.4); m = P.zapas(T.odslon(a, tt, min(1, max(0, (t - od) / 0.55))), 10)
            wklej(k.ob, P.zloz([(P.obwodka(m, 7), TUSZ), (m, (240, 60, 72))]), x + x0 - 10, 1046 + pion + y0 - 10, trzymaj=(0, 0))
    d = japonski("第二部へつづく", "mincho", 42, "poziom", max(1, int((e - 1) * 1.1))); wklej(k.ob, d, 70, 842 + pion, kryje=min(1, max(0, e) / 4), trzymaj=(0, 0.5))


# ------------------------------------------------------------------ okładka
LEWA, PRAWA = 60, 1020  # brzegi tytułu na okładce


def cien_okladki(A, y0):  # granatowy cień pod blokiem tytułu, zaczyna się w y0
    y = np.arange(H, dtype=np.float32)[:, None, None]; k = np.clip((y - y0) / 190, 0, 1) ** 1.2 * 0.82 * (1 - 0.35 * np.clip((y - 1640) / 220, 0, 1)); return np.clip(A * (1 - k) + np.float32(TUSZ) * k, 0, 255).astype(np.uint8)


def slowo_okladki(A, t, wys, x, y, styl, s=1.0, wyzej=1.0):  # (x, y): lewy koniec linii pisma → szerokość
    o, l, dx, dy, sz = P.slowo(t, "anton", wys, styl, 3, 0.0, 0.045)
    for d in (o, l): P.wklej(A, d, x + dx * s, y + dy * s * wyzej, s, s * wyzej, trzymaj=(0, 0))
    return sz * s


def stopka_okladki(A, jp):  # nazwa gry pod tytułem i japoński tytuł pędzlem w dół prawego brzegu
    d = klocki("SCORE ANIME GOALS FOR ANIMALS", "zloty", 3, False); P.wklej(A, d, (LEWA + PRAWA) / 2, 1594, (PRAWA - LEWA) / d.shape[1])
    for i, z in enumerate(jp): m = P.zapas(P.znak_pedzlem(z, 118, 0.35, 21 + i, "syuku", 0.030), 16); P.wklej(A, P.zloz([(P.obwodka(m, 10, 3, 0.12), TUSZ), (m, BIEL)]), 972, 316 + 116 * i)
