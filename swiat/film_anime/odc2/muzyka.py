# -*- coding: utf-8 -*-
"""Muzyka odcinka 2: własna kompozycja na ten sam temat pingwina „A D E F …” co w odcinku 1 (150 uderzeń na minutę, d-moll / F-dur). Pajęczyca śmieje się jego tematem od końca (A F E D) i zawsze ucina go przed piątą nutą. Po „pof” też jej brakuje: gra ją dopiero machnięcie skrzydeł w 592 i z tej jednej nuty, z każdym podwojeniem licznika o głos większa, wyrasta cała burza.
PYTHONUTF8=1 python -B swiat/film_anime/odc2/muzyka.py               → robocze/film_anime2/dzwiek/muzyka_surowa.npy (liczy tylko zmienione części; miks robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc2/muzyka.py bilans        → to samo i głośność grup instrumentów w każdej części
PYTHONUTF8=1 python -B swiat/film_anime/odc2/muzyka.py czesc <nazwa> → jedna część
Zespół i instrumenty (biblioteki CC0, GeneralUser GS) są wspólne: ../muzyka.py i ../muzyka_instrumenty.py."""
import ctypes, glob, hashlib, importlib.util, inspect, json, math, os, sys, zlib
os.environ.update(ODC="2", OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.ndimage import uniform_filter1d
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("muzyka_wspolna", os.path.join(OD.WSP, "muzyka.py")); M = importlib.util.module_from_spec(_p); _p.loader.exec_module(M)
from muzyka_instrumenty import R, kwaga  # noqa: E402
Odcinek, P, N, KL, C, TAL, T, rosnie, serce, bebenek = M.Odcinek, M.P, M.N, M.KL, M.C, M.TAL, M.T, M.rosnie, M.serce, M.bebenek
M.GM.update(klawesyn=(8, 6), bandoneon=(0, 23), kast=(8, 115), organy=(0, 19), oboj=(0, 68), klarnet=(0, 71), tlumik=(0, 59), cios=(0, 55), pikolo=(0, 72))
M.GRUPA.update(gm_klawesyn="klawisze", gm_bandoneon="klawisze", gm_organy="klawisze", gm_oboj="flet", gm_klarnet="flet", gm_pikolo="flet", gm_tlumik="blacha", gm_cios="blacha")
SUS = C + "Suspended Cymbal 1/susCymb1_"
SMIECH = (81, 77, 76, 74)  # śmiech pajęczycy: temat od końca


def moc(b):  # kwinta z oktawą dla gitar, nie niżej niż D
    b = b if b >= 38 else b + 12; return b, b + 7, b + 12


def tutti(o, f, d, b, a, db=0.0, git=6.0, chor=True):  # pełna orkiestra na jednym akordzie: bas b, akord a
    o.smyczki(f, [b + 12, b + 19, *a], d, -10 + db); o.blacha(f, [b, b + 12, b + 19, a[0]], d, -7 + db); o.p("bas", f, b if b < 41 else b - 12, d, -2 + db); o.kotly(f, b + 12 if b < 36 else b, 1, -5 + db); o.p("steinway", f, [b, b + 12, a[1] + 12, a[2] + 12], d, -12 + db, 1.0, 0.2, 0.2)
    if chor: o.chor(f, list(a), d, -9 + db, 124, 0.015)
    for i in range(int(round(d / git)) if git else 0): o.git(f + git * i, moc(b), git - 0.3)


def spiew(o, m, db=0.0, lead=-7, tr=-7, sk=-7, ro=-8):  # melodia na całość: gitara prowadząca, trąbki, skrzypce w oktawach, rogi oktawę niżej; m: (klatka, nuta, długość)
    if lead is not None: o.lead([(f, n, d, 2 if d > 9 else 0) for f, n, d in m], lead + db)
    for f, n, d in m: o.p("trabki", f, n, d, tr + db, sala=0.3); o.p("skrzypce", f, [n, n + 12], d, sk + db, pan=0.1, sala=0.35); o.g("smyczki", f, n + 12, d, sk - 3 + db, 118, atak=0.01); o.p("rogi", f, n - 12, d, ro + db, sala=0.3)


# ------------------------------------------------------------------ części
def samotny(W):  # ten sam śnieg co na końcu odcinka 1; flet mówi A D E…, a spod spodu nadchodzą ciężkie kroki
    o = Odcinek(0, 48.4, 0.012, 2.8, naz="0 samotny", db=-4, blask=(2, 4, 0)); W.append(o)
    for i, f in enumerate((12, 24, 36)): o.p("flet", f, T[i] + 12, 11.5, -10, sala=0.7, wyl=0.3, los=0.3); o.p("steinway", f, T[i], 26, -13, 0.3, sala=0.6, los=0.3)
    o.p("steinway", 12, [38, 45], 36, -19, 0.2, sala=0.6)
    for n, pan in ((38, 0), (50, -0.3), (57, 0.3)): o.p("wiolonczele", 28, n, 20, -24, pan=pan, sala=0.6, szybko=0.35, wyl=0.2)
    for i, f in enumerate((30, 36, 42, 45)): o.taiko(f, 0.55 + 0.1 * i, -13 + 2.5 * i, z=i, sala=0.6)
    o.p("tremolo", 38, [62, 69], 10, -23, sala=0.5, szybko=0.25); o.nagranie(SUS + "cresc_1.5s.wav", 48, -11, koniec=True)


def ekipa(W):  # czwarta nuta spada już na całą orkiestrę: nie był sam. Ciężkie kroki w 48, 60, 72, 84
    o = Odcinek(48, 97, 0.05, 2.2, klej=0.62, naz="48 ekipa", blask=(3, 7, 0.8)); W.append(o); o.huk(48, 0, 34, True)
    for f, d, b, a in ((48, 12, 34, (58, 62, 65)), (60, 12, 36, (60, 64, 67)), (72, 12, 38, (57, 62, 65)), (84, 6, 34, (58, 62, 65)), (90, 6, 33, (57, 61, 64))):
        tutti(o, f, d, b, a, -1.5, d)
        if f > 48: o.taiko(f, 1, -3, z=f); o.zestaw_perk(f, "s" if f != 72 else "sc")
    for f in (54, 66, 78): o.taiko(f, 0.6, -10, "sredni", 0.3, z=f)
    for f in (66, 90): o.zestaw_perk(f, "w")
    spiew(o, [(48, 77, 9), (57, 76, 3), (60, 79, 12), (72, 81, 12), (84, 82, 6), (90, 81, 6)], -1, None)
    o.linia("rogi", [(72, 57, 3), (75, 62, 3), (78, 64, 3), (81, 65, 3), (84, 70, 6), (90, 69, 6)], -7, sala=0.35, pan=0.3); o.linia("puzony", [(72, 45, 3), (75, 50, 3), (78, 52, 3), (81, 53, 3)], -10, sala=0.35)
    for f in (72, 84, 90, 93, 94.5): o.shamisen(f, [45, 57, 62] if f < 90 else [45, 57], 5, -5, 0.2)
    for f in (93, 94.5): o.taiko(f, 0.9, -7, "maly", 0.3, z=int(f))


def mrok(W):  # cudzy stadion: dron z trytonem i jedna nuta klawesynu na każde otwarte oko
    o = Odcinek(96, 118.2, 0.02, 2.6, naz="96 mrok", blask=(3, 6, 0.4)); W.append(o)
    o.g("kontrabas", 96, 26, 22, -7, 100, atak=0.2, sala=0.4); o.p("wiolonczele", 96, 38, 22, -12, sala=0.5, szybko=0.25); o.chor(98, [50, 56], 20, -16, 96, 0.4, 0.7, oo=True); o.taiko(96, 0.9, -5, z=2, sala=0.6); o.nagranie(C + "Gong 1/gong_mf.wav", 96, -13, dl=1.2, wyl=0.5)
    for i, n in enumerate((74, 77, 80, 83, 86, 89)): f = 106 + 2 * i; o.g("klawesyn", f, n, 6, -4 + i, 114, 0.4 * (-1) ** i, 0.4); o.p("pizz", f, n, 2, -10 + i, pan=0.4 * (-1) ** i, sala=0.35, los=0); o.g("celesta", f, n + 12, 4, -18 + i, 100, 0, 0.5)
    o.p("tremolo", 104, [80, 83], 14, -18, sala=0.5, szybko=0.25); o.nagranie(SUS + "cresc_1.5s.wav", 118, -9, koniec=True)


def dama(W):  # walc-tango pajęczycy, takt 36 klatek: organy, klawesyn, pizzicato, bandoneon, kastaniety; śmiech w 122–149 ma mieć miejsce
    o = Odcinek(120, 180.3, 0.012, 1.6, klej=0.7, naz="120 dama", db=1, blask=(3, 6, 0.7)); W.append(o); o.huk(120, 0, 38)
    o.g("cios", 120, 62, 8, -9, 120, sala=0.3); o.g("organy", 120, [38, 50, 57, 62, 65, 69], 10, -9, 112, sala=0.4); o.blacha(120, [38, 45, 50, 57, 62, 65], 7, -7); o.smyczki(120, [50, 57, 62, 65, 69], 9, -10); o.chor(120, [62, 65, 69], 8, -12)
    for i, n in enumerate((50, 57, 62, 65, 69, 74, 77, 81)): o.g("klawesyn", 120 + 0.3 * i, n, 10, -2, 120, -0.3 + 0.08 * i, 0.25)
    o.blacha(132, [38, 45, 50], 3, -6, krotko=True); o.taiko(132, 0.9, -5, z=3); o.kotly(132, 38, 0.9, -6)  # napis DEFENSE 8M
    for f, b, a in ((132, None, (57, 62, 65)), (144, None, (57, 62, 65)), (156, 43, None), (162, None, (58, 62, 67)), (168, 45, None), (174, None, (57, 61, 64, 67)), (177, None, (57, 61, 64, 67))):
        if b: o.p("wiolonczele_p", f, [b, b + 12], 6, -3, sala=0.2); o.p("bas", f, b - 12, 5, -7); o.p("fagot", f, b, 3, -12)
        if a: o.p("pizz", f, a, 3, -5, sala=0.25); o.g("klawesyn", f, [n + 12 for n in a], 2.5, -7, 112, 0.25, 0.2); o.g("bandoneon", f, a, 3, -10, 110, -0.35, 0.25)
    for f in (138, 139.5, 141, 144, 150, 153, 162, 163.5, 165, 168, 174, 175.5, 177, 178.5): o.g("kast", f, 72, 2, -11 - 3 * (f % 6 != 0), 112, 0.45, 0.2)
    for i, n in enumerate(SMIECH): o.g("klawesyn", 146 + 2 * i, n, 3, -3, 114, 0.35, 0.3); o.p("pizz", 146 + 2 * i, n, 2, -13, pan=0.35, sala=0.3, los=0)  # klawesyn powtarza jej śmiech
    o.g("bandoneon", 156, [55, 58, 62, 67], 11, -10, 112, -0.35, 0.3, atak=0.03); o.g("bandoneon", 168, [57, 61, 64, 67], 11, -9, 114, -0.35, 0.3, atak=0.03); o.smyczki(156, [43, 55, 62, 67], 12, -17); o.smyczki(168, [45, 57, 61, 67], 12, -15)
    V = [(156, 86, 8), (164, 84, 2), (166, 82, 2), (168, 81, 6), (174, 79, 3), (177, 76, 3)]; o.linia("solo", V, -8, sala=0.4, sila=1.0, pan=0.15); o.linia("skrzypce", [(f, n - 12, d) for f, n, d in V], -13, sala=0.35, pan=-0.2)
    o.nagranie(SUS + "cresc_1.5s.wav", 180, -14, koniec=True)


def tytul2(W):  # plansza jak w odcinku 1, ale klawesyn już się w nią wplątał
    o = Odcinek(180, 217, 0.06, 1.7, klej=0.7, naz="180 tytul", db=-1, blask=(4, 6, 0.8)); W.append(o)
    o.huk(180, -1); o.shamisen(180, [38, 50, 57, 62], 10, -2, 0.25); o.nagranie(C + "Claves/Claves1_Hit_v3_rr1_Mid.wav", 180, -7, 0.2, 0.5, tempo=0.8); o.g("klawesyn", 180, [62, 69, 74, 77], 10, -5, 118, 0.3, 0.3)
    o.wlej(bebenek(), 192, -4, -0.2, 0.4, "perkusja"); o.taiko(192, 0.85, -6, z=4)
    for f, n in ((192, 69), (195, 70), (198, 69), (200, 65), (202, 64)): o.shamisen(f, n, 4, -4, 0.22); o.g("klawesyn", f + 1, n + 12, 2, -8, 112, 0.4, 0.3)
    for f, r, d in ((186, "maly", -9), (198, "sredni", -7), (201, "maly", -7), (202.5, "maly", -7)): o.taiko(f, 0.8, d, r, 0.3, z=int(f))
    o.taiko(204, 1, -2, z=5); o.shamisen(204, [38, 50, 57, 62], 9, -2, 0.25); o.g("klawesyn", 204, [57, 62, 65, 69], 8, -6, 116, 0.3, 0.3); o.wlej(bebenek(300), 204, -6, -0.2, 0.4, "perkusja")
    for f in (210, 213): o.taiko(f, 0.9, -5, z=int(f)); o.taiko(f, 0.9, -6, "maly", 0.3)


def goryl2(W):  # galop goryla; w 234 piąta nuta, a w 240 wszystko urwane, bo piłka siedzi w jednej rękawicy
    o = Odcinek(216, 240.1, 0.004, 1.2, klej=0.62, naz="216 goryl", db=2, blask=(3, 7, 0.9)); W.append(o); o.taiko(216, 1, -2, z=1); o.zestaw_perk(216, "c")
    for f, b in ((216, 38), (222, 41), (228, 43), (231, 45)):
        k = 6 if f < 228 else 3; o.zestaw_perk(f, "s"); o.p("bas", f, b - 12, k - 0.4, -2); o.blacha(f, [b, b + 12, b + 19], k - 1, -6, krotko=True); o.git(f, moc(b), 2.8); o.taiko(f, 0.9, -5, z=f)
        if k == 6: o.zestaw_perk(f + 3, "wS"); o.zestaw_perk(f + 4.5, "S"); [o.git(f + 3 + 1.5 * i, moc(b)[:2], 1.3, tlum=True) for i in (0, 1)]
        else: o.zestaw_perk(f + 1.5, "Sw")
    spiew(o, [(216, 69, 6), (222, 74, 6), (228, 76, 3), (231, 77, 3), (234, 81, 6.2)], -1, -8); o.huk(234, 1, 38, True); tutti(o, 234, 6.2, 38, (62, 65, 69), 0, 6.2)
    for i in range(4): o.zestaw_perk(235.5 + 1.5 * i, "S")


def zlapany(W):  # zip w 247; goryl huśta się w rytm trytonu, klawesyn się uśmiecha
    o = Odcinek(246.6, 264.2, 0.02, 1.0, naz="247 kokon"); W.append(o)
    o.p("tuba_s", 247.5, 41, 5, -5, 1.0, sala=0.2, los=0, ton=lambda t: -2600 * t); o.p("fagot", 247.5, 53, 5, -11, sala=0.15, los=0, ton=lambda t: -2600 * t)
    for f, b, a in ((252, 38, (62, 65)), (258, 44, (62, 65))): o.p("wiolonczele_p", f, b, 5, -6, sala=0.2); o.p("pizz", f + 3, a, 2, -10, sala=0.25)
    for f, n in ((261, 80), (262.5, 81)): o.g("klawesyn", f, n, 2, -5, 104, 0.35, 0.3)


def golab2(W):  # chłodny rytm gołębia z odcinka 1: kroki w 264 i 270, złoto z notatnika w 274, a w 284 zip ucina wszystko w pół słowa
    o = Odcinek(264, 284.15, 0.003, 0.9, klej=0.7, naz="264 golab", db=2, blask=(2, 5, 0.4)); W.append(o)
    for f, n, d in ((264, 38, 5), (270, 41, 5), (276, 43, 2.6), (279, 44, 2.6), (282, 45, 3)): o.p("bas", f, n - 12, d, -4, 1.0); o.p("tuba_s", f, n, min(d, 4), -4, sala=0.08, los=0); o.p("fagot", f, n + 12, 2.6, -13)
    for f in (264, 273, 276): o.zestaw_perk(f, "s", 0)
    for f in (270, 282): o.g("elektro", f, 39, 4, -5, 122, 0, 0.12); o.u("rimshot", f, 0.9, -8, 0, 0.1); o.nagranie(C + "Slapstick/slapstick_rr1.wav", f, -14, 0, 0.1)
    for i in range(7): o.u("hat", 264 + 3 * i, 0.8, -15 - 4 * (i % 2), 0.3, 0.03)
    for f, a in ((267, (62, 65, 69)), (273, (65, 69, 72))): o.p("trabki_s", f, a, 2.5, -10, pan=0.25, sala=0.12)
    o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 274, -9, 0.2, 0.4); o.chor(274, [62, 69, 76], 10.5, -12, 110, 0.03)
    for i in range(12): o.p("harfa", 274 + 0.75 * i, T[i % 4] + 12 * (i // 4), 8, -9, pan=-0.5 + 0.09 * i, sala=0.4); o.g("celesta", 274 + 0.75 * i, T[i % 4] + 12 + 12 * min(1, i // 4), 6, -14, 104, 0.5 - 0.09 * i, 0.5)


def fiolet_wstep(W):  # przypomnienie techniki z odcinka 1: czerwień z lewej na koto, błękit z prawej na szkle, w 318 razem, w 324 cisza
    o = Odcinek(300, 324.15, 0.004, 2.6, naz="300 fiolet", db=1, blask=(3, 6, 0.6)); W.append(o)
    for n, v in ((38, -11), (45, -14)): o.p("wiolonczele", 300, n, 25, v, sala=0.4, szybko=0.2, wyl=0.3)
    o.g("kontrabas", 300, 26, 25, -9, 92, atak=0.2, sala=0.3); o.chor(300, [50, 57], 24, -14, 94, 0.3, 0.7, oo=True); o.p("tremolo", 312, [81, 88], 12.5, -17, sala=0.5, szybko=0.15)
    for i in range(6): o.p("dan", 302 + 1.5 * i, (57, 62, 69, 74, 69, 62)[i], 9, -6 - (i > 3) * 4, 0.7, -0.6, 0.45)
    for i in range(4): n = (76, 77, 88, 89)[i]; o.p("glock", 313 + 1.25 * i, n, 9, -9, pan=0.6, sala=0.6); o.g("celesta", 313 + 1.25 * i, n, 8, -7, 100, 0.6, 0.5); o.p("harfa", 313 + 1.25 * i, n, 8, -11, pan=0.5, sala=0.5)
    for i in range(8): n = T[i % 4]; pan = 0.7 * (-1) ** i; o.p("dan", 318 + 0.75 * i, n - 12 + 12 * (i // 4), 6, -8 + 0.5 * i, 0.8, -pan, 0.4, los=0); o.g("celesta", 318 + 0.75 * i, n + 12, 6, -8 + 0.5 * i, 108, pan, 0.45)
    for i in range(12): o.p("harfa", 316.6 + 0.12 * i, (50, 57, 62, 64, 65, 69, 74, 76, 77, 81, 86, 88)[i], 9, -12, pan=-0.6 + 0.1 * i, sala=0.5, los=0)
    o.taiko(318, 0.8, -5, z=3, sala=0.5); o.chor(318, [50, 57, 62, 65, 69, 76], 6.5, -10, 118, 0.06, 0.6); o.smyczki(318, [38, 50, 57, 65, 69, 76, 77], 6.5, -12, 0.5, 0.06); o.nagranie(SUS + "cresc_1.5s.wav", 324, -8, koniec=True)


def fiolet2(W):  # wdech i Fiolet: cały skład, temat co 4,5 klatki; w 354 zamiast piątej nuty „ting” w oku
    o = Odcinek(336, 354.15, 0.004, 1.6, klej=0.56, naz="336 fiolet2", db=2.5, blask=(3, 7, 1.0)); W.append(o); o.huk(336, 1, 38, True); o.nagranie(TAL + "clash/crash_hit_fff_loose.wav", 336, -11, 0, 0.1, koniec=True, wspak=True, dl=0.12)
    for f, d, b, a in ((336, 9, 38, (62, 65, 69)), (345, 4.5, 34, (62, 65, 70)), (349.5, 4.6, 36, (64, 67, 72))): tutti(o, f, d, b, a, 0, d)
    spiew(o, [(336, 69, 4.5), (340.5, 74, 4.5), (345, 76, 4.5), (349.5, 77, 4.6)], 0); o.g("organy", 336, [50, 57, 62, 69], 9, -12, 112, sala=0.3)
    for i in range(12): o.zestaw_perk(336 + 1.5 * i, "s" if i % 3 == 0 else "S")
    for f, co in ((336, "x"), (340.5, "w"), (345, "cw"), (349.5, "cw"), (351, "3"), (352.5, "4")): o.zestaw_perk(f, co)
    for f in (345, 349.5): o.taiko(f, 1, -3, z=int(f))
    for i in range(12): o.p("skrzypce_s", 336 + 1.5 * i, (74, 77, 81, 86)[i % 4] + (0, 0, 2)[i // 4 % 3], 1.5, -13, pan=-0.4, sala=0.25, los=0)


def druty(W):  # druty stukają co 2 klatki, a melodia wspina się ściegiem raz w górę, raz w dół; w 384 D-dur i przesłodzone smyczki
    o = Odcinek(354.5, 408.2, 0.015, 1.8, klej=0.75, naz="354 druty", db=-1, blask=(3, 6, 0.5)); W.append(o)
    for i, n in enumerate((62, 65, 69, 74, 77, 81, 86, 89)): o.p("harfa", 355.2 + 0.55 * i, n, 8, -12, pan=-0.4 + 0.1 * i, sala=0.45, los=0)
    for i, n in enumerate((62, 65, 64, 67, 65, 69, 67, 70, 69, 73, 74, 76)):
        f, v = 360 + 2 * i, rosnie(i, 0, 11, -5, 1); o.g("klawesyn", f, [n, n + 12], 2, -7 + v, 116, 0.25, 0.15); o.p("pizz", f, n, 2, -6 + v, pan=-0.2, sala=0.18, los=0); o.g("ksylofon", f, n + 12, 2, -13 + v, 110, 0, 0.12)
        if i > 5: o.p("skrzypce_s", f, n + 12, 2, -12 + v, pan=-0.3, sala=0.2, los=0); o.p("flet_s", f, n + 12, 2, -14 + v, pan=0.3, sala=0.2, los=0)
    for f, b, a in ((360, 38, (57, 62, 65)), (372, 43, (58, 62, 67))): o.p("wiolonczele_p", f, [b, b + 12], 5, -3 if f == 360 else -2, sala=0.18); o.p("fagot", f, b, 4, -10); o.p("pizz", f + 6, a if f == 360 else (57, 61, 64, 67), 3, -5, sala=0.2); o.g("bandoneon", f + 6, a if f == 360 else (57, 61, 64, 67), 4, -13, 110, -0.35, 0.2)
    for i in range(8): o.kotly(372 + 1.5 * i, 45, 0.6, rosnie(i, 0, 7, -19, -9), 0.3)
    o.nagranie(SUS + "cresc_1.5s.wav", 384, -9, koniec=True); o.blacha(381, [45, 57, 61, 67], 2, -5, krotko=True); o.smyczki(381, [57, 61, 67, 73], 2, -9); o.zestaw_perk(381, "w", -2); o.kotly(381, 45, 1, -6, 0.4)
    o.taiko(384, 1, -4, z=2); o.kotly(384, 38, 1, -4); o.zestaw_perk(384, "sc", -1); o.blacha(384, [38, 50, 57, 62, 66, 69], 5, -6); o.chor(384, [62, 66, 69, 74], 6, -10, 120, 0.015); o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 384, -9, 0.3, 0.4); o.g("klawesyn", 384, [62, 66, 69, 74, 78], 6, -10, 118, 0.25, 0.25)
    for i in range(14): o.p("harfa", 384 + 0.3 * i, (50, 54, 57, 62, 66, 69, 74, 78, 81, 86, 90, 93, 98, 102)[i] - (12 if i > 11 else 0), 12, -10, pan=-0.6 + 0.09 * i, sala=0.45, los=0)
    for f, b, a in ((384, 38, (50, 57, 62, 66, 69)), (390, 35, (47, 54, 59, 62, 66)), (396, 43, (50, 55, 59, 62, 67)), (402, 45, (49, 55, 57, 61, 64))): o.smyczki(f, list(a), 6.2, -11, 0.4, 0.06); o.p("wiolonczele_p", f, b, 5, -6, sala=0.2); o.p("pizz", f + 3, [n + 12 for n in a[1:4]], 2, -11, sala=0.25); o.g("bandoneon", f + 3, [n + 12 for n in a[1:4]], 2.4, -17, 104, -0.35, 0.2)
    V = [(384, 78, 6), (390, 81, 6), (396, 86, 7), (403, 85, 5)]; o.linia("solo", V, -8, sala=0.45, sila=1.0, pan=0.1); o.linia("skrzypce", V, -10, sala=0.45, pan=-0.15); o.linia("skrzypce", [(f, n - 9 if n in (78, 86) else n - 8, d) for f, n, d in V], -14, sala=0.4, pan=0.3)


def gaan(W):  # 408: kotkowi zapada się świat, klawesyn cichutko się z niego śmieje; w 420 zip
    o = Odcinek(408, 432, 0.35, 2.0, naz="408 gaan"); W.append(o)
    o.p("steinway", 408, [26, 27, 38, 39], 13, -5, 1.0, sala=0.5); o.nagranie(C + "Gong 1/gong_mf.wav", 408, -9, dl=1.0, wyl=0.6); o.p("wiolonczele", 408, [38, 39], 8, -13, sala=0.5); o.taiko(408, 0.8, -7, z=1, sala=0.5)
    for i, n in enumerate(SMIECH): o.g("klawesyn", 411 + 2 * i, n, 2, -8, 102, 0.35, 0.35)
    o.p("tuba_s", 420.5, 39, 5, -6, 1.0, sala=0.2, los=0, ton=lambda t: -2600 * t); o.p("fagot", 420.5, 51, 5, -12, sala=0.15, los=0, ton=lambda t: -2600 * t)


def sam(W):  # wiatr, pianino i maleńki bohater; podmuch w 468 to lustro klatki 288 z odcinka 1: shamisen, a pod nim ciepłe smyczki
    o = Odcinek(432, 504.3, 0.02, 2.6, naz="432 sam", blask=(2, 5, 0)); W.append(o)
    for i, f in enumerate((438, 444, 450, 456)): o.p("steinway", f, T[i], 22, -10, 0.45, 0.1, 0.55, los=0.25, wyl=0.3)
    o.p("steinway", 438, [38, 45], 28, -19, 0.2, -0.1, 0.55, wyl=0.4); o.p("steinway", 450, [34, 41, 50], 18, -19, 0.2, -0.1, 0.55, wyl=0.4); o.smyczki(450, [46, 53, 62], 18, -24, 0.6, 0.2)
    o.taiko(468, 1, -4, z=2); o.taiko(468, 1, -7, "sredni"); o.nagranie(SUS + "hit_f1.wav", 468, -15, dl=0.8, wyl=0.5)
    for i, n in enumerate((62, 62, 69, 70, 69, 65, 64, 62, 62, 65, 69, 74)): o.shamisen(468 + 3 * i, n if i % 2 or i > 7 else [n - 12, n], 4, (-5 if i < 2 else -9) + 0.25 * max(0, i - 6))
    for f, a, m in ((468, (34, 46, 53, 62, 69), -14), (480, (36, 48, 55, 64, 67), -12), (492, (38, 50, 57, 65, 69), -10)):
        o.smyczki(f, list(a), 12.3, m, 0.5, 0.10); [o.p("steinway", f + 1.5 * i, n, 11, -15, 0.45, -0.1, 0.45, wyl=0.3) for i, n in enumerate(a)]; o.p("wiolonczele_p", f, a[0] if a[0] > 35 else a[1], 6, -9, sala=0.3)
    V = [(468, 81, 12), (480, 79, 6), (486, 76, 6), (492, 77, 6), (498, 81, 6)]; o.linia("solo", V, -12, sala=0.55, sila=0.7); o.linia("skrzypce", V, -15, sala=0.5, pan=0.15, szybko=0.1); o.linia("rogi", [(480, 55, 12), (492, 57, 6), (498, 62, 6)], -14, sala=0.5, pan=0.3)
    for i, f in enumerate((480, 492, 498, 501, 502.5)): o.taiko(f, 0.7, -10 + i, "sredni" if i % 2 else "duzy", z=i)
    o.nagranie(SUS + "cresc_1.5s.wav", 504, -13, koniec=True)


def moc2(W):  # KICK POWER 2: dwa suche pizzicata, klawesyn śmieje się razem z nią; w 530–536 temat pod maleńkimi nóżkami, a zamiast piątej nuty „pof”
    o = Odcinek(504.5, 541, 0.06, 0.55, naz="504 moc 2"); W.append(o)
    for f, b in ((506, 38), (512, 44)): o.p("wiolonczele_p", f, [b, b + 12], 5, -4, sala=0.15); o.p("fagot", f, b + 12, 3, -11, sala=0.12)
    for f, n in zip((518, 520, 523, 526), SMIECH): o.g("klawesyn", f, n, 2, -5, 114, 0.35, 0.2); o.p("pizz", f, n - 12, 2, -8, pan=0.3, sala=0.18, los=0)
    for i in range(4): o.p("pizz", 530 + 2 * i, [T[i], T[i] + 12], 2, -4, pan=-0.2 + 0.12 * i, sala=0.18, los=0); o.g("ksylofon", 530 + 2 * i, T[i] + 12, 2, -14, 100, 0, 0.12)


def motylek(W):  # A D E… i ciche „ting” F w 570: motylek zna temat. Piątą nutę zagra dopiero jego machnięcie
    o = Odcinek(557.5, 585.7, 0.15, 3.0, naz="558 motylek", db=-5); W.append(o)
    for f, n, v in ((558, 81, 0), (562, 86, 0), (566, 88, 1), (570, 89, 3)): o.g("szkatulka", f, n, 14, -9 + v, 100, 0.1, 0.6); o.g("celesta", f, n, 10, -13 + v, 92, -0.1, 0.6); o.p("harfa", f, n - 12, 12, -13 + v, pan=0.1, sala=0.6, los=0)
    o.nagranie(C + "Finger Cymbals/Fing_Cymb.wav", 570, -13, 0.1, 0.6, dl=0.5, wyl=0.3); o.p("harfa", 571, [58, 65, 69], 14, -20, sala=0.6)
    for i, n in enumerate((77, 81, 82, 86, 88)): o.p("harfa", 580 + 0.8 * i, n, 5, -19, pan=-0.2 + 0.1 * i, sala=0.6, los=0)


# Licznik siły: przy każdym podwojeniu jeden stopień wyżej. Pierwsze cztery stopnie to temat (A D E F), ostatni to C#, które musi się rozwiązać
STOPNIE = (57, 62, 64, 65, 67, 69, 70, 72, 74, 76, 77, 79, 81, 82, 84, 86, 88, 89, 91, 93, 94, 96, 97)
LAN = [(636, 648, 34, (58, 62, 65)), (648, 654, 36, (60, 64, 67)), (654, 672, 38, (57, 62, 65)), (672, 684, 34, (58, 62, 65)), (684, 690, 36, (60, 64, 67)), (690, 696, 43, (58, 62, 67)), (696, 702, 36, (60, 64, 67)), (702, 711, 34, (62, 65, 69, 74)), (711, 720, 36, (64, 67, 72, 76)), (720, 726, 38, (62, 65, 69)), (726, 732, 34, (62, 65, 70)), (732, 738, 36, (64, 67, 72)), (738, 744.2, 33, (61, 64, 69))]


def lancuch(W):  # jedna nuta → wszystko: 592 machnięcie, 612 szron, 624 apsik, 636 łąka, 654 domino, 672 fala, 690 wulkan, 702 planeta, 720 ściana skrzydeł
    o = Odcinek(588, 744.15, 0.004, 2.3, klej=0.62, naz="592 lancuch", db=1, blask=(3, 6, 0.6)); W.append(o); v = lambda f: rosnie(f, 600, 738, -7, 0)

    def ost(kto, a, b, okt, db, krok=3.0, kolej=(0, 1, 2, 3), prze=0.0, **k):  # temat w kółko
        for i in range(int(round((b - a) / krok))): f = a + krok * i; o.p(kto, f + prze, T[kolej[int(round((f - 600) / krok)) % 4]] + okt, k.get("dl", krok * 0.95), db + v(f) - 2 * (i % 2), pan=k.get("pan", 0), sala=k.get("sala", 0.25), los=0)

    for i, (f, _) in enumerate(S.LICZNIK):
        n = STOPNIE[i]; o.p("harfa", f, [n, n + 12] if n < 84 else n, 14, -7 if i < 4 else -11, sala=0.5, los=0); o.g("szkatulka", f, n + (24 if i < 9 else 12 if i < 14 else 0), 10, -11 if i < 4 else -14, 104, 0, 0.55); o.p("glock", f, n + (24 if i < 8 else 12 if i < 13 else 0), 9, -17 if i < 4 else -13, sala=0.5, los=0)
        if i > 3: o.p("steinway", f, [n, n + 12] if n < 90 else n, 6, -15 + 0.35 * i, min(1, 0.4 + 0.03 * i), 0.1, 0.25)
        if i > 6: o.p("pizz", f, n if n < 88 else n - 12, 3, -13 + 0.3 * i, sala=0.25, los=0); o.g("marimba", f, n - 12 if n < 90 else n - 24, 4, -13, 112, -0.2, 0.2)
        if i > 9: o.p("trabki_s", f, n if n < 82 else n - 12, 3, -20 + 0.5 * i, sala=0.25, los=0)
    ost("harfa", 600, 636, 0, -9, 6, dl=10, sala=0.5); ost("pizz", 612, 636, 0, -8, 6, prze=3, sala=0.35); o.g("celesta", 624, 89, 8, -15, 96, 0.2, 0.5)
    for i, n in enumerate((74, 76, 77, 79, 81, 82, 84, 86, 88, 89, 91, 93)): o.p("flet_s", 630 + 0.5 * i, n, 0.9, -15 + 0.4 * i, pan=-0.3 + 0.05 * i, sala=0.35, los=0); o.p("harfa", 630 + 0.5 * i, n, 5, -15 + 0.4 * i, pan=0.3 - 0.05 * i, sala=0.4, los=0)  # kichnięcie leci przez śnieg
    ost("skrzypce_s", 636, 702, 0, -9, pan=-0.35); ost("harfa", 636, 702, 12, -13, dl=6, pan=0.3, sala=0.4); ost("altowki_s", 642, 702, -12, -9, kolej=(3, 2, 1, 0), pan=0.4); ost("skrzypce_s", 660, 702, 12, -9, pan=0.15)
    o.linia("flet", [(636, 81, 6), (642, 86, 3), (645, 88, 3), (648, 89, 3), (651, 91, 3), (654, 93, 6)], -9, sala=0.45); o.g("oboj", 648, 77, 6, -14, 100, 0.3, 0.35); o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 636, -15, 0.3, 0.4)
    for a, b, bas, ak in LAN:
        if a >= 720: tutti(o, a, b - a, bas, ak, 0, 3.0); o.taiko(a, 1, -3, z=a); continue
        d = b - a; o.smyczki(a, [bas + 12, *ak] if a >= 654 else list(ak), d + 0.3, -13 + v(a) if a != 702 else -13, 0.4, 0.08)
        if a in (702, 711): continue
        if a >= 648: [o.p("wiolonczele_s", a + 3 * i, [bas + 12 if bas < 36 else bas, bas + 12], 2.6, -8 + v(a) - 2 * (i % 2), pan=-0.1, sala=0.2, los=0) for i in range(int(d // 3))]
        if a >= 672: o.p("bas", a, bas if bas < 41 else bas - 12, d, -5); o.kotly(a, bas + 12 if bas < 36 else bas, 0.9, -7)
    for i, f in enumerate((654, 656, 658, 660, 662, 664, 666, 668, 669.3, 670.6)): o.taiko(f, 0.6 + 0.04 * i, -10 + 0.7 * i, "sredni" if f in (654, 658, 662, 666) else "maly", -0.6 + 0.12 * i, z=i)  # kamienne domino z lewej w prawo
    o.linia("rogi", [(660, 57, 3), (663, 62, 3), (666, 64, 3), (669, 65, 3), (672, 69, 6), (678, 65, 6), (684, 67, 6)], -7, sala=0.35, pan=0.3); o.linia("puzony", [(672, 53, 12), (684, 55, 6)], -11, sala=0.3)
    o.nagranie(SUS + "cresc_1.5s.wav", 672, -8, koniec=True); o.taiko(672, 1, -4, z=1); o.zestaw_perk(672, "sc", -2); o.nagranie(TAL + "susp/susp_hit_softmall_roll2_cresc.wav", 690, -9, koniec=True)
    o.linia("trabki", [(678, 69, 3), (681, 74, 3), (684, 76, 3), (687, 77, 3), (690, 82, 6), (696, 79, 6)], -8, sala=0.3); o.chor(684, [60, 64, 67], 6, -12, 116); o.chor(690, [62, 67, 70, 74], 6, -10, 122, 0.015); o.chor(696, [64, 67, 72, 76], 6, -10, 122, 0.015)
    o.huk(690, -2, 43); o.blacha(690, [43, 55, 62, 67], 6, -7); o.blacha(696, [36, 48, 55, 60], 6, -7)
    for f in (690, 693, 696, 699): o.git(f, moc(43 if f < 696 else 48), 2.8); o.zestaw_perk(f, "s" if f in (690, 696) else "w"); [o.zestaw_perk(f + 1.5 * j, "S") for j in (0, 1)]
    for i, f in enumerate((699, 700, 701)): o.zestaw_perk(f, "123"[i])
    # planeta: bas i bębny znikają, zostaje niebo
    o.chor(702, [62, 65, 69, 74, 77], 9, -10, 112, 0.05, 0.7); o.chor(711, [64, 67, 72, 76, 79], 9, -9, 118, 0.05, 0.7); o.p("skrzypce", 702, [86, 93], 9, -13, sala=0.5, szybko=0.08); o.p("skrzypce", 711, [88, 91], 9, -12, sala=0.5, szybko=0.08)
    for i in range(24): o.p("harfa", 702 + 0.75 * i, ((58, 65, 69, 74, 77, 81, 86, 89) if i < 12 else (60, 67, 72, 76, 79, 84, 88, 91))[i % 8], 6, -13, pan=0.6 * math.sin(i), sala=0.5, los=0)
    for f, a, m in ((706, [46, 53], -14), (711, [36, 48, 55, 60], -11), (717, [48, 55, 60, 64, 72], -7)): o.blacha(f, a, 3.2 if f == 717 else 6, m)
    for i, f in enumerate((711, 714, 717, 718, 719)): o.taiko(f, 0.8, -9 + i, "duzy" if i < 3 else "sredni", z=i)
    o.nagranie(SUS + "cresc_1.5s.wav", 720, -6, koniec=True)
    # ściana skrzydeł: cztery nuty na cały skład, a w miejscu piątej ona jeszcze się śmieje
    o.huk(720, 1, 38, True); spiew(o, [(720, 69, 6), (726, 74, 6), (732, 76, 6), (738, 77, 6.2)], 0); o.g("organy", 720, [50, 57, 62, 69, 74], 6, -12, 112, sala=0.3)
    for i in range(16): f = 720 + 1.5 * i; o.zestaw_perk(f, "s" if i % 4 == 0 else "S"); i % 4 == 2 and o.zestaw_perk(f, "w"); i % 4 == 0 and o.zestaw_perk(f, "c"); o.p("skrzypce_s", f, T[i % 4] + 12, 1.5, -11, pan=-0.4, sala=0.25, los=0); o.p("altowki_s", f, T[(3 - i) % 4], 1.5, -12, pan=0.4, sala=0.25, los=0)
    for i in range(10): o.u("werbel", 738 + 0.6 * i, rosnie(i, 0, 9, 0.6, 1), rosnie(i, 0, 9, -13, -6), 0.05, 0.15)
    o.nagranie(SUS + "cresc_1.5s.wav", 744, -7, koniec=True)


def oczy8(W):  # jej walc rozstraja się i więdnie; w 752 otwiera się jedno oko, w 754–761 po jednym „tik” na źrenicę
    o = Odcinek(744, 767.5, 0.08, 1.1, naz="744 oczy"); W.append(o)
    for i, (f, n) in enumerate(((744, 77), (747, 76), (750, 74))): w = lambda t, i=i: -35 * i - (200 + 350 * i) * t; o.g("klawesyn", f, n, 4, -4 - 2 * i, 110, 0.3, 0.2, ton=w); o.g("bandoneon", f, [57, 62, 65] if i else [50], 2.6, -14 - 2 * i, 104, -0.3, 0.2, ton=w); o.p("pizz", f, [57, 62, 65] if i else [50, 62], 2, -9 - 2 * i, sala=0.2, los=0, ton=w)
    o.p("pizz", 752, 86, 3, -8, sala=0.4, los=0); o.g("klawesyn", 752, 86, 3, -8, 104, 0, 0.4)
    for i, n in enumerate((74, 77, 80, 83, 86, 89, 92, 95)): o.p("harfa", 754 + i, n, 3, -11 - 0.6 * i, pan=0.5 * (-1) ** i, sala=0.35, los=0); o.g("ksylofon", 754 + i, n, 2, -13 - 0.6 * i, 110, 0.5 * (-1) ** i, 0.25)
    o.p("tremolo", 756, [86, 87], 11, -25, sala=0.5, szybko=0.15)


def oddech(W):  # olbrzym nad stadionem: dron i chór, w 774 otwierają się oczy na skrzydłach, w 780–783 spadają cztery znaki
    o = Odcinek(768, 791.5, 0.012, 3.0, klej=0.66, naz="768 oddech", blask=(3, 6, 0.6)); W.append(o)
    o.g("kontrabas", 768, 26, 24, -5, 112, atak=0.12, sala=0.4); o.taiko(768, 1, -2, z=3, sala=0.6); o.nagranie(C + "Gong 1/gong_fff.wav", 768, -13, dl=0.9, wyl=0.5); o.chor(768, [50, 57, 62], 13, -11, 108, 0.15, 0.7); o.blacha(768, [38, 45, 50], 11, -11, 0.7)
    for n, x in ((38, -10), (45, -12), (50, -14)): o.p("wiolonczele", 768, n, 24, x, sala=0.4, szybko=0.15)
    o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 774, -8, 0.2, 0.5); o.p("tremolo", 774, [81, 86, 88], 18, -13, sala=0.5, szybko=0.1)
    for i in range(10): o.p("harfa", 774 + 0.4 * i, (62, 65, 69, 74, 76, 77, 81, 86, 88, 89)[i], 12, -11, pan=-0.5 + 0.1 * i, sala=0.5, los=0)
    for i in range(4): o.taiko(780 + i, 0.75 + 0.08 * i, -7 + 1.6 * i, ("maly", "sredni", "sredni", "duzy")[i], (-0.5, 0.4, -0.2, 0)[i], z=i); o.shamisen(780 + i, [(62, 65, 69)[i]] if i < 3 else [38, 50, 57, 62], 5, -7 + i, 0.25)
    o.chor(780, [50, 57, 62, 65, 69, 74], 12, -8, 124, 0.08, 0.6); o.smyczki(780, [38, 50, 57, 62, 65, 69], 12, -11, 0.4, 0.1); o.blacha(783, [38, 45, 50, 57, 62], 9, -9)
    for i in range(14): f = 784 + 0.55 * i; o.u("werbel", f, rosnie(i, 0, 13, 0.4, 1), rosnie(i, 0, 13, -17, -6), 0.05, 0.15); o.p("skrzypce_s", f, (62, 64, 65, 69, 74, 76, 77, 81, 86, 88, 89, 93, 98, 100)[i] - 12 * (i > 11), 0.9, -10, pan=-0.3, sala=0.3, los=0)
    o.nagranie(SUS + "cresc_1.5s.wav", 791.6, -4, koniec=True)


STOS = [(816, 38, (57, 62, 65, 69)), (822, 34, (58, 62, 65, 70)), (828, 36, (60, 64, 67, 72)), (834, 41, (62, 65, 69, 74)), (840, 40, (60, 64, 67, 76)), (846, 34, (58, 62, 65, 77)), (852, 36, (60, 64, 67, 79)), (858, 38, (62, 65, 69, 81))]


def burza(W):  # najwięcej, ile się da. Od 816 osiem rękawic: na „HUSS!” zostają bas i bębny, a orkiestra odpowiada pół uderzenia później, za każdym razem stopień wyżej, aż do piątej nuty
    o = Odcinek(792, 864.1, 0.01, 1.9, klej=0.56, naz="792 burza", db=2.5, blask=(3, 7, 1.0)); W.append(o); o.huk(792, 3, 38, True); o.taiko(792, 1, 0, z=77); o.g("organy", 792, [38, 50, 57, 62, 65, 69, 74], 11, -9, 118, sala=0.35)
    for f, d, b, a in ((792, 12, 38, (62, 65, 69)), (804, 6, 34, (62, 65, 70)), (810, 6, 36, (64, 67, 72))): tutti(o, f, d, b, a, 0.5, 3.0)
    spiew(o, [(792, 69, 6), (798, 74, 6), (804, 76, 6), (810, 77, 6)], 1)
    for i in range(16): f = 792 + 1.5 * i; o.zestaw_perk(f, "s" if i % 4 == 0 else "S"); i % 4 == 2 and o.zestaw_perk(f, "w"); o.p("skrzypce_s", f, (74, 77, 81, 86, 81, 77)[i % 6] + (0 if i < 8 else 2), 1.5, -11, pan=-0.4, sala=0.25, los=0)
    for f, co in ((792, "x"), (804, "c"), (810, "c"), (813, "1"), (814.5, "2")): o.zestaw_perk(f, co)
    for f in (798, 804, 810): o.taiko(f, 1, -3, z=f)
    for i, (f, b, a) in enumerate(STOS):
        o.taiko(f, 1, -1, z=f); o.zestaw_perk(f, "s" + "cx"[i % 2]); o.kotly(f, b + 12 if b < 36 else b, 1, -4); o.p("bas", f, b if b < 41 else b - 12, 5.6, -1); o.git(f, moc(b), 2.6)
        g = f + 3; o.git(g, moc(b), 2.7); o.blacha(g, [b, b + 12, b + 19, a[0]], 2.8, -5, krotko=True); o.smyczki(g, [b + 12, *a], 2.9, -8); o.chor(g, list(a), 2.9, -7, 126, 0.008); o.zestaw_perk(g, "w"); o.g("klawesyn", g, [n + 12 for n in a], 2.6, -11, 120, 0.3, 0.2); o.zestaw_perk(f + 1.5, "S"); o.zestaw_perk(f + 4.5, "S")
        o.lead([(g, a[3], 2.8, 0)], -6); o.p("trabki", g, a[3], 2.8, -5, sala=0.3); o.p("skrzypce", g, [a[3], a[3] + 12], 2.8, -6, sala=0.35)
        for j in range(2): o.p("skrzypce_s", f + 1.5 * j, a[j + 1] + 12, 1.5, -12, pan=-0.4, sala=0.25, los=0)


def siec(W):  # sieć naciąga się jak guma: wszystko sunie w górę i w 876 staje
    o = Odcinek(864, 876.1, 0.004, 1.5, klej=0.6, naz="864 siec", db=1, blask=(3, 7, 0.8)); W.append(o); o.huk(864, -2, 45); w = lambda t: 1000 * min(1, t / 0.4) ** 1.6; w2 = lambda t: 0.5 * w(t)
    for n, pan in ((57, -0.4), (61, 0.4), (64, -0.2), (69, 0.2)): o.p("tremolo", 864, n + 12, 12.6, -10, pan=pan, sala=0.3, szybko=0.02, ton=w); o.g("smyczki", 864, n, 12.6, -8, 122, pan, 0.3, atak=0.01, ton=w)
    o.g("chor", 864, [57, 64, 69], 12.6, -7, 122, 0, 0.4, ton=w); o.p("puzony", 864, [45, 52], 12.6, -8, sala=0.3, ton=w2); o.p("tuba", 864, 33, 12.6, -8, sala=0.25, ton=w2)
    for i in range(20): f = 864 + 0.6 * i; o.u("werbel", f, rosnie(i, 0, 19, 0.35, 1), rosnie(i, 0, 19, -18, -8), 0.05, 0.12); i % 2 == 0 and o.kotly(f, 45 + 0.35 * i, 0.7, rosnie(i, 0, 19, -14, -7), 0.25)


def gol2(W):  # ten sam gol co w odcinku 1 (piąta nuta trafia w 912), ale teraz klawesyn pajęczycy gra razem z orkiestrą; 912–930 kręci się coraz szybciej, 930 bęc
    o = Odcinek(888, 949, 0.12, 2.3, klej=0.6, naz="888 gol", db=1.5, blask=(4, 8, 1.0)); W.append(o); o.huk(888, 1, 34, True); o.g("organy", 888, [46, 53, 58, 65, 70], 11, -12, 114, sala=0.35)
    for f, d, b, a in ((888, 12, 34, (58, 62, 65, 69)), (900, 12, 36, (60, 64, 67, 72)), (912, 12, 38, (62, 65, 69, 74))): tutti(o, f, d, b, a, 0, 6.0); o.shamisen(f, [b + 12, b + 19, a[2]], 8, -6, 0.25)
    spiew(o, [(888, 69, 6), (894, 74, 6), (900, 76, 6), (906, 77, 6), (912, 81, 12)], 0); o.linia("rogi", [(888, 62, 3), (891, 65, 3), (894, 70, 6), (900, 67, 3), (903, 72, 3), (906, 76, 6), (912, 77, 6), (918, 74, 6)], -8, sala=0.35, pan=0.35)
    for i in range(16): f = 888 + 1.5 * i; a = (58, 62, 65, 69) if f < 900 else (60, 64, 67, 72); o.g("klawesyn", f, a[(0, 2, 1, 3)[i % 4]] + 12, 2, -11, 118, 0.4, 0.2); o.p("skrzypce_s", f, a[i % 4] + 12, 1.5, -13, pan=-0.4, sala=0.3, los=0)
    for f, co in ((888, "sc"), (891, "S"), (894, "w"), (897, "S"), (898.5, "S"), (900, "sc"), (903, "S"), (906, "w"), (909, "w1"), (910.5, "w2"), (912, "scx"), (915, "S"), (918, "w"), (921, "S"), (922.5, "w3")): o.zestaw_perk(f, co)
    for f in (900, 912): o.taiko(f, 1, -3, z=f)
    o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 912, -12, 0.3, 0.4)
    f, i = 913.0, 0
    while f < 929.4: k = rosnie(f, 913, 929, 0, 1); n = (81, 82, 84, 82, 81, 80)[i % 6] + int(7 * k); o.p("flet_s", f, n, 1.2, -13 + 3 * k, pan=0.6 * math.sin(i * 0.8), sala=0.25, los=0); o.g("klawesyn", f, n, 1.5, -13 + 4 * k, 114, -0.6 * math.sin(i * 0.8), 0.2); o.p("skrzypce_s", f, n, 1.2, -13 + 4 * k, sala=0.25, los=0); i += 1; f += 1.5 - 0.95 * k  # nitka owija się coraz szybciej
    o.kotly(924, 45, 0.7, -9); [o.kotly(924 + 0.75 * i, 45, 0.6, -14 + 0.8 * i, 0.3) for i in range(8)]
    o.taiko(930, 1, -3, z=9); o.p("tuba_s", 930, 26 + 12, 5, -4, sala=0.2, los=0); o.p("steinway", 930, [26, 27, 38], 8, -10, 1.0, sala=0.3); o.p("fagot", 930, 38, 4, -9)
    for i, n in enumerate((81, 86, 88, 93)): o.g("celesta", 936 + 0.6 * i, n, 8, -9, 110, -0.2 + 0.1 * i, 0.5); o.p("harfa", 936 + 0.6 * i, n, 8, -12, sala=0.5, los=0)
    for f, n in ((942, 69), (943.5, 74), (945, 76), (946.5, 77)): o.p("pizz", f, [n, n + 12], 2, -8, sala=0.25, los=0); o.g("ksylofon", f, n + 12, 2, -16, 104, 0, 0.2)


def tata2(W):  # motyle niosą kapsułę (temat od góry w dół), w 972 dostojny róg, w 984 pęka, w 996 F-dur od samego dołu z piątą nutą; w 1014 maleńka koronacja
    o = Odcinek(948, 1045, 0.05, 2.9, klej=0.8, naz="948 tata", db=-4, blask=(3, 7, 0.3)); W.append(o)
    AK = [(948, 12, (41, 48, 57, 60)), (960, 12, (34, 46, 53, 62)), (972, 12, (38, 45, 53, 57)), (984, 6, (34, 46, 53, 62)), (990, 6, (36, 48, 55, 64)), (996, 12, (29, 41, 48, 57)), (1008, 6, (34, 46, 53, 58)), (1014, 6, (41, 48, 57, 60)), (1020, 6, (34, 46, 53, 62)), (1026, 6, (36, 48, 55, 60)), (1032, 6, (38, 45, 53, 57)), (1038, 6, (43, 47, 55, 59))]
    for f, d, a in AK:
        m = f >= 996
        for i, n in enumerate(a): o.p("harfa", f + (1.4 if d > 6 else 1.0) * i, [n, n + 12] if n > 40 else n, d + 6, -13, pan=-0.3 + 0.2 * i, sala=0.45, los=0.1); o.p("steinway", f + (1.4 if d > 6 else 1.0) * i, n, d + 5, -11 if m else -17, 0.7 if m else 0.3, -0.1, 0.4, wyl=0.35, los=0.2)
        if d > 6: [o.p("harfa", f + 6 + 1.4 * i, n + 12, 8, -15, pan=0.3 - 0.2 * i, sala=0.45, los=0.1) for i, n in enumerate((a[2], a[3], a[2] + 12, a[3] + 12))]
    for f, n, d in ((948, 89, 6), (954, 88, 6), (960, 86, 6), (966, 81, 6)): o.p("flet", f, n, d + 1, -10, sala=0.55, wyl=0.25); o.g("celesta", f, n, 8, -14, 96, 0.2, 0.5); o.g("szkatulka", f, n, 8, -16, 96, -0.2, 0.5)
    o.chor(963, [65, 69, 72], 9, -17, 104, 0.3, 0.7, oo=True); o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 964, -14, 0.3, 0.5)
    o.linia("rogi", [(972, 57, 4), (976, 62, 4), (980, 64, 4), (984, 65, 6), (990, 67, 6)], -5, sala=0.5, pan=0.2); o.linia("wiolonczele", [(972, 45, 4), (976, 50, 4), (980, 52, 4), (984, 53, 6), (990, 55, 6)], -9, sala=0.45, pan=-0.3); o.kotly(972, 38, 0.6, -13)
    V = [(984, 77, 6), (990, 79, 6), (996, 81, 9), (1005, 84, 3), (1008, 82, 3), (1011, 81, 3), (1014, 81, 6), (1020, 77, 6), (1026, 76, 6), (1032, 77, 6), (1038, 79, 7)]
    o.linia("skrzypce", V, -5, sala=0.5, pan=0.12, szybko=0.08); o.linia("skrzypce", [(f, n + 12, d) for f, n, d in V if 990 <= f < 1014], -9, sala=0.5, pan=-0.2, szybko=0.08); o.linia("solo", V, -9, sala=0.5, sila=0.8)
    o.linia("wiolonczele", [(996, 60, 6), (1002, 65, 6), (1008, 62, 6), (1014, 60, 6), (1020, 58, 6), (1026, 60, 6), (1032, 62, 6), (1038, 59, 7)], -11, sala=0.45, pan=-0.3, szybko=0.08); o.linia("rogi", [(996, 53, 12), (1008, 58, 6), (1014, 57, 6), (1020, 58, 6), (1026, 60, 6), (1032, 57, 6), (1038, 62, 7)], -13, sala=0.5, pan=0.3)
    for f, a, d, m in ((948, [53, 57, 65], 12, -21), (960, [46, 58, 62], 12, -20), (972, [38, 50, 57, 62], 12, -18), (984, [46, 53, 62, 65], 6, -13), (990, [48, 55, 64, 67], 6, -11), (996, [41, 48, 57, 60, 65, 69], 12, -10), (1008, [46, 53, 58, 65], 6, -13), (1014, [41, 53, 60, 65], 6, -14), (1020, [46, 53, 58, 62], 6, -15), (1026, [48, 55, 60, 64], 6, -15), (1032, [50, 57, 62, 65], 6, -13), (1038, [43, 55, 59, 65, 67], 7, -10)): o.smyczki(f, a, d + 0.3, m, 0.5, 0.12 if f < 984 else 0.07)
    o.g("kontrabas", 996, 29, 13, -7, 100, atak=0.04, sala=0.3); o.kotly(996, 41, 0.7, -10); o.nagranie(SUS + "cresc_1.5s.wav", 996, -15, koniec=True); o.nagranie(SUS + "hit_mp1.wav", 996, -17, dl=1.5, wyl=1.0); o.chor(996, [60, 65, 69], 12, -17, 108, 0.1, 0.6)
    for i in range(14): o.p("harfa", 990 + 0.43 * i, (53, 55, 57, 60, 62, 65, 67, 69, 72, 74, 77, 79, 81, 84)[i], 14, -14, pan=-0.5 + 0.07 * i, sala=0.5, los=0)
    for f, a in ((1014, [53, 60, 65, 69]), (1017, [52, 60, 67, 72])): o.blacha(f, a, 3, -13, 0.6, sala=0.45); o.kotly(f, 41, 0.5, -15, 0.6)  # koronacja, bardzo uroczysta i bardzo mała
    for f, n in ((1036, 81), (1038, 86), (1040, 88), (1042, 89)): o.p("flet", f, n, 2.6, -8, sala=0.4); o.p("glock", f, n, 6, -14, sala=0.4)
    o.nagranie(SUS + "cresc_1.5s.wav", 1044, -7, koniec=True); [o.kotly(1038 + 0.75 * i, 43, 0.6, -17 + 1.1 * i, 0.3) for i in range(8)]


def triumf2(W):  # znak rozpoznawczy z odcinka 1 (o ton wyżej, G-dur): temat jako rozbieg, piąta nuta razem z logo w 1056, COMING SOON w 1068
    o = Odcinek(1044, 1093, 0.04, 2.0, klej=0.6, naz="1044 triumf", db=1.5, blask=(3, 7, 1.0)); W.append(o); o.huk(1044, 0, 36); o.huk(1056, 1, 31, True); o.huk(1068, -1, 36)
    for f, d, b, a in ((1044, 6, 36, (60, 64, 67, 71)), (1050, 6, 38, (62, 66, 69, 74)), (1056, 12, 31, (62, 67, 71, 74)), (1068, 6, 36, (60, 64, 67, 72)), (1074, 6, 38, (62, 66, 69, 74)), (1080, 4.5, 31, (62, 67, 71, 74))): tutti(o, f, d, b, a, 0, 6.0 if d > 5 else 4.5)
    spiew(o, [(1044, 71, 3), (1047, 76, 3), (1050, 78, 3), (1053, 79, 3), (1056, 83, 12), (1068, 84, 3), (1071, 83, 3), (1074, 81, 3), (1077, 78, 3), (1080, 79, 4.5)], 0); o.linia("rogi", [(1056, 67, 3), (1059, 71, 3), (1062, 74, 6), (1068, 72, 6), (1074, 69, 6), (1080, 71, 4.5)], -8, sala=0.35, pan=0.35)
    for f, co in ((1044, "s"), (1047, "S"), (1050, "scw"), (1053, "1"), (1054.5, "2"), (1056, "scx"), (1062, "w"), (1065, "s"), (1066.5, "w"), (1068, "sc"), (1071, "S"), (1074, "sw"), (1077, "w1"), (1078.5, "w2"), (1080, "scx")): o.zestaw_perk(f, co)
    for i in range(16): o.p("harfa", 1056 + 0.6 * i, 55 + (0, 4, 7)[i % 3] + 12 * (i // 3), 10, -14, pan=-0.6 + 0.08 * i, sala=0.4, los=0); o.g("klawesyn", 1056 + 0.75 * i, (67, 71, 74, 79)[i % 4] + 12 * (i // 4 % 2), 2, -13, 114, 0.4, 0.2)
    for f in (1086, 1089, 1090.5): o.g("elektro", f, 39, 3, -8 + (f > 1089), 120, 0, 0.1)
    for i in range(6): o.g("szkatulka", 1089 + 0.5 * i, (79, 83, 86, 91, 95, 98)[i], 5, -10, 110, -0.2 + 0.1 * i, 0.3)


def slodko2(W):  # przesłodzone swetry; w 1128 wszystko staje, bo „hmph!”
    o = Odcinek(1092, 1128.15, 0.01, 0.9, klej=0.6, naz="1092 kawaii", db=2); W.append(o)
    for i, (b, a) in enumerate(((48, (64, 67, 71)), (50, (66, 69, 74)), (43, (62, 67, 71)))):
        f = 1092 + 12 * i; o.g("syntbas", f, b - 12, 4, -20, 112); o.g("syntbas", f + 4.5, b - 12, 1.4, -23, 106); o.g("syntbas", f + 6, b, 3, -22, 108); o.g("syntbas", f + 9, b - 5, 2.4, -23, 104)
        for j in (3, 6, 9): o.g("ep", f + j, a, 2.4, -9, 112, 0.1, 0.15); o.g("kwadrat", f + j, a, 1.6, -20, 90, -0.2, 0.1); o.p("pizz", f + j, a, 2, -13, pan=-0.3, sala=0.15, los=0)
        for j in (0, 7.5): o.g("elektro", f + j, 36, 4, -2 - (j > 0) * 3, 124, 0, 0.02)
        o.g("elektro", f + 6, 39, 4, -5, 122, 0, 0.12); o.g("elektro", f + 6, 38, 3, -10, 110); o.nagranie(C + "Tambourine 1/Tamb1_Hit_v2_rr1_Mid.wav", f + 6, -14, 0.3, 0.1, dl=0.2)
        for j in range(8): o.g("elektro", f + 1.5 * j, 42, 1.2, -19 - 3 * (j % 2), 90, 0.3, 0.02); n = a[(2, 1, 0, 1)[j % 4]] + (24 if j < 4 else 12); o.p("glock", f + 1.5 * j, n, 3, -16, pan=0.45 * (-1) ** j, sala=0.25, los=0)
        o.nagranie(C + "Finger Cymbals/Fing_Cymb.wav", f, -17, 0.4, 0.3, dl=0.4)
    for f, n, d in ((1092, 83, 3), (1095, 88, 3), (1098, 90, 3), (1101, 91, 3), (1104, 90, 4.5), (1108.5, 88, 1.5), (1110, 86, 6), (1116, 83, 3), (1119, 86, 3), (1122, 91, 3), (1125, 95, 3)):
        w = lambda t: 22 * math.sin(2 * math.pi * 6 * t) * min(1, t * 6); o.g("kwadrat", f, n, d * 0.9, -11, 110, -0.08, 0.15, ton=w); o.g("szkatulka", f, n, d + 4, -7, 112, 0.05, 0.25); o.g("ksylofon", f, n, 2, -12, 108, 0.1, 0.1)


def hmph(W):  # obrażona, a pozytywka zdradza, że się uśmiecha: jej śmiech w dur
    o = Odcinek(1128, 1141, 0.1, 1.4, naz="1128 hmph"); W.append(o)
    o.p("wiolonczele_p", 1128, [43, 55], 4, -5, sala=0.2); o.p("pizz", 1128, [62, 67, 71], 2, -8, sala=0.2); o.g("elektro", 1128, 36, 3, -6, 118)
    for i, n in enumerate((86, 83, 81, 79)): o.g("szkatulka", 1131 + 2 * i, n, 8, -11, 100, 0.1, 0.4); o.g("klawesyn", 1131 + 2 * i, n, 2, -13, 98, 0.3, 0.3)


def turniej(W):  # koperta, fanfara urwana na dominancie, cztery dzwony na cztery znaki zapytania; piątej nuty znowu nie ma, a od 1182 zostaje wiatr z klatki 0
    o = Odcinek(1140, 1196, 0.45, 2.7, naz="1140 turniej", blask=(2, 5, 0.3)); W.append(o)
    for i, n in enumerate((91, 86, 83, 79, 74)): o.p("harfa", 1140 + 0.8 * i, n, 6, -12, pan=0.3 - 0.12 * i, sala=0.4, los=0)
    o.p("pizz", 1144, [55, 62, 67], 2, -7, sala=0.2); o.p("wiolonczele_p", 1144, 43, 4, -7, sala=0.2); o.nagranie(SUS + "cresc_1.5s.wav", 1152, -13, koniec=True)
    for f, n in ((1147, 74), (1149, 79)): o.g("szkatulka", f, n + 12, 6, -13, 98, 0.1, 0.4)
    for f, a, d in ((1152, [62, 66, 69, 74], 2.7), (1155, [62, 66, 69, 74], 1.4), (1156.5, [62, 66, 69, 74], 1.4), (1158, [64, 69, 73, 76], 9)):
        o.p("trabki_s" if d < 3 else "trabki", f, a, d, -5, sala=0.3, los=0.04); o.p("rogi_s" if d < 3 else "rogi", f, a[0] - 5 if d < 3 else 57, d, -7, sala=0.3); o.p("puzony_s" if d < 3 else "puzony", f, [50, 57] if d < 3 else [45, 52], d, -8, sala=0.3); o.zestaw_perk(f, "w" if d != 1.4 else "d", -1)
    o.taiko(1152, 1, -3, z=6); o.taiko(1158, 1, -3, z=7); o.kotly(1152, 38, 1, -4); o.kotly(1158, 45, 1, -4); o.zestaw_perk(1152, "c", -2); o.zestaw_perk(1158, "c", -4); o.chor(1158, [57, 64, 69, 76], 9, -14, 112, 0.03, 0.6); o.smyczki(1158, [45, 57, 64, 69], 10, -14, 0.5)
    for i in range(8): o.u("werbel", 1161 + 0.75 * i, 0.4, -20 - i, 0.05, 0.2)
    for f, n in zip((1164, 1168, 1172, 1176), T): o.g("dzwony", f, n, 20, -9, 104, 0, 0.6); o.p("steinway", f, n, 22, -13, 0.4, 0.05, 0.6, wyl=0.5, los=0.1); o.p("glock", f, n + 12, 14, -17, sala=0.6, los=0)
    o.smyczki(1164, [46, 53, 62], 18, -24, 0.6, 0.2)
    for f, d in ((1168, 0), (1171, -5), (1176, -2), (1179, -7)): o.wlej(serce(), f, -10 + d, 0, 0.2, "perkusja")


CZESCI = [samotny, ekipa, mrok, dama, tytul2, goryl2, zlapany, golab2, fiolet_wstep, fiolet2, druty, gaan, sam, moc2, motylek, lancuch, oczy8, oddech, burza, siec, gol2, tata2, triumf2, slodko2, hmph, turniej]
WIATR = [(0, 1), (44, 1), (49, 0.3), (94, 0.2), (97, 0), (284, 0), (287, 0.28), (299, 0.2), (301, 0), (420, 0), (434, 0.55), (462, 0.55), (468, 1.25), (480, 0.7), (503, 0.4), (505, 0), (600, 0), (614, 0.12), (632, 0), (1140, 0), (1146, 0.15), (1160, 0.25), (1182, 0.8), (1200, 1)]  # klatka, siła
FALA = dict(  # głośność części w czasie: (klatka, dB)
    fiolet_wstep=[(300, 0), (316, -1), (318, -5), (324, -3)], lancuch=[(588, 3), (598, 1), (600, -7), (611, -10), (613, -9), (636, -8), (654, -6), (672, -3), (690, -1), (701, 0), (703, -3), (711, -2), (720, 1.5), (744, 1.5)],
    tata2=[(948, -4), (972, -2), (984, 0), (996, 2), (1010, 1), (1016, -1.5), (1034, -1.5), (1044, 3)], samotny=[(0, -2), (30, -1), (48, 2)], burza=[(792, 3), (802, 1.5), (816, 0), (856, 0), (858, 2)], sam=[(432, 0), (466, 0), (468, 1), (504, 2)])
KATALOG = os.path.join(OD.DOM, "dzwiek", "czesci"); ZNAK = "# ------------------------------------------------------------------ części"


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, zespół albo instrumenty
    g = lambda p: open(p, encoding="utf-8").read().split(ZNAK)[0]; return hashlib.sha1((g(os.path.join(TU, "muzyka.py")) + g(os.path.join(OD.WSP, "muzyka.py")) + inspect.getsource(M.muzyka_instrumenty) + inspect.getsource(c) + repr(FALA.get(c.__name__)) + (repr((STOPNIE, LAN)) if c is lancuch else repr(STOS) if c is burza else "")).encode()).hexdigest()[:12]


def zapisz_analize():  # w całości albo wcale: obok liczy drugi proces, a głosy i efekty czytają ten sam plik
    m = M.muzyka_instrumenty; t = m._AN + str(os.getpid())
    with open(t, "w", encoding="utf-8") as f: json.dump(m._ANALIZA, f, indent=0, sort_keys=True)
    try: os.replace(t, m._AN)
    except OSError: os.remove(t)


def licz(nazwa):  # jedna część → plik z dźwiękiem, początkiem i bilansem grup
    c = globals()[nazwa]; M.RND = np.random.default_rng(zlib.crc32(nazwa.encode())); W, B = [], {}; c(W); y = W[0].gotowe(B)
    if nazwa in FALA: k = FALA[nazwa]; y *= 10 ** (np.interp(W[0].p0 + np.arange(len(y)), [P(a) for a, _ in k], [b for _, b in k])[:, None] / 20)
    os.makedirs(KATALOG, exist_ok=True)
    for p in glob.glob(os.path.join(KATALOG, nazwa + "_????????????.npy*")): os.remove(p)
    p = os.path.join(KATALOG, nazwa + "_" + odcisk(c)); json.dump([W[0].p0, B], open(p + ".npy.json", "w", encoding="utf-8")); np.save(p + ".npy", y.astype(np.float32)); zapisz_analize(); return nazwa


def main(bilans=False):
    brak = [c.__name__ for c in CZESCI if not os.path.exists(os.path.join(KATALOG, c.__name__ + "_" + odcisk(c) + ".npy"))]; print("do policzenia:", " ".join(brak) or "nic", flush=True)
    if len(brak) > 1:
        with ProcessPoolExecutor(2) as e: [print(n, end=" ", flush=True) for n in e.map(licz, brak)]
    elif brak: licz(brak[0])
    m = M.wiatr() * np.interp(np.arange(N), [P(a) for a, _ in WIATR], [b for _, b in WIATR])[:, None] * 10 ** (-13 / 20); B = {}
    for c in CZESCI: p = os.path.join(KATALOG, c.__name__ + "_" + odcisk(c) + ".npy"); p0, b = json.load(open(p + ".json", encoding="utf-8")); B.update(b); y = np.load(p); m[p0:p0 + len(y)] += y
    np.save(os.path.join(OD.DOM, "dzwiek", "muzyka_surowa.npy"), m.astype(np.float32))
    e = uniform_filter1d((kwaga(m) ** 2).sum(1), R // 10); print("\nmuzyka: szczyt %.2f; głośność co pół sekundy:" % np.abs(m).max(), " ".join("%d:%.0f" % (f, -0.691 + 10 * math.log10(e[min(N - 1, P(f + 7))] + 1e-9)) for f in range(0, S.N, 15)))
    if bilans:
        for k, g in B.items(): print("%-14s" % k, "  ".join("%s %.0f" % x for x in sorted(g.items(), key=lambda x: -x[1])))


if __name__ == "__main__":
    licz(sys.argv[2]) if sys.argv[1:2] == ["czesc"] else main("bilans" in sys.argv)
