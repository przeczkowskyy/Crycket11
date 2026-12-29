# -*- coding: utf-8 -*-
"""Krótkie dźwięki kapsuły, notatnika i trybun. Składa je gra.py: `gra.py drugie awans5 mythic`, `gra.py divine trabi`.
ZDARZENIA i pętle leżą w drugim nagraniu (crycket11_pojedynki2.ogg), TRZECIE w trzecim: klasy DIVINE i SECRET, rozpad zwykłego wyniku w notatniku i popisy zwierzaków.
CZWARTE w czwartym (crycket11_pojedynki4.ogg): sceny SECRET w notatniku (nb_), TAP TAP TAP (tap_), gesty zwierzaków dwóch ostatnich krain (g_) i bohaterowie filmu (dw_ Two the Penguin, da_ Lady Eight). `gra.py g` składa wszystkie gesty.
PIATE w piątym (crycket11_pojedynki5.ogg): dalsi bohaterowie filmu (bo_ Big One, ni_ Nine the Fox), otwieranie kul za Robux (kk_, Royal Orb) i stara kartka, czyli nagroda za 77 goli (rt_, Red Thread).

Każdy wpis: (sekundy, najgłośniejsze 100 ms w dB, zdarzenia). Głośność w grze ustawia dopiero Dzwiek.luau (tabela CHWILE), tu wszystko jest nagrane zdrowo, bez przesteru.
Rzadkości mają jedną figurę „da-da-DAA” coraz wyżej: II, IV i V stopień, MYTHIC ma chór, wielki dzwon i wybuch gwiazdy naraz.
DIVINE: ta sama figura oktawę wyżej, anielski chór, harfa i fanfara słońca. SECRET: figura wspak i w dół, serce, niski chór w moll i dopiero po 1,5 s jasny powrót.
"""
import numpy as np

