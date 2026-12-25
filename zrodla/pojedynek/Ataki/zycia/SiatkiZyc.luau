--!native
-- „Nine Lives”: płaska pieczęć pod piłką i układ palców łapy. Duchy, kometę i ognistą łapę z kostek robi modele/zycia.py (DaneZyc.luau).
local L = require(script.Parent.Klocki)
local RGB, E = Color3.fromRGB, L.E
local sqrt, abs, sin, cos, rad = math.sqrt, math.abs, math.sin, math.cos, math.rad
local N = {}
N.PALCE = { { -0.70, 0.36, 30, 0.96 }, { -0.27, 0.78, 9, 1.08 }, { 0.27, 0.78, -9, 1.08 }, { 0.70, 0.36, -30, 0.96 } } -- x, y, obrót, wielkość (jednostka: połowa wysokości dłoni)
-- obie części leżą w XZ i mają promień 1: krąg, który się obraca, i odcisk łapy palcami od strzelca
function N.krag()
	local A, B, C = E(RGB(255, 214, 80)), E(RGB(255, 150, 40)), E(RGB(238, 80, 36))
	return L.plaskorzezba(25, 1.02, function(x, y)
		local q, f = sqrt(x * x + y * y), math.atan2(y, x)
		if q > 0.90 and q < 1 then return if (f * 9 / math.pi) // 1 % 3 == 0 then A else B, 0.05 end
		if q > 0.72 and q < 0.80 and (f * 9 / math.pi) // 1 % 2 == 0 then return C, 0.025 end
		return nil
	end, { lezy = true, tyl = 0 })
end
function N.odcisk()
	local A, B = E(RGB(255, 236, 140)), E(RGB(255, 184, 56))
	return L.plaskorzezba(21, 1, function(x, y)
		local function pole(cx, cy, rx, ry, kat)
			local c, s = cos(rad(kat)), sin(rad(kat))
			local u, v = (x - cx) * c + (y - cy) * s, (y - cy) * c - (x - cx) * s
			return abs(u / rx) ^ 2.4 + abs(v / ry) ^ 2.4
		end
		local d = math.min(pole(0, -0.24, 0.48, 0.32, 0), pole(0, -0.06, 0.28, 0.26, 0))
		for _, p in N.PALCE do d = math.min(d, pole(p[1] * 0.92, p[2] * 0.80 + 0.04, 0.20, 0.25, p[3])) end
		if d > 1 then return nil end
		return if d < 0.5 then A else B, 0.05
	end, { lezy = true, tyl = 0 })
end
return N
