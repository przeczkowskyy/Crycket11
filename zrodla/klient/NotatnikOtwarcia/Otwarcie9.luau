--!strict
-- Divine Notebook: zeszyt strzela spod pachy w niebo, chmury z klocków rozsuwają się i spływa schodkowy słup światła. Książka zstępuje w nim powoli na dwóch białych skrzydłach, od dołu zamyka się wokół niej wieniec laurowy, skrzydła składają się przy okładce i same ją otwierają.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, abs, rad, floor, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.abs, math.rad, math.floor, math.clamp
local Y = Vector3.yAxis
local CZAS, OTWIERA, LAPIE = 2.0, 1.83, 1.52
local GORA, SKRZ, MACHA, WIENIEC, SKLADA = 0.30, 0.34, { 0.52, 0.80, 1.08 }, 0.90, 1.32 -- na szczycie; skrzydła się rozkładają; trzy machnięcia; wieniec się zamyka; skrzydła się składają
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local SK = 1.55 -- zstępująca książka jest większa
local ZLOTO, KREM, CIEMNE = RGB(255, 206, 96), RGB(255, 250, 238), RGB(236, 170, 50) -- te same barwy ma ramka tego notatnika (TEMATY w NotatnikEfekty)
local CHMURA = { RGB(255, 255, 255), RGB(226, 234, 252) }
local DALEKO = CF(0, -500, 0)

---------------------------------------------------------------- pomocnicze
local function bok(s: any): number -- z której strony patrzy kamera; wybrane raz, żeby obrót kotka niczego nie przerzucił (1 z prawej, −1 z lewej)
	if not s.bokOtw then
		local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
		s.bokOtw = if math.atan2(a.X - b.X, a.Z - b.Z) < -0.35 then -1 else 1
	end
	return s.bokOtw
end
local function przodem(p: Vector3, n: Vector3, u: Vector3): CFrame -- książka w punkcie p, okładką w stronę n, górą mniej więcej w stronę u
	local z = -n.Unit
	local x = u:Cross(z).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end
local function dlon(p: Vector3, palce: Vector3, spod: Vector3): CFrame -- środek łapki, dokąd pokazują palce, w którą stronę patrzą poduszki
	local y = -palce.Unit
	local z = (spod - y * spod:Dot(y)).Unit
	return CFrame.fromMatrix(p + y * 0.304, y:Cross(z), y, z)
end
local function chwyt(b: CFrame, sk: number, znak: number, luz: number): CFrame -- łapka na bocznym brzegu zamkniętej książki b, poduszkami do niej (1 prawa, −1 lewa); luz: jak daleko od brzegu
	return dlon(b * V3(-znak * (0.89 * sk + 0.20 + luz), -0.42 * sk, 0.08), b:VectorToWorldSpace(V3(0.25 * znak, 1, -0.2)), b:VectorToWorldSpace(V3(znak, 0, 0)))
end
local function oddaj(s: any, r: any, q: number, P: CFrame, Lw: CFrame, strona: CFrame) -- od złapania: łapki P i Lw przechodzą dokładnie tam, skąd przejmuje je Notatnik.luau (prawa pod tylną okładkę, lewa pod otwieraną)
	local w = gladko(LAPIE + 0.10, OTWIERA, q)
	if w < 1 then r.prawa = P:Lerp(strona * CF(-0.83, -0.724, s.m.grubP + 0.345) * KAT(0, 0, pi + rad(9)), w) end
	local x = gladko(OTWIERA - 0.04, OTWIERA + 0.10, q)
	r.lewa = Lw:Lerp(strona * KAT(0, rad(-175), 0) * CF(-1.72, -0.724, -s.m.grub - 0.345) * KAT(pi, 0, 0) * KAT(0, 0, rad(-9)), x) - NORM * (0.3 * sin(pi * x))
end
local function kamera(s: any, q: number, U: any): any -- U: ujęcia { sekunda, na co patrzy x, y, z, obrót dookoła (0: zza kotka), wysokość w stopniach, odległość, kąt }; zaczyna od kamery gracza
	local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - b
	local pierwszy = U[1][5]
	local az = math.deg(math.atan2(d.X, d.Z))
	az = pierwszy + (az - pierwszy + 180) % 360 - 180 -- krótszą drogą
	local T = { { 0, b.X, b.Y, b.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] } }
	for _, u in U do table.insert(T, u) end
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local cel, e = V3(w[2], w[3], w[4]), rad(w[6])
	return { cel + V3(sin(rad(w[5])) * cos(e), sin(e), cos(rad(w[5])) * cos(e)) * w[7], cel, w[8], 1 - gladko(CZAS - 0.35, CZAS, q) }
