--!native
--!optimize 2
-- STRZAŁ „MIDAS PAW” (premium): czego dotknie złota łapa, zamienia się w złoto. Kotek król zakłada złotą rękawicę i przybija piłkę: po murawie rozchodzi się krąg złotych klocków i źdźbeł.
-- Kopnięta piłka uderza w niebo i odciska na nim ogromną łapę (piłka jest klejnotem w środku poduszki), pod nią biegnie do bramki fala złotej murawy, a łapa spada za piłką jak pieczęć.
-- W siłowaniu z każdym pchnięciem złoto zachodzi dalej na obrońcę. Gol: łapa odciska się w siatce, siatka i słupki złote, bramkarz zamienia się w złoty posąg, kotek zaciska rękawicę
-- i wszystko pęka w deszcz monet z odciskiem łapy. Obrona: przez łapę idą pęknięcia, złoto gaśnie i opada jak stłuczona skorupa, a jej kawałek nasuwa kotkowi koronę na oczy.
-- Chwile: Plan.luau. Rzeźby: modele/skille/midas.py. Ruch monet i skorup policzył Blender (swiat/midas/ruch/), DaneRuchu.luau. Umowa: KONTRAKT.md.
-- Z obrony strzał bierze tylko U.PK, nadgarstki(t) i lapy(t). Wszystko oprócz złota przy kotku liczy się od razu na boisku, więc z każdego miejsca wygląda tak samo.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Obr = require(script.Parent.Obrona)
local P = require(script.Parent.Plan)
local DaneB = require(script.Parent.DaneBramkarza)
local Ruch = require(script.Parent.DaneRuchu)
local DaneL, DaneS, DaneM, DaneT, DaneP = require(script.Parent.DanePieczeci), require(script.Parent.DaneSkorup), require(script.Parent.DaneMonet), require(script.Parent.DaneTrawy), require(script.Parent.DanePromieni)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM, JEDEN = Vector3.yAxis, Vector3.zero, V3(1, 0, 1), Vector3.one
local TAU = 2 * pi
-- 1 krem, 2 jasne złoto, 3 złoto, 4 bursztyn, 5 brąz, 6 rubin, 7 róż, 8 ciemny brąz
local TONY = { RGB(255, 248, 206), RGB(255, 226, 124), RGB(255, 194, 46), RGB(240, 149, 26), RGB(190, 95, 16), RGB(242, 62, 112), RGB(255, 134, 164), RGB(122, 51, 14) }
local ZLOTO, BIEL = RGB(255, 196, 52), Color3.new(1, 1, 1)
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili łapa siłuje się z obroną
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local PS = P.PSTRYK
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local JEDN = 1.4 -- jednostka łapy (pół jej szerokości) w modelu; wszędzie niżej wielkość łapy to `u` studów na taką jednostkę
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end
local function stoi(p, k) return CFrame.fromMatrix(p, k:Cross(Y).Unit, k) end -- krąg w płaszczyźnie prostopadłej do k

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local WPROST = -BZ -- w siłowaniu łapa pcha w stronę bramki, ale na tyle obrócona od kamery, żeby było ją widać całą
local LOT -- { czas, ile studów w stronę bramki, wysokość, w prawo }
local FRONT -- { czas, dokąd dobiegła fala złotej murawy (studów od START) }
local function tor(t) return START + KIER * klucze(LOT, t, 2) + Y * klucze(LOT, t, 3) + PRAWO * klucze(LOT, t, 4) end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
-- ugięcie siatki: wybrzusza się, zastyga w złocie, a po pstryknięciu puszcza
local UGI = { { TE, 0 }, { TE + 0.09, 1.75 }, { TE + 0.20, 1.20 }, { TE + 0.32, 1.42 }, { TE + 0.42, 1.36 }, { PS, 1.36 }, { PS + 0.10, -0.45 }, { PS + 0.26, 0.20 }, { PS + 0.50, 0 } }
local NIES0, NIES1 = 14.10, WRACA -- (gol) piłka wraca do strzelca łukiem
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return C - Y * (0.10 * gladko(P.DOTYK - 0.03, P.DOTYK + 0.02, t) * (1 - gladko(P.ODSKOK - 0.05, P.ODSKOK + 0.10, t))) -- łapa ją dociska
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local s = gladko(KON, KON + 0.3, t) * (1 - gladko(PCHA - 0.15, PCHA, t))
		return PK + (BX * (0.045 * sin(t * 59)) + Y * (0.045 * sin(t * 51 + 1))) * s - BZ * (0.34 * Kot.pcha(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then
		local x = udzial(PCHA, TE, t)
		return PK:Lerp(T, x ^ 1.25) + Y * (0.7 * 4 * x * (1 - x))
	end
	local function wSiatce(tt)
		local w = if tt < PS then klucze(UGI, tt, 2) else 1.36
		local q = max(0, tt - PS)
		return BRAMA * V3(HIT.X + 0.5 * wyjscie(udzial(0, 1.5, q), 2), skoki(HIT.Y, 2.6, 21, RP, q, 0.45), HIT.Z + RP - w + 4.4 * wyjscie(udzial(0, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (5 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 5.2, 26, 0, t - NIES1, 0.40)
end
-- przed kopnięciem, w siłowaniu i w złotej siatce piłka się nie kręci: jest klejnotem w środku łapy
local OBR = { { 0, 0 }, { U1, 0 }, { U1 + 0.12, 2 }, { P.PODUSZKA, 12 }, { P.LAPA, 4 * pi }, { P.SPADA, 4 * pi }, { KON, 6 * pi }, { PCHA, 6 * pi } }
for _, w in if GOL then { { TE, 7 * pi }, { TE + 0.12, 7.2 * pi }, { PS, 7.2 * pi }, { PS + 1.3, 10 * pi }, { NIES0, 10 * pi }, { NIES1 + 0.1, 8 * pi }, { D, 8 * pi } } else { { Czas.LAP, 20 }, { Czas.RZUT, 20 }, { WRACA, 14 }, { 15.7, 4 * pi }, { D, 4 * pi } } do table.insert(OBR, w) end
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { P.REKAWICA, 0.06 }, { P.DOTYK, 0.26 }, { U1, 0.16 }, { P.PODUSZKA, 0.14 }, { P.LAPA, 0.20 }, { KON, 0.48 } }
for _, s in P.OPUSZKI do table.insert(M.WSTRZASY, { s, 0.06 }) end
for _, s in P.BICIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
for _, w in if GOL then { { P.PRZEBIJA, 0.30 }, { TE, 0.42 }, { P.KOT_LADUJE, 0.10 }, { PS + 0.02, 0.30 } } else { { P.PRZEBIJA, 0.22 }, { P.PEKA, 0.20 }, { P.OPADA + 0.45, 0.16 }, { P.KORONA, 0.10 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: z boku i z przodu na kotka z rękawicą, z góry na złoty krąg, potem za piłką; od uderzenia zwykła kamera pojedynku, po golu szeroki kadr na bramkę
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local FINAL_KAT = 0.10
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local PO_OBRONIE -- { gdzie stoi kamera gry po obronie (na ziemi), kierunek od bramki do niej }
local KON_D, KON_H, KON_Y = 25, 3.6, 5.5 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy
local function kier(k) return KIER * cos(rad(k)) - PRAWO * (STRONA * sin(rad(k))) end
local function wBoisku(p)
	local q = BRAMA:PointToObjectSpace(p)
	return abs(q.X) < 30.5 and q.Z < 100
end
local function bezpiecznie(G, k, d) -- najbliższy kąt, przy którym kamera nie wychodzi za ścianę
	for i = 0, 100, 4 do
		for z = 1, -1, -2 do
			local a = k + i * z
			if a > 40 and a < 178 and wBoisku(G + kier(a) * d) then return a end
		end
	end
	return 172
end
local function kadr(G, k, d, h, y, x0, pol)
	local dir = kier(k)
	local bok = (-dir):Cross(Y)
	G -= bok * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
local function ustawKoniec()
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(0.4, 0, 0)
	return G + dir * KON_D + Y * KON_H, G + Y * KON_Y
end
local function przedKamera(p, ku, d, pol)
	local praw = (-ku):Cross(Y)
	local przod = (ku + praw * 0.34).Unit
	Kot.SCENA = { p - ku * d - praw * (0.53 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else klucze(LOT, min(t, KON), 2)) - a[7])
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		-- po kopnięciu omija kotka łukiem, bo z niektórych miejsc przelatywała mu przed samym nosem
		local r = c2 - START + KIER * 2.1
		local b = 0.5 * (sqrt(max(0, 74 - r:Dot(KIER) ^ 2)) + STRONA * r:Dot(PRAWO)) -- ile brakuje do 8,6 kroku w bok od niego
		c2 -= PRAWO * (STRONA * (b + sqrt(b * b + 0.6)) * gladko(U1, 3.32, t))
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
	end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	if c2 then
		local x = gladko(4.66, 5.30, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	if GOL then
		local a, b = ustawKoniec()
		local x = gladko(PCHA - 0.05, TE + 0.36, t) * (1 - gladko(14.35, 15.1, t))
		p, cel = p:Lerp(a, x), cel:Lerp(b, x)
		if t > 6 then -- kotek ląduje z lewej, blisko kamery, przodem do niej; stoi względem kamery, więc niczego nie zasłania
			przedKamera(p * POZIOM, ((p - cel) * POZIOM).Unit, 13.0, pol)
		end
	end
	if not GOL and t > 6 then przedKamera(PO_OBRONIE[1], PO_OBRONIE[2], 12.6, pol) end -- po obronie kotka rzuca przed kamerę, z lewej, poza wszystko, co robi bramkarz
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, PRAWO = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local h = max(e * 0.45, e - 9.5) -- tu piłka uderza w niebo i zawisa z łapą
	LOT = {
		{ U1, 0, RP, 0 }, { 3.24, 0.13 * h, 2.2, 0 }, { 3.42, 0.55 * h, 5.6, 0 }, { P.PODUSZKA, 0.96 * h, 7.8, 0 }, { 3.78, h, 8.0, 0 }, { P.COFA, h - 0.1, 8.0, 0 }, { P.SPADA, h - 1.3, 8.8, 0 },
		{ 4.64, h - 0.6, 8.7, 0 }, { 4.82, h + 0.40 * (e - h), 6.9, 0 }, { KON, e, PK.Y, 0 }, { KON + 0.2, e + 4, PK.Y - 0.8, 0 },
	}
	-- fala złotej murawy biegnie tuż przed piłką (kamera widzi murawę dopiero od miejsca pod nią), czeka pod łapą i razem z nią rusza na obronę
	local stop = min(h + 3.2, e - 2.4)
	FRONT = { { U1, 1 }, { 3.24, 0.13 * h + 2.4 }, { 3.42, min(0.55 * h + 3.6, stop - 0.8) }, { P.PODUSZKA + 0.06, stop - 0.4 }, { P.SPADA, stop }, { KON, e - 1.6 }, { KON + 0.3, e - 1.2 } }
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a0, a1, a2, a25
	local KT = START - k * 4.4 -- kotek
	for _, st in { 1, -1 } do
		STRONA = st
		a0, a1, a2, a25 = bezpiecznie(KT, 62, 11.5), bezpiecznie(START, 70, 12.5), bezpiecznie(START, 78, 15), bezpiecznie(START + k, 104, 14.5)
		if min(a1, a2, a25) > 48 and max(a1, a2, a25) < 140 and abs(a0 - 62) < 40 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	Kot.STRONA = STRONA
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- z prawej strony kotek stoi na lewo od piłki, a lewy bok ekranu zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (h * 0.5), 160, 15), bezpiecznie(START + k * h, 168, 15.5)
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.24, mix(166, a0, 0.42), 14.6, 5.0, 3.3, x(0.26, 0.34), 3.2 },
		{ 0.74, a0 + 3, 11.6, 2.7, 3.35, x(0.30, 0.19), 4.4 }, { P.SKOK - 0.08, a0, 10.4, 2.4, 3.35, x(0.31, 0.18), 4.4 }, { P.SKOK + 0.16, mix(a0, a1, 0.5), 13.0, 3.5, 3.9, x(0.25, 0.28), 2.8 },
		{ P.DOTYK, a1, 12.2, 4.2, 2.2, x(0.18, 0.40), 0.7 }, { P.DOTYK + 0.30, a2, 14.6, 5.8, 2.0, x(0.16, 0.36), 0.8 }, { 2.88, mix(a2, a25, 0.35), 15.0, 5.0, 2.5, x(0.08, 0.30), 0.4 },
		{ 3.10, a25, 14.5, 3.6, 2.8, x(-0.10, 0.16), 0 }, { 3.30, mix(a25, a3, 0.45), 14.0, 3.4, 3.4, x(-0.24, -0.08), 0 }, { 3.55, mix(a25, a3, 0.86), 14.6, 3.6, 5.6, -0.27, 0 }, { 4.02, a4, 15.6, 3.6, 6.85, -0.28, 0 },
		{ P.SPADA, a4 + 1, 16.0, 3.9, 6.9, -0.28, 0 }, { 4.80, a4, 16.2, 4.8, 5.4, -0.12, 0 }, { 5.35, a4, 17.0, 5.6, 4.6, 0, 0 },
	}
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	local ku = BZ * cos(psi) + BX * sin(psi)
	WPROST = poziom(ku * -0.72 - BZ * 0.28, -BZ)
	PO_OBRONIE = { PK * POZIOM + ku * 16.5 - (-ku):Cross(Y) * 1.5, ku }
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end

---------------------------------------------------------------- ogromna łapa
-- palce: czas, zgięcie do przodu (stopnie; ujemne: odgięte), rozstawione na boki
local PALCE = {
	{ P.LAPA, 30, -4 }, { P.LAPA + 0.08, -12, 9 }, { P.LAPA + 0.20, 5, 1 }, { P.COFA, 2, 2 }, { P.SPADA, -24, 12 }, { 4.80, -28, 14 }, { KON, 4, 8 }, { KON + 0.07, 36, -1 }, { KON + 0.22, 14, 3 },
}
for i, s in P.BICIA do
	for _, w in { { s - 0.30, 12, 3 }, { s - 0.10, -8, 8 }, { s + 0.05, 36 + 3 * i, -2 }, { s + 0.32, 16, 2 } } do table.insert(PALCE, w) end
end
for _, w in { { P.NAPINA, 12, 3 }, { 10.72, -26, 15 }, { 10.84, -28, 15 }, { P.PRZEBIJA, 10, 6 }, { 10.98, 32, 0 } } do table.insert(PALCE, w) end
for _, w in if GOL then { { 11.16, -4, 6 }, { TE, -16, 10 }, { TE + 0.08, 10, 5 }, { TE + 0.20, 0, 6 }, { PS, 0, 6 } } else { { P.PEKA, 0, 0 }, { D, 0, 0 } } do table.insert(PALCE, w) end
-- pochylenie łapy: dodatnie do tyłu, ku kamerze (zamach), ujemne palcami na bramkę
local POCHYL = {
	{ P.LAPA, 0 }, { P.LAPA + 0.07, -7 }, { P.LAPA + 0.20, 1 }, { P.COFA, 2 }, { P.SPADA, 30 }, { 4.64, 34 }, { 4.84, -30 }, { KON, -16 }, { KON + 0.08, 4 }, { KON + 0.24, -7 },
	{ P.NAPINA, -7 }, { 10.72, 28 }, { 10.84, 30 }, { P.PRZEBIJA, -14 },
}
for _, w in if GOL then { { 11.04, -8 }, { TE, 0 } } else { { 10.97, -6 }, { P.PEKA, 0 } } do table.insert(POCHYL, w) end
local COFNIETA = { { P.NAPINA, 0 }, { 10.72, 2.3 }, { 10.84, 2.4 }, { P.PRZEBIJA, 0 } } -- zamach: o ile studów odsuwa się od obrony (piłka zostaje w łapach obrońcy)
-- wielkość w siłowaniu rośnie z każdym pchnięciem
local WIELK = { { KON, 3.5 }, { KON + 0.08, 3.95 }, { KON + 0.26, 3.45 } }
for i, s in P.BICIA do
	local a, b = 3.45 + 0.09 * (i - 1), 3.45 + 0.09 * i
	for _, w in { { s - 0.12, a - 0.08 }, { s + 0.06, b + 0.28 }, { s + 0.34, b } } do table.insert(WIELK, w) end
end
for _, w in { { P.NAPINA, 3.81 }, { 10.80, 4.15 }, { P.PRZEBIJA, 4.1 } } do table.insert(WIELK, w) end
for _, w in if GOL then { { TE, 2.9 }, { TE + 0.06, 3.15 }, { TE + 0.20, 2.75 }, { PS - 0.2, 2.8 }, { PS, 2.95 } } else { { 10.98, 3.6 }, { D, 3.6 } } do table.insert(WIELK, w) end
M.U_SKORUP = 3.6 -- w tej wielkości Blender rozbił łapę (swiat/midas/ruch/ruch.py)

-- Gdzie jest łapa: środek (tam, gdzie piłka), −Z do przodu, i wielkość u. Wszystko na boisku; pb: piłka.
function M:_gdzie(t, pb, kam)
	local wal = CFrame.lookAlong(ZERO, WPROST)
	local poch = KAT(rad(klucze(POCHYL, t, 2)), 0, 0)
	if t < KON then -- na niebie: grzbietem do kamery, stała wielkość na ekranie, a gdy spada, rośnie do prawdziwej
		local od = pb - kam
		local q = gladko(P.SPADA + 0.16, KON, t)
		local u = mix(0.206 * od.Magnitude, 3.5, q)
		return CF(pb) * CFrame.lookAlong(ZERO, od.Unit):Lerp(wal, q) * poch * KAT(0, 0, 0.03 * sin(5 * (t - P.LAPA))), u
	end
	local u = klucze(WIELK, t, 2)
	if not GOL or t <= PCHA then
		return CF(pb - WPROST * klucze(COFNIETA, t, 2)) * wal * poch * KAT(0, 0, 0.035 * sin(2.3 * t) * (if t > 10.9 then 0 else 1)), u
	end
	local x = gladko(PCHA, TE - 0.06, t)
	local siatka = CFrame.lookAlong(ZERO, -BZ)
	local drzy = 0.03 * sin(t * 70) * gladko(PS - 0.22, PS, t) -- tuż przed pęknięciem
	return CF(pb + BZ * (0.55 * gladko(TE - 0.05, TE + 0.1, t))) * wal:Lerp(siatka, x) * poch * KAT(0, 0, drzy), u
end
local WYSKOK = { { 0, 0.2 }, { 0.05, 1.34 }, { 0.11, 0.92 }, { 0.17, 1 } }
local WYSKOK_Z = { { 0, 0.55 }, { 0.05, 1.05 }, { 0.11, 0.985 }, { 0.17, 1 } } -- złoto: mniejszy skok, bo inaczej między nim a rubinem robiła się dziura
local function wyskok(e) return if e <= 0 then 0 else klucze(WYSKOK, e, 2) end
function M:_lapa(t, pb, kam)
	local jest = t > P.PODUSZKA and t < (if GOL then PS else P.PEKA)
	if not jest then
		if self.lapaWl then
			self.lapaWl = false
			for _, x in self.rz.lista do x.wl, x.m.Transparency = false, 1 end
		end
		return
	end
	self.lapaWl = true
	local cf, u = self:_gdzie(t, pb, kam)
	self.cf, self.u = cf, u
	local s = u / JEDN
	local z, r = klucze(PALCE, t, 2), klucze(PALCE, t, 3)
	local zloto, pod = if t <= P.LAPA then 0 else klucze(WYSKOK_Z, t - P.LAPA, 2), wyskok(t - P.PODUSZKA)
	for _, x in self.rz.lista do
		x.cf = (if x.rodzic then x.rodzic.cf else cf) * CF(x.od * s)
		local nr = tonumber(x.nazwa:match("^P(%d)$"))
		if nr then -- palce zginają się jeden po drugim
			local opoz = klucze(PALCE, t - 0.018 * (nr - 1), 2)
			x.cf *= KAT(0, 0, rad(-r * (if nr < 3 then -1 else 1) * (if nr == 1 or nr == 4 then 1 else 0.35))) * KAT(rad(-mix(z, opoz, 0.8)), 0, 0)
		end
		local op = tonumber(x.nazwa:match("^O(%d)$"))
		local w = if op then wyskok(t - P.OPUSZKI[op]) elseif x.nazwa == "Pod" then pod elseif x.nazwa == "Korek" then 0 else zloto
		local wl = w > 0.02
		if x.wl ~= wl then
			x.wl = wl
			x.m.Transparency = if wl then 0 else 1
		end
		if wl then
			if x.rozm ~= s * w then
				x.rozm = s * w
				x.m.Size = x.b * (s * w)
			end
			L.stan(x.m, x.cf)
		end
	end
end
-- promienie za łapą: na niebie, a po golu za bramką
function M:_promienie(t)
	local k = self.pro
	local w, cf, R = 0, nil, 0
	if t > P.LAPA and t < P.SPADA then
		w = wyskok(t - P.LAPA) * (1 - gladko(P.COFA + 0.02, P.SPADA, t))
		R = 2.35 * self.u
		cf = self.cf * CF(0, 0.36 * self.u, -1.4) * KAT(0, 0, 0.5 * (t - P.LAPA))
	elseif GOL and t > TE + 0.04 and t < 14.1 then
		w = wyskok((t - TE - 0.04) * 0.7) * (1 + 0.16 * exp(-9 * max(0, t - PS)) * (if t > PS then 1 else 0)) * (1 - gladko(13.4, 14.05, t))
		R = 11.5
		cf = BRAMA * CF(HIT.X, HIT.Y + 0.9, HIT.Z - 3.2) * KAT(0, 0, 0.28 * (t - TE))
	end
	local wl = w > 0.02
	if k.wl ~= wl then
		k.wl = wl
		k.m.Transparency = if wl then 0 else 1
	end
	if not wl then return end
	local s = R * w / 3.9
	k.m.Size = k.b * V3(s, s, 1)
	L.stan(k.m, cf)
end

---------------------------------------------------------------- złota murawa
local KREGI = { 1.5, 2.75, 4.1, 5.55, 7.05 } -- środek każdego kręgu (promienie z modele/skille/midas.py)
local DL_PASA, OKNO = 2.4, 12
local function plaska(k, w, cf) -- kawałek murawy: w to wysokość klocków (0: nie ma go)
	w = math.round(w * 25) / 25
	local wl = w > 0.03
	if k.wl ~= wl then
		k.wl = wl
		k.m.Transparency = if wl then 0 else 1
	end
	if not wl then return end
	if k.w ~= w then
		k.w = w
		k.m.Size = k.b * V3(1, w, 1)
	end
	L.stan(k.m, cf)
end
function M:_murawa(t)
	-- krąg wokół dotkniętej piłki; po golu ten sam krąg rozchodzi się spod bramki
	local cf = CFrame.lookAlong(START, KIER)
	if GOL and t > 6 then cf = CFrame.lookAlong(BRAMA * V3(HIT.X, 0, 1.6), -BZ) end
	for i, k in self.kregi do
		local w = 0
		if t < 6 then
			local e = t - P.DOTYK - 0.02 - 0.078 * (KREGI[i] - 1.5)
			if e > 0 then w = (0.45 * gladko(0, 0.07, e) + 1.15 * exp(-((e - 0.10) / 0.07) ^ 2)) * (1 - gladko(3.62 + 0.04 * i, 3.86 + 0.04 * i, t)) end
		elseif GOL then
			local e = t - TE - 0.03 - 0.055 * (KREGI[i] - 1.5)
			if e > 0 then w = (0.45 * gladko(0, 0.07, e) + 1.5 * exp(-((e - 0.10) / 0.07) ^ 2)) * (1 - gladko(PS + 0.02 * i, PS + 0.26 + 0.03 * i, t)) end
		end
		plaska(k, w, cf)
	end
	-- fala pod piłką: pasy murawy idą po kolei, każdy wyskakuje, gdy dobiega do niego front
	local front = klucze(FRONT, t, 2)
	local n = math.floor(front / DL_PASA)
	local sciana = CFrame.lookAlong(ZERO, KIER)
	for j, k in self.pasy do
		local nr = n - (n - j) % #self.pasy
		local s = (nr + 0.5) * DL_PASA
		local w = 0
		if t > U1 and s > 7.2 and nr >= 0 then
			local d = front - s
			w = (0.42 * gladko(-1.2, 1.2, d) + 1.15 * exp(-((d - 1.4) / 1.7) ^ 2) * (1 - 0.8 * gladko(KON, KON + 0.5, t))) * (1 - gladko(OKNO * DL_PASA - 3.5, OKNO * DL_PASA - 1, d))
			local od, co = P.PEKA + 0.15, 0.03
			if GOL then od, co = TE + 0.02, 0.008 end -- po golu znika szybciej: pod bramką wyrasta wtedy nowy złoty krąg
			w *= 1 - gladko(od + co * (n - nr), od + 0.24 + co * (n - nr), t)
		end
		plaska(k, w, CF(START + KIER * s) * sciana * KAT(0, if nr % 4 > 1 then pi else 0, 0))
	end
end

---------------------------------------------------------------- piłka w złocie
function M:_pilka(t)
	local k = self.sc.pilka -- wspólna dla obu wyników, dlatego stan siedzi przy niej
	local jest = t >= P.DOTYK and t < (if GOL then PS else P.PEKA + 0.16)
	if k.zlota ~= jest then
		k.zlota = jest
		Mix.barwa(k.m, if jest then ZLOTO else BIEL)
	end
end

---------------------------------------------------------------- (gol) złoty posąg bramkarza: druga skóra na te same kości, części złocą się od brzucha do uszu
-- Jasne odcienie są bardzo nasycone: posąg stoi przodem do kamery w fioletowym świetle nocy i kremowe złoto wychodziło tam khaki, a żółte oliwkowe
local ODCIEN = { { 0.14, "8A3C0E" }, { 0.30, "CB7C0E" }, { 0.50, "F3AE1A" }, { 0.70, "FFC92A" }, { 0.88, "FFD844" }, { 9, "FFE25A" } }
local function zlocone(barwy)
	local w = {}
	for i, b in barwy do
		local c = Color3.fromHex(b)
		local j = 0.30 * c.R + 0.55 * c.G + 0.15 * c.B
		for _, o in ODCIEN do
			if j < o[1] then
				w[i] = o[2]
				break
			end
		end
	end
	return w
end
-- Posąg zastyga: od tej chwili bramkarz stoi w jednej pozie, a gdy złoto pęknie, w 0,35 s dogania swój ruch. Zmienia się sam czas jego ruchu (w `nowy`), więc cień i to, co obrona
-- trzyma przy nim, zastyga razem z nim.
local function czasPosagu(t)
	local z = P.ZASTYGA
	if t <= z or t >= PS + 0.35 then return t end
	return if t < PS then z else mix(z, t, gladko(PS, PS + 0.35, t))
end
function M:_gdzieStal(t) -- gdzie na boisku stał posąg: stamtąd lecą monety; raz na miejsce strzału
	if t < PS or self.posagA == PRZ.A then return end
	self.posagA = PRZ.A
	local kot = self.sc.bramkarz
	kot:ustaw(P.ZASTYGA)
	for _, c in kot.cz do if c.k == "LowerTorso" then self.posagP = c.m.Position * POZIOM end end
	kot:ustaw(t)
end
local KOLEJ = { UpperTorso = 0, LowerTorso = 0.12, Arm = 0.26, Leg = 0.30, Head = 0.44, Tail = 0.44, Hand = 0.52, Foot = 0.56, Ear = 0.80 }
local function kolej(k)
	if KOLEJ[k] then return KOLEJ[k] end
	for n, x in KOLEJ do if k:find(n) then return x end end
	return 0.62
end
function M:_posag(t)
	local kot = self.sc.bramkarz
	if t < 0.4 then -- po przerwanym skillu: prawdziwy kotek na pewno widoczny
		for _, c in kot.cz do if c.m.Transparency == 1 then c.m.Transparency = 0 end end
	end
	if not GOL then return end
	for i, x in self.skora do
		local c = kot.cz[i]
		local od = mix(P.POSAG, P.POSAG_CALY, x.kolej)
		local jest = t >= od and t < PS
		if x.wl ~= jest then
			x.wl = jest
			x.m.Transparency = if jest then 0 else 1
			c.m.Transparency = if jest then 1 else 0
		end
		if jest then
			local w = 1.02 + 0.14 * (1 - gladko(0, 0.14, t - od)) -- każda część na chwilę puchnie
			if x.w ~= w then
				x.w = w
				x.m.Size = x.b * (w * kot.k)
			end
			L.stan(x.m, c.m.CFrame)
		end
	end
	local glowa = t >= mix(P.POSAG, P.POSAG_CALY, KOLEJ.Head) and t < PS
	if self.glowaZ ~= glowa then
		self.glowaZ = glowa
		for _, p in self.drobne do p.m.Color = if glowa then p.z else p.c end
	end
end

---------------------------------------------------------------- monety i skorupy: ruch z Blendera (swiat/midas/ruch/ruch.py)
local function odkoduj(d) -- [bryła][próbka] → CFrame
	local w = table.create(#d.tory)
	local lo, zak = d.LO, d.ZAK / 8280
	local function n(c) return if c < 92 then c - 35 else c - 36 end
	for i, s in d.tory do
		local r = table.create(d.PROBEK)
		for j = 0, d.PROBEK - 1 do
			local a, b, c, e, f, g, x, y, z, q = s:byte(10 * j + 1, 10 * j + 10)
			x, y, z, q = n(x) / 45 - 1, n(y) / 45 - 1, n(z) / 45 - 1, n(q) / 45 - 1
			local m = 2 / max(1e-6, x * x + y * y + z * z + q * q)
			r[j + 1] = CF(lo.X + zak.X * (91 * n(a) + n(b)), lo.Y + zak.Y * (91 * n(c) + n(e)), lo.Z + zak.Z * (91 * n(f) + n(g)),
				1 - m * (y * y + z * z), m * (x * y - z * q), m * (x * z + y * q), m * (x * y + z * q), 1 - m * (x * x + z * z), m * (y * z - x * q), m * (x * z - y * q), m * (y * z + x * q), 1 - m * (x * x + y * y))
		end
		w[i] = r
	end
	return w
end
local TORY = odkoduj(if GOL then Ruch.MONETY else Ruch.SKORUPY)
local function zToru(i, e) -- położenie bryły i, e sekund od początku nagrania
	local r = TORY[i]
	local x = math.clamp(e / Ruch.KROK, 0, #r - 1)
	local n = min(x // 1, #r - 2)
	return r[n + 1]:Lerp(r[n + 2], x - n)
end
local function pokaz(k, w, cf) -- jedna bryła: wielkość (0: nie ma jej) i miejsce na boisku
	local wl = w > 0.03
	if k.wl ~= wl then
		k.wl = wl
		k.m.Transparency = if wl then 0 else 1
	end
	if not wl then return end
	if k.w ~= w then
		k.w = w
		k.m.Size = k.b * w
	end
	L.stan(k.m, cf)
end
function M:_monety(t)
	local e = t - PS
	if e < 0 or t > 14.75 then
		for _, k in self.monety do pokaz(k, 0) end
		return
	end
	local posag = BRAMA:PointToObjectSpace(self.posagP)
	for i, k in self.monety do
		if i == #self.monety then break end
		local w = k.wlk * gladko(-0.03, 0.05, e) * (1 - gladko(k.znika, k.znika + 0.22, t))
		local cf = if w > 0.03 then zToru(i, e) else nil
		if cf and k.gr == "B" then cf += posag end
		pokaz(k, w, cf and BRAMA * cf)
	end
	-- jedna wylatuje wysoko i spada kotkowi prosto na dłoń, a potem obraca się nad nią
	local k = self.monety[#self.monety]
	local dlon = self.sc.kot.dlon.Position + Y * 1.34
	local x = udzial(PS + 0.02, P.MONETA, t)
	local ku = (L.gdzieKamera() - dlon) * POZIOM
	local obr = CFrame.lookAlong(ZERO, ku.Unit)
	local od = BRAMA * V3(HIT.X, HIT.Y + 1, 0.5)
	local h = t - P.MONETA
	local skok = if h > 0 then 0.5 * abs(sin(min(h / 0.30, 1) * pi)) * exp(-3 * h) else 0
	local kat = if h < 0 then 26 * (x - 1) else 2.9 * h
	pokaz(k, 1.28 * gladko(0, 0.10, x) * (1 - gladko(14.34, 14.44, t)), CF(od:Lerp(dlon, x) + Y * (4 * 5.6 * x * (1 - x) + skok)) * obr * KAT(if h < 0 then kat else 0, if h < 0 then 0 else kat, 0))
end
function M:_skorupy(t)
	local s = M.U_SKORUP / JEDN
	local e = t - P.OPADA
	local baza = CFrame.lookAlong(PK * POZIOM, WPROST)
	for i, k in self.skorupy do
		local cf, w = nil, 0
		if t >= P.PEKA and e < 0 then -- pęknięcia: kawałki rozsuwają się o włos i drżą
			local q = gladko(P.PEKA, P.OPADA, t)
			w = 1 - 0.09 * q
			cf = CF(k.staw * s + Y * PK.Y + V3(sin(t * 61 + i), sin(t * 53 + 2 * i), 0) * (0.035 * q))
		elseif e >= 0 and t < 13.3 then
			w = 0.91 * (1 - gladko(k.znika, k.znika + 0.26, t))
			if i == self.guz and Kot.SCENA then
				cf = baza:ToObjectSpace(self:_guz(t, baza * CF(k.staw * s + Y * PK.Y)))
			else
				cf = zToru(i, e) + Y * ((PK.Y - 3.5) * (1 - gladko(0, 0.45, e)))
			end
		end
		pokaz(k, w * s, cf and baza * cf)
		local ton = if e < k.gasnie then 1 elseif e < k.gasnie + 0.14 then 2 else 3 -- złoto gaśnie
		if w > 0 and k.ton ~= ton then
			k.ton = ton
			Mix.barwa(k.m, if ton == 1 then BIEL elseif ton == 2 then RGB(236, 226, 212) else RGB(214, 200, 184))
		end
	end
end
function M:_guz(t, od) -- kawałek palca leci łukiem, trafia kotka w koronę i odskakuje w bok
	local G = 30
	local sc, K = Kot.SCENA, P.KORONA
	local cel = sc[1] + Y * 5.55
	local e = min(t, K) - P.OPADA
	local T0 = K - P.OPADA
	local p = od.Position + (cel - od.Position + Y * (G / 2 * T0 * T0)) * (e / T0) - Y * (G / 2 * e * e)
	local kat = 9 * e
	local q = t - K
	if q > 0 then
		local bok = (sc[3] * -0.75 + sc[2] * 0.5).Unit -- na ekranie w prawo i do kamery
		p = cel + bok * (4.6 * min(q, 0.95) - 1.6 * min(q, 0.95) ^ 2) + Y * (skoki(cel.Y, 5.5, G, 0.6, q, 0.34) - cel.Y)
		kat += 7 * min(q, 0.8)
	end
	return CF(p) * od.Rotation * KAT(kat, 0.4 * kat, 0)
end

---------------------------------------------------------------- kostki
function M:_kostki(t, pb, kam)
	local roj = self.roj
	local e = t - P.DOTYK
	if e > 0 and e < 0.8 then -- łapa na piłce: iskry i złoty krąg przed murawą
		Mix.wybuch(roj, 16, START + Y * 1.7, e, { zas = 3.6, zyc = 0.55, bok = 0.34, spad = 9, ton = { 1, 2, 3 }, ziarno = 3 })
		Mix.pierscien(roj, 30, CF(START + Y * 0.35), 1.2 + 8.2 * udzial(0, 0.62, e), V3(1, 0.7, 1) * (0.52 * min(1, e * 14) * (1 - gladko(0.45, 0.8, e))), function(_, j) return if j % 3 == 0 then 1 else 2 end)
	end
	if t > U1 and t < P.PODUSZKA + 0.24 then -- warkocz za piłką
		Mix.wstega(roj, 24, function(x) return tor(max(U1, min(t, P.PODUSZKA) - 0.02 - 0.17 * x)) end, function(x) return 0.50 * (1 - x) ^ 0.7 * (1 - gladko(P.PODUSZKA, P.PODUSZKA + 0.24, t)) end, function(x, j) return if x < 0.18 then 1 elseif j % 3 == 0 then 6 elseif x < 0.55 then 2 else 3 end)
	end
	e = t - U1
	if e > 0 and e < 0.5 then Mix.pierscien(roj, 24, stoi(START + Y * RP + KIER * (1.5 * e), KIER), 0.9 + 3.6 * wyjscie(e / 0.5, 2), 0.28 * (1 - gladko(0.3, 1, e / 0.5)), function(_, j) return if j % 3 == 0 then 1 else 3 end) end
	if t > P.PODUSZKA and t < P.SPADA and self.cf then -- każda opuszka uderza w niebo: krąg
		local fw = self.cf.LookVector
		local function krag(s, p, R, n, ton)
			local q = (t - s) / 0.34
			if q > 0 and q < 1 then Mix.pierscien(roj, n, stoi(p, fw), R * (0.5 + 0.9 * wyjscie(q, 2)), 0.30 * min(1, q * 10) * (1 - gladko(0.35, 1, q)), function(_, j) return if j % 3 == 0 then 1 else ton end) end
		end
		krag(P.PODUSZKA, self.cf.Position, 0.62 * self.u, 20, 7)
		for i, s in P.OPUSZKI do
			local x = self.rz.k["O" .. i]
			krag(s, (x.cf * CF(0, 0.30 * self.u, 0)).Position, 0.34 * self.u, 10, 7)
		end
		krag(P.LAPA, self.cf * V3(0, 0.36 * self.u, 0), 1.7 * self.u, 34, 2)
	end
	if t > P.SPADA + 0.06 and t < KON + 0.2 and self.cf then -- smugi za spadającą łapą
		for i = 1, 14 do
			local a = los(i, 61) * TAU
			local r = (0.55 + 0.5 * los(i, 62)) * self.u
			local x = (t * 5.2 + los(i, 63)) % 1
			local p = self.cf * V3(cos(a) * r, (sin(a) * 0.9 + 0.36) * r, 0.6 + 6.5 * x)
			roj:grupa(p, self.cf.Rotation)
			roj:kostka(p, V3(0.16, 0.16, 1.3) * (1 - 0.8 * x) * gladko(P.SPADA + 0.06, P.SPADA + 0.2, t) * (1 - gladko(KON - 0.02, KON + 0.2, t)), if i % 3 == 0 then 1 else 2)
		end
	end
	-- fala uderzenia i każde pchnięcie
	local function fala(s, zas, bok, od)
		local q = (t - s) / 0.62
		if q <= 0 or q >= 1 then return end
		local w = wyjscie(q, 2)
		Mix.pierscien(roj, 28, stoi(PK - WPROST * (od + zas * w), WPROST), 2.4 + 5.4 * w, bok * min(1, q * 12) * (1 - gladko(0.4, 1, q)), function(_, j) return if j % 4 == 0 then 1 elseif j % 4 == 2 then 6 else 2 end, { faza = 0.4 * s })
	end
	fala(KON, 1.0, 0.70, 0.3)
	Mix.wybuch(roj, 22, PK, t - KON, { zas = 6, zyc = 0.7, bok = 0.46, spad = 9, kier = -WPROST * 2 + Y * 2, ton = { 1, 2, 3, 6 }, ziarno = 5 })
	for i, s in P.BICIA do
		fala(s + 0.02, 1.2, 0.5 + 0.04 * i, 0.3)
		Mix.wybuch(roj, 12, PK, t - s - 0.02, { zas = 5.2, zyc = 0.55, bok = 0.40, spad = 8, kier = -WPROST * 2 + Y * 1.5, ton = { 1, 2, 3 }, ziarno = 10 + i })
	end
	fala(P.PRZEBIJA, 1.5, 0.78, 0)
	self:_zachodzi(t)
	if not GOL and t > P.PEKA then self:_poObronie(t, kam) end
	if GOL then
		e = t - TE
		if e > 0 and e < 0.7 then -- pieczęć w siatce
			local q = e / 0.7
			Mix.pierscien(roj, 34, stoi(BRAMA * (HIT + V3(0, 0.6, 1.4 + 2 * q)), BZ), 2.6 + 6.5 * wyjscie(q, 2), 0.72 * min(1, q * 12) * (1 - gladko(0.35, 1, q)), function(_, j) return if j % 3 == 0 then 1 else 2 end)
		end
		Mix.wybuch(roj, 24, BRAMA * (HIT + V3(0, 0, 1)), e, { zas = 6.5, zyc = 0.7, bok = 0.46, spad = 9, kier = BZ * 4 + Y * 2, ton = { 1, 2, 3 }, ziarno = 21 })
		if t > TE + 0.25 and t < PS then -- błyszczy: małe krzyżyki zapalają się po kolei na siatce, słupkach i posągu
			for i = 1, 7 do
				local okres = 0.42
				local x = (t - TE) / okres + i / 7
				local nr, q = x // 1, x % 1
				local w = sin(pi * q) ^ 2
				local a, b = los(nr * 7 + i, 81), los(nr * 7 + i, 82)
				local p = if i % 3 == 0 then self.sc.bramkarz.cz[1].m.Position + V3(2.2 * (a - 0.5), 2.4 * b, 0) + BZ * 1.6 else BRAMA * (if i % 3 == 1 then V3((a - 0.5) * 16, 7.4, 0.5) else V3((a - 0.5) * 14, 1 + 6 * b, -1.6))
				roj:grupa(p, BRAMA.Rotation)
				roj:kostka(p, V3(0.95, 0.24, 0.24) * w, 1)
				roj:kostka(p, V3(0.24, 0.95, 0.24) * w, 1)
			end
		end
		e = t - PS
		if e > 0 and e < 1.1 then -- pstryknięcie: krąg wokół rękawicy i wszystko pęka
			local d = self.sc.kot.dlon.Position
			local ku = (kam - d).Unit
			if e < 0.4 then Mix.pierscien(roj, 16, stoi(d + ku * 0.8, ku), 0.5 + 1.9 * wyjscie(e / 0.4, 2), 0.20 * (1 - gladko(0.4, 1, e / 0.4)), 1) end
			Mix.wybuch(roj, 34, BRAMA * V3(HIT.X, 4, 0), e, { zas = 9, zyc = 0.8, bok = 0.6, spad = 9, kier = BZ * 5 + Y * 3, ton = { 1, 2, 3, 6 }, ziarno = 31, skad = function(i) return BX * (12 * (los(i, 91) - 0.5)) + Y * (5 * (los(i, 92) - 0.5)) end })
		end
	end
end
function M:_poObronie(t, kam) -- pęknięcie, rękawica rozsypuje się na łapie, guz
	local roj = self.roj
	Mix.wybuch(roj, 26, PK - WPROST * 0.8, t - P.PEKA, { zas = 6.5, zyc = 0.6, bok = 0.36, spad = 10, kier = -WPROST * 3 + Y * 2, ton = { 1, 2, 3 }, ziarno = 51 })
	Mix.wybuch(roj, 24, PK - WPROST * 0.4, t - P.OPADA, { zas = 5, zyc = 0.85, bok = 0.44, spad = 22, kier = -WPROST * 2.5 + Y * 1.5, ton = { 2, 3, 4, 5, 6 }, ziarno = 61, dol = 0.2 })
	if not Kot.SCENA or t < 11.3 then return end
	local e = t - P.SPADL
	if e > 0 and e < 0.6 then Mix.wybuch(roj, 8, Kot.SCENA[1] + Y * 0.3, e, { zas = 2.4, zyc = 0.5, bok = 0.30, spad = 4, kier = Y * 1.4, ton = { 2, 3 }, ziarno = 71 }) end
	e = t - P.GOLA_LAPA
	if e > 0 and e < 0.9 then Mix.wybuch(roj, 22, self.sc.kot.dlon.Position, e, { zas = 2.6, zyc = 0.85, bok = 0.34, spad = 20, kier = Y * 3.2, ton = { 2, 3, 3, 4, 6 }, ziarno = 81, odRazu = true, dol = 0.15 }) end
	e = t - P.KORONA
	if e > 0 and e < 0.5 then
		local c = Kot.SCENA[1] + Y * 5.4
		local ku = (kam - c).Unit
		Mix.pierscien(roj, 12, stoi(c + ku * 1.4, ku), 0.8 + 2.0 * wyjscie(e / 0.5, 2), 0.26 * (1 - gladko(0.3, 1, e / 0.5)), function(_, j) return if j % 2 == 0 then 1 else 6 end)
	end
end
-- Złoto zachodzi na obrońcę: z każdym pchnięciem szersze obręcze na nadgarstkach i więcej złotych klocków na łapach.
function M:_zachodzi(t)
	local roj = self.roj
	if t < KON or t > PCHA + 1 then return end
	local g = 0.22 * gladko(KON, KON + 0.12, t)
	for _, s in P.BICIA do g += 0.195 * gladko(s, s + 0.14, t) end
	local tz = min(t, PCHA)
	local nad, lapy = Obr.nadgarstki(tz), Obr.lapy(tz)
	local e = t - PCHA - (if GOL then 0 else 0.10)
	for i, q in nad do
		if i > 2 then break end
		local s, h = 2 * q.bok + 0.16, min(1.7 * q.dl, 2.4) * g
		if e <= 0 then
			roj:grupa(q.cf.Position, q.cf.Rotation)
			roj:kostka(q.cf.Position, V3(s, h, s), 3)
			for z = -1, 1, 2 do roj:kostka(q.cf * V3(0, z * h / 2, 0), V3(s + 0.18, 0.20, s + 0.18), 2) end
		else
			Mix.wybuch(roj, 9, q.cf.Position, e, { zas = 3, zyc = 0.7, bok = 0.5 * q.bok + 0.2, spad = 11, ton = { 2, 3, 5 }, ziarno = 40 + i, odRazu = true })
		end
		local l = lapy[i]
		if l and e <= 0 then
			local r = max(0.55, q.bok)
			roj:grupa(l.Position, l.Rotation)
			for j = 1, 5 do
				local w = gladko(0.15 * j - 0.05, 0.15 * j + 0.08, g)
				local a = TAU * (j / 5 + 0.13 * i)
				roj:kostka(l * V3(cos(a) * 0.95 * r, sin(a) * 0.95 * r + 0.2, 0.12), 0.62 * r * w * (0.8 + 0.4 * los(j, 40 + i)), if j % 2 == 0 then 2 else 3)
			end
		end
	end
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	sc.bramkarz.ustaw = nil -- drugi wynik dostaje kopię bramkarza z pierwszego, razem z tym, co niżej
	if GOL then
		local ruch = sc.bramkarz.ustaw
		sc.bramkarz.ustaw = function(kot, t) return ruch(kot, czasPosagu(t)) end
	end
	s.rz = Mix.rzezba(dom, DaneL)
	for i = #s.rz.lista, 1, -1 do if not s.rz.lista[i].m then table.remove(s.rz.lista, i) end end
	local function kopia(dane, nazwa)
		local m = Mix.czesc(dane, nazwa):Clone()
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.pro = kopia(DaneP, "Promienie")
	s.kregi, s.pasy = {}, {}
	for i = 1, #KREGI do s.kregi[i] = kopia(DaneT, "Krag" .. i) end
	for i = 1, OKNO do s.pasy[i] = kopia(DaneT, if i % 2 == 0 then "Pas1" else "Pas2") end
	if GOL then
		s.skora, s.drobne = {}, {}
		local barwy = zlocone(DaneB.barwy)
		for _, d in DaneB.siatki do
			if not d.boisko then
				local m, b = Kot.siatka(d, barwy, sc.bramkarz.k, dom)
				m.Transparency = 1
				table.insert(s.skora, { m = m, b = b, wl = false, kolej = kolej(d.kosc) })
			end
		end
		local function drobna(p, z) table.insert(s.drobne, { m = p, c = p.Color, z = z }) end
		for _, p in sc.bramkarz.rekawy or {} do drobna(p, RGB(255, 201, 42)) end
		for _, o in sc.bramkarz.oczy or {} do
			drobna(o.lid, RGB(255, 201, 42))
			drobna(o.a, RGB(122, 51, 14))
			drobna(o.b, RGB(122, 51, 14))
		end
	end
	if GOL then
		s.monety = {}
		local d = Ruch.MONETY
		for i, wlk in d.wielkosc do
			local k = kopia(DaneM, "Moneta")
			k.wlk, k.gr, k.znika = wlk, d.grupy:sub(i, i), 14.02 + 0.30 * los(i, 5)
			s.monety[i] = k
		end
		table.insert(s.monety, kopia(DaneM, "Moneta"))
	else
		s.skorupy = {}
		for i, q in DaneS.kosci do
			local k = kopia(DaneS, q[1])
			k.staw, k.znika, k.gasnie = V3(q[3], q[4], q[5]), 11.86 + 0.34 * los(i, 6), 0.40 + 0.30 * los(i, 7)
			s.skorupy[i] = k
		end
		s.guz = 2 -- czubek lewego palca
		s.skorupy[2].znika = 12.80
	end
	s.roj = Mix.roj(dom, 130, TONY, { obr = CFrame.identity })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 206, 96), 12, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.lampa.Brightness = 0
end
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	self:_pilka(t)
	if GOL then self:_gdzieStal(t) end
	self:_posag(t)
	if t > P.ZBIERA and t < P.REKAWICA + 0.45 then self:_rekawica(t, kam) end
	L.naBoisku(function()
		self:_lapa(t, if t > PCHA and not GOL then PK else pb, kam)
		self:_promienie(t)
		self:_murawa(t)
		if GOL then self:_monety(t) else self:_skorupy(t) end
		self:_kostki(t, pb, kam)
	end)
	self.roj:skoncz()
	self.sc.bramka:ustaw(HIT, if GOL then klucze(UGI, t, 2) else 0, 0, 0)
	self.sc.bramka:swiec(if GOL then gladko(TE - 0.02, TE + 0.06, t) * (1 - gladko(PS, PS + 0.10, t)) else 0, ZLOTO)
	local wl = gladko(P.REKAWICA - 0.1, P.REKAWICA, t) * (1 - gladko(3.2, 3.5, t))
	local ml = gladko(P.PODUSZKA, P.LAPA, t) * (1 - gladko(if GOL then 13 else P.PEKA, if GOL then 13.6 else P.PEKA + 0.4, t))
	self.lampa.Range, self.lampa.Brightness = 12 + 10 * ml, 1.4 * wl + 2.2 * ml
	if ml > 0 and self.cf then self.lampaZ.WorldPosition = self.cf.Position + (kam - self.cf.Position).Unit * 3.4 else self.lampaZ.WorldPosition = pb + Y * 2.2 end
end
-- złote kostki wirują wokół uniesionej łapy i sklejają się w rękawicę
function M:_rekawica(t, kam)
	local roj = self.roj
	local c = self.sc.kot.dlon.Position
	for i = 1, 20 do
		local od = P.ZBIERA + 0.30 * los(i, 1)
		local x = udzial(od, P.REKAWICA - 0.03 * los(i, 2), t)
		if x > 0 and x < 1 then
			local a = TAU * los(i, 3) + 7 * x
			local R = (2.6 + 1.2 * los(i, 4)) * (1 - x ^ 1.6) + 0.2
			local p = c + V3(cos(a) * R, (los(i, 5) - 0.55) * 3.4 * (1 - x), sin(a) * R)
			roj:grupa(p)
			roj:kostka(p, 0.34 * gladko(0, 0.2, x) * (1 - 0.35 * x), i % 3 + 1)
		end
	end
	local e = t - P.REKAWICA
	if e > 0 and e < 0.42 then
		local w = L.P(c)
		local ku = (kam - w).Unit
		L.naBoisku(function() Mix.pierscien(roj, 18, stoi(w, ku), 0.7 + 2.0 * wyjscie(e / 0.42, 2), 0.26 * (1 - gladko(0.35, 1, e / 0.42)), function(_, j) return if j % 2 == 0 then 1 else 2 end) end)
	end
end
local SILA = { { P.REKAWICA, 0.2 }, { P.DOTYK, 0.36 }, { P.LAPA, 0.46 }, { KON, 0.5 }, { P.PRZEBIJA, 0.36 }, { TE, if GOL then 0.5 else 0 }, { PS + 0.02, if GOL then 0.42 else 0 } }
for _, s in P.BICIA do table.insert(SILA, { s, 0.2 }) end
function M:sila(t)
	local w = 0
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.05, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
return M
