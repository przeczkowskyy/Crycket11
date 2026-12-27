--!strict
-- TWIN DRAGONS, najrzadszy zwykły skill w grze: strony pokrywają się łuską, z lewej jadeitową, z prawej karmazynową, i otwierają się na nich dwoje złotych oczu. Z oczu wystrzeliwują dwa smoki, podwójną spiralą
-- pną się dookoła piłki, stają naprzeciw siebie jak na banerze, ryczą i uderzają w nią nosami w tej samej chwili. Potem gonią się dookoła niej w kółko (to jest ich godło), aż wpadają w nią oba; cisza z jedną złotą kulą i wybuch.
-- Finał też jest własny: smoki rozwijają się z wybuchu w wieniec dookoła wielkiego godła, a gdy spada baner, siadają po jego bokach i pilnują go do końca.
-- Rzeźby z planszy starcia (Ataki/smoki). Każdy smok to głowa i człony na jednej szynie: głowa jedzie, każdy człon powtarza jej drogę chwilę później.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, wyjscie, sprezyscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.wyjscie, L.sprezyscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs, clamp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs, math.clamp, math.floor
local Y = Vector3.yAxis
local DALEKO = CF(0, 4000, 0)

local OCZY, STRZAL, STOJA, RYK, CIOS, WPADLY, AKT = 0.17, 0.46, 1.44, 1.50, 2.00, 2.74, 3.2 -- otwierają się oczy; smoki strzelają ze stron; stoją naprzeciw siebie; ryk; oba nosy na piłce; ogony zniknęły w kuli; wybuch
local KSIAZKA, NORM, WGORE = V3(0, 4.20, -3.66), V3(0, sin(rad(54)), cos(rad(54))), V3(0, cos(rad(54)), -sin(rad(54)))
local function kartka(s: any): CFrame return CFrame.fromMatrix((s.gdzie or KSIAZKA) + NORM * 0.10, Vector3.xAxis, WGORE, NORM) end -- wierzch kartek: X w prawo, Y w górę strony, Z w powietrze
local SRODEK = V3(0, 10.4, -5.6) -- tu wisi piłka
local JAD, KAR = { RGB(16, 146, 106), RGB(46, 211, 148), RGB(12, 118, 92) }, { RGB(184, 24, 54), RGB(244, 60, 64), RGB(152, 16, 50) }
local JAD_N, KAR_N, ZLOTO, KREM = E(RGB(62, 226, 160)), E(RGB(255, 74, 66)), E(RGB(255, 200, 66)), E(RGB(255, 240, 200))
local CIEMNY, BIALY = RGB(34, 16, 30), RGB(250, 246, 255)

---------------------------------------------------------------- rzeźby: kości z pliku Dane zlane w jedną siatkę; żuchwa jest jedna dla obu, kremowozłota jak ich brzuchy
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local KREMOWA = { F43C40 = "FFC034", FF7A5A = "FFE27A", FFC2A0 = "FFF3B4", CC1E3A = "D88A1E", FF8B6E = "FFE589", FFC9AA = "FFFBD0", F55557 = "FFC84C", DC3946 = "E6AB3C", E66F5D = "E6C978", E6AD9A = "E6D8AB", B91F41 = "C47C28", D33B52 = "DD9939" }
local function rzezba(klucz: string, plik: string, kosc: string, zamiana: { [string]: string }?)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("smoki"):WaitForChild(plik))
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, d in D.siatki do
			if d.kosc ~= kosc then continue end
			local T = Cegielki.trojkaty(d)
			for i = 1, #T, 4 do
				local p = {}
				for q = 0, 2 do
					local j = 3 * T[i + q]
					p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
				end
				local hex: string = D.barwy[T[i + 3]]
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex((if zamiana then zamiana[hex] else nil) or hex)
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = p[q], N, kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, {})
		BAZA[klucz] = m.Size
		return m
	end
end

