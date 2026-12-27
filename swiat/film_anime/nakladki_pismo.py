# -*- coding: utf-8 -*-
"""Pismo filmu anime: litery z nierówną, odręczną krawędzią, obwódki, zapis pionowy, onomatopeje i wklejanie na klatkę. Używa tego nakladki.py; próbnik: PYTHONUTF8=1 python -B swiat/film_anime/nakladki_pismo.py <wynik.png>
Duszek to gotowy kawałek obrazu: tablica uint8 wys × szer × 4 (RGB już pomnożone przez krycie) i punkt, za który się go trzyma (środek). Losowość tylko z ziarna, duszki trzyma pamięć podręczna."""
import functools, os
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
CZC = os.path.join(KOR, "robocze", "film_anime", "czcionki")  # Google Fonts, SIL OFL 1.1; licencje leżą obok plików
FONTY = dict(anton="anton/Anton-Regular.ttf", barlow="barlowcondensed/BarlowCondensed-BlackItalic.ttf", kanit="kanit/Kanit-BlackItalic.ttf", bangers="bangers/Bangers-Regular.ttf",
             reggae="reggaeone/ReggaeOne-Regular.ttf", dela="delagothicone/DelaGothicOne-Regular.ttf", potta="pottaone/PottaOne-Regular.ttf", boku="yujiboku/YujiBoku-Regular.ttf", syuku="yujisyuku/YujiSyuku-Regular.ttf",
             mincho="shipporiminchob1/ShipporiMinchoB1-ExtraBold.ttf", pop="mochiypopone/MochiyPopOne-Regular.ttf", hachi="hachimarupop/HachiMaruPop-Regular.ttf", wisnia="cherrybombone/CherryBombOne-Regular.ttf",
             daruma="darumadropone/DarumadropOne-Regular.ttf", reka="slacksideone/SlacksideOne-Regular.ttf", mazak="yuseimagic/YuseiMagic-Regular.ttf")
W, H = 1080, 1920
TUSZ, BIEL, PAPIER, CZERW, CCZERW = (22, 17, 52), (255, 255, 255), (245, 239, 226), (232, 40, 56), (160, 16, 44)  # granatowy tusz, biel, papier, czerwień szalika i jej cień
FIOLET, JFIOLET, NIEB, JNIEB, ZLOTO, CIEN = (142, 66, 255), (216, 184, 255), (44, 118, 255), (150, 206, 255), (255, 206, 66), (206, 214, 248)  # galaktyka, włóczka, złoto liczb, cień na białych literach
pam = functools.lru_cache(maxsize=None)


@pam
def czcionka(n, em):
    return ImageFont.truetype(os.path.join(CZC, FONTY[n]), em)


@pam
def _duza(n):  # wysokość wielkiej litery jako część em
    b = czcionka(n, 1000).getbbox("H", anchor="ls")
    return -b[1] / 1000


@pam
def szum(h, w, okres, z):  # gładki szum −1…1 (mniej więcej), plamy wielkości „okres”
    r = np.random.default_rng(z); o = max(1.0, okres)
    a = r.standard_normal((int(h / o) + 5, int(w / o) + 5)).astype(np.float32) * 0.6
    b = cv2.resize(a, (int(a.shape[1] * o), int(a.shape[0] * o)), interpolation=cv2.INTER_CUBIC); i = int(o * 1.5)
    return b[i:i + h, i:i + w]


def postrzep(m, duze, okres, male, z):  # krawędź jak wycięta ręką: łagodne falowanie („duze” pikseli) i drobna szorstkość („male”)
    h, w = m.shape[:2]
    x, y = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
    q = max(3.0, okres * 0.22)
    x += duze * szum(h, w, okres, z) + male * szum(h, w, q, z + 1); y += duze * szum(h, w, okres, z + 2) + male * szum(h, w, q, z + 3)
    return cv2.remap(m, x, y, cv2.INTER_LINEAR)


