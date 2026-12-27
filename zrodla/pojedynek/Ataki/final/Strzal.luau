--!native
--!optimize 2
-- STRZAŁ „FINAL CHAPTER” (SECRET), najsilniejszy w grze: ostatni rozdział mangi. Kotek podnosi łapę i wciąga w piłkę wszystkie barwy świata. W chwili kopnięcia świat
-- zamienia się w czarno-biały rysunek: papier rozlewa się po ziemi, ściany wstają jak książka z wyskakującymi obrazkami. Piłka, jedyna kolorowa rzecz, przebija cztery
-- stojące kadry i ceglany mur, który olbrzymi ołówek dorysował przed bramką, a za nią pędzi fala tuszu.
-- Gol: piłka rozrywa kartkę, strzępy i strony odlatują, przez dziurę wraca słońce i pełny kolor, a czerwona wstążka-zakładka spada z nieba i domyka rozdział.
-- Obrona: ściany składają się jak książka, strony się odwracają, fala rozlewa się w kałużę i świat odzyskuje barwy spokojnie.
-- ŚWIAT Z PAPIERU to podłoga i ściany z siatek widocznych tylko od środka (Kartki.luau), ustawione w miejscu bramki, więc nic w świecie gry nie jest zmieniane.
-- Rzeźby: modele/skille/final.py, rysunki: final_kartki.py, kotek: final_kot.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Bramka = require(script.Parent.Bramka)
local Kartki = require(script.Parent.Kartki)
local DaneFali, DaneOlowka, DaneWstazki = require(script.Parent.DaneFali), require(script.Parent.DaneOlowka), require(script.Parent.DaneWstazki)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local X, Y, Z, ZERO, POZIOM = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1–6 tęcza (czerwień, pomarańcz, żółć, zieleń, błękit, fiolet), 7 papier, 8 szary, 9 tusz, 10 złoto
local TONY = { RGB(240, 44, 60), RGB(255, 142, 38), RGB(255, 214, 54), RGB(72, 212, 96), RGB(48, 156, 255), RGB(156, 84, 255), RGB(255, 252, 246), RGB(150, 144, 160), RGB(20, 16, 26), RGB(255, 196, 72) }
local PAPIER = 0.05 -- wysokość kartki, która leży na boisku
local WYS = 62 -- wysokość ścian
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RWIE = TE + 0.08 -- kartka pęka
local WSTAZKA, KLADZIE = TE + 0.95, TE + 1.70 -- wstążka wpada w kadr, dotyka ziemi
local DZIEN = if GOL then 14.05 else 12.0 -- (gol) słońce i wstążka odchodzą, (obrona) kartki się odwracają
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local KADRY = { 3.42, 3.68, 3.94, 4.20 } -- piłka przebija kolejne kadry
local MUR, RYS0, RYS1 = 4.80, 3.46, 4.56 -- mur pęka; ołówek rysuje od – do
local FALA = 4.16 -- fala tuszu wyrasta za piłką
Kot.MANGA = { U1, if GOL then TE + 0.62 else PCHA + 1.15 }

---------------------------------------------------------------- tor piłki: policzony na boisku (tor), do układu sceny wraca przez doSceny() (Klocki.luau)
local mA, mD = CFrame.identity, (PK - B0):Dot(F)
local PRZ = { A = mA, B = B0, F = F, D = mD }
local function doSceny(q) return L.doSceny(q, PRZ) end
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, BOK: w tę stronę od lotu stoi kamera, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, BOK, DROGA = B0 * POZIOM, F, -U.R, mD
local drogi, wysy
local MIEJSCA = {} -- ile studów od startu stoją kadry
local function droga(t) return klucze(drogi, t, 2) end
local function wys(s) return klucze(wysy, s, 2) end
local function tor(s) return START + KIER * s + Y * wys(s) end -- s: studów od startu
local function zryw(t)
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.08, s + 0.45, t))) end
	return w
end
local UGI = { { TE - 0.06, 0 }, { TE + 0.05, 1.7 }, { TE + 0.22, 1.1 }, { TE + 0.40, 1.5 }, { TE + 1.0, 0 } } -- siatka napina się, zanim kartka pęknie
local OPADA = { { TE, HIT.Y, 0 }, { TE + 0.08, HIT.Y, -1.0 }, { TE + 0.6, RP + PAPIER, 0.6 }, { TE + 0.8, RP + 0.5, 0.9 }, { TE + 1.0, RP + PAPIER, 1.2 }, { 16, RP + PAPIER, 1.5 } } -- czas, wysokość, głębokość
local NIES0, NIES1 = 14.35, WRACA
local function wSiatce(t) return BRAMA * V3(HIT.X, klucze(OPADA, t, 2), HIT.Z + RP + klucze(OPADA, t, 3)) end
function M.pilka(t)
	local C = V3(B0.X, RP + PAPIER, B0.Z)
	if t <= U1 then return C + Y * (0.10 * gladko(1.5, 2.2, t) * (1 - gladko(2.9, U1, t)) * (1 + sin(9 * t))) -- drży od barw, które w nią wpadają
	elseif t <= KON then return doSceny(tor(droga(t)))
	elseif t <= PCHA then return PK + (V3(sin(21 * t), 0.6 * sin(17 * t + 1), 0) * 0.05 + Y * (0.10 * sin(2.4 * t))) * gladko(KON, KON + 0.4, t) * (1 - gladko(PCHA - 0.3, PCHA, t)) - BZ * (0.42 * zryw(t))
	elseif not GOL then return C end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.6) end
	if t < NIES0 then return wSiatce(t) end
	return wSiatce(NIES0):Lerp(C, gladko(NIES0, NIES1, t)) + Y * (3 * sin(pi * udzial(NIES0, NIES1, t)))
