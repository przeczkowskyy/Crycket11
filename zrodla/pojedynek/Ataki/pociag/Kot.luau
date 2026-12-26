--!native
-- Strzelec Bullet Express: rudy kot gracza jako zawiadowca (DaneKota.luau: modele/skille/pociag_kot.py): czapka, granatowy mundur, zielony lizak.
-- Odskakuje z toru, odwraca się do nadjeżdżającego pociągu i macha lizakiem, a gdy pociąg zabiera mu piłkę sprzed nosa, wskakuje na dach i prowadzi szarżę jak generał.
-- Po golu o mało nie spada przy hamowaniu, potem skacze z radości i podrzuca czapkę. Po obronie siada, czapka zjeżdża mu na oczy, a zabawkowy pociąg odwozi go do domu.
-- Klucze są w czasie sceny. Jazdę na dachu liczy z Pociag.dach(t), wszystko już na boisku.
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

P.DLUGOSC = 9.4 -- okres drobnych ruchów (używa go też bramkarz)
function P.czas(t) return t end
local GOL, U1, KON = Czas.GOL, Czas.U1, Czas.KON
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local WRACA = Czas.WRACA
local SKOK0, SKOK1 = U1 - 0.06, U1 + 0.46 -- odbija się od ziemi, ląduje na dachu
local ZSIADA0, ZSIADA1 = if GOL then 13.25 else WRACA - 0.22, if GOL then 14.7 else WRACA + 0.10
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.34, -4.60, 0.84, 50, 20, 0, -40, 24, 50, -40, 24, 50, 6, 8 }, -- przysiad
	{ 0.62, -4.40, 1.16, 90, -4, 0, 70, 60, 30, 70, 60, 30, 10, 8 }, -- odskok z toru
	{ 0.92, -4.20, 0.90, 138, 12, 0, 40, 60, 40, 40, 60, 40, 6, 4 }, -- już na miejscu, obraca się do pociągu
	{ 1.16, -4.20, 1.16, 150, -10, -8, 172, 22, 4, 20, 44, 84, 6, 6 }, -- lizak w górę
	{ 1.42, -4.20, 1.13, 152, -8, -8, 166, 52, 8, 20, 44, 84, 6, 4 },
	{ 1.68, -4.20, 1.16, 152, -10, -8, 174, 4, 8, 20, 44, 84, 6, 6 },
	{ 1.94, -4.20, 1.13, 150, -8, -8, 166, 50, 8, 20, 44, 84, 6, 4 },
	{ 2.18, -4.20, 1.15, 146, -8, -4, 172, 10, 8, 20, 44, 84, 6, 4 },
	{ 2.40, -4.16, 1.04, 110, -6, 0, 120, 50, 30, 60, 60, 40, -20, -4 }, -- o, jedzie! oczy w piłkę
	{ 2.62, -4.00, 0.98, 40, 16, 0, -30, 40, 60, 30, 40, 70, -30, 6 },
	{ 2.84, -3.50, 0.78, 6, 30, 0, -56, 30, 50, -56, 30, 50, -14, 18 }, -- przyczaja się
	{ 2.96, -3.30, 0.74, 0, 32, 0, -60, 34, 40, -60, 34, 40, -10, 20 },
	{ 3.10, -2.90, 1.26, 0, 6, 0, 150, 30, 8, 150, 30, 8, -10, 6 }, -- hop!
	{ 3.30, -2.30, 1.20, 10, -8, 0, 120, 70, 10, 120, 70, 10, 0, 0 },
	{ 3.56, -1.85, 0.72, 20, 26, 0, 20, 80, 20, 30, 80, 20, 0, 10 }, -- ląduje na dachu
	{ 3.80, -1.85, 1.02, 26, 14, 10, 116, 6, 2, -30, 60, 60, -8, 8 }, -- „naprzód!”
	{ 4.30, -1.85, 1.00, 28, 18, 12, 122, 4, 0, -34, 64, 60, -8, 10 },
	{ 4.80, -1.85, 0.94, 28, 22, 12, 124, 6, 0, -40, 66, 60, -8, 12 },
	{ 5.00, -1.85, 0.92, 28, 24, 10, 122, 8, 0, -40, 66, 50, -8, 12 },
	{ 5.12, -1.85, 0.96, 28, 44, 0, 130, 60, 10, 120, 70, 10, 0, -10 }, -- uderzenie rzuca go do przodu
	{ 5.36, -1.85, 1.02, 28, -10, 0, 60, 90, 10, 60, 90, 10, 0, 6 },
	{ 5.70, -1.85, 1.02, 34, 10, 8, 150, 20, 30, 20, 44, 84, 0, 8 },
}
for i, s in { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } do -- w siłowaniu popędza pociąg lizakiem
	table.insert(CIALO, { s - 0.42, -1.85, 1.12, 40, -10, -10, 172, 14, 20, 24, 44, 84, 0, 8 })
	table.insert(CIALO, { s - 0.02, -1.85, 0.94, 36, 24, 14, 112, 6, 0, 0, 44, 84, -4, 12 })
