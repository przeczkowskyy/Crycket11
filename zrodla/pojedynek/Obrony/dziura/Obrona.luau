--!native
--!optimize 2
-- OBRONA „EVENT HORIZON”: kot-astronauta rysuje na murawie krąg, unosi go, przestrzeń zapada się i przed bramką otwiera się czarna dziura z pierścieniem.
-- Z dziury wypadają dwa księżyce i klaszczą na piłce: to są „łapy” obrony. Obrona: strzał wsysa spirala, dziura znika w punkcie, a piłka zawisa nad łapą jak planeta.
-- Gol: dziura się przeciąża, pierścień pęka, wybucha supernowa, a bramkarz ląduje na orbicie.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau.
-- Z czego to jest: rzeźby modele/skille/dziura.py (DaneDziury: kula, obręcz, pierścień, wir; DaneKsiezycow, DanePlanet), smugi, iskry i odłamki z jednego roju.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku), bo pierścień sięga za miejsce, od którego droga strzału się rozciąga.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDziury)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local DaneD, DaneK, DaneP = require(script.Parent.DaneDziury), require(script.Parent.DaneKsiezycow), require(script.Parent.DanePlanet)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, Z, ZERO, TAU = Vector3.yAxis, Vector3.zAxis, Vector3.zero, 2 * math.pi
local M = {}
M.__index = M
local GOL, KL, U1, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z dziurą
local RZUT, OTRZ = Czas.RZUT or 1e3, Czas.OTRZ or 1e3
local KRAG, WZLOT, OTWARCIE, KSIEZYCE, KROPKA, LAPA, LADUJE, ORB = Moje.KRAG, Moje.WZLOT, Moje.OTWARCIE, Moje.KSIEZYCE, Moje.KROPKA, Moje.LAPA, Moje.LADUJE, Moje.ORBITA
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local C0, RO, FI, WYS = Styl.SRODEK, Styl.ORBITA, Styl.KAT, Styl.WYS -- środek kuli, promień toru piłki, jej miejsce na pierścieniu i wysokość nad nim
local G0, G_SK = V3(0.7, 0.34, 4.5), 0.48 -- krąg na murawie: środek i wielkość pierścienia, gdy na niej leży
local KULA = 4.0 -- promień czarnej kuli
local RK = 0.95 -- promień księżyca
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end

---------------------------------------------------------------- ruch pierścienia i dziury
-- czas, środek (x, y, z), pochylenie ku kamerze, przechył, wielkość
local PIER = {
	{ WZLOT, G0.X, G0.Y, G0.Z, 0, 0, G_SK }, { 3.12, G0.X, G0.Y + 0.1, G0.Z, 0, 0, G_SK * 1.06 }, { 3.32, 0.5, 2.6, 4.0, -10, 6, 0.50 },
	{ OTWARCIE - 0.04, 0, C0.Y + 0.6, C0.Z, 8, 24, 0.58 }, { 3.84, C0.X, C0.Y + 0.2, C0.Z, 21, 15, 1.10 }, { 4.02, C0.X, C0.Y, C0.Z, 15, 16, 0.98 }, { 4.2, C0.X, C0.Y, C0.Z, 16, 16, 1 },
	{ KON, C0.X, C0.Y, C0.Z, 16, 16, 1 }, { KON + 0.09, C0.X, C0.Y - 0.3, C0.Z - 0.3, 12, 18, 0.97 }, { KON + 0.30, C0.X, C0.Y + 0.05, C0.Z, 17, 16, 1.01 }, { KON + 0.5, C0.X, C0.Y, C0.Z, 16, 16, 1 },
	{ PEK - 0.05, C0.X, C0.Y, C0.Z, 16, 16, 1 },
}
-- czas, wielkość czarnej kuli
local DZIURA = {
	{ OTWARCIE, 0 }, { OTWARCIE + 0.12, 1.18 }, { OTWARCIE + 0.24, 0.92 }, { OTWARCIE + 0.36, 1.03 }, { OTWARCIE + 0.5, 1 },
	{ KON, 1 }, { KON + 0.07, 0.90 }, { KON + 0.20, 1.05 }, { KON + 0.36, 1 }, { PEK - 0.05, 1 },
}
if GOL then -- przeciążenie: puchnie, pierścień się chwieje, na koniec wszystko na mgnienie zapada się do środka
	dodaj(PIER, { { 10.48, C0.X, C0.Y, C0.Z, 11, 20, 1.03 }, { 10.62, C0.X, C0.Y + 0.1, C0.Z, 23, 11, 1.05 }, { 10.76, C0.X, C0.Y + 0.1, C0.Z, 9, 23, 1.08 }, { PCHA - 0.02, C0.X, C0.Y, C0.Z, 18, 15, 0.90 }, { PCHA, C0.X, C0.Y, C0.Z, 18, 15, 0.90 } })
	dodaj(DZIURA, { { 10.48, 1.10 }, { 10.58, 1.05 }, { 10.74, 1.20 }, { 10.82, 1.18 }, { PCHA - 0.01, 0.42 }, { PCHA, 0 } })
else -- pierścień staje przodem do kamery jak wir w wannie i znika w środku razem ze wszystkim
	dodaj(PIER, { { PCHA, C0.X, C0.Y, C0.Z, 16, 16, 1 }, { PCHA + 0.20, C0.X, C0.Y + 1.0, C0.Z, 50, 9, 0.96 }, { PCHA + 0.40, C0.X, C0.Y + 1.6, C0.Z + 0.4, 62, 5, 0.90 }, { KROPKA, C0.X, C0.Y + 1.8, C0.Z + 0.8, 64, 2, 0.80 } })
	dodaj(DZIURA, { { PCHA, 1 }, { PCHA + 0.08, 1.13 }, { PCHA + 0.30, 0.74 }, { PCHA + 0.45, 0.40 }, { KROPKA - 0.04, 0.12 }, { KROPKA, 0 } })
