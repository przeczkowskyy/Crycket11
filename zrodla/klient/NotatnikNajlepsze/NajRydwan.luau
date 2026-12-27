--!strict
-- SOLAR CHARIOT: z książki wytacza się małe koło, zajmuje się ogniem i wschodzi jak słońce. Z tarczy wyskakują dwa konie z płonącymi grzywami i ciągną złoty rydwan z piłką: stają dęba na tle słońca (jak na banerze),
-- po czym cwałują po drodze ze złotych desek prosto na gracza i przeskakują kotkowi nad głową. Po słońcu zostaje samo koło: spada na książkę i w ciszy kręci się na kartce jak moneta, aż się położy. Wybuch.
-- Potem to samo koło obraca się za godłem jak tarcza słońca.
-- Rzeźby z planszy starcia (Ataki/rydwan: DaneKonia, DaneRydwanu, DaneKola). Nogi koni, piłka i deski to zwykłe kostki, płomienie to kostki z puli.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, wyjscie, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.wyjscie, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp, math.floor
local Y = Vector3.yAxis
local DALEKO = CF(0, 4000, 0)

local GORA, WYSKOK, DEBA, CWAL, NAD, SPADA, MONETA, AKT = 0.60, 0.74, 0.96, 1.42, 1.84, 1.94, 2.38, 3.1 -- koło stoi na niebie; konie wyskakują; stoją dęba; ruszają; są nad kotkiem; koło spada; kręci się na kartce; wybuch
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.12, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek: X w prawo, Y w górę strony, Z w powietrze
local NIEBO, RN = V3(6.2, 10.4, -15.0), 4.1 -- środek słońca i promień koła na niebie
local W = 1.12 -- skala zaprzęgu
local KREM, ZLOTO, POMAR, CZERW = E(RGB(255, 240, 190)), E(RGB(255, 206, 66)), E(RGB(255, 142, 32)), E(RGB(236, 78, 28))
local MASC, MASC2, KOPYTO = RGB(255, 214, 128), RGB(255, 186, 92), RGB(160, 44, 52)
local DESKA, DESKA2 = RGB(255, 214, 104), RGB(255, 178, 68)
local CIEMNY, BIALY = RGB(44, 26, 40), RGB(255, 250, 244)

---------------------------------------------------------------- rzeźby: { kość, gdzie stoi } zlane w jedną siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, plik: string, K: { any }, neon: boolean?, jasniej: number?)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("rydwan"):WaitForChild(plik))
		local wg = {}
		for _, d in D.siatki do wg[d.kosc] = d end
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, w in K do
			local d, P: CFrame = wg[w[1]], w[2]
			local T = Cegielki.trojkaty(d)
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
				end
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]]):Lerp(RGB(255, 240, 180), jasniej or 0)
				local Ns = P:VectorToWorldSpace(N)
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = P * p[q], Ns, if neon then E(kol) else kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, { neon = neon })
		BAZA[klucz] = m.Size
		return m
	end
end
local SZYJA = CF(0, 3.0, -1.2) * KAT(rad(-10), 0, 0)
local KON = { { "Tulow", CF(0, 2.8, 0) }, { "Szyja", SZYJA }, { "Glowa", SZYJA * CF(0, 1.6, -1.0) * KAT(rad(6), 0, 0) } }
local RYDWAN = { { "Kosz", CF() }, { "Dyszel", CF(0, 1.4, -1.4) } }
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end

