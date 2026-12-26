--!native
-- Strzelec Mecha Meow: rudy kot gracza jako pilot (DaneKota.luau: modele/skille/mech_kot.py): pomarańczowy kombinezon, szelki, gogle.
-- Patrzy w górę na zlatujące części, kabina wyrasta wokół niego spod ziemi, a potem trzyma drążki i robi to samo co robot: zamach, cios, ryk, pięści w górę po golu.
-- Po obronie zostaje w samej kabinie z krzywo spadniętą głową robota, obrażony, i kica w niej do domu.
-- Klucze są w czasie sceny. W kabinie cała postać jedzie sztywno z podłogą (Mech.kokpit), wszystko już na boisku.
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
local WSIADA0, WSIADA1 = 0.78, 0.93 -- kabina unosi kotka z murawy
local WYSIADA0, WYSIADA1 = if GOL then 13.60 else WRACA - 0.17, if GOL then 14.8 else WRACA + 0.06
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, ręka bliżej kamery (przód, bok, łokieć), ręka dalej, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.30, -4.60, 1.02, 60, 4, 0, 10, 24, 40, 10, 24, 40, 6, 8 },
	{ 0.50, -4.60, 1.14, 70, -8, 0, 50, 70, 20, 50, 70, 20, 0, 24 }, -- o, lecą!
	{ 0.76, -4.60, 0.92, 30, 8, 0, 40, 60, 40, 40, 60, 40, 0, 14 },
	{ 0.94, -4.60, 1.10, 0, 0, 0, 66, 10, 26, 66, 10, 26, 0, 6 }, -- łapy na drążki
	{ 2.18, -4.60, 1.12, 0, 0, 0, 66, 10, 26, 66, 10, 26, 0, 8 },
	{ 2.29, -4.60, 0.92, 0, 10, 0, 60, 14, 40, 60, 14, 40, 0, -4 }, -- głowa robota: trzask
	{ 2.42, -4.60, 1.14, 0, -8, 0, 140, 34, 30, 140, 34, 30, 0, 10 }, -- ryczy razem z robotem
	{ 2.58, -4.60, 1.14, 0, -8, 0, 138, 34, 30, 138, 34, 30, 0, 10 },
	{ 2.76, -4.60, 1.04, 0, 6, 0, 76, 10, 20, 40, 14, 60, 10, 4 },
	{ 2.98, -4.60, 1.00, 0, -6, -10, 84, 8, 10, -20, 20, 70, 14, 6 }, -- drążek do siebie
	{ 3.12, -4.60, 1.08, 0, 18, 12, 10, 24, 60, 100, 6, 4, -10, 8 }, -- i kop!
	{ 3.34, -4.60, 1.10, 0, 10, 8, 20, 20, 50, 96, 8, 10, -8, 6 },
	{ 3.50, -4.60, 0.92, 0, 14, 0, 66, 10, 26, 66, 10, 26, 0, 10 },
	{ 3.90, -4.60, 1.06, 0, -6, 0, 70, 8, 16, 70, 8, 16, 0, 24 }, -- lot: patrzy przed siebie
	{ 4.40, -4.60, 1.04, 0, -8, -12, 80, 8, 10, -30, 24, 90, 8, 22 },
	{ 4.62, -4.60, 1.08, 0, 14, 14, 20, 20, 60, 108, 4, 0, -10, 14 }, -- cios
	{ 5.00, -4.60, 1.04, 0, 12, 12, 30, 18, 60, 102, 4, 0, -8, 12 },
	{ 5.12, -4.60, 1.02, 0, -8, 0, 60, 40, 40, 90, 30, 20, 0, -6 },
	{ 5.40, -4.60, 1.06, 0, 10, 8, 50, 14, 50, 96, 6, 4, -6, 12 },
}
for i, s in { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } do -- w siłowaniu pcha razem z robotem
	table.insert(CIALO, { s - 0.40, -4.60, 1.10, 0, -6, -6, 60, 14, 50, 60, 14, 50, -6, 10 })
	table.insert(CIALO, { s - 0.02, -4.60, 1.00, 0, 20, 14, 30, 18, 60, 112, 4, 0, -8, 14 })
