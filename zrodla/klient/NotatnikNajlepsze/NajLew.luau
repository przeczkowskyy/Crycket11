--!strict
-- SUPERNOVA LION: niebo gaśnie, ze stron strzelają gwiazdy, coraz szybciej, i układają się nad książką w gwiazdozbiór: głowę lwa. Gwiazdozbiór otwiera oczy, wychodzi z niego prawdziwy lew,
-- a jego ryk rozwiewa grzywę z promieni. Potem wszystko (lew, gwiazdy, niebo) zapada się w jeden biały punkt. Cisza. I supernowa, której promienie zostają grzywą godła do końca sceny.
-- Rzeźby z planszy starcia (Ataki/lew): twarz z kołnierzem i szczęka z DaneLwa, grzywa z DaneGwiazdy zlana w dwa wieńce po dwanaście promieni (złoty gra dwa razy: drugi raz większy i pomarańczowy).
-- Ten sam moduł gra w notes5 (klasa 6) i w notes6 (klasa 5), dlatego po wybuchu liczy się wszystko od godła (o.g, o.gb), a nie od sekund.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp
local DALEKO = CF(0, 4000, 0)

local BUDZI, WYCHODZI, RYK, ZAPADA, PUNKT, AKT = 1.10, 1.20, 1.62, 2.16, 2.56, 3.1 -- gwiazdozbiór otwiera oczy; lew wychodzi; ryk; wszystko się zapada; został punkt; wybuch
local KSIAZKA, NORM = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54)))
local SRODEK = V3(0, 7.0, -4.5) -- tu zapada się wszystko i stąd wychodzi supernowa
local NOC = { RGB(34, 22, 88), RGB(46, 30, 112) }
local BIEL, ZLOTO, ZAR, MALINA, NITKA = E(RGB(255, 250, 226)), E(RGB(255, 208, 84)), E(RGB(255, 132, 36)), E(RGB(250, 84, 150)), E(RGB(142, 176, 255))

---------------------------------------------------------------- rzeźby: lista { kość, ustawienie } zlana w jedną siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, plik: string, K: { any }, neon: boolean)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("lew"):WaitForChild(plik))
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
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]])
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
local function wieniec(nazwy: { string }, r: number, z: number, przes: number, pochyl: number): { any } -- dwanaście promieni jak godziny na zegarze (tak samo jak w starciu)
	local w = {}
	for i = 1, 12 do
		local fi, b = pi / 2 - (i - 1 + przes) / 12 * 2 * pi, rad(pochyl)
		local cy, cz = V3(cos(fi) * cos(b), sin(fi) * cos(b), sin(b)), V3(-cos(fi) * sin(b), -sin(fi) * sin(b), cos(b))
		w[i] = { nazwy[(i - 1) % #nazwy + 1], CFrame.fromMatrix(V3(cos(fi) * r, sin(fi) * r, z), cy:Cross(cz), cy, cz) }
	end
	return w
end

---------------------------------------------------------------- gwiazdozbiór: głowa lwa (x, y; promień 1), gwiazdy w kolejności, w jakiej przylatują, i nitki między nimi
local GWIAZDY = {
	{ -0.52, 0.60 }, { -0.68, 0.90 }, { -0.86, 0.52 }, { -1.02, 0.04 }, { -0.84, -0.50 }, { -0.44, -0.86 }, { 0, -1.02 }, { 0.44, -0.86 }, { 0.84, -0.50 }, { 1.02, 0.04 }, { 0.86, 0.52 }, { 0.68, 0.90 }, { 0.52, 0.60 }, { 0, 0.74 },
	{ 0, -0.12 }, { 0, -0.44 }, { -0.32, -0.30 }, { 0.32, -0.30 }, { -0.36, 0.22 }, { 0.36, 0.22 }, -- nos, pyszczek, oczy
}
local NITKI = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 9 }, { 9, 10 }, { 10, 11 }, { 11, 12 }, { 12, 13 }, { 13, 14 }, { 14, 1 }, { 15, 16 }, { 16, 17 }, { 16, 18 } }
local ILE, LOT = #GWIAZDY, 0.28 -- gwiazd; tyle leci każda
local function start(i: number): number return 0.14 + 0.62 * (1 - (1 - (i - 1) / (ILE - 1)) ^ 1.7) end -- coraz gęściej
local OKO = V3(4.4, 9.4, 6.4) -- stamtąd patrzy kamera
local NIEBO = CFrame.lookAt(V3(-0.4, 9.4, -11.5), V3(OKO.X, 8.4, OKO.Z)) -- płaszczyzna gwiazdozbioru, −Z do widza
local PROMIEN = 5.2
local function gwiazda(i: number, q: number): Vector3 -- gdy wychodzi lew, gwiazdy zbiegają się na końce jego grzywy
	local r = PROMIEN * mix(1, 0.72, gladko(WYCHODZI - 0.04, WYCHODZI + 0.12, q))
	return NIEBO * V3(-GWIAZDY[i][1] * r, GWIAZDY[i][2] * r, 0)
