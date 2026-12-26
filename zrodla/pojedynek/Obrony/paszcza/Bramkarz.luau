--!native
-- Bramkarz „Magma Maw”: ten sam rudy kot w stroju kowala (DaneBramkarza.luau, robi go modele/skille/paszcza_bramkarz.py). Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy.
-- Uderza łapami w murawę, odskakuje w bok przed paszczę i kieruje nią rękami jak szczękami. Obrona: łapie wyplutą piłkę. Gol: siada od wybuchu, a na głowę spada mu kieł.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasPaszczy)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local KON, DRUGIE = Czas.KON, Moje.DRUGIE
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	{ 0.50, 2.28, 1.30, 0.92, 2, 14, 5, 2, 30, 52, 28, 18, 44, 40, 3, 4, 0 },
	{ 1.00, 1.72, 1.30, 0.97, -2, 12, -5, -2, 18, 44, 40, 30, 52, 28, -3, 4, 0 },
	{ 1.50, 2.10, 1.30, 0.93, 0, 14, 3, 6, 64, 6, 40, 60, 8, 60, 2, 2, -4 }, -- pięść o rękawicę
	{ 1.62, 2.05, 1.30, 0.98, 0, 10, 0, -4, 76, -22, 34, 72, -20, 44, 0, 2, -8 },
	{ 1.95, 2.00, 1.30, 0.94, 0, 16, 0, 0, 40, 30, 50, 40, 30, 50, 0, 2, 0 },
	{ 2.22, 2.00, 1.10, 1.16, 0, -16, 0, 0, 196, 4, 30, 196, 4, 30, 0, 12, -4 }, -- obie łapy nad głowę jak młot
	{ 2.34, 2.00, 1.15, 1.18, 0, -12, 0, 0, 190, 4, 16, 190, 4, 16, 0, 6, -10 },
	{ 2.45, 2.00, 1.42, 0.84, 0, 42, 0, 0, 62, 14, 4, 62, 14, 4, 0, 4, -22 }, -- UDERZA W MURAWĘ
	{ 2.54, 2.00, 1.42, 0.92, 0, 38, 0, 0, 60, 16, 4, 60, 16, 4, 0, 8, -14 },
	{ 2.62, 2.00, 1.42, 0.90, 0, 38, 0, 0, 60, 16, 4, 60, 16, 4, 0, 6, -10 },
	{ 2.80, 2.00, 1.20, 1.16, 0, -14, 0, 0, 194, 6, 24, 194, 6, 24, 0, 10, -4 }, -- drugi zamach
	{ DRUGIE, 2.00, 1.42, 0.82, 0, 43, 0, 0, 62, 20, 4, 62, 20, 4, 0, 4, -24 }, -- UDERZA DRUGI RAZ
	{ 3.02, 2.00, 1.42, 0.90, 0, 39, 0, 0, 60, 22, 4, 60, 22, 4, 0, 10, -16 },
	{ 3.14, 2.00, 1.42, 0.84, 6, 41, 0, 0, 60, 22, 6, 60, 22, 6, 4, 8, -8 },
	{ 3.24, 2.20, 1.60, 1.02, 24, 18, -6, 0, 20, 46, 30, 20, 46, 30, -10, 6, -10 }, -- zrywa się w bok
	{ 3.40, 4.80, 4.40, 1.10, 40, 8, -10, 0, 70, 66, 10, 70, 66, 10, -40, 4, -26 },
	{ 3.58, 7.40, 7.20, 0.70, -20, 26, 0, 0, 30, 40, 50, 30, 40, 50, -10, 4, -14 }, -- ląduje obok bramki
	{ 3.68, 7.50, 7.30, 0.82, -48, 24, 0, 0, 16, 24, 74, 16, 24, 74, -8, 0, 0 },
	{ 3.84, 7.50, 7.30, 1.14, -56, -8, 0, 0, 158, 28, 14, 158, 28, 14, -4, 12, 0 }, -- dźwiga paszczę z ziemi
	{ 3.98, 7.50, 7.30, 1.08, -56, -4, 2, 0, 150, 32, 20, 154, 30, 18, -4, 10, 0 },
	{ 4.14, 7.50, 7.30, 0.86, -58, 16, 0, 0, 96, 10, 62, 60, 14, 80, -6, 2, -8 }, -- przysiada razem z nią
	{ 4.32, 7.45, 7.10, 1.12, -60, -8, 0, 0, 162, 8, 4, 22, 14, 8, -6, 8, -16 }, -- ręce jak otwarta paszcza
	{ 4.66, 7.40, 7.05, 1.10, -60, -4, 0, 0, 156, 6, 6, 18, 12, 10, -6, 6, -14 },
	{ 4.86, 7.45, 7.10, 1.14, -60, -10, 0, 0, 170, 6, 4, 12, 12, 8, -6, 8, -14 },
	{ KON, 7.20, 7.00, 0.86, -62, 18, 0, 0, 96, -14, 4, 78, -14, 4, -6, -2, -22 }, -- KŁAP
	{ 5.12, 7.20, 7.00, 0.92, -62, 14, 0, 0, 98, -14, 10, 80, -14, 10, -6, 0, -16 },
	{ 5.55, 7.20, 7.00, 0.86, -62, 18, 0, 0, 96, -14, 14, 78, -14, 14, -4, -2, -14 },
	{ 10.30, 7.20, 7.00, 0.86, -62, 18, 0, 0, 96, -14, 14, 78, -14, 14, -4, -2, -14 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.17, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.29, 1.9, 0.8, 1.9, 0, 1, 0 }, { 3.51, 6.7, 0.5, 6.5, -20, 1, 0 }, { 3.58, 6.95, 0.29, 7.85, -44, 0, 0 }, { 10.3, 6.95, 0.29, 7.85, -44, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.17, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.29, 3.4, 0.8, 1.9, 20, 1, 0 }, { 3.51, 8.0, 0.5, 6.6, -20, 1, 0 }, { 3.58, 7.75, 0.29, 6.40, -72, 0, 0 }, { 10.3, 7.75, 0.29, 6.40, -72, 0, 0 } },
}
local SKOKI = { { 3.22, 3.58, 1.9 } }
local WYD = { { 0, 0 }, { 1, 0 } } -- o ile wyciągają się ręce
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 7.20, 7.00, 0.88, -62, 14, 0, 0, 104, -8, 18, 72, -8, 18, -4, 0, -20 }, -- nie może utrzymać
		{ 10.84, 7.24, 7.04, 0.90, -62, 6, 0, 0, 124, 4, 20, 50, 4, 20, -4, 4, -26 },
		{ 10.98, 7.40, 7.20, 1.10, -58, -16, 0, 0, 120, 44, 10, 100, 44, 10, -2, 6, -28 }, -- odrzut
		{ 11.22, 8.40, 8.00, 2.05, -44, -56, 4, 0, 126, 54, 0, 126, 54, 0, 0, -6, -26 },
		{ 11.50, 9.10, 8.70, 0.74, -30, -28, 0, 0, 66, 58, 10, 66, 58, 10, 0, -4, -20 },
		{ 11.66, 9.20, 8.80, 0.62, -28, -18, 0, 0, 36, 50, 16, 36, 50, 16, 0, -8, -20 },
		{ 12.10, 9.20, 8.80, 0.62, -28, -4, 0, 0, -30, 30, 8, -30, 30, 8, 0, -16, -28 }, -- siedzi
		{ 12.36, 9.20, 8.80, 0.62, -28, -2, 0, 0, -30, 30, 8, -30, 30, 8, -16, -10, -28 },
		{ 12.62, 9.20, 8.80, 0.62, -28, -6, 0, 0, -32, 32, 8, -32, 32, 8, 0, 22, -10 }, -- patrzy w górę
		{ 12.90, 9.20, 8.80, 0.57, -28, 14, 0, 0, -8, 44, 20, -8, 44, 20, 0, -20, -36 }, -- kieł na głowie
		{ 13.12, 9.20, 8.80, 0.62, -28, 4, 0, 0, -20, 40, 14, -20, 40, 14, 4, -10, -36 },
		{ 13.46, 9.20, 8.80, 0.62, -28, 2, 3, 0, -26, 32, 10, -26, 32, 10, -6, -6, -34 },
		{ 13.74, 9.20, 8.80, 0.64, -26, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, 9.20, 8.80, 0.66, -24, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, 9.00, 8.60, 0.82, -40, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, 8.00, 7.40, 0.90, -120, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- sus w stronę bramki
		{ 14.94, 5.60, 4.90, 1.12, -126, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 4.20, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.90, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.88, 6.95, 0.29, 7.85, -44, 0, 0 }, { 11.04, 7.0, 0.8, 7.9, -40, 1, 0 }, { 11.46, 8.2, 0.29, 9.8, -28, 1, 1 }, { 13.86, 8.2, 0.29, 9.8, -28, 1, 1 }, { 14.22, 8.35, 0.29, 9.00, -50, 0, 0 }, { 14.62, 8.35, 0.29, 9.00, -60, 0, 0 },
		{ 14.72, 7.6, 0.7, 7.6, -120, 1, 0 }, { 15.08, 5.0, 0.6, 4.4, -120, 1, 0 }, { 15.16, 3.6, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.6, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.88, 7.75, 0.29, 6.40, -72, 0, 0 }, { 11.04, 8.0, 0.8, 6.8, -60, 1, 0 }, { 11.46, 9.4, 0.29, 9.8, -28, 1, 1 }, { 13.86, 9.4, 0.29, 9.8, -28, 1, 1 }, { 14.22, 9.60, 0.29, 8.30, -20, 0, 0 }, { 14.62, 9.60, 0.29, 8.30, -40, 0, 0 },
		{ 14.72, 8.6, 0.7, 7.0, -120, 1, 0 }, { 15.08, 5.4, 0.6, 3.8, -120, 1, 0 }, { 15.16, 4.6, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.6, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.66, 15.14, 1.3 }, { 15.34, 15.70, 1.0 } })
