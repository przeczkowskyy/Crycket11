--!native
--!optimize 2
-- STRZAŁ „TYPHOON DRILL”: kotek zbiera wiatr i rozrzuca łapy, wokół niego rośnie morska trąba z białych wstęg. Piruet, trąba się zaciska, a kopnięcie kładzie ją na płask:
-- trąba zmienia się w poziome wiertło, w którego otwartym przodzie leci piłka. Siłowanie: wiertło wgryza się w obronę i przy każdym pchnięciu przyspiesza.
-- Gol: z bramki wyrasta olbrzymi tajfun z kostkami wody, rozbłyska i rozrywa się na deszcz kostek. Obrona: wstęgi rozlatują się na boki, zostaje mały wir z zakręconymi oczami, który chwieje się i gaśnie.
-- Wszystkie trąby to te same pierścienie (Wstegi.luau, rzeźby: modele/skille/wir.py) nawinięte na oś: `os` mówi, gdzie leży pierścień o numerze u (0 dół albo ogon, 1 góra albo piłka).
-- Umowa: KONTRAKT.md. Obronę strzał pyta tylko o pilka(t, bramkarz): mały wir staje po wolnej stronie.
-- Tor piłki powstaje od razu NA BOISKU, a do układu sceny przelicza go `ustawMiejsce`.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Bramka = require(script.Parent.Bramka)
local Wstegi = require(script.Parent.Wstegi)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 biel, 2 mgiełka, 3 mięta, 4 morski, 5 ciemny morski, 6 błękit wody
local TONY = { RGB(216, 255, 250), RGB(170, 244, 240), RGB(134, 246, 226), RGB(46, 200, 186), RGB(16, 132, 134), RGB(62, 202, 240) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local WIR = 0.58 -- kotek rozrzuca łapy, rusza trąba
local TAJ, SZCZYT, GASNIE = TE - 0.10, TE + 1.02, TE + 1.95 -- (gol) tajfun rośnie, rozbłyska, gaśnie
local ZERK, ZERK1 = PCHA + 0.80, PCHA + 3.00 -- (obrona) mały zakręcony wir
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PKG = PK * POZIOM
local OS = CFrame.lookAlong(ZERO, F)
local SB, WB = Bramka.SZER, Bramka.WYS
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach

---------------------------------------------------------------- tor piłki na boisku: s = droga od strzelca, wysokość, korkociąg wokół osi
local f, bokK, POCZ, DL = F, R, B0, 20 -- kierunek strzału, kierunek w bok ku kamerze, początek, długość drogi
local TOR = {} -- punkty sceny co 1/120 s
local KROKT = 1 / 120
local WYS = { { U1, B0.Y }, { 3.22, 3.7 }, { 3.5, 4.5 }, { 4.1, 4.9 }, { 4.6, 4.5 }, { KON, PK.Y } }
local function droga(t) -- rusza ospale, przed bramką pędzi
	local x = udzial(U1, KON, t)
	return 0.42 * x + 0.58 * x ^ 2.3
end
local function osToru(t) return V3(POCZ.X, 0, POCZ.Z) + f * (DL * droga(t)) + Y * klucze(WYS, t, 2) end
local function naBoisku(t)
	local x = udzial(U1, KON, t)
	local a, w = 13.5 * x ^ 1.25, 0.62 * gladko(0, 0.25, x) * (1 - gladko(0.80, 1, x))
	return osToru(t) + (Y * sin(a) + bokK * cos(a)) * w
end
local STRONA = 1
local function ustawMiejsce(gra)
	L.przeloz(gra)
	POCZ = L.P(B0)
	local d = (PK - POCZ) * POZIOM
	DL, f = d.Magnitude, d.Unit
	-- z której strony stanie kamera pod bramką (jak w init.luau), z tej strony lot widać z profilu
	local fi = math.atan2(-f:Dot(BX), -f:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local n = V3(-f.Z, 0, f.X)
	STRONA = if (BZ * cos(psi) + BX * sin(psi)):Dot(n) >= 0 then 1 else -1
	bokK = n * STRONA
	-- przeliczenie na układ sceny: szukam punktu, który L.P przenosi dokładnie tam (Newton w poziomie)
	local q = B0
	local ile = floor((KON - U1) / KROKT + 0.5)
	for i = 0, ile do
		local cel = naBoisku(U1 + i * KROKT)
		q = V3(q.X, cel.Y, q.Z)
		for _ = 1, 6 do
			local p = L.P(q)
			local ex, ez = cel.X - p.X, cel.Z - p.Z
			if abs(ex) + abs(ez) < 1e-3 then break end
			local a, b = (L.P(q + V3(0.05, 0, 0)) - p) / 0.05, (L.P(q + V3(0, 0, 0.05)) - p) / 0.05
			local w = a.X * b.Z - b.X * a.Z
			if abs(w) < 1e-3 then break end
			local dx, dz = (ex * b.Z - b.X * ez) / w, (a.X * ez - ex * a.Z) / w
			local m = sqrt(dx * dx + dz * dz)
			local k = if m > 1.5 then 1.5 / m else 1
			q += V3(dx * k, 0, dz * k)
		end
		TOR[i] = q
	end
	TOR[0], TOR[ile] = B0, PK
	L.przeloz(nil)
end
ustawMiejsce(nil)
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku; A liczy się tak samo jak w Atak:naBoisku
	local obr = CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse()
	ustawMiejsce({ A = CF(G) * obr * CF(-U.O), B = B0, F = F, D = (PK - B0):Dot(F) })
end
local function lot(t)
	local x = math.clamp((t - U1) / KROKT, 0, #TOR - 0.001)
	local i = floor(x)
	return TOR[i]:Lerp(TOR[i + 1], x - i)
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
local UGI = { { TE, 0 }, { TE + 0.10, 1.9 }, { TE + 0.28, 2.3 }, { TE + 0.62, 0.6 }, { SZCZYT, 1.5 }, { SZCZYT + 0.5, 0.2 }, { TE + 2.2, 0 } }
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t) -- 0–1: wiertło przyspiesza i wgryza się mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- wiatr podnosi ją i obraca wokół kotka po małym kole
		local w = gladko(WIR + 0.1, WIR + 0.7, t) * (1 - gladko(2.5, U1 - 0.04, t))
		return V3(B0.X, mix(RP, B0.Y, gladko(2.4, U1 - 0.1, t)) + w * (0.9 + 0.22 * sin(4.4 * t)), B0.Z) + (F * cos(4.6 * t) + R * sin(4.6 * t)) * (0.32 * w)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BZ * (0.08 * sin(t * 23) + 0.22 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.6) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt) -- tajfun podnosi piłkę i kręci nią w bramce, po rozbłysku puszcza
		local q = tt - TE
		local z = HIT.Z + RP - klucze(UGI, min(tt, TE + 0.28), 2) + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		local s = BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
		local w = gladko(0.35, 0.75, q) * (1 - gladko(SZCZYT - TE + 0.15, SZCZYT - TE + 0.75, q))
		if w <= 0 then return s end
		local a = 7.5 * q
		return s:Lerp(BRAMA * V3(0.6 + 2.3 * cos(a), 3.4 + 0.5 * sin(5 * q), -1.6 + 1.3 * sin(a)), w)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { WIR, 0 }, { U1, 6 }, { 3.6, 14 }, { KON, 34 }, { PCHA, 110 }, { TE, 118 }, { SZCZYT, 130 }, { TE + 2.3, 44 * pi }, { NIES0, 44 * pi }, { NIES1 + 0.1, 42 * pi }, { D, 42 * pi } }
	else { { 0, 0 }, { WIR, 0 }, { U1, 6 }, { 3.6, 14 }, { KON, 34 }, { PCHA, 110 }, { Czas.LAP, 114 }, { Czas.RZUT, 114 }, { WRACA, 120 }, { 15.7, 40 * pi }, { D, 40 * pi } }
