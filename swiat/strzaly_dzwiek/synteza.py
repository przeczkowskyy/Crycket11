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


# ------------------------------------------------------------------ siódma runda (czwarte nagranie): karty, figury, ostroga, bęben, ołówek, wielki dzwon, korzenie
def trzask(dl, f, z, ziarno, q=0.5):
    """krótki trzask: szum w paśmie wokół f, gaśnie w z sekund"""
    t = czas(dl)
    return pasmo(szum(dl, ziarno), f * (1 - q), min(19000, f * (1 + q))) * np.exp(-t / z) * np.clip(t / 0.0004, 0, 1)


def syn_karta():
    """jedna karta: krótkie tarcie palca i ostry trzask sprężystego kartonika"""
    x, t = np.zeros(int(0.22 * SR)), czas(0.035)
    poloz(x, pasmo(szum(0.035, 201), 3000, 9000) * (t / 0.035) ** 2, 0.0, 0.25)
    poloz(x, trzask(0.15, 3600, 0.006, 202, 0.7) + 0.9 * trzask(0.15, 1250, 0.013, 203) + 0.35 * dzwonek(760, 0.15, ((1, 1, 0.016), (2.3, 0.5, 0.008))), 0.033)
    return x


def syn_tasuje():
    """tasowanie talii: karty wpadają jedna między drugą, coraz gęściej, potem most i równe „frrr”"""
    x, r, s, i = np.zeros(int(1.0 * SR)), np.random.default_rng(204), 0.01, 0
    while s < 0.93:
        most = s > 0.58
        y = trzask(0.04, r.uniform(2200, 4200), r.uniform(0.0025, 0.005), 300 + i, 0.6) + (0.4 if most else 0.8) * trzask(0.04, r.uniform(800, 1500), 0.008, 400 + i)
        poloz(x, y, s, (0.75 * (0.93 - s) / 0.35 + 0.15 if most else 0.45 + 0.55 * s / 0.58) * r.uniform(0.7, 1))
        s += (0.0105 if most else 0.031 - 0.021 * s / 0.58) * r.uniform(0.85, 1.15) + (0.06 if not most and s > 0.565 else 0)
        i += 1
    t = czas(1.0)
    return x + 0.05 * pasmo(szum(1.0, 205), 2500, 8000) * np.sin(np.pi * t) ** 2


def syn_furkot():
    """coś płaskiego wiruje w powietrzu (karta, kapelusz): „frrrr”, które zwalnia"""
    dl = 1.2
    t = czas(dl)
    faza = np.cumsum(27 * 2 ** (-1.0 * t / dl)) / SR
    x = przesuwny(szum(dl, 206), 950 * (1 + 0.45 * np.sin(TAU * faza / 2)), 1.5) + 0.35 * pasmo(szum(dl, 207), 2500, 6500)
    return x * (0.10 + np.abs(np.sin(np.pi * faza)) ** 3) * np.clip(t / 0.05, 0, 1) * np.clip((dl - t) / 0.25, 0, 1)


def syn_figura():
    """kamienna figura staje na szachownicy: ciężkie „tok”; składowe 350–1700 Hz słychać na telefonie"""
    dl = 0.6
    t = czas(dl)
    w = 1 + 0.15 * np.exp(-t / 0.010)
    x = sum(g * ton(f * w, t) * np.exp(-t / z) for f, g, z in ((115, 0.7, 0.080), (366, 0.95, 0.036), (642, 0.85, 0.029), (1062, 0.55, 0.020), (1737, 0.35, 0.012)))
    return x + 0.9 * pasmo(szum(dl, 208), 250, 2800) * np.exp(-t / 0.016) + 0.9 * pasmo(szum(dl, 209), 120, 900) * np.exp(-t / 0.08)


def syn_kafle():
    """fala kamiennych kafli: klekot przelatuje przez planszę, gęstnieje i rozchodzi się"""
    x, r = np.zeros(int(1.25 * SR)), np.random.default_rng(210)
    for i in range(64):
        s = np.clip(r.normal(0.42, 0.20), 0.01, 1.1)
        f = r.uniform(520, 1500)
        y = dzwonek(f, 0.10, ((1, 1, 0.014), (1.72, 0.6, 0.010), (2.9, 0.3, 0.006))) + 0.6 * trzask(0.10, 2.2 * f, 0.004, 500 + i)
        poloz(x, y, s, r.uniform(0.3, 1) * np.exp(-((s - 0.42) / 0.38) ** 2))
    return x


def syn_ostroga():
    """but i ostroga: głuchy krok, a za nim cztery drobne brzęki blaszanego kółka"""
    x, t, r = np.zeros(int(0.8 * SR)), czas(0.25), np.random.default_rng(1)
    poloz(x, np.tanh(3 * ton(105 * (1 + 0.5 * np.exp(-t / 0.012)), t)) * np.exp(-t / 0.05) + 1.3 * pasmo(szum(0.25, 211), 220, 1500) * np.exp(-t / 0.018), 0.0, 1.2)
    for s, g in ((0.04, 0.6), (0.13, 0.9), (0.24, 0.6), (0.36, 0.35)):
        for k in range(5):  # drobne zderzenia blaszek, każde trochę inne
            y = dzwonek(4950 * 2 ** r.uniform(-0.6, 0.9), 0.30, ((1, 1, 0.075), (1.483, 0.8, 0.050), (2.117, 0.6, 0.035), (2.93, 0.3, 0.02)))
            poloz(x, y + 0.9 * trzask(0.30, 7000, 0.003, 212 + k), s + r.uniform(0, 0.05), g * r.uniform(0.3, 1))
    return x


def syn_harmonijka():
    """harmonijka na pustkowiu: dwa stroiki podjeżdżają, schodzą o ton i wracają, a dłoń robi „łaaa-łaaa” (własny motyw)"""
    x = np.zeros(int(2.6 * SR))
    for s, d, tony, g in ((0.0, 0.62, (659.3, 784.0), 0.85), (0.58, 0.42, (587.3, 740.0), 0.8), (0.96, 1.4, (659.3, 987.8), 1.0)):
        t, y = czas(d), 0
        zg = 2 ** ((-0.9 * np.exp(-t / 0.06) + 0.10 * np.sin(TAU * 5.6 * t) * np.clip(t / 0.25 - 0.6, 0, 1)) / 12)
        for i, f in enumerate(tony):
            for r in (0.9988, 1.0012):  # dwie blaszki obok siebie: lekkie falowanie
                faza = (np.cumsum(f * r * zg) / SR + 0.21 * i) % 1
                y = y + np.where(faza < 0.5, 1 - 2 * faza, 0) * (0.8 + 0.2 * np.sin(TAU * 7 * t + i))
        y = signal.sosfilt(signal.butter(2, 250, "highpass", fs=SR, output="sos"), y - y.mean())
        dlon = 0.5 + 0.5 * np.sin(TAU * 3.5 * t - 1.2)
        y = dol(y, 1400) * (1 - 0.8 * dlon) + 0.8 * dol(y, 7000) * dlon + 0.6 * pasmo(y, 1700, 3000) * dlon + 0.2 * pasmo(szum(d, 213), 900, 6000) * (0.4 + 0.6 * dlon)
        poloz(x, y * np.clip(t / 0.04, 0, 1) * np.clip((d - t) / min(0.35, 0.4 * d), 0, 1), s, g)
    return x


