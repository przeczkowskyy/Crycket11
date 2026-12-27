--!strict
-- FROST COMET: książka zamarza od brzegów, kotkowi leci para z pyszczka. Ze środka lodu wyrywa się kometa i rysuje na niebie ogromną lodową spiralę, a ze szczytu spada prosto w strony. Wybuch zaczyna się…
-- i ZAMARZA w połowie: korona kolców, odłamki i sam kotek w podskoku wiszą nieruchomo, kamera powoli obchodzi je dookoła. Cisza, jeden trzask i dopiero teraz wszystko pęka. Godło zostaje w koronie z lodu.
-- Rzeźby z planszy starcia (Ataki/lod/DaneLodu): kometa zlana z obręczy i trzynastu kolców, jeden kolec (korona) i jeden kawałek lodowej drogi (spirala).
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp
local DALEKO, Y = CF(0, 4000, 0), Vector3.yAxis

local START, SZCZYT, UDERZA, STOP, AKT = 0.56, 1.60, 1.94, 2.10, 2.80 -- kometa wyrywa się z lodu; koniec spirali; uderza w strony; czas staje; pęka
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.16, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek: X w prawo, Y w górę strony, Z w powietrze
local NOC = { RGB(30, 74, 138), RGB(40, 94, 168) }
local TON = { E(RGB(255, 255, 255)), E(RGB(214, 245, 255)), E(RGB(140, 224, 255)), E(RGB(74, 184, 250)), E(RGB(40, 126, 232)) }

---------------------------------------------------------------- rzeźby: lista { kość, ustawienie, skala } zlana w jedną siatkę (cały lód świeci)
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, K: { any })
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("lod"):WaitForChild("DaneLodu"))
		local wg = {}
		for _, d in D.siatki do wg[d.kosc] = d end
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, w in K do
			local d, P: CFrame, sk = wg[w[1]], w[2], w[3] or 1
			local T = Cegielki.trojkaty(d)
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) * (sk / 1000)
				end
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, E(Color3.fromHex(D.barwy[T[i + 3]]))
				local Ns = P:VectorToWorldSpace(N)
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = P * p[q], Ns, kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, { neon = true })
		BAZA[klucz] = m.Size
		return m
	end
end
local function wzdluz(d: Vector3, obr: number): CFrame -- oś Y kolca w kierunku d
	local y = d.Unit
	local x = y:Cross(if abs(y.Z) > 0.9 then Y else Vector3.zAxis).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y) * KAT(0, obr, 0)
end
local KOMETA = { { "Obrecz", CF(0, 0, 0), 1 } } -- leci w −Z, kolce odchylone do tyłu
for i = 1, 13 do
	local rz = if i <= 3 then 1 elseif i <= 8 then 2 else 3
	local a, b = 2 * pi * i / (if rz == 1 then 3 else 5) + 0.6 * rz, rad(({ 13, 34, 64 })[rz])
	local d = V3(cos(a) * sin(b), sin(a) * sin(b), cos(b))
	KOMETA[i + 1] = { if i % 2 == 0 then "KolecA" else "KolecB", CF(d * V3(0.45, 0.45, 0.1)) * wzdluz(d, a), ({ 1.75, 1.30, 0.72 })[rz] }
end

---------------------------------------------------------------- tor komety: ze stron w górę, spirala jak lejek, ze szczytu środkiem w dół
local OS, OBROTOW, DOL, GORA = V3(0.1, 0, -9.0), 2.25, 4.6, 12.0
local function spirala(u: number): Vector3
	local a = pi / 2 + 2 * pi * OBROTOW * u
	local r = mix(1.7, 5.0, u ^ 0.8)
	return OS + V3(cos(a) * r * 1.12, mix(DOL, GORA, u), sin(a) * r)