end
local OBR = if GOL
	then { { 0, 0 }, { 1.4, 0 }, { U1, 3 }, { 3.2, 3.6 }, { KON, 24 }, { PCHA, 62 }, { TE, 68 }, { TE + 1.2, 22 * pi }, { NIES0, 22 * pi }, { NIES1, 24 * pi }, { D, 24 * pi } }
	else { { 0, 0 }, { 1.4, 0 }, { U1, 3 }, { 3.2, 3.6 }, { KON, 24 }, { PCHA, 62 }, { Czas.LAP, 66 }, { Czas.RZUT, 66 }, { WRACA, 24 * pi }, { D, 24 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.34 }, { KADRY[1], 0.14 }, { KADRY[2], 0.14 }, { KADRY[3], 0.16 }, { KADRY[4], 0.18 }, { MUR, 0.26 }, { KON, 0.46 } }
if GOL then for _, w in { { TE, 0.22 }, { RWIE + 0.04, 0.50 }, { KLADZIE, 0.30 } } do table.insert(M.WSTRZASY, w) end end

---------------------------------------------------------------- kamera
local KATY -- { czas, kąt od kierunku lotu w stronę BOK (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local STR = -1 -- −1: kamera po lewej stronie lotu, 1: po prawej (cała scena odbita)
local OBROT = 0 -- o ile kamera obchodzi bramkę w siłowaniu, żeby stać po stronie BOK
local FINAL_KAT = 0.10
local function kier(k) return KIER * cos(rad(k)) + BOK * sin(rad(k)) end
local function wBoisku(p)
	local q = BRAMA:PointToObjectSpace(p)
	return abs(q.X) < 30.5 and q.Z < 100
end
local function bezpiecznie(G, k, d) -- najbliższy kąt, przy którym kamera nie wychodzi za ścianę
	for i = 0, 100, 4 do
		for z = -1, 1, 2 do
			local a = k + i * z
			if a > 20 and a < 176 and wBoisku(G + kier(a) * d) then return a end
		end
	end
	return 170
end
local function ciasno(G, k, d) return abs(bezpiecznie(G, k, d) - k) end
local function kadr(G, k, d, h, y, x0, pol)
	local dir = kier(k)
	local bok = (-dir):Cross(Y)
	G -= bok * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else droga(min(t, KON))) - a[7])
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
	end
	local ob = OBROT * (1 - gladko(14.0, 15.1, t))
	if ob ~= 0 then cf = CF(PK) * KAT(0, ob, 0) * CF(-PK) * cf end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	local niz = gladko(4.4, 5.2, t) * (1 - gladko(14.0, 15.1, t)) -- przy bramce: zwykła kamera pojedynku, trochę niżej
	p -= Y * (1.6 * niz)
	cel -= Y * (0.3 * niz)
	if c2 then
		local x = gladko(4.62, 5.30, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	if GOL then
		local x = gladko(PCHA - 0.15, RWIE + 0.30, t) * (1 - gladko(14.35, 15.1, t))
		if x > 0 then
			local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
			local d = 30 + 5 * gladko(RWIE, RWIE + 1.0, t)
			local G = BRAMA * V3(0.4, 0, 0)
			local a, b = G + dir * d + Y * 3.4, G + Y * mix(5.6, 9.2, gladko(TE - 0.05, RWIE + 0.7, t))
			p, cel = p:Lerp(a, x), cel:Lerp(b, x)
		end
		if t > 6 then -- kotek: z lewej, blisko kamery, tyłem do bramki. Stoi względem kamery, więc gdy ona przechodzi na wprost bramki, kotek wsuwa się w kadr z lewej i niczego nie zasłania
			local ku = ((p - cel) * POZIOM).Unit
			local praw = (-ku):Cross(Y)
			local w = gladko(PCHA - 0.10, TE, t)
			local d = mix(14, 16.5, w)
			local miejsce = p * POZIOM - ku * d - praw * (mix(1.75, 0.56, w) * min(pol, 0.80) * d)
			local przod = (ku + praw * 0.30).Unit
			Kot.SCENA = { miejsce, przod, przod:Cross(Y) }
		end
	end
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, BOK = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	-- kamera stoi po lewej stronie lotu; gdy tam jest ściana, cała scena jest odbita
	BOK *= -1
	STR = if ciasno(START, 70, 14) + ciasno(START, 100, 14) + ciasno(START + k * (e * 0.5), 120, 17) + ciasno(START + k * (e - 6), 108, 17) > 50 then 1 else -1
	if STR > 0 then BOK *= -1 end
	Kot.STRONA = STR
	DROGA = e
	for i = 1, 4 do MIEJSCA[i] = mix(min(6.5, e * 0.22), max(e - 11, e * 0.62), (i - 1) / 3) end
	drogi = { { U1, 0 }, { 3.17, 0.35 }, { KADRY[1], MIEJSCA[1] }, { KADRY[2], MIEJSCA[2] }, { KADRY[3], MIEJSCA[3] }, { KADRY[4], MIEJSCA[4] }, { MUR, e - 4.6 }, { KON, e } }
	wysy = { { 0, RP + PAPIER }, { MIEJSCA[1], 3.9 }, { MIEJSCA[2], 5.0 }, { MIEJSCA[4], 4.6 }, { e - 4.6, 3.1 }, { e, PK.Y } }
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a1, a2 = bezpiecznie(START, 66, 14), bezpiecznie(START, 100, 14)
	local a3, a4 = bezpiecznie(START + k * 6, 128, 19.5), bezpiecznie(START + k * (e * 0.55), 136, 20.5)
	local a5 = bezpiecznie(START + k * (e - 6), 112, 18)
	KATY = {
		{ 0.00, 170, 17.0, 7.6, 2.6, 0.26, 1.5 }, { 0.30, 168, 17.0, 7.4, 2.5, 0.28, 1.5 },
		{ 1.20, a1 + 4, 14.5, 3.2, 2.3, 0.30, 1.4 }, { 2.55, a1, 12.6, 2.4, 1.9, 0.26, 1.2 },
		{ 3.10, a2, 14.5, 3.0, 2.4, 0.16, 0.8 }, { 3.44, a3, 19.5, 5.4, 5.0, -0.12, 0 }, { 4.00, a4, 20.5, 6.6, 5.2, -0.20, -1.0 },
		{ 4.55, mix(a4, a5, 0.75), 21.5, 5.6, 5.0, -0.24, 0 }, { 5.35, a5, 19.0, 5.0, 4.4, -0.06, 0 },
	}
	if STR > 0 then -- w odbiciu kotek jest na lewo od piłki
		for i, x in { 0.10, 0.10, 0.12, 0.14, -0.10, -0.24, -0.20, -0.20, 0.0 } do KATY[i][6] = x end
	end
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	OBROT = (if STR > 0 then min(fi + 0.68, 0.6) else max(fi - 0.68, -0.6)) - psi
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
end
M.DYSTANS = 33 -- z bliska kadry i mur nie zmieściłyby się przed bramką
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	mA = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	PRZ.A = mA
	ustawMiejsce(mA * B0, k)
end

---------------------------------------------------------------- budowa
local E = L.E
local STRONY = {} -- strony, z których złożona jest podłoga: środek w układzie bramki
for z = -1, 3 do for x = -2, 2 do table.insert(STRONY, V3(13 * x, 0, 13 * z + 6.5)) end end
table.insert(STRONY, V3(-6.5, 0, -19.5))
table.insert(STRONY, V3(6.5, 0, -19.5))
local CZLONY = 27
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, trawa = {}, kadry = {}, strzepy = {}, strony = {}, wst = {}, prom = {} }, M)
	local function rzecz(m, n)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.podloga = rzecz(Kartki.podloga(), "Papier")
	s.pudlo, s.linie = rzecz(Kartki.pudlo(), "PapierSciany"), rzecz(Kartki.linie(), "PapierLinie")
	s.stopien = rzecz(Kartki.stopien(), "PapierPlot")
	for i = 1, #Kartki.POLA do s.trawa[i] = rzecz(Kartki.trawa(i), "PapierTrawa" .. i) end
	for i = 1, 4 do s.kadry[i] = { rzecz(Kartki.polowa(i, 1), "Kadr" .. i .. "L"), rzecz(Kartki.polowa(i, 2), "Kadr" .. i .. "P") } end
	s.olowek = rzecz(Kartki.rzezba(DaneOlowka, "Olowek"), "Olowek")
	s.fala = { rzecz(Kartki.rzezba(DaneFali, "Cialo"), "Fala"), rzecz(Kartki.rzezba(DaneFali, "Piana"), "FalaPiana") }
	local strona = Kartki.strona()
	for i = 1, #STRONY do s.strony[i] = rzecz(if i == 1 then strona else strona:Clone(), "Strona") end
	if GOL then
		for i, x in Kartki.strzepy() do
			s.strzepy[i] = rzecz(x.m, "Strzep")
			s.strzepy[i].d = x
		end
		local p = Kartki.promien()
		for i = 1, 11 do
			s.prom[i] = rzecz(if i == 1 then p else p:Clone(), "Promien")
			s.prom[i].m.Color = E(TONY[(i - 1) % 6 + 1])
		end
		local a, b, c = E(RGB(255, 252, 226)), E(RGB(255, 232, 130)), E(RGB(255, 200, 70))
		s.slonce = rzecz(L.plaskorzezba(20, 1, function(x, y)
			local r = sqrt(x * x + y * y)
			return if r < 0.62 then a elseif r < 0.82 then b elseif r < 1 then c else nil, 0
		end, { tyl = false }), "Slonce")
	end
	for i = 1, if GOL then CZLONY else 9 do s.wst[i] = rzecz(Mix.czesc(DaneWstazki, if i == 1 then "Koniec" else "Czlon"):Clone(), "Wstazka") end
	s.roj = Mix.roj(dom, 100, TONY, {})
	s.kl = Mix.roj(dom, 84, TONY, {}) -- narysowane klocki: czarna kreska na krawędziach siedzi w siatce
	for i, c in TONY do s.kl.barwy[i] = c end
	s.kl.barwy[7] = Color3.new(1, 1, 1)
	local wzor = Kartki.klocek()
	for i, x in s.kl.cz do
		local m = if i == 1 then wzor else wzor:Clone()
		m.Name, m.Transparency, m.Parent = "Klocek", 1, dom
		x.m:Destroy()
		x.m = m
	end
	return s
