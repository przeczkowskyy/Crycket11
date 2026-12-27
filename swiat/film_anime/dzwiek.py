# -*- coding: utf-8 -*-
"""Ścieżka filmu anime: efekty co do klatki i miks z muzyką (muzyka.py) i głosami (glosy.py).
PYTHONUTF8=1 python -B swiat/film_anime/dzwiek.py  → robocze/film_anime/dzwiek/film_anime.wav (48 kHz, stereo, 40,000 s) oraz muzyka.wav, glosy.wav, efekty.wav (te same poziomy co w miksie) i pomiary
PYTHONUTF8=1 python -B swiat/film_anime/dzwiek.py proba  → to samo do podfolderu dzwiek/proba/, żeby porównać z gotowym plikiem
Najpierw glosy.py i muzyka.py. Nagrania z gry i część syntezy pochodzą z swiat/film_promo/dzwiek.py i swiat/strzaly_dzwiek."""
import functools, importlib.util, json, math, os, sys
import numpy as np
from scipy.io import wavfile
from scipy.ndimage import minimum_filter1d, uniform_filter1d
from scipy.signal import butter, fftconvolve, lfilter, resample_poly, sosfilt, sosfiltfilt
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("promo_dzwiek", os.path.join(KOR, "swiat", "film_promo", "dzwiek.py")); PROMO = importlib.util.module_from_spec(_p); _p.loader.exec_module(PROMO)
R, KL = 48000, S.KL
N = S.N * R // KL
D = os.path.join(OD.DOM, "dzwiek")
P = lambda f: int(round(f / KL * R))
LISTA = []


# ------------------------------------------------------------------ dźwięki, których nie było w poprzednim filmie (nazwy od „~”, tak jak tam)
@functools.lru_cache(None)
def nowe(nazwa):  # → próbki mono albo None, gdy to nie nasz dźwięk
    c = nazwa[1:].split(":"); a = [float(x) for x in c[1:]]; r = np.random.default_rng(int(a[0]) if a else 0); pas = lambda x, f0, f1, n=2: sosfilt(butter(n, [f0, f1], "band", fs=R, output="sos"), x)
    if c[0] == "snieg":  # ziarno, jak duża łapa (1 = pingwin, 3 = kotek), długość: „skrz-yp”, czyli setki drobnych pęknięć w dwóch falach
        w, dl = a[1], a[2]; n = int(dl * R); t = np.arange(n) / R; g = np.exp(-((t - 0.22 * dl) / (0.13 * dl)) ** 2) + 0.75 * np.exp(-((t - 0.62 * dl) / (0.16 * dl)) ** 2); z = (r.random(n) < 0.05 * g) * r.standard_normal(n) * r.random(n) ** 2
        y = pas(z, 1500 / w ** 0.5, 7500 / w ** 0.4) + 0.5 * pas(z, 500 / w ** 0.6, 1500 / w ** 0.5) + 0.10 * w * pas(r.standard_normal(n) * g, 90, 320)
    elif c[0] == "klaps":  # ziarno: klaśnięcie dwóch małych łap: trzy odbicia i mięsisty środek
        n = int(0.22 * R); t = np.arange(n) / R; s = r.standard_normal(n); y = sum(g * (t >= o) * np.exp(-np.maximum(0, t - o) * k) for o, g, k in ((0, 0.8, 420), (0.006, 0.7, 380), (0.013, 1.0, 62))) * pas(s, 750, 3400) + 0.35 * np.sin(2 * np.pi * np.cumsum(260 + 190 * np.exp(-t * 90)) / R) * np.exp(-t * 34)
    elif c[0] == "pilka":  # wysokość w Hz: noga trafia w piłkę: klaśnięcie skóry i twardy, krótki brzuch, który przenosi też głośnik telefonu
        n = int(0.16 * R); t = np.arange(n) / R; y = np.tanh(2.4 * np.sin(2 * np.pi * np.cumsum(a[0] * (1 + 1.9 * np.exp(-t * 75))) / R) * np.exp(-t * 36)) + 0.55 * pas(r.standard_normal(n), 1600, 6000) * np.exp(-t * 480)
    elif c[0] == "drewno":  # wysokość w Hz: kołatki z teatru kabuki, dwa twarde drewna
        n = int(0.35 * R); t = np.arange(n) / R; y = sum(g * np.sin(2 * np.pi * a[0] * k * t) * np.exp(-t * z) for k, g, z in ((1, 1, 48), (1.52, 0.7, 60), (2.41, 0.6, 85), (3.9, 0.35, 130))) + 0.6 * pas(r.standard_normal(n), 1500, 8000) * np.exp(-t * 420)
    elif c[0] == "zamach":  # długość: zamach nogi, świst rośnie do końca i urywa się
        n = int(a[0] * R); x = np.linspace(0, 1, n); y = PROMO._pasma(n, lambda x: 380 * 2 ** (3.4 * x ** 1.6), 0.7, 23) * x ** 1.7 * np.minimum(1, (1 - x) * a[0] / 0.006)
    elif c[0] == "odlot":  # długość: gwizd kogoś, kto znika w niebie: coraz wyżej, coraz ciszej, coraz dalej
        n = int(a[0] * R); t = np.arange(n) / R; x = t / a[0]; f = 620 * 2 ** (1.5 * x ** 0.7) * (1 + 0.012 * np.sin(2 * np.pi * 9 * t)); fa = 2 * np.pi * np.cumsum(f) / R; y = (np.sin(fa) + 0.25 * np.sin(2 * fa) + 0.1 * pas(r.standard_normal(n), 900, 4000)) * np.minimum(1, t / 0.02) * (1 - x) ** 1.4
    else: return None
    return y / np.abs(y).max()


