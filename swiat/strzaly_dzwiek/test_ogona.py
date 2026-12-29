# -*- coding: utf-8 -*-
"""Czy w pojedynku słychać kawałek cudzego nagrania? Bez Studio.

    python -B swiat/strzaly_dzwiek/test_ogona.py [Dzwiek.luau] [5] [4] [3] [2] [1]     # liczby: ile najstarszych nagrań jest wczytanych (domyślnie po kolei wszystkie pięć przypadków)

Wszystkie tory leżą w pięciu plikach, 0,4 s jeden za drugim. Test gra każdą parę strzał + obrona prawdziwym Dzwiek.luau na udawanych odtwarzaczach
(60 klatek na sekundę, udawany zegar) i co klatkę patrzy, które miejsce pliku słychać. Słychać wolno tylko tory tej pary (a gdy ich nagrania nie ma, podobny skill z ZAMIAST; przy strzale z GLOS_PO także osobny okrzyk jej bramkarza) i trybuny.
Paweł 25.12.2026: przy Cardboard Titan było słychać okrzyk „Zero Hour”, bo tor Inkborn Dragon po swoim końcu grał dalej.
Potem to samo bez piątego, bez dwóch, bez trzech i bez czterech nowszych nagrań (tak jest w grze, dopóki nie są wgrane): nie może grać nic z nich ani nic paść.
Na koniec krótkie dźwięki: każda nazwa z kapsuły, notatnika, TAP, trybun i popisów w zagrodzie coś gra (popisy cudzej zagrody ledwo słychać); otwarcie kapsuły brzmi tak samo dla każdej klasy; pętle trybun grają bez dziur; mrok je ucisza;
„cisza” w notatniku gasi wszystko tuż przed wybuchem, także w scenie najlepszego skilla;
sceny kul za Robux (Royal Orb) grają w całości z piątego nagrania, „kk_cisza”, SKIP i „kk_stop” ucinają to, co mają uciąć, a do trzeciego uderzenia serca nic nie zdradza klasy. Chwile z NotatnikOtwarcia i NotatnikNajlepsze, które jeszcze nic nie grają, są tylko wypisane.
"""
import os
import pathlib
import re
import subprocess
import sys
import tempfile

TU = pathlib.Path(__file__).resolve().parent
ZR = TU.parents[1] / "zrodla"
DRUGIE, TRZECIE, CZWARTE, PIATE = "rbxassetid://drugie", "rbxassetid://trzecie", "rbxassetid://czwarte", "rbxassetid://piate"  # udawane numery nowszych nagrań
ATAKI, OBRONY = (sorted(p.parent.name for p in (ZR / "pojedynek" / r).glob("*/" + s)) for r, s in (("Ataki", "StylAtaku.luau"), ("Obrony", "StylObrony.luau")))
sys.path[:0] = [str(TU), str(TU.parents[1] / "narzedzia")]
import gra  # noqa: E402
from gdzie_luau import luau  # noqa: E402

