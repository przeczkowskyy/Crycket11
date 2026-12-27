--!native
-- Bramkarz „Temple Bellkeeper”: ten sam rudy kot w zbroi strażnika dzwonu (DaneBramkarza.luau, robi go modele/skille/dzwon_bramkarz.py).
-- Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy. Doskakuje do belki na linach i ciągnie ją i pcha całym ciałem: tułów i stopy idą za belką (CzasDzwonu.belka).
-- Obrona: po ostatnim uderzeniu odbiega od belki i łapie wybitą piłkę. Gol: kuli się pod odrzuconą belką, drży jak kamerton, a belka wraca i trafia go w plecy.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasDzwonu)
local Styl = require(script.Parent.StylObrony)
local gladko, klucze, udzial = L.gladko, L.klucze, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min, exp = math.sin, math.cos, math.rad, math.max, math.min, math.exp
local KON, LAP = Czas.KON, Czas.LAP
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- przy belce: zero to miejsce kota, gdy czoło belki dotyka dzwonu; odsunięcie belki dokłada _przyBelce
local KI = Styl.KIER
local RB = Styl.STYK + Styl.DL_BELKI + 1.30
local BX, BZ = KI.X * RB - 0.5, Styl.DZWON.Z + KI.Z * RB
local AL = -105 -- patrzy na dzwon
local OD, ON = 0.90, 0.80 -- jaka część ruchu belki przechodzi na tułów i na stopy
local WX, WZ = BX + KI.X * Moje.LUZ * OD, BZ + KI.Z * Moje.LUZ * OD -- to samo miejsce, gdy belka wisi spokojnie
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	{ 0.50, 2.22, 1.30, 0.94, 2, 12, 4, 2, 28, 50, 30, 16, 42, 40, 3, 4, 0 },
	{ 0.95, 1.78, 1.30, 0.98, -2, 10, -4, -2, 16, 42, 40, 28, 50, 30, -3, 4, 0 },
	{ Moje.SKOK - 0.04, 2.10, 1.34, 0.72, 40, 26, -4, 0, -30, 40, 30, -30, 40, 30, -10, 6, -12 },
	{ 1.42, 5.20, 4.60, 1.10, 50, 8, -10, 0, 60, 70, 10, 60, 70, 10, -30, 4, -20 }, -- skok do belki
	{ Moje.STOI, BX, BZ, 0.74, -70, 24, 0, 0, 70, 30, 30, 70, 30, 30, -20, 4, -12 },
	{ 1.80, BX, BZ, 0.94, AL, 8, 0, 0, 92, 6, 16, 92, 6, 16, 0, 4, 0 }, -- łapy na belce
	{ 2.36, BX, BZ, 0.94, AL, 8, 0, 0, 90, 6, 18, 90, 6, 18, 14, 2, 0 },
	{ 2.78, BX, BZ, 0.80, AL, -20, 0, 0, 100, 4, 6, 100, 4, 6, 0, 10, -16 }, -- ciągnie belkę do siebie
	{ Moje.PUK, BX - 0.25, BZ - 0.07, 0.86, AL, 30, 0, 0, 92, 2, 0, 92, 2, 0, 0, -8, -24 }, -- PCHA
	{ 3.24, BX, BZ, 1.00, AL, 0, 0, 0, 100, 40, 20, 100, 40, 20, 10, 20, 2 }, -- patrzy w niebo
	{ 3.60, BX, BZ, 1.02, AL + 8, -10, 0, 0, 96, 56, 30, 96, 56, 30, 12, 24, 4 },
	{ Moje.LAD + 0.05, BX, BZ, 0.66, AL, 22, 0, 0, 120, 30, 70, 120, 30, 70, 0, -6, -34 }, -- dzwon łupnął: przysiada
	{ 4.02, BX, BZ, 0.94, AL, 6, 0, 0, 92, 8, 16, 92, 8, 16, 6, 4, -6 },
	{ 4.24, BX, BZ, 0.94, AL, 8, 0, 0, 92, 6, 16, 92, 6, 16, 6, 2, 0 },
	{ 4.60, BX, BZ, 0.74, AL, -28, 0, 0, 104, 4, 4, 104, 4, 4, 0, 12, -20 }, -- wielki zamach
	{ Moje.BONG, BX - 0.40, BZ - 0.10, 0.84, AL, 36, 0, 0, 92, 0, 0, 92, 0, 0, 0, -12, -30 }, -- BONG
	{ 5.02, BX, BZ, 0.88, AL, 16, 0, 0, 96, 6, 12, 96, 6, 12, 0, 0, -26 },
	{ 5.56, BX, BZ, 0.88, AL, 12, 0, 0, 92, 6, 16, 92, 6, 16, 0, 2, -14 },
	{ 10.30, BX, BZ, 0.88, AL, 12, 0, 0, 92, 6, 16, 92, 6, 16, 0, 2, -14 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local PX, PZ, LX, LZ = BX - 0.30, BZ - 0.60, BX + 0.45, BZ + 0.64
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 1.24, 1.22, 0.29, 1.55, -22, 0, 0 }, { 1.34, 2.4, 0.8, 2.6, 0, 1, 0 }, { 1.56, PX, 0.5, PZ, -90, 1, 0 }, { Moje.STOI, PX, 0.29, PZ, AL + 10, 0, 0 }, { 10.3, PX, 0.29, PZ, AL + 10, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 1.24, 2.78, 0.29, 1.45, 22, 0, 0 }, { 1.34, 3.4, 0.8, 2.2, 20, 1, 0 }, { 1.56, LX, 0.5, LZ, -80, 1, 0 }, { Moje.STOI, LX, 0.29, LZ, AL + 34, 0, 0 }, { 10.3, LX, 0.29, LZ, AL + 34, 0, 0 } },
}
local SKOKI = { { Moje.SKOK, Moje.STOI - 0.04, 2.6 } }
local WYD = { { 0, 0 }, { 1.60, 0 }, { 1.80, 0.30 }, { 2.36, 0.30 }, { 2.78, 0.42 }, { Moje.PUK, 0.50 }, { 3.24, 0.15 }, { 3.9, 0.15 }, { 4.24, 0.30 }, { 4.60, 0.45 }, { Moje.BONG, 0.55 }, { 5.2, 0.35 }, { 5.56, 0.32 }, { 10.3, 0.32 } } -- o ile wyciągają się ręce; od 5,56 do 10,3 płasko: do „TAP TAP TAP!!!” gol i obrona muszą wyglądać tak samo
-- wspólny powrót do bramki od 14,6 s (tak jak u innych bramkarzy)
local POWROT = {
	{ 14.94, 4.80, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
	{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
	{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
	{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
	{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
	{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
}
local POWROT_P = { { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } }
local POWROT_L = { { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } }
if Czas.GOL then
	local GX, GZ = 6.60, 9.70 -- tu siada po golu
	local W = Moje.WRACA
	dodaj(CIALO, {
		{ 10.62, BX, BZ, 0.84, AL, 18, 0, 0, 94, 8, 10, 94, 8, 10, 0, 6, -24 }, -- spiż trzeszczy, belka już nie pomaga
		{ 10.84, BX, BZ, 0.90, AL, 2, 0, 0, 104, 20, 14, 104, 20, 14, 0, 10, -30 },
		{ PCHA + 0.04, WX, WZ, 0.80, AL + 10, 20, 0, 0, 150, 30, 60, 150, 30, 60, 0, -8, -36 },
		{ PCHA + 0.13, WX, WZ, 0.60, AL + 16, 50, 0, 0, 160, 24, 90, 160, 24, 90, 0, -16, -40 }, -- kuli się: belka leci nad nim
		{ PCHA + 0.32, WX, WZ, 0.62, AL + 30, 44, 0, 0, 156, 22, 90, 156, 22, 90, 0, -10, -38 },
		{ PCHA + 0.50, WX, WZ, 0.94, AL + 60, 2, 0, 0, 60, 50, 40, 60, 50, 40, -10, 16, -10 }, -- wstaje i patrzy za dzwonem
		{ W - 0.03, WX, WZ, 0.98, AL + 66, 0, 0, 0, 40, 60, 40, 40, 60, 40, -14, 18, 0 },
		{ W + 0.05, WX - 0.5, WZ + 0.35, 1.06, AL + 66, -26, 0, 0, 120, 80, 6, 120, 80, 6, 0, 26, -30 }, -- BĘC w plecy
		{ W + 0.18, WX - 1.5, WZ + 1.0, 1.05, AL + 70, 10, 0, 0, 150, 60, 6, 80, 80, 20, 0, 10, -30 }, -- salto
		{ Moje.SIAD, GX, GZ, 0.72, -24, -22, 0, 0, 66, 58, 10, 66, 58, 10, 0, -4, -20 }, -- pac
		{ 12.12, GX, GZ, 0.60, -24, 6, 0, 0, 30, 50, 16, 30, 50, 16, 0, -14, -30 },
		{ 12.34, GX, GZ, 0.62, -24, -4, 0, 0, -24, 30, 8, -24, 30, 8, 0, -6, -26 }, -- kręci mu się w głowie
		{ 13.60, GX, GZ, 0.62, -24, -4, 0, 0, -30, 30, 8, -30, 30, 8, 0, -8, -26 },
		{ 13.76, GX, GZ, 0.64, -24, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, GX, GZ, 0.66, -22, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, GX - 0.2, GZ - 0.2, 0.82, -40, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, GX - 0.7, GZ - 0.9, 0.88, -120, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- skok do bramki
	})
	dodaj(STOPY[1], { { PCHA, PX, 0.29, PZ, AL + 10, 0, 0 }, { PCHA + 0.10, PX + KI.X * Moje.LUZ * ON, 0.29, PZ + KI.Z * Moje.LUZ * ON, AL + 10, 0, 0 }, { W - 0.01, PX + KI.X * Moje.LUZ * ON, 0.29, PZ + KI.Z * Moje.LUZ * ON, AL + 40, 0, 0 }, { W + 0.08, WX - 0.4, 0.8, WZ, -40, 1, 0 },
		{ Moje.SIAD - 0.10, GX - 0.4, 0.5, GZ + 0.4, -24, 1, 0 }, { Moje.SIAD, GX - 1.1, 0.29, GZ + 0.9, -24, 1, 1 }, { 13.86, GX - 1.1, 0.29, GZ + 0.9, -24, 1, 1 }, { 14.22, GX - 0.7, 0.29, GZ + 0.2, -50, 0, 0 }, { 14.62, GX - 0.7, 0.29, GZ + 0.2, -60, 0, 0 }, { 14.72, 5.4, 0.7, 7.9, -120, 1, 0 } })
	dodaj(STOPY[2], { { PCHA, LX, 0.29, LZ, AL + 34, 0, 0 }, { PCHA + 0.10, LX + KI.X * Moje.LUZ * ON, 0.29, LZ + KI.Z * Moje.LUZ * ON, AL + 34, 0, 0 }, { W - 0.01, LX + KI.X * Moje.LUZ * ON, 0.29, LZ + KI.Z * Moje.LUZ * ON, AL + 80, 0, 0 }, { W + 0.08, WX + 0.4, 0.8, WZ, -30, 1, 0 },
		{ Moje.SIAD - 0.10, GX + 0.6, 0.5, GZ + 0.4, -24, 1, 0 }, { Moje.SIAD, GX + 0.1, 0.29, GZ + 0.9, -24, 1, 1 }, { 13.86, GX + 0.1, 0.29, GZ + 0.9, -24, 1, 1 }, { 14.22, GX + 0.4, 0.29, GZ - 0.5, -20, 0, 0 }, { 14.62, GX + 0.4, 0.29, GZ - 0.5, -40, 0, 0 }, { 14.72, 6.2, 0.7, 7.3, -120, 1, 0 } })
	dodaj(SKOKI, { { W + 0.01, Moje.SIAD, 2.3 }, { 14.66, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.86, 0.25 }, { PCHA + 0.05, 0 } })
else
	local F = Moje.FINAL
	dodaj(CIALO, {
		{ 10.52, BX, BZ, 0.88, AL, 10, 0, 0, 92, 6, 16, 92, 6, 16, 0, 2, -12 },
		{ 10.80, BX, BZ, 0.72, AL, -30, 0, 0, 104, 4, 4, 104, 4, 4, 0, 14, -22 }, -- największy zamach
		{ F, BX - 0.45, BZ - 0.12, 0.84, AL, 38, 0, 0, 92, 0, 0, 92, 0, 0, 0, -14, -32 }, -- BONG
		{ F + 0.10, WX - 0.9, WZ, 0.72, AL + 20, 28, 0, 0, 60, 20, 20, 60, 20, 20, 10, 0, -26 },
		{ 11.28, WX - 1.9, WZ + 0.9, 1.10, -60, 6, 0, 0, 120, 60, 10, 40, 60, 20, 10, 12, -16 }, -- odskok
		{ 11.54, 6.80, 9.35, 1.06, -30, -8, 0, -2, 138, 54, 10, 0, 44, 40, 6, 18, 2 }, -- wyciąga łapę
		{ LAP, 6.80, 9.35, 0.90, -20, 2, 0, 4, 118, 78, 18, -20, 40, 58, 14, 10, -6 }, -- MA JĄ
		{ 11.90, 6.80, 9.35, 1.02, -14, -4, 0, 5, 122, 82, 10, -20, 34, 62, 16, 10, 0 },
		{ 12.18, 6.80, 9.35, 0.90, -12, 2, 0, 6, 106, 86, 18, -20, 34, 64, 18, 6, 0 },
		{ 12.55, 6.80, 9.35, 1.02, -8, -2, 3, 6, 114, 84, 14, -22, 34, 66, 18, 9, 2 },
		{ 12.95, 6.80, 9.35, 0.95, -6, 0, -3, 6, 107, 86, 17, -22, 34, 66, 10, 6, 0 },
		{ 13.35, 6.80, 9.35, 1.02, -6, -2, 3, 6, 115, 84, 13, -22, 34, 66, 16, 9, 2 },
		{ 13.75, 6.80, 9.35, 0.95, -6, 0, 0, 0, 108, 74, 26, 10, 30, 40, 6, 6, 0 },
		{ 14.10, 6.80, 9.20, 0.94, -8, -14, 0, -16, 124, 20, 78, 60, 20, 30, 0, 8, 0 }, -- zamach
		{ 14.35, 6.70, 9.60, 1.04, -10, 14, 0, 16, 106, -2, 6, -20, 40, 30, 0, 2, -8 }, -- pcha piłkę do strzelca
		{ 14.54, 6.65, 9.65, 0.92, -14, 20, 0, 12, 60, 4, 10, -20, 40, 30, 0, 4, -2 },
		{ 14.68, 6.40, 9.10, 0.84, -80, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -6 }, -- skok do bramki
	})
	dodaj(STOPY[1], { { F + 0.03, PX, 0.29, PZ, AL + 10, 0, 0 }, { F + 0.15, 7.6, 0.8, 7.8, -70, 1, 0 }, { F + 0.36, 6.3, 0.5, 9.3, -30, 1, 0 }, { F + 0.42, 6.02, 0.29, 9.60, -20, 0, 0 }, { 14.62, 6.02, 0.29, 9.60, -20, 0, 0 }, { 14.72, 6.0, 0.7, 9.0, -120, 1, 0 } })
	dodaj(STOPY[2], { { F + 0.03, LX, 0.29, LZ, AL + 34, 0, 0 }, { F + 0.15, 8.4, 0.8, 8.2, -50, 1, 0 }, { F + 0.36, 7.6, 0.5, 9.3, 0, 1, 0 }, { F + 0.42, 7.58, 0.29, 9.45, 20, 0, 0 }, { 14.62, 7.58, 0.29, 9.45, 20, 0, 0 }, { 14.72, 6.9, 0.7, 8.4, -120, 1, 0 } })
	dodaj(SKOKI, { { F + 0.07, F + 0.42, 1.9 }, { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.80, 0.45 }, { F, 0.55 }, { F + 0.12, 0.10 }, { 11.50, 0.30 }, { 11.60, 0.50 }, { LAP, 0.40 }, { 14.0, 0.45 }, { 14.35, 0.60 }, { 14.56, 0 } })
end
dodaj(CIALO, POWROT)
dodaj(STOPY[1], POWROT_P)
dodaj(STOPY[2], POWROT_L)

-- o ile kot jest przesunięty razem z belką
local function przyBelce(t, ile)
	local w = gladko(1.46, Moje.STOI, t) * (1 - gladko(PCHA, PCHA + 0.10, t))
	return if w <= 0 then 0 else w * ile * Moje.belka(t)
end
local function drzy(t) -- spiż dzwoni: kot drży jak kamerton; −1…1
	local w = 0
	for _, u in { Moje.LAD, Moje.BONG, Moje.FINAL } do if t > u and t < u + 0.6 then w += 0.35 * exp(-6 * (t - u)) end end
	if Czas.GOL and t > PCHA then w += (1 - gladko(Moje.WRACA - 0.12, Moje.WRACA, t)) * gladko(PCHA, PCHA + 0.05, t) end
	return if w < 0.01 then 0 else w * sin(2 * math.pi * 13 * t)
end

function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(68, 41, 95), 1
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

local function pchniecie(t) -- 0–1: piłka napiera na pierścień
	local w = 0
	for _, s in Moje.PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.34, t))) end
	return w
end
local function wPodskoku(t)
	local sk = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		sk += s[3] * 4 * x * (1 - x)
	end
	return sk
end
-- miednica i tułów w chwili t
function P:_tulow(t)
	t = math.clamp(t, 0, Czas.D)
	local tr, tg = P.trzes(t)
	local ox, oz, O = self.baza.XVector, self.baza.ZVector, self.baza.Position
	local sk = wPodskoku(t)
	local poch, prze, skret = klucze(CIALO, t, 6), klucze(CIALO, t, 7) + 5 * tg, klucze(CIALO, t, 8) + 26 * tr
	local bel = przyBelce(t, OD)
	local ox_, oz_ = klucze(CIALO, t, 2) + KI.X * bel, klucze(CIALO, t, 3) + KI.Z * bel
	local dr = drzy(t)
	ox_ += 0.10 * dr
	prze += 3.5 * dr
	if t > KON + 0.2 and t < PCHA then -- napór: zapiera się i drży
		local boj = gladko(KON + 0.2, KON + 0.6, t) * (1 - gladko(PCHA - 0.3, PCHA - 0.1, t))
		prze += boj * 1.0 * sin(37 * t) * (0.3 + pchniecie(t))
	end
	if Czas.GOL then prze += 5 * gladko(Moje.SIAD + 0.1, Moje.SIAD + 0.3, t) * (1 - gladko(13.50, 13.72, t)) * sin(9 * t + 0.6) end
	local alfa = rad(klucze(CIALO, t, 5))
	local przod = oz * cos(alfa) + ox * sin(alfa)
	local od = sin(t * 2 * math.pi / Czas.D * 9) * 0.02
	local mied = CFrame.lookAlong(O + ox * ox_ + oz * oz_ + V3(0, klucze(CIALO, t, 4) + sk + od, 0), przod) * CFrame.Angles(0, 0, rad(prze))
	if Czas.GOL and t > Moje.WRACA + 0.04 and t < Moje.SIAD then -- salto w przód od belki
		local x = udzial(Moje.WRACA + 0.04, Moje.SIAD - 0.05, t)
		mied *= CFrame.Angles(-2 * math.pi * x * x * (3 - 2 * x), 0, 0)
	end
	mied *= CFrame.Angles(rad(-poch * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-poch * 0.75), rad(skret), 0), przod, sk, poch, skret
end

-- cała poza w chwili t (bez ruszania części)
function P:_poza(t)
	t %= Czas.D
	local k = {}
	for i = 9, 17 do k[i] = klucze(CIALO, t, i) end
	local tr, tg = P.trzes(t)
	k[15] += 21 * tr + 27 * tg
	k[15] += 5 * drzy(t + 0.02)
	if Czas.GOL then -- kręci mu się w głowie
		local d = gladko(Moje.SIAD + 0.1, Moje.SIAD + 0.3, t) * (1 - gladko(13.50, 13.72, t))
		k[15] += 14 * d * sin(9 * t)
		k[16] += 9 * d * cos(9 * t)
	end
	local R = {}
	local przod, sk
	R.LowerTorso, R.UpperTorso, przod, sk, k[6], k[8] = self:_tulow(t)
	R.Head = R.UpperTorso * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-k[8] * 0.8 + k[15]), 0) * CFrame.Angles(rad(k[6] * 0.85 + k[16]), 0, 0)
	local wyd = klucze(WYD, t, 2)
	self:_reka(R, "Right", k[9], k[10], k[11], wyd)
	self:_reka(R, "Left", k[12], k[13], k[14], wyd)
	return R, k, przod, sk, wyd
end

-- środek piłki, która leży na uniesionej prawej łapie
function P:pilka(t)
	local r = (self:_poza(t)).RightHand
	return r.Position - r.YVector * (0.34 * self.k) + V3(0, 1.10, 0)
end

function P:ustaw(t)
	t %= Czas.D
	local K = self.k
	local R, k, _, sk, wyd = self:_poza(t)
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
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)) + 14 * drzy(t), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: radość po obronie; po uderzeniu belką i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.SIAD - 0.02, Moje.SIAD + 0.02, t) * (1 - gladko(13.50, 13.60, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
		local z = if Czas.GOL then max(mokro, 0.42 * gladko(13.50, 13.62, t) * (1 - gladko(15.0, 15.2, t))) else gladko(LAP + 0.10, LAP + 0.24, t) * (1 - gladko(13.90, 14.02, t))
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
		local bel = przyBelce(t, ON)
		local plan = O + ox * (klucze(tor, t, 2) + KI.X * bel) + oz * (klucze(tor, t, 4) + KI.Z * bel) + V3(0, klucze(tor, t, 3) + sk * 0.95, 0)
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
