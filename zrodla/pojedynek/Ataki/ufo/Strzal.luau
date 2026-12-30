--!native
--!optimize 2
-- STRZAŁ „UFO INVASION”: kotek w opasce z czułkami woła kosmitów. Spodek zatrzymuje się nad piłką z piskiem i podnosi ją zielonym promieniem (i kotka przy okazji), po kopnięciu trzy spodki podają sobie
-- piłkę ostrymi skokami, a z nieba zjeżdża statek-matka: latający talerz z ogromną kocią buzią. Wciska piłkę promieniem z ust, w środku siłowania gaśnie mu prąd, mały kosmita wali w niego kluczem: BONK.
-- Gol: statek siorbie piłkę, nadyma policzki i wypluwa ją jak pestkę, a za nią graty; w murawie kładzie się krąg w zbożu w kształcie łapki, bramkarzowi wyskakują czułki i wszyscy tańczą.
-- Obrona: promień pęka, dwa spodki stukają się jak talerzyki, jeden siada na trawie i dymi, a kosmita wręcza kotkowi mandat.
-- Chwile są w Plan.luau. Rzeźby: modele/skille/ufo.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko oprócz kotka liczy się od razu na boisku, więc z każdego miejsca wygląda tak samo.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local P = require(script.Parent.Plan)
local DaneM, DaneU, DaneK, DaneG = require(script.Parent.DaneStatku), require(script.Parent.DaneSpodka), require(script.Parent.DaneKosmity), require(script.Parent.DaneGratow)
local DaneP, DaneZ, DaneF = require(script.Parent.DanePromienia), require(script.Parent.DaneZboza), require(script.Parent.DaneMandatu)
local DaneN, DaneO = require(script.Parent.DaneMiny), require(script.Parent.DaneTalerza)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM, JEDEN = Vector3.yAxis, Vector3.zero, V3(1, 0, 1), Vector3.one
local TAU = 2 * pi
-- 1 krem, 2 limonka, 3 zieleń promienia, 4 róż, 5 żółty, 6 srebro, 7 granat, 8 trawa, 9 dym
local TONY = { RGB(246, 255, 226), RGB(196, 255, 96), RGB(104, 226, 96), RGB(255, 112, 184), RGB(255, 220, 84), RGB(206, 216, 242), RGB(52, 52, 150), RGB(74, 168, 66), RGB(150, 156, 196) }
local M = {}
M.__index = M
if Czas.GOL then M.CIECIA, M.SKOKI = { P.CIECIE }, { P.CIECIE } end -- wyplucie leci prosto na widza, a po cięciu widać już całą bramkę
local GOL, D = Czas.GOL, Czas.D
local U1, KON, WRACA = Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z obroną
local TE = P.SIATKA
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local WYS = Kot.WYSOKO -- tak wysoko promień trzyma kotka i piłkę w chwili kopnięcia
local LINA = 3.0 -- tyle nad piłką leci spodek, który ją niesie
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end
local function okno(t, a, b, wej, wyj) return gladko(a, a + (wej or 0.1), t) * (1 - gladko(b - (wyj or 0.1), b, t)) end

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local KU, BOK = BZ, BX -- w siłowaniu: od obrony do kamery i w prawo kadru
local LOT, DROGA_K -- { czas, ile studów w stronę bramki, wysokość, w prawo }; droga kamery bez skoków
local MATKA -- CFrame statku-matki w siłowaniu (środek talerza, buzią −Z w dół do kamery), skala SM
local SM = 0.84
local OPADA = 1.9 -- bez prądu statek opada o tyle studów
local USTA = V3(0, -2.7, -1.5) -- wylot promienia w układzie statku
local function tor(t) return START + KIER * klucze(LOT, t, 2) + Y * klucze(LOT, t, 3) + PRAWO * klucze(LOT, t, 4) end
local UNIES = { { P.UNOSI, 0 }, { 1.98, 0.62 }, { 2.20, 1.42 }, { 2.52, 1.80 }, { 2.76, WYS }, { U1, WYS } } -- piłka w promieniu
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
local WPADA = P.SIORB + 0.07 -- (gol) piłka znika w ustach statku
local PODJAZD = ZERO -- o tyle statek podjeżdża przed nadęciem policzków
local BLISKO -- zbliżenie na buzię: { kamera, cel, kierunek od buzi do kamery }
local PO_GOLU = CFrame.identity -- (gol) gdzie statek-matka tańczy po cięciu
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		local w = gladko(P.UNOSI, P.UNOSI + 0.5, t) * (1 - gladko(2.8, U1, t))
		return C + Y * (klucze(UNIES, t, 2) + 0.10 * w * sin(8 * t))
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local prad = 1 - gladko(P.GASNIE, P.GASNIE + 0.2, t) * (1 - gladko(P.WSTAJE, P.WSTAJE + 0.08, t))
		local s = gladko(KON, KON + 0.3, t) * prad * (1 - gladko(PCHA - 0.15, PCHA, t))
		return PK + (BX * (0.045 * sin(t * 59)) + Y * (0.045 * sin(t * 51 + 1))) * s - BZ * (0.34 * min(1, Kot.pcha(t))) - Y * (0.16 * (1 - prad))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	local usta = MATKA * (USTA * SM) + PODJAZD + MATKA.LookVector * -1.5
	if t <= WPADA then -- usta są daleko od bramki, więc miejsca z boiska trzeba przełożyć na scenę
		local x = udzial(PCHA, WPADA, t)
		return L.doSceny(PK:Lerp(usta, x ^ 1.7), PRZ)
	elseif t <= P.PTUI then
		return L.doSceny(usta, PRZ)
	elseif t <= TE then
		if t < P.CIECIE then return L.doSceny(usta:Lerp(BLISKO[1] - BLISKO[3] * 3.0 - Y * 0.3, udzial(P.PTUI, P.CIECIE, t) ^ 1.2), PRZ) end -- rośnie, aż zasłoni kadr
		local x = udzial(P.CIECIE - 0.02, TE, t)
		local od = PO_GOLU * V3(0, -2.2, -5)
		return L.doSceny(od:Lerp(T, x) + Y * (0.4 * 4 * x * (1 - x)), PRZ)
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
local OBR = if GOL
	then { { 0, 0 }, { P.UNOSI, 0 }, { 2.9, 2.2 }, { U1, 3 }, { U1 + 0.2, 8 }, { P.ODDAJE, 14 }, { P.WCISKA, 17 }, { KON, 25 }, { P.GASNIE, 40 }, { P.WSTAJE, 41 }, { PCHA, 56 }, { TE, 66 }, { TE + 1.4, 21 * pi + 1 }, { NIES0, 21 * pi + 1 }, { NIES1 + 0.1, 16 * pi }, { D, 16 * pi } }
	else { { 0, 0 }, { P.UNOSI, 0 }, { 2.9, 2.2 }, { U1, 3 }, { U1 + 0.2, 8 }, { P.ODDAJE, 14 }, { P.WCISKA, 17 }, { KON, 25 }, { P.GASNIE, 40 }, { P.WSTAJE, 41 }, { PCHA, 56 }, { Czas.LAP, 60 }, { Czas.RZUT, 60 }, { WRACA, 53 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { P.HAMUJE, 0.10 }, { U1, 0.16 }, { P.MATKA_STOI, 0.30 }, { KON, 0.40 }, { P.PUK, 0.03 }, { P.BONK, 0.34 }, { P.BICIA2[1], 0.12 } }
for _, s in P.BICIA do table.insert(M.WSTRZASY, { s, 0.10 }) end
for _, w in if GOL then { { P.PTUI, 0.22 }, { TE, 0.34 }, { P.KOT_LADUJE, 0.08 } } else { { P.PEKA, 0.20 }, { P.BONK2, 0.22 }, { P.SPADA, 0.10 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local FINAL_KAT = 0.10
local KON_D, KON_H, KON_Y = 28, 7.0, 5.3 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy: trochę z góry, żeby było widać krąg w zbożu
local PO_OBRONIE -- { gdzie stoi kamera gry po obronie (na ziemi), kierunek od bramki do niej }
local KAM_S, CEL_S -- siłowanie: kamera i cel
local SCENA = { ZERO, BZ, BX, 0.7, ZERO, 13 } -- po wyniku: ziemia pod kamerą, kierunek do kamery, w prawo kadru, połowa szerokości kadru na stud głębi, kamera, jak daleko od niej stoi kotek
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
	G -= (-dir):Cross(Y) * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
local function wKadrze(d, x, y) return SCENA[1] - SCENA[2] * d + SCENA[3] * (x * SCENA[4] * d) + Y * (y or 0) end -- po wyniku: d studów przed kamerą, x: −1 lewy brzeg kadru, 1 prawy
local function szczytGol() return wKadrze(KON_D - 1, 0.40, 10.3) end
local function ustawKoniec()
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(0.4, 0, 0)
	return G + dir * KON_D + Y * KON_H, G + Y * KON_Y, dir
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	if t < 5.10 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else klucze(DROGA_K, min(t, KON), 2)) - a[7])
		local c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		-- po kopnięciu omija kotka łukiem, bo z niektórych miejsc przelatywała mu przed samym nosem
		local r = c2 - START + KIER * 2.1
		local b = 0.5 * (sqrt(max(0, 74 - r:Dot(KIER) ^ 2)) + STRONA * r:Dot(PRAWO)) -- ile brakuje do 8,6 kroku w bok od niego
		c2 -= PRAWO * (STRONA * (b + sqrt(b * b + 0.6)) * gladko(U1, 3.32, t))
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
		p, cel = c2, l2
	end
	local x = gladko(4.30, 5.02, t) * (1 - (if GOL then gladko(TE, TE + 0.30, t) else gladko(P.BONK2 - 0.02, P.SPADA, t)))
	if x > 0 then -- siłowanie: statek-matka i obrona w jednym kadrze, powolny najazd
		local naj = 1.6 * udzial(5, 7.5, t)
		p, cel = p:Lerp(KAM_S - KU * naj, x), cel:Lerp(CEL_S, x)
	end
	local bl = gladko(7.80, 8.30, t) * (1 - wyjscie(udzial(P.BONK + 0.10, 9.95, t), 2.6)) -- cisza: podjazd do czubka statku, gdzie wychodzi mały kosmita; po BONK kamera odskakuje
	if bl > 0 then
		local g = MATKA * (V3(0, 4.2, 0) * SM) - Y * OPADA
		p, cel = p:Lerp(g + KU * 19 + BOK * 0.7 + Y * 1.4, bl), cel:Lerp(g + BOK * 0.7 + Y * 1.4, bl)
	end
	local zb = gladko(P.WDECH - 0.12, P.WDECH + 0.24, t) * (if GOL then 1 else 1 - gladko(P.PEKA - 0.02, P.PEKA + 0.09, t)) -- zbliżenie: cały kadr to buzia statku
	if zb > 0 then
		p, cel = p:Lerp(BLISKO[1] - BLISKO[3] * (1.6 * udzial(P.WDECH + 0.24, P.PTUI, t)), zb), cel:Lerp(BLISKO[2], zb)
	end
	if GOL then
		local a, b, dir = ustawKoniec()
		local b0 = a -- wszystko po golu stoi względem kamery, która już się zatrzymała
		local k = if t < P.CIECIE then 0 else 1 - gladko(14.35, 15.1, t)
		a -= dir * (2.2 * (1 - wyjscie(udzial(P.CIECIE, 11.9, t), 2))) -- po cięciu kamera jeszcze trochę odjeżdża
		p, cel = p:Lerp(a, k), cel:Lerp(b, k)
		SCENA = { b0 * POZIOM, dir, (-dir):Cross(Y), min(pol, 0.80), b0, 17 }
		PO_GOLU = CFrame.lookAlong(szczytGol(), (SCENA[5] - szczytGol()).Unit)
	else
		SCENA = { PO_OBRONIE[1], PO_OBRONIE[2], (-PO_OBRONIE[2]):Cross(Y), min(pol, 0.80), PO_OBRONIE[1] + Y * 5.7, 14.4 }
	end
	if t > 6 then -- kotek spada z promienia z lewej, blisko kamery, przodem do niej; stoi względem kamery, więc niczego nie zasłania
		local przod = (SCENA[2] + SCENA[3] * 0.30).Unit
		Kot.SCENA = { wKadrze(SCENA[6], if GOL then -0.58 else -0.47), przod, przod:Cross(Y) }
	end
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, PRAWO = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) * 0.75 -- ten sam bok, z którego patrzy init.luau, trochę bardziej z przodu
	KU = BZ * cos(psi) + BX * sin(psi)
	BOK = (-KU):Cross(Y)
	local a = rad(25) -- statek pochyla się buzią do kamery i do piłki
	local n = KU * cos(a) - Y * sin(a)
	MATKA = CFrame.lookAlong(PK + Y * 9.6 - KU * 1.2, n)
	KAM_S, CEL_S = PK * POZIOM + KU * 30.4 + BOK * 1.2 + Y * 3.6, PK * POZIOM + BOK * 1.2 + Y * 9.4
	PODJAZD = KU * 6.5 + Y * 4.2
	local g = MATKA * (V3(0, -0.55, 0) * SM) + PODJAZD
	BLISKO = { g + n * 14.5, g, n }
	local usta = MATKA * (USTA * SM)
	local cz = PK:Lerp(usta, 0.62) -- tu piłka czeka w promieniu, zanim statek wciśnie ją w obronę
	local cr = cz - START
	local h = max(e * 0.45, e - 10) -- tu piłkę oddaje trzeci spodek
	LOT = {
		{ U1, 0, RP + WYS, 0 }, { 3.20, 0.10 * h, 4.2, 0 }, { P.CHWYTA, 0.17 * h, 4.7, 0 }, { P.SKOKI[1], 0.24 * h, 4.6, 0 }, { P.SKOKI[1] + P.SKOK, 0.44 * h, 7.6, 4.0 }, { P.SKOKI[2], 0.48 * h, 7.5, 4.0 },
		{ P.SKOKI[2] + P.SKOK, 0.70 * h, 4.9, -3.6 }, { P.SKOKI[3], 0.74 * h, 5.0, -3.6 }, { P.SKOKI[3] + P.SKOK, 0.97 * h, 8.2, 1.0 }, { P.ODDAJE, h, 8.3, 1.0 },
		{ P.MATKA_STOI + 0.08, cr:Dot(k), cz.Y, cr:Dot(PRAWO) }, { P.WCISKA, cr:Dot(k), cz.Y + 0.15, cr:Dot(PRAWO) }, { KON, e, PK.Y, 0 }, { KON + 0.2, e, PK.Y - 0.8, 0 },
	}
	DROGA_K = { { U1, 0 }, { 3.30, 0.15 * h }, { 3.70, 0.52 * h }, { 4.15, h }, { 4.5, h + 0.2 * (e - h) }, { KON, e } }
	local a1, a2, a25
	for _, st in { 1, -1 } do
		STRONA = st
		a1, a2, a25 = bezpiecznie(START - k * 2, 72, 16), bezpiecznie(START, 84, 16), bezpiecznie(START + k, 104, 15)
		if min(a1, a2, a25) > 48 and max(a1, a2, a25) < 140 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	Kot.STRONA = STRONA
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- z prawej strony kotek stoi na lewo od piłki, a lewy bok ekranu zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (h * 0.5), 160, 16), bezpiecznie(START + k * h, 168, 17)
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.22, mix(166, a1, 0.5), 16.0, 4.8, 3.9, x(0.22, 0.34), 2.4 },
		{ 0.66, a1 + 2, 15.8, 2.1, 5.2, x(0.20, 0.26), 2.4 }, { P.HAMUJE, a1, 16.0, 2.0, 5.3, x(0.18, 0.26), 2.2 }, { P.PLYWA, a1 + 5, 15.6, 2.2, 5.1, x(0.16, 0.28), 2.0 },
		{ 2.72, a2, 15.2, 2.6, 5.1, x(0.12, 0.28), 1.5 }, { 2.92, a2 + 6, 14.8, 2.9, 5.1, x(0.04, 0.24), 0.8 },
		{ U1, a25, 15.0, 3.3, 5.1, x(-0.10, 0.14), 0 }, { 3.30, mix(a25, a3, 0.45), 15.2, 3.6, 5.5, x(-0.20, -0.06), 0 }, { 3.56, mix(a25, a3, 0.86), 16.4, 3.8, 6.2, -0.22, 0 }, { 3.90, mix(a25, a4, 0.95), 17.2, 3.8, 7.0, -0.22, 0 }, { 4.14, a4, 18.0, 3.3, 9.6, -0.22, 0 },
		{ 4.42, a4 + 1, 18.8, 3.6, 9.6, -0.14, 0 }, { 5.10, a4, 19.0, 4.2, 7.6, 0, 0 },
	}
	PO_OBRONIE = { PK * POZIOM + (BZ * cos(psi / 0.75) + BX * sin(psi / 0.75)) * 16.5, BZ * cos(psi / 0.75) + BX * sin(psi / 0.75) }
	PO_OBRONIE[1] -= (-PO_OBRONIE[2]):Cross(Y) * 1.5
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
	M.ujecie(11, CF(KAM_S), nil, 0.70) -- żeby SCENA istniała, zanim ktoś zapyta o kamerę
