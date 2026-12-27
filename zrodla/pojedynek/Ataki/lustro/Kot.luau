--!native
-- Strzelec Mirror Maze: rudy kot gracza jako iluzjonista (DaneKota.luau: modele/skille/lustro_kot.py), srebrny cylinder podskakuje, płaszcz faluje za ruchem.
-- Powoli unosi łapy i wyrastają lustra, pozuje przed odbiciami, wskazuje drogę, biegnie i kopie.
-- Po golu: piruet i łapa przy rondzie. Po obronie: cylinder zjeżdża na oczy, kotek go podnosi i wzrusza ramionami.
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
P.STRONA = 1 -- −1: przy kopnięciu kamera stoi po drugiej stronie, więc kotek obraca się lustrzanie (ustawia Strzal.miejsce)

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.18, -4.60, 0.80, 40, 26, 0, 20, 30, 20, 20, 30, 20, 0, -4 }, -- przysiad, łapy przy ziemi
	{ 0.62, -4.60, 0.98, 36, 6, 0, 70, 62, 8, 70, 62, 8, 0, 6 }, -- unosi łapy, a z nimi lustra
	{ 1.02, -4.58, 1.18, 32, -14, 0, 130, 60, 4, 130, 60, 4, 0, 18 },
	{ 1.20, -4.58, 1.06, 28, 0, 22, 60, 80, 6, 40, 40, 92, -20, 4 }, -- poza w prawo: odbicia robią to samo
	{ 1.42, -4.58, 1.06, 28, 0, 22, 60, 82, 6, 40, 40, 92, -20, 4 },
	{ 1.56, -4.58, 1.06, 26, 0, -22, 40, 40, 92, 60, 80, 6, 20, 4 }, -- i w lewo
	{ 1.78, -4.58, 1.06, 24, 0, -22, 40, 40, 92, 60, 82, 6, 20, 4 },
	{ 1.94, -4.60, 0.96, 20, 8, -18, 168, 16, 20, 30, 50, 60, 0, 4 }, -- zamach …
	{ 2.08, -4.56, 0.98, 14, 20, 18, 96, 4, 2, -40, 50, 40, 0, 10 }, -- … i lustra ruszają na boisko
	{ 2.26, -4.62, 0.88, 18, 30, 6, -60, 26, 8, -60, 26, 8, 0, 22 }, -- nisko, łapy za plecy
	{ 2.44, -4.02, 0.94, 14, 34, 8, -74, 22, 6, -74, 22, 6, 0, 26 }, -- bieg ninja
	{ 2.72, -3.06, 1.02, 24, 14, -24, -64, 40, 10, -40, 60, 14, 4, 12 },
	{ 3.00, -2.50, 1.24, 34, -16, 14, -50, 82, 8, 62, 84, 10, -4, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 36, -24, 16, -40, 88, 8, 70, 92, 8, -8, 4 },
	{ 3.36, -2.02, 1.26, 36, 4, 6, 20, 70, 20, 30, 70, 20, -4, 6 },
	{ 3.62, -1.86, 0.84, 36, 22, 0, 60, 60, 10, 60, 60, 10, -4, 14 },
	{ 3.98, -1.85, 1.02, 38, 4, 10, 120, 8, 2, -30, 44, 84, -8, 6 }, -- pokazuje łapą bramkę
	{ 4.48, -1.85, 1.00, 38, 6, 10, 118, 8, 2, -30, 44, 84, -6, 6 },
	{ 4.72, -1.85, 0.78, 36, 24, 0, -50, 40, 20, -50, 40, 20, -4, 8 }, -- gol: przysiad …
	{ 4.98, -1.85, 1.20, 38, -8, 0, 120, 60, 10, 120, 60, 10, 0, 10 }, -- … i piruet
	{ 5.36, -1.85, 0.94, 38, 10, 0, 60, 84, 6, 60, 84, 6, 0, 6 },
	{ 5.62, -1.85, 1.08, 40, -6, 14, 150, -6, 62, 30, 78, 6, -8, 8 }, -- łapa przy rondzie, druga w bok
	{ 6.30, -1.85, 1.06, 40, -4, 14, 152, -6, 62, 32, 80, 6, -8, 6 },
	{ 6.60, -1.85, 1.06, 42, 4, -10, 60, 80, 6, 150, -6, 62, 8, 6 },
	{ 7.10, -1.85, 1.04, 44, 2, -10, 58, 80, 6, 150, -6, 62, 8, 4 },
	{ 7.60, -1.85, 1.02, 44, 8, 0, 20, 40, 30, 20, 40, 30, 0, 4 },
	{ 8.06, -3.40, 0.94, 42, 15, -8, 18, 40, 30, -22, 40, 30, 4, 0 },
	{ 8.44, -4.60, 1.02, 44, 6, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.90, -4.60, 1.12, 46, -4, 0, 30, 60, 30, 30, 60, 30, 6, 4 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 },
	{ 2.10, -4.42, 0.29, 20 }, { 2.26, -4.10, 0.52, 10 }, { 2.42, -3.50, 0.29, 4 }, { 2.58, -3.42, 0.29, 0 }, { 2.70, -2.90, 0.56, 0 }, { 2.80, -2.60, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.54, 0 },
	{ 3.36, -2.24, 0.48, 0 }, { 3.58, -2.50, 0.29, 0 }, { 4.02, -2.50, 0.29, 0 }, { 4.22, -2.16, 0.29, 0 }, { 4.86, -2.16, 0.29, 0 }, { 5.02, -2.10, 0.50, 0 }, { 5.22, -2.10, 0.50, 0 }, { 5.34, -2.16, 0.29, 0 }, { 5.52, -1.70, 0.29, 0 }, { 6.20, -1.70, 0.29, 0 }, { 6.40, -2.16, 0.29, 0 },
	{ 7.60, -2.16, 0.29, 0 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 2.30, -4.86, 0.29, 40 }, { 2.44, -4.40, 0.70, 20 }, { 2.56, -3.90, 0.86, 8 }, { 2.70, -3.92, 0.94, 4 }, { 2.82, -3.50, 0.88, 4 }, -- z rozmachem do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.50, 1.40, 0 }, { 3.46, -1.44, 0.66, 4 }, { 3.60, -1.20, 0.29, 10 },
	{ 4.02, -1.20, 0.29, 10 }, { 4.22, -1.54, 0.29, 14 }, { 4.86, -1.54, 0.29, 14 }, { 5.02, -1.70, 0.60, 14 }, { 5.22, -1.70, 0.60, 14 }, { 5.34, -1.54, 0.29, 14 },
	{ 7.60, -1.54, 0.29, 20 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
if not Czas.GOL then -- obrona: cylinder zjeżdża na oczy, kotek podnosi go łapami i wzrusza ramionami
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.49, {
		{ 4.70, -1.85, 1.10, 38, -10, 0, 110, 70, 20, 110, 70, 20, 0, 8 }, -- co?!
		{ 5.02, -1.85, 0.92, 38, 14, 0, 40, 50, 30, 40, 50, 30, 0, -12 }, -- cylinder na oczach
		{ 5.30, -1.85, 0.96, 34, 4, 26, 84, 40, 10, 84, 40, 10, 16, 0 }, -- maca łapami przed sobą
		{ 5.62, -1.85, 0.96, 44, 4, -26, 84, 40, 10, 84, 40, 10, -16, 0 },
		{ 5.94, -1.85, 0.98, 40, 2, 0, 160, 0, 60, 160, 0, 60, 0, -4 }, -- podnosi rondo
		{ 6.20, -1.85, 1.06, 40, -6, 0, 168, 8, 40, 168, 8, 40, 0, 8 },
		{ 6.60, -1.85, 0.94, 42, 20, 0, 4, 8, 6, 4, 8, 6, 0, -18 }, -- widzi wynik
		{ 6.98, -1.85, 0.94, 44, 20, 0, 0, 8, 6, 0, 8, 6, 6, -18 },
		{ 7.30, -1.85, 1.08, 46, 0, 0, 28, 60, 80, 28, 60, 80, 8, 4 }, -- wzrusza ramionami
		{ 7.66, -1.85, 1.04, 44, 5, 0, 10, 26, 40, 10, 26, 40, 0, 0 },
		{ 8.06, -3.10, 0.98, 45, 9, -4, 12, 18, 26, -10, 18, 26, 4, 0 },
		{ 8.62, -4.60, 1.05, 46, 5, 0, 4, 14, 22, 8, 14, 22, 6, 0 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 4.87, { { 7.60, -2.16, 0.29, 0 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 4.87, { { 7.60, -1.54, 0.29, 20 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
end
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 0.94, 1.16, 0.40 }, { 1.46, 1.62, 0.16 }, { 2.52, 2.80, 0.30 }, { 3.08, 3.60, 0.75 } }
if Czas.GOL then table.insert(SKOKI, { 4.80, 5.30, 1.2 }) end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end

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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFC22E"), Enum.Material.Neon) })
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
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end end 
function P:_od(a, b) return CF((self.st[b] - self.st[a]) * self.k) end -- staw b względem stawu a, w spoczynku

-- uszy, ogon i ręce: wspólne dla całej postaci i zbliżenia
function P:_dodatki(R, t, ucho, ogon)
	for i, n in { "LeftEar", "RightEar" } do
		local z = if i == 1 then 1 else -1
		R[n] = R.Head * self:_od("Head", n) * CFrame.Angles(rad(ucho + 2.5 * sin(t * 2 * pi / P.DLUGOSC * 9 + i)), 0, rad(z * 3 * sin(t * 2 * pi / P.DLUGOSC * 7 + i * 2)))
	end
	if self.st.Kapelusz then -- cylinder odrywa się przy podskoku, a po obronie zjeżdża na oczy
		local z = self.zsuw or 0
		R.Kapelusz = R.Head * self:_od("Head", "Kapelusz") * CF(0, (self.kap or 0) - 0.62 * z * self.k, -0.10 * z * self.k) * CFrame.Angles(rad(self.kapTyl or 0) - rad(8 * z), 0, rad(1.5 * sin(t * 2 * pi / P.DLUGOSC * 6)))
	end
	if self.st.Plaszcz then R.Plaszcz = R.UpperTorso * self:_od("UpperTorso", "Plaszcz") * CFrame.Angles(-rad((self.wieje or 0) + 5 + 4 * sin(t * 2 * pi / P.DLUGOSC * 8)), 0, 0) end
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
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(1.9, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	k[4] *= mix(1, P.STRONA, gladko(2.15, 2.65, t) * (1 - gladko(7.6, 8.4, t)))
	if Czas.GOL then k[4] += 360 * gladko(4.80, 5.32, t) end -- piruet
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
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t)
	return 0.45 * gladko(0.3, 0.7, t) * (1 - gladko(1.16, 1.3, t)) + 0.55 * gladko(1.90, 2.04, t) * (1 - gladko(2.16, 2.3, t)) + 0.40 * gladko(3.7, 3.9, t) * (1 - gladko(4.45, 4.6, t))
		+ (if Czas.GOL then 0.35 * gladko(5.4, 5.6, t) * (1 - gladko(7.1, 7.4, t)) else 0.35 * gladko(5.7, 5.94, t) * (1 - gladko(6.2, 6.5, t)))
end
local function siegaL(t) return 0.45 * gladko(0.3, 0.7, t) * (1 - gladko(1.16, 1.3, t)) + (if Czas.GOL then 0.35 * gladko(6.4, 6.6, t) * (1 - gladko(7.1, 7.4, t)) else 0.35 * gladko(5.7, 5.94, t) * (1 - gladko(6.2, 6.5, t))) end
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
	do -- roześmiane po golu, po obronie zaciśnięte
		local z = if Czas.GOL then gladko(4.9, 5.0, t) * (1 - gladko(7.2, 7.4, t)) + gladko(8.6, 8.75, t) * (1 - gladko(8.95, 9.1, t)) else 0.5 * gladko(6.4, 6.6, t) * (1 - gladko(7.0, 7.2, t))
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
	local po = max(0, t - 0.05)
	self.kap = K * math.clamp(1.4 * (podskok(po) - podskok(t)), 0, 0.5) -- przy opadaniu zostaje w powietrzu
	self.kapTyl = math.clamp(-0.5 * (klucze(CIALO, t, 5) - klucze(CIALO, max(0, t - 0.09), 5)), -14, 14)
	self.zsuw = if Czas.GOL then 0 else gladko(4.86, 5.0, t) * (1 - gladko(5.98, 6.16, t))
	self.wieje = 46 * gladko(2.3, 2.6, t) * (1 - gladko(3.3, 3.7, t)) + math.clamp(-120 * (podskok(t) - podskok(max(0, t - 0.07))), 0, 40) + (if Czas.GOL then 34 * gladko(4.85, 5.0, t) * (1 - gladko(5.3, 5.6, t)) else 0)
	self:_dodatki(R, t, -20 * gladko(2.1, 2.4, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(4.9, 5.2, t) * (1 - gladko(7.2, 7.5, t))), 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
	local przod = self.f * cos(rad(k[4])) + self.r * sin(rad(k[4]))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = (self.O + self.f * klucze(tor, t, 2) + self.r * (0.3 * K * z) + V3(0, wys + sk * 0.92, 0))
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * sin(as)
		local lot = if i == 1 then gladko(2.50, 2.76, t) * (1 - gladko(3.36, 3.66, t)) else 0
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lot)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lot)) * CFrame.Angles(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
	self.skok, self.skret = sk, k[6] -- tym samym ruchem poruszają się odbicia
end
return P
