--!native
--!optimize 2
-- STRZAŁ „KRAKEN CRUSH”: kapitan tupie i pod jego nogami rozkręca się morski wir. Dookoła wyrastają fioletowe macki z przyssawkami, pochylają się do tyłu i razem z kopnięciem strzelają do przodu.
-- Lot: piłkę łapie jedna macka, ugina się pod nią i ciska ją do następnej, ta do trzeciej, a trzecia bierze zamach znad boiska i wbija piłkę w obronę.
-- Siłowanie: dwie macki dociskają piłkę z obu stron, dwie wielkie kołyszą się po bokach i przy każdym pchnięciu rzucają się do przodu.
-- Gol: macki przebijają obronę, za bramką wynurza się olbrzymia głowa ze złotymi oczami, a dwie macki miażdżą poprzeczkę. Obrona: macki klapią na murawę, kraken wystawia zawstydzone oczy i macha białą flagą.
-- Rzeźby: modele/skille/kraken.py, układanie macek: Macka.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Obronę strzał pyta tylko o pilka(t, bramkarz): głowa krakena wynurza się po wolnej stronie.
-- Tor piłki powstaje od razu NA BOISKU (chwyt i rzut muszą pasować do macek z każdego miejsca), a do układu sceny przelicza go `ustawMiejsce`.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Bramka = require(script.Parent.Bramka)
local Macka = require(script.Parent.Macka)
local DaneK = require(script.Parent.DaneKrakena)
local DaneM = require(script.Parent.DaneMacki)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 piana, 2 błękit nieba, 3 lazur, 4 morze, 5 głębia, 6 fiolet, 7 orchidea, 8 złoto
local TONY = { RGB(232, 250, 255), RGB(130, 224, 255), RGB(66, 160, 255), RGB(42, 96, 236), RGB(38, 44, 164), RGB(150, 74, 230), RGB(222, 140, 255), RGB(255, 190, 52) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local TUP, WIR = 0.60, 0.62 -- tupnięcie, wir się otwiera
local CHWYT1, RZUT1, CHWYT2, RZUT2, CHWYT3, ZAMACH3 = 3.40, 3.70, 3.93, 4.23, 4.46, 4.80 -- macka łapie i rzuca; trzecia bierze zamach
local BASEN = 4.20 -- wir pod bramką
local GLOWA, MIAZGA, TONIE = TE + 0.06, TE + 0.92, TE + 2.05 -- (gol) głowa się wynurza, macki miażdżą, kraken schodzi pod wodę
local ZERK, ZERK1 = PCHA + 0.95, PCHA + 3.15 -- (obrona) oczy nad wodą i biała flaga
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PKG = PK * POZIOM
local OS = CFrame.lookAlong(ZERO, F)
local SB, WB = Bramka.SZER, Bramka.WYS
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach

---------------------------------------------------------------- tor piłki na boisku: s = droga od strzelca, wysokość, w bok (dodatnio ku kamerze)
local f, bokK, POCZ, DL = F, R, B0, 20 -- kierunek strzału, kierunek w bok ku kamerze, początek, długość drogi
local BAZY = {} -- nasady trzech macek, które podają piłkę
local TOR = {} -- punkty sceny co 1/120 s
local KROKT = 1 / 120
local DROGA, WYS, BOK
local function naBoisku(t)
	return V3(POCZ.X, 0, POCZ.Z) + f * klucze(DROGA, t, 2) + Y * klucze(WYS, t, 2) + bokK * klucze(BOK, t, 2)
end
local STRONA = 1
local STRONA_G = -1 -- po której stronie bramki (BX) stoi trzecia macka
local NAS3, NAS4 = PKG, PKG -- nasady macek, które dociskają piłkę
local function ustawMiejsce(gra)
	L.przeloz(gra)
	POCZ = L.P(B0)
	local d = (PK - POCZ) * POZIOM
	DL, f = d.Magnitude, d.Unit
	-- z której strony stanie kamera pod bramką (jak w init.luau): macki rosną po drugiej stronie toru, żeby nie zasłaniały piłki
	local fi = math.atan2(-f:Dot(BX), -f:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local n = V3(-f.Z, 0, f.X)
	STRONA = if (BZ * cos(psi) + BX * sin(psi)):Dot(n) >= 0 then 1 else -1
	bokK = n * STRONA
	local c = math.clamp(0.10 * DL, 2.0, 3.6) -- pół drogi, na której macka niesie piłkę
	local s1, s2 = 0.27 * DL, 0.55 * DL
	BAZY = { s1, s2, DL - 4.6 }
	for i, s in BAZY do BAZY[i] = V3(POCZ.X, 0, POCZ.Z) + f * s - bokK * (if i == 3 then 3.4 else 2.7) end
	STRONA_G = if (BAZY[3] - PKG):Dot(BX) >= 0 then 1 else -1
	NAS3, NAS4 = PKG + BX * (4.6 * STRONA_G) + BZ * 2.6, PKG - BX * (4.4 * STRONA_G) + BZ * 3.2
	DROGA = { { U1, 0 }, { CHWYT1, s1 - c }, { CHWYT1 + 0.09, s1 - 0.8 * c }, { RZUT1, s1 + c }, { CHWYT2, s2 - c }, { CHWYT2 + 0.09, s2 - 0.8 * c }, { RZUT2, s2 + c }, { CHWYT3, DL - 6.4 }, { CHWYT3 + 0.12, DL - 6.0 }, { ZAMACH3, DL - 5.4 }, { ZAMACH3 + 0.05, DL - 5.2 }, { KON, DL } }
	WYS = { { U1, B0.Y }, { 3.24, 4.7 }, { CHWYT1, 4.5 }, { CHWYT1 + 0.09, 3.5 }, { RZUT1, 6.6 }, { 3.81, 6.9 }, { CHWYT2, 5.4 }, { CHWYT2 + 0.09, 4.3 }, { RZUT2, 7.0 }, { 4.34, 7.2 }, { CHWYT3, 6.0 }, { CHWYT3 + 0.10, 5.3 }, { ZAMACH3, 9.4 }, { ZAMACH3 + 0.05, 9.3 }, { KON, PK.Y } }
	BOK = { { U1, 0 }, { CHWYT1, -0.5 }, { RZUT1, 0.1 }, { 3.81, 0.5 }, { CHWYT2, -0.4 }, { RZUT2, 0.1 }, { 4.34, 0.4 }, { CHWYT3, -0.5 }, { ZAMACH3, 0.3 }, { KON, 0 } }
	-- przeliczenie na układ sceny: szukam punktu, który L.P przenosi dokładnie tam (Newton w poziomie)
	local q = B0
	local ile = floor((KON - U1) / KROKT + 0.5)
	for i = 0, ile do
		local cel = naBoisku(U1 + i * KROKT)
		q = V3(q.X, cel.Y, q.Z)
		for _ = 1, 6 do
			local p = L.P(q)
			local ex, ez = cel.X - p.X, cel.Z - p.Z
			if abs(ex) + abs(ez) < 1e-3 then break end
			local a, b = (L.P(q + V3(0.05, 0, 0)) - p) / 0.05, (L.P(q + V3(0, 0, 0.05)) - p) / 0.05
			local w = a.X * b.Z - b.X * a.Z
			if abs(w) < 1e-3 then break end
			local dx, dz = (ex * b.Z - b.X * ez) / w, (a.X * ez - ex * a.Z) / w
			local m = sqrt(dx * dx + dz * dz)
			local k = if m > 1.5 then 1.5 / m else 1
			q += V3(dx * k, 0, dz * k)
		end
		TOR[i] = q
	end
	TOR[0], TOR[ile] = B0, PK
	L.przeloz(nil)
end
ustawMiejsce(nil)
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku; A liczy się tak samo jak w Atak:naBoisku
	local obr = CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse()
	ustawMiejsce({ A = CF(G) * obr * CF(-U.O), B = B0, F = F, D = (PK - B0):Dot(F) })
end
local function lot(t)
	local x = math.clamp((t - U1) / KROKT, 0, #TOR - 0.001)
	local i = floor(x)
	return TOR[i]:Lerp(TOR[i + 1], x - i)
end
local function skoki(y, vy, g, r, cz, odb)
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.75 }, { TE + 0.28, 2.15 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t) -- 0–1: macki pchają mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- wir unosi ją i kołysze
		local w = gladko(WIR, WIR + 0.5, t) * (1 - gladko(2.6, U1, t))
		return V3(B0.X, mix(RP, B0.Y, gladko(2.4, U1 - 0.1, t)) + w * (0.42 + 0.14 * sin(4.4 * t)), B0.Z) + (F * cos(3.1 * t) + R * sin(3.1 * t)) * (0.16 * w)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.6) + Y * (0.7 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { WIR, 0 }, { U1, 2.4 }, { CHWYT1, 6 }, { RZUT1, 7 }, { CHWYT2, 10 }, { RZUT2, 11 }, { CHWYT3, 14 }, { KON, 15 }, { PCHA, 16 }, { TE, 23 }, { TE + 0.25, 25 }, { TE + 1.4, 24 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { WIR, 0 }, { U1, 2.4 }, { CHWYT1, 6 }, { RZUT1, 7 }, { CHWYT2, 10 }, { RZUT2, 11 }, { CHWYT3, 14 }, { KON, 15 }, { PCHA, 15.4 }, { Czas.LAP, 18 }, { Czas.RZUT, 18 }, { WRACA, 23 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { TUP, 0.16 }, { U1, 0.12 }, { CHWYT1, 0.07 }, { CHWYT2, 0.08 }, { CHWYT3, 0.09 }, { KON, 0.55 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.36 }, { TE + 0.03, 0.16 }, { GLOWA + 0.12, 0.26 }, { MIAZGA, 0.70 } } else { { PCHA, 0.24 }, { PCHA + 0.42, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): nad wirem, z boku podających macek, a przy głowie krakena dalej i wyżej
function M.ujecie(t, cf, pil, pol)
	local a = gladko(0.35, 1.3, t) * (1 - gladko(U1 - 0.05, U1 + 0.55, t))
	local l = gladko(U1 - 0.12, U1 + 0.42, t) * (1 - gladko(4.55, KON + 0.15, t)) -- lot: kamera wyjeżdża w bok, macki widać z profilu
	local b = if GOL then gladko(TE - 0.20, TE + 0.55, t) * (1 - gladko(14.1, 15.2, t)) else 0.35 * gladko(PCHA + 0.2, PCHA + 1.0, t) * (1 - gladko(14.0, 15.0, t))
	if max(a, b, l) < 1e-3 then return cf end
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	p += Y * (4.2 * a) + tyl * (1.5 * a + (if GOL then 12.5 else 10.5) * b) + Y * (0.6 * b)
	cel += Y * (0.5 * a + (if GOL then 6.6 else 0.6) * b) - tyl:Cross(Y) * (if GOL then -4.6 * b else 0) -- napis stoi z lewej, więc bramka przesuwa się w prawo
	p += bokK * (6.0 * l) + tyl * (1.0 * l) - Y * (2.0 * l)
	cel += bokK * (1.0 * l)
	if l > 0 then
		local c = 12.5 + tyl:Dot(pil - p) -- nie bliżej piłki niż 12 kroków
		c = 0.5 * (c + sqrt(c * c + 1)) * l
		p, cel = p + tyl * c, cel + tyl * c
	end
	local w = CFrame.lookAt(p, cel)
	if l > 0 then -- piłka zostaje w lewej połowie kadru (z prawej stoi plansza bramkarza) i nie ucieka górą ani dołem
		local q = w:PointToObjectSpace(pil)
		local kx, ky = q.X / max(1, -q.Z) / pol + 0.16, math.atan2(q.Y, max(1, -q.Z)) + rad(1)
		w *= KAT(0, -math.atan(kx * pol) * l, 0) * KAT(0.75 * ky * l, 0, 0)
		w = CFrame.lookAlong(w.Position, w.LookVector)
	end
	return w
end

---------------------------------------------------------------- budowa
local E = L.E
-- WIR: trzy pierścienie z ramionami spirali; każdy kręci się w swoim tempie, środkowy najszybciej
local PIERSCIENIE = { { 0.68, 1.0, 0.10, 1.15 }, { 0.36, 0.72, 0.065, 2.0 }, { 0, 0.40, 0.03, 3.3 } } -- od, do (część promienia), wysokość, prędkość
local WODA = { RGB(236, 252, 255), RGB(128, 226, 255), RGB(58, 150, 255), RGB(40, 88, 230), RGB(36, 44, 168), RGB(118, 62, 214), RGB(24, 24, 108) }
local function spirala(x, y, r0, r1, nr)
	local r = sqrt(x * x + y * y)
	if r < r0 or r > r1 then return nil end
	if nr == 1 and r > 0.955 then return WODA[1] end
	local v = (math.atan2(y, x) / TAU * 3 + 2.1 * math.log(r + 0.12) + 0.05 * sin(9 * r)) % 1
	local jas = if nr == 1 then 0 elseif nr == 2 then 1 else 2
	if v < 0.13 then return WODA[1 + min(1, jas)] elseif v < 0.27 then return WODA[2] elseif v < 0.44 then return WODA[3] elseif v < 0.62 then return WODA[4] elseif v < 0.76 then return WODA[if nr == 3 then 7 else 6] end
	return WODA[if nr == 3 and r < 0.16 then 7 else 5]
end
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc, wir = {}, m = {} }, M)
	local function rzecz(m, n)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	for i, d in PIERSCIENIE do
		s.wir[i] = rzecz(L.plaskorzezba(40, 1, function(x, y)
			local c = spirala(x, y, d[1], d[2], i)
			return if c then E(c) else nil, 0.01
		end, { lezy = true, tyl = 0 }), "Wir" .. i)
	end
	for i = 1, 6 do s.m[i] = Macka.nowa(dom) end
	s.rz = Mix.rzezba(dom, DaneK)
	if not GOL then s.drzewce, s.flaga = rzecz(Mix.czesc(DaneM, "Drzewce"):Clone(), "Drzewce"), rzecz(Mix.czesc(DaneM, "Flaga"):Clone(), "Flaga") end
	s.kl = Mix.roj(dom, 156, TONY, { obr = OS }) -- woda: zwykłe klocki
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.roj = Mix.roj(dom, 40, TONY, { obr = OS }) -- świecące iskry
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(170, 190, 255), 24, 0, false, s.lampaZ
	s.lampa = l
	if GOL then -- światło na twarzy krakena: to zwykłe klocki, nocą byłyby szare
		s.lampaF = L.zaczep(sc.kotwica)
		l = l:Clone()
		l.Color, l.Range, l.Parent = RGB(236, 200, 255), 40, s.lampaF
		s.swiatloF = l
	end
	return s
end
function M:_poloz(k, rozm, cf)
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = rozm
	L.stan(k.m, cf)
end
function M:schowaj()
	for _, r in { self.kl, self.roj, self.rz } do r:schowaj() end
	for _, m in self.m do m:schowaj() end
	for _, k in self.wir do self:_poloz(k) end
	if self.flaga then
		self:_poloz(self.flaga)
		self:_poloz(self.drzewce)
	end
	self.lampa.Brightness = 0
	if GOL then self.swiatloF.Brightness = 0 end
end

---------------------------------------------------------------- woda
function M:_wir(C, Ro, t)
	for i, d in PIERSCIENIE do
		local k = self.wir[i]
		if Ro < 0.2 then self:_poloz(k) else
			self:_poloz(k, V3(k.b.X * Ro, k.b.Y * 5, k.b.Z * Ro), CF(C.X, 0.05 + d[3], C.Z) * KAT(0, d[4] * t, 0))
		end
	end
end
-- brzeg wiru: schodkowy grzywacz z kostek piany, wyższy na trzech ramionach spirali, które biegną dookoła
function M:_grzywacz(C, Ro, t, n, wys, sila)
	if sila < 0.03 then return end
	local kl = self.kl
	local bok = TAU * Ro / n * 0.94
	local ku = ((L.gdzieKamera() - C) * POZIOM).Unit -- od strony kamery grzywacz jest niski, żeby niczego nie zasłaniał
	for i = 1, n do
		local a = (i + 0.35 * los(i, 2)) / n * TAU
		local v = (i / n * 3 + 1.15 * t / TAU * 3) % 1
		local g = max(0, 1 - 2.6 * abs(v - 0.4))
		local h = wys * sila * (0.18 + 0.95 * g ^ 1.2) * (0.75 + 0.5 * los(i, 7)) * (0.9 + 0.1 * sin(5 * t + 2.4 * i))
		local d = V3(cos(a), 0, sin(a))
		h *= 1 - 0.72 * gladko(0.1, 0.7, d:Dot(ku))
		local p = C + d * (Ro * (0.985 + 0.05 * los(i, 5)))
		local b = bok * (0.72 + 0.45 * los(i, 6))
		kl:grupa(p, CFrame.lookAlong(ZERO, d))
		kl:kostka(V3(p.X, h / 2, p.Z), V3(b, h, b), 3 + i % 2)
		kl:kostka(V3(p.X, h + 0.1, p.Z) - d * (0.5 * g * b), V3(b * 1.1, 0.34 + 0.55 * g * sila, b * 1.1), if g > 0.25 or i % 4 == 0 then 1 else 2)
	end
end
-- trzy smugi piany wzbijają się z wiru spiralą
function M:_pasma(C, Ro, t, sila)
	if sila < 0.03 then return end
	local kl = self.kl
	for w = 0, 2 do
		for i = 1, 8 do
			local x = i / 8
			local a = -1.9 * t + w * TAU / 3 + 1.15 * x
			local r = Ro * (1.06 - 0.10 * x)
			local p = C + V3(cos(a) * r, 0.9 + (5.0 + 1.2 * w) * x * x * sila + 0.3 * sin(3 * t + w), sin(a) * r)
			kl:grupa(p, CFrame.lookAlong(ZERO, V3(-sin(a), 0, cos(a))))
			kl:kostka(p, 0.78 * sila * sin(pi * (0.08 + 0.84 * x)), if i % 3 == 0 then 2 else 1)
		end
	end
end
function M:_plusk(C, e, sila, n, ziarno, kier, r0) -- korona kropli; C na boisku, r0: promień tego, co wpada albo wyskakuje
	if e <= 0 or e > 1.3 then return end
	local kl = self.kl
	for i = 1, n do
		local a, b = los(i, ziarno), los(i, ziarno + 3.3)
		local war = i % 3
		local fi = (i + 0.4 * a) / n * TAU * 3
		local vy = (if war == 0 then 13 elseif war == 1 then 9.5 else 6.5) * (0.85 + 0.3 * b) * min(1.35, sqrt(sila))
		local vr = (if war == 0 then 1.6 elseif war == 1 then 3.6 else 6.2) * (0.8 + 0.4 * a) * sqrt(sila)
		local y = vy * e - 10.5 * e * e
		if y > -0.3 then
			local r = (r0 or 0.5 * sila) + 0.35 * war * sila + vr * e
			local p = C + V3(cos(fi) * r, y, sin(fi) * r) + (kier or ZERO) * e
			kl:grupa(C, OS)
			kl:kostka(p, (0.42 + 0.42 * a) * min(1.4, sqrt(sila)) * min(1, e * 16) * (1 - gladko(0.45, 0.88, e / (2 * vy / 21))), if war == 0 then 1 else 1 + (i // 3) % 4)
		end
	end
end
function M:_kregi(C, e, R1, n, dlugo)
	local x = e / (dlugo or 0.8)
	if x <= 0 or x > 0.98 then return end
	Mix.pierscien(self.kl, n, CF(C.X, 0.12, C.Z) * OS, mix(0.6, R1, wyjscie(x, 2)), V3(1, 0.55, 1) * (0.85 * min(1, x * 8) * (1 - gladko(0.35, 1, x))), 1, { kat = 3 })
end

---------------------------------------------------------------- macki; numery: 1–4 wokół strzelca, 5, 6, 1 podają piłkę, 2 pomaga w siłowaniu, 3 i 4 straszą po bokach, w finale 5 i 6 miażdżą
local function kat(kier, a) return kier * cos(a) + kier:Cross(Y) * sin(a) end -- kierunek poziomy obrócony o a w prawo
local WOKOL = { { 0.20, 7.2, 1.10 }, { 1.30, 8.4, 1.32 }, { -0.85, 6.4, 1.46 }, { 2.35, 6.6, 1.62 } } -- kąt od kierunku strzału, wysokość, kiedy wyrasta
local function ciezko(x) -- wynurzanie: ospały start, rozpęd, lekkie przestrzelenie
	if x <= 0 then return 0 elseif x >= 1 then return 1 end
	return sprezyscie(x ^ 1.5)
end
function M:_wokol(i, t, C)
	local d = WOKOL[i]
	local wyr, chow = ciezko(udzial(d[3], d[3] + 0.85, t)), gladko(U1 + 0.12 + 0.04 * i, U1 + 0.62 + 0.04 * i, t)
	local H = d[2] * wyr * (1 - chow)
	if H < 0.1 then return end
	local kier = kat(f, d[1])
	-- przed kopnięciem wszystkie odchylają się do tyłu (od bramki), a razem z nim strzelają do przodu
	local zam = gladko(2.40, 2.92, t) * (1 - gladko(U1 - 0.04, U1 + 0.12, t))
	local strzal = gladko(U1 - 0.04, U1 + 0.12, t)
	local m = self.m[i]
	local A = m:wolna(C + kier * 6.6, -kier, H, { skala = 0.82, pochyl = -14 + 10 * (1 - wyr), zgiecie = 38, zwoj = 300 - 80 * wyr, faza = 2.3 * t + 1.9 * i, sila = 1.1 })
	if zam > 0 or strzal > 0 then
		local B = m:wolna(C + kier * 6.6, (f - kier * 0.8).Unit, H, { skala = 0.82, pochyl = -34, zgiecie = -30, zwoj = 200, faza = 2.3 * t + 1.9 * i })
		if strzal > 0 then B = Macka.mieszaj(B, m:wolna(C + kier * 6.6, (f + kier * 1.9).Unit, H, { skala = 0.82, pochyl = 26, zgiecie = 60, zwoj = 150, faza = 2.3 * t + 1.9 * i }), strzal) end
		A = Macka.mieszaj(A, B, max(zam, strzal))
	end
	m:rysuj(A, 0.82)
	return true
end
-- macka, która łapie piłkę i ciska ją dalej
function M:_podaje(nr, G, t, wyr, chwyt, rzut, chow, pil)
	if t < wyr or t > chow + 0.6 then return end
	local m = self.m[nr]
	local H = 9.4 * ciezko(udzial(wyr, chwyt + 0.02, t)) * (1 - gladko(chow, chow + 0.6, t))
	local we = gladko(chwyt - 0.16, chwyt, t) * (1 - gladko(rzut - 0.01, rzut + 0.22, t))
	local ku = (f + bokK * 0.85).Unit -- płaszczyzna ramienia skręcona ku kamerze: widać łuk, a nie sam grzbiet
	local K
	if we < 1 then
		if t < (chwyt + rzut) / 2 then
			K = m:wolna(G, ku, H, { pochyl = -46, zgiecie = 30, zwoj = 90, faza = 3 * t + nr })
		else
			K = m:wolna(G, ku, H, { pochyl = klucze({ { rzut, 10 }, { rzut + 0.20, 44 }, { rzut + 0.62, 6 }, { rzut + 1.0, 14 } }, t, 2), zgiecie = 40, zwoj = klucze({ { rzut, 40 }, { rzut + 0.2, 60 }, { rzut + 0.7, 260 } }, t, 2), faza = 3 * t + nr })
		end
	end
	if we > 0 then
		local a = rad(klucze({ { chwyt - 0.2, 96 }, { chwyt + 0.09, 86 }, { rzut, 12 }, { rzut + 0.2, 0 } }, t, 2))
		local B = m:trzyma(G, if t > rzut then self.puscil or pil else pil, ku * cos(a) + Y * sin(a), { owin = mix(130, 60, gladko(chwyt + 0.12, rzut, t)), cofnij = 1.2 * cos(a) })
		K = if K then Macka.mieszaj(K, B, we) else B
	end
	m:rysuj(K, 1)
	return true
end
-- macki wzdłuż toru: wyrastają za piłką i odprowadzają ją wzrokiem
local LAS = { [2] = { 0.47, 5.6, 9.0, 3.78 }, [3] = { 0.70, 7.4, 11.0, 3.98 }, [4] = { 0.86, 10.5, 10.0, 4.10 } } -- część drogi, w bok, wysokość, kiedy
function M:_las(nr, t)
	local d = LAS[nr]
	local H = d[3] * ciezko(udzial(d[4], d[4] + 0.55, t)) * (1 - gladko(4.55, 4.95, t))
	if H < 0.1 then return end
	local G = V3(POCZ.X, 0, POCZ.Z) + f * (d[1] * DL) - bokK * d[2]
	local m = self.m[nr]
	m:rysuj(m:wolna(G, f, H, { skala = 1.1, pochyl = klucze({ { d[4], -30 }, { d[4] + 0.75, 24 } }, t, 2), zgiecie = 50, zwoj = 210, faza = 3 * t + nr, sila = 1.2 }), 1.1)
	return true
end
local function docisk(s, t) -- z której strony macka pcha piłkę: z dołu, od przodu i z boku, więc piłkę widać nad nią
	return (-BZ * 0.12 + Y * (0.80 + 0.10 * sin(2.1 * t + s)) - BX * (0.62 * s)).Unit
end
function M:_trzecia(t, pil)
	local wyr = RZUT2 - 0.12
	if t < wyr then return end
	local m, G = self.m[1], BAZY[3]
	local kon = if GOL then PCHA + 0.09 else PCHA
	local H = 10 * ciezko(udzial(wyr, CHWYT3, t))
	local we = gladko(CHWYT3 - 0.16, CHWYT3, t) * (1 - gladko(kon, kon + 0.24, t))
	local ku = (f + bokK * 0.7).Unit
	local K
	if t < CHWYT3 then
		K = m:wolna(G, ku, H, { pochyl = -40, zgiecie = 26, zwoj = 80, faza = 3 * t })
	elseif t > kon then
		H = 10 * (1 - gladko(kon + 0.42, kon + 1.0, t))
		if H < 0.1 then return end
		K = self:_puszcza(m, NAS3, t - kon, H, STRONA_G)
	end
	if we > 0 then
		local a = rad(klucze({ { CHWYT3 - 0.2, 92 }, { CHWYT3 + 0.10, 84 }, { ZAMACH3, 40 }, { KON - 0.03, -28 } }, t, 2))
		local v = (ku * cos(a) + Y * sin(a)):Lerp(docisk(STRONA_G, t), gladko(KON - 0.06, KON + 0.45, t))
		local B = m:trzyma(G:Lerp(NAS3, gladko(KON + 0.1, KON + 0.8, t)), pil, v, { owin = mix(130, 60, gladko(ZAMACH3, KON, t)) + 26 * zryw(t), wys = 3.2 + 0.7 * sin(1.9 * t) + 1.3 * zryw(t), cofnij = 1.6 })
		K = if K then Macka.mieszaj(K, B, we) else B
	end
	m:rysuj(K, 1)
	return true
end
-- po siłowaniu: gol — macki rozkładają się na boki, obrona — odbite klapią na murawę
function M:_puszcza(m, G, e, H, s)
	local na = BX * s
	if GOL then -- cios do przodu, potem rozkłada się na bok
		local q = gladko(0.16, 0.6, e)
		return m:wolna(G, (-BZ * (1 - q) + na * (0.35 + q)).Unit, H, { pochyl = 34 - 14 * q, zgiecie = 34, zwoj = 40 + 200 * q, faza = 3 * e })
	end
	local x = wyjscie(min(1, e / 0.42), 2)
	return m:wolna(G, (na + BZ * 0.7).Unit, H, { pochyl = 78 * x + 6 * exp(-5 * max(0, e - 0.42)) * sin(20 * e), zgiecie = 20 - 30 * x, zwoj = 60, faza = 2 * e, sila = 1 - 0.6 * x })
end
function M:_czwarta(t, pil)
	local wyr = KON - 0.30
	if t < wyr then return end
	local kon = if GOL then PCHA + 0.09 else PCHA
	local m, G = self.m[2], NAS4
	local H = 9 * ciezko(udzial(wyr, KON + 0.35, t))
	local we = gladko(KON + 0.10, KON + 0.42, t) * (1 - gladko(kon, kon + 0.24, t))
	local s = -STRONA_G
	local K
	if t < KON + 0.42 then
		K = m:wolna(G, BX * -s, H, { pochyl = -30, zgiecie = 40, zwoj = 150, faza = 3 * t })
	elseif t > kon then
		H = 9 * (1 - gladko(kon + 0.34, kon + 1.0, t))
		if H < 0.1 then return end
		K = self:_puszcza(m, G, t - kon, H, s)
	end
	if we > 0 then
		local B = m:trzyma(G, pil, docisk(s, t + 1), { owin = 60 + 26 * zryw(t), wys = 2.8 + 0.7 * sin(2.3 * t + 2) + 1.3 * zryw(t), cofnij = 1.6 })
		K = if K then Macka.mieszaj(K, B, we) else B
	end
	m:rysuj(K, 1)
	return true
end
-- dwie wielkie macki po bokach: w siłowaniu straszą, przy zrywie rzucają się do przodu, w finale stoją za bramką po bokach głowy
function M:_boczna(nr, s, t)
	local m = self.m[nr]
	local wyr = KON - 0.10 + 0.14 * (nr - 3)
	if t < wyr then return end
	local z = zryw(t)
	local kon = if GOL then PCHA + 0.05 else PCHA
	local H = 12.5 * ciezko(udzial(wyr, wyr + 0.8, t)) * (1 - gladko(kon + (if GOL then 0.1 + 0.08 * (nr - 3) else 0), kon + (if GOL then 0.75 else 0.5), t))
	if H > 0.1 then
		local G = PKG + BX * (s * 7.4) - BZ * 0.6
		m:rysuj(m:wolna(G, BX * -s, H, { skala = 1.08, pochyl = -20 + 16 * sin(1.5 * t + nr) * 0.4 + 24 * z + (if t > kon then -46 * gladko(kon, kon + 0.4, t) else 0), zgiecie = 62 + 22 * z, zwoj = 240 - 120 * z, faza = 2.1 * t + nr, sila = 1.3 }), 1.08)
		return true
	end
	if GOL then
		wyr = GLOWA + 0.16 + 0.10 * (nr - 3)
		H = 15.5 * ciezko(udzial(wyr, wyr + 0.75, t)) * (1 - gladko(TONIE + 0.1, TONIE + 0.85, t))
		if H > 0.1 then
			m:rysuj(m:wolna(BRAMA * V3(s * (SB + 5.6), 0, -6.5), BX * s, H, { skala = 1.32, pochyl = 6, zgiecie = 24, zwoj = 330, faza = 2.4 * t + 2 * nr, sila = 1.5 }), 1.32)
			return true
		end
	end
	return
end
-- (gol) dwie macki zza słupków: zamach, trzask w poprzeczkę, ściskanie
function M:_miazdzy(nr, s, t)
	local wyr = GLOWA + 0.30
	if not GOL or t < wyr then return end
	local m = self.m[nr]
	local G = BRAMA * V3(s * (SB + 3.0), 0, 1.2)
	local od = 0.05 * (nr - 5)
	local H = 13 * ciezko(udzial(wyr, MIAZGA - 0.22, t)) * (1 - gladko(TONIE, TONIE + 0.8, t))
	if H < 0.1 then return end
	local we = gladko(MIAZGA - 0.13 + od, MIAZGA + od, t) * (1 - gladko(TONIE - 0.1, TONIE + 0.25, t))
	local K = m:wolna(G, BX * -s, H, { skala = 1.15, pochyl = -10 - 26 * gladko(MIAZGA - 0.42, MIAZGA - 0.14, t), zgiecie = 40, zwoj = 230, faza = 3 * t + nr })
	if we > 0 then
		local sc = 0.5 + 0.5 * sin(9 * (t - MIAZGA)) * exp(-1.2 * (t - MIAZGA)) -- ściska coraz słabiej
		local C = BRAMA * V3(s * (SB - 3.4 - 0.3 * sc), WB - 0.05, 0)
		K = Macka.mieszaj(K, m:trzyma(G, C, (-Y * 0.9 - BX * (0.45 * s)).Unit, { skala = 1.15, r = 0.42, owin = 150 + 20 * sc, wys = 9.5, cofnij = 0 }), we)
	end
	m:rysuj(K, 1.15)
	return true
end

---------------------------------------------------------------- głowa
local ZERKA, WLEWO = PKG, 1
local function zerka(kto) -- (obrona) między kamerą a bramką, z lewej strony kadru; gdy bramkarz stoi tam z piłką, to z prawej
	local fw = ((PK - L.gdzieKamera()) * POZIOM).Unit
	local lewo = -fw:Cross(Y)
	WLEWO = if ((Obr.pilka(ZERK + 0.9, kto) - PKG) * POZIOM):Dot(lewo) > 0.4 then -1 else 1
	return PKG - fw * 3.6 + lewo * (5.9 * WLEWO)
end
function M:_glowa(t)
	local rz = self.rz
	if GOL then
		local wyn = ciezko(udzial(GLOWA, GLOWA + 0.62, t)) * (1 - gladko(TONIE + 0.15, TONIE + 1.0, t))
		if wyn < 0.02 then return rz:schowaj() end
		local e = t - MIAZGA
		local cios = exp(-5 * max(0, e)) * (if e > 0 then 1 else 0) -- głowa rusza razem z ciosem
		local zam = gladko(MIAZGA - 0.40, MIAZGA - 0.12, t) * (1 - gladko(MIAZGA - 0.12, MIAZGA, t))
		local smiech = gladko(0.25, 0.5, e) * (1 - gladko(TONIE - 0.1, TONIE + 0.2, t))
		local C = BRAMA * V3(1.0, 0, -9.0)
		local y = mix(-18, 4.4, wyn) + 0.35 * sin(2.1 * t) + 1.1 * zam - 1.5 * cios * cos(9 * e) + 0.35 * abs(sin(9.5 * t)) * smiech
		local ku = ((L.gdzieKamera() - C) * POZIOM).Unit
		local cf = CFrame.lookAlong(V3(C.X, y, C.Z), ku) * KAT(rad(-5 + 7 * zam - 9 * cios), rad(3 * sin(1.3 * t)), rad(2.5 * sin(1.7 * t)))
		local gniew = 5 * zam - 8 * smiech
		local pat = CF(0, -0.35 * gladko(GLOWA + 0.4, GLOWA + 0.6, t), 0) -- patrzy w dół, na bramkę
		L.naBoisku(function() rz:ustaw(cf, 1.08, { BrewL = CF(0, -0.5 * zam + 0.5 * smiech, 0) * KAT(0, 0, rad(-gniew)), BrewP = CF(0, -0.5 * zam + 0.5 * smiech, 0) * KAT(0, 0, rad(gniew)), ZrenicaL = pat, ZrenicaP = pat, BlikL = pat, BlikP = pat }) end)
		self.leb = cf
		return
	end
	local S = 0.46
	local wyn = ciezko(udzial(ZERK, ZERK + 0.55, t)) * (1 - gladko(ZERK1 - 0.1, ZERK1 + 0.5, t))
	if wyn < 0.02 then return rz:schowaj() end
	local e = t - ZERK
	local ku = ((L.gdzieKamera() - ZERKA) * POZIOM).Unit
	local y = mix(-8.5, -1.95, wyn) + 0.12 * sin(3 * t)
	local cf = CFrame.lookAlong(V3(ZERKA.X, y, ZERKA.Z), kat(ku, 0.22 * WLEWO)) * KAT(rad(4), 0, rad(3 * sin(2 * t)))
	-- zawstydzony: brwi w daszek, oczy uciekają w bok i wracają
	local bok = klucze({ { 0.5, 0 }, { 0.75, 0.55 * WLEWO }, { 1.25, 0.55 * WLEWO }, { 1.45, -0.1 }, { 3, -0.1 } }, e, 2) * S
	local mr = max(exp(-((e - 0.62) / 0.07) ^ 2), exp(-((e - 1.55) / 0.07) ^ 2)) -- mrugnięcie: brew zjeżdża na oko
	local pat = CF(bok, 0.15 * S, 0)
	L.naBoisku(function() rz:ustaw(cf, S, { BrewL = CF(0, (1.5 - 2.2 * mr) * S, 0) * KAT(0, 0, rad(34)), BrewP = CF(0, (1.5 - 2.2 * mr) * S, 0) * KAT(0, 0, rad(-34)), ZrenicaL = pat, ZrenicaP = pat, BlikL = pat, BlikP = pat }) end)
end
function M:_bialaFlaga(t) -- mała macka obok głowy macha chorągiewką
	if not self.flaga then return end
	local wyr = ZERK + 0.45
	local H = 6.0 * ciezko(udzial(wyr, wyr + 0.5, t)) * (1 - gladko(ZERK1 - 0.05, ZERK1 + 0.45, t))
	if H < 0.1 then
		self:_poloz(self.flaga)
		self:_poloz(self.drzewce)
		return
	end
	local m = self.m[5]
	local ku = ((L.gdzieKamera() - ZERKA) * POZIOM).Unit
	local pr = -ku:Cross(Y) * WLEWO
	local mach = sin(8.5 * (t - wyr))
	local K = m:wolna(ZERKA - pr * 3.8 + ku * 0.9, pr, H, { skala = 0.62, pochyl = -8 + 11 * mach, zgiecie = 26 + 12 * mach, zwoj = 30, faza = 3 * t, sila = 0.6 })
	m:rysuj(K, 0.62)
	local p = K.p[Macka.N - 1]
	local d = (K.p[Macka.N] - K.p[Macka.N - 3]).Unit
	d = (d * 0.5 + Y).Unit
	local x = (pr - d * pr:Dot(d)).Unit
	local cf = CFrame.fromMatrix(p, x, d) * CF(0, -0.5, 0)
	local w = 1.15 * min(1, H / 3)
	self:_poloz(self.drzewce, self.drzewce.b * w, cf)
	self:_poloz(self.flaga, self.flaga.b * V3(1, 1, 1 + 0.8 * abs(mach)) * w, cf * KAT(0, rad(-16 * mach), 0))
	return true
end

function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	local cios = if GOL and t > MIAZGA then exp(-3.2 * (t - MIAZGA)) * (1 - gladko(1.2, 1.7, t - MIAZGA)) else 0
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.30 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) + 0.45 * cios else 0, d2 * 13)
	br:swiec(if gol then 0.45 * gladko(0, 0.10, d2) * (1 - gladko(0.5, 1.0, d2)) + 0.5 * cios else 0, TONY[7])
	roj:zacznij()
	kl:zacznij()
	local pil = L.P(r.p)
	if t < RZUT2 + 0.2 then self.puscil = nil end
	if not GOL and t > PCHA then ZERKA = zerka(self.sc.bramkarz) end
	local C0 = L.P(V3(U.O.X, 0, U.O.Z):Lerp(B0 * POZIOM, 0.6)) * POZIOM
	L.naBoisku(function()
		---------------- macki
		local widac = {}
		if t < U1 + 1.0 then for i = 1, 4 do widac[i] = self:_wokol(i, t, C0) end end
		self.puscil = nil
		if t > RZUT1 and t < RZUT1 + 0.3 then self.puscil = naBoisku(RZUT1) end
		widac[5] = self:_podaje(5, BAZY[1], t, U1 - 0.02, CHWYT1, RZUT1, RZUT1 + 0.65, pil)
		self.puscil = nil
		if t > RZUT2 and t < RZUT2 + 0.3 then self.puscil = naBoisku(RZUT2) end
		widac[6] = self:_podaje(6, BAZY[2], t, RZUT1 - 0.16, CHWYT2, RZUT2, RZUT2 + 0.75, pil)
		for i = 2, 4 do if t < KON and not widac[i] then widac[i] = self:_las(i, t) end end
		widac[1] = widac[1] or self:_trzecia(t, pil)
		widac[2] = widac[2] or self:_czwarta(t, pil)
		widac[3] = widac[3] or self:_boczna(3, STRONA_G, t)
		widac[4] = widac[4] or self:_boczna(4, -STRONA_G, t)
		widac[5] = widac[5] or self:_miazdzy(5, STRONA_G, t) or self:_bialaFlaga(t)
		widac[6] = widac[6] or self:_miazdzy(6, -STRONA_G, t)
		for i, m in self.m do if not widac[i] then m:schowaj() end end
		self:_glowa(t)
		---------------- woda
		if t < BASEN - 0.05 then
			local Ro = 7.8 * sprezyscie(udzial(WIR, WIR + 0.75, t)) * (1 - gladko(U1 + 0.20, U1 + 0.80, t))
			self:_wir(C0, Ro, t)
			local s = gladko(WIR + 0.10, WIR + 0.7, t) * (1 - gladko(U1 - 0.1, U1 + 0.35, t))
			self:_grzywacz(C0, Ro * 1.02, t, 27, 1.7, s)
			self:_pasma(C0, 7.2, t, s * gladko(0.9, 1.5, t))
			self:_plusk(C0, t - TUP, 1.0, 24, 11, nil, 1.6)
			for i, d in WOKOL do self:_plusk(C0 + kat(f, d[1]) * 6.6, t - d[3] - 0.12, 0.5, 6, 20 + i, nil, 0.9) end
		else
			local konc = if GOL then TONIE + 0.7 else ZERK1 + 0.2
			local Ro = 7.0 * sprezyscie(udzial(BASEN, BASEN + 0.5, t)) * (1 - gladko(konc, konc + 0.7, t))
			local C = PKG + BZ * 2.2
			if GOL then
				local x = gladko(TE - 0.15, TE + 0.5, t)
				C = C:Lerp(BRAMA * V3(0.6, 0, -2.6), x)
				Ro *= mix(1, 2.35, x)
			else
				local x = gladko(PCHA + 0.2, ZERK, t)
				C = C:Lerp(ZERKA, x)
			end
			self:_wir(C, Ro, t)
			local s = gladko(KON - 0.1, KON + 0.5, t) * (1 - gladko(konc - 0.1, konc + 0.5, t))
			if GOL and t > TE - 0.15 then
				s = gladko(GLOWA, GLOWA + 0.5, t) * (1 - gladko(TONIE + 0.3, TONIE + 1.1, t))
				self:_fale(t, s)
			else
				self:_grzywacz(C, Ro * 0.98, t, 30, 1.3 + 0.8 * zryw(t), s)
			end
		end
		self:_plusk(BAZY[1], t - U1 + 0.04, 0.7, 15, 31, nil, 1)
		self:_plusk(BAZY[2], t - RZUT1 + 0.12, 0.7, 15, 32, nil, 1)
		self:_plusk(BAZY[3], t - RZUT2 + 0.06, 0.7, 15, 33, nil, 1)
		for i, s in PCHNIECIA do self:_plusk(PKG + BZ * 2.4, t - s, 0.9, 15, 60 + i, nil, 2.4) end
		if GOL then
			self:_plusk(BRAMA * V3(1.2, 0, -7), t - GLOWA - 0.04, 2.8, 21, 71, nil, 6.5)
			for s = -1, 1, 2 do self:_plusk(BRAMA * V3(s * (SB - 2.6), WB - 0.4, 0.4), t - MIAZGA - 0.02, 1.3, 9, 80 + s, BZ * 3, 0.6) end
			self:_kregi(BRAMA * V3(0, 0, 1.5), t - MIAZGA, 17, 12, 0.6)
			self:_sciekanie(t)
		else
			for s = -1, 1, 2 do self:_plusk(PKG + BX * (s * 6.5) + BZ * 3.5, t - PCHA - 0.40, 0.9, 12, 41 + s, nil, 0.8) end
			self:_plusk(ZERKA, t - ZERK - 0.05, 1.0, 21, 47, nil, 3.4)
		end
		---------------- woda ciągnie się za piłką
		local sl = gladko(U1 + 0.02, U1 + 0.14, t) * (1 - gladko(KON - 0.02, KON + 0.16, t))
		if sl > 0.03 then
			for i = 1, 22 do
				local t0 = t - 0.06 - 0.016 * i
				if t0 > U1 then
					local x = i / 22
					local p = naBoisku(min(t0, KON))
					local a = 9 * t - 0.8 * i
					p += Y * (sin(a) * 0.55 * x) + bokK * (cos(a) * 0.55 * x)
					local g = if i % 3 == 0 then roj else kl
					g:grupa(p, OS)
					g:kostka(p, 0.62 * sl * (1 - x) ^ 0.7 * (0.75 + 0.4 * los(i, 3)), if i % 3 == 0 then 2 elseif i % 3 == 1 then 1 else 3)
				end
			end
		end
	end)
	---------------- uderzenia
	for i, z in { { U1, B0, F + Y * 0.45, 3.0, 10, F * 4 + Y * 2 }, { KON, PK, BZ + Y * 0.25, 6.4, 10, BZ * 2.4 + Y * 1.6 }, { if GOL then PCHA else 99, PK, BZ + Y * 0.2, 5.4, 16, BZ * -3 } } do
		local e = t - z[1]
		if e > 0 and e < 1.2 then
			local x = e / 0.5
			if x < 1 then Mix.pierscien(kl, 15, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.68 * (1 - gladko(0.35, 1, x)), function(_, j) return ({ 1, 7, 2 })[j % 3 + 1] end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4] * 0.85, zyc = 0.8, bok = 0.44, kier = z[6], ziarno = i, ton = { 7, 2, 6, 3 } })
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), if i % 3 == 0 then 7 else 2)
			end
		end
	end
	roj:skoncz()
	kl:skoncz()
	self.lampaZ.CFrame = L.W(CF(r.p * POZIOM + V3(0, max(1.4, r.p.Y + 1), 0)))
	local bs = 0.6 * gladko(WIR, WIR + 0.5, t) * (1 - gladko(PCHA, PCHA + 0.4, t))
	for _, z in { { TUP, 0.7 }, { U1, 0.8 }, { KON, 1.0 }, { TE, 1.0 } } do
		local q = t - z[1]
		if q > -0.03 and q < 1 then bs = max(bs, z[2] * min(1, (q + 0.03) * 24) * exp(-4 * max(0, q))) end
	end
	self.lampa.Brightness = bs
	if GOL then
		local w = gladko(GLOWA, GLOWA + 0.4, t) * (1 - gladko(TONIE + 0.2, TONIE + 0.9, t))
		self.swiatloF.Brightness = w * (1.1 + 0.9 * cios)
		if w > 0 and self.leb then self.lampaF.CFrame = CF(self.leb * V3(0, 9, -13)) end
	end
