--!strict
-- SHADOW SWARM: światło gaśnie, w stronach otwiera się dziura i ktoś z niej mruga. Hop, hop, hop: raz w prawo, raz w lewo, coraz szybciej wyskakuje dziewięć cieni kotka i goni się dookoła niego,
-- a na nocnej ścianie otwiera się coraz więcej par oczu. Cienie wskakują jeden po drugim z powrotem, wszystkie oczy gasną… i nad książką zostaje jedna para. Mruga. Mruga. Dopiero wtedy wybucha:
-- cały rój wyskakuje naraz i zbiera się za godłem jak chór.
-- Rzeźba z planszy starcia (Ataki/cien/DaneCienia): każda poza zlana w jedną świecącą siatkę (ciemne ciało, jasny obrys, oczy), bieg to dwie pozy na zmianę jak w starej grze.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp
local DALEKO, Y, PLASKO = CF(0, 4000, 0), Vector3.yAxis, V3(1, 0, 1)

local AKT, WRACA, CISZA = 3.15, 1.92, 2.70 -- od kiedy cienie wskakują z powrotem; zostaje jedna para oczu
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.16, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek: X w prawo, Y w górę strony, Z w powietrze
local NOC = { RGB(78, 52, 150), RGB(94, 66, 174) }
local OBRYS, MROK, CZERN, OKO = E(RGB(186, 104, 255)), E(RGB(72, 40, 150)), E(RGB(20, 9, 50)), E(RGB(248, 236, 255))

---------------------------------------------------------------- rzeźby: poza kotka albo same oczy, zlane w jedną świecącą siatkę
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local POZY: { [string]: any } = {
	naj_cien_a = { tp = 30, gp = 48, lp = -62, lb = 30, pp = -62, pb = 30, nl = 38, nlb = 6, np = -38, npb = 6, w = 1 }, -- bieg z łapami do tyłu
	naj_cien_b = { tp = 24, gp = 42, lp = -54, lb = 36, pp = -54, pb = 36, nl = -34, nlb = 6, np = 34, npb = 6, w = 0.9 },
	naj_cien_hura = { tp = -6, gp = 6, lp = 158, lb = 30, pp = 158, pb = 30, nl = 0, nlb = 16, np = 0, npb = 16, w = 0.4 },
}
local function rzezba(klucz: string)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("cien"):WaitForChild("DaneCienia"))
		local st: { [string]: Vector3 } = {}
		for _, k in D.kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
		local K: { [string]: CFrame } = {}
		local P = POZY[klucz]
		if P then -- ta sama kolejność obrotów co Ataki/cien/Klon.luau
			local T = CF(st.Tulow) * KAT(rad(-P.tp), 0, 0)
			local function od(n: string): CFrame return T * CF(st[n] - st.Tulow) end
			K.Tulow, K.Glowa = T, od("Glowa") * KAT(rad(P.gp), 0, 0)
			K.Oczy = K.Glowa * CF(st.Oczy - st.Glowa)
			K.RekaL, K.RekaP = od("RekaL") * KAT(rad(P.lp), 0, 0) * KAT(0, 0, rad(-P.lb)), od("RekaP") * KAT(rad(P.pp), 0, 0) * KAT(0, 0, rad(P.pb))
			K.NogaL, K.NogaP = od("NogaL") * KAT(rad(P.nl), 0, 0) * KAT(0, 0, rad(-P.nlb)), od("NogaP") * KAT(rad(P.np), 0, 0) * KAT(0, 0, rad(P.npb))
			K.Szal1, K.Szal2 = od("Szal1") * KAT(rad(62 * (1 - P.w) - 2), rad(-16), 0), od("Szal2") * KAT(rad(62 * (1 - P.w) - 14), rad(14), 0)
			for _, n in { "Tulow", "Glowa", "RekaL", "RekaP", "NogaL", "NogaP" } do K[n .. "O"] = K[n] end
		else
			K.Oczy = CF(0, 0, 0)
		end
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, d in D.siatki do
			local M = K[d.kosc]
			if not M then continue end
			local T = Cegielki.trojkaty(d)
			local ku, ile = if d.neon then RGB(240, 196, 255) else RGB(8, 2, 26), if d.kosc == "Oczy" then 0 elseif d.neon then 0.45 else 0.4 -- obrys jaśniejszy, ciało ciemniejsze niż w starciu: tło jest tu nocne
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
				end
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, E(Color3.fromHex(D.barwy[T[i + 3]]):Lerp(ku, ile))
				local Ns = M:VectorToWorldSpace(N)
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = M * p[q], Ns, kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, { neon = true })
		BAZA[klucz] = m.Size
		return m
	end
