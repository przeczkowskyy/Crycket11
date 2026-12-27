--!native
-- Strzelec Infinite Dream: rudy kot gracza w gwiaździstej piżamie i szlafmycy (DaneKota.luau: modele/skille/sen_kot.py).
-- Ziewa, zasypia na stojąco, unosi się nad murawę i kopie przez sen. Ani razu nie otwiera oczu.
-- Po golu śpi na siedząco blisko kamery (miejsce daje Strzal.luau: P.SCENA), a gdy świat złoży się do bramki, budzi się i ziewa. Po obronie budzi się zdziwiony i zasmucony.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local Czas = require(script.Parent.Czas)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt, exp = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt, math.exp
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6
local GOL = Czas.GOL
local TE = if GOL then Czas.U2 else Czas.SM

P.DLUGOSC = 16
function P.czas(t) return t end -- klucze są w czasie sceny
P.SCENA = nil -- (gol) { O, przód, prawo } na boisku: tam kotek śpi, gdy nad bramką składa się świat
local OD, DO = 6.5, 14.75
P.BUDZI = 13.30 -- (gol) od tej chwili się budzi; ustawia Strzal.luau
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
	{ 0.26, -4.50, 1.08, 40, 6, 0, 10, 30, 30, 10, 20, 30, 0, -6 },
	{ 0.55, -4.30, 1.13, 150, -6, 0, 60, 40, 80, 10, 90, 20, 0, 4 },
	{ 0.85, -4.30, 1.16, 186, -14, 8, 116, -6, 74, 6, 150, 10, 0, 22 }, -- ziewa: łapa przy pyszczku, druga w górę
	{ 1.20, -4.30, 1.16, 192, -15, 10, 120, -8, 78, 4, 156, 8, 0, 25 },
	{ 1.45, -4.30, 1.10, 194, -2, 0, 30, 14, 30, 6, 40, 30, 0, 6 },
	{ 1.68, -4.30, 1.04, 194, 9, 0, 4, 8, 8, 4, 8, 8, 0, -24 }, -- głowa opada
	{ 1.80, -4.30, 1.08, 194, 4, 0, 6, 10, 10, 6, 10, 10, 0, -8 }, -- podrywa się …
	{ 1.98, -4.30, 1.08, 192, 2, 0, 6, 24, 10, 6, 24, 10, 4, -14 }, -- … i zasypia na dobre
	{ 2.25, -4.24, 1.12, 176, -12, 0, 4, 70, 8, 4, 70, 8, 8, 6 }, -- unosi się z rozłożonymi łapami
	{ 2.50, -4.10, 1.14, 120, -14, 0, 0, 82, 6, 0, 82, 6, 8, 8 },
	{ 2.78, -3.40, 1.12, 40, -10, -26, 40, 70, 20, -50, 60, 20, 0, 0 }, -- rozmach przez sen
	{ 3.00, -2.70, 1.22, 14, -18, 12, -40, 84, 8, 60, 80, 10, 0, -6 },
	{ 3.10, -2.50, 1.26, 10, -24, 16, -44, 90, 8, 70, 86, 8, 0, -8 }, -- kopnięcie
	{ 3.32, -2.36, 1.22, 4, -20, 10, -20, 90, 8, 40, 86, 8, 0, -4 },
	{ 3.80, -2.30, 1.12, 0, -8, 0, 0, 60, 10, 0, 60, 10, 0, -14 },
	{ 4.60, -2.30, 1.08, 0, 6, 0, 4, 14, 14, 4, 14, 14, 0, -18 },
	{ 6.50, -2.30, 1.08, 0, 6, 0, 4, 14, 14, 4, 14, 14, 0, -18 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 0 }, { 0.18, -4.42, 0.29, 20 }, { 0.36, -4.40, 0.46, 90 }, { 0.55, -4.30, 0.29, 160 }, { 2.05, -4.30, 0.29, 194 }, { 2.4, -4.20, 0.36, 150 }, { 2.7, -3.40, 0.40, 40 }, { 3.0, -2.90, 0.34, 6 }, { 3.6, -2.30, 0.34, 0 }, { 4.4, -2.20, 0.29, 0 }, { 6.5, -2.20, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 0 }, { 0.10, -4.86, 0.29, 0 }, { 0.30, -4.60, 0.46, 80 }, { 0.48, -4.36, 0.29, 170 }, { 2.05, -4.36, 0.29, 194 }, { 2.4, -4.50, 0.50, 130 }, { 2.62, -4.60, 0.84, 40 }, { 2.80, -4.20, 0.96, 8 }, { 2.94, -3.10, 0.60, 0 },
	{ 3.02, -2.30, 0.72, 0 }, { 3.10, -1.80, 1.20, 0 }, { 3.20, -1.60, 1.62, 0 }, { 3.36, -1.70, 1.40, 0 }, { 3.70, -1.98, 0.60, 4 }, { 4.2, -2.40, 0.29, 10 }, { 6.5, -2.40, 0.29, 10 },
}
local UNOSI = { { 1.88, 0 }, { 2.45, 1.25 }, { 2.80, 1.45 }, { 3.10, 1.30 }, { 3.55, 1.0 }, { 4.4, 0 } } -- wysokość lotu we śnie
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if GOL then -- siedzi i śpi, a przód pokazuje kamerze; budzi się dopiero, gdy świat zniknął w bramce
	local B = P.BUDZI
	dodaj(CIALO, {
		{ 6.51, 0, 0.50, 0, 8, 0, 14, 10, 22, 14, 10, 22, 0, -20 }, { 7.00, 0, 0.50, 0, 9, 0, 14, 10, 22, 14, 10, 22, 0, -22 },
		{ TE - 0.05, 0, 0.50, 0, 9, 0, 14, 10, 22, 14, 10, 22, 0, -22 }, { TE + 0.16, 0, 0.62, 0, 0, 0, 20, 30, 30, 20, 30, 30, 0, -8 }, -- huk podrzuca go, ale śpi dalej
		{ TE + 0.42, 0, 0.50, 0, 10, 0, 14, 10, 22, 14, 10, 22, 6, -22 }, { TE + 1.1, 0, 0.51, 0, 7, 0, 14, 10, 22, 14, 10, 22, 6, -18 }, { B - 0.28, 0, 0.50, 0, 10, 0, 14, 10, 22, 14, 10, 22, 4, -23 },
		{ B - 0.05, 0, 0.56, 0, -2, 0, 40, 30, 60, 40, 30, 60, 0, 6 },
		{ B + 0.28, 0, 0.62, 0, -14, 0, 146, 34, 78, 146, 34, 78, 0, 24 }, -- WIELKIE ZIEWNIĘCIE: obie łapy przy policzkach
		{ B + 0.70, 0, 0.62, 0, -16, 0, 156, 40, 60, 156, 40, 60, 0, 26 }, { B + 0.95, 0, 0.56, 0, -4, 0, 60, 40, 50, 60, 40, 50, 4, 4 },
		{ B + 1.2, 0, 0.56, 0, 0, 0, 30, 20, 40, 30, 20, 40, 6, 6 }, { 14.70, 0, 0.60, 0, 2, 0, 20, 16, 30, 20, 16, 30, 4, 2 },
		{ 14.76, -4.40, 1.08, 0, 5, 0, 20, 14, 30, 20, 14, 30, 0, 0 }, { 16, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
	})
	dodaj(LEWA, { { 6.51, 0.86, 0.34, 8 }, { 14.70, 0.86, 0.34, 8 }, { 14.76, -4.42, 0.29, 0 }, { 16, -4.42, 0.29, 0 } })
	dodaj(PRAWA, { { 6.51, 0.86, 0.34, -8 }, { 14.70, 0.86, 0.34, -8 }, { 14.76, -4.86, 0.29, 0 }, { 16, -4.86, 0.29, 0 } })
else
	dodaj(CIALO, {
		{ 11.6, -2.30, 1.08, 0, 6, 0, 4, 14, 14, 4, 14, 14, 0, -18 }, { 11.9, -2.30, 1.16, 0, -6, 0, 30, 60, 50, 30, 60, 50, 0, 10 }, -- budzi się
		{ 12.3, -2.30, 1.10, 8, 0, 0, 122, 20, 96, 122, 20, 96, 10, 0 }, { 12.9, -2.30, 1.10, 8, 2, 0, 124, 22, 100, 124, 22, 100, -10, -2 }, -- przeciera oczy
		{ 13.4, -2.30, 0.98, 10, 16, 0, 4, 8, 8, 4, 8, 8, 0, -20 }, { 14.4, -2.60, 1.00, 10, 14, 0, 4, 8, 8, 4, 8, 8, 4, -18 },
		{ 15.2, -4.50, 1.08, 4, 5, 0, 6, 12, 20, 6, 12, 20, 0, -4 }, { 16, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
	})
	dodaj(LEWA, { { 14.3, -2.20, 0.29, 0 }, { 14.7, -3.3, 0.46, 0 }, { 15.1, -4.42, 0.29, 0 }, { 16, -4.42, 0.29, 0 } })
	dodaj(PRAWA, { { 14.6, -2.40, 0.29, 4 }, { 15.0, -3.8, 0.46, 0 }, { 15.4, -4.86, 0.29, 0 }, { 16, -4.86, 0.29, 0 } })
end
local function podskok(t) return if t < 4.4 then max(0, klucze(UNOSI, t, 2)) + 0.10 * sin(4.4 * t) * gladko(2.0, 2.4, t) * (1 - gladko(3.6, 4.2, t)) else 0 end
local function sen(t) -- 0–1: śpi (czub szlafmycy unosi się, uszy opadają)
	return gladko(1.5, 1.9, t) * (1 - (if GOL then gladko(P.BUDZI - 0.2, P.BUDZI, t) else gladko(11.7, 11.9, t)))
end
local function zamkniete(t)
	local z = max(gladko(0.50, 0.75, t), 0)
	if GOL then return z * (1 - 0.72 * gladko(P.BUDZI + 0.86, P.BUDZI + 1.0, t) * (1 - gladko(P.BUDZI + 1.18, P.BUDZI + 1.24, t) * (1 - gladko(P.BUDZI + 1.30, P.BUDZI + 1.38, t)))) * (1 - gladko(14.8, 15, t)) end
	return z * (1 - gladko(11.75, 11.88, t) + gladko(12.2, 12.32, t) * (1 - gladko(12.9, 13.05, t)) + 0.45 * gladko(13.2, 13.4, t) * (1 - gladko(14.6, 15, t)))
end
local function ziew(t) -- 0–1: jak szeroko otwarty jest pyszczek
	local z = gladko(0.60, 0.85, t) * (1 - gladko(1.26, 1.44, t))
	z = max(z, 0.30 * gladko(2.0, 2.3, t) * (1 - gladko(4.6, 5, t)) * (0.7 + 0.3 * sin(3.2 * t))) -- chrapie
	if GOL then
		z = max(z, 0.30 * gladko(6.4, 6.6, t) * (1 - gladko(P.BUDZI - 0.3, P.BUDZI - 0.1, t)) * (0.6 + 0.4 * sin(3.2 * t)))
		z = max(z, gladko(P.BUDZI, P.BUDZI + 0.25, t) * (1 - gladko(P.BUDZI + 0.72, P.BUDZI + 0.92, t)))
	end
	return z
end

local function hex(s) return Color3.fromHex(s) end
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	s.spi = Dane == DaneK -- strzelec, a nie bramkarz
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
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFC23C"), Enum.Material.Neon) })
		end
		else
		s.oczy = {}
		if s.spi then s.pysk = { m = klocek(V3(0.3, 0.3, 0.05), hex("7A1F36")), j = klocek(V3(0.2, 0.1, 0.05), hex("FF8FA6")) } end -- otwarty pyszczek z językiem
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
	if self.spi then self:_czub(R, t) end
	if ogon then
		local w = 2 * pi / P.DLUGOSC
		R.Tail = R.LowerTorso * self:_od("LowerTorso", "Tail") * CFrame.Angles(rad(6 * sin(t * w * 6)), rad(14 * sin(t * w * 6 + 0.6) + ogon), 0)
		R.TailTip = R.Tail * self:_od("Tail", "TailTip") * CFrame.Angles(rad(9 * sin(t * w * 6 - 0.7)), 0, rad(12 * sin(t * w * 6 - 0.4)))
	end
end
function P:_reka(R, n, przod, bok, lok, wyd, skr) -- wyd: o ile ręka się wyciąga (bramkarz w paradzie), skr: o ile przedramię zgina się do środka
	wyd = (wyd or 0) * self.k
	local z = if n == "Right" then 1 else -1
	local bark = R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm") * CFrame.Angles(rad(przod), 0, rad(z * bok))
	R[n .. "UpperArm"] = bark
	R[n .. "LowerArm"] = bark * CF(0, -0.55 * wyd, 0) * self:_od(n .. "UpperArm", n .. "LowerArm") * CFrame.Angles(0, rad(z * (skr or 0)), 0) * CFrame.Angles(rad(lok), 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.45 * wyd, 0) * self:_od(n .. "LowerArm", n .. "Hand") * CFrame.Angles(rad(lok * 0.15), 0, 0)
end

-- CZUB SZLAFMYCY: trzy człony na zawiasach. Zwisa na lewy bok głowy, spóźnia się za jej ruchem, a we śnie unosi się i faluje.
local HAK = V3(0, DaneK.kosci[#DaneK.kosci][4], DaneK.kosci[#DaneK.kosci][5])
function P:_czub(R, t)
	local K, g = self.k, R.Head.Rotation
	local p = R.Head * ((HAK - self.st.Head) * K)
	local s = if self.pow then 0 else sen(t)
	for i, dl in DaneK.czlony do
		local fala = sin((if self.pow then 2.1 else 2.6) * t - 0.9 * i)
		local g2 = if self.gl then self.gl:Lerp(g, 0.45 ^ i) else g -- (gl) obrót głowy sprzed chwili
		local wGlowie = g2 * (({ V3(-0.86, 0.42, 0.10), V3(-1, -0.18, 0.05), V3(-0.55, -0.9, 0) })[i] + V3(0, 0.10 * fala, 0.16 * fala))
		local d = (wGlowie + Vector3.yAxis * (({ 0.0, -0.45, -1.0 })[i] * (1 - s) + ({ 0.6, 0.75, 0.55 })[i] * s * (0.7 + 0.3 * fala))).Unit
		local przodG = g2.ZVector
		local bok = przodG - d * przodG:Dot(d)
		bok = if bok.Magnitude > 0.05 then bok.Unit else Vector3.xAxis
		R["Peleryna" .. i] = CFrame.fromMatrix(p, (-d):Cross(bok), -d, bok)
		p += d * (dl * K)
	end
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local spi = self.spi -- strzelec śpi także na planszy: powieki zamknięte, spokojny łuk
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
		if spi then
			p.lid.Size = V3(0.42, 0.52, 0.04) * self.k
			p.lid.CFrame = gl * CF(V3(p.x, 0.11, -0.835) * self.k)
			p.rz.Size = V3(0.40, 0.075, 0.05) * self.k
			p.rz.CFrame = gl * CF(V3(p.x, -0.06 + 0.012 * sin(1.6 * t), -0.842) * self.k) * CFrame.Angles(0, 0, rad(if p.x > 0 then -7 else 7))
			p.sw.Transparency = 1
			continue
		end
		local h = mix(0.50, 0.10 + 0.13 * zmruz, otw)
		p.lid.Size = V3(0.42, h, 0.04) * self.k
		p.lid.CFrame = gl * CF(V3(p.x, 0.37 - h / 2, -0.835) * self.k)
		p.rz.CFrame = gl * CF(V3(p.x, 0.37 - h, -0.838) * self.k) * CFrame.Angles(0, 0, rad(if p.x > 0 then 7 + 9 * zmruz else -7 - 9 * zmruz) * otw)
		p.sw.Size = V3(0.22, 0.09 * max(0.05, otw), 0.02) * self.k
		p.sw.CFrame = gl * CF(V3(p.x, -0.03, -0.80 - 0.02 * otw) * self.k)
	end
	self:_poloz(R)
end

function P:_tulow(t) -- miednica i tułów w chwili t
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 8)
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.02 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od + 9 * sen(t) * sin(1.6 * t)))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie sięga pyszczka ani zza dużej głowy
local function siega(t)
	local x = 0.30 * gladko(0.55, 0.8, t) * (1 - gladko(1.3, 1.5, t))
	if GOL then x += 0.34 * gladko(P.BUDZI, P.BUDZI + 0.25, t) * (1 - gladko(P.BUDZI + 0.75, P.BUDZI + 0.95, t)) end
	return x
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
	local s, t = P.SCENA, te % Czas.D
	if not (GOL and s and t > OD and t < DO) then return self:_ustaw(te) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(te) end)
	self.O, self.f, self.r = O, f, r
