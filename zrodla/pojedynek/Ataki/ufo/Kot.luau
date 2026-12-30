--!native
-- Strzelec UFO Invasion: rudy kot gracza w opasce z czułkami na sprężynkach (DaneKota i DaneStroju: modele/skille/ufo_kot.py).
-- Macha do nieba, spodek go podmuchuje, promień podnosi go razem z piłką, wiosłuje łapami w powietrzu i kopie w locie. Potem steruje kosmitami „telepatycznie”: łapy przy skroniach.
-- Po golu spada przed kamerę i tańczy z kosmitą. Po obronie siada na trawie i dostaje mandat, a czułki mu opadają.
-- Chwile bierze z Plan.luau, klucze są w czasie sceny, wszystko zależy tylko od t. Do 10,92 obie wersje (gol, obrona) są takie same.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Szkielet pliku jest ten sam co w midas/Kot.luau.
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
P.SCENA = nil -- { miejsce, przód, prawo } na boisku: tam kotek spada po golu i po obronie, przodem do kamery; podaje Strzal.ujecie
P.STRONA = 1 -- z której strony lotu stoi kamera na początku (1 z lewej, −1 z prawej); podaje Strzal.miejsce, kotek odwraca się do niej
local OD, DO = if GOL then Plan.CIECIE else 11.20, 14.70 -- od kiedy do kiedy stoi w P.SCENA (przedtem stał za kamerą, więc przeskoku nie widać)
local WO, HA, UN, PL, KO = Plan.WOLA, Plan.HAMUJE, Plan.UNOSI, Plan.PLYWA, Plan.KOP
local LA, SP, TA, TK = Plan.KOT_LADUJE, Plan.KOT_SPADL, Plan.TANIEC, Plan.TAKT

---------------------------------------------------------------- pozy
-- Ręka: przód 0 wisi, 90 przed siebie, 180 w górę.
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału (do 3,10 z tabeli OBROT), pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.12, -4.60, 0.94, 0, 14, 0, -24, 22, 34, -20, 22, 34, 0, -4 }, -- przysiad
	{ WO, -4.60, 1.15, 0, -10, 0, 172, 34, 8, 172, 34, 8, 0, 20 }, -- obie łapy w górę: HALO!
	{ 0.44, -4.60, 1.10, 0, -9, -6, 176, 4, 6, 170, 58, 10, 0, 20 }, -- macha raz w lewo …
	{ 0.68, -4.60, 1.15, 0, -9, 6, 170, 58, 10, 176, 4, 6, 0, 22 }, -- … raz w prawo
	{ 0.92, -4.60, 1.10, 0, -10, -6, 176, 4, 6, 170, 58, 10, 0, 23 },
	{ HA - 0.10, -4.60, 1.15, 0, -10, 4, 170, 50, 8, 172, 30, 6, 0, 24 },
	{ HA + 0.06, -4.70, 0.74, 0, 26, 0, 146, -8, 96, 146, -8, 96, 0, -6 }, -- spodek hamuje: kotek kuli się i zasłania głowę
	{ HA + 0.22, -4.72, 0.80, 0, 18, 0, 140, -4, 96, 140, -4, 96, 0, 4 },
	{ UN - 0.02, -4.60, 1.06, 0, -8, 0, 40, 40, 40, 40, 40, 40, 0, 22 }, -- wygląda spod łap: o rany
	{ PL, -4.50, 1.12, 0, -10, 0, 60, 60, 20, 60, 60, 20, 0, 18 },
	{ PL + 0.20, -4.20, 1.10, 0, 34, 0, 100, 40, 14, 100, 40, 14, 0, 22 }, -- leży w powietrzu i wiosłuje (`wiosluje` dokłada ruch łap)
	{ 2.66, -3.50, 1.10, 0, 40, 0, 96, 34, 14, 96, 34, 14, 0, 26 },
	{ 2.86, -3.00, 1.08, 0, 6, 6, 30, 50, 40, -40, 50, 30, 0, 8 }, -- zamach
	{ 2.99, -2.68, 1.08, 0, -8, -10, -46, 60, 8, 40, 60, 14, 0, 6 },
	{ KO, -2.36, 1.20, -10, -26, 8, -64, 62, 8, 66, 50, 12, 0, 8 }, -- kopnięcie w powietrzu
	{ 3.26, -2.20, 1.30, -8, -44, 10, -58, 80, 8, 92, 66, 10, 0, 10 },
	{ 3.50, -2.10, 1.10, 0, -10, 4, 120, 70, 20, 120, 70, 20, 0, 6 }, -- spada na łapy
	{ 3.80, -2.02, 1.06, 4, 10, 0, 60, 60, 30, 60, 60, 30, 0, 4 },
	{ 3.92, -2.02, 0.78, 4, 16, 0, 20, 50, 30, 20, 50, 30, 0, 8 },
	{ 4.14, -2.02, 1.10, 4, -8, 0, 140, 30, 60, 140, 30, 60, 0, 18 },
	{ 4.40, -2.02, 1.10, 4, -8, 0, 132, 14, 116, 132, 14, 116, 0, 16 }, -- łapy przy skroniach: steruje kosmitami myślami
	{ 10.30, -2.02, 1.10, 4, -8, 0, 132, 14, 116, 132, 14, 116, 0, 16 },
	{ 10.86, -2.02, 0.96, 4, 10, 0, 136, 16, 118, 136, 16, 118, 0, 10 },
	{ 11.06, -2.02, 1.12, 4, -10, 0, 160, 40, 20, 160, 40, 20, 0, 12 },
	{ 11.19, -2.02, 1.12, 4, -10, 0, 160, 40, 20, 160, 40, 20, 0, 12 },
}
-- obrót do 3,10: twarzą do kamery, gdy woła i pływa, potem do bramki
local OBROT = {}
for _, z in { 1, -1 } do
	OBROT[z] = { { 0.00, 44 }, { 0.10, 44 }, { WO + 0.10, z * -48 }, { HA, z * -54 }, { PL, z * -52 }, { 2.60, z * -46 }, { 2.78, z * -26 }, { 2.99, -16 }, { 3.10, -10 } }