import miks
import synteza
from gra_runda8 import MOTYW, ODSTEP, dzwon, dzyn, motyw, mrr, pf, podmuch, roj, wdech, zagiel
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
CZWARTE = {
    # ---------------------------------------------------------------- SECRET w notatniku: każda scena ma własne dźwięki (reszta: TRZECIE)
    "nb_cien": (2.7, -14, [w(0.0, "zwierzeta_cztery", 0, od=4.80, do=6.55, tempo=0.74, stlum=3000, dol=110, cieplo=0.5, gora=0.4, sala=0.4, wejscie=0.25, wyjscie=0.6), w(0.0, "syn_dziura", -9, od=0.3, do=3.0, stlum=1600, cieplo=0.8, wejscie=0.5, wyjscie=0.8)]),  # olbrzym przepływa nad kotkiem
    "nb_wieloryb": (1.7, -10, [w(0.004, "fala_uderzenie", -4, do=1.0, tempo=1.0, cieplo=0.6, gora=0.9, wyjscie=0.5), w(0.10, "zwierzeta_cztery", 4, od=4.95, do=6.4, tempo=0.98, dol=90, cieplo=0.4, gora=0.8, sala=0.3, wejscie=0.03, wyjscie=0.4)]),
    "nb_plusk": (1.9, -8, [w(0.004, "fala_uderzenie", 2, do=2.0, tempo=0.72, cieplo=0.9, gora=0.8, wyjscie=0.8), w(0.004, "br_uderzenie", 0, do=1.0, tempo=0.75, cieplo=1.0, gora=0.6, wyjscie=0.5), w(0.12, "fala_deszcz_b", -1, od=0.7, do=2.2, cieplo=0.4, wejscie=0.1, wyjscie=0.7)]),
    "nb_platek": (1.4, -19, [w(0.004, "tusz_kropla", 0, tempo=0.9, sala=0.5, wyjscie=0.4), w(0.012, "syn_plim", -3, tempo=0.75, sala=0.6, wyjscie=0.5), w(0.38, "syn_plim", -17, tempo=0.75, sala=0.6, wyjscie=0.4)]),  # jedna kropla w ciszy
    "nb_pedzel": (0.40, -16, [w(0.004, "tusz_pedzel", 0, do=0.45, tempo=1.1, gora=0.3, wyjscie=0.1), w(0.02, "syn_szept", -9, od=0.2, do=0.55, wejscie=0.03, wyjscie=0.1)]),
    "nb_lapa": (0.95, -12, [z for i, m in enumerate((1.0, 1.26, 1.5, 2.0)) for z in (w(0.11 + 0.10 * i, "pop", -2 + i, tempo=0.9 * m, cieplo=0.4), w(0.11 + 0.10 * i, "syn_pozyt", 0 + i, od=0.0, tempo=0.7937 * m, wyjscie=0.3, pan=-0.3 + 0.2 * i))]),  # cztery palce, każdy wyżej
    "nb_ksiezyc": (2.4, -14, [w(t, "syn_pozyt", 0 - 0.6 * i, od=0.0, tempo=m, sala=0.4, wyjscie=0.4, pan=0.2 * (-1) ** i) for i, (t, m) in enumerate(((0.03, 1.0), (0.27, 0.7937), (0.52, 0.8909), (0.86, 0.5946), (1.28, 0.6674)))] + [
        w(0.0, "syn_szklo", -7, od=0.7, do=2.8, tempo=0.75, sala=0.3, wejscie=0.3, wyjscie=0.8), w(0.1, "mruk_b", -7, od=1.56, do=2.85, tempo=0.62, dol=45, cieplo=1.0, gora=0.3, wejscie=0.2, wyjscie=0.5)]),  # senna pozytywka: ten sam motyw co w strzale
    "nb_olowek": (0.42, -15, [w(0.002, "syn_olowek", 0, od=0.0, gora=0.3, wejscie=0.002, wyjscie=0.03), w(0.0, "tusz_papier", -12, dol=250, do=0.4, gora=0.6, wyjscie=0.1)]),
    "nb_wstazka": (0.95, -15, [w(0.02, "tusz_wstegi", 0, od=0.15, do=1.25, tempo=1.35, gora=0.4, wejscie=0.04, wyjscie=0.2), w(0.05, "syn_harfa", -6, od=0.0, do=1.2, tempo=1.335, wyjscie=0.4)]),
    "nb_zakladka": (0.7, -13, [w(0.004, "karton_pudlo", 0, do=0.35, tempo=1.05, cieplo=0.8, gora=0.4, wyjscie=0.1), w(0.004, "tusz_strzepniecie", -5, tempo=1.1, dol=250, gora=0.5), w(0.03, "syn_pozyt", -3, od=0.0, tempo=0.5946, sala=0.2, wyjscie=0.3)]),
    "nb_rekord": (0.95, -14, [w(0.004, "syn_rekord", 0, od=0.0), w(0.22, "syn_iskry", -10, tempo=1.4, do=0.9, wyjscie=0.3, pan=0.2)]),  # BEST YET!
    # ---------------------------------------------------------------- TAP TAP TAP!!!
    "tap_stuk": (0.17, -14, [w(0.002, "syn_tok", 0, od=0.0, wejscie=0.0005, wyjscie=0.04)]),
    "tap_moc": (1.1, -9, [w(0.004, "syn_moc", 2, od=0.0, sala=0.15), w(0.164, "br_uderzenie", -2, do=0.6, tempo=1.0, cieplo=1.0, gora=0.6, wyjscie=0.3), w(0.164, "supernowa", -7, do=1.2, tempo=1.3, cieplo=0.8, gora=0.4, wyjscie=0.6), w(0.25, "syn_iskry", -8, tempo=1.3, do=1.0, wyjscie=0.4, pan=0.2)]),
    "tap_slabo": (0.9, -15, [w(0.004, "syn_ojej", 0, od=0.0, sala=0.15, wejscie=0.01, wyjscie=0.1), w(0.30, "miau_b", -9, od=0.55, do=1.2, slizg=(1.45, 1.15), dol=350, wejscie=0.03, wyjscie=0.15)]),
    # ---------------------------------------------------------------- popisy zwierzaków z krain HAUNTED i DRAGON; krótkie, bo duży zwierzak gra je do 1,5 raza szybciej
    "g_kapelusz": (0.36, -17, [w(0.004, "tusz_strzepniecie", -3, tempo=1.5, dol=300, gora=0.5, wyjscie=0.08), w(0.02, "pop", -2, tempo=0.9, wyjscie=0.08), w(0.04, "syn_furkot", -3, od=0.1, do=0.55, tempo=1.7, wejscie=0.01, wyjscie=0.1)]),
    "g_otrzepuje": (0.36, -18, [w(0.004 + 0.085 * i, "tusz_strzepniecie", -i, tempo=1.35 + 0.1 * i, dol=250, gora=0.5, wyjscie=0.05, pan=0.2 * (-1) ** i) for i in range(4)]),
    "g_czapka": (0.45, -15, [w(0.004, "karton_pudlo", 0, do=0.25, tempo=1.35, cieplo=0.8, wyjscie=0.08), w(0.01, "br_dzwonek", -6, tempo=1.7, do=0.4, wyjscie=0.2)]),
    "g_nitka": (0.66, -17, [w(0.004, "nitka_lapie", -2, do=0.3, tempo=1.7, gora=0.8, wyjscie=0.1), w(0.63, "nitka_swieci", 0, od=0.35, do=1.2, slizg=(1.9, 1.0), koniec=True, wejscie=0.05, wyjscie=0.08)]),
    "g_nozki": (0.16, -17, [w(0.004 + 0.034 * i, "syn_karta", -i % 2, tempo=1.7 + 0.15 * (i % 2), wyjscie=0.02, pan=0.2 * (-1) ** i) for i in range(4)]),
    "g_siec": (0.42, -15, [w(0.004, "nitka_lapie", 0, do=0.45, tempo=1.5, cieplo=0.5, gora=1.0, wyjscie=0.12), w(0.004, "syn_pazur", -5, tempo=1.4), w(0.13, "pop", -1, tempo=0.75, cieplo=0.4)]),
    "g_krok": (0.17, -14, [w(0.004, "karton_pudlo", 0, do=0.15, tempo=0.9, cieplo=1.0, wyjscie=0.05), w(0.004, "tusz_strzepniecie", -6, tempo=1.0, dol=200, wyjscie=0.05)]),
    "g_klap": (0.22, -14, [w(0.004, "br_klasniecie", 0, do=0.2, tempo=1.05, cieplo=0.8, gora=0.6, wyjscie=0.08), w(0.02, "tusz_strzepniecie", -8, tempo=1.1, dol=300, wyjscie=0.08)]),
    "g_piesci": (0.8, -9, [w(0.004, "br_uderzenie", 0, do=0.7, tempo=0.95, cieplo=0.8, gora=1.0, wyjscie=0.3), w(0.004, "skala_klap", 4, do=0.5, tempo=0.95, cieplo=0.8, gora=1.0, wyjscie=0.2), w(0.03, "skala_rozpad", -2, do=0.6, tempo=1.3, cieplo=0.6, wyjscie=0.25)]),
    "g_dynie": (0.42, -15, [z for i in range(3) for z in (w(0.004 + 0.10 * i, "pop", -1 - i, tempo=1.0 + 0.22 * i, cieplo=0.4, pan=-0.3 + 0.3 * i), w(0.004 + 0.10 * i, "syn_klap", -7 - i, od=0.0, do=0.15, tempo=1.7 + 0.2 * i, wyjscie=0.04, pan=-0.3 + 0.3 * i))]),
    "g_blask": (0.62, -18, [w(0.0, "syn_szklo", 0, od=1.0, do=1.9, slizg=(0.9, 1.5), wejscie=0.06, wyjscie=0.25), w(0.05, "syn_dzyn", -5, tempo=1.0, sala=0.2, wyjscie=0.2), w(0.08, "syn_iskry", -8, tempo=1.5, do=0.7, wyjscie=0.2, pan=0.2)]),
    "g_beczka": (0.66, -16, [w(0.33, "syn_orbita", 0, od=0.1, do=0.9, tempo=1.25, stlum=3500, wejscie=0.08, wyjscie=0.12), w(0.02, "tusz_papier", -9, do=0.5, tempo=0.9, dol=200, wejscie=0.05, wyjscie=0.15)]),
    "g_duchy": (0.62, -15, [w(0.01, "stwory_piec", 0, od=3.75, do=4.65, tempo=1.55, dol=250, gora=0.8, wejscie=0.01, wyjscie=0.08), w(0.06, "stwory_piec", -3, od=0.44, do=1.2, tempo=1.85, dol=300, wejscie=0.01, wyjscie=0.08, pan=0.3), w(0.004, "pop", -4, tempo=1.3)]),
    "g_wracaja": (0.36, -16, [w(0.31, "syn_ssie", 0, tempo=2.5, koniec=True, wyjscie=0.012), w(0.312, "pop", -2, tempo=1.1), w(0.02, "stwory_piec", -4, od=0.6, do=0.95, tempo=1.9, dol=300, wejscie=0.01, wyjscie=0.06)]),
    "g_papier": (0.30, -16, [w(0.01, "tusz_papier", 0, dol=250, do=0.4, tempo=1.3, gora=0.6, wejscie=0.01, wyjscie=0.08)]),
    "g_zagiecie": (0.16, -16, [w(0.004, "syn_karta", 0, tempo=0.85, cieplo=0.2, wyjscie=0.04), w(0.004, "tusz_papier", -4, od=0.3, do=0.5, tempo=1.6, dol=300, gora=0.6, wejscie=0.005, wyjscie=0.05)]),
    "g_rozklada": (0.45, -15, [w(0.01, "tusz_papier", 0, dol=250, do=0.6, tempo=1.7, gora=0.6, wejscie=0.01, wyjscie=0.12)] + [w(0.06 + 0.06 * i, "syn_dzyn", -7 + i, tempo=m, wyjscie=0.2) for i, m in enumerate((0.75, 1.0, 1.26))]),
    "g_beben": (0.55, -11, [w(0.004, "syn_kociol", 0, od=0.0, do=0.6, tempo=1.0, cieplo=0.8, wyjscie=0.25), w(0.004, "syn_beben", 1, od=0.0, tempo=0.72, stlum=3500, cieplo=0.6, wyjscie=0.08), w(0.004, "br_upadek", -4, tempo=1.35, cieplo=1.0, wyjscie=0.1)]),
    "g_lampion": (0.34, -16, [w(0.004, "pop", 0, tempo=1.1, cieplo=0.4, wyjscie=0.08), w(0.004, "syn_plim", -3, tempo=0.6, do=0.5, wyjscie=0.2)]),
    "g_iskry": (0.60, -18, [w(0.0, "syn_iskry", 0, od=0.0, do=0.7, tempo=1.1, wyjscie=0.25)]),
    "g_platki": (0.60, -18, [w(0.004, "syn_harfa", 0, od=0.0, do=0.9, tempo=1.5, wyjscie=0.25), w(0.0, "krysztal_spiew", -6, od=0.4, do=1.2, tempo=1.3, wejscie=0.08, wyjscie=0.2)]),
    "g_perla": (0.75, -15, [w(0.004, "syn_pozyt", 0, od=0.0, tempo=1.0, sala=0.2, wyjscie=0.3), w(0.004, "syn_misa", -5, od=0.0, do=1.2, tempo=1.68, wyjscie=0.4), w(0.004, "syn_plim", -6, tempo=1.0)]),
    "g_zwija": (0.46, -16, [w(0.43, "syn_orbita", 0, od=0.0, do=0.62, slizg=(1.1, 2.4), koniec=True, stlum=4000, wejscie=0.06, wyjscie=0.05), w(0.43, "tusz_lot", -6, od=0.2, do=0.9, slizg=(1.2, 2.2), koniec=True, wejscie=0.05, wyjscie=0.05)]),
    # ---------------------------------------------------------------- otwierania notatników 1–6 (klient/NotatnikOtwarcia); pierwsze trzy słychać setki razy, więc krótko i miękko
    "o_kopie": (0.30, -17, [w(0.004, "kopniecie", 0, od=0.115, do=0.30, tempo=1.25, cieplo=0.6, gora=0.6, wejscie=0.003, wyjscie=0.06), w(0.28, "syn_orbita", -5, od=0.0, do=0.6, slizg=(1.5, 2.8), koniec=True, stlum=4500, wejscie=0.05, wyjscie=0.06)]),
    "o_glowka": (0.24, -18, [w(0.004, "syn_tok", 0, od=0.0, tempo=0.62, cieplo=0.4, wyjscie=0.03), w(0.004, "karton_pudlo", -3, do=0.12, tempo=1.7, cieplo=0.6, wyjscie=0.04), w(0.03, "syn_furkot", -6, od=0.1, do=0.5, tempo=2.0, gora=0.3, wejscie=0.01, wyjscie=0.08)]),
    "o_skrzyp": (0.16, -20, [w(0.0, "karton_sklada", 0, od=0.20, do=0.38, tempo=1.15, cieplo=0.4, wejscie=0.012, wyjscie=0.04), w(0.002, "syn_skora", -7, od=0.02, do=0.20, tempo=1.1, wejscie=0.012, wyjscie=0.03)]),
    "o_klamra": (0.18, -17, [w(0.004, "czas_klik2", 0, do=0.12, tempo=1.25, cieplo=0.3, gora=0.3, wyjscie=0.04), w(0.006, "syn_dzyn", -9, tempo=1.35, wyjscie=0.08)]),
    "o_bicz": (0.26, -17, [w(0.05, "tusz_lot", -7, od=0.3, do=0.6, slizg=(1.4, 3.0), koniec=True, wejscie=0.02, wyjscie=0.005), w(0.05, "syn_karta", 1, tempo=0.85, cieplo=0.3, wyjscie=0.03), w(0.05, "br_klasniecie", -5, do=0.12, tempo=1.35, wyjscie=0.04), w(0.09, "tusz_strzepniecie", -12, tempo=1.2, dol=2500, gora=0.4, wyjscie=0.08)]),
    "o_kamienie": (0.38, -18, [w(0.0, "skala_tarcie", 0, od=0.2, do=0.72, tempo=1.3, dol=160, gora=1.0, wejscie=0.05, wyjscie=0.14), w(0.02, "skala_rozpad", -8, do=0.5, tempo=1.4, gora=0.6, wejscie=0.02, wyjscie=0.15), w(0.02, "br_upadek", -11, tempo=0.9, cieplo=0.6, gora=0.6, wyjscie=0.12)]),
    "o_zapadka": (0.17, -17, [w(0.004, "skala_klap", -2, do=0.13, tempo=1.7, cieplo=0.6, gora=0.6, wyjscie=0.05), w(0.004, "syn_pozyt", 0, od=0.0, do=0.4, tempo=0.5, wyjscie=0.10)]),  # sześć razy, coraz wyżej
    "o_pieczec": (0.34, -16, [w(0.004, "czas_klik2", 0, do=0.2, tempo=0.95, cieplo=0.8, gora=0.4, wyjscie=0.06), w(0.004, "karton_uderzenie", -3, do=0.25, tempo=1.2, cieplo=0.9, gora=0.4, wyjscie=0.10), w(0.02, "sonic_odlamki", -12, do=0.35, tempo=1.5, gora=0.3, wyjscie=0.15)]),
    "o_banka": (0.42, -19, [w(0.002, "syn_blup", 0, od=0.0, do=0.45, tempo=1.1, wyjscie=0.05), w(0.05, "fala_otrzasa", -14, do=0.35, tempo=1.4, wejscie=0.05, wyjscie=0.15)]),
    "o_pazurek": (0.30, -20, [w(0.004, "syn_plim", 0, od=0.0, do=0.4, tempo=1.25, wyjscie=0.15)]),
    "o_peka_banka": (0.38, -16, [w(0.004, "pop", 1, tempo=0.85, cieplo=0.4), w(0.004, "fala_uderzenie", -3, do=0.4, tempo=1.7, cieplo=0.4, gora=0.8, wyjscie=0.18)]),
    "o_pyk": (0.10, -20, [w(0.003, "pop", 0, tempo=1.7, wyjscie=0.03)]),
    "o_plask": (0.18, -16, [w(0.004, "macka_plask", 0, do=0.18, tempo=1.45, cieplo=0.6, gora=0.6, wyjscie=0.06)]),
    "o_zapala": (0.34, -16, [w(0.03, "syn_fwump", 0, od=0.0, do=0.4, tempo=1.35, wyjscie=0.08), w(0.02, "lapa_kometa", -6, do=0.4, tempo=1.4, cieplo=0.5, wejscie=0.02, wyjscie=0.12)]),
    "o_meteor": (0.20, -15, [w(0.18, "lapa_kometa", 0, od=0.2, do=0.55, slizg=(1.2, 2.4), koniec=True, cieplo=0.5, gora=0.5, wejscie=0.06, wyjscie=0.01), w(0.18, "syn_orbita", -5, od=0.1, do=0.5, slizg=(2.8, 1.6), koniec=True, wejscie=0.05, wyjscie=0.01)]),
    "o_uderza": (0.55, -12, [w(0.004, "br_uderzenie", 1, do=0.5, tempo=0.95, cieplo=0.9, gora=0.9, wyjscie=0.25), w(0.004, "skala_klap", 0, do=0.35, tempo=0.95, cieplo=0.8, gora=0.8, wyjscie=0.12), w(0.04, "skala_rozpad", -5, do=0.6, tempo=1.35, cieplo=0.5, gora=0.4, wyjscie=0.25)]),
    "o_lawa": (0.32, -17, [w(0.002, "syn_blup", 0, od=0.0, do=0.36, slizg=(1.0, 0.72), cieplo=0.4, wyjscie=0.05), w(0.0, "lawa", -3, od=0.3, do=0.65, tempo=1.1, cieplo=0.8, gora=0.8, wejscie=0.03, wyjscie=0.10)]),
    "o_parzy": (0.22, -20, [w(0.002, "syn_tsss", 0, od=0.0, do=0.26, tempo=1.1, wejscie=0.001, wyjscie=0.06)]),
    "o_bez_ciazenia": (0.50, -20, [w(0.0, "syn_orbita", 0, od=0.05, do=0.8, slizg=(0.6, 1.3), stlum=2600, wejscie=0.10, wyjscie=0.20), w(0.02, "krysztal_spiew", -5, od=0.4, do=1.0, slizg=(0.8, 1.2), wejscie=0.08, wyjscie=0.20)]),
    "o_pierscien": (0.48, -20, [w(0.004 + 0.08 * i, "syn_dzyn", -2 + i, tempo=m, wyjscie=0.12, pan=-0.2 + 0.2 * i) for i, m in enumerate((1.0, 1.26, 1.5))] + [w(0.0, "syn_szklo", -12, od=0.8, do=1.3, tempo=1.1, wejscie=0.06, wyjscie=0.2)]),
    "o_ciazenie": (0.15, -16, [w(0.13, "syn_orbita", 0, od=0.1, do=0.5, slizg=(3.0, 1.1), koniec=True, stlum=5000, wejscie=0.02, wyjscie=0.02)]),
    "o_tup": (0.32, -15, [w(0.004, "br_upadek", 1, tempo=1.05, cieplo=0.8, gora=0.8, wyjscie=0.12), w(0.004, "karton_uderzenie", -3, do=0.2, tempo=1.0, cieplo=0.9, gora=0.4, wyjscie=0.08)] + [w(0.09 + 0.045 * i, "syn_karta", -7 - 2 * i, tempo=(1.3, 1.6, 1.45)[i], wyjscie=0.03, pan=0.2 * (-1) ** i) for i in range(3)]),
    # otwierania 7–11: część chwil gra z tego, co już jest (OTWARCIA w Dzwiek.luau)
    "o_zamarza": (0.42, -20, [w(0.0, "syn_lodek", 0, od=0.0, wyjscie=0.04), w(0.0, "lod_zamarza", 4, od=0.25, do=0.95, slizg=(1.3, 2.0), dol=300, wejscie=0.03, wyjscie=0.1)]),
    "o_puk": (0.20, -18, [w(0.004, "skala_klap", 0, do=0.16, tempo=1.35, cieplo=0.6, gora=0.3, wyjscie=0.05), w(0.004, "karton_uderzenie", -3, do=0.15, tempo=1.5, cieplo=0.6, wyjscie=0.05), w(0.012, "lustro", -13, do=0.12, tempo=1.5, wyjscie=0.06)]),
    "o_chuch": (0.30, -22, [w(0.0, "syn_chuch", 0, od=0.0, wyjscie=0.04)]),
    "o_lod_peka": (0.62, -14, [w(0.004, "lustro", 0, tempo=0.85, cieplo=0.4, wyjscie=0.15), w(0.004, "br_uderzenie", -5, do=0.3, tempo=1.3, cieplo=0.8, wyjscie=0.15), w(0.03, "sonic_odlamki", 2, od=0.12, do=0.8, tempo=1.25, wyjscie=0.3)]
                   + [w(0.05 + 0.05 * i, "syn_dzyn", -8 - i, tempo=(2.0, 1.68, 1.5, 1.26, 1.12, 1.0)[i], wyjscie=0.1, pan=0.3 * (-1) ** i) for i in range(6)]),
    "o_paski": (0.20, -21, [w(0.003 + 0.034 * i, "syn_blip", -3 + i % 2, tempo=(1.5, 2.24, 1.0, 2.0, 1.68)[i], do=0.05, wyjscie=0.01, pan=0.25 * (-1) ** i) for i in range(5)]),
    "o_skan": (0.44, -20, [w(0.0, "syn_skan", 0, od=0.0, wyjscie=0.03)]),
    "o_na_wylot": (0.20, -21, [w(0.0, "syn_fiu", 0, od=0.0, wyjscie=0.02)]),
    "o_prawdziwa": (0.24, -16, [w(0.004, "karton_pudlo", 0, do=0.2, tempo=0.9, cieplo=1.0, stlum=2600, wyjscie=0.06), w(0.004, "syn_tok", 2, od=0.0, tempo=0.5, cieplo=0.6, wyjscie=0.04), w(0.006, "czas_klik2", -6, do=0.15, tempo=0.7, stlum=3000, wyjscie=0.05)]),
    "o_wzlot": (0.32, -19, [w(0.29, "syn_orbita", 0, od=0.0, do=0.6, slizg=(0.9, 2.2), koniec=True, stlum=6000, wejscie=0.06, wyjscie=0.05), w(0.29, "tusz_lot", -6, od=0.2, do=0.7, slizg=(1.0, 1.9), koniec=True, wejscie=0.08, wyjscie=0.05)]),
    "o_swiatlo": (0.72, -21, [w(0.07 * i, "syn_misa", -2, od=0.02, do=0.9, tempo=m, wejscie=0.08, wyjscie=0.35, pan=-0.2 + 0.13 * i) for i, m in enumerate((0.75, 0.945, 1.122, 1.5))]),
    "o_chlup": (0.38, -16, [w(0.004, "macka_plask", 0, do=0.35, tempo=0.85, cieplo=0.9, gora=0.4, wyjscie=0.1), w(0.02, "syn_blup", -5, od=0.0, do=0.36, slizg=(1.3, 0.7), wyjscie=0.05), w(0.02, "fala_uderzenie", -8, do=0.35, tempo=1.1, stlum=3000, wyjscie=0.15)]),
    "o_duszki": (0.42, -17, [w(0.004, "syn_bu", 0, od=0.0, tempo=1.0, pan=-0.3), w(0.12, "syn_bu", 0, od=0.0, tempo=1.26, pan=0.3), w(0.0, "macka_plask", -7, do=0.2, tempo=1.3, wyjscie=0.06)]),
    "o_szarpie": (0.22, -19, [w(0.0, "syn_bu", 0, od=0.02, do=0.26, slizg=(0.80, 1.7), wejscie=0.03, wyjscie=0.03), w(0.0, "syn_skora", -4, od=0.0, tempo=1.3, wyjscie=0.03)]),  # trzy razy, na zmianę dwa głosy
    # dwa piski uciekają na boki, a gdy okładka się otwiera (0,51 s później), glut odkleja się z mlaśnięciem
    "o_uciekaja": (0.74, -19, [w(0.004 + s, "syn_bu", db, od=0.03, slizg=(a, b), wejscie=0.01, wyjscie=0.02, pan=pan) for s, db, a, b, pan in ((0.0, 0, 2.0, 3.2, -0.3), (0.09, 0, 2.4, 3.6, 0.3), (0.19, -5, 2.2, 3.4, -0.55), (0.28, -9, 2.6, 3.9, 0.55))]
                   + [w(0.51, "macka_plask", -9, do=0.2, tempo=1.6, gora=0.6, wyjscie=0.06), w(0.50, "syn_blup", -8, od=0.05, do=0.3, slizg=(1.2, 2.2), wyjscie=0.03)]),
    "o_smok": (0.50, -19, [w(0.48, "tusz_ryk", 0, od=0.05, do=0.70, tempo=1.12, koniec=True, dol=160, gora=1.6, wejscie=0.38, wyjscie=0.04)]),
    "o_oczy": (0.55, -13, [w(0.004, "syn_gong", 0, od=0.0, do=0.9, tempo=1.2, wyjscie=0.35), w(0.004, "br_uderzenie", -1, do=0.35, tempo=1.0, cieplo=0.9, wyjscie=0.15), w(0.01, "tusz_ryk", -4, od=0.18, do=0.75, tempo=1.1, cieplo=0.5, wejscie=0.02, wyjscie=0.2)]),
    "o_niuch": (0.13, -21, [w(0.0, "syn_niuch", 0, od=0.0, wyjscie=0.01)]),
    "o_uznaje": (0.42, -19, [w(0.0, "mruk_b", 0, od=1.56, do=1.98, tempo=0.95, dol=140, gora=1.6, wejscie=0.02, wyjscie=0.12), w(0.02, "syn_bu", -7, od=0.03, slizg=(0.50, 0.72), wejscie=0.05, wyjscie=0.08)]),
}
PETLE = {"trybuny_tlo": trybuny_tlo, "trybuny_doping": trybuny_doping}
SUFIT = 10 ** (-3.5 / 20)


