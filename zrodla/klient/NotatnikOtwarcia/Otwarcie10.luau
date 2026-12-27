--!strict
-- Haunted Notebook: zeszyt wyślizguje się kotkowi i wpada w kałużę szlamu. Bulgocze, kotek zagląda, a dwa duszki wyskakują z książką i ciągną ją każdy w swoją stronę. Kotek klaszcze w nią łapkami, duszkom wyskakują oczy i uciekają z piskiem. Po okładce ścieka szlam.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, abs, rad, floor, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.abs, math.rad, math.floor, math.clamp
local Y = Vector3.yAxis
local CZAS, OTWIERA, LAPIE = 2.2, 2.03, 1.42
local PLUSK, WYSKOK, CIAGNA, UCIEKAJA = 0.30, 0.50, { 0.78, 0.97, 1.16 }, 1.52 -- książka znika w szlamie; duszki wyskakują; trzy szarpnięcia; uciekają
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local SK = 1.42
local SZLAM, SZLAM2, FIOLET = RGB(112, 232, 64), RGB(78, 190, 44), RGB(150, 78, 232) -- te same barwy ma ramka tego notatnika (TEMATY w NotatnikEfekty)
local BIEL, NOC = RGB(255, 255, 255), RGB(34, 20, 60)
local DUCH = { { RGB(214, 182, 255), RGB(172, 118, 248), RGB(120, 70, 214) }, { RGB(222, 255, 156), RGB(160, 236, 84), RGB(104, 190, 50) } }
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
	local w = gladko(LAPIE + 0.24, OTWIERA, q)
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

---------------------------------------------------------------- duszek-kotek z klocków, przodem w −Z: { x, y, z, szerokość, wysokość, grubość, barwa }
local TONY = { { V3(0, 1, 0), 1 }, { V3(0, 0, -1), 0.92 }, { V3(1, 0, 0), 0.76 }, { V3(-1, 0, 0), 0.72 }, { V3(0, 0, 1), 0.66 }, { V3(0, -1, 0), 0.56 } }
local function zKlockow(lista: any, r: number): any -- jedna siatka z prostopadłościanów; sześcian ±r wyznacza jej rozmiar
	local em = L.siatka()
	L.naroza(em, r)
	local barwy: any = {}
	for _, k in lista do
		local p, h = V3(k[1], k[2], k[3]), V3(k[4], k[5], k[6]) / 2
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
	return L.czesc(em, Enum.Material.Neon, 0)
