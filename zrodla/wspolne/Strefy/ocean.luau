--!optimize 2
-- PAS 4, CORAL COVE Z KLOCKÓW: turkusowa laguna. Z daleka poznaje się ją po latarni w biało-czerwone pasy (z lewej) i wraku statku z kocim żaglem (z prawej).
-- Ściany to fale z pianą, a za nimi stoją fale jeszcze większe. Za trybunami fioletowa rafa z koralowcami, wielkimi muszlami i palmami; przy wejściu i przy bramce plaża i woda.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasOcean")), "rbxassetid://118984526729282", "rbxassetid://80268504457440", "rbxassetid://78375718721329")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local SPOD = RGB(150, 140, 175)
-- klocek z całych pól skóry (po jednym obrazku na ściankę): 10 trójkątów, ze spodem 12; można go obrócić
local function kl(z, skora, cf, r, spod)
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	local x, y, w = r.X, r.Y, r.Z
	for e = 0, 3 do z:obszar(n, cf * KAT(0, e * pi / 2, 0) * CF(0, -y / 2, -(if e % 2 == 0 then w else x) / 2), if e % 2 == 0 then x else w, y) end
	z:obszar(n, cf * CF(0, y / 2, -w / 2) * KAT(pi / 2, 0, 0), x, w)
	if spod then z:obszar(n, cf * CF(0, -y / 2, -w / 2) * KAT(-pi / 2, 0, 0) * CF(0, -w, 0), x, w, SPOD) end
end
local function kostka(z, skora, x, y, w, sx, sy, sz, spod) kl(z, skora, CF(x, y, w), V3(sx, sy, sz), spod) end

---------------------------------------------------------------- ziemia: plaża i laguna
local WYSPY = { -- { x, z, promień }: piasek pod tym, co stoi w wodzie; lewa i prawa strona osobno
	[-1] = { { -42 - DX, 64 + DZ, 5.5 }, { -36 - DX, 53 + DZ, 5 }, { -38 - DX, -42, 11 }, { -58, -32, 5 } },
	[1] = { { 42 + DX, 64 + DZ, 5.5 }, { 43 + DX, 52 + DZ, 8 }, { 43 + DX, -40, 10 }, { 60, -30, 5 } },
}
local DROGA = C.LD.PRZEJSCIE.x - 9 -- |x| wewnętrznego brzegu ścieżek
local function woda(x, z) -- ile studów w głąb wody; ujemne: piasek
	local a, s = abs(x), if x < 0 then -1 else 1
	local d = a - DX - (if z > 44 + DZ then 33.5 else 35) - 1.6 * sin(z * 0.42 + s) - 0.8 * sin(z * 0.9)
	if a < 27 + DX then -- kałuża przypływu przed murawą, między ścieżkami
		d = 1 - max((a - DROGA + 1.2 * sin(z)) * 0.8, abs(z - 67.5 - DZ) - 4 + 0.5 * a / DROGA)
		if z < 60 + DZ then d = -9 end
	end
	for _, q in WYSPY[s] do
		local dx, dz = x - q[1], z - q[2]
		d = min(d, max(abs(dx), abs(dz), 0.72 * (abs(dx) + abs(dz))) - q[3] - 0.9 * sin(x * 0.7 + z * 0.5))
	end
	return d
end
local st = {
	Mi = Mi, ziemia = RGB(250, 216, 158), cien = RGB(20, 92, 110), linie = RGB(255, 255, 252), biel = S.biel, flaga = S.pomar,
	odmiany = { piasek = { "piasek1", "piasek1", "piasek1", "piasek2", "piasek1", "piasek3" }, brzeg = { "brzeg" }, plytko = { "plytko" }, woda = { "woda1", "woda2" } },
	trybuna = { S.rafa2, S.rafa },
	sciezka = { S.deski, S.koral }, szyld = { y = 13.3, z = -2.7, m = 0.3, szer = 22.3, rama = S.deski, rama2 = S.deski },
}
function st.pole(x, z)
	local d = woda(x, z)
	return if d < 0 then "piasek" elseif d < 1.6 then "brzeg" elseif d < 5 then "plytko" else "woda"
end
function st.slupek(z, q) -- pal z jasnym czubkiem
	kostka(z, "drewno", 0, 0.95, q, 1.1, 1.9, 1.1)
	kostka(z, "deski", 0, 2.1, q, 1.35, 0.5, 1.35)
end
function st.przeslo(z, q, dl) kostka(z, "deski", 0, 1.35, q, 0.6, 0.8, dl - 1) end

---------------------------------------------------------------- ściana: fala z pianą, co drugi odcinek wyższy z prawej; wieżyczka: boja w pasy
local GRZBIET = { { 0, 1, 2, 4, 5, 5, 3, 2, 1 }, { 1, 3, 4, 3, 1, 0, 0, 1, 1 } } -- ile płytek ponad 9
function st.mur(z, i)
	z:bryla(function(x, y, w)
		local g = GRZBIET[i][floor(x) + 6]
		local h = 9 + g
		if w < 0 then return if g > 2 and y > h - 3 and y < h - 1 then S.piana else nil end -- grzbiet zawija się w stronę boiska
		if y > h then return nil end
		if y > h - 2 or (y > h - 4 and floor(x) % 3 == 0) then return S.piana end
		return if y < 3 then S.fala3 elseif y < 6 then S.fala2 else S.fala1
	end, -5, 4, 0, 14, -1, 2, { wzdluz = "x", gladki = function(k) return k ~= S.piana end })
