# -*- coding: utf-8 -*-
"""Tory czterech strzałów z 30.12.2026: Magma Hammer (`mlot`), UFO Invasion (`ufo`), Pufferfish Panic (`rozdymka`) i Saturn Slingshot (`planety`). Składa je gra.py do piątego nagrania (crycket11_pojedynki5.ogg).

Bez generatora i bez sieci: synteza (synteza.py, od „czternastej rundy”), nagrania, które już były w `oryginaly/`, i głosy policzone na tym komputerze (z_filmu.py, `mh_…`, `uf_…`, `ry_…`, `pl_…`).
Chwile czyta wprost z zrodla/pojedynek/Ataki/<strzał>/Plan.luau: gdy autor strzału coś przesunie, wystarczy złożyć tor od nowa.

MAGMA HAMMER: JEDEN DŹWIĘK W DWÓCH ROZMIARACH. „Kling” małego młotka o kowadło (`syn_kling`, krótkie i suche) puszczone cztery razy wolniej to cios olbrzyma. Dlatego dziecko słyszy, że to to samo narzędzie, tylko większe.
Rytm kuźni zamiast melodii: „kling, kling, KLANG”. Wraca trzy razy: na początku mały, w siłowaniu wielki (dwa ciosy, potem głuche „klop” i dopiero prawdziwy), a na końcu gola stygnące żelazo robi „tink, tink”, i kotek odpowiada tym samym klingiem, co na początku.
OKRZYK jest w tym rytmie: kling „MAGMA” KLANG „HAMMER!!”. Oba słowa kończą się przed kopnięciem, a od początku do kopnięcia bramkarz i trybuny milczą (CISZE w Dzwiek.luau), więc nikt go nie zagłusza.
Trzy żarty słychać dzięki ciszy obok nich: zimne „klop” (SLABY), pół sekundy niczego przed ostatnim ciosem (CIEN) i, w obronie, zęby kotka, które milkną nagle (PRZESTAJE).

UFO INVASION: STATEK JEST ZWIERZAKIEM. Znak rozpoznawczy to trzy nuty po kwarcie „pim, pam, pum”; żart: odkurzacz wyjęty z gniazdka, cisza, malutkie „puk” i wielkie BONK.
PUFFERFISH PANIC: JEDEN INSTRUMENT, BALON. Każde „fup” jest niższe od poprzedniego, więc samym uchem słychać, że ryba rośnie; powietrze ucieka zawsze przez dzióbek, cienkim piskiem. Najważniejsze jest malutkie „hik!” w ciszy.
SATURN SLINGSHOT: GUMA I DREWNIANE KULE. Każda planeta ma swoją nutę (Saturn D, Jowisz G, Neptun H, Mars Fis): impuls w górę to atak, w dół obrona. Okrzyk kończy się tuż przed TWANG procy.
Trzy ostatnie mają okrzyk w dwóch słowach między własnymi dźwiękami, zawsze przed kopnięciem, w ciszy bramkarza i trybun.
"""
import re

import gra
from gra import L, noga, okrzyk
from gra_runda5 import ATAKI, _final, smig
from kiedy import w

FINAL = {n: _final(n) for n in ("mlot", "ufo", "rozdymka", "planety")}
TON = 2 ** (1 / 12)


def zeg(n, gol):
    """chwila sceny → czas gry tego strzału: po golu dłuższy finał (FINAL), a w siłowaniu jego własne tempo (WOLNO)"""
    return gra.zegar(FINAL[n] if gol else 0.0, gra.wolne(n))


def plan(n):
    """Plan.luau strzału: nazwa → chwila sceny albo lista chwil"""
    kod = re.sub(r"--[^\n]*", "", (ATAKI / n / "Plan.luau").read_text(encoding="utf-8"))
    czas = (gra.TEMPO.parent / "Czas.luau").read_text(encoding="utf-8")
    stale = dict(re.findall(r"\b([A-Z]\w*) = ([\d.]+)", czas)[::-1])  # pierwsza wartość wygrywa
    kod = re.sub(r"Czas\.([A-Z]\w*)", lambda m: stale.get(m.group(1), m.group(0)), kod)
    p = {a: float(b) for a, b in re.findall(r"\b([A-Z][A-Z_0-9]+) = ([\d.]+)", kod)}
    return p | {a: [float(x) for x in b.split(",")] for a, b in re.findall(r"\b([A-Z][A-Z_0-9]+) = \{ ([\d., ]+) \}", kod)}


def syn(t, nazwa, db, **o):
    """dźwięk z synteza.py, którego sekunda 0 ma wypaść w chwili t"""
    return w(t, "syn_" + nazwa, db, **{"od": 0.0, "rowno": True, "wejscie": 0.0005, "wyjscie": 0.06, "pan": 0.0, **o})


def gardlo(t, co, db, **o):
    """głos kotka kowala bez słów (film_mh_…)"""
    return w(t, "film_mh_" + co, db, **{"od": 0.0, "rowno": True, "dol": 110, "gora": 0.35, "sala": 0.10, "wejscie": 0.002, "wyjscie": 0.03, "pan": -0.2, "nad": True, "bez_ciszy": True, **o})


# ------------------------------------------------------------------ Magma Hammer
M = plan("mlot")
KOLEJNO = ("KOWADLO", "KOWADLO_STOI", "MLOTEK", "WYSKOK", "GOGLE", "KOP", "PEKA", "MLOT", "MLOT_STOI", "ZAMACH", "CISZA", "UDERZA", "STYGNIE", "SLABY", "ZAR", "NAPINA", "CIEN", "PRZEBIJA")
assert len(M["KUJE"]) == 3 and len(M["BICIA"]) == 4 and M["BICIA"][2] == M["SLABY"] and all(M[a] < M[b] for a, b in zip(KOLEJNO, KOLEJNO[1:])), "mlot/Plan.luau: inna kolejność chwil, popraw gra_runda11.py"
OKRZYK = "film_mh_okrzyk"
SLOWA = ((0.0, 0.41), (0.41, 0.90))  # gdzie w pliku jest „MAGMA”, a gdzie „HAMMER!!” (z_filmu.py, mh_okrzyk)


def kling(t, db, n=0, **o):
    """mały młotek o kowadło; n: ile półtonów nad C7"""
    return syn(t, "kling", db, **{"tempo": TON ** n, "wejscie": 0.0002, "nad": True, **o})


def olbrzym(t, db, n=0, bas=0, **o):
    """to samo uderzenie dwie i trzy oktawy niżej, a pod nim łupnięcie skały; n: ile półtonów nad C5"""
    o = {"nad": True, **o}
    return [syn(t, "kling", db + 1, **{"tempo": 0.25 * TON ** n, "gora": 1.2, "dol": 120, "wyjscie": 0.5, **o}), syn(t, "kling", db - 4, **{"tempo": 0.125 * TON ** n, "gora": 1.2, "dol": 70, "wyjscie": 0.8, **o}),
            syn(t, "kling", db - 5, **{"tempo": 0.5 * TON ** n, "do": 0.30, "gora": 0.8, "wyjscie": 0.2, **o}),  # jaśniejszy środek: słychać go z telefonu
            w(t, "br_uderzenie", db - 4 + bas, **{"do": 0.6, "tempo": 0.95, "cieplo": 1.0, "gora": 1.2, "dol": 55, "wyjscie": 0.3, **o}), w(t, "skala_klap", db - 3 + bas, **{"do": 0.45, "tempo": 0.9, "cieplo": 0.8, "gora": 0.8, "dol": 60, "wyjscie": 0.2, **o})]


def huk(t, db, dl=1.4, **o):
    """bum() z gra_runda5.py, ale z długością dl i opcjami dla obu warstw"""
    return [syn(t, "upadek", db - 3, **{"do": dl + 0.2, "gora": 0.8, "cieplo": 0.5, "dol": 45, "wyjscie": 0.5 * dl, "nad": True, **o}), w(t, "lapa_uderzenie", db - 3, **{"od": 0.09, "do": 0.09 + 0.9 * dl, "tempo": 0.85, "cieplo": 1.0, "gora": 1.2, "dol": 55, "wyjscie": 0.5 * dl, "nad": True, **o})]


def zamach(t, db, tempo=1.0, **o):
    """świst olbrzyma przed ciosem: szczyt 0,04 s przed chwilą t i cisza, zanim spadnie"""
    return syn(t - 0.04 - 0.20 / tempo, "whum", db, **{"tempo": tempo, "do": 0.23, "wyjscie": 0.025, "bez_ciszy": True, **o})