end
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end

---------------------------------------------------------------- koło: dziewięć miejsc co 40°, które kręcą się coraz szybciej; cienie lądują na zmianę po prawej i po lewej dokładnie w swoje miejsca
local KTO, SKALA, LOT, NUREK, LAD = 9, 0.90, 0.36, 0.27, 0.76
local KOLO, RX, RZ = V3(0, 0, -4.6), 9.4, 8.4
local PRAWO, WYJSCIE, MIEJSCE = rad(8), rad(112), 2 * pi / KTO
local function obrot(q: number): number
	local x = max(0, q - LAD)
	local y = max(0, x - 0.8)
	x = min(x, 0.8)
	return 2.4 * x + 1.36 * x * x + 4.576 * y + 6 * y * y
end
local function kiedy(kat: number): number -- odwrotność `obrot`
	local a, b = LAD, 3.4
	for _ = 1, 32 do
		local m = 0.5 * (a + b)
		if obrot(m) < kat then a = m else b = m end
	end
	return a
end
local CIENIE: { { number } } = {} -- { wyskok, lądowanie, skok z powrotem, kąt w kole, kąt lądowania }
for i = 1, KTO do
	local lad = kiedy(MIEJSCE / 2 * (i - 1))
	local drzwi = if i % 2 == 1 then PRAWO else PRAWO + pi
	local faza = drzwi - obrot(lad)
	local kat = WYJSCIE - faza
	while kat < obrot(WRACA) do kat += 2 * pi end
	CIENIE[i] = { lad - LOT, lad, kiedy(kat), faza, drzwi }
end
local WEJSCIA: { number } = {}
for i, C in CIENIE do WEJSCIA[i] = C[3] end
table.sort(WEJSCIA)
local GLOWA = { { 0.4, 0 } } -- kotek wodzi głową za każdym kolejnym cieniem
for i, C in CIENIE do GLOWA[i + 1] = { C[1] + 0.12, if i % 2 == 1 then -34 else 34 } end
local function miejsce(a: number): Vector3 return KOLO + V3(cos(a) * RX, 0, -sin(a) * RZ) end
local function styczna(a: number): Vector3 return V3(-sin(a) * RX, 0, -cos(a) * RZ).Unit end

---------------------------------------------------------------- oczy na nocnej ścianie
local OCZU, OCZY = 25, {}
for i = 1, OCZU do
	local kol, w = (i * 7) % 25 % 9, ((i * 7) % 25) // 9
	local x = -31 + 6.4 * kol + 3.2 * (w % 2) + 2.4 * (los(i, 1) - 0.5)
	local y = 4.6 + 4.5 * w + 2.0 * (los(i, 2) - 0.5)
	local p = V3(x, y, -21.5 + 12 * (abs(x) / 41) ^ 2)
	OCZY[i] = { CFrame.lookAt(p, V3(2, 8, 2)), 1.5 + 1.5 * los(i, 3), 0.86 + 1.06 * ((i - 1) / (OCZU - 1)) ^ 0.7, los(i, 4) }
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.32, 1.4, 10.2, 1.7, 0, 4.4, -3.5, 46 }, { 0.60, 3.8, 10.6, 6.3, 0, 5.4, -5.2, 61 }, { 1.60, 4.6, 10.6, 7.0, 0, 4.9, -5.4, 62 },
	{ 2.40, 4.2, 10.2, 6.7, 0, 5.2, -5.2, 60 }, { CISZA, 3.4, 9.2, 5.7, 0, 5.9, -4.5, 54 }, { AKT, 2.3, 8.4, 4.2, 0, 6.3, -4.2, 47 }, { AKT + 0.6, 2.3, 8.6, 4.4, 0, 6.6, -4.0, 50 },
}

local function schowaj(ef: any)
	for _, k in { "najCA", "najCB", "najCH", "najCO" } do for _, m in ef[k] or {} do m.CFrame = DALEKO end end
end
local function mruga(x: number): number return 1 - gladko(0, 0.05, x) * (1 - gladko(0.07, 0.13, x)) end -- 1 otwarte, 0 zamknięte