end
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach
local function pchniecie(t) -- 0–1: piłka wyrywa się z orbity, zaraz potem wraca
	if t <= KON or t >= PEK then return 0 end
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.34, t))) end
	return w
end
local function rama(t) -- układ pierścienia (w układzie bramki, bez kręcenia) i jego wielkość
	local p, g = pchniecie(t), Tempo.gra(t)
	local luz = gladko(4.2, 4.6, t) * (1 - gladko(PEK - 0.3, PEK, t))
	return CF(klucze(PIER, t, 2), klucze(PIER, t, 3) + 0.10 * luz * sin(1.7 * g), klucze(PIER, t, 4))
		* KAT(0, 0, rad(klucze(PIER, t, 6) + 1.2 * luz * sin(1.3 * g) - 2.5 * p)) * KAT(rad(klucze(PIER, t, 5) + 0.9 * luz * sin(1.9 * g + 1) + 3 * p), 0, 0), klucze(PIER, t, 7)
end
local function srodek(t) return V3(klucze(PIER, t, 2), klucze(PIER, t, 3), klucze(PIER, t, 4)) end
local function obrot(t, w) -- o ile obróciło się pasmo; w: radiany na sekundę gry. Dodatnie: przód jedzie w prawo
	local a = w * Tempo.gra(t) + 1.4 * w * gladko(WZLOT, OTWARCIE + 0.3, t) + 0.30 * w * wyjscie(udzial(KON, KON + 0.6, t), 2)
	for _, s in PCHNIECIA do a += 0.32 * w * gladko(s, s + 0.5, t) end -- po każdym zrywie piłki pierścień dokręca
	if GOL then return a + 2.2 * w * udzial(PEK - 0.1, PCHA, t) ^ 2 end
	return a + 4.2 * udzial(PCHA, KROPKA, t) ^ 1.5
end
local function naPier(r, fi, R, h) return r * V3(R * sin(fi), h or 0, R * cos(fi)) end

---------------------------------------------------------------- księżyce: obiegają dziurę w przeciwne strony i zderzają się na piłce
local STYK = 2 * math.asin((RP + RK + 0.14) / 2 / RO) -- kąt między piłką a księżycem
local function ksiezyc(t, i) -- i = 1 lewy na ekranie, 2 prawy → miejsce w układzie bramki, obrót, wielkość
	local st = if i == 1 then -1 else 1
	local x = udzial(KSIEZYCE, KON, t)
	local od = rad(300) * (1 - x ^ 1.7)
	local e = t - KON
	local R, sk = mix(1.5, RO, wyjscie(udzial(KSIEZYCE, KSIEZYCE + 0.42, t), 2)), sprezyscie(udzial(KSIEZYCE, KSIEZYCE + 0.30, t))
	if e > 0 then od = rad(7) * exp(-9 * e) * abs(sin(17 * e)) + rad(3.2) * pchniecie(t) end
	local r = rama(if e > 0 then KON else t) -- na piłce trzyma się miejsca, nawet gdy pierścień się kołysze
	local drz = if e > 0 and t < PCHA then 0.035 + 0.05 * pchniecie(t) + (if GOL then 0.12 * gladko(PEK - 0.05, PCHA, t) else 0) else 0
	if not GOL and t > PCHA then -- wciągnięte do środka
		local z = udzial(PCHA + 0.03 * i, PCHA + 0.36 + 0.05 * i, t)
		r = rama(t)
		od, R, sk = st * rad(250) * z * z, RO * (1 - z ^ 1.6), 1 - gladko(0.45, 1, z)
	end
	local p = naPier(r, FI + st * (STYK + od), R, WYS * gladko(1.5, RO, R))
	if t > PCHA and not GOL then p = naPier(r, FI + st * STYK + od * st, R, WYS * R / RO) end
	return p + V3(0, drz * sin(t * 47 + 2 * i), drz * sin(t * 39 + i)), r.Rotation * KAT(0.25, st * 0.5 + st * 0.35 * Tempo.gra(t) * (if e > 0 then 0 else 1), -0.2 * st), sk
end

---------------------------------------------------------------- co widzi strzał: księżyce po bokach piłki, a za nimi czarna kula
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	local w = {}
	for i = 1, 2 do
		local p = BRAMA * (ksiezyc(min(max(t, KON), PCHA), i))
		local ku = (PK - p).Unit
		local g = BRAMA.ZVector
		g = (g - ku * g:Dot(ku)).Unit
		w[i] = CFrame.fromMatrix(p + ku * 0.62, g:Cross(ku), g)
	end
	return w
end
function M.nadgarstki(t) -- księżyce: coś można na nie nawinąć; oś wzdłuż pierścienia
	local w = {}
	for i, l in M.lapy(t) do w[i] = { cf = CFrame.fromMatrix(l.Position - l.ZVector * 0.62, l.XVector, -l.ZVector), bok = 0.82, dl = 1.35 } end
	return w
end
M.BRYLA = V3(8.2, 8.2, 7.4) -- czarna kula
function M.tulow(t) return BRAMA * CF(srodek(max(t, 4.2))) end

