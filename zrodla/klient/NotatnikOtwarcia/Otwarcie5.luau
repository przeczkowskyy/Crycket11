--!strict
-- MOLTEN NOTEBOOK: książka wystrzeliwuje w niebo, zapala się i spada jak meteor. Wbija się w ziemię, żarzy się w kraterze, a potem bucha pod nią lawa i wyrzuca ją prosto w łapki. Parzy! Kotek przerzuca ją z łapki do łapki.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze, wyjscie, sprezyscie = L.gladko, L.mix, L.los, L.klucze, L.wyjscie, L.sprezyscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, clamp, atan2, abs = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.clamp, math.atan2, math.abs
local Y = Vector3.yAxis
local PALI, SPADA, UDERZA, BUCHA, LAP1, LAP2, LAPIE, OTWIERA, CZAS = 0.24, 0.36, 0.54, 0.90, 1.11, 1.27, 1.43, 1.62, 1.80
local AZYMUT, SK = 128, 1.22 -- skąd patrzy kamera (0: zza kotka) i o ile większa jest książka do chwili, gdy trafia w łapki
local PLOMIEN = { L.E(RGB(255, 222, 110)), L.E(RGB(255, 168, 40)), L.E(RGB(250, 108, 20)), L.E(RGB(206, 54, 18)), L.E(RGB(110, 34, 28)) } -- od najgorętszego
local BAZALT = { RGB(84, 78, 100), RGB(66, 60, 79), RGB(104, 98, 122), RGB(56, 50, 68) }
local DYM, PARA = { L.E(RGB(176, 168, 182)), L.E(RGB(204, 198, 208)) }, RGB(246, 244, 250)
local OGON, RYS, FALA = 34, 18, 16 -- w puli: płomienie ogona, kawałki szczelin, kostki fali
local BRZEG, GRUD, PARY = 9, 13, 10 -- gładkie: skały na brzegu krateru, odłamki, para z łapek

---------------------------------------------------------------- pomocnicze
local function bok(s: any): number -- z której strony patrzy kamera; wybrane raz (1 z prawej kotka, −1 z lewej)
	if not s.otwBok then
		local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
		s.otwBok = if a.X - b.X < -0.5 then -1 else 1
	end
	return s.otwBok
end
local function przodem(p: Vector3, n: Vector3): CFrame -- książka w punkcie p, okładką w stronę n
	local z = -n.Unit
	local x = Y:Cross(z).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end
local function dlon(p: Vector3, palce: Vector3, wnetrze: Vector3): CFrame -- dłoń: środek, dokąd palce, dokąd poduszki
	local y = -palce.Unit
	local z = (wnetrze - y * wnetrze:Dot(y)).Unit
	return CFrame.fromMatrix(p + y * 0.30, y:Cross(z), y, z)
end
local function trzyma(s: any, K: CFrame, znak: number): CFrame -- łapka pod zamkniętą książką, tam gdzie w Notatnik.luau; znak: 1 prawa, −1 lewa
	return K * CF(if znak > 0 then -0.829 else 0.731, -0.724, s.m.grubP + 0.345) * KAT(0, 0, pi + rad(9) * znak)
end
local function naOkladke(s: any, q: number, K: CFrame, otw: number): CFrame -- lewa łapka po złapaniu: spod książki na brzeg okładki, a potem razem z nią na drugą stronę
	local cel = K * CF(s.m.SZER / 2 * (1 - otw), 0, 0) * KAT(0, -s.m.klO * otw, 0) * CF(-1.72, -0.724, -s.m.grub - 0.345) * KAT(pi, 0, rad(-9))
	if q >= OTWIERA then return cel end
	local w = gladko(LAPIE + 0.01, OTWIERA - 0.01, q)
	return trzyma(s, K, -1):Lerp(cel, w) + K:VectorToWorldSpace(V3(0, -1.1 * sin(pi * w), 0))
end
local function naKamere(b: number, wGore: number): Vector3 return V3(b * sin(rad(AZYMUT)), wGore, cos(rad(AZYMUT))) end -- kierunek od książki do kamery