end

---------------------------------------------------------------- lew: { sekunda, x, y, z, skala, szczęka, przechył, pochylenie }
local RUCH = {
	{ WYCHODZI, -0.4, 9.2, -12.0, 0.70, 0, 0, 0 }, { WYCHODZI + 0.12, -0.4, 9.2, -10.6, 1.72, 6, 0, -4 }, { WYCHODZI + 0.20, -0.4, 9.2, -10.2, 1.60, 4, 0, -4 }, { RYK - 0.10, -0.3, 8.8, -9.4, 1.58, 2, 0, -14 }, -- wyskakuje i nabiera powietrza
	{ RYK + 0.06, -0.3, 9.1, -8.0, 1.80, 42, 0, 10 }, { ZAPADA - 0.10, -0.3, 9.0, -7.8, 1.84, 36, 0, 8 }, { ZAPADA + 0.10, -0.2, 8.7, -7.0, 1.46, 14, 40, 0 },
	{ PUNKT - 0.08, 0, 7.3, -4.9, 0.30, 0, 300, 0 }, { PUNKT, 0, 7.0, -4.5, 0.02, 0, 380, 0 },
}

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.30, 2.2, 10.2, 2.8, 0, 5.4, -4.2, 50 }, { 0.72, 4.3, 9.6, 6.3, -0.2, 7.2, -6.0, 60 },
	{ RYK, 4.4, 9.4, 6.4, -0.2, 7.1, -6.0, 60 }, { ZAPADA, 4.1, 9.2, 6.0, -0.2, 7.1, -6.0, 57 }, { PUNKT, 3.6, 9.1, 5.2, 0, 6.4, -4.6, 52 }, { AKT, 2.9, 9.0, 4.0, 0, 6.1, -4.3, 45 }, { AKT + 0.6, 2.4, 9.4, 5.0, 0, 6.4, -4.2, 50 },
}

local function schowaj(ef: any, od: number?) -- od = 2: wieńce zostają
	for _, k in { "najLTwarz", "najLSzczeka" } do if ef[k] then ef[k].CFrame = DALEKO end end
	if od == 2 then return end
	for _, m in ef.najLZloty or {} do m.CFrame = DALEKO end
	if ef.najLMalina then ef.najLMalina.CFrame = DALEKO end
