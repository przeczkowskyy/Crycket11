--!optimize 2
-- PAS 2, PUSTYNIA Z KLOCKÓW: piaskowiec, terakota i turkus. Z daleka poznaje się ją po schodkowej piramidzie ze złotym czubkiem (z lewej) i czerwonych stoliwach (z prawej).
-- Przy bramce siedzą dwa kamienne koty, nad trybunami wiszą pasiaste płachty, po lewej z piaskowych skał spada woda do oazy, po prawej wydmy, kaktusy i ruiny.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasPustynia")), "rbxassetid://C11AMixPustynia", "rbxassetid://C11AMixPustyniaPapier")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt
local los = C.los

local st = {
	Mi = Mi, ziemia = RGB(249, 220, 152), cien = RGB(120, 62, 52), linie = RGB(255, 254, 248), biel = S.biel, flaga = S.turkus,
	odmiany = { piasek = { "piasek1", "piasek1", "piasek1", "piasek1", "piasek1", "piasek3" }, fale = { "piasek2" } },
	trybuna = { S.terak2, S.pomar },
	futra = { RGB(244, 150, 66), RGB(250, 240, 230), RGB(120, 100, 130), RGB(196, 140, 92), RGB(250, 214, 150), RGB(98, 80, 104) },
	koszulki = { RGB(44, 190, 190), RGB(244, 98, 78), RGB(255, 250, 238), RGB(255, 200, 70), RGB(96, 120, 230) },
	sciezka = { RGB(40, 186, 186), RGB(232, 156, 88) },
	szyld = { y = 12.5, z = -2.75, rama = S.turkus, rama2 = S.jasny, m = 0.225 },
}
function st.pole(x, z) return if los(floor(x / 8), floor(z / 8), 9) > 0.7 then "fale" else "piasek" end
function st.slupek(z, q, i)
	z:pret(S.piaskowiec, V3(0, 0.85, q), V3(1.1, 1.75, 1.1)):pret(S.jasny, V3(0, 1.85, q), V3(1.4, 0.3, 1.4)):pret(if i % 2 == 1 then S.turkus else S.zloto, V3(0, 2.25, q), V3(0.7, 0.5, 0.7))
end
function st.przeslo(z, q, dl) z:pret(S.turkus, V3(0, 1.4, q), V3(0.5, 0.5, dl - 1.1)):pret(S.pomar, V3(0, 0.6, q), V3(0.7, 0.75, dl - 1.1)) end

local LAPA = { { -0.95, 2.9, 1.3, 1.5 }, { 0.95, 2.9, 1.3, 1.5 }, { -2.7, 1.6, 1.3, 1.5 }, { 2.7, 1.6, 1.3, 1.5 }, { 0, 0.9, 2.2, 0.8 }, { 0, -0.2, 3.8, 1.5 } } -- x, y, szerokość, wysokość
local function lapa(z, cf, m, kol) -- mozaika łapki na ścianie patrzącej w −Z; m: wielkość
	for _, q in LAPA do z:pret(kol or S.turkus, cf * V3(q[1] * m, q[2] * m, 0), V3(q[3] * m, q[4] * m, 0.24), cf.Rotation) end
end

---------------------------------------------------------------- ściana, obelisk, łuk wejściowy
function st.mur(z, i) -- mur z piaskowca z turkusowym pasem; co drugi z mozaiką łapki
	z:bryla(function(x, y)
		if y < 3 then return S.terak2 end
		if y < 9 then return S.piaskowiec end
		if y < 10 then return S.turkus end
		return if y < 11 or floor(x + 5) % 3 ~= 2 then S.jasny else nil
	end, -5, 4, 0, 12, 0, 2, { wzdluz = "x", gladki = function(k) return k ~= S.jasny end })
	if i == 1 then lapa(z, CF(-1, 4, -0.1), 0.85) end
end
function st.wieza(z) -- obelisk ze złotym czubkiem
	z:bryla(function(x, y, w)
		local r = max(abs(x), abs(w))
		if y < 3 then return S.terak2 end
		if r > 1 then return if y < 4 then S.jasny else nil end
		return if y == 12.5 or y == 24.5 then S.turkus else S.piaskowiec
	end, -2, 2, 0, 27, -2, 2)
	z:pret(S.zloto, V3(0, 20.8, 0), V3(3, 1.1, 3)):pret(S.zloto, V3(0, 21.9, 0), V3(1.8, 1.2, 1.8))
	for e = 0, 3 do lapa(z, KAT(0, e * pi / 2, 0) * CF(0, 6.2, -2.1), 0.5) end
