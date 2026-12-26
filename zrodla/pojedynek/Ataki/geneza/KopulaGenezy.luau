-- Gwiezdna czerń Genesis Paw: kopuła z pikselowych pól (czerń, mgławice, gwiazdy), widoczna tylko od środka. Promień 1, +Y w górę; środek mgławic przy −Z.
-- Sąsiednie pola tej samej barwy w rzędzie łączą się (najwyżej cztery, żeby cięciwa nie odstawała od łuku). Składa się z L.siatka(), rusza nią Strzal.luau.
local L = require(script.Parent.Klocki)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, pi, floor, exp, max, abs = math.sin, math.cos, math.pi, math.floor, math.exp, math.max, math.abs
local los, E = L.los, L.E
local K = {}
local N = 160 -- pól dookoła
local RZEDY = {} -- granice rzędów (stopnie nad horyzontem): gęsto tam, gdzie patrzy kamera
for i = 0, 23 do RZEDY[i + 1] = -4 + 2.1 * i end
for _, x in { 50, 58, 66, 76, 90 } do table.insert(RZEDY, x) end
local CZERN = { RGB(16, 10, 34), RGB(12, 8, 28), RGB(9, 6, 22), RGB(7, 5, 18) } -- od horyzontu w górę
-- od rdzenia mgławicy na zewnątrz
local MGLA = { RGB(255, 190, 236), RGB(222, 104, 226), RGB(148, 66, 214), RGB(92, 48, 176), RGB(54, 34, 126), RGB(32, 20, 80), RGB(21, 13, 52) }
local BLEKIT = { RGB(206, 226, 255), RGB(104, 146, 255), RGB(66, 92, 228), RGB(48, 56, 176), RGB(38, 38, 126), RGB(26, 22, 80), RGB(19, 13, 52) }
-- mgławice: azymut (0 = −Z, w prawo), wysokość, długość, szerokość, pochylenie (stopnie), faza
local CHMURY = { { -40, 13, 26, 6.5, -24, 1 }, { 38, 15, 28, 7, 28, 2 }, { -8, 38, 30, 5, 10, 3 }, { 92, 20, 26, 7, -18, 4 }, { -100, 18, 28, 7, 20, 5 }, { 170, 20, 40, 8, 8, 6 } }
local GWIAZDY = { RGB(255, 206, 110), RGB(180, 150, 255), RGB(255, 244, 222) }
local function pole(az, el)
	local naj, zimna = 0, false
	for _, c in CHMURY do
		local x, y = (az - c[1] + 180) % 360 - 180, el - c[2]
		local a = math.rad(c[5])
		local u, v = x * cos(a) + y * sin(a), -x * sin(a) + y * cos(a)
		v += 2.4 * sin(u * 0.16 + c[6] * 2)
		local s = exp(-(u / c[3]) ^ 2 * 2.2 - (v / c[4]) ^ 2 * 2.2) * (0.72 + 0.56 * los(floor(az / 2.25), floor((el + 4) / 2.1) + c[6]))
		if s > naj then naj, zimna = s, sin(u * 0.13 + c[6] * 1.7) > 0.15 end
	end
	if naj > 0.13 then
		local p = if zimna then BLEKIT else MGLA
		return p[if naj > 0.99 then 1 elseif naj > 0.86 then 2 elseif naj > 0.68 then 3 elseif naj > 0.50 then 4 elseif naj > 0.34 then 5 elseif naj > 0.22 then 6 else 7]
	end
	return CZERN[if el < 6 then 1 elseif el < 16 then 2 elseif el < 34 then 3 else 4]
end
function K.nowa()
	local em = L.siatka()
	L.naroza(em, 1.02)
	local kol = {}
	local function barwa(c)
		if not kol[c] then kol[c] = em:AddColor(E(c), 1) end
		return kol[c]
	end
	local function pkt(az, el, r)
		local a, e = math.rad(az), math.rad(el)
		return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * (r or 1)
	end
	local function plyta(a0, a1, e0, e1, c, r) -- przodem do środka
		local k = barwa(c)
		local v1, v2, v3, v4 = em:AddVertex(pkt(a0, e0, r)), em:AddVertex(pkt(a1, e0, r)), em:AddVertex(pkt(a1, e1, r)), em:AddVertex(pkt(a0, e1, r))
		em:SetFaceColors(em:AddTriangle(v1, v2, v3), { k, k, k })
		if e1 < 89 then em:SetFaceColors(em:AddTriangle(v1, v3, v4), { k, k, k }) end
	end
	local od = os.clock()
	for j = 1, #RZEDY - 1 do
		local e0, e1 = RZEDY[j], RZEDY[j + 1]
		local n = if e0 >= 58 then N / 4 elseif e0 >= 44 then N / 2 else N
		local kr = 360 / n
		local i = 0
		while i < n do
			local c = pole((i + 0.5) * kr, (e0 + e1) / 2)
			local w = 1
			while i + w < n and w < 4 and pole((i + w + 0.5) * kr, (e0 + e1) / 2) == c do w += 1 end
			plyta(i * kr, (i + w) * kr, e0, e1, c)
			i += w
		end
		if os.clock() - od > 0.006 then
			task.wait()
			od = os.clock()
		end
	end
	for i = 1, 190 do -- drobne gwiazdy: małe kwadraty tuż przed kopułą, gęściej przy bramce
		local az = if i % 3 == 0 then los(i, 1) * 360 else (los(i, 1) - 0.5) * 150
		local el = 3 + 52 * los(i, 2) ^ 1.3
		local b = 0.22 + 0.42 * los(i, 3) ^ 3
		plyta(az - b / 2 / cos(math.rad(el)), az + b / 2 / cos(math.rad(el)), el - b / 2, el + b / 2, GWIAZDY[if i % 5 == 0 then 1 elseif i % 4 == 0 then 2 else 3], 0.985)
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
return K
