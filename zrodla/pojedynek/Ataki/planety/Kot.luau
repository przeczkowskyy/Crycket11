--!native
-- Strzelec Saturn Slingshot: rudy kot gracza w granatowym kaftanie astronoma, z krótką peleryną i złotym pierścieniem na głowie (DaneKota i DaneStroju: modele/skille/planety_kot.py).
-- Rzuca trzy planety-zabawki, chwyta pierścień Saturna i odchodzi z nim tyłem, aż guma drży, puszcza oko do kamery i wystrzeliwuje sam siebie w piłkę. Po golu wjeżdża w kadr na Marsie i macha.
-- Po obronie ląduje na ogonie, a mały Mars dotacza się do niego i daje się przytulić.
-- Chwile bierze z Plan.luau, klucze są w czasie sceny, wszystko zależy tylko od t. Do 10,92 obie wersje (gol, obrona) są takie same.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local DaneS = require(script.Parent.DaneStroju)
local Czas = require(script.Parent.Czas)
local Plan = require(script.Parent.Plan)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt, abs, exp = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt, math.abs, math.exp
local Y = Vector3.yAxis
local TAU = 2 * pi
local GOL = Czas.GOL
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6
P.DLUGOSC = 16
function P.czas(t) return t end -- klucze są w czasie sceny
P.SCENA = nil -- { miejsce, przód, prawo } na boisku: tam kotek jest po golu i po obronie; podaje Strzal.ujecie
P.STRONA = 1 -- 1: kamera zapowiedzi stoi z lewej strony strzału, −1: z prawej (podaje Strzal.miejsce)
local OD, DO = if GOL then 11.38 else 11.30, 14.70 -- od kiedy do kiedy stoi w P.SCENA

