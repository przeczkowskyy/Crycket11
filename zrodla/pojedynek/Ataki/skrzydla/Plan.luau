-- BUTTERFLY EFFECT, wspólny plan: chwile sceny i droga ZŁOTEGO MOTYLKA. Czyta go strzał (Strzal.luau) i kotek (Kot.luau), dlatego własnych kopii tych liczb nikt nie robi.
-- Wszystko zależy tylko od t. Ten plik nie może wczytywać Uklad.luau na samej górze (Uklad wczytuje Kot, a Kot wczytuje Plan), więc robi to dopiero w zloty().
--
-- P.zloty(t, o) → p, przod, gora, a, s, boisko
--   p: miejsce (Vector3), przod: w którą stronę leci albo siedzi, gora: gdzie ma grzbiet, a: kąt skrzydeł w radianach (0 płasko, pi/2 złożone do góry), s: wielkość (0 = nie ma go)
--   boisko = false: p jest w układzie sceny (jak U.O i U.B0); true: już na boisku (L.naBoisku)
--   o (wszystko opcjonalne, na boisku): nos = CFrame czubka nosa kotka (−Z przed siebie), lapa = Vector3 miejsca na łapie, bramkarz = CFrame czubka nosa bramkarza, pilka = Vector3 środka piłki w scenie
--   Bez `o` liczy miejsca przybliżone, dokładnie wystarczające, żeby kotek wiedział, gdzie patrzeć.
-- Umowa z Kot.luau:
--   do 1,92 kotek stoi tam, gdzie zawsze na początku (−4,6 przed U.O, środek głowy ok. 4,05 nad ziemią): motylek krąży wokół tej głowy;
--   (gol) Strzal.ujecie w każdej klatce podaje Kot.SCENA = { miejsce, przód, prawo } na boisku, tak jak w lotosie: tam kotek ma wylądować w P.KOT_LADUJE, przodem do kamery;
--   nos i łapę strzał czyta z części „Head” i „RightHand” kotka, więc nic nie trzeba podawać. Na nosie złoty siada w P.NOS, na prawej łapie (obrona) w P.NA_LAPIE.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, mix, klucze, wyjscie = L.gladko, L.udzial, L.mix, L.klucze, L.wyjscie
local V3, CF = Vector3.new, CFrame.new
local sin, cos, pi, rad, min, max, abs = math.sin, math.cos, math.pi, math.rad, math.min, math.max, math.abs
local Y = Vector3.yAxis
local TAU = 2 * pi
local GOL = Czas.GOL

local P = {
	WYLOT = 0.10, -- złoty wychyla się zza głowy kotka
	NOS_KOTKA = 0.90, -- na chwilę zawisa kotkowi przed oczami
	SIADA = 1.28, -- siada na piłce
	SKLADA_SKRZYDLA = 1.36, UNIOSL = 1.70, -- powoli unosi skrzydła i zastyga
	MACH = 1.92, -- JEDNO MACHNIĘCIE: od tej chwili złoty krąg biegnie po trawie
	ZRYW = 2.00, PELNO = 2.75, -- z trawy zrywają się zielone: 2, 4, 8, 16 …
	WCIAGA = 2.72, -- rój wiruje i wciąga się w piłkę
	KOP = Czas.U1, -- 3,10 kopnięcie
	SKLADA = 3.62, -- rój składa się w zarys skrzydeł
	OLBRZYM = 4.06, OCZY = 4.16, -- skrzydła na całą szerokość; oczy otwierają się chwilę później
	NURKUJE = 4.42, -- składa skrzydła i pikuje
	UDERZA = Czas.KON, -- 5,00
	BICIA = { 5.62, 6.38, 7.12 }, -- siłowanie: w tych chwilach skrzydła uderzają najmocniej (podmuch odpycha bramkarza)
	SYPIE = 7.55, ZGASL = 8.50, -- olbrzym rozsypuje się i gaśnie, na piłce zostaje tylko złoty
	MACH2 = 9.30, -- drugie maleńkie machnięcie
	ODRADZA = 9.42, -- olbrzym wraca, większy, oczy płoną
	BICIA2 = { 9.98 }, -- jedno uderzenie po powrocie
	NAPINA = 10.35, -- wielki zamach skrzydeł
	KLASK = 10.92, -- klaśnięcie: piłka wystrzelona (Czas.KR)
	SIATKA = 11.32, -- (gol) piłka w siatce, z bramki wylatuje chmura motyli
	HERB = 11.70, -- (gol) olbrzym siada nad bramką, przodem do gracza
	KOT_LADUJE = 11.90, -- (gol) kotek ląduje przed bramką
	MRUGA = 12.20, -- (gol) olbrzym puszcza oko
	NOS = 12.45, -- (gol) złoty siada kotkowi na nosie: zez
	ROZSYPUJE = 12.95, -- (gol) olbrzym rozsypuje się na motyle
	BLAKNIE = 11.00, -- (obrona) Czas.SM: olbrzym blednie, motyle opadają jak liście
	NA_BRAMKARZU = 12.05, ZWIEWA = 12.95, -- (obrona) złoty siada bramkarzowi na nosie i ucieka
	NA_LAPIE = 14.70, -- (obrona) wraca kotkowi na prawą łapę
}

