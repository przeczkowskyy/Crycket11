--!native
--!optimize 2
-- Aura mocy wokół kotka, cała z klocków: pierścień pod łapami, schodkowe wstęgi i kostki lecące w górę. Rośnie z ładunkiem, a na każdym poziomie (1, 2, 3) zmienia barwę i wybucha.
-- Wszystko jest funkcją czasu. Kostki nie są przezroczyste: pojawiają się i znikają samą wielkością.
local L = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, min, max, exp, abs = math.sin, math.cos, math.pi, math.min, math.max, math.exp, math.abs
local TAU, BIEL = 2 * pi, Color3.new(1, 1, 1)
local gladko, los, wyjscie = L.gladko, L.los, L.wyjscie
local A = {}
A.__index = A
local KRAG, WSTEGI, OGNIWA, LECI, ODLAMKI, FALA = 24, 3, 10, 14, 14, 22 -- ile klocków ma co: 104 razem
local SCHOWANA = CF(0, 3000, 0)

function A.nowa(rodzic)
	local dom = Instance.new("Folder")
	dom.Name = "Aura"
	local s = setmetatable({ dom = dom, cz = {}, cf = {}, miara = {}, ton = {}, wyb = -9, sila = 0, kolor = nil }, A)
	local function ton(i) -- 0 pełna barwa, 1 jasna, 2 ciemniejsza
		if i <= KRAG then return i % 2 end
		i -= KRAG
		if i <= WSTEGI * OGNIWA then return if math.ceil(i / OGNIWA) == 2 then 1 else i % 2 * 2 end
		return i % 2
	end
	for i = 1, KRAG + WSTEGI * OGNIWA + LECI + ODLAMKI + FALA do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Material = "Kostka", true, false, false, false, false, Enum.Material.SmoothPlastic
		p.Size, p.CFrame, p.Parent = Vector3.one, SCHOWANA, dom
		s.cz[i], s.cf[i], s.miara[i], s.ton[i] = p, SCHOWANA, Vector3.one, ton(i)
	end
	dom.Parent = rodzic
	return s
end
function A:_barwa(k)
	if k == self.kolor then return end
	self.kolor = k
	local tony = { [0] = k, k:Lerp(BIEL, 0.45), Color3.new(0.9 * k.R, 0.78 * k.G, 0.84 * k.B) }
	for i, p in self.cz do p.Color = tony[self.ton[i]] end
end
function A:wybuch(t) self.wyb = t end
function A:schowaj()
	if self.sila == 0 then return end
	self.sila = 0
	for i in self.cf do self.cf[i] = SCHOWANA end
	workspace:BulkMoveTo(self.cz, self.cf, Enum.BulkMoveMode.FireCFrameChanged)
