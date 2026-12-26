--!optimize 2
-- PAS 6, COSMIC ARENA Z KLOCKÓW: ostatni pas i koniec świata, stadion na asteroidzie. Z daleka poznaje się go po wielkiej planecie, której pierścień powoli się kręci.
-- Wejście to dwie śluzy z neonowymi listwami. Za bramką niska stacja i dwa koty astronauci, z prawej rakieta przy wieży startowej, z lewej antena, dookoła skały z kopułami i kryształami.
-- Kraina jest nocna przez niebo i neony: murawa, pył i stal są jasne, żeby kotek, piłka i linie odcinały się na telefonie.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local E = require(Wspolne:WaitForChild("Siatki")).E -- barwa z ekranu → barwa Neonu
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasKosmos")), "rbxassetid://116741433102589", "rbxassetid://140489431072361", "rbxassetid://74902423293959")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local CYJAN, LOD, BIALY, ZLOTY = E(RGB(92, 236, 255)), E(RGB(150, 214, 255)), E(RGB(244, 250, 255)), E(RGB(255, 214, 110))
local NEON = { neon = { RGB(255, 255, 255), Enum.Material.Neon } } -- barwę Neonu niosą wierzchołki, więc jedna siatka ma kilka barw
local function kos(z, skora, cf, r, przod) -- klocek obrócony dowolnie, bez spodu, całe pola skóry rozciągnięte na ścianki: 10 trójkątów (z:pret ma 25–40); przod: inny obrazek z przodu (−Z)
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	z:obszar(przod or n, cf * CF(0, -y, -w), r.X, r.Y):obszar(n, cf * CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y)
	for _, s in { -1, 1 } do z:obszar(n, cf * CF(s * x, -y, 0) * KAT(0, -s * pi / 2, 0), r.Z, r.Y) end
	z:obszar(n, cf * CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z)
end
local function kostka(z, skora, p, r, przod) kos(z, skora, CF(p), r, przod) end
local function krag(z, skora, y, w, h, przod) -- okrągły stopień o średnicy w: dwa klocki na krzyż, 20 trójkątów
	kostka(z, skora, V3(0, y, 0), V3(w, h, w * 0.6), przod)
	kostka(z, skora, V3(0, y - 0.03, 0), V3(w * 0.7, h - 0.06, w * 0.94), przod) -- niższy o włos, żeby wierzchy nie leżały w jednym miejscu
end
local function swiatlo(z, kol, cf, r) -- świecący klocek w warstwie neonu, 12 trójkątów
	z.w = "neon"
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	for _, q in { { CF(0, -y, -w), r.X, r.Y }, { CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y }, { CF(x, -y, 0) * KAT(0, -pi / 2, 0), r.Z, r.Y }, { CF(-x, -y, 0) * KAT(0, pi / 2, 0), r.Z, r.Y }, { CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z }, { CF(0, -y, w) * KAT(-pi / 2, 0, 0), r.X, r.Z } } do z:obszar("mp", cf * q[1], q[2], q[3], kol) end
	z.w = ""
end

local st = {
	Mi = Mi, ziemia = RGB(190, 174, 218), cien = RGB(52, 30, 110), linie = RGB(255, 254, 255), biel = S.biel, flaga = S.neon,
	odmiany = { pyl = { "pyl1", "pyl1", "pyl1", "pyl2", "pyl3", "pyl4" }, plyta = { "plyta" } },
	trybuna = { S.listwa, S.siedz },
	sciezka = { S.neon, S.neon }, szyld = { y = 13.2, z = -3, rama = S.stal, rama2 = S.stal },
}
local LX, LZ = C.bok(45), -54 -- lądowisko rakiety z prawej i antena z lewej
function st.pole(x, z) -- posadzka stacji za bramką i pod rakietą
	if z < -54 and max(abs(x) / 1.7, abs(z + 65)) < 13 then return "plyta" end
	return if max(abs(abs(x) - LX), abs(z - LZ), 0.72 * (abs(abs(x) - LX) + abs(z - LZ))) < 10 then "plyta" else "pyl"
end
function st.slupek(z, q, i) -- stalowy słupek z jasną czapką
	kostka(z, "granat", V3(0, 0.9, q), V3(0.9, 1.8, 0.9))
	kostka(z, if i % 2 == 0 then "neon" else "stal", V3(0, 2.1, q), V3(1.1, 0.6, 1.1))
end
function st.przeslo(z, q, dl) kostka(z, "miedz", V3(0, 1.25, q), V3(0.5, 0.75, dl - 0.9)) end

---------------------------------------------------------------- ściana stacji i maszt na granicy pasów
function st.mur(z, i)
	z:bryla(function(x, y)
		local e = floor(x + 4)
		if y < 3 then return S.granat end
		if e == 0 or (i == 2 and (e == 4 or e == 5)) then return if y > 13 then S.biel else S.stal end
		if y > 12 then return nil end
		if y > 9 then return S.listwa end
		return if y > 6 and i == 1 and e > 1 and e < 8 then S.okna else S.kadlub
	end, -4, 5, 0, 14, 0, 1, { wzdluz = "x", gladki = function(k) return k ~= S.biel end })
end
function st.wieza(z) -- maszt z kryształem
	z:bryla(function(x, y, w)
		local r, m = max(abs(x), abs(w)), abs(x) + abs(w)
		if y < 3 then return S.granat end
		if y < 4 then return S.stal end
		if y < 21 then return if r < 1 then (if y > 9 and y < 12 or y > 18 then S.listwa else S.kadlub) else nil end
		return if y < 24 and m < 3 then S.stal else nil
	end, -2, 2, 0, 24, -2, 2, { gladki = true })
	kostka(z, "krysz", V3(0, 19.6, 0), V3(2, 3.2, 2))
	kostka(z, "krysz", V3(0, 21.8, 0), V3(1.2, 1.2, 1.2))
	for _, s in { -1, 1 } do kostka(z, "krysz", V3(s * 1.6, 18.8, 0), V3(1, 1.6, 1)) end
end

---------------------------------------------------------------- wejście: śluza. Nogi z neonem, ścięte rogi otworu, nad szyldem mała planeta z pierścieniem
local function rzad(z, kol, x0, x1, y0, h, gl, gladki) -- rząd klocków wzdłuż X (studa), najwyżej po 4 study
	local n = max(1, math.round((x1 - x0) / 4))
	local d = (x1 - x0) / n
	for i = 0, n - 1 do z:klocek(kol, (x0 + d * i) / 2, y0 / 0.75, -gl / 4, d / 2, h / 0.75, gl / 2, gladki) end