end
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end
local function grzywa(ef: any, H: CFrame, S: number, k: { number }, obr: number) -- trzy wieńce za twarzą H; k: rozmiar każdego, obr: obrót
	if not (ef.najLZloty and ef.najLMalina) then return end
	local a, b, c = ef.najLZloty[1], ef.najLZloty[2], ef.najLMalina
	if k[1] > 0.03 then poloz(a, "naj_lew_zloty", H * CF(0, 0, 0.16 * S) * KAT(0, 0, obr), S * k[1]) else a.CFrame = DALEKO end
	if k[2] > 0.03 then poloz(b, "naj_lew_zloty", H * CF(0, 0, 0.36 * S) * KAT(0, 0, rad(15) - 0.7 * obr), V3(1.22, 1.22, 1) * (S * k[2])) else b.CFrame = DALEKO end
	if k[3] > 0.03 then poloz(c, "naj_lew_malina", H * CF(0, 0, 0.56 * S) * KAT(0, 0, 0.5 * obr), S * k[3]) else c.CFrame = DALEKO end
	Cegielki.barwa(b, RGB(255, 150, 76))
end

---------------------------------------------------------------- przed wybuchem
local function niebo(ef: any, s: any, q: number) -- gwiazdy ze stron, nitki, a na końcu smugi lecące do punktu
	local cf: CFrame, sr = s.cf, (s.gdzie or KSIAZKA) + NORM * 0.3
	local wchlania = udzial(ZAPADA - 0.02, PUNKT, q)
	local budzi = exp(-9 * abs(q - BUDZI)) -- gwiazdozbiór zapala się raz
	local znika = 1 - gladko(WYCHODZI + 0.10, WYCHODZI + 0.24, q) -- potem jego miejsce zajmuje lew
	for i = 1, ILE do
		local x = (q - start(i)) / LOT
		if x <= 0 or znika <= 0 then continue end
		local cel = gwiazda(i, q)
		local u = 1 - (1 - min(1, x)) ^ 2.2
		local function tor(z: number): Vector3 return sr:Lerp(cel, z) + V3((los(i, 1) - 0.5) * 5, 2.2, 1.0) * sin(pi * z) end
		local oczy = i >= 19
		local b = (if oczy then 0.62 else 0.40 + 0.16 * los(i, 2)) * (1 + 0.9 * exp(-7 * max(0, x - 1)) * (if x > 1 then 1 else 0) + (if oczy then 1.1 else 0.5) * budzi)
		ef:_kostka(i, cf * CF(tor(u)) * NIEBO.Rotation * KAT(0, 0, rad(45) + 6 * (1 - u)), b * min(1, 5 * x) * znika, if oczy and q > BUDZI then ZLOTO else BIEL)
		if x < 1.25 then ef:_kostka(ILE + i, cf * CF(tor(max(0, u - 0.10 - 0.10 * (1 - u)))) * KAT(4 * x, 3 * x, 0), 0.26 * min(1, 5 * x) * max(0, 1.25 - x), ZLOTO) end -- ogonek
	end
	for i, w in NITKI do
		local x = (q - max(start(w[1]), start(w[2])) - LOT) / 0.10
		if x <= 0 or znika <= 0 then continue end
		local a, b = gwiazda(w[1], q), gwiazda(w[2], q)
		local kon = a:Lerp(b, min(1, x))
		local d = (kon - a).Magnitude
		if d < 0.05 then continue end
		local gr = (0.10 + 0.14 * budzi) * znika
		ef:_plytka(2 * ILE + i, cf * CFrame.lookAt((a + kon) / 2, kon), V3(gr, gr, max(0.05, d - 0.45)), NITKA)
	end
	-- wszystko spada do punktu: smugi z całego nieba
	if wchlania > 0 and wchlania < 1 then
		for i = 1, 34 do
			local od = 0.45 * los(i, 11)
			local x = clamp((wchlania - od) / 0.55, 0, 1)
			if x <= 0 or x >= 1 then continue end
			local a, r = 2.4 * i, 4 + 6 * los(i, 12)
			local p0 = SRODEK + NIEBO:VectorToWorldSpace(V3(cos(a) * r * 1.35, sin(a) * r * 0.8 + 1.5, 3 - 7 * los(i, 13)))
			local wir = 1.6 * x * x
			local d = p0 - SRODEK
			d = CFrame.fromAxisAngle(NIEBO.ZVector, wir):VectorToWorldSpace(d)
			local p = SRODEK + d * (1 - x ^ 2.2)
			ef:_plytka(ILE + i, cf * CFrame.lookAt(p, SRODEK), V3(0.20, 0.20, (0.4 + 3.6 * x * (1 - x) * 2)) * min(1, 6 * x, 5 * (1 - x)), if i % 3 == 0 then MALINA elseif i % 3 == 1 then ZLOTO else BIEL)
		end
	end
	-- jeden punkt: rośnie od tego, co wpadło, kurczy się i czeka
	if q > ZAPADA + 0.10 then
		local w = mix(0, 0.9, gladko(ZAPADA + 0.10, PUNKT - 0.02, q)) * mix(1, 0.30, gladko(PUNKT, PUNKT + 0.14, q)) + 0.16 * exp(-12 * abs(q - PUNKT - 0.30))
		w *= 1 - 0.7 * gladko(AKT - 0.08, AKT, q)
		ef:_kostka(81, cf * CF(SRODEK) * NIEBO.Rotation * KAT(0, 0, 2 * q), w, BIEL)
	end
