# -*- coding: utf-8 -*-
"""Tor strzału premium MIDAS PAW (`midas`). Składa go gra.py do piątego nagrania (crycket11_pojedynki5.ogg).

Bez generatora: synteza (synteza.py, „dwunasta runda”), prawdziwe instrumenty na CC0 (krolewskie.py, `midas_…`: blacha, kotły, chór, wielki gong, dzwonki wietrzne, miseczka z Nepalu), nagrania, które już były
w `oryginaly/`, i głos króla policzony na tym komputerze (z_filmu.py, `mi_…`). Chwile czyta wprost z zrodla/pojedynek/Ataki/midas/Plan.luau (i kręgi murawy ze Strzal.luau): gdy autor strzału coś przesunie, wystarczy złożyć tor od nowa.

Pomysł: CZEGO DOTKNIE ŁAPA, TO DZWONI ZŁOTEM. Wszystko jest w G, a napięcie robi wysokość, nie głośność:
dong na piłce G → opuszki na niebie C D E Fis → cała łapa: G-dur → pieczęć: wielki gong G → cztery pchnięcia G A H Cis → zamach na A7 i pół oddechu ciszy → ostatnie pchnięcie D → (gol) Es F G razem z napisem GOAL!, a po pstryknięciu największy G-dur.
OKRZYK 「黄金の肉球！」 jest rozcięty tak, żeby „łapa” przyszła dopiero, gdy łapa dotknie piłki: 「黄金の…」 DONG 「…肉球！」.
DESZCZ MONET i SKORUPY dzwonią dokładnie wtedy, gdy w obrazie uderzają o ziemię: chwile, miejsce i prędkość czyta z DaneRuchu.luau (ta sama symulacja z Blendera, którą rysuje gra).
Pstryknięcie pada z ciszy: od napisu GOAL! do pstryknięcia milkną też trybuny i bramkarz, który stoi zamieniony w posąg (CISZE w Dzwiek.luau).
"""
import re

import numpy as np

import gra
from gra import L, noga, okrzyk
from gra_runda5 import ATAKI, _final, bum
from kiedy import w

FINAL = {"midas": _final("midas")}
OKRZYK = "film_mi_okrzyk"


def zeg(gol):
    """chwila sceny → czas gry tego strzału: po golu dłuższy finał (FINAL)"""
    return gra.zegar(FINAL["midas"] if gol else 0.0, gra.wolne("midas"))


# ------------------------------------------------------------------ chwile z planu strzału
def _plan():
    """nazwa → chwila sceny albo lista chwil"""
    kod = (ATAKI / "midas" / "Plan.luau").read_text(encoding="utf-8").replace("Czas.U1", "3.10").replace("Czas.KON", "5.00")
    kod = re.sub(r"--[^\n]*", "", kod[kod.index("return {"):])
    p = {n: float(v) for n, v in re.findall(r"\b([A-Z][A-Z_0-9]+) = ([\d.]+)", kod)}
    p |= {n: [float(x) for x in v.split(",")] for n, v in re.findall(r"\b([A-Z]+) = \{ ([\d., ]+) \}", kod)}
    strzal = re.search(r"local KREGI = \{ ([\d., ]+) \}", (ATAKI / "midas" / "Strzal.luau").read_text(encoding="utf-8"))
    p["KREGI"] = [float(x) for x in strzal.group(1).split(",")]  # promienie złotych kręgów na murawie
    return p


M = _plan()
OP = M["OPUSZKI"][0]
assert abs(M["LAPA"] - OP - 0.29) < 0.02 and all(abs(b - a - 0.07) < 0.02 for a, b in zip(M["OPUSZKI"], M["OPUSZKI"][1:])), "Plan.luau: inny rytm opuszek, popraw midas_akord w krolewskie.py"
assert abs(gra.NG - gra.G - 0.40) < 0.02, "Tempo.luau: napis GOAL! nie jest już 0,40 s po siatce, popraw midas_gol w krolewskie.py i syn_szron_zloty"


