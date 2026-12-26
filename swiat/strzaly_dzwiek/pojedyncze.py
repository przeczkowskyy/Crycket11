# -*- coding: utf-8 -*-
"""Krótkie dźwięki kapsuły, notatnika i trybun. Składa je gra.py: `gra.py drugie awans5 mythic`, `gra.py divine trabi`.
ZDARZENIA i pętle leżą w drugim nagraniu (crycket11_pojedynki2.ogg), TRZECIE w trzecim: klasy DIVINE i SECRET, rozpad zwykłego wyniku w notatniku i popisy zwierzaków.

Każdy wpis: (sekundy, najgłośniejsze 100 ms w dB, zdarzenia). Głośność w grze ustawia dopiero Dzwiek.luau (tabela CHWILE), tu wszystko jest nagrane zdrowo, bez przesteru.
Rzadkości mają jedną figurę „da-da-DAA” coraz wyżej: II, IV i V stopień, MYTHIC ma chór, wielki dzwon i wybuch gwiazdy naraz.
DIVINE: ta sama figura oktawę wyżej, anielski chór, harfa i fanfara słońca. SECRET: figura wspak i w dół, serce, niski chór w moll i dopiero po 1,5 s jasny powrót.
"""
import numpy as np

import miks
import synteza
from kiedy import w
from miks import SR

ZAKLADKA = 0.6  # pętle trybun mają na końcu tyle swojego początku: drugi odtwarzacz przejmuje je w tym czasie

