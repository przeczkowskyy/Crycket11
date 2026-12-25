--!native
--!optimize 2
-- ZWYKŁY STRZAŁ (gracz bez skilla): kostki kurzu i trawy spod łap, krótka smuga z kostek za piłką. Bez mocy, ma być po prostu przyjemny.
-- Pasuje do każdej obrony: pod piłką w siłowaniu sypie się pył, a po golu piłka wpada do siatki i wraca do kotka.
-- Przeciw zwykłemu bramkarzowi (Czas.SZYBKO) nie ma siłowania, a po golu piłka zostaje przed bramką.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local gladko, udzial, wyjscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt
local TAU, Y = 2 * pi, Vector3.yAxis
local M = {}
M.__index = M

local GOL, D, SZYBKO = Czas.GOL, Czas.D, Czas.SZYBKO
local U1, KON, WRACA = Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- koniec siłowania
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local NIES = 13.85 -- po golu piłka odbija się z bramki do kotka
local RP, B0, T, F, R, PK, BRAMA, HIT = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.BRAMA, U.HIT
local TONY = { RGB(255, 252, 244), RGB(255, 226, 184), RGB(255, 142, 112), RGB(120, 206, 84), RGB(66, 150, 70) }
local BIEL, KREM, KORAL, TRAWA, CIEMNA = 1, 2, 3, 4, 5 -- numery tonów roju

---------------------------------------------------------------- tor piłki: 0–1 do obrony, 1–2 do siatki
local DL = ((PK - B0) * V3(1, 0, 1)).Magnitude
local C1, C2 = B0 + F * (0.30 * DL) + V3(0, 2.6, 0) + R * 1.5, PK - F * (0.32 * DL) + V3(0, 1.5, 0) + R * 1.1
local C3 = PK + (PK - C2).Unit * (0.45 * (T - PK).Magnitude)
local KRES = if GOL then 2 else 1
local function tor(u)
	if u <= 1 then
		local q = 1 - u
		return B0 * (q * q * q) + C1 * (3 * q * q * u) + C2 * (3 * q * u * u) + PK * (u * u * u)
	end
	u -= 1
	return PK * ((1 - u) * (1 - u)) + C3 * (2 * u * (1 - u)) + T * (u * u)
end
local function kierunek(u) return (tor(min(KRES, u + 0.01)) - tor(max(0, u - 0.01))).Unit end
local LOT = if SZYBKO
	then { { U1 - 0.3, -0.36 }, { U1, 0 }, { 1.30, 0.33 }, { 1.70, 0.62 }, { 2.05, 0.82 }, { KON, 1 }, { KON + 0.2, 1.12 } }
	else { { U1 - 0.35, -0.40 }, { U1, 0 }, { 3.45, 0.34 }, { 3.90, 0.60 }, { 4.35, 0.78 }, { 4.72, 0.90 }, { KON, 1 }, { KON + 0.2, 1.08 } }
local function gdzie(t)
	if t <= KON then return math.clamp(klucze(LOT, t, 2), 0, 1) end
	return if GOL then 1 + udzial(PCHA, TE, t) ^ (if SZYBKO then 1 else 1.4) else 1
end
local N = kierunek(1) -- w tę stronę piłka napiera
local NB = N:Cross(Y).Unit
local NG = NB:Cross(N)
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od murawy
	for _ = 1, 5 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.0 }, { TE + 0.24, 1.30 }, { TE + 0.54, -0.05 }, { TE + 0.82, 0.14 }, { TE + 1.16, 0 } } -- ugięcie siatki
local ZWALNIA = if SZYBKO then 1.6 else 1
local function wSiatce(t) -- siatka łapie piłkę, potem opad i niskie odbicia; w krótkim pojedynku piłka wytacza się przed bramkę
	local q = t - TE
	local z = HIT.Z + RP - klucze(UGI, min(t, TE + 0.24), 2)
	local do_ = if SZYBKO then 2.6 - (HIT.Z + RP - 1.30) else 1.6
	z += do_ * wyjscie(udzial(0.24, 1.5 * ZWALNIA ^ 0.3, q), 2)
	return BRAMA * V3(HIT.X + (if SZYBKO then 0.3 else 0.7) * wyjscie(udzial(0.28, 1.7, q), 2), skoki(HIT.Y, 0, if SZYBKO then 24 else 17, RP, max(0, q - 0.22), 0.42), z)
