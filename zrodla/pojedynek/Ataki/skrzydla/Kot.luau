--!native
-- Strzelec Butterfly Effect: rudy kot gracza w szmaragdowej tunice, z czułkami i peleryną z motylich skrzydeł (DaneKota i DaneStroju: modele/skille/skrzydla_kot.py).
-- Kręci się za złotym motylkiem, pacnie i nie trafia, wstrzymuje oddech, a po jednym machnięciu rusza w piruet i kopie w wyskoku. W siłowaniu macha łapami razem z olbrzymem, opada z sił
-- i leciutko dmucha na ostatniego motylka. Po golu przylatuje na pelerynie i stoi bez ruchu z motylkiem na nosie. Po obronie siada, a motylek wraca mu na łapę.
-- Chwile bierze z Plan.luau, klucze są w czasie sceny, wszystko zależy tylko od t. Do 10,92 obie wersje (gol, obrona) są takie same.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local DaneS = require(script.Parent.DaneStroju)
local Czas = require(script.Parent.Czas)
local Plan = require(script.Parent.Plan)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt, abs = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt, math.abs
local Y = Vector3.yAxis
local TAU = 2 * pi
local GOL = Czas.GOL
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6
P.DLUGOSC = 16
function P.czas(t) return t end -- klucze są w czasie sceny
P.SCENA = nil -- (gol) { miejsce, przód, prawo } na boisku: tam kotek ląduje; podaje Strzal.ujecie
local OD, DO = 11.20, 14.70 -- od kiedy do kiedy stoi w P.SCENA

