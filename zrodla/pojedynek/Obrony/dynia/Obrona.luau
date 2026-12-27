--!native
--!optimize 2
-- OBRONA „PUMPKIN REAPER”: bramkarz w kapturze pstryka łapą i z murawy wyrywają się grube pnącza. Za bramką wstaje dyniowy olbrzym w poszarpanym płaszczu.
-- Zapala oczy i buzię, zamachuje się ogrodową kosą, a za ostrzem zostaje szeroki łuk światła. Kosa grzęźnie w murawie, więc olbrzym łapie piłkę zębami; łuk wpada mu do paszczy.
-- Obrona: zatrzaskuje zęby (piłkę dalej widać), otrząsa się jak pies z zabawką i kładzie brodę na murawie, bramkarz go głaszcze, na końcu olbrzym wypluwa piłkę do strzelca.
-- Gol: światło rozsadza dynię po szwach, lecą kawałki skórki, pestki i światło, płaszcz opada pusty, a pokrywka z ogonkiem siada bramkarzowi na głowie.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau, swoje ma w CzasDyni.luau.
-- Z czego to jest: rzeźby modele/skille/dynia.py (Dane{Dyni,Plaszcza,Rekawic,Kosy,Pnaczy,Dynek}), a łuk, ziemia, pestki i iskry z jednego roju.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDyni)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO = Vector3.yAxis, Vector3.zero
local M = {}
M.__index = M
local GOL, KL, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z zębami
local LAP, RZUT = Czas.LAP or 1e3, Czas.RZUT or 1e3
local PNACZA, DYNKI, WSTAJE, OCZY, ZAMACH, TNIE, WBITA, PUSZCZA, SKOK = Moje.PNACZA, Moje.DYNKI, Moje.WSTAJE, Moje.OCZY, Moje.ZAMACH, Moje.TNIE, Moje.WBITA, Moje.PUSZCZA, Moje.SKOK
local OPADA, GLOWA, OCZKA, GLASZCZE, DOSC, ODWROT = Moje.OPADA, Moje.GLOWA, Moje.OCZKA, Moje.GLASZCZE, Moje.DOSC, Moje.ODWROT
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local P0 = Styl.PK -- piłka w siłowaniu, w układzie bramki
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end

---------------------------------------------------------------- ruch łba: M to miejsce piłki między zębami (układ bramki), wokół niego łeb się obraca
local PYSK = V3(0, -2.88, 3.55) -- piłka w układzie łba
local JT, JS = 10, 15 -- rozwarcie żuchwy w stopniach: zęby trzymają piłkę; w siłowaniu piłka je rozpycha
-- czas, w bok, wysokość, w przód, pochylenie (+ do góry), rozwarcie, przechył (+ w lewo na ekranie)
local LEB = {
	{ WSTAJE, 0, -9.5, -1.0, -18, 0, 0 }, { 3.58, 0, 9.4, 0.0, 8, 0, 5 }, { 3.72, 0, 8.0, 0.4, -6, 0, -3 }, { 3.84, 0, 8.4, 0.4, 2, 0, 0 },
	{ 3.94, 0.3, 8.9, 0.2, 12, 24, -3 }, { TNIE - 0.02, 1.2, 8.8, -0.5, 6, 9, -10 }, -- śmieje się i bierze zamach
	{ WBITA - 0.06, -1.0, 7.9, 1.2, -7, 2, 13 }, { WBITA, -1.3, 7.5, 1.4, -10, 0, 15 }, { 4.45, -0.7, 8.3, 0.8, 0, 0, 7 }, -- kosa grzęźnie
	{ 4.55, 0.7, 8.5, 0.0, 9, 5, -9 }, { PUSZCZA, -0.3, 8.0, 0.7, -2, 0, 5 }, { SKOK + 0.04, 0, 8.5, 0.9, 9, 22, 0 }, -- szarpie, potem widzi piłkę
	{ 4.86, 0, 7.1, 3.6, 13, 46, 0 }, { KON - 0.05, 0, P0.Y + 0.6, P0.Z - 0.6, 7, 44, 0 }, { KON + 0.01, 0, P0.Y, P0.Z, 0, JT - 1, 0 }, -- KŁAP
	{ KON + 0.09, 0, P0.Y - 0.18, P0.Z + 0.12, -5, JT - 3, 0 }, { KON + 0.30, 0, P0.Y, P0.Z, 0, JS, 0 }, { PEK - 0.05, 0, P0.Y, P0.Z, 0, JS, 0 },
}
if GOL then
	dodaj(LEB, { { 10.52, 0, P0.Y + 0.05, P0.Z, 2, JS + 3, 0 }, { 10.72, 0, P0.Y, P0.Z, -2, JS - 1, 0 }, { PCHA - 0.05, 0, P0.Y + 0.1, P0.Z, 9, JS + 15, 0 }, { PCHA, 0, P0.Y + 0.1, P0.Z, 12, JS + 20, 0 } })
else
	dodaj(LEB, {
		{ PCHA - 0.13, 0, P0.Y + 0.25, P0.Z - 0.1, 9, JS + 13, 0 }, { PCHA, 0, P0.Y - 0.1, P0.Z + 0.1, -7, JT - 2, 0 }, { PCHA + 0.09, 0, P0.Y, P0.Z, -2, JT, 0 }, -- ZATRZASKUJE
		{ 11.38, 0, 5.4, 6.6, 4, JT, 0 }, { 11.50, 0, 5.8, 6.4, 10, JT, 0 }, { LAP, -0.9, 1.72, 6.6, -3, JT - 2, 0 }, { LAP + 0.12, -0.9, 2.25, 6.5, 3, JT + 1, 2 }, { LAP + 0.26, -0.9, 1.80, 6.5, 0, JT, 0 }, -- broda na murawę
		{ GLASZCZE, -0.9, 1.80, 6.5, 0, JT, 0 }, { 12.42, -0.8, 1.86, 6.5, 3, JT, -6 }, { DOSC - 0.12, -0.8, 1.86, 6.5, 3, JT, -6 }, -- nadstawia policzek
		{ 14.16, -0.9, 2.25, 5.9, 12, JT - 2, 0 }, { RZUT - 0.02, -0.8, 2.0, 7.0, -4, JT + 6, 0 }, { RZUT + 0.05, -0.8, 1.95, 7.2, -6, JT + 24, 0 }, { ODWROT - 0.02, -0.8, 2.1, 6.4, 4, 3, 0 }, -- PTFU
		{ ODWROT + 0.18, -0.6, 3.6, 5.2, 9, 0, -3 }, { ODWROT + 0.95, 0, -9.5, 2.4, -6, 0, 4 },
	})
end
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach
local function pchniecie(t) -- 0–1: piłka rozpycha zęby, zaraz potem paszcza zamyka się z powrotem
	if t <= KON or t >= PEK then return 0 end
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.30, t))) end
	return w
end
local function boj(t) return gladko(KON + 0.4, KON + 1, t) * (1 - gladko(PEK - 0.3, PEK, t)) end
local function drzenie(t)
	if t <= KON or t >= PCHA then return 0 end
	return 0.3 + 0.7 * pchniecie(t) + (if GOL then 1.6 * gladko(PEK - 0.05, PCHA, t) else 0.5 * gladko(PCHA - 0.5, PCHA - 0.15, t))
end
local function naped(t) -- 0–1: ile światła rozpiera dynię przed golem
	if not GOL then return 0 end
	local w = 0
	for i, s in Moje.PEKA do w += ({ 0.28, 0.32, 0.40 })[i] * sprezyscie(udzial(s, s + 0.09, t)) end
	return w