end
function M.pilka(t)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(U1 - 0.5, U1 - 0.1, t)), B0.Z)
	elseif t <= KON then
		return tor(gdzie(t))
	elseif t <= PCHA then -- siłowanie: piłka drży na obronie i co chwilę mocniej na nią napiera
		local k = gladko(KON, KON + 0.25, t) * (1 - gladko(PCHA - 0.12, PCHA, t))
		local d = (0.03 + 0.04 * udzial(KON, PCHA, t)) * k
		return PK + NB * (d * sin(t * 43)) + NG * (d * sin(t * 57 + 1)) + N * (0.10 * k * sin(t * 11))
	elseif not GOL then -- do WRACA prowadzi ją obrona, potem podskakuje u nóg strzelca
		return V3(B0.X, skoki(RP, 4.2, 26, RP, max(0, t - WRACA), 0.40), B0.Z)
	elseif t <= TE then
		return tor(gdzie(t))
	end
	if t < NIES or SZYBKO then return wSiatce(t) end
	local C = V3(B0.X, RP, B0.Z)
	if t < WRACA then
		local x = udzial(NIES, WRACA, t)
		return wSiatce(NIES):Lerp(C, mix(x, x * x * (3 - 2 * x), 0.5)) + Y * (3.2 * sin(pi * x))
	end
	return C + Y * (skoki(RP, 3.4, 26, RP, t - WRACA, 0.40) - RP)
end
local OBR = { { 0, 0 }, { U1 - 0.1, 0 }, { U1, 0.2 }, { U1 + 0.25, 4 }, { KON, 19 } }
for _, w in if SZYBKO
	then (if GOL then { { TE, 22 }, { TE + 0.25, 23 }, { TE + 1.9, 29 } } else { { Czas.LAP + 0.1, 19.6 }, { Czas.RZUT, 6 * pi + 1.2 }, { WRACA, 10 * pi } })
	else { { PCHA, 62 } }
do table.insert(OBR, w) end
if not SZYBKO then
	for _, w in if GOL then { { TE, 66 }, { TE + 0.25, 67 }, { TE + 1.4, 64 }, { NIES, 20 * pi }, { WRACA + 0.1, 14 * pi }, { D, 14 * pi } } else { { Czas.LAP, 20 * pi }, { Czas.RZUT, 20 * pi }, { WRACA, 24 * pi }, { D, 24 * pi } } do table.insert(OBR, w) end
end
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * CFrame.Angles(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.12 }, { KON, if SZYBKO then 0.10 else 0.18 } }
if GOL then table.insert(M.WSTRZASY, { TE, 0.20 }) end

---------------------------------------------------------------- kurz i trawa: kostki, które rosną, zwalniają i kurczą się do zera
local PYL = {} -- { chwila, miejsce, prędkość, wielkość, życie, barwa, opór }
do
	local ziarno = 0
	local function pyl(ile, t0, p, kier, rozrzut, w, zyje, trawa)
		for i = 1, ile do
			ziarno += 1
			local a, b, c = los(ziarno, 1.3), los(ziarno, 2.7), los(ziarno, 4.1)
			local f = a * TAU
			table.insert(PYL, { t0 + 0.05 * b, p + V3(cos(f), 0.2 * c, sin(f)) * (0.25 * w), kier + V3(cos(f) * rozrzut, (0.35 + 0.65 * b) * rozrzut, sin(f) * rozrzut), w * (0.65 + 0.6 * c), zyje * (0.75 + 0.5 * b), if trawa and i % 2 == 0 then (if i % 4 == 0 then TRAWA else CIEMNA) elseif c > 0.5 then KREM else BIEL })
		end
	end
	local K = require(script.Parent.Kot).SKALA
	local wsp = if SZYBKO then 0.967 else 1
	local function krok(klucz, x, z) pyl(3, U1 - (3.0 - klucz) * wsp, U.O + F * x + R * (0.3 * K * z) + V3(0, 0.12, 0), F * -1.8, 1.3, 0.42, 0.50) end
	krok(2.42, if SZYBKO then -3.05 else -3.62, 1)
	krok(2.74, -2.5, -1)
	pyl(14, U1, V3(B0.X, 0.18, B0.Z), F * -2.6, 6.4, 0.72, 0.85, true) -- kopnięcie: kurz i trawa zostają tam, gdzie leżała piłka
	pyl(3, U1 + 0.02, V3(B0.X, 0.4, B0.Z) + F * 0.6, F * 7, 1.6, 0.44, 0.50)
	pyl(if SZYBKO then 5 else 7, KON, PK - N * 0.6, N * -3, 4.2, 0.46, 0.50)
	if GOL then pyl(6, TE + (if SZYBKO then 0.72 else 0.86), BRAMA * V3(HIT.X + 0.8, 0.15, -0.2), Vector3.zero, 2.6, 0.46, 0.55, true) end -- piłka uderza o murawę w bramce
