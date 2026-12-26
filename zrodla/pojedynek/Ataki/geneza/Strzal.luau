--!native
--!optimize 2
-- STRZAŁ „GENESIS PAW” (SECRET): kosmiczny kot, który stworzył świat, bawi się piłką. Z góry spływa gwiezdna czerń, nad boiskiem powoli otwiera się
-- para olbrzymich złotych oczu. Kotek unosi łapy, piłka płynie w górę w złotym pierścieniu, a z nieba schodzi ogromna łapa z gwiazd i LEKKO ją trąca, jak kłębek.
-- Za piłką rodzą się gwiazdy, w połowie drogi łapa pacnie ją jeszcze raz i razem z nią napiera na obronę.
-- Gol: jedno pacnięcie i w bramce rozkwita galaktyka spiralna, oczy śmieją się, na niebie widać całą głowę kota, a łapa macha jak maneki-neko.
-- Obrona: oczy robią się okrągłe ze zdziwienia, łapa cofa się, macha „pa pa” i niebo zasypia.
-- Rzeźby: modele/skille/geneza.py, niebo: KopulaGenezy.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
-- Oczy, pyszczek i machająca łapa stoją „w nieskończoności”: w stałym miejscu kadru (kierunek od kamery), dlatego wyglądają na większe niż cały stadion.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kopula = require(script.Parent.KopulaGenezy)
local DaneL = require(script.Parent.DaneLapyNieba)
local DaneO = require(script.Parent.DaneOczuNieba)
local DaneP = require(script.Parent.DanePyskaNieba)
local DaneG = require(script.Parent.DaneGalaktyki)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 kremowa biel, 2 jasne złoto, 3 złoto, 4 bursztyn, 5 róż, 6 fiolet, 7 błękit
local TONY = { RGB(255, 246, 214), RGB(255, 222, 120), RGB(255, 188, 56), RGB(232, 128, 34), RGB(255, 134, 196), RGB(168, 92, 248), RGB(110, 160, 255) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local NOC0, NOC1 = 0.40, 1.35 -- czerń spływa z góry
local OKO0, OKO1 = 1.10, 2.30 -- oczy otwierają się powoli
local UNOSI0, UNOSI1 = 1.45, 2.55 -- piłka płynie w górę
local WYS = 7.6 -- jak wysoko czeka na łapę
local PAC2 = 4.28 -- drugie pacnięcie, w locie
local SPI0, SPI1 = if GOL then 13.75 else 12.62, if GOL then 14.7 else 13.55 -- oczy zasypiają, czerń odpływa w górę (po obronie dzień wraca już od 12,9)
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki
-- Droga od kopnięcia do obrony jest policzona od razu NA BOISKU (tor), więc łapa trafia w piłkę z każdego miejsca strzału.
-- init.luau chce piłkę w układzie sceny, dlatego doSceny() odwraca przełożenie z Klocki.luau (te same liczby 0,16 i 0,86).
local mA, mD = CFrame.identity, (PK - B0):Dot(F)
local function przeloz(p)
	local x = max(0, min(1, ((p - B0):Dot(F) / mD - 0.16) / 0.70))
	return (mA * p):Lerp(p, x * x * (3 - 2 * x))
end
local function doSceny(q)
	local p, bl = q, przeloz(q) - q
	if bl.Magnitude < 1e-3 then return q end
	local naj, np = bl.Magnitude, p
	for _, start in { q, mA:Inverse() * q, q:Lerp(mA:Inverse() * q, 0.5) } do -- Newton w poziomie; wysokość się nie zmienia
		p = start
		for _ = 1, 10 do
			local e = przeloz(p) - q
			if e.Magnitude < naj then naj, np = e.Magnitude, p end
			if naj < 1e-3 then return np end
			local a, b = (przeloz(p + V3(0.01, 0, 0)) - q - e) * 100, (przeloz(p + V3(0, 0, 0.01)) - q - e) * 100
			local w = a.X * b.Z - b.X * a.Z
			if abs(w) < 0.05 then break end
			local r = V3((e.X * b.Z - b.X * e.Z) / w, 0, (a.X * e.Z - e.X * a.Z) / w)
			p -= if r.Magnitude > 12 then r.Unit * 12 else r
		end
	end
	return np
end
local tor -- tor(t): środek piłki na boisku od U1 do KON (ustawMiejsce)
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
local function zryw(t) -- 0–1: łapa właśnie napiera
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
local function unies(t) return gladko(UNOSI0, UNOSI1, t) end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- leży, unosi się i czeka, lekko się kołysząc
		local u = unies(t)
		return V3(B0.X, mix(RP, WYS, u) + 0.14 * sin(3.4 * (t - UNOSI1)) * u * (1 - gladko(U1 - 0.2, U1, t)), B0.Z)
	elseif t <= KON then
		return doSceny(tor(t))
	elseif t <= PCHA then
		return PK + BX * (0.03 * sin(t * 47)) + Y * (0.03 * sin(t * 41 + 1)) - BZ * (0.06 * sin(t * 17) + 0.18 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.25) + Y * (0.9 * sin(pi * udzial(PCHA, TE, t))) end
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
	then { { 0, 0 }, { UNOSI0, 0 }, { U1, 1.6 }, { PAC2, 6 }, { KON, 11 }, { PCHA, 13 }, { TE, 22 }, { TE + 0.25, 24 }, { TE + 1.4, 23 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { UNOSI0, 0 }, { U1, 1.6 }, { PAC2, 6 }, { KON, 11 }, { PCHA, 13 }, { Czas.LAP, 15 }, { Czas.RZUT, 15 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.10 }, { PAC2, 0.10 }, { KON, 0.45 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.22 }, { TE + 0.03, 0.55 } } else { { PCHA, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce strzału
local S, KIER, PRAWO = B0 * POZIOM, F, F:Cross(Y) -- (na boisku) piłka przed kopnięciem, kierunek strzału, prawa strona
local OSP = (F - Y).Unit -- kierunek pierwszego pacnięcia
local OSB, OSK = F, BRAMA.LookVector -- kierunek, w którym łapa pcha piłkę w siłowaniu
local PSI = 0.5
local function ustawMiejsce(psi, s, kier)
	PSI, S, KIER, PRAWO = psi, s, kier, kier:Cross(Y)
	OSP = (KIER * 0.34 - Y * 0.66 - PRAWO * 0.60).Unit -- z góry, z drugiej strony piłki niż kamera: łapa jej nie zasłania
	local wglab = -(BZ * cos(psi) + BX * sin(psi)) -- tak patrzy kamera pod bramką
	local pr = wglab:Cross(Y)
	OSK = wglab
	OSB = (wglab * 0.36 + pr * 0.16 - Y * 0.92).Unit
	local a = S + Y * WYS
	local dal = (PK - a) * POZIOM
	local dr = { { U1, 0 }, { U1 + 0.12, 0.07 }, { 3.70, 0.36 }, { PAC2, 0.66 }, { PAC2 + 0.14, 0.71 }, { KON, 1 } }
	local wy = { { U1, WYS }, { 3.55, WYS + 3.6 }, { 3.95, WYS + 4.0 }, { PAC2, PK.Y + 4.4 }, { PAC2 + 0.30, PK.Y + 3.0 }, { KON, PK.Y } }
	local bok = min(3.2, 0.10 * dal.Magnitude)
	function tor(t)
		local x = klucze(dr, t, 2)
		return a * POZIOM + dal * x - PRAWO * (bok * sin(pi * x) * (1 - 0.4 * x)) + Y * klucze(wy, t, 2)
	end
end
ustawMiejsce(0.5, B0 * POZIOM, F)
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	mA = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6), (mA * B0) * POZIOM, kier)
end

---------------------------------------------------------------- kamera (haczyk w init.luau): nisko za kotkiem, dużo nieba; po golu odjeżdża i unosi wzrok
local function miekko(x, e) return 0.5 * (x + sqrt(x * x + e)) end -- łagodne max(0, x)
function M.ujecie(t, cf, pil, pol) -- pil: piłka na boisku; pol: połowa szerokości kadru na jednostkę głębi
	local a = gladko(0.05, 0.95, t) * (1 - gladko(U1 + 0.10, 3.85, t))
	local s = gladko(U1 + 0.05, U1 + 0.35, t) * (1 - gladko(KON - 0.35, KON, t))
	if s > 0 then -- kamera nie wyprzedza piłki
		local tyl = -(cf.LookVector * POZIOM).Unit
		cf += tyl * (miekko(15 + tyl:Dot(pil - cf.Position), 1) * s)
	end
	if a > 0 then -- z lewej strony, trochę z boku: piłka wisi obok kotka, a łapa schodzi zza niego
		local x = pol / 0.70
		local p = S - KIER * mix(19, 17.5, gladko(1, 3, t)) - PRAWO * (13.5 * x) + Y * mix(4.2, 3.8, gladko(1, 2.4, t))
		local yaw = mix(rad(25), rad(35), gladko(2.50, U1 - 0.05, t)) - rad(9) * gladko(U1, U1 + 0.3, t)
		cf = cf:Lerp(CFrame.lookAlong(p, KIER) * KAT(0, -yaw, 0) * KAT(rad(9.5), 0, 0), a)
	end
	if s > 0 then -- piłka zostaje w lewej części kadru: z prawej wjeżdża plansza bramkarza
		local q = cf:PointToObjectSpace(pil)
		local x = q.X / max(1, -q.Z) / pol
		cf *= KAT(0, -math.atan((miekko(x + 0.16, 0.004) - miekko(-0.60 - x, 0.004)) * pol) * s, 0)
		q = cf:PointToObjectSpace(pil)
		local y = q.Y / max(1, -q.Z) / 0.394
		cf *= KAT(math.atan((miekko(y - 0.35, 0.004) - miekko(-0.35 - y, 0.004)) * 0.394) * s, 0, 0)
	end
	if GOL then
		local b = gladko(TE - 0.15, TE + 0.75, t) * (1 - gladko(14.0, 15.1, t))
		if b > 0 then
			local tyl = -(cf.LookVector * POZIOM).Unit
			cf = CFrame.lookAt(cf.Position + tyl * (8 * b) - Y * (1.4 * b), cf.Position + cf.LookVector * 20 + Y * (5.4 * b))
			local q = cf:PointToObjectSpace(BRAMA.Position) -- bramka z galaktyką po lewej, głowa kota po prawej, z każdego miejsca strzału
			cf *= KAT(0, -math.atan(q.X / max(1, -q.Z) + 0.30 * pol) * b, 0)
		end
	end
	return cf
end

---------------------------------------------------------------- niebo: gdzie w kadrze są oczy
-- czas, x, y (część połowy kadru od środka), wielkość (szerokość oka na 75 studów)
local GDZIE = {
	{ 1.0, 0.52, 0.40, 15 }, { 2.45, 0.50, 0.46, 18.5 }, { U1 - 0.10, -0.30, 0.50, 20 }, { 3.55, -0.32, 0.54, 17 }, { KON, -0.16, 0.60, 15 }, { 5.6, 0.06, 0.64, 9.5 }, { PCHA - 0.4, 0.06, 0.64, 9.5 },
}
for _, w in if GOL then { { TE + 0.1, 0.16, 0.60, 12 }, { TE + 0.9, 0.56, 0.36, 11.5 }, { 14.6, 0.56, 0.40, 11.5 } } else { { PCHA + 0.5, 0.46, 0.50, 11 }, { SPI0, 0.46, 0.48, 9.5 }, { 14.8, 0.46, 0.55, 9.5 } } do table.insert(GDZIE, w) end
local MRUGA = { 4.62, 7.0, 9.2 } -- krótkie mrugnięcia
local function otwarte(t) -- 0–1: jak szeroko otwarte są oczy
	local o = 0.34 * gladko(OKO0, OKO0 + 0.45, t) + 0.66 * gladko(OKO0 + 0.5, OKO1, t)
	for _, m in MRUGA do o *= 1 - 0.94 * gladko(m - 0.08, m, t) * (1 - gladko(m + 0.04, m + 0.18, t)) end
	if GOL then return o * (1 - gladko(TE + 0.42, TE + 0.60, t)) end
	o *= 1 + 0.10 * gladko(PCHA, PCHA + 0.15, t) * (1 - gladko(PCHA + 0.7, PCHA + 1.1, t))
	return o * (1 - 0.40 * gladko(PCHA + 1.0, PCHA + 1.4, t)) * (1 - gladko(SPI0 - 0.15, SPI1 - 0.4, t))
end
local ZREN = { { 0, 0.42 }, { 2.35, 0.42 }, { 2.62, 1.05 }, { U1, 1.25 }, { U1 + 0.12, 0.62 }, { 3.7, 0.80 }, { PAC2, 1.15 }, { KON, 0.55 }, { PCHA - 0.4, 0.60 }, { PCHA, 1.2 } } -- źrenica: szparka … okrągła, gdy chce się bawić
for _, w in if GOL then { { 20, 1.2 } } else { { PCHA + 0.2, 1.3 }, { PCHA + 1.0, 1.3 }, { PCHA + 1.5, 0.8 }, { 20, 0.8 } } do table.insert(ZREN, w) end

---------------------------------------------------------------- łapa: czas, ile studów brakuje do piłki, zgięcie palców, zgięcie nadgarstka (stopnie), wielkość
local LAPA1 = { { 2.10, 26, 10, 10, 1.1 }, { 2.62, 3.4, -14, 26, 1.1 }, { 2.80, 3.0, 4, 20, 1.1 }, { 2.97, 4.6, -20, 44, 1.1 }, { U1, 0, 14, 12, 1.1 }, { U1 + 0.10, -1.0, 30, 4, 1.1 }, { 3.40, 3.0, 8, 14, 1.1 }, { 3.85, 30, 0, 20, 1.1 } }
local LAPA2 = { { 3.86, 30, -10, 30, 0.78 }, { PAC2 - 0.12, 4.0, -22, 44, 0.78 }, { PAC2, 0, 12, 14, 0.78 }, { PAC2 + 0.10, -0.6, 28, 6, 0.78 }, { PAC2 + 0.28, 1.6, 0, 20, 0.45 }, { KON, 0, 16, 14, 0.44 }, { 5.4, 0, 14, 18, 0.40 } }
for _, w in PCHNIECIA do
	table.insert(LAPA2, { w - 0.35, 0.9, 0, 26, 0.40 })
	table.insert(LAPA2, { w, -0.25, 30, 8, 0.40 })
	table.insert(LAPA2, { w + 0.35, 0, 14, 18, 0.40 })
end
for _, w in if GOL then { { PCHA - 0.16, 5.0, -22, 46, 0.45 }, { PCHA, 0, 14, 10, 0.45 }, { PCHA + 0.10, -1.2, 32, 2, 0.45 }, { TE + 0.05, 2.5, 6, 14, 0.45 }, { TE + 0.55, 30, 0, 20, 0.45 } }
	else { { PCHA, 0, 14, 18, 0.40 }, { PCHA + 0.22, 2.2, -16, 30, 0.40 }, { PCHA + 0.36, 2.6, 0, 26, 0.40 }, { PCHA + 0.62, 24, 0, 20, 0.40 } } do table.insert(LAPA2, w) end
local MDAL = if GOL then 42 else 38 -- jak daleko od kamery macha łapa
local MACHA0, MACHA1 = if GOL then TE + 0.55 else PCHA + 0.62, if GOL then 13.75 else 12.62

---------------------------------------------------------------- budowa
local GWIAZD = 16
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, cz = {} }, M)
	local function rzecz(n, m)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.cz[n] = { m = m, b = m.Size, wl = false }
		return s.cz[n]
	end
	rzecz("Niebo", Kopula.nowa())
	for _, n in { "OkoL", "OkoP" } do rzecz(n, Mix.czesc(DaneO, n):Clone()) end
	for _, n in { "Zrenica", "Blik", "Usmiech" } do
		rzecz(n .. "L", Mix.czesc(DaneO, n):Clone())
		rzecz(n .. "P", Mix.czesc(DaneO, n):Clone())
	end
	rzecz("Pysk", Mix.czesc(DaneP, "Pysk"):Clone())
	if GOL then for _, n in { "Ramiona", "Rdzen" } do rzecz(n, Mix.czesc(DaneG, n):Clone()) end end
	s.lapa = Mix.rzezba(dom, DaneL)
	s.roj = Mix.roj(dom, 100, TONY, { obr = OS })
	s.gw = Mix.roj(dom, 40, TONY, { wzor = "krzyz" })
	for _, r in { s.roj, s.gw } do -- małe kostki maleją do zera na drodze między kamerą i piłką: piłkę widać zawsze
		local dawna = r.kostka
		function r.kostka(x, p, bok, ton)
			local c = if s.pil then s:_czysto(L.P(p)) else 1
			if c > 0.05 and bok * c > 0.03 then dawna(x, p, bok * c, ton) end
		end
	end
	s.swiatla = {}
	for i, n in { "piłka", "łapa" } do
		local z = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Name, l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = n, RGB(255, 206, 120), if i == 1 then 22 else 40, 0, false, z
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
	if gl > D_ + 0.4 or gl < 0.5 then return 1 end
	return gladko(RP + 0.15, RP + 1.05, (p - k - u * gl).Magnitude * D_ / gl)