def _ryk_lwa(t, db, od=0.36, do=1.35, tempo=1.0, **o):  # jak w strzale Supernova Lion: lew, a pod nim warkot tygrysa, który słychać na telefonie
    o = {"wejscie": 0.02, "wyjscie": 0.3, **o}
    return [w(t, "lew_ryk", db, od=od, do=do, tempo=tempo, cieplo=0.7, gora=1.0, **o), w(t, "lapa_ryk_c", db - 4, od=0.55, do=min(1.4, do + 0.1), tempo=0.9 * tempo, cieplo=0.5, gora=0.5, **o)]


def _duszki(t, db, od, do, tempo, pan):
    return w(t, "stwory_piec", db, od=od, do=do, tempo=tempo, dol=200, gora=0.8, wejscie=0.02, wyjscie=0.12, pan=pan)


def _figura(t, db, ton=1.0, **o):  # kamienna figura staje na polu, jak w strzale Royal Checkmate
    return [w(t, "syn_figura", db, od=0.0, tempo=ton, cieplo=0.5, gora=0.3, wejscie=0.001, wyjscie=0.1, **o), w(t, "skala_klap", db - 2, do=0.3, tempo=1.25 * ton, cieplo=0.9, gora=0.6, wyjscie=0.12, **o)]


# własne sceny najlepszych skilli w notatniku (klient/NotatnikNajlepsze); to, czego tu nie ma, gra z dźwięków otwierań (SCENY w Dzwiek.luau). Wybuchy mają pod sobą fanfarę klasy, więc są krótkie i niskie
CZWARTE.update({
    # Inkborn Dragon
    "naj_smok_tusz": (0.48, -19, [w(0.0, "lawa", 0, od=0.42, do=1.0, tempo=1.25, cieplo=0.5, gora=0.6, wejscie=0.02, wyjscie=0.1), w(0.02, "tusz_papier", 2, dol=250, do=0.7, tempo=1.3, wejscie=0.06, wyjscie=0.2)]),
    "naj_smok_pedzel": (0.36, -16, [w(0.0, "tusz_pedzel", 0, do=0.55, slizg=(0.9, 1.7), cieplo=0.4, gora=0.4, wyjscie=0.08), w(0.02, "macka_plask", -11, do=0.3, tempo=1.5, wyjscie=0.1)]),
    "naj_smok_lot": (0.90, -15, [w(0.0, "tusz_lot", 0, od=0.08, do=0.75, tempo=1.1, cieplo=0.6, gora=0.4, wejscie=0.1, wyjscie=0.25, pan=-0.5), w(0.35, "tusz_lot", 0, od=0.35, do=1.0, cieplo=0.6, gora=0.4, wejscie=0.2, wyjscie=0.2, pan=0.5)]),
    "naj_smok_ryk": (0.80, -9, [w(0.0, "tusz_ryk_c", 0, od=0.28, do=1.1, tempo=0.85, dol=70, cieplo=0.6, gora=0.8, wejscie=0.02, wyjscie=0.25), w(0.01, "tusz_ryk", -5, od=0.2, do=1.0, tempo=0.95, cieplo=0.5, gora=0.5, wejscie=0.02, wyjscie=0.2, pan=0.2)]),
    "naj_smok_nur": (0.34, -13, [w(0.004, "fala_uderzenie", 0, do=0.3, tempo=0.85, cieplo=0.6, gora=0.5, wyjscie=0.12), w(0.004, "macka_plask", -4, do=0.25, tempo=0.8, cieplo=0.6, wyjscie=0.08), w(0.33, "syn_ssie", -5, tempo=1.4, koniec=True, wyjscie=0.01)]),
    "naj_smok_wybuch": (1.0, -9, [w(0.004, "tusz_chlust", 2, do=1.1, tempo=0.9, cieplo=0.7, gora=0.6, wyjscie=0.5), w(0.004, "br_uderzenie", 1, do=0.8, tempo=0.8, cieplo=1.0, gora=0.6, wyjscie=0.4), w(0.05, "fala_uderzenie", -6, do=0.8, tempo=0.8, stlum=4000, wyjscie=0.4)]),
    # Frostbite
    "naj_lod_start": (0.30, -16, [w(0.003, "syn_lodek", 2, od=0.0, do=0.25, tempo=1.2, wyjscie=0.06), w(0.003, "br_pekniecia", 0, od=0.34, do=0.55, tempo=1.1, cieplo=0.6, wyjscie=0.06), w(0.28, "lod_wiatr", 2, od=0.3, do=0.75, slizg=(1.0, 2.2), koniec=True, dol=300, wejscie=0.1, wyjscie=0.03)]),
    "naj_lod_spirala": (0.95, -18, [w(0.93, "krysztal_spiew", 0, od=0.4, do=1.7, slizg=(0.9, 1.9), koniec=True, wejscie=0.25, wyjscie=0.08), w(0.93, "lod_wiatr", 0, od=0.3, do=1.6, slizg=(1.0, 1.8), koniec=True, dol=300, wejscie=0.2, wyjscie=0.08)]
                        + [w(0.10 + 0.09 * i, "syn_dzyn", -14 + i, tempo=m, wyjscie=0.1, pan=0.4 * (-1) ** i) for i, m in enumerate((1.0, 1.125, 1.26, 1.5, 1.68, 1.89, 2.0, 2.25, 2.52))]),
    "naj_lod_spada": (0.35, -16, [w(0.335, "lod_wiatr", 0, od=0.3, do=0.85, slizg=(2.2, 1.1), koniec=True, dol=250, wejscie=0.08, wyjscie=0.01), w(0.335, "syn_orbita", 0, od=0.1, do=0.7, slizg=(2.8, 1.0), koniec=True, wejscie=0.05, wyjscie=0.01)]),
    "naj_lod_uderza": (0.17, -9, [w(0.003, "lod_meteor", 2, od=0.0, do=0.2, cieplo=0.9, gora=0.6, wyjscie=0.012), w(0.003, "br_uderzenie", 0, do=0.2, cieplo=1.0, gora=0.6, wyjscie=0.012), w(0.02, "syn_lodek", -4, od=0.1, do=0.3, tempo=1.4, wyjscie=0.01)]),  # urwane w pół
    "naj_lod_stop": (0.60, -22, [w(0.01, "syn_plim", 0, od=0.0, do=0.6, tempo=1.68, sala=0.5, wyjscie=0.3), w(0.0, "syn_szklo", -16, od=1.2, do=1.9, tempo=1.2, wejscie=0.1, wyjscie=0.3)]),
    "naj_lod_trzask": (0.12, -16, [w(0.003, "br_pekniecia", 0, od=0.39, do=0.5, tempo=1.1, dol=400, wyjscie=0.04), w(0.003, "skala_klap", -8, do=0.08, tempo=2.0, wyjscie=0.03)]),
    "naj_lod_peka": (0.90, -9, [w(0.004, "lod_meteor", 2, do=0.8, tempo=0.95, cieplo=0.8, gora=0.6, wyjscie=0.4), w(0.004, "lustro", 0, tempo=0.7, cieplo=0.5, wyjscie=0.3), w(0.03, "sonic_odlamki", 4, od=0.12, do=1.1, tempo=1.1, wyjscie=0.4), w(0.10, "lustro", -6, tempo=1.2, pan=-0.4), w(0.19, "lustro", -9, tempo=1.5, pan=0.4)]),
    "naj_lod_korona": (0.65, -15, [w(0.02 + 0.06 * i, "syn_dzyn", -3 + i, tempo=m, sala=0.2, wyjscie=0.2, pan=-0.3 + 0.15 * i) for i, m in enumerate((1.0, 1.26, 1.5, 2.0, 2.52))]
                       + [w(0.0, "krysztal_spiew", -6, od=0.4, do=1.2, slizg=(1.0, 1.6), wejscie=0.05, wyjscie=0.25), w(0.02, "syn_lodek", -8, od=0.0, tempo=1.2)]),
    # Phoenix
    "naj_feniks_zar": (0.65, -20, [w(0.0, "lapa_ogniki", 0, od=0.3, do=1.0, gora=3.0, cieplo=0.6, wejscie=0.05, wyjscie=0.2), w(0.0, "lapa_wybuch", -14, od=0.6, do=1.5, gora=2.0, wejscie=0.15, wyjscie=0.2)]),
    "naj_feniks_apsik": (0.36, -14, [w(0.0, "syn_apsik", 0, od=0.0)]),
    "naj_feniks_krzyk": (0.80, -9, [w(0.0, "feniks_krzyk", 0, od=0.5, do=1.35, tempo=1.08, gora=0.4, wejscie=0.01, wyjscie=0.25), w(0.0, "lapa_wybuch", -3, do=0.7, tempo=1.1, cieplo=0.8, gora=0.8, wyjscie=0.35)]),
    "naj_feniks_uderza": (0.35, -12, [w(0.003, "br_uderzenie", 0, do=0.3, tempo=1.05, cieplo=1.0, gora=0.6, wyjscie=0.12), w(0.02, "syn_iskry", -4, od=0.05, do=0.5, tempo=1.5, wyjscie=0.15)]),
    "naj_feniks_wybuch": (0.8, -9, [w(0.004, "lapa_wybuch", 2, do=0.8, tempo=0.9, cieplo=1.0, gora=1.0, wyjscie=0.55), w(0.004, "supernowa", -5, do=0.6, tempo=1.1, cieplo=0.8, gora=0.4, wyjscie=0.4), w(0.02, "lapa_kometa", -6, do=0.6, tempo=0.8, cieplo=0.6, wyjscie=0.4)]),
    "naj_feniks_herb": (0.70, -14, [w(0.0, "skrzydla", -2, od=0.55, do=0.95, tempo=1.1, cieplo=0.5, wejscie=0.03, wyjscie=0.15)]
                        + [w(0.05 + 0.03 * i, "syn_misa", -3, od=0.0, do=0.8, tempo=m, wejscie=0.01, wyjscie=0.4, pan=-0.2 + 0.13 * i) for i, m in enumerate((0.75, 0.945, 1.122, 1.5))]),
    # Supernova Lion
    "naj_lew_niebo": (0.50, -19, [w(0.0, "syn_dziura", 0, od=0.3, do=0.9, slizg=(1.3, 0.7), stlum=2600, cieplo=0.8, wejscie=0.08, wyjscie=0.2)]),
    "naj_lew_gwiazda": (0.18, -19, [w(0.002, "syn_dzyn", 0, wyjscie=0.1), w(0.002, "syn_plim", -8, od=0.0, do=0.3, wyjscie=0.1)]),
    "naj_lew_oczy": (0.36, -15, [z for i, m in enumerate((0.5, 0.5303)) for z in (w(0.003 + 0.10 * i, "syn_pozyt", 0, od=0.0, tempo=m, wyjscie=0.15), w(0.003 + 0.10 * i, "syn_kociol", -3, od=0.0, do=0.4, tempo=2.4 * m, cieplo=0.8, wyjscie=0.2))]),  # dwa tony o pół tonu od siebie
    "naj_lew_ryk": (0.95, -8, _ryk_lwa(0.0, 0, wyjscie=0.35)),
    "naj_lew_supernowa": (1.3, -9, [w(0.004, "br_uderzenie", 2, do=1.3, tempo=0.6, cieplo=1.0, gora=0.5, wyjscie=0.6), w(0.004, "syn_kociol", 1, od=0.0, tempo=0.6, cieplo=0.9, wyjscie=0.6), w(0.004, "sonic_pekniecie", -2, do=0.9, tempo=0.8, cieplo=0.8, wyjscie=0.4)]),
    "naj_lew_grzywa": (0.60, -14, _ryk_lwa(0.0, -3, do=0.85, tempo=0.9, wyjscie=0.2) + [w(0.02 + 0.035 * i, "syn_dzyn", -11 + i, tempo=m, wyjscie=0.1, pan=0.3 * (-1) ** i) for i, m in enumerate((0.75, 0.84, 0.95, 1.0, 1.125, 1.26, 1.5, 1.68))]),
    # Thousand Shadows
    "naj_cien_hop": (0.17, -18, [w(0.0, "syn_blup", 0, od=0.02, do=0.44, tempo=2.7, wejscie=0.005, wyjscie=0.03), w(0.0, "syn_karta", -10, tempo=1.5)]),  # dziewięć razy, coraz wyżej
    "naj_cien_bieg": (0.80, -17, [z for i in range(22) for t in (0.74 * (1 - (1 - i / 22) ** 1.7),) for z in (  # wiele łapek, coraz szybciej
        w(t, "krok", -4 + 0.3 * i, do=0.1, tempo=1.8 + 0.2 * (i % 4), gora=0.5, wyjscie=0.03, pan=0.5 * np.sin(1.3 * i)), w(t, "syn_blup", -8 + 0.3 * i, od=0.05, do=0.25, tempo=3 + 0.4 * (i % 3), wyjscie=0.02, pan=0.5 * np.sin(1.3 * i)))]),
    "naj_cien_wskok": (0.09, -19, [w(0.0, "syn_fwump", 0, od=0.0, do=0.2, tempo=2.4, wyjscie=0.02)]),
    "naj_cien_wybuch": (1.1, -10, [w(0.004, "syn_fwump", 3, od=0.0, tempo=0.6, cieplo=1.0), w(0.004, "br_uderzenie", 0, do=1.0, tempo=0.7, stlum=3000, cieplo=1.0, gora=0.5, wyjscie=0.5), w(0.0, "syn_szept", -3, od=1.0, do=2.2, slizg=(1.8, 0.7), wyjscie=0.4),
                                   _duszki(0.22, -1, 3.75, 4.7, 1.35, -0.3), _duszki(0.30, -5, 4.0, 5.0, 1.7, 0.4)]),
    "naj_cien_chor": (0.80, -13, [w(0.07 + 0.03 * (i % 5) + 0.004 * i, "koty_osiem", -3 + i % 3, od=a, do=b, tempo=m, dol=180, gora=0.3, wejscie=0.01, wyjscie=0.1, pan=0.6 * np.sin(2.1 * i))  # dziewięć miauknięć w jednym akordzie, tuż po uderzeniu godła, żeby ich nie zagłuszyło
                                  for i, (a, b, m) in enumerate(((1.38, 1.8, 0.75), (3.53, 3.95, 0.9), (5.4, 5.96, 1.0), (1.38, 1.8, 1.12), (3.53, 3.95, 1.35), (5.4, 5.96, 0.75), (1.38, 1.8, 1.5), (3.53, 3.95, 1.12), (5.4, 5.96, 1.35)))]),
    # Twin Dragons
    "naj_smoki_luski": (0.45, -18, [w(0.0, "syn_kafle", 0, od=0.12, do=1.0, tempo=2.1, gora=0.4, wejscie=0.03, wyjscie=0.1), w(0.0, "tusz_papier", 0, dol=300, do=0.6, tempo=1.4, wejscie=0.05, wyjscie=0.1)]),
    "naj_smoki_strzal": (1.0, -14, [w(x + 0.16, "tusz_lot", -3 + 0.7 * i, od=0.2, do=0.75, tempo=1.35 + 0.10 * i, cieplo=0.5, gora=0.5, koniec=True, wejscie=0.05, wyjscie=0.06, pan=0.6 * (-1) ** i) for i, x in enumerate((0.0, 0.17, 0.33, 0.48, 0.62, 0.75))]  # podwójna spirala, strony się zamieniają
                         + [w(0.0, "tusz_ryk_c", -5, od=0.28, do=0.7, tempo=1.3, dol=90, gora=0.5, wejscie=0.01, wyjscie=0.15, pan=-0.5), w(0.05, "stwory_piec", -5, od=13.70, do=14.1, tempo=1.4, dol=150, gora=0.5, wejscie=0.01, wyjscie=0.12, pan=0.5)]),
    "naj_smoki_ryk": (0.70, -8, [w(0.0, "tusz_ryk_c", 0, od=0.28, do=1.1, tempo=0.95, dol=60, cieplo=0.8, gora=0.6, wejscie=0.02, wyjscie=0.25, pan=-0.35), w(0.03, "stwory_piec", 0, od=13.70, do=14.6, tempo=1.12, dol=110, cieplo=0.4, gora=0.7, wejscie=0.015, wyjscie=0.2, pan=0.35)]),
    "naj_smoki_cios": (0.50, -10, [w(0.003, "br_uderzenie", 2, do=0.45, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.2), w(0.003, "syn_gong", 0, od=0.0, do=0.7, tempo=1.3, wyjscie=0.3), w(0.003, "lapa_uderzenie", -2, od=0.09, do=0.5, cieplo=0.9, gora=0.6, wyjscie=0.2)]),
    "naj_smoki_wir": (0.66, -14, [w(0.65, "tusz_lot", 0, od=0.1, do=1.3, slizg=(0.9, 2.6), koniec=True, cieplo=0.5, gora=0.4, wejscie=0.1, wyjscie=0.01, pan=-0.3), w(0.65, "syn_orbita", -2, od=0.1, do=1.1, slizg=(0.9, 2.8), koniec=True, wejscie=0.1, wyjscie=0.01, pan=0.3)]),
    "naj_smoki_wybuch": (0.9, -9, [w(0.004, "br_uderzenie", 2, do=0.8, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.4), w(0.004, "lapa_wybuch", 0, do=0.8, tempo=0.95, cieplo=1.0, gora=1.0, wyjscie=0.45), w(0.01, "skala_rozpad", -4, do=0.8, cieplo=0.8, gora=0.6, wyjscie=0.4)]),
    "naj_smoki_straz": (0.55, -15, [w(0.003, "br_lapa", 0, do=0.3, tempo=0.9, cieplo=0.9, wyjscie=0.1, pan=-0.5), w(0.10, "br_lapa", 0, do=0.3, tempo=1.0, cieplo=0.9, wyjscie=0.1, pan=0.5), w(0.12, "tusz_ryk_c", -8, od=0.9, do=1.5, tempo=1.1, dol=120, gora=1.0, wejscie=0.05, wyjscie=0.2, pan=-0.2)]),
    # Royal Checkmate
    "naj_szachy_plansza": (0.36, -16, [w(0.0, "syn_kafle", 0, od=0.15, do=0.9, tempo=2.1, gora=0.3, wejscie=0.02, wyjscie=0.08), w(0.0, "skala_tarcie", -7, od=0.2, do=0.7, slizg=(1.2, 1.9), cieplo=0.6, wejscie=0.04, wyjscie=0.08)]),
    "naj_szachy_figura": (0.32, -13, _figura(0.002, 0, 0.85) + [w(0.002, "br_uderzenie", -5, do=0.3, tempo=1.1, cieplo=1.0, wyjscie=0.12)]),  # sześć razy, coraz wyżej
    "naj_szachy_cien": (0.42, -17, [w(0.40, "syn_orbita", 0, od=0.05, do=0.6, slizg=(1.9, 0.7), koniec=True, cieplo=0.3, wejscie=0.1, wyjscie=0.01), w(0.40, "syn_dziura", -5, od=0.2, do=0.9, slizg=(0.7, 1.5), koniec=True, cieplo=0.6, wejscie=0.2, wyjscie=0.01)]),
    "naj_szachy_mat": (1.0, -8, _figura(0.003, 4, 0.5) + [w(0.003, "br_uderzenie", 2, do=0.8, tempo=0.8, cieplo=1.0, gora=0.8, wyjscie=0.4), w(0.003, "syn_gong", 1, od=0.0, do=1.0, tempo=1.0, wyjscie=0.5)]
                       + [w(0.02 + 0.02 * i, "syn_misa", -3, od=0.0, do=0.9, tempo=m, wejscie=0.002, wyjscie=0.5, pan=-0.2 + 0.2 * i) for i, m in enumerate((0.667, 1.0, 1.335))]),  # złota królowa
    "naj_szachy_domino": (0.44, -16, [z for i, x in enumerate((0.0, 0.08, 0.15, 0.21, 0.27, 0.32)) for z in _figura(x + 0.002, -4 + 0.5 * i, 1.35 + 0.09 * i, pan=-0.5 + 0.2 * i)]),
    "naj_szachy_wybuch": (0.9, -9, [w(0.004, "br_uderzenie", 2, do=0.7, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.35), w(0.004, "skala_rozpad", 0, do=0.8, tempo=1.1, cieplo=0.9, gora=0.6, wyjscie=0.4), w(0.02, "syn_kafle", -3, od=0.3, do=1.2, tempo=1.1, wyjscie=0.3)]),
    # Solar Chariot
    "naj_rydwan_wschod": (0.74, -17, [w(0.0, "lapa_ogniki", 0, od=0.3, do=1.1, gora=3.0, cieplo=0.6, wejscie=0.03, wyjscie=0.25), w(0.70, "syn_misa", 0, od=0.25, do=1.0, slizg=(0.55, 1.335), koniec=True, wejscie=0.25, wyjscie=0.12), w(0.0, "skala_tarcie", -9, od=0.3, do=1.0, tempo=1.6, cieplo=0.6, wejscie=0.03, wyjscie=0.2)]),
    "naj_rydwan_wyskok": (0.36, -13, [w(0.0, "lapa_kometa", 0, do=0.6, tempo=1.4, cieplo=0.7, gora=0.8, wejscie=0.02, wyjscie=0.15), w(0.02, "galop", 0, od=1.26, do=1.5, tempo=1.1, cieplo=0.9, gora=0.5, wejscie=0.005, wyjscie=0.08)]),
    "naj_rydwan_rzenie": (0.66, -11, [w(0.0, "rzenie_yeti", 0, od=0.085, do=0.80, tempo=1.1, dol=220, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.2), w(0.09, "rzenie_yeti", -5, od=0.2, do=0.95, tempo=1.32, dol=260, gora=0.3, wejscie=0.02, wyjscie=0.15, pan=0.35)]),  # dwa konie
    "naj_rydwan_cwal": (0.46, -12, [w(0.0, "galop", 2, od=1.26, do=1.95, slizg=(1.2, 1.6), cieplo=1.0, gora=0.8, wejscie=0.005, wyjscie=0.03), w(0.44, "lapa_kometa", 0, slizg=(0.8, 2.0), koniec=True, cieplo=0.6, gora=0.6, wejscie=0.2, wyjscie=0.02)]),
    "naj_rydwan_nad": (0.55, -12, [w(0.0, "lapa_kometa", 0, od=0.05, do=0.8, slizg=(1.6, 0.8), cieplo=0.7, gora=0.6, wejscie=0.03, wyjscie=0.25, pan=-0.2), w(0.0, "tusz_lot", 0, od=0.25, do=0.95, slizg=(1.6, 0.9), cieplo=0.5, gora=0.4, wejscie=0.03, wyjscie=0.2, pan=0.2)]),
    "naj_rydwan_moneta": (0.50, -17, [w(0.0, "syn_moneta", 0, od=0.0, wejscie=0.002), w(0.445, "skala_klap", -8, do=0.05, tempo=1.8, cieplo=0.6, wyjscie=0.02)]),  # kręci się coraz szybciej i kładzie
    "naj_rydwan_wybuch": (0.9, -9, [w(0.004, "lapa_wybuch", 2, do=0.85, tempo=0.85, cieplo=1.0, gora=1.0, wyjscie=0.5), w(0.004, "br_uderzenie", 0, do=0.7, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.35), w(0.03, "lapa_kometa", -5, do=0.8, tempo=1.0, cieplo=0.6, gora=0.6, wyjscie=0.4)]),
    # Bullet Express
    "naj_pociag_tory": (0.38, -17, [w(0.002 + 0.038 * i, "skala_klap", -5 + 0.5 * i, do=0.12, tempo=1.5 + 0.10 * i, cieplo=0.6, gora=0.5, wyjscie=0.04, pan=0.3 * (-1) ** i) for i in range(9)]),
    "naj_pociag_dzwonek": (0.55, -17, [w(0.002 + 0.125 * i, "br_dzwonek", 0, do=0.3, tempo=(1.12, 0.94)[i % 2], wyjscie=0.12, pan=0.2 * (-1) ** i) for i in range(4)]),
    "naj_pociag_swiatla": (0.42, -16, [w(0.40, "pociag_przelot", 0, od=1.5, do=2.3, slizg=(0.8, 1.6), koniec=True, cieplo=0.9, gora=0.4, wejscie=0.25, wyjscie=0.01), w(0.40, "syn_kola", -3, od=0.0, do=0.8, slizg=(1.4, 2.2), koniec=True, cieplo=0.8, wejscie=0.2, wyjscie=0.01)]),
    "naj_pociag_wypada": (0.75, -8, [w(0.0, "pociag_przelot", 4, od=0.60, do=1.45, tempo=1.15, dol=200, cieplo=0.3, gora=0.5, wejscie=0.003, wyjscie=0.2), w(0.003, "br_uderzenie", -4, do=0.4, cieplo=0.8, gora=0.6, wyjscie=0.2), w(0.05, "pociag_przelot", -5, od=1.9, do=2.7, tempo=1.2, cieplo=0.6, wejscie=0.05, wyjscie=0.25)]),
    "naj_pociag_zwrotnica": (0.24, -14, [w(0.002, "wrota_trzask", 0, od=0.0, do=0.2, tempo=1.5, cieplo=0.6, gora=0.6, wejscie=0.001, wyjscie=0.08), w(0.002, "skala_klap", 0, do=0.15, tempo=1.4, cieplo=0.7, gora=0.6, wyjscie=0.05), w(0.075, "skala_klap", -3, do=0.12, tempo=1.8, cieplo=0.6, gora=0.6, wyjscie=0.04)]),
    "naj_pociag_mija": (0.66, -11, [w(0.0, "pociag_przelot", 0, od=1.5, do=2.35, slizg=(1.5, 1.1), cieplo=0.6, gora=0.5, wejscie=0.08, wyjscie=0.25, pan=-0.6), w(0.18, "pociag_przelot", 0, od=1.8, do=2.45, slizg=(1.2, 0.8), cieplo=0.6, gora=0.5, wejscie=0.15, wyjscie=0.25, pan=0.6), w(0.0, "syn_kola", -9, od=0.0, do=0.95, tempo=1.7, cieplo=0.5, gora=0.6, wyjscie=0.15)]),  # z lewej na prawą i ton opada
    "naj_pociag_nurek": (0.46, -15, [w(0.002 + 0.085 * i, "syn_fwump", -2, od=0.0, do=0.25, tempo=2.2 - 0.24 * i, cieplo=0.4, wyjscie=0.03) for i in range(5)] + [w(0.45, "syn_ssie", -4, tempo=1.2, koniec=True, wyjscie=0.01)]),  # lokomotywa i cztery wagony
    "naj_pociag_wybuch": (0.9, -9, [w(0.004, "br_uderzenie", 2, do=0.7, tempo=0.95, cieplo=1.0, gora=0.8, wyjscie=0.35), w(0.004, "wrota_trzask", 0, od=0.0, do=0.7, cieplo=0.7, gora=0.5, wejscie=0.002, wyjscie=0.35), w(0.004, "lapa_wybuch", 0, do=0.8, tempo=1.05, cieplo=0.9, gora=0.8, wyjscie=0.45)]),
    # Butterfly Effect: te same głosy co w strzale, więc malutki motyw z notatnika wraca potem w pojedynku
    "naj_skrzydla_wylot": (0.80, -21, [w(0.0, "tusz_papier", -8, dol=300, do=0.35, tempo=1.5, wejscie=0.02, wyjscie=0.15, pan=-0.3)] + [pf(t, -7 + 0.8 * i, 1.05 + 0.10 * (-1) ** i, pan=-0.45 + 0.05 * i) for i, t in enumerate((0.03, 0.10, 0.17, 0.245, 0.32, 0.40, 0.48, 0.565, 0.65, 0.73))]),  # coraz bliżej
    "naj_skrzydla_siada": (0.36, -23, [pf(0.002, -6, 0.8), dzyn(0.006, 0, 2.0, do=0.34, wyjscie=0.2)]),
    "naj_skrzydla_mach": (0.90, -17, motyw(0.004 + 2 * ODSTEP, 0)),  # rusza 0,14 s przed machnięciem: trzecia nuta pada razem z nim
    "naj_skrzydla_podmuch": (1.0, -9, [podmuch(0.0, 3, 0.95, pan=-0.3, dol=110, gora=0.5), podmuch(0.02, 1, 0.72, pan=0.3, dol=110, gora=0.5), w(0.03, "syn_furkot", -4, od=0.0, do=1.0, slizg=(1.9, 1.0), gora=0.5, wejscie=0.03, wyjscie=0.3), w(0.03, "br_uderzenie", -6, do=0.7, tempo=0.7, dol=90, stlum=1500, cieplo=1.0, wyjscie=0.4)]),  # i trzepot kartek
    "naj_skrzydla_olbrzym": (0.80, -9, zagiel(0.003, 4, 0.72, dol=90, gora=0.5) + [w(0.003, "br_uderzenie", 0, do=0.6, tempo=0.8, dol=90, cieplo=1.0, gora=0.8, wyjscie=0.35), roj(0.0, -9, 0.7, (1.0, 0.5), cieplo=0.4, wyjscie=0.4)]),
    "naj_skrzydla_mruk": (0.62, -12, mrr(0.0, 3, 0.58)),
    "naj_skrzydla_lyk": (0.28, -17, [w(0.0, "syn_lyk", 0, od=0.0, gora=0.3)]),
    "naj_skrzydla_zamach": (0.34, -14, [wdech(0.335, 2, 0.34), roj(0.335, -5, 0.33, (0.6, 1.4), koniec=True, wejscie=0.15, wyjscie=0.012)]),
    "naj_skrzydla_klask": (1.1, -8, zagiel(0.003, 2, 0.80, 0.55, dol=90, gora=0.5) + [w(0.003, "syn_klask", 7, od=0.0, tempo=0.9, dol=80, gora=0.4, wejscie=0.0005, wyjscie=0.3), w(0.003, "br_uderzenie", 0, do=1.0, tempo=0.75, dol=90, cieplo=1.0, gora=0.8, wyjscie=0.5), podmuch(0.02, 0, 0.85, dol=90, gora=0.5)]),
    "naj_skrzydla_godlo": (1.1, -13, [z for i, m in enumerate(MOTYW) for z in dzwon(0.003 + 0.10 * i, (0, 0, 2)[i], m, pan=(-0.2, 0.2, 0.0)[i])] + [roj(0.0, -7, 0.6, (0.9, 1.3), wyjscie=0.4)] + [pf(0.05 + 0.045 * i, -9 - 0.6 * i, 1.0 + 0.05 * (i % 4), pan=0.6 * np.sin(2.3 * i)) for i in range(12)]),  # motyw wielki jak dom
    "naj_skrzydla_oko": (0.60, -18, [dzyn(0.004, 0, 1.3348, sala=0.2, do=0.55), dzyn(0.004, -9, 2.6696, do=0.4)]),  # olbrzym puszcza oko, tak samo jak po golu
})
# akty trzech sekretnych zwierzaków w kapsule: tylko chwile główne (reszta z dźwięków, które już są); „a_” i nazwa gestu z Otwieranie.luau
WITRAZ = (1, 1.125, 1.26, 1.5, 1.68, 2, 2.25, 2.52, 3, 3.36, 4)
CZWARTE.update({
    "a_szybka": (1.0, -15, [z for i, m in enumerate(WITRAZ) for z in (  # jedenaście szybek co 0,064 s, dwie oktawy w górę; całość w jednym nagraniu
        w(0.004 + 0.064 * i, "syn_dzyn", -4 + 0.5 * i, tempo=0.5 * m, wyjscie=0.12, pan=0.45 * (-1) ** i), w(0.004 + 0.064 * i, "syn_misa", -10 + 0.4 * i, od=0.0, do=0.5, tempo=0.5 * m, wejscie=0.002, wyjscie=0.2, pan=0.45 * (-1) ** i),
        w(0.004 + 0.064 * i, "lustro", -22 + 0.4 * i, do=0.12, tempo=0.9, wyjscie=0.05))]),
    "a_tecza": (1.7, -9, [w(0.004, "br_uderzenie", 0, do=0.7, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.3), w(0.0, "syn_chor_jasny", 0, od=0.1, do=1.7, wejscie=0.02, wyjscie=0.8)]
                + [w(0.01 + 0.03 * i, "syn_misa", -3, od=0.0, do=1.6, tempo=m, wejscie=0.002, wyjscie=1.0, pan=-0.6 + 0.24 * i) for i, m in enumerate((0.667, 1, 1.335, 1.68, 2, 2.67))]  # akord biegnie z lewej na prawą jak tęcza
                + [w(0.03, "syn_harfa", -2, od=0.0, wyjscie=0.4, pan=0.3), w(0.06, "syn_iskry", -6, od=0.0, do=1.4, wyjscie=0.6)]),
    "a_staje": (0.75, -12, [w(0.0, "syn_plyta", 0, od=0.0, wejscie=0.001)]),
    "a_cofa": (1.0, -14, [w(0.0, "syn_tasma", 0, od=0.0, wejscie=0.01, wyjscie=0.004)]),
    "a_dwunasta": (2.2, -9, [w(0.004, "syn_bong", 4, od=0.0, do=2.35, tempo=0.84, cieplo=0.3, gora=0.3, sala=0.15, wejscie=0.001, wyjscie=1.2), w(0.004, "syn_bong", 0, od=0.0, do=3.8, tempo=1.68, cieplo=0.3, gora=0.3, sala=0.15, wejscie=0.001, wyjscie=1.8),
                             w(0.004, "br_uderzenie", -3, do=0.5, tempo=0.8, cieplo=1.0, wyjscie=0.3), w(0.02, "syn_gong", -14, od=0.0, do=2.0, tempo=1.1, wyjscie=1.0)]),  # dzwon Temple Bellkeepera
    "a_slizg": (1.5, -14, [w(0.0, "syn_petla", 0, od=0.0, wejscie=0.001, wyjscie=0.003)]),  # disco pod krok tyłem i piruet, urwane na „stoi”
    "a_disco": (1.6, -9, [w(0.0, "syn_powrot", 0, od=0.0, wejscie=0.001)]),
})
# bohaterowie filmu w kapsule: nazwa = nazwa gestu z POPIS w Otwieranie.luau („dw_” Two the Penguin, „da_” Lady Eight). film_* to głosy i instrumenty z naszego filmu (z_filmu.py), syn_* własna synteza
CZWARTE.update({
    # pusta kapsuła, wiatr, łapki, „pof”, piłka staje, czapa śniegu pęka i zjeżdża, „ping!” (A) i reszta tematu z filmu w dur (D E F … A)
    "dw_pusto": (3.0, -22, [w(0.0, "syn_wiatr", 0, od=0.60, do=3.60, wejscie=0.25, wyjscie=2.4, pan=-0.6), w(0.0, "syn_wiatr", -2, od=0.10, do=3.10, wspak=True, tempo=0.95, wejscie=0.35, wyjscie=2.4, pan=0.6)]),  # najgłośniej w pierwszej sekundzie, potem robi miejsce łapkom
    "dw_tup": (0.20, -19, [w(0.002, "syn_lapka", 0, od=0.0, gora=0.6, wejscie=0.0005, wyjscie=0.03)]),
    "dw_pof": (0.28, -15, [w(0.002, "syn_pof", 0, od=0.0, gora=0.3, wejscie=0.0005, wyjscie=0.06), w(0.002, "br_lapa", -10, do=0.12, tempo=1.9, cieplo=0.4, wyjscie=0.05)]),
    "dw_toczy": (1.05, -20, [w(0.0, "syn_turla", 0, od=0.0, gora=0.4, wejscie=0.005, wyjscie=0.03)]),
    "dw_trzask": (0.55, -14, [w(0.002, "syn_czapa", 0, od=0.0, gora=0.8, wejscie=0.0005, wyjscie=0.05), w(0.002, "br_pekniecia", -3, od=0.34, do=0.55, dol=300, tempo=1.15, wyjscie=0.06, pan=-0.2), w(0.20, "br_pekniecia", -5, od=0.05, do=0.30, dol=300, tempo=1.3, wyjscie=0.08, pan=0.2)]),
    "dw_sypie": (1.4, -14, [w(0.065, "syn_zsuwa", 0, od=0.0, gora=0.5, wejscie=0.02, wyjscie=0.1), w(0.45, "lawina_sniezna", -8, do=0.7, tempo=1.5, dol=120, stlum=5000, wejscie=0.01, wyjscie=0.4)]),
    "dw_ping": (1.8, -13, [w(0.002, "syn_ping", 0, od=0.0, sala=0.12, wejscie=0.0005, wyjscie=0.5), w(0.03, "syn_iskry", -17, od=0.0, do=1.0, tempo=1.35, wyjscie=0.5, pan=0.3)]),
    "dw_razem": (3.2, -12, [w(0.0, "film_akord_l", 0, od=0.018, wejscie=0.001, wyjscie=0.1, pan=-1), w(0.0, "film_akord_p", 0, od=0.018, wejscie=0.001, wyjscie=0.1, pan=1), w(0.62, "syn_iskry", -19, od=0.0, tempo=1.5, wyjscie=0.6)]),
    "dw_pisk": (0.50, -12, [w(0.0, "film_pisk", 0, od=0.0, dol=300, sala=0.10, wejscie=0.002, wyjscie=0.05)]),
    # gasną światła, sześć oczu, reflektory, śmiech (temat małego od końca), klawesyn za nią i osiem rękawic
    "da_gasnie": (1.0, -12, [w(0.002, "syn_gasna", 0, od=0.0, gora=0.3, wejscie=0.0005, wyjscie=0.1), w(0.002, "skala_klap", -9, do=0.2, tempo=0.9, cieplo=0.7, wyjscie=0.1)]),
    "da_oko": (0.75, -17, [w(0.002, "syn_struna_oka", 0, od=0.0, wejscie=0.0005, wyjscie=0.3), w(0.002, "syn_dzyn", -8, od=0.0, do=0.3, tempo=0.749, wejscie=0.0005, wyjscie=0.1)]),
    "da_bach": (1.6, -8, [w(0.0, "syn_reflektor", 3, od=0.0, dol=90, cieplo=0.5, gora=0.3, wejscie=0.0005, wyjscie=0.4), w(0.062, "br_uderzenie", -4, do=0.8, tempo=0.95, dol=70, cieplo=1.0, gora=0.6, wyjscie=0.4),
                          w(0.062, "wstawka_znak", -5, tempo=0.9, dol=90, cieplo=0.8, gora=0.6), w(0.10, "syn_rekawice", -7, od=0.0, do=0.75, tempo=2.3, gora=0.4, wyjscie=0.1)]),  # rękawice otwierają się jak wachlarz
    "da_smiech": (1.15, -10, [w(0.0, "film_smiech", 0, od=0.012, dol=200, sala=0.14, wejscie=0.002, wyjscie=0.1)]),
    "da_klawesyn": (2.4, -12, [w(0.0, "syn_klawesyn", 0, od=0.0, sala=0.08, wejscie=0.0005, wyjscie=0.6), w(0.48, "syn_kociol", -9, od=0.0, tempo=1.122, wyjscie=0.5)]),
    "da_klask": (0.85, -11, [w(0.0, "syn_rekawice", 0, od=0.0, gora=0.3, sala=0.08, wejscie=0.0005, wyjscie=0.1)]),
    # popis w zagrodzie; pozostałe chwile to te same dw_tup, dw_pof, dw_ping, dw_pisk i da_smiech, tylko dużo ciszej
    "da_druty": (0.92, -20, [w(0.0, "syn_druty", 0, od=0.0, wejscie=0.0005, wyjscie=0.03)]),
})


