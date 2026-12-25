--!native
--!optimize 2
-- Barwy i nieruchome siatki strzału Sonic Fracture: piłka i tafle pękającego szkła. Reszta to kostki z Mix.luau.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local los, E = L.los, L.E
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, min, max, floor = math.sin, math.cos, math.min, math.max, math.floor
local S = {}
-- tony kostek: 1 biel, 2–4 fiolet (jasny, średni, ciemny), 5–7 błękit (jasny, średni, ciemny), 8 róż
S.TONY = { RGB(255, 252, 255), RGB(226, 188, 255), RGB(174, 104, 255), RGB(108, 56, 222), RGB(184, 244, 255), RGB(84, 214, 255), RGB(44, 124, 255), RGB(255, 124, 226) }

function S.pilka() return Mix.czesc(require(script.Parent.DanePilki), ""):Clone() end -- średnica 1

---------------------------------------------------------------- szyba: trzy pierścienie po sześć tafli, które pasują do siebie co do pola
local PR, ILE, KR = { 0.6, 2.2, 4.7, 8.4 }, 6, 0.36 -- promienie węzłów, tafli w pierścieniu, bok pola
local function wezel(r, i)
	i %= ILE
	local f = (i + 0.7 * (los(i + 3, r + 60) - 0.5) + r * 0.34) / ILE * 2 * math.pi
	local q = PR[r] * (1 + 0.42 * (los(i, r + 50) - 0.5))
	return { cos(f) * q, sin(f) * q }
end
local function wSrodku(w, x, y)
	local jest, j = false, #w
	for i = 1, #w do
		local a, b = w[i], w[j]
		if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then jest = not jest end
		j = i
	end
	return jest
end
-- → lista { m, sr = środek tafli w szybie, r = pierścień 1–3 }; tafla leży w XY
function S.szyba()
	local w = {}
	for r = 1, 3 do
		for i = 0, ILE - 1 do
			local P = { wezel(r, i), wezel(r, i + 1), wezel(r + 1, i + 1), wezel(r + 1, i) }
			if r == 3 and i % 2 == 0 then P[3] = { (P[3][1] + P[4][1]) / 2, (P[3][2] + P[4][2]) / 2 } end -- ostre zęby na brzegu szyby
			local sx, sy, pol = 0, 0, 0
			for _, p in P do sx, sy = sx + p[1] / 4, sy + p[2] / 4 end
			sx, sy = math.round(sx / KR) * KR, math.round(sy / KR) * KR -- wszystkie tafle mają wspólną kratkę
			for _, p in P do pol = max(pol, math.abs(p[1] - sx), math.abs(p[2] - sy)) end
			local n = math.ceil(pol / KR) * 2 + 2
			local nr = (r + i) % 3
			local jasna, srednia = E(S.TONY[if nr == 0 then 5 elseif nr == 1 then 2 else 1]), E(S.TONY[if nr == 0 then 6 elseif nr == 1 then 3 else 5])
			local szklo = E(S.TONY[if nr == 1 then 3 else 7])
			local m = L.plaskorzezba(n, n * KR / 2, function(x, y)
				if not wSrodku(P, x + sx, y + sy) then return nil end
				local function jest(a, b) return wSrodku(P, x + sx + a * KR, y + sy + b * KR) end
				if not (jest(0, 1) and jest(-1, 0)) then return jasna, 0.5 * KR end
				if not (jest(0, -1) and jest(1, 0)) then return srednia, 0.5 * KR end
				if floor((x + y) / KR + 0.5) % 9 < 2 and jest(1, 1) and jest(-1, -1) then return jasna, 0.2 * KR end -- skośny połysk
				return szklo, 0.1 * KR, 0.30
			end)
			table.insert(w, { m = m, sr = V3(sx, sy, 0), r = r })
		end
	end
	return w
end
return S
