--!native
--!optimize 2
-- STRZAŁ „HIGH NOON”: kotek tupie butem i murawa zmienia się w zakurzoną ulicę, po bokach wyrastają drewniane domki, nad bramką staje ogromne słońce.
-- Zbliżenie na zmrużone oczy pod rondem, potem widok zza butów: bramkarz daleko pod słońcem, toczy się kula z krzaków, cisza … i kopnięcie: piłka leci jak rozżarzona kometa z warkoczem ognia i pyłu.
-- Gol: jedno wielkie uderzenie, bramka znika w chmurze kurzu, a kapelusz wiruje w powietrzu i ląduje na głowie kotka, który stoi już tyłem.
-- Obrona: kometa gaśnie w dymie, rondo zjeżdża kotkowi na oczy, potrąca go kula z krzaków. Broni tu nie ma: strzałem jest kopnięcie.
-- Rzeźby: modele/skille/poludnie.py, niebo: KopulaPoludnia.luau, kostki: Mix.luau, miejsca: Ulica.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local T = require(script.Parent.Ulica)
local Kopula = require(script.Parent.KopulaPoludnia)
local DaneM, DaneK = require(script.Parent.DaneMiasta), require(script.Parent.DaneKuli)
local DaneU, DaneS = require(script.Parent.DaneUlicy), require(script.Parent.DaneSlonca)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local TONY = { RGB(255, 248, 200), RGB(255, 216, 92), RGB(255, 160, 40), RGB(246, 96, 28), RGB(196, 44, 26), RGB(120, 28, 30) } -- ogień: od białego żaru po ciemną czerwień
local MATOWE = { RGB(255, 228, 164), RGB(255, 196, 118), RGB(238, 152, 80), RGB(150, 104, 74), RGB(96, 68, 62) } -- kurz: jasny … ciemny, 5 dym
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, TS, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local TUP, OCZY0, OCZY1 = T.TUP, T.OCZY0, T.OCZY1
local GASNIE = if GOL then 13.75 else 12.75 -- miasteczko chowa się w ziemi, niebo odpływa w górę
local KON2 = GASNIE + 1.0

