--!native
--!optimize 2
-- SONIC FRACTURE: strzał, który rozbija powietrze dźwiękiem. Wokół piłki rosną słupki korektora, kopnięcie rozbija szybę na kanciaste tafle,
-- piłka leci przez kwadratowe kręgi i ciągnie za sobą zapis dźwięku, siłuje się z obroną, a po golu wokół bramki wyrasta wielki korektor.
-- Wszystko z kostek (Mix.luau), każda chwila liczona od zera.
--   Strzal.pilka(t) → środek piłki; Strzal.obrot(t) → obrót piłki; Strzal.WSTRZASY = {{chwila, siła}} → drgania kamery
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local S = require(script.Parent.SiatkiDzwieku)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Kot = require(script.Parent.Kot)
local gladko, udzial, wyjscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.abs
local TAU, Y = 2 * pi, Vector3.yAxis
local M = {}
M.__index = M

local GOL, D = Czas.GOL, Czas.D
local U1, KON, WRACA = Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- koniec siłowania
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local RYSY = { KON + 0.03, 6.60, 8.50 } -- kiedy pękają kolejne kręgi powietrza wokół piłki
local NIES = 13.85 -- po golu dźwięk unosi piłkę z bramki i niesie ją do nóg strzelca
local RP, B0, T, F, R, PK, BRAMA, HIT = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.BRAMA, U.HIT
local IMP = BRAMA * V3(HIT.X, HIT.Y + 0.3, HIT.Z + 2.4)
local KOP = BRAMA * V3(HIT.X - 1.0, 0, 1.6) -- środek kręgu na murawie po golu
local ZIEMIA = V3(1, 0, 1)

---------------------------------------------------------------- tor piłki: 0–1 do obrony, 1–2 do siatki
local DL = ((PK - B0) * ZIEMIA).Magnitude
local C1, C2 = B0 + F * (0.28 * DL) + V3(0, 3.2, 0) + R * 2.0, PK - F * (0.30 * DL) + V3(0, 1.8, 0) + R * 1.2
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
local DLT = (PK - B0).Magnitude -- mniej więcej długość toru do obrony: miarka liczy w studach
local function kierunek(u) return (tor(min(KRES, u + 0.01)) - tor(max(0, u - 0.01))).Unit end
local LOT = { { U1 - 0.35, -0.42 }, { U1, 0 }, { 3.45, 0.37 }, { 3.90, 0.65 }, { 4.35, 0.81 }, { 4.72, 0.91 }, { KON, 1 }, { KON + 0.2, 1.08 } } -- wystrzał, potem równo z kamerą
local function gdzie(t)
	if t <= KON then return math.clamp(klucze(LOT, t, 2), 0, 1) end
	return if GOL then 1 + udzial(PCHA, TE, t) ^ 1.5 else 1