---------------------------------------------------------------- pozy
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.09, -4.70, 0.94, 30, -6, 18, -78, 30, 40, 40, 30, 40, 0, 4 }, -- zamach
	{ 0.21, -4.50, 1.10, 4, 18, -18, 96, 12, 4, -30, 36, 30, 0, 2 }, -- rzuca trzy planety-zabawki do piłki
	{ 0.40, -4.55, 1.10, 6, 4, -4, 60, 26, 30, -4, 40, 30, 0, 4 },
	{ 0.62, -4.66, 1.06, 26, -10, 0, 40, 60, 50, 30, 64, 50, 0, 14 }, -- Saturn: ojej, jaki wielki
	{ 0.98, -4.70, 1.04, 30, -14, 0, 36, 66, 56, 28, 66, 56, 0, 20 },
	{ 1.20, -4.60, 0.98, 10, 14, 0, 84, -8, 6, 84, -8, 6, 0, 2 }, -- łapie pierścień obiema łapami
	{ 1.42, -5.31, 0.92, 4, -14, 0, 88, -12, 4, 88, -12, 4, 0, 2 }, -- krok, krok, krok do tyłu, coraz bardziej odchylony
	{ 1.72, -6.38, 0.86, 3, -22, 0, 90, -12, 3, 90, -12, 3, 0, 4 },
	{ 2.02, -7.37, 0.80, 2, -29, 0, 92, -12, 2, 92, -12, 2, 0, 6 },
	{ Plan.NACIAGNIETA, -7.76, 0.76, 2, -33, 0, 94, -12, 2, 94, -12, 2, 0, 8 },
	{ 2.70, -7.83, 0.75, 2, -34, 0, 94, -12, 2, 94, -12, 2, 0, 8 },
	{ Plan.PUSZCZA, -7.92, 0.74, 2, -35, 0, 95, -12, 2, 95, -12, 2, 0, 8 },
	{ 2.88, -6.73, 1.16, 2, 34, 0, 128, 8, 2, 128, 8, 2, 0, 8 }, -- leci jak pocisk, łapy przed sobą
	{ 2.98, -4.90, 1.42, 0, 24, 6, 60, 60, 10, 110, 30, 8, 0, 6 },
	{ 3.10, -2.36, 1.30, 4, -22, 12, -66, 56, 8, 72, 46, 10, 0, 6 }, -- kopnięcie w locie
	{ 3.25, -1.96, 1.46, 6, -28, 12, -58, 78, 8, 76, 60, 10, 0, 8 },
	{ 3.60, -1.86, 1.10, 14, -4, 4, 6, 104, 14, 6, 104, 14, 0, 8 },
	{ 3.88, -1.86, 0.84, 14, 18, 0, 26, 60, 26, 26, 60, 26, 0, 6 }, -- ląduje
	{ 4.16, -1.86, 1.12, 14, -8, 0, 40, 30, 60, 40, 30, 60, 0, 12 },
	{ 4.62, -1.86, 1.08, 14, -4, 0, -20, 30, 80, -20, 30, 80, 0, 8 },
	{ 5.00, -1.70, 0.96, 14, 20, 0, 92, 4, 6, 92, 4, 6, 0, 4 }, -- pcha razem z rzędem (`stuk` dokłada ruch)
	{ 5.40, -1.80, 1.02, 14, 8, 0, 62, 10, 50, 62, 10, 50, 0, 4 },
	{ 7.60, -1.80, 1.02, 14, 8, 0, 62, 10, 50, 62, 10, 50, 0, 4 },
	{ 8.45, -2.30, 0.88, 14, -16, 0, 84, 16, 20, 84, 16, 20, 0, 0 }, -- odpycha go
	{ 8.98, -1.80, 1.00, 14, 12, 0, 70, 10, 40, 70, 10, 40, 0, 6 },
	{ 10.20, -1.80, 1.02, 14, 8, 0, 62, 10, 50, 62, 10, 50, 0, 4 },
	{ 10.62, -2.30, 0.92, 14, -22, 0, -24, 30, 90, -24, 30, 90, 0, 8 }, -- wielki zamach
	{ 10.84, -2.36, 0.90, 14, -24, 0, -28, 30, 94, -28, 30, 94, 0, 8 },
	{ 10.92, -1.60, 0.98, 14, 26, 0, 96, 2, 2, 96, 2, 2, 0, 6 },
	{ 11.06, -1.60, 0.98, 14, 24, 0, 96, 2, 2, 96, 2, 2, 0, 6 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.10, -4.42, 0.29, 20 }, { 1.24, -4.42, 0.29, 6 }, { 1.34, -4.81, 0.46, 4 }, { 1.42, -5.31, 0.29, 4 }, { 1.60, -5.31, 0.29, 4 }, { 1.70, -5.74, 0.46, 4 }, { 1.80, -6.30, 0.29, 4 },
	{ 1.92, -6.30, 0.29, 4 }, { 2.00, -6.66, 0.44, 4 }, { 2.10, -7.03, 0.29, 4 }, { 2.79, -7.03, 0.29, 4 }, { 2.88, -6.80, 0.70, 0 }, { 2.98, -5.60, 0.90, 0 }, { 3.10, -3.20, 0.62, 0 }, { 3.26, -2.40, 0.56, 4 }, { 3.60, -2.08, 0.44, 10 }, { 3.84, -1.98, 0.29, 14 }, { 11.06, -1.98, 0.29, 14 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.08, -4.90, 0.44, 30 }, { 0.18, -4.30, 0.29, 4 }, { 0.50, -4.30, 0.29, 10 }, { 0.62, -4.80, 0.40, 20 }, { 0.72, -4.94, 0.29, 30 }, { 1.10, -4.94, 0.29, 24 }, { 1.24, -4.40, 0.40, 4 }, { 1.34, -4.40, 0.29, 4 }, { 1.48, -5.31, 0.48, 4 }, { 1.58, -5.81, 0.29, 4 },
	{ 1.78, -5.81, 0.29, 4 }, { 1.90, -6.52, 0.46, 4 }, { 2.00, -7.08, 0.29, 4 }, { 2.12, -7.23, 0.40, 4 }, { 2.20, -7.45, 0.29, 4 }, { 2.79, -7.45, 0.29, 4 }, { 2.88, -7.44, 0.80, 0 }, { 2.95, -6.30, 1.10, 0 },
	{ 3.02, -3.60, 0.86, 0 }, { 3.10, -1.66, 1.02, 0 }, { 3.20, -1.16, 1.60, 0 }, { 3.30, -1.08, 1.90, 0 }, { 3.46, -1.14, 1.42, 0 }, { 3.70, -1.40, 0.80, 8 }, { 3.88, -1.50, 0.29, 14 }, { 11.06, -1.50, 0.29, 14 },
}
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 0.10, 0.34, 0.35 }, { 2.80, 3.86, 1.10 } }
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
-- (gol) siedzi na Marsie: wysokość siedzenia, stopy zwisają z przodu; (obrona) siedzi na trawie
if GOL then
	local LA, MA = Plan.KOT_LADUJE, Plan.MACHA
	dodaj(CIALO, {
		{ 11.37, -1.60, 0.98, 14, 10, 0, 40, 30, 30, 40, 30, 30, 0, 6 },
		{ 11.39, 0, 0.61, 0, 26, 0, 74, 20, 10, 74, 20, 10, 0, 16 }, { 11.80, 0, 0.61, 0, 20, 0, 60, 30, 20, 60, 30, 20, 0, 14 }, -- trzyma się planety, pędząc w kadr
		{ LA, 0, 0.56, 0, -14, 0, 60, 96, 20, 30, 70, 20, 0, 4 },
		{ LA + 0.16, 0, 0.62, 0, 8, 0, 130, 40, 30, 22, 44, 30, 0, 2 },
		{ MA + 0.12, 0, 0.61, 0, -4, 0, 166, 24, 14, 24, 46, 26, 0, 4 }, -- macha
		{ 14.68, 0, 0.61, 0, -4, 0, 166, 24, 14, 24, 46, 26, 0, 4 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.37, -1.98, 0.29, 14 }, { 11.39, 0, 0.06, 0 }, { 14.68, 0, 0.06, 0 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.37, -1.50, 0.29, 14 }, { 11.39, 0, 0.12, 0 }, { 14.68, 0, 0.12, 0 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
else
	local K, M, H = Plan.KLAP, Plan.MARS_TOCZY, Plan.PRZYTULA
	dodaj(CIALO, {
		{ 11.16, -1.80, 0.92, 14, -20, 0, 40, 96, 20, 40, 96, 20, 0, 0 }, { 11.29, -2.60, 1.00, 14, -30, 0, 20, 120, 20, 20, 120, 20, 0, 10 }, -- podmuch
		{ 11.31, 0, 0.90, 0, -20, 0, 100, 100, 10, 100, 100, 10, 0, 10 }, { K - 0.02, 0, 0.72, 0, -12, 0, 60, 90, 10, 60, 90, 10, 0, 6 }, -- leci na ogon …
		{ K + 0.06, 0, 0.50, 0, 20, 0, -14, 40, 4, -14, 40, 4, 0, -4 }, { K + 0.20, 0, 0.62, 0, 4, 0, -20, 34, 6, -20, 34, 6, 0, 0 }, -- … klap
		{ M - 0.04, 0, 0.61, 0, 8, 0, 10, 14, 12, 10, 14, 12, 0, -8 }, -- smutny, patrzy w ziemię
		{ M + 0.10, 0, 0.62, 0, -6, 0, 20, 26, 30, 20, 26, 30, 0, -8 }, -- puk w stopę
		{ H - 0.18, 0, 0.62, 0, 16, 0, 56, 6, 10, 56, 6, 10, 0, -12 }, -- schyla się po Marsa
		{ H, 0, 0.62, 0, 2, 0, 34, -10, 62, 34, -10, 62, 0, -2 }, -- ma go w łapach
		{ H + 0.35, 0, 0.62, 0, -2, 0, 38, -12, 66, 38, -12, 66, 0, 2 }, { 14.68, 0, 0.62, 0, -2, 0, 38, -12, 66, 38, -12, 66, 0, 2 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.29, -1.98, 0.40, 14 }, { 11.31, 0, 0.60, 0 }, { K, 0, 0.60, 0 }, { K + 0.10, 0, 0.34, 0 }, { 14.68, 0, 0.34, 0 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.29, -1.50, 0.40, 14 }, { 11.31, 0, 0.80, 0 }, { K, 0, 0.80, 0 }, { K + 0.12, 0, 0.34, 0 }, { M, 0, 0.34, 0 }, { M + 0.07, 0, 0.50, 0 }, { M + 0.18, 0, 0.34, 0 }, { 14.68, 0, 0.34, 0 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	if not GOL and t > OD and t < Plan.KLAP then h += 7 * (1 - udzial(OD, Plan.KLAP, t) ^ 2) end -- spada z góry kadru
	return h
end
local function siedzi(t) return if GOL then (if t > OD and t < DO then 1 else 0) else gladko(OD, OD + 0.06, t) * (if t < DO then 1 else 0) end
-- 0–1: jak mocno w tej chwili pcha (stuknięcia kołyski); czyta to portret i cały kotek
local function stuk(t)
	local w = 0
	for _, s in Plan.STUKI do w = max(w, gladko(s - 0.10, s, t) * (1 - gladko(s + 0.06, s + 0.40, t))) end
	return max(w, gladko(Plan.SKLADA - 0.06, Plan.SKLADA, t) * (1 - gladko(11.1, 11.3, t)))
end

---------------------------------------------------------------- peleryna: wiatr 0–1 w tył
local WIATR = { { 0, 0.10 }, { 0.6, 0.12 }, { 1.0, 0.30 }, { 1.3, 0.10 }, { 2.78, 0.06 }, { 2.88, 1 }, { 3.5, 0.9 }, { 4.1, 0.25 }, { 5.0, 0.6 }, { 5.6, 0.25 }, { 7.6, 0.2 }, { 8.4, 0.7 }, { 9.0, 0.3 }, { 10.6, 0.05 }, { 10.92, 0.8 }, { 11.3, 0.7 } }
if GOL then dodaj(WIATR, { { 11.40, 1 }, { 11.86, 0.9 }, { 12.3, 0.30 }, { 16, 0.15 } }) else dodaj(WIATR, { { 11.50, 0.9 }, { 11.75, 0.1 }, { 16, 0.08 } }) end

---------------------------------------------------------------- twarz
-- czas, patrzy na cel: głowa 0–1, oczy 0–1 (białka i ruchome źrenice), wielkość źrenicy
local PATRZY = { { 0, 0, 0, 1 }, { 0.16, 0, 0, 1 }, { 0.30, 0.4, 0, 1 }, { 0.44, 0.7, 0.3, 0.8 }, { 0.62, 0.55, 1, 0.56 }, { 1.02, 0.45, 1, 0.50 }, { 1.24, 0, 0.6, 0.8 }, { 1.27, 0, 0.6, 0.8 }, { 1.50, 0.70, 1, 0.8 }, { 2.24, 0.76, 1, 0.8 }, { Plan.CISZA + 0.06, 1, 1, 0.80 }, { 2.72, 1, 1, 0.80 }, { 2.80, 0.6, 1, 0.5 }, { 2.94, 0, 0.8, 0.5 }, { 3.2, 0, 0, 1 } }
if GOL then
	dodaj(PATRZY, { { 11.38, 0, 0, 1 }, { 12.0, 0.5, 1, 0.70 }, { 12.3, 0.8, 1, 0.80 }, { 14.68, 0.8, 1, 0.80 }, { 14.72, 0, 0, 1 } })
else
	local M, H = Plan.MARS_TOCZY, Plan.PRZYTULA
	dodaj(PATRZY, { { 10.98, 0, 0, 1 }, { 11.1, 0, 1, 0.44 }, { 11.58, 0, 1, 0.40 }, { 11.75, 0, 0.6, 0.8 }, { M - 0.05, 0, 0.3, 1 }, { M + 0.10, 0.25, 1, 0.62 }, { H, 0.25, 1, 0.80 }, { H + 0.5, 0.7, 1, 0.84 }, { 14.68, 0.7, 1, 0.84 }, { 14.72, 0, 0, 1 } })
end
-- czas, uśmiech z kłami 0–1, dmucha 0–1, policzki 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu), puszcza oko 0–1, oczy roześmiane 0–1
local MINA = {
	{ 0, 0, 0, 0, 0, 0, 0, 0 }, { 0.14, 0, 0, 0, 0, 2, 0, 0 }, { 0.24, 1, 0, 0, 0, 2, 0, 0 }, { 0.44, 1, 0, 0, 0, 2, 0, 0 }, { 0.56, 0, 1, 0, 0, -14, 0, 0 }, { 1.06, 0, 1, 0, 0, -10, 0, 0 }, { 1.16, 0, 0, 0, 0, 4, 0, 0 },
	{ 1.40, 0, 0, 1, 0, -20, 0, 0 }, { 2.24, 0, 0, 1, 0, -26, 0, 0 }, { 2.32, 0, 0, 0, 0, 4, 0, 0 }, { 2.38, 1, 0, 0, 0, 6, 0, 0 }, { 2.44, 1, 0, 0, 0, 6, 1, 0 }, { 2.70, 1, 0, 0, 0, 6, 1, 0 }, { 2.76, 1, 0, 0, 0, 2, 0, 0 }, { 2.88, 1, 0, 0, 0, -40, 0, 0 }, { 3.4, 1, 0, 0, 0, -30, 0, 0 },
	{ 4.0, 1, 0, 0, 0, 0, 0, 0 }, { 7.66, 1, 0, 0, 0, -6, 0, 0 }, { 7.80, 0, 0, 1, 0, -20, 0, 0 }, { 8.86, 0, 0, 1, 0.1, -34, 0, 0 }, { 8.98, 1, 0, 0, 0, 4, 0, 0 }, { 10.44, 1, 0, 0, 0, 0, 0, 0 }, { 10.56, 0, 0, 1, 0, -10, 0, 0 }, { 10.86, 0, 0, 1, 0, -14, 0, 0 }, { 10.92, 1, 0, 0, 0, -6, 0, 0 },
}
if GOL then
	dodaj(MINA, { { 11.38, 1, 0, 0, 0, -30, 0, 0 }, { 11.90, 1, 0, 0, 0, -20, 0, 0 }, { 12.14, 1, 0, 0, 0, 4, 0, 0 }, { 12.40, 1, 0, 0, 0, 4, 0, 1 }, { 12.72, 1, 0, 0, 0, 4, 0, 1 }, { 12.80, 1, 0, 0, 0, 4, 0, 0 }, { 14.68, 1, 0, 0, 0, 4, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0, 0 } })
else
	local K, M, H = Plan.KLAP, Plan.MARS_TOCZY, Plan.PRZYTULA
	dodaj(MINA, { { 11.02, 1, 0, 0, 0, -10, 0, 0 }, { 11.08, 0, 1, 0, 0, -30, 0, 0 }, { K + 0.10, 0, 1, 0, 0, -36, 0, 0 }, { K + 0.24, 0, 0, 0, 0.5, -34, 0, 0 }, { M, 0, 0, 0, 0.5, -34, 0, 0 }, { M + 0.12, 0, 0, 0, 0, 0, 0, 0 }, { H + 0.05, 0.3, 0, 0, 0, 6, 0, 0 }, { H + 0.25, 1, 0, 0, 0, 6, 0, 1 }, { H + 0.9, 1, 0, 0, 0, 6, 0, 1 }, { H + 1.0, 0.8, 0, 0, 0, 6, 0, 0 }, { 14.68, 0.8, 0, 0, 0, 6, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0, 0 } })
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.10, 0, 0, 0 }, { 0.18, 1, 14, 0 }, { 0.44, 1, 10, 0 }, { 0.60, 1, -14, 0.10 }, { 1.05, 1, -14, 0.11 }, { 1.24, 1, 10, 0 }, { 1.42, 1, 22, -0.02 }, { 2.26, 1, 26, -0.03 }, { 2.38, 1, 12, 0.05 }, { 2.72, 1, 12, 0.05 }, { 2.88, 1, 20, 0 }, { 7.66, 1, 22, -0.02 }, { 7.9, 1, -14, 0.06 }, { 8.9, 1, -20, 0.08 }, { 9.0, 1, 26, -0.03 }, { 10.92, 1, 24, -0.02 } }
if GOL then dodaj(BRWI, { { 11.9, 1, 8, 0.03 }, { 12.3, 1, -4, 0.09 }, { 14.68, 1, -4, 0.09 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.06, 1, -20, 0.12 }, { 11.6, 1, -20, 0.12 }, { 11.98, 1, -24, 0.05 }, { 12.1, 1, -10, 0.12 }, { 12.5, 1, -6, 0.09 }, { 14.68, 1, -6, 0.09 }, { 14.72, 0, 0, 0 } }) end
-- pierścień na głowie: ile stopni przechylony (w bok, do przodu), ile uniesiony, prędkość wirowania dodaje `_obrecz`; po obronie zjeżdża na jedno ucho
local OBRECZ = { { 0, 7, -9, 0 }, { 0.62, 4, -20, 0.02 }, { 1.2, 7, -9, 0 }, { 2.80, 7, -9, 0 }, { 2.90, 0, 24, 0.10 }, { 3.30, 2, -26, 0.14 }, { 3.9, 7, -9, 0 }, { 10.92, 7, -9, 0 } }
if GOL then dodaj(OBRECZ, { { 11.4, 2, 10, 0.05 }, { 11.98, 2, 6, 0.05 }, { 12.08, 9, -16, 0.10 }, { 12.3, 7, -9, 0 }, { 16, 7, -9, 0 } }) else dodaj(OBRECZ, { { 11.1, 7, -9, 0 }, { 11.3, 0, -20, 0.2 }, { Plan.KLAP, 0, -14, 0.34 }, { Plan.KLAP + 0.12, 22, -6, -0.02 }, { Plan.KLAP + 0.24, 17, -6, 0.02 }, { 14.68, 17, -6, 0 }, { 14.72, 7, -9, 0 }, { 16, 7, -9, 0 } }) end

---------------------------------------------------------------- budowa
local function hex(s) return Color3.fromHex(s) end
local function siatka(d, barwy, skala, dom)
	local em = L.siatka()
	local r = 0
	for _, x in d.v do r = max(r, abs(x) / 1000) end
	L.naroza(em, r + 0.02)
	local kol = {}
	for i, b in barwy do kol[i] = em:AddColor(hex(b), 1) end
	local function w(i) return em:AddVertex(V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000) end
	for i = 1, #d.t, 4 do
		local c = kol[d.t[i + 3]]
		em:SetFaceColors(em:AddTriangle(w(d.t[i]), w(d.t[i + 1]), w(d.t[i + 2])), { c, c, c })
	end
	local m = L.czesc(em, if d.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
	if d.neon then m.Color = RGB(205, 205, 210) end
	local b = m.Size
	m.Name, m.Size, m.Parent = "Kotek", b * skala, dom
	return m, b
end
-- cz: { m, k = kość, b = rozmiar w skali 1 }; ruchome części stroju mają też n (nazwa z DaneStroju) i stoją na liście przed ciałem: Klocki.pozy bierze z każdej kości ostatni wpis, a to ma być prawdziwy tułów i głowa
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	s.astronom = if wzor then wzor.astronom else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.astronom then s.cs = {} end
	local function wpisz(m, k, b, n, os)
		local c = { m = m, k = k, b = b, n = n, os = os }
		table.insert(s.cz, c)
		if n then
			c.wid, m.Transparency = false, 1
			s.cs[n] = c
		end
	end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot") or s.astronom and (c.k:find("Tail") or c.n and c.n:find("Peleryna"))) then -- ogon i peleryna strzelca wystawałyby spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.astronom then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchoma peleryna i pierścień kotka z boiska
			local m, b = siatka(d, Dane.barwy, skala, dom)
			wpisz(m, d.kosc, b)
		end
	end
	local function klocek(rozm, kolor, mat)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = "Kotek", rozm, kolor, mat or Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		return p
	end
	if portret then
		s.pow = {}
		for _, x in { -0.43, 0.43 } do
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFD23F"), Enum.Material.Neon) })
		end
		if s.astronom then -- mały Saturn, który kręci się na łapie jak piłka na palcu
			local Mix = require(script.Parent.Mix)
			local m = Mix.czesc(require(script.Parent.DaneZabawki), "Zabawka"):Clone()
			s.zabawka = { m = m, b = m.Size }
			m.Name, m.Transparency, m.Parent = "Kotek", 0, dom
		end
	else
		s.oczy = {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.30, 0.09, 0.04), hex("1B1625")), b = klocek(V3(0.30, 0.09, 0.04), hex("1B1625")) })
		end
	end
	return s
end

function P:ustaw_miejsce(O, przod, prawo) self.O, self.f, self.r = O, przod, prawo end
function P.przod(t) return klucze(CIALO, t % P.DLUGOSC, 2) end -- gdzie stoi: wzdłuż strzału
function P:but(t) -- czubek prawej łapy
	return self.O + self.f * (klucze(PRAWA, t, 2) + 0.7) + self.r * (0.3 * self.k) + V3(0, klucze(PRAWA, t, 3), 0)
end
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.n or c.k] or R.Head) end end
function P:_od(a, b) return CF((self.st[b] - self.st[a]) * self.k) end -- staw b względem stawu a, w spoczynku