end
function st.wieza(z)
	z:bryla(function(x, y, w)
		local r, m = max(abs(x), abs(w)), abs(x) + abs(w)
		if y < 3 then return S.skala end
		if y < 15 then return if m < 3 then (if floor(y / 3) % 2 == 1 then S.biel else S.czerw) else nil end
		if y < 16 then return S.granat end
		if y < 20 then return nil end
		return if y < 21 then S.granat elseif y < 24 then (if r < 1 then S.czerw else nil) else nil
	end, -2, 2, 0, 24, -2, 2, { gladki = true })
	C.pudlo(z, { bok = "szyba" }, -1.7, 1.7, 12, 15, -1.7, 1.7)
end

---------------------------------------------------------------- koralowce: { x, y, z, sx, sy, sz, 1 = jaśniejsza końcówka }
local GALAZKI = {
	{ 0, 1.2, 0, 1.7, 2.4, 1.5 }, { 0, 3.2, 0, 1.5, 1.7, 1.4 }, { -0.1, 5.2, 0, 1.3, 2.4, 1.2 }, { 0.1, 7, 0, 1.6, 1.3, 1.5, 1 },
	{ -1.9, 2.9, 0, 2.4, 1.2, 1.2 }, { -3.1, 4.3, 0.1, 1.2, 2.6, 1.2 }, { -3.2, 6.2, 0.1, 1.5, 1.3, 1.4, 1 }, { -4.4, 3.8, 0.1, 1.5, 1.1, 1.1 }, { -5, 4.9, 0.1, 1.2, 1.3, 1.2, 1 },
	{ 1.8, 4, 0, 2.3, 1.1, 1.2 }, { 3, 5.4, -0.1, 1.2, 2.2, 1.2 }, { 3.1, 7, -0.1, 1.5, 1.2, 1.4, 1 }, { 4.1, 5, -0.1, 1.2, 1.1, 1.1, 1 },
	{ 0, 2.3, -1.7, 1.1, 1.1, 2 }, { 0.3, 3.7, -2.8, 1.2, 2, 1.2, 1 }, { 0, 3.1, 1.7, 1.1, 1.1, 2 }, { -0.3, 4.5, 2.8, 1.2, 2, 1.2, 1 },
}
local function galazki(z, kol, od, cf, m) -- m: wielkość
	for i, q in GALAZKI do kl(z, if q[7] then kol .. "_j" else kol, cf * CF(q[1] * m, q[2] * m, q[3] * m), V3(q[4], q[5], q[6]) * m, i > 1 and od) end
end
local function rurki(z, kol) -- pęk rurek, wys. 5
	for i, q in { { 0, 0, 4.6, 1.5 }, { 1.4, 0.7, 3.1, 1.3 }, { -1.3, 0.9, 3.7, 1.3 }, { -0.8, -1.3, 2.6, 1.3 }, { 0.9, -1.2, 1.9, 1.2 }, { 2.2, -0.8, 1.2, 1.1 }, { -2.3, -0.4, 1.6, 1.1 } } do
		kostka(z, kol, q[1], q[3] / 2, q[2], q[4], q[3], q[4])
		kostka(z, kol .. "_j", q[1], q[3] + 0.25, q[2], q[4] + 0.3, 0.5, q[4] + 0.3)
	end
end
local function poduszka(z, kol) -- koral mózgowy: trzy stopnie, wys. 2.8
	kostka(z, kol, 0, 0.7, 0, 4, 1.4, 3.6)
	kostka(z, kol, 0.1, 1.8, 0, 3.1, 0.9, 2.8)
	kostka(z, kol .. "_j", 0.1, 2.5, 0, 1.9, 0.6, 1.7)
end

---------------------------------------------------------------- łuk wejściowy: dwa słupy z kotwicą i liną, belki, na rogach koralowce, nad szyldem muszla
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		z:pret(S.drewno, V3(x, 0.9, 0), V3(5, 1.8, 5))
		for i = 0, 2 do z:pret(S.drewno, V3(x, 2.92 + 2.25 * i, 0), V3(4, 2.25, 4)) end
		z:pret(S.deski, V3(x, 8.9, 0), V3(5, 0.75, 5))
		C.pudlo(z, { bok = "lina", gora = "lina" }, x - 2.3, x + 2.3, 2, 3, -2.3, 2.3)
		C.pudlo(z, { bok = "lina", gora = "lina" }, x - 2.2, x + 2.2, 2.9, 3.7, -2.2, 2.2)
		for _, e in { 0, pi } do z:wytlocz("proporzec", KAT(0, e, 0) * CF(x, 3.2, -2.15), 0.4) end
		galazki(z, "koral", true, CF(s * 10.2, 16.4, -0.3) * KAT(0, if s > 0 then 0.25 else pi - 0.25, 0), 0.78)
		galazki(z, "pomar", true, CF(s * 11.9, 9.7, -2.4) * KAT(0, if s > 0 then 0 else pi, 0), 0.5)
	end
	z:pret(S.drewno, V3(0, 10.4, 0), V3(22, 2.25, 4))
	z:pret(S.drewno, V3(0, 12.65, 0), V3(20, 2.25, 3.8)):pret(S.drewno, V3(0, 14.75, 0), V3(20, 1.95, 3.8))
	z:pret(S.deski, V3(0, 16.1, 0), V3(24, 0.9, 4.2))
	for i = 0, 11 do if i < 4 or i > 7 then for _, w in { -1, 1 } do kostka(z, "deski", 2 * i - 11, 16.75, w, 1.3, 0.4, 1.3) end end end -- wypustki po bokach muszli
	z:wytlocz("muszla", CF(0, 16.5, 0), 1.6)
