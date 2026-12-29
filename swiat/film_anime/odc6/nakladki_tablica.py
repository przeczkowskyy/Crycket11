# -*- coding: utf-8 -*-
"""Odcinek 6: wyniki z dzieciństwa. Zamiast elektronicznej tablicy stara deska na dwóch sznurkach i kreda: cyfry pisze ktoś ręką, kreska po kresce, a stara zostaje pod spodem roztarta.
Z lewej zawsze THE PUDDLES (kalosz), z prawej przeciwnik: w finale korona, w trzech meczach po drodze tylko kreski liczące mecze. Wyniki i klatki z SC.TABLICA i SC.DROGA.
W burzy deska kołysze się na wietrze, a kreda powoli spływa z deszczem. Gdy świat szarzeje, szarzeje i ona. Miejsce: lewy górny róg, x 60–350, y 205–410."""
import math
import cv2
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import TUSZ, pam, wklej
from nakladki_os import CIECIA, gladko, od_do, zwalnia
from nakladki_przeszlosc import szarosc, szary
Z = SC.ZD; G = {g["id"]: g for g in SC.GLOSY}
KREDA, SZER, WYS = (246, 243, 232), 286, 178  # deska w pikselach
# cyfra → pociągnięcia kredą, w polu 0–0,6 × 0–1
CYFRY = {"0": (((.33, .02), (.08, .22), (.04, .60), (.25, .98), (.54, .74), (.57, .30), (.36, .03)),), "1": (((.10, .25), (.34, .02), (.34, .50), (.33, 1.0)),), "2": (((.07, .27), (.24, .03), (.52, .14), (.48, .42), (.22, .70), (.03, .97)), ((.03, .97), (.30, .94), (.60, .96))),
         "3": (((.08, .10), (.34, .02), (.54, .20), (.42, .42), (.20, .48)), ((.20, .48), (.52, .55), (.56, .80), (.32, .99), (.04, .88))), "4": (((.40, .02), (.22, .35), (.03, .67)), ((.03, .67), (.33, .66), (.62, .64)), ((.43, .40), (.43, .70), (.41, 1.0))),
         "5": (((.55, .04), (.32, .04), (.13, .06)), ((.13, .06), (.10, .25), (.08, .45)), ((.08, .45), (.34, .37), (.57, .60), (.45, .91), (.22, .99), (.03, .87))), "8": (((.46, .17), (.28, .02), (.10, .19), (.24, .42), (.50, .64), (.48, .90), (.28, .99), (.08, .86), (.12, .62), (.38, .42), (.47, .18)),),
         "9": (((.51, .24), (.31, .02), (.08, .20), (.15, .46), (.38, .46), (.52, .22)), ((.52, .22), (.52, .60), (.42, 1.0)))}


@pam
def _szum_kredy(z): r = np.random.default_rng(z); return (0.62 * cv2.GaussianBlur(r.standard_normal((420, 700)).astype(np.float32), (0, 0), 1.1) * 2.2 + 0.5 * P.szum(420, 700, 9, z + 1))


def kreda(A, pkt, gr, z=0, t=1.0):  # jedno pociągnięcie kredą na masce A (podwójna rozdzielczość); t: ile już narysowane
    c = T.krzywa([(x, y, 1) for x, y in pkt], 0.8)[:, :2]; n = max(2, int(len(c) * min(1.0, t)))
    if t <= 0: return
    m = np.zeros_like(A); cv2.polylines(m, [np.round(c[:n] * 16).astype(np.int32)], False, 255, max(1, round(gr)), cv2.LINE_AA, 4); h, w = A.shape; q = np.clip(1.02 - 0.62 * np.clip(_szum_kredy(z)[:h, :w] + 0.12, 0, 2), 0, 1); np.maximum(A, (P.postrzep(m, 1.3, 30, 0.9, z) * q).astype(np.uint8), out=A)


@pam
def _znak(c, h, z, t=20):  # cyfra kredą → maska w podwójnej rozdzielczości; t: 0–20, ile już napisane
    A = np.zeros((int(h * 2 * 1.3), int(h * 2 * 0.95)), np.uint8); p = CYFRY[c]; dl = [sum(math.dist(a, b) for a, b in zip(q, q[1:])) for q in p]; ile = sum(dl) * t / 20
    for i, q in enumerate(p): kreda(A, [(h * 2 * (x + 0.16), h * 2 * (y + 0.14)) for x, y in q], h * 0.23, z + i, ile / dl[i]); ile -= dl[i]
    return A