def _uderzenia(nazwa):
    """kiedy bryły z DaneRuchu.luau uderzają o ziemię: (sekunda sceny od początku ruchu, numer bryły, prędkość w studach na sekundę, gdzie: ujemne z lewej strony ekranu)"""
    kod = (ATAKI / "midas" / "DaneRuchu.luau").read_text(encoding="utf-8")
    a, b = (float(x) for x in re.search(r"KROK = (\d+) / (\d+)", kod).groups())
    kod = kod[kod.index(nazwa + " = {"):]
    lo, zak = ([float(x) for x in re.search(rf"\b{n} = V\(([^)]*)\)", kod).group(1).split(",")] for n in ("LO", "ZAK"))
    cyfra = lambda z: ord(z) - (35 if ord(z) < 92 else 36)  # noqa: E731  tak samo czyta Strzal.luau
    out = []
    for i, s in enumerate(re.findall(r'"([^"]{40,})"', kod[kod.index("tory = {"): kod.index("\n\t\t}", kod.index("tory = {"))])):
        x, y = (np.array([lo[k] + zak[k] / 8280 * (91 * cyfra(s[j + 2 * k]) + cyfra(s[j + 2 * k + 1])) for j in range(0, len(s), 10)]) for k in (0, 1))
        v = np.diff(y) / (a / b)
        out += [(j * a / b, i, float(-v[j - 1]), float(x[j])) for j in range(1, len(v)) if v[j - 1] < -2.5 and v[j] - v[j - 1] > 3.5]  # spadała i nagle przestała
    return sorted(out)


# ------------------------------------------------------------------ głosy złota
TON = 2 ** (1 / 12)
PENTA = (0, 2, 4, 7, 9, 12, 14, 16)  # monety grają tylko G A H D E, więc deszcz jest zawsze w akordzie
STOPNIE = (0, 2, 4, 6)  # cztery pchnięcia: G A H Cis


def muzyka(t, nazwa, db, **o):
    """stereo z krolewskie.py; chwila t to pierwsze uderzenie"""
    o = {"od": 0.018, "wejscie": 0.001, "wyjscie": 0.1, "rowno": True, "nad": True, **o}
    return [w(t, f"krol_midas_{nazwa}_l", db, pan=-1, **o), w(t, f"krol_midas_{nazwa}_p", db, pan=1, **o)]


def brzdek(t, db, n=0, **o):
    """jedna moneta; n: ile półtonów nad G6"""
    return w(t, "syn_brzdek", db, **{"od": 0.0, "tempo": TON ** n, "wejscie": 0.0003, "wyjscie": 0.05, "pan": 0.0, **o})


def garsc(t, db, n=0, **o):
    return w(t, "syn_garsc", db, **{"od": 0.0, "tempo": TON ** n, "wejscie": 0.0003, "wyjscie": 0.1, "pan": 0.0, **o})


def dong(t, db, n=0, **o):
    """wielka złota misa; n: ile półtonów nad G3"""
    return w(t, "syn_dong_zloty", db, **{"od": 0.0, "tempo": TON ** n, "gora": 0.3, "wejscie": 0.0005, "wyjscie": 0.5, "pan": 0.0, "nad": True, **o})


def dzyn(t, db, n=0, **o):
    """czysty dzwonek; n: ile półtonów nad C6"""
    return w(t, "syn_ting", db, **{"od": 0.0, "do": 0.45, "tempo": TON ** n, "wejscie": 0.0003, "wyjscie": 0.15, "pan": 0.0, "nad": True, **o})


def syn(t, nazwa, db, **o):
    """dźwięk z synteza.py, którego sekunda 0 ma wypaść w chwili t"""
    return w(t, "syn_" + nazwa, db, **{"od": 0.0, "rowno": True, "wejscie": 0.0005, "wyjscie": 0.08, "pan": 0.0, **o})


def krol(t, co, db, **o):
    """głos króla: smiech, nya, au, wzdech"""
    return w(t, "film_mi_" + co, db, **{"od": 0.0, "rowno": True, "dol": 110, "gora": 0.35, "sala": 0.12, "wejscie": 0.002, "wyjscie": 0.03, "pan": -0.1, "nad": True, "bez_ciszy": True, **o})


