# -*- coding: utf-8 -*-
"""Wspólne dla obsady filmu anime: Aktor (modele/woksele.py z dodatkami dla filmu) i Plotno (twarz z drobnych pikseli).
Generatory: pisklak.py, mama.py, goryl.py, golab.py, kapsula.py, buzia_kota.py; wszystkie naraz: python -B swiat/film_anime/obsada/zrob.py [id …]

    m = Aktor(.08)                              # bok kostki w studach; układ jak w grze: przód −Z, L to −X, stopy na y = 0
    m.kosc("Glowa", "Tulow", (0, 1, 0))         # staw w studach
    m.warstwa("Glowa@zeby", krok=.04)           # druga siatka tej samej kości: inna wielkość kostki albo neon=True; dalej używa się jej jak kości
    m.pudlo / bryla / elipsa / maluj / obraz    # jak w woksele.py (liczby całkowite, w kostkach)
    m.klocek("Glowa", barwa, x0, x1, y0, y1, z0, z1, bez="t")      # pudełko o dowolnych wymiarach; bez: ścianki f przód, t tył, l −X, p +X, g góra, d dół
    m.kloc("Glowa", barwa, srodek, wymiary, (pochyl, w_bok, na_ramie))   # obrócone pudełko (stopnie): na ramię (+: góra na −X), pochyl (+: góra do tyłu), w bok
    m.plyta("Glowa", barwa, [(x, y) …], z0, z1) # wypukły wielokąt wyciągnięty w głąb
    m.sciete("Glowa", barwa, [(y, szer/2, głęb/2, ścięcie[, x, z]) …])   # bryła z przekrojów o ściętych rogach, jak głowa kotka: bez schodków, więc bez drobnych kresek; barwa może być funkcją(x, y, z), plamy idą po pikselach px
    m.opaska("RekaL1", barwa, bryla, y0, y1, gr=.5)             # pas na bryle ze sciete (podaj jej listę przekrojów), brzegi ścięte
    m.obrotowa("Szyba", barwa, [(y, promień) …], boki=16)       # bryła toczona wokół pionu
    m.rura("Czub", barwa, [punkty], promień)    # łańcuszek graniastosłupów po łamanej: pióra, sznurki, żebra, palce
    m.obroc("SkrzL1", (0, 0, -20), os_)         # cała warstwa obrócona wokół punktu (kostki)
    p = Plotno(.25, -8, 8, 12, 26)              # piksel i zakres w kostkach; x rośnie w PRAWO PATRZĄCEGO (czyli to −X modelu)
    p.maluj("FFFFFF", p.el(-3, 18, 2, 3))       # maski: el, wiel, lin, pas; łączy się je & | ~
    m.naklej("Mina_zwykla", p, -7)              # kładzie obrazek na ściance z = −7; na="Glowa": idzie po ścianach głowy (także po ściętych rogach, więc oczy widać z boku)
    kokarda(m, "Kokarda", srodek, r, barwa, ciemna, kropki)     # dwie pętle, supeł, wstążki
    m.zapisz("pisklak")                         # → swiat/film_anime/obsada/pisklak.luau (format zrodla/wspolne/Zwierzaki/Dane); po drodze zszyj(): każda krawędź dostaje wierzchołki sąsiadów, więc nie ma szpar
Barwy to "RRGGBB" w pełnym świetle (jak u kotka, bez rozjaśniania pod światło gry); odcien(b, 1) ciemniejszy o ton, −1 jaśniejszy.
Kreska filmu (obrobka.py): cienka linia staje na załamaniu ostrzejszym niż 57°, grubsza na uskoku ponad 0,1 studa. Ścięcia pod 45° nie dają linii i cieniują się miękko, a każdy schodek kostek daje dwie.
"""
import math, os, sys
import numpy as np
from scipy.spatial import cKDTree
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(os.path.dirname(TU)))
sys.path[:0] = [TU, os.path.join(KOR, "modele")]
from woksele import KIER, Woksele, _rgb, _znak, ton  # noqa: E402

STRONY = {"f": (0, 0, -1), "t": (0, 0, 1), "p": (1, 0, 0), "l": (-1, 0, 0), "g": (0, 1, 0), "d": (0, -1, 0)}


def odcien(b, d):
    return ton(b, d)


def macierz(pochyl=0, w_bok=0, na_ramie=0):
    """najpierw na ramię (oś Z), potem pochylenie (oś X), na końcu w bok (oś Y); stopnie"""
    a, b, c = map(math.radians, (pochyl, w_bok, na_ramie))
    X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]])
    Z = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
    return Y @ X @ Z


