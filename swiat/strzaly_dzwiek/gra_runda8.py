# -*- coding: utf-8 -*-
"""Tor strzału ósmej rundy: Butterfly Effect (`skrzydla`). Składa go gra.py do czwartego nagrania (crycket11_pojedynki4.ogg), na końcu, więc reszta stoi, gdzie stała.

Bez generatora: tylko nagrania, które już były w `oryginaly/`, i synteza (synteza.py, „ósma runda”).
Chwile czyta wprost z zrodla/pojedynek/Ataki/skrzydla/Plan.luau (i skoki roju ze Strzal.luau): gdy autor strzału coś przesunie, wystarczy złożyć tor od nowa.

Pomysł: KONTRAST. Na początku prawie nic (papierowe skrzydełka, świerszcze, oddech), a potem największy łopot w grze.
MOTYW motyla to trzy nuty dzwonka: G, E, C w górę, a ostatnia pada równo z machnięciem. Malutki gra dwa razy tak samo (1,92 i 9,30): za drugim razem dziecko już wie, co zaraz będzie.
W golu te same trzy nuty dzwonią wielkie jak dom, a w obronie opadają po mollowemu.
FAŁSZYWA ŚMIERĆ (scena 7,55–9,42): strzał zwalnia tu grę (WOLNO w StylAtaku.luau), więc jest czas na żart: olbrzym gaśnie, cisza, świerszcze z początku, malutki motyw, pół oddechu i dopiero wtedy wielki powrót.
OKRZYK w dwóch kawałkach: szept „バタフライ…”, zanim motylek machnie, i krzyk „エフェクト！” na rój, który się podwaja. Głos nagrano dla filmu, syntezatorem na tym komputerze
(`oryginaly/glos_strzelca_motyl.wav`, obok opis i licencja; w tym samym pliku od 2,01 s jest wersja jednym tchem).
"""
import re

import numpy as np

import gra
from gra import K, L, U, noga, okrzyk
from gra_nowe import nuty, skrzydlo
from gra_runda5 import ATAKI, _final, bum
from kiedy import w

FINAL = {"skrzydla": _final("skrzydla")}
GS = "glos_strzelca_motyl"


def zeg(gol):
    """chwila sceny → czas gry tego strzału: po golu dłuższy finał (FINAL), a w siłowaniu zwolniona „fałszywa śmierć” (WOLNO)"""
    return gra.zegar(FINAL["skrzydla"] if gol else 0.0, gra.wolne("skrzydla"))


# ------------------------------------------------------------------ chwile z planu strzału
def _plan():
    """nazwa → chwila sceny albo lista chwil"""
    kod = (ATAKI / "skrzydla" / "Plan.luau").read_text(encoding="utf-8").replace("Czas.U1", "3.10").replace("Czas.KON", "5.00")
    p = {n: float(v) for n, v in re.findall(r"\b([A-Z][A-Z_0-9]+) = ([\d.]+)\b", kod[kod.index("local P = {"): kod.index("P.machniecie")])}
    p |= {n: [float(x) for x in v.split(",")] for n, v in re.findall(r"\b(BICIA2?) = \{ ([\d., ]+) \}", kod)}
    faza = re.search(r"local FAZA = \{(.*)\}", kod).group(1)
    p["FAZA"] = [(p[a[2:]] if a.startswith("P.") else float(a), float(b)) for a, b in re.findall(r"\{ ([\w.]+), ([\d.]+) \}", faza)]
    strzal = re.search(r"local SKOKI = \{ ([\d., ]+) \}", (ATAKI / "skrzydla" / "Strzal.luau").read_text(encoding="utf-8"))
    p["SKOKI"] = [float(x) for x in strzal.group(1).split(",")]  # kiedy rój się podwaja
    return p


M = _plan()


def faza(t):
    """ile machnięć zrobił złoty motylek do chwili t; to samo liczy L.klucze w grze"""
    x, y = np.array(M["FAZA"]).T
    d = np.diff(y) / np.diff(x)
    m = np.concatenate([[0], np.where(d[:-1] * d[1:] > 0, 2 * d[:-1] * d[1:] / np.where(d[:-1] + d[1:] == 0, 1, d[:-1] + d[1:]), 0), [0]])
    i = np.clip(np.searchsorted(x, t, "right") - 1, 0, len(x) - 2)
    h = x[i + 1] - x[i]
    u = np.clip((t - x[i]) / h, 0, 1)
    return (2 * u**3 - 3 * u**2 + 1) * y[i] + (u**3 - 2 * u**2 + u) * h * m[i] + (3 * u**2 - 2 * u**3) * y[i + 1] + (u**3 - u**2) * h * m[i + 1]