---------------------------------------------------------------- tor piłki
-- Od kopnięcia do obrony liczy się NA BOISKU. init.luau chce piłkę w układzie sceny, dlatego doSceny() odwraca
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
-- część drogi do obrony: wystrzał, w połowie lotu trochę wolniej (widać warkocz), na końcu znowu szybko
local DROGA = { { U1, 0 }, { U1 + 0.14, 0.13 }, { 3.55, 0.34 }, { 4.20, 0.62 }, { 4.70, 0.86 }, { KON, 1 } }
local WYS = { { U1, B0.Y }, { U1 + 0.20, 1.9 }, { 3.75, 3.2 }, { 4.40, PK.Y + 0.9 }, { KON, PK.Y } }
local function tor(t) -- na boisku, U1 … KON
	local x = klucze(DROGA, t, 2)
	local p = T.S:Lerp(PK * POZIOM, x)
	return V3(p.X, klucze(WYS, t, 2), p.Z)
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
local UGI = { { TE, 0 }, { TE + 0.10, 2.0 }, { TE + 0.26, 2.5 }, { TE + 0.42, 0.8 }, { TE + 0.62, 1.1 }, { TE + 0.95, -0.2 }, { TE + 1.4, 0 } }
local NIES0, NIES1 = 14.05, WRACA
local function zryw(t) -- 0–1: piłka właśnie wwierca się mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.9, U1, t)), B0.Z)
	elseif t <= KON then
		return doSceny(tor(t))
	elseif t <= PCHA then
		return PK + BX * (0.05 * sin(t * 57)) + Y * (0.05 * sin(t * 49 + 1)) - BZ * (0.08 * sin(t * 21) + 0.20 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(TS, udzial(PCHA, TE, t) ^ 1.5) + Y * (0.4 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = max(0, klucze(UGI, min(tt, TE + 0.26), 2))
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 30, RP, max(0, q - 0.16), 0.5), HIT.Z + RP - w + 3.0 * wyjscie(udzial(0.26, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { U1 + 0.2, 6 }, { KON, 26 }, { PEK, 58 }, { PCHA, 63 }, { TE, 71 }, { TE + 0.25, 73 }, { TE + 1.4, 74 }, { TE + 2.3, 24 * pi }, { NIES0, 24 * pi }, { NIES1 + 0.1, 20 * pi }, { D, 20 * pi } }
	else { { 0, 0 }, { U1, 0 }, { U1 + 0.2, 6 }, { KON, 26 }, { PEK, 46 }, { PCHA, 48 }, { Czas.LAP, 51 }, { Czas.RZUT, 51 }, { WRACA, 57 }, { 15.7, 20 * pi }, { D, 20 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { TUP, 0.18 }, { U1, 0.45 }, { KON, 0.60 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
for _, w in if GOL then { { PCHA, 0.30 }, { TE, 1.0 }, { TE + 0.22, 0.45 } } else { { PCHA, 0.26 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce i kamera
local SKLON = 0 -- kąt między ulicą a widokiem w siłowaniu
function M.miejsce(G, kier)
	mA = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	T.ustaw(G * POZIOM, kier, (mA * B0) * POZIOM, PK, BRAMA)
	SKLON = math.atan2(T.PAT:Cross(kier).Y, T.PAT:Dot(kier))
end
M.miejsce(U.O, F)
local KOT = nil -- strzelec: skąd patrzeć na oczy
local function glowaKotka(t) -- środek głowy na boisku
	local O, f, r = KOT.O, KOT.f, KOT.r
	KOT.O, KOT.f, KOT.r = T.kotek(t)
	local tk = KOT.czas(t)
	local _, tul = KOT:_tulow(tk)
	local g = KOT:_glowa(tk, tul, 0)
	KOT.O, KOT.f, KOT.r = O, f, r
	return g
end
local function ramka(p, cel, x, y, pol) -- kamera w p, a punkt `cel` w miejscu (x, y) kadru
	return CFrame.lookAt(p, cel) * KAT(0, math.atan(x * pol), 0) * KAT(-math.atan(y * 0.394), 0, 0)
end
function M.ujecie(t, cf, pil, pol)
	local x = pol / 0.70
	local S, KI, NI = T.S, T.KI, T.NI
	if KOT and KOT.O and t >= OCZY0 and t < OCZY1 then -- twarde cięcie: oczy pod rondem, powolny najazd
		local g = glowaKotka(t)
		local przod = (g.LookVector * POZIOM).Unit
		local oko = g * V3(0, 0.98 * KOT.k, -0.8 * KOT.k)
		local u = udzial(OCZY0, OCZY1, t)
		local kier = (CFrame.lookAlong(ZERO, przod) * KAT(0, 0.30 - 0.10 * u, 0)).LookVector
		return ramka(oko + kier * (mix(3.7, 3.0, u) * x) - Y * 0.25, oko, 0.38, -0.02, pol)
	end
	local a = gladko(0.05, 0.60, t)
	local k = gladko(4.50, KON + 0.28, t) -- oddaje kamerę siłowaniu
	if a > 0 and k < 1 then
		local c
		if t < OCZY0 then -- cała ulica: nisko za kotkiem, na wprost słońca
			local u = gladko(0.3, OCZY0, t)
			c = CFrame.lookAlong(S - KI * mix(19, 16.5, u) - NI * (6.6 * x) + Y * mix(5.2, 3.6, u), KI) * KAT(0, -rad(mix(9, 10.5, u)), 0) * KAT(rad(mix(1.5, 5.5, u)), 0, 0)
		else -- zza butów kotka: bramkarz daleko, między nimi pusta ulica; po kopnięciu kamera rusza za kometą
			local u = udzial(OCZY1, U1, t)
			local p0 = S - KI * mix(12.0, 11.4, u) - NI * (3.3 * x) + Y * 1.25
			local c0 = ramka(p0, S + KI * T.D + Y * 3.2, -0.02, 0.02, pol)
			local b = gladko(U1 - 0.05, 3.46, t)
			local q = tor(max(t, U1)) * POZIOM
			local str = mix(-1, T.SG, gladko(3.42, 4.10, t)) -- przelatuje nad warkoczem na stronę siłowania
			local p1 = q - KI * 14.5 + NI * (str * 8.2) + Y * (4.6 + 3.2 * (1 - abs(str)))
			local pc = p0:Lerp(p1, b)
			local c1 = ramka(pc, V3(q.X, klucze(WYS, max(t, U1), 2), q.Z), mix(-0.02, if str < 0 then -0.46 else -0.14, gladko(U1, 3.4, t)), 0.05, pol)
			local kie = c0.LookVector:Lerp(c1.LookVector, gladko(U1, 3.30, t)).Unit
			c = CFrame.lookAt(pc, pc + kie * 20)
		end
		local w = a * (1 - k)
		local p = cf.Position:Lerp(c.Position, w)
		cf = CFrame.lookAt(p, p + cf.LookVector:Lerp(c.LookVector, w).Unit * 20)
	end
	local g = if GOL then gladko(PCHA - 0.05, TE + 0.22, t) * (1 - gladko(14.1, 15.1, t)) else 0.55 * gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t))
	if g > 0 then -- wynik: odjazd i trochę wyżej, żeby zmieścić chmurę kurzu i kapelusz
		local tyl = -(cf.LookVector * POZIOM).Unit
		local p = cf.Position + tyl * (9.5 * g) - Y * (1.2 * g)
		cf = CFrame.lookAt(p, cf.Position + cf.LookVector * 20 + Y * ((if GOL then 3.4 else 0.6) * g))
	end
	return cf
end

---------------------------------------------------------------- budowa
local PLYT, SZ = 42, 9.6 -- płyty ulicy i ich bok
local KLEBOW = 8 -- kłębów kurzu przy golu
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, cz = {} }, M)
	KOT = sc.kot
	local function rzecz(n, m)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.cz[n] = { m = m, b = m.Size, wl = false }
	end
	local function kopia(n, dane, kosc) rzecz(n, Mix.czesc(dane, kosc):Clone()) end
	rzecz("Niebo", Kopula.nowa())
	for _, n in { "Slonce", "Zar" } do kopia(n, DaneS, n) end
	for i = 1, PLYT do kopia("Ulica" .. i, DaneU, "Ulica") end
	for i = 1, 8 do
		for _, r in { "A", "B" } do
			if i <= 6 then
				kopia("Dom" .. r .. i, DaneM, "Dom" .. r)
				kopia("Okna" .. r .. i, DaneM, "Okna" .. r)
			end
		end
	end
	for i = 1, 4 do kopia("Kaktus" .. i, DaneM, "Kaktus") end
	kopia("Kula1", DaneK, "Kula")
	s.roj = Mix.roj(dom, if GOL then 108 else 112, TONY, { obr = OS })
	s.kl = Mix.roj(dom, if GOL then 132 else 74, TONY, { obr = OS })
	for i, c in MATOWE do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	for _, r in { s.roj, s.kl } do -- w locie i w siłowaniu kostki na drodze między kamerą i piłką maleją do zera: piłkę widać zawsze
		local dawna = r.kostka
		function r.kostka(q, p, bok, ton)
			local c = if s.pil and type(bok) == "number" then s:_czysto(L.P(p)) else 1
			if c > 0.05 then dawna(q, p, if c < 1 then bok * c else bok, ton) end
		end
	end
	s.swiatla = {}
	for i = 1, 2 do -- blask komety; światło słońca od strony kamery
		local z = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = if i == 1 then RGB(255, 170, 70) else RGB(255, 190, 130), if i == 1 then 30 else 36, 0, false, z
		s.swiatla[i] = { z = z, l = l }
	end
	return s
end
function M:_czysto(p) -- 0: kostka w punkcie p (na boisku) zasłania piłkę, 1: nie przeszkadza
	local k = L.gdzieKamera()
	local ku = self.pil - k
	local D_ = ku.Magnitude
	local u = ku / D_
	local gl = (p - k):Dot(u)
	if gl > D_ + 0.3 or gl < 0.5 then return 1 end
	return gladko(RP + 0.05, RP + 0.85, (p - k - u * gl).Magnitude * D_ / gl)
end
function M:_poloz(n, rozm, cf)
	local k = self.cz[n]
	if not k then return end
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
	if k.cf ~= cf then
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

---------------------------------------------------------------- niebo i słońce
function M:_niebo(t, kam)
	local n = gladko(0.35, 1.05, t) * (1 - gladko(GASNIE + 0.1, GASNIE + 0.95, t))
	if n > 0.002 then
		self:_poloz("Niebo", V3(118, 118, 118), CF(BRAMA * V3(0, 0, 26) + Y * (128 * (1 - n))) * CFrame.lookAlong(ZERO, (T.KI + T.PAT).Unit))
	else
		self:_poloz("Niebo")
	end
	-- słońce stoi „w nieskończoności”: zawsze za bramką, dlatego wygląda na większe niż stadion
	local s = gladko(0.55, 1.35, t) * (1 - gladko(GASNIE, GASNIE + 0.6, t))
	if s < 0.02 then
		self:_poloz("Slonce")
		self:_poloz("Zar")
		return
	end
	local obr = SKLON * (1 - gladko(4.4, KON + 0.2, t))
	local bok = if t < KON then 0 else -rad(7) * gladko(KON - 0.4, KON + 0.3, t)
	local kier = (CFrame.lookAlong(ZERO, T.PAT) * KAT(0, obr + bok, 0)).LookVector
	-- jak daleko w tę stronę do kopuły
	local w = (kam - BRAMA * V3(0, 0, 26)) * POZIOM
	local b = w:Dot(kier)
	local dal = min(125, -b + sqrt(max(0, b * b + 104 * 104 - w:Dot(w))))
	local R_ = dal * (0.30 + 0.012 * sin(1.3 * t))
	local c = V3(kam.X, 0, kam.Z) + kier * dal + Y * mix(-1.05 * R_, 0.155 * dal, s)
	local cf = CFrame.lookAlong(c, -kier)
	self:_poloz("Slonce", V3(R_, R_, 1) , cf)
	self:_poloz("Zar", V3(R_, R_, 1) * V3(1, 1, 1), cf * CF(0, 0, 1.5) * KAT(0, 0, 0.05 * sin(0.8 * t)))
end

---------------------------------------------------------------- miasteczko
local FALA = 64 -- studów na sekundę
local function podskok(d, e, zas, wys) -- płyta w odległości d od uderzenia: krótki skok w górę
	e -= d / 60
	if e <= 0 or e > 0.5 or d > zas then return 0 end
	local x = e / 0.5
	return wys * 4 * x * (1 - x) * (1 - x) * (1 - d / zas) * 1.6
end
function M:_miasto(t, pil)
	-- ulica: płyty wyskakują falą od buta kotka
	local za, zb = -2, math.ceil((T.D + 13) / SZ)
	local kol = if zb - za + 1 <= 10 then 4 else 3
	local os = CFrame.lookAlong(ZERO, T.KI)
	local n, widac = 0, t > TUP and t < KON2 + 0.6
	for b = za, zb do
		for a = 1, kol do
			n += 1
			if n > PLYT then break end
			local c = T.S + T.KI * (SZ * b) + T.NI * (SZ * (a - (kol + 1) / 2))
			local od = (c - T.S).Magnitude
			local x = udzial(0, 0.30, t - TUP - od / FALA)
			local z = udzial(0, 0.35, t - GASNIE - od / 90)
			if not widac or x <= 0 or z >= 1 then
				self:_poloz("Ulica" .. n)
				continue
			end
			local y = 0.075 + 0.004 * ((a + b) % 2) + 1.7 * 4 * x * (1 - x) * (1 - x) - 0.5 * (1 - x) - 0.7 * z * z
			if t > U1 and t < KON + 0.6 and pil then y += podskok(((c - T.S) - T.KI * ((c - T.S):Dot(T.KI))).Magnitude, t - U1 - max(0, (c - T.S):Dot(T.KI)) / (T.D / (KON - U1)), 30, 0.9) end
			if t > KON and t < KON + 1 then y += podskok((c - PK * POZIOM).Magnitude, t - KON, 26, 1.0) end
			if GOL and t > TE and t < TE + 1.4 then y += podskok((c - PK * POZIOM).Magnitude, t - TE, 36, 3.0) end
			local s = min(1, x * 3)
			local obr = ((a * 7 + b * 5) % 4) * pi / 2
			self:_poloz("Ulica" .. n, V3(SZ / 8 * s, 1, SZ / 8 * s), CF(c + Y * y) * os * KAT(0, obr, 0) * KAT(0.5 * (1 - x) ^ 2, 0, 0))
		end
	end
	for i = n + 1, PLYT do self:_poloz("Ulica" .. i) end
	-- domki: wyrastają z ziemi, dobijają do wysokości i drżą przy uderzeniach
	local ile = { A = 0, B = 0 }
	local kakt = 0
	for i, d in T.DOMY do
		ile[d.r] += 1
		local nr = d.r .. ile[d.r]
		local x = udzial(0, 0.42, t - d.t)
		local z = gladko(GASNIE + 0.04 * i, GASNIE + 0.45 + 0.04 * i, t)
		if x > 0 and z < 0.97 then
			local w = sprezyscie(x) * (1 - z)
			local kol_ = 0
			for _, u in { { U1, 0.02 }, { KON, 0.025 }, { TE, 0.07 } } do
				local e = t - u[1] - (d.p - PK * POZIOM).Magnitude / 120
				if e > 0 and e < 1.5 then kol_ += u[2] * exp(-3.4 * e) * sin(21 * e) end
			end
			local cf = CF(d.p + Y * 0.05) * CFrame.lookAlong(ZERO, d.d) * KAT(-kol_, 0, 0.6 * kol_)
			local r = V3(1.08 * (0.75 + 0.25 * w), 1.08 * max(0.03, w), 1.08 * (0.75 + 0.25 * w))
			self:_poloz("Dom" .. nr, r, cf)
			self:_poloz("Okna" .. nr, r, cf)
			if x < 1 or (t - d.t) < 0.7 then Mix.wybuch(self.kl, 5, d.p + d.d * 2 + Y * 0.5, t - d.t - 0.02, { zas = 5, zyc = 0.55, bok = 0.9, spad = 2, dol = 0.1, ziarno = 11 * i, ton = { 1, 2, 3 } }) end
		else
			self:_poloz("Dom" .. nr)
			self:_poloz("Okna" .. nr)
		end
		if i % 2 == 1 and kakt < 4 then -- kaktus obok co drugiego domku
			kakt += 1
			local y = sprezyscie(udzial(0, 0.35, t - d.t - 0.22)) * (1 - z)
			local bok = Y:Cross(d.d)
			if y > 0.03 then self:_poloz("Kaktus" .. kakt, V3(1, 1, 1) * (0.85 * y), CF(d.p + bok * 8.2 + d.d * 0.8) * CFrame.lookAlong(ZERO, d.d)) else self:_poloz("Kaktus" .. kakt) end
		end
	end
	for r, ilu in ile do
		for i = ilu + 1, 6 do
			self:_poloz("Dom" .. r .. i)
			self:_poloz("Okna" .. r .. i)
		end
	end
	for i = kakt + 1, 4 do self:_poloz("Kaktus" .. i) end
end

---------------------------------------------------------------- kula z krzaków
local RK = 1.7
function M:_kula(t)
	local p, wys, sk = nil, 0, 1
	if t > 0.95 and t < U1 + 0.28 then -- w poprzek ulicy, w ciszy przed strzałem; podmuch kopnięcia ją porywa
		local s = -8 + 4.2 * (t - 0.95) + 7.5 * max(0, t - OCZY1) + 22 * max(0, t - U1) ^ 1.3
		local dl = min(13, 0.42 * T.D)
		p = T.S + T.KI * (dl + 1.2 * sin(t * 1.3) + 14 * max(0, t - U1)) + T.NI * s
		wys = 1.1 * abs(sin(3.1 * t)) + 9 * gladko(U1, U1 + 0.7, t)
		sk = gladko(0.95, 1.15, t) * (1 - gladko(U1 + 0.10, U1 + 0.27, t))
		self.obrK = s / RK
	elseif not GOL and t > PCHA + 0.55 and t < 13.9 then -- toczy się przez kadr i potrąca smutnego kotka
		local e = t - PCHA - 0.55
		local s = 15 - 10.5 * e
		local ud = -T.PRAWO:Dot(PK * POZIOM - T.O1) -- gdzie (w prawo od piłki) stoi kotek
		local cel = ud + 2.6
		if s < cel then s = cel + 5.5 * (1 - exp(-0.9 * (cel - s) / 5)) end -- odbija się i odtacza
		p = PK * POZIOM - T.PAT * 9.2 + T.PRAWO * s
		wys = 1.0 * abs(sin(4 * e)) * (1 - gladko(1.2, 2.4, e))
		sk = gladko(0, 0.15, e) * (1 - gladko(13.4, 13.8, t))
		self.obrK = s / RK
	end
	if p and sk > 0.03 then
		local os = if t < 5 then T.NI else T.PRAWO
		self:_poloz("Kula1", V3(1, 1, 1) * sk, CF(p + Y * (RK * sk + wys + 0.1)) * CFrame.fromAxisAngle(os:Cross(Y), -self.obrK) * KAT(0.3, 0.4, 0))
	else
		self:_poloz("Kula1")
	end
end

---------------------------------------------------------------- kometa: ogień wokół piłki, warkocz i pył
function M:_kometa(t, pil)
	local roj, kl = self.roj, self.kl
	local w = gladko(U1, U1 + 0.10, t) * (1 - gladko(TE, TE + 0.12, t))
	if not GOL then w *= 1 - gladko(PCHA + 0.05, PCHA + 0.45, t) end
	if t <= U1 or w < 0.02 then return end
	local gl = min(t, KON)
	local lot = 1 - gladko(KON, KON + 0.35, t)
	if lot > 0.02 then -- warkocz: im dalej od piłki, tym ciemniejszy i szerzej rozsypany; języki ognia falują
		local ogon = max(U1, gl - 0.56)
		local N_ = 72
		for i = 1, N_ do
			local x = ((i - 0.5) / N_ + 0.7 * t) % 1
			local tt = gl - (gl - ogon) * x
			if gl - ogon > 0.01 then
				local pas = i % 5 -- pięć pasm
				local f = TAU * pas / 5 + 2.4 * x * pi + 9 * t
				local ro = (0.55 + 1.5 * x) * (0.55 + 0.6 * los(i, 3))
				local q = tor(tt) + T.NI * (cos(f) * ro) + Y * (sin(f) * ro * 0.8 + 0.5 * x)
				roj:grupa(q, CFrame.lookAlong(ZERO, T.KI))
				roj:kostka(q, (0.92 * (1 - x) ^ 0.7 + 0.14) * (0.75 + 0.5 * los(i, 5)) * lot * w * gladko(0, 0.05, x) * (1 - gladko(0.9, 1, x)), if x < 0.12 then 1 elseif x < 0.30 then 2 elseif x < 0.52 then 3 elseif x < 0.74 then 4 elseif x < 0.9 then 5 else 6)
			end
		end
		-- pył zrywany z ulicy: kłęby zostają tam, gdzie przeleciała piłka
		for i = 1, 6 do
			local t0 = U1 + 0.03 + (KON - U1 - 0.15) * (i - 1) / 5
			local e = t - t0
			if e > 0 and e < 0.95 then
				local str = if i % 2 == 0 then 1 else -1
				Mix.klab(kl, 6, tor(t0) * POZIOM + T.NI * (str * (1.2 + 2.6 * e)) + Y * 0.7, 1.7, e / 0.95, 5 * i, { 1, 2, 3 })
			end
		end
	end
	-- siłowanie: płonąca piłka wwierca się w obronę, ogień bije do tyłu, a kurz krąży dookoła
	local si = gladko(KON + 0.05, KON + 0.4, t) * w
	if si > 0.02 then
		local z = zryw(t)
		local tyl = (T.S - PK * POZIOM).Unit
		tyl = (tyl * 0.8 - T.PAT * 0.25 - T.PRAWO * 0.35 + Y * 0.22).Unit
		Mix.plomien(roj, 46, pil + tyl * 0.5, tyl, (6.2 + 3.0 * z) * si, 1.9 * si, 1.25 * t, 3, { 1, 2, 2, 3, 3, 4, 5, 6 })
		for i = 1, 14 do -- wirujący żar: spirala ściska się przy pchnięciach
			local x = (0.8 * t + i / 14) % 1
			local f = TAU * (i / 14 * 3) + 7 * t
			local ro = mix(3.4, 1.0, x) * (1 - 0.25 * z)
			local c = CFrame.lookAlong(pil - tyl * 0.2, tyl)
			local q = c * V3(cos(f) * ro, sin(f) * ro, -mix(4.0, 0, x))
			roj:grupa(q)
			roj:kostka(q, 0.5 * sin(pi * x) * si, 2 + i % 3)
		end
		for i = 1, 26 do
			local ro = 5.2 + 4.2 * los(i, 7)
			local f = TAU * los(i, 8) + (1.9 - 0.12 * ro) * t
			local y = 0.4 + 2.6 * los(i, 9) ^ 2 * (0.7 + 0.3 * sin(2 * t + i))
			local q = PK * POZIOM - T.PAT * 1.5 + V3(cos(f) * ro, y, sin(f) * ro * 0.8)
			kl:grupa(q)
			kl:kostka(q, (0.45 + 0.9 * los(i, 10)) * si * (1 + 0.35 * z) * (1 - 0.35 * y / 3), 1 + i % 3)
		end
	end
end

---------------------------------------------------------------- jedno wielkie uderzenie
function M:_klab(p, R_, x, nr) -- pulchny kłąb: duży środek i mniejsze kostki dookoła (9 kostek); x: wiek 0–1
	if x <= 0 or x >= 1 then return end
	local kl = self.kl
	local w = R_ * wyjscie(min(1, x * 3.2), 3) * (1 - gladko(0.50, 1, x))
	kl:grupa(p)
	kl:kostka(p, 1.30 * w, 2)
	for i = 1, 8 do
		local d = Mix.kula(i, 8)
		local a = los(i, nr + 0.5)
		d = CFrame.Angles(0, 1.3 * nr + 0.4 * x, 0) * d
		kl:kostka(p + d * (w * (0.72 + 0.25 * x + 0.12 * a)), w * (0.62 + 0.30 * a) * (1 - gladko(0.45 + 0.3 * a, 1, x)), if d.Y > 0.3 then 1 elseif d.Y > -0.4 then 2 else 3)
	end
end
function M:_wybuchKurzu(t)
	local e = t - TE
	if e <= 0 or e > 2.6 then return end
	local roj, kl = self.roj, self.kl
	local c = BRAMA * V3(0, 0, 0)
	local pr, ku = T.PRAWO, -T.PAT
	-- kłęby połykają całą bramkę: najpierw środek, potem boki i góra; opadają i rozchodzą się
	for i = 1, KLEBOW do
		local t0 = 0.02 + 0.05 * ((i * 7) % KLEBOW) / KLEBOW * 4
		local a = (i - 0.5) / KLEBOW
		local rz = i % 3
		local x = mix(-11, 11, a) * wyjscie(udzial(0, 0.5, e), 3)
		local p = c + pr * x + ku * (1.5 + 2.2 * (i % 2)) + Y * (1.8 + 3.6 * rz * wyjscie(udzial(0, 0.6, e), 3) + 0.9 * e)
		self:_klab(p, 2.9 + 0.5 * (i % 3), (e - t0) / (1.35 + 0.35 * los(i, 71)), i)
	end
	-- niska fala kurzu biegnie ulicą ku kamerze
	local x = e / 0.8
	if x < 1 then Mix.pierscien(kl, 24, CF(c + ku * 2 + Y * 0.8), mix(5, 22, wyjscie(x, 2.2)), 2.5 * (1 - gladko(0.3, 1, x)), function(_, j) return 1 + j % 3 end) end
	Mix.wybuch(roj, 14, TS, e, { zas = 12, zyc = 1.15, bok = 0.75, spad = 9, kier = ku * 5 + Y * 7, dol = 0.15, ziarno = 9, ton = { 1, 2, 3, 4, 3 } })
	-- żar unosi się z kurzu
	for i = 1, 8 do
		local q = (0.45 * t + los(i, 41)) % 1
		local p = c + pr * (18 * (los(i, 42) - 0.5)) + ku * (3 * los(i, 43)) + Y * (1 + 11 * q)
		roj:grupa(p)
		roj:kostka(p, 0.42 * gladko(0.3, 0.7, e) * (1 - gladko(1.7, 2.5, e)) * sin(pi * q), 2 + i % 3)
	end
end

---------------------------------------------------------------- jedna klatka
function M:_naMiejscu(t, pil)
	local kam = L.gdzieKamera()
	local roj, kl = self.roj, self.kl
	self:_niebo(t, kam)
	self:_miasto(t, pil)
	self:_kula(t)
	local e = t - TUP
	if e > 0 and e < 0.7 then -- tupnięcie: pierścień kurzu biegnie przed ulicą
		Mix.pierscien(kl, 26, CF(T.S - T.KI * 2 + Y * 0.4), 1 + FALA * 0.5 * e, 1.1 * (1 - gladko(0.3, 0.7, e)), function(_, j) return 1 + j % 3 end)
	end
	if t > 0.9 and t < U1 + 0.1 then -- wiatr niesie piasek nisko nad ulicą
		local s = gladko(0.9, 1.3, t) * (1 - gladko(2.75, U1, t))
		for i = 1, 16 do
			local q = (0.42 * t + los(i, 51)) % 1
			local p = T.S + T.KI * (-6 + 26 * los(i, 52)) + T.NI * mix(-13, 13, q) + Y * (0.25 + 1.3 * los(i, 53) ^ 2)
			kl:grupa(p, CFrame.lookAlong(ZERO, T.KI))
			kl:kostka(p, V3(0.9, 0.14, 0.14) * (s * min(1, 5 * sin(pi * q))), 1 + i % 2)
		end
	end
	e = t - U1 -- kopnięcie: słup kurzu i błysk żaru
	if e > 0 then
		for i = 1, 4 do Mix.klab(kl, 7, T.S - T.KI * (1.0 + 0.8 * i) + T.NI * (if i % 2 == 0 then 1.6 else -1.6) + Y * 0.8, 1.8, (e - 0.03 * i) / 0.8, 70 + i, { 1, 2, 3 }) end
		Mix.wybuch(roj, 22, T.S + Y * B0.Y, e, { zas = 4.5, zyc = 0.55, bok = 0.5, spad = 5, kier = T.KI * 5 + Y * 2, ziarno = 5, ton = { 1, 2, 3, 4 } })
	end
	self:_kometa(t, pil)
	e = t - KON
	if e > 0 and e < 1.2 then
		local x = e / 0.5
		if x < 1 then Mix.pierscien(kl, 20, CF(PK * POZIOM + Y * 0.6), mix(2, 11, wyjscie(x, 3)), 1.3 * (1 - gladko(0.35, 1, x)), function(_, j) return 1 + j % 3 end) end
		Mix.wybuch(roj, 26, PK, e, { zas = 7.5, zyc = 0.8, bok = 0.55, kier = -T.PAT * 2 + Y * 2.5, ziarno = 6, ton = { 1, 2, 3, 4 } })
	end
	for i, s in PCHNIECIA do Mix.wybuch(roj, 14, PK + Y * 0.3, t - s, { zas = 4.6, zyc = 0.8, bok = 0.42, spad = 6, kier = -T.PAT * 1.6 + Y * 1.8, ziarno = 50 + i, ton = { 2, 3, 4 } }) end
	if GOL then
		Mix.wybuch(roj, 18, PK, t - PCHA, { zas = 6, zyc = 0.6, bok = 0.5, kier = T.PAT * 3 + Y, ziarno = 8, ton = { 1, 2, 3 } })
		self:_wybuchKurzu(t)
		e = t - T.KAP1 -- kapelusz siada: obłoczek kurzu
		if e > 0 then Mix.wybuch(kl, 10, T.P1 + Y * 5.6, e, { zas = 2.2, zyc = 0.5, bok = 0.36, spad = 2, dol = false, ziarno = 17, ton = { 1, 2 } }) end
	else
		for i = 1, 5 do Mix.klab(kl, 8, PK + V3(los(i, 1) - 0.5, 0.25 * i, los(i, 2) - 0.5) * 2 - T.PAT * 1.2, 1.7, (t - PCHA - 0.08 - 0.09 * i) / 1.15, 30 + i, { 4, 5, 5 }) end -- kometa gaśnie w dymie
	end
end
function M:ustaw(t, r)
	if t >= KON2 + 0.7 and not (GOL and t < NIES1 + 0.4) then
		self:schowaj()
		return
	end
	local d2 = t - TE
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.45 * min(1, d2 * 12) * exp(-2.0 * d2) else 0, d2 * 15)
	br:swiec(if d2 >= 0 then 0.5 * gladko(0.1, 0.4, d2) * (1 - gladko(1.6, 2.4, d2)) else 0, TONY[2])
	local pil = L.P(r.p)
	self.pil = if t > U1 - 0.2 and t < TE + 0.03 and (GOL or t < PCHA + 0.4) then pil else nil
	roj:zacznij()
	kl:zacznij()
	L.naBoisku(function() self:_naMiejscu(t, pil) end)
	self.pil = nil
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), 2 + i % 3)
			end
		end
	end
	roj:skoncz()
	kl:skoncz()
	local kam = L.gdzieKamera()
	local A, B = self.swiatla[1], self.swiatla[2]
	local z = gladko(U1, U1 + 0.1, t) * (if GOL then 1 - gladko(TE + 0.4, TE + 1.2, t) else 1 - gladko(PCHA, PCHA + 0.4, t))
	A.z.WorldPosition, A.l.Brightness = pil + (kam - pil).Unit * 2.5 + Y * 1.5, 2.0 * z + (if GOL then 2.5 * exp(-4 * abs(t - TE)) else 0)
	local cel = if t < KON then T.G - T.KI * 1.5 else T.P1
	if t >= OCZY0 and t < OCZY1 then cel = kam - Y * 7 end -- zbliżenie: ciepłe światło na twarz
	B.z.WorldPosition, B.l.Brightness = cel + Y * 7 + (kam - cel).Unit * 6, 1.0 * gladko(0.6, 1.2, t) * (1 - gladko(GASNIE, GASNIE + 0.6, t)) * (1 - gladko(3.6, 4.2, t) * (1 - gladko(7, 7.4, t)))
end
function M:sila(t)
	local s = 0.22 * gladko(0.6, 1.4, t) * (1 - gladko(GASNIE, GASNIE + 0.5, t))
	for _, z in { { U1, 0.5, 5 }, { KON, 0.5, 6 }, { TE, 1, 1.8 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
