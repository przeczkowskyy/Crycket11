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
-- SECRET: _mrok (rozpad, ciemne klocki na placu i za kotkiem, czas wstecz, „???”), potem w _final godło w obręczy zaćmienia, a zamiast iskier _ruch: bańki głębiny, płatki lotosu albo ramiona galaktyki.
-- NOTATNIKI 7–9 mają własne światło kartek na oślep i drugą ramkę: zorza, neonowe światła, wieniec (TEMATY).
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
local ZIEM_X, ZIEM_Z = 5, 3 -- SECRET: tyle klocków przykrywa plac, żeby jasny bruk nie świecił w mroku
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
E.TAJNE = RGB(255, 206, 96) -- światło SECRET: ciepłe złoto
local CZARNE = { RGB(9, 8, 14), RGB(17, 15, 26) } -- mrok, zanim wiadomo, który to sekret
local TAJNE = { -- ob: obwódka godła; noc: barwy klocków za nim po wybuchu; ruch: rodzaj i barwy kostek
	otchlan = { ob = RGB(255, 196, 70), noc = { RGB(7, 13, 50), RGB(12, 22, 78) }, ruch = "banki", b = { RGB(58, 98, 236), RGB(110, 180, 255), RGB(38, 66, 190), RGB(255, 214, 120) } },
	lotos = { ob = RGB(214, 138, 40), noc = { RGB(7, 7, 10), RGB(17, 17, 22) }, ruch = "platki", b = { RGB(244, 240, 234), RGB(214, 208, 204), RGB(250, 248, 244), RGB(226, 218, 214) }, jeden = RGB(214, 26, 44) },
	geneza = { ob = RGB(255, 240, 200), noc = { RGB(9, 6, 20), RGB(19, 11, 40) }, ruch = "gwiazdy", b = { RGB(255, 206, 90), RGB(150, 84, 240), RGB(255, 236, 176), RGB(86, 120, 240) } },
}
-- notatniki, które mają własny charakter, zanim bęben zacznie się wspinać: światło kartek (dwie barwy na oślep, żadna nie jest barwą rzadkości), barwy kostek i co robi druga ramka
local TEMATY = {
	notes7 = { swiatlo = { blada(RGB(170, 240, 250)), blada(RGB(190, 186, 255)) }, b = { RGB(120, 246, 214), RGB(110, 214, 255), RGB(170, 150, 255), RGB(236, 250, 255) }, ramka = "zorza" },
	notes8 = { swiatlo = { blada(RGB(255, 150, 226)), blada(RGB(120, 236, 255)) }, b = { RGB(255, 70, 190), RGB(50, 232, 255), RGB(168, 104, 248), RGB(255, 190, 240) }, ramka = "neon" },
	notes9 = { swiatlo = { blada(RGB(255, 236, 190)), blada(RGB(186, 216, 255)) }, b = { RGB(255, 206, 96), RGB(255, 250, 238), RGB(236, 170, 50), RGB(120, 190, 255) }, ramka = "wieniec" },
}

