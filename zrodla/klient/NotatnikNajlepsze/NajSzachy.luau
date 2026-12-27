--!strict
-- ROYAL CHECKMATE: z książki rozwija się szachownica, a na nią wyskakuje piłka w koronie, która udaje króla. Figury spadają z ciężkim hukiem i pole po polu zabierają jej drogę: ona hop w bok, a tam już stoi następna.
-- Gdy kuli się na środku, rośnie nad nią cień i z nieba spada wielka złota królowa: mat. Figury padają jak domino, plansza zwija się do książki i zostaje sama korona: kręci się w ciszy, wpada w strony i wybuch.
-- Potem ta sama korona siedzi już na godle.
-- Rzeźby z planszy starcia (Ataki/szachy: DaneFigur, DaneKrolowej). Wszystko stoi na TAFLI: pole (c, r) to kolumna 1–5 od lewej i rząd 1–5 od książki.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, los, klucze, udzial, wyjscie, E = L.gladko, L.mix, L.los, L.klucze, L.udzial, L.wyjscie, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, exp, rad, abs = math.sin, math.cos, math.pi, math.max, math.min, math.exp, math.rad, math.abs
local Y = Vector3.yAxis
local DALEKO = CF(0, 4000, 0)

local WYSKOK, CIEN, MAT, ZWIJA, CISZA, AKT = 0.34, 1.38, 1.78, 2.22, 2.62, 3.05 -- piłka wyskakuje z książki; rośnie cień; uderza królowa; plansza się zwija; została korona; wybuch
local KSIAZKA = V3(0, 4.20, -3.66)
local F = 2.6 -- bok pola
local TAFLA = CF(0, 4.9, -4.7) * KAT(rad(14), 0, 0) -- bliższy brzeg planszy leży na górnym brzegu książki, dalszy jest trochę wyżej, więc pola widać z kamery
local function pole(c: number, r: number): CFrame return TAFLA * CF((c - 3) * F, 0, -(r - 0.5) * F) end
local BIEL, CIEMNE, ZLOTO, ZLOTO2, LILA = RGB(244, 238, 252), RGB(70, 52, 140), RGB(255, 230, 118), RGB(255, 196, 78), RGB(150, 74, 230)
local ZLOTO_N, KREM_N, LILA_N, BIEL_N = E(RGB(255, 200, 70)), E(RGB(255, 246, 214)), E(RGB(172, 98, 255)), E(RGB(226, 216, 244))
local CIEMNY, BIALY = RGB(34, 22, 50), RGB(250, 246, 255)

---------------------------------------------------------------- rzeźby: kość z pliku Dane w jednej siatce
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, plik: string, kosc: string, jasniej: number?)
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("szachy"):WaitForChild(plik))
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
				local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]]):Lerp(RGB(255, 238, 150), jasniej or 0)
				for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = p[q], N, kol, Cegielki.uv(p[q], N, D.krok) end
				table.insert(t, { k + 1, k + 2, k + 3 })
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, {})
		BAZA[klucz] = m.Size
		return m
	end
end
local function poloz(m: any, klucz: string, cf: CFrame, sk: Vector3)
	m.Size = BAZA[klucz] * sk
	m.CFrame = cf
end

---------------------------------------------------------------- co kiedy spada
-- { co, która sztuka, kolumna, rząd, sekunda uderzenia, obrót }: kolejność taka, że każda ląduje tam, skąd piłka właśnie uciekła
local FIGURY = {
	{ "Wieza", 1, 2, 3, 0.64, 0 }, { "Goniec", 1, 4, 4, 0.84, 0 }, { "Wieza", 2, 4, 3, 1.01, 0 }, { "Kon", 1, 2, 2, 1.14, -0.62 }, { "Kon", 2, 4, 2, 1.25, 0.62 }, { "Goniec", 2, 2, 4, 1.35, 0 },
}
local SK, SK_K = 0.46, 0.35 -- skala figur i królowej
local UDERZENIA = { { MAT, 3, 3, 2.0 } } -- { sekunda, kolumna, rząd, siła }: od nich faluje cała plansza
for _, f in FIGURY do table.insert(UDERZENIA, { f[5] :: number, f[3] :: number, f[4] :: number, 0.36 }) end
local function fala(c: number, r: number, q: number): number -- o ile ugięło się pole
	local y = 0
	for _, u in UDERZENIA do
		local d = math.sqrt((c - u[2]) ^ 2 + (r - u[3]) ^ 2)
		local x = q - u[1] - 0.026 * d
		if x > 0 and x < 0.6 then y -= u[4] * exp(-7.5 * x) * cos(17 * x) * min(1, 18 * x) / (1 + 0.55 * d) end
	end
	return y