end
for _, w in if GOL then {
	{ 10.30, -1.85, 1.04, 40, 4, 0, 140, 20, 40, 20, 44, 84, 0, 8 },
	{ 10.62, -1.85, 1.16, 40, -14, -10, 176, 10, 6, 20, 50, 80, 0, 10 }, -- pociąg się cofa, lizak w górę …
	{ 10.80, -1.85, 1.10, 38, -6, -10, 170, 12, 10, 10, 50, 80, 0, 8 },
	{ 10.94, -1.85, 0.94, 34, 26, 14, 118, 4, 0, -40, 60, 60, -4, 12 }, -- … i naprzód
	{ 11.30, -1.85, 0.92, 34, 24, 12, 118, 4, 0, -40, 60, 60, -4, 12 },
	{ 11.44, -1.85, 1.00, 40, 50, 0, 140, 60, 10, 130, 70, 10, 0, -16 }, -- hamowanie
	{ 11.62, -1.85, 1.02, 44, -14, 0, 60, 100, 6, 60, 100, 6, 0, 8 },
	{ 11.80, -1.85, 0.80, 40, 20, 0, -40, 40, 40, -40, 40, 40, 0, 10 }, -- przysiad …
	{ 11.98, -1.85, 1.22, 34, -14, 0, 170, 26, 4, 170, 26, 4, 0, 14 }, -- … i hurra
	{ 12.26, -1.85, 0.84, 32, 14, 0, 120, 60, 30, 120, 60, 30, 0, 8 },
	{ 12.44, -1.85, 1.22, 32, -14, 0, 172, 30, 4, 172, 30, 4, 0, 14 },
	{ 12.72, -1.85, 0.90, 32, 10, 0, 130, 60, 30, 130, 60, 30, 0, 8 },
	{ 12.95, -1.85, 1.14, 32, -10, 0, 170, 40, 6, 20, 44, 84, 0, 12 },
	{ 13.25, -1.85, 0.84, 32, 20, 0, -40, 30, 40, -40, 30, 40, 0, 8 },
	{ 13.70, -2.80, 1.18, 60, 0, 0, 120, 60, 20, 120, 60, 20, 0, 8 },
	{ 14.70, -4.60, 0.84, 46, 18, 0, 20, 50, 30, 20, 50, 30, 4, 4 },
	{ 15.10, -4.60, 1.14, 46, -6, 4, 14, 44, 70, 14, 44, 70, 6, 8 },
	{ 15.70, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
} else {
	{ 10.40, -1.85, 1.00, 38, 10, 0, 120, 20, 40, 20, 44, 84, 0, 8 },
	{ 10.96, -1.85, 0.96, 36, 18, 6, 100, 8, 10, 0, 50, 80, 0, 10 },
	{ 11.10, -1.85, 1.04, 40, 46, 0, 140, 70, 10, 130, 70, 10, 0, -14 }, -- odbicie
	{ 11.30, -1.85, 1.14, 50, -30, 0, 90, 100, 6, 90, 100, 6, 0, 10 },
	{ 11.52, -1.85, 0.44, 56, -8, 0, 30, 60, 30, 30, 60, 30, 0, -4 }, -- siada
	{ 11.80, -1.85, 0.42, 58, 4, 0, 10, 40, 30, 10, 40, 30, 0, -12 },
	{ 12.20, -1.85, 0.44, 0, 2, 0, 40, 60, 40, 40, 60, 40, 0, -6 },
	{ 12.60, -1.85, 0.42, -34, 8, 0, 52, -10, 96, 48, -10, 100, 0, -14 }, -- obrażony, łapy założone
	{ 14.60, -1.85, 0.42, -34, 8, 0, 52, -10, 96, 48, -10, 100, 14, -14 },
	{ 14.98, -1.85, 0.42, 0, 8, 0, 52, -10, 96, 48, -10, 100, 0, -10 },
	{ 15.16, -3.40, 1.00, 46, 4, 0, 60, 50, 30, 60, 50, 30, 0, 0 },
	{ 15.40, -4.60, 1.00, 45, 8, 0, 10, 20, 30, 10, 20, 30, 6, 0 },
	{ 15.70, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
} do table.insert(CIALO, w) end
-- czas, przód, wysokość kostki, obrót stopy, o ile stopa stoi dalej od osi
local LEWA = { { 0, -4.42, 0.29, 28, 0 }, { 0.40, -4.42, 0.29, 40, 0 }, { 0.62, -4.30, 0.60, 90, 0 }, { 0.90, -4.02, 0.29, 132, 0.1 }, { 2.36, -4.02, 0.29, 128, 0.1 }, { 2.50, -3.90, 0.50, 70, 0 }, { 2.66, -3.70, 0.29, 20, 0 },
	{ 2.80, -3.40, 0.36, 6, 0 }, { 3.00, -3.10, 0.29, 0, 0 }, { 3.14, -3.20, 0.62, 0, 0 }, { 3.44, -2.10, 0.44, 4, 0.1 }, { 3.56, -2.02, 0.29, 10, 0.16 } }
local PRAWA = { { 0, -4.86, 0.29, 52, 0 }, { 0.44, -4.86, 0.29, 60, 0 }, { 0.66, -4.60, 0.60, 100, 0 }, { 0.94, -4.40, 0.29, 156, 0.1 }, { 2.28, -4.40, 0.29, 150, 0.1 }, { 2.44, -4.30, 0.52, 80, 0 }, { 2.60, -4.10, 0.29, 30, 0 },
	{ 2.74, -3.90, 0.40, 10, 0 }, { 2.98, -3.50, 0.29, 4, 0 }, { 3.10, -3.00, 0.50, 0, 0 }, { 3.30, -1.70, 0.76, 0, 0 }, { 3.50, -1.50, 0.40, 16, 0.12 }, { 3.58, -1.50, 0.29, 24, 0.18 } }
if GOL then
	for _, d in { { 13.25, 0 }, { 13.7, 0.3 }, { 14.6, 0.2 } } do
		table.insert(LEWA, { d[1], -2.02 - 8 * d[2], 0.29 + d[2], 20, 0.1 })
		table.insert(PRAWA, { d[1], -1.50 - 8 * d[2], 0.29 + d[2], 40, 0.1 })
	end
else -- siedzi: łapy z przodu, piętami na dachu
	for i, d in { LEWA, PRAWA } do
		for _, w in { { 11.10, 0, 0.29, 0.16 }, { 11.32, 0.2, 0.70, 0.2 }, { 11.52, 0.95, 0.34, 0.24 }, { 14.98, 0.95, 0.34, 0.24 }, { 15.14, -1.2, 0.5, 0.1 } } do
			table.insert(d, { w[1], (if i == 1 then -2.02 else -1.50) + w[2] - (if i == 2 then 0.3 * w[2] else 0), w[3], if i == 1 then 34 else 60, w[4] })
		end
	end
end
table.insert(LEWA, { 15.36, -4.42, 0.29, 28, 0 })
table.insert(PRAWA, { 15.36, -4.86, 0.29, 52, 0 })
local BOK = { { 0.40, 0 }, { 0.92, 5.0 }, { 2.7, 5.0 }, { 2.96, 4.7 }, { SKOK1, 0 } } -- o ile stoi w prawo od swojego miejsca: ma tor z lewej
-- czapka: { w górę, do przodu na oczy, obrót }: po golu leci w górę i wraca, po obronie zjeżdża na oczy
local CZAPKA = if GOL then { { 0, 0, 0, 0 }, { 3.06, 0, 0, 0 }, { 3.28, 0.55, 0, 0.4 }, { 3.58, 0, 0, 0 }, { 11.96, 0, 0, 0 }, { 12.22, 2.9, 0, 3.4 }, { 12.40, 3.3, 0, 5.6 }, { 12.72, 0, 0, 2 * pi }, { 16, 0, 0, 2 * pi } }
	else { { 0, 0, 0, 0 }, { 3.06, 0, 0, 0 }, { 3.28, 0.55, 0, 0.4 }, { 3.58, 0, 0, 0 }, { PCHA + 0.08, 0, 0, 0 }, { PCHA + 0.30, 0.9, 0, 0.5 }, { PCHA + 0.55, 0, 1, 0.1 }, { 14.96, 0, 1, 0.1 }, { 15.3, 0, 0, 0 }, { 16, 0, 0, 0 } }
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 0.40, 0.90, 1.0 } }
if GOL then for _, x in { { 11.84, 12.22, 1.1 }, { 12.32, 12.68, 1.2 } } do table.insert(SKOKI, x) end else table.insert(SKOKI, { 11.12, 11.50, 1.3 }) end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or c.k:find("Peleryna") or c.k:find("Lizak")) then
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