sys.stdout.reconfigure(encoding="utf-8")
SWIAT = """
local ZEGAR, CZEKA, GRACZE = 0, {}, {}
local ZAPIS = nil -- function(co, odtwarzacz, …): test i odsluch.py słuchają tu, co i kiedy rusza
local os = { clock = function() return ZEGAR end }
local task = { delay = function(za, f, ...) table.insert(CZEKA, { ZEGAR + za, f, { ... } }) end }
local TweenInfo = { new = function(czas, _, _, _, _, za) return { czas = czas, za = za or 0 } end }
local Enum = { EasingStyle = {}, EasingDirection = {} }
local function odtwarzacz()
	local d = { Volume = 0, PlaybackSpeed = 1, IsReady = true, od = nil, poz = 0 }
	local x = {}
	local function miejsce() return if d.od and ZEGAR > d.od then d.poz + (ZEGAR - d.od) * d.PlaybackSpeed else d.poz end
	return setmetatable(x, {
		__index = function(_, k)
			if k == "TimePosition" then return miejsce() elseif k == "IsPlaying" then return d.od ~= nil end
			if k == "Play" then return function(_, kiedy)
				d.od = kiedy or ZEGAR
				if ZAPIS then ZAPIS("G", x, d.od, d.poz, d.PlaybackSpeed, d.Volume, d.Asset) end
			end end
			if k == "Stop" then return function()
				d.poz, d.od = miejsce(), nil
				if ZAPIS then ZAPIS("K", x, ZEGAR) end
			end end
			return d[k]
		end,
		__newindex = function(_, k, w)
			if k == "TimePosition" then d.poz = w if d.od then d.od = math.max(d.od, ZEGAR) end else d[k] = w end
			if ZAPIS and k == "Volume" then ZAPIS("V", x, ZEGAR, w) end
		end,
	})
end
local Instance = { new = function(klasa)
	if klasa ~= "AudioPlayer" then return {} end
	local x = odtwarzacz()
	table.insert(GRACZE, x)
	return x
end }
local ruchy = {}
local USLUGI = {
	SoundService = { GetMixerTime = function() return ZEGAR end },
	TweenService = { Create = function(_, x, info, cel)
		local r = { x = x, cel = cel.Volume, info = info }
		return { Play = function() r.od, r.z = ZEGAR + info.za, x.Volume ruchy[x] = r end, Cancel = function() if ruchy[x] == r then ruchy[x] = nil end end }
	end },
}
local game = { GetService = function(_, n) return USLUGI[n] end }
local PUNKT = { __sub = function(a, b) return { Magnitude = math.abs(a.x - b.x) } end }
local function punkt(x) return setmetatable({ x = x }, PUNKT) end -- miejsce w świecie: tylko odległość od kamery
local workspace = { CurrentCamera = { CFrame = { Position = punkt(0) } } }
local function klatka(dt)
	ZEGAR += dt
	for x, r in ruchy do
		if ZEGAR < r.od then continue end
		local u = math.min(1, (ZEGAR - r.od) / r.info.czas)
		x.Volume = r.z + (r.cel - r.z) * u
		if u >= 1 then ruchy[x] = nil end
	end
	local teraz = CZEKA
	CZEKA = {}
	for _, c in teraz do if c[1] <= ZEGAR then c[2](table.unpack(c[3])) else table.insert(CZEKA, c) end end
end
"""
GLOWNA = """
local pary, zle = 0, 0
local function JEST(n) return D.TORY[n] or MA2 and D.TORY2[n] or MA3 and D.TORY3[n] or MA4 and D.TORY4[n] or MA5 and D.TORY5[n] end
for _, a in ATAKI do for _, o in OBRONY do for _, gol in { false, true } do
	local T = TEMPO(CZAS(gol, a[2], o[2]))
	if T.SZYBKO or (not MA5 and JEST(a[1] .. "_Gol") and JEST(o[1] .. "_Gol")) then continue end -- z niepełnym kompletem tylko pary, którym czegoś brakuje
	pary += 1
	local wynik = if gol then "_Gol" else "_Obrona"
	local wolno = { miau = true, miau_br = true }
	for _, n in { a[1], o[1] } do wolno[(if JEST(n .. wynik) then n else D.ZAMIAST[n] or n) .. wynik] = true end
	if D.GLOS_PO[a[1]] and JEST(a[1] .. wynik) and JEST("gl_" .. o[1]) then wolno["gl_" .. o[1]] = true end -- okrzyk bramkarza osobno, po kopnięciu
	local obce, slyszane = {}, {}
	local function sluchaj(g)
		for _, x in GRACZE do
			local tory = if x.Asset == NAGR then D.TORY elseif x.Asset == NAGR2 then D.TORY2 elseif x.Asset == NAGR3 then D.TORY3 elseif x.Asset == NAGR4 then D.TORY4 elseif x.Asset == NAGR5 then D.TORY5 else nil
			if not tory or not x.IsPlaying or x.Volume < 0.02 then continue end
			for n, t in tory do
				if x.TimePosition > t[1] + 0.02 and x.TimePosition < t[1] + t[2] then
					slyszane[n] = true
					if MA4 and D.TORY4[n] and tory ~= D.TORY4 and tory ~= D.TORY5 or MA5 and D.TORY5[n] and tory ~= D.TORY5 then obce[n .. " (stara wersja)"] = g end
					if not wolno[n] and n:sub(1, 8) ~= "trybuny_" then obce[n] = obce[n] or g end
				end
			end
		end
	end
	D.przygotuj(a[1], o[1], gol, T, 0.7)
	for _ = 1, 42 do klatka(1 / 60) sluchaj(-1) end
	local g = 0
	local krzyk = { { T.LOT[1] - 0.5, "cisza" }, { T.NAPIS, if gol then "gol" else "jek" }, { T.NAPIS + 1, "impuls" } } -- trybuny tak, jak woła je gra
	while g < T.KONIEC do
		D.graj(g)
		D.doping(if krzyk[1] and #krzyk == 2 then 0.8 else 0.4, 1 / 60)
		if krzyk[1] and g >= krzyk[1][1] then D.trybuny(krzyk[1][2], 1) table.remove(krzyk, 1) end
		klatka(1 / 60)
		g += 1 / 60
		sluchaj(g)
	end
	D.doping(nil)
	D.cisza()
	for _ = 1, 60 do klatka(1 / 60) g += 1 / 60 sluchaj(g) end
	for n in wolno do if n:sub(1, 4) ~= "miau" and JEST(n) and not slyszane[n] then zle += 1 print("ŹLE", a[1], o[1], wynik, "nie słychać toru " .. n) end end
	if MA2 ~= (slyszane.trybuny_tlo == true) or MA2 ~= (slyszane[if gol then "trybuny_gol" else "trybuny_jek"] == true) then zle += 1 print("ŹLE", a[1], o[1], wynik, "trybuny") end
	for n, kiedy in obce do zle += 1 print("ŹLE", a[1], o[1], wynik, string.format("w %.2f s słychać cudzy tor %s", kiedy, n)) end
end end end
for _ = 1, 120 do klatka(1 / 60) end

-- krótkie dźwięki: każda nazwa coś gra, dla każdej klasy
local log = {}
local skad, przeciek = {}, {} -- odtwarzacz → skąd ruszył; krótki dźwięk, który dobiegł do następnego w pliku
local TABELE = { [NAGR2] = D.TORY2, [NAGR3] = D.TORY3, [NAGR4] = D.TORY4, [NAGR5] = D.TORY5 }
ZAPIS = function(co, x, od, poz, szyb, sila, numer)
	if co ~= "G" then return end
	skad[x] = poz
	table.insert(log, string.format("%s %.3f %.3f %.3f %.3f", tostring(numer), od - ZEGAR, poz, szyb, sila))
end
local function krok(...)
	klatka(1 / 60)
	for x, p in skad do
		local g = x.TimePosition
		for n, t in if x.IsPlaying and x.Volume > 0.06 and TABELE[x.Asset] then TABELE[x.Asset] else {} do
			if t[1] > p + 0.01 and g > t[1] and g < t[1] + t[2] then przeciek[n] = table.concat({ ... }, " ") end
		end
	end
end
local function slad(f, ...)
	table.clear(log)
	f(...)
	for _ = 1, 3 do krok(...) end -- jeden dźwięk rusza chwilę później niż zdarzenie
	local s = table.concat(log, "; ")
	for _ = 1, 270 do krok(...) end -- wszystko wybrzmiewa i odtwarzacze się zwalniają
	return s
end
local function sprawdz(tak, opis) if not tak then zle += 1 print("ŹLE", opis) end end
for _, q in NAZWY do
	for k = 1, 8 do sprawdz(#slad(D[q[1]], q[2], if q[2] == "popis" then q[3] else k, 1) > 0 or q[2] == "zarowki" or (q[1] == "notatnik" and q[2] == "cisza") or (q[2] == "awans" and k == 1), q[1] .. " " .. q[2] .. " " .. (q[3] or k) .. ": nic nie gra") end
end
local cicho = {}
for _, n in PRZYSZLE do if n ~= "zamiera" and #slad(D.notatnik, n, 1, 1) == 0 then table.insert(cicho, n) end end
for i = 1, 6 do slad(D.notatnik, "zapadka", 1, i) end
for u = 0, 1, 0.25 do slad(D.tap, "stuk", u) end
-- krótkie dźwięki czwartego nagrania: grają z niego, a gdy go nie ma, zapas
for n in D.TORY4 do
	local co, gest = n:match("^(%l+)_([%w_]+)$")
	local s = if co == "nb" or co == "o" then slad(D.notatnik, if gest == "niuch" then "wacha" else gest, 8, 1) elseif co == "tap" then slad(D.tap, gest, 0.5) elseif co == "g" or co == "a" then slad(D.kapsula, "popis", gest) elseif n == "da_druty" then slad(D.sekretny, "dama", "druty", { Position = punkt(10) }) elseif co == "dw" or co == "da" then slad(D.kapsula, "popis", n) elseif co == "naj" then slad(D.notatnik, n, 8, 1) else nil
	if s then sprawdz((s:find(NAGR4, 1, true) ~= nil) == MA4 and #s > 0, n .. ": " .. (if MA4 then "nie gra z czwartego nagrania" else "zapas milczy albo woła czwarte nagranie")) end
end
-- krótkie dźwięki piątego: tak samo. Te tylko z zagrody: { zwierzak, chwila }
local W_ZAGRODZIE = {
	bo_lapie = { "jedynka", "lap" }, bo_kreci = { "jedynka", "kreci" }, bo_peka = { "jedynka", "pyk" }, bo_lzy = { "jedynka", "lzy" }, bo_ociera = { "jedynka", "ociera" },
	ni_puf = { "dziewiatka", "puf" }, ni_tok = { "dziewiatka", "podanie" }, ni_siatka = { "dziewiatka", "siatka" }, ni_klik = { "dziewiatka", "klik" }, ni_ogony = { "dziewiatka", "ogony" },
}
for n in D.TORY5 do
	local co, z = n:sub(1, 3), W_ZAGRODZIE[n]
	local s = if z then slad(D.sekretny, z[1], z[2], { Position = punkt(10) }) elseif co == "bo_" or co == "ni_" then slad(D.kapsula, "popis", n) else nil
	if s then sprawdz((s:find(NAGR5, 1, true) ~= nil) == MA5 and #s > 0, n .. ": " .. (if MA5 then "nie gra z piątego nagrania" else "zapas milczy albo woła piąte nagranie")) end
end
-- kule za Robux (Royal Orb): całe sceny klatka po klatce, chwile z KulaKrolaCzas.luau. Bez piątego nagrania D.kula milczy i zwraca false (ekran gra wtedy dźwięk zwykłej kapsuły)
local function kulowe() -- co z piątego nagrania właśnie słychać i ile tego naraz
	local w, ile = {}, 0
	for _, x in GRACZE do
		if x.Asset ~= NAGR5 or not x.IsPlaying or x.Volume < 0.03 then continue end
		for n, t in D.TORY5 do if x.TimePosition >= t[1] - 0.01 and x.TimePosition < t[1] + t[2] then w[n], ile = true, ile + 1 end end
	end
	return w, ile
end
local function tylko(poczatek, opis) for n in kulowe() do sprawdz(n:sub(1, #poczatek) == poczatek, opis .. " słychać jeszcze " .. n) end end
local uzyte, wzor = {}, nil
for _, q in KULE do
	local start, nr, naj, tlum, zagrane, doSerca, przed = ZEGAR, 1, 0, 0, {}, nil, 0
	table.clear(log)
	while ZEGAR - start < q.koniec do
		while q.dzwieki[nr] and q.dzwieki[nr][1] <= ZEGAR - start do
			local d = q.dzwieki[nr]
			nr += 1
			if d[2] == "kk_serce" and d[3] == 3 then
				table.sort(zagrane) -- serce i obręcz z tej samej klatki przychodzą raz w tej, raz w tamtej kolejności
				doSerca = table.concat(zagrane, "; ")
			end
			local ile, ma = #log, D.kula(d[2], d[3])
			for i = ile + 1, #log do table.insert(zagrane, string.format("%04d %s", math.round((ZEGAR - start) * 60), log[i])) end
			sprawdz(ma == MA5 and (#log > ile) == (MA5 and (d[2] ~= "kk_ognik" or d[3] == 1)), string.format("%s: %s %s → %s, ruszyło %d", q.nazwa, d[2], tostring(d[3]), tostring(ma), #log - ile))
		end
		D.doping(1, 1 / 60)
		krok(q.nazwa)
		local t, w, ile = ZEGAR - start, kulowe()
		for n in w do uzyte[n] = true end
		naj = math.max(naj, ile)
		if przed < q.kwiat - 0.025 and t >= q.kwiat - 0.025 then tylko("kk_cisza", q.nazwa .. ": przed otwarciem kwiatu") end
		if przed < q.siada + 0.12 and t >= q.siada + 0.12 then tylko("kk_tron", q.nazwa .. ": po lądowaniu") end
		if t > 1 then for _, x in GRACZE do if x.Asset == NAGR2 and x.IsPlaying then tlum = math.max(tlum, x.Volume) end end end
		przed = t
	end
	sprawdz(naj <= 7, q.nazwa .. ": naraz " .. naj .. " odtwarzaczy z ośmiu") -- razem z ledwo słyszalnymi ogonami; ile naprawdę słychać, mierzy odsluch.py
	sprawdz(not MA5 or tlum < 0.03, string.format("%s: trybuny nie milkną (%.2f)", q.nazwa, tlum))
	if q.jedna then -- do trzeciego uderzenia serca (tyle ma każda) nic nie może zależeć od klasy
		wzor = wzor or doSerca
		sprawdz(doSerca == wzor, q.nazwa .. ": dźwięki przed trzecim uderzeniem serca zdradzają klasę")
	end
	D.kula("kk_stop")
	for _ = 1, 15 do krok("stop") end
	tylko("nic", q.nazwa .. ": 0,25 s po zejściu sceny")
	for _ = 1, 270 do krok("stop") end
end
for n in D.TORY5 do sprawdz(n:sub(1, 3) ~= "kk_" or not MA5 or uzyte[n], n .. ": żadna scena kul go nie gra") end
if MA5 then -- SKIP w każdej chwili dziesięciu kul: zostaje sama fanfara
	local q = KULE[#KULE]
	for stop = 0.4, q.koniec, 0.7 do
		local start, nr = ZEGAR, 1
		while ZEGAR - start < stop do
			while q.dzwieki[nr] and q.dzwieki[nr][1] <= ZEGAR - start do D.kula(q.dzwieki[nr][2], q.dzwieki[nr][3]) nr += 1 end
			krok("skip")
		end
		D.kula("kk_tron", 8)
		for _ = 1, 21 do krok("skip") end -- to, co samo już cichło, dogasa najdalej 0,3 s
		tylko("kk_tron8", string.format("SKIP w %.1f s:", stop))
		sprawdz(kulowe().kk_tron8, string.format("SKIP w %.1f s: fanfara nie gra", stop))
		D.kula("kk_stop")
		for _ = 1, 60 do krok("skip") end
	end
	for _ = 1, 270 do krok("skip") end
end
-- nagrania, które mają w sobie wszystkie powtórki gestu (szybki witrażu, disco pod krokiem, podania i licznik lisa): druga powtórka nic nie dokłada, a „stoi” ucina muzykę
for _, q in { { "szybka", MA4, NAGR4 }, { "slizg", MA4, NAGR4 }, { "ni_podanie", MA5, NAGR5 }, { "ni_liczy", MA5, NAGR5 } } do
	local n, ma, numer = q[1], q[2], q[3]
	table.clear(log)
	D.kapsula("popis", n)
	krok(n)
	local ile = #log
	table.clear(log)
	D.kapsula("popis", n)
	sprawdz(ile > 0 and (#log == 0) == ma, n .. ": przy powtórce gra " .. #log)
	D.kapsula("popis", "stoi")
	for _ = 1, 6 do krok(n) end
	for _, x in GRACZE do sprawdz(x.Asset ~= numer or not x.IsPlaying or x.Volume < 0.03, n .. ": „stoi” nie ucina muzyki") end
	for _ = 1, 270 do krok(n) end
end
-- popisy sekretnych zwierzaków w zagrodzie: każda chwila z Sekrety.luau coś gra, przy cudzej zagrodzie ledwo ją słychać, a z daleka i w scenie strzału wcale
for _, q in SEKRETY do
	local function sila(d)
		local w = 0
		for x in (slad(D.sekretny, q[1], q[2], { Position = punkt(d) }) .. ";"):gmatch("([%d%.]+);") do w = math.max(w, tonumber(x)) end
		return w
	end
	local blisko, obok, daleko = sila(16), sila(46), sila(70)
	sprawdz(blisko > 0 and obok < 0.2 * blisko and daleko == 0, string.format("zagroda %s %s: blisko %.2f, obok %.2f, daleko %.2f", q[1], q[2], blisko, obok, daleko))
end
D.przygotuj(ATAKI[1][1], OBRONY[1][1], true, TEMPO(CZAS(true, ATAKI[1][2], OBRONY[1][2])), 0.7)
table.clear(log)
D.sekretny(SEKRETY[1][1], SEKRETY[1][2], { Position = punkt(10) })
sprawdz(#log == 0, "zagroda gra w scenie strzału")
D.cisza()
for _ = 1, 270 do klatka(1 / 60) end
-- bohaterowie filmu: od pierwszego gestu trybuny milczą, a „wynik” nie zagłusza ich tematu fanfarą klasy; następna scena ma już fanfarę
for _, n in { "dw_pusto", "da_gasnie", "bo_leci", "ni_wychodzi" } do
	local fanfara = slad(D.kapsula, "wynik", 8)
	D.kapsula("popis", n)
	local tlum = 0
	for i = 1, 100 do
		D.doping(1, 1 / 60)
		krok(n)
		if i > 60 then for _, x in GRACZE do if x.Asset == NAGR2 and x.IsPlaying and x.TimePosition >= D.TORY2.trybuny_tlo[1] and x.TimePosition < D.TORY2.trybuny_doping[1] + 9 then tlum = math.max(tlum, x.Volume) end end end
	end
	sprawdz(tlum < 0.03, string.format("%s: trybuny nie milkną (%.2f)", n, tlum))
	local s = slad(D.kapsula, "wynik", 8)
	sprawdz(#s > 0 and #s < #fanfara, n .. ": na temat bohatera wchodzi fanfara klasy")
	for _ = 1, 540 do krok(n) end
	sprawdz(slad(D.kapsula, "wynik", 8) == fanfara, n .. ": po scenie bohatera zwykły zwierzak nie ma fanfary")
end
-- „cisza” w notatniku: { klasa, ile po barwie przychodzi, kiedy potem jest wybuch }; tuż przed nim nic nie może grać, a 0,2 s wcześniej jeszcze coś słychać
for _, c in { { 1, 0.08, 0.18 }, { 3, 0.08, 0.28 }, { 5, 0.08, 0.42 }, { 6, 0.08, 0.66 }, { 7, 0.08, 0.72 }, { 5, 1.60, 0.40 }, { 6, 2.80, 0.40 }, { 7, 1.90, 0.40 } } do
	local function glosno() local w = 0 for _, x in GRACZE do if x.IsPlaying and (x.Asset == NAGR2 or x.Asset == NAGR3 or x.Asset == NAGR4 or x.Asset == NAGR5) then w = math.max(w, x.Volume) end end return w end
	D.notatnik("staje", c[1])
	local t = 0
	while t < c[2] - 1e-6 do klatka(1 / 120) t += 1 / 120 end
	if MA3 then D.notatnik("wstecz", 8, 1) end -- długi dźwięk, który trzeba ściszyć
	D.notatnik("cisza", c[1])
	local przed, tuz, u = 0, 0, 0
	while u < c[3] - 0.012 do
		klatka(1 / 120)
		u += 1 / 120
		if u < c[3] - 0.19 then przed = glosno() end
		tuz = glosno()
	end
	sprawdz(tuz < 0.03, string.format("cisza klasy %d, %.2f s po barwie: tuż przed wybuchem gra %.2f", c[1], c[2], tuz))
	sprawdz(not MA3 or c[3] < 0.3 or przed > 0.2, string.format("cisza klasy %d, %.2f s po barwie: za wcześnie", c[1], c[2]))
	for _ = 1, 400 do klatka(1 / 60) end
end
-- do lądowania zwierzaka tylko awans i mrok wolno zależeć od klasy
for _, co in { "cisza", "otwarcie", "ladowanie", "rzut" } do
	local wzor = nil
	for k = 1, 8 do
		math.randomseed(1)
		local s = slad(D.kapsula, co, k):gsub("%d+", function(n) return n end)
		wzor = wzor or s
		sprawdz(s == wzor, co .. " zdradza klasę " .. k)
	end
end
-- DIVINE i SECRET brzmią inaczej niż MYTHIC; z trzecim nagraniem mają własne fanfary, bez niego przerobioną
for _, f in { { D.kapsula, "awans" }, { D.notatnik, "wybuch" } } do
	local a, b, c = slad(f[1], f[2], 6), slad(f[1], f[2], 7), slad(f[1], f[2], 8)
	sprawdz(a ~= b and b ~= c and a ~= c, f[2] .. ": klasy 6, 7 i 8 brzmią tak samo")
	sprawdz((b:find(NAGR3, 1, true) ~= nil) == MA3 and (c:find(NAGR3, 1, true) ~= nil) == MA3, f[2] .. ": DIVINE i SECRET nie z trzeciego nagrania")
end
-- pętle trybun: przez 40 s suma głośności stoi, a żadna nie wychodzi poza swój kawałek pliku; mrok je gasi, a bez wołania milkną same
if MA2 then
	local function pietro(n)
		local t, ile = D.TORY2[n], 0
		for _, x in GRACZE do if x.Asset == NAGR2 and x.IsPlaying and x.TimePosition >= t[1] - 0.001 and x.TimePosition <= t[1] + t[2] then ile += x.Volume end end
		return ile
	end
	local naj, min_ = 0, 9
	for i = 1, 2400 do
		D.doping(1, 1 / 60)
		klatka(1 / 60)
		if i > 240 then for _, n in { "trybuny_tlo", "trybuny_doping" } do naj, min_ = math.max(naj, pietro(n)), math.min(min_, pietro(n)) end end
	end
	sprawdz(min_ > 0.18 and naj < 0.33, string.format("pętle trybun: głośność od %.3f do %.3f", min_, naj))
	D.kapsula("mrok")
	for _ = 1, 40 do D.doping(1, 1 / 60) klatka(1 / 60) end
	sprawdz(pietro("trybuny_tlo") + pietro("trybuny_doping") < 0.03, "mrok nie ucisza trybun")
	for _ = 1, 120 do klatka(1 / 60) end
	sprawdz(pietro("trybuny_tlo") + pietro("trybuny_doping") == 0, "trybuny nie milkną, gdy nikt ich nie woła")
end
for n, po in przeciek do sprawdz(false, "po „" .. po .. "” słychać następny kawałek pliku: " .. n) end
print(string.format("%s: par %d, nazw krótkich %d, błędów %d", if MA5 then "pięć nagrań" elseif MA4 then "bez piątego nagrania" elseif MA3 then "trzy pierwsze nagrania" elseif MA2 then "dwa pierwsze nagrania" else "samo pierwsze nagranie", pary, #NAZWY, zle))
if MA5 and #cicho > 0 then print("jeszcze bez dźwięku (otwierania notatników i sceny najlepszych skilli): " .. table.concat(cicho, ", ")) end
print(if zle == 0 then "WSZYSTKO DOBRZE" else "SĄ BŁĘDY")
"""