end
-- postoje piłki: { ląduje, rusza, kolumna, rząd }
local POSTOJE = { { 0.56, 0.65, 3, 3 }, { 0.79, 0.85, 4, 3 }, { 0.96, 1.02, 4, 2 }, { 1.11, 1.16, 3, 2 }, { 1.29, 9, 3, 3 } }

---------------------------------------------------------------- plansza: 25 pól rozwija się rzędami jak dywan, każdy rząd przewraca się przez brzeg poprzedniego
local PLANSZY, RAMKI, PILKA, KORONA, CIENIA = 0, 25, 29, 41, 50 -- kostki gładkie: 1–25 pola, 26–29 złoty brzeg, 30–41 piłka, 42–50 korona, 51–52 cień królowej
local PLASTIKU = 52
local function rozwiniete(r: number, q: number): number -- 0: rzędu nie ma, 1: leży
	local od = 0.03 + 0.062 * (r - 1)
	return gladko(od, od + 0.17, q) * (1 - gladko(ZWIJA + 0.055 * (5 - r), ZWIJA + 0.055 * (5 - r) + 0.15, q))
end
local function plansza(ef: any, s: any, q: number)
	local pg = ef.najP.p
	for r = 1, 5 do
		local a = rozwiniete(r, q)
		if a < 0.03 then continue end
		for c = 1, 5 do
			local z = TAFLA * CF((c - 3) * F, 0, -(r - 1) * F) * KAT(rad(172) * (1 - a), 0, 0) * CF(0, -0.2 + fala(c, r, q), -F / 2)
			ef:_plytka(pg + PLANSZY + (r - 1) * 5 + c, s.cf * z, V3(F - 0.05, 0.42, (F - 0.05) * min(1, 0.3 + 3 * a)), if (c + r) % 2 == 0 then CIEMNE else BIEL)
		end
	end
	-- złoty brzeg rośnie razem z planszą
	local dl = 0
	for r = 1, 5 do dl += F * gladko(0.55, 1, rozwiniete(r, q)) end
	if dl > 0.1 then
		for i = 1, 4 do
			local bok = if i % 2 == 0 then 1 else -1
			local cf, roz
			if i <= 2 then cf, roz = CF(bok * (2.5 * F + 0.12), -0.14, -dl / 2), V3(0.30, 0.62, dl + 0.5) else cf, roz = CF(0, -0.14, if i == 3 then 0.12 else -dl - 0.12), V3(5 * F + 0.5, 0.62, 0.30) end
			ef:_plytka(pg + RAMKI + i, s.cf * TAFLA * cf, roz, if i <= 2 then ZLOTO else ZLOTO2)
		end
	end
end

