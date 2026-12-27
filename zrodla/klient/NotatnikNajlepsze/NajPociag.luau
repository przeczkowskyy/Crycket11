--!strict
-- BULLET EXPRESS: tory narysowane na kartce wychodzą poza książkę i biegną w noc, aż do tunelu z kocimi uszami. Dzwoni sygnał, w ciemności rosną dwa światła i pociąg z piłką na dziobie wypada prosto na kotka.
-- W ostatniej chwili przeskakuje zwrotnica: skład przelatuje kotkowi tuż przed nosem (ujęcie jak na banerze) i obok ucha, zawraca za kamerą i nurkuje w książkę jak w tunel, wagon za wagonem.
-- W ciszy z kartki unosi się jeden obłoczek pary w kształcie kociej głowy. Wybuch. Potem mały pociąg krąży dookoła godła do samego końca.
-- Rzeźby z planszy starcia (Ataki/pociag/DanePociagu). Tory, tunel i piłka to zwykłe kostki; szyny, światła, smugi i para to kostki z puli.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, wyjscie, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.wyjscie, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp, math.floor
local Y = Vector3.yAxis
local DALEKO = CF(0, 4000, 0)

local SWIATLA, WYPADA, ZWROT, POZA, MIJA, NURK, CISZA, AKT = 0.50, 0.90, 1.06, 1.26, 1.52, 2.08, 2.48, 3.0 -- światła w tunelu; pociąg wypada; zwrotnica; przed nosem kotka; obok ucha; nos w książce; zniknął ostatni wagon; wybuch
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.12, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek: X w prawo, Y w górę strony, Z w powietrze
local SZYNA, SZYNA2, PARA, PARA2, CZERW, POMAR, ZLOTO = E(RGB(120, 214, 255)), E(RGB(236, 250, 255)), E(RGB(236, 240, 255)), E(RGB(176, 196, 255)), E(RGB(255, 66, 70)), E(RGB(255, 156, 48)), E(RGB(255, 222, 110))
local PODKLAD, PODKLAD2 = RGB(236, 160, 88), RGB(204, 122, 66)
local MUR, MUR2, MUR3, MROK = RGB(170, 138, 246), RGB(138, 108, 222), RGB(255, 128, 190), RGB(14, 8, 28)
local CIEMNY, BIALY = RGB(34, 22, 44), RGB(250, 250, 255)

---------------------------------------------------------------- rzeźby: { kość, gdzie stoi } zlane w jedną siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, K: { any }, neon: boolean?)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("pociag"):WaitForChild("DanePociagu"))
		local wg = {}
		for _, d in D.siatki do wg[d.kosc] = d end
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, w in K do
			local d, P: Vector3 = wg[w[1]], w[2]
			local T = Cegielki.trojkaty(d)
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
				end
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]])
				if min(kol.R, kol.G, kol.B) > 0.68 then kol = kol:Lerp(BIALY, 0.7) end -- w nocy biel poszycia szarzała
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = P + p[q], N, if neon then E(kol) else kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, { neon = neon })
		BAZA[klucz] = m.Size
		return m
	end