def syn_beben():
    """werbel marszowy: suche „tam” z drżącymi sprężynami"""
    dl = 0.42
    t = czas(dl)
    f = 1 + 0.35 * np.exp(-t / 0.014)
    x = 1.0 * ton(188 * f, t) * np.exp(-t / 0.060) + 0.7 * ton(331 * f, t) * np.exp(-t / 0.045) + 0.35 * ton(512 * f, t) * np.exp(-t / 0.03)
    return x + 0.9 * pasmo(szum(dl, 214), 1500, 9000) * np.exp(-t / 0.055) + 0.8 * pasmo(szum(dl, 215), 400, 2500) * np.exp(-t / 0.010)


def syn_gong():
    """gong palankinu: miękkie uderzenie, z którego dopiero po chwili rozkwita blask"""
    dl, r = 3.4, np.random.default_rng(216)
    t, x = czas(dl), 0
    for i in range(26):
        f = 165 * 2 ** (4.1 * i / 25) * r.uniform(0.97, 1.03)
        rosnie = 0.004 + 0.16 * (i / 25)
        x = x + (0.9 - 0.022 * i) * r.uniform(0.6, 1) * np.sin(TAU * f * t + r.uniform(0, 6)) * (1 - np.exp(-t / rosnie)) * np.exp(-t / (1.5 - 1.15 * i / 25)) * (1 + 0.25 * np.sin(TAU * r.uniform(1.5, 5) * t))
    return (x + 1.6 * pasmo(szum(dl, 217), 120, 700) * np.exp(-t / 0.03)) * np.clip((dl - t) / 0.8, 0, 1)


def syn_pozyt():
    """jedna nuta pozytywki: sprężyste piórko, krótki brzęk i ciepły ogon (E6)"""
    x = dzwonek(1318.5, 1.3, ((1, 1, 0.42), (2.0, 0.16, 0.20), (3.93, 0.22, 0.06), (6.27, 0.16, 0.03)))
    return x + 0.12 * trzask(1.3, 4200, 0.003, 218)


