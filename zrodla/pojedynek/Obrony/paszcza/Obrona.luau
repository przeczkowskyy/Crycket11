--!native
--!optimize 2
-- OBRONA „MAGMA MAW”: bramkarz-kowal uderza łapami w murawę, ta pęka i świeci lawą, za bramką wychodzi z ziemi lwi łeb z bazaltu,
-- rzuca się nad bramką do przodu i zatrzaskuje kły na piłce. Obrona: przegryza strzał, połyka go i wypluwa piłkę bramkarzowi. Gol: kły pękają i łeb się rozsypuje.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau.
-- Z czego to jest: rzeźby modele/skille/paszcza.py (DanePaszczy: łeb i żuchwa, DaneSkal: skały, jezioro i pęknięcia murawy), iskry, krople i odłamki z jednego roju.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasPaszczy)
local U = require(script.Parent.Uklad)
local Kot = require(script.Parent.Kot)
local Mix = require(script.Parent.Mix)
local Dane, DaneS = require(script.Parent.DanePaszczy), require(script.Parent.DaneSkal)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO = Vector3.yAxis, Vector3.zero
local M = {}
M.__index = M
local GOL, KL, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili kły siłują się z piłką
local NIGDY = 1e3
local LAP, RZUT, OTRZ = Czas.LAP or NIGDY, Czas.RZUT or NIGDY, Czas.OTRZ or NIGDY
local DRUGIE, WYLOT, OCZY, RYK, SKALY, SPLUN, ODWROT, KIEL = Moje.DRUGIE, Moje.WYLOT, Moje.OCZY, Moje.RYK, Moje.SKALY, Moje.SPLUN, Moje.ODWROT, Moje.KIEL
local RP, B0, BRAMA, STOI, PK = U.RP, U.B0, U.BRAMA, U.STOI, U.PK
local LAPY = V3(2.5, 0, 2.6) -- tu bramkarz uderza w ziemię (układ bramki)

local STAW = {} -- stawy kości w układzie bramki
for _, k in Dane.kosci do STAW[k[1]] = V3(k[3], k[4], k[5]) end
local SG = STAW.Glowa

---------------------------------------------------------------- ruch łba i żuchwy: klucze względem paszczy zamkniętej na piłce
-- łeb: czas, wysokość, w przód, rozwarcie w stopniach (+ do góry). Kiedy rusza do przodu, kły są już wyżej niż poprzeczka.
local LEB = {
	{ WYLOT, -19.5, -9.4, 0 }, { 3.56, -1.6, -9.4, 5 }, { 3.74, 0.9, -9.4, 3 }, { 3.92, 0.0, -9.4, -2 },
	{ 4.14, -0.9, -9.4, -5 }, -- przysiada przed skokiem
	{ RYK + 0.02, 2.8, -8.6, 13 }, { 4.52, 3.3, -2.6, 14 }, { 4.68, 2.5, 0.5, 10 }, { 4.86, 3.1, 0, 14 },
	{ KON, 0, 0, -1 }, { KON + 0.10, -0.35, -0.5, -3 }, { KON + 0.28, 0, 0, 0.8 }, { KON + 0.45, 0, 0, 0 }, { PEK, 0, 0, 0 },
}
-- żuchwa: czas, wysokość, w przód. Pod bramką jedzie pod ziemią.
local ZUCHWA = {
	{ WYLOT, -19.5, -9.4 }, { 3.56, -1.6, -9.4 }, { 3.74, 0.9, -9.4 }, { 3.92, 0, -9.4 }, { 4.14, -0.9, -9.4 }, { 4.27, -4.2, -8.8 }, { 4.44, -4.2, -0.6 },
	{ 4.60, 0.6, 0 }, { 4.72, 0, 0 }, { 4.90, -0.25, 0 }, { KON, 0.25, 0 }, { KON + 0.2, 0, 0 }, { PEK, 0, 0 },
}
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if GOL then -- pchana od środka: kły drżą, pysk się rozchodzi
	dodaj(LEB, { { PCHA - 0.30, 0, -0.1, 1.5 }, { PCHA, 0.7, -0.5, 7 }, { PCHA + 0.30, 1.6, -5.5, 24 }, { PCHA + 0.75, -7.0, -9.2, 46 }, { PCHA + 1.15, -24, -9.4, 60 } })
	dodaj(ZUCHWA, { { PCHA - 0.30, 0, 0 }, { PCHA, -0.2, 0.1 }, { PCHA + 0.15, -0.7, 0.3 }, { PCHA + 0.7, -4.5, 0.3 } })
