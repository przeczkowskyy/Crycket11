# -*- coding: utf-8 -*-
"""Odcinek 5, plansza tytułu (scena „tytul5”): zupełna czerń, a litery I CAN'T SEE YOU widać tylko dlatego, że mają oczy. Każda para świeci swoją barwą i oświetla od środka swoją literę; „I” ma jedno oko, a oba „E” razem są jedną parą.
Oczy otwierają się w klatkach LITERY, mrugają w MRUGA (chwile.py, te same klatki ma dźwięk): przy mrugnięciu tytuł znika. Za drugim razem para w „SEE” nie mruga: to oczy siódemki, które wracają na końcu odcinka.
Numer odcinka pisze się razem z szeptem narratora (g07)."""
import cv2
import numpy as np
import chwile as C
import nakladki_oczy as E
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import H, W, pam, wklej
from nakladki_os import gladko, od_do
S5 = SC.SCENY["tytul5"]; G07 = next(g for g in SC.GLOSY if g["id"] == "g07"); TLO = (3, 2, 9)
WIERSZE = SC.OKLADKA["wiersze"]; WYS, SRODEK, LINIE = 262, 504, (766, 1072)  # wysokość liter, środek kadru wolnego od przycisków, linie pisma
# litera po kolei: czyje oczy, gdzie (ułamki szerokości i wysokości litery), bok kratki
KTO = (("kotek", ((.50, .30),), 7.4), ("goryl", ((.25, .27), (.77, .27)), 6.6), ("pajeczyca", ((.32, .40), (.70, .40)), 6.2), ("dziewiatka", ((.20, .25), (.80, .25)), 6.2), ("tata", ((.26, .10), (.74, .10)), 6.0),
       ("jednorozec", ((.27, .20), (.75, .20)), 6.6), ("siodemka", ((.52, .47),), 7.8), ("siodemka", ((.52, .47),), 7.8), ("smok", ((.20, .17), (.80, .17)), 6.6), ("pisklak", ((.23, .40), (.77, .40)), 7.6), ("ufoludek", ((.22, .28), (.78, .28)), 8.0))


@pam
def _litery():  # → [(maska litery w kadrze, prostokąt x, y, szer, wys)], apostrof dostaje się literze T
    w = []
    for t, lin in zip(WIERSZE, LINIE):
        S = 2; em = round(WYS * S / P._duza("anton")); lit, sz = P.uloz(t, "anton", em, 0.055); x0 = SRODEK * S - sz / 2; apo = None
        for z, x in lit:
            g, a, b, _ = P.glif("anton", z, em)
            if g is None: continue
            m = np.zeros((H, W), np.uint8); q = cv2.resize(P.zapas(g, 2 * S), None, fx=1 / S, fy=1 / S, interpolation=cv2.INTER_AREA); P._dodaj(m, q, (x0 + x + a) / S - 2, lin + b / S - 2)
            if z == "'": apo = m; continue
            r = cv2.boundingRect(m)
            if apo is not None: m = np.maximum(m, apo); apo = None
            w.append((P.postrzep(m, 2.0, 90, 1.0, len(w)), *r))
    return w


@pam
def _oczy(i):  # miejsca oczu litery na kadrze
    _, x, y, sz, wy = _litery()[i]; return [(x + a * sz, y + b * wy) for a, b in KTO[i][1]]


@pam
def _swiatlo(i):  # to, co widać z litery, gdy jej oczy są otwarte → wycinek float RGB, x, y
    m, x, y, sz, wy = _litery()[i]; c = np.float32(E.OCZY[KTO[i][0]][1]); k = 30; a, b, u, v = max(0, y - k), max(0, x - k), min(H, y + wy + k), min(W, x + sz + k); q = m[a:u, b:v].astype(np.float32) / 255; yy, xx = np.mgrid[a:u, b:v].astype(np.float32); s = np.zeros_like(q)
    for X, Y in _oczy(i): d = np.hypot(xx - X, (yy - Y) * 0.82); s = np.maximum(s, 0.26 * np.exp(-(d / 58) ** 2) + 0.27 * np.exp(-d / 190))
    brzeg = np.clip(1 - cv2.distanceTransform((q > 0.5).astype(np.uint8), cv2.DIST_L2, 5) / 5.0, 0, 1) * (q > 0.05); s = s * (1 + 1.25 * brzeg) * (1 + 0.10 * P.szum(*q.shape, 40, i)); return (c * 0.86 + 20)[None, None] * (s * q)[..., None], b, a


