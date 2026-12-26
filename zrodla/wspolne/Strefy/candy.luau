--!optimize 2
-- PAS 3, CANDY Z KLOCKÓW. Z daleka poznaje się go po tęczy, która stoi nad końcem pasa jak brama; w lewym dalekim rogu jest zamek z tortu, a pilnują go dwa kocie pierniczki.
-- Wejście to dwa łuki z laskami w pasy, a nad szyldem wielki pączek i babeczki. Różowa jest tylko murawa: ziemia i doły są fioletowe, płot, wata i galaretki miętowe, a ławki z piernika.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasCandy")), "rbxassetid://136337300542388", "rbxassetid://86469630213124", "rbxassetid://87831881800761")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local POSYPKA = { "zloto", "niebo", "biel", "mieta" }
local function kostka(z, skora, p, r) -- mały klocek bez spodu z całych pól skóry: 10 trójkątów (z:pret ma 25–40)
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	C.pudlo(z, { bok = n, gora = n }, p.X - r.X / 2, p.X + r.X / 2, p.Y - r.Y / 2, p.Y + r.Y / 2, p.Z - r.Z / 2, p.Z + r.Z / 2)
end

local st = {
	Mi = Mi, ziemia = RGB(170, 144, 232), cien = RGB(110, 40, 92), linie = RGB(255, 253, 250), biel = S.biel, flaga = S.jagoda,
	odmiany = { ziemia = { "ziemia1", "ziemia1", "ziemia1", "ziemia2", "ziemia2", "posypka" }, plac = { "droga" } },
	trybuna = { S.piernik, S.wafel },
	sciezka = { S.malina, S.roz }, szyld = { y = 13.2, z = -3, rama = S.lila, rama2 = S.zloto },
}
local ZX, ZZ = -51 - 0.7 * DX, -34 -- tu stoi zamek
function st.pole(x, z) -- przed tortem plac z płytek lukrowych
	return if (x - ZX - 5) ^ 2 + (z - ZZ - 4) ^ 2 < 19 ^ 2 and x < -31 - DX then "plac" else "ziemia"
end
function st.slupek(z, q, i) -- cukrowa laska z żelkiem
	kostka(z, "biel", V3(0, 0.95, q), V3(0.8, 1.9, 0.8))
	kostka(z, if i % 2 == 0 then "malina" else "zloto", V3(0, 2.2, q), V3(1, 0.6, 1))
end
function st.przeslo(z, q, dl) kostka(z, "mieta", V3(0, 1.2, q), V3(0.5, 0.75, dl - 0.8)) end

---------------------------------------------------------------- ściana i wieżyczka: jagodowy biszkopt, z góry spływa lukier schodkami
local LUKIER = { { 6, 3, 3, 6, 9, 6, 3, 6, 3 }, { 3, 6, 6, 3, 3, 9, 6, 3, 6 } } -- ile płytek w dół spływa w kolumnie
function st.mur(z, i)
	z:bryla(function(x, y)
		if y < 3 then return S.jagoda end
		if y > 15 - LUKIER[i][floor(x + 4) + 1] then return S.biel end
		return S.taras
	end, -4, 5, 0, 15, 0, 1, { wzdluz = "x", gladki = true })
	for e, x in { -2.5, 2 } do -- galaretki na szczycie
		local k = ({ S.mieta, S.zloto, S.lila, S.niebo })[(e + 2 * i) % 4 + 1]
		z:pret(k, V3(x * 2, 11.9, 1), V3(2.2, 1.3, 1.8)):pret(k, V3(x * 2, 12.8, 1), V3(1.4, 0.5, 1.2))
	end