def mlot(gol):
    c = zeg("mlot", gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in M.items() if n != "KOW_WYS"}  # wszystko w czasie gry
    a, b, k3 = m["KUJE"]
    # 1. Kowadło wysuwa się spod piłki, kotek łapie młotek
    s = m["KOWADLO_STOI"]
    lista = [syn(s - 0.115 / 1.05, "zgrzyt_skaly", 2, tempo=1.05, cieplo=0.5, pan=-0.1), w(m["MLOTEK"] + 0.05, "syn_bazalt", -7, od=0.0, do=0.10, tempo=2.1, wyjscie=0.03, pan=-0.2)]
    # 2. Kling, kling, KLANG. Okrzyk siedzi w tym rytmie: „MAG” – drugi kling w przerwie na „g” – „MA”, KLANG, „HAMMER!!”. Dźwięki kuźni są krótkie, żeby słowa grały w ciszy
    lista += [kling(a, 0, 0, do=0.16, wyjscie=0.08), syn(a + 0.004, "iskry_kuzni", -10, nad=False)]
    lista += [kling(b, 2, 4, do=0.10, wyjscie=0.05), syn(b + 0.004, "iskry_kuzni", -10, do=0.12, pan=0.25), w(b + 0.006, "skala_klap", -4, do=0.14, tempo=1.35, cieplo=0.7, stlum=1200, wyjscie=0.06, pan=0.1)]
    lista += [kling(k3, 7, 0, do=0.13, wyjscie=0.07), kling(k3, 8, -12, do=0.12, wyjscie=0.06), kling(k3, 6, -24, do=0.10, wyjscie=0.05, gora=0.5), w(k3, "br_uderzenie", 5, do=0.30, tempo=1.15, cieplo=1.0, gora=0.6, wyjscie=0.15, nad=True)]
    lista += [syn(k3 + 0.004, "iskry_kuzni", 0, tempo=0.9, do=0.14, wyjscie=0.08, pan=-0.25), syn(k3 + 0.02, "iskry_kuzni", -2, tempo=1.1, do=0.12, wyjscie=0.08, pan=0.3), syn(k3 + 0.01, "fuum", -5, do=0.5, stlum=700, wyjscie=0.3)]
    s1, s2 = SLOWA
    lista += [okrzyk(*s1, plik=OKRZYK, t=b - 0.195, db=8, wyjscie=0.02), okrzyk(*s2, plik=OKRZYK, t=k3 + 0.095, db=8, wyjscie=0.03)]
    # 3. Piłka wyskakuje i syczy, „klik” gogli, kopnięcie
    k = m["KOP"]
    lista += [smig(m["WYSKOK"] + 0.10, -9, tempo=1.7, pan=0.1), syn(m["WYSKOK"] + 0.02, "tsss", -12, pan=0.1), syn(m["GOGLE"], "klik", -5, do=0.2, pan=-0.2)]
    lista += [noga(9), syn(k + 0.01, "fuum", 5, tempo=1.1, nad=True, do=0.7, wyjscie=0.4), syn(k + 0.01, "iskry_kuzni", -2, tempo=0.85)]
    # 4. Lawa biegnie za piłką, a przed bramką coś pcha się spod ziemi. Od 1,86 s krzyczy bramkarz, więc nic tu nie jest `nad` ani z metalu
    lista += [syn(k3 + 0.05, "bulgot", -2, do=m["STYGNIE"] - k3 - 0.05, wejscie=0.2, wyjscie=0.25)]
    p = m["MLOT"]
    lista += [syn(p, "spod_ziemi", 7, rowno=False, koniec=True, tempo=0.95, gora=0.3, wyjscie=0.004, pan=0.1)]
    lista += [w(p, "skala_rozpad", 8, do=0.8, cieplo=0.8, wyjscie=0.4, pan=0.1), w(p, "br_uderzenie", 3, do=0.5, tempo=1.0, cieplo=1.0, gora=0.9, wyjscie=0.25, pan=0.1), syn(p + 0.02, "whum", 9, tempo=0.85, pan=0.05)]
    lista += [syn(m["MLOT_STOI"], "fuum", 7, tempo=0.9, do=0.6, wyjscie=0.3), w(m["MLOT_STOI"], "br_lapa", -2, do=0.4, tempo=0.9, cieplo=1.0, gora=0.4, wyjscie=0.2)]
    # 5. Odchyla się: skrzypi trzonek gruby jak pień. Potem prawie nic
    u = m["UDERZA"]
    lista += [syn(m["ZAMACH"], "drewno", 2, tempo=0.30 / (m["CISZA"] - m["ZAMACH"]), cieplo=0.4, pan=-0.2), zamach(u, 2, 1.25)]
    # 6. Pierwszy cios olbrzyma: ten sam KLANG, dwie oktawy niżej
    lista += olbrzym(u, 8, 0) + huk(u, 5) + [syn(u + 0.01, "iskry_kuzni", 3, tempo=0.6, pan=0.3), syn(u + 0.03, "fuum", 0, do=0.6, wyjscie=0.3, pan=-0.2)]
    # 7. Siłowanie: dwa równe ciosy, drugi mocniejszy i o ton wyżej. Pierwszy jest podwójny, „ka-KLANG”: odbicie wypada dokładnie wtedy, gdy zderzają się plansze (6,12)
    b1, b2, b3, b4 = m["BICIA"]
    lista += [zamach(b1, -3, 1.4, pan=L), zamach(b2, -1, 1.4, pan=L)]
    lista += olbrzym(b1, -2, 0, pan=L, nad=False, do=0.07, wyjscie=0.04) + olbrzym(c(6.12), 5, 0, pan=L) + olbrzym(b2, 5, 2, pan=L) + [syn(b2 + 0.01, "iskry_kuzni", 1, tempo=0.7, pan=L)]
    lista += [syn(u + 0.10, "bulgot", -4, od=0.3, do=0.3 + m["STYGNIE"] + 0.15 - u - 0.10, wejscie=0.15, wyjscie=0.25, pan=-0.05), syn(c(6.12) + 0.005, "iskry_kuzni", 0, tempo=0.8, pan=L)]
    # młot stygnie: syk pary. Trzeci cios to głuche „klop”, sam w ciszy
    lista += [syn(m["STYGNIE"], "syk_pary", -1, do=m["SLABY"] - m["STYGNIE"] - 0.02, tempo=1.0, wyjscie=0.15, pan=L)]
    lista += [syn(b3, "klop", 9, nad=True, gora=0.3, cieplo=0.3, pan=-0.15)]
    # lawa rozżarza go na nowo i spada najmocniejszy cios
    z = m["ZAR"]
    lista += [syn(z - 0.02, "fuum", 5, tempo=1.15, nad=True, pan=-0.1), syn(z + 0.05, "bulgot", -4, od=1.2, do=1.2 + m["NAPINA"] - z + 0.25, tempo=1.0, wejscie=0.05, wyjscie=0.2, pan=-0.1)]
    lista += [zamach(b4, 1, 1.5, pan=L)] + olbrzym(b4, 7, 5, bas=1, pan=-0.15) + [syn(b4 + 0.01, "iskry_kuzni", 3, tempo=0.7, pan=L)]
    # 8. Wielki zamach: młot odlatuje za kadr, świst się oddala. Cień rośnie w ciszy
    lista += [syn(m["NAPINA"] - 0.10, "whum", 1, tempo=0.95, wyjscie=0.2, pan=-0.35), syn(m["NAPINA"] + 0.12, "podmuch_gasnie", -9, do=0.30, wejscie=0.05, wyjscie=0.15, pan=-0.5)]
    q = m["PRZEBIJA"]
    lista += [syn(q - 0.035, "spada_mlot", -13, rowno=False, koniec=True, wyjscie=0.01, bez_ciszy=True)]
    # 9. OSTATNI CIOS: największe „KLANG” w grze, mały kling na wierzchu, żeby było słychać, że to to samo narzędzie
    o = {} if gol else dict(bez_ciszy=True, do=0.075, wyjscie=0.05)  # w obronie cios urywa się szybciej: zaraz (11,00) słychać, że żelazo drży
    lista += olbrzym(q, 10 if gol else 4, 0, bas=2, **o) + huk(q, 9 if gol else 7, 1.4 if gol else 0.25, bez_ciszy=not gol) + [kling(q, 5 if gol else 3, 0, **({} if gol else dict(do=0.07, wyjscie=0.04, bez_ciszy=True))), syn(q, "kling", 6 if gol else -1, **{"tempo": 0.375, "gora": 0.5, "wyjscie": 0.3, "nad": True, **o}), syn(q + 0.01, "iskry_kuzni", 5, tempo=0.6, pan=-0.35), syn(q + 0.05, "iskry_kuzni", 4 if gol else 0, tempo=0.7, pan=0.35)]
    return lista + (_mlot_gol(c, m) if gol else _mlot_obrona(c, m))