def machniecia(od, do):
    """chwile SCENY, w których złoty motylek uderza skrzydełkami w dół"""
    t = np.arange(od, do, 0.001)
    f = faza(t) - 0.18
    return [float(x) for x in t[1:][np.floor(f[1:]) > np.floor(f[:-1])]]


# ------------------------------------------------------------------ głosy motyla
MOTYW = (1.0, 0.8409, 1.3348)  # G, E, C
SMUTNY = (1.0, 0.7937, 0.6674)  # G, Es, C w dół
ODSTEP = 0.070  # tyle między nutami malutkiego motywu


def pf(t, db, ton=1.0, **o):
    """jedno machnięcie papierowych skrzydełek"""
    return w(t, "syn_trzepot", db, **{"od": 0.0, "tempo": ton, "wejscie": 0.001, "wyjscie": 0.01, "pan": 0.0, **o})


def dzyn(t, db, ton=1.0, **o):
    return w(t, "syn_dzwoneczek", db, **{"od": 0.0, "tempo": ton, "wejscie": 0.0005, "wyjscie": 0.25, "pan": 0.0, "nad": True, "bez_ciszy": True, **o})


def dzwon(t, db, ton=1.0, **o):
    """wielki dzwon i ten sam dzwoneczek dwie oktawy wyżej, więc słychać go też na telefonie"""
    pan = o.pop("pan", 0.0)
    return [w(t, "syn_dzwon_motyla", db, **{"od": 0.0, "tempo": ton, "wejscie": 0.0005, "wyjscie": 1.0, "pan": pan, "nad": True, **o}), dzyn(t, db - 5, ton, pan=pan, do=0.7, wyjscie=0.4)]


def motyw(t, db=-1, **o):
    """trzy malutkie nuty; ostatnia równo z machnięciem w chwili t"""
    return [dzyn(t - ODSTEP * (2 - i), db + (0, -1, 2)[i], m, do=0.95 if i == 2 else 0.30, wyjscie=0.25 if i == 2 else 0.15, **o) for i, m in enumerate(MOTYW)] + [pf(t, db - 6, 0.9, nad=True, bez_ciszy=True)]


def zagiel(t, db, ton=1.0, szer=0.4, **o):
    """dwa olbrzymie skrzydła naraz: lewe i, ledwo później, niższe prawe"""
    return [w(t, "syn_zagiel", db, **{"od": 0.0, "tempo": ton, "wejscie": 0.0005, "wyjscie": 0.25, "pan": -szer, **o}), w(t + 0.012, "syn_zagiel", db - 1, **{"od": 0.0, "tempo": 0.92 * ton, "wejscie": 0.0005, "wyjscie": 0.25, "pan": szer, **o})]


def podmuch(t, db, ton=1.0, **o):
    return w(t, "syn_podmuch", db, **{"od": 0.0, "tempo": ton, "wejscie": 0.005, "wyjscie": 0.3, "pan": 0.0, **o})


def wdech(t, db, dl, **o):
    """olbrzym nabiera powietrza; urywa się w chwili t"""
    return w(t, "syn_podmuch", db, **{"od": 0.0, "do": 1.3, "tempo": 1.3 / dl, "wspak": True, "koniec": True, "wejscie": 0.3 * dl, "wyjscie": 0.012, "pan": 0.0, "bez_ciszy": True, **o})


def roj(t, db, dl, slizg=(1.0, 1.0), od=0.0, **o):
    """szum setek skrzydełek; dl: ile sekund ma trwać po zmianie wysokości"""
    return w(t, "syn_roj", db, **{"od": od, "do": od + dl * float(np.mean(slizg)), "slizg": slizg, "wejscie": 0.03, "wyjscie": 0.2, "pan": 0.0, **o})