end

---------------------------------------------------------------- skrzydło z klocków: ramię i lotki, złoty brzeg u góry, pióra parami coraz dłuższe, a na końcu coraz wyższe
local POLA = 16 -- siatka jest kwadratem 16 × 16 pól, nasada z lewej w połowie wysokości
local GORNY = { { 1, 2, 2, 3, 3, 3, 4, 4, 4 }, { 4, 4, 5, 5, 6, 6, 7, 7, 7, 6 } } -- ile pól nad nasadą sięga każda kolumna: ramię, lotki
local DOLNY = { { -3, -3, -5, -5, -6, -6, -7, -7, -7 }, { -7, -7, -6, -6, -4, -4, -2, -2, 1, 1 } }
local RAMIE = 9 -- tyle pól od nasady do zgięcia
local function skrzydlo(nr: number): any
	local BIALE, CIEN, KONIEC, BRZEG, BRZEG2 = L.E(RGB(255, 253, 246)), L.E(RGB(222, 230, 250)), L.E(RGB(160, 188, 240)), L.E(RGB(255, 206, 96)), L.E(RGB(236, 170, 50)) -- siatka świeci, więc barwy z ekranu przelicza L.E
	return L.plaskorzezba(POLA, 0.5, function(x, y)
		local i, j = floor((x + 0.5) * POLA) + 1, floor(y * POLA)
		local g, d = GORNY[nr][i], DOLNY[nr][i]
		if not g or j >= g or j < d then return nil end
		local odG = g - 1 - j -- ile pól od górnego brzegu
		if odG == 0 then return if i % 3 == 0 then BRZEG2 else BRZEG, 0.055 end
		if odG <= 2 then return BIALE, 0.050 end
		if odG == 3 then return if i % 2 == 0 then CIEN else BIALE, 0.042 end
		local para = (i - 1) // 2 -- pióra po dwa pola
		if j == d then return KONIEC, 0.022 end
		return if i % 2 == 0 then CIEN else BIALE, if para % 2 == 0 then 0.034 else 0.026
	end)
end