---------------------------------------------------------------- szyny: { miejsce, grzbiet } co ćwierć studa, w układzie kotka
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
-- droga jadeitu: { od osi w prawo, wysokość, od osi ku kotkowi, grzbiet x, y, z }; karmazyn leci tak samo, tylko obrócony o pół obrotu dookoła osi
local DROGA = {
	{ -0.95, 4.2, 0, -1, 0, 0 }, { -2.1, 5.9, -0.6, -1, 0.3, 0 }, { -1.6, 7.5, -2.4, -0.6, 0.5, -0.8 }, { 1.4, 8.8, -2.6, 0.5, 0.6, -0.8 }, { 3.2, 10.6, -0.2, 1, 0.6, 0 }, { 1.7, 10.9, 2.2, 0.2, 0.7, 1 },
	{ -1.6, 8.6, 2.2, -0.2, 1, 0.5 }, { -4.6, 6.6, 1.0, -0.2, 1, 0.2 }, { -7.7, 6.7, 0, -1, 0.8, 0 }, { -9.0, 9.0, 0, -1, 0.6, 0 }, { -7.4, 11.1, 0, -0.2, 1, 0 }, { -4.9, 10.7, 0, 0, 1, 0 }, { -3.75, 10.2, 0, 0, 1, 0 },
}
local STOI, BIJE = 12, 13 -- numery węzłów: naprzeciw siebie; nos na piłce
local TORY: { Szyna } = {}
for nr = 1, 2 do
	local zn = if nr == 1 then 1 else -1
	local pk: { { Vector3 } } = {}
	for _, w in DROGA do table.insert(pk, { V3(zn * w[1], w[2], mix(KSIAZKA.Z, SRODEK.Z, gladko(4.3, 7, w[2])) + zn * w[3]), V3(zn * w[4], w[5], zn * w[6]) }) end
	for k = 0, 17 do -- pogoń dookoła piłki, zgodnie z ruchem wskazówek: jeden szeroki obrót, potem ciaśniej i do środka
		local a, r = rad(150 - 45 * k), if k < 9 then mix(3.7, 3.0, k / 9) else mix(3.0, 0.2, (k - 9) / 8)
		local kier = V3(zn * cos(a), zn * sin(a), 0)
		table.insert(pk, { SRODEK + kier * r + V3(0, 0, zn * 0.5 * (1 - k / 17)), kier })
	end
	TORY[nr] = szyna(pk)
end

---------------------------------------------------------------- smok: P[0 … ILE + 1] miejsca członów, G grzbiety, W grubości; H głowa, hs jej skala, kat: otwarcie paszczy w stopniach
local ILE = 18 -- członów jednego smoka
local GRUBOSC = { { 0, 0.92 }, { 0.12, 0.98 }, { 0.34, 1.06 }, { 0.62, 0.86 }, { 0.84, 0.58 }, { 1, 0.30 } }
local Z_CIALA, Z_OCZU = 1, 41 -- kostki z puli: 1–40 smoki z kostek, dopóki rzeźby się budują, 41–44 oczy smoków
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3 | number)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end
local function schowaj(ef: any)
	for _, pole in { "najCialo", "najGlowa", "najZuchwa" } do
		for _, m in ef[pole] or {} do m.CFrame = DALEKO end
	end
