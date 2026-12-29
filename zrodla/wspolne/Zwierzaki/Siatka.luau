--!native
--!optimize 2
-- Siatki zwierzaków z Dane/*.luau (małe kostki, zapis: modele/woksele.py). Każdy kształt w danym wariancie buduje się raz; potem jest kopiowany.
-- Wszystkie ścianki mają wspólny wzór cegiełek (Cegielki.luau). Wariant to inne barwy wierzchołków i jeden obrazek 64 × 64 z tymi samymi cegiełkami,
-- po których biegnie blask, tęcza, migotanie, fala po szlifie szmaragdu albo bicie rubinu, więc ruch barw kosztuje tyle samo dla 1 i dla 60 zwierzaków.
local AssetService = game:GetService("AssetService")
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local V3, V2, C3 = Vector3.new, Vector2.new, Color3.new
local byte, floor, max, min, clamp, sin, abs = string.byte, math.floor, math.max, math.min, math.clamp, math.sin, math.abs
local los, gladko = L.los, L.gladko
local S = {}

local function hex(h) return Color3.fromHex(h) end
local function rampa(tab, x)
	for i = 2, #tab do
		if x <= tab[i][1] then
			local a, b = tab[i - 1], tab[i]
			return a[2]:Lerp(b[2], clamp((x - a[1]) / (b[1] - a[1]), 0, 1))
		end
	end
	return tab[#tab][2]
end
local CIEN = { { -1, hex("1A1140") }, { 0.1, hex("251A58") }, { 0.75, hex("3A2C80") }, { 1, hex("4A3A98") } }
local TECZA = { hex("FF4F9A"), hex("FF8A34"), hex("FFD93B"), hex("4FE07C"), hex("36BDFF"), hex("9A6BFF") }
local function jasnosc(c) return 0.30 * c.R + 0.59 * c.G + 0.11 * c.B end

---------------------------------------------------------------- warianty: jeden obrazek na wariant, powtarza się co 16 kostek
local function pisz(b, i, r, g, bl)
	buffer.writeu8(b, i * 4, r)
	buffer.writeu8(b, i * 4 + 1, g)
	buffer.writeu8(b, i * 4 + 2, bl)
	buffer.writeu8(b, i * 4 + 3, 255)
end
local BOK, KOSTKA = 64, 4 -- pikseli obrazka, pikseli na kostkę
local WZ = table.create(BOK * BOK, 1) -- jasność cegiełek: ten sam układ co w narzedzia/mix/cegielki.py (cegiełka 4 × 2 kostki)
local NRC = table.create(BOK * BOK, 0) -- która to cegiełka (do migotania)
for y = 0, BOK - 1 do
	local rz = y // (2 * KOSTKA)
	for x = 0, BOK - 1 do
		local u, v = (x + 2 * KOSTKA * (rz % 2)) % (4 * KOSTKA), y % (2 * KOSTKA)
		WZ[y * BOK + x + 1] = if v == 2 * KOSTKA - 1 or u == 4 * KOSTKA - 1 then 0.91 elseif v == 0 or u == 0 then 1 else 0.98
		NRC[y * BOK + x + 1] = rz * 5 + ((x + 2 * KOSTKA * (rz % 2)) % BOK) // (4 * KOSTKA)
	end
end
local RAMPA_T = {} -- tęcza stopniami, jak w pixel arcie
for i = 0, 23 do
	local u = i / 24 * 6
	RAMPA_T[i] = TECZA[floor(u) + 1]:Lerp(TECZA[(floor(u) + 1) % 6 + 1], u - floor(u))
end
local PUL = BOK / 2 -- emerald i ruby liczą się co pół kostki, czyli po 2 × 2 piksele
local KRZYZ = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local function pole(b, x, y, r, g, bl)
	for j = 2 * y, 2 * y + 1 do
		for i = j * BOK + 2 * x, j * BOK + 2 * x + 1 do
			local w = WZ[i + 1]
			pisz(b, i, r * w, g * w, bl * w)
		end
	end
end
local TAU = 2 * math.pi
local OPAL = { { 255, 206, 230 }, { 196, 246, 230 }, { 200, 224, 255 }, { 255, 230, 196 } }
local PEKNIECIA = table.create(PUL * PUL, 0) -- obsidian: jak daleko stąd do najbliższej szczeliny między płytkami (dziewięć płytek, wzór powtarza się bez szwu)
for i = 1, PUL * PUL do
	local x, y, a, b = (i - 1) % PUL, (i - 1) // PUL, 1e9, 1e9
	for q = 0, 8 do
		local dx = abs(x - PUL * (q % 3 + 0.15 + 0.7 * los(q, 71)) / 3)
		local dy = abs(y - PUL * (q // 3 + 0.15 + 0.7 * los(q, 73)) / 3)
		dx, dy = min(dx, PUL - dx), min(dy, PUL - dy)
		local d = math.sqrt(dx * dx + dy * dy)
		if d < a then a, b = d, a elseif d < b then b = d end
	end
	PEKNIECIA[i] = b - a
end
local MALUJ = {
	gold = function(b, t) -- skośny pas blasku przechodzi po cegiełkach co 3,2 s, schodkami co pół kostki
		local s = floor((t / 3.2) % 1 * BOK / 2) * 2
		for y = 0, BOK - 1 do
			for x = 0, BOK - 1 do
				local i = y * BOK + x
				local d = (x // 2 * 2 + y // 2 * 2 - s) % BOK
				local k = if d < 6 then 1 elseif d < 10 then 0.5 else 0
				local w = WZ[i + 1] * (0.86 + 0.14 * k)
				pisz(b, i, 255 * w, 250 * w, (214 + 41 * k) * w)
			end
		end
	end,
	rainbow = function(b, t)
		local s = floor(t * 14)
		for y = 0, BOK - 1 do
			for x = 0, BOK - 1 do
				local i = y * BOK + x
				local c, w = RAMPA_T[((x // KOSTKA + y // KOSTKA) * 24 // 16 - s) % 24], WZ[i + 1]
				pisz(b, i, 255 * c.R * w, 255 * c.G * w, 255 * c.B * w)
			end
		end
	end,
	diamond = function(b, t) -- każda cegiełka błyska osobno
		local jas = {}
		for q = 0, 44 do jas[q] = max(0, sin(t * (1.1 + 1.3 * los(q, 3)) + 6.28 * los(q, 5))) ^ 14 end
		for i = 0, BOK * BOK - 1 do
			local k, w = jas[NRC[i + 1]], WZ[i + 1]
			pisz(b, i, (206 + 49 * k) * w, (222 + 33 * k) * w, 255 * w)
		end
	end,
	-- Szlif schodkowy: każde pole 8 × 8 kostek to oszlifowany kamień (górna i lewa ścianka jasna, dolna ciemna), a od jego środka rozchodzi się kwadratowa fala światła, w co drugim polu o pół taktu później
	emerald = function(b, t)
		local takt = t / 2.6
		for y = 0, PUL - 1 do
			local wiersz = y // 16
			for x = 0, PUL - 1 do
				local px = x + 8 * (wiersz % 2)
				local dx, dy = px % 16 - 7.5, y % 16 - 7.5
				local d = floor(max(abs(dx), abs(dy))) -- 0 w środku, 7 na brzegu
				local s = if d < 2 then 0.92 elseif abs(dy) >= abs(dx) then (if dy < 0 then 0.98 else 0.80) else (if dx < 0 then 0.92 else 0.85)
				if d == 7 then s -= 0.08 end
				local f = floor((takt + 0.5 * ((px // 16 % 2 + wiersz) % 2)) % 1 * 14) - d -- ile stopni za czołem fali
				local k = if f == 0 then 1 elseif f == 1 then 0.6 elseif f == 2 then 0.25 else 0
				s += (1 - s) * k
				pole(b, x, y, (120 + 135 * k) * s, (236 + 19 * k) * s, (196 + 50 * k) * s)
			end
		end
	end,
	-- Bijące serce kamienia: szlif w ośmiokąty z żarem w środku; co 1,6 s dwa uderzenia i każde wysyła z żaru neonowo różowy pierścień, a na tym zapalają się białe krzyżyki
	ruby = function(b, t)
		for y = 0, PUL - 1 do
			local wiersz = y // 16
			for x = 0, PUL - 1 do
				local px = x + 8 * (wiersz % 2)
				local dx, dy = px % 16 - 7.5, y % 16 - 7.5
				local ax, ay = abs(dx), abs(dy)
				local d = floor(max(ax, ay, (ax + ay) * 0.72)) -- 0 w środku, 7 na brzegu, więcej w rogach między kamieniami
				local s = if ax + ay > 1.6 * max(ax, ay) then (if dy < 0 then 0.95 else 0.84) elseif ay > ax then (if dy < 0 then 1 else 0.86) else (if dx < 0 then 0.93 else 0.89)
				if d == 7 then s -= 0.08 elseif d > 7 then s = 0.78 elseif d == 4 and dy < 0 then s += 0.12 end
				local h = floor((t / 1.6 + (if (px // 16 % 2 + wiersz) % 2 == 0 then 0 else 0.14)) % 1 * 26) -- w stopniach fali
				local f1, f2 = h - d, h - 6 - d
				local k = if d > 7 then 0 elseif f1 == 0 or f2 == 0 then 1 elseif f1 == 1 or f2 == 1 then 0.5 else 0
				if d < 2 then k = max(k, if h < 9 then 0.9 else 0.4) end
				s = min(1, s + (1 - s) * k)
				pole(b, x, y, (232 + 23 * k) * s, (54 + 84 * k) * s, (88 + 104 * k) * s)
			end
		end
		for q = 0, 5 do -- krzyżyk z pięciu pól: rośnie z jednego i maleje; każdy w swoim tempie i za każdym razem gdzie indziej
			local e = t / (1.3 + 0.5 * los(q, 11)) + los(q, 13)
			local a, nr = e % 1, floor(e) % 97
			if a < 0.42 then
				local x, y = floor(PUL * los(q + 7 * nr, 17)), floor(PUL * los(q + 7 * nr, 19))
				pole(b, x, y, 255, 255, 255)
				if a > 0.08 and a < 0.34 then
					for _, r in KRZYZ do pole(b, (x + r[1]) % PUL, (y + r[2]) % PUL, 255, 232, 240) end
				end
			end
		end
	end,
	-- Grono kryształów: wąskie słupki w jodełkę, każdy z jasną lewą i ciemną prawą ścianką; po słupkach z dołu do góry wspina się światło, w każdym w innej chwili
	amethyst = function(b, t)
		for y = 0, PUL - 1 do
			for x = 0, PUL - 1 do
				local sl, u = x // 4, x % 4
				local v = (y + (if sl % 2 == 0 then u else 3 - u) + 5 * sl) % 16 -- czubek co 16 pól, ścięty na skos
				local s = if v < 2 then 1 elseif u == 0 then 0.96 elseif u == 3 then 0.72 else 0.86
				local h = floor((t / 2.4 + los(sl, 23)) % 1 * 24) - (15 - v)
				local k = if h == 0 then 1 elseif h == 1 then 0.65 elseif h == 2 then 0.3 else 0
				s += (1 - s) * k
				pole(b, x, y, (176 + 79 * k) * s, (92 + 140 * k) * s, 255 * s)
			end
		end
	end,
	-- Mleczny kamień: plamy różu, mięty, błękitu i brzoskwini powoli przelewają się jedna w drugą, a na ich granicach zapala się perłowy brzeg
	opal = function(b, t)
		for y = 0, PUL - 1 do
			for x = 0, PUL - 1 do
				local f, g = TAU * x / PUL, TAU * y / PUL -- pełne obroty na bok obrazka, więc wzór powtarza się bez szwu
				local w = 2 + 1.1 * sin(f + 0.5 * t) + 1.1 * sin(g - 0.4 * t + 1.3 * sin(f)) + 0.8 * sin(f + g + 0.7 * t)
				local nr, reszta = floor(w) % 4, w % 1
				local c = OPAL[nr + 1]
				local k = if reszta < 0.14 then 1 else 0
				pole(b, x, y, c[1] + (255 - c[1]) * k, c[2] + (255 - c[2]) * k, c[3] + (255 - c[3]) * k)
			end
		end
	end,
	-- Czarne szkło popękane na płytki: w szczelinach płynie lawa, żar przechodzi po niej falą, a gładkie płytki mają zimny fioletowy połysk
	obsidian = function(b, t)
		for i = 1, PUL * PUL do
			local x, y, d = (i - 1) % PUL, (i - 1) // PUL, PEKNIECIA[i]
			if d < 1.1 then
				local k = 0.5 + 0.5 * sin(2.4 * t + TAU * (x + y) / PUL)
				k = floor(k * 4) / 4
				if d < 0.55 then pole(b, x, y, 255, 120 + 110 * k, 30 + 90 * k) else pole(b, x, y, 190 + 65 * k, 48 + 50 * k, 22) end
			else
				local s = if d > 3 then 1 else 0.82
				local polysk = if (x + y - floor(t * 9)) % PUL < 2 then 60 else 0
				pole(b, x, y, (70 + polysk) * s, (56 + polysk) * s, (88 + 1.3 * polysk) * s)
			end
		end
	end,
	-- Uwięziona błyskawica: po granatowym polu biegną dwa białe pioruny z błękitną poświatą i co chwilę przeskakują gdzie indziej
	plasma = function(b, t)
		local tor = {}
		for q = 1, 2 do
			local nr = floor(t * 7 + 0.5 * q) % 61
			local p = floor(PUL * (los(q, 31) + 0.06 * t * (if q == 1 then 1 else -1))) % PUL
			local l, h = {}, 0
			for y = 0, PUL - 1 do
				h += floor(3 * los(y + 37 * nr, 41 + q)) - 1
				l[y] = (p + floor(h * min(1, (PUL - 1 - y) / 8))) % PUL -- pod koniec wraca, skąd wyszedł: obrazek łączy się sam ze sobą
			end
			tor[q] = l
		end
		local tetno = 0.5 + 0.5 * sin(5 * t)
		for y = 0, PUL - 1 do
			for x = 0, PUL - 1 do
				local d = PUL
				for q = 1, 2 do
					local a = abs(x - tor[q][y])
					d = min(d, a, PUL - a)
				end
				if d == 0 then pole(b, x, y, 255, 255, 255)
				elseif d == 1 then pole(b, x, y, 120, 232, 255)
				elseif d == 2 then pole(b, x, y, 64, 150 + 30 * tetno, 255)
				else
					local s = 0.9 + 0.1 * tetno
					pole(b, x, y, 36 * s, (if (x // 2 + y // 2) % 2 == 0 then 84 else 70) * s, 232 * s)
				end
			end
		end
	end,
	-- Nocne niebo: fioletowa mgławica płynie po granacie, złote gwiazdy rosną w krzyżyki i gasną, a co 2,8 s na skos przelatuje spadająca gwiazda
	stellar = function(b, t)
		for y = 0, PUL - 1 do
			for x = 0, PUL - 1 do
				local f, g = TAU * x / PUL, TAU * y / PUL
				local w = 0.5 + 0.25 * sin(f + 0.35 * t + 1.2 * sin(g)) + 0.25 * sin(2 * g - f - 0.3 * t)
				w = floor(w * 5) / 5
				pole(b, x, y, 26 + 178 * w * w, 34 + 26 * w, 112 + 84 * w)
			end
		end
		for q = 0, 10 do
			local e = t / (1.5 + 0.9 * los(q, 51)) + los(q, 53)
			local a, x, y = e % 1, floor(PUL * los(q, 55)), floor(PUL * los(q, 57))
			local duza = q < 5 and a > 0.25 and a < 0.6
			pole(b, x, y, 255, if duza then 252 else 226, if duza then 226 else 130)
			if duza then for _, r in KRZYZ do pole(b, (x + r[1]) % PUL, (y + r[2]) % PUL, 255, 206, 84) end end
		end
		local e = t / 2.8
		local krok, nr = floor(e % 1 * 3 * PUL), floor(e) % 53
		for i = 0, 7 do
			local j = krok - i
			if j >= 0 and j < PUL then
				local k = 1 - i / 8
				pole(b, (floor(PUL * los(nr, 59)) + j) % PUL, (floor(PUL * los(nr, 61)) + j // 2) % PUL, 255, 214 + 41 * k, 120 + 135 * k)
			end
		end
	end,
}
local obrazy = {}
local function obraz(wariant)
	local o = obrazy[wariant]
	if not o and MALUJ[wariant] then
		o = { im = AssetService:CreateEditableImage({ Size = V2(BOK, BOK) }), buf = buffer.create(BOK * BOK * 4), bylo = -9 }
		obrazy[wariant] = o
	end
	return o
end
-- Ożywia barwy wariantu; można wołać dla każdego zwierzaka w każdej klatce, praca wykona się najwyżej 14 razy na sekundę.
function S.ozyw(wariant, t)
	local o = obrazy[wariant]
	if not o or abs(t - o.bylo) < 0.07 then return end
	o.bylo = t
	MALUJ[wariant](o.buf, t)
	o.im:WritePixelsBuffer(Vector2.zero, V2(BOK, BOK), o.buf)
end
-- barwa wierzchołka w wariancie: ton bierze z jasności zwykłej barwy, więc widać te same plamy, brzegi i cienie
local ZLOTO = { { 0.10, hex("6A3410") }, { 0.32, hex("B4600F") }, { 0.55, hex("E8941C") }, { 0.75, hex("FFB92A") }, { 0.9, hex("FFD85A") }, { 1, hex("FFF0B0") } }
local DIAMENT = { { 0.10, hex("2C3E86") }, { 0.32, hex("4E8AE4") }, { 0.55, hex("7CC4FA") }, { 0.75, hex("A8E2FF") }, { 0.9, hex("D6F4FF") }, { 1, hex("FFFFFF") } }
-- Emerald i ruby mają w obrazku część swojej barwy, więc tu tony są jaśniejsze: biały błysk obrazka odsłania je w całości
local SZMARAGD = { { 0.10, hex("06403C") }, { 0.32, hex("0EA468") }, { 0.55, hex("1EDC84") }, { 0.75, hex("66F8A8") }, { 0.9, hex("CCFFDC") }, { 1, hex("FFFFEE") } }
local RUBIN = { { 0.10, hex("4A0A34") }, { 0.32, hex("E44470") }, { 0.55, hex("F86488") }, { 0.75, hex("FFB4C6") }, { 0.9, hex("FFF0F4") }, { 1, hex("FFFFFF") } }
-- Od amethyst w górę całą barwę daje obrazek, a tu zostają same cienie i światła modelu, każde z lekkim odcieniem
local AMETYST = { { 0.10, hex("3A1470") }, { 0.32, hex("9A68D8") }, { 0.55, hex("C8A0F4") }, { 0.75, hex("E8D4FF") }, { 0.9, hex("FFFFFF") }, { 1, hex("FFFFFF") } }
local OPALOWY = { { 0.10, hex("5A4A78") }, { 0.32, hex("B8A4C8") }, { 0.55, hex("E2D4EA") }, { 0.75, hex("F8F0FA") }, { 0.9, hex("FFFFFF") }, { 1, hex("FFFFFF") } }
local OBSYDIAN = { { 0.10, hex("5A4660") }, { 0.32, hex("98808E") }, { 0.55, hex("CCB4B4") }, { 0.75, hex("F0DCD4") }, { 0.9, hex("FFFFFF") }, { 1, hex("FFFFFF") } }
local PLAZMA = { { 0.10, hex("283070") }, { 0.32, hex("7C94D8") }, { 0.55, hex("B0C8F8") }, { 0.75, hex("DCECFF") }, { 0.9, hex("FFFFFF") }, { 1, hex("FFFFFF") } }
local GWIEZDNY = { { 0.10, hex("3C2C70") }, { 0.32, hex("9484C8") }, { 0.55, hex("C8BCF0") }, { 0.75, hex("ECE4FF") }, { 0.9, hex("FFFFFF") }, { 1, hex("FFFFFF") } }
local RAMPY = { gold = ZLOTO, diamond = DIAMENT, emerald = SZMARAGD, ruby = RUBIN, amethyst = AMETYST, opal = OPALOWY, obsidian = OBSYDIAN, plasma = PLAZMA, stellar = GWIEZDNY }
local function barwa(wariant, j, n)
	local lum = jasnosc(j)
	if RAMPY[wariant] then return rampa(RAMPY[wariant], lum) end
	if wariant == "rainbow" then
		if lum < 0.22 then return C3(0.20, 0.12, 0.30) end
		local k = 0.70 + 0.30 * gladko(0.2, 0.95, lum)
		return C3(k, k, k)
	end
	if wariant == "cien" then return rampa(CIEN, n.Y) end
	return j
end

---------------------------------------------------------------- odczyt danych
local function cyfra(c) return if c == 125 then 58 else c - 35 end
local function wczytaj(d, zakres, v, n, c, tr, odsun)
	local baza = #v
	local s, k = d.v, 2 * zakres / 8099
	for i = 1, #s, 12 do
		local a, b, e, f, g, h, p, q, r, x, y, z = byte(s, i, i + 11)
		table.insert(v, V3((cyfra(a) * 90 + cyfra(b)) * k - zakres, (cyfra(e) * 90 + cyfra(f)) * k - zakres, (cyfra(g) * 90 + cyfra(h)) * k - zakres) + odsun)
		table.insert(n, V3(cyfra(p) / 44.5 - 1, cyfra(q) / 44.5 - 1, cyfra(r) / 44.5 - 1).Unit)
		table.insert(c, C3(cyfra(x) / 89, cyfra(y) / 89, cyfra(z) / 89))
	end
	s = d.t
	for i = 1, #s, 6 do
		local a, b, e, f, g, h = byte(s, i, i + 5)
		table.insert(tr, { baza + cyfra(a) * 90 + cyfra(b) + 1, baza + cyfra(e) * 90 + cyfra(f) + 1, baza + cyfra(g) * 90 + cyfra(h) + 1 })
	end
end
local wzory = {} -- [dane][wariant] = { { m, kosc, stale }, … }
local function buduj(dane, wariant)
	local w, st = {}, {}
	for _, k in dane.kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
	local function czesc(v, n, c, tr, od, zwykla, neon) -- neon: część świeci (fontanna, klejnoty, płomień), tylko w zwykłym wariancie
		local uv = table.create(#v)
		for i, p in v do
			uv[i] = Cegielki.uv(p + od, n[i], dane.krok)
			c[i] = if zwykla then c[i] else barwa(wariant, c[i], n[i])
			if neon then c[i] = L.E(c[i]) end
		end
		return Cegielki.siatka(v, n, c, tr, uv, { bez = wariant == "cien", neon = neon })
	end
	if wariant == "cien" then -- sylwetka: wszystko w jednej części, bez spoin
		local v, n, c, tr = {}, {}, {}, {}
		for _, d in dane.siatki do wczytaj(d, dane.zakres, v, n, c, tr, st[d.kosc]) end
		local m = czesc(v, n, c, tr, Vector3.zero)
		m.Name = "Sylwetka"
		return { { m = m } }
	end
	local o = obraz(wariant)
	if o then S.ozyw(wariant, os.clock()) end
	for _, d in dane.siatki do
		local v, n, c, tr = {}, {}, {}, {}
		wczytaj(d, dane.zakres, v, n, c, tr, Vector3.zero)
		local m = czesc(v, n, c, tr, st[d.kosc], d.stale, d.neon and wariant == "zwykly")
		if o and not d.stale then m.TextureContent = Content.fromObject(o.im) end
		m.Name = d.kosc
		table.insert(w, { m = m, kosc = d.kosc, stale = d.stale })
	end
	return w
end
-- Lista części wzorcowych. Pierwsze wywołanie może oddać klatkę.
function S.wzor(dane, wariant)
	wzory[dane] = wzory[dane] or {}
	local w = wzory[dane][wariant]
	while w == "budowa" do
		task.wait()
		w = wzory[dane][wariant]
	end
	if w then return w end
	wzory[dane][wariant] = "budowa"
	local ok, x = pcall(buduj, dane, wariant)
	wzory[dane][wariant] = if ok then x else nil -- po błędzie (np. brak pamięci) następny spróbuje jeszcze raz, zamiast czekać bez końca
	if not ok then error(x, 0) end
	return x
end
-- Cały zwierzak w zastygłej pozie jako JEDNA część, w zwykłych barwach. Z takiego wzoru robi się kopie (ośmiu towarzyszy Nine, jego drugie ja w zagrodzie): kopia to jedna część zamiast trzydziestu i nie zajmuje edytowalnej siatki.
-- jest(kość) → nil: bez niej, true: jak w modelu, CFrame: obrócona w swoim stawie (dzieci tego nie dziedziczą); klocki: { { rozmiar, CFrame, barwa }, … } dokładane do modelu, na przykład strój; zero: punkt modelu, który ma wypaść w środku części
function S.zlepek(dane, jest, klocki, zero)
	local v, n, c, tr, uv, st = {}, {}, {}, {}, {}, {}
	zero = zero or Vector3.zero
	for _, k in dane.kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
	for _, d in dane.siatki do
		local q = jest(d.kosc)
		if not q then continue end
		local ile, cf = #v, CFrame.new(st[d.kosc]) * (if q == true then CFrame.identity else q)
		wczytaj(d, dane.zakres, v, n, c, tr, Vector3.zero)
		for i = ile + 1, #v do v[i], n[i] = cf * v[i], cf:VectorToWorldSpace(n[i]) end
	end
	for _, q in klocki or {} do
		local r, cf = q[1] / 2, q[2]
		for os = 1, 3 do
			for _, str in { -1, 1 } do
				local x = V3(if os == 1 then str else 0, if os == 2 then str else 0, if os == 3 then str else 0)
				local a = V3(if os == 2 then 1 else 0, if os == 3 then 1 else 0, if os == 1 then 1 else 0) * str
				local b, ile = x:Cross(a), #v
				for _, w in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
					table.insert(v, cf * ((x + a * w[1] + b * w[2]) * r))
					table.insert(n, cf:VectorToWorldSpace(x))
					table.insert(c, q[3])
				end
				table.insert(tr, { ile + 1, ile + 2, ile + 3 })
				table.insert(tr, { ile + 1, ile + 3, ile + 4 })
			end
		end
	end
	for i, p in v do uv[i], v[i] = Cegielki.uv(p, n[i], dane.krok), p - zero end
	return Cegielki.siatka(v, n, c, tr, uv)
end
return S
