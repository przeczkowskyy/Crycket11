--!native
-- NAPISY Z KLOCKÓW: własne pismo z pikseli (wielkie litery, cyfry, kropka, wykrzyknik), wysokie na 8 pól.
--   N.slowo("GOAL!", pismo, { gesto = 2, wypustki = true }) → część i jej szerokość; jednostką jest wysokość litery, środek litery w zerze, przodem do +Z
--   N.szer("25") → szerokość napisu bez obwódki; N.krok("7") → o ile przesunąć się do następnego znaku
-- pismo: barwy ze StylAtaku/StylObrony.pismo (lico góra i dół, obwódka góra i dół, tło).
local L = require(script.Parent.Klocki)
local E = L.E
local floor, min, max = math.floor, math.min, math.max
local N = { ATAK = "ATTACK", OBRONA = "DEFENSE", GOL = "GOAL!", OBRONIONE = "SAVED!" }

-- wiersze znaku od góry, oddzielone odstępem
local ZNAKI = {
	["A"] = ".####. ###### ##..## ##..## ###### ###### ##..## ##..##",
	["B"] = "#####. ###### ##..## #####. #####. ##..## ###### #####.",
	["C"] = ".####. ###### ##..## ##.... ##.... ##..## ###### .####.",
	["D"] = "#####. ###### ##..## ##..## ##..## ##..## ###### #####.",
	["E"] = "###### ###### ##.... #####. #####. ##.... ###### ######",
	["F"] = "###### ###### ##.... #####. #####. ##.... ##.... ##....",
	["G"] = ".####. ###### ##.... ##.### ##.### ##..## ###### .####.",
	["H"] = "##..## ##..## ##..## ###### ###### ##..## ##..## ##..##",
	["I"] = "## ## ## ## ## ## ## ##",
	["J"] = "....## ....## ....## ....## ....## ##..## ###### .####.",
	["K"] = "##..## ##.### #####. ####.. ####.. #####. ##.### ##..##",
	["L"] = "##.... ##.... ##.... ##.... ##.... ##.... ###### ######",
	["M"] = "##....## ###..### ######## ######## ##.##.## ##....## ##....## ##....##",
	["N"] = "##...## ###..## ####.## ####### ##.#### ##..### ##...## ##...##",
	["O"] = ".####. ###### ##..## ##..## ##..## ##..## ###### .####.",
	["P"] = "#####. ###### ##..## ##..## ###### #####. ##.... ##....",
	["Q"] = ".####. ###### ##..## ##..## ##..## ##.### ###### .##.##",
	["R"] = "#####. ###### ##..## ##..## #####. ####.. ##.##. ##..##",
	["S"] = ".##### ###### ##.... #####. .##### ....## ###### #####.",
	["T"] = "###### ###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##..",
	["U"] = "##..## ##..## ##..## ##..## ##..## ##..## ###### .####.",
	["V"] = "##..## ##..## ##..## ##..## ##..## ###### .####. ..##..",
	["W"] = "##....## ##....## ##....## ##.##.## ######## ######## ###..### ##....##",
	["X"] = "##..## ##..## .####. ..##.. ..##.. .####. ##..## ##..##",
	["Y"] = "##..## ##..## ##..## ###### .####. ..##.. ..##.. ..##..",
	["Z"] = "###### ###### ...##. ..##.. .##... ##.... ###### ######",
	["0"] = ".####. ###### ##..## ##..## ##..## ##..## ###### .####.",
	["1"] = "..##.. .###.. ####.. ..##.. ..##.. ..##.. ###### ######",
	["2"] = ".####. ###### ##..## ...### ..###. .###.. ###### ######",
	["3"] = "#####. ###### ....## ..###. ..###. ....## ###### #####.",
	["4"] = "...### ..#### .##.## ##..## ###### ###### ....## ....##",
	["5"] = "###### ###### ##.... #####. ....## ##..## ###### .####.",
	["6"] = ".####. ###### ##.... #####. ###### ##..## ###### .####.",
	["7"] = "###### ###### ....## ...##. ..##.. ..##.. ..##.. ..##..",
	["8"] = ".####. ###### ##..## .####. .####. ##..## ###### .####.",
	["9"] = ".####. ###### ##..## ###### .##### ....## ###### .####.",
	["."] = ".. .. .. .. .. .. ## ##",
	["!"] = "## ## ## ## ## .. ## ##",
	["'"] = "## ## #. .. .. .. .. ..",
}
local wiersze = {}
for z, w in ZNAKI do wiersze[z] = w:split(" ") end
N.ZNAKI = wiersze

function N.krok(z) return (#wiersze[z][1] + 1) / 8 end
function N.szer(txt)
	local w = -1 / 8
	for i = 1, #txt do w += N.krok(txt:sub(i, i)) end
	return w
end

-- o.gesto: pikseli na pole (1 mały napis, 2 duży: brzegi klocka są wtedy cieńsze niż pole); o.wypustki: wypustki na wierzchu liter
function N.slowo(txt, pismo, o)
	local g = o and o.gesto or 1
	local pole, szer = {}, 0 -- pole[x][y] (od zera, y od dołu): jest klocek
	for i = 1, #txt do
		local w = wiersze[txt:sub(i, i)]
		for x = 1, #w[1] do
			pole[szer] = {}
			for y = 1, 8 do pole[szer][8 - y] = w[y]:sub(x, x) == "#" end
			szer += 1
		end
		szer += 1
	end
	szer -= 1
	local function klocek(x, y) return pole[x] ~= nil and pole[x][y] == true end
	local function jest(px, py) -- w pikselach
		local x, y = floor(px / g), floor(py / g)
		if klocek(x, y) then return true end
		if not (o and o.wypustki) or py % g ~= 0 then return false end
		x -= x % 2 -- wypustka: dwa środkowe piksele na dwóch sąsiednich polach
		return px - x * g > 0 and px - x * g < 2 * g - 1 and klocek(x, y - 1) and klocek(x + 1, y - 1)
	end
	local OB = if g == 1 then 1 else g -- obwódka; pod literą o piksel grubsza (cień)
	local lico, dol, ciemny = pismo[1], pismo[2], pismo[2]:Lerp(pismo[4], 0.45)
	local jasny = lico:Lerp(Color3.new(1, 1, 1), 0.6)
	lico = lico:Lerp(pismo[2], 0.25)
	local nx, ny, kr = (szer + 4) * g, 14 * g, 1 / (8 * g) -- zapas pól dookoła
	local m = L.plaskorzezba(nx, nx * kr / 2, function(x, y)
		local px, py = floor(x / kr + szer * g / 2 + 0.01), floor(y / kr + 4 * g + 0.01)
		if jest(px, py) then
			if not jest(px, py + 1) or py >= 8 * g then return E(jasny), 0 end
			if not jest(px, py - 1) then return E(ciemny), 0 end
			return E(if py >= 4 * g then lico else dol), 0
		end
		for a = -OB, OB do for b = -OB, OB + 1 do if jest(px + a, py + b) then return E(pismo[5]), 0 end end end
		return nil
	end, { ny = ny, tyl = false, polowa = max(nx, ny) * kr / 2 })
	return m, szer / 8
end

return N