end
function M:_poloz(k, rozm, cf)
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = rozm
	L.stan(k.m, cf)
end
function M:schowaj()
	self.roj:schowaj()
	self.kl:schowaj()
	for _, k in { self.podloga, self.pudlo, self.stopien, self.linie, self.olowek } do self:_poloz(k) end
	for _, g in { self.trawa, self.fala, self.strony, self.strzepy, self.prom, self.wst } do for _, k in g do self:_poloz(k) end end
	for _, q in self.kadry do for _, k in q do self:_poloz(k) end end
	if self.slonce then self:_poloz(self.slonce) end
	self.zar = nil
	Mix.barwa(self.sc.pilka.m, Color3.new(1, 1, 1))
	self.sc.kot:_barwy(false)
end

---------------------------------------------------------------- 1. barwy świata wpadają w piłkę
function M:_barwySwiata(t)
	if t < 0.5 or t > U1 then return end
	local kl = self.kl
	local C = START + Y * (RP + 0.1)
	kl:grupa(C, CFrame.lookAlong(ZERO, KIER))
	for i = 1, 72 do
		local a, b, c = los(i, 1), los(i, 2), los(i, 3)
		local od, do_ = 0.52 + 0.60 * a, 1.45 + 1.15 * los(i, 4) -- wyrasta z ziemi, rusza do piłki
		local e = udzial(do_, do_ + 0.62, t)
		if t > od and e < 1 then
			local f = i * 2.39996 + 2.6 * e ^ 1.5
			local r = mix(6 + 15 * b, 0.9, e ^ 1.8)
			local y = mix(0.6 + 7.5 * c * wyjscie(udzial(od, od + 1.0, t), 2) + 0.25 * sin(2.6 * t + i), 0.3, e ^ 2) + 2.2 * sin(pi * e)
			local w = (0.50 + 0.36 * a) * sprezyscie(udzial(od, od + 0.35, t)) * mix(1, 0.40, e ^ 1.5)
			local p = START + V3(cos(f) * r, 0, sin(f) * r) + Y * y
			if (p - self.kam):Dot(self.patrzy) > 5 then kl:kostka(p, w, i % 6 + 1) end
		end
	end
