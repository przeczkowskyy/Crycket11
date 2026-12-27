-- Niebo High Noon: kopuła zachodu z pikselowych pól (od żaru przy horyzoncie po ciemny fiolet w górze, smugi chmur, zarys gór stołowych), widoczna tylko od środka.
-- Promień 1, +Y w górę, słońce stoi przy −Z. Sąsiednie pola tej samej barwy w rzędzie łączą się (najwyżej cztery, żeby cięciwa nie odstawała od łuku). Składa się z L.siatka().
local L = require(script.Parent.Klocki)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, floor, exp, abs = math.sin, math.cos, math.floor, math.exp, math.abs
local los, E = L.los, L.E
local K = {}
local N = 144 -- pól dookoła
local RZEDY = {} -- granice rzędów (stopnie nad horyzontem)
for i = 0, 20 do RZEDY[i + 1] = -4 + 2.2 * i end
for _, x in { 47, 55, 65, 77, 90 } do table.insert(RZEDY, x) end
local NIEBO = { RGB(255, 148, 52), RGB(250, 112, 44), RGB(230, 80, 48), RGB(196, 56, 62), RGB(152, 44, 82), RGB(112, 38, 94), RGB(78, 32, 92), RGB(54, 26, 78), RGB(38, 20, 62) }
local CHMURA = { RGB(255, 186, 96), RGB(255, 134, 72), RGB(236, 92, 76), RGB(190, 64, 92), RGB(136, 52, 106) }
local GORA = { RGB(120, 40, 46), RGB(92, 30, 46) } -- góry stołowe w dali
-- góry: azymut, pół szerokości, wysokość, numer barwy
local GORY = { { -46, 9, 9, 1 }, { -30, 4, 13, 1 }, { 34, 7, 10, 1 }, { 47, 4, 14.5, 2 }, { 78, 14, 9, 1 }, { -84, 12, 11, 2 }, { 130, 16, 8, 1 }, { -135, 14, 10, 1 }, { 178, 12, 8, 2 } }
local function pole(az, el)
	for _, g in GORY do
		local d = abs((az - g[1] + 180) % 360 - 180)
		if el < g[3] and d < g[2] * (1 + 0.5 * math.max(0, 1 - el / (0.45 * g[3]))) then return GORA[g[4]] end
	end
	local dal = abs((az + 180) % 360 - 180) / 180 -- 0 przy słońcu, 1 po drugiej stronie
	local x = (el + 4) / 6.6 + 2.6 * dal ^ 1.3
	local nr = math.clamp(floor(x + 0.5 * (los(floor(az / 5), floor(el / 2.2)) - 0.5)) + 1, 1, #NIEBO)
	-- długie, płaskie smugi chmur
	local c = sin(az * 0.085 + 2.1 * sin(el * 0.33)) + 0.8 * sin(az * 0.21 + el * 0.9 + 1.3) + 0.35 * los(floor(az / 7.5), floor(el / 2.2) + 9)
	if el > 5 and el < 36 and c > 1.22 then return CHMURA[math.clamp(floor(x * 0.62) + 1, 1, #CHMURA)] end
	return NIEBO[nr]
end
function K.nowa()
	local em = L.siatka()
	L.naroza(em, 1.02)
	local kol = {}
	local function barwa(c)
		if not kol[c] then kol[c] = em:AddColor(E(c), 1) end
		return kol[c]
	end
	local function pkt(az, el)
		local a, e = math.rad(az), math.rad(el)
		return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))
	end
	local od = os.clock()
	for j = 1, #RZEDY - 1 do
		local e0, e1 = RZEDY[j], RZEDY[j + 1]
		local n = if e0 >= 55 then N / 4 elseif e0 >= 40 then N / 2 else N
		local kr = 360 / n
		local i = 0
		while i < n do
			local c = pole((i + 0.5) * kr, (e0 + e1) / 2)
			local w = 1
			while i + w < n and w < 4 and pole((i + w + 0.5) * kr, (e0 + e1) / 2) == c do w += 1 end
			local a0, a1, k = i * kr, (i + w) * kr, barwa(c)
			local v1, v2, v3, v4 = em:AddVertex(pkt(a0, e0)), em:AddVertex(pkt(a1, e0)), em:AddVertex(pkt(a1, e1)), em:AddVertex(pkt(a0, e1))
			em:SetFaceColors(em:AddTriangle(v1, v2, v3), { k, k, k })
			if e1 < 89 then em:SetFaceColors(em:AddTriangle(v1, v3, v4), { k, k, k }) end
			i += w
		end
		if os.clock() - od > 0.006 then
			task.wait()
			od = os.clock()
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
return K
