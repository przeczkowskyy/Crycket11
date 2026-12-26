--!native
-- Bramkarz „Event Horizon”: ten sam rudy kot w skafandrze (DaneBramkarza.luau, robi go modele/skille/dziura_bramkarz.py). Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy.
-- Rysuje łapą krąg na murawie, unosi go, odskakuje na odrzutowym plecaku i rozkłada łapy: otwiera się czarna dziura. Obrona: piłka zawisa mu nad łapą jak planeta.
-- Gol: wybuch porywa go na orbitę, dwa razy okrąża małą dziurkę, spada na pupę, a nad głową krążą mu księżyc i gwiazdki.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDziury)
local Tempo = require(script.Parent.Tempo)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local KON, KL = Czas.KON, Czas.KL
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	{ 0.50, 2.22, 1.30, 0.94, 2, 12, 4, 2, 28, 50, 30, 16, 42, 40, 3, 4, 0 },
	{ 0.95, 1.78, 1.30, 0.98, -2, 10, -4, -2, 16, 42, 40, 28, 50, 30, -3, 4, 0 },
	{ 1.30, 2.00, 1.30, 0.96, 0, 8, 0, 6, 128, -6, 96, 20, 40, 40, 0, 2, -4 }, -- puka w hełm
	{ 1.44, 2.00, 1.30, 0.96, 0, 8, 0, 6, 120, -6, 82, 20, 40, 40, 0, 6, -10 },
	{ 1.58, 2.00, 1.30, 0.96, 0, 8, 0, 6, 128, -6, 98, 20, 40, 40, 0, 2, -4 },
	{ 1.95, 2.00, 1.30, 0.94, 0, 14, 0, 0, 40, 34, 50, 30, 40, 50, 0, 2, 0 },
	{ 2.24, 2.00, 1.20, 1.14, 0, -12, 0, -10, 186, 16, 20, 20, 50, 40, 0, 12, -4 }, -- prawa łapa w górę
	{ KL, 2.00, 1.42, 0.80, -24, 42, 0, -14, 62, 48, 4, -20, 50, 30, 0, 6, -18 }, -- DOTYKA MURAWY
	{ 2.62, 2.00, 1.42, 0.78, 0, 44, 0, 4, 66, 6, 2, -30, 54, 30, 0, 6, -10 },
	{ 2.80, 2.00, 1.42, 0.80, 26, 42, 0, 20, 64, -34, 2, -30, 54, 30, 0, 6, -10 }, -- rysuje krąg
	{ 2.94, 2.00, 1.36, 0.86, 10, 34, 0, 6, 60, -10, 10, 50, 10, 20, 0, 4, -10 },
	{ 3.10, 2.00, 1.20, 1.16, 0, -12, 0, 0, 160, 30, 8, 160, 30, 8, 0, 12, -6 }, -- unosi go
	{ 3.22, 2.10, 1.50, 0.90, 24, 18, -6, 0, 40, 46, 20, 40, 46, 20, -10, 6, -10 },
	{ 3.40, 4.40, 5.60, 1.10, 40, 10, -10, 0, 60, 70, 10, 60, 70, 10, -40, 4, -24 }, -- skok na plecaku
	{ 3.58, 6.90, 9.30, 0.76, -20, 22, 0, 0, 30, 44, 40, 30, 44, 40, -10, 4, -12 },
	{ 3.70, 6.95, 9.40, 0.92, -46, 10, 0, 0, 60, -10, 60, 60, -10, 60, -6, 4, -6 },
	{ 3.90, 6.95, 9.40, 1.14, -48, -10, 0, 0, 86, 84, 4, 86, 84, 4, -4, 10, 2 }, -- rozkłada łapy: dziura rośnie
	{ 4.15, 6.95, 9.40, 1.08, -48, -6, 2, 0, 88, 78, 12, 96, 74, 10, -4, 8, 0 },
	{ 4.50, 6.95, 9.40, 1.02, -50, 0, 0, 0, 92, 68, 20, 100, 66, 20, -4, 4, 0 },
	{ 4.80, 6.95, 9.40, 1.14, -52, -12, 0, 0, 96, 94, 2, 96, 94, 2, -4, 8, -10 }, -- zamach
	{ KON, 6.80, 9.30, 0.84, -56, 18, 0, 0, 92, -16, 4, 92, -16, 4, -6, -2, -22 }, -- KLASZCZE razem z księżycami
	{ 5.12, 6.80, 9.30, 0.92, -56, 12, 0, 0, 94, -10, 14, 94, -10, 14, -6, 2, -14 },
	{ 5.55, 6.80, 9.30, 0.88, -56, 14, 0, 0, 92, 8, 22, 84, 8, 22, -4, 0, -12 },
	{ 10.30, 6.80, 9.30, 0.88, -56, 14, 0, 0, 92, 8, 22, 84, 8, 22, -4, 0, -12 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.17, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.29, 1.9, 0.8, 2.2, 0, 1, 0 }, { 3.51, 6.3, 0.5, 9.0, -20, 1, 0 }, { 3.58, 6.55, 0.29, 10.15, -40, 0, 0 }, { 10.3, 6.55, 0.29, 10.15, -40, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.17, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.29, 3.4, 0.8, 2.2, 20, 1, 0 }, { 3.51, 7.4, 0.5, 8.6, -20, 1, 0 }, { 3.58, 7.35, 0.29, 8.70, -68, 0, 0 }, { 10.3, 7.35, 0.29, 8.70, -68, 0, 0 } },
}
local SKOKI = { { 3.22, 3.58, 2.5 } }
local WYD = { { 0, 0 }, { 2.30, 0 }, { KL, 0.55 }, { 2.90, 0.55 }, { 3.02, 0 }, { 3.72, 0 }, { 3.90, 0.30 }, { 4.84, 0.30 }, { KON, 0.12 }, { 5.4, 0.10 }, { 10.3, 0.10 } } -- o ile wyciągają się ręce
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 6.80, 9.30, 0.90, -56, 8, 0, 0, 108, 12, 20, 72, 12, 20, -4, 4, -20 }, -- dziura mu ucieka
		{ 10.80, 6.90, 9.40, 0.94, -54, -2, 0, 0, 122, 34, 14, 64, 34, 14, -4, 8, -28 },
		{ 10.94, 7.10, 9.50, 1.08, -52, -14, 0, 0, 110, 70, 6, 110, 70, 6, -2, 8, -30 }, -- odrzut
		{ 11.20, 7.30, 9.70, 1.00, -30, -10, 0, 0, 150, 66, 6, 60, 80, 20, 0, 10, -30 }, -- na orbicie macha wszystkim
		{ 11.48, 7.40, 9.80, 1.00, 0, -4, 0, 0, 60, 80, 20, 160, 60, 6, 0, 10, -26 },
		{ 11.76, 7.40, 9.90, 1.00, 0, -10, 0, 0, 156, 66, 6, 64, 84, 20, 0, 10, -30 },
		{ 12.04, 7.40, 10.0, 1.00, -10, -4, 0, 0, 60, 80, 20, 156, 60, 6, 0, 10, -26 },
		{ 12.32, 7.40, 10.0, 1.00, -20, -8, 0, 0, 140, 70, 6, 120, 74, 10, 0, 8, -30 },
		{ Moje.LADUJE, 7.40, 10.0, 0.72, -24, -22, 0, 0, 66, 58, 10, 66, 58, 10, 0, -4, -20 }, -- pac
		{ 12.70, 7.40, 10.0, 0.62, -24, -12, 0, 0, 30, 50, 16, 30, 50, 16, 0, -10, -26 },
		{ 12.95, 7.40, 10.0, 0.62, -24, -4, 0, 0, -30, 30, 8, -30, 30, 8, 0, -8, -26 }, -- siedzi, kręci mu się w głowie
		{ 13.60, 7.40, 10.0, 0.62, -24, -4, 0, 0, -30, 30, 8, -30, 30, 8, 0, -8, -26 },
		{ 13.76, 7.40, 10.0, 0.64, -24, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, 7.40, 10.0, 0.66, -22, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, 7.30, 9.80, 0.82, -40, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, 6.60, 8.60, 0.88, -120, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- skok do bramki
		{ 14.94, 4.80, 5.40, 1.12, -126, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.90, 6.55, 0.29, 10.15, -40, 0, 0 }, { 11.02, 6.6, 0.8, 10.0, -40, 1, 0 }, { 12.40, 6.6, 0.5, 10.6, -24, 1, 0 }, { 12.54, 6.4, 0.29, 11.0, -24, 1, 1 }, { 13.86, 6.4, 0.29, 11.0, -24, 1, 1 }, { 14.22, 6.55, 0.29, 10.20, -50, 0, 0 }, { 14.62, 6.55, 0.29, 10.20, -60, 0, 0 },
		{ 14.72, 6.2, 0.7, 8.6, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.90, 7.35, 0.29, 8.70, -68, 0, 0 }, { 11.02, 7.4, 0.8, 9.0, -60, 1, 0 }, { 12.40, 7.8, 0.5, 10.6, -24, 1, 0 }, { 12.54, 7.6, 0.29, 11.0, -24, 1, 1 }, { 13.86, 7.6, 0.29, 11.0, -24, 1, 1 }, { 14.22, 7.80, 0.29, 9.50, -20, 0, 0 }, { 14.62, 7.80, 0.29, 9.50, -40, 0, 0 },
		{ 14.72, 7.0, 0.7, 8.0, -120, 1, 0 }, { 15.08, 4.8, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.66, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.9, 0.10 }, { 11.05, 0 } })
