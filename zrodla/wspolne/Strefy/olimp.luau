--!optimize 2
-- PAS 9, SKY OLYMPUS Z KLOCKÓW: ostatni pas i koniec świata, stadion na chmurach. Z daleka poznaje się go po złotym kocie w wieńcu, który siedzi z piłką przed wielką świątynią.
-- Wejście to dwie marmurowe bramy ze złotymi ślimacznicami i misami ognia. Po bokach biegną akwedukty i kolumny ze zniczami, w rogach stoją okrągła świątynia i złoty puchar, nad chmurami latają wyspy z wodospadami.
-- Marmur jest szary i ciepły, chmury chłodne i niebieskawe, a za kolumnami jest ciemny fiolet: dzięki temu biel ma kształt, a najjaśniejsze na ekranie zostają linie boiska.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasOlimp")), "rbxassetid://132651392243811", "rbxassetid://134387230054951", "rbxassetid://136940175157184")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local KOT = 0.88 -- skala posągu
local PRZOD = pi -- rzeczy z przodem w −Z obrócone do gracza

---------------------------------------------------------------- klocki
local function kos(z, skora, cf, r) -- klocek obrócony dowolnie, bez spodu, całe pola skóry rozciągnięte na ścianki: 10 trójkątów (z:pret ma 25–40)
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	z:obszar(n, cf * CF(0, -y, -w), r.X, r.Y):obszar(n, cf * CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y)
	for _, s in { -1, 1 } do z:obszar(n, cf * CF(s * x, -y, 0) * KAT(0, -s * pi / 2, 0), r.Z, r.Y) end
	z:obszar(if skora == "kolumna" then "s_marmur_2b" else n, cf * CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z)
end
local function kostka(z, skora, p, r) kos(z, skora, CF(p), r) end
local function krag(z, skora, p, w, h) -- okrągły stopień o średnicy w, dół w p: dwa klocki na krzyż, 20 trójkątów
	kostka(z, skora, p + V3(0, h / 2, 0), V3(w, h, w * 0.62))
	kostka(z, skora, p + V3(0, h / 2 - 0.02, 0), V3(w * 0.68, h - 0.04, w * 0.95)) -- niższy o włos, żeby wierzchy nie leżały w jednym miejscu
end
local function blok(z, kol, x0, x1, y0, h, z0, z1, gladki) -- rząd klocków wzdłuż X (studa), po ok. 8 studów
	local n = max(1, math.round((x1 - x0) / 8))
	local d = (x1 - x0) / n
	for i = 0, n - 1 do z:klocek(kol, (x0 + d * i) / 2, y0 / 0.75, z0 / 2, d / 2, h / 0.75, (z1 - z0) / 2, gladki ~= false) end
end
local function belka(z, skora, x0, x1, y, h, z0, z1, gora) -- długa belka widziana tylko z przodu (−Z): przód i wierzch z pól po 8 studów, do tego końce; ok. 4 trójkąty na pole
	local n = "s_" .. skora .. "_4" .. (if h < 1.1 then "p" else "b")
	local ile = max(1, math.round((x1 - x0) / 8))
	local d = (x1 - x0) / ile
	for i = 0, ile - 1 do
		local x = x0 + d * (i + 0.5)
		z:obszar(n, CF(x, y, z0), d, h)
		if gora ~= false then z:obszar(n, CF(x, y + h, z0) * KAT(pi / 2, 0, 0), d, min(z1 - z0, gora or 99)) end
	end
	for _, s in { -1, 1 } do z:obszar(n, CF(if s > 0 then x1 else x0, y, (z0 + z1) / 2) * KAT(0, -s * pi / 2, 0), z1 - z0, h) end
end
local function kolumna(z, x, q, y, h, d) -- cokół, żłobiony trzon, złota głowica; stoi na y, wys. h, trzon gruby na d: 90 trójkątów
	kostka(z, "cien", V3(x, y + 0.4, q), V3(d + 1.3, 0.8, d + 1.3))
	kostka(z, "marmur", V3(x, y + 1.1, q), V3(d + 0.6, 0.6, d + 0.6))
	krag(z, "kolumna", V3(x, y + 1.4, q), d, h - 3.2)
	kostka(z, "zloto", V3(x, y + h - 1.55, q), V3(d + 0.5, 0.5, d + 0.5))
	kostka(z, "zloto", V3(x, y + h - 0.95, q), V3(d + 1.7, 0.7, d + 0.8))
	for _, s in { -1, 1 } do kostka(z, "braz", V3(x + s * (d / 2 + 0.45), y + h - 1.5, q), V3(0.9, 0.7, d + 0.9)) end -- ślimacznice
	kostka(z, "marmur", V3(x, y + h - 0.3, q), V3(d + 1.4, 0.6, d + 1.4))
end
local function misa(z, p, m) -- złota misa na ogień: wys. 2.5 m, brzeg 5.2 m
	for _, q in { { 0, 1.8, 0.5, "braz" }, { 0.5, 2.6, 0.6, "zloto" }, { 1.1, 4.2, 0.7, "zloto" }, { 1.8, 5.2, 0.7, "braz" } } do krag(z, q[4], p + V3(0, q[1] * m, 0), q[2] * m, q[3] * m) end
