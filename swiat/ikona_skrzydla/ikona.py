# -*- coding: utf-8 -*-
"""Ikona strzału BUTTERFLY EFFECT z Blendera, bez generatora obrazów (prośba Pawła, 27.12.2026): kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
python -B swiat/ikona_skrzydla/ikona.py [--probki 96]   → assets/raw/Crycket11/mix33_skille.png (arkusz dla narzedzia/mix/ui.py), robocze/ikona_skrzydla/ (scena .blend i obrazek do pokazania)
Rysunki: wzory.py, bryły i światło: scena.py. Blender tylko z zamkiem (narzedzia/zamek.py)."""
import os, subprocess, sys
import numpy as np
from PIL import Image, ImageFilter
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import wzory as W  # noqa: E402
sys.stdout.reconfigure(encoding="utf-8")
ROB = os.path.join(KOR, "robocze", "ikona_skrzydla")
ARK = os.path.join(KOR, "assets", "raw", "Crycket11", "mix33_skille.png")
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
BOK, BOK2, BOK3 = 30, 20, 30  # klocek kafla, przycisku i mini ikony w pikselach arkusza
MAR = 24
SZ, WYS = MAR * 4 + 32 * BOK + 54 * BOK2 + 13 * BOK3, MAR * 2 + 32 * BOK
hx = lambda s: tuple(int(s[i:i + 2], 16) / 255 for i in (0, 2, 4))
RAMA, GLADKIE = "RJCO", "xyorwsbk"  # ramka z długich klocków; oczy i piłka gładkie, z połyskiem
rng = np.random.default_rng(5)


def klocki():
    k = []

    def daj(x0, gora, bok, i, j, sz, wy, z, b, sw, wyp, pol):  # i, j: lewy górny klocek
        g = 1 + rng.uniform(-.025, .025) * (not pol)
        k.append((x0 + (i + sz / 2) * bok, WYS - gora - (j + wy / 2) * bok, sz * bok, wy * bok, z * bok * .42, *(min(1, v * g) for v in b), sw, wyp, pol))
    a = W.kafel()
    wziete = set()
    for j in range(32):  # ramka: belki po cztery klocki, na bokach pionowo
        for i in range(32):
            z = a[j][i]
            if z not in RAMA or (i, j) in wziete:
                continue
            pion = i < 3 or i > 28
            n = 1
            while n < 4 and (i if pion else i + n) < 32 and (j + n if pion else j) < 32 and a[j + n if pion else j][i if pion else i + n] == z and ((i, j + n) if pion else (i + n, j)) not in wziete:
                n += 1
            wziete |= {(i, j + q) if pion else (i + q, j) for q in range(n)}
            daj(MAR, MAR, BOK, i, j, 1 if pion else n, n if pion else 1, W.B[z][1], hx(W.B[z][0]), 0, 0, 0)
    for j in range(32):
        for i in range(32):
            z = a[j][i]
            if z != " " and z not in RAMA:
                b, wys, sw = W.B[z]
                daj(MAR, MAR, BOK, i, j, 1, 1, wys, hx(b), sw, z not in GLADKIE, z in GLADKIE)
    bar, wys, sw = W.obrecz()
    x0 = MAR * 2 + 32 * BOK
    for j in range(42):
        for i in range(54):
            daj(x0, MAR, BOK2, i, j, 1, 1, wys[j, i], tuple(bar[j, i] / 255), sw[j, i], wys[j, i] < 2.1, wys[j, i] >= 2.1)
    x0 += MAR + 54 * BOK2
    for j, w in enumerate(W.tab(W.MALA)):
        for i, z in enumerate(w):
            b, h, s = W.B[z]
            daj(x0, MAR, BOK3, i, j, 1, 1, h, hx(b), s, z not in GLADKIE, z in GLADKIE)
    return np.array(k, float)


def main():
    probki = sys.argv[sys.argv.index("--probki") + 1] if "--probki" in sys.argv else "96"
    os.makedirs(ROB, exist_ok=True)
    k = klocki(); np.savez(os.path.join(ROB, "klocki.npz"), k=k)
    surowy = os.path.join(ROB, "ikona.png")
    r = subprocess.run([BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", os.path.join(ROB, "klocki.npz"), surowy, str(SZ), str(WYS), probki], capture_output=True, text=True, encoding="utf-8", errors="replace")
    if "GOTOWE" not in r.stdout:
        sys.exit((r.stdout + r.stderr)[-3000:])
    im = Image.open(surowy).convert("RGBA")
    a = np.asarray(im).copy(); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); a[a[..., 3] == 0] = 0  # ostry brzeg, jak na innych arkuszach
    Image.fromarray(a).save(ARK, optimize=True)
    # do pokazania: kafel na ciemnym tle z poświatą oczu
    kafel = im.crop((0, 0, MAR * 2 + 32 * BOK, WYS)); t = Image.new("RGBA", kafel.size, (18, 22, 44, 255)); t.alpha_composite(kafel); q = np.asarray(t.convert("RGB")).astype(np.float32) / 255
    jasne = np.clip(q - .62, 0, 1) * (q.max(-1, keepdims=True) - q.min(-1, keepdims=True))
    g = sum(np.asarray(Image.fromarray((np.clip(jasne * 2, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(s))).astype(np.float32) / 255 for s in (10, 30, 60))
    Image.fromarray((np.clip(1 - (1 - q) * (1 - np.clip(g * .5, 0, 1)), 0, 1) * 255).astype(np.uint8)).save(os.path.join(ROB, "ikona_duza.png"))
    print("klocków %d, arkusz %d × %d → %s" % (len(k), SZ, WYS, ARK))


if __name__ == "__main__":
    main()
