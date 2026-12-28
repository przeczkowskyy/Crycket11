# -*- coding: utf-8 -*-
"""Pomiary muzyki gry. Nikt z robiących jej nie słyszy, więc wszystko, co ucho powiedziałoby od razu, jest tu liczbą: głośność w czasie, widmo na tle muzyki z odcinka 4, czytelność na głośniku telefonu, szorstkość brzmienia, szew pętli i trzaski. Mierzony jest odkodowany plik ogg, a nie to, co wyszło z programu.
    PYTHONUTF8=1 python -B swiat/muzyka_gry/pomiary.py plac boisko              → gotowe pliki ogg
    PYTHONUTF8=1 python -B swiat/muzyka_gry/pomiary.py plac --szkic             → robocze/muzyka_gry/plac.npy (bez pliku)
Obok liczb powstaje obrazek robocze/muzyka_gry/<utwór>_pomiary.png: głośność, spektrogram i widmo."""
import json, math, os, sys
os.environ.setdefault("OMP_NUM_THREADS", "2"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "2")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402
from scipy.signal import butter, resample_poly, sosfilt  # noqa: E402
import miks  # noqa: E402
from brzmienia import KOR, R, kwaga  # noqa: E402
from krainy import KRAINY  # noqa: E402
ROB = os.path.join(KOR, "robocze", "muzyka_gry"); CEL = os.path.join(KOR, "assets", "audio", "muzyka"); WZOR = os.path.join(KOR, "robocze", "film_anime4", "dzwiek", "muzyka.wav")
PASMA = 1000 * 2.0 ** (np.arange(-14, 13) / 3)  # środki pasm tercjowych 39 Hz – 16 kHz
db = lambda v: 10 * np.log10(np.maximum(v, 1e-15))


def okna(x, ile, co=0.1): e = (kwaga(x) ** 2).sum(1); n, h = int(ile * R), int(co * R); c = np.concatenate([[0], np.cumsum(e)]); return -0.691 + db((c[n::h] - c[:len(c) - n:h]) / n)  # głośność w oknach (LUFS)
def zakres(x): s = okna(x, 3.0); s = s[s > -70]; s = s[s > db(np.mean(10 ** (s / 10))) - 20]; return float(np.percentile(s, 95) - np.percentile(s, 10))  # LRA (EBU 3342)
def szczyt(x): return 20 * math.log10(np.abs(resample_poly(x, 4, 1, axis=0)).max())
def telefon(x): return sosfilt(butter(4, 250, "high", fs=R, output="sos"), x, axis=0)  # głośnik telefonu: poniżej 250 Hz nic


def widmo(x, n=8192, co=4096):  # moc w ramkach: [ramka, prążek], pełna skala = 0 dB
    m = x.mean(1); w = np.hanning(n); L = [np.abs(np.fft.rfft(m[i:i + n] * w)) ** 2 for i in range(0, len(m) - n, co)]; return np.array(L, np.float32) / (w.sum() / 2) ** 2, np.fft.rfftfreq(n, 1 / R)


def tercje(P, f): sr = P.mean(0); return np.array([db(sr[(f >= p * 2 ** (-1 / 6)) & (f < p * 2 ** (1 / 6))].sum()) for p in PASMA])


def przenikliwe(P, f):  # pasmo 2–5 kHz względem całości: średnio i w najostrzejszych chwilach
    a, w = P[:, (f >= 2000) & (f < 5000)].sum(1), P[:, f >= 40].sum(1); q = db(a) - db(w.mean()); return float(db(a.mean()) - db(w.mean())), float(np.percentile(q, 95)), float(q.max())


