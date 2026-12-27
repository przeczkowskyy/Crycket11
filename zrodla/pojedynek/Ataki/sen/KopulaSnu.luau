-- Niebo Infinite Dream: indygo przechodzi w fiolet i lila, na widnokręgu kłębią się lila chmury, wszędzie żółte pikselowe gwiazdy. Widoczne tylko od środka.
-- Promień 1, +Y w górę. K.nowa(): górna połowa (nad boiskiem i we śnie), K.dol(): dolna, tylko we śnie. K.portal(): fioletowy krąg z gwiazdami na końcu rury, przodem do +Z.
local L = require(script.Parent.Klocki)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, pi, floor, max, min, abs, rad = math.sin, math.cos, math.pi, math.floor, math.max, math.min, math.abs, math.rad
local los, E = L.los, L.E
local K = {}
local N = 120 -- pól dookoła
local KR = 360 / N
-- od widnokręgu w górę: { do ilu stopni, barwa }
local NIEBO = { { 5, RGB(196, 128, 226) }, { 10, RGB(162, 100, 216) }, { 16, RGB(128, 78, 202) }, { 24, RGB(98, 62, 184) }, { 33, RGB(74, 50, 164) }, { 46, RGB(55, 41, 142) }, { 99, RGB(41, 32, 118) } }
local OTCHLAN = { { 10, RGB(162, 100, 216) }, { 22, RGB(112, 70, 192) }, { 40, RGB(74, 50, 164) }, { 99, RGB(46, 34, 126) } } -- pod nogami
local CHMURY = { RGB(255, 226, 250), RGB(232, 184, 248), RGB(204, 150, 240) } -- brzeg, środek, dół kłębów
local GWIAZDY = { RGB(255, 226, 112), RGB(255, 200, 74), RGB(255, 246, 206) }
local function garb(az, faza) -- wysokość kłębów chmur (stopnie)
	local w = 0
	for i = 1, 26 do
		local s, r = (i + 0.5 * los(i, faza)) * 360 / 26, 7 + 6 * los(i, faza + 1)
		local d = abs((az - s + 180) % 360 - 180)
		if d < r then w = max(w, (1.5 + 5.5 * los(i, faza + 2)) + 0.62 * math.sqrt(r * r - d * d)) end
	end
	return w
