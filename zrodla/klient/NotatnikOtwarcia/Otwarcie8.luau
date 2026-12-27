--!strict
-- Neon Notebook: hologram. Zeszyt rozsypuje się pod pachą na paski światła, skaner układa je przed kotkiem w obraz książki. Kotek klaszcze w nią łapkami i przelatuje na wylot. Drugi przejazd skanera robi z obrazu prawdziwą książkę: wisi chwilę, spada i jest taka ciężka, że kotek przysiada.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, abs, rad, floor, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.abs, math.rad, math.floor, math.clamp
local Y = Vector3.yAxis
local CZAS, OTWIERA, LAPIE = 2.0, 1.83, 1.49
local SKAN1, SKAN2, KLASK, ZWARCIE, SPADA = 0.17, 1.10, 0.76, 0.98, 1.37 -- początki obu przejazdów skanera, klaśnięcie, obraz się zakłóca, książka zaczyna spadać
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local SK = 1.50 -- obraz i świeża książka są wielkie
local W, H = 1.7825 * SK, 2.415 * SK
local BIEL, ZOLTY = RGB(255, 255, 255), RGB(255, 214, 72)
local NEON = { RGB(50, 232, 255), RGB(86, 150, 255), RGB(168, 104, 248), RGB(255, 70, 190) } -- od dołu do góry; pierwsza i ostatnia są też w ramce tego notatnika (TEMATY w NotatnikEfekty)

---------------------------------------------------------------- pomocnicze
local function bok(s: any): number -- z której strony patrzy kamera; wybrane raz, żeby obrót kotka niczego nie przerzucił (1 z prawej, −1 z lewej)
	if not s.bokOtw then
		local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
		s.bokOtw = if math.atan2(a.X - b.X, a.Z - b.Z) > 0.35 then 1 else -1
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
local function obwod(u: number): Vector3 -- brzeg kwadratu ±1, u 0–4
	local b, m = floor(u) % 4, (u % 1) * 2 - 1
	return if b == 0 then V3(m, 1, 0) elseif b == 1 then V3(1, -m, 0) elseif b == 2 then V3(-m, -1, 0) else V3(-1, m, 0)
end

---------------------------------------------------------------- obraz z pasków: 14 rzędów od dołu, na nich godło łapki: { rząd, środek, szerokość } w rzędach
local RZ = 14
local RH = H * 1.04 / RZ
local GODLO: { any } = { { 4, -2.1, 2.2 }, { 4, 2.1, 2.2 }, { 5, 0, 7 }, { 6, 0, 7 }, { 7, 0, 5.4 }, { 8, 0, 3 }, { 8, -4, 1.9 }, { 8, 4, 1.9 }, { 9, -4, 1.9 }, { 9, 4, 1.9 }, { 10, -1.6, 2 }, { 10, 1.6, 2 }, { 11, -1.6, 2 }, { 11, 1.6, 2 } }
local function mijaRzad(k: number, t0: number, dt: number): number return t0 + dt * (k - 1) end -- kiedy skaner mija rząd
local DT1, DT2 = 0.024, 0.0135

local function obraz(s: any): CFrame -- gdzie stoi obraz: przed kotkiem, okładką między niego a kamerę
	local b = bok(s)
	return przodem(V3(0.55 * b, 4.80, -4.05), V3(b * sin(rad(60)), 0.05, cos(rad(60))), Y)
