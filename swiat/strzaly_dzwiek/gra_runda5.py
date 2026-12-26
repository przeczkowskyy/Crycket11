# -*- coding: utf-8 -*-
"""Tory skilli piątej rundy: kiedy co gra. Składa je gra.py do trzeciego nagrania (crycket11_pojedynki3.ogg); dwa pierwsze zostają bez zmian.

Chwile podali autorzy scen w czasie SCENY. `g(x)` przelicza je na czas gry, a w strzale, który po golu gra dłużej (FINAL w StylAtaku.luau), robi to `c = zeg(id, gol)`.
Każdy strzał ma jeden dźwięk, po którym się go poznaje: macka, wiertło, szept, zepsuta gra, gwizd pociągu, składanie robota, wycie i upadek księżyca, galop i słońce,
śpiew wieloryba, cisza i rozkwit, mruczenie kosmicznego kota.
Dołożenie skilla: funkcja `nazwa(gol) → lista zdarzeń`, wpis w STRZELCY albo BRAMKARZE na dole, potem `gra.py nazwa`.
"""
import re

import gra
from gra import G, K, KL, KR, L, LAP, NG, NO, P, SM, U, Z1, Z2, Z3, g, glos, lapa, noga, okrzyk, plansze, radosc, siatka
from gra_nowe import nuty, ogien, rozsyp
from kiedy import nazwa, w

GS, GB = "glos_strzelca_runda5", "glos_bramkarza_runda5"
ATAKI = gra.TU.parents[1] / "zrodla" / "pojedynek" / "Ataki"


def _final(n):
    m = re.search(r"(?m)^\s*FINAL = ([\d.]+)", (ATAKI / n / "StylAtaku.luau").read_text(encoding="utf-8"))
    return float(m.group(1)) if m else 0.0


FINAL = {n: _final(n) for n in ("kraken", "wir", "cien", "pixel", "pociag", "mech", "ksiezyc", "rydwan", "otchlan", "lotos", "geneza")}


def zeg(n, gol):
    """chwila sceny → czas gry dla tego strzału i wyniku"""
    return gra.zegar(FINAL[n]) if gol else g


def bum(t, db, **o):
    """Najcięższe uderzenie w grze: huk, który spada, i ognista łapa; słychać je na telefonie."""
    return [w(t, "syn_upadek", db, **{"od": 0.0, "nad": True, "gora": 0.3, "wyjscie": 0.8, **o}), w(t, "lapa_uderzenie", db - 3, od=0.09, do=1.4, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.7, pan=o.get("pan", 0.0), nad=True)]


def smig(t, db, **o):
    """krótki świst: coś przemyka; najgłośniej równo w chwili t"""
    return w(t + 0.06, "syn_orbita", db, **{"od": 0.30, "do": 0.62, "tempo": 2.0, "koniec": True, "gora": 0.4, "wejscie": 0.02, "wyjscie": 0.05, **o})


# ------------------------------------------------------------------ Shadow Swarm: szept
def cien(gol):
    WY, ZN, PO = (0.88, 1.06, 1.22, 1.36, 1.48), (2.56, 2.64, 2.71, 2.77, 2.82), (3.48, 3.81, 4.07, 4.27, 4.43)
    lista = [okrzyk(5.235, 6.57, plik=GS, t=0.19),
             w(0.04, "syn_szept", -9, od=0.0, do=1.6, tempo=0.9, wejscie=0.15, wyjscie=0.4, pan=0.35, nad=True), w(g(0.56), "br_uderzenie", -5, do=0.5, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=-0.2),
             w(g(0.56), "syn_bzum", -10, tempo=0.8, pan=-0.2), w(g(1.92), "br_klasniecie", -5, do=0.35, tempo=1.1, cieplo=0.8, gora=0.6, wyjscie=0.15, pan=-0.1),
             w(U - 0.02, "syn_szept", -4, od=0.9, do=2.4, slizg=(1.0, 1.9), koniec=True, wejscie=0.3, wyjscie=0.012, pan=-0.1, bez_ciszy=True)]
    lista += nuty([g(x) for x in WY], "tusz_kropla", -9, (0.70, 0.76, 0.84, 0.94, 1.06), 3, wyjscie=0.2) + rozsyp([g(x + 0.26) for x in WY], "syn_dzyn", -14, 2, (0.9, 1.35))
    lista += [smig(g(x), -7 + i, tempo=1.8 + 0.2 * i, pan=0.4 * (-1) ** i) for i, x in enumerate(ZN)]
    lista += [noga(), w(U, "syn_pazur", 1, tempo=0.8, pan=-0.1, nad=True), w(U + 0.08, "syn_szept", 3, od=0.5, do=2.2, wejscie=0.05, wyjscie=0.1, pan=0.0, nad=True), smig(g(3.30), -3, tempo=1.5)]
    # pięć podań, coraz szybciej i wyżej: kopnięcie, świst, błysk
    for i, x in enumerate(PO):
        lista += [w(g(x), "kopniecie", -3 + i, od=0.115, do=0.45, tempo=1.10 + 0.09 * i, cieplo=1.0, gora=1.0, wejscie=0.004, wyjscie=0.1, pan=0.4 * (-1) ** i), smig(g(x) + 0.05, -3 + i, tempo=1.7 + 0.15 * i, pan=-0.4 * (-1) ** i),
                  w(g(x) + 0.01, "syn_dzyn", -11 + i, tempo=0.75 * (1, 1.125, 1.26, 1.5, 1.68)[i], pan=0.4 * (-1) ** i)]
    lista += [w(K - 0.03, "syn_szept", 0, od=1.4, do=2.4, slizg=(1.2, 2.4), koniec=True, wejscie=0.1, wyjscie=0.012, pan=0.1), w(g(4.73), "czas_klik2", -4, do=0.3, tempo=1.3, cieplo=0.4, wyjscie=0.1),
              w(K, "syn_pazur", 2, tempo=0.75, pan=0.05), w(K, "br_uderzenie", 0, do=0.7, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.35, pan=0.05)]
    lista += [w(K + 0.18, "syn_szept", -4, od=0.3, do=2.3, tempo=0.95, wejscie=0.15, wyjscie=0.3, pan=L)]

    def seria(t, db):  # pięciu naraz: seria pięciu uderzeń
        return [w(t + 0.035 * i, "kopniecie", db + 0.6 * i, od=0.115, do=0.4, tempo=1.25 + 0.05 * i, cieplo=1.0, gora=1.0, wejscie=0.004, wyjscie=0.08, pan=L + 0.12 * i) for i in range(5)]
    lista += seria(Z1, -7) + seria(Z2, -6) + seria(Z3, -5)
    if gol:
        lista += [smig(g(10.38 + 0.04 * i), -8, tempo=2.4 - 0.2 * i, wspak=True, pan=0.5 * (-1) ** i) for i in range(5)] + [smig(g(10.65 + 0.03 * i), -5 + i, tempo=1.8 + 0.15 * i, pan=0.5 * (-1) ** i) for i in range(5)]
        lista += seria(KR - 0.14, -3) + [w(KR, "syn_pazur", 3, tempo=0.7, pan=0.1, nad=True), w(KR, "sonic_pekniecie", -1, do=0.8, cieplo=0.9, wyjscie=0.4, pan=0.1), siatka(), w(G, "lapa_uderzenie", 4, od=0.09, do=1.6, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.7, pan=0.2),
                                         w(G + 0.04, "syn_szept", 0, od=0.0, do=1.7, tempo=1.1, wejscie=0.02, wyjscie=0.6, pan=0.2)]
        lista += nuty([g(x) for x in (11.72, 11.87, 11.99, 12.09, 12.17)], "pop", -4, (0.7, 0.8, 0.9, 1.0, 1.15), 2) + [radosc()]
        # cienie też się cieszą: cztery ciche miauknięcia, każde z innej strony
        return lista + [w(NG + 0.42 + 0.09 * i, "miau_b", -12, od=0.55, do=1.3, tempo=t, dol=350, stlum=2600, sala=0.3, wejscie=0.01, wyjscie=0.15, pan=p) for i, (t, p) in enumerate(((1.25, -0.8), (0.9, 0.8), (1.4, -0.4), (1.1, 0.5)))]
    lista += [smig(SM + 0.05 * i, -2 - i, tempo=1.9 - 0.2 * i, pan=(-0.6, 0.6, -0.3, 0.3, 0.0)[i]) for i in range(5)] + [w(SM + 0.02, "syn_szept", -1, od=0.2, do=1.6, slizg=(1.3, 0.6), wejscie=0.02, wyjscie=0.5, pan=0.1)]
    lista += nuty([g(11.58 + 0.06 * i) for i in range(5)], "syn_bonk", -8, (1.3, 1.15, 1.4, 1.05, 1.2), -2, pan=0.2) + [w(g(11.9), "ptaszki", -10, od=0.3, do=1.0, wejscie=0.03, wyjscie=0.2, pan=0.2)]
    return lista + rozsyp([g(12.21 + 0.18 * i) for i in range(5)], "tusz_kropla", -10, -3, (0.9, 0.6), wyjscie=0.2, pan=0.1) + [w(g(12.9), "syn_szept", -15, od=0.2, do=1.2, tempo=0.8, wejscie=0.2, wyjscie=0.6, pan=0.0)]


# ------------------------------------------------------------------ Glitch Break: zepsuta gra
def ramka(wpada, wypada, db, **o):
    """piłka znika w jednej ramce i wypada z drugiej: środek dźwięku trafia w przerwę między nimi"""
    return w((g(wpada) + g(wypada)) / 2 - 0.105, "syn_skok_w_ramke", db, od=0.0, **o)