end

---------------------------------------------------------------- rzeźby: skala osobna dla każdej osi i kości, a niewidoczne kości naprawdę chowają się
local function stawiaj(rz, W, S, poza, sk, nie)
	local V = if type(S) == "number" then V3(S, S, S) else S
	for _, x in rz.lista do
		x.cf = (if x.rodzic then x.rodzic.cf else W) * CF(x.od * V)
		local p = poza and poza[x.nazwa]
		if p then x.cf *= p end
		local r = sk and sk[x.nazwa] or 1
		local jest = not (nie and nie[x.nazwa]) and V.X > 0.02 and (if type(r) == "number" then r else r.X) > 0.02
		if x.wid ~= jest then
			x.wid = jest
			x.m.Transparency = if jest then 0 else 1
		end
		if jest then
			local q = V * r
			if x.skala ~= q then
				x.skala = q
				x.m.Size = x.b * q
			end
			L.stan(x.m, x.cf)
		end
	end
end
local function chowaj(rz)
	for _, x in rz.lista do
		if x.wid ~= false then
			x.wid = false
			x.m.Transparency = 1
		end
	end
end

---------------------------------------------------------------- promień: pierścienie jadą w górę, do statku
local ZIEL = { L.E(RGB(150, 255, 92)), L.E(RGB(70, 214, 96)), L.E(RGB(226, 255, 170)) }
function M:_krag(p, os, R, h, ton)
	self.nk += 1
	local k = self.kregi[self.nk]
	if not k or R < 0.06 or h < 0.03 then
		if k then self.nk -= 1 end
		return
	end
	if not k.wl then k.wl, k.m.Transparency = true, 0 end
	k.m.Size = k.b * V3(R, h * 9, R) -- pierścień ma w danych promień 1 i wysokość 1/9
	if k.ton ~= ton then
		k.ton = ton
		k.m.Color = ZIEL[ton]
	end
	local x = (if abs(os.X) < 0.9 then Vector3.xAxis else Vector3.zAxis)
	x = (x - os * x:Dot(os)).Unit
	L.stan(k.m, CFrame.fromMatrix(p, x, os))
end
-- od: źródło (statek), do_: koniec, r0 i r1: promień przy źródle i na końcu, n: ile pierścieni, faza: przesuwa je ku źródłu, w: 0–1 jak długi jest już promień
function M:_stozek(od, do_, r0, r1, n, faza, w, grub)
	if w < 0.03 then return end
	local d = (do_ - od) * w
	local os = (od - do_).Unit
	for i = 1, n do
		local x = 1 - (i / n + faza) % 1 -- 0 u źródła, 1 na końcu
		local s = gladko(0.05, 0.20, x) * (1 - gladko(0.90, 1, x))
		self:_krag(od + d * x, os, mix(r0, r1, x * w) * (0.72 + 0.28 * s), (grub or 0.26) * s, if i % 3 == 0 then 3 elseif i % 3 == 1 then 1 else 2)
	end
end
function M:_plama(i, p, R, kolor, h)
	local k = self.plamy[i]
	local jest = R > 0.08
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = k.b * V3(R, 0.5, R)
	k.m.Color = kolor
	L.stan(k.m, CF(p * POZIOM + Y * (h or 0.05)))
end
-- kostki: iskry w kształcie plusa, gwiazdka
local function gwiazdka(roj, p, w, kf, ton1, ton2, obr)
	if w < 0.05 then return end
	local r = kf.Rotation * KAT(0, 0, obr or 0)
	roj:grupa(p, r)
	roj:kostka(p, 0.62 * w, ton1)
	for i = 0, 3 do
		local d = r.XVector * cos(i * pi / 2) + r.YVector * sin(i * pi / 2)
		roj:kostka(p + d * (0.56 * w), 0.40 * w, ton1)
		roj:kostka(p + d * (0.98 * w), 0.27 * w, ton2)
	end
end
local function iskry(roj, p, e, zas, n, w0, kf) -- komiksowe gwiazdki po stuknięciu: rozchodzą się w płaszczyźnie kadru
	local x = e / 0.55
	if x <= 0 or x > 0.98 then return end
	for i = 1, n do
		local f = TAU * i / n + 0.4
		local q = p + (kf.XVector * cos(f) + kf.YVector * sin(f)) * (zas * (0.25 + 0.75 * wyjscie(x, 2.5)))
		gwiazdka(roj, q, w0 * min(1, x * 10) * (1 - gladko(0.45, 1, x)), kf, if i % 2 == 0 then 1 else 5, if i % 2 == 0 then 5 else 4, 2 * x * (if i % 2 == 0 then 1 else -1))
	end
