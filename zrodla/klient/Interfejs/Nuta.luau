-- Nuta: przycisk muzyki w tle (Muzyka.luau). Stoi w prawym górnym rogu na wysokości ikon Robloxa: to jedyne miejsce, które na każdym ekranie jest puste i na placu, i na boisku.
-- Rysunek jest z ramek, bez obrazka do wgrania. Piksel ma zawsze całą liczbę punktów ekranu, więc kratka jest równa także na telefonie.
--   n = Nuta.nowa(rodzic);  n:stan(gra);  n:uloz(jednostek na punkt ekranu, wysokość paska Robloxa w punktach);  n:sterowanie(dotyk, pad);  n.o (kontener z polem na palec)
local B = require(script.Parent:WaitForChild("Baza"))
local U2, UO, US, V2, RGB = UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new, Color3.fromRGB
local N = {}
N.__index = N
local BOK = 14 -- rysunek 14 × 14 pikseli: O obrys, # światło, + cień
local RYSUNEK = {
	"....OOOOOOOOOO",
	"....O########O",
	"....O########O",
	"....O#OOOOOO#O",
	"....O#O....O#O",
	"....O#O....O#O",
	"....O#O....O#O",
	"..OOO#O..OOO#O",
	".O####O.O####O",
	"O#####OO#####O",
	"O#####OO#####O",
	"O+###+OO+###+O",
	".O+++O..O+++O.",
	"..OOO....OOO..",
}
local GRA = { O = B.ATRAMENT, ["#"] = B.BIEL, ["+"] = B.LILA }
local CISZA = { O = B.ATRAMENT, ["#"] = RGB(178, 172, 204), ["+"] = RGB(134, 126, 168), X = RGB(255, 84, 80) }
local PALEC = 46 -- pole na palec w punktach ekranu, także na najmniejszym telefonie

local function pasek(x, y) return math.abs(x - y) <= 1 and x > 0 and y > 0 and x < BOK - 1 and y < BOK - 1 end -- czerwony pasek od rogu do rogu
local function znak(x, y, gra) -- co stoi w tym pikselu
	if not gra then
		if pasek(x, y) then return "X" end
		if pasek(x - 1, y) or pasek(x + 1, y) or pasek(x, y - 1) or pasek(x, y + 1) then return "O" end
	end
	return RYSUNEK[y + 1]:sub(x + 1, x + 1)
end
local function maluj(rodzic, gra) -- sąsiednie piksele tej samej barwy to jedna ramka
	local dom, bylo, barwy = B.ramka(rodzic, { Name = if gra then "Gra" else "Cisza", Size = US(1, 1), Visible = false }), {}, if gra then GRA else CISZA
	local function wolny(x, y, z) return x < BOK and y < BOK and not bylo[y * BOK + x] and znak(x, y, gra) == z end
	for y = 0, BOK - 1 do
		for x = 0, BOK - 1 do
			local z = znak(x, y, gra)
			if not barwy[z] or bylo[y * BOK + x] then continue end
			local w, h = 1, 1
			while wolny(x + w, y, z) do w += 1 end
			local function caly(v) for i = x, x + w - 1 do if not wolny(i, v, z) then return false end end return true end
			while caly(y + h) do h += 1 end
			for v = y, y + h - 1 do for i = x, x + w - 1 do bylo[v * BOK + i] = true end end
			B.ramka(dom, { Name = "P", Position = US(x / BOK, y / BOK), Size = US(w / BOK, h / BOK), BackgroundTransparency = 0, BackgroundColor3 = barwy[z] })
		end
	end
	return dom
end

function N.nowa(rodzic)
	local o = B.ramka(rodzic, { Name = "Nuta", AnchorPoint = V2(0.5, 0.5), Size = UO(42, 42), Position = U2(1, -40, 0, -29) })
	B.nowy("ImageLabel", { Name = "Cien", BackgroundTransparency = 1, Visible = false }, o) -- przyciemnia przyciski z obrazka; tu tylko po to, żeby pole na palec działało jak wszędzie (nuta schodzi o piksel)
	local s = setmetatable({ o = o, tak = maluj(o, true), nie = maluj(o, false) }, N)
	s.tak.Visible = true -- zanim przyjdzie stan gracza
	s.palec = B.palec(o)
	s.k, s.kT = B.klawisz(o, "M", { Name = "Klawisz", Position = U2(0, -20, 0.5, 0), ZIndex = 2 })
	s.kS = B.ramka(s.k, { Name = "Strzalka", Size = US(1, 1), Visible = false, ZIndex = 3 }) -- na padzie strzałka w prawo
	for i, w in { 14, 10, 6, 2 } do B.ramka(s.kS, { Position = UO(9 + 2 * i, 11 - w / 2), Size = UO(2, w), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT }) end
	return s
end
function N:stan(gra)
	if self.gra == gra then return end
	if self.gra ~= nil then B.podskok(self.o, 0.6) end
	self.gra = gra
	self.tak.Visible, self.nie.Visible = gra, not gra
end
function N:uloz(naPx, pasek)
	local px = if naPx > 1.15 then 2 else 3 -- telefon: 28 punktów, reszta 42, prawie tyle co ikony Robloxa
	local pol = px * BOK / 2
	local wPrawo = math.max(pol + 10, PALEC / 2 + 1)
	self.o.Size = UO(2 * pol * naPx, 2 * pol * naPx)
	self.o.Position = U2(1, -wPrawo * naPx, 0, (math.max(math.floor(pasek / 2), pol + 4) - pasek) * naPx)
	self.palec.Size = UO(math.max(PALEC, 2 * pol + 8) * naPx, math.max(PALEC, 2 * pol + 8) * naPx)
end
function N:sterowanie(dotyk, pad)
	self.k.Visible, self.kT.Visible, self.kS.Visible = not dotyk, not pad, pad == true
end
return N