end
function M:_tecza(t) -- jedyna barwa w świecie z papieru: wokół piłki i za nią
	local ile = gladko(1.7, 2.8, t) * (1 - (if GOL then gladko(TE - 0.05, TE + 0.1, t) else gladko(PCHA, PCHA + 0.4, t)))
	if ile < 0.03 then return end
	local roj, pil = self.roj, self.pil
	-- pięć nici skręconych w warkocz; w locie ciągną się po torze, w siłowaniu wracają łukiem w stronę strzelca
	local dl = if t < U1 then 0 else 11 * gladko(U1 + 0.05, 3.7, t) * (1 - 0.45 * gladko(KON - 0.1, KON + 0.4, t))
	local s0 = droga(min(t, KON))
	local walka = gladko(KON, KON + 0.4, t)
	local N = if dl < 0.4 then 0 else 11
	for q = 1, 5 do
		local ton = ({ 1, 2, 3, 5, 6 })[q]
		for i = 1, N do
			local x = (i - 0.4) / N
			local d = 0.9 + dl * x
			local s = s0 - d
			if s > -0.3 then
				local p = tor(s)
				if walka > 0 then p = p:Lerp(pil - KIER * d + Y * (0.05 * d * d * walka + 0.2 * sin(3 * t - d)), walka) end
				local f = q / 5 * TAU + 0.62 * d - 13 * t
				local r = 0.74 * (1 - 0.55 * x) * min(1, d * 0.8)
				roj:grupa(p, CFrame.lookAlong(ZERO, KIER))
				roj:kostka(p + BOK * (cos(f) * r) + Y * (sin(f) * r), V3(1, 1, 1.7) * (0.56 * (1 - x) ^ 0.7 * ile + 0.03), ton)
			end
		end
	end
	if t < U1 or t > KON then -- krąży wokół piłki
		roj:grupa(pil)
		for i = 1, 10 do
			local f = i / 10 * TAU + 4.4 * t
			local r = 1.42 + 0.16 * sin(5 * t + i * 2) + 0.35 * zryw(t)
			local d = KAT(0.5, 0, if i % 2 == 0 then 0.7 else -0.7) * V3(cos(f) * r, 0, sin(f) * r)
			roj:kostka(pil + d, 0.34 * ile, i % 6 + 1)
		end
	end
end

---------------------------------------------------------------- 2. świat z papieru
function M:_papier(t)
	local koniec = if GOL then t >= RWIE else t >= DZIEN
	local ro = if t < U1 then 3.3 * sprezyscie(udzial(2.62, 2.98, t)) else 3.3 + 132 * udzial(U1, U1 + 0.46, t) ^ 1.7
	if koniec or ro < 0.1 then self:_poloz(self.podloga) else self:_poloz(self.podloga, V3(self.podloga.b.X * ro, 0.1, self.podloga.b.Z * ro), CF(START.X, PAPIER, START.Z)) end
	-- ściany wstają jak książka z wyskakującymi obrazkami, po obronie składają się z powrotem
	local h = if t < 4 then wyjscie(udzial(U1 + 0.05, U1 + 0.42, t), 2) + 0.05 * sin(pi * udzial(U1 + 0.24, U1 + 0.50, t)) else 1
	if GOL then if t >= RWIE then h = 0 end else h *= 1 - gladko(DZIEN - 0.45, DZIEN + 0.25, t) end
	if h < 0.004 then self:_poloz(self.pudlo) else self:_poloz(self.pudlo, self.pudlo.b * V3(1, h, 1), BRAMA * CF(0, PAPIER - 0.02, 0)) end
	local hp = if GOL and t >= RWIE then 1 - gladko(RWIE + 0.10, RWIE + 0.40, t) else h
	if hp < 0.004 or (GOL and t > RWIE + 0.4) then self:_poloz(self.stopien) else self:_poloz(self.stopien, self.stopien.b * V3(1, hp, 1), BRAMA * CF(0, PAPIER - 0.02, 0)) end
	-- kliny skupienia nad bramką: wsuwają się od brzegów, przy pchnięciach drgają ku środkowi, przy rozdarciu uciekają
	local li = gladko(3.36, 3.80, t) * (1 - (if GOL then gladko(RWIE - 0.02, RWIE + 0.16, t) else gladko(PCHA + 0.1, PCHA + 0.7, t)))
	if li < 0.02 then self:_poloz(self.linie) else
		local k = mix(1.9, 1, li) - 0.10 * zryw(t) + 0.012 * sin(11 * t)
		self:_poloz(self.linie, self.linie.b * V3(k, k, 1), BRAMA * CF(0, PAPIER, Kartki.TYL + 0.24))
	end
	for i, k in self.trawa do -- wyrasta, gdy papier ją minie
		local c = BRAMA * V3(Kartki.POLA[i][1], PAPIER + 0.02, Kartki.POLA[i][2])
		local od = U1 + 0.46 * min(1, ((c - START * POZIOM).Magnitude + 9) / 132) ^ (1 / 1.7) + 0.02
		local x = sprezyscie(udzial(od, od + 0.22, t))
		local y = x
		if GOL then x *= 1 - udzial(RWIE - 0.02, RWIE + 0.05, t) elseif t > 7 then
			x *= 1 - udzial(DZIEN, DZIEN + 0.08, t)
			y = x
		end
		if x < 0.02 then self:_poloz(k) else self:_poloz(k, V3(k.b.X, k.b.Y * max(0.02, y), k.b.Z), BRAMA.Rotation + c) end
	end