end
local function smok(ef: any, s: any, nr: number, P: { [number]: Vector3 }, G: { [number]: Vector3 }, W: { [number]: number }, H: CFrame, hs: number, kat: number, oko: number)
	local cf: CFrame = s.cf
	local gotowy = ef.najGlowa and ef.najZuchwa and ef.najCialo
	local kam: Vector3 = s.kamP or V3(0, 99, 0)
	for i = 1, ILE do
		local kier, w = P[i - 1] - P[i + 1], W[i]
		local dl = kier.Magnitude
		if dl < 0.02 then w = 0 end
		if w > 0.04 then
			local c = cf * CFrame.lookAlong(P[i], kier, G[i])
			w *= gladko(1.5, 3.6, (c.Position - kam).Magnitude)
			if gotowy then
				poloz(ef.najCialo[(nr - 1) * ILE + i], if nr == 1 then "naj_smoki_czlon_j" else "naj_smoki_czlon_k", c, V3(w, w, 0.54 * dl))
				continue
			elseif w > 0.04 then
				ef:_plytka(Z_CIALA - 1 + (nr - 1) * ILE + i, c, V3(1.7 * w, 1.7 * w, 0.52 * dl), if i % 2 == 0 then (if nr == 1 then JAD_N else KAR_N) else E((if nr == 1 then JAD else KAR)[1]))
			end
		end
		if gotowy then ef.najCialo[(nr - 1) * ILE + i].CFrame = DALEKO end
	end
	if hs < 0.04 then
		if gotowy then ef.najGlowa[nr].CFrame, ef.najZuchwa[nr].CFrame = DALEKO, DALEKO end
		return
	end
	local C = cf * H
	hs *= gladko(2.5, 5, (C.Position - kam).Magnitude)
	local Z = C * CF(0, 0, 0.3 * hs) * KAT(rad(-kat), 0, 0)
	if gotowy then
		poloz(ef.najGlowa[nr], if nr == 1 then "naj_smoki_glowa_j" else "naj_smoki_glowa_k", C, hs)
		poloz(ef.najZuchwa[nr], "naj_smoki_zuchwa", Z, hs)
	else
		ef:_plytka(Z_CIALA + 35 + nr, C * CF(0, 1.0 * hs, -0.6 * hs), V3(2.5, 2.4, 5.4) * hs, if nr == 1 then JAD_N else KAR_N)
		ef:_plytka(Z_CIALA + 37 + nr, Z * CF(0, -0.6 * hs, -1.8 * hs), V3(2.1, 0.8, 3.4) * hs, ZLOTO)
	end
	for zn = -1, 1, 2 do ef:_plytka(Z_OCZU + 2 * nr - 2 + (zn + 1) // 2, C * CF(V3(1.36 * zn, 1.5, -0.62) * hs), V3(0.42, 0.72 * oko, 1.32) * hs, if oko > 1.2 then KREM else ZLOTO) end
end

---------------------------------------------------------------- akt: jak daleko na szynie jest głowa i jaki duży jest smok
local W1, W2 = TORY[1].w, TORY[2].w
local function lot(w: { number }, dl: number)
	return { { STRZAL, 0 }, { 0.72, w[3] + 1 }, { 1.12, w[7] }, { STOJA, w[STOI] - 0.5 }, { 1.80, w[STOI] }, { 1.92, w[STOI] - 0.9 }, { CIOS, w[BIJE] }, { CIOS + 0.07, w[BIJE] + 0.05 }, { 2.42, w[BIJE + 9] }, { 2.62, dl }, { WPADLY, dl + 8 } }
end
local LOT = { lot(W1, TORY[1].dl), lot(W2, TORY[2].dl) }
local WIELKOSC = { { STRZAL, 0.30 }, { 0.72, 0.44 }, { 1.12, 0.54 }, { STOJA, 0.80 }, { CIOS + 0.05, 0.80 }, { 2.30, 0.52 }, { 2.62, 0.30 } }
local function smokAktu(ef: any, s: any, nr: number, q: number)
	local r, zn = TORY[nr], if nr == 1 then 1 else -1
	local D, sk = klucze(LOT[nr], q, 2), klucze(WIELKOSC, q, 2)
	local ryk = gladko(RYK, RYK + 0.10, q) * (1 - gladko(1.82, 1.93, q))
	local ods = 1.0 * sk
	local P, G, W = {}, {}, {}
	for i = 0, ILE + 1 do
		local d = D - (1.35 * sk + (i - 0.5) * ods)
		local p, st, g = punkt(r, d)
		local A = 0.26 * sk * gladko(0, 4, i) * gladko(0, 4, d) * (1 - gladko(CIOS, CIOS + 0.15, q))
		P[i] = p + g.Unit * (A * sin(0.75 * i - 9 * q)) + st:Cross(g) * (0.7 * A * sin(0.6 * i - 7 * q + 1 + nr))
		G[i] = g
		W[i] = klucze(GRUBOSC, clamp((i - 1) / (ILE - 1), 0, 1), 2) * sk * gladko(0, 1.6, d) * gladko(0, 1.8, r.dl - d)
	end
	local p, st, g = punkt(r, D)
	local hs = sk * sprezyscie(udzial(STRZAL, STRZAL + 0.24, q)) * gladko(0, 2.2, r.dl - D)
	p += V3(0, 0.12 * sin(5 * q + nr), 0) + V3(sin(61 * q + nr), cos(53 * q), 0) * (0.05 * ryk)
	local ku = V3(zn, 0.05, 0.16) -- w ryku i przed ciosem patrzy na drugiego, a pysk ma lekko ku kamerze
	local w = gladko(STOJA - 0.22, STOJA, q) * (1 - gladko(CIOS + 0.04, CIOS + 0.14, q))
	local cofa = gladko(1.80, 1.92, q) * (1 - gladko(1.93, CIOS, q))
	local H = CFrame.lookAlong(p, st:Lerp(ku.Unit, w), g:Lerp(Y, w)) * KAT(rad(13 * ryk + 10 * cofa - 6 * gladko(1.94, CIOS, q) * w), 0, rad(4 * sin(5 * q + 2 * nr)) * w)
	local kat = 8 + 4 * sin(8 * q + nr) + 32 * ryk + 10 * (1 - gladko(STRZAL + 0.1, 0.9, q)) - 8 * gladko(1.90, CIOS, q)
	smok(ef, s, nr, P, G, W, H, hs, max(0, kat), if ryk > 0.4 then 1.3 else 1)
end

---------------------------------------------------------------- strony: łuska i dwoje oczu. Te same kostki gładkie lecą potem w wybuchu.
local LUSEK, SZPARY, BRWI, PILKA = 0, 40, 42, 44 -- kostki gładkie: 1–40 łuski, 41–42 źrenice, 43–44 brwi, 45–56 piłka
local PLASTIKU = 56
local function strony(ef: any, s: any, q: number)
	local pg, S = ef.najP.p, kartka(s)
	local x = q - STRZAL
	if x > 0.36 then return end
	for nr = 1, 2 do
		local zn, B = if nr == 1 then -1 else 1, if nr == 1 then JAD else KAR
		for k = 1, 4 do
			for w = 1, 5 do
				local od = 0.01 + 0.035 * (k - 1) + 0.016 * abs(w - 3)
				local a = wyjscie(clamp((q - od) / 0.17, 0, 1), 3)
				if a <= 0 then continue end
				local i = (nr - 1) * 20 + (k - 1) * 5 + w
				local cf = S * CF(zn * (0.05 + 0.42 * (k - 1)), 0.44 * (w - 3), 0.05) * KAT(0, -zn * 1.9 * (1 - a), 0) * CF(zn * 0.21, 0, 0.05 * sin(9 * q - 1.1 * k + w)) * KAT(rad(11), 0, 0)
				local bok = V3(0.41, 0.46, 0.12) * (0.4 + 0.6 * a)
				if x > 0 then -- smok przebił stronę
					cf = S * CF(V3(zn * (0.26 + 0.42 * (k - 1)), 0.44 * (w - 3), 0.1) * (1 + 5.5 * x) + V3(0, 0, (4 + 7 * los(i, 3)) * x)) * KAT(9 * x * (los(i, 4) - 0.2), 11 * x * zn, 0)
					bok = V3(0.41, 0.46, 0.16) * (1 - x / 0.36)
				end
				ef:_plytka(pg + LUSEK + i, s.cf * cf, bok, B[(k + w) % 3 + 1])
			end
		end
		-- oko: dwie złote płytki, pionowa źrenica, błysk i ciężka brew; najpierw zerka na bok, potem prosto na kotka
		local ot = gladko(OCZY, OCZY + 0.12, q) * (1 - gladko(0, 0.06, x))
		if ot > 0.05 then
			local O = S * CF(zn * 0.93, -0.05, 0.22)
			local zr = mix(0.20, -0.08, gladko(0.31, 0.38, q)) * zn
			ef:_plytka(Z_OCZU + 2 * nr - 2, s.cf * O, V3(1.12, 0.40 * ot, 0.10), ZLOTO)
			ef:_plytka(Z_OCZU + 2 * nr - 1, s.cf * O, V3(0.76, 0.68 * ot, 0.14), ZLOTO)
			ef:_plytka(pg + SZPARY + nr, s.cf * O * CF(zr, 0, 0.05), V3(0.17 + 0.05 * gladko(0.31, 0.38, q), 0.62 * ot, 0.14), CIEMNY)
			ef:_plytka(Z_OCZU + 3 + nr, s.cf * O * CF(zr + 0.17, 0.14 * ot, 0.08), V3(0.13, 0.13 * ot, 0.14), KREM)
			ef:_plytka(pg + BRWI + nr, s.cf * O * CF(-zn * 0.02, 0.10 + 0.42 * ot, 0.10) * KAT(0, 0, zn * rad(17) * ot), V3(1.36, 0.20, 0.24) * (0.5 + 0.5 * ot), B[3])
		end
	end
end

---------------------------------------------------------------- piłka: schodkowa kula z sześciu brył i sześć ciemnych łat; po ciosie to już złota kula (kostki z puli 59–64)
local Z_KULI, Z_KREGU, Z_ISKIER = 58, 43, 65 -- z puli: 59–64 kula, 43–58 krąg uderzenia, 65–80 iskry
local BRYLY = { V3(1, 0.58, 0.58), V3(0.58, 1, 0.58), V3(0.58, 0.58, 1), V3(0.86, 0.86, 0.50), V3(0.86, 0.50, 0.86), V3(0.50, 0.86, 0.86) }
local LATY = { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) }
local function kula(ef: any, cf: CFrame, bok: Vector3, zlota: boolean)
	for i, b in BRYLY do
		if zlota then ef:_plytka(Z_KULI + i, cf, bok * b, if i > 3 then ZLOTO else KREM) else ef:_plytka(ef.najP.p + PILKA + i, cf, bok * b, BIALY) end
	end
	if zlota then return end
	for i, k in LATY do
		ef:_plytka(ef.najP.p + PILKA + 6 + i, cf * CF(k * bok * 0.485), bok * (V3(0.34, 0.34, 0.34) - V3(abs(k.X), abs(k.Y), abs(k.Z)) * 0.27), CIEMNY)
	end