def szorstkosc(P, f, ile=24):  # dudnienie bliskich składowych (Plomp i Levelt, wzór Setharesa): mała sekunda daje dużo, tercja i kwinta mało
    wyn = []; d = (f > 80) & (f < 5000); i0 = int(np.argmax(d))
    for r in P[::3]:
        v = np.sqrt(r[d]); s = np.flatnonzero((v[1:-1] > v[:-2]) & (v[1:-1] >= v[2:])) + 1; s = s[np.argsort(-v[s])[:ile]]
        if len(s) < 2 or v[s[0]] < 1e-5: continue
        F, A = f[s + i0], v[s]; i, j = np.triu_indices(len(s), 1); lo = np.minimum(F[i], F[j]); r_ = np.abs(F[i] - F[j]) * 0.24 / (0.021 * lo + 19); m = np.minimum(A[i], A[j]); wyn.append((m * (np.exp(-3.5 * r_) - np.exp(-5.75 * r_))).sum() / A.sum())
    return 1000 * np.mean(wyn), 1000 * np.percentile(wyn, 95)


def przyrost(x, h=480, n=1024):  # siła początków dźwięków co 10 ms
    m = x.mean(1); w = np.hanning(n); L = np.log1p(200 * np.array([np.abs(np.fft.rfft(m[i:i + n] * w)) for i in range(0, len(m) - n, h)])); d = np.maximum(0, np.diff(L, axis=0)).sum(1); return np.concatenate([[0], d])


def rytm(x, bpm):  # o ile początki dźwięków na szesnastkach są silniejsze niż między nimi; powtarzalność co ćwierć
    o = przyrost(x); k = 15 / bpm * 100; siatka, obok = [], []
    for i in range(int(len(o) / k) - 1):
        a = int(round(i * k - 1)); siatka.append(o[max(0, a - 1):a + 4].max()); b = int(round((i + 0.5) * k - 1)); obok.append(o[max(0, b - 1):b + 2].mean())
    q = o - o.mean(); c = lambda l: float((q[:-l] * q[l:]).sum() / (q * q).sum()); return np.mean(siatka) / np.mean(obok), c(int(round(4 * k)))


def czasy(spis, K, N, dl):  # szesnastki → sekundy, razem z kołysaniem
    h = K.get("hust", 0.5); u = N / R / (dl * K["bpm"] / 15); k = np.array([a for a, *_ in spis]); p = k % 2; return (k - p + np.where(p < 1, p * 2 * h, 2 * h + (p - 1) * (2 - 2 * h))) * u


def stroj(x, spis, t):  # o ile centów naprawdę zagrana melodia mija się z nutą (sama ścieżka melodii, środek nuty)
    m = x.mean(1); L = []
    for (a, b, nuta, gr, _, kto), s in zip(spis, t):
        if gr != "melodia" or b - a < 3 or kto == "marimba": continue
        i = int((s + 0.09) * R); y = m[i:i + int(0.16 * R)]
        if len(y) < 0.16 * R - 1: continue
        W = np.abs(np.fft.rfft(y * np.hanning(len(y)), 1 << 18)); f = 440 * 2 ** ((nuta - 69) / 12) * (1 << 18) / R; p, q = int(f * 2 ** (-0.8 / 12)), int(f * 2 ** (0.8 / 12)); L.append(1200 * math.log2((p + np.argmax(W[p:q])) / f))
    return np.median(L), np.percentile(np.abs(L), 90), len(L)


def czesci(sc, takty, N, co=4):  # głośność grup co cztery takty względem całości w tym miejscu
    calosc = sum(sc.values()); print("  grupy co %d takty (dB względem całości):" % co, "  ".join("%s" % g[:6] for g in sc))
    for i in range(0, takty, co): a, b = int(i * N / takty), int((i + co) * N / takty); c = miks.lufs(calosc[a:b]); print("    %2d–%2d  " % (i, i + co - 1), "  ".join("%6s" % ("%.0f" % (miks.lufs(v[a:b]) - c) if np.abs(v[a:b]).max() > 1e-4 else "·") for v in sc.values()))


