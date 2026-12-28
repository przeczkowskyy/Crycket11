# -*- coding: utf-8 -*-
"""Ikona strzału premium MIDAS PAW z Blendera, bez generatora obrazów: kafel 32 × 32, obraz na okrągły przycisk 54 × 42 i mini ikona 13 × 13, wszystko z klocków.
Znak: złota łapa z rubinowymi opuszkami w koronie, na malinowych promieniach. Kształt łapy ten sam co na banerze i w grze (ksztalt.py); bryły i światło: swiat/ikona_skrzydla/scena.py.
PYTHONUTF8=1 python -B swiat/midas/ikona.py [plasko] [--probki 96]   plasko: sam rysunek bez Blendera (robocze/sklep2/midas/ikona/plasko.png)
→ assets/raw/Crycket11/mix35_midas.png (arkusz dla narzedzia/mix/ui.py: 1 = kafel, 2 = przycisk, 3 = mini), robocze/sklep2/midas/ikona/. Blender tylko z zamkiem."""
import os, subprocess, sys
import numpy as np
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import ksztalt as K  # noqa: E402

ROB = os.path.join(KOR, "robocze", "sklep2", "midas", "ikona")
ARK = os.path.join(KOR, "assets", "raw", "Crycket11", "mix35_midas.png")
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
BOK, BOK2, BOK3, MAR = 30, 20, 30, 24  # klocek kafla, przycisku i mini ikony w pikselach arkusza; margines
SZ, WYS = MAR * 4 + 32 * BOK + 54 * BOK2 + 13 * BOK3, MAR * 2 + 32 * BOK
hexy = K.hexy
Z, R = K.ZLOTO, K.RUBIN
# znak: (barwa, wysokość klocka, świecenie, gładki)
B = {"0": (Z[0], 2.6, .55, 0), "1": (Z[1], 2.4, .40, 0), "2": (Z[2], 2.1, .28, 0), "3": (Z[3], 1.7, .14, 0), "4": (Z[4], 1.3, .05, 0), "5": (Z[5], 1.0, 0, 0),
     "a": (R[0], 3.2, .50, 1), "b": (R[1], 3.0, .42, 1), "c": (R[2], 2.8, .34, 1), "d": (R[3], 2.5, .20, 1), "e": (R[4], 2.2, .08, 1),
     "q": ("231C40", 2.6, 0, 1), "v": ("C9D2F2", 2.6, .05, 1), "u": ("97A2D4", 2.4, 0, 1), "k": (K.KRESKA, .7, 0, 0), "w": ("FFFFFF", 3.2, .5, 1),
     "J": ("FFF3B4", 3.4, .22, 1), "R": ("FFCB3C", 3.2, .10, 1), "C": ("D47A10", 3.0, 0, 1), "O": ("4A0C26", 1.2, 0, 1)}
KORONA = [".1....0....2.", "12...010...23", "122.02120.233", "1222222322334", "12c22bab22c34", "2333333333344"]
PILKA = ["....wwqqw....", "..wwwqqqwww..", ".wwwwwqqwwwv.", ".wwwwwwwwwwv.", "qqwwwqqqwwvqq", "qqwwqqqqqwvqq", "qwwwqqqqqwwvq", "wwwwwqqqwwwvv", "wwwwwwwwwwwvv", ".wqqwwwwqqvv.", ".wqqqwwqqqvu.", "..vqqwvqquu..", "....vvuuu...."]  # zwykła piłka; złota ma ten sam rysunek innymi barwami


def puste(h, s):
    return np.full((h, s), " ")