local POLA, KLUCZE = { "najCA", "najCB", "najCH" }, { "naj_cien_a", "naj_cien_b", "naj_cien_hura" }
local function rojenie(ef: any, s: any, q: number, sr: Vector3)
	local cf: CFrame = s.cf
	for i, C in CIENIE do
		local p, kier, pochyl, przechyl, sk, poza = V3(0, 0, 0), Vector3.zAxis, 0, 0, 0, 0
		if q >= C[1] and q < C[2] then -- hop z książki: łapy w górę, pyszczkiem do nas
			local x = (q - C[1]) / LOT
			local cel = miejsce(C[5])
			p = sr:Lerp(cel, x) + Y * ((3.3 + 1.0 * los(i, 6)) * 4 * x * (1 - x))
			kier = ((V3(4.5, 0, 7) - p) * PLASKO).Unit:Lerp(styczna(C[5]), gladko(0.8, 1, x)).Unit
			przechyl, sk, poza = (if i % 2 == 1 then 22 else -22) * sin(pi * x), mix(0.35, 1, gladko(0, 0.4, x)) * mix(1, 0.88, gladko(0.8, 1, x)), 3
		elseif q >= C[2] and q < C[3] then -- bieg dookoła kotka, bokiem i ze wzrokiem w środek koła
			local a = C[4] + obrot(q)
			local krok = 10.5 * q + 0.5 * (i % 2)
			local m = miejsce(a)
			poza = if krok % 1 < 0.5 then 2 else 1
			p = m + Y * 0.7 * abs(sin(2 * pi * krok))
			kier = (styczna(a) + ((KOLO - m) * PLASKO).Unit * 1.1).Unit
			przechyl, sk = 8, 0.88
		elseif q >= C[3] and q < C[3] + NUREK then -- i z powrotem w strony
			local x = ((q - C[3]) / NUREK) ^ 1.15
			local m = miejsce(WYJSCIE)
			p = m:Lerp(sr, x) + Y * (3.8 * 4 * x * (1 - x))
			kier = ((sr - m) * PLASKO).Unit
			pochyl, sk, poza = 60 * (1 - 2.3 * x), mix(0.88, 0.4, gladko(0.65, 1, x)), 1
		end
		sk *= SKALA
		local H = cf * CFrame.lookAlong(p + Y * (1.9 * sk), kier) * KAT(0, 0, rad(przechyl)) * KAT(rad(pochyl), 0, 0) * CF(0, -1.9 * sk, 0)
		local jest = false
		for nr, k in POLA do
			local m = ef[k] and ef[k][i]
			if not m then continue end
			if nr == poza then
				poloz(m, KLUCZE[nr], H, sk)
				jest = true
			else
				m.CFrame = DALEKO
			end
		end
		if poza > 0 and not jest then -- rzeźba jeszcze się buduje: ciemny klocek, uszy i oczy z puli
			ef:_plytka(40 + 3 * i, H * CF(0, 2.6 * sk, 0), V3(2.4, 4.4, 1.8) * sk, CZERN)
			ef:_plytka(41 + 3 * i, H * CF(0, 5.2 * sk, 0), V3(2.6, 0.8, 0.9) * sk, OBRYS)
			ef:_plytka(42 + 3 * i, H * CF(0, 3.7 * sk, -0.95 * sk), V3(1.7, 0.5, 0.2) * sk, OKO)
		end
	end
end

local function dziura(ef: any, s: any, q: number) -- eliptyczna dziura w stronach z dziewięciu płytek: obrys, półmrok, czerń; podskakuje przy każdym cieniu
	local STRONA, bum = s.cf * kartka(s), 0
	for _, C in CIENIE do
		bum = max(bum, 1 - abs(q - C[1] - 0.05) / 0.07, 1 - abs(q - C[3] - NUREK) / 0.07)
	end
	local k = sprezyscie(clamp((q - 0.03) / 0.24, 0, 1)) * (1 + 0.16 * max(0, bum)) * (1 - gladko(CISZA, CISZA + 0.12, q)) -- po ostatnim cieniu dziura się zamyka
	for w = 1, 3 do
		local r = ({ 1, 0.84, 0.66 })[w] * k
		for j = 1, 3 do
			local bok = ({ V3(3.3, 0.9, 0), V3(2.6, 1.6, 0), V3(1.7, 2.1, 0) })[j]
			ef:_plytka(3 * (w - 1) + j, STRONA * CF(0, 0, 0.03 * w + 0.008 * j), bok * r + V3(0, 0, 0.06 * min(1, 9 * k)), if w == 1 then OBRYS elseif w == 2 then MROK else CZERN)
		end
	end
