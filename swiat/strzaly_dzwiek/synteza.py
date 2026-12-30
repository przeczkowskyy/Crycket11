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


# ------------------------------------------------------------------ dziesiąta runda (piąte nagranie): bohaterowie filmu, ciąg dalszy. Big One: wszystko wielkie, okrągłe i na końcu mokre od łez; Nine the Fox: aksamit, wibrafon i dziewięć ogonów
def midi(n):
    """numer nuty → Hz"""
    return 440.0 * 2 ** ((n - 69) / 12)


def zanik(dl, s):
    """ostatnie s sekund schodzi do zera"""
    return np.clip((dl - czas(dl)) / s, 0, 1)


def wibrafon(f, dl, ziarno=0):
    """sztabka wibrafonu: ton, dwie oktawy wyżej i ślad jeszcze wyżej; silniczek powoli kołysze głośnością"""
    t = czas(dl)
    x = np.sin(TAU * f * t) * np.exp(-t / 1.0) + 0.30 * np.sin(TAU * 4 * f * t) * np.exp(-t / 0.20)
    if 10 * f < 18000:
        x += 0.10 * np.sin(TAU * 10 * f * t) * np.exp(-t / 0.05)
    x *= 1 - 0.20 * np.clip(t / 0.15, 0, 1) * (0.5 + 0.5 * np.sin(TAU * 5.6 * t - 1.6))
    return (x + 0.22 * trzask(dl, 1100, 0.004, 600 + ziarno)) * np.clip(t / 0.0012, 0, 1) * zanik(dl, 0.35 * dl)


def pianino(f, dl, jasno=0.9):
    """miękkie pianino elektryczne: jasny początek, okrągły środek"""
    t = czas(dl)
    x = np.sin(TAU * f * t + jasno * np.exp(-t / 0.25) * np.sin(TAU * f * t)) * np.exp(-t / 0.8) + 0.10 * np.sin(TAU * 7 * f * t) * np.exp(-t / 0.06)
    return x * np.clip(t / 0.004, 0, 1) * zanik(dl, 0.4 * dl)


def babelki(dl, ile, ziarno, od=480, do=2300):
    """woda: setki malutkich bąbelków, każdy krótko „plumka” w górę; ile: na sekundę"""
    r, x = np.random.default_rng(ziarno), np.zeros(int((dl + 0.3) * SR))
    for _ in range(int(ile * dl)):
        f, d = od * (do / od) ** r.random(), r.uniform(0.008, 0.030)
        t = czas(4 * d)
        poloz(x, np.sin(TAU * f * (t + 0.35 * t ** 2 / d)) * np.exp(-t / d) * np.clip(t / 0.0012, 0, 1), r.uniform(0, dl), r.uniform(0.2, 1) * (od / f) ** 0.4)
    return x[: int(dl * SR)]


def kosteczki(dl, ile, ziarno, od=0.0, gasnie=0.22, f0=520, f1=1500):
    """sypią się klocki: coraz rzadsze, krótkie stuknięcia plastiku; od: kiedy pierwsze"""
    r, x = np.random.default_rng(ziarno), np.zeros(int((dl + 0.2) * SR))
    for k in range(ile):
        s, f = od + r.exponential(gasnie), f0 * (f1 / f0) ** r.random()
        if s < dl - 0.05:
            y = dzwonek(f, 0.07, ((1, 1, 0.011), (2.31, 0.55, 0.006), (4.2, 0.3, 0.003)), a=0.0005) + 0.7 * trzask(0.07, 2600, 0.0025, ziarno + 100 + k, 0.7)
            poloz(x, y, s, r.uniform(0.35, 1) * np.exp(-(s - od) / (2.2 * gasnie)))
    return x[: int(dl * SR)]


# Big One: lot kapsuły, wstrząs, oczy w ciemności, rękawice, guma, „pyk”, pierś jak bęben, fontanny
def syn_lot():
    """kapsuła leci na bramkę jak strzał: ściska się, w 0,10 s wystrzela, w połowie drogi zwalnia i znów pędzi, prosto w łapy (1,02 s)"""
    dl = 1.02
    t = czas(dl)
    p, pedzi = np.clip(t - 0.10, 0, 9), np.clip((t - 0.56) / 0.46, 0, 1)
    g = (t > 0.10) * np.clip(p / 0.004, 0, 1) * (np.exp(-p / 0.15) + 0.17) + 1.1 * pedzi ** 2.3
    f = 600 + 1700 * np.exp(-p / 0.16) + 1900 * pedzi ** 1.8
    obrot = np.interp(t, (0, 0.10, 0.30, 0.82, 1.02), (0, 0, 4.4, 7.6, 12.57))  # obroty te same co w scenie, dwa furknięcia na obrót
    x = przesuwny(szum(dl, 601), f, 1.5) * g * (0.62 + 0.38 * np.cos(2 * obrot))
    u = np.clip(t / 0.10, 0, 1)
    return x / abs(x).max() + 0.20 * ton(0.5 * f, t) * g + 0.45 * ton(170 * 2 ** (1.6 * u ** 2), t) * np.sin(np.pi * u) ** 0.7 * (t < 0.10)


def syn_slupek():
    """po wstrząsie brzęczy poprzeczka bramki, coraz słabiej"""
    x = np.zeros(int(1.0 * SR))
    for k, (s, g) in enumerate(((0.0, 1.0), (0.085, 0.55), (0.155, 0.32), (0.212, 0.18))):
        t = czas(0.75)
        poloz(x, sum(a * np.sin(TAU * f * t + k) * np.exp(-t / z) for f, a, z in ((238, 0.7, 0.24), (655, 1.0, 0.18), (1283, 0.7, 0.11), (2120, 0.4, 0.06), (3160, 0.2, 0.03))) * np.clip(t / 0.001, 0, 1) * zanik(0.75, 0.3) + 0.35 * trzask(0.75, 2400, 0.004, 605 + k, 0.7), s, g)
    return x


def syn_oczy():
    """w ciemności zapalają się dwa wielkie oczy: „wmm-WMM” (D3, E3), nad każdym cichy błysk; potem ledwo słyszalne buczenie, bo zaraz mówi"""
    dl = 0.60
    x = np.zeros(int(dl * SR))
    for s, m, g in ((0.0, 1.0, 0.85), (0.055, 1.122, 1.0)):
        t = czas(dl - s)
        f = 146.8 * m * (1 + 0.6 * np.exp(-t / 0.018))
        y = np.tanh(2.2 * (ton(f, t) + 0.6 * ton(2 * f, t) + 0.4 * ton(3 * f, t)))
        poloz(x, pasmo(y, 130, 2400) * np.clip(t / 0.010, 0, 1) * (0.08 + 0.92 * np.exp(-t / 0.045)) * (0.82 + 0.18 * np.sin(TAU * 31 * t)), s, g)
        poloz(x, dzwonek(1174.7 * m, 0.40, ((1, 1, 0.07), (2.76, 0.45, 0.035), (5.4, 0.2, 0.015))), s, 0.42)
    return x * zanik(dl, 0.16)


def syn_lap():
    """ŁAP: dwie wielkie rękawice zamykają się na kapsule, dużo skóry i powietrza"""
    dl = 0.6
    t = czas(dl)
    x = np.tanh(4.5 * pasmo(szum(dl, 611), 170, 950) * np.exp(-t / 0.028)) + 0.9 * pasmo(szum(dl, 612), 950, 4500) * np.exp(-t / 0.013)
    x += 0.9 * ton(105 + 150 * np.exp(-t / 0.018), t) * np.exp(-t / 0.09) + 0.75 * ton(215 + 220 * np.exp(-t / 0.012), t) * np.exp(-t / 0.055) + 0.4 * ton(430 + 260 * np.exp(-t / 0.010), t) * np.exp(-t / 0.03)
    wiatr = przesuwny(szum(dl, 613), 450 + 1100 * np.exp(-t / 0.09), 1.2) * np.clip(t / 0.02, 0, 1) * np.exp(-t / 0.12)
    return (x + 0.45 * wiatr / wiatr.std() * 0.3) * np.clip(t / 0.0007, 0, 1) * zanik(dl, 0.2)


def syn_guma():
    """kapsuła w dwóch palcach: guma piszczy coraz wyżej i coraz mocniej drży, aż do „pyk” w 0,56 s"""
    dl = 0.56
    t = czas(dl)
    u, mocno = t / dl, np.clip((t - 0.26) / 0.28, 0, 1) ** 1.4
    f = 440 * 2 ** (0.30 * u + 1.10 * u ** 2.4) * (1 + 0.040 * mocno * np.sin(TAU * 15.1 * t) + 0.012 * np.sin(TAU * 6.3 * t))
    z = pila(f, t) + 0.6 * pila(1.007 * f, t, 0.4)
    x = 0.9 * pasmo(z, 520, 1500) + 0.9 * pasmo(z, 1900, 3800) + 0.5 * ton(f, t)
    lapie = np.clip(dol(szum(dl, 615), 38) * 14 + 0.62, 0.12, 1)  # guma łapie i puszcza
    trzeszczy = pasmo(ziarna(0.7 * mocno, 616), 1500, 7000)
    return x / abs(x).max() * lapie * (0.14 + 0.86 * u ** 1.7) * np.clip(t / 0.012, 0, 1) + 0.5 * trzeszczy / (abs(trzeszczy).max() + 1e-9) * mocno


def syn_pyk():
    """„PYK!”: pęka jak winogrono; górna połówka odlatuje i furczy coraz niżej, dolna w 0,42 s stuka o murawę i raz podskakuje"""
    x = np.zeros(int(0.85 * SR))
    t = czas(0.25)
    f = 330 + 1350 * np.exp(-t / 0.009)
    poloz(x, (ton(f, t) + 0.4 * ton(2 * f, t)) * np.exp(-t / 0.026) + 1.1 * trzask(0.25, 2600, 0.0035, 621, 0.7) + 0.8 * pasmo(szum(0.25, 622), 450, 1800) * np.exp(-t / 0.011), 0.0)
    poloz(x, babelki(0.16, 160, 623, 700, 2600) * zanik(0.16, 0.08), 0.012, 0.35)
    t = czas(0.50)
    f = 1500 * 2 ** (-1.4 * t / 0.5)
    fr = (ton(f, t) + 0.8 * przesuwny(szum(0.50, 624), f, 4.0)) * (0.5 + 0.5 * np.cos(TAU * 13 * t)) * np.sin(np.pi * np.clip(t / 0.5, 0, 1)) ** 0.6
    poloz(x, fr, 0.03, 0.20)
    for s, g in ((0.42, 0.20), (0.64, 0.09)):
        poloz(x, dzwonek(520, 0.12, ((1, 1, 0.020), (2.3, 0.5, 0.010), (4.1, 0.3, 0.005))) + 0.6 * trzask(0.12, 1500, 0.006, 625), s, g)
    return x


def syn_piers():
    """pięść w wielką pierś: bęben z komorą powietrza i klapnięcie rękawicy; słychać go też z telefonu"""
    dl = 0.50
    t = czas(dl)
    x = sum(g * ton(f * (1 + 0.8 * np.exp(-t / 0.016)), t) * np.exp(-t / z) for f, g, z in ((78, 0.8, 0.15), (156, 1.0, 0.11), (262, 0.8, 0.075), (430, 0.5, 0.040)))
    return (np.tanh(1.5 * x) + 1.2 * pasmo(szum(dl, 631), 350, 1700) * np.exp(-t / 0.015) + 0.35 * pasmo(szum(dl, 632), 1700, 5000) * np.exp(-t / 0.006)) * np.clip(t / 0.0009, 0, 1) * zanik(dl, 0.15)


def syn_maskotka():
    """przytulona za mocno: krótki pisk gumowej zabawki „pii-ju”"""
    dl = 0.26
    t = czas(dl)
    f = np.interp(t, (0, 0.05, 0.13, dl), (900, 1500, 1420, 960)) * (1 + 0.02 * np.sin(TAU * 34 * t))
    z = kwadrat(f, t, 0.35)
    x = pasmo(z, 800, 5200) + 0.5 * ton(f, t) + 0.35 * przesuwny(szum(dl, 641), 2.2 * f, 2.0)
    return x * np.sin(np.pi * np.clip(t / dl, 0, 1)) ** 0.6


def syn_fontanny():
    """dwie fontanny łez: „psszsz”, które tryska, pluszcze przez sekundę i kończy się kapaniem"""
    dl = 2.0
    t = czas(dl)
    g = np.clip(t / 0.07, 0, 1) * np.clip((1.45 - t) / 0.55, 0, 1) ** 1.3
    faluje = 0.65 + 0.35 * np.sin(TAU * 5.4 * t) * np.sin(TAU * 2.1 * t + 1)
    struga = przesuwny(szum(dl, 651), 1500 + 900 * np.exp(-t / 0.10) + 350 * np.sin(TAU * 3.3 * t), 0.8)
    x = struga / struga.std() * 0.16 * g * faluje
    b = babelki(dl, 230, 652) * g
    x += 0.75 * b / abs(b).max()
    for s, f, a in ((1.30, 820, 0.30), (1.47, 1040, 0.26), (1.66, 760, 0.18), (1.82, 960, 0.10)):  # ostatnie krople
        p = czas(0.12)
        poloz(x, np.sin(TAU * f * (p + 2.2 * p ** 2)) * np.exp(-p / 0.022) * np.clip(p / 0.0015, 0, 1), s, a)
    return x


def syn_plusk():
    """mały wpada do wody w połówce kapsuły: „plusk”, krople, a potem dwa razy „glup”, gdy łódka się kołysze"""
    dl = 1.05
    x, t = np.zeros(int(dl * SR)), czas(0.5)
    n = pasmo(szum(0.5, 661), 450, 5500) * np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.055)
    f = 210 * 2 ** (1.1 * np.clip(t / 0.10, 0, 1))
    poloz(x, n / abs(n).max() + 0.8 * (ton(f, t) + 0.3 * ton(2 * f, t)) * np.sin(np.pi * np.clip(t / 0.13, 0, 1)), 0.0)
    b = babelki(0.55, 120, 662, 600, 2600) * np.exp(-czas(0.55) / 0.20) * zanik(0.55, 0.15)
    poloz(x, b / abs(b).max(), 0.03, 0.55)
    for s, g in ((0.46, 0.42), (0.78, 0.30)):
        p = czas(0.16)
        f = 260 * 2 ** (1.15 * np.clip(p / 0.10, 0, 1) ** 0.8)
        poloz(x, (ton(f, p) + 0.35 * ton(2 * f, p)) * np.clip(p / 0.012, 0, 1) * np.exp(-np.clip(p - 0.05, 0, 1) / 0.028), s, g)
    return x


# Big One w zagrodzie
def syn_wiruje():
    """piłka kręci się na palcu: szybkie „frrrr” (0,95 s), które na końcu zwalnia"""
    dl = 0.95
    t = czas(dl)
    v = 1 - 0.35 * np.clip((t - 0.65) / 0.30, 0, 1)
    kr = np.cumsum(21.6 * v) / SR
    x = przesuwny(szum(dl, 671), 1050 * v + 260 * np.sin(TAU * kr), 1.6) * (0.35 + 0.65 * np.abs(np.sin(np.pi * kr)) ** 1.5) + 0.10 * ton(660 * v, t)
    return x * np.sin(np.pi * np.clip(t / dl, 0, 1)) ** 0.55


def syn_pilka_peka():
    """za mocno: „BACH” i powietrze ucieka z piłki, „prrrr” coraz niżej"""
    x, t = np.zeros(int(0.75 * SR)), czas(0.3)
    poloz(x, np.tanh(3 * pasmo(szum(0.3, 676), 250, 3800) * np.exp(-t / 0.014)) + 0.8 * ton(170 + 420 * np.exp(-t / 0.012), t) * np.exp(-t / 0.045), 0.0)
    t = czas(0.52)
    u = t / 0.52
    warga = np.clip(np.sin(TAU * np.cumsum(62 * 2 ** (-0.9 * u)) / SR) + 0.25, 0, 1) ** 1.5
    y = (pasmo(szum(0.52, 677), 350, 2600) + 0.8 * pasmo(pila(155 * 2 ** (-0.8 * u), t), 250, 1300)) * warga * (1 - u) ** 0.8 * np.clip(t / 0.02, 0, 1)
    poloz(x, y / abs(y).max(), 0.10, 0.42)
    return x


# Nine the Fox
OGONY = (61, 63, 65, 68, 70, 73, 75, 77, 80)  # dziewięć ogonów to te same nuty, które w odcinku 4 zamykały jego bramę
WACHLARZ = (56, 61, 65, 68, 72, 75, 77, 80, 84)  # a tak rozkładały się w odcinku 3


def syn_szust():
    """lis wyskakuje z obrotem: dwa eleganckie machnięcia ogona (0,20–0,50) i ciche lądowanie na palcach"""
    dl = 0.72
    t = czas(dl)
    x = 0
    for k, (s, f0, g) in enumerate(((0.265, 620, 0.75), (0.395, 900, 1.0))):
        y = przesuwny(szum(dl, 700 + k), f0 * 2 ** (1.5 * np.clip((t - s + 0.08) / 0.16, 0, 1)), 2.4)
        x = x + g * y / y.std() * 0.25 * np.exp(-((t - s) / 0.042) ** 2)
    p = czas(0.18)
    poloz(x, dol(szum(0.18, 703), 900) * np.clip(p / 0.003, 0, 1) * np.exp(-p / 0.016) * 3.0 + 0.55 * ton(260 + 180 * np.exp(-p / 0.01), p) * np.exp(-p / 0.022), 0.500, 0.55)
    return x


def syn_aksamit():
    """jego muzyka: Des-dur z noną na pianinie elektrycznym, kontrabas, szczotka i dwie nuty wibrafonu (F, As); wszystko trochę za ładne"""
    dl = 1.5
    x = np.zeros(int(dl * SR))
    for i, n in enumerate((56, 60, 63, 65)):
        poloz(x, pianino(midi(n), dl - 0.02), 0.004 * i, 0.34)
    t = czas(0.9)
    poloz(x, (ton(midi(37), t) + 0.55 * ton(midi(49), t) + 0.35 * ton(midi(56), t)) * np.clip(t / 0.006, 0, 1) * np.exp(-t / 0.30) * zanik(0.9, 0.3), 0.0, 0.55)  # szarpnięty bas; na telefonie słychać go po oktawie
    poloz(x, pasmo(szum(0.35, 706), 2600, 9000) * np.clip(czas(0.35) / 0.03, 0, 1) * np.exp(-czas(0.35) / 0.07), 0.0, 0.16)
    poloz(x, wibrafon(midi(77), 1.3), 0.0, 0.40)
    poloz(x, wibrafon(midi(80), 1.2, 1), 0.10, 0.44)
    return x * zanik(dl, 0.6)


def syn_wachlarz():
    """jedno strzepnięcie i ogonów jest dziewięć: „frrrp” w 0,17 s, każdy ogon ciut wyżej, a nad nimi dziewięć nut (As3 … C6)"""
    x = np.zeros(int(1.0 * SR))
    for i, n in enumerate(WACHLARZ):
        p = czas(0.07)
        puch = pasmo(szum(0.07, 710 + i), 420 * 1.13 ** i, 2600 * 1.07 ** i) * np.clip(p / 0.0025, 0, 1) * np.exp(-p / 0.011)
        poloz(x, puch / abs(puch).max(), 0.004 + 0.0185 * i, 0.55 + 0.05 * i)
        poloz(x, wibrafon(midi(n), 0.75, i), 0.006 + 0.0185 * i, 0.20 + 0.022 * i)
    return x


def _puf(k):
    """kłębek dymu: miękkie „puf”, k: który (wyżej)"""
    p = czas(0.12)
    f = 300 * 1.09 ** k * (1 + 0.9 * np.exp(-p / 0.012))
    n = przesuwny(szum(0.12, 720 + k), 700 * 1.08 ** k + 900 * np.exp(-p / 0.02), 1.0)
    return (n / abs(n).max() * np.exp(-p / 0.022) + 0.6 * ton(f, p) * np.exp(-p / 0.020)) * np.clip(p / 0.003, 0, 1)


def syn_osiem():
    """zza lisa wybiega ośmiu takich samych: osiem „puf” co 0,018 s i miękkie łapy; każdy robi dwa podskoki i staje w kole"""
    x, r = np.zeros(int(0.62 * SR)), np.random.default_rng(729)
    for i in range(8):
        poloz(x, _puf(i), 0.002 + 0.018 * i, 0.55 + 0.05 * i)
        for s, g in ((0.105, 0.40), (0.275, 0.62)):
            p = czas(0.07)
            f = 420 * 1.06 ** i
            poloz(x, dzwonek(f, 0.07, ((1, 1, 0.010), (2.2, 0.4, 0.005)), a=0.001) + 0.8 * pasmo(szum(0.07, 740 + i), 600, 3200) * np.exp(-p / 0.006), s + 0.018 * i + r.uniform(-0.003, 0.003), g * r.uniform(0.75, 1))
    return x