end
function st.wieza(z) -- laska cukrowa z wielką galaretką
	z:bryla(function(x, y, w)
		local r = max(abs(x), abs(w))
		if y < 3 then return S.jagoda end
		if y < 18 then return if r < 2 and abs(x) + abs(w) < 3 then (if floor(y / 3) % 2 == 1 then S.biel else S.malina) else nil end
		return if y < 19 or r < 1 or (y < 25 and abs(x) + abs(w) < 3) then (if y < 19 then S.biel else S.mieta) else nil
	end, -2, 2, 0, 27, -2, 2, { gladki = true })
end

---------------------------------------------------------------- łuk wejściowy: laski w pasy, na nich barki z polewy, nad szyldem pączek z dziurką, po bokach babeczki
local function warstwa(z, kol, x0, x1, y0, h, gl, gladki) -- rząd klocków wzdłuż X (studa), najwyżej po 4 study
	local n = max(1, math.round((x1 - x0) / 4))
	local d = (x1 - x0) / n
	for i = 0, n - 1 do z:klocek(kol, (x0 + d * i) / 2, y0 / 0.75, -gl / 4, d / 2, h / 0.75, gl / 2, gladki) end
end
local function babeczka(z, y, sk, x) -- wys. 7 × sk
	x = x or 0
	local function w(kol, r, y0, h, gladki) z:walec(kol, x / 2 - 0.5, (y + y0 * sk) / 0.75, -0.5, h * sk / 0.75, r * sk, gladki) end
	w(S.jagoda, 1.9, 0, 1.0, true)
	w(S.lila, 2.25, 1.0, 1.0, true)
	w(S.mieta, 2.9, 2.0, 1.3, true)
	w(S.biel, 2.3, 3.3, 1.1, true)
	w(S.mieta, 1.5, 4.4, 1.0, true)
	z:pret(S.malina, V3(x, y + 6.0 * sk, 0), V3(1.4, 1.3, 1.4) * sk):pret(S.limonka, V3(x + 0.2 * sk, y + 6.9 * sk, 0), V3(0.35, 0.7, 0.35) * sk)
end
function st.brama(z)
	for _, x in { -6.7, 6.7 } do
		z:pret(S.jagoda, V3(x, 0.65, 0), V3(5, 1.3, 5))
		for i = 0, 3 do z:pret(if i % 2 == 0 then S.biel else S.malina, V3(x, 2.15 + 1.7 * i, 0), V3(4, 1.7, 4)) end
	end
	-- barki z pączka: polewa z kapiącym brzegiem i posypką, ciasto od środka
	local Y, R, r = 8.1, 10.4, 4.0
	for i = 0, 2 do
		local m = (i + 0.4) * 2.25
		local xo, xi = sqrt(R * R - m * m), if m < r then sqrt(r * r - m * m) else 0
		if xi == 0 then
			warstwa(z, S.malina, -xo, xo, Y + 2.25 * i, 2.25, 5, true)
		else
			for _, s in { -1, 1 } do
				warstwa(z, S.malina, min(s * (xi + 1), s * xo), max(s * (xi + 1), s * xo), Y + 2.25 * i, 2.25, 5, true)
				z:pret(S.wafel, V3(s * (xi + 0.5), Y + 2.25 * i + 1.12, 0), V3(1, 2.25, 4.2))
			end
		end
	end
	for _, s in { -1, 1 } do
		z:pret(S.wafel, V3(s * 6.7, Y - 0.35, 0), V3(5.6, 0.7, 4.6))
		for e, x in { 5.4, 7.6, 9.4 } do z:pret(S.malina, V3(s * x, Y - 0.2 - 0.3 * (e % 2), 0), V3(1.1, 0.6 + 0.6 * (e % 2), 5.2)) end
		for e, q in { { 5.6, 9.2 }, { 8.6, 9.6 }, { 7.2, 10.6 }, { 9.2, 11.6 } } do for _, w in { -1, 1 } do kostka(z, POSYPKA[e], V3(s * q[1], q[2], w * 2.55), if e % 2 == 0 then V3(0.5, 1.2, 0.4) else V3(1.2, 0.5, 0.4)) end end
		babeczka(z, 15.2, 0.85, s * 7.4)
	end
	-- nad szyldem cały pączek: ciasto, na nim z obu stron polewa
	for i = -4, 3 do
		local m, y = abs(i + 0.5) * 1.3, 20.2 + (i + 0.5) * 1.3
		local function pol(w) return if m < w then sqrt(w * w - m * m) else 0 end
		local a, b, d, e = pol(5.3), pol(1.5), pol(4.6), pol(2.1)
		for q, p in { { b, a, 2 }, { e, d, 3.2 } } do
			local x0, x1, kol, y = p[1], p[2], if q == 1 then S.wafel else S.roz, y + 0.03 * q -- spody ciasta i polewy nie leżą w jednym miejscu
			if x0 == 0 and x1 > 0 then z:pret(kol, V3(0, y, 0), V3(2 * x1, 1.3, p[3])) elseif x1 > x0 + 0.2 then for _, s in { -1, 1 } do z:pret(kol, V3(s * (x0 + x1) / 2, y, 0), V3(x1 - x0, 1.3, p[3])) end end
		end
	end
	for e, q in { { -2.9, 1.2 }, { -1.6, 3.1 }, { 1.2, 3.0 }, { 3.0, 1.8 }, { 3.3, -0.9 }, { 1.6, -2.9 }, { -0.9, -3.0 }, { -3.1, -1.4 } } do
		for _, w in { -1, 1 } do kostka(z, POSYPKA[e % 4 + 1], V3(q[1], 20.2 + q[2], w * 1.7), if e % 2 == 0 then V3(0.5, 1.2, 0.4) else V3(1.2, 0.5, 0.4)) end
	end