# ------------------------------------------------------------------ Midas Paw
def midas(gol):
    c = zeg(gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in M.items() if n != "KREGI"}  # wszystko w czasie gry
    lista = [okrzyk(0.0, 0.635, plik=OKRZYK, t=0.176, db=4, wyjscie=0.02), okrzyk(0.635, 1.313, plik=OKRZYK, t=m["DOTYK"] + 0.058, db=11, wytnij=(0.900, 0.952), wyjscie=0.03)]

    # 1. Złote kostki zlatują się do łapy: dzwonki w górę i coraz wyższe monety, na końcu „ching” gotowej rękawicy
    lista += muzyka(m["ZBIERA"], "dzwonki", 1, nad=False) + [brzdek(c(M["ZBIERA"] + 0.06 + (M["REKAWICA"] - M["ZBIERA"] - 0.10) * i / 6), -9 + i, PENTA[i], pan=0.5 * (-1) ** i * (1 - i / 7)) for i in range(7)]
    lista += [syn(m["REKAWICA"] - 0.045, "ching", 0, nad=True, wyjscie=0.3), dzyn(m["REKAWICA"], -3, 7)]
    # 2. Wyskok i łapa na piłce: DONG; po murawie rozchodzi się pięć złotych kręgów
    lista += [w(m["SKOK"] + 0.13, "syn_fiu", -7, od=0.0, wspak=True, koniec=True, tempo=1.3, wejscie=0.02, wyjscie=0.02, pan=-0.2)]
    d = m["DOTYK"]
    lista += [dong(d, 6, nad=False, wyjscie=0.8, do=1.1), w(d, "br_lapa", -2, cieplo=0.9, gora=0.6, do=0.3, nad=True), garsc(d + 0.004, -4, 0)] + muzyka(d, "blaszki", -4, nad=False)  # metal cichnie pod głosem: głośniejszy zagłuszał 「肉」 i słychać było 「地球」
    lista += [garsc(c(M["DOTYK"] + 0.02 + 0.078 * (r - 1.5)) + 0.03, -3 - 0.8 * i, (0, 2, 4, 7, 9)[i], pan=(0.15 + 0.13 * i) * (-1) ** i, do=0.30) for i, r in enumerate(M["KREGI"])]
    # 3. Kopnięcie: piłka jest ze złota, a za nią biegną klocki murawy
    k = m["KOP"]
    lista += [noga(9), dong(k, -1, 12, do=0.5, nad=False), garsc(k + 0.01, 2, 0)] + muzyka(k, "blaszki", -4, nad=False)
    lista += [w(k + 0.10, "sonic_przelot", 2, cieplo=0.5, gora=0.3, tempo=1.05, do=0.50, wyjscie=0.15, pan=0.0)]
    a, b = c(M["KOP"] + 0.14), m["PODUSZKA"] - 0.02
    lista += [brzdek(a + (b - a) * (i / 11) ** 0.9, -9 + 0.25 * i, PENTA[(3 * i) % 5] + (5 if i > 7 else 0), pan=-0.35 + 0.06 * i, do=0.22) for i in range(12)]
    # 4. Piłka uderza w niebo („tum”), cztery opuszki coraz wyżej i cała łapa: złoty akord.
    # W tym czasie bramkarz krzyczy nazwę obrony: nic tu nie jest `nad`, a ogon akordu jest o 6 dB ciszej, bo inaczej z „Lucky Fortress” zostaje „Gucky Mordor”
    t = m["PODUSZKA"]
    lista += [syn(t, "opuszka", 2, tempo=0.5, cieplo=0.5, wyjscie=0.15), w(t, "br_uderzenie", -1, do=0.35, tempo=0.9, cieplo=1.0, gora=0.4, stlum=900, wyjscie=0.2)]
    for i, t in enumerate(m["OPUSZKI"]):
        lista += [syn(t, "opuszka", 3 + 1.5 * i, tempo=TON ** STOPNIE[i], bez_ciszy=True, pan=(-0.35, 0.2, -0.15, 0.35)[i]), w(t, "tusz_pieczec", 1 + 1.5 * i, bez_ciszy=True, do=0.25, tempo=1.15 + 0.08 * i, cieplo=0.6, pan=(-0.35, 0.2, -0.15, 0.35)[i])]
    q = 0.018 + m["LAPA"] - m["OPUSZKI"][0]  # tyle sekund pliku trwa bieg czterech nut
    lista += muzyka(m["OPUSZKI"][0], "akord", 8, do=q + 0.30, wyjscie=0.18, bez_ciszy=True, nad=False) + muzyka(m["LAPA"] + 0.105, "akord", 1, od=q + 0.105, wejscie=0.15, nad=False)
    lista += [dong(m["LAPA"], 4, 0, nad=False), garsc(m["LAPA"] + 0.01, 5, 7)]
    # 5. Zamach, świst w dół i PIECZĘĆ
    z = m["UDERZA"]
    lista += [w(z - 0.003, "syn_spada", 5, od=0.0, koniec=True, gora=0.3, tempo=0.68 / (z - m["COFA"]), wejscie=0.005, wyjscie=0.004, bez_ciszy=True, nad=True)]
    lista += muzyka(z, "pieczec", 8, wyjscie=0.8) + bum(z, 3) + [dong(z, 3, 0), garsc(z + 0.14, 3, 0, pan=-0.35), garsc(z + 0.23, 1, 4, pan=0.4), garsc(z + 0.33, -2, 7, pan=0.05)]  # monety prószą dopiero, gdy blacha odsłoni miejsce
    # 6. Cztery pchnięcia, każde o ton wyżej: blacha, metal i garść monet
    for i, (t, n) in enumerate(zip(m["BICIA"], STOPNIE)):
        lista += muzyka(t, f"pch{i + 1}", (-1, 4, 4.5, 5)[i]) + [dong(t, (-2, 3, 3.5, 4)[i], n, do=0.9 * TON ** n), garsc(t + 0.012, (-3, 0, 1, 2)[i], n, pan=(-0.3, 0.3, -0.35, 0.35)[i]), w(t, "br_uderzenie", (-8, -3, -3, -2)[i], do=0.5, tempo=1.15, cieplo=0.9, gora=1.0, wyjscie=0.25, pan=L)]
    # 7. Wielki zamach: napięcie rośnie razem z kręcącą się monetą, pół oddechu ciszy i ostatnie pchnięcie
    q = m["PRZEBIJA"]
    lista += muzyka(q - 0.07 - 0.47, "zamach", 4, bez_ciszy=True, wyjscie=0.004) + [w(q - 0.07, "syn_moneta", 1, od=0.0, do=0.46, koniec=True, bez_ciszy=True, wejscie=0.10, wyjscie=0.01)]
    sl = 0 if gol else -5  # w obronie to pchnięcie jest słabsze: 0,08 s później słychać, że pękło złoto, a nie obrona
    lista += muzyka(q, "pch5", 7 + sl) + [dong(q, 4 + sl, 7), w(q, "br_uderzenie", 3 + sl, do=0.7, tempo=0.95, cieplo=1.0, gora=1.0, wyjscie=0.4, nad=True), garsc(q + 0.01, 4 + sl, 7)] + muzyka(q, "blaszki", 1 + sl)
    return lista + (_gol(c, m) if gol else _obrona(c, m))


