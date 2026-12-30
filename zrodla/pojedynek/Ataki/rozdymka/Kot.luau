--!native
-- Strzelec Pufferfish Panic: rudy kot gracza w piance nurka (DaneKota i DaneStroju: modele/skille/rozdymka_kot.py), z maską na czole i fajką z boku głowy.
-- Zagląda do kałuży, odskakuje przed rybą, szturcha ją pazurkiem, szczerzy się do kamery i kopie. W siłowaniu wskakuje w kadr i dmucha rybie w rurkę, aż czerwienieje.
-- Po golu ryba siada mu na głowie. Po obronie ląduje z nadętymi policzkami, sam robi „pffft” i siada na murawie.
-- Chwile bierze z Plan.luau, klucze są w czasie sceny, wszystko zależy tylko od t. Do 10,92 obie wersje (gol, obrona) są takie same.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local DaneK = require(script.Parent.DaneKota)
local DaneS = require(script.Parent.DaneStroju)
local DaneM = require(script.Parent.DaneRybki)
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
P.SCENA = nil -- { miejsce, przód, prawo } na boisku: tam kotek ląduje po golu i po obronie; podaje Strzal.ujecie
P.RURKA = nil -- { miejsce, przód, prawo } na boisku: tam stoi, gdy dmucha rybie w rurkę; podaje Strzal.ujecie
P.STRONA = 1 -- z której strony lotu stoi kamera na początku (1 z lewej, −1 z prawej); podaje Strzal.miejsce, kotek odwraca się do niej
local OD, DO = if GOL then 11.20 else 11.03, 14.70 -- od kiedy do kiedy stoi w P.SCENA (przed golem i obroną stał za kamerą, więc przeskoku nie widać)
local OD_R, DO_R = Plan.KOT_WPADA - 0.02, Plan.ODPYCHA + 0.26 -- a od kiedy do kiedy w P.RURKA: wpada zza planszy i za nią wylatuje
local WY, SI, S1, S2, PO, LA, NG, BA = Plan.WYNURZA, Plan.SIADA, Plan.SZTURCH1, Plan.SZTURCH2, Plan.POMYSL, Plan.KOT_LADUJE, Plan.NA_GLOWIE, Plan.BANKA
local KW, WD, DM, OP = Plan.KOT_WPADA, Plan.WDECH, Plan.DMUCHA, Plan.ODPYCHA
local SP, WY2, US = Plan.SPADL, Plan.WYDECH, Plan.USIADL
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end

