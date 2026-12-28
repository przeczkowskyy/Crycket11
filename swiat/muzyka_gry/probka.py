# -*- coding: utf-8 -*-
"""Próbka do odsłuchu: plac → przejście → boisko → strzał z prawdziwymi dźwiękami gry → refren. Muzyka jest odkodowana z gotowych plików ogg, a jej głośność, ściszanie i ogranicznik są takie jak w grze.
    PYTHONUTF8=1 python -B swiat/muzyka_gry/probka.py              → robocze/muzyka_gry/probka.mp4 (AAC, na telefon) i probka_komputer.mp4 (MP3, dla VS Code)
    PYTHONUTF8=1 python -B swiat/muzyka_gry/probka.py --dzwiek     → tylko dźwięk i jego pomiary
Obrazy (zrzuty ze Studio i film strzału) leżą tylko na komputerze, w robocze/."""
import json, math, os, re, subprocess, sys
os.environ.setdefault("OMP_NUM_THREADS", "2"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "2")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cv2, numpy as np  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402
import miks, pomiary  # noqa: E402
from brzmienia import KOR, R  # noqa: E402
from krainy import KRAINY  # noqa: E402
cv2.setNumThreads(2); ROB = os.path.join(KOR, "robocze"); CEL = os.path.join(ROB, "muzyka_gry"); ARK = os.path.join(KOR, "assets", "audio", "arkusz"); FILM = os.path.join(ROB, "runda7", "lew", "lew_caly_strzal.mp4")
GLOSNOSC, SILA, SCISZENIE, PODGLOS = 0.30, 1.15, 0.05, 5.0  # głośność muzyki w grze (Muzyka.luau), torów strzału (Dzwiek.luau), muzyki w czasie strzału; o ile dB głośniejszy jest cały film (dalej ogranicznik, jak w grze)
KL, W, H = 30, 1280, 720; TP, TB = 240 / KRAINY["plac"]["bpm"], 240 / KRAINY["boisko"]["bpm"]
PRZEJSCIE = 13.5 * TP; STRZAL = PRZEJSCIE + 6 * TB; DL_STRZALU = 7.967; REFREN = STRZAL + DL_STRZALU + 0.05; KONIEC = REFREN + 9 * TB


def tor(nazwa):  # tor strzału z arkuszy gry; gdy jest w dwóch, gra nowszy
    t = open(os.path.join(KOR, "zrodla", "klient", "Dzwiek.luau"), encoding="utf-8").read(); m = [(q[1], re.search(r"\b%s = \{ ([\d.]+), ([\d.]+) \}" % nazwa, q[2])) for q in re.finditer(r"local TORY(\d?) = \{(.*?)\n\}", t, re.S)]; nr, m = [q for q in m if q[1]][-1]
    return miks.czytaj(os.path.join(ARK, "crycket11_pojedynki%s.ogg" % nr))[int(float(m[1]) * R):int((float(m[1]) + float(m[2])) * R)]


