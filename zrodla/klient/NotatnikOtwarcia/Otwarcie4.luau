--!strict
-- PEARL NOTEBOOK: książka odpływa spod pachy w wielkiej bańce i kołysze się nad kotkiem. Kotek podskakuje, dotyka jej jednym pazurkiem, bańka drży i pęka w koronę kropel, a książka plaska w łapki.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze, wyjscie, sprezyscie = L.gladko, L.mix, L.los, L.klucze, L.wyjscie, L.sprezyscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, clamp, atan2 = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.clamp, math.atan2
local Y = Vector3.yAxis
local DOTYK, PEKA, LAPIE, OTWIERA, CZAS = 0.98, 1.06, 1.42, 1.62, 1.80
local AZYMUT, SK, PROMIEN = 126, 1.20, 2.10 -- skąd patrzy kamera (0: zza kotka), o ile większa jest książka w bańce, promień bańki
local DALEKO = CF(0, 4000, 0)
local WODA = { L.E(RGB(86, 226, 214)), L.E(RGB(168, 242, 238)), L.E(RGB(240, 254, 255)), L.E(RGB(140, 206, 255)) }
local KORONA = 12 -- ile zębów ma korona kropel
local BANKI = { { 2.0, 3.0, 5.4 }, { -1.0, 2.6, 6.8 }, { -2.5, -5.8, 5.2 }, { 0.5, -8.0, 3.6 }, { -3.6, -4.4, 7.4 }, { 1.4, -6.6, 2.4 } } -- małe bańki: gdzie (x, z) i jak szybko lecą; żadna nie zasłania pazurka ani okładki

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
local function doKamery(s: any, p: Vector3): CFrame -- tablica w punkcie p, przodem (+Z) do kamery
	local gz = (s.kamP - p).Unit
	local gx = Y:Cross(gz).Unit
	return CFrame.fromMatrix(p, gx, gz:Cross(gx), gz)
end
local function wisi(q: number, b: number): CFrame -- książka kołysze się w bańce
	local p = V3(0.25 * b + 0.16 * sin(3.4 * q), 6.30 + 0.16 * sin(5.2 * q + 0.6), -4.95)
	local pch = 0.22 * gladko(DOTYK, PEKA, q) -- pazurek lekko ją odpycha
	return przodem(p + V3(-0.05 * b, 0.8, -0.5) * pch, V3(b * sin(rad(AZYMUT + 9 * sin(3.8 * q))), 0.05, cos(rad(AZYMUT + 9 * sin(3.8 * q))))) * KAT(0, 0, rad(8) * sin(4.3 * q + 1))
end
local PCHA = V3(-0.5, -2.3, 2.3) -- skąd kotek sięga do bańki (od jej środka): dalszą łapką, od dołu, więc widać i pyszczek, i pazurek
local function pazur(q: number, b: number): (Vector3, Vector3) -- środek dłoni i kierunek palca
	local kier = V3(PCHA.X * b, PCHA.Y, PCHA.Z).Unit
	local luz = mix(1.5, 0, gladko(0.74, DOTYK, q)) - 0.26 * gladko(DOTYK, PEKA, q)
	return wisi(q, b).Position + kier * (PROMIEN + 0.90 + luz), -kier
end

---------------------------------------------------------------- kamera: { sekunda, na co patrzy x, y, z, obrót dookoła kotka, wysokość (stopnie), odległość, kąt }
local function kamera(s: any, q: number): any
	local b = bok(s)
	local a, c = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - c
	local az = b * AZYMUT + (math.deg(atan2(d.X, d.Z)) - b * AZYMUT + 180) % 360 - 180 -- krótszą drogą
	local T: { any } = {
		{ 0, c.X, c.Y, c.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] },
		{ 0.44, 0, 5.45, -2.60, b * AZYMUT, 2, 9.6, 50 },
		{ PEKA - 0.02, 0, 5.62, -2.80, b * (AZYMUT + 3), 1, 8.8, 48 },
		{ PEKA + 0.12, 0, 5.35, -2.65, b * (AZYMUT - 2), 4, 9.3, 53 },
		{ LAPIE - 0.06, 0, 4.60, -2.60, b * 86, 22, 8.7, 51 },
		{ CZAS - 0.08, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
	}
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local cel, e, k = V3(w[2], w[3], w[4]), rad(w[6]), rad(w[5])
	return { cel + V3(sin(k) * cos(e), sin(e), cos(k) * cos(e)) * w[7], cel, w[8], 1 - gladko(CZAS - 0.30, CZAS, q) }
