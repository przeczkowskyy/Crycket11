--!native
-- Strzelec Final Chapter: rudy kot gracza jako bohater ostatniego rozdziału (DaneKota.luau: modele/skille/final_kot.py), z czerwonym szalem o dwóch długich końcach.
-- Podnosi łapę do nieba, wciąga w piłkę wszystkie barwy świata i kopie z krzykiem. Od kopnięcia do powrotu koloru (P.MANGA) sam jest rysunkiem: te same bryły w barwach tuszu
-- i z czarnym konturem. Po golu wyskakuje z pięścią w górze i krzyczy blisko kamery (miejsce daje Strzal.luau: P.SCENA). Po obronie opada, drapie się po głowie i macha łapą: „następnym razem”.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local Czas = require(script.Parent.Czas)
local Kartki = require(script.Parent.Kartki)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
local DL = 0.36 -- długość członu szala
P.SKALA = 1.6

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
P.STRONA = -1 -- kamera stoi po lewej stronie lotu (Strzal.luau), więc „ku kamerze” to w lewo
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 20, 4, 0, -10, 12, 20, 10, 12, 20, 0, 0 },
	{ 0.30, -4.60, 0.96, 34, 14, 6, 40, -20, 100, 34, 10, 60, 0, -10 }, -- zbiera się
	{ 0.55, -4.58, 1.15, 46, -9, -10, 168, 16, 6, -16, 44, 40, 0, 14 }, -- łapa do nieba: kolory, do mnie!
	{ 1.20, -4.58, 1.16, 48, -9, -10, 172, 14, 4, -18, 46, 44, 0, 15 },
	{ 1.46, -4.56, 0.90, 46, 20, 0, 70, 4, 16, 70, 4, 16, 0, 4 }, -- obie łapy nad piłkę
	{ 1.90, -4.56, 0.86, 44, 22, 0, 74, 6, 14, 74, 6, 14, 0, 6 },
	{ 2.16, -4.62, 0.84, 40, 24, 2, 72, 8, 18, 72, 8, 18, 0, 6 },
	{ 2.30, -4.70, 0.88, 30, 30, 6, -56, 30, 10, -50, 30, 10, 0, 20 }, -- zamach całym ciałem
	{ 2.46, -4.02, 0.94, 20, 30, 8, -66, 26, 10, -40, 30, 20, 0, 22 },
	{ 2.72, -3.06, 1.02, 14, 12, -24, -64, 40, 10, -40, 60, 14, 0, 10 },
	{ 3.00, -2.50, 1.24, 14, -16, 14, -50, 82, 8, 62, 84, 10, 0, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 14, -24, 16, -40, 88, 8, 70, 92, 8, 0, 4 },
	{ 3.36, -2.02, 1.26, 12, 4, 6, 20, 70, 20, 30, 70, 20, 0, 6 },
	{ 3.62, -1.86, 0.78, 10, 34, 0, 50, 30, 10, -50, 50, 10, 0, 28 }, -- ląduje nisko
	{ 3.98, -1.85, 0.92, 14, 18, 10, 92, 6, 4, -40, 44, 30, 0, 16 }, -- pięść za piłką
	{ 4.24, -1.85, 1.00, 16, 12, 12, 96, 4, 2, -36, 44, 40, 0, 10 },
	{ 4.48, -1.85, 0.98, 16, 14, 12, 98, 4, 2, -38, 44, 44, 0, 10 },
	{ 4.72, -1.85, 0.80, 14, 24, 0, 30, 30, 90, -50, 40, 30, 0, 4 }, -- gol: przysiad …
	{ 4.92, -1.85, 1.16, 12, -12, -8, 176, 8, 4, -30, 56, 30, 0, 14 }, -- … i skok z pięścią w górze
	{ 5.34, -1.85, 1.10, 12, -8, -8, 176, 10, 6, -26, 60, 30, 0, 12 },
	{ 5.60, -1.85, 0.82, 14, 20, 6, 90, 20, 90, -30, 60, 30, 0, 6 },
	{ 5.86, -1.85, 1.06, 18, -7, 14, 112, 26, 62, -20, 52, 80, 0, 8 }, -- krzyk z pięścią przed sobą, jak na banerze
	{ 6.30, -1.85, 1.07, 18, -8, 15, 116, 26, 58, -20, 54, 84, 0, 9 },
	{ 6.52, -1.85, 1.00, 16, 6, 0, 60, -30, 100, 60, -30, 100, 0, -2 }, -- wstążka domknęła rozdział: krzyżuje łapy
	{ 6.80, -1.85, 1.10, 16, -3, 0, 70, -34, 104, 70, -34, 104, 0, 4 },
	{ 7.00, -1.85, 1.08, 16, 2, 0, 70, -34, 104, 70, -34, 104, 0, -10 }, -- i kiwa głową
	{ 7.20, -1.85, 1.10, 16, -3, 0, 70, -34, 104, 70, -34, 104, 0, 5 },
	{ 7.60, -1.85, 1.02, 20, 8, 0, 20, 40, 30, 20, 40, 30, 0, 4 },
	{ 8.06, -3.40, 0.94, 20, 15, -8, 18, 40, 30, -22, 40, 30, 0, 0 },
	{ 8.44, -4.60, 1.02, 20, 6, 0, 10, 40, 20, 10, 40, 20, 0, 0 },
	{ 8.80, -4.60, 1.12, 20, -4, 0, 60, 20, 60, 4, 20, 30, 0, 4 },
	{ 9.40, -4.60, 1.10, 20, 4, 0, -10, 12, 20, 10, 12, 20, 0, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 1.24, -4.42, 0.29, 28 }, { 1.36, -4.36, 0.74, 24 }, { 1.46, -4.20, 0.29, 24 }, -- tup
	{ 2.10, -4.20, 0.29, 20 }, { 2.26, -4.10, 0.52, 10 }, { 2.42, -3.50, 0.29, 4 }, { 2.58, -3.42, 0.29, 0 }, { 2.70, -2.90, 0.56, 0 }, { 2.80, -2.60, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.54, 0 },
	{ 3.36, -2.24, 0.48, 0 }, { 3.58, -2.50, 0.29, 0 }, { 4.02, -2.50, 0.29, 0 }, { 4.22, -2.16, 0.29, 0 }, { 4.86, -2.16, 0.29, 0 }, { 5.02, -2.10, 0.50, 0 }, { 5.50, -2.10, 0.50, 0 }, { 5.62, -2.30, 0.29, 10 }, { 5.96, -2.14, 0.29, 10 },
	{ 7.60, -2.16, 0.29, 0 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 2.30, -4.86, 0.29, 40 }, { 2.44, -4.40, 0.70, 20 }, { 2.56, -3.90, 0.86, 8 }, { 2.70, -3.92, 0.94, 4 }, { 2.82, -3.50, 0.88, 4 }, -- z rozmachem do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.50, 1.40, 0 }, { 3.46, -1.44, 0.66, 4 }, { 3.60, -1.20, 0.29, 10 },
	{ 4.02, -1.20, 0.29, 10 }, { 4.22, -1.54, 0.29, 14 }, { 4.86, -1.54, 0.29, 14 }, { 5.02, -1.70, 0.60, 14 }, { 5.50, -1.70, 0.60, 14 }, { 5.62, -1.30, 0.29, 30 }, { 5.96, -1.52, 0.29, 30 },
	{ 7.60, -1.54, 0.29, 20 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
if not Czas.GOL then -- obrona: opada, drapie się po głowie, wzrusza ramionami i macha: następnym razem
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.49, {
		{ 4.70, -1.85, 1.10, 38, -8, 0, 120, 44, 70, 120, 44, 70, 0, 8 }, -- łapy do głowy
		{ 5.06, -1.85, 1.09, 38, -6, 0, 122, 42, 78, 122, 42, 78, 0, 4 },
		{ 5.40, -1.85, 0.94, 40, 20, 0, 2, 8, 6, 2, 8, 6, 0, -20 }, -- opada
		{ 5.76, -1.85, 0.94, 40, 20, 0, 0, 8, 6, 0, 8, 6, 6, -18 },
		{ 5.98, -1.85, 1.06, 42, 2, -6, 146, 16, 104, -14, 36, 50, 8, -2 }, -- drapie się po głowie
		{ 6.14, -1.85, 1.06, 42, 2, -6, 146, 34, 96, -14, 36, 50, 10, -2 },
		{ 6.30, -1.85, 1.06, 42, 2, -6, 146, 16, 104, -14, 36, 50, 8, -2 },
		{ 6.66, -1.85, 1.08, 46, -4, 0, 166, 26, 12, -14, 30, 30, 0, 8 }, -- macha: następny rozdział będzie mój
		{ 6.82, -1.85, 1.08, 46, -4, 0, 166, 4, 20, -14, 30, 30, 0, 8 },
		{ 6.98, -1.85, 1.08, 46, -4, 0, 166, 26, 12, -14, 30, 30, 0, 8 },
		{ 7.40, -1.85, 1.08, 46, 0, 0, 28, 60, 80, 28, 60, 80, 8, 4 }, -- wzrusza ramionami
		{ 7.66, -1.85, 1.04, 44, 5, 0, 10, 26, 40, 10, 26, 40, 0, 0 },
		{ 8.06, -3.10, 0.98, 45, 9, -4, 12, 18, 26, -10, 18, 26, 4, 0 },
		{ 8.62, -4.60, 1.05, 46, 5, 0, 4, 14, 22, 8, 14, 22, 6, 0 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 4.87, { { 7.60, -2.16, 0.29, 0 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 4.87, { { 7.60, -1.54, 0.29, 20 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
end
-- podskoki: początek, koniec, wysokość
local SKOKI = if Czas.GOL then { { 2.52, 2.80, 0.30 }, { 3.08, 3.60, 0.75 }, { 4.80, 5.56, 1.9 } } else { { 2.52, 2.80, 0.30 }, { 3.08, 3.60, 0.75 } }
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end

local function hex(s) return Color3.fromHex(s) end
-- KOTEK Z MANGI: druga skóra na te same kości (barwy tuszu z DaneKota.manga) i czarny kontur (DaneKota.obrys: bryły wywinięte na lewą stronę)
function P:_tusz(dom)
	self.tusz = {}
	local function daj(d, barwy)
		local em = L.siatka()
		local r = 0
		for _, x in d.v do r = max(r, math.abs(x) / 1000) end
		L.naroza(em, r + 0.02)
		local kol = {} -- papier świeci własną barwą, więc cień siedzi w wierzchołkach: ton zależy od tego, w którą stronę patrzy ścianka
		for i = 1, #d.t, 4 do
			local p = {}
			for q = 1, 3 do
				local x = d.t[i + q - 1]
				p[q] = V3(d.v[x * 3 - 2], d.v[x * 3 - 1], d.v[x * 3]) / 1000
			end
			local ton = Kartki.ton((p[2] - p[1]):Cross(p[3] - p[1]).Unit)
			local id = d.t[i + 3] * 100 + ton * 50 // 1
			if not kol[id] then
				local c = L.E(hex(barwy[d.t[i + 3]]))
				kol[id] = em:AddColor(Color3.new(c.R * ton, c.G * ton, c.B * ton), 1)
			end
			local c = kol[id]
			em:SetFaceColors(em:AddTriangle(em:AddVertex(p[1]), em:AddVertex(p[2]), em:AddVertex(p[3])), { c, c, c })
		end
		local m = L.czesc(em, Enum.Material.Neon, 1)
		m.Name, m.Size, m.Parent = "KotekTusz", m.Size * self.k, dom
		table.insert(self.tusz, { m = m, k = d.kosc })
	end
	for _, d in DaneK.siatki do daj(d, DaneK.manga) end
	for _, d in DaneK.obrys do daj(d, { "0C0A10" }) end
end
P.MANGA = { 99, 99 } -- od kiedy do kiedy (czas sceny) kotek jest rysunkiem; ustawia Strzal.luau
function P:_barwy(jest) -- przełącza całego kotka: skóra, szal, powieki
	if self.jestTusz == jest or not self.tusz then return end
	self.jestTusz = jest
	for _, c in self.cz do c.m.Transparency = if jest then 1 else 0 end
	for _, c in self.tusz do c.m.Transparency = if jest then 0 else 1 end
	for _, o in self.oczy do o.lid.Color = hex(if jest then "FFFFFF" else "F28A2E") end
	for _, k in self.konce do for i, p in k.cz do p.Color = hex(P.SZAL[if jest then 2 else 1][if i == #k.cz then 3 elseif i % 2 == 0 then 2 else 1]) end end
end
P.SZAL = { { "E22C3A", "C42233", "FF6A5E" }, { "2A2630", "17141B", "8A8694" } }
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
		if not dane then s:_tusz(dom) end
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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFB43C"), Enum.Material.Neon) })
		end
		else
		s.oczy, s.konce = {}, {}
		s.lancuch = dane == nil
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		for q = 1, if dane then 0 else 2 do -- dwa luźne końce szala (tylko strzelec)
			local k = { bok = if q == 1 then -0.10 else -0.42, op = q * 0.8, cz = {} }
			local n = if q == 1 then 10 else 7
			for i = 1, n do
				k.cz[i] = klocek(V3(DL + 0.07, (if q == 1 then 0.54 else 0.46) * (if i == n then 0.62 else 1), 0.15) * skala, hex(P.SZAL[1][if i == n then 3 elseif i % 2 == 0 then 2 else 1]))
			end
			s.konce[q] = k
		end
		if not dane then -- krzyk: ciemna paszcza, język i dwa kły (barwy tuszu podobne, więc zostają te same)
			s.usta = { klocek(V3(0.46, 0.4, 0.05), hex("3A1422")), klocek(V3(0.26, 0.12, 0.05), hex("F0707C")), klocek(V3(0.08, 0.10, 0.05), hex("FFFFFF")), klocek(V3(0.08, 0.10, 0.05), hex("FFFFFF")) }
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
function P:_poloz(R)
	for _, c in if self.jestTusz then self.tusz else self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end
	if self.jestTusz then for _, c in self.cz do if c.k == "LowerTorso" then c.m.CFrame = L.W(R.LowerTorso) end end end -- cień kotka idzie za tą częścią (Wspolne/init.luau), także gdy jej nie widać
end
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

function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy); szal pyta też o chwile wcześniejsze
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	k[4] *= P.STRONA
	k[6] *= P.STRONA
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(1.9, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad((-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)) * P.STRONA), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t)
	local x = 0.62 * gladko(0.34, 0.55, t) * (1 - gladko(1.24, 1.42, t)) + 0.34 * gladko(1.40, 1.55, t) * (1 - gladko(2.1, 2.26, t)) + 0.40 * gladko(3.72, 3.98, t) * (1 - gladko(4.56, 4.72, t))
	return x + (if Czas.GOL then 0.60 * gladko(4.76, 4.94, t) * (1 - gladko(5.36, 5.56, t)) + 0.40 * gladko(5.66, 5.86, t) * (1 - gladko(6.32, 6.48, t)) else 0.40 * gladko(5.8, 5.98, t) * (1 - gladko(6.98, 7.3, t)))
end
-- Szal: każdy człon idzie za karkiem sprzed coraz dawniejszej chwili, więc sam układa się w łuk. Długość jest stała.
-- `te` to czas efektu: czas kluczy prawie stoi podczas starcia, a szal ma dalej falować.
function P:_szalik(t, wiatr, te)
	local K, W = self.k, 2 * pi / Czas.D
	local kark = {}
	for i = 0, 10 do
		local _, tul = self:_tulow(t - mix(0.012, 0.040, wiatr) * i)
		kark[i] = tul
	end
	for _, k in self.konce do
		local p = kark[0] * (V3(k.bok, 0.78, 0.86) * K)
		for i = 1, #k.cz do
			local s = i / #k.cz
			local tul = kark[i]
			local tyl = (tul.ZVector * V3(1, 0, 1)).Unit
			local bok = tyl:Cross(Vector3.yAxis)
			local fala = sin(te * W * 17 - i * 0.85 + k.op * 2.2)
			local drob = sin(te * W * 40 - i * 1.3 + k.op) * wiatr
			local cel = tul * (V3(k.bok, 0.78, 0.86) * K)
				+ (tyl * mix(0.84, 0.98, wiatr) + V3(0, mix(-0.42, 0.10, wiatr) + 0.10 * (k.op - 1), 0)).Unit * (DL * K * i)
				+ V3(0, (0.34 * fala + 0.16 * drob) * s * K, 0) + bok * ((0.16 * sin(te * W * 13 - i * 0.7 + k.op) + 0.10 * k.op) * s * K)
			local q = p + (cel - p).Unit * (DL * K)
			if q.Y < 0.35 then q = V3(q.X, 0.35, q.Z) end
			local x = (q - p).Unit
			local g = (Vector3.yAxis + bok * (0.35 + 0.30 * sin(te * W * 11 - i * 0.6 + k.op))).Unit
			k.cz[i].CFrame = L.W(CFrame.fromMatrix((p + q) / 2, x, (g - x * g:Dot(x)).Unit))
			p = q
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

-- (gol) P.SCENA = { O, przód, prawo } na boisku: tam kotek stoi, gdy za nim rozrywa się kartka
P.SCENA = nil
local OD, DO = 6.5, 14.7
function P:ustaw(te)
	te %= Czas.D
	self:_barwy(te >= P.MANGA[1] and te < P.MANGA[2])
	local s = P.SCENA
	if not (Czas.GOL and s and te > OD and te < DO) then return self:_ustaw(te) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(te) end)
	self.O, self.f, self.r = O, f, r
end
local function krzyk(t) -- 0–1: otwarta paszcza przy kopnięciu i po golu
	return max(gladko(2.86, 3.0, t) * (1 - gladko(3.5, 3.7, t)), if Czas.GOL then gladko(4.84, 4.96, t) * (1 - 0.35 * gladko(5.4, 5.6, t)) * (1 - gladko(6.34, 6.46, t)) else 0)
end
function P:_ustaw(te)
	local t = P.czas(te % Czas.D)
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	self:_szalik(t, max(0.35, 0.75 * gladko(1.3, 1.5, t) * (1 - gladko(2.1, 2.3, t)), gladko(2.2, 2.5, t) * (1 - gladko(4.1, 4.6, t)), if Czas.GOL then gladko(4.7, 4.9, t) * (1 - 0.5 * gladko(5.6, 6.4, t)) * (1 - gladko(7.4, 7.9, t)) else 0), te)
	if self.usta then
		local x = krzyk(t)
		for i, p in self.usta do p.Transparency = if x < 0.05 then 1 else 0 end
		local h = 0.46 * x
		local y = 0.49 - h / 2
		local u = self.usta
		u[1].Size, u[1].CFrame = V3(0.36 + 0.14 * x, max(0.02, h), 0.05) * K, L.W(R.Head * CF(V3(0, y, -0.80) * K))
		u[2].Size, u[2].CFrame = V3(0.26, max(0.02, 0.32 * h), 0.05) * K, L.W(R.Head * CF(V3(0, y - 0.30 * h, -0.815) * K))
		for i = 3, 4 do u[i].Size, u[i].CFrame = V3(0.09, 0.13 * x + 0.01, 0.05) * K, L.W(R.Head * CF(V3((if i == 3 then -1 else 1) * (0.13 + 0.04 * x), 0.49 - 0.065 * x, -0.815) * K)) end
	end
	do -- zadowolone, gdy rozdział jest domknięty; po obronie zaciśnięte
		local z = if Czas.GOL then gladko(6.5, 6.64, t) * (1 - gladko(7.3, 7.5, t)) + gladko(8.6, 8.75, t) * (1 - gladko(8.95, 9.1, t)) else max(gladko(4.70, 4.82, t) * (1 - gladko(5.1, 5.3, t)), 0.5 * gladko(5.4, 5.6, t) * (1 - gladko(5.8, 5.98, t)), gladko(6.6, 6.7, t) * (1 - gladko(7.05, 7.2, t)))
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
	self:_reka(R, "Left", k[10], k[11], k[12], 0.34 * gladko(1.40, 1.55, t) * (1 - gladko(2.1, 2.26, t)))
	self:_dodatki(R, t, -20 * gladko(2.1, 2.4, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(5.2, 5.5, t) * (1 - gladko(7.2, 7.5, t))), 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
	local przod = self.f * cos(rad(k[4])) + self.r * sin(rad(k[4]))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = self.O + self.f * klucze(tor, t, 2) + self.r * (0.3 * K * z) + V3(0, wys + sk * 0.92, 0)
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * (sin(as) * P.STRONA)
		local lot = if i == 1 then gladko(2.50, 2.76, t) * (1 - gladko(3.36, 3.66, t)) else 0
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