---------------------------------------------------------------- piłka po obronie: spirala wokół dziury, potem łapa bramkarza i wyrzut do strzelca
-- czas, kąt na orbicie w stopniach, promień
local SPIRALA = if GOL then {} else { { PCHA, 0, RO }, { PCHA + 0.14, 46, 5.9 }, { PCHA + 0.28, 165, 4.8 }, { PCHA + 0.42, 330, 3.3 }, { PCHA + 0.54, 520, 1.9 }, { KROPKA + 0.02, 640, 1.2 } }
local rece -- gdzie bramkarz ma piłkę: przejęcie i wyrzut
local function chwyty(kto)
	rece = rece or { kto:pilka(LAPA), kto:pilka(RZUT) }
	return rece
end
local function naSpirali(t) return BRAMA * naPier((rama(t)), FI + rad(klucze(SPIRALA, t, 2)), klucze(SPIRALA, t, 3), WYS * klucze(SPIRALA, t, 3) / RO) end
local PUSZCZA = KROPKA - 0.06
function M.pilka(t, kto)
	local rk = chwyty(kto)
	if t < PUSZCZA then return naSpirali(t) end
	if t <= RZUT then
		local cel = if t < LAPA then rk[1] else kto:pilka(t)
		if t >= LAPA then return cel end
		local v = (naSpirali(PUSZCZA) - naSpirali(PUSZCZA - 0.01)) / 0.01 -- rozpęd ze spirali wygasa, zanim piłka usiądzie nad łapą
		local e = t - PUSZCZA
		local x = gladko(PUSZCZA - 0.10, LAPA, t)
		local x0 = gladko(PUSZCZA - 0.10, LAPA, PUSZCZA)
		x = (x - x0) / (1 - x0)
		return (naSpirali(PUSZCZA) + v * (0.09 * (1 - exp(-e / 0.09)))):Lerp(cel, x)
	end
	local x = udzial(RZUT, WRACA, t)
	return rk[2]:Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { KL, 0.05 }, { OTWARCIE, 0.16 }, { KON, 0.18 } }
dodaj(M.WSTRZASY, if GOL then { { 10.50, 0.05 }, { 10.66, 0.08 }, { PCHA, 0.42 }, { LADUJE, 0.10 } } else { { PCHA, 0.20 }, { KROPKA, 0.16 }, { LAPA, 0.04 } })

---------------------------------------------------------------- budowa
local TONY = { RGB(255, 255, 255), RGB(176, 244, 255), RGB(70, 208, 255), RGB(255, 170, 244), RGB(232, 88, 248), RGB(146, 66, 240), RGB(52, 32, 122), RGB(204, 194, 230), RGB(126, 114, 168) } -- 1–3 biel i cyjan, 4–6 róż i fiolet, 7 noc, 8–9 skała
local SWIATLO, GWIEZDNE, SKALY = { 1, 2, 3, 4, 5 }, { 1, 5, 2, 4, 3, 6, 1, 5 }, { 8, 9, 8, 6, 9 }
local PLANETY = { { "Planeta1", V3(-8.0, 10.6, -1.4), 0.02 }, { "Planeta2", V3(7.6, 13.2, -1.0), 0.10 }, { "Planeta3", V3(2.6, 13.8, -2.0), 0.17 } }
-- asteroidy: kąt i promień na orbicie, wysokość nad pierścieniem, wielkość, prędkość
local ASTRO = { { 0.6, 9.3, 1.5, 1.15, 0.30 }, { 1.9, 8.9, -1.6, 0.85, 0.24 }, { 3.0, 9.6, 1.9, 1.3, 0.28 }, { 4.3, 9.1, -0.9, 1.0, 0.33 }, { 5.4, 9.8, 2.4, 0.8, 0.26 }, { 5.0, 8.7, -2.3, 1.1, 0.30 } }
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	if not GOL then chwyty(sc.bramkarz) end
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Dziura" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.pasy = {}
	for i = 1, 4 do for j = 1, 4 do table.insert(s.pasy, { x = bryla(DaneD, ("Pas%d_%d"):format(i, j)), nr = i, luk = j }) end end
	s.kula, s.obrecz, s.blask, s.ramiona, s.wir = bryla(DaneD, "Kula"), bryla(DaneD, "Obrecz"), bryla(DaneD, "Blask"), bryla(DaneD, "Ramiona"), bryla(DaneD, "Wir")
	s.ks = { bryla(DaneK, "Ksiezyc1"), bryla(DaneK, "Ksiezyc2") }
	s.planety, s.astro = {}, {}
	for i, p in PLANETY do s.planety[i] = bryla(DaneP, p[1]) end
	for i = 1, #ASTRO do s.astro[i] = bryla(DaneK, "Asteroida" .. (i % 2 + 1)) end
	if GOL then s.kula2, s.obrecz2 = bryla(DaneD, "Kula"), bryla(DaneD, "Obrecz") end -- mała dziurka, którą okrąża bramkarz
	s.roj = Mix.roj(dom, if GOL then 84 else 76, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 9, { TONY[1], TONY[2], TONY[4] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(190, 150, 255), false, 0, 18, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek (cf w układzie bramki); skala 0 ją chowa
	local jest = skala > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	skala = math.round(skala * 400) / 400
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
local function jasnosc(k, x) -- świecąca bryła: 0 przygaszona, 1 pełna barwa
	x = math.round(math.clamp(x, 0, 1) * 40) / 40
	if k.jas ~= x then
		k.jas = x
		k.m.Color = RGB(150, 140, 176):Lerp(Color3.new(1, 1, 1), x)
	end
end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
local function wsysa(t, p, x) -- punkt p porwany spiralą do środka dziury, x = 0–1
	local r = rama(t)
	return r.Position + CFrame.fromAxisAngle(r.YVector, 3.6 * x * x) * ((p - r.Position) * (1 - x ^ 1.5))
end
local GR = 14
local function skoki(y, vy, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * GR * (y - r)))) / GR
		if cz <= l then break end
		cz -= l
		vy, y = (GR * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - GR / 2 * cz * cz)