@pam
def glif(n, z, em):  # → maska litery i jej miejsce względem początku na linii pisma
    F = czcionka(n, em); b = F.getbbox(z, anchor="ls")
    if b[2] <= b[0] or b[3] <= b[1]:
        return None, 0, 0, F.getlength(z)
    im = Image.new("L", (b[2] - b[0] + 4, b[3] - b[1] + 4)); ImageDraw.Draw(im).text((2 - b[0], 2 - b[1]), z, font=F, fill=255, anchor="ls")
    return np.asarray(im), b[0] - 2, b[1] - 2, F.getlength(z)


@pam
def _profil(n, z, strona):  # skraj litery w każdym wierszu (em = 200)
    m, x, y, _ = glif(n, z, 200); g = np.full(240, np.nan)
    if m is None:
        return g
    for v in range(m.shape[0]):
        k = np.flatnonzero(m[v] > 100)
        if len(k) and 0 <= v + y + 200 < 240:
            g[v + y + 200] = (k[-1] if strona else k[0]) + x
    return g


@pam
def krok(n, a, b, swiatlo):  # odległość początków dwóch liter (w em), przy której prześwit między nimi wygląda tak samo jak wszędzie
    if a == " " or b == " ":
        return glif(n, a, 200)[3] / 200 if a != " " else 0.27
    p, l = _profil(n, a, 1), _profil(n, b, 0); wz = slice(int(200 - _duza(n) * 200), 206)
    p, l = p[wz], l[wz]; c = 200 * (0.17 + swiatlo)
    lo, hi = 0.0, 400.0
    for _ in range(24):
        d = (lo + hi) / 2; q = np.clip(np.nan_to_num(l + d - p, nan=c), None, c)
        if q.mean() < 200 * (swiatlo + 0.055) or q.min() < 200 * swiatlo * 0.8: lo = d
        else: hi = d
    return hi / 200


def uloz(tekst, n, em, swiatlo=0.035):  # → [(litera, x)], szerokość; linia pisma na y = 0
    w, x = [], 0.0
    for i, z in enumerate(tekst):
        w.append((z, x)); x += (krok(n, z, tekst[i + 1], swiatlo) if i + 1 < len(tekst) else 0) * em
    m, a, _, _ = glif(n, tekst[-1], em)
    p, b, _, _ = glif(n, tekst[0], em); b = b if p is not None else 0
    return [(z, q - b) for z, q in w], x - b + (a + m.shape[1] if m is not None else 0)


def przeksztalc(m, sx=1.0, sy=1.0, kat=0.0, pochyl=0.0, tlo=0):  # skala, obrót (stopnie, dodatni w lewo) i pochylenie wokół środka, z zapasem na nowe brzegi
    h, w = m.shape[:2]; a = np.radians(kat); c, s = np.cos(a), np.sin(a)
    M = np.array([[c, s], [-s, c]]) @ np.array([[1, -pochyl], [0, 1]]) @ np.diag([sx, sy])
    r = np.abs(M) @ np.array([w, h]) + 4; nw, nh = int(np.ceil(r[0])), int(np.ceil(r[1]))
    A = np.zeros((2, 3)); A[:, :2] = M; A[:, 2] = np.array([nw / 2, nh / 2]) - M @ np.array([w / 2, h / 2])
    return cv2.warpAffine(m, A, (nw, nh), flags=cv2.INTER_AREA if min(sx, sy) < 0.6 else cv2.INTER_LINEAR, borderValue=tlo)


def perspektywa(m, rogi):  # rogi: lewy górny, prawy górny, prawy dolny, lewy dolny jako ułamki szerokości i wysokości
    h, w = m.shape[:2]; q = np.float32([[x * w, y * h] for x, y in rogi]); q -= q.min(0); r = np.ceil(q.max(0)).astype(int) + 2
    return cv2.warpPerspective(m, cv2.getPerspectiveTransform(np.float32([[0, 0], [w, 0], [w, h], [0, h]]), q + 1), (int(r[0]), int(r[1])), flags=cv2.INTER_LINEAR)


def _dodaj(A, m, x, y):  # dokłada maskę (większa wartość wygrywa); x, y: lewy górny róg
    x, y = int(round(x)), int(round(y)); a, b = max(0, x), max(0, y); c, d = min(A.shape[1], x + m.shape[1]), min(A.shape[0], y + m.shape[0])
    if a < c and b < d:
        np.maximum(A[b:d, a:c], m[b - y:d - y, a - x:c - x], out=A[b:d, a:c])


