# -*- coding: utf-8 -*-
"""Wspólne dla obsady odcinka 5: wszystko z pomoc4.py (odcinek 4), cyfry 3 i 7, barwy kosmicznej drużyny i zapis do odc5/obsada.
Nowe modele mają przedrostek kos_, bo model filmu o nazwie zwierzaka z gry zastąpiłby go wszędzie, także na trybunach.
Podgląd: ODC=5 PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> kos_smok:szok …"""
import os, sys
TU5 = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(TU5)), "odc4", "obsada"))
from pomoc4 import *  # noqa: E402,F401,F403
import math  # noqa: E402
import numpy as np  # noqa: E402
import rekwizyty  # noqa: E402
rekwizyty.NUMER.setdefault("9", "XXXXXX XXXXXX XX..XX XX..XX XXXXXX XXXXXX ....XX XXXXXX XXXXXX")
rekwizyty.NUMER.setdefault("3", "XXXXXX XXXXXX ....XX ....XX .XXXXX ....XX ....XX XXXXXX XXXXXX")
rekwizyty.NUMER.setdefault("7", "XXXXXX XXXXXX ....XX ....XX ...XX. ...XX. ..XX.. ..XX.. ..XX..")
from koszulki import CZERWONA, koszulka_na  # noqa: E402,F401
from klocki import prostokaty  # noqa: E402

KS = [(1, .6), (.6, 1), (-.6, 1), (-1, .6), (-1, -.6), (-.6, -1), (.6, -1), (1, -.6)]  # ścięty prostokąt; z gora=(0, 1, 0) numer 1 to wierzch, 3 spód
KOSMOS = dict(tlo="6243DA", bok="4A32AE", lam="3CE6FF", cyfra="FFF4C8", cien="2A1866")  # koszulka kosmicznej drużyny
WODA, WODA_J, WODA_C, BIALY = "86D2FF", "DDF5FF", "3E9BE8", "FFFFFF"
ZLOTO, ZLOTO_C, ZLOTO_J = "FFCC30", "F0A020", "FFF2A0"


def zapisz5(m, id_, **k):
    """najpierw cały plik obok, potem podmiana jednym ruchem (sceny liczą się w tym samym czasie); OBSADA_PROBA=<folder>: zapis na próbę"""
    plik = os.path.join(os.environ.get("OBSADA_PROBA") or TU5, id_ + ".luau")
    m.zapisz(id_, plik=plik + ".nowy", skad="swiat/film_anime/odc5/obsada", **k)
    os.replace(plik + ".nowy", plik)
    return m


def plytka(m, warstwy, kom, wym, z0, z1, os_=(0, 0), lustro=False):
    """płaskorzeźba z komórek: kom = {(i, j): barwa}, komórka (i, j) zajmuje x = −(i…i+1)·wym[0] + os_[0] (rośnie w stronę L, czyli −X), y = (j…j+1)·wym[1] + os_[1].
    warstwy: nazwa warstwy albo funkcja(i, j) → nazwa (gdy płytka zgina się w stawie). Ścianki boczne tylko na brzegu całości."""
    kt = warstwy if callable(warstwy) else (lambda i, j: warstwy)
    zn = 1 if lustro else -1
    X, Y = (lambda i: zn * i * wym[0] + os_[0]), (lambda j: j * wym[1] + os_[1])
    for k in sorted({kt(*q) for q in kom}):
        moje = {q: b for q, b in kom.items() if kt(*q) == k}
        i0, i1 = min(q[0] for q in moje), max(q[0] for q in moje) + 1
        j0, j1 = min(q[1] for q in moje), max(q[1] for q in moje) + 1
        barwy = [None] + sorted(set(moje.values()))
        a = np.zeros((j1 - j0, i1 - i0), int)
        for (i, j), b in moje.items():
            a[j - j0, i - i0] = barwy.index(b)
        for q0, q1, r0, r1, b in prostokaty(a):
            for z, n in ((z0, -1), (z1, 1)):
                m.sciana(k, [(X(i0 + q0), Y(j0 + r0), z), (X(i0 + q1), Y(j0 + r0), z), (X(i0 + q1), Y(j0 + r1), z), (X(i0 + q0), Y(j0 + r1), z)], barwy[b], n=(0, 0, n))
        for (i, j), b in moje.items():
            for (di, dj), pk, n in (((-1, 0), ((i, j), (i, j + 1)), (-zn, 0, 0)), ((1, 0), ((i + 1, j), (i + 1, j + 1)), (zn, 0, 0)), ((0, -1), ((i, j), (i + 1, j)), (0, -1, 0)), ((0, 1), ((i, j + 1), (i + 1, j + 1)), (0, 1, 0))):
                if (i + di, j + dj) not in kom:
                    (ia, ja), (ib, jb) = pk
                    m.sciana(k, [(X(ia), Y(ja), z0), (X(ib), Y(jb), z0), (X(ib), Y(jb), z1), (X(ia), Y(ja), z1)], b, n=n)
    return m


