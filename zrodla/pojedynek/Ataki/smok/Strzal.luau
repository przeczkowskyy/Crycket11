--!native
--!optimize 2
-- STRZAŁ „INKBORN DRAGON”: kropla i kałuża tuszu, piłka nasiąka, jedno pociągnięcie pędzla zmienia się w smoka, który robi pętlę i uderza w obronę.
-- Wszystko z kostek (Mix.luau): smok i człony cielska to rzeźby (modele/smok.py), grzywa, wąsy, kręgi, krople i kolce tuszu to jeden rój.
-- Umowa z init.luau jak w ../../KONTRAKT.md.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local S = require(script.Parent.SiatkiStrzalu)
local Cielsko = require(script.Parent.Cielsko)
local Mix = require(script.Parent.Mix)
local DaneSmoka = require(script.Parent.DaneSmoka)
local DaneKuli = require(script.Parent.DaneKuli)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local TAU, D = 2 * pi, Czas.D
local X, Y, Z, ZERO = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.zero
local M = {}
M.__index = M
local GOL = Czas.GOL
local U1, KON = Czas.U1, Czas.KON
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili smok i obrona się siłują
local TE = if GOL then Czas.U2 else Czas.SM -- koniec smoka: siatka albo zgnieciony przez obronę
local PIEC, STRZ, ZNIKA = 12.35, 13.04, 13.75 -- gol: pieczęć wbija się nad bramką, kotek strzepuje tusz z łapy, pieczęć schnie
local RP, B0, BRAMA, HIT, T, F, R, O, PK, KAM = U.RP, U.B0, U.BRAMA, U.HIT, U.T, U.F, U.R, U.O, U.PK, U.KAM
local IMP = if GOL then BRAMA * V3(HIT.X, HIT.Y + 0.2, 0.2) else PK + BRAMA.ZVector * 0.4
local ODC = BRAMA * V3(3.6, 7.9, 2.6) -- pieczęć nad prawym rogiem bramki: z lewej stoi napis GOAL!

