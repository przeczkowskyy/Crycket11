# -*- coding: utf-8 -*-
"""Ścieżka odcinka 2: efekty co do klatki (zgodne ze słowami z nakladki_dzwieki.py i nakladki_koniec.py) i miks z muzyką oraz głosami.
PYTHONUTF8=1 python -B swiat/film_anime/odc2/dzwiek.py        → robocze/film_anime2/dzwiek/film_anime2.wav (48 kHz, stereo, 40,000 s), muzyka.wav, glosy.wav, efekty.wav i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/odc2/dzwiek.py proba  → to samo do podfolderu dzwiek/proba/, żeby porównać z gotowym plikiem
Najpierw glosy.py i muzyka.py. Odtwarzacz efektów, pomiary i ogranicznik są wspólne (../dzwiek.py); tutaj są nowe dźwięki, lista zdarzeń i poziomy."""
import ctypes, functools, importlib.util, math, os, sys, zlib
os.environ.update(ODC="2", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, sosfiltfilt
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("dzwiek_wspolny", os.path.join(OD.WSP, "dzwiek.py")); W = importlib.util.module_from_spec(_p); _p.loader.exec_module(W)
from muzyka_instrumenty import garb  # noqa: E402
R, KL, N, P, D, PROMO = W.R, W.KL, W.N, W.P, W.D, W.PROMO
e, cios, swist, narasta = W.e, W.cios, W.swist, W.narasta


# ------------------------------------------------------------------ nowe dźwięki, wszystkie liczone
def _pas(x, f0, f1, n=2): return sosfilt(butter(n, [f0, f1], "band", fs=R, output="sos"), x)


def _tony(t, hz, skl): return sum(g * np.sin(2 * np.pi * hz * k * t) * np.exp(-t * z) for k, g, z in skl)


def _tarcie(n, tempo, r, nierowno=0.25):  # przywiera i puszcza: impulsy o zmiennej częstości tempo(x) na sekundę
    y = np.zeros(n); i = 0.0
    while i < n: y[int(i)] = 1 + nierowno * r.standard_normal(); i += R / tempo(i / n) * (1 + nierowno * r.uniform(-1, 1))
    return y


def _rezonans(x, hz, q): f = min(hz, R * 0.45); return sosfilt(butter(1, [f * (1 - 0.5 / q), f * (1 + 0.5 / q)], "band", fs=R, output="sos"), x)


@functools.lru_cache(None)
def nasze(nazwa):  # „~nazwa:liczby” → próbki mono albo None, gdy dźwięk jest ze wspólnego zestawu
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(zlib.crc32(nazwa.encode())); os_ = lambda dl: (int(dl * R), np.arange(int(dl * R)) / R); szum = lambda n: r.standard_normal(n)
    if c[0] == "tik":  # Hz: otwierające się oko, zwężona źrenica: suchy, szklany „tik”
        n, t = os_(0.10); y = _tony(t, a[0], ((1, 1, 70), (2.76, 0.5, 110), (5.4, 0.25, 170))) + 0.7 * _pas(szum(n), 2500, 9000) * np.exp(-t * 900)
    elif c[0] == "igla":  # Hz: dwa druty stukają o siebie, drugi o włos później
        n, t = os_(0.07); h = lambda t: (_tony(t, a[0], ((1, 1, 190), (1.83, 0.6, 230), (3.1, 0.35, 300))) + 0.5 * np.sin(2 * np.pi * 930 * t) * np.exp(-t * 260)) * (t >= 0); y = h(t) + 0.45 * h(np.maximum(0, t - 0.0055)) * (t >= 0.0055) + 0.8 * _pas(szum(n), 3000, 10000) * np.exp(-t * 1100)
    elif c[0] == "zip":  # długość: nitka owija się coraz szybciej i zaciska z piskiem
        n, t = os_(a[0]); x = t / a[0]; f = 38 + 62 * x; am = 0.25 + 0.75 * (1 - np.mod(np.cumsum(f) / R, 1)) ** 1.5; w = 420 * 2 ** (2.1 * x); z = np.clip((x - 0.80) / 0.20, 0, 1)
        y = PROMO._pasma(n, lambda x: 1000 * 2 ** (2.7 * x), 0.55, 31) * am * (0.45 + 0.55 * x); y = y / np.abs(y).max() + 0.30 * np.sin(2 * np.pi * np.cumsum(w) / R) * am + 0.45 * np.sin(2 * np.pi * np.cumsum(1900 * 2 ** (0.8 * z)) / R) * z * np.sin(np.pi * np.minimum(1, z)) ** 0.5; y *= np.minimum(1, t / 0.004)
    elif c[0] == "pof":  # długość: najmniejsze uderzenie świata
        n, t = os_(a[0]); y = sosfilt(butter(2, 1100, "low", fs=R, output="sos"), szum(n)) * np.minimum(1, t / 0.006) * np.exp(-t * 36); y = y / np.abs(y).max() + 0.8 * np.sin(2 * np.pi * np.cumsum(120 + 130 * np.exp(-t * 60)) / R) * np.exp(-t * 34)
    elif c[0] == "skrzydlo":  # długość, ile razy większe: jedno machnięcie z bliska: w dół mocno, w górę lekko, szelest łusek
        n, t = os_(a[0]); m = a[1]; x = t / a[0]; g = lambda s, q: np.exp(-((x - s) / q) ** 2); y = PROMO._pasma(n, lambda x: (260 + 620 * np.exp(-((x - 0.22) / 0.16) ** 2)) / m, 0.9, 41); y = y / np.abs(y).max() * (g(0.24, 0.13) + 0.30 * g(0.70, 0.14))
        y += 0.55 * np.sin(2 * np.pi * np.cumsum((58 + 60 * np.exp(-t * 14 / m)) / m ** 0.5) / R) * g(0.27, 0.13) + 0.20 * _pas(szum(n) * (r.random(n) < 0.16), 2200, 7000) * (g(0.24, 0.09) + 0.5 * g(0.70, 0.10))
    elif c[0] == "trzepot":  # ziarno, ile skrzydeł, długość: chmara papierowych skrzydeł
        n, t = os_(a[2]); y = np.zeros(n); s = _pas(szum(n), 1100, 6500)
        for k in range(int(a[1])): f = r.uniform(11, 21); q = np.mod(t * f + r.random(), 1); y += np.exp(-(q / 0.16) ** 2) * np.roll(s, r.integers(n)) * r.uniform(0.4, 1) * np.clip(1.4 * np.sin(np.pi * np.clip((t / a[2] - 0.25 * r.random()) / 0.8, 0, 1)), 0, 1)
    elif c[0] == "fala":  # długość: plusk, a potem ściana wody rośnie i zwala się pianą
        n, t = os_(a[0]); x = t / a[0]; dol = _pas(szum(n), 55, 340) * (0.5 * np.exp(-t * 9) + np.clip(x / 0.6, 0, 1) ** 1.5 * np.exp(-((x - 0.65) / 0.30) ** 2)); sr = _pas(szum(n), 320, 3600) * (np.exp(-t * 14) + 1.1 * np.clip((x - 0.2) / 0.45, 0, 1) ** 2 * np.exp(-np.maximum(0, x - 0.65) * 5)); pi = _pas(szum(n) * (r.random(n) < 0.3), 3500, 11000) * (0.9 * np.exp(-t * 9) + np.clip((x - 0.45) / 0.3, 0, 1))
        y = dol / dol.std() + 1.0 * sr / sr.std() + 0.45 * pi / pi.std()
    elif c[0] == "guma":  # długość: naciągana sieć: szarpie, piszczy, coraz wyżej, i nic więcej
        n, t = os_(a[0]); x = t / a[0]; p = _tarcie(n, lambda x: 26 * 2 ** (3.0 * x), r, 0.12); y = sum(g * np.concatenate([_rezonans(p, hz * 2 ** (1.1 * k / 8), 9)[n * k // 8:n * (k + 1) // 8] for k in range(8)]) for hz, g in ((520, 1), (1240, 0.8), (2300, 0.5))); y = y / np.abs(y).max() + 0.35 * np.sin(2 * np.pi * np.cumsum(170 * 2 ** (2.2 * x ** 1.3)) / R) * (0.4 + 0.6 * np.mod(np.cumsum(26 * 2 ** (3.0 * x)) / R, 1)); y *= 0.35 + 0.65 * x
    elif c[0] == "nitka":  # jedna pęknięta nitka
        n, t = os_(0.09); y = np.sin(2 * np.pi * np.cumsum(420 + 700 * np.exp(-t * 90)) / R) * np.exp(-t * 85) + 0.8 * _pas(szum(n), 1500, 8000) * np.exp(-t * 700)
    elif c[0] in ("rozdarcie", "rzep"):  # długość, ziarno: rwąca się sieć; rzep przy zrywanej rękawicy jest gęstszy i jaśniejszy
        n, t = os_(a[0]); x = t / a[0]; g, f0, f1 = ((900, 900, 8500), (2600, 1700, 9500))[c[0] == "rzep"]; p = (r.random(n) < g * (0.5 + 1.8 * x) / R) * r.standard_normal(n); y = _pas(p, f0, f1) + 0.25 * _pas(szum(n), f0 * 1.4, f1) * p.std(); y = y / np.abs(y).max() * (0.6 + 0.4 * np.cos(np.pi * x)); y = np.tanh(2.2 * y)
    elif c[0] == "sprezyna":  # Hz, długość: „pyoon”
        n, t = os_(a[1]); f = a[0] * (1 + 1.1 * (1 - np.exp(-t * 11))) * (1 + 0.10 * np.sin(2 * np.pi * 24 * t) * np.exp(-t * 5)); fa = 2 * np.pi * np.cumsum(f) / R; y = (np.sin(fa) + 0.35 * np.sin(2 * fa) + 0.15 * np.sin(3 * fa)) * np.minimum(1, t / 0.004) * np.exp(-t * 7)
    elif c[0] == "skrzyp":  # ziarno, Hz, długość: kokon buja się na nitce
        n, t = os_(a[2]); x = t / a[2]; p = _tarcie(n, lambda x: 34 + 46 * math.sin(math.pi * x), r, 0.35); y = (_rezonans(p, a[1], 7) + 0.8 * _rezonans(p, a[1] * 2.13, 9) + 0.5 * _rezonans(p, a[1] * 3.6, 10)) * np.sin(np.pi * x) ** 0.8
    elif c[0] == "kaczka":  # „gwa!?”: zdziwiona kaczka; drugi kwak idzie w górę jak pytanie
        n, t = os_(0.36); y = np.zeros(n)
        for s, dl, f0, f1 in ((0, 0.15, 265, 205), (0.18, 0.15, 215, 330)): m = int(dl * R); q = np.arange(m) / m; p = 2 * np.mod(np.cumsum(f0 + (f1 - f0) * q) / R, 1) - 1 + 0.25 * szum(m); w = sum(g * _rezonans(p, hz, k) for hz, g, k in ((980, 1, 5), (1750, 0.8, 7), (2950, 0.45, 8))); b = int(s * R); y[b:b + m] += w * np.minimum(1, q / 0.06) * (1 - q) ** 0.5
    elif c[0] == "fontanna":  # długość: łzy jak z węża ogrodowego i kropelki
        n, t = os_(a[0]); y = _pas(szum(n), 900, 7000) * (0.75 + 0.25 * np.sin(2 * np.pi * 13 * t)); y /= np.abs(y).max()
        for _ in range(int(26 * a[0])): b = r.integers(0, max(1, n - 2400)); q = np.arange(2400) / R; y[b:b + 2400] += 0.45 * np.sin(2 * np.pi * np.cumsum(r.uniform(700, 2100) * (1 + 14 * q)) / R) * np.exp(-q * 90)
        y *= np.minimum(1, t / 0.03) * np.minimum(1, (a[0] - t) / 0.12)
    elif c[0] == "papier":  # długość, ziarno: kartka łopocze w powietrzu
        n, t = os_(a[0]); y = _pas(szum(n), 800, 6500) * (0.15 + np.abs(np.sin(np.pi * np.cumsum(15 + 10 * t / a[0]) / R)) ** 3) + 0.6 * _pas(szum(n) * (r.random(n) < 0.02), 1500, 8000); y *= np.sin(np.pi * t / a[0]) ** 0.6
    elif c[0] == "wachlarz":  # ile, długość: rękawice rozkładają się jedna po drugiej
        n, t = os_(a[1] + 0.08); y = np.zeros(n)
        for k in range(int(a[0])): b = int(a[1] * (k / a[0]) ** 0.8 * R); q = t[:n - b]; y[b:] += (0.5 + 0.5 * k / a[0]) * (_pas(szum(n - b), 900, 6000) * np.exp(-q * 260) + 0.5 * np.sin(2 * np.pi * (430 + 60 * k) * q) * np.exp(-q * 120))
    elif c[0] == "pisk":  # długość: przytulenie gumowej zabawki
        n, t = os_(a[0]); x = t / a[0]; f = 430 + 420 * np.sin(np.pi * x ** 0.7); p = 2 * np.mod(np.cumsum(f) / R, 1) - 1; y = _pas(p + 0.12 * szum(n), 650, 2600) * np.sin(np.pi * x) ** 0.6
    elif c[0] == "migawka":  # aparat: lustro w górę, lustro w dół i króciutki silniczek
        n, t = os_(0.17); h = lambda t: (t >= 0) * (_pas(szum(n), 1400, 7500) * np.exp(-np.maximum(t, 0) * 300) + 0.5 * np.sin(2 * np.pi * 880 * t) * np.exp(-np.maximum(t, 0) * 170)); y = h(t) + 0.75 * h(t - 0.055) + 0.10 * _pas(szum(n), 1200, 5000) * (np.mod(t * 170, 1) < 0.5) * ((t > 0.06) & (t < 0.15))
    elif c[0] == "swierszcz":  # długość: ktoś musi przerwać tę ciszę
        n, t = os_(a[0]); q = np.mod(t, 0.21); y = np.sin(2 * np.pi * 4350 * t) * (1 + 0.3 * np.sin(2 * np.pi * 8700 * t)) * sum(np.exp(-((q - 0.02 - 0.027 * k) / 0.0068) ** 2) for k in range(3))
    elif c[0] == "mrug":  # Hz: „pachi”: jedno mrugnięcie w kompletnej ciszy
        n, t = os_(0.09); h = lambda t, hz: (t >= 0) * (np.sin(2 * np.pi * hz * t) * np.exp(-np.maximum(t, 0) * 120) + 0.6 * np.exp(-np.maximum(t, 0) * 700) * _pas(szum(n), 1500, 8000)); y = 0.55 * h(t, a[0]) + h(t - 0.024, a[0] * 1.5)
    elif c[0] == "dudnienie":  # długość, ile razy na sekundę: „go go go”
        n, t = os_(a[0]); p = 0.35 + 0.65 * np.abs(np.sin(np.pi * a[1] * t)) ** 2; y = _pas(szum(n), 38, 170, 2); y = np.tanh(1.6 * y / y.std() * p) + 0.5 * np.tanh(3 * np.sin(2 * np.pi * 73 * t)) * p; y += 0.35 * _pas(y ** 3, 160, 620); y *= np.minimum(1, t / 0.03)
    elif c[0] == "kosmos":  # długość: po hałasie wulkanu nagle prawie nic: ciemny szum i szkło
        n, t = os_(a[0]); y = _pas(szum(n), 120, 420) * (0.7 + 0.3 * np.sin(2 * np.pi * 1.3 * t)); y = y / np.abs(y).max() + 0.10 * sum(np.sin(2 * np.pi * h * t + r.uniform(0, 6)) * (0.5 + 0.5 * np.sin(2 * np.pi * r.uniform(1, 3) * t)) for h in (2637, 3520, 4699)); y *= np.minimum(1, t / 0.05) * np.minimum(1, (a[0] - t) / 0.1)
    else: return None
    return y / np.abs(y).max()


_wez = PROMO.wez
PROMO.wez = lambda n: np.repeat(nasze(n)[:, None], 2, 1) if n[0] == "~" and nasze(n) is not None else _wez(n)


# ------------------------------------------------------------------ zdarzenia
def snieg(f, ziarno, wielkosc, dl, db, pan=0.0): e(f, "~snieg:%d:%.1f:%.2f" % (ziarno, wielkosc, dl), db, pan=pan, bije=False)


def rekawica(f, i):  # piłka zrywa rękawicę: stuk i skóra na początku klatki, rzep dopiero po samogłosce „HUSS!”, na końcu świst obok kamery
    pan = (-0.5, 0.5)[i % 2] * (i < 7); e(f, "~pilka:%d" % (150 + 13 * i), -7 + 0.5 * i, kop=True); e(f, "~bum:%d:0.26" % (62 - i), -6 + 0.4 * i, kop=True, gora=260); e(f, "kopniecie", -8 + 0.4 * i, dl=0.06, wy=0.04, cieplo=0.8, kop=True)
    e(f + 2.6, "~rzep:0.10:%d" % i, 1 + 0.3 * i, pan=pan, bije=False); swist(f + 4.6, -2 + 0.3 * i, 0.15, 3600, pan)


def lista():
    # 0–96 mróz i małe łapki (te same co w odcinku 1), potem ciężkie kroki zza kamery i cała ekipa
    for i in range(8): snieg(6 * i, i + 1, 1.0 + 0.15 * (i % 2), 0.16, -8 - (i % 2), 0.06 * (-1) ** i)
    for f, db, pan in ((34, -9, -0.45), (41, -3, 0.45)): snieg(f, f, 3.4, 0.34, db, pan); e(f, "krok", db - 1, tempo=0.5, cieplo=1.0, pan=pan * 0.5); e(f, "~bum:52:0.4", db)
    narasta(48, 0.3, -13); cios(48, 5); [cios(f, 3) for f in (60, 72, 84)]; e(48, "lod_wiatr", -13, dl=0.8, wy=0.4)
    for i, f in enumerate((48, 60, 72, 84)): e(f, "krok", -4, tempo=0.5, cieplo=1.0); [snieg(f + g, 80 + 4 * i + j, w, 0.2 + 0.05 * w, -4 - j, pan) for j, (g, w, pan) in enumerate(((0, 4, 0), (0.8, 2.6, -0.5), (1.7, 2.2, 0.5), (2.5, 1.2, 0.15)))]
    # 96–180 ciemność, oczy, reflektory; osiem rękawic jak pawi ogon; przytulony tata
    e(96, "~dudnienie:0.74:6", -6, wy=0.01); e(96, "skala_klap", -10, dl=0.3, tempo=0.7, sala=0.4)
    for i in range(6): e(106 + 2 * i, "~tik:%d" % (1500 * 2 ** (i / 6)), -5 + 0.6 * i, pan=0.4 * (-1) ** i, sala=0.25, bije=False)
    cios(120, 6, db=-1); e(120, "skala_klap", -5, dl=0.25, tempo=1.35); e(120, "wstawka_znak", -8); e(120, "supernowa", -10, dl=0.7, wy=0.5); e(120.6, "~wachlarz:8:0.24", -1, bije=False)
    cios(132, 3); e(132, "~dzwon:57:0.8", -9, sala=0.2); e(132, "wstawka_znak", -12); swist(156, -14, 0.24); e(156, "~pisk:0.18", -3, bije=False); e(165, "~dzwon:100:0.3", -10, sala=0.2)
    # 180–216 plansza: kołatki i okrzyk z teatru kabuki
    narasta(180, 0.3, -12); cios(180, 5); e(180, "wstawka_znak", -6); e(180, "katana", -9, dl=0.5); e(180, "@../../film_anime/glosy_podejscia/kabs/001:0.92:0.97:0.1", -7, od=0.02, dl=0.36, pan=0.35, sala=0.45); e(180, "~drewno:1150", -5, sala=0.5); e(207, "~drewno:1150", -10, sala=0.5); e(211, "~drewno:1150", -6, sala=0.5)
    # 216–264 goryl kopie z całej siły, a ona łapie jedną rękawicą
    for i, f in enumerate((216, 222, 228)): e(f, "krok", 1, tempo=0.5, cieplo=1.0); snieg(f, 100 + i, 4, 0.3, -4); e(f, "~bum:48:0.45", -4)
    e(231, "~zamach:0.10", -6, bije=False); e(234, "kopniecie", 0, cieplo=1.0); cios(234, 6); e(234, "lapa_kometa", -4, dl=0.2, wy=0.004); e(234, "supernowa", -4, dl=0.2, wy=0.004); e(234.5, "sonic_przelot", -5, dl=0.18, wy=0.004); e(234, "lawa", -10, dl=0.2, wy=0.004)
    e(240, "~klaps:9", -4, dl=0.03, wy=0.01, bije=False); e(240, "syn_tok", -7, dl=0.025)
    e(247, "~zip:0.26", -4, bije=False); e(254.6, "syn_fwump", -13, dl=0.2, gora=1800); e(254, "~skrzyp:3:420:0.34", -4, pan=0.3, sala=0.2); e(260, "~skrzyp:4:370:0.26", -8, pan=0.3, sala=0.2)
    # 264–300 gołąb w ostrogach, notatnik, zip w pół słowa, plask i świerszcz
    for f in (264, 270): e(f, "krok", -3, tempo=0.8, cieplo=0.5); e(f, "~drewno:%d" % (690, 760)[f > 264], -7, dl=0.12, sala=0.15); e(f, "syn_ostroga", -12, dl=0.3)
    e(273, "syn_furkot", -9, dl=0.13, tempo=1.3); cios(274, 2); e(274, "gra_otwarcie", -4, dl=0.33, wy=0.004); e(274, "gra_o_swiatlo", -7, dl=0.33, wy=0.004); e(275, "syn_dzyn", -9, tempo=1.4, dl=0.29, wy=0.004)
    e(284, "~zip:0.17", -2, bije=False); e(292, "gra_o_plask", -13, dl=0.2, gora=1800); snieg(292, 120, 1.4, 0.22, -10); e(295, "~swierszcz:0.16", -27, pan=0.5, bije=False)
    # 300–360 Fiolet: czerwony, niebieski, razem, cisza, strzał; w 354 zapalają się wszystkie oczy
    e(302, "gra_o_zapala", -3, pan=-0.4); e(302, "nitka_swieci", -17, od=0.22, dl=0.5, pan=-0.5, sala=0.3); e(313, "syn_dzyn", -9, pan=0.4, dl=0.36, wy=0.05); e(313, "nitka_swieci", -16, od=0.22, dl=0.3, tempo=1.26, pan=0.5)
    cios(318, 3); e(318, "syn_moc", -8, dl=0.2, wy=0.01); narasta(324, 0.45, -8, 3.0); e(333.3, "~zamach:0.085", -8, bije=False)
    cios(336, 6); e(336, "kopniecie", -1, cieplo=1.0); e(336, "supernowa", -3, dl=0.6, wy=0.03); e(336, "lapa_uderzenie", -4, dl=0.6, wy=0.05); e(336, "sonic_pekniecie", -6, dl=0.6, wy=0.05); e(337, "grom_piorun", -8, dl=0.56, wy=0.05)
    e(354, "syn_dzyn", -5, tempo=1.3); e(354, "~dzwon:98:0.6", -8, sala=0.3); [e(354 + 0.6 * i, "~tik:%d" % (1900 * 2 ** (i / 7)), -8, pan=0.4 * (-1) ** i, bije=False) for i in range(6)]; e(357, "~zip:0.10", -13, bije=False)
    # 360–432 druty co 2 klatki (pod spodem drobniejsze: osiem rękawic), sweter, zdjęcia, zapadający się świat kotka
    for i in range(13): e(360 + 2 * i, "~igla:%d" % (2500, 3050)[i % 2], -7 + 0.3 * i, pan=0.45 * (-1) ** (i + 1), bije=False); i < 12 and e(361 + 2 * i, "~igla:%d" % (3500, 3900)[i % 2], -11 + 0.3 * i, pan=0.7 * (-1) ** i, bije=False)
    cios(384, 2); e(384, "gra_peka", -6, dl=0.6); e(384, "wstawka_nazwa", -8, dl=0.6, wy=0.3)
    for f, pan in ((390, 0.35), (400, 0.3)): e(f, "~migawka", 2, pan=pan, bije=False)
    cios(408, 3, db=-1); e(408, "syn_bonk", -13); e(420, "~zip:0.19", -2, bije=False); e(427, "~skrzyp:5:410:0.16", -16, pan=-0.2)
    # 432–504 trzy kokony skrzypią, maleńkie kroki, podmuch i szalik
    e(433, "~swist:1.0:750", -13, bije=False); [e(f, "~skrzyp:%d:%d:0.32" % (f, hz), db, pan=pan, sala=0.3, bije=False) for f, hz, pan, db in ((434, 430, -0.5, -12), (442, 360, 0.05, -7), (449, 510, 0.5, -6))]
    for f, db in ((444, -14), (450, -12), (456, -11), (462, -6)): snieg(f, f, 1.1 if f < 462 else 1.7, 0.16 if f < 462 else 0.22, db, -0.2)
    cios(468, 3); swist(470, -4, 0.8, 2600); e(468, "lod_wiatr", -8, dl=0.9, wy=0.4); e(468.5, "syn_furkot", -7, dl=0.8, tempo=0.8, cieplo=0.4); narasta(504, 0.25, -14)
    # 504–592 KICK POWER 2; wszystko małe i suche, „pof”, cisza, motylek i jedno „ting”
    e(504, "~sprezyna:230:0.20", -11, bije=False); e(506, "syn_plim", -8); e(506, "syn_blip", -16); cios(506, 1, db=-3)
    for i in range(4): e(530 + 2 * i, "krok", -17, tempo=1.7 + 0.05 * i, dl=0.06, dol=400); snieg(530 + 2 * i, 20 + i, 1, 0.08, -12)
    e(540, "~pof:0.14", -12, bije=False); [e(543 + 2 * i, "odbicie", -22 - 2 * i, tempo=1.7 + 0.1 * i, dl=0.05, dol=200) for i in range(4)]; e(553, "pop", -31, tempo=1.9, dl=0.05, kop=True)
    for i, f in enumerate((558, 562, 566)): e(f, "~skrzydlo:0.13:0.4", -19 + i, pan=0.1 * (-1) ** i, bije=False)
    e(570, "br_dzwonek", -14, tempo=1.25, sala=0.4); e(580, "~papier:0.17:7", -25, bije=False)
    # 592–744 łańcuch: machnięcie z bliska, jeden płatek, kichnięcie, łąka, domino z lewej w prawo, fala, wulkan, kosmos z kapibarą, ściana skrzydeł
    e(591, "~skrzydlo:0.36:1.0", -3, sala=0.35, bije=False); e(603, "syn_dzyn", -27, tempo=1.9, sala=0.5); e(614, "syn_plim", -20, tempo=1.5, dl=0.3); e(618, "gra_o_niuch", -15, tempo=1.6); e(621, "gra_o_niuch", -13, tempo=1.9)
    for i, (f, _) in enumerate(S.LICZNIK): i and e(f, "gra_tap_stuk", -17 + 0.65 * i, tempo=2 ** ((i - 8) / 12), bije=True)  # licznik
    cios(624, 2); e(624, "~swist:0.45:2400", -6, bije=False); e(624.5, "gra_o_chuch", -6, dl=0.4); snieg(625, 140, 3, 0.4, -9)
    swist(638, -4, 0.7, 2200); e(636, "syn_furkot", -11, dl=0.5); e(637, "~trzepot:2:9:0.55", -11, bije=False); e(642, "~kaczka", -9, pan=0.4, bije=False); e(646, "~trzepot:3:14:0.45", -11, bije=False)
    for i, f in enumerate((654, 658, 662, 666)): pan = -0.5 + 0.3 * i; cios(f, 2 + i, pan); e(f, "skala_klap", 1 + i, tempo=1.2 - 0.12 * i, dl=0.4, pan=pan); e(f, "gra_o_kamienie", -8 + i, pan=pan)
    swist(671, -7, 0.35, 1800); cios(672, 4); e(672, "~fala:0.72", -1, bije=False); e(672, "skala_rozpad", -12, dl=0.4, wy=0.2)
    cios(690, 6, db=-1); e(690, "lawa", -6, dl=0.42, wy=0.05); e(690, "gra_o_meteor", -5, dl=0.4, wy=0.05); e(690, "supernowa", -5, dl=0.42, wy=0.05); e(690.5, "grom_piorun", -9, dl=0.38, wy=0.05)
    e(702, "syn_fwump", -10, dl=0.4); e(702, "~kosmos:0.62", -9, bije=False); [e(f, "pop", db, tempo=k, dl=0.12, pan=0.45) for f, db, k in ((706, 0, 0.75), (710, 0, 0.95), (714, 1, 0.8), (718, 1, 1.0))]; narasta(720, 0.42, -7, 3.0)
    cios(720, 6); e(720, "grom_piorun", -7, dl=0.8, wy=0.1); [e(f, "~skrzydlo:0.50:2.6", -3, bije=False) for f in (719, 727, 735)]; [e(f, "~dudnienie:0.36:7", -8) for f in (720, 723, 726, 729)]; cios(726, 4); e(726, "wstawka_znak", -3); e(726, "~dzwon:52:0.8", -6); narasta(744, 0.4, -6, 3.0)
    # 744–768 śmiech więdnie, mrugnięcie, osiem źrenic
    e(752, "~mrug:1600", -3, bije=False, sala=0.2); [e(754 + i, "~tik:%d" % (1250 * 2 ** (i / 7)), -1 - 5 * (i > 3), pan=0.5 * (-1) ** i, bije=False, sala=0.15) for i in range(8)]
    # 768–816 olbrzym: mruczy jak bardzo duży kot; oczy na skrzydłach, cztery znaki, największy huk filmu
    cios(768, 5); e(768, "lapa_ryk_c", -6, tempo=0.45, dl=1.6, wy=0.3, cieplo=0.8); e(767.5, "~skrzydlo:0.80:3.2", -4, bije=False); e(774, "wstawka_oczy", -5); e(774, "gra_o_zapala", -9, tempo=0.8); e(774, "syn_dzyn", -10, tempo=0.7)
    for i in range(4): e(780 + i, "~drewno:%d" % (900, 1010, 1150, 1400)[i], 1 + i, pan=(-0.4, 0.4, -0.2, 0.2)[i], sala=0.4)
    cios(783, 4); e(783, "wstawka_znak", -6); e(784, "grom_prad", -14, dl=0.24, we=0.1, wy=0.01); e(784, "~skrzydlo:0.24:3.0", -6, bije=False); narasta(791.6, 0.3, -5, 3.0)
    cios(792, 6); e(792, "~trzask:0.5", -2, pan=0.3); e(792, "kopniecie", 1, cieplo=0.5); e(792, "supernowa", 0, dl=0.7, wy=0.5); e(792, "lapa_uderzenie", 0, dl=0.7, wy=0.5); e(792, "sonic_pekniecie", -1, dl=0.6, wy=0.4); e(792, "gra_naj_smoki_wybuch", -2, dl=0.7, wy=0.5); e(793, "grom_piorun", -3, dl=0.5, wy=0.3)
    e(792, "~skrzydlo:0.70:3.0", -2, bije=False); e(795, "~trzepot:5:18:0.7", -14, bije=False); e(805, "sonic_przelot", -7, od=0.05, dl=0.34, wy=0.02)
    for i, f in enumerate(S.REKAWICE): rekawica(f, i)
    e(858, "br_uderzenie", -7, cieplo=0.8)
    # 864–888 sieć jak guma, bezruch i jedna nitka
    cios(864, 4); e(864, "siatka", -5); e(864, "~guma:0.40", -3, wy=0.003, bije=False); [e(f, "~skrzyp:%d:%d:0.11" % (f, 520 + 110 * i), 6 + i, pan=(-0.4, -0.1, 0.1, 0.4)[i], bije=False) for i, f in enumerate((864, 867, 870, 873))]
    e(883, "~nitka", -16, kop=True, bije=False)
    # 888–948 gol; kokony się rozplatają; ją zawija jej własna nitka, coraz szybciej; bęc; kotek widzi kłębek
    cios(888, 6, db=1); e(888, "~rozdarcie:0.42:1", -1, bije=False); e(888, "gra_naj_smoki_wybuch", -2, cieplo=0.6); e(888, "supernowa", -1, dl=0.7, wy=0.5); e(888, "siatka", -6); e(888, "~skrzydlo:0.70:3.0", -4, bije=False); swist(894, -6, 0.7, 4200)
    e(890, "tlum_ryk", -5, dl=1.4, wy=0.9); e(888, "gra_trybuny_gol", -9, dl=1.3, wy=0.9); [e(890 + 2 * i, "~zip:0.28", 5, wspak=True, pan=pan, bije=False) for i, pan in enumerate((-0.6, 0.1, 0.6))]; e(890, "~trzepot:6:22:1.1", -15, bije=False)
    for i, f in enumerate((912, 915, 918, 920.5, 922.5, 924.5, 926, 927.3, 928.5)): e(f, "~zip:%.2f" % (0.11 - 0.006 * i), 2 + 0.3 * i, tempo=1 + 0.05 * i, pan=0.6 * (-1) ** i, bije=False)
    e(920, "syn_fiu", -5, slizg=(1.4, 0.65), dl=0.42, wy=0.01); cios(930, 3); e(930, "gra_o_plask", -2, tempo=0.7, dl=0.5, cieplo=0.8); snieg(930, 150, 3, 0.5, -4); e(931, "lawina_sniezna", -15, dl=0.4, wy=0.3)
    e(936, "syn_dzyn", -6, tempo=1.6); e(936, "~dzwon:98:0.5", -11, sala=0.3); e(942, "~sprezyna:330:0.24", -8, bije=False); e(947, "gra_o_plask", -13, dl=0.12, gora=2200)
    # 948–1044 motyle niosą kapsułę; tata: płaszcz, błysk korony, łzy jak fontanny, bieg, przytulenie, zjeżdżająca korona
    e(948, "~trzepot:7:7:0.60", -18, bije=False); e(960, "gra_rysa", -11); e(962, "gra_rysa", -9, tempo=1.3); e(964, "gra_peka", -8, dl=0.6); e(964, "plecak", -16, dl=0.5, wy=0.3); e(964, "gra_o_swiatlo", -13, tempo=1.2, sala=0.4)
    cios(972, 3, db=-4); e(972, "krok", -7, tempo=0.6, cieplo=1.0); e(973, "syn_furkot", -14, dl=0.4, tempo=0.8); e(977, "syn_dzyn", -7, tempo=1.5, sala=0.3); e(977, "~dzwon:93:0.8", -13, sala=0.3)
    e(984, "~fontanna:0.44", -9, bije=False); [e(f, "krok", -5, tempo=1.3, dl=0.08) for f in (986, 989, 992)]; [snieg(f, f, 1.5, 0.12, -4, 0.2 * (-1) ** f) for f in (986, 989, 992)]
    e(996, "syn_fwump", -12, dl=0.3, gora=1500); e(996, "syn_klap", -8, gora=600, dl=0.12); e(996.5, "~pisk:0.20", -14, bije=False); [e(f, "pop", -15, tempo=1.3 + 0.12 * i, dl=0.1, pan=0.3 * (-1) ** i) for i, f in enumerate((999, 1003, 1006))]
    e(1014, "syn_tok", -8); e(1014, "~dzwon:88:1.2", -13, sala=0.4); e(1020, "syn_fiu", -15, slizg=(1.25, 0.6), dl=0.26); e(1026, "syn_tok", -16, tempo=0.8)
    # 1044–1140 wszyscy, tytuł, swetry, obrażone osiem rąk
    narasta(1044, 0.25, -11); cios(1044, 5); e(1044, "~trzask:0.35", -6, pan=-0.3); e(1044, "wstawka_znak", -9); e(1044, "gra_peka", -4); [e(1046 + 2 * i, "pop", 1, tempo=0.8 + 0.1 * i, pan=0.6 * (-1) ** i) for i in range(5)]; e(1044, "tlum_ryk", -11, dl=1.5, wy=0.5); e(1045, "syn_koty_gol", -10, dl=1.4, wy=0.5); e(1044, "~trzepot:8:22:1.2", -13, bije=False)
    cios(1056, 5); e(1056, "wstawka_znak", -7); e(1056, "br_uderzenie", -7, cieplo=0.8); cios(1068, 4); e(1068, "wstawka_znak", -10); e(1068, "wstawka_nazwa", -6, dl=0.8, wy=0.4); e(1071, "~trzask:0.18", -12)
    for i in range(3): e(1092 + 12 * i, "~dzwon:%d:0.6" % (91, 95, 98)[i], -13, sala=0.3); e(1092 + 12 * i, "pop", -8, tempo=1.1 + 0.1 * i, dl=0.15)
    for i, f in enumerate(range(1094, 1114, 3)): e(f, "~igla:%d" % (2500, 3050)[i % 2], -10, pan=0.5 * (-1) ** (i + 1), bije=False)
    e(1127.5, "syn_furkot", -12, dl=0.15, tempo=1.4); [e(1128 + 0.8 * j, "~klaps:%d" % (20 + j), -1 - j, dl=0.05, tempo=1.2, pan=0.4 * (-1) ** j, bije=False) for j in range(4)]
    # 1140–1200 koperta, zaproszenie, cztery znaki zapytania; od 1182 te same kroki co w klatce 0, szalik z napisem i trzy pociągnięcia pędzla
    e(1140.3, "~papier:0.13:5", -15, bije=False); e(1144, "syn_tok", -5); e(1144, "~klaps:12", -10, dl=0.04, bije=False); e(1144, "pop", -13, dl=0.1); e(1148.5, "~papier:0.12:6", -14, bije=False)
    cios(1152, 3); e(1152, "wstawka_znak", -7); e(1152, "tlum_szum", -13, dl=1.0, we=0.1, wy=0.6); cios(1158, 2)
    for i, f in enumerate((1164, 1168, 1172, 1176)): e(f, "syn_blip", -15 + i, tempo=1 + 0.12 * i); e(f, "~dzwon:%d:0.9" % (81, 86, 88, 89)[i], -13, sala=0.4)
    for i in range(3): snieg(1182 + 6 * i, 6 + i, 1.0 + 0.15 * ((i + 5) % 2), 0.16, -8 - ((i + 5) % 2), 0.06 * (-1) ** (i + 5))
    swist(1185, -17, 0.24, 2200, -0.3); [e(f, "~papier:0.07:%d" % f, -14, bije=False, pan=-0.3) for f in (1184, 1186, 1188)]; swist(1195, -18, 0.2, 2600, 0.4)


# ------------------------------------------------------------------ poziomy
USTAP = dict(g01=2, g02=6, g03=5, g04=1, g05=3, g06=2, g07=4, g08=2, g09=4, g10=4, g11=0, g12=3, g13=5, g14=3, g15=0, g16=3, g17=5, g18=2, g19=4, g21=3, g22=2, g23=5, g24=5, g25=6, g26=0, g27=8, smiech3=0, hyc=4, are=2, szloch=2)  # o ile dB muzyka ustępuje pod kwestią
PASMO = dict(g01=1, g02=5, g03=4, g04=1, g05=3, g06=2, g07=2, g08=2, g09=3, g10=4, g12=4, g13=3, g14=4, g16=2, g17=5, g19=3, g21=2, g23=5, g24=4, g25=5, g27=7, hyc=4)  # o ile dB jeszcze w samym paśmie mowy, w muzyce i w efektach
GLOS = dict(g02=2, g03=1, g07=2.5, g11=3, g12=1, g14=1.5, g17=2.5, g19=1.5, g25=2, g27=2, hyc=5, kichniecie=3, kokon_goryl=1, kokon_golab=3, kokon_kotek=4, szloch=4, ziewa=5)  # o ile dB głośniej sama kwestia
RUCH = dict(samotny=3, ekipa=1, gniazdo=0, tytul2=0, goryl2=1, golab2=0, wloczka=0, sam=1, pof=0, lancuch=0, oczy8=0, burza2=1, gol2=2, tata2=1, wszyscy2=1, kawaii2=0, turniej=0)  # muzyka scena po scenie
CISZE = ((118.3, 119.97, 0.0), (240.6, 246.95, 0.0), (324.0, 331.0, 0.0), (550.9, 556.5, 0.0), (585.9, 591.4, 0.0), (876.05, 887.97, 0.0))  # od, do, ile zostaje z muzyki i efektów (dźwięki z kop=True zostają)
CISZE_GLOSU = ((118.3, 119.97, 0.0), (240.0, 246.95, 0.0), (324.0, 327.9, 0.0), (550.0, 556.5, 0.0), (585.0, 591.9, 0.0), (876.05, 887.97, 0.0))
HUSS_DB = -1.5  # cała ścieżka okrzyków


def skladaj(kopy=False):
    ef = np.zeros((N, 2)); W.LISTA.clear(); lista()
    for x in W.LISTA:
        if x.get("kop", False) != kopy: continue
        a, przed = PROMO.dzwiek(x); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); a = a[:max(0, N - p)]; ef[p:p + len(a)] += a
    return ef


def ugiecie():  # muzyka i efekty uginają się na „h” i samogłoskę każdego „HUSS!”; na drugą połowę odpowiada orkiestra
    t = np.arange(S.N * 8) / 8; g = np.zeros(len(t))
    for i, f in enumerate(S.REKAWICE): g = np.maximum(g, 12 * np.clip(np.minimum((t - f + 1.6) / 0.8, (f + (3.4 if i < 7 else 5.5) - t) / 1.0), 0, 1)); g = np.maximum(g, 5 * np.clip(np.minimum((t - f + 1.6) / 0.8, (f + 6.5 - t) / 1.0), 0, 1))
    return t, g


def przewagi(hu, tlo, gl):
    h, t = W.pasmo(hu), W.pasmo(tlo); db = lambda x, a, b: 10 * math.log10((x[P(a):P(b)] ** 2).mean() + 1e-12)
    print("  HUSS! ponad muzyką i efektami w 300–4000 Hz (3 klatki / 6 klatek):", "  ".join("%d: %+.1f / %+.1f" % (f, db(h, f, f + 3) - db(t, f, f + 3), db(h, f, f + 6) - db(t, f, f + 6)) for f in S.REKAWICE))


def main(gdzie=""):
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); wczytaj = lambda n: np.load(os.path.join(D, n)).astype(np.float64); czas = np.arange(N) / R * KL
    gl = W.uciszaj(wczytaj("glosy_surowe.npy"), CISZE_GLOSU); hu = wczytaj("huss_surowe.npy") * 10 ** (HUSS_DB / 20); mu = W.uciszaj(wczytaj("muzyka_surowa.npy"), CISZE); ef = W.uciszaj(skladaj(), CISZE)
    t, g = W.okna(GLOS, 1, 1, 2); gl *= 10 ** (np.interp(czas, t, g) / 20)[:, None]; mu *= 0.34 * W.ustepuje(1.0, USTAP) * W.krzywa([x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH[k]), (s["do"] - (0.5 if k != "turniej" else 42), RUCH[k]))] + [(1182, RUCH["samotny"])]); ef *= 0.42 * W.ustepuje(0.5, USTAP)
    ef = garb(ef, 2600, 3) - 0.5 * sosfiltfilt(butter(2, 75, "low", fs=R, output="sos"), ef, axis=0)  # telefon nie gra najniższego dołu, a zabiera on miejsce reszcie
    mu, ef = (W.wneka(W.wneka(x, *W.okna(PASMO)), *ugiecie(), 250, 11000) for x in (mu, ef)); ef = ef + 0.42 * skladaj(True); przewagi(hu, mu + ef, gl); gl = gl + hu
    s = gl + mu + ef; s = sosfilt(butter(2, 30, "high", fs=R, output="sos"), s, axis=0); wzm = 1.0
    for _ in range(6):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * wzm; kol = 0.55; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = W.ogranicz(x); L = W.lufs(y); wzm *= 10 ** ((-12 - L) / 20)
    wavfile.write(os.path.join(D, gdzie, OD.NAZWA + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("%s.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, dźwięków %d, wzmocnienie %.1f dB, ogranicznik najwyżej %.1f dB" % (OD.NAZWA, len(y) / R, W.lufs(y), W.szczyt(y), len(W.LISTA), 20 * math.log10(wzm), 20 * math.log10(w.min())))
    d = lambda x, a, b: 10 * math.log10((x[P(a):P(b)] ** 2).mean() + 1e-9)
    for k, sc in S.SCENY.items(): print("  %-9s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, *(d(x, sc["od"], sc["do"]) for x in (y, mu * wzm, ef * wzm, gl * wzm))))
    print("  cisze:", "  ".join("%d–%d: %.0f dB" % (a, b, d(y, a, b)) for a, b, _ in S.CISZA))


if __name__ == "__main__":
    main(*sys.argv[1:2])
