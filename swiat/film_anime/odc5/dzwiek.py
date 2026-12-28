# -*- coding: utf-8 -*-
"""Ścieżka odcinka 5: dziesięć pojedynków, ciemność, kulisy i miks z muzyką oraz głosami.
PYTHONUTF8=1 python -B swiat/film_anime/odc5/dzwiek.py        → wszystko: efekty, sonar.json i miks: robocze/film_anime5/dzwiek/film_anime5.wav (48 kHz, stereo), muzyka.wav, efekty.wav, glosy.wav i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/odc5/dzwiek.py miks   → sam miks z gotowych ścieżek (pół minuty): po wymianie kwestii wystarczy `glosy.py czasy` i to polecenie; muzyki ani efektów nie trzeba liczyć od nowa
PYTHONUTF8=1 python -B swiat/film_anime/odc5/dzwiek.py posluchaj → z gotowego miksu: odcinek5_dzwiek.mp3, _opis.txt (co kiedy słychać), _na_komputer.mp4 i _na_telefon.mp4 (ciemna plansza z napisami, bo obrazu jeszcze nie ma)
Najpierw glosy.py i muzyka.py. Chwile biorą się ze scenariusza i z chwile.py.
Każde kopnięcie to huk (~armata z odcinka 4) i dopiero na nim barwa danego strzału. „Pof” to zawsze ta sama próbka, tak samo głośno. „Pof” i huki kopnięć idą osobną ścieżką (pof_surowe.npy), której mowa nie ścisza: kopnięcie pada nieraz dwie klatki po okrzyku.
sonar.json: dźwięki, które w ciemności rysują kontury: klatka, kto, skąd (x, g) i jak mocno; siła jest zmierzona z gotowych efektów, nie wpisana.
Koniec filmu wybrzmiewa w jego początek: ogony ostatnich dźwięków i niski dron są zamknięte w kole."""
import ast, functools, importlib.util, json, math, os, subprocess, sys, zlib
os.environ.update(ODC="5", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduły z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402


def _wczytaj(nazwa, *p): q = importlib.util.spec_from_file_location(nazwa, os.path.join(*p)); m = importlib.util.module_from_spec(q); q.loader.exec_module(m); os.environ["ODC"] = "5"; return m


C = _wczytaj("chwile_odc5", TU, "chwile.py"); _plan = sys.modules.pop("plan", None); D3 = _wczytaj("dzwiek_odc3", OD.WSP, "odc3", "dzwiek.py"); sys.modules["plan"] = _plan  # film promocyjny ma własny plan.py
import numpy as np  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.ndimage import uniform_filter1d  # noqa: E402
from scipy.signal import butter, sosfilt, sosfiltfilt  # noqa: E402
W, O2, PROMO, garb = D3.W, D3.O2, D3.PROMO, D3.garb
R, KL, N, P, D = W.R, W.KL, W.N, W.P, W.D
e, cios, swist, narasta, snieg, buczek, Z, od, do, U, slowo = W.e, W.cios, W.swist, W.narasta, D3.snieg, D3.buczek, D3.Z, D3.od, D3.do, D3.U, C.slowo
_pas, _tony, _trzaski = O2._pas, O2._tony, D3._trzaski
assert D3.S is S and "film_anime5" in D


def _pozycz(plik, *nazwy, **ns):  # pojedyncze funkcje z odcinka 4; całego pliku nie da się wczytać, bo jego chwile są z innego scenariusza
    t = open(plik, encoding="utf-8").read(); g = dict(ns)
    for q in ast.parse(t).body:
        if isinstance(q, ast.FunctionDef) and q.name in nazwy: exec(compile(ast.Module([q], []), plik, "exec"), g)
    return [g[n] for n in nazwy]


# ------------------------------------------------------------------ nowe dźwięki, wszystkie liczone
_wez = PROMO.wez; SNIEG_DB = {}
nasze4, miekki_snieg, trybuny, zbij = _pozycz(os.path.join(OD.WSP, "odc4", "dzwiek.py"), "nasze", "miekki_snieg", "trybuny", "zbij", np=np, R=R, N=N, P=P, od=od, do=do, functools=functools, zlib=zlib, _pas=_pas, _tony=_tony, _trzaski=_trzaski, PROMO=PROMO, sosfiltfilt=sosfiltfilt, butter=butter, _wez=_wez, SNIEG_DB=SNIEG_DB)


@functools.lru_cache(None)
def nasze(nazwa):  # „~nazwa:liczby” → próbki mono albo None, gdy dźwięk jest z wcześniejszych odcinków
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(zlib.crc32(nazwa.encode())); os_ = lambda dl: (int(dl * R), np.arange(int(dl * R)) / R); szum = lambda n: r.standard_normal(n); jeden = lambda y: y / np.abs(y).max()
    if c[0] == "sonar":  # Hz, długość: krąg światła rozchodzi się w ciemności: czysty ton z miękkim początkiem, drugi ton o kwintę wyżej i powietrze, które ucieka w dół
        n, t = os_(a[1]); x = t / a[1]; f = a[0] * (1 + 0.03 * np.exp(-t * 60)); fa = 2 * np.pi * np.cumsum(f) / R
        y = (np.sin(fa) + 0.35 * np.sin(1.5 * fa + 1) * np.exp(-t * 2) + 0.12 * np.sin(3.01 * fa)) * np.minimum(1, t / 0.012) * np.exp(-t * 3.4 / a[1]) * (1 + 0.12 * np.sin(2 * np.pi * 5.2 * t)); y = jeden(y) + 0.13 * jeden(PROMO._pasma(n, lambda x: 5200 * 2 ** (-3.2 * x ** 0.6), 0.6, 17)) * np.minimum(1, t / 0.03) * (1 - x) ** 2
    elif c[0] == "kwestia":  # numer kwestii, odcięcie w Hz: ten sam głos zza mgły, już bez słów
        y0 = np.load(os.path.join(D, "glosy_surowe.npy"), mmap_mode="r"); i = "g%02d" % int(a[0]); y = np.asarray(y0[P(od(i)):P(do(i) + 4)], np.float64).mean(1); y = sosfiltfilt(butter(4, [180, a[1]], "band", fs=R, output="sos"), y)
    elif c[0] == "pokrywka":  # długość: blaszana pokrywa kręci się na ziemi coraz szybciej i coraz ciszej, aż się położy
        n, t = os_(a[0]); y = np.zeros(n); f, k, i = 0.0, 0.15, 0
        while f < a[0] - 0.03:
            q = t[:n - int(f * R)]; g = 1 - 0.8 * f / a[0]; y[int(f * R):] += g * (_tony(q, 610 * (1 + 0.05 * (i % 2)), ((1, 1, 34), (1.73, 0.8, 40), (2.61, 0.6, 52), (4.1, 0.4, 75))) + 0.5 * _pas(szum(len(q)), 1200, 6500) * np.exp(-q * 240)); f += k; k = max(0.016, k * 0.86); i += 1
        y *= np.clip((a[0] - t) / 0.02, 0, 1)
    elif c[0] == "murawa":  # długość: ziemia pęka na pół: seria głuchych trzasków, każdy dalej od poprzedniego, i niski jęk
        n, t = os_(a[0]); x = t / a[0]; y = 0.7 * jeden(_pas(szum(n), 45, 240)) * np.sin(np.pi * x) ** 0.5; f = 0.0
        while f < a[0] * 0.92: i = int(f * R); q = t[:n - i]; y[i:] += r.uniform(0.5, 1) * (jeden(_pas(szum(n - i), 260, 4200)) * np.exp(-q * 55) + 0.7 * np.sin(2 * np.pi * np.cumsum(90 + 160 * np.exp(-q * 60)) / R) * np.exp(-q * 22)); f += r.uniform(0.05, 0.16)
        y *= np.minimum(1, (a[0] - t) / 0.12)
    elif c[0] == "kreski":  # długość, ziarno: cieniutki głos kreski rysowanej w ciemności, ledwie szmer
        n, t = os_(a[0]); x = t / a[0]; y = _pas(szum(n), 3200, 9000) * np.sin(np.pi * x) ** 1.2 * (0.6 + 0.4 * np.sin(2 * np.pi * 70 * t))
    else: return nasze4(nazwa)
    return y / np.abs(y).max()


def wez(n):
    if n[0] != "~": return _wez(n)
    if n.startswith("~snieg"): return miekki_snieg(n)
    y = nasze(n); return _wez(n) if y is None else np.repeat(y[:, None], 2, 1)


PROMO.wez = wez


# ------------------------------------------------------------------ tła: każde ma głośność 1, a poziom w czasie dają tabele niżej
def _kolo(widma, ziarno):  # szum i tony zamknięte w kole długości filmu: koniec przechodzi w początek bez szwu
    r = np.random.default_rng(ziarno); f = np.fft.rfftfreq(N, 1 / R); w = np.zeros((N, 2)); t = np.arange(N) / N * 2 * np.pi
    for sr, sz, m, kr in widma:
        for k in (0, 1): y = np.fft.irfft(np.exp(-(np.log2(np.maximum(f, 1) / sr) / sz) ** 2) * np.exp(2j * np.pi * r.random(len(f))), N); w[:, k] += y / y.std() * m * (0.75 + 0.25 * np.sin(kr * t + k))
    return w


@functools.lru_cache(None)
def dron():  # ciemność: G i D bardzo nisko, a nad nimi tyle środka, żeby telefon też coś zagrał; tony mają całkowitą liczbę okresów w filmie
    t = np.arange(N) / R; dl = N / R; w = np.zeros((N, 2)); hz = lambda f: round(f * dl) / dl
    for f, g, wol in ((49.0, 1.0, 5), (73.42, 0.55, 7), (98.0, 0.7, 9), (146.83, 0.35, 11), (196.0, 0.30, 8), (293.66, 0.14, 13), (392.0, 0.10, 10)):
        for k in (0, 1): w[:, k] += g * np.sin(2 * np.pi * hz(f * (1 + 0.0015 * (2 * k - 1))) * t + k) * (0.7 + 0.3 * np.sin(2 * np.pi * wol * t / dl + k))
    w = w + 0.35 * _kolo(((170, 0.6, 1.0, 9), (520, 0.4, 0.4, 14)), 51); return w / w.std()


@functools.lru_cache(None)
def lampka():  # za kulisami: ciepłe światełko: łagodny szum i dwa ciche tony, jak lampka nocna pod kołdrą
    t = np.arange(N) / R; y = 0.5 * np.sin(2 * np.pi * 174.61 * t) * (1 + 0.2 * np.sin(2 * np.pi * 0.31 * t)) + 0.3 * np.sin(2 * np.pi * 261.63 * t) * (1 + 0.3 * np.sin(2 * np.pi * 0.23 * t)); return (lambda w: w / w.std())(np.repeat(y[:, None], 2, 1) + _kolo(((900, 0.9, 0.35, 21), (320, 0.5, 0.5, 13)), 52))


@functools.lru_cache(None)
def zza_mgly():  # mecz wielkich słyszany zza mgły: gwar trybun bez góry
    w = sosfiltfilt(butter(3, [90, 620], "band", fs=R, output="sos"), trybuny(), axis=0); return w / w.std()


# ------------------------------------------------------------------ zdarzenia
POF_DB, SLADY, ZNAK = -1.0, [], [0]


def slad(f, co, kto, x=0.0, g=0.3, przed=2):  # dźwięki dopisane od poprzedniego śladu, które padają w tej chwili, rysują w ciemności kontur; siłę dopisze pomiar
    SLADY.append(dict(klatka=f, co=co, kto=kto, x=x, g=g, sam=[q for q in W.LISTA[ZNAK[0]:] if f - przed <= q["t"] * KL <= f + 3])); ZNAK[0] = len(W.LISTA)


def pof(f, ile=20, x=0.0, g=0.0, kto="maly"):  # mały kopie: „pof” zawsze ten sam i zawsze tak samo głośno; w ciemności ma tylko swoją stronę
    e(f, "gra_dw_pof", POF_DB, sala=0.10, bije=False, osobno=True, pan=0.55 * x); e(f, "pop", POF_DB - 12, tempo=0.9, dl=0.1, bije=False, osobno=True, pan=0.55 * x)
    ile and e(f + 1.5, "~toczy:%.2f:5:1" % (ile / KL), POF_DB - 15, bije=False, osobno=True, pan=0.55 * x); Z.CIEMNO < f < Z.KULISY and slad(f, "pof", kto, x, g)


def krag(f, hz, dl, db, pan=0.0): e(f, "~sonar:%s:%s" % (hz, dl), db, bije=False, sala=0.6, pan=pan); SLADY[-1]["sam"].append(W.LISTA[-1])  # ton kręgu światła należy do ostatniego śladu: dzięki niemu kontur gaśnie wolniej


def tup(f, db=-14, tempo=1.0, pan=0.0, **o): e(f, "gra_dw_tup", db, tempo=tempo, pan=pan, bije=False, **o)  # stopa małego


def kopia(f, i, db=-10, pan=0.0): e(f, "pop", db, tempo=0.75 + 0.06 * i, pan=pan, bije=False); e(f, "~puch:0.20:%d" % (1100 + 130 * i), db - 3, pan=pan, bije=False)


def huk(f, moc=1.0, hz=210, pan=0.0, echo=True, ogon=0.85):  # kopnięcie: wystrzał, skóra piłki, dół i echo od trybun; moc 1 = strzał kotka z odcinka 4; ogon krótszy niż tam, bo zaraz po huku ma być słychać podpis strzału
    d = 12 * (1 - moc); e(f, "~armata", 5.0 - d, dl=ogon, wy=0.55 * ogon, bije=True, pan=pan, osobno=True); e(f, "kopniecie", -2 - d, cieplo=0.4, pan=pan, osobno=True); e(f, "~pilka:%d" % hz, -d, bije=False, pan=pan, osobno=True); cios(f, 5 if ogon > 0.6 else 3, pan, db=-4 - d)
    if echo: [e(f + k, "~armata", db - d, gora=1700, tempo=0.92, pan=q, sala=0.5, dl=0.6, wy=0.45, bije=False) for k, db, q in ((6.5, -12, -0.6), (12, -16, 0.6), (19, -21, -0.4))]


def panel(f, wrog=False, karty=True):  # panel pojedynku jak w grze: karta strzelca, o pięć klatek później karta obrońcy
    e(f, "~stempel:1.2", -5, bije=True); karty and (cios(f, 3, db=-5), e(f, "syn_karta", -5, tempo=0.8, pan=-0.2, bije=False), e(f + 5, "syn_karta", -7, tempo=1.0, pan=0.2, bije=False)); wrog and e(f + 6, "syn_plim", -13, tempo=1.2)


def siatka(f, db=0.0, nasz=True):  # gol: siatka, uderzenie, klapka na tablicy; nasz dzwoni, ich brzmi buczkiem z odcinka 3
    cios(f, 5, db=-4 + db); e(f, "siatka", -2 + db, bije=False); e(f, "br_uderzenie", -8 + db, dl=0.6, wy=0.3); e(f + 6, "~klapka:1.9:4", -4 + db, bije=False); e(f + 1, "~ping", -4 + db, sala=0.35, bije=False, wy=0.8) if nasz else buczek(f + 2, -4 + db)


def lampa_gasnie(f, i, db=0.0, pan=0.0): e(f - 1.35, "~wrota", -4 + db, tempo=1.75 - 0.06 * i, dl=0.32, wy=0.2, pan=pan, sala=0.35, bije=False); e(f, "~gasnie", -7 + db, pan=pan, bije=False, sala=0.2); cios(f, 3, pan, db=-6 + db)


def lista():
    SLADY.clear(); ZNAK[0] = 0
    # ---- ciemno: olbrzym mówi z góry; mały skacze trzy razy; z wysokości smoka jest z niego cichutkie „hop”; pięć konturów, a leniwiec sekundę po wszystkich
    s = "ciemno"; [e(slowo("g01", i) - 2, "~dudnienie:%.1f:3" % (0.9 + 0.5 * i), -15, bije=False, wy=0.4) for i in (0, 1)]
    for i, f in enumerate(C.rowno(od("g02") + 1, do("g02") + 2, 3)): e(f, "~sprezyna:%d:0.16" % (330 + 30 * i), -17, bije=False); tup(f + 7, -11, 1 + 0.04 * i); snieg(f + 7, 700 + i, 1.0, 0.09, -9)
    b = U(s, 2); swist(b + 2, -11, 0.7, 800); e(b, "lod_wiatr", -17, dl=1.9, we=0.05, wy=0.9, bije=False); [(e(f, "~sprezyna:360:0.14", -16, gora=4000, sala=0.6, bije=False), tup(f + 6, -13, 1.15, sala=0.6)) for f in (b + 2, slowo("g03", 1) - 9)]; e(do("g03") + 1, "~dudnienie:0.8:2", -21, bije=False, wy=0.4)
    for i, f in enumerate(C.SWIECA): e(f, "~tik:%d" % i, -5, pan=(-0.5, 0.45, -0.15, 0.3, 0.65)[i], sala=0.45, bije=False); e(f, "~kreski:0.35:%d" % i, -21, pan=(-0.5, 0.45, -0.15, 0.3, 0.65)[i], bije=False)
    e(C.LENIWIEC - 5, "~powieka:0.60", -9, pan=-0.55, bije=False, sala=0.2); e(C.LENIWIEC + 13, "~mrug:700", -12, pan=-0.55, bije=False, sala=0.2)
    e(od("g04") - 3, "~miarka:21", -10, bije=False, pan=0.1); e(slowo("g04", 1), "gra_trybuny_hej", -17, dl=1.1, we=0.15, wy=0.4, bije=False); e(do("g04") - 1, "tlum_ryk", -13, dl=1.4, we=0.1, wy=0.7, bije=False)
    b = U(s, 4); e(b + 1, "~tkanina:0.24:51", -15, bije=False, pan=0.2); e(b + 5, "~skrzyp:51:240:0.14", -14, bije=False, pan=0.2); f = do("g06"); e(f + 1, "syn_lyk", -12, tempo=1.25, pan=0.15, bije=False); e(f + 8, "~mrug:1500", -13, bije=False, pan=0.15)

    # ---- plansza: jedenaście liter otwiera oczy, potem wszystkie naraz mrugają
    b = Z.TYTUL; cios(b, 4, db=-6); [e(f, "~mrug:%d" % (800 + 95 * i), -12, pan=-0.5 + 0.1 * i, bije=False, sala=0.2) for i, f in enumerate(C.LITERY)]
    for j, f in enumerate(C.MRUGA): [e(f + 0.12 * i, "~mrug:%d" % (900 + 170 * i), -9 - 2 * j, pan=0.5 * (-1) ** i, bije=False, sala=0.2) for i in range(4)]

    # ---- 1. ZERO HOUR: świat biegnie, leniwiec idzie; ziewnięcie zamarza w połowie; huk kopnięcia zwalnia jak płyta, na której ktoś położył palec
    a, b, g = Z.idzie, Z.STOP, Z.GOL_A
    for i, f in enumerate(C.KROKI_L): e(f, "krok", -5, tempo=0.5, cieplo=1.0, pan=-0.35 + 0.14 * i); e(f, "~bum:52:0.34", -10, pan=-0.35 + 0.14 * i); snieg(f, 710 + i, 3.4, 0.45, -8, -0.35 + 0.14 * i)
    e(a + 1, "gra_trybuny_doping", -13, tempo=2.3, dl=(b - a) / KL * 2.3, we=0.3, wy=0.02, bije=False); f, k, i = a + 3.0, 5.0, 0
    while f < od("g08") + 1: e(f, "~miarka:%d" % (30 + i % 4), -11, pan=0.45, bije=False); f += k; k = max(1.7, 0.86 * k); i += 1
    [swist(f, -17, 0.24, 2400, 0.5 * (-1) ** j) for j, f in enumerate(C.rowno(a + 6, od("g08"), 5))]; e(C.ZIEWA, "stwory_piec", -8, od=11.60, dl=0.62, slizg=(1.0, 0.7), we=0.05, wy=0.02, pan=0.2, bije=False)
    e(b, "~armata", 5.0, slizg=(1.0, 0.10), dl=0.95, wy=0.5, bije=True, osobno=True); e(b, "kopniecie", 0, slizg=(1.0, 0.25), cieplo=0.5, osobno=True); cios(b, 6, db=-6); e(b, "czas_stop", -2, bije=False); e(b, "czas_dzwon", -10, dl=1.7, wy=0.6, bije=False, sala=0.3); e(b, "tlum_ryk", -12, dl=0.5, slizg=(1.0, 0.1), wy=0.3, bije=False)
    [e(f, "czas_tik", -2, pan=0.28 * (-1) ** i, sala=0.5, bije=True) for i, f in enumerate(C.TYKA)]; e(b + 5, "~toczy:1.55:7:0", -11, bije=False, tempo=0.95, sala=0.35); [e(b + 5 + 11 * i, "~pilka:%d" % (96 + 4 * i), -13, tempo=0.6, pan=-0.3 + 0.15 * i, sala=0.4) for i in range(4)]; e(b + 6, "syn_orbita", -19, tempo=0.5, dl=0.7, bije=False)
    e(g, "czas_cofanie", -7, od=0.95, dl=0.90, koniec=True, we=0.2, wy=0.005); e(g, "czas_rozbicie", -5, dl=1.1, wy=0.6, bije=False); siatka(g, 0, False); e(g + 5, "gra_trybuny_jek", -10, dl=1.4, we=0.1, wy=0.6, bije=False); e(do("g09") - 3, "stwory_piec", -14, od=12.35, dl=0.35, we=0.05, wy=0.15, pan=0.2, bije=False); e(do("g10") + 1, "~mrug:900", -14, pan=0.2, bije=False)

    # ---- 2. SUPERNOVA LION kontra EVENT HORIZON: olbrzym przez trzy klatki szeleści jak plakat; lew wydłuża się i znika; cisza; „burp”
    k, b, p, d, x = Z.strzalB, Z.LEWB, Z.PANELB, Z.DZIURA, Z.beknal; huk(k)
    e(b + 2, "gra_naj_lew_ryk", -3, bije=False, tempo=0.92, sala=0.3); e(b + 3, "lew_ryk", -7, dl=1.1, wy=0.4, bije=False); e(b, "gra_o_zapala", -10, cieplo=0.5); e(k + 2, "~ogien:%.2f" % ((d + 12 - k) / KL), -6, bije=False, wy=0.4); e(b + 1, "~ach:0.70", -13, bije=False, sala=0.4); e(b + 7, "~papier:0.12:7", -7, bije=False, pan=0.35)
    panel(p, True); e(p + 11, "~sprezyna:540:0.12", -17, bije=False, pan=0.2); swist(p + 18, -14, 0.4, 1900)
    e(d, "~guma:0.24", -12, bije=False); e(d + 1, "syn_dziura", -6, dl=(x - 6 - d) / KL, we=0.15, wy=0.05, bije=False); e(x - 5, "syn_ssie", -2, tempo=0.62, koniec=True, wy=0.01); e(d + 4, "lew_ryk", -5, od=0.35, dl=0.78, slizg=(1.15, 0.30), wy=0.25, bije=False); e(d + 2, "gra_naj_lew_grzywa", -13, slizg=(1.0, 0.4), bije=False)
    [e(d + 6 + 5.5 * i, "~guma:0.20", -15 + i, bije=False, tempo=1 + 0.09 * i, pan=0.25 * (-1) ** i) for i in range(5)]; e(x - 15, "odplyw", -5, od=0.60, dl=0.42, slizg=(0.9, 1.5), wy=0.03, bije=False); e(x - 5.5, "syn_lyk", -3, tempo=1.25, koniec=True, wy=0.01)
    e(x, "paszcza_bek", 0, od=0.76, dl=0.42, tempo=1.18, wy=0.08, bije=False, sala=0.25); e(x + 7, "~puch:0.42:820", -12, bije=False); e(x + 9, "~skrzydlo:0.3:0.5", -22, bije=False); [e(do("g11") + 5 + 2 * i, "~mrug:1250", -12 - 2 * i, bije=False) for i in (0, 1)]

    # ---- 3. MOONFALL kontra CARDBOARD TITAN: wycie to podpis strzału; pudła składają się na słowo „taitan”; osiem rękawic; dwa palce przed linią cisza i wszystko się sypie
    k, q, b, c, x = Z.KSIEZYC, slowo("g13", 1), Z.TYTAN, Z.RAZY8, Z.OBRONA; e(slowo("g12", 1) - 3, "~dudnienie:1.3:4", -17, bije=False, wy=0.3); e(slowo("g12", 1) + 9, "skala_tarcie", -15, dl=0.5, tempo=0.7, we=0.15, wy=0.1, bije=False)
    huk(k, 1.0, 130); e(k + 1, "sonic_pekniecie", -6, dl=0.8, wy=0.4, bije=False); e(k + 3, "zwierzeta_cztery", -5, od=0.085, dl=1.05, wy=0.35, sala=0.35, bije=False); e(k + 4, "lawina_sniezna", -6, slizg=(0.7, 1.5), dl=2.6, we=0.4, wy=0.3, bije=False); e(k + 6, "syn_fiu", -15, slizg=(1.1, 0.35), dl=0.55, bije=False); e(k + 20, "gra_nb_ksiezyc", -15, dl=1.8, wy=0.5, bije=False)
    e(q - 48, "karton_sklada", -7, bije=False); e(q, "karton_pudlo", -5, pan=-0.25); e(q + 8, "karton_glowa", -7, bije=True); cios(q, 3, db=-4); swist(b - 1, -8, 0.5, 1300)
    cios(b, 6, db=-1); e(b, "karton_uderzenie", 0, osobno=True); e(b, "br_uderzenie", -4, dl=0.7, wy=0.3); e(b, "syn_upadek", -6, bije=True); e(b + 3, "~stempel:1.2", -9, bije=False); e(b + 1, "karton_napor", -7, dl=(od("g14") - b) / KL, wy=0.2, bije=False); e(b + 2, "~dudnienie:%.1f:5" % ((c - b) / KL), -15, bije=False, wy=0.3); e(b + 5, "~licznik:%.2f:-1.6:980" % ((od("g14") - b - 6) / KL), -13, bije=False)
    [e(b + 8 + 9 * i, "~skrzyp:%d:%d:0.26" % (52 + i, 190 - 25 * i), -10, bije=False, pan=0.3 * (-1) ** i) for i in range(4)]; [e(f, "karton_napor", -13, od=0.35, dl=0.35, bije=False, pan=0.4 * (-1) ** i) for i, f in enumerate((od("g14") + 3, slowo("g14", 1) - 9))]
    for i, f in enumerate(C.LAPIE8): e(f, "~klaps:%d" % (300 + i), -1 + 0.2 * i, tempo=0.72 + 0.03 * i, dl=0.10, pan=0.5 * (-1) ** i, bije=False); e(f, "~bum:%d:0.22" % (84 + 5 * i), -8, pan=0.3 * (-1) ** i); e(f, "~pilka:%d" % (150 + 14 * i), -10, pan=0.5 * (-1) ** i, bije=False)
    f = C.LAPIE8[-1]; e(c, "syn_rekawice", -9, dl=0.5, bije=False); e(f + 1, "br_napor", -8, dl=(x - f - 1) / KL, we=0.08, wy=0.01, bije=False); e(c + 2, "~licznik:%.2f:3.0:260" % ((f - c) / KL), -11, bije=False); narasta(x, (x - f) / KL, -7, 1.4)
    e(x, "~drewno:420", -6, sala=0.4); e(x, "~mrug:1100", -10, bije=False, sala=0.4); e(x + 5, "karton_rozpad", -2, dl=1.2, wy=0.4, bije=False); e(x + 8, "syn_upadek", -5, bije=True); e(x + 8, "~bum:46:0.6", -5); [e(x + 7 + 3.1 * i, "karton_pudlo", -11 - i, tempo=1.1 + 0.12 * i, pan=0.45 * (-1) ** i) for i in range(4)]; e(x + 4, "tlum_ryk", -8, dl=1.4, we=0.05, wy=0.6, bije=False); e(C.KCIUK, "pop", -7, bije=False); e(C.KCIUK, "syn_plim", -7, sala=0.2)

    # ---- 4. NINE LIVES: dziewięć huków w pół sekundy; osiem łyków, każdy z pełniejszą buzią; dziewiąta turla się pod nim
    b, c, g = Z.ZYCIA, od("g16"), Z.GOL_B; e(U("pojedynki", 4) + 2, "~ogony:9:0.55", -13, bije=False, sala=0.3); e(slowo("g15", 1) + 4, "~szing:0.30", -15, bije=False, sala=0.3); huk(b, 1.06, 190, 0.0, False)
    for i, f in enumerate(C.KOPIE9[1:]): q = 0.55 * (-1) ** i; e(f, "~armata", -3 - 0.3 * i, dl=0.22, wy=0.15, tempo=1.05 + 0.04 * i, pan=q); e(f, "~pilka:%d" % (195 + 11 * i), -5, pan=q, bije=False)
    [swist(b + 9 + 4.6 * i, -13, 0.26, 2000 + 150 * i, 0.4 * (-1) ** i) for i in range(8)]
    for i, f in enumerate(C.LYKA): e(f - 1.5, "syn_lyk", -2, dl=0.3, tempo=1.22 - 0.05 * i, pan=0.12 * (-1) ** i, bije=False); e(f + 1, "~guma:%.2f" % (0.10 + 0.012 * i), -13 + 0.6 * i, tempo=1.3 - 0.07 * i, bije=False); e(f, "~cyfra:%d" % (520 + 45 * i), -15, bije=False)
    f = C.LYKA[-1]; e(f + 3, "~skrzyp:71:300:0.3", -11, bije=False); [e(c + 4 + 12 * i, "~guma:0.22", -20, bije=False, tempo=0.8) for i in range(3)]; e(C.TURLA, "~toczy:%.2f:4:0" % ((g - C.TURLA) / KL), -4, bije=False); e(C.TURLA, "~pilka:200", -11, bije=False)
    siatka(g); e(g + 9, "tlum_ryk", -7, dl=2.2, we=0.3, wy=1.1, bije=False); e(do("g17") - 2, "gra_trybuny_gol", -9, dl=1.3, we=0.1, wy=0.7, bije=False); b = Z.uscisk
    [e(b - 5 + 1.6 * i, "~klaps:%d" % (320 + i), -9 - 0.4 * i, tempo=0.55 + 0.05 * i, dl=0.14, pan=0.4 * (-1) ** i, bije=False) for i in range(6)]; e(b, "~tkanina:0.35:52", -12, bije=False); e(b + 2, "~ogony:5:0.45", -14, bije=False); e(b + 9, "~pisk:0.26", -17, bije=False); e(b + 12, "syn_koty_hej", -14, dl=0.6, wy=0.2, bije=False)

    # ---- 5. BULLET EXPRESS kontra AVALANCHE: gwizd, koła, szyny; lawina zasypuje pociąg, syczy para, spod śniegu brzęczy mały dzwonek
    w, x = Z.W1, C.WYMIANA[1]; panel(w, karty=False); huk(x["kop"], 0.95, 170, -0.2, False, 0.42); e(w + 2, "pociag_przelot", -3, od=0.58, dl=0.75, dol=150, wy=0.2, bije=False, pan=-0.25); e(w + 5, "syn_kola", -7, dl=0.6, wy=0.1, slizg=(0.9, 1.4), bije=False); e(w + 6, "gra_naj_pociag_wypada", -7, bije=False); e(w + 9, "pociag_przelot", -8, od=1.7, dl=0.5, wy=0.05, bije=False)
    f = x["obrona"]; e(f - 13.5, "lawina_sniezna", -1, od=0.40, dl=1.35, we=0.12, wy=0.5, bije=False); e(f - 9, "rzenie_yeti", -4, od=3.3, dl=0.7, wy=0.2, pan=0.35, bije=False); cios(f, 5, db=-3); e(f, "br_uderzenie", -4, dl=0.6, wy=0.3); e(f + 1, "~czapa", -4, tempo=0.8, bije=False)
    e(f + 6, "~syk:0.55", -7, bije=False); e(x["koniec"], "gra_naj_pociag_dzwonek", -7, bije=False, gora=5000)
    # ---- 6. PRISM OVERDRIVE kontra sieć Lady Eight: sześć barw po kolei; sieć je łapie, naciąga się i zawiązuje na kokardę
    w, x = Z.W2, C.WYMIANA[2]; panel(w, karty=False); huk(x["kop"], 0.95, 260, 0.2, False, 0.42); e(w + 2, "gra_a_tecza", -7, dl=1.0, wy=0.4, bije=False); e(w + 3, "syn_szklo", -8, od=1.5, dl=0.5, wy=0.2, bije=False); [e(w + 3 + 2.0 * i, "syn_dzyn", -6, tempo=0.75 * m, pan=-0.5 + 0.2 * i, bije=False, sala=0.2) for i, m in enumerate((1, 1.125, 1.26, 1.5, 1.68, 2.0))]
    f = x["obrona"]; e(f - 7, "~zip:0.20", -7, bije=False, pan=-0.4); e(f - 4, "~zip:0.16", -8, bije=False, pan=0.4); e(f - 1, "gra_g_siec", -2, bije=False); cios(f, 4, db=-3); e(f, "~guma:0.36", -3, bije=False); e(f + 1, "nitka_lapie", -6, bije=False); e(f + 5, "nitka_nawija", -7, bije=False); e(x["koniec"] - 4, "~zip:0.12", -7, bije=False); e(x["koniec"], "nitka_zacisk", -4, bije=False); e(x["koniec"] + 1, "syn_plim", -7, tempo=1.15); e(x["koniec"] + 5, "~klaps:331", -10, tempo=0.9, dl=0.08, bije=False)
    # ---- 7. HIGH NOON kontra meduza: wiatr, ostroga, harmonijka, dzwon na dwunastą; strzał; piorun; piłka wraca mu na głowę
    w, x = Z.W3, C.WYMIANA[3]; f = x["kop"]; e(w, "lod_wiatr", -9, dl=0.75, we=0.02, wy=0.3, bije=False); e(w + 1, "syn_ostroga", -5, dl=0.25, bije=False, pan=-0.3); e(w + 6, "syn_ostroga", -6, dl=0.2, tempo=1.1, bije=False, pan=0.3); e(w + 1, "syn_harmonijka", -8, dl=0.42, wy=0.15, bije=False, sala=0.3); e(w, "gra_a_dwunasta", -10, dl=0.9, wy=0.4, bije=False, sala=0.3)
    huk(f, 1.0, 150, 0.0, True, 0.45); swist(f + 5, -5, 0.26, 3800); g = x["obrona"]; e(g, "grom_prad", -4, dl=0.42, wy=0.1, gora=8000, bije=True); e(g, "~prad:0.4", -9, gora=6500, bije=False); e(g - 19.5, "macka_plask", -6, bije=False); cios(g, 4, db=-4); swist(g + 7, -9, 0.3, 2200, 0.3)
    g = x["koniec"]; e(g, "syn_bonk", 0, bije=True); e(g, "~drewno:330", -3); cios(g, 3, db=-5); e(g + 4, "ptaszki", -10, od=0.3, dl=0.9, wy=0.4, bije=False); e(g + 5, "~pilka:240", -10); e(g + 10, "~pilka:240", -15); [e(slowo("g53", i) + 2, "gra_trybuny_hej", -15 + i, dl=0.55, tempo=1 + 0.05 * i, we=0.05, wy=0.2, bije=False) for i in range(3)]; e(slowo("g53", 2), "tlum_ryk", -14, dl=1.3, we=0.3, wy=0.4, bije=False)

    # ---- zgaslo: łapa zaciska się na pierścieniu; lampy strzelają coraz szybciej i coraz bliżej; 8. SHADOW SWARM w zupełnej czerni
    b = slowo("g18", 1); e(b - 4, "~dudnienie:1.4:3", -17, bije=False, wy=0.2); e(b + 8, "~skrzyp:81:75:0.55", -13, bije=False); c = Z.CIEMNO; e(c, "~gasnie", -2, bije=False, sala=0.4); e(c, "syn_gasna", -6, dl=0.7, wy=0.3, bije=False); e(c, "gra_mrok", -10, dl=1.0, wy=0.4, bije=False); cios(c, 4, db=-4); e(c + 2, "~ach:0.75", -9, bije=False, sala=0.4)
    for i, f in enumerate(C.LAMPY): lampa_gasnie(f, i, -3 + 0.7 * i, 0.7 * (-1) ** i * (1 - 0.1 * i)); slad(f, "lampa", "stadion", round(0.7 * (-1) ** i * (1 - 0.1 * i), 2), round(1 - 0.12 * i, 2))
    e(C.LAMPY[-1], "~prad:0.7", -13, slizg=(1.0, 0.2), bije=False, wy=0.3); b, g = Z.ROJ, Z.GOL_C; huk(b, 0.97, 120, 0.35, True, 0.6); slad(b, "huk", "smok", 0.35, 0.95)
    for i in range(6): f = b + 2 + 4.4 * i; q = 0.65 - 0.24 * i; e(f, "syn_roj", -5 + 0.6 * i, od=0.4 + 0.3 * i, dl=0.27, we=0.07, wy=0.12, pan=q, tempo=1 + 0.05 * i, bije=False); e(f, "skrzydla", -9, od=0.2 * (i % 3), dl=0.24, we=0.04, wy=0.1, pan=q, tempo=1.25, bije=False); slad(round(f), "roj", "smok", round(q, 2), round(0.85 - 0.12 * i, 2))
    e(b + 1, "gra_naj_cien_bieg", -8, bije=False); e(b + 4, "syn_szept", -13, slizg=(0.9, 1.5), dl=1.0, wy=0.1, bije=False); e(b + 9, "gra_naj_cien_chor", -12, dl=0.7, wy=0.1, bije=False); [e(b + 5 + 4 * i, "syn_pazur", -12, tempo=1 + 0.1 * i, dl=0.18, pan=0.5 - 0.3 * i, bije=False) for i in range(4)]; siatka(g, -3, False); e(g, "gra_naj_cien_wybuch", -7, dl=0.8, wy=0.4, bije=False); slad(g, "siatka", "bramka", -0.2, 0.3)
    # czerń: latarka komentatora nie działa; oczy mrugają tam, skąd za chwilę ktoś się odezwie
    [e(od("g19") - 5 + 3 * i, "~miarka:%d" % (22 + i), -14, pan=0.35, bije=False) for i in (0, 1)]; [e(slowo("g19", 1) + 14 + 4 * i, "~miarka:%d" % (24 + i), -17, pan=0.35, bije=False) for i in (0, 1)]; b = U("zgaslo", 2)
    for i, (f, x) in enumerate(((b + 1, -0.55), (b + 3, 0.6), (do("g20") + 1, 0.55), (do("g21") + 2, -0.7), (do("g21") + 4, -0.25), (do("g54") + 2, 0.7))): e(f, "~mrug:%d" % (900 + 160 * i), -19, pan=x, bije=False, sala=0.4)
    e(od("g20") - 2, "~klaps:340", -12, tempo=0.7, dl=0.1, pan=-0.5, bije=False); [e(od("g21") - 3 + 1.2 * i, "~tkanina:0.10:%d" % (60 + i), -20, pan=0.55, bije=False) for i in range(4)]
    x, g = C.MIEJSCA["maly"]; pof(Z.pofA, 20, x, g); [e(C.BIEG_OCZU + 0.35 * i, "~mrug:%d" % (1000 + 110 * (i * 5 % 9)), -17, pan=(-0.75, 0.8, -0.5, 0.55, -0.25, 0.45, -0.1, 0.7)[i], bije=False, sala=0.4) for i in range(8)]

    # ---- sonar: krąg światła, potem sześć podań; „tok” każdego ma swoją wysokość: goryl A, Lady Eight D, kotek E
    s = "sonar"; pof(Z.pofB, 18, x, g); krag(Z.pofB + 3, 293.7, 1.5, -15, 0.4 * x); e(Z.pofB + 2, "~kreski:0.8:9", -20, bije=False)
    for i, (f, k) in enumerate(C.KRAG): p, h = C.MIEJSCA[k]; e(f, "~igla:%d" % (1500 + 170 * i), -19 - 4 * h, pan=0.8 * p, bije=False, sala=0.5); slad(f, "mija", k, p, h)
    TOK = dict(goryl=(220.0, 440), pajeczyca=(293.7, 587), kotek=(329.6, 659))
    for f, w, k in C.PODANIA:
        p, h = C.MIEJSCA[k]
        if w == "pof": pof(f, 9, p, h); krag(f + 5, 587.3, 0.7, -23, 0.4 * p)
        else: a, b = TOK[k]; e(f, "~pilka:%d" % round(a), -4 - 3 * h, pan=0.8 * p, bije=False, sala=0.25 + 0.4 * h); e(f, "~drewno:%d" % b, -7 - 3 * h, pan=0.8 * p, sala=0.35 + 0.5 * h, bije=False); e(f, "krok", -15, tempo=1.1, pan=0.8 * p, gora=2500); e(f + 1, "~sonar:%.1f:1.0" % b, -20, bije=False, sala=0.7, pan=0.6 * p); slad(f, "tok", k, p, h)
        e(f + 1, "~kreski:0.5:%d" % (f % 7), -22, pan=0.5 * p, bije=False)
    f = C.KLADZIE; p, h = C.MIEJSCA["kotek"]; e(f, "~pilka:185", -14, pan=0.4 * p, bije=False); snieg(f + 1, 760, 1.4, 0.12, -17, 0.4 * p); slad(f, "stawia", "kotek", p, h); e(slowo("g24", 1) - 6, "~igla:2700", -19, bije=False, sala=0.5)

    # ---- nogi: tup, tup, tup z lewej w prawo; między krokami olbrzymy przestępują z nogi na nogę; pof; puf; klapka gdzieś daleko
    for i, f in enumerate(C.TUP): p, h = C.tup_gdzie(i); tup(f, -13 - 4 * h, 1 + 0.05 * (i % 2), 0.8 * p, sala=0.15 + 0.3 * h); snieg(f + 0.4, 770 + i, 0.8, 0.09, -10 - 4 * h, 0.8 * p); slad(f, "tup", "maly", round(p, 2), round(h, 2))
    for f, co, k, (p, h) in C.NOGI:
        if co == "lapa": e(f, "krok", -6, tempo=0.45, cieplo=1.0, pan=p, sala=0.3); e(f, "~bum:48:0.4", -9, pan=p); snieg(f, 790, 3.6, 0.3, -13, p)
        elif co == "kopyto": e(f, "~drewno:360", -7, tempo=0.8, pan=p, sala=0.3); e(f + 2, "~drewno:300", -11, tempo=0.8, pan=p, sala=0.3); e(f, "krok", -9, tempo=0.6, cieplo=0.8, pan=p); snieg(f, 791, 2.6, 0.2, -15, p)
        else: e(f - 19.5, "macka_plask", -8, bije=False, pan=p, sala=0.3); e(f + 3, "~kapie:520", -17, bije=False, pan=p, sala=0.5)
        slad(f, co, k, p, h, 20)
    p, h = C.PILKA_C; pof(Z.pofC, 24, p, h); krag(Z.pofC + 4, 293.7, 1.2, -19, 0.4 * p); p, h = C.SIATKA_C; f = C.PUF; e(f, "~puch:0.34:640", -12, bije=False, pan=p, sala=0.4); e(f, "siatka", -17, od=0.30, dl=0.4, gora=3800, wy=0.3, pan=p, sala=0.5, bije=False); snieg(f + 1, 795, 1.2, 0.16, -16, p); e(f + 1, "~sonar:698.5:1.6", -24, bije=False, sala=0.9, pan=p); slad(f, "puf", "pilka", p, h)
    e(C.DWA2, "~klapka:0.9:5", -15, bije=False, sala=0.9, gora=4200, pan=-0.3); e(C.DWA2 + 2, "~ping", -23, bije=False, sala=0.9, gora=3500, pan=-0.3); slad(C.DWA2, "klapka", "tablica", -0.3, 1.0)
    b = Z.KULISY; e(b - 5, "~tkanina:0.22:53", -18, bije=False); e(b + 1, "gra_o_swiatlo", -14, dl=1.2, we=0.2, wy=0.6, bije=False); e(b + 14, "~skrzyp:82:430:0.16", -15, bije=False, pan=0.2); e(b + 24, "~tkanina:0.30:54", -18, bije=False, pan=0.2); tup(b + 31, -17, 1.1, 0.2); e(b + 33, "~skrzyp:83:390:0.14", -17, bije=False, pan=0.2)

    # ---- lampa: pstryk megafonu; dwa mrugnięcia; za mgłą wielcy dalej grają, a ktoś woła małego
    s = "lampa"; e(od("g27") - 2, "~miarka:41", -12, bije=False, pan=0.15); [e(f, "~skrzyp:%d:%d:0.13" % (84 + i, 400 - 30 * i), -13, bije=False, pan=0.15) for i, f in enumerate((od("g27") + 12, slowo("g27", 1) + 8, slowo("g27", 1) + 26))]; f = do("g27"); e(f, "~sprzezenie:0.13", -22, bije=False, pan=0.15); e(f + 1, "~miarka:42", -11, bije=False, pan=0.15)
    b = Z.widzi; e(b - 3, "~tkanina:0.18:55", -18, bije=False, pan=0.2); e(b + 3, "~mrug:1050", -11, bije=False, pan=-0.25); e(b + 9, "~mrug:1500", -11, bije=False, pan=0.25); [e(b + 1 + 9 * i, "~puls:58:0.4", -13, bije=False) for i in range(2)]; tup(od("g30") - 2, -17, 1.05, -0.2); [tup(U(s, 2) + 1 + 3 * i, -19, 1.2, 0.3) for i in (0, 1)]
    e(U(s, 3) + 3, "~tkanina:0.20:56", -20, bije=False, pan=0.1); e(do("g33") + 3, "~mrug:1400", -17, bije=False, pan=0.1); e(U(s, 4) + 3, "~mrug:1050", -17, bije=False, pan=-0.1); r = np.random.default_rng(77); f = Z.KULISY + 9.0
    while f < Z.pokrywa - 30:  # kopnięcia, kroki i wołanie zza mgły; najciszej, gdy pada najważniejsze zdanie
        d = -5 if od("g34") - 4 < f else 3; x = r.uniform(-0.7, 0.7); q = int(r.integers(0, 4))
        if q == 0: e(f, "~armata", -17 + d, gora=560, dl=0.5, wy=0.3, pan=x, sala=0.5)
        elif q == 1: [e(f + 5 * i, "krok", -20 + d, tempo=0.5, cieplo=0.8, gora=700, pan=x + 0.1 * i, sala=0.5) for i in range(3)]
        elif q == 2: e(f, "~pilka:170", -19 + d, gora=700, pan=x, sala=0.6)
        else: e(f, "gra_trybuny_hej", -25 + d, gora=650, dl=0.7, we=0.1, wy=0.3, tempo=0.85, pan=x, bije=False)
        f += r.uniform(17, 34)
    e(do("g31") + 1, "~kwestia:20:620", -21, bije=False, pan=-0.5, sala=0.7, wy=0.3); e(do("g32") + 1, "~kwestia:54:700", -19, bije=False, pan=0.5, sala=0.7, wy=0.3)
    b = Z.iskra; e(b, "gra_o_zapala", -13, bije=False, sala=0.3); e(b + 1, "syn_iskry", -17, dl=0.5, wy=0.3, bije=False); [e(f, "gra_serce", -15 + 1.2 * i, dl=0.4, wy=0.1, bije=False) for i, f in enumerate((do("g35") + 6, b - 3, b + 6, b + 14))]

    # ---- swiatlo: pokrywa zgrzyta, waha się; słońce; pokrywa jeszcze długo kręci się po ziemi i wszyscy czekają, aż ktoś się zaśmieje
    b, w, z, g = Z.pokrywa, C.WAHA, C.ZDEJMUJE, Z.SLONCE; e(b, "~klaps:350", -10, tempo=0.9, dl=0.08, bije=False); e(b, "~klapka:1.2:8", -12, bije=False); e(b + 2, "~suwa:0.18", -14, bije=False); [e(w + 1.6 * i, "~klapka:0.8:%d" % (10 + i), -21, bije=False) for i in range(5)]; e(z, "~suwa:0.27", -7, bije=False); e(z, "~szing:0.27", -12, bije=False); e(g, "syn_swit", -6, dl=(g - z + 5) / KL, koniec=True, we=0.1, wy=0.01)
    cios(g, 6, db=0); e(g, "~armata", 1.0); e(g, "supernowa", -3, dl=1.9, wy=1.0, bije=False); e(g, "syn_slonce", -4, dl=2.0, wy=1.0, bije=False); e(g + 1, "gra_o_pierscien", -10, bije=False); swist(g + 7, -5, 0.9, 1500); e(g + 3, "lod_wiatr", -9, dl=1.4, we=0.1, wy=0.8, bije=False); e(g + 5, "~ach:0.55", -10, bije=False, sala=0.4); e(g + 19, "~klapka:2.2:6", -7, bije=False, sala=0.2); e(g + 22, "~pokrywka:1.15", -13, bije=False, pan=0.35, sala=0.2)
    b = U("swiatlo", 2); e(b + 5, "~skrzyp:87:720:0.10", -12, bije=False); [e(b + 8 + 1.6 * i, "~mrug:%d" % (850 + 140 * i), -10, pan=0.6 * (-1) ** i, bije=False) for i in range(5)]; [swist(slowo("g36", 1) - 5 + 4 * i, -17, 0.12, 2300, 0.4 * (-1) ** i) for i in (0, 1)]; e(do("g36") + 1, "~klapka:1.5:9", -10, bije=False, pan=-0.2)
    b = U("swiatlo", 3); [e(b + 1 + 8 * i, "krok", -9 - i, tempo=0.5, cieplo=1.0, gora=3000) for i in (0, 1)]; e(b + 4, "~tkanina:0.7:57", -15, bije=False); snieg(b + 9, 800, 3.0, 0.4, -14); e(slowo("g37", 1) - 7, "~puch:0.5:420", -17, bije=False)
    for i, f in enumerate(C.KLEKA): e(f, "~bum:%d:0.34" % (50, 72, 96, 66, 84)[i], (-5, -9, -12, -7, -10)[i], pan=(-0.5, 0.45, -0.15, 0.3, 0.65)[i]); e(f, "krok", -10 - i % 2, tempo=0.55, cieplo=0.8, pan=(-0.5, 0.45, -0.15, 0.3, 0.65)[i]); snieg(f, 805 + i, 3.0 - 0.3 * i, 0.22, -8, (-0.5, 0.45, -0.15, 0.3, 0.65)[i]); e(f + 1, "~tik:%d" % i, -15, pan=(-0.5, 0.45, -0.15, 0.3, 0.65)[i], sala=0.3, bije=False)
    e(slowo("g38", 2) - 6, "~suwa:0.14", -17, bije=False, pan=0.2); f = do("g38") + 1; e(f, "~bum:54:0.4", -9, pan=-0.6); snieg(f, 812, 3.2, 0.35, -14, -0.6); b = U("swiatlo", 5); e(b + 1, "~tkanina:0.16:58", -16, bije=False); e(b + 2, "~lza", -18, bije=False, sala=0.2); e(slowo("g39", 1) - 6, "~drewno:250", -6, sala=0.2); e(slowo("g39", 1) - 6, "~miarka:43", -13, bije=False); e(do("g39") - 3, "tlum_ryk", -6, dl=2.2, we=0.15, wy=0.9, bije=False); e(do("g39") - 1, "syn_koty_hej", -10, dl=0.8, wy=0.2, bije=False)

    # ---- final5: dwa rozbiegi; TWIN DRAGONS; dwa lwy, dwa huki; zderzenie; cisza; pof
    b, k = U("final5", 1), Z.SMOKI; [e(b + 3 + 3.7 * i, "krok", -14 + 0.25 * i, tempo=(1.0, 1.3)[i % 2], pan=(-0.3, 0.3)[i % 2] * (1 if b + 3 + 3.7 * i < od("g41") else 0.3), bije=True) for i in range(int((k - b - 6) / 3.7))]; e(od("g41") - 4, "syn_furkot", -9, dl=0.8, tempo=1.1, bije=False); e(od("g41") + 14, "skrzydla", -12, dl=0.7, wy=0.3, bije=False); swist(od("g41") - 1, -9, 0.4, 1800)
    huk(k, 1.12, 150); e(k + 2, "tusz_ryk_c", -4, od=0.28, dl=1.15, tempo=0.82, cieplo=0.8, dol=60, wy=0.5, pan=-0.35, bije=False); e(k + 5, "stwory_piec", -4, od=13.70, dl=1.0, dol=110, wy=0.4, pan=0.35, bije=False); e(k + 1, "gra_naj_smoki_strzal", -7, bije=False); e(k + 9, "gra_naj_smoki_wir", -7, dl=0.8, wy=0.4, bije=False)
    [e(f, "krok", -14, tempo=(0.95, 1.25)[i % 2], pan=(-0.2, 0.2)[i % 2]) for i, f in enumerate(C.rowno(od("g42") - 2, Z.LWY - 2, 14))]; k, k2 = C.KOPIA2; huk(k, 1.12, 210, -0.25, False, 0.5); huk(k2, 1.0, 280, 0.3, False, 0.6); [(e(f + 3, "gra_naj_lew_ryk", -3, tempo=t, pan=q, bije=False, sala=0.2), e(f + 4, "lew_ryk", -8, dl=0.75, wy=0.3, tempo=t, pan=q, bije=False)) for f, t, q in ((k, 0.92, -0.35), (k2, 1.16, 0.35))]; e(k + 1, "gra_o_zapala", -11, cieplo=0.5)
    b, x = Z.ZDERZENIE, C.CISZA[2][0]; cios(b, 6, db=0); e(b, "~armata", 5.0, tempo=0.85, dl=1.0, wy=0.6); e(b, "gra_naj_smoki_cios", -5, bije=True); e(b, "br_uderzenie", -4, dl=0.9, wy=0.5); e(b + 1, "br_napor", -13, dl=(x - b) / KL, we=0.1, wy=0.01, bije=False); e(b + 9, "~murawa:%.2f" % ((x - b - 9) / KL), -8, bije=False); e(b + 10, "br_pekniecia", -12, dl=1.6, wy=0.1, bije=False)
    for i, f in enumerate(C.PCHA): e(f, "~bum:%d:0.3" % (52 + 4 * i), -7 + 0.5 * i); e(f + 1, "syn_koty_hej" if i % 2 else "gra_trybuny_hej", -8 + 0.6 * i, dl=0.3, wy=0.1, tempo=1 + 0.04 * i, pan=0.4 * (-1) ** i, bije=False)
    for i, (f, n, db, t, q) in enumerate(((b + 6, "gra_naj_lew_ryk", -5, 0.95, -0.3), (b + 21, "tusz_ryk_c", -5, 0.9, 0.35), (b + 34, "gra_naj_lew_ryk", -4, 1.15, -0.3), (b + 44, "gra_naj_smoki_ryk", -5, 1.0, 0.35), (b + 54, "lapa_ryk", -4, 1.0, -0.3))): e(f, n, db, od=0.28 if n == "tusz_ryk_c" else 0.0, dl=0.42, wy=0.15, tempo=t, pan=q, bije=False, sala=0.15)
    narasta(x, 0.95, -9, 1.8); e(b + 4, "tlum_ryk", -12, dl=(x - b - 4) / KL, we=0.3, wy=0.01, bije=False)
    pof(Z.pofD, 0); f = C.PLUS2; e(f, "~dzwonek", -11, dl=0.6, wy=0.3, tempo=1.0, bije=False); e(f + 4, "~dzwonek", -9, dl=0.8, wy=0.4, tempo=1.26, bije=False); e(f, "~cyfra:900", -12, bije=False); e(f + 4, "~cyfra:1130", -11, bije=False); b = Z.PEKNIE; e(b - 6, "~lod:0.20:5", -14, bije=False); e(b, "gra_g_platki", -4, bije=False); e(b, "gra_naj_smoki_wybuch", -9, dl=0.9, wy=0.5, bije=False); e(b, "sonic_odlamki", -13, dl=1.0, wy=0.6, bije=False); cios(b, 4, db=-5)
    b, g = U("final5", 3), Z.GOL_D; e(b + 1, "~guma:0.16", -13, bije=False); [e(b + 5 + 3 * i, "~mrug:%d" % (1100 + 250 * i), -12, bije=False, pan=0.3 * (-1) ** i) for i in (0, 1)]; e(slowo("g44", 1) - 2, "pop", -13, tempo=1.2, bije=False); e(C.ODSUWA, "~smyk:0.22", -10, bije=False, pan=0.3); swist(g - 1, -4, 0.34, 2800); siatka(g, 2); e(g, "~armata", -1, dl=0.6, wy=0.4, osobno=True); [e(slowo("g45", 1) - 9 + 4 * i, "gra_naj_lew_ryk", -9, dl=0.5, wy=0.25, tempo=(0.95, 1.2)[i], pan=0.6 * (-1) ** i, bije=False) for i in (0, 1)]; e(g + 2, "tlum_ryk", -4, dl=2.7, we=0.7, wy=1.3, bije=False); e(slowo("g45", 1) - 8, "gra_trybuny_gol", -8, dl=1.5, we=0.2, wy=0.9, bije=False); e(g + 16, "syn_koty_gol", -11, dl=1.2, wy=0.3, bije=False)

    # ---- trzy: pudełko skrzypi; olbrzymy pochylają się; koszulka spada na rogi
    s = "trzy"; b = U(s, 1); e(b - 3, "~skrzyp:88:360:0.2", -8, bije=False); [e(slowo("g46", 1) - 9 + 5 * i, "~mrug:%d" % (1500 - 200 * i), -11, bije=False) for i in (0, 1)]; [tup(od("g47") + k, -13, 1.05) for k in (-3, 6, 17)]; b = U(s, 2); [e(f, "~skrzyp:%d:%d:0.5" % (89 + i, 125 + 20 * i), -14, bije=False, pan=0.5 * (-1) ** i) for i, f in enumerate((b + 5, slowo("g48", 1) - 8, slowo("g48", 2) - 10, slowo("g48", 2) + 6))]; e(b + 4, "~tkanina:0.8:59", -19, bije=False)
    f = slowo("g48", 2); [e(f - 4 + 7 * i, "~mrug:%d" % (1050 + 100 * i), -14, bije=False) for i in range(3)]; b = od("g49"); cios(b, 5, db=-3); e(b + 8, "tlum_ryk", -7, dl=1.8, we=0.3, wy=1.0, bije=False); b = Z.koszulka3
    e(b, "syn_fiu", -11, slizg=(1.6, 0.6), dl=0.24, bije=False); e(b + 6, "~tkanina:0.28:60", -5, bije=False); e(b + 6, "~czapa", -9, tempo=1.2, bije=False); [e(b + 12 + 3 * i, "pop", -7, tempo=1.1 + 0.2 * i, pan=0.2 * (-1) ** i, bije=False) for i in (0, 1)]; e(b + 18, "syn_plim", -11, tempo=1.1); e(b + 8, "syn_koty_hej", -13, dl=0.7, wy=0.2, bije=False); e(do("g50") + 1, "~ogony:3:0.4", -18, bije=False)

    # ---- cien5: błysk; łapa leniwca; lampy gasną od naszej strony; ostatnia; złote oczy: ich dźwięk kończy się już w pierwszej scenie
    b = Z.zdjecie5; e(b, "~migawka", -1, bije=True); e(b, "~szing:0.30", -11, bije=False); cios(b, 3, db=-5); e(b + 5, "~stempel:1.2", -5, bije=True); e(b + 9, "tlum_klaszcze", -12, dl=1.8, we=0.3, wy=0.9, bije=False); e(od("g51") + 2, "~powieka:1.10", -17, bije=False, pan=-0.3); e(slowo("g51", 2) + 8, "~mrug:700", -16, bije=False, pan=-0.3)
    for i, f in enumerate(C.LAMPY5[:-1]): lampa_gasnie(f, i, -5 + 0.4 * i, -0.6 + 0.24 * i)
    b = od("g52"); e(b - 5, "~tkanina:0.12:61", -19, bije=False); e(b - 3, "~puls:52:0.45", -9, bije=False); e(do("g52") + 1, "~puls:52:0.45", -9, bije=False); lampa_gasnie(C.LAMPY5[-1], 6, 0.0, 0.3); f = C.OCZY; e(f, "gra_o_oczy", -5, bije=False, sala=0.3); e(f, "wstawka_oczy", -9, bije=False); e(f, "~gong:98", -9, bije=False, gora=1500, sala=0.4); e(f - 2, "~dudnienie:1.6:3", -18, bije=False, wy=0.8)


C.rowno = lambda a, b, n: [a + (b - a) * i / n for i in range(n)]


# ------------------------------------------------------------------ poziomy teł: klatka, dB
def sila_wiatru():
    c = Z; return [(0, -7), (od("g01") - 1, -8), (U("ciemno", 2), -3), (od("g03"), -8), (do("g03"), -3), (c.swieca + 8, -8), (c.TYTUL - 1, -10), (c.TYTUL, -60), (c.idzie - 1, -60), (c.idzie, -10), (c.STOP - 0.4, -10), (c.STOP, -60), (c.GOL_A, -60), (c.GOL_A + 4, -12), (c.beknal - 6, -14), (c.beknal, -10), (c.KSIEZYC - 6, -6), (c.KSIEZYC, -14), (c.W3 - 1, -16), (c.W3, -3), (C.WYMIANA[3]["kop"], -12), (c.CIEMNO, -10),
        (C.CZERN, -12), (c.ROJ, -14), (c.GOL_C + 6, -10), (C.CISZA[1][0] - 6, -13), (c.pofA, -14), (c.pofB, -13), (c.SONAR, -14), (U("sonar", 2), -11), (c.tuptup, -12), (c.pofC, -14), (c.KULISY - 1, -12), (c.KULISY + 10, -22), (c.pokrywa, -24), (c.SLONCE, -24), (c.SLONCE + 4, -6), (U("swiatlo", 2), -5), (od("g36"), -13), (U("swiatlo", 4), -12), (c.SMOKI, -16), (c.pofD - 1, -18), (c.PEKNIE, -8), (c.GOL_D, -16), (U("trzy", 1), -13), (c.zdjecie5, -12), (c.lampy5, -8), (c.oczy5, -4), (S.N, -7)]


def sila_trybun():
    c = Z; W1, W3 = c.W1, c.W3
    return [(0, -40), (30, -17), (U("ciemno", 2) - 1, -15), (U("ciemno", 2), -26), (c.swieca, -20), (od("g04"), -14), (do("g04"), -3), (U("ciemno", 4), -11), (c.TYTUL - 1, -9), (c.TYTUL, -60), (c.idzie, -60), (c.idzie + 3, -3), (c.STOP - 0.5, -2), (c.STOP, -60), (c.GOL_A, -60), (c.GOL_A + 6, 0), (od("g09"), -6), (c.strzalB - 1, -5), (c.strzalB + 1, -9), (c.LEWB + 4, -2), (c.DZIURA, -4), (c.DZIURA + 20, -10), (C.CISZA[0][0], -60), (c.beknal + 6, -60), (c.beknal + 12, -14), (od("g11"), -9), (od("g12") - 2, -10), (c.KSIEZYC, -10), (c.KSIEZYC + 6, 0), (c.TYTAN, 1), (od("g14"), -6), (c.RAZY8, -3), (c.OBRONA - 1, 4), (c.OBRONA, -60), (c.OBRONA + 4, -12), (c.OBRONA + 10, 3), (od("g15"), -8), (c.ZYCIA, -3), (od("g16"), -7), (c.GOL_B - 1, -4), (c.GOL_B + 3, 2), (do("g17"), 5), (c.uscisk + 4, 1),
        (W1, 1), (W3 - 1, 3), (W3, -14), (C.WYMIANA[3]["kop"] - 1, -18), (C.WYMIANA[3]["kop"] + 3, 2), (c.W3 + 40, 4), (do("g53"), 5), (U("zgaslo", 1), -6), (od("g18") + 6, -12), (c.CIEMNO, -8), (C.CZERN - 3, -12), (C.CZERN, -30), (c.ROJ, -34), (c.GOL_C + 8, -26), (od("g19") + 20, -20), (U("zgaslo", 2), -34), (C.CISZA[1][0] - 4, -60), (c.SLONCE, -60), (c.SLONCE + 10, -8), (U("swiatlo", 2) - 1, -14), (U("swiatlo", 2), -24), (od("g36"), -16), (do("g36"), -11), (U("swiatlo", 3), -20), (do("g38"), -20), (slowo("g39", 1), -14), (do("g39"), 4), (U("final5", 1), 2), (c.SMOKI, 2), (od("g42") - 2, -12), (do("g43"), -9), (c.LWY, -2), (c.ZDERZENIE, 4), (C.CISZA[2][0] - 1, 8), (C.CISZA[2][0], -60), (c.PEKNIE, -60), (c.PEKNIE + 8, -12), (c.GOL_D - 1, -6), (c.GOL_D + 3, 3), (slowo("g45", 1), 5), (do("g45"), 3), (U("trzy", 1), -5), (od("g47"), -10), (U("trzy", 2), -12), (slowo("g48", 2), -20), (od("g49") - 1, -22), (od("g49") + 3, 2), (do("g49"), 5), (c.koszulka3 + 10, 0), (od("g50"), -10), (c.zdjecie5 - 1, -8), (c.zdjecie5 + 4, 0), (od("g51"), -10), (c.lampy5, -14), (C.LAMPY5[5], -30), (c.oczy5, -60), (S.N, -40)]


def sila_drona(): c = Z; return [(0, -5), (od("g01"), -9), (U("ciemno", 2), -6), (c.swieca, -9), (do("g04"), -20), (c.TYTUL, -60), (U("zgaslo", 1), -60), (c.CIEMNO, -18), (C.CZERN, -7), (c.ROJ + 10, -7), (c.GOL_C + 10, -9), (C.CISZA[1][0], -13), (c.pofA + 10, -13), (c.pofB, -13), (c.SONAR, -14), (c.tuptup, -11), (c.pofC, -13), (c.KULISY - 2, -14), (c.KULISY + 8, -60), (c.lampy5, -60), (c.lampy5 + 20, -20), (c.oczy5, -8), (C.OCZY, -5), (S.N, -5)]


def sila_lampki(): c = Z; return [(c.KULISY - 2, -60), (c.KULISY + 14, -9), (od("g33"), -10), (c.iskra, -8), (c.pokrywa, -6), (c.SLONCE - 1, -4), (c.SLONCE, -60)]


def sila_mgly(): c = Z; return [(c.KULISY - 2, -60), (c.KULISY + 12, -8), (U("lampa", 2), -9), (od("g33"), -12), (od("g34"), -17), (do("g35"), -18), (c.pokrywa, -16), (c.SLONCE - 1, -14), (c.SLONCE, -60)]


TLO_DB = -32.0  # głośność każdego tła przy 0 dB w tabelach wyżej
CICHO = dict(g07=1.5, g09=0.5, g12=1.0, g15=1.0, g17=3.0, g22=1.5, g24=1.0, g25=2.0, g26=2.5, g28=3.0, g31=1.0, g38=2.5, g44=1.5, g49=2.0, g52=3.0, g54=1.0)  # o ile dB głośniej szepty
_G = [q["id"] for q in S.GLOSY]
USTAP = dict({i: 6 for i in _G}, g05=8, g07=9, g12=8, g13=7, g14=7, g15=8, g17=8, g27=3, g36=5, g38=11, g40=6, g42=8, g44=10, g45=8, g49=7, g53=6)  # o ile dB muzyka ustępuje pod kwestią
PASMO = dict({i: 5 for i in _G}, g05=7, g07=8, g08=6, g09=7, g12=8, g13=10, g14=8, g15=8, g17=10, g19=6, g36=6, g37=6, g38=9, g39=7, g40=9, g41=8, g42=10, g43=8, g44=9, g45=13, g49=9, g53=9)  # o ile dB jeszcze w samym paśmie mowy, w muzyce, efektach i tłach
ZBIJ = (("g53", 0.5, 7), ("g45", 0.5, 7), ("g41",), ("g43",), ("g40",))  # okrzyki przez stadion
RUCH = dict(ciemno=2)  # muzyka scena po scenie, dB
CEL = -12.6  # LUFS całości, jak w odcinku 4


def bez_muzyki():  # od, do, ile zostaje
    return [(C.CISZA[0][0] - 1, Z.beknal + 4, 0.0), (Z.CIEMNO + 60, Z.pofB, 0.0), (C.CISZA[2][0] - 0.4, Z.pofD + 1, 0.0)]


def strony(gl):  # w ciemności każdy głos ma swoje miejsce
    for i, x in C.PYTA.items():
        a, b = P(od(i) - 1), min(N, P(do(i) + 9)); m = np.minimum(1, np.minimum(np.arange(b - a), np.arange(b - a)[::-1]) / (0.02 * R))[:, None]; gl[a:b] *= 1 - m * (1 - np.array([min(1, 1 - 0.7 * x), min(1, 1 + 0.7 * x)]))


def przycisz(tl, cel=-39.5):  # w ciszach scenariusza tło nie może wypaść głośniej niż cel (dB)
    for a, b, _ in C.CISZA: g = min(0, cel - 10 * math.log10((tl[P(a):P(b)] ** 2).mean() + 1e-12)); tl = tl * W.krzywa([(0, 0), (a - 4, 0), (a - 0.5, g), (b, g), (b + 6, 0), (S.N, 0)])
    return tl


def skladaj(osobno):  # to, co nie mieści się przed końcem filmu, brzmi dalej od jego początku
    w = np.zeros((N, 2))
    for x in W.LISTA:
        if x.get("osobno", False) != osobno: continue
        a, przed = PROMO.dzwiek(x); a = a * SNIEG_DB.get(x["plik"], 1); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); r = a[max(0, N - p):][:N]; a = a[:max(0, N - p)]; w[p:p + len(a)] += a
        if len(r) and x["t"] * KL > Z.lampy5: w[:len(r)] += r
    return w