end
local WLOT = spirala(0)
local function tor(q: number, sr: Vector3): Vector3
	if q >= SZCZYT then -- zawraca nad lejkiem i spada
		local x = udzial(SZCZYT, UDERZA, q) ^ 1.35
		local a, b, c, d = spirala(1), OS + V3(-3.6, 14.6, 1.0), OS + V3(1.8, 14.2, 3.4), sr + V3(0, 1.0, -0.3)
		local y = 1 - x
		return a * (y * y * y) + b * (3 * y * y * x) + c * (3 * y * x * x) + d * (x * x * x)
	end
	local x = udzial(START, SZCZYT, q)
	local s = 0.10 -- najpierw łuk z książki do początku spirali
	if x < s then
		local z = x / s
		return sr:Lerp(WLOT, z) + V3(0, 1.8 * sin(pi * z), 0)
	end
	return spirala(((x - s) / (1 - s)) ^ 0.9)
end
local DROGI = 26 -- kawałków lodowej drogi na spirali
local DROGA = {} -- równe odcinki wzdłuż spirali: { miejsce u, chwila, gdy mija je kometa }
do
	local suma, dl = {}, 0
	for i = 1, 400 do
		dl += (spirala(i / 400) - spirala((i - 1) / 400)).Magnitude
		suma[i] = dl
	end
	local j = 1
	for i = 1, DROGI do
		while suma[j] < dl * (i - 0.5) / DROGI do j += 1 end
		DROGA[i] = { j / 400, START + (SZCZYT - START) * (0.10 + 0.90 * (j / 400) ^ (1 / 0.9)) }
	end
end

---------------------------------------------------------------- korona: kolce ze środka stron { kierunek, skala }
local KOLCE = {}
do
	local os = V3(0, 0.88, -0.48).Unit
	local x = Vector3.xAxis
	local z = x:Cross(os)
	for i = 1, 14 do
		local rz = if i <= 1 then 0 elseif i <= 6 then 1 else 2
		local a = 2 * pi * (if rz == 1 then (i - 2) / 5 + 0.05 else (i - 7) / 8) + 0.3
		local b = rad(({ [0] = 4, 34, 66 })[rz] + 6 * (los(i, 1) - 0.5))
		local d = os * cos(b) + (x * cos(a) + z * sin(a)) * sin(b)
		local ku = max(0, d.Z) -- te, które rosną w stronę kotka i kamery, są krótkie
		KOLCE[i] = { d, (({ [0] = 2.9, 2.55, 2.0 })[rz] + 0.5 * los(i, 2)) * (1 - 0.75 * min(1, 1.6 * ku)), a }
	end
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }; po STOP kamera obchodzi zamrożony wybuch
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.36, 1.6, 10.2, 1.9, 0, 4.5, -3.5, 47 }, { START, 2.4, 10.0, 3.9, 0, 5.4, -4.2, 51 }, { 0.98, 5.0, 9.3, 6.0, 0.4, 6.9, -6.2, 61 }, { SZCZYT, 5.8, 9.1, 5.4, 0.3, 7.0, -6.4, 62 },
	{ UDERZA, 5.6, 9.1, 5.4, 0.2, 6.7, -5.2, 60 }, { STOP, 5.4, 9.0, 5.3, 0.1, 6.6, -4.9, 58 }, { AKT, 6.5, 8.3, 3.3, 0, 6.3, -4.7, 54 }, { AKT + 0.6, 3.0, 9.6, 5.2, 0, 6.6, -4.0, 50 },
}

local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end
local function schowaj(ef: any)
	if ef.najZKometa then ef.najZKometa.CFrame = DALEKO end
	for _, k in { "najZKolce", "najZDroga" } do for _, m in ef[k] or {} do m.CFrame = DALEKO end end
end

local function droga(ef: any, s: any, q: number, wyb: number) -- spirala stoi od przelotu komety do pęknięcia, potem maleje w miejscu
	for i, m in ef.najZDroga or {} do
		local u, x = DROGA[i][1], q - DROGA[i][2]
		local w = sprezyscie(clamp(x / 0.22, 0, 1)) * (1 - gladko(0, 0.16 + 0.10 * los(i, 5), wyb))
		if x <= 0 or w < 0.04 then m.CFrame = DALEKO continue end
		local p, d = spirala(u), spirala(u + 0.012) - spirala(u - 0.012)
		local dosr = (OS + V3(0, p.Y, 0) - p).Unit
		poloz(m, "naj_lod_droga", s.cf * CFrame.lookAlong(p, d, Y + dosr * 0.55), V3(1.3 + 1.2 * u, 1.2 + 0.9 * u, 2.05) * w)
	end
