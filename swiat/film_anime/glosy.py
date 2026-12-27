# -*- coding: utf-8 -*-
"""Głosy filmu anime (japońskie). Aktorów „gra” Irodori-TTS v5 Small (MIT), działa na tym komputerze; tutaj każdy dostaje jeszcze charakter: wysokość, wielkość gardła, chrypę, tempo.
PYTHONUTF8=1 python -B swiat/film_anime/glosy.py                    → z wybranych podejść składa robocze/film_anime/dzwiek/glosy_surowe.npy (czyta je dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/glosy.py czasy              → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się dzioby i szczęki w gotowych klatkach
PYTHONUTF8=1 python -B swiat/film_anime/glosy.py generuj [folder …] → brakujące podejścia do robocze/film_anime/glosy_podejscia/
PYTHONUTF8=1 python -B swiat/film_anime/glosy.py sprawdz [plik.wav] → Whisper odczytuje, co słychać (w samych głosach albo w miksie), i porównuje z „jp” ze scenariusza
Pobrane do robocze/film_anime/: modele/irodori_onnx (withgumi/Irodori-TTS-v5-Small-MF-ONNX-int8, MIT), modele/whisper (onnx-community/whisper-large-v3-turbo, q4, MIT), biblioteki/irodori_dodatki (tokenizers, Apache 2.0)"""
import json, math, os, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, fftconvolve, resample_poly, sosfilt, sosfiltfilt
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
ROB = OD.POBRANE; POD = os.path.join(OD.DOM, "glosy_podejscia"); WY = os.path.join(OD.DOM, "dzwiek")
R, KL = 48000, S.KL
N = S.N * R // KL
P = lambda f: int(round(f / KL * R))


# ------------------------------------------------------------------ PSOLA: osobno tempo, wysokość i „wielkość gardła” (formanty)
def wysokosc(x, fmin=65, fmax=620, krok=0.005):  # → tablica Hz co 5 ms (0 = bezdźwięczne): autokorelacja z wygładzaniem ścieżki
    y = sosfiltfilt(butter(2, [50, 1200], "band", fs=R, output="sos"), x)[::4]; r = R // 4; n = int(0.045 * r); h = int(krok * r); a, b = int(r / fmax), int(r / fmin); W = np.hanning(n); T = []
    for i in range(0, max(1, len(y) - n), h):
        s = y[i:i + n] * W; e = (s ** 2).sum() + 1e-12; c = np.fft.irfft(np.abs(np.fft.rfft(s, 2 * n)) ** 2)[:n]; o = np.fft.irfft(np.abs(np.fft.rfft(W, 2 * n)) ** 2)[:n]; c = c / e * (o[0] / np.maximum(o, 0.05 * o[0])); T.append(c[a:min(b, n - 1)])
    T = np.array(T); k = T.shape[1]; lag = np.arange(a, a + k); koszt = 1 - np.clip(T, 0, 1) + 0.12 * np.log2(lag / a) / 3; V = koszt[0].copy(); D = np.zeros(T.shape, int); L2 = np.log2(lag); pr = np.abs(L2[:, None] - L2[None, :]) * 2.2
    for i in range(1, len(T)): q = V[None, :] + pr; D[i] = q.argmin(1); V = koszt[i] + q.min(1)
    j = int(V.argmin()); S_ = np.zeros(len(T), int)
    for i in range(len(T) - 1, -1, -1): S_[i] = j; j = D[i, j]
    f = r / lag[S_].astype(float); m = T[np.arange(len(T)), S_]; e = np.array([np.sqrt((y[i:i + n] ** 2).mean()) for i in range(0, max(1, len(y) - n), h)]); f[(m < 0.42) | (e < 0.03 * e.max())] = 0; return f


