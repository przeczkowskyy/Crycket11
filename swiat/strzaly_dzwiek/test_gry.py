# -*- coding: utf-8 -*-
"""Test dźwięku pojedynków w grze Crycket 11, bez Studio.

    python -B swiat/strzaly_dzwiek/test_gry.py [Dzwiek.luau] [skill …]     # ze skillami: tylko pary, w których któryś z nich jest

1. Prawdziwe Czas.luau, Tempo.luau i plan z Dzwiek.luau liczy luau.exe, dla każdej pary strzał + obrona i obu wyników.
2. Dla każdego źródła (pięć nagrań; bez piątego; bez czwartego; dwa pierwsze; samo pierwsze; poprzednie nagranie KOTKI; dźwięki wbudowane) wycinam z pliku OGG to, co zagra klient, i sprawdzam, czy każda chwila sceny
   ma swój dźwięk, czy okrzyki są całe, czy nie ma dziur i ile torów gra naraz. Kończy się kodem 1, gdy coś nie pasuje (np. po zmianie Tempo.luau bez nowego nagrania).
3. Oba tory muszą być w każdej chwili tam, gdzie scena, także gdy strzał ma dłuższy finał (FINAL) albo zwalnia siłowanie (WOLNO), a tor bramkarza przeskakuje. Taki przeskok ma wypaść w ciszy strzału.
4. Strzał, w którym strzelec krzyczy drugi raz (GLOS_PO w Dzwiek.luau: Red Thread): bramkarz w swoim torze milczy, a jego okrzyk rusza osobno, po kopnięciu i w całości. Każde słowo strzelca ma być słychać przy każdej obronie:
   w paśmie mowy (1–5 kHz) co najmniej o SLYCHAC dB głośniej niż wszystko inne naraz, a oba słowa mają leżeć w ciszy, w której milczą też trybuny.
Pary, które w danym źródle mają ten sam plan (np. dwa strzały bez własnego toru), liczę raz. Chwile, w których najrzadsze strzały celowo milkną, podaje sam plan (CISZE w Dzwiek.luau).
Skill, którego nagrania w danym źródle nie ma, gra kawałek podobnego toru (ZAMIAST w Dzwiek.luau). Skill, który ma scenę, ale nie ma jeszcze toru, jest tylko wypisany.
"""
import json
import pathlib
import re
import subprocess
import sys
import tempfile

import numpy as np

import gra
import gra_nowe
import gra_runda5
import gra_runda7
import miks
from miks import SR

TU = pathlib.Path(__file__).resolve().parent
ZR = TU.parents[1] / "zrodla"
sys.path.insert(0, str(TU.parents[1] / "narzedzia"))
from gdzie_luau import luau  # noqa: E402


def lista(rodzaj):  # wszystkie skille, które mają scenę
    return sorted(p.name for p in (ZR / "pojedynek" / rodzaj).iterdir() if (p / {"Ataki": "StylAtaku.luau", "Obrony": "StylObrony.luau"}[rodzaj]).exists())