-- Machnięcie małego motylka: x to część okresu 0–1 (0 skrzydła w górze, ok. 0,30 na dole). W dół szybko, w górę wolniej, z krótkim zatrzymaniem u góry.
local GORA, DOL = rad(80), rad(4)
local function miekko(x) return x * x * (3 - 2 * x) end
function P.machniecie(x)
	x %= 1
	if x < 0.10 then return GORA elseif x < 0.34 then return mix(GORA, DOL, miekko((x - 0.10) / 0.24)) elseif x < 0.42 then return DOL end
	return mix(DOL, GORA, miekko((x - 0.42) / 0.58))
end
-- Ile machnięć minęło: gra przyspiesza rozbieg i siłowanie (Tempo.luau), więc tam motylki machają w scenie wolniej
local FAZA = { { 0, 0 }, { P.SIADA, 5.6 }, { P.MACH, 7.0 }, { 2.62, 9.4 }, { P.KOP, 12.0 }, { P.UDERZA, 23.0 }, { 5.7, 25.6 }, { 9.42, 34.0 }, { 10.6, 37.4 }, { 11.32, 41.0 }, { 13.05, 49.5 }, { 16, 56.0 } }
function P.faza(t) return klucze(FAZA, t, 2) end

local U -- wczytany dopiero przy pierwszym pytaniu
local function uklad()
	U = U or require(script.Parent.Uklad)
	return U
end
-- droga wokół głowy: czas, wzdłuż strzału, w prawo, wysokość (od U.O); ostatni punkt to czubek piłki
local KRAZY = {
	{ 0.10, -4.30, 1.70, 4.40 }, { 0.26, -5.20, 1.10, 6.35 }, { 0.44, -6.10, -1.20, 6.00 }, { 0.62, -4.90, -2.75, 4.55 }, { 0.78, -2.80, -1.70, 4.75 }, { 0.90, -2.20, -0.10, 4.35 },
	{ 0.98, -2.00, 0.25, 4.45 }, { 1.10, -0.90, 0.55, 3.10 }, { 1.18, -0.10, 0.50, 2.45 }, { P.SIADA, 0, 0.48, 1.80 },
}
-- skrzydła na piłce: czas, kąt w stopniach
local NA_PILCE = {
	{ P.SIADA, 22 }, { P.SKLADA_SKRZYDLA, 30 }, { P.UNIOSL, 86 }, { P.MACH - 0.12, 88 }, { P.MACH, 0 }, { P.MACH + 0.14, 2 }, { P.MACH + 0.42, 46 }, { 2.62, 40 }, { P.KOP, 66 }, { P.KOP + 0.10, 80 }, { P.SKLADA, 78 }, { P.SKLADA + 0.2, 20 }, { P.OLBRZYM, 4 },
}
local SAM = { { P.SYPIE, 20 }, { P.ZGASL, 8 }, { 8.72, 12 }, { P.MACH2 - 0.10, 86 }, { P.MACH2 - 0.06, 88 }, { P.MACH2, 0 }, { P.ODRADZA, 4 } } -- został sam: skrzydła opadły, a potem jeszcze raz w górę
local function zlamek(tab, t) return rad(klucze(tab, t, 2)) end
local function poziom(v, inaczej)
	v *= V3(1, 0, 1)
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end