---------------------------------------------------------------- figury
local OD_FIGUR, OD_KROLOWEJ, OD_ISKIER, OD_KREGU, CEL = 0, 18, 26, 54, 70 -- kostki z puli: 1–18 figury i 19–23 królowa z kostek (dopóki rzeźby się budują), 24 jej klejnot, 27–54 odpryski, 55–70 krąg, 71–74 ramka celu
local function figury(ef: any, s: any, q: number)
	for i, f in FIGURY do
		local co, c, r, t0 = f[1] :: string, f[3] :: number, f[4] :: number, f[5] :: number
		local pole_ = ef["naj" .. co]
		local m = pole_ and pole_[f[2]]
		local spada = udzial(t0 - 0.17, t0, q)
		local sk = SK * min(1, 6 * spada) * (1 - gladko(ZWIJA + 0.055 * (5 - r) - 0.03, ZWIJA + 0.055 * (5 - r) + 0.09, q))
		if sk < 0.02 then
			if m then m.CFrame = DALEKO end
			continue
		end
		local x = q - t0
		local spl = if x > 0 then exp(-12 * x) * cos(24 * x) else -0.35 * spada -- w locie wyciągnięta, po uderzeniu zgnieciona
		local C = pole(c, r) * CF(0, 11 * (1 - spada * spada) + fala(c, r, q), 0) * KAT(0, f[6] :: number, 0)
		-- królowa uderzyła: figura pada na zewnątrz
		local z = q - MAT - 0.015 * i
		if z > 0 then
			local kier = V3(c - 3, 0, 3 - r).Unit
			local u = min(1, z / 0.27)
			local a = rad(94) * u ^ 1.5 - rad(9) * (if u >= 1 then exp(-9 * (z - 0.27)) * abs(sin(15 * (z - 0.27))) else 0)
			C = pole(c, r) * CF(kier * (1.5 * wyjscie(u, 2)) + Y * (2.4 * SK * sin(a) + 1.7 * sin(pi * u) * (1 - 0.3 * u))) * CFrame.fromAxisAngle(Y:Cross(kier), a) * KAT(0, f[6] :: number, 0)
			spl = 0
		end
		local roz = V3(1 + 0.20 * spl, 1 - 0.26 * spl, 1 + 0.20 * spl) * sk
		if m then
			poloz(m, "naj_szachy_" .. co, s.cf * C, roz)
		else
			for j, b in { V3(4.6, 1.8, 4.6), V3(3.0, 4.6, 3.0), V3(3.8, 2.4, 3.8) } do
				ef:_plytka(OD_FIGUR + (i - 1) * 3 + j, s.cf * C * CF(0, ({ 0.9, 4.0, 7.2 })[j] * roz.Y, 0), b * roz, BIEL_N)
			end
		end
	end
end
local function krolowa(ef: any, s: any, q: number)
	local spada = udzial(MAT - 0.21, MAT, q)
	local wraca = udzial(ZWIJA, ZWIJA + 0.36, q) -- wiruje jak bąk i wpada w książkę
	local sk = SK_K * min(1, 5 * spada) * (1 - wraca ^ 2)
	if sk < 0.02 then
		if ef.najKrolowa then ef.najKrolowa.CFrame = DALEKO end
		return
	end
	local x = q - MAT
	local spl = if x > 0 then exp(-9 * x) * cos(19 * x) else -0.30 * spada
	local dumna = gladko(0.10, 0.36, x) -- po uderzeniu lekko obraca się do gracza
	local C = pole(3, 3) * CF(0, 21 * (1 - spada * spada) + fala(3, 3, q) * 0.3, 0)
	C = C:Lerp(CF(KSIAZKA + V3(0, 0.6, 0)), wraca * wraca) * CF(0, 0.7 * sin(pi * wraca), 0) * KAT(0, pi + 0.5 * (1 - dumna) - 0.12 + 11 * wraca * wraca, 0) * KAT(rad(-7) * dumna * (1 - wraca), 0, 0)
	local roz = V3(1 + 0.16 * spl, 1 - 0.24 * spl, 1 + 0.16 * spl) * sk
	if ef.najKrolowa then
		poloz(ef.najKrolowa, "naj_szachy_krolowa", s.cf * C, roz)
	else
		for j, b in { V3(14, 3, 14), V3(9, 3, 9), V3(6, 10, 6), V3(9, 4, 9), V3(11, 3, 11) } do ef:_plytka(OD_KROLOWEJ + j, s.cf * C * CF(0, ({ 1.5, 4.5, 11, 18, 21.5 })[j] * roz.Y, 0), b * roz, if j % 2 == 0 then ZLOTO_N else E(ZLOTO2)) end
	end
	ef:_plytka(OD_KROLOWEJ + 6, s.cf * C * CF(V3(0, 10.2, -4.2) * roz) * KAT(0, 0, pi / 4), V3(2.3, 2.3, 0.8) * roz, LILA_N)
end

