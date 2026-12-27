--!strict
-- Dragon Notebook: książka wzlatuje przed kotka, a zza jego pleców wypada długi smok z łusek. Okrąża ją, owija się dwa razy i ściska jak skarb. Zapalają mu się oczy, obwąchuje kotka, uznaje go i oddaje mu książkę, a od ogona po głowę rozsypuje się w płatki wiśni.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, abs, rad, floor, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.abs, math.rad, math.floor, math.clamp
local Y = Vector3.yAxis
local CZAS, OTWIERA, LAPIE = 2.2, 2.03, 1.68
local LOT, OWINIETY, OCZY, WACHA, ZNIKA = 0.05, 0.90, 1.08, 1.36, 1.46 -- smok wypada; owinięty, ściska; zapalają się oczy; obwąchuje kotka; zaczyna się rozsypywać
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local SK = 1.5
local N = 34 -- łusek w tułowiu
local CZERWONY, JADEIT, ZLOTO, WISNIA = RGB(222, 40, 62), RGB(38, 188, 140), RGB(255, 200, 72), RGB(255, 112, 160) -- te same barwy ma ramka tego notatnika (TEMATY w NotatnikEfekty)
local JASNY, CIEMNY, BORDO, KREM, SLONCE = RGB(120, 234, 190), RGB(18, 126, 104), RGB(158, 20, 54), RGB(255, 230, 162), RGB(255, 236, 140)
local BIEL, NOC, ROZ = RGB(255, 255, 255), RGB(28, 14, 44), RGB(255, 178, 208)
local DALEKO = CF(0, -500, 0)

---------------------------------------------------------------- pomocnicze
local function bok(s: any): number -- z której strony patrzy kamera; wybrane raz, żeby obrót kotka niczego nie przerzucił (1 z prawej, −1 z lewej)
	if not s.bokOtw then
		local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
		s.bokOtw = if math.atan2(a.X - b.X, a.Z - b.Z) < -0.35 then -1 else 1
	end
	return s.bokOtw
end
local function przodem(p: Vector3, n: Vector3, u: Vector3): CFrame -- rzecz w punkcie p, przodem (−Z) w stronę n, górą mniej więcej w stronę u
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
	local w = gladko(LAPIE + 0.14, OTWIERA, q)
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

