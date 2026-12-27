--!native
-- Bramkarz „Pumpkin Reaper”: ten sam rudy kot w kapturze kosiarza-ogrodnika (DaneBramkarza.luau, robi go modele/skille/dynia_bramkarz.py). Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy.
-- Pstryka łapą, unosi pnącza z ziemi, odskakuje w bok i prowadzi olbrzyma jak kukiełkę: ten sam zamach kosą, łapa na oczach, gdy kosa grzęźnie, i dwie ręce jak szczęki, które kłapią razem z dynią.
-- Obrona: skacze z radości i głaszcze olbrzyma po policzku, na końcu klepie go, a ten wypluwa piłkę. Gol: siada od wybuchu, a pokrywka z ogonkiem spada mu na głowę jak czapka.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDyni)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local KON, KL = Czas.KON, Czas.KL
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.94, 0, 16, 0, 0, 58, -14, 74, 58, -14, 74, 0, -8, 0 }, -- łapki razem, spod kaptura
	{ 0.40, 2.08, 1.30, 0.96, 2, 14, 3, 3, 64, -16, 70, 52, -12, 80, 5, -4, -4 },
	{ 0.80, 1.92, 1.30, 0.93, -2, 17, -3, -3, 52, -12, 80, 64, -16, 70, -5, -8, 2 },
	{ 1.20, 2.00, 1.30, 0.95, 0, 15, 0, 0, 58, -14, 74, 58, -14, 74, 0, -6, 0 },
	{ 1.60, 2.00, 1.30, 0.92, 0, 14, 0, 4, 40, 10, 90, 30, 30, 60, 0, 2, 4 },
	{ 1.96, 2.00, 1.25, 0.86, -4, 20, 0, 16, 10, 24, 112, 14, 36, 50, -8, 6, -6 }, -- zniża łapę
	{ 2.20, 2.00, 1.25, 0.90, 0, 8, -2, 4, 96, 26, 96, -10, 40, 40, 2, 4, -6 },
	{ 2.38, 2.00, 1.20, 1.10, 4, -6, -4, -10, 152, 22, 40, -26, 44, 30, 8, 8, -10 }, -- łapa w górze
	{ KL, 2.00, 1.20, 1.06, 4, -2, -5, -14, 140, 26, 74, -30, 48, 26, 10, 6, -18 }, -- PSTRYK
	{ 2.54, 2.00, 1.20, 1.14, 4, -8, -5, -14, 160, 26, 22, -30, 50, 24, 10, 10, -14 },
	{ 2.70, 2.00, 1.25, 0.88, 0, 14, 0, 0, 34, 54, 40, 34, 54, 40, 0, 0, -6 }, -- nabiera pnącza w łapy
	{ 2.94, 2.00, 1.25, 1.14, 0, -10, 0, 0, 142, 40, 24, 142, 40, 24, 0, 14, 0 }, -- i unosi je z ziemi
	{ 3.10, 2.00, 1.25, 1.10, 0, -8, 0, 0, 150, 38, 18, 150, 38, 18, 0, 12, -4 },
	{ 3.24, 2.20, 1.60, 0.86, 24, 22, -6, 0, 20, 46, 30, 20, 46, 30, -10, 4, -10 }, -- odskakuje, żeby zrobić miejsce
	{ 3.42, 4.40, 5.60, 1.10, 40, 8, -10, 0, 70, 66, 10, 70, 66, 10, -40, 4, -26 },
	{ 3.60, 6.70, 9.40, 0.70, -20, 26, 0, 0, 30, 40, 50, 30, 40, 50, -10, 4, -14 }, -- ląduje obok bramki
	{ 3.72, 6.75, 9.50, 1.12, -42, -6, 0, 0, 132, 66, 20, 132, 66, 20, -4, 14, 0 }, -- woła olbrzyma
	{ 3.88, 6.75, 9.50, 1.02, -42, 2, 0, -8, 128, 30, 30, 118, 10, 40, -4, 8, -4 },
	{ 4.06, 6.80, 9.50, 1.10, -40, -10, 5, -34, 156, 6, 40, 168, -10, 30, 14, 10, -10 }, -- zamach razem z kosą
	{ 4.20, 6.75, 9.50, 0.98, -46, 8, -2, 6, 112, 20, 10, 112, 14, 10, 0, 2, -14 },
	{ 4.36, 6.60, 9.45, 0.82, -52, 24, -6, 34, 44, 26, 4, 50, 0, 6, -12, 0, -20 }, -- ciach
	{ 4.48, 6.65, 9.45, 0.92, -44, 6, 0, 0, 112, -26, 104, 10, 40, 40, 0, -10, -20 }, -- łapa na oczach: ugrzęzła
	{ 4.62, 6.65, 9.45, 0.90, -44, 8, 2, 0, 114, -26, 106, 10, 40, 40, -4, -12, -20 },
	{ 4.80, 6.75, 9.50, 1.10, -44, -12, 0, 0, 158, 4, 6, 26, 6, 10, -4, 8, -8 }, -- ręce otwarte jak paszcza
	{ KON - 0.06, 6.75, 9.50, 1.12, -46, -10, 0, 0, 162, 4, 4, 22, 6, 6, -4, 8, -10 },
	{ KON + 0.02, 6.60, 9.40, 0.86, -50, 16, 0, 0, 102, -12, 4, 78, -10, 4, -6, -2, -24 }, -- KŁAP
	{ 5.14, 6.60, 9.40, 0.94, -50, 10, 0, 0, 108, -10, 8, 74, -8, 8, -6, 2, -14 },
	{ 5.55, 6.60, 9.40, 0.87, -50, 15, 0, 0, 107, -10, 12, 72, -8, 12, -4, 0, -12 },
	{ 10.30, 6.60, 9.40, 0.87, -50, 15, 0, 0, 107, -10, 12, 72, -8, 12, -4, 0, -12 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.17, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.29, 1.9, 0.8, 2.2, 0, 1, 0 }, { 3.51, 6.1, 0.5, 9.0, -20, 1, 0 }, { 3.58, 6.25, 0.29, 10.15, -36, 0, 0 }, { 10.3, 6.25, 0.29, 10.15, -36, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.17, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.29, 3.4, 0.8, 2.2, 20, 1, 0 }, { 3.51, 7.2, 0.5, 8.7, -20, 1, 0 }, { 3.58, 7.20, 0.29, 8.80, -62, 0, 0 }, { 10.3, 7.20, 0.29, 8.80, -62, 0, 0 } },
}
local SKOKI = { { 3.22, 3.58, 2.3 } }
local WYD = { { 0, 0 }, { 2.30, 0 }, { KL, 0.30 }, { 2.60, 0.10 }, { 2.94, 0.25 }, { 3.14, 0 }, { 4.36, 0.10 }, { 4.44, 0 }, { 4.66, 0 }, { 4.80, 0.30 }, { KON, 0.22 }, { 10.3, 0.22 } } -- o ile wyciągają się ręce
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 6.60, 9.40, 0.88, -50, 12, 0, 0, 96, 0, 24, 90, 0, 24, -4, 2, -20 }, -- szczęki mu się rozchodzą
		{ 10.84, 6.64, 9.44, 0.92, -50, 2, 0, 0, 110, 24, 20, 90, 24, 20, -4, 6, -28 },
		{ 10.98, 6.80, 9.50, 1.10, -46, -16, 0, 0, 120, 60, 10, 120, 60, 10, -2, 6, -30 }, -- odrzut
		{ 11.20, 7.10, 9.80, 1.80, -36, -30, 4, 0, 126, 60, 0, 126, 60, 0, 0, 6, -28 },
		{ 11.46, 6.60, 8.8, 0.74, -26, -20, 0, 0, 66, 58, 10, 66, 58, 10, 0, 2, -22 },
		{ 11.60, 6.60, 8.8, 0.62, -26, -14, 0, 0, 36, 50, 16, 36, 50, 16, 0, -4, -22 }, -- siedzi
		{ 11.80, 6.60, 8.8, 0.62, -24, -10, 0, 0, 20, 50, 40, 20, 50, 40, -20, 22, -16 }, -- patrzy w górę: coś spada
		{ Moje.GLOWA - 0.02, 6.60, 8.8, 0.62, -24, -8, 0, 0, 30, 40, 60, 30, 40, 60, -10, 20, -20 },
		{ Moje.GLOWA + 0.05, 6.60, 8.8, 0.54, -24, 12, 0, 0, 60, 60, 30, 60, 60, 30, 0, -20, -40 }, -- pac: czapka z dyni
		{ 12.22, 6.60, 8.8, 0.63, -24, -4, 0, 0, 20, 44, 20, 20, 44, 20, 0, 2, -30 },
		{ 12.50, 6.60, 8.8, 0.62, -24, -2, 3, 0, 10, 36, 20, 150, 26, 66, 6, 0, -28 }, -- maca, co ma na głowie
		{ 12.78, 6.60, 8.8, 0.62, -24, -2, 3, 0, 10, 36, 20, 156, 22, 70, -6, 4, -28 },
		{ 13.10, 6.60, 8.8, 0.62, -24, -2, -2, 0, 0, 36, 20, 150, 26, 66, 6, 0, -30 },
		{ 13.52, 6.60, 8.8, 0.62, -24, 0, 0, 0, 0, 34, 20, 0, 34, 20, 0, -8, -30 },
		{ 13.74, 6.60, 8.8, 0.60, -24, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, 6.60, 8.8, 0.66, -22, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, 6.80, 9.50, 0.82, -40, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, 6.60, 8.60, 0.88, -120, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- skok do bramki
		{ 14.94, 4.80, 5.40, 1.12, -126, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.88, 6.25, 0.29, 10.15, -36, 0, 0 }, { 11.02, 6.3, 0.8, 10.2, -36, 1, 0 }, { 11.44, 5.6, 0.29, 9.8, -24, 1, 1 }, { 13.86, 5.6, 0.29, 9.8, -24, 1, 1 }, { 14.22, 6.50, 0.29, 10.40, -50, 0, 0 }, { 14.62, 6.50, 0.29, 10.40, -60, 0, 0 },
		{ 14.72, 6.2, 0.7, 8.6, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.88, 7.20, 0.29, 8.80, -62, 0, 0 }, { 11.02, 7.4, 0.8, 9.0, -60, 1, 0 }, { 11.44, 6.8, 0.29, 9.8, -24, 1, 1 }, { 13.86, 6.8, 0.29, 9.8, -24, 1, 1 }, { 14.22, 7.75, 0.29, 9.60, -20, 0, 0 }, { 14.62, 7.75, 0.29, 9.60, -40, 0, 0 },
		{ 14.72, 7.0, 0.7, 8.0, -120, 1, 0 }, { 15.08, 4.8, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.66, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.9, 0.10 }, { 11.05, 0 } })