def psola(x, czas=1.0, ton=1.0, gardlo=1.0, chrypa=0.0, ziarno=0, hz=None):
    """czas: ile razy dłużej (liczba albo funcja postępu 0–1), ton: ile razy wyżej (liczba albo funkcja), gardlo: ile razy wyżej formanty (0,8 = większa głowa), chrypa: 0–1, co drugi impuls słabszy i trochę obok (pomruk), hz: funcja postępu → dokładna wysokość zamiast „ton” (śpiew)"""
    r = np.random.default_rng(ziarno); f = wysokosc(x); h = int(0.005 * R); of = int(0.0225 * R); fz = lambda p: f[min(len(f) - 1, max(0, int((p - of) / h)))]; tf = ton if callable(ton) else (lambda u: ton); cf = czas if callable(czas) else (lambda u: czas)
    y = sosfiltfilt(butter(2, [50, 900], "band", fs=R, output="sos"), x); zn = []; p = 0; n = len(x)
    while p < n:  # znaki: szczyty kolejnych okresów
        f0 = fz(p); T = R / f0 if f0 else 0.0075 * R; a, b = int(p + 0.75 * T), int(p + 1.25 * T)
        if b >= n: break
        if f0:
            w = y[a:b] * np.hanning(b - a + 2)[1:-1] ** 0.3; q = a + int(np.argmax(w))
        else: q = int(p + T)
        zn.append((q, T, f0 > 0)); p = q
    if len(zn) < 3: return x.copy()
    poz = np.array([z[0] for z in zn]); wy = np.zeros(int(n * (max(cf(u / 20) for u in range(21)) + 0.1)) + R // 2); t_we, t_wy, k = float(poz[0]), float(poz[0]), 0
    while t_we < poz[-1]:
        i = int(np.argmin(np.abs(poz - t_we))); q, T, dz = zn[i]; u = t_we / n; T2 = (R / hz(u) if hz else T / tf(u)) if dz else T; pol = int(T); s = x[max(0, q - pol):q + pol]; s = np.pad(s, (max(0, pol - q), max(0, q + pol - n)))
        s = s * np.hanning(len(s) + 1)[:-1]
        if gardlo != 1: m = int(len(s) / gardlo); s = np.interp(np.linspace(0, len(s) - 1, m), np.arange(len(s)), s) * math.sqrt(gardlo)
        g = 1.0; o = 0.0
        if chrypa and dz: g = 1 - 0.62 * chrypa * (k % 2) + 0.25 * chrypa * r.standard_normal(); o = T2 * 0.09 * chrypa * ((k % 2) - 0.5 + 0.5 * r.standard_normal())
        c = int(t_wy + o) - len(s) // 2
        if c >= 0 and c + len(s) < len(wy): wy[c:c + len(s)] += s * g * (T2 / T if dz else 1) ** 0.5
        t_wy += T2; t_we += T2 / cf(u); k += 1
    return wy[:int(t_wy) + R // 50]


def tnij(x, prog=0.018, zapas=(0.012, 0.03)):  # od pierwszego do ostatniego słyszalnego miejsca
    e = np.sqrt(np.convolve(x ** 2, np.ones(480) / 480, "same")); k = np.nonzero(e > prog * e.max())[0]; return x[max(0, k[0] - int(zapas[0] * R)):k[-1] + int(zapas[1] * R)]


def brzegi(x, a=0.004, b=0.02):
    x = x.copy(); n, m = int(a * R), min(len(x), int(b * R)); x[:n] *= np.linspace(0, 1, n); x[-m:] *= np.linspace(1, 0, m) ** 1.3; return x


def eq(x, *p):  # (dolne Hz, górne Hz, dB) …: podbicie albo ścięcie pasma
    y = x.copy()
    for lo, hi, db in p: y = y + (10 ** (db / 20) - 1) * sosfilt(butter(1, [lo, hi], "band", fs=R, output="sos"), x)
    return y


def scisnij(x, prog=0.18, st=3.0):  # wyrównuje ciche i głośne sylaby
    e = np.sqrt(np.convolve(x ** 2, np.ones(720) / 720, "same")) + 1e-6; g = np.where(e > prog, (prog / e) ** (1 - 1 / st), 1.0); g = np.convolve(g, np.ones(480) / 480, "same"); y = x * g; return y / np.abs(y).max()


# ------------------------------------------------------------------ aktorzy: opis głosu i gry dla generatora; kilka podejść, najlepsze wpisane niżej w WYBRANE
# ------------------------------------------------------------------ obsada: tekst, opis, głos i numer (to zarazem ziarno losowe) wyznaczają nagranie, więc każde użyte podejście da się odtworzyć
OPIS = dict(  # głosy opisane słowami; „kotek2” to ten sam kotek, gdy szepcze, śpi i pociąga nosem
    narrator="A deep, low-pitched mature adult man's voice with rich chest resonance and a dark, slightly gravelly texture.",
    goryl="An extremely deep, huge, monstrous adult man's voice, very low-pitched, with massive chest resonance and a rough, raspy, gravelly texture.",
    kotek="A deep, low-pitched adult man's voice, quiet and dry, with strong chest resonance.",
    kotek2="A calm, low-pitched young man's voice, deep and cool, with a smooth, slightly husky texture.",
    pingwin="A tiny, very high-pitched small child's voice, cute and innocent, with a thin, bright, light resonance.",
    golab="A dry middle-aged man's voice in a low-to-mid register, flat, slightly nasal and husky.",
    kabuki="A powerful, resonant older man's voice, low-to-mid register, strong chest resonance, slightly strained texture.",
    kibic1="A young adult man's voice, mid register, bright, loud and energetic.",
    kibic2="A middle-aged man's voice, low register, rough and hoarse.",
    kibic3="A teenage boy's voice, high register, bright and cracking.",
    kibic4="An adult woman's voice, high register, bright and powerful.",
    kibic5="A young woman's voice, very high register, thin and excited.",
    kibic6="An older man's voice, low register, thick and loud.",
    kibic7="A small child's voice, very high-pitched, shrill and happy.",
    kibic8="A husky adult man's voice, mid-low register, strong chest resonance.")
ROLE = {  # folder podejść: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms); wzory stoją przed tymi, którzy z nich korzystają
    "g03n1": ("[serious, intense narration]ゴリラが、<emphasis>ママを</emphasis>さらったのだ。", "An intense, dramatic movie-trailer narration revealing a terrible truth. Heavy, forceful, building tension, strong ending.", "narrator", 49),
    "g01n": ("[serious, dramatic narration]誰もが、迷子だと思っていた。", "A grave, weighty movie-trailer narration. Low and restrained, brisk but heavy, with a falling, ominous finish.", "g03n1/002", 39),
    "g02n": ("[low, tense, dramatic]<emphasis>違う。</emphasis>", "One heavy, decisive word in a dramatic movie-trailer narration. Low, intense, final.", "g03n1/002", 20),
    "g06n": ("[dramatic, proud announcement]<forceful>第一話！</forceful>", "A bold, theatrical title call of an anime episode, projected and proud, strong ending.", "g03n1/002", 28),
    "g14o3": ("[low, gloating, triumphant]1、足りない！", "A huge anime villain with a very deep, low voice gloats, savoring his victory. Low, thick, growling, triumphant.", "goryl", 750),
    "g04r": ("[low, mocking, amused]パワー、2？！", "A huge anime villain with a very deep, low voice looks down at a tiny opponent, amused and incredulous. Low, thick and growling.", "goryl", 750),
    "g04sm": ("[deep, low, booming laughter]ガハハハハッ！", "Low, slow booming belly laughter of a giant.", "goryl", 26),
    "g04sf": ("[screaming while falling away]<forceful>ウホォーーーーッ！！</forceful>", "A huge villain is launched far away into the sky, one long comical scream that never stops.", "g14o3/002", 50),
    "g07q": ("[curt, contemptuous]弱い。", "A huge anime villain with a very deep, low voice dismisses his opponent with one short, clear, contemptuous word.", "goryl", 16),
    "g16q": ("[stunned, disbelief]……ツー？", "A huge villain realizes with horror that he has miscounted. Stunned, small voice, trembling, rising question.", "goryl", 20),
    "g08k2": ("[serious, low, intense]本気なのは、<emphasis>俺だけ</emphasis>か。", "The cool hero of an anime mutters to himself while training alone. Low, dry, intense, slightly bitter.", "kotek", 41),
    "g05b": ("[calm, cool, confident]あとは、俺に<emphasis>任せろ。</emphasis>", "The cool hero of an anime steps in front of someone to protect them. Calm, quiet confidence, low and unhurried, firm ending.", "g08k2/001", 36),
    "g08b": ("[serious, low, intense]本気なのは、<emphasis>俺だけ</emphasis>か。", "The cool hero of an anime mutters to himself while training alone. Low, dry, intense, slightly bitter.", "g08k2/001", 40),
    "g08hu": ("[sharp exertion shouts]<forceful>ハスッ！　ハスッ！　ハスッ！　ハスッ！</forceful>", "A young man training hard, short sharp breathy exertion shouts, strong exhalations, one after another.", "g08k2/001", 60),
    "g10b": ("[calm, hushed, focused]赤い毛糸。", "The cool hero of an anime calmly names his secret technique. Quiet, focused, mysterious, each word clear.", "g08k2/001", 25),
    "g11b": ("[calm, hushed, focused]青い毛糸。", "The cool hero of an anime calmly names his secret technique. Quiet, focused, mysterious, each word clear.", "g08k2/001", 25),
    "g12b": ("[calm, intense, building]ふたつ、<slow>合わせて。</slow>", "The cool hero of an anime joins two powers into one. Quiet but with rising intensity, slow and certain.", "g08k2/001", 29),
    "g05k1": ("[calm, cool, confident]あとは、俺に<emphasis>任せろ。</emphasis>", "The cool hero of an anime steps in front of someone to protect them. Calm, quiet confidence, low and unhurried, firm ending.", "kotek2", 37),
    "g13k": ("<whisper>[soft, breathy]ニャー。</whisper>", "A single tiny, soft, whispered meow, very close to the microphone.", "g05k1/002", 14),
    "g08hs": ("[sniffling]ぐすっ……", "A tough young man secretly moved to tears sniffles once, quietly, trying to hide it.", "g05k1/002", 30),
    "g08hz": ("<whisper>[sleeping, slow breathing]すぅ……すぴー……</whisper>", "A young man fast asleep, slow soft sleeping breaths, very quiet.", "g05k1/002", 60),
    "g18p1": ("[crying, overjoyed shout]<forceful>ママーーっ！</forceful>", "A tiny child runs into their mother's arms, crying with joy, calling out with a long, trembling, tearful shout.", "pingwin", 30),
    "g15p": ("[determined, effortful shout]えいっ！", "A tiny child kicks a ball with all their might. A short, brave, squeaky battle cry.", "g18p1/002", 12),
    "g19p": ("[small, innocent, wondering]……パパは？", "A tiny child quietly asks where daddy is. Innocent, small, curious, with a rising question at the end.", "g18p1/002", 24),
    "g09d": ("[deadpan, curt]使え。", "A tough old coach gives a one-word order. Deadpan, dry, curt.", "golab", 12),
    "kabs": ("[theatrical shout]<forceful>いよっ！</forceful>", "A traditional Japanese stage call shouted from the back of the theatre, short, projected, sharp.", "kabuki", 14),
    **{"g17" + k: ("[ecstatic shouting]<forceful>ゴーーーール！！</forceful>", "A sports fan in a packed stadium screams at the top of the lungs in ecstasy, one long drawn-out shout.", "kibic%d" % (i + 1), 36) for i, k in enumerate("abcdefgh")},
}
_KW = {q["id"]: q for q in S.GLOSY}
KTO = lambda i: "goryl" if i == "g04s" else _KW[i]["kto"]


class Mowca:  # Irodori-TTS v5 Small MeanFlow (4 kroki) w ONNX Runtime: tekst + opis głosu (albo wcześniejsze podejście jako wzór głosu) + opis gry → mowa 48 kHz
    def __init__(s, watki=8):
        sys.path.append(os.path.join(ROB, "biblioteki", "irodori_dodatki")); import onnxruntime as o; from tokenizers import Tokenizer
        M = os.path.join(ROB, "modele", "irodori_onnx"); so = o.SessionOptions(); so.intra_op_num_threads = watki; s.tok = Tokenizer.from_file(os.path.join(M, "tokenizer.json")); s.tok.no_padding(); s.tok.no_truncation()
        s.s = {k: o.InferenceSession(os.path.join(M, f), so, providers=["CPUExecutionProvider"]) for k, f in dict(tekst="text_frontend.int8.onnx", glos="voice_frontend.int8.onnx", gra="style_frontend.int8.onnx", mowca="speaker_encoder.int8.onnx", dlugosc="duration.int8.onnx", dit="dit.int8_dyn.onnx", fala="dacvae_decoder.fp32_dyn.onnx").items()}; s.pam = {}

    def warunek(s, k, t, n):  # tekst albo opis → stan modelu i maska
        if (k, t) not in s.pam:
            ids = [1] + s.tok.encode(t, add_special_tokens=False).ids; assert len(ids) <= n, t; a = np.full((1, n), 3, np.int64); a[0, :len(ids)] = ids; m = (np.arange(n) < len(ids))[None]; s.pam[k, t] = s.s[k].run(None, dict(ids=a, mask=m))[0], m, ids
        return s.pam[k, t]

    def uklad(s, ids, n=128):  # które znaki mają swoją długość: uwagi w [ ] liczą się jako jedno zdarzenie, <znaczniki> tylko zmieniają tempo środka
        cichy, jedn, zr = np.ones(n, bool), np.full(n, -1, np.int64), np.full((n, 7), -1, np.int64); T = ["whisper", "emphasis", "soft", "fast", "slow", "stress", "forceful"]; otw, wew, k = {}, False, -1
        for i, q in enumerate(ids):
            t = s.tok.id_to_token(q) or ""
            if t.startswith("<") and t.strip("</>") in T:
                j = T.index(t.strip("</>")); otw.pop(j, None) if t[1] == "/" else otw.__setitem__(j, i); continue
            if "[" in t and not wew: k += 1; wew = True
            if wew:
                jedn[i] = k; wew = "]" not in t; continue
            cichy[i] = False
            for j, p in otw.items(): zr[i, j] = p
        return cichy, jedn, zr

    def mow(s, tekst, gra="", glos="", wzor=None, ziarno=0, skala=1.0, klatki=None, najw=750):  # → (dźwięk, zapis ukryty); wzor: zapis ukryty innego podejścia; klatki i najw po 40 ms
        t = tekst.replace("？", "?").replace("！", "!").replace("　", " "); te, tm, ids = s.warunek("tekst", t, 128); gr, gm, _ = s.warunek("gra", "Style: " + gra, 64); vo, vm, _ = s.warunek("glos", "Voice: " + glos, 64); gm, vm = gm & bool(gra), vm & bool(glos and wzor is None)
        if wzor is None: sp, sm = np.zeros((1, 64, 768), np.float32), np.zeros((1, 64), bool)
        else: w = np.zeros((1, 250, 32), np.float32); n = min(250, len(wzor)); w[0, :n] = wzor[:n]; sp, sm = s.s["mowca"].run(None, dict(ref_latent=w, ref_mask=(np.arange(250) < n)[None]))
        wsp = dict(text=te, speaker=sp, speaker_mask=sm, voice=vo, voice_mask=vm, style=gr, style_mask=gm); c, j, z = s.uklad(ids); F = klatki or max(8, int(round(float(np.expm1(s.s["dlugosc"].run(None, dict(wsp, silent=c, unit=j, scope_source=z))[0][0])) * skala))); F = min(F, najw)
        x = np.random.default_rng(ziarno).standard_normal((1, F, 32)).astype(np.float32); T = np.linspace(1, 0, 5, dtype=np.float32); st = dict(wsp, text_mask=tm, prefix=np.zeros((1, 25, 768), np.float32), prefix_mask=np.zeros((1, 25), bool), prefix_positions=np.zeros((1, 25), np.int64), target_start=np.zeros(1, np.int64), latent_mask=np.ones((1, F), bool))
        for a, b in zip(T, T[1:]): x = x + s.s["dit"].run(None, dict(st, x_t=x, t=np.array([a]), delta_t=np.array([a - b])))[0] * (b - a)
        return s.s["fala"].run(None, dict(latent=x))[0][0, 0].astype(np.float64), x[0]


def generuj(foldery, ile=6, m=[]):  # podejścia → glosy_podejscia/<folder>/<numer>.wav i .npy (zapis ukryty, czyli wzór głosu dla innych); gotowych nie nadpisuje
    m or m.append(Mowca())
    for k in foldery:
        t, gra, glos, najw = ROLE[k]; wz = np.load(os.path.join(POD, glos + ".npy")) if "/" in glos else None; os.makedirs(os.path.join(POD, k), exist_ok=True)
        for z in range(1, ile + 1):
            n = os.path.join(POD, k, "%03d" % z)
            if os.path.exists(n + ".wav"): continue
            a, x = m[0].mow(t, gra, "" if "/" in glos else OPIS[glos], wz, z, najw=najw); np.save(n + ".npy", x); wavfile.write(n + ".wav", R, (np.clip(a, -1, 1) * 32767).astype(np.int16)); f = wysokosc(a); print(k, z, "%.2f s, mowa %.2f s, wysokość %.0f Hz, szczyt %.2f" % (len(a) / R, len(tnij(a)) / R, np.median(f[f > 0]) if (f > 0).any() else 0, np.abs(a).max()), flush=True)


class Sluch:  # Whisper large-v3-turbo (ONNX, q4): odczytuje, co naprawdę słychać, i mówi, jak prawdopodobny jest zapis, którego się spodziewamy
    def __init__(s, watki=8):
        sys.path.append(os.path.join(ROB, "biblioteki", "irodori_dodatki")); import onnxruntime as o; from tokenizers import Tokenizer
        M = os.path.join(ROB, "modele", "whisper"); so = o.SessionOptions(); so.intra_op_num_threads = watki; s.tok = Tokenizer.from_file(os.path.join(M, "tokenizer.json")); s.g = json.load(open(os.path.join(M, "generation_config.json"), encoding="utf-8"))
        s.k, s.d = [o.InferenceSession(os.path.join(M, f + "_q4.onnx"), so, providers=["CPUExecutionProvider"]) for f in ("encoder_model", "decoder_model_merged")]
        mel = lambda f: np.where(f < 1000, f * 3 / 200, 15 + np.log(np.maximum(f, 1) / 1000) * 27 / np.log(6.4)); hz = lambda m: np.where(m < 15, m * 200 / 3, 1000 * np.exp((m - 15) * np.log(6.4) / 27)); p = hz(np.linspace(0, mel(np.array(8000.0)), 130)); f = np.linspace(0, 8000, 201)[None]
        s.F = np.maximum(0, np.minimum((f - p[:-2, None]) / (p[1:-1] - p[:-2])[:, None], (p[2:, None] - f) / (p[2:] - p[1:-1])[:, None])) * (2 / (p[2:] - p[:-2]))[:, None]; s.start = [50258, s.g["lang_to_id"]["<|ja|>"], s.g["task_to_id"]["transcribe"], s.g["no_timestamps_token_id"]]

    def koduj(s, x):  # 48 kHz mono → stan kodera
        y = resample_poly(x / max(1e-6, np.abs(x).max()) * 0.8, 1, 3)[:478000]; y = np.pad(np.concatenate([np.zeros(1600), y]), (0, 480000))[:480000]; z = np.pad(y, 200, mode="reflect"); w = np.hanning(401)[:-1]
        M = np.log10(np.maximum(1e-10, s.F @ (np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(z, 400)[::160][:3000] * w)) ** 2).T)); M = (np.maximum(M, M.max() - 8) + 4) / 4; return s.k.run(None, dict(input_features=M[None].astype(np.float32)))[0]

    def krok(s, ids, h, pam=None):
        we = {q.name: np.zeros((1, 20, 0, 64), np.float32) for q in s.d.get_inputs() if q.name.startswith("past")} if pam is None else pam; o = s.d.run(None, dict(we, input_ids=np.array([ids], np.int64), encoder_hidden_states=h, use_cache_branch=np.array([pam is not None])))
        n = [q.name.replace("present", "past_key_values") for q in s.d.get_outputs()[1:]]; nowe = dict(zip(n, o[1:]))
        if pam is not None: nowe.update({k: v for k, v in pam.items() if ".encoder." in k})
        L = o[0][0].astype(np.float64); L -= L.max(1, keepdims=True); return L - np.log(np.exp(L).sum(1, keepdims=True)), nowe

    def czytaj(s, h, najw=40):  # zachłannie → (tekst, średnie prawdopodobieństwo znaku)
        L, pam = s.krok(s.start, h); wyn, pr = [], []; zak = np.array(s.g["suppress_tokens"])
        for i in range(najw):
            q = L[-1].copy(); q[zak] = -99; q[50258:] = -99
            if not i: q[s.g["begin_suppress_tokens"]] = -99
            j = int(q.argmax()); pr.append(q[j])
            if j == 50257: break
            wyn.append(j); L, pam = s.krok([j], h, pam)
        return s.tok.decode(wyn), math.exp(np.mean(pr))

    def szansa(s, h, teksty):  # najlepsza z podanych pisowni: średnie prawdopodobieństwo jej znaków
        w = []
        for t in teksty: ids = s.tok.encode(t, add_special_tokens=False).ids; L, _ = s.krok(s.start + ids, h); w.append((math.exp(np.mean([L[3 + i, q] for i, q in enumerate(ids)])), t))
        return max(w)


