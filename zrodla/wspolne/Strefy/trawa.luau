--!optimize 2
-- PAS 1, ŁĄKA Z KLOCKÓW: ciąg dalszy placu. Z daleka poznaje się ją po wiatraku z kręcącymi się skrzydłami i czerwonej stodole.
-- Za trybunami trawa rośnie tarasami aż do żywopłotu, na tarasach jabłonie i owce; wejście z placu to dwa wielkie drzewa, a między nimi wisi drewniany szyld.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasLaka")), "rbxassetid://C11AMixLaka", "rbxassetid://C11AMixLakaPapier")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt
local los = C.los
local BIEL, ZOLTY = RGB(255, 252, 244), RGB(255, 200, 64)
local PLATKI = { BIEL, RGB(255, 128, 176), RGB(255, 206, 76), RGB(150, 112, 244) }

local st = {
	Mi = Mi, ziemia = RGB(112, 200, 84), cien = RGB(30, 84, 52), linie = RGB(255, 253, 244), biel = S.biel, flaga = S.czerw,
	odmiany = { trawa = { "trawa1", "trawa1", "trawa1", "trawa1", "trawa1", "trawa2", "trawa2", "trawa3" }, kwiaty = { "laka1", "laka2" }, bruk = { "bruk1" } },
	trybuna = { S.deski, S.drewno },
	futra = { RGB(250, 160, 72), RGB(255, 246, 232), RGB(134, 126, 150), RGB(206, 148, 100), RGB(250, 212, 142), RGB(112, 102, 132) },
	koszulki = { RGB(240, 76, 66), RGB(62, 142, 240), RGB(255, 196, 64), RGB(255, 250, 240), RGB(70, 186, 92) },
}
function st.pole(x, z)
	if abs(x) < 14 and z > 74.5 - 1.5 * floor(abs(x) / 5) and z > 72 then return "bruk" end -- ścieżka z placu kończy się schodkami
	return if los(floor(x / 4), floor(z / 4), 9) > 0.965 then "kwiaty" else "trawa"
end
function st.slupek(z, q)
	z:pret(S.deski, V3(0, 1.0, q), V3(0.9, 2.25, 0.9)):pret(S.deski, V3(0, 2.25, q), V3(1.15, 0.3, 1.15)):pret(S.deski, V3(0, 2.45, q), V3(0.6, 0.2, 0.6))
end
function st.przeslo(z, q, dl) for _, y in { 0.75, 1.6 } do z:pret(S.deski, V3(0, y, q), V3(0.45, 0.62, dl - 0.86)) end end

---------------------------------------------------------------- ściana i wieżyczka: te same co na placu
local GARBY = { { 1, 1, 0, 0, 0, 1, 1, 0, 0 }, { 1, 0, 0, 0, 1, 0, 0, 1, 1 } }
function st.mur(z, i) -- żywopłot z klocków na kamiennym murku
	z:bryla(function(x, y)
		if y < 3 then return S.kamien end
		if y < 9 then return S.lisc end
		return if y < 9 + (if GARBY[i][floor(x) + 6] == 1 then 3 else 1) then S.lisc2 else nil
	end, -5, 4, 0, 12, 0, 2, { wzdluz = "x" })
	for e, q in { { -7, 3.0 }, { -3, 4.75 }, { 2, 3.0 }, { 6.5, 4.75 } } do C.kwiatek(z, PLATKI[(e + i) % 4 + 1], ZOLTY, CF(q[1], q[2], 0)) end
end
function st.wieza(z)
	z:bryla(function(x, y, w)
		local r = max(abs(x), abs(w))
		if y < 3 then return S.kamien end
		if y < 15 then return if r < 2 then (if y > 6 and y < 9 then S.czerw else S.krem) else nil end
		if y < 16 then return S.czerw end
		return if (floor(x) + floor(w)) % 2 == 0 and r > 1 then S.czerw else nil
	end, -2, 2, 0, 19, -2, 2)
end