end
local function trzepie(t) -- otrząsa się z piłką w zębach
	return if GOL then 0 else gladko(PCHA + 0.06, PCHA + 0.14, t) * (1 - gladko(11.36, 11.46, t)) * sin(2 * pi * 5.2 * (t - PCHA - 0.06))
end
local function mruczy(t) return if GOL then 0 else gladko(GLASZCZE + 0.1, GLASZCZE + 0.4, t) * (1 - gladko(DOSC - 0.1, DOSC + 0.05, t)) end
local function pyskM(t) -- gdzie jest miejsce na piłkę
	local d, p, b = drzenie(t), pchniecie(t), boj(t)
	local g = Tempo.gra(t)
	return V3(klucze(LEB, t, 2) + 0.03 * d * sin(t * 41) + 0.55 * trzepie(t), klucze(LEB, t, 3) + 0.03 * d * sin(t * 47 + 1), klucze(LEB, t, 4) + 0.12 * b * sin(1.7 * g) - 0.12 * p)
end
local function skala(t) return 1 + 0.10 * naped(t) + 0.02 * pchniecie(t) + 0.012 * mruczy(t) * sin(9 * Tempo.gra(t)) end
-- Pnącza i małe dynie zwracają się tylko raz: tam, skąd kamera patrzy na siłowanie (ten sam wzór co `sciezka` w init.luau). Gdyby chodziły za kamerą, ruszałyby się w każdej klatce.
local function widokSilowania(s) -- s: miejsce strzelca → miejsce kamery (układ bramki)
	local fi = math.atan2(s.X - P0.X, s.Z - P0.Z)
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	return P0 + V3(sin(psi), 0, cos(psi)) * 22
end
local function zwrot(q, ile, kam) -- lekko zwraca się do kamery (kam: stałe miejsce zamiast prawdziwej), żeby było widać buzię
	local ku = (kam or BRAMA:PointToObjectSpace(L.gdzieKamera())) - q
	return ile * math.clamp(math.atan2(ku.X, max(1, ku.Z)), -0.75, 0.75)
end
local function glowaCF(t)
	local m, d, p, b, g = pyskM(t), drzenie(t), pchniecie(t), boj(t), Tempo.gra(t)
	return CF(m) * KAT(0, zwrot(m, 0.42) - 0.16 * trzepie(t), 0)
		* KAT(-rad(klucze(LEB, t, 5) + 1.2 * b * sin(1.7 * g + 1) + 5 * p), 0, rad(klucze(LEB, t, 7) + 1.8 * b * sin(1.1 * g) + 0.6 * d * sin(t * 39) + 9 * trzepie(t) + 2.5 * mruczy(t) * sin(3.4 * g)))
		* CF(-PYSK * skala(t))
end
local function rozwarcie(t) return klucze(LEB, t, 6) + 9 * pchniecie(t) + 0.8 * boj(t) * sin(2.6 * Tempo.gra(t)) + 0.5 * drzenie(t) * sin(t * 53) end
-- tułów: czas, wysokość, w przód, pochylenie do przodu
local TULOW = {
	{ WSTAJE, -18, -9.0, 0 }, { 3.58, 0.9, -9.0, -5 }, { 3.72, -0.4, -9.0, 3 }, { 3.90, 0.2, -9.0, -4 }, { TNIE, 0.4, -9.2, -7 }, { WBITA, 0, -8.6, 8 }, { 4.55, 0.3, -9.2, -6 }, { SKOK + 0.04, 0.2, -9.0, -3 },
	{ KON, 0, -7.4, 15 }, { KON + 0.1, -0.2, -7.3, 17 }, { KON + 0.32, 0, -7.4, 14 }, { PEK, 0, -7.4, 14 },
}
if GOL then dodaj(TULOW, { { PCHA, 0, -7.6, 11 }, { PCHA + 0.2, 0.3, -8.6, -6 }, { 11.5, 0, -8.6, 0 } })
else dodaj(TULOW, { { PCHA, 0, -7.3, 15 }, { 11.5, 0.3, -7.8, 6 }, { LAP, -0.4, -7.2, 15 }, { LAP + 0.15, 0, -7.3, 13 }, { RZUT, 0, -7.3, 13 }, { ODWROT, 0, -7.6, 8 }, { ODWROT + 0.18, 0.3, -8.4, 0 }, { ODWROT + 1.0, -18, -8.6, 0 } }) end
local function opad(t) return if GOL then udzial(OPADA, 11.86, t) else 0 end -- 0–1: płaszcz opada pusty
local function tulowCF(t)
	return CF(0, klucze(TULOW, t, 2) + 0.10 * boj(t) * sin(1.7 * Tempo.gra(t) - 0.5), klucze(TULOW, t, 3)) * KAT(rad(klucze(TULOW, t, 4)) * (1 - opad(t)), 0, 0)
end

---------------------------------------------------------------- kosa: chwyt (układ bramki) i kąt w płaszczyźnie ekranu; po wbiciu obraca się wokół czubka ostrza
local CZUB = V3(-5.9, 4.0, 0) -- koniec ostrza w układzie kosy
local KOSA = {
	{ WSTAJE, -9.6, -14, -2.0, 0 }, { 3.58, -9.8, 9.8, 0.4, 12 }, { 3.72, -9.6, 7.4, 1.4, -6 }, { ZAMACH, -9.4, 7.8, 1.4, -2 },
	{ TNIE - 0.06, -6.4, 10.6, 1.0, -60 }, { TNIE, -6.3, 10.6, 1.0, -64 }, { TNIE + 0.13, -6.8, 8.6, 3.2, 4 }, { WBITA, -6.7, 5.2, 5.0, 84 },
}
local GRZEZNIE = { { WBITA, 84 }, { 4.42, 87 }, { 4.55, 70 }, { PUSZCZA, 84 } }
local WBIL = CF(-6.7, 5.2, 5.0) * KAT(0, 0, rad(84)) * CZUB
local function kosaCF(t)
	if t <= WBITA then return CF(klucze(KOSA, t, 2), klucze(KOSA, t, 3), klucze(KOSA, t, 4)) * KAT(0, 0, rad(klucze(KOSA, t, 5))) end
	local kat, dol = 0, 0
	if t < PUSZCZA then kat = klucze(GRZEZNIE, t, 2) + 1.5 * sin(t * 70) * gladko(4.42, 4.5, t) * (1 - gladko(4.55, PUSZCZA, t))
	else -- drzewce odskakuje do góry i drga
		local e = t - PUSZCZA
		kat = 136 - 52 * exp(-6.5 * e) * cos(15 * e)
		if t > PCHA then kat += 7 * exp(-4 * (t - PCHA)) * sin(17 * (t - PCHA)) end
		if GOL then
			local x = udzial(11.45, 12.36, t)
			kat += 124 * x ^ 2.6
			if t > 12.36 then kat -= 9 * exp(-5 * (t - 12.36)) * abs(sin(12 * (t - 12.36))) end
			dol = 5 * gladko(13.6, 14.6, t)
		else
			dol = 16 * gladko(ODWROT + 0.05, ODWROT + 0.9, t)
		end
	end
	return CF(WBIL - V3(0, dol, 0)) * KAT(0, 0, rad(kat)) * CF(-CZUB)
end

