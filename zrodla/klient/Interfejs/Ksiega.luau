-- Notatnik na ekranie, trzy akty:
--   1 NAPIĘCIE  dookoła ekranu biegnie rząd kolorowych żarówek, coraz szybciej; z każdą kartką ze stron tryskają łukiem dwie literki, w lewo i w prawo.
--               Gdy bęben zaczyna wspinaczkę, żarówki są miernikiem: każdy szczebel rzadkości zapala następną piątą część ekranu, od dołu do góry, a na dole wskakuje tabliczka z jego nazwą.
--               Pełna skala to LEGENDARY. MYTHIC jest ponad skalą: czerwone światło drugi raz obiega cały ekran, coraz szybciej, i tabliczka zmienia się w różowo-złotą.
--   2 STRZAŁ    żarówki gasną, literki wirem wpadają do książki, wybuch: klocki lecą ze stron wprost na gracza, na mgnienie zastygają; baner spada jak klocek i uderza,
--               znaki nazwy wylatują z godła skilla i wbijają się w baner, każdy zapala kolejną część żarówek na jego ramie
--   3 FINAŁ     „1 IN ?” zaczyna rosnąć aż do „1 IN N”, znaki podskakują falą, wszystkie żarówki mrugają razem. Potem według klasy (tablica K niżej):
--               COMMON garść konfetti nad banerem · UNCOMMON i RARE konfetti z obu boków, RARE też gruba obwódka · EPIC armatki z rogów ekranu, promienie i żarówki dookoła ekranu
--               · LEGENDARY deszcz złota · MYTHIC tabliczka z koroną na banerze, żarówki w dwóch barwach od samego wybuchu i deszcz klocków z ikonami skilla
--               · DIVINE jak MYTHIC, w barwach zorzy i z własną tabliczką
--   SECRET     pokazuje najpierw zwykły baner; gdy miałyby wskoczyć przyciski, wszystko zastyga, przez baner idą trzy złote rysy i rozpada się na klocki. Dalej każdy sekret ma swoje (tablica TAJNE niżej):
--               co dzieje się z kawałkami banera, jak przychodzą cztery znaki nazwy (każdy zapala ćwierć żarówek), co przelatuje przez ekran przy wybuchu i co lata dookoła gotowego banera.
--               Znaki robią miejsce godłu i siadają na prawdziwym banerze; na końcu nazwa, tabliczka SECRET i liczba.
--   REKORD (w.rekord): nowy skill ma większe szczęście niż każdy dotąd zdobyty: zamiast NEW! stoi złote BEST YET!, a nad EQUIP szczęście przeskakuje ze starego na nowe.
--   Powtórka: ten sam finał, a zamiast NEW! stoi niebieskie OWNED z ptaszkiem (gra liczy kolejną sztukę, skill jest ten sam). EQUIP działa jak zawsze.
--   RED THREAD (w.gole: strzał za gole, scena klient/Kartka.luau): zamiast nazw szczebli na dole od początku stoi powód nagrody (sc.tablica, „77 GOALS!”), a na banerze zamiast „1 IN N” rosną gole
-- Książkę, kotka, godło i kamerę prowadzi klient/Notatnik.luau; stamtąd jest też czas (sc.e) i wszystkie chwile (sc.os), więc nic się nie rozjeżdża.
-- Nic nie rozbłyska na cały ekran, a rzecz znika, bo maleje.
--   ksiega:otworz(sc)          od razu po otwarciu: akt pierwszy; ksiega:wynik(w, koniec) po sc:wynik(w); koniec(zakładamy?); ksiega:porzuc() gdy serwer odmówił
--   ksiega.dzwiek(co, klasa, i) woła przy każdym uderzeniu (Dzwiek.notatnik); nowe chwile bierze po kolei z sc.os.dzwieki
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local OBR = require(Crycket:WaitForChild("Grafiki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Skille = require(Crycket:WaitForChild("Skille"))
local UO, US, U2, V2, V3, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Vector3.new, Color3.fromRGB
local sin, cos, min, max, exp, floor, pi, rad = math.sin, math.cos, math.min, math.max, math.exp, math.floor, math.pi, math.rad
local KEY = Enum.KeyCode
local P = {}
P.__index = P

local NAOTW = 6 -- tyle literek wyskakuje, gdy strzela okładka; potem po dwie na kartkę
local LITER, ULOTNE, SKRAWKI, ISKRY, PROMIENI, FAL = 4, 14, 32, 16, 10, 2 -- pule: tyle elementów powstaje raz; naraz rusza się najwyżej ok. 60
local BRZEG, RAMY = 40, 32 -- żarówki dookoła ekranu i na ramie banera (stoją, zmieniają tylko obrazek i barwę)
local MRUG = 0.36 -- okres mrugania: najwyżej trzy razy na sekundę (dzieci, padaczka światłoczuła)
---------------------------------------------------------------- wymiary banera (jednostki interfejsu: ekran ma 580 wysokości, piksel rysunku 4)
local RW, RH = 836, 220 -- rama (część `ramaB`), gruba na 16
local BW, BH = RW - 32, RH - 32
local IW = BH * 1024 / 289 -- obraz skilla: cała wysokość, dosunięty do prawej; resztę wypełnia jego gładkie tło
local REK_T = 9 -- REKORD: tyle razy przeskakuje szczęście nad EQUIP
local BY, BY_M = 142, 176 -- tyle od góry ekranu do środka banera; przy MYTHIC niżej, bo stoi na nim jeszcze tabliczka
-- finał według klasy: blok: klocki lecące na gracza, liter: wieniec literek przy wybuchu, konf: ile konfetti, obw: grubość obwódki w pikselach rysunku, prom: grubość promieni za banerem, mrug: ile razy mrugną żarówki
local K = {
	{ blok = 8, liter = 4, konf = 8, obw = 0, prom = 0, mrug = 1 },
	{ blok = 12, liter = 6, konf = 14, obw = 0, prom = 0, mrug = 2 },
	{ blok = 16, liter = 8, konf = 20, obw = 2, prom = 0, mrug = 2 },
	{ blok = 18, liter = 10, konf = 22, obw = 3, prom = 0.40, mrug = 3 },
	{ blok = 22, liter = 12, konf = 24, obw = 4, prom = 0.75, mrug = 3 },
	{ blok = 24, liter = 12, konf = 28, obw = 5, prom = 1.00, mrug = 3 },
	{ blok = 24, liter = 12, konf = 28, obw = 5, prom = 1.00, mrug = 3 },
	{ blok = 24, liter = 0, konf = 28, obw = 6, prom = 0.55, mrug = 3 },
}
-- SECRET: barwy czterech znaków i klocków, które lecą po wybuchu i padają w finale; zar: barwy żarówek (przy własnym finiszu także iskier spod znaków);
-- uklad: jak przychodzą znaki (bez niego wbijają się w ekran z wysoka): "boki" od razu stają po bokach, bo środek należy do księżyca · "bable" wypływają z dołu i kołyszą się na wodzie · "kolumna" pędzel pisze je z góry na dół ·
--   "orbita" wylatują po spirali ze środka i krążą; pisze: dopisuje je ołówek; kawalki: co robi pęknięty baner (bez niego spada): "puch" · "tona" · "platki" · "zapada";
-- wybuch: "woda" przez ekran przetacza się fala z klocków, "cisza" nic nie leci na gracza, "gwiazdy" klocki i promienie lecą na wszystkie strony z punktu światła, a nie z książki; literki: false, gdy nic nie wraca do książki;
-- finisz (bez niego deszcz klocków i promienie dookoła banera): "bable" z dna lecą w górę bąble, a spod banera pada światło jak w głębinie · "platki" kilka płatków, powoli, żadnych promieni · "orbity" klocki krążą dookoła banera, przed nim i za nim
local TAJNE = {
	otchlan = { znaki = { RGB(150, 200, 255), RGB(150, 200, 255), RGB(255, 226, 140), RGB(150, 200, 255) }, klocki = { RGB(58, 98, 236), RGB(255, 214, 120), RGB(140, 214, 255), RGB(24, 40, 120) }, zar = { RGB(120, 206, 255), RGB(60, 128, 246), RGB(255, 220, 130) }, uklad = "bable", kawalki = "tona", wybuch = "woda", finisz = "bable" },
	lotos = { znaki = { RGB(255, 252, 246), RGB(255, 252, 246), RGB(255, 252, 246), RGB(255, 74, 86) }, klocki = { RGB(255, 252, 246), RGB(222, 216, 212), RGB(255, 252, 246), RGB(196, 190, 190) }, zar = { RGB(255, 252, 246), RGB(206, 200, 214), RGB(255, 252, 246) }, uklad = "kolumna", kawalki = "platki", wybuch = "cisza", finisz = "platki", literki = false },
	geneza = { znaki = { RGB(255, 220, 120), RGB(255, 220, 120), RGB(255, 220, 120), RGB(255, 220, 120) }, klocki = { RGB(255, 206, 90), RGB(150, 84, 240), RGB(255, 240, 190), RGB(86, 120, 240) }, zar = { RGB(255, 206, 90), RGB(170, 104, 255), RGB(255, 240, 190) }, uklad = "orbita", kawalki = "zapada", wybuch = "gwiazdy", finisz = "orbity" },
	sen = { znaki = { RGB(226, 208, 255), RGB(226, 208, 255), RGB(255, 232, 150), RGB(255, 232, 150) }, klocki = { RGB(150, 130, 246), RGB(255, 220, 130), RGB(226, 208, 255), RGB(74, 84, 216) }, zar = { RGB(196, 172, 255), RGB(255, 220, 120), RGB(236, 228, 255) }, uklad = "boki", kawalki = "puch" },
	final = { znaki = { RGB(255, 252, 244), RGB(255, 252, 244), RGB(255, 252, 244), RGB(255, 66, 72) }, klocki = { RGB(255, 252, 244), RGB(255, 150, 36), RGB(224, 36, 48), RGB(60, 206, 255) }, zar = { RGB(255, 252, 244), RGB(236, 40, 52), RGB(255, 252, 244) }, pisze = true },
}
local CZERWONY = RGB(214, 26, 44) -- jedyny czerwony płatek Silent Lotus
local FALA_S = 1.15 -- tyle sekund fala przetacza się przez ekran
local FALA_K, FALA = 10, { RGB(240, 250, 255), RGB(96, 176, 255), RGB(44, 98, 236) } -- ABYSS BREAKER: tyle kolumn klocków ma fala; barwy rzędów od góry
local KAW_X, KAW_Y = 6, 2 -- na tyle klocków rozpada się baner
-- barwa lewego brzegu gotowych banerów (assets/processed/Crycket11/C11BanerMix*.png), więc tła i obrazka nie widać jako dwóch części
local TLO = { dzwiek = RGB(41, 13, 78), klebek = RGB(43, 15, 82), czas = RGB(5, 58, 78), zycia = RGB(76, 1, 27), smok = RGB(249, 235, 217), lod = RGB(15, 27, 84), grom = RGB(37, 17, 83), pryzmat = RGB(31, 24, 92), feniks = RGB(71, 2, 37), skrzydla = RGB(7, 42, 43), lew = RGB(29, 12, 60),
	kraken = RGB(9, 18, 78), wir = RGB(2, 50, 71), cien = RGB(34, 15, 82), pixel = RGB(66, 2, 53), pociag = RGB(75, 1, 38), mech = RGB(88, 24, 9), ksiezyc = RGB(6, 18, 66), rydwan = RGB(60, 1, 27), otchlan = RGB(6, 17, 64), lotos = RGB(0, 0, 0), geneza = RGB(7, 6, 4),
	karty = RGB(17, 27, 90), lustro = RGB(32, 20, 86), szachy = RGB(47, 12, 71), poludnie = RGB(84, 26, 16), duchy = RGB(30, 23, 65), smoki = RGB(70, 6, 44), sen = RGB(28, 21, 77), final = RGB(28, 21, 67), bracia = RGB(32, 32, 47),
	rozdymka = RGB(10, 94, 120), mlot = RGB(43, 14, 20), ufo = RGB(16, 22, 74), planety = RGB(16, 24, 74) } -- sen i final: gładkie pole wewnątrz złotej ramki
local ODGLOSY = { "budzi", "skok", "lapie", "otwiera" } -- chwile z Notatnik.POCZATEK
local ZNAK = 104 -- znak nazwy z atlasu, razem z obrysem
local ZNAKI_X, ZNAKI_CO, ZNAKI_Y = -342, 92, -42
local ZNAK_T, ZNAKI_XT, ZNAKI_COT = 92, -346, 79 -- SECRET: obrazek banera jest szerszy, więc znaki stoją ciaśniej
local LEWA = -388 -- lewy brzeg napisów
local LICZBA = { 1, 1, 1.06, 1.12, 1.2, 1.3, 1.36, 1.42 } -- klasa wyniku → wielkość „1 IN N”: im rzadszy skill, tym większe cyfry (Paweł)
-- bez tła pod napisami białe litery ginęłyby na białych kadrach mangi: obrazek FINAL CHAPTER ma lewy brzeg przyciemniony, dalej bez zmian
local CIEMNY_BRZEG = ColorSequence.new({ ColorSequenceKeypoint.new(0, RGB(84, 74, 124)), ColorSequenceKeypoint.new(0.36, RGB(84, 74, 124)), ColorSequenceKeypoint.new(0.56, RGB(255, 255, 255)), ColorSequenceKeypoint.new(1, RGB(255, 255, 255)) })
local PROMIEN, PROMIEN_W = B.rozmiar("promien")
local POLYSK = B.rozmiar("polysk")

local function gladko(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
local SWIATLA = { -- żarówki i literki na oślep w notatnikach z własnym charakterem
	notes7 = { RGB(120, 246, 214), RGB(110, 214, 255), RGB(236, 250, 255), RGB(170, 150, 255), RGB(110, 214, 255) },
	notes8 = { RGB(255, 70, 190), RGB(50, 232, 255), RGB(168, 104, 248), RGB(50, 232, 255), RGB(255, 70, 190) },
	notes10 = { RGB(168, 236, 40), RGB(150, 78, 232), RGB(212, 255, 120), RGB(150, 78, 232), RGB(168, 236, 40) },
	notes11 = { RGB(232, 44, 66), RGB(255, 200, 72), RGB(38, 200, 146), RGB(255, 178, 208), RGB(255, 200, 72) },
	notes9 = { RGB(255, 206, 96), RGB(255, 250, 238), RGB(120, 190, 255), RGB(255, 250, 238), RGB(236, 170, 50) },
	kartka = { RGB(232, 40, 56), RGB(255, 236, 214), RGB(150, 22, 40), RGB(255, 236, 214), RGB(255, 104, 112) },
}
local TUSZ = RGB(18, 16, 22)
local ZLOTA = { RGB(255, 214, 74), RGB(255, 178, 32), RGB(255, 240, 170) }
local STRONY_ = V3(0, 4.35, -3.55) -- środek stron w układzie kotka
local PUNKT_G = V3(0, 8.4, -6.5) -- GENESIS PAW: punkt, z którego wszystko powstaje (NotatnikEfekty)
local function clamp01(x) return math.clamp(x, 0, 1) end
local function sprezyna(e) return if e <= 0 then 0 else 1 - exp(-7 * e) * cos(13 * e) end
local function los(i, k)
	local x = sin(i * 127.1 + k * 311.7) * 43758.5453
	return x - floor(x)
end
local znaki = {} -- części atlasu: „zn” i numer znaku
local function nazwaZnaku(c) return ("zn%x"):format(c) end
for _, s in Skille.ATAKI do for _, c in utf8.codes(s.jp) do table.insert(znaki, nazwaZnaku(c)) end end

-- SECRET: rysy na banerze, każda idzie schodkami od brzegu do brzegu; { x, y, szer, wys } od środka banera, po 8 jednostek
local RYSY = {}
for nr, r in { { -96, -1, 1 }, { 212, 1, 2 }, { -300, 1, 3 } } do
	local x, y, dol, lista = r[1], -RH / 2 + 8, RH / 2 - 8, {}
	local i = 0
	while y < dol do
		i += 1
		local h = min(8 * floor(2 + 3 * los(i, 20 + r[3])), dol - y)
		table.insert(lista, { x, y + h / 2, 8, h })
		y += h
		if y < dol then
			local w = 8 * floor(1 + 4 * los(i, 30 + r[3])) * (if los(i, 40 + r[3]) < 0.28 then -r[2] else r[2])
			table.insert(lista, { x + w / 2, y - 4, math.abs(w) + 8, 8 })
			x += w
		end
	end
	RYSY[nr] = lista
end
-- żarówka: zapalona ma jasną obwódkę i biały środek, zgaszona jest ciemną kostką. Pisze tylko przy zmianie.
local function zarowka(rodzic, nazwa, zi)
	local n = B.obraz(rodzic, "zarowka0", { Name = nazwa, ZIndex = zi })
	return { n = n, zar = B.ramka(n, { Name = "Zar", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(12, 12), BackgroundTransparency = 0, BackgroundColor3 = B.BIEL, Visible = false }) }
end
local function swiec(z, tak, k)
	if z.tak == tak and z.k == k then return end
	if z.tak ~= tak then
		B.dajObraz(z.n, if tak then "zarowka" else "zarowka0")
		z.zar.Visible = tak
	end
	z.tak, z.k = tak, k
	z.n.ImageColor3 = if tak then k:Lerp(B.BIEL, 0.25) else k:Lerp(B.ATRAMENT, 0.55)
end

function P.nowy(gui)
	local s = setmetatable({}, P)
	s.k, s.kD = B.kontekst("Notatnik", 2050), B.kontekst("NotatnikDalej", 2049)
	local d = B.ramka(gui, { Name = "Literki", Size = US(1, 1), Visible = false, ZIndex = 5 })
	s.dom = d
	-- dotknięcie gdziekolwiek przyspiesza do banera
	s.tap = B.nowy("TextButton", { Name = "Dalej", Size = US(1, 1), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Selectable = false, ZIndex = 1 }, d)
	B.akcja(s.kD, "Dalej", { KEY.E, KEY.Space, KEY.Q, KEY.ButtonA, KEY.ButtonB, KEY.ButtonX }, s.tap):Connect(function()
		if not s.sc or s.sc:odPoczatku() < 0.25 then return end -- ten sam E, który otworzył notatnik
		s.tapOd = s.tl or 0
		s.sc:przyspiesz()
	end)
	-- brzegi ekranu ciemnieją, więc żarówki i światło książki są wyraźne także w pełnym słońcu
	s.brzegi = {} -- cztery cienie od krawędzi do środka; miękkie, bo to światło, a nie rysunek
	for i, w in { { 0, 0, 1, 0.34, 90 }, { 0, 0.72, 1, 0.28, -90 }, { 0, 0, 0.20, 1, 0 }, { 0.80, 0, 0.20, 1, 180 } } do
		local z = 200 -- sięgają też pod pasek Robloxa i pod wcięcie telefonu
		local lewo, gora, prawo, dol = w[1] == 0, w[2] == 0, w[1] + w[3] > 0.99, w[2] + w[4] > 0.99
		local f = B.ramka(d, { Name = "Brzeg" .. i, Position = U2(w[1], if lewo then -z else 0, w[2], if gora then -z else 0), Size = U2(w[3], (if lewo then z else 0) + (if prawo then z else 0), w[4], (if gora then z else 0) + (if dol then z else 0)), BackgroundColor3 = RGB(24, 10, 50), ZIndex = 1 })
		B.nowy("UIGradient", { Rotation = w[5], Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.25), NumberSequenceKeypoint.new(1, 1) }) }, f)
		s.brzegi[i] = f
	end
	s.szyna = B.ramka(d, { Name = "Szyna", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(1, -36, 1, -36), ZIndex = 2, Visible = false }) -- ciemna listwa z jasną żyłką
	for _, w in { { 12, RGB(24, 8, 48) }, { 4, RGB(214, 150, 34) } } do
		local f = B.ramka(s.szyna, { AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(1, -w[1], 1, -w[1]) })
		B.nowy("UIStroke", { Color = w[2], Thickness = w[1], LineJoinMode = Enum.LineJoinMode.Miter }, f)
	end
	s.zarE = {}
	for i = 1, BRZEG do
		s.zarE[i] = zarowka(s.dom, "Zarowka" .. i, 2) -- pod literkami i pod banerem
		s.zarE[i].n.Visible = false
	end
	-- przyciemnienie góry ekranu, żeby baner odcinał się od jasnego placu
	s.luna = B.ramka(d, { Name = "Cien", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, -120), Size = U2(1.4, 0, 0.58, 120), BackgroundColor3 = RGB(24, 10, 50), ZIndex = 1 })
	B.nowy("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(1, 1) }) }, s.luna)

	-- obwódka banera (dwa pełne prostokąty, rosną i maleją o cały piksel rysunku), promienie i fale za banerem
	s.obw = {}
	for i = 1, 2 do s.obw[i] = B.ramka(d, { Name = "Obwodka" .. i, AnchorPoint = V2(0.5, 0.5), ZIndex = 2, BackgroundTransparency = 0, Visible = false }) end
	s.prom = {}
	for i = 1, PROMIENI do s.prom[i] = B.obraz(d, "promien", { Name = "Promien" .. i, ZIndex = 1, ScaleType = Enum.ScaleType.Stretch, Visible = false }) end
	s.fale = {} -- kwadratowy pierścień z kostek; dzieci jadą z ramką
	for i = 1, FAL do
		local f = B.ramka(d, { Name = "Fala" .. i, AnchorPoint = V2(0.5, 0.5), ZIndex = 2, Visible = false })
		s.fale[i] = { f = f, n = {}, o = B.nowy("UIStroke", { Thickness = 8, LineJoinMode = Enum.LineJoinMode.Miter }, f) }
		for j = 0, 11 do
			local u = (j % 3) / 3
			s.fale[i].n[j + 1] = B.obraz(f, "kostka", { ZIndex = 2, Position = if j < 3 then US(u, 0) elseif j < 6 then US(1, u) elseif j < 9 then US(1 - u, 1) else US(0, 1 - u) })
		end
	end
	s.skrawki, s.iskry = {}, {}
	for i = 1, SKRAWKI do s.skrawki[i] = B.obraz(d, "kostkaM", { Name = "Skrawek" .. i, ZIndex = if i % 3 == 0 then 8 else 2, Visible = false }) end
	for i = 1, ISKRY do s.iskry[i] = B.ramka(d, { Name = "Iskra" .. i, AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 0, ZIndex = 8, Visible = false }) end

	-- baner: cień, gładkie tło skilla, obraz, smugi, połysk i rama w barwie rzadkości. Stoi prosto, więc piksele są równe.
	local b = B.ramka(d, { Name = "Baner", AnchorPoint = V2(0.5, 0.5), Size = UO(RW, RH), ZIndex = 3 })
	s.ban = b
	B.ramka(b, { Name = "CienBanera", Position = U2(0, 8, 1, -4), Size = UO(RW - 16, 16), BackgroundTransparency = 0.45, BackgroundColor3 = RGB(24, 8, 48) })
	s.tlo = B.ramka(b, { Name = "Tlo", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(BW + 4, BH + 4), ZIndex = 2, BackgroundTransparency = 0 })
	s.obr = B.obraz(b, "baner_smok", { Name = "Obraz", AnchorPoint = V2(1, 0.5), Position = U2(0.5, BW / 2, 0.5, 0), Size = UO(IW, BH), ScaleType = Enum.ScaleType.Stretch, ZIndex = 3 })
	s.obrG = B.nowy("UIGradient", { Color = CIEMNY_BRZEG, Enabled = false }, s.obr)
	s.iko = B.obraz(b, "SkillSmok", { Name = "Ikona", Position = U2(0.5, 270, 0.5, 0), ZIndex = 4, Visible = false }) -- zastępczy kafel, dopóki skill nie ma banera
	s.smugi = {}
	for i = 1, 6 do s.smugi[i] = B.ramka(b, { Name = "Smuga" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(4 * floor(12 + 20 * los(i, 5)), 4), ZIndex = 4, Visible = false }) end
	s.polysk = B.obraz(b, "polysk", { Name = "Polysk", ZIndex = 5, ImageTransparency = 0.6, Visible = false })
	s.rama = B.obraz(b, "ramaB", { Name = "Rama", Position = US(0.5, 0.5), ZIndex = 6 })

	-- żarówki na ramie, od lewego górnego rogu z zegarem; każda strona ma ich tyle, żeby odstępy były równe
	s.zarB = {}
	local g, h = RW / 2 - 8, RH / 2 - 8
	local rogi = { V2(-g, -h), V2(g, -h), V2(g, h), V2(-g, h) }
	local strony, razem = { 13, 3, 13, 3 }, 0
	for i, ile in strony do
		for j = 0, ile - 1 do
			razem += 1
			local x = rogi[i]:Lerp(rogi[i % 4 + 1], j / ile)
			s.zarB[razem] = zarowka(b, "ZarowkaR" .. razem, 7)
			s.zarB[razem].n.Position = U2(0.5, floor(x.X + 0.5), 0.5, floor(x.Y + 0.5))
		end
	end
	assert(razem == RAMY)

	-- napisy na banerze: bez żadnego tła (Paweł), więc każdy ma obrys w ciemniejszym odcieniu tego banera (_zaloz niżej, `obrys`)
	s.enT = B.napis(b, { Name = "Nazwa", Px = 5, Szer = 460, Do = "Left", Position = U2(0.5, LEWA, 0.5, 29), ZIndex = 9 })
	s.rzO = B.obraz(b, "plytaB", { Name = "Rzadkosc", Position = U2(0.5, LEWA + 88, 0.5, 70), Size = UO(176, 36), ZIndex = 9 })
	s.rzT = B.napis(s.rzO, { Text = "", Px = 3, Szer = 168, Position = US(0.5, 0.5), Obrys = 0, TextColor3 = B.ATRAMENT, ZIndex = 2 })
	s.szT = B.napis(b, { Name = "Szansa", Px = 6, Szer = 400, Do = "Left", Position = U2(0.5, LEWA + 192, 0.5, 70), ZIndex = 10, TextColor3 = B.ZLOTO })
	s.nowT = B.obraz(b, "guzG", { Name = "Nowy", Position = U2(0.5, RW / 2 - 60, 0.5, -RH / 2), Size = UO(120, 56), ZIndex = 12 })
	B.napis(s.nowT, { Text = "NEW!", Px = 4, Position = US(0.5, 0.53) })

	s.mamT = B.obraz(b, "guzB", { Name = "Powtorka", Position = U2(0.5, RW / 2 - 90, 0.5, -RH / 2), Size = UO(168, 56), ZIndex = 12 })
	B.obraz(s.mamT, "ptaszek_m", { Position = U2(0, 26, 0.5, 0), ZIndex = 2 })
	s.mamN = B.napis(s.mamT, { Text = "OWNED", Px = 4, Position = U2(0.5, 16, 0.53, 0), ZIndex = 2 })
	s.rekN = B.obraz(b, "guzZ", { Name = "Rekord", Position = U2(0.5, RW / 2 - 140, 0.5, -RH / 2), Size = UO(264, 56), ZIndex = 12 })
	B.napis(s.rekN, { Text = "BEST YET!", Px = 4, Position = US(0.5, 0.53) })
	s.rek = B.ramka(d, { Name = "Szczescie", AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, 292, 1, -138), Size = UO(200, 64), ZIndex = 10, Visible = false }) -- bez tła (Paweł): duża koniczynka i tuż obok liczba
	B.obraz(s.rek, "koniczyna", { Position = U2(0, 34, 0.5, 0), ZIndex = 3 })
	s.rekT = B.napis(s.rek, { Text = "", Px = 6, Szer = 190, Position = U2(0.5, 30, 0.52, 0), ZIndex = 3, TextColor3 = B.ZLOTO })
	-- od MYTHIC: osobna tabliczka siada na górnym brzegu banera
	s.kor = B.ramka(b, { Name = "Korona", AnchorPoint = V2(0.5, 0.5), Size = UO(400, 72), ZIndex = 11, Visible = false })
	B.ramka(s.kor, { Position = UO(12, 16), Size = UO(376, 44), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
	s.korO = B.obraz(s.kor, "tablM_100x18", { Position = US(0.5, 0.5), ZIndex = 2 })
	s.korT = B.napis(s.kor, { Text = "MYTHIC", Px = 7, Grube = true, Position = US(0.5, 0.55), ZIndex = 3, TextColor3 = B.ZLOTO })

	-- SECRET: rysy (ciemny brzeg pod złotem) i kawałki, na które rozpada się zwykły baner
	s.rysy = {}
	for nr, lista in RYSY do
		local f = B.ramka(b, { Name = "Rysa" .. nr, Size = US(1, 1), ZIndex = 13, Visible = false })
		s.rysy[nr] = { f = f, z = {} }
		for i, r in lista do
			local a = B.ramka(f, { AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, r[1], 0.5, r[2]), Size = UO(r[3] + 8, r[4] + 8), ZIndex = 1, BackgroundTransparency = 0, BackgroundColor3 = RGB(36, 16, 20), Visible = false })
			local g = B.ramka(f, { AnchorPoint = V2(0.5, 0.5), Position = a.Position, Size = UO(r[3], r[4]), ZIndex = 2, BackgroundTransparency = 0, BackgroundColor3 = if i % 3 == 0 then ZLOTA[3] else ZLOTA[1], Visible = false })
			s.rysy[nr].z[i] = { a, g }
		end
	end
	s.kaw = {}
	for i = 1, KAW_X * KAW_Y do
		local f = B.ramka(d, { Name = "Kawalek" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(BW / KAW_X, BH / KAW_Y), ZIndex = 4, BackgroundTransparency = 0, Visible = false })
		s.kaw[i] = { f = f, s = B.nowy("UIStroke", { Color = ZLOTA[2], Thickness = 4, LineJoinMode = Enum.LineJoinMode.Miter }, f), o = B.nowy("ImageLabel", { Name = "Obraz", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Stretch, Visible = false }, f) }
	end

	-- FINAL CHAPTER: ołówek ze schodków. Kwadrat obraca się dookoła środka, a w środku jest sam czubek.
	s.olow = B.ramka(d, { Name = "Olowek", AnchorPoint = V2(0.5, 0.5), Size = UO(16, 16), Rotation = 34, ZIndex = 8, Visible = false })
	for _, w in { { 0, -12, 24, 40, TUSZ }, { 0, -40, 40, 36, TUSZ }, { 0, -72, 56, 36, TUSZ }, { 0, -330, 72, 516, TUSZ }, -- obrys
		{ 0, -6, 8, 12, RGB(70, 66, 80) }, { 0, -22, 16, 20, RGB(238, 206, 160) }, { 0, -42, 32, 20, RGB(238, 206, 160) }, { 0, -62, 48, 20, RGB(238, 206, 160) }, { 16, -62, 16, 20, RGB(206, 164, 116) }, { 10, -42, 12, 20, RGB(206, 164, 116) },
		{ -20, -326, 24, 508, RGB(250, 204, 84) }, { 4, -326, 24, 508, RGB(240, 172, 44) }, { 24, -326, 16, 508, RGB(202, 122, 26) } } do
		B.ramka(s.olow, { AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, w[1], 0.5, w[2]), Size = UO(w[3], w[4]), BackgroundTransparency = 0, BackgroundColor3 = w[5] })
	end

	-- SILENT LOTUS: pędzel; środek kwadratu to czubek włosia
	s.pedz = B.ramka(d, { Name = "Pedzel", AnchorPoint = V2(0.5, 0.5), Size = UO(16, 16), Rotation = 28, ZIndex = 8, Visible = false })
	s.pedzT = {} -- włosie bierze barwę znaku
	for i, w in { { 0, -34, 40, 84, TUSZ }, { 0, -96, 52, 60, TUSZ }, { 0, -330, 36, 440, TUSZ }, -- obrys
		{ 0, -4, 10, 16 }, { 0, -22, 20, 24 }, { 0, -48, 30, 32, RGB(226, 218, 210) }, { 9, -48, 12, 32, RGB(180, 170, 168) }, { 0, -78, 40, 16, RGB(206, 160, 66) }, { 0, -102, 40, 36, RGB(132, 24, 36) }, { 12, -102, 14, 36, RGB(94, 14, 28) },
		{ -6, -334, 14, 424, RGB(188, 136, 84) }, { 7, -334, 12, 424, RGB(142, 94, 56) }, { 0, -220, 24, 8, RGB(104, 64, 40) }, { 0, -380, 24, 8, RGB(104, 64, 40) } } do
		local f = B.ramka(s.pedz, { AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, w[1], 0.5, w[2]), Size = UO(w[3], w[4]), BackgroundTransparency = 0, BackgroundColor3 = w[5] or B.BIEL })
		if not w[5] then table.insert(s.pedzT, f) end
	end

	-- tabliczka szczebla na dole ekranu: nazwa rzadkości, na której bęben stoi teraz
	s.szcz = B.ramka(d, { Name = "Szczebel", AnchorPoint = V2(0.5, 0.5), Size = UO(496, 96), ZIndex = 7, Visible = false })
	s.szczS = B.nowy("UIScale", {}, s.szcz)
	s.szczB = B.ramka(s.szcz, { AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
	s.szczR = B.obraz(s.szcz, "tablK_76x18", { Position = US(0.5, 0.5), ZIndex = 2 })
	s.szczT = B.napis(s.szcz, { Text = "", Px = 6, Szer = 420, Grube = true, Position = US(0.5, 0.52), ZIndex = 3 })

	-- znaki nazwy i luźne literki lecą nad wszystkim
	s.lit, s.ulot = {}, {}
	for i = 1, LITER do s.lit[i] = B.obraz(d, znaki[1], { Name = "Znak" .. i, ZIndex = 6, Visible = false }) end
	for i = 1, ULOTNE do s.ulot[i] = { n = B.obraz(d, znaki[1], { Name = "Literka" .. i, ZIndex = 5, Visible = false }) } end

	-- przyciski po obu stronach kotka
	s.zal = B.przycisk(d, { Name = "Zaloz", Barwa = "G", Szer = 50, Wys = 17, Klawisz = "E", Position = U2(0.5, 292, 1, -62), ZIndex = 10 })
	s.zalK = s.zal.Klawisz
	s.zalKT = s.zalK:FindFirstChildOfClass("TextLabel")
	s.zalT = B.ramka(s.zal, { Name = "Tekst", AnchorPoint = V2(0.5, 0.5), Position = US(0.56, 0.46), Size = US(1, 1), ZIndex = 2 }) -- init przesuwa je, gdy znika klawisz
	B.napis(s.zalT, { Text = "EQUIP", Px = 4, Position = U2(0.5, 0, 0.5, 4) })
	s.ok = B.przycisk(d, { Name = "Ok", Barwa = "S", Szer = 40, Wys = 17, Tekst = "OK", Px = 4, Position = U2(0.5, -292, 1, -62), ZIndex = 10 })
	s.daje = B.ramka(d, { Name = "Daje", AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, 0, 1, -62), Size = UO(360, 76), ZIndex = 10, Visible = false }) -- między OK a EQUIP: co skill daje (Paweł 29.12.2026), też bez tła
	s.dajeW = {}
	for i, ik in { "koniczyna", "kop" } do
		s.dajeW[i] = { o = B.obraz(s.daje, ik, { ZIndex = 3 }), t = B.napis(s.daje, { Text = "", Px = 4, Szer = 310, ZIndex = 3 }) }
	end
	B.palec(s.zal)
	B.palec(s.ok)
	B.akcja(s.k, "Zaloz", { KEY.E, KEY.ButtonX }, s.zal):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(true) end end)
	B.akcja(s.k, "Ok", { KEY.Q, KEY.ButtonB }, s.ok):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(false) end end)
	return s