ZDARZENIA = {
    # ---------------------------------------------------------------- wspinaczka po rzadkościach (kapsuła i notatnik)
    "awans2": (1.0, -13, [w(0.004, "syn_awans2", 0, od=0.0)]),
    "awans3": (1.1, -13, [w(0.004, "syn_awans3", 0, od=0.0), w(0.15, "karton_pudlo", -12, do=0.3, tempo=1.5, cieplo=0.6, wyjscie=0.1)]),
    "awans4": (1.2, -12, [w(0.004, "syn_awans4", 0, od=0.0), w(0.15, "karton_pudlo", -9, do=0.4, tempo=1.2, cieplo=0.8, wyjscie=0.1), w(0.15, "br_uderzenie", -9, do=0.4, tempo=1.1, cieplo=1.0, wyjscie=0.2)]),
    "awans5": (1.4, -11, [w(0.004, "syn_awans5", 0, od=0.0), w(0.15, "br_uderzenie", -4, do=0.7, tempo=0.95, cieplo=1.0, gora=0.5, wyjscie=0.4), w(0.16, "br_dzwonek", -6, tempo=0.9, wyjscie=0.4),
                          w(0.20, "syn_iskry", -12, tempo=1.1, do=1.2, wyjscie=0.4)]),
    "mrok": (0.81, -11, [w(0.0, "syn_mrok", 0, od=0.0, gora=0.3, wyjscie=0.015), w(0.80, "czas_dzwon", -9, od=0.0, do=0.7, wspak=True, koniec=True, wejscie=0.2, wyjscie=0.01)]),
    "mythic": (3.6, -8, [w(0.004, "supernowa", 2, do=2.6, tempo=0.85, cieplo=1.0, gora=0.4, wyjscie=1.2), w(0.004, "lapa_uderzenie", 1, od=0.09, do=1.2, tempo=0.85, cieplo=1.0, gora=0.6, wyjscie=0.5),
                         w(0.01, "syn_chor", 3, od=0.0, sala=0.35, wyjscie=0.6), w(0.01, "czas_dzwon", -2, do=2.6, tempo=0.75, wyjscie=1.2, pan=0.1), w(0.02, "syn_wynik6", -5, od=0.0, tempo=1.0, sala=0.2, pan=-0.15),
                         w(0.75, "syn_iskry", -9, tempo=0.9, wyjscie=0.6, pan=0.3), w(1.10, "syn_iskry", -12, tempo=1.25, wyjscie=0.6, pan=-0.4)]),
    # ---------------------------------------------------------------- kapsuła
    "wdech": (0.30, -18, [w(0.25, "syn_ssie", 0, tempo=2.6, koniec=True, wyjscie=0.015)]),  # światło wraca do środka; potem cisza aż do otwarcia
    "otwarcie": (0.9, -12, [w(0.006, "karton_pudlo", 0, do=0.5, tempo=1.35, cieplo=0.9, gora=0.6, wyjscie=0.2), w(0.006, "pop", 0, tempo=0.75, cieplo=0.6), w(0.03, "syn_orbita", -8, od=0.4, tempo=1.3, wyjscie=0.2),
                            w(0.05, "sonic_odlamki", -14, tempo=0.9, do=0.9, wyjscie=0.4)]),
    "laduje": (0.7, -11, [w(0.004, "br_upadek", 0, cieplo=1.0, gora=0.8), w(0.004, "karton_uderzenie", 0, do=0.5, tempo=1.1, cieplo=1.0, gora=0.6, wyjscie=0.2)] + [
        w(0.05 + 0.028 * i, "karton_pudlo", -13 - i, do=0.12, tempo=1.8 + 0.1 * i, cieplo=0.4, wyjscie=0.04, pan=0.3 * (-1) ** i) for i in range(6)]),  # fala kostek rozchodzi się po murawie
    "rosnie": (0.30, -14, [w(0.004, "syn_bzum", 0, od=0.0, tempo=2.4, cieplo=0.4, wyjscie=0.05), w(0.004, "pop", -4, tempo=0.9)]),
    "lomot1": (1.1, -10, [w(0.004, "br_uderzenie", 2, do=0.9, cieplo=1.0, gora=0.6, wyjscie=0.4), w(0.004, "karton_uderzenie", 0, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.3)]),
    "lomot2": (1.6, -9, [w(0.004, "br_uderzenie", 3, do=1.2, tempo=0.85, cieplo=1.0, gora=0.6, wyjscie=0.5), w(0.004, "karton_uderzenie", 0, tempo=0.75, cieplo=1.0, gora=0.6, wyjscie=0.3), w(0.02, "skala_rozpad", -4, do=1.5, cieplo=0.9, gora=0.5, wyjscie=0.7)]),
    "lomot3": (2.4, -7, [w(0.004, "br_uderzenie", 3, do=1.4, tempo=0.7, cieplo=1.0, gora=0.6, wyjscie=0.6), w(0.004, "lapa_uderzenie", 3, od=0.09, do=1.8, tempo=0.8, cieplo=1.0, gora=0.8, wyjscie=0.8), w(0.004, "karton_uderzenie", -1, tempo=0.6, cieplo=1.0, gora=0.6, wyjscie=0.3),
                         w(0.03, "skala_rozpad", 0, do=2.4, tempo=0.85, cieplo=0.9, gora=0.6, wyjscie=0.9)]),
    "wariant": (1.1, -14, [w(0.0, "syn_szklo", 0, od=0.9, do=2.2, slizg=(0.8, 1.7), wejscie=0.05, wyjscie=0.35), w(0.04, "syn_iskry", -3, tempo=1.4, do=1.6, wyjscie=0.4, pan=0.2), w(0.02, "syn_orbita", -8, od=0.15, tempo=1.4, pan=-0.2)]),
    # ---------------------------------------------------------------- notatnik
    "peka": (0.86, -9, [w(0.004, "sonic_pekniecie", 4, do=0.7, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.3), w(0.004, "lod_meteor", -2, do=0.5, tempo=0.8, cieplo=1.0, gora=0.5, wyjscie=0.2), w(0.04, "syn_mrok", 0, od=0.0, gora=0.3, wyjscie=0.015)]),
    "godlo": (0.6, -12, [w(0.004, "karton_pudlo", -6, do=0.2, tempo=1.7, cieplo=0.6, wyjscie=0.06, pan=-0.3), w(0.035, "karton_pudlo", -4, do=0.2, tempo=1.5, cieplo=0.6, wyjscie=0.06, pan=0.3), w(0.075, "karton_uderzenie", 0, do=0.4, tempo=1.2, cieplo=1.0, gora=0.8, wyjscie=0.2)]),
    "korona": (1.2, -11, [w(0.004, "wstawka_znak", 1, tempo=0.8, cieplo=1.0, gora=0.8), w(0.006, "lustro", -3, tempo=0.65, wyjscie=0.4), w(0.01, "br_dzwonek", -4, tempo=0.75, wyjscie=0.4)]),
    # ---------------------------------------------------------------- trybuny, jednorazowe
    "trybuny_gol": (4.5, -9, [w(0.10, "tlum_ryk", 0, od=0.0, wejscie=0.01, wyjscie=1.6), w(0.03, "syn_koty_gol", 0, od=0.0, wyjscie=1.4), w(0.9, "tlum_klaszcze", -8, od=0.0, wejscie=0.3, wyjscie=1.2)]),
    "trybuny_jek": (2.4, -12, [w(0.0, "tlum_jek", 0, od=0.12, wejscie=0.03, wyjscie=0.9), w(0.03, "syn_koty_jek", 0, od=0.0, wyjscie=0.7)]),
    "trybuny_zacheta": (2.3, -12, [w(0.02, "syn_koty_zacheta", 0, od=0.0, wyjscie=0.4), w(0.75, "tlum_ryk", -9, od=0.5, do=2.0, wejscie=0.15, wyjscie=0.9)]),
    "trybuny_hej": (1.0, -12, [w(0.01, "syn_koty_hej", 0, od=0.0, wyjscie=0.3), w(0.0, "tlum_ryk", -7, od=0.6, do=1.4, wejscie=0.03, wyjscie=0.5)]),
}
for _k in range(1, 7):
    ZDARZENIA[f"wynik{_k}"] = (1.9, -14, [w(0.004, f"syn_wynik{_k}", 0, od=0.0)])


