--!native
--!optimize 2
-- STRZAŁ „ZERO HOUR”: klik zegarka zatrzymuje czas → złote echa kotka kopią zamrożoną piłkę → wybija dwunasta i wszystkie kopnięcia odpalają naraz:
-- piłka leci środkiem złotej sprężyny, a wskazówka-miecz goni ją i wbija w obronę jak młot, po jednym uderzeniu na każde tyknięcie.
-- Gol: dwunaste tyknięcie przebija obronę, wskazówka rozbija wielki zegar za bramką, a drugi klik cofa czas (zegar się składa, piłka wraca tą samą drogą).
-- Obrona: zegar staje minutę przed dwunastą, wskazówka odpada i leży na boisku.
-- Wszystko z kostek (styl MIX): bryły robi modele/czas.py, energię Mix.luau. Umowa jest w KONTRAKT.md. Z obrony strzał bierze tylko znacznik WODA (piłkę po golu niesie mała fala, więc leci nisko).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Kot = require(script.Parent.Kot)
local S = require(script.Parent.SiatkiCzasu)
local Zegar = require(script.Parent.Zegar)
local Mix = require(script.Parent.Mix)
local DaneCzasu, DaneZegarka = require(script.Parent.DaneCzasu), require(script.Parent.DaneZegarka)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local TAU, X, Y, ZERO = 2 * pi, Vector3.xAxis, Vector3.yAxis, Vector3.zero
local M = {}
M.__index = M
local GOL, D, U1, KON = Czas.GOL, Czas.D, Czas.U1, Czas.KON
local PCHA = if GOL then Czas.KR else Czas.SM -- koniec siłowania
local TE = if GOL then Czas.U2 else Czas.SM
local RP, T, F, R, PK, HIT, BRAMA, O = U.RP, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA, U.O
local KLIK, KLIK2 = 0.80, 13.00 -- zatrzymanie czasu i (gol) cofnięcie
local TK = { 1.18, 1.52, 1.86, 2.20, U1 } -- tyknięcia; cztery pierwsze to kopnięcia ech, piąte to dwunasta
local DOTYK = 2.68 -- łapa kładzie się na piłce
local U3 = TE + 0.34 -- (gol) włócznia w tarczy zegara
local TI = {} -- tyknięcia siłowania: dwunaste to przebicie obrony; po obronie nie wybija nigdy
local DWUNASTA = if GOL then PCHA else 10.92 -- (obrona) Czas.KR z gola: tyknięcia padają w obu wynikach w tych samych chwilach, bo dogrywka zmienia wynik w środku siłowania
for i = 1, if GOL then 12 else 11 do TI[i] = KON + (DWUNASTA - KON) * i / 12 end
local RT = 5.2 -- promień tarczy na boisku
local B0 = V3(U.B0.X, RP + 0.92, U.B0.Z) -- zatrzymana piłka wisi na wysokości kopnięcia
local ZIEM = V3(B0.X, 0, B0.Z)
local ZLOTO, BIEL = RGB(255, 214, 130), Color3.new(1, 1, 1)

-- wskazówka zegara: 0° = kierunek strzału, czyli dwunasta
local function kat(t)
	local k = -150
	for _, c in TK do k += 30 * sprezyscie(udzial(c - 0.05, c + 0.16, t)) end
	for _, c in TI do k += 30 * sprezyscie(udzial(c - 0.05, c + 0.16, t)) end
	if GOL then return k - 510 * gladko(KLIK2 + 0.2, 14.7, t) end
	local e = t - PCHA
	if e > 0 then -- drga na „za minutę dwunasta” i opada bezwładnie na szóstą
		k += 10 * exp(-6 * e) * sin(30 * e)
		local x = max(0, e - 0.35)
		k -= 150 * gladko(0, 0.35, x) * (1 - exp(-1.5 * x) * cos(5.2 * x))
	end
	return k
end

