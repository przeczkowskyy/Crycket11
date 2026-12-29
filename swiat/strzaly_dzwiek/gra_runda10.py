# -*- coding: utf-8 -*-
"""Tor strzału RED THREAD (`bracia`), pewnej nagrody za 77 goli. Składa go gra.py do piątego nagrania (crycket11_pojedynki5.ogg).

Bez generatora i bez głosów z filmu: synteza (synteza.py, „trzynasta runda”) i kilka uderzeń, które już były w `oryginaly/`.
Chwile czyta wprost z zrodla/pojedynek/Ataki/bracia/Plan.luau: gdy autor strzału coś przesunie, wystarczy złożyć tor od nowa.

Pomysł: NITKA TO STRUNA. Za każdym razem, gdy się napina, dzwoni, a melodię prowadzi wysokość, nie głośność:
„RED!!” i barwy zjeżdżają jak zatrzymana taśma → samotne A w ciszy (ktoś złapał szalik) → odpowiedź brata, gruba kwinta A E → jęk naciągniętej nitki, gdy kotek krąży →
„THREAD!!” i pierwszy pełny akord a-moll razem z kopnięciem → struny biegną w górę i splatają się w głowę wielkiego kota, która ryczy → trzy pociągnięcia A C D, bracia wołają na zmianę →
(gol) nitka obiega bramkę, węzeł i barwy wracają: ta sama taśma rusza i otwiera się w C-dur; piątka: obaj wołają naraz i zgodnie z akordem
(obrona) struna puszcza i zjeżdża w dół, motek dudni po trawie, dwa zakręcone miauknięcia; barwy wracają po cichu i jeszcze raz samotne A: nitka jest cała.
"""
import re

import gra
from gra import L
from gra_runda5 import ATAKI, _final, bum, smig
from kiedy import w

FINAL = {"bracia": _final("bracia")}
TON = 2 ** (1 / 12)


def zeg(gol):
    """chwila sceny → czas gry tego strzału: po golu dłuższy finał (FINAL)"""
    return gra.zegar(FINAL["bracia"] if gol else 0.0, gra.wolne("bracia"))


# ------------------------------------------------------------------ chwile z planu strzału
def _plan():
    kod = re.sub(r"--[^\n]*", "", (ATAKI / "bracia" / "Plan.luau").read_text(encoding="utf-8")).replace("Czas.U1", "3.10")
    p = {n: float(v) for n, v in re.findall(r"\b([A-Z][A-Z_0-9]+) = ([\d.]+)", kod[kod.index("local P = {"): kod.index("P.WYS")])}
    p["STAJE"] = float(re.search(r"local STAJE, MR = ([\d.]+)", kod).group(1))  # (obrona) motek staje
    strzal = (ATAKI / "bracia" / "Strzal.luau").read_text(encoding="utf-8")
    p["CIAGNA"] = [7.35 + float(x) for x in re.findall(r"Czas\.BOJ \+ ([\d.]+)", re.search(r"local PCHNIECIA = \{([^}]*)\}", strzal).group(1))]
    p["DZIEN_OBR"] = float(re.search(r"Czas\.DZIEN or ([\d.]+) \+ FINAL", (ATAKI.parent / "Wspolne" / "Tempo.luau").read_text(encoding="utf-8")).group(1))  # (obrona) kiedy wracają barwy
    p["DZIEN"] = float(re.search(r"(?m)^\s*DZIEN = ([\d.]+)", (ATAKI / "bracia" / "StylAtaku.luau").read_text(encoding="utf-8")).group(1))
    return p


M = _plan()
assert len(M["CIAGNA"]) == 3 and M["NAPIETY"] < M["OCZY"] < M["SZARPIE"] < M["LADUJE"] < M["KOP"] < M["GLOWA"], "Plan.luau: inna kolejność chwil, popraw gra_runda10.py"


# ------------------------------------------------------------------ głosy nitki
def syn(t, nazwa, db, **o):
    """dźwięk z synteza.py, którego sekunda 0 ma wypaść w chwili t"""
    return w(t, "syn_" + nazwa, db, **{"od": 0.0, "rowno": True, "wejscie": 0.0005, "wyjscie": 0.08, "pan": 0.0, **o})