end
local ILE_SIL = if SZYBKO then 0 else 9 -- pył w siłowaniu: każda kostka wraca w kółko
local function pylek(i, t) -- → miejsce, wielkość, barwa
	if i <= #PYL then
		local x = PYL[i]
		local d = t - x[1]
		if d <= 0 or d >= x[5] then return nil end
		local s = d / x[5]
		local h = (1 - exp(-5 * d)) / 5 -- szybko wyhamowuje
		return x[2] + x[3] * h + Y * (0.35 * d), x[4] * gladko(-0.05, 0.22, s) * (1 - gladko(0.35, 1, s)), x[6]
	end
	i -= #PYL
	local okres = 0.62 + 0.14 * los(i, 6.1)
	local fz = (t - KON - 0.15) / okres + i / ILE_SIL
	local obieg, s = math.floor(fz), fz % 1
	local pocz = t - s * okres
	if pocz < KON + 0.1 or pocz > PCHA - 0.1 then return nil end
	local f = (los(i, obieg + 0.5) + i / ILE_SIL) * TAU
	local v = (NB * cos(f) + NG * sin(f)) * (2.6 + 1.6 * los(i, obieg + 2.5)) - N * 2.4
	local d = s * okres
	return PK + (NB * cos(f) + NG * sin(f)) * 0.75 + v * ((1 - exp(-3 * d)) / 3) + Y * (0.5 * d), 0.34 * gladko(0, 0.2, s) * (1 - gladko(0.35, 1, s)), if i % 3 == 0 then KORAL elseif i % 3 == 1 then KREM else BIEL
end

---------------------------------------------------------------- budowa
local ILE_SMUGI, DL2 = 13, max(0.1, (T - PK).Magnitude)
local function torD(d) return tor(if d <= DL then max(0, d) / DL else min(KRES, 1 + (d - DL) / DL2)) end -- ten sam tor mierzony w studach
function M.nowy(dom, sc)
	return setmetatable({ sc = sc, roj = Mix.roj(dom, #PYL + ILE_SIL + ILE_SMUGI + 42, TONY, { obr = CFrame.lookAlong(Vector3.zero, F) }) }, M)
end
function M:schowaj() self.roj:schowaj() end

---------------------------------------------------------------- jedna chwila
local KREGI = { { U1, B0 + F * 0.4, kierunek(0.02), 1.9, 10 }, { KON, PK - N * 0.7, N, 1.9, 12 } } -- chwila, środek, oś, promień, kostek
if GOL then table.insert(KREGI, { TE, T, BRAMA.ZVector, 2.1, 12 }) end
function M:ustaw(t, r)
	local roj = self.roj
	roj:zacznij()
	for i = 1, #PYL + ILE_SIL do
		local p, w, ton = pylek(i, t)
		if p and w > 0.03 then
			roj:grupa(p)
			roj:kostka(V3(p.X, max(p.Y, 0.5 * w), p.Z), w, ton)
		end
	end
	-- smuga: krótki rząd kostek za piłką; przy obronie chowa się w piłkę
	local lot = gladko(U1 + 0.02, U1 + 0.16, t) * (1 - gladko(KON - 0.02, KON + 0.22, t))
	local lot2 = if GOL then gladko(PCHA, PCHA + 0.08, t) * (1 - gladko(TE + 0.02, TE + 0.26, t)) else 0
	local kr = if SZYBKO and GOL then gladko(U1 + 0.02, U1 + 0.16, t) * (1 - gladko(TE + 0.02, TE + 0.26, t)) else max(lot, lot2)
	if kr > 0.02 then
		local u = gdzie(min(t, TE))
		local glowa, od = if u <= 1 then u * DL else DL + (u - 1) * DL2, if lot2 > lot and not SZYBKO then DL else 0
		local dl = 5.6 * kr
		local m = Mix.miarka(torD, glowa, dl + 1)
		Mix.wstega(roj, ILE_SMUGI, function(x) return torD(m(0.5 + dl * x)) end, function(x)
			return kr * mix(0.86, 0.16, x) * gladko(od - 0.2, od + 0.8, m(0.5 + dl * x))
		end, function(x, i) return if x < 0.30 then BIEL elseif x > 0.68 or i % 3 == 0 then KORAL else KREM end)
	end
	-- kopnięcie, uderzenie w obronę, siatka: pierścień z kostek, który rośnie i maleje
	for _, a in KREGI do
		local x = (t - a[1]) / 0.42
		if x > 0 and x < 1 then
			local b = a[3]:Cross(Y).Unit
			Mix.pierscien(roj, a[5], CFrame.fromMatrix(a[2] + a[3] * (0.8 * x), b, a[3]), 0.9 + a[4] * wyjscie(x, 3), 0.42 * gladko(0, 0.12, x) * (1 - gladko(0.35, 1, x)), function(_, i) return if i % 2 == 0 then BIEL else KREM end, { kat = 4 })
		end
	end
	roj:skoncz()
	do -- siatka
		local ug, fala, faza = 0, 0, 0
		if t > TE then ug, fala, faza = klucze(UGI, t, 2), 0.16 * gladko(TE, TE + 0.1, t) * exp(-3 * (t - TE)), 14 * (t - TE) end
		self.sc.bramka:ustaw(HIT, ug, fala, faza)
		self.sc.bramka:swiec(0, TONY[KREM])
	end
end
function M:sila(t)
	local function blysk(d) return if d < 0 then 0 else exp(-d * 7) end
	return max(0.25 * blysk(t - U1), 0.25 * blysk(t - KON), 0.35 * blysk(t - TE))
end
return M