end

---------------------------------------------------------------- statek-matka
local function sus(t, s, a, tl, cz) -- gasnące kołysanie po uderzeniu w chwili s
	local e = t - s
	return if e <= 0 then 0 else a * exp(-tl * e) * sin(cz * e)
end
local function nadety(t) -- 0–1: jak bardzo nadęte są policzki; do 10,92 w obu zakończeniach tak samo
	local x = 0.82 * gladko(P.WDECH, P.SIORB - 0.08, t) + 0.05 * sin(46 * t) * gladko(P.WDECH + 0.1, P.SIORB, t)
	if GOL then return (x + 0.18 * sprezyscie(udzial(WPADA, P.POLICZKI + 0.05, t))) * (1 - gladko(P.PTUI - 0.01, P.PTUI + 0.04, t)) end
	return x * (1 - gladko(P.PEKA, P.PEKA + 0.10, t))
end
function M:_gdzieMatka(t) -- → CFrame, skala (Vector3)
	local cf = MATKA
	local s = V3(SM, SM, SM)
	local kol = CFrame.identity
	if t < 6 then -- zjeżdża z nieba, przysiada i się prostuje
		local x = udzial(P.MATKA, P.MATKA_STOI, t)
		local g = 15 * (1 - x) ^ 2.2 - 1.5 * exp(-9 * max(0, t - P.MATKA_STOI)) * gladko(P.MATKA_STOI - 0.05, P.MATKA_STOI + 0.02, t)
		cf += Y * g
		local q = sus(t, P.MATKA_STOI, 0.10, 6, 26)
		s *= V3(1 + 0.8 * q, 1 - q, 1)
	end
	local pc = Kot.pcha(t)
	local gas = gladko(P.GASNIE, P.GASNIE + 0.5, t) * (1 - gladko(P.BONK + 0.02, P.WSTAJE + 0.10, t)) -- bez prądu wisi krzywo i się buja
	cf = cf * CF(0, 0, 0.55 * pc) * KAT(rad(4) * pc, 0, 0)
	cf += Y * (0.16 * sin(3.1 * t) * (1 - gas) - OPADA * gas - 0.35 * sus(t, P.GASNIE + 0.34, 1, 6, 17))
	kol *= KAT(0, 0, gas * rad(11 + 3.5 * sin(4.2 * (t - P.GASNIE))) + sus(t, P.PUK, 0.03, 6, 30))
	s *= V3(1 + 0.05 * pc, 1 - 0.05 * pc, 1)
	local b = sus(t, P.BONK, 0.24, 6.5, 30)
	s *= V3(1 + 0.8 * b, 1 - b, 1)
	cf += Y * (1.0 * sus(t, P.BONK + 0.02, 1, 6, 17))
	local wd = gladko(P.WCIAGA, P.WDECH + 0.04, t) * (1 - gladko(P.WDECH + 0.04, P.WDECH + 0.26, t)) -- najpierw wielki wdech: robi się wysoki i chudy, potem nadyma się na boki
	s *= V3(1 - 0.12 * wd, 1 + 0.16 * wd, 1)
	local pj = gladko(P.WCIAGA, P.WDECH + 0.20, t) * (if GOL then 1 else 1 - gladko(P.PEKA, P.PEKA + 0.14, t))
	cf += PODJAZD * pj
	local pol = nadety(t)
	if pol > 0 then
		s *= V3(1 + 0.09 * pol, 1 - 0.05 * pol, 1 + 0.2 * pol)
		cf += BOK * (0.05 * pol * sin(70 * t)) -- ledwo trzyma
	end
	if GOL and t > P.SIORB then
		local od = sus(t, P.PTUI, 0.9, 7, 17) -- odrzut po wypluciu
		if t >= P.CIECIE then cf, s = PO_GOLU, JEDEN * 0.78 end
		cf *= CF(0, 0, 1.6 * od)
	elseif not GOL and t > P.PEKA then -- promień pęka: czkawka i ucieczka bokiem, coraz mniejszy
		local e = t - P.PEKA
		local czk = sus(t, P.PEKA, 1, 5, 19) + 0.8 * sus(t, P.PEKA + 0.22, 1, 6, 19)
		s *= V3(1 - 0.12 * czk, 1 + 0.16 * czk, 1)
		local u = e * e
		cf = CF(cf.Position + Y * (1.5 * abs(czk) + 5.5 * wyjscie(udzial(0.02, 0.4, e), 2) + 9.5 * u) + BOK * (0.8 * sin(9 * e) * e + 5.5 * u) - KU * (16 * u)) * cf.Rotation
		kol *= KAT(0, 0, 0.55 * sin(7 * e) * min(1, 2 * e))
		s *= 1 - gladko(1.0, 1.7, e)
	end
	local tan = self.taniec
	if tan > 0 then
		local w = self.takt
		kol *= KAT(0, 0, rad(10) * w * tan)
		cf += Y * (0.55 * self.hop * tan)
		s *= V3(1 + 0.05 * (1 - self.hop) * tan, 1 - 0.06 * (1 - self.hop) * tan, 1)
	end
	if GOL then -- odlatuje i kurczy się w gwiazdkę
		local x = udzial(P.ODLATUJA + 0.06, P.TING, t)
		if x > 0 then
			cf += (Y * 9 - SCENA[2] * 46 + SCENA[3] * 4) * x ^ 2.2
			s *= 1 - 0.97 * gladko(0.1, 1, x)
		end
	end
	return cf * kol, s
end
-- → które oczy, które usta, wielkość oczu, wielkość ust
local function buzia(t)
	if t < P.MIGA then
		for _, b in P.BICIA do if t > b - 0.05 and t < b + 0.30 then return "OczyS", "Wylot", 1.05, 1.12 end end
		if t > P.MATKA_STOI and t < P.MATKA_STOI + 0.14 then return "OczyO", "Wylot", 1.10, 1 end
		return "OczyO", "Wylot", 1, 1
	elseif t < P.GASNIE then
		return "OczyO", "Wylot", 1, mix(1, 0.6, udzial(P.MIGA, P.GASNIE, t))
	elseif t < P.BONK + 0.02 then
		return "OczyX", "Jezyk", 1, 1
	elseif t < P.WCIAGA then
		if t > P.BICIA2[1] - 0.05 and t < P.BICIA2[1] + 0.28 then return "OczyS", "Wylot", 1.05, 1.16 end
		return "OczyO", "Wylot", 1 + 0.28 * exp(-4 * (t - P.BONK)), 1.08
	elseif t < P.WDECH then
		return "OczyO", "Wylot", 1.05, mix(1.08, 0.60, gladko(P.WCIAGA, P.WDECH, t))
	elseif t < (if GOL then P.PTUI else P.PEKA) then
		local o = 1.05 + 0.12 * gladko(P.WDECH, P.SIORB, t)
		if GOL and t > WPADA then o = 1.26 end -- hę? coś mam w buzi
		return "OczyO", "Dziobek", o, 1
	end
	if not GOL then return if t < P.BONK2 then "OczyO" else "OczyS", if t < P.PEKA + 0.10 then "Kreska" else "Jezyk", 1.15, 1 end
	for _, g in P.GRATY do if t > g - 0.03 and t < g + 0.05 then return "OczyS", "Wylot", 1, 1.0 end end
	if t < P.BLE then return "OczyS", "Wylot", 1, 1.25 elseif t < P.GRATY[4] then return "OczyO", "Kreska", 1, 0.8 elseif t < P.KOSMITA_LADUJE then return "OczyS", "Jezyk", 1, 1 end
	return "OczyW", "Usmiech", 1, 1
end
local MINY = { "OczyO", "OczyW", "OczyX", "OczyS", "Wylot", "Gardlo", "Usmiech", "Kreska", "Jezyk" }
local BIEL, ZGASZONY = Color3.new(1, 1, 1), RGB(150, 152, 186)
local CIEN = RGB(14, 22, 58)
local ZOLTY, ROZ, LIMONKA, CIEMNA = L.E(RGB(255, 226, 96)), L.E(RGB(255, 110, 184)), L.E(RGB(200, 255, 96)), RGB(44, 40, 92)
local KR = 0.3 -- kratka rzeźby statku
function M:_mina(t, cf, s, pol) -- nadęta mina: brwi, dzióbek, policzki; piłka w środku wypycha najpierw policzek, potem miejsce za dzióbkiem
	local rz = self.mina
	local do_ = if GOL then P.PTUI + 0.04 else P.PEKA + 0.10
	if t < P.WCIAGA or t > do_ then
		chowaj(rz)
		return
	end
	local buz = t >= P.WDECH and t < (if GOL then P.PTUI else P.PEKA)
	local poza, sk, nie = {}, {}, { Dziobek = not buz, Gula = true }
	poza.Brwi = CF(0, KR * (1.6 * pol + 0.5 * pol * sin(23 * t)), 0)
	local drzy = 1 + 0.03 * sin(61 * t)
	local puf = V3(0.45 + 0.68 * pol, 0.45 + 0.70 * pol, 0.30 + 0.95 * pol) * drzy
	sk.PufP, sk.PufL = puf, puf
	nie.PufP, nie.PufL = pol < 0.05, pol < 0.05
	local w = gladko(P.WDECH, P.WDECH + 0.05, t)
	local scis = 1 + 0.10 * sin(38 * t) * pol
	sk.Dziobek = V3((1.25 - 0.35 * pol) * scis, (1.25 - 0.35 * pol) / scis, 1 + 0.8 * pol) * w
	if GOL and t > WPADA and t < P.PTUI then
		local x = gladko(P.SUNIE, P.PTUI - 0.01, t)
		local r = sprezyscie(udzial(WPADA, WPADA + 0.07, t))
		nie.Gula = false
		sk.Gula = V3(1.42, 1.42, 1.3) * mix(0.5, 1, r) * (1 - 0.22 * x)
		poza.Gula = CF(10.2 * KR * (1 - x), 0.4 * KR * sin(50 * t), -1.4 * KR * (1 - x)) * KAT(0, 0, 9 * x)
		nie.PufP = x < 0.5 -- w tym policzku siedzi piłka
		sk.Dziobek = V3(1 + 0.35 * x, 1 + 0.35 * x, 1.6 + 1.2 * x)
	end
	stawiaj(rz, cf, s, poza, sk, nie)
