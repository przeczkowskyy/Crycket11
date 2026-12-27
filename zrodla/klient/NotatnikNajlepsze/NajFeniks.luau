--!strict
-- PHOENIX FLARE: strony żarzą się od brzegów i zwijają w kupkę popiołu, w której tętni jajko. Kotek nachyla się, popiół łaskocze go w nos i… APSIK! Popiół odlatuje, a z jajka wystrzeliwuje feniks.
-- Rozkłada ogromne skrzydła, wzbija się i pikuje prosto w strony. W ciszy opada jedno żarzące się pióro; gdy dotknie kartki, wszystko wybucha, a godło dostaje skrzydła feniksa i ma je do końca sceny.
-- Ptak to rzeźba z planszy starcia (Ataki/feniks/DaneFeniksa) zlana w pięć siatek: tułów z łapami, szyja z głową, skrzydło przy barku, koniec skrzydła (świeci), ogon. Lewe skrzydło to prawe obrócone o pół obrotu.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs
local DALEKO, Y = CF(0, 4000, 0), Vector3.yAxis

local KICHA, ROZWIJA, WZBIJA, NUR, WPADA, AKT = 0.98, 1.40, 1.90, 2.16, 2.44, 3.1 -- apsik; skrzydła otwarte; machnięcie w górę; składa się do nurkowania; wpada w strony; pióro dotyka kartki
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.16, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek tam, gdzie kotek trzyma je teraz: X w prawo, Y w górę strony, Z w powietrze
local OGIEN = { E(RGB(255, 244, 178)), E(RGB(255, 204, 70)), E(RGB(255, 146, 24)), E(RGB(244, 84, 20)), E(RGB(190, 30, 38)) } -- od najgorętszego
local POPIOL = { RGB(74, 62, 78), RGB(112, 100, 112), RGB(46, 38, 52) }
local PARA = E(RGB(214, 208, 236))
local function ogien(x: number): Color3 return OGIEN[math.clamp(1 + math.floor(x * 5), 1, 5)] end -- 0 świeży, 1 gaśnie

---------------------------------------------------------------- rzeźby: kości ustawione w pozie i zlane w jedną siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, K: { [string]: CFrame }, neon: boolean)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("feniks"):WaitForChild("DaneFeniksa"))
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, d in D.siatki do
			local P = K[d.kosc]
			if not P then continue end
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
local GL = CF(0, 0.85, -0.45) * KAT(rad(-16), 0, 0) -- głowa na szyi
local GLOWA = { Szyja = CF(0, 0, 0), Glowa = GL, Zuchwa = GL * CF(0, 0, -0.55) * KAT(rad(-40), 0, 0), Czub = GL * CF(0, 0.5, -0.05) * KAT(rad(14), 0, 0), CzubKon = GL * CF(0, 0.5, -0.05) * KAT(rad(14), 0, 0) }
local TULOW = {
	Tulow = CF(0, 0, 0), UdoP = CF(0.25, -0.3, 0.1) * KAT(rad(-20), 0, 0), UdoL = CF(-0.25, -0.3, 0.1) * KAT(rad(-20), 0, 0),
	SzponP = CF(0.25, -0.3, 0.1) * KAT(rad(-20), 0, 0) * CF(0, -0.5, 0), SzponL = CF(-0.25, -0.3, 0.1) * KAT(rad(-20), 0, 0) * CF(0, -0.5, 0),
}
local OGON: { [string]: CFrame } = {}
for i, x in { -0.24, -0.12, 0, 0.12, 0.24 } do OGON["Ogon" .. i] = CF(x, 0.10 - 0.05 * abs(i - 3) - 0.05, 0) * KAT(0, rad((i - 3) * -19), 0) end