---------------------------------------------------------------- pozy
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.12, -4.60, 1.10, 52, 2, 0, -4, 16, 26, 10, 14, 24, 0, 4 }, -- coś zaszeleściło za uchem
	{ 0.27, -4.60, 1.13, 116, -8, 12, 26, 44, 44, 16, 40, 30, 0, 14 }, -- obraca się za motylkiem
	{ 0.42, -4.60, 1.12, 196, -12, 26, 158, 46, 74, -26, 50, 24, 0, 16 }, -- łapa w górę …
	{ 0.50, -4.60, 1.13, 226, -13, 30, 166, 42, 82, -30, 54, 24, 0, 16 },
	{ 0.60, -4.60, 1.02, 262, 14, -34, 88, -14, 6, -34, 62, 20, 0, 6 }, -- … i pudło
	{ 0.70, -4.60, 0.98, 292, 18, -30, 48, -34, 14, -20, 74, 14, 0, 4 },
	{ 0.84, -4.60, 1.10, 334, -6, 0, 34, 56, 40, 10, 64, 34, 0, 6 },
	{ 0.95, -4.62, 1.12, 358, -15, 0, 66, 34, 92, 66, 34, 92, 0, 4 }, -- motylek przed samym nosem: zez, łapki przy policzkach
	{ 1.10, -4.60, 1.02, 366, 8, 0, 60, 4, 88, 60, 4, 88, 0, 0 },
	{ 1.26, -4.56, 0.94, 367, 21, 0, 56, -24, 98, 56, -24, 98, 0, 4 }, -- usiadł na piłce: kotek zastyga
	{ 1.88, -4.54, 0.98, 367, 22, 0, 57, -25, 99, 57, -25, 99, 0, 5 },
	{ 2.02, -4.66, 1.10, 366, -19, 0, 26, 76, 34, 26, 76, 34, 0, 8 }, -- podmuch z jednego machnięcia
	{ 2.20, -4.66, 1.07, 366, -13, 0, 22, 66, 40, 22, 66, 40, 0, 6 },
	{ 2.34, -4.64, 0.95, 362, 6, 0, 52, 24, 104, 52, 24, 104, 0, 8 }, -- piąstki: tak!
	{ 2.47, -4.72, 0.82, 340, 22, -14, -30, 54, 16, 24, 50, 30, 0, 6 }, -- przysiad i zamach barkami
	{ 2.60, -4.22, 1.14, 420, -2, 16, 0, 118, 26, 0, 118, 26, 0, 6 }, -- wyskok w piruet
	{ 2.73, -3.62, 1.18, 540, -4, 10, 0, 150, 34, 0, 150, 34, 0, 8 },
	{ 2.86, -3.08, 1.14, 648, -2, 6, 0, 128, 18, 0, 128, 18, 0, 8 }, -- twarz do kamery, która stoi z lewej
	{ 2.98, -2.68, 1.08, 700, -4, -10, -46, 60, 8, 40, 60, 14, 0, 6 },
	{ 3.10, -2.36, 1.24, 710, -18, 8, -64, 56, 8, 66, 36, 12, 0, 6 }, -- kopnięcie: do kamery bokiem, lewa łapa w przód, prawa w tył
	{ 3.25, -2.18, 1.42, 712, -26, 10, -58, 74, 8, 72, 50, 10, 0, 8 },
	{ 3.55, -2.06, 1.16, 720, -8, 4, 0, 122, 12, 0, 122, 12, 0, 8 }, -- szybuje na pelerynie
	{ 3.86, -2.02, 0.96, 726, 8, 0, 6, 76, 16, 6, 76, 16, 0, 6 },
	{ 4.02, -2.02, 1.00, 732, 4, 0, 20, 40, 40, 20, 40, 40, 0, 10 },
	{ 4.18, -2.02, 1.16, 734, -13, 0, 0, 134, 6, 0, 134, 6, 0, 18 }, -- rozkłada łapy razem z olbrzymem
	{ 4.42, -2.02, 1.14, 734, -11, 0, 0, 126, 8, 0, 126, 8, 0, 16 },
	{ 4.72, -2.02, 1.00, 734, 4, 0, -34, 60, 10, -34, 60, 10, 0, 8 },
	{ 5.00, -1.90, 0.94, 734, 20, 0, 92, 6, 6, 92, 6, 6, 0, 8 }, -- uderzenie
	{ 5.30, -1.96, 1.04, 734, 2, 0, 4, 90, 12, 4, 90, 12, 0, 8 }, -- macha jak skrzydłami (`mach` dokłada ruch)
	{ 7.50, -1.96, 1.04, 734, 6, 0, 6, 88, 14, 6, 88, 14, 0, 6 },
	{ 7.78, -1.98, 0.96, 735, 18, 0, 10, 34, 12, 10, 34, 12, 0, -6 }, -- opada z sił
	{ 8.12, -2.00, 0.84, 736, 32, 0, 24, 8, 8, 24, 8, 8, 0, -14 },
	{ 8.48, -2.00, 0.84, 736, 30, 0, 22, 8, 10, 22, 8, 10, 0, -12 },
	{ 8.72, -2.00, 0.92, 735, 14, 0, 40, -6, 70, 40, -6, 70, 0, 2 }, -- a jednak: jeszcze jeden motylek
	{ 8.98, -2.06, 1.04, 734, -8, 0, 62, 6, 96, 62, 6, 96, 0, 4 }, -- wdech …
	{ 9.12, -1.94, 0.98, 734, 17, 0, 74, 8, 84, 74, 8, 84, 0, 4 }, -- … i leciutko dmucha
	{ 9.32, -1.94, 0.97, 734, 18, 0, 74, 8, 84, 74, 8, 84, 0, 4 },
	{ 9.42, -1.98, 0.84, 734, 12, 0, -24, 40, 20, -24, 40, 20, 0, 6 },
	{ 9.58, -1.98, 1.16, 734, -14, 0, 0, 142, 4, 0, 142, 4, 0, 18 }, -- olbrzym wraca
	{ 9.80, -1.98, 1.14, 734, -12, 0, 0, 136, 6, 0, 136, 6, 0, 16 },
	{ 9.98, -1.94, 0.94, 734, 16, 0, -10, 40, 8, -10, 40, 8, 0, 8 }, -- bije razem z nim
	{ 10.35, -2.02, 1.12, 734, -12, 0, -20, 132, 10, -20, 132, 10, 0, 14 }, -- wielki zamach
	{ 10.78, -2.06, 1.16, 734, -17, 0, -34, 142, 10, -34, 142, 10, 0, 16 },
	{ 10.92, -1.90, 0.94, 734, 22, 0, 90, -26, 6, 90, -26, 6, 0, 8 }, -- klaśnięcie
	{ 11.06, -1.90, 0.94, 734, 21, 0, 90, -26, 8, 90, -26, 8, 0, 8 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.18, -4.42, 0.29, 28 }, { 0.29, -4.56, 0.52, 116 }, { 0.39, -4.60, 0.29, 196 }, { 0.51, -4.60, 0.29, 200 }, { 0.60, -4.60, 0.48, 250 }, { 0.69, -4.60, 0.29, 302 }, { 0.78, -4.60, 0.29, 306 }, { 0.87, -4.52, 0.44, 336 }, { 0.96, -4.36, 0.29, 364 },
	{ 2.40, -4.36, 0.29, 364 }, { 2.52, -4.30, 0.40, 372 }, { 2.62, -4.06, 0.50, 430 }, { 2.74, -3.50, 0.44, 545 }, { 2.86, -2.94, 0.40, 660 }, { 2.95, -2.62, 0.30, 716 }, { 3.08, -2.54, 0.32, 720 }, { 3.26, -2.40, 0.56, 720 },
	{ 3.60, -2.24, 0.44, 720 }, { 3.84, -2.12, 0.29, 720 }, { 11.06, -2.12, 0.29, 720 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.10, -4.86, 0.29, 52 }, { 0.20, -4.70, 0.50, 104 }, { 0.30, -4.60, 0.29, 164 }, { 0.41, -4.60, 0.29, 168 }, { 0.50, -4.60, 0.48, 214 }, { 0.59, -4.60, 0.29, 262 }, { 0.70, -4.60, 0.29, 266 }, { 0.80, -4.62, 0.46, 312 }, { 0.90, -4.78, 0.29, 362 },
	{ 2.38, -4.78, 0.29, 362 }, { 2.50, -4.74, 0.50, 372 }, { 2.62, -4.20, 0.74, 430 }, { 2.74, -3.66, 0.82, 545 }, { 2.86, -3.40, 0.86, 660 }, { 2.94, -3.10, 0.82, 706 }, -- w piruecie łapa podciągnięta pod kolano …
	{ 3.01, -2.62, 0.84, 720 }, { 3.10, -1.66, 1.02, 720 }, { 3.20, -1.36, 1.60, 720 }, { 3.30, -1.28, 1.95, 720 }, { 3.46, -1.34, 1.42, 720 }, { 3.70, -1.60, 0.80, 722 }, { 3.90, -1.72, 0.29, 726 }, -- … i z obrotu idzie w piłkę
	{ 4.80, -1.72, 0.29, 726 }, { 4.90, -1.50, 0.44, 724 }, { 5.00, -1.30, 0.29, 724 }, { 5.20, -1.30, 0.29, 724 }, { 5.32, -1.50, 0.40, 726 }, { 5.44, -1.72, 0.29, 728 }, { 10.80, -1.72, 0.29, 728 }, { 10.86, -1.50, 0.42, 726 }, { 10.93, -1.30, 0.29, 724 }, { 11.06, -1.30, 0.29, 724 },
}
-- podskoki: początek, koniec, wysokość
local SKOKI = { { 2.35, 2.45, 0.10 }, { 2.52, 2.94, 0.95 }, { 3.06, 3.84, 1.05 }, { 9.44, 9.72, 0.80 } }
-- (gol) przylot: czas, przód, w prawo kotka, wysokość, pochylenie całego ciała, przechył
local LOT = { { 11.18, -11, 15, 18, 58, 26 }, { 11.42, -7.0, 8.4, 11.6, 60, 24 }, { 11.62, -3.2, 3.2, 5.6, 46, 14 }, { 11.78, -0.9, 0.7, 1.9, 8, 4 }, { Plan.KOT_LADUJE, 0, 0, 0, 0, 0 } }
-- (gol) na koniec odfruwa w prawo i w górę, za krawędź ekranu, zanim kadr wróci na boisko
local ODLOT = { { 14.42, 0, 0, 0, 0, 0 }, { 14.50, 0.1, 0.5, 0.7, 10, 6 }, { 14.70, 1.5, 9, 8, 40, 30 } }
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if GOL then
	local LA, NOS = Plan.KOT_LADUJE, Plan.NOS
	dodaj(CIALO, {
		{ 11.19, -1.90, 0.80, 734, 20, 0, -30, 40, 20, -30, 40, 20, 0, 10 },
		{ 11.21, 0, 1.10, 720, 0, 0, 0, 96, 4, 0, 96, 4, 0, 26 }, { 11.60, 0, 1.10, 720, 0, 0, 0, 104, 4, 0, 104, 4, 0, 22 }, -- leci na pelerynie
		{ LA - 0.06, 0, 1.12, 720, -10, 0, 20, 116, 10, 20, 116, 10, 0, 4 },
		{ LA + 0.05, 0, 0.62, 720, 30, -8, 46, 4, 4, -46, 46, 10, 0, 12 }, -- ląduje w przysiadzie, łapa na trawie
		{ LA + 0.17, 0, 0.64, 720, 27, -8, 46, 4, 6, -46, 46, 10, 0, 14 },
		{ LA + 0.36, 0, 1.16, 720, -9, 0, -10, 60, 40, -10, 60, 40, 0, 8 }, -- prostuje się
		{ NOS - 0.08, 0, 1.12, 720, -5, 0, -26, 46, 74, -26, 46, 74, 0, 2 }, -- łapy na biodra
		{ NOS + 0.06, 0, 1.13, 720, -10, 0, -28, 48, 76, -28, 48, 76, 0, 5 }, -- na nosie! ani drgnie
		{ 14.68, 0, 1.13, 720, -9, 0, -28, 48, 76, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 764, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 764, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.12, 0.29, 720 }, { 11.21, 0, 0.29, 712 }, { LA, 0.10, 0.29, 708 }, { 14.68, 0.10, 0.29, 708 }, { 14.72, -4.42, 0.29, 748 }, { 16, -4.42, 0.29, 748 } })
	dodaj(PRAWA, { { 11.19, -1.30, 0.29, 724 }, { 11.21, 0, 0.29, 728 }, { LA, -0.10, 0.29, 732 }, { 14.68, -0.10, 0.29, 732 }, { 14.72, -4.86, 0.29, 772 }, { 16, -4.86, 0.29, 772 } })