end
local N = (PK - tor(0.99)).Unit -- w tę stronę piłka napiera; liczone tylko z drogi do obrony, więc w golu i w obronie jest to samo (dogrywka zmienia wynik w środku siłowania)
local NB = N:Cross(Y).Unit
local NG = NB:Cross(N)
local function walka(t) return gladko(KON, KON + 0.40, t) * (1 - gladko(PCHA, PCHA + 0.30, t)) end
local function napor(t) return udzial(KON, PCHA, t) ^ 1.4 end
local function puls(t) return 1 + 0.85 * (math.clamp(t, KON, PCHA + 0.5) - KON) end -- który impuls dźwięku bije w obronę; rzadko, bo gra odtwarza siłowanie ponad trzy razy szybciej
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od murawy
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.35 }, { TE + 0.26, 1.75 }, { TE + 0.58, -0.05 }, { TE + 0.86, 0.18 }, { TE + 1.20, 0 } } -- ugięcie siatki
function M.pilka(t)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(1.25, 2.5, t)), B0.Z)
	elseif t <= KON then
		return tor(gdzie(t))
	elseif t <= PCHA then
		local k = gladko(KON, KON + 0.25, t) * (1 - gladko(PCHA - 0.12, PCHA, t))
		local d = (0.035 + 0.045 * napor(t)) * k
		return PK + NB * (d * sin(t * 47)) + NG * (d * sin(t * 61 + 1)) + N * (0.13 * k * sin(TAU * puls(t)))
	elseif not GOL then -- do WRACA prowadzi ją obrona, potem podskakuje u nóg strzelca
		return V3(B0.X, skoki(RP, 4.2, 26, RP, max(0, t - WRACA), 0.40), B0.Z)
	elseif t <= TE then
		return tor(gdzie(t))
	end
	local C = V3(B0.X, RP, B0.Z)
	local function wSiatce(tt) -- siatka łapie piłkę, potem opad i niskie odbicia
		local q = tt - TE
		local z = HIT.Z + RP - klucze(UGI, min(tt, TE + 0.26), 2) + 1.6 * wyjscie(udzial(0.26, 1.5, q), 2)
		return BRAMA * V3(HIT.X + 0.7 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.24), 0.42), z)
	end
	if t < NIES then return wSiatce(t) end
	if t < WRACA then
		local x = udzial(NIES, WRACA, t)
		return wSiatce(NIES):Lerp(C, x * x * (3 - 2 * x)) + Y * (1.7 * sin(pi * x))
	end
	return C + Y * (skoki(RP, 2.4, 26, RP, t - WRACA, 0.40) - RP)
end
local OBR = { { 0, 0 }, { 1.0, 0 }, { 2.7, 0.7 }, { U1, 0.9 }, { U1 + 0.25, 6 }, { KON, 28 }, { PCHA, 72 } }
for _, w in if GOL
	then { { TE, 78 }, { TE + 0.25, 80 }, { TE + 1.4, 77 }, { NIES, 24 * pi }, { WRACA + 0.1, 18 * pi }, { D, 18 * pi } }
	else { { Czas.LAP, 24 * pi }, { Czas.RZUT, 24 * pi }, { WRACA, 28 * pi }, { D, 28 * pi } }
do table.insert(OBR, w) end
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * CFrame.Angles(0.35, 0.5, 0.2) end
M.WSTRZASY = if GOL then { { U1, 0.20 }, { KON, 0.32 }, { RYSY[2], 0.12 }, { RYSY[3], 0.14 }, { PCHA, 0.24 }, { TE, 0.34 } } else { { U1, 0.20 }, { KON, 0.32 }, { RYSY[2], 0.12 }, { RYSY[3], 0.14 }, { PCHA, 0.12 } }

---------------------------------------------------------------- budowa
local OS = CFrame.lookAlong(Vector3.zero, F) -- kostki stoją równo z kierunkiem strzału
local NG_ = 12 -- krzyżyków
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	do -- piłka w barwach strzału zamiast zwykłej: rusza nią dalej init.luau
		local m = S.pilka()
		m.Name, m.Transparency, m.Parent = "Pilka", 1, sc.pilka.m.Parent or dom
		sc.pilka.m:Destroy()
		sc.pilka.m, sc.pilka.b = m, m.Size
	end
	s.roj = Mix.roj(dom, 150, S.TONY, { obr = OS })
	s.gw = Mix.roj(dom, NG_, { S.TONY[1], S.TONY[5], S.TONY[8] }, { wzor = "krzyz" })
	s.szyba = S.szyba()
	for i, k in s.szyba do
		k.b, k.m.Name, k.m.Transparency, k.m.Parent = k.m.Size, "Szklo" .. i, 1, dom
	end
	s.swiatla = {}
	for i, c in { RGB(255, 170, 236), RGB(200, 200, 255) } do
		local a = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Shadows, l.Brightness, l.Parent = c, false, 0, a
		s.swiatla[i] = { a = a, l = l }
	end
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, k in self.szyba do k.m.Transparency = 1 end
	for _, l in self.swiatla do l.l.Brightness = 0 end
end

---------------------------------------------------------------- pomocnicze
local function przodem(p, kier) -- układ kręgu: dziura wzdłuż kier, boki kwadratu równo z ziemią
	local bok = kier:Cross(Y)
	bok = if bok.Magnitude > 0.05 then bok.Unit else R
	return CFrame.fromMatrix(p, bok, kier)
