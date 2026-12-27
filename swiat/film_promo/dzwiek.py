# -*- coding: utf-8 -*-
"""Miks filmu: muzyka, nagrania z gry i dołożone uderzenia, narastania i świsty, wszystko co do klatki.
PYTHONUTF8=1 python -B swiat/film_promo/dzwiek.py  → robocze/film_promo/dzwiek/miks2.wav (szczyt −2 dBFS) i wypisane głośności scen
Nagrania: swiat/strzaly_dzwiek/oryginaly i podglad (nazwy „gra_…”); nazwy od „~” to dźwięki liczone tutaj (synteza); muzyka: robocze/film_promo/dzwiek/muzyka.wav, równo 150 uderzeń na minutę, d-moll."""
import functools, math, os, sys, warnings
import numpy as np
from scipy.io import wavfile
from scipy.ndimage import maximum_filter1d, minimum_filter1d, uniform_filter1d
from scipy.signal import butter, fftconvolve, resample_poly, sosfilt
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import plan  # noqa: E402
Z = os.path.join(KOR, "swiat", "strzaly_dzwiek")
D = os.path.join(KOR, "robocze", "film_promo", "dzwiek")
R, KL = 48000, plan.KL
warnings.filterwarnings("ignore", category=wavfile.WavFileWarning)
G5, GN, G7 = "glos_strzelca_runda5", "glos_strzelca_nowe", "glos_strzelca_runda7"
LISTA = []


def d(sc, f, plik, db=-8, od=0.0, dl=None, pan=0.0, we=0.004, wy=0.12, tempo=1.0, slizg=None, dol=0, gora=0, cieplo=0.0, sala=0.0, wspak=False, koniec=False, glos=False, bije=None, mimo=False):
    """scena, klatka sceny (może być ułamkowa albo ujemna), nagranie, głośność szczytu w dB; od, dl: wycinek w sekundach nagrania; tempo (z tonem), slizg (tempo od, do); dol, gora: odcięcie w Hz; cieplo: ile dołożyć basu;
    sala: ile pogłosu; wspak: od tyłu; koniec: w tej klatce dźwięk się urywa; glos: okrzyk (reszta przed nim ustępuje); mimo: gra dalej w ciszy z listy CISZA; bije: czy uderzenie nagrania ma wypaść równo w klatce (domyślnie według listy BIJE)"""
    LISTA.append(dict(t=(plan.START[sc] + f) / KL, plik=plik, db=db, od=od, dl=dl, pan=pan, we=we, wy=wy, tempo=tempo, slizg=slizg, dol=dol, gora=gora, cieplo=cieplo, sala=sala, wspak=wspak, koniec=koniec, glos=glos, mimo=mimo or glos, bije=plik.startswith(BIJE) if bije is None else bije))


# te nagrania uderzają w podanej klatce (rozbieg gra przed nią); reszta (szumy, chóry, okrzyki) po prostu się wtedy zaczyna
BIJE = ("kopniecie", "siatka", "miau", "sonic_ladowanie", "czas_zatrzask", "karton_", "lapa_u", "lapa_w", "gra_awans", "gra_lomot", "gra_otwarcie", "gra_trybuny_gol", "syn_awans", "syn_bonk", "syn_koty_hej", "br_u", "br_z", "br_d", "tlum_ryk", "fala_uderzenie", "wrota_trzask", "katana", "gra_naj_smoki_cios", "gra_naj_smoki_wybuch",
        "supernova", "supernowa", "skala_klap", "skala_rozpad", "kot_", "macka_plask", "tusz_chlust", "gra_tap_moc", "gra_peka", "syn_moc", "wstawka_", "gra_o_uderza", "gra_o_prawdziwa", "nitka_zacisk", "sonic_pekniecie", "skrzydla")


# ------------------------------------------------------------------ dźwięki liczone tutaj: sam niski „bum”, trzask, narastanie, świst, dzwonki
def _szum(n, ziarno=1):
    return np.random.default_rng(ziarno).standard_normal(n)


def _pasma(n, srodek, szer=0.55, ziarno=1):  # szum, którego wysokość jedzie po krzywej srodek(x) w Hz
    x = np.linspace(0, 1, n); s = np.zeros(n); c = np.log2(srodek(x)); b = _szum(n, ziarno)
    for q in np.arange(7.0, 13.6, 0.5):  # pasma co pół oktawy, 128 Hz … 11,6 kHz
        f = 2 ** q
        s += sosfilt(butter(2, [f / 1.22, min(f * 1.22, 23000)], "band", fs=R, output="sos"), b) * np.exp(-((c - q) / szer) ** 2)
    return s


@functools.lru_cache(None)
def synteza(nazwa):
    c = nazwa[1:].split(":"); r = c[0]; a = [float(x) for x in c[1:]]
    if r == "bum":  # nuta końcowa w Hz, długość: spada z góry w dół, z twardym początkiem
        ton, dl = a[0], a[1]; t = np.arange(int(dl * R)) / R
        faza = 2 * np.pi * np.cumsum(ton + 150 * np.exp(-t * 34) + 34 * np.exp(-t * 7)) / R
        y = np.tanh(1.9 * np.sin(faza) * np.exp(-t * 4.6 / dl)) * np.minimum(1, (dl - t) / 0.08)
        y += 0.42 * np.sin(2 * np.pi * 168 * t) * np.exp(-t * 38) + 0.30 * sosfilt(butter(2, 1800, "high", fs=R, output="sos"), _szum(len(t), 3)) * np.exp(-t * 150)
        return y / np.abs(y).max()
    if r == "trzask":  # długość: szorstkie uderzenie, które słychać też z głośnika telefonu
        dl = a[0]; t = np.arange(int(dl * R)) / R; b = _szum(len(t), 5)
        y = sosfilt(butter(2, [220, 5200], "band", fs=R, output="sos"), b) * np.exp(-t * 6.5 / dl) + 0.8 * sosfilt(butter(2, [120, 700], "band", fs=R, output="sos"), b) * np.exp(-t * 4 / dl)
        y = np.tanh(1.6 * y / np.abs(y).max()) * np.minimum(1, (dl - t) / 0.03)
        return y / np.abs(y).max()
    if r == "narasta":  # długość, [o ile oktaw rośnie ton]: szum i ton w górę, urwane na końcu
        dl = a[0]; n = int(dl * R); x = np.linspace(0, 1, n); okt = a[1] if len(a) > 1 else 2.0
        y = _pasma(n, lambda x: 320 * 2 ** (4.3 * x), 0.8, 7); y /= np.abs(y).max()
        faza = 2 * np.pi * np.cumsum(146.8 * 2 ** (okt * x ** 1.3)) / R
        ton = np.sum([np.sin(faza * k) / k for k in (1, 2, 3, 4, 5)], 0) * (0.72 + 0.28 * np.sign(np.sin(2 * np.pi * np.cumsum(6 + 26 * x ** 2) / R)))
        y = (y + 0.30 * ton) * x ** 2.0
        y[-int(0.006 * R):] *= np.linspace(1, 0, int(0.006 * R))
        return y / np.abs(y).max()
    if r == "swist":  # długość, najwyższe miejsce w Hz: przelot
        dl, szczyt = a[0], a[1] if len(a) > 1 else 3600; n = int(dl * R)
        y = _pasma(n, lambda x: 420 * (szczyt / 420) ** np.sin(np.pi * np.clip(x * 1.12, 0, 1)), 0.7, 11) * np.sin(np.pi * np.linspace(0, 1, n)) ** 1.6
        return y / np.abs(y).max()
    if r == "dzwon":  # nuta MIDI, długość: jasny dzwonek
        f, dl = 440 * 2 ** ((a[0] - 69) / 12), a[1]; t = np.arange(int(dl * R)) / R
        y = sum(w * np.sin(2 * np.pi * f * k * t) * np.exp(-t * g / dl) for k, w, g in ((1, 1, 4.2), (2.0, 0.55, 5.5), (3.01, 0.30, 8), (4.24, 0.22, 12), (6.8, 0.12, 20)) if f * k < 20000)
        return y * np.minimum(1, t / 0.002) / np.abs(y).max()
    if r == "puls":  # nuta w Hz, długość: niskie, głuche uderzenie serca
        ton, dl = a[0], a[1]; t = np.arange(int(dl * R)) / R
        y = np.sin(2 * np.pi * np.cumsum(ton + 45 * np.exp(-t * 40)) / R) * np.exp(-t * 9 / dl)
        return np.tanh(2 * y) / np.tanh(2)
    raise ValueError(nazwa)