---------------------------------------------------------------- lot: { sekunda, x, y, z, pochylenie (90: dziobem w niebo, −90: w dół), skala, szyja, skrzydła w górę ×2 (bark, koniec), do przodu ×2, ogon w bok, ogon w górę }
local RUCH = {
	{ KICHA + 0.02, 0, 4.3, -3.7, 84, 0.20, -6, -62, -74, -20, -10, 0.25, 0 },
	{ 1.16, -0.2, 7.0, -5.0, 86, 1.05, 8, -58, -66, -24, -12, 0.30, 0 },
	{ ROZWIJA - 0.10, -0.5, 8.6, -7.8, 78, 1.85, 14, -52, -50, -10, 0, 0.40, 4 }, -- zwinięty: zamach
	{ ROZWIJA + 0.07, -0.5, 8.0, -8.6, 70, 2.42, -56, 20, 12, 26, 14, 1.25, -8 }, -- skrzydła strzelają na boki, krzyk
	{ ROZWIJA + 0.26, -0.5, 7.8, -8.4, 72, 2.38, -52, 2, -6, 20, 10, 1.05, 0 },
	{ WZBIJA - 0.12, -0.4, 7.9, -8.0, 72, 2.42, -48, 34, 22, 14, 8, 1.0, 2 }, -- unosi skrzydła
	{ WZBIJA + 0.08, -0.2, 10.0, -7.4, 80, 2.38, -20, -34, -40, 4, 0, 0.7, 6 }, -- machnięcie
	{ NUR, 0, 13.0, -6.6, 62, 2.10, -10, 26, 10, -6, -4, 0.6, 0 },
	{ NUR + 0.10, 0, 12.9, -6.0, -40, 1.95, 10, 18, -10, -46, -34, 0.3, 0 }, -- przechyla się i składa skrzydła
	{ WPADA, 0, 4.2, -3.66, -78, 0.75, 14, 12, -14, -62, -44, 0.2, 0 },
}
local NK = #RUCH[1]
local function uklad(B: CFrame, S: number, w: { number }): any -- B: tułów, S: skala, w: kąty jak w RUCH od szyi → ramki pięciu części (prawe skrzydło: i = 1, lewe: 2)
	local r = { B = B, S = S, glowa = B * CF(0, 0.15 * S, -0.4 * S) * KAT(rad(w[1]), 0, 0), ogon = B * CF(0, 0.05 * S, 0.65 * S) * KAT(rad(w[7]), 0, 0), wach = w[6], bark = {}, koniec = {} }
	for i = 1, 2 do
		local z = if i == 1 then 1 else -1
		local b = B * CF(0.3 * z * S, 0.25 * S, -0.2 * S) * KAT(0, 0, rad(w[2]) * z) * KAT(0, rad(w[4]) * z, 0)
		local k = b * CF(1.7 * z * S, 0, -0.05 * S) * KAT(0, 0, rad(w[3]) * z) * KAT(0, rad(w[5]) * z, 0)
		if i == 2 then b, k = b * KAT(0, 0, pi), k * KAT(0, 0, pi) end
		r.bark[i], r.koniec[i] = b, k
	end
	return r
end
local OKO = V3(3.3, 0, 6.6) -- stamtąd patrzy kamera (poziomo)
local function lot(q: number): any -- feniks w układzie kotka
	local w = {}
	for i = 2, NK do w[i] = klucze(RUCH, q, i) end
	local p = V3(w[2], w[3], w[4])
	local d = ((OKO - p) * V3(1, 0, 1)).Unit
	local fi = rad(w[5])
	local bije = gladko(ROZWIJA, ROZWIJA + 0.2, q) * (1 - gladko(WZBIJA - 0.2, WZBIJA - 0.05, q))
	local przod = Y * sin(fi) + d * cos(fi)
	return uklad(CFrame.lookAlong(p, przod, Y * cos(fi) - d * sin(fi)), w[6],
		{ w[7] + 3 * sin(9 * q), w[8] + 5 * bije * sin(9 * q), klucze(RUCH, q - 0.05, 9) + 8 * bije * sin(9 * q - 0.9), w[10], klucze(RUCH, q - 0.05, 11), w[12], w[13] })
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.40, 1.5, 10.3, 1.7, 0, 4.4, -3.4, 47 }, { KICHA - 0.04, 2.2, 10.2, 3.5, 0, 5.0, -3.4, 47 },
	{ ROZWIJA, 3.3, 9.3, 6.6, -0.2, 7.4, -6.0, 60 }, { WZBIJA - 0.05, 3.2, 9.2, 6.3, -0.2, 7.5, -6.0, 58 }, { WZBIJA + 0.10, 3.1, 9.0, 6.3, -0.1, 9.0, -5.8, 61 }, { NUR, 3.1, 8.9, 6.2, 0, 10.4, -5.6, 62 },
	{ WPADA, 2.9, 9.2, 5.4, 0, 5.9, -4.2, 54 }, { AKT, 2.3, 9.3, 3.8, 0, 5.2, -3.9, 47 }, { AKT + 0.6, 2.0, 9.6, 5.0, 0, 6.2, -4.0, 50 },
}