---------------------------------------------------------------- ręce: strona −1 lewa na ekranie (z kosą), 1 prawa
-- czas, w bok od osi, wysokość, w przód, 0 dłoń idzie za przedramieniem – 1 leży na policzku dyni, zgięcie palców
local NADG = { V3(7.7, 2.5, 8.3), V3(8.3, 2.6, 5.7) } -- nadgarstki w siłowaniu; prawy głębiej, bo przed nim stoi bramkarz
local DLON = {
	{ -- lewa po puszczeniu kosy
		{ PUSZCZA, 5.6, 5.2, 4.2, 0, 60 }, { 4.76, 9.0, 8.4, 4.0, 0, -10 }, { 4.88, 9.8, 6.0, 7.4, 0.6, 0 },
	},
	{ { WSTAJE, 8, -9, -5, 0, 0 }, { 3.56, 9.5, 14.5, -2, 0, -10 }, { 3.74, 6.8, 8.6, 0.6, 0, 40 }, { 4.02, 6.8, 8.6, 0.6, 0, 40 }, -- łapie się poprzeczki
		{ TNIE + 0.05, 10.0, 11.5, 0.5, 0, -10 }, { WBITA, 11.0, 9.0, 0.0, 0, 0 }, { 4.55, 9.5, 11.5, -0.5, 0, 0 }, { 4.76, 9.4, 8.8, 3.0, 0, -10 }, { 4.88, 9.8, 6.0, 5.0, 0.6, 0 } },
}
for i = 1, 2 do
	local W0, H = NADG[i], if i == 1 then V3(8.4, 0, 7.6) else V3(10.0, 0, 3.2)
	dodaj(DLON[i], { { KON, W0.X - 0.2, W0.Y, W0.Z, 1, 14 }, { KON + 0.10, W0.X - 0.4, W0.Y - 0.1, W0.Z, 1, 22 }, { KON + 0.32, W0.X, W0.Y, W0.Z, 1, 12 }, { PEK, W0.X, W0.Y, W0.Z, 1, 12 } })
	if GOL then dodaj(DLON[i], { { PCHA - 0.04, W0.X + 0.7, W0.Y + 0.2, W0.Z, 1, -4 }, { PCHA + 0.16, 11.5, 9.5, 5.0, 0, -18 }, { PCHA + 0.34, 11.8, 11.0, 2.0, 0, -10 }, { 11.62, 11.4, 1.2, 1.6, 0, 20 }, { 11.72, 11.4, 1.5, 1.6, 0, 20 }, { 11.84, 11.4, 1.0, 1.6, 0, 20 } })
	else dodaj(DLON[i], { { PCHA - 0.13, W0.X + 0.5, W0.Y + 0.2, W0.Z, 1, 0 }, { PCHA, W0.X - 0.5, W0.Y, W0.Z, 1, 26 }, { 11.12, 9.2, 5.0, 7.6, 0.5, 0 }, { 11.46, 9.6, 8.6, 5.0, 0, -10 }, { LAP, H.X, 0.9, H.Z, 1, 16 }, { LAP + 0.12, H.X, 1.4, H.Z, 1, 6 }, { LAP + 0.26, H.X, 0.95, H.Z, 1, 14 }, -- łapki na murawie
		{ ODWROT, H.X, 0.95, H.Z, 1, 14 }, { ODWROT + 0.20, 9.6, 5.0, 3.0, 0, 0 }, { ODWROT + 0.95, 8.5, -10, -4, 0, 0 } }) end
end
local BARK, L1, L2 = V3(7.2, 9.0, 0.8), 7.6, 8.6 -- staw barkowy w układzie tułowia, długości rękawów
local KU = V3(0, 0, 1)
-- → bark, łokieć, dłoń (układ: +Y palce, −Z wnętrze), zgięcie palców
local function reka(t, s)
	local d, p, o = drzenie(t), pchniecie(t), opad(t)
	local bar = V3(s * BARK.X, BARK.Y, BARK.Z)
	local b = tulowCF(t) * (if o > 0 then V3(bar.X, mix(bar.Y, 1.2, o * o), bar.Z) else bar)
	local dl
	local tab = DLON[if s < 0 then 1 else 2]
	if s < 0 and t < PUSZCZA then -- trzyma kosę: palce owinięte od strony kamery
		local k = kosaCF(t)
		dl = k * CF(1.25, 0.2, -1.05) * CFrame.fromMatrix(ZERO, V3(0, -1, 0), V3(-1, 0, 0), V3(0, 0, -1))
	end
	local w = if dl then dl.Position else V3(s * (klucze(tab, t, 2) + 0.35 * p + 0.03 * d * sin(t * 47 + s)), klucze(tab, t, 3) + 0.03 * d * sin(t * 53 + 2 * s), klucze(tab, t, 4))
	local od = w - b
	local ile = min(od.Magnitude, L1 + L2 - 0.05)
	local kier = od.Unit
	if not dl then w = b + kier * ile end
	local a = (L1 * L1 - L2 * L2 + ile * ile) / (2 * ile)
	local bok = V3(s, mix(0.35, -0.6, o), -0.1) -- łokieć na zewnątrz i trochę w górę, nad słupkiem
	bok = (bok - kier * bok:Dot(kier)).Unit
	local lok = b + kier * a + bok * (sqrt(max(0, L1 * L1 - a * a)) * (1 - 0.6 * o))
	if dl then return b, lok, dl, 78 end
	local y = (w - lok).Unit
	local z = KU - y * KU:Dot(y)
	z = if z.Magnitude > 0.1 then z.Unit else Y
	local wzdluz = CFrame.fromMatrix(w, y:Cross(z), y, z)
	local fp = V3(-s, 0.12, 0.10).Unit -- palce w stronę dyni, grzbiet do kamery
	local zp = (KU - fp * KU:Dot(fp)).Unit
	return b, lok, wzdluz:Lerp(CFrame.fromMatrix(w, fp:Cross(zp), fp, zp), klucze(tab, t, 5)), klucze(tab, t, 6) - 8 * p
end
local function kosc(a, b) -- rękaw zwisający wzdłuż −Y od a do b; przodem do kamery
	local y = (a - b).Unit
	local x = y:Cross(KU)
	x = if x.Magnitude > 0.05 then x.Unit else V3(1, 0, 0)
	return CFrame.fromMatrix(a, x, y)
end

---------------------------------------------------------------- co widzi strzał: ząb z góry i warga z dołu, dolne zęby po bokach, a za nimi cała dynia
local ZAWIAS = V3(0, -1.6, -2.0)
local function zuchwaCF(t) return glowaCF(t) * CF(ZAWIAS * skala(t)) * KAT(rad(rozwarcie(t)), 0, 0) end
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	t = max(t, KON)
	local g, z = BRAMA * glowaCF(t), BRAMA * zuchwaCF(t)
	return { CFrame.fromMatrix(g * V3(0, -2.0, 3.6), -g.XVector, g.ZVector, -g.YVector), CFrame.fromMatrix(z * V3(0, -1.2, 5.6), z.XVector, z.ZVector, z.YVector) }
end
function M.nadgarstki(t)
	local z = BRAMA * zuchwaCF(max(t, KON))
	return { { cf = z * CF(-1.6, -0.9, 5.5), bok = 0.9, dl = 1.0 }, { cf = z * CF(1.6, -0.9, 5.5), bok = 0.9, dl = 1.0 } }
end
M.BRYLA = V3(10.4, 8.2, 7.6)
function M.tulow(t) return BRAMA * glowaCF(max(t, KON - 0.4)) * CF(0, -0.2, 0) end