end
local WISI = V3(0, 6.7, -3.9) -- tu kula wisi w ciszy
local function pilka(ef: any, s: any, q: number, wyb: number)
	local cf: CFrame = s.cf
	if q < STRZAL + 0.08 or wyb >= 0 then return end
	local y = klucze({ { STRZAL + 0.08, KSIAZKA.Y }, { 0.88, 9.9 }, { 1.06, SRODEK.Y + 0.35 }, { 1.4, SRODEK.Y } }, q, 2)
	local p = V3(0, y, mix(KSIAZKA.Z, SRODEK.Z, gladko(4.3, 7, y))) + V3(0, 0.10 * sin(4 * q), 0) * gladko(1.2, 1.6, q)
	p = p:Lerp(WISI + V3(0, 0.06 * sin(9 * q), 0), gladko(WPADLY - 0.10, WPADLY + 0.22, q)):Lerp(KSIAZKA, gladko(-0.13, 0, wyb) ^ 2)
	local x = q - CIOS
	local zlota = x > 0
	local bok = 2.0 * gladko(STRZAL + 0.06, 0.95, q)
	local spl = if zlota then exp(-13 * x) * cos(26 * x) else 0
	if zlota then bok *= mix(1, 0.86, gladko(0, 0.3, x)) + 0.16 * gladko(2.50, WPADLY, q) * (1 - gladko(WPADLY, WPADLY + 0.18, q)) - 0.34 * gladko(WPADLY, WPADLY + 0.25, q) end
	local obr = KAT(0.5 + 2.2 * q, 3.1 * q + 6 * gladko(CIOS, WPADLY, q), 0)
	if zlota then obr = KAT(0, 0, 0.7 * sin(2 * q)) end
	kula(ef, cf * CF(p) * obr, V3(bok * (1 - 0.34 * spl), bok * (1 + 0.28 * spl), bok * (1 + 0.20 * spl)), zlota)
	-- krąg z obu barw po ciosie
	if x > 0 and x < 0.46 then
		local u = x / 0.46
		for i = 1, 16 do
			local a = 2 * pi * (i - 0.5) / 16
			local r = 1.3 + 7.6 * wyjscie(u, 3)
			ef:_kostka(Z_KREGU - 1 + i, cf * CF(SRODEK + V3(r * cos(a), r * sin(a), 0.4)) * KAT(0, 0, a), 0.95 * (1 - u) ^ 0.8 * min(1, 8 * u + 0.3), if i % 4 == 0 then ZLOTO elseif cos(a) < 0 then JAD_N else KAR_N)
		end
	end
	-- w ciszy krążą dookoła kuli tylko dwie iskry: tyle zostało ze smoków
	local z = q - (WPADLY + 0.02)
	if z > 0 then
		local r = 1.35 * gladko(0, 0.14, z) * (1 - gladko(-0.16, -0.02, wyb))
		for nr = 1, 2 do
			for j = 0, 2 do
				local a = pi * nr - 7 * z + 0.42 * j
				ef:_kostka(Z_ISKIER + 3 * nr + j, cf * CF(p + V3(r * cos(a), 0.42 * r * sin(a), 0.8 * r * sin(a))), (0.30 - 0.07 * j) * min(1, r), if nr == 1 then JAD_N else KAR_N)
			end
		end
	end