else
	local NL = Plan.NA_LAPIE
	dodaj(CIALO, {
		{ 11.24, -1.92, 0.98, 734, 10, 0, 74, 16, 20, 74, 16, 20, 0, 10 },
		{ 11.52, -1.98, 1.04, 735, -2, 0, 40, 40, 40, 40, 40, 40, 0, 6 }, -- jak to: opadają?
		{ 11.95, -2.00, 0.98, 744, 16, 0, 8, 10, 8, 8, 10, 8, 4, -14 },
		-- siada bokiem do bramki, prawą łapą do kamery: w ostatniej sekundzie gra wraca z kamerą za gracza (init.client), więc twarz i motylka na łapie widać stamtąd
		{ 12.30, -2.10, 0.61, 792, 12, 0, 22, 12, 18, 22, 12, 18, 6, -14 }, -- klap na ogon
		{ 12.90, -2.10, 0.61, 808, 14, 0, 18, 10, 20, 18, 10, 20, 8, -16 },
		{ 13.60, -2.10, 0.62, 810, 8, 0, 20, 10, 24, 20, 10, 24, 4, -4 }, -- patrzy: wraca!
		{ NL - 0.42, -2.10, 0.64, 812, 2, 4, 58, 34, 26, 18, 12, 26, 0, 4 },
		{ NL - 0.12, -2.10, 0.64, 812, -3, 6, 92, 34, 4, 16, 12, 26, 0, 2 }, -- wyciąga łapę
		{ NL + 0.10, -2.10, 0.62, 812, 0, 6, 84, 33, 6, 18, 10, 28, 0, -4 }, -- usiadł na łapie
		{ 15.70, -2.10, 0.62, 812, 1, 6, 85, 33, 6, 18, 10, 28, 0, -4 },
		{ 16.00, -4.60, 1.10, 764, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.98, -2.12, 0.29, 720 }, { 12.18, -1.60, 0.42, 764 }, { 12.34, -1.24, 0.34, 802 }, { 15.70, -1.24, 0.34, 802 }, { 16, -4.42, 0.29, 748 } })
	dodaj(PRAWA, { { 11.40, -1.30, 0.29, 724 }, { 12.04, -1.30, 0.29, 730 }, { 12.22, -1.30, 0.42, 776 }, { 12.36, -1.24, 0.34, 820 }, { 15.70, -1.24, 0.34, 820 }, { 16, -4.86, 0.29, 772 } })
end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end