def przytnij(w, P):  # część wspólna wielokąta w i wypukłego P (2D)
    P = [tuple(q) for q in P]
    zn = 1 if sum(x0 * y1 - x1 * y0 for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1])) > 0 else -1
    for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1]):
        f = lambda q: zn * ((x1 - x0) * (q[1] - y0) - (y1 - y0) * (q[0] - x0))
        n = []
        for a, b in zip(w, w[1:] + w[:1]):
            fa, fb = f(a), f(b)
            if fa >= -1e-9:
                n.append(a)
            if (fa > 1e-9 and fb < -1e-9) or (fa < -1e-9 and fb > 1e-9):
                t = fa / (fa - fb)
                n.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
        w = n
        if len(w) < 3:
            return None
    w = bez_powtorek(w)
    if len(w) < 3 or abs(sum(x0 * y1 - x1 * y0 for (x0, y0), (x1, y1) in zip(w, w[1:] + w[:1]))) < 1e-5:
        return None
    return w


def bez_powtorek(w):
    n = [q for i, q in enumerate(w) if np.abs(np.array(q) - np.array(w[i - 1])).max() > 1e-6]
    return n if len(n) > 2 else []


def plaskie(q):
    n = np.cross(q[1] - q[0], q[2] - q[0])
    d = np.linalg.norm(n)
    return d < 1e-9 or abs((q[3] - q[0]) @ n / d) < 1e-3


def prostokaty(a):  # siatka numerów barw → (i0, i1, j0, j1, nr): sklejone prostokąty
    a = a.copy()
    for j in range(a.shape[0]):
        for i in range(a.shape[1]):
            b = a[j, i]
            if not b:
                continue
            i1 = i + 1
            while i1 < a.shape[1] and a[j, i1] == b:
                i1 += 1
            j1 = j + 1
            while j1 < a.shape[0] and (a[j1, i:i1] == b).all():
                j1 += 1
            a[j:j1, i:i1] = 0
            yield i, i1, j, j1, b


def zszyj(W):
    """W: wielokąty jednej warstwy w liczbach całkowitych zapisu, tablice (n, 3). Wstawia w ich krawędzie wierzchołki sąsiadów, które na nich leżą:
    bez tego na stykach w kształcie litery T świecą pojedyncze piksele wnętrza. → lista (punkty, trójkąty)"""
    V, nr = np.unique(np.concatenate(W), axis=0, return_inverse=True)
    for i, j in sorted(cKDTree(V).query_pairs(1.8)):  # ten sam punkt zaokrąglony raz w górę, raz w dół
        V[max(i, j)] = V[min(i, j)]
    W = np.split(V[nr.reshape(-1)], np.cumsum([len(w) for w in W])[:-1])
    W = [w[np.any(w != np.roll(w, 1, 0), 1)] for w in W]
    V = np.unique(V, axis=0).astype(float)
    A = np.concatenate(W).astype(float)
    B = np.concatenate([np.roll(w, -1, 0) for w in W]).astype(float)
    dl = np.linalg.norm(B - A, axis=1)
    kto = cKDTree(V).query_ball_point((A + B) / 2, dl / 2 + 1)
    wynik, e = [], 0
    for w in W:
        pkt, ile = [], 0
        for i in range(len(w)):
            pkt.append(w[i])
            q = V[kto[e]]
            if len(q) and dl[e] > 1e-9:
                k = (B[e] - A[e]) / dl[e]
                s = (q - A[e]) @ k
                ok = (s > .8) & (s < dl[e] - .8) & (np.linalg.norm(q - A[e] - s[:, None] * k, axis=1) < 1.1)
                for g in q[ok][np.argsort(s[ok])]:
                    pkt.append(g.astype(int))
                    ile += 1
            e += 1
        if len(w) < 3:
            wynik.append((w, []))
            continue
        P = np.array(pkt)
        if ile:  # wachlarz ze środka, bo na krawędziach leżą punkty w jednej linii
            n = len(P)
            P = np.vstack([P, np.round(P.mean(0)).astype(int)])
            t = [(n, i, (i + 1) % n) for i in range(n)]
        else:
            t = [(0, i, i + 1) for i in range(1, len(P) - 1)]
        t = [q for q in t if np.any(np.cross(P[q[1]] - P[q[0]], P[q[2]] - P[q[0]]))]
        wynik.append((P, t))
    return wynik