-- uszy, ogon i ręce: wspólne dla całej postaci i zbliżenia
function P:_dodatki(R, t, ucho, ogon, wyzej) -- wyzej: o ile stopni ogon jest podniesiony
	for i, n in { "LeftEar", "RightEar" } do
		local z = if i == 1 then 1 else -1
		R[n] = R.Head * self:_od("Head", n) * KAT(rad(ucho + 2.5 * sin(t * TAU / P.DLUGOSC * 15 + i)), 0, rad(z * 3 * sin(t * TAU / P.DLUGOSC * 12 + i * 2)))
	end
	if ogon then
		local w = TAU / P.DLUGOSC
		R.Tail = R.LowerTorso * self:_od("LowerTorso", "Tail") * KAT(rad(6 * sin(t * w * 10) + (wyzej or 0)), rad(14 * sin(t * w * 10 + 0.6) + ogon), 0)
		R.TailTip = R.Tail * self:_od("Tail", "TailTip") * KAT(rad(9 * sin(t * w * 10 - 0.7)), 0, rad(12 * sin(t * w * 10 - 0.4)))
	end
end
function P:_reka(R, n, przod, bok, lok, wyd, skr) -- wyd: o ile ręka się wyciąga (bramkarz w paradzie), skr: o ile przedramię zgina się do środka
	wyd = (wyd or 0) * self.k
	local z = if n == "Right" then 1 else -1
	local bark = R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm") * KAT(rad(przod), 0, rad(z * bok))
	R[n .. "UpperArm"] = bark
	R[n .. "LowerArm"] = bark * CF(0, -0.55 * wyd, 0) * self:_od(n .. "UpperArm", n .. "LowerArm") * KAT(0, rad(z * (skr or 0)), 0) * KAT(rad(lok), 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.45 * wyd, 0) * self:_od(n .. "LowerArm", n .. "Hand") * KAT(rad(lok * 0.15), 0, 0)
