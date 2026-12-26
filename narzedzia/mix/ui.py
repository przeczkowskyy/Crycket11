#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Interfejs w stylu MIX: z arkuszy mix1–mix7, mix11–mix14 i mix18–mix22 robi atlasy C11UIMix1.png, C11UIMix2.png…, banery i tabele zrodla/wspolne/Atlas.luau oraz Grafiki.luau.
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
    return nd.find_objects(plamy(nazwa))


@lru_cache(None)
def plamy(nazwa):
    return nd.label(nd.binary_dilation(arkusz(nazwa)[..., 3] > 128, iterations=2))[0]


NOWE = ("mix18_zwierzaki", "mix19_rzeczy", "mix20_skille")  # arkusze piątej rundy (26.12.2026)


def czesc(nazwa, nr):  # nr: numer części tego arkusza albo para (inny arkusz, numer)
    if isinstance(nr, tuple):
        nazwa, nr = nr
    s = spis(nazwa)[nr - 1]
    w = arkusz(nazwa)[s].copy()
    if nazwa in NOWE:  # rzeczy stoją ciasno: ogon sąsiada wchodziłby w róg wycinka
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
}


ZNAKI_5 = "深海魔手旋風螺影猫乱舞画素崩壊超列車鋼鉄巨月落咆哮太陽戦鯨静寂白蓮天地創造"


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
NOTESY = {"notes4": (A12, 15), "notes5": (A12, 13), "notes6": (A12, 14), "notes7": (A19, 15), "notes8": (A19, 13), "notes9": (A19, 14)}
ZWIERZ = {"krolik": 2, "kaczka": 4, "lis": 3, "jelen": 1, "jez": 7, "fenek": 6, "skarabeusz": 8, "sfinks": 5, "mis": 12, "chomik": 9, "owca": 11, "smoczek": 10}
ZWIERZ |= {n: (A11, nr) for n, nr in {"krab": 5, "foka": 1, "osmiornica": 3, "rekin": 4, "wieloryb": 2, "salamandra": 10, "nietoperz": 9, "byk": 8, "feniksik": 6, "cerber": 7,
                                      "ufoludek": 11, "robopies": 15, "meduza": 13, "jednorozec": 12, "tygrys": 14}.items()}
ZWIERZ |= {n: (A18, nr) for n, nr in {"mors": 5, "sowa": 1, "mamut": 3, "yeti": 4, "narwal": 2, "mysz": 8, "szop": 7, "kameleon": 10, "pantera": 9, "trex": 6,
                                      "golab": 14, "baran": 15, "lewek": 12, "hydra": 13, "kirin": 11}.items()}
# pyszczki: lewe oko (x), góra oczu (y; None: oczy wyszły dobrze), prawe oko (x), środek nosa (x, y). W tej skali oko i uśmiech mają po parę pikseli, więc są postawione równo
PYSZCZKI = {"krolik": (3, 14, 12, 8, 18), "lis": (4, None, 13, 10, 17), "jelen": (5, 14, 13, 10, 18), "jez": (5, None, 14, 10, 19), "fenek": (7, 15, 15, 12, 18),
            "skarabeusz": (3, None, 12, 9, 20), "sfinks": (6, 12, 14, 11, 16), "mis": (5, 9, 13, 10, 13), "chomik": (5, 11, 13, 10, 15), "owca": (5, 11, 12, 9, 15), "smoczek": (2, 11, 10, 7, 15)}
BUTY = [2, 3, 1, 4, 5, 6, 7, 8, 10, 11, 12, 9] + [(A12, i) for i in (3, 4, 1, 2, 5, 6)] + [(A19, i) for i in (5, 4, 6, 2, 3, 1)]
BRAMKI = [1, 2, 3, 6, 5, 4, 9, 7, 8] + [(A12, i) for i in (10, 7, 12, 8, 9, 11)] + [(A19, i) for i in (10, 8, 11, 7, 12, 9)]
SKILLE = {"SkillDzwiek": 1, "SkillKlebek": 5, "SkillCzas": 2, "SkillZycia": 3, "SkillSmok": 4, "SkillZwykly": 6,
          "SkillLod": (A13, 1), "SkillGrom": (A13, 2), "SkillPryzmat": (A13, 3), "SkillFeniks": (A13, 4), "SkillLew": (A13, 5)}