---------------------------------------------------------------- machanie: łapy i peleryna razem z olbrzymem
-- pełna liczba to najmocniejsze uderzenie w dół; w siłowaniu coraz częściej (olbrzym bije w Plan.BICIA)
local B, B2 = Plan.BICIA, Plan.BICIA2
local FAZA = { { 3.20, 0.5 }, { 3.52, 1 }, { 4.18, 1.5 }, { 5.00, 2 }, { 5.32, 2.5 }, { B[1], 3 }, { B[2], 4 }, { (B[2] + B[3]) / 2, 5 }, { B[3], 6 }, { 7.46, 7 }, { 7.62, 7.4 }, { 9.42, 8 }, { 9.62, 8.5 }, { B2[1], 9 }, { 10.35, 9.5 }, { 10.80, 9.55 }, { 10.92, 10 }, { 11.18, 10.5 } }
if GOL then dodaj(FAZA, { { 11.34, 11 }, { 11.50, 11.5 }, { 11.66, 12 }, { 11.78, 12.5 }, { Plan.KOT_LADUJE - 0.01, 13 }, { 12.10, 13.5 }, { 12.40, 14 }, { 13.6, 15 }, { 14.36, 15.5 }, { 14.46, 16 }, { 14.58, 16.5 }, { 14.7, 17 } }) else dodaj(FAZA, { { 11.6, 11 }, { 16, 12 } }) end
local function wachlarz(t) return -cos(TAU * klucze(FAZA, t, 2)) end -- 1: skrzydła w górze (z tyłu), −1: na samym dole (z przodu)
-- jak mocno macha: czas, łapy, peleryna
local SILA = { { 2.94, 0, 0 }, { 3.06, 0, 1 }, { 3.4, 0, 1 }, { 3.9, 0, 0.6 }, { 4.2, 0, 0.3 }, { 5.00, 0, 0.6 }, { 5.34, 1, 1 }, { 7.42, 1, 1 }, { 7.72, 0, 0 }, { 9.42, 0, 0 }, { 9.6, 0, 1 }, { 11.0, 0, 1 }, { 11.2, 0, 1 } }
if GOL then dodaj(SILA, { { 11.85, 0, 1 }, { 12.05, 0, 0.35 }, { Plan.NOS, 0, 0.12 }, { 14.34, 0, 0.12 }, { 14.44, 0, 1 }, { 14.7, 0, 1 }, { 14.72, 0, 0 } }) else dodaj(SILA, { { 11.7, 0, 0 } }) end
-- peleryna: czas, rozłożona 0–1, zdmuchnięta do tyłu 0–1
local PELER = { { 0, 0, 0 }, { 0.30, 0, 0 }, { 0.50, 0.22, 0.1 }, { 0.80, 0.16, 0.1 }, { 1.20, 0, 0 }, { Plan.MACH, 0, 0 }, { Plan.MACH + 0.09, 0.62, 1 }, { Plan.MACH + 0.26, 0.40, 0.7 }, { 2.40, 0.06, 0.15 }, { 2.50, 0.05, 0.1 }, { 2.66, 0.75, 0.2 }, { 2.84, 1, 0.1 }, { 3.84, 1, 0 }, { 4.02, 0.5, 0 }, { 4.18, 1, 0 }, { 4.42, 1, 0 }, { 4.74, 0.3, 0.3 }, { 5.0, 1, 0.2 }, { 7.50, 1, 0 }, { 7.95, 0, 0 }, { 9.40, 0, 0 }, { 9.56, 1, 0 }, { 11.1, 1, 0 } }
if GOL then dodaj(PELER, { { 14.68, 1, 0 }, { 14.72, 0, 0 } }) else dodaj(PELER, { { 11.5, 0.7, 0 }, { 12.1, 0, 0 } }) end

---------------------------------------------------------------- twarz
-- czas, patrzy na motylka: głowa 0–1, oczy 0–1 (białka i ruchome źrenice), wielkość źrenicy
local PATRZY = { { 0, 0, 0, 1 }, { 0.14, 0.2, 0, 1 }, { 0.26, 0.9, 0.3, 0.9 }, { 0.34, 1, 1, 0.66 }, { 0.90, 1, 1, 0.56 }, { 1.30, 1, 1, 0.60 }, { 1.90, 1, 1, 0.56 }, { 1.97, 0.7, 1, 0.40 }, { 2.20, 0.7, 1, 0.46 }, { 2.32, 0.4, 0.4, 0.8 }, { 2.40, 0.2, 0, 1 }, { 2.5, 0, 0, 1 }, { 8.50, 0, 0, 1 }, { 8.62, 0.8, 1, 0.74 }, { 9.30, 1, 1, 0.66 }, { 9.36, 1, 1, 0.5 }, { 9.44, 0.4, 0.6, 0.8 }, { 9.52, 0, 0, 1 } }
if GOL then
	local N = Plan.NOS
	dodaj(PATRZY, { { N - 0.24, 0, 0, 1 }, { N - 0.12, 0.3, 1, 0.7 }, { N, 0.15, 1, 0.56 }, { N + 0.12, 0, 1, 0.52 }, { 14.66, 0, 1, 0.52 }, { 14.7, 0, 0, 1 } })
else
	dodaj(PATRZY, { { 12.95, 0, 0, 1 }, { 13.25, 0.8, 0.9, 0.8 }, { 14.6, 1, 1, 0.74 }, { 15.7, 0.8, 1, 0.78 }, { 15.9, 0, 0, 1 } })
