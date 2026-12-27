# -*- coding: utf-8 -*-
"""Instrumenty filmu anime: odtwarzacz zestawu brzmień SF2 (GeneralUser GS), prawdziwe nagrania instrumentów (biblioteki CC0), wzmacniacz gitarowy, pogłos sali. Używa tego muzyka.py i dzwiek.py.
Próba: PYTHONUTF8=1 python -B swiat/film_anime/muzyka_instrumenty.py  → sprawdza strojenie i wypisuje czas liczenia"""
import functools, json, math, os, re, struct, subprocess, warnings
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); ROB = os.path.join(KOR, "robocze", "film_anime")
os.environ.setdefault("NUMBA_CACHE_DIR", os.path.join(ROB, "biblioteki", "numba"))
import numpy as np  # noqa: E402
from numba import njit  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.signal import butter, fftconvolve, lfilter, resample_poly, sosfilt  # noqa: E402
R = 48000
SF = os.path.join(ROB, "brzmienia", "generaluser", "GeneralUser-GS.sf2")

# ------------------------------------------------------------------ czytanie SF2: nazwy pól według specyfikacji SoundFont 2.04
DOMYSLNE = {8: 13500, 21: -12000, 23: -12000, 25: -12000, 26: -12000, 27: -12000, 28: -12000, 30: -12000, 33: -12000, 34: -12000, 35: -12000, 36: -12000, 38: -12000, 43: (0, 127), 44: (0, 127), 46: -1, 47: -1, 56: 100, 58: -1}
TYLKO_INSTR = {0, 1, 2, 3, 4, 12, 45, 46, 47, 50, 54, 57, 58}


