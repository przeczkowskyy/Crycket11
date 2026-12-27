--!strict
-- Frozen Notebook: zeszyt w locie obrasta bryłą lodu. Kotek stuka: puk, puk, chucha i PUK. Rysy zapalają się zorzą, bryła pęka na klocki, a zorza rozkłada się po bokach książki jak skrzydła i zostaje jako ramka stron.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, abs, rad, floor, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.abs, math.rad, math.floor, math.clamp
local Y = Vector3.yAxis
local CZAS, OTWIERA, LAPIE = 2.0, 1.83, 1.66
local ZAMARZA, PUK, PEKA = 0.46, { 0.70, 0.94, 1.27 }, 1.35 -- bryła gotowa; trzy stuknięcia; lód strzela
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local SK = 1.32 -- książka w lodzie jest większa, żeby na telefonie było ją widać
local LOD = { RGB(196, 236, 255), RGB(140, 206, 250), RGB(98, 172, 238), RGB(238, 250, 255), RGB(255, 255, 255) }
local ZORZA = { RGB(120, 246, 214), RGB(110, 214, 255), RGB(170, 150, 255), RGB(236, 250, 255) } -- te same barwy ma ramka tego notatnika (TEMATY w NotatnikEfekty)
local GRANAT = RGB(34, 74, 160)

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
	return dlon(b * V3(-znak * (0.89 * sk + 0.20 + luz), -0.30 * sk, 0.08), b:VectorToWorldSpace(V3(0.25 * znak, 1, -0.2)), b:VectorToWorldSpace(V3(znak, 0, 0)))
end
local function oddaj(s: any, r: any, q: number, P: CFrame, Lw: CFrame, strona: CFrame) -- od złapania: łapki P i Lw przechodzą dokładnie tam, skąd przejmuje je Notatnik.luau (prawa pod tylną okładkę, lewa pod otwieraną)
	local w = gladko(LAPIE + 0.03, OTWIERA, q)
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
local function cios(q: number, t: number, zamach: number): number -- −zamach (łapka cofnięta) → 1 (uderza) → 0
	local x = q - t
	if x < -0.09 then return -zamach * gladko(-0.09 - 0.7 * zamach * 0.24, -0.09, x) end
	if x < 0 then return mix(-zamach, 1, ((x + 0.09) / 0.09) ^ 1.8) end
	return exp(-13 * x) * cos(9 * x)
end

---------------------------------------------------------------- bryła: { x, y, z, szerokość, wysokość, grubość, barwa } w układzie książki (X: w lewo dla patrzącego na okładkę, −Z do niego)
local BRYLA: { any } = {}
do
	local C = 0.94
	for i = 0, 3 do for j = 0, 4 do
		if i == 0 or i == 3 or j == 0 or j == 4 then
			local nr = #BRYLA + 1
			local w, h = C * (1 + 0.10 * los(nr, 1)), C * (1 + 0.10 * los(nr, 2))
			table.insert(BRYLA, { (i - 1.5) * C, (j - 2) * C, -0.10 * los(nr, 3), w, h, 1.12 + 0.30 * los(nr, 4), if j == 4 or los(nr, 5) > 0.72 then 4 elseif (i + j) % 2 == 0 then 1 elseif j < 2 then 3 else 2 })
		end
	end end
	for _, x in { -- narośle na okładce, śnieg na wierzchu, sople
		{ 0.80, 1.16, -0.44, 0.52, 0.52, 0.5, 1 }, { -0.86, 1.22, -0.42, 0.40, 0.66, 0.5, 2 }, { -0.92, -1.02, -0.44, 0.44, 0.62, 0.5, 1 }, { 0.62, -1.24, -0.44, 0.70, 0.36, 0.5, 2 }, { 0.94, -0.62, -0.42, 0.34, 0.46, 0.46, 4 },
		{ 0.62, 2.46, 0, 1.66, 0.30, 1.30, 4 }, { -1.02, 2.40, 0.06, 1.10, 0.24, 1.16, 4 }, { -0.28, 2.66, -0.10, 0.70, 0.26, 0.74, 4 },
		{ -1.44, 0.98, -0.72, 0.26, 0.26, 0.10, 5 }, { -1.18, 1.24, -0.72, 0.26, 0.26, 0.10, 5 }, { -0.92, 1.50, -0.72, 0.26, 0.26, 0.10, 5 }, { -1.44, 0.44, -0.72, 0.26, 0.26, 0.10, 5 }, { 1.44, -1.42, -0.72, 0.26, 0.26, 0.10, 5 }, { 1.18, -1.68, -0.72, 0.26, 0.26, 0.10, 5 }, -- bliki
		{ 1.40, -2.62, -0.16, 0.36, 0.72, 0.36, 2 }, { 0.66, -2.78, 0.10, 0.42, 1.04, 0.42, 1 }, { -0.30, -2.56, -0.20, 0.32, 0.60, 0.32, 3 }, { -1.16, -2.72, 0.04, 0.40, 0.92, 0.40, 1 },
	} do table.insert(BRYLA, x) end
