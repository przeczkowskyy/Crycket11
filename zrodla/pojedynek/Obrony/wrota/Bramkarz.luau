--!native
-- Bramkarz „Golden Gates”: ten sam rudy kot w białej szacie ze złotym słońcem (DaneBramkarza.luau) i w długim płaszczu (DanePlaszcza.luau); robi je modele/skille/wrota_bramkarz.py.
-- Kości, ręce, nogi i portret bierze z Kot.luau, ma własne pozy. Rozkłada łapy: zapala się łuk. Odskakuje na bok i rusza łapami tak samo jak skrzydła wrót: szeroko, potem trzask.
-- Obrona: wrota odbijają piłkę, a on łapie ją w górze jak małe słońce. Gol: podmuch robi z nim salto, siada na murawie, a zamek z wrót spada mu na głowę.
-- Układ: `ox` w prawo na ekranie wzdłuż bramki, `oz` z bramki ku strzelcowi. Prawa łapa kota jest po lewej stronie ekranu.
local L = require(script.Parent.Klocki)
local Kot = require(script.Parent.Kot)
local Dane = require(script.Parent.DaneBramkarza)
local Czas = require(script.Parent.Czas)
local Plaszcz = require(script.Parent.DanePlaszcza)
local Moje = require(script.Parent.CzasWrot)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local KON, KL, LAP = Czas.KON, Czas.KL, Czas.LAP
local PCHA = if Czas.GOL then Czas.KR else Czas.SM
local P = setmetatable({}, { __index = Kot })
P.__index = P

