--!native
--!optimize 2
-- STRZAŁ „SOLAR CHARIOT”: kotek podnosi zza murawy ogromne płonące koło, piłka przelatuje przez nie i z ognia wyskakują dwa złote konie.
-- Koło kurczy się i staje się kołem rydwanu, kotek wskakuje z lejcami i goni piłkę po torze ze światła. Siłowanie: konie napierają i biją kopytami.
-- Gol: konie stają dęba, a z bramki wschodzi słońce z promieniami na niebie i na murawie (razem z napisem GOAL!).
-- Obrona: ogień grzyw gaśnie, konie hamują, od rydwanu odpada koło i toczy się w swoją stronę, a wieniec zjeżdża kotkowi na oczy.
-- Rzeźby: modele/skille/rydwan.py, kostki: Mix.luau, miejsce zaprzęgu: Tor.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko poza piłką liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Tor = require(script.Parent.Tor)
local DaneK, DaneR = require(script.Parent.DaneKonia), require(script.Parent.DaneRydwanu)
local DaneO, DaneS = require(script.Parent.DaneKola), require(script.Parent.DaneSlonca)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 krem, 2 żółty, 3 pomarańcz, 4 ogień, 5 ciemny ogień, 6 dym
local TONY = { RGB(255, 236, 176), RGB(255, 206, 66), RGB(255, 142, 32), RGB(236, 78, 28), RGB(178, 34, 34), RGB(120, 92, 128) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local WSCHOD, PELNE, WYSKOK, ZNIKA = 0.45, 1.45, Tor.WYSKOK, Tor.ZNIKA -- koło rusza zza murawy, stoi w całości, wyskakują konie, zaprzęg znika
local SLONCE = TE + 0.10 -- (gol) słońce rusza zza linii bramki, w pełni razem z napisem
local RP, B0, TS, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ = BRAMA.ZVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = Tor.PCHNIECIA
local RKOLA = 5.9 -- promień wielkiego koła
local RS = 8.8 -- promień słońca w bramce

---------------------------------------------------------------- tor piłki: przez środek koła i dalej szybko przed końmi
local DROGA = Tor.DROGA
local WYS = { { U1, B0.Y }, { U1 + 0.20, 3.0 }, { 3.75, 4.6 }, { 4.35, 4.7 }, { KON, PK.Y } }
local function lot(t)
	local x = klucze(DROGA, t, 2)
	return V3(mix(B0.X, PK.X, x), klucze(WYS, t, 2), mix(B0.Z, PK.Z, x))
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami
	for _ = 1, 5 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.26, 2.1 }, { TE + 0.42, 0.6 }, { TE + 0.62, 0.95 }, { TE + 0.95, -0.2 }, { TE + 1.4, 0 } }