end
function M:_matka(t)
	local rz = self.matka
	if t < P.MATKA or t > (if GOL then P.TING + 0.02 else P.PEKA + 1.7) then
		chowaj(rz)
		chowaj(self.mina)
		return
	end
	local cf, s = self:_gdzieMatka(t)
	self.mcf, self.ms = cf, s
	local o, u, wo, wu = buzia(t)
	local nie, sk = {}, { [o] = wo, [u] = wu }
	for _, n in MINY do nie[n] = n ~= o and n ~= u and not (n == "Gardlo" and u == "Wylot") end
	sk.Gardlo = wu
	local pol = nadety(t)
	nie.PolP, nie.PolL = pol > 0.06, pol > 0.06
	stawiaj(rz, cf, s, nil, sk, nie)
	self:_mina(t, cf, s, pol)
	-- lampki biegną łagodnie, dwie barwy na przemian; bez prądu ciemne
	local pr = Kot.prad(t)
	local w = 0.5 + 0.5 * sin(if t < 5.2 or t > 10.7 then 7 * t else 2.4 * t)
	pr = (pr * 8 + 0.5) // 1 / 8
	w = (w * 8 + 0.5) // 1 / 8
	if self.lampy ~= pr * 100 + w then
		self.lampy = pr * 100 + w
		rz.k.LampyA.m.Color = CIEMNA:Lerp(ZOLTY, pr * (0.35 + 0.65 * w))
		rz.k.LampyB.m.Color = CIEMNA:Lerp(ROZ, pr * (1 - 0.65 * w))
		rz.k.Obrys.m.Color = CIEMNA:Lerp(LIMONKA, pr)
	end
	local g = ((1 - pr) * 4 + 0.5) // 1 / 4
	if self.szary ~= g then
		self.szary = g
		local c = BIEL:Lerp(ZGASZONY, g)
		for _, n in { "Kadlub", "Twarz", "PolP", "PolL" } do Mix.barwa(rz.k[n].m, c) end
	end
end
-- olbrzymi talerz: statek-matka jest większy od boiska, buzia to tylko jego przód. Widać go od spodu, nigdy w całości
function M:_talerz(t)
	local rz = self.tal
	local kon = if GOL then P.CIECIE else P.PEKA + 0.62
	if t < P.TALERZ or t > kon then
		chowaj(rz)
		self:_plama(2, PK, 0, CIEN)
		return
	end
	local x = wyjscie(udzial(P.TALERZ, P.TALERZ + 0.46, t), 1.6)
	local e = if GOL then 0 else max(0, t - P.PEKA)
	local gas = gladko(P.GASNIE, P.GASNIE + 0.5, t) * (1 - gladko(P.BONK + 0.02, P.WSTAJE + 0.10, t))
	local p = PK * POZIOM + Y * (21.5 + 0.35 * sin(1.7 * t) + 7 * gas + 5 * gladko(P.WCIAGA, P.WDECH + 0.10, t)) - KU * (7 - 62 * (1 - x)) + Y * (5 * (1 - x))
	p += Y * (1.1 * sus(t, P.MATKA_STOI, 1, 6, 20) + 0.8 * sus(t, P.BONK, 1, 7, 26) + 95 * e * e) - KU * (40 * e * e)
	stawiaj(rz, CF(p) * KAT(0, 0.22 * t, 0), 1)
	for i, od in P.RZEDY do
		local w = gladko(od, od + 0.05, t) * (1 - gladko(P.GASNIE - 0.06 * i, P.GASNIE - 0.06 * i + 0.05, t)) + gladko(P.WSTAJE + 0.06 * i, P.WSTAJE + 0.06 * i + 0.05, t)
		w = (w * 4 + 0.5) // 1 / 4
		if self.rzedy[i] ~= w then
			self.rzedy[i] = w
			rz.k["Pas" .. i].m.Color = CIEMNA:Lerp(if i == 2 then ROZ else ZOLTY, w)
		end
	end
	self:_plama(2, p, 30 * (1 - gladko(0, 0.5, e)), CIEN, 0.045)
end
-- własna noc: domyślna ma przy ziemi fiolet, który gryzie się z zielenią. Pierścień stoi daleko za krainą i podnosi się zza horyzontu
function M:_niebo(t)
	local h = gladko(P.NIEBO, P.NIEBO + 0.60, t) * (1 - gladko(P.DNIEJE, P.DNIEJE + (if GOL then 0.30 else 0.80), t))
	local k = self.nieb
	local jest = h > 0.01
	if k.wl ~= jest then k.wl, k.m.Transparency = jest, if jest then 0 else 1 end
	if jest then 
		local q = V3(k.b.X, k.b.Y * h, k.b.Z)
		if k.s ~= q then k.s, k.m.Size = q, q end
		L.stan(k.m, CF(BRAMA.Position * POZIOM - Y * 15.5))
	end
end

---------------------------------------------------------------- trzy spodki z pilotami
local WSP = 3.8 -- wysokość spodka nad piłką, gdy wisi nad kotkiem
local function miejsceSil(self, i, t) -- gdzie spodki pracują w siłowaniu: dwa po bokach piłki, trzeci siedzi statkowi na głowie i go popycha
	local pc = min(1.1, Kot.pcha(t))
	local gas = gladko(P.GASNIE, P.GASNIE + 0.3, t) * (1 - gladko(P.WSTAJE, P.WSTAJE + 0.15, t))
	local bob = Y * (0.22 * sin(3.4 * t + 2 * i)) - Y * (0.5 * gas)
	if i == 3 then
		local c = if self.mcf then self.mcf else MATKA
		local ust = gladko(P.GASNIE + 0.1, P.WYCHODZI + 0.05, t) * (1 - gladko(P.WSTAJE + 0.2, P.WSTAJE + 0.7, t)) -- w ciszy ustępuje miejsca kosmicie, który z niego wyskakuje
		return c * (V3(0, 7.4, 2.2) * SM) + Y * (0.4 - 0.5 * pc + 7 * ust) - KU * (9 * ust)
	end
	local z = if i == 1 then 1 else -1
	return PK + BOK * (z * (8.6 + 1.0 * pc)) + Y * (4.6 + 0.7 * pc) - KU * (1.5 + 1.2 * pc) + bob
end
local HOV = { { P.HAMUJE - 0.02, -1.3 }, { P.HAMUJE + 0.10, -1.7 }, { P.HAMUJE + 0.26, 0.7 }, { P.HAMUJE + 0.42, -0.2 }, { P.PROMIEN, 0 } }
function M:_gdzieSpodek(i, t)
	local a, b, c, d -- przylatuje a–b, niesie piłkę od c do d
	if i == 1 then a, b, c, d = 0.98, P.HAMUJE, 3.08, P.SKOKI[2] + 0.02 elseif i == 2 then a, b, c, d = 3.34, 3.62, P.SKOKI[2] + 0.05, P.SKOKI[3] + 0.02 else a, b, c, d = 3.60, 3.88, P.SKOKI[3] + 0.05, P.ODDAJE end
	local q
	if t < c + 0.25 then
		local od, stoi
		if i == 1 then -- gwiazda, która zatrzymuje się nad piłką
			stoi = START - KIER * 0.7 + Y * (RP + WYS + WSP + 0.6 + (if t > P.HAMUJE - 0.02 then klucze(HOV, t, 2) else -1.3) + 0.12 * sin(5 * t))
			od = START - kier(74) * 74 + Y * 40 - KIER * 6
		else
			stoi = tor(c + 0.10) + Y * LINA
			od = stoi + PRAWO * (if i == 2 then -17 else 17) + Y * 9 + KIER * 6
		end
		q = od:Lerp(stoi, if i == 1 then udzial(a, b, t) ^ 1.6 else gladko(a, b, t))
	end
	local n = gladko(c, c + 0.22, t)
	if n > 0 then
		local tr = tor(min(t, d)) + Y * LINA
		if t > d then tr += Y * (1.6 * gladko(d, d + 0.35, t)) - KIER * (0.8 * gladko(d, d + 0.35, t)) end
		q = if q then q:Lerp(tr, n) else tr
	end
	local g = gladko(d + 0.04, d + 0.62, t)
	if g > 0 then
		local m = miejsceSil(self, i, t)
		q = q:Lerp(m, g) + Y * (2.2 * sin(pi * g))
	end
	if t <= PCHA - 0.6 then return q end
	if GOL then
		local x = if t < P.CIECIE then 0 else 0.55 + 0.45 * wyjscie(udzial(P.CIECIE, 11.75 + 0.05 * i, t), 2) -- po cięciu dolatują na swoje miejsca z góry
		local cel = wKadrze(KON_D - 2, ({ 0.84, 0.02, 0 })[i], ({ 11.8, 11.4, 0 })[i]) + Y * (0.25 * sin(4 * t + i))
		if i == 3 then cel = wKadrze(KON_D - 5, -0.30, 13.2) + Y * (0.25 * sin(4 * t + i)) end
		if t >= P.CIECIE then q = cel + Y * (9 * (1 - x)) end
		local hop = self.hop * self.taniec
		q += Y * (0.75 * hop) + SCENA[3] * (0.5 * self.takt * self.taniec)
		local u = udzial(P.ODLATUJA + 0.05 * i, P.TING, t)
		if u > 0 then q += (Y * 14 - SCENA[2] * 50 + SCENA[3] * ({ -2, 5, -9 })[i]) * u ^ 2 end
		return q
	end
	if t <= P.PEKA then return q end
	-- obrona: pierwszy i drugi pędzą na siebie i się stukają, trzeci ucieka ze statkiem-matką
	if i == 3 then
		local e = t - P.PEKA
		return q + Y * (3 * e + 5 * e * e) - SCENA[3] * (9 * e * e) - SCENA[2] * (12 * e * e)
	end
	local z = if i == 1 then 1 else -1
	local zd = PK + Y * 3.8 + KU * 1.6
	local obok = zd + BOK * (z * 2.05)
	if t < P.BONK2 then return q:Lerp(obok, udzial(P.PEKA, P.BONK2, t) ^ 1.6) end
	local e = t - P.BONK2
	if i == 2 then -- odbija się i spada na trawę koło kotka
		local cel = wKadrze(self.dymD, self.dymX, self.dymY)
		local x = udzial(P.BONK2 + 0.03, P.SPADA, t)
		return obok:Lerp(cel, x) + Y * (2.6 * 4 * x * (1 - x)) + Y * (0.35 * abs(sin(11 * (t - P.SPADA))) * exp(-6 * max(0, t - P.SPADA)) * (if t > P.SPADA then 1 else 0)) + (if t > P.ZWIEWA then (Y * 16 - SCENA[2] * 14) * (t - P.ZWIEWA) ^ 2 * 3 else ZERO)
	end
	return obok + BOK * (z * (3.4 * wyjscie(min(1, e / 0.5), 2) + 4.5 * e * e)) + Y * (1.6 * sin(min(pi, 5 * e)) + 5.5 * e * e) - KU * (13 * e * e) + BOK * (0.7 * sin(12 * e) * min(1, e))