def nuta(t, db, n=0, **o):
    """napięta nitka; n: ile półtonów nad A4"""
    return syn(t, "nitka", db, **{"tempo": TON ** n, "wyjscie": 0.25, **o})


def ciagnie(t, db, n=0, **o):
    """gruba struna w kwincie, za którą ktoś szarpnął; n: ile półtonów nad A3"""
    return syn(t, "szarpniecie", db, **{"tempo": TON ** n, "gora": 0.3, "wyjscie": 0.3, "nad": True, **o})


def akord(t, db, nuty, co=0.011, **o):
    """struny jedna po drugiej, jak od przeciągnięcia łapą"""
    return [nuta(t + co * i, db - 1.2 * (len(nuty) - 1 - i) ** 0.5, n, pan=(-0.35, 0.3, -0.15, 0.2, 0.0)[i % 5], nad=True, **o) for i, n in enumerate(nuty)]


def bieg(a, b, db0, db1, nuty, pan0=-0.5, pan1=0.5, **o):
    """nuty biegną równo od chwili a do b, coraz głośniej i z jednej strony na drugą"""
    n = len(nuty) - 1
    return [nuta(a + (b - a) * i / n, db0 + (db1 - db0) * i / n, x, do=0.45, pan=pan0 + (pan1 - pan0) * i / n, **o) for i, x in enumerate(nuty)]


def kot(t, co, db, **o):
    """głos jednego z braci: mia_rudy, mia_czarny, mia_razem, zawrot_…"""
    return syn(t, co, db, **{"dol": 150, "gora": 0.3, "sala": 0.10, "wyjscie": 0.03, "nad": True, "bez_ciszy": True, **o})


def slowo(t, co, db, **o):
    """„RED!!” albo „THREAD!!” od chwili t. Bez pogłosu: w nim gubi się krótkie D i z „red” robi się „ring” (sprawdzone rozpoznawaniem mowy)"""
    return syn(t, co, db, **{"glos": True, "dol": 110, "wejscie": 0.002, "wyjscie": 0.02, "bez_ciszy": True, **o})


RUDY, CZARNY = 0.22, -0.28  # z której strony kadru słychać którego brata


