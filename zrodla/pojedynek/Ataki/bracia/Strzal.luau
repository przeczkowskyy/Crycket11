--!native
--!optimize 2
-- STRZAŁ „RED THREAD”: kotek woła „RED!!” i rzuca szalik w ciemność. Łapie go czarny brat z siódemką. Świat szarzeje, czerwony zostaje tylko szalik i nitka.
-- Brat kręci kotkiem jak młotem, naciągnięty szalik podrzuca piłkę i obaj kopią ją naraz: „THREAD!!”. Nitka za piłką splata się w wielką głowę kota, piłka jest jej nosem.
-- Siłowanie: głowa z nitki pcha piłkę, bracia ciągną oba końce. Gol: nitka owija bramkę jak paczkę i wiąże kokardę na poprzeczce, bracia przybijają piątkę. Obrona: nitka opada, a bracia wtaczają się i siadają.
-- Szalik jest zawsze w łapach albo luźno na barkach. Ani on, ani nitka nie owijają nikomu szyi ani buzi, bramkarzowi też nie: przy jego głowie nitka się urywa (Odc.omija).
-- Bracia: Kot.luau i Plan.luau (ruch), siatki z modele/skille/bracia_kot.py. Reszta z klocków. Umowa: KONTRAKT.md.
-- Tor piłki jest w układzie sceny; szalik, nitka i głowa liczą się już na boisku (L.P), więc rysują się w L.naBoisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Plan = require(script.Parent.Plan)
local Bramka = require(script.Parent.Bramka)
local Napisy = require(script.Parent.Napisy)
local DaneK = require(script.Parent.DaneKota)
local DaneB = require(script.Parent.DaneBrata)
local DaneM = require(script.Parent.DaneMotka)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, clamp = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.clamp
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local function zPlanu(p) return L.P(U.O + U.R * p.X + Y * p.Y - U.F * p.Z) end -- miejsce z Plan.luau (x w prawo, −z w stronę strzału) → boisko
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local KOP = Plan.KOP
local MROK_PLAN = V3(0.10, 0, 1).Unit -- dokąd patrzy ciemność (układ Plan.luau)
-- barwy: nitka świeci, szalik nie
local CZERW, BORDO, NIC, NIC2, NIC3 = RGB(222, 42, 62), RGB(176, 28, 52), RGB(255, 40, 54), RGB(200, 14, 42), RGB(255, 150, 150)
local WYBLAKLY = RGB(147, 168, 204)
local ISKRY = { RGB(255, 226, 222), RGB(255, 96, 100), RGB(255, 40, 54), RGB(196, 14, 42), RGB(120, 206, 255), RGB(255, 170, 50) } -- świecą; piąta to lód brata, szósta futro kotka
local MROK = { RGB(20, 16, 34), RGB(36, 30, 60), RGB(58, 50, 96) } -- ciemność

---------------------------------------------------------------- tor piłki
local KOPNIETA = V3(B0.X, 2.86, B0.Z) -- tu trafiają ją obaj
local function lot(t)
	if t < KOP then -- szalik podrzuca ją prosto w górę
		local e = (t - U1) / 0.42
		return B0 + Y * ((KOPNIETA.Y - B0.Y) / 0.943 * (1 - (1 - e) ^ 2))
	end
	local x = udzial(KOP, KON, t)
	return KOPNIETA:Lerp(PK, x ^ 0.95) + Y * (1.5 * sin(pi * x))