---------------------------------------------------------------- piłka w koronie
local BRYLY = { V3(1, 0.58, 0.58), V3(0.58, 1, 0.58), V3(0.58, 0.58, 1), V3(0.86, 0.86, 0.50), V3(0.86, 0.50, 0.86), V3(0.50, 0.86, 0.86) }
local LATY = { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) }
local function kula(ef: any, cf: CFrame, bok: Vector3)
	for i, b in BRYLY do ef:_plytka(ef.najP.p + PILKA + i, cf, bok * b, BIALY) end
	for i, k in LATY do ef:_plytka(ef.najP.p + PILKA + 6 + i, cf * CF(k * bok * 0.485), bok * (V3(0.34, 0.34, 0.34) - V3(abs(k.X), abs(k.Y), abs(k.Z)) * 0.27), CIEMNY) end
end
local function korona(ef: any, cf: CFrame, w: number) -- cztery ścianki, cztery zęby na rogach i klejnot z przodu; w: szerokość
	local pg = ef.najP.p + KORONA
	if w < 0.06 then return end
	for i = 0, 3 do
		local K = cf * KAT(0, i * pi / 2, 0)
		ef:_plytka(pg + 1 + i, K * CF(0, 0.17 * w, 0.42 * w), V3(0.72 * w, 0.34 * w, 0.16 * w), if i % 2 == 0 then ZLOTO else ZLOTO2)
		ef:_plytka(pg + 5 + i, K * CF(0.42 * w, 0.31 * w, 0.42 * w), V3(0.24, 0.62, 0.24) * w, if i % 2 == 0 then ZLOTO2 else ZLOTO)
	end
	ef:_plytka(pg + 9, cf * CF(0, 0.21 * w, 0.51 * w) * KAT(0, 0, pi / 4), V3(0.19, 0.19, 0.10) * w, LILA)
end
local WISI = V3(0, 6.5, -3.9) -- tu korona kręci się w ciszy
local function pilka(ef: any, s: any, q: number, wyb: number)
	if q < WYSKOK then return end
	local cf: CFrame = s.cf
	if q > MAT then -- korona wylatuje spod królowej, robi łuk i zawisa nad książką
		local x = q - MAT
		local u = gladko(0, CISZA - MAT, x)
		local p = (pole(3, 3) * V3(0, 1.4, 0)):Lerp(WISI, u) + V3(1.6 * sin(pi * u), 8.5 * sin(pi * min(1, u * 0.96 + 0.04)) ^ 0.8, 0)
		p = p:Lerp(KSIAZKA + V3(0, 0.3, 0), gladko(-0.14, -0.01, wyb) ^ 2)
		local kr = 9 * wyjscie(min(1, x / 1.1), 2) + 2.6 * x
		korona(ef, cf * CF(p + V3(0, 0.07 * sin(8 * q), 0)) * KAT(0.9 * sin(pi * u), kr, 0.24 * sin(5 * q) * gladko(0.7, 1, u) + 5 * sin(pi * min(1, u * 1.1)) * (1 - u) * u), mix(1.1, 1.7, u))
		return
	end
	-- gdzie jest: na polu albo w skoku
	local p, skok, spl = nil :: Vector3?, 0, 0
	local bok = 1.9 * gladko(WYSKOK - 0.02, WYSKOK + 0.12, q)
	for i, w in POSTOJE do
		if q <= w[2] then
			local tu = pole(w[3], w[4]) * V3(0, 0.95 + fala(w[3], w[4], q), 0)
			if q >= w[1] then
				p = tu
				spl = exp(-12 * (q - w[1])) * cos(22 * (q - w[1])) + 0.7 * gladko(w[2] - 0.05, w[2], q)
			else
				local z = if i > 1 then pole(POSTOJE[i - 1][3], POSTOJE[i - 1][4]) * V3(0, 0.95, 0) else KSIAZKA
				local od = if i > 1 then POSTOJE[i - 1][2] else WYSKOK
				local u = (q - od) / (w[1] - od)
				skok = 4 * u * (1 - u)
				p = z:Lerp(tu, u) + V3(0, (if i > 1 then 1.9 else 3.6) * skok, 0)
				spl = -0.5 * skok
			end
			break
		end
	end
	local boi = gladko(1.33, 1.45, q) -- osaczona: drży i zapada się w sobie
	local mk = (p or KSIAZKA) + V3(0.07 * sin(83 * q), 0, 0.05 * cos(71 * q)) * boi
	spl += 0.45 * gladko(CIEN + 0.1, MAT - 0.02, q)
	local roz = V3(1 + 0.22 * spl, 1 - 0.28 * spl, 1 + 0.22 * spl) * bok
	local toczy = klucze({ { WYSKOK, -1.4 }, { 0.56, 0 }, { 0.65, 0 }, { 0.79, -0.7 }, { 0.96, 0.4 }, { 1.11, 1.0 }, { 1.29, 0 }, { 1.46, 0.55 }, { 1.60, -0.55 }, { MAT, 0 } }, q, 2) -- rozgląda się
	local K = cf * CF(mk) * KAT(rad(12), toczy, 0)
	kula(ef, K, roz)
	korona(ef, K * CF(0, 0.46 * roz.Y + 0.55 * max(0, skok) * bok * 0.5, 0) * KAT(0, 0, 0.16 * sin(40 * q) * boi), 0.74 * bok)