end

---------------------------------------------------------------- początek i koniec
function P:_schowaj() -- wszystko, co się rusza
	for _, u in self.ulot do u.n.Visible = false end
	for _, l in self.lit do l.Visible = false end
	for _, lista in { self.skrawki, self.iskry, self.prom } do for _, f in lista do f.Visible = false end end
	for _, f in self.fale do f.f.Visible = false end
	for _, z in self.zarE do z.n.Visible = false end
	for _, x in { self.szyna, self.zal, self.ok, self.rek, self.daje, self.obw[1], self.obw[2], self.szcz, self.kor, self.olow, self.pedz } do x.Visible = false end
	for _, r in self.rysy do r.f.Visible = false end
	for _, k in self.kaw do k.f.Visible = false end
end
function P:otworz(sc) -- sc: scena z Notatnik.graj
	self.sc, self.nt, self.wyj, self.tajny, self.tStoi = sc, nil, nil, nil, nil
	self.swiatla = SWIATLA[sc.m.id] or CUKIERKI
	self:_schowaj()
	for _, u in self.ulot do u.k = nil end -- w poprzedniej scenie ta sama literka mogła mieć inną barwę
	self.byla, self.swieci, self.odgl, self.gotowe, self.ban.Visible, self.polysk.Visible = 0, 0, {}, false, false, false
	self.szczNr, self.nrOtw, self.zeg, self.zegT = 0, 1, 0, nil
	self.luna.BackgroundTransparency = 1
	self.dom.Visible, self.kD.Enabled = true, true