PODANIA = ((0.0, 61), (0.12, 68), (0.233, 63), (0.34, 70), (0.439, 65), (0.532, 73), (0.618, 68), (0.697, 75), (0.769, 77))  # chwile tych samych podań co w akcie `dziewiatka` (Otwieranie.luau), licząc od pierwszego, i nuty


def _podanie(f, dl, ziarno=731):
    """podanie bez patrzenia: „tok” lekkiej kapsuły i jedna krótka nuta wibrafonu"""
    t = czas(dl)
    x = 0.75 * wibrafon(f, dl, ziarno) + 0.45 * klawisz(f, dl, 1.0)
    return x + 0.9 * ton(230 + 330 * np.exp(-t / 0.009), t) * np.exp(-t / 0.020) + 0.8 * trzask(dl, 1700, 0.0045, ziarno, 0.7) + 0.5 * pasmo(szum(dl, ziarno + 1), 300, 1300) * np.exp(-t / 0.010)


def syn_tok():
    """jedno podanie, na nucie Ges4: w zagrodzie klient gra je coraz wyżej"""
    return _podanie(midi(66), 0.30)


def syn_podania():
    """dziewięć podań coraz szybciej, w jednym nagraniu: klatki gry nie porwą rytmu"""
    x = np.zeros(int(1.25 * SR))
    for k, (s, n) in enumerate(PODANIA):
        poloz(x, _podanie(midi(n), 0.42, 731 + 2 * k), s, 0.62 + 0.047 * k)
    return x


def syn_gwiazda():
    """dziewięć podań rysuje gwiazdę: szklany akord Des-dur z sekstą rozbłyska od dołu i mieni się"""
    dl = 1.3
    t, x = czas(dl), 0
    for i, n in enumerate((61, 68, 73, 77, 80, 82, 85, 89, 92)):
        p = np.clip(t - 0.011 * i, 0, 9)
        x = x + (0.85 - 0.05 * i) * (np.sin(TAU * midi(n) * p) + 0.35 * np.sin(TAU * 2.756 * midi(n) * p) * np.exp(-p / 0.07)) * np.exp(-p / 0.42) * (0.72 + 0.28 * np.sin(TAU * (6.5 + 0.7 * i) * t + 1.3 * i)) * np.clip(p / 0.0015, 0, 1)
    b = przesuwny(szum(dl, 741), 1500 * 2 ** (2.0 * np.clip(t / 0.12, 0, 1)), 1.4) * np.clip(t / 0.02, 0, 1) * np.exp(-t / 0.09)
    return (x / abs(x).max() + 0.45 * b / abs(b).max()) * zanik(dl, 0.6)


def syn_wzlot():
    """kapsuła w górę i z powrotem: kopnięcie, gwizd pnie się do 0,49 s, zawisa i spada coraz szybciej; urwany w 0,98 s, bo tam jest głowa"""
    dl = 0.98
    t = czas(dl)
    u = t / dl
    h = 4 * u * (1 - u)
    f = 540 * 2 ** (1.5 * h) * (1 + 0.014 * np.sin(TAU * 9 * t) * h ** 3)
    g = np.where(u < 0.5, 0.80 - 1.10 * u, 0.25 + 0.95 * np.clip(2 * u - 1, 0, 1) ** 1.7) * np.clip(t / 0.02, 0, 1)
    x = (ton(f, t) + 0.22 * ton(2 * f, t) + 0.10 * ton(3 * f, t) + 0.8 * przesuwny(szum(dl, 751), f, 5.0)) * g * 0.6
    p = czas(0.2)
    poloz(x, dol(szum(0.2, 752), 1600) / 0.25 * np.exp(-p / 0.018) * np.clip(p / 0.002, 0, 1) * 0.5 + ton(200 + 320 * np.exp(-p / 0.012), p) * np.exp(-p / 0.035), 0.0, 0.9)
    return x


def syn_licznik():
    """licznik ogonów, dziewięć liczb co 0,083 s: wibrafon i szarpnięta struna, suche „tk”, puszyste „fwp” ogona; coraz wyżej i coraz głośniej"""
    x, dl = np.zeros(int(1.10 * SR)), 0.36
    t = czas(dl)
    for k, n in enumerate(OGONY):
        s = struna(midi(n), dl, 0.6, 760 + k)
        fwp = pasmo(szum(dl, 770 + k), 700, 3800) * np.exp(-((t - 0.022) / 0.012) ** 2)
        y = 0.85 * wibrafon(midi(n), dl, k) + 0.55 * s / abs(s).max() * np.exp(-t / 0.12) + 0.35 * klawisz(midi(n + 12), dl, 0.7) + 0.45 * trzask(dl, 3400, 0.003, 762 + k, 0.6) + 0.35 * fwp / abs(fwp).max()
        poloz(x, y, 0.083 * k, 0.60 + 0.05 * k)
    return x


def syn_korona():
    """mała korona spada na głowę: „dzyń” (As6), podskakuje i siada krzywo"""
    x = np.zeros(int(0.8 * SR))
    for s, m, g in ((0.0, 1.0, 1.0), (0.10, 1.06, 0.45), (0.165, 1.03, 0.22)):
        poloz(x, dzwonek(1661.2 * m, 0.6, ((1, 1, 0.13), (1.51, 0.7, 0.10), (2.66, 0.5, 0.06), (4.1, 0.3, 0.03)), a=0.0006) + 0.25 * trzask(0.6, 5000, 0.003, 771), s, g)
    return x


def syn_stroj():
    """stary strój pęka na kostki: trzask szwów i czterdzieści klocków sypie się na murawę"""
    t = czas(0.9)
    return kosteczki(0.9, 42, 775, 0.015, 0.17) + 0.9 * np.tanh(3 * pasmo(szum(0.9, 776), 500, 5200) * np.exp(-t / 0.022))


def syn_merda():
    """ogony merdają same: miękkie „fup-fup-fup”, coraz szybciej, a on udaje, że nic nie wie (1,3 s)"""
    dl, s, k = 1.3, 0.05, 0
    x = np.zeros(int((dl + 0.2) * SR))
    while s < dl - 0.12:
        p = czas(0.13)
        n = przesuwny(szum(0.13, 780 + k), (760, 980)[k % 2] * (1 + 0.5 * np.sin(np.pi * p / 0.13)), 1.1) * np.sin(np.pi * p / 0.13) ** 1.6
        poloz(x, n / abs(n).max(), s, 0.75 + 0.25 * (k % 2))
        s, k = s + max(0.095, 0.150 - 0.007 * k), k + 1
    return x[: int(dl * SR)]


# Nine w zagrodzie
def syn_puf9():
    """jeden lis robi się dwoma: miękkie, okrągłe „puf” i dwie nuty wibrafonu tuż obok siebie"""
    dl = 0.60
    t = czas(dl)
    n = przesuwny(szum(dl, 785), 380 + 1300 * np.exp(-t / 0.05), 0.9) * np.clip(t / 0.006, 0, 1) * np.exp(-t / 0.075)
    x = 1.2 * n / abs(n).max() + 0.7 * ton(180 + 260 * np.exp(-t / 0.03), t) * np.exp(-t / 0.06)
    poloz(x, wibrafon(midi(73), 0.5), 0.03, 0.40)
    poloz(x, wibrafon(midi(77), 0.45, 1), 0.10, 0.40)
    return x


def syn_miedzy():
    """piłka między nogami: podanie, szybkie „fiuu” pod spodem i tamten trzy razy podskakuje z radości"""
    x, t = np.zeros(int(1.15 * SR)), czas(0.30)
    u = t / 0.30
    f = 1500 * 2 ** (-1.3 * np.sin(np.pi * u) ** 1.2)
    poloz(x, _podanie(midi(70), 0.30), 0.0, 0.55)
    poloz(x, (ton(f, t) + 0.7 * przesuwny(szum(0.30, 791), f, 4.0)) * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.7, 0.03, 0.42)
    for i, (s, n) in enumerate(((0.26, 73), (0.56, 77), (0.86, 80))):
        p = czas(0.20)
        f = midi(n) * 2 ** (0.45 * np.sin(np.pi * np.clip(p / 0.16, 0, 1)))
        poloz(x, (ton(f, p) + 0.3 * ton(2 * f, p)) * np.clip(p / 0.006, 0, 1) * np.exp(-p / 0.055), s, 0.50 - 0.06 * i)
    return x


def syn_klik():
    """dwóch lisów wskakuje w jednego: krótkie zassanie, czyste „klik” i korona, która w 0,33 s siada krzywo"""
    x, t = np.zeros(int(0.95 * SR)), czas(0.2)
    poloz(x, 1.2 * trzask(0.2, 2100, 0.0045, 795, 0.6) + dzwonek(740, 0.2, ((1, 1, 0.022), (2.4, 0.6, 0.012), (4.6, 0.3, 0.006)), a=0.0006) + 0.7 * ton(520 * 2 ** (-1.2 * np.clip(t / 0.05, 0, 1)), t) * np.exp(-t / 0.028), 0.0)
    poloz(x, syn_korona(), 0.33, 0.34)
    return x


def syn_ogony():
    """ogony biją brawo: puszyste „paf-paf-paf”, każdy ogon trochę inaczej"""
    x, r = np.zeros(int(1.25 * SR)), np.random.default_rng(799)
    for k in range(9):
        for j in range(3):  # trzy pary ogonów prawie naraz
            p, f = czas(0.09), r.uniform(420, 900)
            n = pasmo(szum(0.09, 800 + 3 * k + j), 0.6 * f, 3.4 * f) * np.clip(p / 0.003, 0, 1) * np.exp(-p / 0.012)
            poloz(x, n / abs(n).max() + 0.4 * ton(0.55 * f * (1 + np.exp(-p / 0.008)), p) * np.exp(-p / 0.014), 0.02 + 0.122 * k + r.uniform(0, 0.022), r.uniform(0.5, 1) * (0.7 + 0.3 * np.sin(np.pi * k / 8)))
    return x


# ------------------------------------------------------------------ jedenasta runda (piąte nagranie): ROYAL ORB, sala tronowa w chmurach. Wszystko w C; uderzenia serca idą całymi tonami w górę (C D E Fis Gis B), więc na pytanie odpowiada dopiero fanfara
O_NISKO = ((430, 70, 1.0), (820, 90, 0.75), (2400, 200, 0.22), (3200, 260, 0.12))  # niskie „ooo”
A_JASNO = ((880, 110, 1.0), (1300, 130, 0.8), (2900, 220, 0.45), (3700, 280, 0.25))  # jasne „aaa”


def rowny(x):
    return x / (abs(x).max() + 1e-9)


def syn_chmury():
    """sala zjeżdża przez chmury: wiatr coraz bliżej i niski chór na pustej kwincie C–G; urywa się, gdy kamień siada (1,05 s)"""
    dl = 1.05
    t = czas(dl)
    u = t / dl
    wiatr = rowny(przesuwny(szum(dl, 820), 300 * 2 ** (2.1 * u ** 1.2 + 0.30 * np.sin(TAU * 1.6 * t)), 1.2)) + 0.45 * rowny(przesuwny(szum(dl, 821), 1700 * 2 ** (1.3 * u), 2.2))
    glos = rowny(chor([(65.4, 0.5), (98.0, 0.7), (130.8, 1), (196.0, 1), (261.6, 0.8), (392.0, 0.45)], dl, 822, wejscie=0.45, formanty=O_NISKO, gasnie=0.03))
    return (0.75 * wiatr * (0.06 + 0.94 * u ** 1.7) + 0.80 * glos * (0.25 + 0.75 * u)) * np.clip(t / 0.05, 0, 1) * np.clip((dl - t) / 0.035, 0, 1)


def syn_kamien():
    """ogromna płyta miękko siada na chmurach: okrągłe „bum”, krótkie szurnięcie kamienia i kilka okruchów; bez huku"""
    dl = 1.15
    t = czas(dl)
    f = 60 + 40 * np.exp(-t / 0.045)
    x = np.tanh(2.4 * ton(f, t) * np.exp(-t / 0.21)) + 0.80 * np.tanh(2.2 * ton(2.01 * f, t) * np.exp(-t / 0.16)) + 0.60 * ton(3.03 * f, t) * np.exp(-t / 0.11) + 0.50 * ton(4.98 * f, t) * np.exp(-t / 0.075) + 0.38 * ton(7.1 * f, t) * np.exp(-t / 0.05)
    szur = pasmo(szum(dl, 824), 260, 1300) * (0.9 * np.exp(-t / 0.055) + 0.45 * np.exp(-((t - 0.16) / 0.07) ** 2))
    x += 0.95 * ton(352 * (1 + 0.2 * np.exp(-t / 0.01)), t) * np.exp(-t / 0.055) + 0.60 * ton(541, t) * np.exp(-t / 0.035)  # środek uderzenia, słyszalny z telefonu
    x = (x + 2.6 * szur) * np.clip(t / 0.007, 0, 1)
    r = np.random.default_rng(825)
    for k in range(9):
        s = 0.14 + r.exponential(0.16)
        if s < 0.9:
            poloz(x, trzask(0.12, r.uniform(700, 1900), r.uniform(0.006, 0.014), 826 + k, 0.45), s, r.uniform(0.10, 0.26) * np.exp(-s / 0.5))
    return x * zanik(dl, 0.3)


def syn_fuch():
    """zapala się para pochodni: „fuch!”, płomień łapie powietrze, chwilę trzaska i cichnie"""
    dl = 0.60
    t = czas(dl)
    x = rowny(przesuwny(szum(dl, 836), 230 + 1650 * np.exp(-((t - 0.05) / 0.05) ** 2) + 260 * np.exp(-t / 0.25), 0.9)) * np.clip(t / 0.016, 0, 1) ** 1.5 * (np.exp(-np.clip(t - 0.045, 0, 9) / 0.075) + 0.10 * np.exp(-t / 0.30))
    x += 0.34 * ton(110 + 120 * np.exp(-t / 0.05), t) * np.clip(t / 0.012, 0, 1) * np.exp(-t / 0.085)
    isk = pasmo(ziarna(np.clip((t - 0.05) / 0.05, 0, 1) * np.exp(-t / 0.22), 837), 1500, 7000)
    return (x + 0.35 * rowny(isk)) * zanik(dl, 0.2)