end

local function lew(ef: any, s: any, q: number)
	local cf: CFrame = s.cf
	local w = {}
	for i = 2, 8 do w[i] = klucze(RUCH, q, i) end
	local ryk = gladko(RYK - 0.04, RYK + 0.06, q) * (1 - gladko(ZAPADA - 0.12, ZAPADA, q))
	local S = max(0.02, w[5]) * gladko(WYCHODZI, WYCHODZI + 0.10, q)
	local p = V3(w[2], w[3], w[4]) + V3(sin(63 * q), cos(55 * q), 0) * (0.06 * ryk)
	local H = cf * CFrame.lookAt(p, V3(OKO.X, 8.2, OKO.Z)) * KAT(rad(w[8]), 0, rad(w[7]) + rad(3) * sin(6 * q) * (1 - ryk))
	local gotowy = ef.najLTwarz and ef.najLSzczeka and ef.najLZloty and ef.najLMalina
	if gotowy then
		poloz(ef.najLTwarz, "naj_lew_twarz", H, S)
		poloz(ef.najLSzczeka, "naj_lew_szczeka", H * CF(0, -0.6 * S, 0.2 * S) * KAT(rad(-w[6]), 0, 0), S)
		local fala = 0.05 * sin(38 * q) * ryk
		grzywa(ef, H, S, {
			sprezyscie(udzial(WYCHODZI + 0.12, WYCHODZI + 0.42, q)) * (1 + 0.12 * ryk + fala),
			sprezyscie(udzial(WYCHODZI + 0.20, WYCHODZI + 0.50, q)) * (0.92 + 0.22 * ryk - fala),
			sprezyscie(udzial(RYK - 0.06, RYK + 0.22, q)) * (1 + 0.06 * sin(9 * q) + fala),
		}, 0.10 * sin(3 * q) + 5.0 * gladko(ZAPADA - 0.1, PUNKT, q) ^ 2)
	else -- rzeźby jeszcze się budują: ta sama głowa z klocków
		ef:_plytka(1, H, V3(2.4, 2.6, 1.6) * S, ZLOTO)
		ef:_plytka(2, H * CF(0, -0.7 * S, -1.0 * S), V3(1.2, 0.9, 0.7) * S, BIEL)
		ef:_plytka(3, H * CF(0, -0.35 * S, -1.35 * S), V3(0.5, 0.3, 0.2) * S, MALINA)
		for i = 1, 12 do ef:_plytka(3 + i, H * KAT(0, 0, i * pi / 6) * CF(0, 1.9 * S, 0.3 * S), V3(0.7, 1.7, 0.3) * S, if i % 2 == 0 then ZAR else MALINA) end
	end
	-- ryk: kostki z grzywy lecą na widza, dwa kręgi
	for i = 1, 24 do
		local d = q - RYK - 0.012 * i
		if d <= 0 or d > 0.52 then continue end
		local a, x = 2.4 * i, d / 0.52
		local r = (1.6 + (6.5 + 5 * los(i, 21)) * x) * S * 0.62
		ef:_kostka(40 + i, H * CF(cos(a) * r, sin(a) * r, -(0.4 + 5.5 * los(i, 22) * x) * S) * KAT(7 * x + i, 5 * x, 0), (0.34 + 0.24 * los(i, 23)) * S * (1 - x) ^ 0.8 * min(1, 10 * x), if i % 3 == 0 then MALINA elseif i % 3 == 1 then ZLOTO else ZAR)
	end