@pam
def _deska():  # deska ze słojami, dwa gwoździe, sznurki w górę → duszek; środek zawieszenia w (szer / 2, 0)
    S = 2; w, h, g = SZER * S, WYS * S, 260 * S; sz, wy = w + 40 * S, h + g + 24 * S; x0, y0 = 20 * S, g; m = np.zeros((wy, sz), np.uint8); cv2.fillPoly(m, [np.int32([(x0 + 3 * S, y0 + 4 * S), (x0 + w * 0.6, y0), (x0 + w, y0 + 6 * S), (x0 + w - 4 * S, y0 + h * 0.55), (x0 + w + 2 * S, y0 + h - 3 * S), (x0 + w * 0.45, y0 + h), (x0, y0 + h - 5 * S)])], 255, cv2.LINE_AA)
    m = P.postrzep(m, 4.0, 90, 1.6, 5); yy, xx = np.mgrid[0:wy, 0:sz].astype(np.float32); f = yy + 7 * np.sin(xx / 90) + 5 * P.szum(wy, sz, 150, 7); r = np.random.default_rng(9); pas = np.interp(f.ravel(), np.arange(wy + 60), cv2.GaussianBlur(r.standard_normal((wy + 60, 1)).astype(np.float32), (1, 0), sigmaX=0.1, sigmaY=2.2).ravel()).reshape(wy, sz).astype(np.float32)
    c = np.float32((112, 80, 60)) + (pas * 30 + 5 * P.szum(wy, sz, 60, 10))[..., None] * np.float32((1, 0.86, 0.74)); szp = np.abs(f - (y0 + h * 0.52)); c = np.where((szp < 2.2 * S)[..., None], np.float32((46, 30, 44)), c); c = np.where(((f > y0 + h * 0.52) & (szp < 5 * S) & (szp >= 2.2 * S))[..., None], c * 1.22, c)  # dwie deski zbite razem
    c += np.clip(1 - (yy - y0) / (7 * S), 0, 1)[..., None] * 34; ob = P.obwodka(m, 4.5 * S, 3, 0.15); sn = np.zeros_like(m); gw = np.zeros_like(m); bl = np.zeros_like(m)
    for x in (x0 + 34 * S, x0 + w - 34 * S):
        c2 = T.krzywa([(sz / 2 + (x - sz / 2) * 0.96, 0, 1), (x + (4 if x < sz / 2 else -4) * S, g * 0.5, 1), (x, y0 + 16 * S, 1)], 2.0)[:, :2]; cv2.polylines(sn, [np.round(c2 * 16).astype(np.int32)], False, 255, 4 * S, cv2.LINE_AA, 4); cv2.circle(gw, (int(x), int(y0 + 16 * S)), 6 * S, 255, -1, cv2.LINE_AA); cv2.circle(bl, (int(x - 1.5 * S), int(y0 + 14.5 * S)), 2 * S, 255, -1, cv2.LINE_AA)
    pr = ((np.floor((yy + xx * 0.6) / (5 * S)) % 2) > 0)[..., None]
    return P.zloz([(P.obwodka(sn, 2.6 * S), TUSZ), (sn, np.where(pr, np.float32((214, 196, 160)), np.float32((170, 146, 112)))), (P.wyciagnij(ob, 0, 5 * S), TUSZ), (ob, TUSZ), (m, c.clip(0, 255)), (P.obwodka(gw, 2 * S), TUSZ), (gw, (150, 146, 166)), (bl, (240, 240, 250))], S)


@pam
def _rysunek(co):  # małe rysunki kredą pod cyframi, na polu 60 × 44 → maska podwójnej rozdzielczości
    A = np.zeros((104, 136), np.uint8); q = lambda p: [(x * 2 + 8, y * 2 + 8) for x, y in p]
    if co == "kalosz":
        for i, p in enumerate((((14, 2), (13, 14), (12, 27), (10, 38)), ((14, 2), (22, 4), (31, 2)), ((31, 2), (31, 13), (33, 22), (44, 25), (53, 31), (52, 39)), ((10, 39), (30, 41), (52, 39)), ((14, 9), (22, 11), (31, 9)))): kreda(A, q(p), 5, 40 + i)
    elif co == "korona":
        for i, p in enumerate((((6, 36), (5, 24), (3, 10)), ((3, 10), (12, 20), (17, 24)), ((17, 24), (23, 13), (29, 3)), ((29, 3), (35, 13), (41, 24)), ((41, 24), (46, 19), (55, 10)), ((55, 10), (53, 24), (52, 36)), ((6, 36), (29, 39), (52, 36)))): kreda(A, q(p), 5, 50 + i)
    else:
        for i in range(int(co)): kreda(A, q([(10 + 13 * i, 6), (9 + 13 * i, 20), (11 + 13 * i, 36)]), 5, 60 + i)
    return A


