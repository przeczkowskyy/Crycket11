#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Rysowanie obrazków dla klocków w pixel arcie (styl MIX): palety, skóry klocków, wierzchy, ziemia, układanie atlasu.

Każdy atlas ma własny krótki skrypt (plac: narzedzia/mieszanka_atlas.py), który robi tylko:
    from rysuj import *
    atlas("C11AMixLaka", "MieszankaAtlasLaka")      # obraz w assets/processed/Crycket11/, spis w zrodla/wspolne/
    skory([("drewno", DREWNO, "d", 2, 0), …])       # barwa klocka → rampa i materiał (p q d l k c t f g)
    wierzchy()                                       # wierzchy klocków, wypustki i mozaika: potrzebne w każdym atlasie
    boisko(JASNA, CIEMNA, PIASEK, FUTRA, KOSZULKI)   # tylko strefy: pasA i pasB murawy, płytki ścieżek „droga” i koty z trybun: k_buzia1…, k_bok1…, k_ucho1…, k_kosz1…
    moj("piasek1", trawnik(PIASEK, 3), "pole", 2)    # własne obrazki: trawnik = spokojna ziemia bez wypustek, murawa = z wypustkami
    zloz()                                           # układa i zapisuje PNG oraz .luau; --podglad <plik.png> daje powiększenie
    nastroje()                                       # tylko strefy z boiskiem: te same obrazki w barwach nocy i papieru (nastroje skilli)