---------------------------------------------------------------- drabina finału (klasa 1–6)
-- isk: par iskier po wybuchu; orb: kostek krąży dookoła godła; snop: jak mocne zostają snopy; ziemia: ile fal idzie po ziemi przy pełnej liczbie; font: tryska fontanna; noc: ile zostaje mroku
local MOC = {
	{ isk = 2, orb = 0, snop = 0, ziemia = 0, noc = 0 },
	{ isk = 4, orb = 0, snop = 0, ziemia = 1, noc = 0.06 },
	{ isk = 6, orb = 8, snop = 0.18, ziemia = 1, noc = 0.22 },
	{ isk = 9, orb = 12, snop = 0.34, ziemia = 1, noc = 0.34 },
	{ isk = 14, orb = 16, snop = 0.55, ziemia = 2, noc = 0.42, font = true },
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 3, noc = 0.60 }, -- świat ciemnieje mniej, bo za godłem stoi NOC z klocków, a złoto ma świecić
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 3, noc = 0.55 },
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 4, noc = 0.55 },
}
local ODSTEP = { 0.42, 0.42, 0.42, 0.42, 0.42, 0.85, 0.85, 0.85 } -- między falami po ziemi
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
	{ V3(0.10, 13.4, -11.0), 13.2, V3(0, 7.30, -4.40), 2.40, 1, 2 },
	{ V3(0.10, 13.2, -11.0), 11.4, V3(0, 7.35, -4.40), 2.30, 1, 3 },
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
	local ob = if rz.nr == 8 then (TAJNE[skill] or TAJNE.geneza).ob elseif rz.nr == 5 and suma / max(1, ile) > 0.16 then Color3.fromHex(g.tlo) else rz.kolor:Lerp(BIEL, 0.15) -- na złotym feniksie złota obwódka by zniknęła, za to czarnemu smokowi jest potrzebna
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
-- „?” z pikseli: złoto w ciemnej obwódce; trzy kopie wypadają z książki
local PYT = {
	"...######...",
	"..########..",
	".####..####.",
	".###....###.",
	".###....###.",
	".......####.",
	"......####..",
	".....####...",
	"....####....",
	"....###.....",
	"............",
	"....###.....",
	"....###.....",
	"....###.....",
}
local function zbudujPyt()
	local function pelne(x, y) return y >= 1 and y <= #PYT and x >= 1 and x <= 12 and string.sub(PYT[y], x, x) == "#" end
	local Z1, Z2, Z3, OB = L.E(RGB(255, 232, 140)), L.E(RGB(250, 190, 56)), L.E(RGB(206, 122, 24)), L.E(RGB(44, 26, 20))
	return L.plaskorzezba(16, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 16) - 1, 15 - floor((py + 0.5) * 16)
		if pelne(x, y) then
			return if not pelne(x, y - 1) or not pelne(x - 1, y) then Z1 elseif not pelne(x, y + 1) or not pelne(x + 1, y) then Z3 else Z2, 0.10
		end
		for a = -1, 1 do for b = -1, 1 do if pelne(x + a, y + b) then return OB, 0.05 end end end
		return nil, 0
	end)
end
function E:wezTajne(skill) -- prawdziwe godło, „???” i klocki na plac: powstają w tle, gdy gracz patrzy na zwykły wynik
	self:wezGodlo(skill, true)
	self.ziemia, self.ziemCf = {}, {}
	for i = 1, ZIEM_X * ZIEM_Z do
		local k = niewidoczna("Ziemia")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.SmoothPlastic, CZARNE[i % 2 + 1]
		k.CFrame, k.Parent = DALEKO, self.dom
		self.ziemia[i], self.ziemCf[i] = k, DALEKO
	end
	task.spawn(function()
		while gotowe["?"] == "budowa" do task.wait() end
		if not gotowe["?"] then
			gotowe["?"] = "budowa"
			local ok, x = pcall(zbudujPyt)
			gotowe["?"] = if ok then x else nil
			if not ok then warn("Znak zapytania: " .. tostring(x)) end
		end
		if self.koniec or not gotowe["?"] then return end
		self.pyt = {}
		for i = 1, 3 do
			local m = gotowe["?"]:Clone()
			m.Name, m.CFrame, m.Parent = "Pytajnik", DALEKO, self.dom
			self.pyt[i] = m
		end
	end)
end
function E:_rozpad() -- zwykły wynik przestaje istnieć: jego godło rozsypuje się na kostki
	self.rozpadl, self.rozP, self.barwyZ = true, self.godW, self.barwyS
	if self.godlo then self.godlo:Destroy() end
	self.godlo, self.godlo2, self.godOd, self.godW, self.barwyS = self.godlo2, nil, nil, nil, nil
	for i, k in self.noc do k.Color = CZARNE[i % 2 + 1] end