end

---------------------------------------------------------------- 3. kadry, ołówek, mur
function M:_kadry(t)
	local kl = self.kl
	for i, tk in KADRY do
		local od = 3.20 + 0.055 * i
		local s = MIEJSCA[i]
		local C = START + KIER * s + BOK * ((i % 2 - 0.5) * 0.9)
		local baza = CFrame.lookAlong(C + Y * PAPIER, KIER) * KAT(0, rad(STR * (if i % 2 == 0 then 24 else 16)), 0)
		local x = sprezyscie(udzial(od, od + 0.20, t))
		local e = t - tk
		for q = 1, 2 do
			local k = self.kadry[i][q]
			local z = if q == 1 then -1 else 1
			local w = 1 - gladko(0.14, 0.52, e)
			if t < od or w < 0.03 then self:_poloz(k) continue end
			local cf = baza * KAT(-pi / 2 * (1 - x), 0, 0)
			if e > -0.02 then
				local ot = wyjscie(udzial(-0.02, 0.22, e), 2)
				local g = max(0, e)
				cf = CF(kier(90) * (0) + (baza.RightVector * z * 17 + KIER * 9 + Y * 7) * g - Y * (6 * g * g)) * baza * CF(z * 5, 0, 0) * KAT(0, -z * 1.15 * ot, 0) * CF(-z * 5, 6, 0) * KAT(-2.6 * g, 0, -z * 2.2 * g) * CF(0, -6 * w, 0)
			end
			self:_poloz(k, k.b * w, cf)
		end
		if e > 0 and e < 0.8 then -- odłamki z kreską na krawędziach lecą z piłką
			Mix.wybuch(kl, 13, C + Y * wys(s), e, { zas = 6.5, zyc = 0.62, bok = 0.58, spad = 9, kier = KIER * 6, ziarno = i * 3, ton = { 7, 7, 8, 7, i % 6 + 1 } })
		end
	end
end
local RZ, KO = 5, 7 -- mur: rzędy i cegły w rzędzie
local function cegla(i) -- która po kolei → miejsce w murze (w prawo, w górę), chwila narysowania
	local r = (i - 1) // KO
	local k = (i - 1) % KO
	if r % 2 == 1 then k = KO - 1 - k end -- raz w jedną, raz w drugą stronę
	return ((k - (KO - 1) / 2) * 2.16 + (if r % 2 == 1 then 0.5 else -0.5)), 0.56 + 1.10 * r, mix(RYS0, RYS1, i / (RZ * KO))
end
function M:_mur(t)
	if t < 3.2 or t > 5.75 then return self:_poloz(self.olowek) end
	local kl = self.kl
	local C = START + KIER * (DROGA - 4.6 + 0.9) + Y * PAPIER
	local prawo = KIER:Cross(Y)
	local obr = CFrame.lookAlong(ZERO, KIER)
	kl:grupa(C, obr)
	local e = t - MUR + 0.03
	local traf = wys(DROGA - 4.6)
	for i = 1, RZ * KO do
		local x, y, od = cegla(i)
		if t > od - 0.03 then
			local w = sprezyscie(udzial(od - 0.03, od + 0.08, t))
			local p = C + prawo * x + Y * y
			if e > 0 then -- rozlatuje się od miejsca, w które trafiła piłka
				local d = V3(x, y - traf, 0)
				local op = d.Magnitude / 40
				local g = max(0, e - op)
				local a, b = los(i, 5), los(i, 6)
				local si = 17 / (1 + 0.16 * d.Magnitude)
				p += (prawo * (x * 1.3 + (a - 0.5) * 7) + Y * ((y - traf) * 1.0 + 6 + 5 * b) + KIER * (si * (0.5 + 0.6 * a))) * g - Y * (15 * g * g)
				p = V3(p.X, max(p.Y, 0.3), p.Z)
				w *= 1 - gladko(0.30 + 0.2 * b, 0.80 + 0.1 * b, g)
				if w > 0.03 then
					kl:grupa(p, obr * KAT(5 * g * (a - 0.5), 4 * g * (b - 0.5), 6 * g * (a - b)))
					kl:kostka(p, V3(2.10, 1.04, 1.0) * w, if i % 5 == 0 then 8 else 7)
				end
			else
				kl:kostka(p, V3(2.10 * w, 1.04, 1.0), if i % 5 == 0 then 8 else 7)
			end
		end
	end
	-- ołówek: schodzi z nieba, prowadzi czubek po cegle, którą właśnie rysuje, i odskakuje, zanim mur pęknie
	local nr = math.clamp((t - RYS0) / (RYS1 - RYS0) * RZ * KO + 0.5, 1, RZ * KO)
	local a, b = cegla(floor(nr))
	local c, d = cegla(min(RZ * KO, floor(nr) + 1))
	local x, y = mix(a, c, nr % 1), mix(b, d, nr % 1) + 0.30 * sin(nr * TAU) * (if t > RYS0 and t < RYS1 then 1 else 0)
	local z = 1 - gladko(3.20, RYS0, t)
	local o = gladko(RYS1, RYS1 + 0.42, t)
	if o >= 1 then return self:_poloz(self.olowek) end
	local P = C + prawo * (x + 5 * z + 8 * o) - KIER * (0.62 + 1.5 * (z + o)) + Y * (y + 34 * z * z + 40 * o * o)
	local gora = (Y + prawo * (0.34 + 0.10 * sin(nr * 0.9)) - KIER * 0.22 + BOK * 0.10).Unit
	local pr = gora:Cross(KIER).Unit
	self:_poloz(self.olowek, self.olowek.b, CFrame.fromMatrix(P, pr, gora) * KAT(0, 0.4, 0))
end