---------------------------------------------------------------- piłka po obronie: siedzi w zębach, na końcu wypluta do strzelca
function M.pilka(t)
	if t <= RZUT then return BRAMA * pyskM(t) end
	local x = udzial(RZUT, WRACA, t)
	return (BRAMA * pyskM(RZUT)):Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { KL, 0.05 }, { PNACZA + 0.12, 0.10 }, { WSTAJE + 0.14, 0.12 }, { WBITA, 0.16 }, { KON, 0.26 } }
dodaj(M.WSTRZASY, if GOL then { { Moje.PEKA[1], 0.06 }, { Moje.PEKA[2], 0.08 }, { Moje.PEKA[3], 0.10 }, { PCHA, 0.42 }, { GLOWA, 0.07 }, { 12.36, 0.05 } } else { { PCHA, 0.24 }, { LAP, 0.32 }, { RZUT, 0.10 }, { ODWROT + 0.5, 0.06 } })

---------------------------------------------------------------- rozsypka po golu
local GR = 20
local function skoki(y, vy, r, cz, odb) -- pionowy ruch z odbiciami od murawy
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * GR * (y - r)))) / GR
		if cz <= l then break end
		cz -= l
		vy, y = (GR * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - GR / 2 * cz * cz)
end
-- kawałek skórki → środek w układzie łba, prędkość, promień po upadku, obroty na sekundę, kiedy maleje
local LECI = {
	SkorupaL = { V3(-2.8, 1.2, 1.2), V3(-8.5, 10, -1.5), 1.7, V3(-2.4, 1.2, 3.2), 13.0 }, SkorupaP = { V3(2.8, 1.2, 1.2), V3(10.0, 11, -4.0), 1.7, V3(-2.0, -1.4, -3.4), 12.9 },
	ZuchwaL = { V3(-2.6, -2.8, 1.2), V3(-5.5, 5.5, 2.5), 1.0, V3(2.8, 0.8, 2.0), 13.3 }, ZuchwaP = { V3(2.6, -2.8, 1.2), V3(12.0, 7.0, 0), 1.0, V3(2.4, -1.0, -2.6), 13.1 },
}

---------------------------------------------------------------- budowa
-- 1–3 limonka, 4–6 światło dyni, 7 skórka, 8 ziemia, 9 fiolet płaszcza, 10 pestka
local TONY = { RGB(226, 255, 164), RGB(170, 240, 96), RGB(96, 176, 56), RGB(255, 236, 150), RGB(255, 200, 66), RGB(255, 150, 40), RGB(232, 108, 28), RGB(112, 74, 84), RGB(136, 76, 206), RGB(255, 240, 208) }
local SWIATLO, ZIEMIA, WYBUCH = { 4, 5, 6 }, { 8, 3, 8, 2 }, { 5, 7, 4, 6, 7, 5 }
-- pnącza: miejsce, wielkość, strona zgięcia, kiedy wyrasta, zgięcia końcowe w stopniach, obrót wokół pionu
local PNACZ = {
	{ V3(-14.2, 0, -3.0), 1.25, 1, 0.00, { -10, 6, 12, 18, 24, 30, 40 }, 0.25 }, { V3(11.0, 0, 2.2), 1.25, 1, 0.07, { -12, 2, 12, 16, 26, 32, 38 }, -0.25 },
	{ V3(-8.8, 0, 8.4), 0.85, 1, 0.12, { 24, 20, 26, 30, 26, -34, -46 }, -0.35 }, { V3(10.6, 0, 7.2), 0.85, -1, 0.18, { 20, 24, 22, 32, 28, -30, -50 }, 0.35 },
}
local CZLONY = { { "Czl1", 2.45 }, { "Czl1L", 2.45 }, { "Czl1", 2.45 }, { "Czl2L", 2.45 }, { "Czl2", 2.45 }, { "Czl3", 2.10 }, { "Czub", 0 } }
local DYNIE = { { V3(-12.4, 0, 8.6), 1.05, 0.30 }, { V3(-14.6, 0, 4.0), 1.35, 0.42 }, { V3(13.4, 0, 6.4), 1.15, -0.35 } }
local STAWY = {}
for _, k in require(script.Parent.DaneDyni).kosci do STAWY[k[1]] = V3(k[3], k[4], k[5]) end
local KAWALKI = { "Pokrywa", "SkorupaL", "SkorupaP", "ZuchwaL", "ZuchwaP" }
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, k = {}, pn = {}, dy = {} }, M)
	local function bryla(d, n)
		local m = Mix.czesc(require(script.Parent[d]), n):Clone()
		m.Name, m.Transparency, m.Parent = "Dynia" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	for _, d in { "DaneDyni", "DanePlaszcza", "DaneRekawic", "DaneKosy" } do
		for _, x in require(script.Parent[d]).siatki do
			local n = x.kosc or "Kosa"
			if not (GOL and n:find("Smiech")) then s.k[n] = bryla(d, x.kosc) end
		end
	end
	s.k.ZrenicaP = bryla("DaneDyni", "Zrenica")
	for i in PNACZ do
		s.pn[i] = {}
		for j, c in CZLONY do s.pn[i][j] = bryla("DanePnaczy", c[1]) end
	end
	for i in DYNIE do s.dy[i] = { bryla("DaneDynek", "Dynka"), bryla("DaneDynek", "Buzka") } end
	local reka_ = sc.bramkarz:_poza(KL)
	s.palec = BRAMA:PointToObjectSpace(reka_.RightHand * V3(0, -0.9 * Kot.SKALA, 0)) -- tu strzela pstryknięcie
	s.stoi = BRAMA:PointToObjectSpace(reka_.LowerTorso.Position) * V3(1, 0, 1)
	s.roj = Mix.roj(dom, 84, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 6, { TONY[2], TONY[4], TONY[5] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 176, 80), false, 0, 18, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala_, cf) -- bryła z kostek (cf w układzie bramki); skala: liczba albo Vector3, 0 ją chowa
	local jest = if type(skala_) == "number" then skala_ > 0.02 else min(skala_.X, skala_.Y) > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if type(skala_) == "number" then skala_ = math.round(skala_ * 400) / 400 end
	if k.skala ~= skala_ then
		k.skala = skala_
		k.m.Size = k.b * skala_
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, k in self.k do poloz(k, 0) end
	for _, p in self.pn do for _, k in p do poloz(k, 0) end end
	for _, d in self.dy do for _, k in d do poloz(k, 0) end end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- olbrzym
