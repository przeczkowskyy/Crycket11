--!native
--!optimize 2
-- STRZAŁ „SHADOW SWARM”: kotek składa łapy w pieczęć, z murawy wychodzi pięć jego cieni. Cienie znikają, a kopnięta piłka idzie od jednego do drugiego zygzakiem, coraz szybciej:
-- następny cień zapala się tam, dokąd piłka właśnie leci, więc błysk prowadzi wzrok. Na końcu cała piątka staje wokół piłki i uderza naraz promieniami w gwiazdę.
-- Siłowanie: cienie dopychają piłkę promieniami. Gol: znikają, cisza, wracają w pełnym kole i biją największą gwiazdą; potem siadają na poprzeczce.
-- Obrona: cienie odlatują, siadają oszołomione i wsiąkają w swoje kałuże. Klony: Klon.luau i modele/skille/cien.py, reszta z kostek (Mix.luau). Umowa: KONTRAKT.md.
-- Wszystko oprócz toru piłki liczy się już na boisku (L.P), dlatego klony, promienie i błyski rysują się w L.naBoisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Klon = require(script.Parent.Klon)
local Bramka = require(script.Parent.Bramka)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 biel z liliowym, 2 jasny lila, 3 fiolet obrysu, 4 fiolet, 5 ciemny fiolet, 6 noc
local TONY = { RGB(248, 236, 255), RGB(222, 168, 255), RGB(186, 104, 255), RGB(134, 58, 232), RGB(84, 32, 168), RGB(38, 16, 88) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local N = 5 -- cieni
local PIECZEC, KRAG = 0.42, 0.56 -- kotek składa łapy, po murawie rozchodzi się krąg
local WYCHODZI = { 0.88, 1.06, 1.22, 1.36, 1.48 } -- cienie wstają z kałuż, coraz szybciej
local RAZEM = 1.92 -- wszystkie naraz krzyżują łapy
local ZNIKA = { 2.56, 2.64, 2.71, 2.77, 2.82 } -- i po kolei znikają w piłce
local PODANIE = { 3.48, 3.81, 4.07, 4.27, 4.43 } -- piłka trafia na łapę kolejnego cienia
local SKUPIA, BIJE = 4.57, 4.73 -- piłka zawisa, cienie wokół niej; uderzają
local ZNIK2, WRACAJA = PCHA - 0.56, PCHA - 0.30 -- (gol) znikają przed ostatnim ciosem i wracają w pełnym kole
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki: łamana między cieniami
-- część drogi, w prawo od linii strzału, wysokość
local PUNKTY = { { 0.17, -1.6, 6.9 }, { 0.35, 1.2, 1.5 }, { 0.51, -1.6, 7.4 }, { 0.65, 1.0, 1.6 }, { 0.76, -1.4, 7.0 } }
local SKUP = { 0.80, 0, 4.9 }
local function punkt(p) return V3(mix(B0.X, PK.X, p[1]), p[3], mix(B0.Z, PK.Z, p[1])) + R * p[2] end
local WEZLY, CZASY = { [0] = B0 }, { [0] = U1 }
for i, p in PUNKTY do WEZLY[i], CZASY[i] = punkt(p), PODANIE[i] end
WEZLY[N + 1], CZASY[N + 1] = punkt(SKUP), SKUPIA
local function wStrone(kier, h) return (kier * V3(1, h, 1)).Unit end -- ciało kopiącego jest bardziej pionowe niż lot piłki
local function lot(t)
	if t >= BIJE then
		local x = udzial(BIJE, KON, t)
		return WEZLY[N + 1]:Lerp(PK, x ^ 1.15) + Y * (0.35 * sin(pi * x))
	elseif t >= SKUPIA then
		return WEZLY[N + 1] + Y * (0.25 * sin(pi * udzial(SKUPIA, BIJE, t)))
	end
	for i = 1, N + 1 do
		if t < CZASY[i] then
			local x = udzial(CZASY[i - 1], CZASY[i], t)
			return WEZLY[i - 1]:Lerp(WEZLY[i], 1 - (1 - x) ^ 1.55) -- odbita rusza od razu, przy następnym cieniu na mgnienie zawisa
		end
	end
	return PK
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
local function zryw(t) -- 0–1: cienie dopychają mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)) + 0.10 * abs(sin(9 * (t - KRAG))) * gladko(KRAG, KRAG + 0.1, t) * (1 - gladko(1.4, 1.7, t)), B0.Z)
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
	then { { 0, 0 }, { U1, 0.6 }, { PODANIE[1], 5 }, { PODANIE[3], 11 }, { SKUPIA, 16 }, { BIJE, 16.4 }, { KON, 21 }, { PCHA, 22 }, { TE, 31 }, { TE + 0.25, 33 }, { TE + 1.4, 32 }, { TE + 2.3, 10 * pi }, { NIES0, 10 * pi }, { NIES1 + 0.1, 7 * pi }, { D, 7 * pi } }
	else { { 0, 0 }, { U1, 0.6 }, { PODANIE[1], 5 }, { PODANIE[3], 11 }, { SKUPIA, 16 }, { BIJE, 16.4 }, { KON, 21 }, { PCHA, 21.4 }, { Czas.LAP, 25 }, { Czas.RZUT, 25 }, { WRACA, 32 }, { 15.7, 11 * pi }, { D, 11 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { KRAG + 0.02, 0.07 }, { U1, 0.12 }, { BIJE, 0.30 }, { KON, 0.50 } }
for i, s in PODANIE do table.insert(M.WSTRZASY, { s, 0.05 + 0.02 * i }) end
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.08 }) end
for _, w in if GOL then { { PCHA, 0.55 }, { TE + 0.03, 0.40 } } else { { PCHA, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): w czasie podań jedzie obok piłki po gładkiej prostej, więc zygzak widać w całości i obraz się nie trzęsie
local G0, KIER, WIDOK
local JAZDA = { { U1 - 0.3, -0.10 }, { U1, 0.0 }, { PODANIE[1], 0.19 }, { PODANIE[2], 0.36 }, { PODANIE[3], 0.51 }, { PODANIE[4], 0.63 }, { SKUPIA, 0.80 }, { KON, 0.95 } }
function M.miejsce(G, kier)
	G0, KIER = G, kier
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
	-- pierwsze podanie wychodzi zza kotka zawsze w stronę, z której nie zasłania go ani on, ani plansza bramkarza
	WEZLY[1] = punkt({ PUNKTY[1][1], if kier:Dot(V3(-WIDOK.Z, 0, WIDOK.X)) > 0 then -1.4 else -3.8, PUNKTY[1][3] })
end
function M.ujecie(t, cf, pil, pol)
	if t > TE then -- (gol) trochę wyżej i dalej: na poprzeczce siedzą cienie
		local x = gladko(TE + 0.10, TE + 0.55, t) * (1 - gladko(13.1, 14.2, t))
		local tyl = -(cf.LookVector * POZIOM).Unit
		return CFrame.lookAt(cf.Position + tyl * (4.0 * x) + Y * (0.6 * x), cf.Position + cf.LookVector * 18 + Y * (2.3 * x))
	end
	local w = gladko(U1 - 0.05, U1 + 0.36, t) * (1 - gladko(PODANIE[4] - 0.05, SKUPIA + 0.02, t))
	if w < 1e-3 or not G0 then return cf end
	local Q = G0:Lerp(PK * POZIOM, klucze(JAZDA, t, 2))
	local v = KIER:Lerp(WIDOK, gladko(U1 - 0.1, PODANIE[2], t)).Unit
	local pr = V3(-v.Z, 0, v.X)
	local odl = 21.5
	local gdzie = -0.31 - 0.10 * math.clamp(KIER:Dot(pr) * 3, -1, 1) -- piłka w lewej części kadru, bo z prawej stoi plansza bramkarza; przed nią miejsce na następne podanie
	local cel = Q + Y * 4.9 - pr * (gdzie * pol * odl)
	local skad = cel - v * odl + Y * 2.4
	return CFrame.lookAt(cf.Position:Lerp(skad, w), (cf.Position + cf.LookVector * odl):Lerp(cel, w))
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, klony = {}, kaluze = {} }, M)
	local E = L.E
	local wzor = L.plaskorzezba(14, 1, function(x, y) -- kałuża cienia: jasny schodkowy brzeg, w środku noc
		local r = sqrt(x * x + y * y)
		if r > 1 then return nil end
		return E(if r > 0.80 then TONY[3] elseif r > 0.62 then TONY[5] else TONY[6]), 0.02
	end, { lezy = true, tyl = 0 })
	for i = 1, N do
		s.klony[i] = Klon.nowy(dom)
		local m = if i == 1 then wzor else wzor:Clone()
		m.Name, m.Transparency, m.Parent = "Kaluza", 1, dom
		s.kaluze[i] = { m = m, wl = false }
	end
	s.roj = Mix.roj(dom, 126, TONY, { obr = OS }) -- świeci: rdzenie promieni, pierścienie, iskry
	s.kl = Mix.roj(dom, 96, TONY, { obr = OS }) -- nie świeci: brzegi promieni, dym
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.gw = Mix.roj(dom, 10, { TONY[1], TONY[2] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(196, 130, 255), 22, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:_kaluza(i, p, r) self.kaluze[i].p, self.kaluze[i].r = p, r end
function M:_kaluzaRysuj(i)
	local k = self.kaluze[i]
	local r = k.r
	local jest = r > 0.1
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = V3(2 * r, 0.08, 2 * r)
	L.stan(k.m, CF(k.p.X, 0.05 + 0.006 * i, k.p.Z) * OS)
end
function M:schowaj()
	for _, r in { self.roj, self.kl, self.gw } do r:schowaj() end
	for i, k in self.klony do
		k:schowaj()
		self:_kaluza(i, ZERO, 0)
		self:_kaluzaRysuj(i)
	end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- kształty (punkty na boisku)
-- BŁYSK TELEPORTU: krzyżyk, pionowa kreska, kwadratowy pierścień i kłęby cienia, które zostają trochę dłużej
function M:_blysk(p, e, w, ziarno)
	if e < 0 or e > 0.42 then return end
	local a = e / 0.16
	if a < 1 then
		self.gw:grupa(p, self.doKam)
		self.gw:kostka(p, w * (2.6 - 1.7 * a) * min(1, 0.5 + 5 * a), 1)
		self.roj:grupa(p, self.doKam)
		self.roj:kostka(p, V3(0.34 * (1 - a), 2.2 + 5.6 * wyjscie(a, 2), 0.16) * w, 1)
	end
	local b = e / 0.30
	if b < 1 then
		Mix.pierscien(self.roj, if w < 1 then 6 else 8, CFrame.lookAlong(p, self.doKam.LookVector) * KAT(pi / 2, 0, 0), w * mix(0.5, 2.7, wyjscie(b, 2)), w * 0.62 * (1 - b ^ 2), function(_, i) return 2 + i % 2 end, { kat = 6 })
	end
	local c = e / 0.42
	self.kl:grupa(p)
	for i = 1, if w < 1 then 2 else 3 do
		local f = i * 2.4 + ziarno
		self.kl:kostka(p + (self.prawo * cos(f) + Y * (0.7 * sin(f) + 0.5 * c)) * (w * (0.5 + 1.2 * wyjscie(c, 2))), w * (0.9 - 0.12 * i) * min(1, c * 9) * (1 - c ^ 1.5), 3 + i % 3)
	end
end
-- PROMIEŃ z klocków od a do b: jasny świecący rdzeń, a pod nim ciemniejsza listwa; n par klocków, gr grubość
function M:_promien(a, b, n, gr, od, do_, t)
	if gr < 0.05 or do_ - od < 0.01 then return end
	local d = b - a
	if d.Magnitude < 0.05 then return end
	local obr = CFrame.lookAlong(ZERO, d, -self.wGlab) -- jasny wierzch klocków patrzy w kamerę
	local dol = obr.RightVector * (if obr.RightVector.Y > 0 then -1 else 1)
	local dl = d.Magnitude / n
	self.roj:grupa(a, obr)
	self.kl:grupa(a, obr)
	for i = 1, n do
		local x0, x1 = max(od, (i - 1) / n), min(do_, i / n)
		if x1 - x0 > 0.004 then
			local q, l = a + d * ((x0 + x1) / 2), (x1 - x0) * n * dl
			local g = gr * (if i % 2 == 0 then 1 else 0.86)
			self.roj:kostka(q, V3(g, g, l), if i % 2 == 0 then 2 else 1)
			self.kl:kostka(q + dol * (g * 0.62), V3(g * 0.8, g * 0.9, l * 0.98), if i % 2 == 0 then 3 else 4)
		end
	end
end
-- GWIAZDA: ramiona z klocków, grube przy piłce i cienkie na końcu; za piłką, więc piłka zostaje czarno-biała na jasnym tle
function M:_gwiazda(p, e, zyc, dl, gr, n, faza)
	if e < 0 or e > zyc then return end
	local x = e / zyc
	local rosnie, znika = wyjscie(min(1, e / 0.11), 3), 1 - gladko(0.30, 1, x)
	local c = p + self.wGlab * (RP + 0.5)
	for i = 1, n do
		local a = faza + i / n * TAU
		local r = self.prawo * cos(a) + self.gora * sin(a)
		local obr = CFrame.lookAlong(ZERO, r, -self.wGlab)
		local d = dl * (if i % 2 == 0 then 1 else 0.62) * rosnie * mix(0.8, 1.12, x)
		self.roj:grupa(c, obr)
		for j = 1, 3 do
			local s0, s1 = (j - 1) / 3, j / 3
			local od = max(d * mix(s0, 1, gladko(0.25, 1, x)), gr * (0.9 + 4.6 * x)) -- gaśnie od środka: dziura rośnie szybko i widać w niej piłkę, a ramiona lecą na zewnątrz
			local g = gr * ({ 1, 0.68, 0.36 })[j] * znika
			if g > 0.06 and d * s1 - od > 0.05 then self.roj:kostka(c + r * ((od + d * s1) / 2), V3(g, 0.35, d * s1 - od), ({ 1, 2, 3 })[j]) end
		end
	end
end
local function wokol(self, p, a, r) return p + (self.prawo * cos(a) + self.gora * sin(a)) * r end
-- cień kopie w punkt p z kierunku a (kąt na ekranie); r: jak daleko jest jego stopa
function M:_wGwiezdzie(i, p, a, r, skala, poza, t, oko)
	local st = wokol(self, p, a, r)
	local kier = (p - st).Unit
	local gora = Y - kier * kier.Y
	if gora.Magnitude < 0.5 then gora = gora + self.prawo * (if cos(a) > 0 then 1 else -1) end -- kopie prawie pionowo: głowa na zewnątrz
	gora = (gora - kier * gora:Dot(kier)).Unit
	local cf = Klon.kopie(st, kier, gora, skala, poza)
	poza.gy = Klon.zerka(cf, self.kam, 62)
	self.klony[i]:ustaw(cf, skala, poza, { t = t + i, wiatr = 0.9, oko = oko or 1 })
	return st
end

---------------------------------------------------------------- 1. PRZYGOTOWANIE: krąg na murawie, z kałuż wychodzą cienie
local STOJA = { { 4.6, -4.6 }, { 8.2, -1.2 }, { 8.4, 4.2 }, { 5.2, 8.2 }, { -0.4, 9.2 } } -- do przodu i w prawo od kotka przy starcie
local WIELKOSC = { 0.92, 1.12, 1.0, 0.92, 0.86 }
function M:_przygotowanie(t)
	if t > 3.3 then return end
	local C, obr = self.C, self.obr
	local fw, pr = obr * F, obr * R
	local x = udzial(KRAG, KRAG + 0.42, t)
	if x > 0 and t < 3.1 then
		local w = min(1, x * 5) * (1 - gladko(2.62, 2.95, t))
		local ro = mix(1.0, 6.2, wyjscie(x, 3)) * (1 - 0.86 * gladko(2.58, 2.92, t) ^ 1.4) -- na koniec krąg zaciska się na piłce
		local s = C:Lerp(self.B0 * POZIOM, gladko(2.5, 2.9, t))
		Mix.pierscien(self.kl, 36, CF(s.X, 0.14, s.Z) * obr * OS, ro, V3(1.05, 0.30, 1.05) * (0.95 * w), function(_, i) return ({ 3, 4, 3, 2 })[i % 4 + 1] end, { kat = 3, faza = 0.35 * t })
	end
	for i = 1, N do
		local p = C + fw * STOJA[i][1] + pr * STOJA[i][2]
		local t0, t1 = WYCHODZI[i], ZNIKA[i]
		self:_kaluza(i, p, 2.3 * WIELKOSC[i] * sprezyscie(udzial(t0 - 0.22, t0 + 0.05, t)) * (1 - gladko(t1, t1 + 0.16, t)))
		if t > t0 and t < t1 then
			local w = udzial(t0, t0 + 0.42, t)
			local s = WIELKOSC[i]
			local cel = self.kam * 0.35 + self.kotP * 0.65 -- patrzą na mistrza i trochę w kamerę
			local cf = CFrame.lookAlong(p + Y * (-7.0 * s * (1 - sprezyscie(w))), (cel - p) * POZIOM)
			local P = Klon.miedzy(Klon.POZY.WSTAJE, Klon.POZY.STOI, gladko(0.5, 1, w))
			P = Klon.miedzy(P, Klon.POZY.KRZYZ, sprezyscie(udzial(RAZEM, RAZEM + 0.22, t)))
			P = Klon.miedzy(P, Klon.POZY.SKOK, gladko(t1 - 0.22, t1 - 0.02, t))
			P.tp += 3 * sin(2.4 * t + i)
			self.klony[i]:ustaw(cf, s, P, { t = t + i, wiatr = 0.25 + 0.3 * gladko(t1 - 0.2, t1, t), oko = sprezyscie(udzial(t0 + 0.26, t0 + 0.44, t)) })
		end
		self:_blysk(p + Y * 3.0, t - t1, 1.15, i)
		if t > t0 and t < t0 + 0.7 then -- z kałuży wylatują kostki cienia
			local e = (t - t0) / 0.7
			self.kl:grupa(p)
			for j = 1, 5 do
				local f = j / 5 * TAU + i
				self.kl:kostka(p + V3(cos(f), 0, sin(f)) * (1.4 + 1.2 * e) + Y * (5.2 * e * (0.7 + 0.5 * los(j, i))), 0.62 * min(1, e * 8) * (1 - e ^ 2), 3 + j % 2)
			end
		end
		-- smuga cienia wpada w piłkę
		local q = udzial(t1 + 0.02, 2.98, t)
		if q > 0 and q < 1 then
			local cel = self.p
			self.roj:grupa(cel)
			for j = 1, 5 do
				local z = min(1, max(0, q * 1.5 - 0.11 * j)) ^ 1.6
				if z > 0 and z < 1 then self.roj:kostka((p + Y * 3):Lerp(cel, z) + Y * (1.6 * sin(pi * z)), 0.6 - 0.07 * j, 1 + j % 3) end
			end
		end
	end
	-- pojedyncze kostki unoszą się nad kręgiem
	if t > KRAG and t < 2.9 then
		local w = gladko(KRAG, 1.2, t) * (1 - gladko(2.6, 2.85, t))
		self.roj:grupa(C, obr * OS)
		for i = 1, 9 do
			local z = (t * 0.42 + los(i, 3)) % 1
			local a = i * 2.4
			self.roj:kostka(C + V3(cos(a), 0, sin(a)) * (4.5 + 3.5 * los(i, 5)) + Y * (0.5 + 8 * z), 0.44 * w * min(1, z * 6) * (1 - z ^ 3), 2 + i % 2)
		end
	end
end

---------------------------------------------------------------- 2. LOT: podania zygzakiem
function M:_podania(t)
	if t < U1 - 0.05 or t > KON + 0.4 then return end
	for i = 1, N do
		local ti = PODANIE[i]
		local t0 = max(U1 + 0.04, CZASY[i - 1] + 0.02) -- zapala się, gdy piłka rusza w jego stronę
		local t1 = ti + mix(0.17, 0.11, (i - 1) / (N - 1))
		local p = self.W[i]
		local kier = (self.W[i + 1] - p).Unit
		local SK = if i == 1 then 0.76 else 0.92 -- pierwszy stoi najbliżej kamery
		local kierC = wStrone(kier, if kier.Y > 0 then 0.25 else 0.7)
		local kop = Klon.kopie(p - kierC * (RP + 0.05) - Y * (if kier.Y > 0 then 0.35 else -0.35), kierC, (Y - kierC * kierC.Y).Unit, SK, Klon.POZY.KOP) -- w chwili kopnięcia stopa jest na piłce
		kop += self.wGlab * POZIOM * (if kier.Y > 0 then 2.4 else 0.6) -- odrobinę za piłką, żeby jej nie zasłonić
		if kier.Y > 0 then kop -= self.prawo * (1.5 * (if kier:Dot(self.prawo) > 0 then 1 else -1)) end
		if kier.Y > 0 then kop += Y * (0.1 - kop.Y) end -- dolne cienie stoją na murawie
		if t > t0 and t < t1 then
			local zam = gladko(t0, ti - 0.07, t)
			local P = Klon.miedzy(Klon.POZY.SKOK, Klon.POZY.ZAMACH, zam)
			P = Klon.miedzy(P, Klon.POZY.KOP, wyjscie(udzial(ti - 0.055, ti + 0.01, t), 2))
			local s = SK * sprezyscie(udzial(t0, t0 + 0.12, t)) * (1 + 0.12 * exp(-((t - ti) / 0.05) ^ 2))
			local cf = kop + kierC * (-1.6 * (1 - zam) + 1.1 * max(0, t - ti) / 0.24)
			P.gy = Klon.zerka(cf, self.kam, 60)
			self.klony[i]:ustaw(cf, s, P, { t = t + i, wiatr = 1 })
		end
		local sr = kop * V3(0, 2.4, 0)
		self:_blysk(sr, t - t0, 1.25, i) -- tu zaraz będzie piłka
		self:_blysk(sr + kier, t - t1, 0.95, i + 7)
		local e = t - ti -- kopnięcie: mały kwadrat uderzenia w poprzek lotu
		if e > 0 and e < 0.24 then Mix.pierscien(self.roj, 10, CFrame.lookAlong(p + kier * (2.5 * e), kier) * KAT(pi / 2, 0, 0), mix(0.8, 2.6, wyjscie(e / 0.24, 2)), 0.46 * (1 - e / 0.24), 1, { kat = 4 }) end
	end
	-- odcinki zygzaka: zostają do uderzenia gwiazdy, potem znikają od strony strzelca
	for i = 1, N + 1 do
		local a, b = CZASY[i - 1], CZASY[i]
		if t > a then
			local gasnie = udzial(4.40 + 0.022 * i, 4.53 + 0.022 * i, t)
			local x = udzial(a, b, t)
			local P0, P1 = self.W[i - 1], if t < b then self.p else self.W[i]
			self:_promien(P0, P1, 3, 0.52 * (1 - gasnie) * mix(1, 0.72, udzial(b, b + 0.5, t)), gasnie * 0.9, if t < b then max(0.02, 1 - 0.8 / max(1, (P1 - P0).Magnitude)) else 1, t)
		end
	end
end

---------------------------------------------------------------- 3. GWIAZDA w locie, potem piłka uderza w obronę
local KATY = { 148, 214, 96, 32, -34 } -- skąd bije każdy cień (stopnie na ekranie, 0 w prawo)
function M:_wszystkie(t)
	if t < 4.44 or t > KON + 0.6 then return end
	local p = self.W[N + 1]
	for i = 1, N do
		local t0 = 4.45 + 0.028 * i
		if i == N then t0 = PODANIE[N] + 0.16 end
		local t1 = BIJE + 0.15 + 0.02 * i
		local a = rad(KATY[i])
		if t > t0 and t < t1 then
			local bije = wyjscie(udzial(BIJE - 0.05, BIJE, t), 2)
			local P = Klon.miedzy(Klon.POZY.ZAMACH, Klon.POZY.KOP, bije)
			local r = mix(4.6, 3.0, bije)
			local st = self:_wGwiezdzie(i, p, a, r, 0.74 * sprezyscie(udzial(t0, t0 + 0.10, t)), P, t)
			if t > BIJE - 0.03 then self:_promien(st, p, 2, 0.62 * (1 - gladko(BIJE + 0.04, t1, t)), 0, udzial(BIJE - 0.03, BIJE + 0.02, t), t) end
		end
		self:_blysk(wokol(self, p, a, 5.6), t - t0, 0.8, i)
		self:_blysk(wokol(self, p, a, 5.2), t - t1, 0.7, i + 3)
	end
	self:_gwiazda(p, t - BIJE, 0.34, 7.5, 1.1, 10, rad(14))
	if t > BIJE and t < KON + 0.35 then -- smuga do obrony
		local g = 1 - udzial(KON + 0.02, KON + 0.35, t)
		self:_promien(p, self.p, 5, 0.85 * g, 1 - g, 0.93, t)
	end
end

---------------------------------------------------------------- 4. SIŁOWANIE i ostatni cios
local BOKI = { 170, 128, 212, 88, 244 }
function M:_silowanie(t)
	if t < KON + 0.10 or t > PCHA + 0.62 then return end
	local p = self.p
	local koniec = if GOL then ZNIK2 else PCHA
	local z = zryw(t)
	for i = 1, N do
		local t0, t1 = KON + 0.03 + 0.05 * i, koniec + (if GOL then 0.035 * i else 0)
		local a = rad(BOKI[i] + 3 * sin(1.7 * t + 2 * i))
		local r = 3.5 - 0.8 * z + 0.22 * sin(7 * t + 1.9 * i)
		if t > t0 and t < t1 then
			local P = Klon.miedzy(Klon.POZY.KOP, Klon.POZY.ZAMACH, 0.16 * (1 - z) * (0.5 + 0.5 * sin(7 * t + 1.9 * i)))
			local st = self:_wGwiezdzie(i, p - self.wGlab * 1.5, a, r, 0.60 * sprezyscie(udzial(t0, t0 + 0.14, t)), P, t)
			self:_promien(st, p, 2, (0.40 + 0.26 * z) * gladko(t0 + 0.1, t0 + 0.25, t), 0, 0.80, t)
		end
		self:_blysk(wokol(self, p, a, 4.8), t - t0, 0.7, i)
		if GOL then self:_blysk(wokol(self, p, a, 4.8), t - t1, 0.7, i + 3) end
	end
	for _, s in PCHNIECIA do
		local e = t - s
		if e > 0 and e < 0.5 then self:_gwiazda(p, e, 0.5, 4.6, 0.7, 10, rad(8)) end
	end
	if GOL then -- pełne koło i największa gwiazda
		local c = self.PK
		for i = 1, N do
			local t0, t1 = WRACAJA + 0.03 * i, PCHA + 0.13 + 0.025 * i
			local a = rad(KATY[i])
			if t > t0 and t < t1 then
				local bije = udzial(PCHA - 0.10, PCHA, t) ^ 2
				local P = Klon.miedzy(Klon.POZY.ZAMACH, Klon.POZY.KOP, wyjscie(bije, 2))
				local st = self:_wGwiezdzie(i, c, a, mix(6.4, 3.9, bije), 0.80 * sprezyscie(udzial(t0, t0 + 0.11, t)), P, t)
				if t > PCHA - 0.02 then self:_promien(st, c, 2, 0.95 * (1 - gladko(PCHA + 0.03, PCHA + 0.13, t)), 0, 1 - 0.5 * gladko(PCHA + 0.01, PCHA + 0.10, t), t) end
			end
			self:_blysk(wokol(self, c, a, 7.0), t - t0, 0.9, i)
			self:_blysk(wokol(self, c, a, 5.6), t - t1, 0.8, i + 3)
		end
		self:_gwiazda(c, t - PCHA, 0.42, 13.0, 1.7, 10, rad(14))
	end
end

---------------------------------------------------------------- 5. WYNIK
-- (gol) trzy cienie siadają na poprzeczce, dwa stają obok bramki: x, y stóp, z w układzie bramki
local SKL = 0.74
local SIADA = Bramka.WYS + 0.36 - Klon.SIAD * SKL
local MIEJSCA = { { -0.6, SIADA, 0.25, 1 }, { 5.9, SIADA, 0.25, 1 }, { 2.6, SIADA, 0.25, 1 }, { -6.6, 0, 4.2 }, { 9.0, 0, 4.4 } }
function M:_gol(t)
	local e = t - TE
	if e < 0 then
		if t > PCHA then self:_promien(self.PK, self.p, 5, 1.0, 0, 0.94, t) end
		return
	end
	local p = self.T
	if e < 0.3 then self:_promien(self.PK, p, 5, 1.0 * (1 - e / 0.3), e / 0.3, 1, t) end
	self:_gwiazda(p, e, 0.42, 8.0, 1.2, 10, rad(20))
	Mix.wybuch(self.kl, 16, p, e, { zas = 6.5, bok = 0.6, zyc = 0.95, spad = 9, ton = { 2, 3, 4, 5 } })
	for i, d in MIEJSCA do
		local t0, t1 = TE + ({ 0.40, 0.55, 0.67, 0.77, 0.85 })[i], 12.66 + 0.10 * ({ 3, 5, 4, 1, 2 })[i]
		local g = BRAMA * V3(d[1], d[2], d[3])
		local s = SKL * (if d[4] then 1 else 1.12)
		if t > t0 and t < t1 then
			local cf = CFrame.lookAlong(g, (self.kam - g) * POZIOM)
			local hop = udzial(t0, t0 + 0.35, t)
			local P
			if d[4] then
				P = Klon.miedzy(Klon.POZY.SIEDZI, Klon.POZY.SIEDZI, 0)
				P.nl += 16 * sin(5.5 * t + i) -- macha nogami
				P.np -= 16 * sin(5.5 * t + i)
				P.pp, P.pb = mix(P.pp, 158, gladko(t0 + 0.3, t0 + 0.5, t)), mix(P.pb, 14 + 22 * sin(11 * t + i), gladko(t0 + 0.3, t0 + 0.5, t)) -- i łapą
			else
				P = Klon.miedzy(Klon.POZY.HURA, Klon.POZY.KRZYZ, sprezyscie(udzial(t0 + 0.55, t0 + 0.8, t)))
			end
			P = Klon.miedzy(P, if d[4] then Klon.POZY.SIADL else Klon.POZY.UKLON, gladko(t1 - 0.34, t1 - 0.12, t))
			self.klony[i]:ustaw(cf + Y * (1.3 * 4 * hop * (1 - hop) * (1 - 0.4 * hop)), s * sprezyscie(udzial(t0, t0 + 0.12, t)), P, { t = t + i, wiatr = 0.35 })
		end
		self:_blysk(g + Y * 2.4, t - t0, 1.1, i)
		self:_blysk(g + Y * 2.4, t - t1, 0.9, i + 3)
	end
end
function M:_obroniony(t)
	local e = t - PCHA
	if e < 0 or t > 13.6 then return end
	local c = self.PK
	local wg = -BZ -- rząd równoległy do bramki, żeby siedzące cienie nie jechały za kamerą
	local bok = wg:Cross(Y)
	for i = 1, N do -- lecą łukiem na murawę, siadają oszołomione i wsiąkają
		local a = rad(BOKI[i])
		local skad = wokol(self, c, a, 5.0)
		local gdzie = c * POZIOM - wg * (0.2 + 0.9 * (i % 2)) + bok * ({ -4.7, -2.4, -7.0, -0.1, 2.2 })[i]
		local tl = 0.52 + 0.06 * i
		local x = min(1, e / tl)
		local t1 = PCHA + 1.12 + 0.09 * i
		if t < t1 + 0.4 then
			local s = 0.56
			local q = (skad - Y * 2):Lerp(gdzie, x)
			q = V3(q.X, max(0, (skad.Y - 2) * (1 - x * x) + 3.0 * 4 * x * (1 - x) * 0.6), q.Z)
			local odb = if e > tl then 0.7 * abs(sin(9 * (e - tl))) * exp(-6 * (e - tl)) else 0
			local wsiak = udzial(t1, t1 + 0.38, t) ^ 2
			local cf = CFrame.lookAlong(q + Y * (odb - (Klon.SIAD - 0.3) * s * x - 5.4 * s * wsiak), (self.kam - q) * POZIOM) * KAT(rad(-200 * (1 - x) * (1 - x) * (if i % 2 == 0 then 1 else -1)), 0, 0)
			local P = Klon.miedzy(Klon.POZY.RZUT, Klon.POZY.SIADL, gladko(0.7, 1, x))
			P.gy += 16 * sin(4.2 * t + i) * gladko(0.9, 1, x) -- kręci im się w głowach
			P.tr += 5 * sin(4.2 * t + i + 1) * gladko(0.9, 1, x)
			self.klony[i]:ustaw(cf, s, P, { t = t + i, wiatr = 1 - 0.8 * x, oko = 1 - 0.55 * x })
		end
		self:_kaluza(i, gdzie, 2.0 * sprezyscie(udzial(t1 - 0.45, t1 - 0.15, t)) * (1 - gladko(t1 + 0.34, t1 + 0.55, t)))
		self:_blysk(skad, e, 0.8, i)
	end
	Mix.wybuch(self.kl, 14, c, e, { zas = 5.5, bok = 0.55, zyc = 0.8, ton = { 3, 4, 5 } })
end
function M:_powrot(t) -- piłka wraca w smudze cienia
	local sila = gladko(NIES0, NIES0 + 0.15, t) * (1 - gladko(WRACA - 0.05, WRACA + 0.2, t))
	if sila < 0.03 then return end
	for i = 1, 10 do
		local t0 = t - 0.035 * i
		if t0 > NIES0 then
			local p = M.pilka(t0) + V3(los(i, 1) - 0.5, los(i, 2) - 0.5, los(i, 3) - 0.5) * 0.5
			self.kl:grupa(p)
			self.kl:kostka(p, 0.75 * (1 - i / 11) * sila, 3 + i % 3)
		end
	end
end

function M:sila(t) -- 0–1: ile poświaty dostaje ta chwila
	local w = 0.35 * gladko(KRAG, 1.0, t) * (1 - gladko(2.8, 3.1, t)) + 0.35 * gladko(U1, U1 + 0.1, t) * (1 - gladko(PCHA + 1.2, PCHA + 2.2, t))
	w = max(w, 0.8 * exp(-((t - BIJE - 0.03) / 0.10) ^ 2), 0.6 * exp(-((t - KON - 0.03) / 0.10) ^ 2))
	if GOL then w = max(w, exp(-((t - PCHA - 0.04) / 0.13) ^ 2), 0.7 * exp(-((t - TE - 0.05) / 0.15) ^ 2)) end
	return w
end
function M:ustaw(t, r)
	for _, q in { self.roj, self.kl, self.gw } do q:zacznij() end
	-- wszystkie punkty od razu na boisku
	self.W = {}
	for i = 0, N + 1 do self.W[i] = L.P(WEZLY[i]) end
	self.B0, self.PK, self.T, self.p, self.obr = L.P(B0), L.P(PK), L.P(T), L.P(r.p), L.obrot(U.O)
	self.C, self.kotP = L.P(U.O - F * 2.2) * POZIOM, L.P(U.O - F * 4.6) + Y * 3
	local kam = L.gdzieKamera()
	self.kam = kam
	self.wGlab = (self.p - kam).Unit
	self.prawo = self.wGlab:Cross(Y).Unit
	self.gora = self.prawo:Cross(self.wGlab)
	self.doKam = CFrame.fromMatrix(ZERO, self.prawo, self.gora) -- przodem (+Z) do kamery
	for i, k in self.klony do
		k.uzyty = false
		self:_kaluza(i, ZERO, 0)
	end
	L.naBoisku(function()
		self:_przygotowanie(t)
		self:_podania(t)
		self:_wszystkie(t)
		self:_silowanie(t)
		if GOL then self:_gol(t) else self:_obroniony(t) end
		for i, k in self.klony do
			if not k.uzyty then k:schowaj() end
			self:_kaluzaRysuj(i)
		end
	end)
	if GOL then self:_powrot(t) end
	for _, q in { self.roj, self.kl, self.gw } do q:skoncz() end
	self.lampaZ.CFrame = L.W(CF(r.p + Y * 1.5))
	self.lampa.Brightness = 2.0 * self:sila(t)
end
return M