def dlugi(nazwa, dl, tempo=1.0, z=0.5):
    """Nagranie przedłużone do dl sekund: kolejne kopie wchodzą jedna w drugą przez z sekund."""
    x = miks.wczytaj(nazwa)
    x = np.interp(np.arange(int(len(x) / tempo)) * tempo, np.arange(len(x)), x)
    k = int(z * SR)
    out, fala = x.copy(), np.sin(0.5 * np.pi * np.linspace(0, 1, k))
    while len(out) < dl * SR:
        out = np.concatenate([out[:-k], out[-k:] * fala[::-1] + x[:k] * fala, x[k:]])
    return out[: int(dl * SR)]


def petla(x, dl):
    """x dłuższe od dl o ZAKLADKA → pętla o długości dl bez szwu, z dopisanym na końcu początkiem."""
    n, k = int(round(dl * SR)), int(ZAKLADKA * SR)
    u = np.sin(0.5 * np.pi * np.linspace(0, 1, k))
    y = x[:n].copy()
    y[:k] = y[:k] * u + x[n:n + k] * u[::-1]
    return np.concatenate([y, y[:k]])


def _moc(x):
    return x / np.sqrt((x ** 2).mean())


def _boki(a, b, szer=0.35):
    """Dwa niezależne tory na lewo i prawo, trochę w siebie zmieszane."""
    return np.stack([a + szer * b, b + szer * a], 1)


def trybuny_tlo():
    """Gwar przed akcją: ludzki szum daleko, bliżej pomrukujące i miauczące koty. Pętla 7,4 s."""
    D = 7.4 + ZAKLADKA + 0.05
    lu = [_moc(dlugi("tlum_szum", D + 2)[int(p * SR):][: int(D * SR)]) for p in (0.0, 1.9)]
    ko = [_moc(np.tile(miks.wczytaj("syn_koty_tlo"), 2)[int(p * SR):][: int(D * SR)]) for p in (0.0, 3.7)]
    x = [petla(0.8 * miks.filtr(a, "lowpass", 3500) + 0.62 * b, 7.4) for a, b in zip(lu, ko)]
    return _boki(*x)


def trybuny_doping():
    """Klap, klap, klap-klap-klap, „miau!”: 120 uderzeń na minutę, pętla 8 s."""
    D = 8.0 + ZAKLADKA + 0.05

    def powt(n, przes=0.0):
        x = np.tile(miks.wczytaj(n), 3)
        return _moc(x[int(przes * SR):][: int(D * SR)])
    lu = [_moc(dlugi("tlum_ryk", D + 9, 1.0, 1.0)[int(p * SR):][: int(D * SR)]) for p in (0.9, 5.3)]
    lewo = 0.42 * lu[0] + 0.75 * powt("syn_klaszcze") + 0.85 * powt("syn_koty_doping")
    prawo = 0.42 * lu[1] + 0.75 * powt("syn_klaszcze", 4.0) + 0.85 * powt("syn_koty_doping", 4.0)  # o dwa takty dalej: rytm ten sam, koty inne
    return _boki(petla(lewo, 8.0), petla(prawo, 8.0))