def czyt(*p):
    return ZR.joinpath(*p).read_text(encoding="utf-8")


def modul(dzwiek, ile):
    """Dzwiek.luau z udawanymi numerami nowszych nagrań; ile: ile najstarszych jest wczytanych (5: wszystkie, 1: samo pierwsze)."""
    t = pathlib.Path(dzwiek).read_text(encoding="utf-8")
    for nr, numer in ((2, DRUGIE), (3, TRZECIE), (4, CZWARTE), (5, PIATE)):
        t, razy = re.subn(rf'(?m)^local NAGRANIE{nr} = "[^"]*"', f'local NAGRANIE{nr} = "{numer if ile >= nr else ""}"', t)
        if razy != 1:
            sys.exit(f"W Dzwiek.luau nie ma stałej NAGRANIE{nr}")
    return t


def nazwy():
    """Każda nazwa dźwięku, którą wołają kapsuła i notatnik (wzięta z ich kodu): [(funkcja, nazwa, gest popisu)]."""
    kapsula = re.search(r"local function chwile\(s\).*?\n\ttable\.sort", czyt("klient", "Otwieranie.luau"), re.S).group(0)
    popisy = re.search(r"\nlocal POPIS = \{.*?\n\}", czyt("klient", "Otwieranie.luau"), re.S).group(0)
    gesty = dict.fromkeys(re.findall(r'\{ [\d.]+, "(\w+)"', popisy))
    k = re.findall(r'daj\([^\n]*?, "(\w+)"', kapsula) + re.findall(r'\{ [A-Z][^{}"]*, "(\w+)" \}', kapsula) + ["tasma", "wynik"]
    ks = czyt("klient", "Interfejs", "Ksiega.luau") + czyt("klient", "Notatnik.luau")
    n = re.findall(r'self\.dzwiek\("(\w+)"', ks) + re.findall(r'self:_graj\("(\w+)"', ks) + re.findall(r'"(\w+)"', re.search(r"local ODGLOSY = \{([^}]*)\}", ks).group(1)) + re.findall(r'\{ (?:o\.|od\[|s\[|T\.|Z\b)[^{}"]*, "(\w+)", ', ks)
    return [("kapsula", x, None) for x in dict.fromkeys(k)] + [("kapsula", "popis", x) for x in gesty] + [("notatnik", x, None) for x in dict.fromkeys(n)] + [("tap", x, None) for x in ("start", "stuk", "moc", "slabo")]


