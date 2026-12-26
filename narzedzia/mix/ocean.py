#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas oceanu (pas 4, CORAL COVE): turkusowa murawa, jasny piasek i woda laguny, fale z pianą, fioletowa rafa, koralowce, ciemne i złote drewno.

python -B narzedzia/mix/ocean.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixOcean.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasOcean.luau
Nocą lampy (pola z listy LAMPY) zostają zapalone: mają w obrazku Noc te same barwy co w dzień.
"""
import re
from rysuj import *
ZIEMIA = rampa("fff6d8 ffecc0 fcdba2 eabf86 c69676 926a66")  # jasny, ciepły piasek plaży
atlas("C11AMixOcean", "MieszankaAtlasOcean", ZIEMIA[2])

PIANA = rampa("ffffff f6feff e2f8fc b8e4f0 88c0dc 648cba")
FALA1 = rampa("d0fcfa 94f2f2 50dce8 2cbcda 2292be 225e94")
FALA2 = rampa("8cecf4 52d2e8 28b0da 1f8ec4 1d6aa4 20487e")
FALA3 = rampa("5cc4e4 3a9cd2 2478bc 1e5ca0 1d4484 1e2f68")
LAGUNA = rampa("dcfdff aef4fc 74e2f6 48c6ec 30a0d6 2670aa")
RAFA = rampa("ecdcff d6c0fc bc9ef2 9c7eda 765fb4 50428a")
RAFA2 = rampa("c0a8f4 a186e2 8369cc 6852ae 4f3e8e 382c6c")
SKALA = rampa("9496c0 7274a4 575886 43426c 322e54 251f42")
KORAL = rampa("ffc0b4 ff948e f96a72 dc4a64 ac345a 74264e")
POMAR2 = rampa("ffcc84 ffa654 fb7c32 dc582a aa3e34 702c3a")
ROZ2 = rampa("ffc0e6 ff94d2 f666ba d2469e 9e3286 682666")
FIOLET2 = rampa("ecb4ff d488fa b65ce8 9042c8 6a2e9e 482074")
GRANAT2 = rampa("7c9cec 4e74d0 3054ac 26428e 1f306e 1a2254")
DREWNO2 = rampa("d29662 b2764a 925a3a 724432 52302c 382228")  # ciemne: słupy, wrak
DESKI = rampa("ffe09c f6c070 de9e50 ba7a3e 8e5838 603c34")  # złote: ramy, płot
PALMA = rampa("b4f464 84de4a 50c23e 369e3e 267642 1c5246")
PALMA2 = rampa("dafa7c b2ee5e 84d64a 5cb446 3e8e46 2a6846")
skory([("piana", PIANA, "p", 1, 0), ("fala1", FALA1, "q", 2, 0), ("fala2", FALA2, "q", 2, 0), ("fala3", FALA3, "q", 2, 0),
       ("biel", BIEL, "p", 1, 0), ("czerw", CZERW, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0), ("granat", GRANAT2, "p", 2, 0), ("krem", rampa("fffaec fff0d6 fbe0be e6bf9c c0927e 8c6468"), "p", 2, 0),
       ("drewno", DREWNO2, "d", 2, 0), ("deski", DESKI, "d", 2, 0), ("rafa", RAFA, "l", 2, 0), ("rafa2", RAFA2, "l", 2, 0), ("skala", SKALA, "k", 2, 0),
       ("koral", KORAL, "p", 2, 0), ("koral_j", KORAL, "p", 1, 0), ("pomar", POMAR2, "p", 2, 0), ("pomar_j", POMAR2, "p", 1, 0), ("roz", ROZ2, "p", 2, 0), ("roz_j", ROZ2, "p", 1, 0), ("fiolet", FIOLET2, "p", 2, 0), ("fiolet_j", FIOLET2, "p", 1, 0),
       ("palma", PALMA, "l", 2, 0), ("palma2", PALMA2, "l", 2, 0),
       ("dal", rampa("d8f6fa b4e8f4 8ed4ea 72b8da 5a96c0 48729e"), "q", 2, 0)])  # dalekie fale: blade
wierzchy()
boisko(rampa("b8fcf6 8cf4ec 66e6e0 4ccccc 369eae 2a708c"), rampa("90eeea 6ae0dc 4cd0d0 3ab4bc 2c8ca0 266480"), rampa("fffaf0 fff0dc f8dfc2 e2bc9c b8907e 866668"),
       "faa048 fff6e8 6e6a90 fad48e 8cc4ec ce9464".split(), "ff7a4a ffc440 3a66d0 fffaf4 f0589a".split())

# ---------------------------------------------------------------- ziemia: piasek i woda laguny
def fale_piasku(z):  # dwa krótkie grzbiety od wody
    a = trawnik(ZIEMIA, z, 0)
    j, c = mie(ZIEMIA[1], ZIEMIA[2], .7), mie(ZIEMIA[3], ZIEMIA[2], .45)
    for x0, y0, d in ((2, 4, 9), (8, 11, 7)):
        for i in range(d):
            y = y0 + (1 if 2 < i < d - 3 else 0)
            pt(a, x0 + i, y, j); pt(a, x0 + i, y + 1, c)
    return a
def muszelki(z):  # muszelka i dwa kamyki
    a = trawnik(ZIEMIA, z, 1)
    for x, y, w, k in ((3, 3, 3, KORAL), (11, 9, 2, RAFA), (5, 12, 2, BIEL)):
        pr(a, x, y, x + w - 1, y, k[0]); pr(a, x, y + 1, x + w - 1, y + 1, k[2]); pt(a, x + w, y + 1, ZIEMIA[3])
    return a
def woda(r, z, ile):  # spokojna woda: kafle 4 × 2 piksele o pół tonu, tu i tam jasna kreska
    a, R = pusty(k=r[2]), los(z)
    J, C = mie(r[1], r[2], .45), mie(r[3], r[2], .30)
    for j in range(8):
        for i in range(4):
            q = R.random()
            x, y = i * 4 + (2 if j % 2 else 0), j * 2
            if q < .26: [pt(a, x + e, y + f, J) for e in range(4) for f in range(2)]
            elif q > .76: [pt(a, x + e, y + f, C) for e in range(4) for f in range(2)]
    for _ in range(ile):
        x, y, d = R.randrange(N), R.randrange(N), R.choice((2, 3, 4))
        for e in range(d): pt(a, x + e, y, mie(r[0], r[1], .7))
    return a
moj("piasek1", trawnik(ZIEMIA, 3), "pole", 2); moj("piasek2", fale_piasku(5), "pole", 2); moj("piasek3", muszelki(7), "pole", 2)
moj("woda1", woda(FALA1, 21, 3), "pole", 2); moj("woda2", woda(FALA1, 27, 2), "pole", 2); moj("plytko", woda(LAGUNA, 31, 2), "pole", 2)
a = trawnik(PIANA, 9, 0)  # piana na brzegu: biel z dziurkami wody
for x, y, w in ((3, 4, 3), (11, 9, 2), (6, 13, 2)): pr(a, x, y, x + w - 1, y + 1, LAGUNA[1])
moj("brzeg", a, "pole", 2)

# ---------------------------------------------------------------- wycinanki
kl = {"n": GRANAT2[3], "g": GRANAT2[2], "z": ZLOTO[2], "y": ZLOTO[3], "w": BIEL[0], "k": KREM[1], "c": KREM[3]}
PROP = [  # proporzec z kotwicą, 15 × 24
    "zzzzzzzzzzzzzzy", "zgggggggggggggy", "zggggggwggggggy", "zgggggwnwgggggy", "zgggggwnwgggggy", "zggggggwggggggy", "zggggwwwwwggggy", "zggggcckccggggy", "zggggggwggggggy", "zggggggwggggggy",
    "zgwggggwggggwgy", "zwwwgggwgggwwwy", "zgwggggwggggwny", "zgwwgggwgggwwny", "zggwwggwggwwnny", "zgggwwwwwwwnnny", "zggggwwwwwnnnny", "zggggggwnnnnnny", "zzgggggnnnnnnyy", ".zzgggnnnnnnyy.",
    "..zzggnnnnnyy..", "...zzgnnnnyy...", "....zzgnnyy....", ".....zzzyy....."]
rysunek("proporzec", PROP, kl)
KOTW = [  # kotwica do postawienia na piasku, 19 × 22
    ".......aaaaa.......", "......aabbbcc......", "......ab...bc......", "......ab...bc......", "......aabbbcc......", ".......abbbc.......", "...aaaaabbbcaaaa...", "...abbbbbbbbbbbc...", "...acccabbbccccc...", ".......abbbc.......",
    ".......abbbc.......", ".......abbbc.......", "..a....abbbc....a..", ".aba...abbbc...abc.", "aabbb..abbbc..abbcc", "aabbbc.abbbc.abbbcc", "..abb..abbbc..bbc..", "..abbb.abbbc.bbbc..", "...abbbbbbbbbbbc...", "....abbbbbbbbcc....", "......abbbbcc......", "........bbc........"]
rysunek("kotwica", KOTW, {"a": SKALA[0], "b": SKALA[2], "c": SKALA[4]})

def muszla():  # wachlarz z żebrami, 32 × 28: brzeg schodkami co 2 piksele, żebra zbiegają się w zamku na dole
    W, H, r = 32, 28, KREM
    a = pusty(W, H)
    M = rampa("fffdf4 fff2dc fce2c4 eabfa2 c89484 8c6468")
    for j in range(H // 2):
        for i in range(W // 2):
            x, y = 2 * i + 1 - W / 2, H - 5 - (2 * j + 1)  # od zamka w górę
            if y < 0:
                if abs(x) < (6 if y > -3 else 4): pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, M[2] if y > -3 else M[3])
                continue
            kat, d = math.atan2(x, y + 1.5), math.hypot(x, y + 1.5)
            if abs(kat) > 1.18: continue
            q = (kat / 2.36 + .5) * 7  # siedem żeber
            f = q - math.floor(q)
            R = 22.5 + 1.8 * math.sin(f * math.pi) - 3.6 * abs(kat) ** 2 * .5
            if d > R: continue
            pr(a, 2 * i, 2 * j, 2 * i + 1, 2 * j + 1, M[1])
    m = a[:, :, 3] > 0
    for y in range(H):
        for x in range(W):
            if not m[y, x] or y > H - 7: continue
            X, Y = x + .5 - W / 2, H - 5 - (y + .5)
            q = (math.atan2(X, Y + 1.5) / 2.36 + .5) * 7
            f = q - math.floor(q)
            d = math.hypot(X, Y + 1.5)
            t = 3 if f < .16 or f > .90 else 0 if f < .5 else 1
            if d < 9 and t < 3: t += 1
            pt(a, x, y, M[t], False)
    for y in range(H):
        for x in range(W):
            if m[y, x] and (y == H - 1 or not m[y + 1, x] or x == W - 1 or not m[y, x + 1]): pt(a, x, y, M[3], False)
            elif m[y, x] and (y == 0 or not m[y - 1, x]): pt(a, x, y, M[0], False)
    zapisz("muszla", a, "wycinanka")
muszla()
kg = lambda r: {"a": r[0], "b": r[1], "c": r[2], "d": r[3]}
GWIAZDA = ["......ab......", "......bb......", ".....abbc.....", ".....abbc.....", "aabbbbabbbbbcc", ".abbabbbabbbc.", "..abbbabbbbc..", "...abbbbabc...", "...abbabbbc...", "..aabbbbbbcc..", "..abbbccabbc..", ".aabcc..cabcc.", ".abc......bcc."]
rysunek("gwiazda1", GWIAZDA, kg(POMAR2)); rysunek("gwiazda2", GWIAZDA, kg(CZERW))
rysunek("kepa1", ["...a.......a....", "...a...a...ab...", "a..ab..a..ab..a.", "ab..b..ab.ab.ab.", ".b..bb.ab.b..b..", ".bc.bb.bb.bc.bc.", ".cc.bc.bc.cc.cc.", "..cc.cc.cccd.cd.", "..cd.cdcd.cdcd.."], {"a": PALMA2[0], "b": PALMA2[2], "c": PALMA[2], "d": PALMA[4]})

def zagiel():  # podarty żagiel z kocim piratem, 36 × 30; dół w strzępach
    W, H = 36, 30
    r = rampa("fffaea fdeed0 f0d6b0 d6b292 a88478 766064")
    a = pusty(W, H)
    strzepy = [28, 28, 30, 30, 26, 26, 24, 24, 27, 27, 30, 30, 29, 29, 25, 25, 21, 21, 24, 24, 28, 28, 30, 30, 27, 27, 22, 22, 18, 18, 21, 21, 25, 25, 23, 23]
    for x in range(W):
        for y in range(strzepy[x]):
            pt(a, x, y, r[3] if x % 12 == 11 else r[0] if y == 0 or x % 12 == 0 else r[2] if y % 10 == 9 else r[1], False)
        pt(a, x, strzepy[x] - 1, r[3], False)
    k = GRANAT2[4]
    G = ["kk........kk", "kkk......kkk", "kkkkkkkkkkkk", "kkkkkkkkkkkk", "kk..kkkooooo", "kk..kkkooooo", "kkkkkkkkoook", "kkkkkppkkkkk", ".kkkkkkkkkk.", "..kkkkkkkk.."]
    for y, w in enumerate(G):
        for x, c in enumerate(w):
            if c != ".": pr(a, 7 + x * 3 // 2, 4 + y * 3 // 2, 7 + (x + 1) * 3 // 2 - 1, 4 + (y + 1) * 3 // 2 - 1, {"k": k, "o": CZERW[3], "p": KORAL[1]}[c])
    zapisz("zagiel", a, "wycinanka")
zagiel()

# szyba lampy: cztery pola w granatowej ramie; nocą zostaje zapalona
a = pusty(16, 14, ZLOTO[1])
for y in range(14):
    for x in range(16):
        if x in (0, 1, 14, 15) or y in (0, 1, 12, 13) or x in (7, 8): pt(a, x, y, GRANAT2[3] if x < 15 and y < 13 else GRANAT2[4])
        elif y in (2, 3): pt(a, x, y, ZLOTO[0])
        elif y > 9: pt(a, x, y, ZLOTO[2])
for x in (3, 10): pr(a, x, 3, x, 6, h("fffce0")); pr(a, x + 1, 3, x + 1, 4, h("fffce0"))
moj("szyba", a)
def okno(n, w, hh, rama, zar):  # okno z krzyżem; zar: rampa szyb
    a = pusty(w, hh, rama[2])
    for x in range(w): pt(a, x, 0, rama[0]); pt(a, x, hh - 1, rama[4])
    for y in range(hh): pt(a, 0, y, rama[1]); pt(a, w - 1, y, rama[3])
    for y in range(2, hh - 2):
        for x in range(2, w - 2):
            if abs(x - (w - 1) / 2) > .6 and abs(y - (hh - 1) / 2) > .6: pt(a, x, y, zar[1 if y < hh / 2 else 2])
    moj(n, a)
okno("okno", 10, 12, DESKI, ZLOTO)
okno("okno_l", 8, 10, SKALA, [FALA3[2], FALA3[3], FALA3[4]])
a = pusty(12, 18, DREWNO2[2])  # drzwi latarni
for y in range(18):
    for x in range(12):
        t = 1 if x == 0 or y == 0 else 4 if x == 11 or y == 17 else 3 if x % 4 == 3 else 2
        pt(a, x, y, DREWNO2[t])
pr(a, 1, 4, 10, 4, SKALA[3]); pr(a, 1, 13, 10, 13, SKALA[3]); pr(a, 8, 8, 9, 9, ZLOTO[1])
moj("drzwi", a)
a = pusty(18, 4)  # lina: skręcone sploty
for y in range(4):
    for x in range(18):
        q = (x + y) % 6
        pt(a, x, y, KREM[4] if q == 5 else KREM[3] if q == 4 or y == 3 else KREM[0] if q in (0, 1) and y < 2 else KREM[1])
moj("lina", a)
zloz()
nastroje()

LAMPY = ("szyba", "okno")
spis = open(CEL["lua"], encoding="utf-8").read()
dzien, noc = (np.array(Image.open(CEL["png"][:-4] + n + ".png").convert("RGB")) for n in ("", "Noc"))
for n in LAMPY:
    x, y, w, hh = map(int, re.search(r"\t%s = \{ (\d+), (\d+), (\d+), (\d+)" % n, spis).groups())
    noc[(y - 1) * S:(y + hh + 1) * S, (x - 1) * S:(x + w + 1) * S] = dzien[(y - 1) * S:(y + hh + 1) * S, (x - 1) * S:(x + w + 1) * S]
Image.fromarray(noc).save(CEL["png"][:-4] + "Noc.png", optimize=True)
print("nocą zapalone:", ", ".join(LAMPY))