# ---------------------------------------------------------------- PIĄTE nagranie (crycket11_pojedynki5.ogg): dalsi bohaterowie filmu, „bo_” Big One i „ni_” Nine the Fox. Muzyka obu to ich tematy z filmu: marsz tuby D F G A i figura F Es C As
def _razem(t, nazwa, db, **o):
    """lewa i prawa strona tej samej muzyki z filmu (film_<nazwa>_l, _p), zaczyna się dokładnie w t"""
    o = {"od": 0.018, "wejscie": 0.001, "wyjscie": 0.1, "rowno": True, **o}
    return [w(t, f"film_{nazwa}_l", db, pan=-1, **o), w(t, f"film_{nazwa}_p", db, pan=1, **o)]


PIATE = {
    # kapsuła leci jak strzał i gaśnie światło; ktoś ciężki ląduje na linii, zapalają się oczy i słychać „ugokanee!” (nie ruszę się!) przez zęby; ŁAP; dwa palce; „pyk”;
    # trzy razy w pierś (D F G, klient zmienia wysokość); broda drży; tuli (B-dur); płacze ze szczęścia: marsz dochodzi do A i F-dur; bramkarz pływa
    "bo_leci": (1.02, -12, [w(0.0, "syn_lot", 0, od=0.0, rowno=True, wejscie=0.002, wyjscie=0.01), w(0.10, "kopniecie", -2, od=0.115, do=0.45, cieplo=1.0, gora=1.0, wejscie=0.004, wyjscie=0.15), w(0.10, "syn_gasna", -9, od=0.0, gora=0.3, wejscie=0.0005, wyjscie=0.1)]),
    "bo_laduje": (1.25, -10, [w(0.004, "br_upadek", 0, cieplo=1.0, gora=1.0, mocno=4), w(0.004, "syn_upadek", -3, od=0.0, do=1.0, dol=60, cieplo=0.6, gora=0.6, mocno=3, wyjscie=0.5), w(0.004, "lapa_uderzenie", -2, od=0.09, do=0.9, tempo=0.95, dol=70, cieplo=1.0, gora=1.0, mocno=4, wyjscie=0.4),
                              w(0.03, "syn_slupek", -9, od=0.0, wyjscie=0.2, pan=0.35), w(0.07, "siatka", -9, do=0.8, tempo=0.9, wyjscie=0.3, pan=-0.35)]),
    "bo_oczy": (0.60, -13, [w(0.002, "syn_oczy", -5, od=0.0, wejscie=0.0005, wyjscie=0.08), w(0.08, "film_bo_nie", 4, od=0.0, rowno=True, dol=80, gora=0.2, wejscie=0.002, wyjscie=0.03)]),
    "bo_lap": (0.95, -9, [w(0.002, "syn_lap", 0, od=0.0, gora=0.4, mocno=4, wejscie=0.0005, wyjscie=0.1), w(0.004, "br_zlapana", -1, cieplo=1.0, gora=0.8, mocno=4), w(0.010, "br_klasniecie", -6, do=0.25, tempo=0.8, cieplo=1.0, mocno=3, wyjscie=0.1),
                          w(0.12, "film_bo_lap", 3, od=0.0, rowno=True, dol=80, sala=0.06, wejscie=0.002, wyjscie=0.05)]),
    "bo_szczypie": (0.56, -20, [w(0.0, "syn_guma", 0, od=0.0, rowno=True, wejscie=0.002, wyjscie=0.004)]),
    "bo_pop": (0.90, -11, [w(0.002, "syn_pyk", 0, od=0.0, gora=0.3, mocno=3, wejscie=0.0005, wyjscie=0.05), w(0.002, "pop", 0, tempo=0.9, cieplo=0.6, gora=0.4, mocno=3)]),
    "bo_bum": (0.70, -9, [w(0.002, "syn_piers", -1, od=0.0, dol=60, gora=1.0, mocno=3, wejscie=0.0005, wyjscie=0.1), *_razem(0.0, "bo_bum", -1, dol=60, cieplo=0.8, gora=0.8, mocno=2), w(0.0, "film_bo_huh", -1, od=0.0, rowno=True, dol=80, gora=0.8, mocno=2, wejscie=0.002, wyjscie=0.03)]),
    "bo_cisza": (0.42, -21, [w(0.0, "film_bo_broda", 0, od=0.0, rowno=True, dol=80, cieplo=0.6, gora=1.2, wejscie=0.01, wyjscie=0.03)]),
    "bo_tuli": (1.05, -13, [*_razem(0.0, "bo_dom", 0, wyjscie=0.4), w(0.0, "film_bo_tuli", -1, od=0.0, rowno=True, dol=80, cieplo=0.4, gora=1.0, wejscie=0.002, wyjscie=0.05), w(0.10, "syn_maskotka", -9, od=0.0, wejscie=0.002, wyjscie=0.03, pan=0.15)]),
    "bo_placz": (3.55, -12, [*_razem(0.0, "bo_final", 0, mocno=1.2), w(0.24, "film_bo_szloch", -8, od=0.0, rowno=True, dol=80, gora=0.5, sala=0.12, wejscie=0.002, wyjscie=0.05),
                             w(0.02, "syn_fontanny", -14, od=0.0, wejscie=0.01, wyjscie=0.1, pan=-0.45), w(0.10, "syn_fontanny", -15, od=0.0, tempo=1.12, wejscie=0.01, wyjscie=0.1, pan=0.45)]),
    "bo_plusk": (1.05, -15, [w(0.002, "syn_plusk", 0, od=0.0, gora=0.3, wejscie=0.0005, wyjscie=0.05), w(0.34, "miau", -5, tempo=1.35, dol=300, sala=0.08, wyjscie=0.05, pan=0.2)]),
    # Big One w zagrodzie: łapie piłkę, kręci nią na palcu, ściska za mocno, płacze po niej i ociera łzy („bum” to bo_bum, tylko cicho)
    "bo_lapie": (0.30, -16, [w(0.002, "syn_lap", 0, od=0.0, do=0.35, tempo=1.25, wejscie=0.0005, wyjscie=0.08)]),
    "bo_kreci": (0.95, -21, [w(0.0, "syn_wiruje", 0, od=0.0, rowno=True, wejscie=0.005, wyjscie=0.05)]),
    "bo_peka": (0.85, -14, [w(0.002, "syn_pilka_peka", 0, od=0.0, gora=0.3, wejscie=0.0005, wyjscie=0.05)] + [w(0.05 + 0.055 * i, "syn_karta", -13 - i, tempo=(1.3, 1.6, 1.45, 1.8, 1.5, 1.7)[i], wyjscie=0.03, pan=0.25 * (-1) ** i) for i in range(6)]),  # sypią się klocki piłki
    "bo_lzy": (1.90, -17, [w(0.0, "film_bo_szloch", 0, od=0.0, rowno=True, dol=80, gora=0.6, wejscie=0.002, wyjscie=0.05), w(0.05, "syn_fontanny", -6, od=0.0, tempo=1.2, wejscie=0.02, wyjscie=0.1)]),
    "bo_ociera": (0.80, -19, [w(0.0, "syn_niuch", -2, od=0.0, wyjscie=0.01), w(0.20, "film_bo_nos", 0, od=0.0, rowno=True, dol=80, cieplo=0.5, gora=1.0, wejscie=0.002, wyjscie=0.05)]),
    # wyskakuje z obrotem i od razu gra jego muzyka; jedno strzepnięcie i ogonów jest dziewięć; ośmiu takich samych; podania i licznik w jednym nagraniu (rytm sceny); gwiazda; kapsuła w górę i na głowę;
    # patrzy na swój numer (F, As w Des-dur); „shippo ga, katte ni” (to ogon) i ten sam temat w tonacji drużyny
    "ni_wychodzi": (1.75, -13, [w(0.0, "syn_szust", -2, od=0.0, rowno=True, gora=0.4, wejscie=0.002, wyjscie=0.02), w(0.50, "syn_aksamit", 0, od=0.0, rowno=True, sala=0.08, cieplo=0.3, wejscie=0.001, wyjscie=0.3), w(0.70, "film_ni_hm", -5, od=0.0, rowno=True, dol=80, gora=0.8, wejscie=0.002, wyjscie=0.03)]),
    "ni_ogon": (1.05, -13, [w(0.0, "syn_wachlarz", 0, od=0.0, rowno=True, gora=0.4, wejscie=0.0005, wyjscie=0.1), w(0.160, "karton_pudlo", -4, do=0.3, tempo=1.5, cieplo=0.8, gora=0.6, wyjscie=0.1), w(0.162, "czas_zatrzask", -8, od=0.27, tempo=0.9, wyjscie=0.04)]),
    "ni_kopie": (0.62, -17, [w(0.0, "syn_osiem", 0, od=0.0, rowno=True, gora=0.3, wejscie=0.001, wyjscie=0.03)]),
    "ni_podanie": (1.25, -14, [w(0.0, "syn_podania", 0, od=0.0, rowno=True, gora=0.2, sala=0.06, wejscie=0.0005, wyjscie=0.1)]),
    "ni_gwiazda": (1.40, -12, [w(0.0, "syn_gwiazda", 0, od=0.0, rowno=True, sala=0.12, wejscie=0.0005, wyjscie=0.4), w(0.05, "syn_iskry", -12, od=0.0, do=1.2, tempo=1.2, wyjscie=0.5, pan=0.3)]),
    "ni_gora": (0.98, -15, [w(0.0, "syn_wzlot", 0, od=0.0, rowno=True, gora=0.2, wejscie=0.001, wyjscie=0.004)]),
    "ni_liczy": (1.10, -13, [w(0.0, "syn_licznik", 0, od=0.0, rowno=True, sala=0.06, wejscie=0.0005, wyjscie=0.1)]),
    "ni_bach": (1.55, -9, [w(0.002, "syn_bonk", -1, od=0.0, gora=0.4, mocno=2, wejscie=0.0005, wyjscie=0.1), w(0.004, "br_uderzenie", -3, do=0.7, tempo=1.05, dol=60, cieplo=1.0, gora=0.8, mocno=3, wyjscie=0.4), w(0.004, "karton_uderzenie", -4, do=0.4, tempo=1.1, cieplo=1.0, gora=0.6, mocno=3, wyjscie=0.2),
                           *_razem(0.012, "ni_akcent", 0, gora=0.3, mocno=1.5), w(0.02, "syn_stroj", -6, od=0.0, wejscie=0.0005, wyjscie=0.1, pan=0.2), w(0.34, "syn_korona", -9, od=0.0, wejscie=0.0005, wyjscie=0.2, pan=-0.1)]),
    "ni_numer": (0.85, -15, [*_razem(0.0, "ni_dziewiec", 0, wyjscie=0.4)]),
    "ni_wstyd": (3.25, -12, [*_razem(0.0, "ni_final", -1), w(0.22, "film_ni_ogon", 1, od=0.0, rowno=True, dol=80, gora=0.6, mocno=1.5, sala=0.06, wejscie=0.002, wyjscie=0.04, glos=True), w(0.30, "syn_merda", -15, od=0.0, wejscie=0.01, wyjscie=0.05)]),
    # Nine w zagrodzie: „puf”, podanie (klient gra je coraz wyżej), piłka między nogami, „klik” i ogony, które biją brawo
    "ni_puf": (0.60, -16, [w(0.0, "syn_puf9", 0, od=0.0, rowno=True, gora=0.3, wejscie=0.001, wyjscie=0.05)]),
    "ni_tok": (0.30, -16, [w(0.0, "syn_tok", 0, od=0.0, rowno=True, gora=0.2, wejscie=0.0005, wyjscie=0.05)]),
    "ni_siatka": (1.15, -16, [w(0.0, "syn_miedzy", 0, od=0.0, rowno=True, wejscie=0.0005, wyjscie=0.05)]),
    "ni_klik": (0.95, -16, [w(0.0, "syn_klik", 0, od=0.0, rowno=True, gora=0.3, wejscie=0.0005, wyjscie=0.1)]),
    "ni_ogony": (1.25, -19, [w(0.0, "syn_ogony", 0, od=0.018, rowno=True, gora=0.3, wejscie=0.001, wyjscie=0.05)]),
}

