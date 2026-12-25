-- Notatnik na ekranie, trzy akty:
--   1 NAPIĘCIE  dookoła ekranu biegnie rząd kolorowych żarówek, coraz szybciej; z każdą kartką ze stron wyskakują literki jak popcorn, w barwie tej kartki
--   2 STRZAŁ    żarówki gasną, literki wpadają z powrotem do książki, wybuch; znaki nazwy przelatują blisko kamery i wbijają się w baner,
--               każdy zapala kolejną część żarówek na jego ramie
--   3 FINAŁ     „1 IN ?” zaczyna rosnąć aż do „1 IN N”, wszystkie żarówki mrugają razem trzy razy; od EPIC konfetti, LEGENDARY: drugi wybuch, deszcz złota, promienie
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
local NK, NS, CS = NumberSequenceKeypoint.new, NumberSequence.new, ColorSequence.new
local K = Enum.KeyCode
local P = {}
P.__index = P

local LITER, ULOTNE, SKRAWKI, ISKRY, PROMIENI, FAL = 4, 16, 40, 18, 7, 2 -- pule: tyle elementów powstaje raz; naraz rusza się najwyżej ok. 60
local BRZEG, RAMY = 40, 32 -- żarówki dookoła ekranu i na ramie banera (stoją, zmieniają tylko barwę)
local MRUG = 0.36 -- okres mrugania: najwyżej trzy razy na sekundę (dzieci, padaczka światłoczuła)
---------------------------------------------------------------- wymiary banera (jednostki interfejsu: ekran ma 580 wysokości)
local BW, BH = 804, 186
local IW = BH * 1024 / 289 -- obraz skilla: cała wysokość, dosunięty do prawej
local SKOS = 14.2 -- kąt cięcia, prawie jak plansze w pojedynku (15,4 nie mieści się w gradiencie: 2·XC·cos ≤ BH/sin)
local XC = 374 -- cięcie w połowie wysokości: tyle od środka
local OBROT = -2.4
local ZNAKI_X, ZNAKI_CO, ZNAKI_Y = -304, 86, -43
local ZNAK = 1.2 -- wielkość znaku nazwy
local LEWA = -346 -- lewy brzeg napisów