def przyszle():
    """Nazwy chwil z własnych otwierań notatników i scen najlepszych skilli (tabele `chwile` w ich modułach)."""
    out = {}
    for p in sorted((ZR / "klient" / "NotatnikOtwarcia").glob("Otw*.luau")) + sorted((ZR / "klient" / "NotatnikNajlepsze").glob("Naj*.luau")):
        for blok in re.findall(r"(?m)^\tchwile = \{(?:\n(.*?)^\t\}|([^\n]*)\}),?$", p.read_text(encoding="utf-8"), re.S):
            out.update(dict.fromkeys(x for x in re.findall(r'"(\w+)"', "".join(blok)) if not x.isupper()))
    return list(out)


def sekretne():
    """Chwile popisów sekretnych zwierzaków i bohaterów filmu w zagrodzie, wzięte z ich kodu: {id: [(sekunda, nazwa)]}."""
    t = czyt("wspolne", "Zwierzaki", "Sekrety.luau")
    stale = {}  # liczby i listy liczb; bohaterowie mają swoje w bloku do … end
    for nazwy_, wartosci in re.findall(r"(?m)^\t?local ([A-Z\d_, ]+) = ([\d., {}]+)", t):
        stale.update((n, [float(x) for x in re.findall(r"[\d.]+", w)] if w[0] == "{" else float(w)) for n, w in zip(nazwy_.split(", "), re.findall(r"\{[^}]*\}|[\d.]+", wartosci)))
    t = re.sub(r"for i = (\d), (\d) do (table\.insert\([^\n]*?\)) end", lambda m: " ".join(m[3].replace("[i]", f"[{i}]") for i in range(int(m[1]), int(m[2]) + 1)), t)

    def ile(x):  # „DZIERGA + 0.9”, „BUM_1[2]”
        return sum(stale[m[1]][int(m[2]) - 1] if (m := re.fullmatch(r"(\w+)\[(\d)\]", q)) else stale[q] if q in stale else float(q) for q in x.split(" + "))
    out = {}
    for l in t.splitlines():
        if m := re.search(r"ZYCIE\.(\w+)(?:\.chwile, | = \{.*chwile = )", l):
            out.setdefault(m[1], []).extend((round(ile(x), 3), n) for x, n in re.findall(r'\{ ([\w.+ \[\]]+), "(\w+)" \}', l))
    if len(out) < 10 or not all(out.values()):
        sys.exit(f"Sekrety.luau: znalazłem chwile tylko {len(out)} popisów")
    return out


