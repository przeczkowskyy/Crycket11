#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas wulkanu (pas 5, VOLCANO FORGE): bazalt, ciepła cegła, żelazo, miedź i lawa, do tego kryształy, sztandar z młotami, koło zębate i ogniwo łańcucha.

python -B narzedzia/mix/wulkan.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixWulkan.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasWulkan.luau
W nocnej wersji lawa świeci dalej: zar() po nastroje() rozjaśnia same piksele lawy.
"""
from rysuj import *
ZIEMIA = rampa("a698b6 8e80a4 786a90 62567c 4a4062 342b48")  # bruk dookoła murawy
atlas("C11AMixWulkan", "MieszankaAtlasWulkan", ZIEMIA[2])

BAZALT = rampa("b0a4cc 8f83b0 6e6290 544a72 3e3558 2b2442")
BAZALT2 = rampa("cfc5de afa3c6 8e82aa 6f648c 52486e 383052")  # jaśniejszy: wierzchy, gzymsy, słupki
KAMIEN = rampa("fbf0ee e8dadb ccbcc4 a898a8 807084 5a4c66")   # lwie głowy
CEGLA = rampa("f8ac8c e08466 bc6050 944648 6c343f 482536")
SKALA = rampa("b896ac 987490 785674 5c405c 442e48 2e1e34")  # stoki wulkanu: cieplejsze od murów
ZELAZO = rampa("a8b2d0 808aaa 5c6688 444c6a 30364f 212538")
MIEDZ = rampa("ffdc92 ffb850 f0902e c8682c 944834 60303a")
LAWA = rampa("fff8b4 ffe468 ffc038 ff9020 f45e1c c6341e")
ZAR = rampa("ffa850 ee6c34 b84440 863444 5e2840 401e36")      # skała rozgrzana: brzeg krateru i koryta lawy
KRYSZTAL = rampa("ffdcff f8b0ff e27cf8 bc50e2 8c36b8 5c2686")
CZERWIEN = rampa("f69078 e05e5a ba3e4e 8e2c46 66203f 421937")
BELKA = rampa("f0b878 d6924e b06e3a 885032 62382e 40252c")
WEGIEL = rampa("7a7090 5a5072 423a58 302a44 221d34 171426")
skory([("bazalt", BAZALT, "k", 2, 0), ("bazalt2", BAZALT2, "k", 2, 0), ("kamien", KAMIEN, "p", 2, 0), ("skala", SKALA, "k", 2, 0), ("cegla", CEGLA, "c", 2, 0), ("zelazo", ZELAZO, "p", 2, 0), ("miedz", MIEDZ, "p", 2, 0),
       ("zloto", ZLOTO, "p", 2, 0), ("zar", ZAR, "k", 2, 0), ("krysztal", KRYSZTAL, "p", 2, 0), ("krysztal2", KRYSZTAL, "p", 1, 0), ("czerwien", CZERWIEN, "t", 2, 0), ("belka", BELKA, "d", 2, 0),
       ("wegiel", WEGIEL, "k", 2, 0), ("biel", BIEL, "p", 1, 0), ("dym", rampa("fff2ea f4dcd8 dcc2c8 b8a0b2 8e7a94 645672"), "l", 1, 0), ("dym2", rampa("f4dcd8 dcc2c8 c0a8b6 9c88a0 766684 544866"), "l", 2, 0),
       ("dal", rampa("fcc0a4 f0a692 da8c88 bc7280 985a74 704260"), "k", 2, 0), ("dal2", rampa("f0ae9a de948a c67c82 a6647a 844e6e 603a5c"), "k", 2, 0)])  # dalekie góry: ciemny róż w barwie zachodu
wierzchy()
# murawa z ciepłego, ceglastego bazaltu (na wzorze fiolet, ale taki ma już kosmos): rudy kotek jest od niej wyraźnie jaśniejszy i bardziej nasycony
boisko(rampa("deb4b0 c8969a b07e88 966876 744e62 50364c"), rampa("c8969a b07e88 9c6c7a 845a6c 664458 462e44"), rampa("f0e4ea dacbd6 c2b1c4 a392aa 7e6e8a 5a4c68"),
       "f8a24c fff6e8 9088ac f8d68e ee8a78 d4a0ee".split(), "ff9628 5cc8f0 fffaf0 e0485a ffd24a".split())

# ---------------------------------------------------------------- ziemia i lawa
def szczeliny(a, linie, k, brzeg=None):  # łamane pęknięcia po 1 pikselu
    for x, y, ruchy in linie:
        for r in ruchy:
            pt(a, x, y, k)
            if brzeg: pt(a, x, y + 1, brzeg)
            dx, dy = {"p": (1, 0), "d": (0, 1), "l": (-1, 0), "g": (0, -1)}[r]; x += dx; y += dy
def lawa(z, prog):  # plamy 2 × 2 piksele, na brzegach pasuje sama do siebie; prog: od których wartości ton 4, 3, 2 (dalej 1)
    a, R = pusty(), los(z)
    for j in range(8):
        for i in range(8):
            f = math.sin((i + 1.4 * math.sin(j * math.pi / 4 + z)) * math.pi / 4) + .6 * math.sin((2 * j + i) * math.pi / 4 + 2 * z) + R.uniform(-.25, .25)
            t = 4 if f < prog[0] else 3 if f < prog[1] else 2 if f < prog[2] else 1
            pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, LAWA[t])
    return a
moj("bruk1", trawnik(ZIEMIA, 3, 2), "pole", 2); moj("bruk2", trawnik(ZIEMIA, 11, 4), "pole", 2)
a = trawnik(ZIEMIA, 5, 1)  # bruk z żarzącą się szczeliną
szczeliny(a, [(2, 5, "pppdpppp"), (9, 11, "ppdppp")], LAWA[4], ZIEMIA[4])
for x, y in ((4, 5), (6, 6), (11, 12)): pt(a, x, y, LAWA[2])
moj("bruk3", a, "pole", 2)
a = pusty(k=BAZALT[4])  # skorupa: ciemny brzeg lawy
for x0, y0, w, d in ((0, 0, 6, 4), (7, 0, 8, 6), (0, 5, 6, 6), (7, 7, 5, 4), (13, 7, 2, 8), (0, 12, 4, 3), (5, 12, 7, 3)):
    pr(a, x0, y0, x0 + w - 1, y0 + d - 1, BAZALT[3]); pr(a, x0, y0, x0 + w - 1, y0, BAZALT[2])
szczeliny(a, [(6, 0, "dddddddddddddddd"), (0, 11, "pppppppppppp")], LAWA[4])
for x, y in ((6, 3), (6, 4), (6, 9), (3, 11), (10, 11), (12, 11)): pt(a, x, y, LAWA[2])
moj("skorupa", a, "pole", 2)
moj("lawa1", lawa(1, (-1.35, .55, 2)), "pole", 2); moj("lawa2", lawa(4, (-9, -1.2, .75)), "pole", 2)  # lawa1: brzeg, lawa2: gorący środek
a = pusty(k=ZELAZO[2])  # krata w ziemi: rama, trzy szpary, w nich żar
pr(a, 0, 0, 15, 0, ZELAZO[1]); pr(a, 0, 0, 0, 15, ZELAZO[1]); pr(a, 0, 15, 15, 15, ZELAZO[3]); pr(a, 15, 0, 15, 15, ZELAZO[3])
for x in (2, 7, 12):
    pr(a, x, 2, x + 1, 13, LAWA[3]); pr(a, x, 5, x + 1, 9, LAWA[2]); pr(a, x, 2, x + 1, 2, LAWA[4]); pr(a, x + 2, 2, x + 2, 13, ZELAZO[1]); pr(a, x - 1, 2, x - 1, 13, ZELAZO[3])
moj("krata", a, "pole", 2)
def skora_lawy(w, hh, z):  # klocek lawy bez twardej ramki: żółte plamy na pomarańczu, tylko dół i prawa strona o ton ciemniejsze, więc klocki zlewają się w strugę
    a, R = pusty(w, hh, mie(LAWA[2], LAWA[3], .4)), los(z)
    for i in range(0, w, 8):
        if hh > 3:
            x, y = i + R.randrange(1, 4), R.randrange(1, 4)
            pr(a, x, y, min(w - 2, x + 3), y + 3, LAWA[1]); pr(a, x + 1, y + 1, min(w - 2, x + 2), y + 2, LAWA[0])
            x, y = i + R.randrange(0, 5), R.choice((0, 6)); pr(a, x, y, x + 2, y + 1, LAWA[4])
        else: pr(a, i + 1, 0, i + 4, 1, LAWA[1])
    pr(a, 0, hh - 1, w - 1, hh - 1, LAWA[3]); pr(a, w - 1, 0, w - 1, hh - 1, LAWA[3]); pr(a, 0, 0, 0, hh - 1, LAWA[3])
    return a
KLUCZE.insert(0, (prz(LAWA[3], 0), "lawa"))
for w, wn in ((32, 4), (16, 2)):
    moj("s_lawa_%db" % wn, skora_lawy(w, 9, 7 + wn)); moj("s_lawa_%dp" % wn, skora_lawy(w, 3, 9 + wn))

# ---------------------------------------------------------------- obrazki
def obrys(a, k):  # ciemny brzeg dookoła rysunku, żeby odcinał się od tła
    H, W = a.shape[:2]
    m = a[:, :, 3] > 0
    for y, x in zip(*np.where(~m)):
        if any(0 <= y + j < H and 0 <= x + i < W and m[y + j, x + i] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): a[y, x] = (*k, 255)
a = pusty(20, 34)  # sztandar 5 × 8.5 studa: miedziana listwa, czerwone pole ze skrzyżowanymi młotami, dół w ząb schodkami
for y in range(34):
    w = 10 if y < 26 else 10 - 2 * ((y - 26) // 2 + 1) + 1
    for x in range(20):
        i = abs(x - 9.5)
        if i > w: continue
        rama = i > w - 2 or y < 2 or y > 31
        k = (MIEDZ[1] if x < 1 or y < 1 else MIEDZ[3] if x > 18 or y > 25 and i > w - 1 else MIEDZ[2]) if rama else CZERWIEN[3 if y < 4 or (x + 2 * y) % 11 == 0 else 2]
        pt(a, x, y, k, False)
def mlot(x, y):  # młot pod kątem 45°: 0 nic, 1 trzonek, 2 obuch
    u, v = (x - y) / math.sqrt(2), (x + y) / math.sqrt(2)
    return 2 if 4.4 < u < 8.2 and abs(v) < 3.4 else 1 if -9.4 < u <= 4.4 and abs(v) < .95 else 0
for y in range(-9, 10):  # obuch jaśniejszy z góry, trzonki krzyżują się w środku
    for x in range(-8, 8):
        q = max(mlot(x + .5, y + .5), mlot(-x - .5, y + .5))
        if q: pt(a, x + 10, y + 14, KREM[0] if q == 2 else KREM[1], False)
        elif max(mlot(x + .5, y - .5), mlot(-x - .5, y - .5)): pt(a, x + 10, y + 14, CZERWIEN[4], False)
zapisz("sztandar", a, "wycinanka")

a = pusty(32, 32)  # koło zębate: średnica 8 studów, osiem zębów, cztery okna
for y in range(32):
    for x in range(32):
        i, j = (x // 2) - 7.5, (y // 2) - 7.5
        r, A = math.hypot(i, j), math.atan2(j, i)
        zab = max(abs(i), abs(j)) < 8 and (min(abs(i), abs(j)) < 1.6 or abs(abs(i) - abs(j)) < 2.1 and r < 8.4)
        if not (r < 6.6 or zab): continue
        if 2.4 < r < 4.9 and min(abs(i), abs(j)) > .9: continue
        t = 2
        if r < 2.4: k = MIEDZ[1 if i + j < -1 else 2 if i + j < 1.5 else 3]
        else:
            t = 0 if i + j < -5 else 2 if i + j > 5 else 1
            if 5 < r < 6: t += 1
            k = ZELAZO[t]
        if r < 1: k = ZELAZO[4]
        pt(a, x, y, k, False)
zapisz("kolo", a, "wycinanka")
rysunek("ogniwo", [".aaaaa.", "aabbbbc", "ab...bc", "ab...bc", "ab...bc", "ab...bc", "ab...bc", "abbbbcc", ".ccccc."], {"a": ZELAZO[0], "b": ZELAZO[2], "c": ZELAZO[3]})

def okno(w, hh, slupki, z):  # rozżarzone okno: miedziana rama, żar jaśniejszy w środku, przed nim żelazna krata
    a, R = pusty(w, hh, MIEDZ[3]), los(z)
    pr(a, 0, 0, w - 1, 0, MIEDZ[1]); pr(a, 0, 0, 0, hh - 1, MIEDZ[1])
    for y in range(1, hh - 1):
        for x in range(1, w - 1):
            q = math.hypot((x - w / 2 + .5) / (w / 2), (y - hh * .62) / (hh * .62)) + R.uniform(-.1, .1)
            pt(a, x, y, LAWA[1 if q < .35 else 2 if q < .62 else 3 if q < .95 else 4])
    for x in slupki: pr(a, x, 1, x, hh - 2, ZELAZO[4])
    return a
moj("okno", okno(12, 14, (4, 7), 3)); moj("okno2", okno(16, 10, (5, 10), 5))
a = okno(24, 22, (5, 9, 14, 18), 8)  # palenisko w ścianie: sklepienie schodkami, krata z poprzeczką
for y, w in enumerate((6, 6, 4, 4, 2, 2)):
    pr(a, 0, y, w - 1, y, CEGLA[2]); pr(a, 24 - w, y, 23, y, CEGLA[2]); pt(a, w, y, CEGLA[4]); pt(a, 23 - w, y, CEGLA[4])
    if y % 2 == 0: pr(a, 0, y, w - 1, y, CEGLA[1]); pr(a, 24 - w, y, 23, y, CEGLA[1])
pr(a, 1, 14, 22, 14, ZELAZO[2]); pr(a, 1, 15, 22, 15, ZELAZO[4])
moj("palenisko", a)
a, R = pusty(16, 14, LAWA[5]), los(6)  # głąb pieca: u góry ciemna czerwień, niżej jaśniej, płomienie schodkami
for i in range(8):
    for t, y0 in ((4, 5 + R.randrange(-1, 2)), (3, 9 + R.randrange(-1, 2)), (2, 12)): pr(a, 2 * i, y0, 2 * i + 1, 13, LAWA[t])
moj("piec", a)

def z_klockow(n, wiersze, kl):  # obrazek z małych klocków 2 × 2 piksele; kl: znak → rampa
    a = pusty(2 * len(wiersze[0]), 2 * len(wiersze))
    for j, q in enumerate(wiersze):
        for i, c in enumerate(q):
            if c in kl: pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, kl[c][2]); pt(a, 2 * i, 2 * j, kl[c][1]); pt(a, 2 * i + 1, 2 * j + 1, kl[c][3])
    zapisz(n, a, "wycinanka")
z_klockow("lapa", ["..ZZ.ZZ..", "..ZZ.ZZ..", "ZZ.....ZZ", "ZZ.ZZZ.ZZ", "..ZZZZZ..", ".ZZZZZZZ.", ".ZZZ.ZZZ."], {"Z": ZLOTO})
zloz()
nastroje()

def zar():  # noc: lawa i rozgrzane okna przygasają mniej niż reszta, więc wulkan widać też w ciemnym nastroju
    dzien = np.asarray(Image.open(CEL["png"]).convert("RGB")).astype(float) / 255
    n = CEL["png"][:-4] + "Noc.png"
    noc = np.asarray(Image.open(n).convert("RGB")).astype(float) / 255
    m = np.zeros(dzien.shape[:2], bool)
    for k in LAWA[1:5]: m |= (np.abs(dzien - np.array(k) / 255).max(2) < .01)
    noc[m] = dzien[m] * (.80, .52, .50) + (.02, .01, .05)
    Image.fromarray((noc * 255 + .5).clip(0, 255).astype(np.uint8)).save(n, optimize=True)
zar()