else
	dodaj(LEB, {
		{ PCHA - 0.34, 0, 0, 0 }, { PCHA - 0.12, 0.5, 0, 3.5 }, -- krótki zamach
		{ PCHA, -0.4, 0.1, -6.5 }, { PCHA + 0.10, -0.55, 0.1, -7 }, -- PRZEGRYZA
		{ PCHA + 0.19, 0, 0, -3.8 }, { PCHA + 0.27, -0.5, 0, -7 }, -- żuje i połyka
		{ SPLUN - 0.03, -0.4, -0.5, -6 }, { SPLUN + 0.05, 0.6, 0.6, 7 }, { SPLUN + 0.24, -0.3, 0, -4.5 }, -- wypluwa piłkę
		{ 11.95, -0.4, 0, -5 }, { 12.15, 0.05, 0, -4 }, { 12.35, -0.4, 0, -5 }, -- zadowolony, kiwa łbem
		{ ODWROT, -0.2, 0, -3 }, { ODWROT + 0.22, 3.2, -1.2, 14 }, { ODWROT + 0.52, 2.4, -8.2, 12 }, { ODWROT + 0.72, 0.2, -9.4, 2 }, { ODWROT + 1.45, -19.5, -9.4, 0 },
	})
	dodaj(ZUCHWA, { { PCHA - 0.12, -0.1, 0 }, { PCHA, 0.3, 0 }, { PCHA + 0.19, 0, 0 }, { PCHA + 0.27, 0.3, 0 }, { SPLUN + 0.05, -0.3, 0 }, { SPLUN + 0.24, 0.1, 0 }, { ODWROT, 0, 0 }, { ODWROT + 0.55, -4.5, 0 } })
end
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach
local function pchniecie(t) -- 0–1: piłka rozpycha kły, zaraz potem domykają się z powrotem
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.30, t))) end
	return w
end
local function drzenie(t) -- 0–1: jak mocno kły drżą
	if t <= KON or t >= PCHA then return 0 end
	return 0.35 + 0.65 * pchniecie(t) + (if GOL then 1.6 * gladko(PEK - 0.05, PCHA, t) else 0.6 * gladko(PCHA - 0.6, PCHA - 0.3, t))
end
local function glowaP(t) -- poza łba: przesunięcie i obrót w stawie karku
	local d, p = drzenie(t), if t > KON and t < PEK then pchniecie(t) else 0
	local boj = gladko(KON + 0.4, KON + 1, t) * (1 - gladko(PEK - 0.3, PEK, t))
	return CF(0.05 * d * sin(t * 43), klucze(LEB, t, 2) + 0.03 * d * sin(t * 57), klucze(LEB, t, 3))
		* KAT(-rad(klucze(LEB, t, 4) + 3.4 * p + 0.5 * boj * sin(t * 4.1) + 0.32 * d * sin(t * 49)), 0, rad(0.35 * d * sin(t * 37)))
end
local function szczekaP(t)
	local d, p = drzenie(t), if t > KON and t < PEK then pchniecie(t) else 0
	return CF(0.04 * d * sin(t * 41 + 1), klucze(ZUCHWA, t, 2) - 0.30 * p + 0.04 * d * sin(t * 53), klucze(ZUCHWA, t, 3))
end
local function naGlowie(t, p) return BRAMA * CF(SG) * glowaP(t) * (p - SG) end -- punkt łba podany w pozie zamkniętej → świat
local function glowaCF(t) return BRAMA * CF(SG) * glowaP(t) * CF(-SG) end

---------------------------------------------------------------- co widzi strzał: kły nad i pod piłką, a za nimi pysk
local GORNY = CFrame.fromMatrix(V3(0, 4.55, 5.5), V3(1, 0, 0), V3(0, 0, 1)) -- +Y ku strzelcowi, +Z w dół, ku piłce
local DOLNY = CFrame.fromMatrix(V3(0, 3.0, 5.0), V3(-1, 0, 0), V3(0, 0, 1)) -- +Z w górę
function M.lapy(t) return { glowaCF(t) * GORNY, BRAMA * szczekaP(t) * DOLNY } end
function M.nadgarstki(t) -- dwa środkowe kły
	local g = glowaCF(t)
	return { { cf = g * CF(-1.5, 5.6, 5.5), bok = 1.0, dl = 2.2 }, { cf = g * CF(1.5, 5.6, 5.5), bok = 1.0, dl = 2.2 } }
end
M.BRYLA = V3(11.8, 8.0, 7.0) -- pysk z nosem: strzał może go związać jak kagańcem
function M.tulow(t) return glowaCF(t) * CF(0, 6.6, 3.6) end

---------------------------------------------------------------- piłka po obronie: za kłami, potem wypluta w rękawice, na końcu wyrzut do strzelca
local rece -- gdzie bramkarz trzyma piłkę: chwyt i wyrzut
local function chwyty(kto)
	rece = rece or { kto:pilka(LAP), kto:pilka(RZUT) }
	return rece
