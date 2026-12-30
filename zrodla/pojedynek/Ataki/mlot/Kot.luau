--!native
-- Strzelec Magma Hammer: rudy kot gracza przebrany za kowala (DaneKota i DaneStroju: modele/skille/mlot_kot.py): fartuch, rękawica, gogle na czole i mały młotek.
-- Kuje piłkę na kowadle (kling, kling, KLANG), zsuwa gogle na oczy i kopie. Potem mały młotek robi to samo co olbrzym w siłowaniu.
-- Po golu ląduje przed kamerą plecami do wybuchu, podnosi gogle i zdmuchuje dymek z młotka. Po obronie trzęsie się razem z młotem, który zadzwonił jak dzwon,
-- a potem głowica jego młotka zsuwa się z trzonka i spada mu na łapę, tak samo jak przed chwilą obuch olbrzyma.
-- Chwile bierze z Plan.luau, klucze są w czasie sceny, wszystko zależy tylko od t. Do 10,92 obie wersje (gol, obrona) są takie same.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local DaneS = require(script.Parent.DaneStroju)
local Czas = require(script.Parent.Czas)
local Plan = require(script.Parent.Plan)
local gladko, klucze, mix, udzial, wyjscie = L.gladko, L.klucze, L.mix, L.udzial, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt, abs = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt, math.abs
local exp = math.exp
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
local U1_, U2_, U3_ = Plan.KUJE[1], Plan.KUJE[2], Plan.KUJE[3]
local WY, GO = Plan.WYSKOK, Plan.GOGLE
local LA, WB, GG, DM, MR = Plan.KOT_LADUJE, Plan.WBIJA, Plan.GOGLE_GORA, Plan.DMUCHA, Plan.MRUGA
local SP, PR, GL_, NL, SK = Plan.SPADL, Plan.PRZESTAJE, Plan.GLOWICA, Plan.NA_LAPE, Plan.SKACZE

---------------------------------------------------------------- pozy
-- czas, przód, wysokość bioder, obrót w prawo od kierunku strzału (do 3,10 z tabeli OBROT), pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	{ 0.12, -4.50, 0.94, 0, 14, -8, -30, 22, 34, 18, 22, 34, 0, 2 }, -- przysiad: ziemia drży
	{ 0.30, -3.70, 1.14, 0, -8, 8, 120, 26, 30, 60, 50, 40, 0, 10 }, -- doskakuje do kowadła
	{ 0.50, -2.96, 1.06, 0, 0, 10, 150, 20, 20, 30, 40, 50, 0, 6 }, -- łapie młotek
	{ U1_ - 0.40, -2.96, 1.13, 0, -10, 20, 170, 16, 20, 40, 44, 50, 0, 10 }, -- zamach
	{ U1_ - 0.16, -2.96, 1.14, 0, -13, 24, 170, 16, 20, 48, 46, 50, 0, 10 },
	{ U1_, -2.80, 0.98, 0, 18, -10, 90, 6, 10, -34, 50, 40, 0, 2 }, -- KLING
	{ U1_ + 0.14, -2.84, 1.02, 0, 12, -6, 110, 10, 20, -26, 46, 44, 0, 4 },
	{ U2_ - 0.36, -2.96, 1.14, 0, -12, 24, 170, 16, 20, 50, 50, 50, 0, 10 },
	{ U2_ - 0.16, -2.96, 1.15, 0, -15, 28, 170, 16, 20, 56, 50, 50, 0, 10 },
	{ U2_, -2.78, 0.94, 0, 22, -14, 90, 6, 10, -44, 54, 40, 0, 2 }, -- KLING
	{ U2_ + 0.12, -2.84, 1.02, 0, 12, -4, 110, 10, 20, -20, 50, 46, 0, 4 },
	{ U3_ - 0.26, -3.02, 1.17, 0, -20, 32, 176, 14, 14, 70, 54, 40, 0, 14 }, -- największy zamach i chwila ciszy
	{ U3_ - 0.11, -3.02, 1.18, 0, -22, 34, 178, 14, 14, 74, 54, 40, 0, 15 },
	{ U3_, -2.70, 0.80, 0, 32, -18, 90, 6, 10, -62, 60, 20, 0, 6 }, -- KLANG
	{ U3_ + 0.10, -2.74, 0.84, 0, 28, -14, 96, 8, 14, -54, 60, 24, 0, 8 },
	{ WY + 0.08, -2.96, 1.14, 0, -12, 0, 40, 40, 30, 60, 50, 40, 0, 14 }, -- odskok, patrzy za piłką
	{ WY + 0.20, -3.40, 0.86, 0, 14, -8, -30, 50, 20, 128, 10, 66, 0, 6 }, -- ląduje, lewa łapa przy goglach
	{ GO + 0.02, -3.20, 1.04, 0, 8, 4, 10, 50, 40, 118, 10, 74, 0, 2 }, -- gogle na oczach
	{ 2.99, -2.70, 1.08, 0, -4, -10, -46, 60, 8, 60, 50, 14, 0, 6 },
	{ 3.10, -2.36, 1.24, -10, -18, 8, -64, 56, 8, 66, 36, 12, 0, 6 }, -- kopnięcie: do kamery bokiem, lewa łapa w przód, prawa z młotkiem w tył
	{ 3.25, -2.18, 1.42, -8, -26, 10, -58, 74, 8, 72, 50, 10, 0, 8 },
	{ 3.46, -2.06, 1.12, 0, -8, 4, 40, 60, 20, 20, 60, 20, 0, 10 },
	{ Plan.MLOT, -2.02, 1.10, 4, -8, 0, 120, 30, 24, -26, 44, 60, 0, 14 },
	{ Plan.MLOT_STOI, -2.02, 1.15, 4, -13, 0, 174, 16, 8, -34, 50, 70, 0, 20 }, -- młotek w górę: z krateru wyskakuje olbrzym
	{ Plan.CISZA, -2.12, 1.02, 6, -18, -20, 200, 34, 26, 40, 40, 40, 0, 14 }, -- zamach razem z nim
	{ 5.00, -1.88, 0.94, 6, 22, 14, 76, -2, 26, -40, 46, 24, 0, 8 },
	{ 5.30, -1.96, 1.00, 6, 14, 10, 84, 2, 50, -30, 46, 40, 0, 6 },
	{ 10.20, -1.96, 1.00, 6, 15, 10, 84, 2, 50, -30, 46, 40, 0, 6 },
	{ 10.76, -2.14, 1.08, 6, -16, -24, 190, 34, 30, 50, 30, 30, 0, 12 }, -- wielki zamach
	{ Plan.PRZEBIJA, -1.84, 0.92, 6, 26, 20, 76, -8, 6, -56, 50, 10, 0, 8 },
	{ 11.06, -1.84, 0.92, 6, 25, 20, 76, -8, 8, -54, 50, 12, 0, 8 },
}
-- obrót do 3,10: przy kowadle stoi bokiem do kamery i zwraca do niej pyszczek
local OBROT = {}
for _, z in { 1, -1 } do
	OBROT[z] = { { 0.00, 44 }, { 0.12, 44 }, { 0.46, z * -40 }, { U1_, z * -34 }, { U2_, z * -34 }, { U3_ - 0.2, z * -38 }, { U3_, z * -26 }, { WY, z * -24 }, { WY + 0.22, z * -14 }, { 2.99, -16 }, { 3.10, -10 } }
