# -*- coding: utf-8 -*-
"""Zapis nut, akordy i ścieżki utworu, który gra w kółko. Wszystko, co wybrzmiewa za końcem, wraca na początek, więc pętla nie ma szwu już w samych liczbach.
NUTY pisze się jak na pięciolinii z jednym bemolem przy kluczu: "A4:3 D5:3 E5:2 F5:6 .:2 | …" (nazwa, oktawa, długość w szesnastkach, kropka = pauza, B = b, znaki # i b tylko przy odstępstwach). Kraina podmienia skalę (siedem wysokości od D), więc ta sama melodia i te same akordy dostają inny charakter.
AKORDY: litera podstawy i rodzaj z dźwięków skali: 5 trójdźwięk, 6, 7, 9, s = zawieszona kwarta; do tego odstępstwa, np. A7#3 (wielka tercja) albo C7b3; dwa akordy w takcie przez „/”.
RYTM: 16 znaków na takt, cyfra 1–9 to siła, kropka to cisza."""
import math, re
import numpy as np
from scipy.signal import fftconvolve
import brzmienia as I
from brzmienia import MI, R
LIT = "DEFGABC"; MOLL = (0, 2, 3, 5, 7, 8, 10)  # d-moll = F-dur


def wys(lit, okt, znak, skala=MOLL):  # litera, oktawa, odstępstwo → nuta MIDI
    return 12 * (okt + (lit != "C")) + 2 + skala[LIT.index(lit)] + znak


def nuty(zapis, skala=MOLL, takt=0):  # → [(szesnastka od początku utworu, nuta, długość, siła)]
    wyn = []; pion = zapis.split("|")
    for i, t in enumerate(pion):
        k = 0.0
        for q in t.split():
            m = re.fullmatch(r"(?:([A-G])(\d)([#b]?)|\.):([\d.]+)([!,]?)", q); assert m, "zły zapis: " + q
            if m[1]: wyn.append((16 * (takt + i) + k, wys(m[1], int(m[2]), {"": 0, "#": 1, "b": -1}[m[3]], skala), float(m[4]), {"": 0.7, "!": 0.95, ",": 0.45}[m[5]]))
            k += float(m[4])
        assert abs(k - 16) < 1e-6 or not t.strip(), "takt %d ma %g szesnastek: %s" % (i, k, t)
    return wyn


def akord(q, skala=MOLL):  # → klasy wysokości od podstawy: [0–11, …]; pierwsza to podstawa
    m = re.fullmatch(r"([A-G])([#b]?)([5679s])((?:[#b]\d)*)", q); assert m, "zły akord: " + q
    p = LIT.index(m[1]); st = {"5": (0, 2, 4), "6": (0, 2, 4, 5), "7": (0, 2, 4, 6), "9": (0, 2, 4, 6, 1), "s": (0, 3, 4, 6)}[m[3]]; zm = {int(x[1]): {"#": 1, "b": -1}[x[0]] for x in re.findall(r"[#b]\d", m[4])}; wz = {"": 0, "#": 1, "b": -1}[m[2]]
    return [(2 + skala[(p + s) % 7] + wz + zm.get(s + 1, 0)) % 12 for s in st]


def takty(zapis, skala=MOLL):  # "B7 | C7s/C7 | …" → [(szesnastka, długość, klasy wysokości, nazwa)]
    wyn = []
    for i, t in enumerate(zapis.split("|")):
        c = t.strip().split("/"); d = 16 / len(c); wyn += [(16 * i + d * j, d, akord(q.strip(), skala), q.strip()) for j, q in enumerate(c)]
    return wyn


def uklad(kl, poprz, ile=3, lo=57, hi=74, bez_podstawy=True):  # głosy akordu blisko poprzednich: jak najmniejszy ruch, bez sekund małych i bez dwóch takich samych nut
    kl = list(kl); wazne = [k for k in (kl[1:] if bez_podstawy and len(kl) > ile else kl)]; naj = None; sr = (lo + hi) / 2
    def rek(i, wz):
        nonlocal naj
        if len(wz) == ile:
            s = sorted(wz)
            if len({x % 12 for x in s}) < min(ile, len(set(kl))) or any(b - a in (1, 13) for i, a in enumerate(s) for b in s[i + 1:]) or not {kl[1], (kl + [kl[0]])[3 if len(kl) > 3 else 2]} & {x % 12 for x in s} or kl[1] not in {x % 12 for x in s}: return
            koszt = (sum(abs(a - b) for a, b in zip(s, poprz)) if poprz and len(poprz) == ile else 0) + 0.25 * abs(sum(s) / ile - sr) * ile + sum(2 for a, b in zip(s, s[1:]) if b - a == 2) * 0.5
            if naj is None or koszt < naj[0]: naj = (koszt, s)
            return
        for n in range(wz[-1] + 1 if wz else lo, hi + 1):
            if n % 12 in wazne: rek(i + 1, wz + [n])
    rek(0, []); return naj[1] if naj else [n for n in range(lo, hi + 1) if n % 12 in wazne][:ile]