def kolo(m, k, barwa, s, r, z, n, boki=24, r0=0.0, od=0, do=None):
    """płaskie koło albo pierścień (r0 > 0) w płaszczyźnie z = const; barwa: jedna albo funkcja(numer kawałka)"""
    f = lambda i, q: (s[0] + q * math.sin(2 * math.pi * i / boki), s[1] + q * math.cos(2 * math.pi * i / boki), z)
    if r0 <= 0 and not callable(barwa):
        return m.sciana(k, [f(i, r) for i in range(boki)], barwa, n=(0, 0, n))
    for i in range(od, boki if do is None else do):
        m.sciana(k, [f(i, r0), f(i, r), f(i + 1, r), f(i + 1, r0)] if r0 > 0 else [f(i, 0), f(i, r), f(i + 1, r)], barwa(i) if callable(barwa) else barwa, n=(0, 0, n))
    return m


def walec_z(m, k, barwa, s, r, z0, z1, boki=24, przod=None, tyl=None, r0=0.0):
    """krążek o osi Z (tarcza, pokrywa, obręcz): bok w barwie `barwa`, wieka w `przod` i `tyl` (domyślnie to samo); r0 > 0: obręcz z dziurą"""
    b = barwa if callable(barwa) else (lambda i: barwa)
    p = lambda i, q, z: (s[0] + q * math.sin(2 * math.pi * i / boki), s[1] + q * math.cos(2 * math.pi * i / boki), z)
    for i in range(boki):
        n = np.array(p(i + .5, 1, 0)) - np.array(p(i + .5, 0, 0))
        m.sciana(k, [p(i, r, z0), p(i + 1, r, z0), p(i + 1, r, z1), p(i, r, z1)], b(i), n=n)
        if r0 > 0:
            m.sciana(k, [p(i, r0, z0), p(i + 1, r0, z0), p(i + 1, r0, z1), p(i, r0, z1)], b(i), n=-n)
    kolo(m, k, przod or barwa, s, r, z0, -1, boki, r0)
    kolo(m, k, tyl or barwa, s, r, z1, 1, boki, r0)
    return m


def rzesa(p, pkt, gr, barwa):
    """łuk zamkniętego oka: gruby w środku, cienki na końcach"""
    n = len(pkt) - 1
    return p.maluj(barwa, p.lin(pkt, [gr * (.45 + .75 * math.sin(math.pi * i / n)) for i in range(n + 1)]))


def gwiazda4(m, k, s, r, n, gora=(0, 1, 0), gr=.9, barwy=(ZLOTO, ZLOTO_C)):
    """gwiazdka o czterech ostrych końcach (iskra); s: środek, r: promień, n: normalna na zewnątrz. Zwykły plus z gry w powiększeniu wyglądał jak krzyż"""
    n = np.array(n, float)
    n /= np.linalg.norm(n)
    v = np.array(gora, float)
    v -= n * (v @ n)
    v /= np.linalg.norm(v)
    u, s, g = np.cross(v, n), np.array(s, float), n * gr / 2
    P = [s + (u * math.sin(math.pi * i / 4) + v * math.cos(math.pi * i / 4)) * (r * .46 if i % 2 else r) for i in range(8)]
    for a, b in zip(P, P[1:] + P[:1]):
        m.sciana(k, [s + g * 1.9, a + g, b + g], barwy[0], n=n)
        m.sciana(k, [a + g, b + g, b - g, a - g], barwy[1], n=(a + b) / 2 - s)
    return m
