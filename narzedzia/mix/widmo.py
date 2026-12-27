#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas HAUNTED HOLLOW (pas 10): omszały kamień, śliwkowe dachówki, dynie, poskręcana kora, limonkowe okna i latarnie, duszki-kotki, wielki księżyc.
Strasznie-śmiesznie: na nagrobkach i tablicach są tylko łapki i kocie buzie, żadnych liter ani symboli.

python -B narzedzia/mix/widmo.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixWidmo.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasWidmo.luau
Nocą okna, latarnie, księżyc i duszki (pola z listy LAMPY) zostają zapalone: mają w obrazku Noc te same barwy co w dzień.
"""
import re
from rysuj import *
PLYTY = rampa("cac0dc aea4c8 9288b2 746a96 584e78 40385c")  # lila bruk
atlas("C11AMixWidmo", "MieszankaAtlasWidmo", PLYTY[2])

KAM = rampa("c4bcd4 a097b6 7d7498 5f567a 473f62 322b4a")  # kamień bram i kulis
KAM_D = rampa("857ca0 655c82 4c4468 3a3354 2b2542 1e1a30")
NAGR = rampa("f4f0f6 dad2e2 bab0c8 958aa8 71668a 51486a")  # jasny kamień nagrobków
MECH = rampa("eefc8c d0ee54 a8d636 80b030 5c8a34 40663a")
DACH = rampa("b884d0 9058b0 6c3e90 523074 3c245a 2a1a44")
KORA = rampa("b08470 8a5e50 684440 4e3238 3a2630 291b28")
DYNIA = rampa("ffd080 ffaa48 f88426 d86420 aa4626 783240")
LIM = rampa("fdffc8 f0ff80 ccfa38 a0e22c 70b030 4c8038")  # światło w oknach
ZEL = rampa("7c749c 585078 403860 302a4c 231e3a 18152a")
DUCH = rampa("ffffff fcfaff f2eefc d8d0ee b0a4d8 887cb4")
DESKI = rampa("ffc47c e69c50 c67a3c 9e5c34 784432 543030")
SIEDZ = rampa("b8a8dc 9684c0 7866a4 5e4e86 473a6a 342a50")
LODYGA = rampa("8cd860 58b04c 3a8c48 2c6c44 22503e 1a3a36")
ZAR = rampa("fffbc0 ffee70 ffd238 ffae28 f08024 c05828")  # światło w dyniach
DAL = rampa("8478a8 6e6292 5a507c 4a4168 3c3456 2e2844")  # dalekie skały: przygaszone

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys, los): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh, los(len(n) * 31 + w + hh)); moj("s_%s_%d%s" % (n, wn, q), a)
def ciosy(r, t=2):  # kamień z ciosów: spoina, jasny górny brzeg, parę wyszczerbień
    def f(a, w, hh, R):
        for x0 in range(0, w, 16):
            pr(a, x0, 0, x0 + 15, hh - 1, r[t] if (x0 // 16) % 2 == 0 else mie(r[t + 1], r[t], .25))
            pr(a, x0, 0, x0 + 15, 0, r[t - 1]); pr(a, x0, 0, x0, hh - 1, r[t - 1])
            pr(a, x0, hh - 1, x0 + 15, hh - 1, r[t + 1]); pr(a, x0 + 15, 0, x0 + 15, hh - 1, r[t + 1])
            if hh > 3:
                x, y = x0 + R.randrange(3, 11), R.randrange(3, 6)
                pr(a, x, y, x + 2, y, mie(r[t + 1], r[t], .6)); pt(a, x + 1, y + 1, mie(r[t + 1], r[t], .6))
                pr(a, x0 + 2, 2, x0 + 4, 2, mie(r[t - 1], r[t], .7))
    return f
ZWIS = (4, 5, 3, 2, 2, 3, 6, 7, 5, 2, 1, 2, 4, 5, 3, 3)  # jak nisko mech zwisa w tej kolumnie
def omszaly(pod):  # mech zwisa z góry na to, co pod nim
    def f(a, w, hh, R):
        pod(a, w, hh, R)
        for x in range(w):
            z = ZWIS[x % 16] if hh > 3 else 1 + (ZWIS[x % 16] > 3)
            for y in range(min(hh, z)):
                pt(a, x, y, MECH[1] if y == 0 else MECH[3] if y == z - 1 else MECH[2])
            if hh > 3 and z < hh - 1: pt(a, x, z, mie(KAM_D[3], tuple(int(v) for v in a[z, x, :3]), .55))
    return f
def zebra_dyni(a, w, hh, R):  # żebra dyni: każde ma jasny środek i ciemny rowek
    r = DYNIA
    for x in range(w):
        q = x % 8
        k = r[4] if q == 7 else r[3] if q in (0, 6) else r[1] if q == 2 else r[2]
        for y in range(hh): pt(a, x, y, k)
    pr(a, 0, 0, w - 1, 0, r[1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[3])
def dachowka(a, w, hh, R):  # rzędy zaokrąglonych dachówek
    r = DACH
    for y in range(hh):
        rz = y // 3
        for x in range(w):
            q = (x + 2 * (rz % 2)) % 4
            k = r[4] if y % 3 == 2 and q in (0, 3) else r[3] if y % 3 == 2 or q == 3 else r[1] if y % 3 == 0 and q in (1, 2) else r[2]
            pt(a, x, y, k)
def kora(a, w, hh, R):  # pionowe bruzdy
    r = KORA
    for x in range(w):
        k = (r[2], r[1], r[2], r[3], r[2], r[2], r[3], r[2])[(x * 5 + x // 8) % 8]
        for y in range(hh): pt(a, x, y, k)
        if hh > 3 and x % 3 == 1: pt(a, x, R.randrange(2, 7), r[4])
    pr(a, 0, 0, w - 1, 0, mie(r[1], r[2], .6)); pr(a, w - 1, 0, w - 1, hh - 1, r[4])
wlasna("kam", KAM, 2, 0, ciosy(KAM)); wlasna("kam_d", KAM_D, 2, 0, ciosy(KAM_D)); wlasna("omsz", MECH, 2, 1, omszaly(ciosy(KAM))); wlasna("omsz_d", MECH, 2, 2, omszaly(ciosy(KAM_D)))
wlasna("dynia", DYNIA, 2, 0, zebra_dyni); wlasna("dach", DACH, 2, 0, dachowka); wlasna("kora", KORA, 2, 0, kora)
skory([("nagr", NAGR, "p", 2, 0), ("mech", MECH, "l", 2, 0), ("limon", LIM, "q", 2, 0), ("zel", ZEL, "p", 2, 0), ("duch", DUCH, "q", 1, 0), ("deski", DESKI, "d", 2, 0),
       ("siedz", SIEDZ, "p", 2, 0), ("lodyga", LODYGA, "p", 2, 0), ("biel", rampa("fffdf0 fbf4e2 eee2d0 cfc0be a698ac 7c7092"), "p", 1, 0), ("roz", ROZ, "q", 2, 0), ("dal", DAL, "q", 2, 0)])
wierzchy()
# murawa: mszysta zieleń, cieplejsza i ciemniejsza od miętowej z Olimpu, ale jaśniejsza niż na wzorze, żeby kotek i piłka się odcinały
boisko(rampa("a8d468 8cc458 72b04c 5c9846 487e44 386442"), rampa("8cc058 74ae4c 5c9a44 4a8440 3a6c40 2e563e"), PLYTY,
       "fffaf0 5c5278 ffb45c f49ab4 d8ccf4 b48c74".split(), "f0603c 9adc3c 8a5cd0 ffd050 f4ecff".split())

# ---------------------------------------------------------------- ziemia: bruk z kępami mchu, dalej omszała trawa
def plyta(z, mech=0):
    a, R, r = pusty(k=PLYTY[2]), los(z), PLYTY
    for j in range(2):
        for x in range(N):
            q = (x + 8 * j) % N
            for v in range(8):
                pt(a, x, j * 8 + v, r[3] if q == 15 or v == 7 else mie(r[1], r[2], .7) if q == 0 or v == 0 else r[2] if (j + z) % 2 else mie(r[3], r[2], .12))
        x = R.randrange(2, 12); pr(a, x, j * 8 + 3, x + 2, j * 8 + 3, mie(r[3], r[2], .45))
    PLAMY = (((3, 0, 6), (1, 1, 10), (0, 2, 12), (0, 3, 11), (2, 4, 8), (3, 5, 4), (9, 5, 2)), ((9, 8, 4), (7, 9, 8), (6, 10, 10), (7, 11, 9), (8, 12, 5), (14, 12, 1)))
    for i in range(mech):
        for x, y, d in PLAMY[i]:
            for v in range(d): pt(a, x + v, y, MECH[1] if v == 0 or (y in (0, 8)) else MECH[3] if v == d - 1 or y in (5, 12) else MECH[2])
    return a
moj("pl1", plyta(3), "pole", 2); moj("pl2", plyta(4), "pole", 2); moj("pl3", plyta(3, 1), "pole", 2); moj("pl4", plyta(4, 2), "pole", 2)
TRAWKA = rampa("a8c860 86aa50 688c48 527444 40603f 304c3a")
moj("lak1", trawnik(TRAWKA, 5, 4), "pole", 2); moj("lak2", trawnik(TRAWKA, 8, 3), "pole", 2)

# ---------------------------------------------------------------- dwór
def sciana_dworu(z):  # pole 4 × 4 study: ciemne deski poziome na przemian z kamieniem
    r, a, R = rampa("9084b4 6e6294 54497a 423862 322a4e 241e3a"), pusty(), los(z)
    for y in range(N):
        for x in range(N):
            v, q = y % 4, (x + 8 * (y // 4 % 2)) % 16
            pt(a, x, y, r[1] if v == 0 else r[3] if v == 3 else r[4] if q == 0 else r[2])
    for _ in range(3): x, y = R.randrange(13), R.randrange(4) * 4 + 2; pr(a, x, y, x + 2, y, r[3])
    return a
moj("sc1", sciana_dworu(2), "pole", 2); moj("sc2", sciana_dworu(6), "pole", 2)
def luk_okna(w, hh, slupki, poprzeczki, tlo=None, rama=KAM, szyba=LIM):  # ostrołukowe okno: kamienna rama, limonkowa szyba, ciemne szprosy
    a = pusty(w, hh) if tlo is None else pusty(w, hh, tlo)
    for y in range(hh):
        c = max(0, w // 2 - 1 - y - y // 2)
        for x in range(c, w - c):
            br = x < c + 2 or x > w - c - 3 or y < 2 or y > hh - 3
            if br: k = rama[1] if x < w // 2 and y < hh - 2 else rama[3]
            elif x in slupki or y in poprzeczki: k = ZEL[3]
            else: k = szyba[0] if y < 7 and (x + y) % 9 < 2 else szyba[1] if y < hh // 2 else szyba[2] if y < hh - 5 else szyba[3]
            pt(a, x, y, k, False)
    return a
zapisz("okno", luk_okna(12, 16, (5, 6), (9,)), "wycinanka")
zapisz("okno_d", luk_okna(20, 26, (6, 13), (9, 17)), "wycinanka")
a = luk_okna(18, 26, (), ())  # drzwi dworu: światło w środku i cień łapki
for y, w in enumerate(("..##..##..", "..##..##..", "##......##", "##.####.##", "..######..", ".########.", ".########.", "..##..##..")):
    for x, c in enumerate(w):
        if c == "#": pt(a, x + 4, y + 12, LIM[4])
zapisz("drzwi", a, "wycinanka")
a = pusty(20, 14, KAM[2])  # latarnia na słupie: dwa okienka jak kocie oczy
for x0 in (2, 11):
    for y in range(11):
        c = max(0, 2 - y)
        for x in range(c, 7 - c): pt(a, x0 + x, y + 2, LIM[0] if (x, y) in ((2, 3), (3, 2), (2, 4)) else LIM[1] if y < 5 else LIM[2] if y < 9 else LIM[3])
pr(a, 0, 0, 19, 0, KAM[1]); pr(a, 0, 13, 19, 13, KAM[3])
moj("oczy", a)
a = pusty(8, 18, ZEL[3])  # wąskie okno w słupie i szyba latarni
for y in range(1, 17):
    for x in range(1, 7): pt(a, x, y, ZEL[3] if y in (8, 9) else LIM[0] if x == 2 and y < 7 else LIM[1] if x < 4 else LIM[2])
moj("szpara", a)
a = pusty(12, 12, ZEL[3])  # szyba wiszącej latarni
for y in range(1, 11):
    for x in range(1, 11): pt(a, x, y, ZEL[3] if x in (5, 6) and y in (1, 10) else LIM[0] if 4 <= x <= 7 and 3 <= y <= 7 else LIM[1] if 2 <= x <= 8 and y < 9 else LIM[2])
moj("szyba", a)

# ---------------------------------------------------------------- znaki i buzie
TK = {"f": KAM[0], "g": KAM[1], "n": ZEL[4], "N": ZEL[3], "l": LIM[1], "L": LIM[2]}
rysunek("tabkot", [  # kocia buzia w kamiennej ramie: nogi bram
    ".fff..............fff.", ".fffff..........fffgg.", ".ffnffff......ffffngg.", ".ffnnffffffffffffnngg.", ".ffnnnffffffffffnnngg.", ".ffnnnnnnnnnnnnnnnngg.",
    "fffnnnnnnnnnnnnnnnnggg", "ffnnnnnnnnnnnnnnnnnngg", "ffnnllllnnnnnnllllnngg", "ffnnlllLnnnnnnlllLnngg", "ffnnlllLnnnnnnlllLnngg", "ffnnlLLLnnnnnnlLLLnngg", "ffnnnnnnnnllnnnnnnnngg",
    "ffnnnlnnnllllnnnlnnngg", "ffnnnllnlLnnLlnllnnngg", "ffNnnnlLLnnnnLLlnnnNgg", "fffNnnnnnnnnnnnnnnNggg", ".ffgNNNNNNNNNNNNNNggg.", "..fgggggggggggggggg...", "....ggggggggggggg....."], TK)
LAPKA = ["...bb..bb...", "...bbb.bbb..", "...bbb.bbb..", ".bb.b...b.bb", "bbb.......bb", "bbb..bbb..bb", ".b..bbbbb.b.", "...bbbbbbb..", "..bbbbbbbbb.", "..bbbbbbbbb.", "...bb...bb.."]
rysunek("lapa", LAPKA, {"b": NAGR[4]})
rysunek("lapa_l", LAPKA, {"b": LIM[2]})
DK = {"a": DUCH[0], "b": DUCH[1], "c": DUCH[2], "d": DUCH[3], "k": ZEL[4], "r": ROZ[1], "w": DUCH[0], "p": ROZ[3]}
def buzia(n, w):
    a = pusty(16, len(w), DUCH[1])
    for y, q in enumerate(w):
        assert len(q) == 16, (n, y, len(q))
        for x, c in enumerate(q): pt(a, x, y, DK[c], False)
    moj(n, a)
GORA = ["aaaaaaaaaaaaaaaa", "abbbbbbbbbbbbbbc"]
DOL = ["abrrbkkbbkkbrrbc", "abrrbbbkkbbbrrbc", "abbbbbbbbbbbbbbc", "cccccccccccccccd"]
buzia("duch1", GORA + ["abbbbbbbbbbbbbbc", "abbkkbbbbbbkkbbc", "abbkwbbbbbbkwbbc", "abbkkbbbbbbkkbbc", "abbkkbbbbbbkkbbc", "abbbbbbppbbbbbbc", "abbbbkbbbbkbbbbc"] + DOL)
buzia("duch2", GORA + ["abbbbbbbbbbbbbbc", "abbbkbbbbbbkbbbc", "abbkbkbbbbkbkbbc", "abkbbbkbbkbbbkbc", "abbbbbbbbbbbbbbc", "abbbbbbppbbbbbbc", "abbbbkbbbbkbbbbc"] + DOL)

# księżyc: jasna limonka z łagodnymi kraterami, brzeg ze schodków
L_ = rampa("fbffd8 ecffb4 d6f890 b8e474 98c866 7cac60")
a, R = pusty(40, 40), los(12)
KRAT = ((11, 12, 5.2), (26, 9, 3.6), (28, 24, 6), (14, 27, 4.2), (20, 18, 2.6), (33, 15, 2.4), (22, 34, 3), (7, 20, 2.2))
for y in range(40):
    for x in range(40):
        dx, dy = x - 19.5, y - 19.5
        d = math.hypot(dx, dy)
        if d > 19.6: continue
        k = 0 if dx + dy < -14 else 1 if dx + dy < 10 else 2
        for kx, ky, kr in KRAT:
            q = math.hypot(x - kx, y - ky)
            if q < kr: k = 3 if (x - kx) + (y - ky) < -kr * .4 else 2
        if d > 18.2 and dx + dy > 0: k = 3
        pt(a, x, y, L_[k], False)
zapisz("luna", a, "wycinanka")
# chmury z kwadratów: płaski spód, górą garby
def obloczek(n, w, hh, garby, r):
    a = pusty(w, hh)
    for y in range(hh):
        for x in range(w):
            q = max([1 - ((x // 2 * 2 + 1 - gx) / gr) ** 2 - ((hh - 1 - y // 2 * 2) / gh) ** 2 for gx, gr, gh in garby])
            if q > 0 and (y < hh - 3 or 3 < x < w - 8):
                pt(a, x, y, r[1] if q < .22 and y < hh - 5 else r[3] if y > hh - 4 else r[2], False)
    zapisz(n, a, "wycinanka")
CH = rampa("d49ad8 a868b8 84509e 6a4088 543474 3e285c")
obloczek("obl1", 60, 16, ((14, 13, 9), (30, 14, 16), (46, 12, 11)), CH); obloczek("obl2", 38, 11, ((12, 11, 7), (24, 12, 11)), CH)
zloz()
nastroje()

LAMPY = ("okno", "okno_d", "drzwi", "oczy", "szpara", "szyba", "tabkot", "lapa_l", "luna", "duch1", "duch2", "s_duch_4b", "s_duch_4p", "s_duch_2b", "s_duch_2p", "s_limon_4b", "s_limon_4p", "s_limon_2b", "s_limon_2p")
CIEMNE = [r * 65536 + g * 256 + b for r, g, b in KAM + ZEL + [mie(KAM[1], KAM[2], .5)]]
spis = open(CEL["lua"], encoding="utf-8").read()
dzien, noc = (np.array(Image.open(CEL["png"][:-4] + n + ".png").convert("RGB")) for n in ("", "Noc"))
for n in LAMPY:
    x, y, w, hh = map(int, re.search(r"\t%s = \{ (\d+), (\d+), (\d+), (\d+)" % n, spis).groups())
    gdzie = (slice((y - 1) * S, (y + hh + 1) * S), slice((x - 1) * S, (x + w + 1) * S))
    swieci = ~np.isin((dzien[gdzie].astype(int) * (65536, 256, 1)).sum(2), CIEMNE)  # kamienna rama gaśnie razem z murem
    noc[gdzie][swieci] = dzien[gdzie][swieci]
Image.fromarray(noc).save(CEL["png"][:-4] + "Noc.png", optimize=True)
print("nocą zapalone:", ", ".join(LAMPY))
