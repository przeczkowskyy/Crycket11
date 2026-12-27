# -*- coding: utf-8 -*-
"""Oś czasu grafiki 2D: klatka filmu z maskami, rejestr „klatki od–do → funkcja”, ruchy wejść i wyjść, onomatopeje na klatce, litery z klocków z gry. Używają tego pozostałe nakladki_*.py; sam plik niczego nie rysuje."""
import json, math, os, sys
import cv2
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "swiat", "film_promo")]
import odcinek as OD  # noqa: E402
if OD.TU != TU: sys.path.insert(0, OD.TU)  # pliki odcinka mają pierwszeństwo przed wspólnymi o tej samej nazwie
DOM = OD.DOM
import litery  # noqa: E402  (film_promo: litery z klocków, tabliczki, tytuł gry)
import scenariusz as SC  # noqa: E402
import nakladki_pismo as P  # noqa: E402
import nakladki_tusz as T  # noqa: E402
from nakladki_pismo import BIEL, H, PAPIER, TUSZ, W, pam, wklej  # noqa: E402
ZD = SC.ZD
try:
    GLOS = json.load(open(os.path.join(DOM, "dzwiek", "glosy.json"), encoding="utf-8"))  # skąd dokąd trwa każdy głos i jak jest głośny (robi glosy.py)
except (OSError, ValueError):
    GLOS = {}
CIECIA = {s["do"] for s in SC.SCENY.values()} | {s["od"] + u for s in SC.SCENY.values() for u in s["ujecia"]}  # klatki, w których zaczyna się nowe ujęcie: co kończy się równo z nimi, nie musi znikać
OS = []  # (od, do, kolejność, funkcja): 0 tło, 1 za postaciami, 2 obróbka obrazu, 3 przed postaciami, 4 liczby, 5 na wierzchu; napisy do kwestii idą po wszystkim


def od_do(od, do, kol=3):
    def w(fun):
        OS.append((od, do, kol, fun)); return fun
    return w


def glosno(id, f):  # głośność kwestii w klatce filmu, 0–1
    g = GLOS.get(id)
    if not g or not g["od"] <= f < g["od"] + len(g["glosnosc"]):
        return 0.0
    return float(g["glosnosc"][f - g["od"]])


# ------------------------------------------------------------------ ruch
def wali(e, sila=0.34):  # skala przy uderzeniu: za duże → za małe → w sam raz; e: klatki od wejścia
    return 1 + sila * math.exp(-0.95 * e) * math.cos(1.45 * e) if e >= 0 else 0.0


def hop(e, sila=0.6):  # wyskakuje z małego, przerasta o włos i siada
    return 1 - sila * math.exp(-1.0 * e) * math.cos(1.5 * e) if e >= 0 else 0.0


def sprez(e, sila=0.35, t=0.36, w=0.9):  # miękka sprężyna
    return 1 + sila * math.exp(-t * e) * math.cos(w * e) if e >= 0 else 0.0


def gladko(t):
    t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)


def zwalnia(t, p=3):  # szybki start, miękki koniec
    return 1 - (1 - max(0.0, min(1.0, t))) ** p


def los(*z):  # powtarzalna losowość z dowolnych liczb
    return np.random.default_rng([abs(int(q)) for q in z])


def drganie(e, sila, z=0, dl=9):  # przesunięcie po uderzeniu; e: klatki od niego
    if e < 0 or e > dl:
        return 0.0, 0.0
    k = sila * math.exp(-0.45 * e); a = los(z, e, 77).uniform(0, 2 * math.pi)
    return k * math.cos(a), k * math.sin(a)