---------------------------------------------------------------- smok z klocków, przodem w −Z: { x, y, z, szerokość, wysokość, grubość, barwa }
local TONY = { { V3(0, 1, 0), 1 }, { V3(0, 0, -1), 0.92 }, { V3(1, 0, 0), 0.76 }, { V3(-1, 0, 0), 0.72 }, { V3(0, 0, 1), 0.66 }, { V3(0, -1, 0), 0.56 } }
local function zKlockow(lista: any, r: number): any -- jedna siatka z prostopadłościanów; sześcian ±r wyznacza jej rozmiar; x < 0 dorysowuje się samo, gdy klocek ma ósme pole
	local em = L.siatka()
	L.naroza(em, r)
	local barwy: any = {}
	for _, k in lista do
		for strona = 1, if k[8] then 2 else 1 do
			local p, h = V3(if strona == 2 then -k[1] else k[1], k[2], k[3]), V3(k[4], k[5], k[6]) / 2
			for nr, t in TONY do
				local d, c = t[1], L.E(k[7])
				local id = tostring(k[7]) .. nr
				barwy[id] = barwy[id] or em:AddColor(Color3.new(c.R * t[2], c.G * t[2], c.B * t[2]), 1)
				local a = if d.Y ~= 0 then Vector3.xAxis else Vector3.yAxis
				local b = d:Cross(a)
				local v = {}
				for i, n in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do v[i] = em:AddVertex(p + (d + a * n[1] + b * n[2]) * h) end
				em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { barwy[id], barwy[id], barwy[id] })
				em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { barwy[id], barwy[id], barwy[id] })
			end
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
local G_LEB, G_SZCZEKA, G_LUSKA = 1.9, 1.5, 0.9
local function leb(): any
	return zKlockow({
		{ 0, 0.02, 0.10, 1.36, 1.00, 1.10, JADEIT }, { 0, 0.56, 0.02, 0.96, 0.14, 0.86, JASNY }, { 0.70, -0.16, 0.02, 0.22, 0.62, 0.78, JADEIT, 2 }, { 0.68, -0.44, -0.04, 0.20, 0.26, 0.58, CIEMNY, 2 },
		{ 0, -0.10, -0.92, 1.00, 0.50, 0.98, JADEIT }, { 0, 0.18, -0.86, 0.62, 0.10, 0.86, JASNY }, { 0, -0.07, -1.44, 0.84, 0.38, 0.14, JASNY }, { 0, 0.27, -0.78, 0.20, 0.10, 0.60, ZLOTO },
		{ 0.28, 0.20, -1.34, 0.28, 0.22, 0.30, ZLOTO, 2 }, { 0.28, 0.19, -1.50, 0.13, 0.11, 0.04, NOC, 2 }, { 0, -0.37, -0.96, 1.08, 0.10, 1.02, KREM },
		{ 0.40, -0.51, -1.32, 0.15, 0.22, 0.13, BIEL, 2 }, { 0.47, -0.48, -0.90, 0.10, 0.15, 0.15, BIEL, 2 }, { 0.14, -0.47, -1.42, 0.12, 0.12, 0.08, BIEL, 2 },
		{ 0.42, 0.32, -0.47, 0.48, 0.34, 0.10, NOC, 2 }, { 0.26, 0.53, -0.50, 0.30, 0.14, 0.24, ZLOTO, 2 }, { 0.54, 0.64, -0.48, 0.34, 0.16, 0.28, ZLOTO, 2 },
		{ 0.42, 0.82, 0.30, 0.22, 0.46, 0.22, ZLOTO, 2 }, { 0.56, 1.16, 0.46, 0.20, 0.38, 0.20, ZLOTO, 2 }, { 0.78, 1.22, 0.42, 0.28, 0.15, 0.17, SLONCE, 2 }, { 0.66, 1.48, 0.62, 0.17, 0.36, 0.17, SLONCE, 2 },
		{ 0.92, 0.36, 0.30, 0.34, 0.20, 0.16, JASNY, 2 }, { 1.12, 0.47, 0.36, 0.20, 0.18, 0.13, JASNY, 2 },
		{ 0, 0.62, 0.66, 0.70, 0.34, 0.44, CZERWONY }, { 0, 0.12, 0.80, 1.50, 1.10, 0.34, CZERWONY }, { 0.88, -0.08, 0.60, 0.32, 0.72, 0.42, CZERWONY, 2 }, { 1.02, 0.14, 0.90, 0.32, 0.44, 0.34, BORDO, 2 },
		{ 0.96, -0.52, 0.80, 0.30, 0.42, 0.36, BORDO, 2 }, { 0.36, 0.88, 0.96, 0.34, 0.42, 0.34, BORDO, 2 }, { 0, 0.62, 1.12, 0.46, 0.50, 0.34, BORDO }, { 0.62, -0.46, 1.02, 0.40, 0.50, 0.30, CZERWONY, 2 },
	}, G_LEB)
end
local function szczeka(): any -- oś obrotu w zerze
	return zKlockow({
		{ 0, -0.17, -0.70, 0.84, 0.20, 1.16, CIEMNY }, { 0, -0.05, -0.68, 0.68, 0.06, 1.04, BORDO }, { 0, 0.00, -0.84, 0.30, 0.08, 0.86, ROZ }, { 0.35, 0.05, -1.20, 0.12, 0.18, 0.11, BIEL, 2 }, { 0, -0.10, -1.30, 0.62, 0.14, 0.08, JADEIT },
		{ 0, -0.38, -1.04, 0.28, 0.30, 0.20, CZERWONY }, { 0, -0.58, -0.92, 0.18, 0.26, 0.16, BORDO }, { 0.32, -0.33, -0.52, 0.18, 0.24, 0.34, CZERWONY, 2 },
	}, G_SZCZEKA)
end
local function luska(): any
	return zKlockow({
		{ 0, 0, -0.12, 0.74, 0.64, 0.62, CIEMNY }, { 0, 0.02, 0.22, 0.94, 0.78, 0.36, JADEIT }, { 0, 0.40, 0.19, 0.70, 0.10, 0.36, JASNY }, { 0.475, 0.17, 0.27, 0.06, 0.18, 0.16, JASNY, 2 }, { 0.475, -0.07, 0.15, 0.06, 0.18, 0.16, JASNY, 2 },
		{ 0, -0.36, -0.02, 0.54, 0.14, 0.82, KREM }, { 0, 0.56, 0.14, 0.18, 0.30, 0.34, ZLOTO }, { 0, 0.72, 0.28, 0.14, 0.24, 0.18, SLONCE },
	}, G_LUSKA)
end