def _mlot_gol(c, m):
    q, s, ng = m["PRZEBIJA"], m["SIATKA"], c(11.72)
    # piłka przebija się ze świstem i wpada w siatkę, a bramka syczy, rozgrzana do żółtości
    lista = [smig(q + 0.20, 2, tempo=1.3, nad=True, pan=0.1), syn(q + 0.04, "fuum", 3, do=0.5, wyjscie=0.2)]
    lista += [w(s, "siatka", 5, od=0.30, pan=0.2, nad=True), w(s, "lapa_uderzenie", 5, od=0.09, do=0.7, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.15, nad=True), syn(s + 0.03, "syk_pary", 0, pan=0.2, nad=True)]
    # słupy bazaltu wyrastają od środka na boki: tok-tok-tok, coraz niżej; jeden wypada równo z napisem GOAL!
    a, b = m["GORA"], m["GORA_STOI"]
    for i in range(9):
        t = a + (b - a) * (i / 8) ** 0.85
        lista += [syn(t, "bazalt", -1 + 0.5 * i, tempo=1.75 * 0.915 ** i, cieplo=0.6, gora=0.3, nad=True, pan=(0.08 + 0.075 * i) * (-1) ** i)]
    lista += [syn(ng, "bazalt", 5, tempo=0.8, cieplo=0.8, nad=True), kling(ng, 1, -12, do=0.4)]
    # kotek ląduje, śmieje się i nie patrzy za siebie; młot spada z nieba i wbija się w szczyt
    lista += [w(m["KOT_LADUJE"], "krok", 3, tempo=0.9, pan=-0.2, nad=True), gardlo(m["KOT_LADUJE"] + 0.03, "smiech", 3, do=0.26, wyjscie=0.03)]
    t = m["WBIJA"]
    lista += [zamach(t, 3, 1.1)] + olbrzym(t, 9, -2, bas=2) + huk(t, 8, 1.8) + [syn(t, "kling", 5, tempo=0.334, gora=0.5, wyjscie=0.3, nad=True), syn(t + 0.02, "fuum", 7, tempo=0.85, nad=True, wyjscie=0.5), syn(t + 0.03, "iskry_kuzni", 4, tempo=0.6, pan=0.4)]
    lista += [syn(t + 0.16, "kamyki", 4, do=1.05, wyjscie=0.4, pan=0.25), syn(t + 0.42, "iskry_kuzni", -4, tempo=0.8, pan=-0.35), syn(t + 0.30, "bulgot", -6, od=0.4, do=1.5, wejscie=0.15, wyjscie=0.3, pan=0.15)]  # szczyt bulgocze jak garnek
    # gogle w górę, „fff”; żelazo stygnie: tink, tink. I jedno małe, czyste kling, takie jak pierwsze
    x, y = m["DMUCHA"], m["MRUGA"]
    lista += [syn(m["GOGLE_GORA"], "klik", 1, do=0.2, nad=True, pan=-0.2), syn(x - 0.02, "dmucha", 4, nad=True, pan=-0.2), syn(x + 0.05, "syk_pary", -10, tempo=0.9, pan=0.3)]
    lista += [kling(y - 0.30, -9, 7, do=0.12, wyjscie=0.06, pan=0.35), kling(y - 0.15, -8, 5, do=0.12, wyjscie=0.06, pan=0.25)]
    return lista + [kling(y, 4, 0, wyjscie=0.15, sala=0.10, bez_ciszy=True, pan=-0.1), syn(y + 0.004, "iskry_kuzni", -10, pan=-0.1)]


def _mlot_obrona(c, m):
    dz, sp, lz, sd, pr = m["DZWONI"], m["OBUCH_SPADA"], m["OBUCH_LEZY"], m["SPADL"], m["PRZESTAJE"]
    # piłka stoi, a młot odbija się i cały drży: „boiooioioing”, coraz szybciej
    lista = olbrzym(dz, 8, 0, bas=-3, do=0.22, wyjscie=0.12, bez_ciszy=True, pan=-0.1) + [syn(dz, "boioing", 13, wyjscie=0.3, nad=True, pan=-0.15, gora=0.3)]
    # obuch zsuwa się z trzonka i łupie o ziemię: tępo, już bez metalu; żar gaśnie
    lista += [syn(sp, "drewno", 1, tempo=0.30 / (lz - sp - 0.05), cieplo=0.4, nad=True, pan=-0.35), w(lz, "br_uderzenie", 8, do=0.6, tempo=0.85, cieplo=1.0, gora=0.4, stlum=1800, wyjscie=0.3, pan=-0.3, nad=True), w(lz, "skala_klap", 4, do=0.4, tempo=0.75, cieplo=0.8, stlum=2200, wyjscie=0.2, pan=-0.3)]
    lista += [syn(lz + 0.03, "syk_pary", -4, tempo=1.1, pan=-0.35, bez_ciszy=True)]
    # drganie przechodzi na kotka: malutkie „oioioi” i zęby. Milknie nagle, razem z nim
    dl = pr - sd
    lista += [syn(sd, "oioi", 0, tempo=0.63 / dl, nad=True, bez_ciszy=True, pan=-0.2, wyjscie=0.01), syn(sd + 0.02, "zeby", 3, tempo=0.63 / (dl - 0.02), nad=True, bez_ciszy=True, pan=-0.25, wyjscie=0.005)]
    lista += [gardlo(pr + 0.02, "ulga", 0, do=0.16, wyjscie=0.05)]
    # główka młotka zsuwa się i spada mu na łapę: skrzyp, tonk!, „MJAU!”, hop, hop
    n = m["NA_LAPE"]
    lista += [syn(m["GLOWICA"], "drewno", -3, do=0.16, tempo=2.0, nad=True, pan=-0.2, wyjscie=0.02), syn(n, "tonk", 8, nad=True, gora=0.4, pan=-0.2), gardlo(n + 0.03, "mjau", 9)]
    s = m["SKACZE"]
    return lista + [w(n + (s - n) * x, "krok", 2 - i, tempo=1.05 + 0.12 * i, pan=-0.25 - 0.08 * i, nad=True) for i, x in enumerate((0.45, 0.75, 1.0))]


# ------------------------------------------------------------------ UFO Invasion
F = plan("ufo")
_KOLEJNO = ("WOLA", "HAMUJE", "PROMIEN", "KOP", "TALERZ", "MATKA_STOI", "WCISKA", "UDERZA", "MIGA", "GASNIE", "WYCHODZI", "PUK", "BONK", "WSTAJE", "WCIAGA", "WDECH", "SIORB")
assert [len(F[k]) for k in ("SKOKI", "RZEDY", "BICIA", "BICIA2", "GRATY", "PALCE")] == [3, 3, 3, 1, 4, 4] and all(F[a] < F[b] for a, b in zip(_KOLEJNO, _KOLEJNO[1:])), "ufo/Plan.luau: inna kolejność chwil, popraw gra_runda11.py"
KWARTA = TON ** 5


def scena(t, plik, db, **o):
    """głos w scenie bez słów (film_uf_…, film_ry_…, film_pl_…): statek, ryba, planety, kotek"""
    return w(t, "film_" + plik, db, **{"od": 0.0, "rowno": True, "dol": 70, "gora": 0.3, "wejscie": 0.002, "wyjscie": 0.03, "pan": 0.0, "nad": True, **o})


def pimpampum(t, odstep, db, n=0, wspak=False, **o):
    """znak rozpoznawczy UFO: trzy nuty po kwarcie w górę (E A D); wspak: w dół"""
    return [syn(t + odstep * i, "pim", db, **{"tempo": TON ** n * KWARTA ** (2 - i if wspak else i), "nad": True, "pan": 0.25 * (i - 1), **o}) for i in range(3)]