# ------------------------------------------------------------------ wybrane podejścia i charakteryzacja: id → podejście, od, do (klatki filmu), ton, gardło, chrypa, głośność (LUFS samej kwestii), pogłos (ile, sekundy), strona
WYBRANE = {
    "g01": ("g01n/003", 3, 47.6, 0.92, 0.95, 0.0, -17.0, (0.10, 1.2), 0.0), "g02": ("g02n/002", 52, 71.5, 0.86, 0.95, 0.0, -16.0, (0.16, 1.6), 0.0), "g03": ("g03n1/002", 78, 131.5, 0.94, 0.95, 0.0, -15.0, (0.12, 1.4), 0.0), "g06": ("g06n/003", 317, 346, 0.88, 0.95, 0.0, -14.5, (0.14, 1.2), 0.0),
    "g04": ("g04r/005", 169.2, 190.8, 0.85, 0.80, 0.25, -14.0, (0.16, 1.3), 0.0), "g04s": ("g04sm/001", 190.8, 204, 0.80, 0.80, 0.25, -14.0, (0.16, 1.3), 0.0), "g07": ("g07q/003", 383, 396, 0.75, 0.90, 0.1, -16.0, (0.10, 1.0), 0.0), "g14": ("g14o3/005", 818, 840, 0.85, 0.86, 0.0, -14.0, (0.14, 1.3), 0.0), "g16": ("g16q/002", 877, 888, 0.92, 0.86, 0.0, -17.0, (0.05, 0.8), 0.0),
    "g05": ("g05b/002", 268, 307.5, 1.0, 1.0, 0.0, -14.5, (0.08, 1.0), 0.0), "g08": ("g08b/001", 424, 467.5, 1.0, 1.0, 0.0, -13.5, (0.05, 0.8), 0.0), "g10": ("g10b/001", 640, 666, 0.92, 1.0, 0.0, -16.0, (0.22, 2.2), -0.25), "g11": ("g11b/001", 670, 696, 0.94, 1.0, 0.0, -15.5, (0.18, 2.0), 0.25), "g12": ("g12b/002", 700, 729.5, 0.92, 1.0, 0.0, -15.5, (0.22, 2.2), 0.0), "g13": ("g13k/005", 737, 743.1, 1.0, 1.0, 0.0, -29.0, (0.0, 1.0), 0.0),
    "g09": ("g09d/003", 590, 600, 0.95, 1.0, 0.0, -14.5, (0.10, 1.0), 0.0), "g15": ("g15p/003", 857.5, 867.5, 1.0, 1.08, 0.0, -13.5, (0.05, 0.8), 0.0), "g18": ("g18p1/002", 968, 1000, 1.0, 1.06, 0.0, -14.5, (0.14, 1.6), 0.0), "g19": ("g19p/003", 1134, 1158, 1.0, 1.06, 0.0, -18.0, (0.10, 1.4), 0.0)}
