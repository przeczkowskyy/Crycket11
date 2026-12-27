--!native
-- Strzelec Phantom Parade: rudy kot gracza w fioletowej yukacie, z opaską ze sznura i lampionem w lewej łapie (DaneKota.luau: modele/skille/duchy_kot.py).
-- Macha łapą do rytmu i zapala lampiony, kopie z krótkiego rozbiegu, wskakuje na pomost palankinu i prowadzi paradę: w siłowaniu wybija łapą „hej-ho”.
-- Po golu podskakuje razem z paradą. Po obronie opaska zjeżdża mu na oczy. Na palankinie jego miejsce liczy Parada.luau, dlatego cały kotek układa się od razu na boisku.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local Czas = require(script.Parent.Czas)
local Parada = require(script.Parent.Parada)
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
	{ 0.24, -4.60, 1.02, 24, 10, 0, 20, 20, 60, 30, 20, 60, 0, -6 },
	{ 0.44, -4.60, 1.16, -4, -8, 10, 150, 30, 10, 110, 40, 20, 0, 14 }, -- unosi lampion: zapala się pierwszy
	{ 0.72, -4.60, 1.06, -8, -4, -10, 170, 50, 6, 120, 60, 16, 0, 12 },
	{ 1.00, -4.60, 1.16, -8, -10, 10, 160, 20, 30, 128, 70, 12, 0, 16 }, -- wymachuje do rytmu
	{ 1.32, -4.60, 1.05, -8, -4, -12, 172, 60, 6, 122, 64, 16, 0, 12 },
	{ 1.64, -4.60, 1.16, -8, -10, 10, 160, 20, 30, 128, 70, 12, 0, 16 },
	{ 1.96, -4.60, 1.04, -8, -4, -12, 172, 60, 6, 122, 64, 16, 0, 12 },
	{ 2.20, -4.60, 0.94, -4, 14, 0, 60, 50, 40, 90, 50, 40, 0, 2 }, -- przykuca: wyskakuje palankin
	{ 2.40, -4.60, 0.96, -2, 12, 6, 10, 50, 40, 80, 50, 40, 0, 4 },
	{ 2.56, -4.10, 1.00, 0, 16, 14, -56, 30, 60, 66, 30, 60, 0, 8 }, -- rozbieg
	{ 2.74, -3.06, 1.04, 6, 12, -24, 52, 26, 60, 30, 60, 30, 4, 8 },
	{ 3.00, -2.50, 1.24, 8, -16, 14, -46, 84, 8, 76, 80, 10, -4, 4 }, -- kopnięcie
	{ 3.14, -2.00, 1.40, 6, -20, 14, 20, 80, 20, 100, 70, 20, -6, 4 },
	{ 3.34, -0.80, 1.22, 2, 0, 0, 120, 50, 20, 110, 50, 20, 0, 6 }, -- w powietrzu
	{ 3.56, 0.00, 0.90, 0, 16, 0, 70, 20, 40, 60, 30, 40, 0, 4 }, -- ląduje na pomoście
	{ 3.80, 0.00, 1.12, 0, 2, -6, 160, 24, 14, 60, 34, 60, 0, 10 },
	{ 4.10, 0.00, 1.08, 0, 4, 6, 140, 30, 40, 64, 34, 60, 0, 10 },
	{ 4.48, 0.00, 1.10, 0, 2, 0, 150, 26, 24, 62, 34, 60, 0, 8 },
	{ 4.60, 0.00, 1.12, 0, -10, -8, 176, 30, 6, 62, 34, 60, 0, 12 },
	{ 4.72, 0.00, 0.94, 0, 22, 8, 86, 10, 4, 70, 30, 40, 0, 2 }, -- naprzód!
	{ 5.00, 0.00, 1.02, 0, 4, 0, 60, 40, 60, 70, 40, 50, 0, 10 },
	{ 5.30, 0.00, 1.16, 0, -10, -10, 172, 40, 6, 130, 50, 16, 0, 14 }, -- obie łapy w górę, lampion się kołysze
	{ 5.70, 0.00, 1.06, 0, -4, 10, 150, 60, 20, 120, 66, 16, 0, 12 },
	{ 6.10, 0.00, 1.16, 0, -10, -10, 174, 36, 6, 132, 46, 16, 0, 14 },
	{ 6.50, 0.00, 1.06, 0, -4, 10, 150, 60, 20, 120, 66, 16, 0, 12 },
	{ 6.90, 0.00, 1.16, 0, -10, -8, 172, 36, 6, 130, 50, 16, 0, 14 },
	{ 7.60, 0.00, 0.90, 0, 18, 0, 20, 40, 40, 40, 40, 40, 0, 0 }, -- zeskakuje
	{ 7.96, -2.40, 1.14, 20, -6, 0, 70, 80, 10, 80, 70, 10, 4, 4 },
	{ 8.44, -4.60, 0.92, 44, 14, 0, 10, 50, 20, 40, 40, 20, 6, 0 },
	{ 8.70, -4.60, 1.14, 46, -6, 4, 14, 44, 70, 90, 30, 20, 6, 8 }, -- piłka u nóg, lampion w górze
	{ 9.02, -4.60, 1.12, 45, -2, 1, 12, 40, 60, 60, 26, 20, 6, 4 },
	{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.4, -4.42, 0.29, 20 }, { 0.56, -4.45, 0.40, 0 }, { 0.72, -4.50, 0.29, -8 }, { 2.26, -4.50, 0.29, -4 }, { 2.36, -4.10, 0.46, 4 }, { 2.46, -3.50, 0.29, 4 }, { 2.58, -3.42, 0.29, 0 }, { 2.70, -2.90, 0.56, 0 }, { 2.80, -2.60, 0.29, 0 }, { 2.98, -2.54, 0.32, 0 }, { 3.16, -1.90, 0.60, 0 },
	{ 3.32, -0.30, 0.56, 0 }, { 3.46, 0.26, 0.29, 6 }, { 7.56, 0.26, 0.29, 6 }, { 7.96, -2.30, 0.50, 14 }, { 8.40, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.44, -4.86, 0.29, 44 }, { 0.60, -4.80, 0.40, 10 }, { 0.76, -4.72, 0.29, -6 }, { 2.28, -4.72, 0.29, -6 }, { 2.44, -4.40, 0.70, 10 }, { 2.56, -3.90, 0.86, 8 }, { 2.70, -3.92, 0.94, 4 }, { 2.82, -3.50, 0.88, 4 }, -- z rozmachem do piłki
	{ 2.91, -2.65, 0.58, 0 }, { 3.00, -1.95, 0.74, 0 }, { 3.10, -1.50, 1.30, 0 }, { 3.20, -0.90, 1.30, 0 }, { 3.32, -0.50, 0.80, 0 }, { 3.46, -0.34, 0.29, 6 },
	{ 7.56, -0.34, 0.29, 10 }, { 7.96, -2.70, 0.50, 30 }, { 8.40, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 },
}
if not Czas.GOL then -- obrona: rzuca nim do przodu, opaska zjeżdża na oczy, opada; poprawia opaskę i zeskakuje
	local function od(tab, t0, nowe)
		while tab[#tab][1] > t0 do table.remove(tab) end
		for _, w in nowe do table.insert(tab, w) end
	end
	od(CIALO, 4.49, {
		{ 4.66, 0.00, 0.96, 0, 30, 0, 100, 60, 10, 90, 60, 10, 0, 10 }, -- wszystko się trzęsie
		{ 4.90, 0.00, 1.08, 0, -14, 0, 120, 80, 10, 110, 80, 10, 0, 4 },
		{ 5.20, 0.00, 1.02, 0, 4, 0, 120, 40, 86, 70, 40, 50, 0, 2 }, -- łapa do głowy
		{ 5.62, 0.00, 0.92, 0, 24, 0, 6, 8, 6, 30, 20, 20, 0, -20 }, -- opada, opaska zjeżdża na oczy
		{ 6.30, 0.00, 0.91, 0, 26, 0, 4, 8, 6, 26, 20, 20, 6, -22 },
		{ 6.62, 0.00, 1.02, 0, 8, -6, 150, 14, 62, 30, 24, 30, 0, -6 }, -- poprawia opaskę
		{ 6.92, 0.00, 1.10, 0, -4, -6, 160, 10, 52, 40, 30, 40, 0, 6 },
		{ 7.10, 0.00, 0.90, 4, 18, 0, 20, 40, 40, 40, 40, 40, 0, 0 }, -- zeskakuje
		{ 7.50, -2.60, 1.14, 24, -6, 0, 60, 70, 10, 70, 60, 10, 4, 4 },
		{ 7.94, -4.60, 0.92, 44, 14, 0, 10, 40, 20, 40, 30, 20, 6, 0 },
		{ 8.62, -4.60, 1.05, 46, 5, 0, 4, 14, 22, 24, 14, 22, 6, 0 },
		{ 9.40, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	od(LEWA, 7.0, { { 7.06, 0.26, 0.29, 6 }, { 7.50, -2.40, 0.50, 14 }, { 7.92, -4.42, 0.29, 28 }, { 9.4, -4.42, 0.29, 28 } })
	od(PRAWA, 7.0, { { 7.06, -0.34, 0.29, 10 }, { 7.50, -2.80, 0.50, 30 }, { 7.92, -4.86, 0.29, 52 }, { 9.4, -4.86, 0.29, 52 } })
end
-- (obrona) opaska (kość „Korona”): 0 na miejscu, 1 zsunięty na oczy
local function zsuw(t) return if Czas.GOL then 0 else (gladko(5.42, 5.66, t) + 0.12 * sin(26 * (t - 5.66)) * math.exp(-7 * max(0, t - 5.66)) * (if t > 5.66 then 1 else 0)) * (1 - gladko(6.62, 6.86, t)) end
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 2.52, 2.80, 0.30 } }
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- LATARENKA wisi pod lewą łapą i kołysze się z opóźnieniem; w spoczynku i na portrecie też
local HAK = nil
for _, k in DaneK.kosci do if k[1] == "Latarenka" then HAK = V3(k[3], k[4], k[5]) end end

local function hex(s) return Color3.fromHex(s) end
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot") or c.k:find("Latarenka")) then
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
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end end -- opaska trzyma się głowy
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
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(2.0, 2.2, t) * (1 - gladko(5.0, 5.3, t)))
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
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siegaL(t) return 0.34 * gladko(0.3, 0.5, t) * (1 - gladko(2.1, 2.3, t)) end
local function siega(t)
	local x = siegaL(t)
	if Czas.GOL then x += 0.70 * gladko(5.05, 5.25, t) * (1 - gladko(7.1, 7.5, t)) end
	return x
end

function P:_latarenka(R, te, buja)
	local reka = R.LeftHand
	local p = reka * ((HAK + V3(0, 0.12, 0) - self.st.LeftHand) * self.k)
	local f = R.UpperTorso.LookVector * V3(1, 0, 1)
	R.Latarenka = CF(p - Vector3.yAxis * (0.12 * self.k)) * CFrame.lookAlong(Vector3.zero, if f.Magnitude > 0.05 then f.Unit else self.f) * CFrame.Angles(buja * 0.26 * sin(6.1 * te), 0, buja * 0.34 * sin(7.3 * te + 0.8))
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
	L.naBoisku(function() self:_ustaw(te) end)
end
function P:_ustaw(te)
	local t = P.czas(te % Czas.D)
	local ziemia = self.O
	local O, fw, pr, j = Parada.kotek(te % Czas.D)
	self.O, self.f, self.r = O + Vector3.yAxis * (0.05 * j * sin(23 * te) * (1 - gladko(Czas.KON, Czas.KON + 0.3, te))), fw, pr
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	if te > Czas.KON and te < 10.4 then -- siłowanie: czas kluczy prawie stoi, więc rytm „hej-ho” dochodzi osobno
		local z, m = Parada.zryw(te), math.abs(sin(pi * Parada.krok(te)))
		k[7] += 26 * m - 60 * z -- wybija rytm, przy pchnięciu łapa leci do przodu
		k[9] += 30 * (1 - m) * (1 - z)
		k[10] += 40 * m
	end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	local zs = zsuw(t)
	R.Korona = R.Head * CF(V3(0.04 * zs, 1.5 - 0.42 * zs, -0.06 * zs) * K) * CFrame.Angles(rad(-6 * zs), 0, rad(10 * zs)) * CF(V3(0, -1.5, 0) * K)
	do -- roześmiane po golu; po obronie opadają
		local z = if Czas.GOL then gladko(5.1, 5.3, t) * (1 - gladko(7.0, 7.3, t)) + gladko(8.3, 8.5, t) * (1 - gladko(8.9, 9.1, t)) else max(gladko(4.62, 4.72, t) * (1 - gladko(4.9, 5.1, t)), 0.45 * gladko(5.5, 5.7, t) * (1 - gladko(6.7, 6.9, t)))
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
	self:_latarenka(R, te, 0.35 + 0.65 * gladko(0.3, 0.7, te) * (1 - 0.7 * gladko(15, 15.7, te)))
	self:_dodatki(R, t, -10 * j * (1 - gladko(Czas.KON, Czas.KON + 0.5, te)) - 24 * (if Czas.GOL then 0 else gladko(5.4, 5.6, t) * (1 - gladko(6.7, 7.0, t))), -34) 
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
		local lot = if i == 1 then gladko(2.50, 2.74, t) * (1 - gladko(3.24, 3.40, t)) else 0
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lot)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lot)) * CFrame.Angles(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon, self.dlonL = R.RightHand * V3(0, -0.12 * K, 0), R.LeftHand * V3(0, -0.12 * K, 0) -- (na boisku)
	self.O = ziemia
end
return P