def ucisz_efekty(ef): return W.uciszaj(ef, [(C.CISZA[0][0], Z.beknal - 0.3, 0.0), (C.CISZA[1][0] + 1, Z.pofA - 0.3, 0.0), (C.CISZA[2][0] - 0.4, Z.pofD - 0.3, 0.0)])


def sonar(ef, pf):  # siła: każdy dźwięk zmierzony osobno, głośność w jego chwili i po ilu klatkach spada o 18 dB; krąg, który mija graczy, ma siłę całości, bo świeci cudzym „pofem”
    n = P(1); jak = lambda y: 10 * np.log10((W.kwaga(y)[:len(y) // n * n] ** 2).sum(1).reshape(-1, n).mean(1) + 1e-10); L = jak(ef + pf); w = []
    def sam(q):  # ten jeden dźwięk od 25 klatek przed swoją chwilą
        y = np.zeros((P(150), 2)); f0 = int(round(q["klatka"])) - 25
        for x in q["sam"]: a, przed = PROMO.dzwiek(x); a = a * SNIEG_DB.get(x["plik"], 1); p = P(x["t"] * KL - f0) - przed; a = a[max(0, -p):]; p = max(0, p); a = a[:len(y) - p]; y[p:p + len(a)] += 0.58 * a
        return jak(y)
    krag = np.where(np.arange(len(L)) < Z.SONAR - 1, L, -100.0); kr = [(q, krag[int(round(q["klatka"])) - 25:][:150] if q["co"] == "mija" else sam(q)) for q in sorted(SLADY, key=lambda q: q["klatka"])]; poz = lambda y: float(y[24:30].max()); wzor = np.mean([poz(y) for q, y in kr if q["co"] == "pof"])
    for q, y in kr: f = int(round(q["klatka"])); d = poz(y); s_, w_ = S.gdzie(f); g = next((j for j in range(4, 60) if y[25 + j:].max() < d - 18), 60); w.append(dict(klatka=f, scena=s_, w_scenie=w_, co=q["co"], kto=q["kto"], x=q["x"], g=q["g"], db=round(d - wzor, 1), sila=round(float(np.clip(1 + (d - wzor) / 30, 0.05, 1.4)), 2), gasnie=g))
    a, b = Z.CIEMNO, Z.KULISY; krz = [round(float(np.clip(1 + (x - wzor) / 30, 0, 1.4)), 2) for x in L[a:b]]
    lok = lambda v: [dict(zip(("klatka", "scena", "w_scenie"), (round(f, 1), *S.gdzie(int(f))))) for f in v]
    J = dict(opis="Dźwięki, które w ciemności rysują kontury. klatka: klatka filmu (30 kl./s), w_scenie: klatka sceny; x: strona od -1 (lewa) do 1 (prawa), g: głębia od 0 (tuż przed kamerą) do 1 (daleko); sila: 1 = „pof”, 0.05 = ledwie słychać (30 dB ciszej), powyżej 1 = głośniej niż „pof”; gasnie: po ilu klatkach dźwięk słabnie o 18 dB, tyle może świecić kontur. krzywa: siła wszystkich efektów klatka po klatce od „od”. glosy: z której strony słychać kwestię. chwile: inne miejsca, w które trafiają dźwięki. Plik robi swiat/film_anime/odc5/dzwiek.py; nie poprawiać ręcznie, zmieniać chwile.py.",
        zdarzenia=w, krzywa=dict(od=a, sila=krz), glosy={i: dict(kto=next(q["kto"] for q in S.GLOSY if q["id"] == i), od=od(i), do=do(i), x=x) for i, x in C.PYTA.items()}, miejsca={k: dict(x=x, g=g) for k, (x, g) in C.MIEJSCA.items()},
        chwile=dict(kontury_kosmitow=lok(C.SWIECA), leniwiec_otwiera_oczy=lok([C.LENIWIEC]), litery_otwieraja_oczy=lok(C.LITERY), litery_mrugaja=lok(C.MRUGA), kroki_leniwca=lok(C.KROKI_L), zegar_tyka=lok(C.TYKA), rekawice=lok(C.LAPIE8), kciuk=lok([C.KCIUK]), dziewiec_kopniec=lok(C.KOPIE9), osiem_lykow=lok(C.LYKA), dziewiata_turla_sie=lok([C.TURLA]), wymiana={"W%d" % k: {n: dict(zip(("klatka", "w_scenie"), (f, S.gdzie(f)[1]))) for n, f in v.items()} for k, v in C.WYMIANA.items()}, lampy_gasna=lok(C.LAMPY), oczy_w_jedna_strone=lok([C.BIEG_OCZU]), puf=lok([C.PUF]), tablica_2_2=lok([C.DWA2]), klekaja=lok(C.KLEKA), dwa_lwy=lok(C.KOPIA2), pchaja=lok(C.PCHA), plus_dwa=lok([C.PLUS2]), kosmita_sie_odsuwa=lok([C.ODSUWA]), lampy_na_koncu=lok(C.LAMPY5), zlote_oczy=lok([C.OCZY])))
    with open(os.path.join(TU, "sonar.json"), "w", encoding="utf-8", newline="\n") as f: json.dump(J, f, ensure_ascii=False, indent=1); f.write("\n")
    return w


def efekty():  # efekty, „pof” i tła → osobne pliki, z których potem robi się miks
    W.LISTA.clear(); lista(); ef, pf = ucisz_efekty(0.58 * skladaj(False)), 0.58 * skladaj(True); tl = przycisz(sum(x() * W.krzywa(sorted(k())) for x, k in ((D3.wiatr, sila_wiatru), (trybuny, sila_trybun), (dron, sila_drona), (lampka, sila_lampki), (zza_mgly, sila_mgly))) * 10 ** (TLO_DB / 20))
    [np.save(os.path.join(D, n + "_surowe.npy"), x.astype(np.float32)) for n, x in (("efekty", ef), ("pof", pf), ("tla", tl))]; w = sonar(ef, pf); print("dźwięków %d; sonar.json: %d zdarzeń w ciemności" % (len(W.LISTA), len(w)))


def miks(gdzie=""):
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); czas = np.arange(N) / R * KL; wcz = lambda n: (lambda x: np.concatenate([x, np.zeros((max(0, N - len(x)), 2))])[:N])(np.load(os.path.join(D, n)).astype(np.float64)); gl, mu, ef, pf, tl = (wcz(n) for n in ("glosy_surowe.npy", "muzyka_surowa.npy", "efekty_surowe.npy", "pof_surowe.npy", "tla_surowe.npy"))
    strony(gl); [zbij(gl, *q) for q in ZBIJ]; t, g = W.okna(CICHO, 1, 1, 2); gl = gl * 10 ** (np.interp(czas, t, g) / 20)[:, None]; mu = W.uciszaj(mu, bez_muzyki()); pkt = [x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH.get(k, 0)), (s["do"] - 0.5, RUCH.get(k, 0)))]
    mu = 0.34 * mu * W.ustepuje(1.0, USTAP) * W.krzywa(pkt); ef = ef * W.ustepuje(0.7, USTAP); tl = tl * W.ustepuje(0.6, USTAP); kolo = lambda f, x: f(np.concatenate([x[-R:], x, x[:R]]))[R:-R]  # filtry liczone w kole: na łączeniu końca z początkiem nie ma skoku
    jasno = lambda x: garb(x, 2600, 2) - 0.5 * sosfiltfilt(butter(2, 75, "low", fs=R, output="sos"), x, axis=0); ef, pf = kolo(jasno, ef), kolo(jasno, pf); mu, ef, tl = (W.wneka(x, *W.okna(PASMO)) for x in (mu, ef, tl)); ef = ef + tl + pf
    s = gl + mu + ef; s = sosfilt(butter(2, 30, "high", fs=R, output="sos"), np.concatenate([s[-R:], s, s[:R]]), axis=0); wzm = 1.0
    for _ in range(7):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * wzm; kol = 0.60; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = W.ogranicz(x); y = y[R:-R]; L = W.lufs(y); wzm *= 10 ** ((CEL - L) / 20)
    wavfile.write(os.path.join(D, gdzie, OD.NAZWA + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("%s.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, wzmocnienie %.1f dB, ogranicznik najwyżej %.1f dB" % (OD.NAZWA, len(y) / R, W.lufs(y), W.szczyt(y), 20 * math.log10(wzm), 20 * math.log10(w.min())))
    d = lambda x, a, b: 10 * math.log10((x[P(a):P(b)] ** 2).mean() + 1e-9)
    for k, sc in S.SCENY.items(): print("  %-10s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, *(d(x, sc["od"], sc["do"]) for x in (y, mu * wzm, ef * wzm, gl * wzm))))
    print("  cisze:", "  ".join("%d–%d: %.0f dB" % (a, b, d(y, a, b)) for a, b, _ in C.CISZA), "  pętla: ostatnia próbka %.4f, pierwsza %.4f" % (y[-1, 0], y[0, 0]))


def slychac():  # klatka → co teraz słychać; dla kogoś, kto słucha bez obrazu
    c = Z; return [(c.swieca, "zapalają się kontury kosmitów, leniwiec na końcu"), (c.TYTUL, "litery tytułu otwierają oczy"), (c.idzie, "1. ZERO HOUR: świat pędzi, leniwiec idzie"), (c.STOP, "KOPNIĘCIE leniwca i czas staje"), (c.GOL_A, "gol dla kosmitów, 0:1"), (c.strzalB, "2. SUPERNOVA LION: KOPNIĘCIE kotka"), (c.DZIURA, "obrona EVENT HORIZON: kosmita połyka lwa"), (c.beknal, "cisza i „burp”"), (c.KSIEZYC, "3. MOONFALL: KOPNIĘCIE smoka, wycie i spadający księżyc"), (slowo("g13", 1) - 10, "obrona CARDBOARD TITAN: składają się pudła"), (c.TYTAN, "księżyc uderza w robota z pudeł"), (c.RAZY8, "osiem rękawic Lady Eight"), (c.OBRONA, "obronione, pudła się sypią"), (c.ZYCIA, "4. NINE LIVES: dziewięć KOPNIĘĆ naraz"), (C.LYKA[0], "kosmita połyka osiem piłek"), (C.TURLA, "dziewiąta turla się pod nim"), (c.GOL_B, "nasz gol, 1:1"),
        (c.uscisk, "drużyna się ściska"), (c.W1, "5. BULLET EXPRESS: KOPNIĘCIE, pociąg"), (C.WYMIANA[1]["obrona"] - 9, "obrona AVALANCHE: lawina zasypuje pociąg"), (c.W2, "6. PRISM OVERDRIVE: KOPNIĘCIE, sześć barw"), (C.WYMIANA[2]["obrona"] - 5, "obrona: sieć Lady Eight i kokarda"), (c.W3, "7. HIGH NOON: ostrogi i dzwon na dwunastą"), (C.WYMIANA[3]["kop"], "KOPNIĘCIE kowboja"), (C.WYMIANA[3]["obrona"], "obrona meduzy: piorun, piłka wraca mu na głowę"), (c.CIEMNO, "gasną światła"), (c.ROJ, "8. SHADOW SWARM: KOPNIĘCIE po ciemku"), (c.GOL_C, "gol, 1:2, słychać tylko siatkę"), (do("g19") - 12, "zupełna ciemność: same oczy i głosy z różnych stron"), (C.CISZA[1][0], "cisza, a potem pierwszy „pof”"), (c.pofB, "drugi „pof”, krąg światła mija graczy"), (c.SONAR, "podania po ciemku: pof, tok, pof, tok"), (c.tuptup, "mały idzie z piłką między nogami olbrzymów"), (c.pofC, "„pof”"), (C.PUF, "„puf”: najcichszy gol świata"), (C.DWA2, "daleko klapka tablicy, 2:2"),
        (c.KULISY, "za kulisami, zza mgły słychać mecz"), (c.widzi, "mały widzi małego, muzyka prawie znika"), (c.iskra, "w małym smoku zapala się iskra"), (c.pokrywa, "pokrywa zgrzyta i się odsuwa"), (c.SLONCE, "wraca światło"), (U("swiatlo", 2), "wszyscy widzą, jaki jest mały"), (C.KLEKA[0], "drużyna kosmitów klęka"), (U("final5", 1), "ostatni rozbieg"), (c.SMOKI, "9. TWIN DRAGONS: KOPNIĘCIE smoka, dwa ryki"), (od("g42"), "kotek i mały biegną"), (c.LWY, "10. SUPERNOVA LION razy dwa: dwa KOPNIĘCIA"), (c.ZDERZENIE, "zderzenie: obie melodie naraz"), (C.CISZA[2][0], "cisza i ostatni „pof”"), (C.PLUS2, "plus dwa"), (c.PEKNIE, "smoki pękają"), (c.GOL_D, "nasz gol, 3:2"), (U("trzy", 1), "smok i mały"), (c.koszulka3, "koszulka z trójką"), (c.zdjecie5, "wspólne zdjęcie"), (c.lampy5, "lampy gasną jedna po drugiej"), (c.oczy5, "złote oczy; koniec przechodzi w początek filmu")]


def posluchaj():
    q = {k.targets[0].id: k.value for k in ast.parse(open(os.path.join(TU, "glosy.py"), encoding="utf-8").read()).body if isinstance(k, ast.Assign) and isinstance(k.targets[0], ast.Name)}; SCENA, IMIE = ({k.arg: ast.literal_eval(k.value) for k in q[n].keywords} for n in ("_SCENA", "_IMIE")); n = "odcinek5_dzwiek"
    mm = lambda k: "%d:%02d" % (k // KL // 60, k // KL % 60); czysty = lambda s, m=" ": (s or "„odcinek piąty”").replace("^", "").replace(" / ", m); zd = sorted([(round(f), "", x) for f, x in slychac()] + [(x["od"], x["id"], "%s: %s" % (IMIE[x["kto"]], czysty(x["en"]))) for x in S.GLOSY]); O = ["ODCINEK 5 „I CAN'T SEE YOU”: głosy, muzyka i efekty do obecnego planu, bez obrazu (%.1f s). Część 2 zaczyna się w %s." % (S.N / KL, mm(S.POLOWA))]
    for i, (k, s) in enumerate(S.SCENY.items()): O += ["", "%s  %d. %s" % (mm(s["od"]), i + 1, SCENA[k])] + ["      %s  %s" % (mm(f), "%s  %s" % (g, x) if g else "♪ " + x) for f, g, x in zd if s["od"] <= f < s["do"]]
    open(os.path.join(D, n + "_opis.txt"), "w", encoding="utf-8-sig").write("\n".join(O) + "\n"); czas = lambda k: "%d:%02d:%05.2f" % (k // KL // 3600, k // KL // 60 % 60, k / KL % 60)
    A = ["[Script Info]", "PlayResX: 720", "PlayResY: 720", "WrapStyle: 0", "[V4+ Styles]", "Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, Bold, Outline, Shadow, Alignment, MarginL, MarginR, MarginV"] + ["Style: %s,Segoe UI,%d,%s,&H00301A10,%d,%d,0,%d,40,40,%d" % s for s in (("scena", 22, "&H00B09880", 0, 2, 8, 26), ("slychac", 38, "&H0037C8FF", 1, 3, 8, 170), ("en", 50, "&H00FFFFFF", 1, 4, 5, 0), ("kto", 28, "&H00D8B8A0", 0, 2, 2, 120), ("czas", 24, "&H00B09880", 0, 2, 2, 40))] + ["[Events]", "Format: Layer, Start, End, Style, Text"]
    A += ["Dialogue: 0,%s,%s,scena,%s" % (czas(s["od"]), czas(s["do"]), SCENA[k]) for k, s in S.SCENY.items()]; sl = [(round(f), x) for f, x in slychac()]; A += ["Dialogue: 0,%s,%s,slychac,%s" % (czas(f), czas(min(sl[i + 1][0] if i + 1 < len(sl) else S.N, f + 150)), x) for i, (f, x) in enumerate(sl)]; A += ["Dialogue: 0,%s,%s,czas,%s   ·   klatka %d" % (czas(f), czas(f + 15), mm(f), f) for f in range(0, S.N, 15)]
    for i, x in enumerate(S.GLOSY): kon = min(x["do"] + 14, S.GLOSY[i + 1]["od"] - 1 if i + 1 < len(S.GLOSY) else S.N); A += ["Dialogue: 0,%s,%s,%s,%s" % (czas(x["od"] - 1), czas(kon), s, y) for s, y in (("kto", "%s  ·  %s" % (x["id"], IMIE[x["kto"]])), ("en", czysty(x["en"], "\\N")))]
    open(os.path.join(D, n + ".ass"), "w", encoding="utf-8-sig").write("\n".join(A)); ff = lambda *a: subprocess.run(["ffmpeg", "-v", "error", "-y", *a], cwd=D, check=True, stdin=subprocess.DEVNULL); wav = OD.NAZWA + ".wav"; ff("-i", wav, "-c:a", "libmp3lame", "-b:a", "192k", "-metadata", "title=Odcinek 5: dźwięk", n + ".mp3")
    ff("-f", "lavfi", "-i", "color=c=0x101A30:s=720x720:r=%d:d=%.3f" % (KL, S.N / KL), "-i", wav, "-vf", "subtitles=%s.ass" % n, "-c:v", "libx264", "-preset", "veryfast", "-crf", "26", "-pix_fmt", "yuv420p", "-threads", "4", "-c:a", "libmp3lame", "-b:a", "192k", "-shortest", "-movflags", "+faststart", n + "_na_komputer.mp4"); ff("-i", n + "_na_komputer.mp4", "-i", wav, "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", n + "_na_telefon.mp4")
    os.remove(os.path.join(D, n + ".ass")); print("\n".join("%s: %.1f MB" % (x, os.path.getsize(os.path.join(D, x)) / 1e6) for x in (n + ".mp3", n + "_opis.txt", n + "_na_komputer.mp4", n + "_na_telefon.mp4")))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a == ["posluchaj"]: posluchaj()
    else: "miks" in a or efekty(); miks(next((x for x in a if x != "miks"), ""))