end

local function para(ef: any, cf: CFrame, sk: number, otw: number) -- jedna para oczu bliżej kamery (ta z dziury i ta z ciszy)
	local m = ef.najCO and ef.najCO[OCZU + 1]
	if m then
		if sk < 0.05 then m.CFrame = DALEKO else poloz(m, "naj_cien_oko", cf, V3(1, max(0.08, otw), 1) * sk) end
	else
		for zn = -1, 1, 2 do ef:_plytka(38 + zn, cf * CF(0.55 * zn * sk, 0, 0), V3(0.62, 0.8 * max(0.08, otw), 0.2) * sk, OKO) end
	end
end
local function sciana(ef: any, s: any, q: number, wyb: number, ga: number) -- oczy stoją w miejscu, tylko się otwierają i mrugają
	for i = 1, OCZU do
		local m = ef.najCO and ef.najCO[i]
		if not m then break end
		local o = OCZY[i]
		local otw
		if wyb < 0 then otw = sprezyscie(clamp((q - o[3]) / 0.14, 0, 1)) * (1 - gladko(CISZA - 0.10, CISZA - 0.02, q))
		else otw = sprezyscie(clamp((wyb - 0.12 - 0.36 * o[4]) / 0.16, 0, 1)) * ga end
		if otw < 0.04 then m.CFrame = DALEKO continue end
		local okres = 1.3 + 1.1 * o[4]
		otw *= max(0.10, mruga((q + 3 * o[4]) % okres))
		poloz(m, "naj_cien_oko", s.cf * o[1], V3(1, otw, 1) * o[2])
	end
end

local CHWILE: { any } = { { "AKT", 0, "naj_cien_mrok" }, { "AKT", 0.12, "naj_cien_oczy" } }
for i, C in CIENIE do table.insert(CHWILE, { "AKT", C[1], "naj_cien_hop", i }) end
table.insert(CHWILE, { "AKT", 1.45, "naj_cien_bieg" })
for i, x in WEJSCIA do table.insert(CHWILE, { "AKT", x + 0.8 * NUREK, "naj_cien_wskok", i }) end
for _, x in { { CISZA + 0.02, "naj_cien_cisza" }, { CISZA + 0.16, "naj_cien_mrug" }, { CISZA + 0.31, "naj_cien_mrug" } } do table.insert(CHWILE, { "AKT", x[1], x[2] }) end
table.insert(CHWILE, { "WYBUCH", 0, "naj_cien_wybuch" })
table.insert(CHWILE, { "GODLO", 0.02, "naj_cien_chor" })