def _otw(i, f):  # jak szeroko otwarte są oczy litery
    e = f - C.LITERY[i]
    if e < 0: return 0.0
    x = min(1.12, 0.45 + 0.4 * e) if e < 2 else 1.0 + 0.12 * max(0.0, 1 - (e - 2) / 4)
    for nr, m in enumerate(C.MRUGA):
        if KTO[i][0] == "siodemka" and nr: continue
        g = f - m; x = min(x, {0: 0.35, 1: 0.0, 2: 0.55}.get(g, 1.12))
    return x


def plansza(f, napisy=True):
    A = np.zeros((H, W, 3), np.float32) + np.float32(TLO)
    for i in range(len(KTO)):
        o = _otw(i, f)
        if o > 0.03: q, x, y = _swiatlo(i); A[y:y + q.shape[0], x:x + q.shape[1]] += q * (min(1, o) ** 1.3 * (1 + 0.5 * max(0, 1 - (f - C.LITERY[i]) / 7)))
    A = np.ascontiguousarray(A.clip(0, 255).astype(np.uint8)); patrz = _patrz(f)
    for i, (typ, _, kr) in enumerate(KTO):
        o = _otw(i, f); M = _oczy(i)
        for j, (x, y) in enumerate(M):
            bok = (1, -1)[j] if len(M) == 2 else 1 if i != 7 else -1; wklej(A, E._luna(round(kr * 11), E.OCZY[typ][1], 0.34), x, y, kryje=min(1, o))
            if o > 0.05: wklej(A, E.oko(typ, kr, bok, round(o * 16) / 16, *patrz), x, y)
    if napisy: _numer(A, f)
    return A


def _patrz(f):  # wszystkie patrzą na wprost, w połowie zerkają na boki: ktoś tu jest
    a = f - C.LITERY[-1]; b = C.MRUGA[0] - f; return (0.0, 0.0) if a < 7 or b < 4 else (-1.0, 0.0) if a < 7 + (b + a - 11) / 2 else (1.0, 0.0)


@pam
def _wiersz(t, wys, barwa, sw=0.2):  # cienkie, ciemne pismo bez obwódki
    S = 2; em = round(wys * S / P._duza("anton")); lit, sz = P.uloz(t, "anton", em, sw); p = 12; m = np.zeros((int(wys * S * 1.3) + 2 * p, int(sz) + 2 * p), np.uint8)
    for z, x in lit:
        g, a, b, _ = P.glif("anton", z, em)
        if g is not None: P._dodaj(m, g, p + x + a, p + wys * S * 1.1 + b)
    return P.zloz([(m, barwa)], S)


def _numer(A, f):
    e = f - G07["od"]; n = G07["do"] - G07["od"]
    if e < 0: return
    a = gladko((e + 1) / 6) * (1 - 0.65 * max((1 - abs(f - m - 1) / 2 for m in C.MRUGA), default=0) if any(abs(f - m - 1) < 2 for m in C.MRUGA) else 1)
    wklej(A, _wiersz(SC.OKLADKA["numer"], 46, (126, 118, 168)), SRODEK, 1178, kryje=a); ile = min(3, 1 + int(3 * e / (0.8 * n))); wklej(A, _jp(ile), SRODEK, 414, kryje=a)


@pam
def _jp(ile):  # „第五話” rośnie razem z szeptem; napis zawsze tej samej szerokości
    em = 62; A = np.zeros((110, 3 * em + 80), np.uint8)
    for i, z in enumerate("第五話"[:ile]): g, a, b, _ = P.glif("mincho", z, em * 2); q = cv2.resize(P.zapas(g, 4), None, fx=0.5, fy=0.5, interpolation=cv2.INTER_AREA); P._dodaj(A, q, 30 + i * (em + 12) + a / 2, 76 + b / 2)
    return P.zloz([(A, (150, 140, 196))])


@od_do(S5["od"], S5["do"], 0)
def tytul5(k): k.ob = plansza(k.f)


if __name__ == "__main__":
    import sys
    from PIL import Image
    kl = [int(q) for q in sys.argv[2].split(",")] if len(sys.argv) > 2 else [S5["od"] + 1, S5["od"] + 3, S5["od"] + 9, S5["od"] + 18, C.MRUGA[0] + 1, C.MRUGA[1] + 1]
    A = [plansza(f) for f in kl]; Image.fromarray(np.hstack(A)).resize((len(A) * 540, 960), Image.LANCZOS).save(sys.argv[1])
