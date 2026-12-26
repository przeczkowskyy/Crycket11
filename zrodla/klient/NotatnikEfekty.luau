--!native
--!optimize 2
-- Wszystko, co przy notatniku jest z kostek: iskry, snopy, ramki, wyrwane kartki, godło zdobytego skilla, lampa i przygaszony świat. Czas, kotka i kamerę prowadzi Notatnik.luau.
-- Styl MIX: same kostki, a rzecz znika, bo maleje. Jedna pula KOSTEK powstaje raz na scenę i w każdym akcie robi co innego, więc naraz rusza się najwyżej ok. 80 części.
-- WARSTWY SZCZEBLI (s.szcz, gładko 0–6). Każdy szczebel dokłada nową rzecz do poprzednich:
--   1 szara ramka dookoła stron · 2 fala kostek przy każdym szczeblu i gęstsze iskry · 3 snopy z grzbietu i druga ramka · 4 druga ramka wiruje, kotek podskakuje
--   · 5 snopy jak słupy, świat gaśnie, kotek unosi się · 6 z notatnika wyrywają się kartki i krążą dookoła kotka
-- GODŁO: rysunek skilla z plansz starcia (Pojedynek/Wspolne/Godla) jako figura z kostek w obwódce barwy rzadkości. Składa się z kostek, które wyrzuciły strony, wisi chwilę
-- przed kamerą, a gdy spada baner, zeskakuje nad książkę i już tam zostaje; z niego wylatują znaki nazwy.
-- MYTHIC: za kotkiem układa się NOC z wielkich klocków (osobne 15 części, po ułożeniu stoją), a wielkie godło wschodzi na jej tle w wieńcu dziesięciu schodkowych promieni.
-- UCZCIWOŚĆ: w pierwszym akcie nic nie bierze mocy z wyniku, tylko ze szczebla, na którym bęben stoi TERAZ.
local RS = game:GetService("ReplicatedStorage")
local Wspolne, Crycket = RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne"), RS:WaitForChild("Crycket")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local Godla = require(Wspolne:WaitForChild("Godla"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Lighting = game:GetService("Lighting")
local gladko, mix, los, wyjscie = L.gladko, L.mix, L.los, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, abs, clamp, floor = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.abs, math.clamp, math.floor
local TAU, Y = 2 * pi, Vector3.yAxis
local E = {}
E.__index = E

---------------------------------------------------------------- miejsca w układzie kotka (−Z przed nim, stopy w zerze)
local PION = rad(54) -- jak bardzo strony patrzą w górę
local NORM, WGORE = V3(0, sin(PION), cos(PION)), V3(0, cos(PION), -sin(PION)) -- normalna stron i kierunek „w górę strony”
local KSIAZKA = V3(0, 4.20, -3.66)
E.NORM, E.WGORE, E.KSIAZKA = NORM, WGORE, KSIAZKA
local DALEKO = CF(0, 4000, 0) -- tu czekają niewidoczne kostki
-- pula: pary iskier (kostka i mniejsza za nią), snopy, dwie ramki po 16 i jedna kostka ciszy
local PAR, SNOPOW, W_SNOPIE, W_RAMCE = 14, 5, 4, 16
local OD_SNOPOW = 2 * PAR
local OD_RAMKI = OD_SNOPOW + SNOPOW * W_SNOPIE
local OD_RAMKI2 = OD_RAMKI + W_RAMCE
local PUNKT = OD_RAMKI2 + W_RAMCE + 1
E.KOSTEK = PUNKT
-- NOC (tylko MYTHIC): ściana z wielkich ciemnych klocków, która układa się za godłem. Zasłania niebo i lobby, więc godło świeci tak samo o każdej porze i w każdym miejscu. Ułożona już się nie rusza.
local NOC_X, NOC_Y, NOC_SZER, NOC_WYS, NOC_Z = 5, 3, 15, 12, -24
local NOC_K = { RGB(24, 13, 56), RGB(33, 18, 72) }
local KARTEK = 12 -- wyrwane kartki (MYTHIC) zajmują pierwsze kostki iskier

---------------------------------------------------------------- barwy: przy szybkich kartkach zmienia się odcień, a jasność zostaje ta sama, więc nic nie miga
local BIEL, BLYSK, KREM = Color3.new(1, 1, 1), RGB(255, 244, 214), RGB(255, 238, 208)
local NOC, MROK = RGB(204, 194, 242), RGB(52, 34, 96) -- odcień przygaszonego świata i zgaszonych stron
local function jasnosc(c)
	local function l(x) return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4 end
	return 0.2126 * l(c.R) + 0.7152 * l(c.G) + 0.0722 * l(c.B)
end
local function blada(k) -- rozjaśniona do wspólnej jasności
	local a, b = 0, 1
	for _ = 1, 12 do
		local x = (a + b) / 2
		if jasnosc(k:Lerp(BIEL, x)) < 0.61 then a = x else b = x end
	end
	return k:Lerp(BIEL, b)
end
local BARWY, BLADE = {}, {}
for _, r in Katalog.RZADKOSCI do BARWY[r.nr], BLADE[r.nr] = r.kolor, blada(r.kolor) end
local NEUTRALNE = { blada(RGB(255, 214, 150)), blada(RGB(176, 184, 255)) } -- kartki na oślep: ciepła i chłodna, żadna nie jest barwą rzadkości
E.BARWY = BARWY