---------------------------------------------------------------- tor książki (układ kotka)
local KRATER = V3(0.15, 0, -4.75)
local START = V3(-1.44, 1.03, 0.02) -- pod pachą; z grubsza, tylko dla ogona
local function szczyt(b: number): Vector3 return V3(-0.9 * b, 8.3, -5.9) end
local function wbita(b: number): CFrame return przodem(V3(KRATER.X * b, 1.30, KRATER.Z), naKamere(b, 0.30)) * KAT(0, 0, rad(-13) * b) end
local function lot(q: number, b: number, start: Vector3): Vector3
	local A = szczyt(b)
	if q < SPADA then -- rakietą w górę, na szczycie wisi
		local u = 1 - (1 - clamp((q - 0.05) / 0.27, 0, 1)) ^ 2.4
		local p1 = V3(-4.0, 3.6, -1.2)
		local ab, bc = start:Lerp(p1, u), p1:Lerp(A, u)
		return ab:Lerp(bc, u)
	end
	local u = clamp((q - SPADA) / (UDERZA - SPADA), 0, 1) ^ 2.1
	return A:Lerp(wbita(b).Position, u)
end
local function wLapie(b: number, nr: number): CFrame -- jak leży na łapce nr 1 (dalej od kamery, więc leci obok pyszczka) i nr 2
	local z = if nr == 1 then -b else b
	return przodem(V3(1.40 * z, 2.86, -3.15), V3(0.55 * b, 0.62, -0.55)) * KAT(0, 0, rad(12) * z)
end
local function skacze(q: number, b: number, strona: CFrame): (CFrame, number) -- od wybuchu lawy do złapania: krater → łapka → druga łapka → obie
	local od, cel, t0, t1, wys = wbita(b), wLapie(b, 1), BUCHA, LAP1, 2.3
	if q >= LAP2 then od, cel, t0, t1, wys = wLapie(b, 2), strona, LAP2, LAPIE, 0.75
	elseif q >= LAP1 then od, cel, t0, t1, wys = wLapie(b, 1), wLapie(b, 2), LAP1, LAP2, 0.95 end
	local ugina = if t0 == BUCHA then 0 else 0.035
	local u = clamp((q - t0 - ugina) / (t1 - t0 - ugina), 0, 1)
	local dol = if ugina > 0 and q < t0 + 2 * ugina then -0.26 * sin(pi * clamp((q - t0) / (2 * ugina), 0, 1)) else 0
	local p = od.Position:Lerp(cel.Position, u) + Y * (4 * wys * u * (1 - u) + dol)
	local R = od.Rotation:Lerp(cel.Rotation, gladko(0, 1, u))
	if t0 == BUCHA then R = R * KAT(2 * pi * u, 0, 0) end -- koziołek
	return R + p, u
end

