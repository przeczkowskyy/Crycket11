# -*- coding: utf-8 -*-
"""Instrumenty muzyki gry: prawdziwe nagrania z bibliotek CC0 i dźwięki 8-bitowe liczone w kodzie. Odtwarzacz nagrań, pogłos i filtr głośności są z filmów (../film_anime/muzyka_instrumenty.py), bębny taiko z ../film_anime/muzyka.py, klaskanie trybun z ../strzaly_dzwiek/synteza.py: wczytane, nie skopiowane.
LICENCJE: wszystkie użyte nagrania (VSCO 2 CE, VCSL, banjo „ganjo”, bas i bębny Karoryfer) mają CC0 1.0, a reszta to własna synteza, więc wolno ich użyć w grze zarobkowej bez opłat i podpisu. GeneralUser GS celowo nie jest użyty (autor nie zna pochodzenia wszystkich próbek).
Każdy instrument ma dwie rzeczy zmierzone, nie wpisane na ucho: strój każdej próbki (z dokładnością do kilku centów) i głośność każdej nuty (wyrównana filtrem K, więc „db” w kompozycji znaczy to samo dla każdego instrumentu).
    PYTHONUTF8=1 python -B swiat/muzyka_gry/brzmienia.py      → sprawdza strój i wypisuje barwę każdego instrumentu"""
import functools, importlib.util, json, math, os, re, sys
os.environ.setdefault("OMP_NUM_THREADS", "2"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "2")
import numpy as np
from scipy.signal import butter, sosfilt
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); ROB = os.path.join(KOR, "robocze", "muzyka_gry"); FILM = os.path.join(KOR, "swiat", "film_anime")
sys.path.insert(0, FILM); os.environ.pop("ODC", None)
import muzyka_instrumenty as MI  # noqa: E402
import muzyka as MF  # noqa: E402  (z filmu: taiko(), bebenek())
sys.path[:] = [TU] + [p for p in sys.path if p != TU]
from muzyka_instrumenty import R, kwaga  # noqa: E402
_s = importlib.util.spec_from_file_location("synteza_strzalow", os.path.join(KOR, "swiat", "strzaly_dzwiek", "synteza.py")); SYN = importlib.util.module_from_spec(_s); _s.loader.exec_module(SYN)
BF, BG = MI.BRZ, os.path.join(ROB, "brzmienia"); _V = os.path.join(BG, "vcsl"); _VF = os.path.join(BF, "vcsl"); _SI, _EA, _SM, _ZI = "Idiophones/Struck Idiophones/", "Aerophones/Edge-blown Aerophones/", "Membranophones/Struck Membranophones/", "Chordophones/Zithers/"
PLIK_STROJU = os.path.join(ROB, "stroj.json"); _STROJ = json.load(open(PLIK_STROJU, encoding="utf-8")) if os.path.exists(PLIK_STROJU) else {}
CEL = -20.0  # do tej głośności (LUFS w najgłośniejszych 0,3 s) wyrównana jest każda nuta przy db = 0


# ------------------------------------------------------------------ strój: nuta z nazwy + przesunięcie całego zestawu + zmierzone odchylenie w centach
def _zmierz(sc, m0, alikwoty):
    k = os.path.relpath(sc, KOR).replace(os.sep, "/") + "|%d|%d" % (m0, alikwoty)
    if k not in _STROJ:
        x = MI.wczytaj(sc)[0].mean(1); y = x[int(0.04 * R):int(0.75 * R)]; y = y if len(y) > 12000 else x[:int(0.6 * R)]; n = 1 << 19; w = np.abs(np.fft.rfft(y * np.hanning(len(y)), n)); f0 = 440 * 2 ** ((m0 - 69) / 12); o, g = [], []
        for h in range(1, alikwoty + 1):
            a, b = int(h * f0 * 2 ** (-0.7 / 12) * n / R), int(h * f0 * 2 ** (0.7 / 12) * n / R)
            if b >= len(w) - 2 or h * f0 > 6000: break
            i = a + int(np.argmax(w[a:b])); d = np.log(w[i - 1:i + 2] + 1e-12); i = i + (d[0] - d[2]) / 2 / (d[0] - 2 * d[1] + d[2]); o.append(12 * math.log2(i * R / n / h / f0)); g.append(w[int(i)] / h ** 0.5)
        o, g = np.array(o), np.array(g); s = np.argsort(o); c = np.cumsum(g[s]); _STROJ[k] = round(float(m0 + o[s][np.searchsorted(c, c[-1] / 2)]), 4)
    return _STROJ[k]


