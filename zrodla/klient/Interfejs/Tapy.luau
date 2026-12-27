-- „TAP TAP TAP!!!”: bramkarz jest silniejszy tylko o trochę, więc gracz może przepchnąć go stukaniem. Tu jest liczenie stuknięć, zegar okna, pasek i iskry pod palcem.
-- Wielkie słowa z klocków rysuje scena (Pojedynek/Wspolne/Starcie.luau), tempo sceny, dźwięk i serwer spina init.client. Liczby: Katalog.STRZAL.tap.
--   s:start(potrzeba, okno) → s:klatka(dt) co klatkę → s:stop()
--   s.faza: "tap" (okno otwarte), "moc" (dobite), "slabo" (czas minął), nil (nic się nie dzieje); s.t: sekundy od początku fazy; s.u: ile okna minęło (0–1)
--   s.ile: stuknięcia; s.postep: 0–1; s.stuk: sekundy od ostatniego; s.naStuk(postep), s.naMoc(), s.naSlabo() podpina init.client
-- Stuknięciem jest każdy palec osobno, mysz, spacja, E oraz A i X na padzie, w dowolnym miejscu ekranu.
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local sin, cos, pi, min, max, exp = math.sin, math.cos, math.pi, math.min, math.max, math.exp
local K = Enum.KeyCode
local T = {}
T.__index = T
local SZER = 336 -- pasek postępu w jednostkach (na najmniejszym telefonie mieści się między planszami)
local ZEGAR = 12 -- klocków zegara: co chwilę gaśnie jeden
local ISKIER, NARAZ, ZYJE = 40, 5, 0.38 -- iskry w puli, ile z jednego stuknięcia, jak długo lecą
local BARWY = { RGB(255, 252, 226), RGB(255, 214, 74), RGB(255, 150, 60) }