def syn_slup():
    """słup światła zjeżdża z nieba: szmer i iskry coraz niżej, ostatnia gaśnie tuż nad postumentem (0,65 s)"""
    dl = 1.05
    x, t, r = np.zeros(int(dl * SR)), czas(dl), np.random.default_rng(840)
    u = np.clip(t / 0.65, 0, 1)
    skala = (0, 2, 4, 6, 8, 10)  # te same całe tony co serce
    for k in range(40):
        v = k / 39
        st = int(round(30 - 23 * v + r.uniform(-1.2, 1.2)))
        f = 523.25 * 2 ** ((skala[st % 6] + 12 * (st // 6)) / 12 - 0.5)
        poloz(x, dzwonek(f, 0.34, ((1, 1, 0.075), (2.76, 0.30, 0.03), (5.4, 0.14, 0.012)), a=0.002), 0.61 * v ** 0.9, (0.35 + 0.65 * r.random()) * (0.45 + 0.55 * np.sin(np.pi * min(1, 0.15 + v))))
    szmer = rowny(przesuwny(szum(dl, 841), 9000 * 2 ** (-3.0 * u), 1.6)) * np.sin(np.pi * np.clip(t / 0.70, 0, 1)) ** 0.7
    swiatlo = sum(g * ton(f * 2 ** (-1.0 * u), t) for f, g in ((2093, 1), (3136, 0.6), (4186, 0.35))) * np.sin(np.pi * np.clip(t / 0.72, 0, 1)) ** 1.2
    return 0.60 * rowny(x) + 0.42 * szmer + 0.10 * swiatlo


def syn_orszak():
    """kilka kul spada w słupie światła: deszcz małych dzwoneczków, najgęstszy w połowie (0,65 s), potem ostatnie krople"""
    x, r = np.zeros(int(1.35 * SR)), np.random.default_rng(845)
    for k in range(34):
        s = 0.02 * k if k < 3 else 0.62 * r.beta(1.5, 1.6) if k < 30 else 0.62 + 0.07 * (k - 29)
        n = r.choice((84, 86, 88, 90, 91, 93, 96, 98, 100, 103))
        poloz(x, dzwonek(midi(n), 0.42, ((1, 1, 0.09), (2.0, 0.25, 0.05), (3.93, 0.22, 0.02), (6.3, 0.12, 0.01)), a=0.0008) + 0.10 * trzask(0.42, 6500, 0.002, 846 + k), s, r.uniform(0.35, 1.0) * (0.6 if k >= 30 else 1))
    t = czas(1.35)
    szmer = rowny(przesuwny(szum(1.35, 890), 8500 * 2 ** (-2.4 * np.clip(t / 0.65, 0, 1)), 1.4)) * np.sin(np.pi * np.clip(t / 0.75, 0, 1)) ** 0.8
    return rowny(x) + 0.22 * szmer


def syn_dong():
    """królewska kula zawisa: metaliczne „dong” (C) i cienka szklana nuta, która cicho trwa, aż wszystko ucichnie"""
    dl = 3.7
    t = czas(dl)
    x = dzwonek(261.63, dl, ((0.5, 0.60, 0.70), (1, 1, 0.62), (1.498, 0.35, 0.40), (2.003, 0.85, 0.42), (2.76, 0.55, 0.22), (4.07, 0.42, 0.13), (5.43, 0.34, 0.08), (6.80, 0.24, 0.05), (8.93, 0.18, 0.025), (11.3, 0.10, 0.012)), a=0.0012) + 0.30 * trzask(dl, 2400, 0.004, 850, 0.6)
    nuta = sum(g * np.sin(TAU * f * t + p) * (1 + d * np.sin(TAU * b * t + p)) for f, g, d, b, p in ((523.25, 1.0, 0.25, 0.8, 0.3), (524.15, 0.55, 0, 0, 1.0), (1046.5, 0.65, 0.35, 1.3, 2.0), (1048.3, 0.40, 0, 0, 0.1), (2093.0, 0.16, 0.5, 2.1, 1.2), (3139.5, 0.06, 0.6, 2.9, 0.7)))
    return rowny(x) + 0.075 * nuta * np.clip((t - 0.10) / 0.7, 0, 1) * zanik(dl, 0.7)


def serce_kuli(k):
    """„dum-dum” królewskiej kuli, k-te uderzenie: każde o cały ton wyżej (C D E Fis Gis B) i trochę pełniejsze, a pod nim coraz mocniej drżą niskie struny"""
    dl, m = 0.85, 2 ** ((k - 1) / 6)
    x = np.zeros(int(dl * SR))
    for s, g, z in ((0.0, 1.0, 0.105), (0.150, 0.80, 0.085)):
        p = czas(0.55)
        f = 65.41 * m * (1 + 1.3 * np.exp(-p / 0.013))
        y = np.tanh(3.4 * ton(f, p) * np.exp(-p / z)) + 0.90 * np.tanh(2.8 * ton(2 * f, p) * np.exp(-p / (0.9 * z))) + 0.55 * ton(3 * f, p) * np.exp(-p / (0.75 * z)) + 0.62 * ton(4 * f, p) * np.exp(-p / (0.65 * z)) + 0.55 * ton(6 * f, p) * np.exp(-p / (0.60 * z)) + 0.38 * ton(8 * f, p) * np.exp(-p / (0.45 * z))
        y += 1.25 * ton(392.0 * m ** 0.7 * (1 + 0.35 * np.exp(-p / 0.007)), p) * np.exp(-p / 0.034) + 0.55 * ton(587.3 * m ** 0.7, p) * np.exp(-p / 0.022)  # „skóra” bębna: to słychać z telefonu
        poloz(x, (y + 1.30 * pasmo(szum(0.55, 855), 260, 1200) * np.exp(-p / 0.022)) * np.clip(p / 0.0025, 0, 1) * zanik(0.55, 0.1), s, g)
    t, r = czas(dl), np.random.default_rng(856 + k)
    glosy = ((1, 0.8), (2, 1.0), (3, 0.75), (4, 0.6)) + (((6, 0.45),) if k >= 4 else ()) + (((8, 0.40),) if k >= 5 else ())
    s = sum(g * pila(65.41 * m * q * 2 ** (r.normal(0, 5) / 1200), t, r.random()) for q, g in glosy for _ in range(3))
    s = rowny(pasmo(s, 150, 1300 + 260 * k)) * (0.55 + 0.45 * np.sin(TAU * 12.5 * t) ** 2) * np.clip((t - 0.02) / 0.20, 0, 1) * np.exp(-np.clip(t - 0.30, 0, 9) / 0.22)
    return rowny(x) + (0.20 + 0.04 * k) * s * zanik(dl, 0.25)


def syn_serce_kuli1():
    return serce_kuli(1)


def syn_serce_kuli2():
    return serce_kuli(2)


def syn_serce_kuli3():
    return serce_kuli(3)


def syn_serce_kuli4():
    return serce_kuli(4)


def syn_serce_kuli5():
    return serce_kuli(5)


def syn_serce_kuli6():
    return serce_kuli(6)


def syn_obrecz():
    """złota obręcz pęka: suchy trzask i brzęk metalu, a po pół sekundy kawałki dzwonią o posadzkę"""
    dl = 1.30
    x, r = np.zeros(int(dl * SR)), np.random.default_rng(865)
    poloz(x, dzwonek(1174.7, 0.5, ((1, 0.8, 0.07), (1.47, 1, 0.09), (2.09, 0.8, 0.06), (2.56, 0.6, 0.05), (3.39, 0.5, 0.03), (4.9, 0.35, 0.015)), a=0.0004) + 1.6 * trzask(0.5, 3000, 0.006, 866, 0.7) + 0.9 * trzask(0.5, 900, 0.010, 867, 0.6), 0.0, 1.0)
    poloz(x, trzask(0.2, 4200, 0.004, 868, 0.6), 0.022, 0.8)
    for k in range(8):  # osiem kawałków: każdy uderza, odbija się raz albo dwa razy i leży
        s, f, g = 0.46 + 0.035 * k + r.uniform(0, 0.05), r.uniform(1500, 3300), r.uniform(0.25, 0.60)
        for d in (0.0, r.uniform(0.09, 0.14), r.uniform(0.18, 0.24)):
            if s + d < dl - 0.1:
                poloz(x, dzwonek(f, 0.16, ((1, 1, 0.030), (1.52, 0.7, 0.022), (2.7, 0.45, 0.012), (4.3, 0.2, 0.006)), a=0.0004) + 0.35 * trzask(0.16, 5200, 0.002, 870 + 3 * k), s + d, g)
            g *= 0.45
    return x


def perla(nuty, odstep, dl=0.62):
    """dzwoneczek, który wyskakuje z pękniętej kuli: dwie albo trzy szybkie nuty w górę"""
    x = np.zeros(int(dl * SR))
    for i, n in enumerate(nuty):
        poloz(x, dzwonek(midi(n), dl - odstep * i, ((1, 1, 0.13), (2.0, 0.35, 0.07), (3.0, 0.20, 0.04), (5.2, 0.16, 0.015)), a=0.0008) + 0.5 * klawisz(midi(n - 12), dl - odstep * i, 0.6), odstep * i, 0.7 + 0.3 * (i == len(nuty) - 1))
    return x


def syn_perla3():
    """RARE: dwie nuty"""
    return perla((84, 91), 0.055)


def syn_perla4():
    """EPIC: trzy nuty, wyżej"""
    return perla((88, 91, 96), 0.050)


def syn_podmuch_gasnie():
    """trzy pary pochodni gasną jedna po drugiej (co 0,1 s), każda z niższym „fuuu”, a podmuch opada, aż nic nie zostaje"""
    dl = 1.05
    t = czas(dl)
    x = rowny(przesuwny(szum(dl, 900), 2600 * 2 ** (-3.6 * np.clip(t / 0.8, 0, 1) ** 0.7), 1.4)) * np.clip(t / 0.02, 0, 1) * np.exp(-t / 0.28)
    for k in range(3):
        p = czas(0.4)
        y = rowny(przesuwny(szum(0.4, 901 + k), (1500, 1150, 850)[k] * 2 ** (-1.8 * np.clip(p / 0.2, 0, 1)), 1.6)) * np.clip(p / 0.004, 0, 1) * np.exp(-p / 0.07) + 0.5 * ton((240, 190, 150)[k] * 2 ** (-1.2 * np.clip(p / 0.2, 0, 1)), p) * np.exp(-p / 0.08)
        poloz(x, y, 0.1 * k, 0.9)
    f = 233.1 * 2 ** (-1.6 * np.clip(t / 0.9, 0, 1) ** 0.8)  # B z ostatniego uderzenia serca zjeżdża w pustkę
    return x + 0.35 * (ton(f, t) + 0.6 * ton(1.5 * f, t) + 0.4 * ton(2 * f, t)) * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.33) * zanik(dl, 0.2)


def syn_glaz():
    """księżyc zasłania słońce: bardzo niski, wolny pomruk, jakby ktoś przesuwał głaz wielki jak góra (1 s)"""
    dl = 1.20
    t = czas(dl)
    u = np.clip(t / 1.0, 0, 1)
    obw = np.sin(np.pi * np.clip(t / 1.12, 0, 1)) ** 0.6
    ziarnisty = 0.45 + 0.55 * np.clip(dol(np.random.default_rng(910).standard_normal(len(t)), 22) * 60, -1, 1) ** 2  # kamień rusza się skokami
    zgrzyt = 0.8 * rowny(pasmo(szum(dl, 911), 90, 330)) + 1.25 * rowny(pasmo(szum(dl, 912), 330, 1300)) * ziarnisty
    f = 43.6 * 2 ** (-0.35 * u)
    bas = np.tanh(2.6 * ton(f, t)) + 0.8 * np.tanh(2 * ton(2 * f, t)) + 0.60 * ton(3 * f, t) + 0.60 * ton(5 * f, t) + 0.45 * ton(8 * f, t) + 0.30 * ton(13 * f, t)
    return (1.1 * zgrzyt * (0.5 + 0.5 * ziarnisty) + 0.55 * bas) * obw


def syn_szing():
    """otwiera się dwoje zimnych oczu: „szing… szing!”, cienkie, z odrobiną lodu"""
    x = np.zeros(int(1.0 * SR))
    for s, m, g in ((0.0, 1.0, 0.8), (0.085, 1.189, 1.0)):
        d = 0.85
        t = czas(d)
        slizg_ = 1 + 0.05 * np.clip(t / 0.10, 0, 1)
        y = sum(a * ton(f * m * slizg_, t) * np.exp(-t / z) for f, a, z in ((1864.7, 1.0, 0.20), (2793.8, 0.8, 0.16), (4699, 0.55, 0.10), (6645, 0.35, 0.06), (8870, 0.2, 0.03)))
        ostrze = rowny(przesuwny(szum(d, 915 + int(100 * s)), 3200 * 2 ** (1.2 * np.clip(t / 0.10, 0, 1)), 3.0)) * np.sin(np.pi * np.clip(t / 0.16, 0, 1)) ** 0.8
        poloz(x, (rowny(y) + 0.8 * ostrze) * np.clip(t / 0.004, 0, 1) * zanik(d, 0.3), s, g)
    return x


def syn_lisi_pomruk():
    """gdzieś z ciemności: cichy, niski pomruk lisa, który drży i unosi się na końcu"""
    dl = 0.75
    t = czas(dl)
    u = t / dl
    f = 92 * 2 ** (0.35 * u ** 2)
    x = pila(f, t) * (0.55 + 0.45 * np.sin(TAU * 27 * t) ** 2) + 0.35 * pasmo(szum(dl, 920), 200, 1800) * (0.4 + 0.6 * np.sin(TAU * 27 * t) ** 2)
    return (pasmo(x, 160, 420) + 0.8 * pasmo(x, 600, 1050) + 0.35 * pasmo(x, 1900, 2700)) * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.8


LISIE = (72, 73, 77, 79, 82, 84, 85)  # skala in-sen: ciemna i japońska; w geście lisicy te same siedem dzwonków gra już jasno


def syn_ogniki():
    """siedem lisich ogni co 0,095 s, od lewej: szklane „ting” coraz wyżej, każde z cichym „fuch”"""
    x = np.zeros(int(1.15 * SR))
    for k, n in enumerate(LISIE):
        t = czas(0.5)
        y = dzwonek(midi(n), 0.5, ((1, 1, 0.13), (2.32, 0.45, 0.07), (4.25, 0.35, 0.035), (6.63, 0.2, 0.015)), a=0.001) + 0.30 * dzwonek(2 * midi(n), 0.5, ((1, 1, 0.06),), a=0.001)
        fu = rowny(przesuwny(szum(0.5, 925 + k), 500 + 1500 * np.exp(-((t - 0.035) / 0.03) ** 2), 1.0)) * np.clip(t / 0.01, 0, 1) * np.exp(-t / 0.05)
        poloz(x, y + 0.34 * fu, 0.095 * k, 0.62 + 0.38 * k / 6)
    return x


def syn_wsysa():
    """cisza przed otwarciem: powietrze i całe światło wpadają do kuli, dźwięk od tyłu, urywa się w pół oddechu (0,30 s)"""
    dl = 0.30
    t = czas(dl)
    u = t / dl
    x = rowny(przesuwny(szum(dl, 935), 420 * 2 ** (3.2 * u ** 1.6), 1.3)) * u ** 2.2
    nuta = sum(g * ton(f * 2 ** (0.5 * u ** 2), t) for f, g in ((392.0, 1), (587.3, 0.7), (1174.7, 0.5), (1760, 0.3)))
    return (x + 0.16 * nuta * u ** 3) * np.clip((dl - t) / 0.006, 0, 1)


def syn_puf_kuli():
    """kula otwiera się jak kwiat: miękkie, wielkie „puf” powietrza"""
    dl = 0.55
    t = czas(dl)
    x = rowny(przesuwny(szum(dl, 940), 320 + 2300 * np.exp(-t / 0.045), 0.8)) * np.clip(t / 0.003, 0, 1) * (np.exp(-t / 0.060) + 0.16 * np.exp(-t / 0.20))
    f = 105 + 210 * np.exp(-t / 0.028)
    return x + 0.85 * np.tanh(2 * ton(f, t) * np.exp(-t / 0.085)) + 0.45 * ton(2.02 * f, t) * np.exp(-t / 0.05)


def syn_platki():
    """sześć płatków z klocków otwiera się jeden po drugim: szybkie, drewniane „tk-tk-tk”, coraz wyżej (0,2 s)"""
    x = np.zeros(int(0.42 * SR))
    for k, n in enumerate((67, 69, 71, 74, 76, 79)):
        t = czas(0.13)
        y = dzwonek(midi(n), 0.13, ((1, 1, 0.022), (2.71, 0.6, 0.010), (5.1, 0.35, 0.005)), a=0.0005) + 0.9 * trzask(0.13, 2300 + 180 * k, 0.0035, 945 + k, 0.6) + 0.5 * ton(0.5 * midi(n), t) * np.exp(-t / 0.018)
        poloz(x, y, 0.034 * k, 0.72 + 0.056 * k)
    return x


def lot_na_tron(dl, dol_, szczyt, spada, ziarno, zawis=None):
    """zwierzak leci z kuli na tron: świst w górę i z powrotem w dół; zawis: (od, do) chwila, w której prawie nic nie słychać"""
    t = czas(dl)
    u = t / dl
    f = dol_ * 2 ** (szczyt * np.sin(np.pi * np.clip(u, 0, 1)) + spada * u ** 3)
    g = np.clip(t / 0.03, 0, 1) * (0.45 + 0.55 * np.abs(np.cos(np.pi * u))) * np.clip((dl - t) / 0.02, 0, 1)
    if zawis:
        g *= 1 - 0.85 * np.clip((t - zawis[0]) / 0.06, 0, 1) * np.clip((zawis[1] - t) / 0.06 + 1, 0, 1)
    return rowny(przesuwny(szum(dl, ziarno), f, 1.6)) * g


def syn_wlot():
    """RARE, EPIC, LEGENDARY: skok z obrotem prosto na tron (0,58 s)"""
    dl = 0.58
    t = czas(dl)
    return lot_na_tron(dl, 520, 1.3, 0, 950) + 0.16 * ton(420 * 2 ** (1.0 * np.sin(np.pi * np.clip(t / dl, 0, 1))), t) * np.sin(np.pi * np.clip(t / dl, 0, 1)) ** 1.3


def syn_wlot_gryfa():
    """MYTHIC: wzbija się nad tron, przez chwilę wisi w powietrzu i spada jak kamień (0,86 s)"""
    dl = 0.86
    t = czas(dl)
    x = lot_na_tron(dl, 420, 0.9, 1.9, 951, (0.33, 0.58))
    pika = np.clip((t - 0.60) / 0.26, 0, 1)
    return x * (1 + 1.2 * pika ** 2) + 0.22 * ton(900 * 2 ** (-1.7 * pika), t) * pika ** 1.5 * np.clip((dl - t) / 0.01, 0, 1)


def syn_wlot_pegaza():
    """DIVINE: unosi się po spirali, dwa miękkie machnięcia skrzydeł i smuga dzwonków, coraz wyżej (1,2 s)"""
    dl = 1.45
    x, t = np.zeros(int(dl * SR)), czas(1.2)
    poloz(x, lot_na_tron(1.2, 480, 1.1, 0, 952) * np.sin(np.pi * np.clip(t / 1.2, 0, 1)) ** 0.5, 0.0, 0.55)
    for k, s in enumerate((0.05, 0.57)):
        p = czas(0.42)
        poloz(x, rowny(przesuwny(szum(0.42, 953 + k), 260 + 520 * np.sin(np.pi * np.clip(p / 0.36, 0, 1)), 0.9)) * np.sin(np.pi * np.clip(p / 0.36, 0, 1)) ** 1.6, s, 0.75)
    for k in range(26):
        v = k / 25
        n = (72, 76, 79, 83, 84, 88, 91, 95, 96, 100, 103)[int(v * 10.99)]
        poloz(x, dzwonek(midi(n), 0.38, ((1, 1, 0.10), (3.0, 0.2, 0.03))), 0.08 + 1.05 * v, 0.16 + 0.16 * (k % 3 == 0))
    return x


def syn_wlot_lisicy():
    """SECRET: z ciemności wyskakuje wysoko i cicho, za nią siedem ogników; na końcu dźwięk opada w tron (0,7 s)"""
    dl = 0.70
    t = czas(dl)
    x = lot_na_tron(dl, 360, 1.7, 0, 956) * 0.9
    f = 233.1 * 2 ** (1.0 * np.sin(np.pi * np.clip(t / dl, 0, 1)) - 0.83 * np.clip((t - 0.35) / 0.35, 0, 1))
    y = x + 0.25 * (ton(f, t) + 0.5 * ton(1.5 * f, t)) * np.sin(np.pi * np.clip(t / dl, 0, 1))
    for k, n in enumerate(LISIE):
        poloz(y, dzwonek(midi(n + 12), 0.25, ((1, 1, 0.05), (2.32, 0.3, 0.02))), 0.05 + 0.08 * k, 0.12)
    return y * np.clip((dl - t) / 0.02, 0, 1)


def syn_poduszka():
    """łapki siadają na aksamitnej poduszce tronu: miękkie „pum” i odrobina kurzu"""
    dl = 0.40
    t = czas(dl)
    f = 118 + 120 * np.exp(-t / 0.018)
    return np.tanh(1.8 * ton(f, t) * np.exp(-t / 0.060)) + 0.5 * ton(2.03 * f, t) * np.exp(-t / 0.04) + 0.9 * rowny(dol(szum(dl, 960), 1400)) * np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.035) + 0.12 * pasmo(szum(dl, 961), 2500, 8000) * np.exp(-t / 0.06)


def syn_dzyn_korony():
    """królewska korona siada na głowie: czyste, bogate „dzyń” (C) i jedno małe odbicie"""
    x = np.zeros(int(1.5 * SR))
    for s, m, g in ((0.0, 1.0, 1.0), (0.120, 1.004, 0.30)):
        poloz(x, dzwonek(1046.5 * m, 1.35, ((1, 0.85, 0.42), (1.498, 0.45, 0.30), (2.0, 1.0, 0.34), (2.997, 0.50, 0.20), (4.02, 0.55, 0.13), (5.43, 0.30, 0.07), (8.1, 0.22, 0.03)), a=0.0006) + 0.5 * trzask(1.35, 5200, 0.0025, 965), s, g)
    t = czas(1.5)
    return x * (1 + 0.12 * np.sin(TAU * 7.3 * t) * np.clip(t / 0.2, 0, 1))


# gesty na tronie
def syn_ciosy():
    """panda karateka: trzy ciosy (0,24 / 0,46 / 0,76 s), przed każdym świst łapy, klocek pęka z trzaskiem na osiem kostek; na końcu ręce w górę i trzy wesołe nuty"""
    x = np.zeros(int(1.62 * SR))
    for k, s in enumerate((0.24, 0.46, 0.76)):
        p = czas(0.12)
        poloz(x, rowny(przesuwny(szum(0.12, 970 + k), 700 * 2 ** (1.6 * p / 0.12), 1.4)) * (p / 0.12) ** 2 * np.clip((0.12 - p) / 0.006, 0, 1), s - 0.115, 0.45 + 0.1 * k)
        p, f = czas(0.35), (300, 262, 220)[k]
        cios = 1.0 * np.tanh(2.5 * ton(f * (1 + 0.8 * np.exp(-p / 0.006)), p) * np.exp(-p / 0.030)) + 1.5 * trzask(0.35, 1700, 0.007, 973 + k, 0.7) + 0.8 * trzask(0.35, 4300, 0.003, 976 + k, 0.6) + 0.6 * ton(0.5 * f, p) * np.exp(-p / 0.05)
        poloz(x, cios, s, (0.80, 0.86, 1.0)[k])
        poloz(x, kosteczki(0.55, 9, 980 + 20 * k, 0.03, 0.12), s, 0.42)
    for i, n in enumerate((79, 84, 88)):
        poloz(x, klawisz(midi(n), 0.45, 0.8), 1.00 + 0.065 * i, 0.30 + 0.05 * i)
    return x


def syn_peleryna():
    """pingwin zawija peleryną: ciężki aksamit furczy w obrocie (0–0,62 s), a przy ukłonie miękko opada (0,84 s)"""
    dl = 1.5
    t = czas(dl)
    x = np.zeros(len(t))
    for s, d, f, g in ((0.03, 0.26, 620, 0.8), (0.24, 0.28, 760, 1.0), (0.44, 0.24, 560, 0.7), (0.74, 0.22, 480, 0.55), (1.12, 0.22, 640, 0.35)):
        p = czas(d)
        poloz(x, rowny(przesuwny(szum(d, 1040 + int(100 * s)), f * (0.7 + 0.9 * np.sin(np.pi * p / d)), 1.0)) * np.sin(np.pi * p / d) ** 1.4 * (0.75 + 0.25 * np.sin(TAU * 23 * p)), s, g)
    return x


def syn_kopyta():
    """pegaz opada na przednie nogi: dwa złote kopyta o kamień, „klop-klop”"""
    x = np.zeros(int(0.6 * SR))
    for s, m, g in ((0.0, 1.0, 1.0), (0.062, 1.13, 0.75)):
        t = czas(0.35)
        poloz(x, dzwonek(620 * m, 0.35, ((1, 1, 0.032), (1.71, 0.7, 0.020), (2.9, 0.4, 0.010), (4.6, 0.25, 0.005)), a=0.0005) + 0.8 * np.tanh(2 * ton(170 * m * (1 + 0.6 * np.exp(-t / 0.01)), t) * np.exp(-t / 0.05)) + 0.8 * trzask(0.35, 2100, 0.005, 1050 + int(100 * s), 0.6), s, g)
    return x


def syn_siedem_dzwonkow():
    """siedem ogonów kitsune: te same dzwonki co lisie ognie, ale już jasno, po pentatonice C-dur, co 0,1 s; ostatni świeci najdłużej"""
    x = np.zeros(int(1.55 * SR))
    for k, n in enumerate((79, 81, 84, 86, 88, 91, 96)):
        d = 0.85 if k == 6 else 0.5
        poloz(x, dzwonek(midi(n), d, ((1, 1, 0.30 if k == 6 else 0.14), (2.0, 0.35, 0.09), (3.93, 0.25, 0.035), (6.3, 0.14, 0.015)), a=0.0008) + 0.25 * klawisz(midi(n - 12), d, 0.5), 0.1 * k, 0.60 + 0.066 * k)
    return x


# ------------------------------------------------------------------ dwunasta runda (piąte nagranie): strzał MIDAS PAW, złoto i monety. Wszystko w G; dong, moneta i opuszka zmieniają wysokość przez tempo
KRAZEK = ((1.0, 1.0, 1.0), (1.006, 0.45, 1.1), (1.498, 0.42, 0.60), (2.33, 0.80, 0.42), (2.345, 0.35, 0.45), (3.91, 0.55, 0.24), (4.11, 0.40, 0.20), (6.3, 0.30, 0.12), (6.71, 0.25, 0.10))  # tak drga metalowy krążek: (krotność, głośność, ile razy dłużej niż podstawa)


def _krazek(f, dl, z, twardo=1.0):
    """metalowy krążek uderzony raz: podstawa f gaśnie w z sekund; twardo: ile góry"""
    return dzwonek(f, dl, [(k, g * (twardo if k > 2 else 1), z * m) for k, g, m in KRAZEK], a=0.0004) + 0.35 * twardo * trzask(dl, 5200, 0.0018, int(f))


def syn_brzdek():
    """ciężka złota moneta uderza o ziemię: „brzdęk” i dwa małe odbicia; G6, inne nuty przez tempo"""
    x = np.zeros(int(0.60 * SR))
    for s, m, g, z in ((0.0, 1.0, 1.0, 0.125), (0.052, 1.012, 0.36, 0.07), (0.083, 1.02, 0.15, 0.05)):
        poloz(x, _krazek(1568 * m, 0.48, z), s, g)
    return x


def syn_garsc():
    """garść monet: jedenaście brzdęków prawie naraz, każdy na innej nucie (G A H D E)"""
    x, r = np.zeros(int(0.62 * SR)), np.random.default_rng(1044)
    for i in range(11):
        s = 0.0 if i == 0 else 0.012 + r.exponential(0.050)
        f = 1568 * 2 ** (((0, 2, 4, 7, 9)[r.integers(5)] + 12 * r.integers(0, 2)) / 12)
        if s < 0.40:
            poloz(x, _krazek(f, 0.30, r.uniform(0.03, 0.09)), s, (1.0 if i == 0 else r.uniform(0.35, 0.8)) * np.exp(-s / 0.20))
    return x


def syn_ching():
    """rękawica gotowa: krótkie szurnięcie metalu w górę (0,045 s) i jasne „ching” świeżo wybitej monety, która jeszcze się kręci (G6, D7)"""
    dl, s = 1.20, 0.045
    x, u, t = np.zeros(int(dl * SR)), czas(s) / s, czas(dl - s)
    poloz(x, rowny(przesuwny(szum(s, 1010), 2600 * 2 ** (1.6 * u), 2.0)) * u ** 1.4, 0.0, 0.7)
    y = _krazek(1568, dl - s, 0.42) + 0.8 * _krazek(2349.3, dl - s, 0.36) + 0.45 * _krazek(3136, dl - s, 0.25) + 0.5 * dzwonek(784, dl - s, ((1, 1, 0.20),))
    kreci = 1 - 0.60 * (0.5 - 0.5 * np.cos(TAU * np.cumsum(13 + 30 * t) / SR)) * np.clip(t / 0.05, 0, 1)
    poloz(x, y * kreci, s)
    return x


def syn_ting():
    """złoto zastyga: czyste, twarde „ting” bez odbicia (C6); posąg, korona i dzwonki przez tempo"""
    dl = 0.90
    return dzwonek(1046.5, dl, ((1, 0.85, 0.30), (1.003, 0.30, 0.34), (1.498, 0.35, 0.20), (2.0, 1.0, 0.24), (2.997, 0.50, 0.15), (4.02, 0.55, 0.10), (5.43, 0.30, 0.06), (8.1, 0.22, 0.025)), a=0.0005) + 0.5 * trzask(dl, 5200, 0.0022, 1050)


def syn_dong_zloty():
    """złota łapa dotyka piłki: wielka złota misa mówi „dong” (G3); pchnięcia w siłowaniu grają ją coraz wyżej, o ton za każdym razem"""
    dl = 1.9
    t = czas(dl)
    f, x = 196.0 * (1 + 0.012 * np.exp(-t / 0.03)), 0
    for k, g, z in ((0.5, 0.45, 0.85), (1, 1.0, 0.80), (1.004, 0.45, 0.9), (2.0, 1.0, 0.62), (2.006, 0.4, 0.7), (2.99, 0.75, 0.42), (4.02, 0.65, 0.32), (5.03, 0.50, 0.22), (6.04, 0.42, 0.17), (7.32, 0.30, 0.10), (8.9, 0.32, 0.09), (11.3, 0.22, 0.06), (14.2, 0.15, 0.04)):
        x = x + g * ton(k * f, t) * np.exp(-t / z)
    x = x * np.clip(t / 0.0015, 0, 1) + 0.9 * ton(95 + 80 * np.exp(-t / 0.02), t) * np.exp(-t / 0.07)  # ciężar łapy
    return (x + 1.3 * pasmo(szum(dl, 1012), 700, 4200) * np.exp(-t / 0.006)) * np.clip((dl - t) / 0.7, 0, 1)


def syn_opuszka():
    """rubinowa opuszka odciska się na niebie: okrągły stempel, miękkie „pok” i czysta nuta (C5); każda następna o ton wyżej"""
    dl = 0.55
    t = czas(dl)
    f = 523.25 * (1 + 0.35 * np.exp(-t / 0.010))
    x = ton(f, t) * np.exp(-t / 0.13) + 0.6 * ton(2 * f, t) * np.exp(-t / 0.085) + 0.35 * ton(3.01 * f, t) * np.exp(-t / 0.05) + 0.2 * ton(5.4 * f, t) * np.exp(-t / 0.025)
    x += 0.8 * ton(150 + 140 * np.exp(-t / 0.012), t) * np.exp(-t / 0.045) + 0.7 * pasmo(szum(dl, 1013), 500, 2600) * np.exp(-t / 0.007)
    return (x + 0.42 * dzwonek(2093, dl, ((1, 1, 0.16), (2.01, 0.4, 0.08), (3.9, 0.3, 0.04)))) * np.clip(t / 0.001, 0, 1) * np.clip((dl - t) / 0.2, 0, 1)


def syn_spada():
    """wielka łapa bierze zamach i spada jak pieczęć: krótki wdech (0,16 s), potem świst coraz niżej i coraz głośniej; urywa się w chwili uderzenia (0,68 s)"""
    dl, w0 = 0.68, 0.16
    t = czas(dl)
    a, b = np.clip(t / w0, 0, 1), np.clip((t - w0) / (dl - w0), 0, 1)
    wdech = rowny(przesuwny(szum(dl, 1014), 420 * 2 ** (2.2 * a), 1.3)) * a ** 1.3 * np.clip((w0 + 0.05 - t) / 0.05, 0, 1)
    f = 1500 * 2 ** (-2.7 * b)
    swist = rowny(przesuwny(szum(dl, 1015), f, 1.5)) + 0.5 * rowny(przesuwny(szum(dl, 1016), 2.7 * f, 2.0))
    drzy = 1 + 0.30 * np.sin(TAU * np.cumsum(11 + 16 * b) / SR)
    nuta = 392 * 2 ** (-2.0 * b)
    glos = rowny(dol(pila(nuta, t) + pila(1.006 * nuta, t, 0.3), 1600))
    return (0.40 * wdech + (swist * drzy + 0.55 * glos) * b ** 1.7) * np.clip(t / 0.01, 0, 1) * np.clip((dl - t) / 0.004, 0, 1)


def syn_szron_zloty():
    """siatka zamarza w złoto: drobne metaliczne szronienie biegnie po oczkach coraz gęściej i wyżej i zatrzaskuje się jednym „kling” (0,40 s)"""
    dl, ile, n = 1.05, 0.40, 76
    x, r, t = np.zeros(int(dl * SR)), np.random.default_rng(1043), czas(dl)
    for i in range(n):
        u = i / (n - 1)
        f = 1568 * 2 ** (1.6 * u + (0, 2, 4, 7, 9)[r.integers(5)] / 12 - 0.3)
        poloz(x, _krazek(f, 0.16, 0.018 + 0.02 * (1 - u), 0.7), ile * (1 - (1 - u) ** 1.5) + r.uniform(0, 0.004), (0.55 + 0.45 * u) * r.uniform(0.5, 1))
    u = np.clip(t / ile, 0, 1)
    x += 0.70 * rowny(przesuwny(szum(dl, 1045), 2200 * 2 ** (1.9 * u), 1.4)) * u ** 1.1 * (0.6 + 0.4 * np.sin(TAU * 41 * t)) * np.clip((ile + 0.02 - t) / 0.02, 0, 1)
    poloz(x, _krazek(3136, 0.62, 0.17) + 0.7 * _krazek(2349.3, 0.62, 0.20) + 0.6 * dzwonek(1174.7, 0.62, ((1, 1, 0.12), (2, 0.4, 0.06))), ile, 0.55)
    return x


def syn_trzask_zlota():
    """złota skorupa pęka: ostry trzask, pęknięcie biegnie dalej drobnymi strzałami, a cały metal jęczy coraz niżej"""
    dl, r = 0.75, np.random.default_rng(1017)
    t, x = czas(dl), np.zeros(int(dl * SR))
    for i in range(15):
        s, f = 0.0 if i == 0 else 0.02 + 0.30 * (i / 15) ** 1.5 + r.uniform(0, 0.008), r.uniform(900, 2600)
        poloz(x, 1.6 * trzask(0.12, 1.9 * f, 0.0035 + 0.003 * (i == 0), 1018 + i, 0.6) + _krazek(f, 0.12, 0.018 + 0.02 * (i == 0), 0.6), s, 1.0 if i == 0 else 0.55 * (1 - i / 18) * r.uniform(0.6, 1))
    f = 294 * 2 ** (-0.75 * np.clip(t / 0.45, 0, 1))
    jek = sum(g * ton(k * f, t) for k, g in ((1, 1), (2.02, 0.8), (3.1, 0.6), (4.7, 0.4), (6.9, 0.25))) * np.exp(-t / 0.16)
    x += 0.35 * jek * np.clip(t / 0.003, 0, 1) + 0.9 * np.tanh(3 * ton(80 + 110 * np.exp(-t / 0.015), t) * np.exp(-t / 0.05))
    return x * np.clip((dl - t) / 0.2, 0, 1)


def syn_skorupa():
    """ciężki kawał złotej skorupy uderza o ziemię: głuche metalowe „klonk”, nie szkło; większe i mniejsze przez tempo"""
    dl = 0.55
    t, x = czas(dl), np.zeros(int(0.55 * SR))
    for s, g in ((0.0, 1.0), (0.034, 0.35)):
        poloz(x, dzwonek(318, dl - s, ((1, 1.0, 0.10), (1.63, 0.9, 0.085), (2.47, 0.8, 0.07), (3.92, 0.6, 0.05), (5.74, 0.5, 0.035), (8.3, 0.3, 0.02), (12.1, 0.2, 0.012)), a=0.0006), s, g)
    x += 0.9 * ton(88 + 70 * np.exp(-t / 0.012), t) * np.exp(-t / 0.045) + 1.1 * pasmo(szum(dl, 1040), 500, 3600) * np.exp(-t / 0.006)
    return x * np.clip((dl - t) / 0.2, 0, 1)


def syn_sypie():
    """złota rękawica rozsypuje się na łapie: garść drobnych kostek sypie się i dzwoni, coraz rzadziej i coraz niżej"""
    dl = 0.95
    x, r, t = np.zeros(int(dl * SR)), np.random.default_rng(1041), czas(dl)
    for i in range(34):
        s = 0.55 * (i / 33) ** 1.35 + r.uniform(0, 0.008)
        f = 1568 * 2 ** (((0, 2, 4, 7, 9)[r.integers(5)] + 12 * r.integers(0, 2)) / 12 - 1.2 * s)
        poloz(x, _krazek(f, 0.22, r.uniform(0.02, 0.05), 0.8), s, r.uniform(0.35, 1) * (1 - 0.75 * i / 34))
    return x + 0.25 * pasmo(szum(dl, 1042), 3500, 9000) * np.exp(-t / 0.14) * (0.5 + 0.5 * np.abs(np.sin(TAU * 19 * t)))


# ------------------------------------------------------------------ trzynasta runda: Red Thread (nitka to struna, a bracia wołają po kociemu)
def _krzywa(tab, i, t, ms=8):
    """łamana z tabeli (sekunda, wartości…) wygładzona oknem ms milisekund, żeby nic nie trzeszczało na załamaniach"""
    n = int(ms * SR / 1000) | 1
    okno = signal.windows.hann(n + 2)[1:-1]
    return signal.fftconvolve(np.pad(np.interp(t, [k[0] for k in tab], [k[i] for k in tab]), n // 2, "edge"), okno / okno.sum(), "valid")


def _kot(dl, wys, usta, sila, szumy=(), rr=None, chrypa=0.2, dech=0.05, jasno=0.75, szer=1.0, ziarno=1300):
    """Kocie gardło policzone ze wzoru: składowe krtani przepuszczone przez usta, które się ruszają.
    wys: (sekunda, Hz); usta: (sekunda, F1, F2, F3, F4); sila: (sekunda, głośność); szumy: (od, do, środek Hz, głośność), czyli spółgłoski;
    rr: (od, do, ile razy na sekundę) warknięte R; chrypa: ile drży gardło na pół tonu; dech: ile słychać powietrza; jasno: mniej = ostrzejszy krzyk."""
    t = czas(dl)
    r = np.random.default_rng(ziarno)
    drg = dol(r.standard_normal(len(t)), 22)
    f0 = _krzywa(wys, 1, t, 20) * (1 + 0.010 * drg / abs(drg).max())
    faza = TAU * np.cumsum(f0) / SR
    F = [_krzywa(usta, i, t, 14) for i in (1, 2, 3, 4)]
    F.append(1.28 * F[3])
    x = np.zeros(len(t))
    for k in range(1, int(9500 / f0.min()) + 1):
        f = k * f0
        h = k ** -jasno * np.clip((10500 - f) / 1500, 0, 1)
        for Fi, Bi in zip(F, (95, 130, 190, 280, 420)):
            h = h * Fi ** 2 / np.sqrt((Fi ** 2 - f ** 2) ** 2 + (szer * Bi * f) ** 2)
        x += h * np.sin(k * faza + 0.6 * k)
    x *= (1 + chrypa * np.cos(faza / 2) + 0.5 * chrypa * np.cos(faza / 3 + 1)) / (1 + chrypa)
    x /= abs(x).max()
    p = r.standard_normal(len(t))
    x += dech * sum(g * przesuwny(p, Fi, 4.0) for Fi, g in zip(F[:4], (0.6, 1.0, 0.9, 0.6)))
    x *= _krzywa(sila, 1, t, 10)
    if rr:
        a, b, ile = rr
        x *= 1 - 0.75 * (0.5 - 0.5 * np.cos(TAU * ile * (t - a))) ** 0.8 * np.clip((t - a) / 0.004, 0, 1) * np.clip((b - t) / 0.018, 0, 1)
    for a, b, f, g in szumy:
        y = czas(b - a)
        poloz(x, pasmo(szum(b - a, ziarno + int(1000 * a) + 1), f / 1.7, min(20000, f * 1.7)) * np.sin(np.pi * np.clip(y / (b - a), 0, 1)) ** 0.7, a, g)
    return x * np.clip(t / 0.003, 0, 1) * np.clip((dl - t) / 0.02, 0, 1)


def syn_mia_rudy():
    """rudy: krótkie, wesołe „mia!”"""
    return _kot(0.28, ((0, 480), (0.09, 720), (0.18, 690), (0.28, 520)), ((0, 380, 2700, 3700, 4700), (0.09, 900, 2050, 3500, 4700), (0.18, 880, 1700, 3400, 4700), (0.28, 560, 1300, 3300, 4600)),
                ((0, 0.0), (0.02, 0.5), (0.09, 1.0), (0.18, 0.8), (0.28, 0.0)), chrypa=0.08, dech=0.04, jasno=0.8, ziarno=1303)


def syn_mia_czarny():
    """czarny: spokojne, niższe „mra!”"""
    return _kot(0.32, ((0, 270), (0.10, 400), (0.20, 375), (0.32, 290)), ((0, 330, 2150, 3000, 3900), (0.10, 740, 1650, 2850, 3900), (0.20, 720, 1400, 2800, 3900), (0.32, 460, 1050, 2700, 3800)),
                ((0, 0.0), (0.02, 0.5), (0.10, 1.0), (0.20, 0.85), (0.32, 0.0)), rr=(0.0, 0.06, 30), chrypa=0.18, dech=0.05, jasno=0.7, ziarno=1304)


def syn_mia_razem():
    """przybijają piątkę: obaj naraz, w tercji i w zgodzie z akordem C-dur"""
    x = np.zeros(int(0.46 * SR))
    poloz(x, _kot(0.44, ((0, 560), (0.07, 660), (0.30, 659), (0.44, 540)), ((0, 420, 2700, 3700, 4700), (0.08, 940, 2150, 3500, 4700), (0.28, 900, 1900, 3450, 4700), (0.44, 560, 1300, 3300, 4600)),
                  ((0, 0.0), (0.015, 0.7), (0.08, 1.0), (0.28, 0.85), (0.44, 0.0)), chrypa=0.08, dech=0.04, jasno=0.7, ziarno=1305), 0.0, 0.9)
    poloz(x, _kot(0.44, ((0, 330), (0.08, 392), (0.30, 392), (0.44, 320)), ((0, 340, 2200, 3000, 3900), (0.09, 760, 1750, 2850, 3900), (0.28, 740, 1600, 2800, 3900), (0.44, 460, 1050, 2700, 3800)),
                  ((0, 0.0), (0.015, 0.7), (0.09, 1.0), (0.28, 0.85), (0.44, 0.0)), chrypa=0.15, dech=0.05, jasno=0.62, ziarno=1306), 0.012, 1.0)
    return x


def _zawrot(f, skala, ziarno):
    """kręci się w głowie: „mjauu-wu-wu”, głos buja się coraz wolniej i opada"""
    s = np.linspace(0, 0.72, 40)
    return _kot(0.72, [(a, f * (1 - 0.32 * a) * (1 + 0.13 * np.exp(-1.2 * a) * np.sin(TAU * 7.5 * a * (1 - 0.35 * a)))) for a in s],
                [(a, skala * (360 + 420 * np.sin(np.pi * min(1, a / 0.42)) + 90 * np.sin(TAU * 7.5 * a * (1 - 0.35 * a))), skala * (2300 - 1700 * min(1, a / 0.5)), skala * 3200, skala * 4300) for a in s],
                ((0, 0.0), (0.03, 0.6), (0.14, 1.0), (0.40, 0.75), (0.72, 0.0)), chrypa=0.12, dech=0.06, jasno=0.85, ziarno=ziarno)


def syn_zawrot_rudy():
    return _zawrot(560, 1.12, 1307)


def syn_zawrot_czarny():
    return _zawrot(345, 0.90, 1308)


def syn_glowa_kota():
    """głowa wielkiego kota spleciona z nitki: potężne „MRRAAAU”, warkot i drżące struny"""
    dl = 1.0
    t = czas(dl)
    x = _kot(dl, ((0, 96), (0.16, 128), (0.36, 212), (0.60, 190), (1.0, 92)), ((0, 260, 1500, 2300, 3200), (0.16, 330, 1700, 2500, 3300), (0.36, 760, 1500, 2500, 3400), (0.62, 720, 1200, 2450, 3300), (1.0, 380, 760, 2300, 3200)),
             ((0, 0.0), (0.05, 0.45), (0.18, 0.6), (0.36, 1.0), (0.62, 0.9), (1.0, 0.0)), rr=(0.0, 0.26, 24), chrypa=0.55, dech=0.16, jasno=0.42, szer=1.3, ziarno=1309)
    return np.tanh(2.2 * x) + 0.18 * sum(pila(f * (1 + 0.004 * np.sin(TAU * 6 * t + f)), t, f % 1) for f in (110, 164.8, 220, 329.6)) * np.sin(np.pi * t / dl) ** 1.5


def nitka(f, dl, jasno=0.6, szarp=0.03, z=0.9, ziarno=1320):
    """Napięta nitka jako struna: na początku o włos wyżej (szarpnięcie), potem czysty ton; w ataku słychać włóczkę."""
    t = czas(dl)
    faza = TAU * np.cumsum(f * (1 + szarp * np.exp(-t / 0.022))) / SR
    x = np.zeros(len(t))
    for k in range(1, min(28, int(13000 / f)) + 1):
        x += abs(np.sin(np.pi * k * 0.185)) / k ** (1.75 - 1.0 * jasno) * np.sin(k * faza * (1 + 0.00004 * k * k) + 1.7 * k) * np.exp(-t * (1 + 0.20 * k ** 1.25) / z)
    x += 0.55 * pasmo(x, 420, 1100)
    poloz(x, trzask(0.06, 2300, 0.009, ziarno, 0.7), 0.0, 0.35 * abs(x).max())
    return x * np.clip(t / 0.0012, 0, 1) * np.clip((dl - t) / (0.3 * dl), 0, 1)


def syn_nitka():
    """jedna napięta nitka, A; samotna nuta Red Thread, wyższe i niższe przez tempo"""
    return nitka(440.0, 1.5, 0.55, 0.035, 1.1)


def syn_szarpniecie():
    """brat ciągnie za drugi koniec: gruba struna w kwincie, skrzypnięcie włóczki i tąpnięcie łap"""
    dl = 1.1
    t = czas(dl)
    x = 1.2 * nitka(220.0, dl, 0.85, 0.12, 0.7, 1321) + 0.9 * nitka(329.63, dl, 0.8, 0.12, 0.6, 1322)
    x /= abs(x).max()
    x += 0.35 * przesuwny(szum(dl, 1323), 700 * 2 ** (1.8 * np.clip(t / 0.07, 0, 1)), 3.0) * np.exp(-t / 0.05) * np.clip(t / 0.004, 0, 1)
    return x + 0.7 * ton(105 + 80 * np.exp(-t / 0.018), t) * np.exp(-t / 0.07)


def syn_naciag():
    """kotek krąży na szaliku: naciągnięta nitka jęczy coraz wyżej, dwa oktawowe smyczki; koniec to koniec lotu"""
    dl = 0.72
    t = czas(dl)
    u = t / dl
    f = 220 * 2 ** (u ** 1.3)
    x = pila(f, t) + 0.8 * pila(1.004 * f, t, 0.3) + 0.6 * pila(1.5 * f, t, 0.6)
    x = pasmo(x, 420, 1300) + 0.8 * pasmo(x, 1900, 3600) + 0.35 * przesuwny(szum(dl, 1324), 2.2 * f * 2, 3.0)
    return x * (0.70 + 0.30 * np.sin(TAU * (9 + 7 * u) * t)) * (0.15 + 0.85 * u ** 1.4) * np.clip(t / 0.03, 0, 1) * np.clip((dl - t) / 0.012, 0, 1)


CDUR = (261.63, 329.63, 392.0, 523.25, 659.26)


def syn_szarosc():
    """ze świata uciekają barwy: wesoły akord zwalnia jak zatrzymywana taśma, ciemnieje i gaśnie"""
    dl = 0.62
    t = czas(dl)
    u = t / dl
    v = 1 - 0.62 * u ** 1.4
    x = np.zeros(len(t))
    for i, f in enumerate(CDUR):
        for k in range(1, 7):
            x += k ** -1.2 * ton(k * f * v * (1 + 0.004 * np.sin(TAU * 11 * u + i)), t) * np.exp(-3.2 * u * (k - 1) ** 0.8) * (1 if i else 0.7)
    return (x / abs(x).max() + 0.30 * przesuwny(szum(dl, 1325), 3800 * 2 ** (-3.2 * u), 2.0)) * np.clip(t / 0.012, 0, 1) * (1 - u) ** 0.8


ROZPED = 0.36  # tyle sekund barwy wracają, zanim wybrzmi pełny akord


def syn_barwy():
    """barwy wracają: ta sama taśma rusza, dojeżdża w górę i otwiera się w pełny C-dur (szczyt w sekundzie ROZPED)"""
    dl = 2.0
    t = czas(dl)
    u = np.clip(t / ROZPED, 0, 1)
    v = 0.38 + 0.62 * u ** 0.75
    x = np.zeros(len(t))
    for i, f in enumerate(CDUR + (784.0, 1046.5)):
        for k in range(1, 7):
            if k * f < 14000:
                x += k ** -1.1 * ton(k * f * v * (1 + 0.0015 * np.sin(TAU * 5.2 * t + 1.7 * i)), t) * np.exp(-3.0 * (1 - u) * (k - 1) ** 0.8) * np.exp(-np.clip(t - ROZPED, 0, 9) * (0.7 + 0.5 * k))
    x = x / abs(x).max() * (0.18 + 0.82 * u ** 2.2) + 0.22 * przesuwny(szum(dl, 1326), 420 * 2 ** (3.4 * u), 2.0) * u ** 1.5 * (t < ROZPED)
    for i, f in enumerate((1046.5, 1318.5, 1568.0, 2093.0)):  # iskra na szczycie
        poloz(x, nitka(f, 0.9, 0.7, 0.01, 0.6, 1327 + i), ROZPED + 0.022 * i, 0.30)
    return x * np.clip(t / 0.02, 0, 1) * np.clip((dl - t) / 0.7, 0, 1)


def syn_kokarda():
    """kokarda: dwa ucha „fwip, fwip” i mocny węzeł"""
    x = np.zeros(int(0.75 * SR))
    for s, f in ((0.0, 1500), (0.085, 2100)):
        y = czas(0.085)
        poloz(x, przesuwny(szum(0.085, 1331 + int(f)), f * 2 ** (1.3 * y / 0.085), 2.2) * np.sin(np.pi * y / 0.085) ** 1.2, s, 0.55)
    for s, f, g in ((0.170, 783.99, 0.9), (0.192, 1046.5, 1.0)):
        poloz(x, nitka(f, 0.55, 0.8, 0.09, 0.45, 1333), s, g / 1.6)
    poloz(x, trzask(0.08, 1500, 0.012, 1334, 0.8), 0.168, 0.8)
    return x


def syn_luz():
    """nitka puszcza: struna zjeżdża w dół i buja się jak luźna guma"""
    dl = 1.0
    t = czas(dl)
    f = 440 * 2 ** (-1.9 * (1 - np.exp(-t / 0.22))) * (1 + 0.16 * np.exp(-t / 0.45) * np.sin(TAU * 8.5 * t * (1 - 0.25 * t)))
    faza = TAU * np.cumsum(f) / SR
    x = sum(abs(np.sin(np.pi * k * 0.21)) / k ** 0.9 * np.sin(k * faza + k) * np.exp(-t * (1 + 0.10 * k) / 0.42) for k in range(1, 22))
    poloz(x, trzask(0.05, 2600, 0.008, 1336, 0.7), 0.0, 0.8)
    return x * np.clip(t / 0.0015, 0, 1) * np.clip((dl - t) / 0.3, 0, 1)


def syn_wloczka():
    """miękkie „puf” motka o trawę: głuche tąpnięcie i szelest włóczki"""
    dl = 0.30
    t = czas(dl)
    return 0.9 * ton(190 + 120 * np.exp(-t / 0.02), t) * np.exp(-t / 0.055) + 0.55 * pasmo(szum(dl, 1337), 350, 1500) * np.exp(-t / 0.045) + 0.18 * pasmo(szum(dl, 1338), 2500, 7000) * np.exp(-t / 0.09) * np.clip(t / 0.02, 0, 1)


def syn_wielka_lapa():
    """krok olbrzyma z włóczki: miękkie, ciężkie „bum”, pod którym sprężynują nitki; bez kliknięcia, bo łapa jest puchata"""
    dl = 0.42
    t = czas(dl)
    x = np.tanh(3.2 * ton(64 + 95 * np.exp(-t / 0.025), t) * np.exp(-t / 0.10)) + 0.75 * pasmo(szum(dl, 1339), 240, 900) * np.exp(-t / 0.045) * np.clip(t / 0.006, 0, 1)
    x += 0.30 * ton(210 * (1 + 0.10 * np.exp(-t / 0.05) * np.sin(TAU * 16 * t)), t) * np.exp(-t / 0.09)
    return x * np.clip(t / 0.003, 0, 1) * np.clip((dl - t) / 0.08, 0, 1)


# scena starej kartki: papier, igła i nitka, która ożywa
def _fala_papieru(dl, ile, ziarno, f0=1500, f1=6500):
    """szelest papieru, który trzepocze ile razy na sekundę (tablica): ostre klapnięcia, a między nimi szum"""
    faza = np.cumsum(ile) / SR
    r = np.random.default_rng(ziarno)
    kl = np.exp(-((faza % 1) / 0.16)) * (0.55 + 0.45 * r.uniform(size=int(faza[-1]) + 2)[faza.astype(int)])
    return pasmo(szum(dl, ziarno), f0, f1) * (0.12 + kl) + 0.8 * pasmo(szum(dl, ziarno + 1), 380, 1100) * kl ** 2


def syn_kartka_wiatr():
    """wiatr niesie starą kartkę: trzepocze coraz szybciej i coraz bliżej; koniec tuż przed plaśnięciem"""
    dl = 1.28
    t = czas(dl)
    u = t / dl
    return _fala_papieru(dl, 9 + 15 * u ** 1.5, 1340) * (0.10 + 0.90 * u ** 1.6) * np.clip(t / 0.1, 0, 1) * np.clip((dl - t) / 0.015, 0, 1) + 0.25 * przesuwny(szum(dl, 1342), 500 * 2 ** (0.9 * np.sin(TAU * 1.3 * t) + 0.8 * u), 1.6) * np.sin(np.pi * u) ** 0.8


def syn_kartka_plask():
    """kartka prosto w pyszczek: „plap!” i zduszone „mf”"""
    dl = 0.42
    t = czas(dl)
    x = 1.0 * pasmo(szum(dl, 1343), 900, 5200) * np.exp(-t / 0.014) + 1.0 * ton(330 + 200 * np.exp(-t / 0.01), t) * np.exp(-t / 0.035) + 0.35 * pasmo(szum(dl, 1344), 2000, 8000) * np.exp(-t / 0.05)
    poloz(x, _kot(0.24, ((0, 430), (0.08, 560), (0.24, 400)), ((0, 300, 1000, 2300, 3800), (0.24, 280, 900, 2300, 3800)), ((0, 0.0), (0.03, 1.0), (0.12, 0.8), (0.24, 0.0)), chrypa=0.1, dech=0.04, jasno=1.3, ziarno=1345), 0.10, 0.55)
    return x


def syn_kartka_odkleja():
    """odkleja kartkę od futra: piszcząco, z trzaskami, na końcu „pop”"""
    dl = 0.42
    x, r, t = np.zeros(int(dl * SR)), np.random.default_rng(1346), czas(0.27)
    x[:len(t)] += 0.9 * przesuwny(r.standard_normal(len(t)), 700 * 2 ** (2.0 * (t / 0.27) ** 1.2), 5.0) * (0.3 + 0.7 * t / 0.27)
    for i in range(16):
        poloz(x, trzask(0.03, r.uniform(1800, 5200), 0.004, 1350 + i), 0.27 * (i / 16) ** 0.8, r.uniform(0.2, 0.6))
    y = czas(0.12)
    poloz(x, ton(520 * 2 ** (1.1 * np.clip(y / 0.03, 0, 1)), y) * np.exp(-y / 0.022), 0.275, 1.1)
    return x


def syn_kartka_prostuje():
    """rozprostowuje papier: „fłap” i krótki szelest"""
    dl = 0.40
    x, r, t = np.zeros(int(dl * SR)), np.random.default_rng(1370), czas(dl)
    for s, g in ((0.0, 0.7), (0.125, 1.0)):
        y = czas(0.16)
        poloz(x, pasmo(szum(0.16, 1371 + int(100 * s)), 1100, 6500) * np.exp(-y / 0.018) + 0.7 * ton(260 + 160 * np.exp(-y / 0.012), y) * np.exp(-y / 0.03), s, g)
    for i in range(14):
        poloz(x, trzask(0.025, r.uniform(2500, 7000), 0.003, 1380 + i), 0.15 + 0.2 * (i / 14) ** 1.3, r.uniform(0.1, 0.35))
    return x * np.clip((dl - t) / 0.08, 0, 1)


def syn_nitka_zyje():
    """czerwona kreska ożywa: drgnie, zawaha się i zatrzepocze coraz wyżej"""
    x = np.zeros(int(1.0 * SR))
    for i, (s, f, g) in enumerate(((0.0, 880.0, 0.55), (0.22, 880.0, 0.7), (0.30, 1046.5, 0.75), (0.38, 1174.66, 0.85), (0.46, 1318.51, 0.95), (0.54, 1567.98, 1.0))):
        poloz(x, nitka(f, 0.45, 0.6, 0.05, 0.35, 1400 + i), s, g)
    return x


def syn_nitka_smig():
    """nitka zrywa się z papieru i ucieka z obrazu: szarpnięcie i świst w górę (0,36 s)"""
    dl = 0.50
    t = czas(dl)
    u = np.clip(t / 0.36, 0, 1)
    x = 0.75 * przesuwny(szum(dl, 1410), 800 * 2 ** (2.9 * u ** 0.8), 2.4) * np.sin(np.pi * u) ** 0.8
    f = 659.26 * 2 ** (1.5 * u ** 1.2)
    x += 0.35 * ton(f, t) * np.sin(np.pi * u) ** 1.2 + 0.18 * ton(2 * f, t) * np.sin(np.pi * u) ** 2
    poloz(x, nitka(659.26, 0.4, 0.8, 0.08, 0.3, 1411), 0.0, 0.6)
    return x


PRZYSIADA = 0.58  # w tej sekundzie nagrania „syn_kartka_dol” dolna połowa dotyka górnej


def syn_kartka_dol():
    """nitka chwyta i przyciąga oderwaną połowę kartki: szarpnięcie, szelest coraz bliżej i miękkie klapnięcie papieru o papier (w sekundzie PRZYSIADA)"""
    dl = 0.90
    t = czas(dl)
    u = np.clip(t / PRZYSIADA, 0, 1)
    x = _fala_papieru(dl, 13 + 13 * u, 1412) * (0.10 + 0.55 * u ** 1.8) * (t < PRZYSIADA - 0.01)
    poloz(x, nitka(440.0, 0.45, 0.8, 0.12, 0.35, 1415), 0.0, 0.8)
    y = czas(0.3)
    poloz(x, pasmo(szum(0.3, 1414), 900, 5000) * np.exp(-y / 0.012) + 0.8 * ton(300 + 180 * np.exp(-y / 0.012), y) * np.exp(-y / 0.03), PRZYSIADA, 0.8)
    return x


def syn_scieg():
    """jeden ścieg: igła „tik”, nitka przeciągnięta przez papier i struna C; wyższe przez tempo"""
    x = np.zeros(int(0.60 * SR))
    poloz(x, dzwonek(4186, 0.10, ((1, 1, 0.012), (1.51, 0.6, 0.008))) + 0.5 * trzask(0.10, 5200, 0.003, 1420), 0.0, 0.45)
    y = czas(0.055)
    poloz(x, przesuwny(szum(0.055, 1421), 2400 * 2 ** (1.0 * y / 0.055), 3.0) * np.sin(np.pi * y / 0.055), 0.006, 0.30)
    poloz(x, nitka(523.25, 0.54, 0.75, 0.05, 0.55, 1422), 0.030, 1.0)
    return x


def syn_pisze():
    """nitka wyszywa „RED THREAD”: igła stuka jak maszyna do szycia, a struny biegną w górę, po jednej na literę (0,53 s)"""
    x = np.zeros(int(1.0 * SR))
    for i in range(18):
        poloz(x, dzwonek(3600 + 40 * i, 0.05, ((1, 1, 0.006), (1.6, 0.5, 0.004))) + 0.6 * trzask(0.05, 4800, 0.0025, 1430 + i), 0.53 * i / 18, 0.22)
    for i, n in enumerate((0, 2, 4, 7, 9, 12, 14, 16, 19)):
        poloz(x, nitka(523.25 * 2 ** (n / 12), 0.42, 0.7, 0.03, 0.32, 1450 + i), 0.53 * i / 9, 0.55 + 0.045 * i)
    return x


# ------------------------------------------------------------------ czternasta runda (piąte nagranie): strzał MAGMA HAMMER. Jeden dźwięk w dwóch rozmiarach: „kling” małego młotka zwolniony cztery razy to uderzenie olbrzyma
KOWADLO = ((1.0, 1.0, 1.0), (1.004, 0.5, 0.9), (1.47, 0.75, 0.85), (2.09, 0.90, 0.75), (2.56, 0.45, 0.55), (3.39, 0.60, 0.42), (4.08, 0.40, 0.32), (5.31, 0.35, 0.22), (6.72, 0.22, 0.15))  # nieharmoniczne, jak w kawale żelaza, a nie w dzwonie


def _kling(f, dl, z, twardo=1.0):
    return dzwonek(f, dl, [(k, g, z * m) for k, g, m in KOWADLO], a=0.0003) + twardo * (1.3 * trzask(dl, 6500, 0.0016, 1500, 0.55) + 0.8 * trzask(dl, 2600, 0.003, 1501, 0.5))


def syn_kling():
    """mały młotek o kowadło: krótkie, suche, jasne „kling” (C7). Zwolnione cztery razy (tempo 0.25) to cios olbrzyma: dlatego pod spodem jest krótkie „tok” żelaza, które robi się wtedy łupnięciem"""
    dl = 0.42
    t = czas(dl)
    x = _kling(2093, dl, 0.062)
    x += 1.5 * ton(560 + 420 * np.exp(-t / 0.004), t) * np.exp(-t / 0.014)
    return x * zanik(dl, 0.12)


def syn_iskry_kuzni():
    """garść iskier spod młotka: strzelają w bok i syczą coraz rzadziej (0,3 s)"""
    dl = 0.46
    x, r, t = np.zeros(int(dl * SR)), np.random.default_rng(1510), czas(dl)
    for i in range(44):
        s = 0.006 + r.exponential(0.085)
        if s < dl - 0.05:
            poloz(x, trzask(0.03, r.uniform(4500, 11000), r.uniform(0.0008, 0.003), 1511 + i, 0.35), s, r.uniform(0.25, 1.0) * np.exp(-s / 0.16))
    return x + 0.10 * pasmo(szum(dl, 1560), 5500, 13000) * np.exp(-t / 0.07)


def syn_zgrzyt_skaly():
    """kowadło wysuwa się spod murawy: kamień trze o kamień skokami i staje z ciężkim „tup” w sekundzie 0,115"""
    dl, s = 0.50, 0.115
    x, t = np.zeros(int(dl * SR)), czas(s)
    u = t / s
    skoki = 0.25 + 0.75 * (np.sin(TAU * 46 * t * (1 - 0.3 * u)) > 0.1)
    poloz(x, rowny(pasmo(szum(s, 1565), 420, 2600)) * dol(skoki, 400) * (0.45 + 0.55 * u) * np.clip(t / 0.008, 0, 1), 0.0, 0.55)
    y = czas(dl - s)
    poloz(x, 1.5 * ton(105 + 120 * np.exp(-y / 0.012), y) * np.exp(-y / 0.06) + 0.9 * ton(330, y) * np.exp(-y / 0.03) + 0.9 * pasmo(szum(dl - s, 1566), 300, 2200) * np.exp(-y / 0.014) + 0.30 * _kling(1046, dl - s, 0.05, 0.4), s)
    for i, (a, g) in enumerate(((0.07, 0.35), (0.12, 0.25), (0.19, 0.18), (0.24, 0.10))):
        poloz(x, trzask(0.05, 1500 + 420 * i, 0.006, 1567 + i, 0.4), s + a, g)
    return x * zanik(dl, 0.12)


def syn_bulgot():
    """lawa w pęknięciach: gęste, leniwe „blup… blub-blup”; pętli nie ma, 4 sekundy wystarczą na całą scenę"""
    dl = 4.0
    r, x, t = np.random.default_rng(1575), np.zeros(int((dl + 0.5) * SR)), czas(dl)
    s = 0.02
    while s < dl - 0.1:
        f, d = r.uniform(150, 420), r.uniform(0.030, 0.060)
        y = czas(5 * d)
        ban = np.sin(TAU * np.cumsum(f * (1 + 1.5 * (1 - np.exp(-y / d)))) / SR) * np.exp(-y / d) * np.clip(y / 0.004, 0, 1)
        poloz(x, ban + 0.5 * np.tanh(3 * ban) + 0.35 * trzask(5 * d, 1300, 0.004, 1576 + int(1000 * s), 0.5), s, r.uniform(0.35, 1.0))
        s += r.exponential(0.085) + 0.018
    return x[: len(t)] + 0.16 * rowny(pasmo(szum(dl, 1577), 130, 520)) * (0.7 + 0.3 * np.sin(TAU * 1.7 * t))


def syn_fuum():
    """lawa bucha: miękkie zassanie i szerokie, ciepłe „fuuum”, które gaśnie w bulgot; najgłośniej w 0,07 s"""
    dl = 1.10
    t = czas(dl)
    g = np.clip(t / 0.07, 0, 1) ** 1.3 * np.exp(-np.clip(t - 0.07, 0, 9) / 0.24)
    f = 210 * 2 ** (1.9 * np.clip(t / 0.09, 0, 1) - 1.5 * np.clip((t - 0.09) / 0.8, 0, 1))
    x = 2.0 * przesuwny(szum(dl, 1580), f, 1.1) + 0.9 * przesuwny(szum(dl, 1581), 3.0 * f, 1.3) + 0.25 * pasmo(szum(dl, 1582), 3000, 8000) * g
    drzy = 1 + 0.35 * np.clip(dol(np.random.default_rng(1583).standard_normal(len(t)), 28) * 45, -1, 1) * np.clip(t / 0.1, 0, 1)  # płomień trzepocze
    x = x * drzy + 0.9 * np.tanh(3 * ton(78 + 60 * np.exp(-t / 0.05), t) * np.exp(-t / 0.20)) + 0.4 * ton(236, t) * np.exp(-t / 0.10)
    return x * g * zanik(dl, 0.3)


def syn_spod_ziemi():
    """coś wielkiego pcha się spod ziemi: dudnienie, które rośnie, a w nim pękające kamienie; urywa się na szczycie (0,54 s)"""
    dl = 0.54
    t = czas(dl)
    u = t / dl
    trzes = 0.55 + 0.45 * np.abs(np.sin(TAU * (9 + 7 * u) * t))
    x = (1.2 * np.tanh(2.5 * ton(58 + 30 * u, t)) + 0.8 * np.tanh(2 * ton(2.02 * (58 + 30 * u), t)) + 0.55 * ton(5.1 * (58 + 30 * u), t) + 1.5 * rowny(pasmo(szum(dl, 1590), 180, 1100))) * trzes
    x *= 0.12 + 0.88 * u ** 1.8
    r = np.random.default_rng(1591)
    for i in range(16):
        poloz(x, trzask(0.05, r.uniform(700, 2400), r.uniform(0.004, 0.010), 1592 + i, 0.45), dl * (i / 16) ** 0.6 * 0.96, r.uniform(0.4, 1.2) * (0.3 + 0.7 * i / 16))
    return x * np.clip(t / 0.02, 0, 1)


def syn_whum():
    """olbrzymi młot śmiga w powietrzu: ciężkie, niskie „whuum”, szczyt w 0,20 s"""
    dl = 0.60
    t = czas(dl)
    g = np.exp(-((t - 0.20) / 0.085) ** 2) * (t < 0.20) + np.exp(-np.clip(t - 0.20, 0, 9) / 0.10) * (t >= 0.20)
    f = 170 * 2 ** (1.7 * np.exp(-((t - 0.20) / 0.12) ** 2))
    x = 2.2 * przesuwny(szum(dl, 1610), f, 1.6) + 1.0 * przesuwny(szum(dl, 1611), 2.9 * f, 1.8) + 0.8 * ton(0.62 * f, t) + 0.35 * ton(1.24 * f, t)
    return x * g * np.clip(t / 0.02, 0, 1) * zanik(dl, 0.15)


def syn_drewno():
    """trzonek gruby jak pień skrzypi, gdy młot się odchyla: coraz wolniejsze „krrr-ik” (0,30 s)"""
    dl = 0.36
    x, s, i = np.zeros(int((dl + 0.1) * SR)), 0.0, 0
    while s < 0.30:
        u = s / 0.30
        poloz(x, dzwonek(330 * 2 ** (0.55 * u), 0.05, ((1, 1, 0.010), (2.3, 0.8, 0.007), (4.1, 0.55, 0.004), (6.6, 0.3, 0.002)), a=0.0005), s, 0.35 + 0.65 * np.sin(np.pi * u) ** 0.7)
        s += 1 / (95 * (1 - 0.62 * u))
        i += 1
    return x[: int(dl * SR)]


def syn_klop():
    """zimny młot uderza bez siły: głuche, puste „klop”, jak w garnek z gliny, i obłoczek pyłu; ton zjeżdża w dół, więc jest śmieszne"""
    dl = 0.40
    t = czas(dl)
    f = 296 * 2 ** (-0.42 * np.clip(t / 0.09, 0, 1)) * (1 + 0.30 * np.exp(-t / 0.006))
    x = 1.2 * ton(f, t) * np.exp(-t / 0.045) + 0.75 * ton(2.42 * f, t) * np.exp(-t / 0.022) + 0.35 * ton(4.1 * f, t) * np.exp(-t / 0.010) + 0.8 * trzask(dl, 1100, 0.006, 1620, 0.6)
    pyl = 0.10 * pasmo(szum(dl, 1621), 1200, 4200) * np.clip((t - 0.03) / 0.05, 0, 1) * np.exp(-np.clip(t - 0.06, 0, 9) / 0.09)
    return (x + pyl) * zanik(dl, 0.1)


def syn_syk_pary():
    """rozgrzane żelazo gaśnie: szerokie „psssz”, które opada, z drobnymi trzaskami (0,8 s)"""
    dl = 0.95
    t = czas(dl)
    x = przesuwny(szum(dl, 1630), 6200 * 2 ** (-1.0 * t / dl), 1.0) + 0.5 * pasmo(szum(dl, 1631), 1500, 3800) * np.exp(-t / 0.12)
    x = x * np.clip(t / 0.012, 0, 1) * np.exp(-t / 0.24) * (0.8 + 0.2 * np.sin(TAU * 31 * t))
    r = np.random.default_rng(1632)
    for i in range(18):
        poloz(x, trzask(0.02, r.uniform(2500, 8000), 0.0016, 1633 + i, 0.3), r.exponential(0.22) % (dl - 0.03), r.uniform(0.2, 0.7))
    return x * zanik(dl, 0.25)


def syn_bazalt():
    """słup bazaltu wyskakuje z ziemi: „tok” dwóch kamieni i krótkie szurnięcie; niższe i wyższe przez tempo"""
    dl = 0.24
    t = czas(dl)
    x = dzwonek(372, dl, ((1, 1.0, 0.030), (1.83, 0.8, 0.020), (3.1, 0.55, 0.012), (5.2, 0.35, 0.006)), a=0.0005) + 0.9 * trzask(dl, 1700, 0.005, 1660, 0.6) + 0.8 * ton(120 + 90 * np.exp(-t / 0.01), t) * np.exp(-t / 0.035)
    return x + 0.25 * pasmo(szum(dl, 1661), 500, 2400) * np.exp(-t / 0.05) * np.clip(t / 0.01, 0, 1)


def syn_kamyki():
    """deszcz kamyków po wybuchu lawy: stukają o murawę i o bramkę, coraz rzadziej (1,5 s)"""
    dl = 1.70
    r, x = np.random.default_rng(1670), np.zeros(int(dl * SR))
    for i in range(46):
        s = 0.05 + 1.30 * (i / 45) ** 1.25 + r.uniform(-0.02, 0.02)
        f = 520 * (1750 / 520) ** r.random()
        y = dzwonek(f, 0.08, ((1, 1, 0.012), (1.9, 0.6, 0.008), (3.3, 0.35, 0.004)), a=0.0005) + 0.6 * trzask(0.08, 2200, 0.003, 1671 + i, 0.6)
        poloz(x, y, max(0, s), r.uniform(0.3, 1.0) * (1 - 0.70 * i / 45))
    return x


def _drga(dl, f, ile, glebia, z):
    """żelazo dzwoni i drży: te same składowe co „kling”, ale ich głośność i wysokość falują; ile: (na początku, na końcu) razy na sekundę"""
    t = czas(dl)
    fala = TAU * np.cumsum(np.interp(t, (0, 0.75 * dl), ile)) / SR
    x = np.zeros(len(t))
    for i, (k, g, m) in enumerate(KOWADLO[:7]):
        f_ = f * k * (1 + glebia * np.sin(fala - 0.5) * np.exp(-t / (0.8 * dl)))
        x += g * ton(f_, t) * np.exp(-t / (z * (0.5 + 0.5 * m))) * (0.45 + 0.55 * np.cos(fala - 0.35 * i)) ** 1.0
    return x * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.3)


def syn_boioing():
    """olbrzymi młot odbija się od obrony i cały drży: „boiooioioioing”, najpierw szeroko i wolno, potem coraz szybciej i ciszej"""
    dl = 1.25
    t = czas(dl)
    x = _drga(dl, 392, (7.5, 21), 0.085, 0.50) + 0.45 * _drga(dl, 196, (7.5, 21), 0.085, 0.42)
    return x + 0.8 * trzask(dl, 2400, 0.004, 1690, 0.6) + 0.8 * ton(98 + 90 * np.exp(-t / 0.02), t) * np.exp(-t / 0.07)


def syn_oioi():
    """to samo drganie przechodzi na kotka: malutkie „oioioioi”, które urywa się razem z nim (0,63 s)"""
    dl = 0.63
    t = czas(dl)
    return _drga(dl, 1174, (15, 19), 0.075, 1.2) * np.clip(t / 0.01, 0, 1) * np.clip((dl - t) / 0.015, 0, 1)


def syn_zeby():
    """zęby dzwonią o siebie: suche, szybkie „tk-tk-tk” jak drewniane klocki, 21 razy na sekundę (0,63 s)"""
    dl = 0.63
    x, r = np.zeros(int((dl + 0.06) * SR)), np.random.default_rng(1700)
    for i in range(13):
        f = (1480, 1290)[i % 2] * r.uniform(0.97, 1.03)
        poloz(x, dzwonek(f, 0.05, ((1, 1, 0.0065), (2.76, 0.6, 0.003), (4.9, 0.3, 0.0015)), a=0.0003) + 0.4 * trzask(0.05, 4200, 0.0015, 1701 + i, 0.5), i / 21, r.uniform(0.8, 1.0))
    return x[: int(dl * SR)]


def syn_tonk():
    """główka młotka spada na łapę: krótkie, okrągłe „tonk!”, żelazo stłumione futrem"""
    dl = 0.34
    t = czas(dl)
    return _kling(698, dl, 0.045, 0.5) * np.exp(-t / 0.05) + 1.3 * ton(233 + 150 * np.exp(-t / 0.008), t) * np.exp(-t / 0.045)


def syn_dmucha():
    """zdmuchuje dymek z młotka: krótkie, zadowolone „fff”"""
    dl = 0.30
    t = czas(dl)
    u = t / dl
    return (przesuwny(szum(dl, 1720), 1500 * 2 ** (0.9 * u), 1.4) + 0.5 * pasmo(szum(dl, 1721), 3500, 9000)) * np.clip(t / 0.03, 0, 1) * np.clip(1.15 - u, 0, 1) ** 1.6


def syn_spada_mlot():
    """daleko nad boiskiem spada młot: cieniutki gwizd coraz wyżej i coraz bliżej (0,40 s); poza nim jest cisza"""
    dl = 0.40
    t = czas(dl)
    u = t / dl
    f = 620 * 2 ** (1.35 * u ** 1.5)
    return (ton(f * (1 + 0.006 * np.sin(TAU * 13 * t)), t) + 0.5 * rowny(przesuwny(szum(dl, 1730), f, 5.0))) * (0.06 + 0.94 * u ** 2.2) * np.clip(t / 0.03, 0, 1) * np.clip((dl - t) / 0.012, 0, 1)


# ------------------------------------------------------------------ piętnasta runda: UFO INVASION. Zabawkowy syntezator w blaszanym pudełku i statek, który jest zwierzakiem
def _pudelko(f, t, wyp=0.30):
    """zabawkowy syntezator: prostokąt zamknięty w małym pudełku, z miękkim środkiem; słychać go z telefonu"""
    z = pasmo(kwadrat(f, t, wyp), 380, 5200)
    return 0.8 * z + 0.9 * ton(f, t) + 0.25 * ton(2 * f, t)


def syn_pim():
    """znak rozpoznawczy UFO: jedna nuta „pim” (E5), która podskakuje na swoje miejsce; „pam” i „pum” robi tempo, każda o kwartę wyżej"""
    dl = 0.24
    t = czas(dl)
    f = 659.3 * (1 - 0.42 * np.exp(-t / 0.011)) * (1 + 0.014 * np.sin(TAU * 11 * t) * np.clip(t / 0.06, 0, 1))
    return (_pudelko(f, t) * np.exp(-t / 0.085) + 0.5 * trzask(dl, 2400, 0.003, 1800, 0.6)) * np.clip(t / 0.002, 0, 1) * zanik(dl, 0.08)


def syn_uiui():
    """zielony promień: „wziuuum” i falujące „uiuiui” (1,6 s); fala idzie raz głębiej, raz płycej, jak zabawka na baterie"""
    dl = 1.60
    t = czas(dl)
    fala = np.sin(TAU * 7.4 * t)
    f = 430 * 2 ** (0.38 * fala - 1.6 * np.exp(-t / 0.05)) * (1 + 0.10 * t)
    x = 0.7 * _pudelko(f, t, 0.4) + 0.5 * pasmo(pila(f / 2, t), 250, 1500) + 0.25 * przesuwny(szum(dl, 1801), 4 * f, 4.0)
    return x * (0.75 + 0.25 * fala) * np.clip(t / 0.03, 0, 1) * zanik(dl, 0.15)


def syn_leci_gwiazda():
    """gwiazda spada prosto na nas: gwizd w dół, coraz głośniejszy (0,26 s), na końcu pisk opon spodka: „ijIIIK” (do 0,40 s)"""
    dl, s = 0.42, 0.24
    x, t = np.zeros(int(dl * SR)), czas(s)
    u = t / s
    f = 2500 * 2 ** (-1.35 * u)
    poloz(x, (ton(f, t) + 0.5 * przesuwny(szum(s, 1802), f, 5.0)) * (0.10 + 0.90 * u ** 1.6) * np.clip(t / 0.01, 0, 1) * zanik(s, 0.02), 0.0, 0.6)
    y = czas(dl - s)
    g = 1180 * (1 - 0.13 * y / (dl - s)) * (1 + 0.05 * dol(szum(dl - s, 1803), 90) * 6)
    z = pasmo(pila(g, y) + 0.7 * pila(1.49 * g, y, 0.3), 900, 6500)
    poloz(x, z / abs(z).max() * (0.7 + 0.3 * np.sin(TAU * 58 * y)) * np.exp(-y / 0.075) * np.clip(y / 0.004, 0, 1), s, 1.0)
    return x * zanik(dl, 0.05)


def syn_lol():
    """spodek kołysze się po hamowaniu: dwa blaszane „łoł, łoł” (0,34 s)"""
    dl = 0.36
    t = czas(dl)
    f = 300 * 2 ** (0.55 * np.sin(TAU * 6.2 * t) * np.exp(-t / 0.25))
    return pasmo(0.6 * pila(f, t) + ton(f, t) + 0.5 * ton(2.76 * f, t), 200, 3000) * np.exp(-t / 0.16) * np.clip(t / 0.01, 0, 1) * zanik(dl, 0.08)


def syn_talerz():
    """olbrzymi talerz przesuwa się nad głową: buczenie, które rośnie i kołysze się o pół tonu; składowe do 900 Hz, żeby telefon też je miał (1,2 s)"""
    dl = 1.20
    t = czas(dl)
    f = 58 * 2 ** (0.10 * np.sin(TAU * 1.3 * t))
    x = pila(f, t) + pila(1.006 * f, t, 0.3) + 0.8 * pila(1.5 * f, t, 0.6)
    x = np.tanh(1.6 * dol(x, 260)) + 0.9 * przesuwny(x, 420 + 330 * np.sin(TAU * 2.6 * t), 2.5)
    return x * np.clip(t / 0.35, 0, 1) ** 1.2 * zanik(dl, 0.4)


def syn_tunk():
    """rząd lampek się zapala: „tunk”, przekaźnik i krótki ton pod nim; każdy następny wyżej przez tempo"""
    dl = 0.16
    t = czas(dl)
    x = ton(196 + 60 * np.exp(-t / 0.01), t) * np.exp(-t / 0.045) + 0.35 * pasmo(kwadrat(392, t, 0.3), 400, 3000) * np.exp(-t / 0.05)
    return (x + 1.1 * trzask(dl, 1500, 0.004, 1805) + 0.6 * trzask(dl, 3800, 0.0015, 1806)) * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.05)


def syn_matka_mrau():
    """statek-matka zadowolony z siebie: „mrrRAAu” gardłem wielkim jak dom, z cichym blaszanym echem w środku (0,62 s)"""
    dl = 0.62
    x = _kot(dl, ((0, 118), (0.16, 150), (0.30, 215), (0.44, 200), (dl, 120)), ((0, 260, 900, 1900, 2700), (0.16, 300, 1200, 1950, 2700), (0.32, 640, 1300, 2050, 2800), (0.46, 560, 950, 1950, 2700), (dl, 300, 700, 1800, 2600)),
             ((0, 0.0), (0.03, 0.55), (0.18, 0.7), (0.32, 1.0), (0.46, 0.75), (dl, 0.0)), rr=(0.0, 0.20, 26), chrypa=0.22, dech=0.05, jasno=0.55, ziarno=1810)
    t = czas(dl)
    return x + 0.35 * pasmo(x * np.sin(TAU * 63 * t), 300, 3200)


def syn_promien():
    """promień trafia w obronę: „bziuUUM” w dół, sprężyste i okrągłe, bez lasera (0,6 s)"""
    dl = 0.60
    t = czas(dl)
    f = 95 + 620 * np.exp(-t / 0.055)
    x = 0.8 * _pudelko(f, t, 0.45) + 1.2 * np.tanh(2 * ton(f / 2 + 20, t)) + 0.7 * pasmo(szum(dl, 1811), 500, 2600) * np.exp(-t / 0.02)
    return x * (1 + 0.35 * np.sin(TAU * 17 * t) * np.clip(t / 0.08, 0, 1)) * np.exp(-t / 0.17) * np.clip(t / 0.001, 0, 1) * zanik(dl, 0.2)


def syn_guma_ciagnie():
    """promień ciągnie jak gruba lina z gumy: skrzyp, który napina się w górę i puszcza na końcu (0,22 s)"""
    dl = 0.22
    t = czas(dl)
    u = t / dl
    f = 210 * 2 ** (1.0 * u ** 1.5)
    z = pasmo(pila(f, t) + 0.6 * pila(1.01 * f, t, 0.4), 350, 2600) * np.clip(dol(szum(dl, 1812), 50) * 12 + 0.65, 0.1, 1)
    return (z + 0.6 * ton(f, t)) * (0.2 + 0.8 * u ** 1.3) * np.clip(t / 0.01, 0, 1) * np.clip((dl - t) / 0.006, 0, 1)


def syn_prad_siada():
    """odkurzacz wyjęty z gniazdka: silnik i światła zjeżdżają w dół, terkocą i stają (0,46 s)"""
    dl = 0.46
    t = czas(dl)
    u = t / dl
    f = 330 * 2 ** (-3.6 * u ** 0.85)
    x = _pudelko(f, t, 0.45) + 0.9 * pasmo(pila(1.5 * f, t), 120, 2400) + 0.7 * przesuwny(szum(dl, 1813), 9 * f + 60, 1.6)
    return x * (1 - 0.55 * u ** 1.5) * np.clip(t / 0.004, 0, 1) * zanik(dl, 0.07)


def syn_prad_wraca():
    """i z powrotem do gniazdka: „wuuuUUU” w górę, na końcu jasno (0,36 s)"""
    dl = 0.36
    t = czas(dl)
    u = t / dl
    f = 62 * 2 ** (3.3 * u ** 0.8)
    x = _pudelko(f, t, 0.45) + 0.9 * pasmo(pila(1.5 * f, t), 150, 3500) + 0.5 * przesuwny(szum(dl, 1814), 8 * f, 1.6)
    return x * (0.25 + 0.75 * u) * np.clip(t / 0.01, 0, 1) * zanik(dl, 0.05)


def syn_tip():
    """jeden kroczek małego kosmity po blasze: „tip”"""
    dl = 0.07
    t = czas(dl)
    return (dzwonek(1320, dl, ((1, 1, 0.010), (2.4, 0.5, 0.006), (3.9, 0.3, 0.004)), a=0.0005) + 0.5 * ton(520, t) * np.exp(-t / 0.008) + 0.4 * trzask(dl, 3000, 0.002, 1815)) * zanik(dl, 0.02)


GARNEK = ((1, 1.0, 1.0), (1.51, 0.75, 0.8), (2.08, 0.55, 0.7), (2.74, 0.60, 0.55), (3.62, 0.40, 0.42), (4.70, 0.30, 0.30), (6.1, 0.18, 0.2))


def syn_puk():
    """grzeczne puknięcie kluczem w wielki pusty garnek: malutkie „puk”"""
    dl = 0.18
    return (dzwonek(436, dl, [(k, g / k, 0.030 * m) for k, g, m in GARNEK], a=0.0008) + 0.5 * trzask(dl, 1500, 0.003, 1816)) * zanik(dl, 0.06)


def syn_bonk_garnek():
    """BONK!!: ten sam garnek z całej siły. Ton na chwilę się wygina („bo-ONNng”), a cały statek podskakuje na gumie (1,1 s)"""
    dl = 1.10
    t = czas(dl)
    gnie = 1 + 0.16 * np.exp(-t / 0.05) + 0.045 * np.sin(TAU * 9.5 * t) * np.exp(-t / 0.35)
    x = sum(g * ton(218 * k * gnie, t) * np.exp(-t / (0.40 * m)) for k, g, m in GARNEK)
    x += 0.5 * sum(g * ton(436 * k * gnie, t) * np.exp(-t / (0.16 * m)) for k, g, m in GARNEK[:5])
    x = np.tanh(1.1 * x) + 1.3 * ton(120 + 260 * np.exp(-t / 0.010), t) * np.exp(-t / 0.055)
    x += 1.2 * trzask(dl, 2300, 0.004, 1817, 0.7) + 0.9 * trzask(dl, 900, 0.012, 1818, 0.6)
    return x * np.clip(t / 0.0005, 0, 1) * zanik(dl, 0.35)


def syn_policzki():
    """nadyma policzki: naciągnięta guma skrzypi coraz wyżej i coraz rzadziej puszcza, w środku zatkane „mmmm” (0,50 s)"""
    dl = 0.50
    t = czas(dl)
    u = t / dl
    f = 250 * 2 ** (1.25 * u ** 1.4) * (1 + 0.03 * np.sin(TAU * (8 + 14 * u) * t))
    mm = dol(pila(f / 2, t), 700, 3) + 0.5 * ton(f, t)
    z = pasmo(pila(2 * f, t) + 0.6 * pila(2.02 * f, t, 0.4), 700, 3600) * np.clip(dol(szum(dl, 1820), 34) * 13 + 0.45, 0.04, 1)
    return (0.8 * mm + 0.8 * z / abs(z).max()) * (0.25 + 0.75 * u) * np.clip(t / 0.03, 0, 1) * np.clip((dl - t) / 0.008, 0, 1)


def syn_plop():
    """jedno suche „plop!”: kluska wpada do ust, usta się zamykają"""
    dl = 0.14
    t = czas(dl)
    f = 340 * 2 ** (2.1 * np.clip(t / 0.034, 0, 1) ** 1.6)
    x = ton(f, t) * np.exp(-np.clip(t - 0.030, 0, 9) / 0.013) + 0.3 * ton(2 * f, t) * np.exp(-np.clip(t - 0.030, 0, 9) / 0.008)
    return (np.tanh(1.4 * x) + 0.7 * trzask(dl, 1300, 0.004, 1821, 0.6)) * np.clip(t / 0.0015, 0, 1) * zanik(dl, 0.04)


def syn_ptui():
    """PTUI!: „p”, „t” i wielkie „uuUII” wypluwane przez dzióbek, za nim strumień powietrza (0,42 s; „p” w sekundzie 0)"""
    dl = 0.42
    x, t = np.zeros(int(dl * SR)), czas(0.26)
    poloz(x, 1.2 * trzask(0.10, 700, 0.010, 1822, 0.7) + ton(150 + 200 * np.exp(-czas(0.10) / 0.01), czas(0.10)) * np.exp(-czas(0.10) / 0.03), 0.0, 1.0)
    poloz(x, trzask(0.06, 4600, 0.008, 1823, 0.6), 0.030, 1.0)
    u = t / 0.26
    y = _kot(0.26, ((0, 210), (0.05, 330), (0.13, 520), (0.26, 380)), ((0, 330, 800, 2100, 3000), (0.05, 340, 1000, 2200, 3100), (0.12, 330, 2100, 2900, 3700), (0.26, 320, 2200, 2900, 3700)),
             ((0, 0.0), (0.012, 1.0), (0.12, 0.9), (0.20, 0.5), (0.26, 0.0)), chrypa=0.15, dech=0.12, jasno=0.55, ziarno=1824)
    poloz(x, y / abs(y).max(), 0.042, 1.3)
    s = czas(dl)
    f = 900 + 3400 * np.exp(-s / 0.07)
    return x + 0.8 * przesuwny(szum(dl, 1825), f, 1.2) * np.clip(s / 0.004, 0, 1) * np.exp(-s / 0.09) * zanik(dl, 0.1)


def syn_ptu():
    """mała pestka po dużej: „ptu”"""
    dl = 0.10
    t = czas(dl)
    f = 420 * 2 ** (1.0 * np.clip(t / 0.03, 0, 1))
    return (1.1 * trzask(dl, 1500, 0.004, 1826, 0.8) + (ton(f, t) + 0.5 * ton(2 * f, t)) * np.exp(-t / 0.022) + 0.5 * przesuwny(szum(dl, 1827), 3 * f, 1.5) * np.exp(-t / 0.018)) * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.03)