---------------------------------------------------------------- książka
local function unosi(b: number): CFrame -- wisi przed kotkiem, okładką między nim a kamerą
	return przodem(V3(0.55 * b, 4.35, -5.0), V3(b * sin(rad(30)), 0.06, cos(rad(30))), Y)
end
local function gdzieKsiazka(s: any, q: number, start: CFrame, strona: CFrame): (CFrame, number)
	local b = bok(s)
	local A = unosi(b)
	if q < 0.32 then
		local x = gladko(0.05, 0.32, q)
		local p1 = V3(-3.4, 7.4, -6.0) -- łukiem z lewej, daleko od pyszczka
		return (start.Rotation:Lerp(A.Rotation, x) + start.Position:Lerp(p1, x):Lerp(p1:Lerp(A.Position, x), x)) * KAT(0, 0, 2 * pi * x), mix(s.skala0 or 1, SK, x)
	end
	local bob = V3(0, 0.10 * sin(7 * (q - 0.32)), 0)
	local d = clamp((q - OWINIETY) / 0.30, 0, 1)
	local sc = sin(pi * min(1, 2.6 * d)) * (1 - d) -- ściśnięcie: maleje i odbija
	local K = (A + bob) * KAT(0, 0, 0.10 * sin(9 * (q - 0.32)) * (1 - gladko(0.8, OWINIETY, q)) + 0.05 * sin(70 * q) * sc)
	local w = gladko(WACHA + 0.06, LAPIE, q)
	return K:Lerp(strona, w) + V3(0, 0.35 * sin(pi * w), 0), mix(SK - 0.16 * sc, 1.16, w)
end

---------------------------------------------------------------- smok: tor, po którym płynie (wylot, zwoje dookoła książki, szyja), i łuski ułożone wzdłuż niego
local ZWOJE = 2.25
local PIETRA = { { 0, -1.02 }, { 0.333, -0.80 }, { 0.778, 0.74 }, { 1, 0.96 } } -- wysokość zwojów: z przodu przechodzą przy dolnym i przy górnym brzegu, łapka na okładce zostaje odsłonięta
local function pot(x: number): number return (if x < 0 then -1 else 1) * abs(x) ^ 0.62 end
local function lebNa(s: any, q: number, K: CFrame, sk: number): CFrame -- głowa, gdy smok jest już owinięty: nad książką, potem nos w nos z kotkiem
	local b = bok(s)
	local g = K.UpVector
	local wstaje = gladko(OWINIETY - 0.08, OWINIETY + 0.14, q)
	local zryw = gladko(OCZY - 0.02, OCZY + 0.05, q) * (1 - gladko(OCZY + 0.10, OCZY + 0.24, q))
	local p = K.Position + g * (1.21 * sk + 0.98 + 0.12 * wstaje) + K.LookVector * (0.30 + 0.35 * zryw)
	local ku = V3(0.34 * b, mix(-0.55, -0.12, wstaje), 1).Unit
	local w = gladko(1.20, WACHA, q) * (1 - gladko(1.52, LAPIE + 0.02, q)) -- pochyla się do kotka
	p = p:Lerp(V3(0.15 * b, 5.95, -3.35), w)
	ku = ku:Lerp((V3(0, 4.5, -1.2) - p).Unit, max(w, gladko(1.24, 1.4, q))).Unit
	p += ku * (0.16 * max(0, sin((q - WACHA) * 2 * pi / 0.11)) * gladko(WACHA - 0.01, WACHA + 0.01, q) * (1 - gladko(WACHA + 0.10, WACHA + 0.12, q)))
	return przodem(p, ku, Y) * KAT(0, 0, b * rad(13) * gladko(WACHA + 0.12, WACHA + 0.20, q) * (1 - gladko(LAPIE, LAPIE + 0.1, q)))