end
local WPYSKU, WARGA = BRAMA * V3(0, 3.4, 3.9), BRAMA * V3(0, 3.7, 5.6)
function M.pilka(t, kto)
	local rk = chwyty(kto)
	if t < SPLUN then
		return PK:Lerp(WPYSKU, gladko(PCHA, PCHA + 0.12, t)):Lerp(WARGA, gladko(SPLUN - 0.08, SPLUN, t))
	elseif t < LAP then
		local x = udzial(SPLUN, LAP, t)
		return WARGA:Lerp(rk[1], x) + Y * (4 * 1.3 * x * (1 - x))
	elseif t <= RZUT then
		return kto:pilka(t)
	end
	local x = udzial(RZUT, WRACA, t)
	return rk[2]:Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { KL, 0.08 }, { DRUGIE, 0.10 }, { WYLOT + 0.12, 0.10 }, { RYK, 0.10 }, { KON, 0.16 } }
dodaj(M.WSTRZASY, if GOL then { { PCHA, 0.36 }, { KIEL, 0.10 } } else { { PCHA, 0.36 }, { PCHA + 0.27, 0.12 }, { LAP, 0.08 }, { ODWROT + 0.72, 0.08 } })

---------------------------------------------------------------- rozsypka po golu
local GR = 20
local function skoki(y, vy, r, cz, odb) -- pionowy ruch z odbiciami od posadzki; drugi wynik: chwila pierwszego uderzenia
	local t1
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * GR * (y - r)))) / GR
		if cz <= l then break end
		t1 = t1 or l
		cz -= l
		vy, y = (GR * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - GR / 2 * cz * cz), t1
end
local LECI = { -- kawałek → prędkość (układ bramki), na jakiej wysokości leży, obroty, kiedy zapada się w murawę (domyślnie ZNIKA)
	PyskL = { V3(-5.5, 7, -6), 1.5, V3(-1.4, 0.6, 1.1), 12.35 }, PyskP = { V3(6.5, 6, -4), 1.5, V3(-1.2, -0.7, -1.3) },
	Nos = { V3(4.6, 13, -0.5), 1.0, V3(-2.6, 0.8, 0.6) },
	BrewL = { V3(-5.0, 11, -4), 0.8, V3(1.2, 0.4, 2.2), 12.50 }, BrewP = { V3(4.6, 12, 0.5), 0.8, V3(1.5, -0.4, -2.4) },
	PoliczekL = { V3(-3.0, 3, -4.0), 2.2, V3(0.4, 0.8, 1.0), 12.25 }, PoliczekP = { V3(3.0, 4, -2.0), 2.2, V3(0.3, -0.7, -1.1) },
	KielG1 = { V3(-4.6, 9, -4), 0.95, V3(-3.0, 0.5, 2.0) }, KielG2 = { V3(-6.5, 13, 0), 0.95, V3(-4.0, 0.7, 1.6) }, KielG3 = { V3(4.0, 11, 3.5), 0.95, V3(-3.4, -0.6, -2.2) },
	KielD1 = { V3(-2.6, 11, -1.5), 0.95, V3(3.2, 0.4, 1.8) }, KielD2 = { V3(-4.8, 8, 4), 0.95, V3(2.6, -0.4, 1.2) }, KielD3 = { V3(4.6, 9, 4), 0.95, V3(3.0, 0.5, -1.4) }, KielD4 = { V3(5.4, 10, 0), 0.95, V3(2.4, 0.3, -2.0) },
}
local SRODEK = { -- środek kawałka względem stawu: wokół niego się obraca
	PyskL = V3(0, 0.2, 0), PyskP = V3(0, 0.2, 0), PoliczekL = V3(0, 0.5, 0), PoliczekP = V3(0, 0.5, 0),
	KielG1 = V3(0, -1.7, 0), KielG2 = V3(0, -1.2, 0), KielG3 = V3(0, -1.2, 0), KielG4 = V3(0, -1.7, 0),
	KielD1 = V3(0, 0.7, 0), KielD2 = V3(0, 0.7, 0), KielD3 = V3(0, 0.7, 0), KielD4 = V3(0, 0.7, 0),
}
local ZNIKA = 13.10 -- gruz zapada się w murawę
local lotStart = {} -- [kość] = środek w chwili pęknięcia
local function lot(n, d) -- gdzie jest kawałek d sekund po pęknięciu
	local w, c = LECI[n], SRODEK[n] or ZERO
	if not lotStart[n] then lotStart[n] = (if n:find("KielD") then BRAMA * szczekaP(PCHA) else glowaCF(PCHA)) * (STAW[n] + c) end
	local p0, v = lotStart[n], BRAMA:VectorToWorldSpace(w[1])
	local h = (1 - exp(-0.9 * d)) / 0.9
	local y, tl = skoki(p0.Y, v.Y, w[2], d, 0.30)
	local kr = min(d, (tl or d) + 0.18)
	local ob = w[3] * kr
	return CF(p0.X + v.X * h, y - 2.6 * w[2] * gladko(w[4] or ZNIKA, (w[4] or ZNIKA) + 0.6, PCHA + d), p0.Z + v.Z * h) * BRAMA.Rotation * KAT(ob.X, ob.Y, ob.Z) * CF(-c)