SKILLE |= {"Skill" + n: (A20, nr) for n, nr in {"Wir": 1, "Kraken": 2, "Cien": 3, "Pixel": 4, "Pociag": 5, "Mech": 6, "Ksiezyc": 7, "Rydwan": 8, "Otchlan": 9, "Lotos": 10, "Geneza": 11,
                                                "Sekret": 18}.items()}  # Sekret: złoty „?”, dopóki gracz nie ma sekretnego strzału
SEKRETNE = ("SkillOtchlan", "SkillLotos", "SkillGeneza", "SkillSekret")
KAFLE_OBRON = {"ObronaLawina": (A20, 12), "ObronaRonin": (A20, 13), "ObronaWrota": (A20, 14), "KrainaLodowiec": (A20, 15), "KrainaMiasto": (A20, 16), "KrainaOlimp": (A20, 17)}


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
# ("o", x, y) stawia oko, ("O", x, y) oko na białym pyszczku: odblask ma ciemne tło ze wszystkich stron, ("u", x, y) nos z uśmiechem (x: środek), ("k", x, y, wiersze, barwy) dowolny rysunek, "K" to samo z ciemnym obrysem.
GLOWA = {"g": (75, 62, 81), "G": (98, 85, 107), "d": (45, 34, 51), "c": (249, 227, 217), "p": (247, 175, 195), "k": (24, 10, 30), "N": N}
ZLOTE = {"j": (255, 240, 158), "y": (255, 204, 40), "o": (214, 132, 12)}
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

TAJNE = ["aksolotl", "kapibara", "zacmienie"]  # zwierzaki sekretne: tak samo, obrazy robi modele/kostki_sekret.py --render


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
    "SkillSekret": ((18, 12, 28), {"y": (255, 208, 48), "o": (214, 124, 12)}, [
        "....yyyyy....", "...yyyyyyy...", "..yyy...yyy..", "..yyo...yyy..", "..oo....yyy..", ".......yyyo..", "......yyyo...",
        ".....yyyo....", ".....yyo.....", ".....ooo.....", ".............", ".....yyy.....", ".....yyo....."]),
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
           "SkillKsiezyc": (3, .50, .50, .94), "SkillRydwan": (3, .53, .50, .94), "SkillOtchlan": (3, .50, .49, .94), "SkillLotos": (3, .50, .52, .92), "SkillGeneza": (3, .50, .50, .94)}  # lew: Slot4 ma ten sam otwór co Slot3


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
    tlo = {"SkillMech": (30, 8, 30), "SkillKsiezyc": (36, 8, 52), "SkillPociag": (40, 4, 24)}.get(n, tlo)  # obraz dochodzi tam do ramki, więc jego brzeg nie jest tłem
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


def tablica_m(szer, wys, p=MITYCZNA):  # rama zwierzaka MYTHIC (DIVINE, SECRET): co drugi klocek w barwie rzadkości, reszta złota
    w = tablica(ZLOTA, szer, wys, dziura=True)
    zl, mi = [np.array([p[k] for k in "WJMCD"], int) for p in (ZLOTA, p)]
    x0 = [0] + [x + 1 for x in szwy(2, szer - 4, 11)] + [szer]
    for i, (a, b) in enumerate(zip(x0, x0[1:])):
        if i % 2 == 0:
            q = w[:, a:b]
            r = np.abs(q[..., None, :3].astype(int) - zl).sum(-1)
            m = (r.min(-1) < 30) & (q[..., 3] > 0)
            q[m, :3] = mi[r.argmin(-1)[m]]
    return w