---------------------------------------------------------------- drabina finału (klasa 1–6)
-- isk: par iskier po wybuchu; orb: kostek krąży dookoła godła; snop: jak mocne zostają snopy; ziemia: ile fal idzie po ziemi przy pełnej liczbie; font: tryska fontanna; noc: ile zostaje mroku
local MOC = {
	{ isk = 2, orb = 0, snop = 0, ziemia = 0, noc = 0 },
	{ isk = 4, orb = 0, snop = 0, ziemia = 1, noc = 0.06 },
	{ isk = 6, orb = 8, snop = 0.18, ziemia = 1, noc = 0.22 },
	{ isk = 9, orb = 12, snop = 0.34, ziemia = 1, noc = 0.34 },
	{ isk = 14, orb = 16, snop = 0.55, ziemia = 2, noc = 0.42, font = true },
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 3, noc = 0.60 }, -- świat ciemnieje mniej, bo za godłem stoi NOC z klocków, a złoto ma świecić
}
local ODSTEP = { 0.42, 0.42, 0.42, 0.42, 0.42, 0.85 } -- między falami po ziemi
function E.fale(nr) -- → ile sekund po pełnej liczbie rusza każda fala kostek po ziemi
	local w = {}
	for i = 1, MOC[nr].ziemia do w[i] = (i - 1) * ODSTEP[nr] end
	return w
end
-- godło: { miejsce i bok przed kamerą, miejsce i bok nad książką, obrotów na początku, obrotów przy pełnej liczbie }
local GODLO = {
	{ V3(0.25, 7.9, -2.7), 2.7, V3(0, 6.28, -4.15), 2.10, 1, 0 },
	{ V3(0.25, 8.0, -2.6), 2.9, V3(0, 6.28, -4.15), 2.20, 1, 1 },
	{ V3(0.27, 8.2, -2.4), 3.2, V3(0, 6.30, -4.20), 2.25, 1, 1 },
	{ V3(0.30, 8.4, -2.1), 3.5, V3(0, 6.32, -4.25), 2.30, 1, 1 },
	{ V3(0.32, 8.6, -1.9), 3.8, V3(0, 6.34, -4.30), 2.35, 1, 2 },
	{ V3(0.10, 13.3, -11.0), 12.6, V3(0, 7.30, -4.40), 2.30, 1, 2 },
}

---------------------------------------------------------------- pula
local function niewidoczna(nazwa)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = nazwa, true, false, false, false, 1, V3(1, 1, 1)
	return p
end
function E.nowe()
	local s = setmetatable({ kostki = {}, cfy = {}, roz = {}, kol = {} }, E)
	local dom = niewidoczna("Notatnik")
	dom.CFrame = CFrame.identity
	s.dom = dom
	for i = 1, PUNKT do
		local k = niewidoczna("Kostka")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.Neon, BLYSK
		k.CFrame, k.Parent = DALEKO, dom
		s.kostki[i], s.cfy[i], s.roz[i], s.kol[i] = k, DALEKO, V3(1, 1, 1), BLYSK
	end
	s.noc, s.nocCf = {}, {}
	for i = 1, NOC_X * NOC_Y do
		local k = niewidoczna("Noc")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.SmoothPlastic, NOC_K[i % 2 + 1]
		k.CFrame, k.Parent = DALEKO, dom
		s.noc[i], s.nocCf[i] = k, DALEKO
	end
	-- lampa barwi łapki i pyszczek, a świat dookoła przygasa
	s.latarnia, s.lampa = niewidoczna("Latarnia"), Instance.new("PointLight")
	s.lampa.Range, s.lampa.Brightness, s.lampa.Shadows, s.lampa.Parent = 14, 0, false, s.latarnia
	s.latarnia.Parent = dom
	s.cc = Instance.new("ColorCorrectionEffect")
	s.cc.Name, s.cc.Enabled, s.cc.Parent = "SwiatloNotatnika", false, Lighting
	dom.Parent = workspace
	return s
end
function E:_plytka(i, cf, roz, kol) -- od razu ma dobry rozmiar; zbyt mała się nie pokazuje. Pisze tylko przy zmianie.
	if roz.X < 0.03 then return end
	self.cfy[i] = cf
	local r = self.roz[i]
	if abs(roz.X - r.X) > 0.006 or abs(roz.Y - r.Y) > 0.006 then
		self.roz[i] = roz
		self.kostki[i].Size = roz
	end
	if self.kol[i] ~= kol then
		self.kol[i] = kol
		self.kostki[i].Color = kol
	end