ATAKI, OBRONY = lista("Ataki"), lista("Obrony")
SLYCHAC = 8  # dB
ODTWARZACZE, ROZRUCH = {1: 5, 2: 6, 3: 6, 4: 6, 5: 8}, 0.16  # w drugim nagraniu jest ich osiem, ale dwa należą do pętli trybun
TYLKO = [a for a in sys.argv[1:] if not a.endswith(".luau")]
PRZECIW = {"twierdza", "zwykla", "wrota", "dzwiek", "zwykly", "geneza"}  # ze starszymi nagraniami wystarczy sprawdzić pary z tymi przeciwnikami: zapas nie zależy od reszty
ZRODLA = {"tory": 5, "cztery": 4, "trzy": 3, "dwa": 2, "pierwsze": 1}  # źródło → najnowsze wczytane nagranie
WYNIK_GOLA = {**gra_runda5.WYNIK_GOLA, **gra_runda7.WYNIK_GOLA}
KOTKI = TU.parents[1] / "assets" / "audio" / "arkusz" / "kotki_komplet.ogg"
SZTUCZNE = """
local PUSTE = setmetatable({}, { __index = function() return function() return setmetatable({}, { __index = function() return function() end end }) end end })
local game = { GetService = function() return PUSTE end }
local Instance = { new = function() return setmetatable({}, { __index = function() return function() end end }) end }
local TweenInfo, Enum = { new = function() end }, { EasingStyle = {}, EasingDirection = {} }
local task = { delay = function() end }
"""
GLOWNA = """
local function liczba(x)
	if type(x) == "table" then
		local w = {}
		for _, q in x do table.insert(w, string.format("[%.4f,%.4f]", q[1], q[2])) end
		return "[" .. table.concat(w, ",") .. "]"
	end
	return if type(x) == "number" then string.format("%.4f", x) elseif type(x) == "string" then '"' .. x .. '"' else "null"
end
local function spis(l, pola)
	local w = {}
	for _, x in l do
		local q = {}
		for _, p in pola do table.insert(q, '"' .. p .. '":' .. liczba(x[p])) end
		table.insert(w, "{" .. table.concat(q, ",") .. "}")
	end
	return "[" .. table.concat(w, ",") .. "]"
end
for _, a in ATAKI do for _, o in OBRONY do for _, gol in { false, true } do for _, zr in { "tory", "cztery", "trzy", "dwa", "pierwsze", "kotki", "wbudowane" } do
	local C = CZAS(gol, a[2], o[2])
	local T = TEMPO(C)
	local ile = ({ tory = 5, cztery = 4, trzy = 3, dwa = 2, pierwsze = 1 })[zr]
	local k, s, ci = D.plan(a[1], o[1], gol, T, if ile then "tory" else zr, (ile or 0) >= 2, (ile or 0) >= 3, (ile or 0) >= 4, ile == 5)
	local g = T.gra
	print(string.format('{"atak":"%s","obrona":"%s","gol":%s,"zrodlo":"%s","szybko":%s,"KL":%.4f,"U1":%.4f,"KON":%.4f,"ZD":%.4f,"PEK":%.4f,"WYNIK":%.4f,"NAPIS":%.4f,"KONIEC":%.4f,"DOGRYWKA":%.4f,"PRZESKOK":%.4f,"cisza":%s,"k":%s,"s":%s}', a[1], o[1], tostring(gol), zr,
		tostring(T.SZYBKO), g(C.KL), T.LOT[1], T.LOT[2], g(C.ZD), g(C.PEK), T.BRAMKA, T.NAPIS, T.KONIEC, g(12.85), g(10.92), liczba(ci or {}), spis(k, { "od", "do_", "z", "nazwa", "sila", "wej", "wyj", "plik", "sily" }), spis(s, { "g", "co", "sila" })))
end end end end
"""


def czyt(*p):
    return ZR.joinpath(*p).read_text(encoding="utf-8")


def plany(dzwiek):
    kl = czyt("pojedynek", "Wspolne", "Klocki.luau")
    kl = kl[kl.index("local function klucze("):]
    kl = kl[:kl.index("\nend\n") + 5]

    def styl(rodzaj, lista, plik):
        return "{ %s }" % ", ".join('{ "%s", %s }' % (i, gra.styl_luau(ZR / "pojedynek" / rodzaj / i / plik)) for i in lista)
    kod = (SZTUCZNE + kl + "\nlocal KLOCKI = { klucze = klucze }\nlocal function CZAS(gol, pa, po)\nlocal script = { Parent = { Name = if gol then 'Gol' else 'Obrona', StylAtaku = pa, StylObrony = po } }\n"
           "local function require(x) return x end\n" + czyt("pojedynek", "Wspolne", "Czas.luau") + "\nend\nlocal function TEMPO(C)\nlocal script = { Parent = { Klocki = KLOCKI, Czas = C } }\nlocal function require(x) return x end\n"
           + czyt("pojedynek", "Wspolne", "Tempo.luau") + "\nend\nlocal D = (function()\n" + pathlib.Path(dzwiek).read_text(encoding="utf-8") + "\nend)()\n"
           + f"local ATAKI = {styl('Ataki', ATAKI, 'StylAtaku.luau')}\nlocal OBRONY = {styl('Obrony', OBRONY, 'StylObrony.luau')}\n" + GLOWNA)
    with tempfile.TemporaryDirectory() as d:
        p = pathlib.Path(d) / "plan.luau"
        p.write_text(kod, encoding="utf-8", newline="\n")
        r = subprocess.run([luau(), str(p)], capture_output=True, text=True, encoding="utf-8")
    if r.returncode or r.stderr.strip():
        sys.exit("luau: " + (r.stderr or r.stdout)[-1500:])
    return [json.loads(x) for x in r.stdout.splitlines()]


