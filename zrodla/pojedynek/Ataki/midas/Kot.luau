--!native
-- Strzelec Midas Paw: rudy kot gracza przebrany za króla (DaneKota i DaneStroju: modele/skille/midas_kot.py): korona, płaszcz z gronostajem i złota rękawica, która pojawia się dopiero w skillu.
-- Unosi łapę, zbiera na niej złoto, pokazuje opuszki do kamery, w wyskoku przybija piłkę, odskakuje i kopie. Potem steruje ogromną łapą: co robi rękawica, to robi pieczęć na niebie i w siłowaniu.
-- Po golu staje przed kamerą, zaciska łapę i wszystko za nim rozpada się na monety, a jedna spada mu na dłoń. Po obronie rękawica rozsypuje się na łapie, a korona zjeżdża na oczy.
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
P.SCENA = nil -- { miejsce, przód, prawo } na boisku: tam kotek ląduje po golu i tam rzuca go podmuch po obronie; podaje Strzal.ujecie
P.STRONA = 1 -- z której strony lotu stoi kamera na początku (1 z lewej, −1 z prawej); podaje Strzal.miejsce, kotek odwraca się do niej
local OD, DO = 11.20, 14.70 -- od kiedy do kiedy stoi w P.SCENA (przed golem i obroną stał za kamerą, więc przeskoku nie widać)
local RE, SK, DOT, ODS, LA, PS, MO = Plan.REKAWICA, Plan.SKOK, Plan.DOTYK, Plan.ODSKOK, Plan.KOT_LADUJE, Plan.PSTRYK, Plan.MONETA

---------------------------------------------------------------- pozy
-- Ręka: przód 0 wisi, 90 przed siebie, 180 w górę; razem z łokciem ok. 170–190 znaczy, że opuszki rękawicy patrzą tam, gdzie kotek.
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału (do 3,10 z tabeli OBROT), pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.12, -4.60, 0.96, 0, 14, -10, -34, 22, 34, 18, 22, 34, 0, -4 }, -- przysiad, łapa do tyłu
	{ 0.28, -4.60, 1.14, 0, -8, 12, 132, 26, 40, -12, 34, 40, 0, 12 }, -- … i w górę
	{ 0.48, -4.60, 1.15, 0, -12, 14, 170, 20, 14, -20, 40, 52, 0, 18 }, -- zbiera złoto nad głową
	{ RE - 0.04, -4.60, 1.13, 0, -10, 12, 172, 18, 12, -26, 46, 78, 0, 16 },
	{ RE + 0.10, -4.60, 0.98, 0, 9, -4, 118, 34, 54, -30, 50, 90, 0, 2 }, -- rękawica gotowa: opuszki do kamery, druga łapa na biodrze
	{ RE + 0.24, -4.60, 1.06, 0, 1, 2, 126, 34, 48, -30, 50, 90, 0, 6 },
	{ SK - 0.13, -4.60, 1.06, 0, 2, 2, 126, 35, 50, -30, 50, 90, 0, 6 },
	{ SK, -4.66, 0.80, 0, 24, -14, 150, 30, 70, 30, 40, 30, 0, 4 }, -- przysiad
	{ SK + 0.14, -3.90, 1.18, 0, -10, 8, 176, 16, 6, -34, 62, 20, 0, 12 }, -- wyskok z łapą w górze
	{ SK + 0.28, -3.00, 1.16, 0, -4, 10, 176, 6, 4, -44, 74, 14, 0, 6 },
	{ DOT, -2.62, 0.82, 0, 25, 10, 74, -12, 6, -48, 66, 12, 0, 2 }, -- ŁAPA NA PIŁCE
	{ DOT + 0.12, -2.60, 0.77, 0, 27, 10, 72, -12, 10, -44, 60, 16, 0, 6 },
	{ ODS - 0.04, -2.62, 0.84, 0, 22, 8, 72, -10, 14, -30, 52, 24, 0, 10 },
	{ ODS + 0.07, -2.74, 1.14, 0, -14, 0, 66, 30, 30, 40, 60, 24, 0, 10 }, -- odskok
	{ ODS + 0.21, -3.44, 0.84, 0, 21, -14, -36, 54, 16, 26, 50, 30, 0, 6 }, -- ląduje w przysiadzie, od razu z zamachem barków
	{ 2.88, -3.08, 1.08, 0, 12, 8, 30, 50, 40, -40, 40, 30, 0, 6 }, -- rozbieg
	{ 2.99, -2.68, 1.08, 0, -4, -10, -46, 60, 8, 40, 60, 14, 0, 6 },
	{ 3.10, -2.36, 1.24, -10, -18, 8, -64, 56, 8, 66, 36, 12, 0, 6 }, -- kopnięcie: do kamery bokiem, lewa łapa w przód, prawa w tył
	{ 3.25, -2.18, 1.42, -8, -26, 10, -58, 74, 8, 72, 50, 10, 0, 8 },
	{ 3.46, -2.06, 1.12, 0, -8, 4, 40, 60, 20, 20, 60, 20, 0, 10 },
	{ 3.66, -2.02, 1.08, 4, -6, 0, 150, 26, 24, -26, 44, 60, 0, 16 }, -- rękawica w górę: na niebie odciska się łapa
	{ Plan.LAPA, -2.02, 1.15, 4, -13, 0, 172, 16, 8, -34, 50, 70, 0, 20 },
	{ Plan.COFA, -2.02, 1.12, 4, -13, -4, 170, 18, 12, -34, 50, 70, 0, 18 },
	{ Plan.SPADA, -2.12, 1.02, 6, -18, -20, 196, 34, 26, 40, 40, 40, 0, 14 }, -- zamach razem z nią
	{ 4.74, -2.02, 1.04, 6, 2, -4, 150, 18, 10, 10, 50, 30, 0, 10 },
	{ 5.00, -1.88, 0.94, 6, 22, 14, 86, -2, 36, -40, 46, 24, 0, 8 }, -- uderzenie pieczęci
	{ 5.30, -1.96, 1.00, 6, 14, 10, 84, 2, 64, -30, 46, 40, 0, 6 }, -- pcha (`pcha` dokłada ruch)
	{ 10.20, -1.96, 1.00, 6, 15, 10, 84, 2, 64, -30, 46, 40, 0, 6 },
	{ Plan.NAPINA, -2.02, 1.06, 6, 2, -6, 96, 16, 84, 0, 44, 40, 0, 8 }, -- wielki zamach
	{ 10.76, -2.14, 1.08, 6, -16, -24, 150, 44, 74, 50, 30, 30, 0, 12 },
	{ Plan.PRZEBIJA, -1.84, 0.92, 6, 26, 20, 88, -8, 6, -56, 50, 10, 0, 8 }, -- ostatnie pchnięcie
	{ 11.06, -1.84, 0.92, 6, 25, 20, 88, -8, 8, -54, 50, 12, 0, 8 },
}
-- obrót do 3,10: twarzą do kamery, gdy pokazuje rękawicę, potem do bramki
local OBROT = {}
for _, z in { 1, -1 } do
	OBROT[z] = {
		{ 0.00, 44 }, { 0.12, 44 }, { 0.40, z * -46 }, { RE, z * -58 }, { SK - 0.12, z * -58 }, { SK + 0.02, z * -40 }, { SK + 0.20, z * -10 }, { DOT, 0 }, { ODS, 0 }, { ODS + 0.12, -8 }, { ODS + 0.24, -14 }, { 2.99, -20 }, { 3.10, -10 },
	}