---------------------------------------------------------------- droga zaprzęgu: poziom kopyt w układzie kotka
local PUNKTY = { V3(9.4, 7.4, -18.4), V3(6.2, 7.1, -14.6), V3(1.4, 6.9, -9.4), V3(-0.1, 7.0, -5.8), V3(-1.4, 7.5, -2.2), V3(-4.2, 8.2, 1.4), V3(-9.0, 8.8, 4.2), V3(-15, 9.2, 6.0) }
local SKOK = 4 -- od tego węzła nie ma już drogi: skaczą nad kotkiem
local KROK, TOR, WEZEL = 0.25, { PUNKTY[1] }, { 0 }
local KONIEC = 0
do
	local poprz = PUNKTY[1]
	for i = 1, #PUNKTY - 1 do
		local a, b, c, d = PUNKTY[max(1, i - 1)], PUNKTY[i], PUNKTY[i + 1], PUNKTY[min(#PUNKTY, i + 2)]
		for j = 1, 24 do
			local x = j / 24
			local p = (b * 2 + (c - a) * x + (a * 2 - b * 5 + c * 4 - d) * (x * x) + (b * 3 - a - c * 3 + d) * (x * x * x)) * 0.5
			local dl = (p - poprz).Magnitude
			while KONIEC + dl >= #TOR * KROK do table.insert(TOR, poprz:Lerp(p, (#TOR * KROK - KONIEC) / dl)) end
			poprz = p
			KONIEC += dl
		end
		WEZEL[i + 1] = KONIEC
	end
end
local function uklad(d: number): CFrame -- po d studach drogi: kopyta stoją tu, przód zgodny z drogą
	local x = clamp(d / KROK, 0, #TOR - 1.001) + 1
	local i = floor(x)
	return CFrame.lookAlong(TOR[i]:Lerp(TOR[i + 1], x - i), TOR[min(#TOR, i + 3)] - TOR[max(1, i - 2)], Y)
end
local ZA = 5.6 * W -- tyle za końmi jedzie rydwan
local JAZDA = { { WYSKOK, WEZEL[2] - 1.5 }, { DEBA, WEZEL[3] - 0.2 }, { CWAL - 0.10, WEZEL[3] + 0.3 }, { CWAL, WEZEL[3] + 0.5 }, { NAD, WEZEL[5] + 1.4 }, { 2.22, KONIEC } } -- { sekunda, gdzie są konie }

---------------------------------------------------------------- numery kostek
local NOGI, PILKI, LUNA, DESKI, DESEK = 0, 24, 36, 42, 11 -- kostki gładkie: 1–24 nogi, 25–36 piłka, 37–42 łuna za słońcem, 43–53 droga
local PLASTIKU = 53
local GRZYWY, OGONY, JEZYKI, KRAG, ZAST, TARCZA = 0, 16, 24, 40, 56, 78 -- z puli: 1–16 grzywy, 17–24 ogony, 25–40 płomienie koła, 41–56 krąg i kurz, 57–78 zaprzęg i koło z kostek, dopóki rzeźby się budują, 79–80 jasna tarcza słońca

---------------------------------------------------------------- koło: słońce, potem moneta, na końcu tarcza za godłem
local function kolo(ef: any, cf: CFrame, r: number, ogien: number, q: number)
	if r < 0.05 then
		if ef.najKolo then ef.najKolo[1].CFrame = DALEKO end
		if ef.najZar then ef.najZar.CFrame = DALEKO end
		return
	end
	if ef.najKolo and ef.najZar then
		poloz(ef.najKolo[1], "naj_rydwan_kolo", cf, r)
		poloz(ef.najZar, "naj_rydwan_zar", cf, r)
	else
		for i = 1, 10 do ef:_plytka(ZAST + i, cf * KAT(0, 0, 2 * pi * i / 10) * CF(0, 0.92 * r, 0), V3(0.60 * r, 0.17 * r, 0.26 * r), if i % 2 == 0 then ZLOTO else POMAR) end
		for i = 1, 2 do ef:_plytka(ZAST + 10 + i, cf * KAT(0, 0, pi / 2 * i), V3(1.8 * r, 0.14 * r, 0.16 * r), ZLOTO) end
	end
	if ogien < 0.03 then return end
	for i = 1, 16, if ef.najKolo then 1 else 2 do -- osiem języków, każdy z dwóch kostek; strzelają na zmianę i zostają w tyle za obrotem
		local a, dalej = pi / 4 * ((i - 1) // 2), (i - 1) % 2
		local f = 0.5 + 0.5 * sin(9 * q + 2.4 * ((i - 1) // 2))
		local rr = r * (1.14 + dalej * (0.24 + 0.14 * f))
		ef:_kostka(JEZYKI + i, cf * KAT(0, 0, a - 0.16 * dalej) * CF(0, rr, 0) * KAT(0, 0, 0.5 * f), r * ogien * (if dalej == 0 then 0.36 else 0.24 + 0.08 * f), if dalej == 0 then (if i % 4 == 1 then ZLOTO else POMAR) else CZERW)
	end
end
local SCHODKI = { V3(1, 0.42, 0), V3(0.76, 0.76, 0), V3(0.42, 1, 0) }
local function slonce(ef: any, s: any, q: number, wyb: number)
	local cf: CFrame = s.cf
	-- wytacza się z książki i rośnie; na niebie kręci się coraz szybciej
	local x = q / GORA
	local u = gladko(0.08, 1, x)
	local p = KSIAZKA:Lerp(NIEBO, u) + V3(-1.8, 2.6, 0) * sin(pi * u)
	local r = mix(0.55, RN, gladko(0.15, 1, x)) * gladko(0, 0.10, q) * (1 + 0.10 * exp(-9 * max(0, q - WYSKOK)) * sin(20 * max(0, q - WYSKOK)))
	local obr = -9 * clamp(x, 0, 1) - 2.4 * max(0, q - GORA) - 3 * gladko(GORA, WYSKOK + 0.2, q)
	local K = CF(p) * KAT(rad(-4), rad(-10), 0) * KAT(0, 0, obr)
	local ogien = gladko(0.22, GORA, q)
	if q > SPADA then -- gaśnie, spada łukiem na książkę i kręci się na kartce jak moneta
		local z = gladko(SPADA, MONETA, q)
		local S = kartka(s)
		local r2 = mix(RN, 1.15, z)
		local kladzie = gladko(MONETA + 0.10, AKT - 0.12, q) ^ 1.6
		local wys = rad(88) * (1 - kladzie) + rad(4) -- kąt między kołem a kartką
		local ob = 15 * (q - MONETA) + 9 * max(0, q - MONETA) ^ 2
		local na = S * CF(0, 0, 1.15 * sin(wys) + 0.12 + 0.55 * abs(sin(9.5 * (q - MONETA))) * exp(-9 * max(0, q - MONETA)) * (if q > MONETA then 1 else 0)) * KAT(0, 0, ob) * KAT(wys, 0, 0) * KAT(0, 0, 3 * q)
		local lot = K.Rotation:Lerp(na.Rotation, z) + (NIEBO:Lerp(na.Position, z ^ 1.4) + V3(0, 1.6 * sin(pi * z), 0))
		K, r = lot, r2
		ogien = 1 - gladko(SPADA, SPADA + 0.24, q)
		r *= 1 + 0.10 * gladko(-0.07, 0, wyb)
	end
	kolo(ef, cf * K, r, ogien, q)
	-- jasna tarcza za szprychami i łuna: dwa krążki ułożone schodkami z klocków
	local pg = ef.najP.p + LUNA
	local lu, zga = gladko(0.24, GORA + 0.08, q), 1 - gladko(SPADA, SPADA + 0.30, q)
	if min(lu, zga) > 0.03 then
		local T = cf * CF(p) * KAT(rad(-4), rad(-16), 0)
		for i = 1, 2 do
			ef:_plytka(TARCZA + i, T * CF(0, 0, -0.5 - 0.1 * i) * KAT(0, 0, pi / 4 * i), V3(5.7, 5.7, 0.2) * lu * zga, KREM)
			local b = ({ 12.4, 16.8 })[i] * sprezyscie(lu) * zga * (1 + 0.025 * sin(6 * q - i))
			for j, sc in SCHODKI do ef:_plytka(pg + 3 * (i - 1) + j, T * CF(0, 0, -0.7 - 0.8 * i - 0.1 * j), V3(sc.X * b, sc.Y * b, 0.5), if i == 1 then RGB(214, 82, 66) else RGB(126, 48, 118)) end
		end
	end
end

---------------------------------------------------------------- zaprzęg
local BRYLY = { V3(1, 0.58, 0.58), V3(0.58, 1, 0.58), V3(0.58, 0.58, 1), V3(0.86, 0.86, 0.50), V3(0.86, 0.50, 0.86), V3(0.50, 0.86, 0.86) }
local LATY = { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) }
local function zaprzeg(ef: any, s: any, q: number)
	local cf: CFrame, pg = s.cf, ef.najP.p
	local D = klucze(JAZDA, q, 2)
	local w = W * sprezyscie(udzial(WYSKOK, WYSKOK + 0.24, q))
	local kam: Vector3 = s.kamP or V3(0, 99, 0)
	if q < WYSKOK or D > KONIEC - 0.6 then w = 0 end
	local gotowy = ef.najKon and ef.najRydwan and ef.najKolo
	if w < 0.04 then
		if gotowy then
			for _, m in ef.najKon do m.CFrame = DALEKO end
			ef.najRydwan.CFrame, ef.najKolo[2].CFrame, ef.najKolo[3].CFrame = DALEKO, DALEKO, DALEKO
		end
		return
	end
	local pedzi = gladko(CWAL - 0.06, CWAL + 0.10, q)
	local db = 0.72 * gladko(WYSKOK + 0.06, DEBA + 0.04, q) * (1 - gladko(CWAL - 0.12, CWAL + 0.04, q)) + 0.24 * gladko(CWAL + 0.18, NAD - 0.06, q) * (1 - gladko(NAD, NAD + 0.2, q)) -- dęba, a potem wybicie do skoku nad kotkiem
	local fi = 2 * pi * 2.9 * max(0, q - CWAL + 0.1)
	for nr = 1, 2 do
		local zn = if nr == 1 then -1 else 1
		local U = uklad(D + (if nr == 1 then 0.5 else 0)) * CF(zn * 1.05 * w, 0, 0)
		local f = fi + 1.4 * nr
		local wyb = db * (if nr == 1 then 1 else 0.84) + 0.06 * sin(9 * q + 2 * nr) * (1 - pedzi)
		local H = cf * U * CF(0, 0.34 * w * pedzi * max(0, sin(f + 0.6)), 1.4 * w) * KAT(wyb + 0.10 * pedzi * sin(f + 1.6), 0, 0) * CF(0, 0, -1.4 * w) -- obrót wokół tylnych kopyt
		local bl = gladko(1.5, 4, (H.Position - kam).Magnitude)
		local k = w * bl
		if gotowy then
			poloz(ef.najKon[nr], "naj_rydwan_kon", H, k)
		else
			ef:_plytka(ZAST + 10 + 3 * nr, H * CF(0, 2.8 * k, 0), V3(1.2, 1.5, 3.8) * k, ZLOTO)
			ef:_plytka(ZAST + 11 + 3 * nr, H * CF(0, 3.9 * k, -1.7 * k) * KAT(rad(-24), 0, 0), V3(0.8, 2.2, 1.2) * k, POMAR)
			ef:_plytka(ZAST + 12 + 3 * nr, H * CF(0, 4.8 * k, -2.7 * k), V3(0.8, 0.9, 1.7) * k, ZLOTO)
		end
		-- nogi: udo, goleń i kopyto; w cwale pracują, dęba przednie młócą powietrze
		for i = 1, 4 do
			local bok, przod = if i % 2 == 0 then 1 else -1, i <= 2
			local op = if bok < 0 then 0 else 0.65
			local a1, a2
			if przod then
				local x, bije = f - op, sin(13 * q + pi * i + nr)
				a1 = mix(pedzi * (0.22 + 0.95 * sin(x)), 0.95 + 0.5 * bije, 1 - pedzi)
				a2 = mix(-pedzi * (0.10 + 1.45 * max(0, cos(x))), -1.15 + 0.6 * bije, 1 - pedzi)
			else
				local x = f - op * 0.7 + 2.5
				a1 = mix(pedzi * (-0.10 + 0.88 * sin(x)), -wyb * 0.95 + 0.12 * bok, 1 - pedzi)
				a2 = mix(pedzi * (-0.12 - 0.95 * max(0, cos(x)) + 0.5 * max(0, sin(x))), 0.05, 1 - pedzi)
			end
			local B = H * CF(V3(0.42 * bok, if przod then 2.4 else 2.6, if przod then -1.1 else 1.3) * k) * KAT(a1, 0, 0)
			local G = B * CF(0, -1.05 * k, 0) * KAT(a2, 0, 0)
			local n = pg + NOGI + (nr - 1) * 12 + (i - 1) * 3
			ef:_plytka(n + 1, B * CF(0, -0.45 * k, 0), V3(0.42, 1.35, if przod then 0.58 else 0.82) * k, MASC)
			ef:_plytka(n + 2, G * CF(0, -0.55 * k, 0), V3(0.36, 1.15, 0.42) * k, MASC2)
			ef:_plytka(n + 3, G * CF(0, -1.22 * k, -0.05 * k), V3(0.46, 0.30, 0.60) * k, KOPYTO)
		end
		-- grzywa i ogon z płomieni: żywy ogień, który w pędzie kładzie się do tyłu
		local wiatr = mix(0.45, 1, pedzi)
		for i = 1, 8 do
			local wys = (i - 1) % 4 / 3 -- 0: kark, 1: czubek głowy
			local x = ((i - 1) // 4 + (3 * q + los(i, nr)) % 1) / 2
			local od = V3(0, 3.5 + 1.9 * wys, -0.9 - 1.1 * wys) * k
			local pl = od + V3(0.25 * sin(7 * q + 6 * x + i) * x, 0.9 * x * (1.4 - wiatr) + 0.35 * sin(pi * x), 2.4 * x * wiatr) * k
			ef:_kostka(GRZYWY + (nr - 1) * 8 + i, H * CF(pl) * KAT(3 * x, 2 * x, 0), 1.05 * k * (1 - 0.66 * x) * gladko(-0.05, 0.08, x), if x < 0.24 then ZLOTO elseif x < 0.62 then POMAR else CZERW)
		end
		for i = 1, 4 do
			local x = (i - 1 + (3 * q) % 1) / 4
			ef:_kostka(OGONY + (nr - 1) * 4 + i, H * CF(V3(0.2 * sin(9 * q - 6 * x), 3.4 + 0.4 * sin(pi * x) - 1.4 * x * x * (1.3 - wiatr), 1.9 + 2.1 * x) * k), 0.85 * k * (1 - 0.6 * x) * gladko(-0.02, 0.1, x) * gladko(WYSKOK + 0.36, WYSKOK + 0.5, q), if x < 0.3 then ZLOTO elseif x < 0.65 then POMAR else CZERW)
		end
	end
	-- rydwan i jego koła
	local dr = D - ZA
	if dr < 0.2 then
		if gotowy then ef.najRydwan.CFrame, ef.najKolo[2].CFrame, ef.najKolo[3].CFrame = DALEKO, DALEKO, DALEKO end
		return
	end
	local wr = W * gladko(0.2, 2.6, dr)
	local R = cf * uklad(dr) * CF(0, 0.10 * abs(sin(2 * fi)) * pedzi, 0) * KAT(0.05 * sin(fi) * pedzi, 0, 0)
	wr *= gladko(1.5, 4, (R.Position - kam).Magnitude)
	local RK = 1.35
	if gotowy then
		poloz(ef.najRydwan, "naj_rydwan_kosz", R, wr)
	else
		ef:_plytka(ZAST + 19, R * CF(0, 2.1 * wr, 0.2 * wr), V3(3.2, 1.6, 3.0) * wr, ZLOTO)
		ef:_plytka(ZAST + 20, R * CF(0, 1.6 * wr, -3.2 * wr), V3(0.4, 0.4, 4.0) * wr, POMAR)
	end
	for i = 1, 2 do
		local K = R * CF((if i == 1 then -1.84 else 1.84) * wr, RK * wr, 0) * KAT(0, pi / 2, 0) * KAT(0, 0, dr / (RK * W))
		if gotowy then poloz(ef.najKolo[1 + i], "naj_rydwan_kolo", K, RK * wr) else ef:_plytka(ZAST + 20 + i, K, V3(2.4, 2.4, 0.3) * wr, POMAR) end
	end
	-- piłka jedzie w koszu jak król
	local P, b = R * CF(0, (3.5 + 0.22 * abs(sin(1.5 * fi))) * wr, 0.3 * wr) * KAT(0.3, 0.6, 0.1 * sin(9 * q)), 2.3 * wr
	for i, x in BRYLY do ef:_plytka(pg + PILKI + i, P, x * b, BIALY) end
	for i, k in LATY do ef:_plytka(pg + PILKI + 6 + i, P * CF(k * b * 0.485), (V3(0.34, 0.34, 0.34) - V3(abs(k.X), abs(k.Y), abs(k.Z)) * 0.27) * b, CIEMNY) end
end
local function droga(ef: any, s: any, q: number) -- złote deski układają się tuż przed kopytami, a za rydwanem znikają
	if q < WYSKOK or q > 2.4 then return end
	local D = klucze(JAZDA, q, 2)
	local przod = 3.0 + 2.6 * gladko(CWAL - 0.1, CWAL + 0.1, q)
	local ucieka = 14 * max(0, q - 2.10) -- na końcu cała droga dogania zaprzęg
	for i = 1, DESEK do
		local d = WEZEL[2] - 1.6 + (i - 1) * 1.45
		local a = sprezyscie(clamp((D + przod - d) / 2.4, 0, 1)) * (1 - gladko(d + ZA + 1.2, d + ZA + 4.2, D + ucieka))
		if a < 0.05 or d > WEZEL[SKOK] - 0.6 then continue end
		local U = uklad(d)
		ef:_plytka(ef.najP.p + DESKI + i, s.cf * U * CF(0, -0.18, 0), V3(5.0 * a, 0.34, 1.20 * min(1, a)), if i % 2 == 0 then DESKA else DESKA2)
	end
end
local KRAZY = 0.36 -- tyle rozchodzi się krąg ognia; ogony koni zapalają się po nim, żeby naraz nie leciało za dużo kostek
local function iskry(ef: any, s: any, q: number)
	-- krąg ognia, gdy konie przebijają tarczę słońca
	local x = q - WYSKOK
	if x > 0 and x < KRAZY then
		local u, ile = x / KRAZY, if ef.najKon then 14 else 8
		for i = 1, ile do
			local a = 2 * pi * (i - 0.5) / ile
			local r = 2.2 + 6.4 * wyjscie(u, 3)
			ef:_kostka(KRAG + i, s.cf * CF(NIEBO + V3(r * cos(a), r * sin(a), 1.4)) * KAT(0, 0, a), 1.3 * (1 - u) ^ 0.8 * min(1, 8 * u + 0.3), if i % 3 == 0 then KREM elseif i % 3 == 1 then ZLOTO else POMAR)
		end
		return
	end
	-- iskry spod kopyt
	if q > CWAL and q < NAD + 0.12 and ef.najKon then
		for i = 1, 10 do
			local c = (q + 0.34 * los(i, 1)) / 0.34
			local z, k = c % 1 * 0.34, floor(c)
			local t0 = q - z
			if t0 < CWAL or t0 > NAD - 0.2 then continue end
			local U = uklad(klucze(JAZDA, t0, 2) + (if i % 2 == 0 then 1.2 else -1.2))
			local v = V3((los(k, i) - 0.5) * 7, 3 + 4 * los(k, i + 40), 3 + 4 * los(k, i + 80))
			ef:_kostka(KRAG + i, s.cf * U * CF(V3((los(k, i + 7) - 0.5) * 2.4, 0.1, 0) + v * z - V3(0, 14 * z * z, 0)) * KAT(6 * z + i, 4 * z, 0), (0.30 + 0.30 * los(k, i + 9)) * (1 - z / 0.34), if i % 3 == 0 then KREM elseif i % 3 == 1 then ZLOTO else CZERW)
		end
	end
	-- koło stuka o kartkę
	local z = q - MONETA
	if z > 0 and z < 0.35 then
		for i = 1, 10 do
			local a = 2 * pi * i / 10
			ef:_kostka(KRAG + i, s.cf * kartka(s) * CF(cos(a) * (0.5 + 4.5 * z), sin(a) * (0.5 + 4.5 * z), 0.2 + 3 * z - 9 * z * z), 0.24 * (1 - z / 0.35), if i % 2 == 0 then ZLOTO else KREM)
		end
	end
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.12, 1.2, 10.0, 1.9, 0.3, 5.2, -4.4, 48 }, { 0.34, 2.2, 8.8, 5.8, 1.7, 7.6, -8.4, 56 }, { GORA, 2.8, 7.9, 8.0, 2.8, 8.3, -11.0, 57 }, { DEBA, 2.9, 7.6, 8.4, 2.2, 8.5, -10.4, 54 }, { CWAL, 3.0, 7.6, 8.4, 1.9, 8.5, -10.0, 53 },
	{ CWAL + 0.24, 3.2, 7.7, 9.0, 0.6, 9.3, -8.0, 60 }, { NAD + 0.04, 3.5, 7.8, 9.8, -1.6, 9.4, -5.6, 66 }, { SPADA + 0.24, 3.2, 8.3, 8.4, 1.0, 8.0, -7.4, 58 }, { MONETA + 0.05, 1.6, 9.3, 4.6, 0.1, 5.6, -4.2, 48 }, { AKT, 0.9, 9.7, 2.8, 0, 4.9, -3.8, 42 }, { AKT + 0.6, 1.0, 8.4, 5.0, 0, 8.4, -5.0, 54 },
}

return {
	od = 0.35, akt = AKT,
	noc = { RGB(40, 44, 116), RGB(60, 46, 136) }, odcien = RGB(255, 246, 236),
	kostek = { plastik = PLASTIKU },
	wzory = {
		{ "najKon", { { "naj_rydwan_kon", rzezba("naj_rydwan_kon", "DaneKonia", KON, false, 0.35) } }, 2 },
		{ "najRydwan", { { "naj_rydwan_kosz", rzezba("naj_rydwan_kosz", "DaneRydwanu", RYDWAN, false, 0.2) } }, 0 },
		{ "najKolo", { { "naj_rydwan_kolo", rzezba("naj_rydwan_kolo", "DaneKola", { { "Kolo", CF() } }) } }, 3 },
		{ "najZar", { { "naj_rydwan_zar", rzezba("naj_rydwan_zar", "DaneKola", { { "Zar", CF() } }, true) } }, 0 },
	},
	chwile = {
		{ "AKT", 0.02, "naj_rydwan_wschod" }, { "AKT", WYSKOK, "naj_rydwan_wyskok" }, { "AKT", DEBA + 0.04, "naj_rydwan_rzenie" }, { "AKT", CWAL, "naj_rydwan_cwal" }, { "AKT", NAD, "naj_rydwan_nad" },
		{ "AKT", MONETA, "naj_rydwan_moneta" }, { "WYBUCH", 0, "naj_rydwan_wybuch" },
	},
	kotek = function(_, q: number, wyb: number)
		if wyb >= 0 then return { glowa = { 0, 0 } } end
		local g = gladko(0.10, 0.30, q) * (1 - gladko(-0.40, -0.14, wyb))
		local x, nad = q - WYSKOK, gladko(CWAL + 0.12, NAD - 0.12, q) * (1 - gladko(NAD + 0.12, NAD + 0.40, q))
		return {
			skok = (if x > 0 then 0.55 * sin(pi * min(1, x / 0.30)) else 0) * (1 - nad),
			kuca = 0.62 * nad + 0.16 * gladko(MONETA, MONETA + 0.2, q) * (1 - gladko(-0.3, -0.1, wyb)),
			sklon = -7 * g * (1 - nad) * (1 - gladko(SPADA, MONETA, q)) + 13 * nad,
			strach = max(0.55 * gladko(WYSKOK, WYSKOK + 0.06, q) * (1 - gladko(1.0, 1.2, q)), nad),
			radosc = 0.6 * gladko(1.05, 1.2, q) * (1 - gladko(CWAL, CWAL + 0.15, q)),
			glowa = {
				klucze({ { 0.1, 0 }, { GORA, 34 }, { CWAL, 30 }, { NAD - 0.1, 6 }, { NAD + 0.16, 34 }, { MONETA - 0.1, 30 }, { MONETA + 0.12, 4 }, { AKT, 0 } }, q, 2) * g,
				klucze({ { 0.1, 0 }, { GORA, -20 }, { DEBA, -4 }, { CWAL, 4 }, { NAD - 0.1, 16 }, { NAD + 0.2, 62 }, { SPADA + 0.2, -22 }, { MONETA, 0 }, { AKT, 0 } }, q, 2) * g,
			},
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local tr = 0
		for _, u in { { WYSKOK, 0.16 }, { MONETA, 0.05 } } do
			local x = q - u[1]
			if x > 0 then tr += u[2] * exp(-6 * x) * min(1, 24 * x) end
		end
		tr += 0.12 * gladko(CWAL + 0.1, NAD, q) * (1 - gladko(NAD + 0.05, NAD + 0.35, q)) -- ziemia drży od kopyt
		return { V3(k[2], k[3], k[4]), V3(k[5] + tr * sin(57 * q), k[6] + tr * cos(49 * q), k[7]), k[8] - 10 * tr, gladko(0, 0.30, q) * (1 - gladko(0.02, 0.42, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		if wyb < 0 then
			slonce(ef, s, q, wyb)
			droga(ef, s, q)
			zaprzeg(ef, s, q)
			iskry(ef, s, q)
			return
		end
		for _, m in ef.najKon or {} do m.CFrame = DALEKO end
		if ef.najRydwan then ef.najRydwan.CFrame = DALEKO end
		for i = 2, 3 do if ef.najKolo then ef.najKolo[i].CFrame = DALEKO end end
		if not (ef.najKolo and ef.najZar) then return end
		-- koło staje za godłem i obraca się do końca
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		local gr: Vector3 = o.srG
		local ku = ((s.kamP or gr + s.cf.ZVector * 9) - gr).Unit
		local gx = Y:Cross(ku).Unit
		local u = sprezyscie(udzial(0.10, 0.75, wyb))
		local fin = o.fin or -1
		local b = if o.g > 0.25 and o.gb > 0.3 then o.gb else mix(3, 11, u)
		local od = (s.cf * KSIAZKA):Lerp(gr, min(1, wyjscie(clamp(wyb / 0.55, 0, 1), 3)))
		local K = CFrame.fromMatrix(od, gx, ku:Cross(gx), ku) * CF(0, 0, -0.10 * b) * KAT(0, 0, -1.8 * wyjscie(min(1, wyb / 1.4), 2) - 0.4 * wyb - (if fin > 0 then 1.2 * wyjscie(min(1, fin / 1.2), 2) else 0)) -- powoli: osiem szprych w szybkim obrocie migotałoby na pół ekranu
		local r = 0.74 * b * u * ga
		if r < 0.05 then
			ef.najKolo[1].CFrame, ef.najZar.CFrame = DALEKO, DALEKO
			return
		end
		poloz(ef.najKolo[1], "naj_rydwan_kolo", K, r)
		poloz(ef.najZar, "naj_rydwan_zar", K, r)
	end,
}