end
local function sfinks(z, x, y) -- leżący kotek na łuku, przodem w −Z: szer. 3.4, wys. 4.4
	local function p(kol, a, b, c, sx, sy, sz) z:pret(kol, V3(x + a, y + b, c), V3(sx, sy, sz)) end
	p(S.piaskowiec, 0, 0.95, 0.5, 3, 1.9, 2.9)
	p(S.jasny, 0, 2.55, -0.6, 3.4, 2.3, 2.4)
	p(S.turkus, 0, 1.25, -0.9, 2.4, 0.5, 1.6)
	for _, s in { -1, 1 } do
		p(S.piaskowiec, s * 0.95, 0.35, -1.5, 0.9, 0.7, 1.4)
		p(S.jasny, s * 1.2, 4, -0.4, 0.9, 0.7, 0.9)
		p(S.grafit, s * 0.85, 2.65, -1.82, 0.5, 0.8, 0.1)
	end
	p(S.koral, 0, 2.15, -1.82, 0.5, 0.3, 0.12)
end
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		z:pret(S.pomar, V3(x, 1.12, 0), V3(4.8, 2.25, 4.8))
		for i = 0, 2 do -- noga z trzech rzędów, spoina raz z lewej, raz z prawej
			local a = if i % 2 == 0 then 1.4 else 2.6
			z:pret(S.piaskowiec, V3(x - 2 + a / 2, 3.37 + 2.25 * i, 0), V3(a, 2.25, 4)):pret(S.piaskowiec, V3(x + a / 2, 3.37 + 2.25 * i, 0), V3(4 - a, 2.25, 4))
		end
		z:pret(S.pomar, V3(x, 9.4, 0), V3(4.6, 0.8, 4.6))
		for _, e in { 0, pi } do lapa(z, KAT(0, e, 0) * CF(x, 4.6, -2.1), 0.62) end
		z:pret(S.turkus, V3(s * 10.05, 12.4, 0), V3(0.3, 1.5, 2.6))
		sfinks(z, s * 6.4, 15)
	end
	z:bryla(function(_, y) return if y < 16 then S.pomar elseif y < 19 then S.piaskowiec else S.jasny end, -5, 5, 13, 20, -1, 1, { wzdluz = "x" })
	z:klocek(S.zloto, -1, 20, -0.5, 2, 2, 1, true):klocek(S.zloto, -0.5, 22, -0.5, 1, 2, 1)
end

---------------------------------------------------------------- piramida, stoliwa, posąg
local function piramida(z) -- 44 × 44, wys. 24.8: z kamery gracza przy piłce mieści się w kadrze razem ze złotym czubkiem; schody z przodu w −Z
	z:bryla(function(x, y, w)
		local n, a, b = floor(y / 3), abs(x), abs(w)
		local r = 11 - n
		if max(a, b) < r then
			if n >= 9 then return S.zloto end
			if n == 0 then return S.pomar end
			return if n % 3 == 0 then S.jasny elseif los(floor(x / 4), n, floor(w / 4)) > 0.86 then S.pomar else S.piaskowiec
		end
		if w < 0 and b < r + 1 and n < 7 then
			if a < 2 then return if y % 3 < 2 then S.jasny else nil end
			if a < 3 then return S.pomar end
		end
		return nil
	end, -11, 11, 0, 33, -12, 11, { gladki = function(k) return k ~= S.zloto end })
	z:pret(S.turkus, V3(0, 17.2, -8.1), V3(4, 3, 0.5)):pret(S.grafit, V3(0, 16.9, -8.3), V3(2, 2.25, 0.4))