KULE = {"pingwin": [4], "panda": [3], "wilk": [5], "gryf": [6], "pegaz": [7], "kitsune": [8], "piec": [3, 3, 4, 5, 6], "dziesiec": [3, 3, 3, 3, 4, 4, 4, 5, 6, 7], "wysokie": [3, 4, 5, 5, 6, 6, 7, 7, 8, 8]}  # klasy rosnąco, najlepsza kula ostatnia


def kule():
    """Sceny otwierania kul za Robux policzone przez KulaKrolaCzas.luau: {nazwa: {kwiat, siada, koniec, dzwieki: [[sekunda, nazwa, nr]]}}; „_bez”: następna kula z rzędu, sala już stoi."""
    id_ = dict(zip(("rare", "epic", "legendary", "mythic", "divine", "secret"), range(3, 9)))
    id_ = {id_[r]: i for i, r in re.findall(r'id = "(\w+)", nazwa = "[^"]*", rzadkosc = "(\w+)"[^\n]*kula = true', czyt("wspolne", "Oferta.luau"))}
    if len(id_) != 6:
        sys.exit(f"Oferta.luau: znalazłem {len(id_)} zwierzaków z kul za Robux zamiast sześciu")
    kod = "local C = (function()\n" + czyt("klient", "KulaKrolaCzas.luau") + "\nend)()\n"
    for n, k in KULE.items():
        for w in ("true", "false"):
            kod += 'do local p = C.plan({ %s }, %s) print(string.format("%s|%%.3f|%%.3f|%%.3f", p.kwiat, p.siada, p.koniec)) for _, d in p.dzwieki do print(string.format("%%.4f|%%s|%%s", d[1], d[2], tostring(d[3]))) end end\n' % (
                ", ".join(map(str, k)), w, n + ("" if w == "true" else "_bez"))
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "kule.luau")
        open(p, "w", encoding="utf-8", newline="\n").write(kod)
        r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=60)
    if r.returncode:
        sys.exit("KulaKrolaCzas.luau: " + r.stderr[-1000:])
    out = {}
    for l in r.stdout.splitlines():
        c = l.split("|")
        if len(c) == 4:
            q = out[c[0]] = {"kwiat": float(c[1]), "siada": float(c[2]), "koniec": float(c[3]), "dzwieki": []}
            naj = id_[KULE[c[0].removesuffix("_bez")][-1]]
        else:
            q["dzwieki"].append([float(c[0]), c[1], naj if c[1] == "kk_gest" else None if c[2] == "nil" else int(c[2])])
    return out


