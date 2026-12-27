# -*- coding: utf-8 -*-
"""Ścieżka odcinka 3: wiatr, śnieg, efekty co do klatki i miks z muzyką oraz głosami. Ten odcinek to rozmowa, więc muzyka i efekty słuchają głosów.
PYTHONUTF8=1 python -B swiat/film_anime/odc3/dzwiek.py        → robocze/film_anime3/dzwiek/film_anime3.wav (48 kHz, stereo, tyle klatek, co w scenariuszu), muzyka.wav, glosy.wav, efekty.wav i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/odc3/dzwiek.py proba  → to samo do podfolderu dzwiek/proba/, żeby porównać z gotowym plikiem
Najpierw glosy.py i muzyka.py. Wszystkie chwile biorą się ze scenariusza (ZD, GLOSY, UJECIA) i z zapisu ruchu w scenach, więc po zmianie czasu wystarczy uruchomić to jeszcze raz.
Buczek (Cis i G, razem brzmią „źle”) i „ping” (D i Fis, jego rozwiązanie w dur) to ta sama dwójka dźwięków przesunięta o pół tonu."""
import ctypes, functools, importlib.util, math, os, sys, types, zlib
os.environ.update(ODC="3", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, sosfiltfilt
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("dzwiek_odc2", os.path.join(OD.WSP, "odc2", "dzwiek.py")); O2 = importlib.util.module_from_spec(_p); _p.loader.exec_module(O2); os.environ["ODC"] = "3"  # tylko dla syntez z odcinka 2 (sprężyna, papier, fontanna …); czas i foldery są nasze, bo scenariusz jest już wczytany
W, PROMO, garb = O2.W, O2.PROMO, O2.garb
R, KL, N, P, D = W.R, W.KL, W.N, W.P, W.D
e, cios, swist, narasta, snieg = W.e, W.cios, W.swist, W.narasta, O2.snieg
Z = types.SimpleNamespace(**S.ZD)  # chwile zdarzeń w klatkach filmu
_G = {q["id"]: q for q in S.GLOSY}
od = lambda i: _G[i]["od"]  # pierwsza i ostatnia klatka kwestii
do = lambda i: _G[i]["do"]
def U(s, n): q = S.SCENY[s]; return q["od"] + (q["ujecia"][n - 1] if n <= len(q["ujecia"]) else q["n"])  # początek n-tego ujęcia sceny w klatkach filmu


# ------------------------------------------------------------------ nowe dźwięki, wszystkie liczone
_pas, _tony = O2._pas, O2._tony


def _trzaski(n, gest, r, f0, f1): return _pas((r.random(n) < gest / R) * r.standard_normal(n), f0, f1)  # gest: ile drobnych pęknięć na sekundę (liczba albo tablica)


@functools.lru_cache(None)
def nasze(nazwa):  # „~nazwa:liczby” → próbki mono albo None, gdy dźwięk jest ze wspólnego zestawu
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(zlib.crc32(nazwa.encode())); os_ = lambda dl: (int(dl * R), np.arange(int(dl * R)) / R); szum = lambda n: r.standard_normal(n)
    if c[0] == "buczek":  # Cis3 i G3 z blaszanej tuby: ten sam dźwięk w obu miejscach filmu
        n, t = os_(0.62); g = np.minimum(1, t / 0.003) * np.where(t < 0.36, 1, np.exp(-(t - 0.36) * 26)); y = sum(w * np.sin(2 * np.pi * k * f * t * (1 + 0.0012 * np.sin(2 * np.pi * 7 * t))) / k ** 0.75 for f, w in ((138.59, 1.0), (196.0, 0.9), (69.3, 0.5)) for k in range(1, int(5200 / f)))
        y = np.tanh(1.6 * y / y.std()) * (0.82 + 0.18 * np.sign(np.sin(2 * np.pi * 49 * t))); y = 0.45 * y + 0.9 * _pas(y, 500, 1500) + 0.5 * _pas(y, 1900, 3400); y = y / np.abs(y).max() * g + 0.35 * _pas(szum(n), 1500, 7000) * (np.exp(-t * 800) + (t > 0.36) * np.exp(-np.maximum(0, t - 0.36) * 900))
    elif c[0] == "ping":  # D6 i Fis6: czyste szkło z długim ogonem; pod spodem ledwie słyszalne D5
        n, t = os_(2.6); y = sum(g * np.sin(2 * np.pi * f * k * t + p) * np.exp(-t * z) for f, g, p in ((1174.66, 1, 0), (1479.98, 0.8, 1), (1760.0, 0.25, 2), (587.33, 0.35, 3)) for k, g2, z in ((1, 1, 1.9), (2.0, 0.22, 3.4), (2.92, 0.12, 7), (4.1, 0.05, 12)) for g in (g * g2,)) * np.minimum(1, t / 0.0015) + 0.25 * _pas(szum(n), 5000, 12000) * np.exp(-t * 600)
    elif c[0] == "cyfra":  # Hz: przeskakuje jedna cyfra z klocków
        n, t = os_(0.06); y = _tony(t, a[0], ((1, 1, 150), (2.3, 0.6, 210), (3.9, 0.3, 300))) + 0.6 * _pas(szum(n), 2200, 8000) * np.exp(-t * 1000)
    elif c[0] == "licznik":  # długość, ile oktaw w górę, pierwsza wysokość: cyfry gonią coraz szybciej i coraz wyżej
        n, t = os_(a[0] + 0.05); y = np.zeros(n); x = 0.0
        while x < a[0]:
            u = x / a[0]; b = int(x * R); q = t[:min(n - b, 2400)]; y[b:b + len(q)] += (0.5 + 0.5 * u) * (_tony(q, a[2] * 2 ** (a[1] * u), ((1, 1, 160), (2.0, 0.5, 200), (3.01, 0.25, 260))) + 0.35 * _pas(szum(len(q)), 2500, 8000) * np.exp(-q * 1200)); x += 0.045 * (1 - 0.55 * u)
    elif c[0] == "stempel":  # ile razy większy: sprężyna rączki, guma, blat i to, co na nim stoi
        n, t = os_(0.5); m = a[0]; s = 0.035; q = np.maximum(0, t - s); b = (t >= s); y = 0.35 * _tony(t, 2300, ((1, 1, 240), (1.7, 0.6, 300))) + 0.25 * _pas(szum(n), 1500, 6000) * np.exp(-t * 500)
        y += b * (1.0 * np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum((58 + 95 * np.exp(-q * 55)) / m ** 0.4) / R) * np.exp(-q * 17 / m ** 0.5)) + 0.8 * _pas(szum(n), 320, 2600) * np.exp(-q * 85) + 0.55 * _tony(q, 245 / m ** 0.3, ((1, 1, 30), (1.71, 0.7, 42), (2.83, 0.5, 60))) + 0.18 * _trzaski(n, 160, r, 1200, 6000) / 0.3 * np.exp(-((q - 0.09) / 0.05) ** 2))
    elif c[0] == "roleta":  # listwy lecą w dół i trzaskają o parapet; potem jeszcze dwa razy brzęczą
        n, t = os_(0.75); s = 0.10; q = np.maximum(0, t - s); b = (t >= s); y = np.zeros(n)
        for k in range(10): i = int(s * (k / 10) ** 0.55 * R); w = t[:n - i]; y[i:] += (0.25 + 0.05 * k) * (_tony(w, 760 + 55 * k, ((1, 1, 130), (2.4, 0.6, 190))) + 0.8 * _pas(szum(n - i), 1500, 7000) * np.exp(-w * 420))
        y += b * (1.3 * np.tanh(2.0 * np.sin(2 * np.pi * np.cumsum(62 + 120 * np.exp(-q * 70)) / R) * np.exp(-q * 20)) + 1.2 * _pas(szum(n), 400, 4200) * np.exp(-q * 60) + 0.9 * _tony(q, 330, ((1, 1, 26), (1.62, 0.8, 34), (2.9, 0.6, 55), (4.7, 0.3, 80))))
        for o, g in ((0.075, 0.40), (0.135, 0.22), (0.18, 0.12)): w = np.maximum(0, q - o); y += g * (q >= o) * (_tony(w, 880, ((1, 1, 90), (2.2, 0.7, 130))) + 0.7 * _pas(szum(n), 1500, 6500) * np.exp(-w * 260))
    elif c[0] == "gong":  # Hz: daleki gong znad bramy: uderzenie miękkie, blask dochodzi po chwili, ogon kołysze się
        n, t = os_(5.0); y = np.zeros(n)
        for k, g, z, w in ((1, 1.0, 0.55, 0.02), (1.48, 0.55, 0.8, 0.05), (2.02, 0.75, 0.75, 0.10), (2.56, 0.45, 1.1, 0.16), (3.03, 0.5, 1.2, 0.2), (3.7, 0.35, 1.6, 0.25), (4.35, 0.3, 1.9, 0.28), (5.4, 0.22, 2.4, 0.3), (6.8, 0.14, 3.0, 0.32)):
            for s in (-1, 1): y += 0.5 * g * np.sin(2 * np.pi * a[0] * k * (1 + s * 0.0021) * t + r.uniform(0, 6)) * np.exp(-t * z) * (1 - 0.8 * np.exp(-t / w))
        y += 0.5 * _pas(szum(n), 90, 500) * np.exp(-t * 14)
    elif c[0] == "kreska":  # długość, ziarno: skrzydełko rysuje w śniegu
        n, t = os_(a[0]); x = t / a[0]; g = np.sin(np.pi * np.clip(x, 0, 1)) ** 0.5 * (0.75 + 0.25 * np.sin(2 * np.pi * 3.1 * x)); z = _pas(szum(n) * g, 1400, 6500) * 0.5; y = z / np.abs(z).max() + 0.9 * _trzaski(n, 1500 * g, r, 900, 5200) / 0.9
    elif c[0] == "lod":  # długość, ziarno: czapa śniegu trzeszczy: rzadkie grube pęknięcia, potem coraz gęstsze, i jęk lodu
        n, t = os_(a[0]); x = t / a[0]; y = 0.9 * _trzaski(n, 26 + 420 * x ** 2.2, r, 700, 6000); y = y / np.abs(y).max(); p = O2._tarcie(n, lambda x: 24 + 60 * x, r, 0.5); z = O2._rezonans(p, 540, 8) + 0.7 * O2._rezonans(p, 1130, 10); y += 0.6 * z / np.abs(z).max() * np.sin(np.pi * x) ** 0.6
    elif c[0] == "czapa":  # ciężki, puchaty śnieg ląduje komuś na głowie: „pafff”
        n, t = os_(0.55); y = np.tanh(1.7 * np.sin(2 * np.pi * np.cumsum(74 + 110 * np.exp(-t * 46)) / R) * np.exp(-t * 17)); z = _pas(szum(n), 260, 2400) * np.exp(-t * 26); y += 1.0 * z / np.abs(z).max(); z = _trzaski(n, 900 * np.exp(-t * 9), r, 1200, 7000); y += 0.5 * z / np.abs(z).max()
    elif c[0] == "tkanina":  # długość, ziarno: materiał: owinięcie, złożenie, szarpnięcie szalika
        n, t = os_(a[0]); x = t / a[0]; g = np.exp(-((x - 0.35) / 0.2) ** 2) + 0.45 * np.exp(-((x - 0.75) / 0.14) ** 2); y = _pas(szum(n), 350, 3200) * g * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * (17 + 9 * x) * t)))
    elif c[0] == "suwa":  # długość: coś miękkiego jedzie po drewnianej ladzie
        n, t = os_(a[0]); x = t / a[0]; g = np.sin(np.pi * x) ** 0.7; y = _pas(szum(n), 260, 1500) * g; y = y / np.abs(y).max() + 0.25 * _trzaski(n, 120 * g, r, 300, 1400) / 0.3
    elif c[0] == "lancuch":  # długość, ile ogniw na sekundę, dokąd zwalnia: brama zjeżdża na łańcuchach: ogniwa, kamień i stękanie drewna
        n, t = os_(a[0]); x = t / a[0]; y = np.zeros(n); i = 0.0; k = 0
        while i < n:
            b = int(i); w = t[:min(n - b, 7200)]; h = 690 * (1 + 0.16 * (k % 3)); y[b:b + len(w)] += r.uniform(0.7, 1) * (_tony(w, h, ((1, 1, 38), (2.76, 0.8, 50), (5.4, 0.45, 80), (8.9, 0.2, 120))) + 0.7 * _pas(szum(len(w)), 1800, 8000) * np.exp(-w * 190)); u = b / n; i += R / (a[1] + (a[2] - a[1]) * u) * r.uniform(0.92, 1.08); k += 1
        z = _pas(szum(n), 45, 260) * (0.7 + 0.3 * np.sin(2 * np.pi * 7 * t)); y = y / np.abs(y).max() + 1.0 * z / np.abs(z).max(); y *= np.minimum(1, t / 0.05) * np.minimum(1, (a[0] - t) / 0.01)
    elif c[0] == "gasnie":  # reflektor na stadionie: „klunk” i żarnik cichnie
        n, t = os_(0.7); y = 0.9 * np.tanh(2 * np.sin(2 * np.pi * np.cumsum(66 + 90 * np.exp(-t * 60)) / R) * np.exp(-t * 15)) + 0.8 * _tony(t, 410, ((1, 1, 45), (2.7, 0.7, 70), (4.9, 0.4, 110))) + 0.6 * _pas(szum(n), 900, 6000) * np.exp(-t * 300) + 0.06 * np.sin(2 * np.pi * np.cumsum(620 * np.exp(-t * 2.4)) / R) * np.exp(-t * 6)
    elif c[0] == "prad":  # długość: cały wyświetlacz traci prąd: ton zjeżdża do zera
        n, t = os_(a[0]); x = t / a[0]; f = 540 * (1 - x) ** 1.7 + 28; fa = 2 * np.pi * np.cumsum(f) / R; y = (np.sin(fa) + 0.4 * np.sin(2 * fa) + 0.25 * np.sign(np.sin(3 * fa))) * (1 - x) ** 0.8 * np.minimum(1, t / 0.004)
    elif c[0] == "smyk":  # długość: hamowanie na czterech łapach: śnieg pryska, pazury skrobią
        n, t = os_(a[0]); x = t / a[0]; y = PROMO._pasma(n, lambda x: 1500 * 2 ** (-1.3 * x), 0.9, 61) * (1 - x) ** 1.1 * np.minimum(1, t / 0.01); y = y / np.abs(y).max(); z = _trzaski(n, 1600 * (1 - x), r, 1500, 8000); y += 0.6 * z / np.abs(z).max(); z = _pas(szum(n), 70, 340) * (1 - x) ** 1.5; y += 0.7 * z / np.abs(z).max()
    elif c[0] == "dzwonek":  # dzwonek na ladzie
        n, t = os_(1.5); y = sum(g * np.sin(2 * np.pi * 2349.3 * k * t) * np.exp(-t * z) for k, g, z in ((1, 1, 3.4), (1.006, 0.6, 3.6), (2.41, 0.35, 7), (3.9, 0.2, 13), (5.6, 0.1, 20))) + 0.5 * _pas(szum(n), 3500, 11000) * np.exp(-t * 700)
    elif c[0] == "lza":  # jedna łza: szklany paciorek
        n, t = os_(0.5); y = np.sin(2 * np.pi * np.cumsum(1960 + 500 * np.exp(-t * 90)) / R) * np.exp(-t * 14) + 0.3 * np.sin(2 * np.pi * 3951 * t) * np.exp(-t * 22)
    elif c[0] == "ogony":  # ile, długość: ogony rozkładają się jeden za drugim, każdy odrobinę wyżej
        n, t = os_(a[1] + 0.3); y = np.zeros(n)
        for k in range(int(a[0])): b = int(a[1] * k / a[0] * R); m = int(0.26 * R); m = min(m, n - b); y[b:b + m] += (0.6 + 0.05 * k) * PROMO._pasma(m, lambda x, k=k: (520 + 90 * k) * 2 ** (1.2 * math.sin(math.pi * x) if isinstance(x, float) else 1.2 * np.sin(np.pi * x)), 0.7, 71 + k) * np.sin(np.pi * np.arange(m) / m) ** 1.4
    else: return None
    return y / np.abs(y).max()