# ------------------------------------------------------------------ Red Thread
def bracia(gol):
    c = zeg(gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in M.items()}  # wszystko w czasie gry
    # 1. „RED!!”, a barwy uciekają ze świata; szalik leci w ciemność
    lista = [slowo(0.17, "red", 8, gora=0.35)]  # nie wcześniej: tyle klient potrzebuje, żeby odtwarzacz ruszył równo ze sceną
    lista += [syn(0.20, "szarosc", -11, tempo=1.25, wejscie=0.05, bez_ciszy=True), smig(m["RZUT"] + 0.06, -13, tempo=1.6, pan=-0.25)]
    # 2. Staje w powietrzu: samotne A. Dwoje oczu w ciemności
    n = m["NAPIETY"]
    lista += [nuta(n + 0.02, 3, 0, pan=-0.35, sala=0.10, nad=True), syn(m["OCZY"] + 0.03, "oczy", -11, pan=-0.45)]
    # 3. Brat ciągnie: odpowiedź o oktawę niżej, mruknięcie i zdziwione „mia!” kotka, który właśnie poleciał
    s = m["SZARPIE"]
    lista += [ciagnie(s, 6, 0, pan=-0.25), w(s, "br_uderzenie", -5, do=0.4, tempo=1.2, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=-0.3), kot(s + 0.055, "mia_rudy", 0, tempo=1.18, pan=0.15)]
    # młot: nitka jęczy coraz wyżej, a kotek śmiga raz z jednej, raz z drugiej strony
    d = m["LADUJE"]
    lista += [syn(d - 0.01, "naciag", -1, rowno=False, koniec=True, tempo=0.72 / (d - m["MLOT"] - 0.01), wyjscie=0.004)]
    lista += [smig(c(2.40), -3, tempo=1.7, pan=-0.6), smig(c(2.66), -1, tempo=1.9, pan=0.6), smig(c(2.86), -1, tempo=2.1, pan=-0.3)]
    lista += [w(d, "krok", -1, tempo=0.95, pan=RUDY), w(d + 0.03, "krok", -2, tempo=0.8, pan=CZARNY)]
    # 4. Naciągnięty szalik podrzuca piłkę: struna E i „pok”; potem wdech przed kopnięciem
    u = m["PODBIJA"]
    lista += [nuta(u, 3, 7, nad=True, do=0.6), w(u, "odbicie", -1, tempo=1.2, cieplo=0.8, gora=0.5, do=0.3, nad=True)]
    # 5. „THREAD!!” i obaj kopią naraz: TH i R są tuż przed kopnięciem, a szerokie E pada razem z nim. Pod słowem gra tylko kopnięcie i cicha struna; pełny akord wchodzi, gdy nitka zaczyna się splatać.
    # To słowo nie jest `glos`: okrzyk na początku (RED) kończy się przed kopnięciem, a to część uderzenia, więc bramkarz zaczyna swój okrzyk normalnie (Dzwiek.luau CISZE ścisza go tylko na to słowo)
    k = m["KOP"]
    lista += [w(k - 0.20, "syn_nitka", -9, od=0.0, do=0.34, tempo=TON ** 12, wspak=True, koniec=True, wejscie=0.05, wyjscie=0.004)]
    lista += [slowo(k - 0.21, "thread", 9, glos=False, nad=True)]
    lista += [w(k, "kopniecie", 5, od=0.115, do=0.40, cieplo=1.0, gora=0.4, wejscie=0.004, pan=RUDY, nad=True), w(k + 0.014, "kopniecie", 2, od=0.115, do=0.40, tempo=0.88, cieplo=1.0, gora=0.2, wejscie=0.004, pan=CZARNY, nad=True)]
    lista += [syn(k, "szarpniecie", -10, do=0.40, wyjscie=0.1), syn(k, "upadek", -13, gora=0.3, do=0.9, wyjscie=0.5)] + [ciagnie(m["SPLATA"] + 0.06, 2, 0)] + akord(m["SPLATA"] + 0.064, 1, (-5, 0, 3, 7, 12))
    # 6. Nitka splata się w głowę wielkiego kota: struny biegną w górę coraz gęściej. W tym czasie bramkarz krzyczy nazwę obrony, więc nic tu nie jest `nad`
    a, b = m["SPLATA"], m["GLOWA"]
    NUTY = (-12, -9, -7, -5, -2, 0, 3, 5, 7, 10, 12, 15)
    lista += [nuta(a + (b - a) * (i / 11) ** 0.8, -9 + 0.45 * i, x, do=0.4, pan=0.55 * (-1) ** i * (1 - i / 14)) for i, x in enumerate(NUTY)]
    lista += [w(a, "nitka_nawija", -10, od=0.0, do=b - a + 0.1, tempo=1.2, wejscie=0.05, wyjscie=0.1, pan=-0.1)]
    r = gra.K - 0.46  # ryk rozwija się 0,36 s i ma szczyt przy zderzeniu
    lista += [syn(r, "glowa_kota", 6, gora=0.3, wyjscie=0.25, nad=True)]
    # 7. Zderzenie i siłowanie: trzy pociągnięcia, za każdym razem wyżej; bracia wołają na zmianę
    lista += bum(gra.K, 3) + [ciagnie(gra.K, 2, -5), w(gra.K + 0.01, "skala_klap", -4, do=0.5, tempo=1.1, cieplo=0.8, wyjscie=0.2, nad=True)]
    lista += [w(c(6.45), "nitka_zacisk_b", -9, od=0.75, do=1.35, tempo=1.1, gora=0.6, wejscie=0.03, wyjscie=0.2, pan=L)]
    for i, (t, x) in enumerate(zip(m["CIAGNA"], (0, 3, 5))):
        lista += [w(t - 0.004, "nitka_zacisk_b", -8 + i, od=0.95, do=1.30, tempo=1.2 + 0.12 * i, gora=0.6, koniec=True, wejscie=0.05, wyjscie=0.01, bez_ciszy=True, pan=L)]
        lista += [ciagnie(t, 2 + 1.5 * i, x, do=0.75), w(t, "br_uderzenie", -4 + i, do=0.45, tempo=1.1, cieplo=1.0, gora=0.9, wyjscie=0.2, pan=L)] + akord(t + 0.004, -4 + 1.5 * i, (x, x + 7, x + 12), do=0.7)
        lista += [kot(t + 0.02, ("mia_rudy", "mia_czarny", "mia_rudy")[i], (-6, -4, -5)[i], tempo=(1.0, 1.0, 1.12)[i], pan=(RUDY, CZARNY, RUDY)[i], bez_ciszy=False)]
    lista += [kot(m["CIAGNA"][2] + 0.035, "mia_czarny", -4, tempo=1.12, pan=CZARNY, bez_ciszy=False)]
    # ostatnie: razem i najwyżej
    q = gra.PEK
    sl = 0 if gol else -4  # w obronie słabiej: zaraz okaże się, że nitka puściła
    lista += [ciagnie(q, 5 + sl, 7, do=0.6), w(q, "br_uderzenie", 1 + sl, do=0.6, tempo=0.95, cieplo=1.0, gora=1.0, wyjscie=0.3, nad=True)] + akord(q + 0.004, 2 + sl, (7, 12, 14, 19), do=0.6)
    return lista + (_gol(c, m) if gol else _obrona(c, m))