end
-- iskry za głowami: zostają w powietrzu tam, gdzie smok przed chwilą był
local function iskry(ef: any, s: any, q: number)
	if q < STRZAL + 0.37 or q > WPADLY then return end -- dopiero gdy znikną łuski, inaczej naraz ruszałoby się ponad 90 części
	for i = 1, 16 do
		local nr = i % 2 + 1
		local c = (q + 0.42 * los(i, 1)) / 0.42
		local x, k = c % 1 * 0.42, floor(c)
		local t0 = q - x
		if t0 < STRZAL + 0.03 or (t0 > STOJA - 0.05 and t0 < CIOS) then continue end
		local p = punkt(TORY[nr], klucze(LOT[nr], t0, 2))
		local v = V3(los(k, i) - 0.5, los(k, i + 40) - 0.4, los(k, i + 80) - 0.5) * 5
		ef:_kostka(Z_ISKIER - 1 + i, s.cf * CF(p + v * x - V3(0, 5 * x * x, 0)) * KAT(4 * x + i, 3 * x, 0), (0.24 + 0.24 * los(k, i + 9)) * (1 - x / 0.42), if los(k, i + 5) < 0.3 then ZLOTO elseif nr == 1 then JAD_N else KAR_N)
	end
end

---------------------------------------------------------------- finał: wieniec dookoła wielkiego godła, potem dwie głowy po bokach książki
local WIENIEC = CF(0.1, 13.0, -11.4) * KAT(rad(20), 0, 0) -- płaszczyzna wieńca: przodem do kamery, która patrzy z dołu
local OSX, OSY = 10.3, 7.3 -- półosie wieńca
local STRAZ: { Szyna } = {} -- od ogona do głowy, jadeit z lewej
for nr = 1, 2 do
	local zn = if nr == 1 then 1 else -1
	local pk: { { Vector3 } } = {}
	for _, w in {
		{ 1.4, 1.6, -6.6, 0, 1, 0 }, { -1.6, 1.3, -7.6, 0, 1, 0 }, { -4.8, 1.4, -8.2, 0, 1, 0 }, { -7.6, 2.0, -7.2, -0.6, 1, 0 }, { -9.0, 3.6, -5.6, -1, 0.5, 0 }, { -8.6, 5.4, -4.8, -1, 0.6, 0 }, { -7.0, 6.3, -4.6, -0.3, 1, 0 }, { -5.2, 5.9, -4.4, 0, 1, 0 }, { -4.2, 5.6, -4.2, 0, 1, 0 },
	} do table.insert(pk, { V3(zn * w[1], w[2], w[3]), V3(zn * w[4], w[5], w[6]) }) end
	STRAZ[nr] = szyna(pk)
