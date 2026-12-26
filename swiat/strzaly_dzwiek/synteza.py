# -*- coding: utf-8 -*-
"""Dźwięki policzone ze wzorów, bez generatora i bez cudzych nagrań: dzwonki, szkło, pomruk czarnej dziury, wciąganie powietrza, pazury, chór, klaskanie i cały tłum kotów.

    python swiat/strzaly_dzwiek/synteza.py            # zapisuje oryginaly/syn_*.wav (gra.py robi to samo, gdy ich brakuje)
    python swiat/strzaly_dzwiek/synteza.py syn_chor   # tylko wybrane

Każda funkcja jest powtarzalna (stałe ziarno), więc pliki zostają lokalnie, a w repo jest tylko ten kod. Mono, 48 kHz.
"""
import pathlib
import sys
import wave

import numpy as np
from scipy import signal

TU = pathlib.Path(__file__).resolve().parent
SR = 48000
TAU = 2 * np.pi


def czas(dl):
    return np.arange(int(dl * SR)) / SR


def pasmo(x, f0, f1, rzad=2):
    return signal.sosfilt(signal.butter(rzad, (f0, f1), "bandpass", fs=SR, output="sos"), x)


def dol(x, f, rzad=2):
    return signal.sosfilt(signal.butter(rzad, f, "lowpass", fs=SR, output="sos"), x)


def szum(dl, ziarno=1):
    return np.random.default_rng(ziarno).standard_normal(int(dl * SR))


def narost(t, a, dl, z=0.0):
    """Obwiednia: a sekund w górę, potem równo, z sekund do zera na końcu."""
    return np.clip(t / max(a, 1e-4), 0, 1) * (np.clip((dl - t) / z, 0, 1) if z else 1)


def ton(f, t):
    """f: stała albo tablica częstotliwości w czasie"""
    return np.sin(TAU * np.cumsum(np.broadcast_to(f, t.shape)) / SR)


def przesuwny(x, f, q=2.5):
    """Filtr pasmowy, którego środek jedzie za tablicą f (stan zmienny, próbka po próbce co 32)."""
    out, zi, k = np.zeros_like(x), np.zeros((1, 2)), 32
    for i in range(0, len(x), k):
        s = signal.butter(1, np.clip((f[i] / 2 ** (0.5 / q), f[i] * 2 ** (0.5 / q)), 30, 20000), "bandpass", fs=SR, output="sos")
        out[i:i + k], zi = signal.sosfilt(s, x[i:i + k], zi=zi)
    return out


def dzwonek(f, dl, czastki, a=0.001):
    """czastki: (krotność, głośność, czas gaśnięcia)"""
    t = czas(dl)
    return sum(g * np.sin(TAU * f * k * t) * np.exp(-t / z) for k, g, z in czastki if f * k < 20000) * np.clip(t / a, 0, 1) * np.clip((dl - t) / (0.3 * dl), 0, 1)


# ------------------------------------------------------------------ pojedyncze dźwięki do skilli
def syn_dzyn():
    """kryształek lodu; wyższe i niższe przez tempo"""
    return dzwonek(1568, 0.7, ((1, 1, 0.16), (2.76, 0.55, 0.09), (5.40, 0.35, 0.05))) + 0.25 * pasmo(szum(0.7, 3), 5000, 12000) * np.exp(-czas(0.7) / 0.006)


def syn_plim():
    """jedna czysta kropla-nuta: ton szybko dojeżdża w górę i wybrzmiewa"""
    t = czas(1.1)
    f = 1318 * (1 - 0.18 * np.exp(-t / 0.012))
    return ton(f, t) * np.exp(-t / 0.22) + 0.22 * ton(2 * f, t) * np.exp(-t / 0.10) + 0.08 * ton(3 * f, t) * np.exp(-t / 0.05)


def syn_szklo():
    """śpiewające kieliszki: czysty akord, który wstaje i mieni się dudnieniami"""
    t, x = czas(3.0), 0
    for i, (f, g) in enumerate(((784, 0.7), (1176, 0.8), (1568, 1.0), (1976, 0.55), (2352, 0.5), (3136, 0.22))):
        for j, r in enumerate((-1.7, 0.4, 2.3)):
            x = x + g * ton((f + r) * (1 + 0.0009 * np.sin(TAU * (4.1 + 0.3 * i) * t + j)), t) * (0.75 + 0.25 * np.sin(TAU * (1.1 + 0.37 * i) * t + 2 * j))
    return x * np.sin(0.5 * np.pi * np.clip(t / 1.6, 0, 1)) ** 2 * np.clip((3.0 - t) / 0.7, 0, 1)


def syn_dziura():
    """czarna dziura: niski pomruk, którego barwa krąży"""
    t, x = czas(4.0), 0
    for k in range(1, 15):
        x = x + k ** -0.8 * ton(58 * k * (1 + 0.004 * np.sin(TAU * 0.5 * t + k)), t) * (0.55 + 0.45 * np.sin(TAU * 1.25 * t - 0.55 * k)) ** 2
    wir = przesuwny(szum(4.0, 5), 420 * 2 ** (0.9 * np.sin(TAU * 1.25 * t)), 2.0)
    return np.tanh(0.6 * x) + 0.9 * wir * (0.6 + 0.4 * np.sin(TAU * 1.25 * t + 1))