end
function P:_ustaw(te)
	local t = te % Czas.D
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	do -- obrót głowy sprzed chwili: czub szlafmycy za nią nie nadąża
		local t0 = max(0, t - 0.12)
		if GOL and t > OD then t0 = max(OD + 0.02, t0) end
		local _, tul0, od0 = self:_tulow(t0)
		self.gl = self:_glowa(t0, tul0, od0).Rotation
	end
	local z, zi = zamkniete(t), ziew(t)
	for _, o in self.oczy do
		local h = 0.52 * z
		for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
		o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
		o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K))
		for q, p in { o.a, o.b } do -- spokojny łuk w dół; przy ziewaniu zaciska się w górę
			local zn = if q == 1 then -1 else 1
			p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.62, -0.852) * K) * CFrame.Angles(0, 0, rad(zn * mix(20, -24, gladko(0.4, 0.8, zi)) * gladko(0.6, 1, z))))
		end
	end
	do
		local m, j = self.pysk.m, self.pysk.j
		local w = zi > 0.06
		m.Transparency, j.Transparency = if w then 0 else 1, if zi > 0.45 then 0 else 1
		if w then
			local h = 0.42 * zi
			m.Size, j.Size = V3(0.16 + 0.24 * zi, h, 0.05) * K, V3(0.12 + 0.14 * zi, 0.30 * h, 0.05) * K
			m.CFrame = L.W(R.Head * CF(V3(0, 0.50 - h / 2, -0.93) * K))
			j.CFrame = L.W(R.Head * CF(V3(0, 0.50 - 0.80 * h, -0.945) * K))
		end
	end
	self:_reka(R, "Right", k[7], k[8], k[9], siega(t), 60 * gladko(0, -8, k[8]))
	self:_reka(R, "Left", k[10], k[11], k[12], if t > 6 then siega(t) else 0, 0)
	self:_dodatki(R, t, -14 * sen(t) - (if GOL then 0 else 16 * gladko(12.9, 13.4, t) * (1 - gladko(14.6, 15.2, t))), -20)
	local przod = self.f * cos(rad(k[4])) + self.r * sin(rad(k[4]))
	local siedzi = GOL and t > OD and t < DO
	for i, n in { "Right", "Left" } do
		local z_ = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = self.O + self.f * klucze(tor, t, 2) + V3(0, wys + sk * 0.92, 0)
		-- stopy obracają się razem z ciałem: rozstaw liczy się od jego boku
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * sin(as)
		st += kier:Cross(Vector3.yAxis) * ((if siedzi then 0.36 else 0.3) * K * z_)
		local kol
		st, kol = self:_noga(R, n, st)
		local lot = if i == 1 then gladko(2.55, 2.78, t) * (1 - gladko(3.34, 3.62, t)) else 0
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = if siedzi then 62 else mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lot)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lot)) * CFrame.Angles(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.nos = R.Head * V3(0, 0.75 * K, -1.0 * K) -- stąd wylatują „Z”
end
return P
