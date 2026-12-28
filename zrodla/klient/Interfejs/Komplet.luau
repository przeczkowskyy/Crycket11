-- Komplet krainy: gracz odkrył jej ostatniego zwierzaka, więc zagroda zarabia odtąd na stałe o Katalog.KOMPLET% więcej. Bez tego pokazu nikt by nie wiedział, że taka premia jest.
-- Trwa ok. 4 sekundy, niczego nie blokuje i nie ma tła: kafelki wskakują jeden po drugim i dostają ptaszki, potem „ALL PETS FOUND!”, wielkie „+5% PAWS”, kostki i monety, które lecą do zarobku.
--   k = Komplet.nowy(gui, hud, dzwiek(i, ile));  k:dodaj(kraina z Index.luau, ile procent razem);  k:klatka(dt, widac, wolno)
--   widac: gracz patrzy na plac albo boisko, bez okna; wolno: do tego środek ekranu jest pusty. Zasłonięty na początku pokaz zagra jeszcze raz od nowa.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local UO, US, U2, V2 = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new
local min, max, floor, clamp, sin, cos, pi = math.min, math.max, math.floor, math.clamp, math.sin, math.cos, math.pi
local T = {}
T.__index = T
local KAF = 104 -- odstęp kafelków
local GORA, NIZEJ = 84, 160 -- skąd zaczyna się pokaz: pod paskiem szczęścia, a na tablecie pod przyciskami z górnego rzędu
local WYSOKI = 520 -- niższy ekran dotykowy (telefon) nie ma na placu miejsca między przyciskami a paskiem poziomu: pokaz czeka tam na boisko
local OD, CO = 0.25, 0.17 -- kiedy wskakuje pierwszy kafelek i co ile następne
local NAPIS, KWOTA, NAZAWSZE, RAZEM = 0.30, 0.62, 0.95, 2.0 -- sekundy od ostatniego kafelka: „ALL PETS FOUND!”, „+5% PAWS”, „FOREVER!”, „TOTAL +15%”
local KONIEC, ZNIKA = 3.4, 0.2 -- ile jeszcze widać po ostatnim kafelku, zwijanie
local KOSTEK, MONET, LOT = 14, 8, 0.55
local CISZA = 0.35 -- tyle sekund środek ekranu ma być pusty, zanim pokaz ruszy

local function wpada(e, ile) -- 0 → 1 z małym odbiciem
	local x = clamp(e / (ile or 0.3), 0, 1) - 1
	return 1 + 2.7 * x ^ 3 + 1.7 * x ^ 2
end

function T.nowy(gui, hud, dzwiek)
	return setmetatable({ gui = gui, hud = hud, dzwiek = dzwiek or function() end, czeka = {}, cisza = 0 }, T)
end
function T:dodaj(kraina, razem)
	table.insert(self.czeka, { kraina = kraina, razem = razem })
end

---------------------------------------------------------------- budowa i miejsce
function T:_napis(nazwa, barwa, z)
	local n = B.napis(self.o, { Name = nazwa, Text = "", Px = 4, TextColor3 = barwa, ZIndex = z or 3 })
	return { n = n, sk = B.nowy("UIScale", {}, n) }
end
local function daj(x, tekst, px, y, barwa)
	x.n.Text, x.n.Position = tekst, U2(0.5, 0, 0, y)
	if barwa then x.n.TextColor3 = barwa end
	B.pismo(x.n, px)