def dzwiek():
    x = np.zeros((int(KONIEC * R), 2)); t = np.arange(len(x)) / R; sz = 0.06
    def wloz(m, od, do, gdzie):  # takty od–do; skróty na kreskach taktowych, 60 ms przejścia
        a, b = int(od * R), int((do + sz) * R); y = m[a:b].copy(); k = int(sz * R); u = np.linspace(0, 1, k)[:, None]; y[:k] *= np.sqrt(u) if gdzie > 0 and od > 0 else 1; y[-k:] *= np.sqrt(1 - u); i = int(gdzie * R); y = y[:max(0, len(x) - i)]; q = np.zeros_like(x); q[i:i + len(y)] = y; return q
    P, B = (miks.czytaj(os.path.join(KOR, "assets", "audio", "muzyka", "crycket11_%s.ogg" % n)) for n in ("plac", "boisko"))
    plac = wloz(P, 0, 8 * TP, 0) + wloz(P, 20 * TP, 26 * TP, 8 * TP); boisko = wloz(B, 0, 2 * TB, PRZEJSCIE) + wloz(B, 4 * TB, 8 * TB + DL_STRZALU + 0.05, PRZEJSCIE + 2 * TB) + wloz(B, 23 * TB, 32 * TB, REFREN)
    u = np.clip((t - PRZEJSCIE) / 1.0, 0, 1)[:, None]; cicho = np.interp(t, [STRZAL - 0.3, STRZAL, REFREN, REFREN + 1.2], [1, SCISZENIE, SCISZENIE, 1])[:, None]; muz = GLOSNOSC * (plac * (1 - u) + boisko * u) * cicho * np.interp(t, [KONIEC - 1.8, KONIEC], [1, 0])[:, None]
    s = SILA * (tor("lew_Gol") + tor("twierdza_Gol")); i = int(STRZAL * R); strz = np.zeros_like(x); strz[i:i + len(s)] = s[:len(x) - i]; y = miks.ogranicz((muz + strz) * 10 ** (PODGLOS / 20), 10 ** (-1.2 / 20)); a, b = int(STRZAL * R), int((STRZAL + 8.3) * R)
    print("w grze: plac %.1f LUFS, boisko (refren) %.1f, strzał %.1f (najgłośniejsze 0,4 s %.1f); muzyka pod strzałem %.1f" % (miks.lufs(muz[:int(PRZEJSCIE * R)]), miks.lufs(muz[int((REFREN + 2) * R):int((KONIEC - 2) * R)]), miks.lufs(strz[a:b]), pomiary.okna(strz[a:b], 0.4).max(), np.median(pomiary.okna(muz[a + R // 2:b - R], 0.4))))
    print("ogranicznik w filmie zbiera ze strzału %.1f dB, w grze %.1f" % tuple(g + miks.lufs(strz[a:b]) - miks.lufs(miks.ogranicz(strz[a:b] * 10 ** (g / 20), s_)) for g, s_ in ((PODGLOS, 10 ** (-1.2 / 20)), (0, 1.0)))); print("film: %.2f s, plac %.1f LUFS, strzał %.1f, refren %.1f, szczyt %.2f dB" % (len(y) / R, miks.lufs(y[:int(PRZEJSCIE * R)]), miks.lufs(y[a:b]), miks.lufs(y[int((REFREN + 2) * R):int((KONIEC - 2) * R)]), pomiary.szczyt(y))); return y


# ------------------------------------------------------------------ obraz
def napis(t, px, sk, kol, obw=(24, 18, 44)):  # litery z pikseli: mała czcionka bez wygładzania, powiększona sk razy, z ciemnym obrysem
    f = ImageFont.truetype("verdanab.ttf", px); w = int(f.getlength(t) * 1.06) + 10; m = Image.new("L", (w, px + 8), 0); d = ImageDraw.Draw(m); d.fontmode = "1"; d.text((2, 2), t, 255, f); a = np.array(m) > 0; a = a[:, :np.flatnonzero(a.any(0)).max() + 3]; o = np.zeros_like(a)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1): o |= np.roll(np.roll(a, dy, 0), dx, 1)
    z = np.zeros((*a.shape, 4), np.uint8); z[o] = (*obw, 255); z[a] = (*kol, 255); return np.repeat(np.repeat(z, sk, 0), sk, 1)


def naloz(k, z, x, y):
    x, y = int(x), int(y); h, w = min(z.shape[0], H - y), min(z.shape[1], W - x); q = z[:h, :w]; a = q[..., 3:].astype(np.float32) / 255; p = k[y:y + h, x:x + w]; p[:] = (p * (1 - a) + q[..., :3] * a).astype(np.uint8)


def tlo(plik):  # zrzut przycięty do 16:9 z zapasem na powolny najazd
    im = cv2.cvtColor(cv2.imread(os.path.join(ROB, plik)), cv2.COLOR_BGR2RGB); h, w = im.shape[:2]; c = int(h * 16 / 9); x = (w - c) // 2; return cv2.resize(im[:, x:x + c], (1408, 792), interpolation=cv2.INTER_CUBIC)


SC = [(0, "sklep2/studio/p2.jpg"), (5.6, "samouczek/studio/t2.jpg"), (11.1, "sklep2/studio/s1_orbs.jpg"), (17.78, "samouczek/studio/u1.jpg"), (24.4, "samouczek/studio/z2.jpg"), (PRZEJSCIE + 0.5, "samouczek/studio/w2.jpg"), (PRZEJSCIE + 2 * TB, "samouczek/studio/q7.jpg"), (PRZEJSCIE + 4 * TB, "samouczek/studio/x1.jpg"), (REFREN, "samouczek/studio/z1.jpg"), (REFREN + 3 * TB, "samouczek/studio/q8.jpg"), (REFREN + 5 * TB, "samouczek/studio/w4.jpg"), (REFREN + 7 * TB, "sklep2/studio/w4.jpg")]
OP = [(0, "PLAC", "temat z naszych filmów, tu na koto", (255, 214, 92)), (8 * TP, "PLAC", "druga melodia: flet", (255, 214, 92)), (PRZEJSCIE + 0.5, "BOISKO", "bieg z piłką: ten sam temat, szybciej", (130, 224, 110)), (STRZAL - 0.05, "STRZAŁ", "muzyka milknie na czas pojedynku", (255, 140, 90)), (REFREN, "BOISKO", "refren: klaskanie z trybun i taiko", (130, 224, 110))]
CZ = [(0, PRZEJSCIE, "plac", (255, 214, 92)), (PRZEJSCIE, STRZAL, "boisko", (130, 224, 110)), (STRZAL, REFREN, "strzał", (255, 140, 90)), (REFREN, KONIEC, "boisko", (130, 224, 110))]


def film(y):
    m = np.concatenate([np.zeros(1024), y.mean(1), np.zeros(4096)]); f = np.fft.rfftfreq(2048, 1 / R); pr = 90 * (9000 / 90) ** (np.arange(29) / 28); ix = [(np.searchsorted(f, a), max(np.searchsorted(f, a) + 1, np.searchsorted(f, b))) for a, b in zip(pr, pr[1:])]; N = int(KONIEC * KL); slup = np.zeros(28); T = {p: tlo(p) for _, p in SC}; wys = 96
    N1 = {q: (napis(q[1], 13, 5, q[3]), napis(q[2], 12, 2, (255, 248, 230))) for q in OP}; gl = napis("proporcje głośności jak w grze", 11, 2, (196, 200, 224)); et = [napis(q[2], 10, 2, q[3]) for q in CZ]
    sf = subprocess.Popen(["ffmpeg", "-v", "error", "-i", FILM, "-vf", "scale=%d:%d" % (W, H), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE); ost = None
    wav = os.path.join(CEL, "probka.wav"); subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", "-", "-c:a", "pcm_s16le", wav], input=y.astype(np.float32).tobytes(), check=True); ob = os.path.join(CEL, "probka_obraz.mp4")
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(KL), "-i", "-", "-c:v", "libx264", "-threads", "2", "-preset", "fast", "-crf", "21", "-maxrate", "2800k", "-bufsize", "5600k", "-pix_fmt", "yuv420p", ob], stdin=subprocess.PIPE)
    for i in range(N):
        t = i / KL; j = max(n for n, q in enumerate(SC) if q[0] <= t)
        if STRZAL <= t < STRZAL + DL_STRZALU:
            b = sf.stdout.read(W * H * 3); ost = np.frombuffer(b, np.uint8).reshape(H, W, 3) if len(b) == W * H * 3 else ost; k = ost.copy()
        else:
            od = SC[j][0]; do = SC[j + 1][0] if j + 1 < len(SC) else KONIEC; u = (t - od) / max(1e-3, do - od); z = 1.10 - 0.07 * u if j % 2 else 1.03 + 0.07 * u; s = W / 1408 * z; k = cv2.warpAffine(T[SC[j][1]], np.array([[s, 0, W / 2 - 704 * s + (u - 0.5) * 22 * (1 if j % 2 else -1)], [0, s, H / 2 - 396 * s]], np.float32), (W, H), flags=cv2.INTER_LINEAR)
        k[H - wys - 40:H] = (k[H - wys - 40:H] * 0.07 + np.array([20, 16, 44]) * 0.93).astype(np.uint8); k[H - wys - 44:H - wys - 40] = (240, 190, 70); k[H - wys - 48:H - wys - 44] = (96, 52, 24)
        q = max((q for q in OP if q[0] <= t), key=lambda q: q[0]); a, b = N1[q]; dy = 26 * max(0, 1 - (t - q[0]) / 0.18) ** 2; naloz(k, a, 34, H - wys - 54 + dy); naloz(k, b, 40, H - 58 + dy * 0.4); naloz(k, gl, W - gl.shape[1] - 26, 18)
        w = np.abs(np.fft.rfft(m[int(t * R):int(t * R) + 2048] * np.hanning(2048))); v = np.array([w[a:b].max() for a, b in ix]) * np.linspace(0.7, 2.6, 28); slup = np.maximum(np.clip((20 * np.log10(v + 1e-6) + 12) / 54, 0, 1), slup - 0.07)
        for c, h in enumerate(slup):  # słupki z klocków
            for r in range(int(round(h * 8))): X, Y = W - 40 - (28 - c) * 17, H - 52 - r * 10; k[Y:Y + 8, X:X + 14] = ((255, 206, 84), (255, 160, 70), (240, 96, 120))[min(2, r // 3)]; k[Y:Y + 2, X:X + 14] = (255, 236, 180)
        for (a_, b_, _, kol), e in zip(CZ, et):  # pasek czasu
            xa, xb = int(34 + a_ / KONIEC * (W - 68)), int(34 + b_ / KONIEC * (W - 68)) - 4; k[H - 24:H - 12, xa:xb] = np.array(kol) * (0.95 if a_ <= t < b_ else 0.38)
        X = int(34 + t / KONIEC * (W - 68)); k[H - 30:H - 6, X - 2:X + 3] = (255, 255, 255)
        if t < 0.25: k = (k * (t / 0.25)).astype(np.uint8)
        if t > KONIEC - 0.6: k = (k * max(0, (KONIEC - t) / 0.6)).astype(np.uint8)
        p.stdin.write(k.tobytes())
    p.stdin.close(); p.wait(); sf.stdout.close(); sf.kill()
    for nazwa, kod in (("probka", ["-c:a", "aac", "-b:a", "192k"]), ("probka_komputer", ["-c:a", "libmp3lame", "-b:a", "192k"])): c = os.path.join(CEL, nazwa + ".mp4"); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", ob, "-i", wav, "-c:v", "copy", *kod, "-shortest", "-map_metadata", "-1", "-movflags", "+faststart", c], check=True); print(c, "%.1f MB" % (os.path.getsize(c) / 1e6))
    os.remove(ob); os.remove(wav)


def petle():  # całe utwory głośno, z powrotem na początek pętli na końcu: po to, żeby usłyszeć samo miejsce zapętlenia
    for n in ("plac", "boisko"):
        y = miks.czytaj(os.path.join(KOR, "assets", "audio", "muzyka", "crycket11_%s.ogg" % n)); N = len(y) - int(miks.ZAKLADKA * R); k = int(0.35 * R); u = np.linspace(0, 1, k)[:, None]; z = np.concatenate([y[:N], y[N:N + k] * (1 - u) + y[:k] * u, y[k:15 * R]]); z[-2 * R:] *= np.linspace(1, 0, 2 * R)[:, None]; c = os.path.join(CEL, n + "_cala_petla.mp3"); subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", "-", "-c:a", "libmp3lame", "-b:a", "192k", c], input=(z * 10 ** (3 / 20)).clip(-0.98, 0.98).astype(np.float32).tobytes(), check=True); print(c, "%.1f s, powrót na początek w %.1f s, %.1f MB" % (len(z) / R, N / R, os.path.getsize(c) / 1e6))


if __name__ == "__main__":
    y = dzwiek(); np.save(os.path.join(CEL, "probka.npy"), y.astype(np.float32))
    if "--dzwiek" not in sys.argv: film(y); petle()
