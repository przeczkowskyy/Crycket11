--!native
-- Strzelec Frost Comet: rudy kot gracza w zimowej kurtce (DaneKota.luau: modele/skille/lod_kot.py) jeździ po boisku jak łyżwiarz.
-- Chucha w łapy, tupie w murawę, ślizga się do piłki i po kopnięciu robi piruet. Po golu: podwójny obrót w skoku i ukłon. Po obronie: trzęsie się z zimna i kicha.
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
local DL = 0.36 -- długość członu szalika
P.SKALA = 1.6

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
P.TUP = 1.44 -- chwila sceny, w której łapa uderza w murawę (klucz 1.37)
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.28, -4.60, 1.13, 42, -6, 0, 24, 46, 30, 24, 46, 30, 0, 8 }, -- wdech
	{ 0.62, -4.60, 1.02, 40, 12, 0, 76, -18, 96, 76, -18, 96, 0, -12 }, -- chucha w łapy
	{ 0.80, -4.62, 1.04, 40, 8, 0, 70, -14, 92, 72, -16, 94, 0, -8 },
	{ 1.06, -4.70, 1.16, 38, -13, -14, 160, 34, 8, 54, 66, 14, 0, 10 }, -- staje na jednej nodze, prawa łapa w górze
	{ 1.18, -4.66, 1.20, 37, -15, -16, 168, 34, 6, 58, 70, 14, 0, 12 },
	{ 1.37, -4.12, 0.84, 34, 24, 16, -24, 42, 20, -50, 54, 16, 0, 12 }, -- TUP
	{ 1.60, -4.10, 0.81, 34, 27, 14, -34, 48, 20, -56, 56, 16, 0, 18 },
	{ 1.86, -4.56, 0.98, 28, 14, 2, -30, 40, 34, -34, 40, 34, 0, 10 },
	{ 2.08, -4.86, 0.90, 22, 26, 12, -66, 32, 12, -58, 34, 12, 0, 18 }, -- pochyla się jak łyżwiarz, łapy za plecami
	{ 2.40, -4.10, 0.92, 16, 30, -12, -82, 24, 8, -66, 40, 8, 0, 24 }, -- ślizg na lewej nodze
	{ 2.72, -3.06, 1.00, 26, 10, -26, -74, 62, 8, 44, 74, 10, 4, 10 },
	{ 3.00, -2.50, 1.24, 34, -16, 12, -40, 86, 8, 62, 84, 8, -4, 4 }, -- kopnięcie
	{ 3.14, -2.24, 1.42, 36, -23, 14, -26, 90, 8, 66, 92, 8, -8, 4 },
	{ 3.34, -2.00, 1.34, 36, -6, 4, 66, -20, 108, 66, -20, 108, 0, 4 }, -- piruet: łapy przy sobie
	{ 3.66, -1.86, 1.10, 36, 0, 0, 72, -24, 110, 72, -24, 110, 0, 2 },
	{ 3.88, -1.82, 0.88, 36, 15, 0, 26, 76, 8, 26, 76, 8, -4, 8 }, -- lądowanie z rozłożonymi łapami
	{ 4.20, -1.85, 1.04, 38, 2, -10, 104, 14, 6, -20, 50, 30, -8, 8 }, -- wskazuje bramkę
	{ 4.72, -1.85, 0.84, 36, 17, 0, -40, 40, 30, -40, 40, 30, -6, 6 }, -- gol: ugina kolana …
	{ 5.02, -1.85, 1.14, 40, -3, 0, 72, -26, 112, 72, -26, 112, 0, 6 }, -- … i kręci w powietrzu dwa obroty
	{ 5.56, -1.85, 1.12, 40, -2, 0, 74, -26, 112, 74, -26, 112, 0, 4 },
	{ 5.84, -1.85, 0.84, 44, 13, 0, 58, 90, 6, 58, 90, 6, 0, 10 }, -- ląduje
	{ 6.18, -1.85, 1.08, 48, -9, 0, 160, 54, 6, 160, 54, 6, 4, 12 },
	{ 6.52, -1.85, 1.07, 48, -8, 0, 156, 58, 6, 156, 58, 6, -4, 12 },
	{ 6.88, -1.85, 0.98, 52, 40, 8, 72, -32, 84, -46, 42, 10, 0, 14 }, -- ukłon
	{ 7.16, -1.85, 0.98, 52, 40, 8, 72, -32, 84, -46, 42, 10, 0, 14 },
	{ 7.50, -1.85, 1.02, 44, 6, 0, 30, 60, 10, 30, 60, 10, 0, 4 },
	{ 8.06, -3.40, 0.93, 42, 15, -8, 18, 76, 8, -22, 64, 8, 4, 0 }, -- odjeżdża tyłem na miejsce
	{ 8.44, -4.60, 1.00, 44, 6, 0, 10, 40, 20, 10, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.11, 46, -5, 4, 160, 32, 8, 4, 20, 30, 6, 8 }, -- piłka u nóg, łapa w górę
	{ 9.02, -4.60, 1.09, 45, 2, 1, 40, 14, 40, 8, 14, 24, 6, 0 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 1.96, -4.42, 0.29, 28 }, { 2.12, -4.36, 0.29, 14 }, { 2.80, -2.64, 0.29, 2 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -2.40, 0.50, 0 }, { 3.40, -2.12, 0.42, 0 }, { 3.66, -2.05, 0.34, 0 }, { 3.82, -2.22, 0.29, 0 },
	{ 4.98, -2.22, 0.29, 0 }, { 5.20, -2.02, 0.34, 20 }, { 5.60, -2.02, 0.34, 20 }, { 5.80, -2.20, 0.29, 30 }, { 6.60, -2.20, 0.29, 30 }, { 7.60, -2.20, 0.29, 20 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.80, -4.86, 0.29, 52 }, { 1.04, -4.66, 1.06, 26 }, { 1.20, -4.46, 1.16, 14 }, { 1.37, -3.62, 0.29, 6 }, { 1.70, -3.62, 0.29, 6 }, { 1.88, -4.30, 0.52, 24 }, { 2.06, -4.96, 0.29, 56 },
	{ 2.20, -5.06, 0.34, 60 }, { 2.42, -5.06, 0.92, 36 }, { 2.62, -4.62, 1.10, 14 }, { 2.80, -3.54, 0.88, 4 }, -- noga zostaje z tyłu jak u łyżwiarza i z rozmachem idzie do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.58, 1.46, 0 }, { 3.20, -1.48, 1.80, 0 }, { 3.32, -1.52, 1.40, 0 }, { 3.48, -1.70, 0.62, 0 }, { 3.66, -1.72, 0.38, 0 }, { 3.82, -1.34, 0.29, 14 },
	{ 4.98, -1.34, 0.29, 14 }, { 5.20, -1.72, 0.40, 20 }, { 5.60, -1.72, 0.40, 20 }, { 5.80, -1.40, 0.29, 58 }, { 6.60, -1.40, 0.29, 58 }, { 7.60, -1.40, 0.29, 40 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
local WIR = { { 3.14, 0 }, { 3.80, 360 }, { 4.97, 360 }, { 5.72, 1080 } } -- piruety: cały kotek kręci się wokół siebie (stopnie)
if not Czas.GOL then -- obrona: przytula się i trzęsie, kicha, kręci głową i odjeżdża skulony
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.21, {
		{ 4.72, -1.85, 1.03, 36, 8, 0, 20, 24, 50, -14, 30, 40, -8, 6 },
		{ 5.06, -1.85, 1.06, 36, -4, 0, 24, 40, 30, 24, 40, 30, -6, 6 },
		{ 5.42, -1.85, 0.97, 38, 17, 0, 78, -28, 104, 72, -28, 110, 0, -8 }, -- zimno!
		{ 6.62, -1.85, 0.96, 40, 19, 0, 80, -28, 106, 74, -28, 110, 4, -10 },
		{ 6.94, -1.85, 1.12, 40, -15, 0, 46, 34, 70, 46, 34, 70, 0, 26 }, -- zaraz kichnie …
		{ 7.08, -1.85, 0.85, 40, 36, 0, -24, 34, 24, -24, 34, 24, 0, -14 }, -- … a psik
		{ 7.34, -1.85, 0.96, 41, 16, 0, 10, 12, 16, 10, 12, 16, -14, -12 },
		{ 7.56, -1.85, 1.00, 42, 13, 0, 8, 10, 12, 8, 10, 12, 14, -12 },
		{ 7.80, -1.85, 0.99, 44, 14, 0, 76, -26, 104, 72, -26, 108, -4, -10 },
		{ 8.24, -3.24, 0.97, 46, 15, 0, 76, -26, 104, 72, -26, 108, 4, -10 },
		{ 8.62, -4.60, 0.97, 46, 13, 0, 70, -22, 100, 66, -22, 104, 6, -8 },
		{ 9.00, -4.60, 1.07, 45, 6, 0, 24, 4, 56, 20, 6, 50, 6, -3 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 3.83, { { 7.84, -2.22, 0.29, 0 }, { 8.58, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 3.83, { { 7.76, -1.34, 0.29, 14 }, { 8.50, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
	od(WIR, 3.81, {})
end
local function dreszcz(t) return if Czas.GOL then 0 else gladko(5.2, 5.5, t) * (1 - gladko(6.55, 6.8, t)) + 0.6 * gladko(7.7, 7.9, t) * (1 - gladko(8.4, 8.8, t)) end -- 0–1: jak mocno się trzęsie
-- podskoki: początek, koniec, wysokość
local SKOKI = if Czas.GOL then { { 3.08, 3.84, 0.75 }, { 4.92, 5.78, 1.9 } } else { { 3.08, 3.84, 0.75 } }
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
		for q = 1, if dane then 0 else 2 do -- dwa luźne końce szalika, długi i krótki (tylko strzelec)
			local k = { bok = if q == 1 then 0.34 else -0.16, op = q * 0.7, cz = {} }
			local n = if q == 1 then 9 else 5
			for i = 1, n do
				k.cz[i] = klocek(V3(DL + 0.07, if q == 1 then 0.62 else 0.44, 0.17) * skala, hex(if i == n then "F4F8FF" elseif i % 2 == 0 then "2FA0E4" else "56C8F4"))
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
function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy); szalik pyta też o chwile wcześniejsze
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(1.9, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local dr = dreszcz(t)
	local mied = self:_wir(t, k[2]) * CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	k[6] += 5 * dr * sin(t * 74)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t)
	local x = 0.42 * gladko(0.86, 1.04, t) * (1 - gladko(1.24, 1.36, t)) + 0.35 * gladko(3.9, 4.15, t) * (1 - gladko(4.3, 4.6, t))
	if Czas.GOL then x += 0.36 * gladko(5.9, 6.15, t) * (1 - gladko(6.55, 6.8, t)) + 0.36 * gladko(8.46, 8.66, t) * (1 - gladko(8.8, 9.0, t)) end
	return x
end
-- Szalik: każdy człon idzie za karkiem sprzed coraz dawniejszej chwili, więc sam układa się w łuk. Długość jest stała.
-- `te` to czas efektu: czas kluczy prawie stoi podczas starcia, a szalik ma dalej falować.
function P:_szalik(t, wiatr, te)
	local K, W = self.k, 2 * pi / Czas.D
	local kark = {}
	for i = 0, 9 do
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
	self:_szalik(t, 0.45 + 0.55 * gladko(2.0, 2.6, t) * (1 - gladko(4.6, 5.6, t)), te % Czas.D)
	do -- zamknięte przy chuchaniu, roześmiane po golu, po obronie zmarznięte i zaciśnięte przy kichnięciu
		local z = max(gladko(0.44, 0.56, t) * (1 - gladko(0.80, 0.92, t)), if Czas.GOL then gladko(5.72, 5.88, t) * (1 - gladko(8.75, 8.95, t)) else max(0.5 * dreszcz(t), gladko(6.84, 6.94, t) * (1 - gladko(7.16, 7.34, t)), 0.4 * gladko(7.2, 7.4, t) * (1 - gladko(8.8, 9.1, t))))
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
	self:_reka(R, "Left", k[10], k[11], k[12], if Czas.GOL then 0.36 * gladko(5.9, 6.15, t) * (1 - gladko(6.55, 6.8, t)) else 0)
	self:_dodatki(R, t, -16 * gladko(2.1, 2.5, t) * (1 - gladko(3.3, 3.8, t)) - 24 * (if Czas.GOL then 0 else gladko(5.2, 5.5, t) * (1 - gladko(8.8, 9.2, t))), 20 * gladko(2.6, 3.1, t) * (1 - gladko(3.4, 4.2, t)))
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