function T.nowe(gui, swiat)
	local s = setmetatable({ gui = gui, swiat = swiat, faza = nil, t = 0, u = 0, ile = 0, postep = 0, stuk = 9, potrzeba = 1, okno = 1, zegar = 0, iskry = {}, nr = 0 }, T)
	local o = B.ramka(gui, { Name = "Tapy", AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -14), Size = UO(SZER, 92), Visible = false, ZIndex = 7 })
	s.o, s.sk = o, B.nowy("UIScale", {}, o)
	s.pasek = B.pasek(o, { Name = "Pasek", Szer = SZER, Barwa = "Z", Position = U2(0.5, 0, 0, 30), ZIndex = 2 })
	s.lapka = B.obraz(o, "lapka_m", { Name = "Lapka", ZIndex = 5 })
	s.lapkaS = B.nowy("UIScale", {}, s.lapka)
	s.klocki = {} -- zegar pod paskiem: rząd klocków, które gasną od prawej
	local krok = (SZER - 32) / ZEGAR
	for i = 1, ZEGAR do
		local tlo = B.ramka(o, { Name = "Zegar" .. i, Position = UO(16 + krok * (i - 1), 58), Size = UO(krok - 4, 12), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
		s.klocki[i] = B.ramka(tlo, { Position = UO(2, 2), Size = U2(1, -4, 1, -4), BackgroundTransparency = 0, BackgroundColor3 = B.BIEL })
	end
	s.rada = B.napis(o, { Name = "Rada", Text = "", Px = 3, Szer = SZER, Position = U2(0.5, 0, 0, 82) }) -- klawisz; na dotyku pusto
	for i = 1, ISKIER do
		s.iskry[i] = { n = B.ramka(swiat, { Name = "Iskra", AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = BARWY[i % #BARWY + 1], Visible = false, ZIndex = 9 }), od = nil }
	end
	s.kon = B.kontekst("Tapy", 2600)
	B.akcja(s.kon, "Stuk", { K.Space, K.E, K.ButtonA, K.ButtonX }):Connect(function() s:stuknij() end)
	-- palce i mysz wprost z wejścia: liczy się każdy palec z osobna, także na miejscu przycisków (w oknie stukania żadnego nie widać)
	UserInputService.InputBegan:Connect(function(w)
		if w.UserInputType == Enum.UserInputType.Touch or w.UserInputType == Enum.UserInputType.MouseButton1 then s:stuknij(w.Position) end
	end)
	return s
end

---------------------------------------------------------------- przebieg
function T:_faza(nowa)
	self.faza, self.t = nowa, 0
	self.kon.Enabled = nowa ~= nil -- także po oknie: spacja i A z rozpędu nie trafiają w nic innego
end
function T:start(potrzeba, okno)
	self.potrzeba, self.okno, self.zegar = max(1, potrzeba), max(0.1, okno), 0
	self.ile, self.postep, self.u, self.stuk = 0, 0, 0, 9
	self:_faza("tap")
	local p = UserInputService.PreferredInput
	self.rada.Text = if p == Enum.PreferredInput.Touch then "" elseif p == Enum.PreferredInput.Gamepad then "PRESS A!" else "CLICK OR SPACE!"
	local e = self.gui.AbsoluteSize
	self.o.Position = U2(0.5, -0.115 * e.Y / self:_skala(), 1, -14) -- krawędzie plansz są skośne: u dołu przerwa między nimi leży w lewo od środka
	self.o.Visible = true
	self:_rysuj()
end
function T:stop()
	self:_faza(nil)
	self.o.Visible = false
	for _, x in self.iskry do x.od, x.n.Visible = nil, false end
end
function T:stuknij(p) -- p: miejsce na ekranie (palec, mysz) albo nil (klawisz)
	if not self.faza then return end
	if p then self:_iskry(p.X, p.Y) end -- iskry lecą także po oknie: palec, który jeszcze stuka, dalej coś robi
	if self.faza ~= "tap" then return end
	-- tyle samo, ile uzna serwer: dwie ręce na wielu palcach nie przeskoczą uczciwego wyniku
	if self.ile + 1 > (self.zegar + 0.25) * Katalog.STRZAL.tap.naSekunde then return end
	self.ile += 1
	self.postep, self.stuk = min(1, self.ile / self.potrzeba), 0
	if not p then
		local e = self.swiat.AbsoluteSize
		self:_iskry(e.X * 0.12, e.Y * 0.6, true)
	end
	if self.naStuk then self.naStuk(self.postep) end
	if self.ile >= self.potrzeba then
		self:_faza("moc")
		if self.naMoc then self.naMoc() end
	end
end
function T:_iskry(x, y, warstwa) -- pięć kostek rozlatuje się spod palca; warstwa: punkt już w układzie warstwy świata
	local rog = if warstwa then V2(0, 0) else self.swiat.AbsolutePosition
	for i = 1, NARAZ do
		self.nr = self.nr % ISKIER + 1
		local k = self.iskry[self.nr]
		k.od, k.x, k.y = 0, x - rog.X, y - rog.Y
		local kat = (i + 0.6 * math.random()) / NARAZ * 2 * pi
		local v = 90 + 70 * math.random()
		k.vx, k.vy, k.bok = cos(kat) * v, sin(kat) * v - 50, 7 + 6 * math.random()
	end
end
function T:klatka(dt)
	for _, k in self.iskry do
		if k.od then
			k.od += dt
			local x = k.od / ZYJE
			k.n.Visible = x < 1
			if x >= 1 then
				k.od = nil
			else
				local bok, d = k.bok * (1 - x * x) * self:_skala(), k.od * self:_skala()
				k.n.Position, k.n.Size = UO(k.x + k.vx * d, k.y + k.vy * d + 260 * d * k.od), UO(bok, bok)
			end
		end
	end
	if not self.faza then return end
	self.t += dt
	self.stuk += dt
	if self.faza == "tap" then
		self.zegar += dt
		self.u = min(1, self.zegar / self.okno)
		if self.u >= 1 then
			self:_faza("slabo")
			if self.naSlabo then self.naSlabo() end
		end
	end
	self:_rysuj()
end
function T:_skala() return if self.skala then self.skala() else 1 end

---------------------------------------------------------------- rysunek
function T:_rysuj()
	local puls = exp(-11 * self.stuk)
	self.pasek.ustaw(self.postep)
	local wej = min(1, if self.faza == "tap" then self.zegar / 0.16 else 1)
	local znika = if self.faza == "tap" then 1 else 1 - math.clamp((self.t - 0.45) / 0.2, 0, 1)
	self.sk.Scale = max(0.01, (0.6 + 0.4 * wej) * (1 + 0.05 * puls + (if self.faza == "moc" then 0.10 * exp(-6 * self.t) else 0)) * znika)
	self.o.Visible = znika > 0
	-- łapka stuka w koniec paska i pokazuje, co robić
	local takt = max(0, sin(self.zegar * 2 * pi * 4))
	self.lapka.Position = UO(16 + (SZER - 32) * self.postep, 30 - 8 * takt)
	self.lapkaS.Scale = 1.15 + 0.25 * puls
	local zostalo = if self.faza == "moc" then 0 else 1 - self.u
	for i, k in self.klocki do
		local jest = i <= math.ceil(zostalo * ZEGAR - 1e-6)
		k.BackgroundTransparency = if jest then 0 else 1
		k.BackgroundColor3 = if zostalo < 0.34 then B.CZERWIEN else B.BIEL
	end
end
return T