@functools.lru_cache(None)
def aktor(nazwa):  # „@podejście:ton:gardło:chrypa”: okrzyk albo oddech nagrany przez aktora z glosy.py, bez zmiany czasu
    import glosy as G
    p, t, g, c = nazwa[1:].split(":"); x = G.psola(G.wez(p, False), 1.0, float(t), float(g), float(c)); return G.charakter("goryl" if p.startswith("g04") else "kotek", x)


_wez = PROMO.wez
PROMO.wez = lambda n: np.repeat(aktor(n)[:, None], 2, 1) if n[0] == "@" else np.repeat(nowe(n)[:, None], 2, 1) if n[0] == "~" and nowe(n) is not None else _wez(n)


@functools.lru_cache(None)
def okrzyk(i, ton=1.0):  # i-ty „HUSS!”: ostre „h”, krótka samogłoska, syczące „ss”; z każdym kopnięciem o pół tonu wyżej → mono i próbka, w której otwiera się samogłoska
    import glosy as G
    p, a, b, c = HUSS[i]; k = 0 if i < 4 else 1 if i < 8 else 2; dl = (1.15, 0.135 / (c - b), 0.150 / (c - b))[k]; syk = (0.075, 0.13, 0.19)[k]; x = G.wez(p, False); f0 = G.wysokosc(x)[int(b / 0.005):int(c / 0.005)]; f0 = np.median(f0[f0 > 0]); x = x[int(a * R):int((c + syk) * R)]
    u0, u1 = (b - a) * R / len(x), (c - a) * R / len(x); k0 = int((b - a) * R); k1 = k0 + int((c - b) * dl * R); cel = 158 * 2 ** (i / 12) * ton; r = cel / f0
    for _ in range(3): y = G.charakter("kotek", G.psola(x, lambda u: dl if u0 <= u < u1 else 1.0, r, 0.95, 0.12)); q = G.wysokosc(y)[k0 // 240:k1 // 240]; q = q[q > 0]; q = np.median(q) if len(q) else cel; r *= cel / q if 0.75 < cel / q < 1.35 else 1.0
    h = sosfiltfilt(butter(4, [4500, 12000], "band", fs=R, output="sos"), y); m = lambda q: np.sqrt((q ** 2).mean() + 1e-12); s = np.clip((-8, -5, -5)[k] - 20 * np.log10(m(h[k1 + 480:k1 + 3360]) / m(y[k0:k1])), 0, 10); j = int(0.008 * R)
    y = np.tanh(2.0 * y / np.abs(y[k0:k1]).max()) * 10 ** (np.interp(np.arange(len(y)), [0, k0 - j, k0 + j, k1, k1 + 2 * j, len(y)], [6, 6, 0, 0, s, s]) / 20); n = int(0.045 * R); y[-n:] *= np.linspace(1, 0, n); y[:96] *= np.linspace(0, 1, 96); return y, k0


def pasmo(x, od=300, do=4000):
    return sosfiltfilt(butter(4, [od, do], "band", fs=R, output="sos"), x, axis=0)


def okrzyki():  # dziewięć „HUSS!” na osobnej ścieżce, po tej stronie, po której wyskakuje napis; ostatni podwójny i z pogłosem
    w = np.zeros((N, 2))
    for i, f in enumerate(KOPY):
        y, k = okrzyk(i)
        if i == 8: y2, k2 = okrzyk(8, 0.5 ** 0.5); y = y.copy(); d = k - k2; q = y2[max(0, -d):][:len(y) - max(0, d)]; y[max(0, d):max(0, d) + len(q)] += 0.55 * q
        y = y * 10 ** (HUSS_DB[i] / 20) / np.sqrt((pasmo(y)[k:k + P(6)] ** 2).mean()); pan = (0.22, 0.18, 0.2, 0.18, -0.25, -0.24, -0.2, -0.2, 0.0)[i]; y = np.stack([y * min(1, 1 - pan), y * min(1, 1 + pan)], 1)
        if i > 3: p = PROMO.pogłos(); m = np.stack([fftconvolve(y[:, j], p[:, j]) for j in (0, 1)], 1); m *= (0.16 if i < 8 else 0.42) * np.sqrt((y ** 2).sum() / (m ** 2).sum()); m[:len(y)] += y; y = m
        a = P(f) - k; y = y[:P(540) - a].copy(); n = min(len(y), P(3)); y[-n:] *= np.linspace(1, 0, n)[:, None]; w[a:a + len(y)] += y
    return w


def e(f, plik, db=-8, **o):  # klatka filmu, nagranie albo „~synteza”, szczyt w dB; reszta jak w film_promo/dzwiek.py (od, dl, pan, we, wy, tempo, slizg, dol, gora, cieplo, sala, wspak, koniec, bije)
    x = dict(t=f / KL, plik=plik, db=db, od=0.0, dl=None, pan=0.0, we=0.003, wy=0.12, tempo=1.0, slizg=None, dol=0, gora=0, cieplo=0.0, sala=0.0, wspak=False, koniec=False); x.update(o); x.setdefault("bije", plik.startswith(PROMO.BIJE)); LISTA.append(x)


def cios(f, sila, pan=0.0, ton=36.7, db=0.0):  # klik, ciało, dół, ogon; siła 1 … 6
    i = max(0, min(5, round(sila) - 1))
    e(f, "~bum:%.1f:%.2f" % (ton * (1.9, 1.6, 1.3, 1.12, 1, 1)[i], (0.32, 0.45, 0.65, 0.95, 1.3, 1.9)[i]), (-10, -8, -6, -4, -2, 0)[i] + db, pan=pan * 0.4)
    e(f, "~trzask:%.2f" % (0.12, 0.16, 0.22, 0.32, 0.45, 0.7)[i], (-14, -12, -9.5, -7.5, -6, -4.5)[i] + db, pan=pan)


def swist(f, db=-9, dl=0.34, szczyt=3600, pan=0.0):  # najgłośniej w klatce f
    e(f - dl * 0.55 * KL, "~swist:%.2f:%d" % (dl, szczyt), db, pan=pan, bije=False)


def narasta(f, dl, db=-9, okt=2.0):  # urwane w klatce f
    e(f, "~narasta:%.2f:%.2f" % (dl, okt), db, koniec=True, we=0.02, wy=0.004)


KOPY = (426, 438, 450, 462, 474, 486, 498, 510, 528)  # przy każdym „HUSS!” na ekranie (nakladki_liczby.py)
HUSS = (("g08hu/005", 0.050, 0.085, 0.170), ("g08hu/004", 0.685, 0.715, 0.795), ("g08hu/006", 0.045, 0.075, 0.155), ("g08hu/001", 1.930, 1.965, 2.065), ("g08hu/005", 0.745, 0.770, 0.855), ("g08hu/004", 2.010, 2.040, 2.125), ("g08hu/002", 0.750, 0.775, 0.840), ("g08hu/005", 2.010, 2.055, 2.145), ("g08hu/004", 0.030, 0.060, 0.125))  # podejście aktora, początek „h”, początek i koniec samogłoski w sekundach; dalej syczy „ss”
HUSS_DB = (-22.8, -22.4, -23.6, -23, -18, -17.7, -17.4, -16.7, -14.7)  # głośność w paśmie mowy przez 6 klatek; do 462 mówi kotek (g08), więc ciszej
STUKI = tuple(range(780, 816, 6))  # łapki stukają TAP na zmianę: lewa, prawa


def kop(f, i):  # kopnięcie: stuk słyszalny na telefonie, skóra piłki i niski dół; w środku pasma krótkie, żeby nie zasłonić okrzyku. 474 i 486 to szarpnięcie posągu, więc kamień zamiast piłki
    e(f, "~pilka:%d" % (165 + 4 * i), (-8, -8, -9.5, -9, -5, -5, -3.5, -3, -1)[i], kop=True); e(f, "~bum:%.0f:%.2f" % (62 if i < 8 else 44, 0.26 if i < 8 else 0.5), -6 + 0.4 * i, kop=True, gora=260)
    if i in (4, 5): e(f, "skala_klap", -9, dl=0.09, wy=0.05, kop=True)
    else: e(f, "kopniecie", -6 if i > 3 else -9, dl=0.07, wy=0.05, cieplo=0.8, kop=True)


def lista():
    # 0–72 pustkowie: mróz, małe łapki
    for i in range(8): e(6 * i, "~snieg:%d:%.1f:0.16" % (i + 1, 1.0 + 0.15 * (i % 2)), -8 - (i % 2), pan=0.06 * (-1) ** i, bije=False)
    narasta(72, 0.5, -12)
    # 72–132 porwanie: huk, skały i lawina w ogonie, oczy, trzy stuknięcia mamy w szybę
    cios(72, 6); e(72, "skala_rozpad", -7, dl=1.4, wy=0.8, cieplo=0.4); e(72, "supernowa", -6, dl=1.4, wy=0.8); e(73, "lawina_sniezna", -10, dl=2.0, wy=1.0)
    cios(84, 4); e(84, "wstawka_oczy", -7); e(85, "rzenie_yeti", -10, od=2.6, dl=1.1, tempo=0.72, wy=0.5, cieplo=0.8, sala=0.3)
    for f in (110, 114, 118): e(f, "gra_o_puk", -10, dl=0.15, dol=180); e(f, "syn_dzyn", -20, tempo=0.62, dl=0.18)
    # 132–204 żart z „pof”: wszystko małe i suche; ziemia trzęsie się w rytm śmiechu
    for i, f in enumerate((138, 142, 146, 150)): e(f, "krok", -18, tempo=1.7, dl=0.08, dol=400); e(f, "~snieg:%d:1:0.10" % (20 + i), -13, bije=False)
    e(156, "pop", -16, tempo=0.9, dl=0.1); [e(158 + 2.2 * i, "odbicie", -23 - 2 * i, tempo=1.7 + 0.1 * i, dl=0.06, dol=200) for i in range(3)]; e(165.2, "syn_tok", -20, dl=0.02)
    e(168.8, "~swist:0.35:900", -12, bije=False); e(178, "syn_plim", -8); e(178, "syn_blip", -17); [cios(f, 1, db=-2) for f in (191, 195, 198, 201)]
    # 204–312 pstryk, lot, buzią w śnieg; łapa kotka; podmuch
    e(204, "syn_pstryk", 0, dl=0.12); e(204, "~trzask:0.06", -8); cios(204, 2, db=-5); e(205, "syn_fiu", -9, dl=0.6, slizg=(1.5, 0.75)); e(205, "~swist:0.5:2600", -12, bije=False); e(222, "gra_o_plask", -4, dl=0.35, cieplo=0.6); e(222, "~snieg:31:1.6:0.30", -7, bije=False); e(222, "~bum:80:0.25", -6)
    e(231, "gra_o_niuch", -16, tempo=1.45); e(234, "gra_o_niuch", -15, tempo=1.3); e(240, "gra_o_tup", -7, cieplo=0.8); e(240, "~snieg:33:3:0.34", -9, bije=False); e(240, "~bum:58:0.4", -9)
    e(264, "syn_klap", -21, gora=700, dl=0.1); e(280, "syn_furkot", -13, dl=0.4)
    cios(288, 4); swist(290, -4, 0.8, 2600); e(288, "lod_wiatr", -8, dl=0.9, wy=0.4); e(288.5, "syn_furkot", -8, dl=0.8, tempo=0.8, cieplo=0.4); narasta(312, 0.4, -10)
    # 312 plansza odcinka: kołatki i okrzyk z teatru kabuki
    cios(312, 5); e(312, "wstawka_znak", -6); e(312, "katana", -9, dl=0.5); e(312, "@kabs/001:0.92:0.97:0.1", -7, od=0.02, dl=0.36, pan=0.35, sala=0.45); e(312, "~drewno:1150", -5, sala=0.5); e(339, "~drewno:1150", -10, sala=0.5); e(343, "~drewno:1150", -6, sala=0.5)
    # 348–420 strzał, jeden palec, dmuchnięcie, zaspa
    e(348, "tlum_szum", -22, dl=1.0, we=0.2, wy=0.005)
    for i, f in enumerate((350, 354, 358, 362)): e(f, "krok", -7 + i, tempo=1.0 + 0.05 * i, cieplo=0.6)
    e(366, "kopniecie", 0, cieplo=0.8); cios(366, 5); e(367, "sonic_przelot", -3, dl=0.36, wy=0.02); e(369, "lapa_kometa", -8, dl=0.30, wy=0.004); e(378, "syn_pstryk", -8, dl=0.01)
    e(396, "gra_o_chuch", -4, dl=0.4); swist(400, -5, 0.4, 3000); cios(406, 3); e(406, "gra_o_plask", -3, tempo=0.7, dl=0.5, cieplo=0.8); e(406, "~snieg:41:3:0.40", -6, bije=False); e(407, "lawina_sniezna", -15, dl=0.4, wy=0.3)
    # 420–540 trening: piłka, sfinks z tarciem kamienia, skały, planeta; „HUSS!” na każdym kopnięciu, najmocniejsze w meteor (528)
    for i, f in enumerate(KOPY): kop(f, i)
    for i in range(4): e(468 + 6 * i, "krok", -6, tempo=0.6, cieplo=0.8); e(468 + 6 * i, "gra_o_kamienie", -13, pan=0.2 * (-1) ** i)
    for f in (470, 482): e(f, "skala_tarcie", -8, od=0.42, dl=0.32, tempo=2.2, we=0.03, wy=0.1)
    e(492, "lawa", -20, dl=0.8, we=0.1, wy=0.1)
    for f in (498, 510): e(f, "skala_klap", -5, dl=0.4); e(f, "skala_rozpad", -10, od=0.0, dl=0.45, tempo=1.3, wy=0.3)
    e(528, "gra_o_meteor", -5, dl=0.4); e(530, "supernowa", -10, dl=0.35, tempo=1.2, wy=0.1)
    # 540–600 sen, gołąb z ostrogami, notatnik
    e(543, "@g08hz/001:0.8:0.95:0", -24, od=1.50, dl=0.68, wy=0.1, bije=False); e(552, "syn_plim", -21, tempo=1.26, dl=0.4); e(553, "syn_furkot", -20, dl=0.4)
    for f in (564, 573): e(f, "krok", -9, tempo=0.8, cieplo=0.5); e(f, "syn_ostroga", -13, dl=0.4)
    e(584, "syn_furkot", -12, dl=0.14, tempo=1.3); cios(588, 2); e(588, "gra_otwarcie", -7, dl=0.9); e(588, "gra_o_swiatlo", -7, dl=0.5)
    # 600–744 druga runda i technika: czerwone z lewej, niebieskie z prawej, razem w środku
    cios(600, 4); e(600, "grom_piorun", -9, dl=1.3, wy=0.8, gora=5000); e(600, "katana", -10, dl=0.4)
    e(640, "gra_o_zapala", -8, pan=-0.4); e(640, "nitka_swieci", -17, od=0.22, dl=0.6, pan=-0.5, sala=0.3); e(670, "syn_dzyn", -9, pan=0.4); e(670, "nitka_swieci", -16, od=0.22, dl=0.6, tempo=1.26, pan=0.5, sala=0.3)
    e(698, "nitka_lot", -13, od=0.5, dl=0.55, tempo=1.5, wy=0.2); narasta(714, 0.6, -13); cios(714, 3); e(714, "syn_moc", -7, dl=0.8, wy=0.3); narasta(732, 0.55, -8, 3.0)
    e(741.6, "~zamach:0.062", -7, bije=False)  # 742–743,5 zamach nogi, potem ułamek ciszy
    cios(744, 6); e(744, "kopniecie", -2, cieplo=1.0); e(744, "supernowa", -3, dl=1.2, wy=0.7); e(744, "lapa_uderzenie", -4, dl=1.0, wy=0.5); e(744, "sonic_pekniecie", -7, dl=0.9, wy=0.5); e(745, "grom_piorun", -8, dl=0.9, wy=0.6)
    # 756–840 ryk, zderzenie, TAP coraz wyżej: sześć stuknięć łapek i drobniejsze między nimi
    e(756, "lapa_ryk", -5, tempo=0.6, dl=0.8, cieplo=0.8); e(756, "rzenie_yeti", -9, od=2.6, dl=0.9, tempo=0.78, wy=0.3, cieplo=0.6); e(770, "sonic_przelot", -9, od=0.05, dl=0.33, wy=0.02)
    cios(780, 5); e(780, "br_uderzenie", -4, cieplo=0.8); e(781, "grom_prad", -16, dl=1.15, we=0.3, wy=0.01); e(781, "br_napor", -21, dl=1.15, we=0.2, wy=0.01)
    for i, f in enumerate(STUKI):
        t = 2 ** ((0, 3, 5, 7, 10, 12)[i] / 12); e(f, "gra_tap_stuk", -2 + 0.4 * i, tempo=t, pan=(-0.35, 0.35)[i % 2]); e(f, "~klaps:%d" % (4 + i), -9 + 0.5 * i, pan=(-0.35, 0.35)[i % 2]); [e(f + g, "gra_tap_stuk", -10 + 0.5 * i, tempo=t * 1.06, pan=(0.3, -0.3)[(i + j) % 2]) for j, g in enumerate((2, 4) if i < 3 else (1.5, 3, 4.5))]
    e(816, "syn_pstryk", -14, dl=0.02); e(819, "tlum_jek", -19, dl=0.75, wy=0.4)
    # 840–888 tup tup tup, maleńkie „pof” i cisza
    for i in range(8): e(840 + 3 * i, "krok", -13 + i * 0.5, tempo=1.7 + 0.05 * i, dl=0.08, dol=300); e(840 + 3 * i, "~snieg:%d:1:0.09" % (50 + i), -12 + 0.4 * i, bije=False)
    e(864, "pop", -17, tempo=0.9, dl=0.1); e(876, "syn_tok", -20, dl=0.06)
    # 888–936 wybuch; goryl odlatuje z wyciem, coraz dalej, i zamienia się w gwiazdkę; piątka
    cios(888, 6, db=1); e(888, "gra_naj_smoki_wybuch", -2, cieplo=0.6); e(888, "supernowa", -2, dl=1.5, wy=0.8); e(888, "siatka", -6); e(888, "skala_rozpad", -9, dl=1.2, wy=0.7); e(890, "tlum_ryk", -4, dl=1.6, wy=0.5); e(888, "gra_trybuny_gol", -7, dl=1.5, wy=0.5); swist(894, -6, 0.7, 4200)
    e(890, "@g04sf/001:0.8:0.8:0.1", -5, od=0.33, dl=0.95, slizg=(1.55, 1.05), wy=0.7, sala=0.35, bije=False); e(891, "~odlot:0.68", -17, sala=0.3, bije=False); e(912, "~dzwon:93:1.6", -5, sala=0.4); e(913, "syn_dzyn", -9, tempo=1.5, sala=0.3)
    e(922, "~klaps:3", -1, sala=0.12); e(922, "syn_klap", -7, tempo=1.25, dl=0.12)
    # 936–1032 kapsuła w śniegu, pęknięcia, światło, małe kroki, przytulenie; kotek pociąga nosem i udaje, że nie
    e(941, "syn_fiu", -24, slizg=(1.2, 0.6), dl=0.3); e(948, "gra_o_plask", -13, dl=0.3, gora=1600); e(948, "~snieg:61:3:0.35", -13, bije=False); e(948, "~bum:62:0.35", -14); e(954, "gra_rysa", -10); e(957, "gra_rysa", -8, tempo=1.3); e(960, "gra_peka", -8, dl=0.6); e(960, "plecak", -17, dl=0.5, wy=0.3); e(960, "gra_o_swiatlo", -14, tempo=1.2, sala=0.4)
    for i in range(6): e(966 + 3 * i, "~snieg:%d:1:0.09" % (70 + i), -17, bije=False)
    e(984, "syn_fwump", -16, dl=0.3, gora=1500); e(984, "syn_klap", -20, gora=600, dl=0.12)
    e(1023.4, "@g08hs/001:0.8:0.95:0", -15, od=0.06, dl=0.30, bije=False); e(1024, "gra_o_niuch", -15, tempo=0.85); e(1028, "br_dzwonek", -17, tempo=0.9, sala=0.3)
    # 1032–1128 wszyscy, tytuł, pastelowy koniec
    narasta(1032, 0.13, -13); cios(1032, 4); e(1032, "gra_peka", -4); [e(1033 + 1.7 * i, "pop", -9, tempo=0.8 + 0.07 * i, pan=0.5 * (-1) ** i) for i in range(12)]; e(1032, "tlum_ryk", -12, dl=1.5, wy=0.5); e(1033, "syn_koty_gol", -11, dl=1.5, wy=0.5)
    cios(1044, 5); e(1044, "wstawka_znak", -7); e(1044, "br_uderzenie", -7, cieplo=0.8); cios(1056, 4); e(1056, "wstawka_znak", -10); e(1056, "wstawka_nazwa", -6)
    for i in range(4): e(1080 + 12 * i, "~dzwon:%d:0.6" % (91, 95, 98, 103)[i], -13, sala=0.3); e(1080 + 12 * i, "pop", -17, tempo=1.1 + 0.1 * i, dl=0.15)
    # 1158 cień
    cios(1158, 5); e(1158, "wstawka_oczy", -9); e(1160, "lapa_ryk_c", -15, od=0.45, dl=0.9, tempo=0.6, wy=0.6, cieplo=0.8, sala=0.4)


USTAP = dict(g01=4, g02=5, g03=8, g04=6, g05=8, g06=5, g07=0, g08=8, g09=6, g10=5, g11=7, g12=6, g13=0, g14=6, g15=6, g16=0, g17=2, g18=4, g19=3)  # o ile dB muzyka ustępuje pod kwestią
PASMO = dict(g01=2, g02=5, g03=7, g04=6, g05=5, g08=5, g10=5, g11=5, g12=6, g14=3, g15=5, g17=4, g19=3)  # o ile dB jeszcze w samym paśmie mowy, w muzyce i w efektach
UGIECIE = (9, 9, 9, 9, 12, 12, 12, 12, 12)  # o ile dB muzyka i reszta efektów ustępuje każdemu „HUSS!” w 250–11000 Hz
GLOS = dict(g02=1.5, g03=2, g04=1.5, g10=1.5, g14=1, g15=1)  # o ile dB głośniej sama kwestia
RUCH = dict(pustkowie=3, oczy=2, porwanie=0, dwa=2, kotek=2, tytul=1, pudlo=0, trening=0, golab=0, runda2=0, technika=2, starcie=2, gol=3, mama=1.5, wszyscy=-2, kawaii=0, tata=0)  # muzyka scena po scenie, w dB


def krzywa(punkty):  # [(klatka, dB)] → mnożnik próbka po próbce, prosto między punktami
    return 10 ** (np.interp(np.arange(N), [P(f) for f, _ in punkty], [d for _, d in punkty]) / 20)[:, None]


def okna(co, przed=2, wejscie=2.5, po=7):  # kwestie z glosy.json → dB w czasie, płynnie wokół każdej
    J = json.load(open(os.path.join(D, "glosy.json"), encoding="utf-8")); g = np.zeros(S.N * 8); t = np.arange(len(g)) / 8
    for i, q in J.items(): a, b = q["od"], q["do"] + 1; g = np.maximum(g, co.get(i, 0) * np.clip(np.minimum((t - a + przed) / wejscie, (b + po - t) / po), 0, 1))
    return t, g


def ustepuje(ile=1.0, co=USTAP):  # muzyka schodzi tuż przed kwestią i wraca po niej, bez falowania w środku
    t, g = okna(co); return 10 ** (-ile * np.interp(np.arange(N) / R * KL, t, g) / 20)[:, None]


def wneka(x, t, g, od=900, do=7500):  # pod głosem cichnie samo pasmo mowy (ze spółgłoskami), więc głos jest na wierzchu, a dół muzyki dalej niesie
    return x - sosfiltfilt(butter(2, [od, do], "band", fs=R, output="sos"), x, axis=0) * (1 - 10 ** (-np.interp(np.arange(N) / R * KL, t, g) / 20)[:, None])


def ugiecie():  # muzyka ugina się na „h” i samogłoskę każdego „HUSS!”
    t = np.arange(S.N * 8) / 8; g = np.zeros(len(t))
    for i, f in enumerate(KOPY): d = 4 if i < 4 else 6 if i < 8 else 9; g = np.maximum(g, UGIECIE[i] * np.clip(np.minimum((t - f + 1.6) / 0.8, (f + d + 2.5 - t) / 2.5), 0, 1))
    return t, g


# ------------------------------------------------------------------ pomiary według ITU-R BS.1770: głośność i szczyt prawdziwy (próbkowanie × 4)
def kwaga(x):
    x = lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, 0.73248077421585], x, axis=0); return lfilter([1, -2, 1], [1, -1.99004745483398, 0.99007225036621], x, axis=0)