---------------------------------------------------------------- droga książki
local function gdzieKsiazka(s: any, q: number, start: CFrame, strona: CFrame): (CFrame, number)
	local b = bok(s)
	local szczyt = V3(0, 11.6, -4.3)
	local przodek = przodem(V3(), V3(b * sin(rad(24)), -0.22, cos(rad(24))), Y)
	if q < GORA then
		local x = gladko(0.05, GORA, q) ^ 0.75
		local dr = V3(0.05 * sin(q * 61), 0.06 * sin(q * 47), 0) * gladko(0, 0.04, q) * (1 - gladko(0.05, 0.10, q))
		local p1 = V3(-3.0, 5.5, -5.2)
		local p = (start.Position + dr):Lerp(p1, x):Lerp(p1:Lerp(szczyt, x), x)
		return (start.Rotation:Lerp(przodek, x) + p) * KAT(0, 0, 2 * pi * x), mix(s.skala0 or 1, SK, x)
	end
	-- powoli w dół: każde machnięcie na chwilę ją podtrzymuje
	local u = clamp((q - GORA) / (SKLADA - GORA), 0, 1)
	local y = mix(szczyt.Y, 5.25, 1 - (1 - u) ^ 1.8)
	for _, t in MACHA do
		local w = q - t
		if w > 0 then y += 0.42 * sin(pi * min(1, w / 0.24)) * (1 - 0.25 * u) end
	end
	local kol = rad(5) * sin(6.5 * (q - GORA)) * (1 - u)
	local A = (przodek + V3(0, y, mix(szczyt.Z, -3.95, u))) * KAT(0, 0, kol)
	local x = gladko(SKLADA + 0.02, LAPIE, q)
	return A:Lerp(strona, x), mix(SK, 1, gladko(SKLADA + 0.05, LAPIE + 0.12, q))
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA, ogon = 0.80,
	kostek = { neon = 16, plastik = 12 },
	wzory = { { "ramiona", { { "skrzydlo-ramie", function() return skrzydlo(1) end } }, 2 }, { "lotki", { { "skrzydlo-lotki", function() return skrzydlo(2) end } }, 2 } },
	chwile = { { 0.03, "budzi" }, { 0.06, "wzlot" }, { 0.26, "swiatlo" }, { MACHA[1], "macha", 1 }, { MACHA[2], "macha", 2 }, { WIENIEC, "wieniec" }, { MACHA[3], "macha", 3 }, { SKLADA, "sklada" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	ustaw = function(s, q: number, o)
		local r: any = { lapy = gladko(0.05, 0.22, q), niesie = 1 - gladko(0.03, 0.12, q) }
		if q < LAPIE then r.srodek, r.sk = gdzieKsiazka(s, q, o.start, o.strona) else r.sk = mix(SK, 1, gladko(SKLADA + 0.05, LAPIE + 0.12, q)) end
		if q < OTWIERA then r.otw = 0 end
		local K: CFrame, sk = r.srodek or o.strona, r.sk or 1
		-- łapki: lewa sięga za uciekającą książką, potem obie otwierają się w zachwycie i idą ją odebrać
		local function lapka(zn: number): CFrame
			local goni = if zn < 0 then gladko(0.06, 0.18, q) * (1 - gladko(0.30, 0.48, q)) else 0
			local bierze = gladko(1.02, SKLADA + 0.04, q)
			local p = V3(zn * 1.95, 3.35 + 0.08 * sin(9 * q), -1.75):Lerp(V3(zn * 1.75, 4.75, -3.0), bierze):Lerp(V3(-1.5, 6.1, -2.1), goni)
			local palce = V3(zn * 0.35, 0.55, -1):Lerp(V3(zn * 0.05, 0.75, -1), bierze):Lerp(V3(-0.1, 1, -0.4), goni)
			local spod = V3(-zn * 0.4, 1, 0.5):Lerp(V3(-zn, 0.4, 0), bierze):Lerp(V3(0, 0.2, -1), goni)
			return dlon(p, palce, spod)
		end
		if q < LAPIE then
			local z = gladko(SKLADA + 0.04, LAPIE - 0.01, q)
			local luz = 0.7 * (1 - gladko(LAPIE - 0.08, LAPIE, q))
			r.prawa, r.lewa = lapka(1):Lerp(chwyt(K, sk, 1, luz), z), lapka(-1):Lerp(chwyt(K, sk, -1, luz), z)
		else
			oddaj(s, r, q, chwyt(o.strona, sk, 1, 0), chwyt(o.strona, sk, -1, 0), o.strona)
		end
		-- ciało: odchyla się, bo patrzy w niebo, wspina się na palce, a książka siada miękko
		local patrzy = gladko(0.10, 0.28, q) * (1 - gladko(1.0, LAPIE, q))
		r.sklon = -11 * patrzy + 5 * gladko(LAPIE - 0.04, LAPIE + 0.05, q) * (1 - gladko(LAPIE + 0.06, LAPIE + 0.2, q))
		r.skok = 0.45 * sin(pi * clamp((q - 0.08) / 0.24, 0, 1))
		r.strach = 0.7 * gladko(0.02, 0.08, q) * (1 - gladko(0.2, 0.36, q))
		r.radosc = 0.35 * gladko(0.5, 0.7, q) * (1 - gladko(1.4, 1.6, q))
		r.glowa = { 40 * gladko(0.08, 0.26, q) * (1 - 0.55 * gladko(0.6, SKLADA, q)) * (1 - gladko(SKLADA, LAPIE + 0.08, q)), 0 }
		return r
	end,
	kamera = function(s, q: number)
		local b = bok(s)
		return kamera(s, q, {
			{ 0.36, 0.15 * b, 8.2, -3.0, 40 * b, -13, 11.0, 58 },
			{ 0.78, 0.12 * b, 7.1, -3.2, 35 * b, -6, 10.0, 54 },
			{ 1.08, 0.10 * b, 5.9, -3.4, 30 * b, 11, 9.4, 51 },
			{ SKLADA, 0.08 * b, 5.0, -3.5, 26 * b, 25, 8.4, 49 },
			{ LAPIE + 0.04, 0.05 * b, 4.3, -3.4, 21 * b, 42, 6.9, 47 },
			{ CZAS - 0.10, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
		})
	end,
	rysuj = function(ef, s, q: number, T)
		local cf: CFrame = s.cf
		local b = bok(s)
		local K = cf * (CF(s.gdzie) * (s.zawias and (cf:Inverse() * s.zawias).Rotation or CF())) -- układ książki
		local sk = s.sk
		if q < CZAS then
			ef.latarnia.CFrame, ef.lampa.Color = CF(K.Position + K.LookVector * 2.4 + Y), KREM -- ciepłe światło na okładce
			ef.lampa.Brightness = max(ef.lampa.Brightness, 2.2 * gladko(0.24, 0.40, q) * (1 - gladko(OTWIERA, CZAS, q)))
			-- chmury z klocków stoją nad kotkiem i rozsuwają się na boki
			local rozs = gladko(0.24, 0.44, q)
			local ch = L.sprezyscie(clamp((q - 0.08) / 0.18, 0, 1)) * (1 - gladko(0.86, 1.10, q))
			local W = cf * CF(0, 0, -4.2) * KAT(0, rad(32) * b, 0)
			if ch > 0 then
				for i = 1, 12 do
					local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
					local m = ({ { 1.3, 13.4, -0.8, 2.6, 1.1, 2.0 }, { 3.1, 13.0, -0.4, 2.4, 1.5, 2.2 }, { 4.9, 12.6, -0.9, 2.2, 1.1, 1.8 }, { 2.3, 14.3, -1.2, 2.2, 1.0, 1.8 }, { 3.9, 14.1, -1.4, 1.8, 0.9, 1.6 }, { 6.3, 12.5, -0.6, 1.2, 0.7, 1.2 } })[j + 1]
					ef:_plytka(ef.otwP.p + i, W * CF(str * (m[1] + 1.7 * rozs + 0.25 * sin(1.3 * q + j)), m[2] + 0.1 * sin(2 * q + 2 * j), m[3]), V3(m[4], m[5], m[6]) * ch, CHMURA[j % 2 + 1])
				end
			end
			-- schodkowy słup światła: jedenaście smug, środkowe sięgają ziemi, boczne kończą się coraz wyżej
			local gasnie = 1 - gladko(SKLADA, LAPIE, q)
			if q > 0.26 and gasnie > 0 then
				for i = 1, 11 do
					local j = i - 6
					local st = abs(j)
					local x = 1 - (1 - clamp((q - 0.26 - 0.022 * st) / 0.20, 0, 1)) ^ 3
					if x <= 0 then continue end
					local dol = mix(16, ({ 0, 0, 2.2, 4.6, 7.0, 9.2 })[st + 1] + 0.35 * sin(3 * q + 1.7 * j) * (if st > 1 then 1 else 0), x)
					ef:_plytka(i, W * CF(0.70 * j, (dol + 17) / 2, -2.6), V3((if st == 0 then 0.52 else 0.44) * gasnie, 17 - dol, 0.10), if st <= 1 then RGB(255, 232, 170) elseif st <= 3 then ZLOTO else CIEMNE)
				end
			end
			-- złota smuga za książką, gdy strzela w górę
			for i = 1, 10 do
				local t = 0.05 + 0.020 * i
				local y = (q - t) / 0.26
				if y <= 0 or y >= 1 then continue end
				local G = gdzieKsiazka(s, t, s.startOtw or s.start, CF())
				ef:_kostka(11 + i, cf * CF(G.Position + V3((los(i, 1) - 0.5) * 0.8, -0.8 * y, (los(i, 2) - 0.5) * 0.8)) * KAT(4 * y + i, 3 * y, 0), 0.46 * (1 - y) ^ 0.8, if i % 3 == 0 then KREM else ZLOTO)
			end
			-- pióra spadają po każdym machnięciu i kołyszą się
			for nr, t in MACHA do
				for i = 1, 4 do
					local y = (q - t - 0.03 * i) / 0.75
					if y <= 0 or y >= 1 then continue end
					local j = 4 * nr + i
					local str = if i % 2 == 0 then 1 else -1
					local G = gdzieKsiazka(s, t, CF(), CF())
					local p = G * V3(str * (2.4 + 2.4 * los(j, 3)), 0.6 * los(j, 4), 0.2) + V3(0.55 * sin(7 * y + j), -4.2 * y ^ 1.3, 0.3 * los(j, 5))
					ef:_plytka(17 + j, cf * CF(p) * KAT(0.9 * cos(7 * y + j), j, 0.8 * sin(7 * y + j)), V3(0.80, 0.26, 0.08) * (min(1, 6 * y) * (1 - max(0, y - 0.7) / 0.3)), if i == 1 then ZLOTO else KREM)
				end
			end
			-- przy otwarciu skrzydła rozsypują się na pióra
			local x = q - OTWIERA
			if x > 0.02 then
				for i = 1, 14 do
					local y = (x - 0.02) / (0.30 + 0.2 * los(i, 8))
					if y >= 1 then continue end
					local str = if i % 2 == 0 then 1 else -1
					local v = V3(str * (2.2 + 3.2 * los(i, 9)), -0.6 + 2.8 * los(i, 10), 0.6 + 0.8 * los(i, 11))
					ef:_plytka(34 + i, cf * CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM) * CF(V3(str * 1.2, 0.6 * (los(i, 12) - 0.3), 0.3) + v * (1 - (1 - y) ^ 2) * 0.7) * KAT(3 * y + i, 2 * y, 3 * y), V3(0.66, 0.22, 0.08) * (1 - y ^ 2), KREM)
				end
			end
		end
		-- skrzydła: rozkładają się na szczycie, machają trzy razy, obejmują okładkę i rozchodzą się razem z nią
		local jest = L.sprezyscie(clamp((q - SKRZ + 0.04) / 0.16, 0, 1)) * (1 - gladko(OTWIERA + 0.04, OTWIERA + 0.17, q))
		local zloz = (0.74 + 0.04 * sin(9 * q)) * gladko(SKLADA, LAPIE - 0.04, q) * (1 - gladko(OTWIERA - 0.05, OTWIERA + 0.06, q)) -- obejmują okładkę, ale godła nie zasłaniają
		local bokS = 3.15 * (0.35 + 0.65 * sk / SK) * jest -- bok siatki skrzydła
		local pole = bokS / POLA
		local faza = 0
		for _, t in MACHA do faza += gladko(t - 0.10, t + 0.18, q) end
		local mach = sin(2 * pi * faza - 0.6) -- machnięcie trwa 0,28 s, między nimi skrzydła szybują
		local szyb = gladko(SKRZ, SKRZ + 0.14, q)
		for nr, str in { 1, -1 } do -- 1: lewe dla patrzącego
			local R, O = ef.ramiona and ef.ramiona[nr], ef.lotki and ef.lotki[nr]
			if not R or not O then continue end
			if jest < 0.05 or q >= CZAS then R.CFrame, O.CFrame = DALEKO, DALEKO continue end
			local G = K * CF(str * 0.80 * sk, 0.34 * sk, 0.12 * sk) * (if str > 0 then CF() else KAT(0, pi, 0))
			local th1 = mix(rad(62), rad(4) + rad(24) * mach, szyb) * (1 - zloz) + rad(-6) * zloz
			local th2 = mix(rad(-150), rad(8) + rad(26) * sin(2 * pi * faza - 1.5), szyb) * (1 - zloz) + rad(4) * zloz
			local A = G * KAT(0, str * (rad(14) + rad(142) * zloz), 0) * KAT(0, 0, th1)
			local B = A * CF(RAMIE * pole, 0, 0) * KAT(0, str * (rad(8) - rad(160) * zloz), 0) * KAT(0, 0, th2)
			R.Size, R.CFrame = V3(bokS, bokS, bokS), A * CF(bokS / 2, 0, 0)
			O.Size, O.CFrame = R.Size, B * CF(bokS / 2, 0, str * 0.03)
		end
		-- wieniec: listki wyrastają od dołu dookoła książki, a przy otwarciu rozchodzą się dokładnie w wieniec z NotatnikEfekty i oddają mu miejsce
		local ode = q - CZAS
		if q > WIENIEC and ode < 0.72 then
			local e = s.e
			local plasko = CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM)
			local f = gladko(OTWIERA - 0.02, OTWIERA + 0.14, q)
			local U = (cf * plasko):Lerp(K * KAT(0, pi, 0), 1 - gladko(OTWIERA - 0.04, OTWIERA, q))
			for i = 1, 16 do
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local w = L.sprezyscie(clamp((q - WIENIEC - 0.036 * j) / 0.16, 0, 1))
				if w <= 0 then continue end
				local a = mix(-1.42 + 0.37 * j, -0.95 + 0.27 * j, f)
				local rx, ry = mix(0.89 * sk + 0.62, 3.05, f), mix(1.21 * sk + 0.46, 2.2, f)
				local wiekszy = mix(0.75 + 0.45 * sk, 1, f)
				local C = U * CF(str * cos(a) * rx, sin(a) * ry, mix(0.42, 0.3 + 0.08 * sin(2.4 * e + j), f))
				ef:_plytka(ef.otwP.n + i, C * KAT(0, 0, str * (a - 0.75 + 0.14 * sin(1.8 * e + 0.6 * j))), V3(mix(0.27, 0.20, f), mix(0.60, 0.52, f), 0.12) * (w * wiekszy), if j % 3 == 2 then CIEMNE else ZLOTO)
				if q < CZAS and f < 1 then ef:_plytka(50 + i, C * CF(str * 0.16, 0.22, 0.05) * KAT(0, 0, str * (a - 1.75)), V3(0.24, 0.52, 0.12) * (w * wiekszy * (1 - f)), if j % 2 == 0 then CIEMNE else RGB(196, 206, 84)) end -- druga strona gałązki, w ramce już jej nie ma
			end
		end
	end,
}