end
-- czas, uśmiech z kłami 0–1, dmucha 0–1, policzki 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu)
local MINA = { { 0, 0, 0, 0, 0, 0 }, { 0.40, 0, 0, 0, 0, 4 }, { 1.24, 0, 0, 0, 0, 6 }, { 1.32, 0, 0, 1, 0, 9 }, { 1.90, 0, 0, 1, 0, 9 }, { 1.95, 0, 0, 0, 0, -30 }, { 2.18, 0.2, 0, 0, 0, -34 }, { 2.30, 1, 0, 0, 0, 4 }, { 3.90, 1, 0, 0, 0, -10 }, { 4.05, 0.6, 0, 0, 0, 0 }, { 4.20, 1, 0, 0, 0, 4 }, { 7.46, 1, 0, 0, 0, -8 }, { 7.62, 0, 0, 0, 0.1, -16 }, { 8.0, 0, 0, 0, 0.62, -34 }, { 8.44, 0, 0, 0, 0.62, -36 }, { 8.60, 0, 0, 0, 0, 2 }, { 8.86, 0, 0, 0, 0, 4 }, { 8.94, 0, 0, 1, 0, 4 }, { 9.07, 0, 0, 1, 0, 2 }, { 9.10, 0, 1, 0, 0, 2 }, { 9.32, 0, 1, 0, 0, 2 }, { 9.36, 0, 0, 0, 0, 6 }, { 9.46, 1, 0, 0, 0, 2 }, { 11.1, 1, 0, 0, 0, 0 } }
if GOL then
	local N = Plan.NOS
	dodaj(MINA, { { N - 0.10, 1, 0, 0, 0, 4 }, { N - 0.02, 0, 0, 0, 0, 10 }, { 14.68, 0, 0, 0, 0, 10 }, { 14.72, 0, 0, 0, 0, 0 } })