def mrr(t, db, dl=0.62, **o):
    """kocie „mrrr” olbrzyma: jedno mruknięcie małego kotka, zwolnione, i pod nim warknięcie"""
    pan, nad = o.pop("pan", 0.0), o.pop("nad", True)
    return [w(t, "mruk", db, od=0.27, do=0.61, tempo=0.34 / dl, dol=60, cieplo=0.7, gora=0.5, wejscie=0.02, wyjscie=0.12, pan=pan, nad=nad, **o),
            w(t + 0.01, "br_zly", db - 4, od=0.16, do=0.16 + 0.85 * dl, tempo=0.85, dol=60, cieplo=0.6, gora=0.4, wejscie=0.03, wyjscie=0.2, pan=pan, nad=nad, **o)]


def machniecie(t, db, ton=1.0, **o):
    """ciężki łopot w siłowaniu: skrzydła, żagiel i krótki podmuch w bramkarza"""
    return [skrzydlo(t, db, tempo=1.25 * ton, pan=L, **o)] + zagiel(t, db - 2, ton, 0.3, do=0.55, **o) + [podmuch(t, db - 3, 1.15 * ton, do=0.75, pan=0.15, **o)]


# ------------------------------------------------------------------ Butterfly Effect
def skrzydla(gol):
    c = zeg(gol)
    m = {n: c(v) if isinstance(v, float) else [c(x) for x in v] for n, v in M.items() if n != "FAZA"}  # wszystko w czasie gry
    lista = [okrzyk(0.0, 0.585, plik=GS, t=0.17, db=4, wyjscie=0.10), okrzyk(0.885, 1.51, plik=GS, t=m["SKOKI"][2] - 0.015, db=7, zwarcie=1.10, wyjscie=0.05)]

    # 1. Prawie cisza: motylek krąży wokół głowy kotka (słychać, z której strony), świerszcze milkną, gdy unosi skrzydła
    lista += [w(t, "syn_swierszcz", -13, od=0.0, tempo=m_, pan=p, wyjscie=0.03) for t, m_, p in ((0.03, 1.0, -0.65), (0.17, 0.93, 0.7), (0.31, 1.0, -0.65), (0.42, 0.93, 0.7))]
    bicia = machniecia(M["WYLOT"], M["SIADA"] - 0.03)
    lista += [pf(c(x), -10 + 2 * np.sin(1.9 * i), 1.05 + 0.10 * (-1) ** i, pan=0.55 * np.cos(1.15 * i)) for i, x in enumerate(bicia)]
    lista += [w(m["NOS_KOTKA"] + 0.10, "syn_chuch", -12, wspak=True, koniec=True, tempo=1.5, wejscie=0.05, wyjscie=0.03, pan=-0.2), dzyn(m["SIADA"], -17, 2.0, do=0.3, pan=0.05)]
    # 2. Jedno machnięcie
    lista += motyw(m["MACH"])
    # 3. Rój się podwaja: 2, 4, 8, 16 machnięć między skokami i na każdy skok nuta wyżej; piąty skok to już chmura
    skoki = m["SKOKI"]
    for f, (a, b) in enumerate(zip(skoki[:-1], skoki[1:])):
        n = 2 ** (f + 1)
        lista += [pf(a + (b - a) * i / n, (-16, -12, -9, -6)[f], (0.95, 1.05, 1.15, 1.3)[f], pan=(0.2 + 0.13 * f) * (-1) ** i) for i in range(n)]
    lista += [pf(t, -11 + 2.5 * f, 0.62, cieplo=0.4) for f, t in enumerate(skoki) if f] + [dzyn(t, -14 + 2.5 * f, m_, do=0.4, pan=0.1 * (-1) ** f, nad=False) for f, (t, m_) in enumerate(zip(skoki, (0.3337, 0.4204, 0.5, 0.6674, 0.8409))) if f]
    lista += [roj(U - 0.03, 2, U - 0.03 - skoki[2], (0.75, 1.65), koniec=True, wejscie=0.45, wyjscie=0.015, bez_ciszy=True),
              w(U - 0.03, "syn_podmuch", -1, od=0.0, do=0.7, slizg=(1.1, 2.3), wspak=True, koniec=True, gora=0.6, wejscie=0.2, wyjscie=0.012, bez_ciszy=True)]
    # 4. Kopnięcie; rój leci za piłką i zwalnia, bo skrzydła robią się coraz większe
    lista += [noga(9), pf(U, 1, 0.5, cieplo=0.8, nad=True), podmuch(U + 0.01, -3, 1.4, do=0.8, pan=-0.1), roj(U + 0.05, 0, 0.62, (1.5, 1.05), od=0.3, pan=0.0), roj(m["SKLADA"], 1, m["OLBRZYM"] - m["SKLADA"] - 0.05, (1.0, 0.42), od=1.0, cieplo=0.4, wejscie=0.08, wyjscie=0.03)]
    # 5. Olbrzym: wielki wdech, uderzenie żagla i „mrrr” przy oczach
    o = m["OLBRZYM"]
    lista += [wdech(o - 0.025, 1, 0.40)] + zagiel(o, 6, 0.80, nad=True) + [w(o, "br_uderzenie", 3, do=0.7, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.5, nad=True), podmuch(o + 0.01, 0, 0.9)] + mrr(m["OCZY"], 7, bez_ciszy=True)
    lista += [skrzydlo(m["NURKUJE"] + 0.03, -2, tempo=1.7, pan=-0.1), w(K - 0.012, "sonic_przelot", 1, od=0.0, do=0.47, slizg=(0.85, 1.3), koniec=True, cieplo=0.6, gora=0.8, wejscie=0.10, wyjscie=0.012, bez_ciszy=True)]
    # 6. Uderzenie i trzy ciężkie machnięcia
    lista += zagiel(K, 5, 0.92, nad=True) + [w(K, "br_uderzenie", 4, do=0.7, tempo=0.95, cieplo=1.0, gora=1.2, wyjscie=0.5, nad=True), podmuch(K, 0, 1.2, do=0.7)] + mrr(K + 0.15, -1, 0.25, pan=L, nad=False)
    for i, t in enumerate(m["BICIA"]):
        lista += machniecie(t, (5, 4, 5)[i], (1.0, 0.94, 0.88)[i])
    # 7. Rozsypuje się i gaśnie: coraz rzadsze i cichsze trzepotanie, ostatnie już w ciszy…
    a, b = m["SYPIE"], m["ZGASL"]
    lista += [roj(a, -2, b - a - 0.04, (1.35, 0.5), od=0.5, wejscie=0.02, wyjscie=0.30, pan=0.05), podmuch(a, -8, 1.3, slizg=(1.0, 0.45), do=0.55, pan=0.1)] + [pf(a + (b - a) * (i / 8) ** 1.6 * 0.90, -3 - 1.2 * i, 1.2 - 0.06 * i, pan=0.4 * (-1) ** i) for i in range(9)] + [pf(b + 0.06, -9, 0.90, pan=-0.05, bez_ciszy=True)]
    # …cisza. Odzywają się te same świerszcze co na początku…
    lista += [w(b + x, "syn_swierszcz", -10, od=0.0, tempo=m_, pan=p, wyjscie=0.03) for x, m_, p in ((0.17, 1.0, -0.65), (0.29, 0.93, 0.7))]
    # …i znowu ten sam malutki motyw. Dziecko go zna! Dźwięczy pół oddechu, zupełnie sam
    lista += motyw(m["MACH2"])
    # 8. Wraca dwa razy większy: te same nuty jako wielkie dzwony, najniższy huk w tym strzale
    o = m["ODRADZA"]
    lista += zagiel(o, 8, 0.62, 0.5, nad=True) + bum(o, 3, pan=0.0) + [podmuch(o + 0.01, 3, 0.72, nad=True)] + mrr(o + 0.12, 2, 0.45, pan=L)
    for ton, db, pan in ((0.6674, 3, 0.0), (1.0, 0, -0.3), (1.3348, 0, 0.3)):  # pełny akord; pod pęknięciem planszy zostaje z niego tylko cichy cień
        lista += [w(o, "syn_dzwon_motyla", db - ile, od=0.0, do=1.10 * ton, tempo=ton, wejscie=0.0005, wyjscie=0.40, pan=pan, nad=True, bez_ciszy=ile > 5) for ile in (2, 11)] + [dzyn(o, db - 5, ton, pan=pan, do=0.8 * ton, bez_ciszy=False)]
    for t in m["BICIA2"]:
        lista += machniecie(t, 5, 0.80)
    # 9. Wielki zamach
    lista += [wdech(c(10.80), 3, 0.42, pan=-0.1), w(c(10.80), "syn_roj", -5, od=0.0, do=0.6, slizg=(0.5, 1.3), koniec=True, wejscie=0.25, wyjscie=0.012, bez_ciszy=True)]
    if gol:
        return lista + _gol(c, m)
    return lista + _obrona(c, m)


