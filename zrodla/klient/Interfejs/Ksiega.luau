-- Notatnik na ekranie, trzy akty:
--   1 NAPIĘCIE  dookoła ekranu biegnie rząd kolorowych żarówek, coraz szybciej; z każdą kartką ze stron tryskają łukiem dwie literki, w lewo i w prawo.
--               Gdy bęben zaczyna wspinaczkę, żarówki są miernikiem: każdy szczebel rzadkości zapala następną piątą część ekranu, od dołu do góry, a na dole wskakuje tabliczka z jego nazwą.
--               Pełna skala to LEGENDARY. MYTHIC jest ponad skalą: czerwone światło drugi raz obiega cały ekran, coraz szybciej, i tabliczka zmienia się w różowo-złotą.
--   2 STRZAŁ    żarówki gasną, literki wirem wpadają do książki, wybuch: klocki lecą ze stron wprost na gracza, na mgnienie zastygają; baner spada jak klocek i uderza,
--               znaki nazwy wylatują z godła skilla i wbijają się w baner, każdy zapala kolejną część żarówek na jego ramie
--   3 FINAŁ     „1 IN ?” zaczyna rosnąć aż do „1 IN N”, znaki podskakują falą, wszystkie żarówki mrugają razem. Potem według klasy (tablica K niżej):
--               COMMON garść konfetti nad banerem · UNCOMMON i RARE konfetti z obu boków, RARE też gruba obwódka · EPIC armatki z rogów ekranu, promienie i żarówki dookoła ekranu
--               · LEGENDARY deszcz złota · MYTHIC tabliczka z koroną na banerze, żarówki w dwóch barwach od samego wybuchu i deszcz klocków z ikonami skilla
--   Powtórka: ten sam finał, a zamiast NEW! stoi niebieskie OWNED z ptaszkiem (gra liczy kolejną sztukę, skill jest ten sam). EQUIP działa jak zawsze.
-- Książkę, kotka, godło i kamerę prowadzi klient/Notatnik.luau; stamtąd jest też czas (sc.e) i wszystkie chwile (sc.os), więc nic się nie rozjeżdża.
-- Nic nie rozbłyska na cały ekran, a rzecz znika, bo maleje.
--   ksiega:otworz(sc)          od razu po otwarciu: akt pierwszy; ksiega:wynik(w, koniec) po sc:wynik(w); koniec(zakładamy?); ksiega:porzuc() gdy serwer odmówił
--   ksiega.dzwiek(co, klasa, i) woła przy każdym uderzeniu (Dzwiek.notatnik); nowe chwile bierze po kolei z sc.os.dzwieki
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local OBR = require(Crycket:WaitForChild("Grafiki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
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
local BY, BY_M = 142, 176 -- tyle od góry ekranu do środka banera; przy MYTHIC niżej, bo stoi na nim jeszcze tabliczka
-- finał według klasy: blok: klocki lecące na gracza, liter: wieniec literek przy wybuchu, konf: ile konfetti, obw: grubość obwódki w pikselach rysunku, prom: grubość promieni za banerem, mrug: ile razy mrugną żarówki
local K = {
	{ blok = 8, liter = 4, konf = 8, obw = 0, prom = 0, mrug = 1 },
	{ blok = 12, liter = 6, konf = 14, obw = 0, prom = 0, mrug = 2 },
	{ blok = 16, liter = 8, konf = 20, obw = 2, prom = 0, mrug = 2 },
	{ blok = 18, liter = 10, konf = 22, obw = 3, prom = 0.40, mrug = 3 },
	{ blok = 22, liter = 12, konf = 26, obw = 4, prom = 0.75, mrug = 3 },
	{ blok = 24, liter = 12, konf = 28, obw = 5, prom = 1.00, mrug = 3 },
}
local TLO = { dzwiek = RGB(41, 13, 78), klebek = RGB(43, 15, 82), czas = RGB(5, 58, 78), zycia = RGB(76, 1, 27), smok = RGB(249, 235, 217), lod = RGB(15, 27, 84), grom = RGB(37, 17, 83), pryzmat = RGB(31, 24, 92), feniks = RGB(71, 2, 37), lew = RGB(29, 12, 60) }
local ODGLOSY = { "budzi", "skok", "lapie", "otwiera" } -- chwile z Notatnik.POCZATEK
local ZNAK = 104 -- znak nazwy z atlasu, razem z obrysem
local ZNAKI_X, ZNAKI_CO, ZNAKI_Y = -342, 92, -42
local LEWA = -388 -- lewy brzeg napisów
local PROMIEN, PROMIEN_W = B.rozmiar("promien")
local POLYSK = B.rozmiar("polysk")

local function gladko(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
local BARWY, NAZWY = {}, {} -- rzadkości według numeru
for _, r in Katalog.RZADKOSCI do BARWY[r.nr], NAZWY[r.nr] = r.kolor, r.nazwa end
local ZLOTA = { RGB(255, 214, 74), RGB(255, 178, 32), RGB(255, 240, 170) }
local function sprezyna(e) return if e <= 0 then 0 else 1 - exp(-7 * e) * cos(13 * e) end
local function los(i, k)
	local x = sin(i * 127.1 + k * 311.7) * 43758.5453
	return x - floor(x)
end
local znaki = {} -- części atlasu: „zn” i numer znaku
local function nazwaZnaku(c) return ("zn%x"):format(c) end
for _, s in Skille.ATAKI do for _, c in utf8.codes(s.jp) do table.insert(znaki, nazwaZnaku(c)) end end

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
		if not s.sc or s.sc.e < 0.25 then return end -- ten sam E, który otworzył notatnik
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

	-- napisy na banerze
	-- (nazwa i szansa stoją na granatowych tabliczkach ze schodkiem na końcu; ich długość zależy od tekstu)
	local function tabliczka(y, h)
		local f = B.ramka(b, { Name = "Tabliczka", AnchorPoint = V2(0, 0.5), Position = U2(0.5, -BW / 2, 0.5, y), Size = UO(0, h), ZIndex = 5, BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
		for i = 1, 2 do B.ramka(f, { AnchorPoint = V2(0, 1), Position = U2(1, 8 * i - 8, 1, 0), Size = UO(8, h - 12 * i), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT }) end
		return f
	end
	s.enO, s.szO = tabliczka(28, 40), tabliczka(71, 46)
	s.enT = B.napis(b, { Name = "Nazwa", Px = 5, Szer = 460, Do = "Left", Position = U2(0.5, LEWA, 0.5, 29), Obrys = 0, ZIndex = 9 })
	s.rzO = B.obraz(b, "plytaB", { Name = "Rzadkosc", Position = U2(0.5, LEWA + 88, 0.5, 70), Size = UO(176, 36), ZIndex = 9 })
	s.rzT = B.napis(s.rzO, { Text = "", Px = 3, Szer = 168, Position = US(0.5, 0.5), Obrys = 0, TextColor3 = B.ATRAMENT, ZIndex = 2 })
	s.szT = B.napis(b, { Name = "Szansa", Px = 6, Szer = 400, Do = "Left", Position = U2(0.5, LEWA + 192, 0.5, 70), Obrys = 0, ZIndex = 10, TextColor3 = B.ZLOTO })
	s.nowT = B.obraz(b, "guzG", { Name = "Nowy", Position = U2(0.5, RW / 2 - 60, 0.5, -RH / 2), Size = UO(120, 56), ZIndex = 12 })
	B.napis(s.nowT, { Text = "NEW!", Px = 4, Position = US(0.5, 0.53) })

	s.mamT = B.obraz(b, "guzB", { Name = "Powtorka", Position = U2(0.5, RW / 2 - 90, 0.5, -RH / 2), Size = UO(168, 56), ZIndex = 12 })
	B.obraz(s.mamT, "ptaszek_m", { Position = U2(0, 26, 0.5, 0), ZIndex = 2 })
	B.napis(s.mamT, { Text = "OWNED", Px = 4, Position = U2(0.5, 16, 0.53, 0), ZIndex = 2 })
	-- MYTHIC: osobna tabliczka siada na górnym brzegu banera
	s.kor = B.ramka(b, { Name = "Korona", AnchorPoint = V2(0.5, 0.5), Size = UO(400, 72), ZIndex = 11, Visible = false })
	B.ramka(s.kor, { Position = UO(12, 16), Size = UO(376, 44), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
	B.obraz(s.kor, "tablM_100x18", { Position = US(0.5, 0.5), ZIndex = 2 })
	B.napis(s.kor, { Text = "MYTHIC", Px = 7, Grube = true, Position = US(0.5, 0.55), ZIndex = 3, TextColor3 = B.ZLOTO })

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
	for _, x in { self.szyna, self.zal, self.ok, self.obw[1], self.obw[2], self.szcz, self.kor } do x.Visible = false end
end
function P:otworz(sc) -- sc: scena z Notatnik.graj
	self.sc, self.nt, self.wyj = sc, nil, nil
	self:_schowaj()
	for _, u in self.ulot do u.k = nil end -- w poprzedniej scenie ta sama literka mogła mieć inną barwę
	self.byla, self.swieci, self.odgl, self.gotowe, self.ban.Visible, self.polysk.Visible = 0, 0, {}, false, false, false
	self.szczNr, self.zeg, self.zegT = 0, 0, nil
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
-- w: { skill, rzadkosc, szansa, nowy }; koniec(zalozyc)
function P:wynik(w, koniec)
	local k = Katalog.wg.SKILLE[w.skill]
	local rz = Katalog.RZADKOSCI[w.rzadkosc]
	local st = Skille.A[w.skill]
	local n = { w = w, koniec = koniec, kolor = rz.kolor, nr = rz.nr, k = K[rz.nr], lit = {}, byly = 0, mrug = 0, dzw = 1, bok = {}, mial = {}, by = if rz.nr == 6 then BY_M else BY }
	self.nt = n
	for _, c in utf8.codes(st.jp) do table.insert(n.lit, nazwaZnaku(c)) end
	for i, l in self.lit do
		if n.lit[i] then B.dajObraz(l, n.lit[i], true) end
		l.ImageColor3, l.Visible = B.BIEL:Lerp(rz.kolor, 0.55), false
	end
	self.rama.ImageColor3 = B.BIEL:Lerp(rz.kolor, 0.85)
	self.tlo.BackgroundColor3 = TLO[w.skill] or st.ciemny
	local obraz = "baner_" .. w.skill
	local jest = OBR[obraz] ~= nil
	self.obr.Visible, self.iko.Visible = jest, not jest
	if jest then B.dajObraz(self.obr, obraz) else B.dajObraz(self.iko, st.ikona, true) end
	for i, f in self.smugi do f.BackgroundColor3 = if i % 2 == 0 then st.a else B.BIEL end
	local klocki = if n.nr == 5 then ZLOTA elseif n.nr == 6 then { rz.kolor, ZLOTA[1], st.b, B.BIEL } else { rz.kolor, st.a, B.BIEL, st.b }
	n.klocki = klocki
	for i, f in self.skrawki do
		local ikona = n.nr == 6 and i % 4 == 0 -- w deszczu MYTHIC lecą też małe ikony skilla
		B.dajObraz(f, if ikona then st.ikona .. "_m" elseif n.nr >= 4 and i % 2 == 0 then "kostka" else "kostkaM", true) -- od epickich w większych kawałkach
		f.ImageColor3 = if ikona then Color3.new(1, 1, 1) else klocki[i % #klocki + 1]
		f.ImageTransparency = 0
		n.bok[i], n.mial[i] = f.Size.X.Offset, f.Size.X.Offset -- zwykły bok i ten, który ma teraz
	end
	for i, f in self.iskry do f.BackgroundColor3 = if i % 2 == 0 then B.BIEL else rz.kolor:Lerp(B.BIEL, 0.25) end
	for i, f in self.prom do f.ImageColor3 = if n.nr == 6 and i % 2 == 0 then ZLOTA[1] else rz.kolor:Lerp(B.BIEL, if i % 2 == 0 then 0.55 else 0.15) end
	for i, x in self.fale do
		local kol = if i == 1 then rz.kolor else B.BIEL:Lerp(rz.kolor, 0.4)
		x.o.Color = kol
		for _, f in x.n do f.ImageColor3 = kol end
	end
	for _, z in self.zarB do swiec(z, false, rz.kolor) end
	self.obw[1].BackgroundColor3, self.obw[2].BackgroundColor3 = if n.nr == 6 then ZLOTA[2] else rz.kolor:Lerp(B.ATRAMENT, 0.45), rz.kolor
	self.rzO.ImageColor3, self.rzT.Text = rz.kolor, rz.nazwa
	self.enT.Text = k.nazwa:upper()
	n.napis = Wzory.napisSzansy(w.szansa):upper()
	self.szT.Text = n.napis
	self.enO.Size, self.szO.Size = UO(B.szer(self.enT.Text, 5) + 40, 40), if n.nr == 6 then UO(1.25 * B.szer(n.napis, 6) + 56, 56) else UO(192 + B.szer(n.napis, 6) + 64, 46)
	for _, x in { self.zal, self.ok, self.nowT, self.mamT, self.kor, self.enT, self.enO, self.rzO, self.szO, self.szT } do x.Visible = false end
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
	local peka = o and o.PEKA and e >= o.PEKA and stop < 6
	local gaz = o and (e >= o.STAJE + 0.16 or o.PEKA and e >= o.SZCZEBLE[5] + 0.16 and e < o.PEKA) -- cisza: wszystko gaśnie
	local krok = floor(1.8 * bieg(max(0, self.zeg - start - 0.2))) -- cztery światła po cztery żarówki: biegną do 27 na sekundę, a jedna żarówka mruga najwyżej trzy razy
	local pelno, bieg9 = 0, floor(self.zeg * 9)
	if peka then -- czerwone światło drugi raz obiega cały ekran, coraz szybciej, i spotyka się u góry dokładnie wtedy, gdy zapala się MYTHIC
		pelno = 0.04 + 0.96 * ((e - o.PEKA) / (o.STAJE - o.PEKA)) ^ 1.7
	elseif stop > 0 then -- każdy szczebel zapala następną piątą część; gdy kartka się waha, światło już sięga dalej
		pelno = (stop - 1 + min(1, (e - o.SZCZEBLE[stop]) / 0.16) + 0.4 * wah) / 5
	end
	local kr = if peka then BARWY[6] elseif stop > 0 then BARWY[stop] else nil
	for i, z in self.zarE do
		local jest = e > start + 0.36 * z.wys
		if z.n.Visible ~= jest then z.n.Visible = jest end
		if not jest then continue end
		if gaz then swiec(z, false, kr)
		elseif stop == 0 then swiec(z, (i + krok) % 10 < 4, CUKIERKI[i % #CUKIERKI + 1])
		elseif stop == 6 then swiec(z, true, if (i + bieg9) % 3 == 0 then ZLOTA[1] else kr) -- ponad skalą: dwie barwy gonią się dookoła
		elseif stop == 5 and not peka then swiec(z, z.wys < pelno and (i - bieg9) % 4 ~= 0, kr) -- pełna skala: światło biegnie
		else swiec(z, z.wys < pelno, kr)
		end
	end
	self.szyna.Visible = e > start

	-- tabliczka: nazwa szczebla wskakuje razem ze światłem, każda następna większa; w ciszy zjeżdża z ekranu, a gdy złoto pęka, wraca i trzęsie się
	self.szcz.Visible = stop > 0 and sc.cisza < 0.95
	if stop == 0 then return end
	if self.szczNr ~= stop then
		self.szczNr = stop
		self.szczT.Text, self.szczT.TextColor3 = NAZWY[stop], if stop == 6 then ZLOTA[1] else BARWY[stop]:Lerp(B.BIEL, 0.25)
		B.dajObraz(self.szczR, if stop == 6 then "tablM_124x24" elseif stop == 5 then "tablR_100x18" elseif stop > 2 then "tablK_100x18" else "tablK_76x18", true)
		self.szczB.Size = self.szczR.Size + UO(-24, -28) -- ramki dla LEGENDARY i MYTHIC są puste w środku
	end
	local q = e - o.SZCZEBLE[stop]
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
				od, dl, kolor = sc:strona(i) + (if k % 2 == 0 then 0.05 else 0), 1.05, sc:barwaKartki(i) or CUKIERKI[k % #CUKIERKI + 1]
			elseif k >= 1 then
				od, dl, kolor = sc.BUCH + 0.05 * (k - 1), 0.95, CUKIERKI[k % #CUKIERKI + 1]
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
			tak = e >= o.ZNAK_OD + c * o.ZNAK_CO + o.LOT + 0.016 * ((i - 1) % cw)
		elseif q < 0 then
			tak = (i - krok) % 8 > 1
		elseif mrugaja then
			tak = not zap
		else
			tak = moc < 3 or moc == 6 or (i - bieg5) % 4 ~= 0 -- od rzadkich zostaje spokojny bieg
			if moc == 6 and (i - bieg5) % 3 == 0 then k = ZLOTA[1] end
		end
		swiec(z, tak, k)
	end
	-- od epickich wraca też rząd dookoła ekranu i mruga razem z ramą; przy MYTHIC świeci od chwili, gdy z klocków powstało godło
	if moc >= 4 and q >= 0 or moc == 6 and e >= o.GODLO then
		local bieg8 = floor(self.zeg * (if moc == 6 then 8 else 6))
		for i, z in self.zarE do
			if not z.n.Visible then z.n.Visible = true end
			if moc == 6 then swiec(z, not zap, if (i + bieg8) % 3 == 0 then ZLOTA[1] else kol)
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
	for i, f in self.skrawki do
		local x, y, r = nil, nil, n.bok[i] -- miejsce i bok; bez miejsca klocek się nie pokazuje
		local obr = 0
		local z = tw / (0.42 + 0.03 * moc + 0.22 * los(i, 1))
		if z < 1 then
			if i <= blok and z > 0 then -- rośnie, bo leci na gracza, i ucieka za brzeg ekranu
				local a = 2 * pi * (i * 0.618 % 1)
				local d = 30 + (0.42 + 0.30 * los(i, 2)) * W * z ^ 1.35
				x, y = sx + d * cos(a), sy + 0.72 * d * sin(a)
				r = (12 + (26 + 7 * moc + 26 * los(i, 3)) * z) * (1 - gladko(0.82, 1, z))
				obr = 90 * floor(4 * los(i, 4))
			end
		elseif i <= k.konf then
			local s = i % 2 == 0
			local bok = if s then 1 else -1
			local deszcz = moc >= 5 and i > 12
			if deszcz then -- pada kilka sekund; przy MYTHIC, dopóki gracz nie zamknie strony
				local dl = 1.2 + 0.6 * los(i, 3)
				local tt = q5 - 1.0 * los(i, 4)
				local u = tt / dl
				if tt > 0 and (u < 1 or q5 < (if moc == 6 then 60 else 5)) then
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
					elseif moc == 4 or moc == 6 then -- armatki w dolnych rogach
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
				f.Size = UO(r, r)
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
	self.luna.BackgroundTransparency = 1 - 0.62 * gladko(0, 0.4, e - o.BANER + 0.25) * (1 - odj)

	-- baner: spada z góry jak klocek, uderza i odbija; potem ugina się przy każdym znaku, najmocniej przy ostatnim, przy pełnej liczbie i pod tabliczką MYTHIC
	local SPADA = 0.20
	local b = e - o.BANER + SPADA
	local kop = 0
	for i = 1, #n.lit do
		local q = e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO - o.LOT
		if q > 0 then kop += (if i == #n.lit then 1.2 + 0.55 * moc else 1.0 + 0.12 * moc) * exp(-13 * q) * cos(17 * q) end
	end
	local q5 = e - o.PELNA
	if q5 > 0 then kop += (0.6 + 0.45 * moc) * exp(-11 * q5) * cos(17 * q5) end
	local ko = if o.TABLICA then e - o.TABLICA else -1
	if ko > 0 then kop += 4 * exp(-10 * ko) * cos(17 * ko) end
	local bx, by = floor(W / 2), n.by
	self.ban.Visible = b > 0
	if b > 0 then
		local za = b - SPADA
		if za < 0 then
			by -= (n.by + RH) * (1 - (b / SPADA) ^ 2)
		else
			kop += (2.2 + 0.7 * moc) * exp(-9 * za) * cos(20 * za)
			bx += (2 + 2 * moc) * exp(-9 * za) * sin(31 * za)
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
	local q = workspace.CurrentCamera:WorldToScreenPoint(sc:skad())
	local sx, sy = (q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk
	local ile = #n.lit
	local duzy = 1.35 + 0.13 * moc -- jak blisko kamery przelatuje
	for i = 1, ile do
		local l = self.lit[i]
		local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO) / o.LOT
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
	local liczbaX = if moc == 6 then LEWA + 8 else LEWA + 192
	for i, f in self.iskry do
		local nr = (i - 1) // naZnak + 1
		if nr == 1 and n.byly >= 4 then nr = 4 end
		local tr = n.traf and n.traf[nr]
		local y, ix, iy, a, r, spad = -1, 0, 0, 0, 0, 50
		if q5 > 0 then
			y = q5 / 0.55
			if i <= ileI and y < 1 then
				a, r = 2 * pi * (i + los(i, 3)) / ileI, 60 + (50 + 60 * los(i, 4) + 14 * moc) * (1 - (1 - y) ^ 2.6)
				ix, iy, spad = liczbaX + 0.4 * B.szer(n.napis, 6), 70, 80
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

	-- angielska nazwa, potem rzadkość i szansa: liczba kręci się coraz wolniej, rośnie i staje. Przy MYTHIC rzadkość jest na tabliczce, więc liczba ma więcej miejsca i jest większa.
	local na = e - o.NAZWA
	self.enT.Visible, self.enO.Visible = na > 0, na > 0
	if na > 0 then
		local w = 1 - (1 - min(1, na / 0.24)) ^ 3
		self.enT.Position = U2(0.5, LEWA - 46 * (1 - w), 0.5, 29)
	end
	wskocz(self.rzO, if moc == 6 then -1 else e - o.SZANSA + 0.10)
	local li = e - o.SZANSA
	self.szT.Visible, self.szO.Visible = li > 0, li > -0.10
	if li > 0 then
		local N = n.w.szansa
		local u = min(1, li / (o.PELNA - o.SZANSA))
		local ticki = max(1, floor((o.PELNA - o.SZANSA) / 0.055))
		local tk = if u >= 1 then ticki else floor(ticki * (1 - (1 - u) ^ 1.7)) -- pod koniec tyka wolniej
		if tk ~= n.tk then
			n.tk = tk
			local x = tk / ticki
			self.szT.Text = if tk >= ticki then n.napis else Wzory.napisSzansy(math.clamp(floor(N ^ (0.12 + 0.88 * x) * (0.90 + 0.10 * los(tk, 3)) + 0.5), 1, max(1, floor(N) - 1))):upper() -- mniej niż 2 to „1 IN ?”
			if tk < ticki then
				n.tkOd = e
				self:_graj("liczba", x)
			end
		end
		local zs = self.szT:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, self.szT)
		zs.Scale = (if moc == 6 then 1.25 else 1) * (if q5 > 0.9 then 1 elseif q5 > 0 then 1 + (0.14 + 0.055 * min(moc, 5)) * exp(-8 * q5) * cos(12 * q5) else 0.74 + 0.20 * u)
		self.szT.Position = U2(0.5, liczbaX, 0.5, 70 - (if q5 > 0 or not n.tkOd then 0 else 7 * exp(-22 * (e - n.tkOd)))) -- każda nowa liczba podskakuje jak na bębnie
		self.szT.TextColor3 = if q5 > 0 then B.ZLOTO:Lerp(B.BIEL, exp(-6 * q5)) else B.BIEL
		if q5 > 0 and not n.pelna then
			n.pelna = true
			self:_graj("final")
		end
	end
	wskocz(self.nowT, if n.w.nowy then e - o.NOWY else -1)
	wskocz(self.mamT, if n.w.nowy then -1 else e - o.NOWY)
	if n.w.nowy then self.nowT.Position = U2(0.5, RW / 2 - 60, 0.5, -RH / 2 - 4 * floor(1.5 + 1.5 * sin(t * 3.2))) end -- po pikselu w górę i w dół
	wskocz(self.zal, e - o.GUZIKI)
	wskocz(self.ok, e - o.GUZIKI - 0.06)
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
	for i, f in self.fale do
		local x = (fe - 0.12 * (i - 1)) / 0.62
		f.f.Visible = moc >= 2 * i and x > 0 and x < 1 and not (i == 2 and (n.szybko and s4 < 0 or q5 > 0)) -- przy pełnej liczbie, obok konfetti, wystarczy jedna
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
			w = if i <= ile2 then (0.55 + 0.10 * moc) * exp(-6 * sc:zamarcie(wyb)) else 0
			px, py, kat = sx, sy, 360 / ile2 * i + 25 * wyb
		else
			w = k.prom * gladko(0, 0.5, s4) * (1 - 0.35 * gladko(4, 8, s4)) + (if q5 > 0 and k.prom > 0 then 0.35 * exp(-3 * q5) else 0)
			px, py, kat = bx, by, 360 / PROMIENI * i + 9 * s4
		end
		f.Visible = w > 0.04
		if f.Visible then f.Position, f.Rotation, f.Size = UO(px + PROMIEN / 2 * cos(rad(kat)), py + PROMIEN / 2 * sin(rad(kat))), kat, UO(PROMIEN, PROMIEN_W * min(1.2, w)) end
	end
end

function P:klatka(t)
	self.tl = t
	local sc = self.sc
	if not sc or not sc.cf then return end
	self.zeg += t - (self.zegT or t) -- prawdziwe sekundy: światła biegną tym samym tempem, choć po dotknięciu ekranu scena biegnie szybciej; inaczej żarówki migotałyby
	self.zegT = t
	local e, sk = sc.e, self.skala()
	local ab, poz = self.dom.AbsoluteSize, self.dom.AbsolutePosition
	local o = sc.os
	local wyb = if o then e - o.WYBUCH else -1
	local cien = if self.wyj then 0 else gladko(0.35, 1.1, e) * (if wyb > 0 then (if o.nr == 6 then 0.55 + 0.45 * exp(-3.2 * wyb) else exp(-3.2 * wyb)) else 1)
	for _, f in self.brzegi do f.BackgroundTransparency = 1 - 0.70 * cien end
	if self.byla < sc.kartka then -- kartka ruszyła
		self.byla = sc.kartka
		if not self.wyj and wyb < 0 and self.dzwiek then self.dzwiek("kartka", sc:nrKartki(self.byla), self.byla) end
	end
	if self.dzwiek and not self.wyj and wyb < 0 then
		for _, co in ODGLOSY do
			if not self.odgl[co] and e >= sc.POCZATEK[co] then
				self.odgl[co] = true
				self.dzwiek(co, 1)
			end
		end
		local sw = sc:swieci() -- zmieniło się światło: nuta dokładnie w tej chwili; na ostatniej kartce gra już „staje”
		if self.swieci < sw then
			self.swieci = sw
			if sw ~= sc.ost then self.dzwiek("barwa", sc:nrKartki(sw), if sc:stopien() > 0 then 0 else sw) end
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
	if not self.wyj then self:_literki(sc, e, sk, poz) end
	if wyb < 0 then
		self:_brzegi(sc, e, ab.X / sk, ab.Y / sk)
	elseif self.nt then
		self:_aktDrugi(sc, self.nt, t, e, sk, ab, poz)
	end
end
return P
