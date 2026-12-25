--!native
--!optimize 2
-- Siatki zwierzaków z Dane/*.luau (zapis: modele/zwierzaki_bryly.py): gładkie normalne i barwa na każdym wierzchołku.
-- Każdy kształt w danym wariancie buduje się raz; potem jest kopiowany. Wariant to inne barwy wierzchołków i jeden mały
-- wspólny obrazek (połysk złota, płynąca tęcza, migotanie diamentu), więc ruch barw kosztuje tyle samo dla 1 i dla 60 zwierzaków.
-- Zwierzaki z małych kostek (pole krok w danych, zapis: modele/woksele.py) mają na wszystkich ściankach wspólny wzór cegiełek (Cegielki.luau);
-- wariant to wtedy obrazek 64 × 64 z tymi samymi cegiełkami, po których biegnie blask, tęcza albo migotanie.
local AssetService = game:GetService("AssetService")
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local V3, V2, C3 = Vector3.new, Vector2.new, Color3.new
local ATR = Enum.MeshAttribute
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
local SWIATLO = V3(-0.32, 0.80, -0.52).Unit -- skąd „świeci” namalowany połysk
local ZLOTO = { { -1, hex("F09A2A") }, { -0.6, hex("B4600F") }, { -0.12, hex("DE8A1A") }, { 0.28, hex("FFB01F") }, { 0.62, hex("FFCC48") }, { 0.86, hex("FFE99E") }, { 1, hex("FFF8DC") } }
local DIAMENT = { { -0.9, hex("5FA2F0") }, { -0.35, hex("84C6FA") }, { 0.1, hex("B4E4FF") }, { 0.5, hex("DDF5FF") }, { 0.85, hex("FFFFFF") } }
local CIEN = { { -1, hex("1A1140") }, { 0.1, hex("251A58") }, { 0.75, hex("3A2C80") }, { 1, hex("4A3A98") } }
local TECZA = { hex("FF4F9A"), hex("FF8A34"), hex("FFD93B"), hex("4FE07C"), hex("36BDFF"), hex("9A6BFF") }
local function jasnosc(c) return 0.30 * c.R + 0.59 * c.G + 0.11 * c.B end

---------------------------------------------------------------- wspólne obrazki wariantów
local SZER, WYS = 64, 4
local obrazy = {} -- [wariant] = { im, buf, bylo }
local function pisz(b, i, r, g, bl)
	buffer.writeu8(b, i * 4, r)
	buffer.writeu8(b, i * 4 + 1, g)
	buffer.writeu8(b, i * 4 + 2, bl)
	buffer.writeu8(b, i * 4 + 3, 255)
end
local MALUJ = {
	gold = function(b, t) -- pas światła przebiega po ciele co 3,2 s
		local s = (t / 3.2) % 1 * 2.2 - 0.6
		for x = 0, SZER - 1 do
			local d = (x / SZER - s) / 0.085
			local k = math.exp(-d * d)
			for y = 0, WYS - 1 do pisz(b, y * SZER + x, 224 + 31 * k, 218 + 37 * k, 204 + 51 * k) end
		end
	end,
	rainbow = function(b, t)
		for x = 0, SZER - 1 do
			local u = (x / SZER - t * 0.22) % 1 * 6
			local i = floor(u)
			local c = TECZA[i + 1]:Lerp(TECZA[(i + 1) % 6 + 1], gladko(0.15, 0.85, u - i))
			for y = 0, WYS - 1 do pisz(b, y * SZER + x, c.R * 255, c.G * 255, c.B * 255) end
		end
	end,
	diamond = function(b, t) -- każda ścianka bierze barwę z jednego punktu obrazka, więc błyska osobno
		for i = 0, SZER * WYS - 1 do
			local k = max(0, sin(t * (1.1 + 1.3 * los(i, 3)) + 6.28 * los(i, 5))) ^ 14
			local f = 0.5 + 0.5 * sin(t * 0.7 + i * 0.9)
			pisz(b, i, 206 + 14 * f + 35 * k, 214 + 12 * (1 - f) + 29 * k, 232 + 23 * k)
		end
	end,
}
local function obraz(wariant)
	local o = obrazy[wariant]
	if not o and MALUJ[wariant] then
		o = { im = AssetService:CreateEditableImage({ Size = V2(SZER, WYS) }), buf = buffer.create(SZER * WYS * 4), bylo = -9 }
		obrazy[wariant] = o
	end
	return o
end
-- Ożywia barwy wariantu; można wołać dla każdego zwierzaka w każdej klatce, praca wykona się najwyżej 20 razy na sekundę.
function S.ozyw(wariant, t)
	local o = obrazy[wariant]
	if not o or math.abs(t - o.bylo) < 0.05 then return end
	o.bylo = t
	MALUJ[wariant](o.buf, t)
	o.im:WritePixelsBuffer(Vector2.zero, V2(SZER, WYS), o.buf)
end

---------------------------------------------------------------- warianty z cegiełek: jeden obrazek na wariant, powtarza się co 16 kostek
local BOK, KOSTKA = 64, 4 -- pikseli obrazka, pikseli na kostkę
local WZ = table.create(BOK * BOK, 1) -- jasność cegiełek: ten sam układ co w narzedzia/mix/cegielki.py (cegiełka 4 × 2 kostki)
local NRC = table.create(BOK * BOK, 0) -- która to cegiełka (do migotania)
for y = 0, BOK - 1 do
	local rz = y // (2 * KOSTKA)
	for x = 0, BOK - 1 do
		local u, v = (x + 2 * KOSTKA * (rz % 2)) % (4 * KOSTKA), y % (2 * KOSTKA)
		WZ[y * BOK + x + 1] = if v == 2 * KOSTKA - 1 or u == 4 * KOSTKA - 1 then 0.84 elseif v == 0 or u == 0 then 1 else 0.96
		NRC[y * BOK + x + 1] = rz * 5 + ((x + 2 * KOSTKA * (rz % 2)) % BOK) // (4 * KOSTKA)
	end
end
local RAMPA_T = {} -- tęcza stopniami, jak w pixel arcie
for i = 0, 23 do
	local u = i / 24 * 6
	RAMPA_T[i] = TECZA[floor(u) + 1]:Lerp(TECZA[(floor(u) + 1) % 6 + 1], u - floor(u))
end
local MALUJ_C = {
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
local obrazyC = {}
local function obrazC(wariant)
	local o = obrazyC[wariant]
	if not o and MALUJ_C[wariant] then
		o = { im = AssetService:CreateEditableImage({ Size = V2(BOK, BOK) }), buf = buffer.create(BOK * BOK * 4), bylo = -9 }
		obrazyC[wariant] = o
	end
	return o
end
local ozywStare = S.ozyw
function S.ozyw(wariant, t)
	local o = obrazyC[wariant]
	if o and math.abs(t - o.bylo) >= 0.07 then
		o.bylo = t
		MALUJ_C[wariant](o.buf, t)
		o.im:WritePixelsBuffer(Vector2.zero, V2(BOK, BOK), o.buf)
	end
	if obrazy[wariant] then ozywStare(wariant, t) end
end
-- barwa wierzchołka w wariancie: ton bierze z jasności zwykłej barwy, więc widać te same plamy, brzegi i cienie
local ZLOTO_C = { { 0.10, hex("6A3410") }, { 0.32, hex("B4600F") }, { 0.55, hex("E8941C") }, { 0.75, hex("FFB92A") }, { 0.9, hex("FFD85A") }, { 1, hex("FFF0B0") } }
local DIAMENT_C = { { 0.10, hex("2C3E86") }, { 0.32, hex("4E8AE4") }, { 0.55, hex("7CC4FA") }, { 0.75, hex("A8E2FF") }, { 0.9, hex("D6F4FF") }, { 1, hex("FFFFFF") } }
local function barwaC(wariant, j, n)
	local lum = jasnosc(j)
	if wariant == "gold" then return rampa(ZLOTO_C, lum) end
	if wariant == "diamond" then return rampa(DIAMENT_C, lum) end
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
local function przepisz(lista, id)
	local w = table.create(#lista)
	for i, x in lista do w[i] = { id[x[1]], id[x[2]], id[x[3]] } end
	return w
end
local function zbuduj(v, n, c, tr, uv)
	local em = L.siatka()
	local r = 0
	for _, p in v do r = max(r, math.abs(p.X), math.abs(p.Y), math.abs(p.Z)) end
	L.naroza(em, r + 0.01)
	local vi = em:BatchAdd(ATR.Vertex, v)
	local fi = em:BatchAdd(ATR.Face, przepisz(tr, vi))
	em:BatchSetFaceAttributes(fi, przepisz(tr, em:BatchAdd(ATR.Normal, n)))
	em:BatchSetFaceAttributes(fi, przepisz(tr, em:BatchAdd(ATR.Color, c, table.create(#c, 1))))
	if uv then em:BatchSetFaceAttributes(fi, przepisz(tr, em:BatchAdd(ATR.UV, uv))) end
	return L.czesc(em, Enum.Material.SmoothPlastic, 0)
end

-- barwy wariantu; od: położenie stawu, żeby pasy szły przez całe ciało, a nie przez każdą część osobno
local function przemaluj(wariant, v, n, c, tr, od, wys, stale)
	local uv = {}
	if wariant == "diamond" and not stale then
		local v2, n2, c2, t2 = {}, {}, {}, {}
		for i, x in tr do
			local a, b, e = v[x[1]], v[x[2]], v[x[3]]
			local N = (b - a):Cross(e - a)
			N = if N.Magnitude > 1e-9 then N.Unit else n[x[1]]
			local j = c[x[1]]
			local ciemny = jasnosc(j) < 0.26
			local k = rampa(DIAMENT, N:Dot(SWIATLO) * 0.85 + (los(i, 7) - 0.5) * 0.8)
			if los(i, 9) > 0.78 then k = k:Lerp(hex("CDB6FF"), 0.55) end
			k = if ciemny then hex("2C3E86") else k:Lerp(C3(k.R * j.R, k.G * j.G, k.B * j.B), 0.16)
			local p = V2((floor(los(i, 11) * SZER) + 0.5) / SZER, (floor(los(i, 12) * WYS) + 0.5) / WYS)
			for q = 1, 3 do
				table.insert(v2, v[x[q]])
				table.insert(n2, N)
				table.insert(c2, k)
				table.insert(uv, p)
			end
			t2[i] = { i * 3 - 2, i * 3 - 1, i * 3 }
		end
		return v2, n2, c2, t2, uv
	end
	local w = {}
	for i, j in c do
		local d = n[i]:Dot(SWIATLO)
		local lum = jasnosc(j)
		local p = v[i] + od
		if stale then
			w[i] = j
		elseif wariant == "gold" then
			local k = rampa(ZLOTO, d)
			w[i] = if lum < 0.26 then hex("6A3410") else k:Lerp(hex("A65A12"), 0.55 * (1 - gladko(0.25, 0.85, lum)))
			uv[i] = V2((0.45 * p.Y + 0.30 * p.X - 0.12 * p.Z) / wys + 0.35, 0.5)
		elseif wariant == "rainbow" then
			local k = (0.74 + 0.26 * gladko(0.2, 0.9, lum)) * (0.88 + 0.12 * d)
			w[i] = if lum < 0.26 then C3(0.20, 0.12, 0.30) else C3(k, k, k)
			uv[i] = V2((0.62 * p.Y + 0.34 * p.X + 0.30 * p.Z) / wys, 0.5)
		elseif wariant == "cien" then
			w[i] = rampa(CIEN, n[i].Y)
		else
			w[i] = j
		end
	end
	return v, n, w, tr, if #uv > 0 then uv else nil
end

local wzory = {} -- [dane][wariant] = { { m, kosc, stale }, … }
local function budujZKostek(dane, wariant, st)
	local w = {}
	local function czesc(v, n, c, tr, od, zwykla)
		local uv = table.create(#v)
		for i, p in v do
			uv[i] = Cegielki.uv(p + od, n[i], dane.krok)
			c[i] = if zwykla then c[i] else barwaC(wariant, c[i], n[i])
		end
		return Cegielki.siatka(v, n, c, tr, uv, { bez = wariant == "cien" })
	end
	if wariant == "cien" then -- sylwetka: wszystko w jednej części, bez spoin
		local v, n, c, tr = {}, {}, {}, {}
		for _, d in dane.siatki do wczytaj(d, dane.zakres, v, n, c, tr, st[d.kosc]) end
		local m = czesc(v, n, c, tr, Vector3.zero)
		m.Name = "Sylwetka"
		return { { m = m } }
	end
	local o = obrazC(wariant)
	if o then S.ozyw(wariant, os.clock()) end
	for _, d in dane.siatki do
		local v, n, c, tr = {}, {}, {}, {}
		wczytaj(d, dane.zakres, v, n, c, tr, Vector3.zero)
		local m = czesc(v, n, c, tr, st[d.kosc], d.stale)
		if o and not d.stale then m.TextureContent = Content.fromObject(o.im) end
		m.Name = d.kosc
		table.insert(w, { m = m, kosc = d.kosc, stale = d.stale })
	end
	return w
end
local function buduj(dane, wariant)
	local w = {}
	local st = {}
	for _, k in dane.kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
	if dane.krok then return budujZKostek(dane, wariant, st) end
	if wariant == "cien" then -- sylwetka: wszystko w jednej części
		local v, n, c, tr = {}, {}, {}, {}
		for _, d in dane.siatki do wczytaj(d, dane.zakres, v, n, c, tr, st[d.kosc]) end
		local m = zbuduj(przemaluj("cien", v, n, c, tr, Vector3.zero, dane.wys))
		m.Name = "Sylwetka"
		w[1] = { m = m }
	else
		local o = obraz(wariant)
		if o then S.ozyw(wariant, os.clock()) end
		for _, d in dane.siatki do
			local v, n, c, tr = {}, {}, {}, {}
			wczytaj(d, dane.zakres, v, n, c, tr, Vector3.zero)
			local m = zbuduj(przemaluj(wariant, v, n, c, tr, st[d.kosc], dane.wys, d.stale))
			if o and not d.stale then m.TextureContent = Content.fromObject(o.im) end
			m.Name = d.kosc
			table.insert(w, { m = m, kosc = d.kosc, stale = d.stale })
		end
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