-- w wiertle piłka wiruje wokół osi lotu, poza nim toczy się do przodu
function M.obrot(t)
	local w = gladko(U1 - 0.05, U1 + 0.25, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	return CFrame.fromAxisAngle((R * (1 - w) + F * w).Unit, -(klucze(OBR, t, 2) % TAU)) * KAT(0.35, 0.5, 0.2)
end
M.WSTRZASY = { { WIR, 0.16 }, { U1, 0.16 }, { KON, 0.60 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.12 }) end
for _, w in if GOL then { { PCHA, 0.36 }, { TE + 0.03, 0.18 }, { TAJ + 0.35, 0.22 }, { SZCZYT, 0.66 } } else { { PCHA, 0.28 }, { ZERK1 + 0.28, 0.08 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): cofa się przed trąbą, w locie jedzie z boku wiertła, a przy tajfunie staje daleko i nisko
function M.ujecie(t, cf, pil, pol)
	local a = gladko(0.35, 1.3, t) * (1 - gladko(U1 - 0.05, U1 + 0.55, t))
	local l = gladko(U1 - 0.34, U1 + 0.30, t) * (1 - gladko(4.55, KON + 0.15, t))
	local b = if GOL then gladko(TE - 0.20, TE + 0.60, t) * (1 - gladko(14.1, 15.2, t)) else 0.35 * gladko(PCHA + 0.2, PCHA + 1.0, t) * (1 - gladko(14.0, 15.0, t))
	if max(a, b, l) < 1e-3 then return cf end
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	p += Y * (0.6 * a) + tyl * (6.0 * a + (if GOL then 15.0 else 10.5) * b) - Y * ((if GOL then 0.4 else -0.6) * b)
	cel += Y * (3.2 * a + (if GOL then 8.6 else 0.6) * b) - tyl:Cross(Y) * (if GOL then -5.0 * b else 0) -- napis stoi z lewej, więc bramka przesuwa się w prawo
	p += bokK * (9.0 * l) + tyl * (0.5 * l) - Y * (2.2 * l)
	cel += bokK * (1.0 * l)
	if l > 0 then
		local c = 9.5 + tyl:Dot(pil - p) -- nie bliżej piłki niż 9 kroków
		c = 0.5 * (c + sqrt(c * c + 1)) * l
		p, cel = p + tyl * c, cel + tyl * c
	end
	local w = CFrame.lookAt(p, cel)
	if l > 0 then -- piłka zostaje w lewej połowie kadru (z prawej stoi plansza bramkarza) i nie ucieka górą ani dołem
		local q = w:PointToObjectSpace(pil)
		local og = w:VectorToObjectSpace(-f).X -- z której strony piłki ciągnie się wiertło: ma się zmieścić obok planszy
		local kx, ky = q.X / max(1, -q.Z) / pol + 0.30 + 0.32 * math.clamp(og * 1.6, -1, 1), math.atan2(q.Y, max(1, -q.Z)) + rad(1)
		w *= KAT(0, -math.atan(kx * pol) * l, 0) * KAT(0.75 * ky * l, 0, 0)
		w = CFrame.lookAlong(w.Position, w.LookVector)
	end
	return w
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc, woda = {} }, M)
	s.w = Wstegi.nowe(dom, if GOL then { Srodek = 7, Zewn = 5, Biala = 9, Sierp = 6, Morska = 6 } else { Srodek = 7, Zewn = 4, Biala = 9, Sierp = 5, Morska = 6, Oczy = 1 })
	s.wo = Wstegi.nowe(dom, { Woda = if GOL then 14 else 6 })
	s.kl = Mix.roj(dom, 110, TONY, { obr = OS }) -- kostki powietrza i wody: zwykłe klocki
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.roj = Mix.roj(dom, 40, TONY, { obr = OS }) -- świecące iskry
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(170, 255, 236), 26, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	for _, r in { self.kl, self.roj, self.w, self.wo } do r:schowaj() end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- osie: u → miejsce, kierunek osi (od ogona do przodu), promień
local function stojaca(C, H, r0, r1, wyg, faza, kol) -- trąba od ziemi w górę, środek kołysze się tym mocniej, im wyżej
	return function(u)
		local a = faza - 2.6 * u
		return C + V3(cos(a) * kol * u, H * u, sin(a) * kol * u), (Y * H + V3(sin(a), 0, -cos(a)) * (1.6 * kol)).Unit, r0 + (r1 - r0) * u ^ wyg
	end