MALE = set("ぁぃぅぇぉっゃゅょァィゥェォッャュョ")


def litery_pion(tekst, n, em, odstep=1.0):  # zapis pionowy → maska, środek w poziomie; ー i … obrócone, przecinki i małe kana w prawym górnym rogu pola
    A = np.zeros((int(em * (odstep * len(tekst) + 1.2)), int(em * 2)), np.uint8); y = em * 0.1
    for z in tekst:
        m, x0, y0, adv = glif(n, z, em)
        if m is None:
            y += em * 0.5; continue
        if z in "ー…―〜":
            m = np.rot90(m, -1); m = m[:, ::-1] if z == "ー" else m
            _dodaj(A, m, em - m.shape[1] / 2, y + em / 2 - m.shape[0] / 2)
        elif z in "、。":
            _dodaj(A, m, em * 1.5 - m.shape[1] * 1.15, y + em * 0.06); y -= em * 0.35
        else:
            dx, dy = (0.11, -0.09) if z in MALE else (0, 0)
            waskie = ord(z) < 0x2000 or z in "！？!?"
            _dodaj(A, m, em - m.shape[1] / 2 if waskie else em * (0.5 + dx) + x0, y + (em / 2 - m.shape[0] / 2 if waskie else em * (0.88 + dy) + y0))
        y += em * odstep
    return A[:int(y + em * 0.2)]


# ------------------------------------------------------------------ warstwy i duszki
def obwodka(m, r, z=0, nier=0.0):  # maska powiększona o r pikseli; nier: o ile grubość się zmienia (część r)
    d = cv2.distanceTransform((m < 128).astype(np.uint8), cv2.DIST_L2, 5)
    R = r if not nier else r * (1 + nier * szum(*m.shape, max(6.0, r * 2.2), z + 17))
    return (np.clip(R + 0.5 - d, 0, 1) * 255).astype(np.uint8)


def wyciagnij(m, dx, dy):  # bryła litery: ślad maski przesuwanej o (dx, dy)
    k = int(max(abs(dx), abs(dy), 1)); w = m.copy(); a, i = m, 1
    while i <= k:  # podwajanie: po log2(k) krokach cały ślad
        q = min(i, k - i + 1); M = np.float32([[1, 0, dx * q / k], [0, 1, dy * q / k]])
        w = np.maximum(w, cv2.warpAffine(w, M, (m.shape[1], m.shape[0]))); i += q
    return w


def dosrodka(m, cx, cy, ile, n=7):  # bryła litery ciągnąca się do punktu (cx, cy): głębia jak na okładce mangi; 2^n gęstych kroków
    w = m.copy(); q = (1 - ile) ** (1 / 2 ** n)
    for i in range(n):
        s = q ** (2 ** i); np.maximum(w, cv2.warpAffine(w, np.float32([[s, 0, cx * (1 - s)], [0, s, cy * (1 - s)]]), (m.shape[1], m.shape[0])), out=w)
    return w


def zloz(warstwy, S=1):  # [(maska uint8, barwa albo obraz RGB)] od spodu → duszek; S: ile razy zmniejszyć
    h, w = warstwy[0][0].shape; c = np.zeros((h, w, 3), np.float32); a = np.zeros((h, w), np.float32)
    for m, b in warstwy:
        k = m.astype(np.float32) / 255; q = k[..., None]
        c = c * (1 - q) + np.asarray(b, np.float32) * q; a = a * (1 - k) + k
    d = np.dstack([c, a * 255])
    if S != 1:
        d = cv2.resize(d, (max(1, round(w / S)), max(1, round(h / S))), interpolation=cv2.INTER_AREA)
    return np.clip(d + 0.5, 0, 255).astype(np.uint8)


def przytnij(m, zapas=0):  # → maska bez pustych brzegów, przesunięcie
    y, x = np.flatnonzero(m.any(1)), np.flatnonzero(m.any(0)); a, b = max(0, y[0] - zapas), max(0, x[0] - zapas)
    return m[a:y[-1] + 1 + zapas, b:x[-1] + 1 + zapas], b, a