def _gol(c, m):
    KR, G, NG = m["KLASK"], m["SIATKA"], c(11.72)  # NG: napis GOAL! (Czas.NAPIS)
    # klaśnięcie skrzydeł wielkich jak bramka
    lista = zagiel(KR, 8, 0.95, 0.55, nad=True) + [w(KR, "syn_klask", 9, od=0.0, tempo=0.9, gora=0.4, wejscie=0.0005, wyjscie=0.3, nad=True), w(KR, "br_uderzenie", 5, do=1.0, tempo=0.8, cieplo=1.0, gora=1.0, wyjscie=0.5, nad=True), podmuch(KR + 0.01, 2, 1.1, do=0.9, pan=0.15),
                                                    w(G - 0.012, "sonic_przelot", -2, od=0.10, do=0.47, tempo=1.25, koniec=True, gora=0.8, wejscie=0.05, wyjscie=0.012, pan=0.2, bez_ciszy=True)]
    # gol: motyw wielki jak dom, najwyższa nuta razem z napisem GOAL!, i chmura motyli z bramki
    krok = (NG - G) / 2
    lista += [w(G, "siatka", 1, od=0.30, pan=0.25), roj(G, 0, 1.0, (0.9, 1.25), wejscie=0.01, wyjscie=0.55, pan=0.15), w(G, "lapa_uderzenie", 1, od=0.09, do=1.2, cieplo=1.0, gora=0.8, wyjscie=0.7, pan=0.15)]
    for i, m_ in enumerate(MOTYW):
        t = G + krok * i
        lista += dzwon(t, (1, 1, 3)[i], m_, pan=(-0.15, 0.15, 0.0)[i], sala=0.25) + [dzyn(t + 0.01, -4, 2 * m_, pan=0.3 * (-1) ** i)]
    lista += dzwon(NG, -1, 0.6674, sala=0.25) + dzwon(NG + 0.02, -4, 1.0, pan=0.35)  # domyka się w pełny akord
    lista += [pf(G + 0.03 + 0.030 * i, -5 - 0.18 * i, 0.8 + 0.5 * ((7 * i) % 11) / 11, pan=0.65 * np.sin(2.4 * i)) for i in range(26)]
    lista += nuty([G + 0.13 + 0.075 * i for i in range(9)], "syn_dzwoneczek", -9, [2 * x for x in (0.6674, 1.0, 0.8409, 1.3348, 1.0, 1.6818, 1.3348, 1.1225, 1.6818)], -4, 0.1, od=0.0, do=0.4, wyjscie=0.2)  # dzwonki w chmurze
    # olbrzym siada nad bramką i rozkłada skrzydła; kotek ląduje i mruczy: „prrt?”
    lista += zagiel(m["HERB"] + 0.03, 3, 0.74, 0.5, do=0.8) + mrr(m["HERB"] + 0.12, 4, 0.40)
    lista += [w(m["KOT_LADUJE"], "krok", 1, tempo=0.9, pan=-0.2, nad=True), w(m["KOT_LADUJE"] + 0.03, "mruk", 2, od=0.27, do=0.61, tempo=1.35, dol=150, gora=0.3, wejscie=0.01, wyjscie=0.05, pan=-0.2, nad=True)]
    # puszcza oko: mały „ding” w ciszy; złoty siada na nosie
    lista += [dzyn(m["MRUGA"] + 0.03, 6, 1.3348, sala=0.2), dzyn(m["MRUGA"] + 0.03, -3, 2.6696), dzyn(m["NOS"], -1, 2.0, pan=-0.2, do=0.5)]
    lista += [pf(c(x), -6, 1.05, pan=0.3 - 0.5 * i / 9) for i, x in enumerate(machniecia(M["SIATKA"] + 0.45, M["NOS"] - 0.03))]
    lista += [w(m["NOS"] + 0.20, "miau_b", 6, od=0.55, do=1.62, tempo=1.12, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15, nad=True)]
    # olbrzym rozsypuje się na motyle
    a = m["ROZSYPUJE"]
    lista += [roj(a, -3, 0.85, (0.85, 1.4), od=0.8, wejscie=0.12, wyjscie=0.6, pan=0.0)] + [pf(a + 0.02 + 0.055 * i, -4 - 0.5 * i, 1.0 + 0.04 * i, pan=0.6 * np.sin(2.1 * i)) for i in range(12)]
    return lista + [dzyn(a + 0.10 + 0.13 * i, -5 - i, x, do=0.5, pan=0.35 * (-1) ** i) for i, x in enumerate((1.3348, 1.6818, 2.0, 2.6696))]