end
function M:_poloz(n, rozm, cf)
	local k = self.cz[n]
	if not k then return end
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = k.b * rozm
	L.stan(k.m, cf)
end
function M:schowaj()
	for _, r in { self.roj, self.gw, self.lapa } do r:schowaj() end
	for n in self.cz do self:_poloz(n) end
	for _, x in self.swiatla do x.l.Brightness = 0 end
end

---------------------------------------------------------------- jedna klatka: wszystko na boisku
-- Łapa: C = gdzie dotyka, os = kierunek palców, grz = gdzie patrzy grzbiet; palce i nadgarstek w stopniach (dodatnie: palce zwijają się ku poduszkom)
function M:_lapa(C, os, grz, sk, palce, nadg, rozstaw)
	grz = (grz - os * grz:Dot(os)).Unit
	local cf = CFrame.fromMatrix(C, os:Cross(grz), grz, -os) * CF(0, 0.9 * sk, 7.6 * sk)
	local poz = {}
	local function ust(n, o) poz[n], poz[n .. "S"] = o, o end
	ust("Reka1", KAT(-rad(nadg), 0, 0))
	ust("Reka2", KAT(-rad(nadg * 0.45), 0, 0))
	for i = 1, 4 do ust("Palec" .. i, KAT(-rad(palce * (if i == 1 or i == 4 then 0.8 else 1)), rad((2.5 - i) * (rozstaw or 3)), 0)) end
	self.lapa:ustaw(cf, sk, poz)
	return cf