end
local function wTorze(s) -- punkt toru w odległości s od strzelca
	local x = math.clamp(s / DL, 0, 1)
	local lo, hi = 0, 1
	for _ = 1, 9 do
		local m = (lo + hi) / 2
		if 0.42 * m + 0.58 * m ^ 2.3 < x then lo = m else hi = m end
	end
	return V3(POCZ.X, 0, POCZ.Z) + f * s + Y * klucze(WYS, mix(U1, KON, lo), 2)
end
local function lezaca(t, pil) -- wiertło w locie: wąski ogon ciągnie się od stopy kotka, szeroki przód otacza piłkę
	local sb = DL * droga(t)
	local dl = mix(2.5, 15, gladko(U1, 4.0, t))
	return function(u)
		local s = sb + 0.15 - (1 - u) * dl
		local p = wTorze(s)
		local od = pil - wTorze(sb)
		return p + od * u ^ 3, (f + Y * 0.02).Unit, mix(0.6, 2.9, u ^ 0.85) * gladko(-2.5, 0.8, s) * (1 + 0.05 * sin(9 * u - 14 * t))
	end
end
local function wgryza(t, pil) -- siłowanie: czubek na piłce, wiertło rozszerza się ku strzelcowi
	local z = zryw(t)
	local e = ((L.gdzieKamera() - pil).Unit * 0.8 - f * 0.2).Unit -- kamera patrzy w głąb wiertła: w środku widać piłkę i obronę
	return function(u)
		local d = (1 - u) * (6.6 - 0.8 * z)
		return pil + e * (d - 0.55) + bokK * (0.25 * sin(5 * t + 3 * u) * (1 - u)), -e, (1.75 + 2.5 * (1 - u) ^ 1.1) * (1 - 0.12 * z + 0.04 * sin(17 * t + 6 * u))
	end
