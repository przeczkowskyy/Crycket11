--!native
-- Bramkarz „Avalanche Yeti”: ten sam rudy kot w stroju ratownika z lodowca (DaneBramkarza.luau, robi go modele/skille/lawina_bramkarz.py). Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy.
-- Chucha w łapy, uderza nimi w murawę, odskakuje w bok i kieruje yeti: ryczy razem z nim i razem z nim klaszcze. Obrona: opiera się o bryłę lodu z piłką, na końcu rozbija ją pięścią.
-- Gol: siada od wybuchu, a resztka lawiny przysypuje go po szyję; potem się otrzepuje.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasLawiny)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local KON, KL = Czas.KON, Czas.KL
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	{ 0.50, 2.24, 1.30, 0.93, 2, 14, 5, 2, 30, 50, 28, 18, 44, 40, 3, 4, 0 },
	{ 0.95, 1.76, 1.30, 0.98, -2, 12, -5, -2, 18, 44, 40, 30, 50, 28, -3, 4, 0 },
	{ 1.28, 2.00, 1.30, 0.94, 0, 16, 0, 0, 74, -16, 78, 74, -16, 78, 0, -6, -6 }, -- chucha w łapy
	{ 1.44, 2.00, 1.30, 0.97, 0, 13, 0, 5, 82, -18, 70, 68, -14, 82, 0, -2, -10 },
	{ 1.60, 2.00, 1.30, 0.94, 0, 16, 0, -5, 68, -14, 82, 82, -18, 70, 0, -6, -6 },
	{ 1.92, 2.00, 1.30, 0.92, 0, 18, 0, 0, 40, 30, 50, 40, 30, 50, 0, 2, 0 },
	{ 2.20, 2.00, 1.10, 1.18, 0, -18, 0, 0, 198, 6, 30, 198, 6, 30, 0, 12, -4 }, -- obie łapy nad głowę
	{ 2.34, 2.00, 1.15, 1.20, 0, -12, 0, 0, 192, 6, 14, 192, 6, 14, 0, 6, -12 },
	{ KL, 2.00, 1.42, 0.80, 0, 43, 0, 0, 62, 26, 4, 62, 26, 4, 0, 2, -24 }, -- UDERZA W MURAWĘ
	{ 2.54, 2.00, 1.42, 0.88, 0, 39, 0, 0, 60, 28, 4, 60, 28, 4, 0, 6, -16 },
	{ 2.70, 2.00, 1.42, 0.82, 0, 42, 0, 0, 62, 28, 4, 62, 28, 4, 0, 0, -10 }, -- trzyma łapy w lodzie
	{ 3.04, 2.00, 1.42, 0.82, 0, 41, 0, 0, 62, 28, 4, 62, 28, 4, 0, 8, -12 },
	{ 3.22, 2.20, 1.60, 1.00, 24, 18, -6, 0, 20, 46, 30, 20, 46, 30, -10, 6, -10 }, -- zrywa się w bok
	{ 3.40, 4.40, 5.60, 1.10, 40, 8, -10, 0, 70, 66, 10, 70, 66, 10, -40, 4, -26 },
	{ 3.58, 6.70, 9.40, 0.70, -20, 26, 0, 0, 30, 40, 50, 30, 40, 50, -10, 4, -14 }, -- ląduje obok bramki
	{ 3.68, 6.75, 9.50, 0.84, -40, 22, 0, 0, 20, 30, 60, 20, 30, 60, -8, 0, -4 },
	{ 3.84, 6.75, 9.50, 1.16, -42, -10, 0, 0, 164, 34, 10, 164, 34, 10, -4, 14, 0 }, -- woła yeti ze śniegu
	{ 4.04, 6.75, 9.50, 0.92, -44, 10, 0, 0, 110, 50, 50, 110, 50, 50, -6, 4, -8 }, -- wdech
	{ 4.24, 6.75, 9.50, 1.16, -40, -14, 0, 0, 100, 92, 34, 100, 92, 34, -4, 12, -22 }, -- ryczy z łapami jak pazury
	{ 4.44, 6.75, 9.50, 1.10, -40, -8, 3, 0, 104, 88, 40, 104, 88, 40, -4, 4, -20 },
	{ 4.66, 6.75, 9.50, 1.10, -42, -8, -3, 0, 104, 88, 40, 104, 88, 40, -4, 6, -20 },
	{ 4.86, 6.80, 9.50, 1.14, -46, -14, 0, 0, 98, 98, 4, 98, 98, 4, -4, 8, -12 }, -- zamach
	{ KON, 6.60, 9.40, 0.84, -50, 18, 0, 0, 92, -16, 4, 92, -16, 4, -6, -2, -22 }, -- KLASZCZE razem z yeti
	{ 5.12, 6.60, 9.40, 0.92, -50, 12, 0, 0, 94, -12, 12, 94, -12, 12, -6, 2, -14 },
	{ 5.55, 6.60, 9.40, 0.86, -50, 16, 0, 0, 92, -12, 20, 92, -12, 20, -4, 0, -12 },
	{ 10.30, 6.60, 9.40, 0.86, -50, 16, 0, 0, 92, -12, 20, 92, -12, 20, -4, 0, -12 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.17, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.29, 1.9, 0.8, 2.2, 0, 1, 0 }, { 3.51, 6.1, 0.5, 9.0, -20, 1, 0 }, { 3.58, 6.25, 0.29, 10.15, -36, 0, 0 }, { 10.3, 6.25, 0.29, 10.15, -36, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.17, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.29, 3.4, 0.8, 2.2, 20, 1, 0 }, { 3.51, 7.2, 0.5, 8.7, -20, 1, 0 }, { 3.58, 7.20, 0.29, 8.80, -62, 0, 0 }, { 10.3, 7.20, 0.29, 8.80, -62, 0, 0 } },
}
local SKOKI = { { 3.22, 3.58, 2.3 } }
local WYD = { { 0, 0 }, { 2.36, 0 }, { KL, 0.35 }, { 3.02, 0.35 }, { 3.14, 0 }, { 4.10, 0 }, { 4.24, 0.25 }, { 4.88, 0.25 }, { KON, 0.10 }, { 10.3, 0.10 } } -- o ile wyciągają się ręce
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 6.60, 9.40, 0.88, -50, 12, 0, 0, 96, 0, 24, 90, 0, 24, -4, 2, -20 }, -- lód mu się wyrywa
		{ 10.84, 6.64, 9.44, 0.92, -50, 2, 0, 0, 110, 24, 20, 90, 24, 20, -4, 6, -28 },
		{ 10.98, 6.80, 9.50, 1.10, -46, -16, 0, 0, 120, 60, 10, 120, 60, 10, -2, 6, -30 }, -- odrzut
		{ 11.20, 7.10, 9.80, 1.80, -36, -50, 4, 0, 126, 60, 0, 126, 60, 0, 0, -6, -28 },
		{ 11.46, 6.60, 8.8, 0.74, -26, -26, 0, 0, 66, 58, 10, 66, 58, 10, 0, -4, -22 },
		{ 11.60, 6.60, 8.8, 0.62, -26, -14, 0, 0, 36, 50, 16, 36, 50, 16, 0, -4, -22 }, -- siedzi
		{ 11.80, 6.60, 8.8, 0.62, -24, -8, 0, 0, 120, 30, 60, 120, 30, 60, -24, 14, -30 }, -- widzi śnieg nad sobą
		{ Moje.ZASYP + 0.03, 6.60, 8.8, 0.58, -24, 10, 0, 0, 110, 10, 90, 110, 10, 90, 0, -16, -36 }, -- przysypany
		{ 12.20, 6.60, 8.8, 0.62, -24, -2, 0, 0, 0, 36, 10, 0, 36, 10, 0, -4, -30 },
		{ 12.60, 6.60, 8.8, 0.62, -24, -2, 3, 0, -10, 36, 10, -10, 36, 10, 8, -4, -28 },
		{ 13.10, 6.60, 8.8, 0.62, -24, -2, -3, 0, -10, 36, 10, -10, 36, 10, -8, -6, -30 },
		{ 13.52, 6.60, 8.8, 0.62, -24, 0, 0, 0, -6, 34, 14, -6, 34, 14, 0, -6, -30 },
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
		{ 10.62, 6.60, 9.40, 0.88, -50, 14, 0, 0, 94, -4, 22, 94, -4, 22, -4, 0, -14 },
		{ 10.88, 6.65, 9.45, 1.10, -50, -8, 0, 0, 98, 74, 6, 98, 74, 6, -4, 8, -18 }, -- zamach
		{ 11.00, 6.50, 9.35, 0.78, -50, 22, 0, 0, 88, -22, 14, 88, -22, 14, -4, -4, -26 }, -- ŚCISKA: lód
		{ 11.16, 6.50, 9.35, 0.90, -46, 12, 0, 0, 94, 2, 14, 94, 2, 14, -4, 2, -14 },
		{ 11.40, 6.50, 9.35, 1.16, -42, -12, 0, 0, 168, 20, 4, 168, 20, 4, -4, 14, -6 }, -- unosi bryłę razem z yeti
		{ Czas.LAP, 6.40, 9.30, 0.76, -40, 26, 0, 0, 70, 14, 4, 70, 14, 4, -4, -4, -24 }, -- łup o ziemię
		{ 11.86, 6.10, 9.20, 1.04, -30, 4, -4, 0, 60, 70, 30, 30, 40, 30, -10, 4, -8 }, -- przeskakuje do bryły
		{ Moje.OPARTY, 5.72, 9.05, 0.90, -14, 0, 9, 0, 14, 112, 10, -8, 34, 88, 8, 4, -2 }, -- opiera łapę o lód, drugą na biodrze
		{ 12.24, 5.72, 9.05, 0.86, -10, 2, 10, 0, 14, 110, 14, -8, 36, 92, 14, 2, 0 },
		{ 12.62, 5.72, 9.05, 0.95, -8, -2, 9, 0, 14, 113, 8, -8, 34, 88, 14, 8, 2 },
		{ 13.02, 5.72, 9.05, 0.88, -8, 0, 11, 0, 14, 110, 14, -8, 36, 92, 6, 4, 0 },
		{ 13.42, 5.72, 9.05, 0.95, -8, -2, 9, 0, 14, 113, 8, -8, 34, 88, 14, 8, 2 },
		{ 13.80, 5.80, 9.05, 0.92, -14, 2, 4, 0, 60, 60, 40, 0, 36, 60, 4, 4, 0 },
		{ 14.12, 6.20, 9.10, 0.94, -74, -14, 0, -26, 40, 40, 100, 60, 10, 30, 0, 8, -8 }, -- zamach pięścią
		{ 14.35, 5.70, 9.00, 0.84, -82, 22, 0, 24, 78, -6, 0, -20, 40, 40, 0, -4, -22 }, -- ROZBIJA BRYŁĘ
		{ 14.52, 5.80, 9.00, 0.90, -80, 16, 0, 14, 60, 4, 14, -10, 40, 30, 0, 4, -10 },
		{ 14.68, 5.70, 8.60, 0.84, -110, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- skok do bramki
		{ 14.94, 4.60, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 11.72, 6.25, 0.29, 10.15, -36, 0, 0 }, { 11.84, 5.7, 0.7, 9.9, -30, 1, 0 }, { 11.98, 5.20, 0.29, 9.50, -20, 0, 0 }, { 13.86, 5.20, 0.29, 9.50, -20, 0, 0 }, { 14.00, 5.5, 0.6, 9.9, -60, 0, 0 }, { 14.12, 5.50, 0.29, 9.90, -80, 0, 0 }, { 14.62, 5.50, 0.29, 9.90, -90, 0, 0 },
		{ 14.72, 5.6, 0.7, 8.8, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 11.76, 7.20, 0.29, 8.80, -62, 0, 0 }, { 11.88, 6.8, 0.7, 9.0, -20, 1, 0 }, { 12.02, 6.60, 0.29, 9.15, 22, 0, 0 }, { 13.94, 6.60, 0.29, 9.15, 22, 0, 0 }, { 14.08, 6.7, 0.6, 8.8, -30, 0, 0 }, { 14.20, 6.70, 0.29, 8.60, -60, 0, 0 }, { 14.62, 6.70, 0.29, 8.60, -70, 0, 0 },
		{ 14.72, 6.5, 0.7, 8.2, -120, 1, 0 }, { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { Czas.LAP + 0.06, 12.00, 0.7 }, { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 11.80, 0.10 }, { 12.00, 0.25 }, { 13.6, 0.25 }, { 13.9, 0 }, { 14.16, 0 }, { 14.34, 0.60 }, { 14.44, 0.45 }, { 14.60, 0 } })
end

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(28, 58, 122), 1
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
	if t > KON + 0.3 and t < PCHA - 0.1 then -- ręce drżą razem z dłońmi yeti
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
	do -- oczy: radość po obronie; pod śniegiem i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.ZASYP - 0.04, Moje.ZASYP + 0.02, t) * (1 - gladko(12.42, 12.52, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = if Czas.GOL then max(mokro, 0.42 * gladko(12.40, 12.52, t) * (1 - gladko(15.0, 15.2, t))) else gladko(12.04, 12.18, t) * (1 - gladko(13.72, 13.84, t))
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
