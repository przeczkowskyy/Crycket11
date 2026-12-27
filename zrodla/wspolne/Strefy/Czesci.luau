--!optimize 2
-- CZĘŚCI BOISKA Z KLOCKÓW, wspólne dla wszystkich stref: ziemia, murawa z liniami, płot, trybuny z kotami, ściany, szyldy, wejście pod łukami, a do wyboru drzewa,
-- krzaki, kwiaty, chmury i dalekie pagórki. Strefa (Strefy/<id>.luau) daje tylko barwy i kilka swoich brył; pełny opis pliku strefy jest na górze Boisko.luau.
-- Każdy wzór rysuje funkcja f(z), gdzie z to powierzchnia z Mieszanka.luau (z:klocek, z:bryla, z:pret, z:mozaika, z:obszar…), a S = Mi.B to barwy ze skórą z atlasu strefy.
--   C.napis("CANDY") → wiersze mozaiki;  C.szyld(z, cf, "CANDY", { m, rama, tlo, zapas }) → szerokość, wysokość (tablica w ramce, przód w −Z, środek w cf)
--   C.kwiatek(z, barwa, środek, cf, m), C.drzewo(z, "zwykle" | "igla" | "kula", op), C.krzak(z, dół, góra, n), C.wysoki_kwiat(z, łodyga, płatki, środek)
--   C.pudlo(z, { przod, bok, gora }, x0, x1, y0, y1, z0, z1): skrzynka z obrazków atlasu, 10 trójkątów
--   C.sciana(c, a, b, kat): prosty odcinek ściany ze wzorów mur1 i mur2;  C.chmury(c, lista, barwa), C.pagorki(c, lista)
-- Koniec świata za ostatnim pasem (ściana na z = LD.KONIEC, boki i dwie wieżyczki) stawia C.koniec; strefa może go postawić sama w st.buduj, gdy c.ostatni.
local D = require(script.Parent.Parent.BoiskoDane)
local LD = require(script.Parent.Parent.LobbyDane)
local Swiat = require(script.Parent.Parent.Swiat)
local Katalog = require(script.Parent.Parent.Katalog)
local Liczby = require(script.Parent.Parent.Liczby)
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, max, min, abs, sqrt, floor, clamp = math.pi, math.max, math.min, math.abs, math.sqrt, math.floor, math.clamp
local SZ, DL, TYL = D.SZER, D.DL, D.TYL
local PL, PR, PO = LD.PLOT, LD.PRZEJSCIE, LD.PODWORKO
local BIEL, KREM, NOC, GORA = RGB(255, 255, 255), RGB(255, 246, 222), RGB(36, 26, 88), Vector3.yAxis -- GORA jako normalna: litery dostają pełne światło z góry
local GR = 0.02 -- wysokość linii nad murawą
local TR = D.TRYBUNA
local MUR = 18 -- długość odcinka ściany (siedem na bok pasa, trochę rozciągnięte)
local C = {}
local function los(x, y, z) -- 0–1, stałe dla miejsca
	local q = math.sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453
	return q - floor(q)
end
C.los = los

---------------------------------------------------------------- miejsca ozdób: strefy były mierzone do boiska 26 × 58, a to liczy, gdzie ta sama rzecz stoi teraz
C.LD = LD
C.OD, C.DX, C.DZ = LD.OD, SZ - 26, TYL - 58 -- OD: wejście na pas; o ile boisko jest szersze (rzeczy przy płocie i trybunach) i dłuższe (rzeczy przy wejściu)
function C.T(z) return TR.z + (z - 12) * TR.sk end -- wzdłuż płotu i trybuny: rozciąga się razem z boiskiem
function C.bok(x) return x + C.DX * clamp((72 - x) / 42, 0, 1) end -- |x| rzeczy w rogach za płotem: przy płocie przesuwa się o DX, przy ścianie zostaje
C.TZ = 1 + C.DZ / 112 -- tarasy za trybunami: trzy kawałki po 28 studów i pół odstępu z obu stron rozciągają się tak samo
function C.taras(z) return z * C.TZ + C.DZ / 4 end -- środek kawałka

---------------------------------------------------------------- litery z małych klocków: 7 wysokości, kreska ma 2
local LITERY = {
	A = ".####.|##..##|##..##|######|##..##|##..##|##..##", B = "#####.|##..##|##..##|#####.|##..##|##..##|#####.", C = ".####|##...|##...|##...|##...|##...|.####",
	D = "####..|##.##.|##..##|##..##|##..##|##.##.|####..", E = "#####|##...|##...|####.|##...|##...|#####", F = "#####|##...|##...|####.|##...|##...|##...",
	G = ".#####|##....|##....|##.###|##..##|##..##|.#####", H = "##..##|##..##|##..##|######|##..##|##..##|##..##", I = "##|##|##|##|##|##|##",
	J = "...##|...##|...##|...##|...##|##.##|.###.", K = "##..##|##.##.|####..|###...|####..|##.##.|##..##", L = "##...|##...|##...|##...|##...|##...|#####",
	M = "##...##|###.###|#######|##.#.##|##...##|##...##|##...##", N = "##..##|###.##|###.##|######|##.###|##.###|##..##", O = ".####.|##..##|##..##|##..##|##..##|##..##|.####.",
	P = "#####.|##..##|##..##|#####.|##....|##....|##....", Q = ".####.|##..##|##..##|##..##|##.###|##..##|.###.#", R = "#####.|##..##|##..##|#####.|####..|##.##.|##..##",
	S = ".#####|##....|##....|.####.|....##|....##|#####.", T = "######|..##..|..##..|..##..|..##..|..##..|..##..", U = "##..##|##..##|##..##|##..##|##..##|##..##|.####.",
	V = "##..##|##..##|##..##|##..##|##..##|.####.|..##..", W = "##...##|##...##|##...##|##.#.##|#######|###.###|##...##", X = "##..##|##..##|.####.|..##..|.####.|##..##|##..##",
	Y = "##..##|##..##|##..##|.####.|..##..|..##..|..##..", Z = "######|....##|...##.|..##..|.##...|##....|######",
	["0"] = ".####.|##..##|##..##|##..##|##..##|##..##|.####.", ["1"] = ".##.|###.|.##.|.##.|.##.|.##.|####", ["2"] = ".####.|##..##|....##|.####.|##....|##....|######",
	["3"] = "#####.|....##|....##|..###.|....##|....##|#####.", ["4"] = "##..##|##..##|##..##|######|....##|....##|....##", ["5"] = "######|##....|##....|#####.|....##|....##|#####.",
	["6"] = ".####.|##....|##....|#####.|##..##|##..##|.####.", ["7"] = "######|....##|....##|...##.|..##..|..##..|..##..", ["8"] = ".####.|##..##|##..##|.####.|##..##|##..##|.####.",
	["9"] = ".####.|##..##|##..##|.#####|....##|....##|.####.", ["!"] = "##|##|##|##|##|..|##", ["&"] = ".##...|####..|####..|.##...|####.#|##.##.|.###.#", ["."] = "..|..|..|..|..|##|##", ["-"] = "....|....|....|####|....|....|....", [" "] = "...|...|...|...|...|...|...",
}
function C.napis(tekst)
	local w = { "", "", "", "", "", "", "" }
	for i = 1, #tekst do
		local j = 0
		for q in string.gmatch(LITERY[string.sub(tekst, i, i)] or LITERY["."], "[^|]+") do
			j += 1
			w[j] ..= (if i > 1 then "." else "") .. q
		end
	end
	return w
