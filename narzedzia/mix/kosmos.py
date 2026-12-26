#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Atlas kosmosu (pas 6): panele stacji z neonową listwą, okna, pył i skały księżycowe, kryształy, rakieta oraz mozaika planety z pierścieniem.

python -B narzedzia/mix/kosmos.py [--podglad <plik.png>]
  → assets/processed/Crycket11/C11AMixKosmos.png (do tego …Papier.png i …Noc.png) i zrodla/wspolne/MieszankaAtlasKosmos.luau
"""
from rysuj import *
PYL = rampa("eee6f8 dacfec c2b4dc a496c6 8070a8 5e5088")  # jasny pył z lekkim fioletem: murawa jest nasycona, więc się od niego odcina
atlas("C11AMixKosmos", "MieszankaAtlasKosmos", PYL[2])

STAL = rampa("ffffff fcfaff eeeaf8 c4badc 968aba 6a5e94")
BIALY = rampa("ffffff fdfcff f0ecfa ccc4e2 a096c4 7468a0")
KADLUB = rampa("c4baf0 a49ade 847ac4 685ea6 4e4686 383264")  # fioletowa stal ścian
GRANAT = rampa("7a76c0 5854a0 3e3a80 2e2a64 221e4e 18153a")
NEON = rampa("eaffff b4fbff 62eefc 2ed0f4 209cdc 2470b8")
SKALA = rampa("a694dc 8a78c6 6e5cac 54448e 3e3270 2c2454")
ASTER = rampa("dcd2ee beb2da 9e92c2 7e72a6 60548a 463c6c")
KRYSZ = rampa("e6ffff aaf6ff 5cdefa 34aeec 2c7ed2 2c58a8")
KRYSZ2 = rampa("ffdcfa ffaaf0 f474dc cc52c2 9a3ca6 682c82")
SIEDZ = rampa("dcc0ff c09cff a078f0 805cd0 6044a8 442f80")
MIEDZ = rampa("ffc078 f09a50 d07838 a85a38 7c423c 542e3c")
P_ROZ, P_POM, P_BRZ = rampa("ffd2dc ffacc4 f88cb2 dc6ca4 ae5296 7c4082"), rampa("ffe0a0 ffc870 fcaa54 e6864e bc6458 864a62"), rampa("ffc8c0 ffaa9c f88c88 dc6e80 ac5678 78426e")
P_FIO, P_FI2 = rampa("e0b0fa c88cf0 aa68dc 8a50c4 6a3ea2 4c307e"), rampa("c89cf4 a878e6 8a58d0 6e44b4 543694 3e2a72")
PIERSC = rampa("fff2d0 ffe0a8 fac880 e0a468 b27c64 7e566c")

def wlasna(n, r, t, d, f):  # skóra narysowana funkcją f(tablica, szer, wys, los): cztery pola jak w skory()
    KLUCZE.append((prz(r[t], d), n))
    for w, wn in ((32, 4), (16, 2)):
        for hh, q in ((9, "b"), (3, "p")):
            a = pusty(w, hh, r[t]); f(a, w, hh, los(len(n) * 31 + w + hh)); moj("s_%s_%d%s" % (n, wn, q), a)
def spoina(a, w, hh, r, t):
    pr(a, 0, 0, w - 1, 0, r[t - 1]); pr(a, 0, 0, 0, hh - 1, r[t - 1]); pr(a, 0, hh - 1, w - 1, hh - 1, r[t + 1]); pr(a, w - 1, 0, w - 1, hh - 1, r[t + 1])
def panel(r, t=2):  # blacha stacji: gładka, w rogach nity, na długim klocku pionowa szczelina
    def f(a, w, hh, R):
        spoina(a, w, hh, r, t)
        if hh > 3:
            for x in (2, w - 3): pt(a, x, 2, r[t + 1]); pt(a, x, 6, r[t + 1])
            pr(a, 4, 7, w - 5, 7, mie(r[t + 1], r[t], .35))
            if w > 16: pr(a, 15, 1, 15, 7, mie(r[t + 1], r[t], .7)); pr(a, 16, 1, 16, 7, mie(r[t - 1], r[t], .7))
    return f
def listwa(r, t=2):  # ta sama blacha ze świecącą listwą u góry; w niskim klocku zostają trzy górne i trzy dolne rzędy, więc listwa zawsze jest widoczna
    def f(a, w, hh, R):
        spoina(a, w, hh, r, t)
        if hh > 3: pr(a, 0, 1, w - 1, 1, NEON[1]); pr(a, 0, 2, w - 1, 2, NEON[2]); pr(a, 0, 3, w - 1, 3, r[t + 2])
        else: pr(a, 0, 1, w - 1, 1, NEON[2])
    return f
def okna(a, w, hh, R):  # pas okien: co 2 study szyba w granatowej ramie
    for x in range(w):
        for y in range(hh):
            q = x % 8
            if q in (0, 7) or (hh > 3 and y in (0, hh - 1)): k = GRANAT[2 if y or q == 7 else 1]
            else: k = NEON[0] if hh > 3 and (q, y) in ((1, 1), (2, 1), (1, 2)) else NEON[3] if y >= hh - 3 and hh > 3 else NEON[2]
            pt(a, x, y, k)
def kostki(r, t=2):  # planeta: mozaika z kostek 8 × 9 pikseli, każda w trochę innym tonie
    def f(a, w, hh, R):
        for i in range(0, w, 8):
            q = (.0, .4, -.3, .15)[(i // 8 + (hh > 3)) % 4]
            k = mie(r[t - 1], r[t], q) if q >= 0 else mie(r[t + 1], r[t], -q)
            pr(a, i, 0, i + 7, hh - 1, k); pr(a, i, 0, i + 7, 0, mie(r[t - 1], k, .7)); pr(a, i, 0, i, hh - 1, mie(r[t - 1], k, .5)); pr(a, i, hh - 1, i + 7, hh - 1, mie(r[t + 1], k, .75)); pr(a, i + 7, 0, i + 7, hh - 1, mie(r[t + 1], k, .6))
            if hh > 3: pr(a, i + 2, 2, i + 3, 2, r[t - 1])
    return f
wlasna("stal", STAL, 2, 0, panel(STAL)); wlasna("kadlub", KADLUB, 2, 0, panel(KADLUB))
wlasna("listwa", KADLUB, 2, 1, listwa(KADLUB)); wlasna("listwa_s", STAL, 2, 1, listwa(STAL)); wlasna("okna", GRANAT, 2, 1, okna)
for n, r in (("pl_roz", P_ROZ), ("pl_pomar", P_POM), ("pl_brzosk", P_BRZ), ("pl_fiolet", P_FIO), ("pl_ciemny", P_FI2), ("pierscien", PIERSC)): wlasna(n, r, 2, 0, kostki(r))
skory([("biel", BIALY, "p", 1, 0), ("granat", GRANAT, "p", 2, 0), ("neon", NEON, "q", 2, 0), ("pyl", PYL, "l", 2, 0), ("pyl2", PYL, "l", 3, 0), ("skala", SKALA, "k", 2, 0), ("skala2", SKALA, "k", 3, 0),
       ("aster", ASTER, "k", 2, 0), ("aster2", ASTER, "k", 3, 0), ("krysz", KRYSZ, "p", 2, 0), ("krysz2", KRYSZ2, "p", 2, 0), ("siedz", SIEDZ, "p", 2, 0), ("miedz", MIEDZ, "d", 2, 0),
       ("czerw", rampa("ffa094 fc7468 ee4a4c cc3450 9e2850 701e4a"), "p", 2, 0), ("pomar", POMAR, "p", 2, 0), ("zloto", ZLOTO, "p", 2, 0)])
wierzchy()
boisko(rampa("ccb0fc b896f6 a47eea 8c66d2 7050b2 543c8e"), rampa("b496f0 9e7ee4 8866d6 7252be 5a409c 44307c"), rampa("a4acec 8890d8 7078c2 5a60a6 464a88 34366a"),
       "ffa43c fffaf4 6a6296 ffd45c 74c8f4 f884b4".split(), "f4485a 34cde8 fffaf4 8450e4 ffb830".split())

# ziemia: spokojny pył, na niektórych polach kamyki albo dołek
def kamyki(a, z):
    for x, y, d in ((3, 4, 2), (11, 10, 1), (12, 3, 1)): pr(a, x, y, x + d, y, PYL[1]); pr(a, x, y + 1, x + d, y + 1, PYL[4]); pt(a, x + d + 1, y + 1, PYL[3])
    return a
def dolek(a):  # mały krater widziany z góry: ciemny brzeg u góry (cień), jasny u dołu
    for y, w in enumerate(["..ccccc..", ".cdddddc.", "cdddddddc", "cddeeeddb", "cdeeeeeeb", "beeeeeeeb", ".beeeeeb.", "..bbbbb.."]):
        for x, c in enumerate(w):
            if c != ".": pt(a, x + 3, y + 4, {"b": PYL[1], "c": PYL[3], "d": mie(PYL[4], PYL[3], .5), "e": mie(PYL[3], PYL[4], .85)}[c])
    return a
moj("pyl1", trawnik(PYL, 3), "pole", 2); moj("pyl2", trawnik(PYL, 8, 2), "pole", 2); moj("pyl3", kamyki(trawnik(PYL, 5, 1), 5), "pole", 2); moj("pyl4", dolek(trawnik(PYL, 9, 1)), "pole", 2)
a = pusty(k=KADLUB[1])  # posadzka lądowiska: płyty 2 × 2 study z nitami
for y in range(N):
    for x in range(N):
        if x % 8 == 7 or y % 8 == 7: pt(a, x, y, KADLUB[3])
        elif x % 8 == 0 or y % 8 == 0: pt(a, x, y, KADLUB[0])
        elif (x % 8, y % 8) in ((2, 2), (5, 2), (2, 5), (5, 5)): pt(a, x, y, KADLUB[2])
moj("plyta", a, "pole", 2)

for i, k in enumerate("342c84 46369a 6446b4 8c56c4".split(), 1): moj("mgla%d" % i, pusty(4, 4, h(k)), "pole", 2)  # mgławica: gładkie barwy trochę jaśniejsze od nieba
def tablica(n, wiersze, kl):
    a = pusty(len(wiersze[0]), len(wiersze))
    for y, w in enumerate(wiersze):
        for x, c in enumerate(w): pt(a, x, y, kl[c], False)
    moj(n, a)
a = pusty(18, 20, GRANAT[4])  # godło na nogach łuku: planeta z pierścieniem w ramce
for x in range(18):
    for y in range(20):
        if x in (0, 17) or y in (0, 19): pt(a, x, y, GRANAT[1]); continue
        dx, dy = x - 8.5, y - 9.5
        u, v = dx * .87 - dy * .5, dx * .5 + dy * .87  # układ pierścienia: u wzdłuż, v w poprzek
        e, kula = (u / 8.2) ** 2 + (v / 2.6) ** 2, dx * dx + dy * dy < 24
        if .42 < e <= 1.12 and (v > 0 or not kula): pt(a, x, y, NEON[1] if u > 0 else NEON[2])
        elif kula: pt(a, x, y, (P_ROZ[1], P_POM[1], P_POM[2], P_ROZ[3], P_FIO[3])[max(0, min(4, int((v + 5) / 2)))])
for x, y in ((3, 3), (14, 15)): pr(a, x - 1, y, x + 1, y, ZLOTO[1]); pr(a, x, y - 1, x, y + 1, ZLOTO[1])
for x, y in ((14, 3), (3, 15), (7, 2)): pt(a, x, y, BIEL[0])
moj("znak", a)
C_ = {"s": STAL[1], "S": STAL[3], "g": GRANAT[2], "G": GRANAT[4], "n": NEON[1], "N": NEON[2], "m": NEON[3], "y": ZLOTO[1], "Y": ZLOTO[3]}
tablica("sluza", [  # drzwi śluzy: 16 × 15, dwa skrzydła ze szczeliną, u góry światło
    "gggggggggggggggg", "gnnNNNNNNNNNNNmg", "gggggggggggggggg", "gssssssSGsssssSg", "gsSSSSsSGsSSSSSg", "gsSnNmsSGsSnNmSg", "gsSNNmsSGsSNNmSg", "gsSNmmsSGsSNmmSg", "gsSSSSsSGsSSSSSg", "gssssssSGsssssSg",
    "gyyYYyyYGyyYYyyg", "gssssssSGsssssSg", "gssssssSGsssssSg", "gSSSSSSSGSSSSSSg", "gggggggggggggggg"], C_)
B_ = {"r": STAL[4], "a": BLEKIT[1], "b": BLEKIT[2], "c": BLEKIT[4], "h": BLEKIT[0]}
tablica("bateria", ["rrrrrrrrrrrrrrrr"] + ["rhaabraabbraabbr", "raabbraabbraabbr", "rabbcrabbcrabbcr", "rrrrrrrrrrrrrrrr"] * 3, B_)
tablica("iluminator", ["..gggg..".replace(".", "s"), "sgSSSSgs", "gSnnNNSg", "gSnNNNSg", "gSNNNmSg", "gSNNmmSg", "sgSSSSgs", "ssggggss"], C_)
zloz()
nastroje()