end
function M:_bryly(f)
	for _, p in self.pasy do f(p.x) end
	for _, k in { self.kula, self.obrecz, self.blask, self.ramiona, self.wir, self.ks[1], self.ks[2] } do f(k) end
	for _, g in { self.planety, self.astro } do for _, k in g do f(k) end end
	if GOL then f(self.kula2) f(self.obrecz2) end
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	self:_bryly(function(k) poloz(k, 0) end)
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- jedna chwila
local PREDKOSC = { 2.5, 2.1, 1.75, 1.45 } -- pasma: im bliżej dziury, tym szybciej
function M:_pierscien(t)
	local r, sk = rama(min(t, PCHA + 9))
	local d = t - PCHA
	local rozb = blysk(t - KON, 3)
	for nr, p in self.pasy do
		local w, a, s, cf = PREDKOSC[p.nr], nil, sk, r
		if t < WZLOT or t > (if GOL then PCHA + 1.9 else KROPKA) then
			s = 0
		elseif GOL and d > 0 then -- PĘKA: każdy łuk leci w swoją stronę, koziołkuje i maleje
			a = obrot(PCHA, w)
			local kat = a + (p.luk - 0.5) * TAU / 4
			local v, b, c = r:VectorToWorldSpace(V3(sin(kat), 0, cos(kat))), los(nr, 3), los(nr, 5)
			local h = (1 - exp(-1.7 * d)) / 1.7
			local q = v * ((9 + 9 * b) * h) + V3(0, (5 * c - 0.5) * h, 0)
			local kulka = r * (V3(sin(kat), 0, cos(kat)) * ((5.2 + 0.9 * p.nr) * sk)) -- środek łuku: wokół niego się obraca
			cf = CF(kulka + q) * KAT((b - 0.5) * 4.6 * d, (c - 0.5) * 3 * d, (0.5 - b) * 3.4 * d) * CF(-kulka) * r
			s = sk * (1 - gladko(0.35 + 0.5 * c, 1.0 + 0.85 * c, d))
			cf = cf * KAT(0, a, 0)
		else
			a = obrot(t, w)
			if not GOL and d > 0 then s = sk * (1 - gladko(0.05 + 0.06 * p.nr, 0.34 + 0.065 * p.nr, d)) end -- znika od środka
			if t < OTWARCIE then s *= gladko(WZLOT + 0.02 * p.nr - 0.02, WZLOT + 0.02 * p.nr + 0.05, t) end
			cf = r * KAT(0, a, 0)
		end
		poloz(p.x, s, cf)
		if p.x.wl then jasnosc(p.x, 0.80 + 0.12 * sin(3 * Tempo.gra(t) + 1.6 * p.luk + p.nr) + 0.5 * rozb + 0.4 * pchniecie(t) + (if GOL then gladko(PEK, PCHA, t) else blysk(d, 4))) end
	end
end
function M:_kula(t, ku) -- ku: kierunek do kamery w układzie bramki
	local w = klucze(DZIURA, t, 2)
	if t <= OTWARCIE or t >= (if GOL then PCHA else KROPKA) then w = 0 end
	local g, p = Tempo.gra(t), pchniecie(t)
	w *= 1 + 0.018 * sin(3.1 * g) * gladko(4.2, 4.6, t) - 0.07 * p
	if GOL then w *= 1 + 0.03 * gladko(PEK, PCHA - 0.1, t) * sin(t * 71) end
	local c = CFrame.lookAlong(srodek(t), -ku) -- przodem (+Z) do kamery
	poloz(self.kula, w, c)
	poloz(self.ramiona, w, c * KAT(0, 0, -1.5 * g - (if GOL then 9 * udzial(PEK, PCHA, t) ^ 2 else 6 * udzial(PCHA, KROPKA, t))))
	poloz(self.obrecz, w * (1 + 0.03 * blysk(t - KON, 5)), c)
	poloz(self.blask, w, c * CF(0, 0, 0.85 * w) * KAT(0, 0, 2.3 * g + 0.12 * sin(g)))
	if self.obrecz.wl then
		jasnosc(self.obrecz, 0.70 + 0.14 * sin(2.4 * g) + 0.5 * blysk(t - KON, 4) + 0.4 * p + (if GOL then gladko(PEK, PCHA, t) else blysk(t - PCHA, 3)))
		self.blask.m.Color = Color3.new(1, 1, 1)
	end
	-- wir na murawie pod dziurą
	local x = wyjscie(udzial(WZLOT, OTWARCIE + 0.3, t), 2) * (1 - (if GOL then gladko(PCHA + 0.2, PCHA + 1.3, t) else gladko(PCHA + 0.15, KROPKA + 0.1, t)))
	poloz(self.wir, x * (0.92 + 0.03 * sin(2 * g)), CF(0.2, 0.09 - 0.5 * x * 0.95, 4.2) * KAT(0, 0.55 * g + 3 * (1 - x), 0))
	if self.wir.wl then jasnosc(self.wir, 0.35 + 0.4 * blysk(t - KON, 3) + 0.3 * p) end
