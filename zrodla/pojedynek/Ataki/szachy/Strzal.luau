--!native
--!optimize 2
-- STRZAŁ „ROYAL CHECKMATE”: kotek w koronie tupie i od jego łapy murawa falą zmienia się w szachownicę, a obok wyrastają białe figury z kocimi uszami.
-- Z góry spada złoty koń. Kotek kopie mu piłkę na pysk, a koń niesie ją skokami w kształcie litery L z pola na pole: każde lądowanie to ciężki stuk i zapalone pole.
-- Siłowanie: koń napiera i wali pyskiem. Gol: za bramką spada z nieba kolosalna złota królowa i fala uderzeniowa podnosi kafle. Obrona: koń chwieje się i pada jak poddany król.
-- Figury: modele/skille/szachy.py, kostki: Mix.luau, miejsca i ruch konia: Plansza.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local T = require(script.Parent.Plansza)
local DaneF, DaneK = require(script.Parent.DaneFigur), require(script.Parent.DaneKoniaZ)
local DaneQ, DaneP = require(script.Parent.DaneKrolowej), require(script.Parent.DanePlanszy)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local TONY = { RGB(255, 246, 214), RGB(255, 216, 104), RGB(255, 172, 40), RGB(196, 110, 240), RGB(120, 60, 190) } -- świecą: 1 krem, 2 jasne złoto, 3 złoto, 4 lila, 5 fiolet
local MATOWE = { RGB(246, 240, 252), RGB(60, 48, 122), RGB(240, 184, 62), RGB(206, 194, 226), RGB(150, 132, 190) } -- 1 białe pole, 2 ciemne pole, 3 złoto, 4 kurz, 5 kurz w cieniu
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local TUP, STAWIA, LAPIE, SKOK0, PADA, ZNIKA = T.TUP, T.STAWIA, T.LAPIE, T.SKOK0, T.PADA, T.ZNIKA
local RP, B0, TS, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = T.PCHNIECIA
local SPADA = TE - 0.36 -- (gol) królowa wychodzi zza górnego brzegu kadru
local KROLOWA = BRAMA * V3(0.6, 0, -11.5) -- tu się wbija (ustawia M.miejsce)
local GASNIE = if GOL then 13.75 else 12.75 -- szachownica chowa się falą

---------------------------------------------------------------- tor piłki
-- Od kopnięcia do obrony liczy się NA BOISKU (piłka siedzi na pysku konia). init.luau chce piłkę w układzie sceny, dlatego doSceny() odwraca
-- przełożenie z Klocki.luau (te same liczby 0,16 i 0,86).
local mA, mD = CFrame.identity, (PK - B0):Dot(F)
local function doSceny(q) -- szuka wagi w: dla każdej wagi punkt sceny wynika wprost z równania (1 − w)·A·p + w·p = q, a waga ma się zgadzać z miejscem tego punktu
	local x0, z0, d = mA.XVector, mA.ZVector, mA.Position
	local function punkt(w)
		local v = 1 - w
		local a, b, c, e = v * x0.X + w, v * z0.X, v * x0.Z, v * z0.Z + w
		local X, Z = q.X - v * d.X, q.Z - v * d.Z
		local wy = a * e - b * c
		if abs(wy) < 1e-4 then wy = 1e-4 end
		return V3((X * e - b * Z) / wy, q.Y, (a * Z - X * c) / wy)
	end
	local a, b = 0, 1
	for _ = 1, 24 do
		local w = (a + b) / 2
		local x = max(0, min(1, ((punkt(w) - B0):Dot(F) / mD - 0.16) / 0.70))
		if x * x * (3 - 2 * x) > w then a = w else b = w end
	end
	return punkt((a + b) / 2)
end
local function ukladKonia(t) -- zero modelu konia na boisku, skala, zgniecenie w pionie
	local p, kier, th, zg, kol = T.kon(t)
	local w = T.skala(t)
	return CF(p) * CFrame.lookAlong(ZERO, kier) * CF(0, 0, -2.4 * w) * KAT(-th, 0, 0) * CF(0, 0, 2.4 * w) * KAT(0, 0, kol), w, zg
end
local function naPysku(t)
	local cf, w, zg = ukladKonia(t)
	return cf * V3(0, 6.2 * w * zg, -(3.2 * w + RP))