end
function M:_kadr(kam, x, y, dal) -- punkt w tym miejscu kadru, `dal` studów od kamery
	return kam * V3(x * self.pol * dal, y * 0.394 * dal, -dal)
end
function M:_niebo(t, kam, pil)
	local otw = otwarte(t)
	local x, y, w = klucze(GDZIE, t, 2), klucze(GDZIE, t, 3), klucze(GDZIE, t, 4)
	local smiech = if GOL then gladko(TE + 0.52, TE + 0.68, t) * 1 else 0
	local dal = 1 - gladko(SPI0 + 0.1, SPI1 - 0.3, t) -- na końcu cała głowa odpływa w dal i gaśnie jak gwiazda
	w *= dal
	local widac = dal * max(gladko(OKO0, OKO0 + 0.2, t) * (1 - gladko(SPI1 - 0.5, SPI1 - 0.35, t)), 0)
	local oddech = 0.012 * sin(1.7 * t)
	local odl = if t < PCHA then 52 elseif GOL then 50 else 46 -- przed domami i drzewami krainy (tęcza w Candy przecinała oczy), za łapą i galaktyką; wielkość w kadrze od tego nie zależy
	w *= odl / 75
	local srodek = self:_kadr(kam, x, y + oddech, odl)
	local face = CFrame.lookAt(srodek, kam.Position, kam.UpVector) * KAT(0, 0, rad(2.5 * sin(0.9 * t) + (if GOL then 5 * sin(3.6 * (t - TE)) * gladko(TE + 0.6, TE + 1, t) else 0)))
	-- pyszczek z gwiazd: przy golu i na pożegnanie
	local p = if GOL then gladko(TE + 0.28, TE + 0.52, t) else gladko(PCHA + 0.50, PCHA + 0.80, t)
	if p > 0.02 and dal > 0.03 then self:_poloz("Pysk", V3(w, w, w) * p, face * CF(0, 0, 1.2)) else self:_poloz("Pysk") end
	local zr = klucze(ZREN, t, 2)
	local kuPilce = kam:PointToObjectSpace(pil) -- źrenice śledzą piłkę
	local px, py = kuPilce.X / max(1, -kuPilce.Z) / self.pol - x, kuPilce.Y / max(1, -kuPilce.Z) / 0.394 - y
	local dl = max(0.6, sqrt(px * px + py * py))
	for i, n in { "L", "P" } do
		local z = if i == 1 then 1 else -1
		local oko = face * CF(0.65 * w * z, 0, 0)
		if widac > 0.02 and otw > 0.02 then
			local g = max(0.05, otw)
			self:_poloz("Oko" .. n, V3(w, w * g, w), oko)
			if otw > 0.12 then
				local zo = oko * CF(-0.13 * w * px / dl, 0.07 * w * py / dl * g, -0.35)
				self:_poloz("Zrenica" .. n, V3(w * zr, w * g * mix(0.98, 0.92, zr), w), zo)
				self:_poloz("Blik" .. n, V3(w, w * g, w) * mix(0.8, 1.15, zr), zo * CF(-0.05 * w, 0.06 * w * g, -0.25))
			else
				self:_poloz("Zrenica" .. n)
				self:_poloz("Blik" .. n)
			end
		else
			for _, m in { "Oko", "Zrenica", "Blik" } do self:_poloz(m .. n) end
		end
		if smiech > 0.05 and dal > 0.03 then self:_poloz("Usmiech" .. n, V3(w * 1.05, w * 1.05 * smiech, w), oko * CF(0, 0, -0.2)) else self:_poloz("Usmiech" .. n) end
	end
	-- kopuła: noc spływa z góry, na końcu odpływa w górę
	local n = gladko(NOC0, NOC1, t) * (1 - gladko(SPI0 + 0.1, SPI1 + 0.15, t))
	if n > 0.002 then
		self:_poloz("Niebo", V3(118, 118, 118), CF(BRAMA * V3(0, 0, 26) + Y * (128 * (1 - n))) * BRAMA.Rotation * KAT(0, 0.012 * (t - 7), 0))
	else
		self:_poloz("Niebo")
	end