-- czas, w bok, w przód, wysokość bioder, obrót, pochylenie, przechył w bok, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie; uszy
local CIALO = {
	{ 0.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	{ 0.50, 2.22, 1.30, 0.94, 2, 12, 4, 2, 28, 50, 30, 16, 42, 40, 3, 4, 0 },
	{ 0.95, 1.78, 1.30, 0.98, -2, 10, -4, -2, 16, 42, 40, 28, 50, 30, -3, 4, 0 },
	{ 1.24, 2.00, 1.30, 0.97, 0, 6, 0, 8, 58, -30, 96, 20, 40, 40, 0, -8, 0 }, -- poleruje słońce na piersi
	{ 1.38, 2.00, 1.30, 0.97, 0, 6, 0, 2, 66, -20, 104, 20, 40, 40, 4, -10, -4 },
	{ 1.52, 2.00, 1.30, 0.97, 0, 6, 0, 8, 56, -32, 94, 20, 40, 40, -2, -8, 0 },
	{ 1.66, 2.00, 1.30, 0.97, 0, 6, 0, 2, 66, -20, 104, 20, 40, 40, 2, -10, -4 },
	{ 1.95, 2.00, 1.30, 0.94, 0, 12, 0, 0, 40, 10, 70, 40, 10, 70, 0, 0, 0 },
	{ 2.22, 2.00, 1.30, 0.74, 0, 26, 0, 0, 52, -28, 84, 52, -28, 84, 0, -10, -16 }, -- zbiera się: łapy na krzyż
	{ KL, 2.00, 1.30, 1.18, 0, -14, 0, 0, 96, 82, 34, 96, 82, 34, 0, 10, 2 }, -- ROZKŁADA ŁAPY: łuk
	{ 2.62, 2.00, 1.30, 1.06, 0, -8, 0, 0, 100, 76, 40, 100, 76, 40, 0, 8, 0 },
	{ 2.86, 2.00, 1.30, 0.90, 0, 8, 0, 0, 70, 70, 50, 70, 70, 50, 0, 6, -4 },
	{ 3.04, 2.00, 1.24, 1.18, 0, -14, 0, 0, 170, 34, 6, 170, 34, 6, 0, 14, -4 }, -- wyrzuca łuk w górę
	{ 3.22, 2.10, 1.50, 0.88, 24, 18, -6, 0, 40, 46, 20, 40, 46, 20, -10, 6, -10 },
	{ 3.40, 4.40, 5.60, 1.10, 40, 10, -10, 0, 70, 74, 10, 70, 74, 10, -40, 4, -20 }, -- skok
	{ 3.58, 6.90, 9.30, 0.74, -20, 24, 0, 0, 30, 44, 40, 30, 44, 40, -10, 4, -12 },
	{ 3.72, 6.95, 9.40, 0.84, -46, 16, 0, 0, 20, 10, 70, 20, 10, 70, -6, 0, -6 },
	{ 3.92, 6.95, 9.40, 1.14, -48, -12, 0, 0, 150, 48, 10, 150, 48, 10, -4, 12, 2 }, -- każe wrotom rosnąć
	{ 4.20, 6.95, 9.40, 1.06, -48, -8, 0, 0, 104, 80, 14, 104, 80, 14, -4, 8, 0 },
	{ 4.50, 6.95, 9.40, 1.00, -50, 0, 0, 0, 92, 78, 16, 92, 78, 16, -4, 4, 0 }, -- łapy szeroko, jak otwarte wrota
	{ 4.72, 6.95, 9.40, 1.12, -52, -14, 0, 0, 90, 104, 0, 90, 104, 0, -4, 8, -10 }, -- zamach
	{ Moje.TRZASK, 6.80, 9.30, 0.82, -56, 20, 0, 0, 92, -18, 4, 92, -18, 4, -6, -2, -22 }, -- TRZASK: klaszcze razem ze skrzydłami
	{ 5.10, 6.80, 9.30, 0.92, -56, 12, 0, 0, 94, -8, 14, 94, -8, 14, -6, 2, -14 },
	{ 5.55, 6.80, 9.30, 0.86, -56, 18, 0, 0, 90, 10, 10, 90, 10, 10, -4, 2, -12 }, -- pcha wrota od siebie
	{ 10.30, 6.80, 9.30, 0.86, -56, 18, 0, 0, 90, 10, 10, 90, 10, 10, -4, 2, -12 },
}
-- czas, w bok, wysokość kostki, w przód, obrót stopy, wolna (idzie za miednicą) 0–1, siad 0–1
local STOPY = { -- prawa, lewa
	{ { 0, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.17, 1.22, 0.29, 1.55, -22, 0, 0 }, { 3.29, 1.9, 0.8, 2.2, 0, 1, 0 }, { 3.51, 6.3, 0.5, 9.0, -20, 1, 0 }, { 3.58, 6.55, 0.29, 10.15, -40, 0, 0 }, { 10.3, 6.55, 0.29, 10.15, -40, 0, 0 } },
	{ { 0, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.17, 2.78, 0.29, 1.45, 22, 0, 0 }, { 3.29, 3.4, 0.8, 2.2, 20, 1, 0 }, { 3.51, 7.4, 0.5, 8.6, -20, 1, 0 }, { 3.58, 7.35, 0.29, 8.70, -68, 0, 0 }, { 10.3, 7.35, 0.29, 8.70, -68, 0, 0 } },
}
local SKOKI = { { 3.22, 3.58, 2.5 } }
local WYD = { { 0, 0 }, { 2.26, 0 }, { KL, 0.45 }, { 2.80, 0.35 }, { 3.04, 0.50 }, { 3.20, 0 }, { 3.72, 0 }, { 3.92, 0.35 }, { 4.84, 0.35 }, { Moje.TRZASK, 0.20 }, { 5.4, 0.25 }, { 10.3, 0.25 } } -- o ile wyciągają się ręce
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if Czas.GOL then
	dodaj(CIALO, {
		{ 10.60, 6.85, 9.35, 0.92, -56, 10, 0, 0, 98, 16, 14, 86, 16, 14, -4, 6, -20 }, -- wrota puszczają
		{ 10.80, 6.90, 9.40, 0.96, -54, -2, 0, 0, 116, 30, 14, 76, 30, 14, -4, 8, -28 },
		{ 10.94, 7.10, 9.50, 1.08, -52, -16, 0, 0, 110, 70, 6, 110, 70, 6, -2, 8, -30 }, -- podmuch
		{ 11.16, 7.35, 9.10, 1.05, -40, -10, 0, 0, 150, 66, 6, 60, 80, 20, 0, 10, -30 }, -- salto
		{ 11.40, 7.45, 8.70, 1.00, -30, -4, 0, 0, 70, 80, 20, 150, 60, 6, 0, 10, -26 },
		{ Moje.SIAD, 6.70, 8.40, 0.72, -24, -22, 0, 0, 66, 58, 10, 66, 58, 10, 0, -4, -20 }, -- pac
		{ 11.76, 6.70, 8.40, 0.62, -24, -12, 0, 0, 30, 50, 16, 30, 50, 16, 0, -10, -26 },
		{ 11.92, 6.70, 8.40, 0.62, -24, -4, 0, 0, -20, 34, 8, -20, 34, 8, 0, 10, -6 }, -- patrzy w górę: coś leci
		{ Moje.GLOWA - 0.02, 6.70, 8.40, 0.63, -24, -6, 0, 0, 20, 40, 20, 20, 40, 20, 0, 16, -10 },
		{ Moje.GLOWA + 0.07, 6.70, 8.40, 0.56, -24, 14, 0, 0, 40, 60, 30, 40, 60, 30, 0, -22, -36 }, -- BONK
		{ 12.30, 6.70, 8.40, 0.62, -24, -4, 0, 0, -24, 30, 8, -24, 30, 8, 0, -6, -26 }, -- kręci mu się w głowie
		{ 13.60, 6.70, 8.40, 0.62, -24, -4, 0, 0, -30, 30, 8, -30, 30, 8, 0, -8, -26 },
		{ 13.76, 6.70, 8.40, 0.64, -24, 16, 0, 0, 24, 26, 50, 24, 26, 50, 0, -16, -34 }, -- zbiera się
		{ 14.00, 6.70, 8.40, 0.66, -22, 18, 0, 0, 20, 34, 40, 20, 34, 40, 0, -10, -30 },
		{ 14.36, 6.50, 8.20, 0.82, -40, 26, 0, 0, 30, 28, 30, 30, 28, 30, 0, -10, -16 },
		{ 14.66, 5.90, 7.60, 0.88, -120, 22, 0, 0, -30, 34, 30, -30, 34, 30, 20, 0, -8 }, -- skok do bramki
		{ 14.94, 4.80, 5.40, 1.12, -126, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 10.90, 6.55, 0.29, 10.15, -40, 0, 0 }, { 11.02, 6.6, 0.8, 10.0, -40, 1, 0 }, { 11.46, 6.4, 0.5, 9.0, -24, 1, 0 }, { 11.60, 5.6, 0.29, 9.3, -24, 1, 1 }, { 13.86, 5.6, 0.29, 9.3, -24, 1, 1 }, { 14.22, 6.00, 0.29, 8.60, -50, 0, 0 }, { 14.62, 6.00, 0.29, 8.60, -60, 0, 0 },
		{ 14.72, 5.4, 0.7, 7.6, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 10.90, 7.35, 0.29, 8.70, -68, 0, 0 }, { 11.02, 7.4, 0.8, 9.0, -60, 1, 0 }, { 11.46, 7.6, 0.5, 9.0, -24, 1, 0 }, { 11.60, 6.8, 0.29, 9.3, -24, 1, 1 }, { 13.86, 6.8, 0.29, 9.3, -24, 1, 1 }, { 14.22, 7.10, 0.29, 7.90, -20, 0, 0 }, { 14.62, 7.10, 0.29, 7.90, -40, 0, 0 },
		{ 14.72, 6.2, 0.7, 7.0, -120, 1, 0 }, { 15.08, 4.8, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 10.95, Moje.SIAD, 2.7 }, { 14.66, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 10.9, 0.10 }, { 11.05, 0 } })
else
	dodaj(CIALO, {
		{ 10.62, 6.80, 9.30, 0.90, -56, 10, 0, 0, 98, 18, 18, 98, 18, 18, -4, 2, -14 },
		{ 10.86, 6.85, 9.35, 1.10, -56, -8, 0, 0, 96, 60, 30, 96, 60, 30, -4, 8, -18 }, -- zamach
		{ 11.00, 6.70, 9.20, 0.78, -56, 26, 0, 0, 92, 2, 0, 92, 2, 0, -4, -2, -24 }, -- PCHA obiema łapami
		{ 11.22, 6.70, 9.20, 0.80, -54, 24, 0, 0, 90, 4, 6, 90, 4, 6, -4, 0, -16 },
		{ Moje.WYSKOK, 6.75, 9.25, 0.94, -44, 2, 0, 0, 110, 24, 20, 60, 40, 30, -4, 12, -4 }, -- wrota odbijają piłkę
		{ 11.54, 6.80, 9.35, 1.10, -30, -8, 0, -2, 138, 54, 10, 0, 44, 40, 6, 18, 2 }, -- wyciąga łapę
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
		{ 14.94, 4.80, 5.60, 1.12, -130, 12, 0, 0, 60, 50, 20, 60, 50, 20, 20, 4, -14 },
		{ 15.18, 3.80, 3.40, 0.82, -110, 24, 0, 0, 10, 40, 40, 10, 40, 40, 20, 0, -8 },
		{ 15.30, 3.60, 3.10, 0.90, -80, 18, 0, 0, -10, 36, 40, -10, 36, 40, 10, 0, -6 },
		{ 15.52, 2.70, 1.90, 1.08, -30, 8, 4, 0, 40, 50, 24, 40, 50, 24, 4, 4, -8 },
		{ 15.72, 2.00, 1.30, 0.84, 0, 18, 0, 0, 20, 46, 40, 20, 46, 40, 0, 2, -4 },
		{ 16.00, 2.00, 1.30, 0.98, 0, 10, 0, 0, 22, 44, 34, 22, 44, 34, 0, 4, 0 },
	})
	dodaj(STOPY[1], { { 11.30, 6.55, 0.29, 10.15, -40, 0, 0 }, { 11.42, 6.25, 0.55, 9.90, -30, 0, 0 }, { 11.54, 6.02, 0.29, 9.60, -20, 0, 0 }, { 14.62, 6.02, 0.29, 9.60, -20, 0, 0 },
		{ 14.72, 6.0, 0.7, 9.0, -120, 1, 0 }, { 15.08, 4.4, 0.6, 4.6, -120, 1, 0 }, { 15.16, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.32, 3.3, 0.29, 4.05, -110, 0, 0 }, { 15.40, 3.0, 0.7, 3.0, -60, 1, 0 }, { 15.62, 1.6, 0.5, 1.6, -24, 1, 0 }, { 15.70, 1.22, 0.29, 1.55, -22, 0, 0 }, { 16, 1.22, 0.29, 1.55, -22, 0, 0 } })
	dodaj(STOPY[2], { { 11.42, 7.35, 0.29, 8.70, -68, 0, 0 }, { 11.54, 7.50, 0.55, 9.10, -30, 0, 0 }, { 11.66, 7.58, 0.29, 9.45, 20, 0, 0 }, { 14.62, 7.58, 0.29, 9.45, 20, 0, 0 },
		{ 14.72, 6.9, 0.7, 8.4, -120, 1, 0 }, { 15.08, 4.9, 0.6, 4.0, -120, 1, 0 }, { 15.16, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.32, 4.3, 0.29, 2.75, -120, 0, 0 }, { 15.40, 3.8, 0.7, 2.2, -60, 1, 0 }, { 15.62, 3.0, 0.5, 1.5, 10, 1, 0 }, { 15.70, 2.78, 0.29, 1.45, 22, 0, 0 }, { 16, 2.78, 0.29, 1.45, 22, 0, 0 } })
	dodaj(SKOKI, { { 14.68, 15.14, 1.5 }, { 15.34, 15.70, 1.0 } })
	dodaj(WYD, { { 11.00, 0.40 }, { 11.24, 0.30 }, { 11.36, 0.10 }, { 11.60, 0.50 }, { LAP, 0.40 }, { 14.0, 0.45 }, { 14.35, 0.60 }, { 14.56, 0 } })
end

local function plaszczCzlon(d)
	local em, r, kol = L.siatka(), 0, {}
	for _, x in d.v do r = max(r, math.abs(x) / 1000) end
	L.naroza(em, r + 0.02)
	for i, b in Plaszcz.barwy do kol[i] = em:AddColor(Color3.fromHex(b), 1) end
	local function w(i) return em:AddVertex(V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000) end
	for i = 1, #d.t, 4 do
		local c = kol[d.t[i + 3]]
		em:SetFaceColors(em:AddTriangle(w(d.t[i]), w(d.t[i + 1]), w(d.t[i + 2])), { c, c, c })
	end
	return L.czesc(em, Enum.Material.SmoothPlastic, 0)
end
function P.nowy(dom, skala, wzor)
	local s = setmetatable(Kot.nowy(dom, skala, wzor, Dane), P)
	s.rekawy = {}
	for i = 1, if wzor then 0 else 2 do -- rękaw widoczny tylko przy wyciągniętych rękach
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color, p.Transparency = "Rekaw", Enum.Material.SmoothPlastic, Color3.fromRGB(255, 253, 248), 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		s.rekawy[i] = p
	end
	s.plaszcz = {}
	for i = 1, if wzor then 0 else #Plaszcz.czlony do -- człony płaszcza nie są w s.cz, bo stamtąd bierze części portret na planszy
		local m = plaszczCzlon(Plaszcz.siatki[i])
		m.Size, m.Name, m.Parent = m.Size * s.k, "Plaszcz", dom
		s.plaszcz[i] = { m = m }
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

local function pchniecie(t) -- 0–1: piłka napiera na wrota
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
-- miednica i tułów w chwili t; płaszcz pyta też o chwile wcześniejsze
function P:_tulow(t)
	t = math.clamp(t, 0, Czas.D)
	local tr, tg = P.trzes(t)
	local ox, oz, O = self.baza.XVector, self.baza.ZVector, self.baza.Position
	local sk = wPodskoku(t)
	local poch, prze, skret = klucze(CIALO, t, 6), klucze(CIALO, t, 7) + 5 * tg, klucze(CIALO, t, 8) + 26 * tr
	local oz_ = klucze(CIALO, t, 3)
	if t > KON + 0.2 and t < PCHA then -- napór: ślizga się w tył, drży i zapiera
		local boj = gladko(KON + 0.2, KON + 0.6, t) * (1 - gladko(PCHA - 0.3, PCHA - 0.1, t))
		local p = pchniecie(t)
		poch += boj * (1.6 * sin(4.1 * t) + 9 * p)
		prze += boj * 1.0 * sin(37 * t) * (0.4 + p)
		oz_ += 0.30 * p * boj
	end
	if Czas.GOL then prze += 5 * gladko(Moje.GLOWA + 0.1, Moje.GLOWA + 0.3, t) * (1 - gladko(13.50, 13.72, t)) * sin(9 * t + 0.6) end
	local alfa = rad(klucze(CIALO, t, 5))
	local przod = oz * cos(alfa) + ox * sin(alfa)
	local od = sin(t * 2 * math.pi / Czas.D * 9) * 0.02
	local mied = CFrame.lookAlong(O + ox * klucze(CIALO, t, 2) + oz * oz_ + V3(0, klucze(CIALO, t, 4) + sk + od, 0), przod) * CFrame.Angles(0, 0, rad(prze))
	if Czas.GOL and t > 10.95 and t < Moje.SIAD then -- salto w tył od podmuchu
		local x = udzial(10.97, Moje.SIAD - 0.06, t)
		mied *= CFrame.Angles(2 * math.pi * x * x * (3 - 2 * x), 0, 0)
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
	if t > KON + 0.2 and t < PCHA then
		local boj = gladko(KON + 0.2, KON + 0.6, t) * (1 - gladko(PCHA - 0.3, PCHA - 0.1, t))
		local p = pchniecie(t)
		for i, st in { [9] = 1, [12] = -1 } do k[i] += boj * (2.2 * sin(41 * t + st) * (0.3 + p) - 8 * p) end
		for i in { [11] = 1, [14] = 1 } do k[i] += boj * 26 * p end -- łokcie uginają się pod naporem
		k[16] -= 5 * p * boj
	end
	if Czas.GOL then -- kręci mu się w głowie
		local d = gladko(Moje.GLOWA + 0.1, Moje.GLOWA + 0.3, t) * (1 - gladko(13.50, 13.72, t))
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

-- PŁASZCZ: cztery człony na zawiasach. Każdy idzie za plecami sprzed coraz dawniejszej chwili, wisi pionowo, a ruch i wiatr odchylają go do tyłu.
local WIATR = { { 0, 0.10 }, { 2.30, 0.10 }, { KL + 0.08, 0.85 }, { 2.95, 0.35 }, { 3.10, 0.55 }, { 3.70, 0.30 }, { 4.10, 0.45 }, { 4.90, 0.35 }, { 5.08, 1.0 }, { 5.7, 0.42 }, { 10.3, 0.46 }, { PCHA, 0.55 }, { PCHA + 0.10, 1.0 } }
dodaj(WIATR, if Czas.GOL then { { 11.5, 0.6 }, { 11.9, 0.08 }, { 16, 0.10 } } else { { 11.5, 0.55 }, { 12.1, 0.38 }, { 14.0, 0.20 }, { 16, 0.10 } })
local HAK = V3(Plaszcz.kosci[1][3], Plaszcz.kosci[1][4], Plaszcz.kosci[1][5])
function P:_plaszcz(R, t)
	local K, w = self.k, klucze(WIATR, t, 2)
	local p = R.UpperTorso * ((HAK - self.st.UpperTorso) * K)
	local tyl0
	for i, dl in Plaszcz.czlony do
		local od = 0.035 * i
		local _, tul = self:_tulow(t - od)
		local _, przed = self:_tulow(t - od - 0.10)
		local tyl = tul.ZVector * V3(1, 0, 1)
		tyl = if tyl.Magnitude > 0.15 then tyl.Unit else (tyl0 or -self.baza.ZVector)
		if tyl0 and tyl:Dot(tyl0) < 0.2 then tyl = (tyl0 + tyl * 0.4).Unit end
		tyl0 = tyl
		local v = -((tul.Position - przed.Position) * V3(1, 0, 1)):Dot(tyl) / 0.10
		local fala = sin(t * mix(2.6, 7.5, w) - i * 0.95)
		local kat = rad(10 + 4 * i + min(56, 6.5 * max(0, v)) + 42 * w + (3 + 10 * w) * fala)
		kat = max(kat, -math.asin(math.clamp(tul.YVector:Dot(tyl), -1, 1)) * 0.9 + rad(8)) -- gdy kot się pochyla, materiał leży na plecach
		local d = tyl * sin(kat) - Vector3.yAxis * cos(kat)
		local q = p + d * (dl * K)
		if q.Y < 0.14 then -- dół kładzie się na murawie
			d = V3(d.X, 0, d.Z)
			d = if d.Magnitude > 0.05 then d.Unit else tyl
			local y = math.clamp((0.14 - p.Y) / (dl * K), -0.98, 0.98)
			d = d * math.sqrt(1 - y * y) + Vector3.yAxis * y
			q = p + d * (dl * K)
		end
		local bok = (Vector3.yAxis:Cross(tyl).Unit + Vector3.yAxis * (0.10 * w * sin(t * 6.1 - i * 0.8))).Unit
		bok = (bok - d * bok:Dot(d)).Unit
		self.plaszcz[i].m.CFrame = L.W(CFrame.fromMatrix(p, bok, -d))
		p = q
	end
end
-- środek piłki, która leży na uniesionej prawej łapie
function P:pilka(t)
	local r = (self:_poza(t)).RightHand
	return r.Position - r.YVector * (0.34 * self.k) + V3(0, 1.10, 0)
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
	self:_plaszcz(R, t)
	self:_dodatki(R, t * 2 * Kot.DLUGOSC / Czas.D, k[17] + 16 * (P.trzes(t)), 0) -- dwa pełne przebiegi na pętlę, żeby ogon i uszy nie skoczyły na szwie
	do -- oczy: radość po obronie; po uderzeniu zamkiem i przy otrząsaniu zaciśnięte na krzyż, potem obrażone
		local mokro = if Czas.GOL then gladko(Moje.GLOWA - 0.02, Moje.GLOWA + 0.02, t) * (1 - gladko(13.50, 13.60, t)) + gladko(OT - 0.05, OT + 0.05, t) * (1 - gladko(14.45, 14.60, t)) else 0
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