end
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.10, -4.42, 0.29, 28 }, { 0.20, -4.52, 0.50, -12 }, { 0.30, -4.60, 0.29, -46 }, { SK, -4.60, 0.29, -46 }, { SK + 0.10, -4.20, 0.62, -28 }, { SK + 0.24, -3.10, 0.90, -8 }, { DOT - 0.02, -2.84, 0.29, -8 },
	{ ODS - 0.01, -2.84, 0.29, -8 }, { ODS + 0.09, -3.00, 0.56, -4 }, { ODS + 0.19, -3.30, 0.29, -8 }, { 2.80, -3.30, 0.29, -8 }, { 2.88, -2.96, 0.48, -4 }, { 2.96, -2.62, 0.30, -4 }, { 3.08, -2.54, 0.32, 0 }, { 3.26, -2.40, 0.56, 0 },
	{ 3.60, -2.24, 0.44, 0 }, { 3.84, -2.12, 0.29, 0 }, { 11.06, -2.12, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.18, -4.86, 0.29, 52 }, { 0.29, -4.72, 0.50, 0 }, { 0.40, -4.60, 0.29, -64 }, { SK - 0.02, -4.60, 0.29, -64 }, { SK + 0.08, -4.30, 0.60, -36 }, { SK + 0.22, -3.20, 1.00, -10 }, { DOT - 0.01, -2.30, 0.29, 6 },
	{ ODS - 0.03, -2.30, 0.29, 6 }, { ODS + 0.07, -2.80, 0.60, 6 }, { ODS + 0.19, -3.72, 0.29, 10 }, { 2.79, -3.72, 0.29, 10 }, { 2.87, -3.46, 0.66, 0 }, { 2.95, -3.02, 0.82, 0 },
	{ 3.01, -2.62, 0.84, 0 }, { 3.10, -1.66, 1.02, 0 }, { 3.20, -1.36, 1.60, 0 }, { 3.30, -1.28, 1.95, 0 }, { 3.46, -1.34, 1.42, 0 }, { 3.70, -1.60, 0.80, 2 }, { 3.90, -1.72, 0.29, 6 },
	{ 4.80, -1.72, 0.29, 6 }, { 4.90, -1.50, 0.44, 4 }, { 5.00, -1.30, 0.29, 4 }, { 10.80, -1.30, 0.29, 4 }, { 10.86, -1.24, 0.42, 4 }, { 10.93, -1.10, 0.29, 4 }, { 11.06, -1.10, 0.29, 4 },
}
-- podskoki: początek, koniec, wysokość
local SKOKI = { { SK + 0.04, DOT - 0.01, 1.25 }, { ODS + 0.01, ODS + 0.20, 0.5 }, { 3.06, 3.84, 1.05 } }
-- przylot w P.SCENA, twarzą do kamery: czas, przód, w prawo kotka (na ekranie w lewo), wysokość, pochylenie całego ciała, przechył
local SP = Plan.SPADL
local LOT = if GOL then { { 11.20, -0.6, 8.6, 1.4, 6, 22 }, { 11.44, -0.4, 5.6, 2.7, 0, 16 }, { 11.66, -0.2, 2.4, 1.9, -4, 6 }, { LA, 0, 0, 0, 0, 0 } }
	else { { 11.20, 0.4, 8.6, 3.6, -30, 40 }, { 11.36, 0.3, 4.6, 3.4, -24, 26 }, { 11.48, 0.2, 2.0, 1.9, -12, 10 }, { SP, 0, 0, 0, 0, 0 } }