local function gladko(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
local ZLOTA = { RGB(255, 214, 74), RGB(255, 178, 32), RGB(255, 240, 170) }
local SZARA = Katalog.RZADKOSCI.common.kolor
local function sprezyna(e) return if e <= 0 then 0 else 1 - exp(-7 * e) * cos(13 * e) end
local function los(i, k)
	local x = sin(i * 127.1 + k * 311.7) * 43758.5453
	return x - floor(x)
end
local znaki = {}
for _, s in Skille.ATAKI do for _, c in utf8.codes(s.jp) do table.insert(znaki, utf8.char(c)) end end

-- skośne cięcie: gradient przezroczystości, który po obu stronach ucina element pod kątem SKOS; x0, x1: cięcia liczone od środka elementu
-- Roblox prowadzi obrócony gradient przez środek, od krawędzi do krawędzi elementu (zmierzone w Studio 25.12): długość to min(w/cos, h/sin)
local function miejsce(w, h, x) return x * cos(rad(SKOS)) / min(w / cos(rad(SKOS)), h / sin(rad(SKOS))) + 0.5 end
local function ciecie(w, h, x0, x1, a0, rozmyj) -- a0: przezroczystość w środku; rozmyj: ile jednostek zanika lewa strona
	local a, b = miejsce(w, h, x0), miejsce(w, h, x1)
	local d = 1.4 / w
	local lewy = if rozmyj then miejsce(w, h, x0 + rozmyj) else a + d
	return NS({ NK(0, 1), NK(max(0.001, a), 1), NK(lewy, a0 or 0), NK(min(b, 0.998) - d, a0 or 0), NK(min(b, 0.998), 1), NK(1, 1) })
end
local function kolo(x) return x:FindFirstChildOfClass("UIGradient") end
local function plat(rodzic, nazwa, w, h, xc, zi, kolor) -- skośna płyta
	local f = B.ramka(rodzic, { Name = nazwa, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(w, h), ZIndex = zi, BackgroundTransparency = 0, BackgroundColor3 = kolor or B.BIEL })
	B.nowy("UIGradient", { Rotation = SKOS, Transparency = ciecie(w, h, -xc, xc) }, f)
	return f
end
-- miękka plama światła; bez kolistych gradientów w tej wersji Robloxa zostaje niewidoczna
local function plama(rodzic, nazwa, w, h, zi)
	local f = B.ramka(rodzic, { Name = nazwa, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(w, h), ZIndex = zi, Visible = false })
	local g = B.nowy("UIGradient", { Transparency = NS({ NK(0, 0), NK(0.25, 0.22), NK(0.5, 0.60), NK(0.78, 0.92), NK(1, 1) }) }, f)
	local ok = pcall(function() g.Type = Enum.GradientType.Elliptical end)
	return f, ok
end

-- żarówka: świeci barwą z miękką obwódką, zgaszona jest ciemnym szkiełkiem. Pisze tylko przy zmianie.
local function zarowka(rodzic, nazwa, r, zi)
	local f = B.ramka(rodzic, { Name = nazwa, AnchorPoint = V2(0.5, 0.5), Size = UO(r, r), BackgroundTransparency = 0, ZIndex = zi })
	B.rogi(f, UDim.new(0.5, 0))
	return { f = f, r = r, o = B.nowy("UIStroke", { Color = B.ATRAMENT, Thickness = 2.5 }, f) }
end
local function swiec(z, tak, k)
	if z.tak == tak and z.k == k then return end
	z.tak, z.k = tak, k
	z.f.BackgroundColor3 = if tak then k:Lerp(B.BIEL, 0.55) else k:Lerp(B.ATRAMENT, 0.62)
	z.o.Color, z.o.Thickness, z.o.Transparency = if tak then k else B.ATRAMENT, if tak then 0.30 * z.r else 2.5, if tak then 0.30 else 0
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
	s.brzegi = {}
	for i = 1, 2 do
		local f = B.ramka(d, { Name = "Brzegi" .. i, Size = U2(1.4, 0, 1, 240), AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), BackgroundColor3 = RGB(24, 10, 50), ZIndex = 1 })
		B.nowy("UIGradient", { Rotation = if i == 1 then 0 else 90, Transparency = NS({ NK(0, 0), NK(0.20, 0.25), NK(0.42, 1), NK(0.58, 1), NK(0.80, 0.25), NK(1, 0) }) }, f)
		s.brzegi[i] = f
	end
	s.szyna = B.ramka(d, { Name = "Szyna", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(1, -36, 1, -36), ZIndex = 2, Visible = false })
	B.rogi(s.szyna, UDim.new(0, 26))
	s.szynaO = B.nowy("UIStroke", { Color = B.ATRAMENT, Thickness = 6, Transparency = 0.25 }, s.szyna)
	s.zarE = {}
	for i = 1, BRZEG do
		s.zarE[i] = zarowka(s.dom, "Zarowka" .. i, 21, 2) -- pod literkami i pod banerem
		s.zarE[i].f.Visible = false
	end
	-- przyciemnienie góry ekranu, żeby baner odcinał się od jasnego placu
	s.luna = B.ramka(d, { Name = "Cien", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, -120), Size = U2(1.4, 0, 0.75, 120), BackgroundColor3 = RGB(24, 10, 50), ZIndex = 1 })
	B.nowy("UIGradient", { Rotation = 90, Transparency = NS({ NK(0, 0), NK(0.45, 0.12), NK(0.75, 0.62), NK(1, 1) }) }, s.luna)
	s.blysk = B.ramka(d, { Name = "Blysk", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(1.4, 0, 1, 260), BackgroundColor3 = B.BIEL, ZIndex = 9, Visible = false })

	-- poświata i fale za banerem
	s.poswO = B.ramka(d, { Name = "Poswiata", AnchorPoint = V2(0.5, 0.5), Size = UO(10, 10), ZIndex = 2 })
	s.posw, s.poswOk = plama(s.poswO, "Swiatlo", 1240, 520, 1)
	s.prom = {}
	for i = 1, PROMIENI do
		local f = B.ramka(d, { Name = "Promien" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(1500, 46 + 40 * los(i, 9)), BackgroundTransparency = 0, ZIndex = 2, Visible = false })
		B.nowy("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.30, 0.85), NK(0.5, 0), NK(0.70, 0.85), NK(1, 1) }) }, f)
		s.prom[i] = f
	end
	s.fale = {}
	for i = 1, FAL do
		local f = B.ramka(d, { Name = "Fala" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(10, 10), ZIndex = 2, Visible = false })
		B.rogi(f, UDim.new(0.5, 0))
		s.fale[i] = { f = f, o = B.nowy("UIStroke", { Thickness = 10, Color = B.BIEL }, f) }
	end
	s.skrawki = {}
	for i = 1, SKRAWKI do
		local f = B.ramka(d, { Name = "Skrawek" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(9 + 5 * los(i, 1), 13 + 8 * los(i, 2)), BackgroundTransparency = 0, ZIndex = if i % 3 == 0 then 8 else 2, Visible = false })
		B.rogi(f, UDim.new(0, 4))
		s.skrawki[i] = f
	end

	s.iskry = {}
	for i = 1, ISKRY do
		s.iskry[i] = B.ramka(d, { Name = "Iskra" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(10, 10), BackgroundTransparency = 0, ZIndex = 8, Visible = false })
		B.rogi(s.iskry[i], UDim.new(0.5, 0))
	end

	-- baner: ciemna obwódka, rama w barwie rzadkości, tło skilla, obraz, cień pod napisy, smugi, połysk
	local b = B.ramka(d, { Name = "Baner", AnchorPoint = V2(0.5, 0.5), Size = UO(BW, BH), Rotation = OBROT, ZIndex = 3 })
	s.ban, s.banSk = b, B.nowy("UIScale", {}, b)
	s.cien = plat(b, "CienBanera", BW + 36, BH + 24, XC + 8, 1, RGB(24, 8, 48))
	s.cien.Position = U2(0.5, 0, 0.5, 10)
	s.cien.BackgroundTransparency = 0.45
	plat(b, "Obwodka", BW + 34, BH + 22, XC + 11, 2, B.ATRAMENT)
	s.rama = plat(b, "Rama", BW + 24, BH + 12, XC + 6, 3)
	s.tlo = plat(b, "Tlo", BW, BH, XC, 4)
	local xi = (BW - IW) / 2
	s.obr = B.obraz(b, "IconBall", { Name = "Obraz", Position = U2(0.5, xi, 0.5, 0), Size = UO(IW, BH), ScaleType = Enum.ScaleType.Stretch, ZIndex = 5 })
	B.nowy("UIGradient", { Rotation = SKOS, Transparency = ciecie(IW, BH, -IW / 2 + 28, XC - xi, 0, 110) }, s.obr)
	-- zastępczy obraz z ikony skilla, dopóki nie ma właściwego
	s.iko = B.obraz(b, "IconBall", { Name = "Ikona", Position = U2(0.5, 214, 0.5, 0), Size = UO(BH - 14, BH - 14), ZIndex = 6, Visible = false })
	s.ikoP = plama(b, "IkonaSwiatlo", 420, BH, 5)
	s.podN = B.ramka(b, { Name = "PodNapisy", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(BW, BH), ZIndex = 6, BackgroundTransparency = 0.12 })
	local x0, x1 = miejsce(BW, BH, -XC), miejsce(BW, BH, 10)
	B.nowy("UIGradient", { Rotation = SKOS, Transparency = NS({ NK(0, 1), NK(x0, 1), NK(x0 + 0.002, 0), NK(x0 + (x1 - x0) * 0.55, 0.22), NK(x0 + (x1 - x0) * 0.82, 0.68), NK(x1, 1), NK(1, 1) }) }, s.podN)
	s.smugi = {}
	for i = 1, 6 do
		local f = B.ramka(b, { Name = "Smuga" .. i, AnchorPoint = V2(0.5, 0.5), Size = UO(90 + 90 * los(i, 5), 2 + 2 * los(i, 6)), BackgroundTransparency = 0, ZIndex = 7, Visible = false })
		B.nowy("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.7, 0.35), NK(1, 1) }) }, f)
		s.smugi[i] = f
	end
	s.polysk = B.ramka(b, { Name = "Polysk", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(2 * XC - 52, BH), ZIndex = 11, BackgroundTransparency = 0.45, BackgroundColor3 = B.BIEL, Visible = false })
	s.polyskG = B.nowy("UIGradient", { Rotation = SKOS, Transparency = NS({ NK(0, 1), NK(0.42, 1), NK(0.5, 0), NK(0.58, 1), NK(1, 1) }) }, s.polysk)

	-- żarówki na ramie, od lewego górnego rogu z zegarem; każda strona ma ich tyle, żeby odstępy były równe
	s.zarB = {}
	local g, h = XC + 6, BH / 2 + 6
	local t = h * math.tan(rad(SKOS))
	local rogi = { V2(-g + t, -h), V2(g + t, -h), V2(g - t, h), V2(-g - t, h) }
	local strony, razem = { 13, 3, 13, 3 }, 0
	for i, ile in strony do
		local p, q = rogi[i], rogi[i % 4 + 1]
		for j = 0, ile - 1 do
			razem += 1
			local x = p:Lerp(q, j / ile)
			s.zarB[razem] = zarowka(b, "ZarowkaR" .. razem, 15, 8)
			s.zarB[razem].f.Position = U2(0.5, x.X, 0.5, x.Y)
		end
	end
	assert(razem == RAMY)

	-- napisy na banerze
	s.enT = B.napis(b, { Name = "Nazwa", AnchorPoint = V2(0, 0.5), Position = U2(0.5, LEWA, 0.5, 21), Size = UO(400, 37), Text = "", Obrys = 4, ZIndex = 9, TextXAlignment = Enum.TextXAlignment.Left })
	s.rzO = plat(b, "Rzadkosc", 168, 34, 68, 9)
	s.rzO.Position = U2(0.5, LEWA + 66, 0.5, 63)
	s.rzT = B.napis(s.rzO, { Text = "", Position = US(0.5, 0.5), Size = US(0.72, 0.66), Obrys = 0, TextColor3 = B.ATRAMENT, ZIndex = 2 })
	s.szT = B.napis(b, { Name = "Szansa", AnchorPoint = V2(0, 0.5), Position = U2(0.5, LEWA + 148, 0.5, 62), Size = UO(300, 50), Text = "", Obrys = 5, ZIndex = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = B.ZLOTO })
	s.nowT = B.napis(b, { Name = "Nowy", Position = U2(0.5, XC - 10, 0.5, -BH / 2 + 4), Size = UO(124, 46), Text = "NEW!", Rotation = 13, Obrys = 5, ZIndex = 12, TextColor3 = B.ZIELEN })

	-- znaki nazwy i luźne literki lecą nad wszystkim
	s.lit, s.ulot = {}, {}
	for i = 1, LITER do
		-- TextScaled kończy się na rozmiarze 100 pikseli, więc na dużym ekranie znaki byłyby za małe; stały rozmiar rośnie razem z UIScale
		local n = B.napis(d, { Name = "Znak" .. i, Text = "", Size = UO(90, 90), TextScaled = false, TextSize = 100, Obrys = 5, ZIndex = 6 })
		s.lit[i] = { n = n, sk = B.nowy("UIScale", {}, n), g = B.nowy("UIGradient", { Rotation = 90 }, n) }
	end
	for i = 1, ULOTNE do
		local n = B.napis(d, { Name = "Literka" .. i, Text = "", Size = UO(80, 80), TextScaled = false, TextSize = 60, Obrys = 3.5, ZIndex = 5, Visible = false })
		s.ulot[i] = { n = n, sk = B.nowy("UIScale", {}, n), o = n:FindFirstChildOfClass("UIStroke") }
	end

	-- przyciski po obu stronach kotka
	s.zal = B.guzik(d, "guzG", { Name = "Zaloz", Tnij = 0.62, Position = U2(0.5, 292, 1, -62), Size = UO(196, 70), ZIndex = 7 }) -- na najmniejszym telefonie 45 pikseli wysokości
	s.zalT = B.napis(s.zal, { Text = "EQUIP", Position = US(0.56, 0.46), Size = US(0.62, 0.45), Obrys = 3 })
	s.zalK, s.zalKT = B.klawisz(s.zal, "E", { Position = U2(0, 34, 0.47, 0), Size = UO(30, 28) })
	s.ok = B.guzik(d, "guzS", { Name = "Ok", Tnij = 0.62, Position = U2(0.5, -292, 1, -62), Size = UO(160, 70), ZIndex = 7 })
	B.napis(s.ok, { Text = "OK", Position = US(0.5, 0.46), Size = US(0.62, 0.45), Obrys = 3 })
	B.akcja(s.k, "Zaloz", { K.E, K.ButtonX }, s.zal):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(true) end end)
	B.akcja(s.k, "Ok", { K.Q, K.Space, K.ButtonB }, s.ok):Connect(function() if s:_moznaWyjsc() then s:koniecNotatnika(false) end end)
	return s
end

---------------------------------------------------------------- początek i koniec
function P:_schowaj() -- wszystko, co się rusza
	for _, u in self.ulot do u.n.Visible = false end
	for _, l in self.lit do l.n.Visible = false end
	for _, lista in { self.skrawki, self.iskry, self.prom } do for _, f in lista do f.Visible = false end end
	for _, f in self.fale do f.f.Visible = false end
	for _, z in self.zarE do z.f.Visible = false end
	for _, x in { self.szyna, self.zal, self.ok, self.blysk, self.posw } do x.Visible = false end
end
function P:otworz(sc) -- sc: scena z Notatnik.graj
	self.sc, self.nt, self.wyj = sc, nil, nil
	self:_schowaj()
	self.byla, self.gotowe, self.ban.Visible, self.polysk.Visible = 0, false, false, false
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
	for _, c in utf8.codes(st.jp) do table.insert(n.lit, utf8.char(c)) end
	local jasny = B.BIEL:Lerp(rz.kolor, 0.12)
	for i, l in self.lit do
		l.n.Text, l.n.TextColor3, l.n.Visible = n.lit[i] or "", B.BIEL, false
		l.g.Color = CS({ ColorSequenceKeypoint.new(0, jasny), ColorSequenceKeypoint.new(0.42, jasny), ColorSequenceKeypoint.new(1, rz.kolor) })
	end
	kolo(self.rama).Color = CS({ ColorSequenceKeypoint.new(0, B.BIEL:Lerp(rz.kolor, 0.45)), ColorSequenceKeypoint.new(0.35, rz.kolor), ColorSequenceKeypoint.new(1, rz.kolor:Lerp(B.ATRAMENT, 0.25)) })
	kolo(self.tlo).Color = CS({ ColorSequenceKeypoint.new(0, st.ciemny), ColorSequenceKeypoint.new(0.45, st.ciemny), ColorSequenceKeypoint.new(1, st.b) })
	self.podN.BackgroundColor3 = st.ciemny:Lerp(RGB(0, 0, 0), 0.35)
	local obraz = "baner_" .. w.skill
	local jest = OBR[obraz] ~= nil
	self.obr.Visible, self.iko.Visible, self.ikoP.Visible = jest, not jest, not jest
	if jest then
		B.dajObraz(self.obr, obraz)
	else
		B.dajObraz(self.iko, st.ikona)
		self.ikoP.Position, self.ikoP.BackgroundColor3, self.ikoP.BackgroundTransparency = U2(0.5, 214, 0.5, 0), st.a, 0.35
	end
	for i, f in self.smugi do f.BackgroundColor3 = if i % 2 == 0 then st.a else B.BIEL end
	for i, f in self.skrawki do
		local sz = if n.nr == 5 then 1.45 else 1 -- złoto pada w większych kawałkach
		f.Size = UO((9 + 5 * los(i, 1)) * sz, (13 + 8 * los(i, 2)) * sz)
		f.BackgroundColor3 = if n.nr == 5 then ZLOTA[i % 3 + 1] elseif i % 3 == 0 then B.BIEL elseif i % 3 == 1 then rz.kolor else st.a
	end
	for i, f in self.iskry do f.BackgroundColor3 = if i % 2 == 0 then B.BIEL else rz.kolor:Lerp(B.BIEL, 0.25) end
	for i, f in self.prom do f.BackgroundColor3 = rz.kolor:Lerp(B.BIEL, if i % 2 == 0 then 0.55 else 0.15) end
	for _, f in self.fale do f.o.Color = rz.kolor end
	for _, z in self.zarB do swiec(z, false, rz.kolor) end
	self.posw.BackgroundColor3 = rz.kolor
	self.blysk.BackgroundColor3 = B.BIEL:Lerp(rz.kolor, 0.45)
	self.rzO.BackgroundColor3, self.rzT.Text = rz.kolor, rz.nazwa
	self.enT.Text = k.nazwa:upper()
	n.napis = Wzory.napisSzansy(w.szansa):upper()
	self.szT.Text = n.napis
	for _, x in { self.zal, self.ok, self.nowT, self.enT, self.rzO, self.szT } do x.Visible = false end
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
	n.koniec(zaloz)
end
function P:_graj(co, i) if self.dzwiek then self.dzwiek(co, if self.nt then self.nt.nr else 1, i) end end

---------------------------------------------------------------- akt pierwszy: żarówki dookoła ekranu i literki jak popcorn
local function bieg(x) return if x < 1.8 then 4 * x + 3.1 * x * x else 17.2 + 15 * (x - 1.8) end -- ile kroków zrobił rząd żarówek: coraz szybciej, potem równo
function P:_brzegi(sc, e, W, H)
	local start = 0.40 -- żarówki wskakują jedna za drugą z dołu w górę, obiema stronami
	local gaz = sc.os and e >= sc.os.STAJE + 0.09 -- cisza: wszystko gaśnie
	local krok = floor(bieg(max(0, e - start - 0.2)))
	local staje = sc.os and (e >= sc.os.STAJE or sc.tempo > 1.6)
	if self.wymE ~= W * 10000 + H then -- miejsca liczą się raz na rozmiar ekranu, w równych odstępach po prostokącie szyny
		self.wymE = W * 10000 + H
		local w, h = W - 36, H - 36
		for i, z in self.zarE do
			local s = ((i - 0.5) / BRZEG * 2 * (w + h) + w / 2 + h + w) % (2 * (w + h)) -- od środka dolnego brzegu
			local x, y
			if s < w then x, y = s, 0 elseif s < w + h then x, y = w, s - w elseif s < 2 * w + h then x, y = 2 * w + h - s, h else x, y = 0, 2 * (w + h) - s end
			z.f.Position = UO(18 + x, 18 + y)
			z.kolej = math.abs((i - 0.5) / BRZEG * 2 - 1) -- 1 przy dolnym środku, 0 u góry
		end
	end
	local kr = if staje then self.nt.kolor else nil
	for i, z in self.zarE do
		local jest = e > start + 0.36 * (1 - z.kolej)
		if z.f.Visible ~= jest then z.f.Visible = jest end
		if jest then swiec(z, not gaz and (staje or (i + krok) % 3 == 0), kr or CUKIERKI[i % #CUKIERKI + 1]) end
	end
	self.szyna.Visible = e > start
	self.szynaO.Transparency = 1 - 0.75 * gladko(start, start + 0.35, e)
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
	-- numery literek idą po dwie na kartkę; każde miejsce w puli ma swoją najnowszą
	local naj = 2 * min(sc.kartka, ost)
	for m, u in self.ulot do
		local od, dl, k, kolor
		if wyb >= 0 then -- wybuch: wszystkie naraz, bliżej kamery
			k, od, dl = 1000 + m, sc.os.WYBUCH + 0.012 * m, 0.85 + 0.35 * los(m, 8)
			kolor = if m <= 6 + 2 * moc then self.nt.kolor else nil
		else
			k = naj - (naj - m) % ULOTNE
			if k >= 1 then
				local i = (k + 1) // 2
				od, dl, kolor = sc:strona(i) + (if k % 2 == 0 then 0.07 else 0), 1.05, sc:barwaKartki(i)
			end
		end
		local x = if kolor then (e - od) / dl else -1
		local n = u.n
		local widac = x > 0 and x < 1
		if widac then
			local wys = (if wyb >= 0 then 3.1 + 1.9 * los(k, 1) else 1.9 + 2.6 * los(k, 1)) * (1 - (1 - x) ^ 2.2)
			local bok = (los(k, 2) - 0.5) * 2.7 + (los(k, 3) - 0.5) * (if wyb >= 0 then 6.4 else 3.6) * x
			local gora = (los(k, 4) - 0.5) * 1.6 + (1.7 + 1.1 * los(k, 5)) * x - 4.3 * x * x
			local z = if wyb < 0 then sc.cisza ^ 2 else 0 -- w ciszy wpadają z powrotem do książki
			local p = STRONY + (NORM * (0.15 + wys) + V3(bok, 0, 0) + WGORE * gora) * (1 - z)
			local q = kam:WorldToScreenPoint(sc.cf * p)
			widac = q.Z > 0.6
			if widac then
				n.Position = UO((q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk)
				local r = 0.62 * f / q.Z / 60 * min(1, x * 9) * (1 + 0.5 * exp(-14 * x) * sin(20 * x)) * (1 - 0.8 * z)
				r = max(0.1, floor(r * 14 + 0.5) / 14) -- mało różnych rozmiarów pisma, żeby telefon nie rysował znaków od nowa co klatkę
				if u.r ~= r then u.r, u.sk.Scale = r, r end
				n.Rotation = (los(k, 6) - 0.5) * 70 + (if los(k, 7) > 0.5 then 1 else -1) * (170 + 260 * los(k, 7)) * x
				if u.k ~= k then
					u.k = k
					n.Text, n.TextColor3, u.o.Color = znaki[floor(los(k, 9) * #znaki) + 1], B.BIEL:Lerp(kolor, 0.16), kolor:Lerp(B.ATRAMENT, if kolor == SZARA then 0.6 else 0.16) -- srebrne giną na jasnych stronach
				end
				local pr = gladko(0.80, 1, x)
				n.TextTransparency, u.o.Transparency = pr, pr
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
			tak = (i - krok) % 4 ~= 0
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
			if not z.f.Visible then z.f.Visible = true end
			swiec(z, if mrugaja then not zap else (i - floor(q * 6)) % 3 == 0, if moc == 5 then ZLOTA[i % 2 + 1] else kol)
		end
		self.szyna.Visible, self.szynaO.Transparency = true, 0.25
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

	-- baner: wjeżdża z lewej z rozmachem, uderza przy każdym znaku, najmocniej przy ostatnim i przy pełnej liczbie
	local b = wyb - 0.12
	local kop = 0
	for i = 1, #n.lit do
		local q = e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO - o.LOT
		if q > 0 then kop += (if i == #n.lit then 1.2 + 0.55 * moc else 1.0) * exp(-13 * q) * cos(17 * q) end
	end
	local q5 = e - o.PELNA
	if q5 > 0 then kop += (0.6 + 0.45 * moc) * exp(-11 * q5) * cos(17 * q5) end
	local bx, by = W / 2 - 6, 22 + BH / 2 + 22
	local obr, bsk, wjazd = OBROT, 1, 0
	self.ban.Visible = b > 0
	if b > 0 then
		local r = exp(-13 * b) * (1 + 13 * b)
		local za = max(0, b - 0.30)
		wjazd = -(W * 0.62 + BW / 2) * r
		bx += wjazd + (5 + 4 * moc) * exp(-9 * za) * sin(24 * za) * (if za > 0 then 1 else 0)
		by += 2.2 * sin(t * 1.7) + 3.6 * kop - (by + BH) * odj ^ 2
		obr += -7 * r + 0.28 * sin(t * 1.15) + 0.35 * kop
		bsk = 1 + 0.014 * kop
		self.ban.Position, self.ban.Rotation, self.banSk.Scale = UO(bx, by), obr, bsk
		for i, f in self.smugi do -- smugi pędu płyną przez spokojną lewą stronę
			local x = (t * (0.35 + 0.35 * los(i, 7)) + los(i, 8)) % 1
			f.Visible = x > 0.02
			f.Position = U2(0.5, -XC + 70 + 440 * x, 0.5, -BH / 2 + 14 + (BH - 28) * los(i, 9))
			f.BackgroundTransparency = 1 - 0.42 * sin(pi * x)
		end
		local po = (e - o.SIADA - 0.05) / 0.62 -- połysk przebiega po ostatnim znaku, a potem co kilka sekund
		if po > 1 then po = ((e - o.SIADA - 0.05) % 3.4) / 0.62 end
		self.polysk.Visible = moc >= 2 and po > 0 and po < 1
		if self.polysk.Visible then self.polyskG.Offset = V2(-0.62 + 1.24 * po, 0) end
	end
	local c, z = cos(rad(obr)), sin(rad(obr))
	local function naBanerze(x, y) return bx + (x * c - y * z) * bsk, by + (x * z + y * c) * bsk end

	-- znaki nazwy: ze stron tuż przed kamerę, chwila zawisu i z rozpędem w baner
	local q = workspace.CurrentCamera:WorldToScreenPoint(sc:skad())
	local sx, sy = (q.X - poz.X) / sk, (q.Y - poz.Y + (self.przes or 0)) / sk
	local ile = #n.lit
	local H = ab.Y / sk
	local duzy = 1.45 + 0.17 * moc -- jak blisko kamery przelatuje
	for i = 1, ile do
		local l = self.lit[i]
		local x = (e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO) / o.LOT
		l.n.Visible = x > 0
		if x > 0 then
			local y = min(1, x)
			local cx, cy = naBanerze(ZNAKI_X + (i - 1) * ZNAKI_CO, ZNAKI_Y)
			cx -= wjazd -- leci tam, gdzie baner stanie
			local px, py = W / 2 + (i - 2.5) * 150, H * 0.60
			local A = 0.58
			local u1, u2 = 1 - (1 - min(1, y / A)) ^ 2.6, max(0, (y - A) / (1 - A)) ^ 2.1
			local ox, oy = sx + (i - 2.5) * 30, sy
			local ax, ay = ox + (px - ox) * u1, oy + (py - oy) * u1
			l.n.Position = UO(ax + (cx - ax) * u2, ay + (cy - ay) * u2)
			l.n.Rotation = obr * u2 + (1 - u1) * (if i % 2 == 0 then 260 else -260) + (if i % 2 == 0 then 9 else -9) * (1 - u2)
			local po = (x - 1) * o.LOT
			if po > 0 and n.byly < i then -- znak siadł na banerze
				n.byly = i
				n.traf = n.traf or {}
				n.traf[i] = { x = ZNAKI_X + (i - 1) * ZNAKI_CO, od = o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT }
				self:_graj("litera", i)
				if i == ile then self:_graj("baner") end
			end
			local s = 0.12 + (duzy - 0.12) * u1
			l.sk.Scale = ZNAK * (if po > 0 then 1 + 0.30 * exp(-10 * po) * cos(19 * po) else s + (1.30 - s) * u2)
		end
	end
	if odj > 0 then return end

	-- iskry spod każdego znaku
	local naZnak = ISKRY // 3
	for i, f in self.iskry do
		local nr = (i - 1) // naZnak + 1
		if nr == 1 and n.byly >= 4 then nr = 4 end
		local tr = n.traf and n.traf[nr]
		local y = if tr then (e - tr.od) / 0.40 else -1
		f.Visible = y > 0 and y < 1 and (i - 1) % naZnak < 2 + moc
		if f.Visible then
			local a = 2 * pi * ((i - 1) % naZnak + los(i, 3)) / naZnak
			local r = (46 + 34 * los(i, 4) + 8 * moc) * (1 - (1 - y) ^ 2.4)
			local ix, iy = naBanerze(tr.x, ZNAKI_Y)
			f.Position = UO(ix + 1.25 * r * cos(a), iy + r * sin(a) + 50 * y * y)
			local w = 14 * (1 - y) ^ 0.7
			f.Size = UO(w, w)
		end
	end
	self:_rama(n, o, e)

	-- angielska nazwa, potem rzadkość i szansa: liczba kręci się coraz wolniej, rośnie i staje
	local na = e - o.NAZWA
	self.enT.Visible = na > 0
	if na > 0 then
		local w = 1 - (1 - min(1, na / 0.24)) ^ 3
		self.enT.Position = U2(0.5, LEWA - 46 * (1 - w), 0.5, 21)
		self.enT.TextTransparency, self.enT.UIStroke.Transparency = 1 - w, 1 - w
	end
	wskocz(self.rzO, e - o.SZANSA + 0.10)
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
			self.szT.Text = if tk >= ticki then n.napis else Wzory.napisSzansy(math.clamp(floor(N ^ (0.12 + 0.88 * x) * (0.90 + 0.10 * los(tk, 3)) + 0.5), 1, max(1, floor(N) - 1))):upper() -- mniej niż 2 to „1 IN ?”
			if tk < ticki then
				n.tkOd = e
				self:_graj("liczba", x)
			end
		end
		local zs = self.szT:FindFirstChildOfClass("UIScale") or B.nowy("UIScale", {}, self.szT)
		zs.Scale = if q5 > 0 then 1 + (0.14 + 0.055 * moc) * exp(-8 * q5) * cos(12 * q5) + 0.012 * sin(t * 4) else 0.74 + 0.20 * u
		self.szT.Position = U2(0.5, LEWA + 148, 0.5, 62 - (if q5 > 0 or not n.tkOd then 0 else 7 * exp(-22 * (e - n.tkOd)))) -- każda nowa liczba podskakuje jak na bębnie
		self.szT.TextColor3 = if q5 > 0 then B.ZLOTO:Lerp(B.BIEL, exp(-6 * q5)) else B.BIEL
		if q5 > 0 and not n.pelna then
			n.pelna = true
			self:_graj("final")
		end
	end
	wskocz(self.nowT, if n.w.nowy then e - o.NOWY else -1)
	if n.w.nowy and e > o.NOWY + 0.9 then self.nowT.Rotation = 13 + 3 * sin(t * 3.2) end
	wskocz(self.zal, e - o.GUZIKI)
	wskocz(self.ok, e - o.GUZIKI - 0.06)
	if e > o.GUZIKI + 0.05 and not self.gotowe then self.gotowe, self.k.Enabled, self.kD.Enabled = true, true, false end

	-- poświata od rzadkich
	local s4 = e - o.SIADA
	self.posw.Visible = self.poswOk and moc >= 3 and b > 0
	if self.posw.Visible then
		local sila = ({ 0, 0, 0.26, 0.46, 0.72 })[moc]
		local a = sila * (0.45 * gladko(0.1, 0.6, b) + 0.55 * gladko(-0.05, 0.12, s4)) + 0.25 * sila * (if s4 > 0 then exp(-3.5 * s4) else 0) + 0.3 * sila * (if q5 > 0 then exp(-2 * q5) else 0)
		self.poswO.Position = UO(bx, by)
		self.posw.BackgroundTransparency = 1 - min(1, a * (0.90 + 0.10 * sin(t * 3)))
		self.posw.Rotation = obr
	end
	-- fale: przy wybuchu z książki, potem spod banera; legenda ma je jeszcze raz przy pełnej liczbie
	local fx, fy, fe, fr = sx, sy, wyb, 0.8
	if s4 > 0 and moc >= 3 then fx, fy, fe, fr = bx, by, s4, 1 end
	if q5 > 0 and moc == 5 then fx, fy, fe, fr = bx, by, q5, 1.15 end
	for i, f in self.fale do
		local x = (fe - 0.12 * (i - 1)) / 0.62
		f.f.Visible = moc >= 2 * i and x > 0 and x < 1
		if f.f.Visible then
			local r = 1 - (1 - x) ^ 4
			f.f.Position, f.f.Size = UO(fx, fy), UO((240 + 900 * r) * fr, (130 + 560 * r) * fr)
			f.o.Thickness, f.o.Transparency = 2 + 16 * (1 - x), 0.15 + 0.85 * x ^ 1.6
		end
	end
	-- promienie: błysk spod książki przy wybuchu, a od epickich powoli krążą za banerem
	for i, f in self.prom do
		local w, px, py, kat
		if s4 < 0 then
			w = if wyb > 0 and i <= 2 + moc then (0.30 + 0.09 * moc) * exp(-6.5 * wyb) else 0
			px, py, kat = sx, sy, 180 / (2 + moc) * i + 25 * wyb
		else
			w = if moc >= 4 then (if moc == 5 then 0.48 else 0.24) * gladko(0, 0.5, s4) * (1 - 0.35 * gladko(4, 8, s4)) + (if q5 > 0 and moc == 5 then 0.30 * exp(-3 * q5) else 0) else 0
			px, py, kat = bx, by, 180 / PROMIENI * i + 9 * s4
		end
		f.Visible = w > 0.02
		if f.Visible then f.Position, f.Rotation, f.BackgroundTransparency = UO(px, py), kat, 1 - min(1, w) end
	end
	-- konfetti od epickich; u legendy pierwsza część leci od razu, reszta to deszcz złota po drugim wybuchu
	local ileK = if moc == 5 then 12 elseif moc == 4 then 18 else 0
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
				f.Rotation, f.BackgroundTransparency = 24 * sin(x * 7 + i), 0.06
			end
			continue
		end
		local z2 = 1.15 + 0.7 * los(i, 3)
		local x = ((if moc == 4 then q5 else s4) - 0.05 * los(i, 4)) / z2
		f.Visible = x > 0 and x < 1
		if f.Visible then
			local bok = if i % 2 == 0 then 1 else -1
			local tt = x * z2
			local v = 380 + 460 * los(i, 5)
			f.Position = UO(bx + bok * (150 + 230 * los(i, 6)) + bok * v * (1 - exp(-2.6 * tt)) / 2.6 + 14 * sin(tt * 9 + i), by - (150 + 330 * los(i, 7)) * (1 - exp(-3 * tt)) / 3 * 1.6 + 170 * tt * tt)
			f.Rotation = i * 47 + 260 * bok * tt
			f.BackgroundTransparency = x ^ 3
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
	for _, f in self.brzegi do f.BackgroundTransparency = 1 - 0.72 * cien end
	if self.byla < sc.kartka then -- kartka ruszyła
		self.byla = sc.kartka
		if not self.wyj and wyb < 0 and self.dzwiek then self.dzwiek("kartka", sc:nrKartki(self.byla), self.byla) end
	end
	if o and self.nt and not self.wyj then
		if e >= o.STAJE and not self.nt.stoi then
			self.nt.stoi = true
			self:_graj("staje")
		end
		if wyb >= 0 and not self.nt.huk then
			self.nt.huk = true
			self:_graj("wybuch")
			for _, z in self.zarE do z.f.Visible = false end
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