end
local function duszek(nr: number): any
	local J, S, C = DUCH[nr][1], DUCH[nr][2], DUCH[nr][3]
	local ROZ = RGB(255, 140, 184)
	local dx = if nr == 1 then 0.07 else -0.07 -- zerka na książkę
	local K: { any } = {
		{ 0, 0.02, 0, 1.40, 1.32, 1.00, S }, { 0, 0.80, 0, 1.12, 0.28, 0.82, J }, { 0.75, -0.04, 0, 0.16, 0.92, 0.72, S }, { -0.75, -0.04, 0, 0.16, 0.92, 0.72, S }, { 0, 0.04, 0.55, 1.0, 0.9, 0.16, S },
		{ 0.42, 1.08, 0.02, 0.32, 0.36, 0.26, S }, { -0.42, 1.08, 0.02, 0.32, 0.36, 0.26, S }, { 0.42, 1.04, -0.13, 0.16, 0.20, 0.06, ROZ }, { -0.42, 1.04, -0.13, 0.16, 0.20, 0.06, ROZ },
		{ -0.53, -0.86, 0, 0.34, 0.46, 0.80, S }, { -0.17, -0.78, 0.04, 0.32, 0.28, 0.72, C }, { 0.18, -0.92, 0, 0.34, 0.56, 0.80, S }, { 0.53, -0.76, 0.04, 0.32, 0.24, 0.72, C },
		{ 0.34, 0.26, -0.53, 0.44, 0.52, 0.12, BIEL }, { -0.34, 0.26, -0.53, 0.44, 0.52, 0.12, BIEL }, { 0.34 + dx, 0.20, -0.61, 0.21, 0.30, 0.08, NOC }, { -0.34 + dx, 0.20, -0.61, 0.21, 0.30, 0.08, NOC }, { 0.39 + dx, 0.29, -0.66, 0.08, 0.08, 0.05, BIEL }, { -0.29 + dx, 0.29, -0.66, 0.08, 0.08, 0.05, BIEL },
		{ 0.61, -0.08, -0.53, 0.18, 0.12, 0.08, ROZ }, { -0.61, -0.08, -0.53, 0.18, 0.12, 0.08, ROZ },
	}
	if nr == 1 then -- zaciska zęby
		for _, k in { { 0, -0.27, -0.54, 0.60, 0.24, 0.10, NOC }, { -0.19, -0.23, -0.60, 0.14, 0.12, 0.05, BIEL }, { 0, -0.23, -0.60, 0.14, 0.12, 0.05, BIEL }, { 0.19, -0.23, -0.60, 0.14, 0.12, 0.05, BIEL }, { 0.34, 0.60, -0.55, 0.46, 0.11, 0.12, C }, { -0.34, 0.60, -0.55, 0.46, 0.11, 0.12, C } } do table.insert(K, k) end
	else -- wystawia język
		for _, k in { { 0, -0.25, -0.54, 0.46, 0.22, 0.10, NOC }, { 0.05, -0.41, -0.60, 0.22, 0.26, 0.08, ROZ }, { -0.12, -0.18, -0.60, 0.12, 0.10, 0.05, BIEL }, { 0, 1.06, 0, 0.16, 0.26, 0.16, J } } do table.insert(K, k) end
	end
	return zKlockow(K, 1.3)
end

---------------------------------------------------------------- ruch książki i duszków
local function kaluza(b: number): Vector3 return V3(0.85 * b, 0, -5.0) end
local function wzdluz(b: number): Vector3 return V3(cos(rad(48)), 0, -b * sin(rad(48))) end -- wzdłuż tej linii ciągną: w poprzek obrazu, jeden bliżej kotka, drugi dalej
local function kogo(q: number): number -- przeciąganie liny: 1 wygrywa duszek z prawej (x > 0), −1 z lewej
	return klucze({ { WYSKOK + 0.16, 0 }, { CIAGNA[1], 1 }, { CIAGNA[2], -1 }, { CIAGNA[3], 1 }, { LAPIE - 0.05, -0.25 }, { LAPIE, 0 } }, q, 2)
end
local function gdzieKsiazka(s: any, q: number, start: CFrame, strona: CFrame): (CFrame, number)
	local b = bok(s)
	if q < WYSKOK then -- wyślizguje się i nurkuje w szlam
		local x = gladko(0.05, PLUSK, q)
		local dr = V3(0.05 * sin(q * 61), 0.06 * sin(q * 47), 0) * gladko(0, 0.04, q) * (1 - gladko(0.05, 0.10, q))
		local p1 = V3(-0.4 * b, 11.5, -4.4)
		local p = (start.Position + dr):Lerp(p1, x):Lerp(p1:Lerp(kaluza(b) + V3(0, -2.2, 0), x), x)
		return (start.Rotation:Lerp(przodem(V3(), V3(0, 1, 0.3), V3(0, 0.3, -1)), x) + p) * KAT(0, 0, 3 * x), mix(s.skala0 or 1, 1, x)
	end
	local w = L.sprezyscie(clamp((q - WYSKOK) / 0.24, 0, 1))
	local k = kogo(q)
	local prz = gladko(LAPIE - 0.10, LAPIE, q)
	local p = kaluza(b) + wzdluz(b) * (1.0 * k) + V3(0, mix(-1.8, 4.45, w) + 0.12 * sin(9 * q) + 0.22 * abs(k), 0)
	local A = przodem(p, V3(b * sin(rad(50)), 0.16, cos(rad(50))), Y) * KAT(0, 0, rad(15) * k)
	return A:Lerp(strona, prz), mix(SK, 1.16, prz)
