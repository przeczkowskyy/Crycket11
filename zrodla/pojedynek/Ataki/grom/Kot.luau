--!native
-- Strzelec Thunder Pounce: rudy kot gracza w granatowej koszulce z błyskawicą (DaneKota.luau: modele/skille/grom_kot.py) poluje jak tygrys.
-- Patrzy w chmurę, przypada do ziemi na cztery łapy i kręci zadem, sierść mu staje, a po piorunie skacze do piłki. Po golu: dwa ciosy pazurami, skok i prężenie łap.
-- Po obronie prąd przechodzi po nim: sztywnieje cały nastroszony, opada i otrząsa się.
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
	{ 0.22, -4.60, 1.13, 40, -6, 0, 22, 34, 30, 22, 34, 30, 0, 18 }, -- patrzy w chmurę
	{ 0.50, -4.66, 1.12, 34, -7, 0, 34, 44, 24, 34, 44, 24, 0, 24 },
	{ 0.82, -4.90, 0.64, 24, 50, 0, 62, 12, 4, 62, 12, 4, 0, 6 }, -- przypada na cztery łapy
	{ 1.30, -4.94, 0.62, 20, 53, 0, 64, 14, 2, 64, 14, 2, 0, 8 },
	{ 1.92, -5.02, 0.60, 14, 54, 0, 66, 14, 2, 66, 14, 2, 0, 10 },
	{ 2.12, -5.12, 0.50, 12, 57, 0, 60, 18, 8, 60, 18, 8, 0, 12 }, -- najniżej: sprężyna
	{ 2.30, -4.92, 0.66, 12, 48, 0, 70, 12, 0, 70, 12, 0, 0, 10 },
	{ 2.54, -3.96, 1.18, 14, 36, -10, -50, 42, 8, 132, 26, 4, 0, 12 }, -- skok do piłki z wyciągniętą łapą
	{ 2.76, -3.02, 1.04, 24, 12, -26, -74, 62, 8, 56, 74, 10, 4, 10 },
	{ 3.00, -2.50, 1.24, 34, -16, 12, -40, 86, 8, 62, 84, 8, -4, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 36, -23, 14, -26, 90, 8, 66, 92, 8, -8, 4 },
	{ 3.34, -2.00, 1.34, 34, 6, 6, 70, 34, 20, 70, 34, 20, -4, 6 },
	{ 3.64, -1.80, 0.74, 32, 46, 0, 64, 16, 4, 64, 16, 4, 0, 6 }, -- ląduje na czterech łapach jak tygrys przed nim
	{ 3.86, -1.80, 0.64, 32, 51, 0, 66, 16, 2, 66, 16, 2, 0, 8 },
	{ 4.20, -1.84, 1.05, 38, -4, -18, 150, 26, 44, 16, 46, 60, -8, 8 }, -- podnosi łapę z pazurami
	{ 4.48, -1.85, 1.06, 38, -6, -24, 164, 30, 36, 16, 50, 66, -8, 8 },
	{ 4.62, -1.85, 0.96, 36, 20, 30, 34, -34, 10, -10, 46, 60, 0, 6 }, -- gol: pierwszy cios …
	{ 4.78, -1.85, 0.96, 36, 20, -30, -10, 46, 60, 34, -34, 10, 0, 6 }, -- … i drugi
	{ 5.02, -1.85, 0.74, 40, 26, 0, -34, 40, 30, -34, 40, 30, 0, 0 },
	{ 5.32, -1.85, 1.16, 42, -14, 0, 166, 42, 6, 166, 42, 6, 0, 16 },
	{ 5.70, -1.85, 1.10, 44, -10, 0, 160, 50, 10, 160, 50, 10, 0, 14 },
	{ 5.94, -1.85, 0.80, 46, 16, 0, 70, 60, 60, 70, 60, 60, 0, 4 }, -- ląduje
	{ 6.24, -1.85, 1.08, 48, -10, 0, 62, 74, 96, 62, 74, 96, 0, 16 }, -- pręży łapy i ryczy
	{ 6.60, -1.85, 1.05, 48, -7, 6, 58, 78, 104, 58, 78, 104, 6, 12 },
	{ 6.96, -1.85, 1.08, 48, -11, -6, 64, 74, 96, 64, 74, 96, -6, 18 },
	{ 7.40, -1.85, 1.02, 44, 6, 0, 30, 50, 30, 30, 50, 30, 0, 4 },
	{ 8.06, -3.40, 0.93, 42, 15, -8, 18, 66, 18, -22, 54, 18, 4, 0 },
	{ 8.44, -4.60, 1.00, 44, 6, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.11, 46, -5, 4, 160, 32, 8, 4, 20, 30, 6, 8 }, -- piłka u nóg, łapa w górę
	{ 9.02, -4.60, 1.09, 45, 2, 1, 40, 14, 40, 8, 14, 24, 6, 0 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.56, -4.42, 0.29, 28 }, { 0.80, -4.62, 0.29, 16 }, { 2.32, -4.62, 0.29, 14 }, { 2.52, -3.66, 0.72, 8 }, { 2.72, -2.58, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.56, 0 },
	{ 3.36, -2.24, 0.52, 0 }, { 3.58, -2.14, 0.29, 0 }, { 4.98, -2.14, 0.29, 0 }, { 5.28, -2.02, 0.34, 20 }, { 5.70, -2.02, 0.34, 20 }, { 5.90, -2.24, 0.29, 26 }, { 7.60, -2.24, 0.29, 20 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.56, -4.86, 0.29, 52 }, { 0.80, -5.16, 0.29, 30 }, { 2.26, -5.16, 0.29, 26 }, { 2.44, -4.90, 0.62, 10 }, { 2.62, -4.30, 0.92, 4 }, { 2.80, -3.54, 0.92, 4 }, -- po skoku noga zostaje z tyłu i z rozmachem idzie do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.50, 1.44, 0 }, { 3.46, -1.60, 0.66, 4 }, { 3.60, -1.62, 0.29, 10 },
	{ 4.98, -1.62, 0.29, 10 }, { 5.28, -1.72, 0.40, 20 }, { 5.70, -1.72, 0.40, 20 }, { 5.90, -1.36, 0.29, 60 }, { 7.60, -1.36, 0.29, 40 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
if not Czas.GOL then -- obrona: prąd przechodzi po kotku, potem opada, otrząsa się i wraca z opuszczonymi uszami
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.21, {
		{ 4.62, -1.85, 1.03, 36, 6, 0, 40, 34, 60, 20, 40, 50, -8, 6 },
		{ 4.86, -1.85, 1.18, 36, -10, 0, 74, 84, 6, 74, 84, 6, 0, 8 }, -- sztywny, łapy na boki
		{ 5.70, -1.85, 1.17, 38, -9, 0, 78, 86, 6, 78, 86, 6, 0, 10 },
		{ 5.98, -1.85, 0.90, 38, 24, 0, 4, 10, 8, 4, 10, 8, 0, -16 }, -- opada
		{ 6.40, -1.85, 0.93, 39, 20, 0, 6, 12, 10, 6, 12, 10, -10, -14 },
		{ 6.62, -1.85, 0.98, 40, 12, 16, 20, 40, 20, 20, 40, 20, 16, -6 }, -- otrząsa się
		{ 6.80, -1.85, 0.98, 40, 12, -16, 20, 40, 20, 20, 40, 20, -16, -6 },
		{ 6.98, -1.85, 0.98, 40, 12, 14, 20, 40, 20, 20, 40, 20, 14, -6 },
		{ 7.20, -1.85, 1.00, 42, 13, 0, 8, 10, 12, 8, 10, 12, 0, -12 },
		{ 7.74, -1.85, 0.99, 44, 14, 0, 10, 12, 14, 8, 10, 14, -4, -12 },
		{ 8.24, -3.24, 0.97, 46, 15, 0, 12, 12, 16, -8, 10, 14, 4, -12 },
		{ 8.62, -4.60, 0.98, 46, 12, 0, 8, 12, 16, 8, 12, 16, 6, -10 },
		{ 9.00, -4.60, 1.07, 45, 6, 0, 0, 12, 20, 10, 12, 20, 6, -3 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 3.60, { { 7.84, -2.14, 0.29, 0 }, { 8.58, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 3.61, { { 7.76, -1.62, 0.29, 10 }, { 8.50, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
end
local function prad(t) return if Czas.GOL then 0 else gladko(4.74, 4.84, t) * (1 - gladko(5.70, 5.95, t)) end -- 0–1: jak mocno trzęsie nim prąd (po obronie)
local function kreci(t) return gladko(0.95, 1.15, t) * (1 - gladko(2.0, 2.12, t)) end -- 0–1: kręci zadem przed skokiem
local function stroszy(t) -- 0–1: jak bardzo stoi mu sierść
	local x = gladko(0.60, 1.30, t) * (0.55 + 0.45 * gladko(1.95, 2.10, t)) * (1 - 0.65 * gladko(2.9, 3.2, t)) * (1 - gladko(3.7, 4.2, t))
	return max(x, if Czas.GOL then 0.8 * gladko(6.0, 6.2, t) * (1 - gladko(7.2, 7.6, t)) else gladko(4.70, 4.82, t) * (1 - gladko(6.6, 7.0, t)))
end
-- podskoki: początek, koniec, wysokość
local SKOKI = if Czas.GOL then { { 2.32, 2.78, 1.5 }, { 3.08, 3.60, 0.75 }, { 5.08, 5.88, 1.7 } } else { { 2.32, 2.78, 1.5 }, { 3.08, 3.60, 0.75 } }
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- kępki, które wstają od prądu: kość, miejsce, kierunek, długość (przód postaci: −Z, więc plecy i tył głowy to +Z)
local KEPKI = {
	{ "Head", V3(0, 1.50, -0.05), V3(0, 1, 0.1), 0.62 }, { "Head", V3(-0.42, 1.48, 0.1), V3(-0.5, 1, 0.2), 0.50 }, { "Head", V3(0.42, 1.48, 0.1), V3(0.5, 1, 0.2), 0.50 },
	{ "Head", V3(0, 1.42, 0.62), V3(0, 1, 0.9), 0.58 }, { "Head", V3(-0.55, 1.05, 0.72), V3(-0.6, 0.6, 1), 0.52 }, { "Head", V3(0.55, 1.05, 0.72), V3(0.6, 0.6, 1), 0.52 },
	{ "Head", V3(-0.84, 0.95, 0.35), V3(-1, 0.45, 0.4), 0.54 }, { "Head", V3(0.84, 0.95, 0.35), V3(1, 0.45, 0.4), 0.54 }, { "Head", V3(0, 0.75, 0.74), V3(0, 0.25, 1), 0.46 },
	{ "Head", V3(-0.84, 0.35, 0.40), V3(-1, -0.1, 0.5), 0.44 }, { "Head", V3(0.84, 0.35, 0.40), V3(1, -0.1, 0.5), 0.44 },
	{ "TailTip", V3(0.1, 0.30, 0.10), V3(-0.2, 0.3, 1), 0.34 }, { "TailTip", V3(-0.05, 0.75, 0), V3(-1, 0.5, 0), 0.34 }, { "TailTip", V3(-0.30, 0.95, -0.10), V3(1, 0.7, 0.2), 0.34 },
}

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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFD23C"), Enum.Material.Neon) })
		end
		else
		s.oczy, s.konce = {}, {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		if not dane then -- kępki sierści, które wstają od prądu (tylko strzelec)
			local k = { cz = {} }
			for i = 1, #KEPKI do
				k.cz[i] = klocek(V3(0.1, 0.1, 0.1), hex(if i % 3 == 1 then "FFC61A" elseif i % 3 == 2 then "F28A2E" else "FFE071"))
				k.cz[i].Transparency = 1
			end
			s.konce[1] = k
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
	local kr = kreci(t) * sin(t * 2 * pi * 1.35) -- zad chodzi na boki, głowa stoi
	local alfa = rad(k[4] + 13 * kr)
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local dr = prad(t)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + self.r * (0.16 * kr + 0.05 * dr * sin(t * 83)) + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, rad(7 * kr))
	k[6] += 5 * dr * sin(t * 74) - 15 * kr
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t)
	local x = 0.40 * gladko(4.0, 4.2, t) * (1 - gladko(4.62, 4.75, t)) + 0.22 * gladko(0.6, 0.8, t) * (1 - gladko(2.3, 2.5, t))
	if Czas.GOL then x += 0.36 * gladko(5.1, 5.3, t) * (1 - gladko(5.8, 6.0, t)) + 0.36 * gladko(8.46, 8.66, t) * (1 - gladko(8.8, 9.0, t)) end
	return x
end
local function siegaL(t)
	local x = 0.22 * gladko(0.6, 0.8, t) * (1 - gladko(2.3, 2.42, t)) + 0.40 * gladko(2.42, 2.54, t) * (1 - gladko(2.62, 2.76, t))
	if Czas.GOL then x += 0.36 * gladko(5.1, 5.3, t) * (1 - gladko(5.8, 6.0, t)) end
	return x
end
-- Kępki: każda rośnie wzdłuż swojego kierunku i drży; `te` to czas sceny.
function P:_kepki(R, t, te)
	local w = stroszy(t)
	for i, d in KEPKI do
		local p = self.konce[1].cz[i]
		local x = w * (0.80 + 0.28 * sin(te * 31 + i * 2.1)) * mix(0.8, 1, sin(i * 5) ^ 2)
		p.Transparency = if x < 0.06 then 1 else 0
		if x >= 0.06 then
			local dl = d[4] * x * self.k
			local y = d[3].Unit
			local bok = y:Cross(if math.abs(y.Y) < 0.9 then Vector3.yAxis else Vector3.zAxis).Unit
			p.Size = V3(0.20, dl / self.k, 0.20) * self.k
			p.CFrame = L.W(R[d[1]] * CFrame.fromMatrix(d[2] * self.k + y * (dl * 0.42), bok, y))
		end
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
	do -- roześmiane po golu, po obronie zaciśnięte, gdy idzie po nim prąd
		local z = if Czas.GOL then gladko(5.05, 5.2, t) * (1 - gladko(5.9, 6.05, t)) + gladko(7.3, 7.5, t) * (1 - gladko(8.75, 8.95, t)) else max(gladko(4.78, 4.86, t) * (1 - gladko(5.8, 6.0, t)), 0.45 * gladko(5.9, 6.1, t) * (1 - gladko(8.8, 9.1, t)))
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
	self:_dodatki(R, t, -26 * gladko(0.6, 0.85, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(5.8, 6.0, t) * (1 - gladko(8.8, 9.2, t))), 34 * kreci(t) * sin(t * 2 * pi * 1.35 + 1.2) + 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
	self:_kepki(R, t, te % Czas.D)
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
		local lot = if i == 1 then gladko(2.42, 2.66, t) * (1 - gladko(3.34, 3.56, t)) else 0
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