PENTA = [62, 65, 67, 69, 72, 74, 77, 79, 81, 84, 86, 89, 91, 93, 96, 98, 101, 103]  # d-moll bez półtonów: pasuje do muzyki


def cios(sc, f, sila, pan=0.0, ton=36.7):  # warstwowe uderzenie; sila 1 (małe) … 6 (najmocniejsze w filmie)
    i = max(0, min(5, round(sila) - 1))
    d(sc, f, "~bum:%.1f:%.2f" % (ton * (1.9, 1.6, 1.3, 1.12, 1, 1)[i], (0.32, 0.45, 0.65, 0.95, 1.3, 1.9)[i]), (-10, -8, -6, -4, -2, 0)[i], pan=pan * 0.4)
    d(sc, f, "~trzask:%.2f" % (0.12, 0.16, 0.22, 0.32, 0.45, 0.7)[i], (-14, -12, -9.5, -7.5, -6, -4.5)[i], pan=pan)


def tnij(sc, f=0, db=-9, pan=0.0, dl=0.34, szczyt=3600):  # świst cięcia: najgłośniej tuż przed nową klatką
    d(sc, f, "~swist:%.2f:%d" % (dl, szczyt), db, pan=pan, koniec=False, bije=False)
    LISTA[-1]["t"] -= dl * 0.55


def do(sc, f, dl, db=-7, okt=2.0):  # narastanie urwane dokładnie w tej klatce
    d(sc, f, "~narasta:%.2f:%.2f" % (dl, okt), db, koniec=True, we=0.02, wy=0.004)


def wspina(sc, f, stopien, db=-8, ile=None, krok=0.034):  # dzwonki w górę: im wyższa rzadkość, tym wyżej się zaczynają i tym jest ich więcej
    n = ile or 2 + stopien
    for i in range(n):
        d(sc, f + i * krok * KL, "~dzwon:%d:%.2f" % (PENTA[min(len(PENTA) - 1, stopien + i)], 0.35 if i < n - 1 else 1.1), db - 5 + 5 * (i + 1) / n, pan=0.35 * (-1) ** i * (i < n - 1), sala=0.25)


def jadeit(sc, f, db, **o):  # niski ryk zielonego smoka
    d(sc, f, "tusz_ryk_c", db, **{"od": 0.28, "dl": 1.2, "tempo": 0.84, "dol": 60, "cieplo": 0.8, "we": 0.02, "wy": 0.3, "pan": -0.3, "sala": 0.15, **o})


def karmazyn(sc, f, db, **o):  # chrapliwy ryk czerwonego smoka
    d(sc, f, "stwory_piec", db, **{"od": 13.70, "dl": 1.05, "tempo": 1.05, "dol": 110, "cieplo": 0.4, "we": 0.015, "wy": 0.2, "pan": 0.3, "sala": 0.1, **o})