PILKA = ["....wkkkw....", "..wwwkkkwww..", ".wwwwwkwwwww.", ".wwwwwwwwwww.", "kkwwwkkkwwwkk", "kkwwkkkkkwwkk", "kwwwkkkkkwwwk", "wwwwwkkkwwwww", "wwwwwwwwwwwww", ".swkkwwwkkws.", ".sskkkwkkkss.", "..sskkwkkss..", "....sssss...."]


PILKA_S = ["...wwkww...", ".wwwkkkwww.", ".wwwwkwwww.", "wwwwwwwwwww", "kkwwkkkwwkk", "kkwkkkkkwkk", "wwwwkkkwwww", "wwwwwwwwwww", ".skkwwwkks.", ".sskkwkkss.", "...sssss..."]  # na kafelkach skilli
LAPKA_M = ["#.#.#", ".....", ".###.", "#####", ".###."]
# małe łapki i piłki na nowych rzeczach: gdzie (x, y), co i jaką barwą
NALEPKI = {"notes4": (12, 18, LAPKA, (255, 204, 60)), "notes5": (11, 8, LAPKA, (255, 196, 72)), "notes6": (11, 7, LAPKA, (255, 204, 72)),
           "notes5_m": (5, 3, LAPKA_M, (255, 196, 72)), "notes6_m": (5, 3, LAPKA_M, (255, 204, 72)), "notes7_m": (6, 4, LAPKA_M, (255, 196, 24)), "notes9_m": (6, 3, LAPKA_M, (226, 146, 12)), "SkillLod": (5, 12, None, None), "SkillPryzmat": (8, 15, None, None)}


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
    o["moneta_m"], o["plecak"], o["IconBall_m"] = moneta_mala(), plecak(o["plecak"]), pilka()
    o["kop"] = kop(26, (8, 8))
    o["kop_m"] = kop(14, (4, 5))
    for n, nr in NOTESY.items():
        o[n] = nalep(n, popraw(n, domknij(do(czesc("", nr), 30, 18))))
        o[n + "_m"] = nalep(n + "_m", popraw(n + "_m", domknij(do(czesc("", nr), 16, 12, srodek=0.7))))
    for n in ZWIERZ:
        o[n] = zwierzak(n)
        o[n + "_g"] = szary(o[n])
    for n in KROL + TAJNE:
        o[n] = z_modelu(n)
    for i, nr in enumerate(BUTY):
        n = "but%02d" % (i + 1)
        o[n] = popraw(n, domknij(do(czesc("mix6_buty", nr), 34, 20)))
    for i, nr in enumerate(BRAMKI):
        o["bramka%02d" % (i + 1)] = popraw("bramka%02d" % (i + 1), bramka(nr, 36))
        o["bramka%02d_m" % (i + 1)] = bramka(nr, 20)  # do małego slotu
    for n, nr in SKILLE.items():
        if n != "SkillZwykly":  # zwykły strzał ma piłkę, z arkusza jest tylko obraz na przycisk (_o)
            o[n] = nalep(n, do(czesc("mix3_skille", nr), 32, 20))
    for n, nr in KAFLE_OBRON.items():
        o[n] = do(czesc("", nr), 32, 20)
    for n in MALE:
        o[n + "_m"] = maly_skill(n)
    for n in OKRAGLE:
        o[n + "_o"] = okragly(n, obrecze[OKRAGLE[n][0] - 1])
    o["strzalka"], o["strzalka2"] = strzalka(), strzalka2()
    o["big_m"], o["huge_m"], o["colossal_m"] = korona((226, 146, 84), (150, 78, 40), (150, 78, 40)), korona((226, 230, 246), (146, 150, 186), (92, 176, 240)), korona((255, 214, 52), (206, 124, 10), (240, 60, 96))
    for n, (ks, b, kam, d) in KORONY.items():
        o[n] = korona2(ks, b or TECZA, kam, d)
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
    o["licznik_44x12"] = pasek(ra, 44, 12)
    szary = dict(W=(150, 144, 178), J=(116, 108, 146), M=(86, 78, 116), C=(62, 54, 90), D=(48, 40, 74))
    for s, h in ((80, 73), (134, 23), (68, 14)):
        o["plyta_%dx%d" % (s, h)] = plyta(szary, s, h)
    # kafelek biały, barwę daje ImageColor3
    jasny = dict(W=(255, 255, 255), J=(240, 240, 240), M=(216, 216, 216), C=(156, 156, 156), D=(138, 138, 138))
    o["kafel"], o["kafelM"], o["kafelD"], o["kafelS"] = kafel(jasny, 25, 23), kafel_m(), kafel_d(), kafel_s()
    ring = np.zeros((27, 29, 4), np.uint8)  # zaznaczenie: jasna ramka wystająca spod kafelka 25 × 23
    ring[1:-1], ring[:, 1:-1] = N + (255,), N + (255,)
    ring[2:-2, 1:-1], ring[1:-1, 2:-2] = (255, 214, 52, 255), (255, 214, 52, 255)  # złota; kremowa jest ramka pada
    o["kafelO"] = ring
    o["war_gold"] = wariant(lambda x, y: ((255, 250, 200), (255, 226, 84), (232, 160, 20)))
    o["war_diamond"] = wariant(lambda x, y: ((240, 255, 255), (134, 236, 255), (52, 160, 232)))
    o["war_rainbow"] = wariant(lambda x, y: (TECZA[(x + y) // 4 % 6],) * 3)
    # emerald: ciemne i jasne ścianki szlifu na zmianę; ruby: czerwień z różowymi klockami i białymi rogami
    o["war_emerald"] = wariant(lambda x, y: ((214, 255, 226), (70, 236, 146), (10, 136, 92)) if (x + y) // 5 % 2 else ((150, 250, 190), (18, 178, 104), (4, 104, 76)))
    o["war_ruby"] = wariant(lambda x, y: ((255, 246, 250),) * 3 if min(x, 24 - x) + min(y, 22 - y) < 6 else ((255, 206, 222), (255, 84, 140), (190, 18, 76)) if (x + y) // 5 % 2 else ((255, 132, 160), (222, 14, 58), (134, 4, 44)))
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
    return o


# ---------------------------------------------------------------- atlasy
RUNDA4 = {*KROL, "war_emerald", "war_ruby", "kafelD", "kafelS", "Slot5", "Slot6", *KORONY}


def drobny(n):  # znaki nazw i szare zwierzaki piątej rundy: piksel rysunku to tylko 2 × 2 w pliku. Mają same szarości, więc kompresja ich nie psuje, a zajmują ćwierć miejsca
    return runda(n) == 3 and (n[:2] == "zn" or n[-2:] == "_g")


def runda(n):
    """0: pierwsze atlasy, 1: duży update, 3: trzy ostatnie krainy i jedenaście strzałów, 4: zwierzaki sekretne, 2: EMERALD, RUBY, DIVINE, SECRET, trzy największe korony szare zwierzaki do barwienia i zwierzaki z kuli. Każda runda ma własne strony, więc dawne się nie zmieniają i nie trzeba ich wgrywać drugi raz."""
    if n in TAJNE:
        return 4
    rzecz = re.sub(r"_[mog]$", "", n)
    m = re.match(r"(but|bramka)(\d+)$", rzecz)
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


def uloz(rzeczy, od):  # drobne liczą się za pół
    rzeczy = {n: w[::2, ::2] if drobny(n) else w for n, w in rzeczy.items()}
    return uloz_(rzeczy, od)


def uloz_(rzeczy, od):  # półki: najwyższe najpierw, odstęp 1 piksel rysunku; → [(numer, x, y)], ile atlasów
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


def duze(w, p=P):  # piksel rysunku = 4 × 4; pod przezroczystym ta sama barwa co obrys, żeby kompresja nie zrobiła jasnej obwódki
    w = w.copy()
    w[w[..., 3] == 0] = (*N, 0)
    return w.repeat(p, 0).repeat(p, 1)


BANERY = [("mix4_banery", 56, 2280, 6, 5, (("Dzwiek", 46, 688), ("Klebek", 736, 1380), ("Czas", 1427, 2074), ("Zycia", 2121, 2765), ("Smok", 2812, 3458))),
          ("mix14_banery", 54, 2281, 5, 5, (("Lod", 42, 690), ("Grom", 733, 1383), ("Pryzmat", 1425, 2077), ("Feniks", 2119, 2766), ("Lew", 2808, 3458))),
          ("mix21_banery", 53, 2281, 5, 5, (("Wir", 41, 630), ("Kraken", 667, 1237), ("Cien", 1271, 1838), ("Pixel", 1871, 2367), ("Pociag", 2399, 2884), ("Mech", 2918, 3459))),
          ("mix22_banery", 33, 2525, 5, 5, (("Ksiezyc", 28, 636), ("Rydwan", 664, 1264)))]
SEKRET_BANERY = (("Otchlan", 1300, 1890), ("Lotos", 1932, 2522), ("Geneza", 2563, 3163))  # góra i dół złotej ramki na mix22_banery


def start():
    """Tło ekranu ładowania (zrodla/pierwsze/Wczytywanie.client.luau): 2016 × 1134 w czterech kawałkach, bo Roblox zmniejsza obrazki większe niż 1024.
    Każdy kawałek 1024 × 583 ma na bokach po 8 pikseli sąsiada, żeby na łączeniu nie było kreski. Start0: ta sama scena w dużych pikselach, pobiera się od razu."""
    a = Image.fromarray(arkusz("mix16_wczytywanie")[..., :3])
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


def zapisz():
    cz = czesci()
    ik = ikony([cz["Slot%d" % i] for i in (1, 2, 3)])
    razem_ = {**cz, **ik}
    miejsca, ile = {}, 0
    for r in (0, 1, 2, 3, 4):
        m, i = uloz({n: w for n, w in razem_.items() if runda(n) == r}, ile + 1)
        miejsca, ile = {**miejsca, **m}, ile + i
    plotna = [np.zeros((1024, 1024, 4), np.uint8) for _ in range(ile)]
    for p in plotna:
        p[..., :3] = N
    for n, (nr, x, y) in miejsca.items():
        w = duze(razem_[n], P // 2 if drobny(n) else P)
        plotna[nr - 1][y * P:y * P + w.shape[0], x * P:x * P + w.shape[1]] = w
    for f in os.listdir(OUT):
        if re.match(r"C11UIMix\d+\.png$", f):
            os.remove(os.path.join(OUT, f))
    for i, p in enumerate(plotna):
        yy = np.where((p[..., 3] > 0).any(1))[0][-1] + 1
        wys = next(v for v in (256, 512, 1024) if v >= yy)
        Image.fromarray(p[:wys]).save(os.path.join(OUT, "C11UIMix%d.png" % (i + 1)), optimize=True)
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
    for b, n in (("czas", "Czas"), ("dzwiek", "Dzwiek"), ("klebek", "Klebek"), ("smok", "Smok"), ("zycia", "Zycia"), ("lod", "Lod"), ("grom", "Grom"), ("pryzmat", "Pryzmat"), ("feniks", "Feniks"), ("lew", "Lew"), *((n.lower(), n) for n in ("Kraken", "Wir", "Cien", "Pixel", "Pociag", "Mech", "Ksiezyc", "Rydwan", "Otchlan", "Lotos", "Geneza"))):
        lin.append('\tbaner_%s = "%s", -- baner skilla w notatniku' % (b, adres("C11BanerMix" + n)))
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
    strona([n for n in nazwy[od:] if n in IKONY or n.split("_")[0] in IKONY or n[:3] in ("kop", "str", "big", "hug", "col") or n in KORONY], "ikony.jpg", 5)
    strona([n for n in nazwy[od:] if n in ZWIERZ or n[:-2] in ZWIERZ or n in KROL + TAJNE or n[:3] == "but" or n[:6] == "bramka" and n[6:7].isdigit()], "rzeczy.jpg", 5)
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