end
local OGIEN = { -- x, y, z, szer., wys.
	{ "zolty", 0, 0.6, 0, 3.6, 1.2 }, { "zolty", 0.2, 1.8, 0, 2.7, 1.2 }, { "pomar", -0.1, 2.9, 0.1, 2.5, 1.1 }, { "pomar", 0.3, 4, 0, 1.7, 1.2 }, { "czerw", 0.1, 5.1, 0, 1.1, 1.1 }, { "czerw", 0.5, 6.4, 0.2, 0.55, 0.6 },
	{ "pomar", 1.6, 1.5, 0.5, 1.1, 1.9 }, { "czerw", 1.7, 2.8, 0.5, 0.7, 0.8 }, { "pomar", -1.5, 1.7, -0.5, 1.1, 2.3 }, { "czerw", -1.5, 3.2, -0.5, 0.7, 0.8 }, { "pomar", 0.3, 1.4, -1.6, 1.2, 1.7 }, { "pomar", -0.4, 1.4, 1.6, 1.1, 1.5 },
}
local function plomien(z, p, m) for _, q in OGIEN do kostka(z, q[1], p + V3(q[2], q[3], q[4]) * m, V3(q[5], q[6], q[5]) * m) end end -- wys. 6.7 m
local function galazka(z, cf, s, ile) -- złota gałązka lauru: rośnie z cf w +Y i zagina się w stronę s, przód w −Z
	for i = 0, ile - 1 do
		local a = s * (0.55 - 0.24 * i)
		cf *= KAT(0, 0, s * -0.24)
		kos(z, "braz", cf * CF(0, 0.55, 0), V3(0.35, 1.2, 0.4))
		for _, e in { -1, 1 } do kos(z, if e == s then "zloto" else "braz", cf * CF(e * 0.62, 0.75, -0.06 * e) * KAT(0, 0, -e * 0.75), V3(0.66, 1.3, 0.5)) end
		cf *= CF(0, 1.1, 0)
	end
	kos(z, "zloto", cf * CF(0, 0.5, 0), V3(0.66, 1.2, 0.5))
end

local st = {
	Mi = Mi, ziemia = RGB(208, 217, 244), cien = RGB(34, 66, 70), linie = RGB(255, 255, 252), biel = S.biel, flaga = S.szafir,
	odmiany = { plyta = { "plyta1", "plyta1", "plyta2" }, puch = { "puch1", "puch1", "puch1", "puch2" } },
	trybuna = { S.cien, S.siedz },
	sciezka = { S.zloto, S.braz }, szyld = { y = 13.2, z = -3, rama = S.zloto, rama2 = S.zloto },
}
function st.pole(x, z) -- przy boisku marmurowa posadzka, dalej chmury; brzeg schodkowy
	return if abs(x) < 41 + DX + 2 * floor(3 * los(floor(z / 4), if x > 0 then 1 else 2, 5)) then "plyta" else "puch"
end
function st.slupek(z, q, i) -- marmurowy słupek ze złotą czapką
	kostka(z, "marmur", V3(0, 0.9, q), V3(0.9, 1.8, 0.9))
	kostka(z, "zloto", V3(0, 2.1, q), V3(1.2, 0.6, 1.2))
end
function st.przeslo(z, q, dl) kostka(z, "braz", V3(0, 1.25, q), V3(0.5, 0.75, dl - 0.9)) end

---------------------------------------------------------------- ściana: arkada, przez którą widać niebo; na granicy pasów kolumna ze zniczem
function st.mur(z, i)
	z:bryla(function(x, y)
		local e = floor(x + 4)
		local filar = e % 4 == 0
		if y < 3 then return S.cien end
		if y > 12 and y < 13 then return S.zloto end
		if y > 13 then return S.marmur end
		return if filar or (y > 9 and e % 4 ~= 2) then S.marmur else nil
	end, -4, 5, 0, 15, 0, 1, { wzdluz = "x", gladki = true })
	for _, x in { -3.5, 0.5, 4.5 } do kostka(z, "marmur", V3(x * 2, 11.8, 1), V3(2, 1.2, 1.6)) end
	if i == 2 then
		kostka(z, "granat", V3(1, 6.4, -0.1), V3(3, 4, 0.3))
		z:obszar("wieniec", CF(1, 4.3, -0.28), 3.3, 4.2)
	end
end
function st.wieza(z)
	kostka(z, "cien", V3(0, 0.75, 0), V3(5.4, 1.5, 5.4))
	kolumna(z, 0, 0, 1.5, 14, 2.8)
	misa(z, V3(0, 15.5, 0), 1)
	plomien(z, V3(0, 17.8, 0), 0.9)
end

