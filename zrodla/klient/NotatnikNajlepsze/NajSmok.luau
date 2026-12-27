--!strict
-- INKBORN DRAGON: tusz zalewa strony, a jedno pociągnięcie pędzla strzela z nich w powietrze i okazuje się smokiem. Obiega kotka, staje nad książką na tle wielkiego słońca, ryczy i nurkuje w strony.
-- Potem cisza z jedną wiszącą kroplą i wybuch tuszu. Smok to rzeźby z planszy starcia (Ataki/smok: DaneSmoka, DaneCielska); głowa i człony lecą po tej samej krzywej TOR, każdy człon trochę później.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, clamp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.clamp, math.floor
local DALEKO = CF(0, 4000, 0)

local PEDZEL, OZYWA, RYK, NUR, WPADA, AKT = 0.40, 0.66, 1.80, 2.22, 2.44, 3.0 -- pędzel strzela ze stron; smok dostaje barwy; ryk; nurkuje; pysk wpada w strony; wybuch
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.16, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek tam, gdzie kotek trzyma je teraz: X w prawo, Y w górę strony, Z w powietrze
local TUSZ, TUSZ2, FIOLET = RGB(24, 20, 40), RGB(44, 34, 78), RGB(108, 86, 189)
local N1, N2, CYNOBER, ZLOTO, PAPIER = E(RGB(27, 25, 40)), E(RGB(62, 53, 110)), E(RGB(255, 112, 52)), E(RGB(255, 206, 84)), E(RGB(255, 240, 200))
local SLONCE, SLONCE2 = E(RGB(255, 232, 170)), E(RGB(255, 212, 128))

---------------------------------------------------------------- rzeźby: kości z pliku Dane zlane w jedną siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(plik: string, kosc: string)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("smok"):WaitForChild(plik))
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, d in D.siatki do
			if d.kosc ~= kosc then continue end
			local T = Cegielki.trojkaty(d)
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
				end
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]])
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = p[q], N, kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, {})
		BAZA[plik .. kosc] = m.Size
		return m
	end
end