end

---------------------------------------------------------------- cień, ramka celu, a po uderzeniu krąg i odpryski
local function obwod(u: number): Vector3 -- punkt na brzegu kwadratu o połowie boku 1
	local b, m = u // 1 % 4, u % 1 * 2 - 1
	return if b == 0 then V3(m, 0, 1) elseif b == 1 then V3(1, 0, -m) elseif b == 2 then V3(-m, 0, -1) else V3(-1, 0, m)
end
local function uderzenie(ef: any, s: any, q: number)
	local SR = s.cf * pole(3, 3)
	-- szach: od każdej figury, która spadła, biegnie po planszy złota linia prosto do piłki
	for i, f in FIGURY do
		local x = q - (f[5] :: number)
		if x <= 0.02 or x > 0.30 then continue end
		local cel = POSTOJE[1]
		for _, w in POSTOJE do if q >= w[1] - 0.10 then cel = w end end
		local a, b = pole(f[3] :: number, f[4] :: number) * V3(0, 0.08, 0), pole(cel[3], cel[4]) * V3(0, 0.08, 0)
		local dl = (b - a).Magnitude * gladko(0.02, 0.12, x)
		if dl > 0.1 then ef:_plytka(CEL + 4 + i, s.cf * CFrame.lookAt(a, b, TAFLA.YVector) * CF(0, 0, -dl / 2), V3(0.75 * (1 - gladko(0.14, 0.30, x)), 0.14, dl), ZLOTO_N) end
	end
	if q > CIEN and q < MAT then
		local u = (q - CIEN) / (MAT - CIEN)
		local b = mix(12, 2.9, gladko(0, 0.85, u)) * (1 + 0.05 * sin(26 * q))
		for i = 0, 3 do ef:_plytka(CEL + 1 + i, SR * KAT(0, i * pi / 2, 0) * CF(0, 0.10, b / 2), V3(b + 0.42, 0.20, 0.42) * gladko(0, 0.12, u), if i % 2 == 0 then ZLOTO_N else KREM_N) end
		local c = 5.4 * gladko(0.05, 1, u) ^ 1.6 -- cień: coś wielkiego leci z góry
		for i = 1, 2 do ef:_plytka(ef.najP.p + CIENIA + i, SR * KAT(0, (i - 1) * pi / 4, 0) * CF(0, 0.02 * i, 0), V3(c, 0.06, c), RGB(22, 14, 50)) end
	end
	local x = q - MAT
	if x <= 0 or x > 0.85 then return end
	if x < 0.55 then
		local u = x / 0.55
		for i = 1, 16 do
			local k = obwod((i - 0.5) / 4) * (2.6 + 8.5 * wyjscie(u, 3))
			ef:_kostka(OD_KREGU + i, SR * CF(k + V3(0, 0.6 + 1.2 * sin(pi * min(1, 1.5 * u)), 0)) * KAT(0, i, 0), 1.35 * (1 - u) ^ 0.75 * min(1, 8 * u + 0.3), if i % 3 == 0 then LILA_N elseif i % 3 == 1 then ZLOTO_N else KREM_N)
		end
	end
	for i = 1, if ef.najKrolowa then 28 else 10 do -- figury z samych kostek zajmują miejsce w limicie ruchomych części
		local a = 2 * pi * (i * 0.618 % 1)
		local v = V3(cos(a) * (4 + 7 * los(i, 1)), 9 + 11 * los(i, 2), sin(a) * (4 + 5 * los(i, 3)))
		ef:_kostka(OD_ISKIER + i, SR * CF(v * x + V3(2.0 * cos(a), 0.4 - 18 * x * x, 2.0 * sin(a))) * KAT(8 * x + i, 6 * x, 0), (0.52 + 0.55 * los(i, 4)) * (1 - x / 0.85) ^ 0.7, if i % 4 == 0 then LILA_N elseif i % 2 == 0 then ZLOTO_N else KREM_N)
	end