---------------------------------------------------------------- wejście: nogi z tarczą i ślimacznicami, belka, mały fronton, misy na barkach
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		z:pret(S.cien, V3(x, 0.65, 0), V3(5.6, 1.3, 5.6)):pret(S.zloto, V3(x, 2.05, 0), V3(5, 1.5, 5)):pret(S.marmur, V3(x, 5.9, 0), V3(4.1, 6.2, 4.1))
		for i = 0, 3 do
			local cf = CF(x, 0, 0) * KAT(0, i * pi / 2, 0)
			z:obszar("meander", cf * CF(0, 1.45, -2.52), 4.4, 1.15)
			if i % 2 == 0 then z:obszar("wieniec", cf * CF(0, 3.2, -2.08), 3.5, 4.5) end
		end
		z:pret(S.zloto, V3(x, 8.9, 0), V3(6.4, 1.2, 4.9))
		for _, e in { -1, 1 } do -- ślimacznica: kwadratowa spirala z klocków
			local w = x + e * 2.75
			z:pret(S.zloto, V3(w, 8, 0), V3(2, 2, 5))
			for _, q in { -1, 1 } do
				kostka(z, "braz", V3(w, 7.95, q * 2.52), V3(1.3, 1.3, 0.12))
				kostka(z, "zloto", V3(w - e * 0.1, 7.95, q * 2.6), V3(0.7, 0.7, 0.14))
			end
		end
	end
	blok(z, S.marmur, -10, 10, 9.5, 2.25, -2.3, 2.3)
	blok(z, S.marmur, -10, 10, 11.75, 2.25, -2.3, 2.3)
	blok(z, S.zloto, -10.6, 10.6, 14, 0.75, -2.8, 2.8)
	blok(z, S.marmur, -10.2, 10.2, 14.75, 0.75, -2.5, 2.5)
	for i, w in { 4.6, 3.1, 1.6 } do -- fronton
		local y = 15.5 + 1.4 * (i - 1)
		z:pret(S.marmur, V3(0, y + 0.7, 0), V3(2 * w - 2, 1.4, 2.4))
		for _, s in { -1, 1 } do kostka(z, "zloto", V3(s * (w - 0.75), y + 0.7, 0), V3(1.5, 1.4, 3.2)) end
	end
	kostka(z, "zloto", V3(0, 20.3, 0), V3(1.6, 1.2, 1.6))
	for _, q in { 0, pi } do z:obszar("lapa", KAT(0, q, 0) * CF(0, 15.7, -1.24), 2.9, 2.4) end
	for _, s in { -1, 1 } do
		misa(z, V3(s * 7.7, 15.5, 0), 0.95)
		galazka(z, CF(s * 10.9, 10, -2.9) * KAT(0, 0, -s * 0.62), -s, 5) -- laur obejmuje szyld
	end
end