else
	dodaj(MINA, { { 11.4, 0, 0, 0, 0, -4 }, { 11.9, 0, 0, 0, 0.5, -34 }, { 13.1, 0, 0, 0, 0.5, -36 }, { 13.4, 0, 0, 0, 0, -16 }, { 14.7, 0, 0, 0, 0, -8 }, { 15.7, 0, 0, 0, 0.12, -10 }, { 16, 0, 0, 0, 0, 0 } })
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.24, 0, 0, 0 }, { 0.30, 1, 0, 0.05 }, { 0.44, 1, 16, 0 }, { 0.62, 1, 12, 0 }, { 0.90, 1, -8, 0.10 }, { 1.30, 1, -10, 0.10 }, { 1.90, 1, -12, 0.11 }, { 1.97, 1, -16, 0.17 }, { 2.20, 1, -10, 0.15 }, { 2.34, 1, 18, 0 }, { 7.46, 1, 24, -0.02 }, { 7.75, 1, -18, 0.05 }, { 8.45, 1, -22, 0.05 }, { 8.62, 1, -12, 0.12 }, { 9.30, 1, -14, 0.12 }, { 9.38, 1, -6, 0.17 }, { 9.50, 1, 22, -0.02 }, { 11.1, 1, 20, 0 } }
if GOL then dodaj(BRWI, { { Plan.NOS - 0.1, 1, 14, 0 }, { Plan.NOS + 0.04, 1, -8, 0.13 }, { 14.68, 1, -8, 0.13 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.5, 1, -10, 0.1 }, { 12, 1, -22, 0.05 }, { 15.7, 1, -18, 0.07 }, { 15.9, 0, 0, 0 } }) end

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
	s.motyl = if wzor then wzor.motyl else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.motyl then s.cs = {} end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or s.motyl and c.k:find("Tail")) then -- ogon strzelca wystawał spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.motyl then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchoma peleryna kotka z boiska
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
		if s.motyl then -- złoty motylek na pięści, jak na banerze
			local Mix, Roj = require(script.Parent.Mix), require(script.Parent.DaneRoju)
			local m = Mix.czesc(Roj, "Zloty"):Clone()
			s.zloty = { m = m, b = m.Size }
			m.Name, m.Transparency, m.Parent = "Kotek", 0, dom
			s.puch = {} -- obłoczki dmuchnięcia
			for i = 1, 4 do s.puch[i] = klocek(V3(0.1, 0.1, 0.1), hex(if i % 2 == 0 then "B8F7D6" else "FFFFFF"), Enum.Material.Neon) end
		end
	else
		s.oczy = {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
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
local PIORA = { { "1", "g", false }, { "2", "g", true }, { "3", "d", false }, { "4", "d", true } }
-- Jedno skrzydło względem stawu tułowia: d = wpis z PIORA, z = strona, kąty w stopniach (do tyłu, zgięcie, opadanie, odchylenie), sk = skala. Tak samo liczy je generator, gdy zapieka siatki.
local function ulozenie(d, z, fi, fi2, ro, ka, sk, K)
	local q = DaneS.KOTW[d[2]]
	local M = CF(V3(z * q[1], q[2], q[3]) * K) * KAT(rad(ka), 0, 0) * KAT(0, rad(-z * fi), 0) * KAT(0, 0, rad(-z * ro))
	return if d[3] then M * CF(z * DaneS.ZAWIAS[d[2]] * DaneS.KR * sk * K, 0, 0) * KAT(0, rad(-z * fi2), 0) else M
end
-- PELERYNA ZE SKRZYDEŁ. o: rozłożona 0–1; m: wachlarz −1 … 1 razy siła; mk: to samo chwilę wcześniej (końce się spóźniają); w: zdmuchnięta do tyłu 0–1; fala: czas falowania;
-- wieksza: skala; unies: o ile stopni wyżej niż na boisku (portret: skrzydła widać nad ramionami)
function P:_skrzydla(R, o, m, mk, w, fala, wieksza, unies)
	local K = self.k
	for i, l in { "P", "L" } do
		local z = if i == 1 then 1 else -1
		for q, d in PIORA do
			local gora = d[2] == "g"
			local S = DaneS.SPOCZ[d[2]]
			local f = sin(fala * 3.1 - (if gora then 0 else 0.9) + 0.5 * i)
			local fk = sin(fala * 3.1 - 1.1 - (if gora then 0 else 0.9) + 0.5 * i)
			local fi = mix(S[1] + 5 * f, if gora then 17 else 14, o) + (if gora then 27 else 23) * (m + 0.35) * o + 16 * w * (1 - 0.6 * o)
			local fi2 = mix(S[2] + 9 * fk, 6, o) + 26 * mk * o + 12 * w
			local ro = mix(S[3], if gora then -7 else -6, o) + (if gora then -7 else 4) * m * o - 24 * w * (1 - 0.6 * o) - (unies or 0) * (if gora then 1 else 1.75)
			local ka = mix(S[4], 0, o) - 30 * w * (1 - 0.6 * o) + 4 * f * (1 - o) -- ujemne: dół skrzydła do tyłu
			local sk = mix(S[5], 1.16 * (wieksza or 1), o)
			fi = max(fi, 11)
			local la, sp = sk / S[5], ulozenie(d, z, S[1], S[2], S[3], S[4], S[5], 1)
			self:_czesc(R, "Skrz" .. l .. d[1], R.UpperTorso * ulozenie(d, z, fi, fi2, ro, ka, sk, K) * (CF(sp.Position * (la * K)) * sp.Rotation):Inverse(), V3(la, la, la))
		end
	end
end
-- CZUŁKI: końce spóźniają się za głową. wych: o ile perła jest odchylona od swojego miejsca (w układzie głowy, w skali 1)
function P:_czulki(R, wych, fala, s)
	s = s or 1
	for i, l in { "P", "L" } do
		local a, b = self.cs["Czul" .. l .. "1"].os, self.cs["Czul" .. l .. "2"].os
		local d = wych + V3(0.03 * sin(fala * 2.3 + i), 0, 0.03 * sin(fala * 2.9 + 2 * i))
		local kx, kz = math.clamp(d.Z * 0.62, -0.6, 0.6), math.clamp(-d.X * 0.62, -0.6, 0.6) -- wychylenie do tyłu to obrót wokół X, w bok wokół Z
		local A = R.Head * CF(a * self.k) * KAT(kx, 0, kz)
		self:_czesc(R, "Czul" .. l .. "1", A * CF(-a * s * self.k), V3(s, s, s))
		self:_czesc(R, "Czul" .. l .. "2", A * CF((b - a) * s * self.k) * KAT(1.5 * kx, 0, 1.5 * kz) * CF(-b * s * self.k), V3(s, s, s))
	end
end
-- TWARZ. x: { oczy 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), zez 0–1, usmiech, dmucha, policzki, brwi = { widać, kąt, wyżej } }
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
				local d = (R.Head:PointToObjectSpace(x.cel) / K):Lerp(V3(0, 0.66, -1.05), x.zez or 0) - V3(0.43 * z, 0.87, -0.80) -- zez: oczy schodzą się na czubku nosa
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
	if self.motyl then return self:_portret(R, gl, t, otw) end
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
-- PORTRET STRZELCA. Zapowiedź: pięść ze złotym motylkiem i uśmiech z kłami, jak na banerze. Starcie: to samo co cały kotek w tej chwili sceny.
-- Łapy na planszy, każda: przód, bok, łokieć, wydłużenie, skręt. Kąty policzone od miejsca na ekranie (plansza stoi blisko kamery, więc to, co przed twarzą, ucieka do brzegu): obok pyszczka, przed ramką.
local LAPY = { Right = { gora = { 90, -25, 39, 0.27, -8 }, dol = { 25, -58, 84, 0.45, -22 } }, Left = { gora = { 84, 9, 51, 0.18, -2 }, dol = { 21, -34, 85, 0.03, -32 } } }
local LUZEM, PIESC = { 34, -26, 46, 0, -24 }, { plakat = { 47, -44, 42, 0.43, -8 }, dmucha = { 60, -26, 50, 0.55, 15 } }
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local mi = {}
	for i = 2, 6 do mi[i] = if starcie then klucze(MINA, te, i) else 0 end
	local m, si = wachlarz(te), if starcie then klucze(SILA, te, 2) else 0
	local dm = gladko(8.60, 8.84, te) * (1 - gladko(9.40, 9.52, te)) -- motylek na pięści, kotek na niego dmucha
	local pies = if starcie then dm else 1
	do -- prawa łapa: pięść z motylkiem albo skrzydło; lewa: skrzydło
		local opada = if starcie then gladko(7.5, 7.9, te) * (1 - gladko(9.40, 9.56, te)) else 1
		for n, q in LAPY do
			local wyzej, trzyma, a = mix(0.5, 0.5 + 0.5 * m, si), if n == "Right" then pies else 0, {}
			for i = 1, 5 do a[i] = mix(mix(mix(q.dol[i], q.gora[i], wyzej), LUZEM[i], opada), (if starcie then PIESC.dmucha else PIESC.plakat)[i], trzyma) end
			self:_reka(R, n, a[1] + (if starcie then 0 else 2.5 * sin(3.4 * w)), a[2], a[3], a[4], a[5])
		end
	end
	self:_dodatki(R, w, mix(-14, 3, otw) + mi[6])
	do -- skrzydła wystają nad ramionami po obu stronach głowy; do tyłu odchylają się mało, bo zaraz za nimi stoi tarcza z tłem
		local sm, sk = if starcie then m * klucze(SILA, te, 3) else 0.6 * sin(3.4 * w), if starcie then wachlarz(te - 0.05) * klucze(SILA, te, 3) else 0.6 * sin(3.4 * w - 0.7)
		self:_skrzydla(R, if starcie then klucze(PELER, te, 2) else gladko(0.1, 0.5, w), 0.30 * sm - 0.20, 0.35 * sk - 0.1, 0, te, 1.12, 40 + 9 * sm)
	end
	self:_czulki(R, V3(0.05 * sin(5 * w), 0, 0.10 * m * si), te, 0.80)
	local zl = R.RightHand * V3(0, -0.36 * K, -0.10 * K)
	do
		local s = K * (if starcie then 0.56 * dm else 0.68 * gladko(0.05, 0.3, w))
		local a = rad(46 + 34 * sin(w * 7))
		if starcie and te > Plan.MACH2 - 0.1 then a = rad(mix(76, 4, gladko(Plan.MACH2 - 0.04, Plan.MACH2, te))) end
		local z = self.zloty
		z.m.Transparency = if s > 0.02 then 0 else 1
		if s > 0.02 then
			z.m.Size = z.b * V3(cos(a), sin(a), 1) * s
			z.m.CFrame = CFrame.lookAlong(R.RightHand * V3(0, -0.24 * K, 0) + gl.YVector * (0.42 * K) + gl.RightVector * (0.18 * K), (gl.YVector + gl.RightVector * 0.35).Unit, gl.LookVector) -- stoi grzbietem do widza: widać cały wzór
		end
	end
	for i, p in self.puch do -- lecą z pyszczka do motylka, rosną i gasną
		local u = if starcie then udzial(9.06 + 0.045 * i, 9.22 + 0.045 * i, te) else 0
		p.Transparency = if u > 0 and u < 1 then 0.15 else 1
		if u > 0 and u < 1 then
			local b = (0.07 + 0.10 * u) * sqrt(sin(pi * u)) * K
			p.Size = V3(b, b, b)
			p.CFrame = CF((R.Head * V3(0, 0.44 * K, -0.98 * K)):Lerp(self.zloty.m.CFrame.Position, 0.15 + 0.85 * u) + gl.YVector * (0.10 * K * sin(5 * i) * u)) * gl.Rotation * KAT(0, 0, 0.5 * i)
		end
	end
	local br = if starcie then { 1, klucze(BRWI, te, 3), klucze(BRWI, te, 4) } else { 1, 20, 0 }
	local smut = mi[5]
	self:_twarz(R, { oczy = otw, zr = if starcie then mix(0.70, 0.62, dm) else 0.70, cel = if starcie and dm < 0.5 then gl * V3(-1.2 * K, -0.1 * K, -6 * K) else (if starcie then zl else gl * V3(-0.3 * K, 0, -8 * K)), usmiech = if starcie then mi[2] else gladko(0.40, 0.56, w), dmucha = mi[3], policzki = mi[4], brwi = br })
	for _, p in self.pow do
		local h = 0.56 * max(1 - otw, smut)
		p.rz.Transparency, p.sw.Transparency = 1, 1
		p.lid.Transparency = if h < 0.02 then 1 else 0
		p.lid.Size = V3(0.50, max(0.02, h), 0.04) * K
		p.lid.CFrame = gl * CF(V3(p.x, 0.41 - h / 2, -0.89) * K)
	end
	self:_poloz(R)