---------------------------------------------------------------- krzywa lotu w układzie kotka: ze stron w górę, dookoła kotka, nad książkę i w strony
local PUNKTY = {
	KSIAZKA, V3(0.2, 6.3, -3.4), V3(-1.6, 9.4, -4.8), V3(-4.8, 10.2, -2.6), V3(-5.6, 7.4, 1.6), V3(-2.6, 4.8, 4.3),
	V3(2.6, 4.4, 4.0), V3(7.4, 5.4, 0.6), V3(9.4, 8.4, -5.0), V3(5.4, 11.4, -9.8), V3(0.6, 11.6, -9.6), V3(-0.7, 9.1, -6.6), V3(-0.4, 8.1, -4.6), KSIAZKA,
}
local KROK, TOR, GORA, WEZEL = 0.25, {} :: { Vector3 }, {} :: { Vector3 }, {} :: { number } -- punkty co ćwierć studa, kierunek grzbietu, droga do każdego węzła
do
	local poprz, droga = PUNKTY[1], 0
	TOR[1], WEZEL[1] = poprz, 0
	for i = 1, #PUNKTY - 1 do
		local a, b, c, d = PUNKTY[max(1, i - 1)], PUNKTY[i], PUNKTY[i + 1], PUNKTY[min(#PUNKTY, i + 2)]
		for j = 1, 40 do
			local x = j / 40
			local p = (b * 2 + (c - a) * x + (a * 2 - b * 5 + c * 4 - d) * (x * x) + (b * 3 - a - c * 3 + d) * (x * x * x)) * 0.5
			local dl = (p - poprz).Magnitude
			while droga + dl >= #TOR * KROK do table.insert(TOR, poprz:Lerp(p, (#TOR * KROK - droga) / dl)) end
			poprz, droga = p, droga + dl
		end
		WEZEL[i + 1] = droga
	end
	local g = V3(0, 0.2, -1) -- grzbiet: przenoszony wzdłuż krzywej, lekko ciągnie na zewnątrz i w górę, więc nigdzie się nie przekręca
	for i, p in TOR do
		local st = (TOR[min(#TOR, i + 1)] - TOR[max(1, i - 1)]).Unit
		g += V3(p.X * 0.02, 0.07, p.Z * 0.02)
		g = (g - st * g:Dot(st)).Unit
		GORA[i] = g
	end
end
local KONIEC = WEZEL[#WEZEL]
local function miejsce(d: number): (Vector3, Vector3, Vector3) -- po d studach drogi: punkt, kierunek lotu, grzbiet
	local x = clamp(d, 0, KONIEC - KROK) / KROK + 1
	local i = min(floor(x), #TOR - 1)
	local a, b = TOR[max(1, i - 1)], TOR[min(#TOR, i + 2)]
	return TOR[i]:Lerp(TOR[i + 1], x - i), (b - a).Unit, GORA[i]:Lerp(GORA[i + 1], x - i)
end
local ILE = 24 -- członów
local LOT = { { PEDZEL, 0 }, { OZYWA, WEZEL[3] }, { 1.02, WEZEL[5] }, { 1.42, WEZEL[9] }, { RYK, WEZEL[12] - 0.8 }, { NUR, WEZEL[12] + 0.5 }, { WPADA, KONIEC }, { WPADA + 0.30, KONIEC + 20 } } -- { sekunda, droga głowy }
local WIELKOSC = { { PEDZEL, 0.42 }, { OZYWA, 0.50 }, { 1.4, 0.74 }, { RYK, 0.92 }, { NUR, 0.98 }, { WPADA, 0.52 } }
local GRUBOSC = { { 0, 0.80 }, { 0.15, 0.95 }, { 0.36, 1.08 }, { 0.62, 0.86 }, { 0.84, 0.52 }, { 1, 0.22 } } -- połowa grubości cielska przy głowie w skali 1

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.30, 1.3, 10.1, 1.2, 0, 4.4, -3.5, 47 }, { 0.80, 4.9, 9.3, 6.4, -0.8, 7.2, -4.6, 60 }, { 1.45, 5.3, 9.3, 6.4, 0.2, 7.2, -5.0, 61 },
	{ RYK, 5.2, 9.2, 6.2, 0, 7.2, -5.2, 60 }, { NUR, 4.9, 9.1, 5.6, 0, 7.1, -5.2, 56 }, { WPADA, 4.6, 9.0, 5.1, 0, 6.2, -4.4, 53 }, { AKT, 4.0, 8.7, 4.2, -0.1, 6.2, -4.2, 47 }, { AKT + 0.6, 3.0, 9.8, 5.4, 0, 6.6, -3.8, 48 },
}

local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end
local function schowaj(ef: any)
	for _, m in ef.najCialo or {} do m.CFrame = DALEKO end
	if ef.najGlowa then ef.najGlowa.CFrame = DALEKO end
	if ef.najZuchwa then ef.najZuchwa.CFrame = DALEKO end
end

---------------------------------------------------------------- smok
local function smok(ef: any, s: any, q: number)
	local cf: CFrame = s.cf
	local D, sk = klucze(LOT, q, 2), klucze(WIELKOSC, q, 2)
	local ryk = gladko(RYK - 0.10, RYK + 0.06, q) * (1 - gladko(NUR - 0.10, NUR + 0.04, q))
	local gotowy = ef.najGlowa and ef.najZuchwa and ef.najCialo
	-- cielsko
	local P, G, ods = {}, {}, 0.80 * sk
	for i = 0, ILE + 1 do
		local d = D - (1.55 * sk + (i - 0.5) * ods)
		local p, st, g = miejsce(d)
		local A = 0.36 * sk * gladko(0, 5, i) * gladko(0, 5, d) * gladko(0, 4, KONIEC - d)
		P[i] = p + g * (A * sin(0.55 * i - 9 * q)) + st:Cross(g) * (0.8 * A * sin(0.42 * i - 7 * q + 1))
		G[i] = g
	end
	for i = 1, ILE do
		local d = D - (1.55 * sk + (i - 0.5) * ods)
		local wp = gladko(0, 2.0, d) * gladko(0.1, 2.6, KONIEC - d)
		local w = klucze(GRUBOSC, (i - 1) / (ILE - 1), 2) * sk * mix(0.55, 1, gladko(OZYWA - 0.1, OZYWA + 0.3, q)) * wp
		local kier = P[i - 1] - P[i + 1]
		if kier.Magnitude < 1e-3 then kier = NORM end
		local c = cf * CFrame.lookAlong(P[i], kier, G[i])
		w *= gladko(1.8, 4.2, (c.Position - (s.kamP or V3(0, 99, 0))).Magnitude)
		local a = i % 2 == 1
		if gotowy then
			local m = ef.najCialo[if a then (i + 1) // 2 else ILE // 2 + i // 2]
			if w < 0.05 or d <= 0 or d >= KONIEC then
				m.CFrame = DALEKO
			else
				local g = w / 1.02 * (if a then 1 else 0.90) -- połowa członu ma trzy kostki po 0,34
				poloz(m, if a then "DaneCielskaC3A" else "DaneCielskaC3B", c, V3(g, g, 1.12 * ods / 1.02))
				local z = gladko(OZYWA + 0.012 * i, OZYWA + 0.10 + 0.012 * i, q) -- barwy biegną od głowy do ogona
				Cegielki.barwa(m, if z > 0.99 then Color3.new(1, 1, 1) else RGB(48, 42, 70):Lerp(Color3.new(1, 1, 1), z))
			end
		elseif w > 0.05 and d > 0 and d < KONIEC then -- rzeźby jeszcze się budują: to samo z kostek
			ef:_plytka(80 - i, c, V3(1.7 * w, 1.7 * w, 1.1 * ods), if a then N2 else N1)
		end
	end
	-- głowa
	local d = D - 0.2 * sk
	local hs = sk * sprezyscie(udzial(PEDZEL + 0.10, PEDZEL + 0.42, q)) * gladko(0, 2.4, KONIEC - D)
	if hs < 0.04 or D >= KONIEC then
		if gotowy then ef.najGlowa.CFrame, ef.najZuchwa.CFrame = DALEKO, DALEKO end
		return
	end
	local p, st, g = miejsce(d)
	local ku = V3(3.0, 7.4, 2.5) - p -- w ryku patrzy między kotka i kamerę
	local w = gladko(RYK - 0.30, RYK - 0.02, q) * (1 - gladko(NUR - 0.02, NUR + 0.12, q))
	p += V3(0, 0.12 * sin(5 * q), 0) + V3(sin(61 * q), cos(53 * q), 0) * (0.07 * ryk)
	local H = cf * CFrame.lookAlong(p, st:Lerp(ku.Unit, w), g:Lerp(Vector3.yAxis, max(w, 0.6 * gladko(0.8, 1.2, q))))
	H *= KAT(rad(3 * sin(6 * q)) + rad(14) * ryk, 0, rad(5 * sin(5 * q + 1)) * (1 - ryk))
	hs *= gladko(2.5, 5.5, (H.Position - (s.kamP or V3(0, 99, 0))).Magnitude)
	local kat = 7 + 4 * sin(8 * q) + 27 * ryk
	local z = gladko(OZYWA - 0.04, OZYWA + 0.08, q)
	if gotowy then
		poloz(ef.najGlowa, "DaneSmokaGlowa", H, hs)
		poloz(ef.najZuchwa, "DaneSmokaZuchwa", H * CF(0, 0, 0.96 * hs) * KAT(rad(-kat), 0, 0), hs)
		for _, m in { ef.najGlowa, ef.najZuchwa } do Cegielki.barwa(m, if z > 0.99 then Color3.new(1, 1, 1) else RGB(48, 42, 70):Lerp(Color3.new(1, 1, 1), z)) end
	else
		ef:_plytka(1, H, V3(3.6, 2.6, 4.4) * hs, N2)
	end
	-- oczy: zapalają się razem z barwami
	for zn = -1, 1, 2 do ef:_plytka(2 + (zn + 1) // 2, H * CF(V3(1.36 * zn, 1.42, -1.14) * hs), V3(0.62, 0.40, 0.42) * hs * z * (1 + 0.35 * ryk), if ryk > 0.5 then PAPIER else ZLOTO) end
	-- grzywa: cztery pasma tuszu, w ryku stają dęba
	for i = 1, 4 do
		local zn, pi_ = if i % 2 == 0 then 1 else -1, (i - 1) // 2
		for j = 1, 5 do
			local x = j / 5
			local f = 0.45 * x * sin(5 * x - 9 * q + 2 * i)
			local r = V3(zn * (1.1 + (0.9 + 0.9 * pi_ + 0.9 * ryk) * x) + f, 1.7 - 1.2 * pi_ + (mix(2.4, 0.4, pi_) + 1.2 * ryk) * sin(2.4 * x) + 0.8 * f, 1.8 + (4.6 - 1.6 * ryk) * x)
			ef:_kostka(3 + (i - 1) * 5 + j, H * CF(r * hs), 0.98 * (1 - 0.55 * x) * hs * z, if j >= 4 then CYNOBER elseif j % 2 == 0 then N2 else N1)
		end
	end
	-- wąsy
	for zn = -1, 1, 2 do
		for j = 1, 6 do
			local x = j / 6
			local f = 0.35 * x * sin(6 * x - 9 * q + zn)
			local r = V3(zn * (0.85 + (1.5 + 0.7 * ryk) * x ^ 0.7), 0.7 + 1.3 * sin(2.7 * x) + f, -2.4 - 0.7 * sin(pi * min(1, 1.9 * x)) + 3.6 * x ^ 1.5)
			ef:_kostka(23 + (zn + 1) // 2 * 6 + j, H * CF(r * hs), 0.40 * (1 - 0.35 * x) * hs * z, N2)
		end
	end
	-- krople strzepnięte z pędzla
	for i = 1, 8 do
		local x = q - (PEDZEL + 0.06 + 0.05 * i)
		if x <= 0 or x > 0.55 then continue end
		local z0, kier = miejsce(klucze(LOT, q - x, 2))
		local v0 = kier * 5 + V3(los(i, 21) - 0.5, los(i, 22) - 0.2, los(i, 23) - 0.3) * 9
		ef:_kostka(59 + i, cf * CF(z0 + v0 * x - V3(0, 13 * x * x, 0)), (0.30 + 0.25 * los(i, 24)) * (1 - x / 0.55), if i % 4 == 0 then CYNOBER else N1)
	end
	-- krąg ryku: leci z paszczy w stronę kamery
	if q > RYK and q < RYK + 0.42 then
		local u = (q - RYK) / 0.42
		for i = 1, 18 do
			local a = 2 * pi * i / 18
			local r = (0.8 + 5.6 * u ^ 0.7) * sk
			local k = H * CF(cos(a) * r, sin(a) * r, -(2.6 + 2.2 * u) * sk)
			ef:_kostka(41 + i, k, 0.62 * sk * (1 - u) ^ 0.7 * min(1, 8 * u), if i % 3 == 0 then PAPIER elseif i % 3 == 1 then ZLOTO else CYNOBER)
		end
	end
end

---------------------------------------------------------------- tusz: 28 gładkich kostek przez całą scenę (plama na stronach → rozbryzg po nurkowaniu → jedna wisząca kropla → spada i wybucha)
local TUSZU, SLON, BOCZNE = 28, 7, 6
local KROPLA = V3(0, 7.25, -4.05) -- w ciszy wisi dokładnie na tle słońca
local function tusz(ef: any, s: any, q: number, wyb: number)
	local cf: CFrame, P, STRONA = s.cf, ef.najP.p + BOCZNE, kartka(s)
	local spada = gladko(-0.13, 0, wyb) ^ 2
	local srodek = (KROPLA + V3(0, 0.07 * sin(8 * q), 0)):Lerp(KSIAZKA, spada)
	for i = 1, TUSZU do
		local a, r = 2.4 * i, 0.335 * math.sqrt(i - 0.6)
		local u, v = r * cos(a), 0.70 * r * sin(a)
		local kol = if i % 5 == 0 then FIOLET elseif i % 2 == 0 then TUSZ2 else TUSZ
		local y = 1 - 2 * (i - 0.5) / TUSZU
		local h = math.sqrt(1 - y * y)
		if wyb >= 0 then -- wybuch: dziewięć wielkich kleksów, bo zwykły finał rusza już całą pulą
			if i > 9 then break end
			y = 1 - 2 * (i - 0.5) / 9
			h = math.sqrt(1 - y * y)
			local v0 = V3(h * cos(a), 0.75 + 0.75 * y, h * sin(a) * 0.8 - 0.3) * (11 + 8 * los(i, 5))
			local p = KSIAZKA + v0 * ((1 - exp(-2.8 * wyb)) / 2.8) + V3(0, -8 * wyb * wyb, 0)
			local b = (1.1 + 0.9 * los(i, 6)) * min(1, 0.3 + 12 * wyb) * (1 - gladko(0.35, 1.0, wyb))
			b *= gladko(2.5, 5, (cf * p - (s.kamP or V3(0, 99, 0))).Magnitude)
			ef:_kostka(P + i, cf * CF(p) * KAT(7 * wyb * los(i, 7), 5 * wyb, 0), b, kol)
			continue
		end
		local od = 0.02 + 0.28 * r / 1.7
		local rosnie = sprezyscie(udzial(od, od + 0.20, q))
		local fala = 0.08 * sin(14 * min(q, 0.62) - 4 * r) * gladko(0, 0.2, q) -- potem plama stoi: rusza się już tylko smok
		-- płasko na stronie; środek wzbiera, zanim strzeli pędzel
		local wzbiera = gladko(0.16, PEDZEL, q) * (1 - gladko(PEDZEL, PEDZEL + 0.20, q)) * max(0, 1 - r / 0.95)
		local plama = STRONA * CF(u, v, 0.05 + 0.05 * (i % 3) + fala + 1.0 * wzbiera)
		local bok = V3(0.64 - 0.12 * (i % 3), 0.64 - 0.10 * (i % 2), 0.16 + 0.9 * wzbiera) * rosnie * (1 - 0.35 * gladko(PEDZEL, 0.62, q))
		local lot = gladko(0.55, 0.68, q) * (1 - gladko(WPADA, WPADA + 0.04, q)) -- w czasie lotu plamę trzyma dziewięć szerszych płytek (książka rusza się z kotkiem)
		bok *= if i % 3 == 0 then V3(1 + 0.8 * lot, 1 + 0.8 * lot, 1) else V3(1 - lot, 1 - lot, 1)
		-- korona, gdy pysk wpada w strony, a potem wszystko zbiega się w jedną kroplę
		local x = q - WPADA
		if x > 0 then
			local wys = (7.5 + 6 * los(i, 2)) * x - 17 * x * x
			local korona = CF((STRONA * CF(u * (1 + 4.5 * x), v * (1 + 4.5 * x), max(0.15, wys))).Position)
			local zb = gladko(0.16 + 0.07 * los(i, 3), 0.30 + 0.05 * los(i, 4), x)
			local k = V3(h * cos(a), y, h * sin(a)) * V3(0.40, if y > 0 then 0.78 else 0.44, 0.40) * (if y > 0 then V3(1 - 0.55 * y, 1, 1 - 0.55 * y) else V3(1, 1, 1))
			plama = (if x < 0.12 then plama:Lerp(korona, gladko(0, 0.06, x)) else korona):Lerp(CF(srodek + k * V3(1 - 0.3 * spada, 1 + 0.5 * spada, 1 - 0.3 * spada)), zb)
			bok = V3(1, 1, 1) * mix(mix(0.46, 0.66, los(i, 6)), 0.44 - 0.16 * max(0, y), zb)
		end
		ef:_plytka(P + i, cf * plama, bok, kol)
	end
end

---------------------------------------------------------------- tło: słońce z siedmiu płyt wschodzi za książką i zachodzi za wiszącą kroplą; trzy klocki dokładają nocną ścianę z lewej, bo kamera patrzy z boku
local NOC = { RGB(214, 78, 54), RGB(236, 102, 62) }
local SLONCE_XZ = V3(-7.3, 0, -18.5)
local function tlo(ef: any, s: any, q: number, zam: number)
	local P, ga = ef.najP.p, if zam > 0 then 1 - gladko(0, 0.30, zam) else 1
	for i = 1, BOCZNE do -- sześć klocków dokłada nocną ścianę z lewej (dwie kolumny po trzy), bo kamera patrzy z boku, a szeroki telefon widzi dalej
		local u = (1 - (1 - clamp((q - 0.25 - 0.03 * i) / 0.34, 0, 1)) ^ 3) * ga
		ef:_plytka(P + i, s.cf * CF(if i > 3 then -50.3 else -41.0, ((i - 1) % 3 + 0.42) * 12, if i > 3 then 1.3 else -10.0) * KAT(0, rad(if i > 3 then 62 else 39), 0), V3(15 * u, 12 * u, 1.5), NOC[i % 2 + 1])
	end
	local y = klucze({ { 0.12, -9 }, { 0.95, 9.0 }, { WPADA, 9.0 }, { WPADA + 0.34, 5.0 } }, q, 2)
	if q < 0.12 then return end
	local x = q - RYK
	if x > 0 and x < 1 then ga *= 1 + 0.07 * exp(-6 * x) * sin(18 * x) * min(1, 20 * x) end -- ryk trąca nawet słońce
	local C = s.cf * CF(SLONCE_XZ + V3(0, y, 0)) * KAT(0, rad(25), 0)
	for i, w in { 7.4, 11.9, 14.1, 15.2, 14.1, 11.9, 7.4 } do
		local h = if i == 4 then 3.8 else 1.9
		local dy = if i == 4 then 0 else (if i < 4 then -1 else 1) * (2.85 + 1.9 * (math.abs(i - 4) - 1))
		ef:_plytka(ef.najP.n + i, C * CF(0, dy, 0), V3(w, h, 0.8) * ga, if i % 2 == 0 then SLONCE else SLONCE2)
	end
end

return {
	od = 0.35, akt = AKT,
	noc = NOC,
	kostek = { neon = SLON, plastik = BOCZNE + TUSZU },
	wzory = {
		{ "najGlowa", { { "naj_smok_glowa", rzezba("DaneSmoka", "Glowa") } }, 0 },
		{ "najZuchwa", { { "naj_smok_zuchwa", rzezba("DaneSmoka", "Zuchwa") } }, 0 },
		{ "najCialo", { { "naj_smok_c3a", rzezba("DaneCielska", "C3A") }, { "naj_smok_c3b", rzezba("DaneCielska", "C3B") } }, ILE / 2 },
	},
	chwile = { { "AKT", 0, "naj_smok_tusz" }, { "AKT", PEDZEL, "naj_smok_pedzel" }, { "AKT", 0.95, "naj_smok_lot" }, { "AKT", RYK, "naj_smok_ryk" }, { "AKT", WPADA, "naj_smok_nur" }, { "WYBUCH", 0, "naj_smok_wybuch" } },
	kotek = function(_, q: number, wyb: number)
		local g = gladko(PEDZEL - 0.05, PEDZEL + 0.20, q) * (1 - gladko(-0.42, -0.15, wyb))
		local bok = klucze({ { 0.4, 0 }, { 0.85, 40 }, { 1.12, 62 }, { 1.26, 20 }, { 1.42, -58 }, { 1.60, -34 }, { RYK, 0 }, { AKT, 0 } }, q, 2)
		local gora = klucze({ { 0.4, 0 }, { 0.66, 42 }, { 1.0, 30 }, { 1.26, 12 }, { 1.45, 24 }, { RYK, 40 }, { NUR, 36 }, { WPADA + 0.05, 0 }, { AKT, 0 } }, q, 2)
		local ryk = gladko(RYK - 0.04, RYK + 0.10, q) * (1 - gladko(NUR, NUR + 0.22, q))
		return {
			skok = 0.55 * sin(pi * udzial(PEDZEL, PEDZEL + 0.30, q)),
			kuca = 0.30 * ryk + 0.35 * sin(pi * udzial(WPADA - 0.04, WPADA + 0.30, q)),
			sklon = 5 * gladko(0, 0.25, q) * (1 - gladko(PEDZEL - 0.04, PEDZEL + 0.06, q)) - 7 * ryk,
			strach = max(0.35 * g, ryk),
			glowa = { gora * g, bok * g + 3 * ryk * sin(47 * q) },
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local x = q - RYK
		local trz = if x > 0 then 0.10 * exp(-4 * x) * min(1, 20 * x) else 0
		return { V3(k[2], k[3], k[4]), V3(k[5] + trz * sin(57 * q), k[6] + trz * cos(49 * q), k[7]), k[8] - 3 * trz * 10 * cos(9 * x), gladko(0, 0.40, q) * (1 - gladko(0.05, 0.60, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		tlo(ef, s, q, o.zam)
		if o.zam > 0 or wyb > 1.0 then schowaj(ef) return end
		tusz(ef, s, q, wyb)
		if wyb < 0 and q > PEDZEL then smok(ef, s, q) else schowaj(ef) end
	end,
}