TLUM = [k + "/%03d" % z for k in ("g17a", "g17b", "g17c", "g17d", "g17e", "g17f", "g17g", "g17h") for z in (2, 3)]


def glosno(x):  # LUFS samej mowy: próg jak w BS.1770, okna 0,1 s
    from muzyka_instrumenty import kwaga
    y = kwaga(np.stack([x, x], 1))[:, 0] ** 2 * 2; n = R // 10; e = np.array([y[i:i + n].mean() for i in range(0, max(1, len(y) - n), n // 2)]) + 1e-12; return -0.691 + 10 * np.log10(e[e > e.max() * 0.03].mean())


def wez(p, przytnij=True):
    r, x = wavfile.read(os.path.join(POD, p + ".wav")); x = x.astype(np.float64) / 32768; return tnij(x) if przytnij else x


def bez_pauz(x, naj):  # cisza w środku kwestii najwyżej „naj” sekund: reszta wycięta, ze zszyciem 8 ms
    e = np.sqrt(np.convolve(x ** 2, np.ones(480) / 480, "same")); c = np.concatenate([[0], (e < 0.035 * e.max()).astype(int), [0]]); a, b = np.nonzero(np.diff(c) == 1)[0], np.nonzero(np.diff(c) == -1)[0]; w = []; p = 0; n = int(0.008 * R)
    for i, j in zip(a, b):
        if i == 0 or j >= len(x) or j - i <= naj * R + 2 * n: continue
        k = int(naj * R / 2); s = x[p:i + k + n].copy(); s[-n:] *= np.linspace(1, 0, n); w.append(s); p = j - k - n; x = x.copy(); x[p:p + n] *= np.linspace(0, 1, n)
    w.append(x[p:]); y = np.zeros(sum(len(s) for s in w) - n * (len(w) - 1)); p = 0
    for s in w: y[p:p + len(s)] += s; p += len(s) - n
    return y