end
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 28 }, { 0.12, -4.42, 0.29, 28 }, { 0.26, -3.70, 0.70, -8 }, { 0.42, -2.70, 0.29, -26 }, { U3_ + 0.10, -2.70, 0.29, -26 },
	{ WY + 0.10, -3.00, 0.56, -4 }, { WY + 0.20, -3.20, 0.29, -8 }, { 2.84, -3.20, 0.29, -8 }, { 2.91, -2.90, 0.48, -4 }, { 2.98, -2.62, 0.30, -4 }, { 3.08, -2.54, 0.32, 0 }, { 3.26, -2.40, 0.56, 0 },
	{ 3.60, -2.24, 0.44, 0 }, { 3.84, -2.12, 0.29, 0 }, { 11.06, -2.12, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 52 }, { 0.18, -4.86, 0.29, 52 }, { 0.32, -4.20, 0.62, 0 }, { 0.46, -3.40, 0.29, -44 }, { U3_ + 0.10, -3.40, 0.29, -44 },
	{ WY + 0.10, -3.40, 0.60, 6 }, { WY + 0.21, -3.72, 0.29, 10 }, { 2.83, -3.72, 0.29, 10 }, { 2.90, -3.40, 0.66, 0 }, { 2.96, -3.00, 0.82, 0 },
	{ 3.01, -2.62, 0.84, 0 }, { 3.10, -1.66, 1.02, 0 }, { 3.20, -1.36, 1.60, 0 }, { 3.30, -1.28, 1.95, 0 }, { 3.46, -1.34, 1.42, 0 }, { 3.70, -1.60, 0.80, 2 }, { 3.90, -1.72, 0.29, 6 },
	{ 4.80, -1.72, 0.29, 6 }, { 4.90, -1.50, 0.44, 4 }, { 5.00, -1.30, 0.29, 4 }, { 10.80, -1.30, 0.29, 4 }, { 10.86, -1.24, 0.42, 4 }, { 10.93, -1.10, 0.29, 4 }, { 11.06, -1.10, 0.29, 4 },
}
-- podskoki: początek, koniec, wysokość (do każdego uderzenia kotek podskakuje i spada razem z młotkiem)
local SKOKI = { { 0.14, 0.44, 0.7 }, { U1_ - 0.30, U1_ + 0.03, 0.55 }, { U2_ - 0.30, U2_ + 0.03, 0.75 }, { U3_ - 0.30, U3_ + 0.04, 1.25 }, { WY + 0.02, WY + 0.20, 0.5 }, { 3.06, 3.84, 1.05 } }
-- przylot w P.SCENA, twarzą do kamery: czas, przód, w prawo kotka (na ekranie w lewo), wysokość, pochylenie całego ciała, przechył
local LOT = if GOL then { { 11.20, -0.6, 8.6, 1.4, 6, 22 }, { 11.44, -0.4, 5.6, 2.7, 0, 16 }, { 11.66, -0.2, 2.4, 1.9, -4, 6 }, { LA, 0, 0, 0, 0, 0 } }
	else { { 11.20, 0.4, 8.6, 3.0, -16, 24 }, { 11.36, 0.3, 4.6, 2.6, -12, 14 }, { 11.48, 0.2, 2.0, 1.4, -6, 6 }, { SP, 0, 0, 0, 0, 0 } }
