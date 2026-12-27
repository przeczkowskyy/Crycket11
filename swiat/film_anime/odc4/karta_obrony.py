# -*- coding: utf-8 -*-
"""Odcinek 4: rysuje tabliczkę obrony NINE-TAIL GATE (九尾の門), siostrę karty strzału SUPERNOVA LION. Ta sama rama z żarówkami, te same znaki 24 × 24 i to samo pismo Silkscreen, tylko w fiolecie i złocie, w lustrzanym układzie (obrazek z lewej, napisy z prawej); zamiast rzadkości i szansy znaczek DEFENSE.
Rama pochodzi z karty lwa (karta_strzalu.png), Nine z klatki filmu (robocze/film_anime4/szkic/otwarcie/0078.png i jej maska), tarcza z ogonów jest policzona w klockach.
PYTHONUTF8=1 python -B swiat/film_anime/odc4/karta_obrony.py [podgląd.png]   → karta_obrony.png obok; wystarczy raz, gotowy plik zostaje w repo"""
import math, os, sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(os.path.dirname(TU)))
LEW = cv2.imread(os.path.join(TU, "karta_strzalu.png"))[..., ::-1].astype(np.float32); H, W = LEW.shape[:2]
R = 57; Y1 = H - 58  # grubość ramy, dolny brzeg środka
TLO, OBRYS = (31, 12, 68), (20, 5, 40)
ZLOTO, JASNE, MIOD, FIOLET = (255, 206, 84), (255, 242, 184), (208, 138, 36), (52, 18, 100)
KRZYWE = "九尾の門"
BITY = {  # 24 × 24, dwa piksele na kreskę, jak w narzedzia/mix/ui.py (tam jest już 九); kształty z Noto Sans CJK (OFL)
    "九": """
........................
........................
.........#..............
........###.............
........###.............
........###.............
........###.............
........###.............
..###############.......
..###############.......
........###....##.......
........##.....##.......
........##.....##.......
........##.....##.......
.......###.....##.......
.......###.....##.......
.......##......##.......
......###......##.......
......##.......##....#..
.....###.......##....##.
....###........##....##.
..####.........########.
.####...........######..
..#...............##....""",
    "尾": """
........................
...##################...
...##################...
...##..............##...
...##..............##...
...##################...
...##################...
...##.........#####.....
...##..#########........
...##..#####.##.........
...##........##..####...
...##..############.....
...##..#######..........
...##........##...####..
..##.........########...
..##..##########........
..##..#####..##.........
..##.........##.........
.###.........##......##.
.##..........##......##.
.##..........###....###.
##............########..
...............######...
........................""",
    "の": """
........................
........................
........................
.........#######........
......#############.....
.....#####.###.#####....
....####...##.....###...
...###.....##......###..
...##.....###......###..
..###.....###.......##..
..##......##........##..
..##......##........##..
..##.....###........##..
..##.....###........##..
..###....##........###..
..###...###........###..
...#######........###...
...######........####...
....####.......#####....
.............#####......
.............###........
........................
........................
........................""",
    "門": """
........................
.##########..##########.
.##########..##########.
.##......##..##......##.
.##......##..##......##.
.##########..##########.
.##########..##########.
.##......##..##......##.
.##......##..##......##.
.##########..##########.
.##########..##########.
.##..................##.
.##..................##.
.##..................##.
.##..................##.
.##..................##.
.##..................##.
.##..................##.
.##..................##.
.##..............##..##.
.##..............######.
.##...............####..
........................
........................"""}
ZNACZEK = """
###########
###########
##...+...##
##...+...##
##...+...##
##+++++++##
##...+...##
###..+..###
.##..+..##.
.###.+.###.
..#######..
....###....""".replace("+", "#")


def bity(t): return np.array([[z == "#" for z in r] for r in t.strip().split("\n")], bool)


def przebarw(a, odcien, nas, jas):  # ta sama jasność, inny odcień (stopnie): rama lwa → fiolet
    h = cv2.cvtColor(np.clip(a, 0, 255).astype(np.float32) / 255, cv2.COLOR_RGB2HSV); h[..., 0] = odcien; h[..., 1] = np.minimum(1, h[..., 1] * nas); h[..., 2] = np.minimum(1, h[..., 2] * jas); return cv2.cvtColor(h, cv2.COLOR_HSV2RGB) * 255


def wieksz(m, w, h):  # piksele rysunku na piksele karty, bez rozmycia
    return cv2.resize(np.kron(m, np.ones((8, 8) + (1,) * (m.ndim - 2), m.dtype)).astype(np.float32), (int(round(w)), int(round(h))), interpolation=cv2.INTER_AREA)


