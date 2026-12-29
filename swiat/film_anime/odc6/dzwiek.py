# -*- coding: utf-8 -*-
"""Ścieżka odcinka 6: błoto, bramka z patyków, szalik, deszcz na kartonie, burza i jedno podanie w zupełnej ciszy; do tego miks z muzyką i głosami.
PYTHONUTF8=1 python -B swiat/film_anime/odc6/dzwiek.py wszystko → CAŁY DŹWIĘK OD NOWA jednym poleceniem: czas słów z nagrań, muzyka (tylko zmienione części), efekty, miks, pomiary, pliki do posłuchania (kod 1: coś jest źle)
PYTHONUTF8=1 python -B swiat/film_anime/odc6/dzwiek.py        → efekty i miks: robocze/film_anime6/dzwiek/film_anime6.wav (48 kHz, stereo), muzyka.wav, efekty.wav, glosy.wav i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/odc6/dzwiek.py miks   → sam miks z gotowych ścieżek (około minuty): po wymianie kwestii na tak samo długą wystarczy to
PYTHONUTF8=1 python -B swiat/film_anime/odc6/dzwiek.py posluchaj → z gotowego miksu: odcinek6_dzwiek.mp3, _opis.txt (co kiedy słychać), _na_komputer.mp4 i _na_telefon.mp4 (ciemna plansza z napisami, bo obrazu jeszcze nie ma)
PYTHONUTF8=1 python -B swiat/film_anime/odc6/dzwiek.py brzmienia → każdy nowy dźwięk osobno do robocze/film_anime6/dzwiek/brzmienia/ (do posłuchania i pomiaru)
Po zmianie długości kwestii: najpierw głosy ułożone na nowym planie (glosy_surowe.npy i glosy.json), potem `dzwiek.py wszystko`. Czas bierze się wyłącznie ze scenariusza i chwile.py. Dopóki nie ma glosy_surowe.npy, w miejscach kwestii jest cisza, a muzyka i tła ustępują tak samo.
O ile muzyka ustępuje pod którą kwestią, liczy się samo (dopasuj): tylko tyle, żeby mowa była CEL_MOWY dB nad resztą.
Od PODANIE do STRZAL21 nie ma ani jednej próbki dźwięku. Kopnięcia i „pof” idą osobną ścieżką (pof_surowe.npy), której mowa nie ścisza: „THREAD!!” pada w tej samej klatce co kopnięcie, dlatego huk jest tam krótki i zostawia miejsce na słowo.
Kopnięcia czarnego (S.SERIA) zaczynają się dokładnie tą samą próbką „pof” co u małego w odcinkach 4 i 5 i z każdym razem jest w nich mniej „pof”, a więcej huku."""
import ast, functools, importlib.util, json, math, os, subprocess, sys, zlib
os.environ["ODC"] = "6"; [os.environ.setdefault(_w, "2") for _w in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS")]
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduły z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402


def _wczytaj(nazwa, *p): q = importlib.util.spec_from_file_location(nazwa, os.path.join(*p)); m = importlib.util.module_from_spec(q); q.loader.exec_module(m); os.environ["ODC"] = "6"; return m


C = _wczytaj("chwile_odc6", TU, "chwile.py"); _plan = sys.modules.pop("plan", None); D3 = _wczytaj("dzwiek_odc3", OD.WSP, "odc3", "dzwiek.py"); sys.modules["plan"] = _plan  # film promocyjny ma własny plan.py
import numpy as np  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.signal import butter, sosfilt, sosfiltfilt  # noqa: E402
W, O2, PROMO, garb = D3.W, D3.O2, D3.PROMO, D3.garb
R, KL, N, P, D = W.R, W.KL, W.N, W.P, W.D
e, cios, swist, narasta, snieg, buczek, Z, od, do, U, slowo, wyraz = W.e, W.cios, W.swist, W.narasta, D3.snieg, D3.buczek, D3.Z, D3.od, D3.do, D3.U, C.slowo, C.wyraz
_pas, _tony, _trzaski, _tarcie, _rezonans = O2._pas, O2._tony, D3._trzaski, O2._tarcie, O2._rezonans
assert D3.S is S and "film_anime6" in D


def _pozycz(plik, *nazwy, **ns):  # pojedyncze funkcje z odcinka 4; całego pliku nie da się wczytać, bo jego chwile są z innego scenariusza
    t = open(plik, encoding="utf-8").read(); g = dict(ns)
    for q in ast.parse(t).body:
        if isinstance(q, ast.FunctionDef) and q.name in nazwy: exec(compile(ast.Module([q], []), plik, "exec"), g)
    return [g[n] for n in nazwy]


# ------------------------------------------------------------------ nowe dźwięki, wszystkie liczone
_wez = PROMO.wez; SNIEG_DB = {}
nasze4, miekki_snieg, zbij = _pozycz(os.path.join(OD.WSP, "odc4", "dzwiek.py"), "nasze", "miekki_snieg", "zbij", np=np, R=R, N=N, P=P, od=od, do=do, functools=functools, zlib=zlib, _pas=_pas, _tony=_tony, _trzaski=_trzaski, PROMO=PROMO, sosfiltfilt=sosfiltfilt, butter=butter, _wez=_wez, SNIEG_DB=SNIEG_DB)
jeden = lambda y: y / (np.abs(y).max() + 1e-12)


def _jedzie(q, f0, f1, dl, moc=1.0): return np.sin(2 * np.pi * np.cumsum((f0 + (f1 - f0) * np.clip(q / dl, 0, 1) ** moc) * (q > 0)) / R)  # ton, który jedzie z f0 do f1 przez dl sekund; rusza od zera, więc bez trzasku


def _krople(y, r, ile, t0, t1, f0, f1, g):  # krople błota albo wody: krótkie bąbelki, każdy jedzie w górę
    n = len(y)
    for _ in range(int(ile)): b = int(r.uniform(t0, t1) * R); m = min(int(0.05 * R), n - b); q = np.arange(max(0, m)) / R; hz = r.uniform(f0, f1); m > 99 and y.__setitem__(slice(b, b + m), y[b:b + m] + g * r.uniform(0.3, 1) * _jedzie(q, hz, hz * 1.7, 0.03) * np.exp(-q * 95))


def _kociak(n, hz, r, formanty=((1050, 1.0, 5), (1850, 0.7, 7), (3300, 0.45, 8)), szum=0.12):  # głosik: krtań (piła) przez trzy formanty; hz: tablica wysokości
    p = 2 * np.mod(np.cumsum(hz) / R, 1) - 1 + szum * r.standard_normal(n); return sum(g * _rezonans(p, f, q) for f, g, q in formanty)


@functools.lru_cache(None)
def nasze(nazwa):  # „~nazwa:liczby” → próbki mono albo None, gdy dźwięk jest z wcześniejszych odcinków
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(zlib.crc32(nazwa.encode())); os_ = lambda dl: (int(dl * R), np.arange(int(dl * R)) / R); szum = lambda n: r.standard_normal(n)
    if c[0] == "chlup":  # jak duży (1 kociak, 2 szop, 3 mamut), ziarno: łapa wpada w błoto: dół się zapada, błoto zamyka się z bąblem, lecą krople
        m = a[0]; n, t = os_(0.34 + 0.10 * m); s = 0.045 * m ** 0.5; q = np.maximum(0, t - s); z = jeden(_pas(szum(n), 260 / m ** 0.4, 2600 / m ** 0.3))
        y = np.tanh(1.6 * _jedzie(t, 230 / m ** 0.6, 95 / m ** 0.5, 0.05)) * np.exp(-t * 24 / m ** 0.4) + 0.95 * (t >= s) * _jedzie(q, 185 / m ** 0.5, 620 / m ** 0.5, 0.075 * m ** 0.4, 1.4) * np.exp(-q * 30 / m ** 0.3) * np.minimum(1, q / 0.004)
        y += 0.8 * z * np.exp(-t * 34 / m ** 0.4) * (1 + 0.5 * np.sin(2 * np.pi * 31 * t)) + 0.45 * z * np.exp(-((t - s - 0.05) / 0.028) ** 2); _krople(y, r, 3 + 2 * m, 0.07, 0.20 + 0.06 * m, 700, 2100, 0.22)
    elif c[0] == "plask":  # jak duży, ziarno: płasko o błoto: klaśnięcie, tąpnięcie, rozbryzg
        m = a[0]; n, t = os_(0.30 + 0.09 * m); y = jeden(_pas(szum(n), 420 / m ** 0.3, 5200)) * np.exp(-t * 66 / m ** 0.5) + 0.85 * np.tanh(2 * _jedzie(t, 235 / m ** 0.4, 78 / m ** 0.4, 0.06)) * np.exp(-t * 26 / m ** 0.3)
        y += 0.45 * jeden(_pas(szum(n), 220, 1700)) * np.exp(-t * 20) * np.minimum(1, t / 0.012); _krople(y, r, 5 + 4 * m, 0.04, 0.24 + 0.05 * m, 900, 3200, 0.20)
    elif c[0] == "mlask":  # jak duży, ziarno: kalosz wychodzi z błota: ssie coraz wyżej i puszcza z cmoknięciem
        m = a[0]; dl = 0.19 * m ** 0.4; n, t = os_(dl + 0.13); x = np.clip(t / dl, 0, 1); q = np.maximum(0, t - dl); y = 1.5 * jeden(jeden(PROMO._pasma(n, lambda x: 240 * 2 ** (2.4 * x ** 1.5) / m ** 0.4, 0.5, int(a[1]) % 91)) * (0.35 + 0.65 * x) * np.minimum(1, t / 0.03) * (t < dl) * (0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(22 + 34 * x) / R)))
        y += 1.1 * np.sin(2 * np.pi * np.cumsum((150 + 360 * np.exp(-q * 75)) / m ** 0.35 * (q > 0)) / R) * np.exp(-q * 42) + 0.3 * np.minimum(1, q / 0.0015) * _pas(szum(n), 900, 5000) * np.exp(-q * 190)
    elif c[0] == "brzuch":  # długość, ziarno: na brzuchu po błocie: mokry szum, bąble pod spodem
        n, t = os_(a[0]); x = t / a[0]; m = _pas(szum(n), 3, 15, 1); v = np.minimum(1, t / 0.05) * (1 - x) ** 0.55; y = jeden(_pas(szum(n), 170, 1500) * np.maximum(0.15, 1 + 0.55 * m / m.std())) * v + 0.4 * jeden(_pas(szum(n), 1400, 6000)) * v ** 1.6 + 0.35 * jeden(_pas(szum(n), 55, 220)) * v; _krople(y, r, 16 * a[0], 0.02, max(0.05, a[0] - 0.06), 260, 900, 0.30)
    elif c[0] == "patyki":  # ile, ziarno: patyki sypią się na siebie, coraz gęściej i ciszej
        n, t = os_(0.62); y = np.zeros(n); b, k = 0.0, 0.085
        for i in range(int(a[0])): q = t[:n - int(b * R)]; hz = r.uniform(360, 1050); y[int(b * R):] += (1 - 0.09 * i) * (_tony(q, hz, ((1, 1, 62), (2.76, 0.5, 95), (5.4, 0.25, 150))) + 0.5 * _pas(szum(len(q)), 1200, 6500) * np.exp(-q * 380)); b += k * r.uniform(0.6, 1.3); k = max(0.022, k * 0.80)
    elif c[0] == "galaz":  # sucha gałąź pęka: trzy trzaski tuż po sobie i głuche drewno
        n, t = os_(0.5); y = 0.6 * np.tanh(2 * _jedzie(t, 190, 70, 0.05)) * np.exp(-t * 24)
        for o, g, hz in ((0, 1, 330), (0.013, 0.6, 520), (0.024, 0.85, 410), (0.047, 0.35, 760)): q = np.maximum(0, t - o); y += g * (t >= o) * (1.2 * _pas(szum(n), 700, 9000) * np.exp(-q * 230) + _tony(q, hz, ((1, 1, 40), (2.7, 0.6, 62), (5.1, 0.4, 95))))
    elif c[0] == "wiadro":  # ziarno: łapą w blaszane wiadro
        n, t = os_(0.42); y = _tony(t, 236 * r.uniform(0.98, 1.02), ((1, 1, 13), (1.58, 0.7, 17), (2.36, 0.8, 22), (3.41, 0.5, 30), (5.1, 0.35, 45))) + 0.7 * _pas(szum(n), 900, 6000) * np.exp(-t * 260)
    elif c[0] in ("kubek", "miska"):  # ziarno: blaszany kubek z dwoma uszami; gliniana miska
        n, t = os_(0.55); hz, sk = (1180, ((1, 1, 11), (1.47, 0.5, 15), (2.32, 0.6, 21), (3.71, 0.4, 33), (5.2, 0.2, 50))) if c[0] == "kubek" else (870, ((1, 1, 17), (2.13, 0.5, 26), (3.4, 0.3, 44))); y = _tony(t, hz * r.uniform(0.985, 1.015), sk) + 0.35 * _pas(szum(n), 2000, 8000) * np.exp(-t * 420)
    elif c[0] == "mleko":  # długość: mleko leje się do miski, ton idzie w górę, bo miska się napełnia
        n, t = os_(a[0]); x = t / a[0]; m = _pas(szum(n), 5, 18, 1); y = jeden(PROMO._pasma(n, lambda x: 560 * 2 ** (1.15 * x), 0.36, 37)) * np.maximum(0.2, 1 + 0.4 * m / m.std()) + 0.22 * jeden(_pas(szum(n), 2400, 8000)); y = y * np.minimum(1, t / 0.05) * np.minimum(1, (a[0] - t) / 0.07); _krople(y, r, 34 * a[0], 0.02, max(0.05, a[0] - 0.05), 520, 1300, 0.30)
    elif c[0] == "szalik":  # długość, ziarno: długi szalik rozwija się i łopocze, coraz szybciej
        n, t = os_(a[0]); x = t / a[0]; q = np.mod(np.cumsum(6.5 + 9 * x) / R, 1); g = np.exp(-((q - 0.2) / 0.13) ** 2) + 0.35 * np.exp(-((q - 0.65) / 0.1) ** 2); y = jeden(_pas(szum(n), 320, 3400) * (g + 0.12)) + 0.45 * jeden(_pas(szum(n), 80, 300) * g); y *= np.sin(np.pi * np.clip(x, 0, 1)) ** 0.45
    elif c[0] == "lina":  # długość: skręcona wełna napina się jak lina: skrzypi coraz wyżej i coraz gęściej, urwane na końcu
        n, t = os_(a[0]); x = t / a[0]; p = _tarcie(n, lambda x: 15 + 62 * x ** 1.6, r, 0.42); y = sum(g * np.concatenate([_rezonans(p, hz * 2 ** (1.0 * k / 10), 11)[n * k // 10:n * (k + 1) // 10] for k in range(10)]) for hz, g in ((250, 1), (640, 0.8), (1500, 0.5))); y = jeden(y) * (0.35 + 0.65 * x) + 0.30 * np.sin(2 * np.pi * np.cumsum(196 * 2 ** (0.75 * x) * (1 + 0.012 * x * np.sin(2 * np.pi * 7 * t))) / R) * x ** 1.2 + 0.18 * jeden(_pas(szum(n), 600, 3500)) * x; y *= np.minimum(1, t / 0.06) * np.minimum(1, (a[0] - t) / 0.004)
    elif c[0] == "gryz":  # ziarno: zęby w wełnie: włókna puszczają jedno po drugim, potem pęka cały sznurek
        n, t = os_(0.42); y = 0.25 * jeden(_pas(szum(n), 300, 1800)) * (t < 0.2) * np.abs(np.sin(2 * np.pi * 13 * t))
        for k, o in enumerate((0, 0.050, 0.092, 0.127, 0.156, 0.180)): q = np.maximum(0, t - o); y += (0.4 + 0.07 * k) * (t >= o) * (_pas(szum(n), 1500, 8000) * np.exp(-q * 620) + np.sin(2 * np.pi * np.cumsum((520 + 70 * k) * (1 + 0.8 * np.exp(-q * 120)) * (q > 0)) / R) * np.exp(-q * 105))
        q = np.maximum(0, t - 0.2); y += (t >= 0.2) * (1.3 * np.sin(2 * np.pi * np.cumsum((165 + 560 * np.exp(-q * 55)) * (q > 0)) / R) * np.exp(-q * 21) + 0.8 * _pas(szum(n), 400, 5000) * np.exp(-q * 75))
    elif c[0] == "koralik":  # długość: piłka jedzie po napiętej nitce jak koralik: drobne stuknięcia coraz gęstsze, a nitka śpiewa coraz wyżej
        n, t = os_(a[0]); x = t / a[0]; w = np.floor(np.cumsum(13 + 50 * x ** 1.4) / R); i = np.flatnonzero(np.diff(w, prepend=-1) > 0); y = np.zeros(n); q = np.arange(int(0.05 * R)) / R; stuk = (np.sin(2 * np.pi * 1850 * q) + 0.6 * np.sin(2 * np.pi * 3300 * q)) * np.exp(-q * 150)
        for b in i: m = min(len(q), n - b); y[b:b + m] += stuk[:m] * (0.5 + 0.5 * x[b])
        y = jeden(y) + 0.45 * np.sin(2 * np.pi * np.cumsum(440 * 2 ** (1.0 * x)) / R) * np.minimum(1, t / 0.06) * (0.35 + 0.65 * x) + 0.20 * jeden(PROMO._pasma(n, lambda x: 1500 * 2 ** (1.3 * x), 0.5, 19)) * x; y *= np.minimum(1, (a[0] - t) / 0.006)
    elif c[0] == "wzdech":  # bramkarz w pudełku na prezent wzdycha: głos i powietrze, wszystko przez tekturę
        n, t = os_(0.62); x = t / 0.62; f0 = 262 * 2 ** (-0.85 * x); y = jeden(_kociak(n, f0, r, ((760, 1.0, 4), (1180, 0.7, 5), (2500, 0.25, 6)), 0.5)) * 0.8 + 0.7 * jeden(PROMO._pasma(n, lambda x: 1250 * 2 ** (-1.0 * x), 0.8, 5)); y = _pas(y * np.sin(np.pi * x ** 0.55) ** 1.1, 170, 2300)
    elif c[0] == "spiew":  # długość, ziarno: mały kociak śpiewa pod nosem swoje dwie nuty, „la la”, dwa razy, i czeka na odpowiedź; przez tekturę
        n, t = os_(a[0]); x = t / a[0]; hz, g = np.full(n, 440.0), np.zeros(n)
        for u, v, f in ((0.00, 0.14, 440.0), (0.15, 0.42, 592.0), (0.52, 0.66, 440.0), (0.67, 0.98, 592.0)): m = (x >= u) & (x < v); q = (x[m] - u) / (v - u); hz[m] = f * (1 - 0.06 * np.exp(-q * 14)) * (1 + 0.013 * np.sin(2 * np.pi * 6 * t[m]) * np.clip(q * 3 - 0.6, 0, 1)); g[m] = np.minimum(1, q / 0.10) ** 0.7 * np.minimum(1, (1 - q) / 0.22) ** 0.8
        y = _kociak(n, hz, r, ((950, 1.0, 5), (1500, 0.8, 6), (3100, 0.35, 8)), 0.07) * g; y = _pas(y, 230, 3300) + 0.3 * _rezonans(y, 420, 3)
    elif c[0] == "slon":  # długość: mamut trąbi: chropawo, w górę i z powrotem
        n, t = os_(a[0]); x = t / a[0]; f = 290 * (1 + 0.95 * np.sin(np.pi * x ** 0.62)) * (1 + 0.02 * np.sin(2 * np.pi * 34 * t)); p = np.tanh(3 * (2 * np.mod(np.cumsum(f) / R, 1) - 1)) + 0.25 * szum(n); y = sum(g * _rezonans(p, hz, q) for hz, g, q in ((720, 1, 3), (1480, 0.8, 4), (2600, 0.5, 5))) * (0.8 + 0.2 * np.sin(2 * np.pi * 34 * t)) * np.minimum(1, t / 0.03) * np.minimum(1, (a[0] - t) / 0.10)
    elif c[0] == "parasol":  # parasol się otwiera: powietrze, napięte płótno, zapadka
        n, t = os_(0.45); q = np.maximum(0, t - 0.13); y = 0.7 * jeden(PROMO._pasma(n, lambda x: 240 * 2 ** (2.2 * np.minimum(1, x * 3.2)), 0.7, 29)) * (t < 0.14) * (t / 0.14) ** 1.6 + (t >= 0.13) * (np.tanh(2 * _jedzie(q, 260, 135, 0.05)) * np.exp(-q * 22) + 0.6 * _pas(szum(n), 700, 5000) * np.exp(-q * 90)) + 0.4 * (t >= 0.16) * _tony(np.maximum(0, t - 0.16), 2300, ((1, 1, 160), (1.7, 0.6, 220)))
    elif c[0] == "balon":  # długość: mały nadyma się jak balon: gumowe piski coraz gęściej i coraz wyżej
        n, t = os_(a[0]); x = t / a[0]; p = _tarcie(n, lambda x: 9 + 30 * x ** 1.3, r, 0.2); y = sum(g * np.concatenate([_rezonans(p, hz * 2 ** (1.3 * k / 12), 14)[n * k // 12:n * (k + 1) // 12] for k in range(12)]) for hz, g in ((420, 1), (980, 0.8), (1900, 0.5))); y = jeden(y) * (0.4 + 0.6 * x) + 0.22 * jeden(PROMO._pasma(n, lambda x: 500 * 2 ** (1.6 * x), 0.6, 47)) * x; y *= np.minimum(1, t / 0.05) * np.minimum(1, (a[0] - t) / 0.02)
    elif c[0] == "zarowka":  # lampa zapala się: przekaźnik, dwa mrugnięcia prądu i cichnące szkło
        n, t = os_(0.9); br = sum(g * np.sin(2 * np.pi * 100 * k * t + k) for k, g in ((2, 1), (4, 0.6), (6, 0.5), (10, 0.3))); y = 0.8 * _pas(szum(n), 1200, 7000) * np.exp(-t * 420) + 0.9 * np.tanh(2 * _jedzie(t, 190, 85, 0.03)) * np.exp(-t * 42) + 0.22 * br * ((t < 0.067) | (t > 0.133)) * np.exp(-np.maximum(0, t - 0.133) * 4.5) + 0.35 * _pas(szum(n), 1500, 8000) * (t > 0.133) * np.exp(-np.maximum(0, t - 0.133) * 380) + 0.16 * _tony(np.maximum(0, t - 0.133), 2093, ((1, 1, 7), (2.01, 0.5, 11))) * (t > 0.133)
        y *= np.minimum(1, (0.9 - t) / 0.2)
    elif c[0] == "wlacznik":  # pstryk: dwie blaszki, nic więcej
        n, t = os_(0.08); h = lambda q, hz: (q >= 0) * (_pas(szum(n), 1500, 9000) * np.exp(-np.maximum(0, q) * 520) + 0.7 * np.sin(2 * np.pi * hz * q) * np.exp(-np.maximum(0, q) * 210)); y = 0.55 * h(t, 1650) + h(t - 0.016, 2350)
    else: return nasze4(nazwa)
    return jeden(y)


def wez(n):
    if n[0] != "~": return _wez(n)
    if n.startswith("~snieg"): return miekki_snieg(n)
    y = nasze(n)
    if y is None: return _wez(n)
    y = np.repeat(y[:, None], 2, 1)
    if n.startswith("~koralik"): x = np.linspace(-0.75, 0.75, len(y)); y = y * np.stack([np.minimum(1, 1 - x), np.minimum(1, 1 + x)], 1)  # jedzie przez cały ekran, od podającego do strzelca
    return y


PROMO.wez = wez


# ------------------------------------------------------------------ tła: krótkie pętle bez szwu, każda ma głośność 1, a poziom w czasie dają odcinki w tla()
DLP = 23 * R  # długość pętli


def _szumy(widma, ziarno):  # szum zamknięty w kole: (środek Hz, szerokość w oktawach, ile, falowań na pętlę, jak głębokich)
    r = np.random.default_rng(ziarno); f = np.fft.rfftfreq(DLP, 1 / R); w = np.zeros((DLP, 2)); t = np.arange(DLP) / DLP * 2 * np.pi
    for i, (sr, sz, m, kr, gl) in enumerate(widma):
        for k in (0, 1): y = np.fft.irfft(np.exp(-(np.log2(np.maximum(f, 1) / sr) / sz) ** 2) * np.exp(2j * np.pi * r.random(len(f))), DLP); w[:, k] += y / y.std() * m * (1 - gl + gl * np.sin(kr * t + i + 0.8 * k)) * (0.8 + 0.2 * np.sin((2 * kr + 3) * t + 2 * i))
    return w


def _padaja(ile, ziarna, ziarno, moc=2.2):  # deszcz pojedynczych kropel: ile na sekundę, z czego (lista krótkich dźwięków), rozrzucone w kole i na boki; moc: jak rzadko trafia się duża
    r = np.random.default_rng(ziarno); w = np.zeros((DLP, 2))
    for q in ziarna:
        x = np.zeros((DLP, 2)); m = int(ile * DLP / R / len(ziarna)); i = r.integers(0, DLP, m); g = r.random(m) ** moc; p = r.uniform(-0.8, 0.8, m)
        np.add.at(x, (i, 0), g * np.minimum(1, 1 - p)); np.add.at(x, (i, 1), g * np.minimum(1, 1 + p)); h = np.fft.rfft(q, DLP)
        for k in (0, 1): w[:, k] += np.fft.irfft(np.fft.rfft(x[:, k]) * h, DLP)
    return w


def _ziarno(hz, z, dl=0.12, klik=0.5, s=1): t = np.arange(int(dl * R)) / R; return np.sin(2 * np.pi * hz * t) * np.exp(-t * z) + klik * _pas(np.random.default_rng(s).standard_normal(len(t)), 1500, 8000) * np.exp(-t * 700)
def _babel(hz, z=60, dl=0.09): t = np.arange(int(dl * R)) / R; return _jedzie(t, hz, 1.8 * hz, 0.04) * np.exp(-t * z) * np.minimum(1, t / 0.002)


def _nagranie(czesci):  # nagrania gwaru ułożone w pętlę: (nazwa, zwolnienie, ile, strona); koniec każdej przenika się z jej początkiem
    w = np.zeros((DLP, 2))
    for nazwa, wol, g, pan in czesci:
        a = PROMO.wez(nazwa); a = np.stack([np.interp(np.arange(0, len(a) - 1, wol), np.arange(len(a)), a[:, k]) for k in (0, 1)], 1); a = a / a.std(); m = int(0.7 * R); k = np.linspace(0, 1, m)[:, None]; b = a[:-m].copy(); b[:m] = b[:m] * np.sqrt(k) + a[-m:] * np.sqrt(1 - k); ile = max(1, round(DLP / len(b))); j = np.linspace(0, len(b) * ile, DLP, endpoint=False) % len(b)
        w += g * np.stack([np.interp(j, np.arange(len(b)), b[:, q]) for q in (0, 1)], 1) * [1 - pan, 1 + pan]
    return w


PETLE = dict(  # nazwa → jak ją policzyć (dopiero, gdy jest potrzebna)
    wiatr=lambda: _szumy(((230, 0.45, 0.9, 2, 0.4), (430, 0.35, 1.0, 3, 0.45), (930, 0.25, 0.5, 5, 0.5), (2300, 0.5, 0.16, 4, 0.5), (690, 0.035, 0.5, 2, 0.8), (1040, 0.03, 0.26, 3, 0.9)), 61),  # dach: niski oddech i gwizd w szczelinach
    karton=lambda: jeden(_padaja(46, [_ziarno(h, z, 0.16, 0.25, i) for i, (h, z) in enumerate(((178, 42), (225, 48), (262, 45), (318, 55), (395, 62), (470, 70), (610, 85)))], 62)) * 9 + 0.55 * _szumy(((330, 0.6, 0.6, 2, 0.2), (2700, 0.9, 0.35, 3, 0.2)), 63),  # deszcz bębni o karton: głuche, pudełkowe stuknięcia
    deszcz=lambda: _szumy(((5200, 0.9, 0.9, 2, 0.15), (1500, 0.9, 0.6, 3, 0.15), (420, 0.7, 0.25, 2, 0.2)), 64) + jeden(_padaja(170, [_ziarno(h, 190, 0.05, 1.0, i) for i, h in enumerate((1300, 1900, 2600, 3500))], 65)) * 7 + jeden(_padaja(11, [_babel(h) for h in (420, 560, 690, 860)], 66)) * 5,  # deszcz na polu i w kałuży
    burza=lambda: _szumy(((3400, 1.2, 1.0, 2, 0.3), (900, 0.9, 0.9, 3, 0.35), (260, 0.7, 0.9, 5, 0.45), (75, 0.6, 0.7, 4, 0.4), (780, 0.05, 0.5, 5, 0.9)), 67) + jeden(_padaja(330, [_ziarno(h, 170, 0.06, 1.0, i) for i, h in enumerate((900, 1500, 2300, 3300))], 68)) * 8,  # ulewa w poprzek i wycie w bramce
    gluchy=lambda: _szumy(((140, 0.7, 1.0, 3, 0.4), (310, 0.4, 0.35, 5, 0.5)), 69),  # ta sama burza, gdy świat zwalnia: jak spod wody
    lato=lambda: _szumy(((700, 0.9, 0.55, 2, 0.35), (2600, 0.8, 0.18, 3, 0.3)), 70) + jeden(_ptaki(5, 71)) * 5 + 0.10 * _swierszcze(4300, 3, 72),  # łąka: powiew, ptaki, jeden świerszcz
    noc=lambda: 0.9 * _swierszcze(3900, 3, 73) + 0.6 * _swierszcze(4500, 2, 74) + _szumy(((420, 0.7, 0.35, 2, 0.3),), 75) + jeden(_zaby(76)) * 2.2,  # północ nad kałużą: świerszcze i jedna żaba
    swit=lambda: _szumy(((520, 0.8, 0.6, 2, 0.4), (1900, 0.7, 0.12, 3, 0.4)), 77) + jeden(_ptaki(2.2, 78)) * 4,  # świt: prawie nic, dwa ptaki
    hala=lambda: _szumy(((100, 0.02, 0.8, 1, 0.1), (200, 0.015, 0.5, 2, 0.2), (300, 0.012, 0.3, 1, 0.2), (260, 0.8, 0.7, 2, 0.2), (1200, 0.8, 0.12, 3, 0.2)), 79),  # pusty ciemny stadion pod jedną lampą, szatnia, tunel
    snieg=lambda: _szumy(((620, 0.8, 0.9, 2, 0.35), (260, 0.5, 0.7, 3, 0.4)), 80) + jeden(_padaja(26, [_ziarno(h, 260, 0.03, 1.0, i) for i, h in enumerate((2100, 3000, 4100))], 81)) * 1.6,  # mokry śnieg
    parasol=lambda: jeden(_padaja(60, [_ziarno(h, z, 0.09, 0.5, i) for i, (h, z) in enumerate(((520, 95), (660, 100), (830, 110), (1050, 120)))], 82)) * 8 + 0.4 * _szumy(((1700, 0.8, 0.6, 2, 0.2),), 83),  # deszcz na napiętym płótnie
    tlum=lambda: _nagranie((("tlum_szum", 1.0, 1.0, 0.0), ("tlum_szum", 0.83, 0.6, 0.25), ("gra_trybuny_tlo", 0.93, 0.7, -0.2))),  # wielki stadion
    male=lambda: _nagranie((("syn_koty_tlo", 1.12, 0.8, 0.2), ("syn_koty_tlo", 0.88, 0.7, -0.25))),  # małe trybuny
    zza=lambda: (lambda w: sosfiltfilt(butter(3, [70, 520], "band", fs=R, output="sos"), np.concatenate([w[-R:], w, w[:R]]), axis=0)[R:-R])(_nagranie((("tlum_szum", 1.0, 1.0, 0.0), ("gra_trybuny_tlo", 0.93, 0.7, -0.2)))))  # stadion słyszany przez ścianę


def _swierszcze(hz, ile, ziarno):  # ile ćwierknięć w serii; serie co mniej więcej sekundę, zamknięte w kole
    r = np.random.default_rng(ziarno); w = np.zeros((DLP, 2)); q = np.arange(int(0.030 * R)) / R; cw = np.sin(2 * np.pi * hz * q) * np.sin(np.pi * q / 0.030) ** 2; b = 0.0; pan = 0.4 * (-1) ** ziarno
    while b < DLP / R - 0.5: [w.__setitem__(slice(int((b + 0.042 * k) * R), int((b + 0.042 * k) * R) + len(cw)), w[int((b + 0.042 * k) * R):int((b + 0.042 * k) * R) + len(cw)] + cw[:, None] * [1 - pan, 1 + pan]) for k in range(ile)]; b += 0.62 * r.uniform(0.9, 1.15)
    return w / (w.std() + 1e-9)


def _ptaki(ile, ziarno):  # nagranie ptaszków w kawałkach, każdy gdzie indziej i trochę inaczej; ile razy na dziesięć sekund
    r = np.random.default_rng(ziarno); a = _wez("ptaszki"); w = np.zeros((DLP, 2)); m = int(ile * DLP / R / 10)
    for k in range(m): t0 = r.uniform(0, 1.0); y = a[int(t0 * R):int((t0 + r.uniform(0.3, 0.6)) * R)]; wol = r.uniform(0.85, 1.2); y = np.stack([np.interp(np.arange(0, len(y) - 1, wol), np.arange(len(y)), y[:, q]) for q in (0, 1)], 1); n = min(len(y), int(0.03 * R)); y[:n] *= np.linspace(0, 1, n)[:, None]; y[-n:] *= np.linspace(1, 0, n)[:, None]; b = int((k + r.uniform(0.1, 0.8)) * DLP / m); p = r.uniform(-0.6, 0.6); i = np.arange(b, b + len(y)) % DLP; w[i] += y * r.uniform(0.4, 1) * [1 - p, 1 + p]
    return w


def _zaby(ziarno):  # jedna żaba, trzy razy na pętlę: „kum, kum”
    r = np.random.default_rng(ziarno); w = np.zeros((DLP, 2)); n = int(0.17 * R); t = np.arange(n) / R; y = _pas((2 * np.mod(np.cumsum(108 + 34 * np.sin(np.pi * t / 0.17)) / R, 1) - 1) * (0.5 + 0.5 * np.sin(2 * np.pi * 52 * t)), 320, 1500) * np.sin(np.pi * t / 0.17) ** 0.6; y = jeden(y)
    for b in (3.1, 3.42, 11.6, 11.9, 12.2, 19.0, 19.33): i = int(b * R); w[i:i + n] += y[:, None] * [0.7, 1.0]
    return w


def tla():  # nazwa → [(od, do, dB na początku, dB na końcu, wejście, wyjście)], klatki; poza odcinkami tła nie ma
    q = lambda s: (S.SCENY[s]["od"], S.SCENY[s]["do"]); sc = lambda s, a, b=None, we=5, wy=5: (*q(s), a, a if b is None else b, we, wy); c = Z; T = {}
    def daj(n, *x): T.setdefault(n, []).extend(x)
    daj("hala", sc("lampa6", -3, None, 1, 4), sc("szatnia6", -8), sc("tunel6", -4)); daj("zza", sc("szatnia6", -6, -2), (q("tunel6")[0], c.ruszaja, 0, 5, 6, 4), (c.ruszaja, q("tunel6")[1], 5, 11, 4, 1))
    daj("wiatr", sc("dach6", 1, 4, 8, 3), sc("nikt6", 2, None, 1, 10), sc("komin6", 1, None, 6, 5), sc("druga_strona", 0, None, 5, 8), sc("razem6", 0, None, 8, 5), sc("notes6", 0, None, 4, 5), (q("sekret6")[0], c.daszek, 0, 0, 5, 20))
    daj("lato", sc("bloto6", 4, None, 2, 6), sc("trener6", 4, None, 6, 6), (q("koszulki6")[0], c.krople, 3, 1, 6, 10), sc("droga6", 2, -4, 3, 10), (q("mecz6")[0], c.TRZECH, 1, -3, 4, 30), (C.S.SERIA[5] - 4, C.S.SERIA[6], 6, 6, 3, 3), (q("kaluze6")[0], c.Gmamut, 2, 0, 6, 10))
    daj("deszcz", (c.krople + 10, C.DACH7, -6, 1, 8, 2), (c.cien7 + 18, q("koszulki6")[1], -4, 4, 10, 5), sc("kartka6", 3, None, 5, 4), (c.GRZMOT + 3, q("droga6")[1], -3, 4, 5, 1), (U("mecz6", 12) + 31, q("mecz6")[1], 2, 9, 4, 2), (q("podanie6")[0], c.zwalnia, 7, 7, 2, 2), (c.STRZAL21, q("podanie6")[1], 8, 4, 0.2, 5), (q("trening6")[0], C.S.SERIA[3] - 5, 6, 6, 5, 3), (C.S.SERIA[6], c.BUM + 6, 8, 8, 3, 12), (q("prawda6")[0], C.PARASOL9 + 6, 3, 3, 1, 3), (C.PARASOL9 + 6, q("prawda6")[1], 0, 1, 3, 4))
    daj("karton", sc("jedno6", 5, None, 3, 5), (c.spiewa, U("prawda6", 5), 2, 2, 3, 3)); daj("noc", sc("karton6", -9, None, 5, 4), (q("polnoc6")[0], c.szarzeje, 0, 0, 5, 3), (c.KOKARDA6, q("polnoc6")[1], 0, 0, 2, 3))
    daj("burza", (U("mecz6", 12), q("mecz6")[1], -14, 3, 30, 2), (q("podanie6")[0], c.TRZASK, 10, 12, 2, 1), (c.TRZASK, c.zwalnia, 12, 6, 1, 2), (c.STRZAL21, U("podanie6", 11), 14, 9, 0.2, 10), (U("podanie6", 11), U("podanie6", 13), 7, 1, 10, 20), (U("podanie6", 13), q("podanie6")[1], 1, 6, 20, 5)); daj("gluchy", (c.zwalnia, c.PODANIE, 10, 7, 3, 0.1), (q("nikt6")[0], U("nikt6", 3), 0, -6, 2, 4))
    daj("swit", sc("szalik6", 2, None, 8, 5), sc("sam6", 2, None, 5, 6), sc("miski6", -4, None, 6, 5)); daj("snieg", (C.S.SERIA[3] - 5, C.S.SERIA[5] - 4, 6, 6, 3, 3), (c.daszek - 12, C.DACH8, 4, 4, 16, 4), (C.DACH8, q("sekret6")[1], 0, -1, 4, 5)); daj("parasol", (c.parasol + 9, q("jedno6")[1], 2, 0, 3, 5), (c.cofa + 9, C.PARASOL9 + 6, -3, -3, 2, 3), (C.PARASOL9 + 6, c.spiewa, 4, 4, 3, 3), (U("prawda6", 5), q("prawda6")[1], 1, 1, 3, 4))
    daj("male", (U("droga6", 1), C.MECZE[0][2], -6, -2, 2, 2), (C.MECZE[1][0], C.MECZE[1][2], 1, 3, 2, 2), (q("mecz6")[0], c.TRZECH, 0, 2, 5, 4), (c.TRZECH, U("mecz6", 12), 3, 8, 4, 8), (U("mecz6", 12), q("mecz6")[1], 0, -4, 8, 2), (q("podanie6")[0], c.TRZASK, 5, 8, 2, 1), (c.STRZAL21, U("podanie6", 13), 10, 6, 0.2, 14), (U("podanie6", 13), q("podanie6")[1], -4, -8, 14, 5), (c.Gmamut, c.Gglowy, 6, 7, 2, 4))
    daj("tlum", (C.MECZE[2][0], C.MECZE[2][2], 2, 6, 2, 3), (c.Gglowy, c.Gosiem, 2, 4, 3, 4), (c.Gosiem, do("g078") + 4, 5, 8, 4, 5), (do("g078") + 4, q("kaluze6")[1], -3, -8, 5, 5), (q("gwizdek6")[0], c.GWIZDEK, 10, 12, 0.5, 0.2)); return T


TLO_DB = -36.0  # głośność każdego tła przy 0 dB w odcinkach wyżej


def _obwiednia(odc):  # odcinki → mnożnik co 1/8 klatki; gdzie dwa się spotykają, liczy się głośniejszy
    t = np.arange(S.N * 8 + 8) / 8; g = np.zeros(len(t))
    for a, b, x, y, we, wy in odc: g = np.maximum(g, np.clip(np.minimum((t - a + we / 2) / we, (b + wy / 2 - t) / wy), 0, 1) * 10 ** (np.interp(t, [a, max(b, a + 0.1)], [x, y]) / 20) * (t <= b + wy))
    return g


def tlo():  # wszystkie tła razem; każda pętla żyje tylko tyle, ile trwa jej dodanie
    w = np.zeros((N, 2), np.float32); czas = np.arange(N) / R * KL * 8
    for n, odc in tla().items():
        g = np.interp(czas, np.arange(S.N * 8 + 8), _obwiednia(odc)); i = np.flatnonzero(g > 1e-4); p = PETLE[n](); p = (p / p.std()).astype(np.float32); w[i] += p[i % DLP] * g[i, None].astype(np.float32) * 10 ** (TLO_DB / 20); del p, g, i
    return w


# ------------------------------------------------------------------ zdarzenia
POF_DB, _nr, HUKI = -1.0, [0], []  # HUKI: klatki wszystkich wystrzałów, dopisuje je huk()
def _z(): _nr[0] += 1; return _nr[0]
def chlup(f, m=1.0, db=-8.0, pan=0.0, **o): e(f, "~chlup:%.1f:%d" % (m, _z()), db, pan=pan, bije=False, **o)
def plask(f, m=1.0, db=-6.0, pan=0.0, **o): e(f, "~plask:%.1f:%d" % (m, _z()), db, pan=pan, bije=False, **o)
def mlask(f, m=1.0, db=-10.0, pan=0.0, **o): e(f - 0.19 * m ** 0.4 * KL, "~mlask:%.1f:%d" % (m, _z()), db, pan=pan, bije=False, **o)  # cmoknięcie wypada w klatce f
def brzuch(f, g, db=-6.0, pan=0.0): e(f, "~brzuch:%.2f:%d" % (max(0.12, (g - f) / KL), _z()), db, pan=pan, bije=False, wy=0.08)
def rytm(takt, db, m=1.0, pan=0.25): [(plask if k == "plask" else chlup)(f, m * (1 + 0.15 * (i % 2)), db + 1.5 * (k == "plask"), pan * (-1) ** i) for i, (f, k) in enumerate(takt)]  # chlup, chlup, plask


def pof(f, ile=20, x=0.0):  # mały kopie: zawsze ta sama próbka i zawsze tak samo głośno (odcinki 4 i 5)
    e(f, "gra_dw_pof", POF_DB, sala=0.10, bije=False, osobno=True, pan=0.55 * x); e(f, "pop", POF_DB - 12, tempo=0.9, dl=0.1, bije=False, osobno=True, pan=0.55 * x); ile and e(f + 1.5, "~toczy:%.2f:5:1" % (ile / KL), POF_DB - 15, bije=False, osobno=True, pan=0.55 * x)


def tup(f, db=-14, tempo=1.0, pan=0.0, **o): e(f, "gra_dw_tup", db, tempo=tempo, pan=pan, bije=False, **o)  # stopa małego


def huk(f, moc=1.0, hz=210, pan=0.0, echo=True, ogon=0.85, blotem=0.0):  # kopnięcie: wystrzał, skóra piłki, dół i echo; moc 1 = strzał dorosłego kotka; ogon 0.2 przy słowie „THREAD!!”, żeby po trzech klatkach było miejsce na głos; blotem: ile błota przy tym leci
    d = 12 * (1 - moc); HUKI.append(f); e(f, "~armata", 5.0 - d, dl=ogon, wy=0.55 * ogon, bije=True, pan=pan, osobno=True); e(f, "kopniecie", -2 - d, cieplo=0.4, pan=pan, osobno=True); e(f, "~pilka:%d" % hz, -d, bije=False, pan=pan, osobno=True); cios(f, 5 if ogon > 0.6 else 3, pan, db=-4 - d)
    if echo: [e(f + k, "~armata", db - d, gora=1700, tempo=0.92, pan=q, sala=0.5, dl=0.6, wy=0.45, bije=False) for k, db, q in ((6.5, -12, -0.6), (12, -16, 0.6), (19, -21, -0.4))]
    if blotem: plask(f + 1, 1 + moc, -9 + blotem, pan); chlup(f + 5, 0.8, -15 + blotem, -pan)


def kokarda(f, x=1.0, pan=0.0, k=None):  # w klatce f piłka jest w bramce i nitka zaczyna owijać słupki, potem wyskakują pętle, a w klatce k zaciska się supeł; trybuny czekają na supeł
    k = f + 11 if k is None else k; q = 3 * (x - 1); e(f, "~pilka:240", -10 + q, bije=False, pan=pan); e(f, "nitka_nawija", -6 + q, od=0.26, dl=0.24, wy=0.12, bije=False, pan=pan); e(f + 1, "~zip:0.15", -3 + q, bije=False, pan=pan - 0.3); e(f + 4, "~zip:0.12", -2 + q, bije=False, pan=pan + 0.3)
    [e(f + 6 + 1.5 * i, "pop", -9 + q, tempo=1.1 + 0.2 * i, dl=0.1, bije=False, pan=pan + 0.35 * (-1) ** i) for i in range(2)]; e(k, "nitka_zacisk", 4 + q, pan=pan); e(k, "~guma:0.16", -6 + q, bije=False, pan=pan); e(k + 1, "syn_plim", -5 + q, tempo=1.15, sala=0.2)


def pada(a, b, m=1.0, db=0.0, pan=0.15):  # bramka z patyków: skrzypi od a, leży w b
    e(a - 2, "~skrzyp:%d:%d:%.2f" % (50 + _z() % 9, 200 - 20 * m, max(0.2, (b - a + 3) / KL)), -4 + db, bije=False, pan=pan); e(b, "~patyki:%d:%d" % (5 + m, _z()), -4 + db, bije=False, pan=pan); plask(b + 1, 1.2 + 0.4 * m, -7 + db, pan); e(b, "~bum:74:0.25", -9 + db)


def grzmot(f, db=-2.0, tempo=0.9, pan=0.0): e(f, "grom_piorun", db, tempo=tempo, wy=0.9, cieplo=0.6, pan=pan); e(f + 3, "~dudnienie:1.9:3", db - 9, bije=False, wy=1.0)
def tablica(f, db=-6.0): e(f, "~klapka:1.5:%d" % _z(), db, bije=False, pan=0.3)


def lista():
    _nr[0] = 0; HUKI.clear(); c = Z
    # ---- lampa: zapala się, przygasa i wraca z błyskiem; mały macha całym skrzydłem i dwa razy podskakuje; wełna chowa się w cień; osiem głów; Siódemka odchodzi i utyka; goryl podrywa pięść i chowa się za małego
    s = "lampa6"; e(c.PSTRYK, "~zarowka", -7, bije=False, sala=0.25); [e(f - 3, "~skrzydlo:0.20:0.4", -17 - i, bije=False, pan=0.1) for i, f in enumerate(C.SKRZYDLO)]; [tup(f, -16, 1.1, 0.05) for f in C.HOPLA]; e(c.lapa + 4.5, "~tkanina:0.30:61", -12, bije=False, sala=0.2); e(c.lapa + 6, "~suwa:0.22", -18, bije=False)
    cios(od("g003"), 2, db=-8); [e(f, "pop", -9 if i == 7 else -10, tempo=0.6 if i == 7 else 0.95 + 0.06 * i, dl=0.1, pan=0.7 * (-1) ** i * (1 - i / 9), bije=False) for i, f in enumerate(C.GLOWY8)]; e(od("g003") + 6, "~puch:0.12:900", -14, bije=False)
    for i, (f, x) in enumerate(C.KULEJE): e(f, "krok", -9 if x == "zdrowa" else -15, tempo=0.72, cieplo=0.7, sala=0.6, pan=0.10 * i)
    e(od("g005") - 4, "~puch:0.10:700", -16, bije=False, pan=0.3); e(do("g005") + 1, "~puch:0.08:420", -16, bije=False, pan=0.3); f = od("g006"); e(f + 3, "~tkanina:0.36:62", -14, bije=False, pan=0.3); e(f + 13.5, "krok", -17, tempo=0.6, dl=0.1, pan=0.3)

    # ---- plansza: szalik przecina ekran, napina się i pęka
    a, p = c.TYTUL, c.peka; cios(a, 4, db=-6); e(a, "~szalik:0.55:1", -6, bije=False); swist(a + 3, -9, 0.4, 2600); e(p, "~lina:%.2f" % max(0.3, (p - a - 7) / KL), -8, koniec=True, bije=False, wy=0.004); e(p, "~gryz:3", -4, od=0.18, bije=False); e(p, "~rozdarcie:0.14:3", -9, bije=False); e(p + 1, "~szalik:0.4:2", -14, bije=False, pan=0.3); swist(p + 2, -14, 0.3, 1500)

    # ---- dach: mały drepcze po śniegu, podskakuje i siada; ogon najeża się jak szczotka i drga, aż łapa go przykrywa; kamera spada z płatkiem coraz szybciej
    s = "dach6"; [(tup(f, -19 + i, 1.0, -0.4 + 0.1 * i), snieg(f, 610 + i, 1.0, 0.13, -16 + i, -0.4 + 0.1 * i)) for i, f in enumerate(C.DREPCZE)]; e(c.plop - 4, "~puch:0.08:1100", -18, bije=False, pan=-0.1); e(c.plop, "pop", -11, tempo=0.72, bije=False, pan=-0.1); snieg(c.plop, 614, 1.3, 0.20, -8, -0.1); e(c.plop + 2, "~puch:0.18:900", -19, bije=False)
    f, k = C.NAJEZA, C.KLEPIE; e(f, "~puch:0.16:1700", -7, bije=False); e(f, "~sprezyna:640:0.42", -14, bije=False); e(f, "~ogony:1:0.1", -13, bije=False); swist(k - 2, -17, 0.18, 1500); e(k, "~klaps:63", -11, tempo=0.8, dl=0.12, bije=False); snieg(k + 0.5, 616, 2.4, 0.2, -14)
    swist(c.platek + 5, -14, 0.45, 2200, -0.2); swist(c.CHLUP - 1, -7, 0.60, 1300); narasta(c.CHLUP, 0.5, -11, 1.3)

    # ---- pierwsza kałuża: płatek dotyka wody, piłka wpada, wyskakuje i uderza nas w obiektyw; kichnięcie i otrząsanie; podanie, ślizg na brzuchu, gol, a kalosze zostają w błocie; bramka pada, bracia ją stawiają, szopów leży coraz więcej
    s = "bloto6"; e(c.CHLUP, "~kapie:1180", -10, bije=False, sala=0.2); a = C.WPADA; cios(a, 3, db=-3); e(a, "syn_plusk", -2, dl=0.45, wy=0.25, bije=True); chlup(a, 2.0, 0); plask(a + 1, 1.8, -2); f = C.SZKLO; plask(f, 1.6, -2); e(f, "~bum:88:0.18", -5, bije=False); e(f, "~pilka:165", -8, bije=False); [e(f + d, "~kapie:%d" % h, -14 - i, pan=0.5 * (-1) ** i, bije=False) for i, (d, h) in enumerate(((7, 700), (14, 880), (21, 620)))]
    [rytm(t, x, m) for t, x, m in zip(C.BLOTO, (-13, -11, -13, -14, -16), (2.0, 1.0, 1.0, 1.2, 1.2))]
    k = c.kich; e(k - 10, "~ach:0.32", -16, tempo=1.5, bije=False); e(k, "syn_apsik", -3, tempo=1.3, bije=False, pan=-0.15); plask(k + 3, 1.2, -5, -0.1); [e(k + d, "~kapie:%d" % h, -16, bije=False, pan=x) for d, h, x in ((10, 760, -0.4), (18, 900, 0.3), (26, 680, -0.2))]; f = C.OTRZAS[0]; e(f, "fala_otrzasa", -6, dl=0.62, wy=0.2, bije=False, pan=0.15); [e(f + 1 + 2 * i, "~kapie:%d" % (900 + 170 * (i * 5 % 7)), -17, pan=0.6 * (-1) ** i, bije=False) for i in range(8)]
    f = c.podanieA; huk(f, 0.22, 250, -0.4, False, 0.25); chlup(f + 1, 0.8, -9, -0.4); swist(f + 5, -14, 0.25, 1900); brzuch(*C.JEDZIE, -5, 0.2)
    g = c.GOLA; [mlask(g - 3 + 1.5 * i, 1.7, -5 - 2 * i, 0.15 * (-1) ** i) for i in range(2)]; huk(g, 0.45, 240, 0.1, True, 0.5, 2); e(g + 6, "~patyki:2:%d" % _z(), -10, bije=False, pan=0.2); e(g + 6, "~drewno:250", -8, bije=False, pan=0.2); plask(g + 9, 1.5, -6, -0.1); brzuch(g + 10, g + 17, -13, -0.1)
    plask(c.padaA + 5, 0.9, -9, 0.2); [pada(x, y, 0.8, -1 - i) for i, (x, y) in enumerate(C.BRAMKI)]; chlup(C.BRAMKI[0][1] + 4, 1.0, -12, -0.1); [(e(f - 5, "~skrzyp:%d:260:0.16" % (57 + i), -8, bije=False, pan=0.2 * (-1) ** i), e(f, "~drewno:%d" % (430 + 90 * i), -10, bije=False, pan=0.2 * (-1) ** i), mlask(f + 3, 0.8, -15, 0.2 * (-1) ** i)) for i, f in enumerate(C.STAWIAJA)]; [plask(od("g013") + d, 0.8, -13, 0.2) for d in (11, 21)]
    for i, g in enumerate((c.GOLB, c.GOLC)): huk(g, 0.42, 230 + 20 * i, 0.1, False, 0.4, 0); e(g + 4, "~patyki:2:%d" % _z(), -12, bije=False, pan=0.2); plask(g + 7, 1.3, -10, -0.1)
    [plask(C.LEZA[0] + 2 * j, 2.2, -8 - j, 0.6 * (-1) ** j) for j in range(2)]; plask(C.LEZA[1], 2.2, -8, 0.6); [plask(c.GOLC + 20 + 1.5 * i, 1.2, -13, 0.3 * (-1) ** i) for i in range(2)]; [e(c.GOLC + 22 + 6 * i, "~klaps:%d" % (640 + i), -13, tempo=0.62, dl=0.2, pan=0.25, bije=False) for i in range(3)]  # jeden szop leży w błocie i bije brawo
    # ---- gołąb w kałuży: kap, kap, kap; w dole kadru wyrastają dwie głowy; czarny wypycha brata; „ja?”; jedno kiwnięcie, od którego chwieje się ślimak; gołąb wychodzi, bracia lądują w kałuży; dwie kreski w notatniku
    s = "trener6"; [e(f, "~kapie:%d" % (880, 932, 880, 784)[i % 4], -7 if i < 4 else -14, bije=False, pan=0.1, sala=0.15) for i, f in enumerate(C.KAP)]; [e(c.kap + d, "pop", -16, tempo=x, dl=0.1, bije=False, pan=y) for d, x, y in ((25, 0.72, -0.2), (29, 0.92, 0.2))]
    f = od("g015"); e(f + 6, "~tkanina:0.14:64", -13, bije=False, pan=-0.2); e(f + 9, "~puch:0.10:380", -7, bije=False, pan=-0.2); brzuch(f + 9, f + 17, -10, -0.1); [swist(f + d, -15, 0.16, 1200 + 250 * i, 0.2 * (-1) ** i) for i, d in enumerate((13, 17, 21))]; mlask(f + 25, 0.9, -13, -0.2)
    e(c.ja + 1, "~mrug:950", -13, bije=False); e(c.ja + 2, "~tkanina:0.16:65", -19, bije=False); e(c.kiwa - 2, "~puch:0.10:560", -17, bije=False, pan=-0.2); [(e(f, "~puch:0.10:800", -18 - 5 * i, bije=False), e(f + 1, "~sprezyna:%d:0.10" % (900 + 90 * i), -20 - 5 * i, bije=False)) for i, f in enumerate(C.KIWA)]; f = slowo("g017", 1); e(f - 7, "gra_g_papier", -15, bije=False, pan=0.15); e(do("g017") - 3, "syn_klap", -14, dl=0.10, tempo=1.1, pan=0.15, bije=False)
    f = od("g018"); [plask(f + d, 0.7, -13 - i, 0.2) for i, d in enumerate((9, 18))]; [chlup(f, 1.1, -11 - i, 0.1 + 0.15 * i) for i, f in enumerate(C.STAWIA)]; f = C.kres("g019"); plask(f, 1.5, -7, -0.1); chlup(f + 9, 1.1, -12, 0.1); [(e(f, "syn_olowek", -9, dl=0.14, bije=False, pan=0.1), e(f + 3.5, "~cyfra:%d" % (900 + 0 * i), -17, bije=False)) for i, f in enumerate(C.KRESKI11)]
    # ---- gołąb wyrzuca dwie koszulki z pudła rzeczy znalezionych: furkot, „puf” na głowę rudego, „puf” na głowę czarnego; głowa w za dużej koszulce; pierwsze krople; łapa nad głową, a potem krople bębnią już tylko w łapę
    s = "koszulki6"; k = c.koszulki; e(k, "karton_glowa", -17, tempo=1.3, pan=0.3, bije=True); [e(k + 1 + 2.5 * i, "~tkanina:0.26:%d" % (70 + i), -9 - i, bije=False, pan=0.3 * (-1) ** i) for i in range(2)]; [(e(f, "~puch:0.16:%d" % h, -7, bije=False, pan=x), e(f + 6, "~tkanina:0.18:%d" % y, -14, bije=False, pan=x)) for f, h, x, y in zip(C.SPADAJA, (640, 520), (0.25, -0.25), (72, 73))]
    [e(f, "~cyfra:%d" % h, -16, bije=False) for f, h in zip(C.DWOJE, (760, 760))]; e(od("g021") - 3, "~tkanina:0.35:75", -12, bije=False); [e(f, "~kapie:%d" % (740 + 110 * (i * 3 % 5)), -10 + 0.4 * i, bije=False, pan=0.5 * (-1) ** i) for i, f in enumerate(C.KROPLE)]; e(c.cien7 - 7, "~tkanina:0.18:76", -14, bije=False)
    [e(c.cien7 + 54 + d, "~klaps:%d" % (650 + i), -20, tempo=0.5, gora=900, dl=0.12, bije=False, pan=0.2 * (-1) ** i) for i, d in enumerate((1, 6.5, 11, 17, 21.5, 27, 33))]  # krople w futro nad głową
    # ---- wiatr, kartka na pyszczku: mrugnięcie, oddech, odkleja ją za róg; stara mapa strzału; czarny odwraca kartkę
    s = "kartka6"; e(c.wiatr, "syn_podmuch", -3, dl=0.8, wy=0.4, bije=False); swist(c.wiatr + 6, -9, 0.5, 2400, -0.3); e(c.wiatr + 1, "~papier:%.2f:3" % max(0.2, (c.plask - c.wiatr) / KL), -7, bije=False, pan=-0.3); p = c.plask; e(p, "~klaps:66", -2, dl=0.14, bije=False); e(p, "~papier:0.16:5", -6, bije=False); plask(p, 0.5, -10); e(p + 6, "~mrug:900", -16, bije=False); e(C.ODDECH, "~puch:0.20:700", -14, gora=1400, bije=False); e(C.ODDECH + 1, "~papier:0.12:6", -17, bije=False); e(p + 13, "~papier:0.17:7", -8, bije=False)
    e(c.kartka + 1, "gra_g_rozklada", -9, bije=False); e(c.kartka + 14, "~papier:0.22:8", -18, bije=False); e(od("g024") - 17, "~papier:0.36:9", -10, bije=False)
    # ---- karton w nocy: pazur po kresce, z papieru na wełnę; szalik napina się pod brodą; jedna nitka drży; cisza ze świerszczem; sufit podskakuje od krzyku, a oni skaczą dalej
    s = "karton6"; (a, b), (p, q) = C.KREDKA; e(a - 4, "~wlacznik", -17, bije=False); e(a, "~kreda:%.2f:4" % max(0.2, (b - a) / KL), -14, bije=False, gora=5500); e(p, "~suwa:%.2f" % max(0.2, (q - p) / KL), -13, bije=False); e(c.szalik + 23, "~guma:0.22", -13, tempo=0.85, bije=False); f = od("g026"); e(f, "~tkanina:0.34:74", -17, bije=False, pan=-0.2); e(f + 12, "nitka_swieci", -13, od=0.22, dl=0.35, wy=0.2, bije=False, pan=-0.2); f = U(s, 3); e(f + 4, "~swierszcz:0.35", -17, bije=False, pan=0.4)
    f = od("g027"); e(f - 4, "~puch:0.10:520", -15, bije=False); e(f + 1, "karton_glowa", -3); e(f + 1, "karton_uderzenie", -8); cios(f + 1, 2, db=-6); e(f + 14, "karton_glowa", -12, tempo=1.15); [e(f + d, "karton_glowa", -11 - 0.5 * i, tempo=0.62, pan=0.1 * (-1) ** i, bije=True) for i, d in enumerate((7, 20, 27, 35, 42))]; e(f + 2, "~papier:0.30:4", -17, bije=False, pan=0.3); e(f + 25, "~skrzyp:84:520:0.20", -15, bije=False, pan=0.3)  # huśta się lampa
    # ---- północ: plask buzią w błoto i spóźniona piłka w głowę; dwaj zawiązani jak paczka; a potem wszystko gaśnie, koralik jedzie po nitce i strzał razem ze słowem; nitka owija bramkę, zaciska supeł; klaszcze jeden szop, potem trzy, potem wszystkie
    p = c.plaskA; f = p - 27; [chlup(f - 10 + 4 * i, 0.8, -14 + i, -0.3 + 0.1 * i) for i in range(3)]; mlask(f, 0.9, -8); swist(f + 7, -13, 0.3, 1800); plask(p, 1.8, 0); chlup(p + 1, 1.5, -3); cios(p, 2, db=-3); e(p + 5, "~pilka:330", -4, bije=False, pan=0.15); e(p + 5, "pop", -11, tempo=0.7, dl=0.1, bije=False, pan=0.15); e(p + 6.5, "~toczy:0.28:4:1", -15, bije=False, pan=0.3)
    f = c.paczka; e(f - 5, "~zip:0.2", -9, bije=False); e(f, "nitka_zacisk", -8); chlup(f + 1, 1.2, -12); [e(f + d, "~mrug:%d" % h, -12, bije=False, pan=x) for d, h, x in ((18, 1050, -0.3), (21.5, 1250, 0.3))]
    f = c.SKOK6; mlask(f, 0.9, -6); swist(f + 4, -7, 0.4, 2600); e(f + 1, "~szalik:0.7:3", -12, bije=False); e(c.szarzeje, "odplyw", -11, dl=0.7, wy=0.4, bije=False); a, b = C.KORALIK[0]; huk(a, 0.15, 260, -0.6, False, 0.2); e(a, "~koralik:%.2f" % max(0.2, (b - a) / KL), -4, bije=False)
    huk(c.STRZAL6, 0.66, 225, 0.2, True, 0.22, 2); swist(c.STRZAL6 + 10, -7, 0.40, 3000, 0.2); kokarda(c.KOKARDA6, 1.0, 0.1, C.SUPLY[0]); pada(*C.PADAJA[0], 1.0, 1); [e(f + 0.6 * j, "~klaps:%d" % (660 + 6 * i + j), -4 - 1.2 * j, tempo=0.62 + 0.04 * j, dl=0.2, pan=(0.1, 0.4, -0.35, 0.65, -0.6)[j], bije=False) for i, f in enumerate(C.SZOPY) for j in range((1, 3, 5)[i])]
    p = c.pada6; [chlup(p + 4 + 1.5 * i, 0.7, -14, -0.5 + 0.1 * i) for i in range(7)]; [mlask(p + 20 + i, 0.8, -12, 0.2 * (-1) ** i) for i in range(2)]; plask(p + 28.5, 1.8, -5, -0.1)  # bracia wbiegają i skaczą w błoto
    # ---- trzy mecze: trzy szopy i wiadro; prawdziwe ławki; całe trybuny, a bramkarz czeka w pudełku i wzdycha. Każdy bramkarz siada na poprzeczce, gdy zaciska się supeł, a rudy ląduje w błocie
    (a, x, b), (_, y, _), (a3, z, b3) = C.MECZE; mlask(x - 22, 0.9, -10, 0.1); e(a, "~szalik:0.6:4", -13, bije=False); swist(a + 6, -11, 0.35, 2300); brzuch(x - 21, x - 8, -9, -0.3); huk(x - 11, 0.16, 265, -0.3, False, 0.16); huk(x, 0.68, 220, 0.0, False, 0.22, 1); kokarda(C.KOKARDY[1][0], 0.8, 0.0, C.SUPLY[1]); plask(x + 18, 1.3, -7, 0.1); [e(x + d, "~wiadro:%d" % (i + 1), -7 - i, bije=False, pan=0.4) for i, d in enumerate((17, 23, 29))]
    [e(x + d + 2 * j, "~klaps:%d" % (670 + 3 * i + j), -8 - j, tempo=0.62, dl=0.2, pan=0.55 - 0.15 * j, bije=False) for i, d in enumerate((14, 20, 26, 32)) for j in range(3) if x + d + 2 * j < b - 0.5]; e(C.SUPLY[1] + 1, "syn_koty_hej", -13, dl=0.5, wy=0.3, bije=False, pan=0.3)
    huk(y, 0.78, 210, 0.0, True, 0.4, 0); kokarda(C.KOKARDY[2][0], 0.9, 0.0, C.SUPLY[2]); e(C.SUPLY[2] - 2, "gra_trybuny_hej", -10, dl=0.6, wy=0.3, bije=False); plask(y + 18, 1.3, -9, 0.1)
    e(a3, "tlum_ryk", -8, od=0.3, dl=0.5, we=0.1, wy=0.3, bije=False); e(C.WZDYCHA, "~wzdech", -2, bije=False); huk(z, 0.9, 200, 0.0, True, 0.24, 0); e(z + 6, "karton_glowa", -6, tempo=1.15, bije=True); kokarda(C.KOKARDY[3][0], 1.0, 0.0, C.SUPLY[3]); [e(z + d, "karton_pudlo", -8 - 3 * i, od=0.38, dl=0.3, bije=True) for i, d in enumerate((14, 27))]; plask(z + 15, 0.9, -11, 0.1); e(C.SUPLY[3] - 2, "gra_trybuny_gol", -10, dl=0.75, we=0.15, wy=0.4, bije=False)
    # ---- droga w zachodzie słońca: kroki czarnego, trzy pazury rudego; gołąb; grzmot, pierwsze krople i ślimak, który chowa się do skorupy
    s = "droga6"; [e(U(s, 6) + 5 + 7.5 * i, "krok", -17, tempo=1.25 - 0.12 * (i % 2), dl=0.12, pan=0.15 * (-1) ** i) for i in range(12)]; [e(f, "~cyfra:%d" % (820 + 60 * i), -13, bije=False) for i, f in enumerate(C.PAZURY)]; e(od("g038") - 4, "~skrzydlo:0.24:0.7", -16, bije=False, pan=0.2); f = c.GRZMOT; mlask(f + 4, 0.4, -9, 0.2); e(f + 5, "~drewno:980", -7, bije=False, pan=0.2); [e(f + d, "~kapie:%d" % h, -8, bije=False, pan=x) for d, h, x in ((3, 760, -0.5), (6.5, 900, 0.4), (9, 640, -0.1), (10.5, 820, 0.6))]
    e(c.GRZMOT, "grom_piorun", -2, tempo=0.85, dl=1.5, wy=1.0, cieplo=0.6); e(c.GRZMOT + 3, "~dudnienie:1.4:3", -12, bije=False, wy=0.8); cios(c.GRZMOT, 5, db=-5)
    # ---- finał: dywan kończy się przed kałużą; bąbel, jeden krok i na brzuchu przez pół boiska; drużyna klaszcze; kaczorek z marchewką; trzech Nine'ów i trzy piłki
    s = "mecz6"; a = c.dywan; e(a, "~suwa:0.95", -8, bije=False); e(a + 1, "~toczy:0.9:7:0", -16, tempo=0.6, bije=False); e(a + 27, "~puch:0.22:420", -7, bije=False); e(a + 27, "~tkanina:0.2:78", -11, bije=False); [e(a + 5 + 7 * i, "krok", -17, tempo=1.1, dl=0.1, pan=0.3 * (-1) ** i) for i in range(4)]; e(a + 30, "~ogony:3:0.3", -17, bije=False)
    f = c.slizg; p, q = C.SLIZG; e(f - 6, "pop", -12, tempo=0.5, dl=0.14, bije=False); chlup(f + 2, 0.8, -8); e(f + 2, "~sprezyna:520:0.14", -17, bije=False); brzuch(p, q, -3); plask(q, 1.0, -8); mlask(q + 2.5, 1.0, -8); e(q + 4, "~tkanina:0.16:79", -15, bije=False); [e(f + d + 0.6 * j, "~klaps:%d" % (690 + 3 * i + j), -7 - 1.5 * j, tempo=0.7, dl=0.16, pan=0.5 - 0.3 * j, bije=False) for i, d in enumerate((33, 36)) for j in range(3)]; e(od("g040") - 1, "~klapka:1:5", -19, bije=False)
    f = c.TRZECH; [e(f + 1.5 * i, "~puch:0.24:%d" % (1000 + 260 * i), -9, bije=False, pan=0.5 * (i - 1)) for i in range(3)]; e(f, "~ogony:3:0.25", -11, bije=False); huk(f + 5, 0.5, 235, 0, False, 0.3); [e(f + 5 + i, "~pilka:%d" % (200 + 26 * i), -5, bije=False, pan=0.5 * (i - 1)) for i in range(3)]
    a, b, g = C.TRZY; e(a, "~klaps:80", -4, tempo=0.7, dl=0.16, pan=-0.5, bije=False); e(a + 1, "~slon:0.30", -6, pan=-0.5, bije=False); e(b, "~klaps:81", -5, dl=0.14, pan=0.4, bije=False); mlask(b + 3, 0.6, -13, 0.4); plask(g, 1.7, -6, 0.1); g = c.GOL01; cios(g, 3, db=-4); plask(g, 2.2, -2, 0.1); chlup(g + 1, 1.8, -5, 0.1); e(g + 2, "~patyki:2:%d" % _z(), -16, bije=False, pan=0.1); e(g + 2, "syn_koty_jek", -11, dl=1.0, we=0.05, wy=0.4, bije=False); tablica(g + 7)
    # kontratak, trzy głowy w trzy strony, osiem kaloszy; mistrz sam podaje do czarnego; rudy krąży na szaliku, mistrzowie padają na brzuchy; strzał ze słowem i 1:1
    r, m, x, g = od("g043"), c.mlot, c.STRZAL11, c.GOL11; [(plask if i % 3 == 2 else chlup)(f, 1.0 + 0.3 * (i % 2), -9 + 0.12 * i, 0.6 * (-1) ** i) for i, f in enumerate(C.KALOSZE) if min(abs(f - c.MLYN - d) for d in (37, 43)) > 2]; f = c.MLYN; [huk(f + 7 + 9 * i, 0.35, 240 + 15 * i, 0.5 * (i - 1), False, 0.22) for i in range(3)]; e(f + 13, "~puch:0.16:300", -4, bije=False, pan=-0.3); e(f + 13, "~bum:70:0.2", -8, bije=False, pan=-0.3); swist(f + 20, -4, 0.26, 2100, 0.5); swist(f + 30, -12, 0.25, 2300, -0.4); plask(f + 36, 1.6, -7, -0.4)
    huk(f + 37, 0.30, 255, 0.4, False, 0.16); e(f + 37, "~pilka:255", -4, bije=False, pan=0.4); e(f + 43, "~pilka:180", -5, bije=False, pan=-0.1); chlup(f + 43, 0.7, -8, -0.1)  # lekkie podanie prosto do czarnego i łapa na piłce
    mlask(r + 3, 1.0, -7); swist(r + 8, -8, 0.4, 2500); e(r + 3, "~szalik:0.8:5", -10, bije=False); [(swist(f + 4, -6 + i, 0.30 - 0.03 * i, 1500 + 350 * i, 0.6 * (-1) ** i), e(f, "~szalik:0.35:%d" % (6 + i), -5 + i, bije=False, pan=-0.5 * (-1) ** i)) for i, f in enumerate(C.KOLA)]; [plask(m + 7 + 6 * i, 1.3, -11, 0.5 * (-1) ** i) for i in range(4)]
    huk(x, 0.95, 205, 0.0, True, 0.24, 2); [swist(x + 12 + 6 * i, -8 + i, 0.22, 1700 + 300 * i, 0.6 * (-1) ** i) for i in range(3)]; plask(x + 21, 1.0, -12, 0.2); kokarda(g, 1.1, 0.0, C.SUPLY[4]); pada(*C.PADAJA[1], 1.2, 1); k = C.SUPLY[4]; e(k - 2, "syn_koty_gol", -6, dl=1.7, we=0.05, wy=0.9, bije=False); e(k, "tlum_ryk", -13, dl=1.4, we=0.1, wy=0.8, bije=False); tablica(g + 16, -7); [plask(g + d, w, -12 + 1.5 * w, y) for d, w, y in ((21, 2.4, 0.5), (24, 1.0, -0.5), (28, 1.6, 0.4))]; e(g + 21, "~bum:52:0.3", -9, pan=0.4)
    f = U(s, 12); e(f + 9, "~suwa:0.16", -16, bije=False, pan=0.1); e(f + 10, "syn_dzyn", -21, tempo=1.5, dl=0.4, bije=False, pan=0.1); grzmot(f + 30, -15, 0.7, 0.4)
    # ---- dziesięć sekund: burza, zegar; przeskakuje pierwszego, okręca się i drugi rzuca się w puste miejsce; łapa wpada w dziurę: trzask, i świat głuchnie
    s = "podanie6"; a, r, x, z = U(s, 1), od("g047"), c.TRZASK, c.zwalnia; grzmot(a, -5, 1.0, -0.3); [e(f, "czas_tik", -4 + 0.5 * i, pan=0.3 * (-1) ** i, bije=True) for i, f in enumerate(C.co(a + 5, x - 2, 10))]; e(a + 4, "~skrzyp:55:150:0.7", -5, bije=False, pan=0.4); e(a + 40, "~skrzyp:56:140:0.6", -6, bije=False, pan=0.4)
    mlask(r + 4, 1.1, -6); chlup(r + 4.5, 0.9, -8); swist(r + 9, -7, 0.45, 2600); e(r + 4, "~szalik:1.0:11", -9, bije=False)
    p, q = c.mija1, c.mija2; swist(p + 3, -8, 0.28, 2200, -0.4); brzuch(p, p + 11, -8, 0.4); plask(p + 6, 1.3, -5, 0.4); chlup(p + 11, 1.0, -8, -0.1); swist(q + 2, -8, 0.30, 2400, 0.4); plask(q + 7, 1.9, -3, -0.5); chlup(q + 10, 1.0, -9, -0.2)
    e(x, "~galaz", 2, bije=False); cios(x, 4, db=-2); chlup(x - 2, 0.7, -8); plask(x + 1, 1.8, -1); chlup(x + 3, 1.6, -4); e(z, "odplyw", -8, dl=0.9, wy=0.5, bije=False); e(z - 1, "czas_stop", -13, bije=False); [e(f, "~kapie:%d" % h, -17, tempo=0.5, bije=False, pan=y, sala=0.5) for f, h, y in ((z + 16, 700, -0.4), (c.wisi + 9, 560, 0.5), (c.patrzy + 8, 640, -0.2), (c.patrzy + 31, 600, 0.3))]; e(od("g048") - 9, "~puch:0.28:620", -19, bije=False)
    # od PODANIE do STRZAL21 nie ma nic; potem wszystko naraz
    x, g = c.STRZAL21, c.GOL21; huk(x, 1.15, 195, 0.0, True, 0.6, 3); e(x, "grom_piorun", 0, wy=1.0, cieplo=0.7); e(x, "br_uderzenie", -4, dl=0.9, wy=0.4); swist(x + 7, -5, 0.4, 3400); kokarda(g, 1.4, 0.0, C.SUPLY[5]); pada(*C.PADAJA[2], 1.6, 2); k = C.SUPLY[5]; e(k - 2, "syn_koty_gol", -4, dl=2.0, we=0.03, wy=1.2, bije=False); e(k - 2, "gra_trybuny_gol", -9, dl=1.8, we=0.1, wy=1.1, bije=False); e(k - 1, "tlum_ryk", -9, dl=1.9, we=0.1, wy=1.1, bije=False); tablica(g + 19, -6)
    f = U(s, 11); e(f + 1, "~skrzydlo:0.16:0.5", -14, bije=False, pan=-0.4); e(f + 7, "~drewno:260", -8, bije=False, pan=-0.4); e(f + 13, "~skrzyp:58:260:0.24", 0, bije=False, pan=-0.4); swist(f + 21, -7, 0.25, 1400, -0.4); plask(f + 25, 1.4, -2, -0.35); chlup(f + 25.5, 1.2, -6, -0.35); chlup(f + 29, 1.1, -6, -0.35); [e(f + 30 + 2 * i, "~kapie:%d" % (300 + 70 * i), -9, tempo=0.8, bije=False, pan=-0.35) for i in range(4)]; f = U(s, 13); [e(f + d, "~kapie:%d" % h, -18, bije=False, pan=y) for d, h, y in ((5, 620, 0.3), (17, 540, 0.2), (31, 660, 0.4), (49, 590, 0.3))]
    M = len(C.KROKI_G); [(plask if i % 2 else chlup)(f, 0.9, -8 + 4 * i / M, 0.5 - i / M) for i, f in enumerate(C.KROKI_G)]; [e(f + 1, "~skrzydlo:0.15:0.6", -13, bije=False, pan=0.4 - i / M) for i, f in enumerate(C.KROKI_G) if i % 2 == 0]
    # ---- karton, deszcz, kubek z dwoma uszami; parasol; przerwane zdanie i spojrzenie o sekundę za długie
    s = "jedno6"; e(c.bebni + 6, "~kubek:1", -16, bije=False); f = od("g053"); e(f - 1, "~kubek:2", -11, bije=False); e(f + 2, "karton_glowa", -8); e(f + 5, "~kubek:3", -18, bije=False); f = c.parasol; e(f + 1, "karton_napor", -12, od=0.35, dl=0.27, pan=0.2, bije=True); e(f + 6.5, "~parasol", -6, bije=False, pan=0.2); e(f + 12, "~tkanina:0.30:86", -16, bije=False); e(f + 12.5, "~suwa:0.24", -18, bije=False, pan=0.1)  # parasol podważa klapę, w + 11 jest otwarty, odchyla się i odsłania koszulkę
    e(do("g055") + 1, "~kubek:4", -17, bije=False); [e(c.zadlugo + d, "~kapie:%d" % h, -13, bije=False, sala=0.2) for d, h in ((9, 740), (21, 698))]

    # ---- świt: kociak, kociak i karton jadą po błocie; dwie kreski błotem; uścisk; szalik rozwija się do końca, napina, zęby
    s = "szalik6"; [(brzuch(f, f + 7, -8, 0.1), e(f, "karton_napor", -10, od=0.35 + 0.3 * (i % 2), dl=0.28, bije=True), mlask(f + 6, 1.0, -14, 0.3)) for i, f in enumerate(C.SZARPIE)]; e(od("g058") - 6, "~rzep:0.22:2", -15, bije=False); e(U(s, 2), "karton_pudlo", -14, od=0.38, dl=0.4, wy=0.2, bije=True); e(U(s, 2) + 1, "~mlask:1.0:991", -18, bije=False)
    [e(f, "gra_o_niuch", -13, tempo=1.35, bije=False) for f in C.POCIAGA]; [e(f + 3, "gra_o_niuch", -15, tempo=1.5, bije=False) for f in C.POCIAGA]; [(mlask(f - 6, 0.4, -17), e(f, "~kreda:0.34:%d" % (6 + i), -9, gora=2300, bije=False)) for i, f in enumerate((c.kreska1, c.kreska2))]; e(c.koszulka11, "~tkanina:0.45:87", -9, bije=False); e(c.koszulka11 + 11, "~puch:0.14:900", -18, bije=False); e(c.przytul, "~tkanina:0.5:88", -9, bije=False); None
    a, b = C.ROZWIJA; e(a, "~szalik:%.2f:12" % max(0.4, (b - a) / KL), -13, bije=False, pan=0.15); [chlup(f, 0.6, -19, 0.2 + 0.04 * i) for i, f in enumerate(C.KOPYTKA)]; g = c.GRYZIE; e(C.PEKA, "~lina:%.2f" % ((C.PEKA - b + 5) / KL), -8, koniec=True, bije=False, wy=0.004); e(b, "~guma:0.14", -14, bije=False); e(g, "~gryz:1", -3, bije=False, tempo=1.0)
    f = c.odlatuje; e(f + 1, "~szalik:1.25:13", -10, slizg=(0.9, 1.3), bije=False, pan=0.2); swist(f + 12, -15, 0.7, 1900, 0.3); e(f + 26, "~papier:0.3:14", -18, bije=False, pan=-0.2); chlup(f + 33, 0.5, -20, -0.2)

    # ---- szary stadion: odbija się, rzuca szalik w puste miejsce, szalik napina się i dygocze, nic; opada na trawę
    s = "nikt6"; f = c.SKOKn; e(f + 4.5, "krok", -9, tempo=0.8, sala=0.6); swist(f + 13, -10, 0.60, 1900); e(C.RZUT - 1, "~szalik:0.42:15", -10, bije=False, sala=0.4); f = C.NAPIETY; e(f, "~guma:0.16", -11, bije=False, sala=0.5); e(f + 0.5, "~trzepot:31:4:0.17", -15, bije=False, sala=0.4); e(c.echo2 + 6, "~tkanina:0.24:108", -21, bije=False, sala=0.4)
    f = c.opada; e(f + 12, "~puch:0.24:560", -13, bije=False, sala=0.4); e(f + 16, "gra_o_tup", -9, sala=0.5); e(f + 30, "~kubek:5", -20, bije=False, sala=0.5)

    # ---- za kominem: ucho kotka i ucho brata po drugiej stronie dachu drgają w tej samej chwili; goryl płacze fontannami, wstają ogony, gołębiowi odrywa się pióro; kamera płynie dookoła dachu
    s = "komin6"; [e(do("g069") - 8, "~mrug:1120", -14, bije=False, pan=q, sala=0.2) for q in (-0.7, 0.7)]; f = c.komin; e(f, "~fontanna:1.30", -9, bije=False, pan=-0.3); e(f, "gra_bo_lzy", -15, dl=1.2, wy=0.3, bije=False, pan=-0.3); e(f + 2.5, "~ogony:9:0.15", -10, bije=False, pan=0.35); e(f + 6, "~trzepot:32:8:0.55", -18, bije=False, pan=0.35)
    e(C.PIORO, "~puch:0.35:1500", -18, bije=False, pan=0.1); swist(C.LOT[1], -13, 1.15, 900); e(C.LOT[2], "nitka_nawija", -18, od=0.24, dl=0.65, wy=0.2, bije=False, sala=0.4, pan=0.4)

    # ---- druga strona: czarny zwija wełnę i przestaje przy pytaniu; tup, tup, tup; końce szalika stykają się co do nitki; chora łapa wychodzi z cienia i dotyka śniegu
    s = "druga_strona"; M = len(C.TUP); [(tup(f, -17 + 6 * i / M, 1 + 0.03 * (i % 2), -0.5 + 0.9 * i / M), snieg(f, 630 + i, 1.0, 0.11, -17 + 6 * i / M, -0.5 + 0.9 * i / M)) for i, f in enumerate(C.TUP)]; e(U(s, 1), "nitka_nawija", -18, od=0.24, dl=1.3, wy=0.35, bije=False, sala=0.4, pan=0.4); snieg(c.pasuje, 640, 1.0, 0.14, -17, 0.2)
    f = C.STYK; e(f - 8, "~tkanina:0.26:90", -14, bije=False); e(f, "nitka_zacisk", -11); e(f, "nitka_swieci", -8, od=0.22, dl=1.2, wy=0.6, bije=False, sala=0.4); e(f + 1, "syn_dzyn", -15, tempo=1.26, sala=0.4); f = c.lapa2; e(f + 4, "~tkanina:0.70:91", -15, bije=False, pan=-0.1); snieg(f + 26, 641, 1.6, 0.16, -14, -0.1)

    # ---- na dole: macha; wzgórze puste; dwie miski; łapa na rysunku
    [e(f - 2.5, "~skrzydlo:0.18:0.35", -21 - 2 * max(0, i - 7), bije=False, pan=0.1 * (-1) ** i) for i, f in enumerate(C.MACHA)]
    for f, x, h in ((c.mleko1, -0.3, 0), (c.mleko2, 0.3, -3)): e(f + 1, "~mleko:0.48", -8 + h, bije=False, pan=x); e(f, "~miska:%d" % (1 - h), -14 + h, bije=False, pan=x)
    e(c.dotyka + 4, "karton_napor", -20, od=0.35, dl=0.35, bije=True); e(c.dotyka + 6, "~suwa:0.3", -20, bije=False)

    # ---- trening: owija łapę; „pof”; osiem kopnięć, w których „pof” zamienia się w huk; kałuża się rozstępuje
    a = c.owija; e(a + 1, "~tkanina:0.40:92", -10, bije=False); e(a + 13, "~zip:0.13", -13, bije=False); pof(c.pofT); chlup(c.pofT + 3, 0.6, -14, 0.1); m = list(C.S.SERIA)
    for i, (f, v) in enumerate(zip(m, C.MOC)):
        x = 0.12 * (-1) ** i; e(f, "gra_dw_pof", POF_DB - 1.6 * i, sala=0.10, bije=False, osobno=True, pan=0.5 * x); e(f, "pop", POF_DB - 12 - i, tempo=0.9, dl=0.1, bije=False, osobno=True)
        if i: huk(f, 0.10 + 0.70 * v, 250 - 7 * i, x, i > 5, 0.18 + 0.03 * i)
        else: e(f + 1.5, "~toczy:0.60:5:1", POF_DB - 15, bije=False, osobno=True)
        pora = next(n for n, k in reversed(C.PORY) if i >= k); l = f + C.LADUJE[i]  # pięć razy piłka wpada w kałużę albo w śnieg, trzy razy trafia w tekturowego brata
        if i > 4: e(l, "karton_uderzenie", -7 + i, od=0.15, dl=0.35, wy=0.15, bije=False, pan=0.35); e(l, "~klaps:%d" % (110 + i), -13 + i, tempo=0.55, dl=0.14, bije=False, pan=0.35)
        elif pora == "snieg": snieg(l, 650 + i, 2.4, 0.26, -6 + i, 0.25)
        else: plask(l, 0.7 + 0.18 * i, -10 + i, 0.2)
        i < 4 and [e(f + 7 + 5 * j, "krok", -12 - 3 * (j % 2), tempo=1.2, dl=0.1, pan=x) for j in range(2)]  # kuśtyka do piłki
    b = c.BUM; huk(b, 1.0, 185, 0.0, True, 0.5, 3); e(b, "br_uderzenie", -7, dl=0.8, wy=0.4); e(b + 1, "syn_plusk", -3, dl=0.45, wy=0.2, bije=True); e(b + 2, "fala_uderzenie", -11, dl=1.0, wy=0.5, bije=False); swist(b + 8, -6, 0.5, 3200); [plask(b + 14 + 2.1 * i, 1.6 - 0.15 * i, -7 - 1.3 * i, 0.7 * (-1) ** i) for i in range(6)]

    # ---- kałuże bez braci: mamut dłubie w błocie, trzy głowy płaczą na trzy głosy; piłka staje mu pod nogą; potem każdy strzela
    s = "kaluze6"; a = U(s, 1); [mlask(a + d, 2.4, -10, -0.4) for d in (9, 27)]; [e(a + 2 + 3 * i, "gra_bo_placz", -17, od=0.1, dl=1.0, wy=0.3, tempo=t, bije=False, pan=0.35 + 0.15 * i) for i, t in enumerate((1.45, 1.2, 0.95))]; e(a + 5, "~toczy:1.05:7:1", -8, bije=False, pan=-0.2); chlup(a + 36, 1.0, -10, -0.3); e(a + 37, "~pilka:170", -14, bije=False, pan=-0.3); e(do("g077") - 2, "~kapie:540", -11, bije=False)  # kropla błota z ucha na nos
    # czarny podaje, oni odbijają, siatka: mamut trąbą, każda głowa po kolei, ośmiornica osiem razy
    x, y, z, k = c.Gmamut, c.Gglowy, c.Gosiem, od("g078"); [(huk(f, 0.30, 255, -0.5, False, 0.16) if i < 4 else e(f, "~pilka:245", -15, bije=False, pan=-0.5)) for i, f in enumerate(C.PODAJE)]
    for i, (f, kto) in enumerate(C.PILKI):
        if kto == 0: huk(f, 0.85, 160, 0.3, True, 0.4, 3); e(f + 0.5, "~slon:0.55", -5, bije=False, pan=0.3); e(x + 14, "~bum:52:0.35", -7, pan=0.3); plask(x + 14, 2.2, -11, 0.3)
        elif kto == 1: huk(f, 0.62, 195 + 25 * i, 0.15 + 0.2 * (i - 2), False, 0.22)
        else: e(f, "~armata", -8, dl=0.16, wy=0.1, tempo=0.95 + 0.04 * (i - 3), pan=0.6 - 0.17 * (i - 4), osobno=True); e(f, "~pilka:%d" % (190 + 14 * (i - 4)), -7, bije=False, pan=0.6 - 0.17 * (i - 4), osobno=True)
    [e(f, "siatka", -3 if i < 4 else -9, dl=0.40, wy=0.25, tempo=0.95 + 0.03 * i, pan=(0.0, -0.4, 0.0, 0.4)[i] if i < 4 else 0.5 * (-1) ** i, bije=True) for i, f in enumerate(C.SIATKI)]; e(x + 9, "syn_koty_hej", -9, dl=0.6, wy=0.2, bije=False)
    [e(f, n, db, dl=dl, we=0.1, wy=0.5, bije=False) for f, n, db, dl in ((y + 6, "gra_trybuny_hej", -9, 0.8), (z + 8, "gra_trybuny_gol", -8, 1.6), (z + 12, "tlum_ryk", -9, 1.8), (slowo("g078", 1), "gra_trybuny_gol", -10, 2.0), (slowo("g078", 1) + 6, "tlum_ryk", -8, max(0.8, (od("g079") + 3 - slowo("g078", 1) - 6) / KL)))]; [e(k + d, "~trzepot:%d:9:0.8" % (20 + d), -14, bije=False, pan=0.4 * (-1) ** d) for d in (1, 24, 45)]; [e(f, "~drewno:%d" % (760 if i < 9 else 380), -10 if i < 9 else -3, dl=0.12, bije=False, pan=-0.4 + 0.09 * i) for i, f in enumerate(C.LICZY)]  # sędzia liczy po głowach; dziesiąte stuknięcie jest głuche, bo tam nikogo nie ma

    # ---- dach: mały zrywa się na nogi, drugi podskok; Nine wychodzi zza komina: dziewięć ogonów, krok, krok; czarny chowa owiniętą łapę
    s = "razem6"; [(e(a, "~puch:0.07:900", -16, bije=False), tup(b, -10, 1.05), snieg(b, 660 + i, 1.0, 0.12, -10)) for i, (a, b) in enumerate(C.SKACZE)]; f, *k = C.WCHODZI9; e(f, "~ogony:9:0.50", -12, bije=False, pan=0.4, sala=0.3); [snieg(x, 666 + i, 2.6, 0.24, -9, 0.45 - 0.1 * i) for i, x in enumerate(k)]; e(do("g083"), "~tkanina:0.28:109", -15, bije=False, pan=-0.2)

    # ---- to samo miejsce, minutę wcześniej: deszcz leci w górę, taśma cofa się; buja się wieszak; Nine kuca i przesuwa parasol; dwa kubki nie, jeden; rudy śpiewa w kartonie i poleruje kubek; łagodne wypchnięcie
    s = "prawda6"; a = c.cofa; e(a + 9, "czas_cofanie", -5, od=1.3, dl=0.36, koniec=True, we=0.03, wy=0.01); e(a, "~tasma:0.3", -9, bije=False); e(a + 9, "~klapka:1:9", -14, bije=False); f = od("g085"); e(f + 2, "~skrzyp:81:560:0.30", -15, bije=False, pan=0.25); f = C.po_przerwie("g085"); e(f + 3, "~skrzyp:82:540:0.34", -12, bije=False, pan=0.25); e(f + 3, "~tkanina:0.26:92", -15, bije=False, pan=0.2); chlup(od("g086") - 5, 0.6, -20, -0.2); f = C.PARASOL9; e(f - 11, "~tkanina:0.36:93", -16, bije=False, pan=0.2); e(f, "~suwa:0.34", -15, bije=False, pan=0.1)
    (p, q) = C.PIESN; e(p, "~spiew:%.2f:1" % max(0.7, (q - p) / KL), -4, bije=False, sala=0.12); [e(c.spiewa + 3 + 4.5 * i, "~tkanina:0.13:%d" % (94 + i % 2), -13, bije=False, pan=0.15) for i in range(6)]; e(c.spiewa + 32, "~kubek:6", -19, bije=False); f = od("g088"); e(f + 9, "~tkanina:0.50:97", -14, bije=False); e(f + 11, "~puch:0.30:420", -17, bije=False); e(C.kres("g088"), "~tkanina:0.28:98", -18, bije=False)
    # ---- dziób zza komina; notatnik wysuwa się; błysk z odcinka 1: dwa podania jedno po drugim; trener urażony; piórko; wzruszenie ramionami
    s = "notes6"; f = U(s, 1); tup(f + 2, -13); snieg(f + 2, 670, 1.0, 0.12, -13); e(c.dziob, "~drewno:920", -14, bije=False, pan=0.4); snieg(c.dziob + 2, 671, 1.0, 0.12, -17, 0.4); e(C.kres("g090") - 12, "~suwa:0.20", -14, bije=False, pan=0.4); m = c.mig; e(m, "~migawka", -5, bije=False); swist(m + 4, -10, 0.24, 2700, -0.3); e(m + 1, "syn_furkot", -11, dl=0.22, wy=0.05, bije=False); e(m + 7, "~klaps:97", -11, tempo=0.85, dl=0.1, bije=False); swist(m + 13, -11, 0.18, 2300, 0.3); e(m + 15, "~klaps:98", -7, dl=0.12, bije=False); e(m + 15, "gra_g_papier", -12, bije=False)
    f = od("g091"); e(f - 1, "~skrzydlo:0.18:0.4", -18, bije=False); e(C.kres("g091") + 3, "~puch:0.30:1600", -19, bije=False, pan=0.2); f = od("g092"); e(f - 2, "~puch:0.22:760", -15, bije=False, pan=0.3); e(f + 6, "~tkanina:0.20:96", -21, bije=False, pan=0.4); e(c.wzrusza, "~tkanina:0.24:99", -15, bije=False); e(C.kres("g093"), "~tkanina:0.38:100", -18, bije=False)
    # ---- małe nóżki biegną po śniegu, świszcze ogon i pościg urywa się w powietrzu; mokry płat śniegu na czub i łapa jak dach; trzy kiwnięcia, śnieg spada z czuba; odwraca się szybko
    s = "sekret6"; b = c.lapie; [(tup(f, -10, 1.1 + 0.03 * i, -0.2 + 0.05 * i), snieg(f, 680 + i, 1.0, 0.08, -11, -0.2 + 0.05 * i)) for i, f in enumerate(C.BIEGNA)]; swist(b - 2, -9, 0.28, 1700, 0.3); e(b, "~guma:0.14", -8, bije=False); e(b, "~klaps:101", -9, tempo=0.7, dl=0.14, bije=False); e(b + 1, "~sprezyna:430:0.2", -13, bije=False); [e(f, "~puch:0.06:%d" % (1300 + 200 * (i % 2)), -10 - 0.6 * i, bije=False, pan=0.15 * (-1) ** i) for i, f in enumerate(C.NOZKI)]
    r = c.daszek; [plask(r - 11 + 4 * i, 0.4, -18, 0.3 * (-1) ** i) for i in range(3)]; snieg(r + 9, 697, 2.6, 0.22, -9, -0.1); e(r + 9, "~klaps:102", -13, tempo=0.5, gora=1300, dl=0.14, bije=False, pan=-0.1); e(r + 13, "~tkanina:0.24:102", -12, bije=False); [e(C.DACH8 + 6 + 9 * i, "~klaps:%d" % (680 + i), -23, tempo=0.5, gora=900, dl=0.12, bije=False, pan=0.2 * (-1) ** i) for i in range(5)]
    f = c.twarz; [snieg(f + d, 700 + i, 0.8, 0.08, -18) for i, d in enumerate((3, 9, 15))]; e(f + 12, "~czapa", -15, tempo=1.3, bije=False); snieg(f + 12, 704, 2.6, 0.24, -11); e(f + 13, "~tkanina:0.2:103", -13, bije=False)
    # ---- szatnia: małe nóżki stukają o ławkę i stają przy drugim węźle; dwa węzły; mały zatyka dziób, pęcznieje w trzech pompnięciach i wisi jak balon
    s = "szatnia6"; [(e(f - 4, "~tkanina:0.14:%d" % (104 + i), -13, bije=False), e(f, "~zip:0.10", -11 + 3 * i, bije=False), e(f + (8, 2)[i], "~tkanina:0.16:%d" % (107 + i), -15, bije=False)) for i, f in enumerate(C.WEZLY)]; [tup(f, -17, 1.35, 0.2) for f in C.co(U(s, 1) + 4, C.WEZLY[1], 7.85)]; e(c.balon + 1, "~klaps:106", -10, tempo=1.1, dl=0.1, bije=False); [(e(f, "~puch:0.12:%d" % (460 + 120 * i), -8, bije=False), e(f, "~guma:0.14", -10, tempo=0.9 + 0.2 * i, bije=False)) for i, f in enumerate(C.POMPKI)]
    a, b = C.NADYMA; e(a, "~balon:%.2f" % max(0.5, (b - a) / KL), -2, bije=False); e(od("g100") - 3, "krok", -13, tempo=0.5, cieplo=0.8, pan=-0.3); f = od("g101"); [e(f + 3 + 4 * i, "~guma:0.10", -15 + i, tempo=1.5 + 0.1 * i, bije=False) for i in range(5)]
    # ---- tunel: osiem kaloszy, mamut, owinięta łapa staje cicho; ośmiornica macha; mignięcie: ci sami, mali, w błocie; liczenie po głowach, puste 11 i 7 gasną i zapalają się; obie drużyny ruszają z tej samej łapy
    s = "tunel6"; a = c.staja; [e(a + 2 + 3.4 * i, "krok", -11 - (i % 3), tempo=0.8 + 0.07 * (i * 3 % 5), pan=0.7 - 0.05 * i, sala=0.4) for i in range(8)]; [(e(f, "~bum:50:0.4", -8, pan=0.4), e(f, "krok", -7, tempo=0.45, cieplo=1.0, pan=0.4, sala=0.4)) for f in (a + 8, a + 24)]; e(a + 31, "~puch:0.12:480", -16, bije=False, pan=-0.3, sala=0.4); f = c.poznaje; [mlask(f + 11 + 5 * i, 0.4, -15, 0.5) for i in range(3)]; f = C.BLYSK8; [chlup(f + 4 * i, 1.0, -13, 0.4 * (-1) ** i, gora=2600) for i in range(3)]
    f = od("g103"); [e(f + 2 + 2.6 * i, "~cyfra:%d" % (700 if i < 10 else 780), -15, bije=False, pan=(-0.4 if i < 10 else 0.4)) for i in range(20)]; [e(f + 52 + 5 * i, "~cyfra:%d" % h, -12, bije=False) for i, h in enumerate((470, 940))]; [(e(f, "krok", -1 + i, tempo=0.62, cieplo=0.9, sala=0.4, pan=-0.35), e(f, "krok", -1 + i, tempo=0.70, cieplo=0.9, sala=0.4, pan=0.35), e(f, "~bum:54:0.3", -6 + i)) for i, f in enumerate(C.MARSZ)]
    # ---- światło, ryk, gwizdek w pół słowa; plansza; pstryk
    a, g = c.ryk, c.GWIZDEK; f = od("g104"); tup(f + 9, -9, 1.0); e(f + 9, "~pilka:260", -10, bije=False); e(g - 15, "krok", -6, tempo=0.9, pan=0.3); swist(g - 1, -4, 0.30, 1800, -0.2); cios(a, 5, db=-3); e(a, "tlum_ryk", -1, od=0.35, dl=3.2, we=0.02, wy=0.3, bije=False); e(a, "gra_trybuny_gol", -5, od=0.2, dl=2.4, we=0.03, wy=1.0, bije=False); e(g, "~gwizdek:0.62:1", 0, sala=0.35, bije=False, wy=0.03); cios(c.KARTA7, 4, db=-6); e(c.pstryk2, "~wlacznik", -7, bije=False)


# ------------------------------------------------------------------ miks: ustawienia
CICHO = dict(g005=1.5, g006=1.0, g007=2.0, g009=0.5, g026=1.0, g028=1.0, g048=2.0, g052=1.0, g060=1.0, g065=2.0, g071=1.0, g073=1.0, g075=1.0, g086=1.0, g098=2.0)  # o ile dB głośniej szepty
_G = [q["id"] for q in S.GLOSY]
USTAP, PASMO = {i: 6.0 for i in _G}, {i: 5.0 for i in _G}  # o ile dB muzyka ustępuje pod kwestią i o ile jeszcze w samym paśmie mowy (także efekty i tła); gdy są głosy, ustawia to dopasuj()
CEL_MOWY = 14.0  # ile dB mowa ma być nad resztą, w paśmie mowy
WIELKIE = dict(g031=3, g033=3, g034=5, g035=4, g044=3, g047=2, g049=4, g078=3, g104=4.5)  # tu orkiestra i kopnięcie mają zostać wielkie: muzyka ustępuje najwyżej o tyle dB więcej niż zwykle, resztę dokłada głos
ZBIJ = tuple((i,) for i in ("g027", "g031", "g033", "g034", "g035", "g040", "g043", "g044", "g046", "g047", "g049", "g078", "g102", "g104")) + (("g007", 0.35, 5),)  # okrzyki przez trybuny, burzę i orkiestrę; w „dairokuwa” cichy środek słowa
RUCH = dict(bloto6=1.5, kaluze6=-1.5)  # muzyka scena po scenie, dB
FALE = [(Z.KOKARDA6 - 1, C.SUPLY[0] + 5, -4), (Z.GOL11 - 1, C.SUPLY[4] + 5, -3), (Z.GOL21 - 1, C.SUPLY[5] + 5, -3), (Z.balon, od("g100") - 1, -4), (Z.ja - 3, Z.kiwa + 18, -3), (od("g027") - 6, do("g027") + 4, -4), (Z.przytul - 8, Z.idzie6 - 6, -5), (C.STYK - 4, Z.lapa2 - 6, -5), (Z.twarz - 6, do("g098") + 40, -2), (od("g091") - 5, od("g091") + 9, -4)]  # od, do, dB: chwile, w których muzyka ma być bliżej niż głośniej
CEL = -12.6  # LUFS całości, jak w odcinkach 4 i 5
NIC = (Z.PODANIE, Z.STRZAL21 - 0.15)  # piłka jedzie po nitce: nie ma ani jednej próbki dźwięku


def okna(co, przed=2, wejscie=2.5, po=7):  # to samo co W.okna, ale prosto ze scenariusza: działa też przed nagraniem głosów
    g = np.zeros(S.N * 8); t = np.arange(len(g)) / 8
    for q in S.GLOSY: a, b = q["od"], q["do"] + 1; g = np.maximum(g, co.get(q["id"], 0) * np.clip(np.minimum((t - a + przed) / wejscie, (b + po - t) / po), 0, 1))
    return t, g


W.okna = okna


def cisze(): a, b, _ = S.CISZA[1]; return [(*NIC, 0.0), (a - 1, b + 0.5, 0.0)]  # od, do, ile zostaje z muzyki i efektów


def przycisz(tl, cel=-54.0):  # „nikt nie odpowiedział”: wiatr prawie staje; w podaniu tła nie ma wcale
    a, b, _ = S.CISZA[1]; g = min(0, cel - 10 * math.log10((tl[P(a):P(b)].astype(np.float64) ** 2).mean() + 1e-12)); tl *= W.krzywa([(0, 0), (a - 6, 0), (a - 0.5, g), (b, g), (b + 8, 0), (S.N, 0)]).astype(np.float32); W.uciszaj(tl, [(*NIC, 0.0)]); return tl


def skladaj(osobno):  # to, co nie mieści się przed końcem filmu, brzmi dalej od jego początku
    w = np.zeros((N, 2), np.float32)
    for x in W.LISTA:
        if x.get("osobno", False) != osobno: continue
        a, przed = PROMO.dzwiek(x); a = a * SNIEG_DB.get(x["plik"], 1); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); r = a[max(0, N - p):][:N]; a = a[:max(0, N - p)]; w[p:p + len(a)] += a
        if len(r) and x["t"] * KL > Z.KARTA7: w[:len(r)] += r
    return w


def efekty():  # efekty, kopnięcia i tła → osobne pliki, z których potem robi się miks
    os.makedirs(D, exist_ok=True); W.LISTA.clear(); lista(); zapisz = lambda n, x: np.save(os.path.join(D, n + "_surowe.npy"), x.astype(np.float32))
    zapisz("efekty", W.uciszaj(0.58 * skladaj(False), cisze())); zapisz("pof", W.uciszaj(0.58 * skladaj(True), [(*NIC, 0.0)])); zapisz("tla", przycisz(tlo())); print("dźwięków %d, w tym liczonych %d różnych" % (len(W.LISTA), len({x["plik"] for x in W.LISTA if x["plik"][0] == "~"})))


def odbicia(gl):  # „RED!!” kotka odbija się od pustych trybun: ten sam głos, coraz dalej i coraz ciszej; przed ciszą już go nie ma
    from scipy.signal import fftconvolve
    a, b = P(od("g067")), P(do("g067") + 2); y = sosfiltfilt(butter(2, [280, 2300], "band", fs=R, output="sos"), gl[a:b].astype(np.float64), axis=0); p = PROMO.pogłos(); k = P(S.CISZA[1][0] - 1)
    if np.abs(y).max() < 1e-6: return
    for f, g in C.ECHA: m = np.stack([fftconvolve(y[:, j], p[:, j]) for j in (0, 1)], 1); m *= 0.8 * np.sqrt((y ** 2).sum() / (m ** 2).sum()); m[:len(y)] += 0.6 * y; i = P(f); m = m[:max(0, k - i)] * g; n = min(len(m), int(0.15 * R)); m[-n:] *= np.linspace(1, 0, n)[:, None] ** 1.5; gl[i:i + len(m)] += m


def ogony(ile=10.0):  # wystrzał i słowo w tej samej chwili: uderzenie zostaje całe, a po 40 ms jego pasmo mowy ustępuje głosowi; dół dudni dalej
    HUKI or (W.LISTA.clear(), lista()); t = np.arange(S.N * 8) / 8; g = np.zeros(len(t))
    for f in HUKI:
        if any(q["od"] - 5 <= f <= q["do"] for q in S.GLOSY): g = np.maximum(g, ile * np.clip(np.minimum((t - f - 1.2) / 0.6, (f + 11 - t) / 4), 0, 1))
    return t, g


def pierwsza_gloska(gl, ile=4.0):  # okrzyk zaczyna się razem z wystrzałem: „i” z „itō” o ile dB głośniej, żeby przez niego przeszło
    for q in S.GLOSY:
        if any(q["od"] - 1 <= f <= q["od"] + 3 for f in KOPIE): a, b, c = P(q["od"] - 1), P(q["od"] + 5.5), P(q["od"] + 7.5); w = 10 ** (ile / 20); gl[a:b] *= np.float32(w); gl[b:c] *= np.linspace(w, 1, c - b, dtype=np.float32)[:, None]


def _moce(x):  # moc w dwóch częściach pasma mowy (samogłoski, spółgłoski), co 10 ms
    m = N // 480 * 480; return np.stack([(sosfiltfilt(butter(2, b, "band", fs=R, output="sos"), x.mean(1))[:m].reshape(-1, 480) ** 2).mean(1) for b in ([400, 900], [900, 6000])], 1).astype(np.float32)


def _slychac_glos(g, q):  # okienka po 10 ms, w których w tej kwestii naprawdę słychać głos; gdy zaczyna się razem z kopnięciem, bez pierwszych sześciu klatek
    a, b = q["od"], q["do"]; a += 6 * any(a - 1 <= f <= a + 3 for f in KOPIE) * (b - a > 12); i = np.arange(P(a) // 480, min(len(g), P(b) // 480)); e_ = g[i].sum(1); return i[e_ > max(1e-10, np.percentile(e_, 90) * 0.06)] if len(i) else i


KOPIE = (Z.STRZAL6, Z.STRZALd1, Z.STRZALd2, Z.STRZALd3, Z.STRZAL11, Z.STRZAL21)


def dopasuj(gl, mu, ef, tl, pf):  # o ile pod każdą kwestią zejść z muzyką, efektami i tłem, żeby słowa były CEL_MOWY dB nad resztą; nie więcej, niż trzeba, żeby muzyka nie falowała
    G_, M_, E_, T_, K_ = (_moce(x) for x in (gl, mu, ef, tl, pf)); d = lambda x: 10 ** (-x / 10)
    for q in S.GLOSY:
        i = _slychac_glos(G_, q); k = q["id"]
        if not len(i): continue
        g, m, f, t, s = (y[i].mean(0) for y in (G_, M_, E_, T_, K_))
        def ile(x): u, w = 6 + x, max(2.0, 5 + 0.6 * x); r = (m * d(u) + f * d(0.7 * u) + t * d(0.6 * u)) * np.array([1, d(w)]) + s; return 10 * math.log10(g.sum() / (r.sum() + 1e-14)), u, w
        kroki = np.arange(-3, WIELKIE.get(k, 5) + 0.1, 0.5); x = next((x for x in kroki if ile(x)[0] >= CEL_MOWY), kroki[-1]); jest, USTAP[k], PASMO[k] = ile(x); CICHO[k] = CICHO.get(k, 0) + float(np.clip(10.5 - jest, 0, 3.5))
    print("pod kwestiami muzyka schodzi o %.0f–%.0f dB, najczęściej o %.0f" % (min(USTAP.values()), max(USTAP.values()), np.median(list(USTAP.values()))))


def mowa(gl, tlo_):  # wynik: ile dB każda kwestia jest nad całą resztą
    G_, T_ = _moce(gl), _moce(tlo_); w = {}
    for q in S.GLOSY: i = _slychac_glos(G_, q); w[q["id"]] = 10 * math.log10(G_[i].sum(1).mean() / (T_[i].sum(1).mean() + 1e-14)) if len(i) else -99
    s = sorted(w.items(), key=lambda q: q[1]); print("  mowa nad tłem: mediana %.1f dB; najsłabiej:" % np.median(list(w.values())), "  ".join("%s %.1f" % q for q in s[:12])); return w


def miks(gdzie=""):
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); czas = np.arange(N) / R * KL; f32 = lambda x: x.astype(np.float32)
    def wcz(n): p = os.path.join(D, n); x = np.load(p) if os.path.exists(p) else np.zeros((N, 2), np.float32); return np.concatenate([x, np.zeros((max(0, N - len(x)), 2), np.float32)])[:N]
    kolo = lambda f, x: f(np.concatenate([x[-R:], x, x[:R]]))[R:-R]; jasno = lambda x: garb(x, 2600, 2) - 0.5 * sosfiltfilt(butter(2, 75, "low", fs=R, output="sos"), x, axis=0)  # filtry liczone w kole: na łączeniu końca z początkiem nie ma skoku
    gl = wcz("glosy_surowe.npy"); sa = bool(np.abs(gl).max() > 1e-6); pkt = [x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH.get(k, 0)), (s["do"] - 0.5, RUCH.get(k, 0)))]
    mu = W.uciszaj(wcz("muzyka_surowa.npy"), cisze()); fala = f32(10 ** (sum(x * np.clip(np.minimum((czas - a) / 6 + 0.5, (b - czas) / 10 + 0.5), 0, 1) for a, b, x in FALE) / 20))[:, None]; mu = f32(0.40 * mu * fala * W.krzywa(pkt)); ef = f32(kolo(jasno, wcz("efekty_surowe.npy"))); tl = wcz("tla_surowe.npy"); pf = f32(kolo(jasno, wcz("pof_surowe.npy")))
    if sa: pf = f32(W.wneka(pf, *ogony(), 350, 7500)); ef = f32(W.wneka(ef, *ogony(5.0), 350, 7500)); [zbij(gl, *q) for q in ZBIJ]; pierwsza_gloska(gl); glosniej = lambda x: f32(x * 10 ** (np.interp(czas, *okna(CICHO, 1, 1, 2)) / 20)[:, None]); bylo = dict(CICHO); surowe = gl; dopasuj(glosniej(gl), mu, ef, tl, pf); gl = glosniej(surowe); del surowe; CICHO.clear(); CICHO.update(bylo); odbicia(gl); W.uciszaj(gl, [(*NIC, 0.0)])
    pas = okna(PASMO); mu = f32(W.wneka(f32(mu * W.ustepuje(1.0, USTAP)), *pas)); ef = f32(W.wneka(f32(ef * W.ustepuje(0.7, USTAP)), *pas)); ef += f32(W.wneka(f32(tl * W.ustepuje(0.6, USTAP)), *pas)); ef += pf; del tl, pf
    s = gl + mu + ef; s = f32(sosfilt(butter(2, 30, "high", fs=R, output="sos"), np.concatenate([s[-R:], s, s[:R]]), axis=0)); s[P(NIC[0]) + R + int(0.004 * R):P(NIC[1]) + R] = 0; wzm = 1.0  # ogon filtra też milknie
    for i in range(6):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * np.float32(wzm); kol = 0.60; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = W.ogranicz(x); y = f32(y[R:-R]); L = W.lufs(y)
        if abs(CEL - L) < 0.03: break
        wzm *= 10 ** ((CEL - L) / 20)
    wavfile.write(os.path.join(D, gdzie, OD.NAZWA + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("%s.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, wzmocnienie %.1f dB, ogranicznik najwyżej %.1f dB%s" % (OD.NAZWA, len(y) / R, W.lufs(y), W.szczyt(y), 20 * math.log10(wzm), 20 * math.log10(w.min()), "" if sa else "; BEZ GŁOSÓW (cisza w miejscach kwestii)"))
    d = lambda x, a, b: 10 * math.log10((x[P(a):P(b)].astype(np.float64) ** 2).mean() + 1e-9)
    for k, sc in S.SCENY.items(): print("  %-12s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, *(d(x, sc["od"], sc["do"]) + z for x, z in ((y, 0), (mu, 20 * math.log10(wzm)), (ef, 20 * math.log10(wzm)), (gl, 20 * math.log10(wzm))))))
    print("  cisze:", "  ".join("%s %d–%d: %.0f dB" % (n, a, b, d(y, a, b)) for a, b, n in [(P0, P1, n) for P0, P1, n in S.CISZA] + [(NIC[0] + 1, NIC[1], "od podania do kopnięcia")]), "  pętla: ostatnia próbka %.4f, pierwsza %.4f" % (y[-1, 0], y[0, 0]))
    w = mowa(gl, mu + ef) if sa else {}; zle = ["głośność"] * (not -13.5 <= W.lufs(y) <= -10) + ["szczyt"] * (W.szczyt(y) > -0.5) + ["nie jest cicho: " + n for a, b, n in S.CISZA if d(y, a, b + 1) > -34] + ["słowa giną: " + " ".join(i for i, x in w.items() if x < 6)] * any(x < 6 for x in w.values())
    print("  WYNIK:", "; ".join(zle) if zle else "głośność, szczyt i cisze w normie" + (", każda kwestia nad tłem" if sa else "; mowy nad tłem nie ma jeszcze jak zmierzyć")); return not zle


def wszystko():  # jedno polecenie po każdej zmianie głosów albo planu; każdy krok osobno, bo bierze nowy czas słów i oddaje pamięć
    n = C.niepasujace()
    if n: sys.exit("STOP: nagrania leżą na innym planie niż obecny scenariusz (%d: %s). Najpierw ułóż głosy (glosy.py), potem powtórz to polecenie." % (len(n), " ".join(n[:8])))
    s = os.path.join(D, "slowa.json"); n is None and os.path.exists(s) and os.remove(s)
    for a in [["chwile.py", "slowa"]] * (n is not None) + [["muzyka.py"], ["dzwiek.py"], ["dzwiek.py", "posluchaj"]]:
        print("—", *a, flush=True); k = subprocess.run([sys.executable, "-B", os.path.join(TU, a[0]), *a[1:]]).returncode
        if k and a != ["dzwiek.py"]: sys.exit("STOP: %s nie skończył (kod %d)" % (a[0], k))
        if a == ["dzwiek.py"]: kod = k
    sys.exit(kod)


# ------------------------------------------------------------------ do posłuchania bez obrazu
IMIE = dict(siodemka="SIÓDEMKA", pingwin="MAŁY", druzyna="DRUŻYNA", goryl="GORYL", narrator="NARRATOR", kotek="KOTEK", szop="SZOP", rudy="RUDY", czarny="CZARNY", golab="GOŁĄB", bracia="BRACIA", trybuny_a="TRYBUNY", trybuny_b="TRYBUNY", mlody_nine="MŁODY NINE", kaczorek="KACZOREK", puddles="THE PUDDLES", nine_golab="NINE I GOŁĄB", komentator="KOMENTATOR", sedzia="SĘDZIA", dziewiatka="NINE", urzednik="URZĘDNIK")
SCENA = dict(lampa6="Ostatnia lampa", tytul6="Plansza: THE LAST PASS", dach6="Dach w nocy", bloto6="Pierwsza kałuża", trener6="Gołąb w kałuży", koszulki6="Dwie koszulki", kartka6="Kartka na wietrze", karton6="W kartonie, noc", polnoc6="Północ, trzy próby", droga6="Trzy mecze i droga do domu", mecz6="Część 2: finał", podanie6="Ostatnie podanie", jedno6="Jedno miejsce", szalik6="Świt, szalik", nikt6="Nikt nie odpowiada", komin6="Za kominem", druga_strona="Część 3: druga strona dachu", sam6="Zostaje na dole", miski6="Dwie miski", trening6="Kopnięcia", kaluze6="THE PUDDLES", razem6="Grać z nim, jeszcze raz", prawda6="Minutę wcześniej", notes6="Ptak pocztowy", sekret6="Obietnica i dach z łapy", szatnia6="Rano w szatni", tunel6="Tunel", gwizdek6="Gwizdek", koniec6="Plansza: EPISODE 7")


def slychac():  # klatka → co teraz słychać; dla kogoś, kto słucha bez obrazu
    c = Z; return [(c.PSTRYK, "zapala się lampa; pierwsze dwie nuty to odpowiedź czarnego"), (C.KULEJE[0][0], "Siódemka odchodzi i utyka"), (c.TYTUL, "szalik napina się jak lina i pęka"), (c.plop, "mały siada w śniegu"), (c.ogon, "ogon puszy się jak szczotka"), (c.platek, "kamera spada z płatkiem śniegu"), (c.CHLUP, "CHLUP: lato, walc z błota i patyków"), (c.kich, "rudy kicha"), (C.OTRZAS[0], "czarny się otrząsa"), (c.podanieA, "podanie i jazda na brzuchu"), (c.GOLA, "gol"), (C.BRAMKI[0][0], "bramka z patyków skrzypi i pada"), (C.STAWIAJA[0], "bracia stawiają bramkę"), (c.GOLB, "drugi gol, bramka pada"), (c.GOLC, "trzeci gol, bramka pada"),
        (c.kap, "z dzioba gołębia: kap, kap, kap"), (c.ja, "czarny pyta bez słowa: ja?"), (c.kiwa, "gołąb kiwa głową: druga nuta"), (C.KRESKI11[0], "dwie kreski w notatniku"), (c.koszulki, "gołąb wyrzuca dwie koszulki z pudła rzeczy znalezionych"), (c.krople, "pierwsze krople"), (c.cien7, "łapa jak dach, pod nią nie pada"), (c.wiatr, "wiatr i kartka"), (c.plask, "kartka na pyszczku"), (c.kreska, "pazur jedzie po czerwonej kresce"), (c.szalik, "i dalej, po szaliku"), (U("karton6", 3), "cisza i świerszcz"), (c.plaskA, "plask, buzią w błoto"), (c.paczka, "obaj zawiązani jak paczka"), (c.SKOK6, "skok"), (c.szarzeje, "świat szarzeje, zostaje nitka"), (c.koralik, "piłka jedzie po nitce jak koralik"), (c.STRZAL6, "RED THREAD: kopnięcie razem ze słowem"), (C.SUPLY[0], "nitka zaciska kokardę"), (c.pada6, "bramka pada, szopy biją brawo"),
        (U("droga6", 1), "mecz pierwszy: trzy szopy i wiadro"), (c.STRZALd2, "mecz drugi: ławki"), (U("droga6", 4), "mecz trzeci: całe trybuny"), (C.WZDYCHA, "bramkarz w pudełku wzdycha"), (c.GRZMOT, "grzmot, koniec części 1"), (c.dywan, "mistrzowie rozwijają dywan"), (c.slizg, "młody Nine jedzie na brzuchu"), (c.TRZECH, "trzech Nine'ów i trzy piłki"), (c.GOL01, "gol dla mistrzów, 0:1"), (c.MLYN, "kontratak: osiem kaloszy, marsz THE PUDDLES"), (c.MLYN + 37, "mistrz sam podaje do czarnego"), (c.mlot, "rudy krąży na szaliku"), (c.STRZAL11, "RED THREAD, 1:1"), (U("mecz6", 12), "młody Nine patrzy na czarnego, zbiera się burza"), (U("podanie6", 1), "burza, dziesięć sekund"), (c.mija1, "czarny mija jednego"), (c.mija2, "i drugiego"), (c.TRZASK, "trzask"), (c.zwalnia, "świat zwalnia, bije serce"), (C.PYTANIE[0], "dwie nuty rudego: pytanie"), (C.PUSTE, "tu zawsze była odpowiedź"), (c.PODANIE, "PODANIE: zupełna cisza"), (c.STRZAL21, "kopnięcie, wszystko wraca naraz"), (c.GOL21, "2:1"), (U("podanie6", 11) + 25, "kaczorek spada z płotu"), (U("podanie6", 13), "czarny przy słupku, na trzech łapach"), (c.BIEGNIE, "gołąb biegnie"),
        (c.bebni, "deszcz na kartonie, kubek z dwoma uszami"), (c.parasol, "parasol"), (c.zadlugo, "spojrzenie o sekundę za długie"), (c.ciagnie, "kociak, kociak i karton jadą po błocie"), (c.kreska1, "pierwsza kreska"), (c.kreska2, "druga kreska, taka sama nuta"), (c.koszulka11, "koszulka przez głowę"), (c.przytul, "uścisk"), (c.idzie6, "szalik rozwija się coraz dalej"), (c.NAPINA, "napina się"), (c.GRYZIE, "przegryza wełnę, melodia urywa się w połowie"), (c.odlatuje, "czerwony koniec odlatuje"), (c.SKOKn, "szary stadion, dorosłe „RED!!”"), (c.echo1, "echo"), (c.echo2, "cichsze echo"), (S.CISZA[1][0], "nic"), (c.komin, "goryl płacze fontannami za kominem"), (c.obrecz, "kamera płynie na drugą stronę dachu"), (c.tup, "tup, tup, tup"), (C.STYK, "końce szalika się stykają: jedna nuta"), (c.lapa2, "łapa wychodzi z cienia"), (c.macha, "czarny macha"), (c.gasnie, "uśmiech gaśnie"), (c.mleko1, "mleko do pierwszej miski"), (c.mleko2, "i do drugiej"), (c.owija, "owija łapę szalikiem"), (c.pofT, "„pof”, ten sam co u małego"), (c.seria, "osiem kopnięć, od „pof” do huku; ostatnie trzy trafiają w tekturowego brata"), (c.BUM, "BUM"),
        (c.wtacza, "kałuże bez braci"), (c.Gmamut, "strzela mamut"), (c.Gglowy, "strzela każda głowa"), (c.Gosiem, "strzela ośmiornica, osiem razy"), (od("g079") - 5, "marsz z dziurą tam, gdzie wołał rudy"), (c.nine, "z cienia wychodzi Nine"), (c.cofa, "taśma się cofa"), (c.spiewa, "rudy śpiewa w kartonie swoje dwie nuty"), (do("g088"), "odpowiedź: ostatnie podanie"), (c.dziob, "zza komina wysuwa się dziób"), (c.mig, "mignięcie z odcinka 1"), (c.wzrusza, "wzrusza ramionami"), (c.lapie, "złapany w biegu, nóżki w powietrzu"), (C.DACH8, "łapa jak dach, te same nuty co nad koszulkami"), (c.twarz, "jego twarz"), (C.WEZLY[0], "dwa węzły"), (C.POMPKI[0], "mały nadyma się jak balon, w trzech pompnięciach"), (c.staja, "druga drużyna w tunelu"), (do("g102") + 2, "oba instrumenty naraz, każdy w swoim tempie"), (c.ruszaja, "ruszają z tej samej łapy"), (c.ryk, "ryk stadionu"), (c.GWIZDEK, "GWIZDEK"), (c.KARTA7, "plansza: samo pytanie"), (c.pstryk2, "pstryk; film zaczyna się od nowa")]


def posluchaj():
    n = "odcinek6_dzwiek"; mm = lambda k: "%d:%02d" % (k // KL // 60, k // KL % 60); czysty = lambda s, m=" ": (s or "„odcinek szósty”").replace("^", "").replace(" / ", m); zd = sorted([(round(f), "", x) for f, x in slychac()] + [(x["od"], x["id"], "%s: %s" % (IMIE[x["kto"]], czysty(x["en"]))) for x in S.GLOSY]); bez = "" if os.path.exists(os.path.join(D, "glosy_surowe.npy")) else " GŁOSÓW JESZCZE NIE MA: w ich miejscach jest cisza."
    O = ["ODCINEK 6 „THE LAST PASS”: muzyka i efekty do obecnego planu, bez obrazu (%.1f s).%s Część 2 zaczyna się w %s, część 3 w %s." % (S.N / KL, bez, mm(S.CZESCI[1]), mm(S.CZESCI[2]))]
    for i, (k, s) in enumerate(S.SCENY.items()): O += ["", "%s  %d. %s" % (mm(s["od"]), i + 1, SCENA[k])] + ["      %s  %s" % (mm(f), "%s  %s" % (g, x) if g else "♪ " + x) for f, g, x in zd if s["od"] <= f < s["do"]]
    open(os.path.join(D, n + "_opis.txt"), "w", encoding="utf-8-sig").write("\n".join(O) + "\n"); czas = lambda k: "%d:%02d:%05.2f" % (k // KL // 3600, k // KL // 60 % 60, k / KL % 60)
    A = ["[Script Info]", "PlayResX: 720", "PlayResY: 720", "WrapStyle: 0", "[V4+ Styles]", "Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, Bold, Outline, Shadow, Alignment, MarginL, MarginR, MarginV"] + ["Style: %s,Segoe UI,%d,%s,&H00301A10,%d,%d,0,%d,40,40,%d" % s for s in (("scena", 22, "&H00B09880", 0, 2, 8, 26), ("slychac", 38, "&H0037C8FF", 1, 3, 8, 170), ("en", 50, "&H00FFFFFF", 1, 4, 5, 0), ("kto", 28, "&H00D8B8A0", 0, 2, 2, 120), ("czas", 24, "&H00B09880", 0, 2, 2, 40))] + ["[Events]", "Format: Layer, Start, End, Style, Text"]
    A += ["Dialogue: 0,%s,%s,scena,%s" % (czas(s["od"]), czas(s["do"]), SCENA[k]) for k, s in S.SCENY.items()]; sl = sorted((round(f), x) for f, x in slychac()); A += ["Dialogue: 0,%s,%s,slychac,%s" % (czas(f), czas(min(sl[i + 1][0] if i + 1 < len(sl) else S.N, f + 150)), x) for i, (f, x) in enumerate(sl)]; A += ["Dialogue: 0,%s,%s,czas,%s   ·   klatka %d" % (czas(f), czas(f + 15), mm(f), f) for f in range(0, S.N, 15)]
    for i, x in enumerate(S.GLOSY): kon = min(x["do"] + 14, S.GLOSY[i + 1]["od"] - 1 if i + 1 < len(S.GLOSY) else S.N); A += ["Dialogue: 0,%s,%s,%s,%s" % (czas(x["od"] - 1), czas(max(kon, x["od"] + 6)), s, y) for s, y in (("kto", "%s  ·  %s" % (x["id"], IMIE[x["kto"]])), ("en", czysty(x["en"], "\\N")))]
    open(os.path.join(D, n + ".ass"), "w", encoding="utf-8-sig").write("\n".join(A)); ff = lambda *a: subprocess.run(["ffmpeg", "-v", "error", "-y", *a], cwd=D, check=True, stdin=subprocess.DEVNULL); wav = OD.NAZWA + ".wav"; ff("-i", wav, "-c:a", "libmp3lame", "-b:a", "192k", "-metadata", "title=Odcinek 6: dźwięk", n + ".mp3")
    ff("-f", "lavfi", "-i", "color=c=0x101A30:s=720x720:r=%d:d=%.3f" % (KL, S.N / KL), "-i", wav, "-vf", "subtitles=%s.ass" % n, "-c:v", "libx264", "-preset", "veryfast", "-crf", "26", "-pix_fmt", "yuv420p", "-threads", "4", "-c:a", "libmp3lame", "-b:a", "192k", "-shortest", "-movflags", "+faststart", n + "_na_komputer.mp4"); ff("-i", n + "_na_komputer.mp4", "-i", wav, "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", n + "_na_telefon.mp4")
    os.remove(os.path.join(D, n + ".ass")); print("\n".join("%s: %.1f MB" % (x, os.path.getsize(os.path.join(D, x)) / 1e6) for x in (n + ".mp3", n + "_opis.txt", n + "_na_komputer.mp4", n + "_na_telefon.mp4")))


NOWE = "chlup:1:1 chlup:2:1 plask:1:1 plask:1.8:1 mlask:1:1 mlask:2.4:1 brzuch:0.9:1 patyki:6:1 galaz wiadro:1 kubek:1 miska:1 mleko:0.48 szalik:1.1:1 lina:1.2 gryz:1 koralik:0.7 wzdech spiew:0.93:1 slon:0.55 parasol balon:2.5 zarowka wlacznik".split()


def brzmienia():
    k = os.path.join(D, "brzmienia"); os.makedirs(k, exist_ok=True)
    for n in NOWE:
        y = nasze("~" + n); wavfile.write(os.path.join(k, n.replace(":", "_") + ".wav"), R, (0.7 * y * 32767).astype(np.int16)); w = np.abs(np.fft.rfft(y)) ** 2; f = np.fft.rfftfreq(len(y), 1 / R); m = len(y) // 12 * 12; q = np.sqrt((y[:m].reshape(12, -1) ** 2).mean(1))
        print("%-14s %.2f s  środek %5.0f Hz  dół <200: %3.0f%%  góra >4k: %3.0f%%  " % (n, len(y) / R, (w * f).sum() / w.sum(), 100 * w[f < 200].sum() / w.sum(), 100 * w[f > 4000].sum() / w.sum()), " ".join("%3.0f" % (20 * math.log10(x + 1e-4)) for x in q))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a == ["posluchaj"]: posluchaj()
    elif a == ["brzmienia"]: brzmienia()
    elif a == ["wszystko"]: wszystko()
    else: "miks" in a or efekty(); sys.exit(0 if miks(next((x for x in a if x != "miks"), "")) else 1)