local function krazy(t)
	local u = uklad()
	local function w(q) return u.O + u.F * klucze(KRAZY, q, 2) + u.R * klucze(KRAZY, q, 3) + Y * klucze(KRAZY, q, 4) end
	local f = P.faza(t)
	local luz = gladko(P.WYLOT, P.WYLOT + 0.2, t) * (1 - gladko(P.SIADA - 0.16, P.SIADA, t))
	-- chwiejny lot: przy każdym machnięciu podskakuje, między nimi opada i zarzuca go na boki
	local p = w(t) + Y * (0.34 * luz * sin(TAU * (f - 0.30))) + u.R * (0.26 * luz * sin(TAU * 0.5 * f + 1)) + u.F * (0.18 * luz * sin(TAU * 0.37 * f))
	local przod = poziom(w(min(P.SIADA, t + 0.05)) - w(t - 0.05), u.F)
	przod = przod:Lerp(P.kierunek(), gladko(1.02, P.SIADA, t)).Unit
	local a = mix(P.machniecie(f), rad(22), gladko(P.SIADA - 0.08, P.SIADA, t))
	return p, przod, Y, a, gladko(P.WYLOT - 0.02, P.WYLOT + 0.10, t), false
end
-- na piłce siedzi bokiem do kamery stojącej za kotkiem z lewej, wtedy widać i złożone, i rozłożone skrzydła
function P.kierunek()
	local u = uklad()
	return (u.F * 0.50 + u.R * 0.86).Unit
end

