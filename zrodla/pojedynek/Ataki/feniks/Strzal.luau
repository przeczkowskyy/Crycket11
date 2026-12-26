--!native
--!optimize 2
-- STRZAŁ „PHOENIX FLARE”: wokół piłki wiruje popiół i układa się w gniazdo, zapala się krąg ognia, a za piłką wstaje feniks i rozkłada skrzydła. Wiruje w piłkę,
-- po kopnięciu wybucha z niej, niesie ją w szponach coraz wyżej, zawisa nad boiskiem i ze złożonymi skrzydłami pikuje na obronę.
-- Siłowanie: bije skrzydłami, przygasa, okrywa się nimi i odradza się większy. Gol: machnięcie wbija piłkę, z bramki strzela wachlarz piór, feniks wzlatuje nad nią
-- z rozpostartymi skrzydłami i odlatuje w niebo. Obrona: zwęgla się, kruszy od końców skrzydeł i rozsypuje w popiół i pióra. Rzeźby robi modele/skille/feniks.py, resztę Mix.luau.
-- Umowa jest w KONTRAKT.md. Z obrony strzał bierze tylko lapy(t).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneOgnia)
local DaneF = require(script.Parent.DaneFeniksa)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- Kostki roju świecą, a bloom rozjaśnia je jeszcze w grze, dlatego tony są nasycone i bez bieli: 1 mały rdzeń, 2 złoto, 3 bursztyn, 4 pomarańcz, 5 czerwień, 6 karmin;
-- popiół: 7 jasny, 8 średni, 9 ciemny (też przyciemniony, żeby nie świecił)
local TONY = { RGB(255, 208, 92), RGB(255, 178, 36), RGB(255, 146, 20), RGB(255, 104, 14), RGB(222, 50, 24), RGB(156, 20, 44), RGB(150, 140, 172), RGB(104, 92, 130), RGB(66, 54, 92) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili feniks siłuje się z obroną
local TE = if GOL then Czas.U2 else Czas.SM -- piłka w siatce albo koniec feniksa
local ZAPLON, WSTAJE, ROZWIJA = 1.22, 1.42, 2.12 -- krąg ognia, feniks wyłania się z popiołu, skrzydła otwierają się z trzaskiem
local WIR, W_PILCE = 2.62, 3.03 -- wiruje w piłkę
local NUR = 4.36 -- składa skrzydła i pikuje
local GASNIE, POPIOL, ODRADZA = 7.20, 8.40, 9.42 -- przygasa, okryty skrzydłami, wybucha na nowo
local STAJE, ODLOT = TE + 0.34, 12.92 -- (gol) nad bramką z rozpostartymi skrzydłami, odlatuje w niebo
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna

---------------------------------------------------------------- tor piłki: stromo w górę szerokim łukiem w lewo, zawis pod chmurami, nurkowanie
-- chwila, część drogi do obrony, wysokość, przesunięcie w bok
local LOT = {
	{ U1, 0, B0.Y, 0 }, { U1 + 0.12, 0.05, B0.Y + 1.0, -0.2 }, { U1 + 0.38, 0.23, 4.1, -1.4 }, { U1 + 0.72, 0.44, 5.9, -3.0 }, { 4.10, 0.58, 6.5, -3.6 }, { NUR, 0.67, 6.8, -3.0 },
	{ 4.62, 0.79, 6.2, -1.6 }, { KON, 1, PK.Y, 0 }, { KON + 0.2, 1.18, PK.Y - 2.6, 0.8 },
}
local function lot(t)
	local x = klucze(LOT, t, 2)
	return V3(mix(B0.X, PK.X, x), klucze(LOT, t, 3), mix(B0.Z, PK.Z, x)) + R * klucze(LOT, t, 4)
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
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
local NIES0, NIES1 = 13.85, WRACA -- (gol) piłka wraca do strzelca jednym wysokim łukiem, jakby niosło ją gorące powietrze
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- leży w gnieździe jak jajo; podskakuje, gdy wpada w nią feniks
		return V3(B0.X, mix(RP, B0.Y, gladko(0.6, 1.2, t)) + 0.10 * gladko(ZAPLON, ZAPLON + 0.3, t) * (0.5 + 0.5 * sin(t * 9)) * (1 - gladko(W_PILCE - 0.1, U1, t)) + 0.45 * sin(pi * udzial(W_PILCE - 0.22, U1, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		local s = 1 - 0.7 * gladko(GASNIE, POPIOL, t) * (1 - gladko(ODRADZA - 0.1, ODRADZA, t))
		return PK + (BX * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BZ * (0.10 * sin(t * 23))) * s
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then
		local x = udzial(PCHA, TE, t)
		return PK:Lerp(T, x ^ 1.3) + Y * (1.1 * 4 * x * (1 - x))
	end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X + 0.7 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (5.6 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 5.2, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { ZAPLON, 0 }, { WIR, 0.6 }, { U1, 4.2 }, { U1 + 0.25, 8 }, { NUR, 18 }, { KON, 32 }, { PCHA, 40 }, { TE, 48 }, { TE + 0.25, 50 }, { TE + 1.4, 48 }, { TE + 2.3, 14 * pi }, { NIES0, 14 * pi }, { NIES1 + 0.1, 10 * pi }, { D, 10 * pi } }
	else { { 0, 0 }, { ZAPLON, 0 }, { WIR, 0.6 }, { U1, 4.2 }, { U1 + 0.25, 8 }, { NUR, 18 }, { KON, 32 }, { PCHA, 40 }, { Czas.LAP, 45 }, { Czas.RZUT, 45 }, { WRACA, 52.5 }, { 15.7, 18 * pi }, { D, 18 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { ROZWIJA, 0.14 }, { U1, 0.18 }, { KON, 0.42 }, { ODRADZA, 0.24 } }
for _, w in if GOL then { { PCHA, 0.22 }, { TE, 0.38 }, { STAJE, 0.10 } } else { { PCHA, 0.20 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- feniks: pozy (stopnie)
-- czas, szyja, głowa: w dół/górę, w bok, dziób, czub, skrzydła w górę ×3 (ramię, przedramię, dłoń), skrzydła do przodu ×3, wachlarz ogona, ogon w górę, udo, szpony
local RUCH = {
	{ WSTAJE, 34, 20, 0, 0, -34, -72, -66, -44, 10, 0, 0, 0.2, 20, -20, 0 }, -- skulony, okryty skrzydłami
	{ WSTAJE + 0.42, 20, 6, 0, 0, -24, -66, -60, -40, 14, 0, 0, 0.3, 10, -20, 0 },
	{ ROZWIJA - 0.10, 26, 14, 10, 0, -30, -58, -54, -34, 8, 0, 0, 0.4, 0, -20, 0 }, -- zamach
	{ ROZWIJA + 0.08, -30, -44, 30, 40, 22, 6, 4, 4, 42, 28, 14, 1.25, 0, -28, 0 }, -- skrzydła otwierają się, krzyk
	{ ROZWIJA + 0.30, -24, -50, 46, 34, 6, -4, 0, -4, 32, 22, 8, 1.1, 0, -26, 0 },
	{ WIR - 0.04, -20, -50, 52, 6, 0, 8, 6, 6, 38, 24, 10, 1.0, 0, -26, 0 },
	{ WIR + 0.20, 10, -10, 20, 0, -20, -34, -40, -30, 10, 0, 0, 0.5, 0, -10, 0 },
	{ W_PILCE, 34, 10, 0, 0, -30, -70, -66, -44, 0, -10, 0, 0.2, 0, 0, 0 },
	{ U1, 20, 0, 0, 10, -30, 60, 20, 10, -50, -30, -20, 0.2, -6, 10, 10 },
	{ U1 + 0.20, -26, -6, 0, 30, -14, 0, 0, 0, 6, 4, 4, 0.8, 8, 8, 6 },
	{ 4.02, -22, -4, 0, 4, -12, 0, 0, 0, 6, 4, 4, 0.8, 10, 8, 6 },
	{ 4.20, -30, -14, 0, 36, 10, 14, -6, -4, 12, 6, 6, 1.15, 12, 4, 6 }, -- zawis: rozpięty jak latawiec, krzyk
	{ NUR + 0.02, -16, 6, 0, 16, -4, 30, 6, 0, 4, -4, 0, 0.9, 6, 6, 6 },
	{ NUR + 0.18, 34, -16, 0, 0, -34, 16, -20, -10, -52, -26, -16, 0.15, 2, 24, 14 }, -- strzała
	{ KON - 0.16, 36, -18, 0, 6, -36, 14, -20, -10, -54, -26, -16, 0.15, 2, 24, 14 },
	{ KON - 0.02, -18, -22, 0, 38, 18, 58, 8, 6, 8, 10, 8, 1.2, -16, 14, 6 }, -- hamuje: skrzydła w górze, szpony do przodu
	{ KON + 0.12, 6, -26, 0, 46, 10, 34, 4, 0, 6, 4, 4, 1.1, -22, 4, 0 },
	{ KON + 0.40, -4, -30, 0, 22, 4, 52, 6, 2, 8, 4, 2, 0.9, -20, 8, 0 }, -- siłowanie (bicie skrzydeł dokłada ustaw)
	{ GASNIE, -4, -30, 0, 14, 0, 50, 6, 2, 8, 4, 2, 0.9, -20, 8, 0 },
	{ POPIOL - 0.4, 20, 4, 0, 6, -24, 20, -14, -10, 0, -8, -4, 0.45, -8, 8, 0 },
	{ POPIOL, 40, 34, 0, 0, -40, -46, -50, -36, 8, 0, 0, 0.15, 6, 8, 0 }, -- okrywa piłkę i siebie
	{ ODRADZA - 0.10, 46, 40, 0, 0, -44, -54, -58, -42, 8, 0, 0, 0.1, 8, 8, 0 },
	{ ODRADZA + 0.08, -34, -44, 0, 50, 26, 66, 12, 8, 20, 14, 10, 1.4, -26, 6, 0 }, -- odrodzony!
	{ ODRADZA + 0.40, -14, -34, 0, 30, 8, 52, 8, 4, 10, 6, 4, 1.1, -22, 8, 0 },
}
local function dodaj(w) for _, x in w do table.insert(RUCH, x) end end
if GOL then
	dodaj({
		{ PCHA - 0.30, -10, -34, 0, 24, 6, 54, 8, 4, 10, 6, 4, 1.1, -22, 8, 0 },
		{ PCHA - 0.06, -30, -40, 0, 48, 20, 82, 16, 10, 6, 0, 0, 1.2, -26, 20, 6 }, -- skrzydła najwyżej
		{ PCHA + 0.10, 10, -18, 0, 40, -20, -40, -26, -22, 20, 10, 6, 0.9, 6, -26, -10 }, -- machnięcie do przodu: szpony puszczają piłkę
		{ PCHA + 0.30, -24, -8, 0, 10, -24, -14, -10, -10, -30, -20, -10, 0.4, 0, 20, 6 }, -- w górę
		{ STAJE - 0.10, -10, -20, -20, 0, -20, -40, -46, -30, 12, 0, 0, 0.5, 0, -20, 0 },
		{ STAJE + 0.08, -30, -46, -40, 46, 24, 8, 4, 4, 30, 18, 6, 1.35, 0, -28, 0 }, -- herb: skrzydła rozpostarte
		{ STAJE + 0.40, -22, -54, -56, 26, 6, -4, 0, -2, 18, 14, 0, 1.15, 0, -26, 0 },
		{ 12.24, -22, -54, -56, 6, 2, -4, 0, -2, 20, 14, 0, 1.15, 0, -26, 0 },
		{ 12.46, -26, -46, 10, 44, 16, 0, 0, 0, 28, 18, 4, 1.25, 0, -26, 0 }, -- ostatni krzyk, prosto do widza
		{ ODLOT - 0.10, 4, -30, 0, 0, -10, -30, -30, -20, 20, 10, 0, 0.7, 0, -20, 0 }, -- ugina się
		{ ODLOT + 0.10, 20, 10, 0, 0, -30, -8, -10, -10, -56, -28, -16, 0.15, 0, 10, 0 }, -- w niebo
	})
end
local NK = #RUCH[1]
local SK = { { U1, 0.5 }, { U1 + 0.30, 1.72 }, { 4.0, 1.62 }, { NUR, 1.66 }, { NUR + 0.2, 1.9 }, { KON, 1.95 }, { GASNIE, 1.95 }, { POPIOL, 1.72 }, { ODRADZA - 0.12, 1.66 }, { ODRADZA + 0.12, 2.50 }, { ODRADZA + 0.45, 2.28 }, { PCHA, 2.28 }, { STAJE + 0.1, 2.55 }, { D, 2.55 } } -- po odrodzeniu większy

-- 0–1: ile w nim ognia. Przygasa do żaru i zapala się na nowo.
local function zar(t)
	if t < ROZWIJA then return mix(0.25, 1, gladko(ROZWIJA - 0.45, ROZWIJA + 0.02, t)) end
	return 1 - 0.92 * gladko(GASNIE, POPIOL, t) * (1 - gladko(ODRADZA - 0.10, ODRADZA + 0.02, t))
end
-- Barwy ptaka: pełny ogień to biel (obrazek cegiełek zostaje), przygaszony i zwęglony; końcówki z neonu żarzą się dłużej niż reszta
local CIEMNY, WEGIEL, BIEL = RGB(140, 52, 52), RGB(74, 56, 74), Color3.new(1, 1, 1)
local CIEMNY_N, WEGIEL_N = RGB(214, 92, 60), RGB(200, 74, 54)
local ROZSYP = 0.12 -- (obrona) tyle po SM zaczyna się kruszyć
local function kruszy(nazwa) -- kolejność kruszenia: od końców skrzydeł i ogona do tułowia
	if nazwa:find("^Konc") then return 0 elseif nazwa:find("^Dlon") or nazwa:find("^Lotki") or nazwa == "CzubKon" then return 0.07 end
	if nazwa:find("^Przed") or nazwa:find("^Ogon") or nazwa == "Czub" then return 0.14 elseif nazwa:find("^Ramie") then return 0.22 end
	return if nazwa == "Tulow" then 0.32 else 0.27
end

local function kat(v) return math.atan2(-v.X, -v.Z) end -- obrót wokół Y, przy którym −Z patrzy w kierunku v
local function wektor(a) return V3(-sin(a), 0, -cos(a)) end
local function ku(a, b, x) return a + ((b - a + pi) % TAU - pi) * x end -- najkrótszą drogą
-- Uderzenia skrzydeł: faza rośnie z czasem, każde uderzenie w dół popycha ptaka. W locie trzy wielkie, w siłowaniu równy rytm.
local FAZA = { { U1, 0.25 }, { U1 + 0.24, 0.75 }, { U1 + 0.44, 1.2 }, { U1 + 0.62, 1.75 }, { U1 + 0.82, 2.2 }, { U1 + 1.0, 2.75 }, { 4.22, 3.05 }, { KON, 3.05 } }
local function bicie(t) -- → siła 0–1, faza (0,25 najwyżej, 0,75 najniżej)
	if t < KON then return gladko(U1 + 0.08, U1 + 0.26, t) * (1 - gladko(4.0, 4.2, t)), klucze(FAZA, t, 2) end
	if t < PCHA then
		return gladko(KON + 0.2, KON + 0.5, t) * (1 - gladko(GASNIE, POPIOL - 0.3, t) * (1 - gladko(ODRADZA + 0.2, ODRADZA + 0.5, t))) * (1 - gladko(PCHA - 0.4, PCHA - 0.2, t)), (t - KON) * 1.55
	end
	if not GOL then return 0, 0 end
	return gladko(STAJE + 0.15, STAJE + 0.45, t) * (1 - gladko(ODLOT - 0.3, ODLOT - 0.1, t)), (t - STAJE) * 1.7
end
-- Gdzie jest feniks: układ tułowia już na boisku i skala. Piłka zawsze leży w szponach, więc układ liczy się od niej:
-- obrót o pochylenie sam przesuwa ptaka nad piłkę (lot) albo za nią (siłowanie).
-- Gol: nad prawym słupkiem i dalej w prawo, bo po lewej u góry stoi napis GOAL!
function M:_szczyt(kam)
	local ps = L.P(PK)
	local fw = ((ps - kam) * POZIOM).Unit
	return ps * POZIOM + fw * (((ps - BRAMA.Position):Dot(BZ) + 1.6) / max(0.5, -fw:Dot(BZ))) + fw:Cross(Y) * 8.0 + Y * 5.5
end
function M:_gdzie(t, r)
	local kam = L.gdzieKamera()
	local s = klucze(SK, t, 2)
	if t < U1 then -- wstaje z popiołu za piłką, przodem do kamery
		local pb = L.P(B0)
		local fw = ((pb - kam) * POZIOM).Unit
		local x = gladko(WSTAJE, ROZWIJA - 0.05, t)
		s = mix(0.7, 1.46, x) * (1 + 0.10 * exp(-9 * max(0, t - ROZWIJA)) * gladko(ROZWIJA - 0.04, ROZWIJA + 0.06, t))
		local p = pb + fw * 3.0 - fw:Cross(Y) * 0.3 + Y * (mix(-1.9, 3.55, wyjscie(x, 2)) + 0.35 * gladko(ROZWIJA - 0.05, ROZWIJA + 0.2, t) + 0.12 * sin(5 * t))
		local a, pochyl = kat(-fw), rad(mix(52, 74, x))
		local w = udzial(WIR, W_PILCE, t)
		if w > 0 then -- wir: kręci się i maleje w piłkę
			local q = w * w * (3 - 2 * w)
			p = p:Lerp(L.P(M.pilka(t)), q ^ 1.4) + Y * (1.6 * 4 * q * (1 - q))
			a += 3.5 * pi * q ^ 1.5
			s *= 1 - 0.92 * q
			pochyl += rad(16) * q
		end
		return CF(p) * KAT(0, a, 0) * KAT(pochyl, 0, 0), s
	end
	-- kierunek w siłowaniu: od strony kamery z lewej, ale nigdy zza bramki
	local ps = L.P(PK)
	local fwK = ((ps - kam) * POZIOM).Unit
	local aS = kat(-BZ) + math.clamp(ku(kat(-BZ), kat(fwK), 1) - kat(-BZ) - 0.95, -1.35, 0.55)
	local napor = if t < KON then 0 else 0.10 * sin(t * 23) + 0.20 * sin(t * 2.6) + 0.5 * exp(-7 * (t - KON))
	local sila, f = bicie(t)
	local function wSzponach(pb, a, poch, prz) -- piłka w szponach: ptak nad nią o długość nóg
		return CF(pb) * KAT(0, a, 0) * KAT(poch, 0, 0) * KAT(0, 0, prz) * CF(0, 1.22 * s + 0.62, 0.10 * s)
	end
	if t < KON then
		local pb = L.P(r.p)
		local v = L.P(lot(t + 0.03)) - L.P(lot(max(U1, t - 0.03)))
		local a0 = kat(v)
		local nurkuje = gladko(NUR - 0.04, NUR + 0.14, t)
		local hamuje = gladko(KON - 0.17, KON, t)
		local a = ku(a0 - 0.42 * gladko(U1, U1 + 0.3, t) * (1 - nurkuje), aS, hamuje)
		local wzn = math.atan2(v.Y, (v * POZIOM).Magnitude)
		local poch = mix(mix(0.40 * wzn + rad(8), 0.95 * wzn, nurkuje), rad(50), hamuje)
		local prz = -0.30 * sin(pi * udzial(U1 + 0.2, 4.2, t)) + 0.75 * sin(pi * udzial(NUR - 0.05, KON - 0.1, t)) -- przechył w łuku i w nurkowaniu
		local cf = wSzponach(pb, a, poch, prz)
		return (if t < U1 + 0.24 then CF(pb):Lerp(cf, gladko(U1, U1 + 0.24, t)) else cf) * CF(0, -0.30 * sila * sin(TAU * f), 0), s
	end
	local gas = gladko(GASNIE, POPIOL, t) * (1 - gladko(ODRADZA - 0.06, ODRADZA + 0.06, t))
	local poch = rad(50 - 16 * gas + 10 * exp(-6 * max(0, t - ODRADZA)) * gladko(ODRADZA - 0.02, ODRADZA + 0.06, t) + 14 * gladko(PCHA - 0.28, PCHA - 0.05, t))
	local cf = wSzponach(ps, aS, poch, 0.05 * sin(t * 1.9)) * CF(0, (-0.16 * sila * sin(TAU * f) - 0.35 * gas), 0.35 - 0.6 * napor)
	if not GOL or t <= PCHA then return cf, s end
	-- gol: nad poprzeczkę, obrót przodem do kamery, a na końcu prosto w niebo
	local dom_ = self:_szczyt(kam) + Y * (0.30 * sin(2.1 * (t - STAJE)))
	local prosto = kat((kam - dom_) * POZIOM)
	local x = udzial(PCHA + 0.04, STAJE, t)
	x = x * x * (3 - 2 * x)
	local p0 = cf.Position
	local p = p0:Lerp(dom_, x) + (Y * 3.4 - fwK:Cross(Y) * 2.6 - BZ * 1.2) * (4 * x * (1 - x))
	p += Y * (if t > ODLOT - 0.1 then 60 * max(0, t - ODLOT + 0.04) ^ 2 - 0.9 * sin(pi * udzial(ODLOT - 0.2, ODLOT + 0.08, t)) else 0)
	local a = ku(aS, prosto, gladko(0.1, 1, x))
	return CF(p) * KAT(0, a, 0) * KAT(mix(poch, rad(74 + 14 * gladko(ODLOT, ODLOT + 0.2, t)), x), 0, 0), s
end
function M:_poza(t, sila, f)
	local q = {}
	for i = 2, NK do q[i] = klucze(RUCH, t, i) end
	local function x_(a, b, c) return KAT(rad(a), rad(b or 0), rad(c or 0)) end
	local w1, w2, w3 = sin(TAU * f), sin(TAU * f - 0.8), sin(TAU * f - 1.5)
	local herb = if t < U1 or (GOL and t > STAJE) then 1 else 0 -- przodem do widza skrzydła biją w swojej płaszczyźnie
	local sciera = max(0, -cos(TAU * f)) -- przy uderzeniu w górę skrzydło trochę się składa
	local z1, z2, z3 = q[7] + sila * mix(if t < KON then 40 else 26, 14, herb) * w1, q[8] + sila * mix(24, 12, herb) * w2, q[9] + sila * mix(28, 14, herb) * w3
	local y1, y2, y3 = q[10] + sila * (10 * herb * w1 - 6 * sciera), q[11] + sila * (9 * herb * w2 - 10 * sciera), q[12] + sila * (8 * herb * w3 - 8 * sciera)
	local drzy = sin(t * 41) * 1.6 * (1 - zar(t))
	local p = {
		Szyja = x_(q[2] + 4 * sila * w2, 0.35 * q[4]),
		Glowa = x_(q[3] - 5 * sila * w1) * x_(0, 0.65 * q[4], 0),
		Zuchwa = x_(-q[5]), Czub = x_(q[6] - 8 * sila * w2 + 3 * sin(t * 7)),
		RamieP = x_(0, 0, z1 + drzy) * x_(0, y1), PrzedP = x_(0, 0, z2) * x_(0, y2), DlonP = x_(0, 0, z3) * x_(0, y3),
		RamieL = x_(0, 0, -z1 + drzy) * x_(0, -y1), PrzedL = x_(0, 0, -z2) * x_(0, -y2), DlonL = x_(0, 0, -z3) * x_(0, -y3),
		UdoL = x_(q[15] + 4 * w1 * sila), UdoP = x_(q[15] + 4 * w2 * sila), SzponL = x_(q[16]), SzponP = x_(q[16]),
	}
	for i = 1, 5 do
		p["Ogon" .. i] = x_(q[14] + (3 + 3 * abs(i - 3)) * sin(t * 5.2 - 0.7 * abs(i - 3)) - 6 * sila * w3, (i - 3) * -17 * q[13] * (1 + 0.10 * sin(t * 4 + i)))
	end
	return p
end
function M:_feniks(t, r)
	local rz = self.rz
	if t < WSTAJE or (t >= W_PILCE and t < U1 + 0.01) or (GOL and t > ODLOT + 0.75) or (not GOL and t > PCHA + 1.2) then
		rz:schowaj()
		return
	end
	local tt = if GOL then t else min(t, PCHA)
	local cf, s = self:_gdzie(tt, r)
	local sila, f = bicie(tt)
	local pozy = self:_poza(tt, sila, f)
	self.cf, self.sk = cf, s
	local e = if GOL then -1 else t - PCHA - ROZSYP
	L.naBoisku(function()
		rz:ustaw(cf, s, pozy, e > 0.62)
		if e <= 0.62 then
			self:_barwi((zar(tt) * 24 + 0.5) // 1 / 24, if GOL then 0 else (gladko(PCHA - 0.02, PCHA + 0.12, t) * 8 + 0.5) // 1 / 8)
		end
		if e <= 0 then return end
		if e <= 0.62 then
			for i, x in rz.lista do
				local ex = e - kruszy(x.nazwa)
				if x.m and ex > 0 then
					local w = s * max(0.01, 1 - gladko(0, 0.28, ex))
					x.skala = w
					x.m.Size = x.b * w
					L.stan(x.m, CF(0, -5 * ex * ex, 0) * x.cf * KAT(1.6 * ex * (los(i, 3) - 0.5), 0, 2.2 * ex * (los(i, 5) - 0.5)))
				end
			end
		end
		Mix.rozpad(self.roj, 72, rz, e, { zas = 1.7, zyc = 1.05, bok = 0.44, spad = 6, kier = Y * 1.2, ziarno = 9, ton = { 8, 7, 9, 7, 8, 5, 7, 8, 4 } })
	end)
end
function M:_barwi(z, wegiel) -- z: ile ognia, wegiel: jak bardzo zwęglony (0–1)
	local klucz = z + 10 * wegiel
	if self.zarBylo == klucz then return end
	self.zarBylo = klucz
	local c = if z >= 1 and wegiel <= 0 then BIEL else CIEMNY:Lerp(BIEL, z):Lerp(WEGIEL, wegiel)
	local n = CIEMNY_N:Lerp(BIEL, z):Lerp(WEGIEL_N, wegiel)
	for _, x in self.rz.lista do
		if x.m then
			if x.nazwa:find("^Konc") or x.nazwa:find("^Lotki") or x.nazwa == "CzubKon" then x.m.Color = n else Mix.barwa(x.m, c) end
		end
	end
end

---------------------------------------------------------------- budowa
local OS = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału
local NP, NJ = 16, 10 -- luźnych piór i języków ognia
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc }, M)
	local function bryly(n, nazwa)
		local t = {}
		for i = 1, n do
			local x = nazwa(i)
			local m = Mix.czesc(Dane, x):Clone()
			m.Name, m.Transparency, m.Parent = x, 1, dom
			t[i] = { m = m, b = m.Size, wl = false }
		end
		return t
	end
	s.roj = Mix.roj(dom, 130, TONY, { obr = OS })
	s.rz = Mix.rzezba(dom, DaneF)
	s.piora = bryly(NP, function(i) return "Pioro" .. ((i - 1) % 3 + 1) end)
	s.jezyki = bryly(NJ, function(i) return "Jezyk" .. ((i - 1) % 2 + 1) end)
	s.gniazdo = bryly(1, function() return "Gniazdo" end)
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- ciepłe światło na kotku i na obronie
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 176, 84), 16, 0, false, s.lampaZ
	s.lampa = l
	return s
end
local function poloz(k, skala, cf) -- cf już na boisku; skala: liczba albo Vector3; poniżej 0,03 znika
	local jest = (if type(skala) == "number" then skala else min(skala.X, skala.Y)) > 0.03
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
function M:schowaj()
	self.roj:schowaj()
	self.rz:schowaj()
	for _, g in { self.piora, self.jezyki, self.gniazdo } do for _, k in g do poloz(k, 0) end end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- pióra: jedna pula na wszystkie chwile, między nimi zawsze maleją do zera
local function plaz(p, d, ku_) -- pióro czubkiem wzdłuż d, płaską stroną do widza
	local z = -d.Unit
	local y = (ku_ - p):Cross(z):Cross(z) * -1
	y = if y.Magnitude > 0.05 then y.Unit else Y
	return CFrame.fromMatrix(p, y:Cross(z), y, z)
end
-- Wachlarz: pióra strzelają promieniście z punktu, w płaszczyźnie kadru. od, zasięg, wielkość, ile trwa, kąt środka i rozwarcie
function M:_wachlarz(i, e, p, kam, zas, wiel, zyc, kat0, rozw)
	local a, b = los(i, 41), los(i, 43)
	local x = e / (zyc * (0.8 + 0.35 * a))
	if x <= 0 or x >= 1 then return 0 end
	local fw = (p - kam).Unit
	local pr = fw:Cross(Y).Unit
	local gora = pr:Cross(fw)
	local k = kat0 + rozw * ((i - 0.5) / NP - 0.5) + 0.16 * (a - 0.5)
	local d = pr * cos(k) + gora * sin(k) - fw * (0.25 + 0.3 * b)
	local q = p + d * (0.8 + zas * (0.55 + 0.45 * (i % 3) / 2) * wyjscie(x, 3)) - Y * (1.6 * x * x)
	return wiel * (0.75 + 0.5 * b) * min(1, x * 9) * (1 - gladko(0.5, 1, x)), plaz(q, d - Y * (0.5 * x), kam)
end
-- Opadające pióro: kołysze się na boki i obraca
local function opada(i, e, zyc, p, wiel)
	local x = e / zyc
	if x <= 0 or x >= 1 then return 0 end
	local a, b = los(i, 51), los(i, 53)
	local w = 2.2 * e + 6 * a
	local y = max(0.12, p.Y - (1.5 + 0.9 * b) * e)
	local lezy = if y <= 0.13 then 0 else 1
	local kol = lezy * sin(w)
	return wiel * (0.8 + 0.4 * b) * min(1, x * 8) * (1 - gladko(0.72, 1, x)), CF(p.X + 0.9 * sin(w + 1.4) * lezy, y + 0.25 * abs(kol), p.Z + 0.5 * cos(w) * lezy) * KAT(0, 5 * a + 0.6 * sin(0.7 * w), 0) * KAT(0.75 * kol, 0, 0.35 * kol)
end
function M:_piora(t, r)
	local kam = L.gdzieKamera()
	local leci = gladko(U1 + 0.14, U1 + 0.30, t) * (1 - gladko(KON - 0.16, KON - 0.02, t))
	for i, k in self.piora do
		local w, cf = 0, nil
		if t >= ROZWIJA and t < U1 then -- skrzydła się otwierają: pióra strzelają i opadają wokół kotka
			w, cf = self:_wachlarz(i, t - ROZWIJA, L.P(B0) + ((L.P(B0) - kam) * POZIOM).Unit * 3.4 + Y * 3.6, kam, 5.4, 1.10, 0.86, pi / 2, 1.5 * pi)
		elseif t >= U1 and t < KON then -- gubi je w locie: zostają w powietrzu za ogonem
			local fala = 2.1 * (t - U1) + i / NP
			local x, nr = fala % 1, i + NP * (fala // 1)
			local t0 = t - x / 2.1
			if t0 > U1 + 0.10 and leci > 0 then
				local a, b, c = los(nr, 31), los(nr, 32), los(nr, 33)
				local v = L.P(lot(t0 + 0.02)) - L.P(lot(t0 - 0.02))
				local d = v.Unit
				local pr = d:Cross(Y).Unit
				local p = L.P(lot(t0)) + pr * (4.4 * (a - 0.62)) + Y * (0.4 + 2.6 * b) - Y * (1.1 * x) - d * (1.4 * x)
				w, cf = leci * (1.10 + 0.7 * c) * min(1, x * 7) * (1 - gladko(0.45, 1, x)), plaz(p, d + Y * (0.9 * (b - 0.5)) + pr * (0.9 * (a - 0.5)), kam)
			end
		elseif t >= KON and t < KON + 1.1 then
			w, cf = self:_wachlarz(i, t - KON, L.P(PK), kam, 6.2, 1.55, 0.72, 0.62 * pi, 1.7 * pi)
		elseif t >= ODRADZA and t < ODRADZA + 1.2 then
			w, cf = self:_wachlarz(i, t - ODRADZA, L.P(PK) + Y * 1.4, kam, 7.0, 1.55, 0.95, 0.5 * pi, 1.9 * pi)
		elseif GOL and t >= TE - 0.06 and t < TE + 1.0 then -- wachlarz z bramki, największy
			w, cf = self:_wachlarz(i, t - TE + 0.06, BRAMA * V3(HIT.X, 3.4, 0.4), kam, 9.0, 2.5, 0.92, 0.56 * pi, 1.55 * pi)
		elseif GOL and t >= STAJE + 0.75 and t < 15.4 then -- potem cicho opadają
			local a, b = los(i, 61), los(i, 62)
			local e = t - (STAJE + 0.80 + 1.5 * a)
			w, cf = opada(i, e, 2.1, BRAMA * V3(-9 + 18 * b, 7.4 + 3 * los(i, 63), 0.6 + 4 * los(i, 64)), 1.0)
		elseif not GOL and t >= PCHA + 0.05 and t < 15 then -- obrona: tylko pióra zostają w powietrzu
			local a, b, c = los(i, 71), los(i, 72), los(i, 73)
			local p0 = self.koniec or L.P(PK)
			local e = t - PCHA - 0.05
			local x = wyjscie(min(1, e / 0.7), 3)
			w, cf = opada(i, e, 2.3 + 0.9 * a, p0 + V3(5.6 * (b - 0.5), 0, 5.0 * (c - 0.5)) * x + Y * ((1.2 + 2.2 * a) * x), 1.35)
		end
		if w > 0 then w *= gladko(5, 12, (cf.Position - kam).Magnitude) end -- tuż przed kamerą zasłoniłoby pół kadru
		poloz(k, w, cf)
	end
end

---------------------------------------------------------------- języki ognia: krąg wokół piłki, krąg pod siłowaniem, ognisko za bramką
function M:_jezyki(t)
	local kam = L.gdzieKamera()
	for i, k in self.jezyki do
		local a, b = los(i, 81), los(i, 83)
		local migot = 1 + 0.16 * sin(t * 13 + 2.4 * i) + 0.08 * sin(t * 23 + i)
		local p, w, h = ZERO, 0, 0
		if t >= U1 - 0.02 and t < U1 + 0.8 then -- kopnięcie: języki strzelają od piłki na wszystkie strony, widać je spoza kotka
			local e = t - U1 + 0.02
			local kt = (i + 0.4 * a) / NJ * TAU
			w = 1.25 * (0.8 + 0.5 * b) * min(1, e * 16) * (1 - gladko(0.16, 0.34 + 0.05 * a, e))
			p = L.P(V3(B0.X + cos(kt) * (1.2 + 6.6 * wyjscie(min(1, e / 0.7), 3)), 0, B0.Z + sin(kt) * (1.2 + 6.6 * wyjscie(min(1, e / 0.7), 3))))
			h = 1.25
		elseif t < KON - 0.05 then -- krąg wokół piłki zapala się po kolei; feniks wciąga ogień w piłkę
			local kt = (i + 0.3 * a) / NJ * TAU + 0.5
			local e = t - ZAPLON - 0.05 * i
			local wir = gladko(WIR + 0.05, W_PILCE + 0.02, t)
			w = sprezyscie(udzial(0, 0.32, e)) * (1 + 0.8 * exp(-7 * abs(t - ROZWIJA - 0.05))) * (1 - gladko(0.75, 1, wir))
			local ro = mix(3.7, 1.8, wir)
			p = L.P(V3(B0.X + cos(kt + 2 * wir) * ro, 0, B0.Z + sin(kt + 2 * wir) * ro))
			w, h = 0.86 * (0.8 + 0.5 * b) * w, 1
		elseif t < PCHA + 0.7 and (not GOL or t < TE) then -- pod siłowaniem; razem z feniksem gaśnie i wybucha
			local kt = kat(((kam - L.P(PK)) * POZIOM).Unit) + (0.24 + 0.52 * (i - 0.5) / NJ) * TAU -- z boków i z tyłu, nigdy między kamerą a piłką
			local z = zar(t)
			w = gladko(KON - 0.03, KON + 0.10, t) * (1 + 1.1 * exp(-5 * max(0, t - KON - 0.1))) * mix(0.22, 1, z)
			w *= 1 + 1.5 * exp(-4 * max(0, t - ODRADZA)) * gladko(ODRADZA - 0.04, ODRADZA + 0.06, t)
			w *= 1 - gladko(PCHA, PCHA + (if GOL then 0.3 else 0.12), t)
			local c = PK * POZIOM + BZ * 0.9
			p = L.P(c) + wektor(kt) * (3.7 + 1.5 * a)
			w, h = 0.95 * (0.8 + 0.5 * b) * w, 1.15
		elseif GOL then -- za bramką i przy słupkach, na zewnątrz wyższe
			local x = (i - 0.5) / NJ * 2 - 1
			w = sprezyscie(udzial(TE + 0.02 + 0.10 * abs(x), TE + 0.34 + 0.10 * abs(x), t)) * (1 + 0.6 * exp(-5 * max(0, t - TE - 0.2))) * (1 - gladko(ODLOT + 0.05 * i, ODLOT + 0.5 + 0.05 * i, t))
			p = BRAMA * V3(x * 9.6, 0, -4.6 + 2.6 * abs(x))
			w, h = (1.45 + 0.95 * abs(x) + 0.3 * b) * w, 1.2
		end
		local kier = (kam - p) * POZIOM
		poloz(k, V3(w, w * h * migot, w), CF(p + Y * 0.02) * CFrame.lookAlong(ZERO, -kier.Unit) * KAT(0, 0, 0.07 * sin(t * 6 + 1.7 * i)))
	end
end

---------------------------------------------------------------- chwile
-- 1. NARODZINY: popiół wiruje do piłki i układa się w gniazdo, krąg się zapala, ogień wpada w piłkę
function M:_narodziny(t, r)
	local roj, g = self.roj, self.gniazdo[1]
	if t < U1 + 0.9 then
		local w = sprezyscie(udzial(0.35, 1.05, t)) * (1 - gladko(U1, U1 + 0.5, t))
		poloz(g, if w > 0.02 then V3(1.75, 1.35 * w, 1.75) * mix(0.55, 1, w) else 0, L.W(CF(B0.X, 0.02, B0.Z) * OS))
	end
	if t > 0.08 and t < 1.75 then -- płatki popiołu zlatują spiralą
		for i = 1, 30 do
			local a, b = los(i, 11), los(i, 12)
			local x = (t - 0.10 - 0.85 * a) / 0.75
			if x > 0 and x < 1 then
				local ro, k = mix(5.6, 1.9, x) * (0.8 + 0.4 * b), i * 2.4 + 4.2 * x
				local p = V3(B0.X + cos(k) * ro, mix(3.4 + 2.2 * b, 0.5, x * x), B0.Z + sin(k) * ro)
				roj:grupa(p)
				roj:kostka(p, (0.24 + 0.22 * b) * min(1, x * 6) * (1 - gladko(0.8, 1, x)), if i % 5 == 0 then 4 else 7 + i % 3)
			end
		end
	end
	local pal = sprezyscie(udzial(ZAPLON, ZAPLON + 0.55, t)) * (1 - gladko(W_PILCE - 0.06, W_PILCE + 0.05, t))
	if pal > 0.02 then -- krąg ognia
		local wir = gladko(WIR + 0.05, W_PILCE + 0.02, t)
		local ro = mix(3.7, 1.0, wir) * mix(0.5, 1, pal) * (1 + 0.14 * exp(-7 * abs(t - ROZWIJA - 0.06)))
		Mix.pierscien(roj, 34, CF(B0.X, 0.16, B0.Z) * OS, ro, V3(1, 0.62, 1) * (0.66 * pal * (1 - 0.5 * wir)), function(_, j) return if j % 5 == 0 then 1 elseif j % 5 < 3 then 3 elseif j % 5 == 3 then 4 else 5 end, { kat = 2.6, faza = 0.5 * t + 3 * wir })
	end
	if t > WSTAJE and t < ROZWIJA + 0.2 then -- iskry nad gniazdem, gdy feniks się wyłania
		for i = 1, 12 do
			local a, b = los(i, 21), los(i, 22)
			local x = (1.5 * (t - WSTAJE) + a) % 1
			local p = B0 + F * 3.0 + V3(3.6 * (b - 0.5), 0.3 + 4.4 * x, 2.4 * (los(i, 23) - 0.5))
			roj:grupa(p)
			roj:kostka(p, 0.36 * gladko(0, 0.15, x) * (1 - x) * gladko(WSTAJE, WSTAJE + 0.2, t) * (1 - gladko(ROZWIJA, ROZWIJA + 0.2, t)), 1 + i % 5)
		end
	end
	local zapal = gladko(WIR + 0.2, W_PILCE, t) -- piłka płonie
	if zapal > 0 and t < U1 + 0.1 then Mix.aura(roj, 12, r.p, 1.25 + 0.25 * sin(t * 30), 3 * t, 0.46, function(_, i) return 1 + i % 4 end, zapal * (1 - gladko(U1, U1 + 0.1, t))) end
	local e = t - U1
	Mix.wybuch(roj, 30, B0 + Y * 0.8, e, { zas = 6.4, zyc = 0.8, bok = 0.56, spad = 8, ziarno = 22, kier = F * 2 + Y * 2.6, ton = { 1, 3, 4, 2, 8, 5 } })
	if e > 0 and e < 0.55 then -- fala ognia po ziemi
		Mix.pierscien(roj, 34, CF(B0.X, 0.2, B0.Z) * OS, 1.6 + 8.6 * wyjscie(e / 0.55, 2.4), V3(1, 0.7, 1) * (0.95 * (1 - gladko(0.35, 1, e / 0.55))), function(_, j) return 2 + j % 4 end, { kat = 2.6, faza = 0.4 })
	end
end
-- 2. LOT: dwie ogniste wstęgi zawijają się za ogonem, piłka ciągnie płomień
function M:_lot(t, r)
	if t < U1 or t > KON + 0.35 then return end
	local roj = self.roj
	local sila = gladko(U1 + 0.10, U1 + 0.35, t) * (1 - gladko(KON - 0.04, KON + 0.3, t))
	local dl = mix(0.52, 0.30, gladko(NUR, NUR + 0.3, t)) -- jak daleko wstecz sięga wstęga (sekundy)
	for w = 0, 1 do
		Mix.wstega(roj, 18, function(x)
			local tt = max(U1, min(t, KON) - 0.05 - dl * x)
			local k = 7.5 * tt + w * pi
			local ro = 1.0 + 0.9 * x
			return lot(tt) + R * (ro * cos(k)) + Y * (1.5 * (1 - gladko(NUR, NUR + 0.25, tt)) + 0.4 + 0.75 * ro * sin(k))
		end, function(x) return sila * mix(0.50, 0.30, gladko(NUR - 0.1, NUR + 0.1, t)) * (1 - x) ^ 0.7 end, function(x) return if x < 0.18 then 1 elseif x < 0.42 then 2 + w elseif x < 0.72 then 4 else 5 + w end)
	end
	if t < KON then
		local v = lot(t) - lot(t - 0.04)
		Mix.plomien(roj, 14, r.p, if v.Magnitude > 0.01 then -v else -F, 2.6, 1.15 - 0.35 * gladko(NUR - 0.2, NUR, t), 1.6 * t, 5, { 1, 2, 3, 4, 5 })
	end
end
-- 3. SIŁOWANIE: iskry spod szponów w rytmie skrzydeł, popiół sypie się, gdy przygasa, i słup ognia, gdy się odradza
function M:_walka(t, r)
	local roj = self.roj
	Mix.wybuch(roj, 26, PK, t - KON, { zas = 5.2, zyc = 0.8, bok = 0.52, spad = 8, ziarno = 40, kier = BZ * 2 + Y * 1.4, ton = { 1, 3, 2, 4, 5 } })
	if t < KON or t > PCHA + 0.3 then return end
	local e = t - KON
	if e < 0.5 then Mix.pierscien(roj, 26, CF(PK.X, 0.2, PK.Z), 1.5 + 6.5 * wyjscie(e / 0.5, 2), 0.75 * (1 - gladko(0.4, 1, e / 0.5)), function(_, j) return 2 + j % 4 end, { kat = 3 }) end
	local z = zar(t)
	local boj = gladko(KON + 0.3, KON + 0.7, t) * (1 - gladko(PCHA - 0.1, PCHA, t))
	if boj > 0.02 then
		local lapy = Obr.lapy(t)
		for i = 1, 14 do -- iskry i płomyki lecą w bok od miejsca, gdzie piłka naciska na obronę
			local a, b = los(i, 91), los(i, 92)
			local f = 1.35 * t + a
			local x, nr = f % 1, f // 1
			local c, d = los(nr + 20 * i, 93), los(nr + 20 * i, 94)
			local od = PK:Lerp(lapy[i % 2 + 1].Position, 0.22)
			local kier = BX * (2.2 * (c - 0.5)) + Y * (0.4 + 1.1 * d) + BZ * (0.5 + 0.6 * b)
			local p = od + kier * (0.8 + 2.9 * wyjscie(x, 2)) - Y * (1.4 * x * x)
			roj:grupa(p)
			roj:kostka(p, boj * mix(0.12, 0.46, z) * (0.7 + 0.6 * b) * min(1, x * 8) * (1 - gladko(0.35, 1, x)), if z < 0.4 and i % 2 == 0 then 8 else 1 + (i + nr) % 5)
		end
	end
	local sypie = gladko(GASNIE + 0.3, GASNIE + 0.7, t) * (1 - gladko(ODRADZA - 0.15, ODRADZA, t))
	if sypie > 0.02 and self.cf then -- popiół z gasnących skrzydeł
		local c = self.cf.Position
		L.naBoisku(function()
			for i = 1, 26 do
				local a, b = los(i, 95), los(i, 96)
				local x = (0.62 * t + a) % 1
				local p = V3(c.X + 4.6 * (b - 0.5) + 0.4 * sin(4 * x + i), max(0.15, c.Y + 1.0 - (c.Y + 1) * x ^ 1.4), c.Z + 3.6 * (los(i, 97) - 0.5))
				roj:grupa(p)
				roj:kostka(p, sypie * (0.26 + 0.24 * b) * min(1, x * 6) * (1 - gladko(0.8, 1, x)), if i % 6 == 0 then 5 else 7 + i % 3)
			end
		end)
	end
	local o = t - ODRADZA
	if o > -0.05 and o < 0.95 then
		Mix.pierscien(roj, 24, CF(PK.X, 0.2, PK.Z), 1.2 + 7.5 * wyjscie(udzial(0, 0.6, o), 2), 0.8 * gladko(-0.05, 0.05, o) * (1 - gladko(0.25, 0.6, o)), function(_, j) return 1 + j % 4 end, { kat = 3 })
		Mix.wybuch(roj, 26, PK + Y * 0.8, o, { zas = 5.4, zyc = 0.7, bok = 0.55, spad = 3, ziarno = 45, kier = Y * 3.4, ton = { 1, 2, 3, 4, 7, 5 } })
	end
end
-- 4. WYNIK
function M:_gol(t, r)
	local roj = self.roj
	Mix.wybuch(roj, 16, PK, t - PCHA, { zas = 4.0, zyc = 0.5, bok = 0.5, spad = 4, ziarno = 61, kier = -BZ * 3, ton = { 1, 3, 4, 2 } })
	if t > PCHA and t < TE + 0.05 then
		local v = M.pilka(t) - M.pilka(t - 0.02)
		Mix.plomien(roj, 16, r.p, if v.Magnitude > 0.01 then -v else BZ, 4.2, 1.5, 1.6 * t, 5, { 1, 2, 3, 4, 5 })
	end
	local sr = BRAMA * V3(HIT.X, 3.6, 0.2)
	Mix.wybuch(roj, 40, sr, t - TE, { zas = 6.6, zyc = 0.95, bok = 0.62, spad = 6, ziarno = 66, kier = BZ * 2.4 + Y * 2.2, ton = { 1, 2, 3, 4, 5, 3 } })
	local q = t - TE
	if q > 0 and q < 0.55 then Mix.pierscien(roj, 26, CF(sr) * BRAMA.Rotation * KAT(pi / 2, 0, 0), 1.4 + 6.2 * wyjscie(q / 0.55, 2), 0.8 * (1 - gladko(0.35, 1, q / 0.55)), function(_, j) return 1 + j % 3 end, { kat = 3 }) end
	local unosi = gladko(TE + 0.5, TE + 0.9, t) * (1 - gladko(ODLOT + 0.1, ODLOT + 0.7, t))
	if unosi > 0.02 then -- żar unosi się znad bramki do feniksa
		for i = 1, 22 do
			local a, b, c = los(i, 101), los(i, 102), los(i, 103)
			local x = ((0.5 + 0.3 * b) * t + a) % 1
			local p = BRAMA * V3(17 * (b - 0.5) + 0.5 * sin(5 * x + i), 0.4 + 9.5 * x, -3.4 + 4.5 * c)
			roj:grupa(p)
			roj:kostka(p, unosi * (0.26 + 0.26 * c) * min(1, x * 7) * (1 - gladko(0.5, 1, x)), 1 + i % 5)
		end
	end
	local o = t - ODLOT
	if o > 0 and o < 0.9 and self.cf then -- smuga za odlatującym ptakiem
		local p = self:_szczyt(L.gdzieKamera())
		Mix.wybuch(roj, 20, p, o, { zas = 3.2, zyc = 0.75, bok = 0.46, spad = -6, ziarno = 77, kier = Y * 3, dol = false, ton = { 3, 1, 4, 2, 5 } })
	end
	if t > NIES0 and t < NIES1 + 0.05 then
		Mix.plomien(roj, 12, r.p, (r.p0 - r.p + Y * 0.02), 4.6, 1.9, 1.5 * t, 5, { 2, 3, 4, 5 })
	end
end
function M:_obrona(t)
	local e = t - PCHA - 0.05
	if e < 0 then return end
	local k = self.koniec or L.P(PK)
	L.naBoisku(function()
		for i = 0, 1 do Mix.klab(self.roj, 14, k + V3(1.8 * i - 0.9, 0.2 + 0.7 * i, 0), 2.1, (e - ROZSYP - 0.06 * i) / 1.15, 5 + i, { 7, 8, 9 }) end -- kłąb popiołu
		for i = 1, 6 do -- ostatnie iskry nad kupką
			local x = (0.8 * t + los(i, 111)) % 1
			local p = k * POZIOM + V3(1.6 * (los(i, 112) - 0.5), 0.5 + 2.6 * x, 1.6 * (los(i, 113) - 0.5))
			self.roj:grupa(p)
			self.roj:kostka(p, 0.26 * gladko(0.8, 1.2, e) * (1 - gladko(12.9, 13.7, t)) * min(1, x * 6) * (1 - x), 3 + i % 3)
		end
	end)
	local w = sprezyscie(udzial(0.35, 0.95, e)) * (1 - gladko(13.5, 14.2, t)) -- kupka popiołu, w której jeszcze się żarzy
	poloz(self.gniazdo[1], if w > 0.02 then V3(1.5, 1.2 * w, 1.5) * mix(0.6, 1, w) else 0, CF(k.X, 0.02, k.Z) * BRAMA.Rotation)
end

function M:ustaw(t, r)
	local roj = self.roj
	if not GOL and t > PCHA then
		self.koniec = self:_gdzie(PCHA, r).Position
	end
	roj:zacznij()
	self:_feniks(t, r)
	self:_piora(t, r)
	self:_jezyki(t)
	self:_narodziny(t, r)
	self:_lot(t, r)
	self:_walka(t, r)
	if GOL then self:_gol(t, r) else self:_obrona(t) end
	if t >= U1 + 0.9 and (GOL or t <= PCHA + 0.05) then poloz(self.gniazdo[1], 0) end
	roj:skoncz()
	-- światło idzie za feniksem i razem z nim gaśnie
	local jasno = (0.6 * gladko(ZAPLON, ZAPLON + 0.4, t) + 1.4 * gladko(ROZWIJA - 0.1, ROZWIJA + 0.05, t)) * mix(0.25, 1, zar(max(t, ROZWIJA)))
	jasno *= if GOL then 1 - gladko(ODLOT, ODLOT + 0.6, t) else 1 - gladko(PCHA, PCHA + 0.4, t)
	self.lampa.Brightness = jasno * (1 + 0.08 * sin(t * 17)) + 2.2 * exp(-6 * abs(t - KON)) + 2.0 * exp(-6 * abs(t - ODRADZA))
	local lp = L.P(r.p) + Y * 1.8
	if GOL and t > TE and self.cf then -- nad bramką świeci mu na pierś od strony widza
		local p = self:_szczyt(L.gdzieKamera())
		lp = lp:Lerp(p + ((L.gdzieKamera() - p) * POZIOM).Unit * 5.5, gladko(TE, STAJE, t))
	end
	self.lampaZ.WorldPosition = lp
end
function M:sila(t) -- bloom: spokojnie, pełny tylko przez ułamek sekundy w szczycie
	local tlo = 0.30 * gladko(ZAPLON, ROZWIJA, t) * (1 - gladko(ODLOT, 13.6, t)) * zar(t)
	return max(tlo, 0.6 * exp(-9 * abs(t - ROZWIJA)), exp(-11 * abs(t - KON)), 0.8 * exp(-9 * abs(t - ODRADZA)), if GOL then exp(-10 * abs(t - TE)) else 0)
end
return M
