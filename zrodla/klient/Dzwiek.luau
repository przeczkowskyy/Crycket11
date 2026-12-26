-- Dźwięk strzałów, boiska i okien. Każdy skill i każda obrona ma własny tor nagrany od razu w czasie gry (swiat/strzaly_dzwiek/gra.py),
-- więc pojedynek to dwa tory puszczone raz, od początku do końca. W trakcie toru NIE zmieniamy TimePosition: samo przewinięcie
-- to 0,07–0,12 s ciszy (zmierzone 25.12.2026) i właśnie ono rwało słowa. Gdy scena rozjedzie się z dźwiękiem (długa klatka,
-- czekanie na serwer), drugi odtwarzacz rusza po cichu we właściwym miejscu i dopiero wtedy przejmuje tor.
-- TRZY NAGRANIA: w pierwszym jest pięć pierwszych strzałów i cztery pierwsze obrony, w drugim następne skille oraz krótkie dźwięki kapsuły, notatnika i trybun,
-- w trzecim skille piątej rundy, klasy DIVINE i SECRET oraz popisy zwierzaków. Para może wziąć strzelca z jednego, a bramkarza z drugiego.
-- Dopóki drugie albo trzecie nie jest wgrane (numer pusty) albo się nie wczyta, to, co w nim leży, gra z dźwięków wbudowanych w Roblox, DIVINE i SECRET z przerobionego
-- MYTHIC, a trybuny (drugie) milczą. Gdy brak pierwszego, gra poprzednie nagranie KOTKI pocięte na kawałki, a gdy i jego brak, dźwięki wbudowane.
-- Wgranie i wpisanie numeru: python swiat/strzaly_dzwiek/wgraj_gre.py. Zwykły strzał gra zawsze z wbudowanych.
--   D.przygotuj(atak, obrona, gol, tempo, za)   układa plan (za: za ile sekund ruszy scena, można pominąć);  D.graj(g) — g to czas GRY, co klatkę;  D.cisza()
--   D.poziom(i), D.dotyk(siła), D.kop(siła), D.kup(), D.koniczynka(i), D.proba(co, seria), D.notatnik(co, klasa, i)
--   D.kapsula(co, ile, u, za)   nazwy i liczby z o.CH.dzwieki w Otwieranie.luau, do tego "tasma" (u 0–1: jak daleko jest losowanie) i "wynik" (klasa 1–8);
--                               za: za ile sekund ma zabrzmieć (można pominąć). Do lądowania zwierzaka nic nie zdradza jego klasy.
--   D.doping(moc, dt)           szum trybun, wołany co klatkę na boisku i w scenie strzału; moc 0–1 (Kibice: d.doping), nil: gracz zszedł z boiska
--   D.trybuny(co, moc)          "gol" | "jek" | "impuls" | "cisza" | "zacheta"; pasuje wprost do d.naChwile z Kibice.luau
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local D = {}
local NAGRANIE = "rbxassetid://118194305715774" -- crycket11_pojedynki.ogg, wgrane 25.12.2026
local NAGRANIE2 = "rbxassetid://77221466172315" -- crycket11_pojedynki2.ogg, wgrane 26.12.2026
local NAGRANIE3 = "rbxassetid://98603409541445" -- crycket11_pojedynki3.ogg, wgrane 26.12.2026
local KOTKI = "rbxassetid://98242704767304" -- poprzednie nagranie: bez okrzyków włóczki i kartonu
local SILA = 1.15

---------------------------------------------------------------- nagranie: tor → początek i długość (drukuje gra.py, spis w swiat/strzaly_dzwiek/gra.json)
-- Wszystkie trzy tabele wpisuje gra.py. Tory są złożone pod obecne Tempo.luau i Czas.luau. Po ich zmianie trzeba złożyć i wgrać nowy plik; pilnuje tego swiat/strzaly_dzwiek/test_gry.py.
local TORY = {
	dzwiek_Obrona = { 0.4, 6.1 },
	zycia_Obrona = { 6.9, 6.1 },
	smok_Obrona = { 13.4, 6.1 },
	czas_Obrona = { 19.9, 6.1 },
	klebek_Obrona = { 26.4, 6.1 },
	twierdza_Obrona = { 32.9, 8.75 },
	fala_Obrona = { 42.05, 8.75 },
	tytan_Obrona = { 51.2, 8.75 },
	zwykla_Obrona = { 60.35, 8.75 },
	dzwiek_Gol = { 69.5, 8.45 },
	zycia_Gol = { 78.35, 8.45 },
	smok_Gol = { 87.2, 8.45 },
	czas_Gol = { 96.05, 8.45 },
	klebek_Gol = { 104.9, 8.45 },
	twierdza_Gol = { 113.75, 8.45 },
	fala_Gol = { 122.6, 8.45 },
	tytan_Gol = { 131.45, 8.45 },
	zwykla_Gol = { 140.3, 8.45 },
	miau = { 149.15, 1.6 },
	miau_br = { 151.15, 1.6 },
}
local TORY2 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra2.json)
	lod_Obrona = { 0.4, 8.45 },
	grom_Obrona = { 9.25, 7.7 },
	pryzmat_Obrona = { 17.35, 7.9 },
	feniks_Obrona = { 25.65, 8.1 },
	lew_Obrona = { 34.15, 8.45 },
	paszcza_Obrona = { 43, 8.75 },
	dziura_Obrona = { 52.15, 8.75 },
	lod_Gol = { 61.3, 8.45 },
	grom_Gol = { 70.15, 8.45 },
	pryzmat_Gol = { 79, 8.45 },
	feniks_Gol = { 87.85, 8.45 },
	lew_Gol = { 96.7, 8.45 },
	paszcza_Gol = { 105.55, 8.45 },
	dziura_Gol = { 114.4, 8.45 },
	awans2 = { 123.25, 1 },
	awans3 = { 124.65, 1.1 },
	awans4 = { 126.15, 1.2 },
	awans5 = { 127.75, 1.4 },
	mrok = { 129.55, 0.81 },
	mythic = { 130.76, 3.6 },
	wdech = { 134.76, 0.3 },
	otwarcie = { 135.46, 0.9 },
	laduje = { 136.76, 0.7 },
	rosnie = { 137.86, 0.3 },
	lomot1 = { 138.56, 1.1 },
	lomot2 = { 140.06, 1.6 },
	lomot3 = { 142.06, 2.4 },
	wariant = { 144.86, 1.1 },
	peka = { 146.36, 0.86 },
	godlo = { 147.62, 0.6 },
	korona = { 148.62, 1.2 },
	trybuny_gol = { 150.22, 4.5 },
	trybuny_jek = { 155.12, 2.4 },
	trybuny_zacheta = { 157.92, 2.3 },
	trybuny_hej = { 160.62, 1 },
	wynik1 = { 162.02, 1.9 },
	wynik2 = { 164.32, 1.9 },
	wynik3 = { 166.62, 1.9 },
	wynik4 = { 168.92, 1.9 },
	wynik5 = { 171.22, 1.9 },
	wynik6 = { 173.52, 1.9 },
	trybuny_tlo = { 175.82, 8 },
	trybuny_doping = { 184.22, 8.6 },
}
local TORY3 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra3.json)
	kraken_Obrona = { 0.4, 8.45 },
	wir_Obrona = { 9.25, 8.45 },
	cien_Obrona = { 18.1, 8.45 },
	pixel_Obrona = { 26.95, 8.45 },
	ksiezyc_Obrona = { 35.8, 8.45 },
	rydwan_Obrona = { 44.65, 8.45 },
	otchlan_Obrona = { 53.5, 8.45 },
	lotos_Obrona = { 62.35, 8.45 },
	geneza_Obrona = { 71.2, 8.45 },
	pociag_Obrona = { 80.05, 8.45 },
	mech_Obrona = { 88.9, 8.45 },
	lawina_Obrona = { 97.75, 8.75 },
	ronin_Obrona = { 106.9, 8.75 },
	wrota_Obrona = { 116.05, 8.75 },
	kraken_Gol = { 125.2, 9.03 },
	wir_Gol = { 134.63, 9.03 },
	cien_Gol = { 144.06, 8.45 },
	pixel_Gol = { 152.91, 8.45 },
	ksiezyc_Gol = { 161.76, 9.03 },
	rydwan_Gol = { 171.19, 9.03 },
	otchlan_Gol = { 180.62, 9.41 },
	lotos_Gol = { 190.43, 9.41 },
	geneza_Gol = { 200.24, 9.41 },
	pociag_Gol = { 210.05, 8.45 },
	mech_Gol = { 218.9, 8.84 },
	lawina_Gol = { 228.14, 8.45 },
	ronin_Gol = { 236.99, 8.45 },
	wrota_Gol = { 245.84, 8.45 },
	awans7 = { 254.69, 1.4 },
	swit = { 256.49, 0.8 },
	divine = { 257.69, 4 },
	secret = { 262.09, 4.6 },
	wynik7 = { 267.09, 1.9 },
	wynik8 = { 269.39, 1.9 },
	rysa = { 271.69, 0.7 },
	rozpad = { 272.79, 1.8 },
	wstecz = { 274.99, 1.95 },
	pytajnik = { 277.34, 0.9 },
	zbiera = { 278.64, 0.42 },
	znak = { 279.46, 1.3 },
	serce = { 281.16, 0.6 },
	trabi = { 282.16, 1 },
	ryk = { 283.56, 1.35 },
	tupie = { 285.31, 0.7 },
	macha = { 286.41, 0.34 },
	plusk = { 287.15, 0.8 },
	glitch = { 288.35, 0.24 },
}
D.TORY, D.TORY2, D.TORY3 = TORY, TORY2, TORY3