end
local function smokFinalu(ef: any, s: any, nr: number, wyb: number, zb: number, fin: number, ga: number)
	local zn = if nr == 1 then 1 else -1
	local w = gladko(-0.12, 0.62, zb) -- 0: w wieńcu, 1: na straży
	local sk, hsk = mix(0.98, 0.50, w) * ga, 1
	local fi0 = 3.75 + (nr - 1) * pi + 3.4 * exp(-4.2 * wyb) - 0.85 * wyb -- jadeit jedzie w górę po lewej, karmazyn w dół po prawej
	local ods = 1.0 * sk
	local r = STRAZ[nr]
	local ryk = if fin > 0 then gladko(0, 0.12, fin) * (1 - gladko(0.75, 1.1, fin)) else 0
	local P, G, W = {}, {}, {}
	local function gdzie(off: number, i: number): (Vector3, Vector3, number)
		local u = wyjscie(clamp((wyb - 0.06 - 0.012 * i) / 0.62, 0, 1), 3) -- rozwija się z wybuchu od głowy do ogona
		local a = fi0 + off / 8.8 + 2.2 * (1 - u)
		local e = V3(cos(a), sin(a), 0)
		local p = (KSIAZKA + (WIENIEC.Position - KSIAZKA) * u) + WIENIEC.Rotation * V3(OSX * u * e.X, OSY * u * e.Y, 1.3 * sin(a + 0.6))
		local g = WIENIEC.Rotation * e
		if w > 0 then
			local p2, _, g2 = punkt(r, r.dl - off)
			p2 += V3(0, 0.10 * sin(1.9 * wyb + 0.5 * i + nr) * gladko(0, 5, i) + 0.10 * sin(1.7 * wyb + nr), 0)
			p, g = p:Lerp(p2, w), g:Lerp(g2, w)
		end
		return p, g, u
	end
	for i = 0, ILE + 1 do
		local off = 1.35 * sk + (i - 0.5) * ods
		local p, g, u = gdzie(off, i)
		local A = 0.30 * sk * gladko(0, 4, i)
		P[i], G[i] = p + g.Unit * (A * sin(0.75 * i + 6 * wyb)), g
		W[i] = klucze(GRUBOSC, clamp((i - 1) / (ILE - 1), 0, 1), 2) * sk * min(1, 3 * u)
	end
	local p, g, u = gdzie(0, 0)
	local p2 = gdzie(0.8, 0)
	local st = (p - p2).Unit
	local ku = V3(zn, 0.04 + 0.30 * ryk + 0.05 * sin(1.3 * wyb + nr), 0.34).Unit -- pilnuje godła, ale zerka na gracza
	st, g = st:Lerp(ku, w), g:Lerp(Y, w)
	local H = CFrame.lookAlong(p + V3(sin(61 * wyb), cos(53 * wyb), 0) * (0.04 * ryk), st, g)
	smok(ef, s, nr, P, G, W, H, sk * hsk * min(1, 4 * u), 8 + 4 * sin(3 * wyb + nr) + 30 * max(ryk, gladko(0.15, 0.3, wyb) * (1 - gladko(1.0, 1.4, wyb))), if ryk > 0.4 then 1.3 else 1)