end
function P:porzuc()
	self.sc, self.nt, self.wyj, self.dom.Visible, self.kD.Enabled, self.k.Enabled = nil, nil, nil, false, false, false
end
function P:_moznaWyjsc() -- kto stuka w E, żeby przyspieszyć, nie założy przypadkiem skilla: przycisk działa dopiero po krótkiej przerwie w stukaniu
	if not self.gotowe then return false end
	local t = self.tl or 0
	if t - (self.tapOd or -9) > 0.45 then return true end
	self.tapOd = t
	return false
end
-- w: { skill, rzadkosc, szansa, nowy, rekord: największe szczęście ze zdobytych dotąd skilli, gdy ten ma większe }; koniec(zalozyc)
function P:wynik(w, koniec)
	if self.sc.tajny then -- SECRET: na razie przygotowuje zwykły wynik, prawdziwy czeka do rozpadu
		self.tajny = { w, koniec }
		w = self.sc.w
	end
	self:_przygotuj(w, koniec)
end
function P:_przygotuj(w, koniec)
	local k = Katalog.wg.SKILLE[w.skill]
	local rz = Katalog.RZADKOSCI[w.rzadkosc]
	local st = Skille.A[w.skill]
	local nr = if w.rzadkosc == "secret" then 8 else self.sc.klasa -- klasa wyniku 1–8: rozmach finału; nazwę i barwy daje rzadkość
	local n = { w = w, koniec = koniec, kolor = rz.kolor, nr = nr, k = K[nr], lit = {}, byly = 0, siadlo = 0, mrug = 0, dzw = 1, bok = {}, mial = {}, by = if nr >= 6 then BY_M else BY }
	self.nt = n
	local taj = if n.nr == 8 then TAJNE[w.skill] or TAJNE.geneza else nil
	n.zar = if taj then taj.zar else ZLOTA
	n.taj = taj
	for _, c in utf8.codes(st.jp) do table.insert(n.lit, nazwaZnaku(c)) end
	for i, l in self.lit do
		if n.lit[i] then B.dajObraz(l, n.lit[i], true) end
		l.ImageColor3, l.Visible = if taj then taj.znaki[i] else B.BIEL:Lerp(rz.kolor, 0.55), false
	end
	self.rama.ImageColor3 = if taj then ZLOTA[1] else B.BIEL:Lerp(rz.kolor, 0.85)
	self.tlo.BackgroundColor3 = TLO[w.skill] or st.ciemny
	local obraz = "baner_" .. w.skill
	local jest = OBR[obraz] ~= nil
	self.obr.Visible, self.iko.Visible = jest, not jest
	self.obr.Size = UO(if taj then BW else IW, BH) -- banery sekretów są na całe pole i mają własną złotą ramkę
	if jest then B.dajObraz(self.obr, obraz) else B.dajObraz(self.iko, st.ikona, true) end
	for i, f in self.smugi do f.BackgroundColor3 = if i % 2 == 0 then st.a else B.BIEL end
	n.klocki = if taj then taj.klocki elseif w.rzadkosc == "legendary" then ZLOTA elseif n.nr >= 5 then { rz.kolor, ZLOTA[1], rz.kolor2 or st.b, B.BIEL } else { rz.kolor, st.a, rz.kolor2 or B.BIEL, st.b }
	self:_ubierz(n, taj ~= nil and taj.wybuch == "woda")
	for i, f in self.iskry do f.BackgroundColor3 = if taj and taj.finisz then taj.zar[i % 3 + 1] elseif i % 2 == 0 then B.BIEL else rz.kolor:Lerp(B.BIEL, 0.25) end -- piana, tusz albo gwiezdny pył
	for i, f in self.prom do f.ImageColor3 = if taj then (if i % 2 == 0 then (if taj.finisz == "bable" then RGB(96, 172, 255) else ZLOTA[1]) else n.klocki[1]:Lerp(B.BIEL, 0.1)) elseif n.nr >= 6 and i % 2 == 0 then ZLOTA[1] else rz.kolor:Lerp(B.BIEL, if i % 2 == 0 then 0.55 else 0.15) end
	for i, x in self.fale do
		local kol = if taj then (if taj.wybuch then taj.zar else ZLOTA)[i] elseif i == 1 then rz.kolor else B.BIEL:Lerp(rz.kolor, 0.4)
		x.o.Color = kol
		for _, f in x.n do f.ImageColor3 = kol end
	end
	for _, z in self.zarB do swiec(z, false, rz.kolor) end
	self.obw[1].BackgroundColor3, self.obw[2].BackgroundColor3 = if n.nr >= 6 then ZLOTA[2] else rz.kolor:Lerp(B.ATRAMENT, 0.45), if taj then RGB(14, 11, 20) else rz.kolor
	if n.nr >= 6 then
		B.dajObraz(self.korO, Kafle.rama(rz.id, "100x18"), true)
		self.korT.Text = rz.nazwa
	end
	B.barwaRz(self.rzO, rz)
	self.rzT.Text = rz.nazwa
	self.enT.Text = k.nazwa:upper()
	local tlo = self.tlo.BackgroundColor3
	local jasna = tlo.R + tlo.G + tlo.B > 2 -- kremowa karta (Inkborn Dragon): nazwa tuszem, bo biała by na niej zginęła
	local obrys = if jasna then B.ATRAMENT else tlo:Lerp(Color3.new(), 0.35) -- ciemniejszy odcień samego banera: litery stoją wprost na nim; fioletowa obwódka zlewała się w podkład (Paweł 27.12.2026: „bez tła żadnego pod napisami”)
	self.enT.TextColor3, self.enT.UIStroke.Color = if jasna then B.ATRAMENT else B.BIEL, if jasna then tlo else obrys
	self.szT.UIStroke.Color = obrys
	self.obrG.Enabled = w.skill == "final"
	n.napis = if w.gole then w.gole .. " GOALS!" else Wzory.napisSzansy(w.szansa):upper()
	self.szT.Text = n.napis
	n.rek, n.rekDo = if w.nowy then w.rekord else nil, k.szczescie
	if n.rek then self.rek.Size = UO(82 + B.szer("x" .. tostring(n.rekDo), 6), 64) end -- koniczynka i liczba razem na środku nad EQUIP
	n.daje = not k.gole and not k.premium -- tamte biorą liczby od najlepszych strzałów gracza, a baner ich nie zna
	if n.daje then
		local plus = w.plus or 0 -- powtórka: liczby razem z tym, co właśnie doszło
		self.mamN.Text = if plus > 0 then "+" .. plus .. (if plus < Katalog.POWTORKI.maks then "!" else " MAX") else "OWNED"
		local szczescie, sila = Wzory.zPlusem(k, plus)
		for i, tekst in { "x" .. tostring(szczescie) .. " LUCK", "+" .. Liczby.skrot(sila) .. " POWER" } do
			local x, sz, y = self.dajeW[i], B.szer(tekst, 4), 0.5 + (i - 1.5) * 0.5
			x.t.Text = tekst
			x.o.Position, x.t.Position = U2(0.5, -sz / 2 - 14, y, 0), U2(0.5, 26, y, 0) -- ikona i napis razem na środku
		end
	end
	n.rekX = RW / 2 - (if n.nr >= 6 then 84 else 140) -- obok tabliczki MYTHIC, która siada na środku tego samego brzegu
	for _, x in { self.zal, self.ok, self.nowT, self.mamT, self.rekN, self.rek, self.daje, self.kor, self.enT, self.rzO, self.szT } do x.Visible = false end