def basu(k, lo=29, hi=41): return next(n for n in range(lo, hi + 12) if n % 12 == k)


class Utwor:  # długość pętli to pełna liczba próbek i w 48 kHz, i w 44,1 kHz (pliku), więc szew wypada co do próbki
    def __init__(s, bpm, ile_taktow, hust=0.5, ziarno=1):  # hust: gdzie między ósemkami leży druga szesnastka (0,5 = równo)
        s.bpm, s.takty, s.hust = bpm, ile_taktow, hust; s.N = 160 * round(ile_taktow * 240 / bpm * R / 160); s.k16 = s.N / (16 * ile_taktow); s.sc, s.b, s.spis, s.rnd, s.nr = {}, {}, [], np.random.default_rng(ziarno), 0

    def kiedy(s, k):  # szesnastka → próbka
        p = k % 2; return (k - p + (p * 2 * s.hust if p < 1 else 2 * s.hust + (p - 1) * (2 - 2 * s.hust))) * s.k16

    def wlej(s, x, p, db, pan, sala, gr):  # p: próbka (może być ujemna); koniec wchodzi w początek pętli
        x = x * (np.array([min(1, 1 - pan), min(1, 1 + pan)]) * 10 ** (db / 20)).astype(np.float32); p = int(round(p)) % s.N; q = s.sc.setdefault(gr, np.zeros((s.N, 2), np.float32)); b = s.b.setdefault(gr, np.zeros((s.N, 2), np.float32)) if sala else None; i = 0
        while i < len(x):
            m = min(len(x) - i, s.N - p); q[p:p + m] += x[i:i + m]
            if sala: b[p:p + m] += x[i:i + m] * sala
            i += m; p = 0

    def n(s, kto, k, nuta, dl, db=0.0, sila=0.7, gr="melodia", pan=0.0, sala=0.15, los=3.0, rozp=0.0, **_):  # nuta albo akord; k i dl w szesnastkach, los: rozrzut w ms, rozp: rozłożenie akordu w ms na nutę
        L = nuta if isinstance(nuta, (list, tuple)) else [nuta]; o = s.rnd.normal(0, los) if los else 0.0
        for i, m in enumerate(L):
            s.nr += 1; d = round((s.kiedy(k + dl) - s.kiedy(k)) / R * 20) / 20; x, przed = I.dzwiek(kto, m, max(0.05, d), round(min(1, max(0.1, sila + s.rnd.normal(0, 0.05))) * 5) / 5, s.nr % 3)
            s.wlej(x, s.kiedy(k) - przed * R + (o + rozp * i) * R / 1000, db - 10 * math.log10(len(L)) + 14 * (sila - 0.7), pan, sala, gr); s.spis.append((k, k + dl, m, gr, db, kto))

    def u(s, kto, k, sila=0.7, db=0.0, pan=0.0, sala=0.08, gr="perkusja", los=2.0):
        s.nr += 1; q = round(min(1, max(0.1, sila + s.rnd.normal(0, 0.04))) * 5) / 5; s.spis.append((k, k + 1, -1, gr, db, kto)); x, przed = I.uderzenie(kto, q, s.nr % 6); s.wlej(x, s.kiedy(k) + (s.rnd.normal(0, los) / 1000 - przed) * R, db + 22 * math.log10(max(0.1, sila) / 0.7), pan, sala, gr)

    def rytm(s, kto, wzor, takt, ile, db=0.0, pan=0.0, sala=0.08, gr="perkusja", bez=()):  # wzór jednego albo kilku taktów, powtarzany
        w = wzor.replace(" ", ""); assert len(w) % 16 == 0, wzor
        for t in range(ile):
            for j in range(16):
                z = w[(16 * t + j) % len(w)]
                if z != "." and t not in bez: s.u(kto, 16 * (takt + t) + j, int(z) / 9, db, pan, sala, gr)

    def linia(s, kto, L, db=0.0, oktawa=0, laczenie=0.92, **k):  # melodia: [(szesnastka, nuta, długość, siła)]
        for o, m, d, si in L: s.n(kto, o, m + 12 * oktawa, d * laczenie, db, min(1, si + (0.07 if o % 16 == 0 else 0.04 if o % 8 == 0 else -0.05 if o % 2 else 0) + (0.03 if d >= 6 else 0)), **k)  # mocniej na raz i na trzy, lżej na słabych szesnastkach

    def zloz(s, rt=1.2, sala=1.0, poziomy=None):  # → (całość, ścieżki z pogłosem)
        h = MI.sala(rt); wyn = {}
        for g, x in s.sc.items():
            y = x.astype(np.float64)
            if g in s.b:
                for c in (0, 1):
                    z = fftconvolve(s.b[g][:, c].astype(np.float64), h[:, c]); y[:, c] += sala * z[:s.N]; r = z[s.N:]; y[:len(r), c] += sala * r
            wyn[g] = y * 10 ** ((poziomy or {}).get(g, 0.0) / 20)
        return sum(wyn.values()), wyn
