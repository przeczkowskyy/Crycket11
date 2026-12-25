--!native
-- „Lucky Fortress”: miejsca palców na złotej łapie i złoty krąg na posadzce. Rzeźby (posąg, łapa, monety, mury) robi modele/twierdza.py.
local L = require(script.Parent.Klocki)
local RGB = Color3.fromRGB
local Z = {}
Z.PALCE = { { -0.831, 1.19 }, { -0.306, 1.575 }, { 0.306, 1.575 }, { 0.831, 1.19 } } -- środki palców w układzie łapy (jednostka: LS w Obrona.luau)
function Z.krag() -- promień 1; między rzadszymi polami w środku widać trawę
	local A, B, C = L.E(RGB(255, 232, 120)), L.E(RGB(250, 184, 44)), L.E(RGB(255, 210, 74))
	return L.plaskorzezba(29, 1.02, function(x, y)
		local q, f = math.sqrt(x * x + y * y), math.atan2(y, x)
		if q > 0.90 and q < 1 then return if math.floor(f * 5) % 2 == 0 then A else B, 0.05 end
		if q > 0.76 and q < 0.83 and math.floor((f + math.pi) * 24 / math.pi) % 6 < 3 then return C, 0.025 end
		return nil
	end, { lezy = true, tyl = 0 })
end
return Z