TRZECIE = {
    # ---------------------------------------------------------------- DIVINE (7) i SECRET (8), kapsuła i notatnik
    "awans7": (1.4, -10, [w(0.004, "syn_awans7", 0, od=0.0, do=0.82, wyjscie=0.3), w(0.15, "br_uderzenie", -2, do=0.7, tempo=0.9, cieplo=1.0, gora=0.5, wyjscie=0.4), w(0.16, "br_dzwonek", -4, tempo=1.1, wyjscie=0.4), w(0.18, "syn_iskry", -8, tempo=1.3, do=1.2, wyjscie=0.4)]),
    "swit": (0.80, -13, [w(0.785, "syn_swit", 0, od=0.0, koniec=True, wyjscie=0.01), w(0.78, "syn_szklo", -8, od=0.2, do=1.4, slizg=(1.0, 2.2), koniec=True, wejscie=0.4, wyjscie=0.01)]),  # 0,78 s; potem od razu DIVINE
    "divine": (4.0, -7.5, [w(0.004, "syn_kociol", 2, od=0.0, cieplo=0.4), w(0.004, "lapa_uderzenie", 1, od=0.09, do=1.2, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.5), w(0.004, "supernowa", -1, do=2.6, tempo=1.0, cieplo=0.9, gora=0.4, wyjscie=1.2),
                           w(0.01, "syn_chor_jasny", 4, od=0.0, sala=0.35, wyjscie=0.8), w(0.01, "syn_awans7", 0, od=0.0, sala=0.2, wyjscie=0.6, pan=-0.1), w(0.02, "syn_harfa", -3, od=0.0, wyjscie=0.4, pan=0.25), w(0.03, "czas_dzwon", -4, do=2.6, tempo=1.0, wyjscie=1.2, pan=0.1),
                           w(0.85, "syn_slonce", 0, od=0.0, sala=0.2, wyjscie=0.7), w(1.15, "syn_harfa", -6, od=0.0, tempo=1.335, wyjscie=0.4, pan=-0.3), w(0.6, "syn_iskry", -8, tempo=1.1, wyjscie=0.6, pan=0.35), w(1.7, "syn_iskry", -10, tempo=1.4, wyjscie=0.6, pan=-0.4)]),
    "secret": (4.6, -7, [w(0.004, "syn_upadek", 5, od=0.0, gora=0.3, wyjscie=0.8), w(0.004, "lapa_uderzenie", 2, od=0.09, do=1.8, tempo=0.7, cieplo=1.0, gora=0.8, wyjscie=0.8), w(0.004, "sonic_pekniecie", -2, do=0.7, tempo=0.7, cieplo=0.8, wyjscie=0.4),
                         w(0.01, "syn_chor_mrok", 4, od=0.0, sala=0.4, wyjscie=0.7), w(0.02, "syn_awans8", 0, od=0.0, sala=0.3, wyjscie=0.5, pan=0.1), w(0.02, "czas_dzwon", -1, do=3.0, tempo=0.5, wyjscie=1.4, pan=-0.1),
                         w(0.95, "syn_serce", 1, od=0.0), w(1.50, "supernowa", 0, do=2.4, tempo=0.7, cieplo=1.0, gora=0.4, wyjscie=1.2), w(1.52, "syn_harfa", -4, od=0.0, tempo=0.75, sala=0.3, wyjscie=0.6, pan=0.25), w(1.9, "syn_iskry", -9, tempo=0.7, wyjscie=0.8, pan=-0.35)]),
    "wynik7": (1.9, -13, [w(0.004, "syn_wynik6", 0, od=0.0, tempo=1.0), w(0.30, "syn_harfa", -7, od=0.0, tempo=1.335, wyjscie=0.4, pan=0.2), w(0.45, "syn_iskry", -10, tempo=1.4, do=1.3, wyjscie=0.4, pan=-0.2)]),
    "wynik8": (1.9, -12, [w(0.004, "syn_kociol", 0, od=0.0, cieplo=0.4), w(0.004, "syn_wynik6", 0, od=0.0, tempo=0.75, sala=0.2), w(0.05, "syn_chor_mrok", -4, od=1.5, do=3.3, wejscie=0.05, wyjscie=0.6), w(0.5, "syn_dzyn", -5, tempo=2.0, sala=0.4)]),
    # ---------------------------------------------------------------- SECRET w notatniku: zwykły wynik pęka, czas się cofa, „???”, znaki
    "rysa": (0.7, -13, [w(0.004, "czas_klik2", 0, do=0.25, tempo=0.9, cieplo=0.6, gora=0.4, wyjscie=0.1), w(0.01, "wstawka_szklo", -4, do=0.5, tempo=1.35, wyjscie=0.25), w(0.02, "syn_dzyn", -7, tempo=0.7, wyjscie=0.3)]),
    "rozpad": (1.8, -9, [w(0.004, "czas_rozbicie", 2, do=1.4, tempo=0.85, cieplo=0.8, gora=0.4, wyjscie=0.6), w(0.004, "br_uderzenie", 1, do=1.2, tempo=0.75, cieplo=1.0, gora=0.6, wyjscie=0.5), w(0.03, "karton_rozpad", -4, tempo=1.1, cieplo=0.6, wyjscie=0.4),
                         w(0.06, "syn_dziura", -5, od=0.3, do=2.6, slizg=(1.4, 0.5), cieplo=0.6, wejscie=0.05, wyjscie=0.6)]),
    "wstecz": (1.95, -13, [w(1.94, "czas_cofanie", 0, slizg=(0.7, 1.5), koniec=True, wejscie=0.3, wyjscie=0.01), w(1.94, "syn_szklo", -6, od=0.3, do=2.6, slizg=(0.9, 1.6), wspak=True, koniec=True, wejscie=0.4, wyjscie=0.01), w(1.94, "syn_ssie", -2, koniec=True, wyjscie=0.01)]),
    "pytajnik": (0.9, -13, [w(0.004, "syn_plim", 0, tempo=0.75, sala=0.4, wyjscie=0.3), w(0.004, "syn_koto", -2, od=0.0, tempo=0.5, wyjscie=0.4), w(0.004, "karton_pudlo", -7, do=0.2, tempo=1.1, cieplo=0.8, wyjscie=0.08)]),
    "zbiera": (0.42, -15, [w(0.40, "syn_ssie", 0, tempo=1.8, koniec=True, wyjscie=0.01), w(0.40, "syn_bzum", -4, slizg=(0.8, 1.8), koniec=True, wejscie=0.05, wyjscie=0.01)]),
    "znak": (1.3, -10, [w(0.004, "syn_kociol", 2, od=0.0, cieplo=0.5, wyjscie=0.5), w(0.004, "karton_uderzenie", -2, do=0.5, tempo=0.8, cieplo=1.0, gora=0.6, wyjscie=0.2), w(0.01, "syn_misa", -3, od=0.0, do=1.3, tempo=1.0, wyjscie=0.6), w(0.02, "syn_dzyn", -7, tempo=1.0, sala=0.3)]),
    "serce": (0.6, -13, [w(0.004, "syn_serce", 0, od=0.0, wyjscie=0.2)]),
    # ---------------------------------------------------------------- popisy zwierzaków w kapsule; mniejsze i większe grają z innej wysokości
    "trabi": (1.0, -12, [w(0.04, "zwierzeta_cztery", 0, od=7.88, do=8.95, tempo=1.08, dol=150, gora=0.3, wejscie=0.02, wyjscie=0.25)]),
    "ryk": (1.35, -9, [w(0.05, "zwierzeta_cztery", 0, od=11.70, do=13.10, tempo=1.05, dol=60, cieplo=0.8, gora=0.5, wejscie=0.01, wyjscie=0.4)]),
    "tupie": (0.7, -9, [w(0.004, "br_upadek", 1, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.3), w(0.004, "br_uderzenie", 1, do=0.6, tempo=0.8, cieplo=1.0, gora=0.6, wyjscie=0.3), w(0.02, "skala_rozpad", -9, do=0.5, tempo=1.3, cieplo=0.6, wyjscie=0.2)]),
    "macha": (0.34, -17, [w(0.05, "syn_orbita", 0, od=0.15, do=0.85, tempo=2.2, stlum=2600, wejscie=0.04, wyjscie=0.08), w(0.03, "tusz_papier", -8, do=0.2, tempo=0.8, dol=200, wejscie=0.03, wyjscie=0.08)]),
    "plusk": (0.8, -12, [w(0.004, "fala_uderzenie", 0, do=0.8, tempo=1.15, cieplo=0.8, gora=0.8, wyjscie=0.3)]),
    "glitch": (0.24, -14, [w(0.004, "syn_skok_w_ramke", 0, od=0.0), w(0.004, "syn_zepsute", -8, do=0.12, wyjscie=0.05)]),
}
PETLE = {"trybuny_tlo": trybuny_tlo, "trybuny_doping": trybuny_doping}
NAZWY = [*ZDARZENIA, *PETLE, *TRZECIE]
SUFIT = 10 ** (-3.5 / 20)


def zloz(n):
    """→ stereo, gotowe do pliku"""
    if n in PETLE:
        x = PETLE[n]()
        x = x * 10 ** ((-21 - miks.glosnosc_calosci(x)) / 20)
        return miks.wyrownaj(x, 0, SUFIT)
    dl, cel, lista = {**ZDARZENIA, **TRZECIE}[n]
    x = miks.suma(dl + 6, lista, [])[: int(dl * SR)]
    b = int(min(0.25, 0.25 * dl) * SR) if n not in ("mrok", "peka", "wdech", "swit", "wstecz", "zbiera") else int(0.012 * SR)
    x[-b:] *= (np.cos(np.linspace(0, np.pi, b)) / 2 + 0.5)[:, None]
    x *= 10 ** ((cel - miks.glosnosc(x.mean(1))) / 20)
    return miks.wyrownaj(np.concatenate([x, np.zeros((SR, 2))]), 0, SUFIT)[: len(x)]


synteza.brakujace()