else
	dodaj(CIALO, {
		{ 10.62, 6.60, 9.40, 0.89, -50, 12, 0, 0, 116, -6, 14, 64, -6, 14, -4, 2, -14 },
		{ 10.88, 6.65, 9.45, 1.10, -50, -8, 0, 0, 158, 4, 6, 24, 6, 8, -4, 8, -18 }, -- szczęki szeroko
		{ 11.01, 6.50, 9.35, 0.78, -50, 22, 0, 0, 98, -14, 2, 82, -12, 2, -4, -4, -26 }, -- KŁAP
		{ 11.18, 6.50, 9.35, 0.92, -46, 10, 3, 6, 100, -12, 6, 80, -10, 6, 8, 2, -14 },
		{ 11.44, 6.50, 9.35, 1.16, -42, -12, 0, 0, 168, 20, 4, 168, 20, 4, -4, 14, -6 },
		{ Czas.LAP, 6.45, 9.30, 0.76, -40, 26, 0, 0, 70, 14, 4, 70, 14, 4, -4, -4, -24 }, -- broda olbrzyma łup o ziemię
		{ 11.86, 6.40, 8.90, 1.12, -30, -8, 0, 0, 160, 40, 6, 160, 40, 6, -4, 12, -4 }, -- hop z radości
		{ Moje.GLASZCZE - 0.06, 6.10, 8.40, 0.88, -30, 10, 0, 0, 60, 80, 20, 0, 40, 60, -6, 4, -8 },
		{ Moje.GLASZCZE + 0.12, 6.00, 8.30, 0.92, -30, 0, 8, 0, 34, 104, 12, -8, 36, 90, 12, 4, -2 }, -- głaszcze po policzku, druga łapa na biodrze
		{ 12.52, 6.00, 8.30, 0.88, -28, 2, 10, 0, 26, 82, 22, -8, 36, 90, 16, 4, 0 },
		{ 12.80, 6.00, 8.30, 0.95, -28, -2, 8, 0, 36, 112, 8, -8, 34, 88, 14, 8, 2 },
		{ 13.08, 6.00, 8.30, 0.88, -28, 2, 10, 0, 26, 82, 22, -8, 36, 90, 10, 4, 0 },
		{ 13.36, 6.00, 8.30, 0.95, -28, -2, 8, 0, 36, 112, 8, -8, 34, 88, 14, 8, 2 },
		{ 13.64, 6.00, 8.30, 0.89, -28, 2, 10, 0, 26, 84, 22, -8, 36, 90, 12, 4, 0 },
		{ 13.90, 6.05, 8.35, 0.94, -40, 0, 2, 0, 50, 60, 50, 0, 36, 60, 4, 4, 0 },
		{ 14.14, 6.20, 8.50, 1.00, -70, -14, 0, -26, 60, 60, 80, 60, 10, 30, 0, 8, -8 }, -- zamach
		{ 14.33, 5.95, 8.30, 0.84, -80, 20, 0, 24, 84, 0, 0, -20, 40, 40, 0, -4, -22 }, -- klepie: wypluj!
		{ 14.50, 6.00, 8.30, 0.90, -76, 14, 0, 14, 70, 8, 14, -10, 40, 30, 0, 4, -10 },
		{ 14.68, 5.70, 8.60, 0.84, -110, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- skok do bramki
		{ 14.94, 4.60, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 11.72, 6.25, 0.29, 10.15, -36, 0, 0 }, { 11.80, 6.1, 0.6, 9.5, -36, 1, 0 }, { 11.98, 5.8, 0.6, 9.0, -36, 1, 0 }, { 12.04, 5.55, 0.29, 8.85, -36, 0, 0 }, { 13.92, 5.55, 0.29, 8.85, -36, 0, 0 }, { 14.02, 5.7, 0.6, 9.1, -60, 0, 0 }, { 14.12, 5.75, 0.29, 9.15, -76, 0, 0 }, { 14.62, 5.75, 0.29, 9.15, -90, 0, 0 },
		{ 14.72, 5.6, 0.7, 8.4, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 11.72, 7.20, 0.29, 8.80, -62, 0, 0 }, { 11.80, 7.0, 0.6, 8.7, -40, 1, 0 }, { 11.98, 6.8, 0.6, 8.4, -20, 1, 0 }, { 12.04, 6.85, 0.29, 8.30, -10, 0, 0 }, { 13.98, 6.85, 0.29, 8.30, -10, 0, 0 }, { 14.08, 6.9, 0.6, 8.1, -40, 0, 0 }, { 14.18, 6.90, 0.29, 7.95, -64, 0, 0 }, { 14.62, 6.90, 0.29, 7.95, -70, 0, 0 },
		{ 14.72, 6.5, 0.7, 7.8, -120, 1, 0 }, { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 11.76, 12.02, 1.2 }, { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.7, 0.22 }, { 10.88, 0.3 }, { 11.2, 0.22 }, { 11.5, 0.1 }, { 12.00, 0.1 }, { 12.26, 0.35 }, { 13.7, 0.35 }, { 13.9, 0 }, { 14.16, 0 }, { 14.33, 0.50 }, { 14.44, 0.4 }, { 14.60, 0 } })
end

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(74, 30, 80), 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		s.rekawy[i] = p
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

-- cała poza w chwili t (bez ruszania części)
function P:_poza(t)
	t %= Czas.D
	local k = {}
	for i = 2, 17 do k[i] = klucze(CIALO, t, i) end
	local tr, tg = P.trzes(t)
	k[8] += 26 * tr
	k[15] += 21 * tr + 27 * tg
	k[7] += 5 * tg
	if t > KON + 0.3 and t < PCHA - 0.1 then -- ręce drżą razem ze szczękami dyni
		local d = gladko(KON + 0.3, KON + 0.6, t) * (1 - gladko(PCHA - 0.3, PCHA - 0.1, t))
		k[9] += 2.2 * d * sin(t * 43)
		k[12] += 2.2 * d * sin(t * 39 + 1)
		k[6] += 1.6 * d * sin(t * 5.3)
	end
	local K, ox, oz, O = self.k, self.baza.XVector, self.baza.ZVector, self.baza.Position
	local sk = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		sk += s[3] * 4 * x * (1 - x)
	end
	local W = 2 * math.pi / Czas.D
	local od = sin(t * W * 9) * 0.02
	local alfa = rad(k[5])
	local przod = oz * cos(alfa) + ox * sin(alfa)
	local R = {}
	R.LowerTorso = CFrame.lookAlong(O + ox * k[2] + oz * k[3] + V3(0, k[4] + sk + od, 0), przod) * CFrame.Angles(0, 0, rad(k[7])) * CFrame.Angles(rad(-k[6] * 0.35), 0, 0)
	R.UpperTorso = R.LowerTorso * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[6] * 0.75), rad(k[8]), 0)
	R.Head = R.UpperTorso * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-k[8] * 0.8 + k[15]), 0) * CFrame.Angles(rad(k[6] * 0.85 + k[16]), 0, 0)
	local wyd = klucze(WYD, t, 2)
	self:_reka(R, "Right", k[9], k[10], k[11], wyd)
	self:_reka(R, "Left", k[12], k[13], k[14], wyd)
	return R, k, przod, sk, wyd