def syn_bzum():
    """miękkie elektroniczne „bzum”: krąg na murawie; ton rośnie razem z rysowaniem"""
    t = czas(0.62)
    f = 150 * 2 ** (1.5 * (t / 0.62) ** 1.3)
    x = np.tanh(1.8 * (ton(f, t) + 0.5 * ton(2.01 * f, t) + 0.25 * ton(3.98 * f, t)))
    return x * np.clip(t / 0.02, 0, 1) * np.clip((0.62 - t) / 0.12, 0, 1) * (0.75 + 0.25 * np.sin(TAU * 26 * t))


def syn_ssie():
    """wszystko wsysane do środka; urywa się nagle"""
    dl = 0.75
    t = czas(dl)
    u = t / dl
    return przesuwny(szum(dl, 9), 260 * 2 ** (3.6 * u ** 1.6), 1.6) * u ** 2.6 + 0.35 * ton(110 * 2 ** (2.4 * u ** 2), t) * u ** 3


def syn_orbita():
    """coś dużego przelatuje obok: świst z dopplerem"""
    dl = 1.0
    t = czas(dl)
    s = (t - 0.5) / 0.16
    f = 520 * 2 ** (0.55 * -np.tanh(s))
    g = 1 / (1 + s ** 2)
    return (przesuwny(szum(dl, 11), 2.1 * f, 2.2) * 1.3 + 0.30 * ton(f, t) + 0.16 * ton(1.5 * f, t)) * g ** 1.2


def syn_pazur():
    """trzy pazury naraz: krótkie rozdarcia, jedno tuż za drugim"""
    x = np.zeros(int(0.5 * SR))
    for i, (od, f) in enumerate(((0.0, 5200), (0.034, 4300), (0.070, 3500))):
        t = czas(0.20)
        y = przesuwny(szum(0.20, 20 + i), f * 2 ** (-1.3 * t / 0.20), 1.8) * np.clip(t / 0.006, 0, 1) * np.exp(-t / 0.045)
        a = int(od * SR)
        x[a:a + len(y)] += y
    return x


def syn_bonk():
    """komiczne „bonk”: pusta skorupa na głowie"""
    t = czas(0.5)
    f = 410 * (1 + 0.35 * np.exp(-t / 0.018))
    return ton(f, t) * np.exp(-t / 0.09) + 0.5 * ton(2.71 * f, t) * np.exp(-t / 0.05) + 0.25 * ton(5.2 * f, t) * np.exp(-t / 0.02) + 0.3 * pasmo(szum(0.5, 4), 700, 3000) * np.exp(-t / 0.008)


def syn_iskry():
    """płytki iskier dzwonią i gasną, coraz rzadsze"""
    x, r, s = np.zeros(int(2.2 * SR)), np.random.default_rng(31), 0.0
    while s < 1.7:
        y = dzwonek(r.choice((1760, 2093, 2349, 2637, 3136, 3520)), 0.22, ((1, 1, 0.05), (2.4, 0.4, 0.03))) * r.uniform(0.4, 1) * (1 - s / 2.0)
        a = int(s * SR)
        x[a:a + len(y)] += y
        s += r.uniform(0.018, 0.05) * (1 + 1.6 * s)
    return x


# ------------------------------------------------------------------ rzadkości: ta sama figura coraz wyżej
def klawisz(f, dl, jasno=1.0):
    """klocek-dzwonek: twardy początek, okrągły środek, na telefonie słychać całość"""
    t = czas(dl)
    x = ton(f, t) * np.exp(-t / (0.30 * dl + 0.03)) + 0.42 * jasno * ton(2 * f, t) * np.exp(-t / (0.16 * dl + 0.02)) + 0.30 * jasno * ton(3.01 * f, t) * np.exp(-t / 0.05) + 0.16 * jasno * ton(5.4 * f, t) * np.exp(-t / 0.022)
    return x * np.clip(t / 0.002, 0, 1) * np.clip((dl - t) / (0.35 * dl), 0, 1)


def poloz(x, y, s, g=1.0):
    a = int(s * SR)
    n = min(len(y), len(x) - a)
    x[a:a + n] += g * y[:n]


C5 = 523.25
STOPNIE = {2: 0, 3: 2, 4: 5, 5: 7}  # półtony nad C: I, II, IV, V; piąty stopień prosi o rozwiązanie, które przynosi dopiero MYTHIC albo fanfara wyniku
KIEDY = (0.0, 0.075, 0.150)  # figura „da-da-DAA”