end

---------------------------------------------------------------- tarasy z lukru: te same trzy kawałki co na łące (36 × 28 studów)
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 1.5, 0.5, 6.5, 4 }, { -4.5, -3, 2.6, 1 } },
	{ { 4, -2.5, 4.6, 4 }, { -2.5, 2.8, 4.2, 2 } },
	{ { 6.5, 0, 4.5, 3 }, { -5, 2, 2.4, 1 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do h = max(h, floor(q[4] * min(1, 1.35 * (1 - max(abs(x - q[1]), abs(z - q[2]), 0.72 * (abs(x - q[1]) + abs(z - q[2]))) / q[3])) + 0.75)) end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e < n then (if e == 0 then S.taras2 elseif e == 1 then S.taras else S.wata_m) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- słodycze
local function wata(z, kor, czub) -- drzewko z waty na patyku w pasy, wys. 18
	for i = 0, 2 do z:klocek(if i % 2 == 0 then S.biel else S.malina, -0.5, 3 * i, -0.5, 1, 3, 1, true) end
	local PROM = { 5, 9, 11, 8 }
	z:bryla(function(x, y, q)
		local n = floor((y - 9) / 3) + 1
		return if x * x + q * q < PROM[n] then (if n > 3 then czub else kor) else nil
	end, -3, 3, 9, 21, -3, 3, { gladki = true })
	z:klocek(czub, -1, 21, -1, 2, 3, 2)
	for e, q in { { -5.6, 11.6, -2.4 }, { 5.8, 13, 1.6 }, { 1.4, 12.2, -6 } } do z:pret(if e == 2 then czub else kor, V3(q[1], q[2], q[3]), V3(3, 2.6, 3)) end -- kłębki
end
local function lody(z, a, b) -- wafelek i dwie gałki, wys. 16.5
	z:bryla(function(x, y, q)
		local r, m = max(abs(x), abs(q)), abs(x) + abs(q)
		if y < 9 then return if r < (if y < 6 then 1 else 2) then S.wafel else nil end
		if y < 10 then return if r < 2 then S.piernik else nil end
		if y < 16 then return if r < 3 and m < 4.5 then (if y < 13 or m < 4 then a else nil) else nil end
		return if y < 21 and r < 2 and (y < 19 or m < 2) then b else nil
	end, -3, 3, 0, 21, -3, 3, { gladki = true })
	z:pret(S.malina, V3(0, 16.5, 0), V3(1.6, 1.6, 1.6)):pret(S.wafel, V3(2.2, 16, 0.6), V3(0.7, 4.5, 0.7), KAT(0, 0, -0.35))
end
local function lizak(z, obraz) -- wys. 11.5, tarcza w ±Z
	for i = 0, 2 do z:pret(S.biel, V3(0, 0.8 + 1.6 * i, 0), V3(0.7, 1.6, 0.7)) end
	z:wytlocz(obraz, CF(0, 4, 0), 1.3)
end
local function galaretka(z, k) -- z formy: trzy stopnie, na czubku śmietana z wisienką, wys. 5.4
	kostka(z, "krem", V3(0, 0.2, 0), V3(7, 0.4, 7))
	kostka(z, k, V3(0, 1.3, 0), V3(5.8, 1.8, 5.8))
	kostka(z, k, V3(0, 2.9, 0), V3(4.4, 1.4, 4.4))
	kostka(z, "biel", V3(0, 3.95, 0), V3(2.8, 0.7, 2.8))
	kostka(z, "malina", V3(0, 4.8, 0), V3(1.1, 1.1, 1.1))
	for _, x in { -1, 1 } do kostka(z, "biel", V3(x * 1.7, 3.3, 0.6 * x), V3(1, 0.8, 1.2)) end
end
local ZELKI = { "mieta", "zloto", "roz", "niebo", "pomar" }
local function mis(z, n) -- żelek, przód w −Z, wys. 4.6; n: skóra
	kostka(z, n, V3(0, 1.6, 0), V3(2.2, 2.2, 1.6))
	kostka(z, n, V3(0, 1.5, -0.85), V3(1.3, 1.4, 0.4))
	kostka(z, n, V3(0, 3.4, 0), V3(1.9, 1.6, 1.6))
	kostka(z, n, V3(0, 3.15, -0.95), V3(0.9, 0.7, 0.5))
	for _, x in { -1, 1 } do
		kostka(z, n, V3(x * 0.8, 4.3, 0), V3(0.7, 0.7, 0.8))
		kostka(z, n, V3(x * 1.25, 2.1, -0.5), V3(0.8, 0.8, 1.6))
		kostka(z, n, V3(x * 0.8, 0.45, -0.5), V3(1, 0.9, 2.2))
	end
end
local function zelka(z, n)
	kostka(z, n, V3(0, 0.9, 0), V3(2.4, 1.8, 2.4))
	kostka(z, n, V3(0, 1.95, 0), V3(1.6, 0.4, 1.6))
end
local function makaronik(z, k)
	z:walec(k, -0.5, 0, -0.5, 1.4, 2.2, true):walec(S.krem, -0.5, 1.4, -0.5, 0.8, 1.9, true):walec(k, -0.5, 2.2, -0.5, 1.6, 2.2, true)
end
local function cukierek(z, a, b)
	z:pret(a, V3(0, 1.1, 0), V3(1.6, 2.2, 2.2))
	for _, s in { -1, 1 } do z:pret(b, V3(s * 1.15, 1.1, 0), V3(0.7, 2.1, 2.1)):pret(b, V3(s * 1.85, 1.1, 0), V3(0.7, 0.7, 0.7)):pret(a, V3(s * 2.6, 1.1, 0), V3(0.8, 1.8, 1.4)) end
end

---------------------------------------------------------------- znaki pasa: zamek z tortu, tęcza, latające wyspy
local function kapie(x, q, od) return od - 3 * floor(1 + 1.99 * los(floor(x), floor(q), 7)) end -- dokąd spływa lukier w tej kolumnie
local function zamek(z) -- 28 × 20 u dołu, wys. 25, przód w −Z
	local function pietro(a, b, sciete, y0, y1, kol, luk)
		z:bryla(function(x, y, q)
			if abs(x) > a or abs(q) > b or abs(x) + abs(q) > a + b - sciete then return nil end
			return if y > y1 - 3 or y > kapie(x, q, y1) then luk else kol
		end, -a, a, y0, y1, -b, b, { gladki = true })
	end
	pietro(7, 5, 2, 0, 3, S.jagoda, S.jagoda)
	pietro(6, 4, 1.5, 3, 12, S.krem, S.malina)
	pietro(4, 3, 1, 12, 18, S.roz, S.biel)
	pietro(2, 2, 0.5, 18, 21, S.lila, S.lila)
	z:bryla(function(x, y, q) return if y < 24 then (if abs(x) + abs(q) < 5 then S.mieta else nil) elseif max(abs(x), abs(q)) < (if y < 27 then 2 else 1) then S.mieta else nil end, -3, 3, 21, 30, -3, 3) -- kopuła
	z:pret(S.zloto, V3(0, 23.6, 0), V3(2.4, 2.2, 2.4)):pret(S.zloto, V3(0, 25, 0), V3(1.4, 0.6, 1.4))
	z:wytlocz("brama_tortu", CF(0, 2.25, -8), 1):wytlocz("lapa", CF(0, 9.5, -6), 1)
	for _, x in { -1, 1 } do z:wytlocz("okno", CF(x * 7.8, 4.4, -8), 0.9) end
end
local function wieza_boczna(z) -- laska w pasy z lodowym dachem, wys. 26
	z:bryla(function(x, y, q)
		local r, m = max(abs(x), abs(q)), abs(x) + abs(q)
		if y < 3 then return S.jagoda end
		if y < 21 then return if m < 3 then (if floor(y / 3) % 2 == 1 then S.biel else S.malina) else nil end
		if y < 24 then return S.lila end
		return if y < 27 then (if m < 3 then S.mieta else nil) elseif r < 1 then S.mieta else nil
	end, -2, 2, 0, 33, -2, 2, { gladki = function(k) return k ~= S.mieta end })
	z:pret(S.zloto, V3(0, 25.4, 0), V3(1.4, 1.4, 1.4))
end
local TECZA = { S.malina, S.pomar, S.zloto, S.limonka, S.niebo, S.jagoda }
local function tecza(z) -- promień 17 pól, środek w zerze, tylko góra; stawiana dużo większa, rozciągnięta na boki (na ziemi od 74 do 112 studów od środka)
	z:bryla(function(x, y)
		local h = (floor(y / 3) + 0.5) * 1.125
		local r = 17 - sqrt(x * x + h * h)
		return if r > 0 and r < 5.7 then TECZA[floor(r / 0.95) + 1] else nil
	end, -17, 17, 0, 48, -1, 1, { gladki = true, wzdluz = "x" })
end
local function wyspa(z) -- 20 × 16, wierzch na y = 0
	z:bryla(function(x, y, q)
		local n = floor(-y / 3)
		local r = 5.2 - 1.15 * n + 0.5 * sin(floor(x) * 1.7 + floor(q))
		if x * x + q * q * 1.5 > r * r then return nil end
		if n == 0 then return S.mieta end
		return if n == 1 then S.krem else (if n % 2 == 0 then S.taras2 else S.jagoda)
	end, -6, 6, -18, 0, -5, 5, { gladki = true })
end
local function krzyzyk(z) z:pret(S.biel, V3(), V3(3, 1, 1)):pret(S.biel, V3(0, 1, 0), V3(1, 1, 1)):pret(S.biel, V3(0, -1, 0), V3(1, 1, 1)) end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local LAS, SLODKIE = { cien = { 0.68, 1, 13 }, rozrzut = 0.03 }, { cien = { 0.82, 1, 3 }, rozrzut = 0.03 }
	for _, n in { "r", "n", "l", "m" } do b("wata_" .. n, function(z) wata(z, S["wata_" .. n], S["puch_" .. n]) end, LAS) end
	b("lody1", function(z) lody(z, S.roz, S.krem) end, LAS)
	b("lody2", function(z) lody(z, S.mieta, S.piernik) end, LAS)
	for _, n in { "r", "n", "l" } do b("lizak_" .. n, function(z) lizak(z, "lizak_" .. n) end, { cien = { 0.8, 1, 5 } }) end
	for i, n in { "roz", "zloto", "lila" } do b("galaretka" .. i, function(z) galaretka(z, n) end, SLODKIE) end
	for i, n in ZELKI do
		b("mis" .. i, function(z) mis(z, n) end, SLODKIE)
		b("zelka" .. i, function(z) zelka(z, n) end, SLODKIE)
	end
	b("makaronik1", function(z) makaronik(z, S.mieta) end, SLODKIE)
	b("makaronik2", function(z) makaronik(z, S.roz) end, SLODKIE)
	b("cukierek1", function(z) cukierek(z, S.malina, S.biel) end, SLODKIE)
	b("cukierek2", function(z) cukierek(z, S.niebo, S.krem) end, SLODKIE)
	b("babeczka", function(z) babeczka(z, 0, 1) end, SLODKIE)
	b("piernik", function(z) z:wytlocz("piernik_kot", CF(), 1.6) end, { cien = { 0.85, 1, 4 } })
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, { cien = { 0.86, 1, 7 }, rozrzut = 0.04 }) end
	b("zamek", zamek, { cien = { 0.8, 1, 9 }, rozrzut = 0.03 })
	b("wiezaBok", wieza_boczna, { cien = { 0.8, 1, 9 }, rozrzut = 0.03 })
	b("tecza", tecza, { cien = { 0.92, 1, 14 }, rozrzut = 0.05, wyp = "rys" })
	b("wyspa", wyspa, { cien = { 1, 1, 1 }, spod = 0.8, dno = true })
	b("krzyzyk", krzyzyk, { cien = { 1, 1, 1 }, zGory = true, dno = true })
end
local W1, L1 = { 1.2, 6.5, 6.8, 18 }, { 1, 4, 3.8, 11.5 } -- zasłony: drzewko, lizak
local G1, G2 = { "lila" }, { "taras" } -- skóry pagórków
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function zel(co, x, z, sk, i, y, kat) -- żelek w jednej z pięciu barw
		daj(co .. i % 5 + 1, x, z, { sk = sk, y = y, kat = kat or i * 1.3, cien = if y then nil else 2, male = true })
	end
	local function galaretka(x, z, sk, i) daj("galaretka" .. (i % 3 + 1), x, z, { sk = sk, kat = i * 0.7, cien = 3 }) end
	local function lizak(n, x, z, sk, kat, y) daj("lizak_" .. n, x, z, { sk = sk, y = y, kat = kat, cien = if y then nil else 1.6, wys = L1 }) end

	-- zamek z tortu: znak pasa, stoi w lewym dalekim rogu przodem do boiska (droga na następny pas idzie po bokach bramki); pilnują go dwa pierniczki
	local zam = CF(ZX, 0, ZZ) * KAT(0, math.atan2(ZX, ZZ - 14), 0)
	Swiat.zaslona(k.daj("zamek", zam, 1.1).cz, { { V3(ZX - 16, 0, ZZ - 16 + zl), V3(ZX + 16, 14, ZZ + 16 + zl) }, { V3(ZX - 9, 14, ZZ - 9 + zl), V3(ZX + 9, 27, ZZ + 9 + zl) } })
	c.cien(ZX, ZZ, 12, 12, 6, 0.42)
	for _, x in { -1, 1 } do
		local p = (zam * CF(9 * x, 0, -13)).Position
		daj("piernik", p.X, p.Z, { sk = 1.15, kat = math.atan2(p.X, p.Z - 14) + 0.2 * x, cien = 3.2, wys = { 3.8, 9, 0, 9 } })
	end
	-- prawy daleki róg: dwie wieże z lasek w pasy, przy nich lody, lizaki i wata
	for _, q in { { 63, -44, 1.05 }, { 47, -48, 0.85 } } do daj("wiezaBok", C.bok(q[1]), q[2], { sk = q[3], cien = 5, wys = { 4, 25, 0, 25 } }) end
	daj("lody1", C.bok(55), -35, { sk = 1.05, cien = 4, kat = 1, wys = W1 })
	daj("wata_r", 66, -26, { sk = 1.1, cien = 4, kat = 0.8, wys = W1 })
	daj("wata_m", C.bok(38), -45.5, { sk = 0.95, cien = 4, wys = W1 })
	lizak("n", C.bok(46), -33, 1.15, pi + 0.5)
	lizak("l", C.bok(57), -51, 1.3, pi + 0.4)
	for i, q in { { 40.5, -37, 1.05 }, { 62, -34, 1.1 } } do galaretka(C.bok(q[1]), q[2], q[3], i) end
	for i, q in { { 51, -41, 1.3 }, { 43, -27, 1.1 }, { 69, -36, 1.4 }, { -34, -20, 1.2 }, { -68, -49, 1.3 }, { -70, -17, 1.2 } } do zel("mis", math.sign(q[1]) * C.bok(abs(q[1])), q[2], q[3], i, nil, pi + (if q[1] > 0 then 0.6 else -0.6)) end
	for _, x in { -1, 1 } do
		lizak(if x > 0 then "r" else "l", x * (32.6 + DX), -48.5, 1.25, pi + x * 0.35) -- po bokach drogi pod łuki
		for i, q in { { 31, -45, 1 }, { 30.8, -38.6, 0.9 } } do zel("mis", x * (q[1] + DX), q[2], q[3], i + (if x > 0 then 2 else 0), nil, pi + x * 0.45) end
		for i, q in { { 30.4, -33 }, { 34.5, -41 }, { 36, -34 } } do daj(if i % 2 == 0 then "makaronik1" else "makaronik2", x * (q[1] + DX), q[2], { sk = 0.8, cien = 1.8, male = true }) end
	end
	-- tęcza: brama z pasa na pas, nogi stoją za ścianami. Widać ją już z łąki
	k.daj("tecza", CF(0, 0, -49.5), V3(3.3, 1.1, 1.3))
	for i, q in { { -24, 18, -47, 1.1 }, { 22, 20, -46, 1.3 }, { -9, 21.5, -46, 0.9 }, { 37, 15, -46, 0.9 }, { 7, 17, -47, 1 } } do -- błyski pod tęczą
		local cf = CF(q[1], q[2], q[3])
		c.rusza(k.daj("krzyzyk", cf, q[4]), function(t) return cf * CF(0, 0.8 * sin(t * 0.9 + i * 1.7), 0) * KAT(0, t * 0.5 + i, 0) end)
	end

	-- tarasy, a na nich wata, lody, lizaki i galaretki (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * 58, C.taras(q[3]), 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 1.5, 0.5, "wata_n", 1.05 }, { 1, 7.5, -4.5, "wata_l", 0.9 }, { 1, -5, 4.6, "lizak_r", 1 }, { 2, 4, -2.5, "lody1", 1 }, { 2, -2, 3, "wata_r", 0.85 }, { 2, 7.5, 4, "wata_m", 0.9 }, { 3, 6.5, 0.5, "wata_l", 1 }, { 3, -4.5, 1.8, "lizak_n", 1.1 },
		{ 4, 4, -2.5, "wata_m", 1.05 }, { 4, -2, 3, "lody2", 0.85 }, { 5, 1.5, 0.5, "wata_r", 1.05 }, { 5, 7.5, 4.5, "wata_n", 0.9 }, { 5, -5, -4.4, "lizak_l", 1 }, { 6, 6.5, 0.5, "wata_n", 1 }, { 6, -4.5, 1.8, "lizak_r", 1.1 },
	} do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		if string.sub(q[4], 1, 5) == "lizak" then lizak(string.sub(q[4], 7), x, z, q[5], TARASY[q[1]][1] * (2.24 - 0.024 * TARASY[q[1]][3]), y) else daj(q[4], x, z, { y = y, sk = q[5], kat = i * pi / 2, wys = W1 }) end
	end
	for i, q in { { 1, -3, 5 }, { 1, 5.5, 3.5 }, { 2, 0, -5.4 }, { 3, -1, -3 }, { 4, -6, -4.6 }, { 4, 7.5, 4 }, { 5, -3, 5 }, { 5, 5, -3.5 }, { 6, 1, -4 } } do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		zel("mis", x, z, 1.5, i, y, TARASY[q[1]][1] * pi / 2)
	end

	-- przy wejściu i wzdłuż płotu: niskie słodycze
	for _, x in { -1, 1 } do
		daj("babeczka", x * (38 + DX), 62.5 + DZ, { sk = 0.9, cien = 2.4 })
		daj("cukierek" .. (if x > 0 then 1 else 2), x * (34 + DX), 52 + DZ, { sk = 1.1, kat = x * 0.5, cien = 2, male = true })
		galaretka(x * (31.8 + DX), 65.8 + DZ, 0.85, if x > 0 then 1 else 3)
		if x > 0 then galaretka(C.bok(50), -21, 1, 2) end
		for i, q in { { 45, 66.5, 1.3 }, { 31.4, 48, 0.9 }, { 34.6, 58.6, 1 } } do zel("mis", x * (q[1] + DX), q[2] + DZ, q[3], i + (if x > 0 then 1 else 3), nil, pi - x * 0.4) end
		for i = 0, 8 do -- między płotem a trybuną
			local z = T(-24 + i * 9) + 1.5 * los(i, x, 3)
			if i % 3 == 1 then daj(if i % 2 == 0 then "makaronik1" else "makaronik2", x * (28.9 + DX), z, { sk = 0.4, kat = i, male = true }) else zel("zelka", x * (28.9 + DX), z, 0.5, i) end
		end
	end

	-- dookoła: latające wyspy, dalekie pagórki, wielkie lody i lizaki za ścianami, chmury
	for i, q in { { -104, 16, 22, 1.5 }, { 108, 20, -6, 1.6 }, { -136, 32, -12, 1.4 }, { 134, 34, -36, 1.5 }, { -150, 42, -52, 2 }, { 160, 44, 44, 2 } } do
		local cf, sk = CF(q[1], q[2], q[3]), q[4]
		k.daj("wyspa", cf * KAT(0, i * pi / 2, 0), sk)
		k.daj(({ "wata_r", "wata_n", "wata_l" })[i % 3 + 1], cf * CF(-3 * sk, 0, sk), sk * 0.9)
		k.daj(({ "lizak_n", "lizak_l", "lizak_r" })[i % 3 + 1], cf * CF(4 * sk, 0, 0) * KAT(0, if q[1] > 0 then -0.9 else 0.9, 0), sk * 0.75)
	end
	c.C.pagorki(c, { { -122, 48, 46, 16, G1 }, { 122, -44, 46, 17, G2 }, { -205, 16, 88, 38, G2 }, { 212, 24, 88, 40, { "puch_n" } } })
	k.daj("lody1", CF(118, 14, 44) * KAT(0, 0.5, 0), 2.4)
	k.daj("lody2", CF(-120, 12, -28), 2.4)
	c.C.chmury(c, { { -150, 60, 40, 2.6 }, { 150, 70, -40, 2.8 }, { -92, 62, -36, 2.4 } }, RGB(250, 236, 255))
end
return st