def pixel(gol):
    lista = [okrzyk(8.055, 9.26, plik=GS, t=0.26, wyjscie=0.05),
             w(0.03, "syn_blip", -12, tempo=0.75), w(g(0.56), "br_klasniecie", -4, do=0.25, tempo=1.3, cieplo=0.8, wyjscie=0.1, pan=-0.2), w(g(0.56), "syn_wlacz", -6, pan=-0.15), w(g(0.60), "syn_zepsute", -10, do=0.3, wyjscie=0.1, pan=0.2)]
    lista += [w(g(0.95) + 0.115 * i, "syn_blip", -10 if i % 2 else -7, tempo=(0.5, 1.0, 0.63, 1.0, 0.75, 1.26)[i % 6], pan=0.3 * (-1) ** i) for i in range(6)] + [w(g(0.95) + 0.23 * i, "karton_pudlo", -9, do=0.12, tempo=1.6, cieplo=0.8, wyjscie=0.04) for i in range(3)]  # rytm w słuchawkach
    lista += [w(g(1.86), "syn_zacina", -8, do=0.22, tempo=1.1, wyjscie=0.04, pan=0.1)] + nuty([g(2.46 + 0.052 * i) for i in range(9)], "syn_blip", -10, (0.5, 0.63, 0.75, 1.0, 1.26, 1.5, 2.0, 2.52, 3.0), 5, pan=-0.1)
    lista += [noga(), w(U, "syn_zepsute", 0, do=0.35, wyjscie=0.15, pan=-0.1, nad=True), w(U, "syn_zacina", -7, od=0.0, do=0.30, tempo=0.8, wyjscie=0.05, pan=0.1)]
    lista += [ramka(3.40, 3.49, 1, pan=-0.4, gora=0.3), ramka(3.76, 3.84, 1, tempo=1.12, pan=0.4), ramka(4.06, 4.13, 2, tempo=1.26, pan=-0.3), ramka(4.30, 4.36, 2, tempo=1.5, pan=0.3)]
    lista += [w(U + 0.10, "syn_orbita", 1, od=0.2, do=0.9, tempo=0.8, gora=0.5, wejscie=0.05, pan=0.0), w(g(4.0), "syn_orbita", 1, od=0.2, do=0.9, tempo=1.1, gora=0.5, wejscie=0.05, pan=0.1)]
    lista += [w(g(x), "wstawka_szklo", -3 + i, do=0.4, tempo=1.3 + 0.12 * i, wyjscie=0.2, pan=0.1) for i, x in enumerate((4.68, 4.85, 4.97))]
    lista += [w(K, "syn_zepsute", 3, wyjscie=0.15, cieplo=0.5, pan=0.05), w(K, "br_uderzenie", 0, do=0.7, tempo=1.0, cieplo=1.0, gora=0.8, wyjscie=0.35, pan=0.05)]
    # siłowanie: obraz zacina się co 0,42 s sceny, a melodia starej gry pnie się do góry
    zac = [5.4 + 0.42 * i for i in range(12)]
    lista += [w(g(x), "syn_zacina", -9 + 0.3 * i, od=0.0, do=0.10 + 0.02 * (i % 3), tempo=0.8 + 0.05 * i, wyjscie=0.02, pan=L) for i, x in enumerate(zac)]
    lista += [w(g(5.61 + 0.21 * i), "syn_blip", -12 + 0.15 * i, tempo=0.5 * (1, 1.5, 2, 1.5, 1.189, 1.782, 2.378, 1.782)[i % 8] * (1 + 0.335 * (i // 8)), pan=L + 0.1 * (-1) ** i) for i in range(23)]
    lista += [w(x, "syn_zepsute", -5 + i, do=0.22, tempo=1.1, cieplo=0.5, wyjscie=0.08, pan=L) for i, x in enumerate((Z1, Z2, Z3))]
    if gol:
        lista += nuty([g(10.48 + 0.045 * i) for i in range(8)], "syn_blip", -10, (0.5, 0.6, 0.71, 0.84, 1.0, 1.19, 1.41, 1.68), 4, pan=0.0)
        lista += [w(KR, "syn_zepsute", 3, tempo=0.75, cieplo=0.6, wyjscie=0.2, pan=0.1, nad=True), w(KR, "wstawka_szklo", 1, tempo=0.8, cieplo=0.6, gora=0.4, pan=0.1), w(KR + 0.06, "syn_zacina", -3, tempo=0.75, do=0.45, wyjscie=0.05, pan=-0.2),
                  siatka(), w(G, "lapa_uderzenie", 4, od=0.09, do=1.5, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.7, pan=0.2), w(G + 0.02, "syn_zepsute", -3, tempo=0.6, cieplo=0.5, wyjscie=0.2, pan=-0.2),
                  w(NG + 0.05, "syn_wlacz", 0, tempo=0.75, pan=0.0, nad=True), w(NG + 0.36, "syn_wlacz", -2, tempo=1.0, pan=0.0, nad=True)]
        return lista + nuty([g(12.18 + 0.085 * i) for i in range(8)], "syn_blip", -8, (2.52, 2.24, 2.0, 1.68, 1.5, 1.26, 1.12, 1.0), -2, pan=0.1) + [w(NG + 0.62, "miau_b", -3, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True), ramka(14.25, 14.40, -6, pan=-0.1)]
    lista += [w(SM, "syn_zepsute", 2, tempo=0.85, cieplo=0.6, wyjscie=0.2, pan=0.1, nad=True), w(SM, "syn_zacina", -3, do=0.35, slizg=(1.0, 0.45), wyjscie=0.05, pan=0.1)]
    lista += [w(g(x), "syn_blad", (-3, -3, -7, -12)[i], tempo=(1.0, 1.12, 0.94, 0.84)[i], pan=(-0.4, 0.4, -0.2, 0.2)[i], nad=True) for i, x in enumerate((11.23, 11.36, 11.49, 11.62))]
    lista += rozsyp([g(x) for x in (11.52, 11.62, 11.72)], "wstawka_szklo", -11, -5, (1.5, 1.7), do=0.3, wyjscie=0.15, pan=0.1)
    return lista + nuty([g(x) for x in (12.41, 12.52, 12.63, 12.74)], "syn_blip", -8, (1.26, 1.0, 0.84, 0.63), -2, pan=0.1) + [w(g(12.95), "syn_wlacz", -9, wspak=True, tempo=1.1, wyjscie=0.05, pan=0.0)]


# ------------------------------------------------------------------ Moonfall Howl: wycie i upadek
def wycie(t, db, **o):
    return w(t, "zwierzeta_cztery", db, **{"od": 0.085, "do": 2.70, "dol": 200, "gora": 0.2, "wejscie": 0.01, "wyjscie": 0.5, "pan": 0.0, **o})


def ksiezyc(gol):
    c = zeg("ksiezyc", gol)
    lista = [okrzyk(15.46, 16.92, plik=GS, t=0.17), w(0.04, "syn_dziura", -9, do=1.7, cieplo=0.5, gora=0.6, wejscie=0.35, wyjscie=0.4, pan=0.2), w(g(0.95), "syn_bzum", -9, tempo=0.85, pan=-0.2),
             wycie(g(1.95), -3, do=1.0, tempo=1.12, wejscie=0.03, wyjscie=0.25, pan=-0.15, nad=True), *rozsyp([g(1.95 + 0.24 * i) for i in range(3)], "syn_plim", -9, 2, (0.55, 0.7)),
             w(g(2.02), "skala_tarcie", -8, do=0.5, tempo=1.6, cieplo=0.8, gora=0.6, wejscie=0.03, wyjscie=0.15, pan=-0.2), w(g(2.88), "sonic_pekniecie", -2, do=0.4, tempo=0.9, cieplo=0.9, wyjscie=0.15, pan=0.3)]
    lista += [noga(), ogien(U, 0, tempo=0.9, pan=-0.1, nad=True), w(U + 0.08, "lapa_kometa", 0, tempo=0.75, cieplo=0.7, gora=0.5, wejscie=0.05, pan=0.0),
              wycie(U + 0.12, 2, do=1.9, tempo=1.0, wejscie=0.05, wyjscie=0.15, sala=0.25, pan=0.0),
              w(K - 0.02, "lawina_sniezna", -1, od=0.1, do=1.7, slizg=(0.7, 1.7), cieplo=0.8, gora=0.3, koniec=True, wejscie=0.5, wyjscie=0.02, pan=0.1)]  # księżyc coraz niżej
    lista += [w(K, "syn_upadek", 2, od=0.0, do=1.2, tempo=1.25, gora=0.3, wyjscie=0.5, pan=0.05), w(K + 0.04, "skala_rozpad", -6, do=1.0, tempo=1.2, cieplo=0.8, wyjscie=0.5, pan=0.1)]
    lista += [wycie(g(5.95), -5, do=2.5, tempo=0.86, sala=0.4, wejscie=0.1, wyjscie=0.6, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (w(x, "skala_klap", -5 + i, do=0.4, tempo=0.95, cieplo=1.0, gora=0.7, wyjscie=0.15, pan=L), w(x + 0.03, "skala_rozpad", -11 + i, od=0.1, do=0.6, tempo=1.4, cieplo=0.7, wyjscie=0.2, pan=L))]
    if gol:
        spada = c(11.68)
        lista += [w(KR - 0.01, "lapa_kometa", -4, slizg=(0.7, 1.7), koniec=True, cieplo=0.7, wejscie=0.2, wyjscie=0.02, pan=0.0, bez_ciszy=True), w(KR, "br_uderzenie", 2, do=0.4, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.15, pan=0.1),
                  w(KR, "sonic_pekniecie", 0, do=0.35, cieplo=0.8, wyjscie=0.15, pan=0.1), w(G, "siatka", 0, od=0.30, do=0.45, wyjscie=0.08, pan=0.25)]
        lista += bum(spada, 9, tempo=0.92, pan=0.1) + [w(spada, "supernowa", 3, do=1.6, tempo=0.7, cieplo=1.0, gora=0.5, wyjscie=0.9, pan=-0.1, nad=True), w(spada, "czas_dzwon", -3, do=1.8, tempo=0.6, wyjscie=1.0, pan=0.2, nad=True),
                                                       w(spada + 0.16, "skala_rozpad", 2, do=2.4, tempo=0.9, cieplo=0.9, gora=0.6, wyjscie=0.9, pan=0.2), w(spada + 0.10, "lawina_sniezna", -4, od=0.7, do=2.6, tempo=0.9, cieplo=0.6, wejscie=0.1, wyjscie=0.9, pan=-0.2)]
        return lista + [wycie(spada + 1.05, -4, do=2.2, tempo=1.0, sala=0.5, wejscie=0.05, wyjscie=0.7, pan=-0.1)]
    lista += [w(SM, "syn_bonk", 1, tempo=0.55, cieplo=0.6, pan=0.15, nad=True), w(SM, "skala_klap", 1, do=0.6, tempo=0.8, cieplo=1.0, gora=0.7, wyjscie=0.2, pan=0.15), wycie(SM + 0.12, -3, do=1.7, slizg=(1.15, 0.6), wejscie=0.03, wyjscie=0.4, pan=0.0)]
    lista += [z for i, x in enumerate((11.96, 12.52, 12.90)) for z in (w(g(x), "skala_klap", (-10, -5, -7)[i], do=0.25, tempo=1.3 + 0.25 * i, cieplo=0.9, gora=0.6, wyjscie=0.1, pan=0.2), w(g(x), "syn_bonk", (-14, -9, -11)[i], tempo=0.9 + 0.2 * i, pan=0.2))]
    return lista + [w(g(14.4), "syn_szklo", -13, od=0.5, do=1.6, slizg=(0.8, 1.5), koniec=True, wejscie=0.3, wyjscie=0.1, pan=0.2), w(g(14.5), "syn_plim", -9, tempo=1.3, sala=0.3, pan=0.2)]


# ------------------------------------------------------------------ Solar Chariot: galop i słońce
def rzenie(t, db, **o):
    return w(t, "rzenie_yeti", db, **{"od": 0.085, "do": 1.28, "dol": 220, "gora": 0.3, "wejscie": 0.01, "wyjscie": 0.2, "pan": 0.0, **o})


def kopyta(t, db, dl=0.35, **o):
    return w(t, "galop", db, **{"od": 1.26, "do": 1.26 + dl, "cieplo": 0.9, "gora": 0.5, "wejscie": 0.005, "wyjscie": 0.08, "pan": 0.0, **o})


def rydwan(gol):
    c = zeg("rydwan", gol)
    lista = [okrzyk(18.075, 19.62, plik=GS, t=0.24, zwarcie=1.05, wyjscie=0.05), w(0.04, "lapa_ogniki", -10, od=0.3, do=1.9, gora=2.0, cieplo=0.5, dol=70, wejscie=0.1, wyjscie=0.4, pan=-0.2),
             w(g(0.45), "skala_tarcie", -11, do=0.8, tempo=1.3, cieplo=0.8, gora=0.6, wejscie=0.05, wyjscie=0.2, pan=-0.1), w(g(1.30), "syn_harfa", -11, tempo=1.2, do=0.9, wyjscie=0.3, pan=-0.1),
             w(U - 0.01, "lapa_kometa", -3, slizg=(0.6, 2.2), koniec=True, cieplo=0.6, gora=0.6, wejscie=0.4, wyjscie=0.012, pan=-0.1, bez_ciszy=True)]
    lista += [noga(), ogien(U, -1, tempo=1.1, pan=-0.1, nad=True), ogien(g(3.26), 3, tempo=0.9, gora=1.2, pan=0.0, nad=True), rzenie(g(3.28), 3, tempo=1.0, pan=0.05, nad=True), w(g(3.56), "br_upadek", -2, tempo=1.1, cieplo=1.0, gora=0.6, pan=0.0)]
    lista += [w(g(3.34), "galop", 4, od=1.24, do=2.92, tempo=1.04, cieplo=1.0, gora=0.6, wejscie=0.02, wyjscie=0.05, pan=0.05), w(g(3.6), "skala_tarcie", -8, od=0.6, do=2.3, tempo=1.4, cieplo=0.8, gora=0.5, wejscie=0.1, wyjscie=0.05, pan=0.05),
              w(K - 0.02, "lapa_kometa", -1, slizg=(0.9, 2.0), koniec=True, cieplo=0.6, gora=0.5, wejscie=0.2, wyjscie=0.02, pan=0.1)]
    lista += [ogien(K, 2, tempo=0.85, pan=0.05), w(K, "br_uderzenie", 0, do=0.8, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), w(K + 0.35, "galop", -8, od=1.24, do=2.9, tempo=0.95, cieplo=0.8, gora=0.4, wejscie=0.1, wyjscie=0.2, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (kopyta(x, -3 + i, 0.30, tempo=0.9, pan=L), ogien(x, -9 + i, do=0.4, tempo=1.3, wyjscie=0.15, pan=L))] + [rzenie(Z2 - 0.05, -5, do=0.7, tempo=1.15, pan=L), w(g(5.9), "lapa_ogniki", -13, od=0.3, do=2.0, gora=2.0, cieplo=0.5, dol=70, wejscie=0.2, wyjscie=0.3, pan=L)]
    if gol:
        lista += [w(KR - 0.01, "lapa_kometa", -4, slizg=(0.8, 1.9), koniec=True, cieplo=0.6, wejscie=0.2, wyjscie=0.02, pan=0.0, bez_ciszy=True), ogien(KR, 1, tempo=1.0, pan=0.1), kopyta(KR, 1, 0.35, pan=0.1), siatka(),
                  w(G, "lapa_uderzenie", 4, od=0.09, do=1.4, cieplo=1.0, gora=0.8, wyjscie=0.6, pan=0.2), rzenie(c(11.36), 0, tempo=1.05, pan=-0.2)]
        # słońce wschodzi: „ta-ta-taaa”, a za trąbkami chór, kocioł i promienie
        lista += [w(c(11.42), "syn_slonce", 5, od=0.0, sala=0.2, wyjscie=0.5, nad=True, pan=0.0), w(c(11.42) + 0.30, "syn_kociol", 1, od=0.0, cieplo=0.4, nad=True), w(c(11.42) + 0.30, "syn_chor_jasny", -3, od=1.42, do=3.9, wyjscie=0.8, nad=True, pan=0.1),
                  w(c(11.62), "syn_harfa", -4, od=0.0, tempo=1.0, wyjscie=0.4, pan=0.2), w(c(11.62) + 0.15, "supernowa", -5, do=1.6, tempo=0.9, cieplo=0.8, wejscie=0.05, wyjscie=0.8, pan=-0.1)]
        lista += [kopyta(c(x), -6, 0.2, tempo=1.0, pan=-0.2) for x in (11.95, 12.25, 12.55)] + [w(c(12.9), "syn_iskry", -10, wyjscie=0.6, pan=0.2)]
        return lista + [w(c(12.75), "miau_b", -4, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    lista += [ogien(SM, -2, do=0.6, slizg=(1.1, 0.6), pan=0.1), rzenie(g(11.05), 1, tempo=1.08, pan=0.0, nad=True), kopyta(SM + 0.02, 0, 0.35, pan=0.15), w(g(11.27), "fala_gasi", -4, cieplo=0.5, gora=0.8, wyjscie=0.4, pan=0.1),
              w(g(11.50), "skala_klap", -2, do=0.4, tempo=1.2, cieplo=0.8, gora=0.6, wyjscie=0.15, pan=0.2), w(g(11.50), "br_dzwonek", -5, tempo=0.7, wyjscie=0.3, pan=0.2)]
    czasy, t, d = [], g(11.9), 0.16  # koło kręci się jak moneta i kładzie: brzęki coraz gęściej
    while t < g(13.2):
        czasy.append(t)
        t += d
        d = max(0.035, d * 0.83)
    return lista + rozsyp(czasy, "br_dzwonek", -11, 3, (1.0, 1.35), do=0.2, wyjscie=0.1, pan=0.2) + [w(g(13.2), "skala_klap", -6, do=0.25, tempo=1.4, cieplo=0.8, wyjscie=0.1, pan=0.2), w(g(13.40), "br_upadek", -8, tempo=1.3, cieplo=0.7, pan=-0.1), w(g(13.62), "syn_iskry", -7, do=1.2, wyjscie=0.4, pan=0.0)]


# ------------------------------------------------------------------ Abyss Breaker (SECRET): głębina i wieloryb
def spiew(t, db, **o):
    """śpiew wieloryba; najgłośniej 0,5–1,5 s po początku"""
    return w(t, "zwierzeta_cztery", db, **{"od": 4.80, "do": 6.55, "dol": 90, "cieplo": 0.4, "gora": 0.8, "wejscie": 0.06, "wyjscie": 0.4, "pan": 0.0, **o})


def plusk(t, db, **o):
    return w(t, "fala_uderzenie", db, **{"do": 1.0, "cieplo": 0.8, "gora": 0.8, "wyjscie": 0.4, "pan": 0.0, **o})


def otchlan(gol):
    c = zeg("otchlan", gol)
    lista = [okrzyk(20.975, 22.39, plik=GS, t=0.19), w(0.03, "syn_dziura", -13, do=1.6, wejscie=0.3, wyjscie=0.4, stlum=900, cieplo=0.5, pan=0.0), w(g(0.60), "br_klasniecie", -5, do=0.25, tempo=1.1, cieplo=1.0, wyjscie=0.1, pan=-0.2), w(g(0.60), "syn_sonar", 0, od=0.0, pan=-0.1, nad=True),
             w(g(0.74), "odplyw", -7, od=0.3, do=1.2, tempo=1.2, cieplo=0.5, gora=0.5, wejscie=0.05, wyjscie=0.3, pan=0.1), spiew(g(1.00), -5, do=6.3, tempo=0.80, stlum=1800, pan=0.3), w(g(1.72), "syn_serce", -2, od=0.0, pan=0.0), w(g(2.28), "syn_plim", -8, tempo=0.6, sala=0.3, pan=0.0),
             w(g(2.62), "syn_serce", 0, od=0.0, tempo=1.1), w(U - 0.07, "syn_ssie", -8, koniec=True, wyjscie=0.02, bez_ciszy=True, pan=-0.1)]
    lista += [noga(), w(U + 0.02, "syn_sonar", -5, od=0.0, tempo=1.26), plusk(g(3.44), 2, do=0.7, tempo=1.1, pan=-0.05, nad=True), w(g(3.47), "fala_rosnie_b", 0, od=0.5, do=1.3, tempo=1.0, stlum=1100, cieplo=0.9, wejscie=0.03, wyjscie=0.1, pan=0.0),
              w(g(3.62), "fala_otrzasa_b", -3, do=0.55, tempo=1.1, gora=0.6, wejscie=0.03, wyjscie=0.1, pan=0.1), plusk(g(4.08), -2, do=0.35, tempo=1.35, wyjscie=0.1, pan=0.1),
              w(g(4.38), "syn_bzum", -3, slizg=(0.7, 1.5), koniec=True, wejscie=0.05, wyjscie=0.02, cieplo=0.4, pan=0.1), plusk(g(4.40), 4, do=1.3, tempo=0.85, pan=0.1, nad=True), spiew(g(4.36), 0, od=5.2, do=5.95, tempo=1.25, wejscie=0.03, wyjscie=0.1, pan=0.1)]
    lista += [w(K, "br_uderzenie", 1, do=0.8, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), plusk(K, 2, pan=0.05), spiew(K + 0.35, -3, tempo=0.9, sala=0.35, pan=L), spiew(g(8.0), -4, tempo=1.05, od=5.0, do=6.3, sala=0.3, pan=L)]
    lista += [w(g(x), "syn_sonar", -11 + i, od=0.0, do=1.0, tempo=(1.0, 1.0, 1.125, 1.26)[i], wyjscie=0.4, pan=L) for i, x in enumerate((5.8, 7.0, 8.2, 9.3))] + [plusk(x, -5 + i, do=0.45, tempo=1.2, wyjscie=0.15, pan=L) for i, x in enumerate((Z1, Z2, Z3))]
    if gol:
        lista += [plusk(c(10.40), -3, do=0.35, tempo=1.0, wyjscie=0.15, pan=0.0, stlum=2500), w(c(10.72), "syn_serce", 2, od=0.0, tempo=1.0, bez_ciszy=True, nad=True)]  # nur, potem cisza i jedno uderzenie serca
        lista += bum(KR, 6, do=1.6, pan=0.1) + [plusk(KR, 6, do=1.8, tempo=0.8, pan=0.1, nad=True), siatka(-1), w(c(11.02), "syn_harfa", -4, od=0.0, wyjscie=0.5, pan=-0.2), w(c(11.05), "syn_szklo", -9, od=0.6, do=2.8, wejscie=0.2, wyjscie=0.7, pan=0.2)]
        lista += [spiew(c(11.36), 7, tempo=0.82, sala=0.5, wejscie=0.05, wyjscie=0.4, nad=True), w(c(11.45), "syn_chor_mrok", -2, od=1.5, do=4.6, tempo=1.0, wejscie=0.25, wyjscie=1.0, nad=True, pan=0.0)]
        lista += bum(c(12.78), 4, tempo=0.95, pan=0.15) + [plusk(c(12.78), 7, do=2.3, tempo=0.72, wyjscie=0.9, pan=0.15, nad=True), w(c(12.95), "fala_deszcz_b", -6, od=0.7, do=2.4, cieplo=0.4, wejscie=0.1, wyjscie=0.8, pan=0.1)]
        # gwiazdozbiór: ta sama figura „da-da-DAA” co w rzadkościach
        return lista + [w(c(13.02) + s, "syn_dzyn", d, tempo=m, sala=0.4, nad=True, pan=p) for s, m, d, p in ((0.05, 0.667, -3, -0.3), (0.17, 1.0, -2, 0.3), (0.29, 1.335, 0, 0.0))] + [w(c(13.35), "syn_iskry", -10, wyjscie=0.6, pan=0.2), w(c(13.3), "miau_b", -5, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    lista += [plusk(SM, 0, do=0.8, pan=0.1), spiew(SM + 0.03, 0, od=5.2, do=6.4, slizg=(1.3, 0.7), pan=0.05), plusk(g(11.32), 3, do=1.2, tempo=0.85, pan=0.0, nad=True), w(g(11.52), "fala_wrze_b", -6, do=0.7, cieplo=0.8, gora=0.6, wejscie=0.05, wyjscie=0.2, pan=-0.2)]
    lista += [w(g(12.25), "syn_plim", -4, tempo=0.8, pan=-0.2), w(g(12.48), "syn_plim", -4, tempo=1.0, pan=-0.2), w(g(12.50), "fala_gasi", -4, do=0.5, gora=0.8, wejscie=0.03, wyjscie=0.2, pan=-0.2), w(g(12.60), "fala_deszcz_b", -4, od=0.7, do=1.5, cieplo=0.4, wejscie=0.05, wyjscie=0.3, pan=-0.2)]
    return lista + [plusk(g(x), -8, do=0.25, tempo=1.5, wyjscie=0.1, pan=-0.2) for x in (13.55, 13.90, 14.25)] + [spiew(g(13.45), -5, od=5.1, do=6.0, tempo=1.7, wejscie=0.03, wyjscie=0.2, pan=-0.2)]


# ------------------------------------------------------------------ Silent Lotus (SECRET): cisza i rozkwit
def kropla(t, db, ton=1.0, **o):
    """jedna kropla w wielkiej, pustej sali"""
    return [w(t, "tusz_kropla", db, **{"tempo": ton, "sala": 0.5, "wyjscie": 0.4, "pan": 0.0, "nad": True, **o}), w(t + 0.02, "syn_plim", db - 4, **{"tempo": 0.8 * ton, "sala": 0.4, "wyjscie": 0.4, "pan": 0.0, "nad": True, **o})]


def lotos(gol):
    # wszystko jest tu cicho i osobno; klient ścisza też bramkarza i trybuny (CISZE w Dzwiek.luau), żeby tę ciszę było słychać
    lista = [okrzyk(23.72, 25.02, plik=GS, t=0.17, zwarcie=1.25, wyjscie=0.05, db=-3), w(0.03, "syn_dziura", -14, od=1.0, do=1.9, stlum=1200, cieplo=0.6, wejscie=0.05, wyjscie=0.6, pan=0.0)]
    lista += kropla(g(2.42), -6) + kropla(U, -1, 1.5, wyjscie=0.15) + [w(U, "czas_klik2", -7, do=0.12, tempo=1.3, cieplo=0.6, wyjscie=0.06, nad=True)]
    lista += [z for i, x in enumerate((3.44, 3.78, 4.12, 4.46)) for z in kropla(g(x), -11 + i, (1.0, 1.125, 1.26, 1.5)[i], pan=0.3 * (-1) ** i)]
    lista += kropla(K, 0, 0.5, cieplo=0.8) + [w(K, "syn_kociol", -5, od=0.0, tempo=0.7, cieplo=0.4, wyjscie=0.6, nad=True)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (w(x, "syn_misa", -7 + i, od=0.0, do=2.2, tempo=(1.0, 1.125, 1.335)[i], wyjscie=0.9, pan=L), w(x, "syn_koto", -5 + i, od=0.0, tempo=(1.0, 1.125, 1.335)[i], wyjscie=0.5, pan=L))]
    if gol:
        c = zeg("lotos", True)
        t = c(11.66)
        lista += [w(G, "siatka", -15, od=0.30, do=0.6, stlum=3000, wyjscie=0.2, pan=0.25, bez_ciszy=True)] + kropla(c(11.62) - 0.02, -7, 1.0, wyjscie=0.06, bez_ciszy=True)
        # rozkwit: gong, misa, harfa i chór naraz, od pierwszej chwili na pełną głośność
        lista += bum(t, 5, tempo=1.0) + [w(t, "syn_misa", 5, od=0.0, tempo=0.5, wyjscie=1.5, nad=True), w(t, "czas_dzwon", 3, do=2.6, tempo=0.6, wyjscie=1.3, nad=True, pan=0.1), w(t, "supernowa", 1, do=2.4, tempo=0.8, cieplo=1.0, wyjscie=1.2, pan=-0.1),
                                          w(t, "syn_harfa", 3, od=0.0, sala=0.3, wyjscie=0.6, nad=True, pan=-0.2), w(t, "syn_chor_jasny", 3, od=0.05, do=4.0, sala=0.3, wejscie=0.005, wyjscie=1.0, nad=True, pan=0.1)]
        lista += [w(c(12.4) + 0.05 * i, "syn_koto", 1 - i, od=0.0, tempo=m, sala=0.4, wyjscie=0.6, nad=True, pan=0.3 * (-1) ** i) for i, m in enumerate((0.445, 0.667, 0.89, 1.123, 1.335, 1.782))]
        return lista + [w(c(13.2), "syn_dzyn", 0, tempo=1.335, sala=0.4, nad=True, pan=0.0)]
    # płatki opadają: ciche struny w dół i ostatnia kropla
    lista += [w(SM, "syn_misa", -6, od=0.0, do=2.4, tempo=0.75, wyjscie=1.0, pan=0.1)] + [w(g(x), "syn_koto", -8 - i, od=0.0, tempo=m, sala=0.3, wyjscie=0.5, pan=0.3 * (-1) ** i) for i, (x, m) in enumerate(((11.15, 1.335), (11.5, 1.125), (11.85, 0.89), (12.2, 0.75)))]
    return lista + kropla(g(12.6), -5, 0.8)


# ------------------------------------------------------------------ Kraken Crush: macka
def macka(t, db, **o):
    """macka łapie albo klapie: mokry klaps przyssawek"""
    return w(t, "macka_plask", db, **{"od": 0.60, "do": 1.25, "cieplo": 0.9, "gora": 0.6, "wejscie": 0.003, "wyjscie": 0.2, "pan": 0.0, **o})


def ryk_krakena(t, db, **o):
    return [w(t, "zwierzeta_cztery", db, **{"od": 11.70, "do": 13.57, "tempo": 0.72, "dol": 50, "stlum": 2600, "cieplo": 1.0, "gora": 0.8, "wejscie": 0.03, "wyjscie": 0.5, "pan": 0.0, "nad": True, **o}),
            w(t + 0.05, "fala_wrze_b", db - 7, do=1.2, cieplo=0.8, gora=0.5, wejscie=0.05, wyjscie=0.4, pan=o.get("pan", 0.0))]


def kraken(gol):
    c = zeg("kraken", gol)
    lista = [okrzyk(0.14, 1.64, plik=GS, t=0.17, zwarcie=1.08, wyjscie=0.05), w(g(0.60), "br_uderzenie", -3, do=0.6, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.3, pan=-0.2), plusk(g(0.60), -6, do=0.7, pan=-0.2),
             w(g(0.66), "odplyw", -9, od=0.3, do=2.0, tempo=1.0, cieplo=0.5, gora=0.5, wejscie=0.1, wyjscie=0.4, pan=0.2)]
    lista += [macka(g(x), -8 + i, do=0.95, tempo=1.25 - 0.1 * i, pan=0.35 * (-1) ** i) for i, x in enumerate((1.10, 1.32, 1.46, 1.62))]
    lista += [w(U - 0.07, "nitka_zacisk_b", -7, od=0.75, do=1.9, slizg=(0.5, 0.9), koniec=True, cieplo=0.7, gora=0.4, wejscie=0.2, wyjscie=0.012, pan=-0.1, bez_ciszy=True)]  # napięte jak guma
    lista += [noga(), plusk(U, 1, do=0.7, tempo=1.1, pan=-0.1, nad=True), w(U + 0.05, "odplyw", -6, od=0.4, do=1.6, tempo=1.2, cieplo=0.5, wejscie=0.05, wyjscie=0.3, pan=0.0)]
    for i, (la, rz) in enumerate(((3.40, 3.70), (3.93, 4.23), (4.46, 4.80))):  # łapie (mlask), rzuca (świst), coraz mocniej
        lista += [macka(g(la), 2 + i, tempo=1.1 - 0.06 * i, pan=0.4 * (-1) ** i, nad=True), smig(g(rz), 0 + i, tempo=1.0 + 0.1 * i, pan=0.3 * (-1) ** i)]
    lista += [macka(K, 5, tempo=0.75, do=1.6, nad=True, pan=0.05), w(K, "br_uderzenie", 2, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), plusk(K, 0, pan=0.1)]
    lista += [w(g(5.7), "nitka_zacisk_b", -11, od=0.75, do=1.9, tempo=0.6, cieplo=0.7, gora=0.4, wejscie=0.1, wyjscie=0.3, pan=L)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (macka(x, -3 + i, tempo=1.0 - 0.06 * i, do=1.0, pan=L), plusk(x, -8 + i, do=0.4, tempo=1.2, wyjscie=0.15, pan=L))]
    if gol:
        m = c(12.24)
        lista += [macka(KR, 2, tempo=0.85, pan=0.1, nad=True), w(KR, "sonic_pekniecie", -1, do=0.7, cieplo=0.8, wyjscie=0.3, pan=0.1), siatka(), w(G, "lapa_uderzenie", 2, od=0.09, do=1.2, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=0.2), plusk(c(11.38), 1, do=1.2, tempo=0.8, pan=0.1)]
        lista += ryk_krakena(c(11.40), 3, do=12.75, wyjscie=0.12)
        # macki miażdżą poprzeczkę: gnie się metal, najcięższy huk
        lista += bum(m, 7, tempo=1.05, pan=0.1) + [macka(m, 6, tempo=0.65, do=1.6, nad=True, pan=0.0), w(m, "wrota_trzask", 2, od=0.0, do=1.5, tempo=0.9, cieplo=0.6, gora=0.6, wejscie=0.002, wyjscie=0.6, nad=True, pan=0.15),
                                                   w(m + 0.06, "skala_tarcie", -3, do=0.9, slizg=(2.2, 1.2), cieplo=0.6, gora=0.6, wejscie=0.02, wyjscie=0.3, pan=0.2), plusk(m + 0.05, -2, do=1.4, tempo=0.8, pan=-0.1)]
        lista += ryk_krakena(m + 0.42, -1, od=11.9, do=13.3, tempo=0.85)
        return lista + [w(c(13.5), "fala_wrze_b", -5, do=0.9, cieplo=0.8, gora=0.6, wejscie=0.1, wyjscie=0.4, pan=0.0)]
    lista += [macka(SM, 1, tempo=0.9, pan=0.1, nad=True)] + [macka(g(11.42) + 0.05 * i, -2 - i, tempo=0.85 + 0.1 * i, do=1.0, pan=0.3 * (-1) ** i) for i in range(4)]
    lista += [w(g(11.95), "syn_plim", -4, tempo=0.6, pan=0.0), w(g(12.0), "syn_plim", -5, tempo=0.7, pan=0.1), w(g(12.57), "syn_dzyn", -9, tempo=0.9), w(g(13.5), "syn_dzyn", -9, tempo=0.9)]
    return lista + [w(g(12.45), "tusz_papier", -10, do=0.9, dol=250, tempo=1.3, wejscie=0.05, wyjscie=0.2, pan=0.1), w(g(14.05), "fala_wrze_b", -6, do=0.8, cieplo=0.8, gora=0.6, wejscie=0.05, wyjscie=0.3, pan=0.0)]


# ------------------------------------------------------------------ Typhoon Drill: wiertło
def wir(gol):
    c = zeg("wir", gol)
    lista = [okrzyk(2.79, 3.94, plik=GS, t=0.19), w(0.03, "lod_wiatr", -12, od=0.3, do=1.0, tempo=0.9, wejscie=0.08, wyjscie=0.1, pan=0.2), w(g(0.58), "br_uderzenie", -7, do=0.4, tempo=1.1, cieplo=0.9, wyjscie=0.2, pan=-0.2), smig(g(0.60), -3, tempo=1.2, pan=-0.2),
             w(g(1.55), "lod_wiatr", -5, od=0.3, do=1.7, slizg=(0.7, 1.4), koniec=True, cieplo=0.4, wejscie=0.3, wyjscie=0.1, pan=0.1),
             w(U - 0.02, "lod_wiatr", -2, od=0.2, do=1.7, slizg=(1.1, 2.6), koniec=True, gora=0.4, wejscie=0.2, wyjscie=0.012, pan=-0.1, bez_ciszy=True)]
    lista += [noga(), w(U, "sonic_pekniecie", -2, do=0.6, tempo=1.2, cieplo=0.7, wyjscie=0.3, pan=-0.1, nad=True)]
    lista += [w(K - 0.02, "wiertlo", 5, od=0.0, do=1.3, slizg=(0.65, 0.85), koniec=True, cieplo=0.8, gora=0.5, wejscie=0.2, wyjscie=0.015, pan=0.05), w(K - 0.02, "lod_wiatr", 0, od=0.2, do=1.8, slizg=(1.0, 2.4), koniec=True, gora=0.4, wejscie=0.3, wyjscie=0.02, pan=0.1)]
    lista += [w(K, "br_uderzenie", 1, do=0.8, tempo=1.0, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), w(K, "wiertlo", 2, od=0.55, do=1.3, tempo=1.1, cieplo=0.8, gora=0.6, wejscie=0.003, wyjscie=0.25, pan=0.05, nad=True)]
    # wierci w obronie: dwa zachodzące na siebie obroty, z każdym pchnięciem wyżej
    lista += [w(g(5.6) + 0.55 * i, "wiertlo", -9, od=0.3, do=1.25, tempo=1.0 + 0.05 * i, cieplo=0.7, wejscie=0.2, wyjscie=0.25, pan=L) for i in range(3)]
    lista += [w(x, "wiertlo", -2 + i, od=0.62, do=1.25, tempo=(1.15, 1.3, 1.5)[i], cieplo=0.8, gora=0.6, wejscie=0.004, wyjscie=0.15, pan=L) for i, x in enumerate((Z1, Z2, Z3))]
    if gol:
        b = c(12.34)
        lista += [w(KR, "wiertlo", 2, od=0.6, do=1.25, tempo=1.35, cieplo=0.8, gora=0.6, wejscie=0.003, wyjscie=0.2, pan=0.1, nad=True), w(KR, "sonic_pekniecie", 1, do=0.7, cieplo=0.9, wyjscie=0.3, pan=0.1), siatka(), w(G, "lapa_uderzenie", 2, od=0.09, do=1.0, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.2)]
        lista += [w(b - 0.05, "lod_wiatr", 4, od=0.1, do=1.9, slizg=(0.9, 2.6), koniec=True, cieplo=0.4, gora=0.4, wejscie=0.3, wyjscie=0.02, pan=0.0, bez_ciszy=True), w(b - 0.05, "wiertlo", -1, od=0.0, do=1.25, slizg=(0.8, 2.0), koniec=True, cieplo=0.5, wejscie=0.2, wyjscie=0.02, pan=0.1, bez_ciszy=True)]
        lista += bum(b, 6, tempo=1.1) + [w(b, "sonic_kopula", 3, do=2.0, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.8, nad=True), plusk(b, 1, do=1.4, tempo=0.85, pan=-0.1), w(b + 0.03, "lod_wiatr", 0, od=0.4, do=2.0, slizg=(1.8, 0.7), wejscie=0.02, wyjscie=0.7, pan=0.2)]
        return lista + rozsyp([c(13.2) + 0.07 * i for i in range(8)], "tusz_kropla", -7, -5, (0.8, 1.4), wyjscie=0.2, pan=0.1) + [w(c(12.95), "miau_b", -4, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    lista += [w(SM, "wiertlo", 1, od=0.3, do=1.25, slizg=(1.3, 0.4), cieplo=0.8, gora=0.5, wejscie=0.003, wyjscie=0.3, pan=0.1, nad=True), w(SM + 0.05, "lod_wiatr", -2, od=0.3, do=1.6, slizg=(1.9, 0.7), wejscie=0.03, wyjscie=0.4, pan=0.2)] + [smig(g(11.2 + 0.2 * i), -5 - i, tempo=1.7 - 0.2 * i, pan=0.4 * (-1) ** i) for i in range(3)]
    lista += [w(g(11.85), "ptaszki", -8, od=0.3, do=1.2, wejscie=0.03, wyjscie=0.3, pan=0.1)] + [w(g(x), "syn_bonk", -6, tempo=m, pan=0.1) for x, m in ((13.05, 1.5), (13.55, 1.8))]
    return lista + [w(g(14.26), "pop", -5, tempo=0.9, pan=0.1), smig(g(14.30), -10, tempo=1.8, pan=0.1)]


# ------------------------------------------------------------------ Genesis Paw (SECRET): kot większy niż niebo
def mruczy(t, db, do=2.85, **o):
    """mruczenie kosmicznego kota: zwolnione, z dorobionym dołem, który słychać na telefonie"""
    return w(t, "mruk_b", db, **{"od": 1.56, "do": do, "tempo": 0.62, "dol": 45, "cieplo": 1.0, "gora": 0.3, "wejscie": 0.12, "wyjscie": 0.35, "pan": 0.0, **o})


def pac(t, db, ton=1.0, **o):
    """miękkie pacnięcie olbrzymiej łapy: „puf” z niskim dołem i dzwonek"""
    return [w(t, "br_uderzenie", db, **{"do": 0.9, "tempo": 0.62 * ton, "stlum": 1500, "cieplo": 1.0, "wyjscie": 0.5, "pan": 0.0, "nad": True, **o}), w(t, "syn_kociol", db - 3, od=0.0, tempo=0.6 * ton, stlum=1200, cieplo=0.4, wyjscie=0.6, pan=o.get("pan", 0.0), nad=True),
            w(t + 0.01, "syn_plim", db - 6, tempo=1.0 * ton, sala=0.4, wyjscie=0.4, pan=o.get("pan", 0.0), nad=True)]


def geneza(gol):
    c = zeg("geneza", gol)
    lista = [okrzyk(26.91, 28.20, plik=GS, t=0.19), w(0.03, "syn_dziura", -9, od=0.3, do=2.0, tempo=0.9, stlum=1500, cieplo=0.7, wejscie=0.1, wyjscie=0.6, pan=0.0), mruczy(g(1.10), -5, tempo=0.6, pan=0.2),
             w(g(1.2), "syn_chor_jasny", -11, od=0.0, do=1.3, tempo=0.5, wejscie=0.5, wyjscie=0.5, pan=0.1)]
    lista += nuty([g(1.45 + 0.18 * i) for i in range(6)], "syn_dzyn", -13, (0.5, 0.63, 0.75, 1.0, 1.26, 1.5), 3, sala=0.3)
    lista += [w(g(2.36), "miau_b", -9, od=0.55, do=1.0, slizg=(0.55, 0.85), dol=90, sala=0.4, wejscie=0.03, wyjscie=0.1, pan=0.1), w(U - 0.02, "syn_orbita", -5, od=0.0, do=0.55, tempo=0.7, stlum=1800, cieplo=0.5, koniec=True, wejscie=0.2, wyjscie=0.02, pan=0.0)]
    lista += [noga(-2)] + pac(U, 4, 1.15)
    ton = (1, 1.125, 1.26, 1.5, 1.68)
    lista += [w(g(3.16 + 0.11 * i), "syn_dzyn", -8 + 0.25 * i, tempo=0.5 * ton[i % 5] * 2 ** (i // 5), sala=0.3, pan=0.45 * (-1) ** i) for i in range(16)]  # szesnaście gwiazd, każda nutę wyżej
    lista += [w(U + 0.10, "syn_chor_jasny", -3, od=0.0, do=1.9, tempo=0.75, wejscie=0.3, wyjscie=0.15, pan=0.0), mruczy(U + 0.2, -2, do=2.7, pan=0.0)] + pac(g(4.28), 0, 1.3, pan=0.1)
    lista += pac(K, 6, 0.9) + [mruczy(g(5.5), -4, pan=L), mruczy(g(7.7), -5, tempo=0.66, pan=L)] + [z for i, x in enumerate((Z1, Z2, Z3)) for z in pac(x, -2 + i, (1.0, 1.125, 1.26)[i], pan=L, do=0.5)]
    if gol:
        lista += [smig(c(10.80), -4, tempo=0.9)] + pac(KR, 4, 1.1, pan=0.1) + [siatka(-2)]
        # galaktyka rozkwita: chór, wielki ciepły akord, harfa i gwiazdy
        lista += bum(G, 4, tempo=0.9, gora=0.0, stlum=3000) + [w(G, "syn_chor_jasny", 6, od=0.05, do=4.1, tempo=0.75, sala=0.4, wejscie=0.005, wyjscie=1.2, nad=True), w(G, "syn_kociol", 3, od=0.0, tempo=0.75, cieplo=0.5, nad=True), w(G, "supernowa", 2, do=2.6, tempo=0.65, cieplo=1.0, wyjscie=1.3, pan=-0.1),
                                                              w(G, "czas_dzwon", 0, do=2.8, tempo=0.75, wyjscie=1.4, nad=True, pan=0.1), w(G + 0.02, "syn_harfa", 0, od=0.0, tempo=0.75, sala=0.3, wyjscie=0.6, nad=True, pan=-0.25), w(G + 0.12, "syn_harfa", -4, od=0.0, tempo=1.12, sala=0.3, wyjscie=0.6, pan=0.3)]
        lista += [mruczy(c(11.86), 3, tempo=0.62, nad=True), mruczy(c(12.9), 1, tempo=0.60, nad=True)] + rozsyp([c(12.0 + 0.16 * i) for i in range(10)], "syn_dzyn", -9, -5, (1.0, 2.0), pan=0.1, sala=0.3)
        return lista + [w(c(12.72), "miau_b", 0, od=0.55, do=1.62, tempo=0.55, dol=80, cieplo=0.4, sala=0.5, wejscie=0.02, wyjscie=0.25, nad=True, pan=0.0)]  # olbrzymie „miau”
    lista += pac(SM, 2, 1.0, pan=0.1) + [w(g(11.10), "miau_b", -1, od=0.55, do=1.4, slizg=(0.5, 0.8), dol=80, sala=0.5, wejscie=0.02, wyjscie=0.2, nad=True, pan=0.0)]
    lista += [smig(g(x), -9, tempo=0.8, pan=0.3 * (-1) ** i) for i, x in enumerate((11.75, 12.1, 12.45))] + [mruczy(g(11.9), -4)]
    return lista + rozsyp([g(12.72 + 0.14 * i) for i in range(7)], "syn_dzyn", -11, -5, (1.5, 0.75), sala=0.3)


# ------------------------------------------------------------------ Bullet Express: gwizd i pęd pociągu
def klakson(t, db, **o):
    return w(t, "pociag_przelot", db, **{"od": 0.58, "do": 1.50, "dol": 150, "cieplo": 0.3, "gora": 0.4, "wejscie": 0.01, "wyjscie": 0.2, "pan": 0.0, **o})


def para_syk(t, db, **o):
    return w(t, "fala_gasi", db, **{"do": 0.5, "tempo": 1.4, "gora": 0.8, "wejscie": 0.01, "wyjscie": 0.2, "pan": L, **o})


def pociag(gol):
    lista = [okrzyk(10.42, 11.96, plik=GS, t=0.17, zwarcie=1.12, wyjscie=0.05), klakson(g(0.95), -10, do=1.1, tempo=2.2, pan=-0.2)]  # gwizdek zawiadowcy
    lista += rozsyp([g(0.50 + 0.11 * i) for i in range(14)], "skala_klap", -13, 4, (1.6, 2.1), do=0.14, cieplo=0.6, gora=0.5, wyjscie=0.05, pan=0.1)  # szyny układają się: stuk-stuk-stuk
    lista += [w(U - 0.09, "pociag_przelot", -8, od=1.5, do=2.9, slizg=(0.7, 1.4), wspak=True, cieplo=0.8, koniec=True, wejscie=0.4, wyjscie=0.02, pan=0.2, bez_ciszy=True)]
    lista += [noga(), w(U, "br_uderzenie", -1, do=0.6, tempo=1.0, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=-0.1, nad=True), klakson(U + 0.04, 3, tempo=1.0, do=1.45, wejscie=0.03, pan=-0.05), w(g(3.56), "syn_bonk", -4, tempo=1.3, pan=0.0)]
    lista += [w(U + 0.30, "syn_kola", -1, od=0.0, tempo=1.05, cieplo=0.9, gora=0.6, wejscie=0.02, wyjscie=0.02, pan=0.0), w(K - 0.02, "syn_kola", 2, od=0.0, do=0.95, tempo=1.45, cieplo=0.9, gora=0.6, koniec=True, wejscie=0.02, wyjscie=0.02, pan=0.1),
              w(K - 0.02, "pociag_przelot", 1, od=1.4, do=2.9, slizg=(0.9, 1.6), koniec=True, cieplo=0.8, gora=0.3, wejscie=0.4, wyjscie=0.02, pan=0.05)]
    lista += [w(K, "br_uderzenie", 2, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), w(K, "wrota_trzask", -3, od=0.0, do=0.7, tempo=1.1, cieplo=0.7, gora=0.5, wejscie=0.002, wyjscie=0.3, pan=0.0), *[w(g(x), "skala_klap", 0 - 2 * i, do=0.3, tempo=0.9 + 0.1 * i, cieplo=1.0, gora=0.7, wyjscie=0.12, pan=L) for i, x in enumerate((5.16, 5.24))]]
    # w siłowaniu lokomotywa buksuje: „ta-dam, ta-dam” coraz szybciej, a z każdym pchnięciem syczy para
    lista += [w(g(5.7) + 0.62 * i, "syn_kola", -9, od=0.0, do=0.95, tempo=1.35 + 0.15 * i, cieplo=0.9, gora=0.5, wejscie=0.05, wyjscie=0.08, pan=L) for i in range(3)]
    lista += [y for i, x in enumerate((Z1, Z2, Z3)) for y in (para_syk(x, -3 + i, tempo=1.3 + 0.1 * i), w(x, "br_uderzenie", -6 + i, do=0.4, tempo=1.1, cieplo=1.0, gora=0.6, wyjscie=0.15, pan=L))]
    if gol:
        lista += [para_syk(g(10.35), -6, tempo=1.0, pan=-0.1), w(KR - 0.01, "pociag_przelot", 0, od=1.6, do=2.6, slizg=(1.0, 2.0), koniec=True, cieplo=0.7, wejscie=0.2, wyjscie=0.02, pan=0.0), w(KR, "wrota_trzask", 1, od=0.0, do=0.8, tempo=0.95, cieplo=0.7, gora=0.5, wejscie=0.002, wyjscie=0.2, pan=0.1), w(KR, "br_uderzenie", 0, do=0.5, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=0.1),
                  siatka(), w(G, "lapa_uderzenie", 5, od=0.09, do=1.5, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.6, pan=0.2), w(G + 0.02, "skala_klap", 0, do=0.4, tempo=0.8, cieplo=1.0, gora=0.6, wyjscie=0.15, pan=0.1)]
        # hurra: gwizd „tu-tuuu” i ciuch-ciuch
        lista += [klakson(NG + 0.24, 1, do=0.85, tempo=1.12, wyjscie=0.06, nad=True, pan=-0.1), klakson(NG + 0.55, 2, do=1.45, tempo=1.12, nad=True, pan=-0.1)] + rozsyp([NG + 0.30 + 0.16 * i for i in range(8)], "fala_gasi", -9, -4, (1.8, 2.2), do=0.22, gora=0.6, wejscie=0.005, wyjscie=0.08, pan=-0.1)
        return lista + [w(NG + 0.95, "miau_b", -4, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    lista += [w(SM, "wrota_trzask", 1, od=0.0, do=0.9, tempo=1.15, cieplo=0.7, gora=0.5, wejscie=0.002, wyjscie=0.3, pan=0.1, nad=True), w(SM, "syn_bonk", 0, tempo=0.6, pan=0.1, nad=True), w(g(11.95), "fala_gasi", -2, do=1.0, slizg=(1.0, 1.7), gora=0.6, wejscie=0.02, wyjscie=0.3, pan=0.0)]
    lista += rozsyp([g(13.05 + 0.22 * i) for i in range(9)], "fala_gasi", -13, -3, (2.4, 2.6), do=0.16, gora=0.6, wejscie=0.004, wyjscie=0.06, pan=0.0)  # zabawkowe ciuch-ciuch
    return lista + [klakson(g(13.5), -9, do=0.85, tempo=2.3, wyjscie=0.05, pan=0.0), w(g(15.05), "pop", -9, tempo=1.2)]


# ------------------------------------------------------------------ Mecha Meow: składanie robota
def zatrzask(t, db, ton=1.0, **o):
    """część robota wskakuje na miejsce: silniczek i metalowy brzęk"""
    return [w(t - 0.02, "syn_serwo", db - 5, od=0.0, do=0.26, tempo=1.5 * ton, koniec=True, wejscie=0.01, wyjscie=0.01, pan=o.get("pan", 0.0)), w(t, "robot_sklada", db, **{"od": 0.0, "do": 0.45, "tempo": ton, "cieplo": 0.6, "gora": 0.4, "wejscie": 0.002, "wyjscie": 0.15, "pan": 0.0, **o})]


def ryk_mecha(t, db, **o):
    """ryk robota: miauknięcie przepuszczone przez silnik"""
    return [w(t, "miau_b", db, **{"od": 0.55, "do": 1.55, "tempo": 0.62, "dol": 90, "cieplo": 0.8, "gora": 0.8, "sala": 0.3, "wejscie": 0.01, "wyjscie": 0.2, "pan": 0.0, "nad": True, **o}), w(t, "syn_neon", db - 7, od=0.35, do=1.0, tempo=0.8, cieplo=0.5, wejscie=0.03, wyjscie=0.2, pan=o.get("pan", 0.0))]


def mech(gol):
    c = zeg("mech", gol)
    lista = [okrzyk(13.33, 14.41, plik=GS, t=0.19), w(0.03, "syn_neon", -12, od=0.0, do=0.7, wyjscie=0.2, pan=-0.1), w(g(0.92), "czas_klik2", -7, do=0.25, tempo=1.1, cieplo=0.5, wyjscie=0.1, pan=-0.2)]
    lista += [y for i, (x, m) in enumerate(((1.16, 1.0), (1.38, 1.12), (1.66, 1.26), (1.90, 1.5))) for y in zatrzask(g(x), -7 + i, m, pan=0.35 * (-1) ** i)] + zatrzask(g(2.26), 1, 0.8, do=0.42)
    lista += [w(g(2.30), "syn_dzyn", -5, tempo=1.5, pan=0.0), w(U - 0.06, "syn_serwo", -6, od=0.0, slizg=(0.8, 1.6), koniec=True, wejscie=0.03, wyjscie=0.02, pan=-0.1, bez_ciszy=True)]
    lista += [noga(), w(U, "robot_sklada", 1, od=0.0, do=0.45, tempo=0.8, cieplo=0.8, gora=0.4, wejscie=0.002, wyjscie=0.15, pan=-0.1, nad=True), ogien(U + 0.05, -3, tempo=1.2, pan=-0.1), w(g(3.46), "lapa_kometa", 1, tempo=0.95, cieplo=0.8, gora=0.6, wejscie=0.04, wyjscie=0.2, pan=0.0), w(g(3.50), "syn_neon", -8, od=0.35, do=1.05, tempo=1.3, wejscie=0.05, wyjscie=0.1, pan=0.05)]
    lista += [w(g(4.62), "syn_serwo", -4, od=0.0, tempo=1.2, koniec=True, wyjscie=0.01, pan=0.1), w(g(4.62), "br_uderzenie", 0, do=0.35, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.12, pan=0.1), w(g(4.62), "robot_sklada", 1, od=0.0, do=0.3, tempo=1.0, cieplo=0.7, wejscie=0.002, wyjscie=0.1, pan=0.1)]
    lista += [w(K, "br_uderzenie", 2, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05), w(K, "robot_sklada", 2, od=0.0, do=0.45, tempo=0.7, cieplo=0.8, gora=0.4, wejscie=0.002, wyjscie=0.15, pan=0.05), ogien(K, -4, tempo=0.9, pan=0.0)]
    lista += [w(g(5.7) + 0.5 * i, "syn_serwo", -10, od=0.0, tempo=0.6 + 0.08 * i, wejscie=0.03, wyjscie=0.1, pan=L) for i in range(4)]
    lista += [y for i, x in enumerate((Z1, Z2, Z3)) for y in (ogien(x, -3 + i, do=0.5, tempo=1.1 + 0.1 * i, wyjscie=0.15, pan=L), w(x, "robot_sklada", -5 + i, od=0.0, do=0.3, tempo=0.9 + 0.1 * i, cieplo=0.7, wejscie=0.002, wyjscie=0.1, pan=L))]
    if gol:
        lista += [w(KR - 0.04, "syn_serwo", -2, od=0.0, slizg=(0.6, 1.8), koniec=True, wejscie=0.03, wyjscie=0.01, pan=0.0), w(KR, "robot_sklada", 3, od=0.0, do=0.45, tempo=0.75, cieplo=0.8, gora=0.4, wejscie=0.002, wyjscie=0.15, pan=0.1, nad=True), w(KR, "br_uderzenie", 1, do=0.5, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=0.1),
                  siatka(), w(G, "lapa_uderzenie", 5, od=0.09, do=1.4, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.6, pan=0.2), ogien(G, 1, tempo=0.8, pan=0.2)]
        lista += [w(c(11.86), "br_upadek", 2, tempo=0.85, cieplo=1.0, gora=0.7, wyjscie=0.3, pan=-0.1), *zatrzask(c(11.88), -2, 0.75, pan=-0.1), *ryk_mecha(c(12.02), 5, pan=-0.1), *ryk_mecha(c(12.10), -5, tempo=0.93, pan=0.3)]
        return lista + [w(c(12.95), "miau_b", -5, od=0.55, do=1.62, tempo=1.25, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True), para_syk(c(13.4), -8, do=0.8, tempo=1.0, pan=0.0)]
    lista += [w(SM, "robot_sklada", 2, od=0.0, do=0.45, tempo=0.7, cieplo=0.8, gora=0.4, wejscie=0.002, wyjscie=0.15, pan=0.1, nad=True), w(SM + 0.02, "syn_serwo", -4, od=0.0, slizg=(1.4, 0.4), wyjscie=0.1, pan=0.0)]
    lista += rozsyp([g(11.08 + 0.09 * i) for i in range(6)], "robot_sklada", -3, -6, (1.1, 1.9), od=0.0, do=0.25, cieplo=0.4, wejscie=0.002, wyjscie=0.08, pan=0.1)
    lista += [w(g(12.02) + 0.12, "syn_bonk", -5, tempo=0.7, pan=0.0), *[para_syk(g(x), -9, do=0.2, tempo=2.0, pan=0.0) for x in (12.24, 12.42)]]
    return lista + [y for i in range(4) for y in (w(g(13.15 + 0.48 * i), "pop", -11 - i, tempo=1.0 + 0.1 * i, pan=0.1 * i), para_syk(g(13.05 + 0.48 * i), -14, do=0.18, tempo=2.2, pan=0.1 * i))]


# ------------------------------------------------------------------ obrona Avalanche Yeti: ryk i lawina
def ryk_yeti(t, db, **o):
    """najgłośniej 0,4–1,2 s po początku"""
    return w(t, "rzenie_yeti", db, **{"od": 3.25, "do": 5.4, "dol": 60, "cieplo": 0.8, "gora": 0.5, "wejscie": 0.02, "wyjscie": 0.3, "pan": 0.2, **o})


def lod_peka(t, db, **o):
    return w(t, "wstawka_szklo", db, **{"tempo": 1.0, "cieplo": 0.5, "wyjscie": 0.25, "pan": P, **o})


def lawina(gol):
    lista = plansze(gol) + [w(KL, "br_uderzenie", -4, do=0.6, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.25, pan=P), lod_peka(KL, -8), w(KL + 0.05, "lod_zamarza", -10, od=0.2, do=1.0, tempo=1.3, wyjscie=0.15, pan=P),
                            glos(GB, 0.38, 2.13, zwarcie=1.32), w(U + 0.04, "lawina_sniezna", -3, od=0.1, do=1.9, tempo=1.1, cieplo=1.0, gora=0.3, wejscie=0.15, wyjscie=0.3, pan=0.25),
                            w(g(3.90), "syn_dzyn", -7, tempo=0.9, pan=0.25), ryk_yeti(g(4.10), 2, do=4.35, tempo=1.0, wyjscie=0.12), w(g(4.30), "lod_wiatr", -5, od=0.4, do=1.2, tempo=1.2, wejscie=0.05, wyjscie=0.1, pan=0.2)]
    lista += [w(K, "br_uderzenie", 5, do=1.2, tempo=0.85, cieplo=1.0, gora=1.0, wyjscie=0.5, pan=0.1, nad=True), w(K, "br_klasniecie", 1, do=0.4, tempo=0.75, cieplo=1.0, gora=0.6, wyjscie=0.15, pan=0.1), lod_peka(K + 0.03, -4, tempo=0.85, pan=0.15)]
    lista += [w(g(x), "lod_zamarza", -10, od=0.4, do=1.0, tempo=1.2, wejscie=0.02, wyjscie=0.15, pan=P) for x in (6.1, 7.3, 8.5, 9.4)] + [y for i, x in enumerate((Z1, Z2, Z3)) for y in (lapa(x, -5 + i, tempo=0.95), lod_peka(x, -9 + i, do=0.3, tempo=1.2 + 0.1 * i))]
    if gol:
        lista += [lod_peka(g(x), -6 + i, do=0.3, tempo=1.0 + 0.12 * i) for i, x in enumerate((10.50, 10.64, 10.75, 10.84))] + [w(KR, "lod_meteor", 2, do=0.9, tempo=0.85, cieplo=1.0, gora=0.6, wyjscie=0.3, pan=0.2, nad=True), lod_peka(KR, 1, tempo=0.75, pan=0.2)]
        return lista + [w(g(11.92) + 0.03, "br_upadek", -3, tempo=0.8, cieplo=1.0, gora=0.5, pan=P), w(g(12.10), "lawina_sniezna", -5, od=0.75, do=2.0, tempo=1.2, cieplo=0.7, wejscie=0.02, wyjscie=0.5, pan=P), w(g(12.85), "plecak", -4, do=0.35, tempo=1.0, wejscie=0.005, wyjscie=0.12, pan=P)]
    # ściska, zamraża i wbija bryłę w murawę
    lista += [w(SM, "br_zgniecenie", 1, cieplo=0.9, gora=0.5, do=0.6, wyjscie=0.15, pan=0.15, nad=True), w(g(11.05), "lod_zamarza", 0, od=0.4, do=1.4, tempo=1.7, wejscie=0.01, wyjscie=0.1, pan=0.15), smig(g(11.42), 0, tempo=1.0, pan=0.1)]
    lista += [w(LAP, "syn_upadek", 6, od=0.0, do=1.8, tempo=1.05, gora=0.3, wyjscie=0.7, nad=True, pan=0.1), w(LAP, "lod_meteor", 4, do=1.3, tempo=0.8, cieplo=1.0, gora=0.6, wyjscie=0.5, nad=True, pan=0.15), lod_peka(LAP, 0, tempo=0.8, pan=0.15)]
    return lista + [ryk_yeti(NO + 0.20, -5, od=3.5, do=4.6, tempo=1.15), w(g(13.0), "lawina_sniezna", -10, od=1.0, do=2.4, cieplo=0.6, wejscie=0.1, wyjscie=0.5, pan=P), lod_peka(g(14.35), -5, tempo=1.1, pan=0.2)]


# ------------------------------------------------------------------ obrona Neon Ronin: jedno cięcie w ciszy
def ciecie(t, db, **o):
    return w(t, "katana", db, **{"od": 0.0, "do": 1.1, "gora": 0.4, "wejscie": 0.002, "wyjscie": 0.4, "pan": 0.2, "nad": True, **o})


def ronin(gol):
    lista = plansze(gol) + [w(KL, "br_uderzenie", -7, do=0.4, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=P), w(KL + 0.01, "syn_koto", -5, od=0.0, tempo=0.75, wyjscie=0.4, pan=P), glos(GB, 7.0, 8.62, zwarcie=1.32),
                            w(U + 0.25, "syn_szklo", -14, od=0.3, do=1.6, slizg=(0.7, 1.4), wejscie=0.1, wyjscie=0.1, pan=0.3), w(g(3.50), "syn_neon", -4, od=0.0, tempo=1.0, do=0.8, wyjscie=0.1, pan=0.3), w(g(3.60), "syn_zacina", -12, do=0.3, tempo=1.2, wyjscie=0.05, pan=0.25),
                            w(g(4.00), "syn_koto", -4, od=0.0, tempo=1.0, do=0.45, wyjscie=0.1, pan=0.25), w(g(4.06), "syn_koto", -4, od=0.0, tempo=1.335, do=0.40, wyjscie=0.1, pan=0.25),
                            ciecie(g(4.76), 4, do=0.22, wyjscie=0.03)]
    lista += [w(K, "br_uderzenie", 4, do=1.0, tempo=0.95, cieplo=1.0, gora=1.0, wyjscie=0.4, pan=0.1, nad=True), ciecie(K, 1, od=0.03, tempo=0.9, pan=0.1), w(K, "syn_zepsute", -4, tempo=0.8, cieplo=0.5, wyjscie=0.15, pan=0.15)]
    lista += [w(g(5.6) + 0.7 * i, "syn_neon", -13, od=0.35, do=1.05, tempo=1.0 + 0.06 * i, wejscie=0.1, wyjscie=0.15, pan=P) for i in range(3)] + [y for i, x in enumerate((Z1, Z2, Z3)) for y in (w(x, "syn_koto", -4 + i, od=0.0, tempo=(1.0, 1.125, 1.335)[i], wyjscie=0.4, pan=P), lapa(x, -7 + i))]
    if gol:
        lista += [w(KR, "syn_zepsute", 2, tempo=0.75, cieplo=0.6, wyjscie=0.15, pan=0.2, nad=True), ciecie(KR, 0, tempo=0.7, pan=0.2), w(KR, "wstawka_szklo", 0, tempo=0.9, cieplo=0.4, pan=0.2)]
        return lista + [w(NG + 0.03, "br_upadek", -6, tempo=1.2, cieplo=0.7, pan=P), w(g(12.30), "syn_zacina", -9, do=0.3, wyjscie=0.05, pan=P), w(g(12.68), "syn_neon", -9, od=0.0, do=0.6, slizg=(1.1, 0.4), wyjscie=0.2, pan=P)]
    lista += [smig(g(10.70), -3, tempo=1.6, pan=0.2), w(SM, "czas_klik2", 4, do=0.3, tempo=1.0, cieplo=0.7, gora=0.4, wyjscie=0.1, pan=0.2, nad=True), w(SM, "karton_pudlo", 0, do=0.2, tempo=1.0, cieplo=1.0, wyjscie=0.08, pan=0.2, nad=True)]  # miecz wraca do pochwy: klik
    lista += [w(g(11.30), "br_uderzenie", 3, do=0.6, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.25, pan=0.1, nad=True), w(g(11.30), "wrota_trzask", 5, od=0.0, do=0.6, tempo=1.35, cieplo=0.7, gora=0.5, wejscie=0.002, wyjscie=0.2, pan=0.1, nad=True), w(g(11.30), "syn_neon", 0, od=0.35, do=0.75, tempo=0.9, cieplo=0.5, wejscie=0.004, wyjscie=0.1, pan=0.15)]
    lista += [w(LAP + 0.01, "syn_neon", 0, od=0.35, do=1.05, slizg=(1.1, 0.4), cieplo=0.4, wejscie=0.01, wyjscie=0.3, pan=0.25), w(LAP + 0.01, "syn_wlacz", -7, wspak=True, od=0.0, tempo=1.0, wyjscie=0.03, pan=0.3)] + [w(NO + 0.03 + 0.09 * i, "syn_koto", -2, od=0.0, tempo=m, sala=0.3, wyjscie=0.5, pan=0.2) for i, m in enumerate((0.75, 1.0, 1.335))]
    return lista + [w(NO + 0.42, "miau_b", -4, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=0.15, nad=True), w(g(14.17), "wstawka_szklo", -7, tempo=1.3, do=0.4, wyjscie=0.2, pan=0.1), smig(g(14.40), -6, tempo=1.5, pan=0.1)]


# ------------------------------------------------------------------ obrona Golden Gates: ogromne wrota
def wrota_huk(t, db, **o):
    return w(t, "wrota_trzask", db, **{"od": 0.0, "do": 1.6, "tempo": 0.8, "cieplo": 0.9, "gora": 0.5, "wejscie": 0.002, "wyjscie": 0.6, "pan": 0.15, **o})


def wrota(gol):
    lista = plansze(gol) + [w(g(1.5), "syn_szklo", -16, od=0.5, do=1.4, tempo=1.5, wejscie=0.1, wyjscie=0.2, pan=P), w(KL, "syn_harfa", -8, od=0.0, tempo=1.0, do=0.9, wyjscie=0.3, pan=P), w(KL, "syn_kociol", -8, od=0.0, wyjscie=0.4, pan=P), glos(GB, 13.16, 14.46),
                            *[w(g(x), "skala_klap", -7 + i, do=0.3, tempo=1.2 - 0.08 * i, cieplo=1.0, gora=0.6, wyjscie=0.12, pan=0.25 + 0.15 * (-1) ** i) for i, x in enumerate((3.30, 3.44, 3.62))], w(g(3.70), "skala_tarcie", -8, do=0.8, tempo=1.0, cieplo=0.8, gora=0.5, wejscie=0.05, wyjscie=0.2, pan=0.25),
                            w(g(4.14), "syn_plim", -6, tempo=1.0, pan=0.2), w(g(4.92), "nitka_zacisk_b", -6, od=0.75, do=1.6, slizg=(0.5, 0.8), koniec=True, cieplo=0.8, gora=0.4, wejscie=0.1, wyjscie=0.02, pan=0.15)]
    lista += [wrota_huk(K - 0.045, 3, tempo=1.0, do=0.6, wyjscie=0.2, bez_ciszy=True), w(K, "br_uderzenie", 5, do=1.2, tempo=0.8, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=0.1, nad=True), w(K, "czas_dzwon", 2, do=2.0, tempo=0.6, wyjscie=0.9, pan=0.1, nad=True)]  # trzask, a w nim gong
    lista += [w(g(6.0), "nitka_zacisk_b", -12, od=0.75, do=1.9, tempo=0.5, cieplo=0.8, wejscie=0.1, wyjscie=0.3, pan=P)] + [y for i, x in enumerate((Z1, Z2, Z3)) for y in (wrota_huk(x, -7 + i, do=0.5, tempo=1.1, wyjscie=0.2, pan=P), w(x + 0.04, "nitka_zacisk_b", -9 + i, od=0.75, do=1.3, tempo=0.55 + 0.05 * i, cieplo=0.8, wejscie=0.02, wyjscie=0.15, pan=P))]
    if gol:
        lista += [wrota_huk(g(x), -7 + 3 * i, do=0.4, tempo=1.2 - 0.05 * i, wyjscie=0.08) for i, x in enumerate((10.48, 10.66, 10.82))] + [wrota_huk(KR, 5, tempo=0.7, nad=True, do=1.3), w(KR, "syn_upadek", 1, od=0.0, do=1.2, tempo=1.2, gora=0.3, wyjscie=0.5, pan=0.2)]
        return lista + [w(g(11.64) + 0.06, "skala_rozpad", -6, do=0.9, cieplo=0.8, wyjscie=0.4, pan=P), w(g(12.04) + 0.02, "syn_bonk", 0, tempo=0.6, pan=P, nad=True), w(g(12.04) + 0.02, "br_dzwonek", -5, tempo=0.6, wyjscie=0.4, pan=P)]
    lista += [w(SM, "czas_dzwon", 4, do=2.0, tempo=0.6, wyjscie=0.9, pan=0.1, nad=True), wrota_huk(SM, 1, tempo=0.9, do=0.8, wyjscie=0.3), w(g(11.34), "syn_bonk", -2, tempo=0.5, pan=0.1), w(g(11.36), "syn_kociol", 0, od=0.0, tempo=1.0, pan=0.1)]
    lista += [w(LAP, "br_klasniecie", 4, do=0.45, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=0.15, nad=True), w(LAP, "br_zlapana", 3, cieplo=1.0, gora=0.8, pan=0.15, nad=True), w(LAP + 0.02, "syn_harfa", -2, od=0.0, tempo=1.0, wyjscie=0.5, pan=0.2), w(LAP + 0.02, "syn_chor_jasny", -5, od=0.05, do=1.8, wejscie=0.02, wyjscie=0.8, pan=0.1)]
    return lista + [w(NO + 0.42, "miau_b", -2, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=0.15, nad=True), w(g(13.4), "skala_tarcie", -9, do=1.0, slizg=(1.0, 0.6), cieplo=0.8, wejscie=0.1, wyjscie=0.4, pan=P)]


STRZELCY = {"kraken": kraken, "wir": wir, "cien": cien, "pixel": pixel, "ksiezyc": ksiezyc, "rydwan": rydwan, "otchlan": otchlan, "lotos": lotos, "geneza": geneza, "pociag": pociag, "mech": mech}
BRAMKARZE = {"lawina": lawina, "ronin": ronin, "wrota": wrota}
KONIEC_OBRONY = {n: 8.45 for n in FINAL}
PRZED_STRZALEM = {"pixel": -1, "mech": -5, "cien": 0, "rydwan": 0, "pociag": 0, "wir": 1}  # ciszej niż zwykle: tu przygotowanie strzału zagłuszało słowa okrzyku
CEL = {"lotos_Obrona": -27.0, "lotos_Gol": -20.0}  # głośność toru, gdy ma być inna niż zwykle (LUFS): cisza ma zostać ciszą
WIELKIE = {  # własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim)
    "ksiezyc": lambda gol: [(zeg("ksiezyc", True)(11.68), 0.02)] if gol else [],
    "kraken": lambda gol: [(zeg("kraken", True)(12.24), 0.15)] if gol else [],
    "wir": lambda gol: [(zeg("wir", True)(12.34), 0.05)] if gol else [],
    "lotos": lambda gol: [(zeg("lotos", True)(11.30), 0.0)] if gol else [],
    "otchlan": lambda gol: [(g(4.40), 0.3)] + ([(zeg("otchlan", True)(10.58), 0.05), (zeg("otchlan", True)(12.78), 0.25)] if gol else []),
}
WYNIK_GOLA = {"lotos": zeg("lotos", True)(11.66)}  # siatka bez dźwięku: golem jest dopiero rozkwit (test_gry.py)
WYNIK = {"ronin": g(11.30)}  # obrona → chwila gry, w której sama rozstrzyga, gdy nikt nie łapie piłki w rękawice
