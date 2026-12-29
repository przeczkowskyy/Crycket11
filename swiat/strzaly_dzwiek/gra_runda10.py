# -*- coding: utf-8 -*-
"""Tor strzału RED THREAD (`bracia`), pewnej nagrody za 77 goli. Składa go gra.py do piątego nagrania (crycket11_pojedynki5.ogg).

Dwa okrzyki pochodzą z filmu (z_filmu.py: film_br_red woła rudy głosem kotka, film_br_thread obaj, a prowadzi głos Siódemki). Reszta to synteza (synteza.py, „trzynasta runda”) i kilka uderzeń, które już były w `oryginaly/`.
Chwile czyta wprost z zrodla/pojedynek/Ataki/bracia (Plan, Strzal, StylAtaku): gdy autor strzału coś przesunie, wystarczy złożyć tor od nowa.

Pomysł: NITKA TO STRUNA. Za każdym razem, gdy się napina, dzwoni, a melodię prowadzi wysokość, nie głośność:
„RED!!” i barwy zjeżdżają jak zatrzymana taśma → samotne A w ciszy (ktoś złapał szalik) → odpowiedź brata, gruba kwinta A E → jęk naciągniętej nitki, gdy kotek krąży →
zbliżenie oczu: wysoka, cienka struna i jedno „łup-dup” → ZUPEŁNA CISZA → „THREAD!!” → najcięższe uderzenie i pierwszy pełny akord a-moll → dwa koty z włóczki galopują raz z lewej, raz z prawej, struny pną się i splatają →
zderzenie, ryk, trzy pociągnięcia A C D, bracia wołają na zmianę →
(gol) kot staje dęba, spada łapami na obronę i zwija się w dwa motki; każdy biegnie swoją stroną bramki i swoją gamą, a spotykają się w węźle. Barwy wracają: ta sama taśma rusza i otwiera się w C-dur; piątka: obaj wołają naraz i zgodnie z akordem
(obrona) struna strzela i zjeżdża w dół, motek mruga, spada i dudni po trawie, dwa zakręcone miauknięcia; barwy wracają po cichu i jeszcze raz samotne A: nitka jest cała.

SŁOWO MA BYĆ SŁYCHAĆ (Paweł 29.12.2026: „nie słychać drugiej części, obrona bramkarza ją zacisza”). Trzy rzeczy pilnują tego razem, a sprawdza test_gry.py przy wszystkich obronach:
1. przed „THREAD!!” ten tor milknie do zera, pod słowem nic nie gra, a huk kopnięcia pada dopiero 0,1 s po nim (niżej, WIELKIE i CISZA);
2. tor bramkarza i trybuny milczą od początku aż do kopnięcia (CISZE w Dzwiek.luau);
3. okrzyk bramkarza, który w jego torze wypada akurat w tym miejscu, rusza dopiero po kopnięciu, cały i osobno (GLOS_PO w Dzwiek.luau, kawałki gl_<obrona> z gra.py).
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
    strzal = re.sub(r"--[^\n]*", "", (ATAKI / "bracia" / "Strzal.luau").read_text(encoding="utf-8"))
    p["CIAGNA"] = [7.35 + float(x) for x in re.findall(r"Czas\.BOJ \+ ([\d.]+)", re.search(r"local PCHNIECIA = \{([^}]*)\}", strzal).group(1))]
    p["DEBA"] = float(re.search(r"local STAJE_OD = ([\d.]+)", strzal).group(1))  # (gol) kot staje dęba
    p["ZWIJA_GOL"], p["ZWIJA_OBR"] = (a + float(b) for a, b in zip((10.92, 11.00), re.search(r"local ZWIJA = PCHA \+ \(if GOL then ([\d.]+) else ([\d.]+)\)", strzal).groups()))  # zwija się: w dwa motki albo w jeden
    p["DZIEN_OBR"] = float(re.search(r"Czas\.DZIEN or ([\d.]+) \+ FINAL", (ATAKI.parent / "Wspolne" / "Tempo.luau").read_text(encoding="utf-8")).group(1))  # (obrona) kiedy wracają barwy
    p["DZIEN"] = float(re.search(r"(?m)^\s*DZIEN = ([\d.]+)", (ATAKI / "bracia" / "StylAtaku.luau").read_text(encoding="utf-8")).group(1))
    return p


M = _plan()
KOLEJNO = ("KRZYK", "RZUT", "NAPIETY", "OCZY", "SZARPIE", "MLOT", "LADUJE", "KRESKA", "OTWIERA", "MRUZY", "ZAMYKA", "SLOWO", "KOP", "PUSZCZA", "TNIE", "SPLOT", "DEBA", "OWIJA", "FINAL_OD", "KOKARDA", "DZIEN", "STAJE", "PIATKA")
assert len(M["CIAGNA"]) == 3 and all(M[a] < M[b] for a, b in zip(KOLEJNO, KOLEJNO[1:])), "Plan.luau: inna kolejność chwil, popraw gra_runda10.py"
# „TH” rusza odrobinę przed literami: szerokie E, czyli to, co niesie słowo, wypada wtedy razem z otwartymi buziami i całym napisem. Litery stoją od SLOWO + 0,12
OKRZYK = M["SLOWO"] - 0.075
assert M["PUSZCZA"] - OKRZYK > 0.55, "Plan.luau: między słowem a kopnięciem jest za mało czasu, huk wejdzie na „THREAD!!”"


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
    return [nuta(t + co * i, db - 1.2 * (len(nuty) - 1 - i) ** 0.5, n, **{"pan": (-0.35, 0.3, -0.15, 0.2, 0.0)[i % 5], "nad": True, **o}) for i, n in enumerate(nuty)]


def bieg(a, b, db0, db1, nuty, pan0=-0.5, pan1=0.5, **o):
    """nuty biegną równo od chwili a do b, coraz głośniej i z jednej strony na drugą"""
    n = len(nuty) - 1
    return [nuta(a + (b - a) * i / n, db0 + (db1 - db0) * i / n, x, **{"do": 0.45, "pan": pan0 + (pan1 - pan0) * i / n, **o}) for i, x in enumerate(nuty)]


def kot(t, co, db, **o):
    """głos jednego z braci: mia_rudy, mia_czarny, mia_razem, zawrot_…"""
    return syn(t, co, db, **{"dol": 150, "gora": 0.3, "sala": 0.10, "wyjscie": 0.03, "nad": True, "bez_ciszy": True, **o})


def slowo(t, co, db, **o):
    """„RED!!” albo „THREAD!!” od chwili t. Bez pogłosu: w nim gubi się krótkie D i z „red” robi się „ring”. `mocno` zaokrągla szczyty, więc pod tym samym sufitem słowo jest o 2 dB głośniejsze i dalej wyraźne (sprawdzone rozpoznawaniem mowy)"""
    return w(t, "film_br_" + co, db, **{"od": 0.0, "rowno": True, "glos": True, "dol": 110, "gora": 0.3, "mocno": 1.5, "wejscie": 0.002, "wyjscie": 0.02, "bez_ciszy": True, **o})


def lapa(t, db, strona, **o):
    """krok kota z włóczki; strona: 1 prawy (rudego, trochę lżejszy), −1 lewy (czarnego)"""
    return syn(t, "wielka_lapa", db, **{"tempo": 1.0 + 0.07 * strona, "cieplo": 0.9, "gora": 0.5, "pan": 0.5 * strona, **o})


RUDY, CZARNY = 0.22, -0.28  # z której strony kadru słychać którego brata


# ------------------------------------------------------------------ Red Thread
def bracia(gol):
    c = zeg(gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in M.items()}  # wszystko w czasie gry
    # 1. „RED!!”, a barwy uciekają ze świata; szalik leci w ciemność
    lista = [slowo(0.17, "red", 12)]  # nie wcześniej: tyle klient potrzebuje, żeby odtwarzacz ruszył równo ze sceną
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
    # 4. Zbliżenie oczu: kreska przebiega przez ekran cienką struną (E6), serce bije raz, źrenice się zwężają. Potem nic
    lista += [nuta(m["KRESKA"], -5, 19, do=0.36, wyjscie=0.16, nad=True, bez_ciszy=True), syn(m["PODBIJA"], "serce", 5, do=0.42, tempo=1.4, gora=0.6, cieplo=0.8, wyjscie=0.05, nad=True)]
    lista += [syn(m["MRUZY"], "ting", -10, do=0.18, tempo=TON ** 16, wyjscie=0.10, nad=True)]
    # 5. „THREAD!!”: w zupełnej ciszy i sam, od pierwszej do ostatniej głoski
    lista += [slowo(c(OKRZYK), "thread", 14.5)]
    # 6. Obaj kopią naraz: łapy dotykają piłki („pof”), przez mgnienie stoi zgnieciona, a potem spada najcięższe uderzenie i pierwszy pełny akord a-moll
    k, p = m["KOP"], m["PUSZCZA"]
    lista += [syn(k, "pof", -3, cieplo=0.5, nad=True)]
    lista += [syn(p, "upadek", 8, do=1.0, gora=0.3, wyjscie=0.6), w(p, "lapa_uderzenie", 6, od=0.09, do=0.9, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.5)]
    lista += [w(p, "kopniecie", 8, od=0.115, do=0.40, cieplo=1.0, gora=0.6, wejscie=0.004, pan=RUDY), w(p + 0.012, "kopniecie", 5, od=0.115, do=0.40, tempo=0.88, cieplo=1.0, gora=0.3, wejscie=0.004, pan=CZARNY)]
    lista += [ciagnie(p + 0.004, 6, 0, do=0.6, nad=False)] + akord(p + 0.008, 4, (-12, -5, 0, 3, 7), nad=False, do=0.55, stlum=1700)  # ciemny i krótki: zaraz krzyczy bramkarz
    # 7. Z nitki splatają się dwa koty i galopują na widza: łapa z prawej, łapa z lewej, coraz głośniej. Od 2,7 s krzyczy bramkarz, więc nic tu nie jest `nad` (reszta cichnie pod jego słowem)
    lista += [lapa(p + e, -4 + 1.1 * i, z) for i, (e, z) in enumerate(((0.11, 1), (0.18, -1), (0.28, 1), (0.35, -1), (0.44, 1)))]
    a, b = p + 0.12, m["SPLOT"] - 0.05  # struny pną się i gęstnieją, aż dwa koty zleją się w jednego
    NUTY = (-12, -9, -7, -5, -2, 0, 3, 5, 7, 10, 12, 15)
    lista += [nuta(a + (b - a) * (i / 11) ** 0.8, -8 + 0.5 * i, x, do=0.4, pan=0.55 * (-1) ** i * (1 - i / 14)) for i, x in enumerate(NUTY)]
    lista += [smig(m["TNIE"] + 0.11, -4, tempo=1.5, pan=-0.6), smig(m["TNIE"] + 0.27, -3, tempo=1.8, pan=0.6)]
    # 8. Zderzenie, a dopiero po nim ryk: wcześniej zagłuszałby bramkarza
    lista += bum(gra.K, 8) + [ciagnie(gra.K, 6, -5), w(gra.K + 0.01, "skala_klap", 1, do=0.5, tempo=1.1, cieplo=0.8, wyjscie=0.2, nad=True), syn(gra.K + 0.03, "glowa_kota", 5, tempo=1.25, gora=0.3, wyjscie=0.2, nad=True)]
    # 9. Siłowanie: trzy pociągnięcia, za każdym razem wyżej; bracia wołają na zmianę
    lista += [w(c(6.45), "nitka_zacisk_b", -9, od=0.75, do=1.35, tempo=1.1, gora=0.6, wejscie=0.03, wyjscie=0.2, pan=L)]
    for i, (t, x) in enumerate(zip(m["CIAGNA"], (0, 3, 5))):
        lista += [w(t - 0.004, "nitka_zacisk_b", -8 + i, od=0.95, do=1.30, tempo=1.2 + 0.12 * i, gora=0.6, koniec=True, wejscie=0.05, wyjscie=0.01, bez_ciszy=True, pan=L)]
        lista += [ciagnie(t, 2 + 1.5 * i, x, do=0.75), w(t, "br_uderzenie", -4 + i, do=0.45, tempo=1.1, cieplo=1.0, gora=0.9, wyjscie=0.2, pan=L)] + akord(t + 0.004, -4 + 1.5 * i, (x, x + 7, x + 12), do=0.7)
        lista += [kot(t + 0.02, ("mia_rudy", "mia_czarny", "mia_rudy")[i], (-6, -4, -5)[i], tempo=(1.0, 1.0, 1.12)[i], pan=(RUDY, CZARNY, RUDY)[i], bez_ciszy=False)]
    lista += [kot(m["CIAGNA"][2] + 0.035, "mia_czarny", -4, tempo=1.12, pan=CZARNY, bez_ciszy=False)]
    # ostatnie: razem i najwyżej
    q = gra.PEK
    sl = 0 if gol else -4  # w obronie słabiej: struna właśnie strzeliła
    lista += [ciagnie(q, 5 + sl, 7, do=0.6), w(q, "br_uderzenie", 1 + sl, do=0.6, tempo=0.95, cieplo=1.0, gora=1.0, wyjscie=0.3, nad=True)] + akord(q + 0.004, 2 + sl, (7, 12, 14, 19), do=0.6)
    return lista + (_gol(c, m) if gol else _obrona(c, m))


def _gol(c, m):
    KR, G, D, W = c(10.92), c(11.32), m["DZIEN"], m["KOKARDA"]
    # kot puszcza, staje dęba na tle księżyca i ryczy, a potem z góry wali łapami w obronę
    lista = [syn(m["DEBA"] + 0.07, "glowa_kota", 4, tempo=1.15, gora=0.35, wyjscie=0.1, nad=True), smig(KR - 0.05, -2, tempo=1.3, pan=-0.2, bez_ciszy=True)]
    lista += bum(KR, 4) + [w(KR, "skala_klap", 2, do=0.5, tempo=1.25, cieplo=0.8, gora=0.5, wyjscie=0.2, nad=True), ciagnie(KR, 3, 0, do=0.5), lapa(KR, 3, 1, nad=True), lapa(KR + 0.03, 3, -1, nad=True)]
    # zwija się w dwa motki: „fwip-pof” z prawej i zaraz potem z lewej
    z = m["ZWIJA_GOL"]
    for i, pan in enumerate((0.55, -0.55)):
        lista += [smig(z + 0.03 + 0.05 * i, -4, tempo=2.3, pan=pan, nad=True), syn(z + 0.06 + 0.055 * i, "pof", 0, tempo=1.35 - 0.2 * i, gora=0.4, pan=pan, nad=True)]
    # każdy motek biegnie swoją stroną bramki i swoją gamą, w tercjach: rudy wyżej, z prawej, czarny niżej, z lewej; spotykają się pośrodku
    a, b = z + 0.12, W - 0.15
    lista += bieg(a, b, -4, 1, (7, 10, 12, 15, 17, 19, 22), 0.75, 0.1, nad=True) + bieg(a + 0.5 * (b - a) / 6, b, -5, 0, (0, 3, 5, 7, 10, 12, 15), -0.75, -0.1, nad=True)
    # piłka w siatce
    lista += [w(G, "siatka", 4, od=0.30, pan=0.2, nad=True), w(G, "lapa_uderzenie", 4, od=0.09, do=0.7, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.15, nad=True), ciagnie(G, 0, 3, do=0.5)]
    lista += [syn(W - 0.170, "kokarda", 3, wyjscie=0.2, nad=True, bez_ciszy=True)]  # węzeł wypada dokładnie w chwili W
    # barwy wracają: szczyt w chwili, gdy kolor rusza od bramki
    lista += [syn(D - 0.36, "barwy", 11, gora=0.3, wyjscie=0.6, nad=True, bez_ciszy=True), syn(D + 0.02, "iskry", -9, do=1.4, tempo=1.1, wyjscie=0.6, pan=0.3)]
    # bracia zeskakują, każdy woła po swojemu, i przybijają piątkę
    a, b, p = c(11.92), c(12.00), m["PIATKA"]
    lista += [w(a, "krok", 1, tempo=0.95, pan=RUDY, nad=True), w(b, "krok", 1, tempo=0.8, pan=CZARNY, nad=True), kot(a + 0.05, "mia_rudy", 5, pan=RUDY), kot(b + 0.16, "mia_czarny", 6, pan=CZARNY)]
    lista += [w(p, "br_klasniecie", 7, do=0.4, tempo=1.15, cieplo=0.8, gora=1.0, wyjscie=0.15, nad=True), syn(p, "ting", 0, do=0.45, tempo=TON ** 12, wyjscie=0.2, nad=True)] + akord(p, 5, (-9, 3, 7, 10, 15), wyjscie=0.5) + [kot(p + 0.045, "mia_razem", 9)]
    # oddech po wszystkim: dwie nuty, jedna rudego i jedna brata, i mruczenie dwóch kotów
    z = p + 0.62
    return lista + [nuta(z, -4, 3, pan=RUDY), nuta(z + 0.17, -3, 10, pan=CZARNY, wyjscie=0.5), w(z - 0.05, "mruk_b", 1, od=1.56, do=2.85, tempo=1.35, dol=400, gora=1.0, mocno=3, wejscie=0.12, wyjscie=0.4, nad=True)]


def _obrona(c, m):
    SM, F, ST = c(11.00), m["FINAL_OD"], m["STAJE"]
    # nitka strzela, struna zjeżdża w dół i buja się jak guma, a kota odrzuca w głąb
    lista = [syn(gra.PEK + 0.05, "luz", 5, gora=0.3, do=0.7, wyjscie=0.25, nad=True)]
    # cios bramkarza: kot zwija się w motek („fwip-pof”), motek mruga: dwa malutkie „ting”
    z = m["ZWIJA_OBR"]
    lista += [w(SM, "br_uderzenie", 0, do=0.5, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=0.1), ciagnie(SM, 0, -5, do=0.5), smig(z + 0.07, -2, tempo=1.7, pan=-0.3, nad=True), syn(z + 0.13, "pof", 2, tempo=1.0, gora=0.4, pan=-0.2, nad=True)]
    lista += [syn(c(11.46), "ting", -9, do=0.12, tempo=TON ** 7, wyjscie=0.07, pan=-0.25, nad=True), syn(c(11.55), "ting", -8, do=0.16, tempo=TON ** 12, wyjscie=0.1, pan=-0.15, nad=True)]
    # spada na trawę, odbija się i staje (Strzal.luau, _motek); w tym czasie bracia wtaczają się z lewej: zduszone „wawawa”, a potem klapią na siedzenie
    lista += [syn(c(11.771), "wloczka", 1, tempo=0.95, cieplo=0.7, gora=0.4, pan=-0.2, nad=True), syn(c(11.937), "wloczka", 0, tempo=1.10, cieplo=0.6, gora=0.4, pan=-0.1, nad=True)]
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


def _wielkie(gol):
    """własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim); przed słowem nie zostaje nic i nic już nie wraca"""
    c = zeg(gol)
    dalej = [(M["DZIEN"], 0.35), (M["PIATKA"], 0.35)] if gol else [(11.70, 0.2), (M["STAJE"], 0.4)]  # 11.70: LAP, bramkarz łapie piłkę
    return [(c(M["NAPIETY"]), 0.25), (c(M["SZARPIE"]), 0.20), (c(OKRZYK), 0.0), *((c(x), 0.35) for x in M["CIAGNA"]), *((c(t), ile) for t, ile in dalej)]


WIELKIE = {"bracia": _wielkie}