end
-- o.m: bok małego klocka litery; o.rama: barwa ze skórą; o.tlo: barwa ze skórą (deski, cegły), bez niej gładki granat; o.zapas: ile tła dookoła liter; o.szer: najmniejsza szerokość; o.bezWyp: bez wypustek u góry
function C.szyld(z, cf, tekst, o)
	local w, m = C.napis(tekst), o.m or 0.4
	local zap = o.zapas or 2.2 * m
	local x, h = max(#w[1] * m / 2 + 1.4 * zap, (o.szer or 0) / 2), 3.5 * m + zap -- połowy pola na litery
	local g = max(0.5, 1.5 * m) -- grubość ramki
	local function bryla(p, r, kol) z:pret(kol, cf * p, r, cf.Rotation) end
	bryla(V3(0, 0, 0.15), V3(2 * x + 0.1, 2 * h + 0.1, 0.9), o.tlo or o.rama)
	if not o.tlo then z:obszar("mp", cf * CF(0, -h, -0.33), 2 * x, 2 * h, NOC) end
	local n = max(1, math.round((x + g) / 2)) -- ramka z klocków po ok. 4 study
	for i = 1, n do
		local d = 2 * (x + g) / n
		for _, y in { -1, 1 } do bryla(V3(-x - g + d * (i - 0.5), y * (h + g / 2), 0), V3(d, g, 1.6), o.rama) end
		if not o.bezWyp then for _, e in { -0.25, 0.25 } do bryla(V3(-x - g + d * (i - 0.5 + e), h + g + 0.17, 0), V3(0.9, 0.34, 0.9), o.rama) end end
	end
	for _, s in { -1, 1 } do bryla(V3(s * (x + g / 2), 0, 0), V3(g, 2 * h, 1.6), o.rama) end
	local dol = cf * CF(0, -3.5 * m, -0.3)
	z:mozaika(w, { ["#"] = KREM }, dol, { m = m, gr = 0.35, boki = o.bok or RGB(120, 100, 150), n = GORA }) -- boki liter ciemne: jasne robią z ukosa drugi, przesunięty napis
	return 2 * (x + g), 2 * (h + g)
end

function C.pudlo(z, t, x0, x1, y0, y1, z0, z1, j) -- skrzynka z gotowych obrazków atlasu, po jednym na ściankę: 10 trójkątów; t: { przod, bok, gora }; spodu nie widać. Zasłonięte ścianki wolno pominąć: tyl = false, gora = false, boki = false albo 1 / −1 (tylko ta strona)
	local sx, sz, w, h, g = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0
	z:obszar(t.przod or t.bok, CF(sx, y0, z0), w, h, j)
	if t.tyl ~= false then z:obszar(t.bok, CF(sx, y0, z1) * KAT(0, pi, 0), w, h, j) end
	for _, s in { -1, 1 } do if t.boki ~= false and t.boki ~= -s then z:obszar(t.bok, CF(if s > 0 then x1 else x0, y0, sz) * KAT(0, -s * pi / 2, 0), g, h, j) end end
	if t.gora ~= false then z:obszar(t.gora or "mp", CF(sx, y1, z0) * KAT(pi / 2, 0, 0), w, g, j) end
end
local pudlo = C.pudlo

---------------------------------------------------------------- rośliny (te same co na placu)
local KWIATEK = { ".FF.", "FYYF", "FYYF", ".FF." }
function C.kwiatek(z, kol, srodek, cf, m) z:mozaika(KWIATEK, { F = kol, Y = srodek }, cf, { gr = 0.5, wyp = "Y", m = m }) end -- 2 × 2 study, przód w −Z
local OKRAGLA, KULA = { 5, 9, 9, 5, 1 }, { 5, 9, 7, 5, 1 } -- kwadrat promienia korony w polach, klocek po klocku od dołu
-- op: { pien, kor = barwa korony albo f(y) → barwa, wyp = która barwa ma wypustki, pas = ile klocków pnia (3), owoc = nazwa obrazka, kwiat = barwa, srodek }; rodzaj: "zwykle" | "igla" | "kula"
function C.drzewo(z, rodzaj, op)
	local ile, gladki = op.pas or 3, function(k) return k ~= op.wyp end -- wypustki tylko na czubku: niższe i tak zasłania korona
	local d = 3 * (ile - 3)
	z:klocek(op.pien, -1, 0, -1, 2, 1, 2, true)
	for e = 0, ile - 1 do z:klocek(op.pien, -0.75, 1 + 3 * e, -0.75, 1.5, 3, 1.5, true) end
	local function kor(y) return if type(op.kor) == "function" then op.kor((y - 8 - d) / 3) else op.kor end
	if rodzaj == "igla" then
		z:bryla(function(x, y, q)
			local r = ({ 3, 3, 2, 3, 2, 2, 1 })[floor((y - 8 - d) / 3) + 1]
			return if max(abs(x), abs(q)) < r and not (r > 1 and abs(x) > r - 1 and abs(q) > r - 1) then kor(y) else nil
		end, -3, 3, 8 + d, 27 + d, -3, 3, { gladki = gladki })
		return
	end
	local prom = if rodzaj == "kula" then KULA else OKRAGLA
	z:bryla(function(x, y, q) return if x * x + q * q > prom[floor((y - 8 - d) / 3) + 1] then nil else kor(y) end, -3, 3, 8 + d, 21 + d, -3, 3, { gladki = gladki })
	local y0 = d * 0.75
	if op.owoc then for _, p in { { -2.4, 9.4, -6 }, { 2.4, 11.4, -6 }, { 0.4, 14, -4 }, { -2, 11.2, 6 }, { 2.2, 9.2, 6 }, { -6, 11, 1 }, { 6, 9.4, -1.5 }, { -4, 14, 0 } } do pudlo(z, { bok = op.owoc, gora = op.owoc }, p[1] - 0.6, p[1] + 0.6, p[2] + y0 - 0.6, p[2] + y0 + 0.6, p[3] - 0.6, p[3] + 0.6) end end
	if op.kwiat then
		for _, q in { { 0, -2.6, 8.4 }, { 0, 0.6, 10.7 }, { 1, 2.4, 8.4 }, { 1, -0.5, 10.7 }, { 2, -2.2, 8.4 }, { 2, 0.6, 10.7 }, { 3, 1.9, 8.4 }, { 3, -0.6, 10.7 } } do
			C.kwiatek(z, op.kwiat, op.srodek, CF() * KAT(0, q[1] * pi / 2, 0) * CF(q[2], q[3] + y0, -6))
		end
	end
end
function C.krzak(z, dol, gora, n) -- n: pół szerokości w polach
	z:bryla(function(x, y, q)
		if n > 1 and abs(x) > 1 and abs(q) > 1 then return nil end
		return if y < 3 then dol elseif max(abs(x), abs(q)) < max(1, n - 1) then gora else nil
	end, -n, n, 0, if n > 1 then 6 else 4, -n, n, { gladki = function(k) return k == dol end })
end
function C.wysoki_kwiat(z, lodyga, platki, srodek) -- kwiat z klocków do pasa kotka: wys. 3
	z:pret(lodyga, V3(0, 0.7, 0), V3(0.3, 1.6, 0.3)):pret(lodyga, V3(0.55, 0.4, 0), V3(0.8, 0.35, 0.5)):pret(lodyga, V3(-0.55, 0.65, 0), V3(0.8, 0.35, 0.5))
	z:pret(platki, V3(0, 2.0, 0), V3(1.8, 0.6, 0.45)):pret(platki, V3(0, 2.6, 0), V3(0.6, 0.6, 0.45)):pret(platki, V3(0, 1.4, 0), V3(0.6, 0.6, 0.45)):pret(srodek, V3(0, 2.0, -0.02), V3(0.62, 0.62, 0.7))
end

---------------------------------------------------------------- kot z trybuny: przód w −Z, wys. 4; futro i koszulka to dwa wzory, każda barwa ma własny (obrazki k_… z boisko() w rysuj.py)
local FUTER, KOSZULEK = 6, 5
local function futro(z, i)
	local bok, ucho = "k_bok" .. i, "k_ucho" .. i
	pudlo(z, { przod = "k_buzia" .. i, bok = bok }, -1.5, 1.5, 1.3, 3.5, -1.15, 1.05)
	z:obszar(bok, CF(0, 1.3, -1.15) * KAT(-pi / 2, 0, 0) * CF(0, -2.2, 0), 3, 2.2, RGB(150, 140, 165)) -- spód głowy
	for _, x in { -1, 1 } do
		pudlo(z, { przod = ucho, bok = bok }, min(x * 0.6, x * 1.4), max(x * 0.6, x * 1.4), 3.5, 4.3, -0.35, 0.35)
		pudlo(z, { bok = bok, tyl = false }, min(x * 0.35, x * 0.95), max(x * 0.35, x * 0.95), 0, 0.45, -1.25, -0.6)
	end
end
local function koszulka(z, i)
	local bok = "k_kosz" .. i
	pudlo(z, { bok = bok, gora = false }, -0.95, 0.95, 0, 1.3, -0.65, 0.65) -- na wierzchu leży głowa
	for _, x in { -1, 1 } do pudlo(z, { bok = bok, boki = x }, min(x * 0.95, x * 1.4), max(x * 0.95, x * 1.4), 0.25, 1.1, -0.75, 0.3) end
end
local RZAD = { { x = TR.x - 1.8, y = 1.5 }, { x = TR.x + 1.7, y = 3 } } -- środek rzędu i wysokość siedzenia
local function trybuna(z, st) -- odcinek 22 studów (na mapie rozciągnięty razem z boiskiem), boisko w −X, środek w zerze między rzędami
	local q = -5.5
	for _, dl in { 4, 4, 3 } do
		z:klocek(st.trybuna[1], -1.5, 0, q, 1.5, 2, dl, true):klocek(st.trybuna[2], 0, 0, q, 1.5, 4, dl, true)
		z:klocek(st.trybuna[1], 1.5, 0, q, 0.5, 7, dl) -- oparcie z wypustkami
		q += dl
	end
end
-- co czwarty, piąty kot ma szalik (dolny rząd) albo flagę (górny); rusza nimi Kibice.luau
local REKWIZYT = { { [2] = "szalik", [6] = "szalik", [10] = "szalik" }, { [4] = "flaga", [8] = "flaga" } }
local MIEJSCA = { dal = { TR.x + 4.6, C.T(-15), 6.6, 1.1 }, blis = { TR.x + 4.6, C.T(10.5), 6.6, 1.1 }, flagi = REKWIZYT[2] } -- tabliczki: { x, z, o ile wyjeżdża w górę i w tył, y kryjówki (2.55: za oparciem) }; bliższa zajmuje 7 studów, bo zaraz dalej stoją maszty kosmosu
local INACZEJ = { pustynia = { dal = { TR.x + 2.5, C.T(-25), 11.1, -4, -1.95 }, blis = { TR.x + 4.6, C.T(0), 9.1, -4.5 }, flagi = { [8] = "flaga", [10] = "flaga" } } } -- płachty zasłaniają środki obu połówek trybuny: tabliczki wysuwają się przed nie, w przerwie i (spod ziemi) za końcem trybuny
local function skora(st, barwa) -- nazwa pola atlasu z tą barwą: jeden prostokąt na ściankę i sam zmienia się w nocy i na papierze
	for n, b in st.Mi.B do if b == barwa then return "s_" .. n .. "_2p" end end
	return "mp"
end
local function szalik(z, st) -- 3,5 studa, pasy w barwach krainy, środek w zerze
	local a, b = skora(st, st.flaga), skora(st, st.biel)
	for i = -2, 2 do
		local n = if i % 2 == 0 then a else b
		pudlo(z, { bok = n, gora = n, boki = if abs(i) == 2 then i / 2 else false }, 0.7 * i - 0.35, 0.7 * i + 0.35, -0.4, 0.4, -0.13, 0.13)
	end
end
local function flaga(z, st) -- drzewce od zera w górę, schodkowe płótno w +X (na zewnątrz kota)
	local a, b = skora(st, st.flaga), skora(st, st.biel)
	pudlo(z, { bok = b, gora = b }, -0.13, 0.13, 0, 5.6, -0.13, 0.13)
	for i, d in { 2.7, 2.7, 1.9 } do pudlo(z, { bok = if i == 2 then b else a, gora = if i == 1 then a else false, boki = 1 }, 0.13, d, 5.4 - 0.65 * i, 6.05 - 0.65 * i, -0.1, 0.1) end
end
-- tabliczki na drzewcach: przód w −Z, środek w zerze, 7,6 × 3,5; w spoczynku stoją za oparciem, więc spod trybuny ich nie widać
local LAPA = { "..WW.WW..", "..WW.WW..", "WW.....WW", "WW.WWW.WW", "..WWWWW..", ".WWWWWWW.", ".WWW.WWW." }
local SERCE = { ".##...##.", "####.####", "#########", "#########", ".#######.", "..#####..", "...###...", "....#...." }
local MEOW = { "#...#.###..##..#...#.#", "##.##.#...#..#.#...#.#", "#.#.#.#...#..#.#...#.#", "#.#.#.##..#..#.#.#.#.#", "#...#.#...#..#.#.#.#.#", "#...#.#...#..#.##.##..", "#...#.###..##..#...#.#" }
local TABLICE = { -- wzór, strona, miejsce, rysunek, bok małego klocka, które barwy
	{ "go", 1, "dal", function() return C.napis("GO!") end, 0.36, "tekst" }, { "lapka", -1, "dal", function() return LAPA end, 0.34, "lapka" },
	{ "serce", 1, "blis", function() return SERCE end, 0.32, "serce" }, { "meow", -1, "blis", function() return MEOW end, 0.31, "tekst" },
}
local function tablica(z, st, q)
	local w, m = q[4](), q[5]
	local a, b = skora(st, st.flaga), skora(st, st.biel)
	pudlo(z, { bok = a, gora = a }, -3.8, 3.8, -1.75, 1.75, -0.1, 0.3)
	z:obszar("mp", CF(0, -1.4, -0.12), 6.9, 2.8, if q[6] == "tekst" then NOC else KREM)
	pudlo(z, { bok = b, gora = false }, -0.18, 0.18, -9.5, -1.75, 0, 0.36)
	local kol = if q[6] == "tekst" then KREM elseif q[6] == "serce" then RGB(240, 62, 92) else RGB(120, 72, 190)
	-- rysunek malowany: pola tej samej barwy sklejone w prostokąty, po dwa trójkąty na każdy
	local H, W, bylo = #w, #w[1], {}
	local function pole(i, y) return i <= W and y <= H and string.sub(w[y], i, i) ~= "." and not bylo[i + 100 * y] end
	for y = 1, H do
		for i = 1, W do
			if not pole(i, y) then continue end
			local e, g = i, y
			while pole(e + 1, y) do e += 1 end
			while true do
				local pelny = true
				for x = i, e do if not pole(x, g + 1) then pelny = false end end
				if not pelny then break end
				g += 1
			end
			for x = i, e do for v = y, g do bylo[x + 100 * v] = true end end
			z:obszar("mp", CF((W / 2 - (i - 1 + e) / 2) * m, (H / 2 - g) * m, -0.14), (e - i + 1) * m, (g - y + 1) * m, kol) -- patrzący ma +X po lewej
		end
	end
end
local function trybuny(c)
	local k, s = c.k, c.s
	local gdzie = INACZEJ[s.strefa] or MIEJSCA
	Swiat.drobne(k.zbierz(function()
		for _, x in { -1, 1 } do
			for rz, r in RZAD do
				for i = 1, 11 do
					local nr = #s.kibice + 1
					local z = TR.z - 0.2 + ((i - 6) * 5.8 + 2.9 * (rz - 1.5)) * TR.sk + 0.4 * los(nr, 5, 0) -- rzędy mijają się o pół miejsca: nikt nikomu nie zasłania i każdy ma gdzie się obrócić
					local cf = CF(x * r.x, r.y, z) * KAT(0, x * pi / 2, 0)
					local sk = 0.9 + 0.12 * los(nr, 8, 0)
					local cz = k.daj("kibic" .. (nr * 5) % FUTER + 1, cf, sk).cz
					table.insert(cz, k.daj("koszulka" .. nr % KOSZULEK + 1, cf, sk).cz[1])
					local rek = (if rz == 2 then gdzie.flagi else REKWIZYT[1])[i]
					if rek then table.insert(cz, k.daj("kib_" .. rek, cf).cz[1]) end
					s.kibice[nr] = { baza = cf, cz = cz, nr = nr, rzad = rz, x = cf.X, z = z, l1 = los(nr, 9, 0), l2 = los(nr, 10, 0), rek = rek }
				end
			end
		end
		for i, q in TABLICE do
			local m = gdzie[q[3]]
			local cf = CF(q[2] * m[1], m[5] or 2.55, m[2]) * KAT(0, q[2] * pi / 2, 0)
			s.tablice[i] = { baza = cf, cz = k.daj("kib_" .. q[1], cf).cz, bok = q[2], z = m[2], wys = m[3], tyl = m[4] }
		end
	end), c.zl + 12)
	for _, x in { -1, 1 } do
		for i = -1, 1 do k.daj("trybuna", CF(x * TR.x, 0, TR.z + 22 * TR.sk * i) * KAT(0, if x < 0 then pi else 0, 0), V3(1, 1, TR.sk)) end
		c.cien(x * (TR.x + 0.4), TR.z, 3, 33 * TR.sk, 4, 0.4)
	end
end

---------------------------------------------------------------- murawa i linie
local function linia(z, barwa, x0, x1, z0, z1) z:gladz(barwa, x0, x1, z0, z1, GR) end
local function luk(z, barwa, r, od) -- pierścień szeroki na 1 stud, schodkami po pół studa; od: tylko z ≥ od
	for j = -2 * r, 2 * r - 1 do
		local q = (j + 0.5) / 2
		if q > (od or -r) then
			local a, b = nil, 0 -- pełne kratki w tym rzędzie, prawa połowa
			for i = 0, 2 * r do
				local d = sqrt(((i + 0.5) / 2) ^ 2 + q * q)
				if d < r and d > r - 1 then a, b = a or i / 2, (i + 1) / 2 end
			end
			if a == 0 then linia(z, barwa, -b, b, q - 0.25, q + 0.25) elseif a then linia(z, barwa, a, b, q - 0.25, q + 0.25) linia(z, barwa, -b, -a, q - 0.25, q + 0.25) end
		end
	end
end
local PASY = table.create(math.round((TYL + DL - 12) / 8), 8) -- razem TYL + DL; dwa kawałki na pas, żeby fala barw szła płynnie
table.insert(PASY, 1, 6)
table.insert(PASY, 6)
local function murawa(c)
	local k, st = c.k, c.st
	local b, zw = c.b, -DL
	for i, d in PASY do
		local n = (if i % 2 == 1 then "pasA" else "pasB")
		b(n .. d, function(z) z:sciana("y", 1, 0, -SZ / 2, SZ / 2, -d / 2, d / 2, n, SZ / 2 % 4, 0) end, c.PLASKO)
		for _, x in { -1, 1 } do k.daj(n .. d, CF(x * SZ / 2, 0, zw + d / 2) * KAT(0, if x < 0 then pi else 0, 0)) end
		zw += d
	end
	local L = st.linie
	b("linieBramki", function(z) linia(z, L, -SZ, SZ, -0.5, 0.5) luk(z, L, D.SZER_BRAMKI + 5, 0.5) end, c.PLASKO)
	b("linieSrodka", function(z) linia(z, L, -SZ, SZ, -0.5, 0.5) luk(z, L, 8) end, c.PLASKO)
	b("linieStartu", function(z) luk(z, L, 7) linia(z, L, -0.5, 0.5, -1, 1) linia(z, L, -1, -0.5, -0.5, 0.5) linia(z, L, 0.5, 1, -0.5, 0.5) end, c.PLASKO)
	b("linieBoku", function(z) linia(z, L, -0.5, 0.5, -11.125, 11.125) end, c.PLASKO)
	b("linieTylu", function(z) linia(z, L, -SZ, SZ, -0.5, 0.5) end, c.PLASKO)
	k.daj("linieBramki", CF(0, 0, -DL + 1))
	k.daj("linieSrodka", CF(0, 0, 12))
	k.daj("linieStartu", CF(D.PILKA * V3(1, 0, 1)))
	k.daj("linieTylu", CF(0, 0, TYL - 1))
	local dl = (TYL + DL - 2) / 4
	for _, x in { -1, 1 } do for i = 0, 3 do k.daj("linieBoku", CF(x * (SZ - 0.5), 0.003, -DL + 1 + dl * (i + 0.5)), V3(1, 1, dl / 22.25)) end end -- 0.003: w rogach leżą na sobie
	b("rog", function(z) -- chorągiewka w rogu murawy: drzewce i schodkowa flaga w +X
		z:pret(st.biel, V3(0, 1.6, 0), V3(0.3, 3.2, 0.3)):pret(st.flaga, V3(0, 3.35, 0), V3(0.5, 0.4, 0.5))
		for i, d in { 1.6, 1.2, 0.7 } do z:pret(st.flaga, V3(0.15 + d / 2, 3.25 - 0.42 * i, 0), V3(d, 0.42, 0.2)) end
	end)
	for _, x in { -1, 1 } do for _, q in { -DL + 1, TYL - 1 } do k.daj("rog", CF(x * (SZ - 0.5), 0, q) * KAT(0, if x > 0 then pi - 0.4 else 0.4, 0), if q > 0 then 0.75 else nil) end end
end

---------------------------------------------------------------- płot: gotowe odcinki wzdłuż Z, słupki i przęsła rysuje strefa
local function plot(c)
	local k, st, nr = c.k, c.st, c.nr
	-- p1, p2: czy na początku i na końcu odcinka stoi słupek. W każdym rogu stoi jeden, dwa w tym samym miejscu migotałyby
	local function daj(a, b, p1, p2) -- przęsła mają 5,5–7,7 studa, zależnie od długości; odcinki gasną z daleka, każdy osobno
		local cf, d = CFrame.lookAt((a + b) / 2, b), (b - a).Magnitude
		local n = max(1, math.round(d / 6.6))
		local nazwa = ("plot%d_%d%s%s"):format(n, math.round(10 * d), if p1 then "p" else "", if p2 then "k" else "")
		c.b(nazwa, function(z)
			local dl = d / n
			for i = 0, n do
				if (i > 0 or p1) and (i < n or p2) then st.slupek(z, (n / 2 - i) * dl, i) end
				if i < n then st.przeslo(z, ((n - 1) / 2 - i) * dl, dl) end
			end
		end, { cien = { 0.8, 1, 1.5 }, rozrzut = 0 })
		Swiat.drobne(k.daj(nazwa, cf).cz, (a.Z + b.Z) / 2 + c.zl)
		local wzdluzX = abs(b.X - a.X) > abs(b.Z - a.Z)
		c.cien(cf.X, cf.Z, if wzdluzX then d / 2 else 0.2, if wzdluzX then 0.2 else d / 2, 1.6, 0.3)
	end
	for _, x in { -1, 1 } do
		for i = 0, 4 do daj(V3(x * PL.x, 0, LD.OD - LD.KROK / 5 * i), V3(x * PL.x, 0, LD.OD - LD.KROK / 5 * (i + 1)), true, false) end
		daj(V3(x * PL.x, 0, PL.z1), V3(x * PL.wejscie[nr], 0, PL.z1), false, true)
		if c.ostatni then
			daj(V3(x * PL.x, 0, PL.z0), V3(x * PO.x, 0, PL.z0), false, true)
		else
			daj(V3(x * PL.x, 0, PL.z0), V3(x * (PR.x + PR.szer / 2), 0, PL.z0), false, true)
			daj(V3(x * (PR.x - PR.szer / 2), 0, PL.z0), V3(x * PO.x, 0, PL.z0), true, true)
		end
		daj(V3(x * PO.x, 0, PL.z0), V3(x * PO.x, 0, PO.z), false, false)
	end
	daj(V3(-PO.x, 0, PO.z), V3(PO.x, 0, PO.z), true, true)
end

---------------------------------------------------------------- ściany korytarza: odcinki mur1 i mur2 na przemian; gdy kamera wyjdzie za ścianę, odcinek na linii do kotka robi się przezroczysty
function C.sciana(c, a, b, kat)
	if a.Z < LD.DO and a.Z == b.Z then c.maKoniec = true end -- ściana w poprzek za pasem: strefa sama zamyka świat
	local d = b - a
	local n, wzdluzX = max(1, floor(d.Magnitude / MUR + 0.1)), abs(d.X) > abs(d.Z)
	for i = 1, n do
		local cf = CF(a + d * ((i - 0.5) / n)) * KAT(0, kat, 0)
		local cz = c.k.daj("mur" .. (i % 2 + 1), cf, V3(d.Magnitude / n / MUR, 1, 1)).cz
		local p, h = (cf * CF(0, 0, 1.4)).Position + V3(0, 0, c.zl), d.Magnitude / n / 2 + 3
		local r = V3(if wzdluzX then h else 1.8, 0, if wzdluzX then 1.8 else h)
		Swiat.zaslona(cz, { { p - r - V3(0, 1, 0), p + r + V3(0, 9.7, 0) } })
		c.cien(cf.X, cf.Z, if wzdluzX then h else 1, if wzdluzX then 1 else h, 4, 0.34)
	end
end
function C.boki(c, z0, z1) for _, x in { -1, 1 } do C.sciana(c, V3(x * LD.HX, 0, z0), V3(x * LD.HX, 0, z1), x * pi / 2) end end

---------------------------------------------------------------- wejście na pas: dwa łuki za bramką poprzedniego pasa, nad każdym nazwa i wymagana siła, z tyłu nazwa pasa, na który się wraca
local function wejscie(c)
	local k, st, wpis = c.k, c.st, c.wpis
	local z0, dalej = LD.KROK + PR.luk, Katalog.STREFY[c.nr - 1].nazwa -- łuk stoi za bramką poprzedniego pasa, czyli z tyłu tego
	c.b("brama", function(z)
		st.brama(z)
		local q = st.szyld
		local _, h = C.szyld(z, CF(0, q.y, q.z), wpis.nazwa, { m = q.m or 0.25, rama = q.rama, tlo = q.tlo, szer = q.szer })
		local _, h2 = C.szyld(z, CF(0, q.y - h / 2 - 0.9, q.z + 0.12), "POWER " .. string.upper(Liczby.skrot(wpis.sila)), { m = 0.2, rama = q.rama2 or q.rama, bezWyp = true })
		C.szyld(z, CF(0, q.y - (h2 - 0.4) / 2, -q.z) * KAT(0, pi, 0), dalej, { m = 0.25, rama = q.rama, tlo = q.tlo })
	end, { cien = { 0.86, 1, 8 }, dno = true })
	c.b("sciezka", function(z) -- 8 × 18, na środku łapki palcami w −Z
		z:gladz(st.sciezka[1], -4.3, 4.3, -9, 9, 0.02)
		z:sciana("y", 1, 0.04, -3.6, 3.6, -9, 9, "droga", 0, 1)
		for i = 0, 2 do
			for j, w in LAPA do
				local a = 1
				while a <= #w do
					local e = a
					while e < #w and string.sub(w, e + 1, e + 1) == string.sub(w, a, a) do e += 1 end
					if string.sub(w, a, a) == "W" then
						local x, q = -2.05 + (if i % 2 == 0 then 0.5 else -0.5), -7.6 + 6 * i + 0.45 * (j - 1)
						z:gladz(st.sciezka[2], x + 0.45 * (a - 1), x + 0.45 * e, q, q + 0.45, 0.055)
					end
					a = e + 1
				end
			end
		end
	end, c.PLASKO)
	for _, x in { -1, 1 } do
		local cz = k.daj("brama", CF(x * PR.x, 0, z0) * KAT(0, pi, 0)).cz -- przodem do gracza, który nadchodzi z +Z
		local p = V3(x * PR.x, 0, z0 + c.zl)
		local bryly = { { p + V3(-9, 7.6, -2.6), p + V3(9, 15, 2.6) } }
		for _, n in { -PR.noga, PR.noga } do
			table.insert(bryly, { p + V3(n - 2, -1, -2.2), p + V3(n + 2, 9, 2.2) })
			c.cien(x * PR.x + n, z0, 1.6, 1.6, 2.2, 0.36)
		end
		Swiat.zaslona(cz, bryly)
		-- ścieżka: od przerwy w płocie poprzedniego pasa, pod łukiem, na nowe boisko
		k.daj("sciezka", CF(x * PR.x, 0.02, LD.KROK - 44.5)) -- 0.02: ziemia nowego pasa leży tu na y = 0.015
		k.daj("sciezka", CF(x * PR.x, 0.02, TYL + 6.1), V3(1, 1, 0.72)) -- zaczyna się tuż za białą linią: na niej migotałaby
	end
end

---------------------------------------------------------------- zapora na końcu pasa: stoi w obu przejściach tylko wtedy, gdy następny pas jeszcze się buduje (pokazuje ją i chowa Swiat.luau, tam też jest granica)
local function zapora(c)
	local k, st = c.k, c.st
	local r = (PL.x - PO.x) / 2 - 1.85 -- skrajny słupek; razem między płotem podwórka a płotem boiska, bez wspólnych ścianek ze słupkami (migotałyby)
	c.b("zapora", function(z)
		for _, x in { -r, 0, r } do z:pret(st.biel, V3(x, 1.7, 0), V3(1, 3.4, 1)):pret(st.flaga, V3(x, 3.6, 0), V3(1.3, 0.4, 1.3)) end
		for i = 0, 7 do for e, y in { 1.1, 2.5 } do z:pret(if (i + e) % 2 == 0 then st.flaga else st.biel, V3((i - 3.5) * r / 3.8, y, -0.3), V3(r / 3.8, 0.8, 0.5)) end end
		for _, x in { -5.4, 5.4 } do z:pret(st.biel, V3(x, 4, 0.2), V3(0.6, 3, 0.6)) end
		C.szyld(z, CF(0, 6.3, 0), "LOADING", { m = 0.3, rama = st.flaga, bezWyp = true })
	end, { cien = { 0.9, 1, 2 }, rozrzut = 0 })
	c.zapora = {}
	for _, x in { -1, 1 } do
		for _, p in k.daj("zapora", CF(x * (PL.x + PO.x) / 2, 0, LD.DO + 2.6) * KAT(0, pi, 0)).cz do table.insert(c.zapora, p) end
	end
end

---------------------------------------------------------------- ziemia dookoła murawy: pola co 4 study, cień rzeczy leży na niej schodkami po 1 studzie, bez żadnych przezroczystych plam
local function cien(x, z, lista)
	local j = 1
	for _, c in lista do
		local a, b = max(0, abs(x - c[1]) - c[3]), max(0, abs(z - c[2]) - c[4])
		local d = sqrt(a * a + b * b) / c[5]
		if d < 1 then j *= 1 - c[6] * (1 - d * d * (3 - 2 * d)) end
	end
	return clamp(math.round((1 - j) / 0.42 * 4), 0, 4)
end
local function ziemia(c, z, x0, x1, z0, z1, y, brzeg) -- brzeg(x): dokąd sięga w +Z ta kolumna pól
	local st, oddech = c.st, c.Mi.oddech
	local sx, sz = (x0 + x1) / 2, (z0 + z1) / 2
	local du, dv = (SZ - sx) % 4, (TYL - sz) % 4 -- linie pól wychodzą z brzegów murawy
	for a = x0, x1 - 0.1, 4 do
		for b = z0, z1 - 0.1, 4 do
			oddech()
			local blisko = {}
			for _, q in c.cienie do if abs(q[1] - a - 2) < q[3] + q[5] + 2 and abs(q[2] - b - 2) < q[4] + q[5] + 2 then table.insert(blisko, q) end end
			local n = if #blisko > 0 then 4 else 2
			local kr = 4 / n
			local pole = {}
			for q = 0, n - 1 do
				for i = 0, n - 1 do
					local x, w = a + (i + 0.5) * kr, b + (q + 0.5) * kr
					local r = if w < z1 and (not brzeg or w < brzeg(x)) then (if st.pole then st.pole(x, w) else "ziemia") else nil
					pole[i + q * n] = if r then r .. "|" .. cien(x, w, blisko) else nil
				end
			end
			local jas = 0.96 + 0.04 * floor(los(floor((a + 8 * (floor(b / 8) % 2)) / 16), floor(b / 8), 3) * 3) / 2 -- płyty 16 × 8 studów, każda w trochę innym odcieniu
			for q = 0, n - 1 do
				for i = 0, n - 1 do
					local r = pole[i + q * n]
					if r then
						local e, g = 1, 1
						while i + e < n and pole[i + e + q * n] == r do e += 1 end
						while q + g < n do
							local ok = true
							for m = 0, e - 1 do if pole[i + m + (q + g) * n] ~= r then ok = false end end
							if not ok then break end
							g += 1
						end
						for m = 0, e - 1 do for w = 0, g - 1 do pole[i + m + (q + w) * n] = nil end end
						local nazwa, s = string.match(r, "(.+)|(%d)")
						local t = st.odmiany[nazwa]
						s = tonumber(s)
						z:sciana("y", 1, y, a + i * kr - sx, a + (i + e) * kr - sx, b + q * kr - sz, b + (q + g) * kr - sz, t[1 + floor(los(a, b, 1) * #t)], du, dv,
							RGB(255 * jas * (1 - 0.075 * s), 255 * jas * (1 - 0.06 * s), 255 * jas * (1 - 0.04 * s))) -- cień idzie w stronę fioletu
					end
				end
			end
		end
	end
end
local RZEDOW, BRZEG = 4, SZ + 48 -- ziemia obok murawy: cztery kawałki wzdłuż i po jednym z boku, trochę za ściany
local function koniecSwiata(c)
	C.sciana(c, V3(-LD.HX, 0, LD.KONIEC), V3(LD.HX, 0, LD.KONIEC), pi)
	C.boki(c, LD.KONIEC, LD.DO)
	for _, x in { -1, 1 } do c.k.daj("wieza", CF(x * (LD.HX + 1), 0, LD.KONIEC - 1)) end
end
function C.koniec(c) -- na końcu, gdy strefa podała już wszystkie cienie
	if c.ostatni and not c.maKoniec then koniecSwiata(c) end
	local ile = 0
	local function daj(x0, x1, z0, z1, y, brzeg)
		ile += 1
		c.b("ziemia" .. ile, function(z) ziemia(c, z, x0, x1, z0, z1, y, brzeg) end, c.PLASKO)
		c.k.daj("ziemia" .. ile, CF((x0 + x1) / 2, 0, (z0 + z1) / 2))
	end
	local dl = 4 * math.ceil((TYL - LD.DO) / RZEDOW / 4)
	for i = 0, RZEDOW - 1 do
		local a = LD.DO + dl * i
		local b = min(TYL, a + dl)
		daj(-BRZEG, -SZ, a, b, 0)
		daj(SZ, BRZEG, a, b, 0)
	end
	daj(-SZ, SZ, LD.DO, -DL, 0)
	local KOLUMNY = { { -BRZEG, -SZ }, { -SZ, SZ }, { SZ, BRZEG } }
	local z1 = LD.OD + 4
	local function schodki(x) return if c.nr == 1 or abs(x) > LD.HX then z1 else LD.OD + 2 * floor(los(floor(x / 2), 5, c.nr) * 3) end -- ziemia nowego pasa wchodzi schodkami na poprzedni
	local y = if c.nr == 1 then 0 else 0.015
	for _, x in KOLUMNY do daj(x[1], x[2], TYL, z1 + 2, y, schodki) end
	if c.ostatni then for _, x in KOLUMNY do daj(x[1], x[2], -82, LD.DO, 0) end end
end

---------------------------------------------------------------- dookoła: chmury i pagórki
local function chmura(z, barwa)
	z:bryla(function(x, y, q)
		for _, c in { { 0, 3, 0, 4.4, 6 }, { -4, 2, 0.4, 3.2, 4 }, { 4.2, 2, -0.3, 3.4, 4.5 } } do
			if y > 0 and ((x - c[1]) / c[4]) ^ 2 + ((y - c[2]) / c[5]) ^ 2 + ((q - c[3]) / (c[4] * 0.8)) ^ 2 < 1 then return barwa end
		end
		return nil
	end, -8, 8, 0, 10, -4, 4, { maks = 6, szer = 3, gladki = true })
end
local function pagorek(z, w, A, B) -- promień 22, wys. 18, dwie skóry na przemian (albo jedna); z daleka wypustki tylko narysowane
	z:bryla(function(x, y, q)
		local r = sqrt(x * x + q * q * 1.25) * (1 + 0.10 * math.sin(math.atan2(q, x) * 3 + w))
		if y > 3 * floor(8.4 * max(0, 1 - (r / 11) ^ 1.7) + 0.5) then return nil end
		return if floor(y / 3) % 2 == 0 then A else B or A
	end, -11, 11, 0, 24, -10, 10, { maks = 4 })
end
function C.chmury(c, lista, barwa) -- { x, y, z, skala }
	c.b("chmura", function(z) chmura(z, barwa) end, { cien = { 0.94, 1, 4 }, spod = 0.95, rozrzut = 0.02, zGory = true, dno = true })
	for i, q in lista do c.k.daj("chmura", CF(q[1], q[2], q[3]) * KAT(0, floor(i % 4) * pi / 2, 0), q[4]) end
end
function C.pagorki(c, lista) -- { x, z, promień, wysokość nad ziemią, { nazwa skóry, nazwa drugiej }, dno }: wyrasta z morza chmur (dno −20)
	for i, q in lista do
		local dno, S = q[6] or -20, q[5]
		local n = "pagorek" .. (i % 2 + 1) .. "_" .. table.concat(S, "_")
		c.b(n, function(z) pagorek(z, (i % 2 + 1) * 2, c.S[S[1]], c.S[S[2]]) end, { cien = { 0.84, 1, 16 }, wyp = "rys" })
		c.k.daj(n, CF(q[1], dno + 0.1 * i, q[2]) * KAT(0, i * pi / 2, 0), V3(q[3] / 22, (q[4] - dno) / 18, q[3] / 22))
	end
end

---------------------------------------------------------------- budowa: C.postaw(s, k, st) → c, potem st.buduj(c), potem C.koniec(c)
function C.postaw(s, k, st)
	local nr = s.nr
	local wpis = Katalog.STREFY[nr]
	local budowa = st.Mi.budowa(k.wzory)
	local c = {
		s = s, k = k, st = st, nr = nr, wpis = wpis, zl = LD.Z[nr], ostatni = nr == #LD.Z, cienie = {}, Mi = st.Mi, S = st.Mi.B, C = C, D = D, LD = LD,
		PLASKO = { cien = { 1, 1, 1 } }, -- opcje wzorów, które leżą płasko
		b = function(n, f, o) if not k.wzory[n] then budowa(n, f, o) end end, -- wzór strefy: powstaje raz
		rusza = function(o, f) table.insert(s.ruch, { cz = o.cz, f = f }) end, -- f(t) → CFrame w układzie boiska
	}
	-- cień na ziemi: środek, połowy boków, rozmycie, siła 0–1
	function c.cien(x, z, px, pz, roz, moc) table.insert(c.cienie, { x, z, px, pz, roz, moc or 0.36 }) end
	-- rzecz na ziemi. o: { sk, kat, y, cien = promień, male = true (gaśnie z daleka), wys = { r1, h1, r2, h2 } (robi się przezroczysta, gdy zasłoni kotka: do h1 pół szerokości r1, wyżej r2) }
	function c.daj(n, x, z, o)
		o = o or {}
		local sk = o.sk or 1
		local w = k.daj(n, CF(x, o.y or 0, z) * KAT(0, o.kat or 0, 0), o.sk)
		if o.cien then c.cien(x, z, o.cien * sk * 0.35, o.cien * sk * 0.35, o.cien * sk) end
		if o.male then Swiat.drobne(w.cz, z + c.zl) end
		if o.wys then
			local q, p = o.wys, V3(x, o.y or 0, z + c.zl)
			Swiat.zaslona(w.cz, { { p - V3(q[1], 0, q[1]) * sk, p + V3(q[1], q[2], q[1]) * sk }, { p + V3(-q[3], q[2], -q[3]) * sk, p + V3(q[3], q[4], q[3]) * sk } })
		end
		return w
	end
	local b = c.b
	for i = 1, FUTER do b("kibic" .. i, function(z) futro(z, i) end, { cien = { 1, 1, 1 } }) end
	for i = 1, KOSZULEK do b("koszulka" .. i, function(z) koszulka(z, i) end, { cien = { 0.9, 1, 1 } }) end
	b("trybuna", function(z) trybuna(z, st) end, { cien = { 0.8, 1, 4 }, rozrzut = 0.05 })
	b("kib_szalik", function(z) szalik(z, st) end, c.PLASKO)
	b("kib_flaga", function(z) flaga(z, st) end, c.PLASKO)
	for _, q in TABLICE do b("kib_" .. q[1], function(z) tablica(z, st, q) end, c.PLASKO) end
	for i = 1, 2 do b("mur" .. i, function(z) st.mur(z, i) end, { cien = { 0.72, 1, 6.5 }, rozrzut = 0.03 }) end
	b("wieza", st.wieza)
	st.wzory(c)
	murawa(c)
	plot(c)
	trybuny(c)
	C.boki(c, LD.DO, LD.OD)
	for _, x in { -1, 1 } do k.daj("wieza", CF(x * (LD.HX + 1), 0, LD.OD)) end
	if nr > 1 then wejscie(c) end
	if not c.ostatni then zapora(c) end
	return c
end
return C