local LAD = if GOL then LA else SP -- chwila lądowania
-- na koniec odskakuje w lewo, za krawędź ekranu, zanim kadr wróci na boisko
local ODLOT = { { 14.42, 0, 0, 0, 0, 0 }, { 14.50, 0.1, 0.6, 0.7, 10, 6 }, { 14.70, 0.8, 9.5, 2.4, 20, 24 } }
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if GOL then
	table.insert(SKOKI, { PS + 0.05, PS + 0.31, 0.42 }) -- fala z tyłu podrzuca kotka
	dodaj(CIALO, {
		{ 11.19, -1.90, 0.80, 6, 20, 0, -30, 40, 20, -30, 40, 20, 0, 10 },
		{ 11.21, 0, 1.10, 0, -4, 0, 158, 24, 10, -20, 70, 10, 0, 8 }, { 11.62, 0, 1.10, 0, -6, 0, 158, 24, 10, -20, 74, 10, 0, 8 }, -- wpada z lewej z rękawicą w górze
		{ LA - 0.05, 0, 1.10, 0, -6, 0, 150, 20, 10, -10, 84, 10, 0, 6 },
		{ LA + 0.05, 0, 0.72, 0, 20, -6, 80, 30, 30, -46, 50, 10, 0, 4 }, -- ląduje w przysiadzie
		{ LA + 0.13, 0, 0.74, 0, 18, -6, 90, 34, 40, -46, 50, 10, 0, 6 },
		{ LA + 0.30, 0, 1.14, 0, -8, 0, 96, 40, 70, -26, 48, 80, 0, 6 }, -- prostuje się, rękawica obok głowy
		{ PS - 0.10, 0, 1.15, 0, -10, 4, 128, 46, 56, -28, 50, 88, 0, 8 },
		{ PS, 0, 1.02, 0, 8, -4, 92, 34, 84, -28, 50, 88, 0, 0 }, -- ZACISKA ŁAPĘ
		{ PS + 0.10, 0, 1.00, 0, 14, -4, 88, 34, 86, -20, 60, 60, 0, 4 }, -- podmuch monet w plecy
		{ PS + 0.32, 0, 1.08, 0, -4, 0, 60, 46, 60, -28, 50, 88, 0, 8 },
		{ MO - 0.22, 0, 1.12, 0, -8, 0, 62, 34, 78, -28, 50, 88, 0, 12 }, -- wystawia dłoń
		{ MO, 0, 1.06, 0, -2, 0, 50, 34, 76, -28, 50, 88, 0, 2 }, -- moneta wpada w łapę
		{ MO + 0.14, 0, 1.12, 0, -6, 0, 66, 34, 82, -28, 50, 88, 0, 4 },
		{ 13.62, 0, 1.12, 0, -7, 2, 66, 34, 82, -28, 50, 88, 0, 6 },
		{ 14.30, 0, 1.13, 0, -9, 0, 70, 34, 84, -28, 50, 88, 0, 6 }, { 14.44, 0, 0.90, 0, 14, 0, 60, 30, 60, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 168, 14, 6, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.12, 0.29, 0 }, { 11.21, 0, 0.29, -14 }, { LA, 0.10, 0.29, -18 }, { 14.68, 0.10, 0.29, -18 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.19, -1.30, 0.29, 4 }, { 11.21, 0, 0.29, 14 }, { LA, -0.10, 0.29, 18 }, { 14.68, -0.10, 0.29, 18 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
else
	local G, K, W = Plan.GOLA_LAPA, Plan.KORONA, Plan.POPRAWIA
	dodaj(CIALO, {
		{ 11.19, -1.92, 0.98, 6, 8, 0, 76, 10, 30, 30, 40, 40, 0, 10 },
		{ 11.21, 0, 1.10, 0, -14, 0, 120, 60, 10, 130, 60, 10, 0, 10 }, { 11.46, 0, 1.10, 0, -10, 0, 96, 66, 14, 104, 66, 14, 0, 8 }, -- podmuch go niesie, łapy w górze
		{ SP + 0.03, 0, 0.66, 0, 18, 0, 40, 60, 20, 40, 60, 20, 0, 0 }, -- ląduje na ugiętych łapach
		{ SP + 0.14, 0, 1.08, 0, -4, 0, 62, 28, 68, 30, 30, 40, -10, -2 },
		{ G - 0.06, 0, 1.06, 0, 2, 8, 66, 24, 84, 10, 30, 40, -20, -6 }, -- patrzy na rękawicę: czemu trzeszczy?
		{ G + 0.06, 0, 1.12, 0, -8, 4, 82, 14, 74, 40, 50, 60, -10, 4 }, -- rozsypała się
		{ K - 0.03, 0, 1.06, 0, 0, 4, 74, 8, 84, 20, 36, 50, -8, -2 },
		{ K + 0.07, 0, 0.74, 0, 14, 0, 40, 40, 30, 40, 40, 30, 0, -12 }, -- bęc: przysiada pod ciosem
		{ K + 0.22, 0, 0.98, 0, 8, 0, 12, 18, 14, 12, 18, 14, 0, -8 }, -- korona na oczach
		{ K + 0.60, 0, 0.95, 0, 11, 0, 10, 13, 12, 10, 13, 12, 5, -12 },
		{ W - 0.36, 0, 0.95, 0, 11, 0, 12, 13, 12, 12, 13, 12, -5, -12 },
		{ W - 0.06, 0, 0.98, 0, 6, -8, 12, 20, 16, 132, 4, 74, -4, -8 }, -- lewą łapą podpycha koronę
		{ W + 0.10, 0, 1.08, 0, -4, -6, 14, 22, 20, 154, 6, 60, -4, 10 },
		{ W + 0.44, 0, 1.06, 0, 0, 0, 40, 36, 70, 30, 30, 40, 0, 2 },
		{ 14.30, 0, 1.04, 0, 4, 6, 76, 0, 84, 14, 24, 40, 0, -8 }, { 14.44, 0, 0.90, 0, 14, 0, 40, 30, 40, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 40, 30, 40, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.12, 0.29, 0 }, { 11.21, 0, 0.29, -16 }, { SP, 0.12, 0.29, -20 }, { 14.68, 0.12, 0.29, -20 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.19, -1.10, 0.29, 4 }, { 11.21, 0, 0.29, 16 }, { SP, -0.08, 0.29, 20 }, { 14.68, -0.08, 0.29, 20 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- Pchnięcie w siłowaniu 0–1 (ostatnie najmocniejsze): kotek i ogromna łapa napierają razem.
function P.pcha(t)
	local w = 0
	for i, s in Plan.BICIA do w = max(w, (0.82 + 0.06 * i) * gladko(s - 0.10, s + 0.05, t) * (1 - gladko(s + 0.14, s + 0.62, t))) end
	return w
end

---------------------------------------------------------------- strój: korona, płaszcz, rękawica
-- korona: czas, wyżej, przód, stopnie: na oczy, na bok, wielkość (zsunięta na oczy musi objąć całą głowę, dlatego w chwili uderzenia rośnie)
local KOR = { { 0, 0, 0, 0, 0, 1 }, { 11.1, 0, 0, 0, 0, 1 } }
if not GOL then
	local K, W = Plan.KORONA, Plan.POPRAWIA
	dodaj(KOR, { { K - 0.01, 0, 0, 0, 0, 1 }, { K + 0.04, -0.62, 0.02, 4, 3, 1.75 }, { K + 0.08, -1.00, 0, 5, 9, 2.16 }, { K + 0.16, -0.86, 0, 5, 3, 2.12 }, { K + 0.26, -0.93, 0, 5, 7, 2.12 }, { W - 0.03, -0.93, 0, 5, 7, 2.12 }, { W + 0.08, 0.10, 0.05, -6, -4, 1.15 }, { W + 0.13, 0.16, 0.05, -8, -4, 1 }, { W + 0.27, 0, 0, 0, 5, 1 }, { 14.68, 0, 0, 0, 5, 1 }, { 14.72, 0, 0, 0, 0, 1 } })
end
-- podskoki korony na głowie: od, jak długo, jak wysoko
local HOP = { { 0.30, 0.22, 0.10 }, { RE, 0.24, 0.12 }, { SK + 0.10, 0.32, 0.26 }, { DOT + 0.02, 0.20, 0.20 }, { ODS + 0.08, 0.22, 0.12 }, { 3.28, 0.36, 0.24 }, { 5.02, 0.24, 0.16 }, { 10.94, 0.24, 0.16 } }
for _, s in Plan.BICIA do table.insert(HOP, { s + 0.04, 0.30, 0.10 }) end
if GOL then dodaj(HOP, { { 11.30, 0.40, 0.22 }, { LA + 0.02, 0.22, 0.24 }, { PS + 0.08, 0.34, 0.46 } }) else dodaj(HOP, { { 11.24, 0.34, 0.34 }, { SP + 0.02, 0.20, 0.14 } }) end
-- rękawica: czas, wielkość (1 to ta z modelu; trochę większa, bo opuszki mają być widoczne na telefonie)
local REKA = { { 0, 0 }, { RE - 0.05, 0 }, { RE + 0.03, 1.62 }, { RE + 0.12, 1.16 }, { RE + 0.22, 1.28 }, { DOT - 0.05, 1.28 }, { DOT + 0.02, 1.5 }, { DOT + 0.2, 1.28 }, { 11.1, 1.28 } }
if GOL then dodaj(REKA, { { LA, 1.34 }, { PS - 0.06, 1.34 }, { PS + 0.01, 1.70 }, { PS + 0.16, 1.34 }, { 14.68, 1.34 }, { 14.72, 0 } }) else dodaj(REKA, { { Plan.GOLA_LAPA - 0.06, 1.28 }, { Plan.GOLA_LAPA, 1.44 }, { Plan.GOLA_LAPA + 0.05, 0 } }) end

-- (gol) zaciśnięta łapa: 0–1, palce chowają się w dłoń
local PIESC = { { PS - 0.07, 0 }, { PS, 1 }, { PS + 0.24, 1 }, { MO - 0.30, 0 } }

---------------------------------------------------------------- twarz
-- czas, uśmiech z kłami 0–1, zdziwione „o” 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu), monety w oczach 0–1, wytrzeszcz 0–1 (białka i źrenice)
local MINA = {
	{ 0, 0, 0, 0, 0, 0, 0 }, { 0.30, 0, 0, 0, 4, 0, 0 }, { 0.46, 0, 0, 0.3, 6, 0, 0 }, { RE - 0.06, 0, 0, 0.5, 8, 0, 0 }, { RE + 0.04, 1, 0, 0, 10, 0, 1 }, { RE + 0.12, 1, 0, 0, 6, 1, 1 }, { SK - 0.08, 1, 0, 0, 4, 1, 1 }, { SK + 0.04, 1, 0, 0, -6, 0, 0.6 }, { SK + 0.18, 1, 0, 0, -14, 0, 0 },
	{ DOT - 0.04, 1, 0, 0.2, -20, 0, 0 }, { DOT + 0.05, 1, 0, 0, -4, 0, 0.8 }, { DOT + 0.12, 1, 0, 0, 2, 1, 1 }, { ODS + 0.14, 1, 0, 0, 2, 1, 1 }, { ODS + 0.26, 1, 0, 0, -8, 0, 0 }, { 3.86, 1, 0, 0, -8, 0, 0 },
	{ 5.02, 1, 0, 0, -6, 0, 0 }, { 5.3, 1, 0, 0, -4, 0, 0 }, { 11.0, 1, 0, 0, -4, 0, 0 },
}
if GOL then
	dodaj(MINA, { { PS - 0.16, 1, 0, 0, 2, 0, 0 }, { PS - 0.02, 1, 0, 0.9, 2, 0, 0 }, { PS + 0.10, 1, 0, 0.9, -12, 0, 0 }, { PS + 0.26, 1, 0, 0, 6, 0, 1 }, { PS + 0.34, 1, 0, 0, 8, 1, 1 }, { 14.40, 1, 0, 0, 6, 1, 1 }, { 14.68, 1, 0, 0, 6, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
else
	local G, K, W = Plan.GOLA_LAPA, Plan.KORONA, Plan.POPRAWIA
	dodaj(MINA, { { 11.16, 0.2, 0, 0, -10, 0, 0.6 }, { 11.24, 0, 1, 0, -20, 0, 1 }, { SP, 0, 1, 0, -20, 0, 1 }, { SP + 0.12, 0, 0, 0, -8, 0, 1 }, { G - 0.02, 0, 0, 0, -6, 0, 1 }, { G + 0.05, 0, 1, 0, -16, 0, 1 }, { K, 0, 1, 0, -18, 0, 1 }, { K + 0.05, 0, 0, 1, -34, 0, 1 }, { K + 0.16, 0, 0, 0, -34, 0, 1 }, { W, 0, 0, 0, -34, 0, 1 }, { W + 0.12, 0, 0, 0.4, -20, 0, 0 }, { 14.68, 0, 0, 0.3, -22, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.24, 0, 0, 0 }, { 0.32, 1, 10, 0 }, { RE, 1, 16, 0 }, { RE + 0.08, 1, 18, 0.06 }, { SK, 1, 20, 0 }, { DOT + 0.08, 1, 8, 0.10 }, { ODS + 0.18, 1, 18, 0 }, { 11.0, 1, 22, 0 } }
if GOL then dodaj(BRWI, { { PS - 0.1, 1, 16, 0 }, { PS + 0.24, 1, 10, 0.08 }, { 14.66, 1, 10, 0.08 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.2, 1, -10, 0.14 }, { 11.9, 1, -16, 0.16 }, { 13.6, 1, -20, 0.06 }, { 14.68, 1, -18, 0.06 }, { 14.72, 0, 0, 0 } }) end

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
P.siatka = siatka -- Strzal.luau robi z tego złotą skórę bramkarza
-- cz: { m, k = kość, b = rozmiar w skali 1 }; ruchome części stroju mają też n (nazwa z DaneStroju) i stoją na liście przed ciałem: Klocki.pozy bierze z każdej kości ostatni wpis, a to ma być prawdziwy tułów i głowa
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	s.krol = if wzor then wzor.krol else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.krol then s.cs = {} end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or s.krol and c.k:find("Tail")) then -- ogon strzelca wystawałby spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.krol then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchoma korona i płaszcz kotka z boiska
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
		if s.krol then -- złote kostki krążą wokół rękawicy
			s.iskry = {}
			for i = 1, 6 do s.iskry[i] = klocek(V3(0.1, 0.1, 0.1), L.E(hex(({ "FFF8CE", "FFC22E", "F0951A" })[i % 3 + 1])), Enum.Material.Neon) end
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
function P:_poloz(R)
	for _, c in self.cz do
		c.m.CFrame = L.W(R[c.n or c.k] or R.Head)
		if c.k == "RightUpperArm" or c.k == "RightLowerArm" or c.dl then -- wyciągnięta ręka: rękaw rozciąga się razem z nią
			local dl = R.dl and R.dl[c.k] or 1
			if (c.dl or 1) ~= dl then
				c.dl = dl
				c.m.Size = c.b * V3(1, dl, 1) * self.k
			end
		end
	end
end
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

-- Prawa ręka sięga celu (CFrame dłoni: −Y ku palcom, +Z opuszki) i w razie potrzeby się wydłuża; w: 0 ręka z kluczy, 1 dokładnie w celu.
local RAMIE, PRZEDR = 0.28, 0.36
function P:_siegnij(R, cel, w)
	if w < 0.004 then return end
	local S, H = R.RightUpperArm.Position, R.RightHand:Lerp(cel, w)
	local d = H.Position - S
	local dl, e = max(0.05, d.Magnitude), d.Unit
	local r = max(1, 1.002 * dl / ((RAMIE + PRZEDR) * self.k))
	local a, b = RAMIE * self.k * r, PRZEDR * self.k * r
	local x0 = math.clamp((a * a - b * b + dl * dl) / (2 * dl), -a, a)
	local pole = R.UpperTorso.XVector * 0.7 - R.UpperTorso.YVector -- łokieć w dół i na zewnątrz
	pole = (pole - e * pole:Dot(e)).Unit
	local E = S + e * x0 + pole * sqrt(max(0, a * a - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		local x = R.UpperTorso.XVector
		x = x - y * x:Dot(y)
		if x.Magnitude < 0.2 then x = R.UpperTorso.ZVector - y * R.UpperTorso.ZVector:Dot(y) end
		return CFrame.fromMatrix(p, x.Unit, y)
	end
	R.RightUpperArm, R.RightLowerArm, R.RightHand = R.RightUpperArm:Lerp(kosc(S, E), w), R.RightLowerArm:Lerp(kosc(E, H.Position), w), H
	r = mix(1, r, w)
	R.dl = { RightUpperArm = r, RightLowerArm = r }
end
-- dłoń w punkcie p, opuszkami w stronę `ku`, palcami w stronę `pal`; prz: przechył w płaszczyźnie dłoni (stopnie)
local function dlonDo(p, ku, pal, prz)
	local z = ku.Unit
	local y = -(pal - z * pal:Dot(z)).Unit
	return CFrame.fromMatrix(p, y:Cross(z), y, z) * KAT(0, 0, rad(prz or 0))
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
local JEDEN = Vector3.one
-- PŁASZCZ: trzy człony na zawiasach. uni, bok: tablica kątów każdego członu (stopnie; dodatnie: dół do tyłu, w prawo kotka)
function P:_plaszcz(R, uni, bok)
	local K = self.k
	local A = R.UpperTorso * CF(self.cs.Plaszcz1.os * K)
	for i = 1, 3 do
		A *= KAT(rad(-uni[i]), 0, rad(bok[i]))
		local n = "Plaszcz" .. i
		self:_czesc(R, n, A * CF(-self.cs[n].os * K), JEDEN)
		A *= CF(0, -DaneS.DL[i] * K, 0)
	end
end
-- KORONA. q: { wyżej, przód, stopnie na oczy, na bok }, s: skala
function P:_korona(R, q, s)
	local os = self.cs.Korona.os
	s = s or 1
	self:_czesc(R, "Korona", R.Head * CF((os + V3(0, q[1], -q[2])) * self.k) * KAT(rad(-q[3]), 0, rad(q[4])) * CF(-os * s * self.k), JEDEN * s)
end
function P:_rekawica(R, s, piesc)
	local z = piesc or 0
	self:_czesc(R, "Rekawica", if s > 0.05 then R.RightHand else nil, V3(1 + 0.10 * z, 1 - 0.34 * z, 1 + 0.24 * z) * s)
end
-- TWARZ. x: { wytrzeszcz 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), monety 0–1, usmiech, zdziwiony, brwi = { widać, kąt, wyżej } }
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
				local d = (R.Head:PointToObjectSpace(x.cel) / K - V3(0.43 * z, 0.87, -0.80)).Unit
				local luz = max(0, s * 1.02 - zr)
				g = V3(d.X * 0.200 * luz, d.Y * 0.235 * luz, 0)
			end
			self:_naTwarzy(R, "Zren" .. l, V3(zr, zr, 1), os + g)
		else
			self:_naTwarzy(R, "Bialko" .. l)
			self:_naTwarzy(R, "Zren" .. l)
		end
		local m = x.monety
		self:_naTwarzy(R, "Moneta" .. l, if m > 0.05 then V3(max(0.12, m), 0.94 + 0.14 * m, 1) else nil, V3(0.43 * z, 0.87, -0.875)) -- moneta wkręca się w oko: szerokość rośnie od zera
		local b = x.brwi
		if b[1] > 0.02 then self:_naTwarzy(R, "Brew" .. l, V3(1, mix(0.3, 1, b[1]), 1), V3(0.43 * z, 1.15 + b[3], -0.89), z * b[2]) else self:_naTwarzy(R, "Brew" .. l) end
	end
	local u = x.usmiech
	self:_naTwarzy(R, "Pysk", if u > 0.04 then V3(mix(0.55, 1, u), max(0.12, u), 1) else nil)
	self:_naTwarzy(R, "Dmuch", if u <= 0.04 and x.zdziwiony > 0.05 then V3(1.15, 1.25, mix(0.8, 1.05, x.zdziwiony)) else nil)
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	if self.krol then return self:_portret(R, gl, t, otw) end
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
-- PORTRET STRZELCA. Zapowiedź: jak na banerze, rękawica opuszkami do widza, uśmiech z kłami, a w oczach monety. Starcie: napiera rękawicą w tych samych chwilach co ogromna łapa.
-- Łapy na planszy, każda: przód, bok, łokieć, wydłużenie, skręt.
local PLAKAT, NAPOR = { 104, -16, 62, 0.34, -6 }, { 88, -26, 66, 0.42, -4 }
local LEWA_P = { 21, -34, 85, 0.03, -32 }
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local pc = if starcie then P.pcha(te) else 0
	local zam = if starcie then gladko(Plan.NAPINA - 0.05, 10.7, te) else 0
	local a = {}
	local wej = if starcie then 1 else gladko(0.12, 0.40, w)
	for i = 1, 5 do a[i] = if starcie then NAPOR[i] else PLAKAT[i] end
	a[1] += (if starcie then 4 * sin(31 * te) * 0.25 + 10 * pc - 14 * zam else 3 * sin(3.4 * w) - 60 * (1 - wej))
	a[4] += 0.16 * pc
	self:_reka(R, "Right", a[1], a[2], a[3], a[4], a[5])
	self:_reka(R, "Left", LEWA_P[1], LEWA_P[2], LEWA_P[3], LEWA_P[4], LEWA_P[5])
	if starcie then -- napiera: łapa z dołu z lewej, przy każdym pchnięciu skacze do przodu; oczy i uśmiech zostają odsłonięte
		local p = V3(0.74 - 0.08 * pc + 0.10 * zam, -1.04 + 0.26 * pc - 0.12 * zam + 0.012 * sin(37 * te), -1.12 - 0.34 * pc + 0.20 * zam)
		self:_siegnij(R, dlonDo(gl * (p * K), -gl.ZVector + gl.YVector * 0.1 - gl.XVector * 0.35, gl.YVector - gl.XVector * (0.18 + 0.25 * pc), 0), 1)
	else -- rękawica przed płaszczem, opuszkami do widza, jak na banerze
		local x = L.sprezyscie(udzial(0.10, 0.46, w))
		self:_siegnij(R, dlonDo(gl * (V3(0.46, -1.22 - 0.9 * (1 - x) + 0.02 * sin(2.4 * w), -1.22) * K), -gl.ZVector + gl.YVector * 0.12, gl.YVector, -10 + 3 * sin(3.1 * w)), gladko(0.02, 0.10, w))
	end
	self:_dodatki(R, w, mix(-14, 4, otw) - 6 * pc)
	self:_plaszcz(R, { 6, 4, 3 }, { 0, 0, 0 })
	local mon = if starcie then gladko(0, 0.12, pc - 0.3) else gladko(0.62, 0.74, w)
	self:_korona(R, { 0.10 * pc + (if starcie then 0 else 0.10 * sin(pi * udzial(0.60, 0.80, w))), 0, 0, 1.5 * sin(2.6 * w) })
	local s = (if starcie then 0.98 + 0.12 * pc else 0.98 * L.sprezyscie(udzial(0.16, 0.40, w)))
	self:_rekawica(R, s)
	local sr = R.RightHand * V3(0, -0.22 * K, 0)
	for i, p in self.iskry do -- złote kostki krążą wokół rękawicy
		local u = if starcie then 0 else wej * (1 - gladko(1.9, 2.1, w))
		p.Transparency = if u > 0.05 then 0 else 1
		if u > 0.05 then
			local f = TAU * i / 6 + 2.6 * w
			local b = (0.075 + 0.03 * sin(5 * w + 2 * i)) * K * u
			p.Size = V3(b, b, b)
			p.CFrame = CF(sr + gl.RightVector * (0.62 * K * cos(f)) + gl.YVector * (0.50 * K * sin(f)) + gl.LookVector * (0.12 * K * sin(2 * f))) * gl.Rotation
		end
	end
	self:_twarz(R, { oczy = otw, zr = 0.72, cel = gl * V3(-0.3 * K, 0, -8 * K), monety = mon * otw, usmiech = if starcie then 1 else gladko(0.40, 0.56, w), zdziwiony = 0, brwi = { 1, 20 + 6 * pc, 0.02 } })
	for _, p in self.pow do
		local h = 0.56 * (1 - otw)
		p.rz.Transparency, p.sw.Transparency = 1, 1
		p.lid.Transparency = if h < 0.02 then 1 else 0
		p.lid.Size = V3(0.50, max(0.02, h), 0.04) * K
		p.lid.CFrame = gl * CF(V3(p.x, 0.41 - h / 2, -0.89) * K)
	end
	self:_poloz(R)
end

---------------------------------------------------------------- cały kotek
local function lot(t, i)
	if t <= OD or t >= DO then return 0 end
	return if t < LAD then klucze(LOT, t, i) elseif t > 14.42 then klucze(ODLOT, t, i) else 0
end
function P:_tulow(t) -- miednica i tułów w chwili t
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	if t < 3.10 then k[4] = klucze(OBROT[P.STRONA], t, 2) end
	local od = sin(t * TAU / P.DLUGOSC * 8)
	local sk = podskok(t)
	local alfa = rad(k[4])
	local pc = P.pcha(t)
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + lot(t, 2) + 0.16 * pc) + self.r * lot(t, 3) + V3(0, k[3] + sk + lot(t, 4) + 0.02 * od - 0.06 * pc, 0), przod) * KAT(rad(-k[5] * 0.35 - lot(t, 5) - 3 * pc), 0, rad(lot(t, 6)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[5] * 0.75 - 7 * pc), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14) + 5 * P.pcha(t)
	return tul * self:_od("UpperTorso", "Head") * KAT(0, rad(ob), 0) * KAT(rad(po), 0, rad(1.5 * od))
end
-- Pęd powietrza na płaszczu: prędkość tułowia policzona z ruchu (bez pamięci). → stopnie: dół do tyłu, dół w bok
function P:_wiatr(t)
	if t > OD and t < DO then t = max(OD + 0.10, t) elseif t >= DO then t = max(DO + 0.12, t) end
	local a, b = self:_tulow(max(0, t - 0.07)), self:_tulow(t)
	local v = b:VectorToObjectSpace(b.Position - a.Position) / 0.07
	return math.clamp(-6.5 * v.Z - 5.0 * v.Y, -8, 92), math.clamp(-4 * v.X, -30, 30)
end
-- O ile łapa się wydłuża (prawa, lewa): krótka łapa kotka nie wystaje zza dużej głowy, więc wyciągnięta trochę rośnie.
local SIEGA = { { 0.14, 0, 0 }, { 0.30, 0.34, 0 }, { RE - 0.04, 0.40, 0 }, { RE + 0.10, 0.34, 0 }, { SK, 0.30, 0 }, { SK + 0.16, 0.44, 0 }, { DOT, 0.62, 0 }, { ODS, 0.55, 0 }, { ODS + 0.12, 0.1, 0 }, { ODS + 0.22, 0, 0 }, { 3.5, 0, 0 }, { 3.70, 0.36, 0 }, { Plan.SPADA, 0.40, 0 }, { 5.0, 0.55, 0 }, { 5.3, 0.46, 0 }, { 10.3, 0.46, 0 }, { 10.76, 0.30, 0 }, { 10.92, 0.70, 0 }, { 11.1, 0.66, 0 } }
if GOL then dodaj(SIEGA, { { 11.22, 0.36, 0 }, { LA - 0.06, 0.36, 0 }, { LA + 0.05, 0.30, 0 }, { LA + 0.34, 0.24, 0 }, { PS, 0.26, 0 }, { MO, 0.30, 0 }, { 14.6, 0.30, 0 }, { 14.7, 0, 0 } }) else dodaj(SIEGA, { { 11.4, 0.36, 0 }, { 11.9, 0.30, 0 }, { 12.2, 0, 0 }, { Plan.POPRAWIA - 0.3, 0, 0 }, { Plan.POPRAWIA, 0, 0.42 }, { Plan.POPRAWIA + 0.14, 0, 0.42 }, { 14.0, 0, 0 }, { 14.6, 0.22, 0 }, { 15.7, 0.22, 0 }, { 16, 0, 0 } }) end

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

-- Chwile, w których rękawica musi trafić dokładnie w miejsce: opuszki do kamery, łapa na piłce, moneta na dłoni.
function P:_chwyt(R, t)
	local K, T = self.k, R.UpperTorso
	local function kamera() -- skąd patrzy widz, w układzie, w którym liczymy kotka
		local q = L.gdzieKamera()
		return if t > OD and t < DO then q else L.doSceny(q)
	end
	local a = gladko(RE - 0.16, RE - 0.02, t) * (1 - gladko(SK - 0.02, SK + 0.10, t))
	if a > 0 then
		local pun = 0.16 * L.sprezyscie(udzial(RE - 0.02, RE + 0.30, t)) - 0.16
		local p = T * (V3(1.66, 1.30 + pun + 0.03 * sin(3 * t), -0.80) * K)
		self:_siegnij(R, dlonDo(p, kamera() - p, Y, -12 + 5 * sin(3.4 * t)), a)
	end
	a = gladko(DOT - 0.14, DOT, t) * (1 - gladko(ODS - 0.03, ODS + 0.08, t))
	if a > 0 then
		local gn = 0.10 * gladko(DOT - 0.03, DOT + 0.02, t)
		local p = self.O + self.f * -0.62 + self.r * 0.48 + Y * (2.42 - gn)
		self:_siegnij(R, dlonDo(p, -Y - self.f * 0.14, self.f - Y * 0.14, 0), a)
	end
	if not GOL or t < OD or t > DO then return end
	local kam = kamera()
	a = gladko(LA + 0.10, LA + 0.30, t) * (1 - gladko(PS - 0.10, PS - 0.01, t)) -- rękawica obok głowy, opuszkami do widza
	if a > 0 then
		local p = T * (V3(1.52, 1.36 + 0.03 * sin(5 * t) + 0.10 * gladko(PS - 0.24, PS - 0.08, t), -0.72) * K)
		self:_siegnij(R, dlonDo(p, kam - p, Y, -10 + 4 * sin(4 * t)), a)
	end
	a = gladko(PS - 0.07, PS, t) * (1 - gladko(PS + 0.22, PS + 0.38, t)) -- ZACISKA ją przed sobą
	if a > 0 then
		local p = T * (V3(1.22, 0.90, -1.12) * K)
		self:_siegnij(R, dlonDo(p, kam - p + T.XVector * -6, Y, -6), a)
	end
	a = gladko(PS + 0.34, MO - 0.12, t) * (1 - gladko(14.36, 14.48, t)) -- dłoń otwarta w górę: moneta
	if a > 0 then
		local ug = 0.13 * gladko(MO - 0.02, MO + 0.03, t) * (1 - gladko(MO + 0.05, MO + 0.24, t))
		local p = T * (V3(1.08, 0.34 - ug, -1.16) * K)
		self:_siegnij(R, dlonDo(p, Y + (kam - p).Unit * 0.42, T.XVector * 0.35 + (kam - p).Unit, 0), a)
	end
end

function P:ustaw(te)
	local s, t = P.SCENA, te % Czas.D
	if not (s and t > OD and t < DO) then return self:_ustaw(t) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(t, true) end)
	self.O, self.f, self.r = O, f, r
end
function P:_ustaw(t, naScenie)
	local K, k, R = self.k, {}, {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local mied, tul, od, sk, kk = self:_tulow(t)
	R.LowerTorso, R.UpperTorso = mied, tul
	local pc = P.pcha(t)
	local drzy = 1.6 * sin(t * 43) * gladko(5.05, 5.3, t) * (1 - gladko(10.7, 10.9, t))
	self:_reka(R, "Right", k[7] + drzy, k[8], k[9] - 26 * pc, klucze(SIEGA, t, 2) + 0.18 * pc, 55 * gladko(0, -14, k[8]))
	self:_reka(R, "Left", k[10], k[11], k[12], klucze(SIEGA, t, 3), 55 * gladko(0, -14, k[11]))
	if self.krol then self:_chwyt(R, t) end
	R.Head = self:_glowa(t, tul, od)
	self:_dodatki(R, t, klucze(MINA, t, 5), 20 * gladko(2.6, 3.0, t) * (1 - gladko(3.5, 4.2, t)), -12) -- ogon nad trawą
	if self.krol then
		local uni, bok = {}, {}
		local wej = gladko(0, 0.3, t) -- na początku płaszcz wisi jak u kotka na boisku
		for i = 1, 3 do
			local a, b = self:_wiatr(t - 0.045 * (i - 1))
			local fala = sin(t * 3.4 - 0.9 * i)
			uni[i] = wej * (if i == 1 then 0.62 * a + 5 + 2 * fala else 0.24 * a + 1 + (3 + 0.06 * abs(a)) * fala)
			bok[i] = wej * (if i == 1 then 0.6 * b else 0.35 * b)
		end
		uni[1] = max(uni[1], wej * 1.1 * kk[5]) -- pochylony kotek: płaszcz wisi w dół, a nie w brzuch
		self:_plaszcz(R, uni, bok)
		local h = 0
		for _, q in HOP do
			local x = udzial(q[1], q[1] + q[2], t)
			h += q[3] * 4 * x * (1 - x)
		end
		local chw = 2.2 * sin(t * 5.3)
		self:_korona(R, { klucze(KOR, t, 2) + h, klucze(KOR, t, 3), klucze(KOR, t, 4) - 16 * h, klucze(KOR, t, 5) + wej * chw * (0.5 + 3 * h) }, klucze(KOR, t, 6))
		self:_rekawica(R, klucze(REKA, t, 2), if GOL and t > 6 then klucze(PIESC, t, 2) else 0)
		local cel = if naScenie or t < SK + 0.04 then L.gdzieKamera() else nil
		if cel and not naScenie then cel = L.doSceny(cel) end
		self:_twarz(R, { oczy = klucze(MINA, t, 7), zr = 0.62, cel = cel or R.Head * V3(0, 0.87 * K, -9), monety = klucze(MINA, t, 6), usmiech = klucze(MINA, t, 2), zdziwiony = klucze(MINA, t, 3), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	do
		local z = klucze(MINA, t, 4)
		for _, o in self.oczy do
			local h = 0.56 * z
			o.lid.Transparency, o.a.Transparency, o.b.Transparency = if z < 0.03 then 1 else 0, 1, 1
			o.lid.Size = V3(0.50, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.90) * K))
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; w locie wisi pod miednicą
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	local wisi = if t > OD and t < DO then 1 - gladko(LAD - 0.10, LAD, t) * (1 - gladko(14.43, 14.50, t)) else 0
	local lustro = if P.STRONA < 0 then gladko(0.12, 0.42, t) * (1 - gladko(SK, SK + 0.20, t)) else 0 -- kamera z prawej: stopy odwracają się w drugą stronę
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local as = klucze(tor, t, 4)
		as = rad(mix(as, -as, lustro))
		local kier = self.f * cos(as) + self.r * sin(as)
		local st = self.O + self.f * klucze(tor, t, 2) + V3(0, wys + sk * 0.92, 0) + kier:Cross(Y) * (0.3 * K * z)
		if wisi > 0 then st = st:Lerp(mied * V3(0.3 * K * z, -0.80 - 0.10 * i, 0.55), wisi) end
		local kol
		st, kol = self:_noga(R, n, st)
		local lotna = max(wisi, if i == 1 then gladko(2.98, 3.12, t) * (1 - gladko(3.60, 3.84, t)) else 0)
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lotna)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * CF(0, -0.22 * K, 0) -- środek rękawicy; −Z grzbiet dłoni w spoczynku, +Z opuszki
	self.glowa = R.Head
end
return P
