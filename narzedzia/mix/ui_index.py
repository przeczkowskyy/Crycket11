# -*- coding: utf-8 -*-
"""Banery okna PET INDEX: jeden plik C11Index.png, 3 kolumny po 280 × 36, w kolejności BANERY; gra powiększa je dwa razy, bez rozmycia.
PYTHONUTF8=1 python -B narzedzia/mix/ui_index.py <folder z widokami krain, poza repo>
Widok krainy to prawdziwe boisko z gry; gdy pliku <strefa>_k1.jpg nie ma w folderze, robi go narzedzia/podglad/podglad_strefy.py. Reszta banerów: promienie i ikony zwierzaków z atlasu.
Potem: narzedzia/wgraj_obrazki.py. Miejsca w pliku liczy Interfejs/Index.luau (BANER)."""
import os, re, subprocess, sys
import numpy as np
from PIL import Image, ImageEnhance
TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(os.path.dirname(TU))
OBR = os.path.join(C11, "assets", "processed", "Crycket11")
SZ, WY = 280, 36
STREFY = "trawa pustynia candy ocean wulkan kosmos lodowiec miasto olimp widmo smocza".split()
BANERY = STREFY + ["druzyna", "sekret", "kula", "klub", "wielkosci", "materialy"] + ["notes%d" % i for i in range(1, 12)] + ["nagrody"]
# notatniki: barwa jak w Interfejs/Index.luau (BARWY_N), dalej skille, które z nich wypadają
NOTESY = {
    1: ((30, 104, 226), "Dzwiek Klebek Czas Zycia Smok"), 2: ((190, 60, 120), "Dzwiek Klebek Czas Zycia Smok"), 3: ((214, 148, 24), "Klebek Czas Zycia Smok Lod"),
    4: ((30, 176, 186), "Lod Grom Rozdymka Pryzmat Feniks"), 5: ((226, 100, 30), "Grom Pryzmat Mlot Feniks Skrzydla"), 6: ((44, 74, 170), "Pryzmat Ufo Feniks Planety Lew"), 7: ((70, 176, 236), "Lew Kraken Wir Cien Sekret"),
    8: ((230, 50, 146), "Wir Cien Pixel Pociag Sekret"), 9: ((196, 172, 104), "Pociag Mech Ksiezyc Rydwan Sekret"), 10: ((84, 150, 58), "Rydwan Karty Lustro Szachy Sekret"), 11: ((196, 30, 50), "Szachy Poludnie Duchy Smoki Sekret"),
}
ATR = (24, 14, 52)
ATLAS = {m[1]: (m[2], *map(int, m[3].split(","))) for m in re.finditer(r'^\t(\w+) = \{ "(\w+)", (\d+, \d+, \d+, \d+),', open(os.path.join(C11, "zrodla", "wspolne", "Atlas.luau"), encoding="utf-8").read(), re.M)}


def strefa(n, folder):
    f = os.path.join(folder, n + "_k1.jpg")
    if not os.path.exists(f):
        subprocess.run([sys.executable, "-B", os.path.join(os.path.dirname(TU), "podglad", "podglad_strefy.py"), os.path.join(folder, n + ".jpg"), n, "0,16,60:0,9,-33:16", "0,30,95:0,10,-40:14", "--bezkota", "--roz", "1680x216", "--kol", "1"], check=True, stdout=subprocess.DEVNULL)
    im = Image.open(f).convert("RGB").resize((SZ, WY), Image.BOX)
    im = ImageEnhance.Contrast(ImageEnhance.Color(im).enhance(1.15)).enhance(1.12)
    return np.asarray(im.quantize(64, dither=Image.Dither.NONE).convert("RGB")).copy()