def _gol(c, m):
    G, NG, PS, MO = m["SIATKA"], c(11.72), m["PSTRYK"], m["MONETA"]  # NG: napis GOAL! (Czas.NAPIS)
    # siatka zamarza w złoto: metaliczne szronienie, które zatrzaskuje się razem z napisem
    lista = [w(G, "siatka", 0, od=0.30, pan=0.2, nad=True), w(G, "lapa_uderzenie", 1, od=0.09, do=0.8, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=0.15), dong(G, 1, -4, do=0.8), syn(G + 0.002, "szron_zloty", 7, nad=True, wyjscie=0.4)] + muzyka(G, "szron", 6, wyjscie=0.6) + muzyka(G, "gol", 7, do=0.018 + PS - 0.09 - G, wyjscie=0.25, bez_ciszy=True)
    # bramkarz zamienia się w posąg: pięć „ting” od stóp do uszu, G B C F G
    lista += [dzyn(m["POSAG"] + (m["POSAG_CALY"] - m["POSAG"]) * i / 4, 1 + i, (-5, -2, 0, 5, 7)[i], pan=0.12 * (-1) ** i, sala=0.12) for i in range(5)]
    lista += [garsc(NG + 0.01, 3, 0, pan=0.2)]
    # kotek ląduje i śmieje się: wszystko poszło tak, jak zaplanował
    lista += [w(m["KOT_LADUJE"], "krok", 0, tempo=0.9, pan=-0.1, nad=True), krol(m["KOT_LADUJE"] + 0.035, "smiech", 9)]
    # PSTRYK! Z ciszy: palce i zaraz potem (0,055 s) pęknięcie i największy akord strzału
    W = PS + 0.055
    lista += [syn(PS - 0.028, "pstryk", 8, gora=0.5, nad=True, bez_ciszy=True), syn(W - 0.008, "trzask_zlota", 5, nad=True), w(W, "sonic_pekniecie", 3, do=0.7, tempo=1.1, cieplo=0.8, gora=0.5, wyjscie=0.4, nad=True)]
    lista += muzyka(W, "final", 9, wyjscie=0.6) + muzyka(W, "blaszki", 3) + [garsc(W, 3, 0, pan=-0.35), garsc(W + 0.04, 2, 4, pan=0.35), garsc(W + 0.10, 1, 7, pan=-0.1), syn(W + 0.03, "sypie", 1, tempo=0.9, pan=0.1)]
    # deszcz monet: każda dzwoni wtedy, gdy w obrazie spada na ziemię; szybsze głośniej
    for s, i, v, x in _uderzenia("MONETY"):
        t = c(M["PSTRYK"] + s)
        if t < c(gra.KONIEC_SCENY) - 0.15:
            lista.append(brzdek(t, -12 + 7 * min(1, v / 24) - 3 * (MO - 0.02 < t < MO + 0.30), PENTA[(5 * i + i // 7) % 8] - 5 * (i % 3 == 0), pan=float(np.clip(x / 9, -0.8, 0.8))))
    # jedna spada mu prosto na dłoń: czyste „ding”, małe drugie odbicie i zadowolony mruk
    lista += muzyka(MO, "kling", 10, wyjscie=0.5) + [dzyn(c(M["MONETA"] + 0.30), 0, 7)]
    return lista + [w(MO + 0.16, "mruk_b", 6, od=1.56, do=2.85, tempo=1.5, dol=400, gora=1.0, mocno=3, wejscie=0.05, wyjscie=0.35, pan=-0.1, nad=True)]  # dol: mruczenie leży niżej, niż gra telefon, więc zostaje sama jego góra


def _obrona(c, m):
    PE, KO, PO = m["PEKA"], m["KORONA"], m["POPRAWIA"]
    # przez złoto idzie pęknięcie, a dong, który tak dumnie szedł w górę, zjeżdża w dół
    lista = [syn(PE, "trzask_zlota", 9, gora=0.4, nad=True), w(PE + 0.01, "syn_dong_zloty", -1, od=0.0, slizg=(1.5, 0.6), wejscie=0.002, wyjscie=0.4)]
    # kawałki skorupy uderzają o ziemię i odbijają się: ciężkie, matowe „klonk”
    lista += [w(c(M["OPADA"] + s), "syn_skorupa", -7 + 9 * min(1, v / 18), od=0.0, tempo=(0.72, 1.0, 0.85, 1.2, 0.78, 1.35, 0.92)[i % 7], cieplo=0.4, gora=0.4, wejscie=0.0005, wyjscie=0.1, pan=float(np.clip(x / 8, -0.7, 0.7))) for s, i, v, x in _uderzenia("SKORUPY")]
    # kotek ląduje na łapach: „mia?”; złota rękawica rozsypuje się na łapie
    lista += [w(m["SPADL"], "krok", 4, tempo=0.85, pan=-0.2), w(m["SPADL"] + 0.05, "krok", 1, tempo=1.0, pan=-0.05), krol(m["SPADL"] + 0.17, "nya", 8)]
    lista += [syn(m["GOLA_LAPA"], "sypie", 0, wyjscie=0.2, pan=-0.1)] + muzyka(m["GOLA_LAPA"], "blaszki", -6)
    # BONK: kawałek skorupy trafia w koronę, korona zjeżdża na oczy
    lista += [syn(KO, "bonk", 9, nad=True, gora=0.4, wyjscie=0.1), w(KO, "syn_skorupa", 0, od=0.0, tempo=1.7, wejscie=0.0005, wyjscie=0.1, nad=True), dzyn(KO + 0.004, 0, -4, slizg=(1.0, 0.8)), krol(KO + 0.045, "au", 7)]
    lista += [w(c(M["KORONA"] + 0.786), "syn_skorupa", -5, od=0.0, tempo=1.7, wejscie=0.0005, wyjscie=0.1, pan=0.4), w(c(M["KORONA"] + 1.196), "syn_skorupa", -10, od=0.0, tempo=1.75, wejscie=0.0005, wyjscie=0.1, pan=0.5)]  # odskakuje jeszcze dwa razy
    # mina mu zrzednie; poprawia koronę: ciche „tink”, westchnienie i jedno skromne pizzicato
    lista += muzyka(PO - 0.40, "ojej", 2, wyjscie=0.2)
    return lista + [dzyn(PO, 3, 7), krol(PO + 0.09, "wzdech", 3)]


STRZELCY = {"midas": midas}
BRAMKARZE = {}
KONIEC_OBRONY = {"midas": 8.80}
PRZED_STRZALEM = {"midas": 0}  # głośności przygotowania są wpisane wprost
CEL = {"midas_Gol": -18.2, "midas_Obrona": -19.5}
WIELKIE = {  # własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim)
    "midas": lambda gol: [(zeg(gol)(M["DOTYK"]), 0.25), (zeg(gol)(M["LAPA"]), 0.5), (zeg(gol)(M["PRZEBIJA"]), 0.0), *((zeg(gol)(x), 0.35) for x in M["BICIA"][1:])]
    + ([(zeg(gol)(M["PSTRYK"]), 0.0), (zeg(gol)(M["MONETA"]), 0.30)] if gol else [(zeg(gol)(M["KORONA"]), 0.25), (zeg(gol)(M["POPRAWIA"]), 0.35)]),
}
