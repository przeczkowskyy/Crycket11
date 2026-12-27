# -*- coding: utf-8 -*-
"""Odcinek 4, tablica wyników z klapkami: plansza tytułu (scena „tytul4”), przejście z niej na boisko i mały wynik w rogu po golu, gdy w kadrze nie widać tablicy z klocków.
tytul4: na tablicy wisi jeszcze tytuł poprzedniego odcinka, klapki przeskakują od lewej, a ostatnia litera zacina się w połowie obrotu, o jedno przeskoczenie za wcześnie (ona też jest „one step short”). Klik na końcu: klatka PUSC.
Klapka to dwie połówki: górna opada i odsłania następny znak. ruch(a, b, t, …) rysuje ją w dowolnej chwili obrotu, tablica nie zna innych ruchów."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import BIEL, H, PAPIER, TUSZ, W, pam, wklej
from nakladki_os import drganie, od_do, zwalnia
CZER, PLYTA = (255, 66, 70), (44, 38, 96)  # czerwień naszych cyfr, farba tablicy
S4 = SC.SCENY["tytul4"]; E0 = SC.ZD["TYTUL"]; PUSC = S4["do"] - 13  # klatka, w której spada ostatnia klapka


# ------------------------------------------------------------------ klapka
@pam
def _prost(w, h, r):  # maska prostokąta z zaokrąglonymi rogami
    m = np.zeros((h, w), np.uint8); cv2.rectangle(m, (r, 0), (w - 1 - r, h - 1), 255, -1); cv2.rectangle(m, (0, r), (w - 1, h - 1 - r), 255, -1)
    for x in (r, w - 1 - r):
        for y in (r, h - 1 - r): cv2.circle(m, (x, y), r, 255, -1, cv2.LINE_AA)
    return m


@pam
def _klapka(znak, w, h, barwa=PAPIER, z=0):  # cała klapka ze znakiem → duszek (w + 12) × (h + 12); h parzyste, zawias w połowie
    S, k = 2, 6; w2, h2, q = w * S, h * S, k * S; m = np.zeros((h2 + 2 * q, w2 + 2 * q), np.uint8); m[q:-q, q:-q] = _prost(w2, h2, max(6, int(h2 * 0.045))); ob = P.obwodka(P.postrzep(m, 1.4, 90, 0.8, z + 2), 4.2 * S, z, 0.10)
    y = (np.arange(m.shape[0], dtype=np.float32)[:, None, None] - q) / h2; g, d = np.float32((92, 84, 158)) * (1 - y) + np.float32((56, 49, 112)) * y, np.float32((60, 53, 118)) * (1 - y) + np.float32((34, 29, 76)) * y; lico = np.where(y < 0.5, g, d) + (3.5 * P.szum(*m.shape, 60, z + 4) + 2.5 * P.szum(*m.shape, 5, z + 5))[..., None]
    if znak.strip():
        em = round(0.70 * h2 / P._duza("anton")); a, _, b, _ = P.glif("anton", znak, em); L = np.zeros_like(m); P._dodaj(L, a, (m.shape[1] - a.shape[1]) / 2, q + h2 * 0.85 + b); L = P.postrzep(L, h2 * 0.004, h2 * 0.3, h2 * 0.003, z + 7)
        c = np.float32(barwa) * np.where(y < 0.5, 1.0, 0.90) - 6 * np.clip(P.szum(*m.shape, 70, z + 8), 0, 1)[..., None]; L = L.astype(np.float32)[..., None] / 255; lico = lico * (1 - L) + c * L
    c = q + h2 // 2; lico[c - S:c + S] = TUSZ; lico[c + S:c + 8 * S] *= np.linspace(0.66, 1, 7 * S, dtype=np.float32)[:, None, None]  # szpara i cień pod nią
    lico[q:q + 2 * S] = lico[q:q + 2 * S] * 0.6 + np.float32((190, 184, 236)) * 0.4  # jasny górny brzeg
    d = P.zloz([(ob, TUSZ), (m, lico.clip(0, 255))], 1)
    for x in (q, q + w2 - 5 * S): cv2.rectangle(d, (x, c - 8 * S), (x + 5 * S, c + 8 * S), (*TUSZ, 255), -1); cv2.rectangle(d, (x + S, c - 5 * S), (x + 4 * S, c + 5 * S), (150, 142, 206, 255), -1)  # zawiasy
    return cv2.resize(d, None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA)


@pam
def _w_ruchu(a, b, t, w, h, barwa, z):  # t: 0 stary znak, 1 nowy; po drodze górna połówka opada i odsłania następny
    A, B = _klapka(a, w, h, barwa, z), _klapka(b, w, h, barwa, z); c = A.shape[0] // 2; d = np.vstack([B[:c], A[c:]]).copy(); k = math.cos(math.pi * t)
    cien = lambda q, ile: np.dstack([(q[..., :3] * ile).astype(np.uint8), q[..., 3]])
    if k >= 0: d[:c] = cien(d[:c], 0.55 + 0.45 * t); q = A[:c]; y = c - max(1, round(c * k)); ile = 0.62 + 0.38 * k
    else: d[c:] = cien(d[c:], 0.60 + 0.40 * -k); q = B[c:]; y = c; ile = 0.66 + 0.34 * -k
    n = max(1, round(c * abs(k))); q = cien(cv2.resize(q, (q.shape[1], n), interpolation=cv2.INTER_AREA), ile); e = slice(0, min(3, n)) if k >= 0 else slice(max(0, n - 3), n); q[e, 8:-8] = (212, 206, 246, 255)  # jasna krawędź opadającej połówki
    r = d[y:y + n]; r[:] = (r * (1 - q[..., 3:].astype(np.float32) / 255) + q).clip(0, 255).astype(np.uint8); return d


def ruch(ob, a, b, t, x, y, w, h, barwa=PAPIER, z=0):  # klapka z lewym górnym rogiem (x, y) wprost na obrazie
    P.nalej(ob, _klapka(b, w, h, barwa, z) if t >= 1 else _klapka(a, w, h, barwa, z) if t <= 0 else _w_ruchu(a, b, round(t, 3), w, h, barwa, z), x - 6, y - 6)


def chwila(znaki, od, e, dl=3):  # gdzie jest klapka: znaki po kolei, od której klatki rusza, ile klatek trwa jedno przeskoczenie → (stary, nowy, postęp)
    if e < od or len(znaki) < 2: return znaki[0], znaki[0], 1.0
    i = int((e - od) // dl); return (znaki[-1], znaki[-1], 1.0) if i >= len(znaki) - 1 else (znaki[i], znaki[i + 1], (e - od - i * dl + 1) / dl)


# ------------------------------------------------------------------ koszulka
KROJ = ((.335, .05), (.40, .115), (.50, .14), (.60, .115), (.665, .05), (.81, .11), (.995, .37), (.835, .485), (.765, .40), (.77, .97), (.23, .97), (.235, .40), (.165, .485), (.005, .37), (.19, .11))


@pam
def koszulka(nr, h, lico, cien, barwa, brzeg=None, kryje=1.0):  # koszulka z numerem → duszek; brzeg: barwa ściegu dookoła (koszulka, na którą jeszcze nikogo nie ma)
    S = 3; b = h * S; q = 12 * S; m = np.zeros((b + 2 * q, b + 2 * q), np.uint8); cv2.fillPoly(m, [np.int32([(q + x * b, q + y * b) for x, y in KROJ])], 255); m = np.clip(cv2.GaussianBlur(m, (0, 0), b * 0.012).astype(np.float32) * 6 - 640, 0, 255).astype(np.uint8); m = P.postrzep(m, b * 0.004, b * 0.3, b * 0.002, h); ob = P.obwodka(m, 5 * S if brzeg is None else 7 * S, h, 0.10)
    y, x = (np.mgrid[0:m.shape[0], 0:m.shape[1]].astype(np.float32) - q) / b; f = np.clip((np.abs(x - 0.5) - 0.20 + 0.03 * np.sin(9 * y)) * 14, 0, 1) * (y > 0.3) + np.clip((y - 0.90) * 12, 0, 1) + np.clip((0.028 - np.abs(np.hypot(x - 0.5, (y + 0.03) * 1.5) - 0.235)) * 60, 0, 1); f = np.clip(f, 0, 1)[..., None]; L = np.float32(lico) * (1 - f) + np.float32(cien) * f
    em = round(0.50 * b / P._duza("anton")); g, _, o, _ = P.glif("anton", nr, em); n = np.zeros_like(m); P._dodaj(n, g, (m.shape[1] - g.shape[1]) / 2, q + 0.82 * b + o); n = P.postrzep(n, b * 0.003, b * 0.1, b * 0.002, 3); w = [((ob * kryje).astype(np.uint8), TUSZ), ((m * kryje).astype(np.uint8), L), (P.obwodka(n, 3 * S), TUSZ), (n, barwa)]
    if brzeg:
        c = max(cv2.findContours(cv2.erode(m, np.ones((5, 5), np.uint8), iterations=2 * S // 2), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], key=len)[:, 0].astype(np.float32); s = np.r_[0, np.cumsum(np.hypot(*np.diff(c, axis=0).T))]; ile = round(s[-1] / (h * S * 0.125)); d = np.zeros_like(m)
        for i in range(ile): t = np.linspace(s[-1] * i / ile, s[-1] * (i + 0.60) / ile, 8); cv2.polylines(d, [np.int32(np.stack([np.interp(t, s, c[:, 0]), np.interp(t, s, c[:, 1])], 1))], False, 255, round(h * S * 0.024), cv2.LINE_AA)
        w.insert(2, (d, brzeg))
    return P.zloz(w, S)


CZERWONA, BIALA = ((240, 48, 60), (186, 22, 48), BIEL), ((250, 247, 240), (204, 206, 230), (34, 36, 104))  # lico, cień, numer


# ------------------------------------------------------------------ plansza tytułu
def _napis(A, t, wys, x, y, font="anton", barwa=PAPIER, sw=0.06, do="lewo", kryje=1.0):  # farba na blasze; (x, y): początek (albo koniec, środek) linii pisma
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(t, font, em, sw); p = int(wys * S * 0.4) + 6; m = np.zeros((int(wys * S * 1.5) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(wys * S * 1.1)
    for zn, u in lit:
        g, a, b, _ = P.glif(font, zn, em)
        if g is not None: P._dodaj(m, g, p + u + a, lin + b)
    m = P.postrzep(m, wys * S * 0.006, wys * S * 0.4, wys * S * 0.005, len(t)); wklej(A, P.zloz([(m, barwa)], S), x, y, kryje=kryje, trzymaj=((p + {"lewo": 0, "prawo": sz, "srodek": sz / 2}[do]) / m.shape[1], lin / m.shape[0]))


RZEDY = (("JUST A  ", "ONE STEP", 60, 676, 110, 176), (" TWO ", "SHORT", 60, 884, 176, 292))  # stary tytuł, nowy, lewy górny róg, odstęp klapek, wysokość
LITERY = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"


@pam
def _plyta():  # malowana blacha: ramy pól, nity, napisy stałe
    A = T.papier(PLYTA, 0.8, 11).astype(np.float32); y, x = np.mgrid[0:H, 0:W].astype(np.float32); A *= (1.22 - 0.50 * (y / H) - 0.10 * (x / W) + 0.05 * P.szum(H, W, 420, 4))[..., None]; A = A.clip(0, 255).astype(np.uint8)
    P.barwa(A, T.kropki((np.clip((y - 1150) / 900, 0, 1) * 150).astype(np.uint8), 13), TUSZ, 0.55)
    for a, b, c, d in ((36, 196, 964, 318), (36, 334, 964, 652), (36, 664, 964, 1190)):  # pola: ciemne wgłębienie z jasnym dolnym brzegiem
        m = np.zeros((H, W), np.uint8); m[b:d, a:c] = _prost(c - a, d - b, 18); m = P.postrzep(m, 1.6, 120, 0.8, b); P.barwa(A, cv2.warpAffine(m, np.float32([[1, 0, 0], [0, 1, 5]]), (W, H)), (112, 102, 176), 0.8); P.barwa(A, m, (24, 19, 56)); P.barwa(A, cv2.erode(m, np.ones((9, 9), np.uint8)), (33, 28, 74))
    for u, v in ((1010, 240), (1010, 640), (1010, 1040), (1010, 1440), (30, 1440), (520, 1440)): cv2.circle(A, (u, v + 3), 15, TUSZ, -1, cv2.LINE_AA); cv2.circle(A, (u, v), 13, (120, 110, 184), -1, cv2.LINE_AA); cv2.line(A, (u - 7, v - 5), (u + 7, v + 5), (54, 47, 108), 4, cv2.LINE_AA)
    _napis(A, "ANIMAL CUP", 92, 500, 168, sw=0.10, do="srodek", kryje=0.92); _napis(A, "EPISODE", 66, 66, 290); _napis(A, "第四話", 58, 936, 286, "mincho", sw=0.10, do="prawo")
    _napis(A, "FIRST ROUND", 60, 500, 1560, sw=0.10, do="srodek", kryje=0.55); _napis(A, "一回戦", 52, 500, 1650, "mincho", sw=0.16, do="srodek", kryje=0.55); _napis(A, "PLEASE DO NOT WAKE THE REFEREE", 30, 500, 1730, sw=0.10, do="srodek", kryje=0.45)
    for v in (430, 550): cv2.circle(A, (500, v + 4), 21, TUSZ, -1, cv2.LINE_AA); cv2.circle(A, (500, v), 18, PAPIER, -1, cv2.LINE_AA)  # dwukropek
    wklej(A, koszulka("2", 224, *CZERWONA), 160, 494); wklej(A, koszulka("9", 224, *BIALA), 840, 494); return A


def _po_kolei(a, b, z, ile=2):  # którędy klapka idzie od starej litery do nowej: przez „ile” liter leżących tuż przed nową, tak jak na prawdziwej tablicy
    if a == b: return a if a.strip() else (a, LITERY[z * 5 % 26], b)
    if b == " ": return a, LITERY[z * 7 % 26], b
    i = LITERY.index(b); return (a, *(LITERY[(i - ile + q) % 26] for q in range(ile)), b)


def klapki(e):  # wszystkie klapki planszy w klatce e → (stary, nowy, postęp, x, y, szer, wys, barwa, ziarno)
    kon = PUSC - E0; yield (*chwila("34", 4, e, 4), 350, 212, 62, 90, CZER, 1)
    yield (*chwila("890", 5, e, 4), 278, 352, 172, 282, CZER, 2); yield (*chwila("90", 9, e, 4), 550, 352, 172, 282, PAPIER, 3)
    for r, (stary, nowy, x0, y0, od, wys) in enumerate(RZEDY):
        for i, (a, b) in enumerate(zip(stary, nowy)):
            zn = _po_kolei(a, b, i + 3 * r); st = 3 + (0.8 * i if not r else 3 + 1.4 * i); q = chwila(zn, st, e)
            if r and i == len(nowy) - 1:  # ostatnia: zacina się między przedostatnią literą a właściwą, drgnie i dopiero potem spada
                pop = LITERY[LITERY.index(b) - 1]; zac = st + 3 * (len(zn) - 2)
                if e >= zac: t = 0.33 if e < zac + 1 else 0.655 + 0.022 * math.sin(2.1 * e) * math.exp(-0.30 * (e - zac)) + 0.03 * math.sin(2.6 * e) * (kon - 4 <= e); q = (pop, b, t if e < kon else (0.84, 1.0, 0.93, 0.97)[int(min(3, e - kon))] if e < kon + 4 else 1.0)
            yield (*q, x0 + round(od * i) + 4, y0, od - 8, wys, PAPIER, 10 * r + i + 5)


@pam
def _jp(ile):  # „あと一歩” pędzlem na czerwonej smudze; ile: znaków
    em, p = 142, 30; A = np.zeros((230, 4 * em + 2 * p + 60), np.uint8)
    for i, z in enumerate("あと一歩"[:ile]):
        m = P.znak_pedzlem(z, em, 0.26, 31 + i, "syuku", 0.034); P._dodaj(A, m, p + 30 + em * (i + 0.5) - m.shape[1] / 2, 115 - m.shape[0] / 2 + (0, 4, 0, -2)[i])
    return A


@pam
def _smuga():  # czerwone pociągnięcie pod japońskim tytułem
    a, t, x, y = T.pociagniecie(((20, 118, 96), (180, 108, 150), (420, 114, 158), (640, 106, 146), (820, 112, 60)), 14, 0.44, 0.35, 0.5); return a, t, x, y


def _plansza(e):  # plansza tytułu w klatce e → kadr
    A = _plyta().copy()
    for q in klapki(e): ruch(A, *q)
    t = min(1.0, (e - 14) / 7)
    if t > 0:
        a, tt, x, y = _smuga(); wklej(A, P.zloz([(T.odslon(a, tt, zwalnia(t, 2)), (206, 26, 46))]), 80 + x, 1196 + y, trzymaj=(0, 0)); n = int((e - 17) / 1.8) + 1
        if n > 0: d = _jp(min(4, n)); wklej(A, P.zloz([(P.obwodka(d, 7, 3, 0.12), TUSZ), (d, BIEL)]), 500, 1308)
    return A


@od_do(S4["od"], S4["do"], 0)
def tytul4(k):
    e = k.f - E0; A = _plansza(e); kon = PUSC - E0; dx, dy = drganie(e, 14, 1) if e < 9 else drganie(e - kon - 1, 11, 2); s = 1.035 + 0.0006 * e; a = math.radians(-1.3); c, q = math.cos(a) * s, math.sin(a) * s
    k.ob = cv2.warpAffine(A, np.float32([[c, q, 500 - c * 500 - q * 800 + dx], [-q, c, 800 + q * 500 - c * 800 + dy]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)


# ------------------------------------------------------------------ przejście: cała plansza jest jedną klapką
M1 = SC.SCENY["mecz1"]["od"]


@pam
def _ostatnia():
    class K: f = S4["do"] - 1; ob = None
    tytul4(K); return K.ob


@od_do(M1, M1 + 5, 5)
def przerzut(k):
    t = (k.f - M1 + 1) / 6; stara, nowa = _ostatnia(), k.ob; c = H // 2; A = np.vstack([nowa[:c], stara[c:]]).copy(); q = math.cos(math.pi * t); n = max(2, round(c * abs(q)))
    if q >= 0: A[:c] = (A[:c] * (0.45 + 0.55 * t)).astype(np.uint8); d = cv2.resize(stara[:c], (W, n), interpolation=cv2.INTER_AREA); y = c - n; ile = 0.55 + 0.45 * q
    else: A[c:] = (A[c:] * (0.45 + 0.55 * -q)).astype(np.uint8); d = cv2.resize(nowa[c:], (W, n), interpolation=cv2.INTER_AREA); y = c; ile = 0.60 + 0.40 * -q
    d = (d * ile).astype(np.uint8); d[slice(0, 8) if q >= 0 else slice(max(0, n - 8), n)] = (206, 200, 242); A[y:y + n] = d; cv2.line(A, (0, c), (W, c), TUSZ, 6); k.ob = A


# ------------------------------------------------------------------ mały wynik w rogu
def wynik(k, od, do, stary, nowy, x=70, y=216):  # ta sama tablica w miniaturze: wjeżdża z góry ze starym wynikiem, w klatce gola przeskakuje; zloto: nasza cyfra na końcu
    e = k.f - od + 8; w, h = 78, 118; kr = k.wyj(do, 3); dy = round(-(h + 260) * (1 - zwalnia((e + 1) / 6)))
    d = np.zeros((h + 44, 2 * w + 90, 3), np.uint8); d[:] = (33, 28, 74); m = P.postrzep(_prost(d.shape[1], d.shape[0], 16), 1.4, 90, 0.8, 3)
    for i, (a, b) in enumerate(zip(stary, nowy)): ruch(d, *chwila((a, b) if a != b else (a,), od, k.f, 4), 18 + i * (w + 54), 22, w, h, CZER if not i else PAPIER, 20 + i)
    for v in (62, 98): cv2.circle(d, (d.shape[1] // 2, v), 7, PAPIER, -1, cv2.LINE_AA)
    s = P.zapas(m, 8); q = np.zeros((*s.shape, 3), np.uint8); q[8:-8, 8:-8] = d; wklej(k.ob, P.zloz([(P.obwodka(s, 6), TUSZ), (s, q)]), x - 8, y - 8 + dy, kryje=kr, trzymaj=(0, 0))