---------------------------------------------------------------- tarasy z trawy: trzy kawałki 36 × 28 studów, za trybuną (−X) nisko, przy ścianie (+X) wyżej; brzegi pasują do siebie
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 1.5, 0.5, 6.5, 4 }, { -4.5, -3, 2.6, 1 } },
	{ { 4, -2.5, 4.6, 4 }, { -2.5, 2.8, 4.2, 2 } },
	{ { 6.5, 0, 4.5, 3 }, { -5, 2, 2.4, 1 } },
}
local function wysoko(i, x, z) -- ile klocków trawy leży w tym polu
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do
		local r = sqrt((x - q[1]) ^ 2 + (z - q[2]) ^ 2) * (1 + 0.08 * math.sin(math.atan2(z - q[2], x - q[1]) * 4 + i))
		h = max(h, floor(q[4] * min(1, 1.35 * (1 - r / q[3])) + 0.75))
	end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e < n then (if e % 2 == 0 then S.trawa else S.trawa2) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- wiatrak, stodoła, owca, siano
local function wiatrak(z) -- wys. 29, przód w −Z; skrzydła osobno
	z:bryla(function(x, y, w)
		local a, b = abs(x), abs(w)
		if y < 3 then return if a + b < 5 then S.kamien else nil end
		if y < 12 then return if a + b < 4.5 then S.biel else nil end
		if y < 13 then return if a + b < 5 then S.drewno else nil end
		if y < 27 then return if max(a, b) < 2 then S.biel else nil end
		if y < 28 then return if a + b < 5 then S.czerw else nil end
		return if y < 31 then (if max(a, b) < 2 then S.czerw else nil) elseif y < 36 then (if max(a, b) < 1 then S.czerw else nil) else nil
	end, -3, 3, 0, 36, -3, 3, { gladki = function(k) return k ~= S.czerw end })
	z:mozaika(function(i, j) return if i == 0 or i == 7 or j == 0 then S.deski else S.drewno end, nil, CF(0, 2.2, -5.9), { w = 8, h = 12, gr = 0.4 }) -- drzwi
	for _, q in { { 0, 12, -4 }, { 0, 16.4, 4 } } do z:mozaika({ "DDDDDD", "DSSSSD", "DSSSSD", "DDDDDD", "DSSSSD", "DSSSSD", "DDDDDD" }, { D = S.drewno, S = RGB(70, 60, 120) }, CF(0, q[2], q[3]) * KAT(0, if q[3] > 0 then pi else 0, 0), { gr = 0.35 }) end
	z:pret(S.drewno, V3(0, 19, -4.6), V3(1.1, 1.1, 2.4))
end
local function skrzydla(z) -- cztery skrzydła, promień 10.5, oś Z
	for i = 0, 3 do
		local cf = CF() * KAT(0, 0, i * pi / 2)
		local function pret(kol, x, y, w, sx, sy, sz) z:pret(kol, cf * V3(x, y, w), V3(sx, sy, sz), cf) end
		pret(S.drewno, 0, 5.4, 0, 0.8, 9.6, 0.7) -- drąg
		pret(S.biel, 1.6, 4.1, 0, 2.4, 3.6, 0.35)
		pret(S.biel, 1.6, 8.3, 0, 2.4, 3.6, 0.35)
		for _, y in { 2.05, 6.2, 10.35 } do pret(S.deski, 1.65, y, 0, 2.5, 0.6, 0.6) end
		pret(S.deski, 3.1, 6.2, 0, 0.6, 8.9, 0.6)
	end
	z:pret(S.czerw, V3(0, 0, -0.1), V3(2, 2, 1.4)):pret(S.zloto, V3(0, 0, -0.9), V3(1, 1, 0.4))
