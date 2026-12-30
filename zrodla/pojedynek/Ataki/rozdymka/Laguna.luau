-- LAGUNA Pufferfish Panic: jedyny strzał, w którym jest słoneczny dzień nad ciepłą, płytką wodą. Składa siatki, a rusza nimi Strzal.luau (M:_laguna).
-- niebo(): kopuła o promieniu 1, od środka: złoto nad widnokręgiem, wyżej turkus, pikselowe słońce i kłęby chmur. Środek (−Z) stoi za bramką.
-- tafla(): krąg płytkiej wody o promieniu 1; brzeg(): biała piana na jego skraju; blaski(nr): jaśniejsze kreski na wodzie, kawałek 20 × 16 studów.
-- plaza(): mokry piasek wzdłuż jednego boku boiska, wodą do środka (−X); fala(): piana, która na niego wchodzi i z niego schodzi.
-- krag(): biały pierścień na wodzie; cien(): ciemniejsza plama pod rybą.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local DaneP = require(script.Parent.DanePlazy)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, floor, max, min, abs, rad, sqrt, atan2 = math.sin, math.cos, math.floor, math.max, math.min, math.abs, math.rad, math.sqrt, math.atan2
local los, E = L.los, L.E
local K = {}
---------------------------------------------------------------- niebo
local N = 120
local KR = 360 / N
-- od widnokręgu w górę: { do ilu stopni, barwa }
local NIEBO = { { 2.5, RGB(255, 226, 150) }, { 6, RGB(255, 238, 184) }, { 9.5, RGB(236, 246, 206) }, { 13.5, RGB(186, 240, 220) }, { 18.5, RGB(136, 228, 222) }, { 25, RGB(92, 212, 218) }, { 35, RGB(62, 192, 212) }, { 50, RGB(44, 172, 204) }, { 99, RGB(34, 152, 194) } }
local CHMURY = { RGB(255, 255, 248), RGB(255, 246, 222), RGB(255, 226, 184) } -- brzeg, środek, dół kłębów
local SLONCE = { az = -21, el = 15.5, { 0.62, RGB(255, 250, 214) }, { 0.84, RGB(255, 226, 112) }, { 1.0, RGB(255, 200, 74) } }
local SLR = 5.2 -- promień słońca w stopniach
local function garb(az, faza, ile, dl) -- wysokość kłębów chmur (stopnie)
	local w = 0
	for i = 1, ile do
		local s, r = (i + 0.7 * los(i, faza)) * 360 / ile, dl + 5 * los(i, faza + 1)
		local d = abs((az - s + 180) % 360 - 180)
		if d < r then w = max(w, (0.4 + 3.4 * los(i, faza + 2)) + 0.55 * sqrt(r * r - d * d)) end
	end
	return w
end
local GORA, GORA2, PLAZKA = RGB(98, 196, 168), RGB(70, 172, 160), RGB(255, 232, 176)
local WYSPA = { { -8, 8, 0, 0.7, PLAZKA }, { -6.4, 5.4, 0.7, 1.7, GORA2 }, { -5, 3.2, 1.7, 2.7, GORA }, { -3.6, 0.6, 2.7, 3.6, GORA }, { -2.6, -0.8, 3.6, 4.3, GORA }, -- { od, do, dół, góra } w stopniach, barwa
	{ 5.6, 6.0, 0.7, 3.4, GORA2 }, { 4.2, 7.4, 3.4, 3.9, GORA }, { 5.0, 6.6, 3.9, 4.3, GORA }, { 3.8, 4.5, 2.9, 3.4, GORA }, { 7.1, 7.8, 2.9, 3.4, GORA } }
