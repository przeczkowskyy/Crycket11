#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas SKY OLYMPUS (pas 9): marmur z żyłkami, żłobione kolumny, złoto z meandrem, chmury z klocków, cyprysy, latające wyspy z wodospadem oraz buzia złotego kota.

python -B narzedzia/mix/olimp.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixOlimp.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasOlimp.luau
Marmur nie jest biały: środkowy ton to ciepły, jasny szary, a cień idzie w lawendę. Czysta biel zostaje dla linii boiska i brzegów klocków.
"""
from rysuj import *
CHMURA = rampa("ffffff f3f5ff dce3ff c1c7fb 9ea5e8 7b82cc")  # chłodniejsza i ciemniejsza od marmuru, żeby budowle się od niej odcinały
atlas("C11AMixOlimp", "MieszankaAtlasOlimp", CHMURA[2])

MARMUR = rampa("fff8f0 f3e8e2 e2d5d4 c2b1c0 9a8aaa 73678f")
CIEN = rampa("d6cce6 c2b6da aa9dca 8a7db0 6c6096 504678")  # marmur w cieniu: cokoły, trybuny, spody
WNETRZE = rampa("9a8ed0 8074ba 675ca2 504688 3c346c 2a2450")  # ściana za kolumnami
ZLOTY = rampa("fff0a4 ffd866 f6b83c d88e2a a8662c 744430")
BRAZ = rampa("f0be62 d89a42 b87830 925830 6c3e34 4a2a34")  # stare złoto: płot, cokoły bramy
GRANAT = rampa("6c7cd8 4a5cbc 34449c 28347e 1e2660 161a46")
SZAFIR = rampa("9cc0ff 6c9cf8 4678e4 345cc0 2a4696 20326c")
SIEDZ = rampa("b8c0f4 98a2e4 7a84d0 6068b0 4a4e90 383a70")
CYPRYS = rampa("7ccc84 56ac6e 3c8c5e 2c6e50 205444 183e3a")
LAUR = rampa("d0e08a a8c466 84a452 648444 4a663e 344c38")  # oliwki, krzewy, wieniec na głowie kota
TRAWKA = rampa("b4e492 90d07c 70b86c 549a5e 407c54 306048")
SKALA = rampa("dccad2 c4b0be a894ae 86749c 665882 4a4068")
WODA = rampa("ecfdff bcf2ff 86e0fc 58c2f2 3e9cdc 3078bc")
CIEMNY = rampa("8a6a68 6a4c54 4c3444 382636 281a2a 1a1020")

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys, los): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh, los(len(n) * 31 + w + hh)); moj("s_%s_%d%s" % (n, wn, q), a)
def spoina(a, w, hh, r, t):
    pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
def marmur(r, t=2):  # gładki blok, przez długi idzie cienka żyłka
    def f(a, w, hh, R):
        spoina(a, w, hh, r, t)
        if hh < 4: return
        zyla, jas = mie(r[t + 1], r[t], .55), mie(r[t - 1], r[t], .6)
        for x0 in ((6, 21) if w > 16 else (8,)):
            for i, (dx, dy) in enumerate(((0, 1), (0, 2), (1, 3), (2, 3), (3, 4), (3, 5), (4, 6), (5, 7)) if x0 != 21 else ((3, 1), (2, 2), (1, 2), (1, 3), (0, 4))):
                pt(a, x0 + dx, dy, zyla)
        pr(a, 2, 2, 4, 2, r[t - 2]); pr(a, w - 6, 6, w - 4, 6, jas)
    return f
def kolumna(r, t=2):  # żłobki: pionowe pasy co 4 piksele, bez spoin poziomych, więc trzon jest jednym kawałkiem
    def f(a, w, hh, R):
        for x in range(w):
            q = x % 4
            pr(a, x, 0, x, hh - 1, r[t - 1] if q == 0 else r[t] if q == 1 else mie(r[t + 1], r[t], .45) if q == 2 else r[t + 1])
        pr(a, w - 2, 0, w - 1, hh - 1, r[t + 1])
    return f
def zlote(r, t=2):  # wypolerowany klocek: jasny pas u góry, cieplejszy dół
    def f(a, w, hh, R):
        spoina(a, w, hh, r, t)
        if hh < 4: pr(a, 2, 1, 4, 1, r[t - 2]); return
        pr(a, 1, 1, w - 2, 2, r[t - 1]); pr(a, 1, 6, w - 2, 7, mie(r[t + 1], r[t], .5)); pr(a, 2, 1, 5, 1, r[t - 2])
        for x in range(8, w, 8): pt(a, x, 4, r[t - 1]); pt(a, x + 1, 5, r[t + 1])
    return f
def puch(r, t):  # chmura: prawie bez spoin, tylko jasny wierzch, miękki cień u dołu i rzadki kłębek
    def f(a, w, hh, R):
        pr(a, 0, 0, w - 1, 0, mie(r[t - 1], r[t], .8)); pr(a, 0, hh - 1, w - 1, hh - 1, mie(r[t + 1], r[t], .55))
        for x in range(0, w, 16):
            if hh > 3: pr(a, x + 3, 3, x + 7, 3, mie(r[t - 1], r[t], .7)); pr(a, x + 2, 4, x + 9, 4, mie(r[t - 1], r[t], .45)); pr(a, x, 0, x, hh - 1, mie(r[t - 1], r[t], .4)); pr(a, x + 15, 1, x + 15, hh - 1, mie(r[t + 1], r[t], .35))
    return f
def woda(a, w, hh, R):  # pionowe strugi w trzech tonach
    for x in range(w):
        k = WODA[(1, 2, 2, 0, 1, 3, 2, 3)[x % 8]]
        pr(a, x, 0, x, hh - 1, k)
    for x in range(0, w, 8):
        if hh > 3: pr(a, x + 2, 1, x + 2, 4, WODA[0]); pr(a, x + 6, 4, x + 6, 7, WODA[1])
wlasna("marmur", MARMUR, 2, 0, marmur(MARMUR)); wlasna("cien", CIEN, 2, 0, marmur(CIEN)); wlasna("kolumna", MARMUR, 2, 1, kolumna(MARMUR))
wlasna("zloto", ZLOTY, 2, 0, zlote(ZLOTY)); wlasna("braz", BRAZ, 2, 0, zlote(BRAZ)); wlasna("woda", WODA, 2, 0, woda)
for n, t in (("chm", 1), ("chm2", 2), ("chm3", 3)): wlasna(n, CHMURA, t, 0, puch(CHMURA, t))
skory([("biel", BIEL, "p", 1, 0), ("wnetrze", WNETRZE, "p", 2, 0), ("granat", GRANAT, "p", 2, 0), ("szafir", SZAFIR, "p", 2, 0), ("siedz", SIEDZ, "p", 2, 0),
       ("kot", rampa("ffe488 ffcc58 f8b03a dc8a30 b06a30 7c4a34"), "p", 2, 0), ("kotj", rampa("fffbe0 fff2bc ffe08c f0bc60 c89050 906448"), "p", 2, 0),
       ("cyprys", CYPRYS, "l", 2, 0), ("laur", LAUR, "l", 2, 0), ("trawka", TRAWKA, "l", 2, 0), ("skala", SKALA, "k", 2, 0), ("skala2", SKALA, "k", 3, 0), ("pien", rampa("caa27c a88060 86604c 66463e 4a3236 34222c"), "d", 2, 0),
       ("czerw", rampa("ffa078 fc7450 f04c34 cc343a 9c2844 6e1c40"), "p", 2, 0), ("pomar", POMAR, "p", 2, 0), ("zolty", rampa("fffbd0 fff09a ffdc5c f8b63c d08a34 9a6034"), "p", 2, 0),
       ("roz", rampa("ffd6d4 ffbcc0 f79aa8 d87892 a85a80 78406a"), "p", 2, 0), ("ciemny", CIEMNY, "p", 2, 0)])
wierzchy()
boisko(rampa("bcecb8 a6deaa 92d09c 76ba8a 589c74 447a5c"), rampa("a4dca6 8ccc98 78bc88 60a67a 4a8a68 386c54"), rampa("fff8ee f2e8e0 e0d4d2 c4b6c0 9c8ea8 746a8c"),
       "ffb04c fff6ec 6c6a98 f6d488 a8b4ec e8946c".split(), "e8484c 4678e4 fffaf4 ffc63c 7c54d4".split())

# ziemia: posadzka z wielkich płyt marmuru (o ton ciemniejsza od budowli) i chmura
PLYTA = rampa("f0e6e6 e0d4d8 cdc0ca b0a2b6 8e80a0 6a6086")
def plyta(z, rozeta=False):  # płyty 4 × 2 study w cegiełkę
    a, R = pusty(k=PLYTA[2]), los(z)
    for y in range(N):
        for x in range(N):
            q = (x + 8 * (y // 8)) % 16
            if q == 15 or y % 8 == 7: pt(a, x, y, mie(PLYTA[3], PLYTA[2], .75))
            elif q == 0 or y % 8 == 0: pt(a, x, y, mie(PLYTA[1], PLYTA[2], .7))
    for i in range(2):
        x, y = R.randrange(2, 9) + 1, 2 + 8 * i
        for dx, dy in ((0, 0), (1, 1), (2, 1), (3, 2)): pt(a, x + dx, y + dy, mie(PLYTA[3], PLYTA[2], .3))
    return a
moj("plyta1", plyta(3), "pole", 2); moj("plyta2", plyta(8), "pole", 2)
def obloczek(z, kleby):  # ziemia z chmur: spokojna plama, na niektórych polach kłębek
    a = pusty(k=CHMURA[2])
    if kleby:
        for y, w in enumerate(["...aaaa....", ".aabbbbaa..", "abbbbbbbbaa", "bbbbbbbbbbb", ".cccccccccc", "...ccccc..."]):
            for x, c in enumerate(w):
                if c != ".": pt(a, x + z, y + z, {"a": mie(CHMURA[0], CHMURA[2], .8), "b": mie(CHMURA[1], CHMURA[2], .75), "c": mie(CHMURA[3], CHMURA[2], .35)}[c])
    return a
moj("puch1", obloczek(0, False), "pole", 2); moj("puch2", obloczek(3, True), "pole", 2)
for i, k in enumerate("ffffff eef4ff d6e4fc bcd2f8".split(), 1): moj("niebo%d" % i, pusty(4, 4, h(k)), "pole", 2)  # malowane chmury na horyzoncie

def lustro(n, wiersze, kl, rodzaj="obraz"):  # rysunek z lewej połowy
    a = pusty(2 * len(wiersze[0]), len(wiersze))
    for y, w in enumerate(wiersze):
        assert len(w) == len(wiersze[0]), (n, y, len(w))
        for x, c in enumerate(w + w[::-1]):
            if c != " ": pt(a, x, y, kl[c], False)
    moj(n, a, rodzaj) if rodzaj == "obraz" else zapisz(n, a, rodzaj)
Z_ = {"m": MARMUR[2], "M": MARMUR[3], ".": GRANAT[3], ",": GRANAT[4], "o": GRANAT[2], "L": ZLOTY[1], "l": ZLOTY[2], "d": ZLOTY[3], "h": ZLOTY[0]}
lustro("wieniec", [  # tarcza z wieńcem na nogach bramy i na sztandarach
    "mmMooooooo", "mMoo......", "Moo...hL..", "oo....Ll..", "o..hL.ld..", "o..LLlLd..", "o..dLldL..", "o.hL.dl...", "o.LLLLd...", "o.dLldl...", "o..ddLL...", "o.hL..lL..", "o.LLLLdl..",
    "o.dLlLLd..", "o..ddllLL.", "o...hLLdlL", "o...dLLLLl", "o....dddLL", "o......dld", "oo........", "Moo.......", "mM,,,,,,,,", "mmM,,,,,,,"], Z_)
a = pusty(32, 8, ZLOTY[1])  # meander: własny prosty wzór, dwa zwoje na 4 study
for x0 in (0, 16):
    for y, w in enumerate(["................", ".############...", ".#..........#...", ".#..#####...#...", ".#..#...#...#...", ".#......#...#...", ".########...####", "................"]):
        for x, c in enumerate(w):
            if c == "#": pt(a, x0 + x, y, BRAZ[3])
pr(a, 0, 0, 31, 0, ZLOTY[0]); pr(a, 0, 7, 31, 7, ZLOTY[3]); moj("meander", a)
a = pusty(22, 18, GRANAT[3])  # złota łapka na granacie, z klocków 2 × 2 piksele
for y, w in enumerate(["...........", "...ZZ.ZZ...", "...ZZ.ZZ...", ".ZZ.....ZZ.", ".ZZ.ZZZ.ZZ.", "...ZZZZZ...", "..ZZZZZZZ..", "..ZZZ.ZZZ..", "..........."]):
    for x, c in enumerate(w):
        if c == "Z": pr(a, 2 * x, 2 * y, 2 * x + 1, 2 * y + 1, ZLOTY[1]); pt(a, 2 * x, 2 * y, ZLOTY[0]); pt(a, 2 * x + 1, 2 * y + 1, ZLOTY[3])
moj("lapa", a)
T_ = {"k": CIEMNY[2], "n": rampa("f07c88")[0], "p": rampa("f7a07c")[0], "w": ZLOTY[0]}
lustro("twarz", [  # uśmiechnięta buzia złotego kota, bez tła
    "                ", "     kkkk       ", "   kkkkkkkk     ", "  kkk    kkk    ", "  kk      kk    ", "                ", "              nn", "               n", " pppp          k", " pppp      kk  k", " pppp       kkk ".ljust(16), "                "], T_, "wycinanka")
a = pusty(14, 14, BIEL[1])  # piłka w łapach kota: rogi w barwie jego futra, więc z kwadratu robi się ośmiokąt
for y, w in enumerate(["....##ww##....", "..w###ww###w..", ".wwwwwwwwwwww.", ".wwwwwwwwwwww.", "#wwww####wwww#", "##ww######ww##", "##ww######ww##", "##ww######ww##", "#wwww####wwww#", "wwwwww##wwwwww", ".vvvvvvvvvvvv.", ".vvvvvvvvvvvv.", "..v###vv###v..", "....##vv##...."]):
    for x, c in enumerate(w):
        if c != "w": pt(a, x, y, {"#": CIEMNY[2], "v": BIEL[2], ".": h("dc8a30")}[c])
moj("pilka", a)
zloz()
nastroje()
