# -*- coding: utf-8 -*-
"""Od ścieżek do pliku: poziomy grup, barwa całości, sklejenie, ogranicznik, głośność −18 LUFS i zapis ogg z zakładką (początek pętli jeszcze raz na końcu pliku), w której w grze przejmuje drugi odtwarzacz. Wszystko liczone w kole, więc filtry i ogranicznik też nie znają początku ani końca."""
import math, os, subprocess
import numpy as np
from scipy.ndimage import maximum_filter1d, uniform_filter1d
from scipy.signal import butter, resample_poly, sosfilt
import brzmienia as I
from brzmienia import MI, R, kwaga
CEL, SZCZYT, ZAKLADKA = -18.0, -2.6, 1.5  # LUFS, dBFS przed zapisem (ogg dokłada ułamki dB), sekundy


def kolem(f, x, przed=3.0):  # filtr, który już „pamięta” koniec pętli
    p = int(przed * R); return f(np.concatenate([x[-p:], x]))[p:]


def lufs(x):  # BS.1770 z bramką; x stereo
    e = (kwaga(x) ** 2).sum(1); n, h = int(0.4 * R), int(0.1 * R); c = np.concatenate([[0], np.cumsum(e)]); b = (c[n::h] - c[:len(c) - n:h]) / n; l = -0.691 + 10 * np.log10(b + 1e-15); b1 = b[l > -70]; g = -0.691 + 10 * math.log10(b1.mean() + 1e-15) - 10; b2 = b[(l > -70) & (l > g)]; return -0.691 + 10 * math.log10(b2.mean() + 1e-15)


def jazda(x, ile=0.5, okno=4.0):  # powolna ręka na suwaku: ciche i głośne części utworu zbliżają się do siebie o połowę; okno liczone w kole
    e = (kwaga(np.concatenate([x[-R:], x])) ** 2).sum(1)[R:]
    for _ in range(3): e = uniform_filter1d(e, int(okno / 2 * R), mode="wrap")
    l = 10 * np.log10(e + 1e-9); return x * 10 ** (np.clip(-ile * (l - 10 * math.log10(e.mean())), -3, 3) / 20)[:, None]


def klej(x, prog_db, stosunek=2.0, atak=0.012, zwolnij=0.18):  # łagodny kompresor całości
    e = np.sqrt(np.maximum(uniform_filter1d((kwaga(x) ** 2).sum(1), int(0.02 * R)), 1e-12)); d = 20 * np.log10(e); g = -np.maximum(0, d - prog_db) * (1 - 1 / stosunek); k = 48; g = g[::k]; a, z = math.exp(-k / R / atak), math.exp(-k / R / zwolnij); y = np.empty_like(g); s = 0.0
    for i, v in enumerate(g): s = v + (s - v) * (a if v < s else z); y[i] = s
    return x * 10 ** (np.interp(np.arange(len(x)), np.arange(len(y)) * k, y) / 20)[:, None]


def ogranicz(x, sufit):  # ogranicznik z wyprzedzeniem 3 ms, liczony na szczytach między próbkami
    e = np.abs(resample_poly(x, 4, 1, axis=0)).reshape(len(x), 4, 2).max((1, 2)); g = np.minimum(1, sufit / np.maximum(maximum_filter1d(e, int(0.006 * R)), 1e-9)); g = -maximum_filter1d(-g, int(0.003 * R)); return x * uniform_filter1d(g, int(0.003 * R))[:, None]


def mistrz(x, barwa=()):  # barwa: [(Hz, dB, szerokość)] łagodne garby
    def f(y):
        y = sosfilt(butter(2, 38, "high", fs=R, output="sos"), y, axis=0)
        for hz, db, q in barwa: y = MI.garb(y, hz, db, q)
        return y
    x = jazda(kolem(f, x)); x = x * 10 ** ((CEL - lufs(x)) / 20); x = kolem(lambda y: klej(y, CEL + 1.5), x)
    for _ in range(3): x = x * 10 ** ((CEL - lufs(x)) / 20); x = kolem(lambda y: ogranicz(y, 10 ** (SZCZYT / 20)), x)
    return x


def zapisz(x, sciezka, jakosc=3.0):  # pętla + zakładka → ogg 44,1 kHz
    os.makedirs(os.path.dirname(sciezka), exist_ok=True); y = np.concatenate([x, x[:int(ZAKLADKA * R)]]).astype(np.float32)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", "-", "-ar", "44100", "-c:a", "libvorbis", "-q:a", str(jakosc), "-map_metadata", "-1", sciezka], input=y.tobytes(), check=True); return os.path.getsize(sciezka)


def czytaj(sciezka, r=R):
    return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", sciezka, "-f", "f32le", "-ac", "2", "-ar", str(r), "-"], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL, check=True).stdout, "<f4").reshape(-1, 2).astype(np.float64)