---------------------------------------------------------------- nagranie KOTKI (swiat/strzaly_dzwiek/arkusz.json): gdzie co jest
-- strzelec: początek ścieżki; okrzyk (od, do), kopnięcie, skąd brać dźwięk lotu, piłka w siatce; swist: o ile głośniej gra lot
local STRZELEC = {
	dzwiek = { p = 0, nazwa = { 1.51, 2.66 }, kop = 3.00, lot = 3.14, gol = 4.15, swist = 1.5 },
	zycia = { p = 9.4, nazwa = { 2.29, 3.42 }, kop = 3.60, lot = 4.05, gol = 5.10 },
	smok = { p = 20.2, nazwa = { 1.98, 3.20 }, kop = 3.70, lot = 4.65, gol = 5.70 },
	czas = { p = 31.6, nazwa = { 2.16, 3.14 }, kop = 4.12, lot = 4.30, gol = 5.17 },
	klebek = { p = 0, wstep = { 0.76, 1.44 }, kop = 3.00, lot = 3.14, gol = 4.15, swist = 1.5 }, -- pożyczone wejście planszy, kopnięcie i lot, bez okrzyku
}
-- bramkarz: pojedynek w czasie sceny { obronił, gol }; glos: do kiedy woła nazwę (zaczyna przy klaśnięciu)
local BRAMKARZ = {
	twierdza = { Obrona = 43.6, Gol = 60.6, glos = 3.88 }, fala = { Obrona = 77.6, Gol = 94.6, glos = 3.92 },
	tytan = { Obrona = 43.6, Gol = 60.6 }, zwykla = { Obrona = 43.6, Gol = 43.6 }, -- pożyczone uderzenia i plansze, bez okrzyku
}
for _, o in { "paszcza", "dziura", "lawina", "ronin", "wrota" } do BRAMKARZ[o] = BRAMKARZ.tytan end
local PELNE = { smok = { "twierdza", 1.34, 2.36 }, zycia = { "fala", 1.18, 2.38 } } -- pary nagrane razem i okrzyk strzelca w tym nagraniu
local KL, U1, KON, ZDERZENIE, PEK, KR, U2, LAP = 2.45, 3.10, 5.00, 6.12, 10.35, 10.92, 11.32, 11.70 -- chwile sceny (Czas.luau), takie same w nagraniu

