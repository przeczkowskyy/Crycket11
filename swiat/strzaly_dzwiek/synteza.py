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