local KONIEC = if GOL then PCHA else ODWROT + 0.95
local STOS = V3(-2.6, 0, -8.2) -- (gol) tu kładzie się pusty kaptur
function M:_twarz(t, jest, g, sk)
	local K = self.k
	local zapal = sprezyscie(udzial(OCZY, OCZY + 0.14, t))
	local n = naped(t)
	local zdziw = max(if GOL then gladko(PEK + 0.05, PCHA - 0.15, t) else 0, 0.75 * gladko(4.38, 4.44, t) * (1 - gladko(4.62, 4.70, t)), 0.5 * pchniecie(t), if GOL then 0 else blysk(t - RZUT, 7))
	local gniew = max(gladko(SKOK, 4.86, t) * (1 - 0.35 * gladko(KON + 0.3, KON + 0.7, t)) * (1 - (if GOL then gladko(PEK, PEK + 0.2, t) else gladko(PCHA + 0.3, LAP, t))), 0.35 * (1 - gladko(4.36, 4.42, t)), blysk(t - PCHA, 3), 0.5 * gladko(ZAMACH, TNIE, t) * (1 - gladko(WBITA, WBITA + 0.05, t)))
	local rad_ = if GOL then 0 else gladko(LAP + 0.24, LAP + 0.36, t) * (1 - gladko(DOSC, DOSC + 0.12, t))
	local pil = g:PointToObjectSpace(BRAMA:PointToObjectSpace(self.sc.pilka.m.Position))
	for i, s in { -1, 1 } do
		local N = if i == 1 then "L" else "P"
		poloz(K["Oko" .. N], if jest and zapal > 0.3 and rad_ < 0.5 then sk else 0, g)
		if K["Smiech" .. N] then poloz(K["Smiech" .. N], if jest and rad_ >= 0.5 then sk else 0, g) end
		local st = STAWY["Brew" .. N]
		poloz(K["Brew" .. N], if jest then sk else 0, g * CF((st + V3(0, 0.95 * zdziw + 0.55 * rad_ - 0.32 * gniew, 0.15 * n)) * sk) * KAT(0, 0, rad(-s * (20 * zdziw + 14 * rad_ - 5 * gniew))))
		-- źrenice pilnują piłki; w siłowaniu robi się zez
		local oko = V3(s * 2.4, 1.5, 4.22)
		local v = pil - oko
		local r = max(1.6, v.Magnitude)
		local dx, dy = math.clamp(2.2 * v.X / r, -0.85, 0.85), math.clamp(1.6 * v.Y / r, -0.55, 0.35)
		if n > 0.05 then dx, dy = dx * (1 - n) + 0.12 * n * sin(t * 60 + i), dy * (1 - n) end
		poloz(if i == 1 then K.Zrenica else K.ZrenicaP, if jest and zapal > 0.6 and rad_ < 0.5 then (0.95 - 0.22 * gniew - 0.35 * n) * sk else 0, g * CF((oko + V3(dx, dy, 0)) * sk))
	end
	return zapal
end
function M:_olbrzym(t)
	local K = self.k
	local jest = t > WSTAJE and t < KONIEC
	local tu = t - PCHA
	local g, sk, n = glowaCF(min(t, KONIEC)), skala(t), naped(t)
	local je = if jest then sk else 0
	local zapal = self:_twarz(t, jest, g, sk)
	-- skórka: kawałki rozchodzą się po szwach, przez szpary widać żar
	local roz = 0.34 * n + 0.04 * n * sin(t * 57) + 0.05 * pchniecie(t)
	local zu = g * CF(ZAWIAS * sk) * KAT(rad(rozwarcie(min(t, KONIEC))), 0, 0)
	if jest then
		poloz(K.Pokrywa, sk, g * CF(STAWY.Pokrywa * sk + V3(0, 1.5 * roz, 0)) * KAT(0, 0, 0.10 * n * sin(t * 31)))
		poloz(K.SkorupaL, sk, g * CF(-roz, 0.35 * roz, 0.3 * roz) * KAT(0, 0, 0.05 * n))
		poloz(K.SkorupaP, sk, g * CF(roz, 0.35 * roz, 0.3 * roz) * KAT(0, 0, -0.05 * n))
		poloz(K.ZuchwaL, sk, zu * CF(-roz, -0.4 * roz, 0))
		poloz(K.ZuchwaP, sk, zu * CF(roz, -0.4 * roz, 0))
	elseif GOL and tu >= 0 then
		local h = (1 - exp(-0.9 * tu)) / 0.9
		for nazwa, w in LECI do
			local p0 = g * w[1]
			local l = min(tu, 1.5)
			local mn = mix(1, 0.55, gladko(0.05, 0.55, tu)) -- w locie maleją, żeby po golu nie zasłaniały bramki
			local p = V3(p0.X + w[2].X * h, skoki(p0.Y, w[2].Y, w[3] * 0.55, tu, 0.36), p0.Z + w[2].Z * h)
			local ob = w[4] * ((1 - exp(-1.5 * l)) / 1.0)
			local st = STAWY[nazwa] - w[1]
			poloz(K[nazwa], sk * mn * (1 - gladko(w[5], w[5] + 0.45, t)), CF(p) * KAT(ob.X, ob.Y, ob.Z) * g.Rotation * CF(st * mn))
		end
	else
		for _, x in KAWALKI do poloz(K[x], 0) end
	end
	-- pokrywka leci wysoko i siada bramkarzowi na głowie jak czapka
	if GOL and tu >= 0 then
		local cz = self.sc.bramkarz.glowaCF * CF(0, 1.46 * Kot.SKALA, 0.02) * KAT(0, pi, 0)
		cz = BRAMA:ToObjectSpace(cz)
		local gorny = g * CF(STAWY.Pokrywa * 1.1)
		if t < GLOWA then
			local x = udzial(PCHA, GLOWA, t)
			local p = gorny.Position:Lerp(cz.Position, x) + V3(0, 4 * 5.6 * x * (1 - x), 0)
			poloz(K.Pokrywa, mix(1.1, 0.60, gladko(0.2, 1, x)), CF(p) * KAT(-4 * pi * x, 0, 0.9 * sin(pi * x)) * cz.Rotation:Lerp(CFrame.identity, 1 - x))
		else
			local e = t - GLOWA
			local zdj = t - (Czas.OTRZ + 0.16) -- przy otrząsaniu spada
			local gn = 0.16 * exp(-9 * e) * sin(26 * e)
			if zdj <= 0 then poloz(K.Pokrywa, V3(0.60 * (1 + gn), 0.60 * (1 - gn), 0.60 * (1 + gn)), cz * KAT(0.06 + 0.10 * exp(-3 * e) * sin(9 * e), 0, 0.12))
			else
				local c2 = self.zdjeta or cz
				poloz(K.Pokrywa, 0.60 * (1 - gladko(0.45, 0.85, zdj)), CF(c2.X + 4.5 * zdj, skoki(c2.Y, 6, 0.4, zdj, 0.4), c2.Z + 2.5 * zdj) * KAT(3 * zdj, 0, -5 * zdj))
			end
		end
	end
	-- żar
	local zar = if jest then gladko(OCZY + 0.02, OCZY + 0.16, t) * (0.97 + 0.03 * sin(9 * Tempo.gra(t)) + 0.10 * n) else 0
	if GOL and tu >= 0 then zar = 1.12 * (1 - gladko(0.02, 0.17, tu)) end
	poloz(K.Zar, zar * sk, g)
	-- kaptur
	if jest or GOL and t >= PCHA then
		local fal = 0.02 * sin(3.1 * Tempo.gra(t)) * (1 - opad(t))
		if tu < 0 or not GOL then poloz(K.Kaptur, sk, g * CF(0, 0.1 + 0.5 * roz, -0.2) * KAT(fal - 0.05 * n, 0, fal))
		else -- podskakuje od wybuchu i spływa na stos
			local x = udzial(PCHA, 12.02, t)
			local a, y = g.Position, 0
			y = if x < 0.36 then mix(a.Y, a.Y + 5.2, wyjscie(x / 0.36, 2)) else mix(a.Y + 5.2, 3.4, ((x - 0.36) / 0.64) ^ 1.7)
			local e = t - 12.02
			local pl = if e > 0 then 0.10 * exp(-6 * e) * cos(16 * e) else 0
			local ku = zwrot(STOS, 0.8)
			local zni = gladko(13.9, 14.9, t)
			local s_ = mix(1, 0.86, gladko(0.4, 1, x))
			poloz(K.Kaptur, V3(s_ * (1 + pl), mix(1, 0.70, gladko(0.55, 1, x)) * (1 - pl), s_), CF(mix(a.X, STOS.X, gladko(0, 1, x)) + 1.0 * sin(7 * x) * (1 - x), y - 8 * zni, mix(a.Z, STOS.Z, wyjscie(x, 2)))
				* KAT(-0.45 * sin(pi * min(1, x * 1.6)) + 0.10 * gladko(0.8, 1, x), ku * x, 0.30 * sin(8 * x) * (1 - x) - 0.10 * gladko(0.7, 1, x)))
		end
	else
		poloz(K.Kaptur, 0)
	end
	-- płaszcz i rękawy
	local o = opad(t)
	local plaszcz = t > WSTAJE and (GOL and t < 14.9 or t < KONIEC + 0.05)
	local zni = if GOL then gladko(13.9, 14.9, t) else 0
	local sy = mix(1, 0.17, o * o) + (if o >= 1 then 0.05 * exp(-6 * (t - 11.86)) * cos(17 * (t - 11.86)) else 0)
	poloz(K.Plaszcz, if plaszcz then (if o > 0 then V3(1 + 0.12 * o, sy, 1 + 0.10 * o) else 1) else 0, tulowCF(t) * CF(0, -3 * zni, 0))
	for i, s in { -1, 1 } do
		local N, D = if i == 1 then "L" else "P", if i == 1 then "P" else "L" -- lewa na ekranie dłoń ma kciuk od środka
		local b, lok, dl, palce = reka(t, s)
		local wd = 1 - 0.42 * o
		local sr = if plaszcz then (if o > 0 then V3(wd, 1, wd) else 1) else 0
		local dz = V3(0, -3 * zni, 0)
		poloz(K["Ramie" .. N], if o >= 1 then 0 else sr, kosc(b, lok) + dz)
		poloz(K["Przed" .. N], sr, kosc(lok, dl.Position) + dz)
		poloz(K["Dlon" .. D], if plaszcz then 1 else 0, dl + dz)
		poloz(K["Palce" .. D], if plaszcz then 1 else 0, dl * CF(0, 2.45, 0) * KAT(rad(-palce), 0, 0) + dz)
	end
	poloz(K.Kosa, if t > WSTAJE and (GOL and t < 14.6 or not GOL and t < ODWROT + 0.9) then 1 else 0, kosaCF(t))
	-- (gol) w pustym kapturze otwierają się oczy, mrugają i chowają się
	if GOL and t > PCHA then
		local x = sprezyscie(udzial(OCZKA, OCZKA + 0.16, t)) * (1 - gladko(13.7, 13.9, t))
		for _, m in { 12.92, 13.04 } do x *= 1 - 0.95 * exp(-((t - m) / 0.035) ^ 2) end
		local c = K.Kaptur.cf
		for i, s in { -1, 1 } do
			local N = if i == 1 then "L" else "P"
			poloz(K["Oko" .. N], if x > 0.05 and c then V3(0.62, 0.62 * x, 0.62) else 0, (c or CF()) * CF(0.02 * s, -1.6, -2.4))
			poloz(K["Brew" .. N], 0)
		end
		poloz(K.Zrenica, 0)
		poloz(K.ZrenicaP, 0)
	end