def poloz(k, kol, al, x, y):  # kol: barwa albo obraz, al: krycie 0–1
    h, w = al.shape[:2]; x, y = int(round(x)), int(round(y)); a, b, c, d = max(0, -x), max(0, -y), min(w, W - x), min(h, H - y); q = k[y + b:y + d, x + a:x + c]; kol = np.broadcast_to(np.float32(kol), (h, w, 3))
    q[:] = q + (kol[b:d, a:c] - q) * al[b:d, a:c, None]


# ------------------------------------------------------------------ rama z żarówkami
def rama():
    y, x = np.mgrid[0:H, 0:W]; g = [np.minimum(q, R) for q in (y, H - 1 - y, x, W - 1 - x)]; prof = [np.vstack([LEW[:R, 90], LEW[R, 90]]), np.vstack([LEW[:Y1 - 1:-1, 90][:R], LEW[Y1, 90]]), np.vstack([LEW[100, :R], LEW[100, R]]), np.vstack([LEW[100, :W - R - 1:-1][:R], LEW[100, W - R - 1]])]
    kto = np.argmin(np.stack(g), 0); k = np.zeros((H, W, 3), np.float32)
    for i in range(4): k = np.where((kto == i)[..., None], prof[i][g[i]], k)
    k = przebarw(k, 264, 0.92, 0.98); k[R:Y1, R:W - R] = TLO; return k


def zarowki(k):
    p = np.zeros((9, 9, 4), np.float32); p[0:9, 1:8] = p[1:8, 0:9] = (196, 130, 40, 0.78); p[1:8, 1:8] = (240, 176, 62, 1); p[2:7, 2:7] = (255, 212, 98, 1); p[3:6, 3:6] = (255, 253, 240, 1); p = wieksz(p, 57, 57)
    z = np.zeros((9, 9, 4), np.float32); z[1:8, 2:7] = z[2:7, 1:8] = (*OBRYS, 1); z[2:7, 2:7] = (92, 62, 156, 1); z[5:7, 2:7] = (66, 42, 120, 1); z[4, 4] = (46, 24, 92, 1); z = wieksz(z, 50, 50)
    s = [38 + 100.95 * i for i in range(14)]; w = [(x, 37, i not in (2, 6, 10)) for i, x in enumerate(s)] + [(x, 365, i not in (3, 7, 11)) for i, x in enumerate(s)] + [(38, 147, True), (38, 256, False), (1350, 147, False), (1350, 256, True)]
    for x, y, tak in w: q = p if tak else z; poloz(k, q[..., :3], q[..., 3], x - q.shape[1] / 2, y - q.shape[0] / 2)


# ------------------------------------------------------------------ tarcza z ogonów w klockach
BARWY = (((255, 248, 232), (255, 172, 40), (142, 74, 248), (178, 124, 255)), ((206, 178, 255), (226, 120, 24), (92, 42, 190), (92, 42, 190)))  # koniec, środek, nasada, tuż przy lisie: wieniec przedni i tylny


def tarcza(k, sx=345, sy=201, rx=300, ry=172, ile=12, b=12):  # dwa wieńce ogonów, tylny ciemniejszy i o pół ogona obrócony; szeroka jak bramka
    los = np.random.default_rng(9); x0 = R
    for i in range((752 - x0) // b):
        for j in range((Y1 - R) // b):
            X, Y = x0 + i * b, R + j * b; dx, dy = (X + b / 2 - sx) / rx, (Y + b / 2 - sy) / ry; d, t = math.hypot(dx, dy), math.atan2(dy, dx); kol = None
            for nr, (prom, prz) in enumerate(((0.94, 0.0), (1.04, 0.5))):
                f = (t / (2 * math.pi) * ile + prz) % 1 * 2 - 1; f = f if dx >= 0 else -f; dl = prom * (0.70 + 0.30 * (1 - abs(f) ** 1.7)); r = d / dl
                if r < 1: q = BARWY[nr]; kol = np.float32((40, 14, 88) if abs(f) > 0.80 and d > 0.32 else np.float32(q[0] if r > 0.90 else q[1] if r > 0.64 else q[2] if r > 0.36 else q[3]) * (1.04 if f < 0.3 else 0.84)); break
            if kol is None:  # tło: promienie i pojedyncze iskry z klocków
                if los.random() < 0.045 and X < 716: kol = np.float32([(255, 206, 84), (150, 90, 246), (255, 246, 230)][los.integers(3)]) * 0.9
                elif math.sin(t * 15) > 0.45 and X < 728: kol = np.float32((58, 24, 116))
                else: continue
            kol = kol * los.uniform(0.97, 1.03); q = k[Y:min(Y + b, Y1), X:X + b]; q[:] = kol; q[:2] = q[:, :2] = np.minimum(255, kol * 1.10 + 6); q[-2:] = q[:, -2:] = kol * 0.84
            if q.shape[0] == b: q[4:8, 4:8] = np.minimum(255, kol * 1.07 + 4)


def nine(k, sx=345, wys=300):  # wycięty z filmu, z grubym ciemnym konturem jak kotek na karcie lwa
    p = os.path.join(KOR, "robocze", "film_anime4", "szkic", "otwarcie", "0078.png"); a, m = cv2.imread(p)[..., ::-1], cv2.imread(p[:-4] + "_m.png")[..., 2]; a, m = a[100:545, 60:480], m[100:545, 60:480]; s = wys / a.shape[0]
    n, ety, st, _ = cv2.connectedComponentsWithStats((m > 127).astype(np.uint8)); m = np.where(np.isin(ety, [i for i in range(1, n) if st[i, 4] > 400]), m, 0).astype(np.uint8)
    a, m = (cv2.resize(q, None, fx=s, fy=s, interpolation=cv2.INTER_AREA) for q in (a, m)); m = cv2.copyMakeBorder(m, 8, 0, 8, 8, cv2.BORDER_CONSTANT); a = cv2.copyMakeBorder(a, 8, 0, 8, 8, cv2.BORDER_REPLICATE); g = cv2.GaussianBlur(cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13))), (0, 0), 0.7)
    h = min(a.shape[0], Y1 - R + 6); x = sx - a.shape[1] * 0.445; poloz(k, OBRYS, g[:h] / 255, x, Y1 - h); poloz(k, a[:h], m[:h] / 255, x, Y1 - h)