function K.niebo()
	local em = L.siatka()
	L.naroza(em, 1.02)
	local kol = {}
	local function pkt(az, el, r)
		local a, e = rad(az), rad(el)
		return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * r
	end
	local function plyta(a0, a1, e0, e1, c, r) -- przodem do środka
		if not kol[c] then kol[c] = em:AddColor(E(c), 1) end
		local k = kol[c]
		local v1, v2, v3, v4 = em:AddVertex(pkt(a0, e0, r)), em:AddVertex(pkt(a1, e0, r)), em:AddVertex(pkt(a1, e1, r)), em:AddVertex(pkt(a0, e1, r))
		em:SetFaceColors(em:AddTriangle(v1, v2, v3), { k, k, k })
		em:SetFaceColors(em:AddTriangle(v1, v3, v4), { k, k, k })
	end
	local rzedy = {}
	for i = 0, 17 do rzedy[i + 1] = -4 + 1.9 * i end
	for _, x in { 32, 36, 42, 50, 64, 89.9 } do table.insert(rzedy, x) end
	local od = os.clock()
	for j = 1, #rzedy - 1 do
		local e0, e1 = rzedy[j], rzedy[j + 1]
		local sr, n = (e0 + e1) / 2, if e0 >= 30 then N / 3 else N
		local function barwa(i, m)
			local az = (i + 0.5) * m
			if sr < 20 then
				local g = garb(az, 3, 17, 8) * 0.9 - 1
				if sr < g then return CHMURY[if sr > g - 2.2 then 1 elseif sr > g - 5 then 2 else 3] end
			end
			for q, p in NIEBO do
				if sr < p[1] + (if q < #NIEBO then 1.6 * (los(floor(i / 3) + j * 57, q) - 0.5) else 0) then return p[2] end
			end
			return NIEBO[#NIEBO][2]
		end
		local m, i = 360 / n, 0
		while i < n do -- sąsiednie pola tej samej barwy łączą się (najwyżej 11 stopni, żeby cięciwa nie odstawała od łuku)
			local c, w = barwa(i, m), 1
			while i + w < n and w * m < 11 and barwa(i + w, m) == c do w += 1 end
			plyta(i * m, (i + w) * m, e0 - 0.2, e1, c, 1) -- 0,2: zakład między rzędami
			i += w
		end
		if os.clock() - od > 0.006 then
			task.wait()
			od = os.clock()
		end
	end
	-- wysepki z palmami na widnokręgu
	for _, w in { { 27, 1.0 }, { -44, 1.3 }, { 74, 1.2 }, { -98, 1.1 }, { 140, 1.3 } } do
		local a, k = w[1], w[2]
		for _, p in WYSPA do plyta(a + p[1] * k, a + p[2] * k, p[3] * k - 1.2, p[4] * k - 1.2, p[5], 0.985) end
	end
	-- słońce z pikseli, z krótkimi promieniami; siedzi za chmurami, więc jest odrobinę dalej niż one
	local b = SLR / 6
	for y = -6, 6 do
		local a, c0 = nil, nil
		for x = -6, 7 do
			local r = sqrt(x * x + y * y) / 6.4
			local c
			if x < 7 then for _, p in ipairs(SLONCE) do if r <= p[1] then c = p[2] break end end end
			if c ~= c0 then
				if c0 then
					local e = SLONCE.el + y * b
					local s = 1 / cos(rad(e))
					plyta(SLONCE.az + (a - 0.5) * b * s, SLONCE.az + (x - 0.5) * b * s, e - b / 2, e + b / 2, c0, 0.985)
				end
				a, c0 = x, c
			end
		end
	end
	for i = 0, 7 do
		local f = i * math.pi / 4
		local x, y, q = cos(f) * SLR * 1.42, sin(f) * SLR * 1.42, if i % 2 == 0 then 0.75 else 0.55
		local e = SLONCE.el + y
		local s = 1 / cos(rad(e))
		plyta(SLONCE.az + (x - q) * s, SLONCE.az + (x + q) * s, e - q, e + q, SLONCE[2][2], 0.985)
	end
	-- osobne obłoczki wysoko
	for i, c in { { 17, 24, 1.0 }, { 44, 19, 1.3 }, { -52, 26, 1.2 }, { -5, 31, 0.8 }, { 78, 27, 1.4 }, { -86, 20, 1.3 }, { 118, 24, 1.5 }, { -128, 25, 1.4 }, { 160, 21, 1.4 }, { -165, 29, 1.1 } } do
		local az, el, k = c[1], c[2], c[3]
		for _, p in { { -4.4, 4.4, 0, 1.1, 2 }, { -3.2, 2.6, 1.1, 2.2, 1 }, { -1.4, 1.6, 2.2, 3.2, 1 }, { -5.4, -4.4, 0, 0.6, 2 }, { 4.4, 5.8, 0, 0.6, 2 }, { -3.4, 3.0, -0.6, 0, 3 } } do
			local s = k / cos(rad(el)) * (if i % 2 == 0 then -1 else 1)
			plyta(az + min(p[1] * s, p[2] * s), az + max(p[1] * s, p[2] * s), el + p[3] * k, el + p[4] * k, CHMURY[p[5]], 0.98)
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end

---------------------------------------------------------------- woda
local TAFLA = E(RGB(70, 212, 214))
local JASNA, BLASK, PIANA, PIANA2 = E(RGB(132, 236, 226)), E(RGB(236, 255, 246)), E(RGB(255, 255, 252)), E(RGB(196, 248, 240))
function K.tafla() return L.plaskorzezba(40, 1, function(x, y) return if x * x + y * y < 0.94 then TAFLA else nil, 0 end, { lezy = true, tyl = false }) end
function K.brzeg()
	return L.plaskorzezba(56, 1, function(x, y)
		local r = sqrt(x * x + y * y) + 0.020 * sin(9 * atan2(y, x)) + 0.012 * sin(17 * atan2(y, x) + 1)
		return if r > 0.975 or r < 0.86 then nil elseif r > 0.915 then PIANA else PIANA2, 0
	end, { lezy = true, tyl = false })
end
K.KAWALKI = {} -- blaski: { x, z } środka w układzie bramki
for z = 0, 5 do for x = 0, 1 do K.KAWALKI[#K.KAWALKI + 1] = { if x == 0 then -11 else 11, 0 + 16 * z } end end
local function siec(x, z) -- 0 w środku oczka, 1 na żyłce światła
	local a = sin(x * 0.52 + 1.7 * sin(z * 0.31)) + sin(z * 0.61 + 1.3 * sin(x * 0.27 + 2))
	return 1 - abs(a)
end
function K.blaski() -- słoneczna siatka na dnie i kilka białych błysków; ten sam kawałek pasuje do każdego miejsca
	return L.plaskorzezba(28, 11, function(x, y)
		local i, j = floor(x / 0.786), floor(y / 0.786)
		local s = siec(x * 1.25, y * 1.7)
		if s > 0.90 and los(i * 7 + 3, j) > 0.86 then return BLASK, 0 end
		if s > 0.80 and los(floor(i / 3), j) > 0.30 then return JASNA, 0 end
		return nil
	end, { lezy = true, tyl = false, ny = 20 })
end
function K.krag()
	return L.plaskorzezba(26, 1, function(x, y)
		local r = sqrt(x * x + y * y)
		return if r > 0.98 or r < 0.74 then nil elseif r > 0.88 then PIANA2 else PIANA, 0
	end, { lezy = true, tyl = false })
end
function K.cien()
	local c = E(RGB(28, 158, 178))
	return L.plaskorzezba(20, 1, function(x, y) return if x * x + y * y < 0.95 then c else nil, 0 end, { lezy = true, tyl = false })
end

---------------------------------------------------------------- plaża: { od krawędzi wody } piana, mokry piasek, suchy piasek
local MOKRY, PIASEK, PIASEK2 = E(RGB(222, 178, 112)), E(RGB(255, 226, 158)), E(RGB(255, 238, 186))
local function brzegX(z) return -4.4 + 1.5 * sin(z * 0.115) + 0.8 * sin(z * 0.29 + 1) end -- gdzie zaczyna się piasek (x rośnie do ściany)
K.PLAZA = { x = 28.5, z = 44, dl = 104 } -- środek prawej plaży w układzie bramki i jej długość
function K.plaza()
	local em = L.siatka()
	L.naroza(em, 52)
	local kol = {}
	local function pasek(x0, x1, z0, z1, y, c)
		if x1 - x0 < 0.05 then return end
		if not kol[c] then kol[c] = em:AddColor(c, 1) end
		local k = kol[c]
		local a, b, d, e = em:AddVertex(V3(x0, y, z0)), em:AddVertex(V3(x0, y, z1)), em:AddVertex(V3(x1, y, z1)), em:AddVertex(V3(x1, y, z0))
		em:SetFaceColors(em:AddTriangle(a, b, d), { k, k, k })
		em:SetFaceColors(em:AddTriangle(a, d, e), { k, k, k })
	end
	local kr = 1.3
	for i = 0, 79 do
		local z0 = -52 + kr * i
		local x = floor(brzegX(z0 + kr / 2) / 0.65 + 0.5) * 0.65
		pasek(x, x + 2.6, z0, z0 + kr, 0, MOKRY)
		pasek(x + 2.6, 4.2, z0, z0 + kr, 0, PIASEK)
		if los(i, 5) > 0.45 then
			local a = x + 3.2 + 3 * los(i, 6)
			pasek(a, min(4.2, a + 1.3), z0, z0 + 0.65, 0.01, PIASEK2)
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function K.fala()
	local em = L.siatka()
	L.naroza(em, 52)
	local a1, a2 = em:AddColor(PIANA, 1), em:AddColor(PIANA2, 1)
	for i = 0, 79 do
		local z0 = -52 + 1.3 * i
		local x = floor(brzegX(z0 + 0.65) / 0.65 + 0.5) * 0.65
		for q, k in { a1, a2 } do
			local x0, x1 = if q == 1 then x - 0.5 else x - 1.7, if q == 1 then x + 0.6 + 0.5 * los(i, 9) else x - 0.5
			local a, b, d, e = em:AddVertex(V3(x0, 0, z0)), em:AddVertex(V3(x0, 0, z0 + 1.3)), em:AddVertex(V3(x1, 0, z0 + 1.3)), em:AddVertex(V3(x1, 0, z0))
			em:SetFaceColors(em:AddTriangle(a, b, d), { k, k, k })
			em:SetFaceColors(em:AddTriangle(a, d, e), { k, k, k })
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function K.palma() return Mix.czesc(DaneP, "Palma"):Clone() end -- stoi w zerze, wysokość ok. 1
return K