end

-- ujęcia w układzie kotka: { sekunda, skąd x, y, z, na co x, y, z, kąt }
local UJECIA = {
	{ 0, 0.95, 10.15, 0.48, 0.04, 4.0, -3.32, 46 }, { 0.10, 1.0, 10.2, 1.2, 0, 4.4, -4.0, 47 }, { 0.56, 2.4, 9.7, 7.2, 0, 5.9, -8.6, 55 }, { 1.30, 2.9, 9.1, 8.4, 0, 6.0, -9.4, 53 },
	{ 1.60, 2.6, 8.7, 8.7, 0, 7.2, -9.6, 57 }, { MAT, 2.4, 8.5, 9.0, 0, 7.3, -9.6, 58 }, { ZWIJA, 1.8, 8.8, 7.9, 0, 7.6, -9.2, 55 }, { CISZA, 0.9, 9.7, 5.0, 0, 7.0, -4.6, 48 }, { AKT, 0.8, 9.9, 3.8, 0, 5.8, -3.9, 44 }, { AKT + 0.6, 1.0, 8.4, 5.0, 0, 8.4, -5.0, 54 },
}

return {
	od = 0.35, akt = AKT,
	wiersz = { V3(0.10, 12.1, -11.0), 10.2, V3(0, 7.05, -4.40), 2.30, 1, 2 }, -- godło trochę mniejsze i niżej niż zwykle, bo siada na nim korona
	noc = { RGB(66, 44, 132), RGB(92, 62, 164) }, odcien = RGB(255, 247, 246),
	kostek = { plastik = PLASTIKU },
	wzory = {
		{ "najWieza", { { "naj_szachy_wieza", rzezba("naj_szachy_Wieza", "DaneFigur", "Wieza") } }, 2 },
		{ "najGoniec", { { "naj_szachy_goniec", rzezba("naj_szachy_Goniec", "DaneFigur", "Goniec") } }, 2 },
		{ "najKon", { { "naj_szachy_kon", rzezba("naj_szachy_Kon", "DaneFigur", "Kon") } }, 2 },
		{ "najKrolowa", { { "naj_szachy_krolowa", rzezba("naj_szachy_krolowa", "DaneKrolowej", "Krolowa", 0.48) } }, 0 },
	},
	chwile = {
		{ "AKT", 0.03, "naj_szachy_plansza" }, { "AKT", WYSKOK, "naj_szachy_hop" },
		{ "AKT", 0.64, "naj_szachy_figura", 1 }, { "AKT", 0.84, "naj_szachy_figura", 2 }, { "AKT", 1.01, "naj_szachy_figura", 3 }, { "AKT", 1.14, "naj_szachy_figura", 4 }, { "AKT", 1.25, "naj_szachy_figura", 5 }, { "AKT", 1.35, "naj_szachy_figura", 6 },
		{ "AKT", CIEN, "naj_szachy_cien" }, { "AKT", MAT, "naj_szachy_mat" }, { "AKT", MAT + 0.32, "naj_szachy_domino" }, { "AKT", ZWIJA, "naj_szachy_zwija" }, { "WYBUCH", 0, "naj_szachy_wybuch" },
	},
	kotek = function(_, q: number, wyb: number)
		if wyb >= 0 then return { glowa = { 0, 0 } } end
		local g = gladko(WYSKOK, WYSKOK + 0.15, q) * (1 - gladko(-0.40, -0.14, wyb))
		local bok = klucze({ { WYSKOK, 0 }, { 0.62, 4 }, { 0.82, -17 }, { 1.0, -14 }, { 1.14, 2 }, { 1.3, 0 }, { MAT, 0 }, { 2.0, -8 }, { 2.3, 6 }, { CISZA, 0 } }, q, 2)
		local x = q - MAT
		local huk = 0
		for _, f in FIGURY do
			local z = q - (f[5] :: number)
			if z > 0 and z < 0.4 then huk += 0.13 * sin(pi * min(1, z / 0.16)) * exp(-3 * z) end
		end
		return {
			skok = huk + (if x > 0 then 0.75 * sin(pi * min(1, x / 0.34)) else 0),
			kuca = 0.22 * gladko(CIEN, MAT - 0.05, q) * (1 - gladko(MAT, MAT + 0.06, q)),
			sklon = -6 * g * (1 - gladko(ZWIJA, CISZA, q)) - (if x > 0 then 12 * exp(-4 * x) * min(1, 20 * x) else 0),
			strach = max(0.75 * gladko(CIEN, CIEN + 0.2, q) * (1 - gladko(MAT + 0.1, MAT + 0.5, q)), 1.6 * huk),
			radosc = 0.8 * gladko(MAT + 0.25, MAT + 0.42, q) * (1 - gladko(ZWIJA + 0.1, CISZA, q)),
			glowa = { klucze({ { WYSKOK, 0 }, { 0.6, 20 }, { CIEN, 20 }, { MAT - 0.08, 44 }, { MAT + 0.10, 24 }, { 2.1, 36 }, { CISZA, 26 }, { AKT, 0 } }, q, 2) * g, bok * g },
		}
	end,
	kamera = function(_, q: number, wyb: number)
		local k = {}
		for i = 2, 8 do k[i] = klucze(UJECIA, q, i) end
		local tr = 0
		for _, u in UDERZENIA do
			local x = q - u[1]
			if x > 0 and x < 1 then tr += (if u[4] > 1 then 0.30 else 0.055) * exp(-8 * x) * min(1, 24 * x) end
		end
		return { V3(k[2], k[3], k[4]), V3(k[5] + tr * sin(57 * q), k[6] - 1.4 * tr * cos(43 * q), k[7]), k[8] - 9 * tr, gladko(0, 0.28, q) * (1 - gladko(0.02, 0.42, wyb)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		if wyb < 0 then
			plansza(ef, s, q)
			figury(ef, s, q)
			krolowa(ef, s, q)
			pilka(ef, s, q, wyb)
			uderzenie(ef, s, q)
			return
		end
		for _, pole_ in { "najWieza", "najGoniec", "najKon" } do
			for _, m in ef[pole_] or {} do m.CFrame = DALEKO end
		end
		if ef.najKrolowa then ef.najKrolowa.CFrame = DALEKO end
		-- korona wystrzeliwuje z wybuchu i siada na godle
		local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
		local siada = gladko(0.05, 0.95, wyb)
		local g: Vector3 = s.cf:PointToObjectSpace(o.srG)
		local b = if o.g > 0.3 and o.gb > 0.3 then o.gb else mix(4, 10.2, siada)
		local p = (KSIAZKA + V3(0, 0.5, 0)):Lerp(g + V3(0, 0.515 * b, 0), wyjscie(min(1, wyb / 0.75), 2)) + V3(0, 3.2 * sin(pi * siada), 0)
		local x = wyb - 0.95
		local spl = if x > 0 then exp(-7 * x) * cos(15 * x) else 0
		local fin = o.fin or -1
		if fin > 0 then p += V3(0, 0.22 * b * abs(sin(pi * min(1, fin / 0.5))) * (1 - 0.5 * min(1, fin / 0.5)), 0) end
		korona(ef, s.cf * CF(p - V3(0, 0.05 * b * max(0, spl), 0)) * KAT(rad(4) * sin(1.6 * wyb), 9 * (1 - wyjscie(min(1, wyb / 1.3), 3)) + 0.22 * sin(1.1 * wyb) + (if fin > 0 then 2 * pi * wyjscie(min(1, fin / 0.8), 3) else 0), rad(3) * sin(1.3 * wyb)), 0.44 * b * ga * min(1, 5 * wyb))
	end,
}