end
local function odKamery(p) return (L.P(p) - L.gdzieKamera()).Magnitude end -- naprawdę, już na boisku
local function ostatnie(t, lista) -- numer ostatniej chwili, która już była, i ile od niej minęło
	local nr, e = 0, 0
	for i, x in lista do if t >= x then nr, e = i, t - x end end
	return nr, e
end
-- błyski uderzeń: { chwila, miejsce, siła, jak szybko gaśnie }
local BLYSKI = { { U1, B0 + F * 0.4, 1, 9 }, { KON, PK, 0.68, 9 }, { RYSY[2], PK, 0.42, 9 }, { RYSY[3], PK, 0.48, 9 }, { PCHA, PK, if GOL then 0.9 else 0.5, 8 }, { TE, IMP, 1, 6 } }
local function blysk(t)
	local w = 0
	for _, b in BLYSKI do
		local d = t - b[1]
		w = max(w, b[3] * (if d < 0 then gladko(-0.05, 0, d) else exp(-b[4] * d)))
	end
	return w
end
local function poGolu(t)
	local d = t - TE
	return if d < 0 then 0 else min(1, d * 20) * exp(-1.15 * d) * (1 - gladko(1.6, 2.6, d))
end
-- Barwy kręgów na zmianę: jasny fioletowy i jasny błękitny. Co trzecia kostka jest ciemniejsza.
local KREGI = { [0] = { 2, 3 }, { 5, 6 } }
-- KRĄG DŹWIĘKU: zaokrąglony kwadrat z kostek; sila 0–1 to grubość, więc krąg nie blednie, tylko cienieje i znika
function M:_krag(n, cf, wlk, sila, nr)
	if sila < 0.04 then return end
	local k = KREGI[nr % 2]
	sila *= gladko(9, 15, (L.P(cf.Position) - L.gdzieKamera()).Magnitude) -- przy samej kamerze z kręgu zostałby słup w środku ekranu
	if sila < 0.03 then return end
	Mix.pierscien(self.roj, n, cf, wlk, min(0.9, 7.4 * wlk / n * 1.04) * sila, function(_, i) return k[if i % 3 == 0 then 2 else 1] end, { kat = 5, faza = pi / n })
end
-- SERCE UDERZENIA: zwarta bryła z białych kostek, która rośnie i maleje
local SERCA = { { KON, PK - N * 0.8, 1 }, { PCHA, PK - N * 0.8, if GOL then 1 else 0.7 } }
function M:_serce(p, e, sila)
	local y = e / 0.42
	if y <= 0 or y >= 1 then return end
	self.roj:grupa(p)
	local w = sin(pi * wyjscie(y, 1.7)) ^ 0.7 * sila
	for i = 1, 14 do
		local d = Mix.kula(i, 14)
		self.roj:kostka(p + d * ((0.75 + 0.75 * wyjscie(y, 2)) * sila), (0.62 + 0.24 * los(i, 61)) * w, if i % 5 == 0 then 2 elseif i % 5 == 3 then 5 else 1)
	end
end
-- SŁUPEK KOREKTORA: od punktu p w stronę `kier` na wysokość h; na czubku jasny klocek, który opada wolniej (hc)
function M:_slupek(p, obr, h, hc, bok, ton, tonCz)
	local r = self.roj
	r:grupa(p, obr)
	local g = obr.YVector
	if h > 0.04 then r:kostka(p + g * (h / 2), V3(bok, h, bok), ton) end
	if hc > 0.04 then r:kostka(p + g * (hc + 0.30 * bok), V3(bok * 1.06, 0.42 * bok, bok * 1.06), tonCz) end
end
-- wysokość słupka 0–1: zawsze płynna, każdy ma własny rytm
local function muzyka(i, t) return abs(0.62 * sin(t * (4.3 + 1.9 * los(i, 11)) + 6 * los(i, 12)) + 0.38 * sin(t * (7.1 + 2.3 * los(i, 13)) + 6 * los(i, 14))) end