end
function E:wezGodlo(skill, tajne) -- w tle; scena nie czeka: gdy siatka jest gotowa po wybuchu, godło wyskoczy chwilę później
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
		if tajne and not self.rozpadl then self.godlo2 = m elseif not tajne and self.rozpadl then m:Destroy() else self.godlo = m end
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
	local wsch = if nr >= 6 then wyjscie(min(1, q / 0.62), 3) else 1 -- MYTHIC: wschodzi znad książki jak słońce, z jednym obrotem, i przez resztę pokazu stoi przodem
	local p = V3(0, 5, -4.5):Lerp(G[1], wsch):Lerp(G[3], w) + V3(0, (if nr >= 6 then 0.3 * (1 - min(1, w)) else 0) * sin(2.4 * q) + 0.09 * sin(1.9 * e), 0)
	local bok = mix(G[2] * (0.25 + 0.75 * wsch), G[4], min(1, w)) * (1 - exp(-10 * q) * cos(15 * q))
	local spl = 0 -- dodatnie: wyższe i węższe
	if z > 0 then spl -= 0.34 * exp(-9 * z) * cos(17 * z) * min(1, 20 * z) end
	for i = 0, 3 do -- każdy wylatujący znak odbija się od godła
		local x = e - o.ZNAK_OD - i * o.ZNAK_CO
		if x > 0 and x < 0.5 then spl -= 0.16 * exp(-13 * x) * cos(22 * x) end
	end
	local kat = -TAU * G[5] * (1 - wyjscie(min(1, q / (if nr >= 6 then 0.70 else 0.62 * (o.BANER - o.GODLO))), 3)) + 0.32 * sin(1.5 * (e - o.BANER)) * gladko(0, 0.8, z)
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
	if o and o.ROZPAD and not self.rozpadl then self:_rozpad() end
	local Z = o and o.T
	if Z and e > Z.RYSA then e = Z.RYSA end -- SECRET: zwykły wynik zastyga razem z każdą kostką w powietrzu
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
	local tj = if o and o.ROZPAD then o else Z -- SECRET: jego chwile
	local mr = if o and o.ROZPAD then gladko(o.ROZPAD, o.ROZPAD + 0.5, e) else 0
	local budzi = if s.mrok then gladko(o.WSTECZ, o.PYTAJ, e) else 1 -- światło wraca do książki, gdy strony lecą wstecz
	local wolno = 1 - gladko(1.2, 2.4, s.tempo) -- przyspieszona scena przygasa i podjeżdża słabiej, żeby nic nie błyskało
	local gasnie = if wyb < 0 then (0.30 + 0.42 * wolno) * ci else 0 -- w ciszy strony ciemnieją, zostaje tylko punkt światła na grzbiecie
	if s.mrok then gasnie = max(gasnie, mr * (0.72 - 0.62 * budzi)) end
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
		if nr == 8 then
			local x = TAJNE[a.id] or TAJNE.geneza
			self.barwyS = { self.zloto, L.E(RGB(255, 226, 132)), L.E(x.b[1]), L.E(x.b[2]), L.E(x.b[3]), self.zloto }
		else self.barwyS = { r, r:Lerp(BIEL, 0.45), L.E(a.a), a.a:Lerp(BIEL, 0.3), L.E(a.b), r } end
	end
	local S = self.barwyS

	---- siła światła: rośnie z napięciem i szczeblem, w ciszy przygasa, przy wybuchu uderza, potem zostaje tym mocniejsza, im rzadszy skill
	local sila
	if s.mrok then
		sila = mix(0.45, 0.04, mr) + 1.0 * budzi * (1 - 0.75 * ci) + 0.8 * exp(-6 * abs(e - o.PYTAJ))
	elseif wyb < 0 then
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
	local rysy = 0
	if tj then -- z każdą rysą świat gaśnie o stopień (powoli, bez mrugania), po rozpadzie zapada mrok
		for i = 1, 3 do rysy += gladko(tj.RYSY[i], tj.RYSY[i] + 0.4, s.e) / 3 end
		if Z then ciemno += 0.66 * rysy else ciemno = mix(mix(M.noc + 0.66, 1.15, mr), M.noc, if wyb > 0 then 1 - exp(-1.6 * wyb) else 0) end
	end
	if s.zo then ciemno *= ga end
	local cc = self.cc
	cc.Enabled = ciemno > 0.01
	cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.09 * ciemno, 0.06 * ciemno, 0.08 * ciemno, BIEL:Lerp(NOC:Lerp(kol, if wyb > 0 then 0.04 * nr * exp(-4 * wyb) else 0.05 * sz), min(1.25, ciemno)) -- po wybuchu noc jest fioletowa, inaczej złoty lew robi się czerwony

	if s.mrok or Z and rysy > 0 then -- mrok przygasza też samego kotka, ale na „???” wraca światło, więc złoto jest złote
		local x = if Z then 0.55 * rysy else mix(0.55, 1, mr) * (1 - 0.92 * gladko(o.WSTECZ_K - 0.5, o.PYTAJ + 0.1, e))
		cc.TintColor, cc.Brightness = cc.TintColor:Lerp(RGB(118, 112, 158), 0.85 * x), cc.Brightness - 0.05 * x
		if s.mrok then cc.TintColor = cc.TintColor:Lerp(RGB(255, 236, 214), 0.75 * gladko(o.WSTECZ_K - 0.5, o.PYTAJ + 0.1, e)) end
	elseif nr == 8 and wyb > 0 then
		cc.TintColor = cc.TintColor:Lerp(RGB(255, 240, 224), 0.75) -- fioletowa noc brudziłaby złoto i biel lotosu
	end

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
	elseif s.mrok then self:_mrok(s, e, o, ci)
	elseif e < s.BUCH then self:_zamkniety(s, e, T)
	elseif wyb < 0 then self:_napiecie(s, e, st, sz, kr, ci, sila, ga, T)
	else self:_final(s, e, wyb, fin, nr, M, S, srG, gb or 0)
	end
	if o and o.ROZPAD then
		if wyb > 0 and not self.nocS then -- wiadomo już, który to sekret: noc bierze jego barwę
			self.nocS = true
			local N = (TAJNE[s.w.skill] or TAJNE.geneza).noc
			for _, lista in { self.noc, self.ziemia } do for i, k in lista do k.Color = N[i % 2 + 1] end end
		end
		self:_noc(s, e - o.ROZPAD - 0.10, zam)
	elseif nr >= 6 and wyb > 0 then self:_noc(s, wyb, zam)
	end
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
	local czerwien = BARWY[if o and o.nr >= 7 and st >= 6 then 7 else 6]
	local TEM = TEMATY[s.m.id]
	local tem = if TEM then 1 - gladko(2.2, 2.8, sz) else 0 -- własny charakter notatnika ustępuje, gdy bęben wchodzi na niebieską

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
			local jak = if peka then max(6, st) else st
			self:_kostka(OD_RAMKI2 + i, plasko * CF(q * (0.9 + (1.9 + 0.55 * jak) * wyjscie(x)) + V3(0, 0, 0.4)), (0.20 + 0.045 * jak) * (1 - x) ^ 0.7, if peka then czerwien else T[i % 3 + 1])
		elseif tem > 0.02 then
			local w = tem * ga * gladko(0, 0.4, e - s.BUCH - 0.35) * (1 - ci)
			local k = TEM.b[i % #TEM.b + 1]
			if w < 0.05 then continue end
			if TEM.ramka == "zorza" then -- dwie zasłony światła falują po obu stronach książki, od zieleni przy łapkach do fioletu u góry
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local u = j / (W_RAMCE / 2 - 1)
				local h = (0.95 + 0.42 * sin(2.1 * e + 4.4 * u + str) + 0.22 * sin(3.7 * e - 7 * u)) * w
				self:_plytka(OD_RAMKI2 + i, plasko * CF(str * (2.15 + 0.5 * h + 0.16 * sin(1.6 * e + 4 * u)), 3.6 * u - 1.75, 0.3 + 0.25 * sin(1.6 * e + 5 * u)), V3(h, 0.34 * w, 0.10), TEM.b[clamp(floor(u * 3 + 0.35 * sin(0.9 * e)), 0, 2) + 1])
			elseif TEM.ramka == "neon" then -- osiem świateł z ogonem mknie po torze ze schodków
				local wz, og = (i - 1) // 2, (i - 1) % 2
				local q2 = obwod(wz / 8 * 4 + 1.05 * e * (if wz % 2 == 0 then 1 else -1) - 0.13 * og * (if wz % 2 == 0 then 1 else -1))
				local pion = abs(q2.X) > 0.999
				self:_plytka(OD_RAMKI2 + i, plasko * CF(q2 * V3(2.62, 1.92, 0) + V3(0, 0, if wz % 2 == 0 then 0.35 else 0.15)), (if pion then V3(0.18, 0.62, 0.14) else V3(0.62, 0.18, 0.14)) * (w * (1 - 0.4 * og)), if wz % 2 == 0 then TEM.b[1] else TEM.b[2])
			else -- wieniec: po osiem listków z każdej strony, rosną od dołu i kołyszą się
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local a = -0.95 + 0.27 * j
				local r = V3(str * cos(a) * 3.05, sin(a) * 2.2, 0.3 + 0.08 * sin(2.4 * e + j))
				local ros = gladko(0.05 * j, 0.05 * j + 0.35, e - s.BUCH - 0.35)
				self:_plytka(OD_RAMKI2 + i, plasko * CF(r) * KAT(0, 0, str * (a - 0.75 + 0.14 * sin(1.8 * e + 0.6 * j))), V3(0.20, 0.52, 0.12) * (w * ros), if j % 3 == 2 then TEM.b[3] else TEM.b[1])
			end
		elseif sz > 2.5 then
			local a = 0.55 * (sz - 2.2) * e
			local c, z = cos(a), sin(a)
			local r = V3(q.X * c - q.Y * z, q.X * z + q.Y * c, 0) * (2.7 + 0.10 * sz) * (1 - 0.92 * ci)
			self:_kostka(OD_RAMKI2 + i, plasko * CF(r + V3(0, 0, 0.1)) * KAT(0, 0, a), (0.07 + 0.045 * (sz - 2.5)) * (0.75 + 0.25 * sin(e * 5 + i * 1.57)) * ga * gladko(2.5, 3, sz), T[i % 3 + 1])
		end
	end
	if ci > 0 then self:_kostka(PUNKT, plasko * CF(0, 0, 0.5) * KAT(0, 0, 2.5 * e), mix(0.1, 0.36, ci) * (1 + 0.08 * sin(e * 60)), if s.K and st >= 6 then czerwien else BLYSK) end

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
		end, y, 0.09, ga * (0.20 + 0.015 * sz) * min(1, y * 8) * (1 - y) ^ 0.8, KAT(3 * e + i, 2 * e + 2 * i, 0), if peka and i % 2 == 0 then czerwien elseif tem > 0.5 and i % 3 ~= 0 then TEM.b[i % #TEM.b + 1] else T[i % 3 + 1], T[1])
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
	for i, k in self.ziemia or {} do -- SECRET: ciemne klocki rozchodzą się spod kotka po całym placu
		local x, y = (i - 1) % ZIEM_X - (ZIEM_X - 1) / 2, (i - 1) // ZIEM_X
		local u = if zam > 0 then u0 else wyjscie(clamp((wyb - 0.02 - 0.10 * abs(x) - 0.10 * y) / 0.40, 0, 1), 3)
		if u < 0.03 then self.ziemCf[i] = DALEKO continue end
		self.ziemCf[i] = s.cf * CF(x * 15, 0.04 - 0.5 * 0.8, 6 - 12 * y)
		k.Size = V3(15 * u, 0.8, 12 * u)
	end
	if self.ziemia then workspace:BulkMoveTo(self.ziemia, self.ziemCf, Enum.BulkMoveMode.FireCFrameChanged) end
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

---- SECRET: ruch, po którym poznaje się skill; g: 0–1, jak mocno już widać. Zajmuje wszystkie kostki iskier.
function E:_ruch(s, e, g)
	local cf = s.cf
	local x = TAJNE[s.w.skill] or TAJNE.geneza
	local B = self.tajneB
	if not B then
		B = {}
		for i, k in x.b do B[i] = L.E(k) end
		self.tajneB = B
	end
	local q = e - s.os.ZNAK_OD
	for i = 1, 2 * PAR do
		local p, roz, kr
		local kol = B[i % #B + 1]
		if x.ruch == "platki" then -- białe płatki opadają, kołysząc się; jeden jest czerwony, większy i spada najwolniej
			local jeden = i == 1
			local ZYCIE = if jeden then 9 else 4.6 + 2.4 * los(i, 1)
			local h = (q / ZYCIE + (if jeden then 0.02 else los(i, 2))) % 1
			local bok = if jeden then 3.3 else (los(i, 3) - 0.5) * 21
			local kol2 = sin(1.5 * q + 6 * los(i, 4))
			p = V3(bok + 1.1 * kol2, 13.5 - 13.5 * h, if jeden then -4.6 else -3 - 13 * los(i, 5))
			roz = V3(0.50, 0.74, 0.08) * ((if jeden then 1.7 else 1.0 + 0.6 * los(i, 6)) * min(1, 9 * h, 9 * (1 - h)))
			kr = KAT(0.9 + 0.5 * kol2, 0.8 * q * (if i % 2 == 0 then 1 else -1) + i, 0.8 * kol2)
			if jeden then kol = L.E(x.jeden) end
		elseif x.ruch == "banki" then -- wir głębiny: kostki wznoszą się spiralą i zacieśniają, co czwarta jest złotą gwiazdą
			local h = (q / (3.4 + 1.8 * los(i, 1)) + los(i, 2)) % 1
			local a = TAU * i / (2 * PAR) * 3 + 0.7 * q + 2.2 * h
			local r = mix(10.5, 5.0, h)
			p = V3(r * cos(a), 0.2 + 14.5 * h + 0.35 * sin(2.6 * q + i), -5.5 + 0.8 * r * sin(a))
			local b = (0.24 + 0.34 * los(i, 3)) * min(1, 7 * h, 7 * (1 - h))
			roz, kr = V3(b, b, b), KAT(0, a, 0)
		else -- dwa ramiona galaktyki rozwijają się ze środka nieba
			local h = (0.10 * q + (i // 2) / PAR) % 1
			local a = (i % 2) * pi + 4.2 * h ^ 0.7 - 0.34 * q
			local r = 1.5 + 13.5 * h ^ 0.8
			p = V3(r * cos(a), 11.8 + 0.72 * r * sin(a), -15 + 0.25 * r * sin(a))
			local b = (0.34 + 0.62 * los(i, 3)) * min(1, 6 * h, 5 * (1 - h)) * (0.85 + 0.15 * sin(3 * q + i))
			roz, kr = V3(b, b, b), KAT(0, 0, a)
		end
		if s.kamP then roz *= gladko(3.0, 6.0, (cf * p - s.kamP).Magnitude) end
		self:_plytka(i, cf * CF(p) * kr, roz * g, kol)
	end
end

---- SECRET, od rozpadu zwykłego wyniku do wybuchu prawdziwego
function E:_mrok(s, e, o, ci)
	local cf = s.cf
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n)
	local zl, jz = L.E(E.TAJNE), L.E(RGB(255, 226, 132))
	local q = e - o.ROZPAD
	local w = e - o.WSTECZ
	local GWIAZDA = V3(0, 8.1, -4.6) -- tu wpadają na siebie znaki zapytania; stąd światło znaków nazwy

	if q < 0.9 then -- zwykłe godło rozsypuje się i spada na plac
		local S = self.barwyZ or self.tony
		local skad = self.rozP or cf * V3(0, 6.3, -4.2)
		for i = 1, 2 * PAR do
			local u = q / (0.60 + 0.28 * los(i, 1))
			if u < 1 then
				local a, v = TAU * (i * 0.618 % 1), 1.6 + 2.6 * los(i, 2)
				local p = skad + prawo * (v * cos(a) * u) + V3(0, (1.6 * sin(a) + 1.5) * u - 6.2 * u * u, 0) + n * (0.8 * los(i, 3) * u)
				self:_kostka(i, CF(p) * KAT(5 * u + i, 3 * u, 0), (0.24 + 0.18 * los(i, 5)) * (1 - u) ^ 0.5, S[i % #S + 1])
			end
		end
	elseif e < o.PYTAJ then -- czas się cofa: światło z całego placu wraca spiralą do książki, coraz gęściej
		local gest = gladko(-0.2, o.WSTECZ_K - o.WSTECZ, w) * (1 - gladko(o.WSTECZ_K, o.WSTECZ_K + 0.25, e))
		for i = 1, PAR do
			local ZYCIE = 0.95 - 0.35 * gest
			local c = (e + 3 * los(i, 2)) / ZYCIE
			local y, k = c % 1, c // 1 + i * 7
			local b = gest * 1.5 - i / PAR
			if b <= 0 then continue end
			local a0, r0, h0 = TAU * los(k, 3), 3.4 + 2.2 * los(k, 4), 0.4 + 2.6 * los(k, 5)
			iskra(self, i, function(z)
				local u = clamp(z, 0, 1) ^ 1.7
				local a, r = a0 - 3.2 * u, r0 * (1 - u)
				return sr + prawo * (r * cos(a)) + wg * (r * sin(a)) + n * (h0 * (1 - u) + 0.1)
			end, y, 0.10, 0.34 * min(1, 5 * y) * (1 - 0.5 * y) * min(1, 3 * b), KAT(3 * e + i, 2 * e, 0), if i % 3 == 0 then jz else zl, zl)
		end
	else
		self:_ruch(s, e, 0.9 * gladko(o.ZNAK_OD, o.WYBUCH, e) * (1 - 0.7 * ci)) -- razem ze znakami budzi się ruch skilla
	end

	-- ramka z kostek krąży wstecz dookoła stron i zacieśnia się; potem słucha uderzeń
	local jest = gladko(0.5, 1.1, q)
	local sc = gladko(0, o.WSTECZ_K - o.WSTECZ, w)
	for i = 1, W_RAMCE do
		local p = obwod((i / W_RAMCE * 4 - 0.25 * q - 1.5 * sc * sc) % 4) * V3(2.75 - 0.30 * sc, 2.10 - 0.25 * sc, 0) * (1 - 0.9 * ci)
		self:_kostka(OD_RAMKI + i, plasko * CF(p + V3(0, 0, 0.22)), jest * (0.07 + 0.11 * sc + 0.03 * sin(5 * e + 2 * i)) * (1 - 0.6 * ci), if i % 4 == 0 then jz else zl)
	end
	-- z grzbietu wyrasta światło, gdy strony lecą wstecz; gaśnie na chwilę przed „???” i zostaje jako cienki słup pod znakami
	local sw = 0.15 * jest + sc * (1 - 0.85 * gladko(o.WSTECZ_K, o.WSTECZ_K + 0.2, e) * (1 - gladko(o.PYTAJ, o.PYTAJ + 0.1, e))) * (1 - 0.55 * gladko(o.PYTAJ + 0.4, o.ZNIKA, e)) * (1 - ci)
	for i = 1, SNOPOW do
		local bok = (i - (SNOPOW + 1) / 2) * 0.40
		local dlg = 0.4 + 3.4 * sw
		for j = 1, W_SNOPIE do
			local y = (j + 1.3 * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
			self:_kostka(OD_SNOPOW + (i - 1) * W_SNOPIE + j, plasko * CF(bok * (1 + 0.25 * dlg * y), 0.35 * sin(i * 2.4), dlg * y), (0.10 + 0.26 * sw) * min(1, 6 * y) * (1 - y) ^ 0.6 * min(1, 4 * sw), if (i + j) % 3 == 0 then jz else zl)
		end
	end
	if e < o.PYTAJ then return end

	-- „???”: wyskakują po jednym, wiszą, po czym wpadają na siebie i zostaje z nich jedna gwiazda
	local ku = if s.kamP then s.kamP - cf * GWIAZDA else n
	local gz = (ku * V3(1, 0.62, 1)).Unit
	local gx = Y:Cross(gz).Unit
	local ekran = CFrame.fromMatrix(cf * GWIAZDA, gx, gz:Cross(gx), gz)
	local zb = clamp((e - o.ZNIKA) / 0.34, 0, 1)
	for i, m in self.pyt or {} do
		local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
		if x <= 0 or zb >= 1 then
			if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
			continue
		end
		local u = wyjscie(min(1, x / 0.42), 3)
		local cel = ekran * CF((i - 2) * 3.3 * (1 - zb * zb), 0.22 * sin(3 * x) + 0.5 * exp(-5 * x) * sin(11 * x), 0)
		local bok = 4.1 * mix(0.2, 1, u) * (1 - exp(-9 * x) * cos(15 * x)) * (1 - 0.85 * zb ^ 3)
		m.Size = V3(bok, bok, bok)
		m.CFrame = cel.Rotation * KAT(0, -TAU * (1 - u) + 0.28 * sin(1.8 * x + i) + 5 * zb * zb, 0) + (sr + n * 0.4):Lerp(cel.Position, u)
	end
	-- przy każdym uderzeniu kwadrat z kostek rozchodzi się od znaku zapytania albo od gwiazdy
	local od, gdzie, moc = o.PYTAJ, cf * GWIAZDA, 1
	for i = 0, 2 do if e >= o.PYTAJ + i * o.PYT_CO then od, gdzie = o.PYTAJ + i * o.PYT_CO, ekran * V3((i - 1) * 3.3, 0, 0) end end
	if e >= o.ZNIKA + 0.30 then od, gdzie = o.ZNIKA + 0.30, cf * GWIAZDA end
	for i = 0, 3 do
		local x = o.ZNAK_OD + i * o.ZNAK_CO + o.LOT
		if e >= x then od, gdzie, moc = x, cf * GWIAZDA, 1.5 + 0.35 * i end
	end
	local x = (e - od) / 0.44
	if x < 1 then
		for i = 1, W_RAMCE do
			self:_kostka(OD_RAMKI2 + i, (ekran.Rotation + gdzie) * CF(obwod((i - 0.5) / W_RAMCE * 4) * (1.3 + 2.0 * moc * wyjscie(x)) - V3(0, 0, 0.5)), 0.30 * moc ^ 0.5 * (1 - x) ^ 0.7, if i % 2 == 0 then zl else jz)
		end
	end
	if e > o.ZNIKA + 0.25 then -- gwiazda rośnie z każdym znakiem, a w ciszy kurczy się do punktu i spada na strony
		local ile = clamp((e - o.ZNAK_OD - o.LOT) / o.ZNAK_CO + 1, 0, 4)
		local b = (0.34 + 0.09 * ile) * (1 + 0.35 * exp(-7 * (e - od))) * (1 - 0.65 * ci)
		self:_kostka(PUNKT, CF((cf * GWIAZDA):Lerp(sr + n * 0.5, ci * ci)) * ekran.Rotation * KAT(0.6, 0, 1.4 * e), b, jz)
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
	local tajne = nr == 8
	local wicher = nr == 6 or nr == 7 -- kartki dalej krążą, tylko szerzej, więc nie zasłaniają godła ani banera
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
			if tajne then -- perły zaćmienia krążą po zewnętrznej stronie obręczy, na przemian duże i małe
				local a = TAU * i / ile + 0.42 * g + (if fin > 0 then 3 * wyjscie(min(1, fin / 1.2), 3) else 0)
				local rr = gb * (1.02 + 0.55 * (1 - w)) + (if fin > 0 then 0.35 * gb * exp(-5 * fin) * cos(9 * fin) else 0)
				self:_kostka(OD_RAMKI + i, ekran * CF(rr * sin(a), rr * cos(a), 0.02 * gb) * KAT(0, 0, -a), w * gb * (if i % 2 == 0 then 0.075 else 0.040), if i % 2 == 0 then S[3] else S[2])
				continue
			elseif nr >= 6 then -- perły dookoła grzywy: krążą w płaszczyźnie godła, przeciwnie niż promienie, więc nie zasłaniają pyska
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
			if tajne then -- ZAĆMIENIE: dwadzieścia belek zamyka się w złotą obręcz dookoła godła, od dołu obiema stronami
				local p = (i - 1) * W_SNOPIE + j
				local wz = wyjscie(clamp((g - 0.05 - 0.022 * abs(p - 10.5)) / 0.30, 0, 1), 3)
				if wz < 0.05 then continue end
				local a = TAU * (p - 0.5) / 20 + 0.05 * sin(0.8 * g)
				local R = 0.80 * gb * (1 + 0.02 * sin(2.4 * g) + (if fin > 0 then 0.18 * exp(-4 * fin) else 0))
				local gr = gb * (if p % 2 == 0 then 0.085 else 0.055)
				self:_plytka(z, ekran * KAT(0, 0, a) * CF(0, R, -0.10 * gb), V3(2 * R * sin(pi / 20) * 1.03 * wz, gr * wz, 0.06 * gb), if p % 2 == 0 then S[1] else S[2])
			elseif nr >= 6 then -- dziesięć schodkowych promieni powoli obraca się za godłem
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
	if tajne then return self:_ruch(s, e, 1) end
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

-- barwa stron: → barwa, jak mocno barwi (0–1), puls po ostatniej zmianie (1 → 0). kl: szczebel tej kartki albo nil, gdy leci na oślep; notes: id notatnika
function E.odcien(nrKartki, kl, notes) return if kl then BLADE[kl]:Lerp(BARWY[kl], min(0.9, 0.40 + 0.10 * kl)) elseif nrKartki < 1 then BLYSK else (if TEMATY[notes] then TEMATY[notes].swiatlo else NEUTRALNE)[nrKartki % 2 + 1] end
E.BLYSK = BLYSK

function E:usun()
	self.koniec = true
	self.cc:Destroy()
	self.dom:Destroy()
end
return E