end
local ODLAMKOW = 28
local function final(ef: any, s: any, wyb: number, o: any)
	local cf: CFrame = s.cf
	local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
	local g, gb, fin = o.g, o.gb, o.fin or -1
	local zb = s.e - s.os.BANER
	if wyb > 0.02 and ga > 0.03 then
		for nr = 1, 2 do smokFinalu(ef, s, nr, wyb, zb, fin, ga) end
	else schowaj(ef) end
	if o.zam > 0 then return end
	local tw: number = o.tw or wyb
	-- łuski z wybuchu: wylatują na boki swoimi barwami, zawisają i składają się w godło
	if g < 0 then
		local x = clamp(wyb / (s.os.GODLO - s.os.WYBUCH), 0, 1)
		local x1, x2 = wyjscie(min(1, x / 0.62), 3), clamp((x - 0.60) / 0.40, 0, 1) ^ 2
		local cel = cf:PointToObjectSpace(o.srG)
		for i = 1, ODLAMKOW do
			local zn = if i % 2 == 0 then 1 else -1
			local a = zn * (0.15 + 1.35 * los(i, 1))
			local kier = V3(sin(a) * 1.25, cos(a) * 0.95 + 0.25, 0.5 * (los(i, 2) - 0.4))
			local p = KSIAZKA + kier * ((3.0 + 5.0 * los(i, 4)) * x1)
			ef:_plytka(ef.najP.p + LUSEK + i, cf * CF(p:Lerp(cel, x2)) * KAT(6 * tw * los(i, 6) + i, 5 * tw + 2 * i, 0), V3(1, 1, 0.42) * ((0.62 + 0.42 * los(i, 5)) * min(1, 9 * x) * (1 - 0.35 * x2)), (if zn < 0 then JAD else KAR)[i // 2 % 3 + 1])
		end
	end
	-- krąg złotych kostek, najpierw ze stron, potem od godła
	local x = if g < 0 then wyb / 0.45 else g / 0.6
	if x < 1 then
		local K = if g < 0 then cf * kartka(s) else o.ekran or CF(o.srG)
		for i = 1, 16 do
			local a = 2 * pi * (i - 0.5) / 16
			local r = if g < 0 then 0.8 + 6.0 * wyjscie(x, 3) else gb * (0.35 + 0.62 * wyjscie(x, 3))
			ef:_kostka(Z_KREGU - 1 + i, K * CF(r * cos(a), r * sin(a), if g < 0 then 0.5 else -0.6) * KAT(0, 0, a), (if g < 0 then 0.62 else 0.9) * (1 - x) ^ 0.7, if i % 2 == 0 then ZLOTO elseif cos(a) < 0 then JAD_N else KAR_N)
		end
	end
	if g < 0 or not o.ekran then return end
	-- dziesięć promieni za godłem: na przemian jadeit i karmazyn, na końcach złoto
	if ef.najCialo then
		for i = 1, 20 do
			local p, dalej = (i - 1) // 2, (i - 1) % 2
			local wz = wyjscie(clamp((g - 0.12 - 0.02 * p - 0.10 * dalej) / 0.34, 0, 1), 3)
			if dalej == 1 and fin > 0 then break end
			if wz < 0.05 then continue end
			local a = 2 * pi * p / 10 + 0.32 * g
			local dl = (if dalej == 0 then 0.30 else 0.50) * wz * (1 + (if fin > 0 then 0.5 * exp(-3 * fin) else 0) + 0.05 * sin(3 * g + 2.1 * p))
			ef:_plytka(i, o.ekran * KAT(0, 0, a) * CF(0, gb * ((if dalej == 0 then 0.50 else 0.84) + dl / 2), -0.14 * gb), V3(gb * (if dalej == 0 then 0.09 else 0.16), gb * dl, 0.05 * gb), if dalej == 1 then ZLOTO elseif p % 2 == 0 then JAD_N else KAR_N)
		end
	end
	-- pełna liczba: oba ryczą, a z paszcz strzelają iskry w swoich barwach
	if fin > 0 and fin < 1.3 and ef.najCialo then
		for i = 1, 20 do
			local nr = i % 2 + 1
			local zn = if nr == 1 then 1 else -1
			local z = fin - 0.08 - 0.022 * i
			if z <= 0 or z > 0.7 then continue end
			local p = V3(zn * -2.6, 6.4, -3.9) + V3(zn * (3 + 4 * los(i, 1)), 9 + 5 * los(i, 2), 1.5 * los(i, 3)) * z - V3(0, 11 * z * z, 0)
			ef:_kostka(20 + i, cf * CF(p) * KAT(5 * z + i, 4 * z, 0), (0.34 + 0.2 * los(i, 4)) * (1 - z / 0.7) ^ 0.6, if i % 5 == 0 then ZLOTO elseif nr == 1 then JAD_N else KAR_N)
		end
	end
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.36, 0.6, 9.7, 0.2, 0, 4.1, -3.5, 41 }, { STRZAL + 0.02, 0.6, 9.6, 1.0, 0, 4.8, -3.8, 45 }, { 0.86, 0.5, 7.7, 6.9, 0, 7.8, -5.4, 63 }, { STOJA, 0.3, 6.9, 7.8, 0, 8.0, -5.6, 62 },
	{ 1.92, 0.2, 6.8, 7.3, 0, 8.1, -5.6, 59 }, { CIOS + 0.06, 0.2, 6.9, 7.6, 0, 8.2, -5.6, 61 }, { 2.60, 0.3, 8.2, 6.6, 0, 9.4, -5.4, 53 }, { 2.95, 0.5, 9.5, 4.4, 0, 6.5, -4.1, 47 }, { AKT, 0.8, 9.9, 3.6, 0, 5.9, -3.9, 44 }, { AKT + 0.6, 1.0, 8.4, 5.0, 0, 8.4, -5.0, 54 },
}