end
local function poloz(m: any, klucz: string, cf: CFrame, sk: number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end

---------------------------------------------------------------- szyny: miejsce i grzbiet co ćwierć studa, w układzie kotka
type Szyna = { p: { Vector3 }, g: { Vector3 }, w: { number }, dl: number } -- w: droga do każdego węzła
local KROK = 0.25
local function szyna(pk: { { Vector3 } }): Szyna
	local r: Szyna = { p = { pk[1][1] }, g = { pk[1][2] }, w = { 0 }, dl = 0 }
	local poprz = pk[1][1]
	for i = 1, #pk - 1 do
		local a, b, c, d = pk[max(1, i - 1)][1], pk[i][1], pk[i + 1][1], pk[min(#pk, i + 2)][1]
		for j = 1, 24 do
			local x = j / 24
			local p = (b * 2 + (c - a) * x + (a * 2 - b * 5 + c * 4 - d) * (x * x) + (b * 3 - a - c * 3 + d) * (x * x * x)) * 0.5
			local dl = (p - poprz).Magnitude
			while r.dl + dl >= #r.p * KROK do
				local z = (#r.p * KROK - r.dl) / dl
				table.insert(r.g, pk[i][2]:Lerp(pk[i + 1][2], (j - 1 + z) / 24))
				table.insert(r.p, poprz:Lerp(p, z))
			end
			poprz = p
			r.dl += dl
		end
		r.w[i + 1] = r.dl
	end
	return r
end
local function punkt(r: Szyna, d: number): (Vector3, Vector3, Vector3) -- po d studach: miejsce, kierunek, grzbiet
	local n = #r.p
	local x = clamp(d / KROK, 0, n - 1.001) + 1
	local i = floor(x)
	return r.p[i]:Lerp(r.p[i + 1], x - i), (r.p[min(n, i + 2)] - r.p[max(1, i - 1)]).Unit, r.g[i]:Lerp(r.g[i + 1], x - i)
end
local BRAMA = V3(4.4, 5.7, -13.5) -- wylot tunelu na poziomie szyn
-- A: z tunelu prosto do książki (tak tory rosną); B: po przestawieniu zwrotnicy, przed nosem kotka, obok ucha, za kamerę i z góry w książkę (tak jedzie pociąg)
local A = szyna({ { BRAMA, Y }, { V3(2.7, 5.5, -9.6), Y }, { V3(1.0, 5.50, -6.9), V3(0, 1, 0.15) }, { V3(0.05, 5.32, -4.55), V3(0, 1, 0.6) }, { V3(0, 4.12, -2.86), NORM } })
local B = szyna({
	{ V3(5.6, 5.7, -19.6), Y }, { BRAMA, Y }, { V3(3.0, 5.5, -9.5), Y }, { V3(-0.4, 5.35, -7.0), V3(0.1, 1, 0.12) }, { V3(-4.4, 5.1, -4.3), V3(0.22, 1, 0.08) }, { V3(-6.7, 5.2, 0.4), V3(0.22, 1, 0) }, { V3(-6.8, 5.8, 5.6), V3(0.2, 1, 0) },
	{ V3(-5.6, 7.8, 11.5), V3(0.6, 0.9, -0.2) }, { V3(-1.4, 10.8, 14.6), V3(0, 1, -0.3) }, { V3(3.6, 12.6, 12.5), V3(-0.5, 0.8, 0) }, { V3(5.4, 12.0, 7), V3(-0.8, 0.6, 0) }, { V3(4.1, 9.9, 1.7), V3(-0.8, 0.55, 0.1) }, { V3(1.5, 7.1, -1.8), V3(-0.95, 0.3, 0.1) }, { KSIAZKA, V3(-1, 0.1, 0) }, -- wraca położony na boku, oknami do gracza
})
local WB = B.w
local TUNEL, KONIEC = WB[2], B.dl
local SKALA = { { 0, 0.62 }, { TUNEL, 0.62 }, { WB[3], 0.78 }, { WB[5], 0.84 }, { WB[7], 0.84 }, { WB[10], 0.50 }, { WB[12], 0.40 }, { KONIEC - 2, 0.30 }, { KONIEC + 0.6, 0.04 } } -- przy książce maleje i mieści się na kartce
local JAZDA = { { SWIATLA, TUNEL - 5 }, { WYPADA, TUNEL - 1.3 }, { 0.96, TUNEL + 0.6 }, { 1.12, WB[3] + 0.8 }, { POZA, WB[5] - 0.9 }, { 1.46, WB[5] + 1.5 }, { MIJA + 0.08, WB[7] - 1 }, { 1.86, WB[11] }, { NURK, KONIEC }, { CISZA, KONIEC + 16 } } -- { sekunda, gdzie jest nos }

---------------------------------------------------------------- numery kostek
local PODKLADY, PILKA, TUN, OCZKA = 0, 13, 25, 40 -- kostki gładkie: 1–13 podkłady, 14–25 piłka, 26–40 tunel, 41–42 oczy obłoczka, 43–44 okna i pas lokomotywy z kostek
local PLASTIKU, ODCINKOW = 44, 13
local Z_SZYN, Z_SMUG, Z_PARY, Z_SWIATEL, ZAST = 0, 26, 42, 56, 63 -- z puli: 1–26 szyny, 27–42 smugi, 43–56 para i iskry, 57–63 neony tunelu i światła, 64–81 skład z kostek, dopóki rzeźby się budują
local WAGONOW = 4

---------------------------------------------------------------- pociąg: nos w (0, 0, 0), przód −Z, szyny pod spodem
local BRYLY = { V3(1, 0.58, 0.58), V3(0.58, 1, 0.58), V3(0.58, 0.58, 1), V3(0.86, 0.86, 0.50), V3(0.86, 0.50, 0.86), V3(0.50, 0.86, 0.86) }
local LATY = { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) }
local function schowaj(ef: any, od: number)
	if od == 0 and ef.najLoko then ef.najLoko.CFrame = DALEKO end
	if od == 0 and ef.najOczy then ef.najOczy.CFrame = DALEKO end
	for i = max(1, od), WAGONOW do
		if ef.najWagon then ef.najWagon[i].CFrame = DALEKO end
		if ef.najOkna then ef.najOkna[i].CFrame = DALEKO end
	end
end
local function wagon(ef: any, i: number, cf: CFrame, sk: number) -- i = 0: lokomotywa
	local gotowy = ef.najLoko and ef.najOczy and ef.najWagon and ef.najOkna
	if gotowy then
		if i == 0 then
			poloz(ef.najLoko, "naj_pociag_loko", cf, sk)
			poloz(ef.najOczy, "naj_pociag_oczy", cf, sk)
		else
			poloz(ef.najWagon[i], "naj_pociag_wagon", cf, sk)
			poloz(ef.najOkna[i], "naj_pociag_okna", cf, sk)
		end
		return
	end
	local n = ZAST + (if i == 0 then 0 else 3 + 3 * i)
	if i == 0 then
		ef:_plytka(n + 1, cf * CF(0, 3.0 * sk, 7.2 * sk), V3(7.2, 5.2, 10.4) * sk, PARA)
		ef:_plytka(n + 2, cf * CF(0, 1.9 * sk, 2.6 * sk), V3(5.4, 2.8, 6.4) * sk, CZERW)
		ef:_plytka(ef.najP.p + OCZKA + 3, cf * CF(0, 4.0 * sk, 7.0 * sk), V3(7.5, 1.5, 9.2) * sk, RGB(255, 176, 60))
		ef:_plytka(ef.najP.p + OCZKA + 4, cf * CF(0, 1.5 * sk, 7.4 * sk), V3(7.4, 0.9, 10.2) * sk, RGB(238, 44, 60))
		for zn = -1, 1, 2 do
			ef:_plytka(n + 4 + zn, cf * CF(V3(2.2 * zn, 6.3, 4.2) * sk), V3(1.9, 1.7, 0.9) * sk, CZERW)
			ef:_plytka(n + 4 + (zn + 1) // 2 * 2, cf * CF(V3(1.7 * zn, 2.4, -0.7) * sk), V3(1.3, 0.8, 0.5) * sk, ZLOTO)
		end
	else
		ef:_plytka(n + 1, cf * CF(0, 3.0 * sk, 4.8 * sk), V3(7.2, 5.2, 9.2) * sk, PARA)
		ef:_plytka(n + 2, cf * CF(0, 3.7 * sk, 4.8 * sk), V3(7.5, 1.4, 7.6) * sk, POMAR)
		ef:_plytka(n + 3, cf * CF(0, 1.5 * sk, 4.8 * sk), V3(7.4, 0.9, 9.3) * sk, CZERW)
	end
end
local function sklad(ef: any, s: any, q: number)
	if q < WYPADA - 0.02 or q > CISZA then return schowaj(ef, 0) end
	local cf: CFrame, kam: Vector3 = s.cf, s.kamP or V3(0, 99, 0)
	local d = klucze(JAZDA, q, 2)
	for i = 0, WAGONOW do
		local dl0 = if i == 0 then 11.52 else 9.6
		local rz = klucze(SKALA, min(d, KONIEC - 2), 2) -- tyle miejsca zajmuje na torze; za kartką dalej ma długość, dlatego wagony wpadają po kolei
		local sr = d - 0.5 * dl0 * rz
		local sk = klucze(SKALA, sr, 2)
		if d < TUNEL - 1.4 then return schowaj(ef, i) end
		if sr < KONIEC + 0.5 then
			local dl = dl0 * sk
			local p1, _, g = punkt(B, sr + 0.30 * dl)
			local p2 = punkt(B, sr - 0.30 * dl)
			local kier = if (p1 - p2).Magnitude > 0.02 then (p1 - p2).Unit else -NORM
			local trz = 0.05 * sin(47 * q + 2 * i) * gladko(WYPADA, 1.0, q)
			local C = cf * CFrame.lookAlong((p1 + p2) / 2 + kier * (0.50 * dl) + Y * trz, kier, g)
			sk *= gladko(1.5, 5, ((C * V3(0, 2 * sk, 0.4 * dl)) - kam).Magnitude)
			wagon(ef, i, C, max(0.01, sk))
			if i == 0 and sk > 0.05 then -- piłka na dziobie, turla się w pędzie
				local P, b = C * CF(0, 1.7 * sk, -1.9 * sk) * KAT(-9 * q, 0, 0) * KAT(0.3, 0.6, 0), 2.6 * sk
				for j, x in BRYLY do ef:_plytka(ef.najP.p + PILKA + j, P, x * b, BIALY) end
				for j, k in LATY do ef:_plytka(ef.najP.p + PILKA + 6 + j, P * CF(k * b * 0.485), (V3(0.34, 0.34, 0.34) - V3(abs(k.X), abs(k.Y), abs(k.Z)) * 0.27) * b, CIEMNY) end
			end
		elseif i == 0 then
			if ef.najLoko then ef.najLoko.CFrame = DALEKO end
			if ef.najOczy then ef.najOczy.CFrame = DALEKO end
		else
			if ef.najWagon then ef.najWagon[i].CFrame = DALEKO end
			if ef.najOkna then ef.najOkna[i].CFrame = DALEKO end
		end
		d -= (dl0 + 0.35) * rz
	end
end

---------------------------------------------------------------- tory: podkład za podkładem od książki do tunelu; zwrotnica przerzuca je na bok, a za ostatnim wagonem znikają
local function tory(ef: any, s: any, q: number)
	if q > 1.95 then return end
	local z, S = sprezyscie(udzial(ZWROT, ZWROT + 0.17, q)), kartka(s)
	local drzy = gladko(SWIATLA, WYPADA, q) * (1 - gladko(1.5, 1.7, q))
	for i = 1, ODCINKOW do -- 1: na kartce, ODCINKOW: przy tunelu
		local u = 1 - (i - 0.5) / ODCINKOW
		local od = 0.02 + 0.38 * ((i - 1) / ODCINKOW) ^ 0.72
		local a = sprezyscie(clamp((q - od) / 0.15, 0, 1)) * (1 - gladko(1.56 + 0.02 * (ODCINKOW - i), 1.68 + 0.02 * (ODCINKOW - i), q))
		if a < 0.04 then continue end
		local pa, ka, ga = punkt(A, u * A.dl)
		local pb, kb, gb = punkt(B, TUNEL + u * (WB[5] + 1.5 - TUNEL))
		local dalej = 1 - u -- 0: tunel, 1: koniec przy kotku
		local kr = mix(A.dl, WB[5] + 1.5 - TUNEL, z) / ODCINKOW
		local sz = mix(mix(3.4, 2.3, dalej), mix(3.4, 4.4, dalej), z)
		local C = CFrame.lookAlong(pa:Lerp(pb, z), ka:Lerp(kb, z), ga:Lerp(gb, z))
		local y = (i - 0.5) / ODCINKOW * A.dl - 0.85 -- początek toru leży na kartce, więc jedzie razem z książką
		C = s.cf * C:Lerp(CFrame.lookAlong(S * V3(0, y, 0.34), -S.YVector, S.ZVector), (1 - gladko(1.0, 2.4, y)) * (1 - clamp(z, 0, 1))) * CF(0, 0.9 * (1 - min(1, a)) + 0.05 * drzy * sin(53 * q + 2.4 * i), 0)
		ef:_plytka(ef.najP.p + PODKLADY + i, C * CF(0, -0.20, 0), V3(sz * a, 0.26, 0.46 * kr), if i % 2 == 0 then PODKLAD else PODKLAD2)
		local b = clamp((q - od - 0.05) / 0.12, 0, 1) * min(1, a)
		if b > 0.04 then
			local jasna = gladko(SWIATLA + 0.32 * dalej, SWIATLA + 0.1 + 0.32 * dalej, q) -- światło z tunelu biegnie po szynach
			for zn = 0, 1 do ef:_plytka(Z_SZYN + 2 * i - 1 + zn, C * CF((zn - 0.5) * 0.62 * sz, 0, 0), V3(0.17, 0.17, 1.02 * kr * b), if jasna > 0.5 then SZYNA2 else SZYNA) end
		end
	end
end

---------------------------------------------------------------- tunel: brama z klocków z kocimi uszami, sygnał z dwiema lampami i światła w ciemności
local BRAMY = { -- { x, y, szer., wys., gł., barwa, kiedy }; lustrzane po obu stronach
	{ 3.45, 0.45, 1.5, 1.46, 1.7, MUR2, 0 }, { 3.45, 1.90, 1.5, 1.46, 1.5, MUR, 0.04 }, { 3.45, 3.35, 1.5, 1.46, 1.7, MUR2, 0.08 }, { 2.75, 4.75, 1.9, 1.40, 1.5, MUR, 0.12 }, { 2.30, 6.45, 1.7, 1.00, 1.1, MUR3, 0.18 }, { 2.45, 7.20, 0.9, 0.80, 0.9, MUR3, 0.21 },
}
local function tunel(ef: any, s: any, q: number)
	local g = 1 - gladko(1.70, 1.86, q)
	if q < 0.20 or g < 0.03 then return end
	local pg = ef.najP.p + TUN
	local T = s.cf * CFrame.lookAlong(BRAMA, V3(BRAMA.X - 0.5, 0, BRAMA.Z - 5), Y) -- X w prawo, Z ku kotkowi
	local function rosnie(od: number): number return sprezyscie(udzial(0.20 + od, 0.38 + od, q)) * g end
	for i, w in BRAMY do
		local a = rosnie(w[7])
		if a > 0.03 then
			for zn = 0, 1 do ef:_plytka(pg + 2 * i - 1 + zn, T * CF((2 * zn - 1) * w[1], w[2] - 1.2 * (1 - min(1, a)), 0), V3(w[3], w[4], w[5]) * a, w[6]) end
		end
	end
	local a = rosnie(0.15)
	if a > 0.03 then
		ef:_plytka(pg + 13, T * CF(0, 5.55, 0), V3(4.6 * a, 1.30, 1.6), MUR2)
		ef:_plytka(pg + 14, T * CF(0, 5.70, 0.12), V3(1.9, 1.62, 1.7) * a, MUR)
	end
	a = rosnie(0.02)
	if a > 0.03 then ef:_plytka(pg + 15, T * CF(0, 2.35, -0.25), V3(5.7, 5.4, 0.3) * a, MROK) end
	-- neony dookoła wylotu
	a = rosnie(0.20)
	if a > 0.03 then
		for zn = 0, 1 do
			ef:_plytka(Z_SWIATEL + 1 + zn, T * CF((2 * zn - 1) * 2.62, 1.95, 0.80), V3(0.18, 4.3 * a, 0.18), SZYNA)
			-- sygnał: dwie czerwone lampy zapalają się na zmianę
			local pali = if sin(2 * pi * 1.45 * (q - 0.36) + pi * zn) > 0 then 1 else 0.45
			ef:_kostka(Z_SWIATEL + 3 + zn, T * CF((2 * zn - 1) * 0.52, 5.75, 1.0), 0.74 * a * pali, CZERW)
		end
		ef:_plytka(Z_SWIATEL + 5, T * CF(0, 4.78, 0.80), V3(3.5 * a, 0.18, 0.18), SZYNA)
	end
	-- dwa światła: z daleka małe i blisko siebie, potem coraz większe
	local x = udzial(SWIATLA, WYPADA + 0.02, q)
	if x > 0 and q < WYPADA + 0.05 then
		local b = x ^ 1.6
		for zn = 0, 1 do ef:_kostka(Z_SWIATEL + 6 + zn, T * CF((2 * zn - 1) * mix(0.30, 1.25, b), mix(2.4, 1.40, b) + 0.05 * sin(43 * q), 0.05), mix(0.18, 1.25, b) * min(1, 8 * x), ZLOTO) end
	end
end

---------------------------------------------------------------- smugi pędu, kłęby pary, iskry zwrotnicy
local function klebek(ef: any, i: number, cf: CFrame, bok: number)
	if bok > 0.04 then ef:_kostka(Z_PARY + i, cf, bok, if i % 3 == 0 then PARA2 else PARA) end
end
local function ped(ef: any, s: any, q: number, wyb: number)
	local cf: CFrame, kam: Vector3 = s.cf, s.kamP or V3(0, 99, 0)
	-- smugi: długie klocki zostają w powietrzu tam, gdzie pociąg przed chwilą był, i skracają się
	if q > WYPADA + 0.05 and q < NURK + 0.2 then
		for i = 1, 16 do
			local c = (q + 0.30 * los(i, 1)) / 0.30
			local x, k = c % 1, floor(c)
			local t0 = q - 0.30 * x
			if t0 < WYPADA + 0.04 or t0 > NURK - 0.04 then continue end
			local d = klucze(JAZDA, t0, 2) - 3.5 * los(k, i)
			local v = (klucze(JAZDA, t0 + 0.02, 2) - klucze(JAZDA, t0 - 0.02, 2)) / 0.04
			local sk = klucze(SKALA, d, 2)
			local p, kier, g = punkt(B, d)
			local bok = kier:Cross(g).Unit * ((if i % 2 == 0 then 1 else -1) * (4.6 + 2.2 * los(k, i + 40)) * sk) + g.Unit * ((0.2 + 7.0 * los(k, i + 80)) * sk)
			local C = cf * CFrame.lookAlong(p + bok, kier, g)
			local gr = 0.42 * sk * (1 - x) * gladko(3, 6, (C.Position - kam).Magnitude)
			ef:_plytka(Z_SMUG + i, C, V3(gr, gr, clamp(0.09 * v, 0.6, 5.5) * sk * (1 - x) ^ 0.6), if i % 4 == 0 then PARA elseif i % 4 == 1 then ZLOTO elseif i % 4 == 2 then CZERW else POMAR)
		end
	end
	-- para bucha z tunelu razem z pociągiem
	local x = (q - WYPADA) / 0.42
	if x > 0 and x < 1 then
		for i = 1, 14 do
			local a = pi * (i - 0.5) / 14
			local r = 2.4 + (2.6 + 1.6 * los(i, 1)) * wyjscie(x, 3)
			klebek(ef, i, cf * CF(BRAMA + V3(r * cos(a) * 1.25, 0.6 + r * sin(a) * 0.95, 1.2 + (2 + 5 * los(i, 2)) * wyjscie(x, 2))) * KAT(2 * x + i, 3 * x, 0), (1.0 + 0.7 * los(i, 3)) * (1 - x) ^ 0.7 * min(1, 7 * x))
		end
	end
	-- wagony wpadają w kartkę: krąg pary po stronach
	x = (q - NURK) / 0.40
	if x > 0 and x < 1 then
		for i = 1, 14 do
			local a = 2 * pi * i / 14
			local r = 0.5 + 2.2 * wyjscie(x, 3)
			klebek(ef, i, cf * kartka(s) * CF(r * cos(a), 0.8 * r * sin(a), 0.2 + 0.9 * sin(pi * x)) * KAT(3 * x + i, 2 * x, 0), 0.46 * (1 - x) ^ 0.7 * min(1, 6 * x))
		end
	end
	-- cisza: jeden obłoczek pary w kształcie kociej głowy
	local z = q - CISZA
	if z > 0 and wyb < 0 then
		local a = sprezyscie(udzial(0, 0.20, z)) * (1 - gladko(-0.09, 0, wyb))
		if a > 0.03 then
			local C = cf * kartka(s) * CF(0.10 * sin(7 * z), 0.05, 0.35 + 0.85 * wyjscie(udzial(0, 0.42, z), 2)) * KAT(0, 0, 0.12 * sin(7 * z + 1))
			ef:_plytka(Z_PARY + 1, C, V3(1.16, 0.80, 0.60) * a, PARA)
			ef:_plytka(Z_PARY + 2, C, V3(0.90, 0.98, 0.50) * a, PARA)
			ef:_plytka(Z_PARY + 7, C * CF(0, 0, -0.16 * a), V3(1.36, 1.00, 0.36) * a, SZYNA) -- niebieski cień, żeby odcinał się od kartki
			ef:_plytka(Z_PARY + 8, C * CF(0, 0, -0.16 * a), V3(1.08, 1.18, 0.34) * a, SZYNA)
			for zn = 0, 1 do
				local k = 2 * zn - 1
				ef:_plytka(Z_PARY + 3 + zn, C * CF(0.40 * k * a, 0.52 * a, 0), V3(0.34, 0.34, 0.40) * a, PARA)
				ef:_plytka(Z_PARY + 5 + zn, C * CF(0.46 * k * a, 0.74 * a, 0), V3(0.18, 0.22, 0.30) * a, PARA)
				ef:_plytka(ef.najP.p + OCZKA + 1 + zn, C * CF(0.25 * k * a, 0.06 * a, 0.28 * a), V3(0.13, 0.24 * (1 - 0.85 * gladko(0.20, 0.24, z) * (1 - gladko(0.27, 0.31, z))), 0.14) * a, CIEMNY) -- mruga
			end
		end
	end
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.12, 0.95, 9.9, 1.4, 0.3, 4.6, -4.2, 48 }, { 0.42, 0.9, 8.3, 6.6, 1.9, 7.2, -10, 54 }, { SWIATLA + 0.06, 0.9, 7.9, 7.2, 2.4, 7.5, -11.5, 50 }, { WYPADA, 1.0, 7.7, 6.8, 2.6, 7.7, -11.5, 43 },
	{ 1.08, 1.1, 7.5, 6.8, 2.3, 7.5, -10, 42 }, { POZA, 1.9, 7.0, 8.2, -1.6, 7.1, -6, 57 }, { 1.46, 2.0, 6.9, 8.2, -2.2, 7.1, -5, 58 }, { MIJA + 0.10, 2.0, 7.3, 8.4, -2.1, 7.4, -4, 64 }, { 1.86, 0.9, 8.4, 8.0, 0.3, 7.8, -3.6, 64 }, { NURK + 0.12, 0.7, 9.2, 6.6, 0.4, 6.7, -3.7, 57 },
	{ CISZA + 0.1, 0.9, 9.8, 3.2, 0, 5.0, -3.8, 42 }, { AKT, 0.8, 9.6, 2.6, 0, 5.0, -3.8, 40 }, { AKT + 0.6, 1.0, 8.4, 5.0, 0, 8.4, -5.0, 54 },
}

return {
	od = 0.35, akt = AKT,
	noc = { RGB(38, 36, 104), RGB(56, 42, 128) }, odcien = RGB(250, 250, 255),
	kostek = { plastik = PLASTIKU },
	wzory = {
		{ "najLoko", { { "naj_pociag_loko", rzezba("naj_pociag_loko", { { "Loko", V3() }, { "UchoL", V3(-1.92, 5.44, 4.16) }, { "UchoP", V3(1.92, 5.44, 4.16) } }) } }, 0 },
		{ "najOczy", { { "naj_pociag_oczy", rzezba("naj_pociag_oczy", { { "Lampy", V3() }, { "Zle", V3(0, 4.16, 2.24) } }, true) } }, 0 },
		{ "najWagon", { { "naj_pociag_wagon", rzezba("naj_pociag_wagon", { { "Wagon", V3() } }) } }, WAGONOW },
		{ "najOkna", { { "naj_pociag_okna", rzezba("naj_pociag_okna", { { "Okna", V3() } }, true) } }, WAGONOW },
	},
	chwile = {
		{ "AKT", 0.02, "naj_pociag_tory" }, { "AKT", 0.36, "naj_pociag_dzwonek" }, { "AKT", SWIATLA, "naj_pociag_swiatla" }, { "AKT", WYPADA, "naj_pociag_wypada" }, { "AKT", ZWROT, "naj_pociag_zwrotnica" }, { "AKT", MIJA, "naj_pociag_mija" },
		{ "AKT", NURK, "naj_pociag_nurek" }, { "AKT", CISZA, "naj_pociag_para" }, { "WYBUCH", 0, "naj_pociag_wybuch" },
	},
	kotek = function(_, q: number, wyb: number)
		if wyb >= 0 then return { glowa = { 0, 0 } } end
		local g = gladko(0.06, 0.26, q) * (1 - gladko(-0.40, -0.14, wyb))
		local boi = gladko(WYPADA - 0.10, WYPADA + 0.04, q) * (1 - gladko(1.78, 1.95, q)) -- pędzi prosto na niego
		local ped = gladko(POZA + 0.06, MIJA, q) * (1 - gladko(1.72, 1.90, q)) -- podmuch
		local nad = gladko(1.86, 1.98, q) * (1 - gladko(CISZA - 0.16, CISZA, q)) -- skład wraca nad głową
		return {
			skok = 0.5 * sin(pi * udzial(WYPADA, WYPADA + 0.26, q)),
			kuca = 0.34 * ped + 0.50 * nad,
			sklon = -10 * boi * (1 - ped) - 5 * ped + 7 * nad + 5 * gladko(CISZA, CISZA + 0.15, q) * (1 - gladko(-0.2, -0.05, wyb)),
			strach = max(0.35 * gladko(SWIATLA, SWIATLA + 0.2, q) * (1 - boi), boi, (2.3 + 0.25 * sin(38 * q)) * ped, nad), -- powyżej 1: podmuch kładzie uszy na płasko i zamyka oczy
			glowa = {
				klucze({ { 0.06, 0 }, { 0.40, 24 }, { SWIATLA, 20 }, { WYPADA, 24 }, { POZA, 18 }, { MIJA, 8 }, { 1.86, 6 }, { NURK, 0 }, { CISZA + 0.1, -4 }, { AKT, 0 } }, q, 2) * g + 2.5 * ped * sin(41 * q),
				klucze({ { 0.06, 0 }, { 0.40, -14 }, { SWIATLA, -18 }, { 1.02, -14 }, { POZA, 20 }, { MIJA + 0.02, 62 }, { 1.74, 58 }, { NURK - 0.06, 0 }, { CISZA, 0 }, { CISZA + 0.2, 7 }, { AKT, 0 } }, q, 2) * g,
			},
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local tr = 0.045 * gladko(SWIATLA, WYPADA, q) * (1 - gladko(WYPADA, 1.0, q)) + 0.13 * gladko(POZA, MIJA, q) * (1 - gladko(1.62, 1.84, q)) -- drżą szyny, potem cała ziemia
		for _, u in { { WYPADA, 0.14 }, { ZWROT, 0.08 }, { NURK, 0.07 } } do
			local x = q - u[1]
			if x > 0 then tr += u[2] * exp(-7 * x) * min(1, 24 * x) end
		end
		local prz = -rad(5) * gladko(POZA - 0.04, MIJA + 0.08, q) * (1 - gladko(1.68, 1.94, q)) + rad(4) * gladko(1.90, NURK + 0.04, q) * (1 - gladko(2.2, CISZA, q)) -- kamera kładzie się w stronę pociągu
		return { V3(k[2], k[3], k[4]), V3(k[5] + tr * sin(57 * q), k[6] + tr * cos(49 * q), k[7]), k[8] - 10 * tr, gladko(0, 0.30, q) * (1 - gladko(0.02, 0.42, wyb)), prz }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		if wyb < 0 then
			tory(ef, s, q)
			tunel(ef, s, q)
			sklad(ef, s, q)
			ped(ef, s, q, wyb)
			return
		end
		if not (ef.najLoko and ef.najOczy and ef.najWagon and ef.najOkna) then return end
		-- lokomotywa i trzy wagony krążą dookoła godła zgodnie ze wskazówkami zegara, oknami do gracza
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		local u = sprezyscie(udzial(0.10, 0.75, wyb))
		local gr: Vector3 = o.srG
		local ku = ((s.kamP or gr + s.cf.ZVector * 9) - gr).Unit
		local gx = Y:Cross(ku).Unit
		local fin = o.fin or -1
		local b = if o.g > 0.25 and o.gb > 0.3 then o.gb else mix(3, 11, u)
		local od = (s.cf * KSIAZKA):Lerp(gr, min(1, wyjscie(clamp(wyb / 0.55, 0, 1), 3)))
		local K = CFrame.fromMatrix(od, gx, ku:Cross(gx), ku) * KAT(rad(-16), rad(12), 0)
		local r, sk = 0.66 * b * u, 0.050 * b * u * ga
		if sk < 0.02 then return schowaj(ef, 0) end
		local a = 2.6 - 5 * wyjscie(min(1, wyb / 1.6), 3) - 0.95 * wyb - (if fin > 0 then 2 * pi * wyjscie(min(1, fin / 1.5), 3) else 0)
		for i = 0, 3 do
			local dl = (if i == 0 then 11.52 else 9.6) * sk
			local a1, a2 = a + 0.2 * dl / r, a + 0.8 * dl / r
			local p1, p2 = V3(cos(a1), sin(a1), 0) * r, V3(cos(a2), sin(a2), 0) * r
			local kier = (p1 - p2).Unit
			wagon(ef, i, K * CFrame.lookAlong(p1 + kier * (0.2 * dl), kier, p1 + p2), sk)
			a += (dl + 0.35 * sk) / r
		end
		schowaj(ef, 4)
	end,
}