end
local function tor(t) -- na boisku, U1 … KON
	if t < LAPIE then
		local x = udzial(U1, LAPIE, t)
		return (T.S + Y * B0.Y):Lerp(naPysku(LAPIE), x) + Y * (1.6 * 4 * x * (1 - x))
	end
	return naPysku(t):Lerp(PK, gladko(KON - 0.06, KON, t))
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
local zryw = T.zryw
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		local e = t - STAWIA -- koń spada tuż obok: piłka podskakuje
		return V3(B0.X, mix(RP, B0.Y, gladko(2.9, U1, t)) + (if e > 0 then 0.55 * exp(-4 * e) * abs(sin(9 * e)) else 0) * (1 - gladko(2.9, U1, t)), B0.Z)
	elseif t <= KON then
		return doSceny(tor(t))
	elseif t <= PCHA then
		return PK + BX * (0.04 * sin(t * 57)) + Y * (0.04 * sin(t * 49 + 1)) - BZ * (0.08 * sin(t * 21) + 0.18 * zryw(t))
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
	then { { 0, 0 }, { U1, 0 }, { LAPIE, 5 }, { KON, 9 }, { PEK, 12 }, { PCHA, 13 }, { TE, 20 }, { TE + 0.25, 22 }, { TE + 1.4, 21 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { U1, 0 }, { LAPIE, 5 }, { KON, 9 }, { PEK, 11 }, { PCHA, 11.5 }, { Czas.LAP, 15 }, { Czas.RZUT, 15 }, { WRACA, 21 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end

---------------------------------------------------------------- lądowania i wstrząsy
local LAD = {} -- { chwila, numer pola, siła }
local function liczLadowania()
	LAD = { { STAWIA, 0, 0.9 } }
	for i = 1, T.J do
		local _, b = T.skok(i)
		LAD[i + 1] = { b, i, if i == T.J then 1.3 else 1 }
	end
end
M.WSTRZASY = { { TUP, 0.16 }, { STAWIA, 0.34 }, { U1, 0.08 } }
local STALE = #M.WSTRZASY
function M.miejsce(G, kier)
	mA = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	T.ustaw(G * POZIOM, kier, (mA * B0) * POZIOM, PK, BRAMA)
	liczLadowania()
	KROLOWA = BRAMA * V3(if T.SG > 0 then 0.6 else 7.6, 0, -11.5) -- w prawej części kadru: z lewej jest napis
	for i = #M.WSTRZASY, STALE + 1, -1 do M.WSTRZASY[i] = nil end
	for i = 2, #LAD do table.insert(M.WSTRZASY, { LAD[i][1], if i == #LAD then 0.55 else 0.26 }) end
	for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
	for _, w in if GOL then { { PCHA, 0.24 }, { TE, 0.95 }, { TE + 0.36, 0.25 } } else { { PCHA, 0.24 }, { PADA + 0.52, 0.34 } } do table.insert(M.WSTRZASY, w) end
end
M.miejsce(U.O, F)

---------------------------------------------------------------- kamera
function M.ujecie(t, cf, _, pol)
	local x = pol / 0.70
	local a = gladko(0.05, 0.95, t)
	local b = gladko(U1 - 0.04, 3.62, t) -- z tyłu na bok konia
	local k = gladko(4.66, KON + 0.30, t) -- oddaje kamerę siłowaniu
	if a > 0 and k < 1 then
		-- zapowiedź: zza kotka z lewej, szachownica biegnie przez cały kadr do bramki
		local o = gladko(1.0, 2.42, t) -- objeżdża kotka z lewej, żeby nie zasłaniał konia
		local p0 = T.S - T.KI * mix(18.5, 13.5, o) - T.NI * (mix(9.5, 14, o) * x) + Y * mix(8.2, 7.4, o)
		local c0 = CFrame.lookAlong(p0, T.KI) * KAT(0, -rad(mix(20, 33, o)), 0) * KAT(-rad(mix(6.5, 3.5, o)), 0, 0)
		-- lot: z boku i trochę z tyłu, równo z koniem; koń zostaje w tej części kadru, której nie zasłania plansza bramkarza
		local M0 = ZERO -- gdzie koń jest średnio w tej okolicy czasu: kamera płynie równo, a on skacze
		for i = -4, 4 do M0 += (T.kon(math.clamp(t + 0.04 * i, SKOK0, KON))) * POZIOM / 9 end
		local fi, ro = T.SG * 0.98, if T.SG > 0 then 24 else 25 + 0.7 * T.KROK -- z lewej koń skacze ku kamerze, więc stoi ona dalej
		local p1 = M0 - T.KI * (cos(fi) * ro) + T.NI * (sin(fi) * ro) + Y * 7.0
		local gdzie = if T.SG > 0 then mix(-0.30, -0.44, gladko(3.3, 3.75, t)) else -0.26
		local pc = c0.Position:Lerp(p1, b) + Y * (6 * 4 * b * (1 - b)) -- nad kotkiem na drugą stronę
		local c1 = CFrame.lookAt(pc, M0 + Y * (5.4 + 0.25 * T.kon(min(t, KON)).Y)) * KAT(0, math.atan(gdzie * pol), 0) -- wzrok cały czas na koniu
		local c = CFrame.lookAt(pc, pc + c0.LookVector:Lerp(c1.LookVector, gladko(U1 - 0.06, 3.26, t)).Unit * 20)
		local w = a * (1 - k)
		local p = cf.Position:Lerp(c.Position, w)
		cf = CFrame.lookAt(p, p + cf.LookVector:Lerp(c.LookVector, w).Unit * 20)
	end
	local g = if GOL then gladko(PCHA - 0.12, TE + 0.18, t) * (1 - gladko(14.0, 15.1, t)) else 0.55 * gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t))
	if g > 0 then -- wynik: odjazd, przy golu wzrok idzie w górę, żeby zmieściła się cała królowa
		local tyl = -(cf.LookVector * POZIOM).Unit
		local p = cf.Position + tyl * (11 * g) + Y * ((if GOL then -1.2 else 0.8) * g)
		cf = CFrame.lookAt(p, cf.Position + cf.LookVector * 20 + Y * ((if GOL then 6.2 else 0.4) * g))
	end
	return cf
end

---------------------------------------------------------------- budowa
local PLYT = 70
local FIGURY = { "Kon", "Goniec", "Wieza", "Krol", "Goniec", "Wieza" } -- 1–3 z prawej, 4–6 z lewej
local KAFLI = 42
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, cz = {} }, M)
	local function rzecz(n, dane, kosc)
		local m = Mix.czesc(dane, kosc):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.cz[n] = { m = m, b = m.Size, wl = false }
	end
	for i = 1, PLYT do rzecz("Plyta" .. i, DaneP, "Plyta") end
	for i, n in FIGURY do rzecz("Figura" .. i, DaneF, n) end
	rzecz("Kon", DaneK, "Kon")
	if GOL then for _, n in { "Krolowa", "Zar" } do rzecz(n, DaneQ, n) end end
	s.roj = Mix.roj(dom, 96, TONY, { obr = OS })
	s.kl = Mix.roj(dom, if GOL then 92 else 64, TONY, { obr = OS })
	for i, c in MATOWE do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.swiatla = {}
	for i = 1, 2 do -- złoto konia i królowej; drugie świeci od strony kamery
		local z = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = if i == 1 then RGB(255, 206, 120) else RGB(255, 232, 190), if i == 1 then 24 else 40, 0, false, z
		s.swiatla[i] = { z = z, l = l }
	end
	return s