def promienie(h, s, cx, cy, ile=24, faza=0., gest=1.):
    """Malinowe promienie w schodkach: jasny róż przy łapie, wino na brzegu; → barwy (h, s, 3), wysokości, świecenie"""
    y, x = np.mgrid[:h, :s] + 0.
    d = np.hypot(x - cx, (y - cy) * 1.05); kat = (np.degrees(np.arctan2(y - cy, x - cx)) + faza) % 360
    jasny = (kat // (360 / ile) % 2 > 0); m = d / max(cx, cy) * gest
    st = lambda p, b: np.array([hexy(q) for q in b])[np.searchsorted(p, m)]
    pr = (.55, .78, 1.02, 1.25)
    a, b = st(pr, ("F0447A", "C8285E", "981A4C", "6C1040", "480A34")), st(pr, ("FF86A4", "FF5C82", "E03468", "A82050", "701244"))
    return np.where(jasny[..., None], b, a), np.where(jasny, .7, .2), np.where(jasny, .22, .08)


def lapa(h, s, cx, cy, u, kreska=.085, progi=(1.02, .90, .72, .52, .33), dookola=True):
    """Łapa z ksztalt.py na siatce klocków; cx, cy: środek w klockach, u: ile klocków ma jednostka."""
    ss = 6; g = (np.arange(s * ss) + .5) / ss; w = (np.arange(h * ss) + .5) / ss
    X, Y = np.meshgrid((g - cx) / u, (cy - w) / u)
    z, q = K.wysokosc(X, Y); j = .10 + .95 * K.ton(z, X, Y, 1 / ss / u, (-.40, .56, .73), .34)
    sr = lambda a: a.reshape(h, ss, s, ss).mean((1, 3))
    cal, op, jj = sr(q["calosc"]), sr(q["opuszki"]), sr(j)
    t = K.stopien(jj, progi); o = puste(h, s)
    for i in range(h):
        for k in range(s):
            if cal[i, k] < 0:
                o[i, k] = "abcde"[min(4, max(0, t[i, k] - 0))] if op[i, k] < 0 else str(t[i, k])
                if 0 <= op[i, k] < .4 / u * 1.6:
                    o[i, k] = str(min(5, t[i, k] + 1))
            elif dookola and cal[i, k] < kreska * 11 / u:
                o[i, k] = "k"
    return o


def naloz(a, w, x, y, obrys=True):
    w = np.array([list(q) for q in w]) if isinstance(w, list) else w
    h, s = w.shape
    if obrys:
        p = np.pad(w != ".", 1)
        g = p.copy()
        for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            g |= np.roll(p, (dy, dx), (0, 1))
        for i, k in zip(*np.where(g & ~p)):
            if 0 <= y + i - 1 < a.shape[0] and 0 <= x + k - 1 < a.shape[1]:
                a[y + i - 1, x + k - 1] = "k"
    for i, k in zip(*np.where(w != ".")):
        if 0 <= y + i < a.shape[0] and 0 <= x + k < a.shape[1]:
            a[y + i, x + k] = w[i, k]
    return a


def zlozenie(tlo, znaki):
    bar, wys, sw = tlo; gl = np.zeros(wys.shape); bar, wys, sw = bar.copy(), wys.copy(), sw.copy()
    for i, k in zip(*np.where(znaki != " ")):
        b, h, s, g = B[znaki[i, k]]; bar[i, k], wys[i, k], sw[i, k], gl[i, k] = hexy(b), h, s, g
    return bar, wys, sw, gl


def kafel():
    """32 × 32: złota rama z klocków, rubiny w rogach, korona wychodzi ponad ramę; pusto = nan"""
    a = puste(32, 32)
    for i in range(3, 29):
        a[2, i], a[3, i], a[28, i], a[29, i] = "J", "R", "R", "C"
    for i in range(4, 28):
        a[i, 1], a[i, 2], a[i, 29], a[i, 30] = "J", "R", "R", "C"
    for x, y in ((3, 2), (28, 2), (3, 29), (28, 29)):
        a[y, x] = "R"
    for s in (5, 23):
        a[1, s:s + 4], a[30, s:s + 4] = "J", "C"
    a[30, 14:18] = "C"
    for s in (5, 14, 23):
        a[s:s + 4, 0], a[s:s + 4, 31] = "J", "C"
    rama = a != " "
    bar, wys, sw = promienie(24, 26, 12.5, 12.5, 20, 9, .74)
    sr = lapa(24, 26, 13, 13.4, 11.2)
    BR, HW, SW, GL = np.full((32, 32, 3), np.nan), np.zeros((32, 32)), np.zeros((32, 32)), np.zeros((32, 32))
    b, h, s, g = zlozenie((bar, wys, sw), sr)
    BR[4:28, 3:29], HW[4:28, 3:29], SW[4:28, 3:29], GL[4:28, 3:29] = b, h, s, g
    for x, y in ((3, 4), (4, 4), (3, 5)):  # rogi ramy od środka
        for X in (x, 31 - x):
            for Y in (y, 31 - y):
                a[Y, X] = "R"
    for X, Y in ((2, 3), (27, 3), (2, 26), (27, 26)):  # rubiny w rogach
        for q, (dx, dy) in zip("abcd", ((0, 0), (1, 0), (0, 1), (1, 1))):
            a[Y + dy, X + dx + (0 if X < 9 else 1)] = q
    naloz(a, KORONA, 9, 0)
    for i, k in zip(*np.where(a != " ")):
        c, hh, s_, g_ = B[a[i, k]]; BR[i, k], HW[i, k], SW[i, k], GL[i, k] = hexy(c), hh, s_, g_
    return BR, HW, SW, GL


def przycisk():
    """54 × 42: na okrągły przycisk strzału (otwór obręczy zostawia środek i zwęża się od 30. wiersza). Po lewej zwykła piłka, po prawej ta sama po dotknięciu: już ze złota."""
    t = promienie(42, 54, 26.5, 18.5, 28, 6)
    a = lapa(42, 54, 27, 20.6, 13.8, .07)
    zl = [[{"w": "0" if i < 3 and k < 7 else "1" if i + k < 9 else "2", "v": "3", "u": "4", "q": "4" if i + k < 15 else "5", ".": "."}[z] for k, z in enumerate(w)] for i, w in enumerate(PILKA)]
    naloz(a, [list(w) for w in PILKA], 1, 15); naloz(a, zl, 40, 15)
    naloz(a, KORONA, 20, 2)
    for x, y, z in ((8, 9, "1"), (9, 9, "2"), (8, 10, "2"), (9, 10, "3"), (43, 8, "1"), (44, 8, "2"), (43, 9, "2"), (44, 9, "3"), (14, 5, "0"), (39, 4, "0"), (5, 13, "1"), (48, 12, "0"), (37, 8, "1"), (15, 30, "2"), (38, 30, "2")):
        if a[y, x] == " ":
            a[y, x] = z
    return zlozenie(t, a)


MALA = [  # w 13 klockach łapa pod koroną zlewa się w plamę, a sama złota łapa to już znak Genezy: mini ikoną jest korona z rubinem
    ".............",
    "......0......",
    ".0....0....2.",
    ".10..010..22.",
    ".110.012.223.",
    ".11112b22223.",
    ".1c12bab22c3.",
    ".12222c22233.",
    ".23333333344.",
    ".............",
    ".12222222234.",
    ".............",
    "............."]


def mini():
    a = puste(13, 13); naloz(a, MALA, 0, 1)
    return zlozenie(promienie(13, 13, 6, 6.5, 16, 11, .72), a)


def rysunki():
    return ((kafel(), MAR, BOK), (przycisk(), MAR * 2 + 32 * BOK, BOK2), (mini(), MAR * 3 + 32 * BOK + 54 * BOK2, BOK3))


def klocki():
    rng = np.random.default_rng(5); k = []
    for (bar, wys, sw, gl), x0, bok in rysunki():
        for j, i in zip(*np.where(~np.isnan(bar[..., 0]))):
            g = 1 + rng.uniform(-.02, .02) * (not gl[j, i])
            k.append((x0 + (i + .5) * bok, WYS - MAR - (j + .5) * bok, bok, bok, wys[j, i] * bok * .42, *np.clip(bar[j, i] * g, 0, 1), sw[j, i], not gl[j, i], gl[j, i]))
    return np.array(k, float)


def plasko():  # szybki podgląd: rysunek bez brył, obok pomniejszenia do 64 i 32 pikseli
    im = Image.new("RGBA", (1500, 560), (30, 26, 60, 255)); x = 10
    for (bar, *_), _, _ in rysunki():
        h, s = bar.shape[:2]; q = np.zeros((h, s, 4), np.uint8); m = ~np.isnan(bar[..., 0]); q[m, :3] = np.clip(bar[m], 0, 1) * 255; q[m, 3] = 255
        i = Image.fromarray(q); im.alpha_composite(i.resize((s * 12, h * 12), 0), (x, 10)); im.alpha_composite(i.resize((s * 2, h * 2), 0), (x, 530 - h * 2 + 10)); x += s * 12 + 20
    p = os.path.join(ROB, "plasko.png"); im.convert("RGB").save(p); print(p)


def main():
    os.makedirs(ROB, exist_ok=True)
    if "plasko" in sys.argv:
        return plasko()
    probki = sys.argv[sys.argv.index("--probki") + 1] if "--probki" in sys.argv else "96"
    k = klocki(); np.savez(os.path.join(ROB, "klocki.npz"), k=k); surowy = os.path.join(ROB, "ikona.png")
    r = subprocess.run([BL, "-b", "--factory-startup", "-P", os.path.join(KOR, "swiat", "ikona_skrzydla", "scena.py"), "--", os.path.join(ROB, "klocki.npz"), surowy, str(SZ), str(WYS), probki], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if "GOTOWE" not in r.stdout:
        sys.exit((r.stdout + r.stderr)[-3000:])
    a = np.asarray(Image.open(surowy).convert("RGBA")).copy(); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); a[a[..., 3] == 0] = 0  # ostry brzeg, jak na innych arkuszach
    Image.fromarray(a).save(ARK, optimize=True)
    kaf = Image.open(surowy).convert("RGBA").crop((0, 0, MAR * 2 + 32 * BOK, WYS)); t = Image.new("RGBA", kaf.size, (18, 22, 44, 255)); t.alpha_composite(kaf); t.convert("RGB").save(os.path.join(ROB, "ikona_duza.png"))
    print("klocków %d, arkusz %d × %d → %s" % (len(k), SZ, WYS, ARK))


if __name__ == "__main__":
    main()