end

---------------------------------------------------------------- ruchome części stroju
function P:_czesc(R, n, cf, s) -- cf nil: schowana; s: skala względem zapieczonej
	local c = self.cs[n]
	if not c then return end
	if c.wid ~= (cf ~= nil) then
		c.wid = cf ~= nil
		c.m.Transparency = if cf then 0 else 1
	end
	if cf and c.s ~= s then
		c.s = s
		c.m.Size = c.b * s * self.k
	end
	R[n] = cf or R.Head
end
-- część twarzy: p: gdzie ma być jej środek (od stawu głowy, w skali 1), s: skala, obr: obrót w płaszczyźnie twarzy (stopnie)
function P:_naTwarzy(R, n, s, p, obr)
	if not s then return self:_czesc(R, n) end
	local os = self.cs[n].os
	self:_czesc(R, n, R.Head * CF((p or os) * self.k) * KAT(0, 0, rad(obr or 0)) * CF(-os * s * self.k), s)
end
-- PIERŚCIEŃ NA GŁOWIE: a przechył w bok, b do przodu (stopnie; ujemny: przód wyżej), h uniesiony, s: skala (portret ściska go na boki)
function P:_obrecz(R, a, b, h, wir, s)
	local os = self.cs.Obrecz.os
	self:_czesc(R, "Obrecz", R.Head * CF((os + V3(0, h, 0)) * self.k) * KAT(rad(-b), 0, rad(a)) * CF(-os * s * self.k), s)