_wez = PROMO.wez
PROMO.wez = lambda n: np.repeat(nasze(n)[:, None], 2, 1) if n[0] == "~" and nasze(n) is not None else _wez(n)


@functools.lru_cache(None)
def wiatr():  # szum zamknięty w kole, żeby koniec filmu przeszedł w początek bez szwu: niski oddech gór, środek i gwizd w szczelinach muru
    r = np.random.default_rng(31); w = np.zeros((N, 2)); f = np.fft.rfftfreq(N, 1 / R); t = np.arange(N) / N * 2 * np.pi
    for i, (sr, sz, kr, m, gl) in enumerate(((230, 0.45, 13, 0.9, 0.4), (430, 0.35, 19, 1.0, 0.45), (930, 0.25, 29, 0.5, 0.55), (2300, 0.5, 23, 0.16, 0.5), (690, 0.035, 11, 0.55, 0.9), (1040, 0.03, 17, 0.28, 0.95))):
        for k in (0, 1):
            wid = np.exp(-(np.log2(np.maximum(f, 1) / sr) / sz) ** 2) * np.exp(2j * np.pi * r.random(len(f))); s = np.fft.irfft(wid, N); w[:, k] += s / s.std() * m * (1 - gl + gl * np.sin(kr * t + i + 0.9 * k)) * (0.75 + 0.25 * np.sin((2 * kr + 3) * t + 2 * i))
    return w / w.std()