end

function M:_glowa() -- (gol) co krąży nad głową siedzącego bramkarza
	return self.sc.bramkarz.glowaCF * V3(0, 1.62 * Kot.SKALA + 0.95, 0)
end
function M:_ksiezyce(t)
	for i, k in self.ks do
		local jest = t > KSIEZYCE and (GOL or t < PCHA + 0.5)
		if not jest then
			poloz(k, 0)
		else
			local d = t - PCHA
			if GOL and d > 0 then
				local p0, ob = ksiezyc(PCHA, i)
				if i == 1 then -- lewy leci w bok, odbija się od murawy i zapada
					local h = (1 - exp(-1.4 * d)) / 1.4
					local y = skoki(p0.Y, 3.5, RK, d, 0.45)
					local kr = -7 * h
					poloz(k, 1 - gladko(12.2, 12.9, t), CF(p0.X - 15 * h, y, p0.Z + 1.0 * h) * KAT(0, 0, -kr) * ob)
				else -- prawy wylatuje nad kadr i wraca jako mały księżyc nad głową bramkarza
					local cel = BRAMA:PointToObjectSpace(self:_glowa())
					local g = Tempo.gra(t) - Tempo.gra(LADUJE)
					local a = 4.6 * g
					cel += V3(1.75 * cos(a), 0.12 * sin(2 * a), 1.75 * sin(a))
					local x = udzial(PCHA, LADUJE + 0.18, t)
					local p = p0:Lerp(cel, x) + V3(0, 4 * 9.5 * x * (1 - x), 0)
					local spad = gladko(OTRZ + 0.1, OTRZ + 0.75, t) -- otrząsa się: księżyc odlatuje i znika
					poloz(k, mix(1, 0.46, gladko(0.2, 0.95, x)) * (1 - gladko(0.4, 1, spad)), CF(p + V3(2.6 * spad, 2.2 * spad - 3.5 * spad * spad, 1.2 * spad)) * KAT(0, 3 * d, 0.3) * ob)
				end
			else
				local p, ob, sk = ksiezyc(t, i)
				poloz(k, sk, CF(p) * ob)
			end
		end
	end
end
function M:_niebo(t) -- planety i asteroidy
	local g, d = Tempo.gra(t), t - PCHA
	for i, k in self.planety do
		local w = PLANETY[i]
		local od = OTWARCIE + 0.26 + w[3]
		local s = sprezyscie(udzial(od, od + 0.4, t))
		local p = C0:Lerp(w[2], wyjscie(udzial(od, od + 0.45, t), 3)) + V3(0.35 * sin(0.7 * g + 2 * i), 0.45 * sin(0.9 * g + i), 0)
		if d > 0 then
			if GOL then
				local kier = (w[2] - C0).Unit
				p += kier * (17 * (1 - exp(-1.6 * d))) * (0.7 + 0.2 * i) / 1.6
				s *= 1 - gladko(0.55, 1.25, d)
			else
				local x = udzial(0.04 * i, 0.34 + 0.05 * i, d)
				p = wsysa(t, p, x)
				s *= 1 - gladko(0.4, 1, x)
			end
		end
		poloz(k, s, CF(p) * KAT(0.3, 0.5 * g + i, 0.25))
	end
	for i, k in self.astro do
		local w = ASTRO[i]
		local od = OTWARCIE + 0.10 + 0.09 * i
		local r = rama(max(t, od))
		local kat = w[1] + w[5] * g
		local cel = r.Position + r:VectorToWorldSpace(V3(w[2] * sin(kat), 0, 0.72 * w[2] * cos(kat))) + V3(0, w[3] + 0.25 * sin(1.3 * g + i), 0)
		if cel.Y < 0.9 then cel = V3(cel.X, 0.9, cel.Z) end
		local x = gladko(od, od + 0.7, t)
		local p = V3(cel.X * 0.8, mix(-0.5, cel.Y, x), cel.Z):Lerp(cel, x)
		local s = w[4] * min(1, 3 * x)
		if d > 0 then
			if GOL then
				local kier = (p - C0 + V3(0, 1.5, 0)).Unit
				p += kier * (15 * (1 - exp(-1.5 * d)) / 1.5)
				s *= 1 - gladko(0.4, 1.1 + 0.1 * i, d)
			else
				local z = udzial(0.02 * i, 0.32 + 0.03 * i, d)
				p = wsysa(t, p, z)
				s *= 1 - gladko(0.45, 1, z)
			end
		end
		poloz(k, s, CF(p) * KAT(0.5 * g + i, 0.4 * g, 0.3 * i))
	end
end