end
-- PELERYNA: cztery człony na zawiasach. Każdy idzie za plecami sprzed coraz dawniejszej chwili, wisi pionowo, a rozbieg i wiatr odchylają ją do tyłu.
local HAK = V3(DaneS.HAK[1], DaneS.HAK[2], DaneS.HAK[3])
function P:_peleryna(R, t, dol)
	local K, w = self.k, klucze(WIATR, t, 2)
	local p = R.UpperTorso * ((HAK - self.st.UpperTorso) * K)
	local tyl0 = nil
	for i, dl in DaneS.czlony do
		local od = 0.03 * i
		local q0 = t - od
		if t > OD then q0 = max(OD + 0.01, q0) end
		if t > DO then q0 = max(DO + 0.03, q0) end
		local _, tul = self:_tulow(q0)
		local tyl = (tul.ZVector * V3(1, 0, 1)).Unit
		if tyl0 and tyl:Dot(tyl0) < 0.2 then tyl = tyl0:Lerp(tyl, 0.4).Unit end -- przy szybkim obrocie człony skręcają się łagodnie
		tyl0 = tyl
		local fala = sin(t * mix(3.1, 9.5, w) - i * 0.95)
		local kat = rad(9 + 3 * i + 66 * w + (4 + 11 * w) * fala)
		kat = max(kat, -math.asin(math.clamp(tul.YVector:Dot(tyl), -1, 1)) * 0.9 + rad(7)) -- gdy pochyla się do przodu, materiał leży na plecach
		local d = tyl * sin(kat) - Y * cos(kat)
		local q = p + d * (dl * K)
		if q.Y < dol + 0.12 then -- dół kładzie się na murawie
			d = V3(d.X, 0, d.Z)
			d = (if d.Magnitude > 0.05 then d.Unit else tyl)
			local y = math.clamp((dol + 0.12 - p.Y) / (dl * K), -0.98, 0.98)
			d = d * sqrt(1 - y * y) + Y * y
			q = p + d * (dl * K)
		end
		local bok = Y:Cross(tyl).Unit -- +X członu
		bok = (bok + Y * (0.10 * w * sin(t * 7.3 - i * 0.8))).Unit
		bok = (bok - d * bok:Dot(d)).Unit
		self:_czesc(R, "Peleryna" .. i, CFrame.fromMatrix(p, bok, -d), 1)
		p = q
	end