end

---------------------------------------------------------------- pnącza i małe dynie
local KON_PN = if GOL then 13.2 else ODWROT + 0.10
function M:_ziemia(t)
	local g = Tempo.gra(t)
	local szarp = 0
	for _, s in { WBITA, KON, PCHA, if GOL then 12.02 else LAP } do if t > s then szarp += exp(-4.5 * (t - s)) * sin(17 * (t - s)) end end
	for i, w in PNACZ do
		local nagle = GOL and i > 2 -- dwa niższe chowają się zaraz po wybuchu: miejsce w limicie na popis strzału po golu
		local od, kon = PNACZA + w[4], if nagle then PCHA + 0.62 + 0.06 * (i - 3) else KON_PN + 0.10 * i
		local u, z = udzial(od, od + 0.62, t), gladko(kon, kon + (if nagle then 0.30 else 0.80), t)
		local jest = t > od and z < 0.999
		local sk = w[2]
		local wys = -5.0 * (1 - wyjscie(u, 3)) * sk - 11 * sk * z
		local cf = CF(w[1] + V3(0, wys - 0.5, 0)) * KAT(0, w[6] + zwrot(w[1], 0.5, self.widok), 0) * KAT(rad(10) * (1 - u), 0, 0)
		for j, c in CZLONY do
			local x = sprezyscie(udzial(od + 0.05 + 0.055 * j, od + 0.42 + 0.075 * j, t)) * (1 - z)
			local kat = mix(58, w[5][j], x) * w[3]
			if i < 3 and j > 2 then kat += 2.6 * sin(1.6 * g + 0.8 * j + 2 * i) + 4.0 * szarp * (0.4 + 0.12 * j) * w[3] end -- kołyszą się górne człony dużych pnączy, reszta po wyrośnięciu stoi (limit ruchomych części)
			cf *= KAT(0, 0, rad(kat))
			local s = sk * (1 - 0.018 * j) -- każdy człon odrobinę mniejszy: ścianki na zakładkę nie migocą
			poloz(self.pn[i][j], if jest then s else 0, cf)
			cf *= CF(0, c[2] * sk, 0)
		end
	end
	for i, w in DYNIE do
		local od = DYNKI + 0.09 * i
		local x = sprezyscie(udzial(od, od + 0.26, t)) * (1 - gladko(KON_PN + 0.2 + 0.1 * i, KON_PN + 0.6 + 0.1 * i, t))
		local skok = 0
		for _, s in { WBITA, KON, PCHA, if GOL then GLOWA else LAP } do
			local e = (t - s - 0.03 * i) / 0.34
			if e > 0 and e < 1 then skok = max(skok, 4 * e * (1 - e)) end
		end
		local zar = x > 0.3 and (if GOL then t < 13.0 + 0.1 * i else true)
		local sm = if not GOL and t > LAP then 0.10 * sin(11 * t + i) * gladko(LAP, LAP + 0.2, t) * (1 - gladko(12.8, 13.2, t)) else 0 -- chichoczą
		local cf = CF(w[1] + V3(0, 1.1 * skok, 0)) * KAT(0, w[3] + zwrot(w[1], 0.6, self.widok), sm + 0.13 * skok * (if i % 2 == 0 then 1 else -1))
		local q = 0.10 * sin(pi * skok)
		local s = V3(w[2] * x * (1 - q), w[2] * x * (1 + q), w[2] * x * (1 - q))
		poloz(self.dy[i][1], if x > 0.02 then s else 0, cf)
		poloz(self.dy[i][2], if zar and x > 0.02 then s else 0, cf)
	end
end