end
function E:_kostka(i, cf, bok, kol) self:_plytka(i, cf, V3(bok, bok, bok), kol) end
function E:_oddaj() -- wszystkie naraz; te bez miejsca w tej klatce czekają daleko
	for i = 1, PUNKT do self.cfy[i] = self.cfy[i] or DALEKO end
	workspace:BulkMoveTo(self.kostki, self.cfy, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- godło: 16 × 16 pikseli i obwódka w barwie rzadkości, więc siatka ma 18 × 18 kostek i bok 1
local gotowe = {} -- [skill] = wzór; powstaje raz, potem są tylko kopie
local function zbudujGodlo(skill) -- oddaje klatki
	local k = Katalog.wg.SKILLE[skill]
	local g = k and Godla[k.nazwa]
	if not g then return nil end
	local barwy = {}
	local suma, ile = 0, 0 -- średnia jasność rysunku
	for z, hex in g.b do
		local c = Color3.fromHex(hex)
		for _, w in g.r do
			local _, n = string.gsub(w, z, "")
			suma, ile = suma + n * jasnosc(c), ile + n
		end
		barwy[z] = { L.E(c), L.E(c:Lerp(Color3.new(), 0.09)), 0.050 + 0.035 * jasnosc(c) } -- jaśniejsze piksele wystają dalej
	end
	local rz = Katalog.RZADKOSCI[k.rzadkosc]
	local ob = if rz.nr == 5 and suma / max(1, ile) > 0.16 then Color3.fromHex(g.tlo) else rz.kolor:Lerp(BIEL, 0.15) -- na złotym feniksie złota obwódka by zniknęła, za to czarnemu smokowi jest potrzebna
	local OB = { L.E(ob), L.E(ob:Lerp(Color3.new(), 0.12)) }
	local CIEN = Color3.fromHex(g.tlo)
	local function znak(x, y)
		local z = if x >= 1 and x <= 16 and y >= 1 and y <= 16 then string.sub(g.r[y], x, x) else "."
		return if z == "." then nil else z
	end
	return L.plaskorzezba(18, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 18), 17 - floor((py + 0.5) * 18)
		local z, co = znak(x, y), (x + y) % 2 + 1 -- sąsiednie kostki mają dwa bliskie tony, więc widać, że to klocki
		if z then return barwy[z][co], barwy[z][3] end
		local obok = 0
		for a = -1, 1 do for b = -1, 1 do if znak(x + a, y + b) then obok += 1 end end end
		if obok >= 5 then return CIEN, 0.030 end -- szpara wewnątrz rysunku jest ciemna, inaczej głowa feniksa zlewa się ze skrzydłami
		return if obok > 0 then OB[co] else nil, 0.036
	end)
end
function E:wezGodlo(skill) -- w tle; scena nie czeka: gdy siatka jest gotowa po wybuchu, godło wyskoczy chwilę później
	task.spawn(function()
		while gotowe[skill] == "budowa" do task.wait() end
		if not gotowe[skill] then
			gotowe[skill] = "budowa"
			local ok, x = pcall(zbudujGodlo, skill)
			gotowe[skill] = if ok then x else nil
			if not ok then warn("Godlo " .. skill .. ": " .. tostring(x)) end
		end
		if self.koniec or not gotowe[skill] then return end
		local m = gotowe[skill]:Clone()
		m.Name, m.CFrame, m.Parent = "Godlo", DALEKO, self.dom
		self.godlo = m
	end)
end
-- miejsce godła w układzie kotka, bok, obrót, spłaszczenie; nil, gdy go nie widać
local function godlo(s, e)
	local o, f = s.os, s.ef
	if not o or not f.godlo then return nil end
	if e < o.GODLO then return nil end
	f.godOd = f.godOd or max(o.GODLO, if e - o.GODLO > 0.1 then e else 0)
	local q = e - f.godOd
	local nr = o.nr
	local G = GODLO[nr]
	local z = e - o.BANER -- spadający baner strąca je nad książkę
	local w = if z <= 0 then 0 else 1 - exp(-9 * z) * cos(9 * z)
	local wsch = if nr == 6 then wyjscie(min(1, q / 0.62), 3) else 1 -- MYTHIC: wschodzi znad książki jak słońce, z jednym obrotem, i przez resztę pokazu stoi przodem
	local p = V3(0, 5, -4.5):Lerp(G[1], wsch):Lerp(G[3], w) + V3(0, (if nr == 6 then 0.3 * (1 - min(1, w)) else 0) * sin(2.4 * q) + 0.09 * sin(1.9 * e), 0)
	local bok = mix(G[2] * (0.25 + 0.75 * wsch), G[4], min(1, w)) * (1 - exp(-10 * q) * cos(15 * q))
	local spl = 0 -- dodatnie: wyższe i węższe
	if z > 0 then spl -= 0.34 * exp(-9 * z) * cos(17 * z) * min(1, 20 * z) end
	for i = 0, 3 do -- każdy wylatujący znak odbija się od godła
		local x = e - o.ZNAK_OD - i * o.ZNAK_CO
		if x > 0 and x < 0.5 then spl -= 0.16 * exp(-13 * x) * cos(22 * x) end
	end
	local kat = -TAU * G[5] * (1 - wyjscie(min(1, q / (if nr == 6 then 0.70 else 0.62 * (o.BANER - o.GODLO))), 3)) + 0.32 * sin(1.5 * (e - o.BANER)) * gladko(0, 0.8, z)
	local x = e - o.PELNA
	if x > 0 then -- pełna liczba: podskok z obrotem
		kat += TAU * G[6] * wyjscie(min(1, x / (0.6 + 0.08 * nr)), 3)
		p += V3(0, (0.12 + 0.05 * nr) * sin(pi * min(1, x / 0.42)), 0)
		bok *= 1 + (0.06 + 0.035 * nr) * exp(-5 * x) * cos(11 * x)
	end
	if s.zo then -- wpada w kotka razem ze światłem
		local u = gladko(0.06, 0.42, e - s.zo)
		p, bok, kat = p:Lerp(V3(0, 3.3, -0.9), u) + V3(0, 0.9 * sin(pi * u), 0), bok * (1 - u), kat + 7 * u
	end
	return p, bok, kat, spl
end