end
-- TWARZ. x: { oczy 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), usmiech, dmucha, policzki, brwi = { widać, kąt, wyżej } }
function P:_twarz(R, x)
	local K, o = self.k, x.oczy
	for i, l in { "P", "L" } do
		local z = if i == 1 then 1 else -1
		local os = V3(0.43 * z, 0.87, -0.85)
		if o > 0.02 then
			local s = 0.90 + 0.22 * o -- oko rośnie razem z białkiem
			self:_naTwarzy(R, "Bialko" .. l, V3(s, s, 1))
			local zr = mix(1, x.zr, o)
			local g = Vector3.zero
			if x.cel then
				local d = R.Head:PointToObjectSpace(x.cel) / K - V3(0.43 * z, 0.87, -0.80)
				d = d.Unit
				local luz = max(0, s * 1.02 - zr)
				g = V3(d.X * 0.200 * luz, d.Y * 0.235 * luz, 0)
			end
			self:_naTwarzy(R, "Zren" .. l, V3(zr, zr, 1), os + g)
		else
			self:_naTwarzy(R, "Bialko" .. l)
			self:_naTwarzy(R, "Zren" .. l)
		end
		local b = x.brwi
		if b[1] > 0.02 then self:_naTwarzy(R, "Brew" .. l, V3(1, mix(0.3, 1, b[1]), 1), V3(0.43 * z, 1.15 + b[3], -0.87), z * b[2]) else self:_naTwarzy(R, "Brew" .. l) end
	end
	local u = x.usmiech
	self:_naTwarzy(R, "Pysk", if u > 0.04 then V3(mix(0.55, 1, u), max(0.12, u), 1) else nil)
	self:_naTwarzy(R, "Dmuch", if u <= 0.04 and x.dmucha > 0.05 then V3(1, 1, mix(0.8, 1.05, x.dmucha)) else nil)
	self:_naTwarzy(R, "Policzki", if u <= 0.04 and x.policzki > 0.05 and x.dmucha <= 0.05 then V3(1, 1, x.policzki) else nil, V3(0, 0.43, -0.80 + 0.04 * x.policzki))
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	if self.astronom then return self:_portret(R, gl, t, otw) end
	for _, n in { "Right", "Left" } do
		local r = if n == strona then reka else 0.25 * reka
		self:_reka(R, n, mix(-6, 74, r), mix(14, 20, r), mix(24, 50, r))
	end
	self:_dodatki(R, t, mix(-14, 3, otw) + ucho, 0)
	for _, p in self.pow do
		local h = mix(0.50, 0.10 + 0.13 * zmruz, otw)
		p.lid.Size = V3(0.42, h, 0.04) * self.k
		p.lid.CFrame = gl * CF(V3(p.x, 0.37 - h / 2, -0.835) * self.k)
		p.rz.CFrame = gl * CF(V3(p.x, 0.37 - h, -0.838) * self.k) * KAT(0, 0, rad(if p.x > 0 then 7 + 9 * zmruz else -7 - 9 * zmruz) * otw)
		p.sw.Size = V3(0.22, 0.09 * max(0.05, otw), 0.02) * self.k
		p.sw.CFrame = gl * CF(V3(p.x, -0.03, -0.80 - 0.02 * otw) * self.k)
	end
	self:_poloz(R)