end
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.10, -4.42, 0.29, 28 }, { 0.20, -4.52, 0.50, -12 }, { 0.30, -4.60, 0.29, -44 }, { PL, -4.50, 0.29, -44 }, { 2.66, -3.50, 0.29, -30 }, { 2.88, -2.96, 0.40, -4 }, { 2.99, -2.62, 0.30, -4 }, { 3.10, -2.54, 0.32, 0 }, { 3.26, -2.40, 0.56, 0 },
	{ 3.60, -2.24, 0.34, 0 }, { 3.84, -2.12, 0.29, 0 }, { 11.19, -2.12, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.16, -4.86, 0.29, 52 }, { 0.27, -4.72, 0.50, 0 }, { 0.38, -4.60, 0.29, -60 }, { PL, -4.50, 0.29, -60 }, { 2.66, -3.50, 0.29, -30 }, { 2.87, -3.46, 0.66, 0 }, { 2.95, -3.02, 0.82, 0 },
	{ 3.01, -2.62, 0.84, 0 }, { 3.10, -1.66, 1.02, 0 }, { 3.20, -1.36, 1.60, 0 }, { 3.30, -1.28, 1.95, 0 }, { 3.46, -1.34, 1.42, 0 }, { 3.70, -1.60, 0.50, 2 }, { 3.84, -1.72, 0.29, 6 }, { 11.19, -1.72, 0.29, 6 },
}
-- jak wysoko unosi go promień (tyle samo co piłkę w chwili kopnięcia)
P.WYSOKO = 2.2
local UNIES = { { PL - 0.04, 0 }, { PL + 0.22, 1.25 }, { PL + 0.40, 1.60 }, { 2.72, 2.10 }, { 2.90, P.WYSOKO }, { KO, P.WYSOKO }, { 3.24, P.WYSOKO + 0.10 }, { 3.46, 1.75 }, { 3.66, 0.80 }, { 3.82, 0 } }
local SKOKI = {}
-- przylot w P.SCENA, twarzą do kamery: czas, przód, w prawo kotka, wysokość, pochylenie całego ciała, przechył
local LOT = if GOL then { { 11.20, 0, 0, 11.0, -10, 0 }, { 11.40, 0, 0, 7.4, -8, 10 }, { 11.62, 0, 0, 3.8, 6, -10 }, { LA, 0, 0, 0, 0, 0 } }
	else { { 11.20, 0, 0, 10.0, -30, 10 }, { 11.36, 0, 0, 5.8, -24, -14 }, { 11.48, 0, 0, 2.4, -14, 8 }, { SP, 0, 0, 0, 0, 0 } }