def ufo(gol):
    c = zeg("ufo", gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in F.items() if n not in ("SKOK", "TAKT")}
    # 1. Woła do nieba, czułki sprężynują. Gwiazda spada z gwizdem i hamuje z piskiem opon
    h, k = m["HAMUJE"], m["KOP"]
    lista = [scena(m["WOLA"], "uf_wola", 1, zwarcie=1.9, pan=-0.2, nad=False), syn(m["WOLA"], "boing", -5, tempo=1.25, pan=-0.25), syn(h - 0.05 - 0.24, "leci_gwiazda", 3, do=0.345, wyjscie=0.03, pan=0.15)]
    # 2. Okrzyk od razu po pisku: „U-F-O”, „INVASION!!”; pod nim tylko stłumiony promień
    s1, s2 = SLOWA_UFO
    lista += [okrzyk(*s1, plik=OKRZYK_UFO, t=h + 0.035, db=8, zwarcie=1.12, wyjscie=0.02), okrzyk(*s2, plik=OKRZYK_UFO, t=h + 0.035 + (s2[0] - s1[0]) / 1.12, db=8, zwarcie=1.12, wyjscie=0.03)]
    lista += [syn(h + 0.06, "lol", -8, stlum=900), syn(m["PROMIEN"], "uiui", -7, do=k - m["PROMIEN"] + 0.05, stlum=950, wyjscie=0.08), syn(m["UNOSI"], "plop", -9, tempo=0.8, stlum=900, pan=0.3)]
    # 3. Suche kopnięcie; piłka idzie z promienia do promienia: pim, pam, pum
    lista += [noga(9), syn(k + 0.01, "promien", 1, tempo=1.5, do=0.3, wyjscie=0.15), smig(k + 0.18, -3, tempo=1.4)]
    for i, t in enumerate(m["SKOKI"]):
        lista += [syn(t, "pim", 2, tempo=KWARTA ** i, nad=True, pan=(-0.35, 0.35, 0.0)[i]), syn(t, "promien", -3, tempo=1.7 + 0.2 * i, do=0.25, wyjscie=0.12, pan=(-0.3, 0.3, 0.0)[i])]
    # 4. Olbrzymi talerz nad głową, trzy rzędy lampek i statek-matka: BUM i zadowolone „mrrau”
    q = m["MATKA_STOI"]
    lista += [syn(m["TALERZ"] - 0.15, "talerz", 6, do=1.2, wyjscie=0.4)] + [syn(t, "tunk", 3, tempo=1.0 + 0.13 * i, pan=0.3 * (i - 1)) for i, t in enumerate(m["RZEDY"])]
    lista += huk(q, 3, 0.5, nad=False) + [syn(q, "sprezyna", -4, tempo=0.7, do=0.7, wyjscie=0.3), syn(q + 0.06, "matka_mrau", 5, do=0.55, pan=0.1)]
    lista += [syn(m["UDERZA"], "prad_wraca", 0, rowno=False, koniec=True, wyjscie=0.004)]
    # 5. Promień trafia; statek ciągnie jak linę: „hyyy-MF!”, za każdym razem wyżej
    u, b = m["UDERZA"], m["BICIA"]
    lista += [syn(u, "promien", 9, nad=True), syn(u, "sprezyna", 1, tempo=0.8, do=0.6, wyjscie=0.3)] + huk(u, 6, 0.8)
    lista += [syn(u + 0.08, "uiui", -3, tempo=0.85, do=0.85 * (m["MIGA"] - u - 0.08), wyjscie=0.05, pan=-0.05)]
    for i, t in enumerate(b):
        lista += [scena(t, "uf_ciagnie", 5 + i, rowno=False, koniec=True, do=0.20 + 0.03 * i, tempo=(0.92, 1.06, 1.24)[i], wyjscie=0.004, pan=L, nad=False), syn(t, "guma_ciagnie", -1, rowno=False, koniec=True, tempo=1.0 + 0.12 * i, wyjscie=0.004, pan=L)]
        lista += [syn(t, "promien", 5 + i, tempo=1.0 + 0.18 * i, nad=True, do=0.4, wyjscie=0.2, pan=L), w(t, "br_lapa", 2, do=0.3, tempo=1.0 + 0.1 * i, cieplo=1.0, gora=0.6, wyjscie=0.15, pan=L)]
    lista += [syn(c(6.12), "talerzyki", 3, tempo=0.8, nad=True, pan=0.1), w(c(6.12), "br_uderzenie", 3, do=0.3, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.15, nad=True)]
    # 6. Odkurzacz wyjęty z gniazdka. Cisza: pac, pac, tip-tip-tip, „puk”, świerszcz … i BONK
    g, p = m["GASNIE"], m["PUK"]
    lista += [syn(m["MIGA"], "prad_siada", 8, tempo=1.25, nad=True, bez_ciszy=True)]
    lista += [syn(g + 0.235, "plaska", -4, tempo=0.85, stlum=2500, pan=-0.4), w(g + 0.31, "syn_bazalt", -9, od=0.0, do=0.12, tempo=1.7, wyjscie=0.04, pan=0.4)]
    lista += [syn(p - 0.21 + 0.055 * i, "tip", -2 - i, tempo=1.0 + 0.06 * (i % 2), pan=0.05 * i) for i in range(3)]
    lista += [syn(p, "puk", 4, nad=True), syn(p + 0.17, "swierszcz", -8, tempo=0.95, do=0.20, wyjscie=0.03, pan=0.5)]
    t = m["BONK"]
    lista += [syn(t, "bonk_garnek", 13, nad=True, gora=0.5), syn(t, "bonk", 4, od=None, rowno=False, nad=True), syn(t + 0.01, "sprezyna", 0, tempo=1.1, do=0.6, wyjscie=0.3)] + huk(t, 7, 0.7)
    # 7. Prąd wraca, lampki po kolei, jedno mocne szarpnięcie
    e = m["BICIA2"][0]
    lista += [syn(m["WSTAJE"] + 0.05, "prad_wraca", 4, tempo=1.05, nad=True)] + pimpampum(m["WSTAJE"] + 0.09, 0.075, 2)
    lista += [scena(e, "uf_ciagnie", 5, rowno=False, koniec=True, do=0.24, tempo=1.5, wyjscie=0.004, nad=False), syn(e, "promien", 8, tempo=1.45, nad=True), w(e, "br_lapa", 5, do=0.3, tempo=1.2, cieplo=1.0, gora=0.6, wyjscie=0.15, nad=True)]
    # 8. Wielki wdech, wydęte policzki skrzypią coraz wyżej, chwila niczego i jedno suche „plop”
    x, s = m["WDECH"], m["SIORB"]
    lista += [scena(x + 0.10, "uf_wdech", 6, rowno=False, koniec=True, do=0.27, wyjscie=0.01, bez_ciszy=True), syn(x + 0.10, "wsysa", 0, rowno=False, koniec=True, bez_ciszy=True)]
    lista += [syn(x + 0.13, "policzki", -3, do=0.5, tempo=0.5 / (s - 0.07 - x - 0.13), wyjscie=0.006, bez_ciszy=True), syn(s, "plop", 11 if gol else 7, nad=True, bez_ciszy=True)]
    return lista + (_ufo_gol(c, m) if gol else _ufo_obrona(c, m))


OKRZYK_UFO = "film_uf_okrzyk"
SLOWA_UFO = ((0.0, 0.54), (0.54, 1.24))  # „U-F-O” i „INVASION!!” (z_filmu.py, uf_okrzyk)


def _ufo_gol(c, m):
    # glup, glup: piłka przesuwa się w policzku … PTUI!
    p, s, ng = m["PTUI"], m["SIATKA"], c(11.72)
    lista = [syn(m["POLICZKI"], "lyk", 5, nad=True, bez_ciszy=True, do=0.10, wyjscie=0.02), syn(p - 0.012, "guma_ciagnie", 0, rowno=False, koniec=True, do=0.22, tempo=2.2, wyjscie=0.004, nad=True, bez_ciszy=True)]
    lista += [syn(p, "ptui", 13, nad=True, gora=0.4), scena(p + 0.005, "uf_ptu", 9), smig(p + 0.12, 4, tempo=1.5, nad=True, pan=0.1)] + huk(p, 8, 0.6)
    lista += [w(s, "siatka", 7, od=0.30, pan=0.15, nad=True), w(s, "lapa_uderzenie", 7, od=0.09, do=0.5, cieplo=1.0, gora=1.0, wyjscie=0.3, pan=0.1, nad=True)]
    # za piłką lecą graty: pachołek, kaczka, ryba, mleko. Statek wystawia język
    for i, (t, co, db, te) in enumerate(zip(m["GRATY"], ("figura", "kaczka", "plaska", "glug"), (1, 6, 3, 3), (1.5, 1.0, 1.0, 1.0))):
        lista += [syn(t, "ptu", (4, 4, 3, 0)[i], tempo=1.0 + 0.10 * i, nad=True, bez_ciszy=True, pan=0.1), syn(t + 0.060, co, db, tempo=te, nad=True, bez_ciszy=True, pan=(-0.45, 0.4, -0.2, 0.5)[i])]
    lista += [scena(m["BLE"], "uf_ble", -1, nad=False, pan=0.15), syn(m["ZBOZE"], "zboze", -3, pan=-0.1)]
    lista += [syn(t, "puf_trawa", 1, tempo=1.0 + 0.09 * i, pan=0.12 * (i - 1.5)) for i, t in enumerate(m["PALCE"])]
    # napis razem ze wszystkimi trzema nutami naraz; bramkarzowi wyskakują czułki
    lista += pimpampum(ng, 0.0, 7, bez_ciszy=True) + [w(ng, "br_uderzenie", 9, do=0.4, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.2, nad=True)]
    a = m["CZULKI"]
    lista += [syn(a, "boing", 3, nad=True, pan=0.35), syn(a + 0.07, "boing", 0, tempo=1.26, nad=True, pan=0.4), w(m["KOT_LADUJE"], "krok", 3, tempo=0.9, pan=-0.3, nad=True), syn(m["KOSMITA_LADUJE"], "tip", 2, tempo=0.7, nad=True, pan=-0.1), syn(m["KOSMITA_LADUJE"] + 0.05, "boing", -7, tempo=1.6, pan=-0.1)]
    # wspólny taniec: bit na każdy ruch, statek-matka nuci „mru, mru, mruuu”
    t = m["TANIEC"]
    takt = c(F["TANIEC"] + F["TAKT"]) - t
    lista += [syn(t, "taniec", 8, tempo=0.34 / takt, nad=True, bez_ciszy=True, wyjscie=0.2)]
    for i, (od, do) in enumerate(((0.0, 0.13), (0.325, 0.44), (0.64, 0.95))):
        lista += [scena(t + takt * (i + 0.5), "uf_nuci", 2, od=od, do=do, pan=0.35, bez_ciszy=True)]
    # „bye bye!” i gwiazdka
    x, y = m["ODLATUJA"], m["TING"]
    return lista + [scena(x - 0.10, "uf_papa", 2, zwarcie=1.35, pan=-0.1), syn(y, "leci_gwiazda", -10, do=0.22, wspak=True, rowno=False, koniec=True, pan=0.2), syn(y, "dzwoneczek", 0, tempo=1.5, nad=True, pan=0.3)]