# ------------------------------------------------------------------ zdarzenia
def kroki(gdzie, k0=1, db=-8, waga=1.0, dl=0.16, pan=0.0): [snieg(f, k0 + i, waga * (1 + 0.12 * (i % 2)), dl, db - (i % 2), pan + 0.06 * (-1) ** i) for i, f in enumerate(gdzie)]


def buczek(f, db=-3.0): e(f, "~buczek", db, wy=0.02, bije=False, sala=0.10)


def cyfry(a, b, db=-15, krok=1.0, zwalnia=False):  # przeskakujące cyfry od a do b; zwalnia: ostatnie coraz rzadziej
    f, i = a, 0
    while f < b: e(f, "~cyfra:%d" % (1050 + 90 * (i * 7 % 5)), db + (i % 2), bije=False, dl=0.05, pan=0.12 * (-1) ** i); i += 1; f += krok * (1 + 1.6 * ((f - a) / max(1, b - a)) ** 2 if zwalnia else 1)


def lista():
    # waga: cyfry stają, buczek; okienko: dzwonek po „następny”; mały podskakuje; pieczątka w obiektyw
    s = "waga"; cyfry(U(s, 1), Z.cyfry - 0.5, -12, 1.0, True); e(Z.cyfry, "~cyfra:700", -7, bije=False); buczek(Z.cyfry)
    snieg(od("g02") + 6, 3, 1.0, 0.14, -14); snieg(od("g02") + 14, 4, 1.0, 0.14, -14)
    e(do("g03") + 1, "~dzwonek", -15, dl=0.9, wy=0.5, pan=0.15, bije=False)
    for i in range(6): f = U(s, 3) + 4 + 9 * i; snieg(f, 10 + i, 1.0, 0.12, -11 - (i > 3) * 3, 0.05 * (-1) ** i); e(f + 4, "~papier:0.12:%d" % (i + 1), -21, bije=False)
    e(U(s, 4) + 3, "~tkanina:0.4:1", -26, bije=False); swist(Z.pieczatka - 1, -9, 0.22, 1500); e(Z.pieczatka, "~stempel:1.0", -1, bije=True); cios(Z.pieczatka, 2, db=-4)
    # tytuł: ten sam stempel, ale wielki
    cios(Z.TYTUL, 5, db=-1); e(Z.TYTUL, "~stempel:2.2", 0, sala=0.35, bije=True); e(Z.TYTUL, "wstawka_znak", -8)
    # druzyna: pięść, mandarynka robi obrót, gołąb przekręca głowę, kartka, cisza w kręgu, roleta
    s = "druzyna"; b = Z.piesc; cios(b, 5); e(b, "skala_klap", -4, dl=0.45, tempo=1.2, cieplo=0.4); e(b + 0.5, "~dzwonek", -20, dl=0.6, wy=0.3, bije=False); e(b + 1, "~drewno:520", -12, sala=0.1); e(b + 3, "~drewno:610", -17); e(b + 5, "~drewno:560", -22)
    e(b + 1, "syn_fiu", -15, slizg=(0.8, 1.5), dl=0.24); e(b + 8, "syn_fiu", -17, slizg=(1.5, 0.75), dl=0.24); e(b + 16, "pop", -13, tempo=0.8, dl=0.1); e(b + 16, "~pof:0.12", -14, bije=False)
    e(do("g07") + 2, "~skrzyp:9:210:0.30", -19, bije=False, sala=0.1)
    u = U(s, 2); e(u + 3, "~tkanina:0.35:2", -25, bije=False); [e(do("g08") - 9 + 3 * i, "~drewno:%d" % (980 - 40 * i), -19, dl=0.08) for i in range(3)]; e(U(s, 3) - 3, "~klaps:7", -18, dl=0.05, bije=False)
    e(Z.strona - 2, "~papier:0.26:3", -13, bije=False); e(Z.strona, "syn_karta", -10, tempo=0.8); e((od("g09") + do("g09")) // 2 - 8, "syn_tok", -20, tempo=1.7, dl=0.06)
    for i, f in enumerate((8, 16, 23)): snieg(Z.narada + f, 200 + i, 1.0, 0.12, -19, 0.1 * (-1) ** i)
    b = Z.roleta; e(b, "~roleta", 0, bije=True, sala=0.12); cios(b, 3, db=-5); e(b + 4, "~pof:0.10", -15, bije=False); e(b + 5.5, "~cyfra:620", -20, bije=False); e(b + 9, "~tkanina:0.22:5", -20, bije=False); e(b + 13, "~roleta", -17, od=0.09, dl=0.14, gora=2600)
    # dziewiec: trzy klaśnięcia, ogony, koszulka, przestawiony mały, kurtyna z ogonów, cisza
    s = "dziewiec"; [(e(Z.klask + 12 * i, "~klaps:%d" % (40 + i), -3 - 0.7 * i, tempo=0.72, bije=False, sala=0.75, cieplo=0.4), e(Z.klask + 12 * i, "syn_klask", -14, tempo=0.8, sala=0.6, dl=0.25)) for i in range(3)]
    e(Z.ogony, "~ogony:9:0.5", -13, bije=False, sala=0.4); [snieg(f, 210 + i, 2.4, 0.26, -14, 0.0) for i, f in enumerate((od("g11") + 8, od("g11") + 30))]
    e(Z.koszulka - 2, "~tkanina:0.30:3", -10, bije=False); e(Z.koszulka + 1, "syn_klap", -14, gora=1800, dl=0.12, tempo=1.3); e(Z.koszulka + 1, "~papier:0.2:9", -20, bije=False)
    swist(Z.ogon + 2, -18, 0.3, 1100, 0.2); e(Z.ogon + 1, "~suwa:0.36", -13, bije=False); snieg(Z.ogon + 3, 220, 1.2, 0.34, -10)
    e(U(s, 5) - 11, "~ogony:7:0.36", -10, bije=False); swist(U(s, 5) - 3, -14, 0.5, 1300)
    e(Z.spuszcza, "~tkanina:0.4:4", -19, bije=False); snieg(Z.spuszcza + 6, 230, 1.0, 0.14, -20)
    # szalik: palce na śniegu, szept, złożony szalik, dwa klepnięcia, dziesięć kroków na kamerę, łza
    s = "szalik"; snieg(Z.oczka - 5, 240, 1.0, 0.2, -13, -0.1); e(Z.oczka, "~cyfra:480", -24, bije=False); snieg(Z.oczka + 5, 241, 1.0, 0.12, -17)
    e(od("g16") - 12, "~skrzyp:11:330:0.20", -24, bije=False); snieg(do("g17") - 8, 243, 1.0, 0.12, -16); snieg(do("g17") - 2, 244, 1.0, 0.12, -17)
    e(Z.sciaga - 1, "~tkanina:0.34:6", -12, bije=False); e(Z.sciaga + 5, "~pof:0.16", -11, bije=False); [(e(Z.sciaga + k, "~pof:0.09", -9 - i, tempo=1.25, bije=False), e(Z.sciaga + k, "~tkanina:0.12:%d" % (7 + i), -19, bije=False)) for i, k in enumerate((14, 20))]
    T = Z.lza - Z.odchodzi + 2; ile = 9; kroki([Z.odchodzi + T * (1 - (1 - n * 0.46 / 4.45) ** 0.8) for n in range(ile + 1)], 250, -9); e(Z.odchodzi + 6, "~skrzyp:12:290:0.34", -23, pan=0.35, bije=False)
    e(Z.lza + 5, "~lza", -15, sala=0.5, bije=False)
    # cisza: pięść w pierś, łapy jedna na drugiej (jednego miejsca brakuje), mama, szalik po ladzie, bezruch, koszulka, podmuch
    s = "cisza"; [(e(f, "~bum:66:0.30", -7), e(f, "syn_klap", -10, tempo=0.8, cieplo=0.6)) for f in (od("g18") + 14, do("g18") - 14)]
    for i, k in enumerate((0, 3, 4, 5, 6, 7, 9)): e(Z.dlonie + k, "~klaps:%d" % (60 + i), -9 + (i == 0) * 3 - 0.8 * i, tempo=0.62 + 0.09 * i, dl=0.12, bije=False, pan=0.25 * (-1) ** i); e(Z.dlonie + k, "~bum:%d:0.22" % (70 + 9 * i), -8 - i)
    kroki([U(s, 2) + 6 + 8 * i for i in range(5)], 260, -15, 1.5, 0.18, 0.1)
    e(Z.przesuwa - 2, "~suwa:0.62", -13, bije=False); e(Z.przesuwa, "~tkanina:0.4:8", -20, bije=False)
    e(Z.oddaje - 3, "~tkanina:0.32:9", -12, bije=False, pan=0.2); e(Z.oddaje, "~pof:0.18", -8, bije=False); e(Z.oddaje, "syn_tok", -20, tempo=0.6, dl=0.1)
    b = Z.rusza; cios(b, 4, db=-3); e(b, "~zamach:0.10", -9, koniec=True, bije=False); swist(b + 1, -3, 0.6, 2800); e(b, "lod_wiatr", -7, dl=0.9, wy=0.5); e(b, "syn_furkot", -11, dl=0.4, tempo=0.8, cieplo=0.4); snieg(b, 270, 3.4, 0.36, -7); e(b + 1, "syn_turla", -19, tempo=1.7, slizg=(1.9, 0.9), dl=0.6, bije=False)
    # pagorek: cztery kroki, coraz wolniej; „plop”; cztery łapy z prawej; szalik po śniegu
    s = "pagorek"; a = S.SCENY[s]["od"]; kroki([a + (Z.siada_maly - a - 9) * (1 - (1 - n / 4) ** (1 / 1.5)) for n in range(5)], 280, -12, 1.0, 0.18)
    e(Z.siada_maly, "~pof:0.2", -10, bije=False); snieg(Z.siada_maly, 290, 1.5, 0.3, -9)
    kroki([Z.siada_kotek - 18 + 13 * (1 - (0.95 * k / 6.4) ** (1 / 1.3)) for k in range(6, 0, -1)], 300, -13, 2.6, 0.24, 0.3); snieg(Z.siada_kotek, 310, 3.6, 0.4, -7, 0.2); e(Z.siada_kotek, "~pof:0.24", -12, tempo=0.7, bije=False, pan=0.2)
    e(od("g23") - 8, "gra_o_niuch", -21, tempo=1.7); e(Z.podaje - 3, "~tkanina:0.36:10", -14, bije=False); snieg(Z.podaje + 2, 312, 1.4, 0.24, -14)
    # wspomnienie: trybuny huczą z daleka jak zza szyby, konfetti; potem gaśnie światło po świetle
    b = Z.puchar; e(b, "tlum_ryk", -8, dl=1.4, wy=0.03, sala=0.8, gora=1500, bije=False); e(b, "tlum_klaszcze", -17, dl=1.35, wy=0.03, sala=0.6, gora=2200, bije=False); [e(b + 1 + 5 * i, "pop", -21, tempo=1.1 + 0.1 * i, pan=0.5 * (-1) ** i, sala=0.6) for i in range(4)]
    for i, k in enumerate((0, 1.5, 3)): e(Z.pusto + k, "~gasnie", -5 - 2 * i, tempo=(1.0, 0.9, 0.8)[i], sala=0.7, pan=(-0.5, 0.5, 0)[i], bije=False)
    # jedenascie: dwie kreski w śniegu, szalik jak w odcinku 1, łapa na głowie, szybki obrót, gong, już ich nie ma
    for i in (0, 1): e(Z.rysuje + 14 * i, "~kreska:0.27:%d" % (i + 1), -9, bije=False, pan=(-0.15, 0.15)[i])
    b = Z.owija; [e(b + k, "~tkanina:%.2f:%d" % (d, 20 + i), db, bije=False) for i, (k, d, db) in enumerate(((-2, 0.24, -11), (3, 0.3, -13), (8, 0.24, -18)))]; e(od("g30") - 4 if od("g30") - b > 10 else b + 7, "~pof:0.14", -13, bije=False)
    swist(od("g33") - 2, -16, 0.16, 2600, 0.2)
    e(Z.gong, "~gong:98", -4, sala=0.55, gora=1700, dl=4.6, wy=2.6, bije=False); snieg(Z.gong + 5, 320, 1.0, 0.12, -14); snieg(Z.gong + 6, 321, 2.6, 0.18, -13, 0.2)
    b = Z.pedza; e(b, "~zamach:0.09", -7, koniec=True, bije=False); cios(b, 3, db=-4); swist(b + 1.5, -5, 0.5, 3200); e(b, "sonic_przelot", -9, dl=0.5, wy=0.3); snieg(b, 330, 3.2, 0.4, -5); e(b + 1, "lawina_sniezna", -17, dl=0.5, wy=0.3)
    # brama: łańcuchy przez całe opadanie, galop, łzy, barki, osiem rękawic i jedno pióro, poślizg, czytanie w ciszy
    s = "brama"; b = Z.opada; e(b - 4, "~drewno:310", -9, sala=0.3); e(b, "wrota_trzask", -13, dl=0.8, wy=0.3, sala=0.3); e(b, "~lancuch:%.2f:8:13" % ((Z.trzyma - b) / KL), -9, sala=0.25, bije=False, wy=0.01)
    a = U(s, 2)
    for i in range(int((U(s, 3) - a) / 8) + 1):
        for k, w in ((0, 0), (1.6, -2), (3.1, 1)): f = a + 8 * i + k; x = (f - a) / 44; f < U(s, 3) and (e(f, "krok", -15 + 6 * x + w, tempo=0.75, cieplo=0.7), snieg(f, 340 + 3 * i, 2.6, 0.12, -13 + 6 * x + w))
    e(a, "syn_furkot", -17, dl=1.2, tempo=1.1, wy=0.2); a = U(s, 3); e(a + 2, "~fontanna:0.9", -18, bije=False); [e(a + f, "krok", -7, tempo=0.5, cieplo=1.0) for f in (2, 8)]
    b = Z.trzyma; cios(b, 6, db=-1); e(b, "br_uderzenie", -3, dl=0.7, cieplo=0.8); e(b, "skala_klap", -3, dl=0.6); e(b, "wrota_trzask", -6, tempo=0.8, dl=0.9, wy=0.4); e(b + 2, "~skrzyp:21:120:0.5", -9, bije=False); [e(b + 3 + 1.3 * i, "~klaps:%d" % (80 + i), -13 - 0.4 * i, tempo=0.8, dl=0.08, pan=0.5 * (-1) ** i, bije=False) for i in range(8)]; e(b + 15, "syn_plim", -21, tempo=1.5)
    b = Z.hamuje; e(b, "~smyk:0.62", -2, bije=False, pan=-0.2, slizg=(1.1, 0.9)); e(b + 5, "~czapa", -11, tempo=1.3, pan=0.3); [snieg(b + 15 + 4 * i, 360 + i, 1.2, 0.14, -19 - 2 * i, 0.3) for i in range(3)]; e(Z.czyta + 10, "~mrug:1300", -14, bije=False, sala=0.1)
    # waga2: trzy ciężary, licznik goni; hop; wszystko gaśnie i ten sam buczek; śnieg trzeszczy, spada; „ping”
    s = "waga2"
    for i, (b, sila, dl, ok) in enumerate(((Z.w_kotek, 3, 0.26, 1.0), (Z.w_goryl, 5, 0.30, 1.2), (Z.w_dama, 5, 0.42, 1.8))): cios(b, sila, db=(-2, 0, -1)[i]); e(b, "~drewno:%d" % (300, 200, 240)[i], -6, sala=0.2); e(b, "~skrzyp:%d:%d:0.24" % (30 + i, (260, 150, 180)[i]), -11, bije=False); e(b + 1, "~licznik:%.2f:%.1f:%d" % (dl, ok, (620, 700, 780)[i]), -9 + i, bije=False); e(b + 1 + dl * KL, "~dzwonek", -16 + 2 * i, dl=0.5, wy=0.3, tempo=(0.84, 0.94, 1.06)[i], bije=False)
    [e(Z.w_dama + 0.7 * j, "~klaps:%d" % (90 + j), -10, dl=0.06, pan=0.5 * (-1) ** j, bije=False) for j in range(8)]; e(Z.w_dama + 7, "syn_koty_hej", -11, dl=0.9, wy=0.1); e(Z.w_dama + 8, "syn_koty_gol", -16, dl=1.0, wy=0.02)
    snieg(U(s, 2) + 3, 370, 1.0, 0.12, -13); e(Z.w_maly - 5, "~sprezyna:330:0.16", -15, bije=False); e(Z.w_maly, "~pof:0.14", -8, bije=False); e(Z.w_maly, "~prad:0.55", -15, bije=False); buczek(Z.w_maly)
    b = Z.skrzypi; e(b, "~lod:%.2f:3" % ((Z.spada - b) / KL), -9, bije=False); e(b, "gra_o_lod_peka", -13, dl=0.3); e(b + 4, "~suwa:0.36", -13, bije=False); e(Z.spada, "~czapa", -2); snieg(Z.spada, 380, 3, 0.4, -7)
    e(Z.RAZY, "~ping", -2, sala=0.35, bije=False, wy=0.8)
    e(U(s, 4) + 6, "syn_tok", -15, tempo=0.9); e(U(s, 4) + 6, "~pof:0.1", -14, bije=False); [e(U(s, 4) + 10 + 3 * i, "~cyfra:%d" % (520 - 40 * i), -20 - 2 * i, bije=False) for i in range(3)]
    e(od("g39") - 1, "~drewno:240", -4, sala=0.1); cios(od("g39") - 1, 3, db=-3)
    b, c = Z.mnozy, Z.SWIATLO; e(b, "~licznik:%.2f:2.4:520" % ((c - b) / KL), -7, bije=False); narasta(c, (c - b) / KL, -7, 3.0); cios(b, 4)
    cios(c, 6); e(c, "supernowa", -4, dl=1.1, wy=0.7); e(c, "wrota_trzask", -6, tempo=1.4, dl=0.6); e(c, "~lancuch:0.5:26:34", -10, bije=False); e(c + 2, "syn_fiu", -14, slizg=(0.7, 1.6), dl=0.5); e(c, "tlum_ryk", -7, dl=1.7, wy=0.8); e(c, "gra_trybuny_gol", -9, dl=1.6, wy=0.8); [e(c + 1 + 2.2 * i, "pop", -10, tempo=0.9 + 0.1 * i, pan=0.6 * (-1) ** i) for i in range(6)]
    # zapisani: ten sam stempel i dzwonek; koszulki wysypują się zza pleców; druga jedenastka; ogony; kosmos; ostatni kadr wraca do pierwszego
    s = "zapisani"; cios(Z.pieczatka2, 3); e(Z.pieczatka2, "~stempel:1.0", 0, bije=True); e(Z.pieczatka2 + 3, "~dzwonek", -13, dl=1.2, wy=0.6, bije=False)
    [e(U(s, 2) + 40 + 5 * i, "~pof:0.12", -15 - (i % 2), tempo=1.1, pan=-0.3 + 0.2 * i, bije=False) for i in range(5)]; e(U(s, 2) + 36, "~tkanina:0.5:30", -17, bije=False)
    e(Z.numery - 1, "~tkanina:0.24:31", -13, bije=False); e(Z.numery + 4, "~zip:0.12", -15, bije=False); e(Z.numery + 8, "syn_plim", -14)
    e(U(s, 4), "~ogony:9:0.5", -17, bije=False, sala=0.4); e(U(s, 5) + 2, "~tkanina:0.4:32", -17, bije=False)
    b = Z.kosmos; e(b - 1, "~tkanina:0.26:33", -11, bije=False); cios(b, 3, db=-2); e(b, "~kosmos:0.9", -11, bije=False); e(b, "gra_o_zapala", -10, tempo=0.8, sala=0.3); e(b, "syn_dzyn", -11, tempo=0.8, sala=0.3); e(b + 7, "syn_fiu", -16, slizg=(0.8, 1.5), dl=0.3); e(b + 9, "syn_koty_hej", -11, dl=0.8, wy=0.2)
    e(do("g44") + 1, "~dzwonek", -11, dl=1.2, wy=0.8, bije=False); cyfry(Z.pytanie, S.N - 0.2, -14)


# ------------------------------------------------------------------ poziomy
def sila_wiatru():  # klatka, dB: wiatr rośnie tam, gdzie nikt nic nie mówi
    c = Z; return [(0, -7), (c.pieczatka, -9), (c.pieczatka + 3, -60), (U("druzyna", 1) - 1, -60), (U("druzyna", 1), -11), (c.narada - 4, -10), (c.narada + 6, -4), (od("g10") - 4, -6), (c.roleta, -9), (c.klask, -6), (od("g11"), -9), (c.ogon, -9), (U("dziewiec", 5) + 4, -5), (c.milczy + 4, 0), (c.spuszcza, 0), (c.oczka, -4), (od("g15") - 4, -8), (od("g16") - 14, -5), (do("g17"), -7), (c.odchodzi, -5), (c.lza, -1), (c.lza + 8, 3), (U("cisza", 1) - 1, 2), (U("cisza", 1), -10), (c.dlonie + 6, -8), (od("g20"), -5), (c.przesuwa, -5), (do("g21"), -4), (c.pustka, -1.5), (c.pustka + 34, -1.5), (od("g22"), -5), (c.rusza, 5), (c.rusza + 11, 4), (U("pagorek", 1), 0), (c.siada_maly, -1), (od("g23") - 4, -4), (do("g25") + 4, -5), (od("g26") - 6, 0), (do("g26"), -4), (U("wspomnienie", 1) - 1, -3), (U("wspomnienie", 1), -60), (U("jedenascie", 1) - 1, -60), (U("jedenascie", 1), -5), (od("g29"), -8), (c.cienie, -3), (od("g30") - 4, -7), (do("g31"), -8), (c.gong, -4), (c.pedza, 4), (U("brama", 1) - 1, 2), (U("brama", 1), -5), (c.opada, -8), (c.trzyma, -10), (c.hamuje, -9), (od("g37"), -8), (c.czyta, -4), (U("brama", 5) - 1, -4), (U("waga2", 1), -13), (c.w_maly - 1, -13), (c.w_maly + 12, -9), (c.RAZY - 1, -9), (c.RAZY, -14), (c.mnozy, -16), (c.SWIATLO, -60), (U("zapisani", 5), -60), (U("zapisani", 6) - 1, -20), (U("zapisani", 6), -8), (S.N, -7)]


WIATR_DB = -32.0  # głośność wiatru przy 0 dB w tabeli wyżej
CICHO = dict(g15=1.0, g16=0.5, g23=0.5, g25=0.5, g28=1.0, g38=1.0)  # o ile dB głośniej szepty
JASNIEJ = dict(g38=(190, 13.0))  # szept kapibary leży prawie cały poniżej 300 Hz, a tego głośnik telefonu nie zagra: odcięcie dołu (Hz) i podgłośnienie reszty (dB)
USTAP = dict({i: 6 for i in _G}, g27=10, g06=3, g07=4, g18=3, g35=3, g36=3, g39=2, g40=4)  # o ile dB muzyka ustępuje pod kwestią
PASMO = dict({i: 4 for i in _G}, g27=7, g06=2, g07=3, g18=3, g35=3, g36=3, g39=3)  # o ile dB jeszcze w samym paśmie mowy, w muzyce i w efektach
RUCH = dict()  # muzyka scena po scenie, dB
CEL = -14.0  # LUFS całości: rozmowa potrzebuje oddechu, więc o 2 dB ciszej niż w odcinkach 1 i 2


def bez_muzyki():  # od, do: tu muzyki nie ma, zostaje wiatr
    return [(Z.milczy, Z.spuszcza + 24, 0.0), (Z.pustka, Z.oddaje - 1, 0.0), (Z.w_maly, Z.RAZY - 0.2, 0.0)]


def skladaj():
    ef = np.zeros((N, 2)); W.LISTA.clear(); lista()
    for x in W.LISTA:
        a, przed = PROMO.dzwiek(x); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); a = a[:max(0, N - p)]; ef[p:p + len(a)] += a
    return ef