# ---------------------------------------------------------------- ROYAL ORB (kk_…): otwieranie kul za Robux w sali tronowej. Nazwy i chwile z zrodla/klient/KulaKrolaCzas.luau, gra je Dzwiek.kula. Do ostatniego uderzenia serca wszystko brzmi tak samo przy każdej klasie
def _krol(t, nazwa, db, **o):
    """lewa i prawa strona muzyki z krolewskie.py, zaczyna się dokładnie w t"""
    o = {"od": 0.018, "wejscie": 0.001, "wyjscie": 0.1, "rowno": True, **o}
    return [w(t, f"krol_{nazwa}_l", db, pan=-1, **o), w(t, f"krol_{nazwa}_p", db, pan=1, **o)]


def _syn(t, nazwa, db, **o):
    """dźwięk z synteza.py od pierwszej próbki"""
    return w(t, "syn_" + nazwa, db, **{"od": 0.0, "rowno": True, "wejscie": 0.0005, "wyjscie": 0.05, **o})


def _pyk_kuli(perla, m):
    """szybka kula pęka: „pop”, dzwoneczek i kilka klocków"""
    return [w(0.002, "pop", 0, tempo=m, cieplo=0.6, gora=0.4, mocno=3), _syn(0.0, "pyk", -4, tempo=m, gora=0.3, mocno=2), _syn(0.018, perla, 0, sala=0.14, gora=0.2, wyjscie=0.2)] + [
        w(0.04 + 0.045 * i, "syn_karta", -15 - i, tempo=1.5 + 0.1 * (i % 3), wyjscie=0.03, pan=0.35 * (-1) ** i) for i in range(4)]