def awans(k):
    """da-da-DAA; z każdą klasą wyżej, gęściej i z mocniejszym dołem"""
    x = np.zeros(int(1.25 * SR))
    r = C5 * 2 ** (STOPNIE[k] / 12)
    for s, m, g, dl in zip(KIEDY, (1, 1.5, 2), (0.55, 0.65, 1.0), (0.22, 0.22, 0.95)):
        poloz(x, klawisz(r * m, dl, 0.7 + 0.1 * k), s, g)
    s = KIEDY[2]
    if k >= 3:
        poloz(x, klawisz(r * 2.52, 0.7), s, 0.40)
    if k >= 4:
        poloz(x, klawisz(r * 3, 0.7), s, 0.45)
        poloz(x, klawisz(r, 0.9), s, 0.55)
    if k >= 5:
        poloz(x, klawisz(r * 4, 0.6), s, 0.35)
        poloz(x, klawisz(r / 2, 1.0), s, 0.60)
        for i, m in enumerate((4, 5.04, 6, 8)):
            poloz(x, klawisz(r * m, 0.25, 0.4), s + 0.09 + 0.055 * i, 0.22)
    return x


def syn_awans2():
    return awans(2)


def syn_awans3():
    return awans(3)


def syn_awans4():
    return awans(4)


def syn_awans5():
    return awans(5)


def fanfara(k):
    """Wynik: rozwiązanie na C. Klasa 1 to dwie skromne nuty, wyższe mają więcej głosów i nut."""
    x = np.zeros(int(1.9 * SR))
    nuty = ((1, 1.5), (1, 1.26, 2), (1, 1.26, 1.5, 2), (1, 1.26, 1.5, 2, 2.52), (1, 1.5, 2, 2.52, 3, 4), (1, 1.5, 2, 2.52, 3, 4, 5.04, 6))[k - 1]
    for i, m in enumerate(nuty):
        ost = i == len(nuty) - 1
        poloz(x, klawisz(C5 * m, 1.1 if ost else 0.4), 0.085 * i, 0.9 if ost else 0.6)
        if k >= 3:
            poloz(x, klawisz(C5 * m / 2, 0.5), 0.085 * i, 0.30)
    s = 0.085 * (len(nuty) - 1)
    if k >= 4:
        for m in (1, 1.26, 1.5):
            poloz(x, klawisz(C5 * m, 1.2), s, 0.40)
    if k >= 5:
        for i in range(10):
            poloz(x, klawisz(C5 * (4, 5.04, 6, 8)[(i * 3) % 4], 0.2, 0.4), s + 0.12 + 0.07 * i, 0.20 * (1 - i / 12))
    return x


def syn_wynik1():
    return fanfara(1)


def syn_wynik2():
    return fanfara(2)


def syn_wynik3():
    return fanfara(3)


def syn_wynik4():
    return fanfara(4)


def syn_wynik5():
    return fanfara(5)


def syn_wynik6():
    return fanfara(6)


def syn_chor():
    """chór na „aaa”: dwanaście rozstrojonych głosów przez formanty; akord C z noną, wchodzi od razu i długo stoi. Tylko MYTHIC."""
    dl = 3.2
    t, r, x = czas(dl), np.random.default_rng(12), 0
    for f, g in ((130.8, 1.0), (196.0, 0.8), (261.6, 1.0), (329.6, 0.8), (392.0, 0.8), (523.3, 0.7), (587.3, 0.4), (659.3, 0.45)):
        for _ in range(3):
            fv = f * 2 ** (r.normal(0, 7) / 1200) * (1 + 0.006 * np.sin(TAU * r.uniform(4.6, 5.8) * t + r.uniform(0, 6)) * np.clip(t / 0.5, 0, 1))
            faza = np.cumsum(fv) / SR + r.uniform()
            x = x + g * (2 * (faza % 1) - 1) * np.clip((t - r.uniform(0, 0.03)) / 0.06, 0, 1)
    y = sum(g * pasmo(x, f - b, f + b) for f, b, g in ((730, 90, 1.0), (1150, 110, 0.75), (2600, 200, 0.40), (3400, 260, 0.22))) + 0.12 * dol(x, 500)
    return y * np.clip((dl - t) / 1.5, 0, 1) ** 1.3


def syn_mrok():
    """świat gaśnie: niski pomruk narasta 0,81 s i urywa się tuż przed złotą skorupą. G pod spodem prosi o C."""
    dl = 0.81
    t = czas(dl)
    u = t / dl
    x = sum(k ** -0.7 * ton(49 * k * (1 + 0.012 * u * np.sin(TAU * 7 * t + k)), t) for k in range(1, 14))
    return np.tanh((0.4 + 2.2 * u) * 0.5 * x) * (0.10 + 0.90 * u ** 2.0) * np.clip((dl - t) / 0.02, 0, 1) + 0.35 * przesuwny(szum(dl, 15), 180 * 2 ** (3 * u ** 2), 1.5) * u ** 3


# ------------------------------------------------------------------ trybuny
def klaps(r, f):
    n = int(0.03 * SR)
    t = np.arange(n) / SR
    return pasmo(r.standard_normal(n), 0.75 * f, min(18000, 1.9 * f)) * np.exp(-t / r.uniform(0.004, 0.009)) * np.clip(t / 0.0006, 0, 1)


def klaskanie(uderzenia, dl, ile=46, rozrzut=0.016, ziarno=7):
    """Wiele par łap klaszcze prawie razem. uderzenia: (sekunda, głośność)"""
    r = np.random.default_rng(ziarno)
    x = np.zeros(int((dl + 0.2) * SR))
    lapy = [(r.uniform(650, 1900), r.uniform(0.25, 1), r.normal(0, 0.6 * rozrzut)) for _ in range(ile)]
    for s, g in uderzenia:
        for f, gl, sp in lapy:
            poloz(x, klaps(r, f), max(0, s + sp + r.normal(0, rozrzut)), g * gl)
    n = int(dl * SR)
    x[: len(x) - n] += x[n:]  # ogon wchodzi w początek pętli
    return x[:n]