def main(gdzie=""):
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); wczytaj = lambda n: np.load(os.path.join(D, n)).astype(np.float64); czas = np.arange(N) / R * KL
    gl = wczytaj("glosy_surowe.npy"); mu = wczytaj("muzyka_surowa.npy") if os.path.exists(os.path.join(D, "muzyka_surowa.npy")) else np.zeros((N, 2)); mu = np.concatenate([mu, np.zeros((max(0, N - len(mu)), 2))])[:N]
    mu = W.uciszaj(mu, bez_muzyki()); wi = wiatr() * W.krzywa(sorted(sila_wiatru())) * 10 ** (WIATR_DB / 20); ef = 0.42 * skladaj(); t, g = W.okna(CICHO, 1, 1, 2); gl = gl * 10 ** (np.interp(czas, t, g) / 20)[:, None]
    for i, (hz, d) in JASNIEJ.items():
        q = next(q for q in S.GLOSY if q["id"] == i); a, b = P(q["od"] - 1), P(q["do"] + 6); k = R // 50; m = np.interp(np.arange(b - a), [0, k, b - a - k, b - a], [0, 1, 1, 0])[:, None]
        gl[a:b] = gl[a:b] * (1 - m) + sosfiltfilt(butter(4, hz, "high", fs=R, output="sos"), gl[a:b], axis=0) * 10 ** (d / 20) * m
    b = sorted((q["od"], q["do"]) for q in S.GLOSY); mu = 0.34 * mu * W.ustepuje(1.0, USTAP); pkt = [x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH.get(k, 0)), (s["do"] - 0.5, RUCH.get(k, 0)))]; mu *= W.krzywa(pkt); ef *= W.ustepuje(0.5, USTAP); wi *= W.ustepuje(0.35, USTAP)
    ef = garb(ef, 2600, 2) - 0.5 * sosfiltfilt(butter(2, 75, "low", fs=R, output="sos"), ef, axis=0); mu, ef, wi = (W.wneka(x, *W.okna(PASMO)) for x in (mu, ef, wi)); ef = ef + wi
    s = gl + mu + ef; s = sosfilt(butter(2, 30, "high", fs=R, output="sos"), s, axis=0); wzm = 1.0
    for _ in range(6):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * wzm; kol = 0.60; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = W.ogranicz(x); L = W.lufs(y); wzm *= 10 ** ((CEL - L) / 20)
    wavfile.write(os.path.join(D, gdzie, OD.NAZWA + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("%s.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, dźwięków %d, wzmocnienie %.1f dB, ogranicznik najwyżej %.1f dB" % (OD.NAZWA, len(y) / R, W.lufs(y), W.szczyt(y), len(W.LISTA), 20 * math.log10(wzm), 20 * math.log10(w.min())))
    d = lambda x, a, b: 10 * math.log10((x[P(a):P(b)] ** 2).mean() + 1e-9)
    for k, sc in S.SCENY.items(): print("  %-12s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, *(d(x, sc["od"], sc["do"]) for x in (y, mu * wzm, ef * wzm, gl * wzm))))
    print("  cisze:", "  ".join("%d–%d: %.0f dB" % (a, b, d(y, a, b)) for a, b, _ in S.CISZA))


if __name__ == "__main__":
    main(*sys.argv[1:2])