def _glebokie(db, tempo=1.0):
    """głębokie uderzenie pod otwarciem kwiatu, od MYTHIC"""
    return [w(0.003, "br_uderzenie", db, do=0.8, tempo=0.85 * tempo, dol=50, cieplo=1.0, gora=0.6, mocno=3, wyjscie=0.4), w(0.003, "lapa_uderzenie", db - 3, od=0.09, do=0.9, tempo=0.9 * tempo, dol=60, cieplo=1.0, gora=0.7, mocno=3, wyjscie=0.4)]


PIATE.update({
    # sala zjeżdża przez chmury i siada; trzy pary pochodni; słup światła albo deszcz dzwoneczków; kula zawisa: „dong” i nuta, która trwa do ciszy
    "kk_sala": (1.06, -16, [_syn(0.0, "chmury", 0, wejscie=0.01, wyjscie=0.015), w(1.05, "lod_wiatr", -8, od=0.0, do=1.30, tempo=1.25, koniec=True, wejscie=0.3, wyjscie=0.02, pan=0.25)]),
    "kk_staje": (1.10, -12, [_syn(0.0, "kamien", 0, dol=60, cieplo=0.6, gora=0.8, mocno=2.5, sala=0.10, wyjscie=0.3), w(0.03, "skala_tarcie", -13, od=1.42, do=1.85, tempo=0.8, stlum=2500, wyjscie=0.3)]),
    "kk_pochodnia": (0.58, -17, [_syn(0.0, "fuch", 0, gora=0.2, sala=0.08, wyjscie=0.15)]),
    "kk_slup": (0.98, -18, [_syn(0.0, "slup", 0, sala=0.16, wejscie=0.002, wyjscie=0.2)]),
    "kk_orszak": (1.25, -17, [_syn(0.0, "orszak", 0, sala=0.16, wejscie=0.001, wyjscie=0.3)]),
    "kk_kula": (3.65, -14, [_syn(0.0, "dong", 0, sala=0.22, gora=0.2, wyjscie=0.4), w(0.0, "syn_iskry", -16, tempo=1.3, do=1.2, wyjscie=0.4, pan=0.3)]),
    # serce: sześć osobnych nagrań, C D E Fis Gis B; obręcz pęka przy trzech pierwszych
    **{f"kk_serce{i}": (0.85, -14.0 + 0.5 * i, [_syn(0.0, f"serce_kuli{i}", 0, dol=60, cieplo=0.5, gora=0.8, mocno=2, sala=0.06, wyjscie=0.15)]) for i in range(1, 7)},
    "kk_obrecz": (1.22, -17, [_syn(0.0, "obrecz", 0, sala=0.12, gora=0.2, wyjscie=0.2)]),
    # szybkie kule: zwykłe „pop” z dzwoneczkiem (EPIC wyżej), od LEGENDARY własna krótka fanfara: F, G, As, B
    "kk_peka3": (0.62, -14, _pyk_kuli("perla3", 1.0)),
    "kk_peka4": (0.62, -13.5, _pyk_kuli("perla4", 1.12)),
    "kk_duza5": (1.25, -11.5, [w(0.002, "pop", -3, tempo=0.9, cieplo=0.6, gora=0.4, mocno=3), _syn(0.0, "puf_kuli", -5, mocno=2), *_krol(0.0, "duza5", 0, dol=55, mocno=1.6, gora=0.4, wyjscie=0.3), _syn(0.23, "wynik3", -9, tempo=1.335, wyjscie=0.4)]),
    "kk_duza6": (1.30, -11, [w(0.002, "pop", -3, tempo=0.85, cieplo=0.6, gora=0.4, mocno=3), _syn(0.0, "puf_kuli", -4, tempo=0.95, mocno=2), *_krol(0.0, "duza6", 0, dol=55, mocno=1.8, gora=0.4, wyjscie=0.3), _syn(0.23, "wynik4", -9, tempo=1.498, wyjscie=0.4)]),
    "kk_duza7": (1.35, -10.5, [w(0.002, "pop", -3, tempo=0.8, cieplo=0.6, gora=0.4, mocno=3), _syn(0.0, "puf_kuli", -4, tempo=0.9, mocno=2), *_krol(0.0, "duza7", 0, dol=55, mocno=1.8, gora=0.4, wyjscie=0.3), _syn(0.23, "wynik5", -10, tempo=0.794 * 2, wyjscie=0.4), w(0.30, "syn_iskry", -12, tempo=1.2, do=1.0, wyjscie=0.4, pan=0.3)]),
    "kk_duza8": (1.40, -10, [*_glebokie(-5, 0.9), _syn(0.0, "puf_kuli", -5, tempo=0.8, mocno=2), *_krol(0.0, "duza8", 0, dol=55, mocno=2, gora=0.4, wyjscie=0.3), _syn(0.27, "wynik5", -10, tempo=0.891 * 2, wyjscie=0.4), w(0.34, "syn_iskry", -11, tempo=1.0, do=1.0, wyjscie=0.4, pan=-0.3)]),
    # DIVINE: brama; SECRET: gasną pochodnie, zaćmienie, oczy, siedem ogników (w jednym nagraniu, rytm sceny)
    "kk_brama": (0.95, -12, [*_krol(0.0, "brama", 0, dol=55, mocno=1.6, gora=0.4, wyjscie=0.2), w(0.02, "syn_iskry", -10, tempo=1.3, do=0.9, wyjscie=0.3, pan=0.25)]),
    "kk_gasnie": (1.02, -13, [_syn(0.0, "podmuch_gasnie", 0, gora=0.2, sala=0.15, wyjscie=0.2)]),
    "kk_zacmienie": (1.18, -12, [_syn(0.0, "glaz", 0, dol=50, cieplo=0.8, gora=1.0, mocno=1.5, wejscie=0.01, wyjscie=0.15), w(0.05, "skala_tarcie", -7, od=0.0, do=1.1, tempo=0.6, stlum=1600, cieplo=0.6, wejscie=0.15, wyjscie=0.3, rowno=True)]),
    "kk_oczy": (0.95, -15, [_syn(0.0, "szing", 0, sala=0.28, wyjscie=0.2), _syn(0.06, "lisi_pomruk", -6, gora=0.4, sala=0.15, wejscie=0.03, wyjscie=0.1)]),
    "kk_ognik": (1.08, -14, [_syn(0.0, "ogniki", 0, sala=0.20, gora=0.2, wyjscie=0.2)]),
    # wdech od tyłu, ucięty tuż przed otwarciem; kwiat i lot na tron (3–5 razem, od MYTHIC każda klasa ma swój lot)
    "kk_cisza": (0.315, -15, [_syn(0.306, "wsysa", 0, koniec=True, wyjscie=0.004), w(0.306, "syn_dong", -7, od=0.0, do=0.32, tempo=1.0, wspak=True, koniec=True, wejscie=0.12, wyjscie=0.004)]),
    "kk_kwiat": (0.72, -12, [_syn(0.0, "puf_kuli", 0, gora=0.3, mocno=2, wyjscie=0.15), _syn(0.012, "platki", -3, gora=0.2, sala=0.08), _syn(0.02, "wlot", -8, wejscie=0.02, wyjscie=0.02), w(0.03, "syn_iskry", -12, tempo=1.4, do=0.8, wyjscie=0.3, pan=0.3)]),
    "kk_kwiat6": (0.90, -10, [*_glebokie(-1), _syn(0.0, "puf_kuli", -2, tempo=0.9, gora=0.3, mocno=2), _syn(0.012, "platki", -5, gora=0.2), _syn(0.0, "wlot_gryfa", -5, gora=0.2, wejscie=0.03, wyjscie=0.006), w(0.30, "skrzydla", -8, od=0.40, do=1.0, tempo=1.1, cieplo=0.6, gora=0.4, wejscie=0.03, wyjscie=0.15, rowno=True)]),
    "kk_kwiat7": (1.40, -10, [*_glebokie(-3), _syn(0.0, "puf_kuli", -2, gora=0.3, mocno=2), _syn(0.012, "platki", -5, gora=0.2), _syn(0.0, "wlot_pegaza", -2, sala=0.15, wejscie=0.02, wyjscie=0.2), _syn(0.10, "harfa", -8, tempo=0.86, wyjscie=0.4, pan=0.2)]),
    "kk_kwiat8": (0.80, -9.5, [*_glebokie(0, 0.8), _syn(0.0, "puf_kuli", -4, tempo=0.75, gora=0.3, mocno=2), _syn(0.012, "platki", -6, tempo=0.84, gora=0.2), _syn(0.0, "wlot_lisicy", -4, sala=0.12, wejscie=0.03, wyjscie=0.02)]),
    # lądowanie na poduszce i fanfara klasy; od LEGENDARY jej szczyt pada razem z koroną (0,50 s), SECRET rozjaśnia się dopiero z gestem (0,92 s)
    "kk_tron3": (2.20, -12.5, [_syn(0.0, "poduszka", -5, mocno=2), *_krol(0.0, "tron3", 0, dol=55, mocno=1.3, gora=0.4), _syn(0.30, "wynik2", -10, wyjscie=0.4), w(0.34, "syn_iskry", -16, tempo=1.4, do=1.0, wyjscie=0.4, pan=0.3)]),
    "kk_tron4": (2.60, -11.5, [_syn(0.0, "poduszka", -5, mocno=2), *_krol(0.0, "tron4", 0, dol=55, mocno=1.5, gora=0.4), _syn(0.36, "wynik3", -9, wyjscie=0.4), w(0.42, "syn_iskry", -14, tempo=1.3, do=1.2, wyjscie=0.5, pan=0.3)]),
    "kk_tron5": (3.60, -10, [_syn(0.0, "poduszka", -4, mocno=2), *_krol(0.0, "tron5", 0, dol=55, mocno=1.8, gora=0.5), _syn(0.50, "wynik5", -8, wyjscie=0.4), w(0.55, "syn_iskry", -11, tempo=1.1, do=1.6, wyjscie=0.6, pan=0.3), w(0.50, "supernowa", -11, do=1.4, tempo=1.1, cieplo=1.0, gora=0.4, wyjscie=0.7)]),
    "kk_tron6": (4.30, -9, [w(0.003, "br_upadek", -2, cieplo=1.0, gora=1.0, mocno=4), w(0.003, "br_uderzenie", -2, do=1.0, tempo=0.8, dol=50, cieplo=1.0, gora=0.6, mocno=3, wyjscie=0.5), *_krol(0.0, "tron6", 0, dol=55, mocno=2.2, gora=0.5), _syn(0.50, "wynik6", -8, wyjscie=0.4),
                            w(0.50, "supernowa", -8, do=2.0, tempo=0.9, cieplo=1.0, gora=0.4, wyjscie=1.0), w(0.60, "syn_iskry", -10, tempo=0.9, wyjscie=0.6, pan=0.3), w(2.04, "syn_iskry", -11, tempo=1.2, wyjscie=0.6, pan=-0.35)]),
    "kk_tron7": (4.90, -8.5, [_syn(0.0, "poduszka", -7, mocno=2), *_krol(0.0, "tron7", 0, dol=55, mocno=2.2, gora=0.5), _syn(0.50, "wynik6", -8, wyjscie=0.4), w(0.50, "supernowa", -10, do=2.0, tempo=1.0, cieplo=0.9, gora=0.4, wyjscie=1.0), _syn(2.02, "harfa", -7, sala=0.2, wyjscie=0.5, pan=0.25),
                              w(0.58, "syn_iskry", -9, tempo=1.1, wyjscie=0.6, pan=0.35), w(2.10, "syn_iskry", -10, tempo=1.35, wyjscie=0.6, pan=-0.4)]),
    "kk_tron8": (5.40, -8, [_syn(0.0, "poduszka", -8, mocno=2), _syn(0.0, "upadek", -5, dol=45, do=1.4, gora=0.3, mocno=2, wyjscie=0.8), *_krol(0.0, "tron8", 0, dol=55, mocno=2.4, gora=0.5), _syn(0.92, "wynik6", -8, sala=0.15, wyjscie=0.4), w(0.92, "supernowa", -6, do=2.4, tempo=0.8, cieplo=1.0, gora=0.4, wyjscie=1.2),
                            w(1.00, "syn_iskry", -9, tempo=0.9, wyjscie=0.6, pan=0.35), w(2.22, "syn_iskry", -8, tempo=1.1, wyjscie=0.6, pan=-0.4), _syn(2.17, "harfa", -7, sala=0.2, wyjscie=0.5, pan=-0.2)]),
    "kk_korona": (1.35, -14, [_syn(0.0, "dzyn_korony", 0, sala=0.18, gora=0.2, wyjscie=0.4), _syn(0.0, "poduszka", -14), w(0.03, "syn_iskry", -13, tempo=1.5, do=0.9, wyjscie=0.4, pan=0.2)]),
    # gesty na tronie, sekundy z KulaKrolaGesty.luau
    "kk_gest_panda": (1.60, -12, [_syn(0.0, "ciosy", 0, gora=0.3, mocno=1.6, sala=0.06, wyjscie=0.2)] + [w(t, "karton_pudlo", -7 + i, do=0.3, tempo=1.6 - 0.15 * i, cieplo=0.9, gora=0.6, wyjscie=0.1, pan=(0.2, -0.2, 0)[i]) for i, t in enumerate((0.24, 0.46, 0.76))]),
    "kk_gest_pingwin": (1.50, -14, [_syn(0.0, "peleryna", -5, gora=0.3), *_krol(0.0, "uklon", 0, gora=0.3)]),
    "kk_gest_wilk": (2.05, -12.5, [w(0.29, "zwierzeta_cztery", 0, od=0.085, do=2.70, tempo=1.26, zwarcie=1.32, dol=200, gora=0.3, sala=0.30, wejscie=0.02, wyjscie=0.35, rowno=True), w(0.43, "lod_zamarza", -8, od=0.45, do=1.15, tempo=1.35, gora=0.4, wejscie=0.01, wyjscie=0.2, rowno=True)] + [
        w(0.43 + 0.07 * i, "lustro", -10 - i, tempo=1.0 + 0.18 * i, do=0.6, wyjscie=0.3, pan=0.4 * (-1) ** i) for i in range(4)]),
    "kk_gest_gryf": (1.75, -11, [w(0.14, "feniks_krzyk", 0, od=0.16, do=2.05, tempo=1.42, dol=250, gora=0.2, sala=0.18, wejscie=0.01, wyjscie=0.3, rowno=True)] + [
        w(t - 0.30, "skrzydla", -2, od=0.38, do=1.02, tempo=m, cieplo=0.9, gora=0.6, mocno=2, wejscie=0.03, wyjscie=0.15, rowno=True, pan=p) for t, m, p in ((0.60, 1.0, -0.2), (1.18, 1.06, 0.2))]),
    "kk_gest_pegaz": (1.75, -12, [w(0.05, "rzenie_yeti", 0, od=0.13, do=1.28, tempo=1.10, dol=200, gora=0.4, sala=0.18, wejscie=0.01, wyjscie=0.2, rowno=True), _syn(1.09, "kopyta", 0, gora=0.3, mocno=2, sala=0.15), w(1.12, "syn_iskry", -13, tempo=1.3, do=0.8, wyjscie=0.3, pan=0.3)]),
    "kk_gest_kitsune": (1.90, -13, [_syn(0.10, "siedem_dzwonkow", 0, sala=0.18, wyjscie=0.3), w(0.80, "krol_chichot", 0, od=0.0, rowno=True, dol=150, gora=0.3, sala=0.10, wejscie=0.002, wyjscie=0.03, glos=True)]),
    "kk_grupa": (2.05, -10, [*_krol(0.0, "okrzyk", 1, dol=200, gora=0.2), *_krol(0.10, "grupa", 0, dol=55, mocno=1.8, gora=0.4), _syn(0.42, "wynik4", -9, wyjscie=0.4), w(0.50, "syn_iskry", -11, tempo=1.3, do=1.2, wyjscie=0.5, pan=0.3)]),
})


