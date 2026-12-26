--!native
-- Bramkarz „Neon Ronin”: ten sam rudy kot w pancerzu ronina (DaneBramkarza.luau, robi go modele/skille/ronin_bramkarz.py). Kości, nogi i portret bierze z Kot.luau, ma własne pozy.
-- Wychodzi przed bramkę, powoli dobywa miecza, zastyga i jednym susem przecina drogę piłki. Obrona: chowa miecz z kliknięciem, piłka w klatce zawisa mu nad łapą.
-- Gol: klinga pęka, siła piłki okręca go w powietrzu, siada na pupie i patrzy na samą rękojeść.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
-- Ręce idą za mieczem (MIECZ), a nie odwrotnie: `_siega` ustawia ramię i łokieć tak, żeby dłoń trafiła w rękojeść.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Dane, DaneM = require(script.Parent.DaneBramkarza), require(script.Parent.DaneMieczy)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasRonina)
local Tempo = require(script.Parent.Tempo)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad, max, min, acos, sqrt = math.sin, math.cos, math.rad, math.max, math.min, math.acos, math.sqrt
local KON, KL, CIECIE = Czas.KON, Czas.KL, Moje.CIECIE
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	{ 0.55, 2.16, 1.30, 0.94, 2, 12, 4, 2, 26, 46, 34, 18, 42, 40, 3, 4, 0 },
	{ 1.00, 1.84, 1.30, 0.98, -2, 10, -4, -2, 18, 42, 40, 26, 46, 34, -3, 4, 0 },
	{ 1.40, 2.00, 1.30, 0.98, 0, 6, 0, 0, 20, 40, 40, 20, 40, 40, 0, 6, 0 },
	{ 1.78, 2.00, 1.30, 0.82, -6, 16, 0, 16, 30, 20, 50, 20, 40, 40, 0, -6, -10 }, -- łapa na rękojeści
	{ 2.12, 1.00, 2.40, 0.98, -20, 12, 0, 16, 30, 20, 50, 20, 40, 40, 4, -2, -8 }, -- wychodzi przed bramkę
	{ KL, -0.40, 3.50, 0.76, 0, 22, 0, 22, 30, 20, 50, 20, 40, 40, 0, -8, -16 }, -- TUPNIĘCIE, klinga pokazuje pierwszy błysk
	{ 2.66, -0.40, 3.50, 0.78, 0, 20, 0, 22, 30, 20, 50, 20, 40, 40, 0, -6, -14 },
	{ 3.36, -0.40, 3.50, 0.72, 0, 18, 0, 2, 30, 20, 50, 20, 40, 40, 0, -2, -10 }, -- powoli dobywa miecza
	{ 3.54, -0.40, 3.50, 0.84, 6, 8, 0, -26, 30, 20, 50, 30, 60, 20, 0, 4, -6 }, -- klinga na całą długość
	{ 3.82, -0.40, 3.50, 0.80, 6, 10, 0, -24, 30, 20, 50, 40, 50, 20, 0, 2, -6 },
	{ 4.22, -0.40, 3.50, 0.74, 10, 10, 0, -26, 30, 20, 50, 84, 14, 8, 0, 0, -8 }, -- miecz nad ramieniem, lewa łapa mierzy w piłkę
	{ 4.68, -0.40, 3.50, 0.74, 10, 10, 0, -26, 30, 20, 50, 84, 14, 8, 0, 0, -8 }, -- CISZA
	{ CIECIE, -0.55, 3.40, 0.62, 22, 22, 0, -34, 30, 20, 50, 60, 20, 20, 0, -4, -20 },
	{ CIECIE + 0.11, 5.30, 9.10, 0.66, 50, 34, 0, 26, 30, 20, 50, -40, 34, 20, 0, -8, -30 }, -- po cięciu: nisko, bokiem do piłki
	{ 5.02, 5.55, 9.35, 0.62, 46, 32, 0, 28, 30, 20, 50, -46, 34, 20, 0, -10, -24 },
	{ 5.16, 5.55, 9.35, 0.66, 40, 28, 0, 24, 30, 20, 50, -40, 34, 20, -10, -6, -14 },
	{ 5.52, 5.40, 9.30, 0.88, -58, 14, 0, 0, 60, 10, 40, 60, 10, 40, -14, 0, -12 }, -- odwraca się i trzyma siatkę mieczem
	{ 10.30, 5.40, 9.30, 0.88, -58, 14, 0, 0, 60, 10, 40, 60, 10, 40, -14, 0, -12 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 2.12, 1.22, 0.29, 1.55, -22, 0, 0 }, { 2.28, -0.20, 0.72, 3.0, -20, 0, 0 }, { KL, -1.42, 0.29, 4.00, -34, 0, 0 }, { CIECIE, -1.42, 0.29, 4.00, -34, 0, 0 },
		{ CIECIE + 0.04, 0.6, 0.6, 4.8, 40, 1, 0 }, { CIECIE + 0.09, 4.20, 0.5, 8.2, 50, 1, 0 }, { CIECIE + 0.13, 6.15, 0.29, 9.80, 54, 0, 0 }, { 5.18, 6.15, 0.29, 9.80, 54, 0, 0 }, { 5.32, 5.60, 0.62, 10.0, 0, 0, 0 }, { 5.46, 5.15, 0.29, 10.15, -40, 0, 0 }, { 10.3, 5.15, 0.29, 10.15, -40, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 1.86, 2.78, 0.29, 1.45, 22, 0, 0 }, { 2.02, 1.70, 0.72, 2.2, 10, 0, 0 }, { 2.18, 0.72, 0.29, 2.90, 26, 0, 0 }, { CIECIE, 0.72, 0.29, 2.90, 26, 0, 0 },
		{ CIECIE + 0.04, 1.8, 0.5, 4.2, 40, 1, 0 }, { CIECIE + 0.09, 3.80, 0.5, 7.6, 50, 1, 0 }, { CIECIE + 0.14, 4.15, 0.29, 8.15, 30, 0, 0 }, { 5.30, 4.15, 0.29, 8.15, 30, 0, 0 }, { 5.42, 5.20, 0.62, 8.3, -20, 0, 0 }, { 5.54, 5.95, 0.29, 8.70, -68, 0, 0 }, { 10.3, 5.95, 0.29, 8.70, -68, 0, 0 } },
}
local SKOKI = { { CIECIE + 0.01, CIECIE + 0.12, 0.5 } }
local WYD = { { 0, 0 }, { 10.3, 0 } } -- o ile wyciągają się ręce, gdy nie trzymają miecza
-- MIECZ: czas; ile wysunięty z pochwy (study); wolny 0–1 (0 w pochwie, 1 w łapie); rękojeść względem bioder (kot w prawo, w górę, w przód); klinga: kierunek w bok (dodatni: w prawo kota), w górę, obrót; długość klingi; prawa i lewa łapa na mieczu 0–1
local MIECZ = {
	{ 0.00, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
	{ 1.42, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
	{ 1.78, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 1, 1 },
	{ 2.36, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 1, 1 },
	{ KL, 0.34, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 1, 1 },
	{ 2.70, 0.40, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 1, 1 },
	{ 3.36, 1.55, 0, 0.5, 0.6, 1.3, 20, 5, 0, 1.6, 1, 1 },
	{ Moje.BLYSNIE, 1.70, 0.10, 0.6, 0.6, 1.3, 40, 5, 0, 1.8, 1, 0.8 },
	{ 3.56, 1.70, 1, 0.95, 0.55, 1.15, 78, 4, 0, 4.7, 1, 0 },
	{ 3.80, 1.70, 1, 0.95, 0.58, 1.15, 76, 6, 0, 4.4, 1, 0 },
	{ 4.22, 1.70, 1, 1.35, 1.45, 0.55, 60, 72, 0, 4.4, 1, 0 },
	{ 4.68, 1.70, 1, 1.35, 1.45, 0.55, 60, 72, 0, 4.4, 1, 0 },
	{ CIECIE, 1.70, 1, 1.45, 1.55, 0.25, 70, 84, 0, 4.4, 1, 0 },
	{ CIECIE + 0.05, 1.70, 1, 0.9, 0.7, 1.2, 40, 6, 0, 5.0, 1, 0 },
	{ CIECIE + 0.11, 1.70, 1, -0.35, 0.45, 1.35, -52, 4, 0, 5.0, 1, 0 },
	{ 5.16, 1.70, 1, -0.40, 0.42, 1.35, -56, 3, 0, 4.4, 1, 0 },
	{ 5.52, 1.70, 1, 0.15, 0.62, 1.30, 34, 14, 0, 4.4, 1, 1 },
	{ 10.30, 1.70, 1, 0.15, 0.62, 1.30, 34, 14, 0, 4.4, 1, 1 },
}
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 5.40, 9.30, 0.80, -62, 20, 0, 0, 60, 10, 40, 60, 10, 40, -14, 2, -20 }, -- miecz ledwo trzyma
		{ 10.90, 5.55, 9.40, 0.78, -58, 6, 0, 0, 60, 10, 40, 60, 10, 40, -14, 8, -30 },
		{ 11.10, 5.75, 9.55, 1.00, 40, -14, 0, 0, 120, 60, 10, 120, 70, 10, 0, 8, -34 }, -- okręca się w powietrzu
		{ 11.40, 5.95, 9.75, 1.00, 215, -8, 0, 0, 80, 80, 10, 150, 60, 10, 0, 8, -30 },
		{ Moje.LADUJE, 6.00, 9.85, 0.72, 332, -20, 0, 0, 66, 50, 10, 66, 58, 10, 0, -4, -20 }, -- pac
		{ 11.86, 6.00, 9.85, 0.62, 336, -12, 0, 0, 40, 30, 30, 0, 40, 20, 0, -8, -26 },
		{ 12.16, 6.00, 9.85, 0.62, 336, 2, 0, 0, 40, 30, 30, -26, 34, 10, 8, -10, -24 }, -- siedzi i patrzy na rękojeść
		{ 13.50, 6.00, 9.85, 0.62, 336, 4, 0, 0, 40, 30, 30, -26, 34, 10, 8, -12, -26 },
		{ 13.76, 6.00, 9.85, 0.64, 336, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, 6.00, 9.85, 0.66, 338, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, 5.90, 9.70, 0.82, 320, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, 5.20, 8.60, 0.88, 240, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- skok do bramki
		{ 14.94, 4.80, 5.40, 1.12, 234, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, 250, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, 280, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, 330, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 360, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 360, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.92, 5.15, 0.29, 10.15, -40, 0, 0 }, { 11.02, 5.20, 0.8, 10.0, -40, 1, 0 }, { 11.58, 5.20, 0.5, 10.6, -24, 1, 0 }, { 11.70, 5.00, 0.29, 10.9, -24, 1, 1 }, { 13.86, 5.00, 0.29, 10.9, -24, 1, 1 }, { 14.22, 5.15, 0.29, 10.10, -50, 0, 0 }, { 14.62, 5.15, 0.29, 10.10, -60, 0, 0 },
		{ 14.72, 4.80, 0.7, 8.6, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.92, 5.95, 0.29, 8.70, -68, 0, 0 }, { 11.02, 6.00, 0.8, 9.0, -60, 1, 0 }, { 11.58, 6.40, 0.5, 10.6, -24, 1, 0 }, { 11.70, 6.20, 0.29, 10.9, -24, 1, 1 }, { 13.86, 6.20, 0.29, 10.9, -24, 1, 1 }, { 14.22, 6.40, 0.29, 9.40, -20, 0, 0 }, { 14.62, 6.40, 0.29, 9.40, -40, 0, 0 },
		{ 14.72, 5.60, 0.7, 8.0, -120, 1, 0 }, { 15.08, 4.8, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 10.96, 11.68, 3.0 }, { 14.66, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(MIECZ, {
		{ 10.88, 1.70, 1, 0.35, 0.95, 0.95, 40, 58, 0, 4.4, 1, 1 }, -- siła piłki odpycha klingę
		{ PCHA, 1.70, 1, 0.35, 1.0, 0.90, 40, 64, 0, 4.4, 1, 1 },
		{ PCHA + 0.02, 1.70, 1, 0.35, 1.0, 0.90, 40, 66, 0, 0, 1, 0.9 }, -- klinga pęka: zostaje sama rękojeść
		{ 11.10, 1.70, 1, 1.4, 1.3, 0.6, 60, 60, 0, 0, 1, 0 },
		{ Moje.LADUJE, 1.70, 1, 1.0, 0.7, 1.0, 30, 60, 0, 0, 1, 0 },
		{ 12.06, 1.70, 1, 0.55, 0.95, 1.25, 10, 80, 0, 0, 1, 0 }, -- trzyma ją przed nosem
		{ 13.60, 1.70, 1, 0.55, 0.92, 1.25, 10, 80, 0, 0, 1, 0 },
		{ 14.02, 1.70, 1, 0.3, 0.4, 1.1, -20, 10, 0, 0, 1, 0 },
		{ 14.36, 0.10, 0, 0.9, 0.5, 1.1, 75, 5, 0, 0, 1, 0 }, -- chowa rękojeść
		{ 14.50, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 0, 1, 0 },
		{ 14.72, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
		{ 16.00, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
	})
else
	dodaj(CIALO, {
		{ 10.50, 5.40, 9.30, 0.90, -58, 8, 0, 0, 60, 10, 40, 60, 10, 40, -12, 2, -10 },
		{ 10.68, 5.80, 9.30, 0.98, -52, 0, 0, -22, 60, 10, 40, 40, 30, 40, -8, 4, -6 }, -- strzepuje klingę w bok
		{ 10.86, 5.90, 9.30, 0.84, -42, 12, 0, 14, 60, 10, 40, 40, 30, 40, -6, -6, -8 }, -- chowa ją
		{ PCHA, 5.90, 9.30, 0.70, -38, 20, 0, 22, 60, 10, 40, 40, 30, 40, -6, -10, -16 }, -- KLIK
		{ 11.24, 5.90, 9.30, 0.74, -36, 18, 0, 20, 40, 20, 50, 30, 30, 40, -6, -8, -10 },
		{ 11.62, 5.35, 9.30, 1.04, -30, -4, 0, 0, 120, 40, 20, -10, 34, 50, -4, 14, -4 }, -- patrzy na piłkę w górze
		{ 11.84, 5.40, 9.35, 1.02, -24, -4, 0, -2, 112, 70, 18, -14, 36, 54, 14, 14, 0 },
		{ Moje.LAPA, 5.40, 9.35, 0.94, -16, 0, 0, 4, 112, 84, 14, -20, 34, 62, 16, 8, -4 }, -- klatka z piłką zawisa nad łapą
		{ 12.18, 5.40, 9.35, 0.90, -12, 2, 0, 6, 106, 86, 18, -20, 34, 64, 18, 6, 0 },
		{ 12.55, 5.40, 9.35, 1.02, -8, -2, 3, 6, 114, 84, 14, -22, 34, 66, 18, 9, 2 },
		{ 12.95, 5.40, 9.35, 0.95, -6, 0, -3, 6, 107, 86, 17, -22, 34, 66, 10, 6, 0 },
		{ 13.35, 5.40, 9.35, 1.02, -6, -2, 3, 6, 115, 84, 13, -22, 34, 66, 16, 9, 2 },
		{ 13.75, 5.40, 9.35, 0.95, -6, 0, 0, 0, 108, 74, 26, 10, 30, 40, 6, 6, 0 },
		{ 14.10, 5.40, 9.20, 0.94, -8, -14, 0, -16, 124, 20, 78, 60, 20, 30, 0, 8, 0 }, -- zamach
		{ 14.35, 5.30, 9.60, 1.04, -10, 14, 0, 16, 106, -2, 6, -20, 40, 30, 0, 2, -8 }, -- pcha piłkę do strzelca
		{ 14.54, 5.25, 9.65, 0.92, -14, 20, 0, 12, 60, 4, 10, -20, 40, 30, 0, 4, -2 },
		{ 14.68, 5.00, 9.10, 0.84, -80, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- skok do bramki
		{ 14.94, 4.80, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.50, 5.15, 0.29, 10.15, -40, 0, 0 }, { 10.58, 5.40, 0.52, 10.15, -40, 0, 0 }, { 10.66, 5.65, 0.29, 10.15, -40, 0, 0 }, { 11.64, 5.65, 0.29, 10.15, -40, 0, 0 }, { 11.78, 4.85, 0.55, 9.90, -30, 0, 0 }, { 11.92, 4.62, 0.29, 9.60, -20, 0, 0 }, { 14.62, 4.62, 0.29, 9.60, -20, 0, 0 },
		{ 14.72, 4.60, 0.7, 9.0, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.62, 5.95, 0.29, 8.70, -68, 0, 0 }, { 10.71, 6.20, 0.52, 8.70, -68, 0, 0 }, { 10.80, 6.45, 0.29, 8.70, -68, 0, 0 }, { 11.76, 6.45, 0.29, 8.70, -68, 0, 0 }, { 11.90, 6.10, 0.55, 9.10, -30, 0, 0 }, { 12.04, 6.18, 0.29, 9.45, 20, 0, 0 }, { 14.62, 6.18, 0.29, 9.45, 20, 0, 0 },
		{ 14.72, 5.50, 0.7, 8.4, -120, 1, 0 }, { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 11.56, 0 }, { 11.90, 0.45 }, { 14.0, 0.45 }, { 14.35, 0.60 }, { 14.56, 0 } })
	dodaj(MIECZ, {
		{ 10.50, 1.70, 1, 0.30, 0.75, 1.20, 36, 20, 0, 4.4, 1, 1 },
		{ 10.68, 1.70, 1, 1.25, 0.60, 1.00, 74, -10, 0, 4.4, 1, 0.1 },
		{ 10.84, 1.60, 0.55, 0.5, 0.6, 1.3, 20, 5, 0, 2.4, 1, 0.8 },
		{ 10.90, 1.30, 0, 0.5, 0.6, 1.3, 20, 5, 0, 1.6, 1, 1 },
		{ PCHA, 0, 0, 0.5, 0.6, 1.3, 20, 5, 0, 1.5, 1, 1 }, -- KLIK
		{ 11.24, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 1, 1 },
		{ 11.52, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
		{ 16.00, 0, 0, 0.9, 0.5, 1.1, 75, 5, 0, 1.5, 0, 0 },
	})
end
local WYLOT, POCHWA = V3(-0.92, 0.23, -0.10), V3(-0.267, -0.242, 0.933).Unit -- wylot pochwy od stawu miednicy i jej kierunek (te same liczby ma ronin_bramkarz.py)
local TSUBA, DL_KLINGI = 0.42, 3.36 -- od środka chwytu do osłony i długość klingi w danych

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	if wzor then return s end -- portret na planszy: bez miecza
	for i = 1, 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(140, 30, 88), 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		s.rekawy[i] = p
	end
	for _, n in { "Chwyt", "Klinga" } do
		local m = Mix.czesc(DaneM, n):Clone()
		m.Name, m.Size, m.Parent = "Katana" .. n, m.Size * DaneM.katana * (if n == "Klinga" then V3(1.7, 1.45, 1) else V3(1.25, 1.25, 1)), dom -- grubsza niż w danych, żeby było ją widać z daleka
		s["m" .. n], s["b" .. n] = m, m.Size
	end
	return s
end
-- otrzepuje się jak kot: szybki skręt barków, głowa goni z opóźnieniem; −1…1 i siła 0–1
local OT = Czas.OTRZ or 1e3
function P.trzes(t)
	local e = gladko(OT, OT + 0.14, t) * (1 - gladko(OT + 0.66, OT + 0.95, t))
	if e <= 0 then return 0, 0, 0 end
	local w = 2 * math.pi * 5.4 * (t - OT)
	return e * sin(w), e * sin(w - 0.9), e
end
function P:ustaw_miejsce(cf) self.baza = cf end -- X: w prawo na ekranie, Z: ku strzelcowi

local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local function pchniecie(t) -- 0–1: piłka napiera, ronin się ugina
	if t <= KON or t >= Czas.PEK then return 0 end
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.20, s + 0.04, t) * (1 - gladko(s + 0.12, s + 0.46, t))) end
	return w
end
P.pchniecie = pchniecie

-- dłoń (środek łapy) idzie do punktu `cel` z siłą x: ramię celuje, łokieć się zgina, a gdy brakuje, ręka się wydłuża
function P:_siega(R, n, cel, x)
	if x <= 0 then return 0 end
	local K = self.k
	local stare = R[n .. "Hand"] * V3(0, -0.33 * K, 0)
	cel = stare:Lerp(cel, x)
	local bark = (R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm")).Position
	local d = cel - bark
	local dl, L1, L2 = max(0.2, d.Magnitude), 0.28 * K, 0.69 * K
	local y = -d.Unit
	local bok = R.UpperTorso.RightVector
	bok = (bok - y * bok:Dot(y)).Unit
	local baza = CFrame.fromMatrix(bark, bok, y)
	local wyd, a, b = 0, 0, 0
	if dl >= L1 + L2 then
		wyd = (dl - L1 - L2) / K
	else
		dl = max(dl, L2 - L1 + 0.02)
		b = math.pi - acos(math.clamp((L1 * L1 + L2 * L2 - dl * dl) / (2 * L1 * L2), -1, 1))
		a = acos(math.clamp((L1 * L1 + dl * dl - L2 * L2) / (2 * L1 * dl), -1, 1))
	end
	R[n .. "UpperArm"] = baza * KAT(-a, 0, 0)
	R[n .. "LowerArm"] = R[n .. "UpperArm"] * CF(0, -0.45 * wyd * K, 0) * CF(0, -L1, 0) * KAT(b, 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.55 * wyd * K - 0.36 * K, 0)
	return wyd
end

-- cała poza w chwili t (bez ruszania części)
function P:_poza(t)
	t %= Czas.D
	local k, mc = {}, {}
	for i = 2, 17 do k[i] = klucze(CIALO, t, i) end
	for i = 2, 12 do mc[i] = klucze(MIECZ, t, i) end
	local tr, tg = P.trzes(t)
	k[8] += 26 * tr
	k[15] += 21 * tr + 27 * tg
	k[7] += 5 * tg
	local p = pchniecie(t)
	local trz = gladko(5.5, 6.0, t) * (1 - gladko(PCHA - 0.5, PCHA - 0.3, t))
	if trz > 0 then -- trzyma klingę obiema łapami: drży, a przy naporze ugina się i odchyla
		local g = Tempo.gra(t)
		k[4] += 0.03 * trz * sin(3.1 * g) - 0.12 * p
		k[6] += 1.6 * trz * sin(3.1 * g + 1) - 12 * p
		k[8] += 2.5 * trz * sin(2.3 * g)
		k[17] -= 14 * p
		mc[8] += trz * (2.0 * sin(3.7 * g) + 1.0 * sin(t * 43)) + 24 * p
		mc[7] += trz * 1.2 * sin(t * 37)
		mc[5] += 0.16 * p
	end
	local K, ox, oz, O = self.k, self.baza.XVector, self.baza.ZVector, self.baza.Position
	local sk = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		sk += s[3] * 4 * x * (1 - x)
	end
	local W = 2 * math.pi / Czas.D
	local od = sin(t * W * 9) * 0.02 * (1 - gladko(Moje.CISZA - 0.1, Moje.CISZA, t) * (1 - gladko(KON, KON + 0.4, t)))
	local alfa = rad(k[5])
	local przod = oz * cos(alfa) + ox * sin(alfa)
	local R = {}
	local mied = CFrame.lookAlong(O + ox * k[2] + oz * k[3] + V3(0, k[4] + sk + od, 0), przod) * KAT(0, 0, rad(k[7])) * KAT(rad(-k[6] * 0.35), 0, 0)
	R.LowerTorso = mied
	R.UpperTorso = mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[6] * 0.75), rad(k[8]), 0)
	R.Head = R.UpperTorso * self:_od("UpperTorso", "Head") * KAT(0, rad(-k[8] * 0.8 + k[15]), 0) * KAT(rad(k[6] * 0.85 + k[16]), 0, 0)
	local wyd = klucze(WYD, t, 2)
	self:_reka(R, "Right", k[9], k[10], k[11], wyd)
	self:_reka(R, "Left", k[12], k[13], k[14], wyd)
	-- miecz: w pochwie jedzie po jej osi, potem prowadzą go klucze
	local wolny = mc[3]
	local kier = mied:VectorToWorldSpace(POCHWA)
	local wP = CFrame.lookAlong(mied * (WYLOT * K) - kier * (TSUBA + mc[2]), kier, mied.UpVector)
	local fr = CFrame.lookAlong(mied.Position, przod)
	local a, h = rad(mc[7]), rad(mc[8])
	local miecz = CFrame.lookAlong(fr * (V3(mc[4], mc[5], -mc[6]) * K), fr:VectorToWorldSpace(V3(sin(a) * cos(h), sin(h), -cos(a) * cos(h))), fr:VectorToWorldSpace(V3(-sin(a) * sin(h), cos(h), cos(a) * sin(h)))) * KAT(0, 0, rad(mc[9]))
	miecz = if wolny <= 0 then wP elseif wolny >= 1 then miecz else wP:Lerp(miecz, wolny)
	local w1 = self:_siega(R, "Right", miecz.Position, mc[11])
	local w2 = self:_siega(R, "Left", (mied * (V3(-0.92, 0.10, -0.42) * K)):Lerp(miecz * V3(0, 0, 0.62), wolny), mc[12])
	return R, k, przod, sk, { max(wyd * (1 - mc[11]), w1), max(wyd * (1 - mc[12]), w2) }, miecz, mix(mc[2], mc[10], wolny)
end
-- środek piłki, która wisi w klatce nad prawą łapą
function P:pilka(t)
	local R = self:_poza(t)
	local r = R.RightHand
	return r.Position - r.YVector * (0.30 * self.k) + V3(0, 1.72 + 0.10 * sin(5.2 * (t - Moje.LAPA)) * gladko(Moje.LAPA, Moje.LAPA + 0.5, t) * (1 - gladko(Czas.RZUT - 0.4, Czas.RZUT, t)), 0)
end

-- rysuje się sztywno, jak cała obrona: po cięciu stoi tak daleko od bramki, że przy strzale z drugiego końca boiska rozciągnięta droga odklejała mu powieki
function P:ustaw(t) L.naBoisku(function() self:_ustaw(t) end) end
function P:_ustaw(t)
	t %= Czas.D
	local K = self.k
	local R, k, przod, sk, wyd, miecz, dl = self:_poza(t)
	for i, n in { "Right", "Left" } do
		local a, b, p = R[n .. "UpperArm"].Position, R[n .. "Hand"].Position, self.rekawy[i]
		p.Transparency = if wyd[i] < 0.05 then 1 else 0
		if wyd[i] >= 0.05 then
			p.Size = V3(0.36 * K, (b - a).Magnitude, 0.36 * K)
			local y = (a - b).Unit
			p.CFrame = L.W(CFrame.fromMatrix((a + b) / 2, y:Cross(R.UpperTorso.LookVector).Unit, y))
		end
	end
	if Czas.GOL then -- sama rękojeść próbuje się jeszcze zapalić
		for _, s in { 12.30, 12.72 } do dl += 0.8 * gladko(s, s + 0.07, t) * (1 - gladko(s + 0.09, s + 0.26, t)) end
	end
	self.mChwyt.CFrame = L.W(miecz)
	self.mKlinga.Transparency = if dl < 0.06 then 1 else 0
	if dl >= 0.06 then
		self.mKlinga.Size = self.bKlinga * V3(1, 1, dl / DL_KLINGI)
		self.mKlinga.CFrame = L.W(miecz * CF(0, 0, -TSUBA - 0.03))
	end
	self.glowaCF, self.tulowCF, self.miecz, self.klinga = R.Head, R.UpperTorso, miecz, dl
	self.dlon = R.RightHand * V3(0, -0.42 * K, 0)
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: w ciszy i po cięciu półprzymknięte, radość po obronie, po upadku zaciśnięte, potem zawiedzione
		local mokro = if Czas.GOL then gladko(Moje.LADUJE - 0.05, Moje.LADUJE, t) * (1 - gladko(12.02, 12.12, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = 0.44 * gladko(CIECIE + 0.02, CIECIE + 0.08, t) * (1 - gladko(5.14, 5.24, t)) + 0.36 * gladko(Moje.CISZA, Moje.CISZA + 0.12, t) * (1 - gladko(CIECIE, CIECIE + 0.03, t))
		z = max(z, if Czas.GOL then max(mokro, 0.42 * gladko(12.02, 12.12, t) * (1 - gladko(15.0, 15.2, t))) else gladko(12.08, 12.22, t) * (1 - gladko(13.90, 14.02, t)))
		z = max(z, if math.abs(t - 0.78) < 0.07 or math.abs(t - 15.85) < 0.07 then 0.5 else 0)
		for _, o in self.oczy do
			local h = 0.52 * z
			for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
			o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K))
			local st = if o.x > 0 then 1 else -1
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				if mokro > 0.5 then -- „> <”: dwie kreski schodzą się przy nosie
					p.CFrame = L.W(R.Head * CF(V3(o.x + 0.02 * st, 0.90 + zn * 0.062, -0.852) * K) * KAT(0, 0, rad(st * zn * 27)))
				else
					p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.56 - 0.01, -0.852) * K) * KAT(0, 0, rad(-zn * 32 * gladko(0.75, 1, z))))
				end
			end
		end
	end
	local ox, oz, O = self.baza.XVector, self.baza.ZVector, self.baza.Position
	local mied = R.LowerTorso
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = STOPY[i]
		local wol, siad = klucze(tor, t, 6), klucze(tor, t, 7)
		local plan = O + ox * klucze(tor, t, 2) + oz * klucze(tor, t, 4) + V3(0, klucze(tor, t, 3) + sk * 0.95, 0)
		local wisi = mied * (V3(0.33 * z, -0.47 - 0.05 * z, 0.10 + 0.12 * z) * K):Lerp(V3(0.40 * z, -0.06, -0.52) * K, siad)
		local st, kol = self:_noga(R, n, plan:Lerp(wisi, wol))
		local as = rad(klucze(tor, t, 5))
		local A = CFrame.lookAlong(st, oz * cos(as) + ox * sin(as)) * KAT(rad(-26 * min(1, sk * 1.4 + 1.6 * max(0, klucze(tor, t, 3) - 0.29) * (1 - wol))), 0, 0)
		local y = (kol - st).Unit
		local look = mied.LookVector:Lerp(mied.UpVector, siad)
		local x = look:Cross(y)
		local B = if x.Magnitude > 0.05 then CFrame.fromMatrix(st, x.Unit, y) else A
		R[n .. "Foot"] = A:Lerp(B, wol)
	end
	self:_poloz(R)
end
return P