---------------------------------------------------------------- tory: lista punktów mierzona długością
local function krzywa(W, okno) -- W: pierwszy i ostatni punkt tylko prowadzą; zwraca tor(s), długość, kierunek(s), długości w punktach W
	local sur, dl, wez = {}, { 0 }, {}
	for i = 2, #W - 2 do
		local a, b, c, d = W[i - 1], W[i], W[i + 1], W[i + 2]
		wez[i - 1] = #sur + 1
		for q = 0, 39 do
			local x = q / 40
			table.insert(sur, 0.5 * (2 * b + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * x * x + (3 * b - a - 3 * c + d) * x ^ 3))
		end
	end
	table.insert(sur, W[#W - 1])
	for i = 2, #sur do dl[i] = dl[i - 1] + (sur[i] - sur[i - 1]).Magnitude end
	local cala = dl[#dl]
	local K = 0.25
	local tab, i = {}, 1
	local n = math.ceil(cala / K)
	for q = 0, n do
		local s = min(cala, q * K)
		while i < #sur - 1 and dl[i + 1] < s do i += 1 end
		tab[q] = sur[i]:Lerp(sur[i + 1], math.clamp((s - dl[i]) / (dl[i + 1] - dl[i]), 0, 1))
	end
	local function f(s)
		if s >= cala then return tab[n] end
		local x = max(0, s / K)
		local j = min(n - 1, x // 1)
		return tab[j]:Lerp(tab[j + 1], if j == n - 1 then (x - j) * K / (cala - j * K) else x - j)
	end
	for q, nr in wez do wez[q] = dl[nr] end
	return f, cala, function(s) return (f(min(cala, s + okno)) - f(max(0, s - okno))).Unit end, wez
end
local tor, DT, kierunek, WEZ
do
	local function p(x, wys, bok) return B0:Lerp(PK, x) + Y * wys + R * bok end -- lekki łuk w górę i w bok: zza kotka widać cały tunel
	tor, DT, kierunek, WEZ = krzywa({ B0 - F * 4, B0, p(0.25, 1.3, 0.9), p(0.5, 2.1, 1.3), p(0.76, 1.5, 0.8), PK, T, T + (T - PK) }, 0.5)
end
local DK = WEZ[5] -- droga do obrony
local DIR0 = kierunek(DK - 0.6) -- kierunek wbijania piłki w scenie
local DIR, BOK, GORA = DIR0, nil, nil -- i na boisku: zależy od tego, skąd strzela gracz
local function celuj()
	DIR = (PK - L.P(PK - DIR0 * 8)).Unit
	BOK = DIR:Cross(Y).Unit
	GORA = BOK:Cross(DIR)
end
celuj()

-- rusza z wszystkich kopnięć naraz, przed obroną (już w kadrze kamery) czas zwalnia, a potem piłka uderza
local LOT = { { 2.9, -0.17 }, { U1, 0 }, { 3.42, 0.36 }, { 3.85, 0.66 }, { 4.25, 0.79 }, { 4.60, 0.85 }, { 4.83, 0.92 }, { KON, 1 }, { 5.1, 1.06 } }
local function droga(t) -- gdzie na torze jest piłka; w siłowaniu stoi
	if t <= KON or not GOL then return DK * math.clamp(klucze(LOT, t, 2), 0, 1) end
	return DK + (DT - DK) * udzial(PCHA, TE, t) ^ 1.25
end
local function kiedy(s) -- kiedy piłka mija punkt toru
	local a, b = U1, KON
	for _ = 1, 24 do
		local c = (a + b) / 2
		if droga(c) < s then a = c else b = c end
	end
	return a
end

---------------------------------------------------------------- (gol) czas świata: biegnie, staje przy drugim kliknięciu i cofa się
local WSTECZ = { { 12.6, 12.6 }, { KLIK2, 12.90 }, { 13.22, 12.90 }, { 13.84, TE + 0.20 }, { 14.92, TE - 1 }, { 15.5, TE - 1 } }
local function swiat(t) return if not GOL or t <= 12.6 then t else klucze(WSTECZ, t, 2) end
local WSTECZ_Z = { { 12.6, 12.6 }, { KLIK2, 12.90 }, { 13.22, 12.90 }, { 14.05, 12.1 }, { 14.60, U3 }, { 15.35, U3 - 1.15 }, { 15.9, U3 - 1.15 } } -- to samo dla zegara i włóczni
local function swiatZ(t) return if not GOL or t <= 12.6 then t else klucze(WSTECZ_Z, t, 2) end

---------------------------------------------------------------- piłka
local WODA = false
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od ziemi
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local function mlot(t) -- ile wskazówka jest cofnięta przed uderzeniem (0–1) i jak świeże jest ostatnie uderzenie (1 → 0)
	local cof, uderz = 0, 0
	for _, c in TI do
		cof = max(cof, gladko(c - 0.34, c - 0.12, t) * (1 - udzial(c - 0.09, c, t) ^ 2))
		if t >= c then uderz = max(uderz, exp(-9 * (t - c))) end
	end
	return cof, uderz
end
local function pcha(t) -- przesunięcie piłki w siłowaniu: drży, a każde uderzenie wbija ją trochę głębiej
	local jest = gladko(KON, KON + 0.15, t) * (1 - gladko(PCHA - 0.06, PCHA, t))
	if jest <= 0 then return ZERO end
	local w = 0
	for _, c in TI do
		local e = t - c
		if e > 0 and e < 1 then w += 0.20 * exp(-7 * e) * min(1, e * 30) end
	end
	return (DIR * (w - 0.04) + X * (0.035 * sin(t * 61)) + Y * (0.035 * sin(t * 53 + 1))) * jest
end
local function wSiatce(u)
	local q = u - TE
	local w = klucze(UGI, min(u, TE + 0.28), 2)
	local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
	return BRAMA * V3(HIT.X - 0.9 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
end
local function nisko(y, t) -- (gol) powrót: tor schodzi do trawy, a z małą falą leci tuż nad nią
	y = mix(y, RP, gladko(14.90, 15.50, t))
	return if WODA then RP + (y - RP) * (1 - 0.62 * gladko(13.25, 13.75, t)) else y
end
function M.pilka(t)
	if t <= U1 then
		local dr = 0 -- każde echo szarpie piłkę, ale czas jej nie puszcza
		for i = 1, 4 do
			local e = t - TK[i]
			if e > 0 then dr += 0.09 * exp(-11 * e) * sin(52 * e + i) * min(1, e * 30) end
		end
		dr += 0.035 * sin(t * 95) * gladko(DOTYK, DOTYK + 0.3, t) * (1 - gladko(U1 - 0.05, U1, t))
		return V3(B0.X, mix(RP, B0.Y, gladko(0.82, 1.20, t)), B0.Z) + F * dr
	elseif t <= KON then
		return tor(droga(t))
	elseif t <= PCHA then
		return PK + pcha(t)
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return V3(B0.X, RP, B0.Z) + Y * skoki(0, 4.2, 26, 0, t - Czas.WRACA, 0.40)
	end
	if t <= TE then return tor(droga(t)) end
	local u = swiat(t)
	local p = if u >= TE then wSiatce(u) else tor(DT * max(0, u - (TE - 1)) ^ 1.25)
	return V3(p.X, nisko(p.Y, t), p.Z)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { U1 + 0.25, 4 }, { KON, 30 }, { PCHA, 66 }, { TE, 24 * pi }, { TE + 0.25, 24 * pi + 2 }, { TE + 1.6, 24 * pi - 1 } }
	else { { 0, 0 }, { U1, 0 }, { U1 + 0.25, 4 }, { KON, 30 }, { PCHA, 66 }, { Czas.LAP, 69 }, { Czas.RZUT, 69 }, { Czas.WRACA, 76 }, { 15.7, 26 * pi }, { D, 26 * pi } }
function M.obrot(t)
	local u = if GOL and t > TE then swiat(t) else t
	local k = if GOL and t > TE and u < TE then 24 * pi - 8 * pi * (TE - u) else klucze(OBR, u, 2)
	return CFrame.fromAxisAngle(R, -k) * CFrame.Angles(0.35, 0.5, 0.2)
end
M.WSTRZASY = { { KLIK, 0.06 }, { TK[1], 0.04 }, { TK[2], 0.05 }, { TK[3], 0.06 }, { TK[4], 0.08 }, { U1, 0.20 }, { KON, 0.36 } }
for _, c in TI do table.insert(M.WSTRZASY, { c, 0.08 }) end
if GOL then for _, w in { { TE, 0.30 }, { U3, 0.26 }, { KLIK2, 0.08 } } do table.insert(M.WSTRZASY, w) end end

---------------------------------------------------------------- włócznia ze wskazówki: czubek, kierunek, długość
local WSK = 4.4 -- długość wskazówki na posadzce
local OSTRZE0 = V3(B0.X, 0.12, B0.Z) + F * WSK
local CEL = Zegar.CFR * V3(0, 0, 0.3)
local BZ = -Zegar.STRONA -- wpada w tarczę z góry i od strony bramki, bokiem do kamery
local NAD, ZA = Zegar.CFR * V3(5.6 * BZ, 2.9, 6.0), Zegar.CFR * V3(-6.0 * BZ, -3.0, -6.0)
local STYK = RP + 0.10 -- czubek dotyka piłki
local S0 = PK - DIR0 * STYK
local torZ, DZ, kierZ = krzywa({ S0 + DIR0 * 2 - Y * 4, S0, S0 - DIR0 * 1.6 + Y * 4.2 - BRAMA.XVector * (0.6 * BZ), NAD, CEL, ZA }, 2.6) -- (gol) od obrony w zegar
local torP, DP, kierP = krzywa({ OSTRZE0 - F * 4, OSTRZE0, ZIEM + F * 8 - R * 2.5 + Y * 5.5, (ZIEM + NAD) / 2 + Y * 7, NAD, CEL, ZA }, 2.6) -- (gol) powrót z zegara na tarczę przy strzelcu
local KONCOWY = kierZ(DZ)
local function wlocznia(t, tz) -- tz: czas świata zegara
	local q = t - U1
	if t < PCHA then
		local a = gladko(0, 0.45, q)
		local s = droga(t) - mix(2.4, STYK, gladko(KON - 0.30, KON + 0.06, t))
		local ki = if q < 0.2 then CFrame.Angles(0, -rad(kat(t)), 0) * F else F -- na trawie dobija jeszcze do dwunastej
		local cz = (V3(B0.X, 0.12, B0.Z) + ki * WSK):Lerp(tor(max(0, s)), a)
		ki = ki:Lerp(kierunek(max(0.6, min(s, DK - 0.6))), a)
		ki = ki:Lerp(DIR0, gladko(KON - 0.3, KON + 0.05, t)).Unit
		if t > KON - 0.3 then cz = cz:Lerp(S0, gladko(KON - 0.05, KON + 0.08, t)) + pcha(t) end
		local dl = mix(WSK, 7.2, gladko(0.25, 1.5, q))
		return cz + Y * max(0, 0.15 - (cz.Y - ki.Y * dl)), ki, dl -- tylny koniec nie wchodzi w ziemię
	elseif t < U3 then
		local x = udzial(PCHA, U3, t)
		local s = DZ * x ^ 1.3
		return torZ(s), DIR0:Lerp(kierZ(s), gladko(0, 0.42, x)).Unit, mix(7.2, 11, gladko(0, 0.8, x))
	elseif tz >= U3 then
		return CEL + KONCOWY * (2.2 * (1 - exp(-5 * (tz - U3)))), KONCOWY, 11
	end
	local x = 1 - udzial(U3 - 1.15, U3, tz) -- wraca
	local s = DP * (1 - x)
	return torP(s), KONCOWY:Lerp(kierP(s), gladko(0, 0.2, x)):Lerp(F, gladko(0.72, 1, x)).Unit, mix(11, WSK, gladko(0.1, 1, x))
end
local function polozWlocznie(t, tz, przylega, plask) -- → ustawienie na boisku i długość; przylega: 0 leży na trawie, 1 leci
	local cz, kier, dl = wlocznia(t, tz)
	-- długa bryła nie może się wygiąć: czubek i nasada przekładają się osobno, więc leży wzdłuż prawdziwego toru piłki
	local a, b = L.P(cz), L.P(cz - kier * dl)
	local k = (a - b).Unit
	local x = if t < PCHA then gladko(KON - 0.3, KON + 0.05, t) elseif t < U3 then 1 - gladko(PCHA, PCHA + 0.3, t) else 0
	a += (DIR0 - DIR) * (STYK * x)
	if t < PCHA then a -= k * (1.5 * (mlot(t))) end
	b = a - k * dl
	if przylega < 1 then
		local trawa = L.W(CFrame.lookAlong(cz - kier * dl, kier))
		b, k = trawa.Position:Lerp(b, przylega), trawa.LookVector:Lerp(k, przylega).Unit
	end
	return CFrame.lookAlong(b, k, Y:Lerp((L.gdzieKamera() - b - k * dl).Unit, plask)), dl
end
-- (obrona) wskazówka odbija się od obrony, koziołkuje i pada obok bramki: ustawienie prosto na boisku i długość
local ODPADA = BRAMA * CFrame.lookAlong(V3(-6.6, 0, 3.4), V3(-0.85, 0, 0.5)) -- gdzie leży
local LEZY = 1.12 -- po tylu sekundach uderza o ziemię
local function odpada(e)
	local dl = mix(7.2, 5.0, gladko(0, 0.9, e))
	local C0 = PK - DIR * (STYK + 0.4 * 7.2)
	local x = min(1, e / LEZY)
	local p = C0:Lerp(ODPADA.Position, 1 - (1 - x) ^ 1.25)
	local wys = (0.16 - C0.Y) / LEZY + 10 * LEZY
	local y = if e < LEZY then C0.Y + wys * e - 10 * e * e else 0.16 + skoki(0, 3.0, 22, 0, e - LEZY, 0.35)
	local obr = CFrame.lookAlong(ZERO, DIR, (L.gdzieKamera() - PK).Unit):Lerp(ODPADA.Rotation, gladko(0, 0.95, x)) * CFrame.Angles(-TAU * gladko(0, 0.94, x), 0, 0)
	return CF(p.X, y, p.Z) * obr * CF(0, 0, 0.6 * dl), dl
end

---------------------------------------------------------------- kostki energii: tony z SiatkiCzasu.TONY (1–4 złoto, 5–7 szkło, 8 zatrzymany czas, 9 kość)
local ZLOTE = { 1, 2, 3 }
local function schodek(i) return ZLOTE[i % 3 + 1] end
local IMP = BRAMA * V3(HIT.X, HIT.Y + 0.2, 0.2)
local WISZA = 30 -- z każdego kopnięcia sześć kostek zastyga w powietrzu, a przed dwunastą wpadają w piłkę
local function wisi(i, t)
	local a, b, c, e = los(i, 101), los(i, 102), los(i, 103), los(i, 104)
	local d = t - (if i > 24 then DOTYK else TK[(i - 1) // 6 + 1])
	if d <= 0 or t > U1 then return nil end
	local f, h = (i + a) * 2.4, 0.15 + 0.85 * b
	local n = V3(cos(f) * (1 - 0.5 * h), h, sin(f) * (1 - 0.5 * h)).Unit
	local x = gladko(DOTYK - 0.05 + 0.2 * a, U1 - 0.02, t)
	return B0 + n * ((1.9 + 2.6 * c) * (1 - exp(-6 * d)) * (1 - x) + 0.6), (0.26 + 0.24 * e) * min(1, d * 14) * (1 - 0.6 * x)
end
-- uderzenia: chwila, miejsce, w poprzek czego, promień kręgu, kostek w wybuchu, dokąd lecą
local UDERZENIA = { { U1, B0, F, 3.4, 16, F * 5 }, { KON, PK, DIR0, 3.8, 16, DIR0 * -2 }, { PCHA, PK, DIR0, 4.6, 14, DIR0 * (if GOL then 2 else -2) } }

---------------------------------------------------------------- echa: skąd kopią (w bok, w górę, w przód od piłki), obrót ku piłce i przechył
local ECHA = { { -2.5, 0, -0.5, 62, 0 }, { -2.3, 3.5, 0.6, 40, 10 }, { 2.3, 3.5, 0.6, -40, 10 }, { 2.7, 0, -0.5, -62, 0 } }
local function echoX(i) -- sztywne przestawienie całej pozy: punkt kopnięcia zostaje między echem a piłką
	local d = ECHA[i]
	return CF(B0 + R * d[1] + Y * d[2] + F * d[3]) * CFrame.Angles(0, rad(-d[4]), 0) * CFrame.fromAxisAngle(R, rad(d[5])) * CF(-B0)
end

---------------------------------------------------------------- sprężyna: każdy zwój to osobna część; droga po torze, promień, kiedy mija go piłka
local TUNEL = {}
local ZWOJE = 5
local ODSTEP = (DK - 5.6) / (ZWOJE - 1)
for i = 1, ZWOJE do
	local s = 3.2 + ODSTEP * (i - 1)
	TUNEL[i] = { s = s, r = mix(2.7, 1.9, (i - 1) / (ZWOJE - 1)), t = kiedy(s) }
end
local OSIE = {} -- obręcze wokół piłki: oś, promień i kierunek obrotu
for i = 1, 4 do OSIE[i] = { CFrame.Angles(los(i, 95) * 6, los(i, 96) * 6, i * 1.3), 1.40 + 0.20 * i, if i % 2 == 0 then 1 else -1 } end
local NL = 10 -- liście i gołębie: wiszą w powietrzu, dopóki czas stoi
local LISC = { L.E(RGB(246, 150, 54)), L.E(RGB(232, 104, 44)), L.E(RGB(250, 190, 76)), L.E(RGB(86, 190, 190)) } -- trzy jesienne barwy i jedna zatrzymana
local WIATR = { { -0.5, -0.5 }, { 0, 0 }, { 0.78, 0.78 }, { 1.0, 0.88 }, { U1 - 0.05, 0.88 }, { U1 + 0.35, 1.5 }, { 5, 4.4 } }
local PTAKI = { { -5.5, 6.6, 1.0, 1.3 }, { -2.8, 8.0, 4.5, 1.45 }, { 4.6, 7.2, 5.5, 1.2 } } -- w bok, w górę, w przód od piłki, wielkość

---------------------------------------------------------------- budowa
local ROWNO = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału
local GW = 6
function M.nowy(dom, sc)
	WODA = require(script.Parent.Obrona).WODA == true
	local s = setmetatable({ sc = sc, moc = 0, wid = true }, M)
	local function daj(m, nazwa)
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size }
	end
	local function bryla(dane, nazwa) return daj(Mix.czesc(dane, nazwa):Clone(), nazwa) end
	local function wiele(n, f)
		local w = {}
		for i = 1, n do w[i] = f(i) end
		return w
	end
	s.echa = {}
	for i = 1, #ECHA do
		s.echa[i] = Kot.nowy(dom, Kot.SKALA, s.echa[1], nil, true)
		s.echa[i]:ustaw_miejsce(O, F, R)
	end
	s.miecz, s.mala = bryla(DaneCzasu, "Miecz"), bryla(DaneCzasu, "Mala")
	s.zegar = Zegar.nowy(dom)
	s.podloga, s.plama = daj(S.tarczaPodlogi(), "TarczaNaBoisku"), daj(S.plama(), "PlamaCzasu")
	s.tunel = wiele(ZWOJE, function() return bryla(DaneCzasu, "Zwoj") end)
	s.kola = { daj(S.zebatka(), "Kolo") }
	s.kola[2] = daj(s.kola[1].m:Clone(), "Kolo")
	s.obrecze = wiele(#OSIE, function() return bryla(DaneZegarka, "Obrecz") end)
	s.skorupa = wiele(4, function(i) return bryla(DaneZegarka, "Skorupa" .. i) end)
	s.zegarek, s.wieczko = bryla(DaneZegarka, "Zegarek"), bryla(DaneZegarka, "Wieczko")
	local lisc = S.lisc()
	s.liscie = wiele(NL, function() return daj(lisc:Clone(), "Lisc") end)
	lisc:Destroy()
	s.ptaki = wiele(#PTAKI, function() return { bryla(DaneZegarka, "Ptak"), bryla(DaneZegarka, "Skrzydlo"), bryla(DaneZegarka, "Skrzydlo") } end)
	s.roj = Mix.roj(dom, 130, S.TONY, { obr = ROWNO })
	s.gw = Mix.roj(dom, GW, { S.TONY[1], S.TONY[2] }, { wzor = "krzyz" })
	s.lampy = {}
	for i = 1, 3 do -- piłka, uderzenia, wielki zegar
		local a = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 206, 120), false, 0, if i == 1 then 12 else 15, a
		s.lampy[i] = { a = a, l = l }
	end
	s:schowaj()
	return s
end

---------------------------------------------------------------- pomocnicze
local function widac(x, skala) -- rzecz znika, bo maleje; skala 0 chowa
	local jest = skala > 0.02
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	return jest
end
local function poloz(x, wielkosc, cf) -- cf już na boisku
	x.m.Size = x.b * wielkosc
	L.stan(x.m, cf)
end
local function wyb(d, g) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * g) end
local function oko(p) return L.kameraSceny(p, CF(L.gdzieKamera())).Position end -- gdzie stoi kamera, gdy patrzeć z okolicy punktu p

function M:schowaj()
	if not self.wid then return end
	self.wid = false
	for _, e in self.echa do e:echo(0, nil, 0) end
	for _, x in { self.miecz, self.mala, self.podloga, self.plama, self.zegarek, self.wieczko } do widac(x, 0) end
	for _, tab in { self.tunel, self.kola, self.obrecze, self.skorupa, self.liscie } do for _, x in tab do widac(x, 0) end end
	for _, p in self.ptaki do for _, x in p do widac(x, 0) end end
	self.zegar:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, l in self.lampy do l.l.Brightness = 0 end
end

---------------------------------------------------------------- 1. zegarek w łapie, łańcuszek i złote echa
function M:_zegarek(t)
	local K = Kot.SKALA
	local lapa, bio = self.sc.kot.lapa, self.sc.kot.bio
	local jest = gladko(0, 0.30, t) * (1 - gladko(15.45, 15.68, t)) -- poza skillem kotek go nie nosi
	local hip = bio * CF(-0.62 * K, 0.10 * K, -0.42 * K)
	local dl = lapa * V3(0, -0.10 * K, -0.30 * K)
	local ku = ((oko(dl) - dl).Unit * 0.62 + (bio * V3(0, 2.4 * K, -0.4 * K) - dl).Unit * 0.38).Unit
	local schow = gladko(1.02, 1.36, t) * (1 - gladko(4.50, 5.00, t))
	local cf = (CFrame.lookAlong(dl, -ku) * CF(0, 0.16 * K, 0)):Lerp(hip * CFrame.Angles(0, pi, 0), schow)
	local wst = 1 - gladko(0, 0.10, abs(t - KLIK)) -- wciśnięcie
	if GOL then wst = max(wst, 1 - gladko(0, 0.12, abs(t - KLIK2))) end
	local d = K * mix(0.86, 0.46, schow) * (1 - 0.06 * wst) * jest
	local otw = gladko(0.20, 0.40, t) * (1 - gladko(1.02, 1.18, t)) + gladko(4.95, 5.20, t) * (1 - gladko(15.40, 15.52, t))
	for i, x in { self.zegarek, self.wieczko } do
		if widac(x, jest) then
			poloz(x, d, L.W(if i == 1 then cf else cf * CF(0, 0.5 * d, 0.10 * d) * CFrame.Angles(-rad(128) * otw, 0, 0) * CF(0, -0.5 * d, 0)))
		end
	end
	if jest > 0.02 then -- łańcuszek
		local A, B = cf * V3(0, 0.90 * d, 0), bio * V3(-0.10 * K, 0.18 * K, -0.52 * K)
		Mix.wstega(self.roj, 9, function(x) return A:Lerp(B, x) - Y * (0.34 * K * sin(pi * x) * (1 - 0.7 * schow)) end, 0.085 * K * jest, function(_, i) return 2 + i % 2 * 2 end)
	end
	return cf.Position
end

function M:_echa(t)
	for i, e in self.echa do
		local x = t - TK[i]
		local zlacz = gladko(1.98 + 0.10 * i, 2.26 + 0.10 * i, t) -- jedno po drugim wpadają w prawdziwego kotka
		local wyszlo = gladko(-0.24, -0.02, x) * (1 - zlacz) -- echo wysuwa się z kotka cale, z litego złota
		if wyszlo < 0.10 then
			e:echo(0, nil, 0)
		else
			local kt = mix(2.72, 3.10, udzial(-0.24, 0.02, x)) + 0.05 * (1 - exp(-3 * max(0, x)))
			e:echo(mix(Kot.czas(t), kt, wyszlo), CFrame.identity:Lerp(echoX(i), wyszlo), 1)
		end
		local y = (x + 0.03) / 0.46 -- łuk kostek od łapy echa do piłki
		if y > 0 and y < 1 then
			local A = e.X * e.stopa
			local bok = (B0 - A):Cross(oko(B0) - B0)
			bok = (if bok.Magnitude > 1e-3 then bok.Unit else Y) * (if i % 2 == 0 then 1 else -1)
			local c0, c1 = gladko(0.35, 1, y), wyjscie(min(1, y * 2.6), 2)
			Mix.wstega(self.roj, 9, function(q)
				local s = mix(c0, c1, q)
				return A:Lerp(B0, s) + bok * (1.1 * sin(pi * s))
			end, function(q) return min(1, y * 14) * (1 - gladko(0.5, 1, y)) * (0.18 + 0.26 * q) end, function(_, j) return schodek(j) end)
		end
	end
end

---------------------------------------------------------------- 2. boisko pod zegarem: plama, tarcza, wskazówka godzinowa
function M:_boisko(t)
	local puls = 0
	for _, c in TK do if t > c and t < U1 + 1 then puls += exp(-7 * (t - c)) end end
	local jest, obr, miejsce, prom = 0, 0, ZIEM, RT
	if t < 4.2 then -- przy strzelcu
		jest = gladko(KLIK + 0.04, KLIK + 0.42, t) * (1 - gladko(U1, U1 + 0.28, t))
		prom = RT * (1 + 0.025 * puls + 0.16 * gladko(U1, U1 + 0.20, t))
		obr = 1.8 * (1 - gladko(KLIK + 0.04, KLIK + 0.42, t))
	elseif t < PCHA + 0.6 then -- pod siłowaniem: odlicza uderzenia
		jest = gladko(KON - 0.35, KON + 0.10, t) * (1 - gladko(PCHA + 0.05, PCHA + 0.50, t))
		local _, u = mlot(t)
		miejsce, prom = V3(PK.X, 0, PK.Z), 4.4 * (1 + 0.02 * u)
		obr = 1.8 * (1 - gladko(KON - 0.35, KON + 0.10, t))
	elseif GOL then -- na końcu cofania piłka wraca na środek tarczy
		jest = gladko(14.10, 14.60, t) * (1 - gladko(15.05, 15.55, t))
		obr = -1.8 * (1 - jest)
	end
	if widac(self.podloga, jest) then poloz(self.podloga, prom * jest, L.W(CFrame.lookAlong(miejsce + Y * 0.13, F) * CFrame.Angles(0, obr, 0))) end
	if widac(self.mala, jest) then -- przy strzelcu pokazuje godzinę, pod siłowaniem przeskakuje o jedną przy każdym uderzeniu
		poloz(self.mala, prom * jest * 0.44 / 3.96, L.W(CFrame.lookAlong(miejsce + Y * 0.20, F) * CFrame.Angles(0, -rad(if t > 4.2 and t < PCHA + 0.6 then kat(t) else kat(t) / 12 - 0.4), 0)))
	end
	-- zatrzymany czas: ciemna, morska plama rośnie od zegarka i zapada się, gdy wybija dwunasta
	local wp = if t < 4.2 then wyjscie(udzial(KLIK, KLIK + 0.8, t), 3) * (1 - gladko(U1, U1 + 0.18, t)) else 0
	if widac(self.plama, wp) then poloz(self.plama, 9.0 * wp, L.W(CF(ZIEM + Y * 0.06) * ROWNO)) end
end

---------------------------------------------------------------- 3. obręcze i skorupa na piłce, sprężyna, koła zębate
function M:_obrecze(t, p, uderz)
	local e0 = t - PCHA
	for i, k in self.obrecze do
		local os, c = OSIE[i], TK[i]
		local r, ob, poz = 0, nil, p
		if t < KON - 0.3 then -- jedna z każdego kopnięcia; o dwunastej wystrzeliwują za piłką i zwijają się w jej smugę
			r = os[2] * sprezyscie(udzial(c - 0.02, c + 0.28, t)) * (1 - 0.20 * gladko(DOTYK, U1, t))
			ob = os[1] * CFrame.Angles(0, os[3] * (1.6 * min(t, U1) + 2.4 * gladko(c, c + 0.5, t)), 0)
			if t > U1 then
				local e = max(0, t - U1 - 0.055 * i)
				local s = droga(t - 0.055 * i)
				poz = tor(s)
				ob = ob:Lerp(CFrame.lookAlong(ZERO, kierunek(max(0.5, s))), gladko(0, 0.12, t - U1))
				r *= (1 + 0.25 * wyjscie(udzial(0, 0.3, e), 2)) * (1 - gladko(0.22, 0.62, e))
			end
		elseif t < PCHA + 0.7 then -- siłowanie: krążą wokół piłki i ściskają się przy każdym uderzeniu
			ob = os[1] * CFrame.Angles(0, os[3] * (1.6 * t + 0.35 * uderz), 0)
			r = os[2] * sprezyscie(udzial(KON - 0.06 + 0.05 * i, KON + 0.26 + 0.05 * i, t)) * (1 - 0.12 * uderz)
			if e0 > 0 then
				poz = PK
				r *= if GOL then (1 + 1.2 * wyjscie(udzial(0, 0.4, e0), 3)) * (1 - gladko(0.18, 0.60, e0)) else 1 - gladko(0, 0.35, e0)
			end
		elseif GOL then -- cofanie: znów niosą piłkę
			ob = os[1] * CFrame.Angles(0, -os[3] * 2.0 * t, 0)
			r = os[2] * sprezyscie(udzial(13.26 + 0.05 * i, 13.62 + 0.05 * i, t)) * (1 - gladko(14.92 + 0.03 * i, 15.30 + 0.03 * i, t))
		end
		if widac(k, r) then poloz(k, r / 0.55, L.W(ob.Rotation + poz)) end
	end
	-- skorupa: ćwiartka z każdego kopnięcia; mniejsza niż 0,78 chowa się w piłce
	local cf = L.W(CF(p) * M.obrot(t))
	for i, k in self.skorupa do
		local x = sprezyscie(udzial(TK[i] - 0.02, TK[i] + 0.26, t)) * (1 + 0.06 * uderz)
		if GOL then x *= 1 - gladko(TE, TE + 0.25, t) * (1 - gladko(13.2, 13.5, t)) - gladko(14.95, 15.4, t) else x *= 1 - gladko(PCHA, PCHA + 0.35, t) end
		local w = 0.72 + 0.28 * x
		if widac(k, if w > 0.79 then 1 else 0) then poloz(k, 2.75 * w, cf) end
	end
	-- energia zwija się w piłkę, gdy łapa już na niej leży
	for i = 1, if t > 2.5 and t < 3.3 then 14 else 0 do
		local a, b = los(i, 21), los(i, 22)
		local y = (t - (2.50 + 0.012 * i)) / 0.42
		if y > 0 and y < 1 then
			local f, rr = 4.2 * y + i * 2.4, 0.75 + (2.7 + 0.9 * a) * (1 - y) ^ 1.3
			local q = p + CFrame.Angles(a * 0.8 - 0.4, 0, b * 0.8 - 0.4) * V3(cos(f) * rr, 0.6 * sin(3 * y + i), sin(f) * rr)
			self.roj:grupa(q)
			self.roj:kostka(V3(q.X, max(0.25, q.Y), q.Z), 0.36 * min(1, y * 6) * (1 - 0.5 * y), schodek(i))
		end
	end
	-- sprężyna czeka na piłkę i zwija się za nią; całość obraca się jednym rytmem, więc zwoje zawsze się łączą
	for i, k in self.tunel do
		local d = TUNEL[i]
		local e = t - d.t + 0.03
		local x = sprezyscie(udzial(2.30 + 0.05 * i, 2.62 + 0.05 * i, t)) * (1 - gladko(0.04, 0.34, e))
		if widac(k, x) then
			local r = d.r * x * (1 + 0.15 * gladko(-0.06, 0.10, e)) / 1.62
			local dl = (L.P(tor(d.s + ODSTEP / 2)) - L.P(tor(d.s - ODSTEP / 2))).Magnitude / 2.52 -- z daleka zwoje się rozciągają
			k.m.Size = k.b * V3(r, r, min(dl, 2) * mix(0.3, 1, x))
			L.stan(k.m, L.W(CFrame.lookAlong(tor(d.s), kierunek(d.s)) * CFrame.Angles(0, 0, -0.9 * t)))
		end
	end
	-- w siłowaniu dwa koła zębate za piłką: przeskakują przy każdym uderzeniu
	for i, k in self.kola do
		local x = if t > KON - 0.12 then sprezyscie(udzial(KON - 0.10, KON + 0.26, t)) * (1 - gladko(0.02, 0.36, e0)) else 0
		if widac(k, x) then
			local od = (if i == 1 then 1.3 else 2.3) + 1.5 * gladko(0, 0.4, e0)
			poloz(k, (if i == 1 then 1.6 else 2.3) * x * (1 + 0.04 * uderz), L.W(CFrame.lookAlong(PK - DIR * od, DIR) * CFrame.Angles(0, 0, (if i == 1 then -1 else 1) * rad(kat(min(t, PCHA))))))
		end
	end
end

---------------------------------------------------------------- 4. wskazówka: najpierw na tarczy, potem miecz
function M:_miecz(t, tz)
	local k = self.miecz
	local q = t - U1
	local jest = gladko(KLIK + 0.12, KLIK + 0.46, t) * (if GOL then 1 - gladko(15.10, 15.58, t) else 1 - gladko(14.15, 14.60, t))
	if not widac(k, jest) then return end
	local dl, cf
	if q <= 0 then
		dl = WSK
		cf = L.W(CFrame.lookAlong(V3(B0.X, 0.30, B0.Z), F) * CFrame.Angles(0, -rad(kat(t)), 0))
	elseif not GOL and t > PCHA then
		cf, dl = odpada(t - PCHA)
	else
		cf, dl = polozWlocznie(t, tz, gladko(0, 0.5, q) * (if GOL then 1 - gladko(14.5, 15.3, t) else 1),
			gladko(0, 0.30, q) * (if GOL then 1 - gladko(14.75, 15.25, t) else 1)) -- w locie jest płasko do kamery
		local d3 = t - U3
		if GOL and d3 > 0 and t < KLIK2 then cf *= CFrame.Angles(rad(2.2) * exp(-6 * d3) * sin(44 * d3), 0, 0) end -- wbity jeszcze drży
	end
	poloz(k, dl * jest / 7.2, cf)
end

---------------------------------------------------------------- 5. smuga, linie pędu, uderzenia
function M:_energia(t, p, u, sr, d3)
	local roj = self.roj
	local q = t - U1
	for i = 1, if t < U1 then WISZA else 0 do -- zatrzymany czas
		local w, bok = wisi(i, t)
		if w then
			roj:grupa(w, ROWNO * CFrame.Angles(0, 0.35 * (i % 3), 0))
			roj:kostka(w, bok, if i % 4 == 0 then 8 else schodek(i))
		end
	end
	-- smuga za piłką: gruba środkowa i dwie cieńsze, które ją oplatają; przy cofaniu ciągnie się w drugą stronę
	local wstecz = GOL and t > KLIK2 + 0.2
	local sB, leci
	if wstecz then
		sB = min(DT, DT * max(0, u - (TE - 1)) ^ 1.25)
		leci = min(1, abs(swiat(t + 0.01) - swiat(t - 0.01)) / 0.02) * (1 - gladko(TE, TE + 0.2, u)) * gladko(0, 1.5, sB)
	else
		sB = droga(t)
		leci = if q <= 0 then 0 elseif t < PCHA then min(1, q * 5) * (1 - gladko(KON - 0.05, KON + 0.35, t)) elseif GOL then gladko(PCHA, PCHA + 0.1, t) * (1 - gladko(0, 0.32, t - TE)) else 0
	end
	if leci > 0.05 then
		local zn = if wstecz then -1 else 1
		local function wys(v) return if wstecz then V3(v.X, nisko(v.Y, t), v.Z) else v end
		local dl = 9.5 * (0.35 + 0.65 * leci)
		local m = Mix.miarka(function(s) return wys(tor(zn * s)) end, zn * sB, dl + 1)
		for i = 1, if wstecz then 2 else 3 do
			local f0, r = i * pi, if i == 1 then 0 else 0.85
			Mix.wstega(roj, 15, function(x)
				local d = 0.4 + (dl - (if i == 1 then 0 else 1.5 * i)) * x
				local s = zn * m(d)
				local ki = kierunek(math.clamp(s, 0.6, DT - 0.6))
				local w = ki:Cross(Y).Unit
				local f = f0 + s * 0.75
				return wys(tor(math.clamp(s, 0, DT))) + (w * cos(f) + w:Cross(ki) * sin(f)) * (r * min(1, 0.4 + 2 * x))
			end, function(x)
				local s = zn * m(0.4 + dl * x)
				return if s < 0 or s > DT then 0 else leci * (if i == 1 then 0.60 else 0.38) * gladko(-0.1, 0.12, x) * (1 - x) ^ 0.7
			end, function(x, j) return if i == 1 then (if x < 0.35 then 1 + j % 2 elseif x < 0.7 then 2 + j % 2 else 3 + j % 2) else 3 + j % 2 end)
		end
	end
	for i = 1, 8 do -- linie pędu: wąskie sztabki równoległe do strzału; po dwunastej nad trawą, a w siłowaniu wpadają w piłkę
		local a, b, c = los(i, 45), los(i, 46), los(i, 47)
		local y = (q - 0.05 - 0.55 * a) / 0.50
		if y > 0 and y < 1 then
			local w = 0.14 * sin(pi * y) ^ 0.7
			local A = ZIEM + F * (1.5 + 16 * y + 3 * b) + R * (-4.5 + 9.5 * c) + Y * (0.25 + 4.6 * b * b)
			roj:grupa(A)
			roj:kostka(A, V3(w, w, 1.2 + 2.6 * a), 1 + i % 3)
		elseif t > KON + 0.2 and t < PCHA then
			local x = ((t - KON) * (0.7 + 0.3 * b) + a) % 1
			local w = 0.15 * sin(pi * x) * gladko(KON + 0.2, KON + 0.6, t) * (1 - gladko(PCHA - 0.2, PCHA, t))
			local f = i / 8 * TAU + 0.4
			local A = PK - DIR * mix(9, 2.6, x) + (BOK * cos(f) + GORA * sin(f)) * (0.9 + 0.9 * c)
			roj:grupa(A, CFrame.lookAlong(ZERO, DIR))
			if w > 0.03 then roj:kostka(A, V3(w, w, 1.4 + 1.2 * a), 1 + i % 3) end
		end
	end
	-- kopnięcia i tyknięcia: kwadratowy krąg kostek na trawie; uderzenia: krąg w poprzek strzału i wybuch
	local function krag(e, zy, cf, r0, r1, n, bok)
		local y = e / zy
		if y > 0 and y < 1 then Mix.pierscien(roj, n, cf, mix(r0, r1, wyjscie(y, 2.6)), bok * min(1, y * 10) * (1 - gladko(0.35, 1, y)), function(_, j) return 1 + j % 3 end, { kat = 4 }) end
	end
	krag(t - KLIK, 0.9, CF(sr.X, 0.35, sr.Z) * ROWNO, 0.6, 8.6, 30, 0.62)
	for i = 1, 4 do krag(t - TK[i], 0.42, CF(ZIEM + Y * 0.45) * ROWNO, 1.2, 4.0, 18, 0.40) end
	if GOL then krag(t - KLIK2, 0.9, CF(sr.X, 0.35, sr.Z) * ROWNO, 0.6, 7.6, 26, 0.55) end
	for i, z in UDERZENIA do
		local ki = if i == 1 then F + Y * 0.45 else DIR
		krag(t - z[1], 0.6, CFrame.lookAlong(z[2], ki) * CFrame.Angles(pi / 2, 0, 0), 1.0, z[4], 18, 0.66)
		Mix.wybuch(roj, z[5], z[2], t - z[1], { zas = z[4], zyc = 0.85, bok = 0.46, kier = z[6], ziarno = i, ton = { 1, 2, 3, 4 } })
	end
	if t > KON and t < PCHA then
		for n, c in TI do
			if c < PCHA - 0.01 then
				krag(t - c, 0.40, CFrame.lookAlong(PK - DIR * 0.6, DIR) * CFrame.Angles(pi / 2, 0, 0), 1.6, 3.0, 14, 0.42)
				Mix.wybuch(roj, 8, PK - DIR * 0.6, t - c, { zas = 2.6, zyc = 0.36, bok = 0.36, kier = DIR * -1.5, ziarno = n, ton = ZLOTE })
			end
		end
	end
	if GOL then -- bramka i pęknięcie zegara zależą od czasu świata, więc drugie kliknięcie ściąga kostki z powrotem
		krag(u - TE, 0.55, CFrame.lookAlong(IMP, BRAMA.ZVector) * CFrame.Angles(pi / 2, 0, 0), 0.8, 4.0, 18, 0.62)
		Mix.wybuch(roj, 16, IMP, u - TE, { zas = 4.6, zyc = 1.7, bok = 0.42, spad = 3, kier = BRAMA.ZVector * 2.5, ziarno = 5, ton = { 1, 2, 3 } })
		krag(d3, 0.60, Zegar.CFR * CF(0, 0, 1.6) * CFrame.Angles(pi / 2, 0, 0), 1.5, 7.6, 24, 0.95)
		Mix.wybuch(roj, 20, Zegar.C + Zegar.CFR.ZVector * 1.4, d3, { zas = 8.5, zyc = 1.9, bok = 0.62, spad = 2.4, kier = Zegar.CFR.ZVector * 3, ziarno = 8, ton = { 9, 2, 5, 3, 9, 6 } })
	end
end

---------------------------------------------------------------- 6. gwiazdki z pięciu pikseli, liście, gołębie
function M:_drobiazgi(t, r)
	local gw, rot = self.gw, r.naKamere.Rotation
	local bylo = gladko(2.40, 2.75, t) * (1 - gladko(U1 + 0.05, U1 + 0.5, t))
	for i = 1, if bylo > 0 then GW else 0 do -- wiszą przy sprężynie
		local a, b = los(i, 81), los(i, 82)
		local s = 1.5 + (DK - 5) * (i - a) / GW
		local f = i * 2.4 + 0.25 * t
		local ki = kierunek(s)
		local w = ki:Cross(Y).Unit
		local q = tor(s) + (w * cos(f) + Y * abs(sin(f))) * (3.6 + 1.2 * b)
		gw:grupa(q, rot * CFrame.Angles(0, 0, 0.25 * sin(1.4 * t + i)))
		gw:kostka(q, bylo * (0.50 + 0.35 * b) * (1 + 0.08 * sin(3 * t + 2 * i)), i % 2 + 1)
	end
	if t > U1 + 1.2 then
		for _, k in self.liscie do widac(k, 0) end
		for _, z in self.ptaki do for _, k in z do widac(k, 0) end end
		return
	end
	local jest = gladko(0, 0.45, t) * (1 - gladko(U1 + 0.35, U1 + 1.1, t)) -- dwunasta porywa je razem z podmuchem
	local wi = klucze(WIATR, t, 2)
	local zasieg = 26 * udzial(KLIK, KLIK + 0.9, t)
	local function stan(q) -- 0: żyje, 1: zatrzymany (fala koloru idzie od zegarka)
		return gladko(-1.5, 1.5, zasieg - 1.6 - (q - ZIEM).Magnitude) * (1 - gladko(U1, U1 + 0.35, t))
	end
	for i, k in self.liscie do
		if widac(k, jest) then
			local a, b, c, e = los(i, 71), los(i, 72), los(i, 73), los(i, 74)
			local q = ZIEM + R * (-8.5 + 17 * (i - 0.5 + 0.7 * (a - 0.5)) / NL) + Y * (1.1 + 6.5 * b) + F * (-4 + 15 * c)
				+ (F * (1.5 + 1.3 * e) + Y * (-0.45 - 0.35 * a) + R * (0.8 * (b - 0.5))) * wi + V3(0.35 * sin(wi * 2.1 + a * 9), 0.30 * sin(wi * 2.7 + b * 9), 0)
			q = V3(q.X, max(0.2, q.Y), q.Z)
			poloz(k, (0.95 + 0.50 * c) * jest, L.W(CF(q) * CFrame.Angles(a * 6 + wi * (1.2 + 1.6 * b), b * 6 + wi * (c - 0.5) * 4, c * 6 + wi * 1.4)))
			k.m.Color = LISC[i % 3 + 1]:Lerp(LISC[4], stan(q))
		end
	end
	for i, z in self.ptaki do
		local d = PTAKI[i]
		local v = F * 2.6 + R * (if i == 3 then 0.9 else -0.7) + Y * 0.45
		local q = ZIEM + R * d[1] + Y * (d[2] + 0.22 * sin(wi * 7 + i)) + F * d[3] + v * wi
		local cf = CFrame.lookAlong(q, v)
		local al = rad(12 + 46 * sin(wi * 13 + i * 1.9))
		local w = d[4] * jest
		local kol = BIEL:Lerp(RGB(150, 204, 204), stan(q))
		for h, x in z do
			if widac(x, jest) then
				Mix.barwa(x.m, kol)
				poloz(x, w, L.W(if h == 1 then cf elseif h == 2 then cf * CF(0.12 * w, 0.10 * w, 0) * CFrame.Angles(0, 0, al) else cf * CF(-0.12 * w, 0.10 * w, 0) * CFrame.Angles(0, 0, pi - al)))
			end
		end
	end
end

---------------------------------------------------------------- 7. światło
function M:_swiatlo(t, p, d3, uderz, moc)
	local w0, w1, wk, wp, w2 = wyb(t - DOTYK, 9), wyb(t - U1, 7), wyb(t - KON, 7), wyb(t - PCHA, 7), if GOL then wyb(t - TE, 7) else 0
	if GOL then wp *= 1 - gladko(0.15, 0.33, t - PCHA) end -- gaśnie, zanim błysk przeskoczy do bramki
	local w3 = if GOL then wyb(d3, 4) else 0
	local kl = max(wyb(t - KLIK, 5), if GOL then wyb(t - KLIK2, 5) else 0)
	local ud = max(wk, wp, 0.45 * uderz * (if t < PCHA then 1 else 0))
	local LA = self.lampy
	LA[1].a.CFrame, LA[1].l.Brightness = L.W(CF(p + Y * 1.4)), 0.75 * moc + 0.8 * w1
	LA[2].a.CFrame, LA[2].l.Brightness = L.W(CF(if GOL and t >= TE - 0.05 then IMP + BRAMA.ZVector * 3 else PK - DIR * 2.5)), 1.5 * max(ud, w2)
	LA[3].a.CFrame = L.W(CF(Zegar.C + Zegar.CFR.ZVector * 5))
	LA[3].l.Brightness = 1.2 * w3 + 1.1 * gladko(1.95, 2.65, t) * (if GOL then 1 - gladko(14.6, 15.4, t) else 1 - gladko(13.5, 14.3, t))
	self.moc = max(0.6 * w0, w1, ud, w2, w3, 0.40 * moc, 0.5 * kl)
end

function M:ustaw(t, r)
	self.wid = true
	celuj()
	local u, tz, p = swiat(t), swiatZ(t), r.p
	local _, uderz = mlot(t)
	-- jak mocno świeci piłka: przybywa z każdym kopnięciem, trzyma w locie i w siłowaniu
	local moc = 0
	for i = 1, 4 do moc += 0.2 * gladko(TK[i] - 0.02, TK[i] + 0.08, t) end
	moc += 0.2 * gladko(DOTYK - 0.02, DOTYK + 0.1, t)
	if GOL then moc *= mix(1, 0.35, gladko(TE + 0.3, TE + 1.2, t) * (1 - gladko(13.1, 13.5, t))) * (1 - gladko(14.95, 15.5, t)) else moc *= 1 - gladko(PCHA, PCHA + 0.45, t) end
	Mix.barwa(self.sc.pilka.m, BIEL:Lerp(RGB(255, 216, 120), moc))
	local d2 = u - TE
	local br = self.sc.bramka
	if GOL and t >= TE and d2 > 0 then
		br:ustaw(HIT, klucze(UGI, u, 2), 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.2, 1.6, d2)), d2 * 13)
		br:swiec(0.65 * gladko(0, 0.12, d2) * (1 - gladko(0.6, 1.5, d2)), ZLOTO)
	else
		br:ustaw(HIT, 0, 0, 0)
		br:swiec(0, ZLOTO)
	end
	local d3 = if GOL then tz - U3 else -1
	self.roj:zacznij()
	self.gw:zacznij()
	local sr = self:_zegarek(t)
	self:_echa(t)
	self:_boisko(t)
	self:_obrecze(t, p, uderz)
	self:_miecz(t, tz)
	-- wielki zegar pęka od miecza, zastyga w powietrzu i składa się z powrotem
	self.zegar:ustaw(d3, gladko(1.95, 2.65, t) * (if GOL then 1 - gladko(14.75, 15.50, t) else 1 - gladko(13.60, 14.40, t)), kat(t), kat(t) / 12 - 0.4, t)
	self:_energia(t, p, u, sr, d3)
	Mix.aura(self.roj, 6, p, 1.75, t, 0.24, 1, moc * (if t < KON then 1 else 0.7))
	self:_drobiazgi(t, r)
	self.roj:skoncz()
	self.gw:skoncz()
	self:_swiatlo(t, p, d3, uderz, moc)
end
function M:sila(t) return self.moc end
return M