---------------------------------------------------------------- rój: łuk światła, ziemia, iskry, pestki
local NZ, NW = 28, 18 -- kostki łuku: brzeg ostrza i środek
function M:_roj(t, ku)
	local roj, d = self.roj, t - PCHA
	local function fala(od, dl, p, R, n, bok, ton) -- płaska fala na murawie
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, BRAMA * CF(p.X, 0.25, p.Z), R * (0.12 + 0.88 * wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.35, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = 3 })
		end
	end
	local function krag(p, od, dl, R0, R1, n, bok, ton) -- fala przodem do kamery
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, CFrame.lookAlong(BRAMA * p, BRAMA:VectorToWorldSpace(ku)) * KAT(pi / 2, 0, 0), mix(R0, R1, wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.4, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = 3 })
		end
	end
	-- 1. PSTRYK: iskry z łapy i zielona fala biegnąca po murawie
	Mix.wybuch(roj, 8, BRAMA * self.palec, t - KL, { zas = 2.6, zyc = 0.55, bok = 0.36, spad = 4, kier = Y * 1.0, ton = { 1, 2, 4 }, ziarno = 3, dol = false })
	fala(KL + 0.03, 0.56, self.stoi, 8.5, 16, 0.74, { 2, 1, 3 })
	-- 2. PNĄCZA rozrywają murawę
	for i, w in PNACZ do
		Mix.wybuch(roj, 8, BRAMA * (w[1] + V3(0, 0.2, 0)), t - PNACZA - w[4], { zas = 2.8, zyc = 0.70, bok = 0.68, spad = 14, kier = Y * 5, ton = ZIEMIA, ziarno = 10 + i })
	end
	-- 3. OLBRZYM WSTAJE: strzępy fioletu i ziemi zza bramki
	Mix.wybuch(roj, 18, BRAMA * V3(0, 3, -5), t - WSTAJE - 0.10, { zas = 8, zyc = 1.0, bok = 0.75, spad = 14, kier = Y * 6, ton = { 9, 8, 9, 2 }, ziarno = 11, skad = function(i) return BRAMA.XVector * (14 * (los(i, 14) - 0.5)) end })
	local g = glowaCF(min(t, KONIEC))
	if t > OCZY and t < OCZY + 0.6 then Mix.wybuch(roj, 8, BRAMA * (g * V3(0, -1.5, 4.4)), t - OCZY - 0.05, { zas = 4, zyc = 0.5, bok = 0.34, spad = 2, ton = SWIATLO, ziarno = 5, dol = false }) end
	-- 4. ŁUK ŚWIATŁA za ostrzem; potem kostki po kolei wpadają do otwartej paszczy
	if t > TNIE - 0.03 and t < KON then
		local k = min(t, WBITA)
		local cel = pyskM(t) + V3(0, 0, -0.6)
		for w = 1, 2 do
			local n, loc = if w == 1 then NZ else NW, if w == 1 then V3(-6.3, 4.3, 0.1) else V3(-4.3, 5.9, 0)
			for i = 1, n do
				local x = (i - 0.5) / n
				local tau = TNIE - 0.04 + (WBITA - TNIE + 0.02) * x ^ 0.62
				if tau <= k then
					local q = kosaCF(tau) * loc
					local wiek = t - tau
					local od = 4.56 + 0.17 * x + 0.03 * los(i, w)
					local z = udzial(od, od + 0.21, t)
					local bok = (if w == 1 then 1.86 else 1.70) * sin(pi * (0.12 + 0.80 * x)) ^ 0.7 * min(1, 0.4 + wiek * 14) * (1 - 0.18 * gladko(0, 0.4, wiek))
					q = q:Lerp(cel, z * z) + V3(0, 1.6 * sin(pi * z * z), 1.2 * sin(pi * z * z))
					roj:grupa(BRAMA * q)
					roj:kostka(BRAMA * q, bok * (1 - 0.62 * z) * (if z >= 1 then 0 else 1) * (if i % 2 == 0 then 1 else 0.92), if w == 1 then (if i % 4 == 0 then 1 else 4) else (if i % 3 == 0 then 6 else 5))
				end
			end
		end
	end
	Mix.wybuch(roj, 10, BRAMA * (WBIL * V3(1, 0, 1) + V3(0, 0.2, 0)), t - WBITA, { zas = 3.4, zyc = 0.6, bok = 0.72, spad = 13, kier = Y * 5, ton = ZIEMIA, ziarno = 19 })
	-- 5. KŁAP
	krag(P0 + ku * 0.9, KON, 0.5, 1.8, 6.8, 16, 0.70, { 4, 5, 6 })
	Mix.wybuch(roj, 12, PK, t - KON, { zas = 5.0, zyc = 0.8, bok = 0.44, spad = 6, kier = BRAMA.ZVector * 1.8 + Y * 1.2, ton = { 5, 4, 6, 2 }, ziarno = 21 })
	for i, s in PCHNIECIA do Mix.wybuch(roj, 10, PK, t - s, { zas = 3.6, zyc = 1.1, bok = 0.36, spad = 5, kier = Y * 1.4, ton = SWIATLO, ziarno = 30 + i }) end
	-- 6. SIŁOWANIE: iskry z żaru wylatują bokami paszczy i unoszą się; po obronie już tylko leniwie
	local wre = gladko(KON + 0.35, KON + 0.7, t) * (if GOL then 1 - gladko(PCHA - 0.03, PCHA, t) else mix(1, 0.7, gladko(PCHA, LAP, t)) * (1 - gladko(DOSC, DOSC + 0.3, t)))
	if wre > 0.05 then
		local gg = Tempo.gra(t)
		for i = 1, 14 do
			local a, b = los(i, 31), los(i, 32)
			local x = (gg * (0.42 + 0.25 * a) + b) % 1
			local s = if i % 2 == 0 then 1 else -1
			local q = g * V3(s * (1.4 + 2.4 * a + 1.4 * x), -2.6 + 0.5 * b + 3.6 * x * x, 4.1 + 1.5 * x)
			roj:grupa(BRAMA * q)
			roj:kostka(BRAMA * q, wre * (0.18 + 0.22 * b) * gladko(0, 0.15, x) * (1 - gladko(0.5, 1, x)), i % 3 + 4)
		end
	end
	if GOL then
		-- 7a. światło strzela przez szwy
		local n = naped(t)
		if n > 0 and d < 0 then
			for i = 1, 14 do
				local a = i * 2.39996
				local w = min(1, n * 1.3) * gladko(0.05 * i - 0.05, 0.05 * i + 0.25, n)
				local kier = V3(cos(a), 0.85 * sin(a), 0.45).Unit
				local dl = (1.2 + 2.4 * los(i, 9)) * w * (0.85 + 0.15 * sin(t * 40 + i))
				if w > 0.03 then
					local p = g * V3(kier.X * 4.6, kier.Y * 3.7 - 0.4, 2.6)
					roj:grupa(BRAMA * p, BRAMA.Rotation * CFrame.lookAlong(ZERO, kier))
					roj:kostka(BRAMA * (p + kier * dl * 0.5), V3(0.34 * w, 0.34 * w, dl), i % 3 + 4)
				end
			end
		end
		-- 7b. BUM: skórka, światło, pestki
		local sr = g.Position
		Mix.wybuch(roj, 22, BRAMA * sr, d, { zas = 10.5, zyc = 0.66, bok = 0.90, spad = 12, odRazu = true, kier = Y * 3.0 - BRAMA.ZVector * 1.2, ton = WYBUCH, ziarno = 12, skad = function(i)
			return BRAMA:VectorToWorldSpace(Mix.kula(i, 22) * V3(3.6, 2.8, 2.4))
		end })
		krag(sr + ku * 2, PCHA, 0.42, 2.4, 11.5, 14, 1.25, { 4, 5, 6 })
		if d > 0 and d < 2.0 then
			local h = (1 - exp(-1.1 * d)) / 1.1
			for i = 1, 14 do
				local a, b, c = los(i, 61), los(i, 62), los(i, 63)
				local kat = (i + 0.6 * a) / 14 * 2 * pi
				local v = V3(cos(kat) * (6 + 7 * b), 7 + 10 * c, 3.5 + 5 * sin(kat) * 0.6 + 2 * a)
				local p = V3(sr.X + 1.5 * cos(kat) + v.X * h, skoki(sr.Y - 1, v.Y, 0.14, d, 0.32), sr.Z + 1.5 + v.Z * h)
				local w = min(1, d * 12) * (1 - gladko(1.35, 1.95, d + 0.3 * a))
				local l = min(d, 1.1)
				roj:grupa(BRAMA * p, BRAMA.Rotation * KAT(9 * (a - 0.5) * l, 8 * b * l, 10 * (c - 0.5) * l))
				roj:kostka(BRAMA * p, V3(0.44, 0.24, 0.80) * w, 10)
			end
		end
		-- 7c. płaszcz siada: kłęby kurzu i iskry z pustego kaptura
		for j = 0, 2 do
			local x = udzial(11.62 + 0.10 * j, 12.45 + 0.10 * j, t)
			Mix.klab(roj, 5, BRAMA * V3(({ -7.5, 8.5, 1 })[j + 1], 1.2 + 1.2 * x, -5.5), 2.5, x, 50 + j, { 9, 9, 8 })
		end
		Mix.wybuch(roj, 12, BRAMA * (self.czapka or P0), t - GLOWA, { zas = 2.8, zyc = 0.7, bok = 0.32, spad = 9, kier = Y * 1.6, ton = { 10, 7, 5 }, ziarno = 43 })
	else
		-- 8a. ZATRZASKUJE ZĘBY: błysk przez zęby
		krag(P0 + ku * 0.9, PCHA, 0.42, 1.8, 7.6, 16, 0.95, { 4, 6, 5 })
		Mix.wybuch(roj, 14, PK, d, { zas = 5.4, zyc = 0.66, bok = 0.54, spad = 7, kier = BRAMA.ZVector * 2 + Y * 1.2, ton = { 5, 4, 6, 7 }, ziarno = 17 })
		-- 8b. BRODA NA MURAWĘ
		local s0 = V3(-0.9, 0, 5.5)
		fala(LAP, 0.6, s0, 9.5, 16, 1.0, { 2, 1, 8 })
		Mix.wybuch(roj, 16, BRAMA * (s0 + V3(0, 0.3, 0)), t - LAP, { zas = 5.4, zyc = 0.85, bok = 0.62, spad = 11, kier = Y * 3.4, ton = { 8, 3, 2, 8 }, ziarno = 19, skad = function(i) return BRAMA:VectorToWorldSpace(V3(9 * (los(i, 91) - 0.5), 0, 5 * (los(i, 92) - 0.5))) end })
		-- 8c. PTFU: pestki lecą za piłką
		local e = t - RZUT
		if e > 0 and e < 0.95 then
			local p0 = pyskM(RZUT)
			for i = 1, 14 do
				local a, b, c = los(i, 71), los(i, 72), los(i, 73)
				local h = (1 - exp(-2.0 * e)) / 2.0
				local p = V3(p0.X + 9 * (a - 0.5) * h, max(0.14, p0.Y + (3 + 6 * b) * e - 10 * e * e), p0.Z + (8 + 12 * c) * h)
				roj:grupa(BRAMA * p, BRAMA.Rotation * KAT(9 * a * e, 7 * b * e, 5 * c * e))
				roj:kostka(BRAMA * p, V3(0.36, 0.20, 0.64) * (min(1, e * 14) * (1 - gladko(0.55, 0.95, e))), if i % 3 == 0 then 5 else 10)
			end
		end
		-- 8d. ZAPADA SIĘ w ziemię
		for i = 1, 3 do
			local x = udzial(ODWROT + 0.30 + 0.10 * i, ODWROT + 1.10 + 0.05 * i, t)
			Mix.klab(roj, 8, BRAMA * V3(({ -5.5, 5.5, 0 })[i], 0.8 + 2.0 * sin(pi * min(1, 1.15 * x)), ({ -2, -2, 3.5 })[i]), 2.6, x, 60 + i, { 9, 9, 8 })
		end
	end