return {
	od = 0.35, akt = AKT,
	finalWlasny = true, wiersz = { V3(0.10, 13.2, -11.0), 10.8, V3(0, 7.30, -4.40), 2.40, 1, 2 }, -- godło trochę mniejsze niż zwykle, bo dookoła jest wieniec
	noc = { RGB(40, 50, 116), RGB(58, 46, 128) }, odcien = RGB(255, 250, 244),
	kostek = { plastik = PLASTIKU },
	wzory = {
		{ "najGlowa", { { "naj_smoki_glowa_j", rzezba("naj_smoki_glowa_j", "DaneJadeitu", "Glowa") }, { "naj_smoki_glowa_k", rzezba("naj_smoki_glowa_k", "DaneKarmazynu", "Glowa") } }, 1 },
		{ "najZuchwa", { { "naj_smoki_zuchwa", rzezba("naj_smoki_zuchwa", "DaneKarmazynu", "Zuchwa", KREMOWA) } }, 2 },
		{ "najCialo", { { "naj_smoki_czlon_j", rzezba("naj_smoki_czlon_j", "DaneCzlonow", "JA") }, { "naj_smoki_czlon_k", rzezba("naj_smoki_czlon_k", "DaneCzlonow", "KA") } }, ILE },
	},
	chwile = {
		{ "AKT", 0.02, "naj_smoki_luski" }, { "AKT", OCZY, "naj_smoki_oczy" }, { "AKT", STRZAL, "naj_smoki_strzal" }, { "AKT", RYK, "naj_smoki_ryk" }, { "AKT", CIOS, "naj_smoki_cios" }, { "AKT", CIOS + 0.10, "naj_smoki_wir" },
		{ "WYBUCH", 0, "naj_smoki_wybuch" }, { "BANER", 0.50, "naj_smoki_straz" }, { "PELNA", 0, "naj_smoki_ryk2" },
	},
	kotek = function(_, q: number, wyb: number)
		if wyb >= 0 then return { glowa = { 0, 0 } } end
		local g = gladko(STRZAL - 0.02, STRZAL + 0.20, q) * (1 - gladko(-0.44, -0.16, wyb))
		local ryk = gladko(RYK - 0.04, RYK + 0.10, q) * (1 - gladko(1.84, 1.96, q))
		local bok = klucze({ { STRZAL, 0 }, { 0.70, -22 }, { 0.95, 26 }, { 1.22, -20 }, { STOJA, 14 }, { 1.7, -14 }, { CIOS, 0 }, { 2.2, 12 }, { 2.36, -12 }, { 2.5, 8 }, { WPADLY, 0 } }, q, 2)
		local x = q - CIOS
		return {
			skok = 0.55 * sin(pi * udzial(STRZAL, STRZAL + 0.30, q)) + (if x > 0 then 0.35 * sin(pi * min(1, x / 0.26)) else 0),
			kuca = 0.10 * gladko(OCZY, OCZY + 0.10, q) * (1 - gladko(STRZAL - 0.03, STRZAL + 0.05, q)) + 0.30 * ryk,
			sklon = -9 * gladko(OCZY, OCZY + 0.10, q) * (1 - gladko(0.9, 1.3, q)) - 8 * ryk - (if x > 0 then 10 * exp(-5 * x) * min(1, 20 * x) else 0),
			strach = max(0.6 * gladko(OCZY, OCZY + 0.08, q) * (1 - gladko(0.9, 1.2, q)), ryk, if x > 0 then exp(-4 * x) else 0),
			glowa = { klucze({ { STRZAL, 0 }, { 0.80, 34 }, { STOJA, 42 }, { 2.6, 40 }, { WPADLY + 0.16, 22 }, { AKT, 0 } }, q, 2) * g, bok * g + 3 * ryk * sin(47 * q) },
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local tr = 0
		for _, w in { { STRZAL, 0.10 }, { RYK, 0.09 }, { CIOS, 0.20 } } do
			local x = q - w[1]
			if x > 0 then tr += w[2] * exp(-6 * x) * min(1, 24 * x) end
		end
		return { V3(k[2], k[3], k[4]), V3(k[5] + tr * sin(57 * q), k[6] + tr * cos(49 * q), k[7]), k[8] - 14 * tr, gladko(0, 0.30, q) * (1 - gladko(0.02, 0.42, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		if wyb >= 0 then return final(ef, s, wyb, o) end
		strony(ef, s, q)
		pilka(ef, s, q, wyb)
		if q > STRZAL and q < WPADLY then
			for nr = 1, 2 do smokAktu(ef, s, nr, q) end
			if ef.najCialo and not (q > CIOS and q < CIOS + 0.46) then iskry(ef, s, q) end
		else schowaj(ef) end
	end,
}