local SMUGI, DARN = 13, 9 -- smugi światła wpadające do dziury, kostki murawy
local PEKNIECIA = { -- (gol) łamane linie na przodzie kuli
	{ { 0, 0.1 }, { -0.9, 0.9 }, { -0.8, 1.9 }, { -1.8, 2.5 }, { -1.9, 3.3 } }, { { 0, 0.1 }, { 1.1, 0.5 }, { 1.7, 1.5 }, { 2.8, 1.7 }, { 3.3, 2.1 } },
	{ { 0, 0.1 }, { 0.3, -1.0 }, { 1.3, -1.6 }, { 1.4, -2.6 } }, { { 0, 0.1 }, { -1.2, -0.4 }, { -2.0, -1.2 }, { -3.2, -1.0 } },
}
function M:_roj(t, ku)
	local roj, g, d = self.roj, Tempo.gra(t), t - PCHA
	local C = srodek(t)
	local function krag(p, kier, od, dl, R0, R1, n, bok, ton, kat) -- fala: pierścień z kostek przodem do kier
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, if kier == Y then CF(BRAMA * p) * BRAMA.Rotation else CFrame.lookAlong(BRAMA * p, BRAMA:VectorToWorldSpace(kier)) * KAT(pi / 2, 0, 0), mix(R0, R1, wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.4, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = kat or 3 })
		end
	end
	-- 1. KRĄG NA MURAWIE: rysuje go prawa łapa
	if t > KL and t < WZLOT + 0.16 then
		local ile = udzial(KL, KRAG, t)
		local znika = gladko(WZLOT + 0.02, WZLOT + 0.15, t)
		local r, sk = rama(max(t, WZLOT))
		roj:grupa(BRAMA * G0)
		for i = 1, 30 do
			local a = 2.6 + (i / 30) * TAU
			local x = gladko(i / 30 - 0.02, i / 30 + 0.05, ile)
			roj:grupa(BRAMA * G0, BRAMA.Rotation * r.Rotation * KAT(0, a, 0))
			roj:kostka(BRAMA * naPier(r, a, RO * sk), 0.62 * x * (1 - znika) * (1 + 0.8 * x * (1 - x)), if i % 3 == 0 then 1 elseif i > 14 then 5 else 3)
		end
	end
	krag(G0 * V3(1, 0, 1) + V3(0, 0.25, 0), Y, KL, 0.5, 0.6, 3.6, 14, 0.42, { 3, 2, 5 })
	krag(G0 * V3(1, 0, 1) + V3(0, 0.25, 0), Y, WZLOT, 0.55, 2.8, 7.5, 18, 0.62, { 3, 1, 5, 6 })
	-- odrzutowy plecak: dwa krótkie płomienie w skoku
	local odrz = gladko(3.20, 3.28, t) * (1 - gladko(3.48, 3.60, t)) + gladko(14.64, 14.72, t) * (1 - gladko(14.98, 15.12, t))
	local pl = self.sc.bramkarz.plecakCF
	if odrz > 0.05 and pl then
		for i, x in { -0.62, 0.62 } do Mix.plomien(roj, 7, pl * (V3(x, -0.12, 0.78) * Kot.SKALA), -Y + pl.ZVector * 0.3, 1.9 * odrz, 0.75 * odrz, t, 3 + i, { 1, 2, 3, 6 }) end
	end
	-- 2. ZAPAŚĆ: światło pędzi do jednego punktu, potem przestrzeń pęka
	local z = udzial(OTWARCIE - 0.30, OTWARCIE, t)
	if z > 0 and z < 1 then
		for i = 1, 24 do
			local q = Mix.kula(i, 24)
			local x = min(0.97, z * (1 + 0.35 * los(i, 2)))
			local p = C + CFrame.Angles(0, 0, 1.6 * x) * q * ((6 + 4 * los(i, 1)) * (1 - x ^ 1.8))
			local w = 0.42 * gladko(0, 0.25, z) * (1 - 0.5 * x)
			roj:grupa(BRAMA * p, BRAMA.Rotation * CFrame.lookAlong(ZERO, (C - p).Unit))
			roj:kostka(BRAMA * p, V3(w, w, w * (1 + 3 * x)), SWIATLO[i % 5 + 1])
		end
	end
	krag(C, ku, OTWARCIE, 0.55, 3.5, 11.5, 26, 1.0, { 1, 5, 2, 6 })
	Mix.wybuch(roj, 18, BRAMA * C, t - OTWARCIE, { zas = 8.5, zyc = 0.8, bok = 0.6, spad = 2, ton = GWIEZDNE, ziarno = 4 })
	-- 3. PRZYCIĄGANIE: smugi światła i kostki murawy wpadają do dziury (w siłowaniu dalej, spokojniej)
	local sila = gladko(OTWARCIE + 0.25, OTWARCIE + 0.6, t) * (1 - (if GOL then gladko(PCHA - 0.10, PCHA - 0.01, t) else gladko(PCHA + 0.02, PCHA + 0.10, t)))
	if sila > 0.03 then
		local r, sk = rama(t)
		for i = 1, SMUGI do -- z każdej strony, w płaszczyźnie widocznej z kamery
			local a, b = los(i, 11), los(i, 12)
			local x = (g * (0.55 + 0.35 * a) + b) % 1
			local kat = i * 2.39996 + 1.5 * x * x
			local R = mix(11.5, KULA + 0.6, x ^ 1.4)
			local bok = CFrame.lookAlong(ZERO, -ku)
			local p = C + bok * V3(R * cos(kat), 0.86 * R * sin(kat), -1.5 + 2.5 * a)
			if p.Y > 0.35 then
				local w = (0.17 + 0.15 * b) * sila * gladko(0, 0.15, x) * (1 - gladko(0.86, 1, x))
				roj:grupa(BRAMA * p, BRAMA.Rotation * CFrame.lookAlong(ZERO, (C - p).Unit))
				if w > 0.03 then roj:kostka(BRAMA * p, V3(w, w, w * (2.5 + 5 * x)), SWIATLO[i % 5 + 1]) end
			end
		end
		roj:grupa(PK)
		for i = 1, DARN do -- murawa kruszy się i unosi
			local a, b, c = los(i, 21), los(i, 22), los(i, 23)
			local x = (g * (0.32 + 0.2 * a) + b) % 1
			local kat = TAU * i / DARN + 2.2 * x
			local R = mix(7.5 + 2.5 * c, 4.0, x)
			local p = V3(C.X + R * sin(kat), 0.1 + 5.2 * x ^ 1.6, C.Z + 1.5 + 0.8 * R * cos(kat))
			roj:kostka(BRAMA * p, (0.36 + 0.34 * b) * sila * gladko(0, 0.10, x) * (1 - gladko(0.70, 1, x)), if i % 4 == 0 then 5 else 8 + i % 2)
		end
	end
	-- 4. KSIĘŻYCE KLASZCZĄ
	local dk = t - KON
	local kuP = (L.gdzieKamera() - PK).Unit
	if dk > 0 and dk < 0.5 then
		Mix.pierscien(roj, 20, CFrame.lookAlong(PK + kuP * 1.0, kuP) * KAT(pi / 2, 0, 0), 1.5 + 5.2 * wyjscie(dk / 0.5, 3), 0.62 * (1 - gladko(0.35, 1, dk / 0.5)), function(_, i) return ({ 1, 3, 5 })[i % 3 + 1] end, { kat = 4 })
	end
	Mix.wybuch(roj, 16, PK, dk, { zas = 4.6, zyc = 0.75, bok = 0.44, spad = 2, kier = BRAMA.ZVector * 1.6, ton = GWIEZDNE, ziarno = 21 })
	for i, s in PCHNIECIA do -- zryw piłki: iskry spod księżyców
		Mix.wybuch(roj, 10, PK, t - s, { zas = 3.4, zyc = 1.1, bok = 0.36, spad = 1, ton = GWIEZDNE, ziarno = 30 + i })
	end
	if GOL then
		-- 5a. PRZECIĄŻENIE: po czarnej kuli od środka biegną jasne pęknięcia
		local p = gladko(PEK - 0.05, PCHA - 0.15, t)
		if p > 0 and d < 0 then
			local w = klucze(DZIURA, t, 2)
			local c = CFrame.lookAlong(C, -ku)
			local function naKuli(q) -- punkt na przodzie kuli, tuż nad ramionami wiru
				local rr = min(0.97, sqrt(q[1] ^ 2 + q[2] ^ 2) / KULA)
				return c * (V3(q[1], q[2], KULA * 0.90 * sqrt(1 - rr * rr) + 0.32) * w)
			end
			for i, linia in PEKNIECIA do
				for j = 1, #linia - 1 do
					local v = gladko(0.13 * j + 0.04 * i - 0.12, 0.13 * j + 0.04 * i + 0.14, p)
					if v > 0.02 then
						local a, b = naKuli(linia[j]), naKuli(linia[j + 1])
						local gr = (0.62 - 0.08 * j) * v * w
						roj:grupa(BRAMA * ((a + b) / 2), BRAMA.Rotation * CFrame.lookAlong(ZERO, (b - a).Unit, ku))
						roj:kostka(BRAMA * ((a + b) / 2), V3(gr, gr * 0.6, (b - a).Magnitude * v), if j < 3 then 1 elseif i % 2 == 0 then 4 else 2)
					end
				end
			end
		end
		-- 5b. SUPERNOWA
		Mix.wybuch(roj, 38, BRAMA * C, d, { zas = 13, zyc = 1.45, bok = 1.05, spad = 1.5, odRazu = true, ton = GWIEZDNE, ziarno = 7, skad = function(i) return Mix.kula(i, 38) * (1.8 + 1.4 * los(i, 9)) end })
		krag(C, ku, PCHA, 0.62, 3.5, 15, 20, 1.3, { 1, 2, 5 }, 2.6)
		krag(V3(C.X, 0.3, C.Z + 1), Y, PCHA + 0.04, 0.7, 3, 11, 12, 0.95, { 5, 6, 3 })
		-- 5c. mała dziurka na orbicie bramkarza pęka jak bańka; lądowanie na pupie
		local co = U.STOI * V3(ORB.x, ORB.y, ORB.z)
		Mix.wybuch(roj, 10, co, t - LADUJE + 0.18, { zas = 2.4, zyc = 0.6, bok = 0.34, spad = 1, ton = { 5, 1, 6 }, ziarno = 41 })
		Mix.wybuch(roj, 10, self.sc.bramkarz.plecakCF * V3(0, -1.2, 0), t - LADUJE, { zas = 2.6, zyc = 0.7, bok = 0.40, kier = V3(0, 0.8, 0), ton = SKALY, ziarno = 43 })
	else
		-- 6a. DZIURA POŁYKA STRZAŁ: światło kręci się w coraz ciaśniejszej spirali
		if d > 0 and t < KROPKA then
			local r = rama(t)
			for i = 1, 36 do
				local a, b = los(i, 51), los(i, 52)
				local x = udzial(0.16 * a, 0.36 + 0.26 * b, d)
				if x > 0 and x < 1 then
					local R = mix(4.5 + 5.5 * b, 0.3, x ^ 1.3)
					local kat = i * 2.39996 + 5.2 * x * x
					local p = naPier(r, kat, R) + V3(0, 0.6 * (a - 0.5), 0)
					local w = (0.34 + 0.40 * a) * gladko(0, 0.15, x) * (1 - 0.65 * x)
					roj:grupa(BRAMA * p, BRAMA.Rotation * r.Rotation * KAT(0, kat, 0))
					roj:kostka(BRAMA * p, V3(w * (1.4 + 2.2 * x), w, w), GWIEZDNE[i % 8 + 1])
				end
			end
		end
		krag(C, ku, PCHA, 0.34, 10, 4.4, 20, 0.6, { 1, 5, 3 }) -- fala wraca do środka
		-- 6b. PUNKT: jedno „plim”
		krag(srodek(KROPKA), ku, KROPKA, 0.42, 0.5, 4.2, 14, 0.50, { 1, 3, 5 }, 2.6)
		Mix.wybuch(roj, 12, BRAMA * srodek(KROPKA), t - KROPKA, { zas = 3.2, zyc = 0.7, bok = 0.36, spad = 2, ton = GWIEZDNE, ziarno = 61 })
		-- 6c. PIŁKA JAK PLANETA: dostaje własny mały pierścień
		local s = sprezyscie(udzial(LAPA - 0.10, LAPA + 0.28, t)) * (1 - gladko(RZUT, RZUT + 0.22, t))
		if s > 0.03 then
			local p = M.pilka(t, self.sc.bramkarz)
			local ob = BRAMA.Rotation * KAT(0, 0, rad(14)) * KAT(rad(24), 0, 0)
			Mix.pierscien(roj, 22, CF(p) * ob, 1.62 * s, 0.36 * s, function(_, i) return ({ 1, 3, 2, 5 })[(i // 2) % 4 + 1] end, { faza = 2.6 * g })
			Mix.pierscien(roj, 14, CF(p) * ob, 2.05 * s, 0.22 * s, function(_, i) return if i % 2 == 0 then 6 else 5 end, { faza = 1.7 * g })
		end
	end
end
function M:_gwiazdki(t, ku)
	local gw, g, d = self.gw, Tempo.gra(t), t - PCHA
	local rot = CFrame.lookAlong(ZERO, BRAMA:VectorToWorldSpace(-ku))
	local function poloz_(p, w, ton, kr)
		gw:grupa(p, rot * KAT(0, 0, kr))
		gw:kostka(p, w, ton)
	end
	local jest = gladko(OTWARCIE + 0.3, OTWARCIE + 0.7, t) * (1 - gladko(PCHA - 0.1, PCHA, t))
	if jest > 0.03 then
		for i = 1, 6 do -- mrugają daleko za dziurą
			local x = (0.45 * g + i / 6) % 1
			local q = V3(({ -8.6, -5.2, 0.4, 5.8, 8.8, -8.9 })[i], ({ 7.6, 13.6, 13.4, 11.6, 10.2, 3.4 })[i], ({ -1, -2, -3, -2, 0, 1 })[i])
			poloz_(BRAMA * q, 0.95 * jest * sin(pi * x) ^ 2, i % 3 + 1, 0.2 * i)
		end
	end
	if not GOL then -- błysk punktu
		local x = udzial(KROPKA - 0.06, KROPKA + 0.34, t)
		if x > 0 and x < 1 then poloz_(BRAMA * srodek(KROPKA), 2.6 * sin(pi * x ^ 0.6), 1, 1.2 * x) end
	elseif t > LADUJE and t < OTRZ + 0.6 then -- gwiazdki nad głową
		local p0 = self:_glowa()
		local a0 = 4.6 * (g - Tempo.gra(LADUJE))
		local w, od = gladko(LADUJE + 0.05, LADUJE + 0.3, t), gladko(OTRZ + 0.05, OTRZ + 0.55, t)
		for i = 1, 3 do
			local a = a0 + i * TAU / 4
			local R = 1.75 + 2.6 * od
			poloz_(p0 + BRAMA:VectorToWorldSpace(V3(R * cos(a), 0.12 * sin(2 * a) + 0.8 * od, R * sin(a))), 1.15 * w * (1 - od), i, 0.3 * sin(3 * a))
		end
	end
end
function M:_dziurka(t, ku) -- (gol) wokół niej krąży bramkarz
	if not GOL then return end
	local w = 0.20 * gladko(PCHA + 0.10, PCHA + 0.35, t) * (1 - gladko(LADUJE - 0.24, LADUJE - 0.17, t)) * (1 + 0.10 * sin(t * 19))
	local c = CFrame.lookAlong(BRAMA:PointToObjectSpace(U.STOI * V3(ORB.x, ORB.y, ORB.z)), -ku)
	poloz(self.kula2, w, c)
	poloz(self.obrecz2, w * 1.05, c)
end

function M:_rysuj(t)
	local ku = BRAMA:VectorToObjectSpace(L.gdzieKamera() - BRAMA * srodek(t)).Unit
	self:_pierscien(t)
	self:_kula(t, ku)
	self:_ksiezyce(t)
	self:_niebo(t)
	self:_dziurka(t, ku)
	self.roj:zacznij()
	self:_roj(t, ku)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_gwiazdki(t, ku)
	self.gw:skoncz()
	local jest = gladko(OTWARCIE, OTWARCIE + 0.3, t) * (1 - (if GOL then gladko(PCHA + 0.2, PCHA + 1.2, t) else gladko(PCHA + 0.2, KROPKA, t)))
	self.lampaZ.CFrame = CF(BRAMA * (if t < OTWARCIE then G0 + V3(0, 1.4, 0) else V3(0, 4.6, 9.6)))
	self.lampa.Brightness = 0.9 * jest + 0.8 * blysk(t - KL, 3) + 1.0 * blysk(t - OTWARCIE, 4) + 0.8 * blysk(t - KON, 6) + 1.6 * blysk(t - PCHA, 4)
end
function M:ustaw(t)
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.3 * blysk(t - KL, 6), 0.6 * blysk(t - OTWARCIE, 6), 0.7 * blysk(t - KON, 6), 0.95 * blysk(t - PCHA, 6), 0.4 * blysk(t - KROPKA, 6))
end
return M