def _obrona(c, m):
    SM = m["BLAKNIE"]
    # bramkarz zatrzymał: z olbrzyma uchodzi powietrze, a motyle opadają jak liście, coraz wolniej i niżej
    lista = [podmuch(SM + 0.02, 0, 1.0, slizg=(1.0, 0.4), do=0.9, pan=0.1), w(SM + 0.02, "syn_zagiel", -3, od=0.0, slizg=(0.9, 0.45), wyjscie=0.4, pan=0.05), roj(SM + 0.04, -2, 1.25, (1.15, 0.38), od=0.2, cieplo=0.3, wyjscie=0.9, pan=0.05)]
    t, i = SM + 0.12, 0
    while t < m["NA_BRAMKARZU"] + 0.30:
        lista.append(pf(t, -1 - 0.45 * i, 1.15 * 0.955 ** i, pan=0.5 * np.sin(2.2 * i)))
        t += 0.034 * 1.13 ** i
        i += 1
    # złoty siada bramkarzowi na nosie; ten sam motyw, tylko w dół i po mollowemu
    n = m["NA_BRAMKARZU"]
    lista += [dzyn(n + 0.05, -9, 2.0, do=0.4, pan=0.3)] + [dzyn(n + 0.17 + 0.15 * i, -3 - i, x, pan=0.05) for i, x in enumerate(SMUTNY)]
    # ucieka i wraca na łapę; kotek woła go cichym „miau”
    lista += [pf(c(x), -9 - 0.5 * i, 1.0, pan=0.3 - 0.45 * i / 5) for i, x in enumerate(machniecia(M["ZWIEWA"], M["NA_LAPIE"] - 0.05))]
    return lista + [w(c(13.70), "miau_b", 0, od=0.62, do=1.25, tempo=1.45, dol=250, gora=0.3, wejscie=0.02, wyjscie=0.12, pan=-0.2, nad=True), dzyn(m["NA_LAPIE"], -8, 2.0, do=0.5, pan=-0.2)]