function P:ustaw_miejsce(O, przod, prawo) self.O0, self.f0, self.r0 = O, przod, prawo end
local Pociag
-- gdzie kotek ma swój układ w chwili t (na boisku): na ziemi przy torze albo na dachu pociągu
function P:_uklad(t)
	Pociag = Pociag or require(script.Parent.Pociag)
	local obr = L.obrot(self.O0)
	local f, r = obr * self.f0, obr * self.r0
	local O = L.P(self.O0) + r * (Pociag.STR * klucze(BOK, t, 2))
	if t > SKOK0 and t < ZSIADA1 then
		local a, b = udzial(SKOK0, SKOK1, t), udzial(ZSIADA0, ZSIADA1, t)
		local x = if t < SKOK1 + 0.1 then a else 1 - b
		local d = Pociag.dach(t)
		local fd = d.LookVector
		local Od = d.Position + fd * 1.85
		local luk = if t < SKOK1 + 0.1 then 3.4 * 4 * a * (1 - a) + 0 else (if GOL then 7 else 0.8) * 4 * b * (1 - b)
		if t < SKOK1 + 0.1 then O = O:Lerp(Od, a * a * (3 - 2 * a)) else O = O:Lerp(Od, x) end
		O += V3(0, luk, 0)
		f = f:Lerp(fd, gladko(0, 1, x))
		f = (f * V3(1, 0, 1)).Unit
		r = f:Cross(Vector3.yAxis)
	end
	self.O, self.f, self.r = O, f, r
