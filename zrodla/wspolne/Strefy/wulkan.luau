--!optimize 2
-- PAS 5, KUŹNIA POD WULKANEM: bazalt, ciepła cegła i żelazo, a w szczelinach lawa. Z daleka poznaje się go po wulkanie z lawą na stokach (z lewej) i wielkiej kuźni z młotem (z prawej).
-- Wejście to dwie bramy z lwimi głowami, po nogach płynie lawa. Za płotem boiska biegnie wąskie koryto lawy, przy narożnikach bramki stoją wieże z rozżarzonymi oknami.
-- LAWA ŚWIECI: jej ścianki rysują się z normalną do góry i pełną barwą (lawa(), stok()), więc są tak samo jasne z każdej strony. Rudego kotka i piłkę zasłaniać może tylko murawa: jest popielato-fioletowa.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasWulkan")), "rbxassetid://87763201962224", "rbxassetid://88266204785801", "rbxassetid://76235319725975")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local PELNA = Color3.new(1, 1, 1)

---------------------------------------------------------------- małe klocki po 10 trójkątów i świecąca lawa
local function kostka(z, skora, p, r, obr, j) -- klocek bez spodu z całych pól skóry; p: środek (studa) albo CFrame, obr: obrót
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	local cf = (if typeof(p) == "CFrame" then p else CF(p)) * (obr or CFrame.identity)
	local w, h, g = r.X, r.Y, r.Z
	for i = 0, 3 do
		local s, d = if i % 2 == 0 then w else g, if i % 2 == 0 then g else w
		z:obszar(n, cf * KAT(0, i * pi / 2, 0) * CF(0, -h / 2, -d / 2), s, h, j)
	end
	z:obszar(n, cf * CF(0, h / 2, -g / 2) * KAT(pi / 2, 0, 0), w, g, j)
end
local function lawa(z, p, r, skora, obr) -- świecący klocek: "lawa", "miedz" (pomarańcz), "zloto" (żółty)
	z.zGory = true
	kostka(z, skora or "lawa", p, r, obr, PELNA)
	z.zGory = nil
end
local function obraz(z, n, cf, w, h) -- świecący obrazek na ścianie patrzącej w −Z
	z.zGory = true
	z:obszar(n, cf, w, h, PELNA)
	z.zGory = nil
end
-- skała z polami lawy: wys(x, w) → ile klocków w górę, czyLawa(x, w) → true, 2 (gorący środek) albo false, barwa(x, n, w); x, w: środki pól (po 2 study)
local function stok(z, wys, czyLawa, barwa, x0, x1, z0, z1, H)
	z:bryla(function(x, y, w)
		local n = floor(y / 3)
		if n >= wys(x, w) then return nil end
		return if czyLawa(x, w) then S.lawa else barwa(x, n, w)
	end, x0, x1, 0, 3 * H, z0, z1, { gladki = true })
	for i = #z.lista, 1, -1 do if z.lista[i][2] == S.lawa then table.remove(z.lista, i) end end -- miejsce zajmuje, ale rysuje się niżej, jasno
	z.zGory = true
	for i = x0, x1 - 1 do
		for q = z0, z1 - 1 do
			local x, w = i + 0.5, q + 0.5
			local h = wys(x, w)
			if h > 0 and czyLawa(x, w) then
				local n = if czyLawa(x, w) == 2 then "lawa2" else "lawa1"
				z:sciana("y", 1, 2.25 * h, 2 * i, 2 * i + 2, 2 * q, 2 * q + 2, n, 0, 0, PELNA)
				for _, s in { -1, 1 } do
					local a, b = wys(x + s, w), wys(x, w + s)
					if a < h then z:sciana("x", s, 2 * x + s, 2 * q, 2 * q + 2, 2.25 * a, 2.25 * h, n, 0, 0, PELNA) end
					if b < h then z:sciana("z", s, 2 * w + s, 2 * i, 2 * i + 2, 2.25 * b, 2.25 * h, n, 0, 0, PELNA) end
				end
			end
		end
	end
	z.zGory = nil
end