---------------------------------------------------------------- pozy
-- Ręka: przód 0 wisi, 90 przed siebie, 180 w górę.
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału (do 3,10 z tabeli OBROT), pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie (dodatnie: w górę)
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.16, -4.30, 1.02, 0, 12, 0, 10, 30, 30, 16, 30, 30, 0, -10 }, -- zauważa kałużę
	{ 0.34, -3.30, 0.90, 0, 24, 0, 34, 50, 40, 34, 50, 40, 0, -18 }, -- nachyla się nad nią
	{ WY - 0.06, -3.05, 0.84, 0, 30, 4, 30, 40, 60, 30, 40, 60, 0, -20 }, -- zagląda do środka
	{ WY + 0.06, -3.30, 1.14, 0, -16, 0, 110, 80, 20, 110, 80, 20, 0, 14 }, -- ryba wyskakuje: aż go odrzuca
	{ WY + 0.22, -4.05, 1.06, 0, -10, 0, 120, 74, 30, 120, 74, 30, 0, 10 },
	{ SI + 0.02, -4.20, 0.92, 0, 6, 0, 60, 60, 40, 60, 60, 40, 0, -4 },
	{ 1.34, -4.10, 1.06, 0, 6, -6, 16, 24, 40, 100, 6, 96, -8, -8 }, -- łapa przy brodzie: co to jest?
	{ 1.60, -3.60, 1.02, 0, 14, -6, 20, 24, 50, 80, 10, 90, 8, -10 }, -- podchodzi
	{ S1 - 0.08, -3.10, 0.94, 0, 20, -14, 30, 20, 60, -10, 40, 40, 6, -12 },
	{ S1, -3.02, 0.92, 0, 24, 14, 74, 4, 10, -20, 50, 40, 0, -8 }, -- SZTURCH
	{ S1 + 0.10, -3.30, 1.08, 0, -6, 0, 90, 50, 60, 40, 50, 60, 0, 2 }, -- PUF: cofa łapę
	{ S2 - 0.10, -3.40, 0.98, 0, 18, -16, 34, 24, 70, -14, 40, 50, 0, -10 },
	{ S2, -3.30, 0.94, 0, 24, 16, 76, 4, 8, -26, 50, 40, 0, -6 }, -- drugi raz
	{ S2 + 0.09, -3.75, 1.12, 0, -10, 0, 80, 60, 40, 60, 60, 40, 0, 4 },
	{ PO + 0.06, -4.10, 1.08, 0, -4, 0, 40, 28, 110, 40, 28, 110, 0, 4 }, -- pomysł: zaciera łapki do kamery
	{ PO + 0.24, -4.20, 1.02, 0, 4, 6, 52, 20, 104, 44, 20, 112, 4, 2 },
	{ 2.76, -4.20, 0.88, 0, 21, -14, -36, 54, 16, 26, 50, 30, 0, 6 }, -- przysiad przed rozbiegiem
	{ 2.88, -3.68, 1.08, 0, 12, 8, 30, 50, 40, -40, 40, 30, 0, 6 }, -- rozbieg
	{ 2.99, -3.28, 1.08, 0, -4, -10, -46, 60, 8, 40, 60, 14, 0, 6 },
	{ 3.10, -2.96, 1.24, -10, -18, 8, -64, 56, 8, 66, 36, 12, 0, 6 }, -- kopnięcie
	{ 3.25, -2.78, 1.42, -8, -26, 10, -58, 74, 8, 72, 50, 10, 0, 8 },
	{ 3.46, -2.66, 1.12, 0, -8, 4, 40, 60, 20, 20, 60, 20, 0, 10 },
	{ 3.66, -2.62, 1.08, 4, -6, 0, 160, 30, 20, 160, 30, 20, 0, 14 }, -- łapy w górę: leci!
	{ 4.10, -2.62, 1.14, 4, -10, 0, 170, 26, 10, 170, 26, 10, 0, 16 },
	{ 5.00, -2.62, 1.06, 6, 2, 0, 90, 30, 70, 90, 30, 70, 0, 8 },
	{ OD_R - 0.01, -2.62, 1.06, 6, 2, 0, 90, 30, 70, 90, 30, 70, 0, 8 },
	-- przy rurce: stoi bokiem do kamery, przodem do ryby
	{ OD_R + 0.01, 0, 1.10, 0, 10, 0, 100, 30, 40, 60, 40, 40, 0, 4 },
	{ KW + 0.20, 0, 1.06, 0, 6, 0, 60, 30, 80, 30, 40, 84, 0, 2 }, -- prawą łapą trzyma rurkę, lewa pod bokiem: nic nie zasłania rurki
	{ KW + 0.28, 0, 0.84, 0, 12, 0, 50, 30, 90, 24, 46, 92, 0, 0 }, -- ląduje
	{ WD + 0.02, 0, 1.08, 0, -2, 0, 50, 30, 96, 20, 46, 96, 0, 2 },
	{ DM[1] - 0.05, 0, 1.16, 0, -14, 0, 50, 30, 100, 10, 50, 100, 0, 4 }, -- WDECH: odchyla się do tyłu
	{ DM[1] + 0.05, 0, 0.92, 0, 16, 0, 60, 30, 84, 26, 46, 94, 0, 4 }, -- dmuch
	{ DM[2] - 0.05, 0, 1.12, 0, -10, 0, 50, 30, 100, 10, 50, 100, 0, 4 },
	{ DM[2] + 0.05, 0, 0.88, 0, 19, 0, 60, 30, 84, 28, 46, 94, 0, 5 },
	{ DM[3] - 0.05, 0, 1.14, 0, -14, 0, 50, 30, 100, 10, 50, 100, 0, 4 },
	{ DM[3] + 0.06, 0, 0.82, 0, 24, 0, 60, 30, 84, 32, 46, 94, 0, 8 }, -- z całych sił
	{ OP - 0.03, 0, 0.90, 0, 16, 0, 60, 30, 84, 28, 46, 94, 0, 6 },
	{ OP + 0.06, 0, 1.10, 0, -20, 0, 130, 70, 20, 130, 70, 20, 0, 6 }, -- ryba go wypycha
	{ DO_R - 0.01, 0, 1.10, 0, -20, 0, 150, 70, 10, 150, 70, 10, 0, 6 },
	{ DO_R + 0.01, -2.62, 1.06, 6, 2, 0, 90, 30, 70, 90, 30, 70, 0, 8 },
	{ 10.76, -2.62, 1.00, 6, 6, 0, 60, 30, 90, 60, 30, 90, 0, 8 },
	{ Plan.PUUUF, -2.62, 1.10, 6, -8, 0, 160, 40, 20, 160, 40, 20, 0, 10 },
	{ 11.00, -2.62, 1.10, 6, -8, 0, 160, 40, 20, 160, 40, 20, 0, 10 },
}
-- obrót do 3,10: najpierw do kałuży, przy pomyśle twarzą do kamery, potem do bramki
local OBROT = {}
for _, z in { 1, -1 } do
	OBROT[z] = {
		{ 0.00, 44 }, { 0.10, 40 }, { 0.32, z * -14 }, { WY, z * -14 }, { WY + 0.20, z * -30 }, { 1.30, z * -34 }, { S1 - 0.04, z * -16 }, { S2 + 0.02, z * -16 }, { PO + 0.05, z * -62 }, { PO + 0.24, z * -62 },
		{ 2.78, -10 }, { 2.88, -14 }, { 2.99, -20 }, { 3.10, -10 },
	}