def przesun(ob, z=1.0, dx=0.0, dy=0.0, cx=W / 2, cy=H / 2):  # najazd i drgnięcie całego obrazu
    if abs(z - 1) < 1e-4 and abs(dx) < 0.01 and abs(dy) < 0.01:
        return ob
    return cv2.warpAffine(ob, np.float32([[z, 0, cx * (1 - z) + dx], [0, z, cy * (1 - z) + dy]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)


# ------------------------------------------------------------------ klatka
class Klatka:
    POLE = None  # (lewo, góra, prawo, dół): odcinek 2 ustawia tu pole wolne od przycisków i onomatopeje same się w nim mieszczą; None: stoją dokładnie tam, gdzie kazano

    def __init__(k, obraz, maska, f):
        k.f = f; k.scena, k.g = SC.gdzie(f)
        k.ob = np.full((H, W, 3), PAPIER, np.uint8) if obraz is None else np.array(obraz[..., :3], np.uint8)
        k.maska = maska
        k.post = None if maska is None else np.ascontiguousarray(maska[..., 0]); k.fx = None if maska is None else np.ascontiguousarray(maska[..., 1]); k.kreska = None if maska is None else np.ascontiguousarray(maska[..., 2])
        k._pf = None

    def za(k, pilka=False):  # za tym chowają się napisy: postacie, na życzenie także piłka i efekty
        if not pilka or k.post is None:
            return k.post
        if k._pf is None:
            k._pf = cv2.max(k.post, k.fx)
        return k._pf

    def kontur(k):  # kreska z maski; gdy obraz jej nie ma (podgląd), krawędzie z samego obrazu
        if k.kreska is not None and k.kreska[::8, ::8].any():
            return k.kreska
        m = cv2.Canny(cv2.cvtColor(cv2.resize(k.ob, (W // 2, H // 2), interpolation=cv2.INTER_AREA), cv2.COLOR_RGB2GRAY), 60, 140)
        return cv2.resize(cv2.dilate(m, np.ones((2, 2), np.uint8)), (W, H), interpolation=cv2.INTER_LINEAR)

    def linie(k, m, barwa=BIEL, kryje=1.0, za=True, pilka=False):
        if kryje > 0.01:
            P.barwa(k.ob, m, barwa, kryje, k.za(pilka) if za else None)

    def wyj(k, do, ile=2):  # krycie przy znikaniu: ostatnie „ile” klatek, chyba że napis zmiata cięcie
        return 1.0 if do in CIECIA or do - k.f > ile else max(0.0, (do - k.f) / (ile + 1))

    def dz(k, od, do, x, y, tekst, font, em, uk, styl="jasny", kat=0.0, wej="bum", sila=0.55, za=True, pilka=False, wyj=2, drzy=0.0, dryf=(0.0, 0.0), kryje=1.0, skala=1.0, z=None, **r):
        """Onomatopeja od klatki „od” do „do”; (x, y): środek napisu na kadrze. wej: „bum” spada z dużego, „hop” wyskakuje z małego, „cicho” pojawia się powoli. za: chowa się za postaciami, pilka: także za piłką; drzy: drżenie w pikselach, dryf: ruch na klatkę, r: reszta dla P.dzwiek"""
        e = k.f - od
        if e < 0 or k.f >= do:
            return
        z = sum(map(ord, tekst)) % 97 * 10 if z is None else z
        d, ax, ay = P.dzwiek(tekst, font, em, uk, styl, z + (k.f // 3) % 3, **r)
        s = skala * {"bum": wali, "hop": hop}.get(wej, lambda e, _: 1.0)(e, sila) * (1.0 if wej == "cicho" else (0.62, 0.90)[do - k.f - 1] if do not in CIECIA and do - k.f <= 2 else 1.0)
        kryje *= k.wyj(do, wyj) * min(1.0, (e + 1) / 5) if wej == "cicho" else 1.0
        dx, dy = drganie(e, em * 0.06, z) if wej == "bum" else (0.0, 0.0); x, y = x + dryf[0] * e, y + dryf[1] * e
        if k.POLE:
            x, y, m, n = _w_polu(d, ax, ay, x, y, skala, kat, k.POLE); s = min(s, skala * max(1.0, n)) * m
        if drzy:
            q = los(k.f // 2 * 2, z).normal(size=2) * drzy; dx += q[0]; dy += q[1]
        wklej(k.ob, d, x + dx, y + dy, s, s, kat, kryje, k.za(pilka) if za else None, trzymaj=(ax / d.shape[1], ay / d.shape[0]))

    def blysk(k, x, y, rx, ry=None, barwa=BIEL, kryje=1.0, wciecie=0.035, za=False, kat=0.0):  # czteroramienny błysk
        g = _gwiazdka(round(rx), round(ry or rx), wciecie); wklej(k.ob, np.dstack([cv2.convertScaleAbs(g, alpha=c / 255) for c in barwa] + [g]), x, y, 1.0, 1.0, kat, kryje, k.za() if za else None)


def _w_polu(d, ax, ay, x, y, s, kat, pole):  # → miejsce i zmniejszenie, przy których duszek w całości leży w polu, i ile najwyżej wolno go powiększyć przy wejściu, żeby nie wyszedł za kadr
    a = d[..., 3] > 60; yy, xx = np.flatnonzero(a.any(1)), np.flatnonzero(a.any(0)); c, w = math.cos(math.radians(kat)), math.sin(math.radians(kat)); p = np.float32([((u - ax) * c + (v - ay) * w, (v - ay) * c - (u - ax) * w) for u in (xx[0], xx[-1]) for v in (yy[0], yy[-1])]) * s
    a, b = p.min(0), p.max(0); m = min(1.0, (pole[2] - pole[0]) / (b[0] - a[0]), (pole[3] - pole[1]) / (b[1] - a[1])); x, y = min(max(x, pole[0] - a[0] * m), pole[2] - b[0] * m), min(max(y, pole[1] - a[1] * m), pole[3] - b[1] * m)
    return x, y, m, min((x - 14) / max(1, -a[0] * m), (W - 14 - x) / max(1, b[0] * m), (y - 60) / max(1, -a[1] * m), (H - 60 - y) / max(1, b[1] * m))


@pam
def _gwiazdka(rx, ry, w):
    return T.gwiazdka(rx, ry, w)


# ------------------------------------------------------------------ litery z klocków (z gry)
@pam
def klocki(tekst, barwy, px, wyp=True, g=2):
    return P.z_rgba(litery.slowo(tekst, barwy, px, wyp, g))


@pam
def obrazek(nazwa, k=1.0):  # kawałek atlasu ekranu gry
    return P.z_rgba(litery.wycinek(nazwa, k))