---------------------------------------------------------------- 4. fala tuszu
function M:_fala(t)
	local koniec = if GOL then TE + 0.12 else PCHA + 1.0
	if t < FALA or t > koniec then
		for _, k in self.fala do self:_poloz(k) end
		return
	end
	local walka = gladko(KON - 0.15, KON + 0.5, t)
	local w = sprezyscie(udzial(FALA, FALA + 0.45, t)) * mix(0.92, 0.72, walka)
	local za = mix(klucze({ { FALA, 13 }, { 4.7, 11 }, { KON, 9.5 } }, t, 2), 10.0, walka) - 0.9 * zryw(t)
	local s = droga(min(t, KON)) - za
	local C = START + KIER * s - BOK * mix(8.5, 7.4, walka)
	local pl = V3(1, 1, 1)
	local oddech = 1 + 0.035 * sin(3.1 * t) + 0.09 * zryw(t)
	if GOL and t > PCHA then -- pędzi za piłką i rozbija się o bramkę
		local x = udzial(PCHA, TE, t) ^ 1.6
		C = C:Lerp(BRAMA * V3(HIT.X, 0, 3), x * 0.9)
		pl = V3(1 + 0.3 * x, max(0.02, 1 - x ^ 2), 1 + 0.2 * x) * (1 - gladko(TE - 0.05, koniec, t))
	elseif not GOL and t > PCHA then -- opada i rozlewa się w kałużę
		local x = gladko(PCHA, PCHA + 0.55, t)
		pl = V3(1 + 0.25 * x, max(0.03, 1 - x), 1 + 0.25 * x) * (1 - gladko(PCHA + 0.45, koniec, t))
	end
	local cf = CFrame.lookAlong(C + Y * (PAPIER - 0.2), (KIER + BOK * (0.35 * walka)).Unit) * KAT(rad(-3 * walka + 2 * sin(2.3 * t)), 0, 0)
	if w < 0.03 or pl.X < 0.03 then
		for _, k in self.fala do self:_poloz(k) end
		return
	end
	self:_poloz(self.fala[1], self.fala[1].b * V3(w, w * oddech, w) * pl, cf)
	self:_poloz(self.fala[2], self.fala[2].b * V3(w, w * oddech, w) * pl, cf * CF(0, 0.12 * sin(4 * t), -0.2 * sin(3.1 * t)))
	-- bryzgi z grzebienia lecą w piłkę
	if t < PCHA then
		local od = cf * V3(0, 11.5 * w, -6.5 * w)
		local ku = self.pil - od
		for i = 1, 16 do
			local x = (1.25 * t + i / 16) % 1
			local a, b = los(i, 51), los(i, 52)
			local p = od + cf.RightVector * ((a - 0.5) * 9 * w * (1 - x)) + ku * x + Y * (2.6 * sin(pi * x) * (0.5 + b)) - Y * (0.8 * (1 - x))
			self.kl:grupa(p, CFrame.lookAlong(ZERO, KIER))
			self.kl:kostka(p, (0.34 + 0.40 * b) * min(1, x * 6) * (1 - 0.55 * x) * gladko(FALA + 0.2, FALA + 0.6, t), if i % 3 == 0 then 8 else 7)
		end
	end
