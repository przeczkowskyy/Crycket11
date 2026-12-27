#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas DRAGON SHRINE (pas 11, koniec świata): czerwona laka, dachówki z morskiej ceramiki, złoto, jadeitowe łuski smoka, liliowa skała z mchem, kwitnące wiśnie i lampiony.

python -B narzedzia/mix/smocza.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixSmocza.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasSmocza.luau
Rządzi czerwień, jadeit i złoto. Róż jest tylko w kwiatach i na niebie, żeby kraina nie była drugim CANDY STADIUM.
"""
from rysuj import *
CZERWIEN = rampa("ff9a72 ee5a44 d03436 a4243a 761a36 4a122e")
BORDO = rampa("c4464a a02c3c 7c2036 5c1830 40122a 280c20")
ZLOTY = rampa("fff6b0 ffe06a ffc648 e09a32 a86832 70462a")
STARE = rampa("f2c25e d89a40 b4742e 8a5230 623a30 40262a")  # złoto w cieniu
DACH = rampa("8ed8ca 4eaca4 2f8086 23626e 1b4859 143044")
KAMIENL = rampa("eae4f4 cec6e2 b0a8ca 8e84b0 6c6292 4e4676")  # liliowy bruk i trybuny
SKALY = rampa("e0d6e2 c0b4c8 9e92b0 7e7296 5e5478 40385c")
POSAG = rampa("fffaf4 f2e6e0 e0d0cc bca8ae 928092 6a5c74")
MECH = rampa("dcec70 b2d450 86b842 60963f 467642 305844")
GASZCZ = rampa("86cc6c 5cac58 3e8c4c 2e6e48 225440 193a38")
KWIAT = rampa("ffe4ee ffc0d6 ff9cc0 ea78aa c45892 903e76")
KWIATJ = rampa("fffafa ffeaf0 ffd4e2 f8b2cc e08eb6 b06696")
KORA = rampa("a07260 7c5048 5c3a3c 44282e 301c26 201220")
LUSKA = rampa("ccffe0 8af4be 44d89a 22ae7c 1a7e68 155854")
BRZUCH = rampa("fffcd4 fcf0ac f4d878 d8ae54 aa8048 785a3a")
GRZEB = rampa("f8ff9c dcf460 b4dc44 86b83c 5e8e3c 40683a")
LAMPION = rampa("ffb468 ff7442 f24630 cc2c34 9c1e34 66142e")
ZAR = rampa("fffcd6 fff098 ffd654 ffac3a ea7e30 b4502e")
WODA = rampa("f0feff c0f2ff 8cdefc 60c2f2 429cdc 3278bc")
CIEMNY = rampa("7a6272 5a4456 40303e 2e2230 201824 140e18")
DAL = rampa("c6dcb4 a2c4a0 86ac98 6c9090 567482 445c70")  # dalekie wzgórza w porannej mgle
DALS = rampa("dcc6d0 c4acc2 ab94b4 8e7aa0 72628a 584c70")
atlas("C11AMixSmocza", "MieszankaAtlasSmocza", SKALY[2])

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh); moj("s_%s_%d%s" % (n, wn, q), a)
def laka(r, t=2):  # lakierowana belka: jasny pas u góry, ciemny dół, bez kropek
    def f(a, w, hh):
        pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 2] if hh > 3 else r[t + 1])
        if hh > 3: pr(a, 0, 1, w - 1, 1, mie(r[t - 1], r[t], .5)); pr(a, 0, 6, w - 1, 7, mie(r[t + 1], r[t], .55)); pr(a, 2, 2, 4, 2, r[t - 2])
        pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
    return f
def zlote(r, t=2):
    def f(a, w, hh):
        pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
        if hh < 4: pr(a, 2, 1, 4, 1, r[t - 2]); return
        pr(a, 1, 1, w - 2, 2, r[t - 1]); pr(a, 1, 6, w - 2, 7, mie(r[t + 1], r[t], .55)); pr(a, 2, 1, 5, 1, r[t - 2])
    return f
def dachowki(r, t=2):  # rzędy dachówek: co 4 piksele wypukły grzbiet, na dole zaokrąglony jasny brzeg
    def f(a, w, hh):
        for x in range(w):
            q = x % 4
            pr(a, x, 0, x, hh - 1, r[t - 1] if q == 1 else r[t] if q in (0, 2) else r[t + 2])
            if hh > 3:
                pt(a, x, 4, r[t + 2] if q != 1 else r[t + 1]); pt(a, x, 5, r[t - 1] if q != 3 else r[t + 2]); pt(a, x, 8, r[t + 2])
            elif q != 3: pt(a, x, 0, mie(r[t - 1], r[t - 2], .5) if q == 1 else r[t - 1]); pt(a, x, 2, r[t + 1])
    return f
def luski(r, t=2):  # łuski w półkola szerokie na 2 study, rzędy mijają się o pół łuski
    W8 = ("baaaabbd", "bbbbbbbd", "cbbbbbcd", "ddcccddb")
    def f(a, w, hh):
        kl = {"a": mie(r[t - 1], r[t], .75), "b": r[t], "c": mie(r[t + 1], r[t], .55), "d": r[t + 1]}
        for y in range(hh):
            for x in range(w): pt(a, x, y, kl[W8[y % 4][(x + 4 * (y // 4 % 2)) % 8]])
    return f
def ciosany(r, t=2):  # gładki kamień posągów: jasny brzeg, spokojne pole, cień tylko przy dole
    def f(a, w, hh):
        pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
        if hh > 3: pr(a, 1, hh - 2, w - 2, hh - 2, mie(r[t + 1], r[t], .4)); pr(a, 2, 2, 3, 2, r[max(0, t - 2)])
    return f
def brzuch(r, t=2):  # płytki na brzuchu smoka: poprzeczne pasy
    def f(a, w, hh):
        for x in range(w): pr(a, x, 0, x, hh - 1, (r[t - 1], r[t - 1], r[t], r[t + 1])[x % 4])
    return f
def kwiecie(r, t=2):  # korona wiśni: kwadratowe pęczki 4 × 4 w kilku tonach
    T = (0, -1, 1, 0, 0, -1, 0, 1, -1, 0, 0, 1, 0, -1, 0, 0, 1)
    def f(a, w, hh):
        for y in range(hh):
            for x in range(w):
                k = r[t + T[(x // 4 * 5 + y // 4 * 3 + w) % 17]]
                if x % 4 == 0 or y % 4 == 0: k = mie(BIEL[0], k, .35)
                if x % 4 == 3 or y % 4 == 3: k = mie(r[t + 2], k, .30)
                pt(a, x, y, k)
    return f
def woda(a, w, hh):  # pionowe strugi w trzech tonach
    for x in range(w): pr(a, x, 0, x, hh - 1, WODA[(1, 2, 2, 0, 1, 3, 2, 3)[x % 8]])
    for x in range(0, w, 8):
        if hh > 3: pr(a, x + 2, 1, x + 2, 4, WODA[0]); pr(a, x + 6, 4, x + 6, 7, WODA[1])
def lampion(a, w, hh):  # bok lampionu: żar w środku, żebra co 4 piksele
    for x in range(w):
        d = abs((x + .5) / w - .5) * 2
        for y in range(hh):
            q = d + .35 * abs((y + .5) / hh - .5) * 2
            pt(a, x, y, ZAR[1] if q < .34 else ZAR[2] if q < .56 else ZAR[3] if q < .74 else LAMPION[1] if q < .95 else LAMPION[2])
        if hh > 3 and x % 4 == 3:
            for y in range(hh): pt(a, x, y, mie(LAMPION[3], tuple(int(v) for v in a[y, x, :3]), .35))
    if hh > 3: pr(a, 0, 4, w - 1, 4, LAMPION[2]); pr(a, 0, 0, w - 1, 0, LAMPION[1]); pr(a, 0, hh - 1, w - 1, hh - 1, LAMPION[3])
wlasna("czerw", CZERWIEN, 2, 0, laka(CZERWIEN)); wlasna("bordo", BORDO, 2, 0, laka(BORDO))
wlasna("zloto", ZLOTY, 2, 0, zlote(ZLOTY)); wlasna("stare", STARE, 2, 0, zlote(STARE)); wlasna("dach", DACH, 2, 0, dachowki(DACH))
wlasna("luska", LUSKA, 2, 0, luski(LUSKA)); wlasna("luska2", LUSKA, 3, 0, luski(LUSKA, 3)); wlasna("brzuch", BRZUCH, 2, 0, brzuch(BRZUCH))
wlasna("posag", POSAG, 1, 0, ciosany(POSAG, 1)); wlasna("posag2", POSAG, 2, 0, ciosany(POSAG, 2))
wlasna("kwiat", KWIAT, 2, 0, kwiecie(KWIAT)); wlasna("kwiatj", KWIATJ, 2, 0, kwiecie(KWIATJ)); wlasna("woda", WODA, 2, 0, woda); wlasna("lampion", LAMPION, 2, 0, lampion)
skory([("biel", BIEL, "p", 1, 0), ("kamien", KAMIENL, "k", 2, 0), ("kamien2", KAMIENL, "k", 3, 0), ("skala", SKALY, "k", 2, 0), ("skala2", SKALY, "k", 3, 0), 
       ("mech", MECH, "l", 2, 0), ("gaszcz", GASZCZ, "l", 2, 0), ("kora", KORA, "d", 2, 0), ("grzeb", GRZEB, "p", 2, 0), ("zar", ZAR, "p", 1, 0), ("ciemny", CIEMNY, "p", 2, 0),
       ("dal", DAL, "l", 2, 0), ("dals", DALS, "k", 2, 0)])
wierzchy()
boisko(rampa("d2f09a bae478 a2d45e 82b852 629a4a 467c42"), rampa("b6e272 9ed05a 88c04e 6ca646 508a42 386e3c"), rampa("fff8e4 f8e8ca e6cca6 c6a684 9c8068 74605a"),
       "fff6ec 4a4260 ffc04c ff9a5c e8dcf0 c87850".split(), "e23c3c 26a06c ffc63c fffaf4 2f8086".split())

# ziemia: liliowy bruk, mech i kałuże; na obu bywają płatki
PLYTA = rampa("dcd4ec c6bcdc b0a6cc 9288b4 74699a 584e7e")
def platek(a, x, y, duzy=False):  # opadły płatek: 3 × 2 piksele albo kwiatek z pięciu
    if duzy:
        for dy, w in enumerate((".a.", "aba", ".c.")):
            for dx, c in enumerate(w):
                if c != ".": pt(a, x + dx, y + dy, {"a": KWIATJ[2], "b": ZLOTY[1], "c": KWIAT[2]}[c])
    else: pt(a, x, y, KWIATJ[2]); pt(a, x + 1, y, KWIATJ[2]); pt(a, x + 1, y + 1, KWIAT[2])
def bruk(z, platki=()):  # płyty 4 × 2 study w cegiełkę
    a, R = pusty(k=PLYTA[2]), los(z)
    for y in range(N):
        for x in range(N):
            q = (x + 8 * (y // 8)) % 16
            if q == 15 or y % 8 == 7: pt(a, x, y, mie(PLYTA[3], PLYTA[2], .85))
            elif q == 0 or y % 8 == 0: pt(a, x, y, mie(PLYTA[1], PLYTA[2], .7))
    for i in range(2):
        x, y = R.randrange(2, 9) + 1, 2 + 8 * i
        for dx, dy in ((0, 0), (1, 0), (2, 1)): pt(a, x + dx, y + dy, mie(PLYTA[3], PLYTA[2], .35))
    for q in platki: platek(a, *q)
    return a
moj("bruk1", bruk(3), "pole", 2); moj("bruk2", bruk(8, ((4, 3, True), (11, 11))), "pole", 2)
DARN = rampa("c2dc66 a2c854 84b04a 66943f 4c763e 36583c")
moj("darn1", trawnik(DARN, 21), "pole", 2)
a = trawnik(DARN, 34); platek(a, 3, 4, True); platek(a, 11, 2); platek(a, 9, 11); moj("darn2", a, "pole", 2)
a = pusty(k=WODA[3])
for x, y, d in ((1, 2, 6), (9, 6, 5), (3, 11, 7), (12, 14, 3)): pr(a, x, y, min(N - 1, x + d), y, WODA[2]); pt(a, x + 1, y, WODA[1])
moj("staw", a, "pole", 2)
for n, k in (("obl1", "fff0d2"), ("obl2", "ffd6c4"), ("obl3", "f4acbe"), ("slon1", "fff8c4"), ("slon2", "ffe894"), ("gora1", "e6aab4"), ("gora2", "c48eb0"), ("platek1", "ffd0e4"), ("platek2", "ff9cc4")): moj(n, pusty(4, 4, h(k)), "pole", 2)  # malowany horyzont

def rys(n, wiersze, kl, rodzaj="obraz", odb=False):
    a = pusty(len(wiersze[0]) * (2 if odb else 1), len(wiersze))
    for y, w in enumerate(wiersze):
        assert len(w) == len(wiersze[0]), (n, y, len(w))
        for x, c in enumerate(w + w[::-1] if odb else w):
            if c != " ": pt(a, x, y, kl[c], False)
    moj(n, a) if rodzaj == "obraz" else zapisz(n, a, rodzaj)
K_ = {"R": CZERWIEN[2], "r": CZERWIEN[1], "D": CZERWIEN[3], "d": BORDO[3], "G": ZLOTY[1], "g": ZLOTY[2], "h": ZLOTY[3], "y": ZAR[1], "Y": ZAR[2], "o": ZAR[3], "w": ZAR[0], "b": KORA[1], "B": KORA[2], "k": KORA[4], "s": KAMIENL[2], "S": KAMIENL[3]}
rys("okno", [  # przęsło pagody 4 × 3.75 studa: słupy, świecące okno, poręcz
    "ddddddddddddddd" "d", "GGGGGGGGGGGGGGGh", "rRDddddddddddrRD", "rRDoooooooooorRD", "rRDoYYdYYdYYorRD", "rRDYyydyydyyYrRD", "rRDYywdwwdwyYrRD", "rRDddddddddddrRD", "rRDYywdwwdwyYrRD", "rRDYyydyydyyYrRD", "rRDoYYdYYdYYorRD",
    "GGGGGGGGGGGGGGGh", "rRDRDDRDDRDDRrRD", "rRDRddRddRddRrRD", "DDDDDDDDDDDDDDDd"], K_)
rys("drzwi", [  # wrota świątyni, 8 × 3.75
    "dddddddddddddddd", "GGGGGGGGGGGGGGGG", "rRDddddddddddddd", "rRDoooodhhhhhhhh", "rRDYYYYdhGGGGGGG", "rRDYyyYdhGbbbbbb", "rRDYywYdhGbbbbbb", "rRDddddhGGbBBbbk", "rRDYywYdhGbBBbbk", "rRDYyyYdhGbbbbGk", "rRDYYYYdhGbbbbGk", "rRDooooDhGbbbbbk", "rRDDDDDDhGbBBBbk", "rRDRRRRDhGbbbbbk", "DDDDDDDsssssssss"], K_, odb=True)
rys("krata", [  # okno z popękanego lodu w złotej ramie: nogi bramy i mur, 3.5 × 6
    "GGGGGGGGGGGGGh", "GggggggggggggH", "GgdddddddddDgH", "GgdeeReeeeRdgH", "GgdeeeRReeRdgH", "GgdeeeeeRRRdgH", "GgdRReeeReedgH", "GgdeeRRReeedgH", "GgdeeeeRReedgH", "GgdeeeReeRRdgH", "GgdReReeeeedgH", "GgdeRReeeeedgH", "GgdeeRReeeRdgH", "GgdeeeeRRRedgH",
    "GgdeeeeReeedgH", "GgdRReeReeedgH", "GgdeeRRReeedgH", "GgdeeeeRRRRdgH", "GgdeeeReeeedgH", "GgdRRReeeeedgH", "GgdeeeRReeedgH", "GgdddddddddDgH", "GggggggggggggH", "hHHHHHHHHHHHHH"], dict(K_, e=ZAR[0], H=ZLOTY[3], h=ZLOTY[2]))
P_ = {"a": POSAG[1], "b": POSAG[2], "c": POSAG[3], "d": POSAG[4]}
rys("klucz", ["aaaaaaaaaaaaaaaa", "abbbbbbbbbbbbbbc", "abcccccccccccbbc", "abcbbbbbbbbbcabc", "abcabcccccbbcabc", "abcabcaaacbbcabc", "abcabcabcabbcabc", "abcabcabcccccabc", "abcabcaaaaaaaabc", "abcabbbbbbbbbbbc", "abcccccccccccccc", "cccccccccccccccc"], P_, odb=True)  # kamienny zwój na cokole lwa
rys("medal", ["GGGGGGGg", "GggggggH", "GgHHHHgH", "GgHddGgH", "GgHddGgH", "GgHGGGgH", "GggggggH", "gHHHHHHH"], dict(K_, H=ZLOTY[3]))
a = pusty(22, 18, BORDO[2])  # złota łapka z klocków 2 × 2 na bordowej desce
for y, w in enumerate(["...........", "...ZZ.ZZ...", "...ZZ.ZZ...", ".ZZ.....ZZ.", ".ZZ.ZZZ.ZZ.", "...ZZZZZ...", "..ZZZZZZZ..", "..ZZZ.ZZZ..", "..........."]):
    for x, c in enumerate(w):
        if c == "Z": pr(a, 2 * x, 2 * y, 2 * x + 1, 2 * y + 1, ZLOTY[1]); pt(a, 2 * x, 2 * y, ZLOTY[0]); pt(a, 2 * x + 1, 2 * y + 1, ZLOTY[3])
moj("lapa", a)
T_ = {"k": CIEMNY[2], "n": CIEMNY[1], "p": rampa("f4b4b4")[0]}
rys("twarz", ["  kkkk    ", " kkkkkk   ", "kk    kk  ", "kk    kk  ", "        nn", "pp       n", "pp    k  k", "       kk "], T_, "wycinanka", True)  # uśmiechnięty lew-kot
rys("oko", ["JKKKKKKKKJ", "KZZKKKKZZK", "KZKKKKKKZK", "KZKWWKKKZK", "KZKWWKKKZK", "KZKKKKKKZK", "KZZKKKKZZK", "KKZZZZZZKK", "JJKKKKKKJJ"], {"J": LUSKA[2], "K": CIEMNY[3], "Z": ZAR[1], "W": BIEL[0]})  # oko smoka, duże i przyjazne

zloz({"4p": "posag2 luska luska2 grzeb brzuch kwiat kwiatj lampion", "2p": "luska luska2 kwiat kwiatj", "4b": "lampion grzeb"})
nastroje()