def miauki():
    """Osobne miauknięcia wycięte z nagrań: lista tablic o tej samej głośności."""
    import miks
    out = []
    for n, od, do in (("koty_osiem", 1.38, 1.80), ("koty_osiem", 3.53, 3.95), ("koty_osiem", 5.40, 5.96), ("koty_osiem", 6.65, 7.62), ("koty_osiem", 11.69, 12.18), ("koty_osiem", 12.65, 13.70), ("miau_b", 0.55, 1.62)):
        x = miks.wczytaj(n)[int(od * SR): int(do * SR)]
        x = signal.sosfilt(signal.butter(2, 180, "highpass", fs=SR, output="sos"), x)
        k = int(0.02 * SR)
        x[:k] *= np.linspace(0, 1, k)
        x[-3 * k:] *= np.linspace(1, 0, 3 * k)
        out.append(x / np.sqrt((x ** 2).max()) * 0.8)
    return out


def tlum_kotow(dl, kiedy, ziarno=3, petla=True, wys=(0.72, 1.35)):
    """kiedy: funkcja (r) → lista (sekunda, głośność, mnożnik wysokości); każde miauknięcie z innego kota. Wynik mono."""
    M, r = miauki(), np.random.default_rng(ziarno)
    n = int(dl * SR)
    x = np.zeros(n + 2 * SR)
    for s, g, w in kiedy(r):
        y = M[r.integers(len(M))]
        p = w * r.uniform(*wys)
        y = np.interp(np.arange(int(len(y) / p)) * p, np.arange(len(y)), y)
        y = dol(y, r.uniform(2500, 9000), 1)  # dalsze koty są ciemniejsze
        poloz(x, y, s, g * r.uniform(0.35, 1))
    if petla:
        x[: 2 * SR] += x[n:]
    return x[:n]


def syn_koty_tlo():
    """8 s do pętli: gwar kociej publiczności, nikt się nie wybija"""
    return tlum_kotow(8.0, lambda r: [(r.uniform(0, 8), r.uniform(0.15, 0.6), 1) for _ in range(150)])


def syn_koty_doping():
    """8 s do pętli, po dwie sekundy: klap, klap, klap-klap-klap i chóralne „miau!”"""
    def kiedy(r):
        out = [(r.uniform(0, 8), r.uniform(0.1, 0.4), 1) for _ in range(70)]
        for takt in range(4):
            out += [(2 * takt + 1.5 + abs(r.normal(0, 0.035)), 0.8, 1.05) for _ in range(16)]
        return out
    return tlum_kotow(8.0, kiedy, 5)


def syn_klaszcze():
    """8 s do pętli, 120 uderzeń na minutę: klap, klap, klap-klap-klap"""
    return klaskanie([(2 * t + s, g) for t in range(4) for s, g in ((0.0, 1), (0.5, 0.9), (1.0, 1), (1.25, 0.8), (1.5, 1))], 8.0)


def syn_koty_gol():
    """radosny wybuch: wszystkie koty naraz, potem coraz rzadziej"""
    return tlum_kotow(4.5, lambda r: [(min(4.0, r.exponential(0.75)), r.uniform(0.3, 1), r.uniform(1.0, 1.25)) for _ in range(150)], 8, petla=False)


def syn_koty_jek():
    """zawiedzione „miaooo”: miauknięcia zjeżdżają w dół"""
    M, r = miauki(), np.random.default_rng(21)
    x = np.zeros(int(2.4 * SR))
    for _ in range(46):
        y = M[r.choice((3, 5, 6))]
        n = int(1.35 * len(y))
        p = np.cumsum(np.linspace(1.0, 0.55, n)) * r.uniform(0.75, 1.1)
        y = np.interp(p[p < len(y) - 1], np.arange(len(y)), y)
        poloz(x, dol(y, r.uniform(1800, 6000), 1), abs(r.normal(0, 0.12)), r.uniform(0.3, 1))
    return x


def syn_koty_zacheta():
    """trzy klapnięcia i „miau!”: nic się nie stało, jeszcze raz"""
    x = np.zeros(int(2.4 * SR))
    poloz(x, klaskanie([(0.0, 1), (0.25, 0.9), (0.5, 1)], 1.0, ziarno=17), 0.0, 1.0)
    y = tlum_kotow(2.4, lambda r: [(0.75 + abs(r.normal(0, 0.03)), r.uniform(0.4, 1), 1.12) for _ in range(26)], 18, petla=False)
    return x / abs(x).max() + 0.9 * y / abs(y).max()


def syn_koty_hej():
    """jedno wspólne „miau!” z klapnięciem: gracz trafił klocek"""
    y = tlum_kotow(1.1, lambda r: [(0.02 + abs(r.normal(0, 0.025)), r.uniform(0.4, 1), 1.25) for _ in range(24)], 28, petla=False)
    x = np.zeros(len(y))
    poloz(x, klaskanie([(0.0, 1)], 0.5, ziarno=27), 0.02)
    return 0.8 * x / abs(x).max() + y / abs(y).max()


