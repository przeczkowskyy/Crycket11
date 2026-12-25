-- Barwy i płaskie siatki strzału Zero Hour. Bryły z kostek (zegar, miecz, sprężyna, zegarek, gołąb) robi modele/czas.py → Dane*.luau, a energia to kostki z Mix.luau.
local L = require(script.Parent.Klocki)
local E, los = L.E, L.los
local RGB = Color3.fromRGB
local sin, cos, abs, max, min, pi, sqrt = math.sin, math.cos, math.abs, math.max, math.min, math.pi, math.sqrt
local TAU = 2 * pi
local S = { E = E }
-- Tony roju: 1–4 złoto od blasku do brązu, 5–7 szkło, 8 zatrzymany czas, 9 kość tarczy.
S.TONY = {
	RGB(255, 246, 200), RGB(255, 220, 104), RGB(255, 180, 48), RGB(208, 120, 36),
	RGB(214, 246, 255), RGB(128, 206, 244), RGB(196, 170, 255),
	RGB(70, 196, 184), RGB(250, 232, 204),
}
local T = S.TONY

-- Tarcza na boisku: leży w XZ, promień 1, dwunasta w −Z. Złote kreski z pikseli i cztery liczby takie same jak na wielkim zegarze.
local LICZBY = {
	{ 0, 1, { ".#.####", "##....#", ".#....#", ".#.####", ".#.#...", ".#.####" } },
	{ 1, 0, { "####", "...#", ".###", "...#", "...#", "####" } },
	{ 0, -1, { "####", "#...", "####", "#..#", "#..#", "####" } },
	{ -1, 0, { "####", "#..#", "#..#", "####", "...#", "####" } },
}
function S.tarczaPodlogi()
	local N = 42
	local cyfry = {}
	for _, d in LICZBY do
		local w = d[3]
		local x0, y0 = N / 2 + math.round(d[1] * 15 - #w[1] / 2), N / 2 + math.round(d[2] * 15 + 3) - 1
		for i, rz in w do for j = 1, #rz do if rz:sub(j, j) == "#" then cyfry[(x0 + j - 1) * 100 + y0 - i + 1] = true end end end
	end
	return L.plaskorzezba(N, 1, function(x, y)
		local r = sqrt(x * x + y * y)
		if cyfry[math.floor((x + 1) / 2 * N) * 100 + math.floor((y + 1) / 2 * N)] then return E(T[1]), 0.026 end
		if r > 0.93 and r <= 1.0 then return E(if r > 0.965 then T[2] else T[3]), 0.034 end
		if abs(r - 0.50) < 0.020 then return E(T[3]), 0.020 end
		for h = 1, 11 do -- kreski pozostałych godzin
			if h % 3 ~= 0 then
				local a = h / 12 * TAU
				if max(abs(x - 0.76 * sin(a)), abs(y - 0.76 * cos(a))) < 0.055 then return E(T[3]), 0.026 end
			end
		end
		return nil
	end, { lezy = true, tyl = 0 })
end

-- Plama zatrzymanego czasu na boisku: ciemna, morska, z jasnym brzegiem z kostek (XZ, promień 1).
function S.plama()
	return L.plaskorzezba(40, 1, function(x, y)
		local r = sqrt(x * x + y * y)
		if r > 1 then return nil end
		if r > 0.945 then return E(RGB(150, 222, 208)), 0.026 end
		if r > 0.90 then return E(RGB(48, 132, 140)), 0.012 end
		local i, j = math.floor(x * 7), math.floor(y * 20) -- rzadkie, trochę ciemniejsze cegiełki
		return E(if los(i, j * 0.37 + 2) < 0.06 then RGB(22, 58, 84) else RGB(28, 72, 98)), 0.006
	end, { lezy = true, tyl = 0 })
end

-- Koło zębate: XY, promień 1, osiem kwadratowych zębów, cztery ramiona. Ciemny brąz z turkusową piastą: na jego tle widać złotą wskazówkę.
local KOLO = { RGB(128, 80, 47), RGB(92, 54, 38), RGB(66, 38, 34), RGB(56, 163, 158) }
function S.zebatka()
	return L.plaskorzezba(17, 1, function(x, y)
		local r, u, v = sqrt(x * x + y * y), max(abs(x), abs(y)), min(abs(x), abs(y))
		local zab = (u > 0.70 and v < 0.16) or (abs(u - v) < 0.27 and r > 0.72 and r < 1.02)
		if r < 0.12 then return nil end
		if r < 0.33 then return E(KOLO[4]), 0.17 end
		if r < 0.55 then return if v < 0.13 then E(KOLO[3]) else nil, 0.07 end
		if r < 0.80 then return E(if r > 0.70 then KOLO[2] else KOLO[1]), 0.12 end
		return if zab then E(KOLO[2]) else nil, 0.12
	end)
end

-- Odłamek szkła: brzeg z jasnych kostek, środek pusty, w środku kilka błysków (XY, promień 1).
local ODLAMKI = {
	{ { -0.95, -0.55 }, { 0.75, -0.90 }, { 0.35, 0.95 } },
	{ { -0.60, -0.95 }, { 0.95, -0.25 }, { 0.20, 0.55 }, { -0.70, 0.90 } },
	{ { -0.90, -0.20 }, { 0.10, -0.95 }, { 0.90, 0.80 } },
}
function S.szklo(nr)
	local P = ODLAMKI[nr]
	return L.plaskorzezba(11, 1, function(x, y)
		local d, kto = 9, 1
		for i, a in P do
			local b = P[i % #P + 1]
			local ex, ey = b[1] - a[1], b[2] - a[2]
			local q = (ex * (y - a[2]) - ey * (x - a[1])) / sqrt(ex * ex + ey * ey)
			if q < d then d, kto = q, i end
		end
		if d < 0 then return nil end
		if d < 0.21 then return E(T[if kto == 1 then 7 elseif kto == 2 then 6 else 5]), 0.08 end
		return if math.floor((x - y) * 5.5 + 0.5) == 1 and d > 0.30 then E(T[5]) else nil, 0.04
	end)
end

-- Liść z pikseli: leży w XZ, długość 1; barwę daje część.
function S.lisc()
	local W = { "...#...", "..##...", ".####..", ".#####.", "..####.", "...##..", "....#.." }
	return L.plaskorzezba(7, 0.5, function(x, y)
		local j = 7 - math.floor((y + 0.5) * 7)
		local i = math.floor((x + 0.5) * 7) + 1
		if W[j]:sub(i, i) ~= "#" then return nil end
		return Color3.new(1, 1, 1), 0.07
	end, { lezy = true })
end
return S