---------------------------------------------------------------- jedna klatka
local function obwod(u) -- punkt na brzegu kwadratu o połowie boku 1; u: bok (0–4) i miejsce na nim
	local b, m = u // 1 % 4, u % 1 * 2 - 1
	return if b == 0 then V3(m, 1, 0) elseif b == 1 then V3(1, -m, 0) elseif b == 2 then V3(-m, -1, 0) else V3(-1, m, 0)
end
-- s: scena z Notatnik.luau (e, cf, os, w, K, szcz, krok, cisza, nap, sila, tempo, zo, gdzie, kamP)
function E:rysuj(s)
	local e, cf, o = s.e, s.cf, s.os
	local nr = if o then o.nr else 0
	local M = MOC[max(1, nr)]
	local sr = cf * KSIAZKA
	local n = cf:VectorToWorldSpace(NORM)
	local wyb = if o then e - o.WYBUCH else -1
	local fin = if o then e - o.PELNA else -1
	local zam = if s.zo then e - s.zo else -1
	local ga = (if s.zo then 1 - gladko(0, 0.3, zam) else 1) * gladko(s.OTW, s.OTW + 0.12, e)
	local st, sz, kr, ci = s:stopien(), s.szcz, s.krok or 0, s.cisza
	table.clear(self.cfy)

	---- barwa: strony, lampa i kostki świecą tym samym światłem
	local kol, barwi, puls = s:swiatlo()
	if wyb > 0 then barwi = mix(min(0.80, 0.30 + 0.09 * nr), 0.85, exp(-3 * wyb)) end
	barwi *= ga
	local wolno = 1 - gladko(1.2, 2.4, s.tempo) -- przyspieszona scena przygasa i podjeżdża słabiej, żeby nic nie błyskało
	local gasnie = if wyb < 0 then (0.30 + 0.42 * wolno) * ci else 0 -- w ciszy strony ciemnieją, zostaje tylko punkt światła na grzbiecie
	if kol ~= self.kolS or abs(barwi - (self.barwiS or -1)) > 0.01 or abs(gasnie - (self.gasnieS or -1)) > 0.004 then
		self.kolS, self.barwiS, self.gasnieS = kol, barwi, gasnie
		local k, ok = BIEL:Lerp(kol, barwi):Lerp(MROK, gasnie), BIEL:Lerp(kol, 0.45 * barwi):Lerp(MROK, gasnie)
		for _, kart in s.m.kartki do for _, x in ipairs(kart) do Cegielki.barwa(x, k) end end -- strony mają obrazek, więc samo Color nic by nie zmieniło
		for _, c in s.m.okl do Cegielki.barwa(c.m, ok) end
		self.lampa.Color = if wyb > 0 then kol:Lerp(BLYSK, 0.45) else kol
		self.tony = { kol:Lerp(BLYSK, 0.62), kol:Lerp(BLYSK, 0.25), kol }
	end
	local T = self.tony
	if nr > 0 and wyb > 0 and not self.barwyS then -- po wybuchu dochodzą barwy skilla
		local a = Skille.A[s.w.skill]
		local r = BARWY[nr]
		self.zloto = L.E(BARWY[5])
		self.barwyS = { r, r:Lerp(BIEL, 0.45), L.E(a.a), a.a:Lerp(BIEL, 0.3), L.E(a.b), r }
	end
	local S = self.barwyS

	---- siła światła: rośnie z napięciem i szczeblem, w ciszy przygasa, przy wybuchu uderza, potem zostaje tym mocniejsza, im rzadszy skill
	local sila
	if wyb < 0 then
		sila = (0.34 + 0.30 * s.nap + 0.09 * sz + 0.36 * puls) * (1 - 0.80 * ci)
	else
		sila = 0.30 + 0.12 * nr + (0.75 + 0.10 * nr) * exp(-4.5 * wyb) + (if fin > 0 then 0.16 * nr * exp(-3 * fin) else 0)
	end
	sila *= ga
	self.latarnia.CFrame = CF(sr + n * 1.5)
	self.lampa.Brightness = 2.0 * sila

	---- świat przygasa z każdym szczeblem; po wybuchu rozjaśnia się tym wolniej, im rzadszy skill, a przy MYTHIC noc zostaje do końca
	local ciemno = gladko(0.45, 1.25, e) * (0.62 + 0.15 * sz) * (1 + 0.40 * wolno * ci)
	if wyb > 0 then ciemno = mix(M.noc, self.ciemnoW or 1, exp(-(5 - 0.55 * nr) * wyb)) else self.ciemnoW = ciemno end
	if s.zo then ciemno *= ga end
	local cc = self.cc
	cc.Enabled = ciemno > 0.01
	cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.09 * ciemno, 0.06 * ciemno, 0.08 * ciemno, BIEL:Lerp(NOC:Lerp(kol, if wyb > 0 then 0.04 * nr * exp(-4 * wyb) else 0.05 * sz), min(1.25, ciemno)) -- po wybuchu noc jest fioletowa, inaczej złoty lew robi się czerwony

	---- godło
	local gp, gb, gk, spl = godlo(s, e)
	local gsw
	if self.godlo then
		if gp and gb > 0.05 then
			gsw = cf * gp
			local ku = (s.kamP or gsw + n) - gsw
			local gz = (ku * V3(1, 0.62, 1)).Unit
			local gx = Y:Cross(gz).Unit
			self.godlo.Size = V3(gb * (1 - 0.6 * spl), gb * (1 + spl), gb)
			self.godlo.CFrame = CFrame.fromMatrix(gsw, gx, gz:Cross(gx), gz) * KAT(0, gk, 0)
		elseif self.godW then
			self.godlo.CFrame = DALEKO
		end
	end
	self.godW = gsw
	local srG = gsw or cf * GODLO[max(1, nr)][1]

	if zam > 0 then self:_znika(s, zam)
	elseif e < s.BUCH then self:_zamkniety(s, e, T)
	elseif wyb < 0 then self:_napiecie(s, e, st, sz, kr, ci, sila, ga, T)
	else self:_final(s, e, wyb, fin, nr, M, S, srG, gb or 0)
	end
	if nr == 6 and wyb > 0 then self:_noc(s, wyb, zam) end
	self:_oddaj()