function P.zloty(t, o)
	local u = uklad()
	if t < P.SIADA then return krazy(max(t, P.WYLOT)) end
	local pil = o and o.pilka
	if t < P.OLBRZYM + 0.10 then -- na piłce: jedno machnięcie, potem trzyma się jej w locie i staje się sercem olbrzyma
		pil = pil or (if t <= P.KOP then V3(u.B0.X, u.RP, u.B0.Z) else u.B0:Lerp(u.PK, udzial(P.KOP, P.UDERZA, t)) + Y * (3 * sin(pi * udzial(P.KOP, P.UDERZA, t))))
		local przysiad = 0.07 * gladko(P.UNIOSL - 0.2, P.UNIOSL, t) * (1 - gladko(P.MACH - 0.10, P.MACH, t)) - 0.16 * gladko(P.MACH - 0.04, P.MACH + 0.04, t) * (1 - gladko(P.MACH + 0.06, P.MACH + 0.30, t))
		local tyl = 0.55 * gladko(P.KOP - 0.05, P.KOP + 0.15, t) -- w locie zsuwa się na tył piłki, do kamery
		local gora = (Y - u.F * tyl).Unit
		return pil + gora * (u.RP - przysiad), P.kierunek():Lerp(u.F, gladko(2.7, P.KOP, t)).Unit, gora, zlamek(NA_PILCE, t), 1 - gladko(P.OLBRZYM - 0.04, P.OLBRZYM + 0.10, t), false
	end
	pil = pil or u.PK
	local ku = u.BRAMA.ZVector -- z bramki do strzelca
	if t < (if GOL then P.SIATKA else P.BLAKNIE) then -- olbrzym: złotego widać tylko wtedy, gdy olbrzym zgasł
		local sam = gladko(P.SYPIE + 0.25, P.ZGASL - 0.25, t) * (1 - gladko(P.MACH2 + 0.04, P.ODRADZA + 0.02, t))
		local gora = (Y + ku * 0.80).Unit -- pochylony do kamery, trochę większy: przez chwilę jest bohaterem i nie może zginąć między łapami obrony
		return pil + gora * (u.RP + 0.12), (Y * 0.85 + u.BRAMA.XVector * 0.35 - ku * 0.6).Unit, gora, zlamek(SAM, t), 1.5 * sam, false
	end
	local f = P.faza(t)
	local chwieje = Y * (0.36 * sin(TAU * (f - 0.3))) + u.BRAMA.XVector * (0.34 * sin(TAU * 0.41 * f)) + ku * (0.22 * sin(TAU * 0.29 * f + 1))
	if GOL then -- z siatki prosto na nos kotka
		local nos = o and o.nos or u.BRAMA * CF(-3.4, 3.4, 9.0) * CFrame.Angles(0, pi, 0)
		local od, cel = u.BRAMA * V3(u.HIT.X, 3.6, 0.6), nos.Position
		local x = udzial(P.SIATKA + 0.06, P.NOS, t)
		local q = 1 - (1 - x) ^ 1.7
		local function w(k) return od:Lerp(cel, k) + (Y * 3.0 + u.BRAMA.XVector * 1.6 * cos(3 * k)) * (4 * k * (1 - k)) end
		local luz = gladko(0, 0.12, x) * (1 - gladko(0.80, 1, x))
		local siedzi = gladko(0.90, 1, x)
		local oddech = rad(38 + 24 * sin(TAU * 0.9 * (t - P.NOS)))
		return w(q) + chwieje * luz, poziom(w(min(1, q + 0.04)) - w(q - 0.04), ku):Lerp(Y, siedzi).Unit, Y:Lerp(nos.LookVector, siedzi).Unit, -- na nosie siedzi grzbietem do widza, głową do góry: wtedy widać całe skrzydła
			mix(P.machniecie(f), oddech, siedzi), gladko(0, 0.10, x) * (1 - 0.22 * siedzi), true
	end
	-- obrona: wyfruwa z gasnącego olbrzyma, siada bramkarzowi na nosie, ucieka i wraca kotkowi na łapę
	local nosB = o and o.bramkarz or u.STOI * CF(1.5, 4.6, 1.4) * CFrame.Angles(0, pi, 0)
	local lapa = o and o.lapa or L.P(u.O + u.R * 1.2 + Y * 3.6)
	local gdzieB = nosB.Position
	if t < P.ZWIEWA then
		local x = udzial(P.BLAKNIE + 0.10, P.NA_BRAMKARZU, t)
		local od = L.P(u.PK) + Y * 0.9
		local function w(k) return od:Lerp(gdzieB, k) + (Y * 3.4 + ku * 1.6) * (4 * k * (1 - k)) end
		local q = 1 - (1 - x) ^ 1.6
		local luz, siedzi = gladko(0, 0.12, x) * (1 - gladko(0.82, 1, x)), gladko(0.90, 1, x)
		local oddech = rad(40 + 30 * sin(TAU * 0.9 * (t - P.NA_BRAMKARZU)))
		return w(q) + chwieje * luz, poziom(w(min(1, q + 0.04)) - w(q - 0.04), ku):Lerp(Y, siedzi).Unit, Y:Lerp(nosB.LookVector, siedzi).Unit, mix(P.machniecie(f), oddech, siedzi), gladko(0, 0.12, x) * (1 - 0.15 * siedzi), true
	end
	local x = udzial(P.ZWIEWA, P.NA_LAPIE, t)
	local q = x * x * (3 - 2 * x)
	local function w(k) return gdzieB:Lerp(lapa, k) + Y * (3.2 * 4 * k * (1 - k)) end
	local luz, siedzi = gladko(0, 0.08, x) * (1 - gladko(0.88, 1, x)), gladko(0.94, 1, x)
	return w(q) + chwieje * (1.6 * luz), poziom(w(min(1, q + 0.03)) - w(q - 0.03), ku), Y, mix(P.machniecie(f), rad(44 + 26 * sin(TAU * 0.5 * (t - P.NA_LAPIE))), siedzi), 1, true
end

return P
