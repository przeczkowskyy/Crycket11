--!native
--!optimize 2
-- Barwy i nieruchome wzory strzału „INKBORN DRAGON”: plama tuszu i pieczęć. Wszystko z pikseli (L.plaskorzezba), promień 1.
-- Smok, cielsko i piłka z tuszu to rzeźby z modele/smok.py, a krople, kręgi i kolce to kostki z Mix.luau.
local L = require(script.Parent.Klocki)
local DanePieczeci = require(script.Parent.DanePieczeci)
local E, los = L.E, L.los
local RGB = Color3.fromRGB
local sin, cos, pi, max, abs, floor = math.sin, math.cos, math.pi, math.max, math.abs, math.floor
local TAU = 2 * pi
local S = {}
-- Tony roju: 1–3 tusz (fioletowy połysk, średni, czarny), 4–5 cynober i żar, 6–7 złoto, 8 papier.
S.TONY = {
	RGB(94, 74, 176), RGB(62, 53, 94), RGB(27, 25, 33),
	RGB(238, 58, 38), RGB(255, 138, 62),
	RGB(255, 196, 62), RGB(255, 236, 160),
	RGB(250, 232, 206),
}
local T = S.TONY

-- PLAMA TUSZU: nierówny brzeg z wypustkami i kilka oderwanych pól. lezy: kałuża na murawie, inaczej kleks przodem do +Z.
function S.plama(ziarno, lezy)
	local n, ram = 26, {}
	for q = 1, 9 do ram[q] = { (q + 0.8 * (los(q, ziarno) - 0.5)) / 9 * TAU, 0.72 + 0.28 * los(q, ziarno + 1), 0.10 + 0.10 * los(q, ziarno + 2) } end
	return L.plaskorzezba(n, 1, function(x, y)
		local r, f = math.sqrt(x * x + y * y), math.atan2(y, x)
		local brzeg = 0.60 + 0.05 * sin(2 * f + ziarno) + 0.05 * sin(3 * f + 2 * ziarno)
		for _, q in ram do
			if abs((f - q[1] + pi) % TAU - pi) * r < q[3] * (1.15 - 0.5 * r) and r < q[2] then brzeg = max(brzeg, q[2]) end
		end
		if r > brzeg then return nil end
		-- połysk: krótki fioletowy łuk z lewej u góry, dalej jeden ton jaśniejszy brzeg
		local w = f - 2.3
		local c = if r > 0.36 and r < 0.46 and abs(w) < 0.55 then T[1] elseif r > brzeg - 0.10 and y > 0 then T[2] else T[3]
		return E(c), (if lezy then 0.03 else 0.05) + (if r < 0.45 and not lezy then 0.06 else 0)
	end, { lezy = lezy, tyl = if lezy then 0 else nil })
end

-- PIECZĘĆ: papier i wypukła czerwień w jednej płytce.
function S.pieczec()
	local n = #DanePieczeci
	local BARWY = { ["#"] = { E(RGB(206, 40, 34)), 0.10 }, o = { E(RGB(238, 66, 44)), 0.10 }, ["."] = { E(RGB(250, 230, 204)), 0.05 } }
	return L.plaskorzezba(n, 1, function(x, y)
		local w = DanePieczeci[floor((1 - y) * n / 2) + 1]
		local i = floor((x + 1) * n / 2) + 1
		local b = BARWY[w:sub(i, i)]
		return b and b[1], b and b[2] or 0
	end)
end
return S
