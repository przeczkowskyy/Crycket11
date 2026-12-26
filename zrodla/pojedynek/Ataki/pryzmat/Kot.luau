--!native
-- Strzelec Prism Overdrive: rudy kot gracza w bluzie karate z tęczą (DaneKota.luau: modele/skille/pryzmat_kot.py) robi kata.
-- Kłania się, rysuje łapami krąg barw, unosi kryształ, ścina go w dół przed piłkę i kopie na wylot. Po golu: łapa rysuje łuk tęczy, skok z obrotem i poza żurawia.
-- Po obronie: klęka, dwa razy lekko bije pięścią w murawę, wstaje i z honorem kłania się bramkarzowi.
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
local DL = 0.235 -- długość członu wiszącego końca pasa
P.SKALA = 1.6

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.26, -4.60, 1.06, 36, 34, 0, 26, 6, 4, 26, 6, 4, 0, -8 }, -- ukłon
	{ 0.50, -4.62, 1.10, 32, -2, 0, 74, -24, 96, 74, -24, 96, 0, 6 }, -- łapy skrzyżowane przed sobą …
	{ 0.80, -4.66, 1.16, 28, -8, 0, 168, 14, 10, 168, 14, 10, 0, 16 }, -- … w górę …
	{ 1.02, -4.68, 1.00, 24, 0, 0, 40, 104, 4, 40, 104, 4, 0, 6 }, -- … i wielkim kołem na boki: rysuje krąg barw
	{ 1.26, -4.72, 0.80, 20, 14, 0, -24, 26, 104, -24, 26, 104, 0, 8 }, -- niska pozycja, pięści przy pasie
	{ 1.56, -4.74, 0.77, 18, 17, 0, -30, 24, 110, -30, 24, 110, 0, 14 },
	{ 1.76, -4.70, 1.17, 18, -12, 0, 170, 20, 4, 170, 20, 4, 0, 20 }, -- obie łapy w górę: kryształ się składa
	{ 2.02, -4.70, 1.12, 16, -9, -10, 176, 6, 2, -24, 26, 108, 0, 20 }, -- jedna łapa trzyma światło
	{ 2.34, -4.68, 1.10, 16, -8, -14, 174, 8, 2, -26, 26, 108, 0, 18 },
	{ 2.56, -4.06, 0.94, 18, 28, 16, 34, 4, 8, -40, 40, 80, 0, 20 }, -- cięcie w dół: kryształ spada przed piłkę
	{ 2.76, -3.02, 1.00, 26, 8, -24, -70, 40, 40, 62, 20, 80, 4, 10 },
	{ 3.00, -2.50, 1.24, 34, -18, 14, -46, 60, 40, 74, 10, 86, -4, 4 }, -- kopnięcie z gardą
	{ 3.14, -2.24, 1.42, 36, -26, 16, -40, 66, 40, 78, 8, 90, -8, 4 },
	{ 3.36, -2.00, 1.30, 34, -4, -10, -30, 24, 108, 70, 6, 60, 0, 4 },
	{ 3.62, -1.82, 0.88, 32, 12, -26, -36, 20, 112, 84, 0, 8, 0, 8 }, -- ląduje w wykroku …
	{ 3.80, -1.78, 0.82, 32, 16, 28, 90, 2, 2, -34, 20, 112, 0, 8 }, -- … i cios prosty: KIAI
	{ 4.24, -1.80, 0.83, 33, 15, 27, 90, 2, 4, -34, 20, 112, -4, 8 },
	{ 4.72, -1.85, 0.92, 36, 8, 24, 36, -34, 20, -30, 24, 100, 0, 8 }, -- gol: łapa rusza z lewego biodra …
	{ 5.02, -1.85, 1.14, 36, -8, 6, 160, -14, 4, -26, 26, 100, 0, 18 },
	{ 5.34, -1.85, 1.08, 38, -4, -18, 60, 108, 4, -20, 30, 90, -6, 12 }, -- … i rysuje łuk tęczy
	{ 5.56, -1.85, 0.80, 40, 18, 0, -40, 40, 40, -40, 40, 40, 0, 2 },
	{ 5.84, -1.85, 1.20, 42, -12, 0, 150, 44, 8, 150, 44, 8, 0, 12 }, -- skok z obrotem
	{ 6.14, -1.85, 1.12, 44, -6, 0, 130, 60, 10, 130, 60, 10, 0, 10 },
	{ 6.34, -1.85, 0.92, 46, 6, 0, 40, 96, 30, 40, 96, 30, 0, 8 }, -- ląduje na jednej nodze
	{ 6.56, -1.85, 1.16, 48, -6, 0, 60, 122, 34, 60, 122, 34, 0, 10 }, -- żuraw: łapy jak skrzydła
	{ 7.12, -1.85, 1.14, 48, -5, 0, 56, 128, 38, 56, 128, 38, 4, 10 },
	{ 7.44, -1.85, 1.02, 44, 8, 0, 30, 50, 30, 30, 50, 30, 0, 4 },
	{ 8.06, -3.40, 0.93, 42, 15, -8, 18, 66, 18, -22, 54, 18, 4, 0 },
	{ 8.44, -4.60, 1.00, 44, 6, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.11, 46, -5, 4, 160, 32, 8, 4, 20, 30, 6, 8 }, -- piłka u nóg, łapa w górę
	{ 9.02, -4.60, 1.09, 45, 2, 1, 40, 14, 40, 8, 14, 24, 6, 0 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 1.06, -4.42, 0.29, 28 }, { 1.22, -4.30, 0.29, 20 }, { 2.36, -4.30, 0.29, 16 }, { 2.52, -3.50, 0.66, 8 }, { 2.70, -2.60, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.50, 0 }, { 3.40, -2.02, 0.46, 0 }, { 3.60, -1.36, 0.29, 0 },
	{ 5.46, -1.36, 0.29, 0 }, { 5.66, -2.10, 0.32, 10 }, { 6.16, -2.06, 0.36, 20 }, { 6.32, -1.92, 0.29, 30 }, { 7.60, -1.92, 0.29, 20 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 1.06, -4.86, 0.29, 52 }, { 1.24, -5.26, 0.29, 44 }, { 2.30, -5.26, 0.29, 40 },
	{ 2.44, -5.02, 0.74, 30 }, { 2.62, -4.46, 0.96, 12 }, { 2.80, -3.54, 0.92, 4 }, -- noga z rozmachem idzie do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.56, 1.44, 0 }, { 3.46, -2.10, 0.70, 6 }, { 3.62, -2.72, 0.29, 34 },
	{ 5.46, -2.72, 0.29, 34 }, { 5.68, -1.70, 0.44, 20 }, { 6.16, -1.60, 0.60, 20 }, { 6.36, -1.42, 0.86, 24 }, { 6.60, -1.40, 1.30, 24 }, { 7.12, -1.40, 1.28, 24 }, { 7.34, -1.48, 0.29, 40 }, { 7.60, -1.48, 0.29, 40 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
local WIR = { { 5.58, 0 }, { 6.28, 360 } } -- obrót w skoku: cały kotek kręci się wokół siebie (stopnie)
if not Czas.GOL then -- obrona: klęka, bije pięścią w murawę, wstaje i kłania się bramkarzowi
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.25, {
		{ 4.62, -1.85, 1.02, 36, 2, 0, 60, 40, 90, 60, 40, 90, -6, 8 },
		{ 4.92, -1.85, 1.08, 36, -8, 0, 128, -10, 104, 128, -10, 104, 0, 14 }, -- łapy na głowie
		{ 5.20, -1.85, 1.04, 36, -2, 0, 124, -8, 108, 124, -8, 108, -10, 2 },
		{ 5.60, -1.95, 0.62, 38, 28, 0, 40, 10, 30, 20, 14, 40, 0, -14 }, -- klęka
		{ 5.86, -1.95, 0.64, 38, 20, -14, 96, 14, 60, 24, 14, 44, 0, -10 },
		{ 5.98, -1.95, 0.60, 38, 36, 12, 30, 0, 10, 20, 14, 44, 0, -18 }, -- pięść w murawę
		{ 6.20, -1.95, 0.63, 38, 24, -10, 88, 12, 60, 24, 14, 44, 0, -12 },
		{ 6.34, -1.95, 0.60, 38, 36, 12, 30, 0, 10, 20, 14, 44, 0, -20 }, -- i jeszcze raz
		{ 6.84, -1.95, 0.60, 38, 34, 8, 26, 2, 12, 20, 14, 44, 4, -20 },
		{ 7.14, -1.85, 1.06, 38, 4, 0, 6, 10, 10, 6, 10, 10, 0, -4 }, -- wstaje
		{ 7.42, -1.85, 1.02, 34, 38, 0, 28, 6, 4, 28, 6, 4, 0, -10 }, -- ukłon dla bramkarza
		{ 7.66, -1.85, 1.02, 34, 36, 0, 27, 6, 4, 27, 6, 4, 0, -10 },
		{ 7.88, -2.10, 1.02, 40, 10, 0, 6, 12, 16, 4, 12, 16, 0, -8 },
		{ 8.30, -3.60, 0.99, 46, 12, 0, 12, 12, 16, -8, 12, 16, 4, -10 },
		{ 8.66, -4.60, 1.01, 46, 9, 0, 6, 12, 18, 8, 12, 18, 6, -8 },
		{ 9.02, -4.60, 1.08, 45, 5, 0, -4, 12, 20, 10, 12, 20, 6, -2 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 3.61, { { 6.90, -1.36, 0.29, 0 }, { 7.10, -1.70, 0.29, 6 }, { 7.84, -1.70, 0.29, 10 }, { 8.58, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 3.63, { { 6.94, -2.72, 0.29, 34 }, { 7.12, -1.92, 0.29, 24 }, { 7.80, -1.92, 0.29, 24 }, { 8.52, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
	WIR = { { 0, 0 }, { 1, 0 } }
end
-- podskoki: początek, koniec, wysokość
local SKOKI = if Czas.GOL then { { 3.06, 3.60, 0.75 }, { 5.60, 6.30, 1.9 } } else { { 3.06, 3.60, 0.75 } }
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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFB43C"), Enum.Material.Neon) })
		end
		else
		s.oczy, s.konce = {}, {}
		s.lancuch = dane == nil
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		for q = 1, if dane then 0 else 2 do -- dwa wiszące końce pasa, dłuższy i krótszy (tylko strzelec)
			local k = { bok = if q == 1 then 0.12 else -0.11, op = q * 0.7, cz = {} }
			local n = if q == 1 then 6 else 4
			for i = 1, n do
				k.cz[i] = klocek(V3(DL + 0.05, 0.20, 0.07) * skala, hex(if i == n then "8E93C4" elseif i % 2 == 0 then "D8DBF2" else "EEF0FC"))
			end
			s.konce[q] = k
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

function P:_wir(t, przod) -- obrót całego kotka wokół osi, która przechodzi przez jego środek
	local a = rad(klucze(WIR, t, 2) % 360)
	if a < 1e-3 then return CFrame.identity end
	local c = self.O + self.f * przod
	return CF(c) * CFrame.Angles(0, -a, 0) * CF(-c)
end
function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy); końce pasa pytają też o chwile wcześniejsze
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(1.9, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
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
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie. Zwraca prawą i lewą.
local function siega(t)
	local obie = 0.36 * gladko(0.58, 0.78, t) * (1 - gladko(1.04, 1.20, t)) + 0.40 * gladko(1.62, 1.76, t) * (1 - gladko(1.84, 2.00, t))
	local prawa = 0.42 * gladko(1.84, 2.00, t) * (1 - gladko(2.42, 2.54, t)) + 0.30 * gladko(3.70, 3.80, t) * (1 - gladko(4.3, 4.6, t))
	if Czas.GOL then
		prawa += 0.42 * gladko(4.72, 4.95, t) * (1 - gladko(5.36, 5.52, t)) + 0.36 * gladko(8.46, 8.66, t) * (1 - gladko(8.8, 9.0, t))
		obie += 0.30 * gladko(5.62, 5.84, t) * (1 - gladko(7.12, 7.40, t))
	end
	return obie + prawa, obie
end
-- Końce pasa: każdy człon idzie za biodrami sprzed coraz dawniejszej chwili, więc sam układa się w łuk. Długość jest stała.
-- `te` to czas efektu: czas kluczy prawie stoi podczas starcia, a pas ma dalej falować.
function P:_pas(t, wiatr, te)
	local K, W = self.k, 2 * pi / Czas.D
	local bio = {}
	for i = 0, 6 do bio[i] = self:_tulow(t - mix(0.012, 0.034, wiatr) * i) end
	for _, k in self.konce do
		local p = bio[0] * (V3(k.bok, 0.22, 0.70) * K)
		for i = 1, #k.cz do
			local s, tul = i / #k.cz, bio[i]
			local tyl = (tul.ZVector * V3(1, 0, 1)).Unit
			local bok = tyl:Cross(Vector3.yAxis)
			local fala = sin(te * W * 17 - i * 0.95 + k.op * 2.2)
			local cel = tul * (V3(k.bok, 0.22, 0.70) * K)
				+ (tyl * mix(0.45, 0.95, wiatr) + V3(0, mix(-0.90, 0.02, wiatr) + 0.10 * (k.op - 1), 0) + bok * (0.7 * k.bok)).Unit * (DL * K * i)
				+ V3(0, 0.16 * fala * s * K * mix(0.4, 1, wiatr), 0) + bok * ((0.12 * sin(te * W * 13 - i * 0.8 + k.op)) * s * K)
			local q = p + (cel - p).Unit * (DL * K)
			if q.Y < 0.2 then q = V3(q.X, 0.2, q.Z) end
			local x = (q - p).Unit
			k.cz[i].CFrame = L.W(CFrame.fromMatrix((p + q) / 2, x, (bok - x * bok:Dot(x)).Unit))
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
	self:_pas(t, 0.30 + 0.60 * gladko(2.3, 2.7, t) * (1 - gladko(3.9, 5.0, t)) + (if Czas.GOL then 0.6 * gladko(5.5, 5.8, t) * (1 - gladko(6.4, 7.0, t)) else 0), te % Czas.D)
	do -- zamknięte przy ukłonie i skupieniu, roześmiane po golu, po obronie smutne
		local z = max(gladko(0.10, 0.22, t) * (1 - gladko(0.58, 0.72, t)), if Czas.GOL then gladko(5.62, 5.80, t) * (1 - gladko(8.75, 8.95, t)) else max(0.45 * gladko(5.2, 5.6, t) * (1 - gladko(8.8, 9.1, t)), gladko(5.88, 5.96, t) * (1 - gladko(6.70, 6.90, t)), gladko(7.22, 7.36, t) * (1 - gladko(7.70, 7.86, t))))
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
	local sP, sL = siega(t)
	self:_reka(R, "Right", k[7], k[8], k[9], sP)
	self:_reka(R, "Left", k[10], k[11], k[12], sL)
	self:_dodatki(R, t, -16 * gladko(2.3, 2.6, t) * (1 - gladko(3.5, 3.9, t)) - 26 * (if Czas.GOL then 0 else gladko(5.0, 5.4, t) * (1 - gladko(8.8, 9.2, t))), 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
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