end
local function miedzy(A, B, x) -- x: funkcja(u) → 0–1
	return function(u)
		local q = x(u)
		if q <= 0 then return A(u) elseif q >= 1 then return B(u) end
		local p1, d1, r1 = A(u)
		local p2, d2, r2 = B(u)
		return p1:Lerp(p2, q), d1:Lerp(d2, q).Unit, mix(r1, r2, q)
	end
end

---------------------------------------------------------------- nawijanie wstęg na oś
local function uklad(p, d) -- +Y wzdłuż osi
	local x = if abs(d.Y) > 0.95 then BX else d:Cross(Y).Unit
	x = (x - d * x:Dot(d)).Unit
	return CFrame.fromMatrix(p, x, d)
end
-- o: { faza = obrót (radiany), plyn = o ile wstęgi przesunęły się wzdłuż osi, ma(u) = 0–1 ile z pierścienia widać,
--      sciany, biale, sierpy, morskie = liczba, scSila(u) i wst(u) = dodatkowa siła ściany i wstęg, zewn = od którego u ściana jest widoczna z zewnątrz, gr = grubość wstęg }
function M:_nawin(os, o)
	local w = self.w
	local ma, gr, wst = o.ma, o.gr or 1, o.wst
	local n = o.sciany or 0
	for i = 1, n do
		local u = (i - 0.5) / n
		local g = ma(u) * (if o.scSila then o.scSila(u) else 1)
		if g > 0.02 then
			local p, d, r = os(u)
			local p1, p2 = os(u - 0.5 / n), os(u + 0.5 / n)
			local wys = (p2 - p1).Magnitude * 1.06 / (0.6 * max(0.1, r))
			local cf = uklad(p, d) * KAT(0, -o.faza * (1.25 - 0.5 * u) + 2.1 * i, 0)
			w:daj("Srodek", cf, r * 0.97 * mix(0.6, 1, g), wys * g)
			if o.zewn and u > o.zewn then w:daj("Zewn", cf, r * mix(0.6, 1, g), wys * g) end
		end
	end
	for _, z in { { "Biala", o.biale or 0, 1.0, 1.05, 9, 1.0, 0 }, { "Sierp", o.sierpy or 0, 1.3, 1.28, 15, 1.35, 0.13 }, { "Morska", o.morskie or 0, 0.8, 1.13, -11, 0.8, 0.07 } } do
		for i = 1, z[2] do
			local u = ((i - 0.5) / z[2] + z[7] + o.plyn * z[6]) % 1
			local g = ma(u) * gladko(0, 0.10, u) * (1 - gladko(0.90, 1, u)) * (if wst then wst(u) else 1)
			if g > 0.02 then
				local p, d, r = os(u)
				local kr = 2.4 * i + z[3]
				w:daj(z[1], uklad(p, d) * KAT(0, -o.faza * z[3] + kr, 0) * KAT(rad(z[5]), 0, 0), r * z[4] * mix(0.5, 1, g), gr * g)
			end
		end
	end
end

---------------------------------------------------------------- kostki
local function ciezko(x) -- ospały start, rozpęd, lekkie przestrzelenie
	if x <= 0 then return 0 elseif x >= 1 then return 1 end
	return sprezyscie(x ^ 1.5)
end
function M:_kregi(C, e, R1, n, dlugo)
	local x = e / (dlugo or 0.8)
	if x <= 0 or x > 0.98 then return end
	Mix.pierscien(self.kl, n, CF(C.X, 0.12, C.Z) * OS, mix(0.6, R1, wyjscie(x, 2)), V3(1, 0.55, 1) * (0.85 * min(1, x * 8) * (1 - gladko(0.35, 1, x))), 1, { kat = 3 })
end
function M:_rozprysk(C, e, sila, n, ziarno, kier, r0) -- kostki wyrzucone w górę i na boki; C na boisku
	if e <= 0 or e > 1.3 then return end
	local kl = self.kl
	for i = 1, n do
		local a, b = los(i, ziarno), los(i, ziarno + 3.3)
		local war = i % 3
		local fi = (i + 0.4 * a) / n * TAU * 3
		local vy = (if war == 0 then 13 elseif war == 1 then 9.5 else 6.5) * (0.85 + 0.3 * b) * min(1.35, sqrt(sila))
		local vr = (if war == 0 then 1.6 elseif war == 1 then 3.6 else 6.2) * (0.8 + 0.4 * a) * sqrt(sila)
		local y = vy * e - 10.5 * e * e
		if y > -0.3 then
			local r = (r0 or 0.5 * sila) + 0.35 * war * sila + vr * e
			local p = C + V3(cos(fi) * r, y, sin(fi) * r) + (kier or ZERO) * e
			kl:grupa(C, OS)
			kl:kostka(p, (0.42 + 0.42 * a) * min(1.4, sqrt(sila)) * min(1, e * 16) * (1 - gladko(0.45, 0.88, e / (2 * vy / 21))), ({ 1, 6, 3, 2, 4 })[i % 5 + 1])
		end
	end
