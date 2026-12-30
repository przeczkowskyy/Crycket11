#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Interfejs w stylu MIX: z arkuszy mix1–mix7, mix11–mix14, mix18–mix22 i mix26–mix29 robi atlasy C11UIMix1.png, C11UIMix2.png…, banery i tabele zrodla/wspolne/Atlas.luau oraz Grafiki.luau.
PYTHONUTF8=1 python -B narzedzia/mix/ui.py [--arkusze folder] [--plansza folder]
Jeden piksel rysunku = kwadrat 4 × 4 w pliku = 4 jednostki ekranu (ikony: 2 jednostki, szóste pole w Atlasie = 0.5).
Ikony są przeliczane wprost z arkusza: linie siatki łapią się prawdziwych krawędzi, barwa pola to najczęstsza barwa jego środka.
Części okien mają wiele rozmiarów, więc składa je ten plik: kształt (rząd po rzędzie) i barwy są z arkusza, a długość dają powtarzane klocki.
Nowy rozmiar: dopisz go w `czesci()` (przyciski: `GUZIKI`) i uruchom skrypt; Baza sama wybierze najbliższy (nazwa_SZERxWYS)."""
import hashlib, io, json, os, re, sys
from functools import lru_cache
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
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
    return nd.find_objects(plamy(nazwa))


@lru_cache(None)
def plamy(nazwa):
    return nd.label(nd.binary_dilation(arkusz(nazwa)[..., 3] > 128, iterations=2))[0]


NOWE = ("mix18_zwierzaki", "mix19_rzeczy", "mix20_skille")  # arkusze piątej rundy (26.12.2026)
NOWE6 = ("mix26_zwierzaki", "mix27_rzeczy", "mix28_skille")  # i szóstej


def czesc(nazwa, nr):  # nr: numer części tego arkusza albo para (inny arkusz, numer)
    if isinstance(nr, tuple):
        nazwa, nr = nr
    s = spis(nazwa)[nr - 1]
    w = arkusz(nazwa)[s].copy()
    if nazwa in NOWE + NOWE6:  # rzeczy stoją ciasno: ogon sąsiada wchodziłby w róg wycinka
        w[plamy(nazwa)[s] != nr] = 0
    return w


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
MITYCZNA = dict(W=(255, 196, 214), J=(255, 110, 150), M=(255, 64, 112), C=(196, 20, 72), D=(110, 6, 44))  # MYTHIC, ta sama barwa co w Katalogu
MORSKA = dict(W=(255, 255, 255), J=(206, 255, 246), M=(128, 246, 228), C=(48, 190, 184), D=(14, 104, 122))  # DIVINE: morska biel
CZARNA = dict(W=(255, 224, 124), J=(104, 86, 128), M=(62, 48, 80), C=(30, 20, 44), D=(255, 190, 40))  # SECRET: czerń ze złotym światłem na brzegu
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
    "氷": "0000000000000000000018000018000e180007180003d818019c38001c70001ee03fdfc01fdf80019b00019b800399800318c00718e00e18701c183c38181c10f80000f800008000",
    "彗": "0000000000000000000300c00301c01feff80300c00301c01feff80300c003eff83feffc0300c003008007ffe00fffe00000600000f03ffffc0000600000600fffe00fffe0000000",
    "星": "00000000000000000000000007ffe007ffe006006007ffe007ffe006006007ffe007ffe00318000618000ffff01ffff038180017ffe007ffe00018000018003ffffc3ffffc000000",
    "雷": "0000000000000000000000000ffff00ffff00018001ffff818181810180817dbe810180807dbe00018000000000ffff00e18700c18700ffff00e38700c18300ffff00ffff0000000",
    "虎": "000000000000000000001800001800001ff00018000038000ffffc0c38180c18d80dffc00df8080c18180c1ff80c00000c63000c630018630018630c18c30c39c3fc3701f8000000",
    "跳": "0000000000000000000006c01f86c01f86c010e6cc10b6dc10bed81f9ef81f9ef00606c00606c01606e0178ef0163cdc167ccc162cc0160cc01fdcc43f18c43830fc00607c000000",
    "撃": "0000000000000000000300003ff7e00306641fe63c1b2c181fe7f01b27701fe3600303c03ffff003047c07ffe007f8000ffff00ffff80018003ffffc00180000180000f800000000",
    "虹": "000000000000000000030000030000030ffc030ffc1fe0c01fe0c01360c01360c01360c01360c01b60c01fe0c01300c00300c00360c00360c007f0c03ffffc381ffc000000000000",
    "晶": "00000000000000000000000003ffc003ffc00300c003ffc003ffc00300c00300c003ffc00000000000001fe7f81866181866181fe7f81fe7f81866181866181fe7f81fe7f8100400",
    "突": "0000000000000000000018000018001ffff81ffffc18e61c18c61c00c60001c6180787f81f1bf01818000018003ffffc3ffffc003c00007e0000e70003c3c01f81fc3e0078000000",
    "不": "0000000000000000000000000000003ffffc1ffff8001c00001800003800007a0000ff8001d9c00398e00f18781e183c3c181c101800001800001800001800001800001800000000",
    "死": "0000000000000000000000000000003ffffc3ffffc03060003060007260007f6180e36380c36701c37e03f678037e70001e60000c60001860c03860c07060c1e07fc1c03f8000000",
    "鳳": "0000000000000000000000000ffff00ffff00c00300dffb00c18300dff300d83300dff300d83300dff300d80300dffb00d803019ffb01801f01954f41b529436519c34079c000000",
    "凰": "0000000000000000000000000ffff00ffff00c18300c38300dffb00d81b00dffb00d83b00d83b00dffb00c00300dffb00dffb018183019ffb018383418181437ffdc33ffdc000000",
    "獅": "0000000000000000001220003363fc1e63fc0cf8601cf8603cd9f836dbfc06db6c06fb6c06c36c0ec36c1efb6c1efb6c36db6c26cb6c06cb6c06db7806f8601cc0601cc060000000",
    "子": "0000000000000000000000000000200ffff007ffe00001c0000780001e00001c000018000018003ffffc3ffffc00180000180000180000180000180000180001f80001f800000000",
    "新": "00000000000000000003000003007c3ff7f03ff7800866000c46000cc6003ff7fc3ff7fc0306300306303ff6303ff63007863007c6300fec301b2c30331c30031830031030000000",
    # piąta runda: kształt z Reggae One (licencja OFL), tej samej czcionki co tytuły na planszach starcia
    "深": "20f0073cf1ff1fffff1ee03f0cecff00fef7703ee23e38fe3c30fe1c40fe0803c000ffc002ffff04ffc00ce3c01c33f01c3bdc3c7bdf78f38f79c3863983861a0380000380000000",
    "海": "0000006078003ef87e1ffffe1fc07e0dc00001f07ce2fffc7cf7fc3cf7bc38f7bc10e73c03fffe07fffc0fff3c19e73839c73e39c7fe79fffef9c03871c3f83080f8100038000000",
    "魔": "000000000e003e1ffe3e7ffe3ce0003ce0703ffbfc3ae3f03af97c3beb6636e064300e00739ff8738ef863fe7063de70638c7043ff70408f4041ef5041eec8038e0c060ffe040ffe",
    "手": "0001800007e0003ff001fff00ffe00001e00001e000e3e000fffe00fffc00ffc00001c00001c007ffe007ffffe7fff007c1c00001c00001c00001c0003fc0000fc00003c00000c00",
    "旋": "1e0c001e0f001e0e07fe1effffdffffe1c00f0180778d1ff7bf7ff7fe1fe7b81ee7381ee7399e0739de6639dfe63bdee63b9e0433de04337e04733ff5f21ff0721ff010000000000",
    "風": "30001c3c07fc7dfffc7c3ffc78033c781f3c78ffbc7fffbc70783c777fb877ffb8677fb86773b86773b867733867ff3847f33840703940713e4fff9e8ff1dc8f81fc8e0188000008",
    "螺": "0000000e00000e1c0f0e1dff0e5cef7fdfe77fdffe7edcc67edcc67edffe7edf063ec3903eca3c3ecf7c3fc6e43ec186063fff069fe30640e07fccee7c6ee7705ce20000e0000000",
    "影": "0000003c7e103ffe183c3e3c3f9e7c3c1e703e1ee03fff803fdc0803dc1c7fff1e7fc03c600e383ffe603c7ec03c1e003ffc0c3fdc1e19c01e1dd83c39ce7833ce6047c4c001c100",
    "猫": "000000001c000c1c782efc783efff81cfff0389c703c1c705c00040e70fc0e7ffc0773fc17f39c3f739c3f7f9c377fdc677ffc47739c07739c06739c0e7f9c3e7ff83e7f180e7018",
    "乱": "0000000063c001f3c00ffbc03ffbc00383c00383c07f83c07ffbc07f83c07b8380038380039b803bfb803ffb803ffb8c387b8c387b8c387b8c3c73bc3ff3fe3ff3fe3c73fe000000",
    "舞": "0400000f00001e3ffe30f7fe0ef7bc0ef7387ff7387ffffc0e77380e67387ff7387ffff87e00380e07381fe73e37f77e30f73e1df7380bc738071ffe0e1ff8180038200038000000",
    "画": "6000007ffff07ffff07fbc00003c00783c1e7bbfde7bffde7bbfde7bbdde7bfdde7bfdde7bffde7bbdde3b9dde3b99de3bfddc3bffdc3bc1dc3e001c3ffffc3ffe1c3e001c38001c",
    "素": "003c001ffc001ffff01ffc00003c000ffff00ffc000038007ffc007ffffc7ef90000f3c00787c003ef0001f8403ce0703ffffc3ffc3c313c18033dd007b8fc0fb87c1c3818203808",
    "崩": "0000001e1e1e1e1e1e0e1e1e0ffe1e0fffdc0fc01c0010021ef79e1ff7fe1e779e1e738e1ff3fe1e73fe1c738e1c738e1f73ce1ff3fe1c738e1c730e18770e31f67e20f47e00300e",
    "壊": "0000000007803cff803cfffe3cff803c038c3ce7fc7ceffc7eecdc7cecdc7cffdc1cff9c1c079c1cf7801cfff81cfff01c38981e7cdc7cfc7079dc38731c3e60ff9e00fc0c00700c",
    "超": "0000000f00005f03fc7f1ffc7f8ff87f0f380f0e380e1cf8ff98f0ff0030fe1c1c8e1ffc0e5df87edc38efdc38ee5c38ee1fb8ee1fb8fe1c38ce0000cffffe87fffe83fffc81fffc",
    "列": "0000000000007ff80f7fc00f7801ef1e01ef1e01ef1c3dcf3ffdcf39f9cf3079cf3079cf7879cf4c71cf4e71cf0ef1ce00e1ce01e1ce03e00e07800e0e007e18007e20000e000000",
    "車": "003c00003c007fff807ffff07ffc00003c003c3ffc3ffffc3c3ffc3e3c3c3ffc3c1ffffc1e3c381c3c381ffc381ffff81ffc38003c00fffc00fffffefffc00003c00003c00000000",
    "鋼": "0000001f38071e387f3dffff39f80f30ba27703bb77f3b373c39471e3bc70e3be77e3b877fb8c77e3ed70ebed74ebed76fbed73f3fd72c37f70fb3177f300778303f60300f003002",
    "鉄": "0000000f00f01f1ef01f1ef03dfcf038ddfe305ffe7c19fe7f91ee3e11e00f01e00e31e07fbfe07fbfff7e3fe00e83e04ec3e06ec7983f871c3f0e1e0fcc0f7f980e7e100e702004",
    "巨": "f8000ff81ffffffffff807fff80000f80000f801fc7ffffc78fffc7803fc7800787800787e00787ff0787ffff87fe07878007878000078000078007f79ffff7bffff7800ff780000",
    "月": "0000011f00ff1f1fff1fffff1f001f1f001f1f001f1ff81f1fffff1ffc1f1f001e1f001e1f001e1ff01e1ffffe1ffe1e1f001e3c001e38001e3000fe6003fe6000fec0001e800006",
    "落": "0781e07fc1e07fffe07ffff80381c0303c003e78f01efff80dc1fc0180fc707ff03c1fe0381ffe1870fe04c03e0cf1fc1cfff83cf0f838f07878f87838fff818fe7000f070000000",
    "咆": "000000000f00001e06731c7e7f3ffe77301e77200e7778ce773fce7339cc7339dc7339dc7339fc733dcc733fc0733cc07338c07b38047f380463380c0039fe003ffe003ffe000000",
    "哮": "000000000780000780733fd87f3fbc7f377e7707f87777f0777ffe777fc0777f00770e18771ffe773f3c7748707701c0770180777ffe7f7ff07f70f06700f0030fe00007e00001e0",
    "太": "000000007c00007c00007800007800007800007800fff800fffffcffffc0fff000e0f00001f80001ec0003c6000387000703c00601e00cc1f01ce0f818787c307878203030402030",
    "陽": "0000007fbc7e77bcfe73bc1c733f9c733c1c77381c763e1c763f1c76001c767e00767ff8767000771c0e773bfe73887e739e0e73b9fe7f23de77071c320e1c3018fc30203c30000c",
    "戦": "0000808473806673987763dc6643cc00f3c07ff3c077f7f87737e07f37c07ff5d87731fc6731fc7731f87ff1f07f31e00731c00701e4fff3ecff83f8f70678070470070830070000",
    "鯨": "0000003e00e03fc8e03ffff071ffff618fc07be0027fef7e37effe36ee1e36ee1e3eee1e3fef9e3eeffe36ef1c3661e03e69e03fefe8201dec2919ee2931ef6db7e66db3e46d20c0",
    "静": "0000000707803f87703feff8370c780708703fd0cc3f01fc070ffc7f83fc7f03dc003fdc39fffc3ffffc38e3d83fe3d83cefd838eff83fefd83ce19838e18039ef8039e78038e180",
    "寂": "003c00783c07783fff7bffff78000f7fc00f7fd61e07f79c07f7fe03871e77801e7ffa3c7f81bc7fc0f803d0f83bd8783fde7c7bdefe63c9ff43c18e1fc30e07c404008000000000",
    "白": "004000007c0000fc0000f006f8e0fef8fffefffffef8003ef8003ef8003efc003e7ffe3c7ffffc7fc03c78003c78003c78003c78003c7f003c7ffffc7ff83c7e003c78003c000000",
    "蓮": "0000000781e07ff9e07ffffe7fc1c003818060ffc030fffc3cc7803cf7fe18f7fc00ff9c3e7ffc7e739c1e7fdc1e7f9c1e03801efffc1eff801e038071ffff30ffff307ffe000000",
    "天": "0000007f00007ffff07ffffc7ffc00003e00003e00003e00003e00003c003ffc003ffff83ffff83ffc00007c0000fe0001f38003e1e00380fc07007f0e003f18001f30000e20000c",
    "地": "0001c00f01c00f3dc00f3dc00e39c60e39fe0e3ffe3e3ffe3f39ce3f39ce2e39ce0e39ce0e39cc0e39fc0e39cc0e39c40e39c00fb9c03e380c3c380c3839fc303ffe003ffe003ffe",
    "創": "00000003e00007e00f0fbc0f1e1fef3f8eef37e6ef6000ef3e3eef3ffeef3c1eef3f1eef3ffeef381cef3fdcef3f9cef381cef7f0fef6fff0f6f1e0f6f0e074f0e7e4ffe7e0f0e0e",
    "造": "000000407bc0307bdc387ffc3c63fc1c438418038010ffc000fff80efe007e001c3e79fc1e7ffc1e783c1e783c1e783c1e7fbc1e7ff81c78381e00007bfffe71fffe30fffe207ffe",
    # szósta runda, ta sama czcionka
    "道": "0000000070f0603cf07038c03dfff03dffe039f78010073c00f7fc06fffc7ef03c7efff81ef8381ef0381efff81ef8381ef0381cfff81c7e381c60387f87fe71fffe60fffe607ffc",
    "化": "030f0003cf0007cf00078f000f0f0c0e0f1e1c0f1f1f0f3e3f0f786f0e704f0ee00f1f800f1f000f1e000f1e000f1e020f1e060f1e060f1e060e1eff0e1fff0e1fff0e1fff0e0000",
    "札": "0783800787c00787c04787c07fe7c07fe7807f878007878037c78037e7803fb7803fb78037b78077b78467978667878647878687870e0787ff0787ff0787ff0387ff038000000000",
    "鏡": "0000000c01c01f1dc01e1ffc3ddff039de3830c7387c3f207fbffe3c3f800e183c0e1ffc7f1c7c7fdf3c7e1ffc0edc182edf383edff83f9ce02e0ee22feee67f9efe3e38fe3060fe",
    "界": "0000001e007c1ffffc1e3ffc1e3c3c1ffc3c1ffffc1e1c3c1e1c3c1fffb81fffb80fc1e003f0f807c07f1f01ff3f81ef67c1e60781e00701e00e01e00c01e00801e01000e0000000",
    "迷": "0000004007c030c7d83c77de3e7f9c1c37b81803a000ffc002fffe3effc07ee3803e33e01e7bb81e7b9e1e739e1ee38c1e83841e03801e03803f83ff71ffff70ffff207fff000000",
    "宮": "000000003c00003c00781cff7fffff7807ff70000f7f01ff1ffffe0f03f80f00780ffc780ffff80778700070063c67fe3ffffe3c00fe3c001e1fc01c1ffffc1ff81c1c001c000000",
    "王": "0000003ff0003ffff83ffe003e7c00003c00003c00003c00003c00003c000ffc000fffe00ffe000ffc00003c00003c00003c00003c000038000038007ffc007ffffc7fff007f0000",
    "正": "7f80007ffffe7fff807fbe00001e00001e00001e00001e001e1e001e1e061e1e3e1e1ffe1e1e3e1e1e001e1e000e1e000e1e000e1e000e1e000e1e007ffe007fffff7fff007c0000",
    "午": "0400000780000f80000f03fc0ffffc1c3ffc181f7c101e00301e00001e00001e00001e00001e007ffffc7ffff07ffe007c1e00001e00001e00001e00001e00001e00001e00001e00",
    "決": "000000300f001f0f000f0f00070ffe023ffe001ffc600f3c3e0f1c1e0f1c0e0f1c040f1c01ff1c01fffc05fffc05fe000c1f001c3dc03838f038707c78e03e79801e19001c02000c",
    "闘": "000e00f0efffffee3ff1ef0ff1efffffef0ff1e70ff0e78effc7fe78c60e7701ee77c1ee7417ee7777ee7777ce7730ce77f4ce7027ce7367ce7340ce77e1ce7787fe7700de700006",
    "百": "fe0000fffffeffff00ff6000007c00007c000070383ce3f83cfff83ffff83c00783c00783e00783ff8783ffff83fe0783c00783c00783c00783ffff81ffe701fe0701c00701c0070",
    "鬼": "00000000000000f0003cc1f83ffff83c3ff83c78783ff8783fff783c38783c38383c38783ffff83ff800143cc007bd900fbd180e3bfc1c3b8418380c303ffe603ffe403ffe000000",
    "夜": "000000003c00003c00fffc00fffffefff000081c000f1e061f3ffc1e3ffc3878783c7f787c6778fcc2f03c98f03c0fe03c07e03c03f03c07fe1c1e7e1c383e1c600c1c0000000000",
    "行": "00000003800007cf800f8ffc0f0fe01c0c003800006620000f3fe00f3fff1e3ff03c30f03e00f07e00f05e00f01e00f01e00f01e00f01e00f01e00f01e03f01e1ff00e03f00e0070",
    "双": "000000c38018fbff1effeffff7cffe87cc3e07807c0784782f06783f02f01e03f01e01e01f01c01fc1c01be1e039f3f031fb7830f37c20663c60043e400c1f40081e80080c000008",
    "昇": "0000003c03f83ffff83c03f83fc0783ffff81c00781c00781ffff01ff07018600003f1e01ff9e00701e00781e0ff81e0ffffe0ffffe0fe01e00c01e00800e01800e01000e0000000",
    "夢": "0000000783c0fffbc0fffff0ff83800300803dfff03dcff03dce701fce701ffe700000047007fc7ffffc70003c73e038778ff80e3fe01e03c003c3c001c780001f8001fe000f0000",
    "幻": "00000007800007c0070f03ff0e0fff0c00ffd8601f70f81e78f81e3df01e3fe01e3bc01e13801e07001e07401e0e601e0c201e18301c10301cfff83cff3ffcf83cfc603c3c00200c",
    "無": "00000007c0000f01fe1ffffe187ffe3ef7be0ef7b80ef7387ef7387ffff87ffffe7ff7380e77380e77383ef7383fffb83ffff83fc0000082180cc31c1ce39e3ce39e1cf7dc000000",
    "限": "0000003ffc3c3bbffc39bcfc3b9c3c3b9e1c3b1f9c3b1ffc3b1c1c3b1c1c3a1e1c3b1ff83b1f983b9e183b9c883bdc4c3bdc7c3bdc303f9c3c3b9c1e397f9e387e0e38780c386000",
    "最": "1e01f01ffff01e07f01fc0701ffff00e00700f80700ffff00000707ff0007ffffc7ff8001e76301ff7fc1c77f81e76701ff0f01c73e01ff1f03f71fc3c7378307238007000000000",
    "終": "0800000f07c01e0f98180ffc731ffe73d83f7fb87c3f26f80e03e00c03f018867e78cc3f7ff01f7c738e4f61f60f00f07f00e07f44406f67806f73e04f71f80f00f80f0070070020",
    "之": "0000000078000078000078003ff8303ffffc3ff0fc3c01f80001f00003e0000780000f00000e00001c000030000660000fc0000d800018c00038fffe787ffe787ffe303ffe000000",
    "章": "003c001c3c001ffff81ff30003c3c001c380ffffc0ffffe0fc00081e1ff81ffff81f80781ffff80f80780e00700ffff00ffc70003c007ffc007ffffc7fbc00003c00003c00000000",
}


# ósma runda (27.12.2026): 胡 i 蝶 do BUTTERFLY EFFECT, też Reggae One
ZNAKI_JP |= {
    "胡": "000000078006078f3e078ffe078f3e778f1e7fff1c7f8ffc7787fc07079c07071c07371c7bf71c7ff7fc7bf7fc78f71c78f71c78e71c38ee1c3fee3c3eecfc38e83c20080c000000",
    "蝶": "0000000e01dc0e1ddc0e3ddc0ffffe7ffffc7ffddc7fddfc7fdcfc7fdc9c7fdf807fdffc7f9f807f81e07fffe03ffffc0e3fe00e89f00edffc7fdfde7cf9cc70b1c84001c0000000",
}
ZNAKI_7 = "胡蝶"
# strzał premium (28.12.2026): 黄金肉球 do MIDAS PAW, też Reggae One
ZNAKI_JP |= {
    "黄": "00000003c3c01ffbc01ffff81ffbc001c3807ffb807ffffe7ffc001e3cf81ffff81f7ff81f3c781ffc780ffff00e3c700ffff00ffe700fc37003c1fc07f0fc0fc0383c0018000000",
    "金": "00000000300000fe0001fc0003f78007c1f00f00fe1ffc7e33ffbc43fc18003c00003c000fff000ffff00ffc00043cc0073cf003bde003bd803f3e003ffff83fffc03f0000000000",
    "肉": "000000003c00003c003c3c1c3c3ffc3dfffc3ffffc3c7c3c3c773c3ce3fc3dbbfc3d3dbc3e3c3c3c383c3c783c387f3c38e7fc3983bc3b033c3c003c3803fc3800fc38001c000000",
    "球": "0000000007e07e07b87f479c7cff981efff81efffe1e07801e03987f63bc7e7bb87e7bb01e63c01e03e01c0bb01c33b81ff3bc7fe39e7de39c70c798607f88000f80000380000000",
}
ZNAKI_8 = "黄金肉球"
# strzał za 77 goli (28.12.2026): 運命赤 do RED THREAD, też Reggae One; 糸 jest wyżej, z pierwszej rundy
ZNAKI_JP |= {
    "運": "00000041e01e31fffe39e7fc3fe79c1cfffc187f8c0047bc02fffc3ef7bc7effbc1effb81effb81e7ff81e07981fffc01ffff81fc7001f030e71fffe70fffe207ffe00001c000000",
    "命": "000000007c0000fe0001ff0003f3e007c0fc0ffe7e1dffbe39f80c6080041c2f0c1cef3c1feffc1cef781cef381cef381cef381cef381fef381fef781ceef8006618000600000000",
    "赤": "000000003c000fbc000ffff00fff800fbc00003c00003c007fff007ffffe7fff8071e7c011e3a01de3a03dc3b039c3b83b83b83383bc2303bc030390023f80041f80040380000000",
}
ZNAKI_10 = "運命赤"
# cztery strzały do notatników 4–6 (30.12.2026): 巨大河豚 do PUFFERFISH PANIC, 溶岩鉄槌 do MAGMA HAMMER, 円盤襲来 do UFO INVASION, 惑星直列 do SATURN SLINGSHOT, też Reggae One; 巨, 河, 鉄, 星 i 列 są wyżej
ZNAKI_JP |= {
    "大": "000000003e00003e00003c00003c00003c00703c007ffff07ffffc7ffc007c780000fc0000f60001e30001c3800381e00700f00600f80c007e08003c18003c300018200008000000",
    "豚": "00000030dc003bdff83fdff83bdf803bc7c03bcf083fdd8e3ff1ce3fc3ec3bcff039dff839fcf83fe2fc3fc7fe398ff7399ef639b8e431e0e06380e0678fe04381e0008060000000",
    "溶": "0000002007803de78e1fe7fe1dfffe09e03c01f81c703efc3e3c7c3c703e1ce71c089f88023fe004787e0ce03e0df1fe1cfffe3cf0783cf07878fff838fff8187c78007078000000",
    "岩": "0000001c3c381e3c3c1c1c3c1fbc3c1ffff81ff8381800380000003fff003ffffe3fe00007e0000780180f03f81ffff83ffff867807807807807f87807fff807fc78078070000000",
    "槌": "0000001e40f01e78601e3fdc7f3bfc7f93bc7e439c4f7bdc0f3bfc2fb3d87f8f8c7ebffc7efffc6e3f9c4e3b9c4e3bfc4e3bfc0e3b1c0e3c020e77fe0ee3fe0e61fe0e207c000000",
    "円": "0000003c003c3c1ffc3ffffc3c3ffc3c3c3c3c3c3c3c3c3c3c3c3c3c3c3c3fbc3c3ffe3c3ffffc3fe03c3c003c3c003c3c003c3c003c3c003c3800fc3803fc38007c180008000000",
    "盤": "0000000387003bf7f43ff7fc38f67c3a747e3a70207ffff87f7ffc7f7ef03771e027f1fc26733e40340c5e07fc1ffff81efff81ee7781ee7381ee7387fff787ffffe7ff000000000",
    "襲": "0000003f8fb83fe7380ce7fc3fc73c7fe7fc7077983ff7f81ef7081ff7f81ff7f21e77161df7fe1cf7fe183c003ffffc3fffa03fe63c07e3e03dc1f01ffe7c1fe03c0e0018000000",
    "来": "000000003c00183c003ffe003ffffc3ffc00083ce00f3cf007bde0073d80223f003ffc003ffffc3ffc00003c0003bf0003fdc007fdf00fbcfc1e3878183838303830003800000000",
    "惑": "000000001e40001e703fff703ffff83fff001c3f201ff7f81cf7f01ee3e21fe3c61803fc1ff6fc7f88783c003831d80007ce200fceb01bc8b83bc1bc3bff9c1bffd003ffc0000000",
    "直": "000000403c007ffe007ffffe7ffc0001dc783ddff83dfff03dc0703dfe703dfff03dc0703df8703dfff03de0703dc0703dfff03dfe703dc0603c07fc1ffffc1c0ffc1c000c000000",
}
ZNAKI_14 = "大豚溶岩槌円盤襲来惑直"
ZNAKI_5 = "深海魔手旋風螺影猫乱舞画素崩壊超列車鋼鉄巨月落咆哮太陽戦鯨静寂白蓮天地創造"
ZNAKI_6 = "道化札鏡界迷宮王正午決闘百鬼夜行双昇夢幻無限最終之章"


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
A11, A12, A13 = "mix11_zwierzaki", "mix12_rzeczy", "mix13_skille"  # arkusze dużego update'u
A18, A19, A20 = NOWE
A26, A27, A28 = NOWE6
NOTESY = {"notes4": (A12, 15), "notes5": (A12, 13), "notes6": (A12, 14), "notes7": (A19, 15), "notes8": (A19, 13), "notes9": (A19, 14), "notes10": (A27, 11), "notes11": (A27, 10)}
ZWIERZ = {"krolik": 2, "kaczka": 4, "lis": 3, "jelen": 1, "jez": 7, "fenek": 6, "skarabeusz": 8, "sfinks": 5, "mis": 12, "chomik": 9, "owca": 11, "smoczek": 10}
ZWIERZ |= {n: (A11, nr) for n, nr in {"krab": 5, "foka": 1, "osmiornica": 3, "rekin": 4, "wieloryb": 2, "salamandra": 10, "nietoperz": 9, "byk": 8, "feniksik": 6, "cerber": 7,
                                      "ufoludek": 11, "robopies": 15, "meduza": 13, "jednorozec": 12, "tygrys": 14}.items()}
ZWIERZ |= {n: (A18, nr) for n, nr in {"mors": 5, "sowa": 1, "mamut": 3, "yeti": 4, "narwal": 2, "mysz": 8, "szop": 7, "kameleon": 10, "pantera": 9, "trex": 6,
                                      "golab": 14, "baran": 15, "lewek": 12, "hydra": 13, "kirin": 11}.items()}
ZWIERZ |= {n: (A26, nr) for n, nr in {"kruk": 2, "pajak": 5, "mumia": 3, "goryl": 1, "manta": 4, "karp": 8, "zuraw": 10, "malpa": 9, "zolw": 7, "ryu": 6}.items()}
# pyszczki: lewe oko (x), góra oczu (y; None: oczy wyszły dobrze), prawe oko (x), środek nosa (x, y). W tej skali oko i uśmiech mają po parę pikseli, więc są postawione równo
PYSZCZKI = {"krolik": (3, 14, 12, 8, 18), "lis": (4, None, 13, 10, 17), "jelen": (5, 14, 13, 10, 18), "jez": (5, None, 14, 10, 19), "fenek": (7, 15, 15, 12, 18),
            "skarabeusz": (3, None, 12, 9, 20), "sfinks": (6, 12, 14, 11, 16), "mis": (5, 9, 13, 10, 13), "chomik": (5, 11, 13, 10, 15), "owca": (5, 11, 12, 9, 15), "smoczek": (2, 11, 10, 7, 15)}
BUTY = [2, 3, 1, 4, 5, 6, 7, 8, 10, 11, 12, 9] + [(A12, i) for i in (3, 4, 1, 2, 5, 6)] + [(A19, i) for i in (5, 4, 6, 2, 3, 1)] + [(A27, i) for i in (4, 3, 2, 1)]
BRAMKI = [1, 2, 3, 6, 5, 4, 9, 7, 8] + [(A12, i) for i in (10, 7, 12, 8, 9, 11)] + [(A19, i) for i in (10, 8, 11, 7, 12, 9)] + [(A27, i) for i in (6, 7, 8, 5)]
SKILLE = {"SkillDzwiek": 1, "SkillKlebek": 5, "SkillCzas": 2, "SkillZycia": 3, "SkillSmok": 4, "SkillZwykly": 6,
          "SkillLod": (A13, 1), "SkillGrom": (A13, 2), "SkillPryzmat": (A13, 3), "SkillFeniks": (A13, 4), "SkillLew": (A13, 5)}
SKILLE |= {"Skill" + n: (A20, nr) for n, nr in {"Wir": 1, "Kraken": 2, "Cien": 3, "Pixel": 4, "Pociag": 5, "Mech": 6, "Ksiezyc": 7, "Rydwan": 8, "Otchlan": 9, "Lotos": 10, "Geneza": 11,
                                                "Sekret": 18}.items()}  # Sekret: złoty „?”, dopóki gracz nie ma sekretnego strzału
SKILLE |= {"Skill" + n: (A28, nr) for n, nr in {"Karty": 1, "Lustro": 2, "Szachy": 3, "Poludnie": 4, "Duchy": 8, "Smoki": 5, "Sen": 6, "Final": 7}.items()}
# Ikona zbudowana z klocków w Blenderze (swiat/ikona_skrzydla/ikona.py), bez generatora obrazów: na arkuszu są osobno obraz na okrągły przycisk (54 × 42), mini ikona (13 × 13) i kafel, każda w swojej siatce
A33 = "mix33_skille"
A35 = "mix35_midas"  # Midas Paw (swiat/midas/ikona.py); korona kafla sięga górnego brzegu arkusza, więc kafel ma tu numer 1
A37 = "mix37_bracia"  # Red Thread (swiat/bracia/ikona.py)
A39 = "mix39_rozdymka"  # Pufferfish Panic (swiat/rozdymka/ikona.py); płetwa kafla sięga górnego brzegu arkusza, więc kafel ma tu numer 1
A41 = "mix41_mlot"  # Magma Hammer (swiat/mlot/ikona.py)
A43 = "mix43_ufo"  # UFO Invasion (swiat/ufo/ikona.py); czułki kafla sięgają górnego brzegu arkusza, więc kafel ma tu numer 1
A45 = "mix45_planety"  # Saturn Slingshot (swiat/planety/ikona.py)
Z_BLENDERA = {"SkillSkrzydla": ((A33, 1), (A33, 2)), "SkillMidas": ((A35, 2), (A35, 3)), "SkillBracia": ((A37, 1), (A37, 2)),
              "SkillRozdymka": ((A39, 2), (A39, 3)), "SkillMlot": ((A41, 1), (A41, 2)), "SkillUfo": ((A43, 2), (A43, 3)), "SkillPlanety": ((A45, 1), (A45, 2))}
SKILLE |= {"SkillSkrzydla": (A33, 3), "SkillMidas": (A35, 1), "SkillBracia": (A37, 3), "SkillRozdymka": (A39, 1), "SkillMlot": (A41, 3), "SkillUfo": (A43, 1), "SkillPlanety": (A45, 3)}
NOWE_14 = ("SkillRozdymka", "SkillMlot", "SkillUfo", "SkillPlanety")
SEKRETNE = ("SkillOtchlan", "SkillLotos", "SkillGeneza", "SkillSen", "SkillFinal", "SkillSekret")
KAFLE_OBRON = {"ObronaLawina": (A20, 12), "ObronaRonin": (A20, 13), "ObronaWrota": (A20, 14), "KrainaLodowiec": (A20, 15), "KrainaMiasto": (A20, 16), "KrainaOlimp": (A20, 17),
               "ObronaDynia": (A28, 9), "ObronaDzwon": (A28, 10), "KrainaWidmo": (A28, 11), "KrainaSmocza": (A28, 12)}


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
    nowa = isinstance(nr, tuple)
    zar = (a[..., 0] > 240) & (a[..., 1] > 195) & (a[..., 2] > 110) if nr == 8 else np.zeros(a.shape[:2], bool)
    l, n = nd.label((a[..., 3] <= 128) | zar)
    brzeg = set(np.unique(np.concatenate([l[0], l[-1], l[:, 0], l[:, -1]])))
    ile = np.bincount(l.ravel())
    dz = np.isin(l, [i for i in range(1, n + 1) if i not in brzeg and ile[i] > 60])
    if nowa:  # na nowym arkuszu oczka są zamalowane: to ciemne kwadraty podobnej wielkości
        l, n = nd.label(nd.binary_opening((a[..., 3] > 128) & (a[..., :3].astype(int).sum(-1) < 210), np.ones((9, 9))))
        dz = np.zeros(l.shape, bool)
        for i, s in enumerate(nd.find_objects(l)):
            h, w = l[s].shape
            if 14 < h < 44 and 14 < w < 44 and (l[s] == i + 1).mean() > 0.8:
                dz[s] |= l[s] == i + 1
        dz = nd.binary_dilation(dz, iterations=3)
    otwor = nd.binary_closing(np.pad(dz, 40), np.ones((3, 3)) if nowa else None, iterations=11)[40:-40, 40:-40]
    sznur = np.median(a[otwor & ~nd.binary_dilation(dz, iterations=2) & (a[..., 3] > 200)][:, :3], 0).astype(int)
    p = max(a.shape[1] / bok, a.shape[0] / (bok * 0.86))  # wysokie ozdoby nowych bramek nie mogą wyjść poza kafelek i kartę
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


CZERN = (44, 18, 40)
# Pyszczki z arkusza mix11, każdy poprawiony osobno: ("=", x, y, szer, wys, skąd x, skąd y) zamalowuje barwą z podanego piksela,
# ("o", x, y) stawia oko, ("O", x, y) oko na białym pyszczku: odblask ma ciemne tło ze wszystkich stron, ("u", x, y) nos z uśmiechem (x: środek), ("k", x, y, wiersze, barwy) dowolny rysunek, "K" to samo z ciemnym obrysem, ("x", x, y, szer, wys) wycina do przezroczystości.
GLOWA = {"g": (75, 62, 81), "G": (98, 85, 107), "d": (45, 34, 51), "c": (249, 227, 217), "p": (247, 175, 195), "k": (24, 10, 30), "N": N}
ZLOTE = {"j": (255, 240, 158), "y": (255, 204, 40), "o": (214, 132, 12)}
PILKA_K = (["..wkkkw..", ".wwwkwww.", "wwwwwwwww", "kwwkkkwwk", "kkwkkkwkk", "kwwkkkwwk", "wwwwwwwww", ".wkwwwkw.", "..kkwkk.."], {"k": (40, 34, 56)})  # na kaflach szóstej rundy
POPRAWKI = {
    "krab": [("=", 10, 14, 11, 4, 15, 15), ("=", 11, 18, 9, 3, 15, 15), ("o", 10, 14), ("o", 18, 14), ("u", 15, 18)],
    "foka": [("=", 3, 14, 10, 3, 8, 14), ("=", 4, 17, 9, 5, 8, 21), ("o", 4, 14), ("o", 10, 14), ("u", 8, 18),
             ("k", 2, 19, ["##", "..", "##"], {}), ("k", 13, 19, ["##", "..", "##"], {})],
    "osmiornica": [("=", 5, 17, 3, 4, 8, 16), ("=", 9, 19, 3, 3, 8, 20), ("o", 5, 17), ("u", 10, 20)],
    "rekin": [("=", 5, 18, 8, 4, 5, 21), ("o", 3, 14), ("o", 11, 14), ("u", 8, 18)],
    "wieloryb": [("=", 2, 20, 12, 4, 8, 19), ("=", 5, 23, 5, 1, 8, 19), ("=", 4, 24, 7, 4, 10, 25), ("o", 2, 20), ("o", 10, 20), ("u", 7, 24)],
    "salamandra": [("=", 2, 15, 14, 3, 9, 15), ("=", 2, 18, 14, 2, 7, 20), ("=", 5, 19, 9, 4, 5, 22), ("o", 2, 15), ("o", 12, 15), ("u", 8, 19)],
    "nietoperz": [("=", 9, 14, 11, 4, 14, 14), ("=", 11, 18, 7, 2, 14, 14), ("=", 11, 19, 7, 3, 14, 21), ("o", 9, 14), ("o", 17, 14), ("k", 12, 17, ["..#..", "#.#.#", "w#.#w"], {})],
    "byk": [("=", 5, 14, 3, 4, 9, 14), ("=", 13, 14, 4, 5, 9, 14), ("=", 7, 17, 7, 5, 8, 18), ("o", 4, 14), ("o", 14, 14), ("k", 8, 19, ["#...#", ".###."], {})],
    "feniksik": [("=", 2, 13, 3, 5, 8, 14), ("=", 11, 13, 3, 5, 8, 14), ("o", 2, 13), ("o", 11, 13)],
    "cerber": [("k", 7, 7, ["NGGGGGGGGGN", "NwkgggggwkN", "NkkgcccgkkN", "NkkcckcckkN", "NppkckckppN", "NgpckckcpgN", "NdgcccccgdN", "NdddddddddN"], GLOWA),
               ("k", 1, 8, ["GGGGGG", "wkggwk", "kkcckk", "pckkcp", "gccccg"], GLOWA), ("k", 18, 9, ["GGGGGG", "gggggg", "wkggwk", "kkcckk", "pckkcp", "gccccg", "dggggd"], GLOWA)],
    "ufoludek": [("=", 6, 13, 11, 4, 11, 13), ("=", 8, 17, 7, 3, 11, 20), ("o", 6, 13), ("o", 14, 13), ("u", 11, 17)],
    "robopies": [("=", 4, 11, 11, 6, 8, 10), ("k", 5, 12, ["cc.....cc", "cc.....cc", ".........", "..c.c.c..", "...c.c..."], {"c": (52, 240, 252)})],
    "meduza": [("=", 6, 10, 12, 4, 12, 9), ("=", 9, 13, 7, 4, 12, 17), ("o", 7, 10), ("o", 15, 10), ("u", 12, 13)],
    "jednorozec": [("=", 2, 13, 12, 4, 7, 15), ("=", 5, 16, 6, 3, 7, 20), ("o", 2, 13), ("o", 11, 13), ("u", 8, 16)],
    "tygrys": [("=", 3, 9, 3, 4, 9, 9), ("=", 11, 9, 3, 4, 9, 9), ("=", 5, 12, 7, 4, 8, 15), ("o", 3, 9), ("o", 11, 9), ("u", 8, 12)],
    # trzy ostatnie krainy
    "mors": [("=", 9, 9, 6, 4, 9, 13), ("=", 15, 6, 4, 4, 11, 7), ("o", 6, 6), ("o", 15, 6), ("k", 9, 9, [".###.", "..#..", "#.#.#", ".#.#."], {})],
    "sowa": [("O", 3, 13), ("O", 12, 13)],
    "mamut": [("o", 8, 12), ("o", 17, 12)],
    "yeti": [("=", 8, 15, 5, 3, 10, 13), ("o", 5, 12), ("o", 13, 12), ("u", 10, 15)],
    "narwal": [("=", 5, 20, 5, 3, 6, 20), ("o", 2, 17), ("o", 10, 17), ("u", 7, 20)],
    "mysz": [("=", 9, 16, 6, 4, 14, 17), ("o", 7, 14), ("o", 15, 14), ("u", 12, 17)],
    "szop": [("=", 9, 16, 5, 3, 8, 18), ("u", 11, 16)],
    "kameleon": [("=", 5, 15, 4, 3, 5, 13), ("o", 1, 11), ("o", 10, 11), ("u", 6, 15)],
    "pantera": [("o", 1, 11), ("o", 11, 11), ("k", 4, 14, [".mmmmm.", "mmm#mmm", "m#m#m#m", "mm#m#mm", ".mmmmm."], {"m": (112, 98, 134)})],
    "golab": [("O", 7, 8), ("O", 14, 8)],
    "baran": [("=", 6, 13, 3, 3, 11, 13), ("=", 13, 12, 4, 5, 11, 13), ("=", 8, 16, 6, 3, 9, 14), ("O", 6, 12), ("O", 13, 12), ("u", 10, 16)],
    "lewek": [("=", 9, 13, 5, 3, 10, 12), ("o", 6, 10), ("o", 14, 10), ("u", 11, 13)],
    "hydra": [("=", 12, 9, 4, 2, 13, 6), ("k", 12, 9, ["#..#", ".##."], {}), ("=", 2, 11, 8, 5, 4, 11), ("=", 20, 11, 8, 5, 24, 12),
              ("k", 2, 11, [".....w#.", "w#...##.", "##...##p", "##.#.#pp", "p...#..."], {"p": (255, 170, 192)}), ("k", 20, 11, [".w#.....", ".##...w#", "p##...##", "p.#.#.##", "...#..pp"], {"p": (255, 170, 192)})],
    "kirin": [("=", 3, 15, 2, 1, 5, 14), ("O", 7, 10), ("k", 2, 11, ["#", "#", "#"], {}), ("k", 3, 14, ["#..#", ".##."], {})],
    # HAUNTED HOLLOW i DRAGON SHRINE; żółw nie ma papierowych wstążek, a na bębnie małpy jest łapka, tak jak na modelach
    "kruk": [("o", 2, 14), ("o", 10, 14)],
    "pajak": [("=", 13, 2, 10, 8, 12, 6), ("k", 15, 2, ["g..g..g", ".ggggg.", ".g.g.g.", "ggg.ggg", ".g.g.g.", ".ggggg.", "g..g..g"], {"g": (206, 244, 88)}), ("=", 24, 9, 5, 5, 23, 11), ("k", 24, 9, ["w.w.w", ".www.", "ww.ww", ".www.", "w.w.w"], {}),
              ("=", 9, 14, 2, 4, 12, 13), ("=", 16, 14, 3, 4, 12, 13), ("=", 11, 17, 4, 2, 12, 13), ("o", 8, 14), ("o", 16, 14), ("u", 13, 17)],
    "mumia": [("k", 7, 10, ["gg#", "gg#", "###"], {"g": (214, 250, 100)}), ("k", 15, 10, ["gg#", "gg#", "###", "###"], {"g": (214, 250, 100)})],
    "goryl": [("=", 8, 6, 12, 3, 11, 5), ("k", 9, 6, ["..#", ".##", "###"], {}), ("k", 15, 6, ["#..", "##.", "###"], {}), ("=", 7, 13, 2, 3, 10, 13), ("=", 14, 13, 1, 3, 10, 13), ("=", 9, 17, 3, 2, 10, 15), ("o", 6, 12), ("o", 13, 12), ("u", 11, 16)],
    "manta": [("=", 13, 9, 2, 1, 14, 8), ("o", 10, 6), ("o", 17, 6), ("u", 15, 9), ("k", 4, 10, ["d.d"], {"d": (28, 108, 116)}), ("k", 24, 10, ["d.d"], {"d": (28, 108, 116)})],
    "karp": [("=", 1, 13, 4, 3, 6, 13), ("=", 6, 17, 3, 1, 8, 15), ("o", 2, 13), ("o", 11, 13), ("u", 8, 17)],
    "malpa": [("=", 6, 11, 10, 5, 10, 11), ("o", 6, 11), ("o", 13, 11), ("u", 11, 14), ("=", 26, 11, 4, 8, 29, 10), ("k", 25, 11, [".r.r.", ".r.r.", "r...r", ".rrr.", "rrrrr", ".rrr."], {"r": (196, 32, 48)})],
    "zolw": [("=", 10, 9, 9, 4, 13, 12), ("k", 12, 10, [".yy.", "yjyy", "yyyo", ".kk."], {"y": (255, 204, 40), "j": (255, 240, 158), "o": (214, 132, 12), "k": (134, 70, 8)}), ("=", 2, 19, 3, 4, 6, 19), ("=", 7, 19, 3, 3, 6, 19), ("o", 2, 19), ("o", 8, 19), ("u", 6, 22)],
    "ryu": [("=", 8, 10, 4, 1, 7, 9), ("k", 5, 9, ["w#", "##", "##"], {}), ("k", 9, 9, ["w#", "##", "##"], {})],
    # zwierzaki z kuli
    "panda": [("=", 13, 10, 4, 6, 13, 16), ("o", 10, 10), ("o", 17, 10), ("u", 15, 13)],
    "pingwin": [("=", 4, 13, 4, 4, 9, 13), ("=", 11, 13, 4, 5, 9, 13), ("o", 5, 13), ("o", 12, 13)],
    "wilk": [("=", 2, 19, 8, 3, 9, 20), ("=", 2, 15, 9, 4, 10, 14), ("o", 2, 15), ("o", 8, 15), ("u", 6, 19)],
    "gryf": [("o", 4, 14), ("o", 10, 14)],
    "pegaz": [("=", 6, 17, 6, 4, 8, 20), ("o", 4, 14), ("o", 10, 14), ("u", 8, 18)],
    "kitsune": [("=", 1, 13, 11, 8, 14, 15), ("k", 4, 12, ["y...y", "yy.yy", ".yyy.", "..y.."], {"y": (255, 206, 52)}), ("k", 2, 16, ["wwa...wwa", "w#a...w#a", "a#a...a#a", "aaa...aaa"], {"a": (255, 168, 32)}),
                ("k", 3, 20, ["wwwwwww", "ww###ww", ".ww#ww."], {})],
    # sekretne: po pomniejszeniu ginęły oczy i pyszczki
    "aksolotl": [("k", 6, 11, ["vvvvvvvvvvvvvv"] * 7, {"v": (62, 34, 122)}), ("k", 6, 12, ["ppp.......ppp", "pw#.......pw#", "p##.......p##", "ppp.......ppp"], {"p": (255, 150, 226)}), ("k", 11, 10, [".y.", "yyy", ".y."], {"y": (255, 206, 52)}),
                 ("k", 6, 16, ["rr.........rr", "...p.....p...", "....ppppp...."], {"p": (255, 170, 232), "r": (232, 72, 150)})],
    "kapibara": [("k", 7, 12, ["gggggggggggg"] * 4, {"g": (36, 46, 128)}), ("k", 7, 13, ["fff......fff", "c##......##c", "ccc......ccc"], {"f": (128, 96, 240), "c": (255, 236, 176)}), ("k", 12, 12, ["y"], {"y": (255, 206, 52)}),
                 ("k", 7, 16, [".lllllllll.", "lllllllllll", "lllllllllll", "ll##lll##ll", "lllllllllll", "lll#####lll", "ddddddddddd"], {"l": (160, 140, 250), "d": (116, 98, 210)})],
    "zacmienie": [("k", 3, 11, ["sssssssssssss"] * 10, {"s": (46, 38, 54)}), ("k", 4, 13, ["yy.......yy", ".yy.....yy.", "yyyy...yyyy", "yw#y...yw#y", "y##y...y##y", "oooo...oooo"], {"y": (255, 206, 52), "o": (255, 140, 24)}),
                  ("k", 8, 10, ["yyy", "y#y", "yyy"], {"y": (255, 206, 52)}), ("k", 6, 19, [".gyyyg.", "ggggggg", "gg#g#gg", "yoyoyoy"], {"g": (92, 80, 104), "y": (255, 206, 52), "o": (255, 140, 24)})],
    # muszla na bucie: w tej skali jej żebra się zlewały
    "but13": [("k", 8, 10, ["...wwwww...", ".wwswwwsww.", "wwswwswwsww", "wswwwswwwsw", "wwswwswwsww", ".wwswswsww.", "..wwsssww..", "....www....", "...wwwww..."], {"s": (206, 176, 222)})],
    # skrzydło, piorun, wawrzyn, trójkątny dach i płatek śniegu: po pomniejszeniu zostawały z nich plamy
    "but23": [("K", 2, 5, ["yy...........", "yyyy.........", "jjyyyy.......", "oojjyyyy.....", "yyoojjyyyy...", "jjyyoojjyyy..", ".oojjyyoojjy.", "...oojjyyyyyy", "..yyyoojjyyyy", "...oooyyyjjyy", ".....ooyyyyyo", ".......ooooo."], ZLOTE)],
    "but24": [("=", 8, 11, 12, 11, 17, 15), ("K", 11, 12, ["...jyy", "..jyy.", ".jyy..", "jyyyyo", "..jyo.", ".jo...", "o....."], ZLOTE), ("K", 2, 11, ["..jy.", "jy.yo", "yo.y.", ".jyyy", "jy.yo", "yo.y.", ".jyyy", "..yoo"], ZLOTE)],
    "bramka20": [("k", 13, 3, [".yyyyyyyy.", "yyywwwwyyy"], ZLOTE), ("k", 8, 5, [".....wwwwwwww.....", "..wwwwwwyywwwwww..", "wwwwwwwyyyywwwwwww", "wwwwwwwwyywwwwwwww", "wwwwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwwwww"], ZLOTE)],
    "bramka21": [("=", 10, 5, 10, 6, 8, 6), ("K", 12, 1, ["...jyyy", "..jyyy.", ".jyyy..", "jyyyyyo", "...jyo.", "..jyo..", ".jo....", "o......"], ZLOTE)],
    # na bramie cmentarnej zamiast krzyża śpi kamienny kot, na nagrobkach łapki, tak jak na modelu
    "bramka22": [("x", 11, 0, 14, 5), ("K", 12, 1, ["ww........ww", "www......www", "wwwwwwwwwwww", "wwwwwwwwwwww", "wwwwwwwwwwww", "wdwdwwwwdwdw", "wwdwwwwwwdww", "wwwwwddwwwww", "ssssssssssss"], {"w": (214, 206, 230), "d": (70, 58, 96), "s": (150, 136, 172)})]
                + [("k", x, y, ["sdsds", "sdsds", "dsssd", "sddds", "ddddd", "sddds"], {"s": (184, 172, 204), "d": (70, 58, 96)}) for x, y in ((5, 21), (27, 21))],
    "bramka22_m": [("x", 5, 0, 10, 4), ("K", 6, 1, ["w......w", "ww....ww", "wwwwwwww", "wdwwwwdw", "wwwddwww"], {"w": (214, 206, 230), "d": (70, 58, 96)}), ("=", 3, 13, 2, 1, 5, 13), ("=", 15, 13, 2, 2, 15, 12)],
    # kafle strzałów, obron i krain: w tej skali karty, pyszczki i dom zlewały się w plamy
    "SkillKarty": [("=", 4, 7, 26, 18, 3, 13), ("K", 5, 9, ["wwwwwwwww"] * 2 + ["wwpwpwwww", "wwpwpwwww", "wpwwwpwww", "wwpppwwww", "wpppppwww", "wwpppwwww"] + ["wwwwwwwww"] * 3, {"p": (236, 40, 104)}),
                   ("K", 11, 6, ["wwwwwwwww", "wwbbbwwbw", "wbkbbbbbw", "wbbbbbbbw", "wwbbbwwbw"] + ["wwwwwwwww"] * 7, {"b": (30, 140, 240), "k": N}),
                   ("K", 17, 11, ["wwwwwwwwwww", "wyvvwwwjjyw", "wwvvvvjjjww", "wwvvvvjjjww", "wwoooooooww", "wwokoookoww", "wwoowkwooww", "wwowwwwwoww", "wwvjvjvjvww", "wwwvwjwvwww", "wwwwwwwwwww", "wwwwwwwwwww"],
                    {"y": (255, 160, 20), "v": (138, 40, 214), "j": (255, 196, 30), "o": (255, 140, 40), "k": N}),
                   ("k", 7, 5, ["y..", ".y."], ZLOTE), ("k", 24, 6, ["..y", ".y."], ZLOTE)],
    "SkillLustro": [("K", 18, 11, *PILKA_K)],
    "SkillPoludnie": [("k", 5, 16, ["bbbbbbbbbbbbbbbbbbbb", ".dddddddddddddddddd."], {"b": (168, 84, 36), "d": (96, 40, 20)}), ("k", 10, 19, ["###....###"], {}), ("k", 14, 20, ["pp"], {"p": (236, 84, 90)}), ("k", 13, 21, ["#..#", ".##."], {})],
    "SkillDuchy": [("=", 12, 11, 9, 6, 14, 17), ("k", 13, 11, [".#...#.", "#.#.#.#", ".......", "..###..", "..#r#..", "...#..."], {"#": (34, 60, 22), "r": (240, 80, 60)}), *[("k", x, 12, [".#..#.", ".#..#.", "......", "..##.."], {"#": (52, 14, 82)}) for x in (5, 22)]],
    "SkillSmoki": [("K", 12, 12, *PILKA_K)],
    "SkillFinal": [("K", 18, 10, *PILKA_K)],
    "ObronaDynia": [("k", 9, 15, ["okoooooko", "okkoookko", "okkkokkko", "ooooooooo", "kokokokok", "kkkkkkkkk", "okokokoko"], {"o": (255, 140, 28), "k": (70, 18, 30)})],
    "ObronaDzwon": [("=", 11, 12, 9, 9, 14, 12), ("k", 10, 12, ["##.......##", "#.#.....#.#", "#..#####..#", "#.........#", "#..#...#..#", "#.#.#.#.#.#", "#....#....#", ".#..#.#..#.", "..#######.."], {"#": (124, 62, 14)})],
    "KrainaWidmo": [("=", 6, 9, 11, 14, 5, 12), ("=", 17, 13, 5, 10, 5, 12), ("K", 7, 8, ["......r.........", ".....rrr........", "....rrrrr.......", "....vvgvv.......", "....vgggv...r...", "....vgggv..rrr..", ".r..vvvvv.rrrrr.", "rrr.vvvvv..vgv..", "rrrrrrrrrrrrgv..", ".vvvrrrrrrvvvv..",
                                                                                                "..vgvvvvvvvgvv..", "..vgvvgggvvgvv..", "..vvvvgggvvvvv..", "..vvvvgggvvvvv..", ".sssssssssssss.."], {"r": (98, 58, 164), "v": (164, 114, 226), "g": (214, 255, 70), "s": (168, 150, 196)})],
    "notes7": [("=", 10, 17, 8, 7, 8, 8), ("k", 10, 18, ["...w...", ".w.w.w.", "..www..", "wwwwwww", "..www..", ".w.w.w.", "...w..."], {})],
    "notes9": [("=", 7, 17, 13, 8, 8, 15), ("k", 7, 18, ["y...........y", "yy.........yy", "oyy..bbb..yyo", ".oyy.bcb.yyo.", "..oyyybyyyo..", "....oo.oo...."], {**ZLOTE, "b": (24, 120, 240), "c": (150, 226, 255)})],
    "notes7_m": [("=", 5, 10, 6, 4, 5, 3), ("k", 6, 10, ["w.w.w", ".www.", "w.w.w"], {})],
    "notes9_m": [("=", 4, 9, 8, 6, 6, 3), ("k", 5, 10, ["y.....y", "yy...yy", ".yybyy."], {**ZLOTE, "b": (24, 120, 240)})],
}


def popraw(n, w):
    z, w = w, w.copy()
    for op, x, y, *r in POPRAWKI.get(n, []):
        if op == "=":
            w[y:y + r[1], x:x + r[0]] = z[r[3], r[2]]
        elif op == "x":
            w[y:y + r[1], x:x + r[0]] = 0
        else:
            ks, k = {"o": (["###", "ww#", "###", "###"], {}), "O": (["###", "#w#", "###", "###"], {}), "u": (["..#..", "#.#.#", ".#.#."], {})}.get(op) or r
            r = rys(ks, {"#": CZERN, "w": BIEL, **k})
            naloz(w, obrys(r) if op == "K" else r, x - 2 * (op == "u") - (op == "K"), y - (op == "K"))
    return w


def naloz(w, r, x, y):  # rysunek na obrazku
    d = w[y:y + r.shape[0], x:x + r.shape[1]]
    d[r[..., 3] > 0] = r[r[..., 3] > 0]
    return w


def zwierzak(n):
    w = popraw(n, do(czesc("mix5_zwierzaki", ZWIERZ[n]), 33, 20))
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
        czern = (*CZERN, 255)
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


def szary(w):
    """Zwierzak w szarościach, do barwienia w kodzie (gold, diamond, emerald, ruby): zielony jeż pomnożony przez czerwień wychodził brązowy.
    Tony są rozciągnięte, więc ciemny byk i jasna foka są w wariancie tak samo jasne; obrys, oczy i pyszczek zostają ciemne."""
    w = w.copy()
    c = w[..., :3].astype(float) @ (0.30, 0.59, 0.11)
    m = (w[..., 3] > 0) & (w[..., :3].astype(int).sum(-1) > 150)
    a, b = np.percentile(c[m], (4, 92))
    s = np.where(m, 255 * (0.36 + 0.64 * np.clip((c - a) / max(b - a, 60), 0, 1)), c)
    p = (w[..., 3] > 0) & (w[..., :3] != N).any(-1)
    w[p, :3] = s[p][:, None].round().astype(np.uint8)
    return w


KROL = ["panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune"]  # zwierzaki z kuli za Robux: ikona z obrazu modelu (narzedzia/mix/krol, robi go sklep), bez szarej wersji, bo nie mają wariantów

TAJNE = ["aksolotl", "kapibara", "zacmienie", "flaming", "leniwiec", "motyl"]  # zwierzaki sekretne: tak samo, obrazy robi modele/kostki_sekret.py --render; trzy ostatnie są w RYSOWANE


BOHATEROWIE = ["dwojka", "dama", "jedynka", "dziewiatka"]  # bohaterowie filmu (Katalog.BOHATEROWIE): też w RYSOWANE; bez szarej wersji, bo nie mają wariantów, a nieodkrytego przyciemnia okno INDEX
KLUB = ["kapitan"]  # zwierzak klubowy (Katalog.KLUB): tak samo


def z_modelu(n, bok=32):
    im = Image.open(os.path.join(C11, "narzedzia", "mix", "sekret" if n in TAJNE else "krol", n + ".png")).convert("RGBa")
    im = im.crop(im.getbbox())
    s = bok / max(im.size)
    a = np.asarray(im.resize((round(im.width * s), round(im.height * s)), Image.BOX).convert("RGBA")).copy()
    m = a[..., 3] > 118
    pal, cel = paleta(np.dstack([a[..., :3], np.where(m, 255, 0)]).astype(np.uint8), 24, 12)
    q = np.abs(a[..., None, :3].astype(float) - pal[cel]).sum(-1).argmin(-1)
    o = np.zeros_like(a)
    o[m] = np.concatenate([pal[cel][q[m]].round(), np.full((m.sum(), 1), 255)], 1).astype(np.uint8)
    return popraw(n, przytnij(obrys(o)))


# Trzy najrzadsze zwierzaki (siódma runda): z obrazu modelu pomniejszonego do 32 pikseli zostawała papka (okulary, wskazówki i pyszczki ginęły), więc są narysowane literami, z pozą i barwami modelu (narzedzia/mix/sekret/<id>.png).
# Warstwy od tyłu: (jak, x, y, wiersze); "K" z ciemnym obrysem, "k" bez, "S" z miękkim: na zwierzaku przyciemniona barwa tego, co leży pod spodem, poza nim zwykły.
def pol(ks):  # lewa połowa ze środkową kolumną → cały wiersz
    return [k + k[-2::-1] for k in ks]


GWIAZDA = ["....y....", "....y....", "...yvy...", "yyyyvyyyy", ".ylvvvvo.", "..yvvvo..", "..yvvvo..", ".yvyoyvo.", ".yy...oo."]
RYSOWANE = {
    "flaming": ({"a": (255, 204, 224), "p": (255, 150, 192), "q": (255, 112, 164), "r": (236, 70, 136), "h": (255, 60, 136), "d": (176, 34, 104), "y": (255, 220, 48), "o": (240, 160, 20), "v": (74, 28, 140), "l": (214, 196, 255),
                 "e": (236, 204, 216), "k": (44, 36, 56), "A": (220, 226, 255), "B": (180, 188, 244), "C": (136, 144, 216), "D": (100, 108, 180),
                 "1": (60, 230, 255), "2": (255, 225, 58), "3": (140, 255, 60), "4": (255, 138, 30), "5": (180, 108, 255), "6": (255, 76, 180)}, [
        ("K", 23, 9, ["..11......", ".111.22...", ".11..22...", ".11.222.66", ".11.22.666", ".112226663", ".11226663.", "..122663..", "...2263..."]),  # świecące pióra ogona
        ("K", 12, 23, ["...hhd..", "...hhd..", "..hhhdd.", "...hhd..", "...hh...", "...hh...", "...hh...", "..hhhd..", "hhhhhhdd"]),  # noga
        ("K", 7, 11, ["......qqqqr.........", "......qqqqr.........", "......pqqqr.........", ".....pqqqqr.........", ".....pqqqr..........", "....pqqqr...pppp....", "...pqqqqrpppqqqqqq..",
                      "..pqqqqqqqqqqqqqqqq.", ".ppqqqqqqqqqqqqqqqqr", ".pqqqqqqqqqqqqqqqqqr", ".pqqqqqqqqqqqqqqqqrr", ".qqqqqqqqqqqqqqqqrr.", "..rqqqqqqqqqqqrrrr..", "...rrrrrrrrrrrr....."]),  # szyja i tułów
        ("S", 14, 15, ["...aaaaaa.....", ".aapppppppp...", "aapppppppppqq.", "apppqqqqqqqqqr", "hhhhhhhhhhhhhd", *["11225544663311"] * 3, "112255..663311", "..2255..66..11", "..22....66....", "..22.........."]),  # skrzydło z neonowymi frędzlami
        ("K", 1, 0, [".......hhhh......", ".....hhhh........", "....aaappppp.....", "..aaappppppppq...", ".aaapppppppppqqq.", "aaappppppppqqqqqr", "aappppppppqqqqqqr", "apppppppqqqqqqqqr", "pppppppqqqqqqqqqr", "ppppqqqqqqqqqqqrr",
                     "pqqqqqqqqqqqqqqrr", ".qqqqqqqqqqqqqrr.", "..qqqqqqqqqqqrr..", "...qqqqqqqqqrr..."]),
        ("K", 20, 0, [w for l in (". A B C .", "w A B 6 C", "A w 1 B D", "B 2 A C D", ". B C D .") for w in ["".join(q * 2 for q in l.split())] * 2]),  # kula: każde lusterko to 2 × 2 piksele
        ("S", 0, 3, GWIAZDA), ("S", 10, 3, GWIAZDA),
        ("S", 5, 9, ["....aa..", "...awwe.", "..awwwe.", ".wwwwee.", "wwwwee..", "wwwee...", "kkke....", "kkk.....", ".kk....."])]),
    "leniwiec": ({"s": (206, 216, 246), "b": (128, 152, 244), "j": (164, 184, 255), "c": (92, 116, 220), "n": (38, 32, 80), "t": (84, 104, 196), "k": (44, 52, 112), "r": (255, 156, 196), "g": (255, 244, 216),
                  "P": (214, 170, 255), "p": (176, 112, 255), "q": (124, 64, 208), "T": (156, 164, 208), "Y": (255, 240, 158), "y": (255, 204, 60), "o": (222, 142, 20), "O": (150, 82, 10), "z": (240, 138, 20), "x": (255, 206, 96)}, [
        ("K", 1, 13, [".....jjjjjjjjjjjjjjjjj......", "...jjbbbbbbbbbbbbbbbbbbcc...", "..jbbbbbbbbbbbbbbbbbbbbbbc..", ".jbbbbbbbbbbbbbbbbbbbbbbbbc.", *["jbbbbbbbbbbbbbbbbbbbbbbbbbcc"] * 3, "bbbbbbbbbbbbbbbbbbbbbbbbbbcc", ".bbbbbbbbbbbbbbbbbbbbbbbbcc.",
                      "..cbbbbbbbbbbbbbbbbbbbbbcc..", *["...bbbbbbbbbbbbbbbbbbbbcc..."] * 2, "..jbbbbbbbbbbbbbbbbbbbbbcc..", ".jbbbbbbbbbbbbbbbbbbbbbbbcc.", *["jbbbbbbbbbbbbbbbbbbbbbbbbbcc"] * 2, "bbbbbbbbbbbbbbbbbbbbbbbbbbcc", ".cccccccc.........cccccccc.."]),  # plecy i łapy
        ("K", 0, 4, ["..Y.y..", ".YYyyy.", "Yyy.yyo", ".y...y.", "yyy.yoo", ".yyyoo.", "..y.o.."]),  # zębatka
        ("S", 5, 12, [".......YYYYYy.......", ".....YYYYYYyyyy.....", "...YYYYOOOOOOyyyy...", "..YYYOOzzOOzzOOyyy..", "..YYOzzzzOOzzzzOyy..", ".YYOzzzxxnnxxxxxOyy.", ".YYOzzxxxnnxxxxxOyy.", "YYOzzxxxxnnxxxxxxOyy", "YYOzxxxxxnnxxxxxxOyy", "YYOOOxxxxnnnnnxOOOyo",
                      "YYOOOxxxxynnnnxOOOoo", "YyOxxxxxxxxxxxxxxOoo", "yyOxxxxxxxxxxxxxxOoo", *[".yyOxxxxxxxxxxxxOoo."] * 2, "..yyOxxxxOOxxxxOoo..", "..yyyOOxxOOxxOOooo..", "...yyyyOOOOOOoooo...", ".....yyyyyooooo.....", ".......yyoooo......."]),  # zegar
        *[("k", x, y, r if x < 9 else [w[::-1] for w in r]) for r in (["gggO.", "OOOO.", "ggggO", "OOOO.", "gggO."],) for x, y in ((4, 16), (21, 16), (5, 25), (20, 25))],  # pazury na obręczy
        ("K", 7, 4, ["..jjjjjjjjjjjjj..", ".jbsssssssssssbc.", "jbsssssssssssssbc", "jbttttsssssttttbc", "jtkkkktssstkkkktc", "btYnnyttsttYnnytc", "btYnnytnnntYnnytc", "bbtttsssnssstttbc", "bbrrsnsssssnsrrbc", "bbrrssnnnnnssrrbc", ".bbsssssssssssbc."]),
        ("K", 7, 0, ["....PPPPPPPPPP.....", "..PPppppppppppqq...", ".Pppppppppppppqqqq.", ".wwwwwwwwwwwwwwpqqq", "wwwwwwwwwwwwwwwsqqq", ".ssssssssssssssTqqq", "................qqq"]), ("K", 22, 7, [".YYy.", "YYyyo", "Yyyyo", "yyyoo", ".ooo."])]),  # szlafmyca z pomponem
    "motyl": ({"n": (46, 32, 66), "a": (182, 92, 255), "b": (255, 76, 196), "B": (255, 156, 220), "c": (255, 64, 96), "C": (255, 144, 144), "d": (255, 122, 44), "D": (255, 176, 112), "e": (255, 196, 44), "E": (255, 226, 136), "L": (184, 232, 255),
               "g": (160, 232, 60), "G": (212, 248, 144), "h": (44, 216, 144), "H": (144, 240, 200), "i": (44, 208, 244), "j": (76, 120, 255), "J": (156, 184, 255), "k": (154, 92, 255),
               "u": (255, 250, 255), "U": (220, 208, 240), "r": (255, 148, 212), "R": (236, 100, 180), "Q": (255, 200, 236), "o": (36, 20, 64), "f": (124, 76, 224), "F": (255, 120, 208), "M": (196, 64, 128),
               "1": (255, 132, 196), "2": (255, 184, 112), "3": (255, 224, 104), "4": (128, 236, 148), "5": (100, 212, 252), "6": (120, 220, 255), "7": (72, 176, 240)}, [
        ("K", 0, 1, pol(["..nnnnnn.........", ".nbbbbbnnn.......", "nwcnbbbbbann.....", "nccnbbbbnaaan....", "ncccnbbbnaaaan...", "wcccnnbbnaaaan...", "nccccnBBnaaaan...", ".nccccnBnaaan....", ".wnnCCCnnLLLn....", ".ndddnnnnLLLLn...", ".nddddDDnLLLLn...", "..wnnDDDnLLLLn...",
                         "..neennnnLLLn....", "...neeeEEnLLn....", "....wneeEEnnn....", "...nnnnnnnnn.....", "..nggggGGnLLn....", ".wnnggggGnLLLn...", ".nhhnnnnnnLLLn...", ".nhhhhHHnLLLn....", "..nhhhhHnJJLn....", "..wnnnnnJJJn.....", "...niiinjJJn.....", "...niiinjjJn.....", "....wnnnjjn......",
                         ".....nkkjjn......", ".....nkkkn.......", ".....wnkn........", "......nn........."])),  # skrzydła jak witraż
        ("K", 14, 22, ["11111", "22222", "22222", "33333", ".333.", ".444.", ".444.", ".555.", "..5.."]),
        ("k", 11, 2, ["n.........n", "n.........n", ".n.......n.", ".n.......n.", "..n.....n.."]), ("K", 9, 0, [".Q.", "Qrr", "rrR", ".R."]), ("K", 21, 0, [".Q.", "Qrr", "rrR", ".R."]),  # czułki z kryształami
        ("K", 10, 6, ["....QrrrR....", "..QrrrrrrrR..", ".QrrrrrrrrrR.", "QrrrrrrrrrrrR", "roooorrroooor", "uowwouuuowwoU", "uowfouuuowfoU", "uoffouuuoffoU", "uoFFouuuoFFoU", "urruuMuMuurrU", "uuuuuuMuuuuUU", ".UUUUUUUUUUU."]),
        ("K", 11, 18, ["rrQrrrrrQRR", ".uuuuuuuUU.", "uuu.....uUU", ".uu.....UU."]), ("K", 14, 18, ["..w..", ".w66.", "w6667", "66677", ".677.", "..7.."])]),  # łapki z pryzmatem
    # bohaterowie filmu (dziewiąta runda): modele/kostki_bohaterowie.py
    "dwojka": ({"a": (150, 166, 224), "b": (112, 126, 186), "c": (80, 92, 148), "e": (212, 220, 240), "k": (26, 20, 62), "i": (44, 92, 226), "I": (112, 188, 255), "o": (255, 164, 44), "O": (226, 112, 18),
                "r": (246, 48, 64), "R": (182, 20, 50), "l": (255, 112, 112), "y": (255, 208, 72), "Y": (214, 140, 24), "p": (255, 168, 178)}, [
        ("K", 22, 15, [".....lrrr....", "..llrrrrrry..", "llrrrrrRryyr.", "rrrrRRR..yyrr", "rRRR......rR.", "R............"]),  # koniec szalika na wietrze
        ("K", 6, 28, [".oooo.", "oooooo", "OoOoOo"]), ("K", 14, 28, [".oooo.", "oooooo", "OoOoOo"]),
        ("K", 3, 20, ["...bbwwwwwwwwwwwcc...", "..bbbwwwwwwwwwwwccc..", ".bbbwwwwwwwwwwwwwccc.", "bbbbwwwwwwwwwwwwwcccc", "bbc.wwwwwwwwwwwww.bcc", ".c..ewwwwwwwwwwwe..c.", "....eewwwwwwwwwee....", ".....eeewwwwweee....."]),  # brzuszek i skrzydełka
        ("K", 7, 0, ["..aab.....", "...aab....", ".b..abb.b.", ".bb.abbbb.", "..bbabbb.."]),  # czubek
        ("K", 1, 4, ["......aaaaaaaaaaaa......", "....aaaaaaabbbbbbbbb....", "..aaaabbbbbbbbbbbbbbcc..", ".aabbwwwwbbbbbbwwwwbbcc.", ".abwwwwwwwbbbbwwwwwwwbc.", "abwwwwwwwwwbbwwwwwwwwwbc", *["abwwwwwwwwwwwwwwwwwwwwbc"] * 5,
                     "abppwwwwwwwwwwwwwwwwppbc", ".bpppwwwwwwwwwwwwwwpppc.", "..bpwwwwwwwwwwwwwwwwpc.."]),
        *[("k", x, 8, ["..kkkk..", ".kwwkik.", "kwwwkkik", "kwwwkkik", "kiwkkkIk", "kiikkwIk", ".kiIIIk.", "..kkkk.."]) for x in (3, 15)],
        ("k", 10, 13, ["..oo..", ".oooo.", "oooooo", ".OOOO."]),
        ("K", 3, 18, ["llrrrrrrrrrrrrrrrrrr", "rrRrrrRrrrRrrrRrrrRR", ".RRRRRRRRRRRRRRRRRR."]),
        ("K", 5, 17, ["yyyy", "yYYy", "yyyy", "YYYY"])]),  # złoty węzeł
    "dama": ({"p": (255, 92, 176), "P": (226, 44, 140), "q": (255, 156, 212), "d": (160, 20, 104), "v": (156, 88, 240), "V": (112, 52, 200), "u": (190, 132, 255), "f": (226, 200, 255), "F": (196, 160, 244),
              "k": (36, 14, 64), "y": (255, 214, 84), "Y": (216, 142, 24), "m": (255, 40, 120), "e": (232, 208, 224), "L": (206, 20, 96)}, [
        *[("K", x if lewa else 28 - x, y, [w if lewa else w[::-1] for w in [".w.w.w.", "wewewe.", "wewewew", "pqpqpww", "pqqqpw.", "ppqpp..", ".yYy..."]]) for x, y in ((3, 26), (0, 18), (0, 10), (2, 3)) for lewa in (True, False)],  # osiem rękawic bramkarskich
        ("K", 11, 27, ["..pvvkkkvvp..", ".ppvvykyvvpp.", "pppvvkykvvppp", "VVVVVVVVVVVVV", "VvvvvvvvvvvvV"]),
        ("K", 7, 0, pol(["qq.........", "pqq........", "ppqq.......", "Pppqq......", "Ppppqq.....", ".Ppppqqq...", ".PPpppppqqq", "..PPppppppp", "...PPPppppp", ".....PPPPPd"])),  # kokarda jak rogi
        ("K", 9, 12, ["....vvvvvvvvv....", "..uvvvvvvvvvvvV..", ".uvyyyyyyyyyyyvV.", ".uywmywmywmywmyV.", "uvywwywwywwywwyvV", "uvfyyyyyyyyyyyfvV", "ufkkkkkffkkkkkfvV", "ufvvvvvffvvvvvfFV", "ufkwmkwffwkmwkfFV", "uffwmmwffwmmwffFV",
                     "ufffffffffffffpFV", ".uqqfffmfmfmfqFV.", ".uFffffmLLLmfFFV.", "..uFFfffmmfFFFV..", "....uuFFFFFVV...."]),  # małe oczy w diademie i półprzymknięte duże
        ("K", 15, 7, [".qpp.", "qpppP", "ppppP", ".PPP."])]),
    "jedynka": ({"h": (150, 138, 226), "f": (108, 94, 188), "F": (66, 52, 132), "s": (222, 210, 255), "S": (186, 170, 236), "e": (200, 206, 232), "y": (255, 200, 56), "Y": (218, 142, 24), "r": (246, 48, 64), "R": (182, 20, 50), "l": (255, 112, 112), "k": (26, 20, 62), "v": (126, 58, 226), "V": (198, 142, 255), "p": (255, 150, 186), "m": (120, 20, 60)}, [
        ("K", 4, 19, ["..lrrrrrrrrrrrrrrrrrrrrrR..", ".lrrrrrrrrrrrrrrrrrrrrrrRR.", "lrrrrrrrrrrrrrrrrrrrrrrrrRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR", "rrrrrrrrrrrrrrrrrrrrrrrrRRR"]), ("K", 9, 30, ["yyyyyyyy.yyyyyyYY", "FFFFFFFF.FFFFFFFF"]), ("k", 14, 23, ["...ww..", "..www..", "...ww..", "...ww..", "...ww..", "..wwww."]),  # koszulka z jedynką
        ("K", 8, 0, [".........hh........", ".......hhfff.......", "....hhhhhffffff....", "..hhhhhhffffffffff.", ".hhhhhhffffffffffF.", ".hhhhfffffffffffFF.", "hhhfffFFfffFFffffFF", "hhfFFFssssssssFFFFF", "sfFssssssssssssssFS", "sfsssssssssssssssFS", "sfsssssssssssssssFS", "sfsssssssssssssssFS", ".fsssssssssssssssF.", ".fsssssssssssssssF.", ".fppsssssssssssppF.", ".fsssssssssssssssF.", ".Fsssssssssssssssf.", "..sssssssssssssss..", "..skwkwkwkwkwkwks..", "..sSkkkkkkkkkkkSs..", "..ssssssssssssssS..", "...SSSSSSSSSSSSS..."]),
        *[("k", x, 7, ["..kkk..", ".kvvvk.", "kwwvvvk", "kwwkkvk", "kvkkkwk", "kvvkVVk", ".kVVVk.", "..kkk.."]) for x in (10, 18)], ("k", 15, 16, ["k...k"]),  # dobre oczy
        ("K", 10, 16, [".w.", "ww.", "ww.", "wwe"]), ("K", 22, 16, [".w.", ".ww", ".ww", "eww"]),  # kły
        *[("K", x, 17, w) for x, w in (lambda r: ((0, r), (24, [k[::-1] for k in r])))([".w.w.w.w...", "wewewewe...", "wewewewe...", "wewewewe...", "wewewewe.ww", "wwwwwwwewww", "wwwwwwwwwwe", "wyyyyywwwe.", "wyyyyywwe..", "wyyyyywwe..", "wYYYYYwe...", "ewwwwwee...", ".eeeeee....", ".yyyyyy....", ".YYYYYY...."])]]),  # rękawice bramkarskie
    "dziewiatka": ({"a": (128, 122, 246), "b": (84, 74, 200), "c": (56, 44, 146), "y": (255, 200, 56), "Y": (222, 146, 24), "o": (255, 138, 28), "e": (255, 244, 222), "E": (232, 208, 178), "v": (146, 78, 246), "u": (176, 108, 255), "r": (246, 48, 64), "R": (182, 20, 50), "k": (26, 18, 56), "g": (255, 190, 40), "G": (232, 120, 16), "m": (110, 24, 70), "q": (255, 60, 90)}, [
        ("K", 0, 0, ["...................................", "...................................", "...................................", "...................................", "...................................", "...........eEE.......eee...........", "...........eeE.......eee...........", "..........eeeEy.....yeeEE..........", "......eEE..eyyy.....yyyE..eee......", "......eeEkyyyyoo...ooyyyykeee......", ".....eeeeykyoooo...ooooykyeeEE.....", "......eyyykooooo...oooookyyyE......", "....E.yyyokoooooo.ooooookoyyy.e....", "..eeEEkyoookoooov.vooookoooykeeee..", "..eeeyykoookovvvkvvvvvokoookyyeeE..", "..eeeyyokoookvvvkvvvvvkoookoyyEEE..", "....yyoookovkvvvkvvvvvkvokoooyy....", "..E.kyoookkvkvvkvvvvvvkvkkoooyk.e..", "EEEEykkoookkvkvkvvvvvkvkkoookkyeeee", "eeeyyokkkvvkvkvvv.vvvkvkvvkkkoyyeee", ".eeyyoookkvvkkvv...vvkkvvkkoooyyEE.", "...yyoooovkkvkv.....vkvkkvooooyy...", ".......oovvvkkv.....vkkvvvoo.......", "..............v.....v..............", "...................................", "...................................", "...................................", "...................................", "...................................", "...................................", "...................................", "...................................", "..................................."]),  # osiem ogonów, dziewiąty stoi za głową
        ("K", 10, 21, ["..rrrrrrrrrrr..", "rrrrrwwwwrrrrRR", "rrrrwwrrwwrrRRR", "wwrrwwrrwwrrRww", "bbrrrwwwwwrrRcc", "yyrrrrrrwwrRRYY", "ww.rrwwwwrrRR.w", "ww.wwwwwwwwww.w"]), ("K", 12, 29, [".wwww.wwww.", ".wwww.wwww.", "yyyyy.yyyyy"]),  # koszulka z dziewiątką
        ("K", 9, 3, ["yy.............yy", "bbb...........bbb", "byb...........byb", "byyb.........byyb", "bbyyb.......byybb", "bbbbbbbbbbbbbbbbb", "aaaaaaaaaabbbbbbb", "aabbbbbbbbbbbbbcc", "abbbbbbbbbbbbbbcc", "abbbbbbbbbbbbbbcc", "abbbbbbbbbbbbbbcc", "ybbbbbbbbbbbbbbcy", "yybbbbbbbbbbbbbyy", "yyyyyyyyyyyyyyyyY", "yyyyyyyyyyyyyyyYY", ".yyyyyyyyyyyyyYY.", "..yyyyyyyyyyyYY..", "....YYYYYYYYY...."]),
        *[("k", x, 11, ["kkkkkkk", "kuuuuuk", "kkkkkkk", "kwgkgwk", "kwGkGwk", ".wwkww."]) for x in (10, 18)], ("k", 10, 9, ["yyyyy.....yyyyy"]),  # półprzymknięte oczy i brwi
        ("K", 13, 16, ["..kkkkk..", ".eekkkee.", "eeeekeeeE", "eeeeeeemE", ".eemmmmE."]), ("K", 13, 1, ["y..y.y..y", "yy.yyy.yy", "yyyyyyyyY", "yyyqqyyYY", "YYYYYYYYY"])]),  # pyszczek i korona
}

# zwierzak klubowy: corgi z opaską kapitana i szalikiem w barwach klubu (model: modele/kostki_klub.py)
UCHO = ["..lll....", ".llooo...", ".lppoo...", "llpppoo..", "lopppooo.", "loqpppoo.", "loqqpppoo", "looqqpppo", ".loqqqppo", ".looqqqpo", "..looqqqo", "..loooooo"]
RYSOWANE["kapitan"] = ({"l": (255, 200, 112), "o": (250, 158, 58), "O": (212, 118, 34), "e": (226, 214, 208), "p": (255, 160, 170), "q": (232, 118, 138), "r": (255, 170, 172), "v": (144, 70, 255), "V": (98, 36, 200), "u": (188, 132, 255), "g": (255, 208, 64),
                        "G": (218, 152, 24), "k": (40, 24, 48), "b": (150, 84, 60), "n": (78, 34, 44), "N": (140, 80, 84), "t": (255, 104, 140), "T": (216, 60, 104)}, [
    ("K", 23, 14, ["......uuuvg...", "...uuuvvvgg.w.", ".gguvvvvVgGvv.", "uggvvvVVV.Vvvw", "vgGvVV.....VV.", "vGGV.......w.w", "VV............"]),  # koniec szalika na wietrze
    ("K", 7, 24, ["oowwwwwwwwwwwwwOO", "oowwwwwwwwwwwwwOO", "oowwwwwwwwwwwwwOO", "oowwwwwweewwwwwOO", "OowwwwweeewwwwwOO", ".Owwwwwe.ewwwwwO.", ".wwwwwww.wwwwwww.", ".wewewew.wewewew."]),  # pierś i łapy
    ("S", 17, 26, ["gVVVgG", "gVgggG", "gVgggG", "gVVVGG"]),  # opaska z literą C
    ("K", 2, 0, UCHO), ("K", 20, 0, [k[::-1].replace("l", "o") for k in UCHO]),
    ("K", 8, 20, ["uuuggvvvvvvggVV", "uuuggvvvvvvggVV", "uuuggvvvvvvggVV", "vvvggvvvvvvggVV", ".vvGGvvvvvVGGV."]),  # szalik
    ("K", 4, 6, [".......lllwwwlll.......", "....llllllwwwoooooo....", "..lllooooowwwooooooOO..", ".llowwooowwwwwooowwoOO.", ".looooooowwwwwoooooooO.", *["looooooowwwwwwwooooooOO"] * 3, "loooooowwwwwwwwwoooooOO", "looooowwwwwwwwwwwooooOO",
                 "orrrowwwwwwwwwwwwwOrrrO", "rrrrwwwwwwwwwwwwwwwrrrr", ".OOwwwwwwwwwwwwwwwwwOO.", "..ewwwwwwwwwwwwwwwwwe..", "...eewwwwwwwwwwwwwee..."]),
    *[("k", x, 10, [".kkk.", "kwwkk", "kwwkk", "kkkkk", "kkkbk", ".kbb."]) for x in (7, 19)], ("k", 13, 14, ["nNNnn", "nnnnn", ".nnn."]), ("k", 12, 17, ["n..n..n", ".nn.nn."]),
    ("K", 14, 20, ["ttt", "ttT", "ttT", ".T."])])  # język


def rysowany(n):
    barwy_, warstwy = RYSOWANE[n]
    w = np.zeros((40, 40, 4), np.uint8)
    for jak, x, y, ks in warstwy:
        r = rys(ks, {"w": BIEL, **barwy_})
        if jak == "k":
            naloz(w, r, x + 2, y + 2)
            continue
        o = obrys(r)
        d = w[y + 1:y + 1 + o.shape[0], x + 1:x + 1 + o.shape[1]]
        m = (np.pad(r[..., 3], 1) == 0) & (o[..., 3] > 0) & (d[..., 3] > 0) & (d[..., :3].astype(int).sum(-1) > 200)
        if jak == "S":
            o[m, :3] = d[m, :3] * np.array([0.62, 0.36, 0.58])
        naloz(w, o, x + 1, y + 1)
    return przytnij(w)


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
    "SkillLod": ((14, 40, 130), {"w": BIEL, "k": (36, 34, 62), "c": (168, 236, 255), "b": (72, 176, 248)}, [
        "..........ccc", ".b.....cccbc.", ".....cccbbcc.", "...cccbbccb..", "..cwwwwwcb.b.", ".cwwkkkwwc...", ".wwwkkkwwwb..",
        ".wwwwkwwwwc..", ".kkwwwwwkkc.b", ".kkwwwwwkkb..", "..kwwkwwkc...", "b..wkkkwc.b..", "....ccc......"]),
    "SkillGrom": ((46, 16, 92), {"y": (255, 204, 20), "k": (38, 14, 62), "c": (92, 232, 255), "w": BIEL}, [
        ".yy.......yy.", ".yyy.yky.yyy.", ".ywyyykyyywy.", "..yyyykyyyy..", ".yykyyyyykyy.", ".kyyyyyyyyyk.", ".yyccykyccyy.",
        ".kyycyyycyyk.", ".yyywwkwwyyy.", "..ywwwkwwwy..", "..ywkkkkkwy..", "...wwkkkww...", "....wwwww...."]),
    "SkillPryzmat": ((28, 10, 90), {"l": (176, 164, 255), "w": BIEL, "r": (255, 72, 84), "o": (255, 150, 40), "y": (255, 224, 60), "g": (104, 214, 72), "c": (64, 208, 255), "m": (236, 88, 232)}, [
        ".............", ".....w.......", "....wl......r", "....wll...rrr", "...wlll.rrroo", "wwwwwllroooyy", "..wllwllyyygg",
        "..wlllllgggcc", ".wllllllccccc", ".wlllllllmmmm", "wlllllllll.mm", "wwwwwwwwwww..", "............."]),
    "SkillFeniks": ((108, 6, 26), {"y": (255, 212, 20), "o": (255, 136, 10), "r": (255, 60, 14)}, [
        "y...........y", "yy....yy...yy", "yyy..yyo..yyy", "oyyy..yy.yyyo", "ooyyy.yyyyyoo", "rooyyyryyyoor", ".rooyrrryoor.",
        "..roorrroor..", "...rorrror...", ".....oro.....", "r...yoooy...r", "rr..y.o.y..rr", ".r....y....r."]),
    "SkillLew": ((40, 4, 44), {"m": (255, 60, 150), "o": (255, 140, 10), "y": (255, 204, 30), "l": (255, 236, 140), "k": (50, 12, 30)}, [
        "m.....y.....m", ".m..yyoyy..m.", "..yyoooooyy..", ".yooyyyyyooy.", ".yoyyylyyyoy.", "yooykklkkyooy", ".yoyyylyyyoy.",
        "yooyylllyyooy", ".yoolkkklooy.", ".yyollklloyy.", "..yyollloyy..", ".m..yyoyy..m.", "m.....y.....m"]),
    "SkillKraken": ((10, 22, 96), {"p": (178, 62, 224), "l": (240, 184, 255), "w": BIEL, "k": (24, 10, 52)}, [
        "....ppppp....", "...ppppppp...", "...pwwpwwp...", "...pkwpwkp...", ".p.ppppppp.p.", "pp..ppppp..pp", "p..ppwkwpp..p",
        "pp.pwwkwwp.pp", ".pppkwwwkppp.", "..ppwwkwwpp..", ".p..wkkkw..p.", "pp.pp...pp.pp", "lpp..ppp..ppl"]),
    "SkillWir": ((4, 44, 62), {"t": (40, 214, 194), "w": BIEL, "k": (36, 34, 62)}, [
        "tttttttttttt.", ".wwwwwwwwwwww", "..tttttttttt.", "..wwwwwwwww..", "...ttttttt...", "...wwwwwww...", "....ttttt....",
        "....wwwww....", ".....ttt.....", "....wwkww....", "....wkkkw....", "....wwkww....", ".....www....."]),
    "SkillCien": ((150, 78, 232), {"k": (24, 12, 40), "w": BIEL, "m": (255, 96, 236)}, [
        "..k.......k..", "..kk.....kk..", "..kkk...kkk..", "..kkkkkkkkk..", ".kkkkkkkkkkk.", ".kwwkkkkkwwk.", ".kkwwkkkwwkk.",
        ".kkkkkkkkkkk.", "..kkkkkkkkk..", "mmmmmmmmmmm..", ".mmmmmmmmmmmm", "..kkkkkkk.mm.", ".kkkkkkkkk..m"]),
    "SkillPixel": ((38, 8, 56), {"w": BIEL, "k": (40, 34, 56), "c": (60, 226, 255), "m": (255, 62, 196)}, [
        "..www......c.", ".wwkkw.m.c...", "wwwkkwwc...m.", "wkwwwwwcc.m..", "kkwwwkwmm....", "kkwwkkkwccm.c", "wkwwkkkmm..m.",
        "wwwwwkwwcc...", "wwwwwwwm...c.", "wwkkwwwcc.m..", ".wkkkw.m.....", "..wkw...c..m.", ".......m....."]),
    "SkillPociag": ((66, 8, 38), {"w": BIEL, "r": (232, 40, 52), "k": (36, 26, 58), "b": (120, 200, 255), "y": (255, 214, 60), "o": (255, 150, 40)}, [
        ".r.........r.", ".rr..www..rr.", ".rwwwwwwwwwr.", ".wwwwwwwwwww.", "wwkkkkkkkkkww", "wwkbbkkkkkkww", "wwkkkkkkkkkww",
        "wwwwwwwwwwwww", "wyywwwwwwwyyw", "wyywwwwwwwyyw", "rrrrrrrrrrrrr", ".rrrrrrrrrrr.", "..o.o...o.o.."]),
    "SkillMech": ((64, 26, 10), {"o": (255, 146, 24), "w": BIEL, "r": (236, 48, 48), "k": (34, 24, 48), "c": (70, 236, 255), "g": (150, 146, 176)}, [
        "o...........o", "oo...rrr...oo", "ooo.wrrrw.ooo", "oowwwwrwwwwoo", "oowwwwwwwwwoo", "okkkwwwwwkkko", "okcckwwwkccko",
        "ookkkwwwkkkoo", "ooowwwrwwwooo", ".oowwkkkwwoo.", "..owwwwwwwo..", "..gwwkkkwwg..", "...ggwwwgg..."]),
    "SkillKsiezyc": ((52, 22, 104), {"y": (255, 226, 112), "o": (226, 172, 56), "k": (26, 12, 44), "f": (255, 134, 24), "p": (150, 84, 224)}, [
        "....yyyy..fff", "..yyyyyyyffff", ".yyoyyyyyyff.", ".yooyyyoyyyf.", "yyyyyyyyyyyy.", "yyyyyoyyyoyy.", "yyykyyyyyyyy.",
        "yykkyyyyoyyy.", ".kkkkyyyyyy..", "..kkkyyyyyy..", "..kkkkyyyp.pp", ".kkkkkk.pppp.", "kkkkkkkkkpppp"]),
    "SkillRydwan": ((104, 8, 22), {"y": (255, 208, 40), "o": (255, 138, 16), "l": (255, 248, 200)}, [
        "..y...y...y..", "...y.....y...", "....ooooo....", "y..ooyyyoo..y", "..ooy.y.yoo..", "..oyy.y.yyo..", "..oyyylyyyo..",
        "..oyy.y.yyo..", "..ooy.y.yoo..", "y..ooyyyoo..y", "....ooooo....", "...y.....y...", "..y...y...y.."]),
    "SkillOtchlan": ((14, 18, 78), {"b": (70, 112, 246), "l": (226, 236, 255), "k": (10, 8, 40), "s": (255, 224, 110), "c": (124, 236, 246)}, [
        "s.......bbbbb", "......bbbbkbl", "....bbbbbbbll", "...bbbbbbllll", "..bbbbbblll..", "..bbbbblll..s", ".bbbbbbll....",
        ".bbb.bb......", "bbb...b...s..", "b.b..........", "b..c..cc..c..", ".cccccccccccc", "ccccccccccccc"]),
    "SkillLotos": ((12, 10, 20), {"w": BIEL, "l": (206, 188, 214), "y": (255, 204, 50), "r": (226, 36, 56), "g": (96, 92, 122)}, [
        ".............", "......w......", ".....www.....", "..w..wlw..w..", "..ww.wlw.ww..", "w.wlwwlwwlw.w", "wwwlwyyywlwww",
        "wlwwlyyylwwlw", ".wlwwlwlwwlw.", "..wwwwwwwww..", "....wwwww....", ".ggggggggggg.", "...gg...rr.g."]),
    "SkillGeneza": ((38, 12, 78), {"y": (255, 208, 48), "w": (255, 250, 214), "o": (224, 132, 16)}, [
        "...yy...yy...", "..yyyy.yyyy..", "..yyyy.yyyy..", "yy.yy...yy.yy", "yyy..yyy..yyy", "yyy.yyyyy.yyy", ".y.yyyyyyy.y.",
        "..yyywwwyyy..", "..yywwwwwyy..", "..yyywwwyyy..", "...yyyyyyy...", "o...........o", ".oooo...oooo."]),
    "SkillKarty": ((18, 26, 96), {"w": BIEL, "b": (72, 176, 248), "c": (168, 226, 255), "p": (255, 72, 120), "y": (255, 204, 40)}, [
        "y...........y", ".bbbbb.......", ".bccwwwwwwwww", ".bcbwwppwppww", ".bccwwppwppww", ".bcbppwwwwwpp", ".bccppwpppwpp",
        ".bcbwwpppppww", ".bccwwpppppww", ".bcbwwpppppww", ".bccwwwwwwwww", ".bbbwwwwwwwww", "............."]),
    "SkillLustro": ((40, 18, 104), {"s": (206, 208, 232), "g": (120, 168, 240), "l": (212, 236, 255), "w": BIEL, "k": (40, 34, 56), "c": (70, 214, 255)}, [
        "sssssss..l...", "slgglgs...l..", "sggl.gs.l....", "sgl.g...www..", "slg...cwwwww.", "sg..cccwkkwww", "sgg..cwwkkkww",
        "sg..cccwkkwww", "slg...cwwwww.", "sgl.g...www..", "sggl.gs.l....", "slgglgs...l..", "sssssss..l..."]),
    "SkillSzachy": ((44, 16, 78), {"y": (255, 204, 40), "l": (255, 242, 158), "o": (214, 132, 12), "p": (255, 130, 90)}, [
        "......l......", ".y...lyy...y.", ".yy...y...yy.", ".ypy.lyy.ypo.", ".lyyyyyyyyyo.", "..lyyyyyyyo..", "...ooooooo...",
        ".....lyo.....", ".....lyo.....", ".....lyo.....", "....lyyyo....", "..lyyyyyyyo..", "..ooooooooo.."]),
    "SkillPoludnie": ((96, 14, 34), {"s": (255, 176, 36), "b": (132, 66, 30), "d": (78, 32, 16), "y": (255, 224, 110), "o": (255, 146, 40), "w": BIEL, "k": (44, 18, 30), "r": (230, 40, 48)}, [
        "...sssssss...", "..ssbbsbbss..", ".ssbbbbbbbss.", ".ssbbbbbbbss.", "b.syyyyyyys.b", "bbbbbbbbbbbbb", ".ddddddddddd.",
        "..ooooooooo..", "..okkoookko..", "..oowwkwwoo..", "..oowkwkwoo..", ".rrrrrrrrrrr.", "...rrrrrrr..."]),
    "SkillDuchy": ((36, 14, 72), {"g": (150, 240, 60), "l": (222, 255, 150), "k": (30, 50, 24), "y": (255, 204, 40), "p": (212, 120, 255), "v": (150, 60, 224)}, [
        "......y......", "....yyyyy....", "...lgggggg...", "p..lggggggg.p", "pp.gkgggkg.pp", "vp.kgkgkgk.pv", "vv.ggggggg.vv",
        ".v.ggkkkgg.v.", "...gggkggg...", "....ggggg....", ".....ggg.....", "...g.gg......", "....gg......."]),
    "SkillSmoki": ((26, 8, 40), {"g": (56, 214, 146), "l": (170, 255, 206), "r": (240, 48, 72), "m": (255, 150, 160), "w": BIEL, "k": (40, 34, 56), "y": (255, 224, 60)}, [
        "...ggggg.l.l.", "..gggggggggg.", ".ggg...gygggg", ".gg....gggggl", "gg...www...rr", "gg..wwkww..rr", "gg..wkkkw..rr",
        "gg..wwkww..rr", "gg...www...rr", "mrrrrr....rr.", "rrrryr...rrr.", ".rrrrrrrrrr..", ".m.m.rrrrr..."]),
    "SkillSen": ((18, 18, 74), {"y": (255, 212, 70), "o": (255, 156, 50), "w": BIEL, "k": (60, 24, 30), "s": (190, 220, 255), "d": (222, 160, 30)}, [
        "...yyyy....s.", "..yyyy....sss", ".yyyy......s.", ".yyy...o...o.", "yyyy...oo.oo.", "yyyy...ooooo.", "yyyyooookokk.",
        "yyyooooowwko.", "yyyyooooooo..", ".yyyyyyyyyyyd", ".dyyyyyyyyyd.", "..ddyyyyydd..", "....ddddd...."]),
    "SkillFinal": ((14, 12, 22), {"w": BIEL, "g": (150, 146, 160), "k": (40, 34, 56), "r": (255, 60, 60), "o": (255, 150, 36), "y": (255, 224, 60), "c": (60, 206, 255), "m": (190, 90, 255)}, [
        "wwwwww....y..", "wggwgw.r..y.c", "wggwww..o.y.c", "wwwww..o.y.c.", "wgwgw.rowwwc.", "wwwggwrwwkwwm", "wggww.rwkkkwm",
        "wggwwwrwwkwwm", "wwwww.rowwwc.", "wgwgw..o.y.c.", "wggwww..o.y.c", "wwwwgw.r..y.c", "wwwwww....y.."]),
    "SkillSekret": ((18, 12, 28), {"y": (255, 208, 48), "o": (214, 124, 12)}, [
        "....yyyyy....", "...yyyyyyy...", "..yyy...yyy..", "..yyo...yyy..", "..oo....yyy..", ".......yyyo..", "......yyyo...",
        ".....yyyo....", ".....yyo.....", ".....ooo.....", ".............", ".....yyy.....", ".....yyo....."]),
}


def maly_skill(n):  # znak 13 × 13 w ramce barwy kafla
    a = czesc("mix3_skille", SKILLE[n])
    h, w = a.shape[:2]
    rama = np.median(a[int(h * .083):int(h * .095), int(w * .3):int(w * .7), :3].reshape(-1, 3), 0)
    tlo, k, ks = MALE.get(n, (N, {}, [""]))
    p = dict(W=np.minimum(255, rama * 1.25), J=np.minimum(255, rama * 1.12), M=rama, C=rama * 0.8, D=rama * 0.6)
    c = Plotno(17, 17)
    c.pole(1, 0, 15, 17, p["M"])
    c.pole(0, 1, 17, 15, p["M"])
    c.pole(1, 0, 15, 1, p["W"])
    c.pole(0, 1, 1, 15, p["J"])
    c.pole(-1, 1, 1, 15, p["C"])
    c.pole(1, -1, 15, 1, p["D"])
    c.a[2:-2, 2:-2] = pixele(czesc("", Z_BLENDERA[n][1]), 30, 24) if n in Z_BLENDERA else rys(ks, k, tlo)
    if n in SEKRETNE:  # czarna ramka ze złotymi rogami, jak na arkuszu
        for x, y, b in ((1, 0, "W"), (0, 1, "W"), (13, 0, "J"), (16, 1, "J"), (1, 16, "M"), (0, 13, "M"), (13, 16, "C"), (16, 13, "C")):
            c.pole(x, y, 3 if y in (0, 16) else 1, 1 if y in (0, 16) else 3, ZLOTA[b])
        for x, y in ((1, 1), (15, 1), (1, 15), (15, 15)):
            c.pole(x, y, 1, 1, ZLOTA["M"])
    return obrys(c.a)


# obraz skilla w obręczy przycisku strzału: numer obręczy (jak OBRECZE w Hud.luau), środek i szerokość wycinka w ułamkach kafla
OKRAGLE = {"SkillZwykly": (1, .64, .46, .74), "SkillDzwiek": (1, .50, .50, .90), "SkillKlebek": (2, .50, .47, .86), "SkillCzas": (2, .42, .52, .88), "SkillZycia": (3, .50, .48, .92), "SkillSmok": (3, .50, .46, .96),
           "SkillLod": (2, .50, .50, .92), "SkillGrom": (3, .50, .48, .94), "SkillPryzmat": (3, .52, .50, .96), "SkillFeniks": (3, .50, .46, .94), "SkillLew": (3, .50, .48, .86),
           "SkillKraken": (2, .50, .50, .94), "SkillWir": (3, .50, .50, .94), "SkillCien": (3, .50, .49, .94), "SkillPixel": (3, .49, .50, .94), "SkillPociag": (3, .52, .50, .92), "SkillMech": (3, .50, .50, .92),
           "SkillKsiezyc": (3, .50, .50, .94), "SkillRydwan": (3, .53, .50, .94), "SkillOtchlan": (3, .50, .49, .94), "SkillLotos": (3, .50, .52, .92), "SkillGeneza": (3, .50, .50, .94),
           "SkillKarty": (2, .50, .50, .94), "SkillLustro": (3, .54, .50, .94), "SkillSzachy": (3, .50, .50, .94), "SkillPoludnie": (3, .50, .60, .94), "SkillDuchy": (3, .50, .50, .92),
           "SkillSmoki": (3, .50, .50, .94), "SkillSen": (3, .47, .49, .92), "SkillFinal": (3, .52, .50, .92), "SkillSkrzydla": (3, .50, .50, 1), "SkillMidas": (3, .50, .50, 1), "SkillBracia": (3, .50, .50, 1),
           **{n: (3, .50, .50, 1) for n in NOWE_14}}  # lew: Slot4 ma ten sam otwór co Slot3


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
    if n in Z_BLENDERA:  # narysowana od razu w siatce otworu
        q = pixele(czesc("", Z_BLENDERA[n][0]), 20, 28)
        q[~dziura] = 0
        q[dziura & ~nd.binary_erosion(dziura)] = (*N, 255)
        return q
    b = a[int(h * .125):int(h * .875), int(w * .125):int(w * .875), :3]
    tlo = np.median(np.concatenate([b[:, 4], b[:, -4]]), 0) if n != "SkillZwykly" else (38, 146, 255)
    tlo = {"SkillMech": (30, 8, 30), "SkillKsiezyc": (36, 8, 52), "SkillPociag": (40, 4, 24), "SkillSmoki": (24, 5, 36), "SkillFinal": (12, 8, 20)}.get(n, tlo)  # obraz dochodzi tam do ramki, więc jego brzeg nie jest tłem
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


def album():
    """Przycisk PET INDEX: otwarty album z naklejkami (łapka i lisek), morska okładka i złota zakładka; 31 × 32 z obrysem."""
    m = {"W": (150, 255, 226), "J": (52, 220, 184), "M": (22, 180, 156), "C": (12, 132, 124), "D": (8, 92, 96)}
    c = Plotno(29, 30)
    c.pole(4, 22, 5, 8, ZLOTA["M"])  # zakładka z wcięciem, wystaje spod okładki
    c.pole(4, 22, 1, 8, ZLOTA["W"])
    c.pole(8, 22, 1, 8, ZLOTA["C"])
    c.dziura(6, 29, 1, 1)
    c.pole(0, 3, 29, 22, m["M"])
    c.pole(0, 3, 1, 21, m["W"])
    c.pole(28, 3, 1, 21, m["C"])
    c.pole(0, 24, 29, 1, m["D"])
    c.pole(0, 23, 29, 1, m["C"])
    for x, x2 in ((0, 1), (28, 27)):  # złote okucia rogów
        for y, y2 in ((3, 4), (24, 23)):
            c.pole(min(x, x2), min(y, y2), 2, 2, ZLOTA["M"])
            c.pole(x, y, 1, 1, ZLOTA["W" if y == 3 else "C"])
    for x in (2, 15):
        c.pole(x, 1, 12, 21, KREM)
        c.pole(x, 1, 12, 1, BIEL)
        c.pole(x, 21, 12, 1, (222, 192, 168))
    c.pole(3, 0, 10, 1, BIEL)
    c.pole(16, 0, 10, 1, BIEL)
    c.pole(13, 1, 1, 21, (222, 192, 168))  # strony schodzą się przy grzbiecie
    c.pole(15, 1, 1, 21, (222, 192, 168))
    c.pole(14, 2, 1, 21, (150, 104, 92))
    a = c.a
    for x, tlo, k, ks in (
        (2, (255, 84, 140), {"#": BIEL}, LAPKA),
        (16, (60, 168, 250), {"o": (255, 146, 32), "w": BIEL, "k": CZERN}, ["o.......o", "oo.....oo", "ooo...ooo", "ooooooooo", "ookoookoo", "owkwowkwo", "wwwwkwwww", ".wwwwwww.", "...www..."])):
        c.pole(x, 3, 11, 12, tlo)
        c.pole(x, 3, 11, 1, tuple(min(255, v + 50) for v in tlo))
        c.pole(x, 14, 11, 1, tuple(int(v * .72) for v in tlo))
        naloz(a, rys(ks, k), x + 1, 5 + (9 - len(ks)) // 2)
    for x, b in ((3, m["M"]), (17, ZLOTA["C"])):  # podpisy
        c.pole(x, 17, 9, 2, b)
    return obrys(a)


def slot4(w, p=MITYCZNA, skrzydla=ZLOTA, korona_=None, kam=None):
    """Obręcz MYTHIC: kształt trzeciej, różowo-czerwona, ze złotymi skrzydłami i gwiazdkami; na górze korona z rubinem.
    DIVINE i SECRET mają ten sam kształt i otwór (Hud ustawia obrazek tak samo dla wszystkich trzech), tylko inne barwy obręczy `p`, skrzydeł i korony."""
    h, s = w.shape[:2]
    y, x = np.mgrid[:h, :s]
    gw = (y > 19) & (y < 28) & np.any([abs(x - c) < 4 for c in (21, 29, 37)], 0)
    cz = (w[..., 3] > 0) & (w[..., 0] > 80)
    m = cz & (x > 11) & (x < 47) & ~gw
    j = w[..., :3].astype(int).sum(-1)
    o = w.copy()
    for maska, pal in ((m, p),) + (((cz & ~m & ~gw, skrzydla),) if skrzydla is not ZLOTA else ()):
        for od, b in ((0, "D"), (300, "C"), (400, "M"), (560, "J"), (640, "W")):
            o[maska & (j >= od), :3] = pal[b]
    if p is CZARNA:  # czarna obręcz ma złote krawędzie od zewnątrz i od środka, inaczej ginie na ciemnym tle
        kraw = m & ~nd.binary_erosion(m, np.ones((3, 3)))
        for od, b in ((0, "C"), (300, "M"), (560, "J")):
            o[kraw & (j >= od), :3] = ZLOTA[b]
    o = np.pad(o, ((5, 0), (0, 0), (0, 0)))
    ks = ["......z......", ".z...zzz...z.", "zzz.zzrzz.zzz", "zzzzzrrrzzzzz", "zjzzzzrzzzzjz", "zjjjjjjjjjjjz", "ddddddddddddd"]
    q = korona_ or ZLOTA
    k = obrys(rys(ks, {"z": q["M"], "j": q["W"], "d": q["C"], "r": kam or p["M"]}))
    return naloz(o, k, s // 2 - k.shape[1] // 2, 0)


def kafel_m():  # kafelek MYTHIC: pasy klocków na ukos od różu do wiśni i drobne iskry
    w = kafel(dict(W=(255, 255, 255), J=(240, 240, 240), M=(216, 216, 216), C=(156, 156, 156), D=(138, 138, 138)), 25, 23)
    pasy = [(255, 176, 204), (255, 124, 168), (255, 80, 132), (246, 48, 104), (216, 28, 88), (184, 16, 82)]
    for y, x in zip(*np.where((w[..., 3] > 0) & (w[..., 0] > 100))):
        c = np.array(pasy[min(5, (x // 2 * 2 + y // 2 * 2) // 8)])
        t = int(w[y, x, 0])
        w[y, x, :3] = np.clip(c * 1.0 + (255 - c) * 0.45 if t > 250 else c + (255 - c) * 0.2 if t > 230 else c if t > 200 else c * 0.62, 0, 255)
    for x, y in ((5, 5), (19, 16), (18, 4), (6, 17)):
        d = (255, 226, 238, 255)
        w[y, x - 1:x + 2] = w[y - 1:y + 2, x] = d
        w[y, x] = (255, 255, 255, 255)
    return w


def krzyzyki(w, gdzie, brzeg, srodek=(255, 255, 255)):  # iskry na kafelku: krzyżyk z pięciu pikseli
    for x, y in gdzie:
        w[y, x - 1:x + 2] = w[y - 1:y + 2, x] = (*brzeg, 255)
        w[y, x] = (*srodek, 255)
    return w


def kafel_d():  # kafelek DIVINE: od środka rozchodzą się jasne i morskie promienie
    w = kafel(MORSKA, 25, 23)
    h, s = w.shape[:2]
    for y, x in zip(*np.where((w[..., 3] > 0) & (w[..., 1] > 200))):
        if 2 < y < h - 4 and 2 < x < s - 3:
            dx, dy = x - (s - 1) / 2, y - (h - 1) / 2
            pr = int(np.floor((np.arctan2(dy, dx) / (2 * np.pi) + 1) * 16)) % 2
            r = max(abs(dx), abs(dy))
            w[y, x, :3] = ((255, 255, 255), (226, 255, 250))[pr] if r < 4 else ((236, 255, 251), (150, 248, 234))[pr] if r < 8 else ((196, 255, 244), (104, 232, 218))[pr]
    return krzyzyki(w, ((5, 5), (19, 16), (19, 5), (5, 17)), (255, 226, 120))


def kafel_s():  # kafelek SECRET: czarne klocki w złotej ramce, w środku jaśniej (ciemne zwierzaki nie giną), złote i białe iskry
    w = kafel(dict(W=(255, 240, 170), J=(255, 206, 60), M=(50, 38, 66), C=(224, 146, 24), D=(170, 96, 10)), 25, 23)
    h, s = w.shape[:2]
    for y in range(3, h - 4):
        for x in range(3, s - 4):
            r = max(abs(x - (s - 1) / 2) - 1, abs(y - (h - 1) / 2))
            spoina = (y - 3) % 4 == 3 or (x - 3 + 4 * ((y - 3) // 4 % 2)) % 8 == 7
            w[y, x, :3] = np.array(((146, 124, 174), (108, 88, 134), (66, 50, 86))[0 if r < 4 else 1 if r < 7 else 2]) * (0.78 if spoina else 1)
    return krzyzyki(w, ((5, 5), (19, 16)), (255, 206, 60), (255, 250, 220))


def tablica_m(szer, wys, p=MITYCZNA, p2=ZLOTA):  # rama zwierzaka MYTHIC (DIVINE, SECRET): co drugi klocek w barwie rzadkości, reszta złota (od PRIMAL do OMEGA w drugiej barwie rzadkości)
    w = tablica(ZLOTA, szer, wys, dziura=True)
    zl, *mi = [np.array([p[k] for k in "WJMCD"], int) for p in (ZLOTA, p, p2)]
    x0 = [0] + [x + 1 for x in szwy(2, szer - 4, 11)] + [szer]
    for i, (a, b) in enumerate(zip(x0, x0[1:])):
        q = w[:, a:b]
        r = np.abs(q[..., None, :3].astype(int) - zl).sum(-1)
        m = (r.min(-1) < 30) & (q[..., 3] > 0)
        q[m, :3] = mi[i % 2][r.argmin(-1)[m]]
    return w


# ---------------------------------------------------------------- PRIMAL, ASTRAL, ASCENDED, ETERNAL, GODLY, OMEGA i bogatszy SECRET (siódma runda, 26.12.2026)
# SECRET ma być zawsze najlepszy (C-18), a przy ogniu OMEGI dawne `kafelS`, `tablS_*` i `Slot6` wyglądały ubogo; zostają w atlasie, bo ich strona jest już wgrana.
# Kafelek, rama napisu i obręcz każdej rzadkości mają ten sam znak: pazury i liście, gwiazdy, skrzydła, wstęga bez końca, promienie i wawrzyn, ogień.
# Środek kafelka zasłania zwierzak, a dół pasek z liczbą, więc duży, prosty rysunek stoi po bokach i w górnych rogach, a środek jest jasny i spokojny.
def pal(*b):
    return dict(zip("WJMCD", b))


BI = (255, 255, 255)
SIODMA = {  # a, b: dwie barwy rzadkości z Katalogu (M) ze światłem i cieniem; kaf: korpus kafelka; obr: barwa obręczy, jej korony i kamienia; l: barwy liter w rysunkach
    "Primal": dict(a=pal((255, 232, 160), (255, 178, 84), (255, 138, 46), (206, 78, 22), (130, 38, 18)), b=pal((214, 252, 134), (168, 236, 100), (126, 214, 70), (58, 150, 48), (18, 70, 44)),
                   kaf=pal((255, 222, 140), (255, 176, 84), (255, 138, 46), (206, 78, 22), (140, 40, 18)), obr="a", kor=dict(ZLOTA, W=(255, 250, 200)), kam=(96, 200, 60),
                   l={"l": (206, 250, 120), "g": (126, 214, 70), "m": (70, 164, 52), "D": (18, 70, 44), "i": (255, 252, 232), "b": (240, 206, 146), "s": (186, 128, 78)}),
    "Astral": dict(a=pal((255, 226, 252), (255, 176, 244), (255, 126, 236), (206, 70, 206), (110, 26, 140)), b=pal((214, 196, 255), (166, 140, 255), (126, 92, 255), (84, 52, 206), (48, 24, 124)),
                   kaf=pal((255, 214, 252), (255, 150, 240), (126, 92, 255), (92, 58, 214), (64, 34, 160)), obr="b", kor=pal((255, 236, 254), 0, (255, 150, 240), (190, 70, 214)), kam=BI,
                   l={"w": BI, "h": (255, 214, 250), "p": (255, 126, 236), "v": (150, 112, 255)}),
    "Ascended": dict(a=pal(BI, (236, 250, 255), (214, 242, 255), (130, 198, 250), (52, 122, 206)), b=pal((214, 242, 255), (150, 214, 255), (92, 186, 255), (44, 122, 222), (22, 72, 166)),
                     kaf=pal(BI, BI, (92, 186, 255), (48, 130, 226), (26, 88, 186)), obr="b", kor=pal(BI, 0, (236, 250, 255), (120, 190, 246)), kam=(44, 132, 236),
                     l={"w": BI, "p": (214, 242, 255), "q": (156, 216, 255), "b": (36, 110, 212), "m": (92, 186, 255)}),
    "Eternal": dict(a=pal((208, 214, 255), (148, 160, 255), (104, 118, 255), (60, 60, 204), (34, 28, 128)), b=pal((232, 255, 248), (176, 255, 232), (120, 255, 214), (38, 192, 180), (14, 110, 130)),
                    kaf=pal((214, 220, 255), (158, 168, 255), (104, 118, 255), (52, 50, 184), (34, 28, 128)), obr="a", kor=pal((236, 255, 250), 0, (120, 255, 214), (34, 186, 176)), kam=(104, 118, 255),
                    l={"w": BI, "h": (226, 255, 246), "m": (120, 255, 214), "t": (38, 192, 180), "u": (20, 138, 150), "o": (38, 30, 140)}),
    "Godly": dict(a=pal((255, 250, 190), (255, 236, 130), (255, 214, 70), (226, 146, 18), (160, 86, 8)), b=pal(BI, (255, 255, 245), (255, 255, 226), (246, 206, 104), (190, 120, 26)),
                  kaf=pal((255, 236, 140), (255, 214, 70), (250, 180, 36), (224, 140, 18), (164, 88, 10)), obr="b", kor=pal((255, 255, 235), 0, (255, 214, 70), (222, 138, 16)), kam=BI,
                  l={"w": (255, 255, 230), "j": (255, 226, 104), "g": (248, 180, 34), "d": (204, 116, 12), "s": (150, 78, 10)}),
    "Omega": dict(a=pal((255, 160, 92), (255, 92, 60), (240, 42, 46), (146, 10, 38), (76, 4, 30)), b=pal((255, 252, 206), (255, 222, 90), (255, 170, 40), (238, 96, 24), (150, 26, 24)),
                  kaf=pal((255, 236, 130), (255, 170, 40), (214, 30, 40), (120, 8, 34), (66, 4, 30)), obr="a", kor=pal((255, 252, 206), 0, (255, 190, 50), (226, 74, 24)), kam=(224, 32, 44),
                  l={"w": (255, 252, 206), "y": (255, 222, 80), "a": (255, 152, 30), "r": (238, 58, 34), "o": (70, 4, 30)}),
    "Secret": dict(a=CZARNA, b=ZLOTA, kaf=pal((255, 244, 180), (255, 214, 70), (50, 38, 66), (224, 146, 24), (170, 96, 10)), obr="a", kor=pal((255, 252, 232), 0, (255, 206, 60), (196, 116, 12)), kam=BI,
                   l={"w": BI, "c": (255, 250, 214), "j": (255, 236, 140), "g": (255, 198, 44), "t": (206, 126, 16), "d": (150, 88, 12)}),
}
WZORY7 = {  # rysunki kafelka: (x, y, wiersze), po prawej stoi odbicie
    "Ascended": [(2, 3, [
        ".wwwww....", "wwwwwwww..", "pwwwwwwwww", ".qpwwwwwww", "..bbqpwwww", ".www.bbqpw", "wwwwwwwbbq", "pwwwwwwwwb",
        ".qpwwwwwww", "...bbqpwww", "..www.bbqp", ".wwwwwwwbb", ".pwwwwwwww", "..qpwwwwwp", "....bbqpwp", ".......bbb"])],
    "Eternal": [(1, 1, ["..whmto", "..hmto.", "whooo..", "hmo....", "mto....", "to.....", "o......"]), (1, 19, ["whooo..", "..hmto.", "..whmto"])],
    "Godly": [(1, 1, ["..jjjgs", "..jwgds", "jjwwds.", "jwwds..", "gddss..", "dds....", "ss....."])],
    "Omega": [(1, 5, [
        "..o.....", ".oro....", ".oaro...", "oraro...", "raaro...", "ryaaro..", "ayyaao.o", "ayyyaoro",
        "aywyaaro", "aywyyaro", "ywwyyaar", "ywwwyyar", "ywwwyyar", "ywwwwyya", "wwwwwyya", "wwwwwwyy"])],
    "Secret": [(1, 1, ["..jjjjgd", "..jwggd.", "jjwcgd..", "jwcggd..", "jgggd...", "jgddd...", "gd......", "d......."]), (1, 16, ["jgddd...", "jgggd...", "jwcggd..", "jjwcgd..", "..jwggd.", "..jjjjgd"])],
}
LISCIE = ["..lllllD....", "..mmgggggD..", "lDggmmmmmggD", "lmDgggggDDD.", "lmgDDDDD....", "lmgDllgD....", "llmDlmggD...", "llmDgmmgD...", "DlmgDggmD...", ".DlmD.DD....", "..DgD.......", "...D........"]
WSTEGA = [  # ETERNAL: znak nieskończoności na całą szerokość; zza zwierzaka wystają obie pętle
    "...ooooooo...ooooooo...",
    "..oohhhhhoo.oohhhhhoo..",
    ".oohmmmmmhooohmmmmmhoo.",
    ".ohmmtttmmhohuutttmmho.",
    "ohmmooooommhouooooommho",
    "ommmo....ommho....ommmo",
    "ommmo...ouommho...ommmo",
    "otmmoooouuoommhoooommto",
    ".otmhhhmuuo.otmmhhhmto.",
    ".ootmmmmmtoootmmmmmtoo.",
    "..ootttttoo.ootttttoo..",
    "...ooooooo...ooooooo..."]


def korpus(w):  # gdzie kafelek ma barwę: bez obrysu i ściętych rogów
    return (w[..., 3] > 0) & (w[..., :3] != N).any(-1)


def na_korpus(w, r, x, y, para=True):  # rysunek tylko na korpusie; para: po prawej stoi jego odbicie
    m, v = korpus(w), w.copy()
    naloz(v, r, x, y)
    if para:
        naloz(v, r[:, ::-1], w.shape[1] - x - r.shape[1], y)
    w[m] = v[m]
    return w


def rysunek(n, ks):  # litery w barwach rzadkości; „#” to kształt SECRET: czarny środek w złotej oprawie, która łapie światło od góry
    if "#" not in "".join(ks):
        return rys(ks, SIODMA[n]["l"])
    m = np.pad([[q == "#" for q in l] for l in ks], 1)
    sr, o = nd.binary_erosion(m, np.ones((3, 3))), np.zeros((*m.shape, 4), np.uint8)
    for y, x in zip(*np.where(m)):
        o[y, x] = (*((54, 40, 74) if sr[y - 1, x] else (104, 84, 132)), 255) if sr[y, x] else (*SIODMA[n]["l"]["g" if m[y - 1, x] and m[y + 1, x] else "t" if m[y - 1, x] else "j"], 255)
    return o[1:-1, 1:-1]


def prog(r, progi, barwy_):
    return barwy_[sum(r >= p for p in progi)]


def tlo7(n, x, y):  # barwa wnętrza kafelka; x, y od jego środka
    r = max(abs(x) - 1, abs(y))
    spoina = (y + 8) % 4 == 3 or (x + 9 + 4 * ((y + 8) // 4 % 2)) % 8 == 7
    if n == "Primal":  # żar w klockach
        return np.array(prog(r, (4, 7), ((255, 178, 84), (255, 146, 54), (238, 112, 32)))) * (0.9 if spoina else 1)
    if n == "Astral":  # mgławica na ukos, przy brzegach noc
        return prog(abs(x * 0.62 + y + 1.4 * np.sin(x * 0.75 + 0.4)), (1.8, 3.6, 5.4, 7.4, 10), ((255, 196, 248), (255, 142, 238), (206, 96, 240), (142, 70, 230), (88, 46, 196), (54, 28, 140)))
    if n == "Ascended":  # schody światła w górę, po bokach głębokie niebo, na którym widać końce piór
        return prog(abs(x) + (y + 9) // 3 * 0.7, (2.6, 4.6, 6.6, 8.5), (BI, (206, 240, 255), (140, 210, 255), (74, 170, 250), (36, 122, 228)))
    if n == "Eternal":
        return prog(max(abs(x) - 1, abs(y + 1)), (3, 5, 7.5), ((158, 170, 255), (128, 142, 255), (92, 100, 240), (62, 62, 204)))
    if n == "Godly":  # promienie: im dalej od środka, tym mocniejsze
        k = int(np.floor((np.arctan2(y + 1.01, x + 0.01) / (2 * np.pi) + 1) * 16 + 0.5)) % 2
        return prog(max(abs(x) - 1, abs(y + 1)), (2.5, 4.5, 6.5, 8.5), (((255, 255, 252),) * 2, ((255, 255, 240), (255, 250, 206)), ((255, 255, 232), (255, 238, 150)), ((255, 252, 216), (255, 222, 92)), ((255, 250, 206), (255, 208, 62))))[k]
    if n == "Secret":  # złote światło w szczelinach czarnych klocków, w środku jaśniej, bo ciemne zwierzaki ginęły
        if spoina:
            return prog(r, (3, 5, 7), ((114, 97, 136), (156, 116, 80), (214, 146, 32), (255, 196, 44)))
        b = prog(r, (4, 7), ((146, 124, 174), (100, 80, 126), (56, 42, 76)))
        return np.add(b, 14) if (y + 8) % 4 == 0 else b
    if spoina:  # OMEGA: ogień bije ze szczelin między pękającymi klockami
        return prog(r, (3, 5, 7, 9), ((255, 255, 226), (255, 238, 130), (255, 206, 60), (255, 160, 34), (255, 128, 30)))
    b = prog(r, (3, 5, 7, 9), ((236, 60, 40), (190, 30, 40), (140, 14, 40), (96, 8, 38), (72, 4, 34)))
    return np.add(b, (19, 26, 14)) if (y + 8) % 4 == 0 else b


def kafel7(n):
    d = SIODMA[n]
    w = kafel(d["kaf"], 25, 23)
    dol = 20
    if n == "Secret":  # złota krawędź dookoła, ale cienka: obok zwierzaka ma być widać czerń, bo grubsza wyglądała na telefonie jak GODLY
        w[3:20, 23, :3], w[21, 3:22, :3], dol = (232, 156, 26), (178, 100, 10), 21
    for y, x in zip(*np.where(korpus(w))):
        if 1 < x < 23 and 1 < y < dol:
            w[y, x, :3] = tlo7(n, x - 12, y - 11)
    if n == "Primal":
        for k, (a, b) in ((-1, (4, 18)), (0, (2, 19)), (1, (3, 17))):  # trzy zadrapania: grube w środku, ostre na końcach
            for y in range(a, b):
                t = (y - a + 0.5) / (b - a)
                gr = 1 + round(1.5 * np.sin(np.pi * t))
                x0 = int(np.floor(12.7 + 5.8 * k + 9.5 * (0.5 - t) + 1.6 * np.sin(np.pi * t) - gr / 2))
                for i in range(gr + 1):
                    if 2 < x0 + i < 22:
                        w[y, x0 + i, :3] = (186, 66, 22) if i == gr else (255, 246, 196) if i == 0 else (255, 214, 110)
        na_korpus(w, rys(LISCIE, d["l"]), 1, 1, False)
        na_korpus(w, rys([l.translate(str.maketrans("lg", "gl")) for l in LISCIE], d["l"])[::-1, ::-1], 12, 10, False)  # po obrocie światło dalej pada z góry
    if n == "Astral":
        for (a, b), (c, e) in (((3, 5), (4, 11)), ((3, 5), (10, 3)), ((21, 9), (20, 15)), ((21, 9), (15, 5)), ((20, 15), (14, 18))):  # kreski gwiazdozbioru
            for i in range(ile := max(abs(c - a), abs(e - b)) + 1):
                w[round(b + (e - b) * i / (ile - 1)), round(a + (c - a) * i / (ile - 1)), :3] = (196, 170, 255)
        krzyzyki(w, ((3, 5), (4, 11), (10, 3), (21, 9), (20, 15), (14, 18)), (255, 190, 246))
        for x, y in ((6, 8), (2, 8), (6, 2), (18, 12), (22, 13), (17, 18), (22, 18), (3, 15), (20, 4)):
            w[y, x, :3] = (255, 226, 255)
    for x, y, ks in WZORY7.get(n, ()):
        na_korpus(w, rysunek(n, ks), x, y)
    return na_korpus(w, rys(WSTEGA, d["l"]), 1, 5, False) if n == "Eternal" else w


ROGI7 = {  # rogi ramy napisu: ile kolumn od brzegu i ile po bokach środka jest bez wypustek, wiersz rysunku, rysunek; po prawej odbicie
    "Primal": (12, 0, 1, ["..lllgD...", ".lgggmgD..", "lgmmmDDgD.", "lgDDlgD.D.", "lmD.DlgD..", "lgD..DmD..", ".mD...D..."]),
    "Astral": (99, 0, 1, [".w...........", "wwwhhhppvv...", ".w.hhpppvvvv."]),
    "Ascended": (13, 5, 1, ["wwwwwwww...", "pwwwwwwwwp.", ".bqpwwwwwwp", ".wwwbbqwwp.", ".qpwwwwbq..", "..bqpwwb...", "...bqpb...."]),
    "Eternal": (10, 8, 1, ["..whhmto", ".whmmto.", "whooooo.", "hmo.....", "mmo.....", "mto.....", "to......"]),
    "Godly": (99, 0, 3, ["..wjjj", ".wwwd.", "wwwd..", "jwd...", "jd....", "j....."]),
    "Omega": (12, 0, 1, ["...r.....", "..rr...r.", ".rar..rr.", ".raar.rar", "raayrraar", "rayyaayar", "rywyyar..", "aywya....", "ayya.....", "ay......."]),
    "Secret": (15, 9, 1, ["#########....", "############.", ".############", "..###########", ".##.....####.", ".#######.....", "..#########..", "....######..."]),
}


def poloz(w, r, x, y, belka=None):  # rysunek z obrysem, przycięty do obrazka; belka: od tego wiersza bez obrysu, żeby belka ramy pod nim została cała
    r, x, y = obrys(r), x - 1, y - 1
    if belka is not None:
        q = r[belka - y:]
        q[~korpus(q)] = 0
    a, b = max(0, -y), max(0, -x)
    return naloz(w, r[a:w.shape[0] - y, b:w.shape[1] - x], x + b, y + a)


def rama7(n, szer, wys):
    d, sr = SIODMA[n], szer // 2
    a, b, li = d["a"], d["b"], d["l"]
    w = tablica_m(szer, wys, CZARNA) if n == "Secret" else tablica_m(szer, wys, dict(a, J=a["M"]), dict(b, J=b["M"]))
    bok, srodek, y, ks = ROGI7[n]
    ile = (szer - 16) // 11 + 1  # te same wypustki co w `wypustki`; pod ozdobą znikają całe
    for i in range(ile):
        x = 6 + (szer - 12 - (ile - 1) * 11 - 4) // 2 + i * 11
        if x < bok or x + 4 > szer - bok or x < sr + srodek and x + 4 > sr - srodek:
            w[:2, x - 1:x + 5], w[2, x - 1:x + 5] = 0, (*N, 255)
    r = rysunek(n, ks)
    poloz(poloz(w, r, 1, y), r[:, ::-1], szer - 1 - r.shape[1], y)
    if n == "Secret":  # złota korona z diamentem
        poloz(w, rys(["g..gg..g", "gggwwggg", "jggwwggj", "jjjjjjjj", "tttttttt"], li), sr - 4, 1)
    if n == "Primal":  # trzy zadrapania na środku dolnej belki
        w[wys - 4:wys - 1, sr - 8:sr + 8, :3] = np.array([a["W"], a["M"], a["C"]])[:, None]
        for i in range(3):
            for j in range(3):
                w[wys - 4 + j, sr - 4 + 5 * i - j, :3], w[wys - 4 + j, sr - 3 + 5 * i - j, :3] = (255, 252, 226), (112, 30, 18)
    if n == "Astral":  # zamiast wypustek rząd iskier, na dolnej belce drobne gwiazdy
        for i in range(-3, 4):
            poloz(w, rys([".p.", "pwp", ".p."], {"w": BI, "p": (255, 170, 244) if i % 2 else (176, 150, 255)}), sr - 1 + i * ((szer - 34) // 6), 1, 3)
        w[wys - 3, 9:szer - 8:13, :3] = BI
    if n == "Ascended":
        poloz(w, rys([".w.", "wpm", "pmb", ".b."], li), sr - 1, 1)
    if n == "Eternal":
        poloz(w, rys([".hhh...hhh.", "hm.hh.hh.hm", "mm..hhm..mm", "mt.mmth.mmt", ".ttt...ttt."], li), sr - 5, 1)
    if n == "Godly":  # wawrzyn od kamienia na boki
        for x in range(10, sr - 8, 6):
            poloz(w, rys(["wjj.", ".jgg"], li), x, 1, 3)
            poloz(w, rys([".jjw", "ggj."], li), szer - x - 4, 1, 3)
        poloz(w, rys([".wwww.", "wjwwjg", "jjwwgg", ".gggg."], li), sr - 3, 1)
    if n == "Omega":  # płomyki między wypustkami
        for i, x in enumerate(range(13, szer - 16, 11)):
            poloz(w, rys(([".r..", "rar.", "aya."], ["..r.", ".rar", ".aya"])[i % 2], li), x, 1, 3)
    return w


BOKI7 = {  # zamiast skrzydeł po bokach obręczy: wiersz, rysunek; po prawej odbicie
    "Primal": (7, [
        "..i.........", ".ii.........", ".iib........", ".iiibb......", "..iiiibbbb..", "..iiiiiibbbs", "...iiiiiibbs", ".....biiiibs", "i......bbiis", "ii..........",
        "iibb........", "iiiibbbbbbbs", ".iiiiiiiibbs", "..biiiiiiibs", "....bbbiiiis", ".i..........", ".ii.....bbbs", ".iibbbbbbbbs", "..iiiiiiibbs", "...biiiiiis.", ".....bbbss.."]),
    "Astral": (6, [
        ".w..........", "wwwh........", ".whhp.......", "..hhppp.....", "...hpppvv...", "....pppvvvv.", "......pvvvvv", "........vvvv", ".w..........",
        "wwwhhhpppvvv", ".whhhppppvvv", "..hhppppvvvv", "........vvvv", "......ppvvvv", "..w.hpppvvv.", ".wwwhpppv...", "..whhpp.....", "...h........"]),
    "Ascended": (5, [
        "..www.......", ".wwwwww.....", "wwwwwwwww...", "pwwwwwwwwww.", ".qpwwwwwwwww", "..bbqpwwwwww", ".www.bbqpwww", "wwwwwwwbqpww", "pwwwwwwwwbqp", ".qpwwwwwwwbb",
        "...bbqpwwwww", "..www.bbqpww", ".wwwwwwwbbqp", ".qpwwwwwwwwb", "...bbqpwwwww", "...www.bbqpw", "...pwwwwwbqp", "....qppwwwpb", "......bbbb.."]),
    "Eternal": (12, [
        "...hhhhhhhh.", "..hmmmmmmmmm", ".hmmmmmmmmmm", "hmmmt...tttt", "hmmt........", "mmmt........", "mmmt........", "mmmt........", "mmmh........",
        "tmmmh...hhhh", ".tmmmmmmmmmm", "..tmmmmmmmmm", "...tttttttt."]),
    "Godly": (5, [
        ".....jj.....", "....wjg.jj..", "....jgg.jgg.", "....jgdjggd.", "..jj.gdjgd..", ".wjg.sgdd...", ".jggdsd.jj..", "..jggs.jjgg.", "...dds.jggd.", "jj...sjggd..", "wjg..sgdd...", "jggd.sd.jj..", ".jggds.jjgg.",
        "..dd.s.jggd.", "jj...sjggd..", "wjg..sgdd...", "jggd.sd.jj..", ".jggds.jjgg.", "..dd.ssjggd.", ".jjj..sggd..", ".wjggdsdd...", "..jggdss....", "....dd.ssjj.", "....jjjd.ssg", "....jggggdss", "......ddd..."]),
    "Omega": (2, [
        ".........r...", "........rr...", "........rar..", ".......rraar.", ".......raaar.", "...r...raayar", "...rr..rayyaa", "..rrar.rayyya", "..raar.raywya", "..raaarraywyy", ".rraayaraywwy", "..rayyaaaywwy", "r.rayyyaaywwy",
        "rr.rayyyaywwy", "rar.raywyywwy", "raarraywwyyww", "rayaaaywwwyww", "rayyaayywwyyw", ".rayyyyywwyyy", ".raaywyyyyyyy", "..raayywwyyyy", "...raaayyyyyy", "....rraaaayyy", "......rrraaaa", ".........rrrr"]),
    "Secret": (2, [
        ".##..........", "####.........", "######.......", ".#######.....", ".#########...", "..##########.", "...##########", ".....########", "##......#####", "####.......##", "######.......", ".########....", ".###########.",
        "..###########", "....#########", ".##....######", ".####.....###", ".#######.....", "..#########..", "...##########", ".....########", "..##...######", "..####....###", "...#######...", "....#########", "......######."]),
}


def slot7(w, n):  # obręcz jak MYTHIC (`slot4`): ta sama miara, korona i otwór, ale zamiast skrzydeł znak rzadkości
    d = SIODMA[n]
    o = slot4(w, d[d["obr"]], korona_=d["kor"], kam=d["kam"])
    o[:, :11], o[:, 48:] = 0, 0
    t = np.zeros_like(o)
    y, ks = BOKI7[n]
    r = rysunek(n, ks)
    poloz(t, r, 0, y)
    naloz(poloz(t, r[:, ::-1], t.shape[1] - r.shape[1], y), o, 0, 0)
    if n == "Primal":  # liście na obręczy po obu stronach korony
        r = rys(["..llll...", ".lgggggD.", "lgmmmmggD", ".mDDDDmgD", "..lgD.DmD", ".lgmD..D.", ".mmD.....", "..D......"], d["l"])
        poloz(poloz(t, r, 12, 5), r[:, ::-1], 38, 5)
    return t


# ---------------------------------------------------------------- HERO: bohaterowie filmu (dziewiąta runda, 27.12.2026): szalik małego pingwina, dzianina w oczka „V”, złote paski i frędzle
HERO = dict(a=pal((255, 150, 140), (255, 92, 92), (232, 40, 56), (166, 14, 44), (92, 6, 34)), b=ZLOTA,
            kaf=pal((255, 244, 180), (255, 214, 70), (232, 40, 56), (224, 146, 24), (170, 96, 10)),
            l={"w": BI, "l": (255, 128, 124), "r": (232, 40, 56), "d": (166, 14, 44), "y": (255, 214, 70), "j": (255, 240, 150), "g": (226, 146, 18)})


def oczko(x, y):  # która z trzech barw: 0 jasna nitka, 1 zwykła, 2 cień między oczkami
    a, b = x % 4, (y + (x // 4 % 2)) % 3
    return (0, 2, 2, 0)[a] if b == 0 else (1, 0, 0, 1)[a] if b == 1 else (2, 1, 1, 2)[a]


def tlo_hero(x, y):
    r = max(abs(x) - 1, abs(y))
    b = prog(r, (4, 7), ((255, 140, 126), (244, 78, 82), (214, 30, 52)))
    return np.clip(np.array(b) * (1.10, 0.97, 0.80)[oczko(x + 12, y + 12)], 0, 255)


GWIAZDKA = ["..j..", "jjyyy", ".jyy.", ".y.g."]
KONIEC_SZALIKA = ["...lllllll.", ".llrrrrrrrl", "lrrdrrdrrdr", "lrdrrddddd.", "lrrrdd.....", "jjyyy......", "yyygg......", "lrrrd......", "rrdrr......", "r.r.d......"]


# Rzadkości nad drabiną (Katalog.NAD): najrzadsze wydania zwykłych zwierzaków. Tylko kafelek i rama napisu, bo strzałów w nich nie ma, więc i obręczy.
NAD = {
    "Immortal": dict(a=pal((206, 255, 214), (120, 244, 160), (44, 206, 118), (14, 138, 92), (6, 78, 66)), b=ZLOTA,
                     kaf=pal((255, 246, 170), (255, 214, 70), (44, 206, 118), (14, 138, 92), (6, 78, 66)),
                     l={"w": BI, "j": (255, 240, 140), "g": (255, 200, 48), "d": (206, 126, 16), "z": (16, 120, 84)}),
    "Supreme": dict(a=pal((255, 206, 236), (255, 120, 196), (255, 48, 146), (186, 14, 116), (104, 6, 84)), b=pal((232, 255, 255), (160, 246, 255), (84, 232, 255), (28, 156, 222), (14, 88, 160)),
                    kaf=pal((214, 252, 255), (84, 232, 255), (255, 48, 146), (150, 12, 116), (84, 6, 84)),
                    l={"w": BI, "c": (170, 250, 255), "b": (60, 214, 255), "d": (24, 120, 206), "o": (84, 6, 84)}),
    "Limitless": dict(a=pal(BI, (255, 252, 255), (246, 240, 255), (206, 192, 238), (140, 120, 196)), b=pal(BI, (255, 252, 255), (246, 240, 255), (206, 192, 238), (140, 120, 196)),
                      kaf=pal(BI, BI, (246, 240, 255), (206, 192, 238), (140, 120, 196)),
                      l={"w": BI, "h": (255, 250, 214), "s": (210, 196, 240)}),
}
TECZA7 = ((255, 84, 112), (255, 156, 52), (255, 222, 66), (92, 220, 104), (64, 196, 255), (96, 116, 255), (196, 98, 255), (255, 98, 204))
WZORY_NAD = {  # po prawej stoi odbicie
    "Immortal": [(1, 1, [".jjjgggd", "jwggddd.", "jggd....", "jgd.jgd.", "ggd.gdd.", "gd......", "gd......", "d......."]), (1, 15, ["gd......", "gd..j...", "ggdjgd..", "jggdd...", "jwgggggd"])],
    "Supreme": [(1, 1, ["....wcb.", "...wcb..", "..wcb...", ".wccccb.", "wccccbd.", "...cbd..", "..cbd...", ".wbd....", ".bd.....", "wd......", "d......."])],
    "Limitless": [],
}
ROGI_NAD = {  # jak ROGI7
    "Immortal": (13, 0, 1, [".jjjjggggd..", "jwgggddddgd.", "jgd.....dgd.", "jgd.jgd.ddd.", "ggd.gdd.....", "ggd.........", "gdd........."]),
    "Supreme": (12, 0, 1, ["......wcb.", ".....wcb..", "....wcb...", "...wccccb.", "..wccccbd.", "....ccbd..", "...ccbd...", "..wcbd....", ".wcbd.....", "wcd......."]),
    "Limitless": (10, 0, 1, ["...w...", "...w...", "..whw..", "wwhhhww", "..whw..", "...w...", "...w..."]),
}


def tlo_nad(n, x, y):  # barwa wnętrza kafelka; x, y od jego środka
    r = max(abs(x) - 1, abs(y))
    if n == "Immortal":  # szmaragdowe fale rozchodzą się od środka, coraz ciemniejsze
        e = np.hypot(x * 0.95, y)
        b = np.array(prog(e, (3, 5, 7, 9), ((236, 255, 226), (176, 250, 180), (104, 230, 146), (40, 184, 112), (18, 132, 92))))
        return np.clip(b * (1.1 if int(e * 1.0) % 2 else 1), 0, 255)
    if n == "Supreme":  # ukośne pasy różu i fioletu, w środku biały żar
        if abs(x) + abs(y) < 5:
            return (255, 240, 250) if abs(x) + abs(y) < 3 else (255, 196, 232)
        return ((255, 112, 188), (255, 70, 164), (226, 32, 140), (182, 16, 124))[(x + y) % 8 // 2 if r > 5 else (x + y) % 8 // 4]
    k = int(np.floor((np.arctan2(y + 0.01, x + 0.01) / (2 * np.pi) + 1) * 16)) % 16  # LIMITLESS: tęczowe promienie, co drugi jaśniejszy
    b = np.array(TECZA7[k // 2])
    return b + (255 - b) * min(1, prog(r, (2.5, 4.5, 6.5, 8.5), (1, 0.72, 0.44, 0.2, 0.04)) + 0.16 * (k % 2))


def kafel_nad(n):
    d = NAD[n]
    w = kafel(d["kaf"], 25, 23)
    if n == "Limitless":  # brzeg też jest tęczą, idzie dookoła
        for y, x in zip(*np.where(korpus(w))):
            if not (1 < x < 23 and 1 < y < 20):
                b = np.array(TECZA7[(x + y) // 3 % 8])
                w[y, x, :3] = b * 0.72 if y >= 20 else b + (255 - b) * (0.45 if y < 2 else 0.15)
    for y, x in zip(*np.where(korpus(w))):
        if 1 < x < 23 and 1 < y < 20:
            w[y, x, :3] = tlo_nad(n, x - 12, y - 11)
    for x, y, ks in WZORY_NAD[n]:
        na_korpus(w, rys(ks, d["l"]), x, y)
    if n == "Limitless":
        krzyzyki(w, ((4, 4), (20, 6), (5, 14), (19, 16)), (255, 250, 214))
    return w


def rama_nad(n, szer, wys):
    d, sr = NAD[n], szer // 2
    a, b = d["a"], d["b"]
    w = tablica_m(szer, wys, dict(a, J=a["M"]), dict(b, J=b["M"]))
    if n == "Limitless":  # każdy klocek ramy w następnej barwie tęczy
        m = korpus(w)
        for y, x in zip(*np.where(m)):
            w[y, x, :3] = w[y, x, :3] * (np.array(TECZA7[x * 16 // szer % 8]) / 255 * 0.92 + 0.08)
    bok, _, y, ks = ROGI_NAD[n]
    ile = (szer - 16) // 11 + 1
    for i in range(ile):  # wypustki pod ozdobą znikają całe
        x = 6 + (szer - 12 - (ile - 1) * 11 - 4) // 2 + i * 11
        if x < bok or x + 4 > szer - bok:
            w[:2, x - 1:x + 5], w[2, x - 1:x + 5] = 0, (*N, 255)
    r = rys(ks, d["l"])
    return poloz(poloz(w, r, 1, y), r[:, ::-1], szer - 1 - r.shape[1], y)


def kafel_hero():
    w = kafel(HERO["kaf"], 25, 23)
    w[3:20, 23, :3], w[21, 3:22, :3] = (232, 156, 26), (178, 100, 10)
    for y, x in zip(*np.where(korpus(w))):
        if 1 < x < 23 and 1 < y < 21:
            w[y, x, :3] = tlo_hero(x - 12, y - 11)
            if y in (15, 18):  # dwa złote paski jak na końcach szalika
                w[y, x, :3] = ((255, 236, 140), (255, 214, 70), (226, 146, 18))[oczko(x, 0)]
    r = rys(GWIAZDKA, HERO["l"])
    for x in (3, 17):
        for a, b, k in ((1, 1, True), (0, 0, False)):
            d = w[3 + a:3 + a + 4, x + b:x + b + 5]
            m = r[..., 3] > 0
            d[m, :3] = (120, 8, 34) if k else r[m, :3]
    return w


def rama_hero(szer, wys):
    d, sr, li = HERO, szer // 2, HERO["l"]
    w = tablica_m(szer, wys, dict(d["a"], J=d["a"]["M"]), dict(d["b"], J=d["b"]["M"]))
    bok, srodek = 15, 5
    ile = (szer - 16) // 11 + 1  # te same wypustki co w `wypustki`; pod szalikiem i gwiazdką znikają całe
    for i in range(ile):
        x = 6 + (szer - 12 - (ile - 1) * 11 - 4) // 2 + i * 11
        if x < bok or x + 4 > szer - bok or x < sr + srodek and x + 4 > sr - srodek:
            w[:2, x - 1:x + 5], w[2, x - 1:x + 5] = 0, (*N, 255)
    r = rys(KONIEC_SZALIKA, li)
    poloz(poloz(w, r, 1, 1), r[:, ::-1], szer - 1 - r.shape[1], 1)
    poloz(w, rys(GWIAZDKA, li), sr - 3, 1)  # z obrysem kończy się na 6. wierszu: niżej jest już napis
    return w


SZALIK_BOK = ["......lllll", "....llrrrrr", "...lrrdrrdr", "...lrdrrdrr", "...jjyyyyyy", "...yyygygyg", "...lrdrrdr.", "...lrrdrrd.", "...jjyyyyy.", "...yyygygy.", "...lrdrrdr.", "...lrrdrrd.", "...jyjyjyj.", "...y.y.y.y.", "...g.g.g.g."]  # koniec szalika zwisający z boku obręczy


def slot_hero(w):  # obręcz strzału za gole: ta sama miara i otwór co MYTHIC, czerwona, złota korona, a zamiast skrzydeł dwa końce szalika
    o = slot4(w, HERO["a"], kam=HERO["a"]["M"])
    o[:, :11], o[:, 48:] = 0, 0
    t = np.zeros_like(o); r = rys(SZALIK_BOK, HERO["l"])
    return naloz(poloz(poloz(t, r, 1, 15), r[:, ::-1], t.shape[1] - r.shape[1] - 1, 15), o, 0, 0)


# ---------------------------------------------------------------- PREMIUM: strzał Midas Paw (28.12.2026): złoto, maliny i złota łapa z różowymi opuszkami; barwy jak na banerze i ikonie (swiat/midas/ksztalt.py)
PREM = dict(a=pal((255, 206, 220), (255, 134, 164), (242, 62, 112), (178, 26, 82), (96, 12, 60)), b=ZLOTA,
            l={"j": (255, 246, 184), "g": (255, 204, 56), "c": (226, 144, 22), "d": (150, 80, 10), "b": (255, 124, 160), "r": (222, 36, 92), "w": BI})
LAPA_P = [  # 13 × 12: na boki obręczy
    "....j...g....", "...jjg.ggc...", "...jbg.gbc...", ".jjgbr.gbrgg.", "jbbgrg.grcbbc", "gbrg.jjgg.grc", ".gg.jgbbgc.c.", "...jgbbbrgc..", "..jgbbbbbrgc.", "..ggbrrrrrcc.", "..gggggggccd.", "...cccccddd.."]
LAPA_R = ["...j..g...", "..jbggbc..", ".jgbrgbcg.", "jbg.jg.gbc", "gbrjjggbrc", ".gggbbgcc.", "..gbbbrgc.", "..grrrrcc.", "...ccccd.."]  # 10 × 9: na końce ramy
MONETA_P = [".jjg.", "jdgdg", "gdddc", "ggdgc", ".gcc."]


def kafel_premium():  # złoty korpus, malinowe promienie jak za łapą na banerze, w górnych rogach monety
    w = kafel(ZLOTA, 25, 23)
    for y, x in zip(*np.where(korpus(w))):
        if 1 < x < 23 and 1 < y < 20:
            dx, dy = x - 12, y - 10.5
            pr = int(np.floor((np.arctan2(dy, dx) / (2 * np.pi) + 1) * 20 + .5)) % 2
            w[y, x, :3] = prog(max(abs(dx), abs(dy)), (4, 7, 9), ((255, 190, 204), (255, 134, 162), (250, 92, 134), (232, 60, 112)) if pr else ((255, 150, 176), (240, 84, 130), (214, 44, 100), (178, 26, 84)))
    r = rys(MONETA_P, PREM["l"])
    return na_korpus(na_korpus(w, r, 3, 3), r, 17, 3)


def rama_premium(szer, wys):
    li, sr = PREM["l"], szer // 2
    w = tablica_m(szer, wys, dict(PREM["a"], J=PREM["a"]["M"]), dict(ZLOTA, J=ZLOTA["M"]))
    bok, srodek = 14, 8
    ile = (szer - 16) // 11 + 1  # te same wypustki co w `wypustki`; pod łapą i koroną znikają całe
    for i in range(ile):
        x = 6 + (szer - 12 - (ile - 1) * 11 - 4) // 2 + i * 11
        if x < bok or x + 4 > szer - bok or x < sr + srodek and x + 4 > sr - srodek:
            w[:2, x - 1:x + 5], w[2, x - 1:x + 5] = 0, (*N, 255)
    r = rys(LAPA_R, li)
    poloz(poloz(w, r, 1, 1), r, szer - 11, 1)
    return poloz(w, rys(["j...j...g", "jg.jjg.gc", "ggjggggcc", "ggrgbgrcc", "ccccccccd"], li), sr - 5, 1)  # korona z rubinami


def slot_premium(w):  # obręcz: ta sama miara i otwór co MYTHIC, cała ze złota, korona z rubinem, a zamiast skrzydeł złote łapy
    o = slot4(w, ZLOTA, korona_=dict(M=(255, 214, 74), W=(255, 250, 214), C=(206, 124, 14)), kam=PREM["a"]["M"])
    o[:, :11], o[:, 48:] = 0, 0
    t = np.zeros_like(o); r = rys(LAPA_P, PREM["l"])
    return naloz(poloz(poloz(t, r, 0, 14), r, t.shape[1] - r.shape[1], 14), o, 0, 0)


PILKA = ["....wkkkw....", "..wwwkkkwww..", ".wwwwwkwwwww.", ".wwwwwwwwwww.", "kkwwwkkkwwwkk", "kkwwkkkkkwwkk", "kwwwkkkkkwwwk", "wwwwwkkkwwwww", "wwwwwwwwwwwww", ".swkkwwwkkws.", ".sskkkwkkkss.", "..sskkwkkss..", "....sssss...."]


PILKA_S = ["...wwkww...", ".wwwkkkwww.", ".wwwwkwwww.", "wwwwwwwwwww", "kkwwkkkwwkk", "kkwkkkkkwkk", "wwwwkkkwwww", "wwwwwwwwwww", ".skkwwwkks.", ".sskkwkkss.", "...sssss..."]  # na kafelkach skilli
LAPKA_M = ["#.#.#", ".....", ".###.", "#####", ".###."]
# małe łapki i piłki na nowych rzeczach: gdzie (x, y), co i jaką barwą
NALEPKI = {"notes4": (12, 18, LAPKA, (255, 204, 60)), "notes5": (11, 8, LAPKA, (255, 196, 72)), "notes6": (11, 7, LAPKA, (255, 204, 72)),
           "notes5_m": (5, 3, LAPKA_M, (255, 196, 72)), "notes6_m": (5, 3, LAPKA_M, (255, 204, 72)), "notes7_m": (6, 4, LAPKA_M, (255, 196, 24)), "notes9_m": (6, 3, LAPKA_M, (226, 146, 12)), "notes10_m": (6, 5, LAPKA_M, KREM), "notes11_m": (5, 5, LAPKA_M, KREM), "SkillLod": (5, 12, None, None), "SkillPryzmat": (8, 15, None, None)}


def pilka(ks=PILKA):
    return obrys(rys(ks, {"w": BIEL, "k": (40, 34, 56), "s": (190, 184, 214)}))


def nalep(n, w):
    if n not in NALEPKI:
        return w
    x, y, ks, barwa = NALEPKI[n]
    if not ks:
        return naloz(w.copy(), pilka(PILKA_S), x, y)
    w = w.copy()  # pod łapką znika to, co zostało z niej po pomniejszeniu: ciemna podkładka o piksel większa
    h, s = len(ks), len(ks[0])
    pole = w[y - 1:y + h + 1, x - 1:x + s + 1]
    u, ile = np.unique(pole.reshape(-1, 4), axis=0, return_counts=True)
    pole[:] = u[(ile * (abs(u[:, :3].astype(int) - barwa).sum(-1) > 200)).argmax()]
    return naloz(w, rys(ks, {"#": barwa}), x, y)


def korona(z, d, kam):  # wielkość zwierzaka na kafelku: brązowa BIG, srebrna HUGE, złota COLOSSAL
    ks = ["z....z....z", "zz..zzz..zz", "zzz.zzz.zzz", "zzzzzzzzzzz", "zzkzzkzzkzz", "zzzzzzzzzzz", "ddddddddddd"]
    return obrys(rys(ks, {"z": z, "d": d, "k": kam}))


def korona2(ks, barwy_, kam, d):  # wielkości ponad COLOSSAL: wyższa korona; barwy_ to kolumny od lewej
    w = rys(ks, {"k": kam, "d": d, "w": BIEL, "z": (0, 0, 0)})
    for y, x in zip(*np.where((w[..., 3] > 0) & (w[..., :3].sum(-1) == 0))):
        w[y, x, :3] = barwy_[x * len(barwy_) // w.shape[1]]
    return obrys(w)


KORONY = {  # TITANIC: lodowy błękit z czapką, GALACTIC: fiolet z gwiazdami na ostrzach, INFINITE: tęcza z białymi kamieniami i gwiazdą na szczycie
    "titanic_m": (["z....zz....z", "zz..zzzz..zz", "zzzzzkkzzzzz", "zzwzzkkzzwzz", "zzzzzzzzzzzz", "zkkzzkkzzkkz", "zzzzzzzzzzzz", "dddddddddddd"], [(70, 168, 255)], (255, 222, 84), (22, 84, 196)),
    "galactic_m": (["w.....w.....w", "z..w.zzz.w..z", "zz.z.zzz.z.zz", "zzzzzzkzzzzzz", "zwzzzkkkzzzwz", "zzzzzzkzzzzzz", "zzzwzzzzzwzzz", "ddddddddddddd"], [(178, 92, 255)], (92, 240, 255), (92, 28, 176)),
    "infinite_m": (["......w......", ".....www.....", "z.....w.....z", "zz...zzz...zz", "zzz.zzzzz.zzz", "zzzzzzzzzzzzz", "zwzzwzzzwzzwz", "zzzzzzzzzzzzz", "ddddddddddddd"], None, BIEL, (206, 124, 10)),
}
KORONY_12 = {  # BEYOND: różowa z rozwidlonymi ostrzami, ABSOLUTE: turkusowa z wysokim kryształem i skrzydełkami, ULTIMATE: złota, najwyższa, z tęczowymi kamieniami i trzema gwiazdami
    "beyond_m": (["w.....w.....w", "z.z..zwz..z.z", "z.z.zzzzz.z.z", "zzz.zzkzz.zzz", "zzzzzkwkzzzzz", "zzzzzzkzzzzzz", "zwzkzzzzzkzwz", "zzzzzzzzzzzzz", "ddddddddddddd"], [(255, 92, 176)], (255, 222, 84), (176, 28, 108)),
    "absolute_m": (["......w......", "......k......", ".....kwk.....", "w...zkkkz...w", "zz..zzkzz..zz", "zzz.zzzzz.zzz", "zwzzzzkzzzzwz", "zzzzzkkkzzzzz", "zzzzzzzzzzzzz", "ddddddddddddd"], [(46, 214, 190)], (206, 255, 250), (12, 116, 124)),
    "ultimate_m": (["......w......", ".w...www...w.", "www...w...www", ".w...zzz...w.", "zz..zzzzz..zz", "zzz.zzkzz.zzz", "zzzzzkwkzzzzz", "zkzzzzkzzzzkz", "zzwzzzzzzzwzz", "zzzzzzzzzzzzz", "ddddddddddddd"], [(255, 206, 40), (255, 232, 110), (255, 206, 40), (255, 232, 110), (255, 206, 40)], (240, 60, 96), (206, 96, 10)),
}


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


def material(co):  # ramki pięciu materiałów po RUBY (11. runda, 29.12.2026): każda ma własny wzór, nie tylko barwę
    def rog(x, y):
        return min(x, 24 - x) + min(y, 22 - y)

    def ametyst(x, y):  # strzeliste kryształy: skośne ścianki i jasne czubki
        return ((250, 236, 255),) * 3 if rog(x, y) < 5 else ((232, 200, 255), (178, 96, 252), (96, 30, 176)) if (x - y) % 6 < 3 else ((206, 150, 255), (126, 52, 214), (70, 16, 140))

    def opal(x, y):  # mleczny, z plamkami wszystkich pastelowych barw
        b = [(255, 244, 250), (255, 190, 224), (186, 240, 255), (255, 240, 180), (206, 255, 214)][(x // 3 * 2 + y // 3 * 3 + x // 6) % 5]
        return (255, 255, 255), b, tuple(int(v * 0.72) for v in b)

    def obsydian(x, y):  # czarne szkło popękane żarem
        return ((255, 236, 140), (255, 150, 32), (214, 70, 8)) if (3 * x + 5 * y) % 19 < 4 else ((104, 92, 120), (44, 36, 56), (18, 12, 26))

    def plazma(x, y):  # błękitne pole i biało-różowe wyładowania
        f = (x + 3 * (y // 3 % 2) + 2 * y) % 11
        return ((255, 255, 255),) * 3 if f == 0 else ((255, 170, 255), (240, 84, 255), (160, 30, 220)) if f in (1, 10) else ((150, 226, 255), (40, 120, 255), (18, 52, 190))

    def gwiazdy(x, y):  # nocne niebo ze złotymi gwiazdami i złotymi rogami
        if rog(x, y) < 6:
            return (255, 252, 210), (255, 220, 84), (226, 150, 20)
        return ((255, 250, 200),) * 3 if (7 * x + 11 * y) % 23 < 3 else ((112, 96, 226), (58, 40, 150), (30, 18, 92))
    return wariant(dict(amethyst=ametyst, opal=opal, obsidian=obsydian, plasma=plazma, stellar=gwiazdy)[co])


MATERIALY = ("amethyst", "opal", "obsidian", "plasma", "stellar")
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
    o["moneta_m"], o["plecak"], o["IconBall_m"] = moneta_mala(), plecak(o["plecak"]), pilka()
    o["kop"] = kop(26, (8, 8))
    o["kop_m"] = kop(14, (4, 5))
    for n, nr in NOTESY.items():
        o[n] = nalep(n, popraw(n, domknij(do(czesc("", nr), 30, 18))))
        o[n + "_m"] = nalep(n + "_m", popraw(n + "_m", domknij(do(czesc("", nr), 16, 12, srodek=0.7))))
    for n in ZWIERZ:
        o[n] = zwierzak(n)
        o[n + "_g"] = szary(o[n])
    for n in KROL + TAJNE + BOHATEROWIE + KLUB:
        o[n] = rysowany(n) if n in RYSOWANE else z_modelu(n)
    for i, nr in enumerate(BUTY):
        n = "but%02d" % (i + 1)
        o[n] = popraw(n, domknij(do(czesc("mix6_buty", nr), 34, 20)))
    for i, nr in enumerate(BRAMKI):
        o["bramka%02d" % (i + 1)] = popraw("bramka%02d" % (i + 1), bramka(nr, 36))
        o["bramka%02d_m" % (i + 1)] = popraw("bramka%02d_m" % (i + 1), bramka(nr, 20))  # do małego slotu
    for n, nr in SKILLE.items():
        if n != "SkillZwykly":  # zwykły strzał ma piłkę, z arkusza jest tylko obraz na przycisk (_o)
            o[n] = nalep(n, popraw(n, do(czesc("mix3_skille", nr), 32, 30 if n in Z_BLENDERA else 20)))
    for n, nr in KAFLE_OBRON.items():
        o[n] = popraw(n, do(czesc("", nr), 32, 20))
    for n in [*MALE, *Z_BLENDERA]:
        o[n + "_m"] = maly_skill(n)
    for n in OKRAGLE:
        o[n + "_o"] = okragly(n, obrecze[OKRAGLE[n][0] - 1])
    o["strzalka"], o["strzalka2"] = strzalka(), strzalka2()
    o["index"] = album()
    o["big_m"], o["huge_m"], o["colossal_m"] = korona((226, 146, 84), (150, 78, 40), (150, 78, 40)), korona((226, 230, 246), (146, 150, 186), (92, 176, 240)), korona((255, 214, 52), (206, 124, 10), (240, 60, 96))
    for n, (ks, b, kam, d) in {**KORONY, **KORONY_12}.items():
        o[n] = korona2(ks, b or TECZA, kam, d)
    return o


# ---------------------------------------------------------------- zagroda w plecaku (siódma runda, 27.12.2026): puste miejsce i miejsce do kupienia
LAKA = dict(W=(196, 244, 134), J=(152, 226, 104), M=(118, 205, 87), C=(78, 162, 70), D=(48, 118, 60))  # trawa naszej łąki ze światłem i cieniem
LAPA_D = [  # odcisk łapki w ziemi: jak na monecie, tylko większy
    "...##.##...",
    "..###.###..",
    "..###.###..",
    "...........",
    "##..###..##",
    "##.#####.##",
    "##.#####.##",
    "..#######..",
    "..#######..",
    "...#####..."]


def miejsce():  # puste miejsce w zagrodzie: trawa łąki, środek wgłębiony i ciemniejszy, na nim odcisk łapki; miara i obrys jak `kafel`, bo zwierzak staje dokładnie na nim
    w = kafel(LAKA, 25, 23)
    d = {"d": (62, 142, 64), "m": (96, 180, 76), "n": (86, 168, 71), "g": (108, 194, 82)}
    r = rys(["d" * 17] + ["d" + "m" * 16] * 14, d)
    for q, gdzie in (("g", ((2, 2), (3, 2), (14, 3), (15, 3), (1, 7), (2, 12), (3, 12), (14, 12), (8, 1), (15, 8))), ("n", ((3, 3), (15, 4), (2, 8), (3, 13), (14, 13), (8, 2), (14, 9)))):  # kępki trawy
        for x, y in gdzie:
            r[y, x, :3] = d[q]
    r[[0, 0, 14, 14], [0, 16, 0, 16]] = 0
    naloz(w, r, 4, 4)
    w[19, 5:20, :3], w[5:18, 21, :3] = (170, 236, 116), (146, 222, 102)  # dolny i prawy brzeg wgłębienia łapie światło
    naloz(w, rys(LAPA_D, {"#": (54, 128, 60)}), 7, 7)
    return w


def miejsce_p():  # następne miejsce do kupienia: jaśniejsza trawa, kremowa przerywana ramka i wielki plus; dolne 7 pikseli (z obrysem) zostaje granatowe, bo tam kod pisze cenę
    w = kafel(LAKA, 25, 23)
    m = (w[..., 3] > 0) & (w[..., :3] != N).any(-1)
    w[m, :3] = (140, 218, 100)
    for b, gdzie in (((170, 236, 122), ((5, 6), (6, 6), (18, 5), (19, 5), (4, 12), (5, 12), (19, 11), (20, 11), (9, 1), (16, 1))), ((112, 198, 86), ((6, 7), (19, 6), (5, 13), (20, 12)))):  # kępki trawy
        for x, y in gdzie:
            w[y, x, :3] = b
    ram = ["..####..#####..####..", "..#...............#..", "###...............###", "#...................#", "#...................#", *["....................."] * 2, *["#...................#"] * 3, *["....................."] * 2, *["#...................#"] * 2]
    naloz(w, rys(ram, {"#": KREM}), 2, 2)
    naloz(w, obrys(rys(["...###..."] * 3 + ["#########"] * 3 + ["...###..."] * 3, {"#": (255, 255, 255)})), 7, 4)
    m[:16] = False
    w[m, :3] = GRANAT
    return w


# ---------------------------------------------------------------- wszystkie części
GUZIKI = {  # barwa: rozmiary w pikselach rysunku
    "G": "46x11 30x14 38x14 44x14 50x14 66x14 84x14 108x14 50x17", "S": "46x11 30x14 38x14 44x14 50x14 66x14 84x14 108x14 40x17",
    "O": "30x14 38x14 44x14 66x14", "C": "38x14 44x14", "B": "34x14 38x14 44x14", "Z": "39x11 38x14 44x14 50x14 66x14",
}


def czesci():
    G, K = palety()
    o = {}
    for s, h in ((220, 108), (240, 108), (240, 115), (240, 150)):  # dwa ostatnie: plecak z zagrodą
        o["okno_%dx%d" % (s, h)] = okno(s, h)
    for z, n in (("G", "Green"), ("B", "Blue"), ("P", "Pink"), ("Z", "Gold")):
        o["karta%s_190x20" % n] = karta(K[z], 190, 20)
        o["karta%s_190x27" % n] = karta(K[z], 190, 27)  # wyższa: karta notatnika
    for z, rozmiary in GUZIKI.items():
        for r in rozmiary.split():
            o["guz%s_%s" % (z, r)] = guzik(G[z], *map(int, r.split("x")))
    ra = dict(ZLOTA)
    for s, h in ((76, 18), (100, 18), (160, 15), (124, 24)):
        o["tablK_%dx%d" % (s, h)] = tablica(KREMOWA, s, h)  # kremowa rama, granat w środku: tytuły
    for s, h in ((100, 18), (124, 24)):  # tablica zwierzaka z kapsuły: złota rama, w środku barwa rzadkości z kodu
        o["tablR_%dx%d" % (s, h)] = tablica(ZLOTA, s, h, dziura=True)
        for q, p in (("M", MITYCZNA), ("D", MORSKA), ("S", CZARNA)):
            o["tabl%s_%dx%d" % (q, s, h)] = tablica_m(s, h, p)
        for n in SIODMA:
            o["tabl%s_%dx%d" % (n, s, h)] = rama7(n, s, h)
        for n in NAD:
            o["tabl%s_%dx%d" % (n, s, h)] = rama_nad(n, s, h)
        o["tablHero_%dx%d" % (s, h)] = rama_hero(s, h)
        o["tablPremium_%dx%d" % (s, h)] = rama_premium(s, h)
    o["licznik_44x12"] = pasek(ra, 44, 12)
    szary = dict(W=(150, 144, 178), J=(116, 108, 146), M=(86, 78, 116), C=(62, 54, 90), D=(48, 40, 74))
    for s, h in ((80, 73), (134, 23), (68, 14), (80, 80), (80, 115), (134, 15)):
        o["plyta_%dx%d" % (s, h)] = plyta(szary, s, h)
    # kafelek biały, barwę daje ImageColor3
    jasny = dict(W=(255, 255, 255), J=(240, 240, 240), M=(216, 216, 216), C=(156, 156, 156), D=(138, 138, 138))
    o["kafel"], o["kafelM"], o["kafelD"], o["kafelS"] = kafel(jasny, 25, 23), kafel_m(), kafel_d(), kafel_s()
    o.update({"kafel" + n: kafel7(n) for n in SIODMA})
    o.update({"kafel" + n: kafel_nad(n) for n in NAD})
    o["kafelHero"], o["kafelPremium"] = kafel_hero(), kafel_premium()
    ring = np.zeros((27, 29, 4), np.uint8)  # zaznaczenie: jasna ramka wystająca spod kafelka 25 × 23
    ring[1:-1], ring[:, 1:-1] = N + (255,), N + (255,)
    ring[2:-2, 1:-1], ring[1:-1, 2:-2] = (255, 214, 52, 255), (255, 214, 52, 255)  # złota; kremowa jest ramka pada
    o["kafelO"] = ring
    o["kafelB"] = np.where((ring[..., 3:] > 0) & (ring[..., :3] != N).any(-1, keepdims=True), np.uint8(255), ring)  # ta sama ramka biała, do barwienia: zaznaczone do sprzedaży
    o["miejsce"], o["miejsceP"] = miejsce(), miejsce_p()
    o["war_gold"] = wariant(lambda x, y: ((255, 250, 200), (255, 226, 84), (232, 160, 20)))
    o["war_diamond"] = wariant(lambda x, y: ((240, 255, 255), (134, 236, 255), (52, 160, 232)))
    o["war_rainbow"] = wariant(lambda x, y: (TECZA[(x + y) // 4 % 6],) * 3)
    # emerald: ciemne i jasne ścianki szlifu na zmianę; ruby: czerwień z różowymi klockami i białymi rogami
    o["war_emerald"] = wariant(lambda x, y: ((214, 255, 226), (70, 236, 146), (10, 136, 92)) if (x + y) // 5 % 2 else ((150, 250, 190), (18, 178, 104), (4, 104, 76)))
    o["war_ruby"] = wariant(lambda x, y: ((255, 246, 250),) * 3 if min(x, 24 - x) + min(y, 22 - y) < 6 else ((255, 206, 222), (255, 84, 140), (190, 18, 76)) if (x + y) // 5 % 2 else ((255, 132, 160), (222, 14, 58), (134, 4, 44)))
    o.update({"war_" + n: material(n) for n in MATERIALY})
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
    o["Slot4"] = slot4(o["Slot3"])
    o["Slot5"] = slot4(o["Slot3"], MORSKA, dict(W=(255, 255, 255), J=(240, 255, 252), M=(206, 250, 242), C=(140, 220, 214), D=(48, 150, 156)), kam=(48, 214, 206))
    o["Slot6"] = slot4(o["Slot3"], CZARNA, korona_=dict(M=(255, 206, 60), W=(255, 252, 232), C=(196, 116, 12)), kam=(255, 255, 255))
    o.update({"Slot" + n: slot7(o["Slot3"], n) for n in SIODMA})
    o["SlotPremium"] = slot_premium(o["Slot3"])
    o["SlotHero"] = slot_hero(o["Slot3"])
    return o


# ---------------------------------------------------------------- atlasy
RUNDA4 = {*KROL, "war_emerald", "war_ruby", "kafelD", "kafelS", "Slot5", "Slot6", *KORONY}
ZAGRODA = {"okno_240x115", "okno_240x150", "plyta_80x80", "plyta_80x115", "plyta_134x15", "guzO_30x14", "kafelB", "miejsce", "miejsceP"}  # siódma runda: plecak z zagrodą


def drobny(n):  # znaki nazw i szare zwierzaki piątej i szóstej rundy: piksel rysunku to tylko 2 × 2 w pliku. Mają same szarości, więc kompresja ich nie psuje, a zajmują ćwierć miejsca
    return runda(n) in (3, 4, 6, 8, 10, 14) and (n[:2] == "zn" or n[-2:] == "_g")


def runda(n):
    """14: cztery strzały do notatników 4–6 (ikony i jedenaście znaków); 13: kafelki i ramy rzadkości nad drabiną; 12: korony wielkości po INFINITE; 11: ramki materiałów po RUBY; 10: Red Thread (ikona, cztery znaki) i obręcz HERO; 9: zwierzak klubowy (ikona); 8: Midas Paw (ikona, cztery znaki, kafelek, ramy i obręcz PREMIUM); 7: goryl i Nine (ikony), żeby numer szóstej rundy działał, dopóki nowa strona nie jest wgrana; 6: Butterfly Effect (ikona z Blendera i dwa znaki) i bohaterowie filmu (ikony, kafelek i ramy HERO); 5: kafelki, ramy i obręcze od PRIMAL do OMEGA i nowe dla SECRET, trzy najrzadsze zwierzaki sekretne, plecak z zagrodą; 0: pierwsze atlasy, 1: duży update, 3: trzy ostatnie krainy i jedenaście strzałów, 4: zwierzaki sekretne i cała szósta runda (HAUNTED HOLLOW, DRAGON SHRINE, osiem strzałów, PET INDEX), 2: EMERALD, RUBY, DIVINE, SECRET, trzy największe korony szare zwierzaki do barwienia i zwierzaki z kuli. Każda runda ma własne strony, więc dawne się nie zmieniają i nie trzeba ich wgrywać drugi raz."""
    if n.split("_")[0] in NOWE_14 or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_14:  # osobna strona, więc wcześniejsze zostają wgrane
        return 14
    if re.match(r"(kafel|tabl)(%s)(_|$)" % "|".join(NAD), n):  # osobna strona, więc wcześniejsze zostają wgrane
        return 13
    if n in KORONY_12:
        return 12
    if n[:4] == "war_" and n[4:] in MATERIALY:  # osobna strona, więc wcześniejsze zostają wgrane
        return 11
    if n.split("_")[0] == "SkillBracia" or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_10 or n == "SlotHero":  # osobna strona, więc wcześniejsze zostają wgrane
        return 10
    if n in KLUB:  # osobna strona, więc wcześniejsze zostają bez zmian
        return 9
    if n in BOHATEROWIE[2:]:
        return 7
    if n.split("_")[0] == "SkillMidas" or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_8 or re.match(r"(kafel|tabl|Slot)Premium(_|$)", n):  # strzał premium: osobna strona, więc wcześniejsze zostają wgrane
        return 8
    if n.split("_")[0] in Z_BLENDERA or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_7 or n in BOHATEROWIE or re.match(r"(kafel|tabl)Hero(_|$)", n):
        return 6
    if n in ZAGRODA or n in RYSOWANE or re.match(r"(kafel|tabl|Slot)(%s)(_|$)" % "|".join(SIODMA), n):
        return 5
    rzecz = re.sub(r"_[mog]$", "", n)
    m = re.match(r"(but|bramka)(\d+)$", rzecz)
    if n in TAJNE or n == "index" or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_6 or m and int(m[2]) > {"but": 24, "bramka": 21}[m[1]] \
            or any(isinstance(d.get(rzecz), tuple) and d[rzecz][0] in NOWE6 for d in (ZWIERZ, NOTESY, SKILLE, KAFLE_OBRON)):
        return 4
    if m and int(m[2]) > {"but": 18, "bramka": 15}[m[1]] or rzecz in KAFLE_OBRON or n[:2] == "zn" and chr(int(n[2:], 16)) in ZNAKI_5:
        return 3
    if any(isinstance(d.get(rzecz), tuple) and d[rzecz][0] in NOWE for d in (ZWIERZ, NOTESY, SKILLE)):
        return 3
    if n in RUNDA4 or re.match(r"tabl[DS]_", n) or n[-2:] == "_g" and n[:-2] in ZWIERZ:
        return 2
    m = re.match(r"(but|bramka|notes)(\d+)(_m)?$", n)
    if m:
        return int(int(m[2]) > {"but": 12, "bramka": 9, "notes": 3}[m[1]])
    return int(n in ZWIERZ and isinstance(ZWIERZ[n], tuple) or isinstance(SKILLE.get(n.split("_")[0]), tuple) or n in ("Slot4", "kafelM", "kartaGold_190x27") or n.startswith("tablM_")
               or n[:2] == "zn" and n[2:] in ["%x" % ord(c) for c in "氷彗星雷虎跳撃虹晶突不死鳳凰獅子新"])


def uloz(rzeczy, od, luz=6):  # drobne liczą się za pół
    rzeczy = {n: w[::2, ::2] if drobny(n) else w for n, w in rzeczy.items()}
    return uloz_(rzeczy, od, luz)


def uloz_(rzeczy, od, luz):  # półki: najwyższe najpierw, odstęp 1 piksel rysunku; luz: o ile niższa rzecz może jeszcze stanąć na półce; → [(numer, x, y)], ile atlasów
    miejsca, atlasy, bok = {}, [], 1024 // P
    for n, w in sorted(rzeczy.items(), key=lambda q: (-q[1].shape[0], -q[1].shape[1], q[0])):
        h, s = w.shape[0] + 1, w.shape[1] + 1
        for nr, a in enumerate(atlasy + [None]):
            if a is None:
                a = {"y": 0, "p": []}
                atlasy.append(a)
            p = next((p for p in a["p"] if p[2] >= h and p[2] <= h + luz and p[0] + s <= bok + 1), None)
            if not p and a["y"] + h <= bok + 1:
                p = [0, a["y"], h]
                a["p"].append(p)
                a["y"] += h
            if p:
                miejsca[n] = (od + nr, p[0], p[1])
                p[0] += s
                break
    return miejsca, len(atlasy)


def uloz_ciasno(rzeczy, od):  # siódma runda: ta sama kolejność, ale każda rzecz staje w najwyższym wolnym miejscu strony; na półkach zostawało tyle dziur, że dwie ramy szły na osobną stronę
    miejsca, kartki, bok = {}, [], 1024 // P + 1
    for n, w in sorted(rzeczy.items(), key=lambda q: (-q[1].shape[0], -q[1].shape[1], q[0])):
        h, s = w.shape[0] + 1, w.shape[1] + 1
        for nr, k in enumerate(kartki + [None]):
            if k is None:
                k = np.zeros((bok, bok), int)
                kartki.append(k)
            c = np.pad(k.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
            wolne = np.argwhere(c[h:, s:] - c[:-h, s:] - c[h:, :-s] + c[:-h, :-s] == 0)
            if len(wolne):
                y, x = map(int, wolne[0])
                k[y:y + h, x:x + s] = 1
                miejsca[n] = (od + nr, x, y)
                break
    return miejsca, len(kartki)


def duze(w, p=P):  # piksel rysunku = 4 × 4; pod przezroczystym ta sama barwa co obrys, żeby kompresja nie zrobiła jasnej obwódki
    w = w.copy()
    w[w[..., 3] == 0] = (*N, 0)
    return w.repeat(p, 0).repeat(p, 1)


BANERY = [("mix4_banery", 56, 2280, 6, 5, (("Dzwiek", 46, 688), ("Klebek", 736, 1380), ("Czas", 1427, 2074), ("Zycia", 2121, 2765), ("Smok", 2812, 3458))),
          ("mix14_banery", 54, 2281, 5, 5, (("Lod", 42, 690), ("Grom", 733, 1383), ("Pryzmat", 1425, 2077), ("Feniks", 2119, 2766), ("Lew", 2808, 3458))),
          ("mix21_banery", 53, 2281, 5, 5, (("Wir", 41, 630), ("Kraken", 667, 1237), ("Cien", 1271, 1838), ("Pixel", 1871, 2367), ("Pociag", 2399, 2884), ("Mech", 2918, 3459))),
          ("mix22_banery", 33, 2525, 5, 5, (("Ksiezyc", 28, 636), ("Rydwan", 664, 1264)))]
SEKRET_BANERY = (("Otchlan", 1300, 1890), ("Lotos", 1932, 2522), ("Geneza", 2563, 3163))  # góra i dół złotej ramki na mix22_banery
# mix29: banery są niższe, więc rysunek zaczyna się dalej w lewo: góra, dół, lewy brzeg wycinka (ściśnięcie najwyżej o 5%)
BANERY_6 = (("Karty", 26, 470, 566), ("Lustro", 501, 945, 548), ("Szachy", 976, 1421, 488), ("Poludnie", 1452, 1901, 500), ("Duchy", 1932, 2363, 531), ("Smoki", 2394, 2817, 566))
SEKRET_6 = (("Sen", 2847, 3294, 30, 2136), ("Final", 3326, 3809, 29, 2137))  # ramka: góra, dół, lewo, prawo; nadmiar szerokości znika z gładkiego pola po lewej


def start():
    """Tło ekranu ładowania (zrodla/pierwsze/Wczytywanie.client.luau): 2016 × 1134 w czterech kawałkach, bo Roblox zmniejsza obrazki większe niż 1024.
    Każdy kawałek 1024 × 583 ma na bokach po 8 pikseli sąsiada, żeby na łączeniu nie było kreski. Start0: ta sama scena w dużych pikselach, pobiera się od razu."""
    a = Image.fromarray(arkusz("mix32_wczytywanie")[4:-4, :, :3])  # 2688 × 1520 bez ośmiu wierszy to dokładnie 16:9
    a.resize((128, 72), Image.BOX).save(os.path.join(OUT, "C11Start0.png"), optimize=True)
    a = np.pad(np.asarray(a.resize((2016, 1134), Image.LANCZOS)), ((8, 8), (8, 8), (0, 0)), "edge")
    for i in range(4):
        x, y = i % 2 * 1008, i // 2 * 567
        Image.fromarray(a[y:y + 583, x:x + 1024]).save(os.path.join(OUT, "C11Start%d.png" % (i + 1)), optimize=True)


def banery():
    """Baner: tło i rzeczy z klocków zostają w pełnej rozdzielczości, bo stoi na nich kotek z arkusza; zapis 1024 × 289 jak dotąd."""
    for nazwa, im in ((n, arkusz(p)[y0 + g:y1 - d, x0:x1, :3].copy()) for p, x0, x1, g, d, l in BANERY for n, y0, y1 in l):
        # chmura i nitka kończą się schodkami przed lewym brzegiem, bo dalej baner jest gładki
        brzeg, barwa = {"Klebek": ((130, 210, 90, 150, 60) + (30,) * 11, (43, 15, 82)), "Grom": ((150, 84, 126, 60, 42, 30, 0, 0, 0, 0, 30, 60, 30, 84, 126, 168), (37, 17, 83)), "Pociag": ((0,) * 8 + (580, 610, 640, 610), (76, 1, 42))}.get(nazwa, ((), 0))
        for k, x in enumerate(brzeg):
            im[k * 42:k * 42 + 42, :x] = barwa
        im = Image.fromarray(im)
        sz = im.height * 1024 / 289
        im = im.crop((round(max(0, im.width - sz)), 0, im.width, im.height)).resize((1024, 289), Image.LANCZOS)
        im.save(os.path.join(OUT, "C11BanerMix%s.png" % nazwa))
    for nazwa, y0, y1 in SEKRET_BANERY:  # sekretne mają złotą ramkę dookoła, więc biorą cały baner (804 × 188 na ekranie), a nie prawe trzy czwarte
        im = Image.fromarray(arkusz("mix22_banery")[y0:y1, 38:2522, :3])
        im.resize((1024, 240), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMix%s.png" % nazwa))
    a = arkusz("mix29_banery")[..., :3].copy()
    lapa = a[262:374, 678:778]  # trefl na karcie to prawdziwy znak z kart: w jego miejsce wchodzi łapka z karty obok
    m = Image.fromarray(((lapa[..., 2].astype(int) - lapa[..., 0] > 125) * 255).astype(np.uint8)).rotate(-50, Image.BICUBIC, expand=True)
    l = Image.new("RGB", m.size, (22, 104, 208))
    m, l = [q.resize((round(q.width * .62), round(q.height * .62)), Image.LANCZOS) for q in (m, l)]
    k = a[348:414, 1420:1492]
    czysty = nd.label(k[..., 0] < 205)[0]
    czysty = nd.binary_dilation(czysty == np.bincount(czysty[20:46, 24:48].ravel(), minlength=2)[1:].argmax() + 1, iterations=3)
    k[czysty] = np.median(k[~czysty], 0)
    im = Image.fromarray(a)
    for w, b in ((m.filter(ImageFilter.MaxFilter(5)), Image.new("RGB", m.size, (12, 30, 96))), (m, l)):
        im.paste(b, (1456 - m.width // 2, 381 - m.height // 2), w)
    a = np.asarray(im).copy()
    for y, x in ((2730, 604), (2772, 590)):  # smoki: chmura kończy się schodkami przed lewym brzegiem
        a[y:y + 42, :x] = np.median(a[2500:2700, 420:500].reshape(-1, 3), 0)
    for nazwa, y0, y1, x0 in BANERY_6:
        Image.fromarray(a[y0:y1, x0:2141]).resize((1024, 289), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMix%s.png" % nazwa))
    for nazwa, y0, y1, x0, x1 in SEKRET_6:
        ile = x1 - x0 - round((y1 - y0) * 1024 / 240)
        im = np.delete(a[y0:y1, x0:x1], np.s_[90:90 + ile], 1)
        Image.fromarray(im).resize((1024, 240), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMix%s.png" % nazwa))

    Image.fromarray(arkusz("mix34_baner")[..., :3]).resize((1024, 289), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMixSkrzydla.png"))  # cały z kodu i Blendera: swiat/baner_motyl/baner.py
    Image.fromarray(arkusz("mix36_baner_midas")[..., :3]).resize((1024, 289), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMixMidas.png"))  # też: swiat/midas/baner.py
    Image.fromarray(arkusz("mix38_baner_bracia")[..., :3]).resize((1024, 289), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMixBracia.png"))  # też: swiat/bracia/baner.py
    for nr, n in ((40, "Rozdymka"), (42, "Mlot"), (44, "Ufo"), (46, "Planety")):  # też: swiat/{rozdymka,mlot,ufo,planety}/baner.py
        Image.fromarray(arkusz("mix%d_baner_%s" % (nr, n.lower()))[..., :3]).resize((1024, 289), Image.LANCZOS).save(os.path.join(OUT, "C11BanerMix%s.png" % n))


def zapisz():
    cz = czesci()
    ik = ikony([cz["Slot%d" % i] for i in (1, 2, 3)])
    razem_ = {**cz, **ik}
    miejsca, ile = {}, 0
    for r in range(15):
        q = {n: w for n, w in razem_.items() if runda(n) == r}
        m, i = uloz_ciasno(q, ile + 1) if r == 5 else uloz(q, ile + 1, 99 if r == 4 else 6)  # w szóstej rundzie zapełniają się też końce wysokich półek, bo inaczej ostatnia strona byłaby dwa razy większa
        miejsca, ile = {**miejsca, **m}, ile + i
    plotna = [np.zeros((1024, 1024, 4), np.uint8) for _ in range(ile)]
    for p in plotna:
        p[..., :3] = N
    for n, (nr, x, y) in miejsca.items():
        w = duze(razem_[n], P // 2 if drobny(n) else P)
        plotna[nr - 1][y * P:y * P + w.shape[0], x * P:x * P + w.shape[1]] = w
    for i, p in enumerate(plotna):
        yy = np.where((p[..., 3] > 0).any(1))[0][-1] + 1
        wys = next(v for v in (256, 512, 1024) if v >= yy)
        b, f = io.BytesIO(), os.path.join(OUT, "C11UIMix%d.png" % (i + 1))
        Image.fromarray(p[:wys]).save(b, "PNG", optimize=True)
        if not os.path.exists(f) or open(f, "rb").read() != b.getvalue():  # strona bez zmian zostaje nietknięta, bo czyjś podgląd może ją właśnie czytać
            open(f, "wb").write(b.getvalue())
    for f in os.listdir(OUT):  # zbędne dopiero na końcu: gdy ktoś trzymał plik otwarty, kasowanie na początku zostawiało grę bez połowy stron
        m = re.match(r"C11UIMix(\d+)\.png$", f)
        if m and int(m[1]) > ile:
            os.remove(os.path.join(OUT, f))
    lin = ["-- Pisze narzedzia/mix/ui.py. Część: { obraz, x, y, szerokość, wysokość, skala }; miary w pikselach pliku = w jednostkach ekranu (piksel rysunku ma 4).",
           "-- skala: 1 = piksel rysunku na 4 jednostki, 0.5 = na 2 jednostki (ikony); dwa razy więcej, gdy piksel rysunku ma w pliku tylko 2 (nowe znaki i szare zwierzaki). nazwa_SZERxWYS: rozmiary w pikselach rysunku, dobiera je Baza.", "return {"]
    for n, w in razem_.items():
        nr, x, y = miejsca[n]
        h, w = w.shape[:2]
        sk, p = 0.5 if n in ik or n in ("klawisz", "klawiszD") else 1, P
        if drobny(n):
            sk, p = sk * 2, P // 2
        lin.append('\t%s = { "UIMix%d", %d, %d, %d, %d, %s },' % (n if re.match(r"^[A-Za-z_]\w*$", n) else '["%s"]' % n, nr, x * P, y * P, w * p, h * p, "%g" % sk))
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
    for b, n in (("czas", "Czas"), ("dzwiek", "Dzwiek"), ("klebek", "Klebek"), ("smok", "Smok"), ("zycia", "Zycia"), ("lod", "Lod"), ("grom", "Grom"), ("pryzmat", "Pryzmat"), ("feniks", "Feniks"), ("lew", "Lew"), *((n.lower(), n) for n in ("Kraken", "Wir", "Cien", "Pixel", "Pociag", "Mech", "Ksiezyc", "Rydwan", "Otchlan", "Lotos", "Geneza", "Karty", "Lustro", "Szachy", "Poludnie", "Duchy", "Smoki", "Sen", "Final", "Skrzydla", "Midas", "Bracia", "Rozdymka", "Mlot", "Ufo", "Planety"))):
        lin.append('\tbaner_%s = "%s", -- baner skilla w notatniku' % (b, adres("C11BanerMix" + n)))
    lin.append('\tindex_banery = "%s", -- banery PET INDEX (narzedzia/mix/ui_index.py)' % adres("C11Index"))
    lin.append("}\n")
    open(p, "w", encoding="utf-8", newline="\n").write("\n".join(lin))
    p = os.path.join(C11, "zrodla", "pierwsze", "Wczytywanie.client.luau")  # ten skrypt nie może czekać na Grafiki, więc adresy ma u siebie
    if os.path.exists(p):
        t = open(p, encoding="utf-8").read()
        t = re.sub(r'\b(Start\d) = "rbxassetid://[^"]*"', lambda m: '%s = "%s"' % (m[1], adres("C11" + m[1])), t)
        open(p, "w", encoding="utf-8", newline="\n").write(t)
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
    strona([n for n in nazwy[od:] if n in IKONY or n.split("_")[0] in IKONY or n[:3] in ("kop", "str", "big", "hug", "col", "ind") or n in KORONY or n in KORONY_12], "ikony.jpg", 5)
    strona([n for n in nazwy[od:] if n in ZWIERZ or n[:-2] in ZWIERZ or n in KROL + TAJNE + BOHATEROWIE + KLUB or n[:3] == "but" or n[:6] == "bramka" and n[6:7].isdigit()], "rzeczy.jpg", 5)
    strona([n for n in nazwy[od:] if n[:5] == "Skill"], "skille.jpg", 5)


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--arkusze" in a:
        ARK = a[a.index("--arkusze") + 1]
    banery()
    start()
    wynik = zapisz()  # na końcu, bo sprawdza, które obrazki się zmieniły
    if "--plansza" in a:
        plansza(wynik, a[a.index("--plansza") + 1])