end
local BIEL, SZARY = RGB(255, 255, 255), RGB(226, 222, 228)
local function mesa(z, R, H, w0, daleko) -- stoliwo: piętra pasami, R: promień w polach, H: ile klocków w górę; dalekie barwi Part.Color
	local B = math.ceil(R * 1.15)
	local PASY = if daleko then { BIEL, SZARY, BIEL, SZARY, SZARY } else { S.terak, S.terak2, S.terak, S.pomar, S.terak }
	z:bryla(function(x, y, w)
		local n = floor(y / 3)
		local t = n / H
		local r = R * (if t < 0.2 then 1 elseif t < 0.36 then 0.88 elseif t < 0.7 then 0.72 elseif t < 0.86 then 0.5 else 0.56)
		local kat = math.atan2(w, x)
		return if sqrt(x * x + w * w) * (1 + 0.09 * math.sin(kat * 3 + w0) + 0.05 * math.sin(kat * 5 + w0 * 2)) < r then PASY[(n + floor(w0)) % 5 + 1] else nil
	end, -B, B, 0, 3 * H, -B, B, { gladki = true })
end
local function posag(z) -- siedzący kot na cokole, wys. 22, przód w −Z
	z:bryla(function(x, y, w)
		local a = abs(x)
		if y < 3 then return S.terak2 end
		if y < 4 then return S.turkus end
		if y < 15 then
			if y < 12 and a > 1 and a < 2 and w < -2 then return if w > -3 then S.piaskowiec else nil end
			if y < 9 then return if a < 3 and w > -1 and w < 4 then S.piaskowiec else nil end
			return if a < 2 and w > -2 and w < 3 then S.piaskowiec else nil
		end
		if y < 18 then return if a < 2 and w > -2 and w < 2 then S.turkus else nil end
		if y < 27 then return if a < 3 and w > -3 and w < 2 then S.piaskowiec else nil end
		if w < -1 or w > 0 then return nil end
		return if a > (if y < 28 then 1 else 2) and a < 3 then S.piaskowiec else nil
	end, -4, 4, 0, 30, -4, 5, { gladki = function(k) return k ~= S.piaskowiec end })
	for _, s in { -1, 1 } do
		z:pret(S.piaskowiec, V3(s * 3, 3.7, -5), V3(2.4, 1.4, 2.4)) -- łapy
		z:pret(S.grafit, V3(s * 3.2, 17, -6.1), V3(1.6, 2.6, 0.3)):pret(S.biel, V3(s * 3.2 + 0.35, 17.8, -6.25), V3(0.6, 0.7, 0.2))
		z:pret(S.koral, V3(s * 4.9, 15.1, -6.05), V3(1.2, 0.8, 0.2)):pret(S.koral, V3(s * 4.5, 21, -2.1), V3(1.5, 1.2, 0.3))
		z:pret(S.pomar, V3(s * 6.05, 17.6, -2.4), V3(0.3, 0.9, 3)):pret(S.pomar, V3(s * 6.05, 15.8, -3), V3(0.3, 0.9, 2)) -- pręgi
		z:pret(S.grafit, V3(s * 0.6, 14.4, -6.1), V3(1, 0.4, 0.25))
	end
	z:pret(S.koral, V3(0, 15.2, -6.15), V3(1.3, 0.9, 0.35)):pret(S.zloto, V3(0, 19.3, -6.1), V3(1.8, 1.4, 0.4)):pret(S.zloto, V3(0, 11.6, -4.2), V3(2, 2.2, 0.6))
	z:pret(S.pomar, V3(6.9, 3.8, 3), V3(1.6, 1.6, 7)):pret(S.jasny, V3(6.9, 4, -0.9), V3(1.7, 1.7, 1.4)) -- ogon
end

---------------------------------------------------------------- wydmy: trzy kawałki 36 × 28 studów, za trybuną (−X) nisko, przy ścianie (+X) wyżej
local WYDMY = { -- { x, z, promień, ile klocków w górę }, pola; od nawietrznej łagodne, od zawietrznej strome
	{ { 3, 0.5, 6.4, 4 }, { -5, -3, 2.6, 1 } },
	{ { 4.5, -2.8, 5, 4 }, { -2, 3, 4, 2 } },
	{ { 6.5, 1, 4.6, 3 }, { -4.6, 1.5, 2.8, 1 } },
}
local function wysoko(i, x, z)
	local h = if x > 7 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WYDMY[i] do
		local dx, dz = x - q[1], z - q[2]
		h = max(h, floor(q[4] * min(1, 1.35 * (1 - sqrt(dx * dx * (if dx < 0 then 1 else 1.5) + dz * dz) / q[3])) + 0.75))
	end
	return h