class Plotno:
    """Obrazek z małych pikseli. Współrzędne w kostkach: x w prawo patrzącego, y w górę."""

    def __init__(self, px, x0, x1, y0, y1):
        self.px, self.x0, self.y1 = px, x0, y1
        self.n, self.w = round((x1 - x0) / px), round((y1 - y0) / px)
        self.X, self.Y = np.meshgrid(x0 + (np.arange(self.n) + .5) * px, y1 - (np.arange(self.w) + .5) * px)
        self.a, self.barwy = np.zeros((self.w, self.n), int), [None]

    def maluj(self, barwa, maska):
        if barwa not in self.barwy:
            self.barwy.append(barwa)
        self.a[maska] = self.barwy.index(barwa)
        return self

    def usun(self, maska):
        self.a[maska] = 0
        return self

    def jest(self, *barwy):  # gdzie leżą te barwy (bez podania: cokolwiek)
        return np.isin(self.a, [self.barwy.index(b) for b in barwy if b in self.barwy]) if barwy else self.a > 0

    def el(self, x, y, rx, ry, wyk=2.0, kat=0):
        a = math.radians(kat)
        u, v = (self.X - x) * math.cos(a) + (self.Y - y) * math.sin(a), -(self.X - x) * math.sin(a) + (self.Y - y) * math.cos(a)
        return np.abs(u / rx) ** wyk + np.abs(v / ry) ** wyk <= 1

    def wiel(self, pkt):  # dowolny wielokąt
        w = np.zeros_like(self.X, bool)
        for (x0, y0), (x1, y1) in zip(pkt, pkt[1:] + pkt[:1]):
            if y0 != y1:
                w ^= ((y0 <= self.Y) != (y1 <= self.Y)) & (self.X < x0 + (self.Y - y0) * (x1 - x0) / (y1 - y0))
        return w

    def lin(self, pkt, gr):  # łamana o grubości gr; gr może być listą (grubość w każdym punkcie)
        g = gr if isinstance(gr, (list, tuple)) else [gr] * len(pkt)
        w = np.zeros_like(self.X, bool)
        for (x0, y0), (x1, y1), g0, g1 in zip(pkt, pkt[1:], g, g[1:]):
            dx, dy = x1 - x0, y1 - y0
            t = np.clip(((self.X - x0) * dx + (self.Y - y0) * dy) / max(1e-9, dx * dx + dy * dy), 0, 1)
            w |= np.hypot(self.X - x0 - t * dx, self.Y - y0 - t * dy) <= (g0 + (g1 - g0) * t) / 2
        return w

    def pas(self, y0=-1e9, y1=1e9, x0=-1e9, x1=1e9):
        return (self.Y >= y0) & (self.Y < y1) & (self.X >= x0) & (self.X < x1)

    def luk(self, x, y, rx, ry, od, do, n=24):  # punkty łuku (stopnie, 0 = prawo patrzącego, 90 = góra)
        return [(x + rx * math.cos(math.radians(od + (do - od) * i / n)), y + ry * math.sin(math.radians(od + (do - od) * i / n))) for i in range(n + 1)]

    def prostokaty(self, a=None):  # → (x0, x1, y0, y1, barwa) w kostkach patrzącego
        for i, i1, j, j1, b in prostokaty(self.a if a is None else a):
            yield self.x0 + i * self.px, self.x0 + i1 * self.px, self.y1 - j1 * self.px, self.y1 - j * self.px, self.barwy[b]


KS = [(1, .5), (.5, 1), (-.5, 1), (-1, .5), (-1, -.5), (-.5, -1), (.5, -1), (1, -.5)]  # ścięty prostokąt: przekrój dla rura(…, ksztalt=KS)


def kokarda(m, k, s, r, barwa, ciemna, kropki=None, kat=0, wstazki=True):
    """kokarda w kości k: środek supła s, r = połowa rozpiętości (w kostkach); dwie pulchne pętle (osobna warstwa k@petle), supeł, wstążki; kat: przechył"""
    x0, y0, z0 = s
    m.warstwa(k + "@petle")
    for q in (-1, 1):
        m.sciete(k + "@petle", barwa, [(y0 + r * y, r * w, r * g, r * c, x0 + q * r * x, z0) for y, w, g, c, x in ((-.46, .14, .09, .05, .71), (-.34, .31, .16, .11, .63), (-.11, .47, .20, .14, .53), (.11, .47, .20, .14, .53), (.32, .32, .16, .11, .63), (.45, .15, .09, .05, .72))])
        if wstazki:
            m.rura(k, ciemna, [(x0 + q * r * .06, y0 - r * .05, z0 - r * .04), (x0 + q * r * .25, y0 - r * .34, z0 - r * .2), (x0 + q * r * .36, y0 - r * .62, z0 - r * .38)], [(r * .10, r * .05), (r * .14, r * .05), (r * .16, r * .04)], ksztalt=KS, gora=(1, 0, 0))
    if kropki:
        p = Plotno(max(.125, round(r / 40 * 8) / 8), -x0 - math.ceil(r * 1.1), -x0 + math.ceil(r * 1.1), math.floor(y0 - r * .6), math.ceil(y0 + r * .6))
        for x, y in ((.36, .0), (.69, .24), (.71, -.23), (.91, .0)):
            for q in (-1, 1):
                p.maluj(kropki, p.el(-x0 + q * r * x, y0 + r * y, r * .092, r * .092))
        m.naklej(k + "@petle", p, z0, na=k + "@petle")
    m.sciete(k, ciemna, [(y0 - r * .25, r * .13, r * .15, r * .06, x0, z0 - r * .04), (y0 - r * .15, r * .2, r * .24, r * .1, x0, z0 - r * .04), (y0 + r * .15, r * .2, r * .24, r * .1, x0, z0 - r * .04), (y0 + r * .25, r * .13, r * .15, r * .06, x0, z0 - r * .04)])
    if kat:
        m.obroc(k, (0, 0, kat), s).obroc(k + "@petle", (0, 0, kat), s)
    return m