end
for _, w in if GOL then {
	{ 10.30, -4.60, 1.06, 0, 8, 6, 50, 14, 50, 96, 6, 4, -6, 10 },
	{ 10.66, -4.60, 1.12, 0, -10, -14, 80, 8, 10, -30, 30, 100, 10, 10 }, -- zamach …
	{ 10.93, -4.60, 1.04, 0, 22, 16, 10, 24, 60, 114, 4, 0, -10, 16 }, -- … i łup
	{ 11.32, -4.60, 1.06, 0, 16, 14, 20, 24, 60, 108, 4, 0, -8, 12 },
	{ 11.60, -4.60, 1.00, 0, 0, 0, 70, 20, 40, 70, 20, 40, 0, 10 },
	{ 11.88, -4.60, 0.88, 0, 14, 0, 60, 30, 50, 60, 30, 50, 0, 4 },
	{ 12.02, -4.60, 1.16, 0, -8, 0, 156, 30, 10, 156, 30, 10, 0, 10 }, -- hurra
	{ 12.22, -4.60, 1.04, 0, -4, 0, 140, 44, 30, 140, 44, 30, 0, 8 },
	{ 12.42, -4.60, 1.16, 0, -8, 0, 158, 28, 8, 158, 28, 8, 0, 10 },
	{ 12.62, -4.60, 1.04, 0, -4, 0, 140, 44, 30, 140, 44, 30, 0, 8 },
	{ 12.82, -4.60, 1.16, 0, -8, 0, 158, 28, 8, 158, 28, 8, 0, 10 },
	{ 13.10, -4.60, 1.08, 0, -2, 0, 144, 40, 24, 20, 44, 84, 0, 8 },
	{ 13.55, -4.60, 0.90, 0, 14, 0, -30, 30, 40, -30, 30, 40, 0, 8 },
	{ 14.10, -4.60, 1.18, 30, 0, 0, 120, 60, 20, 120, 60, 20, 0, 8 },
	{ 14.80, -4.60, 0.84, 46, 18, 0, 20, 50, 30, 20, 50, 30, 4, 4 },
	{ 15.10, -4.60, 1.14, 46, -6, 4, 14, 44, 70, 14, 44, 70, 6, 8 },
	{ 15.70, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
} else {
	{ 10.40, -4.60, 1.06, 0, 8, 6, 50, 14, 50, 96, 6, 4, -6, 10 },
	{ 10.98, -4.60, 1.00, 0, 16, 12, 30, 18, 60, 108, 4, 0, -8, 12 },
	{ 11.10, -4.60, 1.02, 0, -14, 0, 110, 70, 10, 110, 70, 10, 0, 6 }, -- odbicie
	{ 11.40, -4.60, 1.10, 0, -4, 0, 130, 80, 10, 130, 80, 10, 10, 10 },
	{ 11.68, -4.60, 0.86, 0, 14, 0, 40, 50, 40, 40, 50, 40, -8, -6 }, -- kabina uderza o ziemię
	{ 11.90, -4.60, 1.04, 0, -4, 0, 50, 40, 40, 50, 40, 40, 6, 20 }, -- patrzy w górę: coś spada
	{ 12.06, -4.60, 0.82, 0, 10, 0, 60, 50, 60, 60, 50, 60, 0, -14 }, -- bęc
	{ 12.40, -4.60, 1.02, 0, 2, 0, 52, -10, 96, 48, -10, 100, 0, -4 }, -- obrażony, łapy założone
	{ 12.70, -4.60, 1.02, 0, 2, 0, 52, -10, 96, 48, -10, 100, -16, -4 },
	{ 13.00, -4.60, 1.02, 0, 2, 0, 52, -10, 96, 48, -10, 100, 14, -4 },
	{ 14.90, -4.60, 1.02, 0, 4, 0, 52, -10, 96, 48, -10, 100, 0, -4 },
	{ 15.20, -4.60, 0.94, 30, 8, 0, 20, 30, 40, 20, 30, 40, 0, 0 },
	{ 15.70, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
} do table.insert(CIALO, w) end
-- czas, przód, wysokość kostki, obrót stopy, o ile stopa stoi dalej od osi (w kabinie nóg nie widać)
local LEWA = { { 0, -4.42, 0.29, 28, 0 }, { 0.40, -4.42, 0.29, 40, 0 }, { 0.70, -4.50, 0.40, 20, 0 }, { 0.90, -4.60, 0.29, 6, 0.1 }, { 14.7, -4.60, 0.29, 6, 0.1 }, { 15.0, -4.42, 0.29, 28, 0 } }
local PRAWA = { { 0, -4.86, 0.29, 52, 0 }, { 0.44, -4.86, 0.29, 60, 0 }, { 0.70, -4.70, 0.40, 20, 0 }, { 0.90, -4.60, 0.29, 6, 0.1 }, { 14.7, -4.60, 0.29, 6, 0.1 }, { 15.0, -4.86, 0.29, 52, 0 } }
-- gogle: { w górę, przekrzywienie 0–1 }: podskakują przy trzaskach, po porażce zjeżdżają na jedno oko
local GOGLE = if GOL then { { 0, 0, 0 }, { 2.26, 0, 0 }, { 2.36, 0.22, 0 }, { 2.50, 0, 0 }, { 5.0, 0, 0 }, { 5.10, 0.25, 0 }, { 5.26, 0, 0 }, { 11.84, 0, 0 }, { 11.98, 0.3, 0 }, { 12.14, 0, 0 }, { 16, 0, 0 } }
	else { { 0, 0, 0 }, { 2.26, 0, 0 }, { 2.36, 0.22, 0 }, { 2.50, 0, 0 }, { 5.0, 0, 0 }, { 5.10, 0.25, 0 }, { 5.26, 0, 0 }, { 11.62, 0, 0 }, { 11.76, 0.3, 0.4 }, { 12.02, 0, 0.5 }, { 12.12, 0, 1 }, { 14.95, 0, 1 }, { 15.3, 0, 0 }, { 16, 0, 0 } }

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

function P:ustaw_miejsce(O, przod, prawo) self.O0, self.f0, self.r0 = O, przod, prawo end
local Mech
-- gdzie kotek ma swój układ w chwili t (na boisku): na ziemi za piłką; self.Z przenosi całą postać do kabiny robota
function P:_uklad(t)
	Mech = Mech or require(script.Parent.Mech)
	local obr = L.obrot(self.O0)
	self.O, self.f, self.r = L.P(self.O0), obr * self.f0, obr * self.r0
	self.Z = nil
	if t > WSIADA0 and t < WYSIADA1 then
		local dom = CFrame.lookAlong(self.O - self.f * 4.6, self.f)
		local a, b = gladko(WSIADA0, WSIADA1, t), udzial(WYSIADA0, WYSIADA1, t)
		local cel = Mech.kokpit(min(t, WYSIADA0 + 0.02))
		if b > 0 then cel = cel:Lerp(dom, b * b * (3 - 2 * b)) + V3(0, (if GOL then 6 else 0.8) * 4 * b * (1 - b), 0) else cel = dom:Lerp(cel, a) end
		self.Z = cel * dom:Inverse()
	end
end
function P.przod(t) return klucze(CIALO, t, 2) end -- gdzie stoi: wzdłuż strzału
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = R[c.k] or R.Head end end -- gogle trzyma się głowy; pozy są już na boisku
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
	local sk = 0
	local str = mix(1, Mech.STR, gladko(0.05, 0.3, t) * (1 - gladko(14.6, 15.4, t))) -- gdy akcja biegnie w lewo, kotek patrzy na drugą stronę
	k[4] *= str
	k[6] *= str
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad((-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)) * Mech.STR), 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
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
	local t = te % Czas.D
	self:_uklad(t)
	local k = {}
	for i = 7, 12 do k[i] = klucze(CIALO, t, i) end
	if Mech.STR < 0 then k[7], k[8], k[9], k[10], k[11], k[12] = k[10], k[11], k[12], k[7], k[8], k[9] end -- klucze są dla ręki bliższej i dalszej od kamery
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	local gora, krzywo = klucze(GOGLE, t, 2), klucze(GOGLE, t, 3)
	R.Korona = R.Head * CF(V3(0.10 * krzywo, 1.5 + gora - 0.30 * krzywo, -0.10 * krzywo) * K) * CFrame.Angles(rad(-8 * krzywo), 0, rad(-20 * krzywo)) * CF(V3(0, -1.5, 0) * K)
	do -- roześmiane po golu i zaciśnięte przy uderzeniach
		local z = if GOL then gladko(11.90, 12.02, t) * (1 - gladko(13.2, 13.4, t)) else max(gladko(PCHA + 0.02, PCHA + 0.1, t) * (1 - gladko(PCHA + 0.7, PCHA + 0.8, t)), gladko(12.0, 12.05, t) * (1 - gladko(12.3, 12.4, t)))
		z = max(z, gladko(2.24, 2.29, t) * (1 - gladko(2.40, 2.48, t)))
		z = max(z, gladko(KON, KON + 0.05, t) * (1 - gladko(KON + 0.22, KON + 0.34, t)))
		for _, o in self.oczy do
			local h = 0.52 * z
			local gl = if self.Z then self.Z * R.Head else R.Head
			for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
			o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
			o.lid.CFrame = gl * CF(V3(o.x, 1.13 - h / 2, -0.825) * K)
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				p.CFrame = gl * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.56 - 0.01, -0.852) * K) * CFrame.Angles(0, 0, rad(-zn * 32 * gladko(0.75, 1, z)))
			end
		end
	end
	self:_reka(R, "Right", k[7], k[8], k[9])
	self:_reka(R, "Left", k[10], k[11], k[12])
	self:_dodatki(R, t, (if GOL then 0 else -26 * gladko(PCHA + 0.8, PCHA + 1.0, t) * (1 - gladko(14.9, 15.2, t))) - 22 * gladko(3.5, 3.7, t) * (1 - gladko(4.8, 5.0, t)), -24)
	-- stopy mają własne tory wzdłuż strzału
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local pr, bo = klucze(tor, t, 2), z * (0.3 * K + klucze(tor, t, 5))
		local st = self.f * pr + self.r * bo
		st = self.O + st + V3(0, wys + sk * 0.92, 0)
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4) )
		local kier = self.f * cos(as) + self.r * sin(as)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier) * CFrame.Angles(rad(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2)), 0, 0)
	end
	if self.Z then for n, c in R do R[n] = self.Z * c end end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
end
return P