else
	dodaj(CIALO, {
		{ 10.62, 6.80, 9.30, 0.90, -56, 10, 0, 0, 98, 18, 18, 86, 18, 18, -4, 2, -14 },
		{ 10.88, 6.85, 9.35, 1.10, -56, -6, 0, 0, 100, 74, 6, 100, 74, 6, -4, 8, -18 }, -- zamach
		{ 11.00, 6.70, 9.25, 0.78, -56, 20, 0, 0, 86, -22, 26, 86, -22, 26, -4, -4, -26 }, -- ŚCISKA dziurę
		{ 11.18, 6.70, 9.25, 0.80, -52, 20, 0, 14, 60, -12, 78, 60, -12, 78, -4, -2, -14 }, -- zgniata ją w łapach
		{ 11.36, 6.70, 9.25, 0.82, -46, 18, 0, -12, 54, -12, 90, 54, -12, 90, -4, 2, -10 },
		{ 11.62, 6.75, 9.30, 1.04, -36, -4, 0, 0, 120, 40, 20, 40, 34, 50, -4, 14, -4 }, -- patrzy na piłkę w górze
		{ 11.84, 6.80, 9.35, 1.02, -24, -4, 0, -2, 112, 70, 18, -14, 36, 54, 14, 14, 0 },
		{ Moje.LAPA, 6.80, 9.35, 0.94, -16, 0, 0, 4, 112, 84, 14, -20, 34, 62, 16, 8, -4 }, -- piłka zawisa nad łapą
		{ 12.18, 6.80, 9.35, 0.90, -12, 2, 0, 6, 106, 86, 18, -20, 34, 64, 18, 6, 0 },
		{ 12.55, 6.80, 9.35, 1.02, -8, -2, 3, 6, 114, 84, 14, -22, 34, 66, 18, 9, 2 },
		{ 12.95, 6.80, 9.35, 0.95, -6, 0, -3, 6, 107, 86, 17, -22, 34, 66, 10, 6, 0 },
		{ 13.35, 6.80, 9.35, 1.02, -6, -2, 3, 6, 115, 84, 13, -22, 34, 66, 16, 9, 2 },
		{ 13.75, 6.80, 9.35, 0.95, -6, 0, 0, 0, 108, 74, 26, 10, 30, 40, 6, 6, 0 },
		{ 14.10, 6.80, 9.20, 0.94, -8, -14, 0, -16, 124, 20, 78, 60, 20, 30, 0, 8, 0 }, -- zamach
		{ 14.35, 6.70, 9.60, 1.04, -10, 14, 0, 16, 106, -2, 6, -20, 40, 30, 0, 2, -8 }, -- pcha piłkę do strzelca
		{ 14.54, 6.65, 9.65, 0.92, -14, 20, 0, 12, 60, 4, 10, -20, 40, 30, 0, 4, -2 },
		{ 14.68, 6.40, 9.10, 0.84, -80, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- skok do bramki
		{ 14.94, 4.80, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 11.64, 6.55, 0.29, 10.15, -40, 0, 0 }, { 11.78, 6.25, 0.55, 9.90, -30, 0, 0 }, { 11.92, 6.02, 0.29, 9.60, -20, 0, 0 }, { 14.62, 6.02, 0.29, 9.60, -20, 0, 0 },
		{ 14.72, 6.0, 0.7, 9.0, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 11.76, 7.35, 0.29, 8.70, -68, 0, 0 }, { 11.90, 7.50, 0.55, 9.10, -30, 0, 0 }, { 12.04, 7.58, 0.29, 9.45, 20, 0, 0 }, { 14.62, 7.58, 0.29, 9.45, 20, 0, 0 },
		{ 14.72, 6.9, 0.7, 8.4, -120, 1, 0 }, { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 11.00, 0.10 }, { 11.20, 0 }, { 11.62, 0.10 }, { 11.90, 0.45 }, { 14.0, 0.45 }, { 14.35, 0.60 }, { 14.56, 0 } })
end

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(39, 53, 126), 1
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

-- (gol) ile kot jest na orbicie i gdzie; druga wartość: miejsce, trzecia: koziołek w radianach
local O_ = Moje.ORBITA
local function naOrbicie(baza, t)
	if not Czas.GOL or t <= O_.od or t >= Moje.LADUJE then return 0 end
	local ile = gladko(O_.od, O_.od + 0.26, t) * (1 - gladko(Moje.LADUJE - 0.26, Moje.LADUJE, t))
	local x = udzial(O_.od, Moje.LADUJE, t)
	local a = 0.35 + 2 * math.pi * 2.0 * (x + 0.12 * sin(math.pi * x)) -- dwa okrążenia; zero to prawa strona, najpierw idzie górą w stronę bramki
	return ile, baza * V3(O_.x + O_.r * cos(a), O_.y + 1.3 * sin(a) + 0.5 * cos(a), O_.z - 0.75 * O_.r * sin(a)), 2 * math.pi * 2 * (x * x * (3 - 2 * x))
end

-- cała poza w chwili t (bez ruszania części)
function P:_poza(t)
	t %= Czas.D
	local k = {}
	for i = 2, 17 do k[i] = klucze(CIALO, t, i) end
	local tr, tg = P.trzes(t)
	k[8] += 26 * tr
	k[15] += 21 * tr + 27 * tg
	k[7] += 5 * tg
	if t > KON + 0.3 and t < PCHA - 0.1 then -- łapy krążą wokół siebie, jakby kręcił wielką kulą
		local d = gladko(KON + 0.3, KON + 0.8, t) * (1 - gladko(PCHA - 0.55, PCHA - 0.25, t))
		local w = 7.5 * Tempo.gra(t)
		k[9] += 20 * d * sin(w)
		k[10] += 16 * d * cos(w)
		k[12] -= 20 * d * sin(w)
		k[13] -= 16 * d * cos(w)
		k[7] += 3 * d * sin(w)
		k[6] += 1.4 * d * sin(2 * w)
	end
	if Czas.GOL then -- kręci mu się w głowie
		local d = gladko(12.80, 13.05, t) * (1 - gladko(13.50, 13.72, t))
		k[15] += 14 * d * sin(9 * t)
		k[16] += 9 * d * cos(9 * t)
		k[7] += 5 * d * sin(9 * t + 0.6)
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
	local mied = CFrame.lookAlong(O + ox * k[2] + oz * k[3] + V3(0, k[4] + sk + od, 0), przod) * CFrame.Angles(0, 0, rad(k[7])) * CFrame.Angles(rad(-k[6] * 0.35), 0, 0)
	local orb, gdzie, koz = naOrbicie(self.baza, t)
	if orb > 0 then mied = CF(mied.Position:Lerp(gdzie, orb)) * CFrame.lookAlong(Vector3.zero, oz) * CFrame.Angles(0, 0, koz) * CFrame.lookAlong(Vector3.zero, oz):Inverse() * mied.Rotation end
	R.LowerTorso = mied
	R.UpperTorso = R.LowerTorso * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[6] * 0.75), rad(k[8]), 0)
	R.Head = R.UpperTorso * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-k[8] * 0.8 + k[15]), 0) * CFrame.Angles(rad(k[6] * 0.85 + k[16]), 0, 0)
	local wyd = klucze(WYD, t, 2)
	self:_reka(R, "Right", k[9], k[10], k[11], wyd)
	self:_reka(R, "Left", k[12], k[13], k[14], wyd)
	return R, k, przod, sk, wyd
end
-- środek piłki, która wisi nad prawą łapą jak planeta
function P:pilka(t)
	local R = self:_poza(t)
	local r = R.RightHand
	return r.Position - r.YVector * (0.30 * self.k) + V3(0, 1.42 + 0.10 * sin(5.2 * (t - Moje.LAPA)) * gladko(Moje.LAPA, Moje.LAPA + 0.5, t) * (1 - gladko(Czas.RZUT - 0.4, Czas.RZUT, t)), 0)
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
	self.glowaCF, self.plecakCF = R.Head, R.UpperTorso
	self.dlon = R.RightHand * V3(0, -0.42 * K, 0)
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: radość po obronie; po upadku z orbity i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.LADUJE - 0.05, Moje.LADUJE, t) * (1 - gladko(13.50, 13.60, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = if Czas.GOL then max(mokro, 0.42 * gladko(13.50, 13.62, t) * (1 - gladko(15.0, 15.2, t))) else gladko(12.08, 12.22, t) * (1 - gladko(13.90, 14.02, t))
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