end
function M:_spodek(i, t)
	local rz = self.sp[i]
	local od = ({ 0.98, 3.34, 3.60 })[i]
	local do_ = if GOL then P.TING else ({ 12.9, 14.3, P.PEKA + 0.30 })[i]
	if t < od or t > do_ then
		chowaj(rz)
		return
	end
	local p = self:_gdzieSpodek(i, t)
	local h = 0.028
	local v = (self:_gdzieSpodek(i, t + h) - self:_gdzieSpodek(i, max(od, t - h))) / (2 * h)
	-- przechyla się w stronę ruchu, a przy hamowaniu na odwrót
	local m = v.Magnitude
	local os = Y:Cross(v)
	local prz = if os.Magnitude > 0.5 then CFrame.fromAxisAngle(os.Unit, rad(40) * m / (m + 26)) else CFrame.identity
	local kam = self.kam
	local przod = poziom(kam - p, KU) -- pilot patrzy na widza
	local s = 0.86 * (1 - 0.22 * gladko(P.MATKA_STOI, KON, t) * (1 - gladko(PCHA, PCHA + 0.15, t))) -- w siłowaniu mniejsze: liczą się piłka i obrona
	local obr = CFrame.lookAlong(ZERO, przod)
	local kol = KAT(rad(5) * sin(3.3 * t + i), 0, rad(5) * sin(2.7 * t + 2 * i))
	local pc = Kot.pcha(t)
	local macha, zez, czul = 0, false, KAT(rad(10) * sin(9 * t + i), 0, rad(12) * sin(7.3 * t + 2 * i))
	if i == 1 then
		s *= 1.04
		kol *= KAT(0, 0, sus(t, P.HAMUJE, 0.75, 5, 21)) -- hamuje z piskiem: buja się
		macha = okno(t, P.KCIUK - 0.10, 3.02, 0.08, 0.1)
	end
	if t > KON - 0.1 and t < PCHA and i < 3 then kol *= KAT(0, 0, rad(-16) * (if i == 1 then 1 else -1) * (0.35 + 0.9 * pc)) end -- odchyla się, gdy ciągnie
	if GOL and t > P.SIATKA then
		kol *= KAT(0, 0, rad(17) * self.takt * self.taniec * (if i == 2 then -1 else 1))
		macha = self.taniec
	elseif not GOL and t > P.BONK2 - 0.01 and i < 3 then
		zez = true
		local e = t - P.BONK2
		if i == 2 and t > P.SPADA then -- kołysze się na trawie jak talerzyk na stole, coraz szybciej i coraz niżej
			local u = t - P.SPADA
			local ug = rad(24) * exp(-1.7 * u) + rad(9)
			local f = 9 * u + 5 * u * u
			if u > 1.4 then f = 9 * 1.4 + 5 * 1.96 + 0.4 * (u - 1.4) end
			kol = CFrame.fromAxisAngle(V3(cos(f), 0, sin(f)), ug)
			prz = CFrame.identity
		else
			kol *= KAT(0.5 * sin(13 * e), 0, 0.6 * sin(11 * e + 1))
		end
		if i == 1 then s *= 1 - gladko(1.1, 1.75, e) end
	elseif not GOL and i == 3 and t > P.PEKA then
		s *= 1 - gladko(0.05, 0.28, t - P.PEKA)
	end
	if GOL and t > P.ODLATUJA then s *= 1 - 0.95 * gladko(P.ODLATUJA + 0.1, P.TING, t) end
	if i > 1 then s *= gladko(od, od + 0.12, t) end
	local jedzie = if t < 5.2 or t > 10.7 then 5 * t else 1.8 * t -- jak szybko kręcą się lampki
	local bezPilota = not GOL and i == 2 and t > P.WYSIADA
	local g = CF(p) * prz * obr * kol
	stawiaj(rz, g, s, { Lampy = KAT(0, jedzie, 0), Czulki = czul, Lapa = KAT(0, 0, macha * (rad(28) + rad(26) * sin(if t < 5 then 17 * t else 12 * t))) }, { Lampy = 1.03 }, { Zez = not zez or bezPilota, Pilot = bezPilota, Czulki = bezPilota, Lapa = bezPilota })
	self.spP[i], self.spS[i] = g, s
end

---------------------------------------------------------------- mały kosmita z kluczem (i z mandatem)
function M:_kosmita(t)
	local rz = self.kos
	local jest = (t > P.WYCHODZI and t < P.WSTAJE + 0.75) or (GOL and t > P.KOSMITA_LADUJE - 0.42 and t < P.TING) or (not GOL and t > P.WYSIADA and t < P.ZWIEWA + 0.5)
	if not jest then
		chowaj(rz)
		self:_kartka(nil)
		return
	end
	local poza, nie, s, W = {}, {}, 1.35, nil
	local sk = {}
	local rp, lp, gl, uszy = 8, 8, CFrame.identity, KAT(rad(9) * sin(8 * t), 0, rad(9) * sin(6.4 * t))
	local lb, rb = 10, 10
	if t < 10.5 then
		-- na czubku statku: wskakuje, przymierza się, PUK, patrzy na widza, wielki zamach, BONK
		local m = self.mcf or MATKA
		s = 1.55 -- tu jest głównym bohaterem
		local top = m * (V3(1.7, 6.25, 0.2) * SM)
		local przod = (KU * 0.75 + BOK).Unit -- prawie z profilu, z lewej strony czubka: widać i jego, i klucz, i w co wali
		local x = udzial(P.WYCHODZI, P.WYCHODZI + 0.26, t)
		local e = max(0, t - P.WSTAJE - 0.02)
		local y = -3.4 * (1 - x) + 3.4 * 4 * x * (1 - x) * 0.55 + (if e > 0 then 11 * e - 26 * e * e else 0) -- po BONK wyrzuca go w górę i spada za statek
		W = CF(top + Y * (y + 0.10) - KU * (2.6 * (1 - x) + 5 * e) + BOK * (2.2 * e)) * CFrame.lookAlong(ZERO, przod) * KAT(-9 * e, 0, 0)
		local ramie = { { P.WYCHODZI, 40 }, { 8.42, 30 }, { 8.60, 58 }, { P.PUK - 0.06, 56 }, { P.PUK, 34 }, { P.PUK + 0.07, 52 }, { P.PUK + 0.14, 40 }, { 8.94, 40 }, { 9.10, 90 }, { P.BONK - 0.045, 98 }, { P.BONK, 17 }, { P.BONK + 0.035, 17 }, { P.BONK + 0.12, 40 }, { 9.7, 150 } }
		rp = klucze(ramie, t, 2)
		lp = klucze({ { 8.94, 10 }, { 9.10, 90 }, { P.BONK - 0.045, 98 }, { P.BONK, 20 }, { P.BONK + 0.035, 20 }, { 9.7, 150 } }, t, 2)
		rb, lb = 0, 6
		local zerka = gladko(P.PUK + 0.10, P.PUK + 0.16, t) * (1 - gladko(9.00, 9.08, t)) -- nic? zerka na widza i kręci głową
		gl = KAT(rad(-14) * (1 - zerka), rad(38) * zerka + rad(7) * zerka * sin(34 * t), rad(8) * zerka)
		poza.Tulow = KAT(rad(klucze({ { 9.0, 0 }, { 9.18, 20 }, { P.BONK - 0.045, 24 }, { P.BONK, -26 }, { 9.42, -12 } }, t, 2)), 0, 0)
		s *= gladko(P.WYCHODZI, P.WYCHODZI + 0.06, t) * (1 - gladko(P.WSTAJE + 0.45, P.WSTAJE + 0.72, t))
	elseif GOL then
		nie.Klucz = true
		local K0 = Kot.SCENA or { ZERO, BZ, BX }
		local gdzie = K0[1] + SCENA[3] * 3.55 + SCENA[2] * 0.5
		local e = t - P.KOSMITA_LADUJE
		local y = if e < 0 then 9.5 * udzial(0, -0.42, e) else 0
		local leci = udzial(P.ODLATUJA + 0.10, P.TING, t)
		y += 0.62 * self.hop * self.taniec + 11 * leci ^ 1.7
		W = CF(gdzie + Y * y) * CFrame.lookAlong(ZERO, (SCENA[2] - SCENA[3] * 0.10).Unit) * KAT(0, 0, rad(9) * self.takt * self.taniec)
		local w = self.takt
		local tn = self.taniec
		rp, lp = mix(120, 100 + 62 * w, tn), mix(120, 100 - 62 * w, tn) -- łapy na przemian w górę, w drugą stronę niż kotek
		rb, lb = 26, 26
		gl = KAT(0, rad(-12) * w * tn, rad(10) * w * tn)
		if t > P.ODLATUJA then rp, rb = 165, 24 + 26 * sin(20 * t) end
		s *= (1 - 0.95 * gladko(0.55, 1, leci)) * (1 - 0.16 * sus(t, P.KOSMITA_LADUJE, 1, 9, 22))
	else
		nie.Klucz = true
		local K0 = Kot.SCENA or { ZERO, BZ, BX }
		local gdzie = K0[1] + SCENA[3] * 6.3 + SCENA[2] * 1.6
		local skad = self.spP[2].Position + Y * 1.0
		local x = udzial(P.WYSIADA, P.MANDAT - 0.05, t)
		local ucieka = max(0, t - P.ZWIEWA)
		W = CF(skad:Lerp(gdzie, x) + Y * (2.6 * 4 * x * (1 - x)) + SCENA[3] * (16 * ucieka)) * CFrame.lookAlong(ZERO, (SCENA[2] * (1 - ucieka) - SCENA[3] * (mix(0.45, 0.12, gladko(P.CZYTA, P.CZYTA + 0.12, t)) - 3 * ucieka)).Unit)
		local daje = okno(t, P.MANDAT - 0.06, P.CZYTA + 0.02, 0.08, 0.14)
		local wzrusza = okno(t, P.CZYTA + 0.10, P.CZYTA + 1.15, 0.12, 0.2) -- no co? przepisy to przepisy
		rp, rb = mix(mix(10, 92, daje), 62, wzrusza), mix(10, 62, wzrusza)
		lp, lb = mix(10, 62, wzrusza), mix(10, 62, wzrusza)
		gl = KAT(0, rad(-10) * daje, rad(13) * wzrusza)
		s *= gladko(P.WYSIADA, P.WYSIADA + 0.05, t) * (1 - gladko(P.ZWIEWA + 0.2, P.ZWIEWA + 0.5, t))
	end
	poza.LapaP = KAT(rad(rp), 0, 0) * KAT(0, 0, rad(rb))
	poza.LapaL = KAT(rad(lp), 0, 0) * KAT(0, 0, rad(-lb))
	poza.Glowa, poza.Czulki = gl, uszy
	if t < 10.5 then sk.Klucz = 1.05 end
	stawiaj(rz, W, s, poza, sk, nie)
	self.kosS = s
	if not GOL and t > P.MANDAT - 0.12 then self:_kartka(t) else self:_kartka(nil) end