end
local function pasmo(tab, el, ziarno)
	for i, p in tab do
		if el < p[1] + (if i < #tab then 2.2 * (los(ziarno, i) - 0.5) else 0) then return p[2] end
	end
	return tab[#tab][2]
end
local function plotno()
	local em = L.siatka()
	L.naroza(em, 1.02)
	local kol = {}
	local function pkt(az, el, r)
		local a, e = rad(az), rad(el)
		return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * r
	end
	return em, function(a0, a1, e0, e1, c, r) -- przodem do środka
		if not kol[c] then kol[c] = em:AddColor(E(c), 1) end
		local k = kol[c]
		r = r or 1
		local v1, v2, v3, v4 = em:AddVertex(pkt(a0, e0, r)), em:AddVertex(pkt(a1, e0, r)), em:AddVertex(pkt(a1, e1, r)), em:AddVertex(pkt(a0, e1, r))
		em:SetFaceColors(em:AddTriangle(v1, v2, v3), { k, k, k })
		em:SetFaceColors(em:AddTriangle(v1, v3, v4), { k, k, k })
	end
end
local function rzad(plyta, e0, e1, n, barwa) -- sąsiednie pola tej samej barwy łączą się (najwyżej cztery)
	local kr, i = 360 / n, 0
	while i < n do
		local c, w = barwa((i + 0.5) * kr), 1
		while i + w < n and w * kr < 11 and barwa((i + w + 0.5) * kr) == c do w += 1 end
		plyta(i * kr, (i + w) * kr, e0 - 0.2, e1, c) -- 0,2: zakład, bez niego między rzędami prześwituje dzień
		i += w
	end
end
local function gwiazda(plyta, az, el, b, c, duza) -- krzyżyk z pikseli
	local s = 1 / cos(rad(el))
	plyta(az - b * s * 1.5, az + b * s * 1.5, el - b / 2, el + b / 2, c, 0.985)
	plyta(az - b * s * 0.5, az + b * s * 0.5, el + b / 2, el + b * 1.5, c, 0.985)
	plyta(az - b * s * 0.5, az + b * s * 0.5, el - b * 1.5, el - b / 2, c, 0.985)
	if duza then plyta(az - b * s * 0.5, az + b * s * 0.5, el - b / 2, el + b / 2, GWIAZDY[3], 0.98) end
end
function K.nowa()
	local em, plyta = plotno()
	local od = os.clock()
	local rzedy = {}
	for i = 0, 21 do rzedy[i + 1] = -4 + 2.2 * i end
	for _, x in { 50, 60, 72, 89.9 } do table.insert(rzedy, x) end
	for j = 1, #rzedy - 1 do
		local e0, e1 = rzedy[j], rzedy[j + 1]
		local sr = (e0 + e1) / 2
		rzad(plyta, e0, e1, if e0 >= 40 then N / 3 else N, function(az)
			local i = floor(az / KR)
			if sr < 26 then
				local g = garb(az, 3)
				if sr < g * 0.62 - 2 then return CHMURY[if sr > g * 0.62 - 4.6 then 1 elseif sr > g * 0.62 - 8 then 2 else 3] end -- bliższy wał
				local h = garb(az + 11, 9) * 1.35
				if sr < h then return if sr > h - 2.4 then RGB(186, 128, 232) else RGB(150, 98, 214) end -- dalszy, ciemniejszy
			end
			return pasmo(NIEBO, sr, floor(i / 2) + j * 57)
		end)
		if os.clock() - od > 0.006 then
			task.wait()
			od = os.clock()
		end
	end
	for i = 1, 74 do
		local az = if i % 4 == 0 then los(i, 1) * 360 else (los(i, 1) - 0.5) * 170
		local el = 15 + 44 * los(i, 2) ^ 1.2
		gwiazda(plyta, az, el, 0.34 + 0.50 * los(i, 3) ^ 2, GWIAZDY[if i % 3 == 0 then 2 else 1], i % 4 == 1)
	end
	for i = 1, 110 do
		local az, el, b = (los(i, 5) - 0.5) * (if i % 4 == 0 then 360 else 180), 12 + 46 * los(i, 6), 0.26 + 0.2 * los(i, 7)
		plyta(az, az + b / cos(rad(el)), el, el + b, GWIAZDY[i % 3 + 1], 0.985)
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function K.dol()
	local em, plyta = plotno()
	local rzedy = { -89.9, -70, -56, -44, -36, -30, -25, -21, -17, -13.5, -10, -7, -4 }
	for j = 1, #rzedy - 1 do
		local e0, e1 = rzedy[j], rzedy[j + 1]
		local sr = -(e0 + e1) / 2
		rzad(plyta, e0, e1, if sr > 26 then N / 5 else N / 3, function(az)
			local g = garb(az + 40, 17) * 1.1
			if sr < g then return CHMURY[if sr > g - 4 then 3 elseif sr > g - 9 then 2 else 1] end
			return pasmo(OTCHLAN, sr, floor(az / KR / 2) + j * 31)
		end)
	end
	for i = 1, 26 do gwiazda(plyta, (los(i, 11) - 0.5) * 200, -18 - 44 * los(i, 12), 0.4 + 0.5 * los(i, 13), GWIAZDY[i % 2 + 1], i % 3 == 0) end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function K.portal()
	return L.plaskorzezba(23, 1, function(x, y)
		local r = math.sqrt(x * x + y * y)
		if r > 1 then return nil end
		local f = math.atan2(y, x) + r * 5 -- wir
		local gw = los(floor(x * 11.5 + 40), floor(y * 11.5 + 70))
		if r < 0.8 and gw > 0.93 then return E(GWIAZDY[1]) end
		local jasny = sin(3 * f) > 0.25
		return E(if r > 0.88 then RGB(255, 214, 255) elseif r > 0.72 then RGB(206, 122, 255) elseif jasny then RGB(142, 72, 232) elseif r > 0.35 then RGB(96, 46, 196) else RGB(58, 28, 142))
	end, { tyl = false })
end
return K