class Zestaw:
    def __init__(self, sciezka=SF):
        d = open(sciezka, "rb").read(); K = {}
        def czytaj(a, b):
            while a < b - 7:
                i, n = d[a:a + 4], struct.unpack("<I", d[a + 4:a + 8])[0]
                if i in (b"RIFF", b"LIST"): czytaj(a + 12, a + 8 + n)
                else: K[i] = (a + 8, n)
                a += 8 + n + (n & 1)
        czytaj(0, len(d)); self.probki = np.frombuffer(d, "<i2", K[b"smpl"][1] // 2, K[b"smpl"][0]).astype(np.float32) / 32768
        tab = lambda k, f: list(struct.iter_unpack(f, d[K[k][0]:K[k][0] + K[k][1] // struct.calcsize(f) * struct.calcsize(f)]))
        self.shdr = tab(b"shdr", "<20sIIIIIBbHH"); phdr, inst = tab(b"phdr", "<20sHHHIII"), tab(b"inst", "<20sH")
        def strefy(gl, bag, gen, mod, i0, i1):  # wspólna strefa + strefy właściwe
            wsp, wm, wyn = {}, [], []
            for j in range(i0, i1):
                g, m = {}, []
                for op, a in gen[bag[j][0]:bag[j + 1][0]]: g[op] = (a & 255, a >> 8) if op in (43, 44) else (a if op in (41, 53, 54, 57, 58, 46, 47) else a - 65536 if a > 32767 else a)
                for s, dst, a, s2, tr in mod[bag[j][1]:bag[j + 1][1]]: m.append((s, dst, a - 65536 if a > 32767 else a, s2))
                if j == i0 and gl not in g: wsp, wm = g, m
                elif gl in g: wyn.append(({**wsp, **g}, wm + m))
            return wyn
        pb, pg, pm, ib, ig, im = (tab(k, f) for k, f in ((b"pbag", "<HH"), (b"pgen", "<HH"), (b"pmod", "<HHHHH"), (b"ibag", "<HH"), (b"igen", "<HH"), (b"imod", "<HHHHH")))
        self.instr = [strefy(53, ib, ig, im, inst[i][1], inst[i + 1][1]) for i in range(len(inst) - 1)]
        self.presety = {(p[2], p[1]): strefy(41, pb, pg, pm, p[3], phdr[i + 1][3]) for i, p in enumerate(phdr[:-1])}

    @functools.lru_cache(None)
    def strefy(self, bank, prog, nuta, sila):  # → lista (generatory po złożeniu, nagłówek próbki)
        wyn = []
        for pg, pm in self.presety[(bank, prog)]:
            if not (pg.get(43, (0, 127))[0] <= nuta <= pg.get(43, (0, 127))[1] and pg.get(44, (0, 127))[0] <= sila <= pg.get(44, (0, 127))[1]): continue
            for g, m in self.instr[pg[41]]:
                if not (g.get(43, (0, 127))[0] <= nuta <= g.get(43, (0, 127))[1] and g.get(44, (0, 127))[0] <= sila <= g.get(44, (0, 127))[1]): continue
                w = {k: g.get(k, DOMYSLNE.get(k, 0)) for k in range(59)}
                for k, v in pg.items():
                    if k not in TYLKO_INSTR and k not in (41, 43, 44): w[k] = w[k] + v
                mody = {(0x0102, 8, 0): -2400.0} if not any(s & 127 == 2 and dst == 8 for s, dst, _, _ in m) else {}
                for zr in (m, pm):
                    for s, dst, a, s2 in zr: mody[(s, dst, s2)] = mody.get((s, dst, s2), 0) + a if zr is pm else a
                for (s, dst, s2), a in mody.items():
                    if dst < 59 and dst not in (43, 44) and dst != 48: w[dst] = w[dst] + a * zrodlo(s, nuta, sila) * (zrodlo(s2, nuta, sila) if s2 else 1.0)
                wyn.append((w, self.shdr[g[53]]))
        return wyn


def zrodlo(s, nuta, sila):  # wartość źródła modulatora 0…1 albo −1…1; kontrolery stoją w zerze (poza głośnością i wyrazem)
    i, cc, odw, dwu, typ = s & 127, s & 128, s & 256, s & 512, s >> 10
    v = {7: 127, 11: 127, 10: 64}.get(i, 0) if cc else {0: 127, 2: sila, 3: nuta}.get(i, 0)
    x = v / 127.0
    if odw: x = 1 - x
    if typ == 1: x = 1.0 if x >= 1 else min(1.0, -20 / 96 * math.log10(max(1e-9, (1 - x) ** 2)))
    elif typ == 2: x = 0.0 if x <= 0 else max(0.0, 1 + 20 / 96 * math.log10(x * x))
    elif typ == 3: x = float(x >= 0.5)
    return 2 * x - 1 if dwu else x


@njit(cache=True, fastmath=True)
def _graj(pr, a0, a1, p0, p1, petla, krok, n, n_wyl, env, f0, q, ewd_f, eb_f, mod, wib_c, wib_f, wib_d, mlo_c, mlo_f, mlo_d, mlo_v, mlo_ff, ton, wy):
    # env: opóźnienie, narastanie, trzymanie, opadanie (na 100 dB), poziom w dB, wybrzmienie; mod: to samo dla filtra i tonu; ton: krzywa w centach co 64 próbki
    x = float(a0); z1 = z2 = u1 = u2 = 0.0; b0 = b1 = b2 = c1 = c2 = 0.0; glo = 0.0; mg = 0.0; ost = 1.0; filtr = f0 < 13400 or ewd_f != 0 or mlo_ff != 0; ink = krok; mwyl = 0.0
    d, a, h, o, s, r = env; md, ma, mh, mo, ms, mr = mod
    k = 0
    for i in range(n):
        if i % 64 == 0:
            t = i / 48000.0
            if i < n_wyl:
                if t < md: mg = 0.0
                elif t < md + ma: mg = (t - md) / ma
                elif t < md + ma + mh: mg = 1.0
                else: mg = max(1 - ms, 1.0 - (t - md - ma - mh) / mo) if mo > 0 else 1 - ms
                mwyl = mg
            else: mg = max(0.0, mwyl - (i - n_wyl) / 48000.0 / mr)
            wib = math.sin(2 * math.pi * wib_f * (t - wib_d)) if t > wib_d else 0.0
            ml = math.sin(2 * math.pi * mlo_f * (t - mlo_d)) if t > mlo_d else 0.0
            c = ton[min(k, len(ton) - 1)] + wib_c * wib + mlo_c * ml + eb_f * mg; k += 1
            ink = krok * 2.0 ** (c / 1200.0)
            if filtr:
                fc = min(20000.0, 8.176 * 2.0 ** ((f0 + ewd_f * mg + mlo_ff * ml) / 1200.0)); w = 2 * math.pi * fc / 48000.0; al = math.sin(w) / (2 * q); cs = math.cos(w); n0 = 1 + al
                b0 = (1 - cs) / 2 / n0; b1 = (1 - cs) / n0; b2 = b0; c1 = -2 * cs / n0; c2 = (1 - al) / n0
            ost = 10.0 ** (mlo_v * ml / 200.0)
        t = i / 48000.0
        if i < n_wyl:
            if t < d: g = 0.0
            elif t < d + a: g = (t - d) / a
            elif t < d + a + h: g = 1.0
            else:
                db = (t - d - a - h) / o * 100.0 if o > 0 else 1000.0
                g = 10.0 ** (-min(db, s) / 20.0)
            glo = g
        else:
            g = glo * 10.0 ** (-((i - n_wyl) / 48000.0 / r * 100.0) / 20.0)
            if g < 1e-5: return i
        j = int(x); u = x - j
        if petla:
            dl = p1 - p0
            if x >= p1: x -= dl; j = int(x); u = x - j
            j0 = j - 1 if j - 1 >= a0 else a0; j2 = j + 1 if j + 1 < p1 else j + 1 - dl; j3 = j + 2 if j + 2 < p1 else j + 2 - dl
        else:
            if j >= a1 - 3: return i
            j0 = max(a0, j - 1); j2 = j + 1; j3 = j + 2
        y0, y1, y2, y3 = pr[j0], pr[j], pr[j2], pr[j3]
        v = y1 + 0.5 * u * (y2 - y0 + u * (2 * y0 - 5 * y1 + 4 * y2 - y3 + u * (3 * (y1 - y2) + y3 - y0)))
        if filtr:
            w_ = b0 * v + b1 * z1 + b2 * z2 - c1 * u1 - c2 * u2; z2 = z1; z1 = v; u2 = u1; u1 = w_; v = w_  # pamięta wejście i wyjście, więc skok filtra nie daje trzasku
        wy[i] += v * g * ost
        x += ink
    return n


_ZEST = {}


def zestaw(p=SF):
    if p not in _ZEST: _ZEST[p] = Zestaw(p)
    return _ZEST[p]


cz = lambda tc: 0.0 if tc <= -12000 else 2 ** (tc / 1200)  # „timecents” → sekundy


def nuta(bank, prog, n, dl, sila=100, ton=None, wyl=None, atak=None, sf=SF, filtr=0, wibr=None):
    """jeden dźwięk instrumentu → stereo; n: nuta MIDI (może być ułamkowa), dl: sekundy trzymania, sila 1–127, ton: krzywa odchylenia w centach co 64 próbki albo funkcja czasu, wyl: wybrzmienie w s, atak: narastanie w s, filtr: przesunięcie jasności w centach, wibr: (centy, Hz, opóźnienie s)"""
    Z = zestaw(sf); k = int(round(n)); odch = (n - k) * 100; N = int(R * (dl + 6.0)); L = np.zeros((N, 2)); ost = 0
    if callable(ton): ton = np.array([ton(i * 64 / R) for i in range(N // 64 + 1)], float)
    ton = np.zeros(1) if ton is None else np.asarray(ton, float)
    for w, s in Z.strefy(bank, prog, k, int(sila)):
        _, st, en, lp0, lp1, sr, kor, kp, _, typ = s; st, en = st + int(w[0]) + 32768 * int(w[4]), en + int(w[1]) + 32768 * int(w[12]); lp0, lp1 = lp0 + int(w[2]) + 32768 * int(w[45]), lp1 + int(w[3]) + 32768 * int(w[50])
        bazowa = w[58] if 0 <= w[58] <= 127 else kor; ks = w[46] if 0 <= w[46] <= 127 else k
        centy = (ks - bazowa) * w[56] + w[51] * 100 + w[52] + kp + odch
        env = (cz(w[33]), max(0.0008, cz(w[34]) if atak is None else atak), cz(w[35] + w[39] * (60 - k)), max(0.001, cz(w[36] + w[40] * (60 - k))), min(max(0, w[37] / 10), 144), max(0.006, cz(w[38]) if wyl is None else wyl))
        mod = (cz(w[25]), max(0.0005, cz(w[26])), cz(w[27] + w[31] * (60 - k)), max(0.001, cz(w[28] + w[32] * (60 - k))), min(1.0, max(0.0, w[29] / 1000)), max(0.006, cz(w[30])))
        wy = np.zeros(N); q = 10 ** (min(max(w[9] / 10 - 3.01, -3), 40) / 20)
        wb = (w[6], 8.176 * 2 ** (w[24] / 1200), cz(w[23])) if wibr is None else wibr
        i = _graj(Z.probki, st, en, lp0, lp1, int(w[54]) & 1 == 1, sr / R * 2 ** (centy / 1200), N, int(dl * R), env, float(w[8] + filtr), max(q, 0.5), float(w[11]), float(w[7]), mod, float(wb[0]), float(wb[1]), float(wb[2]), float(w[5]), 8.176 * 2 ** (w[22] / 1200), cz(w[21]), float(w[13]), float(w[10]), ton, wy)
        g = 10 ** (-(w[48] * 0.4 / 10) / 20) * (sila / 127) ** 1.6; p = min(1, max(-1, w[17] / 500)); kat = (p + 1) * math.pi / 4
        L[:, 0] += wy * g * math.cos(kat) * 1.414; L[:, 1] += wy * g * math.sin(kat) * 1.414; ost = max(ost, i)
    return L[:max(ost, 1)]


# ------------------------------------------------------------------ pogłos: sala liczona z szumu, gęstniejące odbicia i gaśnięcie zależne od wysokości
@functools.lru_cache(None)
def sala(rt=1.8, pred=0.018, jasno=5200, ziarno=5):
    n = int((rt * 1.15 + pred) * R); r = np.random.default_rng(ziarno); t = np.arange(n) / R; wy = np.zeros((n, 2))
    for lo, hi, m in ((60, 250, 1.12), (250, 1000, 1.0), (1000, 3000, 0.78), (3000, 9000, 0.48)):
        b = sosfilt(butter(2, [lo, hi], "band", fs=R, output="sos"), r.standard_normal((n, 2)), axis=0) * np.exp(-6.9 * t / (rt * m))[:, None]
        wy += b * (1.0 if hi < jasno else 0.6)
    wy *= np.minimum(1, t / 0.03)[:, None] ** 0.7; p = int(pred * R); wy = np.concatenate([np.zeros((p, 2)), wy])[:n]
    for _ in range(14):  # wczesne odbicia
        i = int((pred + r.uniform(0.004, 0.07)) * R); wy[i] += r.uniform(-1, 1, 2) * 6 * math.exp(-i / R * 18)
    return wy / np.sqrt((wy ** 2).sum(0))


def polka(x, hz, db):  # podnosi wszystko powyżej hz o db (łagodna półka)
    A = 10 ** (db / 40); w = 2 * math.pi * hz / R; c, al = math.cos(w), math.sin(w) / 2 * math.sqrt(2); q = 2 * math.sqrt(A) * al
    b = [A * ((A + 1) + (A - 1) * c + q), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - q)]; a = [(A + 1) - (A - 1) * c + q, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - q]; return lfilter(np.array(b) / a[0], np.array(a) / a[0], x, axis=0)


def garb(x, hz, db, q=0.7):  # podnosi albo ścina okolicę hz
    A = 10 ** (db / 40); w = 2 * math.pi * hz / R; al = math.sin(w) / 2 / q; c = math.cos(w); a0 = 1 + al / A; return lfilter(np.array([1 + al * A, -2 * c, 1 - al * A]) / a0, np.array([a0, -2 * c, 1 - al / A]) / a0, x, axis=0)


def iskra(x, ile):  # jak dawne „excitery”: z pasma 2,5–7 kHz robi nowe składowe powyżej 5,5 kHz, więc blask idzie za muzyką, a nie za szumem nagrań
    h = sosfilt(butter(2, [2500, 7000], "band", fs=R, output="sos"), x, axis=0); e = np.sqrt(np.maximum(lfilter([0.002], [1, -0.998], (h ** 2).mean(1)), 1e-12))[:, None]; d = np.tanh(2.2 * h / e) * e
    return x + ile * sosfilt(butter(3, [5500, 15000], "band", fs=R, output="sos"), d, axis=0)


def poglos(a, ile, rt=1.8, **k):
    h = sala(rt, **k); return np.stack([fftconvolve(a[:, i], h[:, i])[:len(a)] for i in (0, 1)], 1) * ile


# ------------------------------------------------------------------ prawdziwe nagrania instrumentów (biblioteki CC0 w brzmienia/): ton każdej próbki mierzony, nie czytany z nazwy
BRZ = os.path.join(ROB, "brzmienia"); _AN = os.path.join(BRZ, "analiza.json"); _ANALIZA = json.load(open(_AN, encoding="utf-8")) if os.path.exists(_AN) else {}
PC = dict(c=0, d=2, e=4, f=5, g=7, a=9, b=11)


@functools.lru_cache(400)
def wczytaj(sc):  # plik → stereo 48 kHz, bez ciszy na początku
    if sc.endswith(".flac"):
        x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", sc, "-f", "f32le", "-ac", "2", "-ar", str(R), "-"], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL, check=True).stdout, "<f4").reshape(-1, 2).astype(np.float64)
    else:
        with warnings.catch_warnings():
            warnings.simplefilter("ignore"); r, x = wavfile.read(sc)
        x = x.astype(np.float64) / (np.iinfo(x.dtype).max if x.dtype.kind == "i" else 1); x = np.repeat(x[:, None], 2, 1) if x.ndim == 1 else x[:, :2]
        if r != R: g = math.gcd(r, R); x = resample_poly(x, R // g, r // g)
    e = np.abs(x).max(1); m = e.max() + 1e-12; k = int(np.argmax(e > 0.02 * m)); return x[max(0, k - 48):] / m, float(m)


def ton_probki(sc, klasa):  # wysokość w nutach MIDI: klasa z nazwy (0–11), oktawa i odstrojenie z widma
    k = os.path.relpath(sc, BRZ).replace(os.sep, "/")
    if k not in _ANALIZA:
        x = wczytaj(sc)[0].sum(1); a = int(0.12 * R); y = x[a:a + int(0.9 * R)]; y = y if len(y) > 9000 else x[:int(0.9 * R)]; n = 1 << 18; w = np.abs(np.fft.rfft(y * np.hanning(len(y)), n)); w /= w.max(); df = R / n; naj = (-1, 0)
        for okt in range(1, 9):
            for c in range(-70, 71, 5):
                f0 = 440 * 2 ** ((klasa + 12 * okt - 69 + c / 100) / 12)
                if f0 > 5000: continue
                h = np.arange(1, 11) * f0; h = h[h < 12000]; v = sum(w[max(0, int(q / df) - 2):int(q / df) + 3].max() ** 0.5 * 0.86 ** i for i, q in enumerate(h)) - 0.55 * sum(w[max(0, int(q / df) - 2):int(q / df) + 3].max() ** 0.5 * 0.86 ** i for i, q in enumerate(h - f0 / 2))
                if v > naj[0]: naj = (v, klasa + 12 * okt + c / 100)
        _ANALIZA[k] = round(naj[1], 3)
    return _ANALIZA[k]


def zapisz_analize():
    json.dump(_ANALIZA, open(_AN, "w", encoding="utf-8"), indent=0, sort_keys=True)


class Probki:
    """folder, wyrażenie z grupami n (nuta), v (warstwa siły, opcjonalnie), rr (powtórka, opcjonalnie); warstwy: kolejność od cichej do głośnej"""
    def __init__(s, folder, wzor, warstwy=None, przes=0.0):
        s.L = []; s.przes = przes; s.fold = os.path.join(BRZ, folder); w = re.compile(wzor); s.war = warstwy; s.i = 0
        for f in sorted(os.listdir(s.fold)):
            m = w.fullmatch(f)
            if m:
                g = m.groupdict(); n = g["n"].lower(); s.L.append(((PC[n[0]] + (n[1:2] in "#s") * (len(n) > 1) - (n[1:2] == "b") * (len(n) > 1)) % 12, g.get("v") or "", int(g.get("rr") or 1), os.path.join(s.fold, f)))
        assert s.L, folder
        s.war = warstwy or sorted({x[1] for x in s.L}); s.L = [(ton_probki(x[3], x[0]), s.war.index(x[1]), x[2], x[3]) for x in s.L if x[1] in s.war]

    def wez(s, n, sila=1.0, rr=None):  # najbliższa próbka: najpierw wysokość, potem warstwa, potem inna powtórka niż ostatnio
        w = min(len(s.war) - 1, int(sila * len(s.war) * 0.9999)); s.i += 1; r = s.i if rr is None else rr
        d = min(abs(x[0] - n) + 1.5 * abs(x[1] - w) for x in s.L); K = [x for x in s.L if abs(x[0] - n) + 1.5 * abs(x[1] - w) < d + 0.8]; return K[r % len(K)]

    def graj(s, n, dl, sila=1.0, od=0.0, atak=0.004, wyl=0.12, ton=None, rr=None, stroj=True):  # od: ile sekund próbki pominąć (szybszy początek)
        t0, _, _, sc = s.wez(n, sila, rr); x = wczytaj(sc)[0]; N = int((dl + wyl) * R); k = 2 ** ((n - t0 + s.przes) / 12); t = np.zeros(N // 64 + 2) if ton is None else np.array([ton(i * 64 / R) for i in range(N // 64 + 2)], float)
        y = _przesun(x, od * R, k, N, t); n1, n2 = max(1, int(atak * R)), int(dl * R); y[:n1] *= np.linspace(0, 1, n1)[:len(y), None]
        if len(y) > n2: y[n2:] *= np.exp(-np.arange(len(y) - n2) / (wyl * R / 5))[:, None]
        return y

    def nuta(s, n, dl, sila=1.0, szybko=0.05, wyl=0.12, ton=None, rr=None):  # → dźwięk i ile sekund przed uderzeniem trzeba go zacząć: długie narastanie smyczków i rogów jest skrócone do „szybko”
        t0, _, _, sc = s.wez(n, sila, rr); k = 2 ** ((n - t0) / 12); a = narasta_do(sc); od = max(0.0, a - szybko * k); przed = min(a / k, szybko); s.i -= rr is None
        return s.graj(n, dl + przed, sila, od=od, atak=0.0015 if od == 0 else min(0.02, szybko * 0.6), wyl=wyl, ton=ton, rr=rr), przed


@functools.lru_cache(None)
def narasta_do(sc):  # po ilu sekundach próbka dochodzi do połowy głośności
    x = wczytaj(sc)[0].mean(1)[:int(0.8 * R)]; e = np.sqrt(np.convolve(x ** 2, np.ones(240) / 240, "same")); return float(np.argmax(e > 0.5 * e[:int(0.35 * R)].max())) / R


def kwaga(x):  # filtr K z ITU-R BS.1770: tak głośność słyszy ucho
    x = lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, 0.73248077421585], x, axis=0); return lfilter([1, -2, 1], [1, -1.99004745483398, 0.99007225036621], x, axis=0)


@njit(cache=True, fastmath=True)
def _przesun(x, start, krok, n, ton):
    y = np.zeros((n, 2)); p = start
    for i in range(n):
        j = int(p); u = p - j
        if j + 2 >= len(x): return y[:i]
        for c in (0, 1):
            y0, y1, y2, y3 = x[max(0, j - 1), c], x[j, c], x[j + 1, c], x[j + 2, c]
            y[i, c] = y1 + 0.5 * u * (y2 - y0 + u * (2 * y0 - 5 * y1 + 4 * y2 - y3 + u * (3 * (y1 - y2) + y3 - y0)))
        k = i // 64; q = (i % 64) / 64.0; p += krok * 2.0 ** ((ton[k] * (1 - q) + ton[k + 1] * q) / 1200.0)
    return y


class Uderzenia:  # bębny i talerze: pliki wybierane siłą i powtórką; wzor: grupa v = siła (liczba albo nazwa z warstw), rr = powtórka
    def __init__(s, foldery, wzor, warstwy=None):
        s.F = [os.path.join(BRZ, f) for f in ([foldery] if isinstance(foldery, str) else foldery)]; w = re.compile(wzor); L = [(m.groupdict().get("v") or "", int(m.groupdict().get("rr") or 1), f) for f in sorted(os.listdir(s.F[0])) for m in [w.fullmatch(f)] if m]; assert L, foldery
        s.war = warstwy or sorted({x[0] for x in L}, key=lambda v: (len(v), v)); s.L = [[x[2] for x in L if x[0] == v] for v in s.war]; s.i = 0

    def graj(s, sila=1.0, tempo=1.0, dl=None, poziomy=None, rr=None, wyl=0.05):  # kilka mikrofonów naraz (foldery) z poziomami
        k = min(len(s.L) - 1, int(sila * len(s.L) * 0.9999)); s.i += 1; f = s.L[k][(s.i if rr is None else rr) % len(s.L[k])]; wy = None
        for j, F in enumerate(s.F):
            x, m = wczytaj(os.path.join(F, f)); g = 1 if poziomy is None else poziomy[j]; x = x * g
            if wy is None: wy = x
            else: n = max(len(wy), len(x)); wy = np.pad(wy, ((0, n - len(wy)), (0, 0))) + np.pad(x, ((0, n - len(x)), (0, 0)))
        if tempo != 1: wy = _przesun(wy, 0.0, tempo, int(len(wy) / tempo), np.zeros(int(len(wy) / tempo) // 64 + 2))
        if dl: n = int(dl * R); wy = wy[:n + int(wyl * R)].copy(); wy[n:] *= np.linspace(1, 0, len(wy) - n)[:, None] if len(wy) > n else 1
        return wy


_BEB, _VSCO, _VC = "bebny/Samples/", "vsco/", "vcsl/"
_S = r"_(?P<n>[A-G]#?)\d_v(?P<v>\d)"
ZBIORY = dict(  # nazwa → jak ją zbudować (dopiero, gdy ktoś jej użyje)
    gitara=lambda: Probki("gitary/Samples/black/ord", r"twang_(?P<n>[a-g]b?)\d_f_rr(?P<rr>\d)\.wav"), gitara2=lambda: Probki("gitary/Samples/green/ord", r"twang_(?P<n>[a-g]b?)\d_f_rr(?P<rr>\d)\.wav"),
    tlumik=lambda: Probki("gitary/Samples/black/stac", r"staccato_(?P<n>[a-g]b?)\d_rr(?P<rr>\d)\.wav"), tlumik2=lambda: Probki("gitary/Samples/green/stac", r"staccato_(?P<n>[a-g]b?)\d_rr(?P<rr>\d)\.wav"),
    bas=lambda: Probki("basy/Samples/darkblack/reg", r"darkblack_(?P<n>[a-g]b?)\d_f_rr(?P<rr>\d)\.wav"),
    banjo=lambda: Probki("ganjo/Common", r"Banjo_Common - (?P<n>[A-G]#?)\d(?:_(?P<rr>\d+))?\.wav"), dan=lambda: Probki(_VC + "Chordophones/Zithers/Dan Tranh/Normal", r"(?P<n>[A-G]#?)\d_(?P<v>mf|f|ff)_(?P<rr>\d)\.wav", ["mf", "f", "ff"]),
    steinway=lambda: Probki(_VC + "Chordophones/Zithers/Grand Piano, Steinway B/Sus", r"JHPiano_Sus_Close_(?P<n>[A-G]#?)\d_vl(?P<v>\d)_rr1\.wav"),
    skrzypce=lambda: Probki(_VSCO + "Strings/Violin Section/susVib", r"VlnEns_susVib" + _S + r"\.wav"), skrzypce_s=lambda: Probki(_VSCO + "Strings/Violin Section/Spic", r"VlnEns_Spic" + _S + r"_rr(?P<rr>\d)\.wav"), pizz=lambda: Probki(_VSCO + "Strings/Violin Section/Pizz", r"VlnEns_Pizz" + _S + r"_rr(?P<rr>\d)\.wav"), tremolo=lambda: Probki(_VSCO + "Strings/Violin Section/Trem", r"VlnEns_Trem" + _S + r"\.wav"),
    altowki=lambda: Probki(_VSCO + "Strings/Viola Section/susvib", r"ViolaEns_susvib" + _S + r"_1\.wav"), altowki_s=lambda: Probki(_VSCO + "Strings/Viola Section/spic", r"Violas_spic" + _S + r"_rr(?P<rr>\d)\.wav"),
    wiolonczele=lambda: Probki(_VSCO + "Strings/Cello Section/susvib", r"susvib" + _S + r"_1\.wav"), wiolonczele_s=lambda: Probki(_VSCO + "Strings/Cello Section/spic", r"spic" + _S + r"_RR(?P<rr>\d)\.wav"), wiolonczele_p=lambda: Probki(_VSCO + "Strings/Cello Section/pizzT", r"pizzT" + _S + r"_RR(?P<rr>\d)\.wav"),
    solo=lambda: Probki(_VSCO + "Strings/Solo Violin/Arco Vib", r"LLVln_ArcoVib_(?P<n>[A-G])\d_(?P<v>[pf])\.wav", ["p", "f"]), harfa=lambda: Probki(_VSCO + "Strings/Harp", r"KSHarp_(?P<n>[A-G])\d_.*\.wav"),
    rogi=lambda: Probki(_VSCO + "Brass/F Horn/sus", r"MOHorn_sus" + _S + r"_1\.wav", ["1", "2", "3"]), rogi_s=lambda: Probki(_VSCO + "Brass/F Horn/stac", r"MOHorn_stac" + _S + r"_rr(?P<rr>\d)\.wav"), puzony=lambda: Probki(_VSCO + "Brass/Tenor Trombone/sus", r"tenortbn_sus" + _S + r"_1\.wav"), puzony_s=lambda: Probki(_VSCO + "Brass/Tenor Trombone/stac", r"tenortbn_stac" + _S + r"_rr(?P<rr>\d)\.wav"),
    trabki=lambda: Probki(_VSCO + "Brass/Trumpet/susvib", r"Sum_SHTrumpet_susvib" + _S + r"_rr(?P<rr>\d)\.wav"), trabki_s=lambda: Probki(_VSCO + "Brass/Trumpet/stac", r"Sum_SHTrumpet_stac" + _S + r"_rr(?P<rr>\d)\.wav"), tuba=lambda: Probki(_VSCO + "Brass/Tuba/sus", r"Tuba3_sus" + _S + r"_rr1_Mid\.wav"), tuba_s=lambda: Probki(_VSCO + "Brass/Tuba/stac", r"Tuba3_stac" + _S + r"_rr(?P<rr>\d)_Sum\.wav"),
    flet=lambda: Probki(_VSCO + "Woodwinds/Flute/expvib", r"LDFlute_expvib" + _S + r"_(?P<rr>\d)\.wav"), flet_s=lambda: Probki(_VSCO + "Woodwinds/Flute/susvib", r"LDFlute_susvib" + _S + r"_(?P<rr>\d)\.wav"), fagot=lambda: Probki(_VSCO + "Woodwinds/Bassoon/stac", r"PSBassoon" + _S + r"_rr(?P<rr>\d)\.wav"),
    glock=lambda: Probki(_VC + "Idiophones/Struck Idiophones/Glockenspiel", r"glock_medium_(?P<n>[A-G]#?)\d_.*\.wav"),
    stopa=lambda: Uderzenia([_BEB + "kick_24/kick/kick", _BEB + "kick_24/kick/oh"], r"k_vl(?P<v>\d+)_rr(?P<rr>\d)\.flac"), werbel=lambda: Uderzenia([_BEB + "snare_14/center/top", _BEB + "snare_14/center/oh"], r"sn_center_vl(?P<v>\d+)_rr(?P<rr>\d)\.flac"), rimshot=lambda: Uderzenia([_BEB + "snare_14/rimshot/top", _BEB + "snare_14/rimshot/oh"], r"sn_rims_vl(?P<v>\d+)_rr(?P<rr>\d)\.flac"),
    crash=lambda: Uderzenia(_BEB + "crash_17/cr/oh", r"cr_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"), china=lambda: Uderzenia(_BEB + "china_18/cn/oh", r"cn_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"), hat=lambda: Uderzenia(_BEB + "hihat_14/cl/oh", r"ht_cl_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"), hat_o=lambda: Uderzenia(_BEB + "hihat_14/open/oh", r"ht_open_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"), hat_p=lambda: Uderzenia(_BEB + "hihat_14/qo/oh", r"ht_qo_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"), dzwonek_ride=lambda: Uderzenia(_BEB + "ride_22/bl/oh", r"rd_bl_vl(?P<v>\d)_rr(?P<rr>\d)\.flac"),
    **{"tom%d" % k: (lambda k=k: Uderzenia([_BEB + "tom_%d/center/cl" % k, _BEB + "tom_%d/center/oh" % k], r"t%d_vl(?P<v>\d)_rr(?P<rr>\d)\.flac" % k)) for k in (14, 15, 18, 22)},
    wielki=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/bass", r"bdrum3?_(?P<v>mp|f|ff|fff)_(?P<rr>\d)\.wav", ["mp", "f", "ff", "fff"]), kotly=lambda: Uderzenia(_VSCO + "Percussion/Timpani", r"Timpani1_Hit_v(?P<v>\d)_rr(?P<rr>\d)_Sum\.wav"), olbrzym=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/other/ethnic/giant/sticks", r"EthnicLargeSticks_hit_(?P<v>mf|f|fff)_(?P<rr>\d)\.wav", ["mf", "f", "fff"]), olbrzym_m=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/other/ethnic/giant/mallet", r"EthnicLargeMallet_hit_(?P<v>mf|f|ff)_(?P<rr>\d)\.wav", ["mf", "f", "ff"]), rant=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/other/ethnic/giant", r"EthnicLargeStick_rimshot_(?P<rr>\d)\.wav"),
    tenor=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/tenor/tenor_lower", r"tenor_(?P<v>f|ff|fff)_(?P<rr>\d)\.wav", ["f", "ff", "fff"]), tenor_w=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/drums/tenor/tenor_higher", r"tenorH_(?P<v>f|ff|fff)_(?P<rr>\d)\.wav", ["f", "ff", "fff"]),
    talerze=lambda: Uderzenia(_VSCO + "VSCO 1 Percussion/varMetal/Cymbals/clash", r"crash_hit_(?P<v>mp|ff|fff)_loose(?:_(?P<rr>\d))?\.wav", ["mp", "ff", "fff"]))


@functools.lru_cache(None)
def zbior(n):
    return ZBIORY[n]()


def plik(sciezka, dl=None, od=0.0, tempo=1.0, wspak=False, wyl=0.05):  # pojedyncze nagranie z brzmienia/ (talerz narastający, dzwonki, klapsy)
    x = wczytaj(os.path.join(BRZ, sciezka))[0]; x = x[int(od * R):]
    if tempo != 1: x = _przesun(x, 0.0, tempo, int(len(x) / tempo), np.zeros(int(len(x) / tempo) // 64 + 2))
    if dl: n = int(dl * R); x = x[:n].copy(); m = min(len(x), int(wyl * R)); x[-m:] *= np.linspace(1, 0, m)[:, None]
    return x[::-1].copy() if wspak else x


# ------------------------------------------------------------------ wzmacniacz gitarowy: dwa stopnie przesteru (liczone ×4) i kolumna 4 × 12
def _min_faza(f, db, n=2048):  # z krzywej głośności (Hz, dB) → krótki filtr bez opóźnienia
    N_ = n * 8; q = np.fft.rfftfreq(N_, 1 / R); H = np.interp(np.log(np.maximum(q, 10)), np.log(f), db) * math.log(10) / 20; c = np.fft.irfft(H, N_); c[1:N_ // 2] *= 2; c[N_ // 2 + 1:] = 0
    return np.fft.irfft(np.exp(np.fft.rfft(c)), N_)[:n] * np.hanning(2 * n)[n:]


KOLUMNA = _min_faza([10, 60, 85, 120, 200, 400, 700, 1000, 1500, 2200, 3000, 3900, 4600, 5400, 7000, 10000, 24000], [-60, -22, -3, 3, 1, -4, -3, -1, 1, 4, 5.5, 4.5, 1, -8, -24, -44, -80])


def wzmacniacz(x, wzm=30.0, jasno=0.0):  # x mono; wzm: ile przesteru
    x = sosfilt(butter(2, 110, "high", fs=R, output="sos"), x); x = x + 1.6 * sosfilt(butter(1, [600, 1600], "band", fs=R, output="sos"), x); y = resample_poly(x, 4, 1) * wzm
    y = np.tanh(y + 0.12) - math.tanh(0.12); s = butter(1, [70, 7500], "band", fs=4 * R, output="sos"); y = sosfilt(s, y); y = np.tanh(3.2 * y - 0.15) + 0.149; y = resample_poly(y, 1, 4)
    y = fftconvolve(y, KOLUMNA)[:len(x)]
    if jasno: y += jasno * sosfilt(butter(2, [2500, 5000], "band", fs=R, output="sos"), y)
    return y / 3.0


if __name__ == "__main__":
    import time
    t = time.time(); a = nuta(0, 73, 69, 1.0, 100); print("pierwszy %.2f s" % (time.time() - t))
    for b, p, naz in ((0, 73, "flet"), (0, 0, "pianino"), (0, 106, "shamisen"), (0, 107, "koto"), (0, 77, "shakuhachi"), (0, 48, "smyczki"), (0, 58, "tuba"), (0, 45, "pizzicato"), (0, 52, "chór")):
        t = time.time(); a = nuta(b, p, 69, 1.0, 100)[int(0.1 * R):int(0.9 * R)].sum(1); w = np.abs(np.fft.rfft(a * np.hanning(len(a)), 1 << 19)); f = np.fft.rfftfreq(1 << 19, 1 / R); m = (f > 420) & (f < 460); fp = f[m][np.argmax(w[m])]
        print("%-10s 440 Hz → %.1f Hz (%+.0f centów), %.0f ms, szczyt %.2f" % (naz, fp, 1200 * math.log2(fp / 440), 1000 * (time.time() - t), np.abs(a).max()))
