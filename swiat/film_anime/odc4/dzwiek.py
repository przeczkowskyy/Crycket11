# -*- coding: utf-8 -*-
"""Ścieżka odcinka 4: stadion, szatnia, śnieg, efekty co do klatki i miks z muzyką oraz głosami.
PYTHONUTF8=1 python -B swiat/film_anime/odc4/dzwiek.py        → robocze/film_anime4/dzwiek/film_anime4.wav (48 kHz, stereo, tyle klatek, co w scenariuszu), muzyka.wav, glosy.wav, efekty.wav i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/odc4/dzwiek.py proba  → to samo do podfolderu dzwiek/proba/, żeby porównać z gotowym plikiem
Najpierw glosy.py i muzyka.py. Wszystkie chwile biorą się ze scenariusza i z chwile.py (głos i liczby ze scen), więc po zmianie czasu wystarczy uruchomić to jeszcze raz.
„Pof” to dźwięk Dwójki z gry (gra_dw_pof). Za każdym razem ta sama próbka, tak samo głośno i osobną ścieżką, której nic nie ścisza: po nim poznaje się, że to zawsze ten sam jeden krok.
Buczek 0:1 to buczek z odcinka 3; GOL3 to „ping”, jego rozwiązanie w dur. Syntezy z odcinków 2 i 3 są wczytane, nie skopiowane."""
import functools, importlib.util, math, os, sys, types, zlib
os.environ.update(ODC="4", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduły z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402


def _wczytaj(nazwa, *p): q = importlib.util.spec_from_file_location(nazwa, os.path.join(*p)); m = importlib.util.module_from_spec(q); q.loader.exec_module(m); os.environ["ODC"] = "4"; return m


C = _wczytaj("chwile_odc4", TU, "chwile.py"); _plan = sys.modules.pop("plan", None); D3 = _wczytaj("dzwiek_odc3", OD.WSP, "odc3", "dzwiek.py"); sys.modules["plan"] = _plan  # film promocyjny ma własny plan.py
import numpy as np  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.signal import butter, sosfilt, sosfiltfilt  # noqa: E402
W, O2, PROMO, garb = D3.W, D3.O2, D3.PROMO, D3.garb
R, KL, N, P, D = W.R, W.KL, W.N, W.P, W.D
e, cios, swist, narasta, snieg, kroki, buczek, Z, od, do, U = W.e, W.cios, W.swist, W.narasta, D3.snieg, D3.kroki, D3.buczek, D3.Z, D3.od, D3.do, D3.U
_pas, _tony, _trzaski = O2._pas, O2._tony, D3._trzaski
assert D3.S is S and "film_anime4" in D


# ------------------------------------------------------------------ nowe dźwięki, wszystkie liczone
@functools.lru_cache(None)
def nasze(nazwa):  # „~nazwa:liczby” → próbki mono albo None, gdy dźwięk jest z wcześniejszych odcinków
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(zlib.crc32(nazwa.encode())); os_ = lambda dl: (int(dl * R), np.arange(int(dl * R)) / R); szum = lambda n: r.standard_normal(n); jeden = lambda y: y / np.abs(y).max()
    if c[0] == "gwizdek":  # długość, siła 0–1: gwizdek z kulką; słaby zaczyna się od samego powietrza, a na końcu klapnie jak ziewnięcie
        n, t = os_(a[0] + 0.03); x = np.clip(t / a[0], 0, 1); s = 1 - a[1]; kul = np.sin(2 * np.pi * np.cumsum(37 * (1 - 0.4 * s * x)) / R); f = 2900 * (1 - 0.07 * s * np.exp(-t * 25) - 0.20 * s * np.clip((x - 0.5) / 0.5, 0, 1) ** 1.7) * (1 + 0.017 * kul); fa = 2 * np.pi * np.cumsum(f) / R
        y = (np.sin(fa) + 0.55 * np.sin(1.077 * fa + 1) + 0.15 * np.sin(2.01 * fa)) * (0.62 + 0.38 * kul); z = _pas(szum(n), 2200, 6800); y = y / y.std() + (0.25 + 0.75 * s) * z / z.std() * (1 + s * np.exp(-t * 12)); y *= np.minimum(1, t / (0.010 + 0.09 * s)) * np.clip((a[0] - t) / (0.025 + 0.12 * s), 0, 1)
    elif c[0] == "sprzezenie":  # długość: za blisko mikrofonu
        n, t = os_(a[0]); fa = 2 * np.pi * np.cumsum(2150 * (1 + 0.012 * np.sin(2 * np.pi * 9 * t))) / R; y = (np.sin(fa) + 0.25 * np.sin(3 * fa) + 0.2 * np.sin(1.5 * fa)) * (t / a[0]) ** 2 * np.clip((a[0] - t) / 0.006, 0, 1)
    elif c[0] == "klapka":  # ile razy większa, ziarno: blaszka tablicy wyników spada na poprzednią
        m = a[0]; n, t = os_(0.09 + 0.09 * m); b = 1750 / m ** 0.75 * r.uniform(0.94, 1.06); h = lambda t: (t >= 0) * (0.9 * _pas(szum(n), 900 / m ** 0.5, 7500) * np.exp(-np.maximum(t, 0) * 420 / m ** 0.6) + _tony(np.maximum(t, 0), b, ((1, 1, 95 / m ** 0.6), (1.58, 0.7, 130 / m ** 0.6), (2.71, 0.45, 190 / m ** 0.6)))); y = h(t)
        if m > 1.4: y = y + 0.35 * h(t - 0.028 * m ** 0.5) + (0.5 + 0.2 * m) * np.tanh(2 * np.sin(2 * np.pi * np.cumsum(62 + 160 * np.exp(-t * 60)) / R) * np.exp(-t * 26 / m ** 0.3))
    elif c[0] == "kapie":  # Hz: kropla wpada do wiaderka
        n, t = os_(0.34); q = np.maximum(0, t - 0.075); y = np.sin(2 * np.pi * np.cumsum(a[0] * (1 + 1.2 * np.clip(t / 0.05, 0, 1) ** 1.5)) / R) * np.exp(-t * 30) * np.minimum(1, t / 0.002) + 0.4 * (t > 0.075) * np.sin(2 * np.pi * np.cumsum(1.6 * a[0] * (1 + 0.9 * np.clip(q / 0.03, 0, 1))) / R) * np.exp(-q * 45) + 0.25 * _pas(szum(n), 2500, 9000) * np.exp(-t * 520)
    elif c[0] == "miarka":  # ziarno: blokada miarki: „kli-k”
        n, t = os_(0.09); h = lambda t: (t >= 0) * np.exp(-np.maximum(t, 0) * 230) * (np.sin(2 * np.pi * 2650 * t) + 0.7 * np.sin(2 * np.pi * 4310 * t) + 0.35 * np.sin(2 * np.pi * 6900 * t) + 0.8 * _pas(szum(n), 1800, 9000)); y = h(t) + 0.7 * h(t - 0.030)
    elif c[0] == "tik":  # która para oczu: tygrys (pazur), robopies (przekaźnik), ufoludek (szkiełko w górę), jednorożec (dzwoneczek), meduza (kropla); klik wspólny
        n, t = os_(0.30); f, g, zan, *w = ((1650, 1, 62, (1, 1.0), (2.76, 0.6), (4.1, 0.35)), (2350, 1, 48, (1, 1.0), (2, 0.55), (3, 0.5)), (2500, 1.5, 34, (1, 1.0), (2.4, 0.4)), (3300, 1, 17, (1, 1.0), (2.76, 0.6), (5.4, 0.25)), (1500, 1.9, 30, (1, 1.0), (2.2, 0.35)))[int(a[0])]
        fa = 2 * np.pi * np.cumsum(f * (1 + (g - 1) * np.clip(t / 0.035, 0, 1))) / R; y = sum(m * np.sin(k * fa) * np.exp(-t * zan * k ** 0.4) for k, m in w) * np.minimum(1, t / 0.0006) + 1.1 * jeden(_pas(szum(n), 2600, 9500)) * np.exp(-t * 700)
    elif c[0] == "powieka":  # długość: ciężka powieka idzie w górę i staje w połowie: leniwe skrzypnięcie w coraz rzadszych ziarnach
        n, t = os_(a[0]); x = t / a[0]; y = np.zeros(n); f = 0.0
        while f < a[0] - 0.02:
            i = int(f * R); q = t[:n - i]; u = f / a[0]; y[i:] += (0.5 + 0.5 * np.sin(np.pi * u) ** 0.5) * (_tony(q, 640 + 260 * u, ((1, 1, 110), (1.9, 0.6, 150), (3.3, 0.35, 230))) + 0.25 * _pas(szum(n - i), 1500, 6000) * np.exp(-q * 500)); f += 0.011 * (1 + 1.5 * u ** 2) * r.uniform(0.9, 1.1)
        y *= np.minimum(1, t / 0.02) * np.clip((a[0] - t) / 0.02, 0, 1)
    elif c[0] == "tasma":  # długość: taśma wysuwa się z miarki
        n, t = os_(a[0]); x = t / a[0]; y = _pas(szum(n), 2200, 7500) * (0.35 + 0.65 * (np.mod(t * 95, 1) < 0.35)) * np.sin(np.pi * x) ** 0.5
    elif c[0] == "kreda":  # długość, ziarno: jedna kreska na tablicy: stuk i skrobanie
        n, t = os_(a[0]); x = t / a[0]; y = jeden(_pas(szum(n), 1500, 6000) * (0.45 + 0.55 * np.abs(np.sin(2 * np.pi * (85 + 40 * x) * t))) * np.sin(np.pi * x) ** 0.35) + 0.9 * jeden(_pas(szum(n), 300, 3200) * np.exp(-t * 260))
    elif c[0] == "toczy":  # długość, ile stuknięć, zwalnia: 1 jak piłka małego (A.krok), 0 równo: piłka z klocków toczy się po ziemi
        n, t = os_(a[0] + 0.05); x = np.clip(t / a[0], 0, 1); w = 2.3 if a[2] else 1.0; dr = 1 - (1 - x) ** w; v = (1 - x) ** (w - 1) * (t < a[0]); y = 0.5 * jeden(_pas(szum(n), 160, 900)) * v
        for k in range(1, int(a[1]) + 1): i = int(np.searchsorted(dr, k / (a[1] + 0.3))); q = t[:n - i]; y[i:] += max(0.25, v[i]) ** 0.6 * (_tony(q, 520 * (1 + 0.11 * (k * 5 % 3)), ((1, 1, 95), (2.1, 0.5, 150))) + 0.35 * _pas(szum(n - i), 1200, 5000) * np.exp(-q * 330))
    elif c[0] == "ogien":  # długość: płomienie przy nodze
        n, t = os_(a[0]); m = _pas(szum(n), 2, 11, 1); y = _pas(szum(n), 90, 1500) * np.maximum(0.1, 1 + 0.45 * m / m.std()); z = _trzaski(n, 45, r, 900, 6000); y = jeden(y) + 0.45 * jeden(z); y *= np.minimum(1, t / 0.06) * np.minimum(1, (a[0] - t) / 0.01)
    elif c[0] == "slizg":  # długość, ziarno: brzuchem po śniegu
        n, t = os_(a[0]); m = _pas(szum(n), 1, 7, 1); y = jeden(_pas(szum(n), 480, 5200) * np.maximum(0.2, 1 + 0.35 * m / m.std())) + 0.55 * jeden(_pas(szum(n), 70, 320)) + 0.35 * jeden(_trzaski(n, 220, r, 1500, 7000)); y *= np.minimum(1, t / 0.05) * np.minimum(1, (a[0] - t) / min(0.3, 0.4 * a[0])) ** 1.3
    elif c[0] == "puch":  # długość, Hz: kopia lisa rozwiewa się: sam oddech, bez uderzenia, żeby nie udawała „pof”
        n, t = os_(a[0]); x = t / a[0]; y = PROMO._pasma(n, lambda x: a[1] * 2 ** (-1.2 * x), 0.8, int(a[1]) % 97) * np.minimum(1, t / 0.022) * (1 - x) ** 1.7
    elif c[0] == "armata":  # najmocniejsze kopnięcie filmu: skóra piłki, wystrzał w środku pasma (to gra głośniczek telefonu), niski dół i dudniący ogon
        n, t = os_(1.9); y = 0.8 * jeden(_pas(szum(n), 1200, 4500)) * np.exp(-t * 42) + 0.7 * np.tanh(2.6 * np.sin(2 * np.pi * np.cumsum(190 + 420 * np.exp(-t * 50)) / R) * np.exp(-t * 15)) + 1.5 * np.tanh(3 * jeden(_pas(szum(n), 430, 2600)) * np.exp(-t * 7.0))
        y += 0.8 * np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum(46 + 130 * np.exp(-t * 18)) / R) * np.exp(-t * 3.6)) + 0.4 * jeden(_pas(szum(n), 3500, 10000)) * np.exp(-t * 30) + 0.5 * jeden(_pas(szum(n), 110, 900)) * np.exp(-t * 2.2) * np.minimum(1, t / 0.03); y = np.tanh(1.7 * y / np.abs(y).max()) * np.minimum(1, (1.9 - t) / 0.3)
    elif c[0] == "ach":  # długość: trybuny wciągają powietrze
        n, t = os_(a[0]); x = t / a[0]; y = sum(g * jeden(_pas(szum(n), f / 1.25, f * 1.25)) for f, g in ((620, 0.8), (1250, 1), (2700, 0.7), (5200, 0.35))) * x ** 1.4 * np.minimum(1, (1 - x) / 0.06)
    elif c[0] == "fsz":  # który ogon (0–8): ogon strzela w górę, każdy o stopień wyżej (te same nuty co osiem kopii w pierwszej scenie i jedna ponad nimi)
        k = int(a[0]); n, t = os_(0.27); f = 440 * 2 ** (((61, 63, 65, 68, 70, 73, 75, 77, 80)[k] + 12 - 69) / 12); s = szum(n); g = np.minimum(1, t / 0.035) ** 1.5 * np.exp(-np.maximum(0, t - 0.035) * 15)
        y = 0.8 * jeden(_pas(s, 1300 + 140 * k, 5200 + 350 * k)) * g + jeden(sum(_pas(s, f * q / 1.02, f * q * 1.02) / q ** 0.5 for q in (1, 2, 3))) * g ** 0.6
    elif c[0] == "wrota":  # żelazna brama się zatrzaskuje: rygiel i „DONG”
        n, t = os_(1.7); q = np.maximum(0, t - 0.045); u = t >= 0.045; me = _tony(q, 142, ((1, 1, 3.0), (1.58, 0.8, 3.6), (2.24, 0.7, 4.4), (2.92, 0.55, 5.4), (3.86, 0.5, 7), (5.4, 0.4, 9), (7.1, 0.3, 12), (9.7, 0.25, 16)))
        y = 0.45 * jeden(_pas(szum(n), 1500, 7500) * np.exp(-t * 170)) + u * (jeden(me) + 0.9 * jeden(_pas(szum(n), 300, 5200) * np.exp(-q * 55)) + 0.8 * np.tanh(2 * np.sin(2 * np.pi * np.cumsum(52 + 90 * np.exp(-q * 30)) / R)) * np.exp(-q * 6)); y *= np.minimum(1, (1.7 - t) / 0.3)
    elif c[0] == "pole":  # długość: zamknięta tarcza brzęczy akordem Dziewiątki i drży coraz szybciej
        n, t = os_(a[0]); x = t / a[0]; y = sum(g * (np.sin(2 * np.pi * f * t + f) + 0.4 * np.sin(4 * np.pi * f * 1.002 * t) + 0.25 * np.sin(6 * np.pi * f * t)) for f, g in ((138.6, 0.7), (277.2, 1), (415.3, 0.8), (554.4, 0.7), (698.5, 0.5), (1108.7, 0.3))) * (1 + (0.25 + 0.5 * x) * np.sin(2 * np.pi * np.cumsum(7 + 11 * x) / R))
    elif c[0] == "bicz":  # ziarno: ogon trzaska jak z bicza; trzask wypada 45 ms po początku
        n, t = os_(0.2); q = np.maximum(0, t - 0.045); u = t >= 0.045; h = r.uniform(0.85, 1.2); y = 0.45 * (~u) * (t / 0.045) ** 2 * jeden(_pas(szum(n), 1500, 6500)) + u * (jeden(_pas(szum(n), 1100 * h, 8000)) * np.exp(-q * 85) + 0.6 * np.sin(2 * np.pi * 390 * h * q) * np.exp(-q * 45))
    elif c[0] == "szyba":  # tarcza pęka od środka: trzy trzaski i dzwoniące drobiny; krótkie, bo zaraz po nim jest cisza
        n, t = os_(0.17); h = lambda q, k: (q >= 0) * (jeden(_pas(szum(n), 1700, 11000)) * np.exp(-np.maximum(0, q) * 180) + 0.45 * _tony(np.maximum(0, q), 2130 * k, ((1, 1, 45), (1.58, 0.8, 55), (2.25, 0.7, 60), (2.93, 0.5, 70), (3.8, 0.4, 80))) + 0.7 * np.sin(2 * np.pi * 235 * np.maximum(0, q)) * np.exp(-np.maximum(0, q) * 60)); y = h(t, 1) + 0.7 * h(t - 0.021, 1.19) + 0.9 * h(t - 0.052, 0.84); y *= np.minimum(1, (0.17 - t) / 0.04)
    elif c[0] == "szing":  # długość: złoty błysk obiega tarczę dookoła i spotyka się u góry
        n, t = os_(a[0]); x = t / a[0]; y = sum(g * np.sin(2 * np.pi * k * np.cumsum(1480 * 2 ** (0.9 * np.minimum(1, x / 0.6))) / R + k) for k, g in ((1, 1), (1.5, 0.7), (2.02, 0.5), (3.01, 0.35))) * np.minimum(1, x / 0.55) ** 2 * np.minimum(1, (1 - x) / 0.45) ** 1.5 * (1 + 0.3 * np.sin(2 * np.pi * 31 * t))
    elif c[0] == "syk":  # długość: ogień gaśnie: „pssss”
        n, t = os_(a[0]); x = t / a[0]; y = jeden(PROMO._pasma(n, lambda x: 6400 * 2 ** (-1.4 * x), 0.9, 71)) * np.minimum(1, t / 0.010) * (1 - x) ** 1.5 + 0.35 * jeden(_trzaski(n, 90, r, 1500, 7000)) * (1 - x) ** 2
    else: return None
    return y / np.abs(y).max()