end
local OKAP = { 6, 5, 4, 2 } -- pół szerokości dachu, klocek po klocku
local function stodola(z) -- 20 × 18 w dachu, wys. 18, przód w −Z
	z:bryla(function(x, y, w)
		local a, b = abs(x), abs(w)
		if y < 1 then return if a < 5 and b < 4 then S.kamien else nil end
		if y < 12 then return if a < 5 and b < 4 then (if a > 4 and b > 3 then S.biel else S.stodola) else nil end
		local r = OKAP[floor((y - 12) / 3) + 1]
		if a < r and (a >= r - (if r == 4 then 2 else 1) or r == 2) then return S.dach end
		return if a < r and b < 4 then S.stodola else nil
	end, -6, 6, 0, 24, -5, 5, { gladki = function(k) return k ~= S.dach end, wzdluz = "x" })
	z:mozaika(function(i, j) -- wrota: biała rama i skrzyżowane deski
		local n = i % 9
		if j == 0 or i == 18 or n == 0 or j == 17 or j == 8 then return BIEL end
		local p = (j - 1) % 8.5
		return if abs(n - p) < 1 or abs(9 - n - p) < 1 then BIEL else nil -- pusto: widać czerwoną ścianę
	end, nil, CF(0, 0.75, -8), { w = 19, h = 18, gr = 0.45 })
	z:mozaika({ ".WWWWWW.", "WWDDDDWW", "WDDWWDDW", "WDDWWDDW", "WWWWWWWW", "WDDWWDDW", "WWWWWWWW" }, { W = BIEL, D = RGB(70, 50, 110) }, CF(0, 11.2, -8), { gr = 0.5 })
	for _, s in { -1, 1 } do for _, q in { -4, 4 } do z:mozaika({ "WWWWWW", "WDWWDW", "WDWWDW", "WWWWWW", "WDWWDW", "WDWWDW", "WWWWWW" }, { W = BIEL, D = RGB(70, 50, 110) }, CF(s * 10, 3.6, q) * KAT(0, -s * pi / 2, 0), { gr = 0.35 }) end end
end
local function owca(z) -- wys. 3.2, głowa w −Z
	z:pret(S.biel, V3(0, 1.7, 0.3), V3(2.2, 1.7, 2.9)):pret(S.biel, V3(0, 2.65, 0.4), V3(1.6, 0.4, 2.2))
	z:pret(S.grafit, V3(0, 2.1, -1.5), V3(1.2, 1.3, 1.1)):pret(S.biel, V3(0, 2.85, -1.35), V3(1.3, 0.45, 0.9))
	for _, x in { -1, 1 } do
		z:pret(S.grafit, V3(x * 0.8, 2.3, -1.3), V3(0.5, 0.35, 0.4)):pret(BIEL, V3(x * 0.32, 2.2, -2.06), V3(0.26, 0.4, 0.06))
		for _, q in { -0.6, 1.2 } do z:pret(S.grafit, V3(x * 0.65, 0.45, q), V3(0.5, 0.9, 0.5)) end
	end
end
local function siano(z, wiele) -- bela 3 × 2 × 2; wiele: stos z trzech
	for _, q in if wiele then { { -1.6, 1, 0 }, { 1.6, 1, 0 }, { 0, 3, 0 } } else { { 0, 1, 0 } } do
		z:pret(S.siano, V3(q[1], q[2], q[3]), V3(3.1, 2, 2.2))
		for _, x in { -0.8, 0.8 } do z:pret(S.czerw, V3(q[1] + x, q[2], q[3]), V3(0.25, 2.06, 2.26)) end
	end
end
local function olbrzym(z) -- wielkie drzewo przy wejściu, wys. 28; konar w +X trzyma linę szyldu
	z:bryla(function(x, y, q)
		if y < 1 then return if max(abs(x), abs(q)) < 2 then S.drewno else nil end
		return if y < 18 and max(abs(x), abs(q)) < 1 then S.drewno else nil
	end, -2, 2, 0, 18, -2, 2, { gladki = true })
	for _, q in { { 1, 12.5, 0 }, { -1, 9.5, 1 } } do z:pret(S.drewno, V3(q[1] * 3.4, q[2], q[3]), V3(3, 1.5, 1.5)):pret(S.drewno, V3(q[1] * 4.6, q[2] + 1.6, q[3]), V3(1.5, 2.4, 1.5)) end
	local PROM = { 14, 24, 26, 20, 11, 4 }
	z:bryla(function(x, y, q)
		local n = floor((y - 18) / 3) + 1
		return if (x * x + q * q) * (1 + 0.12 * math.sin(math.atan2(q, x) * 3 + n)) < PROM[n] then (if n > 4 then S.lisc2 elseif n > 1 then S.sad else S.lisc) else nil
	end, -6, 6, 18, 36, -6, 6, { gladki = function(k) return k ~= S.lisc2 end })
	for _, p in { { -4, 17, -8.3 }, { 3, 18.6, -8.6 }, { 0, 21.6, -8.3 }, { -8.4, 18.4, 2 }, { 8.4, 17.4, -2 }, { 8.4, 20.6, 2.6 }, { -4, 18.2, 8.4 }, { 3.6, 20.4, 8.4 }, { -6.6, 22.4, -4.4 }, { 5.8, 23.8, -4.2 } } do C.pudlo(z, { bok = "jablko", gora = "jablko" }, p[1] - 0.75, p[1] + 0.75, p[2] - 0.75, p[2] + 0.75, p[3] - 0.75, p[3] + 0.75) end
