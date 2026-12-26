--!native
-- Strzelec Typhoon Drill: rudy kot gracza jako mistrz wiatru (DaneKota.luau: modele/skille/wir_kot.py): morska opaska ze spiralą, biało-morskie kimono, szarfa na plecach.
-- Zbiera wiatr w łapach, rozrzuca je i wokół niego rośnie trąba. Potem robi piruet w jej środku, trąba zaciska się, a kopnięcie z rozbiegu kładzie ją na płask i zmienia w wiertło.
-- Po golu obraca się razem z tajfunem i unosi pięść. Po obronie kręci mu się w głowie, opaska zsuwa się na oczy, kotek poprawia ją i kłania się bramkarzowi.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local Czas = require(script.Parent.Czas)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.24, -4.62, 0.98, 38, 16, -8, 60, -14, 96, 60, -14, 96, 0, -8 }, -- zbiera wiatr w łapach
	{ 0.42, -4.62, 0.86, 34, 24, -14, 66, -20, 104, 66, -20, 104, 0, -12 },
	{ 0.56, -4.60, 1.18, 30, -12, 0, 30, 104, 0, 30, 104, 0, 0, 12 }, -- i rozrzuca je na boki: rusza trąba
	{ 0.76, -4.60, 1.16, 28, -14, 0, 26, 108, 6, 26, 108, 6, 0, 14 },
	{ 1.06, -4.61, 1.08, 24, 2, -10, 60, 80, 30, 10, 90, 30, 0, 4 }, -- łapy krążą razem z wiatrem
	{ 1.34, -4.62, 1.12, 22, -4, 10, 100, 60, 20, 20, 88, 30, 0, 10 },
	{ 1.62, -4.62, 0.94, 20, 14, -34, 40, 30, 90, -40, 60, 40, 0, 2 }, -- skręca się przed piruetem
	{ 1.78, -4.60, 1.12, 18, -2, 14, 84, 74, 10, 84, 74, 10, 0, 4 },
	{ 2.00, -4.58, 1.20, 16, -6, 6, 150, 20, 20, 150, 20, 20, 0, 12 }, -- piruet z łapami w górze
	{ 2.22, -4.56, 1.12, 14, 0, 0, 90, 70, 10, 90, 70, 10, 0, 8 },
	{ 2.46, -4.02, 1.02, 14, 24, 14, -56, 30, 60, 56, 20, 70, 0, 14 }, -- rozbieg
	{ 2.72, -3.06, 1.04, 24, 12, -24, 52, 26, 60, -60, 40, 30, 4, 10 },
	{ 3.00, -2.50, 1.24, 34, -16, 14, -46, 84, 8, 66, 80, 10, -4, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 36, -22, 16, -34, 92, 8, 72, 90, 8, -8, 4 },
	{ 3.36, -2.02, 1.30, 36, -4, 6, 10, 70, 20, 30, 70, 20, -4, 6 },
	{ 3.66, -1.86, 0.84, 36, 18, 0, 20, 60, 30, 20, 60, 30, -4, 10 }, -- ląduje
	{ 3.96, -1.85, 1.06, 38, 2, -10, 88, 40, 10, 20, 60, 30, -8, 6 },
	{ 4.20, -1.85, 1.09, 38, -8, 0, 120, 40, 20, 120, 40, 20, -6, 10 }, -- w siłowaniu pcha wiatr obiema łapami
	{ 4.48, -1.85, 1.02, 38, 12, 0, 92, 14, 60, 92, 14, 60, -6, 10 },
	{ 4.56, -1.85, 0.94, 36, 18, 0, 60, 14, 80, 60, 14, 80, -4, 6 },
	{ 4.72, -1.85, 1.16, 36, -10, 0, 150, 30, 6, 150, 30, 6, -4, 14 },
	{ 5.02, -1.85, 0.92, 38, 14, -30, 40, 30, 90, -30, 60, 40, 0, 4 }, -- gol: skręt …
	{ 5.20, -1.85, 1.16, 38, -4, 10, 90, 78, 6, 90, 78, 6, 0, 8 }, -- … i piruet razem z tajfunem
	{ 5.56, -1.85, 1.20, 38, -8, 0, 158, 20, 8, 60, 80, 10, 0, 14 },
	{ 5.72, -1.85, 0.90, 38, 12, 0, 150, 10, 40, -30, 40, 50, 0, 6 },
	{ 5.90, -1.85, 1.20, 38, -14, -8, 176, 8, 0, -24, 46, 60, 0, 18 }, -- pięść w górę równo z rozbłyskiem tajfunu
	{ 6.50, -1.85, 1.16, 42, -10, -6, 172, 10, 6, 12, 50, 92, -6, 14 },
	{ 7.20, -1.85, 1.14, 43, -8, -6, 168, 12, 10, 12, 50, 92, -8, 12 },
	{ 7.40, -1.85, 1.10, 44, 0, 0, 70, 50, 20, 14, 44, 70, 0, 4 },
	{ 7.60, -1.85, 1.04, 44, 6, 0, 30, 40, 30, 20, 40, 40, 0, 4 },
	{ 8.06, -3.40, 0.96, 42, 13, -8, 18, 40, 30, -22, 40, 30, 4, 0 },
	{ 8.44, -4.60, 1.03, 44, 5, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.14, 46, -6, 4, 14, 44, 70, 14, 44, 70, 6, 8 }, -- piłka u nóg, łapy na biodrach
	{ 9.02, -4.60, 1.12, 45, -2, 1, 12, 40, 60, 12, 40, 60, 6, 4 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 2.10, -4.42, 0.29, 20 }, { 2.26, -4.10, 0.52, 10 }, { 2.42, -3.50, 0.29, 4 }, { 2.58, -3.42, 0.29, 0 }, { 2.70, -2.90, 0.56, 0 }, { 2.80, -2.60, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.54, 0 },
	{ 3.36, -2.24, 0.52, 0 }, { 3.60, -2.16, 0.29, 0 }, { 7.60, -2.16, 0.29, 0 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.30, -4.86, 0.29, 40 }, { 0.44, -4.74, 0.44, 24 }, { 0.58, -4.62, 0.29, 14 }, { 1.90, -4.62, 0.29, 14 }, { 2.30, -4.62, 0.29, 14 }, { 2.44, -4.40, 0.70, 20 }, { 2.56, -3.90, 0.86, 8 }, { 2.70, -3.92, 0.94, 4 }, { 2.82, -3.50, 0.88, 4 }, -- z rozmachem do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.50, 1.44, 0 }, { 3.48, -1.56, 0.70, 4 }, { 3.64, -1.54, 0.29, 10 },
	{ 7.60, -1.54, 0.29, 20 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
local OBROT = { { 0, 0 }, { 1.62, -26 }, { 1.74, 30 }, { 2.02, 420 }, { 2.36, 712 }, { 2.44, 720 }, { 9.4, 720 } }
if Czas.GOL then -- piruet razem z tajfunem
	table.remove(OBROT)
	for _, w in { { 5.02, 700 }, { 5.16, 760 }, { 5.40, 1140 }, { 5.68, 1432 }, { 5.76, 1440 }, { 9.4, 1440 } } do table.insert(OBROT, w) end
else -- obrona: wiatr nim zakręcił, opaska zsuwa się na oczy; poprawia ją i kłania się
	table.remove(OBROT)
	for _, w in { { 4.52, 720 }, { 4.80, 900 }, { 5.20, 1050 }, { 5.60, 1080 }, { 9.4, 1080 } } do table.insert(OBROT, w) end
	while CIALO[#CIALO][1] > 4.49 do table.remove(CIALO) end
	for _, w in {
		{ 4.70, -1.85, 1.08, 38, 4, -10, 60, 84, 14, 60, 84, 14, 0, 4 }, -- odrzut obraca go w miejscu
		{ 5.00, -1.85, 1.04, 38, -10, 8, 40, 88, 20, 20, 96, 10, -14, 10 },
		{ 5.26, -1.85, 0.98, 38, 12, -8, 20, 80, 30, 50, 78, 20, 14, -8 }, -- chwieje się
		{ 5.52, -1.85, 0.96, 40, -6, 6, 36, 60, 20, 10, 70, 20, -12, 10 },
		{ 5.80, -1.85, 0.94, 40, 14, 0, 4, 16, 10, 4, 16, 10, 8, -16 },
		{ 6.06, -1.85, 1.06, 41, 2, -4, 150, 14, 62, 10, 30, 40, 0, -2 }, -- poprawia opaskę
		{ 6.32, -1.85, 1.14, 42, -4, 0, 66, -8, 84, 66, -8, 84, 0, 6 }, -- składa łapy …
		{ 6.62, -1.85, 1.04, 42, 34, 0, 62, -10, 88, 62, -10, 88, 0, -16 }, -- … i kłania się
		{ 6.96, -1.85, 1.04, 42, 34, 0, 62, -10, 88, 62, -10, 88, 0, -16 },
		{ 7.30, -1.85, 1.13, 43, -4, 0, 40, 10, 70, 40, 10, 70, 0, 6 },
		{ 7.64, -1.85, 1.06, 44, 4, 0, 10, 26, 40, 10, 26, 40, 0, 0 },
		{ 8.06, -3.10, 0.98, 45, 8, -4, 12, 18, 26, -10, 18, 26, 4, 0 },
		{ 8.62, -4.60, 1.05, 46, 5, 0, 4, 14, 22, 8, 14, 22, 6, 0 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	} do table.insert(CIALO, w) end
end
-- (obrona) opaska („Korona”): 0 na miejscu, 1 zsunięty na oczy
local function zsuw(t) return if Czas.GOL then 0 else (gladko(5.30, 5.54, t) + 0.12 * sin(26 * (t - 5.54)) * math.exp(-7 * max(0, t - 5.54)) * (if t > 5.54 then 1 else 0)) * (1 - gladko(5.98, 6.14, t)) end
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 0.48, 0.80, 0.22 }, { 1.76, 2.34, 0.62 }, { 2.52, 2.80, 0.30 }, { 3.08, 3.62, 0.75 } }
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- wiatr na szarfę 0–1: od trąby wokół kotka i od tajfunu w bramce
local function wiatr(t)
	local x = 0.70 * gladko(0.50, 0.75, t) + 0.30 * gladko(1.3, 1.6, t) - 0.60 * gladko(3.4, 3.9, t)
	return if Czas.GOL then max(x * (1 - gladko(4.6, 4.8, t)), 0.8 * gladko(4.80, 4.95, t) * (1 - 0.6 * gladko(5.7, 6.6, t)) * (1 - gladko(7.2, 7.9, t))) else x * (1 - 0.9 * gladko(4.7, 5.5, t))
end

local function hex(s) return Color3.fromHex(s) end
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot") or c.k:find("Peleryna")) then
				local m = c.m:Clone()
				m.Size, m.Parent = c.m.Size * (skala / wzor.k), dom
				table.insert(s.cz, { m = m, k = c.k })
			end
		end
	else
		for _, d in Dane.siatki do
			local em = L.siatka()
			local r = 0
			for _, x in d.v do r = max(r, math.abs(x) / 1000) end
			L.naroza(em, r + 0.02)
			local kol = {}
			for i, b in Dane.barwy do kol[i] = em:AddColor(hex(b), 1) end
			local function w(i) return em:AddVertex(V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000) end
			for i = 1, #d.t, 4 do
				local c = kol[d.t[i + 3]]
				em:SetFaceColors(em:AddTriangle(w(d.t[i]), w(d.t[i + 1]), w(d.t[i + 2])), { c, c, c })
			end
			local m = L.czesc(em, if d.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
			if d.neon then m.Color = RGB(205, 205, 210) end
			m.Name, m.Size, m.Parent = "Kotek", m.Size * skala, dom
			table.insert(s.cz, { m = m, k = d.kosc })
		end
	end
	do
		if portret then s.pow = {} end
		local function klocek(rozm, kolor, mat)
			local p = Instance.new("Part")
			p.Name, p.Size, p.Color, p.Material = "Kotek", rozm, kolor, mat or Enum.Material.SmoothPlastic
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Parent = dom
			return p
		end
		if portret then
		for _, x in { -0.43, 0.43 } do
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFC23C"), Enum.Material.Neon) })
		end
		else
		s.oczy = {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		end
	end
	return s
end

function P:ustaw_miejsce(O, przod, prawo) self.O, self.f, self.r = O, przod, prawo end
function P.przod(t) return klucze(CIALO, P.czas(t), 2) end -- gdzie stoi: wzdłuż strzału
function P:but(t) -- czubek prawej łapy
	t = P.czas(t)
	return self.O + self.f * (klucze(PRAWA, t, 2) + 0.7) + self.r * (0.3 * self.k) + V3(0, klucze(PRAWA, t, 3), 0)
end
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end end -- korona trzyma się głowy
function P:_od(a, b) return CF((self.st[b] - self.st[a]) * self.k) end -- staw b względem stawu a, w spoczynku

-- uszy, ogon i ręce: wspólne dla całej postaci i zbliżenia
function P:_dodatki(R, t, ucho, ogon)
	for i, n in { "LeftEar", "RightEar" } do
		local z = if i == 1 then 1 else -1
		R[n] = R.Head * self:_od("Head", n) * CFrame.Angles(rad(ucho + 2.5 * sin(t * 2 * pi / P.DLUGOSC * 9 + i)), 0, rad(z * 3 * sin(t * 2 * pi / P.DLUGOSC * 7 + i * 2)))
	end
	if ogon then
		local w = 2 * pi / P.DLUGOSC
		R.Tail = R.LowerTorso * self:_od("LowerTorso", "Tail") * CFrame.Angles(rad(6 * sin(t * w * 6)), rad(14 * sin(t * w * 6 + 0.6) + ogon), 0)
		R.TailTip = R.Tail * self:_od("Tail", "TailTip") * CFrame.Angles(rad(9 * sin(t * w * 6 - 0.7)), 0, rad(12 * sin(t * w * 6 - 0.4)))
	end
end
function P:_reka(R, n, przod, bok, lok, wyd) -- wyd: o ile ręka się wyciąga (bramkarz w paradzie)
	wyd = (wyd or 0) * self.k
	local z = if n == "Right" then 1 else -1
	local bark = R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm") * CFrame.Angles(rad(przod), 0, rad(z * bok))
	R[n .. "UpperArm"] = bark
	R[n .. "LowerArm"] = bark * CF(0, -0.55 * wyd, 0) * self:_od(n .. "UpperArm", n .. "LowerArm") * CFrame.Angles(rad(lok), 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.45 * wyd, 0) * self:_od(n .. "LowerArm", n .. "Hand") * CFrame.Angles(rad(lok * 0.15), 0, 0)
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * CFrame.Angles(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	for _, n in { "Right", "Left" } do
		local r = if n == strona then reka else 0.25 * reka
		self:_reka(R, n, mix(-6, 74, r), mix(14, 20, r), mix(24, 50, r))
	end
	self:_dodatki(R, t, mix(-14, 3, otw) + ucho, 0)
	for _, p in self.pow do
		local h = mix(0.50, 0.10 + 0.13 * zmruz, otw)
		p.lid.Size = V3(0.42, h, 0.04) * self.k
		p.lid.CFrame = gl * CF(V3(p.x, 0.37 - h / 2, -0.835) * self.k)
		p.rz.CFrame = gl * CF(V3(p.x, 0.37 - h, -0.838) * self.k) * CFrame.Angles(0, 0, rad(if p.x > 0 then 7 + 9 * zmruz else -7 - 9 * zmruz) * otw)
		p.sw.Size = V3(0.22, 0.09 * max(0.05, otw), 0.02) * self.k
		p.sw.CFrame = gl * CF(V3(p.x, -0.03, -0.80 - 0.02 * otw) * self.k)
	end
	self:_poloz(R)
end

function P:_wir(t, przod) -- obrót całego kotka wokół osi, która przechodzi przez jego środek
	local a = rad(klucze(OBROT, t, 2) % 360)
	if a < 1e-3 then return CFrame.identity end
	local c = self.O + self.f * przod
	return CF(c) * CFrame.Angles(0, -a, 0) * CF(-c)
end
function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy); szarfa pyta też o chwile wcześniejsze
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(2.0, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = self:_wir(t, k[2]) * CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t)
	local x = 0.30 * gladko(0.50, 0.60, t) * (1 - gladko(0.8, 1.0, t)) + 0.34 * gladko(1.8, 2.0, t) * (1 - gladko(2.2, 2.4, t)) + 0.22 * gladko(4.06, 4.2, t) * (1 - gladko(4.48, 4.56, t))
	return x + (if Czas.GOL then 0.40 * gladko(5.74, 5.9, t) * (1 - gladko(7.2, 7.4, t)) else 0)
end
local function siegaL(t) return 0.30 * gladko(0.50, 0.60, t) * (1 - gladko(0.8, 1.0, t)) + 0.34 * gladko(1.8, 2.0, t) * (1 - gladko(2.2, 2.4, t)) + 0.22 * gladko(4.06, 4.2, t) * (1 - gladko(4.48, 4.56, t)) + 0 end

-- SZARFA: cztery człony na zawiasach. Każdy idzie za plecami sprzed coraz dawniejszej chwili, wisi pionowo, a rozbieg i wiatr odchylają ją do tyłu.
-- `te` to czas sceny: czas kluczy prawie stoi podczas starcia, a szarfa ma dalej falować.
local HAK = V3(0, DaneK.kosci[#DaneK.kosci][4], DaneK.kosci[#DaneK.kosci][5])
function P:_peleryna(R, t, te)
	local K, w = self.k, wiatr(t)
	local p = R.UpperTorso * ((HAK - self.st.UpperTorso) * K)
	local tyl0 = nil
	for i, dl in DaneK.czlony do
		local od = 0.035 * i
		local _, tul = self:_tulow(t - od)
		local _, przed = self:_tulow(t - od - 0.10)
		local tyl = (tul.ZVector * V3(1, 0, 1)).Unit
		if tyl0 and tyl:Dot(tyl0) < 0.2 then tyl = tyl0:Lerp(tyl, 0.4).Unit end -- przy szybkim obrocie człony skręcają się łagodnie
		tyl0 = tyl
		local v = -((tul.Position - przed.Position) * V3(1, 0, 1)):Dot(tyl) / 0.10 -- jak szybko biegnie do przodu
		local fala = sin(te * mix(3.1, 9.5, w) - i * 0.95)
		local kat = rad(9 + 5 * i * 0.6 + min(62, 7.5 * max(0, v)) + 46 * w + (4 + 11 * w) * fala)
		kat = max(kat, -math.asin(math.clamp(tul.YVector:Dot(tyl), -1, 1)) * 0.9 + rad(7)) -- gdy pochyla się do przodu, materiał leży na plecach
		local d = tyl * sin(kat) - Vector3.yAxis * cos(kat)
		local q = p + d * (dl * K)
		if q.Y < 0.12 then -- dół kładzie się na murawie
			d = V3(d.X, 0, d.Z)
			d = (if d.Magnitude > 0.05 then d.Unit else tyl)
			local y = math.clamp((0.12 - p.Y) / (dl * K), -0.98, 0.98)
			d = d * sqrt(1 - y * y) + Vector3.yAxis * y
			q = p + d * (dl * K)
		end
		local bok = Vector3.yAxis:Cross(tyl).Unit -- +X członu
		bok = (bok + Vector3.yAxis * (0.10 * w * sin(te * 7.3 - i * 0.8))).Unit
		bok = (bok - d * bok:Dot(d)).Unit
		R["Peleryna" .. i] = CFrame.fromMatrix(p, bok, -d)
		p = q
	end
end

-- udo i goleń do kostki `st` (odwrotna kinematyka); zwraca kostkę w zasięgu nogi i kolano
function P:_noga(R, n, st)
	local K, bio = self.k, R.LowerTorso
	local H = (bio * self:_od("LowerTorso", n .. "UpperLeg")).Position
	local d = st - H
	local U, G = UDO * K, GOLEN * K
	local dl = math.clamp(d.Magnitude, 0.15 * K, U + G - 0.004)
	local e = d.Unit
	st = H + e * dl
	local x0 = (U * U - G * G + dl * dl) / (2 * dl)
	local kol = H + e * x0 + bio.RightVector:Cross(e).Unit * sqrt(max(0, U * U - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		local x = bio.RightVector
		return CFrame.fromMatrix(p, (x - y * x:Dot(y)).Unit, y)
	end
	R[n .. "UpperLeg"], R[n .. "LowerLeg"] = kosc(H, kol), kosc(kol, st)
	return st, kol
end

function P:ustaw(te)
	local t = P.czas(te % Czas.D)
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	local zs = zsuw(t)
	R.Korona = R.Head * CF(V3(0.10 * zs, 1.5 + 0.10 * zs, -0.62 * zs) * K) * CFrame.Angles(rad(-40 * zs), 0, rad(9 * zs)) * CF(V3(0, -1.5, 0) * K)
	self:_peleryna(R, t, te % Czas.D)
	do -- roześmiane, gdy salutuje; po obronie zaciśnięte
		local z = if Czas.GOL then gladko(6.36, 6.5, t) * (1 - gladko(7.3, 7.5, t)) + gladko(7.7, 7.9, t) * (1 - gladko(8.75, 8.95, t)) else max(gladko(4.86, 4.96, t) * (1 - gladko(5.3, 5.5, t)), 0.45 * gladko(5.5, 5.7, t) * (1 - gladko(5.95, 6.1, t)), gladko(6.6, 6.74, t) * (1 - gladko(7.4, 7.6, t)))
		for _, o in self.oczy do
			local h = 0.52 * z
			for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
			o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K))
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.56 - 0.01, -0.852) * K) * CFrame.Angles(0, 0, rad(-zn * 32 * gladko(0.75, 1, z))))
			end
		end
	end
	self:_reka(R, "Right", k[7], k[8], k[9], siega(t))
	self:_reka(R, "Left", k[10], k[11], k[12], siegaL(t))
	self:_dodatki(R, t, -20 * gladko(0.50, 0.60, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(5.4, 5.6, t) * (1 - gladko(6.0, 6.2, t))), -34) -- ogon z boku, żeby nie przebijał szarfy
	local wir = self:_wir(t, k[2])
	local przod = wir:VectorToWorldSpace(self.f * cos(rad(k[4])) + self.r * sin(rad(k[4])))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = wir * (self.O + self.f * klucze(tor, t, 2) + self.r * (0.3 * K * z) + V3(0, wys + sk * 0.92, 0))
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4))
		local kier = wir:VectorToWorldSpace(self.f * cos(as) + self.r * sin(as))
		local lot = if i == 1 then gladko(2.50, 2.74, t) * (1 - gladko(3.34, 3.56, t)) else 0
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lot)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lot)) * CFrame.Angles(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
end
return P
