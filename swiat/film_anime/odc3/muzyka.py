# -*- coding: utf-8 -*-
"""Muzyka odcinka 3: własna kompozycja na temat pingwina „A D E F …” z odcinków 1 i 2. To rozmowa, więc muzyka nie ma stałego tempa: każda część rozpina się między chwilami ze scenariusza (ZD, GLOSY, UJECIA) i wchodzi między zdaniami.
Temat wraca cały cztery razy: pizzicato w okienku, fortepian jednym palcem, gdy mały odchodzi, smyczki przy „Two is a team” (tam F jest wreszcie domem, bo pod spodem wchodzi F-dur), cała orkiestra w D-dur przy ×2. Poza tym urywa się przed czwartą nutą: w ciszy narady, nad stosem łap, w którym brakuje jednej, przy skoku na wagę (zamiast F jest buczek) i na samym końcu (F zastępuje buczek z klatki 0).
Urzędnik: marimba, stempel, dzwonek. Dziewiątka: Des-dur, wibrafon, szczotki i smyczki, pół tonu obok świata małego; przy „Both of you” mówi już w tonacji drużyny.
PYTHONUTF8=1 python -B swiat/film_anime/odc3/muzyka.py               → robocze/film_anime3/dzwiek/muzyka_surowa.npy (liczy tylko zmienione części; miks robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc3/muzyka.py bilans        → to samo i głośność grup instrumentów w każdej części
PYTHONUTF8=1 python -B swiat/film_anime/odc3/muzyka.py czesc <nazwa> → jedna część
Zespół i instrumenty (biblioteki CC0, GeneralUser GS) są wspólne: ../muzyka.py i ../muzyka_instrumenty.py."""
import ctypes, glob, hashlib, importlib.util, inspect, json, math, os, sys, types, zlib
os.environ.update(ODC="3", OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.ndimage import uniform_filter1d
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("muzyka_wspolna", os.path.join(OD.WSP, "muzyka.py")); M = importlib.util.module_from_spec(_p); _p.loader.exec_module(M)
from muzyka_instrumenty import R, kwaga  # noqa: E402
P, N, KL, C, TAL, T, serce = M.P, M.N, M.KL, M.C, M.TAL, M.T, M.serce
M.GM.update(klawesyn=(8, 6), oboj=(0, 68), rozek=(0, 69), klarnet=(0, 71), tlumik=(0, 59), wibrafon=(0, 11), akbas=(0, 32), szczotki=(128, 40), blok=(0, 115))
M.GRUPA.update(gm_klawesyn="klawisze", gm_oboj="flet", gm_rozek="flet", gm_klarnet="flet", gm_tlumik="blacha", gm_wibrafon="klawisze", gm_akbas="bas")
SUS = C + "Suspended Cymbal 1/susCymb1_"
Z = types.SimpleNamespace(**S.ZD)
_G = {q["id"]: q for q in S.GLOSY}
od, do = lambda i: _G[i]["od"], lambda i: _G[i]["do"]  # pierwsza i ostatnia klatka kwestii
def U(s, n): q = S.SCENY[s]; return q["od"] + (q["ujecia"][n - 1] if n <= len(q["ujecia"]) else q["n"])  # początek n-tego ujęcia sceny w klatkach filmu
def rowno(a, b, n): return [a + (b - a) * i / n for i in range(n)]  # n równych kroków od a, ostatni kończy się w b


def Odcinek(od, do, *a, **k): o = M.Odcinek(od, do, *a, **k); o.od = od; return o


def pad(o, f, n, dl, db=-22, szybko=0.25, sala=0.5, gm=True):  # ciche, ciepłe smyczki; n od dołu
    for i, m in enumerate(n): o.p("wiolonczele" if m < 55 else "altowki" if m < 67 else "skrzypce", f, m, dl, db, 0.35, (-0.3, 0.3, -0.15, 0.2)[i % 4], sala, szybko=szybko, wyl=0.5)
    if gm: o.g("wolne", f, n, dl, db - 5, 80, 0, sala, atak=szybko)


def marimba(o, f, n, db=-9, dl=5, blok=False):  # rytm urzędnika: marimba, a na mocnej części drewienko
    o.g("marimba", f, n, dl, db, 104, 0.12, 0.16); o.p("pizz", f, n, 2.5, db - 9, 0.5, 0.2, 0.15, los=0)
    if blok: o.nagranie(C + "Woodblock/wood_click_pp_rr2.wav", f, db - 9, -0.2, 0.12)


def tutti(o, f, d, b, a, db=0.0, chor=True):  # pełna orkiestra na jednym akordzie: bas b, akord a
    o.smyczki(f, [b + 12, b + 19, *a], d, -10 + db); o.blacha(f, [b, b + 12, b + 19, a[0]], d, -7 + db); o.p("bas", f, b if b < 41 else b - 12, d, -5 + db); o.kotly(f, b + 12 if b < 36 else b, 1, -5 + db); o.p("steinway", f, [b, b + 12, a[1] + 12, a[2] + 12], d, -12 + db, 1.0, 0.2, 0.2)
    if chor: o.chor(f, list(a), d, -9 + db, 124, 0.015)


# ------------------------------------------------------------------ części
def okienko(W):  # po „TWO!” temat jako dumne pizzicato, potem marimba urzędnika; prośba małego biegnie szesnastkami; stempel ucina werbel marimby
    s = "waga"; o = Odcinek(U(s, 1), Z.pieczatka + 0.6, 0.02, 1.2, naz="okienko"); W.append(o); a, b = do("g02") - 2, U(s, 2) + 2
    for i, f in enumerate(rowno(a, b + (b - a) / 3, 4)): o.p("pizz", f, [T[i], T[i] + 12], 4, -2 + (i == 3), pan=-0.2 + 0.12 * i, sala=0.25, los=0); o.p("glock", f, T[i] + 12, 6, -17, sala=0.3, los=0)
    o.p("wiolonczele_p", b, [38, 50], 6, -5, sala=0.25); o.p("fagot", b, 38, 3, -10, sala=0.2)
    m = rowno(b + 8, U(s, 3), 8)
    for i, f in enumerate(m): marimba(o, f, (50, 57, 53, 57, 50, 57, 52, 49)[i], -9, blok=i % 4 == 0); i % 4 == 0 and o.p("wiolonczele_p", f, (38, 45)[i // 4], 5, -11, sala=0.2)
    m = rowno(U(s, 3) + 1, do("g04") + 2, 14)
    for i, f in enumerate(m): o.p("pizz", f, (74, 77, 76, 74, 77, 81, 79, 77, 79, 82, 81, 79, 81, 86)[i], 3, -9 + 0.2 * i, pan=0.25 * (-1) ** i, sala=0.22, los=0.05); i % 4 == 0 and o.p("wiolonczele_p", f, (50, 46, 48, 45)[i // 4], 4, -12, sala=0.2)
    a, b = U(s, 4) + 1, Z.pieczatka
    for i, f in enumerate(rowno(a, b, 20)): o.g("marimba", f, (38, 45)[i % 2], 3, -17 + 0.45 * i, 80 + 2 * i, 0.1, 0.2)
    o.p("fagot", a, 38, 3, -12, sala=0.2); o.kotly(b - 7, 38, 0.4, -14, 0.5)


def tytul3(W):  # stempel, a po głosie tylko dwie pierwsze nuty tematu: „just a two”
    o = Odcinek(Z.TYTUL, U("druzyna", 1) + 3, 0.12, 2.6, naz="tytuł"); W.append(o); b = Z.TYTUL
    o.taiko(b, 1, -3, z=1); o.kotly(b, 38, 1, -4, 1.5); o.p("steinway", b, [26, 38, 45], 34, -8, 0.9, 0, 0.4, wyl=0.4); o.nagranie(C + "Gong 1/gong_mf.wav", b, -17, dl=1.2, wyl=0.6); pad(o, b + 3, [38, 45, 50], 34, -21)
    f = do("g06") - 1
    for i, g in enumerate((f, f + 5)): o.p("harfa", g, [T[i], T[i] + 12], 10, -8, sala=0.5, los=0); o.p("pizz", g, T[i], 5, -8, sala=0.4, los=0); o.g("celesta", g, T[i] + 12, 8, -15, 96, 0.1, 0.5)


def druzyna(W):  # pięść: blacha; goryl tupie na tubie i fagocie, a gdy dociera do niego, co powiedział, fagot siada; klawesyn damy; marimba od „without him” cichnie; w kręgu trzy nuty tematu, po jednej na spojrzenie
    s = "druzyna"; o = Odcinek(U(s, 1), Z.roleta + 0.6, 0.02, 1.4, naz="drużyna"); W.append(o); b = Z.piesc
    o.blacha(b, [38, 50, 57, 62], 6, -5, 1.0, True); o.taiko(b, 0.9, -5, z=2); o.kotly(b, 38, 0.9, -5)
    for i, f in enumerate(rowno(b + 9, do("g07") - 4, 7)): o.p("tuba_s", f, (38, 45)[i % 2] - 12 * (i % 4 == 3), 3, -11, sala=0.2); o.p("fagot", f + 4.2, (57, 53)[i % 2], 2, -15, pan=0.25, sala=0.2)
    f = do("g07") + 1; [o.p("fagot", f + 3 * i, n, 3 if i < 2 else 6, -5, pan=0.2, sala=0.25, los=0) for i, n in enumerate((53, 52, 49))]; o.p("wiolonczele_p", f + 6, 37, 5, -8, sala=0.25)
    f = do("g08") - 1
    for i, n in enumerate((81, 77, 76, 74)): o.g("klawesyn", f + 2.2 * i, n, 3 if i < 3 else 6, -8, 108, 0.3, 0.25)
    m = rowno(Z.strona + 1, do("g09") - 14, 7)
    for i, f in enumerate(m): marimba(o, f, (50, 57, 53, 57, 50, 55, 49)[i], -11 - 0.9 * i, blok=i % 4 == 0)
    a = (od("g09") + do("g09")) / 2 + 2; pad(o, a, [38, 45, 50], Z.narada + 22 - a, -23, 0.5)
    for i, f in enumerate((8, 16, 23)): o.p("pizz", Z.narada + f, T[i], 6, -10, 0.5, sala=0.6, los=0); o.p("harfa", Z.narada + f, T[i], 10, -15, sala=0.6, los=0)
    for i, f in enumerate(rowno(U(s, 5) + 1, Z.roleta - 1, 6)): o.nagranie(C + "Woodblock/wood_click_%s.wav" % ("mp", "pp_rr1")[i % 2], f, -12, 0.3 * (-1) ** i, 0.2); i % 2 == 0 and o.p("wiolonczele_p", f, 38, 5, -11, sala=0.3)


def dziewiatka(W):  # za ładna: Des-dur, wibrafon, szczotki, smyczki; przy koszulce naprawdę ciepło; przy „leave the two” wszystko osuwa się o pół tonu i zostaje bez rozwiązania
    s = "dziewiec"; o = Odcinek(U(s, 1), Z.milczy, 0.30, 2.8, naz="dziewiątka", blask=(-1, 2, 0)); W.append(o); a = od("g11")
    for i, n in enumerate((56, 61, 65, 68, 72, 75, 77, 80, 84)): o.p("harfa", Z.ogony + 1.55 * i, n, 16, -11 + 0.3 * i, pan=-0.4 + 0.1 * i, sala=0.55, los=0)  # dziewięć ogonów, dziewięć nut
    o.g("akbas", Z.klask + 24, 32, 6, -9, 100, 0, 0.25)
    AK = [(a, (37, 56, 60, 63, 65)), (a + 33, (42, 58, 61, 65, 68)), (U(s, 2) + 1, (34, 56, 61, 63, 65)), (U(s, 3), (42, 58, 61, 65, 68)), (od("g13") + 16, (44, 58, 61, 65, 66)), (do("g13") + 2, (37, 56, 60, 63, 65)), (od("g14") - 2, (36, 55, 59, 62, 64)), (do("g14") - 6, (35, 54, 57, 63, 66))]
    for i, (f, n) in enumerate(AK):
        d = (AK[i + 1][0] if i < len(AK) - 1 else U(s, 5) + 6) - f; o.g("akbas", f, n[0], d * 0.8, -9, 96, 0, 0.25); o.g("ep", f + 0.4, list(n[1:]), d, -19, 74, 0.15, 0.35); pad(o, f, [n[0] + 12, *n[1:]], d + 2, -24, 0.3, 0.55)
        o.g("szczotki", f, 40, 10, -22, 80, -0.2, 0.2); d > 22 and o.g("szczotki", f + d / 2, 38, 4, -22, 70, -0.2, 0.2)
    V = [(do("g11") + 0.5, ((77, 5), (75, 2.5), (72, 2.5), (68, 9))), (do("g12") + 1, ((80, 2.5), (77, 6))), (do("g13") + 1, ((82, 4), (80, 3), (77, 5)))]  # jego zdanie: F Es C As, wibrafon i trąbka z tłumikiem
    for f, q in V:
        for n, d in q: o.g("wibrafon", f, n, d + 9, -9, 92, 0.2, 0.55); o.g("tlumik", f, n - 12, d, -20, 78, -0.2, 0.55, atak=0.03); f += d
    for f, n, d in ((Z.koszulka, 77, 9), (od("g13") + 16, 78, 16), (do("g13") + 2, 77, 12)): o.p("solo", f, n, d, -17, 0.5, 0.1, 0.6, szybko=0.15, wyl=0.4)
    o.p("harfa", Z.koszulka, [73, 73 + 12], 14, -11, sala=0.55, los=0); o.p("harfa", Z.koszulka + 6, [73, 73 + 12], 14, -12, sala=0.55, los=0)  # dwie takie same nuty: jego 11


def odchodzi(W):  # prawie nic; po „yes” jeden akord; dwa klepnięcia to dwie nuty wiolonczeli; potem fortepian jednym palcem: A, D, E, a przy łzie F
    s = "szalik"; o = Odcinek(U(s, 1), U("cisza", 1), 0.25, 3.2, naz="odchodzi", blask=(0, 2, 0)); W.append(o)
    pad(o, U(s, 1) + 6, [38, 45], do("g15") + 8 - U(s, 1), -25, 0.8, gm=False); pad(o, do("g15") + 2, [43, 50, 58], od("g16") - do("g15") - 4, -23, 0.4); o.p("steinway", do("g16") - 2, [34, 46, 53, 62], 26, -20, 0.2, 0, 0.6, wyl=0.5); pad(o, do("g16") - 2, [46, 53], 14, -24, 0.4)
    for k, n in ((14, 50), (20, 45)): o.p("wiolonczele_p", Z.sciaga + k, n, 8, -12, 0.5, sala=0.5, los=0)
    f = rowno(Z.odchodzi, Z.lza, 3) + [Z.lza]
    for i, g in enumerate(f): o.p("steinway", g, T[i], 40, -5.5, 0.35, 0.05, 0.6, los=0, wyl=0.6)
    pad(o, Z.odchodzi + 14, [38, 45], Z.lza - Z.odchodzi - 12, -26, 0.7, gm=False); pad(o, Z.lza, [34, 46, 53, 57, 62], U("cisza", 1) - Z.lza + 2, -18, 0.35)


def brakuje(W):  # ciepły róg drużyny; każda łapa na stosie to kolejna nuta tematu, a czwartej brak i E zostaje w powietrzu nad mamą
    s = "cisza"; o = Odcinek(U(s, 1), Z.pustka, 0.03, 2.2, naz="brakuje"); W.append(o)
    pad(o, U(s, 1) + 1, [41, 48, 53, 57], od("g19") - U(s, 1), -18, 0.12); [o.kotly(f, 41, 0.6, -9, 0.5) for f in (od("g18") + 14, do("g18") - 14)]; o.linia("rogi", [(do("g18") - 1, 60, 5), (do("g18") + 4, 65, od("g19") - do("g18") + 10)], -11, sala=0.45, pan=0.25)
    pad(o, od("g19"), [46, 53, 58, 62], Z.dlonie - od("g19"), -20, 0.2)
    for i, k in enumerate((0, 3, 5)):
        o.p("rogi", Z.dlonie + k, T[i] - 12, 30 - k, -9, 0.6, 0.2, 0.45, szybko=0.05, wyl=0.5); o.p("skrzypce", Z.dlonie + k, T[i], 30 - k, -13, 0.6, -0.1, 0.45, wyl=0.5); o.p("wiolonczele_p", Z.dlonie + k, (45, 50, 52)[i], 6, -8, sala=0.35, los=0)
    pad(o, Z.dlonie, [38, 45, 50], 14, -18, 0.08); a = Z.dlonie + 12; o.p("skrzypce", a, 76, do("g20") + 10 - a, -21, 0.3, 0.1, 0.6, szybko=0.5, wyl=0.6); o.p("solo", do("g20") - 10, 76, Z.przesuwa - do("g20") + 12, -20, 0.4, 0, 0.6, szybko=0.3, wyl=0.5)
    a = do("g21") - 2; pad(o, od("g21") - 4, [38, 45], a - od("g21") + 6, -25, 0.6, gm=False); o.p("steinway", a, [26, 38, 45, 53], 8, -13, 0.4, 0, 0.5)


def oddaje(W):  # koszulka na ladzie: jeden bęben; podmuch: shamisen i bęben z odcinka 1, smyczki biegną za nim
    s = "cisza"; o = Odcinek(Z.oddaje - 1, U("pagorek", 1) + 1, 0.05, 2.0, naz="oddaje"); W.append(o); b = Z.rusza
    o.taiko(Z.oddaje, 0.5, -11, "sredni", z=3); o.p("wiolonczele", Z.oddaje, 38, b - Z.oddaje, -17, 0.5, 0, 0.4, szybko=0.2); o.taiko(do("g22"), 0.6, -10, "sredni", z=4)
    o.taiko(b, 1, -5, z=5); o.taiko(b, 1, -8, "sredni"); o.nagranie(SUS + "hit_f1.wav", b, -16, dl=0.8, wyl=0.5)
    for i, n in enumerate((62, 69, 74, 76)): o.shamisen(b + 2.6 * i, [n - 12, n] if i < 1 else n, 4, -5)
    o.smyczki(b, [38, 50, 57, 62], U("pagorek", 1) - b + 1, -13, 0.4, 0.08); [o.p("skrzypce_s", b + 1.4 * i, n, 2, -13, sala=0.4) for i, n in enumerate((62, 64, 65, 69, 70, 72, 74, 76, 77))]


def pagorek(W):  # góry: pusta kwinta i rożek, który mówi tylko w przerwach rozmowy; tematu tu nie ma
    s = "pagorek"; o = Odcinek(U(s, 1), U("wspomnienie", 1), 0.03, 3.6, naz="pagórek", blask=(0, 2, 0)); W.append(o); a = U(s, 1)
    pad(o, a, [26 + 12, 45], od("g23") - a + 8, -21, 0.6)
    for f, n, d in ((a + 8, 62, 15), (a + 23, 65, 8), (a + 31, 64, 7), (a + 38, 57, 26)): o.g("rozek", f, n, d, -12, 84, 0.1, 0.65, atak=0.06); o.p("flet_s", f, n + 12, d, -22, sala=0.7)
    pad(o, od("g23") - 2, [46, 53, 57], do("g23") + 6 - od("g23"), -23, 0.5); pad(o, do("g23") + 2, [43, 50, 58, 62], od("g25") - do("g23") - 4, -22, 0.4)
    f = do("g23") + 2; o.g("rozek", f, 62, 5, -14, 80, 0.1, 0.65, atak=0.05); o.g("rozek", f + 5, 60, 9, -14, 80, 0.1, 0.65, atak=0.05)
    pad(o, od("g25") - 2, [39, 46, 55], do("g25") - od("g25") + 6, -24, 0.5); o.p("steinway", do("g25"), [38, 50, 57, 64], 26, -21, 0.2, 0, 0.65, wyl=0.6)
    a = U(s, 5); pad(o, a, [38, 45, 52, 57], U("wspomnienie", 1) - a, -21, 0.7); o.p("solo", do("g26") - 14, 69, U("wspomnienie", 1) - do("g26") + 14, -19, 0.4, 0, 0.6, szybko=0.4); o.nagranie(SUS + "cresc_1.5s.wav", U("wspomnienie", 1), -14, koniec=True)


def jedynka(W):  # wielka, pusta fanfara: dwie takie same nuty i nikt nie odpowiada; gdy gasną światła, zostaje jedna nuta
    s = "wspomnienie"; o = Odcinek(U(s, 1), U("jedenascie", 1) + 4, 0.12, 4.2, naz="jedynka", db=-2); W.append(o); a = Z.puchar
    for f, d in ((a, 5), (a + 6, 26)): o.p("trabki" if d > 6 else "trabki_s", f, [69, 74, 78], d, -7, 0.8, 0.1, 0.8); o.p("rogi" if d > 6 else "rogi_s", f, [57, 62, 66], d, -9, 0.8, -0.2, 0.8); o.p("puzony" if d > 6 else "puzony_s", f, [38, 50], d, -9, 0.8, 0, 0.8); o.kotly(f, 38, 0.8, -8, 1.0, 0.7)
    o.smyczki(a + 6, [50, 57, 62, 66], 26, -17, 0.8, 0.1); o.chor(a + 6, [62, 66, 69], 26, -20, 96, 0.1, 0.9)
    o.p("solo", Z.pusto + 2, 69, U("jedenascie", 1) - Z.pusto - 2, -13, 0.4, 0, 0.8, szybko=0.3, wyl=0.5)


def druzyna_dwoch(W):  # dwie kreski: dwie takie same nuty; cienie: te same dwie w ciepłym akordzie; szalik: temat na smyczki, po jednej nucie w każdej przerwie zdania, i na „team” F-dur
    s = "jedenascie"; o = Odcinek(U(s, 1), Z.gong + 1, 0.05, 3.0, naz="dwie jedynki", blask=(1, 4, 0)); W.append(o)
    for i in (0, 1): f = Z.rysuje + 14 * i + 4; o.p("harfa", f, [69, 81], 14, -8, sala=0.5, los=0); o.g("celesta", f, 81, 12, -13, 92, 0.1, 0.5); i and pad(o, f, [41, 53, 57], do("g29") - f + 4, -23, 0.5)
    a = Z.cienie; b = Z.owija - 2; [o.p("harfa", a + 7 * i, [69, 81], 14, -9, sala=0.5, los=0) for i in (0, 1)]; pad(o, a, [34, 46, 53, 57, 62], (b - a) * 0.55, -15, 0.25); pad(o, a + (b - a) * 0.55, [36, 48, 55, 58, 64], (b - a) * 0.45 + 1, -15, 0.2)
    o.linia("rogi", [(a + 14, 57, 7), (a + 21, 62, 7), (a + 28, 60, b - a - 28)], -13, sala=0.5, pan=0.25, sila=0.5)
    AK = [(b, (38, 45, 53, 57), -19), (do("g30") - 4, (34, 46, 53, 58), -18), (od("g31") + 16, (36, 48, 55, 58), -18)]; k = do("g31") - 5
    for i, (f, n, v) in enumerate(AK): pad(o, f, n, (AK[i + 1][0] if i < 2 else k) - f + 1, v, 0.25)
    nuty = [(b, T[0], do("g30") - b), (do("g30"), T[1], od("g31") + 16 - do("g30")), (od("g31") + 16, T[2], k - od("g31") - 16)]  # A przed „one is a player”, D po nim, E w połowie „two… is a team”
    for f, n, d in nuty: o.p("skrzypce", f, n, d + 1, -11, 0.6, 0.1, 0.5, szybko=0.18, wyl=0.35); o.p("altowki", f, n - 12, d + 1, -16, 0.5, -0.2, 0.5, szybko=0.18, wyl=0.35)
    e = od("g32"); o.smyczki(k, [41, 53, 57, 60, 65], e - k + 6, -10, 0.5, 0.12); o.p("skrzypce", k, [T[3], T[3] + 12], e - k + 3, -6, 0.9, 0.1, 0.5, szybko=0.1, wyl=0.4); o.linia("rogi", [(k, 57, 6), (k + 6, 60, 6), (k + 12, 65, e - k - 8)], -9, sala=0.5, pan=0.3); o.g("kontrabas", k, 29, e - k + 4, -10, 96, atak=0.05, sala=0.3)
    for i, n in enumerate((53, 57, 60, 65, 69, 72, 77, 81)): o.p("harfa", k + 0.9 * i, n, 16, -12, pan=-0.35 + 0.1 * i, sala=0.5, los=0)
    pad(o, e + 5, [46, 53, 58, 62], do("g32") - e, -21, 0.3); pad(o, do("g32") + 4, [48, 55, 58, 64], od("g33") - do("g32") - 3, -21, 0.2)
    f = do("g33") + 1; [o.p("pizz", f + 4 * i, n, 4, -7, sala=0.25, los=0) for i, n in enumerate((60, 65))]; o.p("wiolonczele_p", f + 4, 41, 6, -8, sala=0.25)


def zdazymy(W):  # gong, bieg i brama w dół: coraz gęściej; bark goryla zatrzymuje bramę, a poślizg muzykę
    s = "brama"; o = Odcinek(Z.gong + 4, Z.hamuje + 0.5, 0.02, 1.6, naz="zdążymy"); W.append(o); b = Z.pedza
    o.p("tremolo", Z.gong + 5, [57, 62], b - Z.gong - 5, -17, 0.6, 0, 0.4, szybko=0.3); o.kotly(b, 38, 0.8, -7); o.taiko(b, 0.8, -7, "sredni", z=6); [o.p("skrzypce_s", b + 1.3 * i, n, 2, -11, sala=0.35) for i, n in enumerate((62, 64, 65, 69, 70, 72, 74, 76))]
    a = U(s, 1) + 1
    for i, f in enumerate(rowno(a, od("g34") + 24, 4)): marimba(o, f, (50, 53, 49, 50)[i], -12, 8)
    pad(o, a, [38, 45], Z.opada - a, -23, 0.5); c, d = Z.opada, Z.trzyma; k = 5.2; ile = int((d - c) / k); m = rowno(c, d, ile)
    for i, f in enumerate(m): x = i / ile; o.p("wiolonczele_s", f, (38, 50, 45, 50)[i % 4] + (0, 0, 1, 3)[min(3, int(4 * x))], 3, -11 + 5 * x, sala=0.25); i % 2 == 0 and o.p("altowki_s", f, (62, 65, 64, 65)[i // 2 % 4], 3, -13 + 5 * x, sala=0.25, pan=0.25); i % 4 == 0 and o.taiko(f, 0.6 + 0.3 * x, -10 + 4 * x, "sredni" if i % 8 else "duzy", z=i)
    a = U(s, 3); o.smyczki(a, [46, 53, 58, 62], d - a, -14, 0.35, 0.15); o.linia("puzony", [(a, 46, (d - a) / 2), (a + (d - a) / 2, 49, (d - a) / 2)], -11, sala=0.35); o.nagranie(SUS + "cresc_1.5s.wav", d, -9, koniec=True)
    tutti(o, d, Z.hamuje - d + 1, 38, [57, 62, 65, 69], -1); o.huk(d, -2)


def tabliczka(W):  # „hitori de”: ta sama samotna nuta co we wspomnieniu, ale teraz pod nią stoi akord; urzędnik czyta: marimba myśli
    s = "brama"; o = Odcinek(od("g37") - 6, U("waga2", 1), 0.06, 2.8, naz="tabliczka"); W.append(o); a = od("g37")
    o.p("solo", a - 4, 69, do("g37") - a + 2, -17, 0.4, 0, 0.6, szybko=0.3, wyl=0.5); pad(o, a + 10, [41, 53, 57, 60], do("g37") - a - 8, -22, 0.4)
    for i, k in enumerate((0, 7, 14)): marimba(o, Z.czyta + k, (50, 53, 57)[i], -10, 7)


def skok(W):  # kotek, goryl, dama: coraz wyżej; pizzicato biegnie z małym A, D, E… i zamiast F jest buczek
    s = "waga2"; o = Odcinek(U(s, 1), Z.w_maly, 0.004, 1.5, naz="skok"); W.append(o)
    for i, (b, n) in enumerate(((Z.w_kotek, 38), (Z.w_goryl, 41), (Z.w_dama, 46))): o.blacha(b, [n, n + 12, n + 19, n + 24], 6 if i < 2 else 9, -6 + i, 1.0, i < 2); o.smyczki(b, [n + 12, n + 19, n + 24, n + 28 - (i == 0)], 9, -12 + i, 0.3); o.taiko(b, 0.8 + 0.1 * i, -5 + i, z=10 + i); o.kotly(b, n if n < 46 else n - 5, 0.9, -6)
    o.shamisen(Z.w_kotek, [50, 62], 4, -6); o.shamisen(Z.w_kotek + 3, 69, 4, -7); [o.g("klawesyn", Z.w_dama + 1 + 1.1 * i, n, 4, -9, 110, 0.3, 0.25) for i, n in enumerate((70, 74, 77, 82, 86))]
    b = Z.w_dama + 9; e = U(s, 2)
    for i, f in enumerate(rowno(b, e, 3)): o.blacha(f, [36 + 12, 55, 60, 64], 3.4, -9, 0.9, True); o.zestaw_perk(f, "sw"[i % 2], -7)
    pad(o, e, [36 + 12, 55, 58], Z.w_maly - e, -20, 0.1); q = rowno(e + 1, Z.w_maly, 3)
    for i, f in enumerate(q): o.p("pizz", f, [T[i], T[i] + 12], 4, -3 + i, sala=0.25, los=0); o.p("glock", f, T[i] + 12, 6, -16, sala=0.3, los=0)


def razy_dwa(W):  # po „ping”: D i Fis zostają w powietrzu i rosną; od licznika cały skład, temat w D-dur co jedną czwartą odliczania, piąta nuta razem ze światłem
    s = "waga2"; o = Odcinek(Z.RAZY, U("zapisani", 1) + 2, 0.10, 2.6, klej=0.8, naz="razy dwa", blask=(2, 6, 0.3)); W.append(o); a, m, z = U(s, 4), Z.mnozy, Z.SWIATLO
    for f, n, v in ((Z.RAZY + 6, [74, 78], -23), (a, [69, 74, 78], -20)): o.p("skrzypce", f, n, (a if f < a else m) - f + 1, v, 0.35, 0.1, 0.6, szybko=0.5, wyl=0.4)
    o.p("tremolo", od("g39") - 8, [69, 74], m - od("g39") + 8, -15, 0.8, 0, 0.4, szybko=0.5); [o.kotly(f, 45, 0.4, -18 + 0.7 * i, 0.3) for i, f in enumerate(rowno(od("g39") + 10, m, 12))]; o.nagranie(SUS + "cresc_1.5s.wav", m, -10, koniec=True)
    k = (z - m) / 4
    for i, (n, b, ak) in enumerate(((69, 38, (57, 62, 66)), (74, 43, (59, 62, 67)), (76, 45, (57, 61, 64)), (78, 47, (59, 62, 66)))):
        f = m + k * i; tutti(o, f, k + 0.3, b, [*ak, ak[0] + 12], -3 + 0.6 * i, chor=i > 1); o.p("trabki", f, n, k + 0.3, -4, sala=0.35); o.p("skrzypce", f, [n, n + 12], k + 0.3, -4, sala=0.4); o.p("rogi", f, n - 12, k + 0.3, -5, sala=0.35); o.taiko(f, 1, -5, z=20 + i); o.taiko(f + k / 2, 0.8, -9, "sredni", 0.3, z=i); o.zestaw_perk(f, "s", -3); o.zestaw_perk(f + k / 2, "w", -4)
    o.nagranie(SUS + "cresc_1.5s.wav", z, -5, koniec=True); o.huk(z, 1, gong=True); e = U("zapisani", 1); q = (e - z) / 34
    for f, d, b, ak in ((z, 12 * q, 38, (57, 62, 66, 69)), (z + 12 * q, 6 * q, 43, (59, 62, 67, 71)), (z + 18 * q, 16 * q + 1, 38, (57, 62, 66, 69))): tutti(o, f, d + 0.4, b, ak, 0)
    for f, n, d in ((z, 81, 12), (z + 12 * q, 83, 6), (z + 18 * q, 81, 6), (z + 24 * q, 86, 11)): o.p("trabki", f, n if n < 84 else n - 12, d, -3, sala=0.35); o.p("skrzypce", f, [n, n + 12], d, -3, sala=0.4, pan=0.1); o.g("smyczki", f, n, d, -8, 118, atak=0.01); o.p("rogi", f, n - 12, d, -5, sala=0.35)
    for i, f in enumerate(rowno(z, e, 6)): o.zestaw_perk(f, "sc" if i == 0 else "sw"[i % 2], -2); i % 2 == 0 and o.taiko(f, 0.9, -6, z=30 + i)


def zapisani(W):  # marimba urzędnika w dur i cały mały zespół; klawesyn w przerwach damy; dwie takie same nuty przy 2 i 11; wibrafon Dziewiątki w tonacji drużyny; nieśmiały klarnet; kosmos
    s = "zapisani"; o = Odcinek(U(s, 1) + 2, U(s, 6), 0.08, 2.0, naz="zapisani", blask=(2, 5, 0.2)); W.append(o); b = Z.pieczatka2; c = Z.numery; ile = 16; m = rowno(b + 2, c, ile)
    o.p("wiolonczele_p", b, [38, 50], 6, -5, sala=0.2); o.p("pizz", b, [62, 66, 69], 4, -7, sala=0.2)
    BAS = (50, 45, 47, 43)
    for i, f in enumerate(m):
        t = i // 4; marimba(o, f, ((62, 69, 66, 69), (61, 69, 64, 69), (62, 66, 71, 66), (62, 67, 71, 67))[t][i % 4], -9, blok=i % 2 == 0)
        if i % 2 == 0: o.p("wiolonczele_p", f, BAS[t] if i % 4 == 0 else BAS[t] - 5, 5, -9, sala=0.2)
        else: o.p("pizz", f, ((66, 69), (64, 69), (66, 71), (67, 71))[t], 3, -13, sala=0.2, pan=0.25); o.u("hat", f, 0.5, -24, 0.3)
    [o.g("klawesyn", do("g41") + 1.6 * i - 1, n, 3, -9, 106, 0.3, 0.25) for i, n in enumerate((81, 78, 76, 74))]
    e = U(s, 4); pad(o, c, [43, 50, 59, 62], (e - c) / 2, -14, 0.12); pad(o, c + (e - c) / 2, [45, 52, 57, 61], (e - c) / 2 + 1, -14, 0.12); [(o.p("harfa", c + 4 + 7 * i, [81, 69], 14, -8, sala=0.4, los=0), o.p("glock", c + 4 + 7 * i, 81, 8, -14, sala=0.4, los=0)) for i in (0, 1)]
    o.linia("rogi", [(c + 2, 62, 9), (c + 11, 66, 7), (c + 18, 69, e - c - 18)], -11, sala=0.4, pan=0.25); g = od("g42"); h = do("g42"); k = U(s, 5)
    for f, n, d in ((e, (38, 57, 61, 64, 66), g + 30 - e), (g + 30, (43, 59, 62, 66, 69), h - 2 - g - 30), (h - 2, (38, 57, 62, 64, 66), k - h + 3)): o.g("akbas", f, n[0], d * 0.8, -9, 96, 0, 0.25); o.g("ep", f, list(n[1:]), d, -18, 76, 0.15, 0.35); pad(o, f, [n[0] + 12, *n[1:]], d + 1, -22, 0.25); o.g("szczotki", f, 40, 10, -22, 80, -0.2, 0.2)
    f = e
    for n, d in ((78, 2.5), (76, 1.5), (73, 2)): o.g("wibrafon", f, n, 12, -10, 92, 0.2, 0.5); f += d
    for i, n in enumerate((69, 73, 78)): o.g("wibrafon", h - 1 + 2.2 * i, n, 14, -10, 92, 0.2, 0.5)
    a = od("g43"); z = Z.kosmos; [o.g("klarnet", f, n, d, -13, 88, -0.1, 0.35, atak=0.04) for f, n, d in ((k + 1, 69, 3), (k + 4, 66, a - k + 6))]; [marimba(o, f, n, -13) for f, n in zip(rowno(a + 8, do("g43"), 5), (62, 57, 59, 57, 61))]
    e = U(s, 6); o.nagranie(SUS + "cresc_1.5s.wav", z, -12, koniec=True); o.smyczki(z, [43, 55, 59, 62, 66], e - z + 1, -9, 0.5, 0.08); o.chor(z, [67, 71, 73, 78], e - z + 1, -14, 108, 0.06, 0.7, oo=True); o.p("rogi", z, [55, 62], e - z, -10, 0.8, 0.2, 0.4); o.kotly(z, 43, 0.8, -7); o.nagranie(SUS + "hit_f1.wav", z, -14, dl=0.9, wyl=0.5)
    for i, n in enumerate((55, 59, 62, 66, 69, 71, 73, 78, 81, 83, 85, 90)): o.p("harfa", z + 0.7 * i, n, 14, -11, pan=-0.45 + 0.08 * i, sala=0.5, los=0); i % 2 and o.p("glock", z + 0.7 * i, n if n > 72 else n + 12, 8, -17, sala=0.5)


def nastepny(W):  # ostatni kadr: marimba tik-tak, a po dzwonku A, D, E… czwartą nutą będzie buczek z klatki 0
    s = "zapisani"; o = Odcinek(U(s, 6), S.N - 0.5, 0.10, 1.2, naz="następny"); W.append(o); a = U(s, 6)
    for i, f in enumerate(rowno(a + 1, od("g44") + 14, 3)): marimba(o, f, (50, 57, 50)[i], -10, 6, blok=i == 0)
    f = Z.pytanie + 2; k = (S.N + Z.cyfry - f) / 3  # czwarta nuta wypadłaby dokładnie na buczku
    for i in range(3): o.p("pizz", f + k * i, [T[i], T[i] + 12], 5, -3, pan=-0.15 + 0.12 * i, sala=0.25, los=0); o.p("glock", f + k * i, T[i] + 12, 8, -17, sala=0.3, los=0); o.p("wiolonczele_p", f + k * i, 38 if i % 2 == 0 else 45, 5, -9, sala=0.2)


CZESCI = [okienko, tytul3, druzyna, dziewiatka, odchodzi, brakuje, oddaje, pagorek, jedynka, druzyna_dwoch, zdazymy, tabliczka, skok, razy_dwa, zapisani, nastepny]
SCENY = dict(okienko="waga", tytul3="tytul3 druzyna", druzyna="druzyna", dziewiatka="dziewiec", odchodzi="szalik cisza", brakuje="cisza", oddaje="cisza pagorek", pagorek="pagorek wspomnienie", jedynka="wspomnienie jedenascie", druzyna_dwoch="jedenascie", zdazymy="jedenascie brama", tabliczka="brama waga2", skok="waga2", razy_dwa="waga2 zapisani", zapisani="zapisani", nastepny="zapisani")  # z czego część bierze czas
FALA = {}  # głośność części w czasie: nazwa → funkcja zwracająca [(klatka, dB)]
POZIOM = dict(okienko=4, tytul3=2, druzyna=5, dziewiatka=4, odchodzi=4, brakuje=3, oddaje=1, pagorek=6, jedynka=0, druzyna_dwoch=3, zdazymy=1, tabliczka=4, skok=0, razy_dwa=3, zapisani=3, nastepny=3)  # o ile dB głośniej cała część (bez liczenia jej od nowa)
KATALOG = os.path.join(OD.DOM, "dzwiek", "czesci"); ZNAK = "# ------------------------------------------------------------------ części"


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, zespół, instrumenty albo czas w jej scenach (sam przesuw całej sceny niczego nie zmienia)
    g = lambda p: open(p, encoding="utf-8").read().split(ZNAK)[0].split('"""', 2)[-1]; n = SCENY[c.__name__].split(); a = S.SCENY[n[0]]["od"]; b = S.SCENY[n[-1]]["do"]
    czas = [(k, S.SCENY[k]["od"] - a, S.SCENY[k]["ujecia"], S.SCENY[k]["n"]) for k in n] + [(k, v - a) for k, v in S.ZD.items() if a <= v < b] + [(q["id"], q["od"] - a, q["do"] - a) for q in S.GLOSY if a <= q["od"] < b] + ([S.ZD["cyfry"]] if c is nastepny else [])
    return hashlib.sha1((g(os.path.join(TU, "muzyka.py")) + g(os.path.join(OD.WSP, "muzyka.py")) + inspect.getsource(M.muzyka_instrumenty) + inspect.getsource(c) + repr(czas) + (inspect.getsource(FALA[c.__name__]) if c.__name__ in FALA else "")).encode()).hexdigest()[:12]


def zapisz_analize():  # w całości albo wcale: obok liczy drugi proces, a głosy i efekty czytają ten sam plik
    m = M.muzyka_instrumenty; t = m._AN + str(os.getpid())
    with open(t, "w", encoding="utf-8") as f: json.dump(m._ANALIZA, f, indent=0, sort_keys=True)
    try: os.replace(t, m._AN)
    except OSError: os.remove(t)


def licz(nazwa):  # jedna część → plik z dźwiękiem, początkiem (względem jej pierwszej sceny) i bilansem grup
    c = globals()[nazwa]; M.RND = np.random.default_rng(zlib.crc32(nazwa.encode())); W, B = [], {}; c(W); y = W[0].gotowe(B); a = P(S.SCENY[SCENY[nazwa].split()[0]]["od"])
    if nazwa in FALA: k = FALA[nazwa](); y *= 10 ** (np.interp(W[0].p0 + np.arange(len(y)), [P(x) for x, _ in k], [x for _, x in k])[:, None] / 20)
    os.makedirs(KATALOG, exist_ok=True)
    for p in glob.glob(os.path.join(KATALOG, nazwa + "_????????????.npy*")): os.remove(p)
    p = os.path.join(KATALOG, nazwa + "_" + odcisk(c)); json.dump([W[0].p0 - a, B], open(p + ".npy.json", "w", encoding="utf-8")); np.save(p + ".npy", y.astype(np.float32)); zapisz_analize(); return nazwa


def main(bilans=False):
    brak = [c.__name__ for c in CZESCI if not os.path.exists(os.path.join(KATALOG, c.__name__ + "_" + odcisk(c) + ".npy"))]; print("do policzenia:", " ".join(brak) or "nic", flush=True)
    if len(brak) > 1:
        with ProcessPoolExecutor(2) as e: [print(n, end=" ", flush=True) for n in e.map(licz, brak)]
    elif brak: licz(brak[0])
    m = np.zeros((N, 2)); B = {}
    for c in CZESCI: p = os.path.join(KATALOG, c.__name__ + "_" + odcisk(c) + ".npy"); p0, b = json.load(open(p + ".json", encoding="utf-8")); p0 += P(S.SCENY[SCENY[c.__name__].split()[0]]["od"]); B.update(b); y = np.load(p)[:N - p0]; m[p0:p0 + len(y)] += y * 10 ** (POZIOM[c.__name__] / 20)
    np.save(os.path.join(OD.DOM, "dzwiek", "muzyka_surowa.npy"), m.astype(np.float32))
    e = uniform_filter1d((kwaga(m) ** 2).sum(1), R // 10); print("\nmuzyka: szczyt %.2f; głośność co sekundę:" % np.abs(m).max(), " ".join("%d:%.0f" % (f, -0.691 + 10 * math.log10(e[min(N - 1, P(f + 7))] + 1e-9)) for f in range(0, S.N, 30)))
    if bilans:
        for k, g in B.items(): print("%-14s" % k, "  ".join("%s %.0f" % x for x in sorted(g.items(), key=lambda x: -x[1])))


if __name__ == "__main__":
    licz(sys.argv[2]) if sys.argv[1:2] == ["czesc"] else main("bilans" in sys.argv)