# ------------------------------------------------------------------ piąta runda: nowe strzały, obrony, DIVINE i SECRET
def pila(f, t, faza=0.0):
    """piła o częstotliwości stałej albo z tablicy"""
    return 2 * ((np.cumsum(np.broadcast_to(f, t.shape)) / SR + faza) % 1) - 1


def kwadrat(f, t, wyp=0.5):
    """dźwięk starej gry: prostokąt"""
    return np.where((np.cumsum(np.broadcast_to(f, t.shape)) / SR) % 1 < wyp, 1.0, -1.0)


def syn_szept():
    """wiele cieni szepcze naraz: szum przez formanty krótkich sylab, coraz gęściej, i nagle cisza; słów nie ma"""
    dl, r = 2.4, np.random.default_rng(41)
    x = np.zeros(int((dl + 0.3) * SR))
    for k in range(9):
        s, wys = r.uniform(0, 0.5), r.uniform(0.85, 1.25)
        while s < dl - 0.05:
            d = r.uniform(0.07, 0.15)
            t = czas(d)
            obw = np.sin(np.pi * np.clip(t / d, 0, 1)) ** 0.7
            if r.uniform() < 0.3:  # „s”, „sz”
                y = 0.7 * pasmo(r.standard_normal(len(t)), *((5200, 9000) if r.uniform() < 0.5 else (2800, 5600)))
            else:
                f1, f2 = r.uniform(450, 900) * wys, r.uniform(1100, 2600) * wys
                n = r.standard_normal(len(t))
                y = 1.6 * pasmo(n, 0.8 * f1, 1.25 * f1) + 1.5 * pasmo(n, 0.86 * f2, 1.16 * f2) + 0.5 * pasmo(n, 3000 * wys, 4200 * wys)
            poloz(x, y * obw, s, (0.35 + 0.65 * s / dl) * r.uniform(0.5, 1))
            s += d * r.uniform(0.9, 1.5) + (r.uniform(0.1, 0.35) if r.uniform() < 0.18 else 0)
    x = x[:int(dl * SR)]
    x[-int(0.012 * SR):] *= np.linspace(1, 0, int(0.012 * SR))
    return x


def syn_serce():
    """jedno uderzenie serca, „łup-dup”; ma składowe słyszalne na telefonie"""
    x = np.zeros(int(0.7 * SR))
    for s, f, g in ((0.0, 58, 1.0), (0.21, 70, 0.75)):
        t = czas(0.30)
        y = np.tanh(3.5 * ton(f * (1 + 1.2 * np.exp(-t / 0.018)), t) * np.exp(-t / 0.07)) + 0.5 * pasmo(szum(0.30, 6), 120, 420) * np.exp(-t / 0.03)
        poloz(x, y * np.clip((0.30 - t) / 0.05, 0, 1), s, g)
    return x


def syn_blip():
    """krótki „pik” starej gry"""
    t = czas(0.09)
    return (kwadrat(1046.5, t, 0.25) * np.exp(-t / 0.035)) * np.clip((0.09 - t) / 0.01, 0, 1)


def syn_wlacz():
    """gra się włącza: pięć prostokątnych nut w górę"""
    x = np.zeros(int(0.55 * SR))
    for i, m in enumerate((1, 1.26, 1.5, 2, 3)):
        t = czas(0.055 if i < 4 else 0.28)
        poloz(x, kwadrat(392 * m, t, 0.25 if i % 2 else 0.5) * np.exp(-t / (0.2 if i < 4 else 0.10)) * np.clip((t[-1] - t) / 0.006, 0, 1), 0.055 * i, 0.7 + 0.08 * i)
    return x