---------------------------------------------------------------- kamera: { sekunda, na co patrzy x, y, z, obrót dookoła kotka, wysokość (stopnie), odległość, kąt }
local function kamera(s: any, q: number): any
	local b = bok(s)
	local a, c = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - c
	local az = b * AZYMUT + (math.deg(atan2(d.X, d.Z)) - b * AZYMUT + 180) % 360 - 180 -- krótszą drogą
	local T: { any } = {
		{ 0, c.X, c.Y, c.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] },
		{ 0.34, 0, 5.7, -2.8, b * (AZYMUT - 8), 1, 12.2, 56 },
		{ 0.45, 0, 4.9, -2.9, b * (AZYMUT - 3), 2, 10.8, 54 },
		{ UDERZA, 0, 3.1, -2.9, b * AZYMUT, 5, 9.3, 52 },
		{ UDERZA + 0.12, 0, 3.0, -2.8, b * (AZYMUT + 1), 7, 10.0, 54 },
		{ BUCHA - 0.02, 0, 2.8, -2.9, b * (AZYMUT + 4), 7, 8.8, 49 },
		{ BUCHA + 0.13, 0, 3.4, -2.7, b * (AZYMUT + 2), 7, 9.9, 53 },
		{ LAP2, 0, 3.5, -2.5, b * (AZYMUT - 12), 11, 8.5, 50 },
		{ CZAS - 0.08, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
	}
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local x = q - UDERZA
	local trz = if x > 0 then 0.34 * exp(-8 * x) * sin(46 * x) else 0
	local cel, e, k = V3(w[2], w[3] + trz, w[4]), rad(w[6]), rad(w[5])
	return { cel + V3(sin(k) * cos(e), sin(e), cos(k) * cos(e)) * w[7], cel, w[8], 1 - gladko(CZAS - 0.30, CZAS, q) }
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	kostek = { plastik = BRZEG + GRUD + PARY + 1 },
	chwile = { { 0.03, "budzi" }, { PALI, "zapala" }, { SPADA, "meteor" }, { UDERZA, "uderza" }, { BUCHA, "lawa" }, { LAP1, "parzy", 1 }, { LAP2, "parzy", 2 }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local start: CFrame, strona: CFrame = o.start, o.strona
		local r: any = { lapy = gladko(0.08, 0.30, q), niesie = 1 - gladko(0.03, 0.10, q) }
		if q < LAPIE then
			r.otw = 0
			local W = wbita(b)
			if q < UDERZA then
				local p = lot(q, b, start.Position)
				local u = gladko(0.05, 0.30, q)
				local wir = if q < SPADA then 2 * pi * gladko(0.05, 0.34, q) else 0
				local dr = gladko(0.22, 0.30, q) * (1 - gladko(SPADA, SPADA + 0.05, q))
				r.srodek = start.Rotation:Lerp(W.Rotation, u) * KAT(0, wir, rad(7) * dr * sin(80 * q)) + p + V3(0.08 * dr * sin(97 * q), 0.07 * dr * sin(71 * q), 0)
				r.sk = mix(o.skala0, SK, u)
			elseif q < BUCHA then -- tkwi w ziemi: po uderzeniu drży jak wbity nóż, przed wybuchem zaczyna podskakiwać
				local x = q - UDERZA
				local gr = gladko(0.74, BUCHA, q)
				r.srodek = W * CF(0, 0.05 * gr * abs(sin(48 * q)), 0) * KAT(0, 0, rad(9) * exp(-9 * x) * sin(44 * x) + rad(2.2) * gr * sin(67 * q))
				r.sk = SK
			else
				r.srodek = skacze(q, b, strona)
				r.sk = mix(SK, 1, gladko(BUCHA + 0.05, LAP1, q))
			end
		elseif q < OTWIERA then
			r.otw = 0.12 * gladko(LAPIE + 0.08, OTWIERA, q) * abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		-- kotek: patrzy w niebo, podmuch go podrzuca, potem zagląda do krateru, a z gorącą książką przebiera łapkami
		local x, y = q - UDERZA, q - BUCHA
		local pod = gladko(0, 0.07, x) * (1 - gladko(0.18, 0.30, x))
		local zagl = gladko(0.80, 0.89, q) * (1 - gladko(0, 0.06, y))
		local pod2 = gladko(0, 0.07, y) * (1 - gladko(0.12, 0.22, y))
		r.skok = 0.95 * sin(pi * clamp((x - 0.01) / 0.27, 0, 1)) + 0.24 * sin(pi * clamp(y / 0.18, 0, 1)) + 0.24 * sin(pi * clamp((q - LAP1) / 0.15, 0, 1)) + 0.24 * sin(pi * clamp((q - LAP2) / 0.15, 0, 1))
		r.kuca = 0.16 * gladko(SPADA, UDERZA, q) * (1 - gladko(0, 0.04, x)) + 0.20 * gladko(0.26, 0.30, x) * (1 - gladko(0.32, 0.44, x))
		r.sklon = -6 * gladko(0.12, 0.30, q) * (1 - gladko(SPADA, UDERZA, q)) - 20 * pod + 12 * zagl - 14 * pod2
		r.strach = 0.35 * gladko(SPADA, UDERZA, q) * (1 - gladko(0.40, 0.55, x)) + 0.9 * max(pod, pod2) + 0.75 * gladko(LAP1, LAP1 + 0.03, q) * (1 - gladko(LAPIE, LAPIE + 0.08, q))
		r.radosc = gladko(LAPIE + 0.02, LAPIE + 0.12, q) * (1 - gladko(OTWIERA, CZAS, q))
		local wzrok = 38 * gladko(0.06, 0.24, q)
		wzrok = mix(wzrok, -14, gladko(SPADA + 0.04, UDERZA, q))
		wzrok = mix(wzrok, -34, zagl)
		wzrok = mix(wzrok, 8, gladko(0, 0.10, y))
		wzrok = mix(wzrok, -20.5, gladko(LAP2, LAPIE + 0.02, q))
		local obrot = b * 13 * gladko(LAP1 - 0.06, LAP1, q) -- głowa śmiga za książką: na jedną łapkę, na drugą
		obrot = mix(mix(obrot, -b * 13, gladko(LAP1 + 0.04, LAP2, q)), 0, gladko(LAP2 + 0.03, LAPIE, q))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon, obrot }
		-- łapki: opuszczone → zasłaniają pyszczek → wystawione, każda parzy się po kolei
		if q < LAPIE then
			local wraca = gladko(LAP2 + 0.05, LAPIE - 0.03, q)
			local oslona = max(pod, 0.8 * pod2)
			local wyst = gladko(BUCHA + 0.07, LAP1 - 0.03, q)
			for _, z in { 1, -1 } do
				local t = if z == b then LAP2 else LAP1
				local x2 = q - t
				local rzut = if x2 > -0.05 and x2 < 0.16 then -0.24 * sin(pi * clamp(x2 / 0.07, 0, 1)) + 0.42 * sin(pi * clamp((x2 - 0.05) / 0.11, 0, 1)) else 0
				local macha = gladko(0.09, 0.13, x2) * (1 - gladko(0.26, 0.34, x2)) * 0.22 * sin(85 * q) -- otrzepuje sparzoną
				local luz = V3((1.95 + 0.1 * sin(5 * q)) * z, 2.05 + r.skok * 0.8, -0.95)
				local gora = V3(1.15 * z, 4.25 + r.skok, -1.95)
				local taca = V3(1.52 * z + macha, 2.16 + rzut, -3.0)
				local H = dlon(luz:Lerp(gora, oslona):Lerp(taca, wyst), V3(0.3 * z, -0.5, -0.7):Lerp(V3(-0.2 * z, 1, 0), oslona):Lerp(V3(-0.15 * z, 0.18, -1), wyst), V3(-1 * z, 0, 0.2):Lerp(V3(0, 0.2, -1), oslona):Lerp(V3(0, 1, 0.1), wyst)):Lerp(trzyma(s, strona, z), wraca)
				if z > 0 then r.prawa = H else r.lewa = H end
			end
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		local b, P = bok(s), ef.otwP.p
		local x, y = q - UDERZA, q - BUCHA
		local KR = V3(KRATER.X * b, 0, KRATER.Z)
		---------------------------------------------------------------- ogon meteoru: płomienie zostają tam, gdzie przeleciała książka, stygną i maleją
		if x < 0.30 then
			for i = 1, OGON do
				local t0 = if i <= 10 then 0.07 + 0.019 * i else SPADA - 0.08 + (UDERZA - SPADA + 0.08) * ((i - 10) / (OGON - 10)) ^ 0.75
				local t = q - t0
				local zyje = 0.16 + 0.12 * los(i, 1)
				if t <= 0 or t >= zyje then continue end
				local u = t / zyje
				local p = lot(t0, b, START) + V3((los(i, 2) - 0.5) * 1.5, (los(i, 3) - 0.3) * 1.3, (los(i, 4) - 0.5) * 1.5) + Y * (2.2 * t) - naKamere(b, 0) * (if i > 10 then 0.7 else 0)
				local g = (if i <= 10 then 0.55 else 0.92) * (0.65 + 0.6 * los(i, 5)) * (1 - u) ^ 0.8
				ef:_kostka(i, cf * CF(p) * KAT(5 * t + i, 4 * t, 0), g, PLOMIEN[clamp((if i % 3 == 0 then 1 else 2) + (3.8 * u) // 1, 1, 5)])
			end
			if q > PALI and x < 0 then -- płaszcz ognia dookoła okładki: język za językiem, z tyłu i po bokach, okładka zostaje widoczna
				local K = cf * CF(s.gdzie) * (cf:Inverse() * s.zawias).Rotation
				local sil = gladko(PALI, SPADA, q)
				for i = 1, 14 do
					local a = 2 * pi * (i + 0.5) / 14
					local f = (3.1 * q + los(i, 6)) % 0.33 / 0.33
					local e = max(abs(cos(a)) / 0.95, abs(sin(a)) / 1.28)
					ef:_plytka(OGON + i, K * CF(cos(a) / e * s.sk * (1 + 0.16 * f), sin(a) / e * s.sk * (1 + 0.16 * f) + 0.7 * f, 0.10) * KAT(0, 0, a), V3(0.66, 0.60, 0.40) * (sil * (1 - 0.7 * f)), PLOMIEN[1 + (3.4 * f) // 1])
				end
			end
		end
		if x < 0 then return end
		---------------------------------------------------------------- krater: dziura, żar w środku, skały na brzegu, szczeliny z lawą
		local zamyka = 1 - gladko(1.20, 1.36, q)
		local zar = 0.80 + 0.12 * sin(9 * x) + 0.5 * gladko(0.76, BUCHA, q) * (1 - gladko(0.1, 0.4, y))
		if zamyka > 0.02 then
			local w = wyjscie(clamp(x / 0.10, 0, 1), 3) * zamyka
			ef:_plytka(P + BRZEG + GRUD + PARY + 1, cf * CF(KR.X, 0.03, KR.Z) * KAT(0, 0.3, 0), V3(3.3 * w, 0.06, 2.9 * w), BAZALT[4])
			ef:_plytka(79, cf * CF(KR.X, 0.06, KR.Z) * KAT(0, 0.3, 0), V3(2.35 * w * zar, 0.06, 2.0 * w * zar), PLOMIEN[3])
			ef:_plytka(80, cf * CF(KR.X, 0.09, KR.Z) * KAT(0, 0.9, 0), V3(1.5 * w * zar, 0.06, 1.3 * w * zar), PLOMIEN[2])
			for i = 1, BRZEG do
				local a = 2 * pi * (i + 0.3 * los(i, 11)) / BRZEG
				local w2 = sprezyscie(clamp((x - 0.012 * (i % 3)) / 0.13, 0, 1)) * zamyka
				local kuK = max(0, sin(-a) * b * 0.79 - cos(a) * -0.62) -- skały od strony kamery są niskie, żeby było widać książkę
				local roz = V3(0.95 + 0.4 * los(i, 12), (0.95 + 0.5 * los(i, 13)) * (1 - 0.5 * kuK), 0.42)
				ef:_plytka(P + i, cf * CF(KR.X, 0, KR.Z) * KAT(0, a, 0) * CF(0, 0.22 * w2, -(1.35 + 0.35 * w2)) * KAT(rad(-52), 0, 0.3 * (los(i, 14) - 0.5)), roz * w2, BAZALT[i % 3 + 1])
			end
			for i = 1, RYS / 3 do
				local a = 2 * pi * (i + 0.35 * los(i, 15)) / (RYS / 3)
				local p = V3(cos(a) * 1.6, 0, sin(a) * 1.6)
				for j = 1, 3 do
					local ros = clamp((x - 0.02 - 0.035 * (j - 1)) / 0.045, 0, 1)
					local a2 = a + (if (i + j) % 2 == 0 then 0.55 else -0.55) * (0.6 + 0.6 * los(3 * i + j, 16))
					local dl = (1.25 - 0.18 * j) * (0.8 + 0.4 * los(3 * i + j, 17))
					local d = V3(cos(a2), 0, sin(a2)) * (dl * ros)
					if ros > 0 then
						local g = (0.42 - 0.08 * j) * zar * zamyka
						ef:_plytka(OGON + 14 + 3 * (i - 1) + j, cf * CF(KR + p + d / 2 + Y * 0.05) * KAT(0, -a2, 0), V3(dl * ros + 0.14, 0.09, g), PLOMIEN[if zar > 1 then 1 elseif j == 3 then 3 else 2])
					end
					p += d
				end
			end
		end
		-- fala: kwadratowy pierścień żaru po ziemi
		local u = x / 0.34
		if u < 1 then
			local rr = 1.2 + 4.8 * wyjscie(u, 2.5)
			for i = 1, FALA do
				local w, m = (i - 1) // 4, ((i - 1) % 4 + 0.5) / 2 - 1
				local p = (if w == 0 then V3(m, 0, 1) elseif w == 1 then V3(1, 0, -m) elseif w == 2 then V3(-m, 0, -1) else V3(-1, 0, m)) * rr
				ef:_kostka(if i <= 10 then 68 + i else i - 10, cf * CF(KR + p + Y * (0.25 + 0.5 * sin(pi * u))) * KAT(0, 0.6 * u, 0), 0.62 * (1 - u) ^ 0.7, PLOMIEN[if u < 0.2 then 1 elseif u < 0.6 then 2 else 3])
			end
		end
		-- odłamki skał
		for i = 1, GRUD do
			local zyje = 0.24 + 0.12 * los(i, 21)
			if x >= zyje then continue end
			local a = 2 * pi * (i + 0.6 * los(i, 22)) / GRUD
			local v = V3(cos(a) * (4 + 5 * los(i, 23)), 8 + 7 * los(i, 24), sin(a) * (3 + 4 * los(i, 25)))
			local p = KR + V3(cos(a), 0.3, sin(a)) + v * x - Y * (21 * x * x)
			local g = (0.34 + 0.42 * los(i, 26)) * (1 - (x / zyje) ^ 4)
			ef:_kostka(P + BRZEG + i, cf * CF(p.X, max(p.Y, g / 2), p.Z) * KAT(9 * x + i, 7 * x, 0), g, BAZALT[i % 4 + 1])
		end
		-- dym i żarki nad wbitą książką
		if y < 0.05 then
			for i = 1, 8 do
				local f = (x * 1.9 + i / 8) % 1
				if x * 1.9 + i / 8 < 1 then continue end
				local p = KR - naKamere(b, 0) * 0.75 + V3((los(i, 31) - 0.5) * 1.2 + 0.3 * sin(5 * f + i), 2.0 + 3.0 * f, (los(i, 32) - 0.5) * 1.0)
				ef:_kostka(OGON + i, cf * CF(p) * KAT(2 * f + i, 3 * f, 0), (0.26 + 0.44 * f) * (1 - gladko(0.72, 1, f)) * min(1, 8 * f) * (1 - gladko(-0.05, 0.05, y)), DYM[i % 2 + 1])
			end
		end
		---------------------------------------------------------------- lawa bucha i wyrzuca książkę
		if y > -0.03 and y < 0.34 then -- szybki słup: podnosi książkę i zaraz opada, żeby nie zasłaniać łapek
			for i = 1, 26 do
				local t = y + 0.03 - 0.0022 * i
				local zyje = 0.17 + 0.10 * los(i, 41)
				if t <= 0 or t >= zyje then continue end
				local a = 2 * pi * los(i, 42)
				local wz = 0.6 + 5.0 * los(i, 43) ^ 2
				local p = KR + V3(cos(a) * (0.35 + wz * t), 0.3 + (7 + 23 * (i % 13 / 12) ^ 0.8) * t - 76 * t * t, sin(a) * (0.35 + wz * t))
				local g = (0.46 + 0.44 * los(i, 45)) * (1 - (t / zyje) ^ 2.5)
				ef:_kostka(4 + i, cf * CF(p.X, max(p.Y, g / 2), p.Z) * KAT(7 * t + i, 5 * t, 0), g, PLOMIEN[clamp(1 + (3.6 * t / zyje) // 1, 1, 4)])
			end
		end
		---------------------------------------------------------------- gorące! płomyki i para, gdy książka dotyka łapki
		for nr, t0 in { LAP1, LAP2, LAPIE } do
			local t = q - t0
			if t <= 0 or t >= 0.30 then continue end
			local z = if nr == 1 then -b elseif nr == 2 then b else 0
			local C = if nr == 3 then V3(0, 3.7, -3.6) else V3(1.46 * z, 2.5, -3.1)
			for i = 1, 6 do
				local f = t / (0.20 + 0.10 * los(i + 6 * nr, 51))
				if f >= 1 then continue end
				local a = 2 * pi * (i + 0.5 * los(i, 52)) / 6
				ef:_kostka(30 + 6 * (nr - 1) + i, cf * CF(C + V3(cos(a) * (0.75 + 0.9 * f), 1.3 * f, sin(a) * (0.75 + 0.7 * f))) * KAT(4 * f, i, 0), (0.30 + 0.12 * los(i, 53)) * (1 - f) ^ 0.7, PLOMIEN[1 + (2.9 * f) // 1])
			end
			if nr < 3 then
				for i = 1, PARY / 2 do
					local f = clamp((t - 0.02 * i) / 0.24, 0, 1)
					if f <= 0 or f >= 1 then continue end
					ef:_kostka(P + BRZEG + GRUD + (PARY / 2) * (nr - 1) + i, cf * CF(C + V3((i - 3) * 0.32, -0.1 + 1.9 * f, 0.15 * sin(9 * f + i))) * KAT(2 * f, i, 0), 0.36 * sin(pi * f) ^ 0.7, PARA)
				end
			end
		end
	end,
}