else
	dodaj(CIALO, {
		{ 10.62, 7.20, 7.00, 0.88, -62, 18, 0, 0, 98, -12, 12, 76, -12, 12, -4, -2, -14 },
		{ 10.88, 7.30, 7.05, 1.06, -62, 2, 0, 0, 122, 0, 8, 50, 2, 8, -4, 4, -18 }, -- zamach
		{ 11.00, 7.15, 6.95, 0.76, -62, 24, 0, 0, 90, -24, 2, 84, -24, 2, -4, -6, -26 }, -- ŚCISKA: paszcza przegryza
		{ 11.12, 7.15, 6.95, 0.82, -62, 20, 0, 0, 102, -16, 10, 70, -16, 10, -4, -2, -20 },
		{ 11.24, 7.15, 6.95, 0.78, -62, 22, 0, 0, 90, -22, 6, 82, -22, 6, -4, -4, -16 },
		{ 11.44, 7.10, 7.20, 0.92, -60, 10, 0, 0, 66, 20, 30, 66, 20, 30, 0, 4, -4 }, -- szykuje łapy
		{ 11.70, 7.00, 7.40, 0.98, -60, 2, 0, 0, 100, -8, 10, 100, -8, 10, 0, 2, -14 }, -- łapie
		{ 11.84, 7.10, 7.45, 0.80, -54, 10, 0, 0, 74, -8, 34, 74, -8, 34, 0, -4, -10 },
		{ 12.10, 7.10, 7.50, 0.90, -36, 8, 0, 0, 66, -8, 34, 66, -8, 34, 10, 0, 0 }, -- przytula piłkę
		{ 12.40, 7.10, 7.50, 0.80, -14, 18, 0, 0, 58, -6, 30, 58, -6, 30, 6, 0, 0 },
		{ 12.64, 7.10, 7.50, 1.14, -4, -8, 0, 0, 176, 0, 0, 176, 0, 0, 0, 14, 6 }, -- skok z piłką nad głową
		{ 12.98, 7.10, 7.50, 0.88, 0, 4, 0, 0, 172, 0, 8, 172, 0, 8, 0, 8, 2 },
		{ 13.18, 7.10, 7.50, 1.14, 0, -8, 4, 0, 176, 0, 0, 176, 0, 0, 6, 14, 6 },
		{ 13.52, 7.10, 7.50, 0.90, 0, 4, 0, 0, 172, 0, 8, 172, 0, 8, 0, 8, 2 },
		{ 13.80, 7.10, 7.50, 1.10, 0, -6, 0, 0, 176, 0, 2, 176, 0, 2, 0, 12, 4 },
		{ 14.14, 7.10, 7.40, 1.02, -8, -16, 0, 0, 204, -4, 30, 204, -4, 30, 0, 8, 0 },
		{ 14.35, 7.00, 7.75, 1.04, -10, 14, 0, 0, 132, -4, 4, 132, -4, 4, 0, 2, -8 }, -- wyrzut
		{ 14.54, 6.95, 7.80, 0.94, -14, 20, 0, 0, 66, 6, 10, 66, 6, 10, 0, 4, -2 },
		{ 14.68, 6.70, 7.30, 0.84, -80, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- sus do bramki
		{ 14.94, 5.00, 4.90, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.90, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.70, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 12, 0, 0, 24, 46, 34, 24, 46, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 11.98, 6.95, 0.29, 7.85, -44, 0, 0 }, { 12.14, 6.60, 0.55, 7.90, -34, 0, 0 }, { 12.30, 6.32, 0.29, 7.70, -20, 0, 0 }, { 14.62, 6.32, 0.29, 7.70, -20, 0, 0 },
		{ 14.72, 6.2, 0.7, 7.4, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.4, -120, 1, 0 }, { 15.16, 3.4, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.4, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 12.12, 7.75, 0.29, 6.40, -72, 0, 0 }, { 12.26, 7.85, 0.55, 7.00, -30, 0, 0 }, { 12.40, 7.88, 0.29, 7.60, 20, 0, 0 }, { 14.62, 7.88, 0.29, 7.60, 20, 0, 0 },
		{ 14.72, 7.2, 0.7, 6.8, -120, 1, 0 }, { 15.08, 5.0, 0.6, 3.8, -120, 1, 0 }, { 15.16, 4.4, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.4, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 12.52, 12.92, 1.05 }, { 13.06, 13.46, 1.25 }, { 14.68, 15.14, 1.3 }, { 15.34, 15.70, 1.0 } })
	WYD = { { 11.40, 0 }, { 11.70, 0.45 }, { 11.90, 0.20 }, { 12.40, 0.18 }, { 12.62, 0.85 }, { 14.05, 0.85 }, { 14.35, 0.40 }, { 14.56, 0 } }
end

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(51, 40, 63), 1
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
	if t > KON + 0.3 and t < PCHA - 0.1 then -- ręce drżą razem z kłami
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
-- piłka między rękawicami w chwili t
function P:pilka(t)
	local R = self:_poza(t)
	local K = self.k
	local a, b = R.RightHand, R.LeftHand
	return (a.Position + b.Position) / 2 - (a.YVector + b.YVector) * (0.24 * K)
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
	self.glowaCF = R.Head
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: radość po obronie; pod kłem i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.KIEL - 0.02, Moje.KIEL + 0.03, t) * (1 - gladko(13.30, 13.40, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = if Czas.GOL then max(mokro, 0.42 * gladko(13.26, 13.40, t) * (1 - gladko(15.0, 15.2, t))) else gladko(11.86, 11.98, t) * (1 - gladko(13.90, 14.02, t))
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