end
local function latarenka(z) -- słup z lampą i kotwicą, wys. 13
	z:pret(S.drewno, V3(0, 0.75, 0), V3(5, 1.5, 5))
	for i = 0, 2 do z:pret(S.drewno, V3(0, 2.6 + 2.25 * i, 0), V3(4, 2.25, 4)) end
	z:pret(S.deski, V3(0, 8.6, 0), V3(5.2, 0.75, 5.2))
	C.pudlo(z, { bok = "szyba" }, -1.8, 1.8, 8.95, 12, -1.8, 1.8)
	z:pret(S.deski, V3(0, 12.4, 0), V3(5, 0.8, 5)):pret(S.drewno, V3(0, 13.2, 0), V3(3.4, 0.8, 3.4)):pret(S.granat, V3(0, 14, 0), V3(1.6, 0.8, 1.6))
	for e = 0, 1 do z:wytlocz("proporzec", KAT(0, e * pi, 0) * CF(0, 2.3, -2.2), 0.4) end
	C.pudlo(z, { bok = "lina", gora = "lina" }, -2.3, 2.3, 1.5, 2.4, -2.3, 2.3)
end

---------------------------------------------------------------- latarnia morska: na skale, biało-czerwone pasy, wys. 32; przód w −Z
local function latarnia(z)
	z:bryla(function(x, y, w)
		local a, b = abs(x), abs(w)
		local m, r = a + b, max(a, b)
		if y < 6 then
			local q = max(r, 0.72 * m) + 0.6 * sin(floor(x) * 1.9 + floor(w) * 1.3)
			return if q < (if y < 3 then 5.2 else 4.1) then S.skala else nil
		end
		if y < 30 then
			local n = floor((y - 6) / 6)
			if n < 2 then return if r < 3 and m < 4.5 then (if n % 2 == 0 then S.biel else S.czerw) else nil end
			return if r < 2 and (n == 2 or m < 3) then (if n % 2 == 0 then S.biel else S.czerw) else nil
		end
		if y < 31 then return if r < 3 and m < 5 then S.skala else nil end
		if y < 36 then return nil end
		if y < 37 then return if r < 3 and m < 5 then S.granat else nil end
		return if y < 40 then (if r < 2 then S.czerw else nil) elseif y < 42 then (if r < 1 then S.czerw else nil) else nil
	end, -6, 6, 0, 42, -6, 6, { gladki = function(k) return k ~= S.czerw end })
	C.pudlo(z, { bok = "szyba" }, -3.1, 3.1, 23.25, 27, -3.1, 3.1)
	for e = 0, 3 do -- barierka galerii
		local cf = KAT(0, e * pi / 2, 0)
		kl(z, "granat", cf * CF(0, 24.8, -5.6), V3(7, 0.35, 0.35), true)
		for _, x in { -3.4, 0, 3.4 } do kl(z, "granat", cf * CF(x, 24, -5.6), V3(0.4, 1.5, 0.4)) end
	end
	z:pret(S.zloto, V3(0, 32.2, 0), V3(1.4, 1.4, 1.4))
	z:obszar("drzwi", CF(0, 4.5, -6.05), 3, 4.2)
	for _, q in { { 0, 10.2, -6.05 }, { 0, 15, -4.05 }, { 0, 19.4, -4.05 } } do z:obszar("okno_l", CF(q[1], q[2], q[3]), 1.8, 2.3) end
end
---------------------------------------------------------------- wrak: dziób w −X, burta z dziurą w +Z; bryła prosto, przechyla go dopiero ustawienie; 32 studów, z masztem 27
local function kadlub(x, y, w)
	local a = abs(w)
	local gora = if x < -6 then 18 elseif x < -4 then 15 elseif x > 3 then 18 else 12
	if y > gora then return nil end
	local r = 3 - max(0, (-3.5 - x) * 0.62) - max(0, 3 - y) * 0.35 - (if y < 3 then 0.7 elseif y < 6 then 0.2 else 0)
	if y < (-3.4 - x) * 2.7 or y < (x - 4.6) * 1.6 then return nil end -- dziób i rufa podcięte od dołu
	if a > r then return nil end
	local burta = a > r - 1 or x > 6 or x < -7
	if y > 9 and not burta and not (x > 3 and y < 15) then return nil end -- pokład
	if w > 0 and ((x > -3 and x < 0 and y > 3 and y < 8) or (x > 1 and x < 2 and y > 2 and y < 6)) then return if a > r - 1 then nil else S.skala end -- dziury
	if y > gora - 1 then return S.deski end
	return if (y > 9 and y < 10) or (y > 5 and y < 6) then S.deski else S.drewno
end
local function wrak(z)
	z:bryla(kadlub, -8, 7, 0, 18, -3, 3, { gladki = true, wzdluz = "x" })
	local function p(kol, x, y, w, r, cf) z:pret(kol, V3(x, y, w), r, cf) end
	for i = 0, 5 do p(S.drewno, -0.6, 8 + 2.25 * i, 0, if i % 2 == 0 then V3(1.7, 2.25, 1.7) else V3(1.5, 2.25, 1.5)) end -- maszt
	p(S.deski, -0.6, 21, 0, V3(3.4, 0.8, 3.4)) -- bocianie gniazdo
	for _, q in { { -1.4, 0 }, { 1.4, 0 }, { 0, -1.4 }, { 0, 1.4 } } do p(S.deski, -0.6 + q[1], 21.9, q[2], if q[1] == 0 then V3(3.4, 1, 0.5) else V3(0.5, 1, 3.4)) end
	p(S.drewno, -0.6, 23.4, 0, V3(1, 3, 1))
	p(S.drewno, -0.6, 19, 1.1, V3(11.5, 0.9, 0.9)) -- reja
	z:wytlocz("zagiel", CF(-0.6, 11.3, 1.4) * KAT(0, pi, 0), 0.5)
	for i, d in { 2.6, 2, 1.2 } do p(S.czerw, -0.6 + 0.5 + d / 2, 25.1 - 0.6 * i, 0, V3(d, 0.6, 0.3)) end -- proporczyk
	for i = 0, 1 do p(S.drewno, -15.4 - 2.3 * i, 13.4 + 0.9 * i, 0, V3(2.6, 0.9, 0.9)) end -- bukszpryt
	for i = 0, 1 do p(S.drewno, 9.5, 14.6 + 2.25 * i, 0, V3(1.3, 2.25, 1.3)) end -- złamany drugi maszt
	for _, x in { 8.4, 11.6 } do z:obszar("okno", CF(x, 7.6, 6.06) * KAT(0, pi, 0), 2, 2.4) end
