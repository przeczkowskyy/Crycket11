#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Grafika sklepu za Robux (Interfejs/Robux.luau, RobuxPokaz.luau): atlasy C11UISklep1.png … i tabela zrodla/wspolne/AtlasSklep.luau.
PYTHONUTF8=1 python -B narzedzia/mix/ui_sklep.py [--plansza plik.png]
Osobno od ui.py, więc zmiana sklepu nie rusza reszty ekranu. Barwy, klocki i ikony bierze z ui.py, zwierzaki i kulę z renderów modeli
narzedzia/mix/krol/<id>.png (panda, pingwin, wilk, gryf, pegaz, kitsune, kapsula_krol); czego jeszcze nie ma, to zastępuje rysunkiem.
Szóste pole w tabeli: ile jednostek ekranu ma piksel pliku (1: piksel rysunku na 4 jednostki, 0.5: na 2). Wgranie: narzedzia/wgraj_obrazki.py."""
import hashlib, json, os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFont
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ui  # noqa: E402
from ui import C11, CZARNA, GRANAT, MITYCZNA, MORSKA, N, OUT, P, Plotno, WNEKA, WSP, ZLOTA, domknij, do, duze, guzik, obrys, przytnij, razem, szwy, uloz, wypustki  # noqa: E402

KROL = os.path.join(C11, "narzedzia", "mix", "krol")
NOC = (30, 16, 66)  # tło okna: ciemny, królewski fiolet
G, _ = ui.palety()
BLEKIT = dict(W=(196, 236, 255), J=(122, 200, 255), M=(54, 150, 246), C=(26, 98, 200), D=(16, 58, 138))
FIOLETOWA = dict(W=(236, 200, 255), J=(206, 142, 255), M=(158, 78, 246), C=(108, 40, 196), D=(66, 20, 132))
CZERWONA = dict(W=(255, 200, 176), J=(255, 122, 96), M=(236, 56, 56), C=(172, 24, 48), D=(104, 12, 40))
ZIELONA = dict(W=(220, 255, 170), J=(150, 236, 92), M=(80, 196, 52), C=(38, 138, 44), D=(16, 84, 44))
RZADKOSCI = {"rare": BLEKIT, "epic": FIOLETOWA, "legendary": ZLOTA, "mythic": MITYCZNA, "divine": MORSKA, "secret": CZARNA}


def mieszaj(a, b, x):
    return tuple(round(p + (q - p) * x) for p, q in zip(a, b))


def szum(x, y, z=0):  # stały „los” dla klocka
    return ((x * 73856093) ^ (y * 19349663) ^ (z * 83492791)) % 1000 / 1000


# ---------------------------------------------------------------- ramy
def mur(c, x0, y0, w, h, k, wys=6, dl=14, sila=0.06):  # spokojny mur z klocków w jednej barwie
    c.pole(x0, y0, w, h, k)
    for r in range(-(-h // wys)):
        y = y0 + r * wys
        gr = min(wys, y0 + h - y)
        for i in range(-1, w // dl + 2):
            x = x0 + i * dl + (r % 2) * (dl // 2)
            a, b = max(x0, x), min(x0 + w, x + dl)
            if b <= a:
                continue
            s = szum(i, r, w)
            c.pole(a, y, b - a, gr, mieszaj(k, (255, 255, 255) if s > 0.5 else (0, 0, 0), abs(s - 0.5) * sila))
            if x >= x0:
                c.pole(x, y, 1, gr, mieszaj(k, (0, 0, 0), 0.22))
        if gr == wys:
            c.pole(x0, y + wys - 1, w, 1, mieszaj(k, (0, 0, 0), 0.22))


def okno(szer, wys):
    """Królewskie okno: złota rama z klocków grubości 4, w rogach fioletowe kamienie, ciemny mur w środku."""
    w, h, f = szer - 2, wys - 2, ZLOTA
    c = Plotno(w, h)
    wypustki(c, 8, w - 8, 15, 6, dict(f, M=f["J"]))
    c.pole(0, 3, w, h - 4, f["M"])
    c.pole(1, 2, w - 2, h - 2, f["M"])
    c.pole(1, 2, w - 2, 1, f["W"])
    c.pole(0, 3, 1, h - 5, f["J"])
    c.pole(1, h - 1, w - 2, 1, f["C"])
    c.pole(-1, 3, 1, h - 5, f["C"])
    for x in szwy(0, w, 16):
        for y, g in ((2, 4), (h - 4, 4)):
            c.pole(x, y, 1, g, f["C"])
            c.pole(x + 1, y + 1, 2, 1, f["W"])
    for y in szwy(6, h - 4, 12):
        for x in (0, w - 4):
            c.pole(x, y, 4, 1, f["C"])
            c.pole(x, y + 1, 2, 1, f["W"])
    c.pole(4, 6, w - 8, h - 10, f["D"])
    c.pole(5, 7, w - 10, h - 12, WNEKA)
    mur(c, 6, 8, w - 12, h - 14, NOC, 9, 22, 0.05)
    for x, y in ((0, 2), (w - 9, 2), (0, h - 9), (w - 9, h - 9)):  # kamień w oprawie
        c.pole(x + 1, y, 7, 9, f["J"])
        c.pole(x, y + 1, 9, 7, f["J"])
        c.pole(x + 1, y, 7, 1, f["W"])
        c.pole(x + 1, y + 8, 7, 1, f["C"])
        c.pole(x + 8, y + 1, 1, 7, f["C"])
        c.pole(x + 2, y + 2, 5, 5, FIOLETOWA["C"])
        c.pole(x + 2, y + 2, 4, 4, FIOLETOWA["M"])
        c.pole(x + 2, y + 2, 2, 2, FIOLETOWA["W"])
        c.pole(x + 6, y + 6, 1, 1, FIOLETOWA["D"])
    return obrys(c.a)


def ramka(w, h, p, srodek, r=2):  # obwódka 2 piksele ze ściętymi rogami, środek płaski
    c = Plotno(w, h)
    c.pole(r, 0, w - 2 * r, h, p["M"])
    c.pole(0, r, w, h - 2 * r, p["M"])
    if r == 2:
        c.pole(1, 1, w - 2, h - 2, p["M"])
    c.pole(r, 0, w - 2 * r, 1, p["W"])
    c.pole(0, r, 1, h - 2 * r, p["J"])
    c.pole(r, h - 1, w - 2 * r, 1, p["D"])
    c.pole(-1, r, 1, h - 2 * r, p["C"])
    c.pole(2, 2, w - 4, h - 4, srodek)
    return c


def karta(p, szer, wys, tajna=False):
    """Karta zwierzaka: u góry tabliczka rzadkości, w środku scena z promieniami, na dole ciemne pole na nazwę i zarobek."""
    w, h = szer - 2, wys - 2
    c = ramka(w, h, p, GRANAT)
    if tajna:  # SECRET: czerń ze złotym brzegiem
        for x, y, a, b in ((2, 0, w - 4, 1), (0, 2, 1, h - 4), (w - 1, 2, 1, h - 4), (2, h - 1, w - 4, 1)):
            c.pole(x, y, a, b, ZLOTA["M"])
        for x, y in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
            c.pole(x, y, 1, 1, ZLOTA["J"])
    tab = dict(ZLOTA) if tajna else p
    c.pole(1, 1, w - 2, 7, tab["M"])
    c.pole(1, 1, w - 2, 1, tab["W"])
    c.pole(1, 7, w - 2, 1, tab["C"])
    y0, y1 = 8, 25  # scena
    tlo = (26, 16, 40) if tajna else mieszaj(p["D"], p["C"], 0.45)
    jas = (74, 50, 40) if tajna else mieszaj(p["C"], p["M"], 0.65)
    cx, cy = w / 2 - 0.5, y1 + 2
    for y in range(y0, y1):
        for x in range(2, w - 2):
            k = int((np.degrees(np.arctan2(cy - y, x - cx)) + 7.5) // 15)
            c.pole(x, y, 1, 1, jas if k % 2 else tlo)
    c.pole(2, y1, w - 4, 1, tab["M"])
    c.pole(2, y1 + 1, w - 4, h - y1 - 3, GRANAT)
    c.pole(2, y1 + 1, w - 4, 1, WNEKA)
    return obrys(c.a)


def przepustka(p, szer, wys):
    """Karta przepustki: po lewej barwna wnęka na wielką ikonę, po prawej ciemne pole na opis."""
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 5, w - 5, 12, 4, p)
    r = ramka(w, h - 2, p, GRANAT)
    c.a[2:][r.a[..., 3] > 0] = r.a[r.a[..., 3] > 0]
    g = 38
    tlo, jas = mieszaj(p["C"], p["D"], 0.25), mieszaj(p["C"], p["M"], 0.55)
    for y in range(4, h - 2):
        for x in range(2, g):
            k = int((np.degrees(np.arctan2(y - h / 2 - 0.5, x - g / 2 - 0.5)) + 360) // 18)
            c.pole(x, y, 1, 1, jas if k % 2 else tlo)
    c.pole(g, 4, 1, h - 6, p["M"])
    c.pole(g + 1, 4, 1, h - 6, p["D"])
    c.pole(g + 2, 4, w - g - 4, 1, WNEKA)
    for x in szwy(0, w, 13):
        c.pole(x, h - 2, 1, 2, p["C"])
    return obrys(c.a)


def kup(p, szer, wys, blask=False):
    """Wielki przycisk kupna: dwa rzędy klocków, z lewej wnęka na kule; blask: w tle promienie (największa paczka)."""
    w = guzik(p, szer, wys)
    if blask:
        cx, cy = 20, wys / 2 + 1
        for y in range(6, wys - 6):
            for x in range(4, szer - 4):
                if int((np.degrees(np.arctan2(y - cy, x - cx)) + 360) // 11) % 2 and tuple(w[y, x, :3]) == p["M"]:
                    w[y, x, :3] = mieszaj(p["M"], p["J"], 0.55)
    return w


def plytka(p, szer, wys, srodek=GRANAT):
    return obrys(ramka(szer - 2, wys - 2, p, srodek).a)


def wstazka(p, szer, wys):  # ukośnie ścięta plakietka „SAVE”
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    c.pole(0, 0, w, h, p["M"])
    c.pole(0, 0, w, 1, p["W"])
    c.pole(0, h - 1, w, 1, p["C"])
    for i, y in enumerate(range(0, h)):
        d = min(i, h - 1 - i) // 2
        c.dziura(0, y, d, 1)
    return obrys(c.a)


CYFRY = {  # wielkie cyfry szans: w czcionce gry % wygląda jak Z, a 4 jak 9, a tę liczbę trzeba przeczytać bez wysiłku
    "0": ".###.|#...#|#...#|#...#|#...#|#...#|.###.", "1": ".#.|##.|.#.|.#.|.#.|.#.|###", "2": ".###.|#...#|....#|..##.|.#...|#....|#####",
    "3": ".###.|#...#|....#|..##.|....#|#...#|.###.", "4": "#..#.|#..#.|#..#.|#####|...#.|...#.|...#.", "5": "#####|#....|####.|....#|....#|#...#|.###.",
    "6": ".###.|#....|#....|####.|#...#|#...#|.###.", "7": "#####|....#|...#.|..#..|..#..|.#...|.#...", "8": ".###.|#...#|#...#|.###.|#...#|#...#|.###.",
    "9": ".###.|#...#|#...#|.####|....#|....#|.###.", "k": "..|..|..|..|..|##|##", "p": "##..#|##.#.|...#.|..#..|.#...|.#.##|#..##",
}


def cyfra(wzor):
    w = wzor.split("|")
    c = Plotno(len(w[0]), len(w))
    for y, r in enumerate(w):
        for x, z in enumerate(r):
            if z == "#":
                c.pole(x, y, 1, 1, (255, 255, 255) if y < 4 else (255, 240, 178))
    return obrys(c.a)


def slot_sklepu(szer):  # przycisk sklepu na ekranie gry: złota ramka jak w slotach, w środku fioletowe promienie
    w = szer - 2
    c = ramka(w, w, ZLOTA, FIOLETOWA["C"])
    for y in range(2, w - 2):
        for x in range(2, w - 2):
            k = int((np.degrees(np.arctan2(y - w / 2 + 0.5, x - w / 2 + 0.5)) + 375) // 30)
            c.pole(x, y, 1, 1, FIOLETOWA["M"] if k % 2 else FIOLETOWA["C"])
    return obrys(c.a)


# ---------------------------------------------------------------- baner
def baner(szer, wys):
    """Tło banera: sala z ciemnych klocków, w głębi jaśniejsza nisza ze schodków, złote kolumny i posadzka."""
    c = Plotno(szer, wys)
    mur(c, 0, 0, szer, wys, (62, 26, 120), 6, 16, 0.10)
    sx = 117  # środek kuli
    for r, k in ((62, (78, 34, 148)), (50, (98, 44, 176)), (37, (124, 58, 204)), (25, (156, 80, 230))):
        for y in range(wys):
            pol = r - (max(0, abs(y - 17) - r * 0.18)) ** 1.35 * 0.5
            pol = int(pol // 4 * 4)
            if pol > 0:
                a = c.a[y, max(0, sx - pol):sx + pol, :3].astype(int)
                c.a[y, max(0, sx - pol):sx + pol, :3] = [mieszaj(tuple(q), k, 0.75) for q in a]
    c.pole(0, wys - 5, szer, 5, (44, 16, 92))  # posadzka
    c.pole(0, wys - 5, szer, 1, ZLOTA["C"])
    c.pole(0, wys - 6, szer, 1, ZLOTA["J"])
    for x in range(0, szer, 10):
        c.pole(x, wys - 4, 1, 4, (30, 10, 66))
        c.pole(x + 1, wys - 4, 9, 1, (72, 32, 134))
    c.pole(0, 0, szer, 1, (120, 64, 196))
    c.pole(0, wys - 1, szer, 1, WNEKA)
    return c.a


def promienie(szer, wys, faza, ile=3):  # jedna z trzech warstw promieni; kod przenika je po kolei, więc promienie płyną dookoła bez obracania obrazka
    w = np.zeros((wys, szer, 4), np.uint8)
    yy, xx = np.mgrid[0:wys, 0:szer]
    dx, dy = xx - szer / 2 + 0.5, yy - wys / 2 + 0.5
    kat = (np.degrees(np.arctan2(dy, dx)) + 360 - faza * 30 / ile) % 30
    od = np.hypot(dx, dy * szer / wys)  # gasną w elipsie, więc brzeg obrazka nigdy ich nie ucina
    m = kat < 30 / ile
    for r, a in ((szer / 2, 60), (szer * 0.36, 110), (szer * 0.24, 170)):
        w[m & (od < r)] = (255, 255, 255, a)  # barwę nadaje kod
    w[np.hypot(dx, dy) < 6] = 0
    return w


# ---------------------------------------------------------------- litery z klocków
def litery(tekst, k, barwy, glebia=3, obw=2, odstep=0):
    """Napis z czcionki gry powiększony k razy, z bryłą w dół i światłem z lewej u góry. barwy: tony od góry do dołu."""
    f = ImageFont.truetype(os.path.join(C11, "narzedzia", "podglad", "czcionki", "Silkscreen-Bold.ttf"), 8)
    kaw = []
    for z in tekst:
        im = Image.new("L", (16, 16))
        d = ImageDraw.Draw(im)
        d.fontmode = "1"
        d.text((2, 2), z, font=f, fill=255)
        a = np.asarray(im) > 0
        if not a.any():
            kaw.append(None)
            continue
        kaw.append(a)
    ys = np.where(np.any([a.any(1) for a in kaw if a is not None], 0))[0]
    x, cz = 0, []
    for a in kaw:
        if a is None:
            x += 3 * k
            continue
        xs = np.where(a.any(0))[0]
        a = a[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1].repeat(k, 0).repeat(k, 1)
        cz.append((x, a))
        x += a.shape[1] + k // 2 + odstep
    h = (ys[-1] - ys[0] + 1) * k
    m = np.zeros((h, x), bool)
    for x0, a in cz:
        m[:, x0:x0 + a.shape[1]] |= a
    z = obw + 1
    M = np.pad(m, ((z, z + glebia), (z, z)))
    o = np.zeros((*M.shape, 4), np.uint8)
    bryla = M.copy()
    for i in range(1, glebia + 1):
        bryla |= np.roll(M, i, 0)
    o[nd.binary_dilation(bryla, np.ones((3, 3)), iterations=obw)] = (*N, 255)
    o[bryla] = (*barwy["D"], 255)
    tony = [barwy["J"], barwy["M"], barwy["M"], barwy["C2"] if "C2" in barwy else mieszaj(barwy["M"], barwy["C"], 0.45)]
    for y in range(h):
        o[y + z][M[y + z]] = (*tony[min(3, y * 4 // h)], 255)
    gora, lewo = M & ~np.roll(M, 1, 0), M & ~np.roll(M, 1, 1)
    dol, prawo = M & ~np.roll(M, -1, 0), M & ~np.roll(M, -1, 1)
    o[prawo | dol] = (*barwy["C"], 255)
    o[lewo] = (*barwy["J"], 255)
    o[gora] = (*barwy["W"], 255)
    return przytnij(o)


def rysunek(wiersze, k):
    w = np.zeros((len(wiersze), max(map(len, wiersze)), 4), np.uint8)
    for y, r in enumerate(wiersze):
        for x, z in enumerate(r):
            if z != ".":
                w[y, x] = (*k[z], 255)
    return obrys(w)


KOLOR = dict(w=ZLOTA["W"], j=ZLOTA["J"], m=ZLOTA["M"], c=ZLOTA["C"], d=ZLOTA["D"], f=FIOLETOWA["M"], F=FIOLETOWA["W"], r=(240, 48, 88), R=(255, 170, 190), b=(54, 170, 246), B=(196, 240, 255))
KORONA = ["...ww..........ww..........ww...", "..wjjm........wjjm........wjjm..", "..jmmc........jmmc........jmmc..", "...cc..........cc..........cc...", "...ww.........wwww.........ww...", "...jmm.......wjjmmc.......wjc...",
          "...jmmm.....wjjmmmmc.....wjmc...", "...jmmmm...wjjmmmmmmc...wjjmc...", "...jjmmmm.wjjjmmmmmmmc.wjjmmc...", "...jjjmmmwjjjjmmmmmmmmcjjjmmc...", "...wjjjjjjjjjmmmmmmmmmmmmmmmc...", "...wjjBbjjjjjRrrmmmmmmmBbmmmc...",
          "...jjjbbjjjjjrrrmmmmmmmbbmmmc...", "...jjjjjjjjjjrrrmmmmmmmmmmmmc...", "...cccccccccccccccccccccccccc...", "..wwwwwwwwwwwwwwwwwwwwwwwwwwwc..", "..jjjjjjjjmmmmmmmmmmmmmmmmmmcc..", "...dddddddddddddddddddddddddd..."]


# ---------------------------------------------------------------- zwierzaki i kula
ZASTEPCZE = {"panda": "mis", "pingwin": "kaczka", "wilk": "lis", "gryf": "feniksik", "pegaz": "jednorozec", "kitsune": "tygrys"}
brakuje = []


def piksele(im, wys, szer, ile=26):
    """Render modelu → rysunek z pikseli: mieści się w polu szer × wys, z ciemnym obrysem."""
    a = np.asarray(im)
    ys, xs = np.where(a[..., 3] > 100)
    im = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    s = min((wys - 2) / im.height, (szer - 2) / im.width)
    w, h = max(1, round(im.width * s)), max(1, round(im.height * s))
    m = np.asarray(im.convert("RGBa").resize((w, h), Image.BOX).convert("RGBA")).copy()
    rgb = Image.fromarray(m[..., :3])
    rgb = ImageEnhance.Contrast(ImageEnhance.Color(rgb).enhance(1.18)).enhance(1.08)
    pel = m[..., 3] > 118
    kol = np.asarray(rgb)[pel]
    pal = Image.fromarray(np.tile(kol, (256 // len(kol) + 1, 1))[: max(256, len(kol)) // 256 * 256].reshape(-1, 256, 3)).quantize(ile, 0, kmeans=3)
    q = np.asarray(rgb.quantize(palette=pal, dither=0).convert("RGB"))
    o = np.zeros((h, w, 4), np.uint8)
    o[pel] = np.concatenate([q[pel], np.full((pel.sum(), 1), 255, np.uint8)], 1)
    return przytnij(obrys(o))


def render(ident):
    p = os.path.join(KROL, ident + ".png")
    if not os.path.exists(p):
        return None
    im = Image.open(p).convert("RGBA")
    a = np.asarray(im).copy()
    if a[..., 3].min() > 250:  # bez przezroczystości: tło to barwa rogu
        a[np.abs(a[..., :3].astype(int) - a[2, 2, :3]).max(-1) < 14, 3] = 0
    return Image.fromarray(a)


def zwierzak(ident, wys, szer):
    im = render(ident)
    if im:
        return piksele(im, wys, szer)
    if ident not in brakuje:
        brakuje.append(ident)
    n = ui.ZWIERZ[ZASTEPCZE[ident]]
    a = ui.czesc("mix5_zwierzaki", n)
    return domknij(do(a, min(wys, szer) - 2))


def kula_rysowana(d):
    """Zastępcza kula: fioletowa, ze złotym pasem, zamkiem z łapką i koroną."""
    r = d / 2
    yy, xx = np.mgrid[0:d, 0:d] + 0.5
    dx, dy = (xx - r) / r, (yy - r) / r
    m = dx ** 2 + dy ** 2 <= 1
    z = np.sqrt(np.clip(1 - dx ** 2 - dy ** 2, 0, 1))
    s = np.clip(-0.45 * dx - 0.62 * dy + 0.64 * z, 0, 1)
    fi = [(66, 20, 132), (98, 34, 184), (136, 58, 228), (170, 92, 252), (206, 142, 255), (238, 206, 255)]
    zl = [ZLOTA["D"], ZLOTA["C"], (240, 164, 24), ZLOTA["M"], ZLOTA["J"], ZLOTA["W"]]
    t = np.clip((s * 6.2).astype(int), 0, 5)
    o = np.zeros((d, d, 4), np.uint8)
    pas = np.abs(dy - 0.10 * (1 - dx ** 2)) < 0.13
    dol = dy - 0.10 * (1 - dx ** 2) > 0
    for i in range(6):
        o[m & (t == i)] = (*fi[i], 255)
        o[m & dol & (t == i)] = (*mieszaj(fi[i], (40, 10, 90), 0.25), 255)
        o[m & pas & (t == i)] = (*zl[i], 255)
    zam = (dx ** 2 + ((dy - 0.12) * 1.0) ** 2) < 0.085
    o[m & nd.binary_dilation(zam)] = (*ZLOTA["D"], 255)
    o[m & zam] = (*ZLOTA["J"], 255)
    lap = ["#.#.#", ".....", ".###.", "#####", ".###."]
    k = max(1, d // 26)
    for j, l in enumerate(lap):
        for i, q in enumerate(l):
            if q == "#":
                y, x = int(r * 1.12 - 2.5 * k + j * k), int(r - 2.5 * k + i * k)
                o[y:y + k, x:x + k] = (*ZLOTA["D"], 255)
    o = obrys(o)
    ko = rysunek(KORONA, KOLOR)
    s = d * 0.62 / ko.shape[1]
    ko = np.asarray(Image.fromarray(ko).resize((round(ko.shape[1] * s), round(ko.shape[0] * s)), Image.NEAREST if s >= 1 else Image.BOX)).copy()
    ko[..., 3] = np.where(ko[..., 3] > 120, 255, 0)
    g = round(ko.shape[0] * 0.72)
    w = np.zeros((o.shape[0] + g, o.shape[1], 4), np.uint8)
    w[g:] = o
    x = (w.shape[1] - ko.shape[1]) // 2
    q = w[:ko.shape[0], x:x + ko.shape[1]]
    q[ko[..., 3] > 0] = ko[ko[..., 3] > 0]
    return przytnij(w)


def kula(wys):
    im = render("kapsula_krol")
    if im:
        return piksele(im, wys, wys * 2, 30)
    if "kapsula_krol" not in brakuje:
        brakuje.append("kapsula_krol")
    return kula_rysowana(round(wys * 0.8))


# ---------------------------------------------------------------- wszystkie części
MALE = set()  # części z pikselem na 2 jednostki


def czesci():
    o, m = {}, {}
    o["okno"] = okno(248, 114)
    o["baner"] = baner(234, 32)
    for r, p in RZADKOSCI.items():
        o["karta_" + r] = karta(p, 38, 45, r == "secret")
    for n, p in (("sila2", CZERWONA), ("monety2", ZLOTA), ("szczescie2", ZIELONA), ("szybkosc2", BLEKIT)):
        o["karta_" + n] = przepustka(p, 116, 43)
    o["kup1"], o["kup5"], o["kup10"] = kup(G["G"], 58, 19), kup(G["G"], 74, 19), kup(ZLOTA, 98, 19, True)
    o["kup1S"], o["kup5S"], o["kup10S"] = (kup(G["S"], b, 19) for b in (58, 74, 98))  # nieczynne: COMING SOON, trwa zakup
    for z in "GSBZ":
        o["guz%s_28" % z], o["guz%s_40" % z] = guzik(G[z], 28, 11), guzik(G[z], 40, 11)
    for z in "GZSB":
        o["guz%s_60" % z] = guzik(G[z], 60, 14)
    o["skrytka"] = plytka(ZLOTA, 50, 30, NOC)
    o["wstazka"] = wstazka(CZERWONA, 29, 7)
    o["slot"], o["ile"] = slot_sklepu(22), plytka(CZERWONA, 12, 9, CZERWONA["M"])
    for z, wz in CYFRY.items():
        o["c" + z] = cyfra(wz)
    o["zakl"], o["zakl2"] = guzik(ZLOTA, 52, 13), guzik(FIOLETOWA, 52, 13)
    o["mata"] = plytka(ZLOTA, 176, 11, NOC)
    o["pole"] = plytka(dict(W=(255, 255, 255), J=(236, 236, 236), M=(214, 214, 214), C=(160, 160, 160), D=(120, 120, 120)), 34, 34, (52, 36, 100))
    o["i_sila2"] = ui.kop(26, (8, 8))
    for n, nr, b in (("i_monety2", [5], 29), ("i_szczescie2", [3], 29), ("i_szybkosc2", [6, 7], 31)):
        o[n] = domknij(do(razem("mix2_ikony", nr), b))
    # piksel na 2 jednostki
    m["logo1"], m["logo2"] = litery("ROYAL", 4, ZLOTA), litery("ORB", 4, dict(BLEKIT, M=(72, 150, 255), C=(34, 92, 228), D=(18, 40, 150)))
    m["x2"] = litery("2X", 5, dict(W=(255, 255, 255), J=(255, 252, 230), M=(255, 236, 170), C=(255, 190, 60), D=(150, 74, 10)), 3)
    m["korona"] = rysunek(KORONA, KOLOR)
    m["kula_d"], m["kula_s"], m["kula_m"] = kula(62), kula(38), kula(24)
    for i in range(3):
        m["promienie%d" % (i + 1)] = promienie(130, 64, i)
    for n in ZASTEPCZE:
        m[n] = zwierzak(n, 37, 50)
        m[n + "_d"] = zwierzak(n, 82, 84)
    m["kitsune_b"] = zwierzak("kitsune", 59, 74)
    MALE.update(m)
    return {**o, **m}


def zapisz(rz):
    miejsca, ile = uloz(rz, 1)
    pl = [np.zeros((1024, 1024, 4), np.uint8) for _ in range(ile)]
    for p in pl:
        p[..., :3] = N
    for n, (nr, x, y) in miejsca.items():
        w = duze(rz[n])
        pl[nr - 1][y * P:y * P + w.shape[0], x * P:x * P + w.shape[1]] = w
    for f in os.listdir(OUT):
        if re.match(r"C11UISklep\d+\.png$", f):
            os.remove(os.path.join(OUT, f))
    rejestr = json.load(open(os.path.join(C11, "assets", "manifest.json"), encoding="utf-8"))["assets"]
    lin = ["-- Obrazki sklepu za Robux. Pisze narzedzia/mix/ui_sklep.py; ręcznie nie poprawiać.",
           "-- czesci: { obraz, x, y, szerokość, wysokość, ile jednostek ekranu ma piksel pliku }", "return {", "\tobrazy = {"]
    for i, p in enumerate(pl):
        n = "C11UISklep%d" % (i + 1)
        yy = np.where((p[..., 3] > 0).any(1))[0][-1] + 1
        Image.fromarray(p[:next(v for v in (256, 512, 1024) if v >= yy)]).save(os.path.join(OUT, n + ".png"), optimize=True)
        r = rejestr.get(n, {})  # wgrany i od tej pory niezmieniony zostaje przy swoim numerze
        ten = hashlib.sha256(open(os.path.join(OUT, n + ".png"), "rb").read()).hexdigest() == r.get("approved_sha256")
        lin.append('\t\t"rbxassetid://%s",' % (r["roblox_image"] if ten and r.get("roblox_image") else n))
    lin += ["\t},", "\tczesci = {"]
    for n, w in rz.items():
        nr, x, y = miejsca[n]
        lin.append("\t\t%s = { %d, %d, %d, %d, %d, %s }," % (n, nr, x * P, y * P, w.shape[1] * P, w.shape[0] * P, "0.5" if n in MALE else "1"))
    lin += ["\t},", "}", ""]
    open(os.path.join(WSP, "AtlasSklep.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(lin))
    print("atlasy: %d, części: %d%s" % (ile, len(rz), "; zastępcze: " + ", ".join(brakuje) if brakuje else "; wszystkie zwierzaki z renderów"))


def plansza(rz, plik, s=4):
    t = Image.new("RGB", (1900, 5000), (74, 92, 132))
    x = y = 8
    h = 0
    for n, w in rz.items():
        q = s // 2 if n in MALE else s
        im = Image.fromarray(w).resize((w.shape[1] * q, w.shape[0] * q), 0)
        if x + im.width > 1890:
            x, y, h = 8, y + h + 8, 0
        t.paste(im, (x, y), im)
        x, h = x + im.width + 8, max(h, im.height)
    t.crop((0, 0, 1900, y + h + 8)).save(plik)


if __name__ == "__main__":
    czs = czesci()
    zapisz(czs)
    if "--plansza" in sys.argv:
        plansza(czs, sys.argv[sys.argv.index("--plansza") + 1])