# ---------------------------------------------------------------- RED THREAD (rt_…): scena starej kartki, pewna nagroda za 77 goli. Chwile: zrodla/klient/Kartka.luau, nazwy w grze: kartka_… i nitka_… w Dzwiek.luau.
# Od cięcia zza ramienia aż do kokardy wszystko jest w C-dur: czerwona kreska ożywa, pięć ściegów idzie w górę (C D E G A robi klient), litery biegną dalej, a węzeł zamyka akord.
PIATE.update({
    "rt_wiatr": (1.32, -18, [w(0.0, "syn_kartka_wiatr", 0, od=0.0, rowno=True, wejscie=0.002, wyjscie=0.01)]),
    "rt_plask": (0.50, -13, [w(0.002, "syn_kartka_plask", 0, od=0.0, cieplo=0.3, gora=0.3, wejscie=0.0005, wyjscie=0.05), w(0.002, "macka_plask", -7, do=0.2, tempo=1.6, wyjscie=0.08)]),
    "rt_odkleja": (0.46, -18, [w(0.0, "syn_kartka_odkleja", 0, od=0.0, rowno=True, wejscie=0.002, wyjscie=0.03)]),
    "rt_prostuje": (0.44, -16, [w(0.0, "syn_kartka_prostuje", 0, od=0.0, rowno=True, wejscie=0.0005, wyjscie=0.05), w(0.125, "tusz_papier", -8, dol=300, do=0.25, tempo=1.3, wyjscie=0.1)]),
    "rt_zyje": (1.00, -17, [w(0.0, "syn_nitka_zyje", 0, od=0.0, rowno=True, sala=0.06, wejscie=0.0005, wyjscie=0.2)]),
    "rt_smig": (0.55, -15, [w(0.0, "syn_nitka_smig", 0, od=0.0, rowno=True, wejscie=0.0005, wyjscie=0.05)]),
    "rt_dol": (0.95, -15, [w(0.0, "syn_kartka_dol", 0, od=0.0, rowno=True, gora=0.2, wejscie=0.0005, wyjscie=0.1)]),
    "rt_scieg": (0.62, -15, [w(0.0, "syn_scieg", 0, od=0.0, rowno=True, sala=0.05, wejscie=0.0005, wyjscie=0.15)]),
    "rt_pisze": (1.00, -14, [w(0.0, "syn_pisze", 0, od=0.0, rowno=True, sala=0.06, wejscie=0.0005, wyjscie=0.2)]),
    "rt_kokarda": (0.80, -12, [w(0.0, "syn_kokarda", 0, od=0.0, rowno=True, gora=0.2, sala=0.06, wejscie=0.0005, wyjscie=0.15), w(0.192, "syn_ting", -7, od=0.0, do=0.45, tempo=1.0, wejscie=0.0003, wyjscie=0.2)]),  # węzeł w sekundzie 0,17
})