end
-- obrazki i barwy klocków; fala: ABYSS BREAKER, rząd piany i dwa rzędy wody, dopóki nie przetoczy się przez ekran; fin: finisz sekretu, od pełnej liczby
local BABLE = { RGB(206, 242, 255), RGB(140, 214, 255), RGB(100, 164, 255) }
local PLANETY = { RGB(255, 206, 90), RGB(186, 120, 255), RGB(96, 156, 255) } -- te same trzy, które krążyły zamiast „???”
function P:_ubierz(n, fala, fin)
	n.fala = fala
	for i, f in self.skrawki do
		local ikona = n.nr >= 6 and i % 4 == 0 and not fala and fin ~= "orbity" -- w deszczu od MYTHIC lecą też małe ikony skilla
		local kula = fin == "bable" or fin == "orbity" and i <= 3
		B.dajObraz(f, if ikona then Skille.A[n.w.skill].ikona .. "_m" elseif fala then "klocek" elseif kula then "zarowka0" elseif n.nr >= 4 and i % 2 == 0 and not fin then "kostka" else "kostkaM", true) -- od epickich w większych kawałkach
		f.ImageColor3 = if ikona then Color3.new(1, 1, 1) elseif fala then FALA[(i - 1) // FALA_K + 1] or FALA[3] elseif fin == "bable" then BABLE[i % 3 + 1] elseif fin == "orbity" then PLANETY[(i - 1) % 3 + 1] else n.klocki[i % #n.klocki + 1]
		f.ImageTransparency, f.BackgroundTransparency = if fin == "platki" then 1 else 0, if fin == "platki" then 0 else 1
		if fin == "platki" then f.BackgroundColor3 = if i == 2 then CZERWONY else n.klocki[i % #n.klocki + 1] end -- SILENT LOTUS: płaskie płatki, jeden czerwony
		f.ZIndex = if fala or i % 3 == 0 and (fin == nil or fin == "platki") then 8 else 2 -- bąble i planety chowają się za banerem
		n.bok[i], n.mial[i] = f.Size.X.Offset, f.Size.X.Offset -- zwykły bok i ten, który ma teraz
	end
end
function P:koniecNotatnika(zaloz)
	local n = self.nt
	if not n or self.wyj then return end
	self.wyj = self.tl or 0 -- baner jeszcze odjeżdża, sterowanie już wolne
	self.k.Enabled, self.kD.Enabled, self.gotowe = false, false, false
	local lit = self.lit
	self.lit = {} -- znaki zostają na banerze, gdy ten odjeżdża
	self:_schowaj()
	self.lit = lit
	if self.dzwiek then self.dzwiek("zamyka", n.nr) end
	n.koniec(zaloz)
end
function P:_graj(co, i) if self.dzwiek then self.dzwiek(co, if self.nt then self.nt.nr else 1, i) end end

---------------------------------------------------------------- SECRET: rysy, rozpad i mrok
-- która rysa jak daleko doszła; q: sekundy od pierwszej
function P:_rysuj_rysy(T, e)
	for nr, r in self.rysy do
		local x = (e - T.RYSY[nr]) / 0.16
		if r.f.Visible ~= (x > 0) then r.f.Visible = x > 0 end
		if x <= 0 then continue end
		local ile = if x >= 1 then #r.z else floor(x * #r.z) + 1
		if r.ile ~= ile then
			r.ile = ile
			for i, p in r.z do p[1].Visible, p[2].Visible = i <= ile, i <= ile end
		end
	end
end
function P:_rozpad(W) -- baner pęka na klocki z kawałkami swojego obrazka; od tej chwili przygotowany jest prawdziwy wynik
	local n = self.nt
	local tlo, obraz = self.tlo.BackgroundColor3, "baner_" .. n.w.skill
	local bx = floor(W / 2)
	for i, k in self.kaw do
		local x0, y0, w, h = -BW / 2 + ((i - 1) % KAW_X) * BW / KAW_X, -BH / 2 + ((i - 1) // KAW_X) * BH / KAW_Y, BW / KAW_X, BH / KAW_Y
		k.x, k.y = bx + x0 + w / 2, n.by + y0 + h / 2
		k.tlo, k.f.BackgroundColor3, k.s.Color, k.s.Thickness = tlo, tlo, ZLOTA[2], 4
		k.f.Size = UO(w, h) -- poprzedni sekret mógł je zmniejszyć
		local od = max(x0, BW / 2 - IW) -- obrazek zajmuje tylko prawą część banera
		local ma = OBR[obraz] ~= nil and od < x0 + w - 1
		k.o.Visible = ma
		if ma then
			local s = 289 / BH
			k.o.Image = OBR[obraz]
			k.o.ImageTransparency, k.o.ImageColor3 = 0, B.BIEL
			k.o.Position, k.o.Size = UO(od - x0, 0), UO(x0 + w - od, h)
			k.o.ImageRectOffset, k.o.ImageRectSize = V2(floor((od - BW / 2 + IW) * s), floor((y0 + BH / 2) * s)), V2(floor((x0 + w - od) * s), floor(h * s))
		end
	end
	self:_schowaj()
	self.ban.Visible = false
	for _, r in self.rysy do r.ile = nil end
	local t = self.tajny
	self.tajny = nil
	self:_przygotuj(t[1], t[2])
	self.nt.stoi, self.odgl.wciaga = true, nil -- „staje” już było; przed drugim wybuchem literki znowu wpadają do książki
	for _, u in self.ulot do u.k = nil end
end
-- znaki nazwy: stają po kolei na środku, przy wybuchu odsuwają się na boki, a potem siadają na banerze → x, y, bok
function P:_znakTajny(o, e, i, W, H, bx, by)
	local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO) / o.LOT
	if x <= 0 then return nil end
	local bok = min(200, 0.2 * W) -- na środku: cztery znaki na całą szerokość
	local py = H * 0.40
	local px, r = W / 2 + (i - 2.5) * 1.12 * bok, bok
	local taj = self.nt.taj
	if taj.uklad == "boki" then px, py, r, bok = (if i <= 2 then 0.12 else 0.88) * W, (if i % 2 == 1 then H * 0.29 else H * 0.63), 0.86 * bok, 0.86 * bok end
	if taj.uklad == "bable" then -- na przemian wyżej i niżej, jak fala, więc między znakami zostaje miejsce na wieloryba
		bok *= 0.80
		px, py = W * ({ 0.108, 0.232, 0.776, 0.892 })[i], H * (if i % 2 == 1 then 0.25 else 0.58)
		local t = (x - 1) * o.LOT
		if x < 1 then
			local u = 1 - (1 - x) ^ 2.2
			return px + 26 * sin(7 * x + i) * (1 - x), py + 0.62 * H * (1 - u), bok * (0.35 + 0.65 * u)
		end
		px, py, r = px + 5 * sin(1.3 * e + 2 * i), py + 9 * sin(1.9 * e + 1.7 * i) - 26 * exp(-6 * t) * sin(11 * t), bok * (1 + 0.16 * exp(-7 * t) * cos(15 * t))
		if e < o.WYBUCH then return px, py + 0.10 * H * gladko(o.STAJE, o.WYBUCH, e) ^ 2, r end
		bok /= 0.80
	elseif taj.uklad == "kolumna" then -- jak zwój: jeden pod drugim, z prawej
		bok = min(0.2 * W, 0.215 * H)
		px, py, r = 0.855 * W, H * (0.055 + 0.2225 * (i - 0.5)), bok
		if e < o.WYBUCH then return px, py, r end
		bok = min(200, 0.2 * W)
	elseif taj.uklad == "orbita" then
		bok *= 0.82
		local t = max(0, (x - 1) * o.LOT)
		local u = min(1, x)
		local kat = rad(({ 213, 147, 327, 33 })[i]) + 0.09 * (e - o.ZNAK_OD - i * o.ZNAK_CO) - 2.6 * (1 - u) ^ 2
		local dal = (1 - (1 - u) ^ 2) * (1 + 0.10 * exp(-8 * t) * sin(14 * t)) * (1 - 0.30 * gladko(o.STAJE + 0.1, o.WYBUCH, e) ^ 2)
		if e >= o.WYBUCH then dal = 0.7 end
		px, py, r = W / 2 + 0.375 * W * dal * cos(kat), 0.43 * H + 0.30 * H * dal * sin(kat), bok * (0.12 + 0.88 * u) * (1 + (if x > 1 then 0.18 * exp(-9 * t) * cos(17 * t) else 0))
		if e < o.WYBUCH then return px, py, r end
		bok /= 0.82
	elseif taj.pisze then -- ołówek pisze go w miejscu; potem lekko odskakuje
		if x < 1 then return px, py, r end
		local po = (x - 1) * o.LOT
		r = bok * (1 + 0.14 * exp(-10 * po) * cos(19 * po))
	elseif x < 1 then r = bok * (if taj.uklad == "boki" then 1.7 - 0.7 * x * x else 2.6 - 1.6 * x * x) * min(1, 5 * x) -- wbija się w ekran z wysoka
	else
		local po = (x - 1) * o.LOT
		r = bok * (1 - 0.16 * exp(-10 * po) * cos(19 * po))
		py += 4 * sin(2.2 * e + i) * min(1, 2 * po)
	end
	local cis = gladko(o.STAJE, o.WYBUCH, e)
	if taj.uklad == "boki" then -- już stoją po bokach
		if e < o.WYBUCH then return px, py, r end
		bok /= 0.86
	end
	if e < o.WYBUCH then return px + (W / 2 - px) * 0.10 * cis, py, r * (1 - 0.10 * cis) end
	local u = if taj.uklad == "kolumna" then 0 else 1 - (1 - min(1, (e - o.WYBUCH) / 0.45)) ^ 3 -- SILENT LOTUS: zwój zostaje na swoim miejscu, nic nie przelatuje przed kwiatem
	local lewy = i <= 2
	local wys = if i % 2 == 1 then H * 0.29 else H * 0.63
	px, py, r = px + ((if lewy then 0.12 * W else 0.88 * W) - px) * u, py + (wys + 6 * sin(1.7 * e + 2 * i) - py) * u, r + (0.86 * bok - r) * u
	local s = clamp01((e - (o.SIADAJA[i] - 0.34)) / 0.34)
	local v = s ^ 2.2
	return px + (bx + ZNAKI_XT + (i - 1) * ZNAKI_COT - px) * v, py + (by + ZNAKI_Y - py) * v + 30 * sin(pi * v), r + (ZNAK_T - r) * v
end
function P:_mrok(sc, e, sk, poz, W, H) -- od rozpadu do wybuchu
	local o = sc.os
	local q = e - o.ROZPAD
	local n = self.nt
	-- kawałki banera: najpierw rozchylają się, potem spadają, każdy trochę inaczej
	local kawS = if n.taj.kawalki == "platki" or n.taj.kawalki == "tona" then 2.3 else 1.15
	local kam = workspace.CurrentCamera:WorldToScreenPoint(sc.cf * (if n.taj.kawalki == "zapada" then PUNKT_G else STRONY_)) -- dokąd wracają literki: do książki albo do punktu światła
	local sx, sy = (kam.X - poz.X) / sk, (kam.Y - poz.Y + (self.przes or 0)) / sk
	for i, k in self.kaw do
		local jest = q < kawS
		if k.f.Visible ~= jest then k.f.Visible = jest end
		if jest then
			local kx, ky = (i - 1) % KAW_X - (KAW_X - 1) / 2, (i - 1) // KAW_X
			local v = 0.8 + 0.5 * los(i, 51)
			local u = max(0, q - 0.05 * los(i, 52))
			local co = n.taj.kawalki
			if co == "tona" then -- ABYSS BREAKER: kawałki toną, kołyszą się i sinieją
				local b = gladko(0.15, 1.1, q)
				k.o.ImageColor3 = B.BIEL:Lerp(RGB(44, 78, 176), b)
				k.f.BackgroundColor3, k.s.Color = k.tlo:Lerp(RGB(10, 24, 84), b), ZLOTA[2]:Lerp(RGB(60, 120, 226), b)
				k.f.Position = UO(k.x + kx * 34 * u ^ 0.7 + 30 * sin(2.3 * u + 1.7 * i) * min(1, u), k.y + 46 * u + (110 + 90 * v) * u * u)
				k.f.Rotation = 20 * sin(1.9 * u + 2.1 * i) * min(1, 1.4 * u)
				continue
			elseif co == "platki" then -- SILENT LOTUS: kawałki bledną do bieli, robią się płatkami i kołysząc się opadają na wodę
				local b = gladko(0.05, 0.55, q)
				local kon = 1 - gladko(1.75 + 0.35 * los(i, 54), 2.0 + 0.30 * los(i, 54), q)
				local wah = sin(3.1 * u + 6 * los(i, 55))
				k.o.ImageTransparency = b
				k.f.BackgroundColor3, k.s.Color, k.s.Thickness = k.tlo:Lerp(B.BIEL, b), ZLOTA[2]:Lerp(RGB(196, 184, 204), b), 4 - 1 * b
				k.f.Size = UO((BW / KAW_X * (1 - b) + 50 * b) * kon, (BH / KAW_Y * (1 - b) + 26 * b) * kon)
				k.f.Position = UO(k.x + kx * 40 * u + 46 * wah * b, k.y + (150 + 70 * v) * u - 16 * math.abs(wah) * b)
				k.f.Rotation = 38 * wah * b
				continue
			elseif co == "zapada" then -- GENESIS PAW: wszystko wpada w jeden punkt
				local w = math.clamp((q - 0.10 - 0.18 * los(i, 56)) / 0.52, 0, 1) ^ 2.4
				local a = 2.2 * w
				local dx, dy = (k.x + kx * 30 * min(1, 3 * u) - sx) * (1 - w), (k.y - sy) * (1 - w)
				k.f.Position = UO(sx + dx * cos(a) - dy * sin(a), sy + dx * sin(a) + dy * cos(a))
				k.f.Rotation = 160 * w * (if i % 2 == 0 then 1 else -1)
				k.f.Size = UO(BW / KAW_X * (1 - w), BH / KAW_Y * (1 - w))
				k.s.Thickness = 4 * (1 - w)
				if w >= 1 then k.f.Visible = false end
				continue
			elseif co == "puch" then -- INFINITE DREAM: kawałki odpływają w górę jak puch
				k.f.Position = UO(k.x + kx * 46 * u ^ 0.7 + 26 * sin(3.2 * u + i), k.y - 60 * u - 560 * v * u * u)
				k.f.Rotation = 16 * sin(2.6 * u + i) * min(1, 2 * u)
				continue
			end
			if n.taj.pisze then -- FINAL CHAPTER: z kawałków schodzi kolor, zostają puste kadry mangi: biel w czarnej ramce
				local b = gladko(0.10, 0.45, q)
				k.o.ImageTransparency = b
				k.f.BackgroundColor3, k.s.Color = k.tlo:Lerp(B.BIEL, b), ZLOTA[2]:Lerp(B.ATRAMENT, b)
			end
			k.f.Position = UO(k.x + kx * (26 + 60 * v) * u ^ 0.7, k.y + (ky - 0.5) * 60 * min(u, 0.3) - 90 * v * u + 1150 * v * u * u)
			k.f.Rotation = (if i % 2 == 0 then 1 else -1) * (8 + 70 * los(i, 53)) * u * u
		end
	end
	-- żarówki: gasną z góry na dół, a każdy znak zapala ćwierć ekranu na złoto
	self:_miejsca(W, H)
	local ile = 0
	for i = 1, #n.lit do if e >= o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT then ile = i end end
	if n.byly < ile then
		n.byly = ile
		n.trafC = e
	end
	local pelno = if ile > 0 then (ile - 1 + min(1, (e - (n.trafC or e)) / 0.2)) / #n.lit else 0
	local gaz = e >= o.STAJE + 0.16
	for i, z in self.zarE do
		if not z.n.Visible then z.n.Visible = true end
		swiec(z, not gaz and z.wys < pelno, if i % 3 == 0 then n.zar[3] else n.zar[i % 2 + 1])
	end
	self.szyna.Visible = true
	self.luna.BackgroundTransparency = 1 - 0.62 * (1 - gladko(0, 0.7, q))
	-- literki wracają z brzegów ekranu do książki, gdy strony lecą wstecz
	local gest = gladko(o.WSTECZ - 0.1, o.WSTECZ_K - 0.4, e)
	for m, u in self.ulot do
		local ZYCIE = 1.0 - 0.3 * gest
		local c = (e + 3 * los(m, 61)) / ZYCIE
		local x, k = c % 1, 2000 + floor(c) * ULOTNE + m
		local od = e - x * ZYCIE -- kiedy wyruszyła: tylko w czasie cofania
		local widac = od > o.WSTECZ - 0.2 and e < o.WSTECZ_K + 0.12 and m <= 4 + 10 * gest and n.taj.literki ~= false
		if u.n.Visible ~= widac then u.n.Visible = widac end
		if widac then
			local v = x ^ 1.8
			local a = 2 * pi * los(k, 62) + 2.6 * v
			local r = (0.30 + 0.24 * los(k, 63)) * W * (1 - v)
			local b = (30 + 34 * los(k, 64)) * min(1, 6 * x) * (1 - 0.75 * v)
			u.n.Position, u.n.Size = UO(sx + r * cos(a), sy + 0.7 * r * sin(a)), UO(b, b)
			if n.taj.kawalki == "tona" then -- w głębinie literki lecą w górę jak bąble
				local s1 = los(k, 63) - 0.5
				u.n.Position = UO(sx + s1 * W * (0.10 + 0.75 * x) + 22 * sin(6 * x + m), sy - 0.95 * H * x ^ 1.3)
				u.n.Size = UO(b * (0.5 + x), b * (0.5 + x))
			end
			if u.k ~= k then
				u.k = k
				u.n.ZIndex = 5
				B.dajObraz(u.n, znaki[floor(los(k, 9) * #znaki) + 1])
				u.n.ImageColor3 = if k % 3 == 0 or n.taj.pisze then B.BIEL else n.zar[k % 2 + 1]
			end
		end
	end
	-- znaki nazwy i kurz spod każdego uderzenia
	for i, l in self.lit do
		local x, y, r = self:_znakTajny(o, e, i, W, H, 0, 0)
		if l.Visible ~= (x ~= nil) then l.Visible = x ~= nil end
		if x then
			l.Position, l.Size = UO(floor(x + 0.5), floor(y + 0.5)), UO(r, r)
			n.srodek = n.srodek or {}
			n.srodek[i] = { x, y, r }
		end
	end
	if n.taj.pisze then self:_pisze(sc, o, e, sk, poz, W, H) elseif n.taj.uklad == "kolumna" then self:_maluj(sc, o, e, W, H) end
	local y = if n.trafC then (e - n.trafC) / 0.45 else 2
	local zn = n.srodek and n.srodek[ile]
	for i, f in self.iskry do
		local widac = y < 1 and zn ~= nil
		if f.Visible ~= widac then f.Visible = widac end
		if widac then
			local krazy = n.taj.uklad == "orbita" -- w pustce nic nie spada: pył rozchodzi się spiralą
			local a = 2 * pi * (i + 0.6 * los(i, 3)) / ISKRY + (if krazy then 2.2 * y else 0)
			local r = zn[3] * (0.50 + (0.35 + 0.35 * los(i, 4)) * (1 - (1 - y) ^ 2.4))
			f.Position = UO(zn[1] + 1.1 * r * cos(a), zn[2] + r * sin(a) + (if krazy then 0 elseif n.taj.uklad == "bable" then -90 else 50) * y * y)
			local w = 18 * (1 - y) ^ 0.7
			if n.taj.uklad == "kolumna" then -- z pędzla spada kilka kropel tuszu w barwie znaku
				w = if i <= 4 then 12 * (1 - y) ^ 0.5 else 0
				f.BackgroundColor3 = n.taj.znaki[ile]
				f.Position = UO(zn[1] + zn[3] * (0.5 * los(i + 9 * ile, 5) - 0.25), zn[2] + 0.46 * zn[3] + 64 * y * y)
			end
			f.Size = UO(w, w)
		end
	end
end

-- FINAL CHAPTER: ołówek dopisuje znaki kreska po kresce, każdy w osobnym czarnym kadrze (to cztery kawałki zwykłego banera). Znak odsłania się pasami, raz w prawo, raz w lewo, a czubek jest zawsze tam, gdzie kończy się kreska.
local PASY = 5
function P:_pisze(sc, o, e, sk, poz, W, H)
	local n = self.nt
	local ol = self.olow
	local od1 = o.PYTAJ - 0.45
	local widac = e > od1 and e < o.STAJE + 0.45
	if ol.Visible ~= widac then ol.Visible = widac end
	local PISZE = sc.PISZE
	local cx, cy, szybko = nil, nil, 26 -- dokąd idzie czubek
	local kawalek = self.ulot[1].n
	for i, l in self.lit do
		local koniec = o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT
		local x = (e - koniec + PISZE) / PISZE
		local k = self.kaw[i].f
		if x > -0.2 then -- kadr
			local px, py, r = self:_znakTajny(o, max(e, koniec), i, W, H, 0, 0)
			if x < 1 then r /= 1.14 end
			local u = min(1, (x + 0.2) / 0.35)
			local bok = 1.06 * r * (1 - exp(-6 * u) * cos(7 * u))
			k.Visible, k.BackgroundColor3, k.Rotation = true, TUSZ, ({ -2, 1.5, -1.5, 2 })[i]
			self.kaw[i].o.Visible, self.kaw[i].s.Color = false, B.BIEL
			k.Position, k.Size = UO(floor(px + 0.5), floor(py + 0.5)), UO(bok, bok)
			n.wzorZ = n.wzorZ or {}
			if x > 0 and x < 1 then
				local w = n.wzorZ[i]
				if not w then
					B.dajObraz(l, n.lit[i])
					w = { l.ImageRectOffset, l.ImageRectSize }
					n.wzorZ[i] = w
					self.ulot[1].k = nil
					kawalek.Image, kawalek.ResampleMode, kawalek.ImageColor3, kawalek.ZIndex = l.Image, l.ResampleMode, l.ImageColor3, 6
				end
				local pas, f = floor(x * PASY), x * PASY % 1
				local wPrawo = pas % 2 == 0
				local hp, hr = r / PASY, w[2].Y / PASY
				l.Visible = pas > 0
				l.ImageRectOffset, l.ImageRectSize = w[1], V2(w[2].X, hr * pas)
				l.Position, l.Size = UO(px, py - r / 2 + hp * pas / 2), UO(r, hp * pas)
				kawalek.Visible = f > 0.05
				local x0 = if wPrawo then 0 else 1 - f
				kawalek.ImageRectOffset, kawalek.ImageRectSize = w[1] + V2(w[2].X * x0, hr * pas), V2(w[2].X * f, hr)
				kawalek.Position, kawalek.Size = UO(px - r / 2 + r * (x0 + f / 2), py - r / 2 + hp * (pas + 0.5)), UO(r * f, hp)
				cx, cy, szybko = px - r / 2 + r * (if wPrawo then f else 1 - f), py - r / 2 + hp * (pas + 0.35 + 0.5 * f), 90
			elseif x >= 1 then
				if n.wzorZ[i] ~= true then -- cały
					n.wzorZ[i] = true
					B.dajObraz(l, n.lit[i])
				end
			else
				l.Visible = false
				cx, cy = px - r / 2, py - r / 2 + 0.07 * r
			end
		else
			l.Visible = false
			if k.Visible and e > o.ZNIKA then k.Visible = false end
		end
	end
	if not widac then return end
	if not cx then
		if e < o.ZNIKA then -- stuka po kolei w trzy „?”
			local i = math.clamp(floor((e - o.PYTAJ + 0.16) / o.PYT_CO) + 1, 1, 3)
			local q = workspace.CurrentCamera:WorldToScreenPoint(sc.cf * V3((i - 2) * 3.3 + 0.5, 6.6, -4.6))
			local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
			cx, cy = (q.X - poz.X) / sk + 10, (q.Y - poz.Y + (self.przes or 0)) / sk - (if x < 0 then 60 * min(1, -9 * x) else 0)
			if e > o.PYTAJ + 3 * o.PYT_CO + 0.1 then cx, cy = 0.80 * W + 10 * sin(3 * e), 0.62 * H + 14 * sin(4.3 * e) end -- zastanawia się
		elseif e < o.ZNAK_OD + 1 then cx, cy = 0.55 * W, 0.62 * H
		else cx, cy, szybko = 1.25 * W, -0.35 * H, 7 end -- skończone: odlatuje
	end
	if not n.olX or e < od1 + 0.02 then n.olX, n.olY = 1.1 * W, -0.2 * H end
	local w = 1 - exp(-szybko * math.clamp(e - (n.olE or e), 0, 0.1))
	n.olE = e
	n.olX, n.olY = n.olX + (cx - n.olX) * w, n.olY + (cy - n.olY) * w
	ol.Position = UO(n.olX, n.olY)
	ol.Rotation = 34 + math.clamp((n.olX / W - 0.5) * 16, -9, 9)
end

-- SILENT LOTUS: pędzel schodzi w dół kolumny jednym ruchem; znak odsłania się za nim z góry na dół
function P:_maluj(sc, o, e, W, H)
	local n = self.nt
	local PISZE = sc.PISZE
	local pe = self.pedz
	local od1 = o.ZNAK_OD - 0.55
	local widac = e > od1 and e < o.STAJE + 0.40
	if pe.Visible ~= widac then pe.Visible = widac end
	local cx, cy, szybko, ktory = nil, nil, 13, 1
	n.wzorZ = n.wzorZ or {}
	for i, l in self.lit do
		local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO - o.LOT + PISZE) / PISZE
		local px, py, r = self:_znakTajny(o, o.STAJE, i, W, H, 0, 0)
		if x <= 0 then
			l.Visible = false
			if not cx then cx, cy, ktory = px - 0.2 * r, py - 0.55 * r, i end
		elseif x < 1 then
			local w = n.wzorZ[i]
			if not w then
				B.dajObraz(l, n.lit[i])
				w = { l.ImageRectOffset, l.ImageRectSize }
				n.wzorZ[i] = w
			end
			local u = floor(x * 13) / 13 -- skok o piksel znaku
			l.Visible = u > 0
			l.ImageRectOffset, l.ImageRectSize = w[1], V2(w[2].X, w[2].Y * u)
			l.Position, l.Size = UO(px, py - r / 2 + r * u / 2), UO(r, r * u)
			cx, cy, szybko, ktory = px + 0.36 * r * sin(2 * pi * 2 * x), py - r / 2 + r * x, 60, i
		elseif n.wzorZ[i] ~= true then
			n.wzorZ[i] = true
			B.dajObraz(l, n.lit[i])
		end
	end
	if not widac then return end
	if not cx then cx, cy, szybko = 1.3 * W, 0.9 * H, 5 end -- skończone: odjeżdża powoli za brzeg
	if not n.olX then n.olX, n.olY = 1.2 * W, 0.1 * H end
	local w = 1 - exp(-szybko * math.clamp(e - (n.olE or e), 0, 0.1))
	n.olE = e
	n.olX, n.olY = n.olX + (cx - n.olX) * w, n.olY + (cy - n.olY) * w
	pe.Position = UO(n.olX, n.olY)
	pe.Rotation = 24 + math.clamp((n.olX - 0.855 * W) * 0.09, -10, 10)
	local kol = if e > o.STAJE - 0.1 then n.taj.znaki[4] else n.taj.znaki[ktory]
	if n.pedK ~= kol then
		n.pedK = kol
		for _, f in self.pedzT do f.BackgroundColor3 = kol end
	end
end

---------------------------------------------------------------- akt pierwszy: żarówki dookoła ekranu, tabliczka szczebla i literki jak popcorn
local function bieg(x) return if x < 1.8 then 4 * x + 3.1 * x * x else 17.2 + 15 * (x - 1.8) end -- ile kroków zrobił rząd żarówek: coraz szybciej, potem równo
function P:_miejsca(W, H) -- miejsca żarówek liczą się raz na rozmiar ekranu, w równych odstępach po prostokącie szyny
	if self.wymE == W * 10000 + H then return end
	self.wymE = W * 10000 + H
	local w, h = W - 36, H - 36
	for i, z in self.zarE do
		local s = ((i - 0.5) / BRZEG * 2 * (w + h) + w / 2 + h + w) % (2 * (w + h)) -- od środka dolnego brzegu
		local x, y
		if s < w then x, y = s, 0 elseif s < w + h then x, y = w, s - w elseif s < 2 * w + h then x, y = 2 * w + h - s, h else x, y = 0, 2 * (w + h) - s end
		z.n.Position = UO(floor(18.5 + x), floor(18.5 + y))
		z.wys = 1 - math.abs((i - 0.5) / BRZEG * 2 - 1) -- 0 przy dolnym środku, 1 u góry
	end
end
function P:_brzegi(sc, e, W, H)
	local start = 0.40 -- żarówki wskakują jedna za drugą z dołu w górę, obiema stronami
	self:_miejsca(W, H)
	local o, stop = sc.os, sc:stopien() -- 1–6: bęben wspina się po rzadkościach
	local wah = sc:waha()
	local peka = o and o.PEKA and e >= o.PEKA and stop < o.nr
	local gaz = o and (e >= o.STAJE + 0.16 or o.PEKA and e >= o.SZCZEBLE[5] + 0.16 and e < o.PEKA) -- cisza: wszystko gaśnie
	local krok = floor(1.8 * bieg(max(0, self.zeg - start - 0.2))) -- cztery światła po cztery żarówki: biegną do 27 na sekundę, a jedna żarówka mruga najwyżej trzy razy
	local pelno, bieg9 = 0, floor(self.zeg * 9)
	if peka then -- czerwone światło drugi raz obiega cały ekran, coraz szybciej, i spotyka się u góry dokładnie wtedy, gdy zapala się MYTHIC
		local od = if stop >= 6 then o.SZCZEBLE[6] else o.PEKA -- DIVINE: po czerwonym jeszcze raz, w barwie zorzy
		pelno = 0.04 + 0.96 * ((e - od) / ((if stop >= 6 then o.STAJE else o.SZCZEBLE[6]) - od)) ^ 1.7
	elseif stop > 0 then -- każdy szczebel zapala następną piątą część; gdy kartka się waha, światło już sięga dalej
		pelno = (stop - 1 + min(1, (e - o.SZCZEBLE[stop]) / 0.16) + 0.4 * wah) / 5
	end
	local kr = if peka then sc:szczebel(max(6, stop + 1)).kolor elseif stop > 0 then sc:szczebel(stop).kolor else nil
	for i, z in self.zarE do
		local jest = e > start + 0.36 * z.wys
		if z.n.Visible ~= jest then z.n.Visible = jest end
		if not jest then continue end
		if gaz then swiec(z, false, kr)
		elseif stop == 0 then swiec(z, (i + krok) % 10 < 4, self.swiatla[i % #self.swiatla + 1])
		elseif stop >= 6 and not peka then swiec(z, true, if (i + bieg9) % 3 == 0 then ZLOTA[1] else kr) -- ponad skalą: dwie barwy gonią się dookoła
		elseif stop == 5 and not peka then swiec(z, z.wys < pelno and (i - bieg9) % 4 ~= 0, kr) -- pełna skala: światło biegnie
		elseif stop >= 6 then swiec(z, true, if z.wys < pelno then kr else sc:szczebel(stop).kolor)
		else swiec(z, z.wys < pelno, kr)
		end
	end
	self.szyna.Visible = e > start

	-- tabliczka: nazwa szczebla wskakuje razem ze światłem, każda następna większa; w ciszy zjeżdża z ekranu, a gdy złoto pęka, wraca i trzęsie się
	local tab = sc.tablica -- strzał za gole: stoi od początku aktu i podskakuje przy każdym szczeblu
	local q = if stop > 0 then e - o.SZCZEBLE[stop] elseif tab and o then e - o.AKT - 0.15 else -1
	self.szcz.Visible = q > 0 and sc.cisza < 0.95
	if q <= 0 then return end
	if tab then stop = max(stop, 3) end
	if self.szczNr ~= stop then
		self.szczNr = stop
		local rz = sc:szczebel(stop)
		self.szczT.Text = tab or rz.nazwa
		B.barwaRz(self.szczT, rz, 0.25)
		B.dajObraz(self.szczR, if stop >= 6 then Kafle.rama(rz.id, "124x24") elseif stop == 5 then Kafle.rama(rz.id, "100x18") elseif stop > 2 then "tablK_100x18" else "tablK_76x18", true)
		self.szczB.Size = self.szczR.Size + UO(-24, -28) -- ramki od piątego szczebla są puste w środku
	end
	local drga = max(wah, if peka then min(1, 3 * (e - o.PEKA)) else 0)
	self.szczS.Scale = (0.80 + 0.05 * stop) * (1 + (0.22 + 0.05 * stop) * exp(-8 * q) * cos(15 * q))
	self.szcz.Position = U2(0.5, floor(4 * drga * sin(43 * e) + 0.5), 1, floor(-72 - 5 * drga + 170 * sc.cisza ^ 2 + 0.5))
end
-- literka: miejsce w układzie kotka zależy od jej wieku, więc rośnie sama, gdy zbliża się do kamery
local STRONY = V3(0, 4.20, -3.66)
local PION = rad(54)
local NORM, WGORE = V3(0, sin(PION), cos(PION)), V3(0, cos(PION), -sin(PION))
function P:_literki(sc, e, sk, poz)
	local kam = workspace.CurrentCamera
	local f = kam.ViewportSize.Y / 2 / math.tan(rad(kam.FieldOfView) / 2) / sk
	local wyb = if sc.os then e - sc.os.WYBUCH else -1
	local ost = if sc.os then sc.ost else math.huge
	-- numery literek: najpierw NAOTW z otwarcia, potem po dwie na kartkę; każde miejsce w puli ma swoją najnowszą
	local naj = (if e >= sc.BUCH then NAOTW else 0) + 2 * min(sc.kartka, ost)
	local ileW = if self.nt then self.nt.k.liter else 0
	local tw = if wyb >= 0 then sc:zamarcie(wyb) else 0 -- wybuch na mgnienie zastyga
	local wir = if wyb < 0 then sc.cisza else 0 -- w ciszy wirem wpadają z powrotem do książki
	local kw, sw, zost = cos(3.6 * wir ^ 1.5), sin(3.6 * wir ^ 1.5), 1 - wir ^ 2
	for m, u in self.ulot do
		local od, dl, k, kolor
		if wyb >= 0 then -- wybuch: rozlatują się wieńcem na wszystkie strony i nie zasłaniają znaków nazwy
			if m <= ileW then k, od, dl, kolor = 1000 + m, e - tw, 0.44 + 0.14 * los(m, 8), self.nt.kolor end
		else
			k = naj - (naj - m) % ULOTNE
			if k > NAOTW then
				local i = (k - NAOTW + 1) // 2
				od, dl, kolor = sc:strona(i) + (if k % 2 == 0 then 0.05 else 0), 1.05, sc:barwaKartki(i) or self.swiatla[k % #self.swiatla + 1]
			elseif k >= 1 then
				od, dl, kolor = sc.BUCH + 0.05 * (k - 1), 0.95, self.swiatla[k % #self.swiatla + 1]
			end
		end
		local x = if kolor then (e - od) / dl else -1
		local n = u.n
		local widac = x > 0 and x < 1 and wir < 0.9 -- na chwilę przed wybuchem zostaje tylko światło
		if widac then
			local wys, bok, gora
			if wyb >= 0 then
				local kat, r = 2 * pi * (m + 0.5 * los(m, 2)) / ileW, 0.3 + (3.6 + 1.6 * los(m, 4)) * (1 - (1 - x) ^ 2.6)
				wys, bok, gora = 1.6 * x, 1.25 * r * cos(kat), r * sin(kat) - 1.2 * x * x
			else -- fontanna: raz w lewo, raz w prawo; sąsiednie łuki mają różny rozstaw, więc literki się nie zlepiają
				local a = (k // 2 * 0.618) % 1
				bok = (if k % 2 == 0 then 1 else -1) * (0.25 + (1.5 + 2.5 * a) * (1 - (1 - x) ^ 1.5))
				gora = (4.9 - 1.5 * a) * x - 6.2 * x * x
				wys = 0.15 + (1.5 + 0.9 * los(k, 1)) * x ^ 0.8
				bok, gora, wys = (bok * kw - gora * sw) * zost, (bok * sw + gora * kw) * zost, wys * zost
			end
			local p = STRONY + NORM * wys + V3(bok, 0, 0) + WGORE * gora
			local q = kam:WorldToScreenPoint(sc.cf * p)
			widac = q.Z > 0.6
			if widac then
				n.Position = UO((q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk)
				local r = max(8, 0.58 * f / q.Z * min(1, x * 9) * (1 + 0.5 * exp(-14 * x) * sin(20 * x)) * (1 - 0.8 * wir * wir)) * (1 - gladko(0.78, 1, x))
				n.Size = UO(r, r)
				if u.k ~= k then
					u.k = k
					n.ZIndex = if wyb >= 0 then 2 else 5 -- po wybuchu lecą za banerem
					B.dajObraz(n, znaki[floor(los(k, 9) * #znaki) + 1])
					n.ImageColor3 = kolor:Lerp(B.BIEL, 0.12)
				end
			end
		end
		if n.Visible ~= widac then n.Visible = widac end
	end
end

---------------------------------------------------------------- jedna klatka
local function wskocz(o, e, sila) -- pojawienie się napisu ze sprężyną
	local widac = e > 0
	if o.Visible ~= widac then o.Visible = widac end
	if not widac then return end
	local z = o:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, o)
	if e < 0.75 then z.Scale = 1 + (sprezyna(e) - 1) * (sila or 1) elseif e < 0.9 then z.Scale = 1 end
end
local function siadl(o, i) return if o.SIADAJA then o.SIADAJA[i] else o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT end -- kiedy i-ty znak siada na banerze
-- żarówki na ramie: i-ty znak zapala swoją ćwiartkę, w czasie liczenia światło biega, a pełna liczba mruga wszystkimi
function P:_rama(n, o, e)
	local moc, kol = n.nr, n.kolor
	local cw = RAMY / LITER
	local q = e - o.PELNA
	local mrugaja = q >= 0 and q < n.k.mrug * MRUG
	local zap = mrugaja and q % MRUG >= MRUG / 2
	if mrugaja and n.mrug < q // MRUG + 1 then
		n.mrug = q // MRUG + 1
		self:_graj("zarowki", n.mrug)
	end
	local krok, bieg5 = floor(self.zeg * 15), floor(self.zeg * 5)
	for i, z in self.zarB do
		local tak, k = nil, kol
		if e < o.SIADA then -- kolejne światła biegną po ramie, gdy siada znak
			local c = (i - 1) // cw
			tak = e >= siadl(o, c + 1) + 0.016 * ((i - 1) % cw)
		elseif q < 0 then
			tak = (i - krok) % 8 > 1
		elseif mrugaja then
			tak = not zap
		else
			tak = moc < 3 or moc >= 6 or (i - bieg5) % 4 ~= 0 -- od rzadkich zostaje spokojny bieg
			if moc >= 6 and (i - bieg5) % 3 == 0 then k = ZLOTA[1] end
		end
		swiec(z, tak, k)
	end
	-- od epickich wraca też rząd dookoła ekranu i mruga razem z ramą; przy MYTHIC świeci od chwili, gdy z klocków powstało godło
	if moc >= 4 and q >= 0 or moc >= 6 and e >= o.GODLO then
		local bieg8 = floor(self.zeg * (if moc >= 6 then 8 else 6))
		for i, z in self.zarE do
			if not z.n.Visible then z.n.Visible = true end
			if moc >= 6 then swiec(z, not zap, if n.taj and n.taj.zar then n.zar[(i + bieg8) % 3 + 1] elseif (i + bieg8) % 3 == 0 then ZLOTA[1] else kol)
			else swiec(z, if mrugaja then not zap elseif moc == 5 then (i - bieg8) % 4 ~= 0 else (i - bieg8) % 3 == 0, if moc == 5 then ZLOTA[i % 2 + 1] else kol)
			end
		end
		self.szyna.Visible = true
	end
end

-- klocki, które wybuch wyrzuca ze stron prosto na gracza, i konfetti finału; to ta sama pula, bo klocki znikają, zanim liczba jest pełna
function P:_klocki(n, sc, wyb, q5, sx, sy, W, H)
	local moc, k = n.nr, n.k
	local tw = sc:zamarcie(wyb)
	local bx, by = floor(W / 2), n.by
	if n.szybko == nil then n.szybko = (sc.tempo or 1) > 2 end -- kto przyspieszył, dostaje o połowę mniej klocków przed oczami
	local blok = if n.szybko then k.blok // 2 else k.blok
	local jak, fin = n.taj and n.taj.wybuch, n.taj and n.taj.finisz
	if jak == "cisza" then blok = 0 end
	if n.fala and tw > FALA_S then self:_ubierz(n, false) end
	if fin and q5 > 0 and not n.finU then
		n.finU = true
		self:_ubierz(n, false, fin)
	end
	for i, f in self.skrawki do
		local x, y, r = nil, nil, n.bok[i] -- miejsce i bok; bez miejsca klocek się nie pokazuje
		local obr = 0
		local z = tw / (0.42 + 0.03 * moc + 0.22 * los(i, 1))
		if n.fala then -- fala przetacza się z lewej na prawą, tak jak skacze wieloryb
			local kol, rzad = (i - 1) % FALA_K, (i - 1) // FALA_K
			local bok = W / FALA_K
			local px = (kol + 0.5) * bok
			local d = (px - W * (1.75 * tw / FALA_S - 0.35)) / (0.30 * W)
			local wys = 0.53 * H * exp(-d * d)
			if rzad < (if n.szybko then 2 else 3) and wys > 10 then x, y, r = px, H + bok * (rzad + 0.45) - floor(wys / 8 + 0.5) * 8, 1.02 * bok end
		elseif jak == "gwiazdy" and z < 1 then -- wielki wybuch: im dalej, tym szybciej i większe
			if i <= blok and z > 0 then
				local a = 2 * pi * (i * 0.618 % 1)
				local d = 16 + (0.50 + 0.25 * los(i, 2)) * W * z ^ 1.7
				x, y = sx + d * cos(a), sy + 0.80 * d * sin(a)
				r = (8 + (44 + 40 * los(i, 3)) * z ^ 1.2) * (1 - gladko(0.85, 1, z))
			end
		elseif z < 1 then
			if i <= blok and z > 0 then -- rośnie, bo leci na gracza, i ucieka za brzeg ekranu
				local a = 2 * pi * (i * 0.618 % 1)
				local d = 30 + (0.42 + 0.30 * los(i, 2)) * W * z ^ 1.35
				x, y = sx + d * cos(a), sy + 0.72 * d * sin(a)
				r = (12 + (26 + 7 * moc + 26 * los(i, 3)) * z) * (1 - gladko(0.82, 1, z))
				obr = 90 * floor(4 * los(i, 4))
			end
		elseif fin == "bable" then -- ABYSS BREAKER: nic nie pada, bąble lecą z dna w górę
			local dl = 2.8 + 1.8 * los(i, 3)
			local tt = q5 - 1.4 * los(i, 4)
			if i <= k.konf and tt > 0 then
				local u, j = tt % dl / dl, i + tt // dl * 40
				x, y = W * los(j, 5) + 20 * sin(7 * u + i), H + 30 - (H + 60) * u ^ 1.2
				if i % 4 ~= 0 then r = 20 + 26 * los(j, 6) end
			end
		elseif fin == "platki" then -- SILENT LOTUS: kilka płatków, powoli
			local dl = 4.6 + 2.2 * los(i, 3)
			local tt = q5 - 2.4 * los(i, 4)
			if i <= 12 and tt > 0 then
				local u, j = tt % dl / dl, i + tt // dl * 40
				x, y, r = W * los(j, 5) + 54 * sin(8 * u + i), -30 + (H + 60) * u, 18 + 10 * los(i, 6)
				obr = 34 * sin(8 * u + i + 0.7)
			end
		elseif fin == "orbity" then -- GENESIS PAW: trzy planety z ogonami krążą po orbitach dookoła banera, chowają się za nim i wylatują dołem
			local nr, ogon = (i - 1) % 3, (i - 1) // 3
			if i <= 18 and q5 > 0.14 * ogon then -- ogon wysuwa się zza planety po jednym klocku
				local u = 1 - (1 - min(1, q5 / 1.1)) ^ 3
				local a = 0.5 + 2.1 * nr + (0.95 - 0.17 * nr) * q5 - (0.055 + 0.075 * ogon) * u * min(1, ogon)
				local prz = rad(({ 8, -9, 3 })[nr + 1])
				local ox, oy = (RW / 2 + 4 + 26 * nr) * u * cos(a), (RH / 2 + 40 + 26 * nr) * u * sin(a)
				x, y = bx + ox * cos(prz) - oy * sin(prz), by + ox * sin(prz) + oy * cos(prz)
				r = if ogon == 0 then 68 - 6 * nr else 34 - 4.5 * ogon
			end
		elseif i <= k.konf then
			local s = i % 2 == 0
			local bok = if s then 1 else -1
			local deszcz = moc >= 5 and i > 12
			if deszcz then -- pada kilka sekund; przy MYTHIC, dopóki gracz nie zamknie strony
				local dl = 1.2 + 0.6 * los(i, 3)
				local tt = q5 - 1.0 * los(i, 4)
				local u = tt / dl
				if tt > 0 and (u < 1 or q5 < (if moc >= 6 then 60 else 5)) then
					local j = i + tt // dl * 40
					u %= 1
					x, y = W * los(j, 5) + 16 * sin(u * 9 + i), -30 + (H + 60) * (0.35 * u + 0.65 * u * u)
				end
			else
				local dl = if moc == 1 then 0.75 else 1.05 + 0.6 * los(i, 3)
				local u = (q5 - 0.05 * los(i, 4)) / dl
				if u > 0 and u < 1 then
					local tt = u * dl
					local v = los(i, 5)
					if moc == 1 then -- garść wyskakuje nad baner i opada
						x, y = bx + (i - (k.konf + 1) / 2) * 84 + 90 * bok * v * tt, by + RH / 2 - 10 + 210 * tt * (0.4 + 0.5 * v) + 160 * tt * tt
					elseif moc == 4 or moc >= 6 then -- armatki w dolnych rogach
						x, y = W / 2 - bok * (W / 2 - 30) + bok * (170 + 420 * v) * (1 - exp(-2 * tt)), H - 20 - (620 + 420 * los(i, 7)) * tt + 560 * tt * tt
					else -- z obu boków banera
						x, y = bx + bok * (RW / 2 - 40 * los(i, 6)) + bok * (120 + 300 * v) * (1 - exp(-2.6 * tt)) / 2.6, by - (120 + 330 * los(i, 7)) * (1 - exp(-3 * tt)) / 3 * 1.6 + 260 * tt * tt
					end
					r *= 1 - gladko(0.72, 1, u)
				end
			end
		end
		local widac = x ~= nil and r > 3
		if f.Visible ~= widac then f.Visible = widac end
		if widac then
			f.Position = UO(x, y)
			if n.mial[i] ~= r then
				n.mial[i] = r
				f.Size = if fin == "platki" then UO(1.35 * r, 0.7 * r) else UO(r, r)
			end
			if f.Rotation ~= obr then f.Rotation = obr end
		end
	end
end

function P:_aktDrugi(sc, n, t, e, sk, ab, poz)
	local o, moc, k = sc.os, n.nr, n.k
	local W, H = ab.X / sk, ab.Y / sk
	local odj = if self.wyj then gladko(0, 0.26, t - self.wyj) else 0
	if odj >= 1 then
		self.sc, self.nt, self.wyj, self.dom.Visible = nil, nil, nil, false
		return
	end
	local wyb = e - o.WYBUCH
	local sila = min(moc, 7) -- od DIVINE baner nie szarpie się już mocniej
	self.luna.BackgroundTransparency = 1 - 0.62 * gladko(0, 0.4, e - o.BANER + 0.25) * (1 - odj)

	if n.taj and n.taj.pisze and wyb < 0.4 then -- kadry kurczą się, gdy kartka się rozdziera
		for i = 1, 4 do
			local k = self.kaw[i].f
			local bok = 1.06 * min(200, 0.2 * W) * (1 - gladko(0, 0.22, wyb))
			k.Visible = bok > 4
			if k.Visible then k.Size, k.Position = UO(bok, bok), self.lit[i] and self.lit[i].Position or k.Position end
		end
		self.olow.Visible = false
	end
	if self.pedz.Visible then self.pedz.Visible = false end

	-- baner: spada z góry jak klocek, uderza i odbija; potem ugina się przy każdym znaku, najmocniej przy ostatnim, przy pełnej liczbie i pod tabliczką MYTHIC
	local SPADA = 0.20
	local b = e - o.BANER + SPADA
	local kop = 0
	for i = 1, #n.lit do
		local q = e - siadl(o, i)
		if q > 0 then kop += (if i == #n.lit then 1.2 + 0.55 * sila else 1.0 + 0.12 * moc) * exp(-13 * q) * cos(17 * q) end
	end
	local q5 = e - o.PELNA
	if q5 > 0 then kop += (0.6 + 0.45 * sila) * exp(-11 * q5) * cos(17 * q5) end
	local ko = if o.TABLICA then e - o.TABLICA else -1
	if ko > 0 then kop += 4 * exp(-10 * ko) * cos(17 * ko) end
	local bx, by = floor(W / 2), n.by
	self.ban.Visible = b > 0
	if b > 0 then
		local za = b - SPADA
		if za < 0 then
			by -= (n.by + RH) * (1 - (b / SPADA) ^ 2)
		else
			kop += (2.2 + 0.7 * sila) * exp(-9 * za) * cos(20 * za)
			bx += (2 + 2 * sila) * exp(-9 * za) * sin(31 * za)
			if not n.upadl then
				n.upadl = true
				self:_graj("baner")
			end
		end
		by += 3.6 * kop - (by + RH) * odj * odj * (2.6 * odj - 1.6) -- przed odjazdem najpierw lekko w dół
		local zs = self.ban:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, self.ban)
		local pch = 0 -- rama puchnie, gdy siada ostatni znak i gdy liczba jest pełna
		for _, od in { o.SIADA, o.PELNA } do
			local q = e - od
			if q > 0 and q < 0.6 then pch += (0.018 + 0.010 * moc) * exp(-9 * q) * cos(14 * q) end
		end
		if zs.Scale ~= 1 + pch then zs.Scale = 1 + pch end
		self.ban.Position = UO(floor(bx + 0.5), floor(by + 0.5))
		for i, f in self.smugi do -- smugi pędu płyną przez spokojną lewą stronę
			local x = (t * (0.35 + 0.35 * los(i, 7)) + los(i, 8)) % 1
			f.Visible = x > 0.1 and x < 0.9
			f.Position = U2(0.5, -BW / 2 + 70 + 440 * x, 0.5, -BH / 2 + 14 + 4 * floor((BH - 28) * los(i, 9) / 4))
			f.BackgroundTransparency = if x > 0.3 and x < 0.7 then 0.62 else 0.80
		end
		local po = (e - o.SIADA - 0.05) / 0.62 -- połysk przebiega po ostatnim znaku, a potem co kilka sekund
		if po > 1 then po = ((e - o.SIADA - 0.05) % 3.4) / 0.62 end
		self.polysk.Visible = moc >= 2 and po > 0 and po < 1
		if self.polysk.Visible then self.polysk.Position = U2(0.5, (BW - POLYSK) * (po - 0.5), 0.5, 0) end
		self.kor.Visible = ko > -0.16 -- tabliczka MYTHIC spada na górny brzeg
		if ko > -0.16 then self.kor.Position = U2(0.5, 0, 0.5, floor(-RH / 2 - 18 - (if ko < 0 then 900 * ko * ko * 4 else 9 * exp(-9 * ko) * math.abs(cos(14 * ko))) + 0.5)) end
	end
	local function naBanerze(x, y) return bx + x, by + y end

	-- znaki nazwy: z godła tuż przed kamerę, chwila zawisu i z rozpędem w baner
	local q = workspace.CurrentCamera:WorldToScreenPoint(if n.taj and n.taj.wybuch == "gwiazdy" and wyb < 1.5 then sc.cf * PUNKT_G else sc:skad()) -- GENESIS PAW wybucha z punktu światła, nie z książki
	local sx, sy = (q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk
	local ile = #n.lit
	local duzy = 1.35 + 0.13 * moc -- jak blisko kamery przelatuje
	for i = 1, ile do
		local l = self.lit[i]
		local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO) / o.LOT
		if o.SIADAJA then -- SECRET: znaki wiszą od dawna, teraz tylko schodzą na baner
			local zx, zy, r = self:_znakTajny(o, e, i, W, H, bx, if e < o.BANER then n.by else by)
			local po = e - siadl(o, i)
			local fala = (e - o.PELNA - 0.05 * (i - 1)) / 0.34
			if po > 0 then r *= 1 + 0.30 * exp(-10 * po) * cos(19 * po) end
			l.Visible, l.Size = true, UO(r, r)
			l.Position = UO(floor(zx + 0.5), floor(zy - (if fala > 0 and fala < 1 then 32 * sin(pi * fala) else 0) + 0.5))
			if po > 0 and n.siadlo < i then
				n.siadlo = i
				n.traf = n.traf or {}
				n.traf[i] = { x = ZNAKI_XT + (i - 1) * ZNAKI_COT, od = siadl(o, i) }
				self:_graj("litera", i)
			end
			continue
		end
		l.Visible = x > 0
		if x > 0 then
			local y = min(1, x)
			local cx, cy = naBanerze(ZNAKI_X + (i - 1) * ZNAKI_CO, ZNAKI_Y)
			if e < o.BANER then cy = n.by + ZNAKI_Y end -- leci tam, gdzie baner stanie
			local px, py = W / 2 + (i - 2.5) * 215, H * 0.68 -- rozchodzą się na boki, więc godło widać cały czas
			local A = 0.55
			local u1, u2 = 1 - (1 - min(1, y / A)) ^ 2.6, max(0, (y - A) / (1 - A)) ^ 2.1
			local ax, ay = sx + (px - sx) * u1, sy + (py - sy) * u1
			local luk = sin(pi * u2 ^ 0.6) -- najpierw odchodzi w bok i w dół, potem łukiem w baner
			local po = (x - 1) * o.LOT
			local fala = (e - o.PELNA - 0.05 * (i - 1)) / 0.34 -- przy pełnej liczbie znaki podskakują jeden po drugim
			local hop = if fala > 0 and fala < 1 then (8 + 3 * moc) * sin(pi * fala) else 0
			l.Position = UO(floor(ax + (cx - ax) * u2 + (i - 2.5) * 34 * luk + 0.5), floor(ay + (cy - ay) * u2 + 26 * luk - hop + 0.5))
			if po > 0 and n.byly < i then -- znak siadł na banerze
				n.byly = i
				n.traf = n.traf or {}
				n.traf[i] = { x = ZNAKI_X + (i - 1) * ZNAKI_CO, od = o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT }
				self:_graj("litera", i)
			end
			local s = 0.12 + (duzy - 0.12) * u1
			local r = ZNAK * (if po > 0.6 then 1 elseif po > 0 then 1 + 0.30 * exp(-10 * po) * cos(19 * po) else s + (1.30 - s) * u2)
			l.Size = UO(r, r)
		end
	end
	if odj > 0 then return end

	-- iskry: kurz spod banera, gdy uderza, potem spod każdego znaku, a na końcu spod pełnej liczby
	local naZnak, ileI = ISKRY // 3, min(12, 5 + 2 * moc)
	local liczbaX, liczbaY = if moc >= 6 then LEWA + 4 else LEWA + 192, if moc >= 6 then 66 else 70
	for i, f in self.iskry do
		local nr = (i - 1) // naZnak + 1
		if nr == 1 and (if o.SIADAJA then n.siadlo else n.byly) >= 4 then nr = 4 end
		local tr = n.traf and n.traf[nr]
		local y, ix, iy, a, r, spad = -1, 0, 0, 0, 0, 50
		if q5 > 0 then
			y = q5 / 0.55
			if i <= ileI and y < 1 then
				a, r = 2 * pi * (i + los(i, 3)) / ileI, 60 + (50 + 60 * los(i, 4) + 14 * moc) * (1 - (1 - y) ^ 2.6)
				ix, iy, spad = liczbaX + 0.4 * LICZBA[moc] * B.szer(n.napis, 6), liczbaY, 80
				ix, iy = naBanerze(ix, iy)
			else
				y = -1
			end
		elseif tr then
			y = if (i - 1) % naZnak < 2 + moc then (e - tr.od) / 0.40 else -1
			a, r = 2 * pi * ((i - 1) % naZnak + los(i, 3)) / naZnak, (46 + 34 * los(i, 4) + 8 * moc) * (1 - (1 - min(1, y)) ^ 2.4)
			ix, iy = naBanerze(tr.x, ZNAKI_Y)
		elseif e > o.BANER then
			y = (e - o.BANER) / (0.36 + 0.14 * los(i, 5))
			local u = (i - 0.5) / ISKRY * 2 - 1
			ix, iy = naBanerze(u * RW / 2, RH / 2)
			a, r, spad = pi / 2 - 1.1 * u, (30 + 50 * los(i, 4) + 10 * moc) * (1 - (1 - min(1, y)) ^ 2.2), 30
		end
		local widac = y > 0 and y < 1
		if f.Visible ~= widac then f.Visible = widac end
		if widac then
			f.Position = UO(ix + 1.25 * r * cos(a), iy + r * sin(a) + spad * y * y)
			local w = (if q5 > 0 then 18 else 14) * (1 - y) ^ 0.7
			f.Size = UO(w, w)
		end
	end
	self:_rama(n, o, e)
	self:_klocki(n, sc, wyb, q5, sx, sy, W, H)

	-- angielska nazwa, potem rzadkość i szansa: liczba kręci się coraz wolniej, rośnie i staje. Od MYTHIC rzadkość jest na tabliczce, więc liczba ma więcej miejsca i jest większa.
	local na = e - o.NAZWA
	self.enT.Visible = na > 0
	if na > 0 then
		local w = 1 - (1 - min(1, na / 0.24)) ^ 3
		self.enT.Position = U2(0.5, LEWA - 46 * (1 - w), 0.5, if moc >= 6 then 24 else 29)
	end
	wskocz(self.rzO, if moc >= 6 then -1 else e - o.SZANSA + 0.10)
	local li = e - o.SZANSA
	self.szT.Visible = li > 0
	if li > 0 then
		local N = n.w.szansa
		local u = min(1, li / (o.PELNA - o.SZANSA))
		local ticki = max(1, floor((o.PELNA - o.SZANSA) / 0.055))
		local tk = if u >= 1 then ticki else floor(ticki * (1 - (1 - u) ^ 1.7)) -- pod koniec tyka wolniej
		if tk ~= n.tk then
			n.tk = tk
			local x = tk / ticki
			self.szT.Text = if tk >= ticki then n.napis elseif n.w.gole then max(1, floor(n.w.gole * x)) .. " GOALS" else Wzory.napisSzansy(math.clamp(floor(N ^ (0.12 + 0.88 * x) * (0.90 + 0.10 * los(tk, 3)) + 0.5), 1, max(1, floor(N) - 1))):upper() -- mniej niż 2 to „1 IN ?”
			if tk < ticki then
				n.tkOd = e
				self:_graj("liczba", x)
			end
		end
		local zs = self.szT:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, self.szT)
		zs.Scale = LICZBA[moc] * (if q5 > 0.9 then 1 elseif q5 > 0 then 1 + (0.14 + 0.055 * min(moc, 5)) * exp(-8 * q5) * cos(12 * q5) else 0.74 + 0.20 * u)
		self.szT.Position = U2(0.5, liczbaX, 0.5, liczbaY - (if q5 > 0 or not n.tkOd then 0 else 7 * exp(-22 * (e - n.tkOd)))) -- każda nowa liczba podskakuje jak na bębnie
		self.szT.TextColor3 = if q5 > 0 then B.ZLOTO:Lerp(B.BIEL, exp(-6 * q5)) else B.BIEL
		if q5 > 0 and not n.pelna then
			n.pelna = true
			self:_graj("final")
		end
	end
	wskocz(self.nowT, if n.w.nowy and not n.rek then e - o.NOWY else -1)
	wskocz(self.rekN, if n.rek then e - o.NOWY else -1, 1.5)
	wskocz(self.mamT, if n.w.nowy then -1 else e - o.NOWY)
	if n.w.nowy then
		local gora = -RH / 2 - 4 * floor(1.5 + 1.5 * sin(t * 3.2)) -- po pikselu w górę i w dół
		if n.rek then self.rekN.Position = U2(0.5, n.rekX, 0.5, gora) else self.nowT.Position = U2(0.5, RW / 2 - 60, 0.5, gora) end
	end
	wskocz(self.zal, e - o.GUZIKI)
	wskocz(self.ok, e - o.GUZIKI - 0.06)
	wskocz(self.daje, if n.daje then e - o.GUZIKI + 0.10 else -1) -- tuż przed przyciskami, żeby było co przeczytać przed wyborem
	if n.rek then -- szczęście tyka ze starego na nowe: od razu widać, o ile ten skill jest lepszy
		local q = e - o.GUZIKI - 0.12
		wskocz(self.rek, q)
		if q > 0 then
			local u = min(1, max(0, q - 0.30) / 0.60)
			local tk = if u >= 1 then REK_T else floor(REK_T * (1 - (1 - u) ^ 1.7))
			if tk ~= n.rtk then
				n.rtk = tk
				self.rekT.Text = "x" .. tostring(if tk >= REK_T then n.rekDo else max(1, floor(n.rek * (n.rekDo / n.rek) ^ (tk / REK_T) + 0.5)))
				if tk >= REK_T then self:_graj("rekord") elseif tk > 0 then self:_graj("liczba", tk / REK_T) end
			end
			local w = q - 0.90 -- pełna liczba: podskok, a potem co półtorej sekundy przypomina o sobie
			local z = self.rekT:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, self.rekT)
			z.Scale = if w > 0 then 1 + (if w < 1.5 then 0.20 else 0.08) * exp(-7 * (w % 1.5)) * cos(12 * (w % 1.5)) else 1
			self.rekT.TextColor3 = if w > 0 then B.ZLOTO:Lerp(B.BIEL, exp(-5 * w)) else B.BIEL
		end
	end
	if e > o.GUZIKI + 0.05 and not self.gotowe then self.gotowe, self.k.Enabled, self.kD.Enabled = true, true, false end

	-- obwódka od rzadkich: wyskakuje z ostatnim znakiem, oddycha o jeden piksel rysunku, a przy pełnej liczbie na chwilę puchnie
	local s4 = e - o.SIADA
	for i, f in self.obw do
		local g = 0
		if k.obw > 0 and s4 > 0 then g = floor(k.obw * (if i == 1 then 1 else 0.5) * min(1, s4 / 0.10) + 0.5 + 0.5 * sin(3 * t) + (if q5 > 0 then 2.4 * exp(-4 * q5) else 0)) end
		f.Visible = g > 0
		if g > 0 then f.Position, f.Size = self.ban.Position, UO(RW + 8 * g, RH + 8 * g) end
	end
	-- fale: kwadratowy pierścień z kostek przy wybuchu z książki, potem spod banera; od legendy jeszcze raz przy pełnej liczbie
	local fx, fy, fe, fr = sx, sy, sc:zamarcie(wyb), 0.8
	if s4 > 0 and moc >= 2 then fx, fy, fe, fr = bx, by, s4, 1 end
	if q5 > 0 and moc >= 5 then fx, fy, fe, fr = bx, by, q5, 1.15 end
	local fin = n.taj and n.taj.finisz
	for i, f in self.fale do
		local x = (fe - 0.12 * (i - 1)) / 0.62
		f.f.Visible = moc >= 2 * i and x > 0 and x < 1 and not (i == 2 and (n.szybko and s4 < 0 or q5 > 0)) and not (s4 < 0 and n.taj and n.taj.wybuch) and fin ~= "platki" -- przy pełnej liczbie, obok konfetti, wystarczy jedna
		if f.f.Visible then
			local r = 1 - (1 - x) ^ 4
			f.f.Position, f.f.Size = UO(fx, fy), UO((240 + 900 * r) * fr, (130 + 560 * r) * fr)
			local st = if x < 0.45 then 4 elseif x < 0.80 then 2 else 1 -- maleje trzema stopniami
			if f.st ~= st then
				f.st, f.o.Thickness = st, 2 * st
				for _, m in f.n do m.Size = UO(7 * st, 7 * st) end
			end
		end
	end
	-- promienie ze schodków: strzelają spod książki przy wybuchu, a od epickich powoli krążą za banerem; zamiast gasnąć, robią się cieńsze
	for i, f in self.prom do
		local w, px, py
		local kat = 0
		if e < o.BANER then
			local ile2 = min(PROMIENI, 3 + 2 * moc)
			w = if i <= ile2 and not (n.taj and n.taj.wybuch and n.taj.wybuch ~= "gwiazdy") then (0.55 + 0.10 * moc) * exp(-6 * sc:zamarcie(wyb)) else 0
			px, py, kat = sx, sy, 360 / ile2 * i + 25 * wyb
		else
			w = k.prom * gladko(0, 0.5, s4) * (1 - 0.35 * gladko(4, 8, s4)) + (if q5 > 0 and k.prom > 0 then 0.35 * exp(-3 * q5) else 0)
			px, py, kat = bx, by, 360 / PROMIENI * i + 9 * s4
			if fin == "platki" then w = 0 elseif fin == "bable" then -- cztery smugi światła spod banera w głąb, po dwie z każdej strony godła
				w = if i <= 4 then 1.3 * w else 0
				kat = (({ 34, 58, 122, 146 })[i] or 0) + 3 * sin(0.6 * s4 + 1.7 * i)
			end
		end
		f.Visible = w > 0.04
		if f.Visible then f.Position, f.Rotation, f.Size = UO(px + PROMIEN / 2 * cos(rad(kat)), py + PROMIEN / 2 * sin(rad(kat))), kat, UO(PROMIEN, PROMIEN_W * min(1.2, w)) end
	end
end

function P:klatka(t)
	self.tl = t
	local sc = self.sc
	if not sc or not sc.cf then return end
	local T = sc.os and sc.os.T
	if T and sc.e >= T.RYSA then self.zegT = nil end -- SECRET: światła też zastygają
	self.zeg += t - (self.zegT or t) -- prawdziwe sekundy: światła biegną tym samym tempem, choć po dotknięciu ekranu scena biegnie szybciej; inaczej żarówki migotałyby
	self.zegT = t
	local e, sk = sc.e, self.skala()
	local ab, poz = self.dom.AbsoluteSize, self.dom.AbsolutePosition
	local o = sc.os
	if self.tajny and o and o.ROZPAD and not self.wyj then self:_rozpad(ab.X / sk) end
	local wyb = if o then e - o.WYBUCH else -1
	local cien = if self.wyj then 0 else gladko(0.35, 1.1, e) * (if wyb > 0 then (if o.nr >= 6 then 0.55 + 0.45 * exp(-3.2 * wyb) else exp(-3.2 * wyb)) else 1)
	if o and o.ROZPAD and self.nt and self.nt.taj and self.nt.taj.pisze then cien *= if wyb < 0 then 1 - gladko(o.ROZPAD, o.ROZPAD + 0.4, e) else gladko(0.1, 0.7, wyb) end -- biała kartka mangi nie ma ciemnych brzegów
	for _, f in self.brzegi do f.BackgroundTransparency = 1 - 0.70 * cien end
	if self.byla < sc.kartka then -- kartka ruszyła
		self.byla = sc.kartka
		if not self.wyj and wyb < 0 and self.dzwiek then self.dzwiek("kartka", sc:nrKartki(self.byla), self.byla) end
	end
	if self.dzwiek and not self.wyj and wyb < 0 then
		local CH = sc.wl and sc.wl.chwile or nil -- własne otwieranie ma własne dźwięki: { sekunda od pierwszej klatki, co, i }
		while CH and CH[self.nrOtw] and sc:odPoczatku() >= CH[self.nrOtw][1] do
			local c = CH[self.nrOtw]
			self.nrOtw += 1
			self.dzwiek(c[2], 1, c[3])
		end
		for _, co in if CH then {} else ODGLOSY do
			if not self.odgl[co] and e >= sc.POCZATEK[co] then
				self.odgl[co] = true
				self.dzwiek(co, 1)
			end
		end
		local sw = sc:swieci() -- zmieniło się światło: nuta dokładnie w tej chwili; na ostatniej kartce gra już „staje”
		if self.swieci < sw then
			self.swieci = sw
			if sw ~= sc.ost then self.dzwiek(sc.nuta or "barwa", sc:nrKartki(sw), if sc.nuta or sc:stopien() == 0 then sw else 0) end -- sc.nuta: scena ma własny dźwięk każdego kroku (Kartka)
		end
		if o and e >= o.WYBUCH - 0.26 and not self.odgl.wciaga then
			self.odgl.wciaga = true
			self:_graj("wciaga")
		end
	end
	if o and self.nt and not self.wyj then
		if e >= o.STAJE and not self.nt.stoi then
			self.nt.stoi = true
			self:_graj("staje")
		end
		if wyb >= 0 and not self.nt.huk then
			self.nt.huk = true
			self:_graj("wybuch")
			for _, z in self.zarE do z.n.Visible = false end
			self.szyna.Visible, self.szcz.Visible = false, false
		end
		while o.dzwieki[self.nt.dzw] and e >= o.dzwieki[self.nt.dzw][1] do
			local d = o.dzwieki[self.nt.dzw]
			self.nt.dzw += 1
			if self.dzwiek then self.dzwiek(d[2], d[3], d[4]) end
		end
	end
	if self.wyj then -- odjeżdża
	elseif o and o.ROZPAD then
		if wyb < 0 then return self:_mrok(sc, e, sk, poz, ab.X / sk, ab.Y / sk) end
		if wyb < 0.1 then for _, u in self.ulot do u.n.Visible = false end end
	else
		self:_literki(sc, e, sk, poz)
	end
	if T and e >= T.RYSA then -- wszystko stoi, tylko przez baner idą rysy, a on drży
		self.tStoi = self.tStoi or t
		self:_aktDrugi(sc, self.nt, self.tStoi, T.RYSA, sk, ab, poz)
		self:_rysuj_rysy(T, e)
		local drga = 0
		for i, od in T.RYSY do if e > od then drga += (4 + 2 * i) * exp(-9 * (e - od)) * sin(52 * (e - od)) end end
		drga += 3 * gladko(T.RYSY[3], T.ROZPAD, e) * sin(58 * e)
		self.ban.Position += UO(floor(drga + 0.5), floor(0.4 * drga + 0.5))
		return
	end
	if wyb < 0 then
		self:_brzegi(sc, e, ab.X / sk, ab.Y / sk)
	elseif self.nt then
		self:_aktDrugi(sc, self.nt, t, e, sk, ab, poz)
	end
end
return P