local NIES0, NIES1 = 13.95, WRACA
local zryw = Tor.zryw
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.0, 2.7, t)) + 0.04 * sin(27 * t) * gladko(2.0, 2.3, t) * (1 - gladko(2.8, U1, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BRAMA.XVector * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(TS, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.5 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = max(0, klucze(UGI, min(tt, TE + 0.26), 2))
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 30, RP, max(0, q - 0.16), 0.5), HIT.Z + RP - w + 2.6 * wyjscie(udzial(0.26, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { KON, 15 }, { PEK, 17.5 }, { PCHA, 18.2 }, { TE, 25 }, { TE + 0.25, 27 }, { TE + 1.4, 26 }, { TE + 2.3, 8 * pi }, { NIES0, 8 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { KON, 12 }, { PEK, 13.8 }, { PCHA, 14.2 }, { Czas.LAP, 17 }, { Czas.RZUT, 17 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { PELNE - 0.15, 0.10 }, { U1, 0.12 }, { WYSKOK, 0.24 }, { KON, 0.55 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
for _, w in if GOL then { { PCHA, 0.40 }, { TE + 0.03, 0.22 }, { Czas.NAPIS, 0.30 } } else { { PCHA, 0.24 }, { PCHA + 0.75, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce na boisku i kamera
function M.miejsce(G, kier) Tor.ustaw(G * POZIOM, kier, PK, BRAMA) end
M.miejsce(U.O, F)
local PION = 2.7 -- wysokość kamery w zapowiedzi: nisko, więc kotek stoi na tle koła
local LEWO = 3.6 -- kamera zapowiedzi stoi tyle na lewo od osi strzału
local function srodekKola() -- środek wielkiego koła: na linii od kamery przez kotka
	return Tor.G + Tor.KI * Tor.S0 + Tor.NI * (LEWO * Tor.S0 / 19 + 0.1)
end
function M.ujecie(t, cf, pil, pol)
	local G, KI, NI = Tor.G, Tor.KI, Tor.NI
	local a = gladko(0.45, 1.50, t)
	local b = gladko(U1 - 0.12, 3.66, t) -- z tyłu na bok zaprzęgu
	local bp = gladko(U1 - 0.06, 3.34, t) -- wzrok przenosi się szybciej: nic nie chowa się pod planszą bramkarza
	local k = gladko(4.42, KON + 0.22, t) -- oddaje kamerę siłowaniu
	local c = if GOL then gladko(PCHA - 0.1, TE + 0.30, t) * (1 - gladko(14.0, 15.2, t)) else gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t)) * 0.7
	local d = gladko(KON - 0.2, KON + 0.5, t) * (1 - gladko(PEK - 0.2, PEK + 0.3, t))
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	local bok = cf.RightVector * (-Tor.SG * 2.6 * c) -- w wyniku mieści się i bramka, i zaprzęg
	p += tyl * (9.5 * c) + Y * (0.8 * c) + bok
	cel += Y * (3.8 * c + 0.5 * d) + tyl * (9.5 * c) + bok
	if d > 0 then
		local za = max(0, 21.5 - ((PK - p) * POZIOM).Magnitude) * d
		p, cel = p + tyl * za, cel + tyl * za
	end
	if a > 0 and k < 1 then
		-- zapowiedź: nisko za plecami kotka
		local a1, a2 = rad(6), rad(11)
		local kier0 = (KI * cos(a1) - NI * sin(a1)) * cos(a2) + Y * sin(a2)
		-- lot: z boku i trochę z tyłu; między piłką a rydwanem jest środek kadru wolnego od planszy
		local ryd = Tor.rydwan(max(t, WYSKOK)).Position
		local pocz, kon = pil * POZIOM, ryd * POZIOM - KI * 1.7
		local M0 = (pocz + kon) / 2
		local dl = (pocz - kon).Magnitude
		local r1 = math.clamp((if Tor.SG > 0 then 1.42 else 1.62) * dl, 15.5, if Tor.SG > 0 then 19.5 else 23.5)
		local f0, f1 = math.atan2(-LEWO, 19), Tor.SG * 1.12
		local fi, ro = mix(f0, f1, b), mix(sqrt(19 * 19 + LEWO * LEWO), r1, b)
		local sr = G:Lerp(M0, b)
		local q = sr - KI * (cos(fi) * ro) + NI * (sin(fi) * ro) + Y * mix(PION, 4.6, b)
		-- kierunek: piłka zawsze w tym samym miejscu kadru, zaprzęg w części wolnej od planszy bramkarza (ta stoi z prawej)
		local os = ((pocz + Y * 4.6) - q).Unit
		local gdzie = if Tor.SG > 0 then 0.07 else mix(-0.38, -0.86, gladko(3.3, 3.75, t))
		local kier1 = (CFrame.lookAlong(ZERO, os) * KAT(0, math.atan(gdzie * pol), 0)).LookVector
		local kier = kier0:Lerp(kier1, bp).Unit
		local s = a * (1 - k)
		p = p:Lerp(q, s)
		cel = p + (cel - p).Unit:Lerp(kier, s).Unit * 20
	end
	return CFrame.lookAt(p, cel)
end

---------------------------------------------------------------- budowa
local NTOR = 13
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.kon = { Mix.rzezba(dom, DaneK), Mix.rzezba(dom, DaneK) }
	s.ryd = Mix.rzezba(dom, DaneR)
	s.kolo = { Mix.rzezba(dom, DaneO), Mix.rzezba(dom, DaneO) }
	s.slonce = Mix.rzezba(dom, DaneS)
	s.roj = Mix.roj(dom, if GOL then 118 else 130, TONY, { obr = OS })
	s.kl = Mix.roj(dom, 64, TONY, { obr = OS })
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.lampaZ, s.lampaK = L.zaczep(sc.kotwica), L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- żar koła, zaprzęgu i słońca
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 196, 110), 34, 0, false, s.lampaZ
	s.lampa = l
	l = l:Clone() -- światło od strony kamery: złoto w nocy ma zostać złotem
	l.Color, l.Range, l.Parent = RGB(255, 226, 170), 30, s.lampaK
	s.blaskK = l
	return s
end
function M:schowaj()
	for _, r in { self.roj, self.kl } do r:schowaj() end
	for _, r in { self.kon[1], self.kon[2], self.ryd, self.kolo[1], self.kolo[2], self.slonce } do r:schowaj() end
	self.lampa.Brightness, self.blaskK.Brightness = 0, 0
end

---------------------------------------------------------------- koń: cwał, siłowanie, stawanie dęba
local TEMPO = 2.7 -- skoków na sekundę
local function faza(t) -- faza cwału: w siłowaniu wolniej, potem ledwo przebiera
	return TAU * (TEMPO * min(t, KON) + 1.7 * max(0, min(t, PCHA) - KON) + 0.7 * max(0, t - PCHA))
end
local function ruch(t) -- jak mocno przebiera nogami, 0–1
	if t < KON then return 1 end
	if t < PCHA then return 0.62 - 0.25 * zryw(t) end
	return if GOL then 0.34 * (1 - gladko(PCHA + 1.4, PCHA + 2.2, t)) else 0.8 * (1 - gladko(PCHA + 0.3, PCHA + 0.9, t))
end
local function deba(t, nr) -- o ile stoi dęba (radiany)
	local x = 0.40 * (1 - gladko(WYSKOK, WYSKOK + 0.45, t)) + 0.42 * zryw(t)
	if GOL then
		x += 0.62 * gladko(PEK + 0.05, PCHA - 0.14, t) * (1 - gladko(PCHA - 0.13, PCHA + 0.04, t))
		x += 0.80 * gladko(TE + 0.02, TE + 0.42, t) * (1 - gladko(TE + 1.35, TE + 1.9, t)) * (if nr == 1 then 1 else 0.86)
	else
		x += 0.66 * gladko(PCHA + 0.04, PCHA + 0.32, t) * (1 - gladko(PCHA + 0.62, PCHA + 0.95, t))
	end
	return x
end
function M:_konie(t)
	local w = Tor.skala(t, WYSKOK, 0.26) * Tor.WK
	if t < WYSKOK or w < 0.03 then
		for _, k in self.kon do k:schowaj() end
		self.konieCF = nil
		return
	end
	self.konieCF = {}
	local gasnie = if GOL then 1 else 1 - gladko(PCHA + 0.25, PCHA + 0.7, t)
	for nr, k in self.kon do
		local bok = if nr == 1 then -Tor.SG else Tor.SG -- pierwszy biegnie dalej od kamery i trochę z przodu, więc widać oba
		local s = Tor.konie(t) - (if nr == 1 then 0 else 2.0)
		local fi, a = faza(t) + (if nr == 1 then 0 else 1.7), ruch(t)
		local db = deba(t, nr) + (if t > KON and t < PCHA then 0.10 * a * sin(fi) else 0)
		local wys = a * (if t < KON then 0.34 else 0.10) * max(0, sin(fi + 0.6))
		local kl = 0.10 * a * sin(fi + 1.6)
		local ce = Tor.uklad(s) * CF(bok * 1.02, 0, 0)
		ce = CF(ce.Position) * CFrame.lookAlong(ZERO, (ce.LookVector * POZIOM + Y * (ce.LookVector.Y * (1 - gladko(0.1, 0.4, db)))).Unit)
		local cf = ce * CF(0, wys * w, 1.4 * w) * KAT(db + kl, 0, 0) * CF(0, 0, -1.4 * w) -- obrót wokół tylnych kopyt
		local smutek = if GOL then 0 else gladko(PCHA + 0.9, PCHA + 1.4, t)
		local otrz = if GOL then 0 else 0.35 * sin(24 * t) * gladko(PCHA + 0.75, PCHA + 0.85, t) * (1 - gladko(PCHA + 1.1, PCHA + 1.4, t))
		local rwie = if t > PCHA then 0.5 * sin(6 * t + nr) * (if GOL then gladko(TE, TE + 0.4, t) else 0) else 0
		local poz = {
			Szyja = KAT(-0.20 * a + 0.16 * a * sin(fi + 2.4) + 0.30 * zryw(t) + 0.12 * rwie - 0.75 * smutek, otrz, 0),
			Glowa = KAT(0.10 * a - 0.14 * a * sin(fi + 2.4) - 0.30 * min(1, db) + 0.10 * rwie - 0.10 * smutek, otrz * 0.6, 0.02),
		}
		for q, n in { "L", "P" } do
			local op = (q - 1) * 0.65 -- drugie kopyto ląduje chwilę później
			local zn = if q == 1 then -1 else 1
			-- przednie: daleko do przodu, w powrocie zgięte w kolanie; dęba: podkurczone i bijące na zmianę
			local x = fi - op
			local dz = gladko(0.12, 0.45, db)
			local bije = sin(9 * t + pi * q + nr)
			poz["Bark" .. n] = CF(0.03 * zn, 0, 0) * KAT(mix(a * (0.22 + 0.95 * sin(x)), 0.95 + 0.45 * bije, dz), 0, 0)
			poz["Reka" .. n] = CF(0.02 * zn, 0, 0) * KAT(mix(-a * (0.10 + 1.45 * max(0, cos(x))), -1.15 + 0.55 * bije, dz), 0, 0)
			-- tylne: razem pod brzuch i mocno do tyłu
			x = fi - op * 0.7 + 2.5
			poz["Udo" .. n] = CF(0.03 * zn, 0, 0) * KAT(mix(a * (-0.10 + 0.88 * sin(x)), -db * 0.95 + 0.12 * zn, dz), 0, 0)
			poz["Gol" .. n] = CF(0.02 * zn, 0, 0) * KAT(mix(a * (-0.12 - 0.95 * max(0, cos(x)) + 0.5 * max(0, sin(x))), 0.05, dz), 0, 0)
		end
		k:ustaw(cf, w, poz)
		self.konieCF[nr] = cf
		-- grzywa i ogon z płomieni
		if gasnie > 0.03 then
			local roj = self.roj
			local ped = -ce.LookVector
			local sil = w * gasnie * gladko(WYSKOK + 0.11, WYSKOK + 0.26, t) * (0.75 + 0.35 * zryw(t))
			local sz, gl = k.k.Szyja.cf, k.k.Glowa.cf
			roj:grupa(sz.Position, ce.Rotation)
			for i = 1, 12 do
				local q = (i - 1) % 4 / 3 -- 0 kark, 1 czubek głowy
				local x = ((i - 1) // 4 + (2.6 * t + los(i, nr)) % 1) / 3 -- wiek płomyka: im dalej od karku, tym ciemniejszy i mniejszy
				local od = if q > 0.9 then gl * V3(0, 0.75 * w, -0.1 * w) else sz * (V3(0, 0.5 + 1.75 * q, -0.15 - 0.95 * q ^ 1.15 + 0.65) * w)
				local p = od + ped * (2.1 * x * (0.75 + 0.4 * q)) + Y * (0.55 * sin(pi * x) + 0.25 * sin(8 * t - 5 * x + q * 3) * x + 0.35 * x * q) + sz.RightVector * (0.22 * sin(6 * t + 7 * x + i) * x)
				roj:kostka(p, 1.0 * sil * (1 - 0.66 * x) * gladko(-0.05, 0.08, x) * (0.8 + 0.4 * los(i, 9)), if x < 0.24 then 2 elseif x < 0.6 then 3 else 4)
			end
			local og = k.k.Tulow.cf * V3(0, 0.65 * w, 1.9 * w)
			for i = 1, 6 do
				local x = (i - 1 + (3 * t) % 1) / 6
				roj:kostka(og + ped * (2.0 * x) + Y * (0.35 * sin(pi * x) - 0.9 * x * x + 0.30 * sin(9 * t - 6 * x) * x), 0.80 * sil * (1 - 0.6 * x) * gladko(-0.02, 0.1, x), if x < 0.25 then 2 elseif x < 0.6 then 3 else 4)
			end
		end
	end
	if not GOL and t > PCHA + 0.3 then -- zdmuchnięte grzywy: po dwa kłęby dymu
		for nr, k in self.kon do Mix.klab(self.kl, 7, k.k.Szyja.cf * V3(0, 1.6, 0.6), 0.85, (t - PCHA - 0.3 - 0.12 * nr) / 0.9, nr * 3, { 6, 6, 6 }) end
	end
end

---------------------------------------------------------------- koło: wielkie i płonące → koło rydwanu; sam rydwan i lejce
local function kolo0(t) -- wielkie koło: środek i kąt
	local c = srodekKola()
	local x = udzial(WSCHOD, PELNE, t)
	local y = mix(-1.08, 0.98, sprezyscie(x)) * RKOLA
	local obr = 0.35 * t + 0.55 * max(0, t - PELNE) ^ 2 + 5 * gladko(WYSKOK - 0.2, WYSKOK + 0.5, t)
	return CF(c + Y * y) * CFrame.lookAlong(ZERO, Tor.KI) * KAT(0, 0, obr), c + Y * y
end
function M:_kola(t)
	if t < WSCHOD then
		self.kolo[1]:schowaj()
		self.kolo[2]:schowaj()
		self.ryd:schowaj()
		return
	end
	local wr = Tor.skala(t, WYSKOK + 0.02, 0.34)
	local cf, s = Tor.rydwan(max(t, WYSKOK))
	if t > WYSKOK and wr > 0.03 then self.ryd:ustaw(cf, wr, { Dyszel = KAT(0, 0, 0) }) else self.ryd:schowaj() end
	local x = gladko(WYSKOK, WYSKOK + 0.36, t)
	for i, k in self.kolo do
		local bok = if i == 1 then Tor.SG else -Tor.SG -- wielkie koło trafia na stronę kamery
		local mala = cf * CF(bok * 1.82, Tor.RK, 0) * KAT(0, pi / 2, 0) * KAT(0, 0, s / Tor.RK)
		local w = Tor.RK * (if t < ZNIKA then 1 else wr)
		if i == 1 and x < 1 then
			local c0 = kolo0(t)
			mala, w = c0:Lerp(mala, x), mix(RKOLA * gladko(WSCHOD, WSCHOD + 0.2, t), Tor.RK, x)
		elseif i == 2 then
			w *= gladko(WYSKOK + 0.05, WYSKOK + 0.3, t)
		end
		if not GOL and i == 1 and t > PCHA + 0.5 then -- odpada i toczy się w swoją stronę, zatacza łuk i kładzie się
			local e = t - PCHA - 0.5
			local c1 = Tor.rydwan(PCHA + 0.5)
			local dr = 7.5 * wyjscie(udzial(0, 1.7, e), 2)
			local skr = 0.9 * gladko(0, 1.6, e)
			local pad = gladko(1.15, 1.75, e) + 0.10 * sin(26 * (e - 1.75)) * exp(-6 * max(0, e - 1.75)) * (if e > 1.75 then 1 else 0)
			local pr = c1.RightVector * (bok * Tor.SG)
			local st = (c1 * V3(bok * 2.3, 0, 0)) * POZIOM + (c1.LookVector * POZIOM).Unit * (dr * 0.75) + (c1.RightVector * POZIOM).Unit * (bok * dr * 0.34)
			mala = CF(st + Y * mix(Tor.RK, 0.25, pad)) * CFrame.lookAlong(ZERO, (c1.LookVector * POZIOM).Unit) * KAT(0, -bok * (0.75 + skr), 0) * KAT(0, 0, bok * pi / 2 * 0.98 * pad) * KAT(0, pi / 2, 0) * KAT(0, 0, s / Tor.RK + dr / Tor.RK)
		end
		if w > 0.05 then k:ustaw(mala, w) else k:schowaj() end
	end
	if t < WYSKOK + 0.12 then self:_plomienie(t) end
end
function M:_plomienie(t) -- języki ognia na obręczy wielkiego koła: zagięte zgodnie z obrotem
	local s = gladko(WSCHOD + 0.25, PELNE, t) * (1 - gladko(WYSKOK - 0.02, WYSKOK + 0.12, t)) * (1 + 0.35 * gladko(2.3, 2.9, t))
	if s < 0.04 then return end
	local cf = kolo0(t)
	local roj = self.roj
	roj:grupa(cf.Position, CFrame.lookAlong(ZERO, Tor.KI))
	local _, c = kolo0(t)
	local obr = CFrame.lookAlong(c, Tor.KI)
	local spin = 0.35 * t + 0.55 * max(0, t - PELNE) ^ 2
	for i = 1, 13 do
		local a0 = i / 13 * TAU + spin
		local dl = (0.85 + 0.6 * los(i, 2)) * (0.85 + 0.25 * sin(7 * t + 2.3 * i)) * s
		for j = 0, if t > WYSKOK - 0.02 then 3 else 4 do -- przy wybuchu bez końcówek: kostki są potrzebne koniom
			local q = j / 4
			local a = a0 - 0.34 * q * q - 0.04 * sin(9 * t + i - 2 * j)
			local r = RKOLA * 1.0 + 3.0 * dl * q
			local p = obr * V3(cos(a) * r, sin(a) * r, 0)
			if p.Y > 0.2 then roj:kostka(p, (1.45 - 1.05 * q) * min(1, s) * (0.9 + 0.25 * los(i, 5)), if j < 2 then 2 elseif j < 4 then 3 else 4) end
		end
	end
end
function M:_lejce(t)
	local kot = self.sc.kot
	if not self.konieCF or not kot.dlon or t < WYSKOK + 0.24 or t > Tor.ZEJSCIE then return end
	local w = gladko(WYSKOK + 0.24, WYSKOK + 0.4, t)
	for nr, k in self.kon do
		local reka = if (nr == 1) == (Tor.SG > 0) then kot.dlonL else kot.dlon
		local pysk = k.k.Glowa.cf * V3(0, -0.45, -0.75)
		local sr = (reka + pysk) / 2 - Y * (0.35 - 0.3 * zryw(t))
		for i, o in { { reka, sr }, { sr, pysk } } do
			local d = o[2] - o[1]
			self.kl:grupa(o[1], CFrame.lookAlong(ZERO, d.Unit))
			self.kl:kostka(o[1] + d / 2, V3(0.17, 0.17, d.Magnitude + 0.08) * w, 5)
		end
	end
end

---------------------------------------------------------------- tor ze światła: płyty wyskakują tuż za piłką i gasną za rydwanem
function M:_tor(t)
	if t < U1 + 0.1 or t > PCHA + 1.0 then return end
	local KR = 1.3
	local pil = L.P(M.pilka(min(t, KON)))
	local przod = min(Tor.DR - 0.6, ((pil - Tor.G) * POZIOM):Dot(Tor.KI) - 0.5)
	local tyl = if t > WYSKOK then Tor.konie(min(t, KON)) - Tor.RYD - 3.0 else 0
	local n0 = math.ceil(max(0.6, tyl) / KR)
	for i = 0, NTOR - 1 do
		local s = (n0 + i) * KR
		if s > przod then break end
		local w = sprezyscie(udzial(0, 1.8, przod - s)) * gladko(0, 1.2, s - tyl + 0.4)
		if t > PCHA then w *= 1 - gladko(PCHA + 0.04 * i, PCHA + 0.3 + 0.04 * i, t) end
		if w > 0.05 then
			local cf = Tor.uklad(s)
			local puls = 0.5 + 0.5 * sin(2.2 * s - 16 * t)
			self.kl:grupa(cf.Position, cf.Rotation)
			self.kl:kostka(cf * V3(0, 0.02, 0), V3(3.0 * w, 0.20, 1.14), if (n0 + i) % 2 == 0 then 3 else 2)
			self.roj:grupa(cf.Position, cf.Rotation)
			for _, z in { -1, 1 } do self.roj:kostka(cf * V3(z * 1.9 * w, 0.14, 0), V3(0.52, 0.42 + 0.2 * puls, 1.18) * w, if puls > 0.6 then 1 else 2) end
		end
	end
end

---------------------------------------------------------------- promienie: na murawie i na niebie
function M:_ziemia(c, prz, n, od, dl, szer, s, t, wach) -- c: środek, prz: dokąd świeci (w stronę kamery), wach: pół kąta wachlarza
	for i = 1, n do
		local a = mix(-wach, wach, (i - 0.5) / n)
		local kier = (CFrame.lookAlong(ZERO, prz) * KAT(0, a, 0)).LookVector
		local d = dl * (0.72 + 0.4 * los(i, 6)) * s
		self.kl:grupa(c, CFrame.lookAlong(ZERO, kier))
		self.kl:kostka(c + kier * (od + d / 2) + Y * (0.05 + 0.012 * (i % 3)), V3(szer * (if i % 2 == 0 then 1 else 0.6) * (0.9 + 0.12 * sin(3 * t + i)), 0.07, d), if i % 2 == 0 then 2 else 3)
	end
end
function M:_slonce(t)
	local e = t - SLONCE
	if not GOL or e < 0 or t > 15 then
		self.slonce:schowaj()
		return
	end
	local kam = L.gdzieKamera()
	local c = BRAMA * V3(0.2, 0, -5.6) * POZIOM
	local doK = ((kam - c) * POZIOM).Unit
	local zach = gladko(14.0, 14.8, t)
	local x = sprezyscie(udzial(0, 0.46, e))
	local y = mix(-1.05, 0.02, x) * RS - zach * RS * 1.1
	local ob = CFrame.lookAlong(ZERO, doK)
	self.slonce:ustaw(CF(c + Y * y) * ob, RS * (1 + 0.012 * sin(5 * t)))
	-- promienie na niebie: strzelają od środka, kawałki rozjeżdżają się i pulsują
	local s = wyjscie(udzial(0.20, 0.62, e), 3) * (1 - zach)
	if s > 0.03 then
		local sr = c + Y * max(0, y)
		for i = 1, 11 do
			local a = rad(mix(9, 171, (i - 1) / 10))
			local kier = ob.RightVector * cos(a) + Y * sin(a)
			local obr = CFrame.fromMatrix(ZERO, kier:Cross(-doK), kier)
			self.roj:grupa(sr, obr)
			local dlu = if i % 2 == 0 then 1 else 0.76
			for j = 0, 2 do
				local r = RS * 1.12 + (1.5 + j * 3.1 + 0.28 * sin(6 * t - 1.6 * j + i)) * dlu * s
				self.roj:kostka(sr + kier * r - doK * (0.2 * j), V3((1.5 - 0.3 * j) * (if i % 2 == 0 then 1 else 0.78), 2.5 * dlu * s, 0.6), if j == 0 then 2 elseif j == 1 then 3 else 4)
			end
		end
	end
	local z = wyjscie(udzial(0.30, 0.8, e), 3) * (1 - zach)
	if z > 0.03 then self:_ziemia(BRAMA * V3(0.2, 0, 0.8) * POZIOM, doK, 11, 1.2, 14, 1.3, z, t, 1.15) end
end

local UDERZENIA = { -- chwila, miejsce (scena), oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.0, 10, F * 4 + Y * 2 },
	{ KON, PK, BZ + Y * 0.25, 6.0, 16, BZ * 2.6 + Y * 2 },
	{ if GOL then PCHA else 99, PK, BZ + Y * 0.2, 5.5, 14, BZ * -3 + Y },
}
function M:_naMiejscu(t)
	self:_kola(t)
	self:_konie(t)
	self:_lejce(t)
	self:_tor(t)
	self:_slonce(t)
	local KI = Tor.KI
	if t < U1 + 0.5 then -- blask koła kładzie się na murawie w stronę kamery
		local s = gladko(WSCHOD + 0.35, PELNE + 0.1, t) * (1 - gladko(U1, U1 + 0.35, t)) * (1 + 0.25 * gladko(2.2, 2.9, t))
		if s > 0.03 then self:_ziemia(srodekKola(), -KI, 9, 1.0, 9, 0.75, s, t, 1.2) end
	end
	local e = t - WYSKOK
	if e > 0 and e < 1.2 then -- koło wybucha ogniem, gdy wyskakują konie
		local c = srodekKola() + Y * 3.4
		Mix.wybuch(self.roj, 12, c, e, { zas = 7.5, zyc = 0.62, bok = 0.58, kier = KI * 5 + Y * 1.5, ziarno = 3, ton = { 1, 2, 3, 4 } })
	end
	if t > WYSKOK + 0.3 and t < KON then -- iskry spod kopyt i kół
		local cf = Tor.rydwan(t)
		self.roj:grupa(cf.Position)
		for i = 1, 8 do
			local x = (3.1 * t + i / 8 * 2 + los(i, 4)) % 1
			local t0 = t - 0.3 * x
			if t0 > WYSKOK + 0.15 then
				local c0 = Tor.rydwan(t0)
				local z = if i % 2 == 0 then 1 else -1
				local p = c0 * V3(z * 1.9, 0.3 + 2.6 * x * (1 - x) * (0.6 + los(i, 8)), 0.8 - (if i % 3 == 0 then 6 else 0)) + cf.RightVector * (z * 1.1 * x)
				self.roj:kostka(p, 0.42 * (1 - x) * (0.6 + 0.6 * los(i, 9)), 1 + i % 4)
			end
		end
	end
	if self.konieCF then
		local pk = L.P(PK)
		for i, s in PCHNIECIA do Mix.wybuch(self.roj, 14, pk + Y * 0.3, t - s, { zas = 4, zyc = 0.8, bok = 0.42, spad = 6, kier = -Tor.KK * 1.6 + Y * 1.8, ziarno = 50 + i, ton = { 1, 2, 3, 4 } }) end
	end
	e = t - ZNIKA
	if e > 0 and e < 1 then -- zaprzęg rozsypuje się w iskry
		local s = Tor.konie(ZNIKA)
		Mix.wybuch(self.roj, 26, Tor.droga(s) + Y * 2.4, e, { zas = 4, zyc = 0.7, bok = 0.6, spad = 2, kier = Y * 3, ziarno = 21, ton = { 1, 2, 3, 4 } })
		Mix.wybuch(self.roj, 20, Tor.droga(s - Tor.RYD) + Y * 1.8, e, { zas = 3.4, zyc = 0.7, bok = 0.6, spad = 2, kier = Y * 3, ziarno = 31, ton = { 1, 2, 3, 4 } })
	end
end
function M:ustaw(t, r)
	local d2 = t - TE
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.26 * min(1, d2 * 12) * exp(-2.4 * d2) else 0, d2 * 15)
	br:swiec(if d2 >= 0 then 0.9 * gladko(0.1, 0.4, d2) * (1 - gladko(2.2, 3.2, d2)) else 0, TONY[2])
	roj:zacznij()
	kl:zacznij()
	L.naBoisku(function() self:_naMiejscu(t) end)
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.2 then
			local x = e / 0.5
			if x < 1 then Mix.pierscien(kl, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.62 * (1 - gladko(0.35, 1, x)), function(_, j) return j % 3 + 1 end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.8, bok = 0.46, kier = z[6], ziarno = i, ton = { 2, 3, 1, 4 } })
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), 1 + i % 3)
			end
		end
	end
	roj:skoncz()
	kl:skoncz()
	-- światła
	local kam, c, bs, b2 = L.gdzieKamera(), nil, 0, 0
	if t < WYSKOK + 0.2 then
		c, bs = srodekKola() + Y * 3 - Tor.KI * 2.5, 1.5 * gladko(WSCHOD, PELNE, t)
	elseif not GOL or t < SLONCE then
		c = Tor.uklad(Tor.konie(t) - 2.5).Position + Y * 5
		bs = 1.2 * (1 - gladko(ZNIKA, ZNIKA + 0.3, t)) * (if GOL then 1 else 1 - 0.6 * gladko(PCHA + 0.3, PCHA + 0.8, t))
	else
		c, bs = BRAMA * V3(0.2, 5, 2), 2.0 * gladko(0, 0.4, t - SLONCE) * (1 - gladko(14.0, 14.8, t))
	end
	self.lampaZ.CFrame, self.lampa.Brightness = CF(c), bs
	if t > WYSKOK then
		local z = Tor.uklad(Tor.konie(t) - 2.5).Position + Y * 3
		c, b2 = z + (kam - z).Unit * 9, 1.1 * gladko(WYSKOK, WYSKOK + 0.3, t) * (1 - gladko(ZNIKA, ZNIKA + 0.3, t))
		self.lampaK.CFrame = CF(c)
	end
	self.blaskK.Brightness = b2
end

function M:sila(t)
	local s = 0.30 * gladko(WSCHOD, PELNE, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { WYSKOK, 0.7, 5 }, { KON, 0.5, 6 }, { SLONCE + 0.2, 0.9, 1.6 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
