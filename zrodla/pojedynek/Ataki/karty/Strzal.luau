--!native
--!optimize 2
-- STRZAŁ „JOKER'S TRICK”: kotek w czapce błazna podrzuca talię wielkich kart; karty wirują wokół niego w spirali, a na znak łapy lecą jedna za drugą i układają
-- w powietrzu krętą drogę do bramki. Piłka sunie po niej z rozpędem: karty przed nią stoją jak domino i kładą się tuż przed piłką, a za nią wyskakują w salto.
-- W siłowaniu ostatnie karty kręcą się wokół piłki jak wachlarz, a zza bramki zerka ogromna karta. Gol: odwraca się, śmieje się z niej koci joker i rozpada się
-- w fontannę kart. Obrona: karty opadają jak liście, joker jest smutny i karta przewraca się na plecy.
-- Te same karty przechodzą przez wszystkie fazy: talia → spirala → droga → wachlarz. Płytki: Talia.luau, kostki: Mix.luau. Umowa: KONTRAKT.md.
-- Wszystko oprócz toru piłki liczy się już na boisku (L.P), dlatego rysuje się w L.naBoisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Talia = require(script.Parent.Talia)
local Kot = require(script.Parent.Kot)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- konfetti: 1 krem, 2 błękit, 3 niebieski, 4 róż, 5 czerwień, 6 złoto
local TONY = { RGB(255, 246, 232), RGB(140, 206, 255), RGB(60, 130, 246), RGB(255, 140, 164), RGB(238, 60, 92), RGB(255, 200, 60) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RZUT_TALII = 0.60 -- karty wylatują z łap
local ZNAK = 2.02 -- „tędy!”: karty ruszają na drogę
local ROSNIE = PCHA - 0.52 -- zza bramki wyrasta ogromna karta, na razie plecami
local ODWROT = PCHA - 0.02 -- i odwraca się razem z wynikiem
local FONT = 12.16 -- (gol) rozpada się w fontannę
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local RODZAJE = { "lapka", "ryba", "lapka", "ryba", "blazen" }
local function rodzaj(i) return RODZAJE[(i - 1) % 5 + 1] end
local N = 17 -- karty w spirali i na drodze
local WACH = 12 -- tyle ostatnich przechodzi w wachlarz

---------------------------------------------------------------- droga z kart i tor piłki; x = część drogi w scenie
local LUK = 4.6 -- pierwszy zakręt idzie w stronę kamery
local function droga(x)
	local obw = sin(pi * x) ^ 0.7
	local p = B0:Lerp(PK, x)
	return p + R * (LUK * sin(TAU * x) * obw * (if x < 0.5 then 1 else 0.4)) + Y * (2.7 * obw * (0.62 - 0.5 * cos(TAU * 1.5 * x)))
end
local ILE = 80
local dl, L0 = {}, 1 -- dl[i]: długość drogi na boisku do x = i / ILE; L0: cała
local czasKarty = {} -- kiedy piłka mija kartę i
local function przelicz(naPole)
	local bylo = naPole(droga(0))
	dl[0] = 0
	for i = 1, ILE do
		local p = naPole(droga(i / ILE))
		dl[i] = dl[i - 1] + (p - bylo).Magnitude
		bylo = p
	end
	L0 = dl[ILE]
end
local function gdzie(s) -- długość na boisku → x
	s = math.clamp(s, 0, L0)
	local a, b = 0, ILE
	while b - a > 1 do
		local c = (a + b) // 2
		if dl[c] <= s then a = c else b = c end
	end
	return (a + (s - dl[a]) / max(1e-6, dl[b] - dl[a])) / ILE
end
local function rozped(q) return 0.50 * q + 0.50 * q * q end -- część drogi po części czasu: ślizg, który ciągle przyspiesza
local function sKarty(i) return L0 * (i - 0.42) / (N + 0.35) end -- środek i-tej karty, mierzony po drodze
local function gotowe()
	for i = 1, N do
		local f = sKarty(i) / L0
		czasKarty[i] = U1 + (KON - U1) * (sqrt(0.25 + 2 * f) - 0.5)
	end
end
przelicz(function(p) return p end)
gotowe()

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
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.28, 2.10 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.75, 14.82 -- (gol) piłka wraca na karcie jak na latającym dywanie
local function zryw(t) -- 0–1: strzał dopycha mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.30, s, t) * (1 - gladko(s + 0.05, s + 0.45, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)), B0.Z)
	elseif t <= KON then
		return droga(gdzie(L0 * rozped(udzial(U1, KON, t))))
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		x = x * x * (3 - 2 * x)
		return wSiatce(NIES0):Lerp(C + Y * 0.25, x) + Y * (3.4 * sin(pi * x) + 0.5 * sin(pi * x) * sin(TAU * 2 * x)) + R * (2.6 * sin(TAU * x))
	end
	return C + Y * skoki(0.25, 2.2, 22, 0, t - NIES1, 0.36)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0.6 }, { 3.6, 5 }, { 4.1, 11 }, { 4.5, 18 }, { KON, 29 }, { PCHA, 30 }, { TE, 38 }, { TE + 0.25, 40 }, { TE + 1.4, 41 }, { TE + 2.3, 14 * pi }, { NIES0, 14 * pi }, { WRACA, 14 * pi }, { D, 14 * pi } }
	else { { 0, 0 }, { U1, 0.6 }, { 3.6, 5 }, { 4.1, 11 }, { 4.5, 18 }, { KON, 29 }, { PCHA, 29.4 }, { Czas.LAP, 33 }, { Czas.RZUT, 33 }, { WRACA, 40 }, { 15.7, 14 * pi }, { D, 14 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { RZUT_TALII, 0.08 }, { U1, 0.16 }, { KON, 0.55 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.55 }, { TE + 0.03, 0.35 }, { FONT, 0.30 } } else { { PCHA, 0.22 }, { 12.74, 0.26 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): z boku i z góry drogi, żeby było widać domino przed piłką i za nią
local G0, KIER, WIDOK, KAT_W = nil, nil, -BZ, 0
local KONC = if GOL then TE else PCHA
function M.miejsce(G, kier)
	G0, KIER = G, kier
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
	KAT_W = math.asin(math.clamp(KIER:Cross(WIDOK).Y, -1, 1))
	Kot.STRONA = if KAT_W < 0 then -1 else 1 -- kotek kopie zawsze bokiem do kamery, więc nie zasłania piłki
	LUK = 4.6 * Kot.STRONA
	local obr = CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse()
	L.przeloz({ A = CF(G) * obr * CF(-U.O), B = B0, F = F, D = (PK - B0):Dot(F) })
	przelicz(L.P)
	gotowe()
	L.przeloz(nil)
end
function M.ujecie(t, cf, pil, pol)
	if t > PCHA - 0.6 then -- dalej i wyżej: ogromna karta stoi za bramką
		local x = gladko(PCHA - 0.55, PCHA + 0.10, t) * (1 - gladko(13.0, 14.2, t))
		local tyl = -(cf.LookVector * POZIOM).Unit
		return CFrame.lookAt(cf.Position + tyl * (9.0 * x) + Y * (0.2 * x), cf.Position + cf.LookVector * 18 + Y * (4.4 * x))
	end
	local w = gladko(2.66, 3.18, t) * (1 - gladko(4.55, 5.02, t))
	if w < 1e-3 or not G0 then return cf end
	-- przy kopnięciu kamera stoi z boku kotka, w locie przechodzi na stronę, z której widać bramkę
	local v = CFrame.Angles(0, mix(if KAT_W < 0 then -1.05 else 0.80, KAT_W, gladko(U1 + 0.1, 4.4, t)), 0) * KIER
	local pr = V3(-v.Z, 0, v.X)
	local odl = 19.5
	local gdzie_ = (-0.20 - 0.16 * math.clamp(KIER:Dot(pr) * 3, -1, 1)) * gladko(2.8, 3.4, t) -- piłka w lewej części kadru, bo z prawej stoi plansza bramkarza
	local cel = pil * POZIOM + Y * (2.6 + 0.35 * pil.Y) - pr * (gdzie_ * pol * odl)
	local skad = cel - v * odl + Y * 5.4
	return CFrame.lookAt(cf.Position:Lerp(skad, w), (cf.Position + cf.LookVector * odl):Lerp(cel, w))
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.ka = Talia.nowy(dom, if GOL then "wesoly" else "smutny")
	s.roj = Mix.roj(dom, 84, TONY, { obr = CFrame.lookAlong(ZERO, F) })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 226, 170), 22, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.ka:schowaj()
	self.roj:schowaj()
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- kształty (punkty na boisku)
local LEZY = CFrame.fromMatrix(ZERO, Vector3.xAxis, V3(0, 0, -1), Y) -- karta na ziemi: przodem w górę, długością w −Z
local function lezy(p, wzdluz, gora) -- płasko na drodze: długość karty wzdłuż drogi, przodem w górę
	local x = wzdluz:Cross(gora or Y).Unit
	return CFrame.fromMatrix(p, x, wzdluz, x:Cross(wzdluz))
end
local function stoi(p, n) -- pionowo, przodem w stronę n
	n = (n * POZIOM).Unit
	return CFrame.fromMatrix(p, Y:Cross(n), Y)
end
-- KONFETTI: kostki tryskają z punktu i opadają
function M:_konfetti(p, e, n, zas, bok, zyc, ziarno, kier)
	Mix.wybuch(self.roj, n, p, e, { zas = zas, bok = bok, zyc = zyc, ziarno = ziarno, spad = 9, kier = kier, ton = { 3, 4, 6, 2, 5, 1 } })
end

---------------------------------------------------------------- karta i w kolejnych fazach
function M:_wTalii(i, t) -- kotek trzyma karty nad głową jak wachlarz, który się rozkłada
	local otw = sprezyscie(udzial(0.14, 0.40, t))
	return CF(self.lapy + Y * 1.0) * self.stoiDoKam * KAT(0, 0, rad((i - (N + 1) / 2) * -9.5 * otw)) * CF(0, 1.75, 0.075 * (i - N / 2) - 0.3)
end
function M:_wSpirali(i, t)
	local x = (i - 0.5) / N
	local a = x * TAU * 2.0 + 0.9 * (t - 0.6) + 1.5 * gladko(1.5, 2.4, t) + 2.6
	local r = 4.7 + 0.35 * sin(3 * t + i)
	local d = self.prawo * cos(a) + self.ku * (sin(a) * (if sin(a) > 0 then 0.55 else 1.2)) -- ku: poziomo do kamery; z tej strony krąg jest spłaszczony, żeby karty nie wchodziły w obiektyw
	-- dwa piętra: dolne nisko przy ziemi, górne nad głową; przy kamerze dolne schodzi, a górne unosi się, więc kotka cały czas widać
	local h = mix(1.5, 7.2, gladko(0.30, 0.66, x)) + sin(a) * (if x < 0.48 then -0.75 else 0.9) + 0.25 * sin(2.3 * t + 1.7 * i)
	local p = self.C + d * r + Y * max(0.9, h)
	local srod = -d
	return stoi(p, srod + self.ku * 0.35) * KAT(rad(10 * sin(2 * t + i)), rad(24 * sin(1.6 * t + 2 * i)), rad(14 * sin(1.9 * t + i) + (if i % 2 == 0 then 12 else -12)))
end
function M:_naDrodze(i, t) -- stoi jak domino, kładzie się przed piłką, po niej wyskakuje
	local k = self.pole[i]
	local e = t - k.t
	local pada = udzial(-0.42, -0.13, e)
	local kat = 74 * (1 - pada * pada)
	if e > -0.13 and e < 0.05 then kat = 7 * sin(pi * udzial(-0.13, 0.05, e)) end -- odbija się od powietrza
	local faluje = 0.22 * sin(2.6 * t - 0.7 * i) * (1 - pada)
	local ugina = 0.34 * exp(-(e / 0.09) ^ 2)
	local cf = lezy(k.p + Y * (faluje - ugina), k.w, Y)
	return cf * CF(0, -k.dl / 2, 0) * KAT(rad(kat), 0, 0) * CF(0, k.dl / 2, 0)
end
function M:_wWachlarzu(k, t, zb) -- k = 1…WACH: łopatki wokół piłki; zb 0–1 zaciskają się na niej
	local z = self.z
	local a = k / WACH * TAU + 1.5 * (t - KON) + 0.9 * z + 5 * zb
	local d = self.prawo * cos(a) + self.gora * sin(a)
	local r = mix(2.75 + 0.75 * z, 0.9, zb) + (if k % 2 == 0 then 0.22 else 0)
	local p = self.p + d * r - self.wGlab * (0.3 + 0.12 * (k % 2))
	local bok = d:Cross(-self.wGlab)
	local cf = CFrame.fromMatrix(p, bok, d) -- przodem do kamery, długością od piłki
	return cf * KAT(0, rad(30 + 34 * z), 0)
end

function M:_karty(t)
	local W = self.W
	for i = 1, N do
		local k = self.pole[i]
		local t1, t2 = RZUT_TALII + 0.012 * i, ZNAK + 0.045 * i
		local nr = i - (N - WACH) -- ostatnie karty przejdą w wachlarz
		local t3 = k.t + 0.07
		local cf, w
		local kryje = 0
		if t < t1 + 0.60 then
			w = 1.7 * sprezyscie(udzial(0.08, 0.26, t))
			cf = self:_wTalii(i, t)
			local x = udzial(t1, t1 + 0.60, t)
			if x > 0 then -- wyrzut: w górę ponad głowę i na swoje miejsce, z obrotami
				local s = self:_wSpirali(i, t)
				local y = wyjscie(x, 2.4)
				local salto = (1 - y) * (if i % 2 == 0 then 1 else -1) * TAU * 1.5
				cf = CF(cf.Position:Lerp(s.Position, y) + Y * (3.6 * sin(pi * y) * (1 - x))) * cf.Rotation:Lerp(s.Rotation, y) * KAT(salto, 0, 0)
				w = mix(w, 1.75, y)
			end
		elseif t < t2 + 0.55 then
			cf, w = self:_wSpirali(i, t), 1.75
			local x = udzial(t2, t2 + 0.55, t)
			if x > 0 then
				local s = self:_naDrodze(i, t)
				local y = x * x * (3 - 2 * x)
				cf = CF(cf.Position:Lerp(s.Position, y) + Y * (2.4 * sin(pi * y))) * cf.Rotation:Lerp(s.Rotation, y) * KAT((1 - y) * -TAU, 0, 0)
				w = mix(1.75, W, y)
			end
		elseif t < t3 then
			cf, w = self:_naDrodze(i, t), W
		else
			local e = t - t3
			local s = self:_naDrodze(i, t3)
			local gora = CF(s.Position + Y * (1.7 * wyjscie(udzial(0, 0.34, e), 2)) + self.bokD * ((if i % 2 == 0 then 3.1 else -3.1) * wyjscie(udzial(0, 0.5, e), 2)) + k.w * (1.5 * e)) * s.Rotation * KAT(-rad(500) * wyjscie(udzial(0, 0.75, e), 2), 0, rad(if i % 2 == 0 then -40 else 40) * udzial(0, 0.4, e)) -- salto na bok: nie zasłania piłki
			if nr >= 1 then
				if t > PCHA then continue end
				local start, trwa = max(t3 + 0.10, 4.62 + 0.03 * nr), 0.50
				local x = udzial(start, start + trwa, t)
				local y = x * x * (3 - 2 * x)
				local zb = if GOL then gladko(PCHA - 0.42, PCHA - 0.08, t) else 0
				local nisko = gladko(0.1, 0.55, e) -- trzyma się nisko, pod linią wzroku
				local goni = L.P(droga(gdzie(self.sB - 2.6 - 0.5 * (WACH - nr)))) + self.bokD * (if i % 2 == 0 then 2.6 else -2.6) -- leci za piłką jak ogon komety
				gora = CF(gora.Position:Lerp(V3(goni.X, max(1.3, 0.6 * goni.Y + 0.4 * sin(5 * t + i)), goni.Z), nisko)) * gora.Rotation
				cf, w = gora, W * (1 - 0.35 * nisko)
				if y > 0 then
					local q = self:_wWachlarzu(nr, t, zb)
					cf = CF(gora.Position:Lerp(q.Position, y) + self.odKam * (1.8 * sin(pi * y))) * gora.Rotation:Lerp(q.Rotation, y)
					w = mix(w, 1.75 - 0.6 * zb, y)
				elseif t > KON then
					cf = gora
				end
				if cf.Position.Y < 1.15 then cf += Y * (1.15 - cf.Position.Y) end
			else -- pierwsze karty robią salto i opadają na murawę
				if e > 1.7 then continue end
				local x = udzial(0.30, 0.95, e)
				local na = V3(s.Position.X, 0.07 + 0.01 * i, s.Position.Z) + k.w * 2.4 + self.obr * R * (if i % 2 == 0 then 2.2 else -2.2)
				cf = gora:Lerp(CF(na) * CFrame.lookAlong(ZERO, F) * LEZY * KAT(0, 0, i), x * x)
				w = W * (1 - gladko(1.2, 1.7, e))
			end
		end
		self.ka:daj(rodzaj(i), cf, w)
	end
end

---------------------------------------------------------------- 1. PRZYGOTOWANIE i 2. LOT: konfetti i smugi
function M:_dodatki(t)
	self:_konfetti(self.lapy + Y * 1.2, t - RZUT_TALII, 20, 5.0, 0.36, 0.9, 1, Y * 3)
	if t > 1.0 and t < 2.7 then -- iskierki krążą razem ze spiralą
		local w = gladko(1.0, 1.4, t) * (1 - gladko(2.2, 2.7, t))
		self.roj:grupa(self.C)
		for i = 1, 16 do
			local x = (i / 16 + 0.35 * t) % 1
			local a = x * TAU * 2 + 0.9 * t + i
			self.roj:kostka(self.C + (self.prawo * cos(a) + self.ku * sin(a)) * (3.9 - 0.8 * x) + Y * (0.4 + 8.2 * x), 0.32 * w * min(1, 6 * x) * (1 - x ^ 3), 1 + i % 6)
		end
	end
	if t > U1 and t < KON + 0.35 then -- dwie wstążki z kostek skręcają się za piłką: błękit i róż
		local zyje = 1 - gladko(KON, KON + 0.35, t)
		self.roj:grupa(self.p)
		for j = 1, 15 do
			local q = self.slad[j]
			if q then
				for k = 0, 1 do
					local a = 14 * (t - 0.022 * j) + k * pi
					self.roj:kostka(q + (self.bokL * cos(a) + Y * sin(a)) * (0.95 + 0.03 * j), 0.40 * (1 - j / 17) * zyje, if k == 0 then (if j % 3 == 0 then 2 else 3) else (if j % 3 == 0 then 6 else 5))
				end
			end
		end
	end
	self:_konfetti(self.B0 + Y * 0.2, t - U1, 12, 3.2, 0.34, 0.6, 5)
end

---------------------------------------------------------------- 3. SIŁOWANIE
function M:_silowanie(t)
	if t < KON or t > PCHA then return end
	local p = self.p
	self:_konfetti(p, t - KON, 22, 6.0, 0.55, 0.75, 9)
	for i, s in PCHNIECIA do self:_konfetti(p, t - s, 14, 5.0, 0.42, 0.6, 20 + i) end
	-- z daleka nadlatują kolejne karty i znikają w piłce
	local w = gladko(KON + 0.5, KON + 0.9, t) * (1 - (if GOL then gladko(PCHA - 0.4, PCHA - 0.2, t) else gladko(PCHA - 0.1, PCHA, t)))
	if w > 0.03 then
		for i = 1, 5 do
			local x = (0.75 * t + i / 5) % 1
			local a = i * 1.9
			local q = p + self.odStrzelca * mix(11, 0.9, x) + (self.prawo * cos(a) + Y * (0.5 + 0.6 * sin(a))) * (2.6 * (1 - x) ^ 1.4)
			if q.Y > 0.8 then self.ka:daj(rodzaj(i), CFrame.fromMatrix(q, self.prawo, self.gora) * KAT(0, x * TAU * 2 + i, rad(20 * i)), 1.25 * w * min(1, 5 * x) * (1 - gladko(0.80, 1, x))) end
		end
	end
	self.roj:grupa(p)
	for i = 1, 10 do -- drobne kostki wciąga środek wachlarza
		local x = (1.1 * t + i / 10) % 1
		local a = i * 2.4 + 2.5 * x
		self.roj:kostka(p + (self.prawo * cos(a) + self.gora * sin(a)) * mix(5.4, 1.2, x) - self.wGlab * 0.8, 0.34 * min(1, 5 * x) * (1 - gladko(0.8, 1, x)), 1 + i % 6)
	end
end

---------------------------------------------------------------- 4. OGROMNA KARTA za bramką
local WIELKA = 12.4 -- szerokość; wysokość ok. 15 studów
local WYS = WIELKA * Talia.DUZA
local NAD, BOKIEM = 5.3, 5.2 -- wisi tak wysoko, żeby mina jokera była nad poprzeczką, i trochę w prawo na ekranie, bo z lewej jest napis
local function podstawa() -- za bramką, w linii wzroku kamery
	return BRAMA * V3(0.3, 0, -1.6) + WIDOK * 8.6 + V3(-WIDOK.Z, 0, WIDOK.X) * BOKIEM
end
function M:_ogromna(t)
	local kon = if GOL then FONT else 13.3
	if t > kon then return end
	-- w siłowaniu zerka zza bramki przy każdym pchnięciu
	local h = 0
	for i, s in PCHNIECIA do h = max(h, (0.50 + 0.03 * i) * gladko(s - 0.42, s - 0.05, t) * (1 - gladko(s + 0.22, s + 0.62, t))) end
	h = max(h, sprezyscie(udzial(ROSNIE, ROSNIE + 0.42, t)))
	if h < 0.02 then return end
	local obr = pi * (1 - sprezyscie(udzial(ODWROT, ODWROT + 0.34, t)))
	local dol = podstawa()
	local przodem = (self.kam - dol) * POZIOM
	local cf = stoi(dol, przodem:Lerp(BZ * przodem.Magnitude, 0.35))
	local zyje = max(0, t - ODWROT - 0.3)
	if GOL then
		local podsk = 0.9 * math.abs(sin(zyje * 9)) * gladko(0, 0.1, zyje) -- trzęsie się ze śmiechu
		local nap = gladko(FONT - 0.16, FONT, t) -- nabiera powietrza, zanim się rozpadnie
		cf *= CF(0, (WYS + NAD) * h - WYS * 0.5 + podsk * 0.5, 0) * KAT(0, obr, rad(4 * sin(zyje * 9)))
		self.ka:daj("ogromna", cf, WIELKA * (1 + 0.07 * nap))
		self.ka:daj("joker", cf, WIELKA * (1 + 0.07 * nap))
		self.wielka = cf
	else
		local pada = udzial(12.28, 12.74, t) -- przewraca się na plecy
		local smutek = gladko(0.1, 0.7, zyje)
		cf *= KAT(-rad(86) * pada ^ 2.2, 0, 0) * CF(0, (WYS + NAD * (1 - 0.8 * gladko(0.5, 1.2, zyje))) * h - WYS * 0.5, 0.2) * KAT(rad(5 * smutek), obr, rad(3 * sin(zyje * 2.2))) -- z żalu osiada na murawie
		for _, n in { "ogromna", "joker" } do self.ka:daj(n, cf, WIELKA * (1 - gladko(12.95, 13.3, t))) end
		self:_konfetti(dol + Y * 0.6 - przodem.Unit * 7, t - 12.74, 16, 7, 0.6, 0.7, 40)
	end
end

---------------------------------------------------------------- 5. GOL: wachlarz strzela na boki, potem fontanna z ogromnej karty
function M:_opada(i, p0, v, e, ziarno, w, kon, g) -- karta leci łukiem, koziołkuje, ślizga się i kładzie na murawie
	local lad = (v.Y + sqrt(v.Y * v.Y + 2 * g * max(0.1, p0.Y - 0.1))) / g
	local x = min(e, lad)
	local p = p0 + v * x - Y * (0.5 * g * x * x)
	local po = max(0, e - lad)
	p += v * POZIOM * (0.12 * wyjscie(udzial(0, 0.35, po), 3))
	local spin = (2.5 + 3.5 * los(i, ziarno)) * (if i % 2 == 0 then 1 else -1)
	local plasko = CFrame.Angles(0, TAU * los(i, ziarno + 4), 0) * LEZY
	local siada = gladko(lad - 0.45, lad, e)
	local leci = CFrame.fromMatrix(ZERO, self.prawo, self.gora) * KAT(rad(38 * sin(4.2 * x + i)), rad(52 * sin(3.4 * x + 2 * i)), spin * x + i) -- w locie znakiem do kamery, kołysze się
	local r = leci:Lerp(plasko, siada)
	p = V3(p.X, max(p.Y, 0.08 + 0.012 * i + 0.4 * w * (1 - siada)), p.Z)
	self.ka:daj(rodzaj(i), CF(p) * r, w * (1 - gladko(kon - 0.3, kon + 0.2 * los(i, ziarno + 5), self.t)))
end
function M:_gol(t)
	local e = t - PCHA
	if e < 0 or t > 14.9 then return end
	local c = self.PK
	self:_konfetti(c, e, 26, 9, 0.62, 1.0, 11)
	for k = 1, WACH do -- wachlarz rozlatuje się na boki, piłka idzie środkiem
		local a = k / WACH * TAU
		local d = self.prawo * cos(a) + self.gora * sin(a)
		local v = d * (11 + 5 * los(k, 1)) + Y * (5 + 4 * los(k, 2)) - self.wGlab * (4 * los(k, 3))
		if t < FONT + 0.45 then self:_opada(k + N - WACH, c + d * 0.9, v, e, 3, 1.55, FONT + 0.15, 17) end
	end
	local f = t - FONT
	if f > 0 and self.wielka then -- 5 × 4 karty składają się dokładnie na ogromną kartę, z której powstały
		for i = 1, 20 do
			local a, b = ((i - 1) % 5 - 2) / 5, ((i - 1) // 5 - 1.5) / 4
			local p0 = self.wielka * V3(a * WIELKA, b * WYS, 0.3)
			local ku = (self.kam - p0) * POZIOM
			local v = self.prawo * (a * 34 + 3 * (los(i, 6) - 0.5)) + Y * (6 + 9 * (b + 0.5) + 4 * los(i, 7)) + ku.Unit * (3 + 8 * los(i, 8))
			local x = udzial(0, 0.16, f)
			self:_opada(i, p0, v, f, 8, mix(2.75, 2.3, x), 14.5, 13)
		end
		local srod = self.wielka.Position
		self:_konfetti(srod, f, 30, 11, 0.75, 1.1, 30, Y * 4)
	end
end
function M:_dywan(t) -- piłka wraca na karcie
	if t < NIES0 - 0.25 or t > WRACA + 0.4 then return end
	local w = 1.9 * sprezyscie(udzial(NIES0 - 0.25, NIES0, t)) * (1 - gladko(NIES1, NIES1 + 0.35, t))
	local kier = (self.B0 - self.wBramce) * POZIOM
	local x = udzial(NIES0, NIES1, t)
	local p = self.p - Y * (RP + 0.08)
	if t > NIES1 then p = self.B0 * POZIOM + Y * 0.12 end
	self.ka:daj("blazen", lezy(V3(p.X, max(0.1, p.Y), p.Z), (kier.Unit + Y * (0.25 * cos(pi * x) * gladko(0, 0.1, x) * (1 - gladko(0.9, 1, x)))).Unit, Y), w)
end

---------------------------------------------------------------- 6. OBRONA: karty opadają jak liście
function M:_obroniony(t)
	local e = t - PCHA
	if e < 0 or t > 13.6 then return end
	self:_konfetti(self.PK, e, 14, 4.5, 0.42, 0.7, 14)
	for k = 1, WACH do
		local a = k / WACH * TAU + 1.5 * (PCHA - KON)
		local d = self.prawo * cos(a) + self.gora * sin(a)
		local od = self.PK + d * 2.8 - self.wGlab * 0.4
		od = V3(od.X, max(1.15, od.Y), od.Z)
		local trwa = 0.75 + 0.12 * od.Y + 0.35 * los(k, 1)
		local x = udzial(0, trwa, e)
		local wah = sin(7 * e + k * 1.7) * (1 - x) -- kołysze się na boki jak liść
		local na = V3(od.X, 0.08 + 0.012 * k, od.Z) + d * POZIOM * (1.6 + 1.8 * los(k, 2)) + self.ku * (1.2 + 1.5 * los(k, 4))
		local p = od:Lerp(na, x) + self.prawo * (0.9 * wah * min(1, 6 * x))
		p = V3(p.X, mix(od.Y, na.Y, x ^ 1.35), p.Z)
		local r0 = CFrame.fromMatrix(ZERO, d:Cross(-self.wGlab), d)
		local r1 = CFrame.Angles(0, TAU * los(k, 3), 0) * LEZY
		self.ka:daj(rodzaj(k + N - WACH), CF(p) * r0:Lerp(r1, gladko(0, 0.7, x)) * KAT(rad(32 * wah), rad(24 * wah), 0), 1.7 * (1 - gladko(12.9, 13.5, t + 0.2 * los(k, 5))))
	end
end

---------------------------------------------------------------- klatka
function M:sila(t) -- 0–1: ile poświaty dostaje ta chwila
	local w = 0.25 * gladko(RZUT_TALII, RZUT_TALII + 0.2, t) * (1 - gladko(2.8, 3.1, t)) + 0.35 * gladko(U1, U1 + 0.1, t) * (1 - gladko(PCHA + 1.2, PCHA + 2.2, t))
	w = max(w, 0.55 * exp(-((t - KON - 0.03) / 0.12) ^ 2))
	if GOL then w = max(w, 0.7 * exp(-((t - PCHA - 0.05) / 0.16) ^ 2), 0.6 * exp(-((t - FONT - 0.05) / 0.15) ^ 2)) end
	return w
end
function M:ustaw(t, r)
	self.t = t
	self.ka:zacznij()
	self.roj:zacznij()
	-- wszystkie punkty od razu na boisku
	self.B0, self.PK, self.p, self.obr = L.P(B0), L.P(PK), L.P(r.p), L.obrot(U.O)
	self.C = L.P(U.O - F * 4.3) * POZIOM
	self.lapy = if self.sc.kot.wLapach then L.P(self.sc.kot.wLapach) else self.C + Y * 3
	self.kf = self.obr * F
	self.wielka = nil
	if GOL then self.wBramce = L.P(M.pilka(NIES0)) end
	local kam = L.gdzieKamera()
	self.kam = kam
	self.wGlab = (self.p - kam).Unit
	self.prawo = self.wGlab:Cross(Y).Unit
	self.gora = self.prawo:Cross(self.wGlab)
	self.ku = -(self.wGlab * POZIOM).Unit
	self.z = zryw(t)
	self.odKam = (self.wGlab * POZIOM).Unit
	self.stoiDoKam = stoi(ZERO, self.ku)
	self.odStrzelca = ((self.B0 - self.PK) * POZIOM).Unit
	local pole = {} -- karty na drodze: miejsce, kierunek, długość, kiedy mija je piłka
	if t > ZNAK - 0.1 and t < PCHA then
		local odst = L0 / (N + 0.35)
		self.W = math.clamp(odst / Talia.PROP * 0.98, 1.55, 2.5)
		for i = 1, N do
			local s = sKarty(i)
			local a, b = L.P(droga(gdzie(s - 0.8))), L.P(droga(gdzie(s + 0.8)))
			local p = L.P(droga(gdzie(s))) - Y * (RP + 0.10)
			pole[i] = { p = V3(p.X, max(0.10, p.Y), p.Z), w = (b - a).Unit, dl = self.W * Talia.PROP, t = czasKarty[i] }
		end
	else
		self.W = 1.75
		for i = 1, N do pole[i] = { t = czasKarty[i] } end
	end
	self.pole = pole
	self.bokD = self.obr * R
	self.sB = L0 * rozped(udzial(U1, KON, t))
	local slad = {}
	if t > U1 and t < KON + 0.35 then
		for j = 1, 15 do
			local tt = t - 0.022 * j
			if tt > U1 and tt < KON then slad[j] = L.P(M.pilka(tt)) end
		end
		self.bokL = (self.obr * R)
	end
	self.slad = slad
	L.naBoisku(function()
		if t < PCHA and t > 0.08 then self:_karty(t) end
		self:_dodatki(t)
		self:_silowanie(t)
		if t > PCHNIECIA[1] - 0.5 then self:_ogromna(t) end
		if GOL then
			self.wielka = self.wielka or self:_gdzieWielka()
			self:_gol(t)
			self:_dywan(t)
		else
			self:_obroniony(t)
		end
	end)
	self.ka:skoncz()
	self.roj:skoncz()
	self.lampaZ.CFrame = L.W(CF(r.p + Y * 1.5))
	self.lampa.Brightness = 1.8 * self:sila(t)
end
function M:_gdzieWielka() -- skąd leci fontanna: środek ogromnej karty w chwili rozpadu
	local dol = podstawa()
	local przodem = (self.kam - dol) * POZIOM
	return stoi(dol, przodem:Lerp(BZ * przodem.Magnitude, 0.35)) * CF(0, NAD + WYS * 0.5, 0)
end
return M