---------------------------------------------------------------- jedna chwila
local LS = 14
function M:_ladowanie(t, r, ladun) -- korektor dźwięku przed kotkiem, kręgi na murawie i okruchy wciągane do piłki
	local z = min(Kot.czas(t), 3.0) -- zegar kotka: przy kopnięciu 3,0
	if t < U1 + 0.5 then
		local gora = 1 + 0.9 * gladko(U1 - 0.12, U1 + 0.02, t) -- przy kopnięciu wszystkie słupki strzelają w górę
		local dol = 1 - gladko(U1 + 0.04, U1 + 0.42, t)
		for i = 1, LS do -- łuk przed piłką: z tyłu stoi kotek
			local x = (i - 0.5) / LS * 2 - 1
			local a = 1.95 * x
			local rosnie = gladko(0.75 + 0.7 * abs(x), 1.5 + 0.7 * abs(x), z) * dol
			local p = V3(B0.X, 0, B0.Z) + (F * cos(a) + R * sin(a)) * 3.5
			local obw = (0.55 + 0.45 * abs(x)) * (0.35 + 0.65 * ladun ^ 0.7 + 0.4 * (1 - dol)) -- na środku niżej, żeby było widać bramkę
			local h = (0.3 + 3.4 * obw * mix(0.25 + 0.75 * muzyka(i, t), 1, gora - 1)) * rosnie * min(1.5, gora)
			self:_slupek(p, CFrame.lookAlong(Vector3.zero, p - V3(B0.X, 0, B0.Z)), h, h + 0.10 * rosnie, 0.72 * rosnie, if i % 2 == 0 then 3 else 7, if i % 2 == 0 then 2 else 5)
		end
		for i = 1, 2 do -- kręgi na murawie
			local y = (z * 0.55 + i / 2) % 1
			if t < U1 then self:_krag(20, CF(r.p.X, 0.12, r.p.Z) * OS, 0.9 + 3.2 * y, 0.6 * sin(pi * y) ^ 0.7 * ladun * (1 - gladko(U1 - 0.15, U1, t)), i) end
		end
		for i = 1, 14 do -- okruchy lecą spiralą do piłki
			local a, b, c, e = los(i, 101), los(i, 102), los(i, 103), los(i, 104)
			local y = (t - 1.2 - 1.45 * a) / (0.55 + 0.2 * b)
			if y > 0 and y < 1 then
				local f, ro = c * TAU + 2.6 * y * y, (3.6 + 2.2 * e) * (1 - y ^ 1.6) + 0.7
				local q = r.p + V3(cos(f) * ro, 0.2 + abs(sin(f)) * ro * 0.7, (b - 0.5) * ro)
				self.roj:grupa(q)
				self.roj:kostka(q, 0.42 * sin(pi * y) ^ 0.7, i % 4 * 2 + 1)
			end
		end
	end
	-- krąg na murawie po uderzeniach
	local nr, d = ostatnie(t, { U1, KON, if GOL then 98 else PCHA + 0.1, TE })
	local y = d / (if nr == 4 then 1.2 else 0.8)
	if nr > 0 and y < 1 then
		local p = if nr == 1 then B0 elseif nr == 4 then KOP else PK
		self:_krag(24, CF(p.X, 0.14, p.Z) * OS, 0.6 + (if nr == 4 then 4.6 else 3.8) * wyjscie(y, 3), 0.8 * (1 - gladko(0.5, 1, y)), nr)
	end
end

