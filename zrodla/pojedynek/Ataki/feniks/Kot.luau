--!native
-- Strzelec Phoenix Flare: rudy kot gracza w karminowej kurtce ze złotymi piórami (DaneKota.luau: modele/skille/feniks_kot.py), mistrz stylu feniksa.
-- Kłania się z pięścią w dłoni, zgarnia popiół i unosi łapy jak skrzydła razem z ptakiem. Po kopnięciu stoi na jednej nodze, a przy golu uderza pięścią, macha łapami w dwóch
-- podskokach i kończy w pozie z banera. Po obronie dostaje chmurą popiołu: kaszle, odgania dym i spuszcza uszy.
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
	{ 0.26, -4.60, 1.10, 40, 0, 0, 72, -20, 70, 72, -20, 70, 0, 4 }, -- pięść w dłoni …
	{ 0.54, -4.62, 0.99, 38, 27, 0, 74, -22, 76, 74, -22, 76, 0, -14 }, -- … i ukłon
	{ 0.72, -4.62, 1.00, 38, 25, 0, 74, -22, 76, 74, -22, 76, 0, -12 },
	{ 1.00, -4.66, 0.80, 33, 23, 0, 14, 58, 12, 14, 58, 12, 0, 4 }, -- zgarnia popiół
	{ 1.36, -4.66, 0.78, 32, 24, 0, 24, 30, 24, 24, 30, 24, 0, 8 },
	{ 1.80, -4.64, 0.96, 30, 10, 0, 16, 74, 16, 16, 74, 16, 0, 14 }, -- unosi go razem z ptakiem
	{ 2.05, -4.62, 1.15, 28, -11, 0, 0, 132, 6, 0, 132, 6, 0, 20 }, -- skrzydła!
	{ 2.30, -4.62, 1.11, 27, -8, 0, 0, 116, 8, 0, 116, 8, 0, 18 },
	{ 2.46, -4.76, 0.84, 22, 22, 0, -34, 52, 10, -34, 52, 10, 0, 10 }, -- machnięcie w dół
	{ 2.62, -3.94, 1.10, 18, 18, -10, -40, 88, 8, -30, 88, 8, 0, 12 }, -- skok z łapami jak skrzydła
	{ 2.80, -3.00, 1.04, 26, 8, -26, -60, 84, 8, -10, 100, 8, 4, 10 },
	{ 3.00, -2.50, 1.24, 34, -16, 12, -36, 94, 8, 24, 104, 8, -4, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 36, -23, 14, -24, 104, 8, 26, 112, 8, -8, 4 },
	{ 3.42, -2.06, 1.16, 36, -4, 0, 0, 128, 14, 0, 128, 14, 0, 8 }, -- stoi na jednej nodze z rozpostartymi łapami
	{ 3.80, -2.06, 1.12, 36, -1, 0, 0, 108, 18, 0, 108, 18, 0, 8 },
	{ 4.18, -2.06, 1.15, 36, -4, 0, 0, 126, 14, 0, 126, 14, 0, 10 },
	{ 4.44, -1.95, 0.98, 36, 6, 28, -56, 22, 112, 58, 12, 30, -10, 8 }, -- cofa pięść
	{ 4.62, -1.80, 0.94, 36, 17, -34, 92, -8, 0, -44, 30, 104, 10, 6 }, -- cios razem z piłką
	{ 4.82, -1.80, 0.95, 36, 15, -32, 92, -8, 0, -44, 30, 104, 10, 6 },
	{ 5.04, -1.85, 0.76, 40, 24, 0, -30, 48, 10, -30, 48, 10, 0, 0 },
	{ 5.24, -1.85, 1.16, 41, -9, 0, 0, 140, 4, 0, 140, 4, 0, 14 }, -- pierwszy podskok: skrzydła w górę …
	{ 5.42, -1.85, 1.10, 42, 6, 0, 0, 52, 6, 0, 52, 6, 0, 8 }, -- … i w dół
	{ 5.62, -1.85, 0.80, 42, 18, 0, -18, 60, 8, -18, 60, 8, 0, 2 },
	{ 5.84, -1.85, 1.16, 43, -10, 0, 0, 142, 4, 0, 142, 4, 0, 16 }, -- drugi, wyżej
	{ 6.06, -1.85, 1.10, 44, 6, 0, 0, 50, 6, 0, 50, 6, 0, 8 },
	{ 6.28, -1.85, 0.78, 45, 20, 10, -20, 44, 60, -20, 44, 60, 0, 2 },
	{ 6.52, -1.80, 1.02, 47, 5, -30, 92, -4, 0, -44, 30, 104, 10, 6 }, -- poza z banera
	{ 7.10, -1.80, 1.03, 47, 4, -28, 92, -4, 0, -44, 30, 104, 10, 8 },
	{ 7.44, -1.85, 1.02, 44, 6, 0, 30, 40, 30, 10, 40, 40, 0, 4 },
	{ 8.06, -3.40, 0.93, 42, 15, -8, 18, 66, 18, -22, 54, 18, 4, 0 },
	{ 8.44, -4.60, 1.00, 44, 6, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.11, 46, -5, 4, 160, 32, 8, 4, 20, 30, 6, 8 }, -- piłka u nóg, łapa w górę
	{ 9.02, -4.60, 1.09, 45, 2, 1, 40, 14, 40, 8, 14, 24, 6, 0 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 2.40, -4.42, 0.29, 24 }, { 2.54, -3.66, 0.62, 8 }, { 2.72, -2.58, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.56, 0 },
	{ 3.34, -2.24, 0.42, 0 }, { 3.48, -2.12, 0.29, 0 }, { 4.98, -2.12, 0.29, 0 }, { 5.20, -2.02, 0.36, 20 }, { 5.42, -2.02, 0.36, 20 }, { 5.60, -2.16, 0.29, 20 }, { 5.80, -2.02, 0.36, 20 }, { 6.06, -2.02, 0.36, 20 },
	{ 6.26, -2.34, 0.29, 24 }, { 7.60, -2.34, 0.29, 20 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.80, -4.86, 0.29, 52 }, { 0.98, -4.96, 0.29, 44 }, { 2.38, -4.96, 0.29, 34 }, { 2.52, -4.80, 0.66, 12 }, { 2.66, -4.20, 0.92, 4 }, { 2.80, -3.54, 0.92, 4 }, -- noga zostaje z tyłu i z rozmachem idzie do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.34, -1.42, 1.40, 0 }, { 3.56, -1.52, 1.02, 0 }, { 4.24, -1.52, 1.04, 0 }, -- kolano w górze
	{ 4.52, -1.24, 0.29, 6 }, { 4.98, -1.24, 0.29, 10 }, { 5.20, -1.72, 0.42, 20 }, { 5.42, -1.72, 0.42, 20 }, { 5.60, -1.54, 0.29, 30 }, { 5.80, -1.72, 0.42, 20 }, { 6.06, -1.72, 0.42, 20 },
	{ 6.26, -1.20, 0.29, 22 }, { 7.60, -1.20, 0.29, 30 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
if not Czas.GOL then -- obrona: kłąb popiołu w pyszczek, kaszel, odganianie dymu i powrót z opuszczonymi uszami
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.63, {
		{ 4.84, -1.85, 1.08, 36, -14, 6, 64, 66, 30, 64, 66, 30, 0, 14 }, -- odskakuje
		{ 5.12, -1.85, 0.95, 37, 31, 0, 72, -26, 100, 0, 14, 12, 0, -8 }, -- kaszel raz …
		{ 5.32, -1.85, 1.02, 38, 11, 0, 70, -22, 96, 2, 14, 12, 0, 2 },
		{ 5.52, -1.85, 0.93, 38, 34, 0, 74, -26, 102, 0, 16, 12, 0, -10 }, -- … i dwa
		{ 5.78, -1.85, 1.01, 38, 10, 6, 90, 10, 60, 4, 16, 16, 0, 4 },
		{ 5.96, -1.85, 1.02, 39, 6, 10, 112, 52, 34, 6, 18, 20, 10, 8 }, -- odgania dym łapą
		{ 6.14, -1.85, 1.02, 39, 6, -8, 112, -22, 44, 6, 18, 20, -8, 8 },
		{ 6.32, -1.85, 1.02, 39, 6, 10, 112, 52, 34, 6, 18, 20, 10, 8 },
		{ 6.50, -1.85, 1.02, 39, 6, -8, 108, -22, 44, 6, 18, 20, -8, 6 },
		{ 6.92, -1.85, 0.93, 40, 20, 0, 6, 10, 10, 6, 10, 10, 0, -16 }, -- opada
		{ 7.30, -1.85, 0.96, 42, 16, 0, 8, 10, 12, 8, 10, 12, -10, -14 },
		{ 7.74, -1.85, 0.99, 44, 14, 0, 10, 12, 14, 8, 10, 14, 4, -12 },
		{ 8.24, -3.24, 0.97, 46, 15, 0, 12, 12, 16, -8, 10, 14, 4, -12 },
		{ 8.62, -4.60, 0.98, 46, 12, 0, 8, 12, 16, 8, 12, 16, 6, -10 },
		{ 9.00, -4.60, 1.07, 45, 6, 0, 0, 12, 20, 10, 12, 20, 6, -3 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 3.60, { { 7.84, -2.12, 0.29, 0 }, { 8.58, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 4.60, { { 7.76, -1.24, 0.29, 10 }, { 8.50, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
end
-- podskoki: początek, koniec, wysokość
local SKOKI = if Czas.GOL then { { 2.48, 2.76, 0.8 }, { 3.08, 3.48, 0.6 }, { 5.08, 5.58, 1.15 }, { 5.66, 6.24, 1.6 } } else { { 2.48, 2.76, 0.8 }, { 3.08, 3.48, 0.6 } }
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- trzy poły kurtki z tyłu jak pióra ogona, każda z dwóch członów na zawiasach: przesunięcie w bok, długości członów
local POLY = { { -0.46, 0.36, 0.34 }, { 0, 0.42, 0.44 }, { 0.46, 0.36, 0.34 } }

local function hex(s) return Color3.fromHex(s) end
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot")) then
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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFC02C"), Enum.Material.Neon) })
		end
		else
		s.oczy, s.konce = {}, {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		if not dane then -- poły kurtki (tylko strzelec)
			for i, d in POLY do
				s.konce[i] = { op = i * 1.1, cz = { klocek(V3(0.44, d[2] + 0.04, 0.08) * skala, hex("B41E30")), klocek(V3(0.44, d[3] * 0.62, 0.08) * skala, hex("B41E30")), klocek(V3(0.46, d[3] * 0.42, 0.10) * skala, hex("FFC224")) } }
			end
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
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end end -- gogle na planszy trzymają się głowy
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

function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy)
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(0.5, 0.8, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc rozpostarta trochę rośnie.
local function skrzydla(t) -- 0–1: łapy udają skrzydła
	local x = gladko(1.7, 2.0, t) * (1 - gladko(2.40, 2.55, t)) + gladko(2.95, 3.3, t) * (1 - gladko(4.2, 4.4, t))
	if Czas.GOL then x += gladko(5.08, 5.24, t) * (1 - gladko(6.10, 6.28, t)) end
	return x
end
local function piesc(t) return gladko(4.48, 4.60, t) * (1 - gladko(4.84, 5.0, t)) + (if Czas.GOL then gladko(6.36, 6.52, t) * (1 - gladko(7.1, 7.3, t)) else 0) end
local function siega(t) return 0.42 * skrzydla(t) + 0.46 * piesc(t) + (if Czas.GOL then 0.36 * gladko(8.46, 8.66, t) * (1 - gladko(8.8, 9.0, t)) else 0) end
local function siegaL(t) return 0.42 * skrzydla(t) end
-- Poły kurtki: zawiasy odchylają się tym mocniej, im szybciej kotek biegnie albo spada; `te` to czas sceny.
function P:_poly(R, t, te)
	local K = self.k
	local v = (klucze(CIALO, t + 0.05, 2) - klucze(CIALO, t - 0.05, 2)) * 10
	local vy = (podskok(t + 0.04) - podskok(t - 0.04)) * 12
	for i, k in self.konce do
		local d = POLY[i]
		local fala = sin(te * 2 * pi / Czas.D * 21 + k.op)
		local a = math.clamp(14 + 13 * math.max(0, v) - 9 * vy, 6, 96) + 5 * fala
		local b = math.clamp(6 + 7 * math.max(0, v) - 6 * vy, -8, 46) + 9 * sin(te * 2 * pi / Czas.D * 21 + k.op - 0.9)
		local q = R.LowerTorso * CF(d[1] * K, 0.20 * K, 0.60 * K) * CFrame.Angles(rad(-a), 0, rad(d[1] * -14))
		local s = q * CF(0, -d[2] * K, 0) * CFrame.Angles(rad(-b), 0, 0)
		k.cz[1].CFrame = L.W(q * CF(0, -d[2] / 2 * K, 0))
		k.cz[2].CFrame = L.W(s * CF(0, -d[3] * 0.31 * K, 0))
		k.cz[3].CFrame = L.W(s * CF(0, -d[3] * 0.81 * K, 0))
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
	do -- roześmiane po golu, po obronie zaciśnięte, gdy kaszle
		local z = if Czas.GOL then gladko(5.10, 5.22, t) * (1 - gladko(6.2, 6.36, t)) + gladko(7.3, 7.5, t) * (1 - gladko(8.75, 8.95, t)) else max(gladko(4.98, 5.10, t) * (1 - gladko(5.70, 5.86, t)), 0.45 * gladko(6.7, 6.9, t) * (1 - gladko(8.8, 9.1, t)))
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
	self:_dodatki(R, t, -20 * gladko(2.3, 2.5, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(4.9, 5.1, t) * (1 - gladko(8.8, 9.2, t))), 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
	self:_poly(R, t, te % Czas.D)
	local przod = self.f * cos(rad(k[4])) + self.r * sin(rad(k[4]))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = self.O + self.f * klucze(tor, t, 2) + self.r * (0.3 * K * z) + V3(0, wys + sk * 0.92, 0)
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * sin(as)
		local lot = if i == 1 then gladko(2.46, 2.68, t) * (1 - gladko(3.34, 3.56, t)) else 0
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