end
function M:_kartka(t) -- mandat: najpierw w łapie kosmity, potem kotek trzyma go obok buzi, przodem do widza
	local rz = self.man
	if not t or t > 14.36 then
		chowaj(rz)
		return
	end
	local kam = self.kam
	local lapa = self.kos.k.LapaP.cf * V3(0.1, -0.85 * self.kosS, -0.2)
	local a = CF(lapa + Y * 1.1) * CFrame.lookAlong(ZERO, poziom(kam - lapa, KU))
	local d = self.sc.kot.dlonL
	local cf = a
	if d then
		local p = d.Position
		local b = CF(p + Y * 0.95 + SCENA[3] * 0.45 + poziom(kam - p, KU) * 0.5) * CFrame.lookAlong(ZERO, (kam - p).Unit) * KAT(0, 0, rad(-5) + rad(2.5) * sin(6 * t))
		cf = a:Lerp(b, gladko(P.MANDAT + 0.04, P.MANDAT + 0.16, t))
	end
	stawiaj(rz, cf, 1.30 * sprezyscie(udzial(P.MANDAT - 0.12, P.MANDAT + 0.04, t)) * (1 - gladko(14.2, 14.34, t)))
end

-- gdzie statek ma usta w chwili t (bez tańca)
function M:_ustaW(t)
	local tn = self.taniec
	self.taniec = 0
	local cf, s = self:_gdzieMatka(t)
	self.taniec = tn
	return cf * (USTA * s)
end
---------------------------------------------------------------- graty: krążą w promieniu, spadają, gdy gaśnie prąd, a po golu statek wypluwa je za piłką
local NAZWY = { "Pacholek", "Kaczka", "Ryba", "Mleko" }
local GDZIE = { V3(-7.6, 0.80, 4.6), V3(9.4, 0.62, 8.6), V3(-3.6, 0.42, 6.4), V3(8.4, 0.80, 3.6) } -- gdzie lądują po golu (układ bramki)
function M:_wPromieniu(i, t, n, ziarno) -- miejsce rzeczy krążącej spiralą w promieniu
	local usta = self.usta
	local a, b = los(i, ziarno), los(i, ziarno + 1)
	local pc = Kot.pcha(t)
	local x = 0.42 + 0.30 * (0.5 + 0.5 * sin(0.9 * t + TAU * i / n)) + 0.10 * pc
	local f = TAU * i / n + 1.9 * t + a
	local r = mix(3.6, 2.3, x) + 0.5 * b
	return PK:Lerp(usta, x) + BOK * (r * cos(f)) + KU * (r * 0.75 * sin(f) + 0.3), f
end
function M:_graty(t)
	for i = 1, 4 do
		local rz = self.gr[i]
		local od = 4.55 + 0.10 * i
		local p, obr, s
		if i < 3 and t > od and t < P.SIORB - 0.04 then -- w promieniu krążą tylko dwa, żeby było widać piłkę i obronę
			local q, f = self:_wPromieniu(i, t, 2, 7)
			p, obr, s = q, KAT(1.3 * t + i, 1.7 * t, 0.9 * t), 1.35 * sprezyscie(udzial(od, od + 0.25, t))
			local ziemia = V3(q.X, 0.8, q.Z) + BOK * (1.2 * cos(f))
			local w = udzial(od, od + 0.35, t)
			p = ziemia:Lerp(q, gladko(0, 1, w))
			local sp0 = P.GASNIE + 0.05 * i
			if t > sp0 and t < P.WSTAJE + 0.6 then -- prąd zgasł: wszystko spada
				local q0, f0 = self:_wPromieniu(i, sp0, 2, 7)
				local e = t - sp0
				local lezy = V3(q0.X, skoki(q0.Y, 0, 60, 0.8, e * 1.0, 0.36), q0.Z) + BOK * (1.0 * cos(f0) * min(1, 2 * e))
				local wr = gladko(P.WSTAJE + 0.04 * i, P.WSTAJE + 0.55, t)
				local kr = min(e, 0.45)
				p, obr = lezy:Lerp(p, wr), KAT(1.3 * sp0 + i + 5 * kr, 1.7 * sp0, 0.9 * sp0 + 4 * kr):Lerp(obr, wr)
			end
			local ws = gladko(P.WCIAGA + 0.05 * i, P.WCIAGA + 0.05 * i + 0.26, t) -- znika w ustach statku przed piłką
			p, s = p:Lerp(self.usta, ws ^ 1.5), s * (1 - 0.95 * gladko(0.6, 1, ws))
		elseif GOL and t > P.GRATY[i] and t < 14.2 then
			local e = t - P.GRATY[i]
			local cel = BRAMA * GDZIE[i]
			local x = udzial(0, 0.52, e)
			local skad = self:_ustaW(P.GRATY[i])
			p = skad:Lerp(cel, x) + Y * (2.6 * 4 * x * (1 - x))
			if x >= 1 then p += Y * (skoki(0, 7, 34, 0, e - 0.52, 0.4)) end
			local kr = min(e, 0.95)
			obr = KAT(9 * (0.95 - kr) * (if i % 2 == 0 then 1 else -1), 0.6 * i + 2 * kr, 0)
			if i == 3 then obr *= KAT(0, 0, 0.5 * sin(22 * t) * exp(-1.2 * e)) end -- ryba się rzuca
			s = 1.7 * min(1, 0.3 + e * 9) * (1 - gladko(13.95, 14.15, t))
		end
		if p and s > 0.03 then stawiaj(rz, CF(p) * obr, s) else chowaj(rz) end
	end
end

---------------------------------------------------------------- (gol) krąg w zbożu, czułki bramkarza
function M:_zboze(t)
	if not GOL or t < P.ZBOZE or t > 14.5 then
		chowaj(self.zb)
		return
	end
	local sk, od = {}, { Obrecz = P.ZBOZE, Poduszka = P.ZBOZE + 0.08, Palec1 = P.PALCE[1], Palec2 = P.PALCE[2], Palec3 = P.PALCE[3], Palec4 = P.PALCE[4] }
	for n, s in od do
		local x = udzial(s, s + 0.17, t)
		sk[n] = if x <= 0 then 0 else sprezyscie(x) * (1 - gladko(14.1, 14.4, t))
	end
	stawiaj(self.zb, BRAMA * CF(2.4, 0.02, 9.6) * CFrame.lookAlong(ZERO, V3(0, 0, -1)), V3(0.82, 0.9, 0.82), nil, sk)
end
function M:_czulkiBramkarza(t)
	local w = if GOL then sprezyscie(udzial(P.CZULKI, P.CZULKI + 0.20, t)) * (1 - gladko(14.1, 14.4, t)) else 0
	local g
	if w > 0.03 then
		for _, c in self.sc.bramkarz.cz do if c.k == "Head" then g = c.m.CFrame end end
	end
	for i, c in self.cb do
		local jest = g ~= nil
		if c.wl ~= jest then
			c.wl = jest
			c.m.Transparency = if jest then 0 else 1
		end
		if jest then
			local K = Kot.SKALA
			local z = if i <= 2 then 1 else -1
			local s = 1.12 * w
			local kol = KAT(rad(7) * sin(8 * t), 0, rad(-z * 6 - 13 * self.takt * self.taniec + 5 * sin(9 * t + i)))
			c.m.Size = c.b * (s * K)
			L.stan(c.m, g * CF(c.os * K - V3(0, 0.05, 0)) * kol * CF(-c.os * (s * K)))
		end
	end
end