class Nagranie:
    """całe nagranie w pamięci jako 16 bitów (pięć naraz to ok. 350 MB zamiast 1,4 GB); na ułamki zamienia się dopiero wycięty kawałek"""

    def __init__(self, x):
        self.x = x

    def __len__(self):
        return len(self.x)

    def __getitem__(self, ile):
        return self.x[ile] / 32768


def nagranie(sciezka):
    b = subprocess.run(["ffmpeg", "-v", "error", "-i", str(sciezka), "-f", "s16le", "-ar", str(SR), "-ac", "2", "-"], capture_output=True, check=True).stdout
    return Nagranie(np.frombuffer(b, "<i2").reshape(-1, 2))


def granice(x):
    """(początek, koniec) głosu w sekundach"""
    e = miks.obwiednia(x.mean(1), 0.02)
    i = np.flatnonzero(e > 0.08 * e.max())
    return i[0] / SR, i[-1] / SR


def okrzyki():
    """tor → lista (początek, koniec) okrzyków, liczona z samych głosów. Zwykle jest jeden, także gdy składa się z dwóch słów; w strzałach z GLOS_PO każde słowo to osobny okrzyk"""
    out = {}
    for n, (zdarzenia, wielkie, _, _) in gra.tory().items():
        gl = [z for z in zdarzenia or [] if z[3].get("glos")]
        for czesc in [[z] for z in sorted(gl, key=lambda z: z[0])] if n.split("_")[0] in gra.glos_po() else [gl] if gl else []:
            out.setdefault(n, []).append(granice(miks.suma(14.0, czesc, wielkie)))
    return out


def same_slowa(n, tor):
    """sam głos strzelca z jego toru, tak głośny jak w nagraniu `tor` (mono). Miarą jest drugi okrzyk, bo pod nim nic innego nie gra"""
    lista, wielkie, _, _ = gra.tory()[n]
    gl = sorted((z for z in lista if z[3].get("glos")), key=lambda z: z[0])
    x, wzor = miks.suma(14.0, gl, wielkie).mean(1)[: len(tor)], miks.suma(14.0, gl[-1:], wielkie).mean(1)[: len(tor)]
    return x * (tor.mean(1) @ wzor) / (wzor @ wzor)


def slychac(slowo, reszta, a, b):
    """o ile dB w paśmie mowy słowo jest głośniejsze od reszty, licząc te chwile między a i b, w których naprawdę brzmi"""
    x, y = (miks.filtr(miks.filtr(q[int((a - 0.05) * SR): int((b + 0.05) * SR)], "highpass", 1000), "lowpass", 5000) for q in (slowo, reszta))
    e = miks.obwiednia(x, 0.02)
    brzmi = e > 0.25 * e.max()
    return float(10 * np.log10((x[brzmi] ** 2).mean() / ((y[brzmi] ** 2).mean() + 1e-12)))


