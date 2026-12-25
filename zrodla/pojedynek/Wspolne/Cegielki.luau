--!native
--!optimize 2
-- CEGIEŁKI: spoiny i piksele na modelach z małych kostek (zwierzaki, buty, bramki, kapsuła, rzeczy w skillach). Barwę daje wierzchołek,
-- a jeden mały obrazek (rysuje go narzedzia/mix/cegielki.py) powtarza się po całym modelu, więc duża ściana to dalej dwa trójkąty.
--   Cegielki.uv(p, n, krok)      p: punkt w układzie modelu, n: normalna ścianki, krok: bok kostki w studach
--   Cegielki.siatka(v, n, c, t, uv, opcje)   → MeshPart; v punkty, n normalne, c barwy, t trójki numerów; opcje: { bez = true (bez obrazka), neon, przezr, zywa, ciasna = true (rozmiar części to sama bryła, która musi mieć środek w zerze) }
--   Cegielki.trojkaty(d)         rozwija zapis siatki z modele/woksele.py
--   Cegielki.barwa(m, kolor)     barwi całą część w trakcie gry (zwykłe m.Color na części z obrazkiem nic nie zmienia)
local L = require(script.Parent:WaitForChild("Klocki"))
local V2, abs, max = Vector2.new, math.abs, math.max
local ATR, BIEL = Enum.MeshAttribute, Color3.new(1, 1, 1)
local C = {
	OBRAZ = "rbxassetid://93033479095893", -- numer z assets/manifest.json
	POLE = 16, -- tyle kostek ma bok obrazka
	GLADKO = V2(8 / 64, 4 / 64), -- środek cegiełki: UV dla ścianek bez spoin (papier, para, piana)
}
-- Światło na cegiełce ma być z lewej u góry patrzącego, dlatego na każdej ścianie u rośnie w jego prawo, a v w dół.
function C.uv(p, n, krok)
	local k = 1 / (C.POLE * krok)
	local x, y, z = abs(n.X), abs(n.Y), abs(n.Z)
	if y >= x and y >= z then return V2(p.X * k, p.Z * k) end
	if x >= z then return V2((if n.X > 0 then -p.Z else p.Z) * k, -p.Y * k) end
	return V2((if n.Z > 0 then p.X else -p.X) * k, -p.Y * k)
end
local function przepisz(lista, id)
	local w = table.create(#lista)
	for i, x in lista do w[i] = { id[x[1]], id[x[2]], id[x[3]] } end
	return w
end
-- Zapis modeli z modele/woksele.py: v = cztery rogi na ściankę, q = numer barwy każdej ścianki → lista { róg, róg, róg, barwa, … }
function C.trojkaty(d)
	local t = table.create(8 * #d.q)
	for i, c in d.q do
		local n, k = 4 * i, 8 * i
		t[k - 7], t[k - 6], t[k - 5], t[k - 4], t[k - 3], t[k - 2], t[k - 1], t[k] = n - 3, n - 2, n - 1, c, n - 3, n - 1, n, c
	end
	return t
end
function C.siatka(v, n, c, t, uv, o)
	o = o or {}
	local em = L.siatka()
	local r = 0
	for _, p in v do r = max(r, abs(p.X), abs(p.Y), abs(p.Z)) end
	if not o.ciasna then L.naroza(em, r + 0.01) end
	local vi = em:BatchAdd(ATR.Vertex, v)
	local fi = em:BatchAdd(ATR.Face, przepisz(t, vi))
	em:BatchSetFaceAttributes(fi, przepisz(t, em:BatchAdd(ATR.Normal, n)))
	em:BatchSetFaceAttributes(fi, przepisz(t, em:BatchAdd(ATR.Color, c, table.create(#c, 1))))
	if uv then em:BatchSetFaceAttributes(fi, przepisz(t, em:BatchAdd(ATR.UV, uv))) end
	local m = L.czesc(em, if o.neon then Enum.Material.Neon elseif uv and not o.bez then Enum.Material.Plaster else Enum.Material.SmoothPlastic, o.przezr or 0, o.zywa)
	if uv and not o.bez and not o.neon then m.TextureID = C.OBRAZ end
	return m
end
-- Barwa całej części. Na części z obrazkiem Roblox nie słucha Part.Color, więc poza bielą obrazek znika razem ze spoinami.
function C.barwa(m, kolor) m.TextureID, m.Color = if kolor == BIEL then C.OBRAZ else "", kolor end
return C