end
function P:ustaw(t)
	t %= Czas.D
	local K = self.k
	local R, k, przod, sk, wyd = self:_poza(t)
	for i, n in { "Right", "Left" } do
		local a, b, p = R[n .. "UpperArm"].Position, R[n .. "Hand"].Position, self.rekawy[i]
		p.Transparency = if wyd < 0.05 then 1 else 0
		if wyd >= 0.05 then
			p.Size = V3(0.34 * K, (b - a).Magnitude, 0.34 * K)
			local y = (a - b).Unit
			p.CFrame = CFrame.fromMatrix((a + b) / 2, y:Cross(R.UpperTorso.LookVector).Unit, y)
		end
	end
	self.glowaCF, self.tulowCF, self.piescCF = R.Head, R.UpperTorso, R.RightHand
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: radość po obronie; pod pokrywką i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.GLOWA - 0.02, Moje.GLOWA + 0.03, t) * (1 - gladko(12.38, 12.48, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = if Czas.GOL then max(mokro, 0.42 * gladko(12.36, 12.48, t) * (1 - gladko(15.0, 15.2, t))) else gladko(11.78, 11.90, t) * (1 - gladko(13.84, 13.94, t))
		z = max(z, if math.abs(t - 0.78) < 0.07 or math.abs(t - 15.85) < 0.07 then 0.5 else 0)
		for _, o in self.oczy do
			local h = 0.52 * z
			for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
			o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
			o.lid.CFrame = R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K)
			local st = if o.x > 0 then 1 else -1
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				if mokro > 0.5 then -- „> <”: dwie kreski schodzą się przy nosie
					p.CFrame = R.Head * CF(V3(o.x + 0.02 * st, 0.90 + zn * 0.062, -0.852) * K) * CFrame.Angles(0, 0, rad(st * zn * 27))
				else
					p.CFrame = R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.56 - 0.01, -0.852) * K) * CFrame.Angles(0, 0, rad(-zn * 32 * gladko(0.75, 1, z)))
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
		local A = CFrame.lookAlong(st, oz * cos(as) + ox * sin(as)) * CFrame.Angles(rad(-26 * min(1, sk * 1.4 + 1.6 * max(0, klucze(tor, t, 3) - 0.29) * (1 - wol))), 0, 0)
		local y = (kol - st).Unit
		local look = mied.LookVector:Lerp(mied.UpVector, siad)
		local x = look:Cross(y)
		local B = if x.Magnitude > 0.05 then CFrame.fromMatrix(st, x.Unit, y) else A
		R[n .. "Foot"] = A:Lerp(B, wol)
	end
	self:_poloz(R)
end
return P