def _ufo_obrona(c, m):
    p, b, no = m["PEKA"], m["BONK2"], c(12.02)
    # promień pęka jak recepturka, statek dostaje czkawki, spodki stukają się jak talerzyki
    lista = [syn(p, "gumka", 14, nad=True, bez_ciszy=True), w(p, "odbicie", 5, do=0.25, cieplo=0.8, gora=0.6, wyjscie=0.15, pan=0.1, nad=True, bez_ciszy=True), scena(p + 0.035, "uf_hik", 5, do=0.44, bez_ciszy=True, pan=0.1), syn(b, "talerzyki", 6, nad=True, bez_ciszy=True, pan=-0.15), w(b, "br_lapa", 1, do=0.3, tempo=1.2, cieplo=1.0, gora=0.5, wyjscie=0.15, bez_ciszy=True)]
    # kotek siada na trawie, obok ląduje spodek i kręci się jak moneta
    lista += [w(m["KOT_SPADL"], "krok", 5, tempo=0.8, pan=-0.3, nad=True), scena(m["KOT_SPADL"] + 0.05, "uf_mjau", 0, pan=-0.3), syn(m["SPADA"], "spodek", 5, tempo=1.75, nad=True, bez_ciszy=True, pan=-0.45)]
    # kosmita wysiada, ogląda wgniecenie: „hmm?”. Kartka i urzędowa pieczątka razem z napisem
    lista += [syn(m["WYSIADA"] + 0.055 * i, "tip", 1, nad=True, pan=-0.1) for i in range(2)] + [scena(m["WYSIADA"] - 0.02, "uf_hmm", 3, zwarcie=1.15, pan=-0.1, bez_ciszy=True)]
    lista += [syn(no - 0.015, "perforacja", 2, rowno=False, koniec=True, nad=True, bez_ciszy=True, tempo=1.3), syn(no, "pieczatka", 13, nad=True, gora=0.5), w(no, "br_uderzenie", 5, do=0.4, tempo=1.1, cieplo=1.0, gora=0.6, wyjscie=0.2, nad=True)]
    # czułki opadają, westchnienie; kosmici zwiewają: pum, pam, pim
    z = m["CZYTA"]
    lista += [syn(z, "boing_dol", 4, nad=True, pan=-0.25), scena(z + 0.17, "uf_wzdech", 3, pan=-0.3)]
    return lista + [syn(m["ZWIEWA"] - 0.06 + 0.075 * i, "pim", -2 - 2 * i, tempo=KWARTA ** (2 - i), nad=True, pan=0.2 * i) for i in range(3)]


# ------------------------------------------------------------------ Pufferfish Panic
R = plan("rozdymka")
_KOLEJNO = ("KALUZA", "PLUM", "WYNURZA", "SIADA", "SZTURCH1", "SZTURCH2", "POMYSL", "KOP", "UDERZA", "PUSZCZA", "MALA", "KOT_WPADA", "WDECH", "ODPYCHA", "DUMNA", "WCIAGA", "CISZA", "HIK", "PUUUF")
assert [len(R[k]) for k in ("ODBICIA", "PUFY", "DMUCHA")] == [3, 3, 3] and all(R[a] < R[b] for a, b in zip(_KOLEJNO, _KOLEJNO[1:])), "rozdymka/Plan.luau: inna kolejność chwil, popraw gra_runda11.py"
OKRZYK_RY = "film_ry_okrzyk"
SLOWA_RY = ((0.0, 0.565), (0.575, 1.13))  # „PUFFERFISH” i „PANIC!!” (z_filmu.py, ry_okrzyk)


def puf(t, db, n, **o):
    """PUF!: to samo „fup” o n półtonów niżej niż pierwsze; im niższe, tym więcej dorobionego środka, żeby grało też z telefonu"""
    return [syn(t, "fup", db, **{"tempo": TON ** -n, "gora": 0.4 + 0.05 * n, "cieplo": 0.04 * min(n, 15), "wyjscie": 0.08, **o})]


def rozdymka(gol):
    c = zeg("rozdymka", gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in R.items()}
    # 1. Kałuża, „plum” i z wody wyskakuje ryba: wtedy pada „PUFFERFISH”. Dwa szturchnięcia, PUF, PUF, w przerwie między słowami, i „PANIC!!”
    a, b, k = m["SZTURCH1"], m["SZTURCH2"], m["KOP"]
    s1, s2 = SLOWA_RY
    lista = [syn(m["KALUZA"], "blup", -6, do=0.12, tempo=1.5, wyjscie=0.04), syn(m["PLUM"], "plum", 4, do=0.16), syn(m["WYNURZA"], "chlap", -7, tempo=1.25, do=0.45, stlum=3000, wyjscie=0.2), w(m["WYNURZA"], "pop", -5, tempo=1.2)]
    lista += [syn(m["LAGUNA"], "laguna", -13, do=k - m["LAGUNA"] + 0.1, wejscie=0.2, wyjscie=0.2), syn(m["SIADA"], "plaska", -9, stlum=1800)]
    lista += [okrzyk(*s1, plik=OKRZYK_RY, t=m["PLUM"] + 0.085, db=8, zwarcie=1.14, wyjscie=0.02), okrzyk(*s2, plik=OKRZYK_RY, t=b + 0.135, db=8, zwarcie=1.10, wyjscie=0.03)]
    lista += [syn(a - 0.012, "klik", -5, do=0.05, tempo=1.4, pan=-0.2)] + puf(a, 5, 0, pan=0.05, nad=True, do=0.16) + [syn(b - 0.012, "klik", -5, do=0.05, tempo=1.4, pan=-0.2)] + puf(b, 6, 3, pan=0.05, nad=True, do=0.17)
    # 2. Kopnięcie w coś miękkiego: „boing” i zdziwiony głosik, który oddala się razem z rybą
    lista += [noga(9), syn(k + 0.01, "plazowa", 6, tempo=1.35, nad=True), scena(k + 0.03, "ry_mwep", 1, do=0.32, tempo=0.95, wyjscie=0.15, nad=False)]
    # 3. Odbija się od wody jak piłka plażowa: każde odbicie niższe, głośniejsze i bardziej mokre. Od 1,86 s krzyczy bramkarz, więc nic nie jest `nad`
    for i, t in enumerate(m["ODBICIA"]):
        lista += [syn(t, "plazowa", 4 + 2 * i, tempo=1.15 * 0.84 ** i, cieplo=0.4, pan=(-0.2, 0.2, 0.05)[i]), syn(t + 0.008, "chlap", 0 + 2 * i, tempo=1.25 - 0.22 * i, pan=(-0.25, 0.25, 0.1)[i])] + puf(t + 0.03, 3 + 2 * i, 6 + 3 * i)
    lista += [syn(k + 0.15, "laguna", -7, od=0.5, do=0.5 + m["UDERZA"] - k - 0.15, wejscie=0.2, wyjscie=0.1)]  # między odbiciami słychać wodę
    lista += [w(m["ODBICIA"][2], "br_lapa", 4, do=0.4, tempo=0.9, cieplo=1.0, gora=0.5, wyjscie=0.2)]
    # 4. PLASK o obronę i długi skrzyp ściśniętej gumy
    u = m["UDERZA"]
    lista += [syn(u, "plaska", 10, tempo=0.5, nad=True, cieplo=0.5), syn(u, "plazowa", 9, tempo=0.62, nad=True, cieplo=0.5), syn(u + 0.02, "chlap", 4, tempo=0.75)] + huk(u, 6, 0.7)
    lista += [syn(u + 0.13, "skrzyp_balonu", 2, tempo=0.80, pan=-0.05)]
    # 5. Siłowanie: trzy PUF-y w dół, z każdym wyskakują kolce; ściśnięta guma skrzypi między nimi
    for i, t in enumerate(m["PUFY"]):
        lista += puf(t, 8 + i, 12 + 3 * i, pan=L, nad=i > 0) + [syn(t + 0.035, "kolce", 2 + i, tempo=1.0 - 0.07 * i, nad=True, pan=L), w(t, "br_lapa", 3 + i, do=0.35, tempo=1.0 - 0.08 * i, cieplo=1.0, gora=0.5, wyjscie=0.2, pan=L)]
    z6 = c(6.12)
    lista += [syn(z6, "plazowa", 6, tempo=0.75, nad=True, pan=-0.1, cieplo=0.4), w(z6, "br_uderzenie", 4, do=0.3, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.15, nad=True), syn(m["PUFY"][1] + 0.10, "skrzyp_balonu", -3, od=0.25, tempo=1.1, pan=L)]
    # 6. Dzióbek nie wytrzymuje: „piiiiuuu” … i malutkie „pip”
    p, q = m["PUSZCZA"], m["MALA"]
    lista += [syn(p, "ucieka", 10, tempo=0.36 / (q - p - 0.01), nad=True, bez_ciszy=True, pan=-0.1), syn(q + 0.005, "pip", 1, nad=True, pan=-0.1)]
    # 7. Kotek wpada z rurką, wielki wdech i trzy dmuchnięcia: on coraz wyżej, ryba coraz niżej. Czwarte PUF wyrzuca go z kadru
    d = m["DMUCHA"]
    lista += [syn(m["KOT_WPADA"], "chlap", -1, tempo=1.5, do=0.35, pan=-0.3), syn(m["KOT_WPADA"] + 0.07, "klik", -3, do=0.08, pan=-0.2), scena(d[0] - 0.012, "ry_wdech", 5, rowno=False, koniec=True, do=0.23, wyjscie=0.01, pan=-0.2)]
    for i, t in enumerate(d):
        lista += [syn(t, "rurka", 6 + i, tempo=1.0 + 0.17 * i, nad=True, pan=-0.2)] + puf(t + 0.10, 6 + 1.5 * i, 2 + 4 * i, nad=True, pan=0.05)
    o = m["ODPYCHA"]
    lista += puf(o, 10, 13, nad=True) + [syn(o, "plazowa", 8, tempo=0.8, nad=True, cieplo=0.4), w(o, "br_uderzenie", 4, do=0.35, tempo=1.0, cieplo=1.0, gora=0.6, wyjscie=0.2, nad=True), scena(o + 0.04, "ry_miaaa", 4, do=0.52, wyjscie=0.35, tempo=1.05, pan=-0.6)]
    lista += [scena(m["DUMNA"] + 0.02, "ry_hmf", 3, tempo=0.62, pan=0.1, nad=False)]
    # 8. Sama nabiera powietrza, guma skrzypi coraz wyżej … cisza, „hik!”
    x, y, h = m["WCIAGA"], m["CISZA"], m["HIK"]
    lista += [scena(y - 0.01, "ry_wdech", 3, rowno=False, koniec=True, do=0.29, tempo=1.0, wyjscie=0.01, bez_ciszy=True, pan=0.05), syn(y - 0.01, "skrzyp_balonu", 1, rowno=False, koniec=True, tempo=1.45, bez_ciszy=True, wyjscie=0.01)]
    lista += [scena(h, "ry_hik", 9, do=0.10, wyjscie=0.02, bez_ciszy=True)]
    # 9. PUUUUF
    f = m["PUUUF"]
    krotko = {} if gol else dict(do=0.075, wyjscie=0.05, bez_ciszy=True)  # w obronie zaraz (11,00) tyka ją pazurek
    lista += [syn(f, "puuuf", 13 if gol else 8, nad=True, gora=0.6, cieplo=0.4, **krotko), syn(f, "puuuf", 7 if gol else 3, tempo=2.0, nad=True, **krotko)] + huk(f, 6 if gol else 3, 1.0 if gol else 0.12, bez_ciszy=not gol)
    return lista + (_rozdymka_gol(c, m) if gol else _rozdymka_obrona(c, m))


