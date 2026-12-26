--!native
--!optimize 2
-- Rzeczy z zepsutego obrazu: puste ramki, portale, okna z obrazkami boiska, kafle, dziury po kaflach i kolorowe odbicia piłki oraz kotka.
-- Każdy wzór to jedna siatka (L.plaskorzezba → L.siatka), a części to kopie w puli:
--   o:zacznij() … o:daj("ramkaC", cf, skala) … o:skoncz()    cf: na boisku, przodem +Z; skala: liczba albo Vector3 (1 = ramka o szerokości 1)
local L = require(script.Parent.Klocki)
local V3, RGB = Vector3.new, Color3.fromRGB
local abs, min, max, floor, sqrt = math.abs, math.min, math.max, math.floor, math.sqrt
local O = {}
O.__index = O
local function c(r, g, b) return L.E(RGB(r, g, b)) end
local BIEL = c(244, 250, 255)
local KOL = { -- jasny, zwykły, ciemny, trochę jaśniejszy
	C = { c(176, 246, 255), c(72, 214, 255), c(34, 150, 226), c(112, 230, 255) },
	R = { c(255, 176, 228), c(255, 74, 184), c(206, 34, 142), c(255, 112, 200) },
}
local NOC, NOC2, FIOL = c(22, 12, 48), c(44, 22, 88), c(140, 84, 240)
O.PROP = 1.2 -- wysokość ramki do szerokości

---------------------------------------------------------------- obrazki okien: 14 × 10 pikseli
local PAL = {
	N = c(70, 132, 220), n = c(120, 176, 238), Z = c(52, 128, 86), z = c(84, 164, 98), T = c(54, 122, 74), t = c(72, 146, 84), P = c(116, 74, 58), C = c(206, 222, 244),
	W = c(222, 232, 248), G = c(70, 62, 128), g = c(108, 92, 176), Y = c(248, 206, 110), y = c(240, 150, 104), O = c(240, 138, 46), o = c(200, 96, 34), c = c(30, 22, 44), J = c(255, 214, 160),
	F = NOC2, X = c(255, 74, 150), x = c(255, 176, 216), r = c(236, 130, 150),
}
local OBRAZKI = {
	drzewo = { "NNNNNNNNNNNNNN", "NNNNNZZZNNCCNN", "NNNNZZzZZNNNCC", "NNNZZZZZzZNNNN", "NNNZzZZZZZNNNN", "nnnnZZZZZnnnnn", "nnnnnnPPnnnnnn", "TTTTTTPPTTTTTT", "TTtTTTPPTTTtTT", "tTTTTTTTTtTTTt" },
	bramka = { "NNNNNNNNNNNNNN", "NNCCNNNNNNNNNN", "NWWWWWWWWWWWWN", "NWnnnnnnnnnnWN", "NWnNnNnNnNnnWN", "NWnnnnnnnnnnWN", "NWNnNnNnNnNnWN", "TWTTTTTTTTTTWT", "TTTtTTTTTtTTTT", "WWWWWWWWWWWWWW" },
	pilka = { "nnnnnnnnnnnnnn", "nnnnnWWWWnnnnn", "nnnnWWccWWnnnn", "nnnWWWccWWWnnn", "nnnWcWWWWcWnnn", "nnnWccWWccWnnn", "TTTTWWWWWWTTTT", "TTTTTWccWTTTTT", "TtTTTTTTTTTtTT", "TTTTtTTTTTTTTT" },
	gory = { "GGGGGGGGGGGGGG", "gggggggggYYYgg", "ggggggggYYYYYg", "yyyyWyyyYYYYYy", "yyyWWWyyyYYYyy", "yyGGGGGyyyyGyy", "yGGGGGGGyyGGGy", "GGGgGGGGGGGgGG", "TTTTTTTTTTTTTT", "tTTTTtTTTTTTtT" },
	kot = { "FFOOFFFFFFOOFF", "FFOrOFFFFOrOFF", "FFOOOoOOoOOOFF", "FFOOOoOOoOOOFF", "FFOWcOOOOWcOFF", "FFOccOOOOccOFF", "FFrOOJrrJOOrFF", "FFOOJJccJJOOFF", "FFFOOJJJJOOFFF", "FFFFFFFFFFFFFF" },
	blad = { "FFFFFFFFFFFFFF", "FFFXXFFFFXXFFF", "FFFXXXFFXXXFFF", "FFFFXXXXXXFFFF", "FFFFFXxxXFFFFF", "FFFFFXxxXFFFFF", "FFFFXXXXXXFFFF", "FFFXXXFFXXXFFF", "FFFXXFFFFXXFFF", "FFFFFFFFFFFFFF" },
}
local function okno(obraz, kol)
	local w, k = OBRAZKI[obraz], KOL[kol]
	return L.plaskorzezba(16, 0.5, function(x, y)
		local i, j = floor((x + 0.5) * 16) + 1, floor(y * 16 + 6.5) + 1 -- pole od lewej i od dołu
		if j >= 12 then -- pasek okna z trzema guzikami
			if j == 12 and i >= 11 and i <= 15 and i % 2 == 1 then return if i == 15 then BIEL else k[1], 0.05 end
			return k[2], 0.03
		end
		if i == 1 or i == 16 or j == 1 then return if (i + j) // 2 % 2 == 0 then k[2] else k[4], 0.03 end
		return PAL[w[12 - j]:sub(i - 1, i - 1)], 0.012
	end, { ny = 13, tyl = false })