class Aktor(Woksele):
    def __init__(self, krok, wierzch=-.7, spod=1.2, brzeg=0, bok=.25):
        super().__init__(krok, wierzch, spod, brzeg)
        self.c_bok, self.w, self.wiel, self.obr, self.pam, self.fas = bok, {}, {}, {}, {}, {}

    # ------------------------------------------------------------ kości i warstwy
    def kosc(self, n, rodzic="", staw=(0, 0, 0), neon=False, stale=False):
        super().kosc(n, rodzic, staw, neon, stale)
        self.w[n], self.wiel[n] = (n, self.krok), []
        return self

    def warstwa(self, n, krok=None, neon=False):
        self.pola[n], self.sciany[n], self.wiel[n] = {}, {}, []
        self.w[n] = (n.split("@")[0], krok or self.krok)
        if neon:
            self.neon.add(n)
        return self

    def pary(self, *lista):
        """("Skrz#1", "Tulow", (.5, 1, 0)) → SkrzL1 (−X) i SkrzP1 (+X); # także w rodzicu"""
        for n, r, s in lista:
            for z, q in ((-1, "L"), (1, "P")):
                self.kosc(n.replace("#", q), r.replace("#", q), (z * s[0], s[1], s[2]))
        return self

    def profil(self, k, barwa, warstwy, wyk=4.0):
        """bryła z plastrów: (y0, y1, pół szerokości, pół głębokości[, x, z środka]) w kostkach, przekrój to zaokrąglony kwadrat; barwa: jedna albo funkcja(x, y, z)"""
        for y0, y1, rx, rz, *s in warstwy:
            x0, z0 = s or (0, 0)
            for x in range(math.floor(x0 - rx), math.ceil(x0 + rx)):
                for z in range(math.floor(z0 - rz), math.ceil(z0 + rz)):
                    if abs((x + .5 - x0) / rx) ** wyk + abs((z + .5 - z0) / rz) ** wyk <= 1:
                        for y in range(y0, y1):
                            b = barwa(x + .5, y + .5, z + .5) if callable(barwa) else barwa
                            if b is not None:
                                self.pola[k][x, y, z] = b
        return self

    # ------------------------------------------------------------ bryły ze ściętymi rogami i rury
    def _tonuj(self, k, barwa, n):  # cieniowanie z woksele.py rozłożone płynnie na skośne ściany
        if k in self.neon:
            return ton(barwa, 0)
        return ton(barwa, (self.c_wierzch if n[1] > 0 else -self.c_spod) * n[1] * .8 + self.c_bok * abs(n[0]))

    def sciana(self, k, pkt, barwa, px=.5, n=None):
        """płaska wypukła ściana; barwa: jedna albo funkcja(x, y, z) → barwa (None: dziura), wtedy ściana dzieli się na piksele px i skleja w prostokąty"""
        P = np.array(pkt, float)
        m = np.zeros(3)
        for i in range(1, len(P) - 1):
            m += np.cross(P[i] - P[0], P[i + 1] - P[0])
        if np.linalg.norm(m) < 1e-9:
            return self
        m /= np.linalg.norm(m)
        if n is not None and m @ np.array(n, float) < 0:
            P, m = P[::-1], -m
        if not callable(barwa):
            self.wiel[k].append(([tuple(q) for q in P], tuple(m), self._tonuj(k, barwa, m)))
            return self
        u = np.array([1.0, 0, 0]) if abs(m[1]) > .99 else np.cross([0, 1.0, 0], m)
        u /= np.linalg.norm(u)
        v = np.cross(m, u)
        S, T, d = P @ u, P @ v, P[0] @ m
        i0, i1, j0, j1 = math.floor(S.min() / px + 1e-6), math.ceil(S.max() / px - 1e-6), math.floor(T.min() / px + 1e-6), math.ceil(T.max() / px - 1e-6)
        W = np.stack([S, T], 1)
        barwy, a = [None], np.zeros((j1 - j0, i1 - i0), int)
        for j in range(j0, j1):
            for i in range(i0, i1):
                b = barwa(*(u * (i + .5) * px + v * (j + .5) * px + m * d))
                if b is None:
                    continue
                if b not in barwy:
                    barwy.append(b)
                a[j - j0, i - i0] = barwy.index(b)
        for q0, q1, r0, r1, b in prostokaty(a):
            w = przytnij([((i0 + q0) * px, (j0 + r0) * px), ((i0 + q1) * px, (j0 + r0) * px), ((i0 + q1) * px, (j0 + r1) * px), ((i0 + q0) * px, (j0 + r1) * px)], W)
            if w:
                self.wiel[k].append(([tuple(u * x + v * y + m * d) for x, y in w], tuple(m), self._tonuj(k, barwy[b], m)))
        return self

    def sciete(self, k, barwa, przekroje, px=.5, wieka="gd", wewn=False):
        """bryła z przekrojów od dołu: (y, pół szerokości, pół głębokości, ścięcie rogu[, x, z środka]) w kostkach; każda ściana jest płaska. wieka: które końce zamknąć. wewn: strona wewnętrzna (kołnierz, rękaw)"""
        zn = -1 if wewn else 1
        R = []
        for y, rx, rz, c, *s in przekroje:
            x0, z0 = s or (0, 0)
            c = min(c, rx - .01, rz - .01)
            R.append([(x0 + x, y, z0 + z) for x, z in ((-rx + c, -rz), (-rx, -rz + c), (-rx, rz - c), (-rx + c, rz), (rx - c, rz), (rx, rz - c), (rx, -rz + c), (rx - c, -rz))])
        kier = ((0, 0, -1), (-1, 0, -1), (-1, 0, 0), (-1, 0, 1), (0, 0, 1), (1, 0, 1), (1, 0, 0), (1, 0, -1))
        for A, B in zip(R, R[1:]):
            for i in range(8):
                j = (i + 7) % 8  # ściana między rogiem i−1 a i: 0 = przód, 1 = róg −X przód, 2 = bok −X …
                q = [A[j], A[i], B[i], B[j]]
                self.sciana(k, q, barwa, px, tuple(zn * w for w in kier[i]))
                if not wewn:
                    self.fas.setdefault(k, []).append((np.array(q, float), kier[i]))
        if "d" in wieka:
            self.sciana(k, R[0], barwa, px, (0, -1, 0))
        if "g" in wieka:
            self.sciana(k, R[-1], barwa, px, (0, 1, 0))
        return self

    @staticmethod
    def na_bryle(bryla, pas):
        """przekroje dla sciete: pas na bryle o przekrojach `bryla`; pas: [(y, o ile wystaje) …]. Brzegi prowadź pod 45° aż pod powierzchnię (−.05): cienka płaska półka daje przerywaną kreskę"""
        B = sorted(tuple(q[:4]) + tuple(q[4:] or (0, 0)) for q in bryla)
        w = []
        for y, d in pas:
            rx, rz, c, x, z = (float(np.interp(y, [b[0] for b in B], [b[i] for b in B])) for i in range(1, 6))
            w.append((y, rx + d, rz + d, c + d * .586, x, z))
        return w

    @staticmethod
    def przod(bryla, x, y):  # z przedniej ściany bryły ze sciete w punkcie (x, y): brwi, zamki i ozdoby idą po niej
        rx, rz, c, x0, z0 = (float(np.interp(y, [b[0] for b in sorted(bryla)], [(tuple(b) + (0, 0))[i] for b in sorted(bryla)])) for i in range(1, 6))
        return z0 - rz + max(0, abs(x - x0) - (rx - c))

    def opaska(self, k, barwa, bryla, y0, y1, gr=.5, px=.5):
        """pas wokół bryły od y0 do y1, wystaje o gr"""
        srod = [(q[0], gr) for q in sorted(bryla) if y0 + gr < q[0] < y1 - gr]
        return self.sciete(k, barwa, self.na_bryle(bryla, [(y0, -.05), (y0 + gr, gr), *srod, (y1 - gr, gr), (y1, -.05)]), px)

    def obrotowa(self, k, barwa, profil, boki=16, faza=None, wieka="gd", x=0, z=0):
        """bryła toczona wokół pionu: profil od dołu (y, promień); barwa: jedna albo funkcja(numer ściany w kole, numer pasa)"""
        f = 180 / boki if faza is None else faza
        kol = lambda y, r: [np.array([x + r * math.sin(math.radians(f + 360 * i / boki)), y, z - r * math.cos(math.radians(f + 360 * i / boki))]) for i in range(boki)]
        R = [kol(y, r) for y, r in profil]
        for j, (A, B) in enumerate(zip(R, R[1:])):
            for i in range(boki):
                q = [A[i], A[(i + 1) % boki], B[(i + 1) % boki], B[i]]
                w = bez_powtorek(q)
                if len(w) < 3:
                    continue
                n = np.mean(q, 0) - np.array([x, np.mean(q, 0)[1], z]) + np.array([0, 1e-6, 0])
                if np.linalg.norm(n) < .01 or abs(profil[j][0] - profil[j + 1][0]) < 1e-6:  # poziomy pierścień: w górę, gdy zwęża się idąc w górę profilu
                    n = np.array([0, 1.0 if profil[j + 1][1] < profil[j][1] else -1.0, 0])
                self.sciana(k, w, barwa(i, j) if callable(barwa) else barwa, n=n)
                self.fas.setdefault(k, []).append((np.array(q, float), tuple(n)))
        b = lambda j: barwa(0, j) if callable(barwa) else barwa
        if "d" in wieka and profil[0][1] > .05:
            self.sciana(k, R[0], b(0), n=(0, -1, 0))
        if "g" in wieka and profil[-1][1] > .05:
            self.sciana(k, R[-1], b(len(R) - 2), n=(0, 1, 0))
        return self

    def rura(self, k, barwa, pkt, r, boki=4, obrot=45, zamknij=False, gora=None, ksztalt=None, wieka=True):
        """graniastosłup po łamanej 3D. r: promień, lista promieni albo pary (w stronę `gora`, w bok); ksztalt: własny przekrój [(u, v) …] o promieniu 1"""
        P = [np.array(p, float) for p in pkt]
        n = len(P)
        if ksztalt is None:
            ksztalt = [(math.cos(math.radians(obrot + 360 * i / boki)), math.sin(math.radians(obrot + 360 * i / boki))) for i in range(boki)]
        r = [q if isinstance(q, (tuple, list)) else (q, q) for q in (r if isinstance(r, list) else [r] * n)]
        kier = []
        for i in range(n):
            a = P[(i + 1) % n] - P[i] if zamknij or i < n - 1 else P[i] - P[i - 1]
            b = P[i] - P[i - 1] if zamknij or i > 0 else a
            t = a / np.linalg.norm(a) + b / np.linalg.norm(b)
            kier.append(t / np.linalg.norm(t))
        g = np.array(gora if gora is not None else (0, 0, -1) if abs(kier[0][2]) < .9 else (0, 1, 0), float)
        R = []
        for i in range(n):
            t = kier[i]
            g = g - t * (g @ t)
            g /= np.linalg.norm(g)
            b = np.cross(t, g)
            R.append([P[i] + g * u * r[i][0] + b * v * r[i][1] for u, v in ksztalt])
        m = len(ksztalt)
        for i in range(n if zamknij else n - 1):
            A, B = R[i], R[(i + 1) % n]
            for j in range(m):
                q = [A[j], A[(j + 1) % m], B[(j + 1) % m], B[j]]
                sr = np.mean(q, 0) - (P[i] + P[(i + 1) % n]) / 2
                b = barwa(i, j) if callable(barwa) else barwa
                for w in ((q,) if plaskie(q) else ((q[0], q[1], q[2]), (q[0], q[2], q[3]))):
                    w = bez_powtorek(w)
                    if len(w) > 2:
                        self.sciana(k, w, b, n=sr)
        if wieka and not zamknij:
            self.sciana(k, bez_powtorek(R[0]), barwa(0, 0) if callable(barwa) else barwa, n=-kier[0])
            self.sciana(k, bez_powtorek(R[-1]), barwa(n - 2, 0) if callable(barwa) else barwa, n=kier[-1])
        return self

    # ------------------------------------------------------------ bryły spoza siatki kostek
    def _ton(self, k, barwa, d):
        if k in self.neon:
            return ton(barwa, 0)
        return ton(barwa, self.c_wierzch if d[1] > .5 else self.c_spod if d[1] < -.5 else self.c_bok if abs(d[0]) > .5 else 0)

    def wielokat(self, k, punkty, barwa, normalna=None):
        """punkty przeciwnie do zegara patrząc z zewnątrz; barwa bez cieniowania"""
        p = [np.array(q, float) for q in punkty]
        n = np.cross(p[1] - p[0], p[2] - p[0])
        for i in range(2, len(p) - 1):
            n = n + np.cross(p[i] - p[0], p[i + 1] - p[0])
        n = n / np.linalg.norm(n)
        if normalna is not None and n @ np.array(normalna) < 0:
            p, n = p[::-1], -n
        self.wiel[k].append(([tuple(q) for q in p], tuple(n), barwa))
        return self

    def klocek(self, k, barwa, x0, x1, y0, y1, z0, z1, bez=""):
        return self.kloc(k, barwa, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), bez=bez)

    def kloc(self, k, barwa, s, wym, obr=(0, 0, 0), bez="", inne=None):
        """inne: {"g": barwa}: inna barwa wybranych ścianek"""
        R, h = macierz(*obr), [q / 2 for q in wym]
        for zn, d in STRONY.items():
            if zn in bez:
                continue
            o = next(i for i in range(3) if d[i])
            u, v = [q for q in range(3) if q != o]
            rogi = []
            for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                r = np.zeros(3)
                r[o], r[u], r[v] = d[o] * h[o], p * h[u], q * h[v]
                rogi.append(R @ r + s)
            n = R @ np.array(d, float)
            self.wielokat(k, rogi, self._ton(k, (inne or {}).get(zn, barwa), n), n)
        return self

    def plyta(self, k, barwa, pkt, z0, z1, bez="", brzeg=None):
        """wypukły wielokąt (x, y) wyciągnięty od z0 do z1; bez: "f", "t", "b" (boki)"""
        for z, d, zn in ((z0, (0, 0, -1), "f"), (z1, (0, 0, 1), "t")):
            if zn not in bez:
                self.wielokat(k, [(x, y, z) for x, y in pkt], self._ton(k, barwa, d), d)
        if "b" not in bez:
            c = np.mean(np.array(pkt), 0)
            for (x0, y0), (x1, y1) in zip(pkt, pkt[1:] + pkt[:1]):
                n = np.array([y1 - y0, x0 - x1, 0.0])
                if n[:2] @ (np.array([(x0 + x1) / 2, (y0 + y1) / 2]) - c) < 0:
                    n = -n
                self.wielokat(k, [(x0, y0, z0), (x1, y1, z0), (x1, y1, z1), (x0, y0, z1)], self._ton(k, brzeg or barwa, n / np.linalg.norm(n)), n)
        return self

    def obroc(self, k, obr, os_):
        """obraca całą warstwę wokół punktu os_ (w kostkach tej warstwy); kolejne wywołania składają się"""
        self.obr.setdefault(k, []).append((macierz(*obr), np.array(os_, float) * self.w[k][1]))
        self.pam.pop(k, None)
        return self

    def odbij(self, *warstwy):
        """kopia w lustrze X razem z bryłami: SkrzL1 → SkrzP1 (także po „@”)"""
        for z in warstwy:
            c, r = (z.split("@") + [None])[:2]
            i = c.index("L", 1) if "L" in c[1:] else 0
            do = c[:i] + "P" + c[i + 1:] + ("@" + r if r else "")
            if do not in self.pola:
                self.warstwa(do, self.w[z][1], z in self.neon)
            self.lustro(z, do)
            self.wiel[do] += [([(-x, y, q) for x, y, q in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in self.wiel[z]]
            S = np.diag([-1.0, 1, 1])
            if z in self.obr:
                self.obr[do] = [(S @ R @ S, S @ o) for R, o in self.obr[z]]
        return self

    # ------------------------------------------------------------ obrazek na ściance
    def _przod(self, k):  # (x, y) kostki → najbliższe widzowi z
        w = {}
        for x, y, z in self.pola[k]:
            w[x, y] = min(z, w.get((x, y), 1e9))
        return w

    def naklej(self, k, p, z, na=None, odsun=.12, gr=0):
        """z i odsun w kostkach warstwy k. na: warstwa z tą samą kostką, po której schodkach idzie obrazek. gr: grubość płytki (boki w barwie obrazka)"""
        if na and na in self.fas:
            sc = []
            for P, n in self.fas[na]:
                m = np.cross(P[1] - P[0], P[2] - P[0])
                if np.linalg.norm(m) < 1e-9:
                    m = np.cross(P[2] - P[0], P[3] - P[0])
                m /= np.linalg.norm(m) * (1 if m @ np.array(n, float) > 0 else -1)
                if m[2] < -.2:
                    sc.append((P, m))
            for x0, x1, y0, y1, b in p.prostokaty():
                for P, m in sc:
                    if P[:, 0].min() >= -x0 or P[:, 0].max() <= -x1 or P[:, 1].min() >= y1 or P[:, 1].max() <= y0:
                        continue
                    w = przytnij([(-x1, y0), (-x0, y0), (-x0, y1), (-x1, y1)], P[:, :2])
                    if w:
                        self.wielokat(k, [(x, y, P[0, 2] - ((x - P[0, 0]) * m[0] + (y - P[0, 1]) * m[1]) / m[2] - odsun) for x, y in w], b, m)
            return self
        if na:
            zs = self._przod(na)
            kl = np.zeros((p.w, p.n), int)
            for j in range(p.w):
                for i in range(p.n):
                    kl[j, i] = zs.get((math.floor(-p.X[j, i]), math.floor(p.Y[j, i])), z)
            for q in np.unique(kl):
                for x0, x1, y0, y1, b in p.prostokaty(np.where(kl == q, p.a, 0)):
                    self.wielokat(k, [(-x0, y0, q - odsun), (-x1, y0, q - odsun), (-x1, y1, q - odsun), (-x0, y1, q - odsun)], b, (0, 0, -1))
            for j in range(p.w):  # boki schodków głowy między pikselami o różnej głębokości
                for i in range(p.n - 1):
                    a, b = kl[j, i], kl[j, i + 1]
                    if a != b:
                        t, s = (i, -1) if a < b else (i + 1, 1)  # bliższy piksel daje barwę; ścianka patrzy w stronę dalszego
                        if p.a[j, t]:
                            x = -(p.x0 + (i + 1) * p.px) + s * odsun
                            y1 = p.y1 - j * p.px
                            self.wielokat(k, [(x, y1 - p.px, min(a, b) - odsun), (x, y1 - p.px, max(a, b)), (x, y1, max(a, b)), (x, y1, min(a, b) - odsun)], p.barwy[p.a[j, t]], (s, 0, 0))
            return self
        for x0, x1, y0, y1, b in p.prostokaty():
            self.wielokat(k, [(-x0, y0, z - odsun - gr), (-x1, y0, z - odsun - gr), (-x1, y1, z - odsun - gr), (-x0, y1, z - odsun - gr)], b, (0, 0, -1))
        if gr:
            q = np.pad(p.a, 1)
            for (dj, di), n in (((0, -1), (1, 0, 0)), ((0, 1), (-1, 0, 0)), ((-1, 0), (0, 1, 0)), ((1, 0), (0, -1, 0))):
                br = np.where(np.roll(q, (-dj, -di), (0, 1))[1:-1, 1:-1] == 0, p.a, 0)
                for x0, x1, y0, y1, b in p.prostokaty(br) if di else p.prostokaty(br):
                    zz = (z - odsun - gr, z)
                    b = self._ton(k, b, n)
                    if di:
                        for x in (np.arange(round((x1 - x0) / p.px)) * p.px + x0):
                            g = -(x if di < 0 else x + p.px)
                            self.wielokat(k, [(g, y0, zz[0]), (g, y1, zz[0]), (g, y1, zz[1]), (g, y0, zz[1])], b, n)
                    else:
                        for y in (np.arange(round((y1 - y0) / p.px)) * p.px + y0):
                            g = y + p.px if dj < 0 else y
                            self.wielokat(k, [(-x0, g, zz[0]), (-x1, g, zz[0]), (-x1, g, zz[1]), (-x0, g, zz[1])], b, n)
        return self

    # ------------------------------------------------------------ wynik
    def scianki(self, k):
        """→ lista (punkty w studach, normalna, "RRGGBB") jednej warstwy"""
        if k in self.pam:
            return self.pam[k]
        kr = self.w[k][1]
        w = [(r, d, ton(b, self.c_bok) if d[0] and k not in self.neon else b) for r, d, b in super().czworokaty(k)] + self.wiel[k]
        w = [(np.array(r, float) * kr, np.array(d, float), b) for r, d, b in w]
        for R, o in self.obr.get(k, ()):
            w = [((r - o) @ R.T + o, R @ d, b) for r, d, b in w]
        self.pam[k] = w
        return w

    def zapisz(self, id_, wys=None, plik=None, skad="swiat/film_anime/obsada", kod=None):
        self.pam = {}
        staw = {n: np.array(s, float) for n, _, s in self.kosci}
        kol = {n: i for i, (n, _, _) in enumerate(self.kosci)}
        war = sorted((k for k in self.w if self.scianki(k)), key=lambda k: kol[self.w[k][0]])
        P = np.concatenate([r for k in war for r, _, _ in self.scianki(k)])
        zakres = max(np.abs(r - staw[self.w[k][0]]).max() for k in war for r, _, _ in self.scianki(k)) + .01
        siatki, tr = [], 0
        for k in war:
            n = self.w[k][0]
            cz = [[], [], 0]
            paczki = [cz]
            sc = self.scianki(k)
            for (r, t), (_, d, b) in zip(zszyj([np.round((r - staw[n] + zakres) / (2 * zakres) * 8099).astype(int) for r, _, _ in sc]), sc):
                if not t:
                    continue
                if cz[2] + len(r) > 8000:  # numer wierzchołka ma dwa znaki (do 8100)
                    cz = [[], [], 0]
                    paczki.append(cz)
                zn = "".join(_znak(int(round((x + 1) * 44.5))) for x in d) + "".join(_znak(int(round(x / 255 * 89))) for x in _rgb(b))
                cz[0] += ["".join(_znak(c // 90) + _znak(c % 90) for c in q) + zn for q in r]
                cz[1] += ["".join(_znak((cz[2] + j) // 90) + _znak((cz[2] + j) % 90) for j in q) for q in t]
                tr += len(t)
                cz[2] += len(r)
            for v, t, _ in paczki:
                siatki.append("\t\t{ kosc = \"%s\", %s%sv = [[%s]], t = [[%s]] }," % (n, "neon = true, " if k in self.neon else "", "stale = true, " if n in self.stale else "", "".join(v), "".join(t)))
        wys = wys or P[:, 1].max()
        w = ["-- Wygenerowane przez %s/%s.py (Aktor z klocki.py). Trójkątów: %d. Nie poprawiaj ręcznie." % (skad, kod or id_, tr),
             "-- Format jak zrodla/wspolne/Zwierzaki/Dane (czyta go Siatka.luau); jedna kość może mieć kilka siatek (druga świeci albo jest z drobniejszych kostek).",
             "return {", "\tid = \"%s\", wys = %.3f, r = %.3f, zakres = %.5g, trojkaty = %d, krok = %.4g," % (id_, wys, np.hypot(P[:, 0], P[:, 2]).max() * .8, zakres, tr, self.krok), "\tkosci = {"]
        w += ["\t\t{ \"%s\", \"%s\", %.4f, %.4f, %.4f }," % ((n, r) + tuple(s)) for n, r, s in self.kosci]
        w += ["\t},", "\tsiatki = {"] + siatki + ["\t},", "}", ""]
        plik = plik or os.path.join(TU, id_ + ".luau")
        open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(w))
        print("%s: wys %.2f, szer %.2f, głęb %.2f, kości %d, siatek %d, trójkątów %d" % (id_, P[:, 1].max(), np.ptp(P[:, 0]), np.ptp(P[:, 2]), len(self.kosci), len(siatki), tr))
        return self