end

return {
	od = 0.35, akt = AKT,
	noc = NOC, odcien = RGB(255, 232, 220),
	kostek = { neon = 14, plastik = 6 },
	wzory = {
		{ "najLTwarz", { { "naj_lew_twarz", rzezba("naj_lew_twarz", "DaneLwa", { { "Glowa", CF(0, 0, 0) }, { "Oczy", CF(0, 0, 0) }, { "Kolnierz", CF(0, 0, 0) } }, false) } }, 0 },
		{ "najLSzczeka", { { "naj_lew_szczeka", rzezba("naj_lew_szczeka", "DaneLwa", { { "Zuchwa", CF(0, 0, 0) } }, false) } }, 0 },
		{ "najLZloty", { { "naj_lew_zloty", rzezba("naj_lew_zloty", "DaneGwiazdy", wieniec({ "Zloty1", "Zloty2" }, 0.82, 0, 0, 0), false) } }, 2 },
		{ "najLMalina", { { "naj_lew_malina", rzezba("naj_lew_malina", "DaneGwiazdy", wieniec({ "Malina1", "Malina2" }, 0.88, 0, 0.22, 9), true) } }, 0 },
	},
	chwile = {
		{ "AKT", 0, "naj_lew_niebo" }, { "AKT", start(1) + LOT, "naj_lew_gwiazda", 1 }, { "AKT", start(4) + LOT, "naj_lew_gwiazda", 2 }, { "AKT", start(7) + LOT, "naj_lew_gwiazda", 3 }, { "AKT", start(10) + LOT, "naj_lew_gwiazda", 4 },
		{ "AKT", start(13) + LOT, "naj_lew_gwiazda", 5 }, { "AKT", start(16) + LOT, "naj_lew_gwiazda", 6 }, { "AKT", start(19) + LOT, "naj_lew_gwiazda", 7 }, { "AKT", BUDZI, "naj_lew_oczy" }, { "AKT", RYK, "naj_lew_ryk" },
		{ "AKT", ZAPADA, "naj_lew_zapada" }, { "AKT", PUNKT, "naj_lew_punkt" }, { "WYBUCH", 0, "naj_lew_supernowa" }, { "GODLO", 0.02, "naj_lew_grzywa" },
	},
	kotek = function(_, q: number, wyb: number)
		local g = gladko(0.12, 0.34, q) * (1 - gladko(-0.42, -0.15, wyb))
		local ryk = gladko(RYK - 0.04, RYK + 0.08, q) * (1 - gladko(ZAPADA - 0.05, ZAPADA + 0.18, q))
		local wciaga = gladko(ZAPADA, ZAPADA + 0.25, q) * (1 - gladko(PUNKT + 0.05, PUNKT + 0.30, q))
		return {
			sklon = 4 * gladko(0, 0.2, q) * (1 - gladko(0.2, 0.4, q)) - 4 * gladko(WYCHODZI, RYK, q) * (1 - gladko(RYK, ZAPADA, q)) - 8 * ryk + 9 * wciaga,
			kuca = 0.12 * gladko(BUDZI, WYCHODZI + 0.2, q) * (1 - gladko(RYK, RYK + 0.1, q)) + 0.40 * ryk,
			skok = 0.35 * sin(pi * udzial(RYK - 0.02, RYK + 0.20, q)),
			strach = max(0.45 * gladko(WYCHODZI, WYCHODZI + 0.2, q) * (1 - gladko(ZAPADA, PUNKT, q)), ryk),
			glowa = {
				g * klucze({ { 0.2, 26 }, { 0.8, 42 }, { RYK, 38 }, { ZAPADA, 34 }, { PUNKT, 14 }, { AKT, 12 } }, q, 2) + 3 * ryk * sin(51 * q),
				g * klucze({ { 0.2, 8 }, { 0.42, 20 }, { 0.62, -4 }, { 0.80, -20 }, { 1.0, 0 }, { PUNKT, 0 }, { PUNKT + 0.2, 9 }, { AKT, 9 } }, q, 2) + 4 * ryk * sin(43 * q),
			},
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local x = q - RYK
		local trz = if x > 0 then 0.13 * exp(-3.5 * x) * min(1, 20 * x) else 0
		return { V3(k[2], k[3], k[4]), V3(k[5] + trz * sin(57 * q), k[6] + trz * cos(49 * q), k[7]), k[8] - 20 * trz, gladko(0, 0.40, q) * (1 - gladko(0.02, 0.42, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		local ga = if o.zam > 0 then 1 - gladko(0, 0.28, o.zam) else 1
		-- gwiazdy na nocnej ścianie: zapalają się na początku i stoją do końca
		for i = 1, 14 do
			local w = sprezyscie(udzial(0.10 + 0.03 * i, 0.30 + 0.03 * i, q)) * ga
			ef:_plytka(ef.najP.n + i, s.cf * CF(-17 + 34 * ((i * 0.618) % 1), 5.5 + 14 * los(i, 32), -21.6 + 0.004 * (i - 7) ^ 2), V3(1, 1, 0.4) * ((0.20 + 0.26 * los(i, 33)) * w), if i % 4 == 0 then ZLOTO else NITKA)
		end
		for i = 1, 6 do -- sześć klocków dokłada nocną ścianę z lewej (dwie kolumny po trzy), bo kamera patrzy z boku, a szeroki telefon widzi dalej
			local u = (1 - (1 - clamp((q - 0.25 - 0.03 * i) / 0.34, 0, 1)) ^ 3) * ga
			ef:_plytka(ef.najP.p + i, s.cf * CF(if i > 3 then -50.3 else -41.0, ((i - 1) % 3 + 0.42) * 12, if i > 3 then 1.3 else -10.0) * KAT(0, rad(if i > 3 then 62 else 39), 0), V3(15 * u, 12 * u, 1.5), NOC[i % 2 + 1])
		end
		if o.zam > 0.3 then schowaj(ef) return end
		if wyb >= 0 then -- supernowa: wieńce promieni strzelają z punktu, a potem siadają za godłem jak grzywa
			schowaj(ef, 2)
			if not s.kamP then schowaj(ef) return end
			local x = min(1, wyb / 0.40)
			local wys = 3.3 * (1 - (1 - x) ^ 3)
			local siada = gladko(-0.10, 0.30, o.g or -1)
			local P0 = s.cf * SRODEK
			local srG: Vector3, gb = o.srG or P0, o.gb or 0
			local p = P0:Lerp(srG, siada)
			local S = mix(wys, 0.34 * gb, siada) * ga
			local d = ((s.kamP - p) * V3(1, 0.62, 1)).Unit
			local fin = max(0, o.fin or 0)
			local bum = if fin > 0 then exp(-4 * fin) * sin(10 * fin) else 0
			grzywa(ef, CFrame.lookAlong(p - d * (0.10 * gb), d), S, { 1 + 0.25 * bum, 1 + 0.4 * bum, 1 + 0.6 * bum }, 0.35 * wyb + 2.2 * (1 - exp(-3 * wyb)) + 1.5 * (1 - exp(-3 * fin)))
			return
		end
		niebo(ef, s, q)
		if q > WYCHODZI and q < PUNKT then lew(ef, s, q) else schowaj(ef) end
	end,
}