def main():
    dzwiek = pathlib.Path(next((a for a in sys.argv[1:] if a.endswith(".luau")), ZR / "klient" / "Dzwiek.luau"))
    pliki, glosy, bledy, naraz_max, najgorsze = {**{n: nagranie(p) for n, (p, _) in gra.PLIKI.items()}, None: nagranie(KOTKI)}, okrzyki(), [], {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, None: 0}, {}
    spisy = {n: json.loads(s.read_text(encoding="utf-8")) for n, (_, s) in gra.PLIKI.items()}
    for n, tabela in ((1, "TORY"), (2, "TORY2"), (3, "TORY3"), (4, "TORY4"), (5, "TORY5")):  # tabela w kliencie musi zgadzać się z nagraniem
        kod = re.search(rf"(?m)^local {tabela} = {{[^\n]*\n(.*?)^}}", dzwiek.read_text(encoding="utf-8"), re.S).group(1)
        if {a: [float(b), float(c)] for a, b, c in re.findall(r"(\w+) = {{? ([\d.]+), ([\d.]+) }", kod)} != spisy[n]["tory"]:
            bledy.append(f"tabela {tabela} w {dzwiek.name} nie zgadza się ze spisem {gra.PLIKI[n][1].name}: puść gra.py")
        for a, (od, dl) in spisy[n]["tory"].items():
            if (od + dl) * SR > len(pliki[n]):
                bledy.append(f"tor {a} wychodzi poza plik {gra.PLIKI[n][0].name}")
    for n, s in spisy.items():
        for k, w in gra.CHWILE.items():
            if abs(s["chwile_gry"][k] - w) > 0.02:
                bledy.append(f"{gra.PLIKI[n][0].name} ma {k} w {s['chwile_gry'][k]:.2f} s, a Tempo.luau w {w:.2f} s: puść gra.py i wgraj nowy plik")
    for n, (od, dl) in spisy[5]["tory"].items():  # osobne okrzyki bramkarzy, prosto z nagrania
        if n.startswith("gl_"):
            glosy[n] = [granice(pliki[5][int(od * SR): int((od + dl) * SR)])]
    slowa_strzelca = {}
    for n in glosy:
        if n.split("_")[0] in gra.glos_po():
            od, dl = spisy[gra.plik(n)]["tory"][n]
            slowa_strzelca[n] = same_slowa(n, pliki[gra.plik(n)][int(od * SR): int((od + dl) * SR)])
    czytelne = []  # (dB, strzał, obrona, wynik, które słowo)
    stale = {}
    for n in ("DOGRYWKA", "PEKA", "PRZESKOK"):
        m = re.search(rf"local {n}, {n}_NAGR = ([\d.]+), ([\d.]+)", dzwiek.read_text(encoding="utf-8"))
        stale[n] = gra.g(float(m.group(1)))
        if abs(stale[n] - float(m.group(2))) > 0.01:
            bledy.append(f"{n}_NAGR w {dzwiek.name} ma być {stale[n]:.3f}")

    def kawalki(p, n):  # kawałki toru skilla n: (od, do, sekunda toru na początku kawałka, nagranie, głośność w chwili gry)
        nazwa = f"{n}_{'Gol' if p['gol'] else 'Obrona'}"
        return [(k["od"], k["do_"], k["z"] - spisy[k["plik"]]["tory"][nazwa][0], k["plik"], lambda g, s=k["sily"] or []: ([1] + [ile for od, ile in s if g >= od])[-1]) for k in p["k"] if k["nazwa"] == nazwa]
    znane = {n.rsplit("_", 1)[0] for s in spisy.values() for n in s["tory"]} | {"zwykly"}
    bez_toru = [n for n in ATAKI + OBRONY if n not in znane]
    wszystkie = [p for p in plany(dzwiek) if (not TYLKO or {p["atak"], p["obrona"]} & set(TYLKO)) and (p["zrodlo"] not in ("cztery", "trzy", "dwa", "pierwsze") or {p["atak"], p["obrona"]} & PRZECIW and max([gra.plik(n + "_Gol") for n in (p["atak"], p["obrona"]) if n in znane and n != "zwykly"], default=0) > ZRODLA[p["zrodlo"]])]
    byly = set()
    for p in wszystkie:
        w_nagraniu = lambda n: n in znane and n != "zwykly" and min(gra.pliki_toru(n + "_Gol")) <= ZRODLA.get(p["zrodlo"], 0)
        klucz = json.dumps([p["zrodlo"], p["gol"], p["atak"] == "zwykly", p["obrona"] == "zwykla", w_nagraniu(p["atak"]), w_nagraniu(p["obrona"]) and p["obrona"], p["KONIEC"], p["k"], p["s"]])
        if klucz in byly:
            continue
        byly.add(klucz)
        kto = f"{p['atak']}/{p['obrona']}/{'gol' if p['gol'] else 'obrona'}{'' if p['zrodlo'] == 'tory' else ' (' + p['zrodlo'] + ')'}"
        ma = {n: w_nagraniu(n) for n in (p["atak"], p["obrona"])}
        tory = p["zrodlo"] == "tory" and not {p["atak"], p["obrona"]} & set(bez_toru)
        zle = lambda co: bledy.append(f"{kto}: {co}")
        # odtwarzacz jest zajęty od zaplanowania startu do końca ściszania
        for plik in (1, 2, 3, 4, 5, None):
            k1 = [x for x in p["k"] if x["plik"] == plik]
            naraz = max([sum(1 for x in k1 if x["od"] <= y["od"] < x["do_"] + (x["wyj"] or 0) + ROZRUCH + 0.05) for y in k1] or [0])
            naraz_max[plik] = max(naraz_max[plik], naraz)
            if naraz * (2 if plik else 1) > ODTWARZACZE[plik or 1]:
                zle(f"{naraz} naraz, a odtwarzaczy {ODTWARZACZE[plik or 1]}")
        for n in [n for n in (p["atak"], p["obrona"]) if n != "zwykly"] if not p["szybko"] and tory else []:
            czesci = kawalki(p, n)
            chwile = {"KL": p["KL"], "U1": p["U1"], "KON": p["KON"], "ZD": p["ZD"], "PEK": p["PEK"], "U2" if p["gol"] else "LAP": p["WYNIK"], "NAPIS_GOL" if p["gol"] else "NAPIS_OBRONA": p["NAPIS"]}
            if n == p["obrona"] and p["gol"]:
                chwile["DOGRYWKA"] = p["DOGRYWKA"]  # jego końcówka czeka na dłuższy finał strzału
            for k, w in chwile.items():
                tu = [(z + w - od, plik) for od, do, z, plik, _ in czesci if od <= w < do]
                if not tu:
                    if n == p["obrona"] or w < czesci[-1][1]:  # najstarsze strzały po obronie kończą się wcześniej
                        zle(f"tor {n} milczy w chwili {k}, {w:.2f} s")
                    continue
                sek, plik = tu[-1]
                ma_byc = stale[k] if k in stale else spisy[plik].get("chwile_wolno", {}).get(n, spisy[plik]["chwile_gry"])[k]  # strzał z WOLNO jest nagrany swoim zegarem
                if abs(sek - ma_byc) > 0.02:
                    zle(f"scena ma {k} w {w:.2f} s, a tor {n} jest wtedy w {sek:.2f} s zamiast {ma_byc:.2f} s: puść gra.py i wgraj nowy plik")
            if n == p["obrona"] and p["PRZESKOK"] > stale["PRZESKOK"] + 0.03 and p["atak"] != "zwykly":
                skoki = [(a, b) for a, b in zip(czesci, czesci[1:]) if b[0] < p["PRZESKOK"]]  # zwykle jeden; dwa, gdy scena zwalnia i przed pęknięciem planszy, i po nim
                for a, b in skoki or [(czesci[0], czesci[0])]:
                    if max(a[4](a[1]), b[4](b[0])) > 0.1:
                        zle(f"tor {n} przeskakuje w {a[1]:.2f}–{b[0]:.2f} s poza ciszą strzału: {p['atak']} zwalnia (WOLNO), więc potrzebuje w tym miejscu wpisu w CISZE")
        # to, co usłyszy gracz: tory z pliku + chwile stuków
        x = np.zeros((int((p["KONIEC"] + 1) * SR), 2))
        slowa = []  # (od, do, czyj to okrzyk): wszystkie, które słychać
        for k in p["k"]:
            if k["do_"] - k["od"] < (0.3 if k["plik"] else 0.1):
                zle(f"kawałek {k['nazwa'] or ''} {k['od']:.2f}–{k['do_']:.2f} za krótki")
            a, n = int(k["od"] * SR), int((k["do_"] - k["od"]) * SR)
            if k["wyj"] or k["wej"]:  # kawałek z KOTKI albo rozcięty tor bramkarza: narasta i cichnie
                n += int((k["wyj"] or 0) * SR)
                g = np.arange(n) / SR
                glosnosc = (k["sila"] or 1) * np.minimum(np.minimum(g / (k["wej"] or 1e-3), 1), np.clip((n / SR - g) / (k["wyj"] or 1e-3), 0, 1))
            kawalek = pliki[k["plik"]][int(k["z"] * SR): int(k["z"] * SR) + n]
            if k["wyj"] or k["wej"]:
                kawalek = kawalek * glosnosc[:len(kawalek), None]
            kawalek = kawalek[:len(x) - a]
            if k["sily"]:  # od tych chwil głośniej albo ciszej, przejście 0,08 s
                punkty = [(0, 1)] + [q for (od, ile), przed in zip(k["sily"], [1] + [i for _, i in k["sily"]]) for q in ((od, przed), (od + 0.08, ile))]
                kawalek = kawalek * np.interp(np.arange(len(kawalek)) / SR + k["od"], *zip(*punkty))[:, None]
            x[a: a + len(kawalek)] += kawalek
            for s1, s2 in glosy.get(k["nazwa"], []):
                skad = k["z"] - spisy[k["plik"]]["tory"][k["nazwa"]][0]  # od tej sekundy toru gra ten kawałek
                if s2 <= skad:  # zaczyna się już po okrzyku
                    continue
                s1, s2 = k["od"] + s1 - skad, k["od"] + s2 - skad
                ile = np.interp(np.arange(s1, s2, 0.02), *zip(*punkty)) if k["sily"] else np.ones(1)
                if ile.max() < 0.02:  # ściszony do zera: tu krzyczy strzelec
                    continue
                if s1 < 0.16 or skad > 0.01 or s2 > k["do_"]:
                    zle(f"okrzyk {k['nazwa']} {s1:.2f}–{s2:.2f} ucięty")
                if ile.min() < 0.5 * ile.max():
                    zle(f"okrzyk {k['nazwa']} {s1:.2f}–{s2:.2f} ścisza się w trakcie")
                if s1 < p["U1"] < s2 - 0.02:
                    zle(f"okrzyk {k['nazwa']} wchodzi na kopnięcie")
                slowa.append((s1, s2, k["nazwa"].removeprefix("gl_").split("_")[0]))
        slowa.sort()
        if any(a[1] > b[0] for a, b in zip(slowa, slowa[1:])):
            zle("okrzyki nachodzą na siebie")
        if not p["szybko"] and tory:
            chce, wola = {p["atak"], p["obrona"]} - {"zwykly", "zwykla"}, {q[2] for q in slowa}
            if wola != chce:
                zle(f"woła {', '.join(sorted(wola)) or 'nikt'}, a powinno {', '.join(sorted(chce)) or 'nikt'}")
        if tory and p["atak"] in gra.glos_po():
            tor = next(k for k in p["k"] if k["nazwa"] in slowa_strzelca)
            slowo = np.zeros(len(x))
            q = slowa_strzelca[tor["nazwa"]][: len(x)]
            slowo[: len(q)] = q
            if tor["sily"]:
                punkty = [(0, 1)] + [q for (od, ile), przed in zip(tor["sily"], [1] + [i for _, i in tor["sily"]]) for q in ((od, przed), (od + 0.08, ile))]
                slowo *= np.interp(np.arange(len(x)) / SR, *zip(*punkty))
            for nr, (a, b, kto_) in enumerate([q for q in slowa if q[2] == p["atak"]], 1):
                db = slychac(slowo, x.mean(1) - slowo, a, b)
                czytelne.append((db, p["atak"], p["obrona"], "gol" if p["gol"] else "obrona", nr))
                if db < SLYCHAC:
                    zle(f"{nr}. okrzyk {kto_} ({a:.2f}–{b:.2f}) ginie: w paśmie mowy {db:+.1f} dB od reszty, a ma być co najmniej +{SLYCHAC}")
                if not any(od <= a + 0.05 and b <= do + 0.02 for od, do in p["cisza"]):
                    zle(f"{nr}. okrzyk {kto_} ({a:.2f}–{b:.2f}) wychodzi poza ciszę, więc wchodzą na niego trybuny")
        y = miks.filtr(x.mean(1), "highpass", 200)
        wynik = {**gra_nowe.WYNIK, **gra_runda5.WYNIK, **gra_runda7.WYNIK}.get(p["obrona"]) if ma[p["obrona"]] and not p["gol"] and not p["szybko"] else None  # ta obrona rozstrzyga wcześniej niż złapaniem piłki
        if wynik:  # to sekunda jego toru, a tor może przeskoczyć
            wynik = [od + wynik - z for od, do, z, _, _ in kawalki(p, p["obrona"]) if z <= wynik < z + do - od][-1]
        if p["gol"] and ma[p["atak"]] and p["atak"] in WYNIK_GOLA:
            wynik = p["NAPIS"] = WYNIK_GOLA[p["atak"]]  # jedno wielkie uderzenie razem z napisem
        chwile = {"kopnięcie": p["U1"], "uderzenie": p["KON"], "wynik": wynik or p["WYNIK"], "napis": p["NAPIS"]}
        if not p["szybko"]:
            chwile["pęknięcie planszy"] = p["PEK"]
            if ma[p["obrona"]] or p["zrodlo"] == "kotki":
                chwile["zderzenie plansz"] = p["ZD"]
        rms = lambda a, b: 20 * np.log10(np.sqrt((y[int(max(0, a) * SR): int(b * SR)] ** 2).mean()) + 1e-6)
        for n, t in chwile.items():
            if any(abs(s["g"] - t) < 0.06 for s in p["s"]) or (n == "uderzenie" and p["szybko"] and p["gol"]):  # przy golu piłka mija rękawice
                continue
            skok = rms(t - 0.01, t + 0.11) - rms(t - 0.09, t - 0.02)
            if tory:
                najgorsze[n, p["atak"], p["obrona"], p["gol"]] = float(skok)
            if skok < (3 if tory else 0) or rms(t - 0.01, t + 0.11) < -32:
                zle(f"{n} w {t:.2f} s ledwo słychać (skok {skok:+.1f} dB)")
        if not p["szybko"] and tory:  # cisza: nic głośniejszego niż −45 dB
            e = 20 * np.log10(miks.obwiednia(y, 0.03) + 1e-6)[int(0.25 * SR): int((p["NAPIS"] + 0.6) * SR)]
            cicho, dl, naj, gdzie = e < -45, 0, 0, 0
            for a, b in p["cisza"]:  # tu ma być cicho
                cicho[int(max(0, a - 0.35) * SR): int(max(0, b - 0.2) * SR)] = False
            for i in range(0, len(cicho), 48):
                dl = dl + 1 if cicho[i] else 0
                if dl > naj:
                    naj, gdzie = dl, i / SR + 0.25
            if naj > 200 and p["atak"] != "zwykly":
                zle(f"cisza {naj / 1000:.2f} s do {gdzie:.2f} s")
            if p["atak"] != "zwykly" and not any(a < p["U1"] + 0.5 < b for a, b in p["cisza"]) and rms(p["U1"] + 0.2, p["KON"] - 0.1) < -30:
                zle("lotu nie słychać")
    print(f"par z wynikiem: {len(wszystkie)} (siedem źródeł, różnych planów {len(byly)}), w tym z kompletem torów {sum(p['zrodlo'] == 'tory' for p in wszystkie)}; naraz najwyżej: pierwsze nagranie {naraz_max[1]}, drugie {naraz_max[2]}, trzecie {naraz_max[3]}, czwarte {naraz_max[4]}, piąte {naraz_max[5]}, KOTKI {naraz_max[None]}")
    if bez_toru:
        print("BEZ WŁASNEGO TORU (grają dźwięki wbudowane):", ", ".join(bez_toru))
    for n in ("kopnięcie", "uderzenie", "zderzenie plansz", "pęknięcie planszy", "wynik", "napis"):
        w = sorted((v, k) for k, v in najgorsze.items() if k[0] == n)
        if w:
            print(f"  {n:18} skok głośności od {w[0][0]:+.1f} dB ({w[0][1][1]}/{w[0][1][2]}) do {w[-1][0]:+.1f} dB")
    for n in dict.fromkeys(q[1] for q in czytelne):  # strzał, który krzyczy drugi raz: jak bardzo każde słowo wybija się nad resztę
        for nr in sorted({q[4] for q in czytelne if q[1] == n}):
            w = sorted(q for q in czytelne if q[1] == n and q[4] == nr)
            print(f"  {n}, {nr}. okrzyk: nad resztą w paśmie mowy od {w[0][0]:+.1f} dB ({w[0][2]}, {w[0][3]}) do {w[-1][0]:+.1f} dB, sprawdzone w {len(w)} parach z wynikiem")
    print("okrzyki: " + ", ".join(f"{n.removesuffix('_Obrona')} " + " i ".join(f"{a:.2f}–{b:.2f}" for a, b in q) for n, q in glosy.items() if n.endswith("_Obrona") or n.startswith("gl_")))
    print("\n".join(bledy) if bledy else "WSZYSTKO DOBRZE")
    sys.exit(bool(bledy))


if __name__ == "__main__":
    main()