---------------------------------------------------------------- promienie, smycze, światła na trawie, kostki
local SWIATLO_T = L.E(RGB(150, 240, 96))
function M:_promienie(t, pb, kf)
	local roj = self.roj
	self.nk = 0
	local plama, plamaR = START, 0
	-- 1. nad piłką i kotkiem
	local w = okno(t, P.PROMIEN, U1 + 0.16, 0.16, 0.12)
	if w > 0.02 and self.spP[1] then
		local od = (self.spP[1] * CF(0, -0.95, 0)).Position
		local sze = gladko(P.UNOSI + 0.1, P.PLYWA + 0.2, t)
		local srodek = START - KIER * (1.9 * sze)
		self:_stozek(od, srodek + Y * 0.1, 0.95, mix(2.5, 4.7, sze), 7, 1.0 * t, gladko(P.PROMIEN, P.PROMIEN + 0.14, t) * (1 - gladko(U1 + 0.02, U1 + 0.16, t)), 0.22)
		plama, plamaR = srodek, mix(2.4, 4.6, sze) * w
		-- kępki trawy i ziemia odrywają się od murawy
		roj:grupa(START, CFrame.lookAlong(ZERO, KIER))
		for i = 1, 14 do
			local a, b = los(i, 3), los(i, 4)
			local x = (1.1 * (t - P.UNOSI) + a) % 1
			local r = (0.9 + 3.1 * b) * (1 - 0.55 * x)
			local f = TAU * i / 14 + 1.6 * t
			local z = gladko(0, 0.1, x) * (1 - gladko(0.7, 1, x)) * gladko(P.UNOSI, P.UNOSI + 0.2, t) * w
			roj:kostka(srodek + KIER * (r * cos(f)) + PRAWO * (r * sin(f)) + Y * (0.2 + 6 * x), (0.22 + 0.16 * a) * z, if i % 4 == 0 then 1 elseif i % 2 == 0 then 8 else 3)
		end
	end
	-- 2. promień, w którym spodek niesie piłkę
	for i = 1, 3 do
		local a = if i == 1 then U1 + 0.10 elseif i == 2 then P.SKOKI[2] + 0.04 else P.SKOKI[3] + 0.04
		local b = if i == 1 then P.SKOKI[2] + 0.06 elseif i == 2 then P.SKOKI[3] + 0.06 else P.ODDAJE + 0.08
		local z = okno(t, a, b, 0.07, 0.07)
		if z > 0.03 and self.spP[i] then self:_stozek((self.spP[i] * CF(0, -0.95, 0)).Position, pb - Y * 0.5, 0.75, 1.35, 4, 2.2 * t, z, 0.26) end
	end
	-- 3. promień statku-matki
	if self.mcf and t > P.ODDAJE and t < (if GOL then P.SIORB + 0.08 else P.PEKA + 0.4) then
		local z = okno(t, P.MATKA_STOI - 0.06, P.GASNIE, 0.18, 0.10) + gladko(P.WSTAJE, P.WSTAJE + 0.12, t)
		local wd = gladko(P.WCIAGA, P.WCIAGA + 0.22, t)
		local pc = Kot.pcha(t)
		local kon = pb:Lerp(PK, gladko(P.WCISKA, KON, t))
		if t < P.PEKA then
			local moc = if t > P.WSTAJE then 1.15 else 1
			local pred = klucze({ { 4, 6 }, { 5.2, 9 }, { 7.5, 11.5 }, { 9.3, 13 }, { 10.4, 14.4 }, { 11, 17.4 } }, t, 2) -- faza: w grze wszędzie podobnie szybko
			self:_stozek(self.usta, kon + Y * 0.9 * (1 - wd), 1.10 * (1 - 0.72 * wd) * moc, (1.85 + 0.30 * pc) * (1 - 0.84 * wd) * moc, 7, pred, min(1, z), 0.30 * (1 + 0.35 * pc) * (1 - 0.3 * wd))
			plama = if t > P.WCISKA - 0.1 then PK else plama
			plamaR = max(plamaR, 3.0 * min(1, z) * (1 - 0.6 * wd) * gladko(P.WCISKA - 0.1, KON, t))
		elseif not GOL then -- pęka jak gumka: pierścienie rozskakują się na boki
			local x = udzial(P.PEKA, P.PEKA + 0.23, t)
			for i = 1, 5 do
				local q = i / 5
				local bok = BOK * (if i % 2 == 0 then 1 else -1) * (5.5 * wyjscie(x, 2)) + Y * (2 * x - 7 * x * x)
				self:_krag(PK:Lerp(self.usta0, q) + bok, (Y + BOK * (1.6 * x * (if i % 2 == 0 then 1 else -1))).Unit, (1.5 + 1.2 * x) * (1 - gladko(0.4, 1, x)), 0.30 * (1 - x), i % 3 + 1)
			end
		end
	end
	-- 4. promień, w którym spada kotek, a potem kosmita
	local K0 = Kot.SCENA
	if K0 and t > (if GOL then P.CIECIE else 11.20) and t < 12.2 then
		local z = okno(t, if GOL then P.CIECIE - 0.06 else 11.20, if GOL then P.KOSMITA_LADUJE + 0.08 else P.KOT_SPADL + 0.10, 0.10, 0.12)
		if z > 0.03 then
			local sr = K0[1] + SCENA[3] * (if GOL then 1.6 * gladko(P.KOT_LADUJE - 0.1, P.KOT_LADUJE + 0.1, t) else 0)
			self:_stozek(sr + Y * 13, sr + Y * 0.1, 1.8, 2.5, 5, 1.6 * t, z, 0.30)
			plama, plamaR = sr, 2.6 * z
		end
	elseif GOL and K0 and t > P.ODLATUJA and t < P.TING + 0.1 then
		local z = okno(t, P.ODLATUJA, P.TING + 0.06, 0.10, 0.12)
		local sr = K0[1] + SCENA[3] * 3.55 + SCENA[2] * 0.5
		self:_stozek(sr + Y * 13, sr + Y * 0.1, 1.2, 1.7, 6, 1.6 * t, z, 0.24)
		plama, plamaR = sr, 1.8 * z
	end
	for i = self.nk + 1, #self.kregi do
		local k = self.kregi[i]
		if k.wl then k.wl, k.m.Transparency = false, 1 end
	end
	self:_plama(1, plama, plamaR, SWIATLO_T, 0.06)
end
local function smycz(roj, a, b, n, faza, grub) -- kostki energii biegną od piłki do spodka
	local d = b - a
	roj:grupa(a, CFrame.lookAlong(ZERO, d.Unit))
	for i = 1, n do
		local x = (i / n + faza) % 1
		roj:kostka(a + d * x - Y * (0.5 * sin(pi * x)), grub * (0.75 + 0.35 * sin(pi * x)) * gladko(0, 0.08, x) * (1 - gladko(0.92, 1, x)), if i % 3 == 0 then 1 elseif i % 3 == 1 then 2 else 3)
	end
end
function M:_kostki(t, pb, kf)
	local roj = self.roj
	-- gwiazda na niebie rośnie i spada prosto na kotka
	if t > 0.34 and t < P.HAMUJE + 0.05 then
		local p = self:_gdzieSpodek(1, max(0.98, t))
		local w = gladko(0.34, 0.98, t)
		local d = (p - self.kam).Magnitude
		gwiazdka(roj, p, (0.6 + 1.5 * w) * d / 34 * (1 - gladko(1.04, 1.16, t)), kf, 1, 2, 0.8 * t)
		if t > 0.98 then -- smuga
			local od = max(0.98, t - 0.10)
			Mix.wstega(roj, 16, function(x) return self:_gdzieSpodek(1, mix(t, od, x)) end, function(x) return 0.9 * (1 - x) * (1 - gladko(P.HAMUJE - 0.02, P.HAMUJE + 0.05, t)) end, function(x) return if x < 0.3 then 1 elseif x < 0.65 then 2 else 3 end)
		end
	end
	-- podmuch na trawie, gdy spodek hamuje
	local function krag(s, sr, r0, zas, n, bok, zyc, ton)
		local x = (t - s) / zyc
		if x <= 0 or x > 0.98 then return end -- przy samym końcu zaokrąglenie dawało ujemną wielkość
		Mix.pierscien(roj, n, CF(sr), r0 + zas * wyjscie(x, 2), V3(1, 0.7, 1) * (bok * min(1, x * 10) * (1 - gladko(0.35, 1, x))), ton or function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 8 else 3 end, { faza = s })
	end
	krag(P.HAMUJE, START + Y * 0.25, 1.2, 5.4, 26, 0.55, 0.55)
	krag(U1, START + Y * 0.25, 0.8, 3.6, 18, 0.40, 0.4)
	if t > U1 and t < U1 + 0.4 then iskry(roj, L.P(M.pilka(U1)), t - U1, 2.6, 5, 0.7, kf) end
	-- ślad skoków: za piłką zostaje krótka kanciasta smuga
	if t > U1 + 0.02 and t < P.MATKA_STOI + 0.1 then
		local sila = 1 - gladko(P.MATKA_STOI - 0.1, P.MATKA_STOI + 0.1, t)
		Mix.wstega(roj, 18, function(x) return tor(max(U1, t - 0.02 - 0.16 * x)) end, function(x) return 0.42 * sila * (1 - x) ^ 0.8 end, function(x, j) return if x < 0.2 then 1 elseif j % 4 == 0 then 4 elseif x < 0.6 then 2 else 3 end)
	end
	for n, s in P.SKOKI do -- gdzie spodek zakręcił: mały błysk z kostek
		if t > s + P.SKOK and t < s + P.SKOK + 0.3 then
			local p = tor(s + P.SKOK) + Y * 0.2
			local x = (t - s - P.SKOK) / 0.3
			Mix.pierscien(roj, 14, CF(p), 1.2 + 2.2 * wyjscie(x, 2), 0.30 * (1 - x), if n % 2 == 0 then 4 else 2, { faza = n })
		end
	end
	-- uderzenie i szarpnięcia
	if t > KON and t < KON + 0.7 then
		Mix.wybuch(roj, 26, PK, t - KON, { zas = 6.5, bok = 0.55, ton = { 1, 2, 3, 5 }, zyc = 0.5, spad = 5, ziarno = 3 })
	end
	-- smycze bocznych spodków
	local z = okno(t, KON - 0.1, P.GASNIE, 0.2, 0.08) + gladko(P.WSTAJE, P.WSTAJE + 0.15, t) * (1 - gladko(if GOL then P.WCIAGA + 0.2 else P.PEKA - 0.04, if GOL then P.WCIAGA + 0.36 else P.PEKA, t))
	if z > 0.05 then
		local fz = klucze({ { 4.9, 0 }, { 5.3, 0.9 }, { 7.5, 2.5 }, { 9.3, 3.6 }, { 10.6, 5.2 } }, t, 2)
		for i = 1, 2 do if self.spP[i] then smycz(roj, pb, (self.spP[i] * CF(0, -0.6, 0)).Position, 9, fz, (0.34 + 0.12 * Kot.pcha(t)) * z) end end
	end
	-- kępki trawy krążą w promieniu statku
	local wp = okno(t, KON, P.GASNIE + 0.1, 0.3, 0.1) + gladko(P.WSTAJE + 0.05, P.WSTAJE + 0.3, t) * (1 - gladko(P.WCIAGA + 0.1, P.WCIAGA + 0.35, t))
	if wp > 0.05 then
		roj:grupa(PK)
		for i = 1, 6 do
			local p = self:_wPromieniu(i, t * 1.15 + 3, 6, 21)
			roj:kostka(p, (0.20 + 0.20 * los(i, 23)) * wp, if i % 4 == 0 then 5 elseif i % 2 == 0 then 8 else 3)
		end
	end
	if t > P.PUK and t < P.PUK + 0.4 and self.klucz then -- PUK: jedna mała iskierka
		gwiazdka(roj, self.klucz, 0.55 * sin(pi * udzial(0, 0.4, t - P.PUK)), kf, 1, 6, 0.4)
	end
	if t > P.BONK and t < P.BONK + 0.6 and self.uderz then -- BONK: trzy gwiazdki odskakują od klucza w górę; bardziej w prawo schowałaby je plansza obrońcy
		local x = (t - P.BONK) / 0.6
		for i = 1, 3 do
			local f = rad(34 + 36 * (i - 1))
			local q = self.uderz + (kf.XVector * cos(f) + kf.YVector * sin(f)) * (0.8 + 2.9 * wyjscie(x, 2.4))
			gwiazdka(roj, q, (1.12 - 0.12 * i) * min(1, 0.45 + x * 7) * (1 - gladko(0.5, 1, x)), kf, if i == 2 then 4 else 1, 5, (2 - i) * x)
		end
	end
	if GOL then
		if t > P.CIECIE and t < TE then -- za piłką leci smuga energii; przed cięciem nic nie zasłania samej piłki
			Mix.wstega(roj, 14, function(x) return L.P(M.pilka(max(P.CIECIE + 0.001, t - 0.07 * x))) end, function(x) return 0.55 * (1 - x) end, function(x, j) return if x < 0.25 then 1 elseif j % 3 == 0 then 4 else 2 end)
		end
		if t > TE and t < TE + 0.9 then Mix.wybuch(roj, 34, T, t - TE, { zas = 9, bok = 0.75, ton = { 1, 2, 5, 3 }, zyc = 0.7, spad = 8, ziarno = 9, kier = BZ * 4 }) end
		krag(P.KOT_LADUJE, (Kot.SCENA and Kot.SCENA[1] or START) + Y * 0.2, 1.0, 1.9, 16, 0.32, 0.4)
		krag(P.KOSMITA_LADUJE, (Kot.SCENA and Kot.SCENA[1] or START) + SCENA[3] * 3.55 + Y * 0.2, 0.6, 1.5, 12, 0.28, 0.4)
		if t > P.TING - 0.05 and t < P.TING + 0.5 then
			local x = (t - P.TING + 0.05) / 0.55
			local p = szczytGol() + (Y * 9 - SCENA[2] * 46 + SCENA[3] * 4)
			gwiazdka(roj, p, 5.2 * sin(pi * min(1, x * 1.15)) ^ 0.8, kf, 1, 5, 0.9 * x)
		end
	else
		local zd = PK + Y * 3.8 + KU * 1.6
		if t > P.BONK2 and t < P.BONK2 + 0.6 then iskry(roj, zd, t - P.BONK2, 5.0, 5, 1.15, kf) end
		krag(P.SPADA, self.spP[2] and self.spP[2].Position * POZIOM + Y * 0.2 or START, 1.8, 2.6, 18, 0.45, 0.5)
		if t > P.SPADA + 0.05 and t < P.ZWIEWA + 0.2 and self.spP[2] then -- dymi kostkami
			local p = self.spP[2].Position + Y * 0.7
			roj:grupa(p)
			for i = 1, 9 do
				local x = (0.75 * (t - P.SPADA) + i / 9) % 1
				if t - P.SPADA > x / 0.75 then
					local a = los(i, 61)
					roj:kostka(p + SCENA[3] * ((a - 0.5) * 1.4 + 0.5 * sin(5 * x + i)) + Y * (4.2 * x), (0.30 + 0.55 * x) * (1 - gladko(0.6, 1, x)) * gladko(0, 0.1, x) * (1 - gladko(P.ZWIEWA, P.ZWIEWA + 0.2, t)), if i % 3 == 0 then 6 else 9)
				end
			end
		end
	end