end

local function kometa(ef: any, s: any, q: number, sr: Vector3)
	local cf: CFrame = s.cf
	local qz = min(q, UDERZA)
	local p = tor(qz, sr)
	local st = tor(min(UDERZA, qz + 0.012), sr) - tor(qz - 0.012, sr)
	if st.Magnitude < 1e-3 then st = V3(0, -1, 0) end
	local S = mix(0.5, 1.25, gladko(START, START + 0.25, q)) * (1 + 0.25 * gladko(SZCZYT, UDERZA, q))
	local H = cf * CFrame.lookAlong(p, st, V3(0.1, 0.2, -1)) * KAT(0, 0, 9 * qz)
	if ef.najZKometa then poloz(ef.najZKometa, "naj_lod_kometa", H, S) else ef:_plytka(81, H, V3(1.1, 1.1, 2.4) * S, TON[3]) end
	if q > UDERZA then return end
	for i = 1, 3 do ef:_plytka(72 + i, H * KAT(0, 0, i), V3(if i == 1 then 1.45 else 1.0, if i == 2 then 1.45 else 1.0, if i == 3 then 1.45 else 1.0) * S, TON[if i == 3 then 1 else 2]) end -- jasna głowa komety
	for i = 1, 20 do -- ogon: lodowe okruchy zostają tam, gdzie kometa była przed chwilą
		local a = 0.012 * i + 0.01 * los(i, 6)
		if q - a < START then break end
		local x = i / 21
		local r = V3(los(i, 7) - 0.5, los(i, 8) - 0.5 - 1.2 * x, los(i, 9) - 0.5) * (0.5 + 2.2 * x)
		ef:_kostka(24 + i, cf * CF(tor(q - a, sr) + r) * KAT(5 * q + i, 4 * q, 0), 0.62 * S * (1 - x) ^ 0.8, TON[1 + i % 4])
	end
end

local POL = 24
local function mroz(ef: any, s: any, q: number) -- szron biegnie po stronach od brzegów do środka; środek pęka pod kometą, reszta przy uderzeniu
	local cf: CFrame, STRONA = s.cf, kartka(s)
	for i = 1, POL do
		local kol, w = (i - 1) % 6, (i - 1) // 6
		local u, v = (kol - 2.5) * 0.60, (w - 1.5) * 0.58
		local brzeg = min(1.8 - abs(u), 1.16 - abs(v)) / 0.87
		local od = 0.02 + 0.36 * brzeg + 0.05 * los(i, 11)
		if q < od then continue end
		local b = sprezyscie(udzial(od, od + 0.18, q))
		local srodek = (kol == 2 or kol == 3) and (w == 1 or w == 2)
		local d = q - START
		local P = STRONA * CF(u, v, 0.05 + 0.05 * ((i * 7) % 3))
		if srodek and d > 0 then
			P = CF((STRONA * V3(u, v, 0)) + V3(u * 5 + los(i, 12) - 0.5, 9 + 5 * los(i, 13), -2.5) * d - V3(0, 17 * d * d, 0)) * KAT(9 * d, 7 * d, i)
			b *= 1 - gladko(0.15, 0.5, d)
		end
		b *= 1 - gladko(UDERZA, UDERZA + 0.05, q)
		ef:_plytka(i, cf * P, V3(0.62, 0.60, 0.14 + 0.10 * ((i * 5) % 3)) * b, TON[1 + (i * 3) % 4])
	end
	-- para z pyszczka: dwa chuchnięcia
	for i = 1, 8 do
		local d = q - (if i <= 4 then 0.06 else 0.34) - 0.035 * (i % 4)
		if d <= 0 or d > 0.42 then continue end
		local x = d / 0.42
		ef:_kostka(64 + i, cf * CF(V3((los(i, 14) - 0.5) * 1.4 * x, 5.9 + 1.3 * x, -2.0 - 2.4 * x)) * KAT(2 * x + i, x, 0), (0.24 + 0.30 * x) * (1 - x) ^ 0.6 * min(1, 9 * x), TON[2])
	end
end