---------------------------------------------------------------- chmury za trybunami: trzy kawałki 36 × 28 studów
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 3.5, -0.5, 6, 3 }, { -2.4, 4, 2.8, 1 } },
	{ { 5, 1, 5, 4 }, { -1.6, -3.6, 2.8, 1 } },
	{ { 4.5, -2, 5, 3 }, { 0, 3.6, 3, 2 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do h = max(h, floor(q[4] * min(1, 1.6 * (1 - ((x - q[1]) ^ 2 + (z - q[2]) ^ 2) / q[3] ^ 2)) + 0.6)) end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e < n then (if e == n - 1 then S.chm elseif e == 0 then S.chm3 else S.chm2) else nil
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z
local function klab(z) -- kłąb chmury, ok. 11 × 5 × 7
	for _, q in { { 0, 0, 5.6, 4.6 }, { -3, 0.7, 4.4, 3 }, { 3.1, -0.5, 4.6, 3.4 }, { -1.3, -1.8, 4, 2.2 }, { 1.6, 2, 3.6, 2.4 }, { 5.2, 0.6, 2.6, 1.5 }, { -5, -0.4, 2.4, 1.3 } } do
		kostka(z, "chm", V3(q[1], q[4] / 2, q[2]), V3(q[3], q[4], q[3] * 0.9))
	end
end

---------------------------------------------------------------- znak pasa: świątynia i złoty kot
local function swiatynia(z) -- 76 × 34, przód w −Z, rząd kolumn na z = 0; tyłu nie ma, bo nikt tam nie dojdzie
	for i = 0, 2 do belka(z, if i == 1 then "cien" else "marmur", 1.4 * i - 38, 38 - 1.4 * i, 1.5 * i, 1.5, 1.6 * i - 7, 7, if i < 2 then 2 else nil) end
	for y = 0, 3 do for i = 0, 8 do z:obszar("s_wnetrze_4b", CF((i - 4) * 8, 4.5 + 3.75 * y, 6), 8, 3.75) end end
	for _, s in { -1, 1 } do
		for i, x in { 13.4, 20.2, 27, 33.8 } do
			kolumna(z, s * x, 0, 4.5, 15, 3.2)
			if i < 4 then z:obszar("wieniec", CF(s * (x + 3.4), 8.6, 5.9), 3.7, 5) end
		end
		kostka(z, "marmur", V3(s * 35, 12, 5), V3(2.6, 15, 3)) -- narożny filar
		kostka(z, "zloto", V3(s * 36.4, 25.7, -1), V3(2, 2.6, 2)) -- ozdoby na rogach dachu
		kostka(z, "zloto", V3(s * 36.4, 27.4, -1), V3(1, 0.9, 1))
	end
	belka(z, "marmur", -36.5, 36.5, 19.5, 2.25, -2.4, 6, false)
	belka(z, "zloto", -36.8, 36.8, 21.75, 1.5, -2.7, 6, false)
	for i = 0, 8 do z:obszar("meander", CF((i - 4) * 8, 21.8, -2.76), 8, 1.4) end
	belka(z, "marmur", -38, 38, 23.25, 1.1, -3.8, 6)
	for i = 0, 4 do -- fronton: w głębi marmur w cieniu, po brzegach wysunięte jasne stopnie ze złotą krawędzią
		local w, y = 37 - 7 * i, 24.35 + 1.5 * i
		if i < 4 then belka(z, "cien", 7 - w, w - 7, y, 1.5, -1.2, 0, false) end
		for _, s in { -1, 1 } do
			local a, e = min(s * w, s * (w - 8)), max(s * w, s * (w - 8))
			belka(z, "marmur", a, e, y, 1.1, -3, 6, false)
			belka(z, "zloto", a, e, y + 1.1, 0.4, -3.3, 6)
		end
	end
	kostka(z, "zloto", V3(0, 32.4, -0.5), V3(4, 1.1, 4))
	kostka(z, "zloto", V3(0, 33.7, -0.5), V3(2, 1.5, 2))
end
local function kot(z) -- posąg w polach 2 × 0.75 × 2, przód w −Z, siedzi na zerze, wys. 29; stawiany w skali KOT
	z:bryla(function(x, y, q)
		local a = abs(x)
		if y > 32 then -- uszy
			local w = 1.9 - (y - 32) * 0.24
			return if q > -1 and q < 1 and abs(a - 3.5) < w then (if q < 0 and y < 37 and abs(a - 3.5) < w - 0.8 then S.roz else S.kot) else nil
		end
		if y > 17 and (a / 5.4) ^ 4 + ((y - 25.4) / 8.2) ^ 4 + (q / 3.9) ^ 4 < 1 then return if y < 21 and q < -3 and a < 2 then S.kotj else S.kot end -- głowa z jasnym pyszczkiem
		if a > 2 and a < 5 and q < -3 and q > -5 and y < 3 then return S.kotj end -- łapy
		if y < 7 and ((a - 4) / 2.2) ^ 2 + ((q + 0.6) / 3.2) ^ 2 + (y / 9) ^ 2 < 1 then return S.kot end -- uda
		if y > 6 and y < 13 and a > 1.9 and a < 4.1 and q > -4 and q < -1 then return S.kot end -- ramiona trzymają piłkę
		if y > 15 and y < 18 and x * x + (q - 0.3) ^ 2 * 1.3 < 15 then return S.szafir end -- wstęga na szyi oddziela głowę od tułowia
		if y < 18 and (x / (4.1 - y * 0.05)) ^ 2 + ((q - 0.4) / (3.2 - y * 0.03)) ^ 2 < 1 then return if q < -1 and a < 1.9 and y > 5 then S.kotj else S.kot end
		if q > 1 and q < 3 and ((y < 3 and x > 3 and x < 7) or (x > 5 and x < 7 and y < 15) or (y > 12 and y < 18 and x > 6 and x < 8)) then return if y > 15 then S.kotj else S.kot end -- ogon
		return nil
	end, -9, 9, 0, 39, -5, 5, { gladki = true })
	z:obraz("twarz", CF(0, 14.9, -8.06), { skala = 2 })
	for _, s in { -1, 1 } do for i = 0, 1 do kos(z, "ciemny", CF(s * 11, 17 + 1.9 * i, -5.6) * KAT(0, s * 0.25, s * (0.22 * i - 0.08)), V3(4.4, 0.32, 0.32)) end end -- wąsy
	C.pudlo(z, { przod = "pilka", bok = "s_kot_2b", gora = "s_biel_2b" }, -3.2, 3.2, 3.8, 10.2, -10.8, -7)
	for i = -4, 4 do -- wieniec: liście nad czołem i z boków
		kos(z, "laur", CF(i * 2.1, 23.2 - 0.22 * abs(i) + 0.5 * (i % 2), -7.5 + 0.12 * i * i) * KAT(0, 0, -i * 0.16), V3(1.8, 1.5 + 0.8 * (i % 2), 1.3))
	end
	for _, s in { -1, 1 } do for i = 0, 2 do kos(z, "laur", CF(s * 10.2, 22.6 + 0.4 * (i % 2), -3.6 + 2.6 * i) * KAT(0, 0, -s * 0.2), V3(1.2, 1.9, 2.2)) end end
end
local function cokol(z) -- pod posągiem: 26 × 13, wys. 3.6
	belka(z, "cien", -13, 13, 0, 1.1, -6.5, 6.5, 2)
	belka(z, "marmur", -12, 12, 1.1, 1.9, -5.5, 6, false)
	belka(z, "zloto", -12.6, 12.6, 3, 0.6, -6, 6.3)
	for i = -1, 1 do z:obszar("meander", CF(i * 7.6, 1.25, -5.54), 7.4, 1.6) end
end

---------------------------------------------------------------- budowle w rogach i po bokach
local function tolos(z) -- okrągła świątynia, średnica 15, wys. 17
	for i, w in { 15, 13.4 } do krag(z, if i == 1 then "cien" else "marmur", V3(0, 0.9 * i - 0.9, 0), w, 0.9) end
	for i = 0, 7 do
		local a = i * pi / 4 + pi / 8
		kolumna(z, 5 * cos(a), 5 * sin(a), 1.8, 9, 1.3)
	end
	krag(z, "wnetrze", V3(0, 1.8, 0), 5.4, 8.6)
	for i, q in { { "marmur", 13.4, 1.3 }, { "zloto", 14.2, 0.7 }, { "szafir", 11.6, 1.2 }, { "szafir", 8.8, 1.2 }, { "szafir", 5.6, 1.1 }, { "zloto", 2.4, 1 } } do krag(z, q[1], V3(0, ({ 10.8, 12.1, 12.8, 14, 15.2, 16.3 })[i], 0), q[2], q[3]) end
	kostka(z, "zloto", V3(0, 18, 0), V3(1, 1.5, 1))
end
local function puchar(z) -- złoty puchar na cokole, wys. 18
	z:pret(S.cien, V3(0, 0.6, 0), V3(9, 1.2, 9)):pret(S.marmur, V3(0, 3.1, 0), V3(7, 3.8, 7)):pret(S.zloto, V3(0, 5.4, 0), V3(7.8, 0.8, 7.8))
	z:obszar("lapa", CF(0, 1.5, -3.54), 4.2, 3.2)
	for _, q in { { 5.8, 5, 0.8, "braz" }, { 6.6, 3.4, 0.7, "zloto" }, { 7.3, 1.5, 2, "zloto" }, { 9.3, 2.6, 0.7, "braz" }, { 10, 4.6, 1.1, "zloto" }, { 11.1, 6.2, 1.5, "zloto" }, { 12.6, 6.8, 2.6, "zloto" }, { 15.2, 7.6, 0.9, "braz" } } do krag(z, q[4], V3(0, q[1], 0), q[2], q[3]) end
	for _, s in { -1, 1 } do
		for _, q in { { 4.4, 14.3, 2.2, 0.8 }, { 5.3, 13, 0.8, 2.6 }, { 4.5, 11.6, 1.8, 0.8 } } do kostka(z, "zloto", V3(s * q[1], q[2], 0), V3(q[3], q[4], 1.2)) end -- uszy
	end
	plomien(z, V3(0, 15.9, 0), 0.7)
end
local function akwedukt(z) -- trzy łuki, 32 × 15 × 4 wzdłuż X; ostatni filar jest obkruszony
	z:bryla(function(x, y, q)
		local e = floor(x + 8)
		if x > 6 and y > 13 + (if x > 7 then -3 else 2) then return nil end
		if y < 2 then return if e % 5 == 0 then S.cien else nil end
		if y > 15 then return if y < 16 then S.zloto else S.marmur end
		return if e % 5 == 0 or (y > 12 and (e % 5 == 1 or e % 5 == 4)) then S.marmur else nil
	end, -8, 8, 0, 20, -1, 1, { gladki = function(k) return k ~= S.marmur end, wzdluz = "x" })
end
local function znicz(z) -- misa na marmurowym cokole, wys. 8 (płomień osobno)
	kostka(z, "cien", V3(0, 0.5, 0), V3(5, 1, 5))
	kostka(z, "marmur", V3(0, 2.9, 0), V3(3.4, 3.8, 3.4))
	z:obszar("wieniec", CF(0, 1.2, -1.74), 2.7, 3.4)
	kostka(z, "zloto", V3(0, 5.1, 0), V3(4.4, 0.7, 4.4))
	misa(z, V3(0, 5.4, 0), 1.05)
end
local function cyprys(z, m) -- wys. 15
	kostka(z, "pien", V3(0, 0.8, 0), V3(1, 1.6, 1))
	for i, q in { { 1.4, 3, 2.4 }, { 3.6, 3.9, 3.2 }, { 6.6, 3.4, 3 }, { 9.4, 2.6, 2.6 }, { 11.8, 1.7, 2 }, { 13.6, 0.9, 1.4 } } do
		local w = q[2] * m
		kostka(z, "cyprys", V3(0, q[1] + q[3] / 2, 0), V3(w, q[3], w * 0.7))
		kostka(z, "cyprys", V3(0, q[1] + q[3] / 2 + 0.3, 0), V3(w * 0.7, q[3], w))
	end
end
local function oliwka(z) -- niska, rozłożysta, wys. 8
	kos(z, "pien", CF(0, 1.5, 0) * KAT(0, 0, 0.16), V3(1.3, 3.2, 1.3))
	kos(z, "pien", CF(0.9, 3.4, 0) * KAT(0, 0, -0.6), V3(0.8, 2.4, 0.8))
	for _, q in { { 0, 5.4, 0, 5.6, 2.8 }, { -2.6, 4.7, 0.8, 3.4, 2.2 }, { 2.7, 5, -0.6, 3.6, 2.4 }, { 0.6, 4.9, -2.6, 3.2, 2 }, { -0.4, 5, 2.6, 3.2, 2 }, { 0.3, 7.2, 0.2, 3.4, 1.6 } } do kostka(z, "laur", V3(q[1], q[2], q[3]), V3(q[4], q[5], q[4] * 0.9)) end
end
local function donica(z, q, m) -- krzew laurowy w złotej donicy
	kostka(z, "zloto", V3(0, 0.45 * m, q), V3(1.1, 0.9, 1.1) * m)
	kostka(z, "laur", V3(0, 1.5 * m, q), V3(1.6, 1.3, 1.6) * m)
	kostka(z, "laur", V3(0, 2.4 * m, q), V3(0.9, 0.6, 0.9) * m)
end
local function posazek(z) -- marmurowy kot na cokole, wys. 8, przód w −Z
	kostka(z, "cien", V3(0, 0.4, 0), V3(4, 0.8, 4))
	kostka(z, "marmur", V3(0, 1.8, 0), V3(3.2, 2, 3.2))
	kostka(z, "zloto", V3(0, 3, 0), V3(3.7, 0.5, 3.7))
	kostka(z, "marmur", V3(0, 4.2, 0.2), V3(2, 2, 1.7))
	kostka(z, "marmur", V3(0, 6.1, -0.1), V3(2.6, 2, 2))
	z:obraz("twarz", CF(0, 5.3, -1.13), { skala = 0.27 })
	for _, x in { -1, 1 } do
		kostka(z, "marmur", V3(x * 0.85, 7.45, 0), V3(0.7, 0.8, 0.6))
		kostka(z, "marmur", V3(x * 0.75, 3.5, -0.9), V3(0.8, 0.6, 0.9))
		kostka(z, "zloto", V3(x * 0.6, 7.25, -0.95), V3(0.9, 0.45, 0.5))
	end
end

---------------------------------------------------------------- niebo: latające wyspy, gołębie, malowane chmury na horyzoncie
local function wyspa(z) -- wierzch w zerze, 26 × 20, pod nim skała, na niej świątynia, cyprysy i wodospad w −Z
	z:bryla(function(x, y, q)
		local h = floor(y / 3) + 0.5 -- warstwy od −6 do 0
		local r = sqrt((x / 6.5) ^ 2 + (q / 5) ^ 2) + 0.10 * sin(floor(x) * 1.7 + h) * cos(floor(q) * 1.3)
		if r > min(1, 1.06 + 0.17 * h) then return nil end
		return if h > -1 then S.trawka elseif los(floor(x / 2), h, floor(q / 2)) > 0.65 then S.skala2 else S.skala
	end, -7, 7, -18, 0, -5, 5, { gladki = true })
	kostka(z, "cien", V3(0, 0.4, 1), V3(14, 0.8, 9))
	kostka(z, "marmur", V3(0, 1.1, 1), V3(12.6, 0.6, 7.8))
	kostka(z, "wnetrze", V3(0, 4, 1.8), V3(9.6, 5.2, 4.4))
	kostka(z, "zolty", V3(0, 3.1, -0.5), V3(1.8, 3.4, 0.3))
	for _, x in { -5.2, -2.6, 2.6, 5.2 } do
		kostka(z, "kolumna", V3(x, 4, -1.8), V3(1.3, 5.2, 1.3))
		kostka(z, "kolumna", V3(x, 4, 3.8), V3(1.3, 5.2, 1.3))
	end
	kostka(z, "marmur", V3(0, 7.2, 1), V3(12.8, 1.2, 7.8))
	kostka(z, "zloto", V3(0, 8.1, 1), V3(13.6, 0.6, 8.6))
	for i, w in { 11.6, 7.8, 4 } do
		kostka(z, "marmur", V3(0, 7.8 + 1.2 * i, 1), V3(w, 1.2, 7.4))
		for _, s in { -1, 1 } do kostka(z, "zloto", V3(s * w / 2, 7.8 + 1.2 * i, 1), V3(1.5, 1.2, 8.2)) end
	end
	kostka(z, "zloto", V3(0, 12.8, 1), V3(1, 1.6, 1))
	for _, s in { -1, 1 } do
		kostka(z, "cyprys", V3(s * 9.2, 2.2, -0.6), V3(2.2, 4.4, 2.2))
		kostka(z, "cyprys", V3(s * 9.2, 5.2, -0.6), V3(1.3, 2, 1.3))
	end
	kostka(z, "woda", V3(0, 0.12, -6), V3(3.4, 0.3, 7)) -- strumień i wodospad
	kostka(z, "woda", V3(0, -7.6, -9.7), V3(3.4, 15.8, 0.9))
	kostka(z, "woda", V3(0.5, -16.2, -9.8), V3(2, 4, 0.7))
	for _, q in { { -1.6, -17.6, 2.4 }, { 1.7, -18.2, 2.8 }, { 0.1, -19.4, 2.2 } } do kostka(z, "chm", V3(q[1], q[2], -9.8), V3(q[3], 1.8, 2.2)) end
end
local function golab(z) -- biały gołąb w locie, rozpiętość 7, dziób w −Z
	kostka(z, "biel", V3(0, 0, 0), V3(1.1, 1, 2.6))
	kostka(z, "biel", V3(0, 0.6, -1.5), V3(0.9, 0.9, 0.9))
	kostka(z, "pomar", V3(0, 0.5, -2.1), V3(0.35, 0.3, 0.5))
	kostka(z, "chm2", V3(0, 0, 1.8), V3(1.5, 0.3, 1.2))
	for _, s in { -1, 1 } do
		kos(z, "biel", CF(s * 1.4, 0.6, 0) * KAT(0, 0, s * 0.45), V3(2, 0.35, 1.7))
		kos(z, "chm2", CF(s * 2.9, 1.1, 0.3) * KAT(0, 0, s * 0.1), V3(1.6, 0.3, 1.2))
	end
end
local function obloki(z) -- kłębiaste chmury na kuli o promieniu 520, przodem do boiska: białe czuby, niżej coraz bardziej niebieskie; najwyższe po bokach, za świątynią niżej
	local K, R = 0.0150, 520 -- bok kwadratu w radianach
	local KLEBY = {} -- kąt, pół szerokości, wysokość
	for i = 0, 25 do
		local a = -pi + (i + 0.7 * los(i, 1, 9)) * 2 * pi / 26
		KLEBY[i] = { a, 0.13 + 0.10 * los(i, 2, 9), (0.05 + 0.10 * los(i, 3, 9)) * (if abs(a) < 0.24 then 0.7 elseif abs(a) < 1.1 then 1.5 else 1) }
	end
	local N = floor(pi / K)
	local wys = {}
	for i = -N, N do
		local a, h = i * K, 0.03
		for _, q in KLEBY do
			local u = (a - q[1]) / q[2]
			if abs(u) < 1 then h = max(h, q[3] * sqrt(1 - u * u) + 0.012 * sin(a * 41 + q[1])) end
		end
		wys[i] = h
	end
	for j = -3, 18 do
		local od, bylo = nil, nil
		for i = -N, N + 1 do
			local e = (j + 0.5) * K
			local g = if i > N then -1 else wys[i] - e -- ile chmury jest jeszcze nad tym polem
			local n = if g < 0 then nil elseif g < 1.6 * K then "niebo1" elseif g < (3 + 2.4 * los(floor(i / 4), floor(j / 2), 4)) * K then "niebo2" elseif g < (6 + 4 * los(floor(i / 5), floor(j / 2), 6)) * K then "niebo3" else "niebo4"
			if n ~= bylo or (od and i - od >= 6) then
				if bylo then
					local w = (i - od) * K
					z:obszar(bylo, KAT(0, od * K + w / 2 - K / 2, 0) * KAT(e, 0, 0) * CF(0, 0, -R) * KAT(0, pi, 0) * CF(0, -K * R / 2, 0), w * R * cos(e) + 0.1, K * R + 0.1)
				end
				od, bylo = i, n
			end
		end
	end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local function o(dol, wys, rozrzut) return { cien = { dol, 1, wys }, rozrzut = rozrzut or 0.03 } end
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, o(0.9, 7, 0.02)) end
	b("klab", klab, o(0.86, 3, 0))
	b("swiatynia", swiatynia, o(0.82, 14))
	b("kot", kot, o(0.8, 12, 0.02))
	b("cokol", cokol, o(0.84, 4))
	b("tolos", tolos, o(0.82, 8))
	b("puchar", puchar, o(0.82, 8))
	b("akwedukt", akwedukt, o(0.84, 8))
	b("znicz", znicz, o(0.82, 5))
	b("plomien", function(z) plomien(z, V3(), 1) end, c.PLASKO)
	b("cyprys1", function(z) cyprys(z, 1) end, o(0.72, 8, 0))
	b("cyprys2", function(z) cyprys(z, 1.25) end, o(0.72, 8, 0))
	b("oliwka", oliwka, o(0.74, 5, 0))
	b("posazek", posazek, o(0.82, 4))
	b("rzadek", function(z) -- donice między płotem a trybuną, jeden kawałek na stronę
		for i = 0, 8 do donica(z, (T(1) - T(0)) * (-36 + i * 9), 0.62 + 0.1 * (i % 2)) end
	end, o(0.82, 1.5, 0))
	b("wyspa", wyspa, { cien = { 1, 1, 1 }, rozrzut = 0.05, dno = true })
	b("golab", golab, { cien = { 1, 1, 1 }, zGory = true })
	b("obloki", obloki, { cien = { 1, 1, 1 }, zGory = true })
end
local WCY, WKO = { 1, 1.5, 1.8, 14 }, { 2.4, 14, 2.6, 23 } -- zasłony: cyprys, kolumna ze zniczem
local G1, G2 = { "chm2", "chm" }, { "chm3", "chm2" } -- skóry dalekich chmur
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function rusza(n, f, sk)
		local w = k.daj(n, f(0), sk)
		c.rusza(w, f)
		return w
	end
	local function ogien(x, y, z, sk, i) -- płomień obraca się i lekko podskakuje
		return rusza("plomien", function(t) return CF(x, y + 0.12 * sin(t * 7 + i), z) * KAT(0.05 * sin(t * 5 + i), 1.3 * t + i, 0.05 * cos(t * 4.3 + i)) end, sk)
	end
	local function cypr(x, z, sk, i, y) daj("cyprys" .. i % 2 + 1, x, z, { sk = sk, y = y, kat = i, cien = if y then nil else 2.4, wys = WCY }) end
	for _, x in { -1, 1 } do -- ogień na bramach: znika z drogi kamery razem z bramą
		local x0, z0 = x * c.LD.PRZEJSCIE.x, c.LD.KROK + c.LD.PRZEJSCIE.luk
		for _, s in { -7.7, 7.7 } do Swiat.zaslona(ogien(x0 + s, 17.7, z0, 0.85, x + s).cz, { { V3(x0 - 9, -1, z0 - 2.6 + zl), V3(x0 + 9, 22, z0 + 2.6 + zl) } }) end
	end

	-- koniec świata: świątynia zamyka pas zamiast ściany, przed nią złoty kot; po bokach arkady
	local ZS, ZK = -73, -61
	Swiat.zaslona(k.daj("swiatynia", CF(0, 0, ZS) * KAT(0, PRZOD, 0)).cz, { { V3(-38, 0, ZS - 9 + zl), V3(38, 25, ZS + 7 + zl) }, { V3(-20, 25, ZS - 7 + zl), V3(20, 34, ZS + 4 + zl) } })
	local posag = { { V3(-10, 3.6, ZK - 5 + zl), V3(10, 29, ZK + 8 + zl) } }
	Swiat.zaslona(k.daj("kot", CF(0, 3.6, ZK) * KAT(0, PRZOD, 0), KOT).cz, posag)
	Swiat.zaslona(k.daj("cokol", CF(0, 0, ZK) * KAT(0, PRZOD, 0)).cz, { { V3(-13, 0, ZK - 6.5 + zl), V3(13, 3.6, ZK + 6.5 + zl) } })
	c.cien(0, ZK, 12, 6, 6, 0.42)
	c.cien(0, ZS, 36, 6, 6, 0.42)
	local X, KON = c.LD.HX, c.LD.KONIEC
	c.C.sciana(c, V3(-X, 0, KON), V3(-38, 0, KON), pi)
	c.C.sciana(c, V3(38, 0, KON), V3(X, 0, KON), pi)
	c.C.boki(c, KON, c.LD.DO)
	daj("tolos", -62, -60, { kat = 0.2, cien = 8, wys = { 7, 11, 5, 18 } })
	daj("puchar", 61, -60, { kat = PRZOD - 0.35, sk = 1.05, cien = 5, wys = { 4.5, 6, 4, 18 } })
	for _, x in { -1, 1 } do
		k.daj("wieza", CF(x * (X + 1), 0, KON - 1))
		daj("znicz", x * 27, -57, { kat = PRZOD - x * 0.2, cien = 3, sk = 1.15, wys = { 2.4, 6, 3, 14 } })
		Swiat.zaslona(ogien(x * 27, 9, -57, 1, 2 * x).cz, { { V3(x * 27 - 3, 8, -60 + zl), V3(x * 27 + 3, 16, -54 + zl) } })
		for i, q in { { 45.5, -43, 0.95 }, { 44, -52, 1.1 }, { 66, -45, 1.05 }, { 68, -53, 1.2 }, { 46, -66, 1.25 } } do cypr(x * q[1], q[2], q[3], i) end
		daj("oliwka", x * 56, -45, { kat = x, cien = 3, wys = { 1, 3.5, 4, 8 } })
		daj("klab", x * 69, -70, { kat = x, sk = 1.3 })
		daj("klab", x * 47, -74, { kat = 2 * x, sk = 1.5 })
		daj("klab", x * 61, -51, { kat = 3 * x, sk = 0.9 })
	end

	-- chmury za trybunami, a na nich akwedukty, cyprysy i oliwki (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ)) end
	for _, x in { -1, 1 } do
		local p = V3(x * 60, 1.6, -19) -- w dalekim rogu, przodem do gracza: widać niebo w łukach
		Swiat.zaslona(k.daj("akwedukt", CF(p) * KAT(0, PRZOD - x * pi / 5, 0), 0.98).cz, { { p + V3(-12, 0, -12 + zl), p + V3(12, 16, 12 + zl) } })
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 0.4, 0.5, "cypr", 0.95 }, { 1, 0.6, -5, "cypr", 0.8 }, { 2, 0.6, 3.4, "cypr", 1 }, { 2, -1.4, -3.4, "oliwka", 0.95 }, { 3, 0.4, 3.6, "oliwka", 1 }, { 3, 3, -3, "cypr", 1.05 },
		{ 4, 0.6, -3, "cypr", 1 }, { 4, -1.4, 3, "oliwka", 0.95 }, { 5, 0.4, -0.5, "cypr", 0.95 }, { 5, 0.6, 5, "cypr", 0.8 }, { 6, 0.4, 3.6, "oliwka", 1 }, { 6, 3, -3, "cypr", 1.05 },
	} do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		if q[4] == "cypr" then cypr(x, z, q[5], i, y) else daj("oliwka", x, z, { sk = q[5], y = y, kat = i, wys = { 1, 3.5, 4, 8 } }) end
	end

	-- przy wejściu i wzdłuż płotu
	for _, x in { -1, 1 } do
		daj("posazek", x * (34 + DX), 60 + DZ, { sk = 1.1, kat = x * 0.5, cien = 2.4, wys = { 2, 3, 2, 8 } })
		cypr(x * (45 + 0.5 * DX), 64 + DZ, 1, 1)
		daj("klab", x * (42 + DX), 53 + DZ, { kat = x, sk = 0.9 })
		daj("klab", x * 66, 62 + DZ, { kat = 1 + x, sk = 1.4 })
		daj("rzadek", x * (28.95 + DX), T(12), { male = true })
		for _, q in { -7, 17 } do daj("wieza", x * (39.6 + DX), T(q), { sk = 0.82, cien = 2.6, wys = WKO }) end -- kolumny ze zniczami za trybunami: aleja do świątyni
	end

	-- dookoła: wyspy z wodospadami, morze chmur, gołębie
	for i, q in { { -72, 27, -128, 1.25, 0.30 }, { 76, 29, -134, 1.35, -0.30 }, { -152, 36, -215, 1, 0.5 }, { 158, 38, -225, 1, -0.5 }, { -128, 30, -10, 1.3, 1.3 }, { 130, 32, 10, 1.3, -1.3 } } do
		rusza("wyspa", function(t) return CF(q[1], q[2] + 1.1 * sin(t * 0.4 + i * 2), q[3]) * KAT(0, PRZOD + q[5] + 0.05 * sin(t * 0.13 + i), 0.012 * sin(t * 0.3 + i)) end, q[4])
	end
	c.C.pagorki(c, { { -118, 46, 52, 15, G1 }, { 118, -40, 52, 16, G1 }, { -122, -58, 58, 20, G2 }, { 124, 48, 58, 20, G2 }, { -70, -134, 56, 8, G1 }, { 70, -134, 56, 8, G1 }, { 0, -140, 60, 9, G2 } })
	Swiat.drobne(k.zbierz(function() c.C.chmury(c, { { -140, 58, -90, 2.2 }, { 146, 64, -70, 2.6 }, { -110, 60, 60, 2.2 } }, S.chm) end), zl - 95) -- z NEON CITY, w nocy, białych chmur nie widać
	for i = 1, 3 do
		rusza("golab", function(t)
			local a = 0.2 * t + 0.5 * i
			return CF(54 * cos(a), 27 + 2.4 * i + 1.2 * sin(t * 0.9 + i), -106 + 24 * sin(a)) * KAT(0, pi - a, 0) * KAT(0, 0, 0.25 + 0.1 * sin(t * 3 + i))
		end, 1.1)
	end
	Swiat.drobne(k.daj("obloki", CF()).cz, zl - 95) -- tak samo jak chmury
end
return st