end
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		z:pret(S.granat, V3(x, 0.65, 0), V3(5.4, 1.3, 5.4)):pret(S.stal, V3(x, 1.75, 0), V3(4.8, 0.9, 4.8))
		for i = 0, 2 do z:pret(S.stal, V3(x, 3.2 + 2 * i, 0), V3(4, 2, 4)) end
		for _, w in { -1, 1 } do -- okno światła z przodu i z tyłu nogi
			z:pret(S.granat, V3(x, 5.2, w * 2.05), V3(2.3, 5, 0.4))
			z:pret(S.granat, V3(x + w * 2.05, 5.4, 0), V3(0.3, 4.6, 3.4))
			z:obszar("znak", CF(x + w * 2.26, 3.3, 0) * KAT(0, -w * pi / 2, 0), 3.2, 3.9)
		end
		z:pret(S.stal, V3(s * 4.2, 7.6, 0), V3(1.2, 1.3, 3.8)):pret(S.stal, V3(s * 9.2, 7.8, 0), V3(1.1, 0.9, 3.8)) -- ścięte rogi
		rzad(z, S.stal, min(s * 3, s * 9.9), max(s * 3, s * 9.9), 8.25, 2.25, 5, true)
	end
	z:pret(S.granat, V3(0, 9.4, 0), V3(6, 1.6, 4.4))
	rzad(z, S.kadlub, -10.4, 10.4, 10.5, 2.25, 5, true)
	rzad(z, S.stal, -10.4, 10.4, 12.75, 2.25, 5, true)
	rzad(z, S.okna, -8, 8, 15, 2.25, 4, true)
	rzad(z, S.biel, -6, 6, 17.25, 0.75, 4)
	for _, s in { -1, 1 } do -- anteny na barkach
		kostka(z, "granat", V3(s * 9.2, 15.5, 0), V3(1.8, 1, 1.8))
		kostka(z, "stal", V3(s * 9.2, 17.2, 0), V3(0.5, 2.6, 0.5))
	end
	for i, q in { { 2.6, "pl_fiolet" }, { 4.2, "pl_brzosk" }, { 4.8, "pl_pomar" }, { 4.2, "pl_roz" }, { 2.6, "pl_roz" } } do -- planeta nad szyldem
		krag(z, q[2], 17.9 + 1.1 * i, q[1], 1.1)
	end
	local o = CF(0, 21, 0) * KAT(0.2, 0, 0.28)
	for _, s in { -1, 1 } do
		kos(z, "pierscien", o * CF(s * 4.2, 0, 0), V3(1.4, 0.6, 3.6))
		kos(z, "pierscien", o * CF(0, 0, s * 3.6), V3(4.4, 0.6, 1.2))
		for _, w in { -1, 1 } do kos(z, "pierscien", o * CF(s * 2.9, 0, w * 2.7), V3(1.8, 0.6, 1.6)) end
	end
end

local function neon_bramy(z) -- światła śluzy: osobny wzór, bo Czesci robi łuk bez warstwy neonu
	for _, s in { -1, 1 } do
		for _, w in { -1, 1 } do swiatlo(z, CYJAN, CF(s * 6.7, 5.2, w * 2.2), V3(1.1, 4, 0.4)) end
		swiatlo(z, CYJAN, CF(s * 9.2, 18.9, 0), V3(0.9, 0.9, 0.9))
	end
	swiatlo(z, CYJAN, CF(0, 8.55, 0), V3(5.4, 0.3, 0.9))
end