def ikona(n, wys=None):  # zwierzak z atlasu w pikselach rysunku
    s, x, y, w, h = ATLAS[n]
    im = Image.open(os.path.join(OBR, "C11%s.png" % s)).convert("RGBA").crop((x, y, x + w, y + h))
    k = 4
    im = im.resize((w // k, h // k), Image.NEAREST)
    if wys:
        im = im.resize((max(1, round(im.width * wys / im.height)), wys), Image.NEAREST)
    return np.asarray(im).copy()


def promienie(a, b, sx=0.5, ile=26):  # dwie barwy na zmianę, od dolnej krawędzi
    y, x = np.mgrid[0:WY, 0:SZ]
    k = np.floor((np.arctan2(WY * 1.6 - y, x - SZ * sx) / np.pi) * ile).astype(int) % 2
    w = np.where(k[..., None] == 0, a, b).astype(float)
    return (w * (1.12 - 0.35 * (y // 6 / 6))[..., None]).clip(0, 255).astype(np.uint8)


def wklej(w, r, sx, dol, barwa=None, cien=False):  # sx: środek, dol: dolny brzeg
    x0, y0 = round(sx - r.shape[1] / 2), dol - r.shape[0]
    for y, x in zip(*np.where(r[..., 3] > 0)):
        if 0 <= y0 + y < WY and 0 <= x0 + x < SZ:
            c = r[y, x, :3].astype(float)
            w[y0 + y, x0 + x] = ATR if cien else (c * np.array(barwa) / 255 if barwa else c)


def gwiazdki(w, ile, barwa, ziarno):
    l = np.random.default_rng(ziarno)
    for x, y in zip(l.integers(4, SZ - 4, ile), l.integers(2, WY - 3, ile)):
        w[y, x - 1:x + 2] = w[y - 1:y + 2, x] = barwa
        w[y, x] = (255, 255, 255)
    return w


def rysuj(n, folder):
    if n in STREFY:
        return strefa(n, folder)
    if n == "druzyna":
        w = promienie((206, 34, 52), (232, 62, 66))
        for i, p in enumerate(("dziewiatka", "dama", "dwojka", "jedynka")):
            wklej(w, ikona(p), 60 + 53 * i, WY + 2)
    if n == "sekret":
        w = gwiazdki(promienie((30, 30, 38), (48, 46, 54)), 22, (255, 206, 70), 5)
        for i, p in enumerate(("aksolotl", "flaming", "kapibara", "leniwiec", "zacmienie", "motyl")):
            r = ikona(p)
            for dx, dy in ((-1, 0), (1, 0), (0, -1)):  # złoty obrys, w środku czarna sylwetka: kto to, ma zostać tajemnicą
                z = r.copy()
                z[..., :3] = (255, 200, 60)
                wklej(w, z, 30 + 44 * i + dx, WY + 2 + dy)
            wklej(w, r, 30 + 44 * i, WY + 2, cien=True)
    if n == "kula":
        w = gwiazdki(promienie((176, 44, 128), (206, 66, 154)), 16, (255, 214, 90), 9)
        for i, p in enumerate(("panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune")):
            if p in ATLAS:
                wklej(w, ikona(p), 30 + 44 * i, WY + 2)
    if n == "klub":
        w = gwiazdki(promienie((214, 120, 30), (246, 184, 52)), 10, (255, 240, 180), 3)
        wklej(w, ikona("kapitan"), SZ / 2, WY + 2)
    if n == "wielkosci":
        w = promienie((34, 132, 214), (52, 160, 236), 0.9)
        x = 12
        for wys in (8, 11, 15, 20, 26, 34, 46, 62):
            r = ikona("lis", wys)
            wklej(w, r, x + r.shape[1] / 2, max(WY + 1, WY + 1 + (wys - 34) // 2 if wys > 34 else 0))
            x += r.shape[1] - round(wys * 0.12)
    if n == "materialy":
        w = promienie((14, 72, 74), (22, 94, 92))
        for i, b in enumerate(((255, 206, 60), (150, 236, 255), (40, 214, 110), (240, 40, 76), (176, 104, 255), (255, 226, 244), (112, 92, 118), (70, 140, 255), (118, 92, 224))):
            wklej(w, ikona("lis_g"), 24 + 29 * i, WY + 2, barwa=b)
    if n.startswith("notes"):  # po lewej notatnik, za nim jego skille
        (a, b, c), sk = NOTESY[int(n[5:])]
        w = gwiazdki(promienie((a * 0.72, b * 0.72, c * 0.72), (a * 0.9, b * 0.9, c * 0.9), 0.12), 14, (255, 236, 160), int(n[5:]))
        wklej(w, ikona(n), 34, WY - 3)
        sk = sk.split()
        for i, s in enumerate(sk):
            wklej(w, ikona("Skill" + s), 88 + (164 / (len(sk) - 1)) * i, WY - 2)
    if n == "nagrody":
        w = gwiazdki(promienie((196, 136, 20), (226, 166, 40)), 18, (255, 250, 210), 7)
        wklej(w, ikona("SkillBracia"), SZ / 2 - 34, WY - 3)
        wklej(w, ikona("SkillMidas"), SZ / 2 + 34, WY - 3)
    return w


if __name__ == "__main__":
    folder = sys.argv[1]
    os.makedirs(folder, exist_ok=True)
    o = np.zeros((1024, 1024, 3), np.uint8)
    for i, n in enumerate(BANERY):
        x, y = i % 3 * 282, i // 3 * 38
        o[y:y + 36, x:x + 280] = rysuj(n, folder)
    Image.fromarray(o).save(os.path.join(OBR, "C11Index.png"), optimize=True)
    print("banery:", len(BANERY), "| w atlasie nie ma:", [p for p in ("panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune") if p not in ATLAS])