def _gol(c, m):
    KR, G, D = c(10.92), c(11.32), m["DZIEN"]
    # głowa kota przegryza obronę: drugi ryk kończy się kłapnięciem
    lista = [syn(KR - 0.36, "glowa_kota", 3, od=0.10, do=0.62, tempo=1.35, gora=0.3, wyjscie=0.06, nad=True, bez_ciszy=True)] + bum(KR, 4) + [w(KR, "skala_klap", 2, do=0.5, tempo=1.25, cieplo=0.8, gora=0.5, wyjscie=0.2, nad=True), ciagnie(KR, 3, 0, do=0.5)]
    # piłka w siatce, a nitka obiega bramkę: pentatonika C-dur pod górę; „fwip, fwip” i węzeł
    lista += [w(G, "siatka", 4, od=0.30, pan=0.2, nad=True), w(G, "lapa_uderzenie", 4, od=0.09, do=0.7, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.15, nad=True), ciagnie(G, 0, 3, do=0.5)]
    lista += bieg(m["OWIJA"] + 0.02, m["KOKARDA"] - 0.03, -3, 1, (3, 5, 7, 10, 12, 15, 17, 19, 22), nad=True)
    lista += [syn(m["KOKARDA"] - 0.170, "kokarda", 2, wyjscie=0.2, nad=True, bez_ciszy=True)]
    # barwy wracają: szczyt w chwili, gdy kolor rusza od bramki
    lista += [syn(D - 0.36, "barwy", 8, gora=0.3, wyjscie=0.6, nad=True, bez_ciszy=True), syn(D + 0.02, "iskry", -9, do=1.4, tempo=1.1, wyjscie=0.6, pan=0.3)]
    # bracia zeskakują, każdy woła po swojemu, i przybijają piątkę
    a, b, p = c(11.92), c(12.00), m["PIATKA"]
    lista += [w(a, "krok", 1, tempo=0.95, pan=RUDY, nad=True), w(b, "krok", 1, tempo=0.8, pan=CZARNY, nad=True), kot(a + 0.05, "mia_rudy", 3, pan=RUDY), kot(b + 0.16, "mia_czarny", 4, pan=CZARNY)]
    lista += [w(p, "br_klasniecie", 5, do=0.4, tempo=1.15, cieplo=0.8, gora=1.0, wyjscie=0.15, nad=True), syn(p, "ting", 0, do=0.45, tempo=TON ** 12, wyjscie=0.2, nad=True)] + akord(p, 2, (-9, 3, 7, 10, 15), wyjscie=0.5) + [kot(p + 0.045, "mia_razem", 6)]
    # oddech po wszystkim: dwie nuty, jedna rudego i jedna brata, i mruczenie dwóch kotów
    z = p + 0.62
    return lista + [nuta(z, -4, 3, pan=RUDY), nuta(z + 0.17, -3, 10, pan=CZARNY, wyjscie=0.5), w(z - 0.05, "mruk_b", 1, od=1.56, do=2.85, tempo=1.35, dol=400, gora=1.0, mocno=3, wejscie=0.12, wyjscie=0.4, nad=True)]