def zapisz_stroj():
    os.makedirs(ROB, exist_ok=True); t = PLIK_STROJU + str(os.getpid()); json.dump(_STROJ, open(t, "w", encoding="utf-8"), indent=0, sort_keys=True); os.replace(t, PLIK_STROJU)


def zestaw(folder, wzor, przes=0, warstwy=None, alikwoty=5):  # przes: o ile półtonów nazwa pliku różni się od tego, co słychać
    w = re.compile(wzor)
    for f in os.listdir(folder):
        m = w.fullmatch(f)
        if m: n = m["n"].lower(); sc = os.path.join(folder, f); MI._ANALIZA[os.path.relpath(sc, BF).replace(os.sep, "/")] = _zmierz(sc, 12 * (int(m["o"]) + 1) + MI.PC[n[0]] + ("#" in n) - (n[1:] == "b") + przes, alikwoty)
    return MI.Probki(folder, wzor, warstwy)


_N = r"(?P<n>[A-G]#?)(?P<o>\d)"; _n = r"(?P<n>[a-g]b?)(?P<o>\d)"; _VS = os.path.join(BF, "vsco")
ZESTAWY = dict(
    dan=lambda: zestaw(_VF + "/" + _ZI + "Dan Tranh/Normal", r"(?P<n>[A-Gb]#?)(?P<o>\d)_(?P<v>mf|f|ff)_1\.wav", 12, ["mf", "f", "ff"]), dan_v=lambda: zestaw(_V + "/" + _ZI + "Dan Tranh/Vibrato", _N + r"_vib_(?P<v>mf|ff)_1\.wav", 12, ["mf", "ff"]),
    marimba=lambda: zestaw(_V + "/" + _SI + "Marimba", r"Marimba_hit_Outrigger_" + _N + r"_(?P<v>soft|med|loud)_01\.wav", 12, ["soft", "med", "loud"], 1), wibrafon=lambda: zestaw(_V + "/" + _SI + "Vibraphone/Soft Mallets", r"Vibes_soft_" + _N + r"_v(?P<v>\d)_rr\d_Main\.wav", 12, None, 1),
    ksylofon=lambda: zestaw(_V + "/" + _SI + "Xylophone/Medium Mallets", r"Xylo_Medium_" + _N + r"_(?P<v>pp|ff)_01_far\.wav", 12, ["pp", "ff"], 1), dzwonki=lambda: zestaw(_VF + "/" + _SI + "Glockenspiel", r"glock_(?P<v>soft|medium)_" + _N + r"_\d+\.wav", 12, ["soft", "medium"], 1),
    okaryna=lambda: zestaw(_V + "/" + _EA + "Ocarina, Typical/Sustains/SusVib", r"StdOcarina_SusVib_" + _N + r"\.wav", 12, None, 2), okaryna_s=lambda: zestaw(_V + "/" + _EA + "Ocarina, Small/Staccato", r"ocarina_" + _N + r"_staccato0\.wav", 12, None, 2), prosty=lambda: zestaw(_V + "/" + _EA + "Baroque Alto Recorder/SusVib", r"AltRecorder_SusVib_" + _N + r"_rr1_Main\.wav", 12), prosty_s=lambda: zestaw(_V + "/" + _EA + "Baroque Alto Recorder/Staccato", r"AltRecorder_Stac_" + _N + r"_rr1_Main\.wav", 12),
    flet=lambda: zestaw(_VS + "/Woodwinds/Flute/susvib", r"LDFlute_susvib_" + _N + r"_v(?P<v>\d)_(?P<rr>\d)\.wav", 12), pizz=lambda: zestaw(_VS + "/Strings/Violin Section/Pizz", r"VlnEns_Pizz_" + _N + r"_v(?P<v>\d)_rr(?P<rr>\d)\.wav", 12), pizz_w=lambda: zestaw(_VS + "/Strings/Cello Section/pizzT", r"pizzT_" + _N + r"_v(?P<v>\d)_RR(?P<rr>\d)\.wav", 12),
    skrzypce=lambda: zestaw(_VS + "/Strings/Violin Section/susVib", r"VlnEns_susVib_" + _N + r"_v(?P<v>\d)\.wav", 12), altowki=lambda: zestaw(_VS + "/Strings/Viola Section/susvib", r"ViolaEns_susvib_" + _N + r"_v(?P<v>\d)_1\.wav", 12), wiolonczele=lambda: zestaw(_VS + "/Strings/Cello Section/susvib", r"susvib_" + _N + r"_v(?P<v>\d)_1\.wav", 12), skrzypce_s=lambda: zestaw(_VS + "/Strings/Violin Section/Spic", r"VlnEns_Spic_" + _N + r"_v(?P<v>\d)_rr(?P<rr>\d)\.wav", 12), altowki_s=lambda: zestaw(_VS + "/Strings/Viola Section/spic", r"Violas_spic_" + _N + r"_v(?P<v>\d)_rr(?P<rr>\d)\.wav", 12),
    rogi=lambda: zestaw(_VS + "/Brass/F Horn/sus", r"MOHorn_sus_" + _N + r"_v(?P<v>\d)_1\.wav", 12, ["1", "2", "3"]), harfa=lambda: zestaw(_VS + "/Strings/Harp", r"KSHarp_" + _N + r"_m[fp]\.wav", 12), banjo=lambda: zestaw(BF + "/ganjo/Common", r"Banjo_Common - " + _N + r"(?:_(?P<rr>\d+))?\.wav", -12), bas=lambda: zestaw(BF + "/basy/Samples/darkblack/reg", r"darkblack_" + _n + r"_f_rr(?P<rr>\d)\.wav", -12))