end
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.12, -4.42, 0.29, 28 }, { 0.22, -3.60, 0.62, 0 }, { 0.32, -3.00, 0.29, -8 }, { WY, -3.00, 0.29, -8 }, { WY + 0.10, -3.50, 0.70, -14 }, { WY + 0.24, -4.10, 0.29, -24 },
	{ 1.42, -4.10, 0.29, -24 }, { 1.52, -3.50, 0.56, -10 }, { 1.62, -3.05, 0.29, -8 }, { S1 + 0.02, -3.05, 0.29, -8 }, { S1 + 0.12, -3.30, 0.29, -8 }, { S2 + 0.01, -3.30, 0.29, -8 }, { S2 + 0.08, -3.80, 0.52, -30 }, { PO + 0.06, -4.16, 0.29, -50 },
	{ PO + 0.26, -4.16, 0.29, -50 }, { 2.76, -3.90, 0.29, -8 }, { 2.80, -3.90, 0.29, -8 }, { 2.88, -3.56, 0.48, -4 }, { 2.96, -3.22, 0.30, -4 }, { 3.08, -3.14, 0.32, 0 }, { 3.26, -3.00, 0.56, 0 },
	{ 3.60, -2.84, 0.44, 0 }, { 3.84, -2.72, 0.29, 0 }, { OD_R - 0.01, -2.72, 0.29, 0 }, { OD_R + 0.01, 0.30, 0.29, -8 }, { DO_R - 0.01, 0.30, 0.29, -8 }, { DO_R + 0.01, -2.72, 0.29, 0 }, { 11.00, -2.72, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.14, -4.86, 0.29, 52 }, { 0.26, -4.10, 0.62, 10 }, { 0.38, -3.34, 0.29, 4 }, { WY + 0.02, -3.34, 0.29, 4 }, { WY + 0.12, -3.90, 0.80, 0 }, { WY + 0.26, -4.40, 0.29, -10 },
	{ 1.50, -4.40, 0.29, -10 }, { 1.62, -3.90, 0.56, 0 }, { 1.74, -3.40, 0.29, 4 }, { S1 + 0.02, -3.40, 0.29, 4 }, { S1 + 0.12, -3.66, 0.29, 4 }, { S2 + 0.01, -3.66, 0.29, 4 }, { S2 + 0.10, -4.10, 0.52, -30 }, { PO + 0.08, -4.24, 0.29, -72 },
	{ PO + 0.26, -4.24, 0.29, -72 }, { 2.76, -4.32, 0.29, 6 }, { 2.79, -4.32, 0.29, 10 }, { 2.87, -4.06, 0.66, 0 }, { 2.95, -3.62, 0.82, 0 },
	{ 3.01, -3.22, 0.84, 0 }, { 3.10, -2.26, 1.02, 0 }, { 3.20, -1.96, 1.60, 0 }, { 3.30, -1.88, 1.95, 0 }, { 3.46, -1.94, 1.42, 0 }, { 3.70, -2.20, 0.80, 2 }, { 3.90, -2.32, 0.29, 6 },
	{ OD_R - 0.01, -2.32, 0.29, 6 }, { OD_R + 0.01, -0.36, 0.29, 14 }, { DO_R - 0.01, -0.36, 0.29, 14 }, { DO_R + 0.01, -2.32, 0.29, 6 }, { 11.00, -2.32, 0.29, 6 },
}
-- podskoki: początek, koniec, wysokość
local SKOKI = { { WY + 0.01, WY + 0.27, 0.95 }, { S1 + 0.02, S1 + 0.13, 0.22 }, { S2 + 0.02, S2 + 0.16, 0.40 }, { PO + 0.05, PO + 0.19, 0.30 }, { 3.06, 3.84, 1.05 } }
-- przylot w P.SCENA i w P.RURKA: czas, przód, w prawo kotka, wysokość, pochylenie całego ciała (dodatnie do przodu), przechył
local LOT = if GOL then { { 11.20, -0.6, 8.6, 1.4, 6, 22 }, { 11.44, -0.4, 5.6, 2.7, 0, 16 }, { 11.66, -0.2, 2.4, 1.9, -4, 6 }, { LA, 0, 0, 0, 0, 0 } }
	else { { OD, 0.4, 7.6, 3.2, -30, 40 }, { OD + 0.10, 0.3, 4.4, 2.8, -24, 26 }, { OD + 0.19, 0.2, 1.8, 1.5, -12, 10 }, { SP, 0, 0, 0, 0, 0 } }