---------------------------------------------------------------- plan
-- kawałek: gra od chwili `od` do `do_` (czas gry), w pliku nr `plik` zaczyna się w `z`; kawałki z KOTKI mają też głośność `sila` oraz `wej` i `wyj`: narastanie i ściszenie po `do_`
-- `sily`: lista { chwila, ile razy głośniej }, po kolei: od tej chwili kawałek gra tyle razy głośniej albo ciszej
-- stuk: w chwili `g` wbudowany dźwięk `co` (patrz PULE)
-- zrodlo pierwszego nagrania: "tory" (domyślnie), "kotki" albo "wbudowane"; drugie, trzecie: czy jest drugie i trzecie nagranie
-- CISZE: najrzadsze strzały mają chwile, w których milknie wszystko, także tor bramkarza i trybuny, żeby następne uderzenie spadło z ciszy. W czasie sceny, dla wyniku: { od, do, ile zostaje z bramkarza }
local CISZE = {
	lew = { Gol = { { 11.02, 11.32, 0.12 } } }, -- przed wybuchem gwiazdy
	ksiezyc = { Gol = { { 11.38, 11.68, 0.12 } } }, -- przed upadkiem księżyca
	otchlan = { Gol = { { 10.58, 10.90, 0.12 } } }, -- przed klapnięciem ogona
	lotos = { Obrona = { { 0, 3.20, 0.08 }, { 3.20, 4.90, 0.60 }, { 10.96, 12.75, 0.60 } }, Gol = { { 0, 3.20, 0.08 }, { 3.20, 4.90, 0.60 }, { 10.62, 11.66, 0.04 } } }, -- cisza jest częścią dźwięku
}
-- Po golu najrzadsze strzały trwają dłużej (FINAL w StylAtaku.luau), a tor bramkarza jest nagrany bez tego. Dlatego jego końcówka (wiadro, głowa tytana) rusza osobno, o tyle później.
local DOGRYWKA, DOGRYWKA_NAGR = 12.85, 7.752 -- chwila sceny i gdzie leży w nagranym torze; pilnuje tego test_gry.py
local kotki
function D.plan(atak, obrona, gol, tempo, zrodlo, drugie, trzecie)
	zrodlo = zrodlo or "tory"
	local kawalki, stuki, cisza = {}, {}, nil
	local gra = tempo.gra
	local wynik = if gol then "_Gol" else "_Obrona"
	local function stuk(g, co, sila, szybkosc, od, dl)
		table.insert(stuki, { g = g, co = co, sila = sila, szybkosc = szybkosc or 1, od = od or 0, dl = dl })
	end
	local function jest(nazwa) return if zrodlo == "tory" and TORY[nazwa] then TORY[nazwa] elseif drugie and TORY2[nazwa] then TORY2[nazwa] elseif trzecie then TORY3[nazwa] else nil end
	local function tor(nazwa, od)
		local t = jest(nazwa)
		if t then table.insert(kawalki, { od = od, do_ = math.min(od + t[2], tempo.KONIEC), z = t[1], nazwa = nazwa, plik = if t == TORY[nazwa] then 1 elseif t == TORY2[nazwa] then 2 else 3 }) end
		return t ~= nil
	end
	local function kopniecie(g)
		stuk(g, "kop", 7, 1.15)
		stuk(g, "huk", 0.34, 2.3, 0.04, 0.16)
	end
	local function siatka(g)
		stuk(g, "woda", 0.55, 2.4, 0.08, 0.30) -- krótki szum sznurka, nie plusk
		stuk(g + 0.02, "kop", 5, 0.75)
	end
	local function rekawice(g) -- piłka w rękawicach
		stuk(g, "kop", 9, 1.5)
		stuk(g, "huk", 0.45, 2.8, 0.04, 0.12)
	end
	local function dzwonki(g, wesolo)
		for i, w in if wesolo then { 1, 1.26, 1.5, 2 } else { 1, 0.84, 0.67 } do stuk(g + 0.085 * (i - 1), "ton", 0.42, w) end
	end
	local function kroki(g) for i, x in { 0.96, 0.72, 0.48, 0.24 } do if g > x then stuk(g - x, "krok", 1.8 + 0.5 * i, 1.1, 0.6 * (i - 1), 0.12) end end end

	-- kawałek nagrania KOTKI od `r1` do `r2`, w którym chwila `r` wypada dokładnie w chwili gry `g`
	local function gram(p, g, r, r1, r2, o)
		o = o or {}
		local od, do_, wyj = g + r1 - r, g + r2 - r, o.wyj or 0.10
		if do_ + wyj > tempo.KONIEC - 0.05 then
			wyj = 0.40
			do_ = tempo.KONIEC - 0.05 - wyj
		end
		if od < 0 then od, r1 = 0, r1 - od end
		if do_ - od > 0.05 then table.insert(kawalki, { od = od, do_ = do_, z = p + r1, sila = o.sila or 1, wej = o.wej or 0.05, wyj = wyj }) end
	end
	local function miau(nazwa, g)
		if zrodlo ~= "kotki" then tor(nazwa, g) elseif nazwa == "miau" then gram(9.4, g + 0.2, 6.10, 6.10, 7.00, { sila = 1.5 }) else gram(43.6, g + 0.15, 12.99, 12.99, 13.60) end
	end

	if tempo.SZYBKO then -- zwykły strzał kontra zwykły bramkarz: krótka scena, same dźwięki wbudowane i miauknięcie
		local kop, reka = tempo.LOT[1], tempo.LOT[2]
		kroki(kop)
		kopniecie(kop)
		stuk(kop + 0.03, "swist", 7, 1.9, 0.5, reka - kop - 0.1)
		stuk(reka - 0.42, "skok", 3.5, 0.9) -- bramkarz się wybija
		if gol then siatka(tempo.BRAMKA) else rekawice(reka) end
		dzwonki(tempo.NAPIS, gol)
		miau(if gol then "miau" else "miau_br", tempo.NAPIS + 0.30)
		stuk(reka + 0.62, "kop", 5, 0.7) -- spada na trawę
		return kawalki, stuki
	end

	local maS, maB = jest(atak .. wynik) ~= nil, jest(obrona .. wynik) ~= nil
	if zrodlo == "kotki" and not maS and not maB then
		kotki(atak, obrona, gol, tempo, gram, stuk, kroki, kopniecie, siatka, rekawice, dzwonki, miau)
		return kawalki, stuki
	end
	tor(obrona .. wynik, 0)
	if maB and gol and gra(DOGRYWKA) > DOGRYWKA_NAGR + 0.03 then
		local k, w = kawalki[1], gra(DOGRYWKA) - 0.10
		local ile = k.do_ - DOGRYWKA_NAGR + 0.10
		table.insert(kawalki, { od = w, do_ = math.min(w + ile, tempo.KONIEC), z = k.z + DOGRYWKA_NAGR - 0.10, nazwa = k.nazwa, plik = k.plik, wej = 0.05 })
		k.do_, k.wyj = DOGRYWKA_NAGR - 0.20, 0.08
	end
	local bram = #kawalki
	tor(atak .. wynik, 0)
	local ciche = CISZE[atak] and CISZE[atak][if gol then "Gol" else "Obrona"]
	if ciche and maS then
		cisza = {}
		local koniec, silaB = 0, {}
		for _, c in ciche do
			koniec = gra(c[2])
			table.insert(cisza, { gra(c[1]), koniec })
			table.insert(silaB, { gra(c[1]), c[3] })
			table.insert(silaB, { koniec - 0.05, if gol and c[1] > 10 then 0.75 else 1 }) -- po wielkiej chwili bramkarz zostaje trochę w tle
		end
		if gol then kawalki[#kawalki].sily = { { koniec - 0.12, 1.25 } } end
		for i = 1, bram do kawalki[i].sily = silaB end
	end
	local kop, reka = tempo.LOT[1], tempo.LOT[2]
	if not maS then -- strzelec bez własnego toru
		kroki(kop)
		kopniecie(kop)
		stuk(kop + 0.03, "swist", 7, 1.7, 0.5, reka - kop - 0.1)
		if gol then
			siatka(tempo.BRAMKA)
			miau("miau", tempo.NAPIS + 0.25)
		end
	end
	if not maB then -- obrona bez własnego toru: uderzenie, pęknięcie planszy, wynik
		stuk(gra(KL), "kop", 7, 1.35)
		rekawice(reka)
		stuk(gra(PEK), "huk", 0.6, 1.3, 0.04, 0.5)
		if not gol then
			rekawice(tempo.BRAMKA)
		end
	end
	if not maB or (gol and not maS) then dzwonki(tempo.NAPIS, gol) end
	return kawalki, stuki, cisza
end

-- skille z nagrania KOTKI: scena w grze biegnie nierówno (Tempo), więc każdy kawałek jest przypięty jedną chwilą sceny
function kotki(atak, obrona, gol, tempo, gram, stuk, kroki, kopniecie, siatka, rekawice, dzwonki, miau)
	local gra = tempo.gra
	local s, b = STRZELEC[atak], BRAMKARZ[obrona]
	local p, pelne = b[if gol then "Gol" else "Obrona"], PELNE[atak]
	local razem = pelne ~= nil and pelne[1] == obrona
	local kop, reka, gZD, gPEK = gra(U1), gra(KON), gra(ZDERZENIE), gra(PEK)
	if razem then
		gram(p, 0.02, pelne[2], pelne[2], pelne[3])
		gram(p, kop, U1, KL - 0.03, U1 + gZD - 0.05 - kop) -- klaśnięcie, okrzyk bramkarza, kopnięcie, lot i uderzenie jednym ciągiem
	else
		if s and s.nazwa then gram(s.p, 0.02, s.nazwa[1], s.nazwa[1], s.nazwa[2]) else kroki(kop) end
		if s and s.wstep then gram(s.p, 0.02, s.wstep[1], s.wstep[1], s.wstep[2]) end
		if b.glos then -- samo kopnięcie wycięte, bo w nagraniu należy do innego strzelca
			gram(p, kop, U1, KL - 0.03, U1 - 0.05, { wyj = 0.05 })
			gram(p, kop, U1, U1 + 0.15, b.glos, { wej = 0.04, wyj = 0.15 })
		else
			stuk(gra(KL), "kop", 7, 1.35)
			stuk(gra(KL), "huk", 0.22, 3, 0.04, 0.10)
		end
		if s then
			gram(s.p, kop, s.kop, s.kop - 0.35, s.kop + 1.02, { sila = if b.glos then 0.8 else 1, wej = 0.15, wyj = 0.15 })
			gram(s.p, reka, s.gol - 0.02, s.lot, s.gol - 0.06, { sila = s.swist or 0.9, wej = 0.15, wyj = 0.06 })
		else
			kopniecie(kop)
			stuk(kop + 0.03, "swist", 7, 1.7, 0.5, reka - kop - 0.1)
		end
		gram(p, reka, KON, KON - 0.04, KON + gZD - 0.05 - reka, { wej = 0.03 })
		if atak == "zycia" then rekawice(reka) end -- lot ducha zagłusza uderzenie
	end
	local zryw = gPEK - 0.56 -- zderzenie, potem od razu ostatni zryw i pęknięcie (środek nagrania to samo tykanie)
	gram(p, gZD, ZDERZENIE, ZDERZENIE - 0.05, ZDERZENIE + zryw - gZD, { wyj = 0.15 })
	gram(p, gPEK, PEK, PEK - 0.56, PEK + gra(if gol then KR else LAP - 0.75) - 0.05 - gPEK)
	if gol then
		if obrona ~= "zwykla" then gram(p, gra(U2), U2, KR - 0.05, if razem then 99 else U2 - 0.04) else stuk(gra(KR), "kop", 8, 0.8) end
		if s and not razem then
			gram(s.p, gra(U2), s.gol, s.gol - 0.04, s.gol + 2.6, { wej = 0.03 })
		elseif not s then
			miau("miau", tempo.NAPIS + 0.25)
		end
		siatka(gra(U2))
		dzwonki(tempo.NAPIS, true)
	elseif obrona == "zwykla" then
		stuk(gra(LAP) - 0.62, "skok", 4, 0.9) -- piłka odbita w górę, bramkarz skacze po nią
		stuk(gra(LAP) - 0.58, "swist", 9, 2.2, 0.5, 0.5)
		gram(p, gra(LAP), LAP, LAP - 0.04, LAP + 0.65, { wej = 0.03, wyj = 0.25 }) -- piłka w rękawicach i napis, bez deszczu monet
		gram(p, gra(LAP), LAP, LAP + 1.29, LAP + 1.90) -- zadowolony bramkarz
	else
		gram(p, gra(LAP), LAP, LAP - 0.75, 99)
		if obrona == "fala" then rekawice(gra(LAP)) end -- chlust zagłusza złapanie piłki
	end
end

---------------------------------------------------------------- odtwarzacze
local wyjscie = Instance.new("AudioDeviceOutput")
wyjscie.Name, wyjscie.Parent = "WyjscieGry", SoundService
local ogranicznik, przewod = Instance.new("AudioLimiter"), Instance.new("Wire") -- kilka dźwięków naraz nie może przesterować telefonu
ogranicznik.Name, ogranicznik.Parent = "OgranicznikGry", SoundService
przewod.SourceInstance, przewod.TargetInstance, przewod.Parent = ogranicznik, wyjscie, ogranicznik
local function odtwarzacz(nazwa, numer, plik)
	local g, k = Instance.new("AudioPlayer"), Instance.new("Wire")
	g.Name, g.Asset, g.Volume = nazwa, numer, 0
	k.SourceInstance, k.TargetInstance = g, ogranicznik
	g.Parent, k.Parent = SoundService, g
	return { a = g, bilet = 0, plik = plik }
end
local zrodlo = if NAGRANIE ~= "" then "tory" else "kotki"
local glosy, drugie, trzecie = {}, {}, {} -- tory: dwa tory pary i dwa wolne do przejęcia; kotki: kawałki na zmianę; drugie i trzecie: następne skille, krótkie dźwięki i pętle trybun
for i = 1, 5 do glosy[i] = odtwarzacz("Pojedynek" .. i, if zrodlo == "tory" then NAGRANIE else KOTKI, 1) end
if NAGRANIE2 ~= "" then
	for i = 1, 8 do
		drugie[i] = odtwarzacz("Drugie" .. i, NAGRANIE2, 2)
		table.insert(glosy, drugie[i])
	end
end
if NAGRANIE3 ~= "" then
	for i = 1, 6 do
		trzecie[i] = odtwarzacz("Trzecie" .. i, NAGRANIE3, 3)
		table.insert(glosy, trzecie[i])
	end
end
local function maDrugie() return drugie[1] ~= nil and drugie[1].a.IsReady end
local function maTrzecie() return trzecie[1] ~= nil and trzecie[1].a.IsReady end
if zrodlo == "tory" then
	task.delay(20, function() -- nagranie się nie wczytało (np. czeka na moderację): poprzednie
		if glosy[1].a.IsReady then return end
		zrodlo = "kotki"
		for i = 1, 5 do glosy[i].a.Asset = KOTKI end
	end)
end
local PULE = { -- wbudowane: nazwa → plik i ile naraz
	kop = { "action_jump_land.mp3", 3 }, krok = { "action_footsteps_plastic.mp3", 3 }, skok = { "action_jump.mp3", 2 }, ton = { "volume_slider.ogg", 6 },
	swist = { "action_falling.ogg", 1 }, huk = { "impact_explosion_03.mp3", 2 }, woda = { "impact_water.mp3", 1 },
}
for nazwa, d in PULE do
	local p = { nr = 0 }
	for i = 1, d[2] do p[i] = odtwarzacz(nazwa .. i, "rbxasset://sounds/" .. d[1]) end
	PULE[nazwa] = p
end
local function glosnosc(o, cel, czas, za) -- płynnie, żeby nic nie trzasnęło
	if o.zmiana then o.zmiana:Cancel() end
	o.zmiana = TweenService:Create(o.a, TweenInfo.new(czas, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, za or 0), { Volume = cel })
	o.zmiana:Play()
end
local function wycisz(o, czas) -- krótkie ściszenie zamiast ucięcia
	o.bilet += 1
	local moj = o.bilet
	o.ma, o.krotki, o.petla = nil, nil, nil
	glosnosc(o, 0, czas)
	task.delay(czas + 0.03, function() if o.bilet == moj then o.a:Stop() end end)
end
local function zagraj(co, sila, szybkosc, od, dl, za) -- za: za ile sekund ma zabrzmieć (planowane w zegarze miksera, niezależnie od klatek)
	local p = PULE[co]
	p.nr = p.nr % #p + 1
	local o = p[p.nr]
	if not o.a.IsReady then return end
	o.bilet += 1
	local moj = o.bilet
	if o.zmiana then o.zmiana:Cancel() end
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = sila, szybkosc or 1, od or 0
	if za then o.a:Play(SoundService:GetMixerTime() + za) else o.a:Play() end
	if dl then task.delay(dl + (za or 0), function() if o.bilet == moj then wycisz(o, 0.08) end end) end
end
local function wolny(plik) -- odtwarzacz tego nagrania, który nic nie robi; najchętniej taki, który już nie wybrzmiewa
	local o
	for _, x in glosy do
		if x.plik == plik and not x.ma and not x.krotki and not x.petla and x.a.IsReady and (not o or (o.a.IsPlaying and not x.a.IsPlaying)) then o = x end
	end
	return o
end
-- krótki dźwięk z drugiego albo trzeciego nagrania; false: nie ma go, trzeba zagrać zastępczy. sila 1 = tak głośno jak najmocniejsze uderzenia w pojedynku
local function krotki(nazwa, sila, szybkosc, za)
	local t = TORY2[nazwa] or TORY3[nazwa]
	local o = if t then wolny(if TORY2[nazwa] then 2 else 3) else nil
	if not o then return false end
	szybkosc, za = szybkosc or 1, za or 0
	o.bilet += 1
	local moj = o.bilet
	if o.zmiana then o.zmiana:Cancel() end
	o.krotki = nazwa
	o.a:Stop()
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = sila, szybkosc, t[1]
	if za > 0 then o.a:Play(SoundService:GetMixerTime() + za) else o.a:Play() end
	task.delay(za + t[2] / szybkosc + 0.12, function() if o.bilet == moj then wycisz(o, 0.05) end end) -- 0,4 s dalej w pliku zaczyna się następny
	return true
end
local function przycisz(czas, tylko, za) -- wszystko, co jeszcze wybrzmiewa z kapsuły, notatnika i trybun (albo tylko nazwy zaczynające się od `tylko`); za: za ile sekund zacząć
	local lista = {}
	for _, zestaw in { drugie, trzecie } do for _, o in zestaw do if o.krotki and (not tylko or o.krotki:sub(1, #tylko) == tylko) then table.insert(lista, { o, o.bilet }) end end end
	if not tylko then
		for _, nazwa in { "ton", "huk", "swist" } do for _, o in ipairs(PULE[nazwa]) do if o.a.IsPlaying then table.insert(lista, { o, o.bilet }) end end end
	end
	local function teraz() for _, x in lista do if x[1].bilet == x[2] then wycisz(x[1], czas) end end end -- kto w tym czasie zaczął grać co innego, temu nie przeszkadzamy
	if za and za > 0.02 then task.delay(za, teraz) else teraz() end
end

---------------------------------------------------------------- granie
local kawalki, stuki, teraz, ruch, stoi, przejecie = nil, nil, 0, 0, false, 0
local cisza = nil -- lista { od, do } w czasie gry: wtedy trybuny milczą (CISZE)
local cichoDo = 0 -- do tej chwili (os.clock) trybuny milczą: mrok przed MYTHIC
local rozruch = 0.16 -- tyle przed czasem trzeba zaplanować start, żeby odtwarzacz ruszył punktualnie; na wolnym telefonie rośnie samo
local LUZ = 0.12 -- o tyle dźwięk może się rozejść ze sceną, zanim przejmie go drugi odtwarzacz
local function ruszaj(k, g, za) -- wolny odtwarzacz staje tam, gdzie tor będzie za `za` sekund, i startuje po cichu
	local o = wolny(k.plik or 1)
	if not o then return nil end
	o.bilet += 1
	if o.zmiana then o.zmiana:Cancel() end
	o.ma, o.start, o.odch, o.zmierzone, o.skad = k, os.clock(), 0, false, k.z + g - k.od + za
	o.a:Stop()
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = 0, 1, o.skad
	o.a:Play(SoundService:GetMixerTime() + za)
	return o
end
local function cichoTeraz(g) -- → nil albo koniec ciszy, która właśnie trwa
	for _, c in if kawalki and cisza then cisza else {} do if g >= c[1] and g < c[2] then return c[2] end end
	return nil
end
local function silaTeraz(k, g) -- głośność kawałka w chwili g
	local m = 1
	for _, x in k.sily or {} do if g >= x[1] then m = x[2] end end
	return (k.sila or SILA) * m
end
function D.przygotuj(atak, obrona, gol, tempo, za) -- za: za ile sekund ruszy scena; podane z góry daje wolnemu telefonowi czas na start odtwarzaczy
	D.cisza()
	kawalki, stuki, cisza = D.plan(atak, obrona, gol, tempo, if glosy[1].a.IsReady then zrodlo else "wbudowane", maDrugie(), maTrzecie())
	teraz, ruch, stoi, przejecie = -0.001, os.clock(), false, 0
	if not za or za < 0.05 then return end
	for _, k in kawalki do
		if k.od > 0.05 then continue end
		k.o = ruszaj(k, k.od - za, za)
		if k.o then k.o.luz, k.o.a.Volume = LUZ, silaTeraz(k, 0) end
	end
end
function D.graj(g)
	if not kawalki then return end
	local zegar = os.clock()
	if g == teraz then -- scena czeka na serwer: nagranie też
		if zegar - ruch > 0.12 and not stoi then
			stoi = true
			for _, o in glosy do if o.ma then wycisz(o, 0.08) end end
			for _, k in kawalki do k.o, k.nowy = nil, nil end
		end
		return
	end
	local wraca = stoi
	stoi = false
	for _, z in stuki do
		if not z.bylo and g >= z.g - rozruch then
			z.bylo = true
			if g - z.g < 0.3 then zagraj(z.co, z.sila, z.szybkosc, z.od, z.dl, math.max(0, z.g - g)) end
		end
	end
	teraz, ruch = g, zegar
	local rozjazd = false
	for _, k in kawalki do
		if g < k.od - rozruch then continue end
		if g >= k.do_ then -- koniec kawałka. Tor też trzeba zatrzymać: w pliku 0,4 s dalej zaczyna się następny (po obronionym Inkborn Dragon było słychać okrzyk „Zero Hour”)
			for _, x in { k.o or false, k.nowy or false } do if x then wycisz(x, k.wyj or 0.12) end end
			k.o, k.nowy = nil, nil
			continue
		end
		if g > k.do_ - 0.1 then continue end
		local sila = silaTeraz(k, g)
		if not k.o then
			-- po czekaniu na serwer lepiej zagrać o 0,1 s za późno niż zgubić początek uderzenia, więc bez wyprzedzenia
			k.o = ruszaj(k, g, if wraca then 0 else rozruch)
			if k.o then
				k.o.luz = if wraca then 0.25 else LUZ
				if g < k.od + 0.1 and not k.wej then k.o.a.Volume = sila -- tor zaczyna się ciszą
				else glosnosc(k.o, sila, k.wej or 0.05, if wraca then 0.04 else rozruch) end
			end
			k.gra = sila
			continue
		end
		if sila ~= (k.gra or k.sila or SILA) then
			k.gra = sila
			glosnosc(k.o, sila, 0.08)
		end
		local o, od = k.nowy or k.o, k.z + g - k.od
		if k.nowy and (k.nowy.a.TimePosition > k.nowy.skad + 0.01 or not k.o.a.IsPlaying) then -- nowy już gra: przejmuje w 0,06 s
			glosnosc(k.nowy, sila, 0.06)
			wycisz(k.o, 0.06)
			k.o, k.nowy = k.nowy, nil
		elseif zegar - o.start > rozruch + 0.1 then
			local d = o.a.TimePosition - od
			o.odch = if o.zmierzone then o.odch + (d - o.odch) * 0.12 else d
			o.zmierzone = true
			if not k.nowy and (math.abs(o.odch) > o.luz or not o.a.IsPlaying) and zegar - o.start > 0.6 then rozjazd = true end
		end
	end
	if rozjazd and zegar - przejecie > 1.2 then
		przejecie = zegar
		for _, k in kawalki do
			if k.o and not k.nowy then
				if k.o.odch < -0.05 and k.o.odch > -0.4 then rozruch = math.clamp(rozruch - k.o.odch, 0.16, 0.45) end -- ten telefon startuje wolniej
				k.nowy = ruszaj(k, g, rozruch)
				if k.nowy then k.nowy.luz = LUZ end
			end
		end
	end
end
function D.cisza()
	if kawalki then for _, k in kawalki do k.o, k.nowy = nil, nil end end
	kawalki, stuki = nil, nil
	for _, o in glosy do if o.ma then wycisz(o, 0.3) end end -- koniec toru wybrzmiewa, nie urywa się; dłużej nie można, bo 0,4 s za nim leży w pliku następny
	if PULE.swist[1].a.IsPlaying then wycisz(PULE.swist[1], 0.05) end
end

---------------------------------------------------------------- boisko
function D.poziom(i) -- nowy poziom mocy: ten sam dźwięk coraz wyżej
	zagraj("ton", 0.8, 0.8 + 0.3 * i)
end
local noga = 0
function D.dotyk(sila) -- łapa trąca piłkę: jeden z czterech kroków w nagraniu, trochę inna wysokość
	noga = noga % 4 + 1
	zagraj("krok", 0.9 * sila, 0.85 + 0.2 * math.random(), 0.6 * (noga - 1), 0.12)
end
function D.kop(sila) -- mocne kopnięcie: trening, wykop obrońcy
	zagraj("kop", 6 * sila, 1.15 + 0.2 * math.random())
	zagraj("huk", 0.25 * sila, 2.4, 0.04, 0.14)
end
-- próba przy bramce: "kolo" (pojawia się), "traf" (z każdym kolejnym trafieniem z rzędu wyżej), "zlote" (podwójne kopnięcie), "pudlo"
local STOPNIE = { 0, 2, 4, 7, 9 } -- półtony, które w każdej kolejności brzmią zgodnie
function D.proba(co, seria)
	if co == "traf" then
		local n = math.clamp(seria or 1, 1, 9) - 1
		local w = 2 ^ ((STOPNIE[n % 5 + 1] + 12 * (n // 5)) / 12)
		zagraj("kop", 5, 1.7)
		for i, x in { 1, 1.26, 1.5, 2 } do zagraj("ton", 0.34 + 0.06 * i, w * x, 0, nil, 0.055 * (i - 1)) end
	elseif co == "kolo" then
		zagraj("ton", 0.24, 1, 0, 0.1)
		zagraj("ton", 0.24, 1.5, 0, 0.12, 0.09)
	elseif co == "zlote" then
		zagraj("ton", 0.13, 2.24, 0, 0.12)
	else
		zagraj("krok", 1.1, 0.7, 0, 0.12)
	end
end

---------------------------------------------------------------- okna
local GAMA = { 1, 1.125, 1.26, 1.5, 1.68, 2 } -- pentatonika: dowolna kolejność brzmi zgodnie
local function nuty(sila, odstep, za, lista, ile)
	for i = 1, math.min(ile or #lista, #lista) do zagraj("ton", sila, lista[i], 0, nil, za + odstep * (i - 1)) end
end
function D.kup() -- zakup: brzdęk i dwie nuty w górę
	zagraj("krok", 1.6, 1.8, 0, 0.1)
	nuty(0.55, 0.08, 0, { 1.5, 2, 2.52 })
end
local listekOd = 0
function D.koniczynka(i) -- mała koniczynka wpada w licznik: krótka nuta, z każdą kolejną wyżej (i od 1)
	local teraz2 = os.clock()
	if teraz2 - listekOd < 0.045 then return end -- dwie w tej samej chwili brzmią jak jedna
	listekOd = teraz2
	local n = math.clamp(i or 1, 1, 14) - 1
	zagraj("ton", 0.22, 1.1 * GAMA[n % 5 + 1] * 2 ^ (n // 5), 0, 0.07)
end

---------------------------------------------------------------- rzadkości 1–8: wspólny język kapsuły i notatnika
-- Awans to zawsze ta sama figura „da-da-DAA”, za każdym razem wyżej i mocniej (stopnie C, D, F, G). G zostawia pytanie: rozwiązuje je fanfara wyniku albo MYTHIC,
-- jedyne miejsce w grze z chórem, wielkim dzwonem i wybuchem gwiazdy naraz. Nagrania: swiat/strzaly_dzwiek/{pojedyncze,synteza}.py.
local STOPIEN = { [2] = 1.335, [3] = 1.498, [4] = 1.782, [5] = 2.0 } -- wysokość pierwszej nuty z wbudowanego dźwięku
local SILA_AWANSU = { [2] = 0.35, [3] = 0.45, [4] = 0.58, [5] = 0.78 }
local function awans(k, za, ile) -- ile: o ile ciszej (notatnik)
	if krotki("awans" .. k, SILA_AWANSU[k] * ile, 1, za) then return end
	local r, s = STOPIEN[k], (0.20 + 0.06 * k) * ile
	for i, m in { 1, 1.5, 2 } do zagraj("ton", s * (0.5 + 0.2 * i), r * m, 0, if i < 3 then 0.12 else nil, za + 0.075 * (i - 1)) end
	if k >= 4 then zagraj("ton", 0.6 * s, 0.5 * r, 0, nil, za + 0.15) end
	if k >= 4 then zagraj("huk", 0.07 * k * ile, 1.5 - 0.1 * k, 0.04, 0.5, za + 0.15) end
end
local iskry = 0 -- numer ostatniej zastępczej fanfary: jej iskry nie grają, gdy zaczęło się już coś następnego
local function legenda(za, m) -- szósta klasa; m: wysokość zastępczych dźwięków, gdy udają siódmą albo ósmą
	m = m or 1
	if m == 1 and krotki("mythic", 1.12, 1, za) then return end
	zagraj("kop", 5, 0.75 * m, 0, nil, za)
	zagraj("huk", 0.65, 0.55 * m, 0.04, 2.2, za)
	nuty(0.40, 0.012, za, { 0.667 * m, 1.335 * m, 2 * m, 2.67 * m })
	iskry += 1
	local moje = iskry
	task.delay(za + 0.7, function() if iskry == moje then nuty(0.18, 0.11, 0, { 5.34, 4, 3.36, 4, 5.34, 4 }) end end)
end

-- DIVINE (7): figura oktawę wyżej, anielski chór i fanfara słońca. SECRET (8): figura wspak i w dół, serce, niski chór, i dopiero po 1,5 s jasny powrót.
-- Bez trzeciego nagrania: DIVINE to fanfara MYTHIC wyżej, z dzwoneczkami w górę, a SECRET niżej, z ciężkim uderzeniem i nutami w dół
local function boska(za)
	if krotki("divine", 1.15, 1, za) then return end
	if not krotki("mythic", 0.95, 1.26, za) then return legenda(za, 1.26) end
	nuty(0.26, 0.07, za + 0.10, { 2, 2.52, 3, 4, 5.04 })
end
local function tajna(za)
	if krotki("secret", 1.2, 1, za) then return end
	if not krotki("mythic", 0.80, 0.80, za) then return legenda(za, 0.80) end
	zagraj("huk", 0.35, 0.50, 0.04, 2.4, za)
	krotki("lomot3", 0.45, 0.84, za)
	nuty(0.24, 0.10, za + 0.16, { 4, 3, 2, 1.5, 1 })
end
local function swit(za) -- przed DIVINE (0,78 s): z każdym klockiem kolumny nuta wyżej
	iskry += 1
	if krotki("swit", 0.75, 1, za) then return end
	zagraj("swist", 1.6, 1.2, 0.5, 0.7, za)
	for i, x in { 1, 1.5, 2, 3, 4 } do zagraj("ton", 0.14 + 0.03 * i, 1.335 * x, 0, 0.07, za + 0.05 + 0.12 * i) end
end

---------------------------------------------------------------- kapsuła: nazwy i liczby daje Otwieranie.luau (o.CH.dzwieki)
local SZARPNIECIE = { { 1.8, 0.75 }, { 2.4, 0.92 }, { 3.2, 1.12 } } -- głośność, wysokość
local POCZATEK = { -- bramkarz i piłka, zanim zacznie się kapsuła: { co, siła, szybkość, od, długość, za ile }
	podnosi = { { "krok", 1.1, 0.95, 0, 0.12 }, { "skok", 0.35, 0.8, 0, 0.16, 0.10 } },
	unosi = { { "ton", 0.30, 1.0 }, { "ton", 0.30, 1.5, 0, nil, 0.12 } },
	zamach = { { "swist", 0.30, 1.7, 0.1, 0.24 } },
	rzut = { { "kop", 1.6, 1.15 }, { "skok", 0.7, 1.25, 0, 0.25 } },
	odbicie = { { "kop", 1.5, 1.35 }, { "krok", 1.0, 0.8, 0, 0.12 } },
	ladowanie = { { "kop", 2.2, 0.95 }, { "krok", 1.6, 0.7, 0, 0.14 } },
}
-- popisy zwierzaków: nazwa gestu z tabeli POPIS w Otwieranie.luau → { nagranie, siła, szybkość }, a potem dźwięki wbudowane { co, siła, szybkość, od, długość, za ile }.
-- `sam`: wbudowane grają tylko wtedy, gdy nagrania nie ma. W dalszych wpisach też może stać nazwa krótkiego nagrania; gdy się nie wczytało, ten wpis milczy.
local POPISY = {
	tupie = { "tupie", 0.75, 1, sam = true, { "kop", 4.5, 0.62 }, { "huk", 0.20, 1.1, 0.04, 0.3 } }, -- mamut i trex: ziemia drży
	ryk = { "ryk", 0.85, 1, sam = true, { "huk", 0.45, 0.75, 0.04, 0.8 }, { "swist", 4, 0.5, 0.5, 0.7 } },
	trabi = { "trabi", 0.75, 1, sam = true, { "ton", 0.30, 1.0, 0, 0.16 }, { "ton", 0.34, 1.5, 0, 0.30, 0.14 } },
	macha = { "macha", 0.60, 1, sam = true, { "swist", 1.4, 1.5, 0.5, 0.14 } },
	plusk = { "plusk", 0.70, 1, sam = true, { "woda", 0.6, 1.3, 0, 0.6 } },
	glitch = { "glitch", 0.50, 1, sam = true, { "ton", 0.16, 3.2, 0, 0.04 }, { "ton", 0.16, 2.1, 0, 0.04, 0.05 } },
	klapie = { "laduje", 0.45, 1.05, { "krok", 1.8, 0.6, 0, 0.14, 0.03 } }, -- mors na brzuch
	laduje = { "laduje", 0.36, 1.2, { "kop", 1.6, 1.0 } },
	skok = { { "skok", 0.8, 1.05, 0, 0.25 } },
	wyskok = { "plusk", 0.45, 1.35, { "skok", 0.7, 1.2, 0, 0.25 } },
	stopien = { { "ton", 0.26, 1.5, 0, 0.14 }, { "krok", 0.9, 1.6, 0, 0.06 } },
	piers = { { "krok", 2.0, 0.55, 0, 0.12 }, { "kop", 1.6, 0.8 } }, -- yeti bije się w pierś
	kly = { { "ton", 0.22, 2.52 } }, blysk = { { "ton", 0.22, 3.0 }, { "ton", 0.22, 4.0, 0, nil, 0.06 } }, rog = { { "ton", 0.24, 2.0 }, { "ton", 0.24, 3.0, 0, nil, 0.07 }, { "ton", 0.24, 4.0, 0, nil, 0.14 } },
	snieg = { { "krok", 1.0, 1.9, 0, 0.08 }, { "krok", 0.9, 2.1, 0.6, 0.08, 0.09 }, { "krok", 0.7, 2.3, 1.2, 0.08, 0.18 } },
	runo = { { "krok", 1.1, 1.3, 0, 0.09 }, { "krok", 1.0, 1.4, 0.6, 0.09, 0.09 }, { "krok", 0.8, 1.5, 1.2, 0.09, 0.18 } },
	biegnie = { { "krok", 0.9, 2.0, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.10 }, { "krok", 0.9, 2.2, 1.2, 0.05, 0.20 }, { "krok", 0.9, 2.3, 1.8, 0.05, 0.30 } },
	hamuje = { { "swist", 1.2, 2.6, 0.5, 0.12 }, { "krok", 1.3, 1.1, 0, 0.10 } }, uszy = { { "krok", 0.6, 2.4, 0, 0.04 }, { "krok", 0.6, 2.4, 0.6, 0.04, 0.07 }, { "krok", 0.6, 2.4, 1.2, 0.04, 0.14 } },
	taniec = { { "ton", 0.20, 1.5, 0, 0.09 }, { "ton", 0.20, 2.0, 0, 0.09, 0.12 }, { "krok", 0.9, 1.6, 0, 0.06 } }, obrot = { { "swist", 1.6, 1.9, 0.5, 0.3 } },
	czai = { { "swist", 0.8, 0.9, 0.5, 0.25 } }, kopyto = { { "krok", 1.6, 1.0, 0, 0.08 }, { "krok", 1.6, 0.95, 0.6, 0.08, 0.13 } }, taran = { { "swist", 1.8, 2.0, 0.5, 0.18 } }, stop = { { "kop", 4.0, 0.85 }, { "krok", 1.8, 0.7, 0, 0.14 } },
	wdech = { "wdech", 0.45, 0.8, sam = true, { "swist", 1.2, 1.3, 0.5, 0.25 } }, deba = { { "swist", 1.2, 1.2, 0.5, 0.25 } },
	glowa = { { "skok", 0.5, 0.9, 0, 0.14 }, { "ton", 0.16, 1.26, 0, 0.08 } }, meander = { { "ton", 0.20, 2.0 }, { "ton", 0.20, 2.52, 0, nil, 0.07 }, { "ton", 0.20, 3.0, 0, nil, 0.14 }, { "ton", 0.20, 4.0, 0, nil, 0.21 } },
	-- trzy sekretne: akty dłuższe od popisów, więc każdy gest ma tu cięższy dźwięk
	otchlan = { "mrok", 0.60, 0.70, { "huk", 0.25, 0.55, 0.04, 1.2 } }, -- aksolotl: w murawie otwiera się czarna woda
	nurkuje = { "plusk", 0.80, 0.62, { "kop", 3.0, 0.60 }, { "woda", 0.5, 0.7, 0, 0.8 } },
	wynurza = { "plusk", 0.30, 1.60, { "ton", 0.16, 1.5, 0, 0.09, 0.10 }, { "ton", 0.16, 1.89, 0, 0.12, 0.24 } }, -- same oczy nad taflą: dwie nuty jak pytanie
	fontanna = { "plusk", 0.85, 0.85, { "lomot3", 0.60, 1.05 }, { "skok", 0.8, 0.8, 0, 0.3 }, { "ton", 0.24, 2.0, 0, nil, 0.10 }, { "ton", 0.24, 3.0, 0, nil, 0.17 }, { "ton", 0.24, 4.0, 0, nil, 0.24 } },
	skrzela = { "korona", 0.55, 1.26, { "ton", 0.18, 4.0 }, { "ton", 0.18, 5.04, 0, nil, 0.06 }, { "ton", 0.18, 6.0, 0, nil, 0.12 } },
	planeta = { { "ton", 0.26, 1.0, 0, 0.16 }, { "ton", 0.18, 2.0, 0, 0.12, 0.05 }, { "krok", 0.8, 1.5, 0, 0.07 } }, -- kapibara: każda następna planeta wyżej
	rozped = { "wstecz", 0.50, 0.95, { "swist", 1.0, 0.8, 0.5, 1.2, 0.3 } }, -- układ rozkręca się aż do ciszy przed wybuchem
	wciaga = { "zbiera", 0.80, 0.80, sam = true, { "swist", 2.0, 2.4, 0.5, 0.4 } },
	supernowa = { "lomot3", 0.90, 0.88, { "wynik8", 0.70, 1, 0, nil, 0.06 }, { "huk", 0.55, 0.60, 0.04, 2.0 }, { "ton", 0.26, 2.0, 0, nil, 0.03 }, { "ton", 0.26, 3.0, 0, nil, 0.05 }, { "ton", 0.26, 5.04, 0, nil, 0.07 } },
	mruga = { { "krok", 0.8, 2.4, 0, 0.04 }, { "krok", 0.7, 2.2, 0.6, 0.04, 0.12 } }, -- cała reakcja kapibary: dwa ciche klapnięcia powiek
	wzbija = { "macha", 0.80, 0.70, { "skok", 0.7, 0.7, 0, 0.3 }, { "swist", 1.6, 0.9, 0.5, 0.35 } }, -- smok: ciężkie skrzydła
	gasnie = { "mrok", 0.80, 1.20, sam = true, { "swist", 3.0, 0.6, 0.5, 0.62 } }, -- milknie dokładnie wtedy, gdy zapala się korona
	korona = { "korona", 0.85, 0.75, { "awans7", 0.55, 1 }, { "huk", 0.30, 0.8, 0.04, 1.0 }, { "ton", 0.22, 1.335, 0, nil, 0.02 }, { "ton", 0.22, 2.0, 0, nil, 0.04 }, { "ton", 0.22, 4.0, 0, nil, 0.06 } },
	smoczy = { "ryk", 1.0, 0.72, { "lomot3", 0.55, 0.80 }, { "huk", 0.50, 0.55, 0.04, 1.6 } },
}
local wdechOd = -9 -- lewek bierze przed rykiem wdech, a trex nie: ten sam „ryk” gra wtedy wyżej
local planetaOd, planetaNr = -9, 0 -- planety kapibary wchodzą po kolei, każda o stopień wyżej
function D.kapsula(co, ile, u, za) -- ile: klasa, numer szarpnięcia albo wielkości; za: za ile sekund ma zabrzmieć
	za = za or 0
	if POCZATEK[co] then
		for _, d in POCZATEK[co] do zagraj(d[1], d[2], d[3], d[4], d[5], za + (d[6] or 0)) end
		return
	end
	if co == "popis" then
		local d = POPISY[ile]
		if not d then return end
		local maly = ile == "ryk" and os.clock() - wdechOd < 1
		if ile == "wdech" then wdechOd = os.clock() end
		local wys = if maly then 1.4 else 1
		if ile == "planeta" then
			planetaNr = if os.clock() - planetaOd < 1 then planetaNr % #GAMA + 1 else 1
			planetaOd, wys = os.clock(), GAMA[planetaNr]
		end
		local nagrany = type(d[1]) == "string" and krotki(d[1], d[2] * (if maly then 0.75 else 1), d[3] * (if maly then 1.45 else 1), za)
		for _, x in d do
			if type(x) ~= "table" or nagrany and d.sam then continue end
			if PULE[x[1]] then zagraj(x[1], x[2], x[3] * wys, x[4], x[5], za + (x[6] or 0)) else krotki(x[1], x[2], x[3], za + (x[6] or 0)) end
		end
		return
	end
	local n = math.floor(tonumber(ile) or 1)
	local klasa, nr = math.clamp(n, 1, 6), math.clamp(n, 1, 3)
	local szcz = math.clamp(n, 1, 6) -- szczebel wielkości 1–6; dla 4–6 te same nagrania grają niżej albo wyżej, z dodatkami
	if co == "drga" then -- trzy szarpnięcia, każde mocniejsze i wyższe
		local s = SZARPNIECIE[nr]
		zagraj("krok", s[1], s[2], 0, 0.12, za)
		zagraj("krok", 0.7 * s[1], 1.15 * s[2], 0.6, 0.10, za + 0.09) -- kapsuła odbija się z powrotem
		if nr == 3 then zagraj("huk", 0.2, 2.6, 0.04, 0.14, za) end
	elseif co == "cisza" then -- światło wraca do środka, potem nic aż do otwarcia
		if not krotki("wdech", 0.55, 1, za) then zagraj("swist", 1.6, 2.6, 0.5, 0.2, za) end
	elseif co == "otwarcie" then -- zawsze takie samo: tu gracz nie może jeszcze usłyszeć, co wylosował
		zagraj("huk", 0.30, 2.0, 0.04, 0.35, za)
		zagraj("kop", 4, 1.7, 0, nil, za)
		krotki("otwarcie", 0.6, 1, za)
	elseif co == "awans" then -- orb wskakuje na klasę 2–8
		if n >= 8 then tajna(za) elseif n == 7 then boska(za) elseif klasa == 6 then legenda(za) elseif klasa > 1 then awans(klasa, za, 1) end
	elseif co == "mrok" then -- przed MYTHIC i SECRET wszystko milknie, trybuny też, a z ciszy narasta pomruk (0,81 s)
		przycisz(0.12)
		iskry += 1
		cichoDo = os.clock() + za + 0.8
		if not krotki("mrok", 0.8, 1, za) then
			zagraj("swist", 5, 0.6, 0.5, 0.76, za)
			for i = 1, 5 do zagraj("krok", 0.7 + 0.35 * i, 0.5 + 0.05 * i, 0.6 * (i % 4), 0.12, za + 0.15 * i) end
		end
	elseif co == "zapowiedz" then -- tylko sekretne zwierzaki, już po awansie na SECRET: otwiera się kocie oko (1,3 s), szuka, a gdy patrzy na gracza, bije serce
		cichoDo = os.clock() + za + 1.3
		krotki("pytajnik", 0.55, 0.70, za)
		zagraj("ton", 0.20, 0.75, 0, 0.30, za)
		zagraj("ton", 0.20, 0.80, 0, 0.30, za + 0.34)
		if not krotki("serce", 0.95, 0.9, za + 0.86) then
			zagraj("kop", 3.5, 0.6, 0, nil, za + 0.86)
			zagraj("kop", 3, 0.68, 0, nil, za + 1.08)
		end
	elseif co == "swit" then -- przed DIVINE: fanfara MYTHIC cichnie i coś jeszcze się wspina
		przycisz(0.25)
		swit(za)
	elseif co == "tasma" then -- jedno tyknięcie przesuwającej się taśmy
		zagraj("ton", 0.22 + 0.10 * (u or 0), 1.5 * 2 ^ (u or 0.7), 0, 0.05, za)
	elseif co == "wynik" then -- bańka pęka; fanfara rusza dopiero z lądowaniem zwierzaka, więc go nie zagłusza
		zagraj("skok", 0.9, 1.6, 0, 0.12, za)
		if n >= 7 and krotki("wynik" .. math.min(n, 8), 0.70, 1, za + 0.27) then return end
		if not krotki("wynik" .. klasa, 0.40 + 0.06 * klasa, 1, za + 0.27) then nuty(0.34 + 0.04 * klasa, 0.085, za + 0.27, { 1.335, 2, 2.67, 3.36, 4, 5.34 }, math.min(6, klasa + 1)) end
		if n >= 7 then nuty(0.20, 0.07, za + 0.45, if n == 7 then { 4, 5.04, 6 } else { 1, 1.5, 2, 3 }) end
	elseif co == "nadyma" then -- SMALL wciąga powietrze, coraz wyżej (0,42 s)
		krotki("wdech", 0.45, 0.72, za)
		for i = 0, 4 do zagraj("ton", 0.10 + 0.02 * i, 1.5 * 1.09 ^ i, 0, 0.05, za + 0.08 * i) end
	elseif co == "pyk" then -- SMALL: „pyk” i śmieszny zjazd w dół
		zagraj("ton", 0.42, 3.4, 0, 0.06, za)
		zagraj("skok", 0.8, 1.9, 0, 0.14, za)
		for i, x in { 2.8, 2.4, 2.05, 1.75 } do zagraj("ton", 0.22 - 0.03 * i, x, 0, 0.05, za + 0.05 + 0.055 * i) end
	elseif co == "laduje" then -- im rzadszy, tym cięższy
		przycisz(0.3, if n == 8 then "secret" else "divine") -- ogon fanfary ustępuje miejsca lądowaniu
		local nagrany = krotki("laduje", if n > 6 then 0.70 else 0.36 + 0.08 * klasa, 1.12 - 0.04 * klasa, za)
		zagraj("kop", (3.2 + 0.7 * klasa) * (if nagrany then 0.5 else 1), 1.15 - 0.06 * klasa, 0, nil, za)
		if klasa >= 3 then zagraj("huk", 0.05 * klasa, 2.0 - 0.15 * klasa, 0.04, 0.2 + 0.05 * klasa, za) end
		if not nagrany then zagraj("krok", 1.6 + 0.2 * klasa, 0.7, 0, 0.14, za) end
	elseif co == "nabiera" then -- „czy będzie jeszcze większy?”: przysiada, a nuty drżą i pną się; każdy szczebel zaczyna wyżej i trwa dłużej
		local ile = 3 + szcz
		krotki("wdech", 0.32 + 0.05 * szcz, math.max(0.40, 1.05 - 0.13 * szcz), za)
		for i = 0, ile - 1 do zagraj("ton", 0.07 + 0.09 * i / ile, 1.12 ^ (szcz - 1) * 1.07 ^ i, 0, 0.05, za + (0.18 + 0.07 * szcz) * i / ile) end
	elseif co == "rosnie" then -- wybija się w kolejną wielkość: coraz wyżej
		if not krotki("rosnie", 0.32 + 0.05 * szcz, 1.19 ^ (szcz - 1), za) then
			zagraj("skok", 0.7 + 0.12 * szcz, 0.8 + 0.15 * szcz, 0, 0.16, za)
			zagraj("ton", 0.30, 1.335 * 1.19 ^ szcz, 0, 0.10, za)
		end
	elseif co == "lomot" then -- spada całym ciężarem i pada nazwa: uderzenie coraz niżej, akord coraz wyżej
		if not krotki("lomot" .. nr, if szcz == 6 then 0.80 else 0.66 + 0.10 * nr, if szcz > 3 then 1.08 - 0.09 * (szcz - 3) else 1, za) then
			zagraj("kop", 6.5, 1.0 - 0.09 * szcz, 0, nil, za)
			zagraj("huk", 0.22 + 0.10 * nr, 1.45 - 0.16 * szcz, 0.04, 0.3 + 0.2 * szcz, za)
		end
		local w = 2 ^ (({ 0, 2, 4, 7, 9, 12 })[szcz] / 12)
		for i, x in { 1, 1.26, 1.5, 2 } do if i <= 2 + szcz // 2 then zagraj("ton", 0.15 + 0.02 * szcz, 1.335 * w * x, 0, nil, za + 0.03 + 0.045 * (i - 1)) end end
		if szcz == 4 then for i = 1, 3 do zagraj("krok", 2.2 - 0.4 * i, 0.55, 0.6 * i, 0.14, za + 0.07 * i) end -- TITANIC: pęka ziemia
		elseif szcz == 5 then nuty(0.15, 0.06, za + 0.25, { 4, 5.04, 6, 8 }) -- GALACTIC: gwiazdy
		elseif szcz == 6 then krotki("mythic", 0.68, 1.12, za + 0.05) end -- INFINITE: największy finał kapsuły
	elseif co == "wariant" then -- fala koloru; ile: 1 gold, 2 rainbow, 3 diamond, 4 emerald, 5 ruby
		local moc = math.clamp(n, 1, 5)
		if not krotki("wariant", 0.52 + 0.03 * moc, 0.94 + 0.03 * moc, za) then nuty(0.24, 0.045, za, { 1.5, 2, 2.52, 3, 4, 5.04 }) end
		if moc >= 4 then -- z ziemi wychodzą kryształy
			krotki("korona", 0.35 + 0.08 * moc, if moc == 5 then 0.89 else 1.12, za + 0.32)
			for i = 1, 2 * moc - 5 do zagraj("krok", 1.4, 1.2 + 0.15 * i, 0.6 * (i % 4), 0.08, za + 0.30 + 0.05 * i) end
		end
	elseif co == "skok" then
		zagraj("skok", 0.8, 1.15, 0, 0.25, za)
	end
end

---------------------------------------------------------------- notatnik; klasa 1–8 = rzadkość skilla (przy kartce: barwa tej kartki)
-- D.notatnik(co, klasa, i); woła Interfejs/Ksiega.luau, każde dokładnie w chwili, w której to widać. Kolejno:
--   początek "budzi" | "skok" | "lapie" | "otwiera"; bęben "kartka" (szelest) | "barwa" (nuta, gdy zmienia się światło; i = 0: wspinaczka) | "staje";
--   "waha" (kartka drży w pół drogi; klasa: szczebel, z którego się wyrywa) | "cisza" (świat gaśnie) | "peka" (6: złoto pęka i z ciszy narasta pomruk; 7: czerwień pęka i wspina się świt);
--   strzał "wciaga" | "wybuch" | "godlo" (kostki zderzają się w godło) | "baner" | "litera" | "korona" (od MYTHIC: tabliczka siada na banerze);
--   SECRET (klasa zawsze 8): "rysa" (i 1–3) | "rozpad" | "wstecz" (i 1–15: strony lecą wstecz, 2 s) | "pytajnik" (i 1–3) | "zbiera" | "znak" (i 1–4), "cisza" po kartkach i przed wybuchem
--   finał "liczba" | "zarowki" | "final" | "ziemia" (i: która fala kostek); "zamyka"
-- Napięcie rośnie wysokością i gęstością, a nie głośnością: szybkie kartki ledwo szeleszczą, dopiero wspinaczka śpiewa tą samą figurą co kapsuła, a przed wybuchem jest cisza.
-- Rzadszy skill brzmi bogaciej (więcej nut, głębszy wybuch), a tylko trochę głośniej. Naraz słychać najwyżej sześć dźwięków.
local NUTA_KLASY = { 1, 1.125, 1.26, 1.5, 1.68, 2, 2.25, 2.52 } -- każda rzadkość ma swoją nutę: światło i dźwięk wspinają się razem
local ZNAKI = { 1, 1.26, 1.5, 2 }
local DO_WYBUCHU = { 0.26, 0.30, 0.36, 0.42, 0.50, 0.74, 0.80, 0.62 } -- od prawdziwej barwy do wybuchu (FINAL.cisza w Notatnik.luau); „cisza” przychodzi 0,08 s po barwie
local tykOd, nutaOd = 0, 0
local STALE = { -- { co, siła, szybkość, od, długość, za ile }
	budzi = { { "krok", 0.8, 1.9, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.06 }, { "krok", 1.0, 2.3, 1.2, 0.05, 0.12 } }, -- drży pod pachą
	skok = { { "skok", 0.45, 1.35, 0, 0.22 } },
	lapie = { { "kop", 2.2, 1.5 }, { "krok", 0.8, 1.5, 0.6, 0.05, 0.07 }, { "krok", 1.0, 1.8, 1.2, 0.05, 0.13 } }, -- w łapkach i jeszcze się szarpie
	otwiera = { { "kop", 3.2, 1.9 }, { "krok", 1.5, 1.2, 0, 0.09 }, { "ton", 0.24, 1.26, 0, 0.14, 0.03 }, { "ton", 0.24, 1.88, 0, 0.18, 0.10 } }, -- klap i dwie nuty w górę
	wciaga = { { "swist", 1.8, 2.8, 0.5, 0.13 } }, -- literki wpadają do książki; milknie przed wybuchem
	zamyka = { { "kop", 2.0, 1.7 }, { "krok", 1.2, 1.0, 0, 0.09 }, { "ton", 0.18, 1.88, 0, 0.10, 0.16 }, { "ton", 0.18, 2.52, 0, 0.12, 0.26 } }, -- klap i światło wpada w kotka
}
local function staje6() -- bęben stanął na MYTHIC
	zagraj("kop", 5, 1.35)
	zagraj("huk", 0.5, 1.0, 0.04, 0.5)
	if not krotki("awans5", 1, 1.335) then nuty(0.45, 0.05, 0, { 2.67, 4, 5.34 }) end
end
function D.notatnik(co, klasa, i)
	klasa = math.clamp(math.floor(tonumber(klasa) or 1), 1, 8)
	local do6 = math.min(klasa, 6) -- głośności i ciężar rosną do MYTHIC; wyżej różni się już sam dźwięk
	i = i or 0
	if STALE[co] then
		for _, x in STALE[co] do zagraj(x[1], x[2], x[3], x[4], x[5], x[6]) end
	elseif co == "kartka" then -- i: która kartka; sam szelest
		if os.clock() - tykOd < 0.06 then return end -- przyspieszone kartki nie terkoczą
		tykOd = os.clock()
		zagraj("krok", 1.0, 1.7 + 0.05 * math.min(i, 12), 0.6 * (i % 4), 0.06)
	elseif co == "barwa" then -- i: która kartka na oślep, coraz pewniej; 0: szczebel wspinaczki, wyżej i dłużej
		if os.clock() - nutaOd < 0.06 then return end
		nutaOd = os.clock()
		if i > 0 then
			zagraj("ton", 0.09 + 0.010 * math.min(i, 7), 0.95 * NUTA_KLASY[klasa], 0, 0.07)
		elseif klasa == 6 then
			staje6() -- szósty szczebel w drodze do DIVINE brzmi dokładnie jak MYTHIC: nie wiadomo, że to nie koniec
		elseif klasa == 1 or klasa > 6 then
			zagraj("ton", 0.24 + 0.035 * do6, 1.9 * NUTA_KLASY[klasa], 0, 0.16)
		else
			awans(klasa, 0, 0.75)
		end
	elseif co == "waha" then -- drży coraz szybciej, a nuta czeka
		for i, s in { 0, 0.10, 0.18, 0.25, 0.31 } do
			zagraj("krok", 0.8 + 0.15 * i, 1.5 + 0.08 * i, 0.6 * (i % 4), 0.05, s)
			zagraj("ton", 0.07 + 0.02 * i, 0.95 * NUTA_KLASY[klasa] * (1 + 0.012 * i), 0, 0.05, s)
		end
	elseif co == "staje" then -- bęben stanął na prawdziwej rzadkości
		if klasa == 8 then -- wszystkie znaki wiszą w ciszy: jedno uderzenie serca
			if not krotki("serce", 0.9) then
				zagraj("kop", 3.5, 0.6)
				zagraj("kop", 3, 0.68, 0, nil, 0.21)
			end
			return
		end
		if klasa == 6 then return staje6() end
		zagraj("kop", 5, 1.35)
		if klasa == 1 then zagraj("ton", 0.34, 1.9, 0, 0.14)
		elseif klasa < 6 then awans(klasa, 0, 1)
		else
			zagraj("huk", 0.5, 0.9, 0.04, 0.5)
			if not krotki("awans7", 1) then nuty(0.45, 0.05, 0, { 3, 4, 5.34, 6 }) end
		end
	elseif co == "cisza" then -- „DAA” jeszcze wybrzmiewa, a ostatnie 0,05 s przed wybuchem nie gra nic
		przycisz(0.12, nil, DO_WYBUCHU[klasa] - 0.25)
	elseif co == "peka" and klasa >= 7 then
		przycisz(0.30) -- figura szóstego szczebla zdąży wybrzmieć
		zagraj("kop", 4, 1.4)
		swit(0)
	elseif co == "rysa" then -- coś jest nie tak: baner pęka, za każdym razem wyżej
		if not krotki("rysa", 0.55 + 0.10 * i, 0.84 + 0.12 * i) then
			zagraj("krok", 2.2, 1.5 + 0.2 * i, 0.6 * (i % 4), 0.08)
			zagraj("ton", 0.30, 1.89 * 1.12 ^ i, 0, 0.12)
		end
	elseif co == "rozpad" then -- zwykły wynik przestaje istnieć, a z nim jego muzyka
		przycisz(0.05)
		if not krotki("rozpad", 1) then
			zagraj("huk", 0.6, 0.8, 0.04, 1.2)
			zagraj("kop", 5, 0.8)
			nuty(0.26, 0.07, 0.05, { 4, 3, 2.24, 1.5, 1 })
		end
	elseif co == "wstecz" then -- czas się cofa: jeden długi, wspinający się dźwięk na wszystkie kartki i szelest każdej
		if i == 1 and not krotki("wstecz", 0.75) then zagraj("swist", 3, 0.5, 0.2, 1.9) end
		zagraj("krok", 0.9 + 0.03 * i, 2.3 - 0.06 * i, 0.6 * (i % 4), 0.05)
	elseif co == "pytajnik" then -- trzy złote „?”: nuty, które się nie rozwiązują
		if not krotki("pytajnik", 0.65, 1.19 ^ (i - 1)) then
			zagraj("ton", 0.34, 1.335 * 1.19 ^ (i - 1))
			zagraj("krok", 1.6, 0.9, 0, 0.1)
		end
	elseif co == "zbiera" then
		if not krotki("zbiera", 0.7) then zagraj("swist", 2.4, 1.6, 0.5, 0.36) end
	elseif co == "znak" then -- znak nazwy staje na środku: kocioł i misa, z każdym znakiem wyżej
		if not krotki("znak", 0.75 + 0.06 * i, ({ 0.75, 0.84, 1, 1.125 })[math.clamp(i, 1, 4)]) then
			zagraj("kop", 5 + 0.5 * i, 0.7 + 0.05 * i)
			zagraj("huk", 0.16 + 0.05 * i, 1.2, 0.04, 0.3)
			zagraj("ton", 0.40, 0.75 * ZNAKI[math.clamp(i, 1, 4)])
		end
	elseif co == "peka" then
		przycisz(0.05)
		zagraj("kop", 4, 1.1)
		if not krotki("peka", 0.95) then
			zagraj("huk", 0.55, 1.3, 0.04, 0.5)
			zagraj("swist", 5, 0.6, 0.5, 0.78, 0.05)
		end
	elseif co == "godlo" then
		if not krotki("godlo", if klasa > 6 then 0.50 else 0.34 + 0.07 * do6, 1.12 - 0.04 * klasa) then
			for i, s in { 0, 0.035, 0.075 } do zagraj("krok", 1.1 + 0.4 * i, 1.6 - 0.2 * i, 0.6 * (i % 4), 0.08, s) end
			zagraj("kop", 3 + 0.4 * do6, 1.2, 0, nil, 0.075)
		end
	elseif co == "korona" then
		if not krotki("korona", 0.85, if klasa == 7 then 1.19 elseif klasa == 8 then 0.84 else 1) then
			zagraj("kop", 6, 0.85)
			nuty(0.35, 0.05, 0, { 2, 3, 4 })
		end
	elseif co == "ziemia" then
		zagraj("krok", 1.3 + 0.15 * do6, 1.0 - 0.05 * math.min(i, 6), 0.6 * (i % 4), 0.12)
		zagraj("kop", 1.4 + 0.35 * do6, 1.35 - 0.06 * math.min(i, 6))
	elseif co == "wybuch" then
		if klasa == 8 then tajna(0)
		elseif klasa == 7 then boska(0)
		elseif klasa == 6 then legenda(0)
		else
			zagraj("huk", 0.24 + 0.025 * klasa, 2.1 - 0.22 * klasa, 0.04, 0.30 + 0.10 * klasa)
			zagraj("kop", 6, 1.05)
			zagraj("swist", 5, 2.3, 0.5, 0.24) -- baner spada, a litery przelatują obok kamery; przy MYTHIC spada dopiero po 1,95 s
		end
	elseif co == "baner" then -- klocek uderza
		zagraj("kop", 4.5 + 0.3 * do6, 0.95 - 0.04 * do6)
		zagraj("krok", 1.8, 0.7, 0, 0.12)
	elseif co == "litera" then -- i-ty znak wbija się w baner: nuta wyżej i stuk, ostatni najmocniej
		zagraj("ton", 0.36 + 0.02 * do6, 1.12 * ZNAKI[math.clamp(i, 1, 4)], 0, 0.22)
		zagraj("krok", 1.9, 1.15 + 0.08 * i, 0.6 * (i % 4), 0.09)
		if i == 4 then zagraj("kop", 3.0 + 0.4 * do6, 1.25) end
	elseif co == "liczba" then -- i: 0–1, jak blisko pełnej liczby
		zagraj("ton", 0.07 + 0.06 * i, 2.0 + 0.9 * i, 0, 0.04)
	elseif co == "zarowki" then -- mrugnięcie wszystkich naraz; pierwsze ginie w finale, więc gra dopiero od drugiego
		if i > 1 then zagraj("ton", 0.13, if i == 2 then 2.24 else 2.82, 0, 0.08) end
	elseif co == "final" then -- pełna liczba: tyle nut, ile wynosi klasa i jedna, od epickich z hukiem
		local nagrany = krotki("wynik" .. klasa, 0.34 + 0.06 * do6) or klasa > 6 and krotki("wynik6", 0.70, if klasa == 7 then 1.12 else 0.84)
		if not nagrany then nuty(0.34 + 0.03 * do6, 0.075, 0, { 1.12, 1.41, 1.68, 2.24, 2.82, 3.36 }, math.min(6, klasa + 1)) end
		if klasa >= 4 then zagraj("huk", 0.20 + 0.03 * (do6 - 3), 1.3 - 0.1 * (klasa - 4), 0.04, 0.45) end
		if klasa >= 5 and not nagrany then task.delay(0.55, nuty, 0.16, 0.15, 0, { 3.36, 2.24, 2.82, 3.78, 2.52, 3.36 }) end -- deszcz złota
	end
end

---------------------------------------------------------------- trybuny pełne kotów
-- Dwie pętle z drugiego nagrania: gwar (zawsze, gdy gracz jest na boisku) i doping (klap, klap, klap-klap-klap, „miau!”), który wchodzi razem z liczbą 0–1.
-- Tło ma być ledwo obecne: w scenie strzału gra o ponad połowę ciszej, a przed kopnięciem milknie, bo Kibice zbijają wtedy moc do zera.
-- W pliku pętla ma na końcu 0,6 s swojego początku. W tym czasie przejmuje ją drugi odtwarzacz, więc nic się nie przewija i nie ma szwu.
local ZAKLADKA = 0.6
local GWAR, DOPING = { nazwa = "trybuny_tlo", g = 0 }, { nazwa = "trybuny_doping", g = 0 }
local bylDoping, pilnuje, jekOd, hejOd = 0, false, -9, -9
local function staj(w)
	for _, o in { w.o or false, w.nast or false } do if o and o.petla == w then wycisz(o, 0.25) end end
	w.o, w.nast, w.g = nil, nil, 0
end
local function rusz(w, kiedy) -- nowy odtwarzacz pętli zaczyna jej początek w chwili `kiedy` zegara miksera
	local o = wolny(2)
	if not o then return nil end
	o.bilet += 1
	if o.zmiana then o.zmiana:Cancel() end
	o.petla = w
	o.a:Stop()
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = 0, 1, TORY2[w.nazwa][1]
	o.a:Play(kiedy)
	return o
end
local function warstwa(w, cel, dt)
	local t = TORY2[w.nazwa]
	if not t or (cel < 0.002 and w.g < 0.004) then
		if w.o then staj(w) end
		return
	end
	w.g += (cel - w.g) * (1 - math.exp(-dt * (if cel < w.g then 7 else 2.5)))
	local teraz2, dl = SoundService:GetMixerTime(), t[2] - ZAKLADKA
	if w.o and w.o.petla ~= w then w.o = nil end
	if w.nast and w.nast.petla ~= w then w.nast = nil end
	if not w.o or teraz2 > w.od + dl + ZAKLADKA then -- start albo długa przerwa w klatkach
		staj(w)
		w.od = teraz2 + 0.2
		w.o = rusz(w, w.od)
		return
	end
	local koniec = w.od + dl
	if not w.nast and teraz2 > koniec - 0.5 then w.nast = rusz(w, math.max(koniec, teraz2 + 0.16)) end
	local u = if w.nast then math.clamp((teraz2 - koniec) / (ZAKLADKA - 0.1), 0, 1) else 0
	w.o.a.Volume = w.g * (1 - u)
	if w.nast then w.nast.a.Volume = w.g * u end
	if u >= 1 then
		wycisz(w.o, 0.02)
		w.o, w.nast, w.od = w.nast, nil, koniec
	end
end
local function pilnuj() -- gdy nikt już nie woła D.doping, trybuny same milkną
	if os.clock() - bylDoping < 0.4 then
		task.delay(0.4, pilnuj)
		return
	end
	pilnuje = false
	staj(GWAR)
	staj(DOPING)
end
function D.doping(moc, dt)
	if not maDrugie() then return end
	if not moc then
		if GWAR.o or DOPING.o then
			staj(GWAR)
			staj(DOPING)
		end
		return
	end
	bylDoping = os.clock()
	if not pilnuje then
		pilnuje = true
		task.delay(0.4, pilnuj)
	end
	moc = math.clamp(moc, 0, 1)
	local ile = if bylDoping < cichoDo or cichoTeraz(teraz) then 0 elseif kawalki then 0.4 else 1
	warstwa(GWAR, (0.07 + 0.16 * moc) * ile, dt)
	warstwa(DOPING, 0.30 * math.clamp((moc - 0.22) / 0.78, 0, 1) ^ 1.2 * ile, dt)
end
function D.trybuny(co, moc)
	moc = math.clamp(tonumber(moc) or 1, 0, 1)
	local t2 = os.clock()
	local ile = if kawalki then 0.55 else 1 -- w scenie strzału ryk gwiazdy albo lwa jest ważniejszy niż trybuny
	if co == "cisza" then -- zamach: wszyscy wstrzymują oddech
		przycisz(0.15, "trybuny")
	elseif co == "gol" then
		przycisz(0.1, "trybuny")
		local koniec = cichoTeraz(teraz)
		krotki("trybuny_gol", (0.16 + 0.42 * moc) * ile, 1, if koniec then koniec - teraz + 0.05 else 0) -- rzadszy skill, głośniejsza radość; drugi raz, gdy kamera wraca do kotka, moc przychodzi o połowę mniejsza
	elseif co == "jek" then
		przycisz(0.1, "trybuny")
		jekOd = t2
		krotki("trybuny_jek", 0.34 * moc * ile)
	elseif co == "zacheta" or (co == "impuls" and t2 - jekOd < 1.8) then -- po jęku Kibice same dają jeden podskok: „nic się nie stało, jeszcze raz!”
		jekOd = -9
		krotki("trybuny_zacheta", 0.27 * ile)
	elseif co == "impuls" and t2 - hejOd > 0.7 then
		hejOd = t2
		krotki("trybuny_hej", (0.11 + 0.12 * moc) * ile)
	end
end
return D