end
function T:_wysoki() return self.gui.AbsoluteSize.Y * self.hud.miejsce / max(1, self.gui.AbsoluteSize.X) >= WYSOKI end
function T:_start(x)
	local hud, ile = self.hud, #x.kraina.pety
	self.teraz, self.e, self.ilu, self.znalezione, self.kwota = x, 0, 0, false, false
	-- na telefonie środek jest wąski: kafelki maleją, a napisy nie schodzą poniżej 3 jednostek na piksel litery
	local wolne = hud.miejsce - (if hud.dotyk then 670 else 500)
	local nizej = hud.dotyk and self:_wysoki() -- na tablecie w górnym rzędzie stoi też SHOP, na placu i na boisku
	if nizej then wolne = hud.miejsce - 500 end
	local r = min(1, wolne / (KAF * ile))
	local function px(tekst, naj) return clamp(floor(wolne / (B.szer(tekst, 1) + 4)), 3, naj) end
	self.gora = if nizej then NIZEJ else GORA
	self.o = B.ramka(self.gui, { Name = "Komplet", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, self.gora), Size = UO(wolne, 100), ZIndex = 5 })
	self.sk = B.nowy("UIScale", {}, self.o)
	self.premia = "+" .. Katalog.KOMPLET .. "% PAWS"
	self.pxG, self.yG = min(px(x.kraina.nazwa, 5), px("ALL PETS FOUND!", 5)), 20
	self.yK = 42 + 48 * r
	self.pxP, self.yP = px(self.premia, 7), self.yK + 48 * r + 32
	self.yD = self.yP + 38
	self.gorny, self.duzy, self.dolny = self:_napis("Gorny", B.BIEL), self:_napis("Premia", B.ZIELEN, 4), self:_napis("Dolny", B.BIEL)
	daj(self.gorny, x.kraina.nazwa, self.pxG, self.yG)
	daj(self.duzy, self.premia, self.pxP, self.yP)
	daj(self.dolny, "FOREVER!", 4, self.yD)
	self.duzy.sk.Scale, self.dolny.sk.Scale = 0, 0
	-- kafelki: każdy ma własną skalę, a rząd wspólną
	local rzad = B.ramka(self.o, { Name = "Rzad", AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, 0, 0, self.yK), Size = UO(KAF * ile, 96), ZIndex = 2 })
	B.nowy("UIScale", { Scale = r }, rzad)
	self.kafle = {}
	for i, p in x.kraina.pety do
		local k = { o = B.ramka(rzad, { Name = "Zwierzak" .. i, Position = UO(KAF * (i - 0.5), 48), ZIndex = i }) } -- pole bez rozmiaru: rośnie od środka kafelka
		k.sk = B.nowy("UIScale", { Scale = 0 }, k.o)
		Kafle.kafel(k.o, { ikona = p.id, rz = p.rzadkosc }, 0, 0)
		k.pt = B.ramka(k.o, { Name = "Ptaszek", Position = UO(36, -30), ZIndex = 6 })
		B.obraz(k.pt, "ptaszek_m", { Position = UO(0, 0) })
		k.ptS = B.nowy("UIScale", { Scale = 0 }, k.pt)
		self.kafle[i] = k
	end
	-- kostki spod wielkiego napisu i monety: te lecą w układzie całego ekranu, bo ich cel to zarobek w lewym górnym rogu
	self.kostki = {}
	for i = 1, KOSTEK do
		self.kostki[i] = B.obraz(self.o, "kostkaM", { Name = "Kostka" .. i, ImageColor3 = if i % 2 == 0 then B.ZIELEN else B.ZLOTO, Visible = false })
	end
	self.lot = B.ramka(self.gui, { Name = "KompletMonety", Size = US(1, 1), ZIndex = 6 })
	self.monety = {}
	for i = 1, MONET do self.monety[i] = { n = B.obraz(self.lot, "moneta_m", { Name = "Moneta" .. i, Visible = false }) } end
	self.ost = OD + CO * (ile - 1) + 0.3 -- ostatni kafelek już siedzi
	self.dol = self.gora + self.yD + 20
	hud.nizej = self.dol -- duży napis z gry („MAX LUCK!”) staje na ten czas pod pokazem
end
function T:_koniec()
	self.o:Destroy()
	self.lot:Destroy()
	self.teraz, self.o, self.lot, self.kafle, self.kostki, self.monety, self.dol = nil, nil, nil, nil, nil, nil, nil
	self.hud.nizej, self.cisza = nil, 0