def _rozdymka_gol(c, m):
    f, u, ng = m["PUUUF"], m["KOREK"], c(11.72)
    lista = [syn(f + 0.05, "chlap", 6, tempo=0.6, nad=True)]  # woda rozchodzi się kręgiem
    # FUMP: korek w butelce; słupki trzeszczą, chlust dookoła
    lista += [syn(u, "fump", 13, nad=True, gora=0.5, cieplo=0.4), w(u, "siatka", 4, od=0.30, pan=0.15, nad=True), syn(u + 0.02, "chlap", 8, tempo=0.7, nad=True, pan=-0.2), syn(u + 0.05, "slupek", -4, pan=0.2)] + huk(u, 6, 0.6)
    lista += [syn(u + 0.14, "skrzyp_balonu", 0, tempo=0.9, do=0.22, pan=0.15)]
    # napis: trzy PUF-y naraz, akord w dur
    lista += [e for n in (12, 8, 5) for e in puf(ng, 7, n, nad=True, bez_ciszy=True)] + [syn(ng, "plazowa", 7, nad=True, cieplo=0.4), w(ng, "br_uderzenie", 7, do=0.4, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.2, nad=True)]
    lista += [syn(m["KOT_LADUJE"], "chlap", 2, tempo=1.3, pan=-0.3, nad=True), scena(m["KOT_LADUJE"] + 0.05, "ry_hihi", 5, pan=-0.2), scena(m["KOT_LADUJE"] + 0.24, "ry_mmm", 2, do=0.32, tempo=0.95, pan=0.3)]
    # korek puszcza i balon lata po stadionie; siada kotkowi na głowie
    s, g = m["SPUSZCZA"], m["NA_GLOWIE"]
    te = 0.74 / (g - s - 0.03)
    lista += [w(s, "pop", 7, tempo=0.8, nad=True)] + [syn(s + 0.03, "lata_" + e, 9, tempo=te, nad=True, bez_ciszy=True, pan=p, wyjscie=0.01) for e, p in (("l", -0.9), ("p", 0.9))]
    lista += puf(g, 6, -4, nad=True, bez_ciszy=True) + [syn(g, "plaska", 5, tempo=1.1, nad=True, pan=-0.1), scena(g + 0.06, "uf_mru", -1, do=0.16, pan=-0.2)]
    # bańka: „blup … pik”, zadowolone „mwep”
    x, y = m["BANKA"], m["WSKAKUJE"]
    return lista + [syn(x - 0.03, "blup", 1, tempo=1.3, do=0.16, nad=True, bez_ciszy=True), syn(x + 0.125, "plim", -2, tempo=1.5, do=0.12, nad=True, bez_ciszy=True), scena(x + 0.15, "ry_mwep", 4, do=0.24, tempo=1.05, bez_ciszy=True), syn(y - 0.05, "plum", 9, nad=True, bez_ciszy=True)]


def _rozdymka_obrona(c, m):
    p, la, pl, no = m["PAZUREK"], m["W_LAPACH"], m["PLUJE"], c(12.02)
    # „tik” pazurka i balon ucieka w pętlę po niebie
    lista = [syn(p, "klik", 10, do=0.05, tempo=1.3, nad=True, bez_ciszy=True), syn(p + 0.012, "petla_balonu", 13, tempo=0.68 / (la - p - 0.03), nad=True, bez_ciszy=True, pan=0.05)]
    lista += [syn(m["SPADL"], "chlap", -2, tempo=1.4, do=0.35, pan=-0.35, bez_ciszy=True), scena(m["SPADL"] + 0.04, "ry_hmf", 0, tempo=0.75, stlum=1100, pan=-0.35, bez_ciszy=True)]
    # „pac”: malutka siedzi w łapach i pluje bramkarzowi w nos; kropla „ding” razem z napisem
    lista += [syn(la, "plaska", 7, tempo=1.2, nad=True, pan=0.1), w(la, "br_lapa", 6, do=0.35, tempo=1.1, cieplo=1.0, gora=0.6, wyjscie=0.2, nad=True)] + puf(la + 0.02, 5, -5, nad=True) + [scena(la + 0.09, "ry_mwep", 1, do=0.13, tempo=1.15, pan=0.1)]
    lista += [syn(pl, "psik", 2, tempo=0.13 / (no - pl - 0.015), nad=True, bez_ciszy=True, pan=0.1), syn(no, "plim", 9, tempo=1.26, nad=True, do=0.5), syn(no, "plaska", 6, tempo=1.35, nad=True, pan=0.15), w(no, "br_uderzenie", 5, do=0.35, tempo=1.15, cieplo=1.0, gora=0.7, wyjscie=0.2, nad=True)]
    # z kotka też schodzi powietrze i siada w wodzie
    a, b, k = m["WYDECH"], m["USIADL"], m["PILKA"]
    lista += [syn(a, "ucieka", 3, tempo=0.36 / (b - a), stlum=4200, nad=True, pan=-0.3), syn(b, "plaska", 6, tempo=0.85, nad=True, pan=-0.3), syn(b + 0.01, "chlap", 1, tempo=1.1, pan=-0.3), scena(b + 0.08, "uf_wzdech", -2, do=0.32, pan=-0.3)]
    return lista + [syn(k, "plum", 6, nad=True, pan=0.1)]


# ------------------------------------------------------------------ Saturn Slingshot
S = plan("planety")
_KOLEJNO = ("PAC", "WSCHOD", "WZESZEDL", "LAPIE", "NACIAGNIETA", "CISZA", "PUSZCZA", "KOP", "UDERZA", "GUMA", "WYGINA", "NAJGORZEJ", "PROSTUJE", "NAPINA", "WIDZ", "CISZA2", "RUSZAJA", "SKLADA")
assert [len(S[k]) for k in ("KROKI", "MIJA", "USTAWIA", "STUKI", "PROBUJE")] == [3, 3, 4, 4, 2] and all(S[a] < S[b] for a, b in zip(_KOLEJNO, _KOLEJNO[1:])), "planety/Plan.luau: inna kolejność chwil, popraw gra_runda11.py"
OKRZYK_PL = "film_pl_okrzyk"
SLOWA_PL = ((0.0, 0.545), (0.555, 1.28))  # „SATURN” i „SLINGSHOT!!” (z_filmu.py, pl_okrzyk)
MARS, NEPTUN, JOWISZ, SATURN = 7, 0, -4, -9  # półtony względem H4: Fis5, H4, G4, D4
RZAD = (SATURN, JOWISZ, NEPTUN, MARS)  # tak biegnie impuls: od Saturna do piłki