---------------------------------------------------------------- tor smoka: łuk, pętla, uderzenie w obronę (PK) i dalej do siatki; mierzony długością
local TOR, NOR, KROK, DT, DK = {}, {}, 0.25, 0, 0
do
	local W = { B0 - F * 3, B0, V3(-0.9, 2.3, 1.2), V3(2.6, 4.6, -1.2), V3(4.6, 8.2, -2.4), V3(2.2, 11.6, -2.2), V3(-2.8, 11.6, -1.3), V3(-5.6, 9.0, -0.6), V3(-3.4, 6.4, -0.4), V3(2.0, 4.9, -0.9), PK, T, T + (T - PK) }
	local surowe, dl = {}, { 0 }
	for i = 2, #W - 2 do
		local a, b, c, d = W[i - 1], W[i], W[i + 1], W[i + 2]
		for q = 0, 59 do
			local x = q / 60
			table.insert(surowe, 0.5 * (2 * b + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * x * x + (3 * b - a - 3 * c + d) * x ^ 3))
		end
	end
	table.insert(surowe, T)
	for i = 2, #surowe do dl[i] = dl[i - 1] + (surowe[i] - surowe[i - 1]).Magnitude end
	DT, DK = dl[#dl], dl[9 * 60 + 1]
	local i = 1
	for q = 0, DT // KROK do
		local s = q * KROK
		while dl[i + 1] < s do i += 1 end
		TOR[q] = surowe[i]:Lerp(surowe[i + 1], (s - dl[i]) / (dl[i + 1] - dl[i]))
	end
	TOR[#TOR + 1] = T
	for q = 0, #TOR do
		local st = TOR[min(#TOR, q + 2)] - TOR[max(0, q - 2)]
		NOR[q] = (KAM.Position - TOR[q]):Cross(st).Unit -- grzbiet smoka: po lewej stronie lotu, patrząc z kamery
	end
end
local DE = if GOL then DT else DK -- gdzie kończy się droga smoka
local function zTablicy(tab, s)
	local x = math.clamp(s / KROK, 0, #TOR)
	local i = min(#TOR - 1, x // 1)
	return tab[i]:Lerp(tab[i + 1], x - i)
end
local function tor(s) return zTablicy(TOR, s) end
local function kierunek(s) return (tor(min(DT, s + 0.4)) - tor(max(0, s - 0.4))).Unit end
local function lot(t) -- droga piłki: mocny start, wolniejsza pętla, uderzenie w łapę; po jej pęknięciu dalej do bramki
	local x = udzial(U1, KON, t)
	local s = DK * mix(x, 0.5 + 0.5 * (2 * x - 1) ^ 3, 0.34)
	if GOL and t > PCHA then s += (DT - DK) * udzial(PCHA, TE, t) ^ 1.25 end
	return s
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki; zwraca wysokość i chwilę pierwszego uderzenia
	local t1
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		t1 = t1 or l
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz), t1
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
function M.pilka(t)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(1.1, 2.5, t)), B0.Z)
	elseif t <= KON then
		return tor(lot(t))
	elseif t <= PCHA then
		return PK + X * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) + kierunek(DK) * (0.10 * sin(t * 23))
	elseif GOL then
		if t <= TE then return tor(lot(t)) end
		if t < 14.9 then -- siatka łapie piłkę, potem opad i niskie odbicia; na końcu piłka tonie w kałuży tuszu
			local q = t - TE
			local w = klucze(UGI, min(t, TE + 0.28), 2)
			local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
			return BRAMA * V3(HIT.X + 0.7 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42) - 2.1 * gladko(14.07, 14.67, t), z)
		end
		return V3(B0.X, mix(-1.2, RP, sprezyscie(udzial(15.0, 15.6, t))), B0.Z)
	end
	return V3(B0.X, RP, B0.Z) + Y * (skoki(0, 4.2, 26, 0, t - Czas.WRACA, 0.40)) -- po obronie odbija się u nóg strzelca
end
local OBR = if GOL
	then { { 0, 0 }, { 1.0, 0 }, { 2.6, 0.8 }, { U1, 1.1 }, { U1 + 0.25, 6 }, { KON, 30 }, { PCHA, 62 }, { TE, 70 }, { TE + 0.25, 72 }, { TE + 1.4, 70 }, { TE + 2.4, 22 * pi }, { D, 22 * pi } }
	else { { 0, 0 }, { 1.0, 0 }, { 2.6, 0.8 }, { U1, 1.1 }, { U1 + 0.25, 6 }, { KON, 30 }, { PCHA, 62 }, { Czas.LAP, 67 }, { Czas.RZUT, 67 }, { Czas.WRACA, 74.5 }, { 15.7, 24 * pi }, { D, 24 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * CFrame.Angles(0.35, 0.5, 0.2) end
M.WSTRZASY = if GOL then { { U1, 0.16 }, { KON, 0.30 }, { TE, 0.34 }, { PIEC, 0.13 } } else { { U1, 0.16 }, { KON, 0.30 } }

---------------------------------------------------------------- smok
local function ozywa(t) return gladko(U1 + 0.30, U1 + 0.85, t) end -- pociągnięcie pędzla zmienia się w smoka
local HS0, HS1 = U1 + 0.40, U1 + 0.88 -- głowa wyrasta z pociągnięcia pędzla
local HS, GL, KARK = 1.22, 4.7, 7.5 -- wielkość głowy; ile studów za piłką leci jej środek i kark
local ILE = Cielsko.ILE
-- W siłowaniu smok napiera z lewej strony ekranu. Tor strzału z niektórych miejsc biegnie prosto od kamery, wtedy grzbiet zasłoniłby całą obronę:
-- dlatego tuż przed uderzeniem, gdy smok jest za kamerą, jego droga obraca się wokół celu (PK) o `skret`. Piłka leci po swojemu.
local function skret(kam)
	local przod = ((PK - kam) * V3(1, 0, 1)).Unit
	local d = V3(-przod.Z, 0, przod.X) * 0.95 + przod * 0.20
	local NB, k = BRAMA.ZVector, kierunek(DK - 0.5) * V3(1, 0, 1)
	d -= NB * max(0, 0.35 + d:Dot(NB)) -- zawsze od strony boiska, nigdy zza bramki
	return math.atan2(k:Cross(d).Y, k:Dot(d))
end
-- Cały smok liczy się w studach boiska wstecz od piłki: tak samo długi z każdego miejsca, a pętla i kołysanie idą po torze strzału.
function M:_smok(t)
	local d2 = max(0, t - TE)
	local rz = self.glowa
	if t < U1 + 0.02 or d2 > 0.95 then
		rz:schowaj()
		self.cialo:ustaw(nil)
		return
	end
	local oz, kam = ozywa(t), L.gdzieKamera()
	local sB = min(lot(min(t, TE)), DE)
	local m = Mix.miarka(tor, sB, KARK + (ILE + 1) * Cielsko.ODSTEP)
	local obrot = CFrame.Angles(0, skret(kam) * gladko(KON - 0.62, KON - 0.14, t), 0)
	local function miejsce(q) -- q studów za piłką → punkt na boisku, grzbiet, bok, droga na torze
		local s = m(q)
		local p = tor(s)
		local n = L.obrot(p) * zTablicy(NOR, math.clamp(s, 0, DE))
		local st = L.P(tor(s + 0.25)) - L.P(tor(s - 0.25))
		st = if st.Magnitude > 1e-3 then st.Unit else L.obrot(p) * F
		p = L.P(p)
		if s < DK then p, n, st = PK + obrot * (p - PK), obrot * n, obrot * st end
		return p, n, st, s
	end
	local P, gora, grub = {}, {}, {}
	local d0 = mix(0.8, KARK, oz) - (if GOL then 40 else 75) * d2 -- po uderzeniu cielsko wpada w cel
	for i = 0, ILE + 1 do
		local q = d0 + (i - 0.5) * Cielsko.ODSTEP
		local p, n, st, s = miejsce(max(0, q))
		local A = 0.62 * oz * gladko(0, 6, i) * gladko(0, 5, s) * gladko(1.5, 7, q)
		p += n * (A * sin(0.50 * i - 9 * t)) + st:Cross(n) * (0.8 * A * sin(0.37 * i - 7 * t + 1))
		P[i], gora[i] = if p.Y < 1 then V3(p.X, 1, p.Z) else p, n
		grub[i] = mix(0.35 + 0.40 * gladko(U1, U1 + 0.3, t), 1, oz) * gladko(0, 2.5, s) * gladko(0, 2.2, q) * (1 - gladko(0.02, 0.42, d2)) * gladko(4, 14, (p - kam).Magnitude)
	end
	self.cialo:ustaw(P, gora, grub)

	local hs = HS * (1 - 0.18 * gladko(KON - 0.5, KON, t)) * sprezyscie(udzial(HS0, HS1, t)) -- w siłowaniu trochę mniejsza: między planszami ma się zmieścić oko
		 * (1 - gladko(TE + 0.03, TE + 0.24, t))
	local p, n, st = miejsce(max(0.6, mix(1.5, GL, oz) - 0.6 * gladko(KON - 0.5, KON, t) - 26 * d2))
	hs *= gladko(4, 10, (p - kam).Magnitude) -- pętla przechodzi czasem tuż obok kamery: głowa nie może zasłonić ekranu
	if hs < 0.05 then
		rz:schowaj()
		return
	end
	local napor = if t > KON and t <= PCHA then 1 else 0
	p += n * (0.30 * sin(-t * 9 + 0.4) * oz * (1 - 0.7 * napor) * (1 - gladko(TE - 0.35, TE, t))) + st * (napor * 0.16 * sin(t * 23))
	local ku = (if t < TE then L.P(M.pilka(t)) else tor(DE) + kierunek(DE) * 3) - p
	-- przy narodzinach głowa wyprzedza piłkę: wtedy patrzy wzdłuż toru, inaczej obracałaby się w jednej klatce
	local H = CFrame.lookAlong(p, st:Lerp(ku.Unit, gladko(0.3, 1.8, ku:Dot(st))), n)
	H *= CFrame.Angles(rad(3 * sin(t * 6)), rad(-16) * H:VectorToObjectSpace((kam - p).Unit).X, rad(4 * sin(t * 5 + 1))) -- pysk lekko ku kamerze
	local kat = (6 + 27 * gladko(U1 + 0.70, U1 + 1.15, t) + 5 * sin(t * 7) * oz) * (1 - 0.45 * gladko(KON - 0.10, KON + 0.04, t))
	local pelna = gladko(0.35, 0.8, hs) * (1 - gladko(TE, TE + 0.10, t))
	L.naBoisku(function()
		rz:ustaw(H, hs, { Zuchwa = CFrame.Angles(rad(-kat), 0, 0) })
		if pelna < 0.05 then return end
		for i = 1, 6 do -- grzywa: grube pasma tuszu za rogami
			local a, b, c = los(i, 51), los(i, 52), los(i, 53)
			local z, w = if i % 2 == 0 then 1 else -1, (i - 1) // 2 -- strona i piętro: 0 góra, 1 środek, 2 dół
			local dl, wzn = 4.4 + 1.6 * b, ({ 2.6, 1.0, -1.2 })[w + 1]
			Mix.wstega(self.roj, 8, function(s)
				local f = 0.42 * s * sin(5 * s - 6 * t + 9 * a)
				return H * (V3(z * (1.0 + (0.8 + 1.4 * c) * s) + f, 1.5 - 0.9 * w + wzn * sin(2.5 * s) + 1.1 * s ^ 3 + 0.8 * f, 1.8 + dl * s) * hs)
			end, function(s) return 0.72 * (1 - 0.52 * s) * pelna end, function(s, j) return if j % 3 == 2 then 2 else 3 end)
		end
		for z = -1, 1, 2 do -- wąsy
			Mix.wstega(self.roj, 9, function(s)
				local f = 0.35 * s * sin(6 * s - 7 * t + z)
				return H * (V3(z * (0.85 + 1.5 * s ^ 0.7), 0.7 + 1.3 * sin(2.7 * s) + f, -2.4 - 0.7 * sin(pi * min(1, 1.9 * s)) + 3.6 * s ^ 1.5) * hs)
			end, function(s) return 0.32 * (1 - 0.3 * s) * pelna end, 2)
		end
	end)
end

---------------------------------------------------------------- budowa
local DLON = {} -- skąd lecą krople przy strzepnięciu tuszu z łapy
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	local function czesc(m, nazwa)
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	if GOL and #DLON == 0 then
		for q = 0, 3 do
			sc.kot:ustaw(STRZ + 0.03 * q)
			DLON[q + 1] = sc.kot.dlon
		end
	end
	s.roj = Mix.roj(dom, 170, S.TONY, { obr = CFrame.lookAlong(ZERO, F) })
	s.cialo, s.glowa = Cielsko.nowe(dom), Mix.rzezba(dom, DaneSmoka)
	s.kula = { czesc(Mix.czesc(DaneKuli, "Kula"):Clone(), "KulaTusz"), czesc(Mix.czesc(DaneKuli, "Zar"):Clone(), "KulaZar") }
	local kal = S.plama(1, true)
	s.kaluza = { czesc(kal, "Kaluza1"), czesc(kal:Clone(), "Kaluza2") }
	s.kleks = czesc(S.plama(5.9, false), "Kleks")
	if GOL then s.pieczec = czesc(S.pieczec(), "Pieczec") end
	s.lampy = {}
	for i = 1, 2 do
		local a = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 90, 50), false, 0, 12, a
		s.lampy[i] = { a = a, l = l }
	end
	return s
end

---------------------------------------------------------------- pomocnicze
local function pokaz(x, w, cf) -- w: skala; poniżej 0,03 część znika
	local jest = w > 0.03
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	if jest then
		x.m.Size = x.b * w
		L.stan(x.m, L.W(cf))
	end
end
local function ton(_, i) return if i % 9 == 0 then 1 elseif i % 3 == 0 then 2 else 3 end -- czerń z fioletowym połyskiem

function M:schowaj()
	self.roj:schowaj()
	self.glowa:schowaj()
	self.cialo:ustaw(nil)
	for _, g in { self.kula, self.kaluza, { self.kleks, self.pieczec } } do for _, x in g do pokaz(x, 0) end end
	for _, l in self.lampy do l.l.Brightness = 0 end
end

-- KOLCE TUSZU: n strug po m kostek strzela z punktu na wszystkie strony, na końcu odrywają się i opadają. e: sekundy, ku: do kamery.
function M:_kolce(n, m, cel, e, r, o)
	local ku = (r.kcf.Position - cel).Unit
	for i = 1, n do
		local a, b, c, d = los(i, 71), los(i, 72), los(i, 73), los(i, 74)
		local cz = e - 0.07 * a
		local y = cz / (o.zyc * (0.85 + 0.3 * b))
		if y > 0 and y < 1 then
			local f = (i + 0.7 * (a - 0.5)) / n * TAU
			local kier = (r.prawo * (cos(f) * 1.2) + Y * sin(f) + ku * (0.45 * (c - 0.2))).Unit
			local bok = kier:Cross(ku).Unit * (if d > 0.5 then 1 else -1)
			local dl = o.dl * (0.65 + 0.5 * b) * wyjscie(y, 4)
			if kier.Y < -0.05 then dl = min(dl, (cel.Y - 0.3) / -kier.Y + 1.2) end -- w dół tylko do murawy
			local odr = 0.10 + 0.45 * gladko(0.35, 1, y)
			local w = o.bok * (0.75 + 0.5 * c) * min(1, y * 14) * (1 - gladko(0.5, 1, y))
			Mix.wstega(self.roj, m, function(x)
				local p = cel + kier * (dl * mix(odr, 1, x)) + bok * (0.13 * dl * x * x * (0.4 + d)) - Y * (4.2 * cz * cz * (0.2 + 0.8 * x))
				return if p.Y < 0.3 then V3(p.X, 0.3, p.Z) else p
			end, function(x) return w * (1 - 0.62 * x) end, function(_, j) return if (i + j) % 4 == 0 then 2 else 3 end)
		end
	end
end

---------------------------------------------------------------- jedna chwila
-- kręgi tuszu na murawie: chwila, środek, promień, ile trwa, kostek, bok kostki. Dwa pierwsze rosną wokół kotka i czekają na kopnięcie.
local NOGI = B0:Lerp(O, 0.6)
local KREGI = {
	{ 1.02, NOGI, 2.7, 1.1, 26, 0.62 }, { 1.62, NOGI, 4.1, 1.3, 38, 0.66 }, { U1 + 0.04, B0, 6.2, 0.9, 22, 0.95 }, { KON, PK, 5.0, 0.9, 20, 0.80 },
	{ TE + 0.25, IMP, if GOL then 8.0 else 5.6, if GOL then 1.4 else 0.8, 26, 0.90 },
}
function M:ustaw(t, r)
	local d1, d2, dk = t - U1, t - TE, t - KON
	local roj, p = self.roj, r.p
	local gol = GOL and d2 >= 0
	local tuszP = gladko(1.65, 2.45, t) * (if GOL then 1 - gladko(TE + 0.9, TE + 1.5, t) else 1 - gladko(TE, TE + 0.30, t)) -- piłka nasiąknięta tuszem
	local br = self.sc.bramka
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.75 * gladko(0, 0.12, d2) * (1 - gladko(0.5, 1.5, d2)) else 0, S.TONY[2])
	roj:zacznij()

	-- 1. PIŁKA: czarne łaty i żar w szwach wyrastają spod jej powierzchni (mniejsze niż 0,8 chowają się w środku)
	for i, x in self.kula do
		local w = mix(0.72, 1, gladko(0.15 * (i - 1), 0.85 + 0.15 * (i - 1), tuszP))
		pokaz(x, if w > 0.80 then w else 0, CF(p) * M.obrot(t))
	end
	Mix.aura(roj, 6, p, 1.65, t, 0.24, function(_, i) return if i % 2 == 0 then 4 else 5 end, tuszP)

	-- 2. PIERWSZA KROPLA spada na piłkę, a z niej kałuża i kręgi na murawie
	for i = 1, 3 do
		local op = 0.06 * (i - 1)
		local w = gladko(0.12 + op, 0.50 + op, t)
		local y = max(0, (t - 0.50 - op) / 0.50)
		local h = 9.4 + 0.75 * (i - 1) - 7.5 * y * y
		if w > 0.02 and h > 1.75 then
			local q = V3(B0.X, h, B0.Z)
			roj:grupa(q)
			local b = ({ 0.80, 0.42, 0.26 })[i] * w
			roj:kostka(q, b, 3)
			if i == 1 then
				roj:kostka(q + Y * (0.72 * b), 0.62 * b, 2)
				roj:kostka(q + Y * (1.18 * b), 0.36 * b, 1)
			end
		end
	end
	Mix.wybuch(roj, 8, B0 + Y * 0.9, t - 1.0, { zas = 2.4, zyc = 0.7, bok = 0.26, spad = 12, kier = Y * 1.4, ziarno = 3, ton = { 3, 1, 2 } })
	do
		local r1 = 2.5 * gladko(0.98, 2.6, t) * (1 + 0.35 * wyjscie(udzial(U1, U1 + 0.4, t), 3)) * (1 - gladko(U1 + 0.45, U1 + 1.35, t))
		local r2 = 0
		if GOL then -- piłka tonie w kałuży pod bramką i wynurza się z drugiej u nóg strzelca
			r1 += 1.8 * gladko(14.60, 15.0, t) * (1 - gladko(15.30, 15.9, t))
			r2 = 2.1 * gladko(13.55, 14.05, t) * (1 - gladko(14.60, 15.15, t))
		end
		self.koniec = self.koniec or (if GOL then M.pilka(13.9) else B0)
		for i, d in { { B0, r1 }, { self.koniec, r2 } } do pokaz(self.kaluza[i], d[2], CF(d[1].X, 0.06, d[1].Z) * CFrame.Angles(0, 0.5 * i, 0)) end
	end
	for i, k in KREGI do
		local y, prom, bok = (t - k[1]) / k[4], 0, 0
		if i < 3 then
			if y > 0 and t < U1 + 0.24 then
				prom = k[3] * (0.15 + 0.85 * wyjscie(min(1, y), 2.4)) * (1 + 0.03 * sin(3 * t + i))
				bok = k[6] * min(1, y * 5) * (1 - gladko(U1 + 0.02, U1 + 0.24, t))
			end
		elseif y > 0 and y < 1 then
			prom, bok = k[3] * (0.12 + 0.88 * wyjscie(y, 3.2)), k[6] * min(1, y * 9) * (1 - gladko(0.55, 0.96, y))
		end
		if bok > 0 then Mix.pierscien(roj, k[5], CF(k[2].X, 0.16, k[2].Z) * CFrame.Angles(0, 0.12 * (if i == 2 then -1 else 1) * t, 0) * CFrame.lookAlong(ZERO, F).Rotation, prom, bok, ton, { kat = 3 }) end
	end

	-- 3. TUSZ SIĘ ZBIERA: wstęgi wstają z kałuży, okrążają nogę i wpadają w piłkę
	for i = 1, 4 do
		local a, b = los(i, 21), los(i, 22)
		local y = (t - 1.10 - 0.28 * i) / 0.95 -- czoło wstęgi 0–1, ogon 0,6 za nim
		if y > 0 and y < 1.6 then
			local f0 = i * 2.4 + a
			Mix.wstega(roj, 10, function(s)
				local q = math.clamp(y - 0.6 * s, 0, 1)
				local f = f0 - 5.0 * q
				local ro = (1.7 + 0.5 * b) * (1 - q) ^ 0.55 + 0.25
				local sr = B0 + F * (1.9 * sin(pi * min(1, 1.15 * q))) + Z * 0.5
				return V3(sr.X + cos(f) * ro, 0.15 + (2.6 + 2.1 * a) * sin(pi * q ^ 0.85) + (B0.Y + 0.3) * q, sr.Z + sin(f) * ro * 0.8)
			end, function(s)
				local q = y - 0.6 * s
				return if q <= 0 or q >= 1 then 0 else 0.46 * min(1, q * 9) * min(1, (1 - q) * 9) * (0.45 + 0.55 * sin(pi * min(1, 0.12 + 0.88 * s)))
			end, ton)
		end
	end

	-- 4. JEDNO POCIĄGNIĘCIE → SMOK
	self:_smok(t)

	-- 5. KOPNIĘCIE: tusz tryska z kałuży
	if d1 > 0 and d1 < 1 then self:_kolce(5, 5, B0 + Y * 0.2, d1, r, { zyc = 0.75, dl = 4.0, bok = 0.72 }) end
	Mix.wybuch(roj, 10, B0, d1, { zas = 4.5, zyc = 0.8, bok = 0.42, spad = 11, kier = F * 3 + Y * 3, ziarno = 1, ton = { 3, 2, 3, 1 } })

	-- 6. UDERZENIE W OBRONĘ (KON) i KONIEC SMOKA (TE): kleks, kolce tuszu, dwie złote fale z kostek
	do
		local cel = PK + BRAMA.ZVector * 0.8
		if dk > 0 and dk < 1 then self:_kolce(6, 4, cel, dk, r, { zyc = 0.60, dl = 3.6, bok = 0.80 }) end
		Mix.wybuch(roj, 6, cel, dk, { zas = 4, zyc = 0.7, bok = 0.40, ziarno = 2, ton = { 4, 3, 5, 2 } })
		local sk = if GOL then 1 else 0.72
		local ku = (r.kcf.Position - IMP).Unit
		local tarcza = CFrame.lookAlong(ZERO, -ku)
		if d2 > 0 and d2 < 1.6 then
			self:_kolce(8, 8, IMP + ku * 1.0, d2, r, { zyc = if GOL then 1.15 else 0.60, dl = 11 * sk, bok = 1.25 * sk }) -- w obronie tusz znika, zanim bramkarz złapie piłkę
			Mix.wybuch(roj, 10, IMP + ku, d2, { zas = 6.5 * sk, zyc = if GOL then 1 else 0.55, bok = 0.46, ziarno = 6, ton = { 4, 3, 4, 5 } })
		end
		local tk = if GOL then 1 else 1.8
		pokaz(self.kleks, 4.4 * sk * wyjscie(udzial(0, 0.35 / tk, d2), 4) * (1 - gladko(0.35 / tk, 0.85 / tk, d2)), CF(IMP - ku * 0.4 - Y * (0.9 * max(0, d2) ^ 2)) * tarcza * CFrame.Angles(0, 0, 0.3 + 0.2 * d2))
		for i = 1, 2 do
			local y = (d2 - 0.02 - 0.08 * (i - 1)) * tk / 0.68
			if y > 0 and y < 1 then
				Mix.pierscien(roj, 24 - 8 * i, CF(IMP + ku * 2.5) * tarcza * CFrame.Angles(pi / 2, 0, 0), (6 - 2 * i) * sk * (0.2 + 0.8 * wyjscie(y, 3)), (1.10 - 0.2 * i) * min(1, y * 9) * (1 - gladko(0.45, 1, y)), function(_, j) return 6 + j % 2 end, { kat = 4 })
			end
		end
		if GOL then -- z kleksa zostaje chwilę kłąb rozwodnionego tuszu
			Mix.klab(roj, 5, IMP + V3(-2.4, 1.6, 1), 2.3, (d2 - 0.40) / 0.9, 11, { 2, 3, 3 })
			Mix.klab(roj, 5, IMP + V3(2.2, 2.8, 0), 2.0, (d2 - 0.50) / 0.9, 12, { 2, 3, 3 })
		end
	end

	-- 7. PIECZĘĆ po golu: wbija się w powietrze nad bramką, drga, a na koniec rozsypuje się na piksele
	if GOL then
		local e = t - PIEC
		local wb = max(0, e)
		local sk = 2.5 * gladko(-0.17, -0.05, e) * (1 + 0.7 * (1 - udzial(-0.12, 0, e)) ^ 1.5) * (1 + 0.06 * exp(-9 * wb) * sin(34 * wb)) * (1 - gladko(ZNIKA, ZNIKA + 0.40, t))
		local srodek = ODC + V3(0, 0.10 * sin(t * 1.9), 0)
		local ku = (r.kcf.Position - srodek).Unit
		pokaz(self.pieczec, sk, CFrame.lookAlong(srodek + ku * (3 * (1 - udzial(-0.12, 0, e))), -ku) * CFrame.Angles(0, 0, rad(-6 - 3 * exp(-8 * wb) * sin(30 * wb) - 0.6 * sin(t * 1.6))))
		Mix.wybuch(roj, 14, ODC, e, { zas = 3.6, zyc = 0.8, bok = 0.34, ziarno = 7, ton = { 4, 5, 4, 8 } })
		Mix.wybuch(roj, 22, ODC, t - ZNIKA - 0.08, { zas = 2.6, zyc = 0.9, bok = 0.36, ziarno = 8, ton = { 4, 8, 4 }, skad = function(i) return (r.prawo * (los(i, 91) - 0.5) + Y * (los(i, 92) - 0.5)) * 3.6 end })
		if DLON[1] then -- kotek strzepuje tusz z łapy
			for q = 1, 3 do
				Mix.wybuch(roj, 4, DLON[q + 1] or DLON[1], t - STRZ - 0.05 * q, { zas = 1.2, zyc = 0.75, bok = 0.24, spad = 12, kier = V3(-3.4 - q, 3.6 - 1.4 * q, 1.2), ziarno = 20 + q, ton = { 3, 1, 2 } })
			end
		end
	end
	roj:skoncz()

	-- 8. ŚWIATŁO: żar piłki i błysk trafienia
	self.lampy[1].a.CFrame, self.lampy[1].l.Brightness = L.W(CF(p + V3(0, 0.3, 1.8))), 0.55 * tuszP
	self.lampy[2].a.CFrame, self.lampy[2].l.Brightness = L.W(CF(IMP + BRAMA.ZVector * 3)), if d2 > -0.05 and d2 < 1.2 then 1.4 * (if d2 < 0 then gladko(-0.05, 0, d2) else exp(-7 * d2)) else 0
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
	local leci = if t > U1 and t < TE + 0.5 then 1 - gladko(TE, TE + 0.5, t) else 0
	return max(blysk(t - U1, 10), 0.35 * leci, blysk(t - TE, 7), blysk(t - KON, 6))
end
return M