end
-- PORTRET STRZELCA. Zapowiedź: uśmiech z kłami i mały Saturn kręcący się nad łapą. Starcie: to samo co cały kotek w tej chwili sceny; łapa z Saturnem cofa się i stuka razem z kołyską.
-- Łapy na planszy, każda: przód, bok, łokieć, wydłużenie, skręt (kąty z planszy Butterfly Effect: obok pyszczka, przed ramką)
local PLAKAT, STUKA, LEWA_L = { 47, -44, 42, 0.43, -8 }, { 66, -34, 30, 0.50, -4 }, { 34, -26, 46, 0, -24 }
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local mi = {}
	for i = 2, 8 do mi[i] = if starcie then klucze(MINA, te, i) else 0 end
	local st = if starcie then stuk(te) else 0
	local zle = if starcie then gladko(Plan.WYGINA, 8.2, te) * (1 - gladko(8.9, Plan.PROSTUJE, te)) else 0
	do
		local a = {}
		for i = 1, 5 do a[i] = mix(PLAKAT[i], STUKA[i], st) end
		self:_reka(R, "Right", a[1] + 2.5 * sin(3.4 * w) - 12 * zle, a[2], a[3], a[4], a[5])
		local l = LEWA_L
		self:_reka(R, "Left", l[1] + 30 * st, l[2], l[3] + 10 * st, l[4], l[5])
	end
	self:_dodatki(R, w, mix(-14, 3, otw) + mi[6])
	self:_obrecz(R, 5 + 2 * sin(2.2 * w) + 8 * zle, -10, 0.02 * abs(sin(3 * w)) + 0.05 * st, 0, V3(0.74, 1, 0.86)) -- z boków ścięty: szeroki wystawałby spod ramki
	do
		local z = self.zabawka
		local s = K * (if starcie then 0.25 else 0.28 * gladko(0.05, 0.3, w)) * (1 + 0.16 * st)
		z.m.Transparency = if s > 0.02 then 0 else 1
		if s > 0.02 then
			z.m.Size = z.b * s
			local p = R.RightHand * V3(0, -0.24 * K, 0) + gl.YVector * ((0.36 + 0.05 * sin(4 * w) - 0.08 * zle) * K) + gl.RightVector * (0.20 * K)
			z.m.CFrame = CF(p) * gl.Rotation * KAT(rad(-16), 0, rad(-14 + 5 * sin(2.6 * w) - 24 * zle)) * KAT(0, 0.55 * sin(2.4 * w), 0)
		end
	end
	local br = if starcie then { 1, klucze(BRWI, te, 3), klucze(BRWI, te, 4) } else { 1, 18, 0 }
	self:_twarz(R, { oczy = otw, zr = mix(0.70, 0.46, zle), cel = if starcie then gl * V3(-1.2 * K, -0.1 * K, -6 * K) else gl * V3(-0.3 * K, 0, -8 * K), usmiech = if starcie then mi[2] else gladko(0.40, 0.56, w), dmucha = mi[3], policzki = mi[4], brwi = br })
	for _, p in self.pow do
		local h = 0.56 * max(1 - otw, mi[5])
		p.rz.Transparency, p.sw.Transparency = 1, 1
		p.lid.Transparency = if h < 0.02 then 1 else 0
		p.lid.Size = V3(0.50, max(0.02, h), 0.04) * K
		p.lid.CFrame = gl * CF(V3(p.x, 0.41 - h / 2, -0.89) * K)
	end
	self:_poloz(R)
end