end

---------------------------------------------------------------- wielka fala za ścianą: 40 studów szerokości, wys. 29; sylwetka z zawiniętym grzbietem widoczna od −Z, przelewa się w stronę s
local function fala(z, s)
	z:bryla(function(x, y, w)
		x *= s
		local v = (floor(y / 3) + 0.5) * 1.125 -- wysokość w polach
		if w > 3.4 - 0.12 * v then return nil end
		local dx, dy = x - 3.6, v - 7.9 -- zawinięcie: wokół pustego środka
		local r, k = sqrt(dx * dx + dy * dy), math.atan2(dy, dx)
		local gora = if x < -1 then 3 + 9.4 * (max(0, x + 10) / 9) ^ 1.7 elseif x < 1.6 then 14 elseif x < 9 then 2.6 + 0.8 * max(0, 3.4 - x) else 1.6 -- grzbiet: łagodnie w górę, za nim ostro w dół
		if r > 5.7 and v > 8.4 and x > -1 then return nil end
		local hak = r > 2.6 and r <= 5.7 and k > -0.5 and k < 2.2
		if not hak and v > gora then -- wnętrze zawinięcia: ciemna ściana wody w głębi
			return if x > 0 and x < 7.2 and v < 9 and w > 0.5 then (if floor(x + v) % 4 == 0 then S.fala2 else S.fala3) else nil
		end
		if w < -4.4 + 0.24 * v - (if hak then 0.6 else 0) then return nil end
		if hak and (k < 0.05 or (r > 4.7 and floor(k * 5) % 3 ~= 1)) then return S.piana end -- czubek i strzępy na grzbiecie
		if not hak and v > gora - 1.1 then return S.piana end
		local n = floor(r / 1.15 + 0.3) -- smugi idą wokół zawinięcia
		return if n % 3 == 1 then S.fala1 elseif n % 3 == 2 then S.fala2 else S.fala3
	end, -10, 10, 0, 39, -5, 4, { gladki = true, wzdluz = "x" })
end