def zapas(m, k):
    return cv2.copyMakeBorder(m, k, k, k, k, cv2.BORDER_CONSTANT, value=0)


def z_rgba(im):  # obraz PIL RGBA → duszek
    a = np.array(im.convert("RGBA")); a[..., :3] = (a[..., :3].astype(np.uint16) * a[..., 3:] + 127) // 255
    return a


# ------------------------------------------------------------------ słowa napisów
STYLE = {  # lico góra, lico dół, obwódki od wewnątrz (grubość jako część wysokości litery, barwa), nierówność krawędzi, przechył liter, spód (o ile niżej)
    "bialy": dict(g=BIEL, d=CIEN, ob=[(0.105, TUSZ)], nier=0.55, skok=0.006, kat=0.5, spod=0.055),
    "czerw": dict(g=(255, 62, 70), d=(214, 22, 52), ob=[(0.040, BIEL), (0.135, TUSZ)], nier=0.55, skok=0.006, kat=0.5, spod=0.055),
    "potwor": dict(g=BIEL, d=(255, 214, 206), ob=[(0.10, TUSZ)], nier=2.0, skok=0.05, kat=4.0, spod=0.07, gruba=0.030),
    "maly": dict(g=BIEL, d=CIEN, ob=[(0.15, TUSZ)], nier=1.2, skok=0.04, kat=3.0, spod=0.05),
    "suchy": dict(g=(255, 244, 206), d=ZLOTO, ob=[(0.11, TUSZ)], nier=0.5, skok=0.0, kat=0.0, spod=0.05),
}