def syn_zacina():
    """obraz się zaciął: ten sam okruch dźwięku w kółko, coraz krótszy, z grubym ziarnem"""
    r, out = np.random.default_rng(51), []
    t = czas(0.075)
    ziarno = 0.7 * kwadrat(523.25, t, 0.25) + 0.5 * kwadrat(784, t) + 0.7 * np.repeat(r.uniform(-1, 1, len(t) // 24 + 1), 24)[:len(t)]
    ziarno = np.repeat(ziarno[::10], 10)[:len(t)]
    for i in range(12):
        n = int(len(t) * (1 - 0.055 * i))
        y = ziarno[:n] * (1 if i % 3 else 0.6)
        y[-60:] *= np.linspace(1, 0, 60)
        out.append(np.concatenate([y, np.zeros(int(0.006 * SR))]))
    return np.concatenate(out)


def syn_zepsute():
    """trzask zepsutych danych: szum trzymany schodkami, którego ziarno skacze"""
    r = np.random.default_rng(52)
    x = []
    for _ in range(16):
        n, z = int(r.uniform(0.012, 0.045) * SR), int(r.choice((4, 9, 18, 36, 70)))
        x.append(np.repeat(np.sign(r.uniform(-1, 1, n // z + 1)) * r.uniform(0.4, 1), z)[:n] * (r.uniform(0.5, 1) if r.uniform() > 0.15 else 0))
    x = dol(np.concatenate(x), 9000)
    return x * np.linspace(1, 0.25, len(x)) * np.clip((len(x) - np.arange(len(x))) / 400, 0, 1)


def syn_blad():
    """okno błędu: dwa tępe tony w dół"""
    x = np.zeros(int(0.42 * SR))
    for s, f, d in ((0.0, 330, 0.11), (0.12, 233, 0.26)):
        t = czas(d)
        poloz(x, dol(kwadrat(f, t) + 0.6 * kwadrat(1.5 * f, t, 0.25), 3500) * np.exp(-t / (0.6 * d)) * np.clip((d - t) / 0.02, 0, 1), s)
    return x


def syn_skok_w_ramke():
    """piłka znika w ramce i wypada z innej: zjazd, dziura 0,05 s, podjazd"""
    t = czas(0.09)
    a = kwadrat(1400 * 2 ** (-2.2 * t / 0.09), t, 0.25) * np.linspace(1, 0.5, len(t))
    b = kwadrat(500 * 2 ** (2.0 * t / 0.09), t, 0.25) * np.linspace(1, 0.2, len(t))
    return np.concatenate([a, np.zeros(int(0.03 * SR)), b])


def syn_serwo():
    """silniczek robota: krótki obrót w górę i stop"""
    t = czas(0.34)
    u = t / 0.34
    f = 170 * 2 ** (1.5 * np.sin(0.5 * np.pi * np.clip(1.3 * u, 0, 1)))
    x = 0.6 * pila(f, t) + 0.4 * pila(2.02 * f, t) + 0.25 * kwadrat(7 * f, t)
    return pasmo(x, 350, 5200) * np.clip(t / 0.015, 0, 1) * np.clip((0.34 - t) / 0.025, 0, 1) * (0.8 + 0.2 * ton(43, t))


def syn_kola():
    """koła na złączach szyn: „ta-dam, ta-dam, ta-dam, ta-dam”, 1 s"""
    x = np.zeros(int(1.05 * SR))
    for i in range(4):
        for s, g in ((0.0, 0.7), (0.075, 1.0)):
            t = czas(0.16)
            y = pasmo(szum(0.16, 60 + i), 260, 1800) * np.exp(-t / 0.018) + 0.35 * sum(np.sin(TAU * f * t) * np.exp(-t / z) for f, z in ((310, 0.05), (870, 0.045), (1430, 0.03)))
            poloz(x, y, 0.25 * i + s, g)
    return x


def syn_misa():
    """świątynna misa: miękkie uderzenie i bardzo długi, dudniący ton"""
    t, x = czas(4.0), 0
    for k, g, z in ((1, 1, 1.6), (2.71, 0.6, 1.0), (5.13, 0.25, 0.5), (8.1, 0.10, 0.25)):
        x = x + g * (np.sin(TAU * 392 * k * t) + 0.45 * np.sin(TAU * (392 * k + 1.6) * t)) * np.exp(-t / z)
    return x * np.clip(t / 0.006, 0, 1) * np.clip((4.0 - t) / 0.6, 0, 1)


def struna(f, dl, jasno=0.5, ziarno=71):
    """szarpnięta struna (Karplus-Strong), jak koto"""
    n = int(round(SR / f))
    r = np.random.default_rng(ziarno)
    pob = np.zeros(int(dl * SR))
    pob[:n] = dol(r.uniform(-1, 1, n), 1500 + 9000 * jasno)
    a = np.zeros(n + 2)
    a[0], a[n], a[n + 1] = 1, -0.4985, -0.4985
    x = signal.lfilter([1], a, pob)
    return x * np.clip((dl - czas(dl)) / (0.3 * dl), 0, 1)


def syn_koto():
    """jedna szarpnięta struna, D"""
    x = struna(587.33, 1.6, 0.6)
    return x / abs(x).max()


def syn_neon():
    """neon się zapala: dwa mrugnięcia i równe buczenie"""
    dl = 1.1
    t = czas(dl)
    x = 0
    for f, g in ((120, 1.0), (240.5, 0.8), (361, 0.5)):
        x = x + g * pila(f, t)
    mrug = np.where((t < 0.05) | ((t > 0.11) & (t < 0.16)) | (t > 0.24), 1.0, 0.02)
    mrug = signal.sosfilt(signal.butter(1, 200, "lowpass", fs=SR, output="sos"), mrug)
    return (pasmo(x, 300, 4200) + 0.3 * pasmo(szum(dl, 72), 3000, 9000) * np.exp(-((t % 0.24) / 0.02))) * mrug * np.clip((dl - t) / 0.35, 0, 1)


def syn_sonar():
    """dźwięk głębiny: czysty „ping” z echem coraz dalej"""
    x = np.zeros(int(2.6 * SR))
    t = czas(0.9)
    y = (ton(932 * (1 - 0.012 * t), t) + 0.25 * ton(1864 * (1 - 0.012 * t), t)) * np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.20)
    for i, (s, g) in enumerate(((0, 1), (0.42, 0.34), (0.84, 0.15), (1.26, 0.07))):
        poloz(x, dol(y, 6000 / (i + 1)), s, g)
    return x


def syn_harfa():
    """glissando w górę po dźwiękach C-dur z noną: 18 nut w 0,8 s"""
    x = np.zeros(int(2.0 * SR))
    st = (0, 2, 4, 7, 9)
    for i in range(18):
        f = 261.6 * 2 ** ((st[i % 5] + 12 * (i // 5)) / 12)
        poloz(x, klawisz(f, 0.9, 0.5), 0.8 * (i / 17) ** 0.85, 0.5 + 0.5 * i / 17)
    return x


def syn_kociol():
    """kocioł orkiestrowy: C z uderzeniem pałki"""
    t = czas(1.6)
    x = sum(g * np.sin(TAU * f * (1 + 0.05 * np.exp(-t / 0.03)) * t) * np.exp(-t / z) for f, g, z in ((130.8, 1, 0.45), (196.2, 0.8, 0.35), (261, 0.45, 0.25), (326, 0.3, 0.18), (392, 0.2, 0.14)))
    return x + 0.5 * pasmo(szum(1.6, 73), 150, 1500) * np.exp(-t / 0.02)


def blacha(f, dl, glosy=3, ziarno=81):
    """trąbka z klocków: piła, której jasność otwiera się razem z dźwiękiem"""
    t, r = czas(dl), np.random.default_rng(ziarno)
    x = sum(pila(f * 2 ** (r.normal(0, 5) / 1200) * (1 + 0.004 * np.sin(TAU * 5.4 * t) * np.clip(t / 0.4 - 0.5, 0, 1)), t, r.uniform()) for _ in range(glosy))
    j = np.clip(t / 0.07, 0, 1) * (0.55 + 0.45 * np.exp(-t / 0.5))
    return (dol(x, 1300) * (1 - 0.7 * j) + 0.7 * j * dol(x, 5200)) * np.clip(t / 0.018, 0, 1) * np.clip((dl - t) / min(0.35, 0.5 * dl), 0, 1)


def syn_slonce():
    """fanfara wschodu słońca: „ta-ta-taaa”, akord C-dur na trąbkach"""
    x = np.zeros(int(2.5 * SR))
    for s, dl, tony, g in ((0.0, 0.13, (392, 523.25), 0.7), (0.15, 0.13, (392, 523.25), 0.75), (0.30, 2.1, (261.6, 392, 523.25, 659.3, 784, 1046.5), 1.0)):
        for i, f in enumerate(tony):
            poloz(x, blacha(f, dl, ziarno=81 + i), s, g * (1 if len(tony) == 2 else 0.62))
    return x


def syn_upadek():
    """coś ogromnego spada na ziemię: huk ze zjazdem w dół, trzask skał i długi pomruk; pełno składowych 100–700 Hz"""
    dl = 2.8
    t = czas(dl)
    f = 46 + 95 * np.exp(-t / 0.07)
    hu = np.tanh(5 * ton(f, t) * np.exp(-t / 0.40)) + 0.8 * np.tanh(4 * ton(2.03 * f, t) * np.exp(-t / 0.28))
    sk = pasmo(szum(dl, 91), 160, 1300) * np.exp(-t / 0.16) * 2.2 + pasmo(szum(dl, 92), 1300, 7000) * np.exp(-t / 0.05) * 1.2
    r, gruz = np.random.default_rng(93), np.zeros(len(t))
    for _ in range(70):
        s = 0.10 + r.exponential(0.5)
        if s < dl - 0.2:
            y = pasmo(r.standard_normal(int(0.09 * SR)), 260 * r.uniform(0.7, 2), 1500 * r.uniform(0.7, 2)) * np.exp(-czas(0.09) / 0.016)
            poloz(gruz, y, s, r.uniform(0.3, 1.1) * np.exp(-s / 1.1))
    pom = pasmo(szum(dl, 94), 80, 330) * np.exp(-t / 0.9) * 1.3
    return (hu + sk + gruz + pom) * np.clip(t / 0.001, 0, 1) * np.clip((dl - t) / 0.6, 0, 1)


def chor(akord, dl, ziarno, wejscie=0.05, formanty=((730, 90, 1.0), (1150, 110, 0.75), (2600, 200, 0.40), (3400, 260, 0.22)), gasnie=1.4):
    """wiele rozstrojonych głosów przez formanty samogłoski; akord: (częstotliwość, głośność)"""
    t, r, x = czas(dl), np.random.default_rng(ziarno), 0
    for f, g in akord:
        for _ in range(4):
            fv = f * 2 ** (r.normal(0, 7) / 1200) * (1 + 0.006 * np.sin(TAU * r.uniform(4.6, 5.8) * t + r.uniform(0, 6)) * np.clip(t / 0.5, 0, 1))
            x = x + g * pila(fv, t, r.uniform()) * np.clip((t - r.uniform(0, 0.03)) / wejscie, 0, 1)
    return (sum(g * pasmo(x, f - b, f + b) for f, b, g in formanty) + 0.12 * dol(x, 500)) * np.clip((dl - t) / gasnie, 0, 1) ** 1.3


def syn_chor_jasny():
    """DIVINE: anielski chór, akord C-dur, który po 0,85 s wznosi się o kwartę i wraca wyżej"""
    dl, x = 4.0, np.zeros(int(4.2 * SR))
    A = ((880, 110, 1.0), (1300, 130, 0.8), (2900, 220, 0.45), (3700, 280, 0.25))
    for s, d, ton_, g in ((0.0, 1.05, (1, 1.26, 1.5, 2, 2.25), 0.85), (0.85, 0.75, (1.335, 1.68, 2, 2.67), 0.9), (1.42, 2.6, (1, 1.5, 2, 2.52, 3, 4), 1.0)):
        poloz(x, chor([(261.63 * m, 0.8 if m < 2 else 1.0) for m in ton_], d, 101 + int(10 * s), formanty=A, gasnie=0.35 if d < 2 else 1.5), s, g)
    return x[:int(dl * SR)]


def syn_chor_mrok():
    """SECRET: niskie męskie „ooo” w c-moll, które po 1,5 s rozjaśnia się w C-dur"""
    x = np.zeros(int(4.8 * SR))
    O_ = ((430, 70, 1.0), (820, 90, 0.75), (2400, 200, 0.22), (3200, 260, 0.12))
    poloz(x, chor([(65.4, 0.8), (98, 0.8), (130.8, 1), (155.6, 1), (196, 0.9), (261.6, 0.6), (311.1, 0.5)], 1.95, 111, formanty=O_, gasnie=0.45), 0, 0.9)
    poloz(x, chor([(130.8, 1), (196, 0.8), (261.6, 1), (329.6, 1), (392, 0.9), (523.3, 0.9), (659.3, 0.7), (784, 0.5)], 3.2, 112, wejscie=0.16, gasnie=1.7), 1.5, 1.0)
    return x


def syn_awans7():
    """DIVINE: da-da-DAA oktawę wyżej i odpowiedź jeszcze wyżej"""
    x = np.zeros(int(3.0 * SR))
    for s, m, g, dl in ((0.0, 2, 0.6, 0.22), (0.075, 3, 0.7, 0.22), (0.15, 4, 1.0, 1.2), (0.85, 2.67, 0.6, 0.25), (0.95, 4, 0.7, 0.25), (1.05, 5.34, 0.8, 0.5), (1.32, 3, 0.6, 0.22), (1.40, 4, 0.7, 0.22), (1.48, 6, 1.0, 1.4)):
        poloz(x, klawisz(C5 * m / 1.0, dl, 0.8), s, g)
        poloz(x, klawisz(C5 * m / 2, dl, 1.0), s, 0.8 * g)
    return x


def syn_awans8():
    """SECRET: ta sama figura wspak i w dół, c-moll; potem z głębi wraca właściwa, w C-dur"""
    x = np.zeros(int(4.2 * SR))
    for s, m, g, dl in ((0.0, 2, 1.0, 0.9), (0.16, 1.5, 0.8, 0.5), (0.32, 1, 0.9, 0.9), (0.60, 1.189, 0.7, 0.6), (0.80, 0.944, 0.7, 0.8),
                        (1.35, 1, 0.6, 0.25), (1.43, 1.5, 0.7, 0.25), (1.51, 2, 1.0, 1.6), (1.51, 2.52, 0.6, 1.4), (1.51, 3, 0.6, 1.4), (1.60, 4, 0.5, 1.4), (1.70, 5.04, 0.4, 1.2)):
        poloz(x, klawisz(C5 * m, dl, 1.0), s, g)
        poloz(x, klawisz(C5 * m / 2, dl, 0.8), s, 0.7 * g)
    return x


def syn_swit():
    """przed DIVINE: światło wstaje, jasny szum i ton pną się 0,78 s i urywają"""
    dl = 0.78
    t = czas(dl)
    u = t / dl
    x = sum(g * ton(f * 2 ** (1.0 * u ** 1.5), t) for f, g in ((392, 0.7), (588, 0.6), (784, 0.7), (1176, 0.4)))
    return (x * 0.4 * (0.7 + 0.3 * np.sin(TAU * 13 * t)) + 0.9 * przesuwny(szum(dl, 121), 900 * 2 ** (3 * u ** 1.4), 1.8)) * u ** 1.6 * np.clip((dl - t) / 0.012, 0, 1)


WSZYSTKIE = {n: f for n, f in list(globals().items()) if n.startswith("syn_")}


def zrob(nazwy=None):
    (TU / "oryginaly").mkdir(exist_ok=True)
    for n in nazwy or WSZYSTKIE:
        x = WSZYSTKIE[n]()
        x = 0.7 * x / abs(x).max()
        with wave.open(str(TU / "oryginaly" / f"{n}.wav"), "wb") as f:
            f.setnchannels(1), f.setsampwidth(2), f.setframerate(SR)
            f.writeframes((x * 32767).round().astype("<i2").tobytes())


def brakujace():
    n = [n for n in WSZYSTKIE if not (TU / "oryginaly" / f"{n}.wav").exists()]
    if n:
        zrob(n)


if __name__ == "__main__":
    zrob(sys.argv[1:])
    print("zrobione:", *(sys.argv[1:] or WSZYSTKIE))