end
local function spada(s: any, q: number, strona: CFrame): (CFrame, number) -- prawdziwa książka od drugiego skanu do łapek → miejsce, rozmiar
	local B = obraz(s)
	if q < SPADA then return B, SK * (1 + 0.07 * sin(pi * clamp((q - SKAN2 - 0.18) / 0.10, 0, 1))) end
	local nisko = strona.Position + V3(0, -0.50, -0.45)
	if q < LAPIE then
		local u = (q - SPADA) / (LAPIE - SPADA)
		local p = B.Position:Lerp(nisko, u)
		return B.Rotation:Lerp(strona.Rotation * KAT(rad(-16), 0, 0), u * u) + V3(p.X, mix(B.Position.Y, nisko.Y, u * u), p.Z), mix(SK, 1.42, u)
	end
	-- ciągnie łapki w dół, chwilę drżą, potem dźwigają ją do czytania
	local w = q - LAPIE
	local dol = 1.95 * gladko(0, 0.08, w) * (1 - gladko(0.15, 0.31, w))
	local drzy = 0.05 * sin(95 * w) * gladko(0.04, 0.08, w) * (1 - gladko(0.15, 0.24, w))
	local g = gladko(0.14, 0.31, w)
	return strona.Rotation * KAT(rad(-16) * (1 - g), 0, rad(5) * sin(60 * w) * exp(-14 * w)) + nisko:Lerp(strona.Position, g) + V3(drzy, -dol, 0), mix(1.42, 1, g)
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA, ogon = 0.80,
	kostek = { neon = 16 },
	chwile = { { 0.03, "budzi" }, { 0.07, "paski" }, { SKAN1, "skan", 1 }, { KLASK, "na_wylot" }, { ZWARCIE, "zaklocenie" }, { SKAN2, "skan", 2 }, { SKAN2 + 0.19, "prawdziwa" }, { LAPIE, "lapie" }, { LAPIE + 0.02, "ciezka" }, { OTWIERA, "otwiera" } },
	ustaw = function(s, q: number, o)
		local b = bok(s)
		s.odPachy = o.start
		local r: any = { lapy = gladko(0.10, 0.30, q), niesie = 1 - gladko(0.03, 0.16, q) }
		local B = obraz(s)
		if q < 0.07 then r.sk = o.skala0 r.srodek = o.start * KAT(0, 0, rad(6) * sin(q * 110)) + V3(0.06 * sin(q * 130), 0, 0)
		elseif q < SKAN2 then r.srodek, r.sk = B, 0.02 -- prawdziwej jeszcze nie ma, są tylko paski
		elseif q < OTWIERA then r.srodek, r.sk = spada(s, q, o.strona) end
		if q < OTWIERA then r.otw = 0 end

		-- łapki: czekają na bokach, klaszczą przez obraz, pokazują puste poduszki, sięgają w górę, dźwigają
		local X = B.XVector -- w lewo dla patrzącego na okładkę
		local function lapka(zn: number): CFrame -- 1 prawa, −1 lewa
			local ob = B.Position - X * 0
			local szer = klucze({ { 0.30, 1.5 }, { 0.56, 1.5 }, { KLASK - 0.10, 2.35 }, { KLASK, 0.30 }, { KLASK + 0.10, 0.34 }, { ZWARCIE - 0.02, 0.85 }, { SKAN2, 1.1 }, { SPADA, 1.7 } }, q, 2)
			local w = gladko(0.52, KLASK - 0.08, q) * (1 - gladko(KLASK + 0.08, ZWARCIE - 0.06, q)) -- przy obrazie
			local pusto = gladko(KLASK + 0.10, ZWARCIE - 0.04, q) * (1 - gladko(SKAN2 + 0.02, SPADA - 0.08, q)) -- patrzy na puste łapki
			local gora = gladko(SKAN2 + 0.04, SPADA - 0.04, q)
			local przed = V3(zn * szer, 3.0, -1.9)
			local przy = ob - X * (zn * szer) + V3(0, -0.35, 0)
			local p = przed:Lerp(przy, w):Lerp(V3(zn * 0.62, 3.25, -2.15), pusto):Lerp(V3(zn * 1.35 + 0.15 * b, 4.35, -3.0), gora * (1 - pusto))
			local palce = V3(0, 0.5, -1):Lerp(-B.LookVector + V3(0, 0.25, 0), w):Lerp(V3(-zn * 0.25, 0.15, -1), pusto):Lerp(V3(0, 0.45, -1), gora * (1 - pusto))
			local spod = V3(-zn, 0, 0.2):Lerp(X * zn, w):Lerp(V3(0, 1, 0.35), pusto):Lerp(V3(-zn * 0.3, 1, 0.2), gora * (1 - pusto))
			return dlon(p, palce, spod)
		end
		if q < LAPIE then
			r.prawa, r.lewa = lapka(1), lapka(-1)
			local z = gladko(SPADA, LAPIE - 0.02, q)
			if z > 0 then -- idą pod spadającą książkę
				local nisko = o.strona + V3(0, -0.50, -0.45)
				for zn, k in { [1] = "prawa", [-1] = "lewa" } do r[k] = r[k]:Lerp(dlon(nisko * V3(-zn * 0.80, -0.45, 0.62), V3(-zn * 0.1, 0.55, -1), NORM), z) end
			end
		else
			local K, sk = spada(s, q, o.strona)
			local function pod(zn: number): CFrame return dlon(K * V3(-zn * 0.80 * mix(1, sk, 0.5), -0.45, 0.36 * sk + 0.12), K:VectorToWorldSpace(V3(zn * 0.1, 1, 0.1)), NORM) end
			oddaj(s, r, q, pod(1), pod(-1), if q < OTWIERA then K else o.strona)
		end

		-- ciało
		local linia = clamp((q - SKAN1) / (DT1 * RZ), 0, 1)
		local w = q - LAPIE
		local ciezar = gladko(-0.01, 0.06, w) * (1 - gladko(0.15, 0.32, w))
		r.kuca = 0.75 * ciezar
		r.sklon = 9 * gladko(KLASK - 0.10, KLASK, q) * (1 - gladko(KLASK + 0.06, KLASK + 0.18, q)) + 26 * gladko(0, 0.07, w) * (1 - gladko(0.09, 0.17, w)) - 13 * gladko(0.10, 0.18, w) * (1 - gladko(0.22, 0.34, w)) - 6 * gladko(SKAN2, SPADA, q) * (1 - gladko(SPADA, LAPIE, q))
		r.skok = 0.35 * sin(pi * clamp((q - KLASK + 0.14) / 0.24, 0, 1))
		r.strach = 0.8 * gladko(0.03, 0.10, q) * (1 - gladko(0.24, 0.42, q)) + 0.9 * ciezar
		r.radosc = 0.5 * gladko(0.44, 0.58, q) * (1 - gladko(KLASK, KLASK + 0.08, q)) + 0.6 * gladko(SKAN2 + 0.12, SKAN2 + 0.24, q) * (1 - gladko(SPADA + 0.02, LAPIE, q))
		local pusto = gladko(KLASK + 0.10, KLASK + 0.18, q) * (1 - gladko(ZWARCIE + 0.02, SKAN2 + 0.02, q))
		local patrzy = mix(-4, 24, linia) -- za linią skanera
		if q > KLASK + 0.08 then patrzy = mix(22, -8, pusto) end
		if q > SKAN2 then patrzy = mix(6, 27, gladko(SKAN2, SKAN2 + 0.19, q)) - 24 * gladko(SPADA, LAPIE, q) end
		r.glowa = { patrzy * gladko(0.12, 0.26, q) * (1 - gladko(OTWIERA - 0.14, OTWIERA, q)), (12 * gladko(0.03, 0.09, q) * (1 - gladko(0.14, 0.26, q)) - b * 20 * gladko(0.20, 0.40, q)) * (1 - gladko(LAPIE + 0.14, OTWIERA, q)) }
		return r
	end,
	kamera = function(s, q: number)
		local b = bok(s)
		local k = kamera(s, q, {
			{ 0.40, 0.50 * b, 4.40, -2.80, 94 * b, 3, 8.0, 47 },
			{ KLASK, 0.50 * b, 4.45, -2.90, 88 * b, 2, 7.3, 47 },
			{ SKAN2 - 0.02, 0.50 * b, 4.45, -2.95, 82 * b, 3, 6.9, 46 },
			{ SPADA, 0.40 * b, 4.50, -3.00, 78 * b, 0, 7.4, 48 },
			{ LAPIE + 0.01, 0.20 * b, 3.35, -2.20, 86 * b, 4, 7.9, 48 },
			{ LAPIE + 0.13, 0.20 * b, 2.75, -2.10, 82 * b, 7, 7.5, 48 },
			{ LAPIE + 0.27, 0.10 * b, 4.15, -3.25, 30 * b, 49, 6.5, 47 },
			{ CZAS - 0.10, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
		})
		local w = q - LAPIE -- uderzenie ciężaru przechodzi na kamerę: jedno ugięcie
		if w > 0 then
			local d = V3(0, -0.32 * exp(-9 * w) * sin(min(pi * 2, 24 * w)), 0)
			k[1], k[2] = k[1] + d, k[2] + d
		end
		return k
	end,
	rysuj = function(ef, s, q: number, T)
		local cf: CFrame = s.cf
		local b = bok(s)
		if q < CZAS then
			local B = cf * obraz(s)
			ef.latarnia.CFrame, ef.lampa.Color = CF(B.Position + B.LookVector * 2.4), NEON[1]:Lerp(NEON[4], 0.5 + 0.5 * sin(3 * q)) -- hologram świeci na pyszczek; gaśnie, gdy książka robi się prawdziwa
			ef.lampa.Brightness = max(ef.lampa.Brightness, 2 * gladko(0.2, 0.36, q) * (1 - 0.6 * gladko(SKAN2 + 0.1, LAPIE, q)) * (1 - gladko(OTWIERA, CZAS, q)))
			-- paski: spod pachy lecą w swoje rzędy dokładnie wtedy, gdy mija je skaner; zakłócenia przesuwają rzędy, nigdy nie gaszą obrazu
			if q > 0.055 and q < SKAN2 + DT2 * RZ + 0.02 then
				local P0 = cf * (s.odPachy or CF())
				local sk0 = (s.skala0 or 1) / SK
				local klatka = floor(q * 14) -- obraz przeskakuje najwyżej 14 razy na sekundę, a przy zakłóceniu tylko raz
				local zw = gladko(ZWARCIE - 0.02, ZWARCIE + 0.03, q) * (1 - gladko(SKAN2 - 0.05, SKAN2 - 0.01, q)) -- mocne zakłócenie
				local pelny = gladko(SKAN2 - 0.06, SKAN2, q) -- paski schodzą się w jeden blok światła i zasłaniają prawdziwą książkę
				local kl = q - KLASK
				local lapy_ = if kl > -0.05 then exp(-6 * max(0, kl)) * gladko(-0.05, 0.01, kl) else 0
				local function rzad(k: number): (CFrame?, number, number) -- układ rzędu, skala, przesunięcie
					local t = mijaRzad(k, SKAN1, DT1)
					local u = clamp((q - t + 0.17) / 0.17, 0, 1)
					if q > mijaRzad(k, SKAN2, DT2) then return nil, 0, 0 end
					local y = (k - 0.5 - RZ / 2) * RH
					local dy = (k - 6.2) / 2.2
					local dx = 0.07 * (los(klatka // 2, k) - 0.5) * (if (klatka // 2 + k) % 5 == 0 then 3 else 0) -- z rzadka jeden rząd ucieka
					dx += lapy_ * exp(-dy * dy) * 0.95 * cos(16 * kl) * (if k % 2 == 0 then 1 else -1) -- łapki rozganiają paski w środku
					dx += zw * 1.25 * (los(klatka, k // 2 + 40) - 0.5)
					local C = B * CF(dx, y, 0)
					if u < 1 then
						local A = P0 * CF(0, y * sk0, 0)
						local p1 = cf * V3(-2.9, 3.0 + 0.12 * k, -4.6)
						local g = u * u * (3 - 2 * u)
						local p = A.Position:Lerp(p1, g):Lerp(p1:Lerp(C.Position, g), g)
						return A.Rotation:Lerp(C.Rotation, g) + p, mix(sk0, 1, g), u
					end
					return C, 1, 1
				end
				for k = 1, RZ do
					local C, sk = rzad(k)
					if not C then continue end
					local swiezy = 1 - clamp((q - mijaRzad(k, SKAN1, DT1)) / 0.10, 0, 1) -- tuż po przejściu skanera jest biały i trochę szerszy
					local jest = q > mijaRzad(k, SKAN1, DT1)
					local szer = W * 1.06 * (1 + (if jest then 0.22 * swiezy else 0))
					ef:_plytka(k, C * CF(0.10 * pelny, 0, -0.16 * pelny), V3(mix(szer, W * 1.34, pelny) * sk, mix(RH * 0.60, RH * 1.02, pelny) * sk, mix(0.10, 1.60, pelny) * sk), if jest and swiezy > 0.45 then BIEL else NEON[clamp(1 + floor((k - 1) / RZ * 4), 1, 4)])
				end
				for i, g in GODLO do
					local C, sk = rzad(g[1])
					if not C or pelny > 0.5 then continue end
					ef:_plytka(14 + i, C * CF(-g[2] * W * 0.082 * sk, 0, -0.10 * sk), V3(g[3] * W * 0.082 * sk, RH * 0.60 * sk, 0.10 * sk), ZOLTY)
				end
				-- przy zakłóceniach rzędy zostawiają różowe i błękitne cienie
				for i = 1, 6 do
					local moc = max(zw, 0.9 * lapy_)
					if moc < 0.15 then break end
					local k = if zw > 0.1 then 1 + floor(los(klatka, i + 60) * RZ) else 3 + i
					local C = rzad(k)
					if C and q > SKAN1 + DT1 * RZ then ef:_plytka(28 + i, C * CF((if i % 2 == 0 then 0.42 else -0.42) * moc, 0, 0.14), V3(W * 1.0, RH * 0.5, 0.06), if i % 2 == 0 then NEON[4] else NEON[1]) end
				end
				-- celownik: cztery narożniki zatrzaskują się na gotowym obrazie, przy klaśnięciu odskakują
				local c = q - (SKAN1 + DT1 * RZ - 0.03)
				if c > 0 then
					local w = L.sprezyscie(clamp(c / 0.16, 0, 1))
					local r = mix(1.9, 1, w) + 0.16 * lapy_ * cos(14 * kl) - 0.05 * pelny + 0.9 * gladko(SKAN2 + 0.02, SKAN2 + 0.14, q)
					local g = min(1, 6 * c) * (1 - gladko(SKAN2 + 0.04, SKAN2 + 0.14, q))
					for i = 0, 3 do
						local sx, sy = if i % 2 == 0 then 1 else -1, if i < 2 then 1 else -1
						local R = V3(sx * (W / 2 + 0.36) * r, sy * (H / 2 + 0.36) * r, 0)
						ef:_plytka(35 + 2 * i, B * CF(R - V3(sx * 0.36, 0, 0)), V3(0.86, 0.14, 0.14) * g, BIEL)
						ef:_plytka(36 + 2 * i, B * CF(R - V3(0, sy * 0.36, 0)), V3(0.14, 0.86, 0.14) * g, BIEL)
					end
				end
			end
			-- skaner: jasna listwa z taflą światła jedzie od dołu do góry
			for nr, t in { SKAN1, SKAN2 } do
				local dt = if nr == 1 then DT1 else DT2
				local u = (q - t + 0.03) / (dt * RZ + 0.06)
				if u <= 0 or u >= 1 then continue end
				local C = B * CF(0, mix(-0.56, 0.56, u) * H, 0)
				local g = min(1, 8 * u, 8 * (1 - u))
				ef:_plytka(43, C, V3((W + 1.5) * g, if nr == 1 then 0.13 else 0.20, if nr == 1 then 0.20 else 1.90), BIEL)
				ef:_plytka(44, C, V3((W + 0.5) * g, 0.05, 2.5 * g), NEON[1])
				for i = 1, 2 do ef:_kostka(44 + i, C * CF((if i == 1 then 1 else -1) * (W / 2 + 0.62) * g, 0, 0), 0.34 * g, if nr == 1 then NEON[1] else NEON[4]) end
				-- iskry spod listwy
				for i = 1, 8 do
					local y = (q * 5 + los(i, 3)) % 1
					local str = if i % 2 == 0 then 1 else -1
					ef:_kostka(46 + i, C * CF(str * (W / 2 + 0.3 + 1.1 * y), -0.2 - 0.9 * y * y, (los(i, 4) - 0.5) * 0.8) * KAT(5 * y, 0, 5 * y), 0.20 * (1 - y) * g, NEON[i % 2 * 3 + 1])
				end
			end
			-- ciężar: kwadratowa fala pyłu po ziemi i kostki wyskakujące spod książki
			local w = q - LAPIE
			if w > 0 and w < 0.34 then
				local y = w / 0.34
				for i = 1, 14 do
					local a = obwod(4 * i / 14)
					local r = 1.5 + 2.4 * (1 - (1 - y) ^ 2.5)
					ef:_kostka(55 + i, cf * CF(a.X * r, 0.18 + 0.5 * sin(pi * y) * los(i, 5), a.Y * r) * KAT(0, 2 * y, 0), 0.42 * (1 - y) ^ 0.8, NEON[i % 2 * 3 + 1])
				end
			end
		end
		-- osiem świateł z ogonem: zostają po listwie skanera, obiegają książkę i przechodzą w ramkę stron z NotatnikEfekty
		local ode = q - CZAS
		if q > SKAN2 + 0.15 and ode < 0.72 then
			local e = s.e
			local plasko = CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM)
			local K, sk = plasko, 1
			if q < OTWIERA then
				local G, g = spada(s, q, plasko * KAT(0, pi, 0))
				K, sk = G * KAT(0, pi, 0), g
			end
			local f = gladko(OTWIERA - 0.03, OTWIERA + 0.12, q)
			local ext = V3(0.89 * sk + 0.34, 1.21 * sk + 0.34, 0):Lerp(V3(2.62, 1.92, 0), f)
			local wj = gladko(SKAN2 + 0.15, SKAN2 + 0.24, q)
			local pred = 2.4 * (1 - gladko(SKAN2 + 0.1, OTWIERA + 0.1, q))
			for i = 1, 16 do
				local wz, og = (i - 1) // 2, (i - 1) % 2
				local kier = if wz % 2 == 0 then 1 else -1
				local q2 = obwod(wz / 8 * 4 + (1.05 * e - pred - 0.13 * og) * kier)
				local pion = abs(q2.X) > 0.999
				ef:_plytka(ef.otwP.n + i, cf * K * CF(q2 * ext + V3(0, 0, if wz % 2 == 0 then 0.35 else 0.15)), (if pion then V3(0.18, 0.62, 0.14) else V3(0.62, 0.18, 0.14)) * (wj * (1 - 0.4 * og)), if wz % 2 == 0 then NEON[4] else NEON[1])
			end
		end
	end,
}