end
local OBR_PIER = KAT(rad(18), 0, rad(-14))
function M:_boisko(t, pil, kam)
	local roj, gw = self.roj, self.gw
	local swL, swP = 0, 0.9 * gladko(UNOSI0, UNOSI1, t) * (1 - gladko(PCHA, PCHA + 0.6, t))
	-- złoty pierścień Saturna wokół piłki
	local pier = gladko(UNOSI0 + 0.2, UNOSI1, t) * (1 - gladko(PCHA + 0.05, PCHA + 0.3, t))
	if pier > 0.02 then
		local rp = CFrame.lookAt(ZERO, (kam.Position - pil) * POZIOM).Rotation * OBR_PIER
		local st = 1 + 0.35 * exp(-7 * max(0, t - U1)) * (if t > U1 then 1 else 0) + 0.3 * zryw(t)
		Mix.pierscien(roj, 22, CF(pil) * rp, 1.75 * pier * st, 0.24 * pier, function(_, i) return if i % 4 == 0 then 1 elseif i % 2 == 0 then 2 else 3 end, { faza = 2.2 * t })
	end
	-- złoty pył unosi się z murawy za piłką
	local u = gladko(UNOSI0 - 0.1, UNOSI0 + 0.4, t) * (1 - gladko(UNOSI1, UNOSI1 + 0.4, t))
	if u > 0.02 then
		for i = 1, 14 do
			local x = (0.9 * t + los(i, 2)) % 1
			local f, ro = TAU * los(i, 3) + 1.4 * t, 1.1 + 1.5 * los(i, 4) * (1 - 0.6 * x)
			roj:grupa(S)
			roj:kostka(S + V3(cos(f) * ro, x * max(0.6, pil.Y), sin(f) * ro), 0.24 * u * sin(pi * x), i % 3 + 1)
		end
	end
	-- lot: smuga złotego pyłu i gwiazdy, które rodzą się tam, gdzie przeleciała piłka
	if t > U1 and t < KON + 1.7 then
		local zyc = 1 - gladko(KON - 0.05, KON + 0.45, t)
		if zyc > 0.02 then
			local gl = min(t, KON)
			local ogon = max(U1, gl - 0.62)
			local dlug = gl - ogon
			if dlug > 0.02 then
				for i = 1, 46 do -- im dalej od piłki, tym szerzej rozsypany i drobniejszy
					local x = (i - 0.5) / 46
					local q = tor(gl - dlug * x) + V3(los(i, 31) - 0.5, los(i, 32) - 0.5, los(i, 33) - 0.5) * (0.5 + 2.6 * x) - Y * (0.5 * x * x)
					roj:grupa(q)
					roj:kostka(q, (0.60 * (1 - x) ^ 1.2 + 0.12) * (0.55 + 0.8 * los(i, 6)) * zyc, if x < 0.10 then 1 elseif x < 0.45 then 2 + i % 2 elseif i % 5 == 0 then 5 elseif x < 0.75 then 3 else 4)
				end
			end
		end
		for i = 1, GWIAZD do
			local t0 = mix(U1 + 0.05, KON - 0.1, (i - 0.5) / GWIAZD)
			local e = t - t0
			if e > 0 and e < 1.7 then
				local q = tor(t0) + V3(los(i, 1) - 0.5, los(i, 2) - 0.5, los(i, 3) - 0.5) * 2.6 - Y * (0.25 * e)
				local w = (0.8 + 0.9 * los(i, 5)) * sprezyscie(min(1, e / 0.24)) * (1 - gladko(0.8, 1.7, e)) * (1 + 0.18 * sin(11 * e + i))
				gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation * KAT(0, 0, 0.4 * sin(i)))
				gw:kostka(q, w, ({ 1, 2, 3, 2, 5, 1, 6, 7 })[i % 8 + 1])
			end
		end
	end
	-- pacnięcia: krąg gwiezdnego pyłu, miękko, bez błysku
	local function pac(t0, C, os, sila)
		local e = t - t0
		if e <= 0 or e > 0.6 then return end
		local x = e / 0.6
		Mix.pierscien(roj, 20, CFrame.lookAlong(C, os) * KAT(pi / 2, 0, 0), (1.2 + 4.2 * wyjscie(x, 3)) * sila, 0.42 * sila * (1 - gladko(0.3, 1, x)), function(_, i) return i % 3 + 1 end)
		Mix.wybuch(roj, 14, C, e, { zas = 4 * sila, zyc = 0.55, bok = 0.34 * sila, spad = 3, dol = false, ziarno = t0, ton = { 1, 2, 3 } })
	end
	-- łapa
	self.dotyk = nil
	if t > LAPA1[1][1] and t < 3.86 then
		local cel = if t <= U1 then S + Y * (WYS + 0.1) else tor(min(t, U1 + 0.10)):Lerp(S + Y * (WYS + 1.5), gladko(U1 + 0.1, 3.4, t))
		local od = klucze(LAPA1, t, 2)
		self:_lapa(cel - OSP * (RP + od), OSP, Y, klucze(LAPA1, t, 5), klucze(LAPA1, t, 3) + (if t > 2.55 and t < 2.86 then 9 * sin(26 * t) else 0), klucze(LAPA1, t, 4))
		self.dotyk, swL = cel, 1
	elseif t >= 3.86 and t < MACHA0 then
		local cel = if t < KON then tor(max(t, PAC2 - 0.1)) elseif t < PCHA then pil elseif GOL then PK:Lerp(T, 0.25 * gladko(PCHA, TE, t)) else PK
		local x = gladko(PAC2 - 0.05, KON - 0.1, t)
		local os = (KIER * 0.50 - Y * 0.84 - PRAWO * 0.20).Unit:Lerp(OSB, x).Unit
		local od = klucze(LAPA2, t, 2)
		self:_lapa(cel - os * (RP + od), os, Y * 0.6 - OSK * 0.7, klucze(LAPA2, t, 5), klucze(LAPA2, t, 3) + 2.5 * sin(23 * t) * gladko(KON, KON + 0.3, t) * (1 - gladko(PCHA - 0.4, PCHA - 0.2, t)), klucze(LAPA2, t, 4))
		self.dotyk, swL = cel, 1
	elseif t > MACHA0 and t < MACHA1 + 0.5 then -- macha: poduszki z galaktykami ku kamerze
		local we = wyjscie(udzial(MACHA0, MACHA0 + 0.55, t), 3) * (1 - gladko(MACHA1, MACHA1 + 0.5, t))
		local mach = sin(7.2 * (t - MACHA0 - 0.3)) * gladko(MACHA0 + 0.3, MACHA0 + 0.55, t) * (1 - gladko(MACHA1 - 0.1, MACHA1 + 0.2, t))
		local C = self:_kadr(kam, if GOL then 0.83 else 0.86, mix(-1.6, if GOL then 0.20 else 0.30, we), MDAL)
		local gora = (kam.UpVector + kam.RightVector * -0.10).Unit
		-- maneki-neko: dłoń kiwa się w nadgarstku ku kamerze
		gora = (gora - kam.LookVector * (0.12 + 0.30 * mach)).Unit
		self:_lapa(C, gora, kam.LookVector, 1.3 * MDAL / 58, 10 + 16 * max(0, mach), 10 - 14 * mach, 5)
		self.dotyk, swL = C - kam.LookVector * 8, we
	else
		self.lapa:schowaj()
	end
	pac(U1, S + Y * WYS, OSP, 1)
	pac(PAC2, tor(PAC2), KIER, 0.9)
	for _, s in PCHNIECIA do pac(s, PK - OSK * 0.4, OSK, 0.62) end
	pac(PCHA, PK, OSK, 0.9)
	do -- uderzenie w obronę
		local e = t - KON
		Mix.wybuch(roj, 30, PK, e, { zas = 7, zyc = 0.8, bok = 0.5, spad = 5, dol = 0, ton = { 1, 2, 3, 5, 6 } })
	end
	-- siłowanie: gwiazdy krążą wokół piłki
	local si = gladko(KON + 0.3, KON + 0.8, t) * (1 - gladko(PCHA - 0.1, PCHA + 0.15, t))
	if si > 0.02 then
		for i = 1, 10 do
			local f = TAU * i / 10 + 1.5 * t
			local ro = 3.0 + 0.7 * sin(1.7 * t + 2.3 * i)
			local q = PK + (CFrame.lookAt(ZERO, -OSK) * KAT(rad(-22), rad(14), 0)):VectorToWorldSpace(V3(cos(f) * ro, sin(f) * ro * 0.9, 0))
			gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
			gw:kostka(q, (0.55 + 0.35 * los(i, 9)) * si * (1 + 0.3 * sin(5 * t + i)), i % 3 + (if i % 5 == 0 then 4 else 1))
		end
	end
	if GOL then self:_galaktyka(t, roj, gw, kam) end
	for i, w in { swP, swL } do
		local x = self.swiatla[i]
		x.l.Brightness = (if i == 1 then 2.2 else 1.7 - 0.7 * gladko(KON - 0.5, KON, t)) * w + (if i == 1 and GOL then 4 * gladko(TE, TE + 0.12, t) * (1 - gladko(TE + 1.2, 14.2, t)) else 0)
		x.z.WorldPosition = if i == 1 or not self.dotyk then pil else self.dotyk + (kam.Position - self.dotyk).Unit * 6 + Y * 3
	end