end

---------------------------------------------------------------- budowa
local TONY = { RGB(255, 246, 190), RGB(255, 208, 72), RGB(255, 142, 30), RGB(240, 78, 24), RGB(112, 101, 138), RGB(66, 56, 84), RGB(253, 234, 196), RGB(214, 200, 224), RGB(150, 136, 170) } -- 1–4 lawa, 5–6 bazalt, 7 kieł, 8–9 dym
local LAWA, GRUZ, DYM = { 1, 2, 3 }, { 5, 3, 6, 5, 4, 6, 7 }, { 8, 8, 9 }
local SKALA = { { "L1", 0 }, { "P1", 0.05 }, { "P2", 0.13 }, { "L2", 0.17 } } -- skała i opóźnienie
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	if GOL then
		s.glowaKota = sc.bramkarz:_poza(KIEL).Head
	else
		chwyty(sc.bramkarz)
	end
	s.leb = Mix.rzezba(dom, Dane)
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Paszcza" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.skaly, s.rysy = {}, {}
	for i, d in SKALA do s.skaly[i] = { bryla(DaneS, "Skala" .. d[1]), bryla(DaneS, "Zyla" .. d[1]), od = d[2], wz = 0 } end
	for _, k in DaneS.kosci do
		for _, x in s.skaly do if k[1] == "Skala" .. SKALA[table.find(s.skaly, x)][1] then x.staw = V3(k[3], k[4], k[5]) end end
	end
	for i = 1, 5 do s.rysy[i] = bryla(DaneS, "Rysa" .. i) end
	s.brzegi = { bryla(DaneS, "Brzeg1"), bryla(DaneS, "Brzeg2") }
	s.jezioro = bryla(DaneS, "Jezioro")
	s.roj = Mix.roj(dom, 92, TONY, { obr = BRAMA.Rotation })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 150, 60), false, 0, 16, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek: skala 0 ją chowa; stoi w miejscu = nic nie kosztuje
	local jest = skala > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, cf)
	end
end
local function zar(m, x) -- barwa świecących części: 0 prawie czarna, wystygła, 0,5 zwykła lawa, 1 rozgrzana do żółtego
	x = math.round(math.clamp(x, 0, 1) * 50) / 50
	local c = if x < 0.5 then RGB(52, 30, 60):Lerp(RGB(255, 178, 118), 2 * x) else RGB(255, 178, 118):Lerp(RGB(255, 250, 235), 2 * x - 1)
	if m.Color ~= c then m.Color = c end
end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
local function goraco(t) -- 0–1: żar lawy w paszczy
	local x = 0.45 + 0.08 * sin(t * 2.6)
	x += 0.40 * blysk(t - RYK, 3) + 0.45 * blysk(t - KON, 4) + 0.35 * pchniecie(t) * (if t > KON and t < PEK then 1 else 0)
	if GOL then return x + 0.55 * gladko(PEK - 0.05, PCHA, t) - 0.45 * gladko(PCHA + 0.2, 12.6, t) end
	return x + 0.55 * blysk(t - PCHA, 2.2) - 0.25 * gladko(12.2, 13.6, t)
end
function M:schowaj()
	self.roj:schowaj()
	self.leb:schowaj()
	self.mina = nil
	for _, x in self.skaly do for i = 1, 2 do poloz(x[i], 0) end end
	for _, g in { self.rysy, self.brzegi, { self.jezioro } } do for _, k in g do poloz(k, 0) end end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- jedna chwila