@functools.lru_cache(None)
def zbior(n): return ZESTAWY[n]()


def dolny(x, f, r=1): return sosfilt(butter(r, f, "low", fs=R, output="sos"), x, axis=0)
def gorny(x, f, r=1): return sosfilt(butter(r, f, "high", fs=R, output="sos"), x, axis=0)
def pasmo(x, a, b, r=1): return sosfilt(butter(r, [a, b], "band", fs=R, output="sos"), x, axis=0)


def glosno(x, okno=0.3):  # LUFS najgłośniejszych 0,3 s jednego dźwięku
    e = (kwaga(np.vstack([x, np.zeros((R // 10, 2))])) ** 2).sum(1); n = int(okno * R); c = np.concatenate([[0], np.cumsum(e)]); m = (c[min(n, len(e)):] - c[:len(c) - min(n, len(e))]).max() / n if len(e) > n else e.sum() / n
    return -0.691 + 10 * math.log10(m + 1e-12)


# ------------------------------------------------------------------ fale 8-bitowe: suma alikwotów, więc bez piszczących śmieci; miękki filtr, żeby były przyprawą
def fala(n, dl, wypelnienie=0.5, wyl=0.06, atak=0.004, gasnie=1.2, wibr=(0, 5.5, 0.18), jasno=3200, trojkat=False):
    N = int((dl + wyl) * R); t = np.arange(N) / R; f = 440 * 2 ** ((n - 69) / 12) * 2 ** (wibr[0] * np.sin(2 * np.pi * wibr[1] * t) * np.clip((t - wibr[2]) * 5, 0, 1) / 1200); ph = 2 * np.pi * np.cumsum(f) / R; y = np.zeros(N); h, f0 = 1, float(f[0])
    while h * f0 < 9000 and h < 60:
        a = (8 / np.pi ** 2 * (-1) ** (h // 2) / h ** 2 if h % 2 else 0) if trojkat else 4 / np.pi / h * math.sin(math.pi * h * wypelnienie)
        if abs(a) > 1e-3: y += a / (1 + (h * f0 / jasno) ** 2) * np.sin(h * ph)
        h += 1
    o = np.minimum(1, t / atak) * np.exp(-t / gasnie); o[int(dl * R):] *= np.exp(-np.arange(N - int(dl * R)) / (wyl * R / 5)); y = y * o; return np.repeat(y[:, None], 2, 1)


# ------------------------------------------------------------------ instrumenty: (nuta MIDI, sekundy, siła 0–1, ziarno) → dźwięk stereo i ile sekund przed uderzeniem go zacząć
def _kr(x): return x[:, None] if x.ndim == 1 else x


def koto(n, dl, s, z):  # długie nuty mają drżenie lewej ręki
    q = zbior("dan_v" if dl > 0.62 and s > 0.5 else "dan"); x, p = q.nuta(n, max(dl, 0.35), 0.25 + 0.7 * s, wyl=0.35, rr=z); return MI.garb(dolny(gorny(x, 120), 3600), 4600, -5, 0.9), p  # struny z nagrania mają w 4–5 kHz składowe prawie tak mocne jak ton, na telefonie by kłuły


def shamisen(n, dl, s, z):  # banjo z nagrania, brzęk struny o gryf i uderzenie plektronem w skórę
    x, p = zbior("banjo").nuta(n, max(dl, 0.18), wyl=0.10, rr=z); y = x.mean(1); y = y + 0.26 * pasmo(np.tanh(7 * y), 1500, 5200, 2) * np.exp(-np.arange(len(y)) / R * 8); t = np.arange(int(0.05 * R)) / R; b = np.random.default_rng(z).standard_normal(len(t)); k = (pasmo(b, 450, 3400, 2) * np.minimum(1, t / 0.0008) * np.exp(-t * 130) + 0.8 * np.sin(2 * np.pi * 310 * t) * np.exp(-t * 90)) * 0.32 * s; y[:len(k)] += k[:len(y)]; return np.repeat(dolny(y, 6000)[:, None], 2, 1), p


def nagranie(kto, szybko=0.05, wyl=0.14, dol=None, gora=None, moc=(0.2, 0.75), min_dl=0.0):
    def f(n, dl, s, z):
        x, p = zbior(kto).nuta(n, max(dl, min_dl), min(1, moc[0] + moc[1] * s), szybko=szybko, wyl=wyl, rr=z)
        if dol: x = gorny(x, dol)
        if gora: x = dolny(x, gora)
        return x, p
    return f


def spiew(kto, podjazd=-60, wibr=0, **k):  # flet i okaryna: krótki podjazd do dźwięku od dołu, jak grają ludzie
    def f(n, dl, s, z):
        x, p = zbior(kto).nuta(n, dl, min(1, 0.2 + 0.7 * s), szybko=0.045, wyl=0.13, rr=z, ton=lambda t: podjazd * math.exp(-t * 22) + wibr * math.sin(2 * math.pi * 5.2 * t) * min(1, max(0, t - 0.15) * 4))
        return dolny(gorny(x, k.get("dol", 180)), k.get("gora", 6500)), p
    return f


def okaryny(n, dl, s, z):  # sama okaryna to prawie czysty sinus; cicho pod nią gra flet prosty i daje jej ciało
    a, pa = INSTR["okaryna"](n, dl, s, z); b, pb = INSTR["prosty"](n, dl, s, z); a, b = a * 10 ** ((CEL - glosno(a)) / 20), b * 10 ** ((CEL - 8 - glosno(b)) / 20); p = max(pa, pb); y = np.zeros((max(len(a) + int((p - pa) * R), len(b) + int((p - pb) * R)), 2))
    for q, o in ((a, pa), (b, pb)): i = int((p - o) * R); y[i:i + len(q)] += q
    return y, p


def bas(n, dl, s, z):  # nagrany bas i odrobina alikwotów, żeby linię było słychać z głośnika telefonu
    x, p = zbior("bas").nuta(n, dl, 1.0, wyl=0.05, rr=z); y = dolny(x, 2600); return y + 0.35 * pasmo(np.tanh(4.0 * y), 250, 1500, 1), p


def bas8(n, dl, s, z): return fala(n, dl, trojkat=True, wyl=0.04, gasnie=1.6) + 0.12 * fala(n + 12, dl, 0.5, wyl=0.04, gasnie=0.5, jasno=1400), 0.0


INSTR = dict(koto=koto, shamisen=shamisen, bas=bas, bas8=bas8, marimba=nagranie("marimba", wyl=0.45, min_dl=0.5, moc=(0.1, 0.8)), wibrafon=nagranie("wibrafon", wyl=0.5, min_dl=0.3, gora=6000), ksylofon=nagranie("ksylofon", wyl=0.2, min_dl=0.2, gora=5500), dzwonki=nagranie("dzwonki", wyl=0.6, min_dl=0.5, gora=7500), harfa=nagranie("harfa", wyl=0.6, min_dl=0.6),
             okaryna=spiew("okaryna"), okaryny=okaryny, prosty=spiew("prosty", -40), flet=spiew("flet", -70, 8), okaryna_s=nagranie("okaryna_s", wyl=0.05), prosty_s=nagranie("prosty_s", wyl=0.05), pizz=nagranie("pizz", wyl=0.25, min_dl=0.25, dol=150, gora=6500), pizz_w=nagranie("pizz_w", wyl=0.25, min_dl=0.3, gora=4500),
             skrzypce=nagranie("skrzypce", 0.12, 0.3, 200, 5000, (0.1, 0.6)), altowki=nagranie("altowki", 0.12, 0.3, 150, 5000, (0.1, 0.6)), wiolonczele=nagranie("wiolonczele", 0.12, 0.3, None, 4500, (0.1, 0.6)), skrzypce_s=nagranie("skrzypce_s", wyl=0.08, dol=200, gora=6000), altowki_s=nagranie("altowki_s", wyl=0.08, dol=150, gora=6000), rogi=nagranie("rogi", 0.05, 0.2, None, 4500, (0.0, 0.7)),
             kwadrat=lambda n, dl, s, z: (fala(n, dl, 0.5, gasnie=0.55, jasno=2600), 0.0), cwiartka=lambda n, dl, s, z: (fala(n, dl, 0.25, gasnie=0.35, jasno=2800), 0.0), spiew8=lambda n, dl, s, z: (fala(n, dl, 0.5, atak=0.012, gasnie=2.5, wibr=(18, 5.6, 0.16), jasno=2200), 0.0))


@functools.lru_cache(6000)
def dzwiek(kto, n, dl, s, z):  # nuta wyrównana do CEL; siła zmienia barwę, a nie głośność
    x, p = INSTR[kto](n, dl, s, z); return (x * 10 ** ((CEL - glosno(x)) / 20)).astype(np.float32), p


# ------------------------------------------------------------------ perkusja: (siła, ziarno) → dźwięk; też wyrównana do jednej głośności
def _plik(sc, folder=_V): return MI.wczytaj(os.path.join(folder, *sc.split("/")))[0]
def _utnij(x, dl, wyl=0.05): n = min(len(x), int(dl * R)); x = x[:n].copy(); m = min(n, int(wyl * R)); x[n - m:] *= np.linspace(1, 0, m)[:, None]; return x
def _st(x): return np.repeat(x[:, None], 2, 1) if x.ndim == 1 else x
def _z(L): return lambda s, z: L[z % len(L)]


def pstryk(s, z):  # pstryknięcie palcami: krótki, drewniany klik z małym pudłem
    t = np.arange(int(0.12 * R)) / R; r = np.random.default_rng(z % 4); b = r.standard_normal((len(t), 2)); return pasmo(b, 1300, 3000, 2) * np.exp(-t * 95)[:, None] + 0.35 * pasmo(b, 700, 1500, 2) * np.exp(-t * 55)[:, None]


def trybuny(s, z):  # jedno klaśnięcie wielu łap; lewa i prawa strona to inni kibice
    return np.stack([SYN.klaskanie([(0.06, 1)], 0.5, 34, 0.014, 100 + 2 * (z % 5) + i) for i in (0, 1)], 1)


def oklask(s, z): return _utnij(_plik(_SI + "Claps/Clap_rr%d.wav" % (z % 6 + 1)), 0.3)
def taiko(s, z): return gorny(_st(MF.taiko(66, 1.0, 0.6 + 0.4 * s, z % 6)) + 0.7 * _dl(_utnij(MI.zbior("olbrzym_m").graj(s, 0.9, rr=z), 0.9, 0.3), int(1.0 * R)), 45)
def taiko_s(s, z): return _st(MF.taiko(112, 0.55, 0.5 + 0.4 * s, z % 6)) + 0.6 * _dl(_utnij(MI.zbior("olbrzym").graj(s, 1.15, rr=z), 0.5, 0.2), int(0.55 * R))
def shime(s, z): return _utnij(MI.zbior("tenor_w").graj(0.3 + 0.6 * s, 1.55, rr=z), 0.2, 0.1)
def _dl(x, n): return np.pad(x, ((0, max(0, n - len(x))), (0, 0)))[:n]


PERK = dict(stopa=lambda s, z: _utnij(MI.zbior("stopa").graj(0.45 + 0.4 * s, 1.12, rr=z, poziomy=(1.0, 0.35)), 0.35, 0.15), kahon=lambda s, z: _utnij(_plik(_SM.replace(_SM, _SI) + "Cajon/Cajon_hit1_%s_rr%d.wav" % ("f" if s > 0.6 else "mp", z % 2 + 1)), 0.5, 0.2), kahon_w=lambda s, z: _utnij(_plik(_SI + "Cajon/Cajon_hit3_%s_rr%d.wav" % ("f" if s > 0.6 else "mp", z % 2 + 1)), 0.4, 0.15),
            werbel=lambda s, z: dolny(_utnij(MI.zbior("werbel").graj(0.3 + 0.45 * s, 1.0, rr=z, poziomy=(0.8, 0.6)), 0.35, 0.15), 7000), obrecz=lambda s, z: dolny(_utnij(MI.zbior("rimshot").graj(0.3 + 0.5 * s, 1.0, rr=z, poziomy=(0.6, 0.8)), 0.35, 0.15), 6500), hat=lambda s, z: dolny(_utnij(MI.zbior("hat").graj(0.3 + 0.5 * s, rr=z), 0.12, 0.06), 9000), hat_o=lambda s, z: _utnij(MI.zbior("hat_p").graj(0.3 + 0.4 * s, rr=z), 0.26, 0.12),
            klask=oklask, trybuny=trybuny, pstryk=pstryk, taiko=taiko, taiko_s=taiko_s, shime=shime, bebenek=lambda s, z: _st(MF.bebenek(310)), szejker=lambda s, z: dolny(_plik(_SI + "Shaker, Small/Mid_Shaker%s_%s_rr%d.wav" % (("Double", "HighFaster", "LowFaster")[1 if s < 0.5 else 0], "Down" if s >= 0.5 else "Up", z % 2 + 1)), 8000), kabasa=lambda s, z: _utnij(_plik(_SI + "Cabasa/Cabasa1_Rub_v%d_rr%d_Mid.wav" % (1 + (s > 0.6), z % 2 + 1)), 0.25),
            klocek=lambda s, z: _utnij(_plik(_SI + "Woodblock/wood_click_%s.wav" % ("mp" if s > 0.6 else "pp_rr%d" % (z % 3 + 1))), 0.25), klawes=lambda s, z: _utnij(_plik(_SI + "Claves/Claves2_Hit_v%d_rr1_Mid.wav" % (1 + (s > 0.6))), 0.25), ryba=lambda s, z: _utnij(_plik(_SI + "Slit Drum/LogDrumHi_MedM_v%d_rr1_Sum.wav" % (1 + int(2.9 * s))), 0.4), ryba_n=lambda s, z: _utnij(_plik(_SI + "Slit Drum/LogDrumLo_MedM_v%d_rr1_Sum.wav" % (1 + int(2.9 * s))), 0.4),
            bongo=lambda s, z: _utnij(_plik(_SM + "Bongos/BongoH_Hit1_v%d_rr%d_Mid.wav" % (1 + int(2.9 * s), z % 2 + 1)), 0.4), bongo_n=lambda s, z: _utnij(_plik(_SM + "Bongos/BongoL_Hit1_v%d_rr%d_Mid.wav" % (1 + int(2.9 * s), z % 2 + 1)), 0.45), konga=lambda s, z: _utnij(_plik(_SM + "Conga/Conga_HitN_v%d_rr%d_Sum.wav" % (1 + int(2.9 * s), z % 2 + 1)), 0.5), tamburyn=lambda s, z: dolny(_utnij(_plik(_SI + "Tambourine 1/Tamb1_Hit_v%d_rr1_Mid.wav" % (1 + (s > 0.6)), _VF), 0.22, 0.1), 8000),
            tom=lambda s, z: _utnij(MI.zbior("tom14").graj(0.35 + 0.5 * s, 1.05, rr=z), 0.6, 0.3), tom_n=lambda s, z: _utnij(MI.zbior("tom18").graj(0.35 + 0.5 * s, 1.1, rr=z), 0.7, 0.3))


@functools.lru_cache(2000)
def uderzenie(kto, s, z):  # → dźwięk i ile sekund wcześniej go puścić (szejker nabiera głosu przez 30 ms, więc bez tego gra spóźniony); brzegi zawsze wygładzone: dźwięk zaczęty od pełnej amplitudy strzela
    x = _st(PERK[kto](s, z)).copy(); a, b = int((0.0016 if "taiko" in kto else 0.0005) * R), int(0.003 * R); x[:a] *= (0.5 - 0.5 * np.cos(np.pi * np.arange(a) / a))[:, None]; x[-b:] *= np.linspace(1, 0, b)[:, None]
    e = np.sqrt(np.convolve((kwaga(x[:int(0.12 * R)]) ** 2).sum(1), np.ones(192) / 192, "same")); return (x * 10 ** ((CEL - glosno(x, 0.15)) / 20)).astype(np.float32), float(np.argmax(e > 0.5 * e.max())) / R


if __name__ == "__main__":
    def sr(x): w = np.abs(np.fft.rfft(x.mean(1), 1 << 17)) ** 2; f = np.fft.rfftfreq(1 << 17, 1 / R); return (w * f).sum() / w.sum(), 100 * w[(f > 2000) & (f < 5000)].sum() / w.sum(), 100 * w[f < 250].sum() / w.sum()
    print("%-11s %5s %8s %9s %7s %8s %8s %6s" % ("instrument", "nuta", "strój ct", "środek Hz", "2–5k %", "<250 %", "−20 dB s", "szczyt"))
    for k in INSTR:
        for n in dict(bas=(29, 34, 38), bas8=(29, 34, 41), pizz_w=(41, 50, 57), wiolonczele=(41, 53), rogi=(53, 60, 65), altowki=(57, 64), harfa=(53, 65, 77), marimba=(53, 65, 77), dzwonki=(77, 84, 89), shamisen=(57, 65, 74), ksylofon=(72, 84)).get(k, (62, 69, 77, 81)):
            x, p = dzwiek(k, n, 0.6, 0.7, 1); y = x.mean(1)[int((p + 0.05) * R):int((p + 0.45) * R)]; w = np.abs(np.fft.rfft(y * np.hanning(len(y)), 1 << 19)); f = 440 * 2 ** ((n - 69) / 12); a, b = int(f * 0.94 * (1 << 19) / R), int(f * 1.06 * (1 << 19) / R); i = a + np.argmax(w[a:b]); e = np.convolve((x ** 2).sum(1), np.ones(960) / 960, "same"); m = np.argmax(e); g = np.argmax(e[m:] < e[m] / 100) / R
            print("%-11s %5d %8.0f %9.0f %7.1f %8.1f %8.2f %6.2f" % (k, n, 1200 * math.log2(i * R / (1 << 19) / f), *sr(x), g, np.abs(x).max()))
    for k in PERK: x, _ = uderzenie(k, 0.8, 1); e = np.convolve((x ** 2).sum(1), np.ones(240) / 240, "same"); m = np.argmax(e); print("%-11s %5s %8s %9.0f %7.1f %8.1f %8.2f %6.2f" % (k, "", "", *sr(x), np.argmax(e[m:] < e[m] / 100) / R, np.abs(x).max()))
    zapisz_stroj()