end
function M:_galaktyka(t, roj, gw, kam)
	local e = t - TE
	if e <= 0 or t > SPI1 then
		self:_poloz("Ramiona")
		self:_poloz("Rdzen")
		return
	end
	local zw = 1 - gladko(SPI0 - 0.1, SPI1 - 0.25, t) -- na końcu zwija się do środka
	local x = wyjscie(min(1, e / 1.15), 4)
	local sr = (T + BZ * 1):Lerp(BRAMA * V3(0.5, 8.2, -12), gladko(0, 0.7, e))
	local R_ = (1.5 + 15.5 * x) * max(0.02, zw)
	local ku = (V3(kam.Position.X, sr.Y, kam.Position.Z) - sr).Unit
	local obr = 5.2 * (1 - exp(-1.6 * e)) + 0.35 * e + 3 * (1 - zw)
	local cf = CFrame.lookAlong(sr, ku) * KAT(0, 0, rad(14)) * KAT(rad(-46), 0, 0) * KAT(0, 0, obr)
	self:_poloz("Ramiona", V3(R_, R_, R_), cf)
	self:_poloz("Rdzen", V3(R_, R_, R_) * (1 + 0.10 * sin(6 * e)), cf)
	Mix.wybuch(roj, 40, T, e, { zas = 13, zyc = 1.15, bok = 0.62, spad = 4, dol = 0, ziarno = 5, ton = { 1, 2, 3, 5, 6, 7 } })
	for i = 1, 24 do -- gwiazdy wylatują z siatki i zostają na ramionach
		local f = TAU * los(i, 21) - 0.5 * obr
		local ro = R_ * (0.45 + 0.75 * los(i, 22))
		local q = (cf.Rotation * KAT(0, 0, -obr)) * V3(cos(f) * ro, sin(f) * ro, -0.8 - 1.5 * los(i, 23)) + sr
		if q.Y > 0.6 then
			gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
			gw:kostka(q, (0.9 + 1.1 * los(i, 24)) * gladko(0.05, 0.4, e) * zw * (1 + 0.25 * sin(4 * t + 2 * i)), ({ 1, 2, 5, 6, 7, 1, 3 })[i % 7 + 1])
		end
	end