def kula(t, n, db, **o):
    """planeta stuka: drewniane „tok” na swojej nucie; n: półtony względem H4"""
    return syn(t, "kula", db, **{"tempo": TON ** n, **o})


def impuls(t, db, odstep=0.035, wyzej=0, wspak=False, pan=0.0, **o):
    """kołyska Newtona: impuls przebiega przez cztery planety; w górę: atak, wspak (w dół): obrona. Ostatnia kula najgłośniej"""
    return [kula(t + odstep * i, n + wyzej, db + i - 3, pan=pan + (0.10 * i - 0.15) * (-1 if wspak else 1), **o) for i, n in enumerate(RZAD[::-1] if wspak else RZAD)]


def planety(gol):
    c = zeg("planety", gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in S.items() if n not in ("STUK", "MARS_R")}
    # 1. Trącona piłka wypuszcza trzy małe planety, zza boiska wschodzi Saturn; „SATURN” pada, gdy stoi
    a, sat, pu, k = m["PAC"], m["WZESZEDL"], m["PUSZCZA"], m["KOP"]
    s1, s2 = SLOWA_PL
    lista = [w(a, "krok", 2, tempo=1.3, pan=-0.2)] + [kula(a + 0.012 + 0.030 * i, n + 12, -1, do=0.09, wyjscie=0.04, pan=(-0.3, 0.0, 0.3)[i]) for i, n in enumerate((JOWISZ, NEPTUN, MARS))]
    lista += [syn(sat - 0.27, "wschod", -1, stlum=700), scena(sat + 0.02, "pl_chrapie", -10, do=0.35, stlum=700, wyjscie=0.2, pan=0.15, nad=False)]
    lista += [okrzyk(*s1, plik=OKRZYK_PL, t=a + 0.115, db=8, zwarcie=1.10, wyjscie=0.02), okrzyk(*s2, plik=OKRZYK_PL, t=pu - 0.635, db=8, zwarcie=1.16, wyjscie=0.03)]
    # trzy kroki do tyłu z pierścieniem w łapach: guma stęka coraz wyżej, wszystko pod głosem
    for i, t in enumerate(m["KROKI"]):
        lista += [syn(t, "krok_gumy", -3 + i, tempo=TON ** (2 * i), stlum=1500, pan=-0.2), w(t, "krok", -5, tempo=0.9, pan=-0.25)]
    lista += [syn(m["NACIAGNIETA"], "drzy_guma", -11, do=pu - m["NACIAGNIETA"] - 0.02, stlum=1300, wyjscie=0.02)]
    # 2. TWANG! kotek leci i kopie
    lista += [syn(pu, "twang", 13, nad=True, gora=0.4, do=0.33, wyjscie=0.12, bez_ciszy=True), w(pu, "br_uderzenie", 3, do=0.25, tempo=1.2, cieplo=1.0, gora=0.6, wyjscie=0.12, nad=True), smig(k - 0.10, -3, tempo=1.6, pan=-0.1)]
    lista += [noga(9), kula(k + 0.008, MARS + 5, 3, nad=True)]
    # 3. Piłka okrąża Marsa, Neptuna i Jowisza: „wziu” i nuta planety, która się budzi. Potem wskakują w rząd: tik, tok, tok, TOK. Tu krzyczy bramkarz
    for i, (t, n) in enumerate(zip(m["MIJA"], (MARS, NEPTUN, JOWISZ))):
        lista += [syn(t - 0.10, "wziu", 3 + i, tempo=1.10 - 0.12 * i, pan=(-0.3, 0.3, -0.2)[i]), kula(t + 0.03, n, 3 + i, pan=(-0.3, 0.3, -0.2)[i]), kula(t + 0.03, n - 12, -1 + i, pan=(-0.3, 0.3, -0.2)[i])]
    for i, (t, n) in enumerate(zip(m["USTAWIA"], RZAD[::-1])):
        lista += [kula(t, n, 4 + i, pan=0.05 * i), kula(t, n - 12, 0 + i, cieplo=0.5)]
    # 4. Cały rząd wpada na piłkę jak wagony: cztery zderzenia i uderzenie
    u = m["UDERZA"]
    lista += [syn(u, "wielki_tuk", 8, tempo=1.12, nad=True, do=0.35)] + huk(u, 7, 0.8) + impuls(u + 0.035, 6, nad=True) + [w(u + 0.105, "br_uderzenie", 4, do=0.4, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.2, nad=True)]
    lista += [syn(m["GUMA"], "flup", 4, pan=-0.1)]
    # 5. Kołyska: Saturn cofa się na gumie i stuka, impuls biegnie do piłki
    st, z6 = m["STUKI"], c(6.12)
    for i, t in enumerate(st):
        lista += [syn(t - 0.01, "krok_gumy", 0 + i, rowno=False, koniec=True, do=0.12, tempo=TON ** (2 * i), pan=L), w(t, "br_lapa", 4 + i, do=0.35, tempo=1.0 + 0.05 * i, cieplo=1.0, gora=0.6, wyjscie=0.2, pan=L)]
        lista += impuls(t, 7 + 1.5 * i, odstep=0.030, wyzej=(0, 2, 4, 6)[i], pan=L / 2, nad=i > 0) + [kula(t, SATURN - 12, 5 + i, cieplo=0.6, nad=True, pan=L)]
    lista += [syn(z6, "wielki_tuk", 4, tempo=0.9, do=0.25, nad=True, pan=-0.05), w(z6, "br_uderzenie", 3, do=0.3, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.15, nad=True)]
    # 6. Rząd się wygina: guma jęczy, planety klekocą o siebie bez rytmu. Saturn próbuje raz … i szarpie
    x, y, p = m["WYGINA"], m["NAJGORZEJ"], m["PROSTUJE"]
    lista += [syn(x, "jek_gumy", 6, tempo=0.46 / (y - x), nad=True, pan=-0.05), scena(x + 0.10, "pl_kreci", 0, do=0.34, tempo=1.3, pan=-0.2, nad=False)]
    lista += [kula(x + (y - x) * u_, n, 3 - 4 * u_, pan=pan, do=0.12, wyjscie=0.05) for u_, n, pan in ((0.02, MARS, 0.2), (0.17, JOWISZ, -0.1), (0.25, MARS, 0.25), (0.44, NEPTUN, 0.1), (0.50, SATURN, -0.3), (0.68, MARS, 0.2), (0.90, JOWISZ, -0.1))]
    q = m["PROBUJE"][0]
    lista += [syn(q, "proba", 2, tempo=0.40 / (m["PROBUJE"][1] - q), nad=True, pan=-0.2, bez_ciszy=True), scena(q + 0.02, "pl_wysilek", -2, do=0.24, wyjscie=0.10, pan=-0.2)]
    lista += [syn(p, "twang", 9, tempo=1.2, do=0.30, wyjscie=0.15, nad=True)] + impuls(p, 9, odstep=0.012, wyzej=2, nad=True) + [w(p, "br_uderzenie", 4, do=0.3, tempo=1.1, cieplo=1.0, gora=0.7, wyjscie=0.15, nad=True), scena(p + 0.06, "pl_hura", 1, do=0.30, wyjscie=0.10, tempo=1.1, pan=0.2, nad=False)]
    # 7. Wszystkie cofają się naraz: guma skrzypi i urywa się w pół oddechu. Cisza, cztery buzie. Świst … TUK!
    wi, ru, sk = m["WIDZ"], m["RUSZAJA"], m["SKLADA"]
    lista += [syn(wi - 0.002, "napina_gume", 6, rowno=False, koniec=True, do=0.40, tempo=0.40 / (wi - m["NAPINA"] + 0.06), wyjscie=0.006, nad=True, bez_ciszy=True), syn(wi + 0.05, "drzy_guma", -17, do=0.40, tempo=1.5, bez_ciszy=True, wejscie=0.05, wyjscie=0.15)]
    lista += [syn(sk - 0.012, "wsysa", 3, rowno=False, koniec=True, do=sk - ru, tempo=1.0, wyjscie=0.004, bez_ciszy=True)]
    o = {} if gol else dict(do=0.07, wyjscie=0.05, bez_ciszy=True)  # w obronie głucho i krótko: zaraz impuls wraca
    lista += [syn(sk, "wielki_tuk", 14 if gol else 9, nad=True, gora=0.5, **o), syn(sk, "wielki_tuk", 8 if gol else 4, tempo=0.5, nad=True, **o)] + huk(sk + 0.030, 9 if gol else 4, 1.2 if gol else 0.12, bez_ciszy=not gol)
    return lista + (_planety_gol(c, m) if gol else _planety_obrona(c, m))