end

---------------------------------------------------------------- cały kotek
local function lot(t, i)
	if not GOL or t <= OD or t >= DO then return 0 end
	return if t < Plan.KOT_LADUJE then klucze(LOT, t, i) elseif t > 14.42 then klucze(ODLOT, t, i) else 0
end
function P:_tulow(t) -- miednica i tułów w chwili t
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	local spok = 1 - gladko(1.24, 1.30, t) * (1 - gladko(1.9, 2.0, t)) - (if GOL then gladko(Plan.NOS - 0.05, Plan.NOS + 0.05, t) * (1 - gladko(14.6, 14.7, t)) else 0) -- gdy motylek siedzi, kotek nawet nie oddycha
	local od = sin(t * TAU / P.DLUGOSC * 8) * spok
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + lot(t, 2)) + self.r * lot(t, 3) + V3(0, k[3] + sk + lot(t, 4) + 0.02 * od, 0), przod) * KAT(rad(-k[5] * 0.35 - lot(t, 5)), 0, rad(lot(t, 6)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od, cel, ile) -- cel: na co patrzy głowa (w układzie tułowia), ile 0–1
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)
	local szyja = tul * self:_od("UpperTorso", "Head")
	if cel and ile > 0 then
		local d = szyja:PointToObjectSpace(cel) - V3(0, 0.75 * self.k, 0)
		local a, b = math.deg(math.atan2(-d.X, -d.Z)), math.deg(math.atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z)))
		ob, po = mix(ob, math.clamp(a, -64, 64), ile), mix(po, math.clamp(b, -30, 26), ile)
	end
	return szyja * KAT(0, rad(ob), 0) * KAT(rad(po), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie wystaje zza dużej głowy, więc rozpostarta trochę rośnie.
local SIEGA = { { 0.30, 0, 0 }, { 0.46, 0.30, 0 }, { 0.60, 0.40, 0 }, { 0.76, 0, 0 }, { 2.50, 0, 0 }, { 2.66, 0.30, 0.30 }, { 3.2, 0.32, 0.32 }, { 3.7, 0.30, 0.30 }, { 3.95, 0, 0 }, { 4.18, 0.32, 0.32 }, { 4.45, 0.32, 0.32 }, { 4.75, 0.1, 0.1 }, { 5.0, 0.4, 0.4 }, { 5.3, 0.32, 0.32 }, { 7.4, 0.32, 0.32 }, { 7.8, 0, 0 }, { 9.42, 0, 0 }, { 9.58, 0.32, 0.32 }, { 10.8, 0.32, 0.32 }, { 10.92, 0.30, 0.30 }, { 11.1, 0.3, 0.3 } }
if GOL then dodaj(SIEGA, { { 11.8, 0.32, 0.32 }, { 11.95, 0.34, 0.1 }, { 12.2, 0, 0 }, { 14.7, 0, 0 } }) else dodaj(SIEGA, { { 11.6, 0, 0 }, { 14.2, 0, 0 }, { 14.58, 0.34, 0 }, { 15.7, 0.33, 0 }, { 16, 0, 0 } }) end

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
	if not (GOL and s and t > OD and t < DO) then return self:_ustaw(t) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(t, true) end)
	self.O, self.f, self.r = O, f, r