def syn_kaczka():
    """gumowa kaczka: „kwi-kwa!” z piszczałki (0,22 s)"""
    dl = 0.22
    t = czas(dl)
    f = np.interp(t, (0, 0.03, 0.09, 0.115, 0.15, dl), (820, 1330, 1250, 760, 1010, 700)) * (1 + 0.03 * np.sin(TAU * 41 * t))
    z = pasmo(kwadrat(f, t, 0.22), 900, 6000) + 0.5 * pasmo(pila(f, t), 700, 2200) + 0.3 * przesuwny(szum(dl, 1828), 2 * f, 2.0)
    g = np.interp(t, (0, 0.012, 0.09, 0.108, 0.125, 0.18, dl), (0, 1, 0.9, 0.15, 0.95, 0.7, 0))
    return z * g


def syn_plaska():
    """ryba plaska o trawę: mokre „plask”"""
    dl = 0.16
    t = czas(dl)
    x = 1.3 * pasmo(szum(dl, 1829), 500, 3400) * np.exp(-t / 0.014) + 0.8 * ton(180 + 160 * np.exp(-t / 0.012), t) * np.exp(-t / 0.030) + 0.5 * pasmo(szum(dl, 1830), 2500, 8000) * np.exp(-np.clip(t - 0.02, 0, 9) / 0.02) * (t > 0.018)
    return (x + 0.35 * babelki(dl, 90, 1831, 700, 2400)) * np.clip(t / 0.001, 0, 1) * zanik(dl, 0.05)