function M:_leb(t)
	local rz, d = self.leb, t - PCHA
	local jest = t > WYLOT and t < (if GOL then 15.10 else ODWROT + 1.45)
	if not jest then
		if rz.wl then rz:schowaj() end
		self.mina = nil
		return
	end
	local g, sz = glowaP(t), szczekaP(t)
	-- brwi: groźne; gdy piłka wygrywa, unoszą się ze zdziwienia, po obronie łagodnieją
	local zdziw = if GOL then gladko(PEK + 0.02, PCHA - 0.10, t) else 0
	local rad_ = if GOL then 0 else gladko(PCHA + 0.02, PCHA + 0.14, t) * (1 - gladko(ODWROT - 0.05, ODWROT + 0.10, t))
	local gniew = 0.5 * pchniecie(t) + gladko(KON - 0.1, KON, t) * (1 - gladko(KON + 0.2, KON + 0.5, t))
	local wys = 0.9 * zdziw + 0.55 * rad_ - 0.22 * gniew
	local pozy = {
		Glowa = g, Szczeka = sz,
		BrewL = CF(0, wys, 0) * KAT(0, 0, rad(15 * zdziw + 10 * rad_)), BrewP = CF(0, wys, 0) * KAT(0, 0, -rad(15 * zdziw + 10 * rad_)),
	}
	if GOL and d >= 0 then
		local w = BRAMA * CF(SG) * g
		local ws = BRAMA * sz
		for n in LECI do
			local x = rz.k[n]
			pozy[n] = ((if x.rodzic == rz.k.Szczeka then ws else w) * CF(x.od)):Inverse() * lot(n, d)
		end
		pozy.KielG4 = (w * CF(rz.k.KielG4.od)):Inverse() * self:_kiel(t)
	end
	-- które oczy widać: zwykłe, roześmiane (po obronie) albo żadne (w rozsypce); na końcu zostaje sam kieł
	local mina = if GOL and t > ZNIKA + 0.65 then "kiel" elseif GOL and d >= 0 then "gruz" elseif rad_ > 0.5 then "smiech" else "oczy"
	if self.mina == "kiel" and mina ~= "kiel" then rz:schowaj() end -- czas cofnięty: wszystkie kawałki mają wrócić
	rz:ustaw(BRAMA, 1, pozy)
	if self.mina ~= mina then
		self.mina = mina
		if mina == "kiel" then
			for _, x in rz.lista do
				if x.m and x.nazwa ~= "KielG4" then x.m.Transparency = 1 end
			end
			return
		end
		for _, s in { "L", "P" } do
			rz.k["Oko" .. s].m.Transparency = if mina == "oczy" then 0 else 1
			rz.k["Smiech" .. s].m.Transparency = if mina == "smiech" then 0 else 1
		end
		rz.k.LawaG.m.Transparency = if mina == "gruz" then 1 else 0
		rz.k.Zar.m.Transparency = if mina == "gruz" then 1 else 0
	end
	if mina == "kiel" then return end
	local x = goraco(t)
	zar(rz.k.LawaG.m, x)
	zar(rz.k.LawaD.m, x)
	zar(rz.k.Zar.m, x + 0.1)
	local oko = gladko(OCZY - 0.04, OCZY + 0.06, t)
	local c = RGB(44, 20, 30):Lerp(RGB(255, 236, 214), oko * (if t < OCZY + 0.4 then 0.75 + 0.25 * cos((t - OCZY) * 34) * (1 - udzial(OCZY, OCZY + 0.35, t)) else 1))
	for _, s in { "L", "P" } do
		local m = rz.k["Oko" .. s].m
		if m.Color ~= c then m.Color = c end
	end
end
-- WYBITY KIEŁ: leci wysoko nad kadr i spada bramkarzowi na głowę szpicem do góry; zrzuca go, gdy się otrząsa
function M:_kiel(t)
	local sk, c = Kot.SKALA, V3(0, -1.7, 0)
	local SIEDZI = CF(0, 1.42 * sk + 1.15, 0) * KAT(pi, 0, 0) * CF(0, 1.35, 0)
	if not lotStart.KielG4 then lotStart.KielG4 = glowaCF(PCHA) * (STAW.KielG4 + c) end
	local p0, cel = lotStart.KielG4, self.glowaKota * SIEDZI
	if t < KIEL then
		local T = KIEL - PCHA
		local e, k = t - PCHA, cel * c
		local vy = (k.Y - p0.Y) / T + GR / 2 * T
		local x = e / T
		local p = V3(mix(p0.X, k.X, x), p0.Y + vy * e - GR / 2 * e * e, mix(p0.Z, k.Z, x))
		return CF(p) * BRAMA.Rotation:Lerp(cel.Rotation * KAT(-pi, 0, 0), x) * KAT(pi * (1 + 4 * (x - 1)), 0, 0) * CF(-c)
	end
	local g = self.sc.bramkarz.glowaCF
	local uderz = exp(-9 * (t - KIEL)) * sin(30 * (t - KIEL))
	local cf = g * CF(0, 0.10 * uderz, 0) * KAT(0, 0, rad(7 * uderz + 5)) * SIEDZI
	local e = t - OTRZ - 0.22
	if e <= 0 then return cf end
	local q = self.sc.bramkarz:_poza(OTRZ + 0.22).Head * SIEDZI
	local p = q * c
	local v = BRAMA:VectorToWorldSpace(V3(-2.6, 7, 3.4))
	local y = skoki(p.Y, v.Y, 0.95, e, 0.3)
	return CF(p.X + v.X * e, y - 2.8 * gladko(14.60, 15.10, t), p.Z + v.Z * e) * q.Rotation * KAT(-1.6 * min(e, 0.95), 0, 1.65 * min(e, 0.95)) * CF(-c)
end