@pam
def slowo(tekst, n, wys, styl="bialy", ziarno=0, pochyl=0.0, swiatlo=0.035):
    """Słowo w wysokości litery „wys” → (duszek obwódki, duszek lica, dx, dy, szerokość); dx, dy: lewy górny róg duszka względem lewego końca linii pisma"""
    s = STYLE[styl]; S = 2; w = wys * S; em = round(w / _duza(n)); r = np.random.default_rng(ziarno * 7 + len(tekst))
    lit, sz = uloz(tekst, n, em, swiatlo); p = int(w * 0.42) + 8
    A = np.zeros((int(w * 1.35) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(w * 1.06)
    for z, x in lit:
        m, a, b, _ = glif(n, z, em)
        if m is None:
            continue
        if s["kat"]:
            q = przeksztalc(m, 1, 1 + s["skok"] * r.normal(), s["kat"] * r.normal()); a -= (q.shape[1] - m.shape[1]) / 2; b -= (q.shape[0] - m.shape[0]) / 2; m = q
        _dodaj(A, m, p + x + a, lin + b + w * s["skok"] * r.normal())
    if s.get("gruba"):
        A = obwodka(A, w * s["gruba"])
    if pochyl:
        A = cv2.warpAffine(A, np.float32([[1, -pochyl, pochyl * lin], [0, 1, 0]]), (A.shape[1], A.shape[0]))
    A = postrzep(A, s["nier"] * w * 0.010, w * 0.42, s["nier"] * w * 0.0065, ziarno)
    ob, dol = [], None
    for k, (g, b) in enumerate(s["ob"]):
        o = obwodka(A, w * g, ziarno + k, 0.10 * s["nier"]); dol = o; ob.append((o, b))
    if s["spod"]:
        ob.insert(0, (wyciagnij(dol, 0, w * s["spod"] * 1.0), s["ob"][-1][1]))
    ob = [(o, b) for o, b in ob[:1] + ob[1:][::-1]]
    y = np.arange(A.shape[0], dtype=np.float32)[:, None] + 0.05 * w * szum(*A.shape, w * 0.7, ziarno + 5)
    lico = np.where((y > lin - w * 0.27)[..., None], np.float32(s["d"]), np.float32(s["g"]))
    return zloz(ob, S), zloz([(A, lico)], S), -p / S, -lin / S, sz / S


def szer_slowa(tekst, n, wys, swiatlo=0.035):
    return uloz(tekst, n, 400, swiatlo)[1] / 400 * wys / _duza(n)


# ------------------------------------------------------------------ pędzel na literach i onomatopeje
def pedzlem(m, em, sucho=0.5, ziarno=0, gruba=0.0):
    """Maska litery malowana pędzlem: smugi włosia biegną wzdłuż każdej kreski (kierunek z samego kształtu), suche prześwity, postrzępione brzegi. em: wielkość litery w pikselach maski"""
    if gruba:
        m = obwodka(m, em * gruba)
    h, w = m.shape; B = cv2.GaussianBlur(m, (0, 0), em * 0.012).astype(np.float32) / 255; gx, gy = cv2.Sobel(B, cv2.CV_32F, 1, 0, ksize=3), cv2.Sobel(B, cv2.CV_32F, 0, 1, ksize=3)
    s = em * 0.026; a, b, c = (cv2.GaussianBlur(q, (0, 0), s) for q in (gx * gx, gx * gy, gy * gy)); t = 0.5 * np.arctan2(2 * b, a - c) + np.pi / 2  # wzdłuż kreski
    dx, dy = np.cos(t), np.sin(t); z = np.where(dx + 0.8 * dy < 0, -1, 1).astype(np.float32); dx, dy = (dx * z).astype(np.float32), (dy * z).astype(np.float32)
    r = np.random.default_rng(ziarno).standard_normal((h, w)).astype(np.float32); zi = sum(k * (q / q.std()) for k, q in ((1.0, cv2.GaussianBlur(r, (0, 0), max(0.7, em * 0.0018))), (0.8, cv2.GaussianBlur(r, (0, 0), em * 0.0048)))); sm = zi.copy()
    x0, y0 = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32)); k = max(1.0, em * 0.0036)
    for kier in (1, -1):  # uśrednianie szumu wzdłuż kreski
        x, y = x0.copy(), y0.copy()
        for _ in range(44):
            u, v = cv2.remap(dx, x, y, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE), cv2.remap(dy, x, y, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE); n = np.sqrt(u * u + v * v) + 1e-3; x += kier * k * u / n; y += kier * k * v / n
            sm += cv2.remap(zi, x, y, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    wn = cv2.distanceTransform((m > 127).astype(np.uint8), cv2.DIST_L2, 5); q = sm[wn > 0]; sm = (sm - q.mean()) / (q.std() + 1e-6)
    gdzie = 0.8 * szum(h, w, em * 0.30, ziarno + 7) + 0.4 * szum(h, w, em * 0.11, ziarno + 8)  # w jednych miejscach pędzel suchszy niż w innych
    prog = 3.0 - 3.6 * sucho * np.clip(0.50 + 0.85 * gdzie, 0, 1.35)
    kry = np.clip((prog - sm) * 2.4, 0, 1) * np.clip(wn - em * 0.0052 * np.clip(sm + 0.6, 0, 3) * (0.5 + sucho), 0, 1)
    return (kry * 255).astype(np.uint8)


@pam
def znak_pedzlem(tekst, em, sucho=0.5, ziarno=0, font="boku", gruba=0.012, S=1.5):  # jeden wielki znak → maska w docelowej wielkości
    m, _, _, _ = glif(font, tekst, int(em * S)); m = zapas(m, int(em * S * 0.06)); m = pedzlem(m, em * S, sucho, ziarno, gruba)
    return cv2.resize(m, (round(m.shape[1] / S), round(m.shape[0] / S)), interpolation=cv2.INTER_AREA)


@pam
def _kropy(h, w, okres, kat=27):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); a = np.radians(kat); u, v = (x * np.cos(a) + y * np.sin(a)) * np.pi / okres, (y * np.cos(a) - x * np.sin(a)) * np.pi / okres
    return 1 - (np.cos(2 * u) + np.cos(2 * v)) * 0.25 - 0.5