local LAD = if GOL then LA else SP -- chwila lądowania
local ODLOT = { { 14.42, 0, 0, 0, 0, 0 }, { 14.50, 0.1, 0.6, 0.7, 10, 6 }, { 14.70, 0.8, 9.5, 2.4, 20, 24 } } -- na koniec odskakuje za krawędź ekranu, zanim kadr wróci na boisko
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
P.TAKTY = math.floor((Plan.ODLATUJA - TA) / TK + 0.5) -- ile ruchów ma taniec
if GOL then
	dodaj(CIALO, {
		{ 11.21, 0, 1.10, 0, -6, 0, 150, 60, 20, 150, 60, 20, 0, 6 }, { 11.62, 0, 1.10, 0, -4, 0, 140, 66, 20, 140, 66, 20, 0, 2 },
		{ LA - 0.04, 0, 1.10, 0, 0, 0, 120, 70, 20, 120, 70, 20, 0, 0 },
		{ LA + 0.05, 0, 0.70, 0, 20, 0, 30, 60, 30, 30, 60, 30, 0, 4 }, -- ląduje w przysiadzie
		{ LA + 0.20, 0, 1.12, 0, -6, 0, 20, 36, 60, 20, 36, 60, -16, 6 }, -- prostuje się i zerka na kosmitę, który ląduje obok
		{ TA - 0.08, 0, 0.98, 0, 4, 0, 20, 30, 70, 20, 30, 70, -10, 2 },
	})
	for i = 0, P.TAKTY - 1 do -- TANIEC: raz prawa łapa w górę, raz lewa, biodra w drugą stronę; w każdym takcie mały podskok
		local t, z = TA + i * TK, if i % 2 == 0 then 1 else -1
		local g, d = { 168, 26, 14 }, { 34, 46, 88 }
		local p, l = if z > 0 then g else d, if z > 0 then d else g
		dodaj(CIALO, {
			{ t + 0.07, 0, 1.13, 14 * z, -5, 9 * z, p[1], p[2], p[3], l[1], l[2], l[3], -10 * z, 6 },
			{ t + TK - 0.09, 0, 0.99, 10 * z, 4, 5 * z, p[1] - 14, p[2] + 8, p[3] + 12, l[1], l[2], l[3], -6 * z, 0 },
		})
		table.insert(SKOKI, { t - 0.05, t + 0.15, 0.34 })
	end
	local o = Plan.ODLATUJA
	dodaj(CIALO, {
		{ o + 0.06, 0, 1.10, -8, -8, -6, 30, 30, 60, 160, 30, 20, -22, 14 }, { o + 0.20, 0, 1.10, -8, -8, -6, 30, 30, 60, 166, 54, 20, -22, 18 }, -- macha odlatującemu kosmicie
		{ o + 0.36, 0, 1.10, -8, -8, -6, 30, 30, 60, 166, 16, 20, -18, 20 }, { o + 0.52, 0, 1.10, -8, -8, -6, 30, 30, 60, 166, 54, 20, -10, 20 },
		{ 14.30, 0, 1.12, 0, -6, 0, 20, 30, 60, 60, 30, 40, 0, 6 }, { 14.44, 0, 0.90, 0, 14, 0, 60, 30, 60, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 168, 14, 6, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.21, 0, 0.29, -14 }, { LA, 0.10, 0.29, -18 }, { 14.68, 0.10, 0.29, -18 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.21, 0, 0.29, 14 }, { LA, -0.10, 0.29, 18 }, { 14.68, -0.10, 0.29, 18 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
else
	local M, C = Plan.MANDAT, Plan.CZYTA
	dodaj(CIALO, {
		{ 11.21, 0, 1.10, 0, -14, 0, 150, 60, 10, 150, 60, 10, 0, 10 }, { 11.46, 0, 1.00, 0, -10, 0, 130, 66, 14, 130, 66, 14, 0, 4 },
		{ SP + 0.03, 0, 0.42, 0, 14, 0, 50, 60, 20, 50, 60, 20, 0, -6 }, -- siada z impetem na trawie
		{ SP + 0.12, 0, 0.56, 0, -10, 0, 10, 46, 14, 10, 46, 14, 0, 6 },
		{ SP + 0.24, 0, 0.48, 0, 0, 0, 6, 34, 20, 6, 34, 20, -14, 0 },
		{ M - 0.02, 0, 0.48, 0, 0, 0, 6, 34, 20, 40, 30, 50, -24, 2 }, -- patrzy na kosmitę
		{ M + 0.12, 0, 0.48, 0, -2, -6, 6, 34, 20, 96, 10, 60, -20, 2 }, -- bierze kartkę
		{ C, 0, 0.48, 0, 0, -6, 8, 32, 20, 104, 6, 70, -26, -2 },
		{ C + 0.60, 0, 0.45, 0, 8, -4, 6, 20, 14, 104, 6, 70, -24, -8 }, -- uszy i czułki w dół
		{ 14.00, 0, 0.44, 0, 10, -4, 6, 18, 14, 104, 6, 70, -4, -8 },
		{ 14.30, 0, 0.46, 0, 8, -4, 6, 18, 14, 90, 10, 60, 0, -4 }, { 14.44, 0, 0.80, 0, 14, 0, 40, 30, 40, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 40, 30, 40, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.21, 0, 0.29, -16 }, { SP - 0.03, 0.4, 0.29, -16 }, { SP + 0.02, 1.02, 0.44, -16 }, { SP + 0.12, 1.02, 0.29, -16 }, { 14.34, 1.02, 0.29, -16 }, { 14.44, 0.12, 0.29, -20 }, { 14.68, 0.12, 0.29, -20 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.21, 0, 0.29, 16 }, { SP - 0.03, 0.4, 0.29, 16 }, { SP + 0.02, 1.02, 0.44, 16 }, { SP + 0.12, 1.02, 0.29, 16 }, { 14.34, 1.02, 0.29, 16 }, { 14.44, -0.08, 0.29, 20 }, { 14.68, -0.08, 0.29, 20 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
end
local function podskok(t)
	local h = 0
	for _, s in SKOKI do
		local x = udzial(s[1], s[2], t)
		h += s[3] * 4 * x * (1 - x)
	end
	return h
end
local function unosi(t) return if t < PL - 0.04 or t > 3.82 then 0 else klucze(UNIES, t, 2) + 0.10 * sin(7 * (t - PL)) * gladko(PL + 0.1, PL + 0.4, t) * (1 - gladko(2.8, KO, t)) end
local function wiosluje(t) return gladko(PL + 0.02, PL + 0.18, t) * (1 - gladko(2.70, 2.86, t)) end -- ile pływa w powietrzu
P.unosi = unosi
-- Szarpnięcie promienia w siłowaniu 0–1: kotek, spodki i statek napinają się razem.
function P.pcha(t)
	local w = 0
	for i, s in Plan.BICIA do w = max(w, (0.80 + 0.06 * i) * gladko(s - 0.08, s + 0.05, t) * (1 - gladko(s + 0.12, s + 0.50, t))) end
	for _, s in Plan.BICIA2 do w = max(w, 1.1 * gladko(s - 0.08, s + 0.05, t) * (1 - gladko(s + 0.12, s + 0.42, t))) end
	return w
end
-- 0–1: ile prądu ma statek-matka (gaśnie i wraca); tak samo gasną kulki na czułkach
function P.prad(t)
	if t < Plan.MIGA or t > Plan.WSTAJE + 0.2 then return 1 end
	if t < Plan.GASNIE then return if sin((t - Plan.MIGA) * TAU / 0.15) > 0.2 then 0.35 else 0.9 end -- w grze mignięcia wypadają co ok. pół sekundy sceny dzielone przez 3
	return gladko(Plan.WSTAJE, Plan.WSTAJE + 0.12, t)
end

---------------------------------------------------------------- twarz
-- czas, uśmiech z kłami 0–1, zdziwione „o” 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu), wesołe ^^ 0–1, wytrzeszcz 0–1 (białka i źrenice)
local MINA = {
	{ 0, 0, 0, 0, 0, 0, 0 }, { 0.12, 0, 0, 0, 4, 0, 0 }, { WO, 1, 0, 0, 8, 0, 0.6 }, { HA - 0.12, 1, 0, 0, 8, 0, 0.8 }, { HA - 0.02, 0, 1, 0, 4, 0, 1 }, { HA + 0.05, 0, 0, 1, -34, 0, 0 }, { HA + 0.22, 0, 0, 1, -30, 0, 0 },
	{ HA + 0.32, 0, 1, 0, -6, 0, 1 }, { PL, 0, 1, 0, -10, 0, 1 }, { PL + 0.16, 0, 1, 0, -20, 0, 1 }, { 2.40, 1, 0, 0, -8, 0, 1 }, { 2.80, 1, 0, 0, -10, 0, 0.8 }, { KO, 1, 0, 0.2, -20, 0, 0 }, { 3.8, 1, 0, 0, -8, 0, 0 }, { 11.0, 1, 0, 0, -4, 0, 0 },
}
if GOL then
	dodaj(MINA, { { 11.3, 0, 1, 0, -20, 0, 1 }, { LA, 0, 1, 0, -20, 0, 1 }, { LA + 0.10, 0, 0, 0.4, -4, 0, 1 }, { LA + 0.20, 1, 0, 0, 6, 0, 1 }, { TA + 2 * TK - 0.04, 1, 0, 0, 8, 0, 1 }, { TA + 2 * TK, 1, 0, 0, 8, 1, 0 }, { Plan.ODLATUJA, 1, 0, 0, 8, 1, 0 }, { Plan.ODLATUJA + 0.06, 1, 0, 0, 6, 0, 1 }, { 14.68, 1, 0, 0, 6, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
else
	local M, C = Plan.MANDAT, Plan.CZYTA
	dodaj(MINA, { { 11.16, 0.2, 0, 0, -10, 0, 0.6 }, { 11.24, 0, 1, 0, -20, 0, 1 }, { SP, 0, 1, 0, -24, 0, 1 }, { SP + 0.04, 0, 0, 1, -30, 0, 0 }, { SP + 0.16, 0, 0, 0, -10, 0, 1 }, { M + 0.10, 0, 0, 0, 2, 0, 1 }, { C, 0, 0, 0, -4, 0, 1 }, { C + 0.10, 0, 1, 0, -14, 0, 1 }, { C + 0.60, 0, 1, 0, -44, 0, 1 }, { 14.2, 0, 1, 0, -44, 0, 1 }, { 14.68, 0, 0, 0.3, -22, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.12, 0, 0, 0 }, { 0.24, 1, 4, 0.08 }, { HA, 1, -6, 0.12 }, { PL + 0.1, 1, -14, 0.12 }, { 2.40, 1, 4, 0.10 }, { 2.9, 1, 16, 0 }, { 11.0, 1, 18, 0 } }
if GOL then dodaj(BRWI, { { 11.3, 1, -10, 0.12 }, { LA + 0.2, 1, 6, 0.10 }, { 14.66, 1, 6, 0.10 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.2, 1, -10, 0.14 }, { 11.9, 1, -6, 0.12 }, { Plan.CZYTA + 0.1, 1, -8, 0.16 }, { Plan.CZYTA + 0.6, 1, -22, 0.08 }, { 14.68, 1, -18, 0.06 }, { 14.72, 0, 0, 0 } }) end
-- czas, czułki opadają (stopnie: na boki)
local OPADA = { { Plan.GASNIE, 0 }, { Plan.GASNIE + 0.35, 70 }, { Plan.BONK, 70 }, { Plan.WSTAJE + 0.06, -18 }, { Plan.WSTAJE + 0.20, 0 }, { 11.1, 0 } }
if not GOL then dodaj(OPADA, { { Plan.CZYTA, 0 }, { Plan.CZYTA + 0.45, 96 }, { Plan.CZYTA + 0.60, 84 }, { 14.3, 88 }, { 14.6, 0 } }) end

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
	s.strzelec = if wzor then wzor.strzelec else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.strzelec then s.cs = {} end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or s.strzelec and c.k:find("Tail")) then -- ogon strzelca wystawałby spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.strzelec then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchome czułki kotka z boiska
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
		if s.strzelec then -- maleńki spodek, który krąży kotkowi nad głową: talerz, kabina, trzy lampki
			s.spodek = { klocek(V3(0.1, 0.1, 0.1), hex("C9D2F2")), klocek(V3(0.1, 0.1, 0.1), hex("EEF2FF")), klocek(V3(0.1, 0.1, 0.1), hex("7ED63A")) }
			for i = 1, 3 do table.insert(s.spodek, klocek(V3(0.1, 0.1, 0.1), L.E(hex(({ "FFD84A", "FF6CB4", "FFD84A" })[i])), Enum.Material.Neon)) end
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
		if c.k:find("Arm") or c.dl then -- wyciągnięta ręka: rękaw rozciąga się razem z nią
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

-- Ręka n sięga celu (CFrame dłoni: −Y ku palcom, +Z opuszki) i w razie potrzeby się wydłuża; w: 0 ręka z kluczy, 1 dokładnie w celu.
local RAMIE, PRZEDR = 0.28, 0.36
function P:_siegnij(R, n, cel, w)
	if w < 0.004 then return end
	local z = if n == "Right" then 1 else -1
	local S, H = R[n .. "UpperArm"].Position, R[n .. "Hand"]:Lerp(cel, w)
	local d = H.Position - S
	local dl, e = max(0.05, d.Magnitude), d.Unit
	local r = max(1, 1.002 * dl / ((RAMIE + PRZEDR) * self.k))
	local a, b = RAMIE * self.k * r, PRZEDR * self.k * r
	local x0 = math.clamp((a * a - b * b + dl * dl) / (2 * dl), -a, a)
	local pole = R.UpperTorso.XVector * (0.7 * z) - R.UpperTorso.YVector -- łokieć w dół i na zewnątrz
	pole = (pole - e * pole:Dot(e)).Unit
	local E = S + e * x0 + pole * sqrt(max(0, a * a - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		local x = R.UpperTorso.XVector
		x = x - y * x:Dot(y)
		if x.Magnitude < 0.2 then x = R.UpperTorso.ZVector - y * R.UpperTorso.ZVector:Dot(y) end
		return CFrame.fromMatrix(p, x.Unit, y)
	end
	R[n .. "UpperArm"], R[n .. "LowerArm"], R[n .. "Hand"] = R[n .. "UpperArm"]:Lerp(kosc(S, E), w), R[n .. "LowerArm"]:Lerp(kosc(E, H.Position), w), H
	r = mix(1, r, w)
	R.dl = R.dl or {}
	R.dl[n .. "UpperArm"], R.dl[n .. "LowerArm"] = r, r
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
-- CZUŁKI: sprężynki zostają w tyle za głową, a kulka jeszcze bardziej. ku: { o ile stopni w prawo kotka, o ile do tyłu }, opada: stopnie na boki, sprez: rozciągnięcie sprężynki (1 zwykłe), swiatlo: { prawa, lewa } 0–1
local GASNIE, SWIECI = { L.E(hex("2E5A3A")), L.E(hex("5A2A4A")) }, { L.E(hex("C6FF5A")), L.E(hex("FF7CC0")) }
function P:_czulki(R, ku, opada, sprez, swiatlo)
	local K = self.k
	for i, l in { "P", "L" } do
		local z = if i == 1 then 1 else -1
		local os = self.cs["Czulek" .. l].os
		local kx, kz = ku[1] + z * opada, ku[2]
		local m = sqrt(kx * kx + kz * kz)
		local obr = if m > 0.1 then CFrame.fromAxisAngle(V3(kz, 0, -kx).Unit, rad(m)) else CFrame.identity
		local A = R.Head * CF(os * K) * obr
		self:_czesc(R, "Czulek" .. l, A * CF(-os * V3(1, sprez, 1) * K), V3(1, sprez, 1))
		local w = swiatlo[i]
		local r = 0.92 + 0.22 * w
		self:_czesc(R, "Kulka" .. l, A * CF(0, 0.70 * (sprez - 1) * K, 0) * CF(0, 0.70 * K, 0) * obr:Lerp(CFrame.identity, 0.45) * CF(0, -0.70 * K * r, 0) * CF(-os * r * K), JEDEN * r)
		local b = (w * 8 + 0.5) // 1 / 8
		local c = self.cs["Kulka" .. l]
		if c.jasno ~= b then
			c.jasno = b
			c.m.Color = GASNIE[i]:Lerp(SWIECI[i], b)
		end
	end
end
-- Kulki na przemian, łagodnie: jedna jaśnieje, druga gaśnie (najwyżej raz na sekundę gry, więc nie są to błyski).
local function lampki(t, w)
	local q = 0.5 + 0.5 * sin(w)
	return { q, 1 - q }
end
-- TWARZ. x: { oczy = wytrzeszcz 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), usmiech, zdziwiony, policzki, brwi = { widać, kąt, wyżej } }
function P:_twarz(R, x)
	local K, o = self.k, x.oczy
	for i, l in { "P", "L" } do
		local z = if i == 1 then 1 else -1
		local os = V3(0.43 * z, 0.87, -0.85)
		if o > 0.02 then
			local s = 0.90 + 0.24 * o -- oko rośnie razem z białkiem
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
	local u, p = x.usmiech, x.policzki or 0
	self:_naTwarzy(R, "Pysk", if u > 0.04 then V3(mix(0.55, 1, u), max(0.12, u), 1) else nil)
	self:_naTwarzy(R, "Dmuch", if u <= 0.04 and x.zdziwiony > 0.05 then V3(1.15, 1.25, mix(0.8, 1.05, x.zdziwiony)) else nil)
	self:_naTwarzy(R, "Policzki", if u <= 0.04 and p > 0.05 and x.zdziwiony <= 0.05 then V3(1, 1, p) else nil, V3(0, 0.43, -0.80 + 0.04 * p))
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	if self.strzelec then gl *= CF(0, -0.20 * self.k, 0) end -- trochę niżej, żeby w planszy było widać czułki
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	if self.strzelec then return self:_portret(R, gl, t, otw) end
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
-- PORTRET STRZELCA. Zapowiedź: macha do kosmitów, czułki się bujają, a nad głową krąży maleńki spodek. Starcie: łapy przy skroniach, czułki celują w bramkę i świecą przy każdym szarpnięciu promienia;
-- gdy statkowi gaśnie prąd, czułki opadają, a kotek robi wielkie oczy; gdy statek wciąga powietrze, kotek też nadyma policzki.
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local pc = if starcie then P.pcha(te) else 0
	local pr = if starcie then P.prad(te) else 1
	local ciemno = if starcie then gladko(Plan.GASNIE, Plan.GASNIE + 0.25, te) * (1 - gladko(Plan.BONK, Plan.WSTAJE + 0.08, te)) else 0
	local wdech = if starcie then gladko(Plan.WCIAGA, Plan.WCIAGA + 0.2, te) * (1 - gladko(11.1, 11.3, te)) else 0
	local wej = if starcie then 1 else L.sprezyscie(udzial(0.10, 0.46, w))
	self:_reka(R, "Right", 100, 0, 60, 0.2, 0)
	self:_reka(R, "Left", 21, 34, 85, 0.03, 0)
	local gora, bok = gl.YVector, gl.XVector
	if starcie then -- palce przy skroniach
		for i, n in { "Right", "Left" } do
			local z = if i == 1 then 1 else -1
			local p = V3(z * (0.98 + 0.05 * pc), -0.34 + 0.06 * pc + 0.012 * sin(37 * te + i) - 0.55 * ciemno, -0.98 - 0.10 * pc)
			self:_siegnij(R, n, dlonDo(gl * (p * K), -gl.ZVector * 0.8 - bok * z * 0.7, gora - bok * z * (0.55 + 0.2 * pc) - gl.LookVector * 0.1, 0), 1)
		end
	else -- prawa łapa macha, opuszkami do widza
		local m = sin(5.6 * w)
		self:_siegnij(R, "Right", dlonDo(gl * (V3(0.98 + 0.12 * m, -0.52 - 1.2 * (1 - wej), -1.02) * K), -gl.ZVector, gora + bok * (0.15 + 0.38 * m), 0), gladko(0.02, 0.10, w))
	end
	self:_dodatki(R, w, mix(-14, 6, otw) - 8 * pc - 14 * ciemno)
	do -- czułki
		local buj = if starcie then 3 else 12
		local ku = { buj * sin(5.6 * w + 0.7) + (if starcie then 1.5 * sin(41 * te) else 0), (if starcie then -16 - 26 * pc else 5 * sin(4.1 * w)) * (1 - ciemno) }
		local op = if starcie then klucze(OPADA, min(te, 11), 2) else 0
		local sw = if starcie then { mix(0.15, 0.55 + 0.45 * pc, pr), mix(0.15, 0.55 + 0.45 * pc, pr) } else lampki(w, 5.6 * w)
		self:_czulki(R, ku, op, 1 + 0.10 * pc + (if starcie then 0 else 0.10 * sin(7 * w)), sw)
	end
	do -- maleńki spodek krąży nad głową (zapowiedź)
		local u = if starcie then 0 else gladko(0.30, 0.55, w) * (1 - gladko(1.95, 2.15, w))
		local f = 2.5 * w + 2.2
		local s = 0.34 * K * u
		local c = gl * CF(1.22 * K * cos(f), (0.98 + 0.10 * sin(3.1 * w)) * K, (-0.30 - 0.55 * sin(f)) * K) * KAT(rad(-14), 0, rad(-16 * cos(f + 1.2)))
		for i, p in self.spodek do
			p.Transparency = if u > 0.05 then 0 else 1
			if u > 0.05 then
				local a = 3 * w + (i - 4) * TAU / 3
				local r, q
				if i == 1 then r, q = V3(1.7, 0.30, 1.7), CF(0, 0, 0) elseif i == 2 then r, q = V3(0.86, 0.50, 0.86), CF(0, 0.32, 0) elseif i == 3 then r, q = V3(0.9, 0.26, 0.9), CF(0, -0.22, 0) else r, q = V3(0.26, 0.26, 0.26), CF(0.86 * cos(a), 0, 0.86 * sin(a)) end
				p.Size, p.CFrame = r * s, c * CF(q.Position * s)
			end
		end
	end
	self:_twarz(R, {
		oczy = otw, zr = mix(0.70, 0.46, ciemno), cel = gl * V3(if starcie then 0 else 0.5 * K, 3.2 * K * ciemno, -8 * K),
		usmiech = if starcie then 1 - gladko(0.02, 0.3, ciemno + wdech) else gladko(0.30, 0.46, w), zdziwiony = if ciemno > 0.3 then 1 else 0, policzki = if ciemno > 0.05 then 0 else wdech,
		brwi = { 1, if starcie then mix(20 + 6 * pc, -14, ciemno) else 2, 0.02 + 0.12 * ciemno + (if starcie then 0 else 0.08) },
	})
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
	local pc, un, pl = P.pcha(t), unosi(t), wiosluje(t)
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + lot(t, 2) + 0.10 * pc) + self.r * lot(t, 3) + V3(0, k[3] + sk + un + lot(t, 4) + 0.02 * od - 0.06 * pc, 0), przod) * KAT(rad(-k[5] * 0.35 - lot(t, 5) - 3 * pc), 0, rad(lot(t, 6) + pl * 9 * sin(12.5 * t)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[5] * 0.75 - 7 * pc), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14) + 5 * P.pcha(t)
	return tul * self:_od("UpperTorso", "Head") * KAT(0, rad(ob), 0) * KAT(rad(po), 0, rad(1.5 * od))
end
-- Gdzie czubek czułków był przed chwilą, widziany z głowy: policzone z ruchu, bez pamięci. → w prawo, do tyłu, w górę
function P:_zostaje(t, h)
	if t > OD and t < DO then t = max(OD + h + 0.01, t) elseif t >= DO then t = max(DO + h + 0.02, t) end
	local a = max(0, t - h)
	local t1, _, o1 = self:_tulow(a)
	local t2, _, o2 = self:_tulow(t)
	local _, u1 = self:_tulow(a)
	local _, u2 = self:_tulow(t)
	local g1, g2 = self:_glowa(a, u1, o1 or 0), self:_glowa(t, u2, o2 or 0)
	local cz = V3(0, 2.3, -0.3) * self.k
	return g2:PointToObjectSpace(g1 * cz) - cz, t1, t2
end
-- O ile łapa się wydłuża (prawa, lewa): krótka łapa kotka nie wystaje zza dużej głowy, więc wyciągnięta trochę rośnie.
local SIEGA = { { 0.10, 0, 0 }, { WO, 0.46, 0.46 }, { HA - 0.10, 0.46, 0.46 }, { HA + 0.06, 0.20, 0.20 }, { UN, 0.10, 0.10 }, { PL + 0.1, 0.30, 0.30 }, { 2.7, 0.30, 0.30 }, { 2.9, 0.05, 0.05 }, { KO, 0.10, 0.20 }, { 3.6, 0.1, 0.1 }, { 4.2, 0.1, 0.1 }, { 11.0, 0.1, 0.1 } }
if GOL then dodaj(SIEGA, { { 11.21, 0.30, 0.30 }, { LA, 0.20, 0.20 }, { TA, 0.30, 0.30 }, { TA + 0.07, 0.42, 0.42 }, { 14.2, 0.42, 0.42 }, { 14.6, 0.2, 0.2 }, { 14.7, 0, 0 } }) else dodaj(SIEGA, { { 11.21, 0.30, 0.30 }, { SP, 0.20, 0.20 }, { SP + 0.3, 0.05, 0.05 }, { 14.2, 0.05, 0.05 }, { 14.7, 0, 0 } }) end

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

-- Chwile, w których łapy muszą trafić w miejsce: skronie („telepatia”) i mandat trzymany obok buzi.
function P:_chwyt(R, t)
	local K = self.k
	local a = gladko(4.10, 4.40, t) * (1 - gladko(10.90, 11.06, t))
	if a > 0 then
		local g, pc = R.Head, P.pcha(t)
		for i, n in { "Right", "Left" } do
			local z = if i == 1 then 1 else -1
			local p = g * (V3(z * 1.02, 0.86 + 0.04 * pc, -0.52) * K)
			self:_siegnij(R, n, dlonDo(p, -g.XVector * z + g.LookVector * -0.2, g.YVector * 0.8 + g.LookVector * 0.5 - g.XVector * z * 0.5, 0), a)
		end
	end
	if t < OD or t > DO then return end
	if GOL then -- taniec: łapa, która idzie w górę, musi wystawać obok ucha, bo głowa jest większa niż ramię
		local tn = gladko(TA - 0.10, TA + 0.06, t) * (1 - gladko(14.2, 14.4, t))
		if tn <= 0 then return end
		local w = math.clamp(1.5 * cos(pi * ((t - TA) / TK - 0.15)), -1, 1)
		local o = gladko(Plan.ODLATUJA, Plan.ODLATUJA + 0.08, t)
		for i, n in { "Right", "Left" } do
			local z = if i == 1 then 1 else -1
			local u = mix(gladko(-0.5, 0.7, w * z), if i == 1 then 0 else 1, o)
			local g = R.Head
			local mach = o * 0.22 * sin(20 * t)
			local p = g * (V3(z * mix(1.22, 1.34 - mach, u), mix(-0.25, 1.45, u), mix(-0.62, -0.30, u)) * K)
			self:_siegnij(R, n, dlonDo(p, g.LookVector, g.YVector * mix(-0.4, 1, u) + g.XVector * (z * mix(0.6, 0.35 - mach, u)), 0), tn)
		end
		return
	end
	a = gladko(Plan.MANDAT + 0.02, Plan.MANDAT + 0.14, t) * (1 - gladko(14.20, 14.36, t))
	if a > 0 then
		local q = L.gdzieKamera()
		local T = R.UpperTorso
		local p = T * (V3(-1.36, 0.92 - 0.10 * gladko(Plan.CZYTA + 0.4, Plan.CZYTA + 0.7, t), -0.92) * K)
		self:_siegnij(R, "Left", dlonDo(p, (q - p) * V3(1, 0.4, 1) * -1, Y * 0.9 + T.XVector * -0.35, 0), a)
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
	local un, pl = unosi(t), wiosluje(t)
	local wio = 46 * pl * sin(25 * t)
	self:_reka(R, "Right", k[7] + wio, k[8], k[9], klucze(SIEGA, t, 2), 55 * gladko(0, -14, k[8]))
	self:_reka(R, "Left", k[10] - wio, k[11], k[12], klucze(SIEGA, t, 3), 55 * gladko(0, -14, k[11]))
	R.Head = self:_glowa(t, tul, od)
	if self.strzelec then self:_chwyt(R, t) end
	self:_dodatki(R, t, klucze(MINA, t, 5), 20 * gladko(2.6, 3.0, t) * (1 - gladko(3.5, 4.2, t)) + 24 * pl * sin(12.5 * t), -12 + 30 * pl) -- ogon nad trawą, a w powietrzu kręci nim jak śmigłem
	local wesole = klucze(MINA, t, 6)
	if self.strzelec then
		local wej = gladko(0, 0.3, t) -- na początku czułki stoją jak u kotka na boisku
		local d = self:_zostaje(t, 0.055)
		local d2 = self:_zostaje(max(0, t - 0.09), 0.055)
		local function kat(x) return 58 * x / (1 + abs(x)) end -- im szybciej, tym bardziej, ale nigdy ponad 58 stopni
		local g = 2.1 / K
		local ku = { wej * (kat(g * d.X) - 0.45 * kat(g * d2.X) + 4 * sin(5.3 * t)), wej * (kat(g * d.Z) - 0.45 * kat(g * d2.Z) + 3 * sin(4.1 * t + 1)) - 20 * P.pcha(t) }
		local spr = math.clamp(1 + wej * 0.9 * d.Y / K, 0.62, 1.45)
		local pr = P.prad(t)
		local q = lampki(t, 7.0 * t) -- w grze ok. jedna zmiana na sekundę w machaniu i w tańcu
		local sw = { pr * mix(0.4, q[1], wej), pr * mix(0.4, q[2], wej) }
		if not GOL then for i = 1, 2 do sw[i] *= 1 - 0.9 * gladko(Plan.CZYTA, Plan.CZYTA + 0.4, t) * (1 - gladko(14.4, 14.7, t)) end end
		self:_czulki(R, ku, klucze(OPADA, t, 2), spr, sw)
		local cel = if naScenie or t < PL + 0.55 then L.gdzieKamera() else nil
		if cel and not naScenie then cel = L.doSceny(cel) end
		if t > WO and t < PL then cel = R.Head * V3(0, 6 * K, -5 * K) end -- wypatruje kosmitów na niebie
		if GOL and naScenie and t > Plan.ODLATUJA then cel = R.Head * V3(-3 * K, 5 * K, -5 * K) end
		if not GOL and naScenie and t > Plan.MANDAT - 0.05 and t < Plan.CZYTA + 0.55 then cel = R.Head * V3(-3 * K, 0.6 * K, -3 * K) end -- kosmita, a potem kartka
		self:_twarz(R, { oczy = klucze(MINA, t, 7), zr = if GOL then 0.62 else mix(0.62, 0.48, gladko(Plan.CZYTA, Plan.CZYTA + 0.1, t)), cel = cel or R.Head * V3(0, 0.87 * K, -9), usmiech = klucze(MINA, t, 2), zdziwiony = klucze(MINA, t, 3), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	do -- powieki: przymknięte albo roześmiane ^^
		local z = max(klucze(MINA, t, 4), wesole)
		for _, o in self.oczy do
			local h = 0.56 * z
			o.lid.Transparency = if z < 0.03 then 1 else 0
			o.lid.Size = V3(0.50, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.90) * K))
			for q, p in { o.a, o.b } do
				local zn = if q == 1 then -1 else 1
				p.Transparency = if wesole > 0.5 then 0 else 1
				p.Size = V3(0.29, 0.11, 0.04) * K
				p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.095, 0.87, -0.93) * K) * KAT(0, 0, rad(-zn * 34)))
			end
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; w powietrzu wisi pod miednicą i kopie na przemian
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	local wisi = if t > OD and t < DO then 1 - gladko(LAD - 0.10, LAD, t) * (1 - gladko(14.43, 14.50, t)) else 0
	local wPow = gladko(PL - 0.02, PL + 0.10, t) * (1 - gladko(3.66, 3.82, t)) -- w promieniu
	local lustro = if P.STRONA < 0 then gladko(0.12, 0.42, t) * (1 - gladko(2.6, 2.9, t)) else 0 -- kamera z prawej: stopy odwracają się w drugą stronę
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local as = klucze(tor, t, 4)
		as = rad(mix(as, -as, lustro))
		local kier = self.f * cos(as) + self.r * sin(as)
		local st = self.O + self.f * klucze(tor, t, 2) + V3(0, wys + sk * 0.92 + un, 0) + kier:Cross(Y) * (0.3 * K * z)
		local w = max(wisi, if i == 1 then max(pl, wPow * (1 - gladko(2.74, 2.88, t)) + wPow * gladko(3.40, 3.52, t)) else wPow) -- prawa kopie, lewa cały czas wisi
		if w > 0 then st = st:Lerp(mied * V3(0.3 * K * z, -0.80 - 0.10 * i, 0.55 - z * 0.50 * sin(25 * t) * pl), min(1, w)) end
		local kol
		st, kol = self:_noga(R, n, st)
		local lotna = min(1, max(w, if i == 1 then gladko(2.90, 3.04, t) * (1 - gladko(3.60, 3.84, t)) else 0))
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lotna)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * CF(0, -0.22 * K, 0) -- środek dłoni w układzie, w którym liczony jest kotek; −Y ku palcom, +Z opuszki
	self.dlonL = R.LeftHand * CF(0, -0.22 * K, 0)
	self.glowa = R.Head
end
return P
