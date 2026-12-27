--!native
--!optimize 2
-- STRZAŁ „PHANTOM PARADE”: nad kotkiem zapala się po kolei sznur lampionów, spod murawy wychylają się roześmiane duszki i wyskakuje złoty palankin.
-- Kotek wkopuje piłkę na poduszkę i rusza nocna parada: duszki niosą palankin podskokami, coraz szybciej, a sznur lampionów powiewa za nimi jak ogon latawca.
-- Siłowanie: „hej-ho”, parada napiera do rytmu. Gol: zza bramki wstaje jeden ogromny duch, połyka całą bramkę i rozjaśnia się od środka.
-- Obrona: palankin spada na murawę, lampiony gasną jeden po drugim, a duszki dają nura pod ziemię i nieśmiało z niej wyglądają.
-- Rzeźby: modele/skille/duchy.py, kostki: Mix.luau, miejsce parady: Parada.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko poza piłką liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Parada = require(script.Parent.Parada)
local DaneDL, DaneDF = require(script.Parent.DaneDuszkaLim), require(script.Parent.DaneDuszkaFio)
local DaneP, DaneLa, DaneO = require(script.Parent.DanePalankinu), require(script.Parent.DaneLampionu), require(script.Parent.DaneOlbrzyma)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 krem, 2 jasna limonka, 3 limonka, 4 lila, 5 fiolet, 6 ciemny fiolet, 7 złoto, 8 drewno, 9 sznur
local TONY = { RGB(250, 255, 224), RGB(206, 255, 128), RGB(150, 236, 64), RGB(214, 168, 255), RGB(154, 92, 242), RGB(84, 42, 160), RGB(255, 200, 58), RGB(110, 62, 48), RGB(176, 120, 72) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, TS, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA, zryw = Parada.PCHNIECIA, Parada.zryw
local WSTAJE, ZLAP, RUSZA, ZNIKA = Parada.WSTAJE, Parada.ZLAP, Parada.RUSZA, Parada.ZNIKA
local DUCH0, DUCH1 = PCHA + 0.02, TE + 0.22 -- (gol) olbrzym wstaje zza bramki i ją połyka
local JASNO = TE + 0.34 -- (gol) rozjaśnia się od środka, razem z napisem
local ZACH = 14.0 -- (gol) olbrzym zapada się pod murawę
Parada.wymiary({ B0 = B0, F = F, PK = PK, BRAMA = BRAMA, O = U.O })

---------------------------------------------------------------- piłka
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
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.0, 2.7, t)) + 0.04 * sin(27 * t) * gladko(2.0, 2.3, t) * (1 - gladko(2.8, U1, t)), B0.Z)
	elseif t <= KON then
		return Parada.scena(Parada.pilka(t))
	elseif t <= PCHA then
		return PK + BX * (0.04 * sin(t * 57)) + Y * (0.04 * sin(t * 49 + 1)) - BZ * (0.08 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(TS, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.5 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = max(0, klucze(UGI, min(tt, TE + 0.26), 2))
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 30, RP + 0.6 * gladko(0.1, 0.4, q), max(0, q - 0.16), 0.5), HIT.Z + RP - w + 2.6 * wyjscie(udzial(0.26, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { ZLAP, 6.6 }, { ZLAP + 0.3, 2 * pi + 0.6 }, { KON - 0.2, 2 * pi + 1.2 }, { KON, 9 }, { PEK, 11 }, { PCHA, 11.6 }, { TE, 19 }, { TE + 0.25, 21 }, { TE + 1.4, 20 }, { TE + 2.3, 6 * pi }, { NIES0, 6 * pi }, { NIES1 + 0.1, 2 * pi }, { D, 2 * pi } }
	else { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { ZLAP, 6.6 }, { ZLAP + 0.3, 2 * pi + 0.6 }, { KON - 0.2, 2 * pi + 1.2 }, { KON, 9 }, { PEK, 11 }, { PCHA, 11.4 }, { Czas.LAP, 14.6 }, { Czas.RZUT, 14.6 }, { WRACA, 21.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { Parada.STOI - 0.2, 0.10 }, { U1, 0.12 }, { ZLAP, 0.10 }, { KON, 0.50 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
for _, w in if GOL then { { PCHA, 0.40 }, { DUCH1, 0.42 } } else { { PCHA, 0.24 }, { PCHA + 0.52, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce na boisku i kamera
function M.miejsce(G) Parada.miejsce(G) end
M.miejsce(U.O)
local LEWO, TYL, PION = 12.0, 17.5, 3.6 -- zapowiedź: kamera nisko za plecami kotka, trochę z lewej
local function miejsceP(f, n, y) return Parada.G + Parada.KI * f + Parada.NI * n + Y * (y or 0) end
function M.ujecie(t, cf, pil, pol)
	local G, KI, NI, SG = Parada.G, Parada.KI, Parada.NI, Parada.SG
	local a = gladko(0.35, 1.30, t)
	local b = gladko(2.72, 3.72, t) -- z tyłu na bok parady: przy kopnięciu widać już i kotka, i palankin
	local bp = gladko(2.80, 3.50, t) -- wzrok przenosi się szybciej: nic nie chowa się pod planszą bramkarza
	local k = gladko(4.46, KON + 0.22, t) -- oddaje kamerę siłowaniu
	local c = if GOL then gladko(PCHA - 0.05, TE + 0.25, t) * (1 - gladko(14.0, 15.2, t)) else gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t)) * 0.7
	local d = gladko(KON - 0.2, KON + 0.5, t) * (1 - gladko(PEK - 0.2, PEK + 0.3, t))
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	if GOL then -- cały olbrzym w kadrze, parada wiwatuje z boku
		p += tyl * (17.5 * c) - Y * (0.6 * c)
		cel += tyl * (17.5 * c) + Y * (3.5 * c) + cf.RightVector * (-1.0 * c)
	else
		p += tyl * (8.5 * c) + Y * (0.8 * c)
		cel += tyl * (8.5 * c) + Y * (1.0 * c) + cf.RightVector * (-SG * 2.0 * c)
	end
	if d > 0 then
		cel += Y * (0.5 * d)
		local za = max(0, 21.5 - ((PK - p) * POZIOM).Magnitude) * d
		p, cel = p + tyl * za, cel + tyl * za
	end
	if a > 0 and k < 1 then
		local a1, a2 = rad(15.5), rad(9) -- kotek po prawej, między nim a planszą palankin i duszki
		local kier0 = (KI * cos(a1) + NI * sin(a1)) * cos(a2) + Y * sin(a2)
		-- lot: z boku i trochę z przodu, żeby było widać buzie duszków
		local pal = Parada.pal(max(t, RUSZA)).Position * POZIOM
		local f0, f1 = math.atan2(-LEWO, TYL), SG * mix(1.22, 1.50, gladko(3.5, 4.5, t))
		local fi, ro = mix(f0, f1, b), mix(sqrt(TYL * TYL + LEWO * LEWO), 20.5, b)
		local sr = G:Lerp(pal, b)
		local q = sr - KI * (cos(fi) * ro) + NI * (sin(fi) * ro) + Y * mix(PION, 4.4, b)
		-- palankin w tym samym miejscu lewej części kadru, bo z prawej stoi plansza bramkarza
		local os = ((pal + Y * 5.3) - q).Unit
		local kier1 = (CFrame.lookAlong(ZERO, os) * KAT(0, -math.atan((if SG > 0 then 0.30 else 0.46) * pol), 0)).LookVector
		local kier = kier0:Lerp(kier1, bp).Unit
		local s = a * (1 - k)
		p = p:Lerp(q, s)
		cel = p + (cel - p).Unit:Lerp(kier, s).Unit * 20
	end
	return CFrame.lookAt(p, cel)
end

---------------------------------------------------------------- budowa
local ILE, LAMP = 8, 10 -- duszki, lampiony
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, duch = {}, lamp = {} }, M)
	s.pal = Mix.rzezba(dom, DaneP)
	for i = 1, ILE do s.duch[i] = Mix.rzezba(dom, if i % 2 == 1 then DaneDL else DaneDF) end
	for i = 1, LAMP do
		local r = Mix.rzezba(dom, DaneLa)
		local zbedny = r.k[if i % 2 == 1 then "PapierF" else "PapierL"]
		zbedny.m:Destroy()
		zbedny.m = nil
		s.lamp[i] = { r = r, papier = r.k[if i % 2 == 1 then "PapierL" else "PapierF"].m, jasno = -1 }
	end
	if GOL then s.olb = Mix.rzezba(dom, DaneO) end
	s.roj = Mix.roj(dom, 84, TONY, { obr = OS })
	s.kl = Mix.roj(dom, 44, TONY, { obr = OS })
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.lampaZ, s.lampaK = L.zaczep(sc.kotwica), L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- lampiony, potem światło z brzucha olbrzyma
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(206, 255, 150), 34, 0, false, s.lampaZ
	s.swiatlo = l
	l = l:Clone() -- światło od strony kamery: złoto i duszki mają w nocy swoje barwy
	l.Color, l.Range, l.Parent = RGB(240, 226, 255), 30, s.lampaK
	s.blaskK = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.kl:schowaj()
	self.pal:schowaj()
	for _, d in self.duch do d:schowaj() end
	for _, x in self.lamp do x.r:schowaj() end
	if self.olb then self.olb:schowaj() end
	self.swiatlo.Brightness, self.blaskK.Brightness = 0, 0
end

---------------------------------------------------------------- lampiony na sznurze: girlanda nad kotkiem → ogon parady → girlandy po bokach olbrzyma
local GF = 7.5 -- girlanda wisi tyle przed kotkiem
local GX0, GX1 = -11.0, 11.0 -- słupy
local ZAPAL = {} -- kolejność: od środka na boki
for i = 1, LAMP do ZAPAL[i] = 0.46 + 0.125 * (abs(i - 5.4) * 2 // 1) * 0.95 end
local function gx(i) return mix(GX0, GX1, (i - 0.5) / LAMP) end
local function girlanda(x) -- wysokość sznura
	local q = (x - (GX0 + GX1) / 2) / (GX1 - GX0) * 2
	return 8.6 + 2.6 * q * q
end
local function stoiG(t) return sprezyscie(udzial(0.10, 0.52, t)) * (1 - gladko(U1 - 0.05, U1 + 0.35, t)) end
function M:_lampion(i, t) -- → haczyk, kołysanie, skala, jasność
	local h = stoiG(min(t, U1 - 0.1)) -- słupy chowają się same, lampiony odlatują z góry
	local x0 = gx(i)
	local g = miejsceP(GF, x0, girlanda(x0) - 11.5 * (1 - min(1, h)) + (if h > 1 then (h - 1) * 4 else 0) + 0.10 * sin(2.6 * t + i))
	local jas = gladko(ZAPAL[i], ZAPAL[i] + 0.10, t)
	local sk = 1.18 * gladko(0.10, 0.3, t) * (1 + 0.35 * sin(pi * udzial(ZAPAL[i], ZAPAL[i] + 0.30, t)))
	local buja = 0.12 * sin(3.1 * t + 1.3 * i) + 0.5 * sin(9 * (t - ZAPAL[i])) * exp(-4 * max(0, t - ZAPAL[i])) * jas
	-- ogon: najpierw odrywają się lampiony najbliżej palankinu
	local nr = i
	local x = gladko(U1 - 0.10 + 0.030 * nr, U1 + 0.56 + 0.030 * nr, t)
	local p = g
	if x > 0 then
		local tt = min(t, PCHA)
		local cisza = 1 - 0.55 * gladko(KON, KON + 0.5, tt)
		local s = Parada.gdzie(min(tt, KON)) - (3.0 + 1.62 * nr) + (if t > KON then -1.2 * zryw(tt) else 0)
		local q = Parada.droga(s) + Y * (Parada.HB + 3.9 + 0.20 * nr + (0.62 * sin(0.95 * nr - 7.5 * tt) + 0.9 * abs(sin(pi * (Parada.krok(tt) - 0.10 * nr))) * (1 - 0.08 * nr)) * cisza)
		q += (Parada.kier(s):Cross(Y)) * (0.75 * sin(0.8 * nr - 5 * tt) * gladko(0, 4, nr))
		p = g:Lerp(q, x) + (Y * 4.5 - Parada.NI * (Parada.SG * 7)) * sin(pi * x) -- łukiem górą i drugą stroną, żeby nie zasłonić palankinu
		buja = mix(buja, 0.34 * sin(0.95 * nr - 7.5 * tt + 1), x)
		sk = mix(sk, 0.98, x)
	end
	if t > PCHA then
		local e = t - PCHA
		if GOL then
			local lewa = i <= 5
			local j = if lewa then i - 1 else i - 6
			local kon = BRAMA * V3((if lewa then -1 else 1) * (11.9 + 1.95 * j), 18.6 - 2.4 * sin(pi * (j + 0.4) / 4.8) + 0.3 * sin(2.4 * t + i), 1.5 - 0.3 * j)
			local y = gladko(0.10 + 0.05 * j, 0.85 + 0.05 * j, e)
			p = p:Lerp(kon, y) + Y * (3 * sin(pi * y))
			buja = mix(buja, 0.16 * sin(3 * t + i), y)
			sk = mix(sk, 1.35, y) * (1 - gladko(ZACH + 0.05 * j, ZACH + 0.4 + 0.05 * j, t))
		else -- gasną jeden po drugim i spadają
			local g0 = 0.16 + 0.07 * i
			jas *= 1 - gladko(g0, g0 + 0.10, e)
			local q = max(0, e - g0 - 0.15)
			local y = max(2.4, p.Y - 15 * q * q) + 0.7 * abs(sin(7 * q)) * exp(-3.5 * q) * gladko(0.4, 0.7, q)
			p = V3(p.X, y, p.Z) + (Parada.KK * -1 + Y * 0) * (0.8 * q)
			buja *= 1 - gladko(0.3, 0.9, q)
			sk *= 1 - gladko(1.5 + 0.06 * i, 1.9 + 0.06 * i, e)
		end
	end
	return p, buja, sk, jas
end
function M:_sznur(t)
	local kl, P = self.kl, {}
	for i, x in self.lamp do
		local p, buja, sk, jas = self:_lampion(i, t)
		P[i] = p
		if sk < 0.04 then x.r:schowaj() else
			local ku = (L.gdzieKamera() - p) * POZIOM
			x.r:ustaw(CF(p) * CFrame.lookAlong(ZERO, if ku.Magnitude > 0.1 then ku.Unit else BZ) * KAT(0, 0.35 * sin(1.7 * t + i), buja), sk)
			jas = math.round(jas * 12) / 12
			if x.jasno ~= jas then
				x.jasno = jas
				local q = 0.26 + 0.74 * jas
				x.papier.Color = Color3.new(q, q, q)
			end
		end
	end
	local function lina(a, b, zwis, n)
		local pop = a
		for j = 1, n do
			local s = j / n
			local q = a:Lerp(b, s) - Y * (zwis * 4 * s * (1 - s))
			local d = q - pop
			if d.Magnitude > 0.05 then
				kl:grupa(pop, CFrame.lookAlong(ZERO, d.Unit))
				kl:kostka(pop + d / 2, V3(0.17, 0.17, d.Magnitude + 0.06), 9)
			end
			pop = q
		end
	end
	local h = stoiG(t)
	if h > 0.03 then -- słupy z poprzeczką
		for z, x in { GX0, GX1 } do
			local y = girlanda(x) + 0.7 - 12 * (1 - min(1, h))
			kl:grupa(miejsceP(GF, x), CFrame.lookAlong(ZERO, Parada.KI))
			if y > 0.2 then
				kl:kostka(miejsceP(GF, x, y / 2), V3(0.7, y, 0.7), 8)
				kl:kostka(miejsceP(GF, x + (if z == 1 then 0.9 else -0.9), y - 0.5), V3(2.9, 0.5, 0.5), 8)
				kl:kostka(miejsceP(GF, x, y + 0.2), V3(1.0, 0.4, 1.0), 7)
			end
		end
		if t < U1 - 0.08 then
			lina(miejsceP(GF, GX0, girlanda(GX0) - 12 * (1 - min(1, h))), P[1], 0.1, 1)
			lina(P[LAMP], miejsceP(GF, GX1, girlanda(GX1) - 12 * (1 - min(1, h))), 0.1, 1)
		end
	end
	if t > U1 + 0.6 and t < PCHA + 0.1 then lina(Parada.pal(t) * V3(0, 2.6, 2.6), P[1], 0.3, 2) end
	local kon = if GOL then ZACH + 0.1 else PCHA + 0.3
	if t < kon and t > 0.15 then
		for i = 1, LAMP - 1 do
			if not (GOL and i == 5 and t > PCHA + 0.12) and (P[i] - P[i + 1]).Magnitude < 9 then lina(P[i], P[i + 1], 0.28, 2) end
		end
	end
end

---------------------------------------------------------------- duszki
local SPOT = { { 3.2, 5.2 }, { 4.4, -4.6 }, { 5.6, 8.6 }, { 3.0, -7.4 }, { 5.6, 3.0 }, { 6.0, -2.6 }, { 1.2, 8.4 }, { 1.6, -5.0 } } -- gdzie wychylają się spod murawy: przód, prawo
-- miejsce przy drągu: z której strony (1 = bliżej kamery), wzdłuż
local DRAG = { { 1, -3.6 }, { -1, -3.5 }, { -1, 0.1 }, { 1, 3.7 }, { -1, 3.7 }, { 0, 5.6 } } -- od strony kamery zostaje okno na piłkę; ostatni pcha z tyłu
local function wyskok(i) return 0.58 + 0.13 * i end
function M:_duch(i, t)
	local G, KI, SG = Parada.G, Parada.KI, Parada.SG
	local pal, w = Parada.pal(t)
	local faza = 2.1 * i
	-- 1. zapowiedź: najpierw wychylają się same oczy, potem wyskakuje cały
	local t0 = wyskok(i)
	local wyn = 1.5 * gladko(t0, t0 + 0.24, t) + 3.7 * sprezyscie(udzial(t0 + 0.36, t0 + 0.72, t))
	local sp = miejsceP(SPOT[i][1], SPOT[i][2], -2.7 + wyn + 0.25 * sin(4 * t + faza) * gladko(t0 + 0.7, t0 + 1, t))
	local cf = CF(sp) * CFrame.lookAlong(ZERO, -KI) * KAT(0, 0.30 * sin(5 * t + faza), 0.12 * sin(6 * t + faza)) * KAT(0, TAU * gladko(t0 + 0.36, t0 + 0.80, t), 0)
	local sk = 1.0
	local rece, macha = 0.9 + 0.5 * sin(9 * t + faza), 0.5 * sin(9 * t + faza)
	local ogon = 0.35
	-- 2. przy palankinie
	local x = gladko(2.22 + 0.03 * i, 2.74 + 0.03 * i, t)
	if x > 0 then
		local q
		local kr = Parada.krok(t)
		local bieg = gladko(RUSZA, RUSZA + 0.35, t) * (1 - gladko(KON - 0.05, KON + 0.1, t))
		local z = if t > KON then zryw(t) else 0
		local yaw = -SG * mix(2.5, 0.9, gladko(ZLAP - 0.12, ZLAP + 0.25, t)) -- czekają buzią do kotka, w drodze patrzą w bok, do kamery
		if i <= 6 then
			local d = DRAG[i]
			local dz = d[2] + (if d[2] < -2 then 1.5 * gladko(KON - 0.2, KON + 0.05, t) else 0) -- w siłowaniu przednie duszki robią miejsce piłce
			q = pal * CF(SG * d[1] * 3.35, -2.0 + 0.22 * sin(TAU * kr + faza) * bieg, dz - 0.25 * z) * KAT(-0.36 * bieg - 0.30 * z, yaw * (if d[1] < 0 then 0.8 else 1), 0.10 * sin(pi * kr + faza))
			rece = mix(rece, 0.55 + 0.25 * z, x)
			macha *= 1 - x
		elseif i == 7 then -- prowadzi: tańczy z przodu nad drogą, w siłowaniu skacze nad dachem
			local s = Parada.gdzie(min(t, KON)) + 6.4 * (1 - gladko(KON - 0.55, KON - 0.05, t)) - 1.0
			q = CF(Parada.droga(s) + Y * (mix(4.6, Parada.HB + 6.4, gladko(KON - 0.55, KON, t)) + 1.2 * abs(sin(pi * kr + 0.6)))) * CFrame.lookAlong(ZERO, Parada.kier(s)) * KAT(0, yaw * 1.5, 0.30 * sin(pi * kr))
			rece = mix(rece, 1.5 + 0.8 * sin(TAU * kr), x)
		else -- spóźniony: goni na końcu i wymachuje łapkami
			local s = Parada.gdzie(min(max(RUSZA, t - 0.10), KON)) - 7.4 - 1.2 * sin(pi * udzial(RUSZA, 4.7, t)) + 1.0 * gladko(KON, KON + 0.4, t)
			q = CF(Parada.droga(s) + Y * (2.5 + 0.9 * abs(sin(1.2 * pi * kr + 1)))) * CFrame.lookAlong(ZERO, Parada.kier(s)) * KAT(-0.45 * bieg, yaw, 0.2 * sin(2 * pi * kr))
			rece = mix(rece, 1.7 + 0.9 * sin(4 * pi * kr), x)
		end
		cf = cf:Lerp(q, x) + Y * (1.8 * sin(pi * x))
		ogon = mix(ogon, 0.35 + 0.75 * bieg + 0.35 * z, x)
	end
	-- 3. wynik
	local e = t - PCHA
	if e > 0 then
		if GOL then
			if i >= 5 then -- cztery wiwatują przy olbrzymie, cztery zostają przy palankinie
				local C = { V3(-3.6 * Parada.BOK, 20.2, -1.5), V3(-13.6 * Parada.BOK, 5.0, 5.5), V3(-17.5 * Parada.BOK, 8.4, 2.5), V3(4.0 * Parada.BOK, 20.2, -1.5) }
				local kam = BZ * cos(Parada.PSI) + BX * sin(Parada.PSI)
				local h = abs(sin(5.6 * (e - 0.95) + faza))
				local kon = CF(BRAMA * C[i - 4] + Y * (1.5 * h)) * CFrame.lookAlong(ZERO, kam) * KAT(0, 0.3 * sin(3 * t + faza), 0.25 * sin(5.6 * e + faza))
				local y = gladko(0.35 + 0.08 * (i - 5), 1.15 + 0.08 * (i - 5), e)
				cf = cf:Lerp(kon, y) + Y * (3.5 * sin(pi * y))
				rece = mix(rece, 1.8 + 0.7 * sin(11 * t + faza), y)
				sk = 1 + 0.45 * y
			end
			sk *= 1 - gladko(ZACH + 0.03 * i, ZACH + 0.35 + 0.03 * i, t)
		else -- podskakują ze strachu, dają nura pod ziemię; dwa wyglądają nieśmiało przy kotku
			local h0 = 0.04 * i
			local x = gladko(0.05 + h0, 0.95 + h0, e)
			local a = i / ILE * TAU
			local c0 = Parada.PK0 - Parada.KK * 8.8
			local nur = c0 + V3(cos(a) * 6.4, 0, sin(a) * 6.4)
			local p = cf.Position:Lerp(nur, x)
			p = V3(p.X, mix(cf.Position.Y, -3.2, x ^ 2) + 5.0 * sin(pi * x ^ 0.8), p.Z)
			cf = CF(p) * cf.Rotation * KAT(-2.6 * gladko(0.45, 1, x), 5 * x, 0)
			rece = mix(rece, 2.4 + 0.5 * sin(30 * t), gladko(0, 0.15, e))
			if e > 1.25 then
				local wych = sprezyscie(udzial(1.25 + 0.06 * i, 1.6 + 0.06 * i, e)) * (1 - gladko(2.35, 2.6, e))
				local kam = (L.gdzieKamera() - nur) * POZIOM
				cf = CF(nur + Y * (-3.0 + 2.35 * wych)) * CFrame.lookAlong(ZERO, kam.Unit) * KAT(0, 0.5 * sin(3 * t + faza), 0)
				rece = 0.4
			end
			if e > 2.65 then sk = 0 end
		end
	end
	if t < t0 or sk < 0.04 then return self.duch[i]:schowaj() end
	local f = sin(8 * t + faza)
	self.duch[i]:ustaw(cf, sk, {
		RekaL = KAT(rece + macha, 0, 0.25),
		RekaP = KAT(rece - macha, 0, -0.25),
		Ogon1 = KAT(ogon + 0.16 * f, 0.25 * sin(6 * t + faza), 0),
		Ogon2 = KAT(ogon * 0.9 + 0.25 * sin(8 * t + faza - 1), 0.4 * sin(6 * t + faza - 0.8), 0),
	})
	return cf
end

---------------------------------------------------------------- palankin
function M:_palankin(t)
	local cf, w, h = Parada.pal(t)
	if t < WSTAJE or w < 0.04 then return self.pal:schowaj() end
	local kr = Parada.krok(t)
	local poz, e = {}, t - PCHA
	for i = 1, 4 do
		local f = 0.55 * sin(TAU * kr + 1.2 * i) + 0.15 * sin(5 * t + i)
		poz["Fredzel" .. i] = KAT(f + 0.4 * gladko(RUSZA, RUSZA + 0.3, t) * (1 - gladko(KON - 0.1, KON, t)), 0, 0.5 * f)
	end
	local od = if t < KON then t - ZLAP else t - KON
	local dach = if od > 0 then 0.35 * exp(-6 * od) * abs(sin(14 * od)) else 0
	if not GOL and e > 0 then -- dach podskakuje i siada krzywo
		local q = udzial(0, 0.62, e)
		poz.Dach = CF(0.7 * q * Parada.SG, 2.6 * sin(pi * q) - 0.25 * q, 0) * KAT(0.10 * q, 0.35 * q, -0.24 * q * Parada.SG)
	else
		poz.Dach = CF(0, dach + 0.12 * h, 0)
	end
	self.pal:ustaw(cf, w, poz)
end

---------------------------------------------------------------- olbrzym (gol)
function M:_olbrzym(t)
	if not GOL then return end
	if t < DUCH0 or t > ZACH + 0.95 then return self.olb:schowaj() end
	local e = t - DUCH1
	local w = udzial(DUCH0, DUCH1 - 0.12, t)
	local y = mix(-23, 3.4, wyjscie(w, 3)) - 3.4 * gladko(DUCH1 - 0.16, DUCH1, t) -- wyrasta zza bramki, zawisa i opada na nią
	local z = -13.5 * (1 - gladko(DUCH1 - 0.30, DUCH1 - 0.02, t))
	local gn = if e > 0 then 0.10 * exp(-5 * e) * cos(13 * e) else 0 -- przysiada po połknięciu
	local x = gladko(ZACH, ZACH + 0.85, t)
	y -= 27 * x
	z -= 6 * x
	local oddech = 0.012 * sin(3.4 * t)
	local s = 1 + oddech
	local rece = 0.35 * sin(5.6 * (e - 0.1)) * gladko(0.2, 0.5, e)
	local jas = gladko(JASNO, JASNO + 0.34, t) * (1 - x)
	jas *= 1 - 0.10 * sin(5.6 * t)
	self.olb:ustaw(BRAMA * CF(0, y - 1.4 * max(0, gn), z) * KAT(0, pi, 0) * KAT(-0.10 * (1 - gladko(DUCH1 - 0.2, DUCH1, t)) - 0.6 * gn, 0, 0.018 * sin(2.8 * t)), s, {
		RekaL = CF(0, 0, 0) * KAT(0, 0, 0.45 - 0.9 * gladko(DUCH1 - 0.4, DUCH1, t) + 0.7 * gladko(0.1, 0.45, e) + rece),
		RekaP = CF(0, 0, 0) * KAT(0, 0, -0.45 + 0.9 * gladko(DUCH1 - 0.4, DUCH1, t) - 0.7 * gladko(0.1, 0.45, e) + rece),
		Jezyk = CF(0, 0, 9 * (1 - gladko(DUCH1 + 0.02, DUCH1 + 0.34, t))),
		Oczy = CF(0, 0.25 * abs(sin(5.6 * e)) * gladko(0.2, 0.5, e), 0),
	})
	local q = math.round((0.20 + 0.80 * jas) * 24) / 24
	if self.jasnoO ~= q then
		self.jasnoO = q
		self.olb.k.Wnetrze.m.Color = Color3.new(q, q, q)
	end
	-- z buzi wypływają świetliki, a po murawie rozchodzi się blask
	local roj = self.roj
	if e > 0 and jas > 0.03 then
		roj:grupa(BRAMA.Position, BRAMA.Rotation)
		for i = 1, 26 do
			local a, b, c = los(i, 11), los(i, 12), los(i, 13)
			local v = (0.42 * t * (0.7 + 0.6 * a) + b) % 1
			local pp = BRAMA * V3((c - 0.5) * (15 + 12 * v) + 0.8 * sin(3 * t + i), 1.0 + 7 * a * (1 - v) + 11 * v * v, 1.5 + 6.5 * v * (0.5 + a))
			roj:kostka(pp, 0.55 * jas * sin(pi * v) * (0.6 + 0.7 * b), 1 + i % 4)
		end
	end
	local f = wyjscie(udzial(DUCH1, DUCH1 + 0.6, t), 3)
	if f > 0 and f < 1 then
		for i = 1, 16 do
			local a = mix(-1.35, 1.35, (i - 0.5) / 16)
			roj:grupa(BRAMA.Position, BRAMA.Rotation)
			roj:kostka(BRAMA * V3(sin(a) * (10 + 8 * f), 0.4, 1 + cos(a) * (1 + 9 * f)), 1.1 * (1 - f) + 0.1, 2 + i % 4)
		end
	end
end

---------------------------------------------------------------- reszta
local UDERZENIA = { -- chwila, miejsce (scena), oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.0, 10, F * 4 + Y * 2 },
	{ KON, PK, BZ + Y * 0.25, 5.6, 14, BZ * 2.6 + Y * 2 },
	{ if GOL then PCHA else 99, PK, BZ + Y * 0.2, 5.5, 14, BZ * -3 + Y },
}
function M:_naMiejscu(t)
	local roj = self.roj
	self:_sznur(t)
	self:_palankin(t)
	for i = 1, ILE do
		local cf = self:_duch(i, t)
		if cf and t > RUSZA + 0.1 and t < KON then -- drobne płatki światła za ogonkami
			for j = 1, 3 do
				local v = (2.4 * t + j / 3 + los(i, 2)) % 1
				local t0 = t - 0.26 * v
				local d = Parada.gdzie(t) - Parada.gdzie(t0)
				local p = cf * V3(0, -2.0, 0.8) - Parada.kier(Parada.gdzie(t)) * d + Y * (0.6 * sin(9 * v + i))
				roj:grupa(p)
				roj:kostka(p, 0.42 * (1 - v) * gladko(0, 0.15, v), if i % 2 == 1 then 2 + j % 2 else 4 + j % 2)
			end
		end
		local e = t - wyskok(i) - 0.36 -- wyskakuje spod murawy
		if e > 0 and e < 0.8 then Mix.wybuch(roj, 5, miejsceP(SPOT[i][1], SPOT[i][2], 0.3), e, { zas = 1.9, zyc = 0.5, bok = 0.40, kier = Y * 1.6, ziarno = i, ton = if i % 2 == 1 then { 2, 3 } else { 4, 5 } }) end
	end
	self:_olbrzym(t)
	-- krąg światła, z którego wyskakuje palankin; potem krąg pod każdym krokiem parady
	local e = t - WSTAJE + 0.12
	if e > 0 and e < 0.8 then
		local c = Parada.droga(Parada.S0) + Y * 0.3
		Mix.pierscien(roj, 20, CF(c), 4.6 * wyjscie(min(1, e / 0.5), 3), 0.75 * (1 - gladko(0.4, 0.8, e)), function(_, j) return 2 + j % 4 end, { kat = 4, faza = t })
	end
	if t > RUSZA and t < KON then
		local kr = Parada.krok(t)
		local n = kr // 1
		if n >= 1 then
			local t0 = RUSZA + (KON - RUSZA) * (n / Parada.KROKI) ^ (1 / 1.3)
			local x = (t - t0) / 0.28
			if x > 0 and x < 1 then Mix.pierscien(roj, 14, CF(Parada.droga(Parada.gdzie(t0)) + Y * 0.25), 2 + 3.4 * wyjscie(x, 3), 0.62 * (1 - x ^ 2), function(_, j) return (if n % 2 == 0 then 2 else 4) + j % 2 end, { kat = 4 }) end
		end
	end
	local pk = PK
	for i, s in PCHNIECIA do Mix.wybuch(roj, 12, pk + Y * 0.3, t - s, { zas = 4, zyc = 0.8, bok = 0.42, spad = 6, kier = -Parada.KK * 1.6 + Y * 1.8, ziarno = 50 + i, ton = { 2, 4, 3, 5 } }) end
	if not GOL then Mix.klab(self.kl, 12, Parada.PK0 - Parada.KK * 9.2 + Y * 0.8, 3.0, (t - PCHA - 0.50) / 0.8, 5, { 4, 5, 6 }) end
	e = t - ZNIKA - 0.05
	if e > 0 and e < 0.9 then Mix.wybuch(roj, 22, Parada.pal(ZNIKA).Position, e, { zas = 4, zyc = 0.65, bok = 0.55, spad = 2, kier = Y * 2, ziarno = 21, ton = { 2, 4, 7, 5 } }) end
end
function M:ustaw(t, r)
	local d2 = t - TE
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.26 * min(1, d2 * 12) * exp(-2.4 * d2) else 0, d2 * 15)
	br:swiec(if d2 >= 0 then 0.35 * gladko(0.3, 0.6, d2) * (1 - gladko(2.2, 3.0, d2)) else 0, TONY[4])
	roj:zacznij()
	kl:zacznij()
	L.naBoisku(function() self:_naMiejscu(t) end)
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.1 then
			local x = e / 0.45
			if x < 1 then Mix.pierscien(roj, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.60 * (1 - gladko(0.35, 1, x)), function(_, j) return j % 4 + 1 end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.75, bok = 0.46, kier = z[6], ziarno = i, ton = { 2, 4, 1, 5 } })
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), 1 + i % 4)
			end
		end
	end
	roj:skoncz()
	kl:skoncz()
	-- światła
	local kam, c, bs, b2 = L.gdzieKamera(), nil, 0, 0
	if t < RUSZA then
		c, bs = miejsceP(4.5, 0.5, 5.5), 1.5 * gladko(0.45, 1.4, t)
	elseif not GOL or t < DUCH1 then
		c = Parada.pal(t).Position + Y * 3.4 - Parada.kier(Parada.gdzie(t)) * 4
		bs = 1.2 * (1 - gladko(ZNIKA, ZNIKA + 0.3, t)) * (if GOL then 1 else 1 - 0.8 * gladko(PCHA + 0.2, PCHA + 0.9, t))
	else
		c, bs = BRAMA * V3(0, 5, 3.5), 2.2 * gladko(JASNO, JASNO + 0.3, t) * (1 - gladko(ZACH, ZACH + 0.5, t))
	end
	self.lampaZ.CFrame, self.swiatlo.Brightness = CF(c), bs
	if t > WSTAJE then
		local z = Parada.pal(t).Position
		self.lampaK.CFrame = CF(z + (kam - z).Unit * 9)
		b2 = 1.0 * gladko(WSTAJE, WSTAJE + 0.3, t) * (1 - gladko(ZNIKA, ZNIKA + 0.3, t))
	end
	self.blaskK.Brightness = b2
end

function M:sila(t)
	local s = 0.28 * gladko(0.4, 1.4, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { ZLAP, 0.4, 5 }, { KON, 0.5, 6 }, { JASNO + 0.2, 0.75, 1.4 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