def kule_luau():
    def wart(x):
        return "nil" if x is None else f'"{x}"' if isinstance(x, str) else str(x)
    return "local KULE = {\n%s\n}\n" % ",\n".join('\t{ nazwa = "%s", jedna = %s, kwiat = %s, siada = %s, koniec = %s, dzwieki = { %s } }' % (
        n, str(len(KULE[n.removesuffix("_bez")]) == 1 and not n.endswith("_bez")).lower(), q["kwiat"], q["siada"], q["koniec"], ", ".join("{ %s }" % ", ".join(map(wart, d)) for d in q["dzwieki"])) for n, q in kule().items())


def main():
    a = [x for x in sys.argv[1:] if not x.isdigit()]
    dzwiek = pathlib.Path(a[0]) if a else ZR / "klient" / "Dzwiek.luau"
    kl = czyt("pojedynek", "Wspolne", "Klocki.luau")
    kl = kl[kl.index("local function klucze("):]
    kl = kl[:kl.index("\nend\n") + 5]

    def styl(rodzaj, lista, plik):
        return "{ %s }" % ", ".join('{ "%s", %s }' % (i, gra.styl_luau(ZR / "pojedynek" / rodzaj / i / plik)) for i in lista)
    zle = 0
    for ile in [int(x) for x in sys.argv[1:] if x.isdigit()] or (5, 4, 3, 2, 1):
        kod = (SWIAT + kl + "\nlocal KLOCKI = { klucze = klucze }\nlocal function CZAS(gol, pa, po)\nlocal script = { Parent = { Name = if gol then 'Gol' else 'Obrona', StylAtaku = pa, StylObrony = po } }\n"
               "local function require(x) return x end\n" + czyt("pojedynek", "Wspolne", "Czas.luau") + "\nend\nlocal function TEMPO(C)\nlocal script = { Parent = { Klocki = KLOCKI, Czas = C } }\nlocal function require(x) return x end\n"
               + czyt("pojedynek", "Wspolne", "Tempo.luau") + "\nend\nlocal D = (function()\n" + modul(dzwiek, ile) + "\nend)()\nlocal NAGR, NAGR2, NAGR3, NAGR4, NAGR5, MA2, MA3, MA4, MA5 = GRACZE[1].Asset, '%s', '%s', '%s', '%s', %s, %s, %s, %s\n" % (DRUGIE, TRZECIE, CZWARTE, PIATE, *(str(ile >= n).lower() for n in (2, 3, 4, 5)))
               + "local ATAKI = %s\nlocal OBRONY = %s\n" % (styl("Ataki", ATAKI, "StylAtaku.luau"), styl("Obrony", OBRONY, "StylObrony.luau"))
               + "local NAZWY = { %s }\n" % ", ".join('{ "%s", "%s"%s }' % (f, x, f', "{g}"' if g else "") for f, x, g in nazwy()) + "local PRZYSZLE = { %s }\n" % ", ".join(f'"{x}"' for x in przyszle())
               + "local SEKRETY = { %s }\n" % ", ".join(f'{{ "{i}", "{n}" }}' for i, c in sekretne().items() for _, n in c) + kule_luau() + GLOWNA)
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "ogon.luau")
            open(p, "w", encoding="utf-8", newline="\n").write(kod)
            r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=400)
        print((r.stdout + r.stderr).strip())
        zle += not (r.returncode == 0 and "WSZYSTKO DOBRZE" in r.stdout)
    sys.exit(bool(zle))


if __name__ == "__main__":
    main()