DZWIEKI = {  # lico (góra, dół), obwódka litery i jej grubość (część em), obwódki całości od wewnątrz [(grubość, barwa)], bryła (dx, dy w em albo „srodek”), nierówność, raster na dole litery
    "huk": dict(g=BIEL, d=(255, 214, 214), kr=TUSZ, r=0.030, zew=[(0.052, TUSZ), (0.074, CZERW)], bryla=(0.03, 0.09), nier=1.5, raster=True),
    "groza": dict(g=(104, 66, 196), d=(34, 24, 78), kr=(214, 190, 255), r=0.026, zew=[(0.046, TUSZ)], bryla=(0.0, 0.04), nier=2.2, raster=True),
    "jasny": dict(g=BIEL, d=(196, 214, 255), kr=TUSZ, r=0.032, zew=[(0.050, TUSZ)], bryla=(0.02, 0.06), nier=1.4, raster=True),
    "czerw": dict(g=(255, 84, 84), d=(214, 20, 54), kr=BIEL, r=0.020, zew=[(0.060, TUSZ)], bryla=(0.02, 0.06), nier=1.4, raster=True),
    "fiolet": dict(g=BIEL, d=JFIOLET, kr=TUSZ, r=0.028, zew=[(0.048, TUSZ), (0.078, FIOLET)], bryla=(0.02, 0.07), nier=1.6, raster=True),
    "zloty": dict(g=(255, 250, 206), d=ZLOTO, kr=TUSZ, r=0.030, zew=[(0.054, TUSZ)], bryla=(0.02, 0.07), nier=1.2, raster=True),
    "maly": dict(g=BIEL, d=BIEL, kr=TUSZ, r=0.075, zew=[], bryla=(0.0, 0.05), nier=1.0, raster=False),
    "cichy": dict(g=BIEL, d=BIEL, kr=TUSZ, r=0.045, zew=[], bryla=None, nier=0.8, raster=False),
    "slodki": dict(g=(255, 120, 178), d=(255, 92, 158), kr=BIEL, r=0.075, zew=[(0.115, (186, 60, 130))], bryla=None, nier=0.6, raster=False),
}