UDERZENIA = ("naj_smoki_", "naj_szachy_", "naj_rydwan_", "naj_pociag_", "naj_skrzydla_olbrzym", "naj_skrzydla_klask", "da_bach", "da_klask", "bo_laduje", "bo_lap", "bo_bum", "ni_bach", "kk_staje", "kk_kwiat", "kk_tron", "kk_duza", "kk_gest_panda", "kk_gest_gryf")
DO_KONCA = ("mrok", "peka", "wdech", "swit", "wstecz", "zbiera", "a_cofa", "a_slizg", "naj_skrzydla_zamach", "bo_leci", "bo_szczypie", "ni_gora", "kk_sala", "kk_cisza", "rt_wiatr")  # narastają albo mają się urwać, więc bez wyciszania na końcu
NAZWY = [*ZDARZENIA, *PETLE, *TRZECIE, *CZWARTE, *PIATE]


def zloz(n):
    """→ stereo, gotowe do pliku"""
    if n in PETLE:
        x = PETLE[n]()
        x = x * 10 ** ((-21 - miks.glosnosc_calosci(x)) / 20)
        return miks.wyrownaj(x, 0, SUFIT)
    dl, cel, lista = {**ZDARZENIA, **TRZECIE, **CZWARTE, **PIATE}[n]
    x = miks.suma(dl + 6, lista, [])[: int(dl * SR)]
    b = int(min(0.25, 0.25 * dl) * SR) if n not in DO_KONCA else int(0.004 * SR if n[:2] == "a_" else 0.012 * SR)
    x[-b:] *= (np.cos(np.linspace(0, np.pi, b)) / 2 + 0.5)[:, None]
    x *= 10 ** ((cel - miks.glosnosc(x.mean(1))) / 20)
    if n.startswith(UDERZENIA):  # kopyta, figury i zderzenia: szczyty zaokrąglone (najwyżej o 5 dB), żeby ich nie ściszać w całości
        x *= min(1, 1.9 * SUFIT / abs(x).max())
        x = SUFIT * np.tanh(x / SUFIT)
    return miks.wyrownaj(np.concatenate([x, np.zeros((SR, 2))]), 0, SUFIT)[: len(x)]


synteza.brakujace()