function M:_ziemia(t)
	-- pęknięcia: pierścień po pierścieniu biegną od łap, na końcu stygną i zamykają się
	local kon = if GOL then 12.5 else 12.65
	local st = CF(BRAMA * LAPY) * BRAMA.Rotation
	local puls = 0.5 + 0.25 * blysk(t - KL, 2) + 0.45 * blysk(t - DRUGIE, 2.5) + 0.3 * blysk(t - KON, 4) + 0.35 * blysk(t - PCHA, 3) + 0.10 * sin(t * 3)
	for i, k in self.rysy do
		local od = if i < 3 then KL + 0.10 * (i - 1) else DRUGIE + 0.09 * (i - 3)
		local x = udzial(od, od + 0.16, t)
		local g = gladko(kon + 0.16 * (5 - i), kon + 0.16 * (5 - i) + 0.35, t)
		local w = mix(0.62, 1, wyjscie(x, 2))
		poloz(k, if x > 0 and g < 1 then w else 0, st * CF(0, -0.42 * w - 0.12 * g, 0))
		if k.wl then zar(k.m, puls - 0.06 * i - 0.5 * gladko(kon - 0.6, kon, t)) end
	end
	for i, k in self.brzegi do
		local od = if i == 1 then KL + 0.04 else DRUGIE + 0.10
		local g = gladko(kon + 0.8, kon + 1.4, t)
		local w = mix(0.7, 1, wyjscie(udzial(od, od + 0.18, t), 2))
		poloz(k, if t > od and g < 1 then w else 0, st * CF(0, -0.46 * w - 0.10 * g, 0))
	end
	-- jezioro lawy: rozlewa się pod otwartym pyskiem
	local w = wyjscie(udzial(RYK + 0.12, RYK + 0.50, t), 2) * (1 - (if GOL then gladko(12.7, 13.5, t) else gladko(ODWROT + 0.05, ODWROT + 0.55, t)))
	w = math.round(w * 60) / 60
	poloz(self.jezioro, w, BRAMA * CF(0, -0.40 * w, 0))
	if self.jezioro.wl then zar(self.jezioro.m, goraco(t)) end
	-- skały: wyskakują z ziemi po obu stronach, po wszystkim się w nią zapadają
	for _, x in self.skaly do
		local od = SKALY + x.od
		local s0 = if GOL then PCHA + 0.12 + 2 * x.od else ODWROT + 0.10 + x.od
		local z = udzial(s0, s0 + 0.75, t) ^ 1.6
		local jest = t > od and z < 1
		local drz = if GOL and t > PCHA and z > 0 then 0.10 * sin(t * 61 + 20 * x.od) else 0
		local cf = BRAMA * CF(x.staw + V3(drz, -9.5 * (1 - sprezyscie(udzial(od, od + 0.34, t))) - 9.5 * z, 0)) * KAT(0, 0, -math.sign(x.staw.X) * 0.22 * z)
		for i = 1, 2 do poloz(x[i], if jest then 1 else 0, cf) end
		if x[2].wl then zar(x[2].m, goraco(t) - 0.05) end
	end
end

