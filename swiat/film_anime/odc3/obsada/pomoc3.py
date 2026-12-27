# -*- coding: utf-8 -*-
"""Wspólne dla obsady odcinka 3: klocki.py (../../obsada), dodatki pomoc2.py (../../odc2/obsada) i zapis do odc3/obsada.
Generatory: urzednik.py (urzednik, urzednik_kosmos, mandarynka), dziewiatka.py, druzyna.py (znani aktorzy z nowymi minami i koszulkami), koszulki.py (nakładki kotka), rekwizyty.py, buzia_kota.py; wszystkie naraz: zrob.py [nazwa …] [--sprawdz]
Podgląd: ODC=3 PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> urzednik:miekka … (opis w tamtym pliku)"""
import os, sys
TU3 = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(TU3)), "odc2", "obsada"))
from pomoc2 import *  # noqa: E402,F401,F403
import math  # noqa: E402


def zapisz3(m, id_, **k):
    """najpierw cały plik obok, potem podmiana jednym ruchem, bo sceny liczą się w tym samym czasie; OBSADA_PROBA=<folder>: zapis na próbę, bez ruszania gotowych modeli"""
    plik = os.path.join(os.environ.get("OBSADA_PROBA") or TU3, id_ + ".luau")
    m.zapisz(id_, plik=plik + ".nowy", skad="swiat/film_anime/odc3/obsada", **k)
    os.replace(plik + ".nowy", plik)
    return m


def przekroj(bryla, y, gr=0.0):
    """bryła ze sciete na wysokości y → (pół szerokości, pół głębokości, ścięcie, cx, cz) powiększone o gr"""
    q = [tuple(b) + (0,) * (6 - len(b)) for b in bryla]
    y = min(max(y, q[0][0]), q[-1][0])
    for a, b in zip(q, q[1:]):
        if a[0] <= y <= b[0]:
            f = (y - a[0]) / ((b[0] - a[0]) or 1)
            w, d, s, cx, cz = (a[i] + (b[i] - a[i]) * f for i in range(1, 6))
            return w + gr, d + gr, s + gr * .41, cx, cz


def plaszcz(m, k, barwa, bryla, poziomy, gr, od, do, spod=None, grub=.35):
    """kawałek ubrania na bryle: poziomy [y…] od dołu, od i do: funkcje y → miejsce na obwodzie (0 przód pośrodku, 1 przednie ścięcie, 2 bok z przodu, 3 bok z tyłu, 4 tylne ścięcie, 5 tył pośrodku; minus = strona L, czyli −X, plus = strona P)"""
    def punkty(y):
        w, d, s, cx, cz = przekroj(bryla, y, gr)
        P = [(0, -d), (w - s, -d), (w, -(d - s)), (w, d - s), (w - s, d), (0, d)]
        a, b = od(y), do(y)
        t = sorted({a, b} | {float(i) for i in range(-5, 6) if a < i < b})
        wy = []
        for q in t:
            z, i = (1 if q >= 0 else -1), min(int(abs(q)), 4)
            f = abs(q) - i
            wy.append(np.array([cx + z * (P[i][0] * (1 - f) + P[i + 1][0] * f), y, cz + P[i][1] * (1 - f) + P[i + 1][1] * f]))
        return wy
    W = [punkty(y) for y in poziomy]
    for A, B in zip(W, W[1:]):
        assert len(A) == len(B), "poziomy mają różną liczbę załamań"
        sr = np.array([przekroj(bryla, A[0][1])[3], 0, przekroj(bryla, A[0][1])[4]])
        for i in range(len(A) - 1):
            q = [A[i], A[i + 1], B[i + 1], B[i]]
            c = np.mean(q, 0); n = np.cross(q[1] - q[0], q[3] - q[0])
            if np.linalg.norm(n) < 1e-6:
                n = np.cross(q[2] - q[0], q[3] - q[0])
            n = n / np.linalg.norm(n) * (1 if n @ np.array([c[0] - sr[0], 0, c[2] - sr[2]]) > 0 else -1)
            for r in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):
                m.sciana(k, list(r), barwa(*c) if callable(barwa) else barwa, n=n)
                if spod:
                    m.sciana(k, [v - n * grub for v in r], spod, n=-n)
    if spod:  # brzegi, żeby materiał miał grubość
        do_sr = lambda v: v - np.array([v[0] - 0, 0, v[2] - przekroj(bryla, v[1])[4]]) / max(1e-6, np.hypot(v[0], v[2] - przekroj(bryla, v[1])[4])) * grub
        for A, B in zip(W, W[1:]):
            for i, zn in ((0, -1), (-1, 1)):
                t = (A[i] - A[1 if i == 0 else -2]); t = t / (np.linalg.norm(t) or 1)
                m.sciana(k, [A[i], B[i], do_sr(B[i])], barwa if not callable(barwa) else barwa(*A[i]), n=t).sciana(k, [A[i], do_sr(B[i]), do_sr(A[i])], barwa if not callable(barwa) else barwa(*A[i]), n=t)
        for A, n in ((W[0], (0, -1, 0)), (W[-1], (0, 1, 0))):
            for a, b in zip(A, A[1:]):
                m.sciana(k, [a, b, do_sr(b)], barwa if not callable(barwa) else barwa(*a), n=n).sciana(k, [a, do_sr(b), do_sr(a)], barwa if not callable(barwa) else barwa(*a), n=n)
    return W
