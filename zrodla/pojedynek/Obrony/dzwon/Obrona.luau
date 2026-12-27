--!native
--!optimize 2
-- OBRONA „TEMPLE BELLKEEPER”: kot w zbroi pcha drewnianą belkę na linach, a z nieba spada olbrzymi spiżowy dzwon i staje przed bramką między dwoma kamiennymi lwami.
-- Belka uderza w dzwon: kwadratowe pierścienie dźwięku przyginają trawę, odpychają piłkę i ta zawisa, drżąc, w ostatnim z nich.
-- Obrona: najmocniejsze uderzenie wybija piłkę do łap bramkarza. Gol: spiż pęka złotą rysą, dzwon odskakuje i kołysze się na linie, a piłka wpada pod nim do bramki.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau, swoje (i ruch belki) ma w CzasDzwonu.luau.
-- Z czego to jest: rzeźby modele/skille/dzwon.py (DaneDzwonu, DaneRysy, DaneBelki, DaneLiny, DaneStraznikow), a pierścienie, trawa, płyty i kurz to kostki z jednego roju.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDzwonu)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local DaneD, DaneR, DaneB = require(script.Parent.DaneDzwonu), require(script.Parent.DaneRysy), require(script.Parent.DaneBelki)
local DaneL, DaneP = require(script.Parent.DaneLiny), require(script.Parent.DaneStraznikow)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO, TAU = Vector3.yAxis, Vector3.zero, 2 * math.pi
local M = {}
M.__index = M
local GOL = Czas.GOL
local KON, PEK, LAP, RZUT, WRACA = Czas.KON, Czas.PEK, Czas.LAP, Czas.RZUT, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- koniec siłowania
local PUK, SPADA, LAD, OCZY, BONG, FINAL, ZNIKA, RYSY = Moje.PUK, Moje.SPADA, Moje.LAD, Moje.OCZY, Moje.BONG, Moje.FINAL, Moje.ZNIKA, Moje.RYSY
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local PB, DZ, KI = Styl.PK, Styl.DZWON, Styl.KIER -- piłka i dzwon w układzie bramki
local RK, UCHO = 5.6, 13.8 -- promień kielicha, wysokość zaczepu liny
local LWX, LWZ = 10.4, 3.2 -- lwy

-- uderzenia w spiż: { chwila, siła }
local UDERZENIA = { { BONG, 1 } }
for _, u in Moje.UDERZENIA do table.insert(UDERZENIA, { u, 0.7 }) end
if not GOL then table.insert(UDERZENIA, { FINAL, 1.7 }) end

---------------------------------------------------------------- ruch dzwonu
local function pchniecie(t) -- 0–1: piłka napiera, zaraz potem dźwięk ją odpycha
	if t <= KON or t >= PEK then return 0 end
	local w = 0
	for _, s in Moje.PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.10, s + 0.40, t))) end
	return w
end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
local function dzwoni(t) -- 0–1,7: jak mocno drga spiż
	local w = 0
	for _, u in UDERZENIA do if t >= u[1] then w = max(w, u[2] * exp(-3.2 * (t - u[1]))) end end
	if GOL then for i, s in RYSY do if t >= s then w = max(w, (0.5 + 0.2 * i) * exp(-3 * (t - s))) end end end
	return w