def syn_glug():
    """karton mleka: „glug-glug” (0,24 s)"""
    x = np.zeros(int(0.26 * SR))
    for s, f, g in ((0.0, 260, 1.0), (0.105, 330, 0.8)):
        t = czas(0.12)
        y = f * (1 + 0.9 * (1 - np.exp(-t / 0.03)))
        poloz(x, np.tanh(1.6 * (ton(y, t) + 0.35 * ton(2 * y, t))) * np.exp(-t / 0.035) * np.clip(t / 0.004, 0, 1) + 0.25 * trzask(0.12, 1100, 0.005, 1832), s, g)
    return x


def syn_zboze():
    """zboże kładzie się dookoła: suche „szszsz”, które obiega bramkę jednym kołem (0,5 s)"""
    dl = 0.50
    t = czas(dl)
    u = t / dl
    f = 1900 + 1500 * np.sin(TAU * 1.0 * u - 1.2)
    x = przesuwny(szum(dl, 1833), f, 0.9) * (0.55 + 0.45 * np.abs(np.sin(TAU * 15 * t))) + 0.5 * pasmo(ziarna(0.9 * np.sin(np.pi * u), 1834), 1500, 8000)
    return x * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.7


def syn_puf_trawa():
    """poduszka łapki odciska się w zbożu: miękkie „puf”"""
    return _puf(2) * zanik(0.12, 0.04)