end

---------------------------------------------------------------- bańki: obręcz z pikseli mieni się jak mydło, w środku same odblaski
local TECZA = { L.E(RGB(236, 254, 255)), L.E(RGB(150, 240, 236)), L.E(RGB(150, 206, 255)), L.E(RGB(206, 186, 255)), L.E(RGB(255, 190, 232)), L.E(RGB(255, 232, 206)) }
local function banka(n: number, gruba: number)
	return L.plaskorzezba(n, 0.5, function(px, py)
		local r, a = 2 * (px * px + py * py) ^ 0.5, math.deg(atan2(py, px)) % 360
		local piks = 2 / n
		if r <= 1 and r > 1 - gruba * piks then return TECZA[(a + 40) // 34 % 6 + 1], 0.012 end
		if n < 16 then return if px < -0.12 and px > -0.30 and py > 0.12 and py < 0.30 then TECZA[1] else nil, 0.012 end
		if r > 0.74 and r < 0.74 + 1.5 * piks and a > 108 and a < 160 then return TECZA[1], 0.012 end -- duży odblask u góry
		if r > 0.72 and r < 0.72 + 1.9 * piks and a > 84 and a < 95 then return TECZA[1], 0.012 end
		if r > 0.80 and r < 0.80 + 1.1 * piks and a > 292 and a < 344 then return TECZA[if a > 318 then 5 else 4], 0.012 end -- różowy u dołu
		return nil, 0
	end)
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	wzory = { { "bankaO4", { { "banka duza", function() return banka(30, 1.5) end } }, 0 }, { "bankiO4", { { "banka mala", function() return banka(11, 1.2) end } }, #BANKI } },
	chwile = { { 0.03, "budzi" }, { 0.12, "banka" }, { DOTYK, "pazurek" }, { PEKA, "peka_banka" }, { PEKA + 0.10, "pyk", 1 }, { PEKA + 0.17, "pyk", 2 }, { PEKA + 0.24, "pyk", 3 }, { LAPIE, "lapie" }, { LAPIE, "plask" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local start: CFrame, strona: CFrame = o.start, o.strona
		local r: any = { lapy = gladko(0.10, 0.40, q), niesie = 1 - gladko(0.04, 0.20, q) }
		local x = q - PEKA
		if q < LAPIE then
			r.otw = 0
			local K = wisi(min(q, PEKA), b)
			if x < 0 then -- odpływa spod pachy, jakby nic nie ważyła
				local u = gladko(0.05, 0.50, q)
				local p0, p1, p2 = start.Position, V3(-3.9, 1.6, -0.9), V3(-3.2, 7.4, -3.4)
				local ab, bc, cd = p0:Lerp(p1, u), p1:Lerp(p2, u), p2:Lerp(K.Position, u)
				r.srodek = if u < 1 then start.Rotation:Lerp(K.Rotation, u) + ab:Lerp(bc, u):Lerp(bc:Lerp(cd, u), u) else K
				r.sk = mix(o.skala0, SK, u)
			else -- bez bańki przez mgnienie wisi, a potem spada na płask
				local u = clamp((x - 0.06) / (LAPIE - PEKA - 0.06), 0, 1)
				r.srodek = K.Rotation:Lerp(strona.Rotation, gladko(0, 0.9, u)) + K.Position:Lerp(strona.Position, u ^ 1.9)
				r.sk = mix(SK, 1, gladko(0.1, 1, u))
			end
		elseif q < OTWIERA then
			r.otw = 0.12 * gladko(LAPIE + 0.08, OTWIERA, q) * math.abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		-- kotek zadziera głowę, przysiada, podskakuje z wyciągniętym pazurkiem; po pęknięciu kuli się pod kroplami
		local pada = gladko(0.02, 0.09, x) * (1 - gladko(0.16, 0.32, x))
		r.kuca = 0.26 * gladko(0.74, 0.84, q) * (1 - gladko(0.86, 0.94, q)) + 0.28 * pada
		r.skok = 0.62 * sin(pi * clamp((q - 0.87) / 0.32, 0, 1))
		r.sklon = -6 * gladko(0.2, 0.5, q) * (1 - gladko(0.72, 0.86, q)) + 11 * gladko(0.84, DOTYK, q) * (1 - gladko(0, 0.07, x)) - 9 * pada
		r.strach = 0.95 * pada
		r.radosc = gladko(LAPIE - 0.05, LAPIE + 0.06, q) * (1 - gladko(OTWIERA, CZAS, q))
		local wzrok = mix(0, 30, gladko(0.12, 0.44, q))
		wzrok = mix(wzrok, 8, pada)
		wzrok = mix(wzrok, -20.5, gladko(PEKA + 0.18, LAPIE + 0.02, q))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon, -b * 9 * gladko(0.2, 0.44, q) * (1 - gladko(PEKA, LAPIE, q)) }
		if q < LAPIE then
			local wraca = gladko(PEKA + 0.15, LAPIE - 0.04, q)
			local sieg = gladko(0.66, 0.86, q)
			local p, kier = pazur(min(q, PEKA), b)
			local H1 = dlon(V3(-1.75 * b, 2.75 + 0.1 * sin(6 * q), -1.75):Lerp(p, sieg), V3(0.5 * b, 0.9, -0.5):Lerp(kier, sieg), V3(0.4 * b, 0.1, -1):Lerp(V3(0.3 * b, 0.6, -1), sieg)) -- łapka z pazurkiem
			local H2 = dlon(V3(1.75 * b, 2.75 - 0.1 * sin(6 * q) + r.skok * 0.8, -1.65):Lerp(V3(2.75 * b, 2.7 + r.skok, 0.3), sieg), V3(-0.5 * b, 0.9, -0.5):Lerp(V3(1 * b, 0.1, 0.1), sieg), V3(-0.4 * b, 0.1, -1):Lerp(V3(0, -1, -0.2), sieg)) -- druga łapie równowagę
			H1, H2 = H1:Lerp(dlon(V3(-1.25 * b, 4.9, -1.9), V3(0.3 * b, 1, 0.1), V3(0, 0.2, -1)), pada * (1 - wraca)), H2:Lerp(dlon(V3(1.35 * b, 4.7, -1.5), V3(-0.3 * b, 1, 0.1), V3(0, 0.2, -1)), pada * (1 - wraca)) -- zasłania się przed kroplami
			r.prawa = (if b > 0 then H2 else H1):Lerp(trzyma(s, strona, 1), wraca)
			r.lewa = (if b > 0 then H1 else H2):Lerp(trzyma(s, strona, -1), wraca)
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		local b = bok(s)
		local x = q - PEKA
		local C = cf * wisi(PEKA, b).Position -- środek bańki w chwili pęknięcia
		---------------------------------------------------------------- wielka bańka: rośnie razem z odpływającą książką, faluje, a pod pazurkiem drży i ugina się
		local duza = ef.bankaO4
		local dr = gladko(DOTYK, DOTYK + 0.02, q)
		if duza then
			if x >= 0 or q < 0.08 then
				duza.CFrame = DALEKO
			else
				local g = 2 * PROMIEN * sprezyscie(clamp((q - 0.08) / 0.36, 0, 1))
				local f = 0.045 * sin(9 * q) + dr * (0.05 * sin(70 * q) - 0.05)
				local M = cf * s.gdzie
				local E = doKamery(s, M) * KAT(0, 0, 0.22 * sin(2.3 * q))
				duza.Size = V3(g * (1 + f), g * (1 - f), g)
				duza.CFrame = E
			end
		end
		---------------------------------------------------------------- małe bańki lecą w górę dookoła kotka; po dużej pękają jedna po drugiej
		for i, m in ef.bankiO4 or {} do
			local t0 = 0.10 + 0.07 * i
			local koniec = PEKA + 0.10 + 0.035 * (i - 1)
			local t = min(q, koniec) - t0
			local k = BANKI[i]
			local p = cf * V3(k[1] * b, 0.4 + k[3] * max(0, t), k[2]) + cf.XVector * (0.30 * sin(7 * min(q, koniec) + 2 * i))
			if t <= 0 or q >= koniec then
				m.CFrame = DALEKO
				local y = (q - koniec) / 0.16
				if y > 0 and y < 1 then -- pyk
					local E = doKamery(s, p)
					for j = 1, 4 do ef:_kostka(55 + 4 * (i - 1) % 20 + j - 1, E * KAT(0, 0, j * pi / 2 + i) * CF(0.35 + 0.5 * y, 0, 0), 0.17 * (1 - y), WODA[j % 3 + 1]) end
				end
			else
				local g = (0.62 + 0.55 * los(i, 3)) * sprezyscie(min(1, t / 0.16))
				m.Size = V3(g, g, g)
				m.CFrame = doKamery(s, p)
			end
		end
		---------------------------------------------------------------- pazurek
		if q > 0.70 and x < 0.05 then
			local p, kier = pazur(min(q, PEKA), b)
			local w = gladko(0.70, 0.82, q) * (1 - gladko(0, 0.05, x))
			local od, cel = cf * (p + kier * 0.28), cf * (p + kier * 0.86)
			ef:_plytka(80, CFrame.lookAt((od + cel) / 2, cel), V3(0.21 * w, 0.21 * w, 0.62 * w), WODA[3])
			ef:_plytka(81, CFrame.lookAt(cel, cel + (cel - od)), V3(0.13 * w, 0.13 * w, 0.30 * w), WODA[3])
			if q > DOTYK then -- iskierka w miejscu dotknięcia
				local E = doKamery(s, cel)
				local g = sin(pi * clamp((q - DOTYK) / 0.08, 0, 1))
				ef:_plytka(78, E, V3(1.1 * g, 0.13 * g, 0.1), WODA[3])
				ef:_plytka(79, E, V3(0.13 * g, 1.1 * g, 0.1), WODA[3])
			end
		end
		if x < 0 then return end
		---------------------------------------------------------------- pęka: obręcz rozrywa się na kostki, a woda strzela na boki i w górę jak korona
		if x < 0.13 then
			local y = x / 0.13
			local E = doKamery(s, C)
			for i = 1, 18 do
				local a = 2 * pi * i / 18
				ef:_plytka(i, E * KAT(0, 0, a) * CF(PROMIEN * (1 + 0.32 * wyjscie(y, 2)), 0, 0), V3(0.16, 0.42, 0.16) * (1 - y ^ 2), TECZA[i % 6 + 1])
			end
		end
		local y = x / 0.46
		if y < 1 then
			local pr = 1.0 + 2.3 * wyjscie(y, 2.2)
			local wys = 1.75 * sin(pi * min(1, 0.10 + 0.95 * y)) ^ 0.75 * (1 - 0.35 * y)
			local dol = -1.55 - 12 * x * x
			local szer = 2 * pi * pr / KORONA
			for i = 1, KORONA do
				local a = 2 * pi * (i - 1) / KORONA
				local M = CF(C) * cf.Rotation * KAT(0, a, 0) * CF(0, dol, -pr) * KAT(rad(-24), 0, 0) -- −Z na zewnątrz, zęby odchylają się na boki
				local g = 1 - y ^ 3
				local dl = wys * (0.8 + 0.35 * los(i, 5)) * (if i % 2 == 0 then 1 else 0.72)
				ef:_plytka(18 + i, M * CF(0, 0.20 * wys, 0), V3(szer * 1.06 * g, 0.42 * wys + 0.05, 0.20 * g), if i % 2 == 0 then WODA[1] else WODA[4])
				ef:_plytka(30 + i, M * CF(0, 0.40 * wys + dl / 2, 0), V3(0.40 * g, dl + 0.05, 0.22 * g), WODA[2])
				local lot = wyjscie(y, 2)
				ef:_kostka(42 + i, M * CF(0, 0.40 * wys + dl + 0.25 + 1.5 * lot, -0.5 * lot) * KAT(3 * y, 0, pi / 4), 0.36 * (1 - y ^ 2.5), WODA[3])
			end
		end
		---------------------------------------------------------------- plask: krople spod książki
		local z = (q - LAPIE) / 0.30
		if z > 0 and z < 1 then
			local t = 0.30 * z
			for i = 1, 12 do
				local a = 2 * pi * (i + 0.5 * los(i, 7)) / 12
				local v = V3(cos(a) * (4 + 2 * los(i, 8)), 3 + 2.5 * los(i, 9), sin(a) * (3 + 2 * los(i, 8)))
				ef:_kostka(i, cf * CF(V3(1.05 * cos(a), 4.0, -3.66 + 1.0 * sin(a)) + v * t - Y * (15 * t * t)) * KAT(8 * t, i, 0), (0.24 + 0.14 * los(i, 10)) * (1 - z ^ 2), WODA[i % 3 + 1])
			end
		end
	end,
}