---------------------------------------------------------------- ptak na scenie
local CZESCI = { "najFTulow", "najFGlowa", "najFOgon" }
local function schowaj(ef: any)
	for _, k in CZESCI do if ef[k] then ef[k].CFrame = DALEKO end end
	for _, k in { "najFBark", "najFKoniec" } do for _, m in ef[k] or {} do m.CFrame = DALEKO end end
end
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end
local function ptak(ef: any, cf: CFrame, r: any, same: boolean?): boolean -- same: tylko skrzydła
	if not (ef.najFTulow and ef.najFGlowa and ef.najFOgon and ef.najFBark and ef.najFKoniec) then return false end
	local S = r.S
	for i = 1, 2 do
		poloz(ef.najFBark[i], "naj_feniks_bark", cf * r.bark[i], S)
		poloz(ef.najFKoniec[i], "naj_feniks_koniec", cf * r.koniec[i], S)
	end
	if same then
		for _, k in CZESCI do ef[k].CFrame = DALEKO end
		return true
	end
	poloz(ef.najFOgon, "naj_feniks_ogon", cf * r.ogon, V3(r.wach, 1, 1) * S)
	poloz(ef.najFGlowa, "naj_feniks_glowa", cf * r.glowa, S)
	poloz(ef.najFTulow, "naj_feniks_tulow", cf * r.B, S)
	return true
end
local function zastepczy(ef: any, cf: CFrame, r: any) -- rzeźby jeszcze się budują: ten sam ptak z kilku klocków
	local S = r.S
	ef:_plytka(1, cf * r.B, V3(0.9, 0.9, 1.5) * S, OGIEN[4])
	ef:_plytka(2, cf * r.glowa * CF(0, 0.6 * S, -0.4 * S), V3(0.8, 1.2, 0.9) * S, OGIEN[3])
	ef:_plytka(3, cf * r.ogon * CF(0, 0, 1.1 * S), V3(1.3 * r.wach, 0.2, 2.2) * S, OGIEN[3])
	for i = 1, 2 do
		ef:_plytka(2 + 2 * i, cf * r.bark[i] * CF(0.85 * S, 0, 0.5 * S), V3(1.8, 0.24, 1.5) * S, OGIEN[4])
		ef:_plytka(3 + 2 * i, cf * r.koniec[i] * CF(0.9 * S, -0.1 * S, 0.5 * S), V3(1.8, 0.2, 1.3) * S, OGIEN[2])
	end
end

local function feniks(ef: any, s: any, q: number)
	local cf: CFrame = s.cf
	local r = lot(q)
	if not ptak(ef, cf, r) then zastepczy(ef, cf, r) end
	-- płomienie z końców skrzydeł i z ogona: miejsca, w których ptak był przed chwilą
	local nr = 10
	for w = 1, 5 do
		local a = 0.045 * w - 0.02
		local z = lot(max(KICHA + 0.02, q - a))
		local x = w / 5.6
		for i = 1, 2 do
			for j = 1, 2 do
				nr += 1
				local p = z.koniec[i] * V3((0.9 + 0.75 * j) * z.S, 0, (1.35 - 0.3 * j) * z.S) + V3(0.5 * sin(9 * q + 3 * nr), -1.2 * a * w, 0.5 * cos(8 * q + 2 * nr)) * 0.5
				ef:_kostka(nr, cf * CF(p) * KAT(6 * q + nr, 5 * q, 0), 0.40 * z.S * (1 - x) * gladko(0.2, 1.2, z.S), ogien(x))
			end
		end
		nr += 1
		ef:_kostka(nr, cf * CF(z.ogon * V3(0.6 * sin(2 * w + 9 * q) * z.S, 0, (2.2 + 0.2 * w) * z.S)) * KAT(5 * q, 6 * q + w, 0), 0.46 * z.S * (1 - x) * gladko(0.2, 1.2, z.S), ogien(x))
	end
	-- krąg ognia, gdy skrzydła strzelają na boki
	local x = (q - ROZWIJA) / 0.46
	if x > 0 and x < 1 then
		local O = cf * CFrame.lookAt(r.B.Position, V3(OKO.X, 8, OKO.Z))
		for i = 1, 18 do
			local a = 2 * pi * i / 18
			local R = 1.5 + 9.5 * (1 - (1 - x) ^ 2.2)
			ef:_kostka(36 + i, O * CF(cos(a) * R, sin(a) * R, 1.0) * KAT(0, 0, a), 1.25 * (1 - x) ^ 0.8 * min(1, 10 * x), ogien(0.9 * x + 0.12 * (i % 2)))
		end
	end