# ------------------------------------------------------------------ HAK: ciemno pod murawą, wieloryb z głębiny, serce, kopnięcie i piłka prosto w obiektyw
cios("hak", 0, 4); d("hak", 0, "syn_dziura", -8, dl=1.5, we=0.02, wy=0.3); d("hak", 0, "gra_nb_wieloryb", -6, dl=1.2, wy=0.4, tempo=0.94, sala=0.4); d("hak", 3, "macka_plask", -13, tempo=0.8, dl=0.5)
for f, x in ((12, -3), (19, -2), (24, -1)): d("hak", f, "~puls:52:0.30", x); d("hak", f + 2.6, "~puls:46:0.26", x - 4)
d("hak", 12, "macka_plask", -13, tempo=1.1, dl=0.4); do("hak", 30, 0.62, -9); d("hak", 27.5, "miau", -8, tempo=0.95)
d("hak", 30, "kopniecie", 0, cieplo=0.8); cios("hak", 30, 4); d("hak", 30, "wstawka_nazwa", -10); d("hak", 31, "sonic_przelot", -1, dl=0.6, wy=0.05, tempo=1.1); do("hak", 48, 0.55, -6, 2.5)
# ------------------------------------------------------------------ BIEG: każdy krok ładuje szczęście, a dźwięk idzie w górę razem z LUCK X1, X2, X3, MAX
cios("bieg", 0, 5); d("bieg", 0, "tlum_ryk", -11, dl=1.5, wy=0.5); d("bieg", 0, "tlum_szum", -17, dl=1.6, we=0.05, wy=0.3); tnij("bieg", 0, -7, szczyt=5200)
for i in range(12): d("bieg", 1 + 3.65 * i, "krok", -9, tempo=1.0 + 0.06 * (i % 2) + 0.012 * i, pan=0.15 * (-1) ** i, cieplo=0.5)
for i, (f, n) in enumerate(((0, "gra_awans2"), (12, "gra_awans3"), (24, "gra_awans4"), (36, "gra_awans7"))): d("bieg", f, n, -6 + i, sala=0.1); wspina("bieg", f, 1 + 2 * i, -10 + i, 3 + i)
tnij("bieg", 24, -8, -0.4); d("bieg", 30, "wstawka_wjazd", -7, dl=0.5, tempo=1.1); d("bieg", 38, "syn_bonk", -9, tempo=1.6); cios("bieg", 36, 4); d("bieg", 37, "syn_koty_hej", -10, pan=0.2); d("bieg", 41, "gra_o_wzlot", -8, tempo=1.1); do("bieg", 48, 0.36, -8)
# ------------------------------------------------------------------ NOTATNIKI: neon i anioł w mgnieniu oka
cios("nb_neon", 0, 4); tnij("nb_neon", 0, -8, 0.3); d("nb_neon", 0, "wstawka_nazwa", -9); d("nb_neon", 0, "gra_o_paski", -8); d("nb_neon", 2, "gra_o_skan", -8, dl=0.4); d("nb_neon", 9, "gra_o_na_wylot", -10); d("nb_neon", 12, "gra_glitch", -8); d("nb_neon", 14, "gra_o_prawdziwa", -5, cieplo=0.6)
cios("nb_neon", 18, 3); d("nb_neon", 22, "gra_otwarcie", -5); wspina("nb_neon", 20, 5, -10, 4)
cios("nb_divine", 0, 3); tnij("nb_divine", 0, -8, -0.3); d("nb_divine", 0, "gra_o_swiatlo", -6, tempo=1.189, sala=0.3)
for f in (4, 8, 12): d("nb_divine", f, "skrzydla", -7, tempo=1.25 + 0.05 * f / 4, dl=0.35, cieplo=0.6)
wspina("nb_divine", 8, 7, -11, 7, 0.028); d("nb_divine", 15, "gra_g_piesci", -9); d("nb_divine", 22, "gra_otwarcie", -4); d("nb_divine", 19, "syn_chor_jasny", -11, od=0.2, dl=0.6, tempo=1.335, wy=0.35)
# ------------------------------------------------------------------ SMOCZY NOTATNIK: przelot, uścisk, ryk; strony lecą, tabliczki rosną; dwa smoki, zderzenie, CISZA, wybuch
cios("nb_smoki", 0, 3); tnij("nb_smoki", 0, -8, 0.2); d("nb_smoki", 1, "gra_o_smok", -6, cieplo=0.8); d("nb_smoki", 2, "tusz_lot", -5, od=0.15, dl=0.75, tempo=1.25, cieplo=0.5, slizg=(1.0, 1.5), pan=-0.2)
d("nb_smoki", 10, "syn_tasuje", -9, dl=0.5, tempo=0.8, cieplo=0.3); d("nb_smoki", 17, "nitka_zacisk", -5, tempo=0.8, cieplo=0.8); d("nb_smoki", 17, "gra_o_klamra", -8); jadeit("nb_smoki", 20, -3, dl=0.75, tempo=1.0, wy=0.15); cios("nb_smoki", 20, 3)
for f in (25, 27): d("nb_smoki", f, "gra_o_niuch", -9, tempo=0.9)
d("nb_smoki", 28, "gra_o_uznaje", -6); d("nb_smoki", 29, "syn_iskry", -13, dl=0.5); do("nb_smoki", 40, 0.34, -9); d("nb_smoki", 40, "gra_otwarcie", -2); cios("nb_smoki", 40, 3)
for i in range(26):  # strony furkoczą coraz szybciej
    f = 42 + 58 * (1 - (1 - i / 26) ** 1.5)
    d("nb_smoki", f, "syn_karta", -13 + 0.2 * i, tempo=0.8 + 0.03 * i, pan=0.3 * (-1) ** i, cieplo=0.4)