function M:_szklo(t, r) -- powietrze pęka przy kopnięciu; w siłowaniu tafle rosną wokół piłki i pryskają razem z obroną
	local kam = r.kcf.Position
	local function plyta(c, kier)
		local odKam = ((c - kam) * V3(1, 0.4, 1)).Unit
		return CF(c) * CFrame.lookAlong(Vector3.zero, (kier * 0.65 + odKam * 0.35).Unit)
	end
	local kop = t < KON - 0.1
	local pcf = if kop then plyta(B0 + F * 1.2 + V3(0, 1.3, 0), F) else plyta(PK - N * 0.2, N)
	local sk = if kop then 0.80 else 0.60
	for i, k in self.szyba do
		local a, b, c = los(i, 21), los(i, 22), los(i, 23)
		local d = t - (if kop then U1 else PCHA) - 0.012 * k.sr.Magnitude * sk
		local w = 0
		if not kop and k.r < 3 then -- w siłowaniu tuż przy piłce szkła nie ma, bo by ją zasłoniło
		elseif kop then
			w = gladko(0, 0.10, d) * (1 - gladko(0.30 + 0.25 * a, 0.75 + 0.45 * b, d)) * gladko(5, 13, odKamery(pcf * (k.sr * sk)))
		else
			local t0 = RYSY[2 + i % 2] + 0.5 * a -- połowa tafli przy drugim pęknięciu, połowa przy trzecim
			w = gladko(t0, t0 + 0.22, t) * (0.90 + 0.05 * sin(TAU * puls(t) - 1.2 * k.r))
			if GOL then
				w *= 1 - gladko(0.30 + 0.30 * a, 0.75 + 0.40 * b, d)
			else -- obrona: szkło zrasta się od brzegu do środka
				local st = PCHA + 0.14 * (3 - k.r) + 0.12 * a
				w *= 1 - gladko(st, st + 0.40, t)
			end
		end
		k.m.Transparency = if w > 0.03 then 0.02 else 1
		if w > 0.03 then
			local h = 0
			if d > 0 and (kop or GOL) then h = 1 - exp(-3.2 * d) else d = 0 end
			k.m.Size = k.b * (sk * w)
			L.stan(k.m, L.W(pcf * CF(k.sr * sk * (1.04 + (0.25 + 0.45 * c) * h * (if kop then 1 else 2.2)) + V3(0, -1.2 * d * d, (c - 0.35) * 3.4 * h))
				* CFrame.Angles((a - 0.5) * 1.7 * h, (b - 0.5) * 1.9 * h, (c - 0.5) * 0.7 * h)))
		end
	end
	-- kostki szkła z każdego pęknięcia
	for i, z in { { U1, B0, 5.2, 18, F * 5, { 1, 5, 2, 6, 3 } }, { KON, PK, 3.4, 14, N * -2.5, { 1, 5, 2, 6 } }, { RYSY[2], PK, 2.6, 8, N * -2, { 5, 2 } }, { RYSY[3], PK, 2.8, 8, N * -2, { 5, 2 } },
		{ PCHA, PK, if GOL then 5 else 2.4, if GOL then 14 else 12, if GOL then N * 4 else Y, { 1, 5, 2, 6, 3 } }, { TE, T, 5.4, 16, BRAMA.ZVector * 4, { 1, 5, 2, 8, 6, 3 } } } do
		Mix.wybuch(self.roj, z[4], z[2], t - z[1], { zas = z[3], zyc = 0.95, bok = 0.50, kier = z[5], ton = z[6], ziarno = 3 * i })
	end
end

