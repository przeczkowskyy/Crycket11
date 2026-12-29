--!optimize 2
-- PRZEWODNIK SAMOUCZKA: Two the Penguin chodzi po placu i boisku, tylko u tego gracza. Krok i miejsce wybiera Samouczek.luau; tu jest sam pingwin: którędy idzie, jak się rusza i jak nikomu nie przeszkadza.
--   local p = Przewodnik.nowy(rodzic, C)   -- C: Swiat.lobby (funkcja, bo świat przesuwa się przed strzałem). Nie oddaje klatek: model buduje się w tle, a Two wyskakuje w śniegu, gdy jest gotowy
--   p:klatka(t, dt, gracz)                 -- co klatkę, także schowany; gracz: miejsce kotka albo { p = kotek, kier = dokąd patrzy, pilka = gdzie jest piłka albo nil } (układ lobby)
--   p:idz(cel, jak)                        -- "stoj": idzie na cel i stoi tam twarzą do gracza | "obok": trzyma się boku gracza (cel niepotrzebny; gdy jest, na niego wskazuje) | "prowadz": jedzie przodem do celu, czeka i macha, gdy gracz zostaje w tyle
--   p:gest(nazwa)                          -- "macha" | "skok" | "brawo" | "wskazuje" (w stronę celu); także w ślizgu
--   p:pokaz(tak)                           -- na czas strzału, kapsuły i zasłony: znika od razu, wraca w śniegu
--   p:gdzie() → Vector3                    -- układ lobby
--   p:znikaj(odRazu)                       -- pożegnanie, śnieg i sprzątanie, już bez wołania klatka; odRazu: bez pożegnania (tuż przed sceną, w której Two wypada z kapsuły)
--   Przewodnik.dzwiek = function(nazwa, miejsce w świecie)   -- gdy ktoś ją ustawi: tup, skok, slizg, puf, macha, brawo
-- Blisko drepcze, dalej rzuca się na brzuch i jedzie szybciej od gracza. Omija to samo co gracz (LobbyDane.KOLIZJE). Nie staje między kamerą a kotkiem, za kotkiem, przy piłce ani na linii strzału w treningu.
-- Gdy gracz jest daleko (HOME, inny pas), znika w śniegu i pojawia się przy nim. Koszt: model dwojka (te same siatki co w kapsule i zagrodzie), cień i pula PLATKOW kostek; w ruchu nic nowego nie powstaje.
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Crycket = RS:WaitForChild("Crycket")
local L = require(RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local D = require(Crycket:WaitForChild("LobbyDane"))
local Swiat = require(Crycket:WaitForChild("Swiat"))
local Zwierzaki = require(Crycket:WaitForChild("Zwierzaki"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, max, min, abs, exp, floor, clamp, atan2, rnd = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.exp, math.floor, math.clamp, math.atan2, math.random
local gladko, udzial, sprezyscie, los, mix = L.gladko, L.udzial, L.sprezyscie, L.los, L.mix
local TAU, ZERO, Y = 2 * pi, Vector3.zero, Vector3.yAxis
local P = {}
P.__index = P

local WIELK = 1.9 -- skala modelu: w zagrodzie ma 1.05, tu musi być czytelny na telefonie obok kotka (sięga mu do pasa)
local R = 1.25 -- promień wobec przeszkód
local TUP, SLIZG = 8.4, 27 -- najszybciej drepcze i jedzie na brzuchu (gracz bez butów biegnie 17)
local ODSTEP = 5.2 -- jak daleko z boku kotka się trzyma
local DALEKO = 45 -- dalej nie biegnie, tylko znika i pojawia się przy graczu
local PLATKOW = 26
local BRAMKA = require(Crycket:WaitForChild("BoiskoDane")).BRAMKA.Position.Z

---------------------------------------------------------------- drogi: prosta, a gdy coś stoi na drodze, przez węzły w przejściach
local KOL = {}
for _, k in D.KOLIZJE do
	local hx, hz = k.r, k.r
	if not k.r then hx, hz = abs(k.c) * k.sx / 2 + abs(k.s) * k.sz / 2, abs(k.s) * k.sx / 2 + abs(k.c) * k.sz / 2 end
	table.insert(KOL, { k = k, x0 = k.x - hx, x1 = k.x + hx, z0 = k.z - hz, z1 = k.z + hz })
end
local function przecina(u, w, du, dw, hu, hw) -- czy odcinek wchodzi w prostokąt |u| ≤ hu, |w| ≤ hw
	local a, b = 0, 1
	if abs(du) < 1e-6 then
		if abs(u) > hu then return false end
	else
		local p, q = (-hu - u) / du, (hu - u) / du
		if p > q then p, q = q, p end
		a, b = max(a, p), min(b, q)
	end
	if abs(dw) < 1e-6 then
		if abs(w) > hw then return false end
	else
		local p, q = (-hw - w) / dw, (hw - w) / dw
		if p > q then p, q = q, p end
		a, b = max(a, p), min(b, q)
	end
	return a <= b
end
local function blisko(px, pz, ax, az, dx, dz, r) -- czy odcinek przechodzi bliżej niż r od punktu
	local q = dx * dx + dz * dz
	local u = if q > 1e-9 then clamp(((px - ax) * dx + (pz - az) * dz) / q, 0, 1) else 0
	local ex, ez = ax + dx * u - px, az + dz * u - pz
	return ex * ex + ez * ez < r * r
end
local function czysto(a, b, r) -- czy koło o promieniu r przejdzie prosto z a do b
	local ax, az, dx, dz = a.X, a.Z, b.X - a.X, b.Z - a.Z
	local x0, x1, z0, z1 = min(ax, b.X) - r, max(ax, b.X) + r, min(az, b.Z) - r, max(az, b.Z) + r
	for _, q in KOL do
		if q.z1 < z0 or q.z0 > z1 or q.x1 < x0 or q.x0 > x1 then continue end
		local k = q.k
		if k.nie then continue end
		if k.r then
			if blisko(k.x, k.z, ax, az, dx, dz, k.r + r) then return false end
			continue
		end
		local ex, ez, hu, hw = ax - k.x, az - k.z, k.sx / 2, k.sz / 2
		local u, w, du, dw = ex * k.c - ez * k.s, ex * k.s + ez * k.c, dx * k.c - dz * k.s, dx * k.s + dz * k.c
		if not przecina(u, w, du, dw, hu + r, hw + r) then continue end
		if przecina(u, w, du, dw, hu + r, hw) or przecina(u, w, du, dw, hu, hw + r) then return false end
		for i = -1, 1, 2 do for j = -1, 1, 2 do if blisko(i * hu, j * hw, u, w, du, dw, r) then return false end end end
	end
	return true
end
P.czysto = czysto -- dla prób
local PRZEJDZIE = R - 0.15 -- promień dla dróg: ciut mniejszy, żeby ktoś, kto stoi przy samej przeszkodzie, miał skąd ruszyć
local WEZLY = { V3(0, 0, -25), V3(0, 0, -64) } -- droga między sklepami, z obu stron
for x = -1, 1, 2 do for _, q in { V3(65, 0, 4), V3(92, 0, 5), V3(65, 0, 38), V3(92, 0, 38) } do table.insert(WEZLY, q * V3(x, 1, 1)) end end -- dookoła klombów
for _, z in D.ZAGRODY do -- przed bramą każdej zagrody i zaraz za nią
	table.insert(WEZLY, V3(z.cf.X, 0, D.PRZED - 9))
	table.insert(WEZLY, V3(z.cf.X, 0, D.PRZED + 6))
end
for nr, z in D.Z do -- wejście na pas i przejścia po obu stronach bramki
	table.insert(WEZLY, V3(0, 0, z + 60))
	if nr < #D.Z then
		for x = -D.PRZEJSCIE.x, D.PRZEJSCIE.x, 2 * D.PRZEJSCIE.x do
			table.insert(WEZLY, V3(x, 0, z + D.PLOT.z0 + 6))
			table.insert(WEZLY, V3(x, 0, z + D.PRZEJSCIE.luk - 6))
		end
	end
end
local znane = {} -- [i * 1000 + j] = czy węzły się widzą; świat stoi w miejscu, więc liczy się raz
local function widza(i, j)
	local k = min(i, j) * 1000 + max(i, j)
	if znane[k] == nil then znane[k] = czysto(WEZLY[i], WEZLY[j], PRZEJDZIE) end
	return znane[k]
end
local function trasa(a, b, w) -- wpisuje do w kolejne punkty najkrótszej drogi (bez a, ostatni to b); false: nie ma drogi
	table.clear(w)
	if czysto(a, b, PRZEJDZIE) then
		w[1] = b
		return true
	end
	if abs(a.Z - b.Z) > 480 then return false end
	local lo, hi = min(a.Z, b.Z) - 30, max(a.Z, b.Z) + 30
	local dal, skad, byl, naj, ost = { [0] = 0 }, {}, {}, math.huge, nil
	while true do
		local i, f = nil, naj
		for q, d in dal do
			if byl[q] then continue end
			local e = d + ((if q == 0 then a else WEZLY[q]) - b).Magnitude
			if e < f then i, f = q, e end
		end
		if not i then break end
		byl[i] = true
		local p = if i == 0 then a else WEZLY[i]
		if i > 0 and czysto(p, b, PRZEJDZIE) then naj, ost = f, i end
		for j, q in WEZLY do
			if byl[j] or q.Z < lo or q.Z > hi then continue end
			local e = dal[i] + (p - q).Magnitude
			if e >= (dal[j] or math.huge) or e - dal[i] > 170 or e + (q - b).Magnitude >= naj then continue end
			if if i == 0 then czysto(p, q, PRZEJDZIE) else widza(i, j) then dal[j], skad[j] = e, i end
		end
	end
	if not ost then return false end
	w[1] = b
	while ost and ost > 0 do
		table.insert(w, 1, WEZLY[ost])
		ost = skad[ost]
	end
	return true
end
P.trasa = trasa -- dla prób
function P.zapomnij() table.clear(znane) end -- dla prób, które zmieniają otwartą furtkę; w grze staje ona na swoim miejscu, zanim ktokolwiek szuka drogi
local function odswiez(d, od, cel) -- d: { pkt }: droga, po której ktoś już idzie; liczy ją od nowa tylko wtedy, gdy stara przestała pasować
	local w = d.pkt
	if w[1] and (w[#w] - cel).Magnitude < 3 and czysto(od, w[1], PRZEJDZIE) then
		w[#w] = cel
		while w[2] and czysto(od, w[2], PRZEJDZIE) do table.remove(w, 1) end
		d.jest = true
	else
		d.jest = trasa(od, cel, w)
	end
end
local function dlugosc(od, w)
	local s = 0
	for _, q in w do
		s += (q - od).Magnitude
		od = q
	end
	return s
end
local function wzdluz(od, w, ile) -- punkt drogi po tylu studach
	for _, q in w do
		local d = (q - od).Magnitude
		if d >= ile then return od:Lerp(q, ile / d) end
		ile -= d
		od = q
	end
	return od
end

---------------------------------------------------------------- drobiazgi
local function katDo(a, b) return atan2(a.X - b.X, a.Z - b.Z) end -- kąt jak u kotka: 0 = −Z, w lewo dodatni
local function zawin(x) return (x + pi) % TAU - pi end
local function luk(a, b, x) -- skok od chwili a do b: 0 → 1 → 0
	local u = udzial(a, b, x)
	return 4 * u * (1 - u)
end
local function czesc(dom, nazwa, ksztalt, barwa, przezr)
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Color, p.Transparency, p.Material = nazwa, ksztalt, barwa, przezr, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = dom
	return p
end

function P.nowy(rodzic, C)
	local dom = Instance.new("Folder")
	dom.Name, dom.Parent = "Przewodnik", rodzic
	local s = setmetatable({
		dom = dom, C = if type(C) == "function" then C else Swiat.lobby,
		p = nil, v = ZERO, kat = pi, stan = "stoi", od = 0, faza = 0, bieg = 0, bank = 0, skala = 0,
		jak = "obok", cel = nil, chce = true, widac = false, strona = -1, F = V3(0, 0, -1), vg = ZERO, vc = ZERO,
		du = { pkt = {} }, dg = { pkt = {} }, tD = 0, tG = 0, A = {}, poza = { gest = { skrzL = { 0, 0, 0 }, skrzP = { 0, 0, 0 } } },
		pl = {}, nrP = 0, t = 0, drobne = 0, nastepne = 0, ziarno = rnd(1, 999),
	}, P)
	s.cien = czesc(dom, "Cien", Enum.PartType.Cylinder, Color3.fromRGB(38, 62, 96), 1) -- taki sam jak pod kotkiem (Postac.luau)
	for i = 1, PLATKOW do s.pl[i] = { m = czesc(dom, "Platek", Enum.PartType.Block, if i % 3 == 0 then Color3.fromRGB(214, 234, 255) else Color3.fromRGB(248, 251, 255), 1), zyje = false } end
	s.odlacz = Swiat.dodaj(dom) -- gdy świat się przesuwa, jedzie z nim także wtedy, gdy nikt nie woła klatka
	task.spawn(function()
		local ok, z = pcall(Zwierzaki.nowy, "dwojka", "zwykly", WIELK)
		if not ok then return warn("Przewodnik: " .. tostring(z)) end
		if s.koniec then return z:usun() end
		s.z = z
		z:pokaz(true, dom)
	end)
	return s
end
function P:_coPokazac() -- na co wskazuje i zerka: cel, a gdy już przy nim stoi, to, po co się tu przychodzi (zagroda, piłka, bramka)
	local cel, p = self.cel, self.p
	if cel and (self.jak ~= "obok" or (cel - self.K0).Magnitude > 8) then
		for _, z in D.ZAGRODY do if (z.wejscie - cel).Magnitude < 8 then return z.wejscie + V3(0, 0, 20) end end
		if self.pil and (self.pil - cel).Magnitude < 7 then return self.pil end
		if (cel - p).Magnitude > 6 then return cel end
	elseif self.bramka then
		return self.bramka
	end
	return p + self.F * 9
end
function P:_dz(nazwa) if P.dzwiek and self.p then P.dzwiek(nazwa, self.C() * self.p) end end

---------------------------------------------------------------- śnieg: kostki z puli, w układzie lobby
function P:_platek(x, v, r, zyje)
	self.nrP = self.nrP % PLATKOW + 1
	local q = self.pl[self.nrP]
	q.x, q.v, q.r, q.e, q.T, q.k, q.zyje = x, v, r, 0, zyje, rnd() * TAU, true
	q.m.Transparency = 0
end
function P:_puf(ile, moc, gora, y) -- kłębek śniegu dookoła
	for i = 1, ile do
		local a = (i + rnd() * 0.7) / ile * TAU
		local d = V3(sin(a), 0, cos(a))
		self:_platek(self.p + d * 0.5 + Y * (y or 0.2), (d + Y * gora * (0.5 + rnd())) * moc * (0.6 + 0.5 * rnd()), 0.24 + 0.2 * rnd(), 0.5 + 0.35 * rnd())
	end
end
function P:_snieg(dt, C)
	for _, q in self.pl do
		if not q.zyje then continue end
		q.e += dt
		local u = q.e / q.T
		if u >= 1 then
			q.zyje, q.m.Transparency = false, 1
			continue
		end
		local r = q.r * (1 - u * u)
		local x = q.x + q.v * q.e - Y * (9 * q.e * q.e)
		q.m.Size = V3(r, r, r)
		q.m.CFrame = C * CF(x.X, max(x.Y, r / 2), x.Z) * KAT(q.k + 5 * q.e, q.k, 0)
	end
end

---------------------------------------------------------------- gesty: wpisują do A, co dodać do zwykłej pozy; e: sekundy od początku, przerwa: od kiedy może wejść następny
-- A: h skok (razy skala), zgn zgniecenie, poch, przech, obrot tułowia, kat (dokąd ma stanąć), gy, gp, gr głowa (obrót, zadarcie, przechył), L i P płetwy: ile, w górę, do przodu
local GEST = {}
local function pletwy(A, ile, gora, przod)
	A.L, A.Lg, A.Lp, A.P, A.Pg, A.Pp = ile, gora, przod, ile, gora, przod
end
GEST.macha = { dl = 1.75, przerwa = 0.4, f = function(s, e, A)
	local w = gladko(0, 0.14, e) * (1 - gladko(1.45, 1.72, e))
	A.mina, A.dziob = if e > 0.1 and e < 1.4 then 2 else 0, 0.8 * abs(sin(e * 8)) * w
	if s.jak == "prowadz" and not s.zegna then -- „no chodź!”: jedna płetwa zagarnia do siebie, podskakuje w miejscu
		A.h = 0.20 * abs(sin(e * 9)) * w
		local gora, przod = 1.35 + 0.52 * sin(e * 12), 0.30 + 0.50 * sin(e * 12 + 1.2)
		s.wsk = s.wsk or (if zawin(s.doKam - s.doWidza) >= 0 then 1 else -1) -- płetwa bliżej kamery, tułów lekko w drugą stronę: głowa jej nie zasłania
		local bok = s.wsk
		if bok > 0 then A.L, A.Lg, A.Lp = w, gora, przod else A.P, A.Pg, A.Pp = w, gora, przod end
		A.kat = s.doKam - 0.4 * bok
		A.przech, A.gr = -0.10 * bok * w, 0.16 * bok * w
	else -- wita się: podskok i obie płetwy nad głową
		A.h, A.zgn = 0.55 * luk(0.04, 0.38, e), 0.6 * sin(pi * udzial(0.36, 0.52, e))
		pletwy(A, w, 1.70 + 0.62 * sin(e * 15), 0.25)
		A.przech, A.gr = 0.10 * sin(e * 7.5) * w, -0.14 * sin(e * 7.5) * w
	end
end }
GEST.skok = { dl = 0.74, przerwa = 0.56, puf = 0.55, f = function(s, e, A)
	A.zgn = 0.85 * sin(pi * udzial(0, 0.18, e)) + 0.8 * sin(pi * udzial(0.54, 0.72, e))
	A.h = 1.1 * luk(0.13, 0.55, e)
	A.poch = -0.10 * sin(pi * udzial(0.13, 0.55, e))
	A.mina = if e > 0.13 and e < 0.68 then 2 else 0
	pletwy(A, gladko(0.08, 0.2, e) * (1 - gladko(0.5, 0.7, e)), 1.6 + 0.65 * sin(e * 30), 0.15)
end }
GEST.brawo = { dl = 1.42, przerwa = 0.98, puf = 0.97, f = function(s, e, A) -- dwa skoki, drugi z obrotem
	A.zgn = 0.7 * sin(pi * udzial(0, 0.14, e)) + 0.6 * sin(pi * udzial(0.42, 0.56, e)) + 0.8 * sin(pi * udzial(0.96, 1.12, e))
	A.h = 0.75 * luk(0.10, 0.46, e) + 1.35 * luk(0.52, 0.97, e)
	A.obrot = -TAU * gladko(0.54, 0.95, e)
	A.mina, A.dziob = if e < 1.3 then 2 else 0, 0.7 * (1 - gladko(1.1, 1.3, e))
	pletwy(A, gladko(0.04, 0.16, e) * (1 - gladko(1.2, 1.4, e)), 1.75 + 0.60 * sin(e * 26), 0.2)
	A.gr = 0.14 * sin(e * 9) * (1 - gladko(1.0, 1.3, e))
	if e > 0.6 and not s.rzucil then -- śnieg jak konfetti
		s.rzucil = true
		for i = 1, 9 do
			local a = i / 9 * TAU
			s:_platek(s.p + Y * 3.2, V3(5 * sin(a), 7 + 3 * rnd(), 5 * cos(a)), 0.22 + 0.14 * rnd(), 0.85)
		end
	end
end }
GEST.wskazuje = { dl = 1.95, przerwa = 0.2, f = function(s, e, A) -- pokazuje cel płetwą od jego strony, a tułów odwraca w drugą, żeby głowa jej nie zasłaniała; ogląda się na gracza: „tam!”
	local w = gladko(0, 0.16, e) * (1 - gladko(1.65, 1.92, e))
	local d = zawin(katDo(s.p, s:_coPokazac()) - s.doKam)
	s.wsk = s.wsk or (if d >= 0 then 1 else -1) -- 1: cel z jego lewej strony; przez cały gest ta sama płetwa
	local bok = s.wsk
	A.kat = s.doKam - 0.5 * bok
	local gora, przod = 1.52 + 0.20 * sin(e * 13), clamp(1.07 - d * bok, -0.35, 0.3)
	if bok > 0 then A.L, A.Lg, A.Lp = w, gora, przod else A.P, A.Pg, A.Pp = w, gora, przod end
	A.h = 0.16 * (luk(0.12, 0.34, e) + luk(0.40, 0.62, e))
	A.przech = -0.13 * bok * w
	A.patrzy = if e < 0.75 or (e > 1.3 and e < 1.6) then "cel" else "gracz"
	A.gp = 0.18 * sin(pi * udzial(0.85, 1.15, e))
	A.mina = if e > 0.75 and e < 1.3 then 2 else 0
	A.dziob = 0.6 * (luk(0.14, 0.34, e) + luk(0.42, 0.62, e))
end }
local DROBNE = { -- gdy nikt niczego nie chce: małe rzeczy, po których widać, że żyje
	{ 1.3, function(s, e, A) A.gr = 0.34 * (if s.drobne % 2 == 0 then 1 else -1) * gladko(0, 0.18, e) * (1 - gladko(1.0, 1.3, e)) end }, -- przechyla głowę
	{ 0.5, function(s, e, A) A.h, A.zgn = 0.42 * luk(0.08, 0.36, e), 0.5 * sin(pi * udzial(0.34, 0.5, e)) end }, -- podskakuje w miejscu
	{ 0.9, function(s, e, A) A.kop = 0.30 * abs(sin(e * 3.5 * pi / 0.9)) end }, -- tupie łapką
	{ 0.6, function(s, e, A) -- otrzepuje się
		local w = sin(pi * udzial(0, 0.6, e))
		A.gy, A.przech = 0.40 * sin(e * 34) * w, 0.09 * sin(e * 34 + 1) * w
		A.L, A.Lg, A.Lp, A.P, A.Pg, A.Pp = w, 0.6 + 0.3 * sin(e * 34), 0, w, 0.6 - 0.3 * sin(e * 34), 0
	end },
	{ 1.6, function(s, e, A) A.patrzy, A.gp = if e < 1.0 then "cel" else "gracz", 0.10 * sin(pi * udzial(1.0, 1.4, e)) end }, -- zerka na cel i z powrotem
}
P.DROBNE = DROBNE -- dla podglądu
function P:gest(nazwa)
	if not GEST[nazwa] or self.koniec or not self.widac then return end
	if self.g == nazwa and self.t - self.gOd < GEST[nazwa].przerwa then return end
	self.nastG = nazwa
end
function P:_gest(t) -- który gest teraz trwa
	local g = self.g and GEST[self.g]
	if g and t - self.gOd >= g.dl then self.g, g = nil, nil end
	if self.nastG and (self.stan == "stoi" or self.stan == "slizg") and (not g or t - self.gOd >= g.przerwa or (self.stan == "slizg") ~= self.gSlizg) then
		self.g, self.gOd, self.gSlizg, self.nastG = self.nastG, t, self.stan == "slizg", nil
		self.pufal, self.rzucil, self.d, self.beczka, self.wsk = false, false, nil, nil, nil
		self.nastepne = t + 2.2
		if self.g ~= "wskazuje" then self:_dz(self.g) end
	elseif g and self.gSlizg and self.stan ~= "slizg" or g and not self.gSlizg and self.stan == "nurek" then -- wstał albo skoczył na brzuch w połowie gestu
		self.g = nil
	end
	return self.g and GEST[self.g]
end

---------------------------------------------------------------- dokąd teraz
-- F: od kamery przez kotka w głąb ekranu, S: na ekranie w prawo. Miejsce liczy się wobec kotka K: s = w głąb, b = w prawo.
function P:_odsun(c, K, F, S, pil, kier) -- przesuwa miejsce, na którym by przeszkadzał albo nie było go widać
	for _ = 1, 2 do
		local dx, dz = c.X - K.X, c.Z - K.Z
		local s, b = dx * F.X + dz * F.Z, dx * S.X + dz * S.Z
		local trzeba = if s < -14 or s > 17 then 0 elseif s < 0.5 then 3.9 else 3.9 + 0.11 * s -- przed kotkiem zasłoniłby jego, za nim nie byłoby widać Two
		if abs(b) < trzeba then
			local st = if abs(b) < (if self.jak == "stoj" then 0.4 else 2.6) then self.strona elseif b < 0 then -1 else 1
			c += S * (st * trzeba - b)
		end
		if kier and self.jak == "stoj" and self.vg.Magnitude < 1 then -- przed stojącym kotkiem spada bramka treningowa
			local ex, ez = c.X - K.X, c.Z - K.Z
			local a, q = ex * kier.X + ez * kier.Z, ex * -kier.Z + ez * kier.X
			if a > -1 and a < 14.5 and abs(q) < 5 then
				local st = if abs(q) > 0.4 then (if q < 0 then -1 else 1) elseif S.X * -kier.Z + S.Z * kier.X < 0 then -self.strona else self.strona
				c += V3(-kier.Z, 0, kier.X) * (st * 5 - q)
			end
		end
		if pil then -- piłka: ani na niej, ani przed nią
			local ex, ez = c.X - pil.X, c.Z - pil.Z
			local sp, bp = ex * F.X + ez * F.Z, ex * S.X + ez * S.Z
			if sp > -7 and sp < 2.4 and abs(bp) < 3 then c += S * ((if abs(bp) < 0.3 then self.strona elseif bp < 0 then -1 else 1) * 3 - bp) end
		end
		c = (Swiat.wypchnij(c, R + 0.1))
	end
	return V3(c.X, 0, c.Z)
end
function P:_dobre(c, K, S) -- czy to miejsce zostało z boku kotka i nic ich nie dzieli
	return abs((c - K):Dot(S)) > 3 and czysto(K, c, 0.4)
end
function P:_miejsce(t, K, F, S, pil, kier)
	local jak, cel = self.jak, self.cel
	self.dl = 0
	if jak == "stoj" and cel and (cel - K).Magnitude < DALEKO - 5 then return self:_odsun(cel, K, F, S, pil, kier) end
	local vg = self.vg
	local pred = vg.Magnitude
	local function zboku(st, u, ile) return self:_odsun(K + S * (ODSTEP * st) + F * 1.2 + u * ile, K, F, S, pil, nil) end
	if jak == "obok" or not cel then
		local a = min(1, pred / 8)
		local u, ile = if pred > 1 then vg / pred else ZERO, 2.8 * a
		local c = zboku(self.strona, u, ile)
		if self:_dobre(c, K, S) then
			self.zle = t
			local doB = self.bramka and self.bramka - K -- bramka jest na ekranie z tej samej strony: przechodzi na drugą, żeby jej nie zasłaniać
			if doB and doB.Magnitude < 62 and doB:Dot(S) * self.strona > 5 and t > (self.zmiana or 0) then
				local d = zboku(-self.strona, u, ile)
				if self:_dobre(d, K, S) then c, self.strona, self.zmiana = d, -self.strona, t + 4 end
			end
		elseif t - (self.zle or t) > 0.25 then -- z tej strony jest płot albo bramka
			local d = zboku(-self.strona, u, ile)
			if self:_dobre(d, K, S) then c, self.strona, self.zle = d, -self.strona, t end
		end
		return c
	end
	local w = self.dg.pkt
	if t >= self.tG then
		self.tG = t + 0.12
		odswiez(self.dg, K, cel)
	end
	if not self.dg.jest then return zboku(self.strona, ZERO, 0) end
	self.dl = dlugosc(K, w)
	local n = if w[2] and (w[1] - K).Magnitude < 3 then w[2] else w[1]
	local u = (n - K) * V3(1, 0, 1)
	u = if u.Magnitude > 0.1 then u.Unit else F
	local cs = u:Dot(F) -- 1: droga prowadzi w głąb ekranu, −1: za kamerę
	local przed = 3.5 + 8 * gladko(-0.15, 0.55, cs)
	if self.dl < przed + 3 then -- przy samym celu: obok piłki albo obok miejsca, na którym zaraz stanie kotek, po swojej stronie
		local x = if pil and (pil - cel).Magnitude < 6 then V3(pil.X, 0, pil.Z) else cel
		return self:_odsun(x + S * (3.9 * self.strona) + F, K, F, S, pil, nil)
	end
	local bok = u:Dot(S)
	if cs < 0.5 and abs(bok) > 0.35 then self.strona = if bok > 0 then 1 else -1 end -- droga idzie w bok: staje po tej stronie
	local x = gladko(-0.15, 0.5, cs)
	local c = zboku(self.strona, u, 1.6)
	if x > 0 then c = self:_odsun(c:Lerp(wzdluz(K, w, przed), x), K, F, S, pil, nil) end
	if not czysto(K, c, 0.4) then c = wzdluz(K, w, przed * 0.6) end -- wąskie przejście: środkiem, przed kotkiem
	return c
end
local function obejdz(p, n, K, F, S) -- gdy droga prowadzi między kamerą a kotkiem, obchodzi go od drugiej strony
	local s0, b0 = (p - K):Dot(F), (p - K):Dot(S)
	local s1, b1 = (n - K):Dot(F), (n - K):Dot(S)
	if b0 * b1 >= 0 then return n end
	local x = s0 + (s1 - s0) * b0 / (b0 - b1)
	if x > 2.9 or x < -15 then return n end
	local st = if b0 < 0 then -1 else 1
	return K + F * 4.4 + S * (if s0 < 2.4 then 3.7 * st else -3.7 * st)
end
function P:_przyGraczu(K, F, S) -- wolne miejsce kilka studów od gracza, w kadrze
	local st = self.strona
	for _, q in { { 4.9 * st, 2.5 }, { -4.9 * st, 2.5 }, { 5.2 * st, -0.5 }, { -5.2 * st, -0.5 }, { 4 * st, 6 }, { -4 * st, 6 }, { 0, 7 } } do
		local c = K + S * q[1] + F * q[2]
		if (Swiat.wypchnij(c, R + 0.1) - c).Magnitude < 0.05 and czysto(K, c, 0.4) then
			if q[1] ~= 0 then self.strona = if q[1] < 0 then -1 else 1 end
			return c
		end
	end
	return (Swiat.wypchnij(K + F * 3, R + 0.1))
end

---------------------------------------------------------------- pokazywanie i znikanie
function P:_ustawSkale(x)
	self.skala = x
	self.z:rozmiar(WIELK * max(x, 0.05))
end
function P:_wroc(c, t) -- wyskakuje ze śniegu w tym miejscu
	self.p, self.v, self.vc, self.c0, self.stan, self.g, self.nastG, self.d, self.bieg, self.bank, self.pirOd = V3(c.X, 0, c.Z), ZERO, ZERO, nil, "stoi", nil, nil, nil, 0, 0, t + 1.5
	self.kat, self.widac, self.zn, self.znOd = self.doWidza or self.kat, true, "wraca", t
	table.clear(self.du.pkt)
	self.tD, self.nastepne, self.czeka = 0, t + 1.6, nil
	self:_ustawSkale(0)
	self.z:pokaz(true, self.dom)
	self:_puf(12, 5, 1.1, 0.6)
	self:_dz("puf")
end
function P:_schowaj()
	self.widac, self.zn, self.g, self.nastG, self.stan, self.v = false, nil, nil, nil, "stoi", ZERO
	if self.z then self.z:pokaz(false) end
	self.cien.Transparency = 1
end
function P:pokaz(tak)
	self.chce = tak == true
	if self.koniec and not tak then return self:_koniec() end
	if self.chce or not self.widac then return end
	self:_schowaj()
	for _, q in self.pl do q.zyje, q.m.Transparency = false, 1 end
end
function P:gdzie() return self.p or self.cel or D.START end
function P:idz(cel, jak)
	if self.koniec then return end
	if jak ~= self.jak or (cel == nil) ~= (self.cel == nil) or (cel and (cel - self.cel).Magnitude > 0.3) then
		self.tG, self.czeka = 0, nil
		self.nowy = self.nowy or jak ~= self.jak
		if jak ~= self.jak then self.nastepne = min(self.nastepne, self.t + 1.2) end
	end
	self.jak, self.cel = jak or "stoj", if cel then V3(cel.X, 0, cel.Z) else nil
end

---------------------------------------------------------------- ruch
function P:_idz(t, dt, K, F, S, pil, kier)
	local p = self.p
	if self.nowy then -- zostaje po tej stronie kotka, po której właśnie stoi
		self.nowy = false
		local b = (p - K):Dot(S)
		if abs(b) > 1 then self.strona = if b < 0 then -1 else 1 end
	end
	local c = self:_miejsce(t, K, F, S, pil, kier)
	-- jak szybko ucieka samo miejsce (gdy gracz biegnie): Two jedzie razem z nim, zamiast wlec się za nim
	if self.c0 and (c - self.c0).Magnitude < 3 and dt > 0 then
		self.vc += ((c - self.c0) / dt - self.vc) * (1 - exp(-dt * 7))
	else
		self.vc = ZERO
	end
	self.c0 = c
	if t >= self.tD then
		self.tD = t + 0.1
		odswiez(self.du, p, c)
	elseif #self.du.pkt == 1 then
		self.du.pkt[1] = c
	end
	local w = self.du.pkt
	while w[2] and (w[1] - p).Magnitude < 1 do table.remove(w, 1) end
	local prosto = #w <= 1
	local nast = if prosto then c else w[1]
	local reszta = if prosto then (c - p).Magnitude else dlugosc(p, w)
	local le = (nast - p).Magnitude
	-- za daleko, nie ma drogi albo utknął: śnieg tu i śnieg przy graczu
	local jest = self.du.jest
	if not jest or (self.rusza and le > 2 and self.v.Magnitude < 1 and self.stan == "stoi" and not self.g) then self.utknal = (self.utknal or 0) + dt else self.utknal = 0 end
	if not self.zegna and t - (self.znOd or -9) > (if (p - K).Magnitude > DALEKO then 0.4 else 2.5) and ((p - K).Magnitude > DALEKO or reszta > 1.6 * DALEKO or self.utknal > 1) then
		self.zn, self.znOd, self.utknal = "znika", t, 0
		self:_puf(12, 5, 1, 1.2)
		self:_dz("puf")
		return
	end
	local kr = obejdz(p, nast, K, F, S)
	if kr ~= nast then nast, prosto, le = kr, false, (kr - p).Magnitude end
	local d = nast - p
	local slizg = self.stan == "slizg"
	local pred = self.vg.Magnitude
	local vmax = if slizg then max(SLIZG, 1.35 * pred + 6) elseif self.stan == "nurek" then 7 + 26 * udzial(0.10, 0.34, t - self.od) else TUP
	if self.stan == "stoi" then -- drobnych ruchów miejsca nie goni, bo dreptałby bez przerwy
		if self.rusza then
			if le < 0.35 and self.vc.Magnitude < 1.5 then self.rusza = false end
		elseif le > 1.5 or self.vc.Magnitude > 5 then
			self.rusza = true
		end
	end
	local vd = ZERO
	if jest and le > 1e-3 and (self.rusza or slizg or self.stan == "nurek") and not (self.zegna or self.stan == "wstaje") then
		vd = if prosto then self.vc + d * (if slizg then 3.2 else 4) else d / le * min(vmax, 6 + 3.2 * reszta)
		local m = vd.Magnitude
		if m > vmax then vd *= vmax / m end
	end
	local g = self.g and not self.gSlizg and t - self.gOd
	if g and self.stan == "stoi" and g < GEST[self.g].dl - 0.3 and pred < 6 then vd = ZERO end -- najpierw skończy gest
	self.v += (vd - self.v) * (1 - exp(-dt * (if slizg then 7 elseif self.stan == "wstaje" then 9 else 11)))
	-- brzuch: dalej niż parę kroków albo gdy trzeba szybciej, niż umie dreptać
	local e = t - self.od
	if self.stan == "stoi" then
		local spieszy = self.rusza and not self.zegna and (reszta > 7.5 or (self.vc.Magnitude > 10 and le > 1))
		self.szybko = if spieszy and vd.Magnitude > 1 then (self.szybko or 0) + dt else 0
		if self.szybko > 0.05 then
			self.stan, self.od, self.szybko, self.d = "nurek", t, 0, nil
			self:_dz("skok")
		end
	elseif self.stan == "nurek" and e > 0.44 then
		self.stan, self.od, self.slOd = "slizg", t, t
	elseif slizg then
		self.wolno = if (reszta < 1.7 and self.vc.Magnitude < 6) or (self.v.Magnitude < 4 and vd.Magnitude < 5) or self.zegna then (self.wolno or 0) + dt else 0
		if self.wolno > 0.05 and not (self.gSlizg and self.g) and not self.pir then self.stan, self.od, self.wolno = "wstaje", t, 0 end
	elseif self.stan == "wstaje" and e > 0.44 then
		self.stan, self.od, self.rusza = "stoi", t, false
	end
	-- krok i to, na co nie wolno wejść: kotek, miejsce między nim a kamerą, przeszkody
	local q = p + self.v * dt
	local x = q - K
	local s, b = x:Dot(F), x:Dot(S)
	local st = if b < 0 then -1 else 1
	local krok = (16 + 0.8 * pred) * dt
	if s < 0.5 and s > -13 and abs(b) < 3.4 then q += S * (st * min(krok, 3.4 - abs(b))) end
	local m = (q - K).Magnitude
	if m < 2.9 then q += (if m > 0.1 then (q - K) / m else S * st) * min(krok, 2.9 - m) end
	q = (Swiat.wypchnij(q, R))
	self.p = V3(q.X, 0, q.Z)
end
function P:_obrot(t, dt, A) -- dokąd patrzy tułów
	local v = self.v.Magnitude
	local cel
	if self.stan == "slizg" or self.stan == "nurek" then
		cel = if v > 1 then atan2(-self.v.X, -self.v.Z) else self.kat
	elseif A.kat then
		cel = A.kat
	elseif v > 2 and self.rusza then
		cel = atan2(-self.v.X, -self.v.Z)
	else -- twarzą do gracza; małe różnice załatwia sama głowa
		local r = abs(zawin(self.doWidza - self.kat))
		if r > 0.55 then self.kreci = true elseif r < 0.10 then self.kreci = false end
		cel = if self.kreci or self.g then self.doWidza else self.kat
	end
	local r = zawin(cel - self.kat) * (1 - exp(-dt * (if self.stan == "nurek" then 16 elseif self.stan == "slizg" then 9 else 8)))
	r = clamp(r, -9 * dt, 9 * dt)
	self.kat = zawin(self.kat + r)
	self.zakret = r / max(dt, 1e-3)
end

---------------------------------------------------------------- jedna klatka
function P:klatka(t, dt, gracz)
	if self.koniec == "po" then return end
	self.wolane = os.clock()
	if type(gracz) == "table" and rawget(gracz, "p") then self:_klatka(t, dt, gracz.p, gracz.kier, gracz.pilka) else self:_klatka(t, dt, gracz, nil, nil) end
end
function P:_klatka(t, dt, K, kier, pil)
	self.t = t
	K = V3(K.X, 0, K.Z)
	local C = self.C()
	if self.K0 and dt > 0 then
		local v = (K - self.K0) / dt
		if v.Magnitude > 140 then self.vg = ZERO else self.vg += (v - self.vg) * (1 - exp(-dt * 10)) end
	end
	self.K0 = K
	if not self.z then return end
	local o = C:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	local f = V3(K.X - o.X, 0, K.Z - o.Z)
	if f.Magnitude > 1 then self.F = f.Unit end
	local F = self.F
	local S = V3(-F.Z, 0, F.X)
	local nr = Swiat.gdzie(K)
	self.pil, self.bramka = pil, if nr > 0 then V3(0, 0, D.Z[nr] + BRAMKA) else nil
	if kier then kier = if (kier * V3(1, 0, 1)).Magnitude > 0.1 then (kier * V3(1, 0, 1)).Unit else nil end
	self:_snieg(dt, C)
	if self.po then -- pożegnał się: zostały tylko płatki
		if t - self.po > 0.9 then self:_koniec() end
		return
	end
	if not self.widac then
		if not self.chce or self.koniec then return end
		do
			local c = self.p
			if self.jak == "stoj" and self.cel and (self.cel - K).Magnitude < DALEKO then
				c = self:_odsun(self.cel, K, F, S, pil, kier)
			elseif not c or (c - K).Magnitude > 14 or not czysto(K, c, 0.4) then
				c = self:_przyGraczu(K, F, S)
			else
				c = self:_odsun(c, K, F, S, pil, kier)
			end
			self.doWidza = katDo(c, K - F * 3)
			self:_wroc(c, t)
		end
	end
	self.doWidza = katDo(self.p, K - F * 3) -- trochę bardziej do kamery niż do samego kotka, żeby było widać buzię
	self.doKam = katDo(self.p, o)
	-- wielkość: wyskakuje ze śniegu, na koniec w nim znika
	if self.zn == "wraca" then
		local e = t - self.znOd
		self:_ustawSkale(if e >= 0.36 then 1 else max(0.05, sprezyscie(e / 0.36)))
		if e >= 0.36 then self.zn = nil end
	elseif self.zn == "znika" then
		local e = t - self.znOd
		if e >= 0.16 then
			if self.koniec then
				self:_schowaj()
				self.po = t
				return
			end
			local c = if self.jak == "stoj" and self.cel and (self.cel - K).Magnitude < 14 then self:_odsun(self.cel, K, F, S, pil, kier) else self:_przyGraczu(K, F, S)
			self.doWidza = katDo(c, K - F * 3)
			self:_wroc(c, t)
		else
			self:_ustawSkale(1 - 0.9 * e / 0.16)
		end
	end
	if self.zn ~= "znika" then self:_idz(t, dt, K, F, S, pil, kier) end
	self:_zyje(t, dt, K)
	self:_rysuj(t, dt, C, K)
end
function P:_zyje(t, dt, K) -- co robi z siebie: czeka i woła, a gdy nic się nie dzieje, drobne rzeczy
	if self.zegna then
		if self.stan ~= "stoi" or self.zn then return end
		if self.zegna == 0 then
			self.zegna, self.g, self.d, self.nastG = 1, nil, nil, "macha"
		elseif self.zegna == 1 and self.g == "macha" and t - self.gOd > 1.3 then
			self.zegna, self.g, self.nastG = 2, nil, "brawo"
		elseif self.zegna == 2 and self.g == "brawo" and t - self.gOd > 0.74 then -- w połowie drugiego skoku zostaje po nim tylko śnieg
			self.zn, self.znOd = "znika", t
			self:_puf(16, 6, 0.9, 2.4)
			self:_dz("puf")
		end
		return
	end
	if self.stan == "slizg" and self.jak ~= "prowadz" and t > self.nastepne and self.v.Magnitude > 12 then -- jedzie obok gracza: co parę sekund wyskakuje jak z wody
		self.nastG, self.nastepne = "skok", t + 3 + 2 * los(floor(t), self.ziarno)
	end
	if self.stan ~= "stoi" or self.rusza or self.zn then
		self.czeka = nil
		return
	end
	local wola = self.jak == "prowadz" and self.vg.Magnitude < 4 and (self.p - K).Magnitude > 2 and self.dl > 4
	if wola and not self.czeka then
		self.czeka = 0
		self.nastepne = min(self.nastepne, t + 0.15)
	end
	if self.g or self.nastG or self.d or t < self.nastepne then return end
	if wola then
		self.czeka += 1
		self:gest(({ "macha", "wskazuje", "macha", "skok" })[(self.czeka - 1) % 4 + 1])
		self.nastepne = t + 2.6
	else
		self.drobne += 1
		self.d, self.dOd = DROBNE[floor(los(self.drobne, self.ziarno) * #DROBNE) + 1], t
		self.nastepne = t + self.d[1] + 0.9 + 1.7 * los(self.ziarno, self.drobne)
	end
end
function P:_rysuj(t, dt, C, K)
	local A = self.A
	table.clear(A)
	A.h, A.zgn, A.poch, A.przech, A.obrot, A.gy, A.gp, A.gr = 0, 0, 0, 0, 0, 0, 0, 0
	A.L, A.Lg, A.Lp, A.P, A.Pg, A.Pp, A.mina, A.dziob = 0, 0, 0, 0, 0, 0, 0, 0
	local stan, e, v = self.stan, t - self.od, self.v.Magnitude
	local g = self:_gest(t)
	local eg = if g then t - self.gOd else 0
	if g and not self.gSlizg then
		g.f(self, eg, A)
		if g.puf and eg > g.puf and not self.pufal then
			self.pufal = true
			self:_puf(6, 3.4, 0.7)
		end
	elseif self.d and stan == "stoi" then
		local x = t - self.dOd
		if x < self.d[1] and not self.rusza then self.d[2](self, x, A) else self.d = nil end
	end
	self:_obrot(t, dt, A)
	-- chód: kołysze się z boku na bok, w miejscu drepcze przy obracaniu
	local idzie = if stan == "stoi" then max(min(1, v / 5), min(0.7, abs(self.zakret) / 4)) else 0
	self.bieg += (idzie - self.bieg) * (1 - exp(-dt * 14))
	local stara = self.faza
	if self.bieg > 0.02 then self.faza += dt * (1.3 + 0.30 * min(v, TUP)) end
	if self.bieg > 0.3 and floor(2 * self.faza + 0.5) ~= floor(2 * stara + 0.5) then self:_dz("tup") end
	local krok = sin(TAU * self.faza) * self.bieg
	A.przech += 0.12 * krok
	A.gr -= 0.10 * krok
	A.obrot += 0.10 * krok
	-- brzuch: lez 0–1; środek obrotu to środek ciała, więc przewraca się wokół siebie, a nie wokół łapek
	local lez, h, zgn, poch = 0, 0, A.zgn, A.poch
	local G = self.poza.gest
	local wiatr = 0.5 * min(1, v / 8)
	if stan == "nurek" then
		lez = gladko(0.11, 0.36, e)
		h = 0.62 * luk(0.12, 0.40, e)
		zgn = max(zgn, 0.75 * sin(pi * udzial(0, 0.15, e)))
		poch += -0.20 * sin(pi * udzial(0, 0.20, e))
		pletwy(A, 1, 0.5 + 1.2 * sin(pi * udzial(0.02, 0.42, e)), 0.5 * sin(pi * udzial(0.08, 0.42, e)))
		if e > 0.38 and not self.padl then
			self.padl = true
			self:_puf(9, 4.6, 0.8)
			self:_dz("slizg")
		end
		wiatr = 0.8
	elseif stan == "slizg" then
		lez = 1
		local od = t - self.slOd
		local x = (od % 1.25) / 1.25 -- co chwilę odpycha się obiema płetwami
		local m = gladko(0.02, 0.30, x) * (1 - gladko(0.34, 0.52, x))
		pletwy(A, 1, 0.30 + 1.05 * m, 0.55 * m)
		h = 0.03 + 0.03 * abs(sin(od * 9))
		wiatr = 1
		if self.g then -- gest w ślizgu: wyskakuje z brzucha jak z wody; brawo z beczką, macha płetwą od strony gracza
			local u = udzial(0, 0.52, eg)
			local jak = self.g
			if jak == "skok" or jak == "brawo" then
				h += 1.15 * 4 * u * (1 - u)
				poch -= 0.50 * (1 - 2 * u) * (if u > 0 and u < 1 then 1 else 0)
				if jak == "brawo" then self.beczka = TAU * gladko(0.06, 0.48, eg) end
				pletwy(A, 1, 1.5, 0.2)
				A.mina = 2
				if eg > 0.52 and not self.pufal then
					self.pufal = true
					self:_puf(8, 4.4, 0.8)
				end
				if eg > 0.62 then self.g, self.beczka = nil, nil end
			else
				local wm = gladko(0, 0.15, eg) * (1 - gladko(1.0, 1.2, eg))
				local gora = 1.5 + 0.4 * sin(eg * 15)
				if zawin(katDo(self.p, K) - self.kat) > 0 then A.L, A.Lg, A.Lp = 1, mix(0.3, gora, wm), 0 else A.P, A.Pg, A.Pp = 1, mix(0.3, gora, wm), 0 end
				A.mina, A.patrzy = 2, "gracz"
				if eg > 1.2 then self.g = nil end
			end
		end
		if self.jak == "prowadz" and not self.g and not self.pir and v > 12 and self.dl > 32 and t > (self.pirOd or 0) then self.pir, self.pirOd = t, t + 3.6 + 1.6 * los(floor(t), self.ziarno) end
		if self.pir then -- piruet na brzuchu: obraca się buzią do gracza, macha mu i jedzie tak chwilę tyłem
			local u = (t - self.pir) / 1.45
			A.obrot += pi * self.strona * (gladko(0, 0.24, u) + gladko(0.76, 1, u))
			local wm = gladko(0.16, 0.30, u) * (1 - gladko(0.68, 0.82, u))
			local gora = mix(0.3, 1.5 + 0.55 * sin(u * 24), wm)
			if wm > 0 then
				A.mina, A.patrzy, A.L, A.Lg, A.Lp, A.P, A.Pg, A.Pp = if wm > 0.3 then 2 else 0, "gracz", 1, gora, 0, 1, 0.4, 0
			end
			if u >= 1 then self.pir = nil end
		end
		self.pryska = (self.pryska or 0) + dt * min(1, v / 18)
		if self.pryska > 0.05 and v > 8 and h < 0.2 then -- śnieg spod brzucha
			self.pryska = 0
			self.ktory = not self.ktory
			local bok, przod = V3(cos(self.kat), 0, -sin(self.kat)) * (if self.ktory then 0.75 else -0.75), V3(-sin(self.kat), 0, -cos(self.kat))
			self:_platek(self.p + bok * 0.8 - przod * 0.5 + Y * 0.15, bok * (2.5 + 2 * rnd()) - przod * (0.10 * v) + Y * (2.6 + 2.4 * rnd()), 0.18 + 0.16 * rnd(), 0.40 + 0.2 * rnd())
		end
	elseif stan == "wstaje" then
		lez = 1 - gladko(0.03, 0.26, e)
		h = 0.62 * luk(0.02, 0.30, e)
		zgn = max(zgn, 0.8 * sin(pi * udzial(0.28, 0.44, e)))
		pletwy(A, 1 - gladko(0.30, 0.44, e), 1.4 * sin(pi * udzial(0, 0.34, e)) + 0.3, 0.2)
	end
	if stan ~= "nurek" then self.padl = false end
	if stan ~= "slizg" then self.beczka, self.pir = nil, nil end
	self.bank += ((if stan == "slizg" then clamp(0.11 * self.zakret, -0.42, 0.42) else 0) - self.bank) * (1 - exp(-dt * 9))
	local pochyl = 1.45 * lez + poch -- do przodu
	-- głowa: patrzy przed siebie, a co chwilę na gracza; stojąc, cały czas na gracza (albo na cel, gdy go pokazuje)
	local naCo = A.patrzy
	if not naCo then naCo = if lez > 0.5 then (if (t + self.ziarno) % 2.1 < 0.95 then "gracz" else nil) elseif v > 2 and self.rusza then nil else "gracz" end
	local gy = 0
	if naCo then
		local cel = if naCo == "cel" then self:_coPokazac() else K
		local zakres = if lez > 0.5 then 2.2 else 1.15
		local dokad = katDo(self.p, cel)
		if naCo == "cel" and lez < 0.5 then dokad = self.doKam + clamp(zawin(dokad - self.doKam), -1, 1) end -- stojąc, patrzy na cel najwyżej z profilu: nie pokazuje tyłu głowy
		gy = clamp(zawin(dokad - self.kat - A.obrot), -zakres, zakres)
	end
	self.gy = (self.gy or 0) + (gy - (self.gy or 0)) * (1 - exp(-dt * 10))
	local s = self.poza
	s.t, s.bieg, s.faza, s.zgniot, s.skok = t, self.bieg, self.faza, min(1, zgn), 0
	s.glowa = KAT(1.18 * lez, 0, 0) * KAT(0, self.gy + A.gy, 0) * KAT(A.gp, 0, A.gr)
	s.radosc = A.radosc
	G.mina, G.dziob, G.kop, G.wiatr, G.slizg = A.mina, A.dziob, A.kop, wiatr, if lez > 0.6 then lez else nil
	local a, b = G.skrzL, G.skrzP
	a[1], a[2], a[3], b[1], b[2], b[3] = A.L, A.Lg, A.Lp, A.P, A.Pg, A.Pp
	-- środek ciała: stojąc 0,85 skali nad ziemią, leżąc 0,47
	local k = WIELK * self.skala
	local wys = (h + A.h + 0.85 + (0.47 - 0.85) * lez) * k
	local cf = C * CF(self.p.X, wys, self.p.Z) * KAT(0, self.kat + A.obrot, 0) * KAT(0, 0, A.przech + self.bank + (self.beczka or 0)) * KAT(-pochyl, 0, 0) * CF(0, -0.85 * k, 0)
	self.z:ustaw(cf, s)
	local r = 2 * k * (0.66 + 0.12 * lez) * (1 - 0.28 * min(1, h + A.h))
	self.cien.Size = V3(0.04, r, r)
	self.cien.CFrame = C * CF(self.p.X, 0.05, self.p.Z) * KAT(0, 0, pi / 2)
	self.cien.Transparency = 0.62
end

---------------------------------------------------------------- koniec
function P:_koniec()
	if self.koniec == "po" then return end
	self.koniec = "po"
	if self.petla then self.petla:Disconnect() end
	self.odlacz()
	if self.z then self.z:usun() end
	self.dom:Destroy()
	self.z = nil
end
function P:znikaj(odRazu)
	if self.koniec then
		if odRazu then self:_koniec() end
		return
	end
	self.koniec = "zegna"
	if odRazu or not self.widac or not self.z or not self.K0 then return self:_koniec() end
	self.zegna, self.nastG = 0, nil
	-- od teraz może go już nikt nie wołać, więc klatki liczy sam
	local sygnal = RunService.RenderStepped
	if sygnal then
		self.petla = sygnal:Connect(function(dt)
			if os.clock() - self.wolane > 0.08 then self:_klatka(self.t + min(dt, 0.05), min(dt, 0.05), self.K0, nil, nil) end
		end)
	end
end
return P