end
local RYSY: { any } = { -- { które stuknięcie, x0, y0, x1, y1 }: łamane wybiegają z miejsca uderzenia
	{ 1, 0.95, 0.62, 0.42, 0.98 }, { 1, 0.95, 0.62, 1.34, 0.20 }, { 1, 0.95, 0.62, 0.52, 0.30 },
	{ 2, 0.42, 0.98, -0.10, 0.76 }, { 2, 0.52, 0.30, 0.28, -0.34 }, { 2, 1.34, 0.20, 1.16, -0.46 }, { 2, 0.95, 0.62, 1.30, 1.24 },
	{ 3, -0.10, 0.76, -0.62, 1.22 }, { 3, -0.10, 0.76, -0.74, 0.34 }, { 3, 0.28, -0.34, -0.30, -0.62 }, { 3, 0.28, -0.34, 0.46, -1.10 }, { 3, 1.16, -0.46, 1.40, -1.20 }, { 3, -0.62, 1.22, -1.10, 1.86 }, { 3, -0.74, 0.34, -1.50, 0.08 }, { 3, -0.30, -0.62, -0.92, -1.30 }, { 3, 0.46, -1.10, 0.20, -1.90 }, { 3, 1.30, 1.24, 1.16, 1.92 },
}
local PRZOD = -0.86 -- tu kończą się przednie ścianki klocków

local function bryla(s: any): CFrame -- gdzie wisi bryła: przed kotkiem, okładką między niego a kamerę
	local b = bok(s)
	return przodem(V3(0.55 * b, 4.30, -3.80), V3(b * sin(rad(54)), 0.16, cos(rad(54))), Y)