def _obrona(c, m):
    SM, F, ST = c(11.00), m["FINAL_OD"], m["STAJE"]
    # nitka puszcza: struna zjeżdża w dół i buja się jak guma
    lista = [syn(SM, "luz", 6, gora=0.3, wyjscie=0.3, nad=True), w(SM, "br_uderzenie", -2, do=0.5, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=0.1)]
    # motek toczy się z braćmi: trzy miękkie tąpnięcia (Plan.luau: motek odbija się, gdy droga przechodzi przez 4,19 studa), zduszone „wawawa”, a potem staje. Środkowe wypada tuż przed złapaniem piłki (LAP), więc jest ciche
    lata = [M["FINAL_OD"] + (M["STAJE"] - M["FINAL_OD"]) * (1 - (x * 3.14159 / 0.75 / 13) ** 0.8) for x in (3, 2, 1)]
    lista += [syn(c(t), "wloczka", (1, -5, 3)[i], tempo=1.1 - 0.08 * i, cieplo=0.6, gora=0.4, pan=-0.6 + 0.25 * i, nad=True) for i, t in enumerate(lata)]
    lista += [kot(F + 0.03, "zawrot_rudy", -5, do=ST - F - 0.05, tempo=1.35, stlum=1500, pan=-0.35, nad=False, bez_ciszy=False), kot(F + 0.10, "zawrot_czarny", -5, do=ST - F - 0.10, tempo=1.3, stlum=1300, pan=-0.2, nad=False, bez_ciszy=False)]
    lista += [syn(ST, "wloczka", 4, tempo=0.85, cieplo=0.8, gora=0.4, nad=True), w(c(M["STAJE"] + 0.05), "krok", 0, tempo=0.75, pan=RUDY), w(c(M["STAJE"] + 0.13), "krok", 0, tempo=0.65, pan=CZARNY)]
    # siedzą, a w głowach się kręci: obaj naraz, zaraz po napisie SAVED!; od 7,69 miauczy już z radości bramkarz (jego tor)
    lista += [kot(gra.NO + 0.15, "zawrot_rudy", 3, pan=RUDY, wyjscie=0.1, do=0.50), kot(gra.NO + 0.25, "zawrot_czarny", 3, pan=CZARNY, wyjscie=0.12)]
    # barwy wracają same i cicho, bez fanfar; nitka jest cała: jeszcze raz samotne A
    return lista + [syn(m["DZIEN_OBR"] - 0.20, "barwy", -7, do=0.75, wyjscie=0.4), nuta(c(14.05), -2, 0, pan=-0.1, sala=0.12, wyjscie=0.35)]


STRZELCY = {"bracia": bracia}
BRAMKARZE = {}
KONIEC_OBRONY = {"bracia": 8.80}
PRZED_STRZALEM = {"bracia": 0}  # głośności przygotowania są wpisane wprost
CEL = {"bracia_Gol": -18.2, "bracia_Obrona": -19.7}
WIELKIE = {  # własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim)
    "bracia": lambda gol: [(zeg(gol)(M["NAPIETY"]), 0.25), (zeg(gol)(M["SZARPIE"]), 0.20), (zeg(gol)(M["KOP"]), 0.05), *((zeg(gol)(x), 0.35) for x in M["CIAGNA"])]
    + ([(zeg(gol)(M["DZIEN"]), 0.35), (zeg(gol)(M["PIATKA"]), 0.35)] if gol else [(zeg(gol)(11.70), 0.2), (zeg(gol)(M["STAJE"]), 0.4)]),  # 11.70: LAP, bramkarz łapie piłkę
}