end
local function gdzieDuch(s: any, q: number, zn: number, start: CFrame, strona: CFrame): (CFrame, Vector3) -- zn: 1 z prawej kotka, −1 z lewej → miejsce, rozmiar (szeroki, wysoki, gruby)
	local b = bok(s)
	local B, sk = gdzieKsiazka(s, max(q, WYSKOK), start, strona)
	local k = kogo(q) * zn -- dodatnie: ciągnie i wygrywa
	local ku = V3(b * sin(rad(54)), 0.12, cos(rad(54)))
	local p = B.Position + wzdluz(b) * (zn * (0.89 * sk + 1.12 + 0.46 * abs(k))) + V3(0.15 * b, 0.10 + 0.10 * sin(14 * q + 2 * zn), 0.15)
	local roz = V3(1 + 0.14 * k, 1 - 0.10 * k, 1)
	local kat = -zn * rad(18) * k -- odchyla się, gdy ciągnie
	local x = q - LAPIE
	if x > 0 then -- zamiera z wytrzeszczem, potem ucieka po spirali
		local G = gdzieDuch(s, LAPIE, zn, start, strona)
		local gdzie = (G :: CFrame).Position
		local st = L.sprezyscie(clamp(x / 0.10, 0, 1))
		local u = clamp((q - UCIEKAJA - 0.03 * (1 - zn)) / 0.46, 0, 1)
		local a = zn * 9 * u
		gdzie += wzdluz(b) * (zn * 0.55 * st) + V3(zn * 6.0 * u ^ 1.5 + 0.9 * u * sin(a), 0.35 * st + 4.2 * u + 0.5 * sin(12 * u), 0.9 * u * (1 - cos(a)) - 2.4 * u)
		return przodem(gdzie, ku + V3(zn * 1.2 * u, 0, -0.6 * u), Y) * KAT(0, zn * 14 * u * u, zn * rad(12) * (1 - u)), V3(0.86 + 0.3 * u, 1.18 - 0.3 * u, 0.95) * (1 - u ^ 3)
	end
	return przodem(p, ku, Y) * KAT(0, 0, kat), roz
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA, ogon = 1.30,
	kostek = { neon = 12 },
	wzory = { { "duszek1", { { "duszek-fiolet", function() return duszek(1) end } }, 0 }, { "duszek2", { { "duszek-limonka", function() return duszek(2) end } }, 0 } },
	chwile = { { 0.03, "budzi" }, { PLUSK - 0.04, "chlup" }, { PLUSK + 0.05, "bulgot" }, { WYSKOK, "duszki" }, { CIAGNA[1] - 0.06, "szarpie", 1 }, { CIAGNA[2] - 0.06, "szarpie", 2 }, { CIAGNA[3] - 0.06, "szarpie", 3 }, { LAPIE, "lapie" }, { LAPIE + 0.02, "wytrzeszcz" }, { UCIEKAJA, "uciekaja" }, { OTWIERA, "otwiera" } },
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local r: any = { lapy = gladko(0.05, 0.20, q), niesie = 1 - gladko(0.03, 0.12, q) }
		if q < LAPIE then r.srodek, r.sk = gdzieKsiazka(s, q, o.start, o.strona)
		else
			local x = q - LAPIE -- przyciąga ją do siebie i podnosi do czytania
			r.srodek, r.sk = o.strona + V3(0, -0.35, 0.10) * (sin(pi * clamp(x / 0.34, 0, 1))), mix(1.16, 1, gladko(0.10, 0.40, x))
			if q >= OTWIERA then r.srodek, r.sk = nil, nil end
		end
		if q < OTWIERA then r.otw = 0 end
		local k = kogo(q)
		-- łapki: sięga za zeszytem, chowa je przy brodzie ze strachu, rozkłada i klaszcze
		local function lapka(zn: number): CFrame
			local goni = gladko(0.07, 0.18, q) * (1 - gladko(PLUSK, PLUSK + 0.12, q))
			local strach = gladko(WYSKOK, WYSKOK + 0.06, q) * (1 - gladko(0.80, 0.96, q))
			local szer = gladko(1.12, 1.30, q)
			local p = V3(zn * 1.45, 2.5, -1.7):Lerp(V3(zn * 1.0, 3.0, -3.0), goni):Lerp(V3(zn * 0.62, 3.05, -1.85), strach):Lerp(V3(zn * 2.75, 4.4, -2.7), szer)
			local palce = V3(zn * 0.1, 0.1, -1):Lerp(V3(-zn * 0.35, 1, -0.2), strach):Lerp(V3(zn * 0.35, 0.5, -1), szer)
			local spod = V3(0, -1, -0.2):Lerp(V3(0, 0, 1), strach):Lerp(V3(-zn, 0, 0.2), szer)
			return dlon(p, palce, spod)
		end
		if q < LAPIE then
			local z = gladko(LAPIE - 0.12, LAPIE, q) ^ 1.5
			r.prawa, r.lewa = lapka(1):Lerp(chwyt(o.strona, 1.16, 1, 0), z), lapka(-1):Lerp(chwyt(o.strona, 1.16, -1, 0), z)
		else
			local S: CFrame = r.srodek or o.strona
			oddaj(s, r, q, chwyt(S, r.sk or 1, 1, 0), chwyt(S, r.sk or 1, -1, 0), S)
		end
		-- ciało: pochyla się nad kałużą, odskakuje, wodzi głową za książką, klaszcze całym ciałem
		local zaglada = gladko(PLUSK - 0.04, PLUSK + 0.10, q) * (1 - gladko(WYSKOK - 0.02, WYSKOK + 0.05, q))
		local klask = gladko(LAPIE - 0.09, LAPIE, q) * (1 - gladko(LAPIE + 0.04, LAPIE + 0.18, q))
		r.sklon = 24 * zaglada - 12 * gladko(WYSKOK, WYSKOK + 0.07, q) * (1 - gladko(0.72, 0.9, q)) - 7 * gladko(1.12, 1.30, q) * (1 - gladko(LAPIE - 0.09, LAPIE, q)) + 9 * klask
		r.skok = 0.85 * sin(pi * clamp((q - WYSKOK - 0.01) / 0.26, 0, 1)) + 0.4 * sin(pi * clamp((q - LAPIE + 0.14) / 0.2, 0, 1))
		r.kuca = 0.16 * zaglada
		r.strach = 0.6 * gladko(0.05, 0.12, q) * (1 - gladko(0.2, 0.3, q)) + gladko(WYSKOK, WYSKOK + 0.05, q) * (1 - gladko(0.84, 1.0, q))
		r.radosc = 0.7 * gladko(LAPIE + 0.10, LAPIE + 0.24, q) * (1 - gladko(1.90, OTWIERA, q))
		local wodzi = gladko(0.66, 0.78, q) * (1 - gladko(LAPIE - 0.08, LAPIE + 0.04, q))
		r.glowa = { (-12 * zaglada + 17 * gladko(WYSKOK, WYSKOK + 0.08, q)) * (1 - gladko(LAPIE, OTWIERA - 0.2, q)), (-14 * k * wodzi - b * 20 * gladko(0.16, 0.30, q)) * (1 - gladko(LAPIE, LAPIE + 0.3, q)) }
		return r
	end,
	kamera = function(s, q: number)
		local b = bok(s)
		return kamera(s, q, {
			{ PLUSK + 0.04, 0.45 * b, 2.8, -2.9, 72 * b, 20, 8.9, 50 },
			{ WYSKOK + 0.16, 0.55 * b, 3.85, -3.6, 68 * b, 11, 9.3, 49 },
			{ CIAGNA[3], 0.70 * b, 4.15, -3.85, 62 * b, 9, 8.9, 49 },
			{ LAPIE, 0.55 * b, 4.5, -3.9, 58 * b, 22, 7.7, 49 },
			{ LAPIE + 0.18, 0.45 * b, 4.8, -3.9, 50 * b, 26, 7.7, 51 },
			{ LAPIE + 0.44, 0.05 * b, 4.25, -3.5, 24 * b, 47, 6.9, 48 },
			{ CZAS - 0.10, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
		})
	end,
	rysuj = function(ef, s, q: number, T)
		local cf: CFrame = s.cf
		local b = bok(s)
		local K = cf * (CF(s.gdzie) * (s.zawias and (cf:Inverse() * s.zawias).Rotation or CF())) -- układ książki
		local sk = s.sk
		local strona = CFrame.fromMatrix(KSIAZKA, V3(-1, 0, 0), WGORE, -NORM)
		if q < CZAS then
			ef.latarnia.CFrame, ef.lampa.Color = CF(K.Position + K.LookVector * 2.4), SZLAM
			ef.lampa.Brightness = max(ef.lampa.Brightness, 1.8 * gladko(WYSKOK, WYSKOK + 0.1, q) * (1 - gladko(OTWIERA, CZAS, q)))
			local G = cf * CF(kaluza(b)) * KAT(0, rad(48) * b, 0)
			-- kałuża szlamu: schodkowa plama rozlewa się, bulgocze i wysycha
			local kal = L.sprezyscie(clamp((q - 0.12) / 0.20, 0, 1)) * (1 - gladko(1.20, 1.50, q))
			if kal > 0 then
				for i, m in { { 0, 0, 2.7, 1.9, 0 }, { 0.2, -0.1, 1.7, 2.7, 0.02 }, { -1.35, 0.35, 0.9, 0.9, 0 }, { 1.45, 0.45, 0.8, 0.7, 0 }, { 1.2, -0.95, 0.8, 0.6, 0 }, { -1.0, -0.95, 0.7, 0.7, 0 }, { 0.1, 0.05, 1.5, 1.2, 0.05 } } do
					local pul = 1 + 0.05 * sin(11 * q + 2 * i)
					ef:_plytka(i, G * CF(m[1] * kal, 0.07 + m[5], m[2] * kal), V3(m[3] * kal * pul, 0.12, m[4] * kal * pul), if i == 7 then SZLAM2 else SZLAM)
				end
				for i = 1, 5 do -- bąble rosną i pękają, najgęściej tuż przed wyskokiem
					local y = (q * 2.6 + 0.21 * i) % 1
					local g = gladko(PLUSK, PLUSK + 0.08, q) * (1 - gladko(WYSKOK, WYSKOK + 0.05, q))
					ef:_kostka(7 + i, G * CF((los(i, 1) - 0.5) * 2.2, 0.10 + 0.34 * y, (los(i, 2) - 0.5) * 1.5), (0.30 + 0.42 * los(i, 3)) * sin(pi * y) ^ 0.6 * g, if i % 2 == 0 then RGB(206, 255, 130) else SZLAM)
				end
			end
			-- chlupnięcia: gdy książka wpada i gdy duszki wyskakują
			for nr, t in { PLUSK - 0.05, WYSKOK } do
				local ile, ZYJE = if nr == 1 then 9 else 16, if nr == 1 then 0.30 else 0.46
				local x = q - t
				if x <= 0 or x >= ZYJE then continue end
				for i = 1, ile do
					local a = 2 * pi * (i + 0.6 * los(i, 4)) / ile
					local v = V3(cos(a) * (2.2 + 2 * los(i, 5)), (if nr == 1 then 5 else 8.5) + 4.5 * los(i, 6), sin(a) * (1.8 + 2 * los(i, 7)))
					local p = V3(0.8 * cos(a), 0.2, 0.6 * sin(a)) + v * x - Y * (17 * x * x)
					if p.Y > 0 then ef:_kostka(12 + i, G * CF(p) * KAT(7 * x + i, 5 * x, 0), (0.24 + 0.24 * los(i, 8)) * (1 - (x / ZYJE) ^ 3), if i % 4 == 0 then FIOLET elseif i % 4 == 2 then SZLAM2 else SZLAM) end
				end
			end
			-- duszki: ciało to siatka, gumowe rączki sięgają do brzegów książki
			local uciekl = q - LAPIE
			for nr, zn in { 1, -1 } do
				local m = if nr == 1 then ef.duszek1 else ef.duszek2
				local D, roz = gdzieDuch(s, q, zn, s.start, strona)
				local jest = gladko(WYSKOK, WYSKOK + 0.05, q)
				if not m then continue end
				if jest <= 0 or roz.X < 0.05 or q > CZAS - 0.03 then m.CFrame = DALEKO continue end
				m.Size, m.CFrame = roz * (2.6 * 1.12), cf * D
				local Z = { L.E(DUCH[nr][1]), L.E(DUCH[nr][2]) }
				if uciekl < 0 then
					for j = 1, 2 do
						local od = cf * D * V3(zn * 0.78, 0.10 - 0.34 * (j - 1), -0.30)
						local do_ = K * V3(-zn * (0.89 * sk - 0.10), (0.36 - 0.62 * (j - 1)) * sk, -0.24 * sk)
						local d = do_ - od
						local n = 28 + 4 * (nr - 1) + 2 * (j - 1)
						ef:_plytka(n + 1, CFrame.lookAt((od + do_) / 2, do_), V3(0.28, 0.28, max(0.05, d.Magnitude)), Z[2])
						ef:_kostka(n + 2, CF(do_) * K.Rotation, 0.46, Z[1])
					end
				else
					-- oczy wyskakują z orbit, buzia robi się okrągła
					local w = L.sprezyscie(clamp(uciekl / 0.12, 0, 1)) * roz.X
					for j, sx in { 0.34, -0.34 } do
						local O = cf * D * CF(sx * 1.25, 0.34, -0.62 - 0.30 * w)
						ef:_kostka(36 + 6 * (nr - 1) + j, O, 0.66 * w, BIEL)
						ef:_kostka(38 + 6 * (nr - 1) + j, O * CF(0, -0.02, -0.34 * w), 0.20 * w, NOC)
					end
					ef:_plytka(41 + 6 * (nr - 1), cf * D * CF(0, -0.32, -0.66), V3(0.44, 0.52, 0.16) * w, NOC)
					ef:_plytka(42 + 6 * (nr - 1), cf * D * CF(0, -0.44, -0.72), V3(0.24, 0.18, 0.14) * w, RGB(255, 120, 170))
					-- ślad z kropli za uciekającym
					for i = 1, 6 do
						local t = q - 0.035 * i
						if t < UCIEKAJA + 0.04 then continue end
						local S2, r2 = gdzieDuch(s, t, zn, s.start, strona)
						ef:_kostka(48 + 6 * (nr - 1) + i, cf * CF(S2.Position - V3(0, 0.6 + 0.12 * i, 0)), 0.46 * r2.X * (1 - i / 7), Z[i % 2 + 1])
					end
				end
			end
			-- szarpnięcia: trzy kreski napięcia przy wygrywającym
			for nr, t in CIAGNA do
				local y = (q - t + 0.03) / 0.13
				if y <= 0 or y >= 1 then continue end
				local zn = if nr % 2 == 1 then 1 else -1
				for i = 1, 3 do
					local D = gdzieDuch(s, q, zn, s.start, strona)
					ef:_plytka(60 + i, cf * D * CF(-zn * (1.15 + 0.7 * y), 0.55 * (i - 2), 0) * KAT(0, 0, -zn * 0.5 * (i - 2)), V3(0.60 * (1 - y), 0.15, 0.10), BIEL)
				end
			end
			-- klaśnięcie: kwadratowa fala
			if uciekl > 0 and uciekl < 0.26 then
				local y = uciekl / 0.26
				for i = 1, 12 do
					local a = 2 * pi * (i - 0.5) / 12
					local e = max(abs(cos(a)), abs(sin(a)))
					local r = 1.2 + 2.4 * (1 - (1 - y) ^ 3)
					ef:_kostka(63 + i, K * CF(r * cos(a) / e * 0.8, r * sin(a) / e, -0.2), 0.40 * (1 - y) ^ 0.7, if i % 2 == 0 then SZLAM else FIOLET)
				end
			end
			-- gluty ciągną się między okładkami, gdy książka się otwiera, i pękają
			local x = q - OTWIERA
			if x > 0 and s.otw and s.otw < 0.98 and s.zawias then
				for i = 1, 3 do
					local v = 0.75 - 0.72 * (i - 1)
					local P = s.zawias * CF(-1.45 + 0.15 * i, v, -0.05)
					local Q = s.zawias * KAT(0, -rad(175) * s.otw, 0) * CF(-1.35 + 0.1 * i, v, 0.05)
					local d = Q.Position - P.Position
					if d.Magnitude > 0.1 then ef:_plytka(75 + i, CFrame.lookAt((P.Position + Q.Position) / 2, Q.Position), V3(0.20, 0.20, 1) * V3(max(0.2, 1 - 0.32 * d.Magnitude), max(0.2, 1 - 0.32 * d.Magnitude), d.Magnitude), SZLAM) end
				end
			end
		end
		if q >= CZAS - 0.03 then for _, m in { ef.duszek1 or false, ef.duszek2 or false } do if m and m.CFrame ~= DALEKO then m.CFrame = DALEKO end end end
		-- szlam ścieka po okładce, a przy otwarciu układa się dokładnie w ramkę stron z NotatnikEfekty i oddaje jej miejsce
		local ode = q - CZAS
		if q > LAPIE + 0.04 and ode < 1.24 then
			local e = s.e
			local plasko = CFrame.fromMatrix(KSIAZKA, V3(1, 0, 0), WGORE, NORM)
			local f = gladko(OTWIERA - 0.02, OTWIERA + 0.14, q)
			local U = (cf * plasko):Lerp(K * KAT(0, pi, 0), 1 - gladko(OTWIERA - 0.04, OTWIERA, q))
			for i = 1, 12 do
				local sopel = i > 4
				local x = if sopel then 0.52 * (i - 8.5) + 0.10 * (los(i, 4) - 0.5) else 1.0 * (i - 2.5)
				local dl = if sopel then 0.42 + 0.80 * abs(x / 1.82) ^ 4 + 0.62 * los(i, 1) + 0.14 * sin(1.9 * e + 5 * los(i, 2)) else 0.26 + 0.04 * sin(1.5 * e + i)
				local t = LAPIE + (if sopel then 0.10 + 0.16 * los(i, 9) else 0.04)
				local w = 1 - (1 - clamp((q - t) / (if sopel then 0.55 else 0.10), 0, 1)) ^ 2
				if w <= 0 then continue end
				-- na zamkniętej okładce: krócej na boki, dłużej w dół
				local xo, dlo = (if sopel then 0.225 * (i - 8.5) else 0.44 * (i - 2.5)) * sk, (if sopel then 0.55 + 1.15 * los(i, 1) + 0.3 * abs(i - 8.5) / 3.5 else 0.24) * sk
				local X, D = mix(xo, x, f), mix(dlo, dl, f) * w
				local gora = mix(1.21 * sk + 0.06, 1.50, f)
				ef:_plytka(ef.otwP.n + i, U * CF(X, gora - D / 2, mix((if sopel then 0.33 else 0.28) * sk, if sopel then 0.24 else 0.19, f)), V3(if sopel then mix(0.20 * sk, 0.23, f) else mix(0.46 * sk, 1.02, f), D, if sopel then 0.16 else 0.20), if i % 4 == 2 and sopel then SZLAM2 else SZLAM)
			end
		end
	end,
}
