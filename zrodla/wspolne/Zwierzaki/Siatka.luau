--!native
--!optimize 2
-- Siatki zwierzaków z Dane/*.luau (małe kostki, zapis: modele/woksele.py). Każdy kształt w danym wariancie buduje się raz; potem jest kopiowany.
-- Wszystkie ścianki mają wspólny wzór cegiełek (Cegielki.luau). Wariant to inne barwy wierzchołków i jeden obrazek 64 × 64 z tymi samymi cegiełkami,
-- po których biegnie blask, tęcza albo migotanie, więc ruch barw kosztuje tyle samo dla 1 i dla 60 zwierzaków.
local AssetService = game:GetService("AssetService")
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local V3, V2, C3 = Vector3.new, Vector2.new, Color3.new
local byte, floor, max, min, clamp, sin = string.byte, math.floor, math.max, math.min, math.clamp, math.sin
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
	if not o or math.abs(t - o.bylo) < 0.07 then return end
	o.bylo = t
	MALUJ[wariant](o.buf, t)
	o.im:WritePixelsBuffer(Vector2.zero, V2(BOK, BOK), o.buf)
end
-- barwa wierzchołka w wariancie: ton bierze z jasności zwykłej barwy, więc widać te same plamy, brzegi i cienie
local ZLOTO = { { 0.10, hex("6A3410") }, { 0.32, hex("B4600F") }, { 0.55, hex("E8941C") }, { 0.75, hex("FFB92A") }, { 0.9, hex("FFD85A") }, { 1, hex("FFF0B0") } }
local DIAMENT = { { 0.10, hex("2C3E86") }, { 0.32, hex("4E8AE4") }, { 0.55, hex("7CC4FA") }, { 0.75, hex("A8E2FF") }, { 0.9, hex("D6F4FF") }, { 1, hex("FFFFFF") } }
local function barwa(wariant, j, n)
	local lum = jasnosc(j)
	if wariant == "gold" then return rampa(ZLOTO, lum) end
	if wariant == "diamond" then return rampa(DIAMENT, lum) end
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
return S