def lufs(x):
    y = (kwaga(x) ** 2).sum(1); c = np.concatenate([[0], np.cumsum(y)]); n, h = int(0.4 * R), int(0.1 * R); i = np.arange(0, len(y) - n + 1, h); z = (c[i + n] - c[i]) / n; L = -0.691 + 10 * np.log10(z + 1e-12)
    m = L > -70; g = -0.691 + 10 * np.log10(z[m].mean()) - 10; return -0.691 + 10 * np.log10(z[m & (L > g)].mean())


def szczyt(x):
    return 20 * math.log10(max(np.abs(resample_poly(x[:, k], 4, 1)).max() for k in (0, 1)) + 1e-9)


def ogranicz(s, prog_db=-2.4):  # patrzy 4 ms naprzód, liczy na próbkach × 4
    prog = 10 ** (prog_db / 20); o = np.max([np.abs(resample_poly(s[:, k], 4, 1)).reshape(-1, 4).max(1) for k in (0, 1)], 0); w = np.minimum(1, prog / np.maximum(o, 1e-9)); k = int(0.004 * R)
    w = uniform_filter1d(minimum_filter1d(w, 2 * k + 1), k); return s * w[:, None], w


def skladaj(kopy=False):  # kopnięcia z treningu osobno: nie ustępują okrzykom, są po prostu krótkie
    ef = np.zeros((N, 2)); LISTA.clear(); lista()
    for x in LISTA:
        if x.get("kop", False) != kopy: continue
        a, przed = PROMO.dzwiek(x); p = P(x["t"] * KL) - przed; a = a[max(0, -p):]; p = max(0, p); a = a[:max(0, N - p)]; ef[p:p + len(a)] += a
    return ef