---------------------------------------------------------------- rafa: trzy kawałki 36 × 28 studów, za trybuną (−X) nisko, przy ścianie (+X) wyżej
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 1, 1, 6.4, 4 }, { -5, -4, 2.4, 1 } },
	{ { 4.5, -2.5, 4.8, 4 }, { -3, 2.6, 4.4, 2 } },
	{ { 7.5, 0, 4.2, 3 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if i == 3 then (if x > 7 then 1 else 0) elseif x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do
		local r = max(abs(x - q[1]), abs(z - q[2]), 0.72 * (abs(x - q[1]) + abs(z - q[2]))) + 0.45 * sin(floor(x) * 2.1 + floor(z) * 1.3 + i)
		h = max(h, floor(q[4] * min(1, 1.35 * (1 - r / q[3])) + 0.75))
	end
	return h
end
local function rafa(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e < n then (if e == 0 then S.skala elseif e == 1 and n > 2 then S.rafa2 else S.rafa) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end
local RAFY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- plaża
local function palma(z) -- pochylony pień, siedem liści łukiem w dół, wys. 18
	for i = 0, 6 do kl(z, "drewno", CF(-2.6 + 0.09 * i * i, 1.1 + 2.1 * i, 0), V3(2.1 - 0.08 * i, 2.15, 2.1 - 0.08 * i)) end
	local X, Y = 0.9, 15.4
	kostka(z, "palma2", X, Y + 0.7, 0, 3, 1.5, 3, true)
	for i = 0, 6 do
		local cf, d = CF(X, Y, 0) * KAT(0, i * pi / 3.5, 0), if i % 2 == 0 then 1 else 0.86
		for e, q in { { 2.7, 1.5, 3, 1.4, 1.8 }, { 5.4, 1.5, 2.8, 1.4, 2.3 }, { 7.6, 0.2, 2, 2.1, 2.3 }, { 8.7, -2, 1.5, 2.6, 1.9 } } do
			kl(z, if e < 3 then "palma2" else "palma", cf * CF(q[1] * d, q[2] - (1 - d) * 5, 0), V3(q[3], q[4], q[5]), true)
		end
	end
	for _, q in { { -1.4, -1 }, { 1.2, -1.3 }, { 0.2, 1.5 } } do kostka(z, "pomar", X + q[1], Y - 0.8, q[2], 1.4, 1.4, 1.4, true) end
end
local function parasol(z) -- wys. 9
	kostka(z, "biel", 0, 3.8, 0, 0.6, 7.6, 0.6)
	z:bryla(function(x, y, w)
		local r = max(abs(x), abs(w))
		if y < 11 then return if r < 3 and abs(x) + abs(w) < 5 then (if (r == abs(x) and floor(abs(w)) or floor(abs(x))) % 2 == 0 then S.czerw else S.biel) else nil end
		return if r < 2 then (if min(abs(x), abs(w)) < 1 and r > 1 then S.czerw else S.biel) else nil
	end, -3, 3, 9, 12, -3, 3, { gladki = true })
	kostka(z, "czerw", 0, 9.4, 0, 2, 0.8, 2)
	kostka(z, "zloto", 0, 10.1, 0, 0.8, 0.7, 0.8)
	kostka(z, "granat", 4.6, 0.12, 0.6, 3, 0.24, 6.4) -- ręcznik
	kostka(z, "biel", 4.6, 0.3, 3, 2.6, 0.4, 1.2)
	for _, w in { -1.8, 0.6 } do kostka(z, "zloto", 4.6, 0.14, w, 3.04, 0.26, 0.8) end
end
local function pilka(z) -- piłka plażowa, promień 1.5
	local K = { "czerw", "biel", "zloto", "biel" }
	for i, q in { { 0.35, 1.7, 0.7 }, { 1.0, 2.6, 0.9 }, { 1.9, 2.6, 0.9 }, { 2.65, 1.7, 0.6 } } do kostka(z, K[i], 0, q[1], 0, q[2], q[3], q[2], true) end
end
local function skrzynia(z) -- skarb: otwarte wieko, złoto; przód w −Z, wys. 4.4
	kostka(z, "drewno", 0, 1, 0, 4.6, 2, 2.8)
	kostka(z, "zloto", 0, 2.15, -0.1, 4, 0.5, 2.2)
	for _, q in { { -1.1, 2.6, -0.2, 1.3 }, { 0.5, 2.7, 0.2, 1.5 }, { 1.5, 2.5, -0.4, 0.9 } } do kostka(z, "zloto", q[1], q[2], q[3], q[4], 0.7, q[4] * 0.8) end
	kostka(z, "roz_j", -0.3, 3.1, -0.4, 0.7, 0.7, 0.7)
	kl(z, "drewno", CF(0, 3.1, 1.6) * KAT(0.35, 0, 0), V3(4.6, 2.4, 0.9), true)
	for _, x in { -1.7, 1.7 } do kostka(z, "zloto", x, 1, 0, 0.5, 2.1, 3) end
	kostka(z, "zloto", 0, 1.3, -1.5, 0.9, 1, 0.3)
end
local function beczka(z)
	for i, q in { { 1.05, "deski" }, { 1.2, "deski" }, { 1.05, "deski" } } do z:walec(S[q[2]], -0.5, 1.2 * (i - 1) + 0.0, -0.5, 1.2, q[1] * 1.2, true) end
	z:walec(S.skala, -0.5, 1.05, -0.5, 0.3, 1.5, true):walec(S.skala, -0.5, 2.25, -0.5, 0.3, 1.5, true)
end
local function boja(z) -- pływa, wys. 6
	kostka(z, "czerw", 0, 0.6, 0, 3.6, 1.8, 3.6, true)
	kostka(z, "biel", 0, 2, 0, 2.6, 1, 2.6)
	kostka(z, "czerw", 0, 3.1, 0, 1.6, 1.2, 1.6)
	kostka(z, "granat", 0, 4.1, 0, 0.8, 0.8, 0.8)
	kostka(z, "zloto", 0, 5, 0, 1.3, 1.1, 1.3, true)
end
local function delfin(z) -- długość 9, nos w −Z
	local function p(kol, x, y, w, sx, sy, sz, kat) kl(z, kol, CF(x, y, w) * KAT(kat or 0, 0, 0), V3(sx, sy, sz), true) end
	p("fala3", 0, 0.5, 0.2, 2.2, 1.4, 4.4)
	p("biel", 0, -0.45, -0.2, 1.9, 0.6, 4)
	p("fala3", 0, 0.35, -2.7, 1.8, 1.5, 1.6)
	p("fala2", 0, 0, -3.9, 0.9, 0.6, 1.2)
	p("fala3", 0, 0.3, 3, 1.4, 1, 1.6)
	p("fala3", 0, 0.1, 4.1, 3.4, 0.4, 1.2)
	p("fala2", 0, 1.7, 0.6, 0.4, 1.2, 1.2, 0.4)
	for _, s in { -1, 1 } do
		p("fala2", s * 1.5, -0.2, -0.8, 1.2, 0.3, 1)
		p("biel", s * 0.92, 0.5, -3, 0.1, 0.5, 0.5)
	end
end
local function mewa(z) -- rozpiętość 6, dziób w −Z
	local function p(kol, x, y, w, sx, sy, sz, kat) kl(z, kol, CF(x, y, w) * KAT(0, 0, kat or 0), V3(sx, sy, sz), true) end
	p("biel", 0, 0, 0, 0.9, 0.8, 2.2)
	p("biel", 0, 0.35, -1.3, 0.8, 0.8, 0.8)
	p("pomar", 0, 0.25, -1.9, 0.3, 0.3, 0.6)
	for _, s in { -1, 1 } do
		p("biel", s * 1.3, 0.35, 0, 1.9, 0.25, 1.2, s * 0.32)
		p("rafa2", s * 2.7, 0.55, 0.15, 1.3, 0.25, 0.9, -s * 0.1)
	end
end

local function pomost(z) -- deski na palach, 20 studów w −Z od brzegu, wys. 1.6
	for i = 0, 9 do kostka(z, "deski", 0.08 * (i % 3 - 1), 1.3 + 0.03 * (i % 2), -1 - 2 * i, 4.4, 0.45, 1.8, true) end
	for i = 0, 2 do for _, x in { -2.3, 2.3 } do
		kostka(z, "drewno", x, 1.4, -1.6 - 8.2 * i, 0.9, 2.8, 0.9)
		kostka(z, "krem", x, 2.1, -1.6 - 8.2 * i, 1.1, 0.4, 1.1)
	end end
end
local function lodka(z) -- długość 9, dziób w −Z
	kostka(z, "drewno", 0, 0.4, 0.4, 2.8, 0.8, 6.8, true)
	for _, x in { -1, 1 } do
		kostka(z, "czerw", x * 1.6, 1, 0.6, 0.7, 1.3, 6.8, true)
		kostka(z, "biel", x * 1.6, 1.8, 0.6, 0.9, 0.35, 7, true)
		kl(z, "czerw", CF(x * 0.95, 1.05, -3.7) * KAT(0, -x * 0.62, 0), V3(0.7, 1.4, 2.6), true)
		kl(z, "deski", CF(x * 2.6, 1.9, 0.3) * KAT(0.3, 0, x * 0.5), V3(0.4, 0.3, 5), true)
	end
	kostka(z, "czerw", 0, 1, 3.8, 3.2, 1.3, 0.7, true)
	for _, w in { -0.8, 1.8 } do kostka(z, "deski", 0, 1.35, w, 2.6, 0.35, 0.9, true) end
end
local function zolw(z) -- długość 5, głowa w −Z
	kostka(z, "palma", 0, 1, 0.2, 3.2, 1.1, 3.6)
	kostka(z, "fiolet", 0, 1.8, 0.2, 2.4, 0.6, 2.7)
	kostka(z, "fiolet_j", 0, 2.25, 0.2, 1.3, 0.4, 1.5)
	kostka(z, "palma2", 0, 1.3, -2.4, 1.4, 1.3, 1.5, true)
	for _, x in { -1, 1 } do
		kostka(z, "skala", x * 0.72, 1.5, -2.6, 0.1, 0.5, 0.4)
		kl(z, "palma2", CF(x * 2, 0.4, -1) * KAT(0, x * 0.5, 0), V3(1.8, 0.5, 1), true)
		kl(z, "palma2", CF(x * 1.6, 0.4, 1.7) * KAT(0, -x * 0.6, 0), V3(1.2, 0.5, 0.9), true)
	end
end

---------------------------------------------------------------- wzory i ustawienie
local KOLORY = { "koral", "pomar", "roz", "fiolet" }
function st.wzory(c)
	local b = c.b
	local MALE = { cien = { 0.82, 1, 3 }, rozrzut = 0.03 }
	for _, n in KOLORY do
		b("galazki_" .. n, function(z) galazki(z, n, true, CF(), 1) end, { cien = { 0.8, 1, 4 } })
		b("rurki_" .. n, function(z) rurki(z, n) end, MALE)
		b("poduszka_" .. n, function(z) poduszka(z, n) end, MALE)
	end
	b("latarenka", latarenka, { cien = { 0.82, 1, 6 } })
	b("latarnia", latarnia, { cien = { 0.84, 1, 8 }, rozrzut = 0.03 })
	b("wrak", wrak, { cien = { 0.8, 1, 8 }, rozrzut = 0.08, dno = true })
	b("fala1", function(z) fala(z, 1) end, { cien = { 0.86, 1, 14 }, rozrzut = 0.05 })
	b("fala2", function(z) fala(z, -1) end, { cien = { 0.86, 1, 14 }, rozrzut = 0.05 })
	for i = 1, 3 do b("rafa" .. i, function(z) rafa(z, i) end, { cien = { 0.86, 1, 7 }, rozrzut = 0.05 }) end
	b("morze", function(z) -- woda pod falami za ścianą: 60 × 14 × 126
		z:gladz(S.fala2, -30, 30, -63, 63, 0)
		for e = 0, 3 do z:obszar("woda2", KAT(0, e * pi / 2, 0) * CF(0, -14, if e % 2 == 0 then -63 else -30), if e % 2 == 0 then 60 else 126, 14) end
	end, c.PLASKO)
	b("mielizna", function(z) -- skały i piasek pod wrakiem
		z:bryla(function(x, y, w)
			local r = (x / 7.4) ^ 2 + (w / 4.4) ^ 2 + 0.12 * sin(floor(x) * 2.3 + floor(w) * 1.7)
			return if r < (if y < 3 then 1 else 0.55) then S.skala else nil
		end, -8, 8, 0, 6, -5, 5, { gladki = true })
	end, { cien = { 0.86, 1, 4 }, rozrzut = 0.05 })
	b("palma", palma, { cien = { 0.74, 1, 14 } })
	b("muszla", function(z)
		kostka(z, "piana", 0, 0.3, 0, 5, 0.6, 3)
		z:wytlocz("muszla", CF(0, 0.2, 0) * KAT(-0.1, 0, 0), 1.4)
	end, { cien = { 0.86, 1, 4 } })
	b("muszelka", function(z) z:wytlocz("muszla", CF(0, 0, 0) * KAT(-0.25, 0, 0), 2) end, { cien = { 0.9, 1, 4 } })
	for i = 1, 2 do b("gwiazda" .. i, function(z) z:wytlocz("gwiazda" .. i, CF(0, 0.2, 1.6) * KAT(-pi / 2, 0, 0), 0.4) end, c.PLASKO) end
	b("kotwica", function(z) z:wytlocz("kotwica", CF(0, -0.4, 0) * KAT(0, 0, 0.2), 0.8) end, { cien = { 0.8, 1, 3 } })
	b("parasol", parasol, { cien = { 0.85, 1, 6 } })
	b("pilka", pilka, MALE)
	b("skrzynia", skrzynia, MALE)
	b("beczka", beczka, MALE)
	b("pomost", pomost, MALE)
	b("lodka", lodka, { cien = { 0.9, 1, 2 } })
	b("zolw", zolw, MALE)
	b("boja", boja, { cien = { 0.9, 1, 3 } })
	b("delfin", delfin, c.PLASKO)
	b("mewa", mewa, c.PLASKO)
	b("trawka", function(z) z:krzyz("kepa1", 0, 0, 0, 0, 0.6) end, c.PLASKO)
end
local PALMA = { 2.6, 10, 9, 19 } -- zasłona: pień, korona
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function koral(co, i, x, z, sk, y, kat) daj(co .. "_" .. KOLORY[i % 4 + 1], x, z, { sk = sk, y = y, kat = kat or i * 1.7, cien = if y then nil else 2.6, wys = if co == "galazki" and sk > 1.1 then { 3, 4, 4, 7.4 } else nil }) end

	-- znaki pasa przy dalekich rogach murawy: latarnia z lewej, wrak z prawej
	local LX, LZ, LS = -38 - DX, -42.6, 0.76
	Swiat.zaslona(daj("latarnia", LX, LZ, { sk = LS, kat = pi + 0.5 }).cz, { { V3(LX - 7, 0, LZ - 7 + zl), V3(LX + 7, 4, LZ + 7 + zl) }, { V3(LX - 4.5, 4, LZ - 4.5 + zl), V3(LX + 4.5, 25, LZ + 4.5 + zl) } })
	c.cien(LX, LZ, 6, 6, 5, 0.4)
	local WX, WZ = C.bok(46), -42
	k.daj("mielizna", CF(WX, 0, WZ))
	Swiat.zaslona(k.daj("wrak", CF(WX, 1.6, WZ) * KAT(0, 0.42, 0) * KAT(0.14, 0, 0) * KAT(0, 0, -0.2), 0.96).cz, { { V3(WX - 14, 0, WZ - 8 + zl), V3(WX + 13, 17, WZ + 9 + zl) }, { V3(WX - 4, 17, WZ - 4 + zl), V3(WX + 10, 27, WZ + 5 + zl) } })
	c.cien(WX, WZ, 13, 8, 4, 0.36)

	-- rafa za trybunami (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in RAFY do
		k.daj("rafa" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * (if q[2] == 3 then 68 else 58), C.taras(q[3]), if q[2] == 3 then 4 else 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 1, 1, "palma", 0.95 }, { 2, 4.5, -2.5, "muszla", 1.5 }, { 2, -3, 2.6, "palma", 0.8 }, { 3, 7.5, 0, "palma", 0.9 },
		{ 4, 4.5, -2.5, "palma", 0.9 }, { 4, -3, 2.6, "muszla", 1.35 }, { 5, 1, 1, "muszla", 1.55 }, { 5, 7, 5, "palma", 0.85 }, { 6, 7.5, 0, "palma", 0.9 },
	} do
		local x, z, y = na(RAFY[q[1]], q[2], q[3])
		daj(q[4], x, z, { y = y, sk = q[5], kat = if q[4] == "muszla" then -RAFY[q[1]][1] * pi / 2 + pi + RAFY[q[1]][1] * 0.35 else i * 1.9, wys = if q[4] == "palma" then PALMA else nil })
	end
	for i, q in { -- koralowce na rafie
		{ 1, -3, 4.4, "galazki", 1.25 }, { 1, 5.4, -3.4, "galazki", 1.4 }, { 1, -5, -4, "rurki", 1.2 }, { 1, 8, 5, "rurki", 1.5 }, { 2, 0.5, -5, "galazki", 1.2 }, { 2, 7.6, 3.6, "galazki", 1.5 }, { 2, -5.6, 4.6, "poduszka", 1.1 }, { 3, 7, 4.6, "galazki", 1.3 },
		{ 4, 0.5, -5, "galazki", 1.2 }, { 4, 7.6, 3.6, "galazki", 1.5 }, { 4, -6, 4.6, "rurki", 1.1 }, { 5, -3.4, 4.6, "galazki", 1.25 }, { 5, 5.4, -3.4, "galazki", 1.4 }, { 5, -5, -4, "poduszka", 1.2 }, { 6, 7, -4.6, "galazki", 1.3 },
	} do
		local x, z, y = na(RAFY[q[1]], q[2], q[3])
		koral(q[4], i, x, z, q[5], y)
	end

	for _, x in { -1, 1 } do
		-- wejście: słupy z lampami, palma, koralowce, boja na wodzie
		daj("latarenka", x * (32.4 + DX), 60 + DZ, { sk = 0.84, kat = pi, cien = 3.4, wys = { 2.6, 9, 2.6, 14.4 } })
		daj("palma", x * (42 + DX), 64.5 + DZ, { sk = 0.95, kat = if x > 0 then 0 else pi, cien = 4, wys = PALMA })
		koral("galazki", if x > 0 then 1 else 2, x * (36.6 + DX), 65.6 + DZ, 0.95)
		koral("rurki", if x > 0 then 3 else 0, x * (31.4 + DX), 66.8 + DZ, 0.8)
		koral("galazki", if x > 0 then 2 else 3, x * C.bok(50), DZ + (if x > 0 then 57 else 47.6), 1.2)
		koral("rurki", if x > 0 then 0 else 2, x * C.bok(60), 53 + DZ, 1.2)
		koral("poduszka", if x > 0 then 3 else 1, x * C.bok(46.6), 67 + DZ, 1)
		local bo = CF(x * C.bok(55), 0, 65 + DZ)
		c.rusza(k.daj("boja", bo), function(t) return bo * CF(0, 0.25 * sin(t * 1.3 + x), 0) * KAT(0.1 * sin(t * 1.1), 0, 0.1 * sin(t * 0.9 + x)) end)
		for _, s in { -1, 1 } do daj("muszelka", x * c.LD.PRZEJSCIE.x + s * c.LD.PRZEJSCIE.noga, c.LD.KROK + c.LD.PRZEJSCIE.luk + 2.9, { sk = 0.36 }) end -- pod słupami łuku
		-- przy bramce
		koral("galazki", if x > 0 then 0 else 2, x * (31.6 + DX), -32, 0.85)
		koral("rurki", if x > 0 then 2 else 1, x * (30.8 + DX), -47.4, 0.8)
		koral("galazki", if x > 0 then 3 else 0, x * C.bok(57), -26, 1.4)
		koral("poduszka", if x > 0 then 1 else 3, x * (36 + DX), -27.4, 1)
		koral("galazki", if x > 0 then 1 else 1, x * 66, -21, 1.3)
		koral("rurki", if x > 0 then 3 else 3, x * C.bok(49), -29.6, 1.3)
		koral("poduszka", if x > 0 then 2 else 0, x * 68, -38, 1.5)
		daj("zolw", x * (30.8 + DX), -52, { sk = 0.8, kat = pi - x * 0.5, cien = 2 })
		daj("palma", x * 62, -31, { sk = 0.95, kat = x, cien = 4, wys = PALMA })
		for i = 0, 9 do -- między płotem a trybuną
			local z = T(-25 + i * 8) + 2 * los(i, x, 3)
			if i % 3 == 0 then koral("rurki", i, x * (28.95 + DX), z, 0.3) elseif i % 3 == 1 then daj("trawka", x * (28.9 + DX), z, { sk = 1.1, kat = i, male = true }) else daj("gwiazda" .. (i % 2 + 1), x * (28.95 + DX), z, { sk = 0.36, kat = i, male = true }) end
		end
		for i, q in { { 30.6 + DX, 53.4 + DZ, 0.8 }, { 24 + DX, 69.4 + DZ, 0.6 }, { 30.4 + DX, -40, 0.8 } } do daj("gwiazda" .. ((i + (if x > 0 then 1 else 0)) % 2 + 1), x * q[1], q[2], { sk = q[3], kat = i * 2 + x, male = true }) end
	end
	daj("parasol", 41.5 + DX, 50.6 + DZ, { sk = 1, kat = 0.5, cien = 5, wys = { 1, 6, 6, 11 } })
	daj("pilka", 36.8 + DX, 52.6 + DZ, { sk = 1, kat = 0.6, cien = 2 })
	daj("skrzynia", -36.4 - DX, 52.4 + DZ, { sk = 1.15, kat = pi + 0.6, cien = 3.4 })
	k.daj("pomost", CF(-C.bok(46.5), 0, 57.4 + DZ) * KAT(0, pi / 2, 0))
	c.cien(-C.bok(46.5) - 10.5, 57.4 + DZ, 9, 1.6, 2, 0.3)
	local lo = CF(-C.bok(57), 0.1, 51.6 + DZ) * KAT(0, pi / 2 - 0.2, 0)
	c.rusza(k.daj("lodka", lo, 1.1), function(t) return lo * CF(0, 0.12 * sin(t * 1.2), 0) * KAT(0.03 * sin(t), 0, 0.05 * sin(t * 0.8)) end)
	daj("zolw", 49.4 + DX, 48.4 + DZ, { kat = pi - 0.9, cien = 2 })
	daj("beczka", -40.6 - DX, 54.4 + DZ, { cien = 2 })
	daj("kotwica", 33.6 + DX, -34.4, { sk = 1.05, kat = 0.4, cien = 2.4 })

	-- za ścianami: wielkie fale, dalej blade; nad laguną mewy, nad falami skaczą delfiny
	for i, q in { { 97, -48, 1.05 }, { 101, -14, 1.2 }, { 98, 22, 1.05 }, { 95, 56, 0.95 } } do -- bokiem do boiska, trochę przodem do gracza
		for _, x in { -1, 1 } do
			if i == 1 then k.daj("morze", CF(x * 108.2, -3.6, (c.LD.OD + c.LD.DO) / 2), V3(1, 1, c.LD.KROK / 126)) end
			local od = i % 2 == (if x > 0 then 0 else 1)
			k.daj(if od then "fala1" else "fala2", CF(x * q[1], -4 + 0.2 * i + 0.1 * x, q[2] + DZ * (i - 1) / 3 + 5 * x) * KAT(0, x * (pi / 2 + 0.5), 0), V3(1.15 + DZ / 100, 1, 1) * q[3])
		end
	end
	for _, x in { -1, 1 } do k.daj(if x > 0 then "fala2" else "fala1", CF(x * 63, -1, -47.4) * KAT(0, pi - x * 0.12, 0), V3(0.56, 0.62, 0.56)) end -- za latarnią i wrakiem, przodem do gracza
	for i, x in { -1, 1 } do
		local d = k.daj("delfin", CF(x * 82, -8, 0), 1.3)
		c.rusza(d, function(t) -- łuk nad ścianą raz na 7 s, potem pod wodę
			local u = ((t / 7 + i * 0.5) % 1) * 3.2
			if u > 1 then return CF(x * 82, -12, 0) end
			return CF(x * 82, -8 + 30 * 4 * u * (1 - u), 34 - 60 * u) * KAT(1.1 * (1 - 2 * u), 0, 0)
		end)
	end
	for i, q in { { -30, 27, -20, 16 }, { 34, 30, 10, 20 }, { -20, 33, 40, 24 } } do
		c.rusza(k.daj("mewa", CF(q[1], q[2], q[3])), function(t)
			local a = t * 0.35 + i * 2
			return CF(q[1] + q[4] * cos(a), q[2] + sin(t * 0.8 + i), q[3] + q[4] * sin(a)) * KAT(0, pi - a, 0) * KAT(0, 0, 0.25)
		end)
	end
	c.C.chmury(c, { { -150, 62, 40, 2.6 }, { 150, 66, -50, 2.8 }, { -80, 70, -150, 2.4 }, { 96, 60, -160, 2.4 } }, RGB(255, 255, 255))
end
return st