@pam
def dzwiek(tekst, font, em, uklad, styl="jasny", ziarno=0, persp=None, gruba=0.0, pion=False, srodek=None):
    """Onomatopeja jako rysunek. uklad: dla każdego znaku (x, y, skala, obrót) w częściach em, środek znaku; persp: cztery rogi (ułamki) całego napisu; srodek: (x, y) w częściach em, dokąd biegnie bryła liter
    → duszek, środek samego napisu w nim (x, y)"""
    s = DZWIEKI[styl]; S = 2 if em <= 260 else 1.5 if em <= 420 else 1; E = em * S; r = np.random.default_rng(ziarno * 13 + 5); zn = []
    for z, u in zip(tekst, uklad):
        m, _, _, _ = glif(font, z, max(12, int(E * u[2]))); obr = z in "ー…―〜" and pion
        if obr:
            m = np.rot90(m, -1)[:, ::-1] if z == "ー" else np.rot90(m, -1)
        m = przeksztalc(zapas(np.ascontiguousarray(m), 6), kat=u[3] + r.normal() * 1.2)
        zn.append((m, u[0] * E - m.shape[1] / 2, u[1] * E - m.shape[0] / 2))
    x0, y0 = min(q[1] for q in zn), min(q[2] for q in zn); p = E * 0.13 + 6; sr = np.float32([[[(x0 + max(q[1] + q[0].shape[1] for q in zn)) / 2, (y0 + max(q[2] + q[0].shape[0] for q in zn)) / 2]]])
    if srodek:
        x0, y0 = min(x0, srodek[0] * E), min(y0, srodek[1] * E)
    x1, y1 = max(q[1] + q[0].shape[1] for q in zn), max(q[2] + q[0].shape[0] for q in zn)
    if srodek:
        x1, y1 = max(x1, srodek[0] * E), max(y1, srodek[1] * E)
    w, h = int(x1 - x0 + 2 * p), int(y1 - y0 + 2 * p); lit = []; sr += np.float32([p - x0, p - y0])
    for i, (m, x, y) in enumerate(zn):
        A = np.zeros((h, w), np.uint8); _dodaj(A, m, x - x0 + p, y - y0 + p); lit.append(A)
    if persp:
        q = np.float32([[0, 0], [w, 0], [w, h], [0, h]]); t = np.float32([[a * w, b * h] for a, b in persp]); o = t.min(0); t = t - o; ow = np.ceil(t.max(0)).astype(int) + 1; M = cv2.getPerspectiveTransform(q, t)
        lit = [cv2.warpPerspective(A, M, (int(ow[0]), int(ow[1]))) for A in lit]; h, w = lit[0].shape; sr = cv2.perspectiveTransform(sr, M)
        if srodek: srodek = tuple(np.array(cv2.perspectiveTransform(np.float32([[[srodek[0] * E - x0 + p, srodek[1] * E - y0 + p]]]), M)[0, 0]))
    elif srodek:
        srodek = (srodek[0] * E - x0 + p, srodek[1] * E - y0 + p)
    lit = [postrzep(obwodka(A, E * gruba) if gruba else A, s["nier"] * E * 0.007, E * 0.30, s["nier"] * E * 0.0042, ziarno + 3 * i) for i, A in enumerate(lit)]
    U = np.maximum.reduce(lit); war = []; zew = [(obwodka(U, E * g, ziarno + 40 + i, 0.16), b) for i, (g, b) in enumerate(s["zew"])]
    if srodek:
        war.append((dosrodka((zew or [(obwodka(U, E * s["r"]), 0)])[0][0], *srodek, 0.62), s["zew"][0][1] if s["zew"] else s["kr"]))
    elif s["bryla"]:
        for m, b in zew[::-1]: war.append((wyciagnij(m, s["bryla"][0] * E, s["bryla"][1] * E), b))
    war += zew[::-1]
    for i, A in enumerate(lit):
        o = obwodka(A, E * s["r"], ziarno + 60 + i, 0.22)
        if not s["zew"] and s["bryla"]: war.append((wyciagnij(o, 0, s["bryla"][1] * E), s["kr"]))
        war.append((o, s["kr"]))
        if s["raster"]:
            y = np.flatnonzero(A.any(1)); a, b = (y[0], y[-1]) if len(y) else (0, 1); t = np.clip((np.arange(h, dtype=np.float32) - a - 0.34 * (b - a)) / (0.60 * (b - a) + 1), 0, 1)[:, None]
            k = np.clip((t * 1.12 - _kropy(h, w, max(9.0, E * 0.034))) * 7 + 0.5, 0, 1)[..., None]; lico = np.float32(s["g"]) * (1 - k) + np.float32(s["d"]) * k
        else:
            lico = s["g"]
        war.append((A, lico))
    return zloz(war, S), float(sr[0, 0, 0]) / S, float(sr[0, 0, 1]) / S


def rzad(n, od=1.0, do=1.0, kat=0.0, kr=0.92, fala=0.0, luk=0.0, obr=0.0, z=0, wiersz=None):  # układ znaków w rzędzie: skala od → do, kierunek w stopniach, odstęp, chwiejność góra–dół, łuk, obrót znaków
    r = np.random.default_rng(z + 99); w, x = [], 0.0; a = np.radians(kat)
    for i in range(n):
        t = i / max(1, n - 1); s = od + (do - od) * t; x += kr * s / 2 if i else 0; d = luk * (4 * (t - 0.5) ** 2 - 1) + fala * (1 if i % 2 else -1) * 0.5 + 0.02 * r.normal()
        w.append((round(np.cos(a) * x + np.sin(a) * d, 4), round(-np.sin(a) * x + np.cos(a) * d, 4), round(s, 4), round(obr + 2.2 * r.normal(), 3))); x += kr * s / 2
    return tuple(w)