def syn_olowek():
    """ołówek pisze jeden znak: cztery pociągnięcia grafitu po papierze, 0,36 s"""
    x, r, s = np.zeros(int(0.42 * SR)), np.random.default_rng(219), 0.0
    for d, f, g in ((0.080, 4700, 0.9), (0.072, 5900, 0.8), (0.078, 4400, 1.0), (0.095, 5400, 0.9)):
        t = czas(d)
        ziarno = dol(np.repeat(r.uniform(0.4, 1, len(t) // 92 + 2), 92)[:len(t)], 3000, 1)  # szorstki papier: grafit przeskakuje po włóknach
        y = (pasmo(r.standard_normal(len(t)), f / 2.33, 2.33 * f) + 0.7 * pasmo(r.standard_normal(len(t)), 300, 1300)) * ziarno
        poloz(x, y * np.sin(np.pi * np.clip(t / d, 0, 1)) ** 0.4, s, g)
        poloz(x, trzask(0.03, 700, 0.005, 280 + int(1000 * s)), s, 0.7 * g)
        s += 0.092
    return x


def syn_rozdarcie():
    """gruby papier pęka: gęste, suche trzaski włókien, coraz wyżej"""
    dl, r, s, i = 0.75, np.random.default_rng(221), 0.0, 0
    x, t = np.zeros(int((dl + 0.1) * SR)), czas(dl)
    while s < dl - 0.05:
        poloz(x, trzask(0.02, r.uniform(0.6, 1.6) * 2100 * 2 ** (1.5 * s / dl), r.uniform(0.3, 1) * 0.006, 600 + i % 90, 0.58), s, r.exponential(0.5))
        s += r.exponential(0.0011)
        i += 1
    mig = np.repeat(r.uniform(0, 1, len(t) // 65 + 2), 65)[:len(t)] ** 3.5
    x[:len(t)] += 0.2 * pasmo(r.standard_normal(len(t)), 1300, 12000) * mig
    return x[:len(t)] * np.clip(t / 0.004, 0, 1) * np.clip((dl - t) / 0.05, 0, 1) * (0.7 + 0.5 * t / dl)


def syn_bong():
    """ogromny dzwon świątyni: belka uderza w spiż i ton długo dudni; najgłośniejsze składowe 350–1500 Hz, żeby BONG grał też z telefonu"""
    dl, x = 5.0, 0
    t = czas(dl)
    for f, g, z, r in ((116.5, 0.9, 3.2, 0.5), (233, 0.8, 2.8, 0.9), (277, 0.55, 2.4, 1.3), (349, 0.9, 2.2, 1.1), (466, 1.0, 1.9, 1.6), (587, 0.8, 1.4, 1.9), (740, 0.7, 1.0, 2.3), (932, 0.55, 0.75, 2.9), (1175, 0.42, 0.5, 3.3), (1480, 0.30, 0.32, 4.1), (2217, 0.16, 0.14, 5.0)):
        x = x + g * (np.sin(TAU * f * t) + 0.6 * np.sin(TAU * (f + r) * t)) * np.exp(-t / z)
    belka = 1.6 * pasmo(szum(dl, 223), 150, 900) * np.exp(-t / 0.022) + 1.2 * np.tanh(3 * ton(88 * (1 + 0.8 * np.exp(-t / 0.02)), t)) * np.exp(-t / 0.09)
    return (x * np.clip(t / 0.0015, 0, 1) + belka) * np.clip((dl - t) / 1.2, 0, 1)


def syn_korzen():
    """korzeń wyrywa się z ziemi: trzask, skrzypienie włókien coraz szybciej i drugi trzask"""
    dl, r, s = 0.85, np.random.default_rng(224), 0.03
    x, i = np.zeros(int((dl + 0.2) * SR)), 0
    while s < dl - 0.08:  # włókno puszcza i łapie: każdy przeskok pobudza drewno
        u, tt = s / dl, czas(0.06)
        y = sum(g * np.sin(TAU * f * (1 + 0.12 * u) * tt + i) * np.exp(-tt / z) for f, g, z in ((235, 1, 0.0070), (430, 0.9, 0.0058), (730, 0.8, 0.0041), (1270, 0.5, 0.0029)))
        poloz(x, y, s, r.uniform(0.5, 0.9) * np.sin(np.pi * min(1, 0.12 + u)) ** 0.7)
        s += r.uniform(0.86, 1.14) / (28 + 45 * u)
        i += 1
    for s, g, k in ((0.0, 1.5, 0), (0.17, 0.8, 1), (0.44, 1.0, 2), (0.70, 1.3, 3)):
        poloz(x, trzask(0.12, 1500, 0.007, 700 + k, 0.8) + 0.8 * trzask(0.12, 480, 0.020, 710 + k, 0.6), s, 1.4 * g)
    t = czas(dl + 0.2)
    return x + 0.35 * pasmo(szum(dl + 0.2, 225), 140, 700) * np.exp(-((t - 0.25) / 0.3) ** 2)


def syn_klap():
    """KŁAP! puste paszczęki zatrzaskują się: dwa twarde stuki prawie naraz i echo pustej dyni"""
    x = np.zeros(int(0.55 * SR))
    for s, m, g in ((0.0, 1.0, 1.0), (0.014, 1.19, 0.8)):
        t = czas(0.5)
        y = sum(a * ton(f * m * (1 + 0.15 * np.exp(-t / 0.008)), t) * np.exp(-t / z) for f, a, z in ((205, 1.0, 0.070), (430, 1.0, 0.050), (790, 0.8, 0.032), (1290, 0.55, 0.018)))
        poloz(x, y + 1.7 * trzask(0.5, 1900, 0.006, 226 + int(100 * s), 0.7), s, g)
    return x


def syn_sprezyna():
    """„boing”: trzonek kosy drży w murawie, coraz wolniej"""
    dl = 1.0
    t = czas(dl)
    drga = np.sin(TAU * np.cumsum(17 * 2 ** (-0.6 * t / dl)) / SR)
    f = 215 * 2 ** (0.42 * drga * np.exp(-t / 0.33))
    x = ton(f, t) + 0.6 * ton(2.76 * f, t) + 0.35 * ton(5.4 * f, t) + 0.25 * pila(f, t)
    return pasmo(x, 160, 4200) * np.clip(t / 0.003, 0, 1) * np.exp(-t / 0.30) * (0.7 + 0.3 * drga)


def syn_pstryk():
    """pstryknięcie palcami: krótkie tarcie i suchy strzał z odbiciem od dłoni"""
    x, t = np.zeros(int(0.30 * SR)), czas(0.03)
    poloz(x, pasmo(szum(0.03, 227), 1500, 6000) * (t / 0.03) ** 1.5, 0.0, 0.18)
    poloz(x, 1.4 * trzask(0.25, 1900, 0.0045, 228, 0.5) + dzwonek(1650, 0.25, ((1, 0.8, 0.012), (1.6, 0.6, 0.008), (2.7, 0.3, 0.004))), 0.028)
    poloz(x, trzask(0.2, 1300, 0.018, 229), 0.034, 0.35)
    return x


def syn_fwump():
    """ogień zapala się w pustej dyni: miękkie „fwump”"""
    dl = 0.7
    t = czas(dl)
    x = przesuwny(szum(dl, 230), 240 + 900 * np.exp(-((t - 0.07) / 0.07) ** 2), 1.1) * 2.2 + 0.5 * pasmo(szum(dl, 231), 1200, 4500) * np.exp(-((t - 0.06) / 0.05) ** 2)
    return (x + 0.8 * ton(70 + 70 * np.exp(-t / 0.06), t)) * np.clip(t / 0.045, 0, 1) ** 1.5 * np.exp(-np.clip(t - 0.06, 0, 9) / 0.14)


def syn_tok():
    """TAP TAP TAP: jedno stuknięcie, drewniana płytka, krótka i czysta (C5); klient gra ją coraz wyżej"""
    return klawisz(C5, 0.20, 0.8) + 0.6 * trzask(0.20, 1800, 0.004, 240)


def syn_moc():
    """POWER UP!: błysk pnie się 0,16 s i zamienia w jasny, mocny akord"""
    x, t = np.zeros(int(1.2 * SR)), czas(0.16)
    poloz(x, przesuwny(szum(0.16, 241), 700 * 2 ** (3.2 * t / 0.16), 1.6) * (t / 0.16) ** 1.5, 0.0, 0.9)
    for i, m in enumerate((1, 1.5, 2, 3)):
        poloz(x, klawisz(C5 * m, 0.16, 1.0), 0.02 + 0.034 * i, 0.45 + 0.1 * i)
    for i, (m, g) in enumerate(((0.5, 0.8), (1, 0.9), (1.5, 0.8), (2, 1.0), (2.52, 0.7), (3, 0.7), (4, 0.5))):
        poloz(x, klawisz(C5 * m, 1.0, 1.0), 0.16, g)
        poloz(x, blacha(C5 * m, 0.55, 2, 242 + i), 0.16, 0.3 * g)
    return x


def syn_ojej():
    """zabrakło: ktoś wzdycha „o-ooo”, miękko i w dół"""
    x = np.zeros(int(0.85 * SR))
    for s, d, f0, f1, g in ((0.0, 0.20, 466, 440, 0.8), (0.22, 0.55, 392, 300, 1.0)):
        t = czas(d)
        f = f0 * (f1 / f0) ** (t / d) ** 1.4 * (1 + 0.007 * np.sin(TAU * 5.2 * t))
        y = pila(f, t)
        y = pasmo(y, 380, 560) + 0.5 * pasmo(y, 760, 980) + 0.12 * pasmo(y, 2300, 2700) + 0.5 * ton(f, t)
        poloz(x, y * np.clip(t / 0.03, 0, 1) * np.clip((d - t) / (0.55 * d), 0, 1), s, g)
    return x


def syn_rekord():
    """nowy rekord szczęścia: cztery jasne nuty w górę, ostatnia zostaje z akordem"""
    x = np.zeros(int(1.0 * SR))
    for s, m, g, dl in ((0.0, 1.5, 0.6, 0.25), (0.065, 2, 0.7, 0.25), (0.13, 2.52, 0.8, 0.3), (0.195, 3, 1.0, 0.8), (0.195, 2, 0.5, 0.7), (0.195, 4, 0.35, 0.7)):
        poloz(x, klawisz(C5 * m, dl, 0.8), s, g)
    return x


def syn_blup():
    """duża bańka nabiera powietrza: miękkie „bluup”, które pnie się o ponad oktawę"""
    dl = 0.45
    t = czas(dl)
    f = 210 * 2 ** (1.3 * (t / dl) ** 1.6)
    x = ton(f, t) + 0.40 * ton(2 * f, t) + 0.15 * ton(3.02 * f, t)
    return x * np.clip(t / 0.045, 0, 1) ** 1.3 * np.clip((dl - t) / 0.08, 0, 1) * (0.7 + 0.3 * np.sin(TAU * 17 * t))


def syn_tsss():
    """gorące dotyka chłodnego: krótkie „tsss”"""
    dl = 0.40
    t = czas(dl)
    x = pasmo(szum(dl, 250), 4200, 11000) + 0.6 * pasmo(szum(dl, 251), 1800, 4200) * np.exp(-t / 0.03)
    return x * np.clip(t / 0.002, 0, 1) * np.exp(-t / 0.075) + 0.5 * trzask(dl, 2400, 0.004, 252)


def syn_skora():
    """naciągany skórzany pasek: włókna puszczają i łapią coraz szybciej"""
    dl, r, s = 0.24, np.random.default_rng(253), 0.002
    x, i = np.zeros(int(0.32 * SR)), 0
    while s < dl - 0.02:
        u, tt = s / dl, czas(0.03)
        y = sum(g * np.sin(TAU * f * (1 + 0.25 * u) * tt + i) * np.exp(-tt / z) for f, g, z in ((410, 1, 0.0060), (880, 0.9, 0.0045), (1650, 0.6, 0.0030), (2700, 0.3, 0.0020)))
        poloz(x, y, s, r.uniform(0.6, 1.0) * np.sin(np.pi * min(1, 0.15 + 0.85 * u)))
        s += r.uniform(0.88, 1.12) / (85 + 90 * u)
        i += 1
    t = czas(0.32)
    return x + 0.12 * pasmo(szum(0.32, 254), 900, 3500) * np.exp(-((t - 0.12) / 0.07) ** 2)


def syn_chuch():
    """chuchnięcie na zmarznięte łapki: ciepłe, bezdźwięczne „haaa”"""
    dl = 0.34
    t, n = czas(dl), szum(dl, 261)
    x = 1.3 * pasmo(n, 600, 900) + pasmo(n, 1000, 1400) + 0.35 * pasmo(n, 2300, 3000) + 0.10 * pasmo(n, 4500, 8000)
    return x * np.clip(t / 0.07, 0, 1) ** 1.2 * np.clip((dl - t) / 0.17, 0, 1) ** 1.3


def syn_bu():
    """duszek mówi „bu!”: puszczają wargi i leci krótkie, okrągłe „u”, które na końcu opada"""
    dl = 0.26
    t = czas(dl)
    f = 330 * np.minimum(1, 0.80 + 4 * t) * 2 ** (-0.45 * np.clip((t - 0.10) / 0.16, 0, 1) ** 1.3) * (1 + 0.012 * np.sin(TAU * 9 * t))
    y = pila(f, t)
    y = pasmo(y, 250, 420) + 0.8 * pasmo(y, 640, 900) + 0.15 * pasmo(y, 2100, 2500) + 0.5 * ton(f, t)
    return y * np.clip(t / 0.018, 0, 1) * np.clip((dl - t) / 0.12, 0, 1) + 0.6 * pasmo(szum(dl, 262), 200, 700) * np.exp(-t / 0.012)


def syn_niuch():
    """krótkie pociągnięcie nosem"""
    dl = 0.13
    t, n = czas(dl), szum(dl, 263)
    return (przesuwny(n, 1500 * 2 ** (0.9 * t / dl), 1.2) + 0.5 * pasmo(n, 3200, 7000)) * np.sin(np.pi * np.clip(t / dl, 0, 1)) ** 1.2


def syn_fiu():
    """łapa przechodzi przez obraz na wylot: puste, gwizdane „fiu”"""
    dl = 0.20
    t = czas(dl)
    f = 1750 * 2 ** (-1.1 * (t / dl) ** 1.4)
    return (0.7 * ton(f, t) + 0.8 * przesuwny(szum(dl, 264), f, 5.0)) * np.sin(np.pi * np.clip(t / dl, 0, 1)) ** 0.8


def syn_skan():
    """pas światła jedzie po obrazie: buczenie, które rośnie o oktawę"""
    dl = 0.46
    t = czas(dl)
    u = t / dl
    f = 140 * 2 ** u
    x = przesuwny(pila(f, t) + 0.7 * pila(2.005 * f, t), 600 * 2 ** (1.8 * u), 1.4) + 0.4 * ton(8 * f, t) * (0.5 + 0.5 * np.sin(TAU * 28 * t))
    return x * np.clip(t / 0.05, 0, 1) * (0.5 + 0.5 * u) * np.clip((dl - t) / 0.06, 0, 1)


def syn_lodek():
    """lód rośnie: drobne trzaski, coraz gęstsze i coraz wyższe"""
    dl, r, s = 0.42, np.random.default_rng(265), 0.002
    x, tt = np.zeros(int(0.46 * SR)), czas(0.03)
    while s < dl - 0.02:
        u = s / dl
        f = 1300 * 2 ** (1.5 * u) * r.uniform(0.8, 1.3)
        y = r.standard_normal(len(tt)) * np.exp(-tt / (0.007 - 0.004 * u))
        poloz(x, pasmo(y, 0.7 * f, min(18000, 1.6 * f)) + 0.35 * pasmo(y, 5000, 14000), s, r.uniform(0.3, 1) * (0.4 + 0.6 * u))
        s += r.uniform(0.5, 1.5) / (30 + 70 * u)
    return x


def syn_apsik():
    """kotek kicha: krótkie „a” na wdechu i „psik!”"""
    x, t = np.zeros(int(0.36 * SR)), czas(0.10)
    y = pila(560 * 2 ** (0.5 * t / 0.10), t)
    poloz(x, (pasmo(y, 700, 1300) + 0.5 * pasmo(y, 1500, 2600)) * np.sin(np.pi * t / 0.10) ** 0.7, 0.0, 0.7)
    t, n = czas(0.22), szum(0.22, 266)
    poloz(x, (pasmo(n, 3000, 9500) + 0.5 * pasmo(n, 1200, 3000)) * np.clip(t / 0.003, 0, 1) * np.exp(-t / 0.045), 0.115)
    y = pila(900 * 2 ** (-0.5 * t / 0.22), t)
    poloz(x, (pasmo(y, 700, 1200) + pasmo(y, 2200, 3200)) * np.clip((t - 0.02) / 0.02, 0, 1) * np.exp(-np.clip(t - 0.04, 0, 1) / 0.04), 0.125, 0.6)
    return x


def _akord(nuty, dl, z, f0=250, f1=5000):
    """krótko szarpnięte smyczki: rozstrojone piły w jednym akordzie; z: czas gaśnięcia"""
    t, x = czas(dl), 0
    for i, f in enumerate(nuty):
        for r in (0.996, 1.0, 1.005):
            x = x + pila(np.full(len(t), f * r), t + 0.0137 * i)
    return pasmo(x, f0, f1) / len(nuty) * np.exp(-t / z) * np.clip(t / 0.004, 0, 1)


def _disco(dl, akordy, bas):
    """disco, 120 uderzeń na minutę: stopa na każde uderzenie, klaps co drugie, talerz między nimi, bas skacze o oktawę, gitara szeleści. akordy: { chwila: nuty }, bas: { chwila: nuta }"""
    x = np.zeros(int((dl + 1.0) * SR))
    t = czas(0.30)
    stopa = np.tanh(2.2 * ton(50 * (1 + 2.6 * np.exp(-t / 0.016)), t)) * np.exp(-t / 0.075) + 0.5 * pasmo(szum(0.30, 270), 900, 4000) * np.exp(-t / 0.006)
    klaps = pasmo(szum(0.30, 271), 900, 4200) * (np.exp(-t / 0.045) + 0.8 * np.exp(-np.abs(t - 0.011) / 0.003) + 0.8 * np.exp(-np.abs(t - 0.022) / 0.003))
    talerz = pasmo(szum(0.30, 272), 7000, 15000) * np.exp(-t / 0.045)
    for k in range(int(np.ceil(dl / 0.25))):
        if k % 2 == 0:
            poloz(x, stopa, 0.25 * k, 1.0)
            poloz(x, talerz, 0.25 * k, 0.25)
            if k % 4 == 2:
                poloz(x, klaps, 0.25 * k, 0.75)
        else:
            poloz(x, talerz, 0.25 * k, 0.8)
        f = [v for c, v in bas.items() if c <= 0.25 * k + 1e-6][-1] * (2 if k % 2 else 1)
        tb = czas(0.21)
        poloz(x, dol(pila(np.full(len(tb), f), tb), 1100) * np.clip(tb / 0.004, 0, 1) * np.exp(-tb / 0.11) * np.clip((0.21 - tb) / 0.02, 0, 1), 0.25 * k, 0.75)
        n = [v for c, v in akordy.items() if c <= 0.25 * k + 1e-6][-1]
        for s, g in ((0.125, 0.5), (0.1875, 0.35)):  # gitara na szesnastkach
            poloz(x, _akord(n, 0.07, 0.022, 900, 5000), 0.25 * k + s, g)
    for c, n in akordy.items():
        poloz(x, _akord(n, 0.45, 0.16), c, 0.9)
    return x[: int(dl * SR)]


A_MOLL, G_DUR, C_DUR = (440.0, 523.3, 659.3, 784.0), (392.0, 493.9, 587.3, 698.5), (261.6, 392.0, 523.3, 659.3, 784.0, 1046.5)


def syn_petla():
    """taniec flaminga: trzy uderzenia disco, urwane w pół taktu"""
    x = _disco(1.5, {0.0: A_MOLL, 0.5: A_MOLL, 1.0: G_DUR, 1.25: G_DUR}, {0.0: 110.0, 1.0: 98.0})
    return x * np.clip((1.5 - czas(1.5)) / 0.004, 0, 1)


def syn_powrot():
    """muzyka wraca z hukiem: wielki akord z talerzem, a pod nim dalej disco"""
    x = _disco(1.6, {0.0: C_DUR, 0.75: C_DUR}, {0.0: 130.8}) * np.clip((1.6 - czas(1.6)) / 0.6, 0, 1)
    t = czas(1.6)
    x += 1.6 * np.concatenate([_akord(C_DUR, 1.0, 0.30, 200, 7000), np.zeros(len(t) - SR)])
    x += 0.8 * pasmo(szum(1.6, 273), 3500, 15000) * np.exp(-t / 0.28) * np.clip(t / 0.002, 0, 1)
    return x + 1.4 * np.tanh(3 * ton(48 * (1 + 2 * np.exp(-t / 0.03)), t)) * np.exp(-t / 0.16)


def _fraza(dl):
    """melodyjka zegara na tle smyczków; z niej robi się zatrzymywana płyta i taśma puszczona od tyłu"""
    x = np.zeros(int((dl + 1.5) * SR))
    for i in range(int(dl / 0.125)):
        poloz(x, dzwonek((1046.5, 784.0, 659.3, 784.0, 1046.5, 1318.5, 1174.7, 784.0)[i % 8], 0.6, ((1, 1, 0.16), (2.0, 0.25, 0.08), (3.9, 0.2, 0.03))), 0.125 * i, 0.9)
    t = czas(dl)
    for f in (261.6, 392.0, 523.3, 659.3):
        poloz(x, dol(pila(np.full(len(t), f), t), 2500) * np.clip(t / 0.01, 0, 1), 0.0, 0.16)
    return x[: int(dl * SR)]


def _przewin(x, predkosc):
    """odczyt nagrania ze zmienną prędkością (tablica: ile razy szybciej w każdej chwili)"""
    return np.interp(np.cumsum(predkosc), np.arange(len(x)), x, left=0, right=0)


def syn_plyta():
    """czas staje: płyta zwalnia i staje, dźwięk zjeżdża w dół aż do ciszy, na końcu głuche „tk”"""
    dl = 0.62
    t = czas(dl)
    v = np.clip(1.15 * (1 - t / 0.56), 0, 1.15) ** 1.15
    x = _przewin(_fraza(1.2), v) * np.clip(v / 0.10, 0, 1) + 0.35 * przesuwny(szum(dl, 274), 300 + 2600 * v, 1.5) * np.clip(v / 0.10, 0, 1)
    poloz(x, trzask(0.06, 420, 0.010, 275), 0.555, 0.6)
    return x


def syn_tasma():
    """czas się cofa: ta sama melodyjka od tyłu, coraz szybciej i wyżej, z trzepotem przewijanej taśmy; urywa się na końcu"""
    dl = 1.0
    t = czas(dl)
    v = 0.75 * 2 ** (1.9 * (t / dl) ** 1.4)
    x = _przewin(_fraza(2.2)[::-1], v)
    trzepot = 0.62 + 0.38 * np.sign(np.sin(TAU * np.cumsum(13 + 22 * t / dl) / SR))
    x = x * dol(trzepot, 300) + 0.30 * przesuwny(szum(dl, 276), 700 * 2 ** (3 * t / dl), 2.0) * (0.3 + 0.7 * t / dl)
    return x * (0.45 + 0.55 * t / dl) * np.clip(t / 0.02, 0, 1) * np.clip((dl - t) / 0.006, 0, 1)


def syn_moneta():
    """złote koło kręci się na kartce jak moneta: dzwoniący brzęk, który drga coraz szybciej i wyżej, aż koło się położy"""
    dl = 0.50
    t = czas(dl)
    bije = np.cumsum(9 * 2 ** (1.9 * t / 0.45)) / SR
    fala = np.abs(np.cos(np.pi * bije)) ** 5
    x = sum(g * ton(f * (1 + 0.05 * t / dl), t) for f, g in ((1370, 0.6), (2240, 1.0), (3380, 0.7), (4910, 0.4), (6730, 0.25)))
    x = x * (0.07 + 0.93 * fala) + 0.8 * pasmo(szum(dl, 280), 1500, 9000) * fala + 0.5 * ton(520, t) * fala ** 2
    return x * (0.75 + 0.25 * t / dl) * np.clip(t / 0.002, 0, 1) * np.clip((0.46 - t) / 0.015, 0, 1)


# ------------------------------------------------------------------ ósma runda: Butterfly Effect (skrzydla). Maleńkie: papierowe skrzydełka, świerszcz, dzwoneczek; olbrzymie: żagiel, podmuch, dzwon
def syn_trzepot():
    """jedno machnięcie papierowych skrzydełek: suche „pf” w dół i cichsze, jaśniejsze w górę"""
    dl = 0.12
    t = czas(dl)
    x = pasmo(szum(dl, 290), 700, 3600) * np.exp(-((t - 0.013) / 0.009) ** 2) + 0.50 * pasmo(szum(dl, 291), 3600, 10000) * np.exp(-((t - 0.007) / 0.004) ** 2)
    x += 0.10 * ton(520 - 1500 * np.minimum(t, 0.05), t) * np.exp(-((t - 0.014) / 0.009) ** 2)  # powietrze pod skrzydełkiem
    return x + 0.42 * pasmo(szum(dl, 292), 1700, 7000) * np.exp(-((t - 0.058) / 0.011) ** 2)


def syn_swierszcz():
    """jeden „cyk” świerszcza: pięć krótkich pociągnięć, każde trochę głośniejsze"""
    x, t = np.zeros(int(0.24 * SR)), czas(0.024)
    for k in range(5):
        f = 4350 + 25 * k
        poloz(x, (ton(f, t) + 0.22 * ton(2.01 * f, t) + 0.10 * pasmo(szum(0.024, 293 + k), 5000, 12000)) * np.sin(np.pi * t / 0.024) ** 1.3, 0.004 + 0.036 * k, 0.45 + 0.14 * k)
    return x


def syn_dzwoneczek():
    """najmniejszy dzwoneczek świata: czysty ton G6 z lekkim drżeniem; motyw motyla (G, E, C) robi się przez tempo"""
    f, dl = 1568.0, 0.95
    x = dzwonek(f, dl, ((1, 1, 0.24), (1.003, 0.14, 0.34), (2.0, 0.22, 0.13), (3.01, 0.10, 0.06), (4.17, 0.13, 0.035), (6.9, 0.06, 0.015)))
    return x + 0.05 * trzask(dl, 6500, 0.002, 299)


def syn_dzwon_motyla():
    """ten sam dzwoneczek wielki jak dom: G4 z długim ogonem, z tym samym drżeniem i z dołem"""
    f, dl = 392.0, 3.2
    x = dzwonek(f, dl, ((0.5, 0.50, 1.1), (1, 1, 0.95), (1.003, 0.30, 1.1), (1.5, 0.16, 0.5), (2.0, 0.80, 0.70), (2.004, 0.25, 0.8), (3.01, 0.42, 0.45), (4.0, 0.55, 0.40), (4.17, 0.22, 0.20), (6.02, 0.22, 0.16), (8.0, 0.26, 0.16), (12.1, 0.08, 0.06)), a=0.002)
    return x + 0.35 * trzask(dl, 2600, 0.006, 300) + 0.5 * pasmo(szum(dl, 301), 200, 900) * np.exp(-czas(dl) / 0.018)


def syn_zagiel():
    """olbrzymie skrzydło otwiera się jak żagiel: trzask płótna, głębokie „whump” i łopot, który zwalnia"""
    dl = 1.2
    t = czas(dl)
    f = 62 + 150 * np.exp(-t / 0.05)
    dolny = np.tanh(3.5 * ton(f, t) * np.exp(-t / 0.15)) + 0.9 * np.tanh(3.5 * ton(2.02 * f, t) * np.exp(-t / 0.13)) + 0.7 * np.tanh(3 * ton(4.1 * f, t) * np.exp(-t / 0.09))
    powietrze = przesuwny(szum(dl, 302), 330 + 1700 * np.exp(-t / 0.07), 0.8) * np.exp(-t / 0.17) * 4.5
    trzaski = np.zeros(len(t))
    for s, fr, z, g in ((0.0, 2300, 0.010, 1.0), (0.021, 1500, 0.016, 1.25), (0.047, 3100, 0.007, 0.6)):  # płótno strzela trzy razy, prawie naraz
        poloz(trzaski, trzask(0.12, fr, z, 303 + int(fr), 0.75), s, g)
    faza = np.cumsum(21 * 2 ** (-1.2 * t / dl)) / SR
    lopot = (pasmo(szum(dl, 306), 300, 1800) + 0.55 * pasmo(szum(dl, 307), 1800, 6000)) * (0.10 + 0.90 * np.abs(np.sin(np.pi * faza)) ** 3) * np.clip((t - 0.08) / 0.08, 0, 1) * np.exp(-t / 0.38) * 4.2
    return (dolny + powietrze + 2.2 * trzaski + lopot) * np.clip(t / 0.0015, 0, 1) * np.clip((dl - t) / 0.3, 0, 1)


def syn_klask():
    """skrzydła wielkie jak bramka klaszczą: dwa twarde plaśnięcia prawie naraz, kieszeń powietrza między nimi i echo boiska"""
    dl = 1.0
    t = czas(dl)
    x = np.zeros(len(t))
    for s, f, z, g in ((0.0, 1100, 0.026, 1.0), (0.013, 700, 0.040, 0.9)):  # przednia para, zaraz po niej tylna
        poloz(x, np.tanh(6 * pasmo(szum(0.4, 340 + int(f)), 0.45 * f, 3.2 * f) * np.exp(-czas(0.4) / z)), s, g)
    x += 0.35 * pasmo(szum(dl, 341), 3500, 11000) * np.exp(-t / 0.006)
    for s, g in ((0.105, 0.32), (0.187, 0.18), (0.300, 0.10)):  # echo wraca zza trybun
        poloz(x, dol(x.copy(), 1900)[: len(x) - int(s * SR)], s, g)
    f = 95 + 260 * np.exp(-t / 0.018)
    x += 0.55 * np.tanh(3 * ton(f, t) * np.exp(-t / 0.060)) + 0.25 * np.tanh(3 * ton(2.7 * f, t) * np.exp(-t / 0.040))  # powietrze wypchnięte spomiędzy skrzydeł
    return x * np.clip(t / 0.0006, 0, 1) * np.clip((dl - t) / 0.3, 0, 1)


def syn_podmuch():
    """wielki podmuch: ściana powietrza uderza i odchodzi, w niej fruwają liście"""
    dl = 1.5
    t = czas(dl)
    u = np.clip(t / 0.11, 0, 1)
    g = u ** 1.6 * np.exp(-np.clip(t - 0.11, 0, 9) / 0.38)
    f = 240 * 2 ** (2.3 * u - 1.5 * np.clip((t - 0.11) / 1.0, 0, 1))
    x = przesuwny(szum(dl, 310), f, 1.0) * 2.2 + przesuwny(szum(dl, 311), 3.1 * f, 1.4) * 0.8 + 0.35 * pasmo(szum(dl, 312), 3500, 9000) * g
    x = x * (1 + 0.28 * np.sin(TAU * 7.3 * t + 1) * np.clip(t / 0.3, 0, 1))
    x = x + 0.6 * np.tanh(3 * pasmo(szum(dl, 313), 70, 190))
    r, lis = np.random.default_rng(314), np.zeros(len(t))
    for _ in range(46):
        s = 0.05 + r.exponential(0.32)
        if s < dl - 0.1:
            tt = czas(0.03)
            poloz(lis, pasmo(r.standard_normal(len(tt)), 1500 * r.uniform(0.8, 1.8), 6500) * np.exp(-tt / 0.006), s, r.uniform(0.4, 1.4))
    return x * g + 0.55 * lis * np.clip(g + 0.1, 0, 1)


def syn_roj():
    """tysiąc skrzydełek naraz: „frrrr”, które faluje jak mruczenie, a nie szumi jak radio"""
    dl = 3.0
    r, x = np.random.default_rng(320), np.zeros(int((dl + 0.2) * SR))
    ziarna = []
    for k in range(24):  # dwadzieścia cztery różne skrzydełka
        d = r.uniform(0.012, 0.022)
        tt, f = czas(d), 1300 * 2 ** r.uniform(-0.6, 1.7)
        ziarna.append(pasmo(r.standard_normal(len(tt)), 0.7 * f, min(15000, 1.7 * f)) * np.sin(np.pi * tt / d) ** 1.5)
    for m in range(26):  # każdy motyl macha równo, tylko trochę inaczej niż sąsiad
        s, co, g, z = r.uniform(0, 0.1), 1 / r.uniform(19, 27), r.uniform(0.35, 1), ziarna[r.integers(24)]
        while s < dl:
            poloz(x, z, s, g * r.uniform(0.7, 1.1))
            s += co * r.uniform(0.94, 1.06)
    x = x[: int(dl * SR)]
    t = czas(dl)
    razem = np.abs(ton(9.5 * (1 + 0.10 * np.sin(TAU * 0.7 * t)), t)) ** 1.6  # cały rój macha mniej więcej razem, 19 razy na sekundę
    return x * (0.22 + 0.78 * razem) * np.clip(t / 0.02, 0, 1) * np.clip((dl - t) / 0.1, 0, 1)


def syn_lyk():
    """kotek przełyka ślinę: „g-luk”"""
    x, t = np.zeros(int(0.30 * SR)), czas(0.085)
    f = 210 + 330 * np.exp(-t / 0.022)
    poloz(x, (ton(f, t) + 0.5 * ton(2.03 * f, t) + 0.2 * ton(3.1 * f, t)) * np.clip(t / 0.003, 0, 1) * np.exp(-t / 0.030) + 0.25 * pasmo(szum(0.085, 330), 500, 2200) * np.exp(-t / 0.006), 0.0)
    t = czas(0.12)
    f = 240 * 2 ** (1.25 * np.clip(t / 0.07, 0, 1) ** 0.8)
    poloz(x, (ton(f, t) + 0.35 * ton(2 * f, t) + 0.12 * ton(3 * f, t)) * np.clip(t / 0.010, 0, 1) * np.exp(-np.clip(t - 0.03, 0, 1) / 0.022), 0.115, 0.8)
    return x


# ------------------------------------------------------------------ dziewiąta runda: bohaterowie filmu. Two the Penguin: wszystko małe, miękkie i śnieżne; Lady Eight: teatr, klawesyn i osiem rękawic
def ziarna(gestosc, ziarno):
    """śnieg to setki drobnych pęknięć: losowe impulsy, tym gęściej, im większa gestosc (tablica 0–1)"""
    r, n = np.random.default_rng(ziarno), len(gestosc)
    return (r.random(n) < 0.05 * gestosc) * r.standard_normal(n) * r.random(n) ** 2 * np.sqrt(np.clip(gestosc, 0, 1))


def syn_wiatr():
    """samotny wiatr nad pustym śniegiem: szum, który faluje, i cichy gwizd w szparze"""
    dl = 3.6
    t = czas(dl)
    fala = 0.5 + 0.32 * np.sin(TAU * 0.36 * t - 1.1) + 0.18 * np.sin(TAU * 0.83 * t + 0.6)
    f = 430 * 2 ** (1.5 * fala)
    x = przesuwny(szum(dl, 400), f, 1.6)
    powoli = dol(szum(dl, 401), 14)
    gwizd = ton(1.52 * f * (1 + 0.005 * powoli / powoli.std()), t) * abs(dol(szum(dl, 402), 9)) ** 0.7  # gwizd drży i zanika, bo szpara jest krzywa
    return (x / x.std() + 0.90 * gwizd / gwizd.std() * fala) * (0.25 + 0.75 * fala) ** 1.4


def syn_lapka():
    """jeden krok maleńkiej łapki po śniegu: miękkie „tup” i krótkie „skrz”"""
    dl = 0.17
    t = czas(dl)
    g = np.exp(-((t - 0.016) / 0.010) ** 2) + 0.75 * np.exp(-((t - 0.064) / 0.018) ** 2)
    z = ziarna(g, 403)
    x = pasmo(z, 1500, 7500) + 0.6 * pasmo(z, 500, 1500)
    f = 300 + 260 * np.exp(-t / 0.007)
    return 1.5 * x / abs(x).max() + 0.7 * ton(f, t) * np.exp(-t / 0.016) * np.clip(t / 0.0015, 0, 1) + 0.25 * pasmo(szum(dl, 404), 200, 700) * np.exp(-t / 0.014)


def syn_pof():
    """najmniejsze kopnięcie świata: puchata łapka w lekką piłkę, „pof”"""
    dl = 0.24
    t = czas(dl)
    puch = dol(szum(dl, 405), 1100) * np.clip(t / 0.005, 0, 1) * np.exp(-t / 0.026)
    f = 190 + 210 * np.exp(-t / 0.014)
    x = puch / abs(puch).max() + 0.7 * ton(f, t) * np.exp(-t / 0.030) + 0.35 * ton(2.02 * f, t) * np.exp(-t / 0.018)
    return x + 0.30 * dzwonek(640, dl, ((1, 1, 0.020), (1.6, 0.4, 0.010)), a=0.003) + 0.18 * pasmo(szum(dl, 406), 2500, 8000) * np.exp(-t / 0.004)


def syn_turla():
    """mała piłka toczy się po śniegu coraz wolniej, staje w 0,75 s i jeszcze raz się kołysze"""
    dl = 1.05
    t = czas(dl)
    v = np.clip(1 - t / 0.75, 0, 1) ** 0.75
    obrot = np.cumsum(9.5 * v) / SR
    x = przesuwny(szum(dl, 407), 330 + 900 * v, 1.0) * v ** 0.9 * (0.30 + 0.70 * np.abs(np.sin(np.pi * obrot)) ** 2)
    x = x / abs(x).max() + 1.6 * pasmo(ziarna(0.6 * v * (0.3 + 0.7 * np.abs(np.sin(np.pi * obrot))), 408), 1300, 6500)
    for k in range(1, int(2 * obrot[-1]) + 1):  # szew piłki stuka co pół obrotu
        s = np.searchsorted(obrot, 0.5 * k) / SR
        if s < 0.74:
            poloz(x, dzwonek(470 + 60 * (k % 2), 0.05, ((1, 1, 0.009), (2.1, 0.4, 0.005))), s, 0.30 + 0.45 * v[int(s * SR)])
    for s, f, g in ((0.750, 430, 0.50), (0.865, 390, 0.26), (0.950, 410, 0.12)):  # staje i kołysze się w dołku
        poloz(x, dzwonek(f, 0.06, ((1, 1, 0.014), (2.1, 0.4, 0.007))) + 0.25 * pasmo(szum(0.06, 409 + int(f)), 800, 4000) * np.exp(-czas(0.06) / 0.006), s, g)
    return x * np.clip(t / 0.01, 0, 1)


def syn_czapa():
    """w śnieżnej czapie biegnie pęknięcie: „trk… trk-trk-krrrk”, coraz gęściej"""
    dl = 0.55
    t, r = czas(dl), np.random.default_rng(410)
    x = 0.9 * pasmo(ziarna(np.clip((t - 0.05) / 0.30, 0, 1) ** 1.5 * np.clip((0.42 - t) / 0.05, 0, 1), 411), 700, 5200)
    x = x / abs(x).max() * 0.55
    s, k, odstep = 0.0, 0, 0.115
    while s < 0.36:
        f = r.uniform(300, 520)
        poloz(x, dzwonek(f, 0.09, ((1, 1, 0.016), (2.37, 0.6, 0.010), (4.1, 0.4, 0.005))) + 1.1 * trzask(0.09, r.uniform(1300, 3400), 0.0045, 412 + k, 0.7), s, 0.62 + 0.38 * s / 0.36 if k else 1.0)
        s, k, odstep = s + odstep * r.uniform(0.85, 1.1), k + 1, max(0.016, odstep * 0.74)
    return x


def syn_zsuwa():
    """śnieg zjeżdża: „szszsz” coraz głośniej, w 0,45 s miękkie „flump”, a potem jeszcze sypie się puch"""
    dl = 1.5
    t = czas(dl)
    u, po = np.clip(t / 0.45, 0, 1), np.clip(t - 0.45, 0, 9)
    x = przesuwny(szum(dl, 440), 3000 * 2 ** (-1.6 * u), 1.0) * u ** 1.3 * np.exp(-po / 0.05)
    z = pasmo(ziarna(np.clip(0.9 * u ** 1.5 * np.exp(-po / 0.07) + 0.75 * (t > 0.45) * np.exp(-po / 0.26), 0, 1), 441), 1600, 9000)
    x = 1.0 * x / abs(x).max() + 1.3 * z / abs(z).max()
    p = czas(0.6)
    f = 92 + 130 * np.exp(-p / 0.035)
    flump = 1.5 * dol(szum(0.6, 442), 750) / 0.17 * 0.5 * np.exp(-p / 0.075) * np.clip(p / 0.010, 0, 1) + 1.0 * ton(f, p) * np.exp(-p / 0.10) + 0.8 * ton(2.03 * f, p) * np.exp(-p / 0.07) + 0.45 * ton(4.1 * f, p) * np.exp(-p / 0.04)
    poloz(x, flump * np.clip(p / 0.004, 0, 1) * np.clip((0.6 - p) / 0.2, 0, 1), 0.445, 0.50)
    return x


def syn_ping():
    """wyskakuje złoty znak: jedno czyste „ping” (A), jasne na początku i długo świecące"""
    f, dl = 1760.0, 1.8
    t = czas(dl)
    x = dzwonek(f, dl, ((0.5, 0.55, 0.50), (1, 1, 0.42), (1.0025, 0.18, 0.55), (2.0, 0.40, 0.20), (3.01, 0.20, 0.10), (4.2, 0.16, 0.05), (6.8, 0.08, 0.02)))
    pyk = ton(f * 2 ** (-0.9 * np.exp(-t / 0.006)), t) * np.exp(-t / 0.020)  # „p”, zanim zacznie się „ing”
    return x * (1 + 0.10 * np.sin(TAU * 6.1 * t) * np.clip(t / 0.3, 0, 1)) + 0.45 * pyk + 0.10 * trzask(dl, 7000, 0.003, 443)


def syn_gasna():
    """gasną światła: wielki przełącznik i prąd, który schodzi w dół, aż ucichnie"""
    dl = 1.0
    t = czas(dl)
    u = np.clip(t / 0.80, 0, 1)
    f = 330 * 2 ** (-2.7 * u ** 0.8)
    prad = pila(f, t) + 0.6 * pila(1.503 * f, t, 0.3)
    x = przesuwny(prad, 2600 * 2 ** (-3.2 * u), 0.7) * (1 - u) ** 1.3 * np.clip((t - 0.02) / 0.03, 0, 1)
    x = 0.75 * x / abs(x).max()
    for s, m, g in ((0.0, 1.0, 1.0), (0.045, 0.8, 0.75)):
        y = sum(a * ton(q * m, czas(0.2)) * np.exp(-czas(0.2) / z) for q, a, z in ((240, 1.0, 0.030), (515, 0.9, 0.022), (980, 0.7, 0.014), (1730, 0.4, 0.008)))
        poloz(x, y + 1.3 * trzask(0.2, 2100, 0.005, 444 + int(100 * s), 0.7), s, 0.55 * g)
    return x


def syn_reflektor():
    """zapalają się wielkie reflektory: „ka-CZUNK”, brzęk łuku i jasność, która otwiera się nad sceną (kwinty z D)"""
    dl = 1.7
    t = czas(dl)
    x = np.zeros(len(t))
    for s, m, g in ((0.0, 1.45, 0.30), (0.060, 1.0, 1.0)):
        p = czas(0.6)
        y = sum(a * ton(q * m * (1 + 0.10 * np.exp(-p / 0.008)), p) * np.exp(-p / z) for q, a, z in ((148, 0.9, 0.130), (311, 1.0, 0.110), (587, 1.0, 0.090), (1013, 0.8, 0.065), (1730, 0.5, 0.040), (2890, 0.3, 0.020)))
        blacha_ = 2.6 * pasmo(szum(0.6, 452), 450, 3200) * np.exp(-p / 0.045)  # wieczko lampy i echo pustej sali
        y = np.tanh(1.6 * (y + blacha_)) + 0.5 * trzask(0.6, 2600, 0.006, 450 + int(100 * s), 0.75) + 1.2 * dol(szum(0.6, 453), 500) * np.exp(-p / 0.05)
        poloz(x, y * np.clip((0.6 - p) / 0.3, 0, 1), s, g)
    p = np.clip(t - 0.06, 0, 9)
    luk = pasmo(pila(100, t) + 0.5 * pila(200.7, t), 1200, 6000)
    x += 0.35 * luk / abs(luk).max() * np.exp(-p / 0.09) * (t > 0.06)
    jasno = sum(g * ton(q * (1 + 0.0012 * np.sin(TAU * 5 * t + q)), t) for q, g in ((293.66, 0.7), (440, 0.7), (587.33, 1.0), (880, 0.8), (1174.7, 0.7), (1760, 0.45), (2349.3, 0.3), (3520, 0.15)))
    x += 0.16 * jasno * np.clip(p / 0.12, 0, 1) ** 1.5 * np.exp(-np.clip(p - 0.12, 0, 9) / 0.42)
    return x * np.clip((dl - t) / 0.4, 0, 1)


def klawesyn(f, dl, ziarno=0, trzyma=None):
    """struna klawesynu: szarpnięta tuż przy końcu, dwa chóry o włos od siebie i trzeci oktawę wyżej, do tego „tk” skoczka; trzyma: po tylu sekundach tłumik"""
    t, r = czas(dl), np.random.default_rng(460 + ziarno)
    x = np.zeros(len(t))
    for m, g, b in ((1.0, 1.0, 0.118), (1.0011, 0.75, 0.087), (2.0015, 0.55, 0.14)):
        for k in range(1, 44):
            fk = f * m * k * np.sqrt(1 + 6e-5 * k * k)
            if fk > 15000:
                break
            x += g * np.sin(np.pi * k * b) / k ** 0.62 * np.sin(TAU * fk * t + r.uniform(0, 0.6)) * np.exp(-t * (1.3 + 0.0014 * f + 0.0009 * fk))
    x = x / abs(x).max() * np.clip(t / 0.0007, 0, 1) + 0.16 * trzask(dl, 5200, 0.0016, 461 + ziarno, 0.6) + 0.10 * trzask(dl, 900, 0.006, 462 + ziarno)
    if trzyma:
        x = x * np.exp(-np.clip(t - trzyma, 0, 9) / 0.028)
        poloz(x, trzask(0.05, 1500, 0.005, 463 + ziarno, 0.7), min(trzyma, dl - 0.05), 0.05)
    return x


def syn_struna_oka():
    """jedna krótka struna klawesynu, D5: każde następne oko tercję wyżej"""
    return klawesyn(587.33, 0.75, 1)


def syn_klawesyn():
    """klawesyn przedrzeźnia śmiech damy (A F E D), potem „ta-DAM”: dominanta i jasne D-dur w 0,48 s, akord biegnie od dołu"""
    x = np.zeros(int(2.6 * SR))
    for i, (f, s) in enumerate(((880.0, 0.0), (698.46, 0.09), (659.26, 0.18), (587.33, 0.27))):
        poloz(x, klawesyn(f, 0.35, i, 0.10), s, 0.62)
        poloz(x, klawesyn(0.5 * f, 0.35, 10 + i, 0.10), s, 0.30)
    for i, f in enumerate((220.0, 277.18, 329.63, 440.0, 554.37, 659.26)):  # „ta”
        poloz(x, klawesyn(f, 0.30, 20 + i, 0.075), 0.372 + 0.003 * i, 0.30)
    for i, f in enumerate((146.83, 220.0, 293.66, 369.99, 440.0, 587.33, 739.99, 880.0, 1174.66)):  # „DAM”
        poloz(x, klawesyn(f, 2.0, 30 + i), 0.48 + 0.011 * i, 0.42 + 0.03 * i)
    return x


def syn_rekawice():
    """osiem szybkich klaśnięć w grubych rękawicach bramkarskich, co 0,085 s, coraz wyżej; ostatnie najmocniejsze"""
    x, t = np.zeros(int(1.1 * SR)), czas(0.28)
    for k in range(8):
        f = 780 * 2 ** (k / 14)
        y = np.tanh(3.5 * pasmo(szum(0.28, 480 + k), 0.45 * f, 2.8 * f) * np.exp(-t / 0.013)) + 0.35 * pasmo(szum(0.28, 490 + k), 2500, 8000) * np.exp(-t / 0.004)
        g = 0.45 * f + 0.5 * f * np.exp(-t / 0.006)
        y += 0.8 * ton(g, t) * np.exp(-t / 0.020)
        lepi = pasmo(szum(0.03, 510 + k), 1800, 5200) * np.sin(np.pi * czas(0.03) / 0.03) ** 2  # lateks odkleja się od lateksu
        poloz(y, lepi, 0.040, 0.10)
        poloz(x, y * np.clip(t / 0.0006, 0, 1), 0.004 + 0.085 * k, (0.62 + 0.03 * k) if k < 7 else 1.0)
    return x


def syn_druty():
    """druty do robótek: „tik-tak” co 0,1 s, na zmianę niżej i wyżej, i cichy szelest włóczki"""
    dl = 0.92
    x, t = np.zeros(int(dl * SR)), czas(0.07)
    for k in range(9):
        f = (2500, 3050)[k % 2] * (1 + 0.012 * (k % 3))
        y = sum(g * np.sin(TAU * f * m * t) * np.exp(-t * z) for m, g, z in ((1, 1, 190), (1.83, 0.6, 230), (3.1, 0.35, 300))) + 0.5 * np.sin(TAU * 930 * t) * np.exp(-t * 260)
        z = y.copy()
        poloz(z, y, 0.0055, 0.45)
        z += 0.8 * pasmo(szum(0.07, 520 + k), 3000, 10000) * np.exp(-t * 1100)
        poloz(x, z * np.clip(t / 0.0004, 0, 1), 0.004 + 0.1 * k, (1.0, 0.8)[k % 2])
    t = czas(dl)
    return x + 0.06 * pasmo(szum(dl, 530), 1500, 6000) * np.abs(np.sin(np.pi * t / 0.2)) ** 3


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