_wez = PROMO.wez; SNIEG_DB = {}  # o ile ciszej zagrać wygładzone skrzypnięcie: odtwarzacz wyrównuje szczyty, a nie głośność


@functools.lru_cache(None)
def miekki_snieg(nazwa):  # skrzypnięcie z odcinka 3 bez pojedynczych iglic (w ciszy brzmiały jak trzask na łączeniu): te same ziarna, równiejsze, tak samo głośne
    a = _wez(nazwa); m = np.percentile(np.abs(a), 97) + 1e-9; y = sosfiltfilt(butter(1, 7000, "low", fs=R, output="sos"), 1.6 * m * np.tanh(a / (1.6 * m)), axis=0); s = lambda q: q.std() / np.abs(q).max(); SNIEG_DB[nazwa] = 1.2 * s(a) / s(y); return y


def wez(n):
    if n[0] != "~": return _wez(n)
    if n.startswith("~snieg"): return miekki_snieg(n)
    y = nasze(n); return _wez(n) if y is None else np.repeat(y[:, None], 2, 1)


PROMO.wez = wez


# ------------------------------------------------------------------ tła: każde ma głośność 1, a poziom w czasie dają tabele niżej
@functools.lru_cache(None)
def trybuny():  # dwa nagrania gwaru ułożone w pętle o różnej długości, więc nie słychać, że się powtarzają
    w = np.zeros((N, 2))
    for nazwa, wol, g, pan in (("tlum_szum", 1.0, 1.0, 0.0), ("tlum_szum", 0.83, 0.6, 0.25), ("gra_trybuny_tlo", 0.93, 0.7, -0.2)):
        a = PROMO.wez(nazwa); a = np.stack([np.interp(np.arange(0, len(a) - 1, wol), np.arange(len(a)), a[:, k]) for k in (0, 1)], 1); a = a / a.std(); m = int(0.7 * R); k = np.linspace(0, 1, m)[:, None]; b = a[:-m].copy(); b[:m] = b[:m] * np.sqrt(k) + a[-m:] * np.sqrt(1 - k)
        w += g * np.tile(b, (N // len(b) + 1, 1))[:N] * [1 - pan, 1 + pan]
    return w / w.std()


@functools.lru_cache(None)
def jarzeniowka():  # brzęczenie lampy w szatni: 100 Hz i to, co z niego słychać w telefonie
    t = np.arange(N) / R; r = np.random.default_rng(44); y = sum(g * np.sin(2 * np.pi * 100 * k * t + k) for k, g in ((1, 0.7), (2, 0.5), (3, 0.35), (4, 0.45), (6, 0.5), (8, 0.35), (11, 0.25), (15, 0.18))) * (1 + 0.12 * np.sin(2 * np.pi * 0.7 * t)) + 0.35 * _pas(r.standard_normal(N), 1500, 5200); return np.repeat((y / y.std())[:, None], 2, 1)


# ------------------------------------------------------------------ zdarzenia
POF_DB, POFY = -1.0, []


def pof(f, ile=20):  # mały kopie: piłka toczy się jeden krok, coraz wolniej, i staje. „pof” zawsze ten sam; dłużej może się tylko toczyć
    for x in (dict(plik="gra_dw_pof", db=POF_DB, t=f, sala=0.10), dict(plik="pop", db=POF_DB - 12, t=f, tempo=0.9, dl=0.1), dict(plik="~toczy:%.2f:5:1" % (ile / KL), db=POF_DB - 15, t=f + 1.5)): f0 = x.pop("t"); e(f0, x.pop("plik"), x.pop("db"), bije=False, osobno=True, **x)


def tup(f, db=-14, tempo=1.0, pan=0.0, **o): e(f, "gra_dw_tup", db, tempo=tempo, pan=pan, bije=False, **o)  # stopa małego


def kopia(f, i, db=-10, pan=0.0): e(f, "pop", db, tempo=0.75 + 0.06 * i, pan=pan, bije=False); e(f, "~puch:0.20:%d" % (1100 + 130 * i), db - 3, pan=pan, bije=False)  # lis wyskakuje zza lisa


def lista():
    # otwarcie: wzruszenie ramion, ogony, ośmiu wyskakuje na zmianę z lewej i prawej, palce goryla, pisk mikrofonu, zaspany gwizdek
    s = "otwarcie"; e(max(C.akcenty("g01")[1] + 5, do("g01") - 8), "~tkanina:0.3:1", -24, bije=False); swist(U(s, 2), -15, 0.3, 1500); e(U(s, 2) + 2, "~ogony:3:0.3", -22, bije=False)
    for i in range(8): kopia(Z.kopie + 3 * i, i, -8 + 0.3 * i, 0.5 * (-1) ** i); swist(Z.kopie + 3 * i + 1.5, -17, 0.14, 2000 + 260 * i, 0.4 * (-1) ** i)
    b = min(Z.kopie + 26, U(s, 3) - 6); e(b + 1, "~tkanina:0.22:2", -11, bije=False); e(b + 2, "syn_klap", -12, gora=1600, tempo=0.8, dl=0.12)
    b = U(s, 3); [e(b + k, "~drewno:%d" % (760 + 70 * i), -15, dl=0.06) for i, k in enumerate((3, 5, 7, 9, 11))]; b = max(b + 10, C.akcenty("g03")[1] - 6); e(b, "~tkanina:0.24:3", -18, bije=False); [e(b + 4 + 1.5 * i, "~drewno:%d" % (1130 + 80 * i), -16, dl=0.06) for i in (0, 1)]
    b = U(s, 4); e(b - 1, "~sprzezenie:0.20", -15, bije=False); e(b + 3, "~trzepot:4:7:0.6", -19, bije=False); e(C.akcenty("g04")[1], "tlum_ryk", -13, dl=1.9, wy=0.7, we=0.25, bije=False); e(C.akcenty("g04")[2], "gra_trybuny_hej", -14, dl=0.8, bije=False)
    e(Z.gwizdek + 1, "~gwizdek:%.2f:0.35" % max(0.38, (Z.TYTUL - Z.gwizdek - 9) / KL), -9, bije=False, sala=0.15)
    # plansza: tablica spada w kadr, klapki od lewej, ostatnia się zacina i spada; potem cała plansza jest jedną klapką
    b = Z.TYTUL; cios(b, 4, db=-3); e(b, "~klapka:3:1", -5, bije=False)
    chw = [(8, -0.3), (9, -0.3), (13, -0.3), (13, 0.3)] + [(3 + 0.8 * i + 3 * k, -0.4 + 0.11 * i) for i in range(8) for k in (1, 2, 3)] + [(6 + 1.4 * i + 3 * k, -0.3 + 0.15 * i) for i in range(5) for k in ((1, 2, 3) if i < 4 else (1, 2))]
    [e(b + k, "~klapka:%.1f:%d" % (1 + 0.15 * (i % 3), i), -14 + 2 * (i % 2), pan=p, bije=False) for i, (k, p) in enumerate(sorted(chw))]; e(b + 17.6, "~skrzyp:31:520:0.22", -17, bije=False, pan=0.3); e(C.PUSC - 4, "~skrzyp:32:610:0.12", -15, bije=False, pan=0.3)
    e(C.PUSC, "~klapka:2.4:7", 3, bije=False, sala=0.25, pan=0.15); e(C.PUSC, "~drewno:640", -2, sala=0.2); cios(C.PUSC, 3, db=-2)
    s = "mecz1"; b = U(s, 1); swist(b + 2.5, -8, 0.20, 1000); e(b + 4, "~klapka:6:2", -1, bije=False, sala=0.25); cios(b + 4, 4, db=-3)
    # podania „tok, tok, tok”; Lady Eight spada na nici i osiem rękawic zamyka się na piłce
    for k in range(1, 6): p = 0.38 * (-1) ** k; e(Z.podania + 9 * k, "~pilka:%d" % (168 + 7 * k), -2, pan=p); e(Z.podania + 9 * k, "syn_tok", -8, tempo=0.9 + 0.04 * k, dl=0.1, pan=p); swist(Z.podania + 9 * k + 4.5, -25, 0.22, 1700)
    b = U(s, 2) - 9; e(b, "~pilka:215", -4); e(b, "kopniecie", -10, dl=0.08); swist(b + 5, -14, 0.34, 2300); b = Z.lapie; e(b - 5, "syn_fiu", -13, slizg=(1.7, 0.8), dl=0.28)
    for i in range(8): e(b + 1.5 + 0.55 * i, "~klaps:%d" % (100 + i), -8 + 0.3 * i, tempo=0.85, dl=0.09, pan=0.45 * (-1) ** i, bije=False)
    e(b + 5, "syn_rekawice", -9, dl=0.5); cios(b + 5, 3, db=-4); e(b + 7, "~sprezyna:230:0.40", -17, bije=False); e(b + 12, "tlum_klaszcze", -18, dl=1.6, we=0.3, wy=0.6, bije=False)
    # sędzia: krótki gwizdek i kartki ×1 … ×8, ostatnia czerwona i ciężka
    e(Z.reka, "~gwizdek:0.13:0.75", -10, bije=False, sala=0.15)
    for i, f in enumerate(C.reczki()): e(f, "syn_karta", -5 + 0.4 * i, tempo=0.85 + 0.05 * i, pan=0.12 * (-1) ** i, bije=False); e(f, "~klaps:%d" % (120 + i), -8 + 0.5 * i, dl=0.07, bije=False); i < 7 and e(f + 1, "~tkanina:0.14:%d" % (20 + i), -21, bije=False)
    b = C.reczki()[-1]; e(b, "~stempel:1.3", -5, bije=True); cios(b, 3, db=-3)
    # goryl w galopie na kamerę i skok nad nią; lisy się kłaniają
    a = U(s, 4)
    for i in range(1, 5): f = a + 8.4 * i; f < C.SKOK - 2 and (e(f, "krok", -9 + 1.0 * i, tempo=0.55, cieplo=1.0, gora=2600), e(f, "~bum:56:0.34", -9 + 1.8 * i), e(f + 1.6, "krok", -14 + 1.0 * i, tempo=0.7, cieplo=0.8, gora=2600))
    b = C.SKOK; cios(b, 4, db=-2); e(b, "br_uderzenie", -9, dl=0.4, wy=0.2); swist(b + 5, -2, 0.55, 1500); e(b + 1, "syn_furkot", -12, dl=0.5, tempo=0.7, cieplo=0.5); e(b - 10, "~ogony:6:0.45", -21, bije=False)
    # pusta bramka: piłka toczy się równo i powoli; buczek z odcinka 3, siatka, klapka
    b, g = Z.strzal1, Z.GOL1; e(b, "~pilka:158", -7, bije=False, sala=0.4, gora=3500); e(b, "~toczy:%.2f:15:0" % ((g - b) / KL), -7, bije=False); [e(od("g10") - 3 + 7 * i, "~suwa:0.16", -20, bije=False, pan=0.3) for i in (0, 1)]
    buczek(g); e(g, "siatka", -12, dl=0.7, wy=0.4, bije=False); e(g + 3, "~klapka:1.7:3", -6, bije=False); e(g + 5, "tlum_ryk", -13, dl=1.7, we=0.15, wy=0.6, bije=False)
    # szansa: trzy susy, „pof”, piłka staje; wiatr, liście, jęk trybun
    a = U(s, 6) + 2 * ((Z.bieg - U(s, 6)) // 2)
    for i in (1, 2, 3): f = a + (Z.POF - 1 - a) * i / 3; i < 3 and (tup(f, -7 + i, 1 + 0.05 * i), e(f, "~snieg:%d:1:0.08" % (400 + i), -16, bije=False))
    swist(U(s, 6) + 2, -20, 0.14, 1500, -0.2); swist(U(s, 6) + 8, -20, 0.14, 1500, 0.2); pof(Z.POF); e(Z.POF + 23, "gra_trybuny_jek", -5, dl=1.7, we=0.05, wy=0.7, bije=False)
    # biała łapa na piłce; gwizdek na przerwę, lis odchodzi z piłką, mały przykłada stopę do miejsca, w którym stanęła
    b = U(s, 7); e(b + 6, "gra_o_tup", -14, tempo=0.85, gora=2200); e(b + 6, "~guma:0.2", -24, bije=False); e(Z.koniec1, "~gwizdek:0.55:0.3", -10, bije=False, sala=0.25)
    [e(Z.koniec1 + 5 + 9 * i, "krok", -22 - 1.5 * i, tempo=1.1, pan=-0.35 - 0.1 * i, gora=2500) for i in range(3)]; [e(Z.koniec1 + 8 + 9 * i, "~pilka:190", -24 - 2 * i, pan=-0.35 - 0.1 * i) for i in range(3)]; tup(U(s, 7) + 2 * ((Z.koniec1 - U(s, 7)) // 2) + 14, -15, 0.95)

    # szatnia: krople w wiaderku; kłótnia na trzeszczącej ławce; notatnik; „pof” z kąta
    s = "szatnia"; [e(f, "~kapie:%d" % (640, 610, 660)[i], -9 + (i == 2) * 2, sala=0.7, bije=False, pan=-0.2) for i, f in enumerate(C.KAPIE)]
    b = od("g14") - 4; e(b, "~skrzyp:41:165:0.26", -12, bije=False, sala=0.3); e(b + 4, "gra_o_tup", -8, cieplo=0.8, sala=0.3); cios(b + 4, 2, db=-5); b = od("g15") - 3; e(b, "~skrzyp:42:300:0.18", -16, bije=False, sala=0.3); e(b + 2, "syn_klap", -14, dl=0.12, sala=0.3)
    b = U(s, 2) + 3; e(b, "~klaps:140", -3, tempo=0.8, bije=False, sala=0.7); e(b, "~drewno:400", -9, sala=0.5); e(b, "~papier:0.14:4", -15, bije=False)
    pof(Z.pof1)
    # trzy „pof”, po każdym, gdy piłka staje, kliknięcie miarki tuż przed „ippo”
    for i, f in enumerate(C.POFY): pof(f); e(f + 10, "~miarka:%d" % (i + 1), -5, bije=False, sala=0.35, pan=0.25); i and e(f - 4, "~suwa:0.18", -23, bije=False, pan=0.2)
    b = C.akcenty("g18")[1]; e(b - 2, "~mrug:1500", -19, bije=False, sala=0.4); e(U(s, 5) - 12, "~tasma:0.34", -20, bije=False, pan=0.2)
    # wszyscy pochylają się nad małym; stopa; pomysł; skrzydła w górę
    b = U(s, 5); e(b + 1, "~tkanina:0.5:12", -18, bije=False); e(b + 3, "~skrzyp:44:150:0.3", -21, bije=False); m = C.przerwa("g19")[1] - 1; [tup(b + 8 + k, -21, 1.15, sala=0.2) for k in (6, 13)]; e(m, "syn_plim", -13, sala=0.3); e(m + 3, "~tkanina:0.2:13", -15, bije=False); tup(m + 9, -12, 1.1, sala=0.2); e(m + 11, "~tkanina:0.4:14", -20, bije=False)
    # kotek wstaje, trzy kroki; stos łap: siedem uderzeń, hop na piłkę i na sam wierzch najmniejsze
    b = od("g20") + 8; e(b, "~skrzyp:43:135:0.3", -16, bije=False, sala=0.3); [e(b + 8 + 9 * i, "krok", -17, tempo=0.9, sala=0.25) for i in range(3) if b + 8 + 9 * i < Z.dlonie4 - 4]
    b = Z.dlonie4
    for i, (kto, hz, db) in enumerate((("kotek", 92, -8), ("goryl", 58, -3), ("dama", 104, -8), ("dama2", 112, -8), ("tata", 70, -5), ("urzednik", 120, -10), ("mama", 98, -9))): f = b + C.LAPY[kto]; e(f, "~klaps:%d" % (150 + i), db - 1, tempo=0.62 + 0.07 * i, dl=0.12, bije=False, sala=0.3, pan=0.3 * (-1) ** i); e(f, "~bum:%d:0.24" % hz, db)
    tup(b + C.LAPY["maly"] - 5, -15, 1.0, sala=0.2); e(b + C.LAPY["maly"], "~klaps:160", -6, tempo=1.45, dl=0.09, bije=False, sala=0.4); e(b + C.LAPY["maly"], "syn_plim", -14, tempo=1.25, sala=0.4)
    # drzwi: zasuwa, zawias, podmuch; małe kroki na próg; pierwszy płatek; dwa brzuchy na śniegu
    b = Z.drzwi; e(b + 1, "wrota_trzask", -9, tempo=1.25, dl=0.6, wy=0.3, sala=0.3); e(b + 2, "~suwa:0.45", -13, bije=False); swist(b + 6, -6, 0.7, 2200); e(b + 3, "lod_wiatr", -9, dl=1.6, we=0.1, wy=0.9, bije=False); [tup(b + 7 + 3 * i, -14 - i, 1.1) for i in range(3)]; e(od("g21") - 3, "~lza", -17, sala=0.3, bije=False); tup(od("g21") + 14, -16, 1.1)
    b = Z.doslizgu
    for k, tem, hz, db, dl in ((1, 1.0, 64, -6, 0.75), (7, 1.35, 88, -10, 0.55)): e(b + k + 9, "~czapa", db, tempo=tem, bije=False); e(b + k + 9, "~bum:%d:0.3" % hz, db); e(b + k + 10, "~slizg:%.2f:%d" % (dl, k), db - 5, bije=False, pan=(0.2, -0.2)[k > 1])

    # śnieg: gwizdek; osiem różnych kroków; ukłon, piłka pod łapą
    s = "snieg"; e(Z.polowa2, "~gwizdek:0.50:0.45", -10, bije=False, sala=0.3); a, b = U(s, 1), U(s, 2)
    for j, (krok, waga, dl, db, pan) in enumerate(((5.6, 1.4, 0.11, -19, -0.4), (6.1, 2.4, 0.16, -16, -0.2), (6.6, 1.8, 0.14, -18, -0.1), (2.7, 0.8, 0.08, -19, 0.0), (4.6, 0.9, 0.09, -21, 0.05), (4.6, 1.4, 0.12, -19, 0.15), (4.4, 1.0, 0.09, -21, 0.25), (11.2, 4.0, 0.26, -10, 0.4))):
        f, i = a + 2 + 0.7 * j, 0
        while f < b - 1: snieg(f, 420 + 20 * j + i, waga * (1 + 0.1 * (i % 2)), dl, db, pan); f += krok; i += 1
    e(od("g23") - 2, "~ogony:3:0.45", -23, bije=False); snieg(Z.strzalK - 7.5, 600, 2.0, 0.11, -11)  # noga wbija się w śnieg i zapada cisza
    # POJEDYNEK, strzał: przed nim cisza, potem najmocniejszy huk filmu i jego echo od trybun; lew wstaje z piłki, trybuny wciągają powietrze, karta strzału
    K, b, c, t, p, g = Z.strzalK, Z.LEW, Z.BRAMA, Z.STARCIE, Z.PEKA, Z.GOL2; e(K, "~armata", 5.0, bije=True); e(K, "kopniecie", -2, cieplo=0.4); e(K, "~pilka:210", 0, bije=False); cios(K, 6, db=-7); [e(K + k, "~armata", db, gora=1700, tempo=0.92, pan=pan, sala=0.5, dl=0.6, wy=0.45, bije=False) for k, db, pan in ((6.5, -12, -0.6), (12, -16, 0.6), (19, -21, -0.4))]
    e(b + 3, "gra_naj_lew_ryk", -4, bije=False, tempo=0.92, sala=0.3); e(b + 4, "lew_ryk", -8, dl=1.2, wy=0.4, bije=False); e(b, "gra_o_zapala", -10, cieplo=0.5); e(K + 2, "~ogien:%.2f" % ((c - K - 1) / KL), -11, bije=False); e(b, "supernowa", -13, dl=1.0, wy=0.5, bije=False); e(b + 1, "~ach:0.80", -12, bije=False, sala=0.4); e(b + 3, "syn_karta", -10, tempo=0.8); e(b + 7, "~klaps:44", -14, tempo=0.7, dl=0.1, bije=False); e(C.GRZMOT - 5, "~ogony:8:0.22", -15, bije=False); e(C.GRZMOT, "~bum:48:0.4", -6); swist(c - 1, -5, 0.34, 2700)
    # obrona: łapa w górę, lew nadlatuje z daleka; dziewięć „fsz” po skali w górę, za każdym wskakuje kopia; tarcza zatrzaskuje się jak wrota i brzęczy
    e(c, "~tkanina:0.22:31", -15, bije=False); e(c, "lew_ryk", -18, od=1.4, dl=(t - c) / KL, we=0.8, gora=800, bije=False); e(c, "~ogien:%.2f" % ((t - c) / KL), -14, gora=1400, we=1.4, bije=False)
    for i, f in enumerate(C.FSZ): e(f - 0.5, "~fsz:%d" % i, (-10 if i < 3 else -5) + 0.5 * i, pan=0.55 * (-1) ** i * (1 - i / 10), sala=0.3, bije=False); i < 8 and kopia(f, i, -15, 0.4 * (-1) ** i)
    f = C.FSZ[-1]; e(f, "~ogony:9:0.30", -11, bije=False, sala=0.3); swist(f + 7, -17, 0.45, 1700); [swist(f + 8 * i, -19, 0.3, 900, 0.2 * (-1) ** i) for i in (1, 2, 3)]
    swist(c + 7, -20, 0.22, 2600, 0.4); e(c + 10 - 0.8, "~wrota", -11, tempo=1.7, dl=0.5, wy=0.3, pan=0.3, bije=False)
    f = C.ZATRZASK; e(f - 1.35, "~wrota", -1, sala=0.35, bije=False); e(f, "wrota_trzask", -6, tempo=0.85, dl=1.0, wy=0.6, sala=0.3); cios(f, 4, db=-3); e(f, "~szing:0.40", -9, bije=False, sala=0.3); e(f + 1, "~pole:%.2f" % ((p - f - 1) / KL), -11, bije=False, we=0.15, wy=0.01)
    # zderzenie: ryk i trzask ogonów na zmianę, coraz gęściej; śnieg spod pięt; pierwsze pęknięcia
    d = (C.CP - t) / 31; k = lambda x: t + x * d; cios(t, 6, db=-4); e(t, "br_zderzenie", -5, dl=0.35, wy=0.25); e(t, "br_napor", -19, dl=(C.CP - t) / KL, we=0.1, wy=0.02, bije=False); e(t, "~slizg:%.2f:31" % ((C.CP - t) / KL), -14, bije=False); [snieg(k(3 + 7 * i), 630 + i, 3.2, 0.2, -12 + i, 0.2 * (-1) ** i) for i in range(4)]
    for x, dl, db, tem in ((5, 0.27, -3, 0.82), (16.5, 0.22, -2, 0.92), (26, 0.17, 0, 1.06)): e(k(x), "gra_naj_lew_ryk", db, tempo=tem, dl=dl, wy=0.07, bije=False, sala=0.12); e(k(x), "lapa_ryk", db - 6, tempo=tem, dl=dl, wy=0.07, bije=False, cieplo=0.5)
    [(e(k(x) - 1.35, "~bicz:%d" % i, -4 + 0.4 * i, pan=0.6 * (-1) ** i, bije=False), e(k(x), "syn_iskry", -14, dl=0.12, wy=0.08, pan=0.4 * (-1) ** i, bije=False)) for i, x in enumerate((12.7, 14.5, 21.8, 23.2, 24.6, 28.6, 29.5, 30.3))]
    e(k(14), "br_pekniecia", -12, dl=17 * d / KL, wy=0.02, bije=False); narasta(C.CP, 0.62 * (C.CP - t) / KL, -11, 1.6); e(t + 5, "syn_karta", -13, tempo=1.1, pan=-0.3, bije=False); e(t + 8, "~stempel:1.2", -6, bije=False); cios(t + 8, 3, db=-3)  # mała karta lwa i „VS”
    # pęknięcie od środka, trzy klatki ciszy (CISZA3), potem kręgle, siatka i wybuch trybun
    e(C.CP + 0.4, "~szyba", 4.0, bije=False); f = C.CISZA3[1]; cios(f, 5, db=-3); e(f, "czas_rozbicie", -5, dl=1.2, wy=0.7, bije=False); e(f, "sonic_odlamki", -8, dl=1.3, wy=0.8, bije=False); swist(g - 0.5, -8, 0.14, 2600)
    for i in range(8): q = 0.5 * (-1) ** i; e(C.LECA[i], "~drewno:%d" % (820 - 45 * i), -6, pan=q, sala=0.2); e(C.LECA[i] + 1, "~drewno:%d" % (1040 - 50 * i), -11, pan=q); kopia(C.PEKAJA[i], i, -12, q)
    cios(g, 6, db=-3); e(g, "siatka", -2, bije=False); e(g, "br_uderzenie", -7, dl=0.6, wy=0.3); e(g + 1, "lawina_sniezna", -12, dl=0.9, wy=0.5); e(g + 4, "~klapka:1.9:4", -4, bije=False); e(g + 2, "tlum_ryk", -6, dl=2.6, we=0.04, wy=1.2, bije=False); e(g + 1, "gra_trybuny_gol", -8, dl=2.0, wy=0.9, bije=False)
    e(C.CK, "syn_koty_hej", -13, dl=0.9, wy=0.3, bije=False); [tup(C.CK + 11.6 * i + (0, 5, 8)[j], -19, 0.75 + 0.2 * j, (-0.5, 0.5, 0.2)[j]) for i in range(3) for j in range(3) if C.CK + 11.6 * i + 8 < U(s, 4)]; [e(g + 2 + 2.2 * i, "pop", -14, tempo=0.9 + 0.08 * i, pan=0.6 * (-1) ** i) for i in range(5)]
    # „that's you”: ogony i ośmiu nowych wyjeżdża bokiem; mały podskakuje daleko i macha
    b = C.akcenty("g25")[1] - 1; e(b - 1, "~ogony:9:0.35", -12, bije=False, sala=0.2); [(kopia(b + 2 + 3 * i, i, -15, -0.3), snieg(b + 5 + 3 * i, 610 + i, 1.0, 0.18, -20, -0.3)) for i in range(8)]
    [tup(Z.macha - 7 + 8.73 * k, -20, 1.1, -0.55, sala=0.5, gora=3500) for k in range(1, 4) if Z.macha - 7 + 8.73 * k < Z.strzal2]

    # niesiemy: pocisk, dwie rękawice, jazda w tył aż na linię; wyrzut prosto w obiektyw
    s = "niesiemy"; b, c, g = Z.strzal2, Z.trzyma4, Z.rzut; e(b, "~armata", -5, tempo=1.45, dl=0.35, wy=0.2, bije=False); e(b - 1.35, "~bicz:40", -5, bije=False); e(b, "kopniecie", -5); e(b, "sonic_przelot", -6, dl=0.4, wy=0.1); swist(c - 1, -4, 0.28, 3200)
    cios(c, 6); e(c, "br_uderzenie", -1, cieplo=0.8); e(c, "skala_klap", -5, dl=0.4); e(c + 1, "~smyk:0.80", -5, bije=False, tempo=0.9); [snieg(c + 14 + 5 * i, 620 + i, 3.0, 0.2, -13 - i) for i in range(2)]; e(C.akcenty("g27")[1], "gra_o_tup", -9, cieplo=1.0); cios(C.akcenty("g27")[1], 2, db=-3)
    e(g, "~zamach:0.12", -6, koniec=True, bije=False); e(g, "~pilka:118", 0); e(g, "~klaps:41", -4, tempo=0.7, dl=0.1, bije=False); cios(g, 4, db=1); e(g, "syn_furkot", -11, dl=0.35, tempo=0.8); swist(U(s, 2) - 1.5, -2, 0.36, 3000)
    b = U(s, 2); [e(b + 4 + 9 * i, "~skrzyp:%d:420:0.16" % (51 + i), -17, bije=False, pan=0.15 * (-1) ** i) for i in range(4)]; e(C.akcenty("g28")[1], "gra_trybuny_doping", -14, dl=1.2, we=0.1, wy=0.4, bije=False)
    # rodzinny ślizg: szum śniegu bez przerwy, każdy dotyk piłki innym głosem; lis 1 jak od trampoliny, lis 2 jak od słupka
    b, c = Z.slizg, U(s, 4); e(b, "~slizg:%.2f:5" % ((c - b) / KL + 0.15), -12, bije=False); e(b, "~czapa", -9, bije=False)
    for f, kto in zip(C.DOTYK, C.KTO): t, db = dict(tata=(0.78, -1), mama=(1.0, -2), pisklak=(1.32, -2))[kto]; p = dict(tata=0.35, mama=-0.3, pisklak=0.05)[kto]; e(f, "gra_o_glowka", db, tempo=t, pan=p); e(f, "~pilka:%d" % (185 * t), db - 4, pan=p)
    f, g = C.LISY; e(f, "~sprezyna:290:0.36", -7, bije=False); e(f, "syn_bonk", -6, tempo=1.15); e(f, "~bum:92:0.25", -6); kopia(f + 10, 3, -9, 0.3); e(g, "~drewno:250", -4, sala=0.2); e(g, "syn_bonk", -7, tempo=0.8); e(g, "~bum:70:0.3", -5); kopia(g + 9, 1, -9, 0.3)
    # osiem lisów skacze, osiem rękawic łapie za karki: stop, na siedem klatek milknie wszystko
    b, c = Z.osiem, C.STOP8; swist(b + 5, -7, 0.34, 2100); e(b, "~ogony:8:0.28", -13, bije=False); [e(c - 3.2 + 0.4 * i, "~klaps:%d" % (170 + i), -8 + 0.4 * i, tempo=0.9, dl=0.07, pan=0.5 * (-1) ** i, bije=False, wy=0.03) for i in range(8)]; e(c, "syn_rekawice", -6, dl=0.22, wy=0.05); e(c, "~bum:64:0.22", -4, wy=0.04)
    snieg(do("g30") - 13, 645, 1.6, 0.18, -17, -0.4); snieg(do("g30") - 8, 646, 1.3, 0.16, -19, -0.3); e(do("g30") - 2, "~tkanina:0.24:21", -18, bije=False, pan=-0.3)  # sędzia wsuwa się w kadr i wzrusza ramionami
    # kreda: dwie kreski znaku „=” i odłożona kreda; kurtyna śniegu opada, zostaje jeden
    b = Z.rachunek; [e(b + 3.5 * i, "~kreda:0.11:%d" % (i + 1), -3, bije=False, sala=0.15) for i in (0, 1)]; e(C.przerwa("g31")[0] + 3, "~cyfra:900", -17, bije=False)
    b = Z.jeden; e(b, "~czapa", -8, tempo=0.75, bije=False); e(b, "lawina_sniezna", -19, dl=0.7, wy=0.5); [snieg(b + 3 + 3 * i, 640 + i, 1.6, 0.2, -18 - 2 * i, 0.3 * (-1) ** i) for i in range(3)]

    # podanie: zamach, ogień i mur z ogonów; pięta i ogień gaśnie; piłka jedzie w bok po śniegu; źrenice
    s = "podanie"; b, c = Z.zamach, Z.PODAJE; snieg(b, 650, 2.4, 0.22, -11); swist(b + 5, -9, 0.42, 1500); [e(b + 0.8 + 0.9 * i, "~fsz:%d" % i, -11 + 0.5 * i, pan=0.5 * (-1) ** i, sala=0.3, bije=False) for i in range(9)]; e(b + 9 - 1.35, "~wrota", -5, sala=0.35, bije=False); e(b + 6, "~szing:0.40", -14, bije=False, sala=0.3); f = U(s, 4); e(b + 9, "~pole:%.2f" % ((f - b - 7) / KL), -20, bije=False, we=0.2, wy=0.1); [e(f + 1.3 * i, "~fsz:%d" % (8 - i), -15 - 0.7 * i, tempo=0.8, sala=0.3, pan=0.3, bije=False) for i in range(9)]; snieg(f + 15, 668, 2.6, 0.24, -13, 0.3); e(f + 15, "gra_o_tup", -15, pan=0.3)
    e(b + 2, "gra_o_zapala", -7, cieplo=0.6); e(b + 2, "~ogien:%.2f" % ((c - b - 2) / KL + 0.02), -5, bije=False, we=0.85 * (c - b) / KL, wy=0.01); swist(c - 3, -13, 0.2, 2100)
    e(c, "~pilka:186", -3, sala=0.2); e(c, "syn_tok", -8, sala=0.2, dl=0.1); e(c + 0.6, "~syk:0.80", -3, bije=False, sala=0.2); e(c + 3, "~toczy:0.95:7:0", -19, bije=False, pan=-0.2); e(Z.widzi, "~mrug:1150", -16, bije=False, sala=0.4)
    # piłka staje krok przed linią; mały wjeżdża na brzuchu, wstaje, trzy klepnięcia
    b = Z.staje4; e(b - 6, "~toczy:0.55:4:1", -16, bije=False, pan=-0.2); e(b - 1, "~slizg:0.50:9", -11, bije=False, pan=0.15); snieg(b + 13, 660, 2.6, 0.3, -10); tup(b + 20, -17); [(e(f, "~klaps:%d" % (180 + i), -9, tempo=1.35, dl=0.06, bije=False), e(f, "~tkanina:0.10:%d" % (22 + i), -20, bije=False)) for i, f in enumerate(C.OTRZEP)]
    pof(Z.POF2, 34)
    # nikt nie oddycha; śnieg skrzypi pod miarką; „goal”
    b = Z.mierzy; snieg(b + 2, 670, 1.2, 0.22, -13, 0.2); e(b + 12, "~miarka:9", -19, bije=False, pan=0.1)
    # 2 : 1: „ping” (buczek rozwiązany w dur), gong, klapka i dopiero teraz cały stadion
    b, c = Z.GOL3, U(s, 8); e(b, "~klapka:2.6:5", -3, bije=False); e(b, "~ping", 0, sala=0.35, bije=False, wy=0.8); e(b, "~gong:146.8", -8, sala=0.4, dl=3.0, wy=1.5, bije=False); cios(b, 6); e(b, "supernowa", -7, dl=1.4, wy=0.8)
    e(b + 2, "tlum_ryk", -3, dl=4.2, we=0.06, wy=2.0, bije=False); e(b + 1, "gra_trybuny_gol", -5, dl=4.0, wy=2.0, bije=False); e(b + 20, "tlum_klaszcze", -12, dl=2.6, we=0.4, wy=1.2, bije=False); e(b + 6, "syn_koty_gol", -12, dl=2.6, wy=1.0, bije=False)
    [(e(c + 3 * i, "pop", -8, tempo=0.8 + 0.1 * i, pan=0.6 * (-1) ** i), e(c + 3 * i, "~trzask:0.20", -12, pan=0.6 * (-1) ** i)) for i in range(5)]
    for k in (28, 62): e(c + k, "~bum:60:0.3", -7); e(c + k, "~klaps:%d" % (190 + k), -12, tempo=0.7, dl=0.1, bije=False); e(c + k, "gra_trybuny_hej", -9, dl=0.8, wy=0.3, bije=False)

    # wolne: ośmiu rozwiewa się po kolei, każdy odrobinę niżej; pięć kroków w śniegu; szturchnięta piłka
    s = "wolne"; [e(Z.znikaja + 5 * i, "~puch:%.2f:%d" % (0.26 + 0.03 * i, 1500 - 110 * i), -10 + (i == 7), bije=False, sala=0.35, pan=0.45 * (-1) ** i * (1 - i / 8)) for i in range(8)]
    a, b = Z.znikaja + 6, od("g38") - 10; kroki([a + (b - a) * i / 4 for i in range(5)], 700, -14, 1.7, 0.18, -0.25); snieg(b + 8, 706, 2.6, 0.3, -14, -0.1); f = C.przerwa("g39")[0]; e(f, "~pilka:205", -17); snieg(f + 2, 708, 1.0, 0.2, -20)
    # koszulka jedzie po śniegu, idzie w górę i łopocze; mrugnięcie; ogon podkrada, poprawia i jeszcze raz poprawia
    b = Z.koszulka9; c = od("g40") - 3; e(b - 5, "~slizg:%.2f:11" % ((c - b + 5) / KL), -14, bije=False); [tup(b + 1 + 4 * i, -17, 1.0) for i in range(3) if b + 1 + 4 * i < c]; e(c, "~tkanina:0.36:23", -10, bije=False); e(c + 1, "~papier:0.22:8", -19, bije=False); [(tup(f + 4, -17, 1.05), e(f + 1, "~tkanina:0.16:%d" % (24 + i), -18, bije=False)) for i, f in enumerate(C.akcenty("g40"))]
    e(C.przerwa("g41")[0] + 1, "~mrug:900", -24, bije=False)
    b = Z.ogon9; e(b, "~ogony:1:0.30", -13, bije=False); e(b + 3, "~tkanina:0.32:26", -11, bije=False); e(b + 12, "~tkanina:0.16:27", -15, bije=False); [e(do("g43") + k, "~tkanina:0.13:%d" % (28 + i), -15 - 2 * i, bije=False) for i, k in enumerate((6, 15))]; [swist(C.akcenty("g44")[0] + 6 + 9 * i, -23, 0.26, 900, 0.2 * (-1) ** i) for i in range(4)]

    # cień: aparat, dwa znaki zapytania; słońce gaśnie, kwak, lampy; ktoś ogromny otwiera oczy
    s = "cien4"; b = Z.zdjecie4; e(b, "~migawka", 1, bije=False, tempo=0.9); e(b, "~trzask:0.16", -6); e(b + 1, "syn_reflektor", -17, dl=0.8, wy=0.5); [e(b + 2 + 1.3 * i, "gra_o_tup", -16, tempo=0.9 + 0.1 * i, pan=0.4 * (-1) ** i) for i in range(4)]; [e(b + 20 + 9 * i, "syn_blup", -16, tempo=1.0 + 0.2 * i, pan=(-0.4, 0.4)[i]) for i in (0, 1)]
    b = C.przerwa("g45"); e(b[0] - 22, "~prad:0.75", -21, bije=False); e(b[0] - 1, "gra_mrok", -8); e(b[0] + 1, "~kaczka", -9, dl=0.17, wy=0.03, bije=False); e(b[1] + 1, "~trzepot:6:7:0.6", -18, bije=False); [e(U(s, 3) - 6 + 3 * i, "~gasnie", -12 - i, tempo=0.85, sala=0.6, pan=(-0.5, 0.5)[i], bije=False) for i in (0, 1)]
    b = Z.oko; e(U(s, 3) - 10, "~dudnienie:%.2f:0.9" % ((S.N - U(s, 3) + 9.5) / KL), -9, bije=False, we=0.4, wy=0.01); cios(b + 1, 5, db=-1); e(b + 1, "gra_o_oczy", -8); e(b + 2, "lapa_ryk", -8, tempo=0.55, dl=1.0, cieplo=0.8, sala=0.4); e(b + 3, "~ogony:9:0.30", -17, bije=False, pan=0.1); narasta(S.N - 0.2, 0.55, -13, 1.6)
    [e(b + k, "~tik:%d" % i, -2, bije=False, pan=q, sala=0.25) for i, (k, q) in enumerate(((7, -0.4), (9, 0.4), (12, 0.6), (14, -0.45), (17, 0.65)))]; e(b + 25, "~powieka:0.27", 2, bije=False, pan=-0.35)  # po jego oczach zapalają się oczy drużyny, leniwiec długo po wszystkich i do połowy


# ------------------------------------------------------------------ poziomy teł: klatka, dB
def sila_wiatru():
    c, g = Z, C; ST = c.POF + 22
    return [(0, -13), (c.TYTUL - 1, -13), (c.TYTUL, -60), (U("mecz1", 1) + 3, -60), (U("mecz1", 1) + 5, -13), (U("mecz1", 6), -9), (c.POF - 1, -9), (ST, -3), (od("g12") - 3, -3), (od("g12"), -11), (U("mecz1", 7), -9), (c.koniec1, -7), (U("szatnia", 1) - 1, -6), (U("szatnia", 1), -60), (c.drzwi + 1, -60), (c.drzwi + 9, 4), (od("g21") - 4, -1), (c.doslizgu, -2),
            (U("snieg", 1), -6), (U("snieg", 2), -2), (od("g23"), -6), (c.strzalK - 6, -6), (c.strzalK - 4.4, -60), (c.strzalK - 0.3, -60), (c.strzalK, -14), (c.BRAMA, -14), (c.BRAMA + 4, -7), (c.STARCIE - 1, -8), (c.STARCIE, -14), (c.PEKA + 1.8, -14), (c.PEKA + 2, -60), (c.PEKA + 5, -60), (c.PEKA + 5.2, -14), (c.GOL2, -14), (U("snieg", 4), -6), (U("snieg", 5), -4), (c.strzal2, -9), (g.STOP8 - 0.4, -9), (g.STOP8, -60), (g.STOP8 + 7, -60), (g.STOP8 + 8, -8), (c.rachunek, -9), (c.jeden, -4), (c.jeden + 12, -7),
            (U("podanie", 1), -4), (od("g32"), -7), (c.zamach, -10), (c.PODAJE, -9), (c.staje4, -8), (c.POF2 - 8, -9), (c.cisza4, -8), (c.cisza4 + 8, -6), (c.mierzy, -7), (od("g35"), -9), (c.GOL3 - 11, -7), (c.GOL3 - 0.4, -7), (c.GOL3, -60), (U("wolne", 1) - 1, -60),
            (U("wolne", 1), -4), (od("g38"), -8), (U("wolne", 2), -10), (U("wolne", 3), -9), (c.ogon9, -11), (c.zdjecie4, -12), (c.gasnie, -11), (g.przerwa("g45")[0] + 1, -4), (U("cien4", 3), 0), (c.oko, -3), (S.N, 1)]


def sila_trybun():
    c, g = Z, C; a = U("mecz1", 1)
    return [(0, -2), (U("otwarcie", 2), -9), (c.kopie + 10, -5), (U("otwarcie", 4) - 1, -7), (U("otwarcie", 4), 2), (g.akcenty("g04")[2], 5), (U("otwarcie", 5), -7), (c.TYTUL - 1, -3), (c.TYTUL, -60), (a + 3, -60), (a + 5, 1), (od("g06"), -4), (c.lapie, 1), (c.lapie + 8, 5), (od("g07") + 10, 0), (c.reka, -6), (U("mecz1", 4), 0), (g.SKOK, 3), (U("mecz1", 5) - 1, 0), (U("mecz1", 5), -11), (c.GOL1, -9), (c.GOL1 + 6, 4), (U("mecz1", 6) - 1, 0),
            (U("mecz1", 6), -14), (c.bieg, -18), (c.POF - 1, -26), (c.POF + 20, -26), (c.POF + 26, -12), (U("mecz1", 7) - 1, -12), (U("mecz1", 7), -17), (c.koniec1, -14), (c.koniec1 + 12, -8), (U("szatnia", 1) - 1, -10), (U("szatnia", 1), -28), (c.drzwi, -28), (c.drzwi + 10, -16), (U("snieg", 1) - 1, -14),
            (U("snieg", 1), 0), (U("snieg", 2) - 1, -2), (U("snieg", 2), -14), (c.strzalK - 6, -14), (c.strzalK - 4.4, -60), (c.strzalK + 1, -60), (c.LEW + 4, -4), (c.LEW + 14, -12), (c.BRAMA, -14), (C.ZATRZASK, -12), (c.STARCIE + 2, 0), (c.PEKA + 1.8, 5), (c.PEKA + 2, -60), (c.PEKA + 5, -60), (c.PEKA + 5.2, -20), (c.GOL2, 4), (c.GOL2 + 4, 9), (U("snieg", 4) - 1, 4), (U("snieg", 4), -9), (U("snieg", 5), -16), (c.strzal2 - 1, -14), (c.strzal2, 1), (c.trzyma4 + 4, 5), (c.rzut, 0), (U("niesiemy", 2), 4), (c.slizg, 1), (g.STOP8 - 0.4, 3), (g.STOP8, -60), (g.STOP8 + 7, -60), (g.STOP8 + 8, -3), (c.rachunek - 1, -4), (c.rachunek, -13), (c.jeden, -18), (U("podanie", 1), -20), (U("podanie", 1) + 30, -60),
            (c.GOL3 - 0.2, -60), (c.GOL3 + 3, 11), (od("g37") + 20, 9), (U("wolne", 1) - 1, 8), (U("wolne", 1), -8), (U("wolne", 1) + 45, -60), (c.zdjecie4 - 1, -60), (c.zdjecie4, -10), (c.gasnie, -12), (g.przerwa("g45")[0], -30), (U("cien4", 3), -60), (S.N, -60)]


def sila_lampy(): return [(U("szatnia", 1) - 1, -60), (U("szatnia", 1), -7), (Z.pof1 - 6, -5), (od("g18"), -6), (U("szatnia", 5) - 2, -2), (U("szatnia", 5), -10), (Z.drzwi, -10), (Z.drzwi + 8, -60)]


TLO_DB = -32.0  # głośność każdego tła przy 0 dB w tabelach wyżej
CICHO = dict(g18=3.5, g38=1.0, g41=2.0, g35=1.5, g13=1.0, g05=1.5, g16=1.0, g43=1.0, g37=-1.0, g24=-1.5, g45=-1.5, g11=-1.0)  # o ile dB głośniej szepty
USTAP = dict({q["id"]: 6 for q in S.GLOSY}, g03=4, g04=4, g07=4, g09=5, g11=4, g14=4, g15=4, g22=5, g24=5, g27=4, g28=4, g29=9, g46=8, g21=9, g37=4)  # o ile dB muzyka ustępuje pod kwestią
PASMO = dict({q["id"]: 5 for q in S.GLOSY}, g05=8, g46=9, g33=8, g09=7, g11=6, g18=6, g21=11, g24=9, g28=6, g29=10, g37=11)  # o ile dB jeszcze w samym paśmie mowy, w muzyce, efektach i tłach
RUCH = dict()  # muzyka scena po scenie, dB
CEL = -12.6  # LUFS całości


def bez_muzyki():  # od, do, ile zostaje: tu gra tylko wiatr
    return [(C.PUSC - 2, C.PUSC + 2.5, 0.12), (Z.POF - 0.4, Z.POF + 21, 0.0), (Z.pof1 - 3, Z.pof1 + 12, 0.0), (Z.strzalK - 4.4, Z.strzalK - 0.2, 0.0), (Z.PEKA + 1, Z.GOL2 - 0.2, 0.0), (C.STOP8 + 0.5, C.STOP8 + 7, 0.0), (Z.POF2 - 4, Z.POF2 + 5, 0.0), (Z.cisza4 + 2, Z.GOL3 - 0.2, 0.0)]


def zbij(gl, i, ile=0.5, maks=8):  # okrzyk przez stadion: ciche sylaby idą w górę do głośnych, żeby tłum ich nie zjadał
    a, b = P(od(i) - 1), P(do(i) + 3); y = gl[a:b]; e_ = np.sqrt(np.maximum(1e-12, sosfiltfilt(butter(2, 9, "low", fs=R, output="sos"), (y ** 2).mean(1)))); m = np.percentile(e_, 90); g = np.minimum((m / e_) ** ile, 10 ** (maks / 20)); g = np.where(e_ > m, 1, g); w = np.clip((20 * np.log10(e_ / m) + 32) / 8, 0, 1)
    gl[a:b] = y * (1 + (g - 1) * w)[:, None]


def ciszej():  # klatka, dB: tu muzyka sama gaśnie do zera, bez cięcia („zostaje jeden”: na drodze stoi już tylko on)
    b, c = Z.jeden, U("podanie", 1); return [(0, 0), (b + 1.5, 0), (b + 7, -36), (c - 1, -44), (c + 0.5, 0), (S.N, 0)]


def przycisz(tl, cel=-39.5):  # w ciszach scenariusza podmuch wiatru nie może wypaść głośniej niż cel (dB), gdziekolwiek przesunie się film
    for a, b in ((*[q[:2] for q in S.CISZA], (do("g36") + 2, Z.GOL3 - 0.4))): g = min(0, cel - 10 * math.log10((tl[P(a):P(b + 1)] ** 2).mean() + 1e-12)); tl = tl * W.krzywa([(0, 0), (a - 5, 0), (a - 0.5, g), (b + 1, g), (b + 5 if b + 5 < Z.GOL3 or b > Z.GOL3 else b + 1.5, 0), (S.N, 0)])
    return tl


def skladaj(osobno):
    w = np.zeros((N, 2))
    for x in W.LISTA:
        if x.get("osobno", False) != osobno: continue
        a, przed = PROMO.dzwiek(x); a = a * SNIEG_DB.get(x["plik"], 1); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); a = a[:max(0, N - p)]; w[p:p + len(a)] += a
    return w


def main(gdzie=""):
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); czas = np.arange(N) / R * KL; W.LISTA.clear(); lista()
    gl = np.load(os.path.join(D, "glosy_surowe.npy")).astype(np.float64); mu = np.load(os.path.join(D, "muzyka_surowa.npy")).astype(np.float64); gl, mu = (np.concatenate([x, np.zeros((max(0, N - len(x)), 2))])[:N] for x in (gl, mu)); mu = W.uciszaj(mu, bez_muzyki())
    [zbij(gl, *q) for q in (("g24",), ("g37",), ("g46", 0.5, 8))]; t, g = W.okna(CICHO, 1, 1, 2); gl = gl * 10 ** (np.interp(czas, t, g) / 20)[:, None]; tl = sum(x() * W.krzywa(k()) for x, k in ((D3.wiatr, sila_wiatru), (trybuny, sila_trybun), (jarzeniowka, sila_lampy))) * 10 ** (TLO_DB / 20); tl = przycisz(tl)
    ef, pf = 0.58 * skladaj(False), 0.58 * skladaj(True); ef = W.uciszaj(ef, [(Z.strzalK - 4.2, Z.strzalK - 0.4, 0.0), (*C.CISZA3, 0.0), (C.STOP8 + 1.5, C.STOP8 + 7, 0.0)]); pkt = [x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH.get(k, 0)), (s["do"] - 0.5, RUCH.get(k, 0)))]
    mu = 0.34 * mu * W.ustepuje(1.0, USTAP) * W.krzywa(pkt) * W.krzywa(ciszej()); ef *= W.ustepuje(0.7, USTAP); tl *= W.ustepuje(0.6, USTAP); ef = garb(ef, 2600, 2) - 0.5 * sosfiltfilt(butter(2, 75, "low", fs=R, output="sos"), ef, axis=0); mu, ef, tl = (W.wneka(x, *W.okna(PASMO)) for x in (mu, ef, tl)); ef = ef + tl + garb(pf, 2600, 2)
    s = sosfilt(butter(2, 30, "high", fs=R, output="sos"), gl + mu + ef, axis=0); wzm = 1.0
    for _ in range(7):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * wzm; kol = 0.60; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = W.ogranicz(x); L = W.lufs(y); wzm *= 10 ** ((CEL - L) / 20)
    m = int(0.005 * R); y[-m:] *= np.linspace(1, 0, m)[:, None]  # film kończy się na szczycie narastania i wraca do początku: ucięcie bez trzasku
    wavfile.write(os.path.join(D, gdzie, OD.NAZWA + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("%s.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, dźwięków %d, wzmocnienie %.1f dB, ogranicznik najwyżej %.1f dB" % (OD.NAZWA, len(y) / R, W.lufs(y), W.szczyt(y), len(W.LISTA), 20 * math.log10(wzm), 20 * math.log10(w.min())))
    d = lambda x, a, b: 10 * math.log10((x[P(a):P(b)] ** 2).mean() + 1e-9)
    for k, sc in S.SCENY.items(): print("  %-10s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, *(d(x, sc["od"], sc["do"]) for x in (y, mu * wzm, ef * wzm, gl * wzm))))
    print("  cisze:", "  ".join("%d–%d: %.0f dB" % (a, b, d(y, a, b)) for a, b, _ in (*S.CISZA, (do("g36") + 2, Z.GOL3 - 0.5, ""))))


if __name__ == "__main__":
    main(*sys.argv[1:2])