# ------------------------------------------------------------------ wklejanie
def wklej(ob, d, x, y, sx=1.0, sy=None, kat=0.0, kryje=1.0, za=None, trzymaj=(0.5, 0.5), pochyl=0.0):
    """Duszek na klatkę: punkt „trzymaj” duszka ląduje w (x, y). za: maska uint8 całej klatki, za którą duszek się chowa"""
    sy = sx if sy is None else sy
    if sx <= 0.004 or sy <= 0.004 or kryje <= 0.004:
        return
    h, w = d.shape[:2]; tx, ty = trzymaj[0] * w, trzymaj[1] * h
    if abs(sx - 1) < 1e-4 and abs(sy - 1) < 1e-4 and not kat and not pochyl:
        X, Y = round(x - tx), round(y - ty); a, b, c, e = max(0, X), max(0, Y), min(ob.shape[1], X + w), min(ob.shape[0], Y + h)
        if a >= c or b >= e:
            return
        q = d[b - Y:e - Y, a - X:c - X]
    else:
        k = np.radians(kat); C, S = np.cos(k), np.sin(k)
        M = np.array([[C, S], [-S, C]]) @ np.array([[1, -pochyl], [0, 1]]) @ np.diag([sx, sy]); t = np.array([x, y]) - M @ np.array([tx, ty])
        r = (M @ np.array([[0, w, w, 0], [0, 0, h, h]])).T + t
        a, b = np.maximum(np.floor(r.min(0)).astype(int) - 1, 0); c, e = np.minimum(np.ceil(r.max(0)).astype(int) + 1, (ob.shape[1], ob.shape[0]))
        if a >= c or b >= e:
            return
        q = d
        while sx < 0.5 and sy < 0.5 and min(q.shape[:2]) > 8:  # mocne zmniejszenie: najpierw połówki, żeby nie migotało
            n = cv2.resize(q, ((q.shape[1] + 1) // 2, (q.shape[0] + 1) // 2), interpolation=cv2.INTER_AREA); f = np.diag([q.shape[1] / n.shape[1], q.shape[0] / n.shape[0]]); M = M @ f; q = n; sx *= 2; sy *= 2
        q = cv2.warpAffine(q, np.float64([[M[0, 0], M[0, 1], t[0] - a], [M[1, 0], M[1, 1], t[1] - b]]), (int(c - a), int(e - b)), flags=cv2.INTER_LINEAR)
    nalej(ob, q, a, b, kryje, za)


def nalej(ob, q, a, b, kryje=1.0, za=None):  # duszek bez przekształceń; (a, b): lewy górny róg, cały w kadrze
    h, w = q.shape[:2]; r = ob[b:b + h, a:a + w]
    if za is not None:
        k = cv2.bitwise_not(za[b:b + h, a:a + w]); q = cv2.multiply(q, cv2.merge([k, k, k, k]), scale=kryje / 255)
    elif kryje < 0.999:
        q = cv2.convertScaleAbs(q, alpha=kryje)
    i = cv2.bitwise_not(q[..., 3])
    cv2.add(cv2.multiply(r, cv2.merge([i, i, i]), scale=1 / 255), q[..., :3], dst=r)


def barwa(ob, m, b, kryje=1.0, za=None):  # cały kadr: barwa b tam, gdzie maska m
    if za is not None:
        m = cv2.multiply(m, cv2.bitwise_not(za), scale=1 / 255)
    if kryje < 0.999:
        m = cv2.convertScaleAbs(m, alpha=kryje)
    y = np.flatnonzero(m.any(1))
    if not len(y):
        return
    s = slice(y[0], y[-1] + 1); m = m[s]; i = cv2.bitwise_not(m); r = ob[s]
    cv2.add(cv2.multiply(r, cv2.merge([i, i, i]), scale=1 / 255), cv2.merge([cv2.convertScaleAbs(m, alpha=float(k) / 255) for k in b]), dst=r)


if __name__ == "__main__":
    import sys
    A = np.full((1700, 1500, 3), (70, 96, 170), np.uint8); y = 190
    for i, (t, n, w, s, p) in enumerate((("EVERYONE THOUGHT", "anton", 120, "bialy", 0), ("HE WAS LOST.", "anton", 150, "bialy", 0), ("GORILLA", "anton", 150, "czerw", 0.08), ("I'LL TAKE IT", "barlow", 130, "bialy", 0), ("POWER… 2?!", "reggae", 130, "potwor", 0), ("…WHERE'S DAD?", "daruma", 90, "maly", 0), ("USE IT.", "anton", 110, "suchy", 0))):
        o, l, dx, dy, sz = slowo(t, n, w, s, i, p)
        for d in (o, l): wklej(A, d, 60 + dx, y + dy, trzymaj=(0, 0))
        y += w + 70
    Image.fromarray(A).save(sys.argv[1])
