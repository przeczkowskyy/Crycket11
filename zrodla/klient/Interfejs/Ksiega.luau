-- Notatnik na ekranie, trzy akty:
--   1 NAPIĘCIE  dookoła ekranu biegnie rząd kolorowych żarówek, coraz szybciej; z każdą kartką ze stron tryskają łukiem dwie literki, w lewo i w prawo, w barwie tej kartki.
--               Gdy bęben zwalnia, żarówki są miernikiem: każdy szczebel rzadkości zapala następną piątą część ekranu, od dołu do góry
--   2 STRZAŁ    żarówki gasną, literki wirem wpadają do książki, wybuch; baner spada jak klocek i uderza, znaki nazwy przelatują blisko kamery i wbijają się w niego,
--               każdy zapala kolejną część żarówek na jego ramie
--   3 FINAŁ     „1 IN ?” zaczyna rosnąć aż do „1 IN N”, znaki podskakują falą, wszystkie żarówki mrugają razem trzy razy; od RARE konfetti, LEGENDARY: drugi wybuch, deszcz złota, promienie
-- Książkę, kotka i kamerę prowadzi klient/Notatnik.luau; stamtąd jest też czas (sc.e) i wszystkie chwile (sc.os), więc nic się nie rozjeżdża.
--   ksiega:otworz(sc)          od razu po otwarciu: akt pierwszy; ksiega:wynik(w, koniec) po sc:wynik(w); koniec(zakładamy?); ksiega:porzuc() gdy serwer odmówił
--   ksiega.dzwiek(co, klasa, i) woła przy każdym uderzeniu (Dzwiek.notatnik)
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local OBR = require(Crycket:WaitForChild("Grafiki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local UO, US, U2, V2, V3, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Vector3.new, Color3.fromRGB
local sin, cos, min, max, exp, floor, pi, rad = math.sin, math.cos, math.min, math.max, math.exp, math.floor, math.pi, math.rad
local K = Enum.KeyCode
local P = {}
P.__index = P

local NAOTW = 6 -- tyle literek wyskakuje, gdy strzela okładka; potem po dwie na kartkę
local LITER, ULOTNE, SKRAWKI, ISKRY, PROMIENI, FAL = 4, 16, 40, 18, 12, 2 -- pule: tyle elementów powstaje raz; naraz rusza się najwyżej ok. 60
local BRZEG, RAMY = 40, 32 -- żarówki dookoła ekranu i na ramie banera (stoją, zmieniają tylko obrazek i barwę)
local MRUG = 0.36 -- okres mrugania: najwyżej trzy razy na sekundę (dzieci, padaczka światłoczuła)
---------------------------------------------------------------- wymiary banera (jednostki interfejsu: ekran ma 580 wysokości, piksel rysunku 4)
local RW, RH = 836, 220 -- rama (część `ramaB`), gruba na 16
local BW, BH = RW - 32, RH - 32
local IW = BH * 1024 / 289 -- obraz skilla: cała wysokość, dosunięty do prawej; resztę wypełnia jego gładkie tło
local BY = 142 -- tyle od góry ekranu do środka banera
local TLO = { dzwiek = RGB(41, 13, 78), klebek = RGB(43, 15, 82), czas = RGB(5, 58, 78), zycia = RGB(76, 1, 27), smok = RGB(249, 235, 217) }
local ODGLOSY = { "budzi", "skok", "lapie", "otwiera" } -- chwile z Notatnik.POCZATEK
local ZNAK = 104 -- znak nazwy z atlasu, razem z obrysem
local ZNAKI_X, ZNAKI_CO, ZNAKI_Y = -342, 92, -42
local LEWA = -388 -- lewy brzeg napisów
local PROMIEN, POLYSK = B.rozmiar("promien"), B.rozmiar("polysk")

local function gladko(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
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
	B.akcja(s.kD, "Dalej", { K.E, K.Space, K.Q, K.ButtonA, K.ButtonB, K.ButtonX }, s.tap):Connect(function()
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
	s.blysk = B.ramka(d, { Name = "Blysk", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(1.4, 0, 1, 260), BackgroundColor3 = B.BIEL, ZIndex = 9, Visible = false })

	-- poświata (trzy stopnie światła), promienie i fale za banerem
	s.posw = B.ramka(d, { Name = "Poswiata", AnchorPoint = V2(0.5, 0.5), Size = UO(RW, RH) })
	s.poswS = {}
	for i, r in { { 48, 32 }, { 96, -32 }, { -80, 72 } } do s.poswS[i] = B.ramka(s.posw, { AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(RW + r[1], RH + r[2]) }) end
	s.prom = {}
	for i = 1, PROMIENI do s.prom[i] = B.obraz(d, "promien", { Name = "Promien" .. i, ZIndex = 2, Visible = false }) end
	s.fale = {} -- kwadratowy pierścień z kostek; dzieci jadą z ramką
	for i = 1, FAL do
		local f = B.ramka(d, { Name = "Fala" .. i, AnchorPoint = V2(0.5, 0.5), ZIndex = 2, Visible = false })
		s.fale[i] = { f = f, n = {}, o = B.nowy("UIStroke", { Thickness = 8, LineJoinMode = Enum.LineJoinMode.Miter }, f) }
		for j = 0, 35 do
			local u = (j % 9) / 9
			s.fale[i].n[j + 1] = B.obraz(f, "kostka", { ZIndex = 2, Position = if j < 9 then US(u, 0) elseif j < 18 then US(1, u) elseif j < 27 then US(1 - u, 1) else US(0, 1 - u) })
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
	B.akcja(s.k, "Zaloz", { K.E, K.ButtonX }, s.zal):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(true) end end)
	B.akcja(s.k, "Ok", { K.Q, K.ButtonB }, s.ok):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(false) end end)
	return s
end

---------------------------------------------------------------- początek i koniec
function P:_schowaj() -- wszystko, co się rusza
	for _, u in self.ulot do u.n.Visible = false end
	for _, l in self.lit do l.Visible = false end
	for _, lista in { self.skrawki, self.iskry, self.prom } do for _, f in lista do f.Visible = false end end
	for _, f in self.fale do f.f.Visible = false end
	for _, z in self.zarE do z.n.Visible = false end
	for _, x in { self.szyna, self.zal, self.ok, self.blysk, self.posw } do x.Visible = false end
end
function P:otworz(sc) -- sc: scena z Notatnik.graj
	self.sc, self.nt, self.wyj = sc, nil, nil
	self:_schowaj()
	self.byla, self.swieci, self.odgl, self.gotowe, self.ban.Visible, self.polysk.Visible = 0, 0, {}, false, false, false
	self.zapal = -1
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
	local n = { w = w, koniec = koniec, kolor = rz.kolor, nr = rz.nr, lit = {}, byly = 0, mrug = 0 }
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
	for i, f in self.skrawki do
		B.dajObraz(f, if n.nr == 5 and i % 2 == 0 then "kostka" else "kostkaM", true) -- złoto pada w większych kawałkach
		f.ImageColor3 = if n.nr == 5 then ZLOTA[i % 3 + 1] elseif i % 3 == 0 then B.BIEL elseif i % 3 == 1 then rz.kolor else st.a
	end
	for i, f in self.iskry do f.BackgroundColor3 = if i % 2 == 0 then B.BIEL else rz.kolor:Lerp(B.BIEL, 0.25) end
	for i, f in self.prom do f.ImageColor3 = rz.kolor:Lerp(B.BIEL, if i % 2 == 0 then 0.55 else 0.15) end
	for i, x in self.fale do
		local kol = if i == 1 then rz.kolor else B.BIEL:Lerp(rz.kolor, 0.4)
		x.o.Color = kol
		for _, f in x.n do f.ImageColor3 = kol end
	end
	for _, z in self.zarB do swiec(z, false, rz.kolor) end
	for _, f in self.poswS do f.BackgroundColor3 = rz.kolor end
	self.blysk.BackgroundColor3 = B.BIEL:Lerp(rz.kolor, 0.45)
	self.rzO.ImageColor3, self.rzT.Text = rz.kolor, rz.nazwa
	self.enT.Text = k.nazwa:upper()
	n.napis = Wzory.napisSzansy(w.szansa):upper()
	self.szT.Text = n.napis
	self.enO.Size, self.szO.Size = UO(B.szer(self.enT.Text, 5) + 40, 40), UO(192 + B.szer(n.napis, 6) + 64, 46)
	for _, x in { self.zal, self.ok, self.nowT, self.enT, self.enO, self.rzO, self.szO, self.szT } do x.Visible = false end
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

---------------------------------------------------------------- akt pierwszy: żarówki dookoła ekranu i literki jak popcorn
local function bieg(x) return if x < 1.8 then 4 * x + 3.1 * x * x else 17.2 + 15 * (x - 1.8) end -- ile kroków zrobił rząd żarówek: coraz szybciej, potem równo
function P:_brzegi(sc, e, W, H)
	local start = 0.40 -- żarówki wskakują jedna za drugą z dołu w górę, obiema stronami
	local gaz = sc.os and e >= sc.os.STAJE + 0.16 -- cisza: wszystko gaśnie
	local krok = floor(1.8 * bieg(max(0, e - start - 0.2))) -- cztery światła po cztery żarówki: biegną do 27 na sekundę, a jedna żarówka mruga najwyżej trzy razy
	local staje = sc.os and (e >= sc.os.STAJE or sc.tempo > 1.6)
	local stop = sc:stopien() -- 1–5: bęben zwolnił i wspina się po rzadkościach
	if self.wymE ~= W * 10000 + H then -- miejsca liczą się raz na rozmiar ekranu, w równych odstępach po prostokącie szyny
		self.wymE = W * 10000 + H
		local w, h = W - 36, H - 36
		for i, z in self.zarE do
			local s = ((i - 0.5) / BRZEG * 2 * (w + h) + w / 2 + h + w) % (2 * (w + h)) -- od środka dolnego brzegu
			local x, y
			if s < w then x, y = s, 0 elseif s < w + h then x, y = w, s - w elseif s < 2 * w + h then x, y = 2 * w + h - s, h else x, y = 0, 2 * (w + h) - s end
			z.n.Position = UO(floor(18.5 + x), floor(18.5 + y))
			z.kolej = math.abs((i - 0.5) / BRZEG * 2 - 1) -- 1 przy dolnym środku, 0 u góry
		end
	end
	local kr = if staje then self.nt.kolor elseif stop > 0 then sc:barwaKartki(stop) else nil
	for i, z in self.zarE do
		local jest = e > start + 0.36 * (1 - z.kolej)
		if z.n.Visible ~= jest then z.n.Visible = jest end
		if jest then swiec(z, not gaz and (if staje then true elseif stop > 0 then z.kolej > 1 - stop / 5 else (i + krok) % 10 < 4), kr or CUKIERKI[i % #CUKIERKI + 1]) end
	end
	self.szyna.Visible = e > start
end
-- literka: miejsce w układzie kotka zależy od jej wieku, więc rośnie sama, gdy zbliża się do kamery
local STRONY = V3(0, 4.20, -3.66)
local PION = rad(54)
local NORM, WGORE = V3(0, sin(PION), cos(PION)), V3(0, cos(PION), -sin(PION))
function P:_literki(sc, e, sk, poz)
	local kam = workspace.CurrentCamera
	local f = kam.ViewportSize.Y / 2 / math.tan(rad(kam.FieldOfView) / 2) / sk
	local wyb = if sc.os then e - sc.os.WYBUCH else -1
	local moc = if self.nt then self.nt.nr else 1
	local ost = if sc.os then sc.ost else math.huge
	-- numery literek: najpierw NAOTW z otwarcia, potem po dwie na kartkę; każde miejsce w puli ma swoją najnowszą
	local naj = (if e >= sc.BUCH then NAOTW else 0) + 2 * min(sc.kartka, ost)
	local ileW = min(ULOTNE, 6 + 2 * moc)
	local wir = if wyb < 0 then sc.cisza else 0 -- w ciszy wirem wpadają z powrotem do książki
	local kw, sw, zost = cos(3.6 * wir ^ 1.5), sin(3.6 * wir ^ 1.5), 1 - wir ^ 2
	for m, u in self.ulot do
		local od, dl, k, kolor
		if wyb >= 0 then -- wybuch: rozlatują się wieńcem na wszystkie strony i nie zasłaniają znaków nazwy
			if m <= ileW then k, od, dl, kolor = 1000 + m, sc.os.WYBUCH, 0.44 + 0.14 * los(m, 8), self.nt.kolor end
		else
			k = naj - (naj - m) % ULOTNE
			if k > NAOTW then
				local i = (k - NAOTW + 1) // 2
				od, dl, kolor = sc:strona(i) + (if k % 2 == 0 then 0.05 else 0), 1.05, sc:barwaKartki(i)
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
				local r = max(8, 0.58 * f / q.Z * min(1, x * 9) * (1 + 0.5 * exp(-14 * x) * sin(20 * x)) * (1 - 0.8 * wir * wir))
				n.Size = UO(r, r)
				if u.k ~= k then
					u.k = k
					n.ZIndex = if wyb >= 0 then 2 else 5 -- po wybuchu lecą za banerem
					B.dajObraz(n, znaki[floor(los(k, 9) * #znaki) + 1])
					n.ImageColor3 = kolor:Lerp(B.BIEL, 0.12)
				end
				n.ImageTransparency = gladko(0.80, 1, x)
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
-- żarówki na ramie: i-ty znak zapala swoją ćwiartkę, w czasie liczenia światło biega, a pełna liczba mruga wszystkimi trzy razy
function P:_rama(n, o, e)
	local moc, kol = n.nr, n.kolor
	local cw = RAMY / LITER
	local q = e - o.PELNA
	local mrugaja = q >= 0 and q < 3 * MRUG
	local zap = mrugaja and q % MRUG >= MRUG / 2
	if mrugaja and n.mrug < q // MRUG + 1 then
		n.mrug = q // MRUG + 1
		self:_graj("zarowki", n.mrug)
	end
	local krok = floor((e - o.SIADA) * 15)
	for i, z in self.zarB do
		local tak
		if e < o.SIADA then -- kolejne światła biegną po ramie, gdy siada znak
			local c = (i - 1) // cw
			tak = e >= o.ZNAK_OD + c * o.ZNAK_CO + o.LOT + 0.016 * ((i - 1) % cw)
		elseif q < 0 then
			tak = (i - krok) % 8 > 1
		elseif mrugaja then
			tak = not zap
		else
			tak = moc < 3 or (i - floor(q * 5)) % 4 ~= 0 -- od rzadkich zostaje spokojny bieg
		end
		swiec(z, tak, kol)
	end
	-- od epickich wraca też rząd dookoła ekranu i mruga razem z ramą
	if moc >= 4 and q >= 0 then
		for i, z in self.zarE do
			if not z.n.Visible then z.n.Visible = true end
			swiec(z, if mrugaja then not zap else (i - floor(q * 6)) % 3 == 0, if moc == 5 then ZLOTA[i % 2 + 1] else kol)
		end
		self.szyna.Visible = true
	end
end

function P:_aktDrugi(sc, n, t, e, sk, ab, poz)
	local o, moc = sc.os, n.nr
	local W = ab.X / sk
	local odj = if self.wyj then gladko(0, 0.26, t - self.wyj) else 0
	if odj >= 1 then
		self.sc, self.nt, self.wyj, self.dom.Visible = nil, nil, nil, false
		return
	end
	local wyb = e - o.WYBUCH
	self.luna.BackgroundTransparency = 1 - 0.62 * gladko(0.1, 0.7, wyb) * (1 - odj)

	-- baner: spada z góry jak klocek, uderza i odbija; potem ugina się przy każdym znaku, najmocniej przy ostatnim i przy pełnej liczbie
	local SPADA = 0.20
	local b = e - o.BANER + SPADA
	local kop = 0
	for i = 1, #n.lit do
		local q = e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO - o.LOT
		if q > 0 then kop += (if i == #n.lit then 1.2 + 0.55 * moc else 1.0) * exp(-13 * q) * cos(17 * q) end
	end
	local q5 = e - o.PELNA
	if q5 > 0 then kop += (0.6 + 0.45 * moc) * exp(-11 * q5) * cos(17 * q5) end
	local bx, by = floor(W / 2), BY
	self.ban.Visible = b > 0
	if b > 0 then
		local za = b - SPADA
		if za < 0 then
			by -= (BY + RH) * (1 - (b / SPADA) ^ 2)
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
	end
	local function naBanerze(x, y) return bx + x, by + y end

	-- znaki nazwy: ze stron tuż przed kamerę, chwila zawisu i z rozpędem w baner
	local q = workspace.CurrentCamera:WorldToScreenPoint(sc:skad())
	local sx, sy = (q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk
	local ile = #n.lit
	local H = ab.Y / sk
	local duzy = 1.6 + 0.19 * moc -- jak blisko kamery przelatuje
	for i = 1, ile do
		local l = self.lit[i]
		local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO) / o.LOT
		l.Visible = x > 0
		if x > 0 then
			local y = min(1, x)
			local cx, cy = naBanerze(ZNAKI_X + (i - 1) * ZNAKI_CO, ZNAKI_Y)
			if e < o.BANER then cy = BY + ZNAKI_Y end -- leci tam, gdzie baner stanie
			local px, py = W / 2 + (i - 2.5) * 150, H * 0.60
			local A = 0.58
			local u1, u2 = 1 - (1 - min(1, y / A)) ^ 2.6, max(0, (y - A) / (1 - A)) ^ 2.1
			local ox, oy = sx + (i - 2.5) * 30, sy
			local ax, ay = ox + (px - ox) * u1, oy + (py - oy) * u1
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
	for i, f in self.iskry do
		local nr = (i - 1) // naZnak + 1
		if nr == 1 and n.byly >= 4 then nr = 4 end
		local tr = n.traf and n.traf[nr]
		local y, ix, iy, a, r, spad = -1, 0, 0, 0, 0, 50
		if q5 > 0 then
			y = q5 / 0.55
			if i <= ileI and y < 1 then
				a, r = 2 * pi * (i + los(i, 3)) / ileI, 60 + (50 + 60 * los(i, 4) + 14 * moc) * (1 - (1 - y) ^ 2.6)
				ix, iy, spad = LEWA + 192 + 0.4 * B.szer(n.napis, 6), 70, 80
				ix, iy = naBanerze(ix, iy)
			else
				y = -1
			end
		elseif tr then
			y = if (i - 1) % naZnak < 2 + moc then (e - tr.od) / 0.40 else -1
			a, r = 2 * pi * ((i - 1) % naZnak + los(i, 3)) / naZnak, (46 + 34 * los(i, 4) + 8 * moc) * (1 - (1 - y) ^ 2.4)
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

	-- angielska nazwa, potem rzadkość i szansa: liczba kręci się coraz wolniej, rośnie i staje
	local na = e - o.NAZWA
	self.enT.Visible, self.enO.Visible = na > 0, na > 0
	if na > 0 then
		local w = 1 - (1 - min(1, na / 0.24)) ^ 3
		self.enT.Position = U2(0.5, LEWA - 46 * (1 - w), 0.5, 29)
	end
	wskocz(self.rzO, e - o.SZANSA + 0.10)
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
		zs.Scale = if q5 > 0.9 then 1 elseif q5 > 0 then 1 + (0.14 + 0.055 * moc) * exp(-8 * q5) * cos(12 * q5) else 0.74 + 0.20 * u
		self.szT.Position = U2(0.5, LEWA + 192, 0.5, 70 - (if q5 > 0 or not n.tkOd then 0 else 7 * exp(-22 * (e - n.tkOd)))) -- każda nowa liczba podskakuje jak na bębnie
		self.szT.TextColor3 = if q5 > 0 then B.ZLOTO:Lerp(B.BIEL, exp(-6 * q5)) else B.BIEL
		if q5 > 0 and not n.pelna then
			n.pelna = true
			self:_graj("final")
		end
	end
	wskocz(self.nowT, if n.w.nowy then e - o.NOWY else -1)
	if n.w.nowy then self.nowT.Position = U2(0.5, RW / 2 - 60, 0.5, -RH / 2 - 4 * floor(1.5 + 1.5 * sin(t * 3.2))) end -- po pikselu w górę i w dół
	wskocz(self.zal, e - o.GUZIKI)
	wskocz(self.ok, e - o.GUZIKI - 0.06)
	if e > o.GUZIKI + 0.05 and not self.gotowe then self.gotowe, self.k.Enabled, self.kD.Enabled = true, true, false end

	-- poświata od rzadkich
	local s4 = e - o.SIADA
	self.posw.Visible = moc >= 3 and b > 0
	if self.posw.Visible then
		local sila = ({ 0, 0, 0.26, 0.46, 0.72 })[moc]
		local a = sila * (0.45 * gladko(0.1, 0.6, b) + 0.55 * gladko(-0.05, 0.12, s4)) + 0.25 * sila * (if s4 > 0 then exp(-3.5 * s4) else 0) + 0.3 * sila * (if q5 > 0 then exp(-2 * q5) else 0)
		self.posw.Position = self.ban.Position
		for i, f in self.poswS do f.BackgroundTransparency = 1 - min(1, 0.55 * a * (0.90 + 0.10 * sin(t * 3 - i))) end
	end
	-- fale: kwadratowy pierścień z kostek przy wybuchu z książki, potem spod banera; legenda ma go jeszcze raz przy pełnej liczbie
	local fx, fy, fe, fr = sx, sy, wyb, 0.8
	if s4 > 0 and moc >= 3 then fx, fy, fe, fr = bx, by, s4, 1 end
	if q5 > 0 and moc == 5 then fx, fy, fe, fr = bx, by, q5, 1.15 end
	for i, f in self.fale do
		local x = (fe - 0.12 * (i - 1)) / 0.62
		f.f.Visible = moc >= 2 * i and x > 0 and x < 1
		if f.f.Visible then
			local r = 1 - (1 - x) ^ 4
			f.f.Position, f.f.Size = UO(fx, fy), UO((240 + 900 * r) * fr, (130 + 560 * r) * fr)
			local st = floor(4 * x ^ 1.6) / 4 -- znika czterema stopniami
			if f.st ~= st then
				f.st, f.o.Transparency = st, 0.3 + 0.7 * st
				for _, n in f.n do n.ImageTransparency = st end
			end
		end
	end
	-- promienie ze schodków: błysk spod książki przy wybuchu, a od epickich powoli krążą za banerem
	for i, f in self.prom do
		local w, px, py, kat
		if s4 < 0 then
			local ile = min(PROMIENI, 4 + 2 * moc)
			w = if wyb > 0 and i <= ile then (0.30 + 0.09 * moc) * exp(-6.5 * wyb) else 0
			px, py, kat = sx, sy, 360 / ile * i + 25 * wyb
		else
			w = if moc >= 4 then (if moc == 5 then 0.55 else 0.32) * gladko(0, 0.5, s4) * (1 - 0.35 * gladko(4, 8, s4)) + (if q5 > 0 and moc == 5 then 0.30 * exp(-3 * q5) else 0) else 0
			px, py, kat = bx, by, 360 / PROMIENI * i + 9 * s4
		end
		f.Visible = w > 0.02
		if f.Visible then
			f.Position, f.Rotation, f.ImageTransparency = UO(px + PROMIEN / 2 * cos(rad(kat)), py + PROMIEN / 2 * sin(rad(kat))), kat, 1 - min(1, w)
		end
	end
	-- konfetti od rzadkich; u legendy pierwsza część leci od razu, reszta to deszcz złota po drugim wybuchu
	local ileK = if moc == 5 then 12 elseif moc == 4 then 20 elseif moc == 3 then 10 else 0
	for i, f in self.skrawki do
		local deszcz = i > ileK
		if deszcz then
			local dl = 1.1 + 0.6 * los(i, 3)
			local tt = q5 - 1.0 * los(i, 4)
			local x = tt / dl
			if x > 1 and q5 < 5 then x = x % 1 end -- pada przez kilka sekund
			f.Visible = moc == 5 and q5 > 0 and x > 0 and x < 1
			if f.Visible then
				local j = i + tt // dl * 40
				f.Position = UO(W * los(j, 5) + 16 * sin(x * 9 + i), -30 + (H + 60) * (0.35 * x + 0.65 * x * x))
				f.ImageTransparency = 0
			end
			continue
		end
		local z2 = 1.15 + 0.7 * los(i, 3)
		local x = ((if moc < 5 then q5 else s4) - 0.05 * los(i, 4)) / z2
		f.Visible = x > 0 and x < 1
		if f.Visible then
			local bok = if i % 2 == 0 then 1 else -1
			local tt = x * z2
			local v = 380 + 460 * los(i, 5)
			f.Position = UO(bx + bok * (150 + 230 * los(i, 6)) + bok * v * (1 - exp(-2.6 * tt)) / 2.6 + 14 * sin(tt * 9 + i), by - (150 + 330 * los(i, 7)) * (1 - exp(-3 * tt)) / 3 * 1.6 + 170 * tt * tt)
			f.ImageTransparency = x ^ 3
		end
	end
	-- błysk ekranu: raz przy wybuchu i drugi raz tylko u legendy
	local bl = (0.10 + 0.075 * moc) * exp(-8 * max(0, wyb)) + (if moc == 5 and q5 > 0 then 0.34 * exp(-7 * q5) else 0)
	self.blysk.Visible = bl > 0.01
	if bl > 0.01 then self.blysk.BackgroundTransparency = 1 - bl end
end

function P:klatka(t)
	self.tl = t
	local sc = self.sc
	if not sc or not sc.cf then return end
	local e, sk = sc.e, self.skala()
	local ab, poz = self.dom.AbsoluteSize, self.dom.AbsolutePosition
	local o = sc.os
	local wyb = if o then e - o.WYBUCH else -1
	local cien = if self.wyj then 0 else gladko(0.35, 1.1, e) * (if wyb > 0 then exp(-3.2 * wyb) else 1)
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
			self.szyna.Visible = false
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