end
function P.przod(t) return klucze(CIALO, t, 2) end -- gdzie stoi: wzdłuż strzału
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = R[c.k] or R.Head end end -- czapka trzyma się głowy; pozy są już na boisku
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
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(2.2, 2.4, t) * (1 - gladko(15, 15.4, t)))
	local sk = podskok(t)
	k[4] *= mix(1, Pociag.STR, gladko(0.3, 0.8, t) * (1 - gladko(14.6, 15.4, t))) -- gdy pociąg jedzie w lewo, kotek patrzy na drugą stronę
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc uniesiona trochę rośnie.
local function siega(t) return 0.42 * gladko(0.98, 1.14, t) * (1 - gladko(2.2, 2.4, t)) + 0.36 * gladko(3.62, 3.8, t) * (1 - gladko(if GOL then 13.0 else PCHA + 0.1, if GOL then 13.3 else PCHA + 0.4, t)) end
local function siegaL(t) return if GOL then 0.36 * gladko(11.84, 11.96, t) * (1 - gladko(12.7, 12.9, t)) else 0 end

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
	local t = te % Czas.D
	self:_uklad(t)
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	local gora, oczy_, ob = klucze(CZAPKA, t, 2), klucze(CZAPKA, t, 3), klucze(CZAPKA, t, 4)
	R.Korona = R.Head * CF(V3(0, 1.5 + gora - 0.34 * oczy_, -0.26 * oczy_) * K) * CFrame.Angles(rad(-20 * oczy_ + 14 * gora), ob, rad(7 * oczy_)) * CF(V3(0, -1.5, 0) * K)
	do -- roześmiane po golu i zaciśnięte przy uderzeniach
		local z = if GOL then max(gladko(11.34, 11.42, t) * (1 - gladko(11.6, 11.7, t)), gladko(11.86, 11.98, t) * (1 - gladko(13.1, 13.3, t))) else gladko(PCHA + 0.02, PCHA + 0.1, t) * (1 - gladko(PCHA + 0.5, PCHA + 0.7, t))
		z = max(z, gladko(KON, KON + 0.05, t) * (1 - gladko(KON + 0.22, KON + 0.34, t)))
		for _, o in self.oczy do
			local h = 0.52 * z
			for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
			o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
			o.lid.CFrame = R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K)
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				p.CFrame = R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.56 - 0.01, -0.852) * K) * CFrame.Angles(0, 0, rad(-zn * 32 * gladko(0.75, 1, z)))
			end
		end
	end
	self:_reka(R, "Right", k[7], k[8], k[9], siega(t))
	self:_reka(R, "Left", k[10], k[11], k[12], siegaL(t))
	R.Lizak = R.RightHand * CFrame.Angles(rad(-78), 0, 0) * CF(0, 0, 0)
	self:_dodatki(R, t, -26 * gladko(2.3, 2.45, t) * (1 - gladko(3.6, 4.0, t)) - 24 * (if GOL then 0 else gladko(PCHA + 0.4, PCHA + 0.6, t) * (1 - gladko(14.9, 15.2, t))), -24)
	local przod = self.f * cos(rad(k[4])) + self.r * sin(rad(k[4]))
	-- stopy: na ziemi mają własne tory wzdłuż strzału; gdy tułów odwraca się na dachu, stoją pod nim
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local pr, bo = klucze(tor, t, 2), z * (0.3 * K + klucze(tor, t, 5))
		local st = self.f * pr + self.r * bo
		local obr = max(gladko(0.6, 0.92, t) * (1 - gladko(2.36, 2.62, t)), gladko(3.4, 3.6, t) * (1 - gladko(if GOL then 14.2 else 15.0, if GOL then 14.7 else 15.3, t)))
		if obr > 0 then -- rozstaw obraca się razem z biodrami
			local prawo = przod:Cross(Vector3.yAxis)
			local tyl = pr - k[2]
			st = st:Lerp(self.f * k[2] + przod * tyl + prawo * bo, obr)
		end
		st = self.O + st + V3(0, wys + sk * 0.92, 0)
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4) * mix(1, Pociag.STR, gladko(0.3, 0.8, t) * (1 - gladko(14.6, 15.4, t))))
		local kier = (self.f * cos(as) + self.r * sin(as)):Lerp(przod, obr * 0.8)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier) * CFrame.Angles(rad(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2)), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
end
return P