def _planety_gol(c, m):
    s, ng, x = m["SIATKA"], c(11.72), m["SIADA"]
    lista = [smig(m["SKLADA"] + 0.20, 3, tempo=1.35, nad=True, pan=0.1), kula(m["SKLADA"] + 0.02, MARS + 12, 3, nad=True)]
    lista += [w(s, "siatka", 7, od=0.30, pan=0.15, nad=True), w(s, "lapa_uderzenie", 7, od=0.09, do=0.6, cieplo=1.0, gora=0.9, wyjscie=0.35, pan=0.1, nad=True)]
    # planety spadają z gwizdem nad bramkę, napis na wszystkich czterech nutach; Saturn siada na poprzeczce i kręci pierścieniem jak hula-hopem
    lista += [syn(s + 0.02, "gwizdze_dol", 1, tempo=0.36 / (ng - s - 0.05), pan=0.05)]
    lista += [kula(ng, n, 9, nad=True, pan=0.12 * i - 0.18) for i, n in enumerate(RZAD)] + [w(ng, "br_uderzenie", 7, do=0.4, tempo=1.05, cieplo=1.0, gora=0.8, wyjscie=0.2, nad=True)]
    lista += [w(x, "lapa_uderzenie", 6, od=0.09, do=0.6, tempo=0.9, cieplo=1.0, gora=0.8, wyjscie=0.3, nad=True), kula(x, SATURN - 12, 6, nad=True, cieplo=0.6), syn(x + 0.03, "slupek", -2, pan=0.1), syn(x + 0.12, "drewno", 0, tempo=1.3, pan=0.1)]
    lista += [syn(x + 0.05, "flup", 5, nad=True, pan=0.05), syn(x + 0.10, "hula", 5, do=1.75, wyjscie=0.4, pan=0.1)]
    # kotek wjeżdża na Marsie i macha; spadające gwiazdy grają nuty planet z góry na dół
    k, g = m["KOT_LADUJE"], m["MACHA"]
    lista += [syn(k - 0.30, "toczy_sie", 4, wspak=True, nad=True, pan=-0.35), w(k, "krok", 4, tempo=0.9, pan=-0.25, nad=True), scena(k + 0.05, "pl_juhu", 5, pan=-0.2), scena(x + 0.35, "pl_mrr", -2, do=0.45, pan=0.2, nad=False)]
    krok = c(S["MACHA"] + 0.34) - g
    lista += [syn(g + krok * i, "spada_gwiazdka", 4, tempo=TON ** n, nad=True, pan=(-0.5, 0.4, -0.2, 0.5, -0.4, 0.2)[i]) for i, n in enumerate((0, -7, -11, -16, -11, -7))]
    # kosmos wciąga się z powrotem do piłki
    z = c(14.42)
    return lista + [syn(z - 0.10, "wsysa", 4, rowno=False, koniec=True, tempo=1.3, nad=True, bez_ciszy=True), kula(z - 0.095, MARS + 5, 7, nad=True, bez_ciszy=True)]


def _planety_obrona(c, m):
    o, n, y, no, lap = m["ODBITA"], m["W_NOS"], m["NA_OCZY"], c(12.02), c(11.70)
    # impuls wraca: cztery nuty w dół, prosto w nos Saturna
    lista = impuls(o, 14, odstep=0.030, wspak=True, nad=True, bez_ciszy=True) + [w(o, "br_uderzenie", 4, do=0.25, tempo=1.2, cieplo=1.0, gora=0.8, wyjscie=0.12, nad=True, bez_ciszy=True)]
    lista += [syn(n, "boink", 11, nad=True, pan=-0.2), scena(n + 0.10, "pl_kreci", 5, do=0.62, tempo=1.15, wyjscie=0.25, pan=-0.2)]
    lista += [syn(y, "flup", 7, tempo=0.85, nad=True, pan=-0.2), syn(m["KLAP"], "plaska", 3, tempo=0.9, nad=True, pan=-0.35), w(m["KLAP"], "krok", 3, tempo=0.8, pan=-0.35, nad=True)]
    # dwie małe planety ćwierkają mu nad głową, coraz ciszej
    lista += [syn(lap + 0.06 + 0.17 * i, "cwierk", 0 - 1.5 * i, tempo=(1.0, 0.84)[i % 2], nad=True, bez_ciszy=True, pan=(-0.45, 0.15)[i % 2]) for i in range(6) if abs(lap + 0.06 + 0.17 * i - no) > 0.09]
    # Mars dotacza się do łap: „puk” razem z napisem. Kotek go przytula
    p = m["PRZYTULA"]
    lista += [syn(no - 0.012, "toczy_sie", 2, rowno=False, koniec=True, do=0.30, nad=True, pan=-0.3), kula(no, MARS, 9, nad=True, pan=-0.25), kula(no, JOWISZ, 6, nad=True, pan=-0.2), w(no, "br_uderzenie", 5, do=0.35, tempo=1.15, cieplo=1.0, gora=0.7, wyjscie=0.2, nad=True)]
    lista += [scena(p - 0.02, "pl_mruk", 6, pan=-0.2)] + [kula(p + 0.05 + 0.09 * i, q, 1, tempo=TON ** q, pan=0.1 * i - 0.2, sala=0.10) for i, q in enumerate((SATURN, NEPTUN, MARS))]
    z = c(13.40)
    return lista + [syn(z, "wsysa", -1, rowno=False, koniec=True, tempo=1.4, nad=True, pan=-0.2), kula(z + 0.01, MARS + 5, 3, nad=True, pan=-0.2)]


STRZELCY = {"mlot": mlot, "ufo": ufo, "rozdymka": rozdymka, "planety": planety}
BRAMKARZE = {}
KONIEC_OBRONY = {"mlot": 8.80, "ufo": 8.50, "rozdymka": 8.75, "planety": 8.30}
PRZED_STRZALEM = {"mlot": 0, "ufo": 0, "rozdymka": 0, "planety": 0}  # głośności przygotowania są wpisane wprost
CEL = {f"{n}_{w_}": db for n in STRZELCY for w_, db in (("Gol", -18.2), ("Obrona", -19.5))}


def _wielkie_mlot(gol):
    """własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim)"""
    c = zeg("mlot", gol)
    return ([(c(M["KUJE"][1]), 0.6), (c(M["KUJE"][2]), 0.0), (c(M["BICIA"][0]), 0.35), (c(M["BICIA"][1]), 0.35), (c(M["SLABY"]), 0.10), (c(M["BICIA"][3]), 0.35), (c(10.62), 0.0), (c(M["PRZEBIJA"]), 0.0)]
            + ([(c(M["WBIJA"]), 0.25), (c(M["MRUGA"]), 0.35)] if gol else [(c(11.30), 0.65), (c(M["PRZESTAJE"]), 0.15), (c(M["NA_LAPE"]), 0.25)]))


def _wielkie_ufo(gol):
    c = zeg("ufo", gol)
    return ([(c(F["HAMUJE"]), 0.5), (c(F["MATKA_STOI"]), 0.4)] + [(c(t), 0.35) for t in F["BICIA"] + F["BICIA2"]] + [(c(F["GASNIE"]), 0.05), (c(F["PUK"]), 0.2), (c(F["BONK"]), 0.0), (c(F["SIORB"]), 0.0)]
            + ([(c(F["PTUI"]), 0.0), (c(F["TANIEC"]), 0.4)] if gol else [(c(F["MANDAT"]), 0.1)]))


def _wielkie_rozdymka(gol):
    c = zeg("rozdymka", gol)
    return ([(c(R["SZTURCH2"]), 0.6)] + [(c(t), 0.4) for t in R["PUFY"] + R["DMUCHA"]] + [(c(R["PUSZCZA"]), 0.3), (c(R["MALA"]), 0.1), (c(R["ODPYCHA"]), 0.4), (c(R["CISZA"]), 0.0), (c(R["PUUUF"]), 0.0)]
            + ([(c(R["SPUSZCZA"]), 0.1), (c(R["NA_GLOWIE"]), 0.3)] if gol else [(c(R["PAZUREK"]), 0.0)]))


def _wielkie_planety(gol):
    c = zeg("planety", gol)
    return ([(c(S["CISZA"]), 0.1), (c(S["PUSZCZA"]), 0.2)] + [(c(t), 0.35) for t in S["STUKI"]] + [(c(S["PROSTUJE"]), 0.15), (c(S["WIDZ"]), 0.0), (c(S["SKLADA"]), 0.0)] + ([(c(S["SIADA"]), 0.4)] if gol else [(c(S["ODBITA"]), 0.1), (c(S["W_NOS"]), 0.3), (c(11.30), 0.6)]))


WIELKIE = {"mlot": _wielkie_mlot, "ufo": _wielkie_ufo, "rozdymka": _wielkie_rozdymka, "planety": _wielkie_planety}