end
local function gdzie(s: any, q: number, start: CFrame): CFrame -- środek książki aż do pęknięcia
	local B = bryla(s)
	local x = gladko(0.05, 0.43, q)
	if x < 1 then
		local dr = V3(0.05 * sin(q * 61), 0.06 * sin(q * 47), 0) * gladko(0, 0.05, q) * (1 - gladko(0.08, 0.16, q)) -- drży z zimna pod pachą
		local p0, p2 = start.Position + dr, B.Position
		local p1 = V3(-2.6, 3.4, -4.6)
		local p = p0:Lerp(p1, x):Lerp(p1:Lerp(p2, x), x)
		return start.Rotation:Lerp(B.Rotation, x) + p
	end
	-- ciężar bryły, potem trzy stuknięcia: za każdym razem bardziej ją odrzuca
	local w = q - 0.43
	local dy = -0.42 * exp(-9 * w) * sin(17 * w)
	local cf = B + V3(0, dy, 0)
	for i, t in PUK do
		local x2 = q - t
		if x2 > 0 then
			local si = (0.14 + 0.10 * i) * exp(-10 * x2) * sin(30 * x2)
			cf = cf * CF(0, 0, si) * KAT(-0.20 * si, 0.55 * si * bok(s), 0.22 * si)
		end
	end
	return cf
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA, ogon = 0.80,
	kostek = { plastik = #BRYLA + #RYSY + 10, neon = 16 },
	chwile = { { 0.03, "budzi" }, { 0.12, "zamarza" }, { PUK[1], "puk", 1 }, { PUK[2], "puk", 2 }, { 1.02, "chuch" }, { PUK[3], "puk", 3 }, { PEKA, "lod_peka" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local r: any = { lapy = gladko(0.12, 0.44, q), niesie = 1 - gladko(0.04, 0.26, q) }
		local B = bryla(s)
		local x = q - PEKA
		if q < LAPIE then
			r.otw = 0
			if x < 0 then
				r.srodek, r.sk = gdzie(s, q, o.start), mix(o.skala0, SK, gladko(0.05, 0.43, q))
			else -- wyskakuje z lodu, robi pełny obrót i wpada w łapki
				local u = x / (LAPIE - PEKA)
				local p = B.Position:Lerp(o.strona.Position, gladko(0, 1, u)) + V3(0, 3.6 * u * (1 - u), 0)
				r.srodek = (B.Rotation:Lerp(o.strona.Rotation, gladko(0.1, 1, u)) + p) * KAT(0.5 * sin(pi * u), 0, -b * 2 * pi * gladko(0, 1, u))
				r.sk = mix(SK, 1, gladko(0.25, 1, u))
			end
		end
		-- łapki: dalsza podpiera bryłę od dołu, bliższa kamery stuka
		local cf: CFrame = r.srodek or o.strona
		local do_ = gladko(PEKA + 0.10, LAPIE - 0.05, q) -- obie idą na boki książki, klaszczą w nią i wsuwają się pod spód
		local zas = gladko(PEKA, PEKA + 0.05, q) * (1 - gladko(PEKA + 0.08, PEKA + 0.22, q)) -- odruch: łapki w bok
		local H = B * V3(0.95 * b, 0.62, PRZOD - 0.30) -- miejsce stuknięcia
		local A = V3(1.95 * b, 3.15, -1.70) -- łapka czeka przy piersi
		local c1, c2, c3 = cios(q, PUK[1], 0.25), cios(q, PUK[2], 0.30), cios(q, PUK[3], 0)
		local c = c1 + c2 + c3
		local zam = gladko(PUK[2] + 0.14, PUK[3] - 0.10, q) * (1 - gladko(PUK[3] - 0.09, PUK[3], q)) -- przed trzecim idzie wysoko za ucho
		local p = A + (H - A) * c + V3(0.55 * b, 2.6, 2.9) * zam
		local palce = (V3(0, 0.35, 0) - B.LookVector):Lerp(V3(0, 1, 0.2), 0.8 * zam)
		local puka = dlon(p:Lerp(V3(2.9 * b, 4.6, -0.8), zas), palce:Lerp(V3(b, 0.6, 0), zas), V3(0, -1, 0) + B.LookVector * 0.35)
		local dol = B.Position + (cf.Position - B.Position) * (if x < 0 then 1 else 0)
		local niesie = dlon((dol + V3(-0.55 * b, -2.72, 0.35)):Lerp(V3(-2.9 * b, 4.6, -0.8), zas), V3(0.25 * b, 0, -1):Lerp(V3(-b, 0.6, 0), zas), V3(0, 1, 0):Lerp(V3(0, -1, -0.4), zas))
		local P, Lw = if b > 0 then puka else niesie, if b > 0 then niesie else puka
		if do_ < 1 then
			local luz = 0.75 * (1 - gladko(LAPIE - 0.07, LAPIE, q))
			r.prawa, r.lewa = P:Lerp(chwyt(o.strona, 1, 1, luz), do_), Lw:Lerp(chwyt(o.strona, 1, -1, luz), do_)
		else
			local luz = 0.75 * (1 - gladko(LAPIE - 0.07, LAPIE, q))
			oddaj(s, r, q, chwyt(o.strona, 1, 1, luz), chwyt(o.strona, 1, -1, luz), o.strona)
		end
		-- ciało idzie za łapką
		local wciaga = gladko(PUK[2] + 0.10, PUK[3] - 0.12, q) * (1 - gladko(PUK[3] - 0.09, PUK[3], q))
		r.sklon = 7 * max(0, c) - 9 * wciaga - 20 * gladko(PEKA, PEKA + 0.07, q) * (1 - gladko(PEKA + 0.12, LAPIE, q))
		r.kuca = 0.24 * gladko(0.40, 0.48, q) * (1 - gladko(0.52, 0.68, q)) + 0.10 * max(0, c)
		r.skok = 0.42 * sin(pi * clamp(x / 0.26, 0, 1))
		r.strach = 0.75 * gladko(0, 0.06, q) * (1 - gladko(0.3, 0.5, q)) + 0.8 * gladko(PEKA, PEKA + 0.05, q) * (1 - gladko(PEKA + 0.1, PEKA + 0.24, q))
		r.radosc = 0
		r.glowa = { (17 - 5 * max(0, c) + 9 * wciaga + 14 * gladko(PEKA, PEKA + 0.12, q)) * gladko(0.15, 0.45, q) * (1 - gladko(LAPIE - 0.12, LAPIE + 0.10, q)), -b * 22 * gladko(0.2, 0.45, q) * (1 - gladko(PEKA, LAPIE, q)) }
		return r
	end,
	kamera = function(s, q: number)
		local b = bok(s)
		return kamera(s, q, {
			{ 0.42, 0.50 * b, 4.15, -2.35, 84 * b, 8, 8.4, 48 },
			{ PUK[2], 0.45 * b, 4.20, -2.50, 80 * b, 7, 7.8, 47 },
			{ PEKA - 0.03, 0.40 * b, 4.25, -2.75, 74 * b, 7, 7.0, 46 },
			{ PEKA + 0.12, 0.25 * b, 4.55, -2.85, 64 * b, 13, 8.2, 50 },
			{ LAPIE + 0.06, 0.10 * b, 4.40, -3.35, 26 * b, 45, 6.1, 47 },
			{ CZAS - 0.10, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
		})
	end,
	rysuj = function(ef, s, q: number, T)
		local cf: CFrame = s.cf
		local P, N = ef.otwP.p, ef.otwP.n
		local b = bok(s)
		if q < CZAS then
			local K = cf * (CF(s.gdzie) * (s.zawias and (cf:Inverse() * s.zawias).Rotation or CF())) -- układ książki
			local B = cf * bryla(s)
			local x = q - PEKA
			ef.latarnia.CFrame, ef.lampa.Color = CF(K.Position + K.LookVector * 2.4), RGB(170, 228, 255) -- zimne światło z lodu, najjaśniejsze, gdy pęka
			ef.lampa.Brightness = max(ef.lampa.Brightness, (1.2 * gladko(0.2, ZAMARZA, q) + 1.6 * gladko(PEKA - 0.08, PEKA, q) * (1 - gladko(PEKA + 0.05, PEKA + 0.4, q))) * (1 - gladko(OTWIERA, CZAS, q)))
			local skala = s.sk / SK
			local rozp = 0 -- szpary między klockami po każdym stuknięciu szersze
			for i, t in PUK do if q > t then rozp += (0.05 + 0.03 * i) * gladko(t, t + 0.04, q) end end
			for i, k in BRYLA do
				local od = 0.10 + 0.27 * (if i > 14 then 0.5 + 0.5 * los(i, 11) else 0.85 * los(i, 11)) -- kiedy przymarza
				local u = clamp((q - od) / 0.12, 0, 1)
				if u <= 0 then continue end
				local m = V3(k[1], k[2], k[3])
				local kier = V3(k[1], k[2], -0.35).Unit
				if x < 0 then
					local w = 1 - (1 - u) ^ 2
					local sk = L.sprezyscie(u) * skala
					ef:_plytka(P + i, K * CF((m + kier * (rozp + 2.6 * (1 - w))) * skala) * KAT(3 * (1 - w) * (los(i, 12) - 0.5), 4 * (1 - w) * (los(i, 13) - 0.5), 0), V3(k[4], k[5], k[6]) * sk, LOD[k[7]])
				else -- strzela na boki i do kamery, spada i maleje
					local ZYJE = 0.30 + 0.19 * los(i, 14)
					local y = x / ZYJE
					if y >= 1 then continue end
					local v = kier * (7.5 + 6 * los(i, 15)) + V3((los(i, 16) - 0.5) * 3, 3.2 + 3.5 * los(i, 17), -1.5 - 3.5 * los(i, 18))
					local d = (1 - exp(-3.2 * x)) / 3.2
					local p = B * (m + kier * rozp) + B:VectorToWorldSpace(v) * d - Y * (13 * x * x)
					ef:_plytka(P + i, CF(p) * B.Rotation * KAT(9 * x * (los(i, 19) - 0.5), 9 * x * (los(i, 20) - 0.5), 7 * x * (los(i, 21) - 0.5)), V3(k[4], k[5], k[6]) * ((1 - y ^ 3) * 0.92), LOD[k[7]])
				end
			end
			-- rysy biegną po lodzie
			if x < 0 and q > PUK[1] then
				local goraca = gladko(PUK[3] + 0.02, PEKA - 0.01, q)
				for i, k in RYSY do
					local t = PUK[k[1]] + (if k[1] == 3 then 0.035 * (los(i, 22)) else 0.05 * los(i, 22))
					local u = clamp((q - t) / 0.05, 0, 1)
					if u <= 0 then continue end
					local a, c = V3(k[2] * b, k[3], 0), V3(k[4] * b, k[5], 0)
					local d = c - a
					local sr = a + d * (u / 2)
					local gr = (if k[1] == 3 then 0.10 else 0.13) + 0.07 * goraca
					local m = K * CF((V3(sr.X, sr.Y, PRZOD - 0.10)) * skala) * KAT(0, 0, math.atan2(d.Y, d.X))
					if goraca > 0.05 then ef:_plytka(i, m, V3(d.Magnitude * u + gr, gr, 0.12), ZORZA[i % 2 + 1]) else ef:_plytka(P + #BRYLA + i, m, V3(d.Magnitude * u + gr, gr, 0.10), GRANAT) end
				end
			end
			-- okruchy przy każdym stuknięciu i mróz, gdy bryła rośnie
			local LUZ = P + #BRYLA + #RYSY
			for nr = 1, 2 do
				local w = q - PUK[nr]
				local y = w / 0.30
				if y <= 0 or y >= 1 then continue end
				for i = 1, 3 + 2 * nr do
					local j = 10 * nr + i
					local v = V3((los(j, 31) - 0.4) * 9 * b, 2 + 6 * los(j, 32), -4 - 4 * los(j, 33))
					ef:_plytka(LUZ + i, B * CF(V3(0.95 * b, 0.62, PRZOD - 0.1) + v * w) * KAT(14 * w + i, 11 * w, 0) - Y * (16 * w * w), V3(1, 1, 1) * (0.26 * (1 - y ^ 3)), LOD[i % 2 * 3 + 1])
				end
			end
			if q < 0.60 then
				for i = 1, 14 do
					local y = (q * 1.7 + los(i, 41)) % 1
					local a = 2 * pi * los(i, 42)
					local r = 2.6 * (1 - y) + 0.8
					ef:_kostka(40 + i, K * CF(r * cos(a), r * sin(a), (los(i, 43) - 0.5) * 2) * KAT(3 * q + i, 0, 0), 0.20 * gladko(0, 0.12, q) * (1 - gladko(0.42, 0.60, q)) * min(1, 5 * y) * (1 - 0.4 * y), ZORZA[i % 2 * 2 + 2])
				end
			end
			-- ciepły oddech przed trzecim stuknięciem: strumień rośnie od pyszczka i rozlewa się po lodzie
			for i = 1, 10 do
				local y = (q - 0.985 - 0.02 * i) / 0.24
				if y <= 0 or y >= 1 or q >= PUK[3] then continue end
				local pysk = V3(0.55 * b, 3.80, -1.95)
				local kon = bryla(s) * V3((los(i, 51) - 0.15) * 1.7 * b, (los(i, 52) - 0.55) * 2.8, PRZOD - 0.30)
				ef:_plytka(if i % 2 == 0 then 40 + i else LUZ + i, cf * CF(pysk:Lerp(kon, 1 - (1 - y) ^ 1.7)) * KAT(1.5 * y + i, 2 * y + i, 0), V3(1, 1, 1) * ((0.16 + 0.36 * y) * (0.7 + 0.6 * los(i, 53)) * (1 - max(0, y - 0.65) / 0.35) ^ 0.8), if i % 4 == 0 then RGB(255, 236, 224) else RGB(255, 255, 252))
			end
			-- fala i odłamki światła, gdy lód pęka
			if x > 0 and x < 0.5 then
				local y = x / 0.36
				if y < 1 then
					for i = 1, 12 do
						local a = 2 * pi * (i - 0.5) / 12
						local r = 1.5 + 4.4 * (1 - (1 - y) ^ 3)
						local e = max(abs(cos(a)), abs(sin(a))) -- fala jest kwadratowa jak bryła
						ef:_kostka(60 + i, B * CF(r * cos(a) / e * 0.86, r * sin(a) / e, -0.6), 0.62 * (1 - y) ^ 0.7, ZORZA[1])
					end
				end
				for i = 1, 8 do
					local y2 = x / (0.32 + 0.18 * los(i, 61))
					if y2 >= 1 then continue end
					local a = 2 * pi * (i + 0.7 * los(i, 62)) / 8
					local v = V3(cos(a), sin(a), -0.9 * los(i, 63)) * (8 + 7 * los(i, 64))
					ef:_kostka(20 + i, CF(B * (v * ((1 - exp(-5 * x)) / 5) * 1.6) - Y * (6 * x * x)) * KAT(8 * x + i, 6 * x, 0), 0.34 * (1 - y2) ^ 0.7, ZORZA[i % 3 + 1])
				end
			end
		end
		-- zorza: gdy lód pęka, za książką staje falująca kurtyna z pionowych smug; smugi skracają się i układają dokładnie w ramkę stron z NotatnikEfekty, po czym oddają jej miejsce
		local x = q - PEKA
		local ode = q - CZAS -- od otwarcia
		if x > 0.02 and ode < 0.72 then
			local e = s.e
			local stoi = CF(0.2 * b, 4.0, -3.5) * KAT(0, rad(52) * b, 0) * CF(0, 0, -2.6)
			local plasko = CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM)
			for i = 1, 16 do
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local u = j / 7
				local w = L.sprezyscie(clamp((x - 0.02 - 0.020 * j) / 0.24, 0, 1))
				if w <= 0 then continue end
				local f = gladko(0.24 + 0.02 * j, 0.50 + 0.02 * j, x) -- 0: kurtyna, 1: ramka
				local wys = (3.8 + 0.7 * sin(0.9 * j + str + 2 * x)) * w
				local A = stoi * CF(str * (0.36 + 0.72 * j), wys / 2 - 2.3 + 0.35 * sin(0.8 * j + 3 * x), 0.5 * sin(0.9 * j * str + 3 * x))
				local h = 0.95 + 0.42 * sin(2.1 * e + 4.4 * u + str) + 0.22 * sin(3.7 * e - 7 * u)
				local C = plasko * CF(str * (2.15 + 0.5 * h + 0.16 * sin(1.6 * e + 4 * u)), 3.6 * u - 1.75, 0.3 + 0.25 * sin(1.6 * e + 5 * u))
				local gdzie_ = cf * (A:Lerp(C, f) + (V3(1.1 * str, 0, 0) - NORM * 1.5) * sin(pi * f)) -- układa się łukiem: na zewnątrz i pod książką, nigdy przez okładkę
				ef:_plytka(N + i, gdzie_, V3(0.74 * min(1, 2 * w), wys, 0.16):Lerp(V3(h, 0.35, 0.11), f), ZORZA[clamp(floor(u * 3 + 0.35 * sin(0.9 * e)), 0, 2) + 1])
				if f < 1 and q < CZAS then -- fioletowy, wyższy koniec smugi
					local g = (1.5 + 0.4 * sin(1.7 * j - str)) * w * (1 - f) ^ 1.5
					ef:_plytka(i, gdzie_ * CF(0, mix(wys, 0.35, f) / 2 + g / 2, 0), V3(0.74 * min(1, 2 * w) * (1 - f), g, 0.16), ZORZA[3])
				end
			end
		end
	end,
}