CISZE = ((165.9, 169.0, 0.02), (378.3, 395.9, 0.0), (732, 741.5, 0.0), (743.4, 743.99, 0.0), (816.5, 817.5, 0.03), (866, 887.97, 0.02))  # od, do, ile zostaje z muzyki i efektów
CISZE_GLOSU = ((732, 736.95, 0.0), (378.2, 382.9, 0.0), (743.2, 744.5, 0.0), (886.5, 887.97, 0.0))  # ogony pogłosu po kwestiach też milkną


def uciszaj(x, cisze=CISZE):
    for a, b, ile in cisze:
        n = int(0.01 * R); m = int(0.0005 * R); g = np.full(P(b) - P(a), ile); g[:n] = np.linspace(1, ile, n)[:len(g)]; g[-m:] = np.linspace(ile, 1, m); x[P(a):P(b)] *= g[:, None]
    return x


def przewagi(hu, tlo, gl):  # ile dB okrzyk jest ponad resztą w paśmie mowy, w sześciu klatkach od napisu
    h, t, g = (pasmo(x) for x in (hu, tlo, gl)); db = lambda x, f: 10 * math.log10((x[P(f):P(f + 6)] ** 2).mean() + 1e-12)
    k = sosfiltfilt(butter(2, [250, 6000], "band", fs=R, output="sos"), 0.42 * skladaj(True), axis=0); print("  stuk w paśmie telefonu (250–6000 Hz), szczyt:", " ".join("%d:%.0f dB" % (f, 20 * math.log10(np.abs(k[P(f - 0.5):P(f + 2)]).max() + 1e-9)) for f in KOPY))
    for i, f in enumerate(KOPY): z = np.convolve(np.abs(h[P(f - 3):P(f + 6)]).max(1), np.hanning(480) / 240, "same"); print("  HUSS! %d: rośnie w klatce %.1f; okrzyk %+.1f dB ponad muzyką i efektami%s" % (f, f - 3 + int(np.argmax(z > 0.5 * z.max())) / (R / KL), db(h, f) - db(t, f), ", %+.1f dB wobec kwestii g08" % (db(h, f) - db(g, f)) if i < 4 else ""))