function M:_fale(t, r) -- kręgi dźwięku: w locie rodzą się na torze, w siłowaniu wpadają od tyłu w piłkę i odbijają się od obrony
	for i = 1, 4 do -- naraz widać trzy: im starszy, tym większy
		local t0 = U1 + 0.08 + 0.42 * (i - 1)
		local y = (t - t0) / 1.30
		if y > 0 and y < 1 and t < KON + 0.2 then
			local u0 = gdzie(t0)
			local kier = (kierunek(u0) * V3(1, 0.6, 1)).Unit
			self:_krag(22, przodem(tor(u0) + kierunek(u0) * wyjscie(y, 2), kier), 0.8 + 2.3 * wyjscie(y, 2), gladko(0, 0.16, y) * (1 - gladko(0.70, 1, y)) * (1 - gladko(KON - 0.05, KON + 0.2, t)), i)
		end
	end
	for _, z in SERCA do -- białe serce uderzenia
		self:_serce(z[2], t - z[1], z[3])
	end
	local wal, ph = walka(t), puls(t)
	wal *= 1 - gladko(PCHA, PCHA + 0.10, t)
	if wal > 0.02 then
		local x = ph % 1 -- naraz jeden błękitny krąg nadlatuje, a jeden fioletowy odbija się od obrony
		self:_krag(22, przodem(PK - N * mix(4.4, 0.5, x ^ 1.6), N), mix(2.8, 1.25, x ^ 1.6), gladko(0, 0.5, x) * wal, 1)
		self:_krag(22, przodem(PK - N * (0.5 + 1.1 * x), N), 1.25 + (1.5 + 0.5 * napor(t)) * wyjscie(x, 2.2), (1 - gladko(0.45, 1, x)) * wal, 0)
	end
	for i = 1, 5 do
		if GOL and t > NIES then -- po golu kręgi niosą piłkę z powrotem
			local tp = NIES + 0.10 + 0.19 * (i - 1)
			local y = (t - tp) / 0.55
			if y > 0 and y < 1 then self:_krag(16, przodem(M.pilka(tp), (M.pilka(tp + 0.01) - M.pilka(tp - 0.01)).Unit), 1.0 + 1.6 * wyjscie(y, 2.4), min(1, y * 8) * (1 - gladko(0.4, 1, y)), i) end
		elseif i <= 2 then -- koniec siłowania: gol, więc kręgi na drodze do siatki; obrona, więc dźwięk rozchodzi się i cichnie
			local t0 = PCHA + (if GOL then 0.03 + 0.16 * (i - 1) else 0.08 + 0.16 * (i - 1))
			local y = (t - t0) / (if GOL then 0.75 else 0.72)
			if y > 0 and y < 1 then
				local u0 = gdzie(t0)
				self:_krag(20, przodem(if GOL then tor(u0) else PK - N * 0.4, if GOL then kierunek(u0) else N), 1.1 + (if GOL then 2.0 else 1.6 + 0.3 * i) * wyjscie(y, 2.6), min(1, y * 12) * (1 - gladko(0.5, 1, y)), i)
			end
		end
	end
end

-- Zapis dźwięku za piłką: rząd słupków, których wysokość faluje jak na nagraniu. W siłowaniu stoi na drodze, którą piłka przyleciała.
local ILEZ = 20
function M:_zapis(t, r)
	local og = gladko(U1 + 0.02, U1 + 0.14, t) * (if GOL then 1 - gladko(TE - 0.15, TE + 0.12, t) else 1 - gladko(PCHA, PCHA + 0.40, t))
	local wraca = if GOL then gladko(NIES, NIES + 0.2, t) * (1 - gladko(WRACA - 0.15, WRACA + 0.25, t)) else 0
	if max(og, wraca) < 0.02 then return end
	local stoi = gladko(KON, KON + 0.50, t)
	local punkt, n, sila = nil, ILEZ, og
	if wraca > 0 then
		n, sila = 12, wraca
		punkt = function(x) return M.pilka(max(NIES, t - 0.05 - 0.36 * x)) end
	else
		local m = Mix.miarka(function(s) return tor(math.clamp(s / DLT, 0, KRES)) end, gdzie(t) * DLT, 15)
		local dl = min(13.5, 26 * max(0, t - U1))
		punkt = function(x) return tor(math.clamp(m(1.1 + 0.9 * stoi + dl * x) / DLT, 0, KRES)) end
	end
	local niski = 1 - 0.55 * gladko(0.75, 0.97, abs(N:Dot(r.kcf.LookVector))) -- kamera patrzy wzdłuż lotu: niższe słupki nie zasłaniają bramkarza
	local a = punkt(0)
	for i = 1, n do
		local x = (i - 0.5) / n
		local p, c = punkt(x), punkt(i / n)
		local d = (c - a)
		if d.Magnitude > 0.02 then
			local kier = (d * ZIEMIA)
			local obr = if kier.Magnitude > 0.01 then CFrame.lookAlong(Vector3.zero, -kier) else OS
			local f = abs(0.6 * sin(i * 1.25 - 13 * t) + 0.4 * sin(i * 2.3 + 8 * t))
			local obw = sila * (1 - x) ^ 0.75 * gladko(0, 0.10, x + 0.02) -- obwiednia: przy piłce pełna, na końcu cienka
			local w = (0.24 + (if wraca > 0 then 1.3 else 2.9) * f ^ 1.4 * (1 - 0.45 * stoi) * niski) * obw
			local gr = min(0.58, 0.14 + 0.9 * obw)
			self.roj:grupa(p, obr)
			self.roj:kostka(if p.Y - w / 2 < 0.05 then V3(p.X, 0.05 + w / 2, p.Z) else p, V3(gr, w, gr) * (if w < 0.05 then 0 else 1), if i <= 2 then 1 elseif i % 2 == 0 then (if x < 0.45 then 5 elseif x < 0.75 then 6 else 7) else (if x < 0.45 then 2 elseif x < 0.75 then 3 else 4))
		end
		a = c
	end