local LAD = if GOL then LA else SP -- chwila lądowania
local LOT_R = { { OD_R, -9.0, 0, 1.6, 14, 0 }, { KW + 0.12, -3.2, 0, 2.0, 6, 0 }, { KW + 0.26, 0, 0, 0, 0, 0 }, { OP, 0, 0, 0, 0, 0 }, { OP + 0.05, -0.9, 0, 0.5, -16, 0 }, { OP + 0.24, -10.5, 0, 2.6, -120, 0 } }
-- na koniec odskakuje w lewo, za krawędź ekranu, zanim kadr wróci na boisko
local ODLOT = { { 14.42, 0, 0, 0, 0, 0 }, { 14.50, 0.1, 0.6, 0.7, 10, 6 }, { 14.70, 0.8, 9.5, 2.4, 20, 24 } }
if GOL then
	dodaj(SKOKI, { { NG - 0.42, NG - 0.24, 0.34 }, { BA + 0.16, BA + 0.34, 0.26 } })
	dodaj(CIALO, {
		{ 11.19, -2.62, 0.80, 6, 20, 0, -30, 40, 20, -30, 40, 20, 0, 10 },
		{ 11.21, 0, 1.10, 0, -4, 0, 158, 40, 10, 150, 50, 10, 0, 8 }, { 11.62, 0, 1.10, 0, -6, 0, 158, 40, 10, 150, 50, 10, 0, 8 }, -- wpada z lewej z łapami w górze
		{ LA + 0.05, 0, 0.72, 0, 20, -6, 60, 50, 30, 60, 50, 30, 0, 4 }, -- ląduje w przysiadzie
		{ LA + 0.24, 0, 1.14, 0, -8, 0, 30, 46, 96, 30, 46, 96, 0, 6 }, -- dumny: łapy pod boki
		{ Plan.SPUSZCZA - 0.02, 0, 1.12, 0, -8, 0, 30, 46, 96, 30, 46, 96, 0, 6 },
		{ Plan.SPUSZCZA + 0.12, 0, 1.04, 0, 2, -14, 60, 40, 70, 60, 40, 70, -30, 6 }, -- ogląda się za rybą
		{ NG - 0.46, 0, 1.06, 0, 2, 0, 80, 50, 60, 80, 50, 60, 16, 16 },
		{ NG - 0.28, 0, 0.84, 0, 16, 10, 120, 40, 100, 120, 40, 100, 24, -6 }, -- chowa głowę, gdy ryba przelatuje obok
		{ NG - 0.08, 0, 1.08, 0, -6, 0, 110, 60, 40, 110, 60, 40, 0, 16 },
		{ NG + 0.05, 0, 0.78, 0, 8, 0, 50, 56, 40, 50, 56, 40, 0, -8 }, -- siada mu na głowie: ugina kolana
		{ NG + 0.20, 0, 1.08, 0, -2, 0, 40, 40, 90, 40, 40, 90, 0, 4 },
		{ BA + 0.02, 0, 1.04, 0, 0, 0, 36, 44, 96, 36, 44, 96, 0, 5 },
		{ BA + 0.30, 0, 1.12, 0, -7, 0, 150, 40, 20, 40, 44, 96, 0, 5 }, -- łapa w górę
		{ 14.30, 0, 1.12, 0, -7, 0, 150, 40, 20, 40, 44, 96, 0, 5 }, { 14.44, 0, 0.90, 0, 14, 0, 60, 30, 60, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 168, 14, 6, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.72, 0.29, 0 }, { 11.21, 0, 0.29, -14 }, { LA, 0.10, 0.29, -18 }, { 14.68, 0.10, 0.29, -18 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.19, -2.32, 0.29, 4 }, { 11.21, 0, 0.29, 14 }, { LA, -0.10, 0.29, 18 }, { 14.68, -0.10, 0.29, 18 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
else
	dodaj(CIALO, {
		{ OD - 0.01, -2.62, 0.98, 6, 8, 0, 76, 10, 30, 30, 40, 40, 0, 10 },
		{ OD, 0, 1.10, -66, -14, 0, 120, 60, 10, 130, 60, 10, 0, 10 }, { OD + 0.18, 0, 1.10, -74, -10, 0, 96, 66, 14, 104, 66, 14, 0, 8 }, -- podmuch go niesie, łapy w górze
		{ SP + 0.02, 0, 0.74, -76, 14, 0, 30, 60, 20, 30, 60, 20, 0, 0 }, -- ląduje na ugiętych łapach, bokiem do nas
		{ SP + 0.12, 0, 1.12, -76, -6, 0, 10, 40, 16, 10, 40, 16, 0, 0 }, -- stoi sztywno, policzki jak balony, a głowa chodzi za rybą
		{ Plan.PLUJE + 0.04, 0, 1.12, -72, -4, 0, 10, 40, 16, 10, 40, 16, 0, 0 },
		{ Plan.PLUJE + 0.16, 0, 1.12, 0, -6, 0, 10, 40, 16, 10, 40, 16, 0, 4 }, -- odwraca się do nas
		{ WY2 - 0.04, 0, 1.16, 0, -8, 0, 14, 50, 14, 14, 50, 14, 0, 6 },
		{ WY2 + 0.10, 0, 1.00, 0, 10, 0, 30, 24, 40, 30, 24, 40, 0, 2 }, -- pffft
		{ US - 0.06, 0, 0.90, 0, 12, 0, 20, 20, 30, 20, 20, 30, 0, -2 },
		{ US, 0, 0.50, 0, 14, 0, 20, 34, 20, 20, 34, 20, 0, -4 }, -- siada
		{ US + 0.12, 0, 0.56, 0, 6, 0, 16, 30, 14, 16, 30, 14, 0, -2 },
		{ US + 0.60, 0, 0.53, 0, 12, 0, 12, 26, 14, 12, 26, 14, 4, -8 },
		{ 14.30, 0, 0.53, 0, 12, 0, 12, 26, 14, 12, 26, 14, -4, -8 }, { 14.46, 0, 0.94, 0, 10, 0, 40, 30, 40, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 40, 30, 40, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { OD - 0.01, -2.72, 0.29, 0 }, { OD, 0, 0.29, -80 }, { Plan.PLUJE + 0.06, 0, 0.29, -80 }, { Plan.PLUJE + 0.17, 0, 0.29, -16 }, { US - 0.10, 0.10, 0.29, -18 }, { US - 0.02, 0.50, 0.40, -20 }, { US + 0.05, 0.86, 0.34, -20 }, { 14.34, 0.86, 0.34, -20 }, { 14.46, 0.1, 0.29, -18 }, { 14.68, 0.12, 0.29, -20 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { OD - 0.01, -2.32, 0.29, 4 }, { OD, 0, 0.29, -68 }, { Plan.PLUJE + 0.06, 0, 0.29, -68 }, { Plan.PLUJE + 0.17, 0, 0.29, 16 }, { US - 0.10, -0.06, 0.29, 18 }, { US - 0.02, 0.44, 0.40, 20 }, { US + 0.05, 0.82, 0.34, 20 }, { 14.34, 0.82, 0.34, 20 }, { 14.46, -0.1, 0.29, 18 }, { 14.68, -0.08, 0.29, 20 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
-- O ile łapa się wydłuża (prawa, lewa): krótka łapa kotka nie wystaje zza dużej głowy, więc wyciągnięta trochę rośnie.
local SIEGA = { { S1 - 0.10, 0, 0 }, { S1, 0.5, 0 }, { S1 + 0.12, 0.1, 0 }, { S2 - 0.10, 0.1, 0 }, { S2, 0.5, 0 }, { S2 + 0.12, 0.15, 0.15 }, { 2.70, 0.1, 0.1 }, { 2.80, 0, 0 }, { 8.3, 0, 0 }, { KW + 0.1, 0.15, 0.15 }, { OP, 0.15, 0.15 }, { OP + 0.08, 0.3, 0.3 }, { 10, 0, 0 }, { 11.0, 0, 0 } }
if GOL then dodaj(SIEGA, { { 11.22, 0.36, 0.36 }, { LA - 0.06, 0.36, 0.36 }, { LA + 0.2, 0.12, 0.12 }, { BA + 0.05, 0.12, 0.12 }, { BA + 0.3, 0.36, 0.12 }, { 14.3, 0.36, 0.12 }, { 14.7, 0, 0 } }) else dodaj(SIEGA, { { OD, 0.3, 0.3 }, { SP, 0.05, 0.05 }, { 14.7, 0, 0 } }) end

---------------------------------------------------------------- twarz
-- czas, uśmiech z kłami 0–1, zdziwione „o” 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu), nadęte policzki (0 brak, 1 zwykłe), wytrzeszcz 0–1 (białka i źrenice), czerwony ze zmęczenia 0–1
local MINA = {
	{ 0, 0, 0, 0, 0, 0, 0, 0 }, { 0.20, 0, 0, 0, 6, 0, 0.6, 0 }, { WY - 0.02, 0, 0, 0, 10, 0, 1, 0 }, { WY + 0.03, 0, 1, 0, -24, 0, 1, 0 }, { SI + 0.10, 0, 1, 0, -16, 0, 1, 0 }, { 1.30, 0, 0, 0, 6, 0, 0.9, 0 }, { S1 - 0.02, 0, 0, 0, 8, 0, 0.9, 0 },
	{ S1 + 0.04, 0, 1, 0, -14, 0, 1, 0 }, { S1 + 0.18, 0, 1, 0, -6, 0, 1, 0 }, { S1 + 0.24, 1, 0, 0, 6, 0, 1, 0 }, { S2, 1, 0, 0, 6, 0, 1, 0 }, { S2 + 0.05, 1, 0, 0, -10, 0, 1, 0 }, { 2.70, 1, 0, 0, 8, 0, 1, 0 }, { 2.80, 1, 0, 0, -8, 0, 0.4, 0 }, { 3.86, 1, 0, 0, -8, 0, 0, 0 },
	{ OD_R - 0.02, 1, 0, 0, -4, 0, 0, 0 }, { OD_R, 0, 0, 0, -10, 0.5, 1, 0 }, { WD, 0, 0, 0, -6, 0.6, 1, 0 }, { DM[1] - 0.04, 0, 0, 0, 0, 1.30, 1, 0.10 }, { DM[1] + 0.07, 0, 0, 0.2, -8, 0.80, 0.8, 0.25 },
	{ DM[2] - 0.04, 0, 0, 0, 0, 1.45, 1, 0.45 }, { DM[2] + 0.07, 0, 0, 0.3, -10, 0.85, 0.7, 0.60 }, { DM[3] - 0.04, 0, 0, 0, 4, 1.65, 1, 0.80 }, { DM[3] + 0.07, 0, 0, 0.5, -14, 0.95, 0.6, 1 }, { OP - 0.01, 0, 0, 0.5, -14, 0.9, 0.6, 1 }, { OP + 0.04, 0, 1, 0, -26, 0, 1, 0.9 },
	{ DO_R, 0, 1, 0, -26, 0, 1, 0.6 }, { DO_R + 0.02, 1, 0, 0, -4, 0, 0, 0 }, { 11.0, 1, 0, 0, -4, 0, 0, 0 },
}
if GOL then
	dodaj(MINA, {
		{ LA + 0.2, 1, 0, 0, 2, 0, 0, 0 }, { Plan.SPUSZCZA, 1, 0, 0, 2, 0, 0, 0 }, { Plan.SPUSZCZA + 0.10, 0, 1, 0, 10, 0, 1, 0 }, { NG - 0.06, 0, 1, 0, 8, 0, 1, 0 }, { NG + 0.02, 0, 0, 0.9, -26, 0, 0.4, 0 }, { NG + 0.12, 0, 0, 0, -20, 0, 1, 0 }, { BA, 0, 0, 0, -10, 0, 1, 0 },
		{ BA + 0.14, 1, 0, 0, 2, 0, 0.4, 0 }, { 14.40, 1, 0, 0, 6, 0, 0, 0 }, { 14.68, 1, 0, 0, 6, 0, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0, 0 },
	})
else
	dodaj(MINA, {
		{ OD, 0, 0, 0, -10, 1.1, 1, 0.7 }, { SP, 0, 0, 0, -16, 1.5, 1, 0.9 }, { WY2 - 0.03, 0, 0, 0, 4, 1.75, 1, 1 }, { WY2 + 0.03, 0, 1, 0, -14, 0, 1, 0.9 }, { US - 0.06, 0, 1, 0.3, -22, 0, 0.8, 0.5 }, { US + 0.04, 0, 0, 1, -30, 0, 0, 0.3 }, { US + 0.22, 0, 0, 0.5, -30, 0, 0, 0.1 }, { US + 0.8, 0, 0, 0.5, -28, 0, 0, 0 },
		{ 14.68, 0, 0, 0.4, -22, 0, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0, 0 },
	})
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.18, 0, 0, 0 }, { 0.26, 1, -4, 0.06 }, { WY + 0.04, 1, -10, 0.16 }, { 1.3, 1, 8, 0.02 }, { S1 + 0.05, 1, -10, 0.14 }, { S2 + 0.05, 1, 6, 0.10 }, { PO + 0.04, 1, 20, 0.02 }, { 2.7, 1, 22, 0 }, { 3.9, 1, 16, 0 }, { OD_R, 1, 14, 0 }, { DM[3], 1, 24, -0.02 }, { OP + 0.05, 1, -14, 0.14 }, { DO_R + 0.1, 1, 14, 0 }, { 11.0, 1, 12, 0 } }
if GOL then dodaj(BRWI, { { LA + 0.2, 1, 12, 0.04 }, { Plan.SPUSZCZA + 0.1, 1, -8, 0.14 }, { NG + 0.1, 1, -6, 0.12 }, { BA + 0.2, 1, 6, 0.10 }, { 14.66, 1, 6, 0.08 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.1, 1, -10, 0.14 }, { WY2, 1, -14, 0.14 }, { US + 0.2, 1, -18, 0.06 }, { 14.68, 1, -18, 0.06 }, { 14.72, 0, 0, 0 } }) end
-- maska i fajka: podskoki na głowie (od, jak długo, jak wysoko); po obronie maska zjeżdża na oczy, gdy kotek siada
local HOP = { { WY + 0.04, 0.24, 0.20 }, { S1 + 0.03, 0.16, 0.08 }, { S2 + 0.03, 0.18, 0.12 }, { 3.28, 0.36, 0.20 }, { KW + 0.24, 0.16, 0.10 } }
if GOL then dodaj(HOP, { { 11.30, 0.40, 0.20 }, { LA + 0.02, 0.22, 0.16 } }) else dodaj(HOP, { { OD + 0.04, 0.24, 0.24 }, { SP + 0.02, 0.20, 0.12 } }) end
local MASKA = { { 0, 0, 0 } } -- czas, zsunięta na oczy 0–1, przechył
if not GOL then dodaj(MASKA, { { US + 0.02, 0, 0 }, { US + 0.09, 1.08, 9 }, { US + 0.16, 0.95, 5 }, { US + 0.24, 1, 7 }, { 14.40, 1, 7 }, { 14.52, 0, 0 } }) end

---------------------------------------------------------------- budowa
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
	s.nurek = if wzor then wzor.nurek else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.nurek then s.cs = {} end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or s.nurek and c.k:find("Tail")) then -- ogon strzelca wystawałby spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.nurek then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchoma maska i fajka kotka z boiska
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
		if s.nurek then -- mała rozdymka na łapie
			local m = Mix.czesc(DaneM, "Rybka"):Clone()
			m.Name, m.Parent = "Kotek", dom
			s.rybka = { m = m, b = m.Size }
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
-- maska i fajka. h: podskok na głowie, zs: maska zsunięta na oczy 0–1, prz: przechył w stopniach, bezFajki: fajkę trzyma właśnie w łapach
function P:_sprzet(R, h, zs, prz, bezFajki)
	local K, m, f = self.k, self.cs.Maska.os, self.cs.Fajka.os
	self:_czesc(R, "Maska", R.Head * CF((m + V3(0, h - 0.66 * zs, -0.16 * zs)) * K) * KAT(rad(10 * h - 14 * zs), 0, rad(prz or 0)) * CF(-m * K), JEDEN)
	self:_czesc(R, "Fajka", if bezFajki then nil else R.Head * CF((f + V3(0, 0.6 * h, 0)) * K) * KAT(rad(-14 * h), 0, 0) * CF(-f * K), JEDEN)
end
-- TWARZ. x: { oczy = wytrzeszcz 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), usmiech, zdziwiony, policzki, zar = czerwony 0–1, brwi = { widać, kąt, wyżej } }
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
		local b = x.brwi
		if b[1] > 0.02 then self:_naTwarzy(R, "Brew" .. l, V3(1, mix(0.3, 1, b[1]), 1), V3(0.43 * z, 1.15 + b[3], -0.89), z * b[2]) else self:_naTwarzy(R, "Brew" .. l) end
	end
	local u, pol = x.usmiech, x.policzki
	local nad = pol > 0.08
	self:_naTwarzy(R, "Policzki", if nad then V3(mix(0.72, 1, min(1, pol)) + 0.16 * max(0, pol - 1), mix(0.6, 1, min(1, pol)) + 0.42 * max(0, pol - 1), 0.5 + 0.8 * pol) else nil)
	self:_naTwarzy(R, "Pysk", if not nad and u > 0.04 then V3(mix(0.55, 1, u), max(0.12, u), 1) else nil)
	self:_naTwarzy(R, "Dmuch", if not nad and u <= 0.04 and x.zdziwiony > 0.05 then V3(1.15, 1.25, mix(0.8, 1.05, x.zdziwiony)) else nil)
	local zar = math.round((x.zar or 0) * 20) / 20 -- z wysiłku robi się czerwony; bez pamiętania w `self`, bo te same części maluje też drugi wynik (TAP)
	local kol = Color3.new(1, 1 - 0.36 * zar, 1 - 0.32 * zar)
	for _, c in self.cz do if c.k == "Head" or c.n == "Policzki" or c.n == "Dmuch" then c.m.Color = kol end end
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	if self.nurek then return self:_portret(R, gl, t, otw) end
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
-- PORTRET STRZELCA. Zapowiedź: mała obrażona rozdymka siedzi mu na łapie i robi PUF razem z tą na murawie. Starcie: kibicuje rybie, a gdy uchodzi z niej powietrze, sam dmucha: policzki i rumieniec jak na boisku.
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
local RYBKA = { { 0, 0.38 }, { S1, 0.38 }, { S1 + 0.05, 0.52 }, { S1 + 0.12, 0.42 }, { S1 + 0.20, 0.45 }, { S2, 0.45 }, { S2 + 0.05, 0.60 }, { S2 + 0.12, 0.48 }, { S2 + 0.20, 0.52 } }
local MINA_S = { -- w starciu: czas, uśmiech, zdziwione, policzki, wytrzeszcz, czerwony, łapy w górze 0–1
	{ 5.2, 1, 0, 0, 0, 0, 0.7 }, { 7.60, 1, 0, 0, 0, 0, 0.7 }, { 7.74, 0, 1, 0, 1, 0, 0 }, { 8.40, 0, 1, 0, 1, 0, 0 }, { WD, 0, 0, 0.6, 1, 0, 0.2 }, { DM[1] - 0.04, 0, 0, 1.3, 1, 0.1, 0.3 }, { DM[1] + 0.07, 0, 0, 0.8, 0.8, 0.25, 0.3 },
	{ DM[2] - 0.04, 0, 0, 1.45, 1, 0.45, 0.3 }, { DM[2] + 0.07, 0, 0, 0.85, 0.8, 0.6, 0.3 }, { DM[3] - 0.04, 0, 0, 1.65, 1, 0.8, 0.3 }, { DM[3] + 0.07, 0, 0, 0.95, 0.8, 1, 0.3 }, { OP - 0.01, 0, 0, 0.9, 0.8, 1, 0.3 }, { OP + 0.05, 1, 0, 0, 0.6, 0.8, 1 }, { 10.4, 1, 0, 0, 0, 0.2, 1 },
}
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local q = {}
	for i = 2, 7 do q[i] = if starcie then klucze(MINA_S, te, i) else 0 end
	local pc = 0
	for _, s in Plan.PUFY do pc = max(pc, gladko(s - 0.06, s + 0.05, te) * (1 - gladko(s + 0.12, s + 0.5, te))) end
	if starcie then
		local g, d = q[7], 7 * sin(24 * te) * q[7]
		self:_reka(R, "Right", mix(20, 150, g) + d + 14 * pc, mix(16, 34, g), mix(80, 40, g), 0.34 * g)
		self:_reka(R, "Left", mix(20, 150, g) - d + 14 * pc, mix(16, 34, g), mix(80, 40, g), 0.34 * g)
	else
		self:_reka(R, "Right", 60, 0, 80, 0.2)
		self:_reka(R, "Left", 21, -30, 85, 0.03, -32)
		local x = L.sprezyscie(udzial(0.06, 0.42, w))
		local rr = 0.88 * klucze(RYBKA, te, 2)
		local p = gl * (V3(0.24, -1.56 - 1.2 * (1 - x) + 0.02 * sin(2.6 * w), -1.42) * K) -- łapa otwarta w górę, na niej ryba
		self:_siegnij(R, CFrame.fromMatrix(p, gl.XVector, -(gl.LookVector + gl.YVector * 0.12).Unit) * KAT(0, 0, 0), gladko(0.02, 0.08, w))
		local r = self.rybka
		r.m.Transparency = 0
		local k = rr * K
		r.m.Size = r.b * V3(k * (1 + 0.03 * sin(9 * w)), k * (1 - 0.03 * sin(9 * w)), k)
		r.m.CFrame = CF(p + gl.YVector * (0.10 * K + 0.86 * k)) * gl.Rotation * KAT(rad(4), rad(9), rad(3 * sin(3 * w)))
	end
	if starcie then self.rybka.m.Transparency = 1 end
	self:_dodatki(R, w, mix(-14, 4, otw) - 8 * pc - 10 * q[3])
	self:_sprzet(R, 0.05 * pc, 0, 0, false)
	local cel = if starcie then gl * V3(3 * K, -0.4 * K, -8 * K) else gl * V3((0.5 - 0.9 * gladko(1.70, 1.82, w)) * K, -0.8 * K * (1 - gladko(1.70, 1.82, w)), -3 * K) -- patrzy na rybkę, a przy pomyśle na nas
	self:_twarz(R, { oczy = otw * (if starcie then max(0.75, q[5]) else 1), zr = 0.70, cel = cel, usmiech = if starcie then q[2] else gladko(1.24, 1.34, w), zdziwiony = if starcie then q[3] else 1 - gladko(1.20, 1.28, w), policzki = q[4], zar = q[6], brwi = { 1, if starcie then mix(20, -12, q[3]) else mix(-6, 16, gladko(1.7, 1.8, w)), if starcie then 0.02 + 0.1 * q[3] else 0.08 } })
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
-- które okno ma własne miejsce: "R" przy rurce, "S" przed kamerą po wyniku
local function okno(t) return if t > OD_R and t < DO_R then "R" elseif t > OD and t < DO then "S" else nil end
local function lot(t, i)
	local o = okno(t)
	if o == "R" then return klucze(LOT_R, t, i) elseif not o then return 0 end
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
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + lot(t, 2)) + self.r * lot(t, 3) + V3(0, k[3] + sk + lot(t, 4) + 0.02 * od, 0), przod) * KAT(rad(-k[5] * 0.35 - lot(t, 5)), 0, rad(lot(t, 6)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)
	local zwykla = tul * self:_od("UpperTorso", "Head") * KAT(0, rad(ob), 0) * KAT(rad(po), 0, rad(1.5 * od))
	-- wodzi głową za rybą, która lata po niebie
	local w = if GOL then gladko(Plan.SPUSZCZA + 0.06, Plan.SPUSZCZA + 0.16, t) * (1 - gladko(NG - 0.30, NG - 0.16, t)) * 0.8 else gladko(SP - 0.10, SP, t) * (1 - gladko(Plan.PLUJE + 0.02, Plan.PLUJE + 0.14, t))
	if w > 0 and self.cel and self.nurek then
		local szyja = tul * self:_od("UpperTorso", "Head")
		local q = szyja:PointToObjectSpace(self.cel)
		local yaw, wys = math.atan2(-q.X, -q.Z), math.atan2(q.Y, sqrt(q.X * q.X + q.Z * q.Z))
		return zwykla:Lerp(szyja * KAT(0, math.clamp(yaw, -1.25, if GOL then 1.25 else 0.5), 0) * KAT(math.clamp(wys, -0.4, 0.9), 0, 0), w)
	end
	return zwykla
end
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

-- Chwile, w których łapa musi trafić dokładnie w miejsce: pazurek na rybie i łapa na rurce.
function P:_chwyt(R, t)
	local K = self.k
	for i, s in { S1, S2 } do
		local a = gladko(s - 0.12, s, t) * (1 - gladko(s + 0.02, s + 0.10, t))
		if a > 0 then -- szturcha rybę w bok (środek ryby stoi 0,48 w prawo od kotka)
			local p = self.O + self.f * (if i == 1 then -1.02 else -1.34) + self.r * 0.52 + Y * (if i == 1 then 1.10 else 1.30)
			self:_siegnij(R, dlonDo(p, -Y, self.f - Y * 0.05, 0), a)
		end
	end
	if t > OD_R and t < OP + 0.05 and self.rura then -- trzyma rurkę przy pyszczku (rura: punkt, w którym się zaczyna, i kierunek ku rybie)
		local a = gladko(KW + 0.14, KW + 0.26, t) * (1 - gladko(OP, OP + 0.04, t))
		local p = R.Head * V3(0, 0.36 * K, -1.34 * K)
		self:_siegnij(R, dlonDo(p + self.r * 0.12 - Y * 0.10, -self.r * 0.6 + Y, self.f, 0), a)
	end
end

function P:ustaw(te)
	local t = te % Czas.D
	local o = okno(t)
	local s = if o == "R" then P.RURKA elseif o then P.SCENA else nil
	if not s then return self:_ustaw(t) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(t, o) end)
	self.O, self.f, self.r = O, f, r
end
function P:_ustaw(t, scena)
	local K, k, R = self.k, {}, {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local mied, tul, od, sk, kk = self:_tulow(t)
	R.LowerTorso, R.UpperTorso = mied, tul
	self.rura = scena == "R"
	-- łapy: zaciera je przy pomyśle, macha nimi w locie i ze strachu
	local mach = 10 * sin(t * 38) * gladko(WY + 0.02, WY + 0.08, t) * (1 - gladko(SI, SI + 0.12, t)) + 9 * sin(t * 22) * gladko(3.6, 3.8, t) * (1 - gladko(4.9, 5.1, t))
	local zac = 9 * sin(t * 44) * gladko(PO, PO + 0.06, t) * (1 - gladko(2.62, 2.72, t))
	self:_reka(R, "Right", k[7] + mach + zac, k[8], k[9], klucze(SIEGA, t, 2), 55 * gladko(0, -14, k[8]))
	self:_reka(R, "Left", k[10] - mach - zac, k[11], k[12], klucze(SIEGA, t, 3), 55 * gladko(0, -14, k[11]))
	R.Head = self:_glowa(t, tul, od)
	if self.nurek then self:_chwyt(R, t) end
	self:_dodatki(R, t, klucze(MINA, t, 5), 20 * gladko(2.6, 3.0, t) * (1 - gladko(3.5, 4.2, t)), if scena == "S" and not GOL then 40 * gladko(US - 0.05, US + 0.05, t) * (1 - gladko(14.3, 14.45, t)) else 0) -- siedzący nie wbija ogona w murawę
	if self.nurek then
		local h = 0
		for _, q in HOP do
			local x = udzial(q[1], q[1] + q[2], t)
			h += q[3] * 4 * x * (1 - x)
		end
		self:_sprzet(R, h, klucze(MASKA, t, 2), klucze(MASKA, t, 3), scena == "R")
		local cel = self.cel -- na co patrzy (Strzal.luau): na rybę; bez tego w kamerę
		if (t > PO - 0.02 and t < 2.74) or (scena == "S" and not (if GOL then t > Plan.SPUSZCZA + 0.04 and t < BA + 0.10 else t < Plan.PLUJE + 0.08)) then cel = nil end
		if not cel then
			cel = L.gdzieKamera()
			if not scena then cel = L.doSceny(cel) end
		end
		self:_twarz(R, { oczy = klucze(MINA, t, 7), zr = 0.62, cel = cel, usmiech = klucze(MINA, t, 2), zdziwiony = klucze(MINA, t, 3), policzki = klucze(MINA, t, 6), zar = klucze(MINA, t, 8), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	do
		local z = klucze(MINA, t, 4)
		if not GOL and self.nurek and klucze(MASKA, t, 2) > 0.5 then z = 0 end -- maska już zasłania oczy
		for _, o in self.oczy do
			local h = 0.56 * z
			o.lid.Transparency, o.a.Transparency, o.b.Transparency = if z < 0.03 then 1 else 0, 1, 1
			o.lid.Size = V3(0.50, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.90) * K))
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; w locie wisi pod miednicą
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	local wisi = if scena == "S" then 1 - gladko(LAD - 0.10, LAD, t) * (1 - gladko(14.43, 14.50, t)) elseif scena == "R" then 1 - gladko(KW + 0.16, KW + 0.26, t) * (1 - gladko(OP, OP + 0.05, t)) else 0
	local lustro = if P.STRONA < 0 then gladko(0.12, 0.42, t) * (1 - gladko(2.66, 2.80, t)) else 0 -- kamera z prawej: stopy odwracają się w drugą stronę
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
		local siad = if scena == "S" and not GOL then gladko(US - 0.06, US + 0.04, t) * (1 - gladko(14.34, 14.46, t)) else 0 -- siedzi: płetwy sterczą w górę
		local kat = mix(mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), 52, siad), -ug - 34, lotna)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.glowa = R.Head
	self.pyszczek = R.Head * V3(0, 0.44 * K, -0.98 * K) -- skąd wychodzi rurka i powietrze
	self.czubek = R.Head * V3(0, 1.62 * K, 0) -- tu siada ryba
end
return P