def melodia(x, spis, t, n=8192):  # czy wysokość melodii jest w miksie najmocniejsza: suma alikwotów każdej możliwej nuty; oktawa to ta sama nuta
    m = x.mean(1); w = np.hanning(n); traf = [0, 0, 0]; f0 = 440 * 2 ** ((np.arange(57, 92) - 69) / 12)
    for (a, b, nuta, gr, _, kto), s_ in zip(spis, t):
        if gr != "melodia" or kto == "marimba" or b - a < 1.5: continue
        i = int((s_ + 0.03) * R); y = m[i:i + n]
        if len(y) < n: continue
        W = np.abs(np.fft.rfft(y * w, 4 * n)); s = np.zeros(len(f0))
        for h, g in ((1, 1), (2, 0.7), (3, 0.5), (4, 0.35)):
            for j, f in enumerate(f0): c = h * f * 4 * n / R; q = int(c * 2 ** (0.35 / 12)) + 1; p = int(c * 2 ** (-0.35 / 12)); s[j] += g * W[p:q].max() ** 0.6
        kl = [max(s[j] for j in range(len(f0)) if (57 + j) % 12 == k) for k in range(12)]; o = sorted(range(12), key=lambda k: -kl[k]); traf[0] += 1; traf[1] += o[0] == nuta % 12; traf[2] += nuta % 12 in o[:2]
    return traf