end
-- kostki krążące wokół osi: n sztuk, od osi odlR razy promień
function M:_orbita(os, n, t, w, sila, odl, bok, ziarno)
	if sila < 0.03 then return end
	local kl = self.kl
	for i = 1, n do
		local a, b, c = los(i, ziarno), los(i, ziarno + 1.7), los(i, ziarno + 5.1)
		local u = (a + (0.10 + 0.14 * b) * t) % 1
		local g = sila * gladko(0, 0.12, u) * (1 - gladko(0.88, 1, u))
		local p, d, r = os(u)
		if r > 0.3 then
			local cf = uklad(p, d) * KAT(0, -w * (0.7 + 0.6 * c) * t - TAU * i * 0.618, 0)
			local pula = if i % 3 == 0 then self.roj else kl -- co trzecia świeci
			pula:grupa(p, OS)
			pula:kostka(cf * V3(r * odl * (1 + 0.45 * b), 0, 0), bok * (0.6 + 0.8 * c) * g, if i % 5 == 0 then 3 elseif i % 5 == 1 then 2 else 1)
		end
	end
end
function M:_woda(p, bok, t, i) -- duża kostka wody
	self.wo:daj("Woda", CF(p) * KAT(1.7 * t + i, 2.1 * t + 2 * i, 0.4 * i), bok)
end

---------------------------------------------------------------- (obrona) mały wir z zakręconymi oczami
local ZERKA, WLEWO = PKG, 1
local function zerka(kto) -- między kamerą a bramką, z lewej strony kadru; gdy bramkarz stoi tam z piłką, to z prawej
	local fw = ((PK - L.gdzieKamera()) * POZIOM).Unit
	local lewo = -fw:Cross(Y)
	WLEWO = if ((Obr.pilka(ZERK + 0.9, kto) - PKG) * POZIOM):Dot(lewo) > 0.4 then -1 else 1
	return PKG - fw * 3.6 + lewo * (5.6 * WLEWO)
end
function M:_maly(t)
	local e = t - ZERK
	if e <= 0 or t > ZERK1 + 0.9 then return end
	local ku = ((L.gdzieKamera() - ZERKA) * POZIOM).Unit
	local pr = -ku:Cross(Y)
	local wyr = sprezyscie(udzial(0, 0.6, e))
	local kon = t - ZERK1 -- czknięcie, przysiad i koniec
	local czk = exp(-((e - 1.25) / 0.10) ^ 2) + 0.7 * exp(-((e - 1.75) / 0.09) ^ 2)
	local pada = gladko(0, 0.28, kon)
	local C = ZERKA + pr * (1.0 * sin(2.6 * e) * gladko(0.3, 0.8, e)) + ku * (0.6 * sin(1.7 * e))
	local H = 6.6 * wyr * (1 - 0.80 * pada) * (1 - 0.28 * czk)
	local gr = (1 + 0.20 * czk + 0.55 * pada)
	local widac = 1 - gladko(0.24, 0.40, kon)
	if widac > 0.02 and H > 0.1 then
		local os = stojaca(C, H, 0.9 * gr * widac, 3.0 * gr * widac, 1.2, 3.4 * e, 0.85)
		local function jest() return 1 end
		local faza = 9 * e
		for i = 1, 4 do
			local u = (i - 0.5) / 4
			local p, d, r = os(u)
			self.w:daj("Zewn", uklad(p, d) * KAT(0, -faza * (1.2 - 0.4 * u) + 2.1 * i, 0), r, H / 4 * 1.08 / (0.6 * r))
			self.w:daj("Srodek", uklad(p, d) * KAT(0, -faza * (1.2 - 0.4 * u) + 2.1 * i, 0), r, H / 4 * 1.08 / (0.6 * r))
		end
		self:_nawin(os, { faza = faza, plyn = 0.45 * e, ma = jest, biale = 3, sierpy = 1, morskie = 1, gr = 0.9, wst = function(u) return max(1 - gladko(0.36, 0.48, u), gladko(0.86, 0.94, u)) end }) -- buźka zostaje odsłonięta
		-- buźka patrzy w kamerę, przechyla się razem z wirem
		local p, d, r = os(0.66)
		local x = (pr - d * pr:Dot(d)).Unit
		local cf = CFrame.fromMatrix(p, -x, d) -- przód (−Z) ku kamerze
		if cf.LookVector:Dot(ku) < 0 then cf = CFrame.fromMatrix(p, x, d) end
		local S = 2.15 * min(1, wyr) * widac
		self.w:daj("Oczy", cf * CF(0, -0.5 * S, -(r + 0.55)) * KAT(0, 0, rad(9 * sin(3.4 * e))), S, 1 - 0.6 * pada)
		self:_orbita(os, 8, t, 5, wyr * widac, 1.35, 0.42, 31)
	end
	self:_kregi(ZERKA, e, 5, 14, 0.6)
	self:_rozprysk(C, kon - 0.26, 0.7, 18, 35, nil, 0.8)