# ------------------------------------------------------------------ napisy
def znak(k, z, x, y, s):  # jasna góra kreski, ciemniejszy spód, ciemny obrys: tak jak znaki nazw w grze
    m = np.pad(bity(BITY[z]), 2); o = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0; kol = np.zeros(m.shape + (3,), np.float32); kol[:] = OBRYS; kol[m] = ZLOTO; kol[m & ~np.roll(m, 1, 0)] = JASNE; kol[m & ~np.roll(m, -1, 0)] = MIOD
    n = m.shape[0] * s; poloz(k, wieksz(kol, n, n), wieksz(o.astype(np.float32), n, n), x - 2 * s, y - 2 * s)


def pismo(tekst, gruby=False):  # Silkscreen piksel w piksel
    f = ImageFont.truetype(os.path.join(KOR, "narzedzia", "podglad", "czcionki", "Silkscreen-%s.ttf" % ("Bold" if gruby else "Regular")), 8); im = Image.new("1", (400, 20)); d = ImageDraw.Draw(im); d.fontmode = "1"; d.text((4, 4), tekst, fill=1, font=f); m = np.asarray(im); y, x = np.where(m); return m[y.min():y.max() + 1, x.min():x.max() + 1]


def napis(k, tekst, x, y, w, s, kol, obrys=None, gruby=False):  # wyśrodkowany w polu od x, szerokim na w
    m = np.pad(pismo(tekst, gruby), 1); a, b = m.shape[1] * s, m.shape[0] * s; x += (w - a) / 2
    if obrys: poloz(k, obrys, wieksz((cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0).astype(np.float32), a, b), x, y - s)
    poloz(k, kol, wieksz(m.astype(np.float32), a, b), x, y - s)


def rysuj():
    k = rama(); tarcza(k); nine(k); X, szer = 742, 566
    for i, z in enumerate(KRZYWE): znak(k, z, X + i * (szer - 24 * 5.4) / 3, 76, 5.4)
    napis(k, "NINE-TAIL GATE", X, 226, szer, 7.2, (255, 252, 246), OBRYS)
    k[282:342, X - 2:X + szer + 2] = k[286:338, X - 6:X + szer + 6] = OBRYS  # tabliczka: dwa odcienie złota jak PRIMAL ma dwie barwy
    k[288:312, X + 4:X + szer - 4] = (255, 214, 96); k[312:330, X + 4:X + szer - 4] = (250, 172, 48); k[330:336, X + 4:X + szer - 4] = (190, 112, 30); k[288:292, X + 4:X + szer - 4] = (255, 240, 178); napis(k, "DEFENSE", X + 44, 294, szer - 44, 6.6, FIOLET, gruby=True)
    t = bity(ZNACZEK).astype(np.float32); s = 4.2; poloz(k, FIOLET, wieksz(t, t.shape[1] * s, t.shape[0] * s), X + 96, 289)
    zarowki(k); return np.clip(k, 0, 255).astype(np.uint8)


if __name__ == "__main__":
    k = rysuj(); o = np.dstack([k[..., ::-1], np.full((H, W), 255, np.uint8)]); p = os.path.join(TU, "karta_obrony.png"); cv2.imwrite(p, o, [cv2.IMWRITE_PNG_COMPRESSION, 9]); print(p, o.shape)
    if len(sys.argv) > 1: cv2.imwrite(sys.argv[1], np.vstack([LEW[..., ::-1], k[..., ::-1]]))