def trzaski(x):  # skok w paśmie ponad 9 kHz krótszy niż 2 ms, 18 dB ponad otoczenie ±40 ms
    y = np.abs(sosfilt(butter(4, 9000, "high", fs=R, output="sos"), x, axis=0)).max(1); h = 48; e = y[:len(y) // h * h].reshape(-1, h).max(1); L = []
    for i in np.flatnonzero(e > 10 ** (-46 / 20)):
        o = np.concatenate([e[max(0, i - 40):max(0, i - 2)], e[i + 3:i + 41]])
        if len(o) and e[i] > 8 * np.percentile(o, 90): L.append(i * h / R)
    return L


def szew(y, N, x=None):  # y: odkodowany plik (pętla + zakładka); gra przechodzi z końca pętli na jej początek na drugim odtwarzaczu
    Z = len(y) - N; Z = min(Z, int(1.2 * R)); r = y[N:N + Z] - y[:Z]; print("  szew: zakładka różni się od początku o %.1f dB (kodek), " % (db((r ** 2).mean()) - db((y[:Z] ** 2).mean())), end="")
    for spoz in (0, 0.005):  # drugi odtwarzacz równo albo 5 ms za późno
        d = int(spoz * R); u = np.clip(np.arange(Z) / (0.35 * R), 0, 1)[:, None]; b = np.concatenate([np.zeros((d, 2)), y])[:Z]; s = np.concatenate([y[N - 6 * R:N], y[N:N + Z] * (1 - u) + b * u, np.concatenate([np.zeros((d, 2)), y])[Z:6 * R]]); e = okna(s, 0.05, 0.01); w = okna(y[:N], 0.05, 0.01); k = lambda v: np.abs(v[5:] - v[:-5]); a = k(e)[575:645].max(); o = przyrost(s)[598:640].max(); print("skok głośności co 50 ms %s: %.1f dB (w całym utworze 99%% poniżej %.1f), najsilniejszy atak %.0f (w utworze 99%%: %.0f)" % ("5 ms spóźnienia" if d else "równo", a, np.percentile(k(w[w > -60]), 99), o, np.percentile(przyrost(y[:N]), 99)), end="; " if not d else "\n")


# ------------------------------------------------------------------ obrazek
def rysuj(nazwa, x, P, f, T, TW, takt):
    W, H = 1700, 1180; im = Image.new("RGB", (W, H), (18, 20, 28)); d = ImageDraw.Draw(im); F = ImageFont.truetype("arial.ttf", 17); L = W - 90; dl = len(x) / R
    s, m = okna(x, 3.0), okna(x, 0.4); Y = lambda v: 200 - (np.clip(v, -34, -10) + 34) / 24 * 170
    for v in (-30, -24, -18, -12): d.line([(70, Y(v)), (70 + L, Y(v))], (52, 56, 70)); d.text((20, Y(v) - 10), str(v), (150, 150, 160), F)
    for q, k, o in ((m, (90, 110, 150), 0.2), (s, (255, 205, 80), 1.5)): d.line([(70 + (i * 0.1 + o) / dl * L, float(Y(v))) for i, v in enumerate(q)], k, 2)
    d.text((80, 6), "%s: głośność (żółte: okno 3 s, niebieskie: 0,4 s), LUFS" % nazwa, (230, 230, 235), F)
    n = 460; os_ = 40 * (16000 / 40) ** (np.arange(n) / n); ix = np.searchsorted(f, os_); S = db(np.stack([P[:, max(1, a - (b - a) // 2):max(a + 1, b)].max(1) for a, b in zip(ix, np.append(ix[1:], ix[-1] + 2))], 0)); S = np.clip((S + 95) / 65, 0, 1); C = np.stack([np.clip(S * 2.2 - 0.6, 0, 1), np.clip(S * 1.7 - 0.8, 0, 1) + 0.15 * S, np.clip(1.5 * S, 0, 1) * (1 - 0.7 * S) + 0.1], -1); im.paste(Image.fromarray((C[::-1] * 255).astype(np.uint8)).resize((L, n), Image.BILINEAR), (70, 230))
    for v in (100, 250, 500, 1000, 2000, 5000, 10000): y = 230 + n - math.log(v / 40) / math.log(400) * n; d.line([(62, y), (70, y)], (200, 200, 200)); d.text((8, y - 10), str(v), (170, 170, 180), F)
    for i in range(0, int(dl / takt), 4): X = 70 + i * takt / dl * L; d.line([(X, 222), (X, 230)], (220, 220, 220)); d.text((X + 2, 206), str(i), (170, 170, 180), F)
    Y = lambda v: 1130 - (np.clip(v, -75, -15) + 75) / 60 * 390; X = lambda p: 70 + math.log(p / 36) / math.log(500) * L
    for v in (-70, -60, -50, -40, -30, -20): d.line([(70, Y(v)), (70 + L, Y(v))], (52, 56, 70)); d.text((20, Y(v) - 10), str(v), (150, 150, 160), F)
    for p in PASMA[::3]: d.text((X(p) - 14, 1136), "%g" % float("%.2g" % p), (170, 170, 180), F)
    d.rectangle([X(2000), 742, X(5000), 1130], (34, 30, 40))
    for q, k in ((TW, (120, 200, 255)), (T, (255, 205, 80))): d.line([(X(p), float(Y(v))) for p, v in zip(PASMA, q)], k, 3)
    d.text((80, 712), "widmo tercjowe przy tej samej głośności: żółte %s, niebieskie muzyka odcinka 4; ciemne pole 2–5 kHz" % nazwa, (230, 230, 235), F); im.save(os.path.join(ROB, nazwa + "_pomiary.png"))


def wzorzec():  # muzyka odcinka 4 sprowadzona do −18 LUFS
    x = miks.czytaj(WZOR); x = x * 10 ** ((miks.CEL - miks.lufs(x)) / 20); P, f = widmo(x); return x, P, f


def main(nazwa, w, szkic):
    K = KRAINY[nazwa]; bpm = K["bpm"]; spis = json.load(open(os.path.join(ROB, nazwa + "_nuty.json"), encoding="utf-8")); x = np.load(os.path.join(ROB, nazwa + ".npy")).astype(np.float64); N = len(x)
    if szkic: y = np.concatenate([x, x[:int(miks.ZAKLADKA * R)]])
    else:
        p = os.path.join(CEL, "crycket11_" + nazwa + ".ogg"); y = miks.czytaj(p); a, b = x[R:3 * R, 0], y[R - 200:3 * R + 200, 0]; k = np.correlate(b, a, "valid"); print("%s: %.2f MB, %.3f s, przesunięcie po kodowaniu %d próbek" % (os.path.basename(p), os.path.getsize(p) / 1e6, len(y) / R, int(np.argmax(k)) - 200)); x = y[:N]
    s, m = okna(np.concatenate([x[-3 * R:], x]), 3.0), okna(x, 0.4); P, f = widmo(x); _, PW, fw = w; T, TW = tercje(P, f), tercje(PW, fw); g = -18 - miks.lufs(x)
    print("%s: %.1f LUFS, szczyt %.2f dB (między próbkami), w oknach 3 s od %.1f do %.1f (LRA %.1f), najgłośniejsze 0,4 s %.1f" % (nazwa, miks.lufs(x), szczyt(x), s.min(), s.max(), zakres(x), m.max()))
    print("  2–5 kHz względem całości: średnio %.1f dB, w 5%% chwil ponad %.1f, najwięcej %.1f; muzyka odcinka 4: %.1f, %.1f, %.1f" % (*przenikliwe(P, f), *przenikliwe(PW, fw)))
    r = T - TW; r -= r[(PASMA > 90) & (PASMA < 7000)].mean(); print("  kształt widma minus odcinek 4 (dB):", "  ".join("%g:%+.0f" % (float("%.2g" % p), v) for p, v in zip(PASMA, r)))
    print("  szorstkość: %.1f średnio, %.1f w najgorszych 5%%; odcinek 4: %.1f i %.1f" % (*szorstkosc(P, f), *szorstkosc(PW, fw)))
    sc = np.load(os.path.join(ROB, nazwa + "_sciezki.npz")); G = {q: telefon(sc[q].astype(np.float64)) for q in sc.files}; mel = G["melodia"]; resz = sum(v for q, v in G.items() if q != "melodia"); em, er = okna(mel, 0.4), okna(resz, 0.4); gra = em > np.percentile(em, 95) - 14; t = telefon(x)
    print("  telefon (od 250 Hz): całość traci %.1f dB, melodia %+.1f dB nad resztą, gdy gra (10%% chwil poniżej %+.1f)" % (miks.lufs(x) - miks.lufs(t), np.median((em - er)[gra]), np.percentile((em - er)[gra], 10)))
    ud = czasy(spis, K, N, len(x) / R); a, b = melodia(x, spis, ud), melodia(t, spis, ud); print("  melodia najmocniejsza w miksie: %d%% nut, w pierwszej dwójce %d%%; na telefonie %d%% i %d%% (z %d nut); gra przez %d%% czasu" % (100 * a[1] / a[0], 100 * a[2] / a[0], 100 * b[1] / b[0], 100 * b[2] / b[0], a[0], 100 * gra.mean()))
    a, b = rytm(x, bpm), rytm(t, bpm); print("  rytm: ataki na siatce %.1f × silniejsze niż między nutami, powtarzalność co ćwierć %.2f; na telefonie %.1f × i %.2f" % (*a, *b))
    print("  strój zagranej melodii: środek %+.0f ct, 90%% nut bliżej niż %.0f ct (z %d); w mono (telefon) ubywa %.1f dB" % (*stroj(sc["melodia"].astype(np.float64), spis, ud), miks.lufs(x) - miks.lufs(np.repeat(x.mean(1, keepdims=True), 2, 1))))
    if "--czesci" in sys.argv: czesci({q: sc[q].astype(np.float64) for q in sc.files}, round(len(x) / R * bpm / 240), N)
    q = trzaski(x); q = [v for v in q if np.abs((ud - v + N / R / 2) % (N / R) - N / R / 2).min() > 0.012]; print("  trzaski poza atakami nut i bębnów: %d%s" % (len(q), " w sekundach " + " ".join("%.2f" % v for v in q[:12]) if q else "")); szew(y, N)
    rysuj(nazwa, x, P, f, T + g, TW, 240 / bpm)


if __name__ == "__main__":
    A = [a for a in sys.argv[1:] if not a.startswith("--")] or list(KRAINY); W = wzorzec()
    for n in A: main(n, W, "--szkic" in sys.argv)