return {
	od = 0.35, akt = AKT,
	noc = NOC, odcien = RGB(226, 208, 255),
	kostek = { plastik = 6 },
	wzory = {
		{ "najCA", { { "naj_cien_a", rzezba("naj_cien_a") } }, KTO },
		{ "najCB", { { "naj_cien_b", rzezba("naj_cien_b") } }, KTO },
		{ "najCH", { { "naj_cien_hura", rzezba("naj_cien_hura") } }, KTO },
		{ "najCO", { { "naj_cien_oko", rzezba("naj_cien_oko") } }, OCZU + 1 },
	},
	chwile = CHWILE,
	kotek = function(_, q: number, wyb: number)
		local p1 = CIENIE[1][1]
		local hop = gladko(p1, p1 + 0.07, q) * (1 - gladko(p1 + 0.10, p1 + 0.30, q))
		local bieg = gladko(1.38, 1.55, q) * (1 - gladko(WRACA + 0.1, WRACA + 0.35, q))
		local ci = gladko(CISZA - 0.05, CISZA + 0.15, q) * (if wyb > 0 then 1 - gladko(0, 0.15, wyb) else 1)
		local lewo = klucze(GLOWA, min(q, 1.4), 2) * (1 - gladko(1.38, 1.55, q)) - 38 * cos(PRAWO + obrot(q)) * bieg
		return {
			skok = 0.5 * hop, sklon = 8 * gladko(0, 0.25, q) * (1 - gladko(p1, p1 + 0.08, q)) - 12 * hop + 6 * ci,
			strach = max(0.75 * hop, 0.35 * gladko(p1, p1 + 0.2, q), 0.9 * ci), kuca = 0.22 * ci,
			glowa = { 10 * gladko(p1, p1 + 0.15, q) * (1 - ci) + 6 * ci, lewo },
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		return { V3(k[2], k[3], k[4]), V3(k[5], k[6], k[7]), k[8], gladko(0, 0.36, q) * (1 - gladko(0.03, 0.5, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		for i = 1, 6 do -- sześć klocków dokłada nocną ścianę z lewej (dwie kolumny po trzy), bo kamera patrzy z boku, a szeroki telefon widzi dalej
			local u = (1 - (1 - clamp((q - 0.25 - 0.03 * i) / 0.34, 0, 1)) ^ 3) * ga
			ef:_plytka(ef.najP.p + i, s.cf * CF(if i > 3 then -50.3 else -41.0, ((i - 1) % 3 + 0.42) * 12, if i > 3 then 1.3 else -10.0) * KAT(0, rad(if i > 3 then 62 else 39), 0), V3(15 * u, 12 * u, 1.5), NOC[i % 2 + 1])
		end
		if o.zam > 0.3 then schowaj(ef) return end
		sciana(ef, s, q, wyb, ga)
		if wyb < 0 then
			local STRONA = kartka(s)
			local sr = STRONA * V3(0, 0, 0.1)
			dziura(ef, s, q)
			rojenie(ef, s, q, sr)
			if q < CIENIE[1][1] + 0.05 then -- ktoś mruga z dziury
				para(ef, s.cf * STRONA * CF(0, 0.05, 0.24) * KAT(0, pi, 0), 0.85 * gladko(0.12, 0.2, q) * (1 - gladko(CIENIE[1][1], CIENIE[1][1] + 0.04, q)), mruga(q - 0.24))
			else -- jedna para oczu w ciszy: mrug, mrug i wielkie oczy tuż przed wybuchem
				local x = q - CISZA
				local ku = V3(2.4, 8.0, 5.0)
				local miej = V3(0, 7.0 + 0.10 * sin(5 * q), -4.6)
				para(ef, s.cf * CFrame.lookAt(miej, ku), 1.75 * sprezyscie(clamp(x / 0.10, 0, 1)) * (1 + 0.35 * gladko(-0.07, 0, wyb)), mruga(x - 0.16) * mruga(x - 0.31))
			end
			return
		end
		for _, k in { "najCA", "najCB" } do for _, m in ef[k] or {} do m.CFrame = DALEKO end end
		para(ef, DALEKO, 0, 1)
		local g = o.g or -1
		local srG: Vector3, gb = o.srG, o.gb or 0
		if not s.kamP then return end
		local w = gladko(0, 0.36, g) -- z lotu po wybuchu prosto na miejsce za godłem
		for i, m in ef.najCH or {} do
			local a = rad(29) * (i - 5)
			local skad = s.cf * KSIAZKA
			local d1 = ((s.kamP - skad) * V3(1, 0.62, 1)).Unit
			local d = if w > 0 then ((s.kamP - srG) * V3(1, 0.62, 1)).Unit else d1
			local function wokol(dd: Vector3): (Vector3, Vector3) local x = Y:Cross(dd).Unit return x * sin(a) + dd:Cross(x) * cos(a), x end
			local k1, k2 = wokol(d1), wokol(d)
			local v = 9 + 2.5 * (i % 3)
			local p = skad + k1 * (0.6 + v * (1 - exp(-2.6 * wyb)) / 2.6) + d1 * (0.6 + 0.5 * (i % 3)) - Y * 2.5 * wyb * wyb
			local sk = 0.56 * min(1, 0.25 + 7 * wyb)
			local kier, przod = k1, d1
			if w > 0 then
				local fala = max(0, sin(2 * pi * (0.9 * g - 0.11 * i))) * gladko(0.5, 0.9, g)
				p = p:Lerp(srG + k2 * ((0.34 + 0.07 * fala) * gb) - d * (0.18 * gb), w)
				sk = mix(sk, 0.135 * gb, w)
				kier = k1:Lerp(k2, w).Unit
				przod = d1:Lerp(d, w).Unit
			end
			sk *= ga
			if sk < 0.03 then m.CFrame = DALEKO continue end
			local tyl = -(przod - kier * przod:Dot(kier)).Unit
			poloz(m, "naj_cien_hura", CFrame.fromMatrix(p, kier:Cross(tyl), kier, tyl), sk)
		end
	end,
}