end

---------------------------------------------------------------- szyld nad wejściem
local ZW = 68.6 -- z drzew i szyldu
local SZYLD = CF(0, 19.6, ZW) * KAT(0, pi, 0) -- przodem do placu
-- tablice z tyłu stoją 0.04 wyżej, żeby spody nie leżały w jednym miejscu
local function szyld(z, wpis, sila)
	C.szyld(z, CF(), wpis, { m = 0.45, rama = S.deski, tlo = S.drewno, zapas = 1.1, bok = RGB(80, 44, 40) })
	local w = C.szyld(z, CF(0, -4.35, 0.1), sila, { m = 0.28, rama = S.blekit, bezWyp = true })
	C.szyld(z, CF(0, -4.31, 0.75) * KAT(0, pi, 0), "SHOPS", { m = 0.28, rama = S.blekit, bezWyp = true, szer = w - 1.1 })
	C.szyld(z, CF(0, 0.04, 0.3) * KAT(0, pi, 0), "LOBBY", { m = 0.45, rama = S.deski, tlo = S.drewno, zapas = 1.1, szer = 24, bezWyp = true, bok = RGB(80, 44, 40) })
	for _, s in { -1, 1 } do -- lina schodkami od ramki do drzew i proporce
		for i = 0, 5 do z:pret(S.biel, V3(s * (18.2 + 1.9 * i), 2.2 + 0.32 * i, 0), V3(1.95, 0.5, 0.5)) end
		for i = 0, 2 do
			local x, y, k = s * (19.4 + 3.3 * i), 2.0 + 0.55 * i, ({ S.zloto, S.czerw, S.blekit })[(i + (if s > 0 then 1 else 0)) % 3 + 1]
			for e, d in { 2, 1.3, 0.6 } do z:pret(k, V3(x, y - 0.62 * e, 0), V3(d, 0.64, 0.3)) end
		end
	end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local LAS = { cien = { 0.62, 1, 15 }, rozrzut = 0.03 }
	local JABLON = { pien = S.drewno, kor = function(n) return if n >= 3 then S.lisc2 else S.sad end, owoc = "jablko", wyp = S.lisc2 }
	local DAB = { pien = S.drewno, kor = function(n) return if n >= 3 then S.lisc2 else S.lisc end, wyp = S.lisc2 }
	b("jablon", function(z) C.drzewo(z, "zwykle", JABLON) end, LAS)
	b("dab", function(z) C.drzewo(z, "zwykle", DAB) end, LAS)
	b("choinka", function(z) C.drzewo(z, "igla", { pien = S.drewno, kor = function(n) return if n >= 4 then S.igla2 else S.igla end, wyp = S.igla2 }) end, LAS)
	b("wisnia", function(z) C.drzewo(z, "kula", { pien = S.drewno, kor = function(n) return if n >= 2 then S.wisnia2 else S.wisnia end, kwiat = BIEL, srodek = ZOLTY, pas = 4, wyp = S.wisnia2 }) end, { cien = { 0.8, 1, 12 }, rozrzut = 0.03 })
	local DALEKO = { cien = LAS.cien, rozrzut = 0.03 } -- za ścianami: bez wypustek
	b("dab_d", function(z) C.drzewo(z, "zwykle", { pien = S.drewno, kor = DAB.kor }) end, DALEKO)
	b("choinka_d", function(z) C.drzewo(z, "igla", { pien = S.drewno, kor = function(n) return if n >= 4 then S.igla2 else S.igla end }) end, DALEKO)
	b("krzak", function(z)
		C.krzak(z, S.lisc, S.lisc2, 2)
		for e = 0, 1 do C.kwiatek(z, PLATKI[e + 1], ZOLTY, CF() * KAT(0, e * pi, 0) * CF(0.4, 0.3, -4)) end
	end, { cien = { 0.72, 1, 2.6 }, rozrzut = 0.03 })
	for i, k in { S.biel, S.roz, S.zloto } do b("kwiat" .. i, function(z) C.wysoki_kwiat(z, S.lisc, k, if i == 3 then S.czerw else S.zloto) end, { cien = { 0.8, 1, 1.5 } }) end
	b("trawka", function(z) z:krzyz("kepa1", 0, 0, 0, 0, 0.6) end, c.PLASKO)
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, { cien = { 0.88, 1, 7 }, rozrzut = 0.04 }) end
	b("wiatrak", wiatrak, { cien = { 0.8, 1, 10 } })
	b("skrzydla", skrzydla, c.PLASKO)
	b("stodola", stodola, { cien = { 0.8, 1, 8 } })
	b("owca", owca, { cien = { 0.85, 1, 2 }, rozrzut = 0 })
	b("siano", function(z) siano(z) end, { cien = { 0.8, 1, 2 }, rozrzut = 0 })
	b("stos", function(z) siano(z, true) end, { cien = { 0.8, 1, 3 }, rozrzut = 0 })
	b("olbrzym", olbrzym, { cien = { 0.62, 1, 22 }, rozrzut = 0.03 })
	local sila = "POWER " .. require(script.Parent.Parent.Liczby).skrot(c.wpis.sila)
	b("szyld", function(z) szyld(z, string.upper(c.wpis.nazwa), sila) end, { cien = c.PLASKO.cien, dno = true })