end

local function iskra(self, i, tor, y, ogon, bok, kr, k1, k2) -- kostka i mniejsza za nią
	self:_kostka(2 * i - 1, CF(tor(y)) * kr, bok, k1)
	self:_kostka(2 * i, CF(tor(y - ogon)) * kr, 0.55 * bok, k2)
end

---- światło zeszytu wpada spiralą w kotka
function E:_znika(s, zam)
	local cf, prawo = s.cf, s.cf.XVector
	local gdzie, serce = cf * s.gdzie, cf * V3(0, 3.3, -0.9)
	for i = 1, PAR do
		local y = (zam - 0.16 - 0.10 * los(i, 5)) / 0.24
		if y > 0 and y < 1 then
			iskra(self, i, function(z)
				local w = clamp(z, 0, 1)
				local a, r = TAU * (i / PAR + 0.7 * w), 1.5 * sin(pi * min(1, w + 0.12)) ^ 0.8
				return gdzie:Lerp(serce, w * w) + prawo * (r * cos(a)) + V3(0, r * sin(a), 0)
			end, y, 0.12, 0.28 * min(1, 6 * y) * (1 - 0.6 * y), KAT(3 * s.e + i, 2 * s.e, 0), self.tony[i % 3 + 1], self.tony[2])
		end
	end
end
---- zamknięty zeszyt: światło sypie się ze szpar, najpierw spod pachy, potem smugą w locie
function E:_zamkniety(s, e, T)
	local gdzie = s.cf * s.gdzie
	for i = 1, 12 do
		local y = (e + 0.3 * los(i, 2)) % 0.3 / 0.3
		local kier = V3(los(i, 6) - 0.5, los(i, 7) - 0.3, los(i, 8) - 0.5) * 2.6
		iskra(self, i, function(z) return gdzie + kier * (0.35 + max(0, z)) end, y, 0.2, 0.26 * gladko(0, 0.1, e) * min(1, 6 * y) * (1 - y) ^ 0.7, KAT(3 * e + i, 2 * e, 0), T[i % 3 + 1], T[1])
	end
end