end
-- (gol) o ile stopni podnosi się przód kielicha, zanim dzwon odskoczy
local NAPOR = { { PEK - 0.05, 0 }, { RYSY[1], 1.6 }, { RYSY[1] + 0.10, 1.2 }, { RYSY[2], 3.6 }, { RYSY[2] + 0.09, 3.0 }, { RYSY[3], 5.6 }, { PCHA, 8.0 } }
local TYL = V3(0, 0, -RK) -- krawędź, na której dzwon się przechyla
local SR = V3(0, 5.6, 0) -- środek ciężaru
local function przechyl(a) return CF(DZ + TYL) * KAT(-rad(a), 0, 0) * CF(-TYL) end
local ODSKOK = przechyl(8) * SR
local BOK = Y:Cross(-KI) -- oś, wokół której dzwon kiwa się od belki
local function dzwonCF(t) -- → CFrame podstawy dzwonu w układzie bramki albo nil
	if t <= SPADA then return nil end
	if t < LAD then return CF(DZ + V3(0, 36 * (1 - udzial(SPADA, LAD, t) ^ 2), 0)) end
	local e = t - LAD
	local cf
	local d = t - PCHA
	if GOL and d > 0 then -- ODSKOK: podmuch podrywa przód, lina łapie ciężar i dzwon się na niej kołysze
		local y = 4.6 * (1 - exp(-13 * d)) + (if d < 0.58 then 14 * d - 12 * d * d else 4.08 - 0.55 * (1 - exp(-3 * (d - 0.58)) * cos(7 * (d - 0.58))))
		local x = udzial(ZNIKA, ZNIKA + 0.85, t)
		y += 30 * x * x
		local a = 27 * exp(-1.25 * d) * cos(4.4 * d) * (1 - exp(-15 * d)) + 8 * exp(-15 * d)
		cf = CF(ODSKOK + V3(0.5 * exp(-d) * sin(5 * d), y, -0.7 * (1 - exp(-6 * d)))) * KAT(-rad(a), 0, rad(7 * exp(-1.1 * d) * sin(5.3 * d))) * CF(-SR)
	elseif GOL and t > PEK - 0.05 then
		cf = przechyl(klucze(NAPOR, t, 2) + 0.35 * gladko(PEK, PCHA, t) * sin(71 * t))
	else
		cf = CF(DZ)
		if t > ZNIKA then
			local x = udzial(ZNIKA, ZNIKA + 1.35, t)
			cf += V3(0, 38 * x * x, 0)
			cf *= KAT(0, 0, rad(3.5 * gladko(0, 0.2, x)) * sin(5 * (t - ZNIKA)))
		end
	end
	if t < PCHA + 0.4 then
		-- ląduje: wbija się w ziemię, sprężynuje i siada
		local y = -0.10 * (1 - gladko(ZNIKA, ZNIKA + 0.2, t)) - 0.34 * exp(-9 * e) * cos(19 * e)
		cf = CF(0, y, 0) * cf * KAT(rad(1.5) * exp(-5 * e) * sin(16 * e), 0, rad(1.1) * exp(-5 * e) * sin(13 * e))
	end
	-- belka kiwa dzwonem, a spiż drży
	local k, dr = 0, dzwoni(t)
	for _, u in UDERZENIA do
		local q = t - u[1]
		if q > 0 and q < 1.6 then k += u[2] * 1.9 * exp(-4.5 * q) * sin(15 * q) end
	end
	if abs(k) > 0.001 then cf *= CFrame.fromAxisAngle(BOK, rad(k)) end
	if pchniecie(t) > 0 then cf *= KAT(-rad(0.5) * pchniecie(t), 0, 0) end
	if dr > 0.02 then cf += V3(0.07 * dr * sin(2 * pi * 14 * t), 0, 0.05 * dr * sin(2 * pi * 11 * t + 1)) end
	return cf
end
local function wyrasta(t, od, h, ile) -- wysokość rzeczy, która wyrasta z ziemi; h: jej wysokość
	if t <= od then return -h end
	return -h * (1 - wyjscie(udzial(od, od + (ile or 0.42), t), 3))
end

---------------------------------------------------------------- pierścień, w którym wisi piłka
local PRZY = BONG + 0.12
local function pierscien(t) -- → promień, przesunięcie w stronę dzwonu
	local p = pchniecie(t)
	local r = 1.95 - 0.32 * p + 0.10 * sin(2 * pi * 3.3 * t) * (0.4 + 0.6 * p) + 0.55 * blysk(t - KON, 7)
	for _, u in UDERZENIA do if t > u[1] then r += 0.30 * u[2] * exp(-7 * (t - u[1])) end end
	if GOL then r -= 0.35 * gladko(PEK, PCHA, t) end
	return r, 0.42 * p + (if GOL then 0.4 * gladko(PEK, PCHA, t) else 0)
end

---------------------------------------------------------------- co widzi strzał: dwa boki złotego pierścienia, a za nimi dzwon
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	local w = {}
	local r, co = pierscien(math.clamp(t, KON, PCHA))
	for i = 1, 2 do
		local st = if i == 1 then -1 else 1
		local p = BRAMA * (PB + V3(st * min(r, 1.75), 0, -0.25 - co))
		local ku = (PK - p).Unit
		local g = BRAMA.ZVector
		g = (g - ku * g:Dot(ku)).Unit
		w[i] = CFrame.fromMatrix(p, g:Cross(ku), g)
	end
	return w
end
function M.nadgarstki(t) -- pionowe boki pierścienia
	local w = {}
	local r, co = pierscien(math.clamp(t, KON, PCHA))
	for i = 1, 2 do w[i] = { cf = BRAMA * CF(PB + V3((if i == 1 then -1 else 1) * r, 0, -co)), bok = 0.6, dl = 2.6 } end
	return w
end
M.BRYLA = V3(10.6, 11.4, 10.6) -- stojący dzwon
function M.tulow(t) return BRAMA * CF(DZ + V3(0, 5.7, 0)) end

---------------------------------------------------------------- piłka po obronie: fala wybija ją łukiem do łapy, na końcu wyrzut do strzelca
local rece
local function chwyty(kto)
	rece = rece or { kto:pilka(LAP), kto:pilka(RZUT) }
	return rece