---------------------------------------------------------------- cały kotek
function P:_tulow(t) -- miednica i tułów w chwili t
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local od = sin(t * TAU / P.DLUGOSC * 8) * (1 - gladko(1.3, 1.5, t) * (1 - gladko(3.6, 3.9, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local drzy = gladko(1.9, Plan.NACIAGNIETA, t) * (1 - gladko(Plan.CISZA - 0.04, Plan.CISZA, t)) + gladko(2.66, 2.78, t) * (1 - gladko(Plan.PUSZCZA - 0.02, Plan.PUSZCZA, t)) -- guma ciągnie, kotek drży
	local pcha = stuk(t) * (if t > 5.2 and t < 10.4 then 1 else 0)
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + 0.035 * drzy * sin(71 * t) + 0.35 * pcha) + V3(0, k[3] + sk + 0.02 * od, 0), przod) * KAT(rad(-k[5] * 0.35), 0, rad(1.2 * drzy * sin(63 * t)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-(k[5] + 14 * pcha) * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od, cel, ile) -- cel: na co patrzy głowa (w układzie tułowia), ile 0–1
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)
	local szyja = tul * self:_od("UpperTorso", "Head")
	if cel and ile > 0 then
		local d = szyja:PointToObjectSpace(cel) - V3(0, 0.75 * self.k, 0)
		local a, b = math.deg(math.atan2(-d.X, -d.Z)), math.deg(math.atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z)))
		ob, po = mix(ob, math.clamp(a, -78, 78), ile), mix(po, math.clamp(b, -34, 40), ile)
	end
	return szyja * KAT(0, rad(ob), 0) * KAT(rad(po), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc wyciągnięta trochę rośnie. Czas, prawa, lewa
local SIEGA = { { 0.12, 0, 0 }, { 0.22, 0.34, 0 }, { 0.44, 0, 0 }, { 1.10, 0, 0 }, { 1.22, 0.30, 0.30 }, { 1.5, 0.42, 0.42 }, { 2.2, 0.62, 0.62 }, { 2.80, 0.66, 0.66 }, { 2.88, 0.40, 0.40 }, { 3.1, 0.30, 0.30 }, { 3.7, 0.24, 0.24 }, { 3.95, 0, 0 }, { 4.8, 0, 0 }, { 5.0, 0.4, 0.4 }, { 5.3, 0.1, 0.1 }, { 10.8, 0, 0 }, { 10.92, 0.4, 0.4 }, { 11.1, 0.3, 0.3 } }
if GOL then dodaj(SIEGA, { { 11.37, 0, 0 }, { 11.4, 0.2, 0.2 }, { 12.1, 0.1, 0 }, { 12.34, 0.42, 0 }, { 14.68, 0.42, 0 }, { 14.72, 0, 0 } }) else dodaj(SIEGA, { { 11.3, 0.3, 0.3 }, { 11.6, 0, 0 }, { Plan.PRZYTULA - 0.3, 0, 0 }, { Plan.PRZYTULA - 0.16, 0.34, 0.34 }, { Plan.PRZYTULA, 0.16, 0.16 }, { 14.68, 0.16, 0.16 }, { 14.72, 0, 0 } }) end

-- udo i goleń do kostki `st` (odwrotna kinematyka); zwraca kostkę w zasięgu nogi i kolano
function P:_noga(R, n, st)
	local K, bio = self.k, R.LowerTorso
	local H = (bio * self:_od("LowerTorso", n .. "UpperLeg")).Position
	local d = st - H
	local U, G = UDO * K, GOLEN * K
	local dl = math.clamp(d.Magnitude, 0.15 * K, U + G - 0.004)
	local e = d.Unit
	st = H + e * dl
	local x0 = (U * U - G * G + dl * dl) / (2 * dl)
	local kol = H + e * x0 + bio.RightVector:Cross(e).Unit * sqrt(max(0, U * U - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		local x = bio.RightVector
		return CFrame.fromMatrix(p, (x - y * x:Dot(y)).Unit, y)
	end
	R[n .. "UpperLeg"], R[n .. "LowerLeg"] = kosc(H, kol), kosc(kol, st)
	return st, kol
end

function P:ustaw(te)
	local s, t = P.SCENA, te % Czas.D
	if not (s and t > OD and t < DO) then return self:_ustaw(t) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	if GOL then -- siedzi na Marsie i jedzie razem z nim
		local a, b, h = Plan.jazda(t)
		self.O += s[2] * a + s[3] * b + Y * (h + Plan.MARS_R - 0.42)
	end
	L.naBoisku(function() self:_ustaw(t, true) end)
	self.O, self.f, self.r = O, f, r
end
-- na co patrzy: zabawki → Saturn → kamera → (gol, obrona) kamera albo Mars w łapach
function P:_cel(t, naScenie, R)
	if naScenie then
		if not GOL and t > Plan.MARS_TOCZY - 0.1 and t < Plan.PRZYTULA + 0.30 then return self.O + self.f * 2.4 + Y * 0.6 end
		return L.gdzieKamera()
	end
	local bok = self.r * P.STRONA -- od kamery
	if t < 0.5 then return self.O + Y * 1.2 end
	if t < 1.25 then return self.O + bok * 11 + self.f * 1 + Y * (3 + 6 * gladko(0.4, 1.0, t)) end
	return L.doSceny(L.gdzieKamera())
end
function P:_ustaw(t, naScenie)
	local K, k, R = self.k, {}, {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local mied, tul, od, sk, kk = self:_tulow(t)
	R.LowerTorso, R.UpperTorso = mied, tul
	local st0 = stuk(t) * (if t > 5.2 and t < 10.4 then 1 else 0)
	local fala = if GOL then gladko(Plan.MACHA, Plan.MACHA + 0.1, t) * (1 - gladko(14.6, 14.68, t)) * 24 * sin(TAU * 2.1 * (t - Plan.MACHA)) else 0 -- macha
	self:_reka(R, "Right", mix(k[7], 92, st0), k[8] + fala, mix(k[9], 4, st0) + 0.4 * fala, klucze(SIEGA, t, 2) + 0.3 * st0, 50 * gladko(0, -14, k[8]))
	self:_reka(R, "Left", mix(k[10], 92, st0), k[11], mix(k[12], 4, st0), klucze(SIEGA, t, 3) + 0.3 * st0, 50 * gladko(0, -14, k[11]))
	local wg, wo = klucze(PATRZY, t, 2), klucze(PATRZY, t, 3)
	local cel = if wg > 0.01 or wo > 0.01 then self:_cel(t, naScenie, R) else nil
	R.Head = self:_glowa(t, tul, od, cel, wg)
	local si = siedzi(t)
	local dol = self.O.Y
	self:_dodatki(R, t, klucze(MINA, t, 6), 20 * gladko(2.8, 3.0, t) * (1 - gladko(3.5, 4.2, t)) + 26 * si, -12 - 20 * si) -- ogon nad trawą
	if self.astronom then
		self:_peleryna(R, t, if GOL and naScenie then dol - 6 else dol)
		self:_obrecz(R, klucze(OBRECZ, t, 2), klucze(OBRECZ, t, 3), klucze(OBRECZ, t, 4), 0, V3(1, 1, 1))
		self:_twarz(R, { oczy = wo, zr = klucze(PATRZY, t, 4), cel = cel, usmiech = klucze(MINA, t, 2), dmucha = klucze(MINA, t, 3), policzki = klucze(MINA, t, 4), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	do -- powieki: przymknięte ze smutku, jedno oko puszczone albo oba roześmiane
		local z, oko, hej = klucze(MINA, t, 5), klucze(MINA, t, 7), klucze(MINA, t, 8)
		for i, o in self.oczy do
			local w = max(hej, if (i == 1) == (P.STRONA > 0) then oko else 0)
			local h = 0.58 * max(z, w)
			o.lid.Transparency = if h < 0.02 then 1 else 0
			o.lid.Size = V3(0.52, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.885) * K))
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				p.Transparency = if w > 0.7 then 0 else 1
				p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.105, 0.90, -0.915) * K) * KAT(0, 0, rad(-zn * 34)))
				p.Size = V3(0.28, 0.09, 0.04) * K
			end
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; gdy siedzi, stopy są przed brzuchem
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * sin(as)
		local st = self.O + self.f * klucze(tor, t, 2) + V3(0, wys + sk * 0.92, 0) + kier:Cross(Y) * (mix(0.3, 0.36, si) * K * z)
		if si > 0 then st = st:Lerp(mied.Position * V3(1, 0, 1) + kier * 0.86 + V3(0, dol + wys + sk, 0) + kier:Cross(Y) * (0.36 * K * z), si) end
		local kol
		st, kol = self:_noga(R, n, st)
		local lotna = max(gladko(2.80, 2.90, t) * (1 - gladko(if i == 1 then 3.60 else 3.2, if i == 1 then 3.84 else 3.6, t)), 0)
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(mix(-24 * min(1, max(0, wys - 0.29) * 2 + sk * 1.2), -ug - 34, lotna), if GOL then 40 else 62, si)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
	self.chwyt = (R.RightHand * V3(0, -0.20 * K, 0) + R.LeftHand * V3(0, -0.20 * K, 0)) / 2 -- między łapami: tu trzyma pierścień, a po obronie Marsa
	self.pysk = R.Head * CF(0, 0.44 * K, -0.95 * K)
end
return P