def _napis(M, m, x, y, moc=1.0):  # maska kredy na tablicy M (pojedyncza rozdzielczość), (x, y): środek
    d = cv2.resize(m, (m.shape[1] // 2, m.shape[0] // 2), interpolation=cv2.INTER_AREA); d = cv2.convertScaleAbs(d, alpha=moc) if moc < 1 else d; P._dodaj(M, d, x - d.shape[1] / 2, y - d.shape[0] / 2)


@pam
def tablica(wynik, stary, etap, prawy, mokra, ile):  # gotowa deska z kredą; etap: klatki od zmiany (0–9), mokra: 0–8 jak bardzo spłynęła, ile: szarość 0–8
    d = _deska().copy(); h, w = d.shape[:2]; M = np.zeros((h, w), np.uint8); x0, y0 = 20, 260; a, b = wynik.split(":"); c, e = stary.split(":"); H = 92; Y = y0 + 74
    for i, (n, s, x) in enumerate(((a, c, x0 + 72), (b, e, x0 + SZER - 72))):
        if n == s or etap >= 40: _napis(M, _znak(n, H, 3 + i), x, Y); continue
        r = _znak(s, H, 3 + i); u = min(1, (etap + 1) / 3); q = cv2.GaussianBlur(r, (0, 0), sigmaX=1 + 15 * u, sigmaY=1 + 3 * u); _napis(M, q, x + 5 * u, Y + 2 * u, 0.62 if etap >= 2 else 0.9)  # starta łapą
        if etap >= 2: _napis(M, _znak(n, H, 7 + i, min(20, round((etap - 1) * 20 / 6))), x, Y)
    K = np.zeros((40, 40), np.uint8); cv2.circle(K, (20, 20), 9, 255, -1, cv2.LINE_AA); K = (K * np.clip(1.0 - 0.4 * _szum_kredy(2)[:40, :40], 0, 1)).astype(np.uint8); _napis(M, K, x0 + SZER / 2, Y - 18); _napis(M, K, x0 + SZER / 2, Y + 20)
    _napis(M, _rysunek("kalosz"), x0 + 72, y0 + WYS - 24, 0.92); _napis(M, _rysunek(prawy), x0 + SZER - 72, y0 + WYS - 24, 0.92)
    if mokra:  # deszcz: kreda spływa w dół smugami
        s = M.astype(np.float32); r = s.copy(); g = np.clip(0.55 + 0.9 * P.szum(1, w, 13, 77), 0, 1)
        for i in range(1, 6 * mokra): r = np.maximum(r, np.roll(s, i, 0) * (1 - i / (6 * mokra + 1)) ** 1.3 * 0.55 * g)
        M = (r * (1 - 0.03 * mokra)).clip(0, 255).astype(np.uint8)
    i = 255 - M[..., None].astype(np.uint16); k = np.dstack([cv2.convertScaleAbs(M, alpha=v / 255) for v in KREDA] + [M]); d = ((d * i + 127) // 255).astype(np.uint8) + np.where(d[..., 3:] > 0, k, 0).astype(np.uint8)
    return szary(d, ile / 8)


def rysuj(k, od, do, wynik, stary, zmiana, prawy, wiatr=0.0, mokra=0):  # od, do: kiedy deska wisi w kadrze; zmiana: klatka ostatniego gola
    e, z = k.f - od, do - k.f; w = -(1 - zwalnia((e + 1) / 7)) * 470 - 26 * math.exp(-0.30 * e) * math.sin(0.75 * e) * (e > 5); w -= gladko((7 - z) / 6) * 470 if do not in CIECIA else 0
    q = k.f - zmiana; b = 0.16 * math.exp(-0.42 * q) * math.cos(0.9 * q) if q >= 0 else 0.0; kat = 1.3 * math.sin(0.13 * k.f) + wiatr * (3.4 + 2.2 * math.sin(0.23 * k.f) + 1.4 * math.sin(0.61 * k.f)) + 5 * math.exp(-0.16 * q) * math.sin(0.55 * q) * (q >= 0)
    if q < 0: wynik = stary
    d = tablica(wynik, stary, q if 0 <= q < 12 else 40, prawy, mokra, round(szarosc(k.f) * 8)); wklej(k.ob, d, 206, -46 + w, 1 + b, 1 + b, kat, trzymaj=(0.5, 0))


def _wynik(lista, f):  # → (wynik, poprzedni, klatka zmiany)
    n = [i for i, (g, _) in enumerate(lista) if g <= f][-1]; return lista[n][1], lista[max(0, n - 1)][1], lista[n][0] if n else -99


# ------------------------------------------------------------------ kiedy wisi
for _nr, (_f, _w) in enumerate(SC.DROGA):  # trzy mecze: w klatce kopnięcia ktoś dopisuje gola
    _kon = min(c for c in CIECIA if c > _f); _p = "%d:0" % (int(_w.split(":")[0]) - 1)
    od_do(_f, _kon, 4)(lambda k, f=_f, kon=_kon, w=_w, p=_p, nr=_nr: rysuj(k, f - 12, kon, w, p, f + 3, str(nr + 1)))
M6, P6 = SC.SCENY["mecz6"], SC.SCENY["podanie6"]


@od_do(G["g040"]["od"], Z["TRZASK"] + 1, 4)
def final(k):  # od zapowiedzi kaczorka aż do chwili, gdy łapa wpada w dziurę
    burza = k.scena == "podanie6"; rysuj(k, G["g040"]["od"], Z["TRZASK"] + 1, *_wynik(SC.TABLICA, k.f), "korona", (0.35 + 0.65 * min(1, k.g / 20)) if burza else 0.25 * max(0, k.g / M6["n"] - 0.4), min(8, 1 + k.g // 12) if burza else 0)


@od_do(Z["GOL21"], G["g050"]["od"], 4)
def koniec(k): rysuj(k, Z["GOL21"] - 12, G["g050"]["od"], *_wynik(SC.TABLICA, k.f), "korona", 0.7, 5)