def syn_boing():
    """kulka na czułku: „boi-oi-oing” jak drumla, ton buja się wokół A4 i gaśnie (0,46 s)"""
    dl = 0.46
    t = czas(dl)
    f = 330 * 2 ** (0.62 * np.cos(TAU * 10.5 * t) * np.exp(-t / 0.13))
    z = pila(110, t) * 0.5 + pila(f, t)
    return (przesuwny(z, 2.4 * f, 3.0) + 0.7 * ton(f, t)) * np.exp(-t / 0.13) * np.clip(t / 0.002, 0, 1) * zanik(dl, 0.12)


def syn_boing_dol():
    """czułki opadają ze smutku: „booooiiinnn…” w dół (0,60 s)"""
    dl = 0.60
    t = czas(dl)
    u = t / dl
    f = 520 * 2 ** (-1.7 * u ** 0.8 + 0.22 * np.sin(TAU * 9 * t * (1 - 0.35 * u)) * (1 - 0.6 * u))
    return (przesuwny(pila(f, t) + 0.4 * pila(f / 2, t), 2.6 * f, 3.0) + 0.8 * ton(f, t)) * (1 - 0.7 * u) * np.clip(t / 0.004, 0, 1) * zanik(dl, 0.15)


def syn_taniec():
    """kosmiczny bit na cztery ruchy (co 0,34 s, razem 1,36 s i ogon): gumowy bas na każdym, klaps co drugi, na górze „pim-pam-pum” i odpowiedź w dół"""
    takt, dl = 0.34, 1.75
    x = np.zeros(int(dl * SR))
    nuta = lambda n, d, z, wyp=0.3: _pudelko(midi(n) * (1 - 0.30 * np.exp(-czas(d) / 0.010)), czas(d), wyp) * np.exp(-czas(d) / z) * np.clip(czas(d) / 0.002, 0, 1) * zanik(d, 0.04)
    for i, n in enumerate((45, 45, 50, 52)):
        s = i * takt
        t = czas(0.20)
        f = midi(n) * (1 + 0.9 * np.exp(-t / 0.018))
        bas = np.tanh(2.2 * (ton(f, t) + 0.5 * ton(2 * f, t) + 0.3 * ton(3 * f, t))) * np.exp(-t / 0.075) * np.clip(t / 0.002, 0, 1)
        poloz(x, bas * zanik(0.20, 0.04), s, 1.0)
        poloz(x, bas * zanik(0.20, 0.04), s + 0.75 * takt, 0.40)
        poloz(x, 1.1 * ton(70 + 160 * np.exp(-czas(0.15) / 0.012), czas(0.15)) * np.exp(-czas(0.15) / 0.05), s, 0.9)
        if i % 2:
            poloz(x, pasmo(szum(0.12, 1840 + i), 900, 5200) * np.exp(-czas(0.12) / 0.022), s, 0.8)
        poloz(x, trzask(0.05, 8000, 0.008, 1850 + i, 0.4), s + takt / 2, 0.35)
    for s, n, g in ((0, 76, 1), (0.25, 81, 1), (0.5, 86, 1), (1.0, 85, 0.7), (1.25, 81, 0.7), (2.0, 76, 1), (2.25, 81, 1), (2.5, 86, 1), (3.0, 88, 1.1), (3.5, 81, 0.6)):
        poloz(x, nuta(n, 0.20, 0.060), s * takt, 0.62 * g)
    return x