end
local D1, D2, G1, G2 = { 1.6, 5.6, 6.4, 16 }, { 1.6, 7.9, 6.6, 18.5 }, RGB(126, 210, 94), RGB(108, 194, 84) -- zasłony drzew, barwy pagórków
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	-- wejście z placu
	for _, x in { -1, 1 } do daj("olbrzym", x * 33, ZW, { kat = if x > 0 then pi else 0, cien = 6, wys = { 2, 12, 11, 28 } }) end
	local sz = k.daj("szyld", SZYLD)
	Swiat.zaslona(sz.cz, { { V3(-20, 13, ZW - 1.5 + zl), V3(20, 24, ZW + 1.5 + zl) } })

	-- wiatrak i stodoła przy dalekich rogach murawy
	local wi = CF(-39, 0, -36.5) * KAT(0, pi + 0.62, 0)
	local os = wi * CF(0, 16.15, -5.1)
	local wieza, skrzydla = k.daj("wiatrak", wi, 0.85), k.daj("skrzydla", os, 0.85)
	c.rusza(skrzydla, function(t) return os * KAT(0, 0, t * 0.5) end)
	local cz = table.clone(wieza.cz)
	table.move(skrzydla.cz, 1, #skrzydla.cz, #cz + 1, cz)
	Swiat.zaslona(cz, { { wi.Position + V3(-5, 0, zl - 5), wi.Position + V3(5, 24, zl + 5) } })
	c.cien(-39, -36.5, 4, 4, 5, 0.42)
	local sto = CF(45.5, 0, -37.5) * KAT(0, pi - 0.5, 0)
	Swiat.zaslona(k.daj("stodola", sto).cz, { { sto.Position + V3(-11, 0, zl - 10), sto.Position + V3(11, 18, zl + 10) } })
	c.cien(45.5, -37.5, 8, 6, 5, 0.42)

	-- tarasy, a na nich drzewa, owce i kwiaty (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), q[3] + q[1] * 2 * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, q[3]) * KAT(0, if q[1] < 0 then pi else 0, 0))
		c.cien(q[1] * 58, q[3], 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 2, 0, "jablon", 1 }, { 1, 7.5, -4.5, "dab", 0.8 }, { 1, -5, -3, "jablon", 0.62 }, { 2, 4, -2.5, "dab", 1 }, { 2, -2, 3, "jablon", 0.8 }, { 2, 7.5, 4, "choinka", 0.8 }, { 3, 6.5, 0.5, "jablon", 0.9 },
		{ 4, 4, -2.5, "jablon", 1 }, { 4, -2, 3, "wisnia", 0.75 }, { 5, 2, 0, "dab", 1 }, { 5, 7.5, 4.5, "jablon", 0.8 }, { 5, -5, -3, "jablon", 0.62 }, { 6, 6.5, 0.5, "dab", 0.9 },
	} do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		daj(q[4], x, z, { y = y, sk = q[5], kat = i * pi / 2, wys = if q[4] == "wisnia" then D2 else D1 })
	end
	for i, q in { { 1, -3, 5 }, { 2, 0, -5.4 }, { 3, -1, -3 }, { 4, -6, -4.6 }, { 5, -3, 5 }, { 6, 1, -4 } } do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		daj("owca", x, z, { y = y, sk = 1.15, kat = i * 2.1, cien = if y == 0 then 1.8 else nil, male = true })
	end

	-- przy drodze do bramki i przy wejściu: siano, krzaki, owce
	for _, x in { -1, 1 } do
		daj("stos", x * 41, 60, { sk = 1.1, kat = x * 0.4, cien = 3 })
		daj("siano", x * 37, 51.5, { kat = x * 1.2, cien = 2, male = true })
		daj("siano", x * 35.6, -28.6, { sk = 1.1, kat = x * 1.0, cien = 2, male = true })
		for i, q in { { 31.8, 55.4, 0.6 }, { 31, -31.4, 0.55 }, { 70, -20, 1 }, { 57, -50, 0.8 }, { 70.6, -50, 0.9 } } do daj("krzak", x * q[1], q[2], { sk = q[3], kat = i * pi / 2, cien = 2.8 }) end
		daj("jablon", x * 32.6, -47.6, { sk = 0.72, kat = x, cien = 4, wys = D1 })
		daj("choinka", x * 69, -40, { sk = 0.95, cien = 4, wys = D1 })
		for i = 0, 11 do -- kwiaty i trawa między płotem a trybuną
			local z = -26 + i * 6.7 + 1.5 * los(i, x, 3)
			if i % 3 == 0 then daj("kwiat" .. (i // 3 + (if x > 0 then 1 else 0)) % 3 + 1, x * 28.9, z, { kat = -x * pi / 2, male = true }) else daj("trawka", x * 28.8, z, { sk = 1 + 0.5 * los(i, x, 4), kat = i, male = true }) end
		end
		for i, q in { { 30.6, 66 }, { 35.4, 47.6 }, { 41.4, -24 }, { 31, -36 }, { 28.8, -41 } } do daj("kwiat" .. (i % 3 + 1), x * q[1], q[2], { sk = 1.2, kat = if q[2] > 40 then pi else -x * 0.5, male = true }) end
	end

	-- za ścianami pagórki z drzewami, wszystko wystaje z morza chmur
	local DAL = { { -118, 44, 44, 17, G1 }, { -122, -22, 46, 21, G2 }, { 116, 32, 46, 19, G2 }, { 122, -30, 44, 16, G1 }, { -205, 24, 84, 40, RGB(116, 200, 116) }, { 212, 4, 88, 42, RGB(132, 208, 110) }, { -310, -70, 120, 58, RGB(128, 204, 170) }, { 316, 50, 120, 56, RGB(138, 208, 178) } }
	c.C.pagorki(c, DAL)
	for i, q in { { -112, 17.5, 44, 1.3 }, { -122, 21.5, -22, 1.4 }, { -100, 5, 14, 1.3 }, { 114, 19.5, 32, 1.3 }, { 120, 16.5, -30, 1.4 }, { 100, 5, 4, 1.3 } } do
		k.daj(if i % 2 == 1 then "dab_d" else "choinka_d", CF(q[1], q[2], q[3]) * KAT(0, i * pi / 2, 0), q[4])
	end
	c.C.chmury(c, { { -150, 52, 40, 2.6 }, { 148, 60, -30, 2.8 }, { -90, 70, -150, 2.6 }, { 104, 58, -170, 2.4 }, { -250, 84, -60, 4 }, { 260, 90, 60, 4 } }, RGB(255, 255, 255))
end
return st