STRZELCY = {"skrzydla": skrzydla}
BRAMKARZE = {}
KONIEC_OBRONY = {"skrzydla": 8.75}  # w zwykłym tempie; gra.py sam dodaje to, o ile strzał zwalnia
PRZED_STRZALEM = {"skrzydla": 0}  # ma być cicho
CEL = {"skrzydla_Gol": -18.2, "skrzydla_Obrona": -19.7}  # tak samo wzmocnione, więc zamiana wyniku po TAP nie skacze głośnością
WIELKIE = {  # własne wielkie uderzenia: (chwila gry, ile zostaje z reszty tuż przed nim). Robią miejsce każdemu machnięciu, „mrrr”, drugiemu motywowi i „ding” przy mrugnięciu
    "skrzydla": lambda gol: [(zeg(gol)(M["OLBRZYM"]), 0.05), (zeg(gol)(M["OCZY"]) + 0.14, 0.40), *((zeg(gol)(x), 0.35) for x in M["BICIA"]), (zeg(gol)(M["MACH2"]) - 2 * ODSTEP, 0.0), (zeg(gol)(M["ODRADZA"]), 0.0), (zeg(gol)(M["BICIA2"][0]), 0.5)]
    + ([(zeg(gol)(M["MRUGA"]) + 0.03, 0.22)] if gol else []),
}