---------------------------------------------------------------- skały księżyca: trzy kawałki 36 × 28 studów, jasny pył na wierzchu, środkowy to krater z kryształem
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 3, -0.5, 7, 3 }, { -4.6, 3.4, 3.4, 1 } },
	{ { 3, 0, 6.4, 4, true }, { -5, -3.4, 2.8, 1 } },
	{ { 6, -2, 4.8, 4 }, { -2.6, 2.6, 4.2, 2 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do
		local r = max(abs(x - q[1]), abs(z - q[2]), 0.72 * (abs(x - q[1]) + abs(z - q[2]))) / q[3]
		local w = floor(q[4] * min(1, 1.7 * (1 - r)) + 0.75)
		if q[5] and r < 0.36 then return 1 end -- dno krateru
		h = max(h, w)
	end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e < n then (if e == n - 1 and n > 2 then S.aster elseif e % 2 == 0 then S.skala2 else S.skala) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- stacja: kopuły, antena, rakieta, wieża startowa
local function kopula(z) -- 20 studów średnicy, wys. 11 z anteną 15
	z:bryla(function(x, y, q)
		local r = sqrt(x * x + q * q)
		if y < 3 then return if r < 5.2 then S.granat else nil end
		if y < 6 then return if r < 5.2 then S.okna else nil end
		if y < 9 then return if r < 5.2 then S.stal else nil end
		if y < 12 then return if r < 4.2 then S.stal else nil end
		return if r < 2.7 then (if y < 14 then S.stal else S.biel) else nil
	end, -6, 6, 0, 15, -6, 6, { gladki = function(k) return k ~= S.biel end })
	kostka(z, "granat", V3(0, 11.8, 0), V3(1.6, 1.1, 1.6))
	kostka(z, "stal", V3(0, 13.4, 0), V3(0.5, 2.4, 0.5))
	swiatlo(z, CYJAN, CF(0, 14.9, 0), V3(0.9, 0.9, 0.9))
end
local function stacja(z) -- niski budynek za bramką: kopuła, dwa skrzydła i śluza, przód w −Z, szer. 28
	kopula(z)
	z:bryla(function(x, y, q)
		if abs(x) < 5 then return nil end
		if y < 3 then return S.granat end
		return if y < 6 then S.okna elseif y < 9 then S.stal else nil
	end, -8, 8, 0, 9, -2, 3, { gladki = true })
	z:pret(S.stal, V3(0, 3.1, -10.6), V3(7, 6.2, 2.4)):pret(S.listwa, V3(0, 6.75, -10.6), V3(8, 1.1, 3))
	z:obszar("sluza", CF(0, 0, -11.86), 5.6, 5.3)
	for _, s in { -1, 1 } do
		swiatlo(z, CYJAN, CF(s * 3.2, 2.9, -11.9), V3(0.4, 4.4, 0.3))
		kostka(z, "krysz", V3(s * 14.4, 7.9, 1), V3(1.4, 2.4, 1.4))
		kostka(z, "krysz", V3(s * 14.4, 9.4, 1), V3(0.8, 0.8, 0.8))
	end
end
local function talerz(z) -- czasza otwarta w +Y, 20 studów średnicy; środek w zerze
	z:bryla(function(x, y, q)
		local r2 = x * x + q * q
		if r2 > 27 then return nil end
		local n = floor(r2 / 7.2)
		return if y > 2 * n - 1 and y < 2 * n + 2 then (if n > 2 then S.biel else S.stal) else nil
	end, -6, 6, -1, 8, -6, 6, { gladki = true, plytki = true })
	kostka(z, "granat", V3(0, 3.4, 0), V3(0.7, 5.4, 0.7))
	kostka(z, "granat", V3(0, 6.4, 0), V3(1.7, 0.9, 1.7))
	swiatlo(z, CYJAN, CF(0, 7.3, 0), V3(1, 0.9, 1))
	kostka(z, "kadlub", V3(0, -1.6, 0), V3(4, 1.8, 4))
end
local function stopa(z) -- cokół anteny, wys. 11
	z:pret(S.granat, V3(0, 0.75, 0), V3(8, 1.5, 8)):pret(S.listwa, V3(0, 2.6, 0), V3(6, 2.25, 6))
	for i = 0, 2 do z:pret(if i == 1 then S.kadlub else S.stal, V3(0, 4.85 + 2.25 * i, 0), V3(3, 2.25, 3)) end
end
local RAKIETA = { { "granat", 3.4 }, { "czerw", 6.2 }, { "biel", 7.6 }, { "biel", 8.2 }, { "listwa_s", 8.4 }, { "biel", 8.4 }, { "biel", 8.2 }, { "biel", 7.6 }, { "czerw", 6.8 }, { "czerw", 5.4 }, { "czerw", 3.8 }, { "czerw", 2 } }
local function rakieta(z) -- wys. 29, iluminator w −Z
	for i, q in RAKIETA do krag(z, q[1], 1.1 + 2.2 * i, q[2], 2.2) end
	kostka(z, "zloto", V3(0, 29.2, 0), V3(0.9, 1.4, 0.9))
	for i = 0, 3 do -- stateczniki sięgają ziemi
		local cf = KAT(0, i * pi / 2, 0)
		kos(z, "czerw", cf * CF(4.6, 6.6, 0), V3(2.2, 5.4, 1.1))
		kos(z, "czerw", cf * CF(6.5, 3.9, 0), V3(1.8, 5.8, 1.1))
		kos(z, "granat", cf * CF(6.5, 0.5, 0), V3(2.4, 1, 2))
	end
	z:obszar("iluminator", CF(0, 14, -4.2), 3.4, 3.4)
end
local function ogien(z) -- płomień pod dyszą, góra w zerze, dł. 11
	for i, q in { { "zloto", 2.6 }, { "zloto", 3.6 }, { "pomar", 4 }, { "pomar", 3.2 }, { "czerw", 2.2 }, { "czerw", 1.2 } } do kostka(z, q[1], V3(0, 1 - 1.8 * i, 0), V3(q[2], 1.8, q[2])) end
	for i = 0, 3 do kos(z, if i % 2 == 0 then "pomar" else "zloto", KAT(0, i * pi / 2, 0) * CF(2.4, -1.7 - 0.9 * (i % 2), 0.5), V3(1.2, 1.5, 1.2)) end
end
local function wieza_startowa(z) -- krata 5 × 5, wys. 27, pomost w −X
	for _, x in { -1, 1 } do
		for _, q in { -1, 1 } do for i = 0, 3 do kostka(z, if i % 2 == 0 then "kadlub" else "stal", V3(x * 2, 3.2 + 6.4 * i, q * 2), V3(0.9, 6.4, 0.9)) end end
		for i = 0, 4 do
			kostka(z, "stal", V3(x * 2, 0.6 + 6.2 * i, 0), V3(0.7, 0.7, 3.2))
			kostka(z, "stal", V3(0, 0.6 + 6.2 * i, x * 2), V3(3.2, 0.7, 0.7))
			if i < 4 then for e, w in { -1, 0, 1 } do kostka(z, "kadlub", V3(w * 1.2 * x, 3.7 + 6.2 * i + (e - 2) * 1.5, x * 2), V3(1.2, 1.1, 0.5)) end end -- schodkowa przekątna
		end
	end
	kostka(z, "granat", V3(0, 26.4, 0), V3(5.4, 0.9, 5.4))
	kostka(z, "listwa", V3(-4.1, 16.6, 0), V3(3.6, 0.9, 1.8))
	kostka(z, "czerw", V3(0, 27.8, 0), V3(1.2, 1.8, 1.2))
	swiatlo(z, ZLOTY, CF(0, 29.2, 0), V3(1.1, 1, 1.1))
end

---------------------------------------------------------------- kot astronauta: posąg, przód w −Z, wys. 13; jedna łapa w górze
local function astronauta(z)
	for _, s in { -1, 1 } do
		kostka(z, "granat", V3(s * 1.5, 0.5, -0.4), V3(2.4, 1, 3.4))
		kostka(z, "biel", V3(s * 1.5, 1.9, 0), V3(2.1, 1.8, 2.4))
		z:pret(S.stal, V3(s * 2.2, 12.6, 0.2), V3(1.8, 1.6, 1.4)):pret(S.krysz2, V3(s * 2.2, 12.4, -0.55), V3(0.9, 0.9, 0.2)) -- uszy hełmu
	end
	z:pret(S.biel, V3(0, 4.6, 0), V3(5.2, 3.8, 3.4)):pret(S.granat, V3(0, 2.95, 0), V3(5.4, 0.6, 3.6)):pret(S.kadlub, V3(0, 5, 2.4), V3(4, 4, 1.8))
	z:pret(S.granat, V3(0, 4.9, -1.8), V3(2.8, 1.8, 0.4))
	for i, k in { "czerw", "neon", "zloto" } do kostka(z, k, V3(i * 0.8 - 1.6, 5.1, -2.1), V3(0.5, 0.7, 0.4)) end
	kostka(z, "biel", V3(-3.4, 4.6, 0), V3(1.6, 3.2, 1.9))
	kostka(z, "miedz", V3(-3.4, 2.6, 0), V3(1.8, 1, 2))
	kostka(z, "biel", V3(3.6, 6.4, 0), V3(1.9, 1.7, 1.9))
	kostka(z, "biel", V3(4.4, 8.4, 0), V3(1.7, 2.6, 1.8))
	kostka(z, "miedz", V3(4.4, 10.2, 0), V3(1.9, 1.2, 2))
	z:pret(S.stal, V3(0, 9.2, 0.8), V3(7, 5.4, 4.6)) -- hełm: skorupa i rama szyby, w środku pyszczek
	for _, s in { -1, 1 } do z:pret(S.stal, V3(s * 3.05, 9.2, -2.2), V3(0.9, 5.4, 1.4)):pret(S.stal, V3(0, 9.2 + s * 2.3, -2.2), V3(5.2, 0.8, 1.4)) end
	z:obszar("k_buzia1", CF(0, 7.3, -1.56), 5.2, 3.8)
	kostka(z, "stal", V3(-3.9, 11, 1), V3(0.7, 1.2, 1.4))
	kostka(z, "granat", V3(-3.9, 12.8, 1), V3(0.35, 2.4, 0.35))
	swiatlo(z, CYJAN, CF(-3.9, 14.2, 1), V3(0.7, 0.7, 0.7))
end

---------------------------------------------------------------- drobiazgi
local KEPA = { { 0, 0, 5.6, 2, 0, 0 }, { -1.9, -0.3, 3.8, 1.5, 0, 0.22 }, { 1.8, 0.3, 4.4, 1.6, 0, -0.18 }, { 0.5, -1.7, 2.6, 1.3, 0.24, -0.08 }, { -0.7, 1.7, 3, 1.4, -0.22, 0.06 } } -- x, z, wysokość, grubość, pochylenie
local function krysztaly(z, a, b) -- wys. 7.5
	for i, q in KEPA do
		local cf, n = CF(q[1], 0, q[2]) * KAT(q[5], 0, q[6]), if i == 3 or i == 4 then b else a
		kos(z, n, cf * CF(0, q[3] / 2 - 0.2, 0), V3(q[4], q[3], q[4]))
		kos(z, n, cf * CF(0, q[3] + 0.18 * q[3] / 2 - 0.2, 0), V3(q[4] * 0.62, q[3] * 0.18, q[4] * 0.62))
		kos(z, n, cf * CF(0, q[3] * 1.24 - 0.2, 0), V3(q[4] * 0.3, q[3] * 0.12, q[4] * 0.3))
	end
end
local function krysztalek(z, a, cf, m) -- mały, wys. 2.4
	cf, m = cf or CF(), m or 1
	for _, q in { { 0, 0.8, 0, 0.9, 1.6 }, { 0, 1.9, 0, 0.5, 0.6 }, { 0.75, 0.45, 0.3, 0.6, 0.9 } } do kos(z, a, cf * CF(q[1] * m, q[2] * m, q[3] * m), V3(q[4], q[5], q[4]) * m) end
end
local function krater(z, r, h) -- wał z klocków, w środku ciemniejszy pył; r: promień w studach
	local a = r * 0.42
	for i = 0, 3 do
		local cf = KAT(0, i * pi / 2, 0)
		kos(z, "pyl", cf * CF(0, h / 2, -r), V3(2 * a + 0.4, h, 1.5))
		kos(z, "pyl", cf * CF(a + 0.9, h / 2 - 0.06, -r + 0.9), V3(1.9, h, 1.5))
		kos(z, "pyl", cf * CF(r - 0.9, h / 2 - 0.12, -a - 0.9), V3(1.5, h, 1.9))
	end
	z:gladz(S.pyl2, -r + 0.6, r - 0.6, -a, a, 0.05):gladz(S.pyl2, -a, a, -r + 0.6, -a, 0.05):gladz(S.pyl2, -a, a, a, r - 0.6, 0.05)
	for _, x in { -1, 1 } do for _, q in { -1, 1 } do z:gladz(S.pyl2, min(x * a, x * (a + 1.2)), max(x * a, x * (a + 1.2)), min(q * a, q * (a + 1.2)), max(q * a, q * (a + 1.2)), 0.05) end end
end
local function lazik(z) -- wys. 5, przód w −Z
	for _, s in { -1, 1 } do for i = -1, 1 do kostka(z, "granat", V3(s * 1.9, 0.75, i * 2), V3(0.9, 1.5, 1.5)) kostka(z, "stal", V3(s * 2.4, 0.75, i * 2), V3(0.2, 0.7, 0.7)) end end
	kostka(z, "kadlub", V3(0, 1.3, 0), V3(2.8, 0.6, 5))
	kostka(z, "stal", V3(0, 2.2, 0.2), V3(3.4, 1.2, 4.6))
	z:obszar("bateria", CF(0, 2.86, -0.7) * KAT(pi / 2, 0, 0), 3.2, 3)
	kostka(z, "stal", V3(0, 3.6, -1.5), V3(0.4, 1.6, 0.4))
	kostka(z, "biel", V3(0, 4.6, -1.6), V3(1.9, 1.1, 1.1), "s_okna_2b")
	kostka(z, "miedz", V3(1.2, 3.3, 2), V3(0.3, 2.2, 0.3))
	kostka(z, "czerw", V3(1.2, 4.5, 2), V3(0.6, 0.5, 0.6))
end
local function bateria(z) -- panel słoneczny na nodze, wys. 7, pochylony ku −Z
	kostka(z, "granat", V3(0, 0.3, 0), V3(2.4, 0.6, 2.4))
	kostka(z, "stal", V3(0, 2.4, 0), V3(0.7, 4.2, 0.7))
	local cf = CF(0, 4.8, 0) * KAT(-0.75, 0, 0)
	kos(z, "stal", cf, V3(8, 0.4, 5.6))
	z:obszar("bateria", cf * CF(0, 0.23, -2.6) * KAT(pi / 2, 0, 0), 7.6, 5.2)
end
local function maszt(z) -- jupiter stadionu, wys. 20, świeci w −Z
	kostka(z, "granat", V3(0, 0.8, 0), V3(3.4, 1.6, 3.4))
	for i = 0, 2 do kostka(z, if i == 1 then "listwa" else "kadlub", V3(0, 3.9 + 4.6 * i, 0), V3(1.5, 4.6, 1.5)) end
	kostka(z, "stal", V3(0, 6.2, 0), V3(2.1, 0.8, 2.1))
	kostka(z, "stal", V3(0, 10.8, 0), V3(2.1, 0.8, 2.1))
	local cf = CF(0, 17.2, -0.6) * KAT(-0.3, 0, 0)
	kos(z, "granat", cf, V3(9.2, 5.6, 1.2))
	for _, s in { -1, 1 } do
		kos(z, "stal", cf * CF(0, s * 2.9, -0.2), V3(10, 0.8, 1.8))
		kos(z, "stal", cf * CF(s * 4.7, 0, -0.2), V3(0.8, 5, 1.7))
		for i = -1, 1 do swiatlo(z, if (i + s) % 2 == 0 then BIALY else LOD, cf * CF(i * 2.8, s * 1.2, -0.7), V3(2.1, 1.7, 0.6)) end
	end
end
local function spodek(z) -- latający spodek, 12 studów średnicy; środek w zerze
	local function w(kol, r, y, h) z:walec(kol, -0.5, y / 0.75, -0.5, h / 0.75, r, true) end
	w(S.granat, 2.4, -1.5, 0.6)
	w(S.kadlub, 4.6, -0.9, 0.7)
	w(S.listwa_s, 6, -0.2, 0.9)
	w(S.stal, 4.4, 0.7, 0.7)
	w(S.krysz, 2.6, 1.4, 1.2)
	w(S.krysz, 1.7, 2.6, 0.8)
	for i = 0, 7 do swiatlo(z, if i % 2 == 0 then ZLOTY else CYJAN, KAT(0, i * pi / 4, 0) * CF(3.5, -1, 0), V3(0.8, 0.5, 0.8)) end
end
local function satelita(z)
	kostka(z, "zloto", V3(), V3(2.4, 3, 2.4))
	kostka(z, "stal", V3(0, 1.9, 0), V3(1.6, 0.8, 1.6))
	kostka(z, "granat", V3(0, 3, 0), V3(0.3, 1.6, 0.3))
	for _, s in { -1, 1 } do
		kostka(z, "stal", V3(s * 1.8, 0, 0), V3(1.4, 0.4, 0.4))
		for _, e in { 0, pi } do z:obszar("bateria", KAT(0, e, 0) * CF(s * 5.6, -1.6, -0.05), 6.4, 3.2) end
	end
end

local WIEZE = { -- dalekie miasto: { x, z, szerokość, głębokość, ile pięter, ostatnie jest węższe }
	{ 0, 0, 10, 10, 12 }, { -11, 3, 8, 8, 8 }, { 11, -2, 8, 10, 9 }, { -20, -4, 8, 8, 5 }, { 20, 4, 10, 8, 6 }, { 4, -10, 8, 6, 7 }, { -7, -9, 6, 6, 5 }, { 29, -3, 6, 6, 4 }, { -28, 2, 6, 6, 3 },
}
local function miasto(z)
	for i, q in WIEZE do
		for n = 0, q[5] - 1 do
			local w = if n == q[5] - 1 and i % 2 == 1 then 3 elseif n % 2 == 1 then 0 else 0.5
			kostka(z, if n == q[5] - 1 then "stal" elseif n % 2 == 1 then "okna" else "kadlub", V3(q[1], 1.12 + 2.25 * n, q[2]), V3(q[3] - w, 2.25, q[4] - w))
		end
		if i % 2 == 1 then
			kostka(z, "stal", V3(q[1], 2.25 * q[5] + 1.6, q[2]), V3(0.7, 3.2, 0.7))
			kostka(z, "neon", V3(q[1], 2.25 * q[5] + 3.7, q[2]), V3(1.3, 1.1, 1.3))
		end
	end
end

---------------------------------------------------------------- niebo: planeta z pierścieniem, księżyc, asteroidy, gwiazdy
local PASMA = { "pl_ciemny", "pl_ciemny", "pl_fiolet", "pl_ciemny", "pl_fiolet", "pl_fiolet", "pl_roz", "pl_brzosk", "pl_pomar", "pl_pomar", "pl_brzosk", "pl_pomar", "pl_brzosk", "pl_roz", "pl_pomar", "pl_roz", "pl_roz", "pl_roz" }
local function planeta(z) -- promień 10 pól (20 studów), środek w zerze; sama przednia połowa (+Z), bo z tyłu nikt jej nie zobaczy
	z:bryla(function(x, y, q)
		local h = (floor(y / 3) + 0.5) * 1.125
		if q < -4 or x * x + h * h + q * q > 101 then return nil end
		return S[PASMA[floor(y / 3) + 10 + (if sin(x * 0.55 + q * 0.4) > 0.75 then 1 else 0)] or "pl_fiolet"]
	end, -10, 10, -27, 27, -10, 10, { gladki = true })
end
local function pierscien(z) -- od 13 do 18 pól od środka, z przerwą; kilka brył lodu, żeby było widać, że się kręci
	z:bryla(function(x, y, q)
		local r = sqrt(x * x + q * q)
		if r < 13 or r > 18.2 or (r > 15 and r < 15.9) then return nil end
		return if r < 15 then S.pl_brzosk else S.pierscien
	end, -19, 19, 0, 2, -19, 19, { gladki = true, plytki = true })
	for i = 0, 6 do
		local a = i * 2 * pi / 7 + 0.3 * los(i, 3, 1)
		kos(z, if i % 2 == 0 then "krysz" else "aster", CF(33.5 * cos(a), 2.2, 33.5 * sin(a)) * KAT(0, a, 0), V3(3, 2.2, 2.6) * (0.8 + 0.5 * los(i, 4, 1)))
	end
end
local function ksiezyc(z) -- lodowy księżyc planety, promień 4 pola
	z:bryla(function(x, y, q)
		local h = (floor(y / 3) + 0.5) * 1.125
		if x * x + h * h + q * q > 17 then return nil end
		return if los(floor(x / 2), floor(y / 3), floor(q / 2)) > 0.72 then S.krysz else S.aster
	end, -5, 5, -12, 12, -5, 5, { gladki = true })
end
local function asteroida(z, w) -- ok. 20 × 13 × 16, środek w zerze
	z:bryla(function(x, y, q)
		local h = (floor(y / 3) + 0.5) * 1.125
		local r = (x / 5) ^ 2 + (h / 3.4) ^ 2 + (q / 4) ^ 2
		if r > 1 + 0.28 * sin(floor(x) * 1.3 + w) * cos(floor(q) * 1.1 + w * 2) + 0.14 * sin(h * 2 + w) then return nil end
		return if los(floor(x / 2), floor(y / 3) + w, floor(q / 2)) > 0.7 then S.aster2 else S.aster
	end, -6, 6, -12, 12, -5, 5, { gladki = true })
end
local function wyspa(z) -- zamieszkana asteroida: płaski wierzch w zerze, pod nim skała w kształcie stożka, na niej kopuła, kryształy i antena; ok. 24 × 26 × 20
	z:bryla(function(x, y, q)
		local h = floor(y / 3) + 0.5 -- warstwy co 3 płytki, od −5 do 0
		local r = sqrt((x / 6) ^ 2 + (q / 5) ^ 2) + 0.12 * sin(floor(x) * 1.7 + h) * cos(floor(q) * 1.3)
		if r > min(1, 1.08 + 0.19 * h) then return nil end
		if h > -1 then return S.pyl end
		return if los(floor(x / 2), h, floor(q / 2)) > 0.7 then S.aster2 else S.aster
	end, -7, 7, -15, 0, -6, 6, { gladki = true })
	for i, q in { { "granat", 9, 0.9 }, { "okna", 8.6, 2 }, { "stal", 8.6, 1.1 }, { "stal", 6.6, 1.3 }, { "biel", 3.8, 1 } } do krag(z, q[1], ({ 0.45, 1.9, 3.45, 4.65, 5.8 })[i], q[2], q[3]) end
	kostka(z, "granat", V3(0, 7.2, 0), V3(0.5, 1.8, 0.5))
	swiatlo(z, CYJAN, CF(0, 8.5, 0), V3(1, 1, 1))
	for i, q in { { 7.4, 2.6, 1.7 }, { -7, 3.2, 1.9 }, { -6.2, -4.4, 1.3 }, { 6, -4.6, 1.4 } } do krysztalek(z, if i % 2 == 0 then "krysz2" else "krysz", CF(q[1], 0, q[2]) * KAT(0, i, 0), q[3]) end
end
local function gwiazdy(z) -- krzyżyki z pięciu pikseli i pojedyncze piksele na kuli o promieniu 540, przodem do boiska: po dwa trójkąty na kwadrat
	z.w = "neon"
	for i = 1, 210 do
		local front = i <= 120 -- więcej nisko nad końcem świata: tam patrzy kamera gracza
		local a = if front then (los(i, 1, 7) - 0.5) * 2.4 else los(i, 1, 7) * 2 * pi
		local e = if front then 0.015 + 0.42 * los(i, 2, 7) ^ 1.5 else 0.06 + 1.1 * los(i, 2, 8)
		local cf = KAT(0, a, 0) * KAT(e, 0, 0) * CF(0, 0, -540) * KAT(0, pi, 0)
		local m, kol = (if i % 5 < 2 then 2 else 1.4) + 2.2 * los(i, 3, 7) ^ 3, if i % 11 == 0 then ZLOTY elseif i % 3 == 0 then LOD else BIALY
		if i % 5 < 2 then -- krzyżyk
			z:obszar("mp", cf * CF(0, -m / 2, 0), 3 * m, m, kol):obszar("mp", cf * CF(0, m / 2, 0), m, m, kol):obszar("mp", cf * CF(0, -1.5 * m, 0), m, m, kol)
		else
			z:obszar("mp", cf, m, m, kol)
		end
	end
	z.w = ""
end
local function mglawica(z) -- pikselowy obłok, który płynie za planetą z lewej w prawo do góry: kwadraty trochę jaśniejsze od nieba, na kuli tuż przed gwiazdami
	local K, R = 0.0125, 520 -- bok kwadratu w radianach
	for j = 0, 58 do
		local od, bylo = nil, nil
		for i = -104, 105 do
			local a, e = i * K, (j + 0.5) * K -- a rośnie w lewo
			local h = 1 - abs(e - 0.2 + 0.15 * a - 0.05 * sin(a * 3.3 + 0.6)) / (0.13 + 0.05 * sin(a * 2.3 + 2.4))
			h += 0.75 * (los(floor(i / 5), floor(j / 3), 5) - 0.5) + 0.35 * (los(floor(i / 2), j, 6) - 0.5)
			local n = if i > 104 or h < 0.36 then nil elseif h > 1.12 then "mgla4" elseif h > 0.88 then "mgla3" elseif h > 0.62 then "mgla2" else "mgla1"
			if n ~= bylo or (od and i - od >= 6) then -- sąsiednie kwadraty tej samej barwy to jeden prostokąt
				if bylo then
					local w = (i - od) * K
					z:obszar(bylo, KAT(0, od * K + w / 2 - K / 2, 0) * KAT(e, 0, 0) * CF(0, 0, -R) * KAT(0, pi, 0) * CF(0, -K * R / 2, 0), w * R * cos(e) + 0.1, K * R + 0.1)
				end
				od, bylo = i, n
			end
		end
	end
end
local function kometa(z) -- leci w −X, ogon z coraz mniejszych kostek
	for i, q in { { 0, 0, 5, BIALY }, { 5, 0.8, 4.4, CYJAN }, { 9.6, 1.4, 3.6, CYJAN }, { 13.6, 2.8, 2.8, LOD }, { 14, -0.4, 1.8, LOD }, { 17.4, 3, 2.2, LOD }, { 21, 4.4, 1.6, LOD }, { 24.4, 4.8, 1.1, LOD } } do swiatlo(z, q[4], CF(q[1], q[2], 0), V3(q[3], q[3], q[3])) end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local function n(o) o.barwy = NEON return o end
	b("neonBramy", neon_bramy, n({ cien = { 1, 1, 1 } }))
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, { cien = { 0.8, 1, 7 }, rozrzut = 0.04 }) end
	b("kopula", kopula, n({ cien = { 0.84, 1, 6 }, rozrzut = 0.02 }))
	b("stacja", stacja, n({ cien = { 0.84, 1, 6 }, rozrzut = 0.02 }))
	b("talerz", talerz, n({ cien = { 1, 1, 1 }, dno = true, rozrzut = 0.03 }))
	b("stopa", stopa, { cien = { 0.8, 1, 6 } })
	b("miasto", miasto, { cien = { 0.8, 1, 14 }, rozrzut = 0.05 })
	b("rakieta", rakieta, { cien = { 0.84, 1, 8 }, rozrzut = 0.03 })
	b("ogien", ogien, c.PLASKO)
	b("wiezaStart", wieza_startowa, n({ cien = { 0.8, 1, 10 } }))
	b("astronauta", astronauta, n({ cien = { 0.84, 1, 5 }, rozrzut = 0 }))
	b("krysz1", function(z) krysztaly(z, "krysz", "krysz") end, { cien = { 0.82, 1, 4 } })
	b("krysz2", function(z) krysztaly(z, "krysz2", "siedz") end, { cien = { 0.82, 1, 4 } })
	b("krysz3", function(z) krysztaly(z, "krysz", "krysz2") end, { cien = { 0.82, 1, 4 } })
	b("maly1", function(z) krysztalek(z, "krysz") end, { cien = { 0.82, 1, 1.5 } })
	b("maly2", function(z) krysztalek(z, "krysz2") end, { cien = { 0.82, 1, 1.5 } })
	b("rzadek", function(z) -- kryształki między płotem a trybuną, jeden kawałek na stronę
		for i = 0, 10 do krysztalek(z, if i % 2 == 0 then "krysz" else "krysz2", CF(0.2 * sin(i * 2), 0, (T(1) - T(0)) * (-36 + i * 7.2) + 2 * los(i, 1, 3)) * KAT(0, i, 0), 0.5 + 0.3 * los(i, 2, 3)) end
	end, { cien = { 0.82, 1, 1.5 } })
	b("krater1", function(z) krater(z, 4.4, 1) end, { cien = { 0.92, 1, 1 } })
	b("krater2", function(z) krater(z, 2.9, 0.7) end, { cien = { 0.92, 1, 1 } })
	b("lazik", lazik, { cien = { 0.8, 1, 2.5 } })
	b("bateria", bateria, { cien = { 0.8, 1, 4 } })
	b("maszt", maszt, n({ cien = { 0.8, 1, 8 } }))
	b("wyspa", wyspa, n({ cien = { 1, 1, 1 }, rozrzut = 0.05, dno = true }))
	b("spodek", spodek, n({ cien = { 1, 1, 1 }, dno = true }))
	b("satelita", satelita, { cien = { 1, 1, 1 } })
	b("planeta", planeta, { cien = { 1, 1, 1 }, rozrzut = 0.05 })
	b("pierscien", pierscien, { cien = { 1, 1, 1 }, rozrzut = 0.08 })
	b("ksiezyc", ksiezyc, { cien = { 1, 1, 1 }, rozrzut = 0.05, dno = true })
	for i = 1, 2 do b("asteroida" .. i, function(z) asteroida(z, i * 2) end, { cien = { 1, 1, 1 }, rozrzut = 0.06, dno = true }) end
	b("gwiazdy", gwiazdy, n({ cien = { 1, 1, 1 } }))
	b("mglawica", mglawica, { cien = { 1, 1, 1 }, zGory = true })
	b("kometa", kometa, n({ cien = { 1, 1, 1 } }))
end
local WKR, WKO = { 3, 4.5, 2, 7.5 }, { 10, 9, 5, 12 } -- zasłony: kryształy, kopuła
local SK, SR = { "skala", "skala2" }, { "aster" }
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function rusza(n, f, sk) c.rusza(k.daj(n, f(0), sk), f) end -- stoi tam, gdzie zaczyna się ruch: daleki pas się nie rusza
	local function krysz(i, x, z, sk, kat, y) daj("krysz" .. i, x, z, { sk = sk, kat = kat, y = y, cien = if y then nil else 3.4, wys = WKR }) end

	for _, x in { -1, 1 } do -- światła wejścia
		local x0, z0 = x * c.LD.PRZEJSCIE.x, c.LD.KROK + c.LD.PRZEJSCIE.luk
		Swiat.zaslona(k.daj("neonBramy", CF(x0, 0, z0) * KAT(0, pi, 0)).cz, { { V3(x0 - 9, -1, z0 - 2.6 + zl), V3(x0 + 9, 20, z0 + 2.6 + zl) } })
	end

	-- koniec świata: stacja, koty astronauci, rakieta z wieżą, antena
	Swiat.zaslona(k.daj("stacja", CF(0, 0, -68) * KAT(0, pi, 0)).cz, { { V3(-16, 0, -80 + zl), V3(16, 11, -56 + zl) } })
	c.cien(0, -68, 13, 8, 6, 0.42)
	-- rakieta: pół minuty stoi, potem startuje w niebo, wraca i ląduje; długi płomień chowa się na postoju w ziemi
	local function lot(t)
		local u = t % 52
		if u < 30 then return 0 end
		u = if u < 41 then (u - 30) / 11 elseif u < 42 then 1 else (52 - u) / 10
		return 330 * u * u * u
	end
	c.cien(LX, LZ, 2.4, 2.4, 7)
	rusza("rakieta", function(t) return CF(LX, lot(t), LZ) * KAT(0, pi - 0.35, 0) end)
	rusza("ogien", function(t) return CF(LX, lot(t) + 1.9 + 0.2 * sin(t * 9), LZ) * KAT(0, t * 2.2, 0) end)
	daj("wiezaStart", LX + 10.5, LZ - 3, { kat = -0.2, cien = 4, wys = { 3, 14, 3, 28 } })
	daj("stopa", -LX, LZ, { cien = 7, wys = { 4, 10, 0, 10 } })
	local ant = CF(-LX, 11.6, LZ) * KAT(0, pi + 0.5, 0)
	rusza("talerz", function(t) return ant * KAT(0, 0.5 * sin(t * 0.22), 0) * KAT(-0.95, 0, 0) * CF(0, 1.6, 0) end, 1.05)
	for _, x in { -1, 1 } do
		daj("astronauta", x * 22.5, -59.4, { sk = 0.95, kat = pi - x * 0.28, cien = 4.4, wys = { 4.5, 8, 4.5, 13 } })
		k.daj("wieza", CF(x * (c.LD.HX + 1), 0, c.LD.KONIEC - 1))
		krysz(if x > 0 then 1 else 3, x * 32, -66, 1.3, x)
		krysz(if x > 0 then 3 else 1, x * (31 + DX), -45, 0.95, 2 * x)
		krysz(2, x * 64, -44, 1.5, x)
		krysz(if x > 0 then 2 else 1, x * 63, -70, 1.7, 1 + x)
		daj("krater1", x * 57, -34, { cien = 2 })
		daj("krater2", x * (37 + DX), -39, { cien = 1.5 })
		daj("maly2", x * 13, -55, { sk = 1.1, kat = x, cien = 1, male = true })
		daj("maly1", x * (30.6 + DX), -33.4, { sk = 1.2, kat = x, cien = 1, male = true })
	end
	c.C.sciana(c, V3(-c.LD.HX, 0, c.LD.KONIEC), V3(c.LD.HX, 0, c.LD.KONIEC), pi)
	c.C.boki(c, c.LD.KONIEC, c.LD.DO)

	-- niebo
	local SKALA, P = 2.5, CF(0, 38, -420) * KAT(0, 0, 0.3) * KAT(0.24, 0, 0) -- pochylona ku patrzącemu, prawe ramię pierścienia w górze
	k.daj("planeta", P, SKALA)
	rusza("pierscien", function(t) return P * KAT(0, t * 0.05, 0) end, SKALA)
	rusza("ksiezyc", function(t) return CF(-118 + 5 * sin(t * 0.09), 66 + 3 * cos(t * 0.11), -400) * KAT(0.2, t * 0.06, 0) end, 1.4)
	for _, n in { "gwiazdy", "mglawica" } do Swiat.drobne(k.daj(n, CF()).cz, zl - 40) end -- z poprzednich pasów, w dzień, gwiazd nie widać
	rusza("kometa", function(t) -- krąży; połowę drogi ma pod horyzontem
		local a = 0.13 * t + 0.9
		return CF(200 * cos(a), -10 + 105 * sin(a), -330) * KAT(0, 0, math.atan2(105 * cos(a), -200 * sin(a)) + pi)
	end)

	-- skały po bokach, a na nich kopuły, kryształy i panele (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * 58, C.taras(q[3]), 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 3, -0.5, "kopula", 0.72 }, { 1, -5, 3.5, "krysz1", 0.9 }, { 2, 3, 0, "krysz2", 1.35 }, { 2, 8, -5, "bateria", 0.9 }, { 2, -5, -3.4, "krysz1", 0.8 }, { 3, 6, -2, "krysz3", 1.2 }, { 3, -2.6, 2.6, "bateria", 0.9 },
		{ 4, 3, 0, "krysz3", 1.35 }, { 4, -5, -3.4, "krysz2", 0.8 }, { 4, 8, 5, "bateria", 0.9 }, { 5, 3, -0.5, "kopula", 0.72 }, { 5, -4.8, 3.4, "krysz1", 0.9 }, { 6, 6, -2, "krysz1", 1.2 }, { 6, -2.6, 2.6, "krysz2", 0.9 },
	} do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		if q[4] == "kopula" then daj("kopula", x, z, { y = y, sk = q[5], kat = i, wys = WKO })
		elseif q[4] == "bateria" then daj("bateria", x, z, { y = y, sk = q[5], kat = -TARASY[q[1]][1] * 0.9 + pi, wys = { 4, 7, 0, 7 } })
		else krysz(tonumber(string.sub(q[4], 6)), x, z, q[5], i, y) end
	end

	-- przy wejściu i wzdłuż płotu
	for _, x in { -1, 1 } do
		krysz(if x > 0 then 1 else 2, x * (33.6 + DX), 63.6 + DZ, 0.9, x)
		krysz(if x > 0 then 3 else 1, x * (45 + 0.5 * DX), 47 + DZ, 0.8, x + 1)
		daj("krater1", x * (40 + DX), 57 + DZ, { cien = 2 })
		daj("krater2", x * (32.6 + DX), 53 + DZ, { cien = 1.5 })
		daj("krater2", x * (45 + 0.5 * DX), T(14 * x), { cien = 1.5, sk = 1.1 })
		daj("rzadek", x * (28.95 + DX), T(12), { kat = if x > 0 then 0 else pi, male = true })
	end
	for _, x in { -1, 1 } do for _, q in { -27, 17 } do daj("maszt", x * (39.6 + DX), T(q), { kat = x * 1.1, cien = 2.2, wys = { 2, 8, 2, 20 } }) end end -- jupitery za trybunami
	daj("lazik", -40.5 - DX, -27.5, { sk = 1.25, kat = pi - 0.7, cien = 3.4, wys = { 3, 5, 0, 5 } })
	daj("lazik", 41 + DX, T(33), { sk = 1.1, kat = 1.2, cien = 3.2, wys = { 3, 5, 0, 5 } })

	-- dookoła: asteroidy, dalekie skały z kopułami, spodek, satelita, mgławice
	for i, q in { { 92, 34, -120, 1.2 }, { 150, 52, -210, 2.2 }, { -170, 60, -130, 2.4 }, { -120, 22, 24, 1.6 }, { 124, 26, -6, 1.8 }, { 118, 48, 60, 1.3 }, { -112, 46, 66, 1.2 } } do
		local cf = CF(q[1], q[2], q[3])
		rusza("asteroida" .. (i % 2 + 1), function(t) return cf * CF(0, 1.6 * sin(t * 0.5 + i * 1.9), 0) * KAT(0.2 * sin(t * 0.13 + i), t * (if i % 2 == 0 then 0.05 else -0.06) + i, 0.15) end, q[4])
	end
	c.C.pagorki(c, { { -122, 44, 48, 18, SK }, { 124, -40, 50, 20, SK }, { -132, -56, 56, 26, SR }, { 150, 40, 62, 26, SR }, { -104, -160, 62, 6, SK }, { 104, -160, 62, 6, SR } })
	k.daj("kopula", CF(-120, 14.5, -54), 1.7)
	k.daj("kopula", CF(122, 15.5, -42), 1.6)
	for i, q in { { -63, 27, -188, 1.05 }, { -104, 22, -112, 0.9 }, { 128, 34, -96, 1.2 } } do
		rusza("wyspa", function(t) return CF(q[1], q[2] + 1.4 * sin(t * 0.42 + i * 2), q[3]) * KAT(0.05 * sin(t * 0.3 + i), 0.12 * sin(t * 0.1) + 0.4 * i, 0.05 * cos(t * 0.27 + i)) end, q[4])
	end
	rusza("spodek", function(t) -- krąży za końcem świata, tam gdzie patrzy strzelec; nad boisko nie wlatuje, żeby nie wszedł w popis skilla
		local a = 0.21 * t
		return CF(66 * sin(a), 27 + 2.2 * sin(t * 0.8), -116 + 34 * cos(a)) * KAT(0.10 * cos(a), t * 0.7, -0.10 * sin(a))
	end)
	rusza("satelita", function(t) return CF(84 + 6 * sin(t * 0.1), 44 + 3 * sin(t * 0.17), -170) * KAT(0.3, t * 0.12, 0.4) end, 2)
	for _, x in { -1, 1 } do k.daj("miasto", CF(x * 104, 3, -158) * KAT(0, if x > 0 then pi - 0.5 else 0.4, 0), 1.25) end
	local barwy = c.s.barwy -- neony i gwiazdy nie gasną w nastroju „noc”: wtedy świecą najładniej
	for i = #barwy, 1, -1 do if barwy[i].p.Material == Enum.Material.Neon then table.remove(barwy, i) end end
end
return st