local function lodowy(ef: any, s: any, q: number, wyb: number, sr: Vector3) -- uderzenie, które zamarza w połowie: czas T staje, a przed samym pęknięciem wszystko drży
	local cf: CFrame = s.cf
	local d = q - UDERZA
	if d <= 0 then return end
	local T = if d < STOP - UDERZA then d else STOP - UDERZA + 0.012 * gladko(0, 0.6, q - STOP)
	local drzy = gladko(-0.12, -0.05, wyb) * 0.07
	for i, m in ef.najZKolce or {} do
		local k = KOLCE[i]
		local w = sprezyscie(clamp((T - 0.004 * i) / 0.13, 0, 1))
		if w < 0.03 then m.CFrame = DALEKO continue end
		local dr = V3(sin(91 * q + i), cos(83 * q + 2 * i), 0) * drzy
		poloz(m, "naj_lod_kolec", cf * CF(sr + k[1] * 0.1 + dr) * wzdluz(k[1], k[3]), V3(1.25, 1, 1.25) * (k[2] * w))
	end
	for i = 1, 40 do -- odłamki wiszą w powietrzu
		local y = 1 - 1.25 * (i - 0.5) / 40
		local h, a = math.sqrt(max(0, 1 - y * y)), 2.4 * i
		local v = V3(cos(a) * h, max(-0.1, y) + 0.25, sin(a) * h * 0.8 - 0.35)
		local r = (3.2 + 7.5 * los(i, 15)) * (1 - exp(-15 * T))
		local p = sr + v * r
		local b = (0.24 + 0.42 * los(i, 16)) * min(1, 20 * T)
		b *= gladko(2.5, 5, (cf * p - (s.kamP or V3(0, 99, 0))).Magnitude)
		ef:_plytka(24 + i, cf * CF(p + V3(sin(77 * q + i), cos(71 * q + i), 0) * drzy) * KAT(i + 9 * T, 2 * i + 6 * T, i), V3(b, b * (1 + los(i, 17)), b * 0.7), TON[1 + i % 4])
	end
end