end
function M:ustaw(t, r)
	if t >= SPI1 + 0.2 then
		self:schowaj()
		return
	end
	self.pil = L.P(r.p)
	local poz = L.gdzieKamera()
	local prawo = L.W(CF(r.p) * r.kcf.Rotation).Rotation -- obrót prawdziwej kamery
	local kam = prawo + poz
	self.pol = 0.394 * (if workspace.CurrentCamera then workspace.CurrentCamera.ViewportSize.X / max(1, workspace.CurrentCamera.ViewportSize.Y) else 1.78)
	self.roj:zacznij()
	self.gw:zacznij()
	L.naBoisku(function()
		self:_niebo(t, kam, self.pil)
		self:_boisko(t, self.pil, kam)
	end)
	self.roj:skoncz()
	self.gw:skoncz()
end
function M:sila(t)
	local w = 0.35 * gladko(OKO0, OKO1, t) * (1 - gladko(SPI0, SPI1, t))
	w = max(w, 0.5 * exp(-5 * abs(t - U1)), 0.5 * exp(-5 * abs(t - KON)))
	return if GOL then max(w, gladko(TE - 0.05, TE + 0.05, t) * (1 - 0.6 * gladko(TE + 0.2, TE + 0.9, t)) * (1 - gladko(SPI0, SPI1, t))) else w
end
return M