end
local function wydma(z, i)
	z:bryla(function(x, y, w)
		local e = floor(y / 3)
		return if e < wysoko(i, x, w) then (if e % 2 == 0 then S.wydma2 else S.wydma) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end

---------------------------------------------------------------- oaza: skały z kaskadą, woda spływa w −Z do sadzawki; 28 studów szerokości, 32 w głąb
local function woda(w) return if w > 4 then 5 elseif w > 2 then 4 elseif w > 0 then 3 elseif w > -2 then 2 else 1 end -- na którym piętrze woda
local function skaly(x, w) -- ile klocków skały
	local a = abs(x) + 0.7 * math.sin(w * 0.9 + (if x > 0 then 2 else 0))
	local h = woda(w) + 1 - max(0, floor((a - 2.6) * 0.8))
	if w < -2 then h = if (x / 5.6) ^ 2 + ((w + 3.6) / 3.6) ^ 2 < 1 then 1 else 0 end
	return h
end
local function oaza(z)
	z:bryla(function(x, y, w)
		local n, a = floor(y / 3), abs(x)
		if w > -2 and a < 2 then return if n < woda(w) then S.woda else nil end
		if w < -2 and (x / 4.4) ^ 2 + ((w + 3.4) / 2.6) ^ 2 < 1 then return if n < 1 and y < 2 then S.woda else nil end
		if n >= skaly(x, w) then return nil end
		if w < -2 then return if y < 2 then S.pomar else S.jasny end
		return if n == skaly(x, w) - 1 then S.wydma elseif n % 2 == 0 then S.pomar else S.piaskowiec
	end, -7, 7, 0, 18, -8, 8, { gladki = true })
	for i, w in { 8, 4, 0, -4 } do -- piana pod każdym progiem
		local y = ({ 9, 6.75, 4.5, 1.5 })[i]
		for e = -1, 1 do z:pret(S.biel, V3(e * 2.5 + 0.3, y + 0.15, w - 0.35), V3(1.7 - 0.4 * abs(e), 0.5, 0.7)) end
	end
	for _, q in { { -4.6, -9.6 }, { 3.4, -8.2 }, { 5.2, -11 } } do z:pret(S.palma2, V3(q[1], 1.6, q[2]), V3(1.7, 0.3, 1.7)) end -- liście na wodzie
	z:pret(S.roz, V3(5.2, 2, -11), V3(0.8, 0.6, 0.8))
end

---------------------------------------------------------------- rośliny, płachty, ceramika, ruiny, wielbłąd
local function palma(z) -- wys. 17, korona 19 studów: cztery długie liście i cztery krótkie, każdy opada schodkami
	-- wymiary 2, 4 i 2.25 to całe pola skóry, czyli najmniej trójkątów
	for i = 0, 5 do z:pret(S.pien, V3(-0.5 + 0.1 * i, 1.12 + 2.25 * i, 0), if i % 2 == 0 then V3(2, 2.25, 2) else V3(1.75, 2.25, 1.75)) end
	z:pret(S.palma2, V3(0, 14.4, 0), V3(4, 2.25, 4)):pret(S.palma2, V3(0, 15.9, 0), V3(2, 0.75, 2))
	for i = 0, 7 do
		local cf, dlugi = KAT(0, i * pi / 4, 0), i % 2 == 0
		for _, q in if dlugi then { { S.palma2, 3.6, 14, 4, 2 }, { S.palma, 6.8, 12.8, 4, 2 }, { S.palma, 8.8, 11, 2, 2 } } else { { S.palma, 3.6, 13.4, 4, 2 }, { S.palma, 6.2, 11.9, 2, 2 } } do
			z:pret(q[1], cf * V3(q[2], q[3], 0), V3(q[4], 2.25, q[5]), cf)
		end
	end
	for _, q in { { -1.3, -1.2 }, { 1.2, -1.3 }, { 0.2, 1.6 } } do z:pret(S.terak2, V3(q[1], 12.8, q[2]), V3(1.4, 1.4, 1.4)) end
end
local function kaktus(z) -- wys. 10.5
	z:pret(S.kaktus, V3(0, 4.5, 0), V3(2.2, 9, 2.2))
	for _, q in { { -1, 3.4, 3.6 }, { 1, 4.8, 2.6 } } do
		z:pret(S.kaktus, V3(q[1] * 1.9, q[2], 0), V3(1.8, 1.4, 1.5)):pret(S.kaktus, V3(q[1] * 3.2, q[2] + q[3] / 2 - 0.7, 0), V3(1.5, q[3], 1.5))
		z:pret(if q[1] < 0 then S.roz else S.zloto, V3(q[1] * 3.2, q[2] + q[3] - 0.35, 0), V3(1.1, 0.7, 1.1))
	end
	z:pret(S.roz, V3(0, 9.35, 0), V3(2.6, 0.7, 1.1)):pret(S.roz, V3(0, 9.35, 0), V3(1.1, 0.7, 2.6)):pret(S.roz, V3(0, 9.9, 0), V3(1.4, 0.6, 1.4)):pret(S.zloto, V3(0, 10.3, 0), V3(0.7, 0.4, 0.7))
end
local function kulka(z) -- mały okrągły kaktus z kwiatem, wys. 2.6
	z:pret(S.kaktus, V3(0, 0.9, 0), V3(2, 1.8, 2)):pret(S.roz, V3(0, 1.95, 0), V3(1.2, 0.4, 1.2)):pret(S.zloto, V3(0, 2.25, 0), V3(0.5, 0.3, 0.5))
end
local function plachta(z, kol) -- pasiasta płachta nad trybuną: 14 studów wzdłuż Z (środek w z = 1), boisko w −X, z przodu 8, z tyłu 11
	z:bryla(function(x, y, w)
		local i, p = floor(x + 3), floor(w) % 2 == 0
		if i == 0 then return if y > (if p then 10 else 11) and y < 13 then (if p then kol else S.biel) else nil end
		return if floor(y) == 11 + i then (if p then kol else S.biel) else nil
	end, -3, 2, 10, 16, -3, 4, { gladki = true })
	for _, q in { -5, 7 } do z:pret(S.pien, V3(-3.4, 4.2, q), V3(0.5, 8.4, 0.5)):pret(S.pien, V3(3.4, 5.6, q), V3(0.5, 11.2, 0.5)) end
	for _, q in { -5, 7 } do z:pret(S.zloto, V3(3.4, 12.2, q), V3(0.9, 0.7, 0.9)) end
end
local function dzban(z, x, w, m, kol, pas) -- amfora: stos ośmiokątów, wys. 5 m
	local y = 0
	for _, q in { { 2.4, 1.15, kol }, { 1, 1.3, pas }, { 1.6, 1.1, kol }, { 1, 0.5, pas }, { 0.7, 0.85, kol } } do
		z:walec(q[3], x / 2 - 0.5, y, w / 2 - 0.5, q[1] * m, q[2] * m, true)
		y += q[1] * m
	end
end
local function kolumna(z, n) -- n: ile bębnów; cała ma głowicę
	z:klocek(S.pomar, -1, 0, -1, 2, 2, 2, true)
	for i = 0, n - 1 do z:walec(if i % 3 == 1 then S.jasny else S.piaskowiec, -0.5, 2 + 3 * i, -0.5, 3, 1.55 - 0.03 * i, true) end
	if n > 4 then z:klocek(S.turkus, -1, 2 + 3 * n, -1, 2, 1, 2, true):klocek(S.jasny, -1.25, 3 + 3 * n, -1.25, 2.5, 2, 2.5, true) end
end
local function wielblad(z) -- wys. 5.2, głowa w −Z
	local function p(kol, x, y, w, sx, sy, sz) z:pret(kol, V3(x, y, w), V3(sx, sy, sz)) end
	p(S.futro, 0, 2.7, 0.4, 2, 1.7, 3.8)
	p(S.futro, 0, 3.95, 0.5, 1.3, 0.9, 1.4)
	p(S.koral, 0, 3.45, 0.5, 2.3, 0.35, 2)
	p(S.turkus, 0, 2.95, 0.5, 2.3, 0.7, 1.2)
	p(S.futro, 0, 3.4, -1.9, 1, 2.2, 1)
	p(S.futro, 0, 4.7, -2.5, 1.4, 1.2, 2.2)
	for _, s in { -1, 1 } do
		p(S.grafit, s * 0.72, 4.9, -2.7, 0.1, 0.45, 0.35)
		p(S.futro, s * 0.5, 5.45, -1.7, 0.4, 0.5, 0.4)
		for _, w in { -1, 1.8 } do p(S.futro, s * 0.6, 0.95, w, 0.7, 1.9, 0.7) end
	end
end
local function pochodnia(z) -- wys. 4.6, płomień osobno
	z:pret(S.terak2, V3(0, 0.4, 0), V3(2.4, 0.8, 2.4)):pret(S.piaskowiec, V3(0, 1.9, 0), V3(1.4, 2.2, 1.4)):pret(S.turkus, V3(0, 3.15, 0), V3(1.8, 0.4, 1.8)):pret(S.zloto, V3(0, 3.8, 0), V3(2.4, 0.9, 2.4))
end
local function plomien(z)
	z:pret(S.koral, V3(0, 0.45, 0), V3(1.8, 0.9, 1.8)):pret(S.zloto, V3(0.1, 1.25, 0), V3(1.3, 0.8, 1.3)):pret(S.jasny, V3(-0.1, 1.95, 0.1), V3(0.7, 0.7, 0.7))
end
local function slonce(z) -- tarcza ze schodków, promień 1 (studa), widziana z +Z i −Z
	z.w = "neon"
	for i = -6, 6 do
		local a = floor(sqrt(6.5 * 6.5 - i * i) + 0.5) / 6.5
		z:pret(RGB(235, 235, 235), V3(0, i / 6.5, 0), V3(2 * a, 1 / 6.5, 0.05))
	end
	z.w = ""
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	b("piramida", piramida, { cien = { 0.86, 1, 8 }, rozrzut = 0.08 })
	b("mesa1", function(z) mesa(z, 8.4, 11, 0) end, { cien = { 0.8, 1, 14 }, rozrzut = 0.05 })
	b("mesa2", function(z) mesa(z, 5, 8, 2) end, { cien = { 0.8, 1, 10 }, rozrzut = 0.05 })
	b("mesa_d", function(z) mesa(z, 6, 9, 0, true) end, { cien = { 0.86, 1, 14 }, rozrzut = 0.05 })
	b("posag", posag, { cien = { 0.8, 1, 8 }, rozrzut = 0.05 })
	for i = 1, 3 do b("wydma" .. i, function(z) wydma(z, i) end, { cien = { 0.92, 1, 7 }, rozrzut = 0.03 }) end
	b("oaza", oaza, { cien = { 0.88, 1, 7 }, rozrzut = 0.05 })
	b("palma", palma, { cien = { 0.72, 1, 14 }, rozrzut = 0.04 })
	b("kaktus", kaktus, { cien = { 0.8, 1, 5 } })
	b("kulka", kulka, { cien = { 0.8, 1, 1.5 } })
	b("plachta1", function(z) plachta(z, S.turkus) end, { cien = { 0.8, 1, 9 }, rozrzut = 0.03, dno = true })
	b("plachta2", function(z) plachta(z, S.koral) end, { cien = { 0.8, 1, 9 }, rozrzut = 0.03, dno = true })
	b("dzbany", function(z)
		dzban(z, -1.2, 0.4, 1, S.terak2, S.turkus)
		dzban(z, 1.6, -0.4, 0.75, S.jasny, S.koral)
		dzban(z, 0.4, -2, 0.55, S.turkus, S.zloto)
	end, { cien = { 0.8, 1, 2 } })
	b("kolumna1", function(z) kolumna(z, 5) end, { cien = { 0.8, 1, 5 } })
	b("kolumna2", function(z) kolumna(z, 3) end, { cien = { 0.8, 1, 5 } })
	b("wielblad", wielblad, { cien = { 0.8, 1, 3 }, rozrzut = 0 })
	b("skala", function(z)
		z:bryla(function(x, y, w) return if y < 3 then (if abs(x) < 2 or w > 0 then S.terak else nil) elseif x < 1 and x > -2 and w > -1 then S.terak2 else nil end, -3, 3, 0, 5, -2, 2, { gladki = true })
	end, { cien = { 0.8, 1, 3 } })
	b("pochodnia", pochodnia, { cien = { 0.8, 1, 3 } })
	b("plomien", plomien, c.PLASKO)
	b("trawka", function(z) z:krzyz("kepa1", 0, 0, 0, 0, 0.6) end, c.PLASKO)
	b("slonce", slonce, { cien = { 1, 1, 1 }, dno = true, barwy = { neon = { RGB(255, 232, 160), Enum.Material.Neon } } })
end
local PALMA, KAKTUS = { 1.4, 9, 9, 18 }, { 1.4, 2.5, 4, 10 } -- zasłony
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function bryla(cz, x, z, r, h) Swiat.zaslona(cz, { { V3(x - r, 0, z - r + zl), V3(x + r, h, z + r + zl) } }) end

	-- znaki pasa przy dalekich rogach murawy: piramida z lewej, stoliwa z prawej
	local PX, PZ = -64, -34
	local pir = {}
	for i = 0, 4 do -- zasłona schodkami, jak piramida
		local r = 22 - 4 * i
		pir[i + 1] = { V3(PX - r, 4.5 * i, PZ - r + zl), V3(PX + r, 4.5 * i + 4.5, PZ + r + zl) }
	end
	Swiat.zaslona(k.daj("piramida", CF(PX, 0, PZ) * KAT(0, pi, 0)).cz, pir)
	c.cien(PX, PZ, 20, 20, 5, 0.36)
	for _, q in { { "mesa1", 62, -35, 1, 0.6, 16 }, { "mesa2", 49.5, -20, 0.8, 2, 9 } } do
		bryla(daj(q[1], q[2], q[3], { sk = q[4], kat = q[5] }).cz, q[2], q[3], 0.7 * q[6], 22 * q[4])
		c.cien(q[2], q[3], 0.6 * q[6], 0.6 * q[6], 6, 0.4)
	end

	for _, x in { -1, 1 } do
		daj("posag", x * 35, -41, { sk = 0.66, kat = pi + x * 0.42, wys = { 7, 10, 5, 22 } })
		c.cien(x * 35, -41, 4.4, 4.8, 3, 0.42)
		daj("pochodnia", x * 30, -32.6, { cien = 2 })
		local pl = CF(x * 30, 4.2, -32.6)
		c.rusza(k.daj("plomien", pl), function(t) return pl * KAT(0.09 * math.sin(t * 7 + x), t * 1.6, 0.09 * math.sin(t * 9.3 + x * 2)) end)
		for i = 0, 1 do -- płachty nad dalszą częścią trybuny (bliższa zasłaniałaby piramidę), raz turkusowe, raz koralowe
			local z = -12 + 24 * i
			local cz = k.daj("plachta" .. (i + (if x > 0 then 1 else 0)) % 2 + 1, CF(x * 36, 0, z) * KAT(0, if x < 0 then pi else 0, 0) * CF(0, 0, -1)).cz
			Swiat.zaslona(cz, { { V3(x * 36 - 5, 7, z - 8 + zl), V3(x * 36 + 5, 12.5, z + 8 + zl) } })
			c.cien(x * 38.5, z, 2, 6, 3, 0.2)
		end
		-- przy wejściu i przy bramce
		daj("dzbany", x * 32.4, 63.4, { sk = 1.15, kat = pi + x * 0.5, cien = 3 })
		daj("kaktus", x * 38, 66.6, { sk = 0.95, kat = x * 0.3, cien = 3, wys = KAKTUS })
		daj("skala", x * 34, 52.4, { sk = 0.7, kat = x, cien = 3 })
		daj("dzbany", x * 31, -46.6, { sk = 0.8, kat = pi, cien = 3, male = true })
		for i = 0, 9 do -- między płotem a trybuną
			local z = -25 + i * 8 + 2 * los(i, x, 3)
			daj(if i % 3 == 0 then "kulka" else "trawka", x * 28.95, z, { sk = if i % 3 == 0 then 0.55 else 1 + 0.4 * los(i, x, 4), kat = i, male = true })
		end
		for i, q in { { 30.8, 56 }, { 44, 50 }, { 36.4, -30 } } do daj("kulka", x * q[1], q[2], { sk = 0.9 + 0.3 * los(i, x, 5), kat = i, cien = 1.8, male = true }) end
	end

	-- po lewej oaza, po prawej wydmy; przy wejściu wydmy po obu stronach
	k.daj("oaza", CF(-56, 0, 12) * KAT(0, -pi / 2, 0))
	c.cien(-60, 12, 11, 12, 5, 0.26)
	for i, q in { { -45, 25.6, 0, 0.86 }, { -62, 24, 4.5, 0.8 }, { -53, 39, 0, 0.74 }, { -43, -50, 0, 0.8 }, { 43, -50, 0, 0.8 } } do daj("palma", q[1], q[2], { y = q[3], sk = q[4], kat = i * 0.7, cien = if q[3] == 0 then 5 else nil, wys = PALMA }) end
	daj("wielblad", -43.4, 33, { sk = 1.2, kat = 2.2, cien = 3 })
	local DUNY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 3, 56 } } -- strona, który kawałek, środek z
	local function na(q, x, z) return q[1] * (55 + 2 * x), q[3] + q[1] * 2 * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in DUNY do
		k.daj("wydma" .. q[2], CF(q[1] * 55, 0, q[3]) * KAT(0, if q[1] < 0 then pi else 0, 0))
		c.cien(q[1] * 58, q[3], 9, 10, 5, 0.22)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 3, 0.5, "kaktus", 1 }, { 1, 7.5, 5, "kolumna1", 0.9 }, { 2, 4.5, -3, "palma", 0.8 }, { 2, -2, 3, "kaktus", 0.8 }, { 2, -1.5, -4, "kolumna2", 0.8 }, { 2, 2.4, 4.6, "kolumna1", 0.8 },
		{ 3, 6.5, 1, "kaktus", 1.05 }, { 3, -1, -4, "wielblad", 1.2 }, { 4, 6.5, 1, "palma", 0.85 }, { 4, 0, 4, "kaktus", 0.8 },
	} do
		local x, z, y = na(DUNY[q[1]], q[2], q[3])
		daj(q[4], x, z, { y = y, sk = q[5], kat = i * 0.9, cien = if y == 0 then 3.4 else nil, wys = if q[4] == "palma" then PALMA elseif q[4] == "kaktus" then KAKTUS else nil })
	end

	-- za ścianami: piramidy, stoliwa i wydmy wystają z morza chmur, im dalej, tym jaśniej i bardziej w róż
	for _, q in { { "piramida", -168, -20, 24, 2.3, 0.2, RGB(255, 236, 226) }, { "piramida", 186, -18, 46, 2, 0.3, RGB(255, 228, 226) }, { "mesa_d", -122, -14, 62, 2, 1, RGB(255, 180, 138) }, { "mesa_d", 126, -14, -14, 2.4, 2, RGB(255, 174, 138) }, { "mesa_d", 146, -16, -58, 2.8, 4, RGB(255, 186, 156) } } do
		k.daj(q[1], CF(q[2], q[3], q[4]) * KAT(0, q[6], 0), q[5], { pix1 = q[7] })
	end
	local J1, J2 = RGB(255, 226, 160), RGB(255, 212, 142)
	c.C.pagorki(c, { { -112, -34, 44, 13, J1 }, { 116, 36, 46, 15, J2 }, { -108, 24, 34, 9, J2 }, { -270, 10, 120, 40, RGB(250, 200, 150) }, { 290, -30, 124, 42, RGB(248, 194, 150) } })
	c.C.chmury(c, { { -150, 66, -60, 2.6 }, { 148, 62, -30, 2.8 }, { -90, 74, 90, 2.4 }, { 250, 88, 60, 4 } }, RGB(255, 246, 232))
	local cz = k.daj("slonce", CF(), 40).cz
	for _, p in cz do -- słońce prowadzi Swiat razem z niebem
		p.Transparency = 1
		local i = table.find(k.cz, p)
		table.remove(k.cz, i)
		table.remove(k.cf, i)
	end
	Swiat.slonce(cz)
end
return st