end

function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl, w, wo = self.sc.bramka, self.roj, self.kl, self.w, self.wo
	local cios = if GOL and t > SZCZYT then exp(-3.0 * (t - SZCZYT)) * (1 - gladko(1.2, 1.7, t - SZCZYT)) else 0
	local dmie = if gol then gladko(TAJ + 0.2, TAJ + 0.7, t) * (1 - gladko(GASNIE, GASNIE + 0.8, t)) else 0
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.30 * min(1, d2 * 12) * exp(-2.0 * d2) + 0.22 * dmie + 0.35 * cios else 0, d2 * 13)
	br:swiec(if gol then max(0.45 * gladko(0, 0.10, d2) * (1 - gladko(0.5, 1.0, d2)), 0.38 * dmie) + 0.45 * cios else 0, TONY[3])
	for _, x in { roj, kl, w, wo } do x:zacznij() end
	local pil = L.P(r.p)
	if not GOL and t > PCHA then ZERKA = zerka(self.sc.bramkarz) end
	local C0 = L.P(V3(U.O.X, 0, U.O.Z):Lerp(B0 * POZIOM, 0.35)) * POZIOM
	-- obrót wstęg: narasta z rozpędem, zryw w siłowaniu dodaje obrotów
	local faza = 5.2 * t + 2.6 * max(0, t - 2.3) ^ 1.5 * (if t < 4 then 1 else 0) + (if t >= 4 then 2.6 * 1.7 ^ 1.5 + 9 * min(t - 4, PCHA - 4) else 0)
	for _, s in PCHNIECIA do faza += 2.2 * gladko(s - 0.35, s + 0.3, t) end
	L.naBoisku(function()
		---------------- trąba → wiertło → wgryzanie: jedna oś, te same wstęgi
		local kon = if GOL then TE + 0.24 else PCHA
		if t > WIR and t < kon then
			local zac = gladko(2.42, 3.0, t) -- trąba zaciska się przed kopnięciem
			local ros = udzial(WIR, WIR + 0.95, t)
			local os = stojaca(C0, 13.5 * (0.45 + 0.55 * gladko(0, 1, ros)) * (1 + 0.12 * zac), 3.7 * (1 - 0.20 * zac), 6.6 * (1 - 0.34 * zac), 1.35, 2.3 * t, 1.2)
			if t > 2.98 then
				local lez = lezaca(max(t, U1), pil)
				os = if t < 3.45 then miedzy(os, lez, function(u) return gladko(3.0 + 0.09 * (1 - u), 3.24 + 0.14 * (1 - u), t) end) else lez
				if t > 4.72 then
					local x = gladko(4.76, KON + 0.22, t)
					os = miedzy(lez, wgryza(t, pil), function() return x end)
				end
			end
			local kol = gladko(U1, 3.4, t) -- ile z wiertła
			local sil = gladko(4.85, KON + 0.15, t)
			local zg = if GOL then 1 - gladko(PCHA + 0.02, kon, t) else 1
			self:_nawin(os, {
				faza = faza, plyn = 0.30 * t + 0.25 * max(0, t - 2.4), sciany = 7, biale = 6, sierpy = 4, morskie = 4, gr = mix(0.85, 1.2, kol),
				wst = function(u) return 1 - kol * gladko(0.72, 0.88, u) end, -- przy samej piłce wstęg nie ma, żeby jej nie zasłaniały
				ma = function(u) return zg * gladko(0.80 * u, 0.80 * u + 0.2, ros) end,
				scSila = function(u) return 1 - sil * (if u > 0.80 then 0 else 1) end, -- w siłowaniu ściana tylko tuż przy piłce, żeby było widać obronę
			})
			self:_orbita(os, if t < U1 + 0.3 then 26 else 16, t, mix(3.2, 7, kol), zg * gladko(0.2, 0.8, ros), mix(1.25, 1.45, kol), mix(0.85, 0.55, kol), 11)
			if t < U1 + 0.2 then
				for i = 1, 3 do
					local u = (i / 3 + 0.12 * t) % 1
					local p, _, rr = os(0.15 + 0.7 * u)
					local a = -2.6 * t + i * TAU / 3
					self:_woda(p + V3(cos(a), 0, sin(a)) * (rr * 1.45), 0.95 * gladko(0.4, 0.9, ros) * sin(pi * u) ^ 0.5 * (1 - gladko(U1 - 0.1, U1 + 0.2, t)), t, i)
				end
			elseif sil > 0.05 then
				for i = 1, 4 do
					local a = -3.4 * t + i * TAU / 4
					local p, d, rr = os(0.2 + 0.18 * i)
					self:_woda(uklad(p, d) * V3(cos(a) * rr * 1.7, 0, sin(a) * rr * 1.7), 0.75 * sil * zg, t, i)
				end
			end
		end
		---------------- kręgi na murawie: rozchodzą się od nóg kotka
		local zi = gladko(WIR, WIR + 0.4, t) * (1 - gladko(U1 + 0.1, U1 + 0.6, t))
		if zi > 0.02 then
			for i = 1, 4 do
				local x = (i / 4 + 0.62 * t) % 1
				w:daj(if i % 2 == 0 then "Biala" else "Morska", CF(C0 + Y * 0.12) * KAT(0, -2.2 * t + 1.9 * i, 0), mix(3.2, 8.4, x) * mix(0.6, 1, zi), 0.16 * zi * sin(pi * x) ^ 0.7)
			end
		end
		self:_rozprysk(C0, t - WIR, 0.9, 18, 13, nil, 2.2)
		---------------- pęd nad murawą: kostki odrywają się pod wiertłem
		if t > U1 + 0.1 and t < KON + 0.5 then
			for i = 1, 18 do
				local t0 = U1 + 0.12 + (KON - U1 - 0.2) * i / 18
				local e = t - t0
				if e > 0 and e < 0.55 then
					local p = osToru(t0) * POZIOM
					local z = if i % 2 == 0 then 1 else -1
					kl:grupa(p, OS)
					for q = 1, 2 do
						local v = los(i, q)
						kl:kostka(p + bokK * (z * (0.7 + (3 + 3 * v) * e)) - f * (2.2 * e * q) + Y * (0.2 + (6 + 3 * v) * e - 13 * e * e), (0.4 + 0.3 * v) * (1 - e / 0.55), if q == 1 then 1 else 3)
					end
				end
			end
		end
		---------------- tajfun w bramce
		if GOL and t > TAJ and t < GASNIE + 1.1 then
			local ros = udzial(TAJ, TAJ + 0.85, t) ^ 0.75
			local ga = t - GASNIE
			local bl = if t > SZCZYT then sin(min(pi, 7 * (t - SZCZYT))) * exp(-1.6 * (t - SZCZYT)) else -0.35 * gladko(SZCZYT - 0.42, SZCZYT - 0.05, t) -- ściska się i rozbłyska
			local C = BRAMA * V3(0.6, 0, -3.4)
			local fz = 5.4 * d2 + 4.5 * max(0, d2 - 0.55)
			local os = stojaca(C + Y * (6 * gladko(0, 1.0, ga)), 25 * (0.35 + 0.65 * ciezko(ros)), 5.2 * (1 + 0.30 * bl), 14.0 * (1 + 0.26 * bl), 1.5, 1.9 * t, 2.0)
			local function ma(u) return gladko(0.75 * u, 0.75 * u + 0.25, ros) * (1 - gladko(0.05 + 0.55 * u, 0.45 + 0.55 * u, ga)) end
			self:_nawin(os, { faza = fz, plyn = 0.34 * d2, sciany = 7, zewn = 0.30, biale = 9, sierpy = 6, morskie = 5, gr = 1, ma = ma, wst = function(u) return gladko(0.12, 0.26, u) end }) -- przy ziemi wstęg nie ma: widać bramkę, piłkę i bramkarza
			local zyje = 1 - gladko(0.2, 0.9, ga)
			self:_orbita(os, 26, t, 3.4, gladko(0.2, 0.8, ros) * zyje, 1.15, 0.95, 51)
			for i = 1, 14 do -- kostki wody krążą, a przy rozbłysku lecą na wszystkie strony i spadają
				local a0, v = i * 2.399, los(i, 3)
				local u = 0.12 + 0.62 * los(i, 8)
				local tp = SZCZYT + 0.02 + 0.10 * v
				local function gdzie(tt)
					local p, _, rr = os(u)
					local a = -(2.6 + 1.2 * v) * tt - a0
					return p + V3(cos(a), 0, sin(a)) * (rr * 1.12 + 1.2), V3(cos(a), 0, sin(a))
				end
				local bok = (1.0 + 0.9 * los(i, 5)) * gladko(0.15 + 0.4 * u, 0.5 + 0.4 * u, ros)
				if t < tp then
					self:_woda(gdzie(t), bok, t, i)
				else
					local e = t - tp
					local p, d = gdzie(tp)
					p += d * ((7 + 6 * v) * wyjscie(min(1, e / 1.2), 2)) + Y * ((5 + 6 * v) * e - 13 * e * e)
					if p.Y > bok / 2 then self:_woda(p, bok, t, i) elseif i % 2 == 0 then
						-- chwila uderzenia w murawę: z równania ruchu
						local y0, vy = gdzie(tp).Y, 5 + 6 * v
						local tu = (vy + sqrt(vy * vy + 52 * max(0, y0 - bok / 2))) / 26
						self:_rozprysk(V3(p.X, 0, p.Z), e - tu, 0.45, 6, 90 + i, nil, 0.3)
					end
				end
			end
			self:_kregi(BRAMA * V3(0.4, 0, 1.5), t - SZCZYT, 18, 22, 0.75)
			self:_rozprysk(BRAMA * V3(0.6, 0, -1), t - TAJ, 1.6, 21, 71, BZ * 2, 4)
		end
		---------------- (obrona) wstęgi rozlatują się na boki
		if not GOL and t > PCHA then
			local e = t - PCHA
			if e < 0.85 then
				local os = wgryza(PCHA, PK)
				local x = wyjscie(min(1, e / 0.8), 2)
				for i = 1, 13 do
					local kosc = if i <= 5 then "Biala" elseif i <= 9 then "Morska" else "Sierp"
					local u = (i * 0.618) % 1
					local p, d, rr = os(0.55 + 0.45 * u)
					local a = i * 2.4
					local cf = uklad(p, d)
					local bok = cf:VectorToWorldSpace(V3(cos(a), 0, sin(a)))
					w:daj(kosc, CF(p + bok * (8.0 * x) - BZ * (1.5 * x) + Y * (4.5 * e - 9 * e * e + 1.2 * x)) * cf.Rotation * KAT(0, -12 * e * (1 - 0.4 * x), 0) * KAT(1.3 * x * cos(a), 0, 1.3 * x * sin(a)), rr * (1 + 0.3 * x) * (1 - gladko(0.35, 0.85, e)), 1.2)
				end
			end
			self:_maly(t)
		end
	end)
	---------------- uderzenia
	for i, z in { { U1, B0, F + Y * 0.45, 3.4, 10, F * 4 + Y * 2 }, { KON, PK, BZ + Y * 0.25, 6.6, 16, BZ * 2.4 + Y * 1.6 }, { PCHA, PK, BZ + Y * 0.2, 5.6, 16, BZ * (if GOL then -3 else 2) } } do
		local e = t - z[1]
		if e > 0 and e < 1.2 then
			local x = e / 0.5
			if x < 1 then Mix.pierscien(kl, 18, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.68 * (1 - gladko(0.35, 1, x)), function(_, j) return ({ 1, 3, 2 })[j % 3 + 1] end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4] * 0.85, zyc = 0.8, bok = 0.44, kier = z[6], ziarno = i, ton = { 3, 1, 4, 6 } })
		end
	end
	if gol and dmie > 0.02 then -- jasny środek wiru w bramce
		for i = 1, 18 do
			local a = -6.5 * d2 + i * 2.399
			local q = sqrt(i / 18)
			local p = BRAMA * V3(0.6 + 5.6 * q * cos(a), 0.6 + (i * 0.618 % 1) * 5.4, -2.6 + 1.6 * q * sin(a))
			roj:grupa(p)
			roj:kostka(p, V3(1.0, 0.34, 0.34) * dmie * (0.7 + 0.6 * los(i, 2)), if i % 3 == 0 then 1 else 3)
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), if i % 3 == 0 then 1 else 3)
			end
		end
	end
	for _, x in { roj, kl, w, wo } do x:skoncz() end
	self.lampaZ.CFrame = L.W(CF(r.p * POZIOM + V3(0, max(1.4, r.p.Y + 1), 0)))
	local bs = 0.7 * gladko(WIR, WIR + 0.5, t) * (1 - gladko(PCHA, PCHA + 0.4, t)) + 1.1 * dmie
	for _, z in { { WIR, 0.7 }, { U1, 0.9 }, { KON, 1.0 }, { TE, 1.0 }, { SZCZYT, 2.0 } } do
		local q = t - z[1]
		if q > -0.03 and q < 1 then bs = max(bs, z[2] * min(1, (q + 0.03) * 24) * exp(-4 * max(0, q))) end
	end
	self.lampa.Brightness = bs
end

function M:sila(t)
	local s = 0.12 * gladko(WIR, WIR + 0.5, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { WIR, 0.3, 6 }, { U1, 0.35, 7 }, { KON, 0.5, 6 }, { TE, 0.5, 7 }, { SZCZYT, 0.9, 7 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
