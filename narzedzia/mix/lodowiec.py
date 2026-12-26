#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas lodowca (pas 7, AURORA GLACIER): lodowa murawa, śnieg z łapkami, lód w pionowych słupach, okapy z soplami, mury zamku, śnieżne gałęzie i barwy zorzy.

python -B narzedzia/mix/lodowiec.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixLodowiec.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasLodowiec.luau
Nocą zorza, lampy i okna (pola z listy LAMPY) zostają zapalone: mają w obrazku Noc te same barwy co w dzień.
"""
import re
from rysuj import *
SNIEG = rampa("ffffff f2f7ff d7e4f8 aebfe6 8494cc 5f6aa6")  # chłodny śnieg, cień idzie w fiolet
atlas("C11AMixLodowiec", "MieszankaAtlasLodowiec", SNIEG[2])

LOD = rampa("c8f0ff 8cd2f8 54aeea 3686d0 2b60ac 26427e")  # ściany lodowca
LOD2 = rampa("8ccdf6 5aa4e4 3b7cca 2d5aa6 263f82 20295e")  # głęboki lód
KRYSZ = rampa("f2ffff bcf8ff 78e8fc 40c4f2 2c94d8 2a64ac")
FIOL = rampa("f6e0ff e0b2ff bc80f6 9458d4 6c40a8 482c78")
ZAMEK = rampa("ffffff eef1ff d5daf8 aab0e4 7e84c6 585c9c")  # jasny kamień zamku i bram, lekko lila
GRANAT2 = rampa("7c9ce8 4c6cc6 3050a4 254086 1d3068 17224c")
DREWNO2 = rampa("c89068 aa7250 8a583e 6c4236 523030 382226")
DESKI = rampa("ffe0a4 f4c078 dc9c54 b87840 8e583a 603c36")
LILIA = rampa("dcd4ff bcb2f6 988ee0 766cc2 58509c 3e3a74")
IGLA2 = rampa("6cc8a4 3f9e86 2b7c70 21605e 1b464e 17323e")
MIETA = rampa("d8fff0 a0ffda 5cf2b8 34ca9a 2a9884 26686c")
WEGIEL = rampa("8088b0 5a6090 40446e 2e3154 21223e 17172c")
CEGLA = rampa("ffffff f4f8ff dfe9fb b4c4ea 8898d0 626eaa")

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys, los): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh, los(len(n) * 31 + w + hh)); moj("s_%s_%d%s" % (n, wn, q), a)
def slupy(r, t=2):  # lód: pionowe słupy różnej szerokości, każdy z jasną lewą krawędzią
    def f(a, w, hh, R):
        x = 0
        while x < w:
            d = min(w - x, R.choice((2, 3, 4, 5)))
            q = R.choice((0, .35, -.3, .15, -.12))
            k = mie(r[t - 1], r[t], q) if q >= 0 else mie(r[t + 1], r[t], -q)
            pr(a, x, 0, x + d - 1, hh - 1, k)
            pr(a, x, 0, x, hh - 1, mie(r[t - 1], k, .55))
            if hh > 3 and d > 3: pr(a, x + 1, 2, x + 1, R.choice((3, 4, 5)), mie(r[t - 1], r[t], .75))
            x += d
        pr(a, 0, hh - 1, w - 1, hh - 1, mie(r[t + 1], r[t], .35)); pr(a, w - 1, 0, w - 1, hh - 1, mie(r[t + 1], r[t], .5))  # słaba spoina: ściana ma się czytać w pionie
    return f
ZEBY = (3, 5, 4, 2, 2, 4, 6, 5, 3, 2, 3, 4, 4, 2, 3, 3)  # jak głęboko śnieg i sople schodzą w tej kolumnie, 16 kolumn i od nowa
def okap(pod, sople=True):  # śnieżna czapa zwisa na to, co pod nią; sam dół zębów jest z lodu
    def f(a, w, hh, R):
        pod(a, w, hh, R)
        for x in range(w):
            z = ZEBY[x % 16] if hh > 3 else 1 + (ZEBY[x % 16] > 3)
            for y in range(min(hh, z + 1)):
                pt(a, x, y, SNIEG[0] if y == 0 else SNIEG[1] if y < z - 1 or not sople else SNIEG[2] if y < z else KRYSZ[1])
            if hh > 3 and z + 1 < hh: pt(a, x, z + 1, mie(LOD2[3], tuple(int(v) for v in a[z + 1, x, :3]), .45))  # cień pod okapem
    return f
def igly(a, w, hh, R):  # gałęzie: ząbki igieł
    r = IGLA2
    for x in range(w):
        for y in range(hh):
            q = (x + 2 * (y // 3)) % 4
            pt(a, x, y, r[1] if q == 0 and y % 3 == 0 else r[3] if q == 3 or y == hh - 1 else r[2])
def mur_z(a, w, hh, R):  # gładki kamień z delikatnymi spoinami: podkład pod okap
    r = ZAMEK
    pr(a, 0, 0, w - 1, hh - 1, r[2])
    for x in range(0, w, 8): pr(a, x, 0, x, hh - 1, r[1]); pr(a, x + 7, 0, x + 7, hh - 1, r[3])
    pr(a, 0, hh - 1, w - 1, hh - 1, r[3])
wlasna("lod", LOD, 2, 0, slupy(LOD)); wlasna("lod2", LOD2, 2, 0, slupy(LOD2))
wlasna("okap", SNIEG, 1, 1, okap(slupy(LOD))); wlasna("okap_z", SNIEG, 1, 2, okap(mur_z)); wlasna("galaz", SNIEG, 1, 3, okap(igly, False))
skory([("snieg", SNIEG, "p", 1, 0), ("snieg2", SNIEG, "p", 2, 0), ("krysz", KRYSZ, "p", 2, 0), ("krysz_j", KRYSZ, "p", 1, 0), ("fiol", FIOL, "p", 2, 0), ("zamek", ZAMEK, "p", 2, 0), ("zamek2", ZAMEK, "p", 3, 0),
       ("granat", GRANAT2, "p", 2, 0), ("drewno", DREWNO2, "d", 2, 0), ("deski", DESKI, "d", 2, 0), ("lilia", LILIA, "p", 2, 0), ("lilia2", LILIA, "p", 3, 0), ("igla", IGLA2, "l", 2, 0),
       ("mieta", MIETA, "p", 2, 0), ("czerw", CZERW, "p", 2, 0), ("pomar", POMAR, "p", 2, 0), ("wegiel", WEGIEL, "p", 2, 0), ("cegla", CEGLA, "c", 2, 0),
       ("dal", rampa("a4d0f0 82b4e2 6496d0 4e78b8 40609e 344a80"), "q", 2, 0)])  # dalekie góry: przygaszone
wierzchy()
boisko(rampa("d0f0ff b0e2fc 92d2f8 70b6e8 5494d0 4272ac"), rampa("b4e2fc 92d0f8 74bcf0 589edc 4682c4 3a66a2"), rampa("fbfdff e6eefc cfdcf6 a4b6e2 7c8cc6 5c689e"),
       "fff4ea 6a6694 ffc65e e8a08c b9c4e6 f6a24c".split(), "f4525e 5cf2b8 fff8f0 8a5ce8 ffb83c".split())

# ---------------------------------------------------------------- ziemia: śnieg i zamarznięty staw
def zaspa(z):  # dwa miękkie garby śniegu
    a = trawnik(SNIEG, z, 0)
    j, c = mie(SNIEG[1], SNIEG[2], .8), mie(SNIEG[3], SNIEG[2], .4)
    for x0, y0, d in ((1, 4, 10), (7, 11, 8)):
        for i in range(d):
            y = y0 - (1 if 2 < i < d - 3 else 0)
            pt(a, x0 + i, y, j); pt(a, x0 + i, y + 1, j if 1 < i < d - 2 else c); pt(a, x0 + i, y + 2, c)
    return a
def lapki(z):  # odcisk kociej łapy
    a = trawnik(SNIEG, z, 0)
    k, d = mie(SNIEG[3], SNIEG[2], .75), mie(SNIEG[1], SNIEG[2], .7)
    for x0, y0 in ((2, 9), (9, 2)):
        for x, y in ((0, 1), (2, 0), (4, 1), (1, 3), (2, 3), (3, 3), (1, 4), (2, 4), (3, 4)): pt(a, x0 + x, y0 + y, k)
        for x in (1, 2, 3): pt(a, x0 + x, y0 + 5, d)
    return a
def staw(z, rysy):  # gładki lód: szerokie ukośne smugi światła i pęknięcia
    a, R = pusty(k=LOD[2]), los(z)
    for y in range(N):
        for x in range(N):
            q = (x + y + z) % 16
            if q in (0, 1, 2): pt(a, x, y, mie(LOD[1], LOD[2], .5))
            elif q in (5,): pt(a, x, y, mie(LOD[1], LOD[2], .3))
            elif q in (10, 11, 12): pt(a, x, y, mie(LOD[3], LOD[2], .25))
    for _ in range(rysy):
        x, y = R.randrange(2, 8), R.randrange(1, 5)
        for i in range(R.randrange(6, 10)):
            pt(a, x, y, LOD[0]); x += R.choice((0, 1, 1)); y += R.choice((0, 1, 1))
    return a
moj("sn1", trawnik(SNIEG, 3, 2), "pole", 2); moj("sn2", zaspa(5), "pole", 2); moj("sn3", lapki(7), "pole", 2)
moj("staw1", staw(4, 0), "pole", 2); moj("staw2", staw(4, 1), "pole", 2)
a = trawnik(KRYSZ, 9, 0)  # brzeg stawu: szron
for y in range(N):
    for x in range(N):
        pt(a, x, y, mie(SNIEG[1], KRYSZ[1], .55 if prog(x, y) < .55 else .25))
moj("szron", a, "pole", 2)

# ---------------------------------------------------------------- zamek
def cegielki(a, r, t):  # bloki 8 × 6 pikseli, rzędy przesunięte; górny brzeg jasny, dolny ciemny
    H, W = a.shape[:2]
    for y in range(H):
        for x in range(W):
            q, v = (x + 4 * (y // 6 % 2)) % 8, y % 6
            pt(a, x, y, mie(r[t + 1], r[t], .75) if q == 7 or v == 5 else mie(r[t - 1], r[t], .8) if q == 0 or v == 0 else r[t], False)
def ostroluk(a, x0, y0, w, hh, ramka, szyba):  # okno albo brama ze spiczastym łukiem ze schodków, brzeg o jeden piksel
    for y in range(hh):
        c = max(0, (w // 2) - 1 - y)  # ile ściętych pikseli z każdej strony w tym rzędzie
        for x in range(c, w - c):
            br = x in (c, c + 1, w - 1 - c, w - 2 - c) and w > 8 or x in (c, w - 1 - c) or y == 0 or (y < w // 2 and x in (c, w - 1 - c))
            pt(a, x0 + x, y0 + y, ramka[0] if br and x < w // 2 else ramka[1] if br else szyba(x, y), False)
a = pusty(24, 27)  # ściana wieży z oknem: 6 × 6,75 studa
cegielki(a, ZAMEK, 2)
pr(a, 0, 0, 2, 26, ZAMEK[1]); pr(a, 21, 0, 23, 26, ZAMEK[3]); pr(a, 0, 0, 0, 26, ZAMEK[0])
ostroluk(a, 7, 5, 10, 17, (GRANAT2[2], GRANAT2[3]), lambda x, y: KRYSZ[0] if (x + y) % 9 < 2 else KRYSZ[1] if y < 9 else KRYSZ[2])
pr(a, 11, 7, 12, 20, GRANAT2[2]); pr(a, 8, 14, 15, 14, GRANAT2[2]); pr(a, 6, 22, 17, 22, ZAMEK[0]); pr(a, 6, 23, 17, 23, ZAMEK[4])
moj("wieza_o", a)
a = pusty(24, 27)  # ta sama ściana bez okna
cegielki(a, ZAMEK, 2)
pr(a, 0, 0, 2, 26, ZAMEK[1]); pr(a, 21, 0, 23, 26, ZAMEK[3]); pr(a, 0, 0, 0, 26, ZAMEK[0])
moj("wieza_g", a)
a = pusty(28, 34)  # brama zamku: 7 × 8,5 studa, w środku lodowe światło i śnieżynka
cegielki(a, ZAMEK, 2)
ostroluk(a, 2, 1, 24, 33, (GRANAT2[1], GRANAT2[3]), lambda x, y: KRYSZ[1] if x in (11, 12) else KRYSZ[2] if abs(x - 11.5) < 5 else KRYSZ[3] if abs(x - 11.5) < 8 else LOD2[2])
PLATEK = ["....w....", ".w..w..w.", "..w.w.w..", "...www...", "wwwwwwwww", "...www...", "..w.w.w..", ".w..w..w.", "....w...."]
for y, w in enumerate(PLATEK):
    for x, c in enumerate(w):
        if c == "w": pr(a, 5 + 2 * x, 12 + 2 * y, 6 + 2 * x, 13 + 2 * y, BIEL[0])
moj("portal", a)
a = pusty(20, 40)  # zamarznięty wodospad 5 × 10 studów: jasne strugi, na dole piana
R = los(77)
x = 0
while x < 20:
    d = min(20 - x, R.choice((1, 2, 2, 3)))
    k = R.choice((KRYSZ[0], KRYSZ[1], KRYSZ[1], KRYSZ[2], KRYSZ[2], KRYSZ[3], LOD[2]))
    pr(a, x, 0, x + d - 1, 39, k)
    for _ in range(3):
        y = R.randrange(2, 34); pr(a, x, y, x, y + R.randrange(2, 5), KRYSZ[0])
    x += d
for x in range(20):
    pr(a, x, 0, x, 1 + ZEBY[x % 16] // 2, SNIEG[0]); pr(a, x, 39 - ZEBY[(x + 5) % 16], x, 39, SNIEG[0] if x % 5 else SNIEG[1])
moj("wodospad", a)

# ---------------------------------------------------------------- znaki i twarze
PROP = pusty(22, 28)  # proporzec ze śnieżynką w białej ramie, dół zwężony schodkami
for y in range(28):
    c = max(0, y - 20)
    for x in range(c, 22 - c):
        br = x in (c, 21 - c) or y in (0, 27) or (y > 19 and x in (c + 1, 20 - c))
        pt(PROP, x, y, ZAMEK[0] if br and x < 11 else ZAMEK[3] if br else GRANAT2[2] if x < 18 - c else GRANAT2[3], False)
SNIEZYNKA = [
    ".......w.......", ".....w.w.w.....", "......www......", ".w.....w.....w.", ".w.w...w...w.w.", "..ww...w...ww..", ".wwww..w..wwww.", ".....wwwww.....",
    ".wwww..w..wwww.", "..ww...w...ww..", ".w.w...w...w.w.", ".w.....w.....w.", "......www......", ".....w.w.w.....", ".......w......."]
for y, w in enumerate(SNIEZYNKA):
    for x, c in enumerate(w):
        if c == "w": pt(PROP, x + 4, y + 5, GRANAT2[4], False)
for y, w in enumerate(SNIEZYNKA):
    for x, c in enumerate(w):
        if c == "w": pt(PROP, x + 3, y + 4, BIEL[0], False)
zapisz("proporzec", PROP, "wycinanka")
a = pusty(16, 14, KRYSZ[1])  # szyba lodowej latarni
for y in range(14):
    for x in range(16):
        if x in (0, 15) or y in (0, 13) or x in (7, 8): pt(a, x, y, GRANAT2[2] if x < 15 and y < 13 else GRANAT2[4])
        elif y < 4: pt(a, x, y, KRYSZ[0])
        elif y > 9: pt(a, x, y, KRYSZ[2])
for x in (3, 11): pr(a, x, 3, x + 1, 7, BIEL[0])
moj("szyba", a)
a = pusty(14, 14, CEGLA[2])  # wejście do igla: ciepłe światło w środku
for y in range(14):
    for x in range(14):
        c = max(0, 3 - y)
        if x < c or x > 13 - c: pt(a, x, y, CEGLA[1])
        elif x < c + 2 or x > 11 - c or y < 2: pt(a, x, y, CEGLA[0] if x < 7 else CEGLA[3])
        else: pt(a, x, y, ZLOTO[0] if 5 <= x <= 8 and 5 < y < 11 else ZLOTO[1] if y > 4 else ZLOTO[2])
moj("wejscie", a)
TW = {"s": SNIEG[1], "S": SNIEG[2], "w": BIEL[0], "k": WEGIEL[4], "o": POMAR[2], "O": POMAR[3], "r": ROZ[1], "d": SNIEG[3]}
def twarz(n, wiersze, kl):
    a = pusty(len(wiersze[0]), len(wiersze))
    for y, w in enumerate(wiersze):
        for x, c in enumerate(w): pt(a, x, y, kl[c], False)
    moj(n, a)
BUZIA = ["wwwwwwwwwwwwwwww", "wsssssssssssssSd", "wsssssssssssssSd", "wsskwsssssskwsSd", "wsskksssssskksSd", "wsskksssssskksSd", "wssssssoossssssd", "wsrrsssOOsssrrSd", "wsssksskksskssSd", "wssssksskskssssd".replace("ksskskss", "ssksskss"), "wsssskksskksssSd", "SdddddddddddddSd"]
twarz("balwan", BUZIA, TW)
LK = {"s": KRYSZ[1], "S": KRYSZ[2], "w": KRYSZ[0], "k": GRANAT2[3], "o": FIOL[2], "O": FIOL[3], "r": FIOL[1], "d": KRYSZ[3]}
twarz("lodkot", BUZIA, LK)

# zorza: czyste barwy; dolny brzeg jasny, ku górze coraz bliżej nieba
for n, s in (("z", "ccffe0 6cf8b4 38dcaa 26a8a4 2478a0"), ("v", "ffd0ff e48cfc a868f0 6c58d0 3c4cac")):
    for i, k in enumerate(s.split(), 1): moj("%s%d" % (n, i), pusty(4, 4, h(k)), "pole", 2)
zloz()
nastroje()

LAMPY = ("szyba", "wejscie", "portal", "z1", "z2", "z3", "z4", "z5", "v1", "v2", "v3", "v4", "v5")
KAMIEN_ = [r * 65536 + g * 256 + b for r, g, b in ZAMEK + CEGLA + [mie(ZAMEK[3], ZAMEK[2], .75), mie(ZAMEK[1], ZAMEK[2], .8)]]
spis = open(CEL["lua"], encoding="utf-8").read()
dzien, noc = (np.array(Image.open(CEL["png"][:-4] + n + ".png").convert("RGB")) for n in ("", "Noc"))
for n in LAMPY:
    x, y, w, hh = map(int, re.search(r"\t%s = \{ (\d+), (\d+), (\d+), (\d+)" % n, spis).groups())
    gdzie = (slice((y - 1) * S, (y + hh + 1) * S), slice((x - 1) * S, (x + w + 1) * S))
    swieci = ~np.isin((dzien[gdzie].astype(int) * (65536, 256, 1)).sum(2), KAMIEN_)  # kamień i śnieg wokół okna gasną razem z murem
    noc[gdzie][swieci] = dzien[gdzie][swieci]
Image.fromarray(noc).save(CEL["png"][:-4] + "Noc.png", optimize=True)
print("nocą zapalone:", ", ".join(LAMPY))