end

---------------------------------------------------------------- budowa
local NOC = { { 0.00, RGB(30, 88, 136) }, { 0.032, RGB(26, 72, 128) }, { 0.075, RGB(22, 56, 114) }, { 0.13, RGB(20, 44, 102) }, { 0.21, RGB(20, 34, 92) }, { 0.31, RGB(24, 28, 86) }, { 0.39, RGB(30, 25, 84) }, { 0.48 } } -- pasy nocy od horyzontu w górę (ułamek promienia); ostatni pas ma barwę kopuły gry
local function noc() -- pierścień widoczny od środka, promień 48 (w grze ×10), gwiazdy z kwadratów w paru wielkościach
	local em = L.siatka()
	local RN, N = 48, 32
	L.naroza(em, 60)
	local function pole(a, b, y0, y1, k)
		local v = { em:AddVertex(a + Y * y0), em:AddVertex(b + Y * y0), em:AddVertex(b + Y * y1), em:AddVertex(a + Y * y1) }
		em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { k, k, k })
		em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { k, k, k })
	end
	local podl = em:AddColor(L.E(NOC[1][2]), 1)
	for i = 1, N do -- podłoga daleko za krainą: bez niej pod horyzontem świeciło fioletowe morze chmur
		local a, b = TAU * i / N, TAU * (i + 1) / N
		local A, B = V3(sin(a), 0, -cos(a)), V3(sin(b), 0, -cos(b))
		local v = { em:AddVertex(A * 9), em:AddVertex(B * 9), em:AddVertex(B * RN), em:AddVertex(A * RN) }
		em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { podl, podl, podl })
		em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { podl, podl, podl })
	end
	for j = 1, #NOC - 1 do
		local k = em:AddColor(L.E(NOC[j][2]), 1)
		for i = 1, N do
			local a, b = TAU * i / N, TAU * (i + 1) / N
			local zab = 0.012 * (floor(3 * los(i, j)) - 1) -- brzeg pasa w schodkach
			local y0 = NOC[j][1] + (if j > 1 then 0.012 * (floor(3 * los(i, j - 1)) - 1) else 0)
			pole(V3(sin(a), 0, -cos(a)) * RN, V3(sin(b), 0, -cos(b)) * RN, y0 * RN, (NOC[j + 1][1] + (if j < #NOC - 1 then zab else 0)) * RN, k)
		end
	end
	local g = { em:AddColor(L.E(RGB(236, 246, 255)), 1), em:AddColor(L.E(RGB(150, 190, 240)), 1), em:AddColor(L.E(RGB(190, 255, 170)), 1) }
	for i = 1, 160 do
		local a, y = TAU * (i + los(i, 71)) / 160, (0.055 + 0.39 * los(i, 72)) * RN
		local duza = i % 9 == 0
		local w = if duza then 0.30 elseif i % 3 == 0 then 0.24 else 0.17
		local k = g[if i % 11 == 0 then 3 elseif i % 2 == 0 then 1 else 2]
		local c, u = V3(sin(a), 0, -cos(a)) * (RN - 0.8), V3(cos(a), 0, sin(a))
		pole(c - u * w, c + u * w, y - w, y + w, k)
		if duza then
			pole(c - u * (3 * w), c + u * (3 * w), y - w / 3, y + w / 3, k)
			pole(c - u * (w / 3), c + u * (w / 3), y - 3 * w, y + 3 * w, k)
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, sp = {}, spP = {}, spS = {}, gr = {}, kregi = {}, plamy = {}, cb = {}, taniec = 0, takt = 0, hop = 0, kosS = 1, dymD = 19.5, dymX = -0.84, dymY = 1.35 }, M)
	s.matka = Mix.rzezba(dom, DaneM)
	for i = 1, 3 do s.sp[i] = Mix.rzezba(dom, DaneU) end
	s.mina, s.tal, s.rzedy = Mix.rzezba(dom, DaneN), Mix.rzezba(dom, DaneO), {}
	local n = noc()
	n.Name, n.Size, n.Transparency, n.Parent = "Noc", n.Size * 10, 1, dom
	s.nieb = { m = n, b = n.Size, wl = false }
	s.kos, s.man = Mix.rzezba(dom, DaneK), Mix.rzezba(dom, DaneF)
	if GOL then s.zb = Mix.rzezba(dom, DaneZ) else s.zb = { lista = {} } end
	for i, n in NAZWY do
		local m = Mix.czesc(DaneG, n):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.gr[i] = { lista = { { nazwa = n, od = ZERO, m = m, b = m.Size } } }
	end
	local function swiatlo(n)
		local m = Mix.czesc(DaneP, n):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	for i = 1, 9 do s.kregi[i] = swiatlo("Krag") end
	s.plamy[1], s.plamy[2] = swiatlo("Plama"), swiatlo("Plama")
	if GOL and sc.kot and sc.kot.cs then -- bramkarz dostanie takie same czułki jak kotek
		for _, n in { "CzulekP", "KulkaP", "CzulekL", "KulkaL" } do
			local c = sc.kot.cs[n]
			if c then
				local m = c.m:Clone()
				m.Name, m.Transparency, m.Parent = "CzulkiB", 1, dom
				if n:find("Kulka") then m.Color = L.E(RGB(255, 124, 192)) end
				table.insert(s.cb, { m = m, b = c.b, os = c.os, wl = false })
			end
		end
	end
	s.roj = Mix.roj(dom, 100, TONY, { obr = CFrame.identity })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(170, 255, 130), 14, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	if self.nieb.wl then self.nieb.wl, self.nieb.m.Transparency = false, 1 end
	for _, rz in { self.matka, self.mina, self.tal, self.sp[1], self.sp[2], self.sp[3], self.kos, self.man, self.zb, self.gr[1], self.gr[2], self.gr[3], self.gr[4] } do chowaj(rz) end
	for _, lista in { self.kregi, self.plamy, self.cb } do for _, k in lista do if k.wl then k.wl, k.m.Transparency = false, 1 end end end
	self.lampa.Brightness = 0
end
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.kam = kam
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	L.naBoisku(function()
		if t > PCHA then pb = PK end -- dalej piłka ma własną drogę, a promień kończy się tam, gdzie był
		-- wspólny taniec: takt −1 … 1, na zmianę w lewo i w prawo, hop 0–1 podskok w każdym takcie
		self.taniec = if GOL then okno(t, P.TANIEC - 0.06, P.ODLATUJA + 0.06, 0.12, 0.14) else 0
		local f = (t - P.TANIEC) / P.TAKT
		self.takt = if GOL then math.clamp(1.5 * cos(pi * (f - 0.15)), -1, 1) else 0
		self.hop = if GOL then abs(sin(pi * (f + 0.15))) else 0
		self.mcf = nil
		self:_niebo(t)
		self:_talerz(t)
		self:_matka(t)
		self.usta0 = MATKA * (USTA * SM) + PODJAZD
		self.usta = if self.mcf then self.mcf * (USTA * self.ms) else self.usta0
		for i = 1, 3 do self:_spodek(i, t) end
		self:_kosmita(t)
		if t > P.WYCHODZI and t < 10 and self.kos.k.Klucz.cf then self.klucz = self.kos.k.Klucz.cf * (V3(0, 0, -2.6) * 1.9) end
		if t > P.BONK - 0.02 and t < P.BONK + 0.02 then self.uderz = self.klucz end
		self:_graty(t)
		self:_zboze(t)
		self:_czulkiBramkarza(t)
		local srodek = if t > 11.2 then SCENA[1] - SCENA[2] * 20 + Y * 5 elseif t > 4.6 then PK + Y * 4 else pb
		local kf = CFrame.lookAt(srodek, kam) * KAT(0, pi, 0) -- +X w prawo kadru, +Y w górę
		self:_promienie(t, pb, kf)
		self:_kostki(t, pb, kf)
	end)
	self.roj:skoncz()
	local w1 = okno(t, P.PROMIEN, U1 + 0.2, 0.2, 0.2)
	local w2 = okno(t, P.MATKA_STOI, P.GASNIE + 0.1, 0.2, 0.2) + gladko(P.WSTAJE, P.WSTAJE + 0.1, t) * (1 - gladko(P.SIORB, P.SIORB + 0.3, t))
	self.lampa.Range, self.lampa.Brightness = 13 + 9 * w2, 1.5 * w1 + 2.2 * w2
	self.lampaZ.WorldPosition = if w1 > w2 then START + Y * 3.4 else PK + Y * 7.5 + KU * 5
end
local SILA = { { P.PROMIEN + 0.1, 0.22 }, { U1, 0.3 }, { P.MATKA_STOI, 0.34 }, { KON, 0.48 }, { P.BICIA[1], 0.2 }, { P.BICIA[2], 0.2 }, { P.BICIA[3], 0.24 }, { P.BONK, 0.42 }, { P.BICIA2[1], 0.24 }, { if GOL then TE else P.BONK2, 0.38 } }
function M:sila(t)
	local w = 0.17 * okno(t, KON + 0.1, P.GASNIE, 0.3, 0.1) -- w siłowaniu światło się trzyma, a szarpnięcia tylko je marszczą: w tempie gry osobne błyski szłyby częściej niż 3 na sekundę
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.05, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end
return M