for i, (f, n) in enumerate(((48, "gra_awans2"), (54, "gra_awans3"), (60, "gra_awans4"), (66, "gra_awans5"), (72, "gra_awans7"), (84, "gra_awans7"), (96, "gra_awans7"))):  # każda tabliczka mocniejsza od poprzedniej
    cios("nb_smoki", f, (2, 2, 3, 3, 4, 5, 6)[i]); d("nb_smoki", f, n, -7 + 0.6 * i, tempo=(1, 1, 1, 1, 1, 1.06, 1.122)[i], dl=(0.5, 0.5, 0.5, 0.5, 0.8, 0.8, 1.2)[i], wy=0.2)
    wspina("nb_smoki", f, 1 + i, -9 + 0.5 * i, 3 + i // 2 if i < 5 else 5 + i)
do("nb_smoki", 84, 0.34, -10); do("nb_smoki", 96, 0.36, -8); d("nb_smoki", 84, "br_uderzenie", -5, cieplo=0.8, dl=0.8); d("nb_smoki", 96, "syn_gong", -4, tempo=0.89, dl=1.0, wy=0.5); d("nb_smoki", 96, "tlum_ryk", -13, dl=0.8, wy=0.4)
d("nb_smoki", 100.5, "gra_naj_smoki_luski", -6); d("nb_smoki", 102, "gra_o_oczy", -3, cieplo=0.8); d("nb_smoki", 102, "wstawka_oczy", -9); do("nb_smoki", 108, 0.18, -9)
cios("nb_smoki", 108, 4); d("nb_smoki", 108, "tusz_lot", -3, od=0.2, dl=0.9, tempo=1.0, slizg=(1.3, 0.9), pan=-0.5, cieplo=0.5); d("nb_smoki", 108, "gra_naj_smoki_strzal", -2, cieplo=0.4); d("nb_smoki", 108, "lapa_kometa", -8, tempo=0.9, dl=0.7)
jadeit("nb_smoki", 113, -3, dl=0.8, tempo=0.95); d("nb_smoki", 121, "gra_naj_smoki_ryk", -1, cieplo=0.5); do("nb_smoki", 132, 0.40, -7)  # oba smoki naraz
cios("nb_smoki", 132, 5); d("nb_smoki", 132, "katana", -7, dl=0.5); d("nb_smoki", 132, "gra_naj_smoki_cios", -1, cieplo=0.6); d("nb_smoki", 139.5, "gra_naj_smoki_wir", -6, koniec=True, tempo=2.0, wy=0.01, mimo=True)
d("nb_smoki", 140, "~dzwon:98:0.9", -17, sala=0.5)  # cisza z jedną iskierką
cios("nb_smoki", 144, 6); d("nb_smoki", 144, "supernowa", -1, dl=1.6, wy=0.8, cieplo=0.6); d("nb_smoki", 144, "gra_naj_smoki_wybuch", -2, cieplo=0.6); d("nb_smoki", 144, "tlum_ryk", -8, dl=1.8, wy=0.7); d("nb_smoki", 144, "syn_kociol", -6)
jadeit("nb_smoki", 146, -3, tempo=0.8, dl=1.3); karmazyn("nb_smoki", 150, -4, dl=0.9); d("nb_smoki", 152, "gra_godlo", -3); d("nb_smoki", 152, "syn_gong", -7, tempo=0.67, dl=1.5, wy=0.8)
cios("nb_smoki", 156, 4); d("nb_smoki", 156, "wstawka_nazwa", -7); d("nb_smoki", 156, "syn_awans8", -5, tempo=1.335, dl=2.2, wy=0.6); wspina("nb_smoki", 156, 5, -8, 8, 0.03)
cios("nb_smoki", 168, 3); d("nb_smoki", 168, "gra_awans7", -4, dl=0.9, tempo=1.122); d("nb_smoki", 169, "syn_koty_gol", -9, dl=0.9, wy=0.3); d("nb_smoki", 180, "gra_naj_smoki_straz", -8); do("nb_smoki", 192, 0.5, -7)
# ------------------------------------------------------------------ TWIN DRAGONS od razu w meczu
cios("smoki", 0, 5); tnij("smoki", 0, -7, 0.2, szczyt=5200); d("smoki", -5, G7, -0.5, od=15.888, dl=1.462, wy=0.06, glos=True); jadeit("smoki", 1, -9, dl=0.5); karmazyn("smoki", 6, -9, dl=0.4)
d("smoki", 13, "kopniecie", 0, cieplo=0.8); cios("smoki", 13, 4); d("smoki", 13, "br_uderzenie", -5, dl=0.6, cieplo=0.8)
for i, f in enumerate((16, 20, 23.5, 26.5, 29.5, 32)):  # podwójna spirala: świsty zamieniają się stronami
    d("smoki", f, "tusz_lot", -7 + 0.6 * i, od=0.25, dl=0.45, tempo=1.15 + 0.08 * i, pan=0.6 * (-1) ** i, cieplo=0.5, we=0.05); tnij("smoki", f, -13 + 0.6 * i, -0.6 * (-1) ** i, 0.24)
karmazyn("smoki", 27, -5, dl=0.35, tempo=1.2, wy=0.1); cios("smoki", 36, 5); d("smoki", 36, "syn_bong", 0, dl=2.4, wy=1.2, tempo=0.749, cieplo=0.4, bije=True); d("smoki", 36, "br_uderzenie", -2, dl=0.6, cieplo=1.0); d("smoki", 37, "lawa", -9, od=0.5, dl=0.5, tempo=1.3); do("smoki", 48, 0.30, -8)
cios("smoki", 48, 6); d("smoki", 48, "lapa_uderzenie", -1, dl=1.2, wy=0.6, cieplo=0.8); d("smoki", 48, "siatka", -9); d("smoki", 48, "skala_rozpad", -6, dl=1.0, wy=0.5); d("smoki", 48, "tlum_ryk", -6, dl=1.1, wy=0.4); d("smoki", 48, "gra_trybuny_gol", -7, dl=1.1, wy=0.4)
wspina("smoki", 48, 6, -9, 7, 0.03); d("smoki", 50, "lawa", -4, od=0.2, dl=1.0, tempo=1.25, wy=0.3, cieplo=0.8); jadeit("smoki", 52, -4, dl=0.9); karmazyn("smoki", 59, -3, dl=0.6); d("smoki", 54, "lapa_kometa", -8, dl=0.8)
# ------------------------------------------------------------------ SUPERNOVA LION: ryk, cięcie, szarża na widza
cios("lew", 0, 4); tnij("lew", 0, -8, -0.3); d("lew", 0, "lew_ryk", -1, od=0.34, dl=0.55, wy=0.12, cieplo=0.6); d("lew", 0, "lapa_ryk_c", -5, od=0.55, dl=0.5, tempo=1.05); cios("lew", 10, 3); d("lew", 10, "skala_klap", -3, dl=0.4, cieplo=0.5); do("lew", 24, 0.42, -8)
d("lew", 11, "gra_naj_lew_ryk", 0, tempo=1.05, dl=0.55, cieplo=0.5, wy=0.08); d("lew", 11, "lawa", -8, od=0.3, dl=0.5, tempo=1.4); d("lew", 23, "skala_klap", -2, dl=0.3, tempo=0.9)
# ------------------------------------------------------------------ PHANTOM PARADE: bębny, chichot, olbrzym wstaje i połyka
cios("duchy", 0, 4); tnij("duchy", 0, -8, 0.3); d("duchy", 0, "stwory_piec", -2, od=3.75, dl=1.0, tempo=1.35, dol=200, pan=-0.3, wy=0.1)
for i, f in enumerate((0, 3, 6, 7.5, 9, 10.5)): d("duchy", f, "syn_kociol", (-5, -9, -5, -9, -8, -7)[i], tempo=(0.9, 1.1, 0.95, 1.15, 1.15, 1.2)[i], dl=0.4)
cios("duchy", 12, 5); d("duchy", 12, "syn_gong", -4, tempo=0.75, dl=1.4, wy=0.6); d("duchy", 13, "stwory_piec", -2, od=7.99, dl=0.9, tempo=0.95, cieplo=0.5, dol=70, wy=0.15, pan=0.1); d("duchy", 22, "stwory_piec", -6, od=0.44, dl=0.6, tempo=1.7, dol=180, pan=0.35)
cios("duchy", 24, 5); d("duchy", 24, "paszcza_bek", -1, od=0.12, dl=0.45, tempo=0.7, cieplo=0.9); d("duchy", 24, "macka_plask", -5, tempo=0.8, dl=0.5); d("duchy", 28, "syn_harfa", -7, od=0.2, dl=0.6, tempo=1.335, wy=0.2); d("duchy", 27, "stwory_piec", -5, od=3.75, dl=0.6, tempo=1.5, dol=200, pan=0.3)
# ------------------------------------------------------------------ INFINITE DREAM: pozytywka, tunel, olbrzym ze snu otwiera oko
tnij("sen", 0, -8, -0.3); cios("sen", 0, 3)
for i, x in enumerate((74, 81, 77, 84, 81, 86)): d("sen", 1.5 * i, "~dzwon:%d:0.7" % x, -7, sala=0.6, pan=0.3 * (-1) ** i)
d("sen", 6, "kopniecie", -1, cieplo=0.8); d("sen", 7, "~swist:0.42:5200", -4, bije=False); d("sen", 7, "syn_orbita", -9, dl=0.5, tempo=1.3); cios("sen", 14, 5); d("sen", 14, "syn_chor_jasny", -4, od=0.05, dl=1.4, tempo=0.89, sala=0.4, wy=0.5); d("sen", 15, "stwory_piec", -4, od=11.60, dl=1.0, tempo=0.78, cieplo=0.7, dol=70, we=0.05, wy=0.3)
cios("sen", 24, 5, ton=32.7); d("sen", 24, "wstawka_oczy", -6); d("sen", 24, "syn_gong", -5, tempo=0.6, dl=0.7, wy=0.35); d("sen", 25, "tusz_ryk", -6, tempo=0.7, dl=0.5, cieplo=0.7, wy=0.15); d("sen", 35, "syn_ssie", -9, koniec=True, tempo=1.8)
# ------------------------------------------------------------------ FINAL CHAPTER: cisza i trzy znaki zapytania, potem wszystko w mandze, a na GOAL! wracają kolory
for i, f in enumerate((4, 9, 14)): d("nb_final", f, "syn_olowek", -9, tempo=0.9 + 0.12 * i, dl=0.3); d("nb_final", f, "~dzwon:%d:0.8" % (74, 77, 81)[i], -15, sala=0.6)
for f in (0, 11): d("nb_final", f, "~puls:48:0.34", -2); d("nb_final", f + 3, "~puls:44:0.28", -6)
d("nb_final", 13, "tusz_papier", -15, od=1.2, dl=0.5); do("nb_final", 24, 0.24, -13, 1.5); d("nb_final", 22, G7, -0.5, od=22.15, dl=1.35, wy=0.05, glos=True)
cios("kartka", 0, 4); tnij("kartka", 0, -9); d("kartka", 3, "kopniecie", 0, cieplo=0.8); cios("kartka", 3, 4); d("kartka", 3, "syn_rozdarcie", -4, dl=0.4)
for i, f in enumerate((10, 15, 21, 26)):  # piłka przebija kolejne kadry
    cios("kartka", f, 2 + i // 2, pan=0.3 * (-1) ** i); d("kartka", f, "syn_rozdarcie", -5 + 0.7 * i, od=0.05, dl=0.35, tempo=1.0 + 0.12 * i, pan=0.35 * (-1) ** i, wy=0.08); d("kartka", f, "katana", -11, dl=0.35, tempo=1.1 + 0.08 * i, pan=-0.3 * (-1) ** i); d("kartka", f, "~dzwon:%d:0.5" % (69, 72, 74, 77)[i], -10, sala=0.3)
d("kartka", 28, "syn_olowek", -8); d("kartka", 30, "tusz_wstegi", -7, od=0.3, dl=0.6, slizg=(1.1, 1.8)); do("kartka", 36, 0.24, -10)
cios("kartka", 36, 4); d("kartka", 36, "tusz_chlust", -3, dl=0.8, cieplo=0.5); cios("kartka", 41, 4); d("kartka", 41, "sonic_pekniecie", -5, dl=0.4, wy=0.2); d("kartka", 41, "katana", -7, dl=0.4); d("kartka", 47.4, "syn_ssie", -7, koniec=True, tempo=2.4, mimo=True)
cios("kartka", 48, 6); d("kartka", 48, "supernowa", -4, dl=1.0, wy=0.5); d("kartka", 48, "syn_rozdarcie", -2, tempo=0.85, cieplo=0.2); d("kartka", 48, "syn_kociol", -4); d("kartka", 48, "tlum_ryk", -6, dl=1.0, wy=0.3); d("kartka", 48, "gra_trybuny_gol", -7, dl=1.0, wy=0.3); wspina("kartka", 48, 7, -7, 9, 0.028)
d("kartka", 49, "syn_chor_jasny", -3, od=1.42, dl=1.1, sala=0.3, we=0.03, wy=0.4); d("kartka", 50, "syn_harfa", -4, od=0.25, dl=0.9, tempo=0.89, sala=0.3, wy=0.4); d("kartka", 52, "tusz_kolory", -10, dl=0.8); d("kartka", 60, "miau_b", -8, od=0.5, dl=0.6, tempo=1.0)
# ------------------------------------------------------------------ TAP TAP TAP: stuknięcia coraz gęściej i coraz wyżej, przebicie, GOAL
STUKI = (0, 6, 12, 18, 21, 24, 27, 30, 33, 36)  # te same klatki ma zloz.py
tnij("tap", 0, -8, 0.3)
for i, f in enumerate(STUKI):
    d("tap", f, "gra_tap_stuk", -3 + 0.25 * i, tempo=2 ** (PENTA[i] / 12 - 62 / 12), cieplo=0.9); d("tap", f, "~trzask:0.09", -11 + 0.5 * i); d("tap", f, "~bum:%.1f:0.26" % (62 + 5 * i), -7 + 0.3 * i)
for f in (0, 12, 24): cios("tap", f, 2 + f // 12); d("tap", f, "syn_klap", -9, tempo=1.1)
do("tap", 38, 1.15, -6, 3.0); d("tap", 0, "syn_koty_doping", -15, dl=1.3, wy=0.2); d("tap", 12, "czas_napiecie", -14, tempo=0.8)
cios("tap", 38, 5); d("tap", 38, "gra_tap_moc", 0, cieplo=0.4, sala=0.1); d("tap", 38, "syn_moc", -6, tempo=1.122); d("tap", 40, "katana", -6, dl=0.4); d("tap", 40, "sonic_pekniecie", -3, dl=0.6, wy=0.3); do("tap", 48, 0.22, -9)
cios("tap", 48, 6); d("tap", 48, "siatka", -8); d("tap", 48, "br_uderzenie", -2, dl=0.6, cieplo=0.8); d("tap", 48, "tlum_ryk", -6, dl=0.7, wy=0.3); d("tap", 48, "gra_trybuny_gol", -7, dl=0.8, wy=0.3); wspina("tap", 48, 6, -8, 7, 0.028); d("tap", 50, "miau", -7)
# ------------------------------------------------------------------ PRISM BUTTERFLY: rysa, pęka poczwarka, szare skrzydła, każde pole zapala się osobno, tęcza
cios("motyl", 0, 3); tnij("motyl", 0, -9, -0.2); d("motyl", 0, "gra_rysa", -5); d("motyl", 5, "gra_rysa", -4, tempo=1.25); d("motyl", 8, "gra_rysa", -3, tempo=1.5); d("motyl", 2, "~puls:50:0.3", -5); do("motyl", 12, 0.34, -9)
cios("motyl", 12, 5); d("motyl", 12, "gra_peka", -4); d("motyl", 12, "wstawka_szklo", -5); d("motyl", 14, "syn_chor", -12, dl=1.0, we=0.1, wy=0.4, tempo=0.89); d("motyl", 17, "skrzydla", -4, dl=0.7, cieplo=0.8)
for i in range(11): d("motyl", 24 + 1.08 * i, "~dzwon:%d:0.6" % PENTA[3 + i], -9 + 0.35 * i, pan=0.4 * (-1) ** i, sala=0.35)
do("motyl", 36, 0.5, -10)
cios("motyl", 36, 6); d("motyl", 36, "gra_a_tecza", -3); d("motyl", 36, "gra_secret", -5, tempo=1.335, dl=1.6, wy=0.5); d("motyl", 37, "syn_chor_jasny", -5, od=0.1, dl=1.3, tempo=1.335, sala=0.3, wy=0.5); wspina("motyl", 36, 7, -8, 10, 0.026); d("motyl", 36, "syn_koty_gol", -12, dl=1.0, wy=0.4)
cios("motyl", 48, 4); d("motyl", 48, "syn_awans7", -5, dl=1.0, tempo=1.122, wy=0.4); d("motyl", 49, "br_monety", -12, od=0.55, dl=0.7, wy=0.3); d("motyl", 50, "syn_furkot", -10, od=0.1, dl=0.7, tempo=1.4); d("motyl", 58, "syn_harfa", -8, od=0.2, dl=0.6, tempo=1.335, sala=0.2); d("motyl", 60, "syn_dzyn", -9, sala=0.3); do("motyl", 72, 0.4, -9)
# ------------------------------------------------------------------ WIELKOŚCI: każde lądowanie cięższe od poprzedniego; wdech, cisza i INFINITE
for i, f in enumerate((0, 12, 24, 30, 36)):
    cios("rosnie", f, (2, 3, 4, 4, 5)[i], ton=(62, 55, 46, 41, 36.7)[i] / 1.0 / (1.6, 1.3, 1.12, 1.12, 1)[i]); d("rosnie", f, ("gra_lomot1", "gra_lomot1", "gra_lomot2", "gra_lomot2", "gra_lomot3")[i], -6 + i, dl=(0.4, 0.45, 0.6, 0.6, 0.8)[i], tempo=(1.15, 1.0, 1.05, 0.95, 0.95)[i], wy=0.2)
    d("rosnie", f, "gra_awans%d" % (2, 3, 4, 5, 7)[i], -7 + 0.5 * i, dl=0.7, wy=0.25); wspina("rosnie", f, 1 + i, -10 + 0.5 * i, 3 + i); d("rosnie", f + 1, "zwierzeta_cztery", -7 + 0.5 * i, od=10.0, dl=0.35, tempo=(1.8, 1.55, 1.3, 1.12, 0.95)[i], wy=0.08)
    if i: d("rosnie", f, "gra_rosnie", -8, koniec=True, tempo=1.3 - 0.1 * i)
d("rosnie", 47.6, "gra_wdech", -4, koniec=True, tempo=0.8, mimo=True); d("rosnie", 41, "~puls:46:0.34", -3); d("rosnie", 44.5, "~puls:44:0.34", -1)
cios("rosnie", 48, 6, ton=32.7); d("rosnie", 48, "gra_lomot3", 0, dl=1.6, wy=0.8, cieplo=0.8); d("rosnie", 48, "supernowa", -3, dl=1.2, wy=0.6); d("rosnie", 48, "tlum_ryk", -6, dl=1.1, wy=0.4); d("rosnie", 48, "gra_wynik8", -6, tempo=1.335, dl=1.2, wy=0.4); wspina("rosnie", 48, 8, -7, 10, 0.026); d("rosnie", 48, "skala_rozpad", -6, dl=1.0, wy=0.5)
d("rosnie", 54, "zwierzeta_cztery", -1, od=10.0, dl=0.4, tempo=0.62, cieplo=0.8, wy=0.1, sala=0.2); do("rosnie", 72, 0.4, -9)  # olbrzymia kaczka
# ------------------------------------------------------------------ 11 ŚWIATÓW: licznik idzie po nutach w górę, każda kraina ma swój znak
KR = ["kraina_" + k for k, *_ in plan.KRAINY]
d(KR[0], 0, "tlum_szum", -13, dl=2.8, we=0.05, wy=0.2); d(KR[0], 2, "syn_koty_doping", -13, dl=2.6, we=0.1, wy=0.3)
for i, k in enumerate(KR):
    tnij(k, 0, -8 + 0.2 * i, 0.4 * (-1) ** i, 0.26, 3000 + 250 * i); cios(k, 0, 3 if i < 3 or i == 10 else 2); d(k, 0, "~dzwon:%d:0.8" % (62 + (0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24)[i] + 12), -5, sala=0.2); d(k, 0, "~dzwon:%d:0.6" % (62 + (0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24)[i]), -7)
for i in range(23): d(KR[0], 1 + 3.65 * i, "krok", -11, tempo=1.0 + 0.06 * (i % 2), pan=0.12 * (-1) ** i, cieplo=0.5)
for k, n, db, o in (("trawa", "ptaszki", -9, dict(od=0.15, dl=0.4)), ("candy", "pop", -6, dict(tempo=0.9)), ("pustynia", "syn_ostroga", -7, {}), ("ocean", "gra_plusk", -6, dict(dl=0.4)), ("olimp", "syn_harfa", -8, dict(od=0.25, dl=0.4, tempo=1.335)), ("smocza", "syn_koto", -5, dict(dl=0.5)),
                    ("wulkan", "lawa", -6, dict(od=0.6, dl=0.35, tempo=1.2)), ("widmo", "stwory_piec", -6, dict(od=3.75, dl=0.4, tempo=1.6, dol=200)), ("kosmos", "syn_sonar", -8, dict(dl=0.5)), ("miasto", "syn_neon", -9, dict(dl=0.35, tempo=0.944)), ("lodowiec", "gra_naj_lod_korona", -7, dict(dl=0.4))):
    d("kraina_" + k, 1, n, db, **{"wy": 0.15, **o})
do(KR[-1], 6, 0.4, -10)
# ------------------------------------------------------------------ ZAGRODA: monety sypią się równo z muzyką, flaming gra swoje disco
cios("zagroda", 0, 4); tnij("zagroda", 0, -9, 0.2); d("zagroda", 0, "br_monety", 0, od=0.55, dl=1.4, wy=0.4); d("zagroda", 14, "br_monety", -3, od=0.6, dl=1.2, tempo=1.3, wy=0.4, pan=0.4); d("zagroda", 0, "gra_a_disco", -4, dl=1.5, wy=0.2)
for i in range(4): d("zagroda", 12 * i, "~dzwon:%d:0.5" % (81, 84, 86, 89)[i], -4, sala=0.2); d("zagroda", 12 * i + 6, "~dzwon:%d:0.4" % (86, 89, 91, 93)[i], -7, sala=0.2, pan=0.3)
d("zagroda", 4, "miau", -7); d("zagroda", 22, "mruk", -9); d("zagroda", 30, "syn_koty_hej", -11); do("zagroda", 48, 0.5, -9)
# ------------------------------------------------------------------ FINAŁ: spadają zwierzaki, potem trzy wiersze tytułu, podpis i ostatnie uderzenie
d("final", 0, "syn_upadek", -11, od=0.5, dl=0.40, we=0.05, wy=0.05); d("final", 0, "~swist:0.42:2600", -9, bije=False)
for i in range(9): d("final", 8.5 + 0.9 * i, "pop", -10 - (i % 3), tempo=1.4 - 0.07 * i, pan=0.4 * (-1) ** i); d("final", 9 + 0.9 * i, "~puls:%d:0.2" % (92 - 5 * i), -10)
cios("final", 12, 5); d("final", 12, "gra_lomot2", -3, dl=0.8, wy=0.3); d("final", 12, "syn_koty_hej", -8); d("final", 12, "tlum_ryk", -10, dl=0.8, wy=0.4)
for i, f in enumerate(plan.TYTUL_WPADA):  # wiersz po wierszu, każdy mocniejszy; litery stukają jedna po drugiej
    cios("final", f, 4 + (i > 0) + (i > 1)); d("final", f, "br_uderzenie", -4 + i, dl=0.45, tempo=1.1 - 0.06 * i, wy=0.2, cieplo=0.8); d("final", f, "gra_awans%d" % (3, 4, 7)[i], -5 + 0.7 * i, wy=0.3); wspina("final", f, 2 + 2 * i, -8 + 0.6 * i, 4 + 2 * i)
    for j in range(1, (5, 10, 10)[i]): d("final", f + 0.35 * j, "gra_tap_stuk", -13, tempo=1.2 + 0.05 * j, pan=-0.4 + 0.09 * j)
do("final", 24, 0.24, -12); d("final", plan.PODPIS_WPADA, "wstawka_nazwa", -7); cios("final", plan.PODPIS_WPADA, 3); cios("final", plan.PODPIS_WPADA + 3, 3); d("final", plan.PODPIS_WPADA, "syn_koty_zacheta", -11, dl=0.5); do("final", plan.SKOK, 0.36, -8)
S = plan.SKOK
cios("final", S, 6); d("final", S, "gra_trybuny_gol", -4, dl=1.55, wy=1.0); d("final", S, "syn_koty_gol", -8, dl=1.5, wy=0.9); d("final", S, "gra_lomot3", -3, dl=1.2, wy=0.6); wspina("final", S, 7, -6, 11, 0.03); d("final", S, "syn_harfa", -8, od=0.25, dl=1.0, tempo=1.335, sala=0.4, wy=0.5); d("final", S + 1, "miau", -4)
d("final", S + 14, "syn_iskry", -11, dl=0.9, wy=0.5, tempo=1.1); d("final", S + 30, "miau_b", -8, od=0.5, dl=0.6, tempo=1.15, sala=0.2)

# ------------------------------------------------------------------ MUZYKA: odcinki (scena, klatka) → od którego uderzenia nagrania; sklejki schowane w ciszy albo pod uderzeniem
ODCINKI = [("hak", 0, 4), ("nb_smoki", 144, 32), ("nb_final", 0, 34), ("kartka", 48, 36)]
# głośność w dB i „ile słychać góry” w Hz: klucze (scena, klatka, dB, odcięcie); między kluczami przejście, przed kluczem z „skok” natychmiast
GLOSNOSC = [("hak", 0, -4, 420), ("hak", 28, -3, 900), ("hak", 47, -3, 2600), ("bieg", 0, 0, 22000, "skok"), ("nb_smoki", 0, -1.5, 22000), ("nb_smoki", 40, -1, 22000), ("nb_smoki", 100, -1, 22000), ("nb_smoki", 104, -8, 700), ("nb_smoki", 128, -7, 1100), ("nb_smoki", 132.5, -60, 400, "skok"),
            ("nb_smoki", 144, 1.0, 22000, "skok"), ("sen", 34, 0, 22000), ("nb_final", 0, -60, 300, "skok"), ("kartka", 0, -9, 500, "skok"), ("kartka", 38, -7, 1300), ("kartka", 42, -60, 1300, "skok"), ("kartka", 48, 1.0, 22000, "skok"),
            ("tap", 0, -5, 1500, "skok"), ("tap", 37, -3, 5000), ("tap", 38, 0.5, 22000, "skok"), ("motyl", 0, -6, 900, "skok"), ("motyl", 34, -5, 2200), ("motyl", 36, 0.5, 22000, "skok"), ("rosnie", 39, 0, 22000), ("rosnie", 40, -60, 500, "skok"), ("rosnie", 48, 1.0, 22000, "skok"),
            ("zagroda", 0, 0, 22000), ("final", 0, 0, 22000), ("final", 119, 1, 22000)]


# w tych chwilach (scena, klatka, sekundy wygaszania) urywa się wszystko, co zaczęło grać wcześniej: po ciszy uderzenie jest dwa razy większe
CISZA = [("nb_smoki", 136, 0.12), ("nb_final", 0, 0.05), ("kartka", 45.5, 0.03), ("rosnie", 40.5, 0.10)]


# ------------------------------------------------------------------ składanie
@functools.lru_cache(None)
def wez(n):
    if n.startswith("~"):
        return np.repeat(synteza(n)[:, None], 2, 1)
    r, a = wavfile.read(os.path.join(Z, "podglad" if n.startswith("gra_") else "oryginaly", n + ".wav"))
    a = a.astype(np.float64) / (np.iinfo(a.dtype).max if a.dtype.kind == "i" else 1)
    a = a[:, None] if a.ndim == 1 else a
    a = np.repeat(a, 2, 1) if a.shape[1] == 1 else a[:, :2]
    if r != R:
        g = np.gcd(r, R); a = resample_poly(a, R // g, r // g)
    return a


@functools.lru_cache(None)
def pogłos():
    n = int(1.1 * R); t = np.arange(n) / R; r = np.random.default_rng(21)
    p = r.standard_normal((n, 2)) * np.exp(-t * 5.2)[:, None] * np.minimum(1, t / 0.012)[:, None]
    p = sosfilt(butter(1, [250, 6500], "band", fs=R, output="sos"), p, axis=0)
    return p / np.sqrt((p ** 2).sum(0))


def dzwiek(x):  # → próbki, ile z nich gra przed podaną chwilą
    a = wez(x["plik"])[int(x["od"] * R):]
    przed = 0
    if x["bije"]:
        e = np.abs(a[:int((x["dl"] or 9) * R)]).max(1)
        k = int(np.argmax(e > 0.4 * e.max())); przed = min(k, int(0.1 * R)); a = a[k - przed:]
    if x["dl"]:
        a = a[:int(x["dl"] * R) + przed]
    if x["wspak"]:
        a = a[::-1]
    t0, t1 = x["slizg"] or (x["tempo"], x["tempo"])
    if (t0, t1) != (1, 1):
        n = int(len(a) * 2 / (t0 + t1)); i = np.cumsum(np.linspace(t0, t1, n)) - t0; i = i[i < len(a) - 1]
        a = np.stack([np.interp(i, np.arange(len(a)), a[:, k]) for k in (0, 1)], 1); przed = int(przed / t0)
    a = a.copy()
    if x["dol"]:
        a = sosfilt(butter(2, x["dol"], "high", fs=R, output="sos"), a, axis=0)
    if x["gora"]:
        a = sosfilt(butter(4, x["gora"], "low", fs=R, output="sos"), a, axis=0)
    if x["cieplo"]:
        a += x["cieplo"] * sosfilt(butter(1, 190, "low", fs=R, output="sos"), a, axis=0)
    n1, n2 = min(len(a), max(1, int(x["we"] * R))), min(len(a), max(1, int(x["wy"] * R)))
    a[:n1] *= np.linspace(0, 1, n1)[:, None]; a[-n2:] *= np.linspace(1, 0, n2)[:, None] ** 1.5
    a *= 10 ** (x["db"] / 20) / max(1e-6, np.abs(a).max())
    if x["sala"]:
        p = pogłos(); mokre = np.stack([fftconvolve(a[:, k], p[:, k]) for k in (0, 1)], 1); mokre *= x["sala"] * 0.9 * np.sqrt((a ** 2).sum() / max(1e-12, (mokre ** 2).sum())); mokre[:len(a)] += a; a = mokre
    a *= [min(1, 1 - x["pan"]), min(1, 1 + x["pan"])]
    return a, len(a) if x["koniec"] else przed


def klatka(sc, f):
    return int((plan.START[sc] + f) / KL * R)


def muzyka(N):
    r, a = wavfile.read(os.path.join(D, "muzyka.wav")); a = a.astype(np.float64) / 32768
    a = a[int(0.013 * r):]; B = 0.4 * R
    m = np.zeros((N, 2))
    for i, (sc, f, ud) in enumerate(ODCINKI):
        p, q = klatka(sc, f), klatka(*ODCINKI[i + 1][:2]) if i + 1 < len(ODCINKI) else N
        x = a[int(ud * B):int(ud * B) + q - p]; m[p:p + len(x)] = x
    # odcięcie góry: kilka gotowych wersji i przejście między nimi
    pr = [300, 420, 600, 900, 1300, 1900, 2800, 4200, 7000, 22000]
    wer = [m if c >= 20000 else sosfilt(butter(3, c, "low", fs=R, output="sos"), m, axis=0) for c in pr]
    db, gr, KK = np.zeros(N), np.zeros(N), [(klatka(k[0], k[1]), k[2], np.log(k[3]), len(k) > 4) for k in GLOSNOSC]
    for (t0, d0, g0, _), (t1, d1, g1, skok) in zip(KK, KK[1:] + [(N, KK[-1][1], KK[-1][2], False)]):
        x = np.zeros(t1 - t0) if skok else np.linspace(0, 1, t1 - t0)
        db[t0:t1] = d0 + (d1 - d0) * x; gr[t0:t1] = g0 + (g1 - g0) * x
    w = 10 ** (db / 20); w[db < -50] = 0
    w, gr = uniform_filter1d(w, int(0.008 * R)), uniform_filter1d(gr, int(0.02 * R))
    y, lp = np.zeros_like(m), np.log(pr)
    for i, v in enumerate(wer):
        if i == 0: c = np.clip((lp[1] - gr) / (lp[1] - lp[0]), 0, 1)
        elif i == len(pr) - 1: c = np.clip((gr - lp[i - 1]) / (lp[i] - lp[i - 1]), 0, 1)
        else: c = np.clip(np.minimum((gr - lp[i - 1]) / (lp[i] - lp[i - 1]), (lp[i + 1] - gr) / (lp[i + 1] - lp[i])), 0, 1)
        y += v * c[:, None]
    n = int(0.45 * R); y[-n:] *= np.linspace(1, 0, n)[:, None]
    return y * w[:, None]


def main():
    N = round(plan.RAZEM / KL * R)
    ef, gl = np.zeros((N, 2)), np.zeros((N, 2))
    for x in LISTA:
        a, przed = dzwiek(x)
        p = round(x["t"] * R) - przed
        if p < 0:
            a = a[-p:]; p = 0
        a = a[:max(0, N - p)]
        for sc, f, wyg in () if x["mimo"] else CISZA:
            q = klatka(sc, f) - p
            if 0 < q < len(a):
                n = min(len(a) - q, int(wyg * R)); a[q:q + n] *= np.linspace(1, 0, n)[:, None] ** 2; a[q + n:] = 0
        (gl if x["glos"] else ef)[p:p + len(a)] += a
    m = muzyka(N)
    ob = lambda s, ms: uniform_filter1d(maximum_filter1d(np.abs(s).max(1), int(ms * R / 1000)), int(ms * R / 1000))
    GM, GE, GG = 0.95, 0.50, 0.80  # muzyka, efekty, okrzyki
    glo = np.clip(ob(gl, 70) / 0.12, 0, 1)
    moc = np.clip((ob(ef, 45) - 0.45) / 1.1, 0, 1)
    m *= (1 - 0.52 * glo)[:, None] * (1 - 0.60 * moc)[:, None]  # pod okrzykiem i pod mocnym uderzeniem muzyka schodzi
    ef *= (1 - 0.34 * glo)[:, None]
    s = GM * m + GE * ef + GG * gl
    s = sosfilt(butter(2, 32, "high", fs=R, output="sos"), s, axis=0)
    # miękkie dociśnięcie szczytów, potem ogranicznik liczony 4 ms naprzód: szczyt −2 dBFS
    kol = 0.62; a = np.abs(s); s = np.where(a > kol, np.sign(s) * (kol + (1.25 - kol) * np.tanh((a - kol) / (1.25 - kol))), s)
    prog = 10 ** (-2.0 / 20); w = np.minimum(1, prog / np.maximum(np.abs(s).max(1), 1e-9)); k = int(0.004 * R)
    w = uniform_filter1d(minimum_filter1d(w, 2 * k + 1), k)
    s = np.clip(s * w[:, None], -prog, prog)
    n = int(0.10 * R); s[-n:] *= np.linspace(1, 0, n)[:, None]
    wavfile.write(os.path.join(D, "miks2.wav"), R, (s * 32767).astype(np.int16))
    dB = lambda x: 20 * np.log10(np.sqrt((x ** 2).mean()) + 1e-6)
    print("miks2: %.2f s, dźwięków %d, szczyt %.2f dBFS, średnio %.1f dB, ogranicznik najwyżej %.1f dB" % (N / R, len(LISTA), 20 * np.log10(np.abs(s).max()), dB(s), 20 * np.log10(w.min())))
    if "--takty" in sys.argv:  # głośność co pół uderzenia: do oglądania, gdzie jest cisza, a gdzie szczyty
        for i in range(0, plan.RAZEM, 6):
            a, b = int(i / KL * R), int((i + 6) / KL * R); k = next(q for q in reversed(plan.KOLEJ) if plan.START[q] <= i)
            print("%-15s %3d  %6.1f |%-34s| muz %6.1f ef %6.1f gł %6.1f" % (k, i - plan.START[k], dB(s[a:b]), "#" * max(0, int(dB(s[a:b]) + 40)), dB(GM * m[a:b]), dB(GE * ef[a:b]), dB(GG * gl[a:b])))
    for k in plan.KOLEJ:
        a, b = klatka(k, 0), klatka(k, plan.SCENY[k]["n"])
        print("  %-16s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, dB(s[a:b]), dB(GM * m[a:b]), dB(GE * ef[a:b]), dB(GG * gl[a:b])))


if __name__ == "__main__":
    main()