end
-- perły czułków: gdzie były w głowie sprzed chwili (sprężyna policzona z ruchu głowy, bez pamięci)
local JADRO = { { 0, 0.10 }, { 0.04, 0.30 }, { 0.08, 0.38 }, { 0.12, 0.30 }, { 0.16, 0.10 }, { 0.20, -0.08 }, { 0.24, -0.10 } }
local PERLA = V3(0, 2.15, -0.62)
function P:_wychylenie(t, H)
	local suma = Vector3.zero
	for _, j in JADRO do
		local q = max(0, t - j[1])
		if GOL and t > OD and t < DO then q = max(OD + 0.01, q) elseif GOL and t >= DO then q = max(DO + 0.03, q) end
		local _, tul, od = self:_tulow(q)
		suma += (self:_glowa(q, tul, od) * (PERLA * self.k)) * j[2]
	end
	local d = H:PointToObjectSpace(suma) / self.k - PERLA
	if GOL and t > OD and t < DO then d *= gladko(OD, OD + 0.25, t) end
	return if d.Magnitude > 0.9 then d.Unit * 0.9 else d
end
function P:_ustaw(t, naScenie)
	local K, k, R = self.k, {}, {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local mied, tul, od, sk, kk = self:_tulow(t)
	R.LowerTorso, R.UpperTorso = mied, tul
	-- łapy
	local m, si = wachlarz(t), klucze(SILA, t, 2)
	local bije = 46 * m * si
	self:_reka(R, "Right", k[7] - 10 * m * si, k[8] + bije, k[9], klucze(SIEGA, t, 2), 55 * gladko(0, -14, k[8]))
	self:_reka(R, "Left", k[10] - 10 * m * si, k[11] + bije, k[12], klucze(SIEGA, t, 3), 55 * gladko(0, -14, k[11]))
	-- głowa i oczy idą za złotym motylkiem
	local wg, wo = klucze(PATRZY, t, 2), klucze(PATRZY, t, 3)
	local H0 = self:_glowa(t, tul, od)
	local cel
	if wg > 0.01 or wo > 0.01 then
		local nos = H0 * CF(0, 0.60 * K, -0.90 * K)
		local o = if naScenie then { nos = nos } elseif t > 12 then { lapa = L.P(R.RightHand * V3(0, -0.34 * K, -0.10 * K)) } else nil
		local p, _, _, _, _, boisko = Plan.zloty(t, o)
		cel = if boisko and not naScenie then L.doSceny(p) else p
		if naScenie and t >= Plan.NOS then cel = nos.Position end
	end
	R.Head = if cel then self:_glowa(t, tul, od, cel, wg) else H0
	local siedzi = if GOL then 0 else gladko(12.05, 12.32, t) * (1 - gladko(15.7, 15.9, t))
	self:_dodatki(R, t, klucze(MINA, t, 6), 20 * gladko(2.6, 3.0, t) * (1 - gladko(3.5, 4.2, t)), -12 - 20 * siedzi) -- ogon nad trawą
	if self.motyl then
		local sm = klucze(SILA, t, 3)
		self:_skrzydla(R, klucze(PELER, t, 2), m * sm, wachlarz(t - 0.05) * sm, klucze(PELER, t, 3), t * (if t > 5.2 and t < 10.4 then 0.6 else 1), if GOL and t > OD and t < DO then 1.12 else 1)
		self:_czulki(R, self:_wychylenie(t, H0), t)
		self:_twarz(R, { oczy = wo, zr = klucze(PATRZY, t, 4), cel = cel, zez = 0.8 * gladko(0.72, 0.94, t) * (1 - gladko(1.02, 1.24, t)) + 0.22 * gladko(1.10, 1.28, t) * (1 - gladko(1.90, 1.95, t)), usmiech = klucze(MINA, t, 2), dmucha = klucze(MINA, t, 3), policzki = klucze(MINA, t, 4), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	do
		local z = klucze(MINA, t, 5)
		for _, o in self.oczy do
			local h = 0.56 * z
			o.lid.Transparency, o.a.Transparency, o.b.Transparency = if z < 0.03 then 1 else 0, 1, 1
			o.lid.Size = V3(0.50, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.885) * K))
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; w locie wisi pod miednicą
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	local wisi = if GOL and t > OD and t < DO then 1 - gladko(Plan.KOT_LADUJE - 0.10, Plan.KOT_LADUJE, t) * (1 - gladko(14.43, 14.50, t)) else 0
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local as = rad(klucze(tor, t, 4))
		local kier = self.f * cos(as) + self.r * sin(as)
		local st = self.O + self.f * klucze(tor, t, 2) + V3(0, wys + sk * 0.92, 0) + kier:Cross(Y) * (mix(0.3, 0.36, siedzi) * K * z)
		if siedzi > 0 then st = st:Lerp(mied.Position * V3(1, 0, 1) + kier * 0.86 + V3(0, wys, 0) + kier:Cross(Y) * (0.36 * K * z), siedzi) end -- siedzi: stopy przed brzuchem, w którą stronę by nie patrzył
		if wisi > 0 then st = st:Lerp(mied * V3(0.3 * K * z, -0.80 - 0.10 * i, 0.55), wisi) end
		local kol
		st, kol = self:_noga(R, n, st)
		local lotna = max(wisi, if i == 1 then gladko(2.98, 3.12, t) * (1 - gladko(3.60, 3.84, t)) else 0)
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lotna), 62, siedzi)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
	self.pysk = R.Head * CF(0, 0.44 * K, -0.95 * K) -- stąd dmucha
end
return P