local st = {
	Mi = Mi, ziemia = RGB(120, 106, 144), cien = RGB(46, 34, 72), linie = RGB(255, 253, 250), biel = S.biel, flaga = S.czerwien,
	odmiany = { bruk = { "bruk1", "bruk1", "bruk1", "bruk2", "bruk2", "bruk3" }, skorupa = { "skorupa" }, lawa = { "lawa1" }, zar = { "lawa2" }, krata = { "krata" } },
	trybuna = { S.cegla, S.bazalt2 },
	sciezka = { S.miedz, S.miedz },
	szyld = { y = 12.5, z = -2.75, rama = S.miedz, rama2 = S.miedz, m = 0.225 },
}
local JEZIORA = { { -34.5 - DX, -29, 5, 8 }, { -57.5, 7, 13, 7 }, { 34.5 + DX, -29, 5, 8 }, { -43.5, C.taras(27), 4.5, 6 }, { 43.5, C.taras(29), 4.5, 6 } } -- x, z, promienie
local RZEKI = { { -40 - DX, -24, -36 - DX, -27, 2 }, { -61, -10, -58, 3, 2.6 }, { -44, C.taras(24), -51, 11, 1.7 } } -- od, do, pół szerokości: od stóp wulkanu do jezior
function st.pole(x, z)
	local d = 9 -- ile studów do lawy; poniżej zera: lawa
	local a = abs(x)
	if a < C.LD.PRZEJSCIE.x - 8 and z > C.OD - 6 and z < C.OD - 2 then return "krata" end -- żelazna krata między bramami, pod nią żar
	if a > 26 + DX and a < 31 + DX and z > -35 and z < 57 + DZ then d = if los(floor(z / 2), 4, a - x) > 0.86 then 1 else abs(a - 29 - DX) - 1 end -- koryto między płotem a trybuną, tu i tam zastygłe
	for _, q in JEZIORA do d = min(d, (sqrt(((x - q[1]) / q[3]) ^ 2 + ((z - q[2]) / q[4]) ^ 2) - 1) * q[3]) end
	for _, q in RZEKI do
		local dx, dz = q[3] - q[1], q[4] - q[2]
		local t = math.clamp(((x - q[1]) * dx + (z - q[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		d = min(d, sqrt((x - q[1] - t * dx) ^ 2 + (z - q[2] - t * dz) ^ 2) - q[5])
	end
	return if d < -2 then "zar" elseif d < 0 then "lawa" elseif d < 1.7 and (a < 26 + DX or a > 30 + DX) then "skorupa" else "bruk"
end
function st.slupek(z, q, i) -- kamienny słupek z miedzianą czapką
	kostka(z, "bazalt2", V3(0, 0.95, q), V3(1.2, 1.9, 1.2))
	kostka(z, if i % 2 == 0 then "miedz" else "zelazo", V3(0, 2.1, q), V3(1.5, 0.45, 1.5))
end
function st.przeslo(z, q, dl)
	kostka(z, "belka", V3(0, 1.55, q), V3(0.5, 0.6, dl - 1.1))
	kostka(z, "belka", V3(0, 0.65, q), V3(0.4, 0.5, dl - 1.1))
end

---------------------------------------------------------------- ściana, wieża z rozżarzonymi oknami
function st.mur(z, i) -- bazaltowy mur z ceglanym pasem; raz palenisko za kratą, raz pęknięcie z lawą
	z:bryla(function(x, y)
		if y < 3 then return S.bazalt2 end
		if y < 9 then return S.bazalt end
		if y < 12 then return S.cegla end
		return if floor(x + 5) % 3 ~= 2 then S.bazalt2 else nil
	end, -5, 4, 0, 15, 0, 1, { wzdluz = "x", gladki = function(k) return k ~= S.bazalt2 end })
	if i == 1 then
		obraz(z, "palenisko", CF(-1, 2.4, -0.12), 6, 5.5)
		for _, x in { -4.6, 2.6 } do kostka(z, "cegla", V3(x, 4.3, -0.2), V3(1.2, 8.6, 0.6)) end
		kostka(z, "zelazo", V3(-1, 8.3, -0.3), V3(7, 0.8, 0.7))
	else
		for j, q in { { -6, 9.2, 1.3, 3.6 }, { -5.2, 6.9, 2.9, 1.2 }, { -4.4, 4.4, 1.3, 4.2 }, { -4.4, 1.1, 2.1, 2.2 }, { 4.5, 7.9, 1.2, 2 }, { 5, 6.6, 2.2, 1 }, { 5.5, 4.9, 1.2, 2.6 } } do lawa(z, V3(q[1], q[2], 0), V3(q[3], q[4], 0.3 + 0.05 * (j % 3))) end
	end
end
local function sztandar(z, cf) z:wytlocz("sztandar", cf, 0.35) end -- środek dołu w cf, przód w −Z, wys. 8.5
function st.wieza(z) -- 8 × 8 u dołu, wys. 24
	z:pret(S.bazalt2, V3(0, 0.75, 0), V3(8, 1.5, 8))
	for i = 0, 4 do -- trzon z dwóch klocków w rzędzie, na przemian
		local y, r = 2.62 + 2.25 * i, if i % 2 == 0 then V3(3.2, 2.25, 6.4) else V3(6.4, 2.25, 3.2)
		for _, s in { -1.6, 1.6 } do z:pret(S.bazalt, if i % 2 == 0 then V3(s, y, 0) else V3(0, y, s), r) end
	end
	z:pret(S.bazalt2, V3(0, 13.3, 0), V3(8, 1.1, 8)):pret(S.zelazo, V3(0, 14.1, 0), V3(6.5, 0.5, 6.5))
	for e = 0, 3 do
		local cf = KAT(0, e * pi / 2, 0)
		obraz(z, "okno", cf * CF(0, 14.3, -2.6), 4.2, 4)
		z:pret(S.bazalt, cf * V3(2.6, 16.3, -2.6), V3(1.4, 4, 1.4), cf)
		sztandar(z, cf * CF(0, 3.9, -3.4))
	end
	z:pret(S.bazalt2, V3(0, 18.8, 0), V3(8.6, 1, 8.6)):pret(S.bazalt, V3(0, 19.9, 0), V3(6.6, 1.2, 6.6)):pret(S.bazalt, V3(0, 21.1, 0), V3(4.4, 1.2, 4.4)):pret(S.bazalt2, V3(0, 22.4, 0), V3(2.4, 1.4, 2.4)):pret(S.miedz, V3(0, 23.5, 0), V3(1.2, 0.9, 1.2))
end
local function ogniwa(z, a, b, zwis, n) -- łańcuch z n ogniw od a do b, na przemian płasko i na sztorc
	local function p(t) return a:Lerp(b, t) - V3(0, zwis * 4 * t * (1 - t), 0) end
	for i = 0, n - 1 do
		local s, k = p(i / n), p((i + 1) / n)
		local cf = CFrame.lookAt((s + k) / 2, k) * KAT(pi / 2, 0, 0) -- oś Y ogniwa wzdłuż łańcucha
		z:wytlocz("ogniwo", cf * KAT(0, i * pi / 2, 0) * CF(0, -1.125, 0), 0.4)
	end
end
local function zuraw(z) -- ramię wieży w +X: na łańcuchu wisi rozżarzona klatka; środek wieży w zerze
	z:pret(S.zelazo, V3(6.2, 18.75, 0), V3(4.6, 0.7, 0.7)):pret(S.zelazo, V3(4.6, 17.7, 0), V3(1, 1.4, 0.6))
	for i = 0, 2 do z:wytlocz("ogniwo", CF(7.9, 16.2 - 1.7 * i, 0) * KAT(0, i * pi / 2, 0), 0.4) end
	z:pret(S.zelazo, V3(7.9, 12.6, 0), V3(2.2, 0.5, 2.2)):pret(S.zelazo, V3(7.9, 9.9, 0), V3(2.2, 0.4, 2.2))
	lawa(z, V3(7.9, 11.2, 0), V3(1.6, 2.3, 1.6), "zloto")
end

---------------------------------------------------------------- brama: nogi z lawą, na belce lwia głowa z grzywą i dwa ogniska
local function ogien(z, x, y, w, m) -- stos świecących kostek, wys. 4 m
	for _, q in { { 0, 0.5, 0, 3, 1, 3, "zloto" }, { 0.1, 1.4, 0.1, 2.2, 1, 2.2, "lawa" }, { -0.2, 2.3, 0, 1.4, 1, 1.4, "miedz" }, { 0.1, 3.2, 0, 0.8, 0.9, 0.8, "zar" }, { 1.2, 1.4, -0.9, 0.9, 1.3, 0.9, "miedz" }, { -1.2, 1.3, 0.8, 0.9, 1.1, 0.9, "miedz" }, { -1, 1.2, -1.16, 0.8, 0.8, 0.8, "zar" } } do
		lawa(z, V3(x + q[1] * m, y + q[2] * m, w + q[3] * m), V3(q[4], q[5], q[6]) * m, q[7])
	end
end
local function lew(z, y) -- głowa: szer. 12, wys. 10.5, przód w −Z; grzywa schodkami, pysk wystaje
	local function p(kol, a, b, c, sx, sy, sz) z:pret(S[kol], V3(a, y + b, c), V3(sx, sy, sz)) end
	p("bazalt", 0, 4.2, 1, 12, 5, 2.6)
	p("bazalt", 0, 4.4, 0.7, 10.2, 8, 2.6)
	p("bazalt", 0, 5, 0.9, 7.4, 10, 2.6)
	p("bazalt2", 0, 4.4, 0, 8.4, 6.6, 2.6)
	p("bazalt2", 0, 4.65, 0.15, 6.4, 8.3, 2.6)
	p("kamien", 0, 4.4, -1.5, 6.2, 4.6, 1.6)
	p("kamien", 0, 7, -1.3, 4.4, 1, 1.4)
	p("kamien", 0, 5.45, -2.5, 1.4, 2.7, 0.7) -- grzbiet nosa
	for _, s in { -1, 1 } do
		p("kamien", s * 1, 2.95, -3, 1.96, 1.9, 1.7) -- policzki pyska
		p("bazalt", s * 1.4, 2.8, -3.88, 0.4, 0.4, 0.1)
		p("kamien", s * 3.6, 8.1, -0.9, 2, 2, 1.3)
		p("bazalt", s * 3.6, 7.9, -1.6, 1, 1.2, 0.2)
		lawa(z, V3(s * 1.85, y + 5, -2.45), V3(1.5, 1.3, 0.3), "zloto")
		p("wegiel", s * 1.35, 5, -2.65, 0.6, 1.3, 0.2)
		p("bazalt2", s * 2, 5.95, -2.5, 2.3, 0.6, 0.6) -- brew
		p("bazalt2", s * 2.7, 0.9, -1.5, 2, 1.8, 1.4) -- grzywa pod brodą
	end
	p("wegiel", 0, 4.1, -3.3, 1.5, 0.9, 1.3)
	p("kamien", 0, 1.6, -2.5, 2.4, 0.8, 1.6)
	p("bazalt", 0, 0.6, -1.6, 2.6, 1.2, 1.6)
end
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		z:pret(S.bazalt2, V3(x, 0.65, 0), V3(5, 1.3, 5))
		for i = 0, 2 do
			local a = if i % 2 == 0 then 1.4 else 2.6
			z:pret(S.bazalt, V3(x - 2 + a / 2, 2.42 + 2.25 * i, 0), V3(a, 2.25, 4)):pret(S.bazalt, V3(x + a / 2, 2.42 + 2.25 * i, 0), V3(4 - a, 2.25, 4))
		end
		z:pret(S.bazalt2, V3(x, 8.65, 0), V3(4.8, 1.2, 4.8))
		for _, w in { -1, 1 } do -- lawa po nodze: z góry schodkiem na dół, przez cokół na ziemię
			lawa(z, V3(x + 0.6, 6.3, w * 2.05), V3(1.1, 3.2, 0.3))
			lawa(z, V3(x, 4.2, w * 2.05), V3(2.3, 1.1, 0.34))
			lawa(z, V3(x - 0.6, 2.5, w * 2.05), V3(1.1, 2.4, 0.3))
			lawa(z, V3(x - 0.6, 0.7, w * 2.5), V3(1.5, 1.4, 0.36))
		end
		z:pret(S.zelazo, V3(s * 10.05, 12.4, 0), V3(0.3, 1.5, 2.6))
		z:pret(S.zelazo, V3(s * 8.2, 15.5, 0), V3(3.4, 1, 3.4)):pret(S.miedz, V3(s * 8.2, 16.1, 0), V3(3.8, 0.4, 3.8))
		ogien(z, s * 8.2, 16.2, 0, 0.95)
	end
	z:bryla(function(_, y) return if y < 16 then S.bazalt elseif y < 19 then S.cegla else S.bazalt2 end, -5, 5, 13, 20, -1, 1, { wzdluz = "x", gladki = true })
	lew(z, 15)
end

---------------------------------------------------------------- WULKAN: promień 22, wys. 22; dwa strumienie w stronę boiska, jeden krótki między nimi, jeden na następny pas
local R0, RK, HW = 11, 2.6, 10 -- promień u dołu i krateru (pola), wysokość brzegu (klocki)
local STRUMIENIE = { { 0.34, 11.6, 0.95, 0.4 }, { 1.62, 11.6, 0.95, 3 }, { 1, 5.6, 0.7, 0 }, { -1.02, 11.6, 1, 1.7 } } -- kąt, dokąd, pół szerokości, faza zakrętów
local function biegun(x, w) return sqrt(x * x + w * w), math.atan2(w, x) end
local function doStrumienia(x, w) -- odległość od najbliższego strumienia w polach
	local r, kat = biegun(x, w)
	local d = 9
	for _, q in STRUMIENIE do
		if r < q[2] then
			local k = kat - q[1] - 0.13 * sin(r * 1.1 + q[4])
			k = (k + pi) % (2 * pi) - pi
			if abs(k) < 1.2 then d = min(d, abs(k) * max(r, 1.5) - q[3] - 0.03 * r) end
		end
	end
	return d
end
local function wulkanH(x, w)
	local r, kat = biegun(x, w)
	r *= 1 + 0.06 * sin(kat * 3 + 1) + 0.035 * sin(kat * 7)
	if r < RK - 0.4 then return HW - 2 end -- jezioro w kraterze
	local lej = doStrumienia(x, w) < 0
	if r < RK + 0.9 then return if lej then HW - 2 else HW - (if los(floor(x), 1, floor(w)) > 0.8 then 1 else 0) end
	local h = (HW - 1) * (1 - ((r - RK - 0.9) / (R0 - RK - 0.9)) ^ 0.86)
	return max(0, floor(h + 0.55 + (if lej then 0 else 0.9 * los(floor(x / 2), 2, floor(w / 2)) - 0.3)))
end
local function wulkan(z)
	stok(z, wulkanH, function(x, w)
		local d = doStrumienia(x, w)
		return if biegun(x, w) < RK - 0.4 or d < -0.6 then 2 else d < 0
	end, function(x, n, w)
		if n >= HW - 1 or doStrumienia(x, w) < 0.6 then return S.zar end
		local q = los(floor(x / 3), n, floor(w / 3))
		return if q > 0.74 then S.bazalt elseif q < 0.12 then S.bazalt2 else S.skala
	end, -13, 13, -13, 13, HW)
end
local function wulkan_d(z) -- daleki, z grubsza: promień 14, wys. 18
	local function lej(x, w) return w > 0 and abs(x - 0.6 * sin(w * 1.4)) < 1.1 or x > 0 and abs(w + 0.8 * sin(x)) < 0.8 end
	stok(z, function(x, w)
		local r = max(abs(x), abs(w), 0.72 * (abs(x) + abs(w)))
		return if r < 1.4 then 7 else max(0, floor(8.6 * (1 - ((r - 1.6) / 5.6) ^ 0.85) + 0.5 * los(floor(x), 1, floor(w))))
	end, lej, function(_, n) return if n > 6 then S.zar elseif n % 2 == 0 then S.dal2 else S.dal end, -7, 7, -7, 7, 9)
end
local function dym(z) -- kłąb dymu z kostek, ok. 14 × 12 studów
	z:bryla(function(x, y, w)
		for _, q in { { 0, 8, 0, 3.1, 7.6 }, { -2.5, 5.5, 0.6, 2.2, 5.4 }, { 2.3, 10.5, -0.5, 2.2, 5.4 } } do
			if ((x - q[1]) / q[4]) ^ 2 + ((y - q[2]) / q[5]) ^ 2 + ((w - q[3]) / q[4]) ^ 2 < 1 then return if y > 6 then S.dym else S.dym2 end
		end
		return nil
	end, -5, 5, 0, 18, -4, 4, { gladki = true, szer = 3 })
end

---------------------------------------------------------------- KUŹNIA: 24 × 16, wys. 20, komin 27; przód w −Z. Obok młot spadowy, który sam kuje na wielkim kowadle
local function kuznia(z)
	z:bryla(function(x, y, w)
		local a, b = abs(x), abs(w)
		if x > 1 and x < 4 and w > 0 and w < 3 then return if y < 33 then (if y > 26 and y < 30 then S.miedz else S.cegla) else S.bazalt2 end -- komin
		if y < 3 then return S.bazalt2 end
		if y < 15 then
			if a > 5 or b > 3 then return nil end
			if a < 2 and w < 0 and (y < 9 or y < 12 and a < 1) then return nil end -- palenisko
			return if a > 4 or y < 4 then S.bazalt else S.cegla
		end
		if y < 18 then return S.bazalt2 end
		if y < 21 then return if a < 5 and b < 3 then S.belka else nil end
		if y < 24 then return if a < 4 and b < 2 then S.belka else nil end
		return if y < 27 and a < 2 and b < 1 then S.bazalt2 else nil
	end, -6, 6, 0, 36, -4, 4, { gladki = function(k) return k ~= S.bazalt2 end })
	-- żar w palenisku: ściana ognia, stos kostek i krata
	obraz(z, "piec", CF(0, 2.25, -0.2), 8, 6.75)
	ogien(z, 0, 2.25, -2.6, 1.15)
	for _, x in { -2.6, 2.6 } do lawa(z, V3(x, 2.9, -3), V3(1.6, 1.3, 1.8), if x > 0 then "miedz" else "lawa") end
	z:pret(S.zelazo, V3(0, 3.4, -6.1), V3(8, 0.5, 0.5)):pret(S.bazalt2, V3(0, 9.9, -6.2), V3(9.4, 0.9, 0.9))
	for _, s in { -1, 1 } do z:pret(S.bazalt2, V3(s * 4.4, 5.8, -6.2), V3(1, 7.2, 0.9)) end
	z:wytlocz("lapa", CF(0, 11.35, -8.2), 0.6)
	obraz(z, "okno2", CF(7.2, 4.6, -6.12), 4, 3) -- okno z jednej strony, z drugiej kręcą się koła
	z:pret(S.miedz, V3(7.2, 8, -6.3), V3(4.8, 0.6, 1.1))
	for _, s in { -1, 1 } do obraz(z, "okno2", KAT(0, -s * pi / 2, 0) * CF(0, 4.4, -10.1), 5, 3.6) end
	z:pret(S.zelazo, V3(-7.3, 7, -6.7), V3(1, 1, 2)):pret(S.zelazo, V3(-11.4, 10.3, -6.7), V3(0.8, 0.8, 2)):pret(S.bazalt, V3(-11.4, 5.7, -5.4), V3(1.6, 10.6, 1.6)) -- osie
	lawa(z, V3(5, 27.1, 3), V3(4.6, 0.5, 2.6)) -- żar w kominie
end
local function kolo(z) z:wytlocz("kolo", CF(0, -4, 0), 1) end -- średnica 8, środek w zerze
local function kowadlo(z) -- na pniu, w bramie z belek, po których jeździ młot; szer. 15, wys. 15.5
	z:pret(S.bazalt2, V3(0, 1, 0), V3(7, 2, 5.4)):pret(S.zelazo, V3(0, 2.5, 0), V3(5.4, 1, 4)):pret(S.zelazo, V3(0, 3.6, 0), V3(3, 1.4, 2.6)):pret(S.zelazo, V3(0, 5.2, 0), V3(7, 1.8, 3.6))
	z:pret(S.zelazo, V3(-4.1, 5.4, 0), V3(1.4, 1.2, 2.4)):pret(S.zelazo, V3(4, 5.6, 0), V3(1, 1, 3))
	lawa(z, V3(0, 6.4, 0), V3(4.4, 0.7, 1.6))
	for _, s in { -1, 1 } do
		z:pret(S.bazalt2, V3(s * 6.6, 0.8, 0), V3(2.8, 1.6, 3.6)):pret(S.belka, V3(s * 6.6, 7.8, 0), V3(1.6, 12.4, 1.8)):pret(S.zelazo, V3(s * 6.6, 6, 0), V3(1.9, 0.7, 2.1))
	end
	z:pret(S.belka, V3(0, 14.4, 0), V3(16, 1.6, 2.4)):pret(S.miedz, V3(0, 14.4, 0), V3(2.6, 2.1, 3))
	for _, s in { -1, 1 } do z:pret(S.miedz, V3(s * 6.6, 15.5, 0), V3(2.2, 0.6, 2.6)) end
end
local function mlot(z) -- spód młota w zerze, żerdź wchodzi w belkę
	z:pret(S.zelazo, V3(0, 1.7, 0), V3(5, 3.4, 3.6)):pret(S.miedz, V3(0, 2.3, 0), V3(5.4, 0.7, 4)):pret(S.zelazo, V3(0, 3.8, 0), V3(2.6, 0.8, 2.4)):pret(S.belka, V3(0, 7.4, 0), V3(0.9, 6.6, 0.9))
	for _, s in { -1, 1 } do z:pret(S.miedz, V3(s * 4.1, 1.7, 0), V3(3.3, 0.8, 1)) end -- prowadnice sięgają słupów
end

---------------------------------------------------------------- podest pod kuźnią i tarasy: słupy bazaltu 4 × 4 study, każdy trochę innej wysokości
local function slup(x, n, w) return if los(floor(x / 2), 5, floor(w / 2)) > 0.62 then S.bazalt2 else S.bazalt end
local function podestH(x, w) -- 36 × 44; środek płaski (2 klocki), brzeg nierówny, w −X rynna na lawę
	local brzeg = min(9 - abs(x), 11 - abs(w))
	if brzeg < 0 then return 0 end
	if x > 6 and abs(w) > 7 then return 3 end
	if brzeg < 2 then return 1 + floor(1.7 * los(floor(x / 2), 1, floor(w / 2))) end
	return 2
end
local function podest(z)
	local function lej(x, w) return x < 0 and abs(w + 1 + 0.9 * sin(x * 0.8)) < 1.1 end
	stok(z, function(x, w) return if lej(x, w) and x < -7 then 1 else podestH(x, w) end, lej, function(x, n, w)
		return if lej(x, w + 1) or lej(x, w - 1) then S.zar else slup(x, n, w)
	end, -9, 9, -11, 11, 3)
end
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 2.5, 0.5, 6.5, 4 }, { -4.5, -3, 2.6, 1 } },
	{ { 4, -2.5, 4.6, 4 }, { -2.5, 3, 4.2, 2 } },
}
local function wysoko(i, x, z)
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	local a, b = 2 * floor(x / 2) + 1, 2 * floor(z / 2) + 1 -- środek słupa
	for _, q in WZGORZA[i] do h = max(h, floor(q[4] * min(1, 1.4 * (1 - max(abs(a - q[1]), abs(b - q[2]), 0.72 * (abs(a - q[1]) + abs(b - q[2]))) / q[3])) + 0.5 + 0.7 * los(a, i, b))) end
	return min(h, 5)
end
local function taras(z, i) -- pierwszy ma lawospad w −X
	local function lej(x, w) return i == 1 and x < 3 and abs(w - 1 - 0.8 * sin(x * 0.9)) < 1.05 and wysoko(1, x, w) > 0 end
	stok(z, function(x, w) return wysoko(i, x, w) end, lej, function(x, n, w)
		return if lej(x, w + 1) or lej(x, w - 1) then S.zar else slup(x, n, w)
	end, -9, 9, -7, 7, 5)
end
local TARASY = { { 1, 1, 28 }, { 1, 2, 56 }, { -1, 1, 28 }, { -1, 2, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- rzeczy
local function krysztal(z, x, w, r, h, kx, kz) -- słupek ze schodkowym czubkiem, lekko pochylony
	local cf = CF(x, -0.3, w) * KAT(kz or 0, 0, kx or 0)
	kostka(z, "krysztal", cf * CF(0, h / 2, 0), V3(r, h, r))
	kostka(z, "krysztal2", cf * CF(0, h + r * 0.22, 0), V3(r * 0.68, r * 0.44, r * 0.68))
	kostka(z, "krysztal2", cf * CF(0, h + r * 0.62, 0), V3(r * 0.34, r * 0.4, r * 0.34))
	kostka(z, "krysztal2", cf * CF(-r * 0.2, h * 0.52, -r / 2), V3(r * 0.3, h * 0.7, 0.2)) -- jasna krawędź
end
local function krysztaly(z) -- kępa, wys. 8
	krysztal(z, 0, 0, 2.4, 5.8)
	krysztal(z, -2, -0.5, 1.7, 3.6, 0.28)
	krysztal(z, 2.1, -0.3, 1.8, 3.2, -0.3)
	krysztal(z, 0.6, -1.9, 1.4, 2.2, -0.1, -0.35)
	krysztal(z, -0.8, 1.8, 1.5, 3, 0.1, 0.3)
	kostka(z, "bazalt", V3(0, 0.3, 0), V3(5, 0.6, 3.8))
end
local function krysztalki(z) -- mała kępa, wys. 3
	krysztal(z, 0, 0, 1.1, 2.2)
	krysztal(z, -0.9, -0.2, 0.8, 1.3, 0.3)
	krysztal(z, 0.9, 0.1, 0.8, 1.1, -0.35)
end
local function koksownik(z) -- wielka kamienna misa, wys. 6.5; ogień osobno, bo się rusza
	z:pret(S.bazalt2, V3(0, 0.7, 0), V3(5, 1.4, 5)):pret(S.bazalt, V3(0, 2.3, 0), V3(3.2, 1.8, 3.2)):pret(S.bazalt, V3(0, 3.9, 0), V3(2.4, 1.4, 2.4)):pret(S.bazalt2, V3(0, 5.1, 0), V3(4.4, 1, 4.4)):pret(S.bazalt, V3(0, 6, 0), V3(5.6, 0.9, 5.6))
end
local function latarnia(z) -- żelazny słup z rozżarzoną klatką na łańcuchu, wys. 10
	z:pret(S.bazalt2, V3(0, 0.6, 0), V3(2.4, 1.2, 2.4)):pret(S.zelazo, V3(0, 5.2, 0), V3(0.8, 8, 0.8)):pret(S.zelazo, V3(0, 9.4, -1.1), V3(0.9, 0.8, 3.4))
	z:pret(S.zelazo, V3(0, 8.6, -2.3), V3(0.3, 1, 0.3)):pret(S.zelazo, V3(0, 7.9, -2.3), V3(2, 0.5, 2)):pret(S.zelazo, V3(0, 5.4, -2.3), V3(2, 0.4, 2))
	lawa(z, V3(0, 6.6, -2.3), V3(1.5, 2.1, 1.5), "zloto")
end
local function komin(z) -- ceglany komin huty, wys. 17
	for i = 0, 5 do z:walec(if i % 3 == 2 then S.zelazo else S.cegla, -0.5, 3 * i, -0.5, 3, 2.7 - 0.13 * i, true) end
	z:walec(S.bazalt2, -0.5, 18, -0.5, 2, 2.6, true)
	z:walec(S.bazalt2, -0.5, 20, -0.5, 2, 2, true)
	lawa(z, V3(0, 16.7, 0), V3(1.8, 0.5, 1.8))
	obraz(z, "okno", CF(0, 1, -2.75), 2, 2.4)
end
local function wozek(z) -- wagonik z rudą, wys. 4, przód w −Z
	kostka(z, "belka", V3(0, 1.8, 0), V3(3, 1.8, 4.4))
	kostka(z, "zelazo", V3(0, 2.75, 0), V3(3.4, 0.4, 4.8))
	kostka(z, "zelazo", V3(0, 0.95, 0), V3(3.2, 0.4, 4.6))
	for _, x in { -1.5, 1.5 } do for _, w in { -1.4, 1.4 } do kostka(z, "wegiel", V3(x, 0.55, w), V3(0.5, 1.1, 1.1)) end end
	krysztal(z, -0.5, -1, 1, 3.6, 0.2)
	krysztal(z, 0.6, 0.6, 1.2, 3.4, -0.25)
	kostka(z, "zloto", V3(0.6, 3.2, -1.2), V3(1.2, 1, 1.2))
	kostka(z, "zloto", V3(-0.6, 3.1, 1.1), V3(1.3, 0.8, 1.3))
end
local function sztabki(z) -- stos sztabek, górna jeszcze gorąca, wys. 2.7
	for i, q in { { -1.3, 0.45, "miedz" }, { 0, 0.45, "zloto" }, { 1.3, 0.45, "miedz" }, { -0.65, 1.35, "zloto" }, { 0.65, 1.35, "miedz" } } do kostka(z, q[3], V3(q[1], q[2], 0.1 * (i % 2)), V3(1.15, 0.85, 2.8)) end
	lawa(z, V3(0, 2.2, 0), V3(1.1, 0.8, 2.6))
end
local function kowadelko(z) -- małe, wys. 3
	kostka(z, "belka", V3(0, 0.7, 0), V3(2, 1.4, 2))
	kostka(z, "zelazo", V3(0, 1.7, 0), V3(1.4, 0.6, 1.2))
	kostka(z, "zelazo", V3(0, 2.4, 0), V3(3.1, 0.8, 1.5))
	kostka(z, "zelazo", V3(-1.8, 2.5, 0), V3(0.6, 0.5, 0.9))
	kostka(z, "belka", V3(0.4, 3, 0), V3(0.3, 0.3, 2.4))
	kostka(z, "miedz", V3(0.4, 3.2, -1), V3(1.3, 0.7, 0.7))
end
local function glaz(z) -- bazaltowy głaz z żarzącym się pęknięciem, wys. 3
	kostka(z, "bazalt", V3(0, 1.1, 0), V3(4, 2.2, 3.2))
	kostka(z, "bazalt2", V3(-0.5, 2.6, 0.2), V3(2.2, 0.9, 2))
	kostka(z, "bazalt", V3(2.1, 0.6, -0.8), V3(1.6, 1.2, 1.8))
	lawa(z, V3(0.9, 1, -1.6), V3(0.5, 1.9, 0.3))
	lawa(z, V3(0.5, 1.6, -1.6), V3(0.9, 0.5, 0.38), "zloto")
end
local function wegielek(z) -- kupka węgla
	kostka(z, "wegiel", V3(0, 0.5, 0), V3(2.4, 1, 2))
	kostka(z, "wegiel", V3(0.2, 1.3, 0.1), V3(1.3, 0.7, 1.2))
	lawa(z, V3(-0.6, 1.05, -0.5), V3(0.6, 0.4, 0.6), "miedz")
end
local function babel(z) lawa(z, V3(), V3(1.6, 1.2, 1.6), "zloto") end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local SKALA, RZECZ = { cien = { 0.86, 1, 8 }, rozrzut = 0.07 }, { cien = { 0.82, 1, 3 }, rozrzut = 0.03 }
	b("wulkan", wulkan, { cien = { 0.84, 1, 9 }, rozrzut = 0.1 })
	b("wulkan_d", wulkan_d, { cien = { 0.8, 1, 14 }, rozrzut = 0.05 })
	b("dym", dym, { cien = { 0.94, 1, 5 }, spod = 0.9, rozrzut = 0.02, zGory = true, dno = true })
	b("kuznia", kuznia, SKALA)
	b("kolo", kolo, { cien = { 1, 1, 1 }, dno = true })
	b("kowadlo", kowadlo, RZECZ)
	b("mlot", mlot, { cien = { 1, 1, 1 }, dno = true })
	b("podest", podest, SKALA)
	for i = 1, 2 do b("taras" .. i, function(z) taras(z, i) end, SKALA) end
	b("lancuch", function(z) ogniwa(z, V3(-9, 0, 0), V3(9, 0, 0), 2.6, 11) end, { cien = { 1, 1, 1 }, dno = true })
	b("zuraw", zuraw, { cien = { 1, 1, 1 }, dno = true })
	b("krysztaly", krysztaly, RZECZ)
	b("krysztalki", krysztalki, RZECZ)
	b("koksownik", koksownik, { cien = { 0.8, 1, 5 } })
	b("ogien", function(z) ogien(z, 0, 0, 0, 1) end, c.PLASKO)
	b("latarnia", latarnia, RZECZ)
	b("komin", komin, { cien = { 0.82, 1, 7 } })
	b("wozek", wozek, RZECZ)
	b("sztabki", sztabki, RZECZ)
	b("kowadelko", kowadelko, RZECZ)
	b("glaz", glaz, RZECZ)
	b("wegielek", wegielek, RZECZ)
	b("babel", babel, c.PLASKO)
end
local KR1, WIEZA = { 2.6, 6, 2.6, 8 }, { 4, 13, 4.4, 24 } -- zasłony: kryształy, wieża
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function bryla(cz, x, z, rx, rz, y0, h) Swiat.zaslona(cz, { { V3(x - rx, y0, z - rz + zl), V3(x + rx, h, z + rz + zl) } }) end
	local function plomien(x, y, z, sk, i) -- ogień, który lekko się kołysze
		local cf = CF(x, y, z)
		c.rusza(k.daj("ogien", cf, sk), function(t) return cf * KAT(0.07 * sin(t * 6.3 + i), 0.5 * sin(t * 1.1 + i), 0.07 * sin(t * 8.1 + i * 2)) end)
	end
	local function ognisko(x, z, sk, y)
		daj("koksownik", x, z, { sk = sk, y = y, cien = if y then nil else 4, wys = { 2.8, 6.5, 1.5, 10 } })
		plomien(x, (y or 0) + 6.4 * sk, z, 1.15 * sk, x + z)
	end
	local function dymek(x, y, z, sk, i) -- kłąb unosi się i opada
		local cf = CF(x, y, z) * KAT(0, i * 1.3, 0)
		c.rusza(k.daj("dym", cf, sk), function(t) return cf * CF(0.7 * sk * sin(t * 0.31 + i * 2), 0.9 * sk * sin(t * 0.43 + i), 0) end)
	end

	-- WULKAN w lewym dalekim rogu
	local WX, WZ = -61, -31.5
	local wul = {}
	for i = 0, 4 do
		local r = 21 - 3.9 * i
		wul[i + 1] = { V3(WX - r, 5 * i, WZ - r + zl), V3(WX + r, 5 * i + 5, WZ + r + zl) }
	end
	Swiat.zaslona(k.daj("wulkan", CF(WX, 0.05, WZ)).cz, wul)
	c.cien(WX, WZ, 16, 16, 6, 0.36)
	for i = 0, 2 do -- krater pluje lawą: kostka wylatuje, zatacza łuk i wpada z powrotem
		c.rusza(k.daj("babel", CF(WX, 16.5, WZ), 1.3 - 0.2 * i), function(t)
			local n = t * 0.37 + i * 0.37
			local u, kat = n % 1, 2.4 * floor(n) + i * 2
			return CF(WX + 3.6 * u * math.cos(kat), 16.5 + (44 - 6 * i) * u * (1 - u), WZ + 3.6 * u * sin(kat)) * KAT(6 * u, kat, 0)
		end)
	end
	daj("krysztaly", WX + 17, WZ + 17.4, { sk = 1.1, kat = 0.7, cien = 3, wys = KR1 })
	daj("krysztaly", WX - 8.6, WZ + 23.4, { sk = 0.85, kat = 2.6, cien = 3, wys = KR1 })
	daj("krysztalki", WX + 21, WZ + 14.6, { sk = 1.2, kat = 1.4, cien = 1.6, male = true })
	dymek(WX, 20.5, WZ, 0.7, 0)
	dymek(WX - 1.5, 27.5, WZ - 2, 1, 1)
	dymek(WX - 6, 37.5, WZ - 6, 1.35, 2)
	dymek(WX - 15, 49, WZ - 12, 1.8, 3)

	-- KUŹNIA na podeście w prawym dalekim rogu, przed nią młot
	local XK = 58
	k.daj("podest", CF(XK, 0, -28))
	c.cien(XK, -28, 17, 21, 5, 0.3)
	local KU = CF(XK + 3, 4.5, -25.5) * KAT(0, pi - 0.6, 0)
	bryla(k.daj("kuznia", KU).cz, KU.X, KU.Z, 11, 10, 4.5, 24)
	for i, q in { { -7.3, 7, 0.78, 1 }, { -11.4, 10.3, 0.5, -1.55 } } do -- koła zębate na ścianie kręcą się przeciwnie
		local cf = KU * CF(q[1], q[2], -7 - 0.1 * i)
		c.rusza(k.daj("kolo", cf, q[3]), function(t) return cf * KAT(0, 0, t * 0.7 * q[4] + (if i == 2 then 0.2 else 0)) end)
	end
	for i, q in { { "sztabki", XK - 10, -13.6, 1.3 }, { "kowadelko", XK - 5.4, -11.6, 1.25 }, { "wegielek", XK, -10.8, 1.5 }, { "wozek", XK - 12, -21, 1.05 } } do -- przed kuźnią
		daj(q[1], q[2], q[3], { y = 4.5, sk = q[4], kat = i * 1.3 })
	end
	dymek(KU.X - 1, 34.5, KU.Z - 6, 0.6, 4)
	local KO = CF(XK - 10.5, 4.5, -41) * KAT(0, pi - 0.35, 0)
	bryla(k.daj("kowadlo", KO, 0.9).cz, KO.X, KO.Z, 7, 4, 4.5, 20)
	c.rusza(k.daj("mlot", KO * CF(0, 7.4, 0), 0.9), function(t) -- powoli w górę, szybko w dół, chwila spoczynku
		local u = (t * 0.4) % 1
		local h = if u < 0.6 then u / 0.6 else if u < 0.7 then 1 - ((u - 0.6) / 0.1) ^ 2 else 0
		return KO * CF(0, 6.1 + 3.3 * (if u < 0.6 then h * h * (3 - 2 * h) else h), 0)
	end)

	local XW, ZW = 39.6, C.taras(54.4) -- wieże: przy bramce (między płotem a kuźnią) i przy wejściu, na wysokości komina
	for _, x in { -1, 1 } do
		-- wieże przy narożnikach bramki i przy wejściu
		daj("wieza", x * XW, -45.5, { sk = 0.86, cien = 5, wys = WIEZA })
		daj("wieza", x * 43.5, ZW, { sk = 0.92, cien = 5, wys = WIEZA })
		for _, q in { { XW, -45.5, 0.86 }, { 43.5, ZW, 0.92 } } do k.daj("zuraw", CF(x * q[1], 0, q[2]) * KAT(0, if x > 0 then pi else 0, 0), q[3]) end
		-- wejście: ogniska i kryształy obok bram
		ognisko(x * (33.6 + DX), 63.6 + DZ, 0.85)
		ognisko(x * (31.6 + DX - 0.6), -39.4, 0.62)
		daj("krysztaly", x * (39.5 + DX), 66.4 + DZ, { sk = 0.95, kat = x * 0.4, cien = 3, wys = KR1 })
		daj("krysztalki", x * 36.8, ZW + 1, { sk = 1.1, kat = x, cien = 1.6, male = true })
		daj("glaz", x * 37.4, ZW - 4.6, { sk = 0.9, kat = pi - x * 0.7, cien = 3 })
		daj(if x > 0 then "kowadelko" else "sztabki", x * (33.6 + 0.8 * DX), 57.4 + DZ, { sk = 0.95, kat = x * 0.6, cien = 2, male = true })
		daj("krysztalki", x * (30.8 + 0.8 * DX), -50, { sk = 1.2, kat = x * 2, cien = 1.6, male = true })
		daj("komin", x * 62.5, ZW, { y = 2.25 * wysoko(2, 3.75, -0.8 * x), wys = { 2.8, 10, 2.4, 17 } })
		k.daj("lancuch", CF(x * 52.6, 19.6, ZW)) -- od wieży przy wejściu do komina
	end
	for i, q in { { -34 - DX, -31.5 }, { -36 - DX, -26 }, { 34 + DX, -31 }, { -53.5, 8 } } do -- bąble na lawie
		local cf = CF(q[1], 0, q[2])
		c.rusza(k.daj("babel", cf, 1 + 0.25 * (i % 2)), function(t) return cf * CF(0.6 * sin(t * 0.2 + i * 2), -0.2 + 0.75 * sin(t * (0.9 + 0.13 * i) + i * 1.9), 0) * KAT(0, i, 0) end)
	end

	-- tarasy z bazaltowych słupów, na nich kryształy, kominy huty, latarnie i wagoniki (miejsce w polach kawałka)
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * 58, C.taras(q[3]), 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 3, -2.2, "krysztaly", 1.35 }, { 1, 6.6, 4.4, "komin", 1.05 }, { 1, -1, 5, "latarnia", 1 }, { 1, -4.6, -3, "wozek", 1 }, { 1, 0.2, -4.8, "krysztaly", 0.8 },
		{ 2, 6.6, -4.4, "krysztaly", 1 }, { 2, -2.4, 3, "wozek", 1.05 }, { 2, 6.4, 4, "krysztaly", 1.2 },
		{ 3, 3.2, 3.2, "krysztaly", 1.4 }, { 3, 6.8, -4, "komin", 0.95 }, { 3, -1.5, -5, "latarnia", 1 }, { 3, -4.6, -3, "glaz", 0.9 },
		{ 4, 6.6, 4.4, "krysztaly", 1 }, { 4, -2.4, 3, "krysztaly", 0.8 }, { 4, 6.4, -4.6, "krysztaly", 1.2 },
	} do
		local p = TARASY[q[1]]
		daj(q[4], p[1] * (55 + 2 * q[2]), C.taras(p[3]) + p[1] * 2 * C.TZ * q[3], { y = 2.25 * wysoko(p[2], q[2] + 0.01, q[3] + 0.01), sk = q[5], kat = i * 1.7, wys = if q[4] == "krysztaly" then KR1 elseif q[4] == "komin" then { 2.8, 10, 2.4, 17 } else nil })
	end
	-- między kuźnią a tarasem skład, nad jeziorem skały
	daj("komin", 66, 2, { sk = 1.15, cien = 4, wys = { 2.8, 10, 2.4, 17 } })
	daj("wozek", 47.5, 5, { sk = 1.15, kat = 0.5, cien = 3 })
	daj("sztabki", 53, 8, { sk = 1.3, kat = 1.2, cien = 2.4 })
	daj("wegielek", 58.4, 4.6, { sk = 1.6, kat = 0.4, cien = 2 })
	for i, q in { { -43.8, 4, 1.1 }, { -70.4, 13, 1.4 }, { -58.5, 16.4, 1 }, { -49, -14.6, 0.9 } } do daj("glaz", q[1], q[2], { sk = q[3], kat = i * 1.9, cien = 3 }) end
	daj("krysztaly", -45.6, 16.6, { sk = 0.8, kat = 2, cien = 3, wys = KR1 })

	-- dookoła: dalekie wulkany i góry w barwie zachodu, wystają z rozżarzonej mgły
	for i, q in { { -152, -16, 52, 2.5 }, { 158, -18, -26, 2.9 }, { 128, -14, 78, 1.9 } } do k.daj("wulkan_d", CF(q[1], q[2], q[3]) * KAT(0, if q[1] < 0 then pi / 2 else -pi / 2 * (i % 2), 0), q[4]) end
	c.C.pagorki(c, { { -118, -38, 44, 15, { "dal2", "dal" } }, { 118, 30, 46, 14, { "dal2", "dal" } }, { -230, -20, 96, 44, { "dal" } }, { 246, 40, 100, 46, { "dal" } } })
	c.C.chmury(c, { { -150, 66, -20, 2.4 }, { 150, 74, 40, 2.8 }, { -110, 78, 110, 2.4 }, { 230, 88, -40, 3.6 } }, RGB(255, 226, 208))
end
return st
