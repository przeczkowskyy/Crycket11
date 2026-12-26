--!native
--!optimize 2
-- STRZAŁ „BULLET EXPRESS”: kotek zawiadowca odskakuje na bok i daje lizakiem sygnał, a po boisku same układają się tory aż do bramki. Z tyłu nadjeżdża biały superszybki
-- pociąg z kocimi uszami i złymi oczami, zabiera piłkę sprzed nosa, a kotek w ostatniej chwili wskakuje mu na dach. Siłowanie: pociąg pcha obronę, para bucha z uszu, wagony dobijają.
-- Gol: cofa się o pół wagonu, TUUT, przebija obronę, wjeżdża z piłką do bramki w kłębach pary i konfetti, wagony wpadają na siebie jeden po drugim, a oczy robią się wesołe.
-- Obrona: odbija się, uszy klapią, w oczach kółka, kurczy się do zabawki i odwozi obrażonego kotka do domu.
-- Rzeźby: modele/skille/pociag.py, tor i skład: Pociag.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK i odjazd kamery.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Pociag = require(script.Parent.Pociag)
local StylObrony = require(script.Parent.StylObrony)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1–3 para (jasna, średnia, cień), 4 szyna, 5 szyna w cieniu, 6–7 podkłady, 8 złoto, 9 pomarańcz, 10 czerwień, 11 krem, 12 róż, 13 błękit, 14 zieleń
local TONY = { RGB(255, 252, 255), RGB(236, 230, 250), RGB(196, 188, 228), RGB(196, 194, 222), RGB(140, 136, 176), RGB(206, 138, 74), RGB(170, 102, 56), RGB(255, 190, 48), RGB(255, 138, 38), RGB(236, 44, 60), RGB(255, 236, 196), RGB(255, 104, 164), RGB(84, 206, 250), RGB(112, 222, 120) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local SYGNAL, TORY0, TORY1 = 0.95, 0.50, 2.05 -- lizak w górę, układa się pierwszy i ostatni podkład
local RP, B0, T, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = Pociag.PCHNIECIA
local NAPILCE = V3(0, Pociag.WYSP, -Pociag.PRZED) -- środek piłki w układzie nosa

---------------------------------------------------------------- piłka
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
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.28, 2.10 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 13.95, WRACA
local DB = ZERO -- poprawka: o ile czoło pociągu mija się z U.PK w chwili uderzenia
local function naCzole(t) return Pociag.loko(t) * NAPILCE end -- na boisku
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- drży, gdy zbliża się pociąg
		return V3(B0.X, mix(RP, B0.Y, gladko(2.4, U1, t)) + 0.10 * abs(sin(27 * t)) * gladko(2.1, 2.9, t), B0.Z)
	elseif t <= KON then
		local q = Pociag.scena(naCzole(t) + DB * udzial(U1, KON, t) ^ 2)
		local x = gladko(U1, U1 + 0.16, t)
		return V3(q.X, mix(B0.Y, q.Y, x) + 6.2 * sin(pi * udzial(U1, U1 + 0.46, t)) + 0.8 * sin(pi * udzial(U1 + 0.46, U1 + 0.66, t)), q.Z)
	elseif t <= PCHA then
		return PK + BX * (0.040 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.08 * sin(t * 21) + 0.14 * Pociag.zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.15) + Y * (0.7 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.2 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.4 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { 3.6, 5 }, { KON, 13 }, { PCHA, 17 }, { TE, 23 }, { TE + 0.25, 25 }, { TE + 1.4, 24 }, { TE + 2.3, 8 * pi }, { NIES0, 8 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { U1, 0 }, { 3.6, 5 }, { KON, 13 }, { PCHA, 15 }, { Czas.LAP, 17 }, { Czas.RZUT, 17 }, { WRACA, 23.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { SYGNAL, 0.05 }, { 2.62, 0.05 }, { 2.80, 0.08 }, { 2.96, 0.12 }, { U1, 0.26 }, { 3.34, 0.10 }, { KON, 0.55 }, { KON + 0.16, 0.12 }, { KON + 0.24, 0.10 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.10 }) end
for _, w in if GOL then { { PCHA, 0.42 }, { TE + 0.02, 0.50 }, { TE + 0.10, 0.20 }, { TE + 0.18, 0.18 }, { TE + 0.26, 0.16 } } else { { PCHA, 0.36 }, { PCHA + 0.12, 0.12 }, { Pociag.MALEJE + 0.45, 0.10 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: za kotkiem przy torach → razem z pociągiem, widać mu pysk → bok bramki, pociąg wjeżdża z lewej
local function obroc(v, a) return v * cos(a) + v:Cross(Y) * sin(a) end -- kierunek poziomy obrócony o a w prawo
local function kat(a, b) return math.atan2(a.X * b.Z - a.Z * b.X, a:Dot(b)) end -- o ile w prawo trzeba obrócić a, żeby dostać b
function M.ujecie(t, cf, pil, pol)
	local w0 = gladko(0.35, 1.45, t)
	if w0 <= 0 then return cf end
	local X = max(1, pol / (U.TG * 1.78))
	local w = StylObrony.odjazd or 0.6
	local d, str = Pociag.D, Pociag.STR
	local n = d:Cross(Y) * str -- strona toru, po której stoją kotek i kamera
	local Bp = Pociag.tor(0) * POZIOM
	local do_ = -(BZ * cos(Pociag.KAMERA) + BX * sin(Pociag.KAMERA))
	-- 1. przy torach: kotek w środku wolnego miejsca, tor z jego lewej
	local cel = Bp + n * (if str > 0 then 1.2 - 0.6 * X else 5.0 + 0.9 * X) + d * 1.5 + Y * 3.4
	local yaw, dl, h = rad(-17 * str), 19 + 1.5 * gladko(1.4, 2.9, t), 4.6
	-- 2. jedzie razem z pociągiem i patrzy mu na pysk
	local w1, w2 = gladko(2.98, 3.62, t), gladko(4.12, KON - 0.05, t)
	local wc = gladko(4.40, KON + 0.30, t) -- cel przechodzi na bramkę później niż kąt: piłka na czole nie ucieka z kadru
	if w1 > 0 then
		local loko = Pociag.loko(min(t, KON))
		local fw = (loko.LookVector * POZIOM).Unit
		local wp = kat(d, fw)
		local cel2 = loko.Position * POZIOM - fw * 2.0 + Y * 6.0
		local yaw2 = wp - str * rad(mix(96, 74, gladko(3.9, 4.7, t)))
		cel, yaw, dl, h = cel:Lerp(cel2, w1), mix(yaw, yaw2, w1), mix(dl, 22, w1), mix(h, 0.8, w1)
		if t < KON then cel += obroc(d, yaw):Cross(Y) * ((if str > 0 then 3.6 else 5.4) * X * w1 * (1 - gladko(4.7, 5.15, t))) end -- z prawej stoi plansza bramkarza: pysk zostaje w lewej połowie
	end
	-- 3. pod bramką
	if w2 > 0 then
		local kon = gladko(PEK, PCHA + 0.9, t)
		local cel3 = PK * POZIOM + Y * mix(5.2 + 1.4 * w, 6.4 + 0.2 * w, kon) + do_:Cross(Y) * (-str * 1.3 * (1 - kon) - (if GOL then 2.6 else 0.6) * kon)
		cel, yaw, dl, h = cel:Lerp(cel3, wc), mix(yaw, kat(d, do_), w2), mix(dl, mix(21 + 4 * w, 23 + 1.0 * w, kon), w2), mix(h, 1.6, w2)
	end
	local v = obroc(d, yaw)
	local poz = cel - v * dl + Y * h
	return cf:Lerp(CFrame.lookAt(poz, cel), w0)
end
function M.miejsce(G)
	Pociag.miejsce(G)
	DB = PK - naCzole(KON)
end
DB = PK - naCzole(KON)

---------------------------------------------------------------- budowa
local NP, NS = 24, 20 -- podkłady, odcinki każdej szyny
local OS = CFrame.lookAlong(ZERO, U.F)
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.p = Pociag.nowy(dom)
	local function zwykle(n)
		local r = Mix.roj(dom, n, TONY, { obr = OS })
		for i, c in TONY do r.barwy[i] = c end
		for _, x in r.cz do x.m.Material = Enum.Material.SmoothPlastic end
		return r
	end
	s.tor = zwykle(NP + 2 * NS + 8)
	s.kl = zwykle(112) -- para i konfetti
	s.roj = Mix.roj(dom, 44, TONY, { obr = OS }) -- świecące iskry i smugi pędu
	s.gw = Mix.roj(dom, 8, { TONY[8], TONY[11], TONY[10] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 226, 170), 22, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	for _, r in { self.p, self.tor, self.kl, self.roj, self.gw } do r:schowaj() end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- tory: podkłady wyskakują z murawy jeden za drugim, na nie spadają odcinki szyn
local TYL = -16 -- tor zaczyna się za kamerą
function M:_tory(t)
	if t < TORY0 or t > 15 then return end
	local tr, roj = self.tor, self.roj
	local KO = Pociag.KONIEC - Pociag.PRZED - 0.2
	local z0 = if GOL then 13.0 else PCHA + 0.7 -- zwijają się od strony strzelca
	local jedzie = Pociag.nos(max(t, 1.8))
	local function uklad(u, y)
		local a, b = Pociag.tor(u - 0.3), Pociag.tor(u + 0.3)
		return CFrame.lookAlong(Pociag.tor(u) + Y * y, b - a)
	end
	for i = 1, NP do
		local x = (i - 0.5) / NP
		local u = mix(TYL, KO, x)
		local e = t - mix(TORY0, TORY1, x)
		local zn = 1 - gladko(0, 0.25, t - z0 - 0.9 * x)
		local w = sprezyscie(udzial(0, 0.30, e)) * zn
		if w > 0.03 then
			local y = 1.5 * 4 * udzial(0, 0.34, e) * (1 - udzial(0, 0.34, e))
			local bl = exp(-((u - jedzie) / 9) ^ 2) * gladko(1.9, 2.4, t) * (1 - gladko(KON, KON + 0.2, t)) -- podkłady skaczą, gdy zbliża się pociąg
			y += 0.16 * bl * abs(sin(31 * t + 1.7 * i))
			local cf = uklad(u, y - 0.42 + 0.13)
			tr:grupa(cf.Position, cf.Rotation * KAT(0, 0.5 * (1 - udzial(0, 0.30, e)) + 0.05 * (los(i, 3) - 0.5), 0))
			tr:kostka(cf.Position, V3(4.3, 0.30, 0.95) * w, if i % 3 == 0 then 7 else 6)
			local ry = Pociag.wys(u)
			if ry > 0.75 then -- podpora rampy
				tr:kostka(V3(cf.X, (ry - 0.42) / 2 * w, cf.Z), V3(2.9, max(0.1, ry - 0.45) * w, 0.55), 7)
			end
			if i % 2 == 0 and t < U1 then -- złote kostki odskakują przy układaniu i lecą w górę
				local q = e - 0.20
				if q > 0 and q < 1.1 then
					local z = if i % 4 == 0 then 1 else -1
					local p = cf * V3(z * (2.0 + 0.9 * q), 0, 0) + Y * (0.4 + 4.2 * wyjscie(q / 1.1, 2))
					roj:grupa(p, cf.Rotation)
					roj:kostka(p, 0.52 * min(1, q * 10) * (1 - gladko(0.45, 1.1, q)), if i % 4 == 0 then 8 else 9)
				end
			end
		end
	end
	for i = 1, NS do
		local x = (i - 0.5) / NS
		local a, b = mix(TYL, KO, (i - 1) / NS), mix(TYL, KO, i / NS)
		local e = t - mix(TORY0, TORY1, x) - 0.16
		local zn = 1 - gladko(0, 0.25, t - z0 - 0.9 * x)
		local q = udzial(0, 0.26, e)
		if e > 0 and zn > 0.03 then
			local y = 3.4 * (1 - q * q) + 0.35 * sin(pi * udzial(0.26, 0.40, e))
			local pa, pb = Pociag.tor(a), Pociag.tor(b)
			local dv = pb - pa
			local bok = (dv * POZIOM).Unit:Cross(Y)
			for z = -1, 1, 2 do
				local p = (pa + pb) / 2 + bok * (1.40 * z) + Y * (y - 0.15)
				tr:grupa(p, CFrame.lookAlong(ZERO, dv))
				tr:kostka(p, V3(0.36, 0.30, dv.Magnitude * 1.015 * min(1, 0.4 + q)) * zn, if i % 2 == 0 then 4 else 4)
			end
		end
	end
	-- światła pociągu biegną po szynach przed nim
	local s = gladko(1.9, 2.3, t) * (1 - gladko(U1 - 0.05, U1 + 0.1, t))
	if s > 0.05 then
		for i = 1, 4 do
			local u = jedzie + 5 + 5.5 * i
			if u < 26 then
				local cf = uklad(u, 0.04)
				for z = -1, 1, 2 do
					local p = cf * V3(1.40 * z, 0, 0)
					roj:grupa(p, cf.Rotation)
					roj:kostka(p, V3(0.40, 0.10, 4.6 * s * (1 - 0.18 * i)), if i < 3 then 11 else 8)
				end
			end
		end
	end
end

---------------------------------------------------------------- para
function M:_klab(n, p, Ro, x, ziarno) -- para: więcej mniejszych kostek niż w Mix.klab, biała nawet w nocy
	if x <= 0 or x >= 1 then return end
	local kl = self.kl
	kl:grupa(p, KAT(0, 0.8 * ziarno, 0))
	local q = Ro * (0.40 + 0.60 * wyjscie(x, 3))
	for i = 1, n do
		local a, b, d = los(i, ziarno), los(i, ziarno + 1.7), Mix.kula(i, n)
		local g = 0.50 * Ro * (0.55 + 0.7 * a) * gladko(-0.05, 0.20 + 0.1 * b, x) * (1 - gladko(0.35 + 0.35 * b, 1, x))
		local r = p + d * V3(q, 0.75 * q, q) * (0.55 + 0.5 * b) + Y * (0.7 * Ro * x)
		if r.Y > 0.1 then kl:kostka(r, min(1.15, g), if d.Y > 0.2 then 1 elseif d.Y > -0.45 then 2 else 3) end
	end
end
function M:_para(t)
	local kl, p = self.kl, self.p
	if t > 2.9 and t < KON + 0.3 then -- w jeździe: kłęby zostają za lokomotywą po obu stronach toru
		for i = 0, 11 do
			local te = 2.72 + 0.20 * i
			local e = (t - te) / 0.72
			if e > 0 and e < 1 and te < KON then
				local u = Pociag.nos(te) - 4.5
				local q = Pociag.tor(u)
				local bok = (Pociag.tor(u + 0.5) - Pociag.tor(u - 0.5)).Unit:Cross(Y)
				self:_klab(9, q + bok * ((if i % 2 == 0 then 1 else -1) * (3.6 + 1.2 * e)) + Y * 0.9, 1.9, e, 10 + i)
			end
		end
	end
	if not p.cf then return end
	local cf, s = p.cf, p.s
	-- uderzenie: dwa wielkie kłęby po bokach nosa
	for nr, d in { { KON, 1 }, { if GOL then PCHA else 99, 0.8 }, { TE, 1.35 }, { if GOL then 99 else PCHA, 1.1 } } do
		local e = t - d[1]
		if e > 0 and e < 1.5 then
			local c0 = Pociag.loko(d[1] + 0.02)
			for z = -1, 1, 2 do
				self:_klab(12, c0 * V3(z * (3.6 + 2.4 * wyjscie(e / 1.5, 2)), 0.9, 3.0 + 4.5 * e), 2.1 * d[2], e / (1.1 + 0.15 * z), 30 + 5 * nr + z)
			end
		end
	end
	-- siłowanie: para bucha z uszu przy każdym pchnięciu i syczy spod kół
	if t > KON + 0.5 and t < PCHA then
		for i, q in PCHNIECIA do
			for k = 0, 1 do
				local e = (t - q + 0.22 - 0.26 * k) / 0.75
				if e > 0 and e < 1 then
					for z = -1, 1, 2 do self:_klab(8, cf * V3(z * 2.0, 7.6 + 3.4 * wyjscie(e, 2), 4.4 + 1.6 * e), 1.35, e, 60 + 7 * i + 3 * k + z) end
				end
			end
		end
		for i = 0, 3 do
			local e = (t * 1.1 + i / 4) % 1
			self:_klab(6, cf * V3((if i % 2 == 0 then 1 else -1) * (3.2 + 1.6 * e), 0.5 + 0.4 * e, 3 + 2.5 * (i // 2)), 1.1 * gladko(KON + 0.5, KON + 0.9, t), e, 90 + i)
		end
	end
	if GOL then -- przed szarżą cofa się i wypuszcza parę
		local e = (t - PCHA + 0.55) / 0.6
		if e > 0 and e < 1 then for z = -1, 1, 2 do self:_klab(10, cf * V3(z * 3.6, 1.0, 4), 1.9, e, 120 + z) end end
		for i = 0, 3 do -- siatka go wyrzuca: obłok, w którym się obraca
			e = (t - TE - 0.16 - 0.10 * i) / 0.75
			if e > 0 and e < 1 then self:_klab(8, BRAMA * V3(({ 4.4, -5.6, 1.5, -2.2 })[i + 1] * Pociag.STR, 1.0, ({ 4, 5, 9.5, 1 })[i + 1]), 2.2, e, 140 + i) end
		end
		for i = 0, 5 do -- po golu: triumfalny gwizd z obu uszu, puf, puf, puf
			e = (t - TE - 0.62 - 0.20 * i) / 0.85
			if e > 0 and e < 1 and t < Pociag.ZNIKA + 0.5 then self:_klab(7, cf * V3((if i % 2 == 0 then 1 else -1) * (2.9 + 2.6 * e), 7.0 + 2.6 * wyjscie(e, 2), 4.4 + 0.5 * e), 1.35, e, 130 + i) end
		end
		for i = 0, 3 do -- skład znika w obłoczkach
			e = (t - Pociag.ZNIKA - 0.13 * i) / 0.7
			if e > 0 and e < 1 then
				local q = if i == 3 then cf * V3(0, 2.6, 5.5) else (Pociag.wagon(Pociag.ZNIKA, 3 - i)) * V3(0, 2.6, 5)
				self:_klab(14, q, 3.6, e, 150 + i)
			end
		end
	else
		for i = 0, 2 do
			local e = (t - Pociag.ZNIKA - 0.13 * i) / 0.7
			if e > 0 and e < 1 then self:_klab(14, Pociag.wagon(Pociag.ZNIKA, 3 - i) * V3(0, 2.6, 5), 3.4, e, 150 + i) end
		end
		local e = (t - Pociag.MALEJE) / 0.9 -- kurczy się: pssst
		if e > 0 and e < 1 then for z = -1, 1, 2 do self:_klab(12, cf * V3(z * (3.4 + 1.6 * e) * s.X, 1.2, 5 * s.X), 2.4, e, 170 + z) end end
		for i = 0, 11 do -- zabawka: małe obłoczki z komina
			local te = Pociag.MALEJE + 0.60 + 0.21 * i
			local q = (t - te) / 0.6
			if q > 0 and q < 1 and te < Pociag.WYSIADA then
				local c, w = Pociag.loko(te)
				self:_klab(5, c * (V3(0, 6.6, 9.8) * w) + Y * (1.6 * q), 0.75, q, 190 + i)
			end
		end
		e = (t - Pociag.WYSIADA + 0.05) / 0.6
		if e > 0 and e < 1 then self:_klab(14, Pociag.DOM + Y * 1.0, 1.7, e, 220) end
	end
end

---------------------------------------------------------------- smugi pędu, iskry, konfetti
function M:_ped(t)
	local s = gladko(U1 - 0.28, U1 + 0.05, t) * (1 - gladko(KON - 0.12, KON + 0.04, t))
	if s < 0.03 then return end
	local cf = Pociag.loko(t)
	local roj = self.roj
	for i = 1, 13 do
		local x = (t * (1.7 + 0.5 * los(i, 5)) + los(i, 1)) % 1
		local z = if i % 4 == 0 then Pociag.STR else -Pociag.STR -- od strony kamery tylko kilka, nisko i wysoko: pysk zostaje odsłonięty
		local dl = (3.5 + 4 * los(i, 2)) * s
		local p = cf * V3(z * (3.9 + 1.8 * los(i, 3)), if i % 4 == 0 then (if i % 8 == 0 then 0.5 else 7.2) else 6.4 + 6.5 * los(i, 4), 1 + 26 * x)
		roj:grupa(p, cf.Rotation)
		local g = (0.18 + 0.16 * los(i, 6)) * s * gladko(0, 0.12, x) * (1 - gladko(0.75, 1, x))
		if g > 0.03 then roj:kostka(p, V3(g, g, dl), ({ 8, 10, 9, 11 })[i % 4 + 1]) end
	end
end
function M:_iskry(t) -- spod kół
	local cf = self.p.cf
	if not cf then return end
	local sila = max(gladko(KON, KON + 0.1, t) * (1 - gladko(PCHA - 0.7, PCHA - 0.6, t)) * (0.35 + 0.65 * Pociag.zryw(t)), if GOL then gladko(TE - 0.1, TE, t) * (1 - gladko(TE + 0.35, TE + 0.6, t)) else gladko(PCHA, PCHA + 0.05, t) * (1 - gladko(PCHA + 0.4, PCHA + 0.7, t)))
	if sila < 0.05 or t < KON then return end
	for z = -1, 1, 2 do
		Mix.plomien(self.roj, 9, cf * V3(z * 2.0, 0.25, 2.8), cf:VectorToWorldSpace(V3(z * 0.35, 0.55, if GOL and t > TE - 0.1 then -1 else 1)), 4.2 * sila, 0.75, 2.2 * t, 5 + z, { 11, 8, 9, 10 })
	end
end
local KONF = { 12, 8, 13, 9, 14, 10, 1 }
function M:_konfetti(t)
	local e = t - TE
	if e < 0 or e > 2.9 then return end
	local c0 = Pociag.loko(TE + 0.05)
	local kl = self.kl
	for i = 1, 40 do -- dwie salwy z obu stron lokomotywy, potem kostki spadają, kołysząc się
		local a, b, c = los(i, 41), los(i, 42), los(i, 43)
		local q = e - (if i % 5 == 0 then 0.45 else 0.02) - 0.08 * a
		if q > 0 and q < 2.6 then
			local z = if i % 2 == 0 then 1 else -1
			local ox = z * (2.6 + 7.5 * b) * wyjscie(min(1, q / 0.9), 3)
			local top = 5 + 9 * a
			local wz = 3 + top * wyjscie(min(1, q / 0.7), 3) - 3.4 * max(0, q - 0.55) ^ 1.25
			local p = c0 * V3(ox, 0, 5 - 6 * c * wyjscie(min(1, q / 0.8), 2)) * POZIOM + Y * max(0.2, wz) + V3(0.5 * sin(3 * t + i), 0, 0.5 * cos(2.6 * t + 2 * i))
			local g = if i % 3 == 0 then self.roj else kl -- co trzecia świeci
			g:grupa(p, KAT(2.2 * t + i, 1.7 * t + 2 * i, 0))
			local w = (0.56 + 0.42 * c) * min(1, q * 14) * (1 - gladko(1.7, 2.6, q))
			if w > 0.03 then g:kostka(p, V3(w, w, w * 0.5), KONF[i % 7 + 1]) end
		end
	end
end

function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl, gw = self.sc.bramka, self.roj, self.kl, self.gw
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.30 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.4 * gladko(0, 0.10, d2) * (1 - gladko(1.2, 2.4, d2)) else 0, TONY[8])
	for _, x in { self.tor, roj, kl, gw } do x:zacznij() end
	local pil = L.P(r.p)
	L.naBoisku(function()
		self.p:ustaw(t, if GOL then (if t > TE + 0.44 then "Wesole" else "Zle") elseif t > PCHA then "Kolka" else "Zle")
		self:_tory(t)
		self:_para(t)
		self:_ped(t)
		self:_iskry(t)
		if GOL then self:_konfetti(t) end
		-- pociąg zabiera piłkę: kwadratowy pierścień i gwiazdki
		local e = t - U1
		if e > 0 and e < 0.6 then
			local c = Pociag.loko(t)
			Mix.pierscien(roj, 16, CFrame.lookAlong(c * NAPILCE, c.LookVector) * KAT(pi / 2, 0, 0), mix(1.0, 4.4, wyjscie(e / 0.6, 3)), 0.5 * (1 - gladko(0.3, 1, e / 0.6)), function(_, i) return if i % 2 == 0 then 8 else 11 end, { kat = 3 })
		end
	end)
	-- uderzenie w obronę i przebicie
	for i, d in { { KON, 6.4, 3 }, { if GOL then PCHA else 99, 6.0, -3 } } do
		local e = t - d[1]
		if e > 0 and e < 1.1 then
			Mix.pierscien(roj, 20, CFrame.lookAlong(PK, BZ + Y * 0.25) * KAT(pi / 2, 0, 0), mix(0.9, d[2], wyjscie(min(1, e / 0.5), 3)), 0.7 * (1 - gladko(0.35, 1, e / 0.5)), function(_, j) return ({ 8, 11, 10 })[j % 3 + 1] end, { kat = 3 })
			Mix.wybuch(kl, 18, PK, e, { zas = 5.0, zyc = 0.8, bok = 0.48, kier = BZ * d[3] + Y * 1.8, ziarno = 3 + i, ton = { 8, 9, 10, 1 } })
		end
	end
	for _, x in { self.tor, roj, kl, gw } do x:skoncz() end
	-- lampa jedzie przed nosem i oświetla pysk
	local cf = self.p.cf
	local wid = gladko(2.0, 2.6, t) * (1 - gladko((if GOL then 12.9 else PCHA + 0.9), (if GOL then 13.4 else PCHA + 1.4), t))
	self.lampaZ.CFrame = CF(if cf and wid > 0 then cf * V3(3.5, 5, -5) else pil + Y * 2)
	local bs = 0.75 * wid
	for _, z in { { U1, 0.6 }, { KON, 0.9 }, { PCHA, 0.8 }, { TE, 1.0 } } do
		local q = t - z[1]
		if q > -0.03 and q < 1 then bs = max(bs, z[2] * min(1, (q + 0.03) * 24) * exp(-4 * max(0, q)) + 0.4 * wid) end
	end
	self.lampa.Brightness = bs
end
function M:sila(t)
	local s = 0.10 * gladko(2.2, 2.9, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { U1, 0.35, 6 }, { KON, 0.5, 6 }, { PCHA, 0.4, 6 }, { TE, 0.8, 6 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
