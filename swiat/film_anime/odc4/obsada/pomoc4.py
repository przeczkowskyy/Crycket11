# -*- coding: utf-8 -*-
"""Wspólne dla obsady odcinka 4: wszystko z pomoc3.py (odcinek 3) i zapis do odc4/obsada.
Generatory: dziewiatka4.py (dziewiatka z czerwoną koszulką, dziewiatka_kopia), pisklak4.py, komentator.py, sedzia.py, rzeczy4.py; wszystkie naraz: zrob.py [nazwa …] [--sprawdz]
Podgląd: ODC=4 PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> komentator:krzyk …"""
import os, sys
TU4 = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(TU4)), "odc3", "obsada"))
from pomoc3 import *  # noqa: E402,F401,F403
import numpy as np  # noqa: E402


def zapisz4(m, id_, **k):
    """najpierw cały plik obok, potem podmiana jednym ruchem (sceny liczą się w tym samym czasie); OBSADA_PROBA=<folder>: zapis na próbę"""
    plik = os.path.join(os.environ.get("OBSADA_PROBA") or TU4, id_ + ".luau")
    m.zapisz(id_, plik=plik + ".nowy", skad="swiat/film_anime/odc4/obsada", **k)
    os.replace(plik + ".nowy", plik)
    return m


def zlep(m, kosci, stale=()):
    """nowy Aktor z jak najmniejszej liczby siatek: kosci = [(nazwa, rodzic, [kości starego modelu, które się w nią zlepiają])]; staw bierze się od pierwszej z nich. Kości spoza listy znikają."""
    n = Aktor(m.krok)
    n.c_wierzch, n.c_spod, n.c_bok = m.c_wierzch, m.c_spod, m.c_bok
    staw = {k: s for k, _, s in m.kosci}
    for nazwa, rodzic, stare in kosci:
        n.kosc(nazwa, rodzic, tuple(staw[stare[0]]), stale=nazwa in stale)
        for k in m.w:
            if m.w[k][0] in stare:
                n.wiel[nazwa] += [([tuple(q) for q in np.asarray(r) / m.krok], tuple(d), b) for r, d, b in m.scianki(k)]
    return n