end
-- G: miejsce kotka (stopy, bez obrotu), moc 0–1, poziom 0–3, widac 0–1 (z piłką pełna, bez piłki przygasa)
function A:ustaw(t, G, moc, poziom, kolor, widac)
	self:_barwa(kolor)
	local e = t - self.wyb
	local buch = if e >= 0 then exp(-3.2 * e) else 0
	local sila = widac * gladko(0.0, 0.10, moc) * (0.45 + 0.18 * poziom)
	if sila < 0.01 and buch < 0.02 then return self:schowaj() end
	self.sila = 1
	local nr = 0
	local function klocek(p, x, y, z, obrot) -- następny klocek: środek, wymiary, obrót wokół pionu
		nr += 1
		if min(x, y, z) < 0.04 then
			self.cf[nr] = SCHOWANA
			return
		end
		local m = V3(x, y, z)
		if (m - self.miara[nr]).Magnitude > 0.02 then self.miara[nr], self.cz[nr].Size = m, m end
		self.cf[nr] = CF(p) * KAT(0, obrot, 0)
	end
	local function kostka(p, bok, obrot) klocek(p, bok, bok, bok, obrot) end
	local r0 = 1.9 + 0.35 * poziom + 0.5 * moc
	-- pierścień na trawie: pierwszy znak, że szczęście rośnie
	for i = 1, KRAG do
		local f = i / KRAG * TAU + t * (0.9 + 0.3 * poziom)
		local r = 1.15 * r0 * (1 + 0.35 * buch)
		local x = min(1, 0.7 * widac * min(1, moc * 8) + sila)
		local y = (0.16 + 0.07 * poziom) * x * (if i % 2 == 0 then 1 else 2.5) -- co drugi wyższy, jak wypustki
		klocek(G + V3(cos(f) * r, y / 2 + 0.02, sin(f) * r), 0.36 * x, y, TAU * r / KRAG * 0.6, -f) -- z przerwami: stykające się klocki wyglądały jak gładka rura
	end
	-- wstęgi ze schodków owijają się wokół kotka od ziemi w górę; na wyższym poziomie jest ich więcej, są szybsze i wyższe
	local wys = 2.6 + 0.9 * poziom + 1.4 * buch
	for w = 1, WSTEGI do
		local f0 = w / WSTEGI * TAU + t * (2.2 + 0.6 * poziom)
		local czynna = if w <= poziom or buch > 0.1 then min(1, sila + buch) else 0
		for i = 1, OGNIWA do
			local u = (i - 0.5) / OGNIWA
			local f = f0 + u * 2.7
			local r = r0 * (1.0 - 0.28 * u) * (1 + 0.5 * buch)
			local x = czynna * sin(pi * u) ^ 0.6
			klocek(G + V3(cos(f) * r, 0.3 + u * wys, sin(f) * r), 0.28 * x, wys / OGNIWA * 1.15 * x, r * 2.7 / OGNIWA * 1.05 * min(1, x * 3), -f)
		end
	end
	-- kostki lecą w górę spod łap; każda ma własny tor i tempo
	for i = 1, LECI do
		local q = t / (0.9 + 0.7 * los(i, 1)) + los(i, 2)
		local obieg, u = math.floor(q), q % 1
		local f = TAU * (i / LECI + 0.13 * los(obieg + i, 3)) + 0.8 * u
		local r = r0 * (0.75 + 0.45 * los(obieg + i, 4))
		local h = (1.6 + 2.2 * los(obieg + i, 5)) * (0.7 + 0.3 * poziom)
		local bok = (0.16 + 0.26 * los(i, 6)) * min(1, sila * 1.6) * sin(pi * min(1, 1.15 * u + 0.05)) * (if i <= 6 + 4 * poziom then 1 else 0)
		kostka(G + V3(cos(f) * r, 0.1 + h * u, sin(f) * r), bok, f)
	end
	-- wybuch przy nowym poziomie: odłamki i pierścień kostek, który rozjeżdża się po trawie
	for i = 1, ODLAMKI do
		local d = (e - 0.03 * los(i, 21)) / 0.6
		if d < 0 or d > 1 then
			kostka(G, 0, 0)
		else
			local f = i / ODLAMKI * TAU + 0.3 * los(i, 22)
			local a, b = 0.8 + 0.4 * los(i, 23), 0.35 + 0.8 * los(i, 24)
			kostka(G + V3(0, 1.8, 0) + V3(cos(f) * a, b, sin(f) * a) * (0.8 + 4.6 * wyjscie(d, 3)), 0.46 * (1 - d) ^ 0.7, f + 3 * d)
		end
	end
	local x = max(0, e) / 0.7
	local r = 1.6 + 4.6 * wyjscie(min(1, x), 4)
	for i = 1, FALA do
		local f = i / FALA * TAU
		local b = if e >= 0 and x < 1 then (if i % 2 == 0 then 0.62 else 0.42) * (1 - x) ^ 0.6 else 0
		kostka(G + V3(cos(f) * r, b / 2 + 0.02 + 0.5 * sin(pi * min(1, x * 1.6)), sin(f) * r), b, -f)
	end
	workspace:BulkMoveTo(self.cz, self.cf, Enum.BulkMoveMode.FireCFrameChanged)
end
return A