end
function M:_swietliki(t, ku) -- krzyżyki: pstryknięcie, potem świetliki krążą leniwie wokół pnączy
	local gw, g = self.gw, Tempo.gra(t)
	local rot = BRAMA.Rotation * CFrame.lookAlong(ZERO, -ku)
	local e = t - KL
	if e > 0 and e < 0.55 then
		for i = 1, 5 do
			local a = i / 5 * 2 * pi + 0.4
			local p = BRAMA * (self.palec + V3(cos(a), sin(a), 0.3) * (0.5 + 2.4 * wyjscie(e / 0.55, 3)))
			gw:grupa(p, rot * KAT(0, 0, 2 * e))
			gw:kostka(p, 0.95 * (1 - gladko(0.25, 1, e / 0.55)), i % 3 + 1)
		end
		return
	end
	local jest = gladko(DYNKI + 0.2, DYNKI + 0.8, t) * (1 - gladko(14.0, 14.8, t))
	if jest < 0.03 then return end
	for i = 1, 6 do
		local a, b, c = los(i, 51), los(i, 52), los(i, 53)
		local s = if i % 2 == 0 then 1 else -1
		local p = BRAMA * V3(s * (8.5 + 5 * a + 1.2 * sin(0.9 * g + 6 * b)), 2.0 + 8 * b + 0.8 * sin(1.3 * g + 5 * c), 1 + 7 * c + 0.8 * cos(0.8 * g + 4 * a))
		gw:grupa(p, rot * KAT(0, 0, 0.5 * sin(g + i)))
		gw:kostka(p, jest * (0.40 + 0.35 * c) * (0.62 + 0.38 * sin(2.1 * g + 2.4 * i)), i % 3 + 1)
	end
end

function M:_rysuj(t)
	if GOL and not self.czapka then -- dwa miejsca z ruchu bramkarza: głowa przy uderzeniu i chwila zrzucenia pokrywki
		local z = function(c) return BRAMA:ToObjectSpace(c * CF(0, 1.46 * Kot.SKALA, 0.02) * KAT(0, pi, 0)) end
		self.czapka = z(self.sc.bramkarz:_poza(GLOWA).Head).Position
		self.zdjeta = z(self.sc.bramkarz:_poza(Czas.OTRZ + 0.16).Head)
	end
	local ku = BRAMA:VectorToObjectSpace(L.gdzieKamera() - PK).Unit
	self:_ziemia(t)
	self:_olbrzym(t)
	self.roj:zacznij()
	self:_roj(t, ku)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_swietliki(t, ku)
	self.gw:skoncz()
	local jest = gladko(OCZY, OCZY + 0.3, t) * (1 - (if GOL then gladko(PCHA + 0.05, 11.6, t) else gladko(ODWROT, ODWROT + 0.6, t)))
	self.lampaZ.CFrame = CF(BRAMA * (if t < WSTAJE then self.palec else pyskM(min(t, KONIEC)) + V3(0, 0.6, 3.4)))
	self.lampa.Brightness = 0.7 * jest + 0.9 * blysk(t - KL, 5) + 0.7 * blysk(t - KON, 6) + 0.8 * naped(t) * (if t < PCHA then 1 else 0) + 1.0 * blysk(t - PCHA, 5)
end
function M:ustaw(t)
	self.widok = widokSilowania(BRAMA:PointToObjectSpace(L.P(U.O))) -- przez całą scenę ten sam
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.3 * blysk(t - KL, 7), 0.4 * blysk(t - WBITA + 0.1, 6), 0.55 * blysk(t - KON, 6), 0.3 * (if t < PCHA then naped(t) else 0), (if GOL then 0.9 else 0.6) * blysk(t - PCHA, 6))
end
return M