local LAD = if GOL then LA else SP -- chwila lądowania
-- na koniec odskakuje w lewo, za krawędź ekranu, zanim kadr wróci na boisko
local ODLOT = { { 14.42, 0, 0, 0, 0, 0 }, { 14.50, 0.1, 0.6, 0.7, 10, 6 }, { 14.70, 0.8, 9.5, 2.4, 20, 24 } }
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
if GOL then
	table.insert(SKOKI, { WB + 0.02, WB + 0.32, 0.75 }) -- wybuch za plecami podrzuca kotka, a on nawet nie spojrzy
	dodaj(CIALO, {
		{ 11.19, -1.90, 0.80, 6, 20, 0, -30, 40, 20, -30, 40, 20, 0, 10 },
		{ 11.21, 0, 1.10, 0, -4, 0, 158, 24, 10, -20, 70, 10, 0, 8 }, { 11.62, 0, 1.10, 0, -6, 0, 158, 24, 10, -20, 74, 10, 0, 8 }, -- wpada z lewej z młotkiem w górze
		{ LA - 0.05, 0, 1.10, 0, -6, 0, 150, 20, 10, -10, 84, 10, 0, 6 },
		{ LA + 0.05, 0, 0.70, 0, 22, -6, 60, 30, 30, -46, 50, 10, 0, 0 }, -- ląduje w przysiadzie
		{ LA + 0.13, 0, 0.72, 0, 20, -6, 66, 34, 40, -46, 50, 10, 0, 2 },
		{ WB - 0.04, 0, 1.12, 0, -6, 0, 60, 30, 60, -28, 50, 88, 0, 4 }, -- prostuje się …
		{ WB + 0.08, 0, 1.00, 0, 10, 0, 76, 36, 50, 10, 60, 50, 0, -2 }, -- … a za nim wybucha góra
		{ WB + 0.34, 0, 0.98, 0, 8, 0, 60, 30, 70, -10, 50, 70, 0, 0 },
		{ GG - 0.10, 0, 1.12, 0, -4, 0, 60, 28, 80, 126, 6, 74, 0, 0 }, -- lewa łapa do gogli
		{ GG + 0.10, 0, 1.15, 0, -8, 0, 60, 28, 80, 146, 8, 66, 0, 8 },
		{ GG + 0.24, 0, 1.12, 0, -4, 0, 70, 24, 84, -28, 50, 88, 0, 2 },
		{ DM - 0.12, 0, 1.13, 0, -10, 4, 84, 0, 90, -28, 50, 88, 0, 8 }, -- nabiera powietrza
		{ DM, 0, 1.08, 0, 8, 4, 84, -4, 88, -28, 50, 88, 10, -4 }, -- fuuu
		{ DM + 0.24, 0, 1.07, 0, 9, 4, 84, -4, 88, -28, 50, 88, 10, -4 },
		{ MR - 0.06, 0, 1.12, 0, -4, 0, 78, 30, 84, -28, 50, 88, 0, 4 },
		{ MR + 0.10, 0, 1.15, 0, -9, -4, 110, 34, 60, -28, 50, 88, -6, 8 }, -- młotek na ramię i oczko
		{ 14.30, 0, 1.13, 0, -8, -4, 108, 34, 62, -28, 50, 88, -4, 6 }, { 14.44, 0, 0.90, 0, 14, 0, 60, 30, 60, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 168, 14, 6, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.12, 0.29, 0 }, { 11.21, 0, 0.29, -14 }, { LA, 0.10, 0.29, -18 }, { 14.68, 0.10, 0.29, -18 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
	dodaj(PRAWA, { { 11.19, -1.30, 0.29, 4 }, { 11.21, 0, 0.29, 14 }, { LA, -0.10, 0.29, 18 }, { 14.68, -0.10, 0.29, 18 }, { 14.72, -4.86, 0.29, 52 }, { 16, -4.86, 0.29, 52 } })
else
	dodaj(SKOKI, { { NL + 0.02, NL + 0.24, 0.55 }, { NL + 0.24, NL + 0.44, 0.42 }, { NL + 0.44, SK - 0.06, 0.32 } }) -- skacze na jednej nodze
	dodaj(CIALO, {
		{ 11.19, -1.92, 0.98, 6, 8, 0, 76, 10, 30, 30, 40, 40, 0, 10 },
		{ 11.21, 0, 1.10, 0, -6, 0, 88, 8, 60, 96, 20, 40, 0, 4 }, { 11.46, 0, 1.10, 0, -4, 0, 88, 6, 60, 92, 16, 44, 0, 4 }, -- leci sztywny, obie łapy na młotku
		{ SP + 0.04, 0, 0.92, 0, 4, 0, 84, 2, 64, 84, 4, 64, 0, 0 },
		{ PR - 0.10, 0, 1.00, 0, 2, 0, 84, 2, 64, 84, 4, 64, 0, 0 },
		{ PR + 0.06, 0, 0.88, 0, 14, 0, 62, 14, 74, 20, 24, 40, 0, -8 }, -- uff
		{ GL_ - 0.12, 0, 1.08, 0, -2, 4, 78, 4, 80, 10, 24, 50, 8, 0 }, -- ogląda młotek
		{ GL_ + 0.04, 0, 1.09, 0, -4, 4, 80, 4, 78, 30, 40, 50, 8, 0 },
		{ NL - 0.03, 0, 1.02, 0, 10, 4, 70, 14, 60, 40, 50, 50, 6, -16 }, -- patrzy, jak głowica spada
		{ NL + 0.05, 0, 1.18, 0, -14, 0, 110, 50, 30, 60, 40, 40, 0, 12 }, -- AU
		{ NL + 0.24, 0, 1.12, 0, 10, 0, 90, 60, 30, 34, -6, 60, 0, -2 }, -- trzyma się za stopę
		{ SK - 0.10, 0, 1.10, 0, 8, 0, 80, 56, 30, 34, -6, 60, 0, -2 },
		{ SK + 0.10, 0, 1.00, 0, 8, 6, 74, 6, 80, 14, 24, 40, 6, -8 }, -- patrzy na sam trzonek
		{ 14.30, 0, 1.02, 0, 6, 6, 74, 4, 82, 14, 24, 40, 6, -8 }, { 14.44, 0, 0.90, 0, 14, 0, 40, 30, 40, -20, 50, 60, 0, 4 }, { 14.68, 0, 1.13, 0, -9, 0, 40, 30, 40, -28, 48, 76, 0, 5 },
		{ 14.72, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 }, { 16, -4.60, 1.10, 44, 4, 0, -10, 12, 20, 10, 12, 20, 6, 0 },
	})
	dodaj(LEWA, { { 11.19, -2.12, 0.29, 0 }, { 11.21, 0, 0.29, -16 }, { SP, 0.12, 0.29, -20 }, { NL, 0.12, 0.29, -20 }, { NL + 0.10, 0.50, 0.95, -6 }, { SK - 0.12, 0.50, 0.90, -6 }, { SK, 0.12, 0.29, -20 }, { 14.68, 0.12, 0.29, -20 }, { 14.72, -4.42, 0.29, 28 }, { 16, -4.42, 0.29, 28 } })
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
-- Uderzenie w siłowaniu 0–1 (ostatnie najmocniejsze): kotek, mały młotek i olbrzym biją razem.
function P.pcha(t)
	local w = 0
	for i, s in Plan.BICIA do w = max(w, (if i == 3 then 0.45 else 0.82 + 0.06 * i) * gladko(s - 0.06, s + 0.03, t) * (1 - gladko(s + 0.14, s + 0.62, t))) end
	return w
end
-- Zamach przed uderzeniem 0–1: rośnie między uderzeniami, znika tuż przed następnym.
function P.zamach(t)
	local w = 0
	for i, s in Plan.BICIA do
		local od = if i == 1 then 5.30 else Plan.BICIA[i - 1] + 0.25
		w = max(w, (0.80 + 0.05 * i) * gladko(od, s - 0.20, t) * (1 - gladko(s - 0.13, s, t)))
	end
	return max(w, gladko(Plan.NAPINA, Plan.CIEN - 0.05, t) * (1 - gladko(10.80, Plan.PRZEBIJA, t)))
end
-- Słabość w połowie siłowania 0–1: młot stygnie, kotek na planszy traci rezon.
function P.slabo(t) return gladko(Plan.STYGNIE, 7.7, t) * (1 - gladko(Plan.ZAR, 9.05, t)) end
-- Drżenie po obronie 0–1: przechodzi z olbrzyma na kotka i cichnie.
function P.drzenie(t) return if GOL or t < 11 then 0 else (1 - 0.35 * udzial(11.6, PR, t)) * gladko(11.0, 11.1, t) * (1 - gladko(PR - 0.14, PR, t)) end

-- MŁOTEK w prawej łapie przy kowadle: czas, środek łapy w przód, wysokość, w prawo od środka piłki, kąt trzonka (0 poziomo do przodu, 90 w górę, ponad 90 za głowę)
local GZ = 0.455 * P.SKALA -- pół głowicy
local DLM = DaneS.DL * P.SKALA
local TRAF = Plan.KOW_WYS + 1.8 + GZ -- wysokość głowicy, gdy dotyka piłki na kowadle
local KUC = {
	{ 0.44, -2.9, 3.0, 1.0, 60 }, { U1_ - 0.44, -3.3, 4.9, 1.0, 118 }, { U1_ - 0.16, -3.5, 5.1, 1.0, 132 }, { U1_, -DLM, TRAF, 0, -3 }, { U1_ + 0.07, -DLM - 0.1, TRAF + 0.45, 0.05, 20 }, { U1_ + 0.17, -DLM - 0.2, TRAF + 0.30, 0.1, 16 },
	{ U2_ - 0.40, -3.4, 5.2, 1.0, 124 }, { U2_ - 0.16, -3.6, 5.5, 1.0, 142 }, { U2_, -DLM, TRAF - 0.03, 0, -4 }, { U2_ + 0.06, -DLM - 0.1, TRAF + 0.60, 0.05, 26 }, { U2_ + 0.13, -DLM - 0.2, TRAF + 0.45, 0.1, 24 },
	{ U3_ - 0.25, -3.6, 6.1, 0.9, 150 }, { U3_ - 0.11, -3.7, 6.2, 0.9, 158 }, { U3_, -DLM, TRAF - 0.10, 0, -6 }, { U3_ + 0.10, -DLM, TRAF - 0.10, 0, -6 }, { WY + 0.10, -DLM - 0.8, TRAF + 0.6, 0.5, 40 },
}
-- wielkość młotka: pojawia się w łapie
local ML = { { 0.44, 0 }, { 0.50, 1.35 }, { 0.58, 1.15 }, { if GOL then 14.68 else 14.36, 1.15 }, { if GOL then 14.72 else 14.48, 0 } } -- po obronie głowica leży na ziemi, więc znika, zanim kotek odskoczy
-- gogle: 0 na czole, 1 na oczach; skok = sprężynka
local GOG = { { GO - 0.12, 0 }, { GO - 0.02, 1.12 }, { GO + 0.05, 0.96 }, { GO + 0.12, 1 } }
if GOL then dodaj(GOG, { { GG - 0.02, 1 }, { GG + 0.08, -0.16 }, { GG + 0.18, 0.03 }, { GG + 0.26, 0 } }) else dodaj(GOG, { { SP - 0.1, 1 }, { SP + 0.02, 0.45 }, { SP + 0.12, 0.05 }, { SP + 0.2, 0 } }) end

---------------------------------------------------------------- twarz
-- czas, uśmiech z kłami 0–1, zdziwione „o” 0–1, powieki 0–1, uszy (stopnie, ujemne do tyłu), zaciśnięte zęby 0–1, wytrzeszcz 0–1 (białka i źrenice)
local MINA = {
	{ 0, 0, 0, 0, 0, 0, 0 }, { 0.16, 0, 1, 0, 8, 0, 1 }, { 0.40, 0, 1, 0, 8, 0, 1 }, { 0.52, 1, 0, 0, 6, 0, 1 }, { U1_ - 0.12, 1, 0, 0, 4, 0, 1 }, { U1_ - 0.03, 0, 0, 0.35, -14, 1, 0 }, { U1_ + 0.12, 0, 0, 0.35, -10, 1, 0 }, { U1_ + 0.3, 1, 0, 0, 4, 0, 1 },
	{ U2_ - 0.12, 1, 0, 0, 4, 0, 1 }, { U2_ - 0.03, 0, 0, 0.4, -18, 1, 0 }, { U2_ + 0.10, 0, 0, 0.4, -12, 1, 0 }, { U2_ + 0.22, 1, 0, 0, 6, 0, 1 }, { U3_ - 0.08, 1, 0, 0, 10, 0, 1 }, { U3_ - 0.02, 0, 0, 0.5, -28, 1, 0 }, { U3_ + 0.08, 0, 0, 0.5, -24, 1, 0 },
	{ WY + 0.08, 1, 0, 0, -8, 0, 1 }, { GO, 1, 0, 0, -8, 0, 0 }, { 5.0, 1, 0, 0, -8, 0, 0 }, { 11.0, 1, 0, 0, -4, 0, 0 },
}
if GOL then
	dodaj(MINA, { { WB + 0.03, 1, 0, 0, -26, 0, 0 }, { WB + 0.30, 1, 0, 0, -6, 0, 0 }, { GG + 0.10, 1, 0, 0, 8, 0, 1 }, { DM - 0.14, 1, 0, 0, 6, 0, 1 }, { DM - 0.06, 0, 1, 0.45, -4, 0, 0 }, { DM + 0.24, 0, 1, 0.45, -6, 0, 0 }, { DM + 0.32, 1, 0, 0, 6, 0, 0 }, { 14.40, 1, 0, 0, 6, 0, 0 }, { 14.68, 1, 0, 0, 6, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
else
	dodaj(MINA, { { 11.10, 0, 0, 0, -20, 1, 0.6 }, { 11.24, 0, 0, 0, -20, 1, 1 }, { PR - 0.06, 0, 0, 0, -16, 1, 1 }, { PR + 0.06, 0, 1, 0.55, -10, 0, 0 }, { GL_ - 0.14, 0, 0, 0.2, 0, 0, 0 }, { GL_, 0, 0, 0, 4, 0, 1 }, { GL_ + 0.10, 0, 1, 0, 8, 0, 1 }, { NL - 0.01, 0, 1, 0, 4, 0, 1 },
		{ NL + 0.03, 0, 0, 1, -40, 1, 0 }, { NL + 0.22, 0, 0, 1, -34, 1, 0 }, { NL + 0.30, 0, 0, 0, -30, 1, 1 }, { SK - 0.06, 0, 0, 0, -26, 1, 1 }, { SK + 0.06, 0, 0, 0.45, -22, 0, 0 }, { 14.68, 0, 0, 0.45, -22, 0, 0 }, { 14.72, 0, 0, 0, 0, 0, 0 } })
end
-- czas, brwi widać 0–1, kąt (dodatni: groźne, ujemny: smutne), wyżej
local BRWI = { { 0.10, 0, 0, 0 }, { 0.18, 1, -8, 0.10 }, { 0.44, 1, -6, 0.08 }, { 0.56, 1, 16, 0 }, { U3_ - 0.3, 1, 18, 0.04 }, { U3_, 1, 24, -0.04 }, { WY + 0.1, 1, 14, 0.04 }, { GO, 1, 22, 0.10 }, { 11.0, 1, 22, 0.10 } }
if GOL then dodaj(BRWI, { { GG - 0.04, 1, 20, 0.10 }, { GG + 0.12, 1, 12, 0.04 }, { MR, 1, 12, 0.04 }, { 14.66, 1, 12, 0.04 }, { 14.72, 0, 0, 0 } }) else dodaj(BRWI, { { 11.2, 1, -10, 0.12 }, { PR, 1, -12, 0.12 }, { NL, 1, -20, 0.14 }, { SK, 1, -22, 0.06 }, { 14.68, 1, -20, 0.06 }, { 14.72, 0, 0, 0 } }) end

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
	s.kowal = if wzor then wzor.kowal else Dane == DaneK -- strzelec, a nie bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if s.kowal then s.cs = {} end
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
			if not (c.k:find("Leg") or c.k:find("Foot") or s.kowal and c.k:find("Tail")) then -- ogon strzelca wystawałby spod ramki planszy
				local m, b = c.m:Clone(), c.b or c.m.Size / wzor.k
				m.Size, m.Parent = b * skala, dom
				wpisz(m, c.k, b, c.n, c.os)
			end
		end
	else
		for _, d in if s.kowal then DaneS.siatki else {} do
			local m, b = siatka(d, DaneS.barwy, skala, dom)
			wpisz(m, d.kosc, b, d.cz, d.os and V3(d.os[1], d.os[2], d.os[3]))
		end
		for _, d in Dane.siatki do
			if d.boisko then continue end -- nieruchome gogle kotka z boiska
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
		if s.kowal then -- iskry nad młotkiem
			s.iskry = {}
			for i = 1, 6 do s.iskry[i] = klocek(V3(0.1, 0.1, 0.1), L.E(hex(({ "FFF3B0", "FFB52E", "FF6A12" })[i % 3 + 1])), Enum.Material.Neon) end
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
-- dłoń, która trzyma młotek: p środek łapy, wzdl kierunek trzonka (od łapy do głowicy), bije: w którą stronę patrzy czoło głowicy
local function dlonMl(p, wzdl, bije)
	local z = -wzdl.Unit
	local y = -(bije - z * bije:Dot(z)).Unit
	return CFrame.fromMatrix(p, y:Cross(z), y, z)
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
-- GOGLE. x: 0 na czole, 1 na oczach
function P:_gogle(R, x)
	local os = self.cs.Gogle.os
	local w = V3(1, 1 + 0.12 * max(0, x), 1)
	self:_czesc(R, "Gogle", R.Head * CF((os + V3(0, -0.40 * x, 0)) * self.k) * KAT(rad(-5 * (1 - x)), 0, 0) * CF(-os * w * self.k), w)
end
-- MŁOTEK w łapie. s: wielkość, zsun: o ile głowica zsunęła się z trzonka (skala 1), wolna: CFrame środka głowicy, gdy już spada
function P:_mlotek(R, s, zsun, wolna)
	local K = self.k
	if s < 0.05 then
		self:_czesc(R, "MlTrzon")
		self:_czesc(R, "MlGlowa")
		return R.RightHand.Position
	end
	local t, g = self.cs.MlTrzon.os, self.cs.MlGlowa.os
	local lapa = R.RightHand * CF(t * K)
	self:_czesc(R, "MlTrzon", lapa * CF(-t * s * K), JEDEN * s)
	local gl = wolna or lapa * CF((g - t) * s * K) * CF(0, 0, -(zsun or 0) * K) * KAT(rad(-30 * (zsun or 0)), 0, 0)
	self:_czesc(R, "MlGlowa", gl * CF(-g * s * K), JEDEN * s)
	return gl.Position
end
-- TWARZ. x: { oczy = wytrzeszcz 0–1, zr (wielkość źrenicy), cel (punkt, na który patrzy, w tym samym układzie co R), zeby 0–1, usmiech, zdziwiony, brwi = { widać, kąt, wyżej } }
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
		if b[1] > 0.02 then self:_naTwarzy(R, "Brew" .. l, V3(1.1, mix(0.3, 1.25, b[1]), 1.35), V3(0.43 * z, 1.15 + b[3], -0.89), z * b[2]) else self:_naTwarzy(R, "Brew" .. l) end
	end
	local u, zb = x.usmiech, x.zeby
	self:_naTwarzy(R, "Pysk", if u > 0.04 and zb < 0.5 then V3(mix(0.55, 1, u), max(0.12, u), 1) else nil)
	self:_naTwarzy(R, "Zeby", if zb >= 0.5 then V3(0.9 + 0.1 * zb, 1, 1) else nil, V3(0, 0.44 + (x.dzwoni or 0.012) * sin((x.drzy or 0) * 1.7), -0.82))
	self:_naTwarzy(R, "Dmuch", if u <= 0.04 and zb < 0.5 and x.zdziwiony > 0.05 then V3(1.15, 1.25, mix(0.8, 1.05, x.zdziwiony)) else nil)
	self:_naTwarzy(R, "Policzki")
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	if self.kowal then return self:_portret(R, gl, t, otw) end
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
-- PORTRET STRZELCA. Zapowiedź: młotek przy policzku, uśmiech z kłami, iskry nad głowicą. Starcie: gogle na oczach, młotek bije w tych samych chwilach co olbrzym.
local LEWA_P = { 21, -34, 85, 0.03, -32 }
local WEJSCIE, STARCIE = 0.62, 2.2 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_portret(R, gl, w, otw)
	local te = if w < 3 then w + WEJSCIE else w + STARCIE
	local K = self.k
	local starcie = w >= 3
	local pc = if starcie then P.pcha(te) else 0
	local zam = if starcie then P.zamach(te) else 0
	self:_reka(R, "Right", 60, 10, 70, 0.2, 0)
	self:_reka(R, "Left", LEWA_P[1], LEWA_P[2], LEWA_P[3], LEWA_P[4], LEWA_P[5])
	local prawo, gora, przod = gl.RightVector, gl.YVector, gl.LookVector
	local x = if starcie then 1 else L.sprezyscie(udzial(0.10, 0.46, w))
	local p, wzdl
	if starcie then -- zamach: młotek w górę i do tyłu; uderzenie: w dół, w stronę widza
		p = V3(0.96 + 0.16 * zam, -1.78 + 0.34 * zam - 0.10 * pc, -1.02 - 0.16 * pc)
		local a = rad(mix(20, -16, zam) + 46 * pc + 1.2 * sin(37 * te))
		wzdl = gora * cos(a) - prawo * (0.55 * sin(a)) + przod * (0.8 * max(0, sin(a))) + prawo * 0.10
	else
		p = V3(0.98, -1.86 - 0.9 * (1 - x) + 0.02 * sin(2.4 * w), -1.02)
		wzdl = gora + prawo * (0.10 + 0.05 * sin(3.1 * w))
	end
	self:_siegnij(R, dlonMl(gl * (p * K), wzdl, -prawo), 1)
	self:_dodatki(R, w, mix(-14, 4, otw) - 14 * pc - (if starcie then 24 * P.slabo(te) else 0))
	local sr = self:_mlotek(R, (if starcie then 1.12 else 1.12 * L.sprezyscie(udzial(0.12, 0.36, w))))
	for i, q in self.iskry do -- iskry tryskają znad głowicy
		local u = if starcie then pc * (1 - P.slabo(te)) else gladko(0.3, 0.5, w) * (1 - gladko(1.9, 2.1, w)) * 0.8
		q.Transparency = if u > 0.05 then 0 else 1
		if u > 0.05 then
			local f = (1.1 * w + i / 6) % 1
			local b = 0.10 * K * u * (1 - f) * (0.7 + 0.6 * L.los(i, 3))
			q.Size = V3(b, b, b)
			q.CFrame = CF(sr + prawo * ((L.los(i, 1) - 0.5) * (0.5 + 0.7 * f) * K) + gora * ((0.40 + 0.75 * f) * K) + przod * (0.1 * K)) * gl.Rotation
		end
	end
	self:_gogle(R, if starcie then 1 else 0)
	local sl = if starcie then P.slabo(te) else 0
	local bum = max(gladko(0.35, 0.5, pc), gladko(0.5, 0.6, sl))
	self:_twarz(R, { oczy = if starcie then 0 else otw, zr = 0.72, cel = gl * V3(-0.3 * K, 0, -8 * K), zeby = bum, drzy = te * 40, usmiech = if starcie then 1 else gladko(0.40, 0.56, w), zdziwiony = 0, brwi = { 1, mix(20 + 8 * pc, -20, sl), if starcie then 0.13 - 0.05 * pc + 0.08 * sl else 0.0 } })
	for _, q in self.pow do
		local h = if starcie then 0 else 0.56 * (1 - otw)
		q.rz.Transparency, q.sw.Transparency = 1, 1
		q.lid.Transparency = if h < 0.02 then 1 else 0
		q.lid.Size = V3(0.50, max(0.02, h), 0.04) * K
		q.lid.CFrame = gl * CF(V3(q.x, 0.41 - h / 2, -0.89) * K)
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
	local d = P.drzenie(t)
	local mied = CFrame.lookAlong(self.O + self.f * (k[2] + lot(t, 2) + 0.16 * pc) + self.r * (lot(t, 3) + 0.13 * d * sin(86 * t)) + V3(0, k[3] + sk + lot(t, 4) + 0.02 * od - 0.06 * pc + 0.08 * d * abs(sin(35 * t)), 0), przod) * KAT(rad(-k[5] * 0.35 - lot(t, 5) - 3 * pc), 0, rad(lot(t, 6) + 3 * d * sin(93 * t)))
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-k[5] * 0.75 - 7 * pc), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	local ob, po = -klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13), klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14) + 5 * P.pcha(t)
	local d = P.drzenie(t)
	return tul * self:_od("UpperTorso", "Head") * KAT(0, rad(ob + 5 * d * sin(97 * t)), 0) * KAT(rad(po), 0, rad(1.5 * od + 6 * d * sin(83 * t + 1)))
end
-- O ile łapa się wydłuża (prawa, lewa): krótka łapa kotka nie wystaje zza dużej głowy, więc wyciągnięta trochę rośnie.
local SIEGA = { { 0.14, 0, 0 }, { 0.30, 0.34, 0.1 }, { WY, 0.2, 0.1 }, { WY + 0.16, 0.1, 0.46 }, { GO + 0.04, 0.1, 0.46 }, { 2.98, 0.1, 0 }, { 3.5, 0, 0 }, { 3.70, 0.36, 0 }, { Plan.ZAMACH, 0.40, 0 }, { 5.0, 0.55, 0 }, { 5.3, 0.46, 0 }, { 10.3, 0.46, 0 }, { 10.76, 0.30, 0 }, { 10.92, 0.70, 0 }, { 11.1, 0.66, 0 } }
if GOL then dodaj(SIEGA, { { 11.22, 0.36, 0 }, { LA, 0.30, 0 }, { GG - 0.22, 0.2, 0 }, { GG - 0.10, 0.2, 0.44 }, { GG + 0.10, 0.2, 0.44 }, { GG + 0.24, 0.2, 0 }, { 14.6, 0.2, 0 }, { 14.7, 0, 0 } }) else dodaj(SIEGA, { { 11.3, 0.2, 0.30 }, { PR - 0.1, 0.2, 0.30 }, { PR + 0.1, 0.1, 0 }, { NL + 0.2, 0.1, 0.25 }, { SK, 0.1, 0 }, { 14.6, 0, 0 }, { 16, 0, 0 } }) end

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

-- Chwile, w których młotek musi być dokładnie w miejscu: kowadło, popis po golu, dzwonienie i gapienie się na głowicę po obronie.
-- Pozycje w scenie końcowej, od stawu tułowia (skala 1): czas, w prawo kotka, w górę, w przód, trzonek: w prawo, w górę, w przód
local TRZYMA = if GOL
	then { { LA + 0.12, 1.28, 0.42, 0.70, 0.40, 1, 0.10 }, { WB + 0.06, 1.34, 0.36, 0.72, 0.60, 1, 0.20 }, { GG, 1.30, 0.44, 0.70, 0.34, 1, 0.05 }, { DM - 0.16, 1.14, -0.24, 0.98, 0.06, 1, 0.24 }, { DM, 1.00, -0.42, 1.04, -0.10, 1, 0.34 }, { DM + 0.26, 1.00, -0.42, 1.04, -0.10, 1, 0.34 }, { MR + 0.04, 1.36, 0.62, 0.60, 0.42, 1, -0.24 }, { 14.44, 1.36, 0.62, 0.60, 0.42, 1, -0.24 } }
	else { { 11.20, 0.62, 0.16, 1.02, 0.55, 1, 0.20 }, { PR, 0.62, 0.16, 1.02, 0.55, 1, 0.20 }, { GL_ - 0.14, 1.00, 0.34, 0.95, 0.30, 1, 0.20 }, { GL_, 1.00, 0.36, 0.95, 0.26, 1, 0.34 }, { NL - 0.04, 1.02, 0.30, 0.95, 0.30, 1, 0.26 }, { NL + 0.10, 1.30, 0.60, 0.70, 0.60, 1, 0 }, { SK - 0.10, 1.30, 0.56, 0.72, 0.60, 1, 0 }, { SK + 0.12, 0.98, 0.34, 0.98, 0.16, 1, 0.20 }, { 14.44, 0.98, 0.32, 0.98, 0.16, 1, 0.20 } }
function P:_chwyt(R, t)
	local K, T = self.k, R.UpperTorso
	local a = gladko(0.42, 0.54, t) * (1 - gladko(WY + 0.02, WY + 0.16, t))
	if a > 0 then
		local th = rad(klucze(KUC, t, 5))
		local p = self.O + self.f * klucze(KUC, t, 2) + self.r * (0.3 * K + klucze(KUC, t, 4)) + Y * klucze(KUC, t, 3)
		local dr = 0
		for _, u in Plan.KUJE do if t > u then dr = exp(-14 * (t - u)) * sin(75 * (t - u)) end end -- młotek dźwięczy w łapie
		self:_siegnij(R, dlonMl(p + Y * (0.10 * dr), self.f * cos(th) + Y * sin(th), self.f * sin(th) - Y * cos(th)), a)
	end
	if t < OD or t > DO then return end
	a = gladko(if GOL then LA + 0.02 else 11.2, if GOL then LA + 0.16 else 11.21, t) * (1 - gladko(14.40, 14.50, t))
	if a > 0 then
		local k = {}
		for i = 2, 7 do k[i] = klucze(TRZYMA, t, i) end
		local d = P.drzenie(t)
		local p = T * (V3(k[2] + 0.05 * d * sin(91 * t), k[3] + 0.06 * d * sin(79 * t + 1), -k[4]) * K)
		self:_siegnij(R, dlonMl(p, T:VectorToWorldSpace(V3(k[5] + 0.16 * d * sin(88 * t), k[6], -k[7])), -T.XVector), a)
	end
end
-- (obrona) głowica zsuwa się z trzonka, spada na lewą łapę i odbija się obok
function P:_glowica(t, skad, stopa)
	local od = GL_ + 0.12
	if GOL or t < od or t > DO then return nil end
	local bok, przod = -self.r, self.f -- w scenie końcowej self.f patrzy na kamerę
	local na = stopa + Y * 0.55 + przod * 0.45
	local q = t - NL
	if q <= 0 then
		local x = udzial(od, NL, t)
		return CF(skad:Lerp(na, x) + Y * (4 * 0.55 * x * (1 - x) + (skad.Y - na.Y) * (x - x * x))) * CFrame.lookAlong(Vector3.zero, self.f) * KAT(0, 0, 2.6 * x)
	end
	local x = min(1, q / 0.34)
	local kon = V3(na.X, 0.62, na.Z) + bok * 1.5 + przod * 0.7
	return CF(na:Lerp(kon, x) + Y * (4 * 0.9 * x * (1 - x)) + Y * (0.22 * abs(sin(pi * udzial(0.34, 0.54, q))))) * CFrame.lookAlong(Vector3.zero, self.f) * KAT(0, 0.5 * x, 2.6 + (pi - 2.6 + pi / 2) * wyjscie(x, 2))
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
	if self.kowal then self:_chwyt(R, t) end
	R.Head = self:_glowa(t, tul, od)
	local d = P.drzenie(t)
	self:_dodatki(R, t, klucze(MINA, t, 5) + 27 * d * sin(88 * t), 20 * gladko(2.6, 3.0, t) * (1 - gladko(3.5, 4.2, t)) + 16 * d * sin(74 * t), -12) -- ogon nad trawą
	do
		local z = klucze(MINA, t, 4)
		for i, o in self.oczy do
			local h = 0.56 * (if GOL and i == 1 then max(z, gladko(MR, MR + 0.05, t) * (1 - gladko(MR + 0.30, MR + 0.36, t))) else z) -- oczko do kamery
			o.lid.Transparency, o.a.Transparency, o.b.Transparency = if h < 0.017 then 1 else 0, 1, 1
			o.lid.Size = V3(0.50, max(0.02, h), 0.05) * K
			o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.15 - h / 2, -0.90) * K))
		end
	end
	-- nogi: stopa stoi obok osi ciała po swojej stronie, więc przy obrocie idzie za nim; w locie wisi pod miednicą
	local przod = self.f * cos(rad(kk[4])) + self.r * sin(rad(kk[4]))
	local wisi = if t > OD and t < DO then 1 - gladko(LAD - 0.10, LAD, t) * (1 - gladko(14.43, 14.50, t)) else 0
	local lustro = if P.STRONA < 0 then gladko(0.12, 0.42, t) * (1 - gladko(WY, WY + 0.20, t)) else 0 -- kamera z prawej: stopy odwracają się w drugą stronę
	local lewa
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
		if i == 2 then lewa = self.O + self.r * (-0.3 * K) end -- tu leży lewa łapa, gdy spada na nią głowica
		local lotna = max(wisi, if i == 1 then gladko(2.98, 3.12, t) * (1 - gladko(3.60, 3.84, t)) else 0)
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lotna)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lotna)) * KAT(rad(kat), 0, 0)
	end
	if self.kowal then
		local s = klucze(ML, t, 2)
		local zs = if GOL or t > DO then 0 else 0.42 * gladko(GL_ - 0.06, GL_ + 0.12, t)
		local ml = R.RightHand * CF(0, -0.02 * K, 0)
		local gdzie = ml * V3(0, 0, -(DaneS.DL * s + zs) * K)
		self.glowica = self:_mlotek(R, s, zs, self:_glowica(t, gdzie, lewa))
		self:_gogle(R, klucze(GOG, t, 2) + 0.16 * d * sin(79 * t)) -- gogle podskakują na czole
		local cel = if naScenie or t < U1_ - 0.2 then L.gdzieKamera() else nil
		if cel and not naScenie then cel = L.doSceny(cel) end
		if not GOL and naScenie and t > PR and t < SK then cel = self.glowica elseif not cel and t < WY + 0.3 then cel = self.O + self.r * 0.48 + Y * (if t > U3_ then 4 else 2) end
		self:_twarz(R, { oczy = klucze(MINA, t, 7), zr = 0.62, cel = cel or R.Head * V3(0, 0.87 * K, -9), zeby = klucze(MINA, t, 6), dzwoni = 0.012 + 0.05 * d, drzy = t * 60 * max(d, 0.4), usmiech = klucze(MINA, t, 2), zdziwiony = klucze(MINA, t, 3), brwi = { klucze(BRWI, t, 2), klucze(BRWI, t, 3), klucze(BRWI, t, 4) } })
	end
	self:_poloz(R)
	self.dlon = R.RightHand * CF(0, -0.22 * K, 0)
	self.glowa = R.Head
end
return P