end

---------------------------------------------------------------- finał: fale po obu stronach bramki i woda ściekająca z głowy
function M:_fale(t, sila)
	if sila < 0.03 then return end
	local kl = self.kl
	local ud = if t > MIAZGA then exp(-3 * (t - MIAZGA)) * sin(min(pi, 9 * (t - MIAZGA))) else 0
	for s = -1, 1, 2 do
		for i = 0, 9 do -- schodkowy grzywacz: najwyższy przy słupku, dalej coraz niższy
			local x = i / 9
			local p = BRAMA * V3(s * (SB + 0.9 + 11 * x), 0, -1.6 + 2.6 * x + 0.8 * sin(i * 1.7))
			local h = sila * ((4.6 - 3.0 * x) * (0.62 + 0.38 * sin(3.4 * t - 1.05 * i + s)) + 0.5 + 2.4 * ud * (1 - 0.6 * x))
			kl:grupa(p, BRAMA.Rotation)
			kl:kostka(V3(p.X, h / 2, p.Z), V3(1.2, h, 1.3), if i % 3 == 0 then 4 else 3)
			kl:kostka(V3(p.X, h + 0.2, p.Z), V3(1.26, 0.5 + 0.3 * los(i, 5), 1.38), if i % 4 == 3 then 2 else 1)
		end
	end
end
function M:_sciekanie(t)
	if not self.leb or t < GLOWA or t > TONIE + 0.6 then return end
	local kl = self.kl
	for i = 1, 9 do
		local t0 = GLOWA + 0.30 + 0.09 * i + 0.1 * los(i, 9)
		local q = t - t0
		if q > 0 and q < 0.9 then
			local a = los(i, 4) * TAU
			local p = self.leb * V3(6.8 * cos(a), 7 + 7 * los(i, 6), -5.5 * abs(sin(a)) - 1.2) - Y * (1.5 * q + 9 * q * q)
			if p.Y > 0.3 then
				kl:grupa(p, OS)
				kl:kostka(p, (0.45 + 0.5 * los(i, 8)) * min(1, q * 9) * (1 - gladko(0.55, 0.9, q)), 1 + i % 3)
			end
		end
	end
end

function M:sila(t)
	local s = 0.12 * gladko(WIR, WIR + 0.5, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { TUP, 0.3, 6 }, { U1, 0.3, 7 }, { KON, 0.5, 6 }, { TE, 0.5, 7 }, { MIAZGA, 0.8, 7 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
