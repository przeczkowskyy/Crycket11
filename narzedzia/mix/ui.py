#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Interfejs w stylu MIX: z arkuszy mix1–mix7 robi atlasy C11UIMix1.png, C11UIMix2.png…, banery i tabele zrodla/wspolne/Atlas.luau oraz Grafiki.luau.
PYTHONUTF8=1 python -B narzedzia/mix/ui.py [--arkusze folder] [--plansza folder]
Jeden piksel rysunku = kwadrat 4 × 4 w pliku = 4 jednostki ekranu (ikony: 2 jednostki, szóste pole w Atlasie = 0.5).
Ikony są przeliczane wprost z arkusza: linie siatki łapią się prawdziwych krawędzi, barwa pola to najczęstsza barwa jego środka.
Części okien mają wiele rozmiarów, więc składa je ten plik: kształt (rząd po rzędzie) i barwy są z arkusza, a długość dają powtarzane klocki.
Nowy rozmiar: dopisz go w `czesci()` (przyciski: `GUZIKI`) i uruchom skrypt; Baza sama wybierze najbliższy (nazwa_SZERxWYS)."""
import hashlib, json, os, re, sys
from functools import lru_cache
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ARK = r"C:\Users\przec\Desktop\Crycket11\assets\raw\Crycket11"
OUT = os.path.join(C11, "assets", "processed", "Crycket11")
WSP = os.path.join(C11, "zrodla", "wspolne")
P = 4  # bok piksela rysunku w pliku
N = (24, 8, 48)  # obrys
GRANAT = (36, 26, 78)  # ciemny środek okien i pól, ten sam co obrys liter
WNEKA = (22, 9, 48)  # cień pod ramą
KREM, BIEL = (253, 236, 212), (255, 252, 244)


# ---------------------------------------------------------------- arkusz → piksele rysunku
@lru_cache(None)
def arkusz(nazwa):
    return np.asarray(Image.open(os.path.join(ARK, nazwa + ".png")).convert("RGBA"))


@lru_cache(None)
def spis(nazwa):  # części arkusza (spójne plamy), od góry
    l, _ = nd.label(nd.binary_dilation(arkusz(nazwa)[..., 3] > 128, iterations=2))
    return nd.find_objects(l)


def czesc(nazwa, nr):
    return arkusz(nazwa)[spis(nazwa)[nr - 1]].copy()


def linie(a, p, os_x, luz=0.22):
    """Linie siatki: co ok. p pikseli pliku, dociągnięte do krawędzi rysunku (programowanie dynamiczne)."""
    al = a[..., 3:] / 255.0
    c = np.concatenate([a[..., :3] * al, al * 255], -1).astype(np.float32)
    if not os_x:
        c = c.transpose(1, 0, 2)
    d = np.minimum(np.abs(np.diff(nd.uniform_filter1d(c, 2, axis=1), axis=1)).max(-1), 60)
    d[d < 9] = 0
    e = d.sum(0)
    e = np.minimum(e / (e.mean() + 1e-6), 6)
    n, lo, hi = len(e), max(2, round(p * (1 - luz))), round(p * (1 + luz))
    s, b = np.full(n, -1e9), np.zeros(n, int)
    kara = {k: 1.8 * ((k - p) / (p * luz)) ** 2 for k in range(lo, hi + 1)}
    for i in range(n):
        if i < hi:
            s[i] = e[i]
        for k, q in kara.items():
            if i >= k and s[i - k] + e[i] - q > s[i]:
                s[i], b[i] = s[i - k] + e[i] - q, i - k
    i = n - hi + int(np.argmax(s[n - hi:]))
    w = [i]
    while b[i] > 0:
        i = b[i]
        w.append(i)
    w = w[::-1]
    dl = a.shape[1 if os_x else 0]
    return ([0] if w[0] > p * 0.5 else []) + w + ([dl] if dl - w[-1] > p * 0.5 else [])


def paleta(a, ile, blisko=17):
    """Najczęstsze barwy; prawie takie same (szum arkusza) zlewają się w jedną."""
    m = a[..., 3] > 200
    kol = a[m][:, :3]
    if len(kol) < 256:
        kol = np.tile(kol, (256 // max(1, len(kol)) + 1, 1))
    q = Image.fromarray(kol[:len(kol) // 256 * 256].reshape(-1, 256, 3)).quantize(ile, 0, kmeans=3)
    pal = np.array(q.getpalette()[:ile * 3], float).reshape(-1, 3)
    waga = np.bincount(np.asarray(q).ravel(), minlength=len(pal)).astype(float)
    cel = np.arange(len(pal))
    for i in np.argsort(-waga):
        for j in np.argsort(-waga):
            if cel[i] == i and cel[j] == j and i != j and waga[j] <= waga[i] and np.abs(pal[i] - pal[j]).max() < blisko:
                cel[j] = i
    while (cel[cel] != cel).any():
        cel = cel[cel]
    return pal, cel


def pixele(a, p, ile=20, srodek=0.5, luz=0.22, utnij=True):
    """Obraz RGBA → tablica pikseli rysunku RGBA (pełna albo pusta, bez półtonów)."""
    x, y = linie(a, p, True, luz), linie(a, p, False, luz)
    pal, cel = paleta(a, ile)
    pi = Image.new("P", (1, 1))
    pi.putpalette([int(v) for v in pal.round().ravel()])
    q = cel[np.minimum(np.asarray(Image.fromarray(a[..., :3]).quantize(palette=pi, dither=0)), len(pal) - 1)]
    w = np.zeros((len(y) - 1, len(x) - 1, 4), np.uint8)
    for j in range(len(y) - 1):
        for i in range(len(x) - 1):
            dy, dx = (y[j + 1] - y[j]) * (1 - srodek) / 2, (x[i + 1] - x[i]) * (1 - srodek) / 2
            s = slice(int(y[j] + dy), int(np.ceil(y[j + 1] - dy))), slice(int(x[i] + dx), int(np.ceil(x[i + 1] - dx)))
            m = a[s][..., 3] > 128
            if m.mean() >= 0.5:
                w[j, i, :3] = pal[np.bincount(q[s][m], minlength=len(pal)).argmax()].round()
                w[j, i, 3] = 255
    return przytnij(w) if utnij else (w, x, y)


def przytnij(w):
    m = w[..., 3] > 0
    y, x = np.where(m.any(1))[0], np.where(m.any(0))[0]
    return w[y[0]:y[-1] + 1, x[0]:x[-1] + 1]


# ---------------------------------------------------------------- pomoc przy pikselach
def obrys(w, barwa=N):  # ciemna linia dookoła, z kwadratowymi rogami jak na arkuszu
    w = np.pad(w, ((1, 1), (1, 1), (0, 0)))
    m = w[..., 3] > 0
    w[nd.binary_dilation(m, np.ones((3, 3))) & ~m] = (*barwa, 255)
    return w


def wymiar(w, szer, wys):  # wpisuje w pole o danym rozmiarze, na środku
    o = np.zeros((wys, szer, 4), np.uint8)
    y, x = (wys - w.shape[0]) // 2, (szer - w.shape[1]) // 2
    o[y:y + w.shape[0], x:x + w.shape[1]] = w
    return o


class Plotno:  # korpus bez obrysu; (0, 0) to pierwszy piksel korpusu
    def __init__(s, w, h):
        s.w, s.h, s.a = w, h, np.zeros((h, w, 4), np.uint8)

    def pole(s, x, y, w, h, k):
        x, y = (x if x >= 0 else s.w + x), (y if y >= 0 else s.h + y)
        s.a[y:y + h, x:x + w] = (*k, 255)

    def dziura(s, x, y, w, h):
        s.a[y:y + h, x:x + w] = 0


def barwy(w, miejsca):
    return {k: tuple(int(v) for v in w[y, x, :3]) for k, (x, y) in miejsca.items()}


def szwy(od, do, krok):  # gdzie wypadają spoiny: równe klocki, ostatni nie jest skrawkiem
    ile = max(1, round((do - od) / krok))
    return [round(od + (do - od) * i / ile) for i in range(1, ile)]


# ---------------------------------------------------------------- palety z arkusza mix1
# W światło, J jasny brzeg, M środek, C spoina, D cień
def palety():
    g, k, f = {}, {}, {}
    for z, nr in {"G": 12, "O": 13, "C": 14, "B": 15, "F": 16, "Z": 17, "S": 18}.items():
        w = pixele(czesc("mix1_ui", nr), 12.7, 14)
        g[z] = barwy(w, dict(W=(16, 4), J=(16, 3), M=(16, 6), C=(w.shape[1] - 2, 6), D=(16, 9)))
    for z, nr in {"G": 2, "B": 3, "P": 4, "Z": 7, "S": 8}.items():
        a = czesc("mix1_ui", nr)
        sr = lambda x, y: tuple(int(v) for v in np.median(a[y - 3:y + 3, x - 3:x + 3, :3].reshape(-1, 3), 0))
        k[z] = dict(W=sr(300, 46), J=sr(177, 85), M=sr(270, 75), C=sr(163, 80), D=sr(300, 113), g1=sr(48, 75), g2=sr(90, 75))
    return g, k


# ---------------------------------------------------------------- części
def wypustki(c, od, do, krok, szer, p, srodkiem=True):
    """Rząd wypustek na dwóch górnych rzędach korpusu."""
    ile = max(1, int((do - od - szer) // krok) + 1)
    x0 = od + ((do - od) - ((ile - 1) * krok + szer)) // 2 if srodkiem else od
    for i in range(ile):
        x = x0 + i * krok
        c.pole(x, 0, szer - 1, 1, p["W"])
        c.pole(x + szer - 1, 0, 1, 1, p["J"])
        c.pole(x, 1, szer, 1, p["C"])
        c.pole(x, 1, 1, 1, p["M"])
        c.pole(x + szer - 1, 1, 1, 1, p["D"])


def guzik(p, szer, wys):
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 3, w - 3, 7, 3, p)
    dol = 1 if wys < 13 else 2  # rząd dolnych klocków
    c.pole(1, 2, w - 2, 1, p["J"])
    c.pole(0, 3, w, h - 5 - dol, p["M"])
    c.pole(0, 3, w, 1, p["W"])
    c.pole(0, 3, 1, 1, p["J"])
    c.pole(-1, 3, 1, 1, p["J"])
    sr = h - 6 - dol  # rzędy gładkiego środka
    c.pole(1, 4, 1, sr, p["J"])
    c.pole(2, 4, 1, 1, p["W"])
    c.pole(3, 4, 2, 1, p["J"])
    c.pole(-1, 4, 1, sr, p["C"])
    y = 4 + sr
    c.pole(0, y, w, 1, p["D"])
    c.pole(0, y + 1, w, dol, p["M"])
    c.pole(0, y + 1, 1, dol, p["C"])
    c.pole(-1, y + 1, 1, dol, p["C"])
    if w > 14:
        for x in szwy(0, w, 12):
            c.pole(x, y + 1, 1, dol, p["C"])
    c.pole(1, -1, w - 2, 1, p["D"])
    if dol == 2:
        c.dziura(0, h - 2, 1, 1)
        c.dziura(w - 1, h - 2, 1, 1)
    return obrys(c.a)


def karta(p, szer, wys):
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 4, w - 4, 12, 4, p)
    c.pole(1, 2, w - 2, h - 2, p["M"])
    c.pole(0, 3, w, h - 5, p["M"])
    c.pole(1, 2, w - 2, 1, p["W"])
    c.pole(0, 3, 1, h - 5, p["C"])
    yd = h - 5  # spoina między dużym i małym rzędem klocków
    g = wys - 5  # gniazdo na ikonę
    c.pole(g + 2, 3, 1, h - 4, p["C"])
    c.pole(g + 3, yd, w - g - 3, 1, p["D"])
    for x in [g + 2] + szwy(g + 2, w, 19):
        if x != g + 2:
            c.pole(x, 3, 1, yd - 3, p["C"])
        c.pole(x + 1, 3, 1, yd - 3, p["J"])
        c.pole(x + 2, 3, 2, 1, p["J"])
    for x in szwy(g - 6, w + 8, 19)[1:]:
        c.pole(x, yd + 1, 1, 3, p["C"])
    c.pole(-1, 3, 1, h - 5, p["C"])
    c.pole(1, -1, w - 2, 1, p["D"])
    c.pole(0, -2, 1, 1, p["D"])
    c.pole(-1, -2, 1, 1, p["D"])
    c.pole(2, 3, g - 1, h - 6, p["g1"])
    c.pole(3, 4, g - 3, h - 7, p["g2"])
    c.pole(3, h - 3, g - 3, 1, p["J"])
    return obrys(c.a)


def tablica(p, szer, wys, srodek=GRANAT, wneka=WNEKA, wyp=True, dziura=False):
    """Rama z klocków i ciemne (albo jasne) pole; p: W, J, C, D. dziura: środek przezroczysty, barwę podkłada kod."""
    g = 2 if wyp else 0
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    if wyp:
        wypustki(c, 5, w - 5, 11, 4, dict(p, M=p["C"]))
    c.pole(1, g, w - 2, h - g, p["J"])
    c.pole(0, g + 1, w, h - g - 3, p["J"])
    c.pole(1, g, w - 2, 1, p["W"])
    c.pole(2, g + 2, w - 4, h - g - 5, wneka)
    c.pole(3, g + 3, w - 6, h - g - 7 if wneka == WNEKA else h - g - 6, srodek)
    for x in szwy(2, w - 2, 11):
        c.pole(x, g, 1, 2, p["C"])
    c.pole(2, h - 3, w - 4, 1, p["W"])
    c.pole(1, h - 1, w - 2, 1, p["C"])
    for x in szwy(-4, w + 4, 11):
        if 2 < x < w - 3:
            c.pole(x, h - 3, 1, 3, p["C"])
            c.pole(x, h - 1, 1, 1, p["D"])
    sr = (g + h) // 2 - 1
    if h - g > 9:
        c.pole(0, sr, 2, 1, p["C"])
        c.pole(-2, sr, 2, 1, p["C"])
    c.pole(0, h - 3, 1, 1, p["C"])
    c.pole(-1, h - 3, 1, 1, p["C"])
    w = obrys(c.a)
    if dziura:
        w[g + 4:h - 2, 4:-4] = 0
    return w


FIOLET = dict(W=(209, 138, 250), J=(188, 108, 245), M=(160, 73, 229), C=(113, 35, 190), D=(68, 18, 120))  # barwa ram na arkuszu
ZLOTA = dict(W=(255, 242, 158), J=(255, 220, 92), M=(255, 194, 36), C=(224, 138, 14), D=(134, 70, 8))  # w grze wszystkie ramy są złote (Paweł, 25.12.2026)
KREMOWA = dict(W=BIEL, J=KREM, M=KREM, C=(222, 192, 168), D=(193, 162, 142))


def okno(szer, wys):
    f, k = ZLOTA, KREMOWA
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 7, w - 7, 15, 6, dict(f, M=f["J"], J=f["J"]))
    # złota rama: korpus ze ściętymi rogami
    c.pole(2, 3 - 1, w - 4, h - 2, f["M"])
    c.pole(1, 3, w - 2, h - 5, f["M"])
    c.pole(0, 4, w, h - 7, f["M"])
    c.pole(2, 2, w - 4, 1, f["W"])
    c.pole(2, h - 2, w - 4, 2, f["C"])
    # klocki góry i dołu
    for y, gr, cien in ((2, 4, False), (h - 6, 6, True)):
        for x in szwy(5, w - 5, 16):
            c.pole(x, y, 1, gr, f["D"])
            c.pole(x + 1, y + 1, 1, 2, f["W"])
            c.pole(x + 2, y + 1, 1, 1, f["J"])
        if cien:
            c.pole(5, y, w - 10, 1, f["W"])
            for x in szwy(5, w - 5, 16):
                c.pole(x, y, 1, gr, f["D"])
        else:
            c.pole(5, y + 3, w - 10, 1, f["C"])
    # klocki boków
    ys = [10] + szwy(10, h - 9, 10) + [h - 9]
    for x in (0, w - 5):
        c.pole(x, 4, 1, h - 8, f["J"])
        c.pole(x + 4, 6, 1, h - 12, f["C"])
        for y0, y1 in zip(ys, ys[1:]):
            c.pole(x, y0 + 1, 4, 1, f["W"])
            c.pole(x, y0 + 2, 2, 1, f["W"])
            c.pole(x, y0 + 3, 1, 1, f["W"])
            c.pole(x, y1 - 1, 5, 1, f["C"])
        for y in ys:
            c.pole(x, y, 5, 1, f["D"])
    for x, y in ((2, 3), (1, 4), (0, 5)):  # światło na ściętym rogu z lewej
        c.pole(x, y, 2, 1, f["W"])
    c.pole(w - 3, 3, 1, 1, f["W"])
    # kremowa rama i środek
    c.pole(5, 6, w - 10, h - 12, f["D"])
    c.pole(6, 6, w - 12, h - 12, k["J"])
    c.pole(6, 6, w - 12, 1, k["W"])
    c.pole(6, h - 7, w - 12, 1, k["C"])
    c.pole(7, 9, w - 14, 1, k["C"])
    for x in szwy(6, w - 6, 15):
        c.pole(x, 6, 1, 4, k["C"])
        c.pole(x, h - 10, 1, 4, k["C"])
    for y in szwy(10, h - 10, 9):
        c.pole(6, y, 3, 1, k["C"])
        c.pole(w - 9, y, 3, 1, k["C"])
    c.pole(9, 10, w - 18, h - 20, WNEKA)
    c.pole(10, 11, w - 20, h - 21, GRANAT)
    return obrys(c.a)


def kafel(p, szer, wys, pusty=None):
    """Kafelek ze ściętymi rogami; pusty: barwa środka albo "dziura" (sama obwódka)."""
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    r = 2 if min(w, h) > 14 else 1
    c.pole(r, 0, w - 2 * r, h, p["M"])
    c.pole(0, r, w, h - 2 * r, p["M"])
    if pusty is None:
        c.pole(r, 0, w - 2 * r, 2, p["J"])
        c.pole(0, r, 2, h - 2 * r, p["J"])
        c.pole(r, r, r, 1, p["J"])
        c.pole(0, r, r + 2, 1, p["W"])
        c.pole(r, 0, w - 2 * r, 1, p["W"])
        c.pole(-r, r, r, 1, p["J"])
        c.pole(-2, r + 1, 1, h - 2 * r - 3, p["C"])
        c.pole(r + 1, h - 3, w - 2 * r - 2, 1, p["C"])
        c.pole(r, h - 1, w - 2 * r, 1, p["D"])
        c.pole(0, h - r - 1, r, 1, p["D"])
        c.pole(-r, h - r - 1, r, 1, p["D"])
        return obrys(c.a)
    g = 2
    c.pole(r, 0, w - 2 * r, 1, p["W"])
    c.pole(0, r, 1, h - 2 * r, p["J"])
    c.pole(r, h - 1, w - 2 * r, 1, p["C"])
    c.pole(0, h - r - 1, r, 1, p["C"])
    c.pole(-r, h - r - 1, r, 1, p["C"])
    c.pole(-1, r, 1, h - 2 * r - 1, p["C"])
    dz = pusty == "dziura"
    if dz:  # ciemna linia także od środka
        c.pole(g + r - 1, g, w - 2 * (g + r - 1), h - 2 * g, N)
        c.pole(g, g + r - 1, w - 2 * g, h - 2 * (g + r - 1), N)
        c.dziura(g + r, g + 1, w - 2 * (g + r), h - 2 * g - 2)
        c.dziura(g + 1, g + r, w - 2 * g - 2, h - 2 * (g + r))
    else:
        c.pole(g + r - 1, g, w - 2 * (g + r - 1), h - 2 * g, WNEKA)
        c.pole(g, g + r - 1, w - 2 * g, h - 2 * (g + r - 1), WNEKA)
        c.pole(g + r - 1, g + 1, w - 2 * (g + r - 1), h - 2 * g - 1, pusty)
        c.pole(g + 1, g + r, w - 2 * g - 2, h - 2 * (g + r) + 1, pusty)
    return obrys(c.a)


def plyta(p, szer, wys):  # gładkie pole z dwóch rzędów klocków, na tekst (barwa z nieaktywnej zakładki)
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    c.pole(1, 0, w - 2, h, p["M"])
    c.pole(0, 1, w, h - 2, p["M"])
    c.pole(1, 0, w - 2, 1, p["J"])
    c.pole(0, 1, 1, h - 2, p["J"])
    c.pole(-1, 1, 1, h - 2, p["C"])
    c.pole(1, -1, w - 2, 1, p["C"])
    return obrys(c.a)


def pasek(p, szer, wys):  # rama paska postępu bez prawego końca albo cała; środek wypełnia się osobnym obrazkiem
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    c.pole(1, 0, w - 2, h, p["M"])
    c.pole(0, 1, w, h - 2, p["M"])
    c.pole(1, 0, w - 2, 1, p["W"])
    c.pole(1, h - 1, w - 2, 1, p["C"])
    c.pole(1, 1, w - 2, h - 2, WNEKA)
    c.pole(1, 2, w - 2, h - 3, GRANAT)
    for i, x in enumerate(szwy(1, w - 1, 12)):
        c.pole(x, 0, 1, 1, p["J"])
        c.pole(min(w - 2, x + 5), h - 1, 1, 1, p["D"])
    return obrys(c.a)


def wypelnienie(p, szer, wys):
    c = Plotno(szer, wys)
    c.pole(0, 0, szer, wys, p["M"])
    c.pole(0, 0, szer, 1, p["W"])
    c.pole(0, wys - 1, szer, 1, p["C"])
    for x in range(9, szer, 9):
        c.pole(x, 0, 1, wys, p["C"])
        if x + 1 < szer:
            c.pole(x + 1, 1, 1, wys - 2, p["J"])
    c.pole(0, 1, 1, wys - 2, p["J"])
    return c.a


def szczescie(p, szer):  # złoty pasek z gniazdem na ikonę po lewej
    g = 17
    w, h = szer - 2, g - 2
    c = Plotno(w, h)
    b = 13 - 2  # wysokość samego paska
    y = (h - b) // 2
    c.pole(8, y, w - 9, b, p["M"])
    c.pole(8, y + 1, w - 8, b - 2, p["M"])
    c.pole(8, y, w - 9, 1, p["W"])
    c.pole(8, y + b - 1, w - 9, 1, p["D"])
    c.pole(8, y + b - 2, w - 9, 1, p["J"])
    c.pole(g - 1, y + 2, w - g - 1, b - 4, WNEKA)
    c.pole(g - 1, y + 3, w - g - 1, b - 5, GRANAT)
    for x in szwy(g, w - 1, 11):
        c.pole(x, y, 1, 2, p["C"])
        c.pole(x - 5, y + b - 2, 1, 1, p["C"])
    k = kafel(dict(p, J=p["J"]), g, g, (96, 58, 4))[1:-1, 1:-1]
    m = k[..., 3] > 0
    c.a[:, :g - 2][m] = k[m]
    return obrys(c.a)


def zakladka(nr, p, na_zloto=False):  # wprost z arkusza, na szerokość 37; na_zloto: fioletowe tony arkusza na złote
    w = pixele(czesc("mix1_ui", nr), p, 14)
    if na_zloto:
        tony = np.array([FIOLET[z] for z in "WJMC"], int)
        m = (w[..., 3] > 0) & (w[..., :3].astype(int).sum(-1) > 230)
        w[m, :3] = np.array([ZLOTA[z] for z in "WJMC"], np.uint8)[np.abs(w[m][:, None, :3].astype(int) - tony).sum(-1).argmin(1)]
    return w


# ---------------------------------------------------------------- przyciski kwadratowe, klawisz, znaczek, obręcze
ZNAKI = {  # białe znaki z arkusza, przepisane piksel po pikselu; na czerwonym X zamiast plusa
    "BtnClose": ("C", 31, "ww.....ww www...www .www.www. ..wwwww.. ...www... ..wwwww.. .www.www. www...www ww.....ww"),
    "BtnHome": ("O", 32, "....w.... ...www... ..wwwww.. .wwwwwww. wwwwwwwww .wwwwwww. .www.www. .ww...ww. .ww...ww."),
    "BtnNext": ("G", 35, "....w.... ....ww... ....www.. wwwwwwww. wwwwwwwww wwwwwwww. ....www.. ....ww... ....w...."),
    "BtnBack": ("S", 36, "....w.... ...ww.... ..www.... .wwwwwwww wwwwwwwww .wwwwwwww ..www.... ...ww.... ....w...."),
}


# Znaki nazw skilli piksel po pikselu: 24 rzędy po 24 bity. Kształt z Noto Sans CJK (licencja OFL), 2 piksele na kreskę.
ZNAKI_JP = {
    "音": "0000000000000018000018001ffff81ffff80381c00181c001818001c3803ffffc3ffffc00000007ffe007ffe006006006006007ffe007ffe006006006006007ffe007ffe0060060",
    "速": "0000000000000003003003003c07001efffc0ffffc060300007ff8007ff80063183e63187e7ff80e7ff8060f80061fc0063b6006733807e31c0fc30c1f830079fffe30fffc000000",
    "破": "0000000000000001803f81803fc1803f81800c3ffc0c3ffc0c318c1831981f31983fbff83fbff879bc1879bc1839b63019b77019b3e019b1e01ff1c01fe3f0186f7c18fc1c004804",
    "砕": "0000000000000003003fc3007fe7003ffff00c3ff00c06300c06301c0e361f8c361fdc3e39f99c38e18038c18078fffc38fffe18fffc19c1801fc1801f8180180180080180000180",
    "銀": "000000000000020000070ff80d8ff80ccc08186c08302ff87fcff81fcc08020c08020c083feff83fcd80020c80124ccc124cf812cc701a8c60020c3007edf83fbfdc303c0e000000",
    "河": "0000000000000000003800001ffffe07fffe020018000018007f18307f187c7f181e6318046318006318006318027f18077f180660180c60181c00181800183803383003f80003e0",
    "毛": "0000000000000000000003e0003fe007fe003ff000187000007010007ff80fffe03ff0001870000070040077fc03fffc3ffc003e700000700400700e00700e003ffc003ffc000000",
    "糸": "00000000000000200000700000e00001c1c00b83801f07000f0e0003dc0001f9c000f0e001e0703ffff83ffffc00180e0018840319c00718e00e18701c183838181c30180c001800",
    "零": "0000000000000000000ffff00ffff00018003ffffc30180c37dbec37dbec00180007dbe0007e0000e7000381e01eff7c38000c0fffe00fffe00020600020600021e0002000002000",
    "時": "0000000000000001800001803f81803fbffc31bffc31818031818031fffe3ffffe3f807031803031fffc31fffe31fffc3198303f9c303f8c30300e303006300000300003f00001e0",
    "逆": "0000000000000020303030303838601c18e00ffffc05fffc0003000063180063183c63187e63180e67180e7ff80e7ff80e67180e06000e0e000e3c003fb8007bfffe30fffc000000",
    "転": "000000000000030000030000070ffc3ffffc3ff0000300003ff0003ff0003330003ffffe3ffffe3333803373803ff3000703300303187ff7187ff60c03067c031ffe031fce030004",
    "九": "00000000000000400000e00000e00000e00000e00000e0003fff803fff8000e18000c18000c18000c18001c18001c1800181800381800301840701860e01863c01fe7800fc200030",
    "生": "0000000000000018000318000718000618000618000ffff80ffff81c18003818003018000018000ffff00ffff807fff00018000018000018000018000018003ffffc3ffffc000000",
    "烈": "0000000000000000003ff8183fff180703180603180ff3180ff3181c33183e631837e31803c31801c3180382180700181e00f83800f82800300cc6381ce71818631c38630e104004",
    "火": "0000000000000000000018000018000018000018000618180618180e18380c18300c18701c3860383cc0103c00007e0000660000e70001c3800381c00f00f03e007c38001c000000",
    "墨": "0000000000000000000ffff00c18300c18300ffff00c18300ffff00018000ffff00ffff00018003ffffc0c46200cc63018431830580c0ffff00ffff00018003ffffc3ffffc000000",
    "龍": "0000000000000202000306003fe7fc3ff7fc08460008c7f80cc7f83ff0083ff0080007f81fe6001fe6001067f81fe6001867f81867f81fe6001867f810660410660611e7fc108000",
    "一": "0000000000000000000000000000000000000000000000000000000000000000000000007ffffe7ffffe000000000000000000000000000000000000000000000000000000000000",
    "閃": "0000000000000000001fe7fc3fe7fc38661c3fe7fc3fe7fc38661c38661c3fe7fc3fe7fc38181c38181c38381c38381c383c1c387e1c38e71c39c39c3f81dc3a00dc3800f81000f0",
}


def znak_jp(bity):  # biały, do barwienia: jasna góra kreski, ciemniejszy spód jak na klocku
    m = np.array([[int(bity[j * 6:j * 6 + 6], 16) >> (23 - i) & 1 for i in range(24)] for j in range(24)], bool)
    w = np.zeros((24, 24, 4), np.uint8)
    w[m] = (244, 244, 244, 255)
    w[m & ~np.roll(m, 1, 0)] = (255, 255, 255, 255)
    w[m & ~np.roll(m, -1, 0)] = (204, 204, 204, 255)
    return obrys(w)


def zarowka():  # zapalona: kostka z jasną obwódką; zgaszona to `kostka` w polu tej samej wielkości
    w = np.zeros((9, 9, 4), np.uint8)
    w[0:9, 1:8] = w[1:8, 0:9] = (166, 166, 166, 255)
    w[1:8, 1:8] = (214, 214, 214, 255)
    w[2:7, 2:7] = (255, 255, 255, 255)
    return w


def kostka_mala():
    w = np.zeros((3, 3, 4), np.uint8)
    w[:] = (216, 216, 216, 255)
    w[0, :2] = w[1, 0] = (255, 255, 255, 255)
    w[2, 1:] = w[1, 2] = (156, 156, 156, 255)
    return obrys(w)


def promien(dl=170, gr=21):  # klin ze schodków, trzy stopnie krycia
    w = np.zeros((gr, dl, 4), np.uint8)
    ile = (gr - 1) // 2
    for k in range(ile):
        x0, x1 = dl * k // ile, dl * (k + 1) // ile
        w[gr // 2 - k:gr // 2 + k + 1, x0:x1] = (255, 255, 255, (255, 170, 85)[min(2, k * 3 // ile)])
    return w


def polysk(szer=10, wys=47, stopien=4):  # ukośne pasmo ze schodków
    ile = -(-wys // stopien)
    w = np.zeros((wys, szer + 3 * (ile - 1), 4), np.uint8)
    for k in range(ile):
        x = 3 * (ile - 1 - k)
        w[k * stopien:(k + 1) * stopien, x:x + szer] = (255, 255, 255, 255)
    return w


def kwadraty(g):
    o = {}
    for nazwa, (z, nr, znak) in ZNAKI.items():
        a = czesc("mix1_ui", nr)
        sr = tuple(int(v) for v in np.median(a[36:150, 34:46, :3].reshape(-1, 3), 0))  # czerwień, pomarańcz… są tu ciemniejsze niż na długich przyciskach
        w = kafel(dict(g[z], M=sr), 17, 17)
        o[nazwa] = w
        for j, l in enumerate(znak.split()):
            for i, q in enumerate(l):
                if q == "w":
                    w[3 + j, 4 + i] = (*BIEL, 255)
    return o


# ---------------------------------------------------------------- ikony
IKONY = {  # nazwa: (numery części na arkuszu mix2, największy wymiar dużej, małej); 0 = nieużywana
    "moneta": ([4], 28, 15), "monety": ([5], 30, 0), "koniczyna": ([3], 30, 16), "szybkosc": ([6, 7], 0, 17), "plecak": ([1], 32, 0),
    "notes1": ([10], 28, 16), "notes2": ([9], 28, 16), "notes3": ([8], 30, 16), "bramka": ([13], 0, 17), "IconBall": ([12], 26, 14), "kapsula": ([11], 28, 16),
    "ptaszek": ([19], 0, 13), "lapka": ([17], 28, 15), "plotek": ([28], 28, 0), "rekawica": ([23], 28, 15), "puchar": ([24], 28, 0),
    "blyskawica": ([27], 26, 0), "dalej": ([34], 0, 14),
}
ZWIERZ = {"krolik": 2, "kaczka": 4, "lis": 3, "jelen": 1, "jez": 7, "fenek": 6, "skarabeusz": 8, "sfinks": 5, "mis": 12, "chomik": 9, "owca": 11, "smoczek": 10}
# pyszczki: lewe oko (x), góra oczu (y; None: oczy wyszły dobrze), prawe oko (x), środek nosa (x, y). W tej skali oko i uśmiech mają po parę pikseli, więc są postawione równo
PYSZCZKI = {"krolik": (3, 14, 12, 8, 18), "lis": (4, None, 13, 10, 17), "jelen": (5, 14, 13, 10, 18), "jez": (5, None, 14, 10, 19), "fenek": (7, 15, 15, 12, 18),
            "skarabeusz": (3, None, 12, 9, 20), "sfinks": (6, 12, 14, 11, 16), "mis": (5, 9, 13, 10, 13), "chomik": (5, 11, 13, 10, 15), "owca": (5, 11, 12, 9, 15), "smoczek": (2, 11, 10, 7, 15)}
BUTY = [2, 3, 1, 4, 5, 6, 7, 8, 10, 11, 12, 9]
BRAMKI = [1, 2, 3, 6, 5, 4, 9, 7, 8]
SKILLE = {"SkillDzwiek": 1, "SkillKlebek": 5, "SkillCzas": 2, "SkillZycia": 3, "SkillSmok": 4, "SkillZwykly": 6}


def razem(nazwa, nry):  # kilka plam arkusza jako jeden obrazek, bez sąsiadów
    a, ob = arkusz(nazwa), spis(nazwa)
    y0, y1 = min(ob[i - 1][0].start for i in nry), max(ob[i - 1][0].stop for i in nry)
    x0, x1 = min(ob[i - 1][1].start for i in nry), max(ob[i - 1][1].stop for i in nry)
    w = np.zeros((y1 - y0, x1 - x0, 4), np.uint8)
    for i in nry:
        s = ob[i - 1]
        w[s[0].start - y0:s[0].stop - y0, s[1].start - x0:s[1].stop - x0] = np.maximum(w[s[0].start - y0:s[0].stop - y0, s[1].start - x0:s[1].stop - x0], a[s])
    return w


def do(a, bok, ile=18, **k):  # przelicza tak, żeby dłuższy bok miał ok. `bok` pikseli rysunku
    p = max(a.shape[:2]) / bok
    for _ in range(3):  # siatka łapie krawędzie, więc rozmiar trafia dopiero po poprawce
        w = pixele(a, p, ile, **k)
        if max(w.shape[:2]) <= bok:
            break
        p *= max(w.shape[:2]) / bok * 1.01
    return w


def kop(bok, klocki):  # but siły, a za czubkiem rozbłysk z klocków: wysokość środka i promień
    a = czesc("mix2_ikony", 2)
    r, g, b = [a[..., i].astype(int) for i in range(3)]
    zar = (r > 190) & (g > 95) & (b < 110) & (r - b > 110)  # rozbłysk z arkusza jest kolczasty, więc odpada
    but = (a[..., 3] > 128) & ~zar & ((r > 150) | (b > 120))
    l, n = nd.label(nd.binary_opening(but, iterations=2))
    ile = nd.sum(np.ones_like(l), l, range(1, n + 1))
    but = nd.binary_dilation(np.isin(l, [i + 1 for i in range(n) if ile[i] > 700]), iterations=2) & but
    m = nd.binary_closing(np.pad(but, 40), iterations=14)[40:-40, 40:-40]
    m = nd.binary_dilation(m, np.ones((3, 3)), iterations=max(8, round(max(np.ptp(np.where(m)[1]), 1) / bok)))
    a[..., 3] = np.where(m, 255, 0)
    a[m & (zar | (~but & (r + g + b > 200)))] = (*N, 255)
    ys, xs = np.where(m)
    w = do(a[ys.min():ys.max() + 1, xs.min():xs.max() + 1], bok)
    h, s = w.shape[:2]
    cy, r = klocki
    o = np.zeros((h + 2 * r, s + r + 2, 4), np.uint8)
    m = np.zeros(o.shape[:2], bool)
    y, x, g, q = r + cy, s - 2, max(1, r // 4), round(r * .62)
    for a, b, c, d in ((-r, r, -g, g), (-g, g, -r, r), (-q, q, -q, q), (-r + 1, -q, -r + 1, -q), (-r + 1, -q, q, r - 1), (q, r - 1, -r + 1, -q), (q, r - 1, q, r - 1)):
        m[y + a:y + b + 1, x + c:x + d + 1] = True
    o[m] = (255, 128, 20, 255)
    o[nd.binary_erosion(m, np.ones((3, 3)))] = (255, 206, 44, 255)
    o = obrys(o)
    d = o[r + 1:r + 1 + h, 1:1 + s]
    d[w[..., 3] > 0] = w[w[..., 3] > 0]
    return przytnij(o)


def bramka(nr, bok):  # siatka bramki jest za drobna na ikonę, więc w otworze rysuje się od nowa, równo co cztery piksele
    a = czesc("mix7_bramki", nr)
    zar = (a[..., 0] > 240) & (a[..., 1] > 195) & (a[..., 2] > 110) if nr == 8 else np.zeros(a.shape[:2], bool)
    l, n = nd.label((a[..., 3] <= 128) | zar)
    brzeg = set(np.unique(np.concatenate([l[0], l[-1], l[:, 0], l[:, -1]])))
    ile = np.bincount(l.ravel())
    dz = np.isin(l, [i for i in range(1, n + 1) if i not in brzeg and ile[i] > 60])
    otwor = nd.binary_closing(np.pad(dz, 40), iterations=11)[40:-40, 40:-40]
    sznur = np.median(a[otwor & ~nd.binary_dilation(dz, iterations=2) & (a[..., 3] > 200)][:, :3], 0).astype(int)
    p = max(a.shape[:2]) / bok
    a[..., 3] = np.where(otwor, 255, a[..., 3])
    w, x, y = pixele(a, p, 20, utnij=False)
    m = np.array([[otwor[y[j]:y[j + 1], x[i]:x[i + 1]].mean() > 0.4 for i in range(len(x) - 1)] for j in range(len(y) - 1)])
    j0, i0 = [int(q.min()) for q in np.where(m)]
    for j, i in zip(*np.where(m)):
        w[j, i] = (*sznur, 255) if (j - j0) % 4 == 3 or (i - i0) % 4 == 3 else 0
    if nr == 8:  # smocza: żar bez dziur, a kratka równa i dopiero pod głową smoka
        for j, i in zip(*np.where(m)):
            w[j, i] = (222, 98, 20, 255)
        g, d, l, pr = (12, 23, 15, 31) if bok > 30 else (7, 12, 8, 17)
        for j in range(g, d):
            for i in range(l, pr):
                kr = bok > 30 and ((j - g) % 4 == 3 or (i - l) % 4 == 3)
                w[j, i] = (240, 128, 28, 255) if kr else (255, 176, 60, 255) if j > g else (214, 100, 24, 255)
    return przytnij(w)


def domknij(w):  # jasny piksel na brzegu dostaje brakujący obrys
    w = np.pad(w, ((1, 1), (1, 1), (0, 0)))
    m = w[..., 3] > 0
    jasny = m & (w[..., :3].astype(int).sum(-1) > 230)
    w[nd.binary_dilation(jasny) & ~m] = (*N, 255)
    return przytnij(w)


def zwierzak(n):
    w = do(czesc("mix5_zwierzaki", ZWIERZ[n]), 33, 20)
    if n in PYSZCZKI:
        lx, oy, px, nx, ny = PYSZCZKI[n]
        ciemny = lambda q: q[..., :3].astype(int).sum(-1) < 330
        def zetrzyj(x0, x1, y0, y1, biel):
            for y in range(y0, y1):
                r = w[y, max(0, x0 - 2):x1 + 2]
                j = r[~ciemny(r) & (r[:, 3] > 0) & (r[:, :3].min(-1) < 240)]
                u, ile = np.unique(j, axis=0, return_counts=True)
                q = w[y, x0:x1]
                q[ciemny(q) | (biel & (q[:, :3].min(-1) > 205))] = u[ile.argmax()]
        czern = (*(44, 18, 40), 255)
        if oy is not None:
            zetrzyj(lx - 1, px + 4, oy - 1, oy + 5, n not in ("krolik", "owca"))
            for x in (lx, px):
                w[oy:oy + 4, x:x + 3] = czern
                w[oy + 1, x:x + 2] = (*BIEL, 255)
        zetrzyj(nx - 3, nx + 4, max(ny, (oy or 0) + 4), ny + 4, False)
        for j, l in enumerate(("..#..", "#.#.#", ".#.#.")):
            for i, q in enumerate(l):
                if q == "#":
                    w[ny + j, nx - 2 + i] = czern
    return domknij(w)


def rys(wiersze, k, tlo=None):  # rysunek z liter: jedna litera = jeden piksel; kropka = tło
    w = np.zeros((len(wiersze), len(wiersze[0]), 4), np.uint8)
    for j, l in enumerate(wiersze):
        assert len(l) == len(wiersze[0]), (j, l)
        for i, q in enumerate(l):
            if q in k or tlo:
                w[j, i] = (*k.get(q, tlo), 255)
    return w


LAPKA = ["..##.##..", "..##.##..", "##.....##", "##.###.##", "..#####..", "..#####..", "..#####.."]
# Małe znaki skilli i piłka: w tej skali wycinek z arkusza to plama, więc są narysowane piksel po pikselu.
MALE = {
    "SkillDzwiek": ((46, 16, 92), {"c": (92, 232, 255), "m": (255, 84, 232), "w": BIEL, "k": (44, 36, 60)}, [
        "...ccccccc...", "..c.......c..", ".c..mmmmm..c.", "c..m.www.m..c", "c.m.wwwww.m.c", "c.mwwkkkwwm.c", "c.mwwkkkwwm.c",
        "c.mwwwkwwwm.c", "c.m.wwwww.m.c", "c..m.www.m..c", ".c..mmmmm..c.", "..c.......c..", "...ccccccc..."]),
    "SkillKlebek": ((46, 16, 92), {"p": (255, 72, 200), "l": (255, 164, 232), "d": (176, 28, 190)}, [
        "....pplpp....", "..plppplppd..", ".plpppplpppd.", ".lppppplpppd.", "lppppplpplll.", "pppplllllpppd", "ppllpppplpppd",
        "llpppppplppdd", ".pppppplpppd.", ".dppppplppdd.", "..ddpplpddd..", "....ddddd...p", "ppppppppppppp"]),
    "SkillCzas": ((8, 74, 96), {"g": (255, 196, 40), "j": (255, 232, 130), "c": (255, 246, 220), "b": (96, 42, 20), "d": (206, 128, 16)}, [
        ".....jgd.....", "...jjggggd...", "..jgcccccgd..", ".jgcccbcccgd.", ".gccccbccccg.", "jgccccbccccgd", "gcccccbcccccd",
        "ggcccccbbccgd", ".gcccccccccd.", ".ggcccccccgd.", "..ggcccccgd..", "...gggggdd...", "............."]),
    "SkillZycia": ((92, 8, 34), {"o": (255, 120, 24), "y": (255, 216, 56), "r": (128, 14, 24)}, [
        "...o.....o...", "...oo...oo.o.", ".o.ooo.ooo.o.", ".ooyyyoyyyoo.", "ooyrryyyrryoo", "oyyrryyyrryyo", "yrryyyyyyyrry",
        "yrryyrrryyrry", "oyyyrrrrryyyo", "ooyyrrrrryyoo", ".oyyrrrrryyo.", "..oyyyyyyyo..", "...ooooooo..."]),
    "SkillSmok": ((250, 232, 206), {"k": (30, 26, 40), "s": (112, 106, 142), "R": (255, 48, 40), "w": BIEL, "r": (206, 20, 30)}, [
        ".......s...s.", "......sk..sk.", ".....skk.skk.", "...sssskkkk..", "..skkkkkkkksk", ".skkRRkkkkkk.", "skkkkRkkkkkks",
        "kkkkkkkskkkk.", "kkwkwkksskkks", ".rrrrrkkskkk.", ".wkwkkk.skkks", "..kkkk..skkk.", ".......skkkks"]),
}


def maly_skill(n):  # znak 13 × 13 w ramce barwy kafla
    a = czesc("mix3_skille", SKILLE[n])
    h, w = a.shape[:2]
    rama = np.median(a[int(h * .083):int(h * .095), int(w * .3):int(w * .7), :3].reshape(-1, 3), 0)
    tlo, k, ks = MALE[n]
    p = dict(W=np.minimum(255, rama * 1.25), J=np.minimum(255, rama * 1.12), M=rama, C=rama * 0.8, D=rama * 0.6)
    c = Plotno(17, 17)
    c.pole(1, 0, 15, 17, p["M"])
    c.pole(0, 1, 17, 15, p["M"])
    c.pole(1, 0, 15, 1, p["W"])
    c.pole(0, 1, 1, 15, p["J"])
    c.pole(-1, 1, 1, 15, p["C"])
    c.pole(1, -1, 15, 1, p["D"])
    c.a[2:-2, 2:-2] = rys(ks, k, tlo)
    return obrys(c.a)


# obraz skilla w obręczy przycisku strzału: numer obręczy (jak OBRECZE w Hud.luau), środek i szerokość wycinka w ułamkach kafla
OKRAGLE = {"SkillZwykly": (1, .64, .46, .74), "SkillDzwiek": (1, .50, .50, .90), "SkillKlebek": (2, .50, .47, .86), "SkillCzas": (2, .42, .52, .88), "SkillZycia": (3, .50, .48, .92), "SkillSmok": (3, .50, .46, .96)}


def otwor(w):  # wnętrze obręczy (bez gwiazdek) w połówkach jej pikseli: pole 54 × 42, środek w poziomie ten sam, w pionie 4 jednostki niżej
    s = w.shape[1]
    c = (w[..., 3] > 0) & (w[..., :3].astype(int).sum(-1) < 190)
    c = nd.binary_opening(np.pad(c, 1), np.ones((3, 3)))[1:-1, 1:-1]
    l, _ = nd.label(c)
    c = (l == l[13, s // 2]).repeat(2, 0).repeat(2, 1)
    return c[12:54, s - 27:s + 27]


def okragly(n, obrecz):
    a = czesc("mix3_skille", SKILLE[n])
    h, w = a.shape[:2]
    _, x, y, s = OKRAGLE[n]
    dziura = otwor(obrecz)
    dy, dx = dziura.shape
    b = a[int(h * .125):int(h * .875), int(w * .125):int(w * .875), :3]
    tlo = np.median(np.concatenate([b[:, 4], b[:, -4]]), 0) if n != "SkillZwykly" else (38, 146, 255)
    o = np.zeros((h * 2, w * 2, 4), np.uint8)
    o[:] = (*[int(v) for v in tlo], 255)
    y0, x0 = h // 2 + int(h * .125), w // 2 + int(w * .125)
    o[y0:y0 + b.shape[0], x0:x0 + b.shape[1], :3] = b
    sw, sh = s * w, s * w * dy / dx
    q = o[int(h / 2 + y * h - sh / 2):, int(w / 2 + x * w - sw / 2):][:int(sh), :int(sw)]
    q = pixele(q, sw / dx, 22, utnij=False)[0]
    q = np.pad(q, ((0, max(0, dy - q.shape[0])), (0, max(0, dx - q.shape[1])), (0, 0)), "edge")
    y, x = (q.shape[0] - dy) // 2, (q.shape[1] - dx) // 2
    q = q[y:y + dy, x:x + dx].copy()
    q[~dziura] = 0
    q[dziura & ~nd.binary_erosion(dziura)] = (*N, 255)
    return q


def moneta_mala():
    szer = [5, 3, 2, 1, 1, 0, 0, 0, 0, 0, 1, 1, 2, 3, 5]
    w = np.zeros((15, 15, 4), np.uint8)
    for j, x in enumerate(szer):
        w[j, x:15 - x] = (255, 204, 28, 255)
        w[j, x] = (255, 236, 130, 255)
        w[j, 14 - x] = (232, 142, 8, 255)
    w[0, 5:10], w[14, 5:10], w[1, 3:12], w[13, 3:12] = (255, 236, 130, 255), (206, 112, 4, 255), (255, 236, 130, 255), (232, 142, 8, 255)
    pole = [4, 3, 2, 2, 2, 2, 2, 2, 2, 3, 4]
    for j, x in enumerate(pole):
        w[2 + j, x:15 - x] = (146, 70, 8, 255)
    l = rys(LAPKA, {"#": (255, 232, 96)})
    w[4:11, 3:12][l[..., 3] > 0] = l[l[..., 3] > 0]
    return obrys(w)


def plecak(w):  # łapka na klapie narysowana od nowa
    w = w.copy()
    w[8:15, 6:20] = w[9, 7]
    l = rys(LAPKA, {"#": BIEL})
    w[8:15, 9:18][l[..., 3] > 0] = l[l[..., 3] > 0]
    return w


PILKA = ["....wkkkw....", "..wwwkkkwww..", ".wwwwwkwwwww.", ".wwwwwwwwwww.", "kkwwwkkkwwwkk", "kkwwkkkkkwwkk", "kwwwkkkkkwwwk", "wwwwwkkkwwwww", "wwwwwwwwwwwww", ".swkkwwwkkws.", ".sskkkwkkkss.", "..sskkwkkss..", "....sssss...."]


def korona(z, d, kam):  # wielkość zwierzaka na kafelku: brązowa BIG, srebrna HUGE, złota COLOSSAL
    ks = ["z....z....z", "zz..zzz..zz", "zzz.zzz.zzz", "zzzzzzzzzzz", "zzkzzkzzkzz", "zzzzzzzzzzz", "ddddddddddd"]
    return obrys(rys(ks, {"z": z, "d": d, "k": kam}))


def wariant(barwa):  # ramka na kafelku 25 × 23; barwa(x, y) → jasny, środek, cień
    w = kafel({k: (255, 255, 255) for k in "WJMCD"}, 25, 23)
    p = w[..., 3] > 0
    c = p & (w[..., :3].sum(-1) > 700)
    g = nd.binary_erosion(c, np.ones((3, 3)), iterations=2)
    lin = g & ~nd.binary_erosion(g, np.ones((3, 3)))
    o = np.zeros_like(w)
    o[p & ~c], o[lin] = (*N, 255), (*N, 255)
    for y, x in zip(*np.where(c & ~g)):
        o[y, x] = (*barwa(x, y)[0 if y < 2 or x < 2 else 2 if y > 20 or x > 22 else 1], 255)
    return o


TECZA = [(240, 72, 84), (255, 150, 48), (255, 222, 96), (112, 206, 60), (62, 178, 252), (180, 96, 244)]


def strzalka():  # w dół, złota: kształt strzałki z zielonego przycisku na arkuszu
    ks = ["....zzzz....", "....zzzz....", "....zzzz....", "....zzzz....", "zzzzzzzzzzzz", ".zzzzzzzzzz.", "..zzzzzzzz..", "...zzzzzz...", "....zzzz....", ".....zz....."]
    w = np.zeros((len(ks), 12, 4), np.uint8)
    for j, l in enumerate(ks):
        zn = [i for i, q in enumerate(l) if q == "z"]
        for i in zn:
            w[j, i] = (*((255, 238, 140) if i == zn[0] or j == 0 else (196, 128, 16) if i == zn[-1] else (255, 204, 40)), 255)
    return obrys(w)


def strzalka2():  # ta sama strzałka na ukos, w prawo i w dół
    w = np.zeros((12, 12, 4), np.uint8)
    for y in range(12):
        for x in range(12):
            trzon, grot = abs(x - y) <= 1 + (x + y > 2) * 0.5 and x + y <= 14, x + y >= 14
            if trzon or grot:
                w[y, x] = (255, 204, 40, 255)
    m = w[..., 3] > 0
    w[m & ~np.roll(np.pad(m, 1), 1, 0)[1:-1, 1:-1]] = (255, 238, 140, 255)
    w[m & ~np.pad(m, 1)[2:, 1:-1]] = (196, 128, 16, 255)
    return obrys(w)


def ikony(obrecze):
    o = {}
    for n, (nry, duza, mala) in IKONY.items():
        a = razem("mix2_ikony", nry)
        if duza:
            o[n] = domknij(do(a, duza))
        if mala:
            o[n + "_m"] = domknij(do(a, mala, 12, srodek=0.7))
    o["moneta_m"], o["plecak"], o["IconBall_m"] = moneta_mala(), plecak(o["plecak"]), obrys(rys(PILKA, {"w": BIEL, "k": (40, 34, 56), "s": (190, 184, 214)}))
    o["kop"] = kop(26, (8, 8))
    o["kop_m"] = kop(14, (4, 5))
    for n in ZWIERZ:
        o[n] = zwierzak(n)
    for i, nr in enumerate(BUTY):
        o["but%02d" % (i + 1)] = domknij(do(czesc("mix6_buty", nr), 34, 20))
    for i, nr in enumerate(BRAMKI):
        o["bramka%02d" % (i + 1)] = bramka(nr, 36)
        o["bramka%02d_m" % (i + 1)] = bramka(nr, 20)  # do małego slotu
    for n, nr in SKILLE.items():
        if n != "SkillZwykly":  # zwykły strzał ma piłkę, z arkusza jest tylko obraz na przycisk (_o)
            o[n] = do(czesc("mix3_skille", nr), 32, 20)
    for n in MALE:
        o[n + "_m"] = maly_skill(n)
    for n in OKRAGLE:
        o[n + "_o"] = okragly(n, obrecze[OKRAGLE[n][0] - 1])
    o["strzalka"], o["strzalka2"] = strzalka(), strzalka2()
    o["big_m"], o["huge_m"], o["colossal_m"] = korona((226, 146, 84), (150, 78, 40), (150, 78, 40)), korona((226, 230, 246), (146, 150, 186), (92, 176, 240)), korona((255, 214, 52), (206, 124, 10), (240, 60, 96))
    return o


# ---------------------------------------------------------------- wszystkie części
GUZIKI = {  # barwa: rozmiary w pikselach rysunku
    "G": "46x11 30x14 38x14 44x14 50x14 66x14 84x14 108x14 50x17", "S": "46x11 30x14 38x14 44x14 50x14 66x14 84x14 108x14 40x17",
    "O": "38x14 44x14 66x14", "C": "38x14 44x14", "B": "34x14 38x14 44x14", "Z": "39x11 38x14 44x14 50x14 66x14",
}


def czesci():
    G, K = palety()
    o = {}
    o["okno_220x108"], o["okno_240x108"] = okno(220, 108), okno(240, 108)
    for z, n in (("G", "Green"), ("B", "Blue"), ("P", "Pink"), ("Z", "Gold")):
        o["karta%s_190x20" % n] = karta(K[z], 190, 20)
        if z != "Z":  # wyższa: karta notatnika
            o["karta%s_190x27" % n] = karta(K[z], 190, 27)
    for z, rozmiary in GUZIKI.items():
        for r in rozmiary.split():
            o["guz%s_%s" % (z, r)] = guzik(G[z], *map(int, r.split("x")))
    ra = dict(ZLOTA)
    for s, h in ((76, 18), (100, 18), (160, 15), (124, 24)):
        o["tablK_%dx%d" % (s, h)] = tablica(KREMOWA, s, h)  # kremowa rama, granat w środku: tytuły
    for s, h in ((100, 18), (124, 24)):  # tablica zwierzaka z kapsuły: złota rama, w środku barwa rzadkości z kodu
        o["tablR_%dx%d" % (s, h)] = tablica(ZLOTA, s, h, dziura=True)
    o["licznik_44x12"] = pasek(ra, 44, 12)
    szary = dict(W=(150, 144, 178), J=(116, 108, 146), M=(86, 78, 116), C=(62, 54, 90), D=(48, 40, 74))
    for s, h in ((80, 73), (134, 23), (68, 14)):
        o["plyta_%dx%d" % (s, h)] = plyta(szary, s, h)
    # kafelek biały, barwę daje ImageColor3
    jasny = dict(W=(255, 255, 255), J=(240, 240, 240), M=(216, 216, 216), C=(156, 156, 156), D=(138, 138, 138))
    o["kafel"] = kafel(jasny, 25, 23)
    ring = np.zeros((27, 29, 4), np.uint8)  # zaznaczenie: jasna ramka wystająca spod kafelka 25 × 23
    ring[1:-1], ring[:, 1:-1] = N + (255,), N + (255,)
    ring[2:-2, 1:-1], ring[1:-1, 2:-2] = (255, 214, 52, 255), (255, 214, 52, 255)  # złota; kremowa jest ramka pada
    o["kafelO"] = ring
    o["war_gold"] = wariant(lambda x, y: ((255, 250, 200), (255, 226, 84), (232, 160, 20)))
    o["war_diamond"] = wariant(lambda x, y: ((240, 255, 255), (134, 236, 255), (52, 160, 232)))
    o["war_rainbow"] = wariant(lambda x, y: (TECZA[(x + y) // 4 % 6],) * 3)
    for b in (14, 18, 22):
        o["slot_%dx%d" % (b, b)], o["slotG_%dx%d" % (b, b)] = kafel(ra, b, b, GRANAT), kafel(KREMOWA, b, b, (186, 106, 14))  # wybrany: jasna rama i bursztynowy środek
    o["ramaB"] = kafel(jasny, 209, 55, "dziura")
    o["kostka"] = kafel(jasny, 7, 7)
    kl6 = Plotno(6, 6)  # klocek bez obrysu, do barwienia: stoją ciasno jeden przy drugim (koło próby)
    kl6.pole(0, 0, 6, 6, (226, 226, 226))
    kl6.pole(0, 0, 6, 1, (255, 255, 255))
    kl6.pole(0, 1, 1, 4, (246, 246, 246))
    kl6.pole(5, 1, 1, 5, (150, 150, 150))
    kl6.pole(0, 5, 6, 1, (150, 150, 150))
    kl6.pole(2, 2, 2, 2, (255, 255, 255))
    o["klocek"] = kl6.a
    # notatnik na ekranie: znaki nazw (zn + numer znaku), żarówka, konfetti, promienie, tabliczka rzadkości
    for c, bity in ZNAKI_JP.items():
        o["zn%x" % ord(c)] = znak_jp(bity)
    o["zarowka"], o["zarowka0"], o["kostkaM"], o["promien"], o["polysk"] = zarowka(), np.pad(kafel(jasny, 7, 7), ((1, 1), (1, 1), (0, 0))), kostka_mala(), promien(), polysk()
    o["plytaB_44x9"] = plyta(dict(J=(255, 255, 255), M=(246, 246, 246), C=(196, 196, 196)), 44, 9)
    # paski: rama (lewy koniec i długi środek) z osobnym prawym końcem, wypełnienie przycina okienko
    w = pasek(ra, 176, 10)
    o["pasek"], o["pasekk"] = w[:, :-4], w[:, -4:]
    for z in "GZ":
        o["wyp" + z] = wypelnienie(G[z], 170, 6)
    o["fart"] = szczescie(G["Z"], 84)
    o["fartZ"] = wypelnienie(G["Z"], 65, 7)
    o["zakl"], o["zakl2"] = wymiar(zakladka(39, 12.5, True), 37, 13), wymiar(zakladka(40, 12.5), 37, 13)
    kl = pixele(czesc("mix1_ui", 37), 12.5, 10)
    o["klawisz"] = kl
    o["klawiszD"] = np.concatenate([kl[:, :7]] + [kl[:, 7:8]] * 14 + [kl[:, 8:]], 1)
    o.update(kwadraty(G))
    for n, nr in (("Slot1", 41), ("Slot2", 43), ("Slot3", 42)):
        o[n] = pixele(czesc("mix1_ui", nr), 12.2, 16)
    return o


# ---------------------------------------------------------------- atlasy
def uloz(rzeczy, od):  # półki: najwyższe najpierw, odstęp 1 piksel rysunku; → [(numer, x, y)], ile atlasów
    miejsca, atlasy, bok = {}, [], 1024 // P
    for n, w in sorted(rzeczy.items(), key=lambda q: (-q[1].shape[0], -q[1].shape[1], q[0])):
        h, s = w.shape[0] + 1, w.shape[1] + 1
        for nr, a in enumerate(atlasy + [None]):
            if a is None:
                a = {"y": 0, "p": []}
                atlasy.append(a)
            p = next((p for p in a["p"] if p[2] >= h and p[2] <= h + 6 and p[0] + s <= bok + 1), None)
            if not p and a["y"] + h <= bok + 1:
                p = [0, a["y"], h]
                a["p"].append(p)
                a["y"] += h
            if p:
                miejsca[n] = (od + nr, p[0], p[1])
                p[0] += s
                break
    return miejsca, len(atlasy)


def duze(w):  # piksel rysunku = 4 × 4; pod przezroczystym ta sama barwa co obrys, żeby kompresja nie zrobiła jasnej obwódki
    w = w.copy()
    w[w[..., 3] == 0] = (*N, 0)
    return w.repeat(P, 0).repeat(P, 1)


def banery():
    """Baner: tło i rzeczy z klocków zostają w pełnej rozdzielczości, bo stoi na nich kotek z arkusza; zapis 1024 × 289 jak dotąd."""
    a = arkusz("mix4_banery")[..., :3]
    for (y0, y1), nazwa in zip(((46, 688), (736, 1380), (1427, 2074), (2121, 2765), (2812, 3458)), ("Dzwiek", "Klebek", "Czas", "Zycia", "Smok")):
        im = a[y0 + 6:y1 - 5, 56:2280].copy()
        if nazwa == "Klebek":  # chmura i nitka kończą się schodkami przed lewym brzegiem, bo dalej baner jest gładki
            for k, x in enumerate((130, 210, 90, 150, 60, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30)):
                im[k * 42:k * 42 + 42, :x] = (43, 15, 82)
        im = Image.fromarray(im)
        sz = im.height * 1024 / 289
        im = im.crop((round(max(0, im.width - sz)), 0, im.width, im.height)).resize((1024, 289), Image.LANCZOS)
        im.save(os.path.join(OUT, "C11BanerMix%s.png" % nazwa))


def zapisz():
    cz = czesci()
    ik = ikony([cz["Slot%d" % i] for i in (1, 2, 3)])
    razem_ = {**cz, **ik}
    miejsca, ile = uloz(razem_, 1)
    plotna = [np.zeros((1024, 1024, 4), np.uint8) for _ in range(ile)]
    for p in plotna:
        p[..., :3] = N
    for n, (nr, x, y) in miejsca.items():
        w = duze(razem_[n])
        plotna[nr - 1][y * P:y * P + w.shape[0], x * P:x * P + w.shape[1]] = w
    for f in os.listdir(OUT):
        if re.match(r"C11UIMix\d+\.png$", f):
            os.remove(os.path.join(OUT, f))
    for i, p in enumerate(plotna):
        yy = np.where((p[..., 3] > 0).any(1))[0][-1] + 1
        wys = next(v for v in (256, 512, 1024) if v >= yy)
        Image.fromarray(p[:wys]).save(os.path.join(OUT, "C11UIMix%d.png" % (i + 1)), optimize=True)
    lin = ["-- Pisze narzedzia/mix/ui.py. Część: { obraz, x, y, szerokość, wysokość, skala }; miary w pikselach pliku = w jednostkach ekranu (piksel rysunku ma 4).",
           "-- skala: 1 = piksel rysunku na 4 jednostki, 0.5 = na 2 jednostki (ikony). nazwa_SZERxWYS: rozmiary w pikselach rysunku, dobiera je Baza.", "return {"]
    for n, w in razem_.items():
        nr, x, y = miejsca[n]
        h, w = w.shape[:2]
        sk = 0.5 if n in ik or n in ("klawisz", "klawiszD") else 1
        lin.append('\t%s = { "UIMix%d", %d, %d, %d, %d, %s },' % (n if re.match(r"^[A-Za-z_]\w*$", n) else '["%s"]' % n, nr, x * P, y * P, w * P, h * P, "0.5" if sk != 1 else "1"))
    lin.append("}\n")
    open(os.path.join(WSP, "Atlas.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(lin))
    p = os.path.join(WSP, "Grafiki.luau")
    # obrazek już wgrany i od tej pory niezmieniony zostaje przy swoim numerze
    rejestr = json.load(open(os.path.join(C11, "assets", "manifest.json"), encoding="utf-8"))["assets"]

    def adres(plik):
        r = rejestr.get(plik, {})
        ten = hashlib.sha256(open(os.path.join(OUT, plik + ".png"), "rb").read()).hexdigest() == r.get("approved_sha256")
        return "rbxassetid://" + (str(r["roblox_image"]) if ten and r.get("roblox_image") else plik)
    lin = ["-- Obrazy interfejsu (rejestr: assets/manifest.json). Co gdzie leży w UIMix: Atlas.luau; oba pliki pisze narzedzia/mix/ui.py.", "return {"]
    for n in ["UIMix%d" % (i + 1) for i in range(ile)]:
        lin.append('\t%s = "%s",' % (n, adres("C11" + n)))
    for b, n in (("czas", "Czas"), ("dzwiek", "Dzwiek"), ("klebek", "Klebek"), ("smok", "Smok"), ("zycia", "Zycia")):
        lin.append('\tbaner_%s = "%s", -- baner skilla w notatniku' % (b, adres("C11BanerMix" + n)))
    lin.append("}\n")
    open(p, "w", encoding="utf-8", newline="\n").write("\n".join(lin))
    print("atlasy: %d, części: %d" % (ile, len(razem_)))
    return razem_


# ---------------------------------------------------------------- plansza dowodowa: wszystkie części z nazwami
def plansza(rzeczy, folder):
    os.makedirs(folder, exist_ok=True)
    f = ImageFont.truetype(os.path.join(C11, "narzedzia", "podglad", "czcionki", "Silkscreen-Regular.ttf"), 10)

    def strona(lista, plik, s, szer=1900, tlo=(74, 92, 132)):
        t = Image.new("RGB", (szer, 6000), tlo)
        d = ImageDraw.Draw(t)
        x = y = h = 8
        h = 0
        for n in lista:
            w = rzeczy[n]
            im = Image.fromarray(w).resize((w.shape[1] * s, w.shape[0] * s), 0)
            pod = "%s %dX%d" % (n.upper(), w.shape[1], w.shape[0])
            b = max(im.width, int(d.textlength(pod, font=f))) + 12
            if x + b > szer:
                x, y, h = 8, y + h + 24, 0
            t.paste(im, (x, y + 13), im)
            d.text((x, y), pod, font=f, fill=(255, 240, 210))
            x, h = x + b, max(h, im.height)
        t.crop((0, 0, szer, y + h + 22)).save(os.path.join(folder, plik), quality=92)
    ik = [n for n in rzeczy if re.match(r"(moneta|kop$)", n)]
    od = list(rzeczy).index("moneta")
    nazwy = list(rzeczy)
    strona([n for n in nazwy[:od] if not n.startswith("guz")], "czesci.jpg", 4)
    strona([n for n in nazwy[:od] if n.startswith("guz")], "guziki.jpg", 3)
    strona([n for n in nazwy[od:] if n in IKONY or n.split("_")[0] in IKONY or n[:3] in ("kop", "str", "big", "hug", "col")], "ikony.jpg", 5)
    strona([n for n in nazwy[od:] if n in ZWIERZ or n[:3] == "but" or n[:6] == "bramka" and n[6:7].isdigit()], "rzeczy.jpg", 5)
    strona([n for n in nazwy[od:] if n[:5] == "Skill"], "skille.jpg", 5)


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--arkusze" in a:
        ARK = a[a.index("--arkusze") + 1]
    wynik = zapisz()
    banery()
    if "--plansza" in a:
        plansza(wynik, a[a.index("--plansza") + 1])