PAUZA = dict(g05=0.08, g14=0.06, g16=0.05)  # najdłuższa cisza w środku kwestii, w sekundach
CIECIE = {"g04": [(6.0, 10, 0.9), (10, 20, 0.5), (20, 33, 0.27), (33, 43.5, 0.1), (43.5, 50, 0.45), (50, 58.5, 0.62)], "g04s": [(9.2, 23.8, 1.0)]}  # kawałki nagrania (od, do w klatkach pliku, ile razy dłużej): długie samogłoski skracane, spółgłoski prawie nie


def charakter(kto, x):  # barwa postaci po zmianie wysokości i gardła
    x = sosfilt(butter(2, dict(goryl=45, narrator=60, pingwin=220).get(kto, 80), "high", fs=R, output="sos"), x); x = x / np.abs(x).max()
    if kto == "goryl": x = np.tanh(1.8 * x); x = eq(x, (70, 220, 5), (1200, 3200, 4)); x = scisnij(x, 0.2, 3)
    elif kto == "narrator": x = eq(scisnij(x, 0.2, 3), (80, 200, 3), (2000, 5000, 3))
    elif kto == "kotek": x = eq(scisnij(x, 0.2, 2.5), (100, 220, 2), (2200, 5500, 4))
    elif kto == "pingwin": x = eq(scisnij(x, 0.25, 2), (2500, 6000, 2))
    else: x = eq(scisnij(x, 0.2, 3), (1500, 4500, 3))
    return x


