--!native
--!optimize 2
-- STRZAŁ „SATURN SLINGSHOT” (惑星直列): kotek ściąga na boisko planety i bawi się nimi jak piłkami. Z piłki wyskakują trzy planety-zabawki, zza murawy wschodzi olbrzymi śpiący Saturn.
-- Kotek naciąga jego pierścień jak gumę procy, puszcza oko i wystrzeliwuje sam siebie w piłkę. Piłka mija coraz większe planety, każda się budzi i rusza za nią, a orbita zostaje w powietrzu.
-- W siłowaniu planety stoją w rzędzie jak kołyska Newtona: Saturn cofa się na gumie i stuka, impuls biegnie do piłki. Gol: Saturn siada na poprzeczce i kręci pierścieniem dookoła bramki, kotek wjeżdża na Marsie.
-- Obrona: impuls wraca, Saturn dostaje w nos, pierścień zsuwa mu się na oczy, a mały Mars dotacza się do kotka.
-- PIERŚCIEŃ JEST JEDEN PRZEZ CAŁĄ SCENĘ (28 segmentów na dowolnej krzywej: `_guma`). Chwile są w Plan.luau. Rzeźby: modele/skille/planety.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
-- Wszystko liczy się od razu na boisku, więc z każdego miejsca wygląda tak samo.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local P = require(script.Parent.Plan)
local DaneO = require(script.Parent.DaneObreczy)
local Niebo = require(script.Parent.DaneNieba)
local udzial, wyjscie, sprezyscie, mix, los, klucze = L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local function gladko(a, b, t) return math.clamp(L.gladko(a, b, t), 0, 1) end -- wzór na samym końcu potrafi dać 1,0000000002, a wtedy rozmiar „1 − gladko” wychodził ujemny
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, acos = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.acos
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 krem, 2 złoto, 3 rudy, 4 turkus, 5 błękit, 6 granat, 7 trawa, 8 biel
local TONY = { RGB(255, 244, 206), RGB(255, 204, 78), RGB(255, 138, 58), RGB(70, 232, 218), RGB(74, 134, 255), RGB(36, 48, 150), RGB(104, 206, 110), RGB(255, 255, 255) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili rząd siłuje się z obroną
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local STUK = P.STUK
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end

---------------------------------------------------------------- planety: promień w rzędzie i odległość środka od środka piłki
local PLANETY = { { "Mars", 1.35, 0.34 }, { "Neptun", 2.10, 0.42 }, { "Jowisz", 2.95, 0.56 }, { "Saturn", 3.90, 6.0 } } -- nazwa, promień w rzędzie, promień na początku (zabawka; Saturn olbrzym). W rzędzie Saturn jest wyższy od bramki
local RZAD = {}
do
	local d = RP
	for i, p in PLANETY do
		RZAD[i] = d + p[2]
		d += 2 * p[2]
	end
end

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local OS = BZ -- oś rzędu planet: od piłki do Saturna
local LOT -- { czas, ile studów w stronę bramki, wysokość, w prawo }
local function tor(t) return START + KIER * klucze(LOT, t, 2) + Y * klucze(LOT, t, 3) + PRAWO * klucze(LOT, t, 4) end

-- KOŁYSKA: od kiedy Saturn się cofa, kiedy jest najdalej, od kiedy leci z powrotem, kiedy uderza, ile studów
local COFA = {
	{ 5.42, 5.74, 5.80, P.STUKI[1], 2.2 }, { 6.18, 6.92, 6.98, P.STUKI[2], 5.6 }, { 9.10, 9.28, 9.31, P.STUKI[3], 3.4 }, { 9.56, 9.76, 9.80, P.STUKI[4], 4.6 }, { P.NAPINA, P.CISZA2, 10.85, P.SKLADA, 7.0 },
}
local UDZIAL = { 0.14, 0.36, 0.64, 1 } -- w wielkim zamachu cofają się wszystkie, coraz dalej (harmonijka)
local function cofniecie(t, i)
	local w = 0
	for n, c in COFA do
		if t > c[1] and t < c[4] then
			w = c[5] * gladko(c[1], c[2], t) * (1 - udzial(c[3], c[4], t) ^ 2.2) * (if i == 4 then 1 elseif n == #COFA then UDZIAL[i] else 0)
		end
	end
	return w
end
-- impuls: kiedy dochodzi do planety i; w siłowaniu biegnie od Saturna do piłki, przy uderzeniu w obronę i po obronie od piłki do Saturna
local IMPULSY = { { KON, 1, 0.34 }, { P.STUKI[1], -1, 0.22 }, { P.STUKI[2], -1, 0.30 }, { P.PROSTUJE, -1, 0.20 }, { P.STUKI[3], -1, 0.26 }, { P.STUKI[4], -1, 0.30 }, { P.SKLADA, -1, 0.36 } }
if not GOL then table.insert(IMPULSY, { P.ODBITA, 1, 0.42 }) end
local function zgniot(t, i) -- 0–0,4: spłaszczenie planety wzdłuż rzędu (gaśnie sprężyście)
	local w = 0
	for _, s in IMPULSY do
		local e = t - s[1] - STUK * (if s[2] > 0 then i - 1 else 4 - i)
		if e > 0 and e < 0.7 then w += s[3] * exp(-8 * e) * cos(24 * e) end
	end
	return w
end
local function pchniecie(t) -- 0–1: impuls wciska piłkę w obronę
	local w = 0
	for n, s in P.STUKI do
		local a = s + 4 * STUK
		w = max(w, (if n == 1 then 0.7 else 1) * gladko(a - 0.03, a + 0.04, t) * (1 - gladko(a + 0.10, a + 0.42, t)))
	end
	return w
end
-- 0–1: obrona wygina rząd w łuk; prostuje się jednym szarpnięciem
local function luk(t) return gladko(P.WYGINA, P.NAJGORZEJ, t) * (1 - gladko(P.PROSTUJE - 0.10, P.PROSTUJE, t)) - 0.22 * gladko(P.PROSTUJE - 0.02, P.PROSTUJE + 0.02, t) * exp(-9 * max(0, t - P.PROSTUJE)) * cos(26 * (t - P.PROSTUJE)) end

-- 0–1: w najgorszej chwili Saturn próbuje się podnieść i opada; reszta tylko się kołysze (udział w wychyleniu)
local PROBA = { 0.16, 0.12, 0.2, 0.46 }
local function proba(i, t) return 1 - PROBA[i] * sin(pi * udzial(P.PROBUJE[1] + 0.03 * (4 - i), P.PROBUJE[2] - 0.03 * (i - 1), t)) ^ 2 end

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
		return C + Y * (0.34 * 4 * udzial(P.PAC, P.PAC + 0.22, t) * (1 - udzial(P.PAC, P.PAC + 0.22, t)) + 0.05 * gladko(1.9, 2.2, t) * (1 - gladko(P.CISZA - 0.04, P.CISZA, t)) * abs(sin(31 * t))) -- podskakuje, gdy wyskakują z niej planety; drży razem z gumą
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local s = gladko(KON, KON + 0.3, t) * (1 - gladko(P.CISZA2 - 0.1, P.CISZA2, t))
		return PK + (BX * (0.04 * sin(t * 59)) + Y * (0.04 * sin(t * 51 + 1))) * s - BZ * (0.30 * pchniecie(t) - 0.20 * luk(t))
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
local OBR = if GOL
	then { { 0, 0 }, { P.PAC, 0 }, { P.PAC + 0.24, 0.9 }, { 2.80, 0.9 }, { U1, 1.2 }, { U1 + 0.25, 5 }, { 4.22, 15 }, { KON, 24 }, { P.WYGINA, 40 }, { P.PROSTUJE, 41 }, { P.CISZA2, 56 }, { PCHA, 56.2 }, { TE, 63 }, { TE + 1.4, 20 * pi }, { NIES0, 20 * pi }, { NIES1 + 0.1, 16 * pi }, { D, 16 * pi } }
	else { { 0, 0 }, { P.PAC, 0 }, { P.PAC + 0.24, 0.9 }, { 2.80, 0.9 }, { U1, 1.2 }, { U1 + 0.25, 5 }, { 4.22, 15 }, { KON, 24 }, { P.WYGINA, 40 }, { P.PROSTUJE, 41 }, { P.CISZA2, 56 }, { 10.92, 56.2 }, { Czas.LAP, 60 }, { Czas.RZUT, 60 }, { WRACA, 53 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.DYSTANS = 33 -- z bliska rząd planet (24 studów) nie zmieściłby się między obroną a kotkiem
local CIECIE, TNIE = P.WIDZ, P.SKLADA -- cięcie na planety w jednej linii prosto na widza i z powrotem (gol: szeroki kadr na bramkę, obrona: kamera siłowania)
M.CIECIA = { CIECIE, TNIE }
M.WSTRZASY = { { P.WZESZEDL, 0.14 }, { U1, 0.30 }, { KON, 0.40 }, { P.PROSTUJE, 0.18 }, { P.SKLADA, 0.42 } }
for _, s in P.KROKI do table.insert(M.WSTRZASY, { s, 0.05 }) end
for n, s in P.STUKI do table.insert(M.WSTRZASY, { s, ({ 0.10, 0.24, 0.16, 0.22 })[n] }) end
for _, w in if GOL then { { TE, 0.36 }, { P.SIADA, 0.26 } } else { { P.W_NOS, 0.26 }, { P.KLAP, 0.12 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: z boku na procę, twarz kotka w ciszy, za piłką przez slalom, w siłowaniu z góry wzdłuż rzędu planet, po golu szeroki kadr na bramkę
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local FINAL_KAT = 0.10
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local KON_D, KON_H, KON_Y = 27, 3.2, 8.0 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy
local WALKA_FI = 0 -- (radiany) z której strony osi bramki stoi kamera siłowania
-- kamera siłowania: czas, dołożony kąt, odległość, wysokość nad piłką, na jak daleki punkt rzędu patrzy, wysokość tego punktu, przesunięcie rzędu w kadrze (w prawo)
local WALKA = {
	{ KON, 0.02, 31, 13.3, 7.0, 0, 0.09 }, { P.GUMA, 0.02, 32, 13.3, 7.0, 0, 0.12 }, { P.STUKI[1], 0, 32, 14.0, 6.6, 0, 0.15 },
	{ 6.92, 0.06, 37, 13.9, 9.0, 0, 0.15 }, { P.STUKI[2] + 0.06, 0, 31, 13.0, 6.0, 0.2, 0.165 }, { P.WYGINA, 0.02, 31.5, 13.0, 6.2, 0.4, 0.165 },
	{ P.NAJGORZEJ, 0.05, 31, 11.2, 5.6, 1.2, 0.155 }, { P.PROSTUJE - 0.06, 0.05, 30.5, 11.2, 5.6, 1.2, 0.155 }, { P.PROSTUJE + 0.12, 0.08, 32.5, 13.3, 6.8, 0.4, 0.165 },
	{ P.STUKI[4], 0.08, 31.5, 13.0, 6.6, 0.4, 0.165 }, { P.CISZA2, 0.14, 40, 12.9, 9.4, 0.4, 0.13 }, { PCHA, 0.14, 39.5, 12.7, 9.4, 0.4, 0.13 }, { PCHA + 0.1, 0.06, 32, 12.3, 7.0, 0.2, 0.11 },
}
local PO_OBRONIE -- { gdzie stoi kamera gry po obronie (na ziemi), kierunek od bramki do niej }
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
local function przedKamera(p, ku, d, pol) -- kotek stoi z lewej, blisko kamery, przodem do niej
	local praw = (-ku):Cross(Y)
	local przod = (ku + praw * 0.30).Unit
	Kot.SCENA = { p - ku * d - praw * (0.53 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
end
local function koniec()
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(-1.4, 0, 0)
	return G + dir * KON_D + Y * KON_H, G + Y * KON_Y
end
-- PROSTO NA WIDZA: kamera stoi tuż za piłką (po stronie strzelca) i patrzy wzdłuż rzędu; każda następna planeta jest dalej, większa i wyżej, więc widać cztery buzie naraz
local WIDZ = { { 1.55, 10.4, 2.8 }, { 2.75, 18.7, 6.8 }, { 4.3, 29.8, 13.6 }, { 6.6, 46.2, 22.4 } } -- promień, odległość w ciszy, odległość w chwili TUK
local WK, WD, WEL = ZERO, BZ, {} -- kamera, kierunek poziomo do planet, wysokości kątowe (radiany)
local function ustawWidza()
	WK, WD = PK + OS * 1.6 + Y * 1.4, OS
	local suma = 0
	WEL[1] = 0
	for i = 2, 4 do
		WEL[i] = WEL[i - 1] + 0.62 * (WIDZ[i - 1][1] / WIDZ[i - 1][2] + WIDZ[i][1] / WIDZ[i][2])
		suma = WEL[i]
	end
	local k = 0.45 / suma
	for i = 1, 4 do WEL[i] = -0.215 + WEL[i] * k end
end
local function naWidza(i, t)
	local w = WIDZ[i]
	local l = w[2] * mix(0.72, 1, gladko(CIECIE - 0.1, P.CISZA2, t))
	l = mix(l, w[3], udzial(P.RUSZAJA, P.SKLADA, t) ^ 1.8)
	local drzy = gladko(CIECIE, P.CISZA2, t) * 0.006 * l
	return WK + WD * l + Y * (l * math.tan(WEL[i]) + drzy * sin(61 * t + 2 * i)) + WD:Cross(Y) * (drzy * sin(73 * t + i)), w[1], 0.05 * sin(20 * t + i)
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else klucze(LOT, min(t, KON), 2)) - a[7])
		if t > U1 then G += PRAWO * (0.75 * (klucze(LOT, t - 0.05, 4) + klucze(LOT, t - 0.15, 4)) / 2 * gladko(U1, U1 + 0.2, t)) end -- kołysze się za piłką, więc planety mija bokiem i jej nie gubi
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		-- po kopnięciu omija kotka łukiem, bo z niektórych miejsc przelatywała mu przed samym nosem
		local r = c2 - START + KIER * 2.1
		local b = 0.5 * (sqrt(max(0, 74 - r:Dot(KIER) ^ 2)) + STRONA * r:Dot(PRAWO)) -- ile brakuje do 8,6 kroku w bok od niego
		c2 -= PRAWO * (STRONA * (b + sqrt(b * b + 0.6)) * gladko(U1, 3.32, t))
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
	end
	local p, cel
	do -- siłowanie: własna kamera, nisko za Saturnem; odjeżdża, gdy on się cofa, a przy najgorszym wygięciu podjeżdża do piłki
		local a = {}
		for i = 2, 7 do a[i] = klucze(WALKA, t, i) end
		local fi = WALKA_FI + a[2]
		local ku = BZ * cos(fi) + BX * sin(fi)
		p, cel = PK + ku * a[3] + Y * a[4], PK + OS * a[5] + Y * a[6]
		local wbok = (-ku):Cross(Y) * (-a[7] * pol * (a[3] - a[5]))
		p, cel = p + wbok, cel + wbok
	end
	if c2 then
		local x = gladko(4.30, 4.92, t)
		p, cel = c2:Lerp(p, x) + Y * (2.5 * 4 * x * (1 - x)), l2:Lerp(cel, x)
	end
	local cfP, cfL = cf.Position, cf.Position + cf.LookVector * 20
	if t >= CIECIE and t < TNIE then
		p = WK - WD * (0.5 * gladko(CIECIE, P.CISZA2, t))
		cel = p + WD * 10 + Y * (10 * math.tan(0.02))
	end
	if GOL then
		local a, b = koniec()
		if t > 6 then przedKamera(a * POZIOM, ((a - b) * POZIOM).Unit, 13.5, pol) end
		if t >= TNIE then -- od razu szeroki kadr na bramkę: bliżej, a potem odjeżdża
			p, cel = a:Lerp(b, 0.20 * (1 - gladko(TNIE, P.SIADA, t))), b - Y * (2.6 * (1 - gladko(TNIE + 0.1, P.SIADA, t)))
			local x = gladko(14.35, 15.1, t)
			p, cel = p:Lerp(cfP, x), cel:Lerp(cfL, x)
		end
	else
		local x = gladko(PCHA + 0.02, 11.52, t)
		p, cel = p:Lerp(cfP, x), cel:Lerp(cfL, x)
		if t > 6 then przedKamera(PO_OBRONIE[1], PO_OBRONIE[2], 12.6, pol) end
	end
	return CFrame.lookAt(p, cel)
end

local STACJE = {} -- { środek planety nad boiskiem, promień, środek orbity, promień orbity, kąt, przy którym mija ją piłka }
local WSCHOD_P = ZERO -- gdzie wschodzi olbrzymi Saturn (na ziemi)
local function ustawMiejsce(S, k)
	START, KIER, PRAWO = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local KT = START - k * 8 -- kotek z naciągniętą gumą
	local a0, a1, a2, a25
	for _, st in { 1, -1 } do
		STRONA = st
		a0, a1, a2, a25 = bezpiecznie(START - k * 4, 84, 15.5), bezpiecznie(START - k * 4, 90, 15.5), bezpiecznie(KT, 100, 11.5), bezpiecznie(START + k, 104, 14.5)
		if min(a0, a1, a2, a25) > 54 and max(a0, a1, a2, a25) < 140 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	Kot.STRONA = STRONA
	WSCHOD_P = START + KIER * 1.5 + PRAWO * (STRONA * 8.6)
	-- slalom: piłka mija planety na przemian z obu stron; im dalej do bramki, tym szerzej
	local s = math.clamp(e / 30, 0.45, 1.15) * STRONA
	LOT = {
		{ U1, 0, RP, 0 }, { P.MIJA[1], 0.17 * e, 2.3, -2.2 * s }, { P.MIJA[2], 0.38 * e, 3.6, 2.4 * s }, { P.MIJA[3], 0.63 * e, 4.6, -2.8 * s }, { 4.62, 0.83 * e, 4.4, -1.0 * s }, { KON, e, PK.Y, 0 }, { KON + 0.2, e + 4, PK.Y - 0.6, 0 },
	}
	local q = math.clamp(e / 34, 0.55, 1.1)
	for i = 1, 3 do
		local z = (if i == 2 then -1 else 1) * STRONA -- po przeciwnej stronie niż piłka
		local pi_ = tor(P.MIJA[i])
		local r = PLANETY[i][2] * q * 0.86
		local bok = PRAWO * z
		local o = pi_ + bok * (r + RP + 0.8)
		o = V3(o.X, max(o.Y, r * 0.9 + 0.4), o.Z)
		STACJE[i] = { p = o, r = r, R = (r + RP + 0.8), bok = bok }
	end
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- kamera z lewej: kotek stoi na prawo od piłki; z prawej: na lewo, a tam ekran zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (e * 0.3), 174, 14.5), bezpiecznie(START + k * (e * 0.62), 176, 15.5)
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.26, mix(166, a0, 0.5), 15.0, 5.4, 3.4, x(0.16, 0.36), 1.6 },
		{ 0.62, a0, 15.6, 5.0, 4.3, x(0.02, 0.36), 1.0 }, { P.LAPIE, a0, 17.2, 7.2, 4.1, x(-0.08, 0.46), 0 }, { 2.02, a1, 18.2, 7.6, 3.9, x(-0.09, 0.54), 0 }, { P.NACIAGNIETA, a1, 17.8, 7.2, 3.8, x(-0.09, 0.54), 0 },
		{ P.CISZA, mix(a1, a2, 0.7), 13.0, 3.9, 3.1, x(0.10, 0.34), 7.2 }, { 2.76, a2, 11.4, 3.0, 3.0, x(0.08, 0.32), 7.4 }, { 2.90, mix(a2, a25, 0.4), 14.0, 3.4, 2.9, x(0.08, 0.16), 3.4 },
		{ 3.10, a25, 14.5, 3.4, 2.8, x(-0.10, 0.10), 0 }, { 3.30, mix(a25, a3, 0.5), 14.0, 3.8, 3.2, -0.20, 0 }, { 3.55, mix(a25, a3, 0.88), 14.2, 4.6, 3.8, -0.30, 0 }, { 4.02, a4, 15.4, 6.6, 4.4, -0.32, 0 },
		{ 4.22, a4, 17.0, 7.8, 4.2, -0.30, 0 }, { 4.42, a4 + 1, 21.0, 11.0, 3.8, -0.26, 0 }, { 4.78, a4, 27.0, 13.0, 3.6, -0.14, 0 }, { 5.35, a4, 28.0, 13.0, 3.6, 0, 0 },
	}
	-- siłowanie: rząd biegnie od lewego dolnego rogu do piłki; plansze zostawiają szparę pochyloną tak samo
	WALKA_FI = math.clamp(fi * 0.4 + 0.20, -0.10, 0.50)
	local os = WALKA_FI - 0.40
	OS = BZ * cos(os) + BX * sin(os)
	ustawWidza()
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	local ku = BZ * cos(psi) + BX * sin(psi)
	PO_OBRONIE = { PK * POZIOM + ku * 16.5 - (-ku):Cross(Y) * 1.5, ku }
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end

---------------------------------------------------------------- gdzie jest planeta: środek, promień, obrót w płaszczyźnie kadru
local function bezier(a, b, c, d, x)
	local y = 1 - x
	return a * (y * y * y) + b * (3 * y * y * x) + c * (3 * y * x * x) + d * (x * x * x)
end
-- miejsce w rzędzie za piłką; ROZSYPKA: dokąd wypada planeta, gdy obrona prawie wygrywa (dalej od piłki, w górę, w prawo w kadrze)
local ROZSYPKA = { { 0.5, 1.5, 0.9 }, { 0.2, -0.6, -2.6 }, { -0.8, 4.4, 1.9 }, { 1.0, 0, 1.0 } }
local function wRzedzie(i, t)
	local Q = if t < KON then tor(t) else PK - BZ * (0.30 * pchniecie(t) - 0.20 * luk(t))
	local przerwa = 1.1 * i * (1 - udzial(4.40, KON + (i - 1) * STUK, t) ^ 2.2) -- dojeżdżają jak wagony: Mars pierwszy, Saturn ostatni
	local d = RZAD[i] + przerwa + cofniecie(t, i)
	for _, s in P.STUKI do -- po stuknięciu Saturn odskakuje odrobinę
		if i == 4 then
			local x = udzial(s, s + 0.26, t)
			d += 0.5 * 4 * x * (1 - x)
		end
	end
	local w = luk(t) * proba(i, t)
	local drzy = gladko(P.WYGINA, P.NAJGORZEJ, t) * (1 - gladko(P.PROSTUJE - 0.08, P.PROSTUJE, t))
	local bok = OS:Cross(Y)
	local ogon = if t < KON then 1 - gladko(4.50, 4.86, t) else 0 -- w locie wloką się za piłką niżej, jak ogon latawca, więc jej nie zasłaniają
	local niz = if ogon > 0 then ogon * min(0.42 * d, max(0, Q.Y - PLANETY[i][2] - 0.3)) else 0
	local z = ROZSYPKA[i]
	local p = Q + OS * (d + z[1] * w) - Y * niz + Y * (z[2] * w + 0.07 * drzy * sin(47 * t + 2 * i)) + bok * (z[3] * w)
	return V3(p.X, max(p.Y, PLANETY[i][2] + 0.12), p.Z)
end
local ZAB = { { 1.75, 2.9, 0.2, 0.30 }, { 2.45, 2.2, 2.3, -0.24 }, { 3.25, 1.7, 4.4, 0.16 } } -- planety-zabawki krążą wokół piłki: promień, prędkość, faza, pochylenie
local function zabawka(i, t)
	local z = ZAB[i]
	local x = sprezyscie(udzial(P.PAC + 0.03 * i, P.PAC + 0.03 * i + 0.40, t))
	local a = z[3] + z[2] * (t - P.PAC) - (if t > P.CISZA then z[2] * (min(t, P.PUSZCZA) - P.CISZA) * 0.8 else 0)
	local R = z[1] * x
	return START + Y * (RP + 0.5 + 0.9 * x + 2.2 * x * (1 - min(1, x))) + (KIER * cos(a) + PRAWO * sin(a)) * R + Y * (R * z[4] * sin(a + 0.8 * i)), PLANETY[i][3] * max(0.02, min(1.1, x))
end
-- (gol) miejsca nad i obok bramki: środek w układzie bramki, promień
local FINAL = { nil, { V3(12.6, 15.2, -4), 2.1 }, { V3(14.6, 4.6, -7), 4.0 }, { V3(3.0, 11.8, -0.8), 4.6 } }
local SIADA_T = { 0, 11.70, 11.62, P.SIADA }
local function gdzie(i, t)
	local r0 = PLANETY[i][2]
	if t < U1 and i < 4 then return zabawka(i, t) end
	if i < 4 and t < P.MIJA[i] + 0.10 then -- kopnięcie rozrzuca zabawki na boisko, tam rosną
		local st = STACJE[i]
		local a, ra = zabawka(i, U1)
		local x = wyjscie(udzial(U1 + 0.02 * i, P.MIJA[i] - 0.16, t), 2.4)
		return a:Lerp(st.p, x) + Y * (2.2 * 4 * x * (1 - x)), mix(ra, st.r, sprezyscie(udzial(U1 + 0.05, P.MIJA[i] - 0.06, t))), (1 - x) * 6 * (if i % 2 == 0 then 1 else -1)
	end
	if i == 4 and t < P.USTAWIA[4] then
		local R = PLANETY[4][3]
		local wst = udzial(P.WSCHOD, P.WZESZEDL, t)
		local y = mix(-8.5, 3.9, wyjscie(wst, 2)) + 0.7 * sin(pi * udzial(P.WZESZEDL - 0.16, P.WZESZEDL + 0.12, t))
		local p = WSCHOD_P + Y * y
		local ciagnie = gladko(P.LAPIE, P.NACIAGNIETA, t) * (1 - gladko(P.PUSZCZA, P.PUSZCZA + 0.05, t))
		p += (START - KIER * 7.5 - WSCHOD_P).Unit * (0.7 * ciagnie)
		if t <= P.PUSZCZA then return p, R, 0.07 * ciagnie * -STRONA + 0.02 * sin(2 * t) end
		-- guma strzeliła: odrzuca go w górę, a potem łukiem nad boiskiem goni piłkę
		local x = udzial(P.PUSZCZA, P.USTAWIA[4], t)
		x = mix(x, x * x * (3 - 2 * x), 0.5)
		local cel = wRzedzie(4, P.USTAWIA[4])
		local q = bezier(p, p + Y * 70 + PRAWO * (STRONA * 48), cel + Y * 40 - OS * 16, cel, x)
		return q, mix(R, r0, gladko(0.2, 0.95, x)), 0.9 * sin(pi * x) * STRONA
	end
	if t < P.USTAWIA[i] then -- obudziła się i goni piłkę
		local st = STACJE[i]
		local od = P.MIJA[i] + 0.10
		local x = gladko(od, P.USTAWIA[i], t)
		return st.p:Lerp(wRzedzie(i, t), x) + Y * (0.6 * 4 * x * (1 - x)) + st.bok * ((if i == 2 then 2.6 else 1.4) * 4 * x * (1 - x)), mix(st.r, r0, x), 0.5 * sin(TAU * x)
	end
	if t >= CIECIE and t < TNIE then return naWidza(i, t) end
	if t < (if GOL then TNIE else PCHA + STUK * (i - 1)) then return wRzedzie(i, t), r0, 0.04 * sin(3 * t + i) + ({ 0.5, -0.7, 0.55, -0.22 })[i] * luk(t) * (2 * proba(i, t) - 1) end
	if GOL then
		if i == 1 and t >= TNIE then return nil end -- Mars wiezie kotka
		local fi = FINAL[i]
		local do_ = SIADA_T[i]
		local b = BRAMA * fi[1]
		local x = udzial(TE - 0.04, do_, t)
		if x < 1 then
			local w = (1 - x) ^ 1.5
			return b + (Y * 24 + BZ * 5 + BX * ({ 0, 8, 6, -4 })[i]) * w, fi[2], w * 5 * (if i == 3 then -1 else 1)
		end
		local e = t - do_
		local hop = 0.55 * exp(-5 * e) * abs(sin(9 * e))
		local plynie = gladko(0.2, 0.8, e)
		if i == 2 then b += (BX * cos(1.3 * e) + Y * sin(1.3 * e) * 0.6 - BX) * (1.1 * plynie) end
		if i == 4 then b += BX * (0.45 * sin(5.2 * e) * plynie) + Y * (0.16 * abs(sin(5.2 * e)) * plynie) end -- kołysze biodrami, kręcąc pierścieniem
		if i == 3 then b += Y * (0.5 * abs(sin(4.2 * e)) * plynie) end
		return b + Y * hop, fi[2] * (1 - gladko(14.30, 14.62, t)), if i == 4 then -0.09 * sin(5.2 * e) * plynie else 0.08 * sin(3 * e + i)
	end
	return nil
end

---------------------------------------------------------------- twarze: chwila i mina (Spi, Oczy, Wysilek, Radosc, Zez)
local MINY = {
	{ { 0, "Spi" }, { P.MIJA[1], "Oczy" }, { P.USTAWIA[1], "Wysilek" }, { 5.5, "Oczy" }, { P.STUKI[1] - 0.1, "Wysilek" }, { 6.2, "Oczy" }, { 6.95, "Wysilek" }, { 7.3, "Radosc" } },
	{ { 0, "Spi" }, { P.MIJA[2], "Oczy" }, { P.USTAWIA[2], "Wysilek" }, { 5.55, "Oczy" }, { P.STUKI[1] - 0.1, "Wysilek" }, { 6.25, "Oczy" }, { 6.95, "Wysilek" }, { 7.35, "Radosc" } },
	{ { 0, "Spi" }, { P.MIJA[3], "Oczy" }, { P.USTAWIA[3], "Wysilek" }, { 5.60, "Oczy" }, { P.STUKI[1] - 0.1, "Wysilek" }, { 6.3, "Oczy" }, { 6.95, "Wysilek" }, { 7.4, "Radosc" } },
	{ { 0, "Spi" }, { P.NACIAGNIETA + 0.04, "Oczy" }, { P.PUSZCZA, "Radosc" }, { P.USTAWIA[4] - 0.1, "Wysilek" }, { 5.4, "Oczy" }, { 5.70, "Wysilek" }, { 6.2, "Radosc" }, { 6.70, "Wysilek" }, { 7.3, "Radosc" } },
}
for i, m in MINY do
	for _, w in { { P.WYGINA, "Oczy" }, { P.WYGINA + 0.35, "Wysilek" }, { P.PROSTUJE + 0.02, "Radosc" }, { P.STUKI[3] - 0.12, "Wysilek" }, { 10.12, "Radosc" }, { P.NAPINA + 0.1, "Wysilek" } } do table.insert(m, w) end
	if GOL then table.insert(m, { P.SKLADA + 0.1, "Radosc" }) else
		table.insert(m, { P.ODBITA + STUK * (i - 1), if i == 4 then "Zez" else "Oczy" })
		if i == 1 then table.insert(m, { P.MARS_TOCZY + 0.02, "Oczy" }) table.insert(m, { P.PRZYTULA + 0.10, "Radosc" }) end
	end
end
local function mina(i, t)
	local w = "Spi"
	for _, x in MINY[i] do if t >= x[1] then w = x[2] else break end end
	return w
end

-- i: numer planety, p: środek, r: promień, obrot: w płaszczyźnie kadru, ku: dokąd patrzy twarz, zg: spłaszczenie wzdłuż OS
function M:_poloz(i, p, r, obrot, ku, zg, twarz)
	local pl = self.pl[i]
	local jest = p ~= nil and r > 0.05
	if pl.wl ~= jest then
		pl.wl, pl.mina = jest, nil
		for _, m in pl.stale do m.m.Transparency = if jest then 0 else 1 end
		for _, m in pl.miny do m.m.Transparency = 1 end
	end
	if not jest then return end
	ku = ku.Unit
	local cf = CFrame.lookAlong(p, ku) * KAT(0, 0, obrot or 0)
	local a = OS
	local x, z = abs(a:Dot(cf.XVector)), abs(a:Dot(cf.ZVector))
	local sk = V3(1 - zg * x, 1 + 0.45 * zg, 1 - zg * z) * r
	if pl.mina ~= twarz then
		if pl.mina then pl.miny[pl.mina].m.Transparency = 1 end
		pl.mina = twarz
		pl.miny[twarz].m.Transparency = 0
	end
	local zm = pl.sk ~= sk
	pl.sk, pl.cf = sk, cf
	local function daj(m, c)
		if zm or m.sk ~= sk then
			m.sk = sk
			m.m.Size = m.b * sk
		end
		L.stan(m.m, c)
	end
	daj(pl.stale[1], cf)
	daj(pl.miny[twarz], cf)
	for n = 2, #pl.stale do -- uszy: chwieją się z opóźnieniem
		local m = pl.stale[n]
		local zn = if n == 2 then 1 else -1
		daj(m, cf * CF(m.staw * sk) * KAT(rad(5) * sin(4 * self.t + n) - 1.6 * zg, 0, zn * rad(4) * sin(3.3 * self.t)))
	end
end

---------------------------------------------------------------- PIERŚCIEŃ: 28 segmentów na obwodzie dwóch kół spiętych gumą
-- c1, r1: koło przy Saturnie; c2, r2: drugi koniec (łapy kotka albo Mars; nil: sam okrąg); N: w górę od płaszczyzny; szer, grub: przekrój; wir: obrót segmentów po obwodzie. Promienie liczą się po zewnętrznej stronie.
local SEG = 28
function M:_guma(c1, r1, c2, r2, N, szer, grub, wir, jest)
	local wl = jest ~= false and r1 > 0.1
	if self.obWl ~= wl then
		self.obWl = wl
		for _, k in self.ob do k.m.Transparency = if wl then 0 else 1 end
	end
	if not wl then return end
	N = N.Unit
	local u = if c2 then c2 - c1 else ZERO
	u -= N * u:Dot(N)
	local d = u.Magnitude
	u = if d > 1e-3 then u.Unit else (if abs(N.Y) > 0.5 then N:Cross(BX).Unit else Y)
	local w = N:Cross(u)
	local beta = 0
	if c2 and d > r1 - r2 + 1e-3 then beta = acos(math.clamp((r1 - r2) / d, -1, 1)) end
	local prosta = if beta > 0 then sqrt(max(0, d * d - (r1 - r2) ^ 2)) else 0
	local l1, l2 = r1 * (TAU - 2 * beta), if beta > 0 then r2 * 2 * beta else 0
	local obw = l1 + l2 + 2 * prosta
	local dl = obw / SEG
	local c2w = if beta > 0 then c2 - N * (c2 - c1):Dot(N) else c1
	for i, k in self.ob do
		local s = ((i - 1 + wir) % SEG) * dl -- od środka łuku przy c1 (po stronie przeciwnej do c2)
		local p, n
		if s <= l1 / 2 or s >= obw - l1 / 2 then
			local a = pi + (if s <= l1 / 2 then s else s - obw) / r1
			n = u * cos(a) + w * sin(a)
			p = c1 + n * (r1 - szer / 2)
		elseif s <= l1 / 2 + prosta then
			n = u * cos(TAU - beta) + w * sin(TAU - beta)
			p = (c1 + n * (r1 - szer / 2)):Lerp(c2w + n * (r2 - szer / 2), (s - l1 / 2) / prosta)
		elseif s <= l1 / 2 + prosta + l2 then
			local a = -beta + (s - l1 / 2 - prosta) / r2
			n = u * cos(a) + w * sin(a)
			p = c2w + n * (r2 - szer / 2)
		else
			n = u * cos(beta) + w * sin(beta)
			p = (c2w + n * (r2 - szer / 2)):Lerp(c1 + n * (r1 - szer / 2), (s - l1 / 2 - prosta - l2) / prosta)
		end
		local roz = V3(dl * 1.02, grub * 5, szer / 1.2)
		if k.roz ~= roz then
			k.roz = roz
			k.m.Size = k.b * roz
		end
		p += N * (if i % 2 == 0 then -0.012 else 0)
		L.stan(k.m, CFrame.fromMatrix(p, N:Cross(-n), N, -n))
	end
end
local WIR = { { 0, 0 }, { 1.0, 3 }, { P.LAPIE, 3.4 }, { P.PUSZCZA, 3.4 }, { P.PUSZCZA + 0.4, 12 }, { KON, 30 }, { P.GUMA, 32 }, { 7.0, 36 }, { P.CISZA2, 44 }, { P.SKLADA, 44 }, { TE, 50 }, { P.SIADA, 58 } }
if GOL then table.insert(WIR, { 14.6, 58 + 28 * 3.4 }) else table.insert(WIR, { 14.6, 62 }) end
function M:_obrecz(t, kam)
	local S = self.pl[4]
	local s = self.srodek[4]
	if not s then return self:_guma(ZERO, 0, nil, 0, Y, 1, 0.2, 0, false) end
	local p, r = s[1], s[2]
	local wir = klucze(WIR, t, 2)
	local doK = poziom(kam - p, BZ)
	local bok = doK:Cross(Y)
	if t < P.PUSZCZA + 0.5 then -- proca
		local e = t - P.PUSZCZA
		local kol = 0.10 * exp(-7 * max(0, t - P.WZESZEDL)) * sin(16 * (t - P.WZESZEDL)) + (if e > 0 then 0.10 * exp(-6 * e) * sin(38 * e) else 0)
		local R = r * 1.62 * (1 + kol)
		local c1 = p - Y * (0.30 * r)
		local k = gladko(P.LAPIE - 0.05, P.LAPIE + 0.03, t) * (1 - gladko(P.PUSZCZA, P.PUSZCZA + 0.07, t))
		local N = (Y + doK * mix(0.10 + 0.14 * exp(-3 * max(0, t - P.WSCHOD)), 0, gladko(P.LAPIE - 0.2, P.LAPIE, t)) + (if e > 0 then doK * (0.34 * gladko(0, 0.5, e)) + bok * (0.2 * gladko(0, 0.5, e)) else ZERO)).Unit
		if k > 1e-3 and self.chwyt then -- przy mniejszym k oba końce są w jednym punkcie i kierunek jest nieokreślony (NaN)
			local c2 = c1:Lerp(self.chwyt + KIER * 0.55, k)
			local u = (c2 - c1).Unit
			N = N:Lerp((Y - u * u.Y).Unit, k).Unit
			local nap = gladko(P.LAPIE, P.NACIAGNIETA, t) * k
			return self:_guma(c1, R, c2, 1.05, N, r * mix(0.62, 0.40, nap), r * 0.045, wir)
		end
		return self:_guma(c1, R, nil, 0, N, r * 0.62, r * 0.045, wir)
	end
	local lotN = (Y + doK * 0.34 + bok * 0.2).Unit
	if t >= CIECIE and t < TNIE then -- guma biegnie od Saturna po obu stronach widza
		local c1, c2 = p - Y * (0.30 * r), WK - WD * 3 - Y * 3.0
		local u = (c2 - c1).Unit
		return self:_guma(c1, r * 1.40, c2, 4.6, (Y - u * u.Y).Unit, 1.5, 0.30, wir)
	end
	if t < (if GOL then TNIE else PCHA + 0.02) then
		local g = gladko(P.USTAWIA[4] + 0.06, P.GUMA, t)
		local m = self.srodek[1][1]
		local c1 = p - Y * (mix(0.30, 0.24, g) * r)
		if g <= 1e-3 then return self:_guma(c1, r * 1.62, nil, 0, lotN, r * 0.62, r * 0.05, wir) end
		local c2 = c1:Lerp(m - Y * 0.20 + OS * 0.3, g)
		local u = (c2 - c1).Unit
		local N = lotN:Lerp((Y - u * u.Y).Unit, g).Unit
		return self:_guma(c1, r * mix(1.62, 1.36, g), c2, 2.35, N, mix(r * 0.62, 1.10, g), mix(r * 0.05, 0.28, g), wir)
	end
	if GOL then
		-- guma wraca na Saturna, a potem spada na bramkę jak hula-hop
		local g = 1
		local h = gladko(P.SIADA - 0.28, P.SIADA + 0.14, t)
		local e = max(0, t - P.SIADA)
		local plynie = gladko(0, 0.5, e)
		local kr = 5.2 * e -- hula-hop: pierścień kręci się wokół bioder
		local c = (p - Y * (0.30 * r)):Lerp(BRAMA * V3(1.2, 8.5 - 0.9 * exp(-4 * e) * sin(9 * e), 0.3), h) + (BX * cos(kr) + BZ * sin(kr)) * (0.9 * plynie * h)
		local N = lotN:Lerp((Y + (BX * cos(kr + 0.8) + BZ * sin(kr + 0.8)) * (0.13 * plynie) - BZ * 0.10).Unit, h).Unit
		local zn = 1 - gladko(14.34, 14.66, t)
		return self:_guma(c, mix(r * mix(1.36, 1.62, g), 10.9, h) * zn, nil, 0, N, mix(r * 0.5, 2.1, h) * zn, mix(r * 0.05, 0.40, h) * zn, wir, zn > 0.02)
	end
	-- obrona: pierścień wyskakuje w górę i zsuwa się Saturnowi na oczy
	local x = udzial(P.W_NOS, P.NA_OCZY, t)
	local e = max(0, t - P.NA_OCZY)
	local gora = S.cf and S.cf.YVector or Y
	local zjazd = 0.30 - 0.10 * exp(-6 * e) * cos(20 * e)
	local c = (p - Y * (0.24 * r)):Lerp(p + gora * (zjazd * r), gladko(0, 1, x)) + gora * (1.7 * r * 4 * x * (1 - x))
	local N = Y:Lerp(gora, x).Unit
	N = (N + doK * (0.20 + 0.25 * sin(pi * x)) + bok * (0.16 + 0.10 * exp(-5 * e) * sin(18 * e))).Unit
	return self:_guma(c, r * mix(1.36, 1.24, x), nil, 0, N, r * mix(0.3, 0.24, x), r * mix(0.07, 0.12, x), wir, r > 0.05)
end

---------------------------------------------------------------- po obronie: Saturn obok kotka, Neptun i Jowisz krążą mu wokół głowy jak gwiazdki, Mars toczy się do łap
function M:_poObronie(i, t, kam)
	local r0 = PLANETY[i][2]
	local a = wRzedzie(i, PCHA)
	local s = Kot.SCENA
	local ku = PO_OBRONIE[2]
	local praw = (-ku):Cross(Y)
	local zn = 1 - gladko(14.30, 14.62, t)
	local ps = PO_OBRONIE[1] - ku * 16.2 - praw * 1.6 -- tu siada Saturn: za kotkiem, bliżej środka
	ps = V3(ps.X, 0, ps.Z)
	local RS = 2.1
	local od = PCHA + STUK * (i - 1)
	if i == 4 then
		local x = udzial(od, 11.56, t)
		local e = max(0, t - 11.56)
		local p = a:Lerp(ps + Y * RS, x) + Y * (5.5 * 4 * x * (1 - x)) + Y * (0.45 * exp(-5 * e) * abs(sin(10 * e)))
		local r = mix(r0, RS, gladko(0, 0.9, x))
		return p, r * zn, (1 - x) * -TAU * gladko(0, 0.1, x) + 0.16 * sin(4.4 * e) * exp(-0.5 * e) + 0.10
	end
	if i == 1 then
		if not s then return a, r0 end
		local pr = P.MARS_TOCZY - 0.26 -- ląduje i toczy się po trawie
		local r = 0.66
		local noga = s[1] + s[2] * 2.25 + Y * r
		local skad = noga + s[2] * 1.4 - s[3] * 5.4
		local x = udzial(od, pr, t)
		if x < 1 then return a:Lerp(skad, x) + Y * (6 * 4 * x * (1 - x)), mix(r0, r, gladko(0, 0.8, x)), 10.45 * x end
		local q = wyjscie(udzial(pr, P.MARS_TOCZY, t), 1.6)
		local e = max(0, t - P.MARS_TOCZY)
		local p = skad:Lerp(noga, q) + Y * (0.5 * abs(sin(3 * pi * q)) * (1 - q)) - s[3] * (0.45 * exp(-6 * e) * sin(min(pi, 9 * e))) -- puk i odbija się odrobinę
		local w = gladko(P.PRZYTULA - 0.16, P.PRZYTULA, t)
		if w > 0 and self.chwyt then p = p:Lerp(self.chwyt + s[2] * 0.42 + Y * 0.02, w) end
		return p, r * zn, 10.45 + 8.40 * q -- razem trzy pełne obroty: w łapach patrzy prosto
	end
	-- Neptun i Jowisz maleją i krążą
	local x = udzial(od, 11.70, t)
	local e = t - 11.0
	local fi = 4.6 * e + (if i == 2 then 0 else pi)
	local S = self.srodek[4]
	local gl = S and S[1] + Y * (S[2] * 1.75) or ps + Y * 5
	local kr = gl + (praw * cos(fi) + ku * sin(fi)) * 1.75 + Y * (0.18 * sin(2 * fi))
	local gladkie = gladko(0, 1, x)
	return a:Lerp(kr, gladkie) + (Y * 4 + praw * (if i == 2 then 5 else -5)) * (4 * x * (1 - x)), mix(r0, if i == 2 then 0.44 else 0.60, gladkie) * zn, TAU * x
end

function M:_planety(t, kam)
	for i = 1, 4 do self.srodek[i] = false end
	for _, i in { 4, 1, 2, 3 } do
		local p, r, o = nil, nil, 0
		if t < P.PAC and i < 4 or t < P.WSCHOD and i == 4 or t > 14.62 then
			p = nil
		elseif GOL and i == 1 and t >= TNIE and t < 11.34 then
			p = nil -- jeszcze poza kadrem
		elseif GOL and i == 1 and t >= TNIE then -- Mars: z rzędu pędzi pod kotka i wiezie go przed kamerę
			local s = Kot.SCENA
			if s then
				local a, b, h = P.jazda(t)
				p, r = s[1] + s[2] * a + s[3] * b + Y * h, P.MARS_R
			end
		elseif not GOL and t >= PCHA + STUK * (i - 1) then
			p, r, o = self:_poObronie(i, t, kam)
		else
			p, r, o = gdzie(i, t)
		end
		local ku = Y
		local zg = 0
		if p then
			self.srodek[i] = { p, r }
			ku = kam - p
			local pion = math.clamp(ku.Unit.Y, -0.35, 0.42)
			ku = poziom(ku, BZ) + Y * pion
			zg = zgniot(t, i)
			if GOL and t > P.SIADA and i == 4 then zg = -0.30 * exp(-7 * (t - P.SIADA)) * cos(18 * (t - P.SIADA)) end
			if i == 4 and t > P.WZESZEDL - 0.05 and t < 1.7 then zg = -0.05 * exp(-6 * (t - P.WZESZEDL)) * sin(20 * (t - P.WZESZEDL)) end
		end
		self:_poloz(i, p, r or 0, o, ku, zg, mina(i, t))
	end
end

---------------------------------------------------------------- kosmos: bańka nieba rośnie z piłki, a na murawie obraca się tarcza orbit
local NOC_OD, NOC_DO = P.PAC + 0.02, 1.02
local DZIEN_OD, DZIEN_DO = if GOL then 13.92 else 12.86, if GOL then 14.42 else 13.40 -- cały kosmos wraca do piłki (gol) albo do małego Marsa (obrona)
local TARCZA_R = 25
-- o ile obróciła się tarcza (radiany): przy każdym kroku kotka i każdym stuknięciu przeskakuje o ząb, jak zegar
local ZEBY = {}
for _, x in { P.KROKI[1], P.KROKI[2], P.KROKI[3], KON, P.STUKI[1], P.STUKI[2], P.PROSTUJE, P.STUKI[3], P.STUKI[4], P.SKLADA } do table.insert(ZEBY, x) end
local function zebatka(t)
	local a = 0.10 * t
	for _, z in ZEBY do a += TAU / 24 * sprezyscie(udzial(z, z + 0.22, t)) end
	return a - 0.9 * gladko(P.PUSZCZA, P.PUSZCZA + 0.5, t) -- guma strzela: tarcza zakręca w drugą stronę
end
local function podPilka(t) -- punkt na ziemi, który idzie z piłką do bramki
	return START:Lerp(PK * POZIOM, gladko(U1, KON, t))
end
function M:_czesc(k, rozm, cf)
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = rozm
	L.stan(k.m, cf)
end
function M:_kosmos(t)
	local C = podPilka(t)
	local x = udzial(NOC_OD, NOC_DO, t)
	local z = udzial(DZIEN_OD, DZIEN_DO, t)
	local R = 112 * x ^ 2.4 * (1 - z) ^ 2.4
	if R > 0.6 then
		local sr = C + Y * (RP * (1 - x))
		if z > 0 then
			local cel = if GOL then BRAMA * V3(1, 3, 0) else (self.srodek[1] and self.srodek[1][1] or C)
			sr = sr:Lerp(cel, gladko(0, 0.5, z))
		end
		local ciemno = 1 - 0.55 * gladko(P.CISZA2 - 0.22, P.CISZA2, t) * (1 - gladko(P.SKLADA, P.SKLADA + 0.10, t)) - 0.30 * gladko(P.CISZA - 0.06, P.CISZA, t) * (1 - gladko(P.PUSZCZA, P.PUSZCZA + 0.06, t)) -- w obu ciszach gwiazdy przygasają
		local g = (ciemno * 20 + 0.5) // 1 / 20
		if self.kop.g ~= g then
			self.kop.g = g
			self.kop.m.Color = Color3.new(g, g, g)
		end
		self:_czesc(self.kop, self.kop.b * R, CF(sr) * CFrame.lookAlong(ZERO, (PK * POZIOM - START).Unit) * KAT(0, 0.010 * t, 0))
	else
		self:_czesc(self.kop)
	end
	-- tarcza trzyma się boiska: jej środek nie podchodzi do płotu ani za bramkę
	local r = TARCZA_R * wyjscie(udzial(P.PAC + 0.04, 0.95, t), 2.4) * (1 - gladko(DZIEN_OD - 0.1, DZIEN_OD + 0.35, t))
	local q = BRAMA:PointToObjectSpace(C + (if t < KON then (WSCHOD_P - START) * (0.45 * (1 - gladko(U1, KON, t))) else ZERO))
	local zR = 31 - TARCZA_R
	local srodek = BRAMA * V3(math.clamp(q.X, -zR, zR), 0, max(q.Z, TARCZA_R - 5))
	for i, k in self.tarcze do
		if r < 0.5 then
			self:_czesc(k)
		else
			local a = zebatka(t) * (if i == 1 then 1 else -1.7)
			local puls = 1 + (if i == 2 then 0.03 else 0.015) * pchniecie(t)
			self:_czesc(k, V3(k.b.X * r * puls, k.b.Y * 0.05, k.b.Z * r * puls), CF(srodek + Y * (if i == 1 then 0.055 else 0.06)) * KAT(0, a, 0))
		end
	end
end

---------------------------------------------------------------- kostki: orbity, warkocz, fale uderzeń, spadające gwiazdy
local function stoi(p, k) return CFrame.fromMatrix(p, k:Cross(Y).Unit, k) end -- krąg w płaszczyźnie prostopadłej do k
function M:_kostki(t, pb, kam)
	local roj = self.roj
	-- pac: trzy iskierki i krąg na trawie
	local e = t - P.PAC
	if e > 0 and e < 0.5 then Mix.pierscien(roj, 24, CF(START + Y * 0.12), 1 + 4.5 * wyjscie(e / 0.5, 2), V3(1, 0.5, 1) * (0.34 * (1 - gladko(0.25, 1, e / 0.5))), function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 2 else 4 end) end
	-- Saturn wschodzi: murawa rozstępuje się dookoła
	e = t - P.WSCHOD
	if e > 0 and e < 0.9 then
		for j = 1, 26 do
			local a, b = los(j, 71), los(j, 72)
			local fi = TAU * j / 26
			local ee = e - 0.22 * b
			if ee > 0 then
				local v = 5 + 5 * a
				local p = WSCHOD_P + (KIER * cos(fi) + PRAWO * sin(fi)) * (4.6 + 3.4 * wyjscie(min(1, ee / 0.7), 2) * (0.6 + 0.6 * b)) + Y * (0.2 + v * ee - 11 * ee * ee)
				if p.Y > 0.05 then
					roj:grupa(p, KAT(4 * ee * a, fi, 3 * ee * b))
					roj:kostka(p, mix(0.30, 0.62, a) * (1 - gladko(0.45, 0.7, ee)), if j % 4 == 0 then 3 else 7)
				end
			end
		end
	end
	-- naciągnięta guma: iskierki lecą z łap
	if t > 1.3 and t < P.CISZA and self.chwyt then
		for j = 1, 8 do
			local x = (t * 2.4 + j / 8) % 1
			local a = los(j, 81) * TAU
			local p = self.chwyt - KIER * (0.3 + 1.8 * x) + (PRAWO * cos(a) + Y * sin(a)) * (0.3 + 1.0 * x)
			roj:grupa(p)
			roj:kostka(p, 0.20 * sin(pi * x) * gladko(1.3, 1.6, t), if j % 2 == 0 then 1 else 2)
		end
	end
	-- odrzut: kotek leci w smudze
	e = t - P.PUSZCZA
	if e > 0 and e < 0.62 then
		local od = START - KIER * 8.2 + Y * 2.0
		local do_ = START - KIER * (8.2 - 6.2 * wyjscie(udzial(0, 0.30, e), 1.4)) + Y * 2.2
		Mix.wstega(roj, 16, function(x) return do_:Lerp(od, x) end, function(x) return 0.44 * (1 - x) * gladko(0, 0.06, e) * (1 - gladko(0.32, 0.62, e)) end, function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 2 else 4 end)
	end
	e = t - U1
	if e > 0 and e < 0.5 then Mix.pierscien(roj, 24, stoi(START + Y * RP + KIER * (1.5 * e), KIER), 0.9 + 4.2 * wyjscie(e / 0.5, 2), 0.30 * (1 - gladko(0.3, 1, e / 0.5)), function(_, j) return if j % 3 == 0 then 4 else 2 end) end
	-- orbity: piłka przelatuje, a jej łuk zamyka się wokół planety i zostaje
	if t > P.MIJA[1] - 0.14 and t < 5.1 then
		for i, s in STACJE do
			local od = P.MIJA[i] - 0.12
			local x = wyjscie(udzial(od, od + 0.46, t), 1.6)
			local zn = 1 - gladko(4.66 + 0.06 * i, 4.90 + 0.06 * i, t)
			if x > 0 and zn > 0 then
				local n = 24
				local dl = TAU * s.R / n
				for j = 1, n do
					local u = (j - 0.5) / n
					if u < x then
						local fi = (if i == 2 then -1 else 1) * STRONA * (u - 0.06) * TAU
						local p = s.p + (-s.bok * cos(fi) + KIER * (sin(fi))) * s.R + Y * (0.42 * s.R * sin(fi)) -- od strony kamery orbita schodzi pod brodę planety, więc nie zasłania buzi
						local swiezy = 1 - gladko(0, 0.22, x - u) -- czoło linii świeci najgrubiej
						roj:grupa(p, CFrame.lookAlong(ZERO, (KIER * cos(fi) + s.bok * sin(fi))))
						roj:kostka(p, V3(1, 1, 0) * ((0.20 + 0.035 * i) * zn * (1 + 1.1 * swiezy)) + V3(0, 0, dl * 0.80 * zn), if swiezy > 0.3 then 8 elseif i == 2 then 4 else 2)
					end
				end
			end
		end
	end
	if t > U1 and t < KON + 0.2 then -- warkocz za piłką
		local s = gladko(U1 + 0.03, U1 + 0.2, t) * (1 - gladko(KON, KON + 0.2, t)) * (1 - 0.7 * gladko(4.5, 4.8, t))
		Mix.wstega(roj, 20, function(x) return tor(max(U1, min(t, KON) - 0.03 - 0.30 * x)) end, function(x) return s * 0.62 * (1 - x) ^ 0.8 end, function(x, j) return if x < 0.25 then 1 elseif j % 3 == 0 then 4 else 2 end)
	end
	-- fale uderzeń: przy obronie i między planetami, tam gdzie akurat biegnie impuls
	local function fala(s, od, R0, R1, bok, zyc, tony)
		local q = (t - s) / zyc
		if q <= 0 or q >= 1 then return end
		local w = wyjscie(q, 2)
		Mix.pierscien(roj, 26, stoi(od, OS), R0 + (R1 - R0) * w, bok * min(1, q * 12) * (1 - gladko(0.35, 1, q)), function(_, j) return tony[j % #tony + 1] end, { faza = 0.4 * s })
	end
	fala(KON, PK + OS * 0.4, 1.4, 7.0, 0.62, 0.6, { 1, 2, 2, 4 })
	if t < PCHA + 0.8 and t > KON then
		for n, s in P.STUKI do
			local os = PK + OS * (RZAD[3] + PLANETY[3][2])
			fala(s, os, 1.6, ({ 4.4, 6.2, 5.2, 5.8 })[n], ({ 0.36, 0.52, 0.44, 0.5 })[n], 0.42, { 1, 2, 3 })
			fala(s + 4 * STUK, PK + OS * 0.3, 1.2, ({ 3.6, 5.6, 4.6, 5.4 })[n], ({ 0.34, 0.50, 0.42, 0.48 })[n], 0.46, { 1, 4, 5 })
		end
		fala(P.PROSTUJE, PK + OS * 5, 2.4, 6.4, 0.5, 0.45, { 1, 2, 4 })
		if GOL then fala(P.SKLADA, PK + OS * 0.5, 1.6, 9.0, 0.74, 0.55, { 1, 2, 2, 4 }) else fala(P.ODBITA, PK + OS * 0.5, 1.4, 6.0, 0.5, 0.45, { 1, 4, 5 }) end
	end
	-- wielki zamach: światło ściąga się do Saturna
	if t > P.NAPINA and t < P.SKLADA and self.srodek[4] then
		local s = self.srodek[4]
		for j = 1, 24 do
			local z = P.NAPINA + 0.02 + 0.20 * los(j, 91)
			local x = udzial(z, z + 0.32, t)
			if x > 0 and x < 1 then
				local a, b = los(j, 92) * TAU, los(j, 93) * 2 - 1
				local k = V3(cos(a) * sqrt(1 - b * b), b * 0.8, sin(a) * sqrt(1 - b * b))
				local p = s[1] + k * (s[2] * mix(3.6, 1.15, x ^ 1.6))
				roj:grupa(p, CFrame.lookAlong(ZERO, k))
				roj:kostka(p, V3(1, 1, 2.6) * (0.24 * sin(pi * x)), if j % 3 == 0 then 4 else 1)
			end
		end
	end
	if GOL and t > PCHA then
		if t < TE then
			Mix.wstega(roj, 16, function(x) return L.P(M.pilka(max(PCHA, t - 0.16 * x))) end, function(x) return 0.6 * (1 - x) ^ 0.8 end, function(_, j) return if j % 3 == 0 then 4 elseif j % 3 == 1 then 1 else 2 end)
		end
		local q = (t - P.SIADA) / 0.6
		if q > 0 and q < 1 then Mix.pierscien(roj, 28, CF(BRAMA * V3(1.2, 8.2, 0)), 4 + 9 * wyjscie(q, 2), 0.6 * min(1, q * 10) * (1 - gladko(0.4, 1, q)), function(_, j) return if j % 3 == 0 then 1 else 2 end) end
		-- spadające gwiazdy nad bramką
		for n = 1, 6 do
			local od = P.MACHA + 0.02 + 0.34 * (n - 1)
			local x = (t - od) / 0.62
			if x > 0 and x < 1 then
				local a = los(n, 95)
				local s0 = BRAMA * V3(-13 + 26 * ((n * 0.382 + a * 0.2) % 1), 24 + 4 * a, -14)
				local k = (BX * (if n % 2 == 0 then 0.8 else 1) + Y * -0.55).Unit
				for j = 1, 7 do
					local p = s0 + k * (22 * x - 0.85 * j)
					roj:grupa(p, CFrame.lookAlong(ZERO, k))
					roj:kostka(p, V3(1, 1, 1.7) * (0.62 * (1 - j / 8) * sin(pi * min(1, x * 1.05))), if j == 1 then 8 elseif j < 4 then 1 else 2)
				end
			end
		end
	end
	if not GOL and t > P.W_NOS and t < P.W_NOS + 0.5 and self.srodek[4] then
		local s = self.srodek[4]
		Mix.wybuch(roj, 16, s[1], t - P.W_NOS, { zas = 4, zyc = 0.48, bok = 0.36, ton = { 1, 2, 4 }, ziarno = 7 })
	end
	if not GOL and Kot.SCENA then
		local ee = t - P.KLAP
		if ee > 0 and ee < 0.6 then Mix.wybuch(roj, 8, Kot.SCENA[1] + Y * 0.3, ee, { zas = 2.4, zyc = 0.5, bok = 0.30, spad = 4, kier = Y * 1.4, ton = { 7, 7, 1 }, ziarno = 71 }) end
	end
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, pl = {}, ob = {}, srodek = { false, false, false, false }, t = 0 }, M)
	local function czesc(dane, nazwa, staw)
		local m = Mix.czesc(dane, nazwa):Clone()
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, staw = staw }
	end
	for i, p in PLANETY do
		local dane = require(script.Parent["Dane" .. ({ "Marsa", "Neptuna", "Jowisza", "Saturna" })[i]])
		local pl = { stale = {}, miny = {}, wl = false }
		pl.stale[1] = czesc(dane, p[1])
		for _, k in dane.kosci do
			if k[1]:find("Ucho") then table.insert(pl.stale, czesc(dane, k[1], V3(k[3], k[4], k[5]))) elseif k[1] ~= p[1] then pl.miny[k[1]:sub(#p[1] + 1)] = czesc(dane, k[1]) end
		end
		s.pl[i] = pl
	end
	for i = 1, SEG do s.ob[i] = czesc(DaneO, if i % 2 == 0 then "Segment2" else "Segment1") end
	s.obWl = false
	local function kosmos(m)
		m.Name, m.Transparency, m.Parent = "Kosmos", 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.kop = kosmos(Niebo.kopula())
	s.tarcze = { kosmos(Niebo.tarcza(1)), kosmos(Niebo.tarcza(2)) }
	s.roj = Mix.roj(dom, 108, TONY, { obr = CFrame.identity })
	s.lampy = {}
	for i, b in { RGB(255, 214, 140), RGB(120, 220, 255) } do
		local z = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = b, 26, 0, false, z
		s.lampy[i] = { z = z, l = l }
	end
	return s
end
function M:schowaj()
	self.roj:schowaj()
	for i = 1, 4 do self:_poloz(i, nil, 0, 0, Y, 0, "Spi") end
	self:_guma(ZERO, 0, nil, 0, Y, 1, 0.2, 0, false)
	self:_czesc(self.kop)
	for _, k in self.tarcze do self:_czesc(k) end
	for _, l in self.lampy do l.l.Brightness = 0 end
end
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.t = t
	local ch = self.sc.kot.chwyt
	self.chwyt = ch and (if t > 11.3 and t < 14.7 then ch else L.P(ch)) -- przed kamerą kotek liczy się już na boisku
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	L.naBoisku(function()
		self:_planety(t, kam)
		self:_kosmos(t)
		self:_obrecz(t, kam)
		self:_kostki(t, pb, kam)
	end)
	self.roj:skoncz()
	-- dwie lampy: ciepła przy Saturnie, chłodna przy reszcie planet (rzeźby nie świecą same, więc nocą byłyby szare)
	local s, m = self.srodek[4], self.srodek[if t < KON then 2 else 3]
	for i, q in { s or false, m or false } do
		local l = self.lampy[i]
		if q then
			l.z.WorldPosition = q[1] + (kam - q[1]).Unit * (q[2] + 3.5) + Y * 2.5
			l.l.Range, l.l.Brightness = 14 + 2.4 * q[2], (if i == 1 then 1.7 else 1.3) * min(1, q[2])
			if t >= CIECIE and t < TNIE then -- planety prosto na widza: obie lampy stoją przed ich buziami
				l.z.WorldPosition = WK + WD * (if i == 1 then 15 else 2) + Y * (if i == 1 then 9 else 3)
				l.l.Range, l.l.Brightness = 48, 2.6
			end
		else
			l.l.Brightness = 0
		end
	end
end
local SILA = { { P.PAC, 0.2 }, { P.WZESZEDL, 0.3 }, { P.PUSZCZA, 0.3 }, { U1, 0.4 }, { KON, 0.5 }, { P.STUKI[1], 0.2 }, { P.STUKI[2], 0.4 }, { P.PROSTUJE, 0.3 }, { P.STUKI[3], 0.3 }, { P.STUKI[4], 0.36 }, { P.SKLADA, 0.5 }, { P.SIADA, if GOL then 0.34 else 0 } }
function M:sila(t)
	local w = 0
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.05, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
return M