end

function M:_gol(t, r) -- po golu: wokół bramki wyrasta wielki korektor, a z siatki idą kwadratowe kręgi
	local d2 = t - TE
	if d2 > 0 and d2 < 2.5 then
		for i = 1, 14 do
			local x = (i - 0.5) / 14 * 2 - 1
			local w = gladko(0.25 + 0.25 * abs(x), 0.65 + 0.25 * abs(x), d2) * (1 - gladko(1.55 + 0.35 * (1 - abs(x)), 2.05 + 0.35 * (1 - abs(x)), d2))
			if w > 0.02 then
				local p = BRAMA * V3(HIT.X + 9.2 * x, 0, -3.8 + 2.4 * x * x)
				local h = (2.2 + 7.0 * (1 - 0.55 * x * x) * (0.35 + 0.65 * muzyka(i, t))) * w
				self:_slupek(p, BRAMA.Rotation, h, h + 0.25 * w, 0.95 * min(1, 2 * w), if i % 2 == 0 then 3 else 7, if i % 2 == 0 then 2 else 5)
			end
		end
		local kam = r.kcf.Position
		for i = 1, 2 do
			local y = (d2 - 0.34 * (i - 1)) / 1.25
			if y > 0 and y < 1 then
				self:_krag(17, przodem(IMP, ((kam - IMP) * V3(1, 0.5, 1)).Unit), 0.9 + (2.3 + 0.3 * i) * wyjscie(y, 2.6), min(1, y * 10) * (1 - gladko(0.45, 1, y)), i)
			end
		end
	end
	local gw, rot = self.gw, r.naKamere.Rotation
	local nr, d = ostatnie(t, if GOL then { U1, TE } else { U1, PCHA })
	for i = 1, NG_ do -- krzyżyki sypią się z kopnięcia i z wyniku
		local a, b, c, e = los(i, 81), los(i, 82), los(i, 83), los(i, 84)
		local gol = nr == 2 and GOL
		local y = (d - 0.08 * a) / (if gol then 1.4 + 0.8 * b else 0.8 + 0.5 * b)
		if nr > 0 and y > 0 and y < 1 then
			local f, h = c * TAU, 1 - exp(-3 * y)
			local q = if nr == 1 then B0 + F * (6 * e * h) + V3(cos(f) * 4.5 * h, (0.6 + 4.6 * a) * h - 1.2 * y * y, sin(f) * 2 * h)
				elseif gol then KOP + V3(cos(f) * (3 + 7 * e) * h, 1 + (1.5 + 7.5 * a) * h - 2.6 * y * y, sin(f) * 5 * h + 1)
				else PK + (NB * cos(f) + NG * sin(f)) * ((1.2 + 2.6 * e) * h) - N * (1.5 * h) - V3(0, 2.6 * y * y, 0)
			gw:grupa(q, rot * CFrame.Angles(0, 0, 0.5 * sin(t * 1.7 + b * 9)))
			gw:kostka(if q.Y < 0.4 then V3(q.X, 0.4, q.Z) else q, (if gol then 0.7 + 0.5 * e else 0.5 + 0.35 * e) * gladko(0, 0.14, y) * (1 - gladko(0.6, 1, y)), i % 3 + 1)
		end
	end
end