end

---------------------------------------------------------------- jedna klatka
function T:klatka(dt, widac, wolno)
	local x = self.teraz
	if not x then
		if not self.czeka[1] then return end
		self.cisza = if widac and wolno and (self.hud.gdzie == "boisko" or not self.hud.dotyk or self:_wysoki()) then self.cisza + dt else 0
		if self.cisza < CISZA then return end
		self:_start(table.remove(self.czeka, 1))
		x = self.teraz
	elseif not widac then
		if not self.kwota then table.insert(self.czeka, 1, x) end -- gracz nie zobaczył jeszcze, co dostał
		return self:_koniec()
	end
	self.e += dt
	local e, ile, po = self.e, #self.kafle, self.e - self.ost
	if po >= KONIEC + ZNIKA then return self:_koniec() end
	self.gorny.sk.Scale = wpada(if po < NAPIS then e else po - NAPIS + 0.12)
	for i, k in self.kafle do
		local od = e - OD - CO * (i - 1)
		k.sk.Scale = if od <= 0 then 0 else wpada(od, 0.26)
		k.ptS.Scale = if od <= 0.14 then 0 else wpada(od - 0.14, 0.22)
		if od > 0 and i > self.ilu then
			self.ilu = i
			self.dzwiek(i, ile)
		end
	end
	if po >= NAPIS and not self.znalezione then
		self.znalezione = true
		daj(self.gorny, "ALL PETS FOUND!", self.pxG, self.yG, B.ZLOTO)
	end
	if po >= KWOTA and not self.kwota then
		self.kwota = true
		self.dzwiek(ile + 1, ile)
	end
	self.duzy.sk.Scale = if po < KWOTA then 0 else wpada(po - KWOTA, 0.34) * (1 + 0.05 * sin(7 * max(0, po - KWOTA - 0.34)) * max(0, 1 - (po - KWOTA) / 2))
	local suma = po >= RAZEM and x.razem > Katalog.KOMPLET
	if suma and self.dolny.n.TextColor3 ~= B.ZLOTO then daj(self.dolny, "TOTAL +" .. x.razem .. "%", 4, self.yD, B.ZLOTO) end
	self.dolny.sk.Scale = if po < NAZAWSZE then 0 else wpada(po - (if suma then RAZEM - 0.1 else NAZAWSZE))
	-- kostki rozlatują się po kwadracie
	local f = (po - KWOTA) / 0.6
	for i, n in self.kostki do
		n.Visible = f > 0 and f < 1
		if n.Visible then
			local a = 2 * pi * (i + 0.5) / KOSTEK
			local kx, ky = cos(a), sin(a)
			local d = (60 + 130 * (1 - (1 - f) ^ 2)) / max(math.abs(kx), math.abs(ky))
			n.Position, n.ImageTransparency = U2(0.5, kx * d, 0, self.yP + 0.42 * ky * d), f ^ 3
		end
	end
	-- monety po łuku do zarobku na sekundę: to on właśnie urósł
	local cel = self.hud.monetyO.Position
	for i, m in self.monety do
		local u = (po - NAZAWSZE - 0.07 * (i - 1)) / LOT
		m.n.Visible = u > 0 and u < 1
		if m.n.Visible then
			local a = u ^ 1.6
			local x0, y0 = self.hud.miejsce / 2 + 26 * (i - (MONET + 1) / 2), self.gora + self.yP
			local x1, y1 = cel.X.Offset + 96, cel.Y.Offset + 45
			m.n.Position = UO(x0 + (x1 - x0) * a, y0 + (y1 - y0) * a - 60 * sin(pi * a))
		elseif u >= 1 and not m.jest then
			m.jest = true
			B.podskok(self.hud.dochodT, 1.25)
		end
	end
	self.sk.Scale = if po < KONIEC then 1 else 1 - (po - KONIEC) / ZNIKA
end
return T