def syn_gumka():
    """promień pęka jak gumka recepturka: „pstryk!” i krótkie „dziąąng” (0,30 s)"""
    dl = 0.30
    t = czas(dl)
    f = 260 * 2 ** (1.3 * np.exp(-t / 0.035)) * (1 + 0.05 * np.sin(TAU * 24 * t) * np.exp(-t / 0.1))
    return (1.5 * trzask(dl, 3000, 0.0028, 1860, 0.8) + 0.9 * trzask(dl, 1100, 0.007, 1861, 0.6) + (pasmo(pila(f, t), 300, 4000) + 0.5 * ton(f, t)) * np.exp(-t / 0.065)) * np.clip(t / 0.0006, 0, 1) * zanik(dl, 0.1)


def syn_talerzyki():
    """dwa spodki stukają się jak talerzyki w zmywarce: „brzdęk-dęk” (0,42 s)"""
    x = np.zeros(int(0.44 * SR))
    for i, (s, f, g) in enumerate(((0.0, 1250, 1.0), (0.004, 1540, 0.9), (0.075, 1310, 0.45), (0.125, 1600, 0.25))):
        d = 0.44 - s
        poloz(x, dzwonek(f, d, ((1, 1, 0.075), (2.15, 0.7, 0.05), (3.42, 0.5, 0.03), (5.1, 0.3, 0.015)), a=0.0004) + 0.8 * trzask(d, 3800, 0.0022, 1862 + i, 0.6) + 0.5 * dzwonek(0.38 * f, d, ((1, 1, 0.020),)), s, g)
    return x * zanik(0.44, 0.15)


def syn_spodek():
    """spodek ląduje i kręci się jak moneta na stole: „łu… łu.. łu.łułułu”, coraz szybciej, i staje (0,62 s)"""
    dl = 0.62
    t = czas(dl)
    u = np.clip(t / 0.56, 0, 1)
    ile = 7 + 34 * u ** 2.6
    fala = 0.5 + 0.5 * np.cos(TAU * np.cumsum(ile) / SR)
    f = 330 * 2 ** (0.9 * u)
    x = dzwonek(1, dl, ((1, 0, 1),)) + ton(f, t) + 0.6 * ton(2.71 * f, t) + 0.35 * ton(4.9 * f, t) + 0.35 * przesuwny(szum(dl, 1866), 6 * f, 1.5)
    x *= (0.12 + 0.88 * fala ** 2) * (1 - 0.45 * u) * np.clip((0.575 - t) / 0.012, 0, 1)
    poloz(x, 1.4 * trzask(0.10, 900, 0.010, 1867) + ton(170, czas(0.10)) * np.exp(-czas(0.10) / 0.02), 0.0, 0.9)
    return x * np.clip(t / 0.001, 0, 1)


def syn_perforacja():
    """kartka wyrwana z bloczka: „trrrryt” (0,15 s)"""
    dl = 0.16
    x = np.zeros(int(dl * SR))
    for i in range(15):
        poloz(x, trzask(0.02, 2400 + 160 * i, 0.0026, 1870 + i, 0.6), 0.005 + 0.0086 * i, 0.5 + 0.035 * i)
    t = czas(dl)
    return x + 0.35 * pasmo(szum(dl, 1890), 2500, 9000) * (t / dl) * zanik(dl, 0.02)


def syn_pieczatka():
    """urzędowa pieczątka: „ka-BUM”: sprężyna i drewniany klocek z całej siły w stół (0,34 s)"""
    dl = 0.34
    t = czas(dl)
    x = 1.2 * np.tanh(2.2 * ton(92 + 170 * np.exp(-t / 0.013), t)) * np.exp(-t / 0.075) + dzwonek(330, dl, ((1, 0.9, 0.035), (2.6, 0.6, 0.016), (4.4, 0.4, 0.008))) + 1.1 * trzask(dl, 1400, 0.007, 1891, 0.7) + 0.5 * trzask(dl, 4200, 0.0018, 1892)
    poloz(x, 0.5 * trzask(0.10, 2600, 0.004, 1893, 0.5) + 0.3 * dzwonek(890, 0.10, ((1, 1, 0.02),)), 0.10, 0.6)
    return x * np.clip(t / 0.0006, 0, 1) * zanik(dl, 0.1)


# ------------------------------------------------------------------ szesnasta runda: PUFFERFISH PANIC. Jeden „instrument”, balon: „fup” przy pompowaniu, skrzyp gumy i pisk powietrza z dzióbka. Im większa ryba, tym niższy ten sam dźwięk
def _szum(n, ziarno):
    return np.random.default_rng(ziarno).standard_normal(n)


def _dziobek(f, t, ziarno, drzy=0.02, trzepot=47):
    """powietrze ucieka przez ściśnięty dzióbek balona: cienkie gumowe wargi piszczą, a między nimi świszcze"""
    r = dol(_szum(len(t), ziarno), 55)
    g = f * (1 + drzy * r / (abs(r).max() + 1e-9))
    z = pasmo(pila(g, t) + 0.7 * kwadrat(1.004 * g, t, 0.25), 900, 9000)
    s = przesuwny(_szum(len(t), ziarno + 1), np.clip(1.9 * g, 300, 11000), 2.2)
    return 0.75 * rowny(z) * (0.80 + 0.20 * np.sin(TAU * trzepot * t)) + 0.65 * ton(g, t) + 0.35 * rowny(s)


def syn_fup():
    """PUF! ryba robi się większa: krótkie, miękkie „fup” z gumowym odbiciem; następne, coraz niższe, robi tempo"""
    dl = 0.30
    t = czas(dl)
    u = np.clip(t / 0.055, 0, 1)
    f = 300 * 2 ** (0.62 * u ** 0.8) * (1 + 0.075 * np.sin(TAU * 19 * t) * np.exp(-t / 0.08))
    wdmuch = przesuwny(szum(dl, 1900), 620 * 2 ** (1.5 * u), 0.9) * np.clip(t / 0.008, 0, 1) * np.exp(-np.clip(t - 0.040, 0, 9) / 0.020)
    guma = (ton(f, t) + 0.5 * ton(2 * f, t) + 0.25 * ton(3.02 * f, t)) * np.clip(t / 0.006, 0, 1) * np.exp(-np.clip(t - 0.045, 0, 9) / 0.055)
    return (rowny(wdmuch) + 0.95 * guma + 0.5 * trzask(dl, 1300, 0.004, 1901, 0.6)) * zanik(dl, 0.1)


def syn_puuuf():
    """największe PUF: ryba rośnie na cały kadr. Nie wybuch: miękki, bardzo szeroki wdmuch, gruby ton naciągniętej gumy i dół, który się rozlewa (1,1 s)"""
    dl = 1.10
    t = czas(dl)
    u = np.clip(t / 0.13, 0, 1)
    f = 74 * 2 ** (0.85 * u ** 0.7) * (1 + 0.05 * np.sin(TAU * 7 * t) * np.exp(-t / 0.35))
    g = np.clip(t / 0.004, 0, 1) * np.exp(-np.clip(t - 0.10, 0, 9) / 0.23)
    guma = np.tanh(2.0 * (ton(f, t) + 0.6 * ton(2 * f, t) + 0.35 * ton(3 * f, t))) + 0.50 * ton(4.02 * f, t) + 0.25 * ton(6.1 * f, t)  # same okrągłe tony: brzęczący dół brzmiałby jak prychnięcie
    wdmuch = przesuwny(szum(dl, 1903), 260 * 2 ** (2.0 * u - 1.3 * np.clip((t - 0.13) / 0.8, 0, 1)), 0.8) + 0.45 * przesuwny(szum(dl, 1904), 1500 * 2 ** (0.8 * u), 1.0) * np.exp(-t / 0.16)
    return (1.1 * guma + 1.5 * rowny(wdmuch) + 0.9 * trzask(dl, 900, 0.010, 1905, 0.7) + 0.9 * ton(52 + 95 * np.exp(-t / 0.03), t)) * g * zanik(dl, 0.4)


def syn_plazowa():
    """piłka plażowa odbija się od wody: puste, gumowe „boing”, w środku dzwoni powietrze (0,36 s)"""
    dl = 0.36
    t = czas(dl)
    f = 176 * (1 + 0.55 * np.exp(-t / 0.014)) * (1 + 0.05 * np.sin(TAU * 23 * t) * np.exp(-t / 0.07))
    x = ton(f, t) * np.exp(-t / 0.075) + 0.7 * ton(1.59 * f, t) * np.exp(-t / 0.050) + 0.5 * ton(2.65 * f, t) * np.exp(-t / 0.032) + 0.30 * ton(5.3 * f, t) * np.exp(-t / 0.045)
    return (np.tanh(1.5 * x) + 0.9 * trzask(dl, 1500, 0.005, 1906, 0.6)) * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.1)


def syn_chlap():
    """płytka woda rozpryskuje się na boki: jasne „chlast”, a potem wracają krople (0,75 s); większe przez tempo"""
    dl = 0.75
    t = czas(dl)
    a = pasmo(szum(dl, 1908), 700, 5200) * np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.045) + 0.7 * przesuwny(szum(dl, 1909), 3600 * 2 ** (-1.2 * t / dl), 1.0) * np.clip(t / 0.03, 0, 1) * np.exp(-t / 0.13)
    return (rowny(a) + 0.55 * rowny(babelki(dl, 95, 1910, 600, 3200)) * np.clip(t / 0.06, 0, 1) * np.exp(-t / 0.28) + 0.6 * ton(150 + 170 * np.exp(-t / 0.012), t) * np.exp(-t / 0.035)) * zanik(dl, 0.25)


def syn_laguna():
    """ciepła, płytka laguna: woda leniwie chlupie i mieni się w słońcu (4 s); samo tło, bez fal i bez głębi"""
    dl = 4.0
    t = czas(dl)
    fala = 0.5 + 0.35 * np.sin(TAU * 0.55 * t) + 0.15 * np.sin(TAU * 1.27 * t + 1)
    return (0.55 * rowny(pasmo(szum(dl, 1912), 500, 2600)) * fala ** 1.6 + 0.9 * rowny(babelki(dl, 13, 1913, 420, 1900))) * np.clip(t / 0.25, 0, 1) * zanik(dl, 0.5)