end
local function skoki(y, vy, g, r, cz, odb)
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.28, 2.10 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t) -- 0–1: bracia ciągną mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { KOP - 0.05, 1.5 }, { KOP + 0.3, 7 }, { KON, 19 }, { PCHA, 20 }, { TE, 28 }, { TE + 0.25, 30 }, { TE + 1.4, 29.5 }, { TE + 2.3, 10 * pi }, { NIES0, 10 * pi }, { NIES1 + 0.1, 7 * pi }, { D, 7 * pi } }
	else { { 0, 0 }, { U1, 0 }, { KOP - 0.05, 1.5 }, { KOP + 0.3, 7 }, { KON, 19 }, { PCHA, 19.6 }, { Czas.LAP, 23 }, { Czas.RZUT, 23 }, { WRACA, 32 }, { 15.7, 11 * pi }, { D, 11 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { Plan.RZUT + 0.1, 0.05 }, { Plan.NAPIETY, 0.10 }, { Plan.SZARPIE + 0.04, 0.14 }, { Plan.LADUJE, 0.12 }, { U1 + 0.02, 0.12 }, { KOP, 0.42 }, { KON, 0.50 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.55 }, { TE + 0.03, 0.40 }, { Plan.KOKARDA + 0.06, 0.12 }, { Plan.PIATKA, 0.12 } } else { { PCHA, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera
local G0, KIER, PRAWO, WIDOK = U.O * POZIOM, F, R, -BZ
function M.miejsce(G, kier)
	G0, KIER, PRAWO = G, kier, V3(-kier.Z, 0, kier.X)
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
end
local function naBoisko(p) return G0 + PRAWO * p.X + Y * p.Y - KIER * p.Z end -- miejsce z Plan.luau → boisko (tu przełożenie sceny jest wyłączone)
local function kadruj(cf, p, x, ile) -- obraca kamerę w bok tak, żeby punkt p stanął w kadrze w `x` (tangens od środka)
	local q = cf:PointToObjectSpace(p)
	return cf * KAT(0, (math.atan(x) - math.atan2(q.X, max(1, -q.Z))) * ile, 0)
end
-- trzy ujęcia: młot zza pleców (zwykła kamera), kopnięcie z przodu (obaj wołają, piłka leci w kamerę), a po nim znowu zza pleców:
-- kamera przelatuje braciom nad głowami i goni piłkę z nitkami. Cięcia wypadają na szarpnięcie szalika i na kopnięcie.
local CIECIE, CIECIE2 = 2.98, 3.84
M.CIECIA = { CIECIE, CIECIE2 } -- tu kamera tnie: przed braci i z powrotem za piłkę
function M.ujecie(t, cf, pil, pol)
	local krag = gladko(1.98, 2.36, t) -- młot: brat w środku wolnej części kadru (z lewej stoi plansza), kamera trochę wyżej i dalej
	if krag > 0 and t < CIECIE then
		cf *= CF(0, 1.6 * krag, 4.2 * krag)
		cf = kadruj(cf, naBoisko(Plan.brat(t)), 0.33 * pol, krag)
	end
	if t >= CIECIE and t < CIECIE2 then
		local q = G0 + PRAWO * 0.48
		local e = udzial(CIECIE, CIECIE2, t)
		local wyzej = gladko(3.14, 3.56, t) -- razem ze skokiem
		local skad = q + KIER * (9.8 + 3.7 * wyzej - 0.6 * e) - PRAWO * 1.6 + Y * (1.7 + 0.6 * wyzej)
		cf = kadruj(CFrame.lookAt(skad, q - KIER * 1.2 + Y * (2.9 + 1.7 * wyzej)), q, -0.34 * pol * gladko(3.02, 3.36, t), 1) -- z prawej wjeżdża plansza bramkarza
	elseif t >= CIECIE2 and t < 5.25 then
		local p, cel = cf.Position, cf.Position + cf.LookVector * 20
		local z = klucze({ { CIECIE2, 16.4 }, { 4.15, 16.8 }, { 4.6, 22 }, { 5.3, 24.5 } }, t, 2)
		local skad = pil * POZIOM - KIER * z + Y * klucze({ { CIECIE2, 7.4 }, { 4.10, 9.2 }, { 4.6, 8.2 }, { 5.3, 7 } }, t, 2)
		local moje = kadruj(CFrame.lookAt(skad, pil + Y * 0.6), pil, -0.34 * pol, 1)
		local x = gladko(4.45, 5.25, t)
		cf = CFrame.lookAt(moje.Position:Lerp(p, x), (moje.Position + moje.LookVector * 20):Lerp(cel, x))
	end
	if t > 6 then -- bracia lądują z lewej, blisko kamery, przodem do niej: stoją względem kamery, więc niczego nie zasłaniają
		local ku = (-cf.LookVector * POZIOM).Unit
		local praw = (-ku):Cross(Y)
		local d = if GOL then 15.4 else 12.6 -- po obronie bliżej: paszcza z lawy zostaje na boisku i zasłoniłaby braci
		local przod = (ku + praw * 0.26).Unit
		Kot.SCENA = { cf.Position * POZIOM - ku * d - praw * (0.47 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
	end
	return cf
end

---------------------------------------------------------------- odcinki: kostka rozciągnięta między dwoma punktami
local Odc = {}
Odc.__index = Odc
local function noweOdcinki(dom, n, barwy, mat, nazwa)
	local s = setmetatable({ cz = {}, nr = 0, n = n }, Odc)
	for i = 1, n do
		local m = L.kopia("kostka", dom)
		m.Name, m.Material, m.Color = nazwa, mat, barwy[(i - 1) % #barwy + 1]
		s.cz[i] = { m = m, wl = false }
	end
	return s
end
function Odc:zacznij() self.nr = 0 end
local OMIJA = 2.25 -- promień kuli wokół szyi i pyszczka bramkarza, do której nitka nie wchodzi
function Odc:daj(p, q, g, h, gora) -- p, q już na boisku; g grubość, h szerokość (deseczka)
	local o = self.omija
	if o then -- odcinek przechodzi przez kulę: rysuje się tylko to, co wystaje, jakby nitka szła za głową
		local d, c = q - p, p - o
		local a, b = d:Dot(d), c:Dot(d)
		local delta = b * b - a * (c:Dot(c) - OMIJA * OMIJA)
		if a > 1e-6 and delta > 0 then
			local w = sqrt(delta)
			local x0, x1 = (-b - w) / a, (-b + w) / a
			if x0 < 1 and x1 > 0 then
				if x0 > 0 then self:_kostka(p, p + d * x0, g, h, gora) end
				if x1 < 1 then self:_kostka(p + d * x1, q, g, h, gora) end
				return
			end
		end
	end
	self:_kostka(p, q, g, h, gora)
end
function Odc:_kostka(p, q, g, h, gora)
	local d = q - p
	local dl = d.Magnitude
	if g < 0.02 or dl < 0.01 or self.nr >= self.n then return end
	self.nr += 1
	local x = self.cz[self.nr]
	if not x.wl then
		x.wl = true
		x.m.Transparency = 0
	end
	x.m.Size = V3(h or g, g, dl + 0.6 * g)
	local e = d / dl
	gora = gora or Y
	L.stan(x.m, CFrame.lookAlong((p + q) / 2, e, if abs(e:Dot(gora)) > 0.97 then (if abs(e.X) < 0.9 then Vector3.xAxis else Vector3.zAxis) else gora))
end
function Odc:skoncz()
	for i = self.nr + 1, self.n do
		local x = self.cz[i]
		if x.wl then
			x.wl = false
			x.m.Transparency = 1
		end
	end
end
function Odc:schowaj() self.nr = 0 self:skoncz() end
-- łamana: pkt[1..n]; widać część od `a` do `b` (0–1 długości), g: grubość albo funkcja(udział)
function Odc:linia(pkt, a, b, g)
	if b - a < 0.004 then return end
	local s, dl = 0, 0
	for i = 2, #pkt do dl += (pkt[i] - pkt[i - 1]).Magnitude end
	if dl < 0.01 then return end
	for i = 2, #pkt do
		local p, q = pkt[i - 1], pkt[i]
		local l = (q - p).Magnitude / dl
		if l > 0 then
			local x0, x1 = max(0, (a - s) / l), min(1, (b - s) / l)
			if x1 > x0 then self:daj(p:Lerp(q, x0), p:Lerp(q, x1), if type(g) == "function" then g(s + l * (x0 + x1) / 2) else g) end
		end
		s += l
	end
end

---------------------------------------------------------------- budowa
local N = #DaneK.szal - 1 -- członów szalika
local LITERY_R = { RGB(255, 236, 232), RGB(255, 74, 84), RGB(196, 14, 40), RGB(120, 6, 30), RGB(40, 6, 22) }
local LITERY_T = { RGB(255, 255, 255), RGB(150, 214, 255), RGB(214, 24, 48), RGB(120, 6, 30), RGB(16, 14, 34) }
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.brat = Kot.nowy(dom, Kot.SKALA * Plan.SKALA.czarny, nil, DaneB)
	s.brat:ustaw_miejsce(U.O, U.F, U.R)
	if sc.bramkarz then for _, c in sc.bramkarz.cz do if c.k == "Head" then s.glowaBr = c.m end end end -- ostatni wpis to prawdziwa głowa: jej środek leży w stawie szyi
	s.szal = noweOdcinki(dom, N, { CZERW, BORDO }, Enum.Material.SmoothPlastic, "Szalik")
	s.nic = noweOdcinki(dom, 96, { L.E(NIC), L.E(NIC2) }, Enum.Material.Neon, "Nitka")
	s.kol = noweOdcinki(dom, 16, { L.E(RGB(150, 10, 40)) }, Enum.Material.Neon, "Kolyska") -- osiem nitek, a każda może się urwać przy głowie bramkarza na dwa kawałki
	s.mrok = Mix.roj(dom, 40, MROK, { obr = OS })
	for i, c in MROK do s.mrok.barwy[i] = c end
	for _, x in s.mrok.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.roj = Mix.roj(dom, 44, ISKRY, { obr = OS })
	if not GOL then s.motek = Mix.rzezba(dom, DaneM) end
	s.slowa = {}
	for i, w in { { "RED!!", LITERY_R }, { "THREAD!!", LITERY_T } } do
		local m, sz = Napisy.slowo(w[1], w[2], { gesto = 2, wypustki = true })
		m.Name, m.Transparency, m.Parent = "Okrzyk", 1, dom
		s.slowa[i] = { m = m, b = m.Size, sz = sz, wl = false }
	end
	local c = Instance.new("Part") -- miękki cień brata, taki jak u kotka (init.luau)
	c.Name, c.Shape, c.Size, c.Color, c.Material, c.Transparency = "CienBrata", Enum.PartType.Cylinder, V3(0.04, 3.4, 3.4), RGB(20, 22, 60), Enum.Material.SmoothPlastic, 1
	c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow, c.Parent = true, false, false, false, false, dom
	s.cien = c
	return s
end
function M:schowaj()
	for _, x in { self.szal, self.nic, self.kol, self.mrok, self.roj } do x:schowaj() end
	for _, c in self.brat.cz do c.m.Transparency = 1 end
	for _, c in self.brat.cs do c.wid = false end
	self.bratWid = false
	if self.motek then self.motek:schowaj() end
	for _, x in self.slowa do x.wl, x.m.Transparency = false, 1 end
	self.cien.Transparency = 1
end

---------------------------------------------------------------- szalik: N członów od łap kotka do łap brata
local function wzdluz(a, b, luz, t, faza) -- punkty od a do b; luz: ile studów szalika zostało do rozłożenia (fałdy)
	local w, d = {}, b - a
	local e = if d.Magnitude > 0.05 then d.Unit else KIER
	local gora = Y - e * Y:Dot(e)
	gora = if gora.Magnitude > 0.05 then gora.Unit else KIER
	local bok = e:Cross(gora)
	for i = 0, N do
		local u = i / N
		local k = sin(pi * u)
		w[i + 1] = a + d * u + (gora * (cos(i * 2.4 + faza) * luz * 0.16) + bok * (sin(i * 1.7 + t * 7 + faza) * luz * 0.13)) * min(1, 2.2 * k) - Y * (luz * 0.22 * k)
	end
	return w
end
local function mieszaj(a, b, x, rozrzut) -- każdy punkt rusza trochę później niż poprzedni
	local w = {}
	for i = 1, N + 1 do
		local u = clamp(x * (1 + rozrzut) - rozrzut * (i - 1) / N, 0, 1)
		w[i] = a[i]:Lerp(b[i], u * u * (3 - 2 * u))
	end
	return w
end
-- iskra (świecąca kostka) już na boisku: roj sam przelicza punkty ze sceny, więc kostki czekają w kolejce i rysują się razem w L.naBoisku
function M:_iskra(p, bok, ton, obr) table.insert(self.iskry, { p, bok, ton, obr }) end
local PUSZCZA = Plan.RZUT + 0.09 -- łapa jest już przed głową: wolny koniec leci w ciemność
function M:_szalik(t, lapyK, lapyB)
	-- Szalik jest zawsze w łapach, nigdy na szyi ani przed buzią (pilnuje tego tor_test.py). Przy rzucie i kopnięciu trzyma go tylko łapa wysunięta do przodu:
	-- środek między łapami wypada wtedy w piersi.
	local jedna = gladko(3.16, 3.40, t)
	local sr = ((lapyK[1] + lapyK[2]) / 2):Lerp(lapyK[1], max(jedna, 1 - gladko(0.86, 1.02, t)))
	local sb = ((lapyB[1] + lapyB[2]) / 2):Lerp(lapyB[2], jedna)
	local pkt
	if t < Plan.NAPIETY then
		pkt = {}
		local tyl = gladko(0.10, 0.40, t) -- zwisa z prawej łapy, a przy zamachu wlecze się za nią, z boku kotka
		for j = 0, N do
			local p = lapyK[1] + (Y * -0.30 + PRAWO * (0.06 + 0.12 * tyl) - KIER * (0.05 + 0.15 * tyl)) * j + (PRAWO * sin(j * 1.1 - t * 22) + Y * 0.5 * cos(j * 0.9 - t * 19)) * (0.045 * j)
			pkt[j + 1] = V3(p.X, max(0.16, p.Y), p.Z)
		end
		if t > PUSZCZA then
			local x = udzial(PUSZCZA, Plan.NAPIETY, t)
			local glowa = lapyK[1]:Lerp(sb, wyjscie(x, 1.7)) + Y * (2.6 * sin(pi * x) * (1 - 0.3 * x))
			pkt = mieszaj(pkt, wzdluz(sr, glowa, mix(1.7, 0.05, x), t, 0), udzial(PUSZCZA, PUSZCZA + 0.10, t), 0)
		end
	elseif t < 2.97 then
		local e = t - Plan.NAPIETY
		pkt = wzdluz(sr, sb, 0.10 + 0.5 * exp(-16 * e) * abs(cos(40 * e)) + 0.9 * gladko(1.98, 2.06, t) * (1 - gladko(2.06, 2.20, t)), t, 0)
	elseif t < KOP then -- leży nisko za piłką, a potem naciąga się jak trampolina
		local srodek = L.P(V3(B0.X, 0, B0.Z))
		local nisko = gladko(2.97, 3.06, t) * (1 - gladko(3.09, 3.13, t))
		local wys = klucze({ { 2.97, 0.16 }, { 3.09, 0.16 }, { 3.18, 1.75 }, { 3.30, 2.05 }, { 3.50, 1.2 }, { 4, 0.6 } }, t, 2)
		pkt = {}
		for i = 0, N do
			local u = i / N
			local pr = sr:Lerp(sb, u)
			local k = max(0, 1 - ((u - 0.5) / 0.30) ^ 2)
			pkt[i + 1] = pr:Lerp(V3(mix(pr.X, srodek.X, 0.9), wys, mix(pr.Z, srodek.Z, 0.9)) - KIER * (0.1 + 0.9 * (1 - nisko) * gladko(3.12, 3.3, t)), k * gladko(2.97, 3.05, t))
		end
	elseif t < 4.55 then -- pęka na dwie połówki, z każdej wychodzi nitka do piłki
		local b = L.P(M.pilka(t))
		pkt = {}
		for i = 0, N do
			local lewa = i > N / 2
			local od = if lewa then sb else sr
			local j = if lewa then N - i else i
			local d = b - od
			local dl = min(0.42, d.Magnitude / (N / 2 + 1))
			pkt[i + 1] = od + d.Unit * (j * dl) + Y * (0.10 * sin(j * 1.3 - t * 16) * j / 4 - 0.02 * j * j * gladko(3.9, 4.3, t))
		end
		self.konce = { pkt[N // 2 + 1], pkt[N // 2 + 2] }
	end
	if not pkt then return nil end
	self.szal:zacznij()
	for i = 1, N do
		if not (t >= KOP and i == N // 2 + 1) then self.szal:daj(pkt[i], pkt[i + 1], 0.24, 0.54 * (if t < 0.3 then 1 else 0.94)) end
	end
	return pkt
end

---------------------------------------------------------------- głowa kota z nitki: punkty w układzie głowy (nos = piłka = zero), prawa połowa; lewa to lustro
local OBRYS = { { 0, -0.66 }, { 0.44, -0.64 }, { 0.84, -0.36 }, { 1.00, 0.06 }, { 0.94, 0.52 }, { 1.02, 1.26 }, { 0.48, 0.90 }, { 0, 0.84 } }
local PYSK = { { 0, -0.20 }, { 0, -0.34 }, { 0.17, -0.45 }, { 0.34, -0.36 } }
local WASY = { { { 0.60, -0.10 }, { 1.34, 0.02 } }, { { 0.58, -0.24 }, { 1.30, -0.32 } } }
-- „kocia kołyska”: nitki rozpięte między punktami obrysu (numery z OBRYS, minus: lewa połowa), cieńsze i ciemniejsze niż obrys
local KOLYSKA = { { 6, -4 }, { -6, 4 }, { 7, -2 }, { -7, 2 }, { 3, -5 }, { -3, 5 }, { 7, -7 }, { 4, -4 } }
local OKO_K, OKO_B = {}, { { 0.24, 0.24 }, { 0.44, 0.24 }, { 0.68, 0.44 }, { 0.46, 0.42 }, { 0.24, 0.24 } } -- kotek ma okrągłe, brat skośne jak u wilka
for i = 0, 8 do OKO_K[i + 1] = { -0.45 + 0.16 * cos(i / 8 * TAU), 0.33 + 0.20 * sin(i / 8 * TAU) } end
M.OBRYS = OBRYS
-- jak szeroka i gdzie jest głowa: { czas, pół szerokości, ile narysowane 0–1 }
local ROZMIAR = { { Plan.SPLATA, 1.2 }, { 4.35, 3.6 }, { Plan.GLOWA, 4.7 }, { KON, 5.2 }, { KON + 0.10, 4.2 }, { KON + 0.4, 5.0 }, { PEK, 5.1 }, { 10.62, 4.2 }, { PCHA, 6.4 }, { PCHA + 0.4, 7 } }
function M:_glowa(t, b)
	if t < Plan.SPLATA or t > PCHA + 0.5 then return end
	local z = zryw(t)
	local W = klucze(ROZMIAR, t, 2) * (1 + 0.10 * z)
	local rys = udzial(Plan.SPLATA, Plan.GLOWA, t)
	local g = 0.32 * gladko(Plan.SPLATA, Plan.SPLATA + 0.1, t)
	-- płaszczyzna głowy: między kierunkiem lotu a kierunkiem kamery przy bramce, żeby twarz była czytelna z każdego miejsca
	local przod = (KIER:Lerp(WIDOK, 0.35 + 0.35 * gladko(4.2, 5.0, t))).Unit
	local uk = CFrame.lookAlong(b, przod)
	local faluje = 0.05 * W * (1 - 0.6 * z)
	local pada = 0 -- (obrona) nitka mięknie i opada
	if not GOL and t > PEK then pada = udzial(PEK + 0.10, PCHA + 0.4, t) end
	local zanika = if GOL then 1 - gladko(PCHA + 0.02, PCHA + 0.32, t) else 1 - gladko(PCHA + 0.1, PCHA + 0.5, t)
	g *= zanika
	local function pt(q, s, i)
		local x, y = q[1] * s, q[2]
		local p = uk * V3(x * W + faluje * sin(t * 9 + i * 1.7) * 0.3, y * W + 0.55 + faluje * cos(t * 8 + i * 2.1) * 0.3, 0.30 * W * (abs(x) - 0.2) * (1 - z * 0.5))
		if pada > 0 then
			local op = clamp(pada * 1.7 - 0.5 * los(i, 3), 0, 1)
			p = V3(p.X, max(0.18, p.Y - 14 * op * op), p.Z)
		end
		return p
	end
	local function kresl(tab, s, od, do_, gr, nr)
		local p = {}
		for i, q in tab do p[i] = pt(q, s, i + nr) end
		self.nic:linia(p, od, do_, gr)
	end
	for _, s in { 1, -1 } do
		kresl(OBRYS, s, 0, gladko(0.05, 0.85, rys), g, 0)
		kresl(PYSK, s, 0, gladko(0.0, 0.3, rys), g * 0.8, 20)
		for j, w in WASY do kresl(w, s, 0, gladko(0.7 + 0.1 * j, 1, rys), g * 0.6, 30 + j) end
	end
	for j, k in KOLYSKA do
		local x = gladko(0.25 + 0.07 * j, 0.55 + 0.07 * j, rys)
		if x > 0.02 then
			local function rog(n) return pt(OBRYS[abs(n)], if n > 0 then 1 else -1, abs(n)) end
			local p, q = rog(k[1]), rog(k[2])
			self.kol:daj(p, p:Lerp(q, x), g * 0.34)
		end
	end
	kresl(OKO_K, 1, 0, gladko(0.55, 0.9, rys), g * 0.9, 40)
	kresl(OKO_B, 1, 0, gladko(0.60, 0.95, rys), g * 0.9, 50)
	-- źrenice: ciepły blask kotka, lód brata
	local x = gladko(0.8, 1, rys) * zanika * (1 - pada)
	for _, o in { { -0.45, 0.33 - 0.03 * z, V3(0.17, 0.25, 0.06), 6 }, { 0.47, 0.34, V3(0.12, 0.13, 0.06), 5 } } do
		local p = pt(o, 1, 60)
		local y = if self.nic.omija then x * gladko(OMIJA, OMIJA + 0.7, (p - self.nic.omija).Magnitude) else x
		if y > 0.05 then self:_iskra(p, o[3] * W * y, o[4], uk.Rotation) end
	end
end
-- młot: za kotkiem zostaje czerwony krąg
function M:_krag(t)
	if t < 2.16 or t > 2.97 then return end
	local pkt, g = {}, 0.30 * gladko(2.16, 2.36, t) * (1 - gladko(2.80, 2.97, t))
	for i = 0, 14 do
		local p, a = Plan.mlot(max(Plan.MLOT, t - 0.035 * i)) -- ślad ciągnie się za ogonem kotka, z dala od szyi
		pkt[i + 1] = zPlanu(p + V3(0.8 * sin(rad(a)), 0.9 + 0.12 * sin(i * 1.3 + t * 20), -0.8 * cos(rad(a))))
	end
	self.nic:linia(pkt, 0, 1, function(u) return g * (1 - 0.7 * u) end)
end
-- dwie nitki za piłką: skręcone jak sznurek, dalej rozchodzą się do braci
function M:_smuga(t, b)
	if t < KOP or t > KON + 0.35 then return end
	local gr = 0.24 * (1 - gladko(KON - 0.05, KON + 0.35, t))
	local ile = 13
	local bok = PRAWO
	local koniec = KOP + 0.22 * gladko(3.80, 3.98, t) -- końce nitek odrywają się od połówek szalika i odlatują sprzed braci, zanim wylądują
	for z = 1, -1, -2 do
		local pkt = {}
		for i = 0, ile do
			local u = i / ile
			local tt = max(koniec, t - 0.62 * u ^ 1.2 * min(1, (t - KOP) / 0.5))
			local p = L.P(lot(tt))
			local fi = t * 11 - i * 0.85 + (if z > 0 then 0 else pi)
			local r = (0.15 + 0.85 * sin(pi * min(1, u * 1.25))) * (1 - 0.6 * u)
			local rozchodzi = z * 1.7 * gladko(0.5, 1, u) * (1 - gladko(3.9, 4.3, t))
			pkt[i + 1] = p + bok * (cos(fi) * r + rozchodzi) + Y * (sin(fi) * r)
		end
		if self.konce and t < 4.2 then -- nitka wychodzi z połówki szalika
			local k = self.konce[if z > 0 then 1 else 2]
			local x = 1 - gladko(3.86, 4.02, t)
			for i = 0, ile do
				local u = i / ile
				pkt[i + 1] = pkt[i + 1]:Lerp(b:Lerp(k, u), x)
			end
		end
		self.nic:linia(pkt, 0, 1, function(u) return gr * (1 - 0.55 * u) end)
	end
end
-- siłowanie: dwie napięte nitki od policzków głowy do braci (za kadrem), drgają przy każdym pociągnięciu
function M:_napiecie(t, b)
	local x = gladko(KON + 0.1, KON + 0.5, t) * (1 - gladko(PEK + 0.1, PEK + 0.45, t))
	if x < 0.02 then return end
	local W = 5.0 * (1 + 0.10 * zryw(t))
	local przod = (KIER:Lerp(WIDOK, 0.70)).Unit
	local uk = CFrame.lookAlong(b, przod)
	for z = 1, -1, -2 do
		local p = uk * V3(z * 1.0 * W, 0.06 * W + 0.55, 0.24 * W)
		local q = uk * V3(z * 13, 1.5, 12)
		local pkt = {}
		for i = 0, 5 do
			local u = i / 5
			pkt[i + 1] = p:Lerp(q, u * x) + Y * (sin(pi * u) * (0.10 + 0.35 * zryw(t)) * sin(t * 46 + i))
		end
		self.nic:linia(pkt, 0, 1, 0.22)
	end
end

---------------------------------------------------------------- gol: bramka jak paczka
local SZER, WYSB = 8, 7.4 -- połowa szerokości i wysokość bramki
local PAS = 0.86 * WYSB -- pozioma wstążka: nad głową bramkarza, który siedzi albo stoi w bramce
local OWIJKI = {}
do
	for i = 1, 6 do table.insert(OWIJKI, { SZER, 0.7 + 1.15 * (i - 1), false }) end
	for i = 1, 6 do table.insert(OWIJKI, { SZER - 0.9 - 1.15 * (i - 1), WYSB, true }) end
end
function M:_paczka(t)
	if not GOL or t < Plan.OWIJA then return end
	local zn = 1 - gladko(14.1, 14.5, t)
	if zn < 0.02 then return end
	for z = 1, -1, -2 do
		for i, w in OWIJKI do
			local x = sprezyscie(udzial(Plan.OWIJA + 0.022 * i, Plan.OWIJA + 0.022 * i + 0.16, t)) * zn
			if x > 0.03 then
				local p = BRAMA * V3(z * w[1], w[2], 0)
				local os = if w[3] then (BX * z + Y * 0.55).Unit else (Y + BX * (z * 0.55)).Unit -- ukos paska
				local wzd = if w[3] then (Y * 1 - BX * (z * 0.55)).Unit else (BX - Y * (z * 0.55)).Unit
				local h = 0.50 * x
				self.nic:daj(p - wzd * h, p + wzd * h, 0.98 * x, 0.30 * x, os)
			end
		end
	end
	-- kokarda na środku poprzeczki: dwie pętle ze schodków, węzeł i dwa końce
	local x = sprezyscie(udzial(Plan.KOKARDA, Plan.KOKARDA + 0.26, t)) * zn
	if x > 0.03 then
		local sr = BRAMA * CF(0, WYSB + 0.55, 0.85)
		local dol = sprezyscie(udzial(Plan.KOKARDA + 0.02, Plan.KOKARDA + 0.20, t)) * zn -- wstążki na krzyż, jak na prezencie: pion spod kokardy i poziom od słupka do słupka
		self.nic:daj(BRAMA * V3(0, WYSB, 0.1), BRAMA * V3(0, WYSB * (1 - dol), 0.1), 0.20, 0.62, BZ)
		for z = 1, -1, -2 do self.nic:daj(BRAMA * V3(z * SZER, PAS, 0.1), BRAMA * V3(z * SZER * (1 - dol), PAS, 0.1), 0.20, 0.62, BZ) end
		local o = 0.04 * sin(t * 5)
		local function q(a, d) return sr * V3(a * x, d * x, 0) end
		for z = 1, -1, -2 do
			local P1 = { q(0.3 * z, 0.15), q(2.2 * z, 2.0 + o), q(3.6 * z, 1.9 + o), q(3.8 * z, -0.5 + o), q(2.5 * z, -1.1 + o), q(0.3 * z, -0.15) }
			for i = 2, 6 do self.nic:daj(P1[i - 1], P1[i], 0.62 * x, 0.95 * x, BZ) end
			self.nic:daj(q(0.3 * z, -0.3), q(1.2 * z, -2.0 - o), 0.52 * x, 0.9 * x, BZ)
			self.nic:daj(q(1.2 * z, -2.0 - o), q(2.0 * z, -3.3 - 2 * o), 0.52 * x, 0.9 * x, BZ)
		end
		self:_iskra(sr.Position + BZ * 0.2, V3(1.5, 1.4, 1.1) * x, 2, BRAMA.Rotation)
	end
end

-- obrona: motek toczy się przed kamerę, a za nim ciągnie się koniec nitki
function M:_motek(t)
	if GOL then return end
	local s, x = Kot.SCENA, gladko(Plan.FINAL_OD - 0.05, Plan.FINAL_OD + 0.1, t) * (1 - gladko(Plan.DO - 0.35, Plan.DO, t))
	if not s or x < 0.03 then return self.motek:schowaj() end
	local p, a = Plan.motek(t)
	local baza = CFrame.fromMatrix(s[1], s[3], Y)
	L.naBoisku(function() self.motek:ustaw(baza * CF(p) * KAT(0, 0.5, a), x) end)
	local pkt = {}
	for i = 0, 9 do
		local u = i / 9
		pkt[i + 1] = baza * V3(p.X + 0.9 + 9 * u, 0.12 + 0.5 * (1 - u) ^ 3, p.Z + 0.7 * sin(u * 7) * u)
	end
	self.nic:linia(pkt, 0, 1, 0.16 * x)
end

---------------------------------------------------------------- ciemność, z której wychodzi brat
-- ściana ciemności i oczy stoją między kotkiem a kamerą, żeby oczy było widać wprost
function M:_mrok(t)
	if t < 0.24 or t > 2.42 then return self.mrok:schowaj() end
	local w = zPlanu(Plan.BRAT)
	local przod = CFrame.lookAlong(ZERO, ((zPlanu(Plan.BRAT + MROK_PLAN) - w) * POZIOM).Unit)
	L.naBoisku(function() self:_mrokRysuj(t, w, przod) end)
end
function M:_mrokRysuj(t, w, przod)
	self.mrok:zacznij()
	self.mrok:grupa(w, przod)
	local peka = udzial(Plan.SZARPIE, 2.40, t)
	for i = 1, 40 do
		local kol, wrs = (i - 1) % 5, (i - 1) // 5 -- 5 kolumn, 8 rzędów
		local x, y = (kol - 2) * 1.28, 0.55 + wrs * 0.98
		local brzeg = max(abs(x) / 3.1, (y - 1) / 6.8)
		local gl = if y < 3.0 then 0.9 else 0.30 -- ściana stoi tuż za oczami
		local rosnie = sprezyscie(udzial(0.24 + 0.045 * wrs + 0.03 * abs(kol - 2), 0.50 + 0.045 * wrs + 0.03 * abs(kol - 2), t))
		local oddech = 1 + 0.07 * sin(t * 8 + i * 1.9)
		local bok = 1.42 * rosnie * oddech * (1 - 0.22 * brzeg) * (1 - peka) ^ 1.4
		if bok > 0.04 then
			local p = V3(x * (1 + 0.8 * peka), y + 0.6 * peka, -gl - 1.2 * peka * (0.5 + los(i, 1)))
			self.mrok:kostka(w + przod * p, bok, 1 + (if brzeg > 0.80 then 2 elseif brzeg > 0.55 then 1 else 0))
		end
	end
	self.mrok:skoncz()
end

---------------------------------------------------------------- okrzyki z klocków
function M:_slowo(i, t, od, do_, p, wys, drzy)
	local s = self.slowa[i]
	local x = if t < od or t > do_ then 0 else sprezyscie(udzial(od, od + 0.22, t)) * (1 - gladko(do_ - 0.16, do_, t))
	local jest = x > 0.03
	if s.wl ~= jest then
		s.wl = jest
		s.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	local e = t - od
	local dr = drzy * exp(-5 * e)
	s.m.Size = s.b * (wys * x)
	s.m.CFrame = CF(p) * self.doKam * CF(dr * sin(t * 71), dr * cos(t * 63), 0) * KAT(0, 0, rad(-4 + 2 * sin(t * 20) * exp(-4 * e)))
end

---------------------------------------------------------------- jedna chwila
function M:sila(t) return max(0.7 * gladko(KOP - 0.04, KOP, t) * (1 - gladko(KOP + 0.1, KOP + 0.6, t)), 0.5 * zryw(t), if GOL then gladko(PCHA - 0.1, PCHA, t) * (1 - gladko(TE, TE + 0.8, t)) else 0) end
function M:ustaw(t, r)
	local kot, brat = self.sc.kot, self.brat
	local widac = t > Plan.SZARPIE and t < 4.7 or t > Plan.FINAL_OD and t < Plan.DO -- wcześniej nie ma go wcale: zjawia się dopiero w ciemności
	if self.bratWid ~= widac then
		self.bratWid = widac
		for _, c in brat.cz do if not c.n then c.m.Transparency = if widac then 0 else 1 end end
		self.cien.Transparency = if widac then 0.62 else 1
	end
	local wMroku = t > Plan.OCZY - 0.1 and t <= Plan.SZARPIE -- w ciemności widać tylko oczy
	if widac or wMroku then brat:ustaw(t) else brat:_mina("brak", nil, false) end
	if wMroku then -- same oczy, większe niż naprawdę, tuż przed ścianą
		brat:_mina(brat.oczyT, nil, false)
		local c = brat.cs[brat.oczyT]
		if c then
			local x = 2.3 * sprezyscie(udzial(Plan.OCZY, Plan.OCZY + 0.16, t))
			c.m.Size = c.b * (brat.k * max(0.05, x))
			local w = zPlanu(Plan.BRAT)
			c.m.CFrame = CFrame.lookAlong(L.P(brat.glowa.Position), (zPlanu(Plan.BRAT + MROK_PLAN) - w) * POZIOM) * CF(0, 0.87 * brat.k * (1 - x), 0.84 * brat.k * (x - 1)) -- od razu na boisku: dalej od strzelca układ sceny się rozciąga
		end
		self.duze = true
	elseif self.duze then
		self.duze = false
		for _, c in brat.cs do c.m.Size = c.b * brat.k end
	end
	-- wyblakły szalik brata czerwienieje, gdy dojdzie do niego szew
	brat:barwaSzalika(WYBLAKLY:Lerp(CZERW, gladko(2.20, 2.62, t)))
	if widac then
		brat:_widac("Szal", true)
		local q
		for _, c in brat.cz do if c.k == "LowerTorso" then q = c.m.Position end end
		local g = 3.7 / (1 + 0.12 * max(0, q.Y - 1.5))
		self.cien.Size, self.cien.CFrame = V3(0.04, g, g), CF(q.X, 0.068, q.Z) * KAT(0, 0, pi / 2)
	end
	local b = L.P(r.p)
	local kam = L.gdzieKamera()
	self.doKam = CFrame.lookAlong(ZERO, -((kam - (if t < 3.0 then zPlanu(Plan.KOTEK) else b)) * V3(1, 0.4, 1)).Unit) -- +Z patrzy w kamerę
	local prawoK = self.doKam.RightVector
	local function lapy(k, sc)
		if sc then return k.lapy end
		return { L.P(k.lapy[1]), L.P(k.lapy[2]) }
	end
	local lk = lapy(kot, t > Plan.FINAL_OD and t < Plan.DO)
	local lb = if widac then lapy(brat, t > Plan.FINAL_OD and t < Plan.DO) else { zPlanu(Plan.BRAT + V3(0.3, 2.6, 1.1)), zPlanu(Plan.BRAT + V3(-0.3, 2.6, 1.1)) }
	self.konce = nil
	local glowaK, glowaB = L.P(kot.glowa.Position), if widac then L.P(brat.glowa.Position) else ZERO
	self:_mrok(t)
	self.iskry = {}
	local gb = self.glowaBr
	self.nic.omija = if gb then gb.CFrame * (V3(0, 0.40, -0.42) * Kot.SKALA) else nil -- środek między szyją a pyszczkiem
	self.kol.omija = self.nic.omija
	self.nic:zacznij()
	self.kol:zacznij()
	local pkt = self:_szalik(t, lk, lb)
	if pkt then self.szal:skoncz() else self.szal:schowaj() end
	if pkt and t > 2.02 and t < 2.7 then -- szew: iskry biegną po szaliku do brata
		for i = 1, 5 do
			local u = udzial(2.02, 2.62, t) * 1.25 - 0.06 * i
			if u > 0 and u < 1 then
				local j = u * N + 1
				self:_iskra(pkt[j // 1]:Lerp(pkt[min(N + 1, j // 1 + 1)], j % 1) + Y * 0.12, 0.44 - 0.05 * i, min(4, i))
			end
		end
	end
	local e = (t - KOP) / 0.5
	local srKop = L.P(KOPNIETA)
	self:_krag(t)
	self:_smuga(t, b)
	self:_glowa(t, b)
	self:_napiecie(t, b)
	self:_paczka(t)
	self:_motek(t)
	self.nic:skoncz()
	self.kol:skoncz()
	L.naBoisku(function()
		self.roj:zacznij()
		for _, w in self.iskry do
			self.roj:grupa(w[1], w[4])
			self.roj:kostka(w[1], w[2], w[3])
		end
		if e > 0 and e < 1 then -- kopnięcie: kostki rozchodzą się w kwadratowym pierścieniu
			Mix.pierscien(self.roj, 16, CFrame.lookAlong(srKop, KIER) * KAT(pi / 2, 0, 0), mix(0.8, 4.6, wyjscie(e, 2)), 0.62 * (1 - e ^ 2), function(_, i) return 1 + i % 3 end, { kat = 6 })
		end
		self.roj:skoncz()
	end)
	self:_slowo(1, t, Plan.KRZYK, 1.92, zPlanu(Plan.KOTEK) - prawoK * 0.9 + Y * 7.6, 1.7, 0.25)
	-- „THREAD!!” stoi nad braćmi, a po cięciu leci razem z piłką, zawsze tak samo daleko od kamery
	local x = gladko(CIECIE2 + 0.1, 4.3, t)
	self:_slowo(2, t, KOP - 0.05, 4.44, if t < CIECIE2 then glowaB:Lerp(glowaK, 0.42) + Y * 4.2 else b + Y * (3.9 + 1.2 * x) - prawoK * 0.6, 1.5, 0.35)
end
return M