function M:_okruchy(t) -- siłowanie: spod obrony pryskają kostki
	if t < KON or t > PCHA + 0.8 then return end
	for i = 1, 10 do
		local a, b, c, e = los(i, 101), los(i, 102), los(i, 103), los(i, 104)
		local dl = 0.55 + 0.35 * b
		local x = (t - KON) / dl - a
		local nr = x // 1
		if x > 0 and KON + (nr + a) * dl < PCHA then
			local y = x - nr
			local f = los(i, 107 + nr) * TAU
			local kier = ((NB * cos(f) + NG * sin(f)) * (0.55 + 0.6 * e) - N * (0.30 + 0.5 * c)).Unit
			local q = PK + N * 0.4 + kier * (0.9 + (2.4 + 3.0 * los(i, 108 + nr)) * (1 - exp(-2.8 * y))) - V3(0, 1.6 * y * y, 0)
			self.roj:grupa(q)
			self.roj:kostka(if q.Y < 0.2 then V3(q.X, 0.2, q.Z) else q, 0.40 * min(1, y * 8) * (1 - y) ^ 0.8 * (0.7 + 0.3 * napor(t)), i % 4 * 2 + 1)
		end
	end
end

function M:ustaw(t, r)
	local ladun = gladko(0.9, 2.8, min(Kot.czas(t), 3.0)) * (1 - gladko(U1, U1 + 0.2, t))
	local d2 = t - TE
	local gol = d2 >= 0
	local br = self.sc.bramka
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.22 * min(1, d2 * 12) * exp(-2.1 * d2) * (1 - gladko(1.6, 2.4, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.85 * min(1, d2 * 14) * exp(-0.9 * d2) * (1 - gladko(1.4, 2.4, d2)) else 0, RGB(214, 150, 255))
	self.roj:zacznij()
	self.gw:zacznij()
	self:_ladowanie(t, r, ladun)
	self:_szklo(t, r)
	self:_fale(t, r)
	self:_zapis(t, r)
	self:_okruchy(t)
	self:_gol(t, r)

	-- kilka jasnych kostek krąży wokół piłki zamiast poświaty
	local wal = walka(t)
	local budzi = gladko(0.3, 1.3, t) * (1 - gladko(U1, U1 + 0.1, t))
	local leci = gladko(U1, U1 + 0.08, t) * (if GOL then 1 - gladko(TE, TE + 0.25, t) else 1 - gladko(PCHA, PCHA + 0.40, t))
	local niesie = if GOL then gladko(NIES - 0.1, NIES + 0.2, t) * (1 - gladko(WRACA - 0.1, WRACA + 0.4, t)) else 0
	Mix.aura(self.roj, 6, r.p, 1.45, 1.4 * t, 0.26, function(_, i) return if i % 2 == 0 then 1 else 5 end, max(budzi, leci * (1 - 0.4 * wal), niesie))
	self.roj:skoncz()
	self.gw:skoncz()

	local bije = wal * (0.5 + 0.5 * sin(TAU * puls(t))) -- w rytmie dźwięku
	local bl, wol2 = blysk(t), poGolu(t)
	local a, b = self.swiatla[1], self.swiatla[2]
	a.a.CFrame, a.l.Range, a.l.Brightness = L.W(CF(r.p + V3(0, 1.4, 0))), 14, 0.40 * budzi + 0.4 * ladun + 0.6 * leci + 0.25 * bije + (if gol then 0 else 1.2 * bl)
	b.a.CFrame, b.l.Range, b.l.Brightness = L.W(CF(IMP + BRAMA.ZVector * 2)), 22, 1.2 * wol2 + (if gol then 0.7 * bl else 0)
end


function M:sila(t)
	local ladun = gladko(0.9, 2.8, t) * (1 - gladko(U1, U1 + 0.2, t))
	local leci = gladko(U1, U1 + 0.08, t) * (1 - gladko(KON, KON + 0.3, t))
	return max(0.4 * ladun, 0.45 * leci, walka(t) * (0.34 + 0.10 * sin(TAU * puls(t)) + 0.12 * napor(t)), blysk(t), poGolu(t))
end
return M
