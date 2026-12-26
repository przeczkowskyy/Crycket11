#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas NEON CITY (pas 8): ciemny beton z neonowymi listwami, fasady wieżowców z zapalonymi oknami, mokra ulica z odbiciami, hologram kota, szyldy z obrazkami.
Szyldy to tylko proste rysunki (łapka, piłka, ryba, miska, piorun), żadnych liter ani marek.

python -B narzedzia/mix/miasto.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixMiasto.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasMiasto.luau
"""
from rysuj import *
ULICA = rampa("8e90c4 7074ac 565a92 454878 363862 28284c")  # mokry asfalt: chłodny granat, żeby odcinał się od jasnego pyłu kosmosu i od murawy
atlas("C11AMixMiasto", "MieszankaAtlasMiasto", ULICA[2])

BETON = rampa("a08ec4 7c6ca4 5e5088 4a3e70 382e5a 282044")
BETON2 = rampa("7a6ea8 5a5088 443b6c 352d58 282246 1c1834")
GRANAT = rampa("6660a8 443f82 2e2a62 241f4e 1b173c 13102c")
ROZ_N = rampa("ffe0f8 ffa4ea ff5cd2 e63cb4 b02a96 781f74")
CYJAN = rampa("eaffff aefaff 4aecfc 22ccec 1c98cc 2068a4")
ZOLTY = rampa("fffbd8 ffee9c ffd44a f8a834 cc7630 8c4a3c")
BIALY = rampa("ffffff fafaff eceaf8 c6c0e0 9a92c4 6c649c")
STAL = rampa("e4def6 c2bae0 9c94c4 7a72a8 5c5488 423a68")
HOLO = rampa("dcffff 8cf8ff 4cb0ff 2c78e4 2858c0 243c90")
HOLO2 = rampa("e8f4ff b4c8ff 7a8cfc 545cdc 4444b4 342f86")
HOLO3 = rampa("ffe8ff ffacf6 dc7cf8 a44ed4 7c3cac 562c80")
SIEDZ = rampa("c4b0f4 a48ce4 826acc 684fac 503c88 3a2b64")
BURSZT = rampa("ffe09a ffc060 f09a3c c87434 95503a 623440")

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh); moj("s_%s_%d%s" % (n, wn, q), a)
def spoina(a, w, hh, r, t=2):
    pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
def panel(r):  # blok betonu: gładki, u dołu ciemniejszy pas, na długim klocku pionowa szczelina
    def f(a, w, hh):
        spoina(a, w, hh, r)
        if hh > 3:
            pr(a, 1, 7, w - 2, 7, mie(r[3], r[2], .5)); pr(a, 2, 2, 4, 2, mie(r[1], r[2], .7))
            if w > 16: pr(a, 15, 1, 15, 7, mie(r[3], r[2], .8)); pr(a, 16, 1, 16, 7, mie(r[1], r[2], .7))
    return f
def listwa(r, n):  # beton ze świecącą rurką: w niskim klocku zostaje sama rurka
    def f(a, w, hh):
        spoina(a, w, hh, r)
        if hh > 3: pr(a, 0, 2, w - 1, 2, n[1]); pr(a, 0, 3, w - 1, 4, n[2]); pr(a, 0, 5, w - 1, 5, mie(n[3], r[3], .5))
        else: pr(a, 0, 1, w - 1, 1, n[2])
    return f
def okna(n):  # pas zapalonych okien w betonowej ramie, szyba co 2 study
    def f(a, w, hh):
        for x in range(w):
            for y in range(hh):
                q = x % 8
                if q in (0, 7) or (hh > 3 and y in (0, hh - 1)): k = BETON2[2 if y or q == 7 else 1]
                else: k = n[0] if hh > 3 and (q, y) in ((1, 1), (2, 1), (1, 2)) else n[3] if hh > 3 and y >= hh - 3 else n[2]
                pt(a, x, y, k)
    return f
def siatka(r):  # hologram: gładkie pole, świecąca kratka co 2 study
    def f(a, w, hh):
        for x in range(w):
            for y in range(hh):
                if y == 0 or x % 8 == 0: pt(a, x, y, r[1])
                elif hh > 3 and y >= 6: pt(a, x, y, mie(r[3], r[2], .5))
        if hh > 3:
            for x in range(0, w, 8): pt(a, x, 0, r[0])
    return f
def pasiak(a, w, hh):  # markiza sklepu: pasy różowe i kremowe
    for x in range(w):
        for y in range(hh):
            r = ROZ_N if (x // 4) % 2 == 0 else BIALY
            pt(a, x, y, r[1 if y == 0 else 3 if y == hh - 1 else 2])
wlasna("beton", BETON, 2, 0, panel(BETON)); wlasna("beton2", BETON2, 2, 0, panel(BETON2))
wlasna("listwa_r", BETON, 2, 1, listwa(BETON, ROZ_N)); wlasna("listwa_c", BETON2, 2, 1, listwa(BETON2, CYJAN))
wlasna("okna_z", ZOLTY, 2, 1, okna(ZOLTY)); wlasna("okna_c", CYJAN, 2, 1, okna(CYJAN)); wlasna("okna_r", ROZ_N, 2, 1, okna(ROZ_N))
wlasna("holo", HOLO, 2, 0, siatka(HOLO)); wlasna("holo2", HOLO2, 2, 0, siatka(HOLO2)); wlasna("holo3", HOLO3, 2, 0, siatka(HOLO3))
wlasna("markiza", ROZ_N, 2, 2, pasiak)
skory([("biel", BIALY, "p", 1, 0), ("granat", GRANAT, "p", 2, 0), ("roz", ROZ_N, "q", 2, 0), ("cyjan", CYJAN, "q", 2, 0), ("zolty", ZOLTY, "q", 2, 0), ("stal", STAL, "p", 2, 0),
       ("siedz", SIEDZ, "p", 2, 0), ("bursztyn", BURSZT, "d", 2, 0), ("czerw", rampa("ffa88c fc6c60 ea4058 c02a5c 901f58 601a48"), "p", 2, 0)])
wierzchy()
boisko(rampa("8cecec 5cd4dc 34b4c4 2a98b0 247c98 205c7c"), rampa("60d4dc 3cb8c6 2498ae 1f8099 1c6884 1c4e6c"), rampa("8a86d0 6c68b4 544f98 443f80 353064 28244c"),
       "fff0d8 ffa83c 9a94c8 f8f6ff ffacd8 8ce8f4".split(), "ff4cbc 28dcf4 ffd23c 8450f0 fffaf4".split())

# ziemia: mokra ulica. Odbicia to pionowe smugi barwy neonu wtopione w asfalt
def ulica(z, odb=None, moc=.55):
    a, R = trawnik(ULICA, z, 1), los(z * 7)
    if odb:
        for x, y, d in ((3, 1, 9), (4, 0, 13), (5, 2, 11), (6, 4, 6), (10, 7, 7), (11, 5, 10), (12, 8, 5)):
            for v in range(d):
                if (v + x) % 5 != 4: pt(a, x, y + v, mie(odb[2 if 1 < v < d - 2 else 3], ULICA[2], moc if 1 < v < d - 2 else moc * .55))
        for x, y in ((3, 13), (8, 3), (13, 14)): pr(a, x, y, x + 2, y, mie(ULICA[1], ULICA[2], .8))
    return a
moj("ulica1", ulica(3), "pole", 2); moj("ulica2", ulica(8), "pole", 2)
moj("ulica3", ulica(5, ROZ_N), "pole", 2); moj("ulica4", ulica(6, CYJAN), "pole", 2); moj("ulica5", ulica(9, ZOLTY, .4), "pole", 2)
a = pusty(k=ULICA[4])  # jezdnia pod wiaduktem i między domami: ciemniejsza, żeby pasy przejścia były wyraźne
for x, y in ((3, 3), (11, 6), (6, 12), (14, 13)): pr(a, x, y, x + 1, y, ULICA[3])
moj("jezdnia", a, "pole", 2)
a = pusty(k=ULICA[4])  # przejście dla pieszych: pasy co 4 study
for y in range(N): pr(a, 0, y, 8, y, BIALY[3] if (y * 7) % 13 else BIALY[4]); pt(a, 0, y, BIALY[2]); pt(a, 8, y, STAL[3])
moj("zebra", a, "pole", 2)
a = pusty(k=GRANAT[3])  # podłoga za bramką: kratka projektora
for i in range(N):
    for q in (0, 8): pt(a, i, q, mie(CYJAN[3], GRANAT[3], .7)); pt(a, q, i, mie(CYJAN[3], GRANAT[3], .7))
for x in (0, 8):
    for y in (0, 8): pt(a, x, y, CYJAN[1])
moj("krata", a, "pole", 2)
moj("dach", trawnik(BETON2, 4, 1), "pole", 2)

# fasady: pole 4 × 4 study = dwa piętra po dwa okna; trzy odmiany na barwę, losowane na ścianie
MUR_Z, MUR_C, MUR_R = rampa("7264a4 5a4e8c 483e76 3a3162 2c254e 1e1a38"), rampa("5a74bc 455ca4 364888 2a3870 202a58 181e40"), rampa("8c5ca8 704890 5a3878 472c64 36214e 261838")
def fasada(n, r, sw, inne, wzor):  # wzor: cztery znaki: z zapalone, i inna barwa, . zgaszone
    a = pusty(k=r[2])
    for j in range(2):
        for x in range(N): pt(a, x, j * 8, r[1]); pt(a, x, j * 8 + 7, r[3])
        for i in range(2):
            c = wzor[j * 2 + i]
            q = sw if c == "z" else inne if c == "i" else None
            x0, y0 = i * 8 + 1, j * 8 + 1
            for y in range(6): pt(a, i * 8 + 7, j * 8 + 1 + y, r[3])
            pr(a, x0, y0, x0 + 5, y0 + 5, r[4])
            if q:
                pr(a, x0 + 1, y0 + 1, x0 + 4, y0 + 4, q[2]); pr(a, x0 + 1, y0 + 1, x0 + 2, y0 + 1, q[1]); pr(a, x0 + 1, y0 + 4, x0 + 4, y0 + 4, q[3])
            else: pr(a, x0 + 1, y0 + 1, x0 + 4, y0 + 4, mie(r[3], r[4], .5)); pt(a, x0 + 1, y0 + 1, r[2])
    moj(n, a, "pole", 2)
for n, r, q, o in (("fz", MUR_Z, ZOLTY, ROZ_N), ("fc", MUR_C, CYJAN, ZOLTY), ("fr", MUR_R, ROZ_N, CYJAN)):
    for i, w in enumerate(("z.zz", ".zi.", "z..z"), 1): fasada("%s%d" % (n, i), r, q, o, w)

# ---------------------------------------------------------------- szyldy: rysunek na granacie, ramkę robi klocek z neonem
def tablica(n, wiersze, kl, tlo=GRANAT[4], brzeg=1):
    W, H = max(map(len, wiersze)) + 2 * brzeg, len(wiersze) + 2 * brzeg
    a = pusty(W, H, tlo)
    for y, w in enumerate(wiersze):
        for x, c in enumerate(w):
            if c not in ". ": pt(a, x + brzeg, y + brzeg, kl[c], False)
    moj(n, a)
KR = {"a": ROZ_N[1], "b": ROZ_N[2], "c": ROZ_N[3], "w": BIALY[1], "v": STAL[0], "u": STAL[2], "n": GRANAT[2], "N": GRANAT[4], "k": CYJAN[1], "l": CYJAN[2], "m": CYJAN[3], "M": CYJAN[4],
      "y": ZOLTY[1], "z": ZOLTY[2], "x": ZOLTY[3], "o": BURSZT[2], "r": rampa("ff6c60 ea4058 c02a5c")[1], "f": SIEDZ[1], "F": SIEDZ[3]}
tablica("znak_lapa", [
    ".....aa....aa.....", "....abbb..abbb....", "....abbb..abbb....", "....abbb..abbb....", ".aa.bbbc..bbbc.aa.", "abbb.bc....bc.abbb", "abbb..........abbb", "abbb...aaaa...abbb", "bbbc..abbbbb..bbbc",
    ".bc..abbbbbbb..bc.", "....abbbbbbbbb....", "...abbbbbbbbbbb...", "...abbbbbbbbbbb...", "...bbbbbbbbbbbc...", "...bbbbcccbbbbc...", "....bbc...bbcc...."], KR)
a = pusty(24, 24, GRANAT[4])  # piłka: jasna kula z ciemnymi łatami, brzeg z cyjanowej rurki
for x in range(24):
    for y in range(24):
        dx, dy = x - 11.5, y - 11.5
        d = math.hypot(dx, dy)
        if d < 11:
            k = CYJAN[1 if dy < 0 else 2] if d > 9.6 else BIALY[1] if dx + dy < 4 else STAL[0]
            if d < 9.6:
                kat = math.degrees(math.atan2(dx, -dy)) % 72
                if d < 3.6 or (d > 7.0 and min(kat, 72 - kat) < 24) : k = GRANAT[1 if dx + dy < 0 else 2]
                elif d >= 3.6 and d <= 7.0 and min(kat, 72 - kat) < 6: k = STAL[2]
            pt(a, x, y, k)
moj("znak_pilka", a)
tablica("znak_ryba", [
    "........kkkkk.......", "......kkllllll....k.", "....kkllllllllll.kl.", "...kllwwllmlllllkll.", "..kllwNNllmlllllllm.", ".klllwNNllmllmllllm.", ".lllllllllmlllmlllm.", "..mllllllmllllllmlm.",
    "...mmlllllllllmm.mm.", ".....mmllllmmm....m.", ".......mmmmm........"], KR)
tablica("znak_miska", [
    "...w....w....w..", "....w....w....w.", "...w....w....w..", "................", "...yzyzyzyzyz...", "..zyzrryzyvvzy..", ".aaaaaaaaaaaaaa.", ".bbbbbbbbbbbbbc.", "..bwbbwbbwbbwc..", "..bbwbbwbbwbcc..", "...bbbbbbbbcc...", "....cbbbbcc....."], KR)
PIKTO = {"lapa": ["b.b.b", "b.b.b", ".....", ".bbb.", "bbbbb"], "piorun": ["..zz.", ".zz..", "zzzz.", "..zz.", ".zz.."], "ryba": ["....k", ".ll.l", "lNlll", ".ll.l", "....m"], "kot": ["b...b", "bb.bb", "bNbNb", "bbbbb", ".bbb."], "kropla": ["..k..", ".kll.", "kllll", "lllll", ".lll."], "gwiazda": ["..y..", ".yzy.", "yzzzy", ".zzz.", "..z.."]}
for n, l in (("pion1", ("lapa", "piorun", "ryba")), ("pion2", ("kot", "kropla", "gwiazda"))):  # pionowe szyldy na ścianach domów
    tablica(n, sum((PIKTO[q] + ["....."] for q in l), [])[:-1], KR)
tablica("automat", [  # napoje: jasna witryna w różowej obudowie, dwie półki po trzy butelki
    "kkkkkkkkkkkk", "kwwkkwwkkwwk", "klrrlzzlffll", "krrrkzzkfffk", "krrrkzzkfffk", "vvvvvvvvvvvv", "kwwkkwwkkwwk", "llzzlfflrrll", "kzzzkffkrrrk", "kzzzkffkrrrk", "vvvvvvvvvvvv", "bbbbbbbbbbbb", "bNNNNNNbbNNb", "bNnnnnNbbNkb", "bNNNNNNbbbbb"], KR, ROZ_N[3])
tablica("witryna", [  # sklep: drzwi z zasłonką i okno z towarem na półkach
    "nnnnnnnnnnnnnnnnnnnnnnnnnnnn", "nyyyyyyyyyyyyyyynyyyyyyyyyyn", "nyzzzzzzzzzzzzzynbbabbabbabn", "nyrrzzkkzzffzbbynbbabbabbabn", "nyrrrzkkzfffzbbynbb.bb.bb.bn", "nyoooooooooooooynzzzzzzzzzzn", "nyzzzzzzzzzzzzzynzzzzzzzzzzn", "nyzbbzfffzzrrzkynzzzzzzzzzzn", "nyzbbzfffzrrrkkynzzzzzzzzxzn",
    "nyoooooooooooooynzzzzzzzzxzn", "nnnnnnnnnnnnnnnnnzzzzzzzzzzn", "nFFFFFFFFFFFFFFFnzzzzzzzzzzn", "nFffFffFffFffFfFnxxxxxxxxxxn"], KR)
tablica("wagon", [  # bok wagonu: biały, pas okien i różowa smuga
    "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww", "vnnnnnnnnnnvvnnnnnnnnvvnnnnnnnnv", "vnllllnkllnvvnkkllllnvvnllnkklnv", "vnllllnkllnvvnkllllknvvnllnkllnv", "vnmmmmnmmmnvvnmmmmmmnvvnmmnmmmnv", "vnnnnnnnnnnvvnnnnnnnnvvnnnnnnnnv", "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv", "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb", "cccccccccccccccccccccccccccccccc", "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv", "uuuuuuuuuuuuuuuuuuuuuuuuuuuuuuuu"], KR, brzeg=0)
tablica("czolo", ["..wwwwwwww..", ".wwwwwwwwww.", "wnnnnnnnnnnw", "wnkkkllllMnw", "wnkkllllMMnw", "wnllllmmMMnw", "wnnnnnnnnnnw", "wwwwwwwwwwww", "bbbbbbbbbbbb", "yywwwwwwwwyy", "zzvvvvvvvvzz", "uuuuuuuuuuuu"], KR, STAL[2], 0)
tablica("swiatla", ["zyyz", "zyyz", "xzzx", "nnnn"] * 4, KR)  # cztery okienka na nodze łuku
zloz()
nastroje()