end
function M:_uderzenia(t)
	local kl, roj = self.kl, self.roj
	-- kopnięcie i zderzenie z obroną: klocki z kreską i jeden tęczowy krąg
	Mix.wybuch(kl, 26, START + Y * 1.0, t - U1, { zas = 6, zyc = 0.55, bok = 0.62, spad = 8, ziarno = 9, ton = { 7, 1, 7, 3, 7, 5 } })
	Mix.wybuch(kl, 22, PK, t - KON, { zas = 8.5, zyc = 0.75, bok = 0.66, spad = 9, ziarno = 21, ton = { 7, 1, 7, 2, 8, 3, 7, 5, 6 } })
	local function krag(C, e, trwa, R, stoi)
		if e <= 0 or e >= trwa then return end
		local x = e / trwa
		local cf = if stoi then CFrame.lookAlong(C, KIER) * KAT(pi / 2, 0, 0) else CF(C)
		Mix.pierscien(roj, 30, cf, mix(1.2, R, wyjscie(x, 2.4)), 0.55 * (1 - x) ^ 0.7 * min(1, x * 9), function(_, i) return (i // 3) % 6 + 1 end, { faza = 0.6 * x })
	end
	if GOL then Mix.wybuch(kl, 20, BRAMA * V3(HIT.X, 2.5, 1.5), t - TE + 0.06, { zas = 11, zyc = 0.7, bok = 0.7, spad = 10, ziarno = 63, ton = { 7, 9, 7, 8, 9 }, kier = Y * 3 }) end -- fala rozbija się o bramkę
	krag(START + Y * 0.3, t - U1, 0.55, 8)
	krag(PK, t - KON, 0.6, 6.5, true)
	for _, s in PCHNIECIA do
		krag(PK, t - s, 0.55, 5.2, true)
		Mix.wybuch(kl, 12, PK, t - s, { zas = 5.5, zyc = 0.6, bok = 0.5, spad = 7, ziarno = floor(s * 10), ton = { 1, 7, 3, 7, 5, 7 }, kier = -KIER * 2 })
	end
end

---------------------------------------------------------------- 5. gol: kartka pęka, wraca kolor
function M:_rozdarcie(t)
	local e0 = t - RWIE
	local jest = GOL and e0 >= 0 and e0 < 2.4
	local H = V3(HIT.X, HIT.Y + 3, 0)
	for i, k in self.strzepy do
		local d = k.d
		local r = d.p - V3(H.X, H.Y, Kartki.TYL)
		local od = 0.02 + (if d.sc == "bok" then 0.16 + max(0, d.p.Z) / 90 elseif d.sc == "wneka" then 0 else sqrt(r.X * r.X + r.Y * r.Y) / 95)
		local x = (e0 - od) / (0.95 + 0.25 * los(i, 3))
		local w = 1 - gladko(0.35, 1, x)
		if not jest or w < 0.02 then self:_poloz(k) continue end
		local cf = BRAMA * CF(d.p + Y * (PAPIER - 0.02)) * d.obr
		if x > 0 then
			local a, b = los(i, 1), los(i, 2)
			local s = if abs(r.X) < 1 then (if a > 0.5 then 1 else -1) else math.sign(r.X)
			local g = x * x * (1.8 - 0.8 * x)
			local ucieka = if d.sc == "bok" then V3(s * 5, 9 + 6 * a, 12) else V3(s * (10 + 16 * a), 7 + 12 * b, 12 + 10 * a)
			cf = BRAMA * CF(d.p + ucieka * g + Y * (PAPIER - 7 * g * g)) * KAT(-(0.7 + a) * g, s * (0.9 + 0.9 * b) * g, -s * (1.0 * a) * g) * d.obr
		end
		self:_poloz(k, k.b * w, cf)
	end
end
function M:_strony(t) -- podłoga rozpada się na strony i odlatuje od bramki ku kamerze (gol) albo spokojnie się odwraca (obrona)
	local e0 = t - (if GOL then RWIE else DZIEN)
	for i, k in self.strony do
		local C = STRONY[i]
		local r = (C - V3(0, 0, -6)).Magnitude
		local od = if GOL then r / 100 else r / 75
		local x = (e0 - od) / (if GOL then 0.95 + 0.3 * los(i, 1) else 0.62)
		local w = mix(1, 0.30, gladko(0, 0.20, x)) * (1 - gladko(0.62, 1, x))
		if e0 < 0 or w < 0.02 then self:_poloz(k) continue end
		local cf = BRAMA * CF(C + Y * PAPIER)
		if not GOL then w = mix(1, 0.45, gladko(0, 0.30, x)) * (1 - gladko(0.45, 1, x)) end
		if x > 0 then
			local a, b = los(i, 2), los(i, 3)
			if GOL then
				local g = x * (0.5 + 0.5 * x)
				local s = if abs(C.X) < 1 then a - 0.5 else math.sign(C.X)
				local bl = gladko(4, 24, C.Z) -- strony blisko kamery uciekają nisko na boki, żeby nie zasłoniły kotka
				cf = BRAMA * CF(C + V3(s * (6 + 12 * a + 30 * bl) * g, PAPIER + mix(8 + 14 * b, 1.5 + 2 * b, bl) * g - 4 * g * g * (1 - bl), 7 * g * (1 - bl)))
					* KAT((1.9 * g + 0.3 * a) * (1 - bl), 0.8 * s * g, -s * mix(0.8, 1.5, bl) * g)
			else
				local bl = 1 - gladko(2, 12, C.Z) -- przy bramce się odwracają, bliżej kamery tylko kurczą się na trawie
				cf = BRAMA * CF(C + Y * (PAPIER + (0.4 + 2.2 * bl) * sin(pi * min(1, x)))) * KAT(pi * bl * gladko(0.05, 0.9, x), 1.2 * (a - 0.5) * x, 0)
			end
		end
		self:_poloz(k, k.b * w, cf)
	end
end
function M:_kolor(t) -- słońce i schodkowe promienie wszystkich barw za bramką
	if not GOL then return end
	local e = t - RWIE
	local w = sprezyscie(udzial(0.04, 0.55, e)) * (1 - gladko(DZIEN, DZIEN + 0.4, t))
	local C = BRAMA * CF(0, 8.4, -10.6)
	if e < 0 or w < 0.02 then
		self:_poloz(self.slonce)
		for _, k in self.prom do self:_poloz(k) end
		return
	end
	local R = 5.4 * w * (1 + 0.02 * sin(3 * t))
	self:_poloz(self.slonce, V3(self.slonce.b.X * R, self.slonce.b.Y * R, 0.1), C * CF(0, 0, 0.3))
	for i, k in self.prom do
		local x = wyjscie(udzial(0.06 + 0.02 * ((i * 5) % 11), 0.75 + 0.02 * ((i * 5) % 11), e), 3) * (1 - gladko(DZIEN, DZIEN + 0.4, t))
		local f = rad(mix(-106, 106, (i - 0.5) / 11) + 4 * sin(0.7 * t)) -- wachlarz nad bramką, powoli się kołysze
		local dl = (30 + 7 * sin(i * 2.6)) * x
		if dl < 0.5 then self:_poloz(k) else self:_poloz(k, V3(k.b.X * 6.6 * x, k.b.Y * dl, 0.1), C * KAT(0, 0, -f) * CF(0, 6.2, 0.02 * i)) end
	end
	-- barwy wysypują się z dziury
	Mix.wybuch(self.kl, 46, BRAMA * V3(HIT.X, HIT.Y + 1.5, -1.5), e - 0.03, { zas = 17, zyc = 1.5, bok = 0.80, spad = 8, ziarno = 40, ton = { 1, 2, 3, 4, 5, 6 }, kier = BZ * 13 + Y * 6 })
	local x = udzial(0.04, 0.95, e)
	if x > 0 and x < 1 then
		Mix.pierscien(self.roj, 42, BRAMA * CF(HIT.X, 0.35, 0), mix(2, 30, wyjscie(x, 2)), 0.9 * (1 - x) ^ 0.6, function(_, i) return (i // 3) % 6 + 1 end)
	end
end
-- WSTĄŻKA-ZAKŁADKA: człony jadą po krzywej z nieba przed bramkę; pierwszy jest jaskółczy ogon
local SCIEZKA = { V3(30, 52, -8), V3(24, 42, -8), V3(17, 31, -7), V3(12.4, 21, -4), V3(11.4, 12.5, 0.5), V3(11.6, 5.6, 5.0), V3(9.8, 1.2, 9.6), V3(5.6, 0.32, 13.2), V3(0.6, 0.30, 14.6), V3(-4.5, 0.30, 15.0) }
local luk, dlug = {}, 0 -- punkty co ok. 0,5 studa: { przebyta droga, miejsce }
do
	local pop = SCIEZKA[1]
	for i = 1, #SCIEZKA - 1 do
		local a, b, c, d = SCIEZKA[max(1, i - 1)], SCIEZKA[i], SCIEZKA[i + 1], SCIEZKA[min(#SCIEZKA, i + 2)]
		for j = 0, 19 do
			local x = j / 20
			local p = 0.5 * (2 * b + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * x * x + (3 * b - a - 3 * c + d) * x * x * x)
			dlug += (p - pop).Magnitude
			table.insert(luk, { dlug, p })
			pop = p
		end
	end
end
local function naLuku(s)
	local a, b = 1, #luk
	if s <= 0 then return luk[1][2] end
	while b - a > 1 do
		local m = (a + b) // 2
		if luk[m][1] <= s then a = m else b = m end
	end
	return luk[a][2]:Lerp(luk[b][2], math.clamp((s - luk[a][1]) / max(1e-3, luk[b][1] - luk[a][1]), 0, 1.2))
end
function M:_wstazka(t)
	if not GOL then return self:_mala(t) end
	local wj = klucze({ { WSTAZKA, 0 }, { KLADZIE - 0.16, 0.80 }, { KLADZIE + 0.06, 0.97 }, { KLADZIE + 0.5, 1 } }, t, 2)
	local wy = gladko(DZIEN, DZIEN + 0.5, t)
	local glowa = dlug * wj
	for i, k in self.wst do
		local s = glowa - 1.96 * (i - 1)
		if s < 0.6 or t < WSTAZKA or wy >= 1 then self:_poloz(k) continue end
		local fala = exp(-3.2 * max(0, t - KLADZIE)) * (if t > KLADZIE then 1 else 0.6)
		local function pkt(q)
			local p = naLuku(q)
			local g = gladko(1, 9, p.Y)
			return p + V3(0.7 * sin(0.20 * q - 3.2 * t) * g, 0, (0.8 * sin(0.33 * q - 5 * t) * g + 0) * (0.4 + fala)) + Y * (max(0, 1.7 * fala * sin(0.6 * q + 15 * t)) * (1 - g) * (if t > KLADZIE then 1 else 0))
		end
		local p, a, b = pkt(s), pkt(s - 1), pkt(s + 1)
		local przod = (b - a).Unit
		local g = gladko(1.0, 9, p.Y) -- w powietrzu wierzch patrzy w kamerę, na ziemi w górę
		local n = Y * (1 - 0.8 * g) + V3(-0.25, 0, 0.9) * g
		n = (n - przod * n:Dot(przod)).Unit
		local bok = n:Cross(przod)
		local w = 1 - wy
		self:_poloz(k, k.b * V3(1.02 * w, 0.4, if i == 1 then max(0.05, w) else 1.04), BRAMA * CFrame.fromMatrix(p, bok, n, -przod))
	end
	-- uderzenie końca o ziemię: czerwone i złote klocki
	Mix.wybuch(self.kl, 26, BRAMA * V3(-1, 0.4, 14.6), t - KLADZIE, { zas = 7, zyc = 0.8, bok = 0.6, spad = 9, ziarno = 77, ton = { 1, 10, 1, 3 } })
end
function M:_mala(t) -- obrona: zakładka tylko opada na trawę, ten rozdział jeszcze się nie skończył
	local od = PCHA + 0.7
	local x = udzial(od, od + 1.0, t)
	local w = 0.34 * gladko(0, 0.15, x) * (1 - gladko(13.3, 13.8, t))
	local C = BRAMA * V3(9, 0, 13.5)
	for i, k in self.wst do
		if w < 0.02 then self:_poloz(k) continue end
		local s = (5 - i) * 1.96 * w
		local f = (1 - x) * 1.2
		local p = C + BX * (s + 1.4 * sin(5 * x) * (1 - x)) + Y * (0.16 + 9 * (1 - x) ^ 1.3 + f * sin(i * 0.8 + 7 * t) * 0.22)
		self:_poloz(k, k.b * w, CFrame.fromMatrix(p, BZ, Y) * KAT(f * 0.4 * cos(i * 0.8 + 7 * t), 0, 0))
	end
end

---------------------------------------------------------------- całość
local BIEL = Color3.new(1, 1, 1)
function M:ustaw(t, r)
	local roj, kl = self.roj, self.kl
	roj:zacznij()
	kl:zacznij()
	self.kam, self.pil = L.gdzieKamera(), L.P(r.p)
	local zar = t > 2.6 and t < (if GOL then RWIE + 0.7 else PCHA + 1.15) -- piłka wchłonęła barwy: świeci złotem
	if self.zar ~= zar then
		self.zar = zar
		Mix.barwa(self.sc.pilka.m, if zar then RGB(255, 204, 84) else BIEL)
	end
	if t > U1 + 0.1 and t < KON then self.sc.pilka.m.Size *= 1 + 0.30 * gladko(U1 + 0.1, 3.4, t) * (1 - gladko(4.75, KON, t)) end -- w locie trochę większa, bo kamera jest daleko
	self.patrzy = (self.pil - self.kam).Unit
	local d2 = t - TE
	self.sc.bramka:ustaw(HIT, if d2 > -0.06 then klucze(UGI, t, 2) else 0, 0, 0)
	self.sc.bramka:swiec(if GOL then 0.25 * gladko(RWIE, RWIE + 0.3, t) * (1 - gladko(13.6, 14.3, t)) else 0, TONY[10])
	L.naBoisku(function()
		self:_barwySwiata(t)
		self:_papier(t)
		self:_kadry(t)
		self:_mur(t)
		self:_fala(t)
		self:_tecza(t)
		self:_uderzenia(t)
		self:_rozdarcie(t)
		self:_strony(t)
		self:_kolor(t)
		self:_wstazka(t)
	end)
	roj:skoncz()
	kl:skoncz()
end
function M:sila(t)
	if not GOL or t < RWIE then return 0 end
	return 0.45 * gladko(RWIE, RWIE + 0.35, t) * (1 - 0.5 * gladko(13.2, 14.2, t))
end
return M