end

---------------------------------------------------------------- strony: 24 pola żarzą się od brzegów do środka, gasną na popiół i zsypują się w kupkę
local POL = 24
local function strony(ef: any, s: any, q: number)
	local cf: CFrame, STRONA = s.cf, kartka(s)
	for i = 1, POL do
		local u, v = ((i - 1) % 6 - 2.5) * 0.60, ((i - 1) // 6 - 1.5) * 0.58
		local brzeg = min(1.8 - abs(u), 1.16 - abs(v)) / 0.87 -- 0 przy krawędzi, 1 w środku
		local od = 0.02 + 0.34 * brzeg + 0.06 * los(i, 1)
		if q < od then continue end
		local a = 2.4 * i
		local r = 0.20 * math.sqrt(i)
		local zsyp = gladko(0.46 + 0.10 * los(i, 2), 0.62 + 0.10 * los(i, 3), q)
		local x = (q - od) / 0.20
		if x < 1 then ef:_plytka(20 + i, cf * STRONA * CF(u, v, 0.09), V3(0.62, 0.60, 0.12) * min(1, 6 * x + 0.3) * (1 - 0.6 * gladko(0.7, 1, x)), ogien(0.15 + 0.8 * x)) end -- żar biegnie przez pole
		local pole = STRONA * CF(u, v, 0.06 + 0.03 * (i % 3) + 0.9 * sin(pi * zsyp) * (0.5 + los(i, 4))) * KAT(1.2 * zsyp * (los(i, 5) - 0.5), 0, 0.9 * zsyp * los(i, 6))
		local kupka = STRONA * CF(r * cos(a), 0.80 * r * sin(a), 0.14 + 0.46 * max(0, 1 - r))
		local dmuch = q - KICHA - 0.02 * los(i, 7)
		local p = pole:Lerp(kupka, zsyp)
		local bok = V3(0.60, 0.58, 0.14):Lerp(V3(0.44, 0.44, 0.40), zsyp) * min(1, 5 * x)
		if dmuch > 0 then -- apsik!
			local z = 1 - exp(-4 * dmuch)
			p = p + V3((r * cos(a)) * 3.2 * z + 1.2 * (los(i, 8) - 0.5) * z, (1.2 + 3.4 * los(i, 9)) * z, -(3.5 + 4.5 * los(i, 10)) * z)
			bok *= 1 - gladko(0.08, 0.42, dmuch)
		end
		ef:_plytka(ef.najP.p + 6 + i, cf * p * KAT(3 * max(0, dmuch), 0, 4 * max(0, dmuch) * los(i, 11)), bok, POPIOL[i % 3 + 1])
	end
	-- jajko w popiele: dwa uderzenia serca, potem pęcznieje i pęka
	local w = sprezyscie(udzial(0.52, 0.74, q)) * (1 + 0.16 * exp(-9 * abs(q - 0.72)) + 0.22 * exp(-9 * abs(q - 0.88)) + 0.5 * gladko(KICHA, KICHA + 0.08, q)) * (1 - gladko(KICHA + 0.08, KICHA + 0.14, q))
	if w > 0.05 and w == w then
		for i, b in { 0.62, 0.90, 1.02, 1.00, 0.84, 0.60, 0.32 } do
			local h = 0.21 * w
			ef:_plytka(i, cf * CF(STRONA * V3(0, 0.05, 0.10) + V3(0, (i - 0.5) * h, 0)) * KAT(0, rad(12), 0), V3(b * w, h * 1.02, b * w), OGIEN[if i == 3 or i == 5 then 3 else 1])
		end
	end
	-- apsik: chmurka z pyszczka
	local d = q - KICHA
	if d > -0.02 and d < 0.30 then
		for i = 1, 12 do
			local z = (d + 0.02) * (7 + 7 * los(i, 31))
			local k = V3((los(i, 32) - 0.5) * 0.30 * z, -0.42 * z + (los(i, 33) - 0.5) * 0.28 * z, -z)
			ef:_kostka(8 + i, cf * CF(V3(0, 6.1, -1.9) + k) * KAT(9 * d + i, 7 * d, 0), (0.42 + 0.26 * los(i, 34)) * (1 - d / 0.30), PARA)
		end
	end
end

local function tryska(ef: any, s: any, q: number) -- słup ognia ze stron: najpierw za ptakiem, potem przy nurkowaniu
	local cf: CFrame, STRONA = s.cf, kartka(s)
	for i = 1, 20 do
		local d = q - KICHA - 0.02 - 0.012 * i
		if d > 0 and d < 0.5 then
			local a, x = 2.4 * i, d / 0.5
			local p = KSIAZKA + V3(cos(a) * (0.3 + 1.5 * x), (9 + 8 * los(i, 41)) * d - 7 * d * d, sin(a) * (0.3 + 1.1 * x) - 1.6 * x)
			ef:_kostka(56 + i, cf * CF(p) * KAT(8 * d + i, 6 * d, 0), (0.55 + 0.35 * los(i, 42)) * (1 - x) ^ 0.7 * min(1, 14 * d), ogien(0.95 * x))
		end
		local z = q - WPADA
		if z > 0 and z < 0.42 then
			local a, x = 2 * pi * i / 20, z / 0.42
			local wys = (2 + 7 * los(i, 43)) * z - 11 * z * z
			local R = 0.6 + (2.2 + 1.6 * los(i, 44)) * (1 - (1 - x) ^ 2)
			ef:_kostka(56 + i, cf * STRONA * CF(cos(a) * R, 0.8 * sin(a) * R, max(0.1, wys)) * KAT(9 * z, 5 * z + i, 0), (0.50 + 0.30 * los(i, 45)) * (1 - x) ^ 0.8, ogien(0.95 * x))
		end
	end
end

local function pioro(ef: any, s: any, q: number) -- w ciszy opada jedno pióro
	local x = udzial(WPADA + 0.10, AKT, q)
	if x <= 0 then return end
	local w = min(1, 5 * x)
	local kol = 7.5 * x
	local p = V3(0.95 * sin(kol) * (1 - x) ^ 0.7, mix(8.2, 4.75, x ^ 1.15) + 0.28 * abs(cos(kol)) * (1 - x), -3.7 + 0.25 * x)
	local P = s.cf * CF(p) * KAT(rad(24), rad(30), rad(38) * cos(kol) * (1 - 0.6 * x))
	for i, d in { { -0.78, 0.10, 0.46, 4 }, { -0.42, 0.34, 0.34, 3 }, { -0.10, 0.52, 0.34, 3 }, { 0.22, 0.60, 0.34, 2 }, { 0.54, 0.46, 0.34, 2 }, { 0.80, 0.24, 0.24, 1 } } do
		ef:_plytka(i, P * CF(d[1] * 1.7 * w, 0.10 * d[1] ^ 2, 0), V3(d[3] * 1.7, 0.16, d[2] * 1.75) * w, OGIEN[d[4]])
	end
end

local NOC = { RGB(26, 32, 92), RGB(36, 44, 116) }
return {
	od = 0.35, akt = AKT,
	noc = NOC, odcien = RGB(255, 226, 206),
	kostek = { plastik = 6 + POL },
	wzory = {
		{ "najFBark", { { "naj_feniks_bark", rzezba("naj_feniks_bark", { RamieP = CF(0, 0, 0), PrzedP = CF(0.8, 0, -0.05), LotkiP = CF(0.8, 0, -0.05) }, false) } }, 2 },
		{ "najFKoniec", { { "naj_feniks_koniec", rzezba("naj_feniks_koniec", { DlonP = CF(0, 0, 0), KoncP = CF(0, 0, 0) }, true) } }, 2 },
		{ "najFTulow", { { "naj_feniks_tulow", rzezba("naj_feniks_tulow", TULOW, false) } }, 0 },
		{ "najFGlowa", { { "naj_feniks_glowa", rzezba("naj_feniks_glowa", GLOWA, false) } }, 0 },
		{ "najFOgon", { { "naj_feniks_ogon", rzezba("naj_feniks_ogon", OGON, false) } }, 0 },
	},
	chwile = {
		{ "AKT", 0, "naj_feniks_zar" }, { "AKT", 0.72, "naj_feniks_serce" }, { "AKT", 0.88, "naj_feniks_serce" }, { "AKT", KICHA, "naj_feniks_apsik" }, { "AKT", ROZWIJA, "naj_feniks_krzyk" },
		{ "AKT", WZBIJA, "naj_feniks_skrzydla" }, { "AKT", NUR + 0.04, "naj_feniks_nur" }, { "AKT", WPADA, "naj_feniks_uderza" }, { "WYBUCH", 0, "naj_feniks_wybuch" }, { "GODLO", 0.02, "naj_feniks_herb" },
	},
	kotek = function(_, q: number, wyb: number)
		local g = 1 - gladko(-0.42, -0.15, wyb)
		local wdech = gladko(0.58, 0.92, q) * (1 - gladko(KICHA - 0.05, KICHA, q)) -- aaa…
		local psik = gladko(KICHA - 0.05, KICHA, q) * exp(-7 * max(0, q - KICHA))
		local patrzy = gladko(KICHA + 0.10, KICHA + 0.30, q) * g
		local gora = klucze({ { KICHA, 0 }, { ROZWIJA, 34 }, { WZBIJA, 32 }, { NUR, 56 }, { WPADA, 6 }, { WPADA + 0.25, 22 }, { AKT, -2 } }, q, 2)
		local krzyk = gladko(ROZWIJA - 0.05, ROZWIJA + 0.06, q) * (1 - gladko(ROZWIJA + 0.30, WZBIJA, q))
		return {
			sklon = 7 * gladko(0.40, 0.60, q) * (1 - gladko(KICHA, KICHA + 0.2, q)) - 6 * wdech + 12 * psik - 7 * krzyk,
			kuca = 0.45 * psik + 0.25 * krzyk + 0.35 * sin(pi * udzial(WPADA - 0.04, WPADA + 0.30, q)),
			skok = 0.45 * sin(pi * udzial(KICHA + 0.02, KICHA + 0.26, q)),
			strach = max(0.5 * patrzy * (1 - gladko(WPADA, WPADA + 0.3, q)), 0.95 * krzyk, 0.6 * psik),
			glowa = { 8 * gladko(0.40, 0.60, q) * (1 - wdech) * (1 - patrzy) + 34 * wdech - 26 * psik + gora * patrzy, 5 * sin(47 * q) * wdech * gladko(0.80, 0.92, q) },
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local trz = 0
		for _, od in { { KICHA, 0.05 }, { ROZWIJA, 0.10 }, { WPADA, 0.09 } } do
			local x = q - od[1]
			if x > 0 then trz += od[2] * exp(-6 * x) * min(1, 20 * x) end
		end
		return { V3(k[2], k[3], k[4]), V3(k[5] + trz * sin(57 * q), k[6] + trz * cos(49 * q), k[7]), k[8] - 22 * trz, gladko(0, 0.40, q) * (1 - gladko(0.02, 0.42, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		for i = 1, 6 do -- sześć klocków dokłada nocną ścianę z lewej (dwie kolumny po trzy), bo kamera patrzy z boku, a szeroki telefon widzi dalej
			local u = (1 - (1 - math.clamp((q - 0.25 - 0.03 * i) / 0.34, 0, 1)) ^ 3) * ga
			ef:_plytka(ef.najP.p + i, s.cf * CF(if i > 3 then -50.3 else -41.0, ((i - 1) % 3 + 0.42) * 12, if i > 3 then 1.3 else -10.0) * KAT(0, rad(if i > 3 then 62 else 39), 0), V3(15 * u, 12 * u, 1.5), NOC[i % 2 + 1])
		end
		if o.zam > 0.3 then schowaj(ef) return end
		if wyb >= 0 then -- herb: skrzydła rosną zza godła i trzymają się go do końca
			local S = 0.38 * (o.gb or 0) * sprezyscie(udzial(0.02, 0.42, o.g or -1)) * (if o.zam > 0 then 1 - gladko(0, 0.24, o.zam) else 1)
			if S < 0.05 or not s.kamP then schowaj(ef) return end
			local ku = (s.kamP - o.srG) * V3(1, 0.5, 1)
			local d = ku.Unit
			local t = o.g
			local fin = max(0, o.fin or 0)
			local macha = 7 * sin(3.2 * t) + 26 * exp(-3 * fin) * sin(9 * fin) * (if fin > 0 then 1 else 0)
			local otw = 1 - gladko(0.05, 0.40, t)
			local fi = rad(78)
			local B = CFrame.lookAlong(o.srG - d * (0.30 * o.gb) - Y * (0.12 * o.gb), Y * sin(fi) + d * cos(fi), Y * cos(fi) - d * sin(fi))
			ptak(ef, CF(0, 0, 0), uklad(B, S, { 0, 16 + macha - 60 * otw, 8 + 1.2 * macha - 50 * otw, 6, 4, 1, 0 }), true)
			return
		end
		strony(ef, s, q)
		tryska(ef, s, q)
		pioro(ef, s, q)
		if q > KICHA + 0.02 and q < WPADA then feniks(ef, s, q) else schowaj(ef) end
	end,
}