def main(gdzie=""):  # gdzie: podfolder na wersję próbną
    os.makedirs(os.path.join(D, gdzie), exist_ok=True); gl = uciszaj(np.load(os.path.join(D, "glosy_surowe.npy")).astype(np.float64), CISZE_GLOSU); mu = uciszaj(np.load(os.path.join(D, "muzyka_surowa.npy")).astype(np.float64)); ef = uciszaj(skladaj())
    t, g = okna(GLOS, 1, 1, 2); gl *= 10 ** (np.interp(np.arange(N) / R * KL, t, g) / 20)[:, None]; mu *= 0.34 * ustepuje() * krzywa([x for k, s in S.SCENY.items() for x in ((s["od"] + 0.5, RUCH[k]), (s["do"] - (0.5 if k != "tata" else 42), RUCH[k]))] + [(1182, RUCH["pustkowie"])]); ef *= 0.42 * ustepuje(0.5)
    mu, ef = (wneka(wneka(x, *okna(PASMO)), *ugiecie(), 250, 11000) for x in (mu, ef)); hu = okrzyki(); ef = ef + 0.42 * skladaj(True); przewagi(hu, mu + ef, gl); ef = ef + hu
    s = gl + mu + ef; s = sosfilt(butter(2, 30, "high", fs=R, output="sos"), s, axis=0); wzm = 1.0
    for _ in range(6):  # podgłaśnia do celu; szczyty dociska miękko, potem ogranicznik
        x = s * wzm; kol = 0.55; a = np.abs(x); x = np.where(a > kol, np.sign(x) * (kol + (1.1 - kol) * np.tanh((a - kol) / (1.1 - kol))), x); y, w = ogranicz(x); L = lufs(y); wzm *= 10 ** ((-12 - L) / 20)
    wavfile.write(os.path.join(D, gdzie, "film_anime.wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    for n, x in (("muzyka", mu), ("efekty", ef), ("glosy", gl)): wavfile.write(os.path.join(D, gdzie, n + ".wav"), R, (np.clip(x * wzm * 0.7, -1, 1) * 32767).astype(np.int16))
    print("film_anime.wav: %.3f s, %.1f LUFS, szczyt prawdziwy %.2f dB, dźwięków %d, ogranicznik najwyżej %.1f dB" % (len(y) / R, lufs(y), szczyt(y), len(LISTA), 20 * math.log10(w.min())))
    for k, sc in S.SCENY.items():
        q = slice(P(sc["od"]), P(sc["do"])); d = lambda x: 10 * math.log10((x[q] ** 2).mean() + 1e-9); print("  %-10s całość %6.1f  muzyka %6.1f  efekty %6.1f  głos %6.1f" % (k, d(y), d(mu * wzm), d(ef * wzm), d(gl * wzm)))


if __name__ == "__main__":
    main(*sys.argv[1:2])
