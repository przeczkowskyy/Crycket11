--!native
--!optimize 2
-- STRZAŁ „BUTTERFLY EFFECT”: najmniejszy gest na boisku robi największą burzę. Złoty motylek siada na piłce i macha RAZ; z trawy zrywa się 2, 4, 8, 16 … zielonych motyli,
-- rój wpada w piłkę, a w locie składa się w zarys skrzydeł, z którego rozwija się olbrzym: jego skrzydła są pyskiem kota, a piłka jest nosem. Nurkuje, siłuje się podmuchami,
-- rozsypuje się i gaśnie. Zostaje sam złoty, macha drugi raz i olbrzym wraca większy. Gol: klaśnięcie skrzydłami, chmura motyli z bramki, wielki pysk nad bramką puszcza oko.
-- Obrona: olbrzym blednie, motyle opadają jak jesienne liście, a złoty siada na chwilę bramkarzowi na nosie i wraca do kotka.
-- Chwile i droga złotego motylka są w Plan.luau. Rzeźby: modele/skille/skrzydla.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
-- Wszystko oprócz złotego (do gola) i piłki liczy się od razu na boisku, więc z każdego miejsca wygląda tak samo.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local P = require(script.Parent.Plan)
local DaneO, DaneR = require(script.Parent.DaneSkrzydel), require(script.Parent.DaneRoju)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 krem, 2 mięta, 3 limonka, 4 złoto, 5 pomarańcz, 6 magenta, 7 morska zieleń, 8 ciemny (pyszczek)
local TONY = { RGB(244, 255, 214), RGB(58, 238, 178), RGB(146, 242, 88), RGB(255, 210, 62), RGB(255, 146, 34), RGB(255, 62, 142), RGB(14, 142, 128), RGB(36, 12, 30) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili olbrzym siłuje się z obroną
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local N = 48 -- motyli w roju: 42 zielone i 6 różowych; złoty jest jeden i leci osobno
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu (kamera stoi z lewej), DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local WPROST = -BZ -- w siłowaniu olbrzym patrzy na bramkę, ale na tyle obrócony od kamery, żeby było widać cały pysk
local LOT -- { czas, ile studów w stronę bramki, wysokość, w prawo }
local function tor(t) return START + KIER * klucze(LOT, t, 2) + Y * klucze(LOT, t, 3) + PRAWO * klucze(LOT, t, 4) end
local function pchniecie(t) -- 0–1: podmuch wciska piłkę w obronę
	local w = 0
	for _, s in P.BICIA do w = max(w, gladko(s - 0.05, s + 0.06, t) * (1 - gladko(s + 0.12, s + 0.42, t))) end
	for _, s in P.BICIA2 do w = max(w, 1.2 * gladko(s - 0.05, s + 0.06, t) * (1 - gladko(s + 0.12, s + 0.42, t))) end
	return w
end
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
local UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 14.10, WRACA -- (gol) piłka wraca do strzelca łukiem
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return C + Y * (0.16 * gladko(2.86, 3.02, t) * (1 - gladko(3.04, U1, t))) -- podskakuje, gdy wpada w nią rój
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local s = gladko(KON, KON + 0.3, t) * (1 - gladko(P.SYPIE, 8.0, t) * (1 - gladko(P.ODRADZA, P.ODRADZA + 0.08, t))) * (1 - gladko(PCHA - 0.15, PCHA, t))
		return PK + (BX * (0.045 * sin(t * 59)) + Y * (0.045 * sin(t * 51 + 1))) * s - BZ * (0.34 * pchniecie(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then
		local x = udzial(PCHA, TE, t)
		return PK:Lerp(T, x ^ 1.25) + Y * (0.9 * 4 * x * (1 - x))
	end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		return BRAMA * V3(HIT.X + 0.7 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (5 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 5.2, 26, 0, t - NIES1, 0.40)
end
-- przed kopnięciem i gdy złoty siedzi na niej drugi raz, piłka się nie kręci
local OBR = if GOL
	then { { 0, 0 }, { 2.80, 0 }, { U1, 1.2 }, { U1 + 0.25, 5 }, { P.OLBRZYM, 14 }, { P.NURKUJE, 15 }, { KON, 25 }, { P.SYPIE, 40 }, { 7.95, 41 }, { P.ODRADZA, 41 }, { PCHA, 56 }, { TE, 63 }, { TE + 1.4, 20 * pi }, { NIES0, 20 * pi }, { NIES1 + 0.1, 16 * pi }, { D, 16 * pi } }
	else { { 0, 0 }, { 2.80, 0 }, { U1, 1.2 }, { U1 + 0.25, 5 }, { P.OLBRZYM, 14 }, { P.NURKUJE, 15 }, { KON, 25 }, { P.SYPIE, 40 }, { 7.95, 41 }, { P.ODRADZA, 41 }, { PCHA, 56 }, { Czas.LAP, 60 }, { Czas.RZUT, 60 }, { WRACA, 53 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.16 }, { P.OLBRZYM, 0.18 }, { KON, 0.42 }, { P.ODRADZA, 0.26 }, { P.BICIA2[1], 0.14 } }
for _, s in P.BICIA do table.insert(M.WSTRZASY, { s, 0.12 }) end
for _, w in if GOL then { { P.KLASK, 0.26 }, { TE, 0.36 }, { P.HERB, 0.14 } } else { { PCHA, 0.18 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: z lewej za kotkiem (przy lewym płocie z prawej), blisko motylka, potem za piłką; od uderzenia zwykła kamera pojedynku, po golu szeroki kadr na bramkę
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local FINAL_KAT = 0.10
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local STAD = 0 -- z której strony piłki stoi kamera, gdy zrywa się rój (radiany od kierunku lotu w prawo)
local KON_D, KON_H, KON_Y = 27, 3.2, 8.2 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy
local SZCZYT, SZCZYT_K = ZERO, ZERO -- (gol) gdzie siada olbrzym i skąd patrzy na niego kamera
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
local function ustawKoniec(pol)
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(0.4, 0, 0)
	local a, b = G + dir * KON_D + Y * KON_H, G + Y * KON_Y
	SZCZYT = G + dir * 1.6 + (-dir):Cross(Y) * (0.30 * min(pol, 0.8) * (KON_D - 1.6)) + Y * 9.6
	SZCZYT_K = a
	return a, b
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
		local x = gladko(4.62, 5.30, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	local bl = gladko(7.85, 8.50, t) * (1 - wyjscie(udzial(P.ODRADZA - 0.03, 9.82, t), 2.6)) -- został tylko złoty: kamera podjeżdża do niego, a gdy olbrzym wraca, odskakuje
	if bl > 0 then
		local od = p - PK
		local bok = max(math.atan2(od:Dot(BX), od:Dot(BZ)), 0.20) -- trochę z góry i nigdy z lewej strony bramki: tam zasłaniają go łapy tytana
		p, cel = p:Lerp(PK + (BZ * cos(bok) + BX * sin(bok)) * 8.4 + Y * 5.2, bl), cel:Lerp(PK + Y * 0.8, bl)
	end
	if GOL then
		local a, b = ustawKoniec(pol)
		local x = gladko(PCHA - 0.05, TE + 0.36, t) * (1 - gladko(14.35, 15.1, t))
		p, cel = p:Lerp(a, x), cel:Lerp(b, x)
		if t > 6 then -- kotek ląduje z lewej, blisko kamery, przodem do niej; stoi względem kamery, więc niczego nie zasłania
			local ku = ((p - cel) * POZIOM).Unit
			local praw = (-ku):Cross(Y)
			local d = 13.5
			local przod = (ku + praw * 0.30).Unit
			Kot.SCENA = { p * POZIOM - ku * d - praw * (0.54 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
		end
	end
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, PRAWO = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local h = max(e * 0.45, e - 9.5) -- tu olbrzym zawisa i się rozwija
	LOT = {
		{ U1, 0, RP, 0 }, { 3.22, 0.10 * h, 1.7, 0 }, { 3.62, 0.60 * h, 4.7, 0 }, { P.OLBRZYM, h, 6.3, 0 }, { P.NURKUJE, h - 0.7, 7.0, 0 },
		{ 4.60, h + 0.06 * (e - h), 6.8, 0 }, { 4.80, h + 0.44 * (e - h), 5.4, 0 }, { KON, e, PK.Y, 0 }, { KON + 0.2, e + 4, PK.Y - 0.6, 0 },
	}
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a1, a2, a25
	for _, st in { 1, -1 } do
		STRONA = st
		a1, a2, a25 = bezpiecznie(START, 80, 11), bezpiecznie(START, 92, 14.5), bezpiecznie(START + k, 104, 14.5)
		if min(a1, a2, a25) > 54 and max(a1, a2, a25) < 140 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	STAD = -STRONA * rad(a2)
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- z prawej strony kotek stoi na lewo od piłki, a lewy bok ekranu zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (h * 0.5), 160, 15), bezpiecznie(START + k * h, 168, 15.5)
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.28, 0.5 * (166 + a1), 14.5, 5.2, 3.3, x(0.24, 0.40), 1.9 },
		{ 0.95, a1 + 5, 11.8, 3.0, 2.7, x(0.10, 0.52), 0.7 }, { 1.92, a1, 9.8, 2.2, 2.1, x(-0.02, 0.56), 0.2 },
		{ 2.36, a2, 14.0, 5.0, 2.9, x(0.12, 0.36), 0.1 }, { 2.72, a2 + 2, 15.0, 5.6, 2.9, x(0.12, 0.34), 0.1 }, { 2.90, a2 + 5, 14.5, 4.6, 2.8, x(0.04, 0.28), 0.1 },
		{ 3.10, a25, 14.5, 3.6, 2.8, x(-0.10, 0.16), 0 }, { 3.30, mix(a25, a3, 0.45), 14.0, 3.6, 3.2, x(-0.26, -0.08), 0 }, { 3.55, mix(a25, a3, 0.86), 14.0, 4.0, 4.6, -0.26, 0 }, { 4.02, a4, 15.0, 4.4, 6.2, -0.27, 0 },
		{ 4.42, a4 + 1, 15.6, 4.6, 6.6, -0.27, 0 }, { 4.78, a4, 16.0, 5.2, 5.2, -0.10, 0 }, { 5.35, a4, 17.0, 5.6, 4.6, 0, 0 },
	}
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	WPROST = poziom((BZ * cos(psi) + BX * sin(psi)) * -0.72 - BZ * 0.28, -BZ)
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
	ustawKoniec(0.70)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end

---------------------------------------------------------------- olbrzym: poza skrzydeł (stopnie)
-- czas, przednie do przodu (+) albo do tyłu (−), tylne tak samo, przednie w górę, tylne w górę, czułki, odwłok
local RUCH = {
	{ 3.90, -84, -86, -16, 12, 50, 26 }, { 3.99, -82, -86, -14, 12, 50, 26 }, -- złożony, schowany za piłką
	{ 4.06, 14, -26, 7, -5, -46, -14 }, { 4.11, 11, 15, 6, -7, -26, -16 }, { 4.18, -6, -2, 3, 1, 16, 4 }, { 4.27, 1, -4, 4, 0, -4, 0 }, -- rozwija się z trzaskiem, tylne doganiają
	{ 4.40, 8, 5, 7, -2, -8, -4 }, { 4.52, -58, -30, -6, 8, 34, 18 }, { 4.62, -76, -74, -14, 12, 46, 24 }, { 4.90, -79, -82, -16, 12, 48, 24 }, -- nabiera powietrza, składa się i nurkuje
	{ KON, 2, -34, 9, -5, -52, -22 }, { 5.06, 9, 4, 11, -7, -32, -18 }, { 5.18, -10, 6, 5, 0, 16, 4 }, { 5.25, -18, -10, 3, 0, 4, 0 }, -- hamuje: skrzydła na oścież
}
-- jedno machnięcie w siłowaniu: długi zamach, przytrzymanie, szybkie uderzenie, tylne się spóźniają; kończy się tuż za płaszczyzną skrzydeł (dalej chowałyby się w obronie), więc w chwili ciosu widać cały pysk
local function uderzenie(s, sila)
	for _, w in {
		{ s - 0.34, -20, -14, 2, 0, 4, 0 }, { s - 0.11, -62 * sila, -44 * sila, -4, 6, 30, 14 }, { s - 0.05, -64 * sila, -58 * sila, -5, 8, 34, 16 },
		{ s + 0.03, 10 * sila, -22, 11, -5, -40, -18 }, { s + 0.10, 4, 8 * sila, 9, -7, -22, -12 }, { s + 0.17, -5, 5, 6, -4, -4, -4 }, { s + 0.30, -16, -8, 3, 0, 8, 2 },
	} do table.insert(RUCH, w) end
end
uderzenie(P.BICIA[1], 0.86)
uderzenie(P.BICIA[2], 1)
uderzenie(P.BICIA[3], 1.06)
for _, w in {
	{ P.SYPIE, -26, -24, -6, 6, 22, 10 }, { 7.80, -38, -30, -14, 12, 46, 22 }, { P.ZGASL, -52, -46, -24, 18, 74, 34 }, -- słabnie, skrzydła opadają
	{ P.ODRADZA - 0.04, -84, -86, -14, 12, 50, 26 }, { P.ODRADZA + 0.05, 18, -24, 10, -6, -54, -20 }, { P.ODRADZA + 0.13, 12, 20, 8, -8, -28, -16 }, { P.ODRADZA + 0.20, -14, -8, 4, 0, 12, 4 },
} do table.insert(RUCH, w) end
uderzenie(P.BICIA2[1], 1.1)
for _, w in {
	{ P.NAPINA, -16, -12, 3, 0, 6, 0 }, { 10.66, -76, -66, -8, 10, 40, 20 }, { 10.83, -84, -84, -10, 12, 46, 24 }, -- wielki zamach
} do table.insert(RUCH, w) end
if GOL then
	for _, w in {
		{ P.KLASK, 80, 40, 6, -6, -60, -30 }, { P.KLASK + 0.06, 86, 78, 6, -8, -44, -26 }, { P.KLASK + 0.18, 20, 46, 12, -6, 10, -10 }, -- klaśnięcie i odrzut
		{ P.KLASK + 0.32, -62, -30, -8, 8, 40, 16 }, { 11.50, 70, 60, -12, 10, 40, 20 }, { P.HERB - 0.06, 82, 84, -14, 12, 48, 24 }, -- leci nad bramkę i zasłania się skrzydłami jak kurtyną
		{ P.HERB + 0.03, -16, 22, 10, -6, -46, -18 }, { P.HERB + 0.10, -12, -18, 8, -8, -20, -16 }, { P.HERB + 0.22, 6, 2, 4, 0, 12, 4 }, { P.HERB + 0.36, 0, 2, 5, 0, -4, 0 },
		{ P.MRUGA, 2, 0, 5, 0, 0, 0 }, { 12.70, 3, 2, 5, 0, 2, 0 }, { P.ROZSYPUJE, 10, 8, 9, -3, -14, -6 }, { P.ROZSYPUJE + 0.6, -8, -6, 12, 0, 10, 0 },
	} do table.insert(RUCH, w) end
else
	for _, w in { { P.KLASK, -20, -56, 0, 6, 10, 10 }, { PCHA, 8, -10, 4, 4, 14, 10 }, { PCHA + 0.4, -20, -16, -10, 10, 40, 20 }, { PCHA + 1.2, -34, -30, -20, 16, 60, 30 } } do table.insert(RUCH, w) end
end
local SK = { { 3.96, 0.42 }, { 4.02, 0.80 }, { 4.08, 1.06 }, { 4.18, 0.99 }, { 4.28, 1 }, { 7.6, 1 }, { P.ZGASL, 0.80 }, { P.ODRADZA - 0.02, 0.42 }, { P.ODRADZA + 0.07, 1.36 }, { P.ODRADZA + 0.22, 1.22 }, { PCHA, 1.24 }, { D, 1.24 } }
local SLONCE = 0.76 -- złoty wybuch ma ciasno otaczać piłkę i nie wchodzić na oczy
local BAZA, HERB = 2.6, 3.6 -- wielkość w siłowaniu i nad bramką
local function kat(v) return math.atan2(-v.X, -v.Z) end -- obrót wokół Y, przy którym −Z patrzy w kierunku v
local function ku(a, b, x) return a + ((b - a + pi) % TAU - pi) * x end -- najkrótszą drogą

-- Gdzie jest olbrzym: środek (tam, gdzie piłka, czyli nos), −Z do przodu, i skala. Wszystko na boisku; pb: piłka.
function M:_gdzie(t, pb, kam)
	local rosnie = klucze(SK, t, 2)
	local s = BAZA * rosnie
	if t < KON + 0.12 then
		local fw = (pb - kam).Unit
		local d = (pb - kam).Magnitude
		local wLocie = 1 - gladko(P.NURKUJE + 0.05, KON - 0.05, t)
		s *= mix(1, 0.226 * 0.70 * d / BAZA, wLocie)
		local v = (tor(min(KON, t + 0.02)) - tor(max(U1, t - 0.02)))
		v = if v.Magnitude > 1e-3 then v.Unit else KIER
		local stoi = CFrame.lookAlong(ZERO, fw) * KAT(0, 0, 0.05 * sin(6 * (t - 4)))
		local nur = CFrame.lookAlong(ZERO, v) * KAT(rad(-46), 0, 0)
		local wal = CFrame.lookAlong(ZERO, WPROST)
		local q = gladko(P.NURKUJE, P.NURKUJE + 0.18, t)
		local w = gladko(KON - 0.16, KON, t)
		return CF(pb + fw * mix(0.45, 0.1, q)) * stoi:Lerp(nur, q):Lerp(wal, w), s, s / rosnie * mix(0.66, 1, gladko(3.97, 4.07, t))
	end
	local wp = WPROST
	local cofa = 0.9 * gladko(P.NAPINA + 0.02, 10.80, t) * (1 - gladko(P.KLASK - 0.06, P.KLASK, t))
	local gas = gladko(P.SYPIE, P.ZGASL, t) * (1 - gladko(P.ODRADZA - 0.06, P.ODRADZA, t))
	local p = pb - wp * (0.05 + cofa) - Y * (0.5 * gas) + Y * (0.10 * sin(5 * t)) * gladko(KON + 0.2, KON + 0.6, t)
	local spada = if GOL then 0 else gladko(PCHA + 0.1, PCHA + 1.3, t) -- obrona: osuwa się i przechyla
	local cf = CF(p - Y * (1.7 * spada)) * CFrame.lookAlong(ZERO, wp) * KAT(rad(-6) * pchniecie(t) + rad(10) * cofa + rad(16) * spada, 0, 0.05 * sin(2.3 * t) + 0.20 * gas + 0.22 * spada)
	if not GOL or t <= P.KLASK then return cf, s end
	-- gol: odrzut po klaśnięciu niesie go w górę nad bramkę, w locie odwraca się przodem do gracza
	local x = udzial(P.KLASK + 0.02, P.HERB, t)
	x = 1 - (1 - x) ^ 2.2
	local od = PK - wp * 0.05
	local cel = SZCZYT + Y * (0.28 * sin(2.2 * (t - P.HERB)) - 0.55 * exp(-9 * max(0, t - P.HERB)) * gladko(P.HERB - 0.08, P.HERB, t))
	local q = od:Lerp(cel, x) + Y * (8.5 * 4 * x * (1 - x)) -- wysokim łukiem, żeby w chwili gola nie zasłaniał bramki
	local doK = poziom(SZCZYT_K - SZCZYT, BZ)
	local a = ku(kat(wp), kat(doK), gladko(0.05, 0.95, x))
	local mruga = gladko(P.MRUGA - 0.06, P.MRUGA + 0.06, t) * (1 - gladko(P.MRUGA + 0.40, P.MRUGA + 0.62, t))
	local pochyl = rad(8) * gladko(0.8, 1, x) -- patrzy trochę w dół, na boisko
	return CF(q) * KAT(0, a, 0) * KAT(-pochyl, 0, rad(-9) * mruga), mix(s, HERB, gladko(0.1, 0.95, x))
end
function M:_poza(t)
	local q = {}
	for i = 2, 7 do q[i] = klucze(RUCH, t, i) end
	local spoz = klucze(RUCH, t - 0.035, 2) - q[2]
	local spoz2 = klucze(RUCH, t - 0.05, 3) - q[3]
	local drzy = 1.4 * sin(t * 47) * gladko(KON, KON + 0.2, t) * (1 - gladko(P.SYPIE, 7.8, t))
	local function skrz(b, g, z) return KAT(0, 0, rad(z * g)) * KAT(0, rad(z * b), 0) end
	local kr, kr2 = math.clamp(0.10 * spoz, -5, 5), math.clamp(0.10 * spoz2, -5, 5)
	return {
		PrzodP = skrz(q[2] + drzy, q[4], 1), PrzodL = skrz(q[2] - drzy, q[4], -1),
		TylP = skrz(q[3], q[5], 1), TylL = skrz(q[3], q[5], -1),
		SkrajP = KAT(0, rad(kr), 0), SkrajL = KAT(0, rad(-kr), 0), Skraj2P = KAT(0, rad(kr2), 0), Skraj2L = KAT(0, rad(-kr2), 0),
		CzulekP = KAT(rad(q[6]), 0, rad(-3 * sin(7 * t))), CzulekL = KAT(rad(q[6]), 0, rad(3 * sin(7 * t + 1))),
		Odwlok = KAT(rad(q[7]), 0, rad(4 * sin(4 * t))), Glowa = KAT(rad(-0.2 * q[6]), 0, 0),
	}
end
-- oczy: 0 zamknięte, 1 przymknięte, 2 otwarte (lewe, prawe w układzie rzeźby; nad bramką lewe jest po prawej stronie ekranu)
local function oczy(t)
	if t < P.OCZY then return 0, 0 elseif t < P.OCZY + 0.045 then return 1, 1 elseif t < 7.66 then return 2, 2 elseif t < 7.90 then return 1, 1 elseif t < P.ODRADZA + 0.05 then return 0, 0 end
	if not GOL then return if t < PCHA + 0.25 then 2 else 1, if t < PCHA + 0.25 then 2 else 1 end
	if t < P.KLASK + 0.10 then return 2, 2 elseif t < P.HERB + 0.12 then return 0, 0 elseif t < P.HERB + 0.17 then return 1, 1 elseif t < P.MRUGA then return 2, 2 end
	if t < P.MRUGA + 0.045 then return 1, 2 elseif t < P.MRUGA + 0.34 then return 0, 2 elseif t < P.MRUGA + 0.39 then return 1, 2 elseif t < P.ROZSYPUJE - 0.06 then return 2, 2 end
	return 0, 0
end
local function kosc(nazwa) return if nazwa:find("[LP]$") then nazwa:sub(1, -2) else nazwa end -- bez strony
local LAMPKI = { Przod = true, Tyl = true, Skraj = true, Skraj2 = true, Oko = true, Pol = true, Zam = true, Slonce = true } -- części z neonu
local KOLEJ = { Skraj = 0, Skraj2 = 0.10, Tyl = 0.26, Przod = 0.34, Oko = 0.34, Zrenica = 0.34, Pol = 0.34, Zam = 0.34, Czulek = 0.46, Odwlok = 0.54, Glowa = 0.62, Slonce = 0.66, Tulow = 0.70 } -- kolejność znikania: od końców skrzydeł do tułowia
-- 0–1: ile zostało z części; `sypie`: początki rozsypywania { od, w ile sekund }
local function zostalo(t, nazwa)
	local k = if nazwa == "Slonce" and not (GOL and t > P.HERB) then 0.12 else KOLEJ[kosc(nazwa)] or 0.5 -- gdy olbrzym słabnie, najpierw gaśnie słońce; nad bramką jest pyszczkiem i zostaje prawie do końca
	if t < P.ODRADZA - 0.02 then return 1 - gladko(P.SYPIE + 0.75 * k, P.SYPIE + 0.75 * k + 0.30, t) end
	if GOL then return 1 - gladko(P.ROZSYPUJE + 0.42 * k, P.ROZSYPUJE + 0.42 * k + 0.22, t) end
	k = min(k, 0.56) -- obrona: sam tułów nie wisi długo bez skrzydeł
	return 1 - gladko(PCHA + 0.12 + 0.9 * k, PCHA + 0.12 + 0.9 * k + 0.30, t)
end
function M:_olbrzym(t, pb, kam)
	local rz = self.rz
	local jest = (t > 3.97 and t < P.ZGASL + 0.15) or (t > P.ODRADZA - 0.03 and t < (if GOL then P.ROZSYPUJE + 0.75 else PCHA + 1.35))
	local cf, s, zarys = self:_gdzie(math.clamp(t, 3.5, 13.6), pb, kam)
	self.cf, self.sk, self.skZ, self.olbP = cf, s, zarys or s, cf.Position -- skZ: wielkość zarysu, zanim olbrzym się rozwinie
	if not jest then
		rz:schowaj()
		return
	end
	local bylo = rz.wl
	rz:ustaw(cf, s, self:_poza(t))
	if not bylo then self.okoL, self.okoP = nil, nil end
	local l, p = oczy(t)
	for bok, st in { L = l, P = p } do
		local n = "oko" .. bok
		if self[n] ~= st then
			self[n] = st
			rz.k["Oko" .. bok].m.Transparency = if st == 2 then 0 else 1
			rz.k["Zrenica" .. bok].m.Transparency = if st == 2 then 0 else 1
			rz.k["Pol" .. bok].m.Transparency = if st == 1 then 0 else 1
			rz.k["Zam" .. bok].m.Transparency = if st == 0 then 0 else 1
		end
	end
	local sypie = (t > P.SYPIE and t < P.ODRADZA - 0.02) or t > (if GOL then P.ROZSYPUJE else PCHA)
	local puls = mix(SLONCE, 0.96, gladko(P.KLASK + 0.1, P.HERB, t)) * (1 + 0.06 * sin(9 * t) + 0.25 * exp(-9 * abs(t - P.OLBRZYM)) + 0.4 * exp(-9 * abs(t - KON)) + 0.5 * exp(-7 * abs(t - P.ODRADZA - 0.05)) + 0.25 * exp(-9 * abs(t - P.HERB - 0.03)))
	local zrenica = 1.25 - 0.40 * gladko(P.OCZY + 0.10, P.OCZY + 0.18, t) + 0.40 * gladko(P.HERB, P.HERB + 0.1, t) -- źrenice zwężają się na widok bramki
	for _, x in rz.lista do
		local w = if sypie then zostalo(t, x.nazwa) else 1
		local r = if x.nazwa == "Slonce" then V3(puls, puls, 0.8) * w elseif x.nazwa == "ZrenicaL" or x.nazwa == "ZrenicaP" then V3(zrenica, 1, 1) * w elseif w < 1 then V3(w, w, w) else nil
		if r then
			x.skala = r
			x.m.Size = x.b * (V3(max(r.X, 0.01), max(r.Y, 0.01), max(r.Z, 0.01)) * s)
		end
	end
	self:_barwi(t)
end
local BIEL, SZARY = Color3.new(1, 1, 1), RGB(150, 150, 140)
function M:_barwi(t) -- pełna barwa, a gaśnie do przygaszonej
	local g = max(gladko(P.SYPIE, P.ZGASL - 0.2, t) * (1 - gladko(P.ODRADZA - 0.05, P.ODRADZA, t)), if GOL then 0 else gladko(PCHA, PCHA + 0.5, t))
	g = (g * 10 + 0.5) // 1 / 10
	if self.gBylo == g then return end
	self.gBylo = g
	local c = BIEL:Lerp(SZARY, g)
	for _, x in self.rz.lista do
		if x.m then
			if LAMPKI[kosc(x.nazwa)] then x.m.Color = c else Mix.barwa(x.m, c) end
		end
	end
end

---------------------------------------------------------------- rój
local TYPY, WIELK = {}, { 1.25, 1.2, 1.35 } -- numer wzoru każdego motyla
for i = 1, N do TYPY[i] = if i > 42 then "Rozowy" .. ((i - 43) % 3 + 1) else "Zielony" .. ({ 1, 3, 2, 3, 2 })[(i - 1) // 2 % 5 + 1] end -- para: ten sam wzór po obu stronach
-- zarys skrzydeł z banera (jednostki rzeźby), jedna strona; rozłożony na 21 miejsc w równych odstępach
local ZARYS, OCZKA = {}, { V3(77, 32, 0) * 0.0128, V3(111, 48, 0) * 0.0128, V3(145, 65, 0) * 0.0128 }
do
	local l = { 10, 24, 37, 50, 76, 71, 113, 94, 145, 128, 170, 158, 187, 158, 199, 130, 212, 96, 227, 62, 230, 28, 208, 5, 193, -15, 210, -40, 202, -72, 179, -97, 161, -120, 143, -136, 120, -127, 96, -118, 68, -112, 40, -91, 16, -58 }
	local pkt, s = {}, { 0 }
	for i = 1, #l, 2 do table.insert(pkt, V3(l[i], l[i + 1], 0) * 0.0128) end
	for i = 2, #pkt do s[i] = s[i - 1] + (pkt[i] - pkt[i - 1]).Magnitude end
	for k = 1, 21 do
		local d, i = s[#s] * (k - 0.5) / 21, 1
		while s[i + 1] < d do i += 1 end
		ZARYS[k] = pkt[i]:Lerp(pkt[i + 1], (d - s[i]) / (s[i + 1] - s[i]))
	end
end
local function miejsceZarysu(i) -- → punkt w układzie rzeźby
	local z = if i % 2 == 1 then 1 else -1
	local q = if i > 42 then OCZKA[(i - 43) // 2 + 1] else ZARYS[(i + 1) // 2]
	return V3(q.X * z, q.Y, 0)
end
-- PODWAJANIE: 2, 4, 8, 16 i cała chmura (48). Każde podwojenie to jeden wspólny skok: krąg na trawie przeskakuje dalej, z niego wyskakują nowe motyle, a wszystkie poprzednie razem z nimi
-- machają i podskakują. Pierwsze są wielkie, jasne (co drugi różowy) i najbliżej kamery, każde następne mniejsze i gęstsze.
local SKOKI = { 2.00, 2.20, 2.40, 2.57, 2.71 }
local SKALA_FALI, PROMIEN = { 1.55, 1.40, 1.20, 1.10, 1.05 }, { 1.8, 3.2, 4.1, 5.2, 6.8 }
-- gdzie wyskakują: w bok od piłki i w stronę kamery (rzędy 2, 2, 4, 8, więc widać, że każdy rząd jest dwa razy dłuższy); ostatnia fala dookoła
local RZEDY = { { { -1.3, 1.2 }, { 1.3, 1.2 } }, { { -2.7, 2.0 }, { 2.7, 2.0 } }, { { -3.2, 3.0 }, { -1.05, 3.5 }, { 1.05, 3.5 }, { 3.2, 3.0 } }, { { -5.7, 2.6 }, { -4.1, 3.9 }, { -2.5, 4.5 }, { -0.85, 4.8 }, { 0.85, 4.8 }, { 2.5, 4.5 }, { 4.1, 3.9 }, { 5.7, 2.6 } } }
local function krag(t) -- promień złotego kręgu na trawie: rusza z piłki i staje przy każdej fali
	local r = 0.5
	for f, s in SKOKI do r += (PROMIEN[f] - (if f > 1 then PROMIEN[f - 1] else 0.5)) * wyjscie(udzial(if f == 1 then P.MACH else s - 0.03, s + 0.07, t), 2) end
	return r + 1.4 * udzial(SKOKI[5] + 0.05, SKOKI[5] + 0.4, t)
end
local ZRYW = {}
do
	local wolne, i = {}, 0
	for k = 1, 6 do table.insert(wolne, 42 + k) table.insert(wolne, ({ 1, 2, 11, 12, 21, 22 })[k]) end -- na przemian różowy i duży zielony
	for k = 1, 42 do if not table.find(wolne, k) then table.insert(wolne, k) end end
	for f = 1, 5 do
		local ile = if f < 5 then #RZEDY[f] else 32
		for j = 1, ile do
			i += 1
			local nr = wolne[i]
			local r, fi = mix(3.6, 7.6, los(nr, 6)), TAU * (j + 0.6 * los(nr, 7)) / ile
			if f < 5 then
				local q = RZEDY[f][j]
				r, fi = sqrt(q[1] ^ 2 + q[2] ^ 2), math.atan2(-q[1], q[2]) -- od strony kamery; −: z jej prawej strony kąt maleje
			end
			ZRYW[nr] = { f = f, t = SKOKI[f] + (if f < 5 then 0 else 0.07 * los(nr, 5)), r = r, fi = fi, h = if f < 5 then 0.5 else 1.6 * los(nr, 8) - 0.4 }
		end
	end
end
local function skok(t) -- ile minęło od ostatniego podwojenia i która to fala
	local w, n = 9, 0
	for f, s in SKOKI do if t >= s then w, n = t - s, f end end
	return w, n
end
local function wzlot(i, t) -- skokami w górę, a od P.WCIAGA wirem w piłkę
	local z = ZRYW[i]
	local w = gladko(2.76, 3.07, t)
	local h = 0.1
	for f = z.f, #SKOKI do h += (if f == z.f then 1.5 + z.h else 0.85) * wyjscie(udzial(SKOKI[f], SKOKI[f] + 0.15, t), 3) end
	local r = mix(z.r, 0.3, w ^ 1.2)
	local fi = STAD + z.fi + 5.4 * w ^ 1.4
	return START + KIER * (cos(fi) * r) + PRAWO * (sin(fi) * r) + Y * mix(h, RP + 0.1, w)
end
local function strumien(i, t) -- trzy prądy oplatają piłkę i ciągną się za nią; → miejsce, na zewnątrz od toru, kierunek
	local q = (i - 0.5) / N
	local op = 0.25 * q
	local c = tor(max(U1, t - 0.05 - op)) -- krok za piłką: po kopnięciu to ona prowadzi i widać ją przed rojem
	local v = tor(max(U1 + 0.02, t - op)) - tor(max(U1, t - op - 0.03))
	v = if v.Magnitude > 1e-3 then v.Unit else KIER
	local pr = poziom(v:Cross(Y), PRAWO)
	local fi = i % 3 * TAU / 3 + 11 * (t - U1) - 24 * op
	local r = pr * cos(fi) + pr:Cross(v) * sin(fi)
	return c + r * ((1.25 + 0.9 * q) * gladko(U1 - 0.02, U1 + 0.10, t)), r, (v + r:Cross(v) * 0.7).Unit
end

function M:_motyl(i, p, przod, gora, a, s)
	local k = self.mot[i]
	s *= k.w * gladko(3, 8, (p - self.kam).Magnitude) -- tuż przed kamerą zasłoniłby pół kadru
	local jest = s > 0.06
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	a, s = math.round(a * 16) / 16, math.round(s * 24) / 24
	if k.a ~= a or k.s ~= s then
		k.a, k.s = a, s
		k.m.Size = k.b * V3(max(0.05, cos(a)), max(0.05, sin(a)), 1) * s
	end
	local x = przod:Cross(gora)
	x = if x.Magnitude > 1e-3 then x.Unit else PRAWO
	przod = przod.Unit
	L.stan(k.m, CFrame.fromMatrix(p, x, x:Cross(przod), -przod))
end
local function leci(f, i, t, h) -- kierunek lotu z samej drogi
	local v = f(i, t + (h or 0.02)) - f(i, t - (h or 0.02))
	return if v.Magnitude > 1e-3 then v.Unit else KIER
end
local function macha(i, t) return P.machniecie(P.faza(t) * (1.1 - 0.12 * (i % 3)) + los(i, 9)) end

-- Prądy powietrza: motyle z jednego podmuchu lecą razem, rozchodzą się wokół celu i gasną
local function podmuch(i, j, ile, e, zyc, od, k, bok, zas, szer)
	local a, b = los(i, 21), los(i, 22)
	local x = e / (zyc * (0.8 + 0.3 * a))
	if x <= 0 or x >= 1 then return ZERO, k, 0 end
	local fi = TAU * (j + 0.3 * a) / ile
	local g = (bok * cos(fi) + Y * (0.8 * sin(fi)))
	local w = wyjscie(x, 2)
	local p = od + g * (0.8 + (1.6 + 2.6 * b) * szer * w ^ 0.7) + k * (zas * (0.6 + 0.4 * b) * w) + Y * (0.5 * sin(7 * x + i))
	return p, (k * 2 + g * (1 - x)).Unit, 1.25 * min(1, x * 8) * (1 - gladko(0.55, 1, x))
end

-- podmuch każdego machnięcia wieje w górę, obrońcy w twarz: wprost przed siebie zasłaniałyby go same skrzydła
local function powiew(i, t)
	for n, b in P.BICIA do
		local e = t - b + 0.02
		if e > 0 and e < 0.8 and (i + n) % 3 == 0 then return podmuch(i, i // 3, 16, e, 0.72, PK + Y * 1.6, (WPROST + Y * 0.75).Unit, WPROST:Cross(Y), 9, 1) end
	end
	return ZERO, KIER, 0
end

function M:_roj(t, pb, kam)
	local cf, s = self.cf, if t < 4.5 then self.skZ else self.sk
	local fw = (pb - kam).Unit
	for i = 1, N do
		local p, przod, gora, a, w = ZERO, KIER, Y, 0.5, 0
		local q = (i - 0.5) / N
		if t < P.ZRYW - 0.01 then
			w = 0
		elseif t < U1 then
			local e = t - ZRYW[i].t
			if e > 0 then
				local ruch, z = skok(t), ZRYW[i]
				local wir = gladko(2.76, 2.92, t)
				p = wzlot(i, t)
				-- w skoku pokazuje się kamerze grzbietem, w wirze leci przed siebie
				local dok = (kam - p).Unit
				gora = (Y * 0.55 + dok):Lerp(Y, wir).Unit
				przod = (Y + PRAWO * (0.35 * sin(i * 2.1)) + KIER * (0.35 * cos(i * 2.1))):Lerp(leci(wzlot, i, t), wir)
				przod = (przod - gora * przod:Dot(gora)).Unit
				a = mix(rad(klucze({ { 0, 80 }, { 0.04, 4 }, { 0.09, 8 }, { 0.19, 62 } }, ruch, 2)), macha(i, t), wir)
				w = SKALA_FALI[z.f] * sprezyscie(udzial(0, 0.10, e)) * (1 - 0.7 * gladko(2.84, 3.05, t)) * (1 - gladko(3.03, 3.08, t))
			end
		elseif t < 4.50 then
			local z = miejsceZarysu(i)
			local wz = gladko(3.55 + 0.12 * los(i, 11), 3.90 + 0.10 * los(i, 12), t)
			p, gora, przod = strumien(i, t)
			a = 0.75 * macha(i, t)
			w = 1.3 * gladko(U1 + 0.05 + 0.13 * q, U1 + 0.14 + 0.13 * q, t)
			if wz > 0 then -- zarys skrzydeł: płasko, grzbietem do kamery
				local c = cf * (z * s)
				local r = c - pb
				p = p:Lerp(c, wz) + (r:Cross(fw).Unit) * (1.3 * sin(pi * wz))
				przod = przod:Lerp((r - fw * r:Dot(fw)).Unit, wz)
				gora = gora:Lerp(-fw, wz)
				a = mix(a, 0.10 + 0.22 * (0.5 + 0.5 * sin(24 * t + 2.4 * i)), wz)
			end
			-- skrzydła się otwierają: jedne motyle wtapiają się w brzeg, co trzeci odlatuje w bok
			local e = t - (3.985 + 0.012 * abs(z.X))
			if e > 0 then
				if i % 3 == 0 and i <= 42 then
					p += (cf * (z * s) - pb).Unit * (4.6 * wyjscie(udzial(0, 0.42, e), 3)) + Y * (0.6 * e)
					w *= 1 - gladko(0.12, 0.42, e)
				else
					w *= 1 - gladko(0, 0.045, e)
				end
			end
		elseif t < KON then -- nurkowanie: dwa warkocze z końców skrzydeł
			if i <= 24 then
				local op = 0.26 * (i / 24)
				local tt = max(4.46, t - op)
				local z = if i % 2 == 0 then 1 else -1
				local v = (tor(min(KON, tt + 0.02)) - tor(tt - 0.02)).Unit
				p = tor(tt) + PRAWO * (z * (1.0 + 1.5 * op / 0.26)) + Y * (1.1 + 0.5 * sin(9 * op + 12 * t))
				przod, a = v, macha(i, t)
				w = gladko(4.50, 4.62, t) * (1 - 0.6 * op / 0.26) * (1 - gladko(KON - 0.05, KON, t))
			end
		elseif t < P.SYPIE then
			local wp = WPROST
			local bok = wp:Cross(Y)
			if t < P.BICIA[1] - 0.02 and i <= 26 then -- uderzenie: rozbryzg na wszystkie strony, za skrzydłami, żeby nie zasłaniał pyska
				p, przod, w = podmuch(i, i, 26, t - KON + 0.01, 0.54, PK + Y * 0.8, (Y * 0.6 + wp * 0.3).Unit, bok, 1.6, 3.4)
			end
			local q1, q2, q3 = powiew(i, t)
			if q3 > 0 then p, przod, w = q1, q2, q3 end
			a = macha(i, t)
		elseif t < P.ODRADZA then -- olbrzym rozsypuje się na motyle, które gasną
			local z = miejsceZarysu(i) * (0.55 + 0.45 * los(i, 31))
			local e = t - P.SYPIE - 0.55 * (1 - abs(z.X) / 3) - 0.12 * los(i, 32)
			if i % 3 == 0 then -- te lecą jeszcze z ostatnim podmuchem
				p, przod, w = powiew(i, t)
				a = macha(i, t)
			elseif e > 0 then
				local od = cf * (z * s)
				local r = (od - pb).Unit
				p = od + r * (2.2 * wyjscie(udzial(0, 0.9, e), 2)) + Y * (1.1 * e - 2.6 * e * e) + r:Cross(fw) * (0.7 * sin(5 * e + i))
				przod, a = (r + Y * (0.6 - 2 * e)).Unit, macha(i, t)
				w = min(1, e * 14) * (1 - gladko(0.35, 0.85, e))
			end
		else
			p, przod, gora, a, w = self:_koniecRoju(i, t, pb, kam)
		end
		self:_motyl(i, p, przod, gora, a, w)
	end
end
-- od odrodzenia do końca
function M:_koniecRoju(i, t, pb, kam)
	local cf, s = self.cf, self.sk
	local wp = WPROST
	local bok = wp:Cross(Y)
	local a1, a2, a3 = los(i, 41), los(i, 42), los(i, 43)
	local a = macha(i, t)
	if t < 10.30 then
		local e = t - P.ODRADZA
		if e < 0.8 and i <= 30 then -- wybuch spirali z piłki
			local x = e / (0.6 + 0.2 * a1)
			local fi = TAU * i / 30 * 3 + 5 * wyjscie(min(1, x), 2)
			local r = 1 + (4.5 + 3 * a2) * wyjscie(min(1, x), 2)
			local g = bok * cos(fi) + Y * sin(fi)
			return PK + g * r - wp * (1.2 * x), (g + bok * -sin(fi) + Y * cos(fi)).Unit, Y, a, min(1, x * 7) * (1 - gladko(0.55, 1, x))
		end
		return ZERO, KIER, Y, a, 0
	end
	if not GOL then return self:_liscie(i, t, kam) end
	if t < TE then -- klaśnięcie: strumień za piłką
		local e = t - P.KLASK
		if e < 0 or i > 30 then return ZERO, KIER, Y, a, 0 end
		local op = 0.22 * i / 30
		local tt = max(P.KLASK, t - op)
		local c = M.pilka(tt)
		local fi = i % 3 * TAU / 3 + 12 * e
		return c + (bok * cos(fi) + Y * sin(fi)) * (0.8 + 2.4 * op), -BZ, Y, a, gladko(0, 0.06, t - P.KLASK - op) * (1 - gladko(TE - 0.07, TE - 0.01, t))
	end
	-- z bramki wylatuje chmura: trzy prądy skręcają w górę i zostają wieńcem wokół olbrzyma
	local e = t - TE - 0.02 - 0.14 * a1
	if e <= 0 then return ZERO, KIER, Y, a, 0 end
	local kier3 = i % 3
	local fi = TAU * i / N + 0.55 * (t - P.HERB)
	local wieniec = cf * (V3(cos(fi) * 3.35, sin(fi) * 2.55 + 0.1, 0.25 * sin(3 * fi)) * s)
	local x = udzial(0, 0.80, e)
	local od = BRAMA * V3(HIT.X + 5 * (a2 - 0.5), 1.4 + 4.6 * a3, -0.6)
	local sr = BRAMA * V3((kier3 - 1) * 6.5 + 4 * (a2 - 0.5), 2.5 + 5.5 * a3, 10 + 5 * los(i, 44))
	local q = wyjscie(x, 2)
	local p = od:Lerp(sr, q):Lerp(sr:Lerp(wieniec, q), q)
	local st = 2 * (1 - q)
	local przod = (((sr - od).Unit) * st + (cf.XVector * -sin(fi) + cf.YVector * cos(fi)) * q + Y * 0.3).Unit
	local dom_ = gladko(12.60, P.ROZSYPUJE - 0.04, t) -- przed końcem siadają na brzegach skrzydeł …
	local w = min(1, e * 12) * (1.05 + 0.75 * (1 - q) + 1.1 * sin(pi * min(1, x * 1.15)))
	local gora = (Y + (kam - p).Unit * 0.9).Unit
	if dom_ > 0 then
		local z = miejsceZarysu(i)
		local ce = cf * (z * s)
		p = p:Lerp(ce, dom_)
		gora, przod = gora:Lerp(cf.LookVector, dom_), przod:Lerp((cf:VectorToWorldSpace(z)).Unit, dom_)
		local u = t - P.ROZSYPUJE - 0.10 - 0.16 * a1 -- … i zostają z niego same, a potem odlatują
		a = mix(a, 0.2, dom_ * (1 - gladko(0, 0.15, u)))
		if u > 0 then
			p += (cf:VectorToWorldSpace(z).Unit * 2.4 + Y * 2.2 + BX * (1.2 * sin(3 * u + i))) * (u * (0.6 + 1.1 * u))
			w *= 1 - gladko(0.55, 1.15 + 0.4 * a2, u)
			a = macha(i, t)
		end
	end
	return p, przod, gora, a, w
end
-- obrona: motyle z gasnących skrzydeł nie machają, tylko kołyszą się i opadają jak liście
function M:_liscie(i, t, kam)
	local z = miejsceZarysu(i) * (0.35 + 0.65 * los(i, 51))
	local e = t - PCHA - 0.12 - 0.62 * (1 - abs(z.X) / 3) - 0.15 * los(i, 52)
	if e <= 0 then return ZERO, KIER, Y, 0, 0 end
	local a, b, c = los(i, 53), los(i, 54), los(i, 55)
	local od = self.cfK * (z * self.skK)
	local r = poziom(od - PK, BX)
	local w = 2.5 * e + TAU * a
	local h0 = od.Y + 0.7 * wyjscie(udzial(0, 0.35, e), 2)
	local ziemia = 0.10 + 0.05 * b
	local y = h0 - (1.75 + 0.8 * b) * e * gladko(0, 0.5, e)
	local lezy = y <= ziemia
	local kol = if lezy then 0 else sin(w)
	-- na ziemi zostaje tam, gdzie spadł
	local el = if lezy then min(e, h0 / (1.75 + 0.8 * b) + 0.18) else e
	local p = V3(od.X, 0, od.Z) + r * ((0.8 + 1.4 * c) * wyjscie(min(1, el / 1.4), 2)) + BX * (0.95 * sin(2.5 * el + TAU * a + 1.4)) + BZ * (0.55 * cos(2.5 * el + TAU * a) + 0.9 * el * 0.5) + Y * max(ziemia, y + 0.22 * abs(kol))
	local fi = 5 * c + 0.9 * sin(0.8 * w)
	local przod = V3(cos(fi), if lezy then 0 else 0.45 * kol, sin(fi)).Unit
	local gora = (Y + V3(-sin(fi), 0, cos(fi)) * (if lezy then 0 else 0.55 * kol)).Unit
	return p, przod, gora, if lezy then 0.12 else 0.30 + 0.22 * kol, min(1, e * 6) * (1 - gladko(13.9 + 0.7 * a, 14.5 + 0.7 * a, t))
end
local LISCIE = { RGB(255, 176, 66), RGB(255, 140, 50), RGB(236, 196, 84), RGB(214, 120, 62) }
function M:_barwyRoju(t) -- (obrona) zielone motyle żółkną
	if GOL then return end
	local g = (gladko(PCHA + 0.2, PCHA + 1.3, t) * 8 + 0.5) // 1 / 8
	if self.lisc == g then return end
	self.lisc = g
	for i, k in self.mot do k.m.Color = BIEL:Lerp(LISCIE[i % #LISCIE + 1], g) end
end

---------------------------------------------------------------- złoty motylek
function M:_zloty(t, r, pb)
	local function kosc(kot, nazwa)
		for _, c in kot.cz do if c.k == nazwa then return c.m.CFrame end end
		return nil
	end
	local o = { pilka = r.p }
	if t > P.SIATKA or t > P.BLAKNIE then
		local K = Kot.SKALA
		local g = kosc(self.sc.kot, "Head")
		if g then o.nos = g * CF(V3(0, 0.62, -0.90) * K) end
		g = kosc(self.sc.bramkarz, "Head")
		if g then o.bramkarz = g * CF(V3(0, 0.62, -0.90) * K) end
		g = kosc(self.sc.kot, "RightHand")
		if g then o.lapa = g.Position + Y * 0.55 end
	end
	local p, przod, gora, a, s, boisko = P.zloty(t, o)
	local k = self.zl
	local jest = s > 0.05
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	local cf = CFrame.lookAlong(p, przod, gora)
	if not boisko then cf = L.W(cf) end
	if t > P.SIADA - 0.1 and t < U1 then -- na piłce pochyla się do kamery, żeby było widać rozłożone skrzydła
		local ku_ = poziom(L.gdzieKamera() - cf.Position, Y)
		cf = CFrame.lookAlong(cf.Position, cf.LookVector, Y:Lerp(ku_, 0.42 * gladko(P.SIADA - 0.1, P.SIADA + 0.1, t) * (1 - gladko(2.9, U1, t))))
	end
	if t > P.SYPIE and t < P.ODRADZA + 0.05 then -- sam na piłce: z każdego miejsca grzbietem do kamery
		local ku_ = poziom(L.gdzieKamera() - pb, BZ)
		local g = (Y + ku_ * 0.6).Unit
		cf = CFrame.lookAlong(pb + g * (RP + 0.12), Y * 0.7 + ku_:Cross(Y) * 0.35 - ku_ * 0.8, g)
	end
	self.zlotyP = cf.Position
	self.nosP = o.nos and o.nos.Position
	self.bramP = o.bramkarz and o.bramkarz.Position
	if not jest then return end
	s *= 1.25
	k.m.Size = k.b * V3(max(0.05, cos(a)), max(0.05, sin(a)), 1) * s
	L.stan(k.m, cf)
	-- kilka złotych pyłków znaczy jego drogę
	if t < P.SIADA + 0.1 or (t > TE and t < P.NOS) or (not GOL and t > P.BLAKNIE and t < P.NA_LAPIE) then
		for n = 1, 6 do
			local tt = t - 0.05 * n
			local q, _, _, _, ss, b = P.zloty(tt, o)
			if not b then q = L.P(q) end
			local roj = self.roj
			if ss > 0.5 then L.naBoisku(function() roj:grupa(q) roj:kostka(q - Y * (0.12 * n), 0.13 * (1 - n / 7), if n % 2 == 0 then 1 else 4) end) end
		end
	end
end

---------------------------------------------------------------- kostki: krąg na trawie, warkocz piłki, podmuchy, płomienie z oczu, iskra mrugnięcia
local function stoi(p, k) return CFrame.fromMatrix(p, k:Cross(Y).Unit, k) end -- krąg w płaszczyźnie prostopadłej do k
function M:_kostki(t, pb, kam)
	local roj = self.roj
	local wp = WPROST
	if t > P.MACH and t < P.MACH + 1.05 then -- złoty krąg biegnie po trawie
		local e = udzial(P.MACH, P.MACH + 1.05, t)
		Mix.pierscien(roj, 40, CF(START + Y * 0.12), krag(t), V3(1, 0.45, 1) * (0.50 * min(1, e * 10) * (1 - gladko(0.45, 1, e))), function(_, j) return if j % 4 == 0 then 1 else 4 end, { faza = 0.3 })
		if e < 0.8 then Mix.pierscien(roj, 20, CF(START + Y * 0.10), krag(t) * 0.72, V3(1, 0.4, 1) * (0.30 * min(1, e * 10) * (1 - gladko(0.3, 0.8, e))), 2, { faza = 0.1 }) end
	end
	if t > U1 and t < KON + 0.25 then -- warkocz za piłką
		local sila = gladko(U1 + 0.03, U1 + 0.2, t) * (1 - 0.8 * gladko(3.75, 4.02, t) * (1 - gladko(4.55, 4.7, t))) * (1 - gladko(KON, KON + 0.25, t))
		Mix.wstega(roj, 22, function(x) return tor(max(U1, min(t, KON) - 0.03 - 0.24 * x)) end, function(x) return sila * 0.42 * (1 - x) ^ 0.8 end, function(x, j) return if x < 0.2 then 1 elseif j % 3 == 0 then 4 elseif x < 0.6 then 2 else 7 end)
	end
	local e = t - U1
	if e > 0 and e < 0.5 then Mix.pierscien(roj, 24, stoi(START + Y * RP + KIER * (1.5 * e), KIER), 0.9 + 3.6 * wyjscie(e / 0.5, 2), 0.26 * (1 - gladko(0.3, 1, e / 0.5)), function(_, j) return if j % 3 == 0 then 4 else 2 end) end
	-- podmuchy: fala uderzenia i każde machnięcie
	local function fala(s, zas, bok, od, wzn)
		local wp = (wp + Y * (wzn or 0)).Unit
		local q = (t - s) / 0.62
		if q <= 0 or q >= 1 then return end
		local w = wyjscie(q, 2)
		Mix.pierscien(roj, 26, stoi(PK + Y * (2 * (wzn or 0)) + wp * (od + zas * w), wp), 1.4 + 5.0 * w, bok * min(1, q * 12) * (1 - gladko(0.4, 1, q)), function(_, j) return if j % 4 == 0 then 1 elseif j % 4 == 2 then 3 else 2 end, { faza = 0.4 * s })
	end
	fala(KON, 0.6, 0.62, 0.5)
	for _, s in P.BICIA do fala(s, 8, 0.56, 0, 0.75) end
	fala(P.BICIA2[1], 9, 0.66, 0, 0.75)
	fala(P.ODRADZA, 1.5, 0.74, -1)
	if GOL then fala(P.KLASK, 7, 0.70, 0) end
	-- oczy płoną po odrodzeniu
	local z = gladko(P.ODRADZA + 0.06, P.ODRADZA + 0.2, t) * (1 - gladko(P.KLASK - 0.1, P.KLASK, t)) * (if GOL then 1 else 1 - gladko(P.KLASK - 0.2, P.KLASK, t))
	if z > 0.02 and self.rz.wl then
		for n, o in { "OkoP", "OkoL" } do
			local c = self.rz.k[o].cf
			local zew = c.XVector * (if n == 1 then 1 else -1)
			Mix.plomien(roj, 12, c.Position - c.LookVector * 0.7 + zew * 0.8 + c.YVector * 0.6, zew * 0.75 + c.YVector * 1.2 - c.LookVector * 0.2, 4.2 * z, 1.5 * z, 0.8 * t, 5 + n, { 1, 4, 5, 6, 6 })
		end
	end
	if GOL then
		local q = (t - P.HERB) / 0.6
		if q > 0 and q < 1 then -- skrzydła nad bramką: jeden krąg
			local c = self.cf
			Mix.pierscien(roj, 26, stoi(c.Position + c.LookVector * -0.6, c.LookVector), 3 + 11 * wyjscie(q, 2), 0.7 * min(1, q * 10) * (1 - gladko(0.4, 1, q)), function(_, j) return if j % 3 == 0 then 4 else 2 end)
		end
		self:_pyszczek(t)
		q = (t - P.MRUGA - 0.06) / 0.55
		if q > 0 and q < 1 and self.rz.wl then -- iskra przy mrugnięciu
			local c = self.rz.k.ZamL.cf
			local sr = c.Position + (c.XVector * -1.15 + c.YVector * 0.75) * self.sk + c.LookVector * 1.2
			local w = sin(pi * min(1, q * 1.25)) ^ 0.7
			roj:grupa(sr, c.Rotation * KAT(0, 0, 0.6 * q))
			roj:kostka(sr, 0.5 * w, 1)
			for n = 0, 3 do
				local d = c.XVector * cos(n * pi / 2 + 0.6 * q) + c.YVector * sin(n * pi / 2 + 0.6 * q)
				roj:kostka(sr + d * (0.55 * w), 0.38 * w, 1)
				roj:kostka(sr + d * (0.98 * w), 0.26 * w, 4)
			end
		end
	end
end

-- Nad bramką piłki już nie ma, więc olbrzym dostaje różowy koci nos i uśmiech, szerszy przy mrugnięciu
local USTA = { { 0, -0.27 }, { 1, -0.38 }, { 2, -0.42 }, { 3, -0.36 }, { 4, -0.24 } } -- kolumna, wysokość; druga strona w odbiciu
function M:_pyszczek(t)
	local w = sprezyscie(udzial(P.HERB + 0.04, P.HERB + 0.22, t)) * (1 - gladko(P.ROZSYPUJE + 0.05, P.ROZSYPUJE + 0.25, t))
	if w < 0.05 then return end
	local roj, c, s = self.roj, self.cf, self.sk
	local kr = 0.135 * s
	local usm = gladko(P.MRUGA, P.MRUGA + 0.06, t) * (1 - gladko(P.MRUGA + 0.5, P.MRUGA + 0.7, t))
	local function daj(x, y, r, ton, z) roj:kostka(c * V3(x * s, y * s, -(z or 0.36) * s), r * w, ton) end
	roj:grupa(c.Position, c.Rotation)
	daj(0, 0.20, V3(5 * kr, 2 * kr, 2 * kr), 6)
	daj(0, 0.20 - 1.5 * 0.135, V3(3 * kr, kr, 1.9 * kr), 6)
	daj(0, 0.20 - 2.5 * 0.135, V3(kr, kr, 1.8 * kr), 6)
	daj(0.17, 0.26, V3(kr, 0.7 * kr, 0.5 * kr), 1, 0.50)
	for i, u in USTA do
		for z = -1, 1, 2 do
			if i > 1 or z > 0 then daj(z * u[1] * 0.125 * (1 + 0.12 * usm), u[2] + 0.05 * usm * (i - 2), V3(kr, kr, kr) * (if i % 2 == 0 then 1.12 else 1.05), 8) end
		end
	end
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, mot = {} }, M)
	s.rz = Mix.rzezba(dom, DaneO)
	local function motyl(nazwa, w)
		local m = Mix.czesc(DaneR, nazwa):Clone()
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false, w = w }
	end
	s.zl = motyl("Zloty", 1)
	for i = 1, N do s.mot[i] = motyl(TYPY[i], WIELK[tonumber(TYPY[i]:sub(-1))] * (0.88 + 0.26 * los(i, 1))) end
	s.roj = Mix.roj(dom, 110, TONY, { obr = CFrame.identity })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 220, 120), 12, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.rz:schowaj()
	self.okoL, self.okoP = nil, nil
	for _, k in self.mot do if k.wl then k.wl, k.m.Transparency = false, 1 end end
	if self.zl.wl then self.zl.wl, self.zl.m.Transparency = false, 1 end
	self.lampa.Brightness = 0
end
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.kam = kam
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	self:_zloty(t, r, pb)
	L.naBoisku(function()
		if not GOL and t > PCHA then -- piłkę niesie już obrona, a olbrzym rozsypuje się tam, gdzie był
			pb = PK
			self.cfK, self.skK = self:_gdzie(PCHA, PK, kam)
		end
		self:_olbrzym(t, if GOL and t > PCHA then PK else pb, kam)
		self:_roj(t, pb, kam)
		self:_barwyRoju(t)
		self:_kostki(t, pb, kam)
	end)
	self.roj:skoncz()
	local ciche = gladko(0.1, 0.5, t) * (1 - gladko(P.MACH, 2.4, t)) + gladko(8.1, 8.5, t) * (1 - gladko(P.ODRADZA, P.ODRADZA + 0.1, t))
	local mocne = gladko(P.OLBRZYM - 0.06, P.OLBRZYM, t) * (1 - gladko(P.SYPIE, P.ZGASL - 0.2, t)) + gladko(P.ODRADZA, P.ODRADZA + 0.08, t) * (1 - gladko(if GOL then 13 else PCHA, if GOL then 13.6 else PCHA + 0.5, t))
	self.lampa.Color = if ciche > mocne then RGB(255, 216, 120) else RGB(120, 255, 190)
	self.lampa.Range, self.lampa.Brightness = 10 + 12 * mocne, 1.1 * ciche + 2.2 * mocne
	self.lampaZ.WorldPosition = if ciche > mocne then self.zlotyP + Y * 0.6 else self.olbP + (kam - self.olbP).Unit * 3
end
local SILA = { { P.MACH, 0.22 }, { P.OLBRZYM, 0.5 }, { KON, 0.5 }, { P.BICIA[1], 0.2 }, { P.BICIA[2], 0.2 }, { P.BICIA[3], 0.24 }, { P.ODRADZA, 0.5 }, { P.BICIA2[1], 0.24 }, { P.KLASK, 0.4 }, { P.HERB, if GOL then 0.34 else 0 } }
function M:sila(t)
	local w = 0
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.05, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
return M