end
local function kregoslup(s: any, q: number, start: CFrame, strona: CFrame): (CFrame, any) -- głowa i łuski { miejsce, przód, góra, skala }, od szyi do ogona
	local b = bok(s)
	local K, sk = gdzieKsiazka(s, q, start, strona)
	local luz = 1 - 0.75 * gladko(OWINIETY - 0.04, OWINIETY + 0.05, q) + 0.20 * gladko(OWINIETY + 0.08, OWINIETY + 0.2, q)
	local H = lebNa(s, q, K, sk)
	local P: { Vector3 }, U: { Vector3 }, D: { number } = {}, {}, { 0 }
	local function dodaj(p: Vector3, u: Vector3)
		local n = #P
		if n > 0 then D[n + 1] = D[n] + (p - P[n]).Magnitude end
		P[n + 1], U[n + 1] = p, u
	end
	-- zwoje: od prawej strony książki za nią, z lewej do przodu i coraz wyżej
	local prawo, przod, gora = -K.RightVector * b, K.LookVector, K.UpVector
	local rx, rz = 0.89 * sk + 0.36 + 0.40 * luz, 0.52 * sk + 0.10 + 0.55 * luz
	local function zwoj(t: number): (Vector3, Vector3)
		local f = -2 * pi * ZWOJE * t
		local n = prawo * (rx * pot(cos(f))) + przod * (rz * pot(sin(f)))
		return K.Position + n + gora * (klucze(PIETRA, t, 2) * sk), n.Unit + gora * 0.35
	end
	local wejscie = zwoj(0)
	local T = { V3(1.6 * b, 1.2, -3.0), V3(-0.3 * b, 1.9, -2.5), V3(-3.8 * b, 2.3, -0.8), V3(-3.0 * b, 3.2, 3.5), V3(1.7 * b, 4.3, 4.3), V3(4.6 * b, 4.6, 0.8), V3(4.0 * b, 3.7, -4.2), wejscie, V3(0.2 * b, 2.6, -8.0) } -- zaczyna schowany przed brzuchem kotka, więc kamera widzi, jak wypada zza niego
	for i = 2, #T - 2 do
		for j = 0, 5 do
			local x = j / 6
			dodaj(0.5 * (2 * T[i] + (T[i + 1] - T[i - 1]) * x + (2 * T[i - 1] - 5 * T[i] + 4 * T[i + 1] - T[i + 2]) * (x * x) + (3 * T[i] - T[i - 1] - 3 * T[i + 1] + T[i + 2]) * (x * x * x)), Y)
		end
	end
	for i = 0, 58 do dodaj(zwoj(i / 58)) end
	local E = P[#P]
	local c1, c2, c3 = E - prawo * 0.9 + gora * 0.7, H * V3(0, 0.15, 2.5), H * V3(0, -0.05, 0.9)
	for i = 1, 9 do
		local x = i / 9
		local u = 1 - x
		dodaj(E * (u * u * u) + c1 * (3 * u * u * x) + c2 * (3 * u * x * x) + c3 * (x * x * x), (-przod):Lerp(H.UpVector, x) + Y * 0.3)
	end
	-- głowa płynie po torze, na końcu wchodzi w swoje miejsce
	local lec = clamp((q - LOT + 0.03) / (OWINIETY - LOT + 0.03), 0, 1)
	local dokad = D[#D] * (0.6 * lec + 0.4 * gladko(0, 1, lec)) -- cały lot bez przystanku, zwalnia dopiero na końcu
	local nr = #P
	local function na(d: number): (Vector3?, Vector3, Vector3)
		if d <= 0 then return nil, Y, Y end
		while nr > 2 and D[nr - 1] > d do nr -= 1 end
		local x = clamp((d - D[nr - 1]) / max(0.001, D[nr] - D[nr - 1]), 0, 1)
		return P[nr - 1]:Lerp(P[nr], x), P[nr] - P[nr - 1], U[nr - 1]:Lerp(U[nr], x)
	end
	local p, f, u = na(dokad)
	local leci = if p then przodem(p, f, u:Lerp(Y, 0.6)) * CF(0, 0, -0.9) else DALEKO
	local glowa = leci:Lerp(H, gladko(0.78, OWINIETY, q))
	local lus = {}
	local d = dokad
	for i = 1, N do
		local z = (i - 1) / (N - 1)
		local sc = (0.80 + 0.20 * min(1, i / 5)) * (1 - 0.62 * max(0, (z - 0.35) / 0.65) ^ 1.4)
		local pp, ff, uu = na(d)
		if pp then lus[i] = { pp, ff, uu, sc * min(1, d / 1.4) } end
		d -= 0.66 * sc
	end
	return glowa, lus
end
local function kiedy(i: number): number return ZNIKA + (LAPIE + 0.18 - ZNIKA) * (N - i) / (N - 1) end -- kiedy łuska i zmienia się w płatek: najpierw ogon
local KONIEC = LAPIE + 0.22 -- głowa

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA, ogon = 0.80,
	kostek = { neon = 30 },
	wzory = { { "smokLeb", { { "smok-leb", leb } }, 0 }, { "smokSzczeka", { { "smok-szczeka", szczeka } }, 0 }, { "smokLuski", { { "smok-luska", luska } }, N } },
	chwile = { { 0.03, "budzi" }, { 0.08, "unosi" }, { LOT + 0.05, "smok" }, { 0.34, "przelot" }, { 0.56, "owija" }, { OWINIETY, "sciska" }, { OCZY, "oczy" }, { WACHA, "wacha" }, { ZNIKA, "platki" }, { WACHA + 0.12, "uznaje" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local r: any = { lapy = gladko(0.05, 0.20, q), niesie = 1 - gladko(0.03, 0.12, q) }
		if q < LAPIE then r.srodek, r.sk = gdzieKsiazka(s, q, o.start, o.strona)
		else
			local x = q - LAPIE
			r.srodek, r.sk = o.strona + V3(0, -0.40, 0.10) * (sin(pi * clamp(x / 0.24, 0, 1))), mix(1.16, 1, gladko(0.06, 0.30, x))
			if q >= OTWIERA then r.srodek, r.sk = nil, nil end
		end
		if q < OTWIERA then r.otw = 0 end
		-- łapki: sięga za książką, chowa je przy brodzie, potem wyciąga je po nią, poduszkami do góry
		local function lapka(zn: number): CFrame
			local goni = gladko(0.08, 0.24, q) * (1 - gladko(0.34, 0.44, q))
			local strach = max(gladko(0.36, 0.44, q) * (1 - gladko(0.60, 0.72, q)), gladko(OCZY, OCZY + 0.05, q)) * (1 - gladko(WACHA + 0.06, WACHA + 0.18, q))
			local prosi = gladko(WACHA + 0.06, WACHA + 0.20, q)
			local p = V3(zn * 1.55, 2.4, -1.6):Lerp(V3(zn * 1.1, 4.3, -3.0), goni):Lerp(V3(zn * 0.62, 3.05, -1.85), strach):Lerp(V3(zn * 1.45, 3.2, -3.0), prosi)
			local palce = V3(zn * 0.1, 0.1, -1):Lerp(V3(0, 0.7, -1), goni):Lerp(V3(-zn * 0.35, 1, -0.2), strach):Lerp(V3(zn * 0.1, 0.25, -1), prosi)
			local spod = V3(0, -1, -0.2):Lerp(V3(0, 0, 1), strach):Lerp(V3(-zn * 0.6, 1, 0), prosi)
			return dlon(p, palce, spod)
		end
		if q < LAPIE then
			local z = gladko(LAPIE - 0.14, LAPIE, q)
			r.prawa, r.lewa = lapka(1):Lerp(chwyt(o.strona, 1.16, 1, 0), z), lapka(-1):Lerp(chwyt(o.strona, 1.16, -1, 0), z)
		else
			local S: CFrame = r.srodek or o.strona
			oddaj(s, r, q, chwyt(S, r.sk or 1, 1, 0), chwyt(S, r.sk or 1, -1, 0), S)
		end
		-- ciało: schyla się pod przelatującym smokiem, wodzi za nim głową, sztywnieje pod jego wzrokiem, a potem się cieszy
		local pod = gladko(0.24, 0.34, q) * (1 - gladko(0.46, 0.62, q))
		local oczy = gladko(OCZY, OCZY + 0.05, q) * (1 - gladko(WACHA + 0.08, WACHA + 0.2, q))
		r.kuca = 0.75 * pod
		r.strach = max(pod, oczy)
		r.sklon = -13 * oczy - 5 * gladko(0.62, 0.8, q) * (1 - gladko(1.4, 1.6, q)) + 7 * gladko(LAPIE - 0.06, LAPIE, q) * (1 - gladko(LAPIE + 0.05, LAPIE + 0.2, q))
		r.skok = 0.55 * sin(pi * clamp((q - OCZY - 0.01) / 0.18, 0, 1))
		r.radosc = gladko(WACHA + 0.12, WACHA + 0.22, q) * (1 - gladko(1.92, OTWIERA, q))
		r.glowa = { klucze({ { 0.08, 0 }, { 0.26, 14 }, { 0.38, -6 }, { 0.9, 10 }, { OCZY + 0.06, 15 }, { WACHA, 6 }, { LAPIE, 0 } }, q, 2), b * klucze({ { 0.06, 0 }, { 0.20, 34 }, { 0.42, -46 }, { 0.62, -22 }, { 0.72, 4 }, { 0.84, -14 }, { 1.0, -24 }, { WACHA, -30 }, { WACHA + 0.14, -26 }, { LAPIE + 0.05, 0 } }, q, 2) }
		return r
	end,
	kamera = function(s, q: number)
		local b = bok(s)
		return kamera(s, q, {
			{ 0.36, 0.30 * b, 4.5, -3.0, 34 * b, 12, 10.4, 52 },
			{ OWINIETY, 0.45 * b, 5.3, -4.2, 44 * b, 5, 9.3, 51 },
			{ OCZY + 0.06, 0.35 * b, 5.6, -3.7, 57 * b, 4, 8.2, 51 },
			{ WACHA + 0.10, 0.15 * b, 5.25, -3.0, 64 * b, 7, 7.7, 50 },
			{ LAPIE + 0.10, 0.05 * b, 5.0, -4.1, 34 * b, 35, 8.0, 50 },
			{ CZAS - 0.10, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
		})
	end,
	rysuj = function(ef, s, q: number, T)
		local cf: CFrame = s.cf
		local b = bok(s)
		local K = cf * (CF(s.gdzie) * (s.zawias and (cf:Inverse() * s.zawias).Rotation or CF())) -- układ książki
		local sk = s.sk
		local strona = CFrame.fromMatrix(KSIAZKA, V3(-1, 0, 0), WGORE, -NORM)
		local L1, L2, LU = ef.smokLeb, ef.smokSzczeka, ef.smokLuski
		if q < CZAS then
			ef.latarnia.CFrame, ef.lampa.Color = CF(K.Position + K.LookVector * 2.6), RGB(255, 206, 110)
			ef.lampa.Brightness = max(ef.lampa.Brightness, (1.6 + 1.6 * gladko(OCZY, OCZY + 0.05, q) * (1 - gladko(OCZY + 0.1, OCZY + 0.4, q))) * gladko(0.2, 0.34, q) * (1 - gladko(OTWIERA, CZAS, q)))
			local H, lus = CF(), {}
			if q < KONIEC + 0.07 then H, lus = kregoslup(s, q, s.start, strona) end -- potem zostają same płatki
			-- tułów: fala idzie od głowy do ogona, gdy smok zaciska zwoje, i gdy zapalają mu się oczy
			if LU then
				for i, m in LU do
					local l = lus[i]
					local z = if l then l[4] * (1 - gladko(kiedy(i), kiedy(i) + 0.07, q)) else 0
					if z < 0.03 then
						if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
						continue
					end
					for _, t in { OWINIETY, OCZY } do
						local x = (q - t) / 0.26 * (N + 6) - i
						z *= 1 + 0.24 * exp(-(x / 2.4) ^ 2) * (if q > t then 1 else 0)
					end
					m.Size, m.CFrame = V3(1, 1, 1) * (2 * G_LUSKA * z), cf * przodem(l[1], l[2], l[3])
				end
			end
			local og = lus[N]
			if og then -- ogon kończy się czerwoną kitą
				for i = 1, 4 do
					local w = og[4] * (1 - gladko(ZNIKA, ZNIKA + 0.07, q))
					ef:_kostka(12 + i, cf * przodem(og[1] - og[2].Unit * (0.24 + 0.27 * i), og[2], og[3]) * CF(0, 0.05 * i + 0.05 * sin(12 * q - i), 0), (if i == 1 then 0.62 elseif i == 2 then 0.86 elseif i == 3 then 0.66 else 0.40) * w, L.E(if i == 4 then ZLOTO elseif i == 3 then BORDO else CZERWONY))
				end
			end
			-- głowa: pysk, szczęka, oczy, wąsy
			local zyje = 1 - gladko(KONIEC, KONIEC + 0.06, q)
			local G = 1.28 * zyje * gladko(LOT, LOT + 0.14, q) * (1 + 0.10 * gladko(OCZY - 0.01, OCZY + 0.04, q) * (1 - gladko(OCZY + 0.08, OCZY + 0.26, q)))
			local jest = q > LOT + 0.02 and q < KONIEC + 0.07 and G > 0.05
			if L1 then if jest then L1.Size, L1.CFrame = V3(1, 1, 1) * (2 * G_LEB * G), cf * H else L1.CFrame = DALEKO end end
			local pysk = 0.30 * (1 - gladko(0.7, OWINIETY, q)) + 0.42 * gladko(OCZY - 0.01, OCZY + 0.05, q) * (1 - gladko(1.22, 1.32, q)) + 0.12 * gladko(WACHA + 0.12, WACHA + 0.2, q)
			if L2 then if jest then L2.Size, L2.CFrame = V3(1, 1, 1) * (2 * G_SZCZEKA * G), cf * H * CF(0, -0.42 * G, -0.10 * G) * KAT(-pysk, 0, 0) else L2.CFrame = DALEKO end end
			if jest then
				local HG = cf * H
				local otwarte, wesole = gladko(OCZY - 0.01, OCZY + 0.05, q), gladko(WACHA + 0.12, WACHA + 0.17, q)
				for j, zn in { 1, -1 } do
					local O = HG * CF(zn * 0.42 * G, 0.32 * G, -0.55 * G)
					if wesole < 0.5 then -- zapalone ślepia z pionową źrenicą
						local w = G * (0.16 + 0.84 * otwarte + 0.55 * sin(pi * clamp((q - OCZY) / 0.16, 0, 1)))
						ef:_plytka(j, O, V3(0.42 * max(G, w), 0.32 * w, 0.08 * G), SLONCE)
						ef:_plytka(2 + j, O * CF(0, 0, -0.05 * G), V3(0.10 * G, 0.28 * w * otwarte, 0.05 * G), NOC)
					else -- uśmiechnięte łuki
						for k, zk in { 1, -1 } do ef:_plytka(2 * (j - 1) + k, O * CF(zk * 0.10 * G, 0, -0.02) * KAT(0, 0, -zk * 0.70), V3(0.30, 0.11, 0.09) * G, SLONCE) end
					end
					local bl = (q - OCZY) / 0.16
					if bl > 0 and bl < 1 then -- trzy kreski strzelają na zewnątrz od każdego oka
						for k = 1, 3 do
							local kr = O * KAT(0, 0, zn * rad(-35 + 42 * k)) * CF(zn * (0.42 + 0.42 * bl) * G, 0, -0.06 * G)
							ef:_plytka(16 + 3 * (j - 1) + k, kr, V3(0.44 * (1 - bl), 0.12, 0.08) * G, BIEL)
						end
					end
					local od: Vector3? = nil
					for k = 0, 4 do -- wąsy suma: cienkie, opadają na boki, poniżej oczu
						local do_ = HG * V3(zn * (0.46 + 0.25 * k) * G, (-0.04 + 0.03 * k - 0.04 * k * k + 0.045 * k * sin(9 * q - 1.3 * k + zn)) * G, (-1.40 + 0.05 * k + 0.035 * k * k) * G)
						if od then ef:_plytka(4 + 4 * (j - 1) + k, CFrame.lookAt((od + do_) / 2, do_), V3(0.115 * G, 0.115 * G, (do_ - od).Magnitude + 0.05), L.E(if k < 4 then SLONCE else ZLOTO)) end
						od = do_
					end
				end
				-- dmucha nosem, gdy wącha
				for i = 1, 4 do
					local x = (q - WACHA - 0.05 * ((i - 1) // 2)) / 0.24
					if x > 0 and x < 1 then ef:_kostka(16 + i, HG * CF((if i % 2 == 0 then 0.28 else -0.28) * (1 + x) * G, 0.19 * G, (-1.55 - 0.7 * x) * G), 0.34 * sin(pi * x), BIEL) end
				end
			end
			-- wzlot: iskry spod książki; ściśnięcie: złote okruchy na boki
			for nr, t in { 0.10, OWINIETY } do
				local x = (q - t) / 0.42
				if x <= 0 or x >= 1 then continue end
				for i = 1, 12 do
					local a = 2 * pi * (i + 0.5 * los(i, 21)) / 12
					local r = if nr == 1 then V3(0.9 * cos(a), -1.2 - 1.6 * x, 0.5 * sin(a)) else V3(cos(a) * (1.7 + 2.6 * x ^ 0.6), sin(a) * (1.5 + 2.2 * x ^ 0.6) - 1.8 * x * x, -0.5)
					ef:_kostka(24 + i, K * CF(r) * KAT(5 * x + i, 4 * x, 0), (0.18 + 0.16 * los(i, 22)) * (1 - x) ^ 0.7, if i % 3 == 0 then CZERWONY else ZLOTO)
				end
			end
			-- łuska po łusce rozsypuje się w płatki wiśni; lecą dalej tym samym zwojem dookoła książki, coraz wyżej
			local S = s.sladOtw or {}
			s.sladOtw = S
			for i = 1, N + 11 do
				local t = if i <= N then kiedy(i) else KONIEC + 0.004 * (i - N)
				local ZYJE = if i <= N then 0.50 else 0.34
				local a = q - t
				if a <= 0 or a >= ZYJE then continue end
				if not S[i] then -- raz: skąd leci płatek
					local h2, l2 = kregoslup(s, t, s.start, strona)
					local g = (gdzieKsiazka(s, t, s.start, strona)).Position
					local p = if i > N then h2 * V3(1.9 * (los(i, 25) - 0.5), 1.7 * (los(i, 26) - 0.5), 1.6 * (los(i, 27) - 0.7)) elseif l2[i] then l2[i][1] else g
					local r = p - g
					S[i] = { g, math.atan2(r.Z, r.X), V3(r.X, 0, r.Z).Magnitude, r.Y }
				end
				local z = a / ZYJE
				local ped = (1 - exp(-3.5 * a)) / 3.5
				local f, r = S[i][2] - b * (9 + 2 * los(i, 23)) * ped, S[i][3] + (3.2 + 3 * los(i, 24)) * ped
				local w = min(1, 0.45 + 5 * z) * (1 - z ^ 3) * (1 - gladko(OTWIERA, CZAS, q))
				ef:_plytka(35 + i, cf * CF(S[i][1] + V3(cos(f) * r, S[i][4] + (4.6 + 3 * los(i, 28)) * ped - 1.5 * a * a, sin(f) * r)) * KAT(7 * a + i, 5 * a, 6 * a + 2 * i), V3(0.60, 0.45, 0.11) * w, if i % 3 == 0 then ROZ else WISNIA)
			end
		else
			if L1 and L1.CFrame ~= DALEKO then L1.CFrame = DALEKO end
			if L2 and L2.CFrame ~= DALEKO then L2.CFrame = DALEKO end
			for _, m in LU or {} do if m.CFrame ~= DALEKO then m.CFrame = DALEKO end end
		end
		-- z otwartej książki wylatują płatki, a dookoła stron rusza mały smok: dokładnie ta ramka, którą po chwili przejmuje NotatnikEfekty
		local ode = q - CZAS
		if q > OTWIERA and ode < 0.72 then
			local e = s.e
			local plasko = cf * CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM)
			for i = 1, 16 do
				if i <= 11 then
					local z = 0.62 * e - 0.072 * (i - 1)
					local u = z % 4
					local n, m = floor(u) % 4, u % 1 * 2 - 1
					local q2 = if n == 0 then V3(m, 1, 0) elseif n == 1 then V3(1, -m, 0) elseif n == 2 then V3(-m, -1, 0) else V3(-1, m, 0)
					local fala = 0.10 * sin(9 * z)
					local w = L.sprezyscie(clamp((q - OTWIERA - 0.08 - 0.018 * i) / 0.16, 0, 1))
					ef:_kostka(ef.otwP.n + i, plasko * CF(q2 * V3(2.18, 1.58, 0) + (if abs(q2.X) > 0.999 then V3(fala, 0, 0) else V3(0, fala, 0)) + V3(0, 0, 0.36)), (if i == 1 then 0.50 elseif i == 2 then 0.30 else 0.40 - 0.022 * i) * w, if i == 1 then CZERWONY elseif i % 3 == 2 then ZLOTO else JADEIT)
				else
					local y = (0.42 * e + los(i, 2)) % 1
					local r = V3((los(i, 3) - 0.5) * 6.4 + 0.5 * sin(3 * e + i), 2.6 - 4.6 * y, 0.6 + 0.6 * los(i, 4))
					ef:_plytka(ef.otwP.n + i, plasko * CF(r) * KAT(1.6 * e + i, 1.1 * e, 2 * e + i), V3(0.40, 0.30, 0.08) * (gladko(OTWIERA, OTWIERA + 0.2, q) * min(1, 6 * y, 6 * (1 - y))), WISNIA)
				end
			end
			for i = 1, 14 do
				local a = q - OTWIERA - 0.02 - 0.008 * i
				if a <= 0 or a >= 0.6 then continue end
				local z = a / 0.6
				local f = 2 * pi * los(i, 31)
				ef:_plytka(ef.otwP.n + 16 + i, plasko * CF(cos(f) * 3.2 * z ^ 0.7 * (0.6 + los(i, 32)), sin(f) * 2.2 * z ^ 0.7 * (0.6 + los(i, 33)), 0.3 + 2.2 * sin(pi * 0.8 * z)) * KAT(6 * a + i, 5 * a, 4 * a + i), V3(0.42, 0.32, 0.08) * sin(pi * min(1, 0.2 + z)) ^ 0.7, if i % 2 == 0 then ROZ else WISNIA)
			end
		end
	end,
}