local KAPIE = 9 -- strużek lawy z wargi
local ISKRY = 12
function M:_roj(t, r)
	local roj, d = self.roj, t - PCHA
	local function fala(od, dl, p, R, n, bok, ton, kat) -- płaska fala na murawie
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, CF(p.X, 0.22, p.Z) * BRAMA.Rotation, R * (0.12 + 0.88 * wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.35, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = kat or 4 })
		end
	end
	local lapy = BRAMA * LAPY
	-- 1. UDERZENIE W ZIEMIĘ
	fala(KL, 0.75, lapy, 6.5, 22, 0.62, { 5, 3, 6 })
	Mix.wybuch(roj, 14, lapy + V3(0, 0.3, 0), t - KL, { zas = 3.6, zyc = 0.85, bok = 0.48, kier = V3(0, 2.6, 0), ton = { 2, 3, 5 }, ziarno = 3 })
	fala(DRUGIE, 0.8, lapy, 9, 22, 0.85, { 5, 3, 6, 2 })
	Mix.wybuch(roj, 18, lapy + V3(0, 0.3, 0), t - DRUGIE, { zas = 5.0, zyc = 0.95, bok = 0.6, kier = V3(0, 3.6, 0), ton = { 2, 3, 5, 1 }, ziarno = 5 })
	-- 2. ŁEB WYCHODZI Z ZIEMI: gruz i lawa tryskają spod grzywy
	for i, x in { -6.5, 6.5 } do
		Mix.wybuch(roj, 12, BRAMA * V3(x, 0.4, -8), t - WYLOT - 0.05 * i, { zas = 5.0, zyc = 1.15, bok = 0.95, kier = V3(0, 5, 0), spad = 13, ton = { 5, 3, 6, 2 }, ziarno = 11 * i })
	end
	-- 3. RYK: krąg żaru leci z pyska ku strzelcowi, a z kącików bucha ogień
	local y = (t - RYK - 0.04) / 0.62
	if y > 0 and y < 1 then
		local c = naGlowie(t, V3(0, 5.2, 7 + 6 * y))
		Mix.pierscien(roj, 24, CF(c) * BRAMA.Rotation * KAT(pi / 2, 0, 0), 1.8 + 6.5 * wyjscie(y, 2), 0.62 * min(1, y * 7) * (1 - gladko(0.4, 1, y)), function(_, i) return 2 + i % 3 end, { kat = 3 })
	end
	local ogien = gladko(RYK + 0.02, RYK + 0.14, t) * (1 - gladko(KON - 0.22, KON - 0.04, t))
	if ogien > 0.05 then
		for i, x in { -5.6, 5.6 } do
			Mix.plomien(roj, 13, naGlowie(t, V3(x, 6.0, 5.2)), BRAMA:VectorToWorldSpace(V3(x * 0.10, 0.75, 0.7)), 3.4 * ogien, 1.35 * ogien, t, 5 + i, { 1, 2, 3, 4 })
		end
	end
	-- 4. KŁY ZATRZASKUJĄ SIĘ NA PIŁCE
	local dk = t - KON
	if dk > 0 and dk < 0.55 then
		local ku = (r.kcf.Position - PK).Unit
		Mix.pierscien(roj, 20, CFrame.lookAlong(PK + ku * 1.2, ku) * KAT(pi / 2, 0, 0), 1.4 + 4.6 * wyjscie(dk / 0.55, 3), 0.62 * (1 - gladko(0.35, 1, dk / 0.55)), function(_, i) return 1 + i % 2 end, { kat = 4 })
	end
	Mix.wybuch(roj, 18, PK + BRAMA.ZVector * 0.6, dk, { zas = 4.4, zyc = 0.8, bok = 0.42, kier = BRAMA.ZVector * 1.6, ton = { 1, 7, 2 }, ziarno = 21 })
	-- 5. SIŁOWANIE: z wargi kapie lawa, z jeziora unoszą się iskry
	local wre = gladko(KON + 0.35, KON + 0.7, t) * (1 - (if GOL then gladko(PCHA - 0.02, PCHA, t) else gladko(ODWROT - 0.2, ODWROT, t)))
	if wre > 0.05 then
		roj:grupa(PK)
		for i = 1, KAPIE do
			local a, b = los(i, 31), los(i, 32)
			local okr = 1.5 + 0.9 * a
			local x = (t / okr + b) % 1
			local q = naGlowie(t, V3((i - 0.5 - KAPIE / 2) * 1.32 + 0.3 * (b - 0.5), 6.4, 6.35 + 0.25 * a))
			local s = max(0, x - 0.35) * okr -- najpierw nabrzmiewa, potem spada
			local yy = q.Y - 0.25 - GR / 5 * s * s
			local w = 0.42 * wre * (0.75 + 0.5 * a) * gladko(0, 0.30, x)
			if yy > 0.2 then roj:kostka(V3(q.X, yy, q.Z), V3(w, w * (1 + 0.9 * min(1, s * 2.5)), w), 2 + i % 2) end
		end
		for i = 1, if t < PCHA + 0.3 then ISKRY else 0 do
			local a, b, c = los(i, 41), los(i, 42), los(i, 43)
			local okr = 2.0 + 1.4 * a
			local x = (t / okr + b) % 1
			local bok = if i % 2 == 0 then 1 else -1
			local q = BRAMA * V3(bok * (4.5 + 6.5 * c + 0.7 * sin(t * 1.7 + 5 * a)), 0.4 + 10.5 * x, 7.2 - 4 * c + 0.6 * sin(t * 2.1 + i))
			roj:kostka(q, wre * (0.24 + 0.22 * b) * gladko(0, 0.12, x) * (1 - gladko(0.55, 1, x)), 1 + i % 3)
		end
	end
	if GOL then
		-- 6a. KŁY PĘKAJĄ: szczeliny świecą, potem gruz z żarem
		local p = gladko(PEK - 0.05, PCHA - 0.15, t)
		if p > 0 and d < 0 then
			local g = glowaCF(t)
			roj:grupa(PK)
			for i, q in { V3(-1.5, 6.0, 6.55), V3(-1.8, 5.5, 6.55), V3(-1.4, 5.0, 6.55), V3(1.6, 6.1, 6.55), V3(1.3, 5.6, 6.55), V3(1.7, 5.1, 6.55), V3(-4.4, 6.0, 6.55), V3(-4.8, 5.4, 6.55), V3(-4.3, 4.8, 6.55), V3(4.5, 5.9, 6.55), V3(4.1, 5.3, 6.55), V3(4.6, 4.7, 6.55) } do
				local w = 0.42 * gladko(0.06 * (i % 3) * 2, 0.06 * (i % 3) * 2 + 0.4, p)
				roj:kostka(g * q, V3(w, 0.55 * w / 0.42, 0.14), if i % 3 == 0 then 1 else 3)
			end
		end
		Mix.wybuch(roj, 46, BRAMA * V3(0, 5.6, 2.5), d, { zas = 8.5, zyc = 1.5, bok = 0.78, spad = 15, odRazu = true, ton = GRUZ, ziarno = 7, skad = function(i)
			return BRAMA:VectorToWorldSpace(V3(12 * (los(i, 61) - 0.5), 9 * (los(i, 62) - 0.5), 4 * (los(i, 63) - 0.5)))
		end })
		fala(PCHA, 0.6, BRAMA.Position + BRAMA.ZVector * 4, 11, 18, 0.9, { 3, 2, 5 })
		-- kieł na głowie: parę okruchów i gwiazdki z kostek
		if self.glowaKota then Mix.wybuch(roj, 10, self.glowaKota * V3(0, 1.5 * Kot.SKALA, 0), t - KIEL, { zas = 2.4, zyc = 0.7, bok = 0.34, ton = { 7, 2, 7 }, ziarno = 31 }) end
		for i = 1, 5 do -- dopalający się żar na murawie
			local x = (t - 11.9 - 0.17 * i) / 1.5
			if x > 0 and x < 1 then Mix.klab(roj, 6, BRAMA * V3(({ -8, -5, 6, 9, -3 })[i], 0.6 + 1.6 * x, ({ 4, 8, 7, 3.5, 5 })[i]), 0.75, x, i, DYM) end
		end
	else
		-- 6b. PRZEGRYZA STRZAŁ: błysk zza kłów, potem beknięcie dymem razem z piłką
		if d > 0 and d < 0.46 then
			Mix.pierscien(roj, 22, CF(PK + BRAMA.ZVector * 1.0) * BRAMA.Rotation * KAT(pi / 2, 0, 0), 2 + 8 * wyjscie(d / 0.46, 3), 0.8 * (1 - gladko(0.3, 1, d / 0.46)), function(_, i) return 1 + i % 3 end, { kat = 4 })
		end
		Mix.wybuch(roj, 24, PK + BRAMA.ZVector * 0.8, d, { zas = 6.5, zyc = 0.95, bok = 0.50, kier = BRAMA.ZVector * 2, odRazu = true, ton = { 1, 2, 3, 2 }, ziarno = 17 })
		local e = t - SPLUN
		for i = 1, 3 do
			local x = (e - 0.05 * i) / (0.85 + 0.15 * i)
			if x > 0 and x < 1 then Mix.klab(roj, 7, WARGA + BRAMA:VectorToWorldSpace(V3((i - 2) * 1.5, 0.3 + 2.2 * x, 0.9 + 1.6 * wyjscie(x, 2))), 1.15, x, 3 * i, DYM) end
		end
		if e > 0 and e < 0.34 then Mix.plomien(roj, 10, WARGA, BRAMA:VectorToWorldSpace(V3(0.35, 0.18, 1)), 4.2 * sin(pi * e / 0.34), 1.5, t, 9, { 1, 2, 3, 4 }) end
		Mix.wybuch(roj, 10, if rece then rece[1] else PK, t - LAP, { zas = 2.4, zyc = 0.6, bok = 0.34, ton = { 2, 1, 3 }, ziarno = 8 })
		for i = 1, 2 do -- dymek z nozdrzy
			local x = (t - 11.95 - 0.05 * i) / 0.75
			if x > 0 and x < 1 then Mix.klab(roj, 6, naGlowie(t, V3((if i == 1 then -1 else 1) * (0.9 + 1.1 * x), 9.4 + 1.2 * x, 7.6)), 0.6, x, 5 + i, DYM) end
		end
		for i, x in { -6.5, 6.5 } do -- zapada się z powrotem za bramką
			Mix.wybuch(roj, 14, BRAMA * V3(x, 0.4, -7), t - ODWROT - 0.80 - 0.05 * i, { zas = 4.0, zyc = 1.0, bok = 0.75, kier = V3(0, 3, 0), spad = 12, ton = { 5, 3, 6 }, ziarno = 13 * i })
		end
	end
end

function M:ustaw(t, r)
	self:_ziemia(t)
	self:_leb(t)
	self.roj:zacznij()
	self:_roj(t, r)
	self.roj:skoncz()
	local jest = gladko(RYK, RYK + 0.3, t) * (1 - (if GOL then gladko(PCHA + 0.3, 12.6, t) else gladko(ODWROT, ODWROT + 0.4, t)))
	self.lampaZ.CFrame = CF(BRAMA * (if t < WYLOT then LAPY + V3(0, 1.2, 0) else V3(0, 3.2, 8.4)))
	self.lampa.Brightness = 1.0 * jest * (0.55 + 0.6 * goraco(t)) + 1.0 * blysk(t - KL, 3) + 1.3 * blysk(t - DRUGIE, 3) + 0.6 * blysk(t - KON, 6) + 0.9 * blysk(t - PCHA, 6)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.4 * blysk(t - KL, 6), 0.5 * blysk(t - DRUGIE, 6), 0.5 * blysk(t - RYK, 5), 0.7 * blysk(t - KON, 6), 0.9 * blysk(t - PCHA, 6))
end
return M