end
function M.pilka(t, kto)
	local rk = chwyty(kto)
	if t < LAP then
		local x = udzial(PCHA, LAP, t)
		return PK:Lerp(rk[1], x) + Y * (4 * 3.3 * x * (1 - x)) + BRAMA.ZVector * (4 * 1.6 * x * (1 - x))
	elseif t <= RZUT then
		return kto:pilka(t)
	end
	local x = udzial(RZUT, WRACA, t)
	return rk[2]:Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { LAD, 0.46 }, { BONG, 0.22 }, { KON, 0.10 } }
for _, w in if GOL then { { RYSY[1], 0.06 }, { RYSY[2], 0.09 }, { RYSY[3], 0.12 }, { PCHA, 0.46 }, { Moje.WRACA, 0.08 }, { Moje.SIAD, 0.08 } } else { { FINAL, 0.36 }, { LAP, 0.05 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- budowa
local TONY = {
	RGB(255, 240, 176), RGB(255, 200, 70), RGB(236, 150, 42), RGB(160, 88, 40), -- 1–3 dźwięk, 4 okruchy spiżu
	RGB(226, 214, 216), RGB(178, 164, 184), RGB(126, 112, 146), -- 5–7 kurz i kamień
	RGB(84, 226, 146), RGB(40, 150, 104), RGB(255, 158, 196), RGB(24, 18, 44), RGB(255, 222, 122), RGB(62, 46, 62), -- 8, 9 trawa, 10 płatki, 11 cień, 12 jasne złoto, 13 ziemia pod dzwonem
}
local ZLOTO, KURZ, OKRUCHY = { 1, 2, 3 }, { 5, 6, 7 }, { 2, 4, 3, 4, 1 }
-- trawa: kępki wokół dzwonu, widać je tylko wtedy, gdy przechodzi przez nie fala
local TRAWA = {}
for w, R in { 8.2, 10.4, 12.8 } do
	local n = 14 + 4 * w
	for i = 1, n do
		local a = (i + 0.5 * (w % 2)) / n * TAU
		local r = R / (abs(cos(a)) ^ 4 + abs(sin(a)) ^ 4) ^ 0.25 + 0.9 * (los(i, w) - 0.5)
		local p = DZ + V3(r * cos(a), 0, r * sin(a))
		if p.Z > 2 and not (abs(p.X) > 7.2 and p.Z < 7) then table.insert(TRAWA, { p = p, r = R, od = V3(cos(a), 0, sin(a)), h = 1.2 + 0.7 * los(i, 3 + w), ton = if (i + w) % 3 == 0 then 9 else 8 }) end
	end
end
-- klocki kwadratowego pierścienia o promieniu 1: miejsce, długość wzdłuż X i Z, ton
local function klockiRamy(n)
	local function q(a) return V3(sin(a), 0, cos(a)) / (abs(sin(a)) ^ 3.4 + abs(cos(a)) ^ 3.4) ^ (1 / 3.4) end
	local dl = { [0] = 0 }
	for i = 1, 512 do dl[i] = dl[i - 1] + (q(i / 512 * TAU) - q((i - 1) / 512 * TAU)).Magnitude end
	local rog, j = {}, 0
	for i = 0, n do
		while j < 512 and dl[j] < dl[512] * i / n - 1e-9 do j += 1 end
		rog[i] = q(j / 512 * TAU)
	end
	local w = {}
	for i = 1, n do
		local a, b = rog[i - 1], rog[i]
		w[i] = { p = (a + b) / 2, dx = abs(a.X - b.X) * 1.02, dz = abs(a.Z - b.Z) * 1.02, t = if i % 3 == 0 then 1 else 0, w = 0.92 + 0.08 * (i % 2) }
	end
	return w
end
local RAMA = klockiRamy(16)
-- płyty murawy wypchnięte przez kielich
local PLYTY = {}
for i = 1, 15 do
	local a = i / 15 * TAU + 0.10 * (los(i, 2) - 0.5)
	PLYTY[i] = { a = a, kat = rad(24 + 20 * los(i, 4)), b = V3(1.5 + 0.7 * los(i, 5), 0.42, 1.0 + 0.5 * los(i, 6)), ton = 6 + i % 2, op = 0.05 * los(i, 7) }
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	if not GOL then chwyty(sc.bramkarz) end
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Dzwon" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.dzwon = Mix.rzezba(dom, DaneD)
	s.lwy = { Mix.rzezba(dom, DaneP), Mix.rzezba(dom, DaneP) }
	s.rysy = {}
	for i, k in DaneR.kosci do
		s.rysy[i] = bryla(DaneR, k[1])
		s.rysy[i].staw = CF(k[3], k[4], k[5])
	end
	s.belka = bryla(DaneB, "Belka")
	s.liny = { bryla(DaneL, "Lina"), bryla(DaneL, "Lina"), bryla(DaneL, "Lina") } -- dzwonu, dwie belki
	s.roj = Mix.roj(dom, 126, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 5, { TONY[1], TONY[2], TONY[10] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 198, 110), false, 0, 20, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek (cf w układzie bramki); skala: liczba albo Vector3, 0 ją chowa
	local jest = if type(skala) == "number" then skala > 0.02 else min(skala.X, skala.Z) > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
local function jasnosc(x, m, ciemna) -- świecąca bryła: 0 przygaszona, 1 pełna barwa; x.jas pamięta tylko, co jest wpisane w część
	m = math.round(math.clamp(m, 0, 1) * 40) / 40
	if x.jas ~= m then
		x.jas = m
		x.m.Color = ciemna:Lerp(Color3.new(1, 1, 1), m)
	end
end
local function wGore(a, b) -- lina z a w stronę b
	local y = (b - a).Unit
	local x = (Vector3.xAxis - y * y.X).Unit
	return CFrame.fromMatrix(a, x, y)
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, r in { self.dzwon, self.lwy[1], self.lwy[2] } do r:schowaj() end
	for _, k in { self.belka, self.liny[1], self.liny[2], self.liny[3], self.rysy[1], self.rysy[2], self.rysy[3] } do poloz(k, 0) end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- jedna chwila
local PRZYGAS, SLEPE = RGB(200, 172, 140), RGB(120, 92, 84)
function M:_dzwon(t)
	local cf = dzwonCF(t)
	local d = t - PCHA
	if not cf or cf.Position.Y > 30 then
		self.dzwon:schowaj()
		for _, r in self.rysy do poloz(r, 0) end
		return poloz(self.liny[1], 0)
	end
	self.dzwon:ustaw(BRAMA * cf, 1)
	jasnosc(self.dzwon.k.Lapka, 0.30 + 0.05 * sin(2.4 * Tempo.gra(t)) + 0.75 * min(1, dzwoni(t)) + 0.25 * pchniecie(t) + (if GOL and d > 0 then 0.5 * exp(-1.5 * d) else 0), PRZYGAS)
	local u = cf * V3(0, UCHO, 0)
	poloz(self.liny[1], V3(0.88, 1, 0.88), wGore(u, V3(DZ.X, max(u.Y + 22, 40), DZ.Z)))
	for i, r in self.rysy do
		local w = if GOL then sprezyscie(udzial(RYSY[i], RYSY[i] + 0.10, t)) else 0
		poloz(r, w, cf * r.staw)
		if r.wl then jasnosc(r, 0.62 + 0.38 * blysk(t - RYSY[i], 5) + 0.4 * blysk(d, 2) + 0.10 * sin(9 * t + i), RGB(214, 128, 60)) end
	end
end
-- (gol) belka odrzucona podmuchem: ile dalej i ile wyżej
local ODRZUT = { { PCHA, Moje.LUZ, 0 }, { PCHA + 0.09, 3.2, 2.5 }, { PCHA + 0.24, 9.4, 3.6 }, { PCHA + 0.40, 11.0, 2.4 }, { Moje.WRACA, 7.8, 0 }, { Moje.WRACA + 0.14, 6.4, 0.2 }, { Moje.WRACA + 0.45, 8.2, 0.6 } }
function M:_belka(t)
	local od, wys = Moje.belka(t), 0
	if GOL and t > PCHA then od, wys = klucze(ODRZUT, t, 2), klucze(ODRZUT, t, 3) end
	wys += 0.03 * od * od * (if t < PCHA then 1 else 0)
	local x = udzial(Moje.BELKA, Moje.BELKA + 0.46, t)
	wys += 27 * (1 - wyjscie(x, 2)) + (if x >= 1 then 0.5 * exp(-6 * (t - Moje.BELKA - 0.46)) * sin(14 * (t - Moje.BELKA - 0.46)) else 0)
	local z = udzial(ZNIKA + (if GOL then 0.05 else 0.10), ZNIKA + (if GOL then 0.80 else 1.2), t)
	wys += 30 * z * z
	if x <= 0 or wys > 26 then
		for _, k in { self.belka, self.liny[2], self.liny[3] } do poloz(k, 0) end
		return
	end
	local p = DZ + KI * (Styl.STYK + od) + V3(0, Styl.WYS_BELKI + wys, 0)
	local kr = 0
	if GOL and t > PCHA then kr = 0.22 * exp(-1.5 * (t - PCHA)) * sin(9 * (t - PCHA)) end
	local cf = CFrame.lookAlong(p, -KI) * KAT(kr, 0, 0)
	poloz(self.belka, 1, cf)
	local spok = DZ + KI * (Styl.STYK + Moje.LUZ)
	for i, q in { 1.8, 3.6 } do
		poloz(self.liny[i + 1], V3(0.5, 1.05, 0.5), wGore(cf * V3(0, 1.72, q), V3(spok.X, 0, spok.Z) + KI * q + V3(0, max(30, wys + 28), 0)))
	end
end
function M:_lwy(t)
	local d, g = t - PCHA, Tempo.gra(t)
	local pil = BRAMA:PointToObjectSpace(self.sc.pilka.m.Position)
	for i, p in self.lwy do
		local st = if i == 1 then -1 else 1
		local y = wyrasta(t, Moje.LWY[i], 10.2, 0.40)
		local z = udzial(ZNIKA + 0.04 * i, ZNIKA + 0.04 * i + (if GOL then 0.60 else 1.0), t)
		y -= 10.4 * z * z
		if y < -10 then
			p:schowaj()
			continue
		end
		-- od huku podskakują razem z cokołami
		for _, h in { { LAD, 0.55 }, { FINAL, 0.35 }, { if GOL then PCHA else 1e3, 0.5 } } do
			local q = (t - h[1] - 0.03) / 0.30
			if q > 0 and q < 1 then y += h[2] * 4 * q * (1 - q) end
		end
		local ob = KAT(0, -st * 0.36, 0)
		if GOL and d > 0 then ob = KAT(-0.10 * wyjscie(min(1, d / 0.3), 2) * (1 - 0.5 * gladko(0.4, 0.9, d)), 0, 0) * ob end
		local pod = V3(st * LWX, y, LWZ)
		local v = ob:VectorToObjectSpace((if GOL and d > 0.25 then DZ + V3(0, 14, 0) else pil) - pod - V3(0, 7, 0))
		local uw = gladko(OCZY, OCZY + 0.25, t)
		local yaw, pitch = math.clamp(math.atan2(v.X, max(0.5, v.Z)), -0.8, 0.8) * uw, math.clamp(math.atan2(v.Y, sqrt(v.X * v.X + v.Z * v.Z)), -0.32, 0.36) * uw
		local dr = 0.03 * min(1, dzwoni(t)) * sin(2 * pi * 13 * t + i)
		p:ustaw(BRAMA * CF(pod) * ob, 1, { Glowa = KAT(0, yaw + dr, 0) * KAT(-pitch + 0.02 * sin(2 * g + i), 0, 0) })
		jasnosc(p.k.Oczy, gladko(OCZY, OCZY + 0.10, t), SLEPE)
	end
end

function M:_roj(t, ku)
	local roj, g, d = self.roj, Tempo.gra(t), t - PCHA
	local kot = self.sc.bramkarz
	-- RAMA: kwadratowy pierścień o schodkowych rogach. Każdy klocek jest tak długi, jak odcinek obwodu, który przykrywa, więc pierścień nie ma dziur; leży w XZ układu cf
	local function rama(cf, R, b, tony)
		if b < 0.16 then return end -- cieńsza wygląda jak drut
		roj:grupa(BRAMA * cf.Position, BRAMA.Rotation * cf.Rotation)
		for _, k in RAMA do
			roj:kostka(BRAMA * (cf * (k.p * R)), V3(max(b, k.dx * R), b * k.w, max(b, k.dz * R)), tony[k.t % #tony + 1])
		end
	end
	local PION = KAT(pi / 2, 0, 0) -- rama stoi przodem do strzelca
	local function lezy(p, od, dl, R0, R1, bok, ton) -- pierścień leżący wokół dzwonu
		local y = (t - od) / dl
		if y > 0 and y < 1 then rama(CF(p), mix(R0, R1, wyjscie(y, 2)), bok * min(1, y * 8) * (1 - gladko(0.45, 1, y)), ton) end
	end
	local function stoi(z0, z1, od, dl, R0, R1, bok, ton) -- pierścień dźwięku: idzie od dzwonu ku strzelcowi i rośnie
		local y = (t - od) / dl
		if y > 0 and y < 1 then rama(CF(mix(0, PB.X, y), mix(4.4, PB.Y, min(1, y * 2)), mix(z0, z1, wyjscie(y, 1.6))) * PION, mix(R0, R1, wyjscie(y, 1.6)), bok * min(1, y * 7) * (1 - gladko(0.5, 1, y)), ton or { 2, 12 }) end
	end
	local function puch(p, n, R, od, zyc, z) Mix.klab(roj, n, BRAMA * p, R, (t - od) / zyc, z, KURZ) end
	local function trawa(od, sila, ile) -- fala przechodzi przez trawę: kępka wstaje, kładzie się na zewnątrz i znika
		local e = t - od
		if e <= 0 or e > 1.1 then return end
		local R = 5.8 + 13 * wyjscie(e / 1.1, 1.7)
		for i, k in TRAWA do
			if ile < 60 and i % 2 == 0 then continue end
			local x = (R - k.r) / 4.8
			if x > 0 and x < 1 then
				local h = k.h * sila * sin(pi * x ^ 0.5)
				local kl = 0.62 * sin(pi * min(1, x * 1.15)) + 0.06
				local rot = CFrame.fromAxisAngle(Y:Cross(k.od), kl)
				if h > 0.08 then
					roj:grupa(BRAMA * k.p, BRAMA.Rotation * rot)
					roj:kostka(BRAMA * (k.p + rot:VectorToWorldSpace(V3(0, h / 2, 0))), V3(0.5, h, 0.32), k.ton)
				end
			end
		end
	end

	-- 1. PIERWSZE UDERZENIE, w powietrze: pierścienie lecą w niebo tam, gdzie zaraz stanie dzwon
	puch(V3(BRAMA:PointToObjectSpace(kot.baza.Position).X + 8.6, 0.3, 7.8), 8, 1.4, Moje.STOI - 0.02, 0.8, 11)
	if t > PUK and t < PUK + 0.75 then
		for i = 0, 2 do
			local y = (t - PUK - 0.09 * i) / 0.55
			if y > 0 and y < 1 then
				rama(CF(DZ + V3(0, 1 + 19 * y ^ 1.3, 0)), 4.8 - 1.2 * y, 0.9 * min(1, y * 7) * (1 - gladko(0.7, 1, y)), { 2, 12 })
			end
		end
	end
	-- cień rośnie na murawie, zanim dzwon spadnie
	local c = gladko(PUK + 0.05, LAD, t)
	if c > 0.02 and t < LAD then
		roj:grupa(BRAMA * DZ)
		roj:kostka(BRAMA * (DZ + V3(0, 0.05, 0)), V3(11 * c, 0.05, 7.4 * c), 11)
		roj:kostka(BRAMA * (DZ + V3(0, 0.06, 0)), V3(7.4 * c, 0.05, 11 * c), 11)
	end
	if GOL and d > 0 and t < ZNIKA + 0.45 then -- odcisk kielicha w murawie
		local q = 1 - gladko(ZNIKA + 0.05, ZNIKA + 0.45, t)
		roj:grupa(BRAMA * DZ)
		roj:kostka(BRAMA * (DZ + V3(0, 0.05, 0)), V3(11 * q, 0.05, 7.4 * q), 13)
		roj:kostka(BRAMA * (DZ + V3(0, 0.06, 0)), V3(7.4 * q, 0.05, 11 * q), 13)
	end
	-- 2. LWY wyrastają
	for i, od in Moje.LWY do puch(V3((if i == 1 then -1 else 1) * LWX, 0.3, LWZ + 2.4), 8, 1.8, od + 0.02, 0.8, 24 + i) end
	-- 3. DZWON STAJE: płyty murawy, kurz, fala przez trawę
	if t > LAD and t < ZNIKA + 0.8 then
		local zn = gladko(ZNIKA + 0.05, ZNIKA + (if GOL then 0.45 else 0.7), t)
		for i, k in PLYTY do
			local x = sprezyscie(udzial(LAD + k.op, LAD + 0.20 + k.op, t))
			local od = V3(sin(k.a), 0, cos(k.a))
			local rot = CFrame.lookAlong(ZERO, -od) * KAT(-k.kat * x, 0, 0)
			local p = DZ + od * 6.5 + V3(0, -0.5 + 0.72 * x - 1.2 * zn, 0)
			if p.Y > -0.9 then
				roj:grupa(BRAMA * p, BRAMA.Rotation * rot)
				roj:kostka(BRAMA * p, k.b * max(0.05, x * (1 - 0.6 * zn)), k.ton)
			end
		end
	end
	for i = 0, 5 do
		local a = (i + 0.5) / 6 * TAU
		puch(DZ + V3(6 * sin(a), 0.4, 6 * cos(a)) + V3(sin(a), 0, cos(a)) * (3.2 * wyjscie(udzial(LAD, LAD + 0.7, t), 3)), 7, 2.0, LAD - 0.01, 0.95, 30 + i)
	end
	lezy(DZ + V3(0, 0.4, 0), LAD, 0.55, 5.8, 13, 0.9, { 5, 6 })
	trawa(LAD + 0.02, 1, 60)
	-- 4. DŹWIĘK: po każdym uderzeniu pierścienie idą ku piłce, a przy ziemi fala kładzie trawę
	local styk = DZ + KI * Styl.STYK + V3(0, Styl.WYS_BELKI, 0)
	for i, u in UDERZENIA do
		local s, m = u[1], u[2]
		if t > s and t < s + 1.6 then
			local dl = if m > 1.2 then 0.60 else 0.80
			for k = 0, (if m >= 1 then 1 else 0) do stoi(DZ.Z + 4.4, PB.Z + 1.0 + 2.6 * min(m, 1.2), s + 0.11 * k, dl, 2.0, 2.4 + 1.9 * m + 0.6 * k, 0.42 + 0.14 * m, if k % 2 == 0 then { 2, 12 } else { 3, 2 }) end
			lezy(DZ + V3(0, 0.45, 0), s, 0.80, 5.9, 8.5 + 4.5 * m, 0.45 + 0.2 * m, { 3, 2 })
			trawa(s + 0.02, 0.6 + 0.4 * m, 34)
			Mix.wybuch(roj, 6, BRAMA * styk, t - s, { zas = 2.6 * m, zyc = 0.5, bok = 0.32, spad = 8, ton = ZLOTO, ziarno = 40 + i })
		end
	end
	-- ostatni pierścień trzyma piłkę
	local w = gladko(PRZY, KON, t) * (1 - gladko(PCHA, PCHA + 0.04, t))
	if w > 0.02 then
		local r, co = pierscien(t)
		rama(CF(PB + V3(0, 0, -co)) * PION, r, 0.50 * w * (1 + 0.08 * sin(2 * pi * 5 * t)), { 12, 1 })
	end
	Mix.wybuch(roj, 5, PK, t - KON, { zas = 3.6, zyc = 0.6, bok = 0.34, spad = 4, ton = ZLOTO, ziarno = 21, kier = BRAMA.ZVector * 1.5 })
	-- płatki z drzew krainy, które porwała fala
	for i = 1, 6 do
		local e = t - (if t > PCHA then PCHA else BONG) - 0.10 * los(i, 5)
		local x = e / 2.4
		if x > 0 and x < 1 then
			local a = i / 6 * TAU
			local q = DZ + V3(cos(a) * (5.5 + 6 * wyjscie(x, 2)), 8.5 - 7.5 * x + 1.2 * sin(3 * e + i), 2 + 4 * los(i, 8) + sin(a) * (3 + 3 * x))
			roj:grupa(BRAMA * q, BRAMA.Rotation * KAT(3 * e + i, 2 * e, i))
			roj:kostka(BRAMA * q, V3(0.42, 0.12, 0.42) * (min(1, x * 9) * (1 - gladko(0.8, 1, x))), 10)
		end
	end
	if GOL then
		-- 5a. SPIŻ PĘKA: okruchy, spod uniesionego kielicha bucha światło
		for i, s in RYSY do Mix.wybuch(roj, 8, BRAMA * (DZ + V3(-0.8 + 0.8 * i, 1.2 + 3 * (i - 1), 5.2)), t - s, { zas = 2.6 + 0.5 * i, zyc = 0.6, bok = 0.32, spad = 12, ton = OKRUCHY, ziarno = 50 + i, kier = BRAMA.ZVector * 1.5 }) end
		local sw = gladko(PEK, PCHA, t) * (1 - gladko(0.10, 0.45, d)) + 0.6 * blysk(d, 5)
		if sw > 0.05 then
			roj:grupa(BRAMA * DZ)
			local q = min(1, 0.5 + sw) * (1 - gladko(0.12, 0.45, d))
			roj:kostka(BRAMA * (DZ + V3(0, 0.09, 0.2)), V3(10.2 * q, 0.10, 6.8 * q), 2)
			roj:kostka(BRAMA * (DZ + V3(0, 0.10, 0.2)), V3(6.8 * q, 0.10, 10.2 * q), 2)
			for i = -2, 2 do
				local a = i * 0.42
				local dl = (3.4 + 1.6 * los(i + 9, 3)) * sw * (0.85 + 0.15 * sin(40 * t + 2 * i))
				local R = KAT(0, a, 0) * KAT(-0.05, 0, 0)
				local p = DZ + R:VectorToWorldSpace(V3(0, 0, 5.4 + dl / 2)) + V3(0, 0.22, 0)
				roj:grupa(BRAMA * p, BRAMA.Rotation * R)
				roj:kostka(BRAMA * p, V3(1.5 * min(1, sw), 0.12, dl), if i % 2 == 0 then 1 else 2)
			end
		end
		-- 6a. DZWON ODSKAKUJE: pierścień pęka, wielka fala, okruchy spiżu
		if d > 0 and d < 0.8 then
			local x = d / 0.8
			roj:grupa(PK)
			for i = 1, 12 do -- kostki pierścienia rozlatują się i spadają
				local a, b = i / 12 * TAU, los(i, 4)
				local v = V3(cos(a) * (7 + 5 * b), sin(a) * 6 + 3, 3 + 6 * b)
				local q = PB + V3(1.6 * cos(a), 1.6 * sin(a), 0) + v * d - V3(0, 13 * d * d, 0)
				roj:kostka(BRAMA * V3(q.X, max(0.25, q.Y), q.Z), 0.52 * (1 - gladko(0.4, 1, x)), i % 3 + 1)
			end
		end
		stoi(DZ.Z + 4.6, PB.Z + 4, PCHA, 0.50, 2.4, 7.6, 0.8)
		lezy(DZ + V3(0, 0.45, 0), PCHA, 0.65, 5.9, 15, 0.85, { 3, 2 })
		trawa(PCHA + 0.01, 1.2, 34)
		Mix.wybuch(roj, 9, BRAMA * (DZ + V3(0, 3.5, 5.0)), d, { zas = 7, zyc = 0.95, bok = 0.55, spad = 16, odRazu = true, ton = OKRUCHY, ziarno = 7, kier = BRAMA.ZVector * 3 })
		-- kołysząc się, dzwoni dalej
		local cf = dzwonCF(t)
		local y = (d - 0.45) / 0.5
		if cf and y > 0 and y < 1 then rama(cf * CF(0, 0.4, 0), 5.9 + 3.4 * wyjscie(y, 2), 0.55 * min(1, y * 8) * (1 - gladko(0.4, 1, y)), { 2, 12 }) end
		puch(V3(7.1, 0.2, 10.0), 12, 1.9, Moje.SIAD - 0.02, 0.9, 70)
		local W = Moje.WRACA
		if t > W and t < W + 0.6 then Mix.wybuch(roj, 10, BRAMA * V3(9.6, 3.2, 8.4), t - W, { zas = 2.6, zyc = 0.5, bok = 0.34, spad = 5, ton = { 5, 1, 2 }, ziarno = 73 }) end
	else
		-- 6b. PIŁKA W ŁAPIE: mały pierścień dźwięku krąży wokół niej
		Mix.wybuch(roj, 12, PK, d, { zas = 5, zyc = 0.7, bok = 0.45, spad = 4, ton = ZLOTO, ziarno = 81, kier = BRAMA.ZVector * 3 })
		local s = sprezyscie(udzial(LAP + 0.02, LAP + 0.30, t)) * (1 - gladko(RZUT, RZUT + 0.20, t))
		if s > 0.03 then
			local p = M.pilka(t, kot)
			local y = (g * 1.1) % 1
			Mix.pierscien(roj, 14, CFrame.lookAlong(p, BRAMA:VectorToWorldSpace(ku)) * KAT(pi / 2, 0, 0), 1.35 + 0.75 * y, 0.32 * s * min(1, y * 6) * (1 - gladko(0.5, 1, y)), function(_, i) return ZLOTO[i % 3 + 1] end, { kat = 5 })
		end
		Mix.wybuch(roj, 10, if t > LAP then M.pilka(LAP, kot) else PK, t - LAP, { zas = 3.0, zyc = 0.6, bok = 0.30, spad = 4, ton = ZLOTO, ziarno = 83 })
		puch(V3(7.3, 0.2, 9.6), 9, 1.4, FINAL + 0.41, 0.7, 77)
		-- dzwon odlatuje
		for i = 0, 3 do puch(DZ + V3(4.6 * sin(i * TAU / 4 + 0.8), 0.3, 4.6 * cos(i * TAU / 4 + 0.8)), 7, 1.7, ZNIKA + 0.04, 1.1, 90 + i) end
	end
end
function M:_gwiazdki(t, ku) -- (gol) krążą nad głową po upadku
	local G = Moje.SIAD
	if not GOL or t < G or t > 14.4 then return end
	local gw, g = self.gw, Tempo.gra(t) - Tempo.gra(G)
	local p0 = self.sc.bramkarz.glowaCF * V3(0, 2.0 * Kot.SKALA + 0.5, 0)
	local rot = CFrame.lookAlong(ZERO, BRAMA:VectorToWorldSpace(-ku))
	local w, od = gladko(G + 0.05, G + 0.28, t), gladko(Czas.OTRZ + 0.05, Czas.OTRZ + 0.55, t)
	for i = 1, 4 do
		local a = 4.6 * g + i * TAU / 4
		local R = 1.75 + 2.6 * od
		gw:grupa(p0, rot * KAT(0, 0, 0.3 * sin(3 * a)))
		gw:kostka(p0 + BRAMA:VectorToWorldSpace(V3(R * cos(a), 0.12 * sin(2 * a) + 0.8 * od, R * sin(a))), 1.0 * w * (1 - od), i % 3 + 1)
	end
end

function M:_rysuj(t)
	if t < Moje.BELKA or t > 15.65 then return self:schowaj() end
	local ku = BRAMA:VectorToObjectSpace(L.gdzieKamera() - PK).Unit
	self:_dzwon(t)
	self:_belka(t)
	self:_lwy(t)
	self.roj:zacznij()
	self:_roj(t, ku)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_gwiazdki(t, ku)
	self.gw:skoncz()
	self.lampaZ.CFrame = CF(BRAMA * (DZ + V3(0, 4.5, 8)))
	self.lampa.Brightness = 0.45 * gladko(LAD, LAD + 0.3, t) * (1 - gladko(ZNIKA, ZNIKA + 0.5, t)) + 0.8 * min(1, dzwoni(t)) + 1.1 * blysk(t - PCHA, 4)
end
function M:ustaw(t)
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.25 * blysk(t - PUK, 6), 0.3 * blysk(t - LAD, 6), 0.55 * blysk(t - BONG, 6), 0.4 * blysk(t - KON, 6), (if GOL then 0.9 else 0.75) * blysk(t - PCHA, 6))
end
return M