end
function M:_poloz(n, rozm, cf)
	local k = self.cz[n]
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.rozm ~= rozm then
		k.rozm = rozm
		k.m.Size = k.b * rozm
	end
	if k.cf ~= cf then -- leżąca płyta nie jest przestawiana co klatkę
		k.cf = cf
		L.stan(k.m, cf)
	end
end
function M:schowaj()
	self.roj:schowaj()
	self.kl:schowaj()
	for n in self.cz do self:_poloz(n) end
	for _, x in self.swiatla do x.l.Brightness = 0 end
end

---------------------------------------------------------------- szachownica: płyty 2 × 2 pola
local FALA = 58 -- studów na sekundę
local WIERZCH = 0.10 -- wierzch pól nad murawą
local function podskok(d, e, zas, wys) -- kafel w odległości d od uderzenia: krótki skok w górę i mniejszy po nim
	e -= d / 46
	if e <= 0 or e > 0.62 or d > zas then return 0 end
	local x = e / 0.40
	local y = if x < 1 then 4 * x * (1 - x) else 0.22 * 4 * ((e - 0.40) / 0.22) * (1 - (e - 0.40) / 0.22)
	return wys * y * (1 - d / zas)
end
function M:_plansza(t)
	local P = T.POLE
	local bok = 2 * P
	local zb = math.ceil((T.D + 21) / bok) -- ostatni rząd: aż pod królową
	local za = -math.ceil(13 / bok)
	local rz = zb - za + 1
	local kol = max(3, min(6, PLYT // rz))
	local a0 = -(kol // 2)
	local n = 0
	local widac = t > TUP and t < GASNIE + 1.4
	for b = za, zb do
		for a = a0, a0 + kol - 1 do
			n += 1
			if n > PLYT then break end
			local nazwa = "Plyta" .. n
			local c = T.S + T.KI * (P * (2 * b + 0.5)) + T.NI * (P * (2 * a + 0.5))
			local ods = c - T.S
			local od = ods.Magnitude
			local x = udzial(0, 0.36, t - TUP - od / FALA)
			local z = udzial(0, 0.32, t - GASNIE - (if GOL then (c - KROLOWA).Magnitude else od) / 70)
			if not widac or x <= 0 or z >= 1 then
				self:_poloz(nazwa)
				continue
			end
			local y, prz = 0, ZERO
			for _, l in LAD do
				local e = t - l[1]
				if e > 0 and e < 1.2 then
					local q = c - T.POLA[l[2]]
					local h = podskok(q.Magnitude, e, 17, 1.15 * l[3])
					if h > 0 then
						y += h
						prz += q.Unit * h
					end
				end
			end
			if GOL and t > TE and t < TE + 1.6 then
				local q = (c - KROLOWA) * POZIOM
				local h = podskok(q.Magnitude, t - TE, 60, 4.2)
				if h > 0 then
					y += h
					prz += q.Unit * h
				end
			end
			local s = min(1, x * 3) * (1 - 0.9 * z ^ 2)
			local cf = CF(c + Y * (WIERZCH + y))
			if prz.Magnitude > 0.01 then cf *= CFrame.fromAxisAngle(Y:Cross(prz.Unit), min(0.5, prz.Magnitude * 0.10)) end
			cf *= CFrame.lookAlong(ZERO, T.KI)
			if x < 1 then -- wyskakuje spod murawy i przewraca się na swoje miejsce
				local os = Y:Cross(if od > 0.1 then ods.Unit else T.KI)
				local w = 1 - sprezyscie(x)
				cf = CF(Y * (2.6 * 4 * x * (1 - x))) * CF(cf.Position) * CFrame.fromAxisAngle(os, -1.9 * w) * cf.Rotation
			end
			if z > 0 then cf = CF(-Y * (0.6 * z)) * cf * KAT(1.2 * z * z, 0, 0) end
			self:_poloz(nazwa, V3(P * s, P, P * s), cf)
		end
	end
	for i = n + 1, PLYT do self:_poloz("Plyta" .. i) end
end

---------------------------------------------------------------- białe figury obok kotka
function M:_figury(t)
	local P = T.POLE
	local c = math.ceil((T.KROK + 4.6) / P) * P
	local krotko = T.D < 32
	for i = 1, 6 do
		local str = if i <= 3 then 1 else -1
		local nr = (i - 1) % 3 -- 0 najbliżej kotka
		local t0 = 1.02 + 0.17 * nr + (if str > 0 then 0 else 0.085)
		local zn = (if str == T.SG then 3.10 else 4.15) + 0.07 * nr -- te od strony kamery znikają, zanim koń ruszy
		local w = sprezyscie(udzial(0, 0.34, t - t0)) * (1 - gladko(zn, zn + 0.28, t))
		if w < 0.03 or (krotko and nr == 2) then
			self:_poloz("Figura" .. i)
			continue
		end
		local rzad = nr * max(2, math.round(6.2 / P)) + (if P > 5 then 0 else 1)
		local p = T.S + T.NI * (str * (c + (if nr == 1 then P else 0))) + T.KI * (rzad * P)
		local y = 0
		for _, l in LAD do
			local e = t - l[1]
			if e > 0 and e < 1 then y += podskok((p - T.POLA[l[2]]).Magnitude, e, 24, 1.8 * l[3]) end
		end
		local e = t - t0 - 0.18
		local kol = if e > 0 then 0.10 * exp(-5 * e) * sin(20 * e) else 0
		self:_poloz("Figura" .. i, V3(1, 1, 1) * w, CF(p + Y * (WIERZCH + y)) * CFrame.lookAlong(ZERO, (T.KI - T.NI * (0.35 * str)).Unit) * KAT(kol, 0, 0.8 * kol))
		if t > t0 + 0.05 and t < t0 + 0.7 then Mix.wybuch(self.kl, 6, p + Y * 0.3, t - t0 - 0.05, { zas = 3.4, zyc = 0.5, bok = 0.55, spad = 3, dol = WIERZCH, ziarno = 7 * i, ton = { 4, 1, 5 } }) end
	end
end

---------------------------------------------------------------- złoty koń, jego pola i ślad
function M:_kon(t)
	if t < STAWIA - 0.36 or t > ZNIKA + 0.3 then
		self:_poloz("Kon")
		self.konP = nil
		return
	end
	local cf, w, zg = ukladKonia(t)
	local s = w * (1 - gladko(ZNIKA, ZNIKA + 0.3, t))
	cf = CF(Y * WIERZCH) * cf
	if not GOL and t > PADA then -- pada na bok i toczy się po łuku, jak poddany król
		local e = t - PADA
		local x = min(1, e / 0.52)
		local pad = x ^ 2.4
		local odb = if e > 0.52 then 0.13 * exp(-5 * (e - 0.52)) * abs(sin(13 * (e - 0.52))) else 0
		local tocz = 0.85 * gladko(0.5, 1.8, e)
		local b = T.SG
		cf = CF(cf.Position) * KAT(0, b * tocz, 0) * cf.Rotation * CF(-b * 2.4 * w, 0, 0) * KAT(0, 0, b * (pad * 1.42 - odb)) * CF(b * 2.4 * w, 0, 0)
	end
	local xz = 1 + 0.5 * (1 - zg)
	if s > 0.03 then self:_poloz("Kon", V3(xz * s, zg * s, xz * s), cf) else self:_poloz("Kon") end
	self.konP = cf.Position
	local e = t - ZNIKA
	if e > 0 then Mix.wybuch(self.roj, 24, cf * V3(0, 3.4 * w, 0), e, { zas = 4, zyc = 0.7, bok = 0.6, spad = 2, kier = Y * 3, ziarno = 21, ton = { 1, 2, 3 } }) end
end
function M:_pole(p, x, bok) -- zapalone pole: świecąca rama i wypełnienie, które gaśnie do środka
	if x <= 0.02 then return end
	local P = T.POLE * bok
	local r = CFrame.lookAlong(ZERO, T.KI)
	self.roj:grupa(p, r)
	self.roj:kostka(p + Y * (WIERZCH + 0.06), V3(P * 0.80 * x, 0.12, P * 0.80 * x), 2)
	for i = 0, 3 do
		local q = r * KAT(0, i * pi / 2, 0)
		self.roj:grupa(p, q)
		self.roj:kostka(p + q * V3(0, WIERZCH + 0.10, -P * 0.48), V3(P * 0.98, 0.22, 0.34 * min(1, 1.6 * x)), if i % 2 == 0 then 1 else 3)
	end
end
function M:_droga(t)
	local r = CFrame.lookAlong(ZERO, T.KI)
	for i, l in LAD do
		local p = T.POLA[l[2]]
		local e = t - l[1]
		-- przed skokiem na murawie rysuje się litera L, więc widać, dokąd koń poleci
		if i > 1 then
			local a, b = T.skok(i - 1)
			local x = gladko(a - 0.10, a + 0.10, t)
			local z = 1 - gladko(KON + 0.05 * i, KON + 0.3 + 0.05 * i, t) -- cała droga świeci aż do uderzenia
			if x > 0.02 and z > 0.02 then
				local p0 = T.POLA[l[2] - 1]
				local d = p - p0
				local wp = T.KI * d:Dot(T.KI)
				local ps = d - wp
				local d1, d2 = wp.Magnitude, ps.Magnitude
				self.roj:grupa(p0, r)
				local x1 = min(1, x * 1.5)
				self.roj:kostka(p0 + wp * (x1 / 2) + Y * (WIERZCH + 0.05), V3(0.95 * z, 0.12, d1 * x1), 2)
				local x2 = max(0, x * 1.5 - 0.5)
				if d2 > 0.2 and x2 > 0.02 then self.roj:kostka(p0 + wp + ps * (x2 / 2) + Y * (WIERZCH + 0.05), V3(d2 * x2 + 0.95, 0.12, 0.95 * z), 2) end
			end
		end
		if e > 0 and e < 1.3 then
			if i < #LAD or T.J == 0 then self:_pole(p, 1 - gladko(0.30, 0.85, e), 1) end
			local x = e / 0.42
			if x < 1 then Mix.pierscien(self.kl, 20, CF(p + Y * (WIERZCH + 0.4)) * r, mix(2.2, 6.8 * l[3], wyjscie(x, 3)), 0.95 * l[3] * (1 - gladko(0.3, 1, x)), function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 4 else 5 end, { kat = 6 }) end
			Mix.wybuch(self.roj, 14, p + Y * 0.8, e, { zas = 5 * l[3], zyc = 0.55, bok = 0.40, spad = 12, kier = Y * 2.4, dol = WIERZCH, ziarno = 3 * i, ton = { 1, 2, 3 } })
		end
	end
	-- smuga skoku: złote kostki zostają na łuku, po którym przeleciał koń
	if t > SKOK0 and t < KON + 0.4 then
		for i = 1, 30 do
			local t0 = min(t, KON) - 0.36 * i / 30 - max(0, t - KON) * 0
			if t0 > SKOK0 then
				local cf, w = ukladKonia(t0)
				local x = i / 30
				local p = cf * (V3((los(i, 3) - 0.5) * 3.0, 0.5 + 3.6 * los(i, 4), 2.0) * w)
				if p.Y > 0.6 then
					self.roj:grupa(p, r)
					self.roj:kostka(p, 0.62 * (1 - x) * (0.6 + 0.7 * los(i, 5)) * (1 - gladko(KON, KON + 0.25, t)), if x < 0.3 then 1 elseif x < 0.65 then 2 else 3)
				end
			end
		end
	end
end

---------------------------------------------------------------- królowa
function M:_krolowa(t, kam)
	if not GOL then return end
	local e = t - TE
	if t < SPADA - 0.5 or t > ZNIKA + 0.45 then
		self:_poloz("Krolowa")
		self:_poloz("Zar")
		return
	end
	local K0 = KROLOWA
	local ku = ((kam - K0) * POZIOM).Unit
	-- zapowiedź: na murawie rośnie zapalone pole, z góry lecą smugi pędu
	local zap = gladko(SPADA - 0.45, SPADA, t) * (1 - gladko(TE, TE + 0.05, t))
	if zap > 0.02 then
		for i = 1, 14 do
			local f = TAU * i / 14
			local y = 34 * (1 - (2.6 * (t - SPADA) + los(i, 2)) % 1)
			local p = K0 + V3(cos(f), 0, sin(f)) * (5 + 2 * los(i, 5)) + Y * y
			self.roj:grupa(p)
			self.roj:kostka(p, V3(0.32, 4.2, 0.32) * zap, 1 + i % 3)
		end
	end
	if t < SPADA then
		self:_poloz("Krolowa")
		self:_poloz("Zar")
		return
	end
	local y = if e < 0 then 52 * (1 - udzial(SPADA, TE, t) ^ 1.6) else 0
	local zg = if e < 0 then 1.10 else 1 - 0.16 * exp(-7 * e) * cos(17 * e)
	local kol = if e < 0 then 0 else 0.075 * exp(-1.5 * e) * sin(7.5 * e)
	local z = gladko(ZNIKA, ZNIKA + 0.4, t)
	local s = 1 - z
	local xz = 1 + 0.6 * (1 - zg)
	local cf = CF(K0 + Y * (y - 0.4 - 8 * z)) * CFrame.lookAlong(ZERO, ku) * KAT(kol, 0, 0.7 * kol)
	if s > 0.03 then
		for _, n in { "Krolowa", "Zar" } do self:_poloz(n, V3(xz * s, zg * s, xz * s), cf) end
	end
	if e <= 0 then return end
	-- fala uderzeniowa: wielki pierścień i kafle, które wylatują w górę i opadają płasko
	local x = e / 0.75
	if x < 1 then
		Mix.pierscien(self.roj, 34, CF(K0 + Y * 0.7), mix(6, 25, wyjscie(x, 2.4)), 1.5 * (1 - gladko(0.35, 1, x)), function(_, j) return 1 + j % 3 end)
	end
	Mix.wybuch(self.roj, 30, K0 + Y * 2, e, { zas = 15, zyc = 1.1, bok = 0.85, spad = 16, kier = Y * 9 + ku * 5, dol = 0.1, ziarno = 9, ton = { 1, 2, 3, 2 } })
	for i = 1, KAFLI do
		local a, b, c = los(i, 11), los(i, 12), los(i, 13)
		local f = TAU * (i + 0.6 * a) / KAFLI * 5
		local ro = 7.4 + 12 * b
		local e0 = e - ro / 60
		local lot_ = 0.85 + 0.45 * c
		if e0 > 0 and e0 < lot_ + 0.55 then
			local q = min(1, e0 / lot_)
			local h = (4.5 + 7.5 * a) * (1 - 0.3 * b) * 4 * q * (1 - q)
			local p = K0 + V3(cos(f), 0, sin(f)) * (ro + 5 * q) + Y * (0.35 + h)
			local w = min(1, e0 * 12) * (1 - gladko(lot_ + 0.15, lot_ + 0.5, e0))
			self.kl:grupa(p, CFrame.fromAxisAngle(V3(sin(f), 0.2, -cos(f)).Unit, TAU * (1 - (1 - q) ^ 1.6) * (if c > 0.5 then 2 else 1)) * CFrame.lookAlong(ZERO, BZ))
			self.kl:kostka(p, V3(2.5 * w, 0.42 * w, 2.5 * w), if i % 7 == 0 then 3 elseif i % 2 == 0 then 1 else 2)
		end
	end
	-- złote iskry z korony
	local kr = gladko(0.35, 0.7, e) * s
	if kr > 0.03 then
		for i = 1, 16 do
			local q = (0.55 * t + los(i, 41)) % 1
			local f = TAU * los(i, 42) + 0.6 * t
			local p = K0 + V3(cos(f), 0, sin(f)) * (4.6 + 4 * q) + Y * (24.5 - 15 * q * q + 2.5 * q)
			self.roj:grupa(p)
			self.roj:kostka(p, 0.75 * kr * sin(pi * min(1, q * 1.1)) ^ 0.7 * (0.6 + 0.6 * los(i, 43)), 1 + i % 3)
		end
	end
end

---------------------------------------------------------------- jedna klatka
function M:_naMiejscu(t)
	local kam = L.gdzieKamera()
	self:_plansza(t)
	self:_figury(t)
	self:_kon(t)
	self:_droga(t)
	self:_krolowa(t, kam)
	local roj, kl = self.roj, self.kl
	local e = t - TUP -- tupnięcie: złoty brzeg fali biegnie przed kaflami
	if e > 0 and e < 0.75 then
		Mix.pierscien(roj, 40, CF(T.S + Y * 0.35) * CFrame.lookAlong(ZERO, T.KI), 1 + FALA * 0.62 * e, 0.85 * (1 - gladko(0.35, 0.75, e)), function(_, j) return 1 + j % 3 end, { kat = 6 })
		Mix.wybuch(kl, 12, T.S - T.KI * 1.2 + Y * 0.4, e, { zas = 4.5, zyc = 0.6, bok = 0.6, spad = 4, ziarno = 2, ton = { 4, 1, 5 } })
	end
	-- kotek woła konia: pole, na które ma spaść, zapala się i pulsuje
	local x = gladko(1.75, 2.05, t) * (1 - gladko(STAWIA, STAWIA + 0.05, t))
	if x > 0.02 then self:_pole(T.POLA[0], x * (0.75 + 0.25 * sin(16 * t)), 1) end
	-- kopnięcie
	e = t - U1
	if e > 0 then Mix.wybuch(roj, 14, T.S + Y * B0.Y, e, { zas = 3.2, zyc = 0.5, bok = 0.36, kier = T.KI * 3 + Y * 1.5, ziarno = 5, ton = { 1, 2, 3 } }) end
	-- uderzenie w obronę i pchnięcia
	Mix.wybuch(roj, 22, PK, t - KON, { zas = 6.5, zyc = 0.8, bok = 0.5, kier = -T.KK * 2 + Y * 2, ziarno = 6, ton = { 1, 2, 3, 2 } })
	for i, s in PCHNIECIA do Mix.wybuch(roj, 14, PK + Y * 0.3, t - s, { zas = 4, zyc = 0.8, bok = 0.42, spad = 6, kier = -T.KK * 1.6 + Y * 1.8, ziarno = 50 + i, ton = { 1, 2, 3 } }) end
	if t > KON + 0.3 and t < PCHA then -- żłobi podstawą: iskry i okruchy spod krawędzi, pola pod koniem świecą w rytmie
		local z = zryw(t)
		self:_pole(T.META, 0.45 + 0.25 * sin(5 * t) + 0.3 * z, 1)
		local cf, w = ukladKonia(t)
		for i = 1, 10 do
			local q = (2.4 * t + i / 10) % 1
			local str = if i % 2 == 0 then 1 else -1
			local p = cf * V3(str * (1.2 + 1.8 * los(i, 61) + 1.4 * q) * w, 0, (-1.9 + 4.6 * q) * w)
			p = V3(p.X, WIERZCH + 0.3 + 2.2 * q * (1 - q) * (0.5 + los(i, 62)), p.Z)
			kl:grupa(p)
			kl:kostka(p, 0.55 * (1 - q) * (0.5 + 0.5 * z + 0.3 * los(i, 63)), if i % 3 == 0 then 3 else 4)
		end
	end
	if GOL then
		Mix.wybuch(roj, 18, PK, t - PCHA, { zas = 6, zyc = 0.7, bok = 0.5, kier = T.KK * 3 + Y, ziarno = 8, ton = { 1, 2, 3 } })
	else
		e = t - PADA - 0.50
		if e > 0 and self.konP then
			local bokiem = V3(-T.KK.Z, 0, T.KK.X) * (T.SG * -3.4)
			Mix.wybuch(kl, 22, T.PADL - bokiem + Y * 0.4, e, { zas = 6, zyc = 0.8, bok = 0.75, spad = 4, dol = WIERZCH, ziarno = 13, ton = { 4, 1, 5 } })
		end
	end
end
function M:ustaw(t, _)
	local d2 = t - TE
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.32 * min(1, d2 * 12) * exp(-2.2 * d2) else 0, d2 * 15)
	br:swiec(if d2 >= 0 then 0.7 * gladko(0.1, 0.4, d2) * (1 - gladko(2.0, 2.6, d2)) else 0, TONY[2])
	roj:zacznij()
	kl:zacznij()
	L.naBoisku(function() self:_naMiejscu(t) end)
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
	local kam = L.gdzieKamera()
	local A, B = self.swiatla[1], self.swiatla[2]
	if GOL and t > TE - 0.1 then
		local s = gladko(TE - 0.1, TE + 0.1, t) * (1 - gladko(ZNIKA - 0.2, ZNIKA + 0.3, t))
		local ku = ((kam - KROLOWA) * POZIOM).Unit
		A.z.WorldPosition, A.l.Brightness = KROLOWA + ku * 9 + Y * 21, 1.3 * s
		B.z.WorldPosition, B.l.Brightness = KROLOWA + ku * 14 + Y * 8, 1.2 * s
	elseif self.konP then
		local s = gladko(STAWIA - 0.1, STAWIA + 0.1, t) * (1 - gladko(ZNIKA - 0.1, ZNIKA + 0.2, t))
		local p = self.konP + Y * 4
		A.z.WorldPosition, A.l.Brightness = p + Y * 5, 1.0 * s
		B.z.WorldPosition, B.l.Brightness = p + (kam - p).Unit * 9, (if T.SG > 0 then 1.1 else 2.2) * s -- od lewej koń jest w cieniu
	else
		A.l.Brightness, B.l.Brightness = 0, 0
	end
end
function M:sila(t)
	local s = 0.26 * gladko(TUP, TUP + 0.5, t) * (1 - gladko(PCHA, PCHA + 0.4, t))
	for _, z in { { TUP, 0.40, 5 }, { STAWIA, 0.5, 5 }, { KON, 0.5, 6 }, { TE, 1, 1.5 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