---- AKT 1: kartki lecą, każdy szczebel dokłada warstwę
function E:_napiecie(s, e, st, sz, kr, ci, sila, ga, T)
	local cf, o = s.cf, s.os
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n) -- układ stron: X w prawo, Y w górę strony, Z do czytającego
	local peka = o and o.PEKA and e > o.PEKA -- MYTHIC: złoto nie wytrzymuje
	local pk = if peka then gladko(0, 0.7, e - o.PEKA) else 0
	local czerwien = BARWY[6]

	-- pierwsza ramka: drży dookoła stron, a w ciszy zbiega się do jednej kostki na grzbiecie
	local zbieg = (1 - 0.92 * ci) * (1 + 0.26 * kr)
	for i = 1, W_RAMCE do
		local p = obwod(i / W_RAMCE * 4 + 0.16 * e) * V3(2.35, 1.75, 0) * zbieg + V3(0, 0, 0.25 + 0.12 * sin(e * 3 + i * 1.9))
		self:_kostka(OD_RAMKI + i, plasko * CF(p), (0.10 + 0.022 * sz + 0.05 * sin(e * 4.4 + i * 2.4) + 0.12 * kr) * min(1.4, 0.5 + sila) * ga, T[i % 3 + 1])
	end
	-- druga: przy otwarciu i przy każdym szczeblu rozchodzi się falą, od rzadkich zostaje i wiruje coraz szybciej
	local od = if st > 0 then e - s:strona(s:swieci()) else e - s.BUCH
	local x = od / (0.40 + 0.03 * st)
	if peka then x = ((e - o.PEKA) % 0.36) / 0.36 end -- pęka: fala za falą
	for i = 1, W_RAMCE do
		local q = obwod(i / W_RAMCE * 4)
		if x < 1 and (st ~= 1 or peka) then
			local jak = if peka then 6 else st
			self:_kostka(OD_RAMKI2 + i, plasko * CF(q * (0.9 + (1.9 + 0.55 * jak) * wyjscie(x)) + V3(0, 0, 0.4)), (0.20 + 0.045 * jak) * (1 - x) ^ 0.7, if peka then czerwien else T[i % 3 + 1])
		elseif sz > 2.5 then
			local a = 0.55 * (sz - 2.2) * e
			local c, z = cos(a), sin(a)
			local r = V3(q.X * c - q.Y * z, q.X * z + q.Y * c, 0) * (2.7 + 0.10 * sz) * (1 - 0.92 * ci)
			self:_kostka(OD_RAMKI2 + i, plasko * CF(r + V3(0, 0, 0.1)) * KAT(0, 0, a), (0.07 + 0.045 * (sz - 2.5)) * (0.75 + 0.25 * sin(e * 5 + i * 1.57)) * ga * gladko(2.5, 3, sz), T[i % 3 + 1])
		end
	end
	if ci > 0 then self:_kostka(PUNKT, plasko * CF(0, 0, 0.5) * KAT(0, 0, 2.5 * e), mix(0.1, 0.36, ci) * (1 + 0.08 * sin(e * 60)), if s.K and st == 6 then czerwien else BLYSK) end

	-- snopy z grzbietu: od niebieskich, przy złotych sięgają nad kotka
	local g3 = gladko(2.3, 3, sz)
	if g3 > 0 then
		for i = 1, SNOPOW do
			local bok = (i - (SNOPOW + 1) / 2) * (0.42 + 0.05 * sz)
			local od2 = V3(bok, 0.35 * sin(i * 2.4), 0)
			local dlg = (1.0 + 0.62 * (sz - 2) + 1.6 * pk) * (1 - 0.95 * ci)
			local kier = V3(bok * (0.8 + 0.32 * dlg), 0, dlg)
			for j = 1, W_SNOPIE do -- kostki płyną w górę snopa i maleją
				local y = (j + (0.8 + 0.25 * sz) * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
				self:_kostka(OD_SNOPOW + (i - 1) * W_SNOPIE + j, plasko * CF(od2 + kier * y), g3 * (0.16 + 0.045 * sz) * min(1, 6 * y) * (1 - y) ^ 0.55 * (1 - 0.8 * ci) * ga, if peka and (i + j) % 2 == 0 then czerwien else T[(i + j) % 3 + 1])
			end
		end
	end

	-- iskry: im wyżej, tym gęściej
	local ile = 2 + 3 * s.nap + 1.7 * sz
	local od1 = if pk > 0 then KARTEK // 2 + 1 else 1
	for i = od1, PAR do
		if i - od1 >= ile * (1 - ci) then break end
		local ZYCIE = 0.7 + 0.5 * los(i, 1)
		local y = ((e + 3 * los(i, 2)) % ZYCIE) / ZYCIE
		local nr = (e + 3 * los(i, 2)) // ZYCIE + i * 7
		iskra(self, i, function(z)
			local bok = (los(nr, 3) - 0.5) * 2.8 * (0.55 + 0.6 * z) + 0.22 * sin(z * 5 + i)
			return sr + prawo * bok + wg * ((los(nr, 4) - 0.5) * 1.8 + 0.8 * z) + n * (0.1 + (1.7 + 1.1 * los(nr, 5)) * (1 - (1 - z) ^ 2))
		end, y, 0.09, ga * (0.20 + 0.015 * sz) * min(1, y * 8) * (1 - y) ^ 0.8, KAT(3 * e + i, 2 * e + 2 * i, 0), if peka and i % 2 == 0 then czerwien else T[i % 3 + 1], T[1])
	end
	if pk > 0 then self:_wicher(s, e, pk * (1 - 0.6 * ci), 2.6 + 0.5 * pk, 7.5) end
end

---- MYTHIC: noc z klocków: od środka na boki, każdy klocek rośnie z przeskokiem; przy zamykaniu maleją
function E:_noc(s, wyb, zam)
	local u0 = if zam > 0 then 1 - gladko(0, 0.34, zam) else wyb
	if self.nocU == u0 or (zam <= 0 and (self.nocU or 0) > 1.2) then return end -- stoi
	self.nocU = u0
	for i, k in self.noc do
		local x, y = (i - 1) % NOC_X - (NOC_X - 1) / 2, (i - 1) // NOC_X
		local u = if zam > 0 then u0 else wyjscie(clamp((wyb - 0.04 - 0.07 * abs(x) - 0.06 * y) / 0.34, 0, 1), 3)
		local kat = rad(-13 * x)
		if u < 0.03 then self.nocCf[i] = DALEKO continue end
		self.nocCf[i] = s.cf * CF(x * (NOC_SZER - 0.6), (y + 0.42) * NOC_WYS, NOC_Z + 1.6 * x * x) * KAT(0, kat, 0)
		k.Size = V3(NOC_SZER * u, NOC_WYS * u, 1.5)
	end
	workspace:BulkMoveTo(self.noc, self.nocCf, Enum.BulkMoveMode.FireCFrameChanged)
end

---- MYTHIC: wyrwane kartki krążą dookoła kotka
function E:_wicher(s, e, sila, promien, wys)
	local cf = s.cf
	local t = e - s.os.PEKA
	for i = 1, KARTEK do
		local h = (i * 0.618 + 0.16 * t) % 1
		local a = TAU * i / KARTEK + 2.1 * t + 1.6 * h
		local r = promien * (0.85 + 0.30 * los(i, 3) + 0.35 * h)
		local p = V3(r * cos(a), 0.6 + wys * h, r * sin(a) - 1.4)
		local b = sila * min(1, 8 * h, 8 * (1 - h))
		if s.kamP then b *= gladko(2.6, 5.4, (cf * p - s.kamP).Magnitude) end -- tuż przed kamerą kartka maleje, żeby nie zasłaniała godła
		self:_plytka(i, cf * CF(p) * KAT(0.5 * sin(3 * t + i), -a, 0.7 + 0.5 * sin(2.3 * t + 2 * i)), V3(0.95 * b, 1.25 * b, 0.07), if i % 3 == 0 then BLADE[6] else KREM)
	end
end

---- AKTY 2 i 3: kostki ze stron składają się w godło, a potem finał tym większy, im rzadszy skill
function E:_final(s, e, wyb, fin, nr, M, S, srG, gb)
	local cf, o = s.cf, s.os
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n)
	local tw = s:zamarcie(wyb) -- wybuch na chwilę staje w powietrzu
	local TG = s:zamarcie(o.GODLO - o.WYBUCH)
	local g = e - o.GODLO
	local wicher = nr == 6 -- kartki dalej krążą, tylko szerzej, więc nie zasłaniają godła ani banera
	local od1 = if wicher then KARTEK // 2 + 1 else 1

	-- wyrzucone kostki: na wszystkie strony i ku kamerze, zawisają, po czym zbiegają się w godło
	if g < 0 then
		local x = clamp(tw / TG, 0, 1)
		local x1, x2 = wyjscie(min(1, x / 0.62), 3), clamp((x - 0.60) / 0.40, 0, 1) ^ 2
		for i = 1, 2 * PAR + W_RAMCE do
			local a, b = TAU * (i * 0.618 % 1), los(i, 3)
			local kier = prawo * cos(a) + wg * sin(a) + n * (0.35 + 1.1 * b)
			local p = sr + kier * (0.3 + (1.7 + 0.30 * nr + 1.3 * los(i, 4)) * x1)
			local nrK = if i <= 2 * PAR then i else OD_RAMKI + i - 2 * PAR
			self:_kostka(nrK, CF(p:Lerp(srG, x2)) * KAT(5 * x + i, 3 * x + 2 * i, 0), (0.20 + 0.035 * nr + 0.16 * los(i, 5)) * min(1, 9 * x) * (1 - 0.35 * x2), S[i % 6 + 1])
		end
	end
	-- fala ze stron, potem fala z godła, a przy pełnej liczbie kwadrat z kostek po ziemi
	local x, fala = wyb / 0.42, 0
	if x < 1 and g < 0.05 then
		fala = 1
	elseif g >= 0 and g < 0.55 then
		fala, x = 2, g / 0.55
	elseif fin > 0 and M.ziemia > 0 then
		x = (fin - min(fin // ODSTEP[nr], M.ziemia - 1) * ODSTEP[nr]) / 0.80
		if x < 1 then fala = 3 end
	end
	local ku = if s.kamP then (s.kamP - srG).Unit else n
	local gx = Y:Cross(ku).Unit
	local ekran = CFrame.fromMatrix(srG, gx, ku:Cross(gx), ku) -- płaszczyzna godła, przodem do kamery
	if fala > 0 then
		for i = 1, W_RAMCE do
			local q = obwod((i - 0.5) / W_RAMCE * 4)
			local z = OD_RAMKI2 + i
			if fala == 1 then self:_kostka(z, plasko * CF(q * (0.9 + (2.2 + 0.5 * nr) * wyjscie(x)) + V3(0, 0, 0.4)), (0.24 + 0.03 * nr) * (1 - x) ^ 0.7, S[i % 2 + 1])
			elseif fala == 2 then self:_kostka(z, ekran * CF(q * GODLO[nr][2] * (0.35 + (0.42 + 0.05 * nr) * wyjscie(x)) - V3(0, 0, 0.6)), (0.12 + 0.03 * nr) * (GODLO[nr][2] / 3.2) * (1 - x) ^ 0.7, S[i % 2 + 1])
			else
				local r = 1.4 + (2.6 + 1.25 * nr) * wyjscie(x, 2.4)
				self:_kostka(z, cf * CF(q.X * r, 0.25 + 0.5 * sin(pi * min(1, 1.6 * x)), q.Y * r - 0.6), (0.34 + 0.07 * nr) * (1 - x) ^ 0.6, S[i % 3 + 1])
			end
		end
	end
	-- kostki krążą dookoła godła, od rzadkich
	if g > 0 and M.orb > 0 and gb > 0.2 then
		local ile, w = M.orb, gladko(0, 0.4, g)
		local r = gb * (0.80 + 0.5 * (1 - w)) * (1 + (if fin > 0 then 0.35 * exp(-5 * fin) * cos(9 * fin) else 0))
		local pr = 1.5 + 0.12 * nr
		for i = 1, ile do
			if nr == 6 then -- perły dookoła grzywy: krążą w płaszczyźnie godła, przeciwnie niż promienie, więc nie zasłaniają pyska
				local a = TAU * i / ile - 0.7 * g - (if fin > 0 then 3 * wyjscie(min(1, fin / 1.2), 3) else 0)
				self:_kostka(OD_RAMKI + i, ekran * CF(0.86 * r * sin(a), 0.86 * r * cos(a), 0.02 * gb) * KAT(0, 0, -a), w * gb * (0.060 + 0.012 * sin(5 * g + 2 * i)), S[i % 2 + 1])
				continue
			end
			local druga = nr >= 5 and i % 2 == 0 -- dwa skrzyżowane pierścienie
			local a = TAU * i / ile + (if druga then -pr else pr) * g + (if fin > 0 then 3 * wyjscie(min(1, fin / 1.2), 3) else 0)
			local p = V3(r * cos(a), (if druga then -0.36 else 0.36) * r * sin(a + 0.6), r * sin(a))
			self:_kostka(OD_RAMKI + i, CF(srG) * cf.Rotation * CF(p) * KAT(0, -a, 0), w * gb * (0.050 + 0.007 * nr) * (0.8 + 0.2 * sin(6 * g + 2 * i)), S[i % 4 + 1])
		end
	end
	-- snopy: przy wybuchu z grzbietu, potem od rzadkich stoją za godłem; przy MYTHIC to promienie słońca dookoła godła
	for i = 1, SNOPOW do
		local ud = exp(-5 * wyb) + (if fin > 0 then 0.22 * nr * exp(-1.6 * fin) else 0)
		local a = min(1, M.snop + 0.8 * ud)
		if a < 0.04 then break end
		for j = 1, W_SNOPIE do
			local z = OD_SNOPOW + (i - 1) * W_SNOPIE + j
			local y = (j + (0.9 + 0.1 * nr) * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
			if nr == 6 then -- dziesięć schodkowych promieni powoli obraca się za godłem
				local p, dalej = (i - 1) * 2 + (j - 1) // 2, (j - 1) % 2
				local wz = wyjscie(clamp((g - 0.12 - 0.02 * p - 0.10 * dalej) / 0.34, 0, 1), 3)
				if wz < 0.05 then continue end
				local a = TAU * p / 10 + 0.32 * g
				local dl = (if dalej == 0 then 0.32 else 0.56) * wz * (1 + (if fin > 0 then 0.5 * exp(-3 * fin) else 0) + 0.05 * sin(3 * g + 2.1 * p))
				local od = if dalej == 0 then 0.50 else 0.86
				self:_plytka(z, ekran * KAT(0, 0, a) * CF(0, gb * (od + dl / 2), -0.12 * gb), V3(gb * (if dalej == 0 then 0.10 else 0.19), gb * dl, 0.05 * gb), if p % 2 == 0 then S[1] else self.zloto)
			else
				local dlg = 1.5 + 0.42 * nr + (if fin > 0 then 0.6 * nr else 2.0) * min(1, ud)
				local bok = (i - (SNOPOW + 1) / 2) * 0.42
				self:_kostka(z, plasko * CF(V3(bok, 0.35 * sin(i * 2.4), 0) + V3(bok * (0.8 + 0.35 * dlg), 0, dlg) * y), (0.30 + 0.03 * nr) * a ^ 0.7 * min(1, 6 * y) * (1 - y) ^ 0.6, S[(i + j) % 3 + 1])
			end
		end
	end
	if g < 0 then return end
	-- iskry: rozprysk z godła, potem spokojny strumień ze stron; legenda tryska złotą fontanną
	local q = if fin > 0 and nr >= 2 then fin else g
	for i = od1, PAR do
		if i - od1 >= M.isk then break end
		local y = q / (0.45 + 0.35 * los(i, 1))
		local kr = KAT(3 * e + i, 2 * e + 2 * i, 0)
		if y < 1 then
			local a = TAU * (i + los(i, 2)) / M.isk
			local v = 2.4 + 0.45 * nr + 1.4 * los(i, 4)
			iskra(self, i, function(z)
				local w = 1 - (1 - max(0, z)) ^ 2.6
				return srG + prawo * (v * cos(a) * w) + V3(0, v * sin(a) * w - 1.4 * z * z, 0) + n * (0.8 * los(i, 3) * w)
			end, y, 0.12, 0.30 * (1 - y) ^ 0.7, kr, S[i % 6 + 1], S[2])
			continue
		end
		if M.font and fin > 0 and fin < 5 then
			local ZYCIE = 1.15 + 0.35 * los(i, 1)
			local c = fin + 3 * los(i, 2)
			local z0, k = c % ZYCIE, c // ZYCIE + i * 7
			local a = TAU * los(k, 3)
			local vx, vy = 1.3 + 1.7 * los(k, 4), 8.0 + 2.2 * los(k, 5)
			iskra(self, i, function(z)
				local t = max(0, z) * ZYCIE
				return sr + V3(vx * cos(a) * t, vy * t - 9.5 * t * t, vx * sin(a) * t)
			end, z0 / ZYCIE, 0.05, 0.34 * min(1, 10 * z0) * (1 - z0 / ZYCIE) ^ 0.5, kr, S[i % 4 + 1], S[2])
			continue
		end
		local ZYCIE = 0.8 + 0.5 * los(i, 1)
		local z0 = ((e + 3 * los(i, 2)) % ZYCIE) / ZYCIE
		local k = (e + 3 * los(i, 2)) // ZYCIE + i * 7
		iskra(self, i, function(z)
			local bok = (los(k, 3) - 0.5) * 2.8 * (0.55 + 0.6 * z) + 0.22 * sin(z * 5 + i)
			return sr + prawo * bok + wg * ((los(k, 4) - 0.5) * 1.8 + 0.8 * z) + n * (0.1 + (1.7 + 1.1 * los(k, 5)) * (1 - (1 - z) ^ 2))
		end, z0, 0.09, 0.24 * min(1, z0 * 8) * (1 - z0) ^ 0.8, kr, S[i % 6 + 1], S[2])
	end
	if wicher then self:_wicher(s, e, 1, 4.6, 6.2) end
end

-- barwa stron: → barwa, jak mocno barwi (0–1), puls po ostatniej zmianie (1 → 0). kl: szczebel tej kartki albo nil, gdy leci na oślep
function E.odcien(nrKartki, kl) return if kl then BLADE[kl]:Lerp(BARWY[kl], min(0.9, 0.40 + 0.10 * kl)) elseif nrKartki < 1 then BLYSK else NEUTRALNE[nrKartki % 2 + 1] end
E.BLYSK = BLYSK

function E:usun()
	self.koniec = true
	self.cc:Destroy()
	self.dom:Destroy()
end
return E