Potem: narzedzia/wgraj_obrazki.py --wgraj, a w kodzie: Mieszanka.zestaw(require(…Atlas), "rbxassetid://…").
Roblox NIE miesza Part.Color z obrazkiem na siatce, więc każda barwa musi być w atlasie (skóra, obrazek) albo w barwie wierzchołka.
Skóra: przód 4 i 2 pola szeroki (32 i 16 pikseli), wysokość pełnego klocka 9, płytki 3. Rampa ma sześć tonów od światła do cienia, cień idzie w fiolet.
"""
import math, os, random, sys
import numpy as np
from PIL import Image

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
S, BOK, G, N = 4, 256, 2, 16  # powiększenie, bok atlasu w pikselach, zapas, bok pola
CEL = {}  # obraz, spis, tło
def atlas(obraz, spis, tlo=None):
    CEL.update(obraz=obraz, png=os.path.join(C11, "assets", "processed", "Crycket11", obraz + ".png"), lua=os.path.join(C11, "zrodla", "wspolne", spis + ".luau"), tlo=tlo or TRAWA[2])

# ---------------------------------------------------------------- palety: od światła do cienia, cień idzie w stronę fioletu
def h(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
def rampa(s): return [h(x) for x in s.split()]
TRAWA = rampa("a4e868 88da62 70c854 5cb84e 46a04c 34804c")
JASNA = rampa("b8f27a a0e86c 88da62 74ca56 5cb450 469a4c")
CIEMNA = rampa("88da62 74cc58 60bc4e 4eaa4a 3c9248 2e764a")
PIASEK = rampa("fff0c4 fae0a4 f2cc88 e0b06e c28e58 9a6a4e")
KAMIEN = rampa("f4f0f6 dcd6e2 c0bace a29cb8 807a9e 5e567e")
DREWNO = rampa("eab878 d29656 b87842 985c38 764434 56302e")
LISC = rampa("9ae45c 72cc4e 52b248 389446 287646 1e5a44")
SAD = rampa("c4f06c a0dc56 7ec64c 60ac46 468e44 347044")
IGLA = rampa("7cd884 54bc70 38a060 268454 1c684c 164e46")
CZERW = rampa("ff9a7c fa6e58 ee423a cc2c40 a01e42 74163e")
POMAR = rampa("ffd27a ffb45a ff9632 e87428 c05230 8e3a34")
ZLOTO = rampa("fff2a0 ffdc62 ffbe3a ee9a2a c87428 965430")
ZIEL = rampa("90e87c 5ed068 2eaa54 1e8c50 166e4c 125444")
MORSKI = rampa("a4f0ea 74dcdc 4cbeca 349eb4 267e9c 1e5e7e")
BLEKIT = rampa("8cccff 5ca8fa 3084f0 2464d2 204aa8 1c367e")
FIOLET = rampa("ccaafc ac82f4 8a5ce8 6e42c8 54309e 3e2474")
ROZ = rampa("ffc2dc ff9cc4 ff7ab0 e4589a b63e82 842c68")
BIEL = rampa("fffdf6 f4f0ee e2dce8 c8c0d8 a49cc0 7e76a2")
KREM = rampa("fff8e0 fcecc4 f2d8a4 deba86 bc946e 90705e")
GRAFIT = rampa("8e88a8 6c6688 524c6e 3e3858 2e2844 201c32")
ATRAMENT = rampa("7a5cd0 5a40a8 422c84 34226c 281a56 1c1240")
# zagrody w kolejności Lobby.BARWY_ZAGROD
ZAGRODY = [rampa("ffd4c8 ffb0a4 ff8480 ea5c66 bc405a 84304e"), rampa("fff0b0 ffd878 ffb242 f48e32 cc6832 8e4238"),
           rampa("dcffd8 b0ffba 74f294 40cc7c 2a9a68 20685a"), rampa("ccf0ff 98dcff 5cc0ff 3898ea 2c70c0 244a8c"),
           rampa("ecdcff d4b8ff b48cff 9066e2 6e4aba 4c3482"), rampa("ffdef4 ffb8e4 ff8cd2 e462b4 b84294 80306e")]  # o ton jaśniejsze, bo bramy patrzą w cień; zielona idzie w miętę i odcina się od żywopłotu
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32
def prog(x, y): return BAYER[y % 4][x % 4]

OBR = {}  # nazwa → (tablica RGBA, rodzaj)   rodzaj: "pole" (zawija się) albo "wycinanka"
KOL = []
def zapisz(n, a, rodzaj="pole"):
    assert n not in OBR, n
    OBR[n] = (np.array(a, dtype=np.uint8), rodzaj); KOL.append(n)
def pusty(w=N, hh=N, k=None):
    a = np.zeros((hh, w, 4), np.uint8)
    if k is not None: a[:, :] = (*k, 255)
    return a
def pt(a, x, y, k, zaw=True):
    H, W = a.shape[:2]
    if zaw: x %= W; y %= H
    if 0 <= x < W and 0 <= y < H: a[y, x] = (*k, 255)
def pr(a, x0, y0, x1, y1, k):  # prostokąt włącznie
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): pt(a, x, y, k, False)
def los(z): return random.Random(z)

# ---------------------------------------------------------------- materiały i wycinanki
def gladkie(r, z, t=2):  # materiał: jedna barwa z rzadkim punktowaniem
    a, R = pusty(k=r[t]), los(z)
    for y in range(N):
        for x in range(N):
            if (x + 2 * y) % 8 == 0 and y % 4 == 1: pt(a, x, y, r[t - 1])
            if (x + 2 * y) % 8 == 4 and y % 4 == 3: pt(a, x, y, r[t + 1])
    return a
def rysunek(n, wiersze, kl, dopisz=None):
    H, W = len(wiersze), max(map(len, wiersze))
    a = pusty(W, H)
    for y, w in enumerate(wiersze):
        for x, c in enumerate(w):
            if c not in ". ": pt(a, x, y, kl[c], False)
    if dopisz: dopisz(a)
    zapisz(n, a, "wycinanka")
def kwiatek(n, r, tulipan=False):
    kl = {"a": r[0], "b": r[1], "c": r[2], "d": r[4], "z": ZLOTO[1] if r is not ZLOTO else POMAR[2], "y": ZLOTO[3] if r is not ZLOTO else POMAR[4],
          "g": LISC[1], "h": LISC[2], "i": LISC[4]}
    if tulipan:
        w = ["...a..b..c...",
             "...ab.bb.cc..",
             "...abbbbccc..",
             "...abbbcccd..",
             "...abbbcccd..",
             "....bbcccd...",
             ".....cccd....",
             "......hi.....",
             "......gi.....",
             ".g....gi...g.",
             ".gg...gi..gh.",
             "..gh..gi.ghi.",
             "..ghh.gi.hhi.",
             "...ghhgihhi..",
             "....ghgihi...",
             ".....hgii...."]
    else:
        w = ["....aab......",
             "...aabbc.....",
             ".aa.abc.bb...",
             "aabbzzzbbbc..",
             "aabzzzyybcc..",
             ".bbzzyybbc...",
             "..b.zyy.cd...",
             "...bbccd.....",
             "...bcccd.....",
             ".....gi......",
             ".....gi..gg..",
             ".gg..gi.ghh..",
             ".ghh.gighi...",
             "..ghhgihi....",
             "...hhgii.....",
             ".....gi......"]
    rysunek(n, w, kl)
# ================================================================ KLOCEK Z PIKSELOWĄ SKÓRĄ
# Skóra klocka: przód 4 i 2 pola szeroki (32 i 16 pikseli), w wysokości pełnego klocka (9) i płytki (3). Inne długości Mieszanka.luau składa z lewego i prawego końca.
# Barwa ma swoją rampę i materiał; klocek o barwie spoza listy bierze skórę neutralną „n” mnożoną przez barwę wierzchołka.
def mie(a, b, q): return tuple(int(x * q + y * (1 - q)) for x, y in zip(a, b))
NEUT = [tuple(int(255 * q) for q in k) for k in ((1, 1, 1), (.97, .97, .97), (.92, .92, .92), (.79, .77, .83), (.62, .59, .71), (.47, .43, .59))]
ZAPAS = {}
def skora(mat, r, w, hh, t, z):
    a, R = pusty(w, hh, r[t]), los(z)
    def T(i): return r[max(0, min(5, i))]
    dol, pr_ = hh - 1, w - 1
    if mat == "p":  # gładki klocek: jasny brzeg z góry i lewej, odblask, punktowany cień przy dole
        if hh > 3:
            for y in range(hh - 4, dol):
                for x in range(w):
                    if prog(x, y) < (y - hh + 5) * .16: pt(a, x, y, T(t + 1))
            pr(a, 2, 2, 4, 2, T(t - 2)); pt(a, 2, 3, T(t - 2)); pt(a, w - 4, 2, T(t - 1)); pt(a, w - 3, 2, T(t - 1))
        else: pr(a, 2, 1, 3, 1, T(t - 1))
    elif mat == "q":  # czysty klocek (zagrody): jasny pas u góry i pełny ciemniejszy pas przy dole, bez kropek
        if hh > 3:
            pr(a, 0, 1, pr_, 1, T(t - 1)); pr(a, 0, dol - 1, pr_, dol - 1, T(t + 1)); pr(a, 2, 3, 3, 3, T(t - 2)); pt(a, 2, 4, T(t - 2))
        else: pr(a, 2, 1, 3, 1, T(t - 1))
    elif mat == "d":  # drewno: dwie deski na klocek, słoje i kołki
        for y in range(hh):
            if hh > 3 and y == 4: pr(a, 0, y, pr_, y, T(t + 1))
            if hh > 3 and y == 5: pr(a, 0, y, pr_, y, T(t - 1))
        for y in ((1, 2, 3, 6, 7) if hh > 3 else (1,)):
            for _ in range(w // 16):
                x, d = R.randrange(2, w - 5), R.randrange(2, 6)
                pr(a, x, y, min(pr_ - 1, x + d), y, T(t + (1 if R.random() < .6 else -1)))
        if hh > 3:
            for x in (2, w - 3): pt(a, x, 2, T(t + 2)); pt(a, x, 7, T(t + 2))
    elif mat == "l":  # liście: spokojna plama, parę listków o pół tonu; światło i cień robi barwa klocków, nie obrazek
        L1, L3 = mie(T(t - 1), T(t), .55), mie(T(t + 1), T(t), .55)
        for i in range(w // 8 if hh > 3 else w // 16):
            x, y = i * (8 if hh > 3 else 16) + R.randrange(1, 4), 2 + (i % 2) * 3 if hh > 3 else 1
            for dx, dy, q in ((0, 0, L1), (1, 0, L1), (2, 0, L1), (0, 1, L1), (3, 1, L3), (1, 1, L3), (2, 1, L3)) if hh > 3 else ((0, 0, L1), (1, 0, L1)): pt(a, x + dx, y + dy, q, False)
        pr(a, 0, 0, pr_, 0, L1); pr(a, 0, dol, pr_, dol, mie(T(t + 1), T(t), .9 if hh > 3 else .7)); pr(a, pr_, 1, pr_, dol, L3)
        return a
    elif mat == "k":  # kamień: łaty i rysy
        for _ in range(w * hh // 24):
            x, y = R.randrange(1, w - 3), R.randrange(hh)
            pr(a, x, y, x + R.randrange(1, 3), y, T(t + 1 if R.random() < .7 else t - 1))
        if hh > 3:
            for x0 in range(10, w - 4, 14):
                for i, (dx, dy) in enumerate(((0, 0), (1, 1), (1, 2), (2, 3))): pt(a, x0 + dx, 3 + dy, T(t + 2))
            for x in range(w):
                if prog(x, 6) < .4: pt(a, x, 7, T(t + 1))
    elif mat == "c":  # drobna cegła: dwa rzędy na klocek
        for y in range(hh):
            rz = 0 if y < 5 else 1
            for x in range(w):
                q = (x + 4 * rz) % 8
                if hh > 3 and y == 4: pt(a, x, y, T(t + 1))
                elif q == 7 and y < dol: pt(a, x, y, T(t + 1))
                elif (q == 0 or y == 5) and hh > 3: pt(a, x, y, T(t - 1))
        for x0 in range(0, w, 8):
            if R.random() < .5 and hh > 3: pr(a, x0 + 1, 1, min(pr_, x0 + 6), 3, T(t + 1) if R.random() < .35 else T(t - 1))
    elif mat == "t":  # tkanina daszku: fałdy
        for y in range(hh):
            for x in range(w):
                q = x % 4
                if q == 1: pt(a, x, y, T(t - 1))
                elif q == 3 and (y + x // 4) % 2 == 0: pt(a, x, y, T(t + 1))
    elif mat in ("f", "g"):  # futro: krótkie kreski; g: z pręgą
        for _ in range(w * hh // 30):
            x, y = R.randrange(1, w - 2), R.randrange(hh)
            q = T(t - 1 if R.random() < .65 else t + 1); pt(a, x, y, q); pt(a, x, y + 1, q, False)
        if mat == "g":
            if hh > 3: pr(a, 0, 3, pr_, 5, POMAR[3]); pr(a, 0, 6, pr_, 6, POMAR[4])
            else: pr(a, 0, 1, pr_, 1, POMAR[3])
    # wspólne dla wszystkich: jasna krawędź z góry i lewej, ciemna z dołu i prawej, czyli spoina
    m = mat == "l"
    for x in range(w):
        if not m or R.random() < .6: pt(a, x, 0, T(t - 1))
        pt(a, x, dol, T(t + (2 if hh > 3 else 1)))
    for y in range(hh):
        if not m or y % 2: pt(a, 0, y, T(t - 1))
        pt(a, pr_, y, T(t + (2 if mat in "lk" else 1)))
    if hh > 3: pt(a, 0, 0, T(t - 2) if not m else T(t)); pt(a, pr_, dol, T(t + 3))
    return a
def prz(k, d): return "%02x%02x%02x" % (k[0], k[1], k[2] + d)
LISC2 = rampa("c8f078 a4e25e 80cc4e 5cb048 409048 2e7044")
JFUTRO = rampa("fffbe0 fff4c4 ffe8a0 f4cc78 d8a460 aa7a54")
WISNIA = rampa("ffe2ee ffbcd8 ff9ac4 ee78ac cc5890 98407a")
WISNIA2 = rampa("fff6fa ffe0ee ffc6de f6a4c8 dc80ac a85c90")
KLUCZE = []
def moj(n, a, rodzaj="obraz", zap=1):
    zapisz(n, a, rodzaj); ZAPAS[n] = zap
def skory(lista, wzor=("n", NEUT, "p", 2, 0)):  # skóry klocków; na końcu zawsze neutralna „n” dla barw spoza listy
    for i, (n, r, mat, t, d) in enumerate(lista + [wzor]):
        if n != "n":
            k = prz(r[t], d)
            assert k not in [q for q, _ in KLUCZE], "dwie skóry o tej samej barwie bazowej: " + n + " (zmień przesunięcie klucza)"
            KLUCZE.append((k, n))
        for w, wn in ((32, 4), (16, 2)):
            moj("s_%s_%db" % (n, wn), skora(mat, r, w, 9, t, 100 + i * 7 + wn)); moj("s_%s_%dp" % (n, wn), skora(mat, r, w, 3, t, 500 + i * 7 + wn))
# wierzchy klocków, neutralne: g gładki, w pod prawdziwą wypustkę (cień wokół niej), r z wypustką narysowaną
WYP = ["........", "..aaaa..", ".abbbbc.", ".abbbbc.", ".abbbbc.", ".abbbbc.", "..cccc..", "..dddd.."]
def wypustka(a, x0, y0, kl):
    for y, w in enumerate(WYP):
        for x, c in enumerate(w):
            if c in kl and kl[c] is not None: pt(a, x0 + x, y0 + y, kl[c])
def wierzch(rodz, w, d):
    r, a = NEUT, pusty(w, d, NEUT[2])
    for y in range(d):
        for x in range(w):
            if x == 0 or y == 0: pt(a, x, y, r[0])
            if x == w - 1 or y == d - 1: pt(a, x, y, r[3])
    for i in range(0, w, 8):
        for j in range(0, d, 8):
            if rodz == "w":
                for q in range(2, 7): pt(a, i + q, j + 7, r[4]); pt(a, i + 7, j + q, r[4])
                pt(a, i + 7, j + 7, r[4])
            elif rodz == "r": wypustka(a, i, j, {"a": r[0], "b": r[1], "c": r[3], "d": r[4]})
    if rodz == "g" and w > 8: pr(a, 2, 2, 4, 2, r[0]); pt(a, 2, 3, r[0])
    return a
def wierzchy():
    for rodz in "gwr":
        for w in (4, 2, 1):
            for d in (2, 1): moj("%s%dx%d" % (rodz, w, d), wierzch(rodz, w * 8, d * 8))
    a = pusty(8, 8, NEUT[1])  # wierzch prawdziwej wypustki
    wypustka(a, 0, 0, {"a": NEUT[0], "b": NEUT[1], "c": NEUT[2]}); pr(a, 2, 2, 3, 2, NEUT[0]); moj("wt", a)
    a = pusty(6, 2, NEUT[2]); pr(a, 0, 1, 5, 1, NEUT[4]); pt(a, 0, 0, NEUT[0]); pt(a, 5, 0, NEUT[3]); moj("wb", a)
    a, KROPKA = pusty(), mie(NEUT[2], NEUT[3], .5)  # mozaika: 8 × 8 małych klocków po 2 × 2 piksele, neutralnych; światło z lewej u góry, kropka cienia lekka, żeby biel z daleka nie szarzała
    for y in range(N):
        for x in range(N): pt(a, x, y, ((NEUT[0], NEUT[1]), (NEUT[1], KROPKA))[y % 2][x % 2])
    moj("mm", a, "pole", 2); moj("mp", pusty(4, 4, NEUT[0]), "pole", 2)  # mp: gładka barwa wypustki
# ziemia: spokojna trawa z pikseli; wypustka jest okrągła, symetryczna i o pół tonu od tła
ZWYP = [".aaaa.", "abbbba", "bbbbbb", "bbbbbb", "dbbbbd", ".cccc."]  # jasny brzeg od góry, ciemny od dołu, lewa strona taka sama jak prawa
def murawa(r, z, wyp=(), kepki=0, kwiat=None):  # wyp: na których z czterech pól stoi wypustka
    a, R = pusty(k=r[2]), los(z)
    kl = {"a": mie(r[1], r[2], .6), "b": mie(r[1], r[2], .28), "c": mie(r[3], r[2], .5), "d": mie(r[3], r[2], .3)}
    for i, j in wyp:
        for y, w in enumerate(ZWYP):
            for x, c in enumerate(w):
                if c != ".": pt(a, i * 8 + x + 1, j * 8 + y + 1, kl[c])
    wolne = [(i, j) for i in (0, 1) for j in (0, 1) if (i, j) not in wyp]
    for q in range(kepki):  # źdźbła na wolnych polach
        i, j = wolne[q % len(wolne)]
        x, y = i * 8 + R.randrange(1, 5), j * 8 + R.randrange(2, 6)
        pt(a, x, y - 1, kl["a"]); pt(a, x + 2, y - 1, kl["a"]); pt(a, x, y, kl["a"]); pt(a, x + 1, y, kl["c"]); pt(a, x + 2, y, kl["c"])
    if kwiat:  # kwiat 5 × 5 pikseli
        for (x, y), k in zip(((3, 3), (11, 11)), kwiat):
            for dy, w in enumerate((".aa..", "aabb.", "abzyb", ".byyb", "..bb.")):
                for dx, c in enumerate(w):
                    if c != ".": pt(a, x + dx - 1, y + dy - 1, {"a": k[0], "b": k[1], "z": ZLOTO[1] if k is not ZLOTO else POMAR[1], "y": ZLOTO[2] if k is not ZLOTO else POMAR[2]}[c])
    return a
WSZ = ((0, 0), (1, 0), (0, 1), (1, 1))
def chodnik(z):  # gładkie płytki 2 × 1 pole, rzędy przesunięte
    r, a, R = PIASEK, pusty(), los(z)
    for j in range(2):
        for x in range(N):
            q = (x + 8 * j) % N
            for v in range(8):
                t = 1 if (j + (z % 2)) % 2 == 0 else 2
                k = 3 if q == 15 or v == 7 else t - 1 if q == 0 or v == 0 else t
                if prog(x, v) < (v - 4) * .1 and k == t: k = t + 1 if t == 1 else t
                pt(a, x, j * 8 + v, r[k])
        for _ in range(2):
            x = (R.randrange(3, 12) + 8 * j) % N
            pt(a, x, j * 8 + R.randrange(2, 6), r[2 if j else 1])
    return a

# ---------------------------------------------------------------- strefy z boiskiem (Strefy/Czesci.luau)
def trawnik(r, z, kepki=3):  # płaska, spokojna ziemia: ledwo widoczne spoiny płyt 4 × 2 study i parę źdźbeł albo ziaren
    a, R, sp = pusty(k=r[2]), los(z), mie(r[3], r[2], .34)
    for j in range(2):
        for x in range(N):
            if R.random() < .8: pt(a, x, j * 8 + 7, sp)
        for v in range(7):
            if R.random() < .7: pt(a, 8 * j + 7, j * 8 + v, sp)
    for _ in range(kepki):
        x, y = R.randrange(N), R.choice((1, 2, 3, 4, 9, 10, 11, 12))
        pt(a, x, y, mie(r[1], r[2], .45)); pt(a, x + 1, y, mie(r[1], r[2], .45)); pt(a, x, y + 1, mie(r[3], r[2], .3))
    return a
KOT = {"A": (1, 1, 1), "B": (.93, .93, .94), "C": (.80, .78, .84), "D": (.70, .67, .78), "K": (.17, .13, .2), "N": (.52, .36, .42), "R": (.98, .74, .78)}
def kot_obraz(n, w, barwa):  # barwa futra albo koszulki; oczy, nos i policzki zostają swoje
    a = pusty(len(w[0]), len(w))
    for y, q in enumerate(w):
        for x, c in enumerate(q): pt(a, x, y, tuple(int((255 if c in "KNR" else b) * v) for v, b in zip(KOT[c], barwa)), False)
    moj(n, a)
def boisko(pasA, pasB, droga, futra, koszulki):  # wspólne obrazki strefy; rampy: jasny i ciemny pas murawy, płytki ścieżek; barwy kotów z trybun (6 futer, 5 koszulek)
    moj("pasA", trawnik(pasA, 51), "pole", 2); moj("pasB", trawnik(pasB, 61), "pole", 2)
    a = pusty(k=droga[1])  # duże płytki 2 × 2 study
    for y in range(N):
        for x in range(N):
            if x % 8 == 7 or y % 8 == 7: pt(a, x, y, mie(droga[2], droga[1], .8))
            elif x % 8 == 0 or y % 8 == 0: pt(a, x, y, mie(droga[0], droga[1], .7))
    moj("droga", a, "pole", 2)
    bok = ["AAAAAAAAAAAA", "ABBBBCABBBBC", "ABBBBCABBBBC", "ABBBBCABBBBC", "ACCCCCCCCCCC", "ABBCABBBBCAB", "ABBCABBBBCAB", "ABBCABBBBCAB", "CDDDDDDDDDDD"]
    assert len(futra) == 6 and len(koszulki) == 5, "Strefy/Czesci.luau liczy na 6 futer i 5 koszulek"
    for i, k in enumerate(futra, 1):
        kot_obraz("k_buzia%d" % i, ["AAAAAAAAAAAA", "ABBBBBBBBBBC", "ABBBBBBBBBBC", "ABKKBBBBKKBC", "ABKKBBBBKKBC", "ABKKBAABKKBC", "ABRBKNNKBRBC", "ABBBAKKABBBC", "CDDDDDDDDDDD"], h(k))
        kot_obraz("k_bok%d" % i, bok, h(k)); kot_obraz("k_ucho%d" % i, ["AAAA", "ANNC", "ANNC", "BNNC"], h(k))
    for i, k in enumerate(koszulki, 1): kot_obraz("k_kosz%d" % i, bok, h(k))

# ---------------------------------------------------------------- układanie i zapis
def zapas(a, rodzaj, G):
    H, W = a.shape[:2]
    if rodzaj == "pole":
        return np.pad(a, ((G, G), (G, G), (0, 0)), mode="wrap")[:, :, :3]
    b = np.pad(a, ((G, G), (G, G), (0, 0)), mode="edge" if rodzaj == "obraz" else "constant")
    kr = b[:, :, 3] > 0
    k = b[:, :, :3].astype(int)
    while not kr.all():  # rozlewanie barwy brzegu na puste piksele
        nk, nm = k.copy(), kr.copy()
        for y, x in zip(*np.where(~kr)):
            s = [(y + dy, x + dx) for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)) if 0 <= y + dy < b.shape[0] and 0 <= x + dx < b.shape[1] and kr[y + dy, x + dx]]
            if s: nk[y, x] = np.mean([k[q] for q in s], axis=0); nm[y, x] = True
        k, kr = nk, nm
    return k.astype(np.uint8)
def prostokaty(m):  # wycinanka → jak najmniej prostokątów
    m, out = m.copy(), []
    H, W = m.shape
    while m.any():
        naj = None
        for y in range(H):
            for x in range(W):
                if not m[y, x]: continue
                szer = W - x
                for d in range(H - y):
                    if not m[y + d, x]: break
                    w = 0
                    while w < szer and m[y + d, x + w]: w += 1
                    szer = min(szer, w)
                    if naj is None or szer * (d + 1) > naj[0]: naj = (szer * (d + 1), x, y, szer, d + 1)
        _, x, y, w, d = naj
        m[y:y + d, x:x + w] = False
        out.append((x, y, w, d))
    return out
def krawedzie(m):  # brzeg wycinanki: { x, y, długość, strona }, strona: 1 góra, 2 dół, 3 lewo, 4 prawo
    H, W = m.shape
    q = np.pad(m, 1)
    out = []
    for s, (dy, dx) in ((1, (-1, 0)), (2, (1, 0))):
        for y in range(H):
            x = 0
            while x < W:
                if m[y, x] and not q[y + 1 + dy, x + 1]:
                    d = 1
                    while x + d < W and m[y, x + d] and not q[y + 1 + dy, x + d + 1]: d += 1
                    out.append((x, y, d, s)); x += d
                else: x += 1
    for s, dx in ((3, -1), (4, 1)):
        for x in range(W):
            y = 0
            while y < H:
                if m[y, x] and not q[y + 1, x + 1 + dx]:
                    d = 1
                    while y + d < H and m[y + d, x] and not q[y + d + 1, x + 1 + dx]: d += 1
                    out.append((x, y, d, s)); y += d
                else: y += 1
    return out
def uloz(kartka0, zs, zw, klucz):  # zs: zapas wokół skór, zw: wokół wierzchów i obrazków leżących na klockach; None, gdy się nie mieszczą
    kartka, zajete, gdzie = kartka0.copy(), np.zeros((BOK, BOK), bool), {}
    # pola w kolejności rysowania (sąsiadują podobne barwy), potem reszta od największych
    for n in [n for n in KOL if OBR[n][1] == "pole"] + sorted((n for n in KOL if OBR[n][1] != "pole"), key=lambda n: klucz(*OBR[n][0].shape[:2])):
        a, rodz = OBR[n]
        G = zs if n.startswith("s_") else zw if ZAPAS.get(n) == 1 else ZAPAS.get(n, 2)
        H, W = a.shape[0] + 2 * G, a.shape[1] + 2 * G
        s = np.zeros((BOK + 1, BOK + 1), int); s[1:, 1:] = zajete.cumsum(0).cumsum(1)
        w = np.argwhere(s[H:, W:] - s[:-H, W:] - s[H:, :-W] + s[:-H, :-W] == 0)
        if not len(w): return None
        y, x = w[0]
        zajete[y:y + H, x:x + W] = True
        kartka[y:y + H, x:x + W] = zapas(a, rodz, G)
        gdzie[n] = (x + G, y + G, a.shape[1], a.shape[0])
    return kartka, gdzie, zajete
KLUCZE_UKL = (lambda d, s: (-d, -s), lambda d, s: (-s, -d), lambda d, s: -d * s)
def zloz(nie=None):  # nie = { "2b": "nazwy skór", "2p": …, "4b": …, "4p": … }: pola skór, z których nikt nie korzysta; Mieszanka.bok zastępuje brakujące sąsiednim
    nie = nie or {}
    KOL[:] = [n for n in KOL if not (n.startswith("s_") and n[2:].rsplit("_", 1)[0] in nie.get(n.rsplit("_", 1)[1], "").split())]
    kartka = np.zeros((BOK, BOK, 3), np.uint8); kartka[:, :] = CEL["tlo"]
    for zs, zw in ((4, 2), (3, 2), (2, 2), (2, 1), (1, 1)):  # najszerszy zapas, jaki się mieści: im szerszy, tym mniej z daleka skóry biorą barwę od sąsiadów
        wynik = next((w for w in (uloz(kartka, zs, zw, k) for k in KLUCZE_UKL) if w), None)
        if wynik: break
    else: sys.exit("Atlas pełny")
    kartka, gdzie, zajete = wynik
    Image.fromarray(kartka).resize((BOK * S, BOK * S), Image.NEAREST).save(CEL["png"], optimize=True)
    w = ["-- Zapisuje to narzedzia/mieszanka_atlas.py; nie poprawiaj ręcznie.",
         "-- nazwa = { x, y, szerokość, wysokość } w pikselach atlasu (bok %d); wycinanki mają jeszcze prostokąty p = { x, y, w, h, … } i brzeg b = { x, y, długość, strona, … }" % BOK,
         "return { BOK = %d, POLE = %d, o = {" % (BOK, N)]
    razem = 0
    for n in KOL:
        a, rodz = OBR[n]
        s = "\t%s = { %d, %d, %d, %d" % (n, *gdzie[n])
        if rodz == "wycinanka":
            m = a[:, :, 3] > 0
            p, b = prostokaty(m), krawedzie(m)
            razem += len(p)
            s += ", p = { %s }, b = { %s }" % (", ".join("%d, %d, %d, %d" % q for q in p), ", ".join("%d, %d, %d, %d" % q for q in b))
        w.append(s + " },")
    w.append("}, skory = { -- barwa klocka → jego skóra")
    for k, n in KLUCZE: w.append("\t[0x%s] = \"%s\"," % (k, n))
    open(CEL["lua"], "w", encoding="utf-8", newline="\n").write("\n".join(w) + "\n} }\n")
    print("zapas skór %d, obrazków %d, zajęte %.0f%% atlasu, prostokątów w wycinankach %d, %s %d KB" % (zs, len(KOL), 100 * zajete.mean(), razem, os.path.basename(CEL["png"]), os.path.getsize(CEL["png"]) // 1024))
    if "--podglad" in sys.argv:
        Image.fromarray(kartka).resize((BOK * 5, BOK * 5), Image.NEAREST).save(sys.argv[sys.argv.index("--podglad") + 1])
def nastroje():  # ten sam atlas w barwach nocy i papieru: <obraz>Noc.png, <obraz>Papier.png, układ bez zmian; wzory barw takie same jak NASTROJE w Boisko.luau
    a = np.asarray(Image.open(CEL["png"]).convert("RGB")).astype(float) / 255
    j = .52 + .5 * (a * (.30, .55, .15)).sum(2, keepdims=True)
    for n, b in (("Papier", np.minimum(1, j * (.96, .87, .70)) * .94 + a * .06), ("Noc", (.030, .024, .085) + a * (.30, .25, .50))):
        Image.fromarray((b * 255 + .5).astype(np.uint8)).save(CEL["png"][:-4] + n + ".png", optimize=True)
        print("nastrój:", os.path.basename(CEL["png"])[:-4] + n)