def zagraj(i):  # → gotowa kwestia mono i klatka, w której się zaczyna
    p, a, b, ton, gardlo, chrypa, db, _, _ = WYBRANE[i]; x = wez(p, i not in CIECIE); x = bez_pauz(x, PAUZA[i]) if i in PAUZA else x
    if i in CIECIE: k = CIECIE[i]; x = x[P(k[0][0]):P(k[-1][1])]; t = min(1.0, (b - a) / sum((d - c) * f for c, d, f in k)); czas = lambda u: t * next((f for c, d, f in k if k[0][0] + u * (k[-1][1] - k[0][0]) < d), k[-1][2])
    else: czas = t = min(1.0, (b - a) / KL * R / len(x))
    y = psola(x, czas, ton, gardlo, chrypa) if (i in CIECIE or abs(t - 1) > 0.01 or ton != 1 or gardlo != 1 or chrypa) else x
    y = brzegi(charakter(KTO(i), tnij(y, zapas=(0.006, 0.03)))[:int((b - a) / KL * R)]); y *= 10 ** ((db - glosno(y)) / 20); return (y * np.minimum(1, np.arange(len(y)) / (0.04 * R)) if i == "g13" else y), a, t


def skladaj():
    from muzyka_instrumenty import poglos
    wy = np.zeros((N, 2)); J = {}; T = {}
    def wloz(x, f, pan=0.0, sala=(0, 1)):
        s = np.stack([x * min(1, 1 - pan), x * min(1, 1 + pan)], 1)
        if sala[0]: s = np.concatenate([s, np.zeros((int(sala[1] * R), 2))]); s = s + poglos(s, *sala)
        p = P(f); s = s[:N - p]; wy[p:p + len(s)] += s
    for i in WYBRANE:
        y, a, t = zagraj(i); wloz(y, a, WYBRANE[i][8], WYBRANE[i][7]); such = np.zeros(N); such[P(a):P(a) + len(y)] = y; T[i] = such; print("%-5s %-10s %s od %.1f do %.1f, tempo × %.2f" % (i, WYBRANE[i][0], KTO(i), a, a + len(y) / R * KL, 1 / t), flush=True)
    r = np.random.default_rng(5); such = np.zeros(N)
    for k, p in enumerate(TLUM):  # tłum: szesnaście osób, każda trochę kiedy indziej i skądinąd
        x = wez(p); x = scisnij(x, 0.2, 3); x = x * 10 ** ((-24 - glosno(x)) / 20); f = 896 + (0 if k < 3 else r.uniform(0, 3.5)); x = brzegi(x[:int((936 - f) / KL * R)], 0.01, 0.15); wloz(x, f, (-0.85 + 1.7 * k / (len(TLUM) - 1)) * (0.4 if k < 3 else 1), (0.35, 1.2)); such[P(f):P(f) + len(x)] += np.abs(x)
    T["g17"] = such; T["g04"] = T["g04"] + T.pop("g04s")
    for q in S.GLOSY:  # usta: głośność klatka po klatce
        e = np.array([math.sqrt((T[q["id"]][f * 1600:(f + 1) * 1600] ** 2).mean()) for f in range(S.N)]); k = np.nonzero(e > 0.03 * e.max())[0]; a, b = int(k[0]), int(k[-1]); J[q["id"]] = dict(kto=q["kto"], od=a, do=b, glosnosc=[round(float(v / e.max()), 3) for v in e[a:b + 1]])
        if a < q["od"] - 2 or a > q["od"] + 3 or b > q["do"]: print("  UWAGA %s: głos %d–%d, w planie %d–%d" % (q["id"], a, b, q["od"], q["do"]))
    return wy, J


