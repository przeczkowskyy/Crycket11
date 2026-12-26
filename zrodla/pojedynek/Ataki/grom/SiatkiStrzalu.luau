-- Barwy i nieruchome siatki strzału „GALAXY YARN”. Włóczka, gwiazdki i wybuchy to kostki z Mix.luau, a kłębek na piłce to rzeźba z DaneKlebka.luau (modele/klebek.py).
local L = require(script.Parent.Klocki)
local E = L.E
local RGB = Color3.fromRGB
local TAU = 2 * math.pi
local N = {}
-- Tony włóczki: po trzy na rodzinę (jasny, średni, ciemny). Numer rodziny: 0 róż, 1 lila, 2 błękit, 3 szalik (zgaszona nitka), 4 iskry.
N.TONY = {
	RGB(255, 170, 238), RGB(255, 88, 206), RGB(206, 36, 158),
	RGB(224, 180, 255), RGB(180, 104, 255), RGB(116, 52, 214),
	RGB(166, 206, 255), RGB(84, 142, 255), RGB(48, 72, 226),
	RGB(226, 84, 96), RGB(196, 50, 72), RGB(150, 30, 60),
	RGB(255, 246, 255), RGB(255, 206, 246), RGB(255, 150, 232),
}
-- Spiralna galaktyka z pól: płaska, w XZ, promień 1; ramiona na przemian w barwach włóczki, w środku jasne jądro.
function N.galaktyka(nr)
	local ile = if nr == 1 then 4 else 3
	local kr = 2 / 30
	return L.plaskorzezba(30, 1, function(x, y)
		local r, f = math.sqrt(x * x + y * y), math.atan2(-y, x)
		if nr == 1 and r < 0.13 then return E(N.TONY[13]), 0.6 * kr end
		if r > 1 or r < 0.16 then return nil end
		local q = (f / TAU + 0.85 * r ^ 0.8 + nr * 0.13) * ile % ile -- numer ramienia i miejsce w nim
		local w = q % 1
		if w > 0.52 - 0.30 * r then return nil end
		local rodzina = if nr == 1 then ({ 0, 1, 0, 2 })[q // 1 + 1] else ({ 2, 1, 2 })[q // 1 + 1]
		return E(N.TONY[rodzina * 3 + (if w < 0.14 then 1 elseif r > 0.72 then 3 else 2)]), 0.5 * kr
	end, { lezy = true, tyl = 0 })
end
return N