return {
	od = 0.35, akt = AKT,
	noc = NOC, odcien = RGB(222, 236, 255),
	kostek = { plastik = 6 },
	wzory = {
		{ "najZKometa", { { "naj_lod_kometa", rzezba("naj_lod_kometa", KOMETA) } }, 0 },
		{ "najZDroga", { { "naj_lod_droga", rzezba("naj_lod_droga", { { "Droga1", CF(0, 0, 0) } }) } }, DROGI },
		{ "najZKolce", { { "naj_lod_kolec", rzezba("naj_lod_kolec", { { "KolecA", CF(0, 0, 0) } }) } }, #KOLCE },
	},
	chwile = {
		{ "AKT", 0, "naj_lod_mroz" }, { "AKT", 0.08, "naj_lod_para" }, { "AKT", START, "naj_lod_start" }, { "AKT", START + 0.12, "naj_lod_spirala" }, { "AKT", SZCZYT, "naj_lod_spada" }, { "AKT", UDERZA, "naj_lod_uderza" },
		{ "AKT", STOP, "naj_lod_stop" }, { "WYBUCH", -0.12, "naj_lod_trzask" }, { "WYBUCH", 0, "naj_lod_peka" }, { "GODLO", 0.15, "naj_lod_korona" },
	},
	kotek = function(_, q: number, wyb: number)
		local zimno = gladko(0.05, 0.2, q) * (1 - gladko(START, START + 0.1, q))
		local x = udzial(START, SZCZYT, q)
		local sledzi = gladko(START + 0.05, START + 0.25, q) * (1 - gladko(STOP + 0.45, AKT, q))
		local a = pi / 2 + 2 * pi * OBROTOW * x ^ 0.9
		local wisi = gladko(UDERZA, STOP - 0.02, q) * (if wyb > 0 then 1 - gladko(0, 0.25, wyb) else 1)
		local tq = min(q, STOP) -- w zamrożeniu głowa też stoi
		return {
			skok = 1.05 * wisi, sklon = 5 * gladko(0, 0.2, q) * (1 - gladko(START, START + 0.1, q)) - 13 * wisi,
			strach = max(0.45 * zimno, 0.35 * sledzi, 0.95 * wisi), kuca = 0.10 * zimno,
			glowa = {
				sledzi * klucze({ { START, 10 }, { 0.9, 24 }, { SZCZYT, 48 }, { UDERZA, 12 }, { STOP, 24 } }, tq, 2) + sledzi * 9 * sin(a) * (1 - gladko(SZCZYT, SZCZYT + 0.1, q)),
				3.5 * zimno * sin(66 * q) - sledzi * 26 * cos(a) * gladko(0.1, 0.4, x) * (1 - gladko(SZCZYT, UDERZA, q)),
			},
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local x = min(q, STOP) - UDERZA
		local trz = if x > 0 then 0.16 * (1 - gladko(0.10, 0.16, x)) else 0 -- wstrząs też urywa się w pół
		return { V3(k[2], k[3], k[4]), V3(k[5] + trz * sin(57 * q), k[6] + trz * cos(49 * q), k[7]), k[8], gladko(0, 0.36, q) * (1 - gladko(0.04, 0.55, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		for i = 1, 6 do -- sześć klocków dokłada nocną ścianę z lewej (dwie kolumny po trzy), bo kamera patrzy z boku, a szeroki telefon widzi dalej
			local u = (1 - (1 - clamp((q - 0.25 - 0.03 * i) / 0.34, 0, 1)) ^ 3) * ga
			ef:_plytka(ef.najP.p + i, s.cf * CF(if i > 3 then -50.3 else -41.0, ((i - 1) % 3 + 0.42) * 12, if i > 3 then 1.3 else -10.0) * KAT(0, rad(if i > 3 then 62 else 39), 0), V3(15 * u, 12 * u, 1.5), NOC[i % 2 + 1])
		end
		if o.zam > 0.3 then schowaj(ef) return end
		if wyb < 0 then
			local sr = kartka(s) * V3(0, 0, 0.1)
			mroz(ef, s, q)
			droga(ef, s, q, wyb)
			if q > START then kometa(ef, s, q, sr) else schowaj(ef) end
			lodowy(ef, s, q, wyb, sr)
			return
		end
		if ef.najZKometa then ef.najZKometa.CFrame = DALEKO end
		droga(ef, s, q, wyb)
		local g = o.g or -1
		local srG: Vector3, gb = o.srG, o.gb or 0
		for i, m in ef.najZKolce or {} do
			if i <= 5 then -- pięć największych kolców leci na boki i się obraca
				local w = KOLCE[i][2] * (1 - gladko(0.12, 0.44, wyb))
				if w < 0.05 then m.CFrame = DALEKO continue end
				local p = KSIAZKA + KOLCE[i][1] * (1.0 + 15 * (1 - exp(-3 * wyb)) / 3) - V3(0, 9 * wyb * wyb, 0)
				poloz(m, "naj_lod_kolec", s.cf * CF(p) * wzdluz(KOLCE[i][1], KOLCE[i][3]) * KAT(7 * wyb * (i % 3 - 1), 0, 6 * wyb * (i % 2 * 2 - 1)), w)
			else -- a dziewięć staje koroną za godłem i trzyma się go do końca
				local nr = i - 10 -- −4..4: wachlarz od lewego boku przez górę do prawego, środkowy największy
				local w = 0.46 * gb * sprezyscie(udzial(0.14 + 0.03 * abs(nr), 0.46 + 0.03 * abs(nr), g)) * ga
				if w < 0.05 or not s.kamP then m.CFrame = DALEKO continue end
				local d = ((s.kamP - srG) * V3(1, 0.62, 1)).Unit
				local x = Y:Cross(d).Unit
				local fin = max(0, o.fin or 0)
				local a = rad(27) * nr * (1 + 0.02 * sin(1.6 * g))
				local kier = x * sin(a) + d:Cross(x) * cos(a)
				local rosnie = 1.30 - 0.11 * abs(nr) + (if i % 2 == 0 then 0.20 else 0) + 0.18 * exp(-3 * fin) * sin(9 * fin)
				m.Size = BAZA.naj_lod_kolec * V3(w * 1.9, w * rosnie, w * 1.9)
				m.CFrame = CFrame.fromMatrix(srG + kier * (0.22 * gb) - d * (0.22 * gb), kier:Cross(d), kier)
			end
		end
	end,
}