def main(czasy=False):  # glosy.json steruje dziobem i szczęką w gotowych klatkach, więc zmienia się tylko na wyraźne „czasy”
    wy, J = skladaj(); os.makedirs(WY, exist_ok=True); m = np.abs(wy).max(); print("szczyt %.2f" % m); np.save(os.path.join(WY, "glosy_surowe.npy"), wy.astype(np.float32)); p = os.path.join(WY, "glosy.json")
    if czasy or not os.path.exists(p): json.dump(J, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


PISOWNIA = dict(g01=["誰もが迷子だと思っていた"], g02=["違う"], g03=["ゴリラがママをさらったのだ"], g04=["パワー2", "パワーツー"], g05=["あとは俺に任せろ"], g06=["第1話", "第一話"], g07=["弱い"], g08=["本気なのは俺だけか"], g09=["使え"], g10=["赤い毛糸"], g11=["青い毛糸"], g12=["二つ合わせて", "2つ合わせて"], g13=["にゃ", "ニャー"], g14=["1足りない", "一足りない"], g15=["えいっ!", "えい!"], g16=["2?", "ツー?", "に?"], g17=["ゴール!", "ゴーール!"], g18=["ママー!", "ママ!"], g19=["パパは?"])


def sprawdz(plik=None):  # Whisper czyta każdą kwestię z głosów po charakteryzacji albo z podanego pliku (np. gotowego miksu) → {id: (odczytane, pewność, prawdopodobieństwo właściwego zapisu)}
    x = np.load(os.path.join(WY, "glosy_surowe.npy")).astype(np.float64) if plik is None else wavfile.read(plik)[1].astype(np.float64) / 32768; J = json.load(open(os.path.join(WY, "glosy.json"), encoding="utf-8")); s = Sluch(); w = {}
    for q in S.GLOSY:
        a, b = J[q["id"]]["od"], J[q["id"]]["do"]; h = s.koduj(x[max(0, P(a - 2)):P(b + 5)].mean(1)); t, p = s.czytaj(h); w[q["id"]] = (t, p, s.szansa(h, PISOWNIA[q["id"]])[0]); print("%-4s w planie %-18s słychać %-24s %.2f  właściwy zapis %.2f" % (q["id"], q["jp"], *w[q["id"]]), flush=True)
    return w


if __name__ == "__main__":
    {"generuj": lambda: generuj(sys.argv[2:] or list(ROLE)), "sprawdz": lambda: sprawdz(*sys.argv[2:3]), "czasy": lambda: main(True)}.get("".join(sys.argv[1:2]), main)()