def syn_plum():
    """piłka tonie w kałuży: jedno okrągłe „plum” i dwie krople (0,34 s)"""
    dl = 0.34
    x, t = np.zeros(int(dl * SR)), czas(0.20)
    f = 235 * 2 ** (1.25 * np.clip(t / 0.075, 0, 1) ** 1.5)
    poloz(x, (np.tanh(1.7 * ton(f, t)) + 0.25 * ton(2 * f, t)) * np.exp(-np.clip(t - 0.045, 0, 9) / 0.030) * np.clip(t / 0.003, 0, 1) + 0.35 * trzask(0.20, 1500, 0.005, 1915, 0.6), 0.0)
    for s, f0, g in ((0.115, 900, 0.22), (0.185, 1250, 0.14)):
        y = czas(0.06)
        poloz(x, ton(f0 * (1 + 0.8 * y / 0.03), y) * np.exp(-y / 0.012) * np.clip(y / 0.001, 0, 1), s, g)
    return x


def syn_skrzyp_balonu():
    """ściśnięty balon: guma trze o gumę, trzy piskliwe „skrzyp”, każdy dłuższy i wyżej (0,44 s)"""
    x = np.zeros(int(0.46 * SR))
    for i, (s, d, f0) in enumerate(((0.0, 0.085, 520), (0.115, 0.105, 600), (0.250, 0.190, 690))):
        t = czas(d)
        u = t / d
        f = f0 * 2 ** (0.55 * u ** 1.3) * (1 + 0.02 * np.sin(TAU * 61 * t))
        z = pasmo(pila(f, t) + 0.7 * pila(2.01 * f, t, 0.3), 700, 6000) * np.clip(dol(_szum(len(t), 1917 + i), 70) * 9 + 0.75, 0.15, 1)
        poloz(x, (rowny(z) + 0.4 * ton(f, t)) * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.5, s, 0.75 + 0.12 * i)
    return x


def syn_kolce():
    """wyskakują kolce: suchy drewniany grzechot, dziesięć patyczków jeden po drugim, coraz wyżej (0,10 s)"""
    x = np.zeros(int(0.17 * SR))
    for i in range(10):
        poloz(x, dzwonek(820 * 1.085 ** i, 0.06, ((1, 1, 0.009), (2.7, 0.6, 0.005), (4.6, 0.3, 0.002)), a=0.0004) + 0.45 * trzask(0.06, 3400, 0.002, 1920 + i, 0.5), 0.0098 * i, 0.55 + 0.05 * i)
    return x


def syn_ucieka():
    """dzióbek nie wytrzymuje: „piiiiiiuuu”, cienki pisk zjeżdża w dół i słabnie razem z rybą (0,36 s)"""
    dl = 0.36
    t = czas(dl)
    u = t / dl
    return _dziobek(2150 * 2 ** (-1.75 * u ** 1.25) * (1 + 0.045 * np.sin(TAU * 13 * t)), t, 1931) * (1 - 0.78 * u ** 1.3) * np.clip(t / 0.006, 0, 1) * zanik(dl, 0.03)


def syn_pip():
    """zostało z niej tyle: malutkie, smutne „pip”"""
    dl = 0.10
    t = czas(dl)
    return _dziobek(1500 * 2 ** (-0.45 * t / dl), t, 1934, 0.0) * np.clip(t / 0.004, 0, 1) * np.exp(-t / 0.035) * zanik(dl, 0.03)


def syn_rurka():
    """kotek dmucha w rurkę: „fuuu” w plastikowej rurze (0,16 s); każde następne wyżej, bo coraz bardziej się stara"""
    dl = 0.16
    t = czas(dl)
    u = t / dl
    s = szum(dl, 1937)
    f = 470 * 2 ** (0.35 * u)
    x = 1.6 * rowny(przesuwny(s, f, 7)) + 0.9 * rowny(przesuwny(s, 3 * f, 9)) + 0.6 * rowny(przesuwny(s, 5 * f, 9)) + 0.35 * pasmo(s, 2500, 8000)
    return x * np.clip(t / 0.02, 0, 1) * np.clip((dl - t) / 0.03, 0, 1) * (0.6 + 0.4 * u)


def syn_petla_balonu():
    """bramkarz tyka ją pazurkiem i balon ucieka w pętlę po niebie: pisk w górę, na szczycie najwyżej, potem coraz niżej, dalej i ciszej (0,68 s)"""
    dl = 0.68
    t = czas(dl)
    u = t / dl
    f = 760 * 2 ** (1.75 * np.sin(np.pi * u ** 0.85) ** 0.9 - 0.35 * u) * (1 + 0.03 * np.sin(TAU * (11 + 12 * u) * t))
    return _dziobek(f, t, 1940, 0.03, 38) * (1 - 0.72 * u ** 1.4) * np.clip(t / 0.003, 0, 1) * zanik(dl, 0.06)


def _lata(strona):
    """puszczony balon lata po stadionie (0,74 s): trzy zakręty, pisk faluje razem z lotem i robi się coraz cieńszy, z lewej na prawą i z powrotem"""
    dl = 0.74
    t = czas(dl)
    u = t / dl
    kat = TAU * (0.15 + 2.4 * u + 0.9 * u ** 2)
    f = 980 * 2 ** (0.62 * np.sin(kat) + 0.75 * u) * (1 + 0.035 * np.sin(TAU * 17 * t))
    x = _dziobek(f, t, 1945, 0.05, 33) + 0.30 * pasmo(szum(dl, 1948), 600, 3000) * (0.5 + 0.5 * np.sin(kat)) ** 2
    pan = 0.85 * np.cos(kat)
    return x * (1 - 0.45 * u) * np.sqrt((1 - pan if strona == "l" else 1 + pan) / 2) * np.clip(t / 0.004, 0, 1) * zanik(dl, 0.02)


def syn_lata_l():
    return _lata("l")


def syn_lata_p():
    return _lata("p")


def syn_fump():
    """FUMP: wielki korek wciska się w butelkę: krótki pisk gumy, głuche uderzenie i powietrze zatkane w środku (0,60 s)"""
    dl = 0.60
    t = czas(dl)
    x = 1.3 * np.tanh(2.2 * ton(78 + 150 * np.exp(-t / 0.018), t)) * np.exp(-t / 0.13) + 0.9 * ton(236 * (1 - 0.18 * np.exp(-t / 0.05)), t) * np.exp(-t / 0.090) + 0.55 * ton(472, t) * np.exp(-t / 0.050)
    x += 1.0 * trzask(dl, 800, 0.012, 1950, 0.7) + 0.7 * przesuwny(szum(dl, 1951), 1800 * 2 ** (-2.2 * np.clip(t / 0.12, 0, 1)), 1.0) * np.exp(-t / 0.05)
    y = czas(0.10)
    poloz(x, pasmo(pila(640 * 2 ** (0.8 * y / 0.10), y), 600, 5000) * np.sin(np.pi * y / 0.10), 0.035, 0.45)
    return x * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.2)


def syn_psik():
    """rybka pluje wodą: cieniutkie „psssik” w górę (0,12 s)"""
    dl = 0.13
    t = czas(dl)
    u = t / dl
    return (przesuwny(szum(dl, 1955), 3000 * 2 ** (0.7 * u), 1.6) + 0.35 * ton(1900 * 2 ** (0.6 * u), t) + 0.5 * trzask(dl, 1500, 0.004, 1956)) * np.clip(t / 0.003, 0, 1) * (1 - 0.6 * u) * zanik(dl, 0.03)


# ------------------------------------------------------------------ siedemnasta runda: SATURN SLINGSHOT. Dwa instrumenty: guma procy i kołyska Newtona z drewnianych kul. Mars Fis5, Neptun H4, Jowisz G4, Saturn D4; w górę: atak, w dół: obrona
def syn_kula():
    """planeta stuka o planetę: suche „tok” twardej drewnianej kuli z krótką, czystą nutą (H4); inne planety robi tempo"""
    dl = 0.42
    t = czas(dl)
    f = 493.9
    x = dzwonek(f, dl, ((1, 1.0, 0.085), (2.01, 0.35, 0.050), (2.76, 0.45, 0.024), (5.40, 0.28, 0.009)), a=0.0005)
    return (x + 0.9 * trzask(dl, 1900, 0.0030, 1960, 0.6) + 0.55 * trzask(dl, 5200, 0.0012, 1961, 0.4) + 0.7 * ton(0.5 * f * (1 + 0.5 * np.exp(-t / 0.006)), t) * np.exp(-t / 0.022)) * zanik(dl, 0.12)


def syn_wielki_tuk():
    """cały rząd planet składa się w jedno uderzenie: cztery kule naraz, sucho i twardo, bez wybuchu; bas przychodzi dopiero po nim (0,55 s)"""
    dl = 0.55
    t = czas(dl)
    x = sum(g * dzwonek(f, dl, ((1, 1.0, 0.075), (2.01, 0.4, 0.045), (2.76, 0.6, 0.022), (5.40, 0.4, 0.008)), a=0.0003) for f, g in ((146.8, 1.1), (196.0, 1.0), (293.7, 1.0), (392.0, 0.9), (493.9, 0.8), (740.0, 0.7)))
    return (np.tanh(0.8 * x) + 1.5 * trzask(dl, 1500, 0.0040, 1963, 0.7) + 0.9 * trzask(dl, 4800, 0.0015, 1964, 0.5) + 1.1 * ton(110 + 210 * np.exp(-t / 0.006), t) * np.exp(-t / 0.045)) * zanik(dl, 0.2)


def syn_krok_gumy():
    """krok do tyłu z pierścieniem w łapach: gruba guma stęka i napina się (0,15 s); przy każdym kroku o ton wyżej"""
    dl = 0.15
    t = czas(dl)
    u = t / dl
    f = 128 * 2 ** (0.45 * u ** 1.2)
    z = pasmo(pila(f, t) + 0.6 * kwadrat(1.007 * f, t, 0.3), 260, 2400) * np.clip(dol(_szum(len(t), 1966), 48) * 11 + 0.6, 0.08, 1)
    return (1.2 * rowny(z) + 0.7 * ton(2 * f, t)) * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.55


def syn_napina_gume():
    """długie naciąganie procy: skrzyp rośnie, przyspiesza i urywa się w pół oddechu (0,40 s)"""
    dl = 0.40
    t = czas(dl)
    u = t / dl
    f = 112 * 2 ** (1.35 * u ** 1.25)
    zab = 0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(26 + 54 * u) / SR))
    z = pasmo(pila(f, t) + 0.6 * pila(1.5 * f, t, 0.4), 260, 3200) * (0.45 + 0.55 * dol(zab, 500))
    return (1.2 * rowny(z) + 0.55 * ton(2 * f, t)) * (0.25 + 0.75 * u) * np.clip(t / 0.02, 0, 1) * np.clip((dl - t) / 0.006, 0, 1)


def syn_twang():
    """guma puszcza: strzał i „TWAAaaang”, szeroka struna trzepocze coraz wężej i coraz szybciej (0,75 s)"""
    dl = 0.75
    t = czas(dl)
    buja = np.sin(TAU * np.cumsum(17 + 16 * t) / SR) * np.exp(-t / 0.20)
    f = 147 * 2 ** (0.9 * np.exp(-t / 0.018)) * (1 + 0.11 * buja)
    z = pila(f, t) + 0.6 * kwadrat(2.003 * f, t, 0.35)
    x = rowny(przesuwny(z, 1150 * 2 ** (0.9 * buja - 0.9 * t / dl), 1.4)) + 0.75 * np.tanh(1.6 * ton(f, t)) + 0.4 * ton(3 * f, t) * np.exp(-t / 0.09)
    return (x * np.exp(-t / 0.21) + 1.5 * trzask(dl, 2600, 0.0030, 1970, 0.8) + 1.0 * trzask(dl, 900, 0.009, 1971, 0.6)) * np.clip(t / 0.0005, 0, 1) * zanik(dl, 0.25)


def syn_drzy_guma():
    """naciągnięta guma ledwo drży: ciche, szybkie „drrrr” (0,45 s)"""
    dl = 0.45
    t = czas(dl)
    return (pasmo(pila(262, t), 400, 3000) + 0.6 * ton(262, t)) * (0.5 + 0.5 * np.sin(TAU * 27 * t)) ** 2 * np.clip(t / 0.03, 0, 1) * zanik(dl, 0.1)


def syn_wschod():
    """zza boiska wschodzi olbrzymi Saturn: dudnienie rośnie i siada głuchym „bum” w sekundzie 0,27 (0,62 s)"""
    dl, s = 0.62, 0.27
    x, t = np.zeros(int(dl * SR)), czas(s)
    u = t / s
    poloz(x, (np.tanh(2 * ton(62 + 44 * u, t)) + 0.7 * ton(2.5 * (62 + 44 * u), t) + 0.9 * rowny(pasmo(szum(s, 1974), 150, 800))) * (0.08 + 0.92 * u ** 1.7), 0.0, 0.7)
    y = czas(dl - s)
    poloz(x, 1.3 * np.tanh(2.0 * ton(84 + 90 * np.exp(-y / 0.016), y)) * np.exp(-y / 0.095) + 0.6 * ton(294, y) * np.exp(-y / 0.05) + 0.7 * trzask(dl - s, 700, 0.010, 1975, 0.6), s)
    return x * np.clip(czas(dl) / 0.02, 0, 1) * zanik(dl, 0.15)


def syn_wziu():
    """piłka okrąża planetę: „wziuuu” po łuku, najbliżej w 0,13 s (0,34 s)"""
    dl = 0.34
    t = czas(dl)
    f = 620 * 2 ** (0.75 * np.exp(-((t - 0.10) / 0.09) ** 2) - 0.9 * np.clip((t - 0.13) / 0.2, 0, 1))
    g = np.exp(-((t - 0.13) / 0.075) ** 2)
    return (1.3 * rowny(przesuwny(szum(dl, 1977), 2.1 * f, 2.6)) + 0.8 * ton(f, t) + 0.3 * ton(2 * f, t)) * g


def syn_jek_gumy():
    """rząd się wygina: guma jęczy coraz wyżej i coraz żałośniej (0,46 s)"""
    dl = 0.46
    t = czas(dl)
    u = t / dl
    f = 175 * 2 ** (1.05 * u) * (1 + 0.035 * np.sin(TAU * 6.5 * t) * u)
    return (rowny(przesuwny(pila(f, t) + 0.5 * pila(2 * f, t, 0.2), 900 * 2 ** (0.9 * u), 1.8)) + 0.6 * ton(f, t) + 0.4 * ton(2 * f, t)) * (0.35 + 0.65 * u) * np.clip(t / 0.03, 0, 1) * zanik(dl, 0.03)


def syn_proba():
    """Saturn próbuje się podnieść: guma skrzypi w górę, staje w pół nuty … i opada (0,40 s)"""
    dl = 0.40
    t = czas(dl)
    f = 150 * 2 ** np.interp(t, (0, 0.20, 0.26, dl), (0, 1.0, 1.03, 0.1)) * (1 + 0.02 * np.sin(TAU * 21 * t))
    g = np.interp(t, (0, 0.02, 0.20, 0.27, 0.36, dl), (0, 0.6, 1.0, 0.75, 0.35, 0))
    z = pasmo(pila(f, t) + 0.5 * pila(1.5 * f, t, 0.3), 300, 2800) * np.clip(dol(_szum(len(t), 1980), 45) * 10 + 0.65, 0.15, 1)
    return (1.2 * rowny(z) + 0.6 * ton(2 * f, t)) * g


def syn_flup():
    """pierścień z gumy obejmuje rząd albo zsuwa się na oczy: „flup!” (0,20 s)"""
    dl = 0.20
    t = czas(dl)
    f = 215 * 2 ** (0.9 * np.exp(-t / 0.02)) * (1 + 0.09 * np.sin(TAU * 26 * t) * np.exp(-t / 0.06))
    return (np.tanh(1.5 * (ton(f, t) + 0.5 * ton(2 * f, t))) * np.exp(-t / 0.045) + 0.8 * trzask(dl, 1100, 0.007, 1983, 0.7) + 0.35 * pasmo(szum(dl, 1984), 700, 3500) * np.exp(-t / 0.018)) * np.clip(t / 0.001, 0, 1) * zanik(dl, 0.06)


def syn_hula():
    """pierścień kręci się na bramce jak hula-hop: miękkie „wuum… wuum… wuum”, co 0,46 s (2,3 s)"""
    dl = 2.30
    t = czas(dl)
    k = 0.5 + 0.5 * np.sin(TAU * t / 0.46 - 0.9)
    f = 118 * 2 ** (0.55 * k)
    x = 0.9 * ton(f, t) + 0.6 * ton(2 * f, t) + 0.45 * pasmo(pila(f, t), 250, 1800) + 0.9 * rowny(przesuwny(szum(dl, 1986), 5 * f, 1.8))
    return x * (0.10 + 0.90 * k ** 2) * np.clip(t / 0.04, 0, 1) * (1 - 0.35 * t / dl) * zanik(dl, 0.3)


def syn_gwizdze_dol():
    """planety spadają z nieba nad bramkę: trzy gwizdy w dół, jeden za drugim, coraz bliżej (0,36 s)"""
    x = np.zeros(int(0.37 * SR))
    for i, (s, d, f0) in enumerate(((0.0, 0.25, 1850), (0.05, 0.25, 1480), (0.10, 0.26, 1100))):
        t = czas(d)
        u = t / d
        f = f0 * 2 ** (-1.3 * u)
        poloz(x, (ton(f, t) + 0.4 * rowny(przesuwny(szum(d, 1988 + i), f, 5))) * (0.15 + 0.85 * u) * np.clip(t / 0.01, 0, 1) * zanik(d, 0.015), s, 0.7 + 0.15 * i)
    return x


def syn_spada_gwiazdka():
    """jedna spadająca gwiazda: szklane „ting”, które zjeżdża o pół tonu i gaśnie (Fis6); niższe przez tempo"""
    dl = 0.60
    t = czas(dl)
    f = 1480 * (1 + 0.06 * np.exp(-t / 0.05))
    return (ton(f, t) * np.exp(-t / 0.14) + 0.45 * ton(2.76 * f, t) * np.exp(-t / 0.05) + 0.25 * ton(4.07 * f, t) * np.exp(-t / 0.03) + 0.12 * pasmo(szum(dl, 1992), 5000, 12000) * np.exp(-t / 0.05)) * np.clip(t / 0.001, 0, 1) * zanik(dl, 0.2)


def syn_toczy_sie():
    """mały Mars toczy się po trawie: drewniane „turrr-tur-tur”, coraz wolniej (0,42 s)"""
    dl = 0.42
    x, s, i = np.zeros(int((dl + 0.1) * SR)), 0.0, 0
    while s < dl - 0.05:
        u = s / dl
        poloz(x, dzwonek(330 * (1.0, 1.12, 0.94)[i % 3], 0.07, ((1, 1, 0.014), (2.5, 0.5, 0.007), (4.4, 0.3, 0.003)), a=0.0008) + 0.35 * trzask(0.07, 1400, 0.004, 1994 + i % 7, 0.6), s, 0.9 - 0.35 * u)
        s += 0.020 + 0.045 * u ** 1.4
        i += 1
    t = czas(dl + 0.1)
    return (x + 0.18 * pasmo(szum(dl + 0.1, 2003), 250, 1200)[: len(x)] * np.clip(1 - t[: len(x)] / dl, 0, 1))[: int(dl * SR)] * zanik(dl, 0.05)


def syn_boink():
    """impuls wraca i trafia Saturna w nos: „bo-INK!”, wielki pusty bęben z gumą (0,36 s)"""
    dl = 0.36
    t = czas(dl)
    f = 205 * 2 ** (1.15 * np.clip(t / 0.05, 0, 1) ** 1.5) * (1 + 0.06 * np.sin(TAU * 15 * t) * np.exp(-t / 0.12))
    x = ton(f, t) + 0.6 * ton(2.3 * f, t) * np.exp(-t / 0.05) + 0.35 * pasmo(pila(f, t), 500, 3500)
    return (np.tanh(1.4 * x) * np.exp(-t / 0.085) + 1.0 * trzask(dl, 1300, 0.005, 2005, 0.7)) * np.clip(t / 0.0008, 0, 1) * zanik(dl, 0.1)


def syn_cwierk():
    """mała planeta krąży nad głową i ćwierka: „twi-twit” (0,12 s)"""
    dl = 0.13
    x = np.zeros(int(dl * SR))
    for s, f0, g in ((0.0, 2100, 0.8), (0.065, 2500, 1.0)):
        t = czas(0.055)
        poloz(x, ton(f0 * 2 ** (0.45 * np.sin(np.pi * t / 0.055)), t) * np.sin(np.pi * t / 0.055), s, g)
    return x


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