end

---------------------------------------------------------------- pozostałe wzory
local function ramka(kol) -- pusta ramka z klocków: jasna i zwykła barwa na zmianę
	local k = KOL[kol]
	return L.plaskorzezba(10, 0.5, function(x, y)
		local i, j = floor((x + 0.5) * 10) + 1, floor(y * 10 + 6) + 1
		if i > 1 and i < 10 and j > 1 and j < 12 then return nil end
		if (i == 1 or i == 10) and (j == 1 or j == 12) then return BIEL, 0.06 end
		return k[if (i + j) // 2 % 2 == 0 then 4 else 2], 0.045
	end, { ny = 12 })
end
local function portal(kol) -- wnętrze ramki, do której piłka wpada: kwadraty zbiegają się w głąb
	local k = KOL[kol]
	local t = { NOC2, k[3], NOC, FIOL, k[1] }
	return L.plaskorzezba(9, 0.5, function(x, y)
		local u = max(abs(x) * 9, abs(y) * 7.5) + 0.49
		return t[math.clamp(6 - math.ceil(u), 1, 5)], 0.01
	end, { ny = 11 })
end
local function kafel(kol) -- kwadrat z czterech pól i jasnych fug
	local k = KOL[kol]
	return L.plaskorzezba(9, 0.5, function(x, y)
		local u, v = math.round(abs(x) * 9), math.round(abs(y) * 9)
		if u == 0 or v == 0 then return k[1], 0.05 end
		return if u == 4 or v == 4 then k[1] else k[2], 0.06
	end)
end
local function dziura() -- pod uniesionym kaflem: pusta siatka
	return L.plaskorzezba(9, 0.5, function(x, y)
		local u, v = math.round(abs(x) * 9), math.round(abs(y) * 9)
		if u == 4 or v == 4 then return FIOL, 0.02 end
		return if u == 0 or v == 0 then NOC2 else NOC, 0.01
	end, { lezy = true, tyl = 0 })
end
local function duch(kol) -- płaskie odbicie piłki
	local k = KOL[kol]
	return L.plaskorzezba(13, 0.5, function(x, y)
		local r = sqrt(x * x + y * y)
		if r > 0.5 then return nil end
		local u, v = abs(x) * 13, abs(y) * 13
		return if (u < 1.6 and v < 1.6) or (r > 0.36 and u > 2.6 and v > 1.6) then k[3] else k[2], 0.02
	end)
end
local KOT = { "..##......##..", "..###....###..", "..##########..", ".############.", ".############.", ".############.", ".############.", ".############.", ".############.", "..##########..", "...########...", "..##########..", ".############.", ".##.######.##.", ".##.######.##.", "....######....", "....##..##....", "...###..###..." }
local function sylwetka(kol)
	local k = KOL[kol]
	return L.plaskorzezba(14, 0.5, function(x, y)
		local i, j = floor((x + 0.5) * 14) + 1, floor(9 - y * 14) + 1
		return if KOT[j]:sub(i, i) == "#" then k[2] else nil, 0.02
	end, { ny = 18, polowa = 0.65 })
end

local WZORY = { -- nazwa → ile kopii, budowa
	{ "ramkaC", 7, ramka, "C" }, { "ramkaR", 7, ramka, "R" }, { "portalC", 3, portal, "C" },
	{ "kafelC", 18, kafel, "C" }, { "kafelR", 18, kafel, "R" }, { "dziura", 30, dziura },
	{ "duchC", 2, duch, "C" }, { "duchR", 2, duch, "R" }, { "kotC", 1, sylwetka, "C" }, { "kotR", 1, sylwetka, "R" },
}
local OKNA = if require(script.Parent.Czas).GOL
	then { { "drzewo", 1, "C" }, { "bramka", 2, "R" }, { "pilka", 2, "C" }, { "gory", 2, "R" }, { "kot", 1, "C" } }
	else { { "blad", 4, "R" } }

function O.nowy(dom)
	local s = setmetatable({ pule = {} }, O)
	local function pula(nazwa, n, wzor)
		local p = { cz = {}, nr = 0, bylo = 0 }
		for i = 1, n do
			local m = if i == 1 then wzor else wzor:Clone()
			m.Name, m.Transparency, m.Parent = "Okno" .. nazwa, 1, dom
			p.cz[i] = { m = m, b = m.Size, wl = false, sk = 0 }
		end
		s.pule[nazwa] = p
	end
	for _, w in WZORY do pula(w[1], w[2], w[3](w[4])) end
	for _, w in OKNA do pula(w[1], w[2], okno(w[1], w[3])) end
	return s
end
function O:zacznij() for _, p in self.pule do p.nr = 0 end end
function O:daj(nazwa, cf, skala)
	local p = self.pule[nazwa]
	local sk = if type(skala) == "number" then V3(skala, skala, skala) else skala
	if min(sk.X, sk.Y) < 0.03 then return end
	local x = p.cz[p.nr + 1]
	if not x then
		if not p.brak then
			p.brak = true
			warn("Okna: zabrakło części " .. nazwa)
		end
		return
	end
	p.nr += 1
	sk = V3(math.round(sk.X * 50), math.round(sk.Y * 50), math.round(sk.Z * 50)) / 50
	if x.sk ~= sk then
		x.sk = sk
		x.m.Size = x.b * sk
	end
	if not x.wl then
		x.wl = true
		x.m.Transparency = 0
	end
	L.stan(x.m, cf)
end
function O:skoncz()
	for _, p in self.pule do
		for i = p.nr + 1, p.bylo do
			p.cz[i].wl = false
			p.cz[i].m.Transparency = 1
		end
		p.bylo = p.nr
	end
end
function O:schowaj()
	self:zacznij()
	self:skoncz()
end
-- otwieranie i zamykanie jak na ekranie komputera: o = 0–1 otwarcie (najpierw kreska, potem w pionie), z = 0–1 zamknięcie (spłaszcza się w kreskę i znika)
function O.rozmiar(sk, o, z)
	o, z = o or 1, z or 0
	if o <= 0 or z >= 1 then return V3(0, 0, sk) end
	local w = L.sprezyscie(math.clamp(o / 0.45, 0, 1)) * (1 - L.gladko(0.5, 1, z))
	local h = max(0.06, L.sprezyscie(math.clamp((o - 0.35) / 0.65, 0, 1)) * (1 - L.gladko(0, 0.6, z)))
	return V3(w, h, 1) * sk
end
return O
