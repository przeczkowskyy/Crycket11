--!native
--!optimize 2
-- STRZAŁ „SUPERNOVA LION”: nad boiskiem zapala się gwiazda, rozwija się z niej grzywa z promieni i twarz lwa. Lew ryczy, łapie kopniętą piłkę w paszczę
-- i szarżuje z nią przodem, prosto na widza (3,50 s: kamera przeskakuje przed niego), a potem kamera schodzi na bok i pokazuje uderzenie w obronę.
-- Siłowanie: lew napiera twarzą zwróconą trzy czwarte do kamery, promienie grzywy gasną i zapalają się jeden po drugim, a ryk rozchodzi się kręgami z klocków.
-- Gol: lew zapada się w piłkę, przebija obronę i za bramką wybucha supernowa: tarcza, długie promienie, a z nich ogromna twarz z grzywą na całe niebo.
-- Obrona: promienie gasną po kolei, lew maleje i zostaje po nim mała, ciepła iskra. Rzeźby robi modele/skille/lew.py, resztę Mix.luau.
-- Świeci mniejsza część (oczy, 10 z 36 promieni grzywy, tarcza gwiazdy, dwie trzecie belek, połowa iskier): twarz i duże bryły to zwykłe klocki z cieniem,
-- bo neon z bloomem zlewa jasne ściany w plamę. Dlatego są dwie pule kostek: `roj` świeci, `kl` nie.
-- Umowa jest w KONTRAKT.md. Z obrony strzał bierze lapy(t), tulow(t) i BRYLA.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local ODJAZD = require(script.Parent.StylObrony).odjazd or 0.6 -- wysoka obrona potrzebuje więcej miejsca w kadrze
local Starcie = require(script.Parent.Starcie)
local Mix = require(script.Parent.Mix)
local DaneL = require(script.Parent.DaneLwa)
local DaneG = require(script.Parent.DaneGwiazdy)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO, POZIOM, BIEL = Vector3.yAxis, Vector3.zero, V3(1, 0, 1), Color3.new(1, 1, 1)
local TAU = 2 * pi
-- 1 krem (tylko drobne iskry), 2 jasne złoto, 3 złoto, 4 pomarańcz, 5 ogień, 6 róż, 7 malina, 8 ciemna malina
local TONY = { RGB(255, 240, 200), RGB(255, 206, 84), RGB(255, 178, 40), RGB(255, 140, 24), RGB(238, 94, 26), RGB(250, 84, 150), RGB(220, 34, 104), RGB(134, 24, 84) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili lew siłuje się z obroną
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local GWIAZDA, GRZYWA, TWARZ, RYK, LAPIE = 0.62, 1.10, 1.42, 2.10, 3.42 -- zapala się gwiazda, rozwija grzywa, wychodzi twarz, ryk, piłka w paszczy
local ZAPAL, CO = 5.72, 0.385 -- siłowanie: kiedy zapala się pierwszy promień i co ile następny (dwanaście godzin na tarczy zegara)
local ZAPAD = PCHA - 0.40 -- (gol) lew zapada się w piłkę
local GASNIE = 13.25 -- (gol) grzywa się zwija i lew zamienia się w gwiazdkę
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna

---------------------------------------------------------------- tor piłki: prosto w paszczę lwa, chwila zamachu, potem szarża i spadek na obronę
-- CIĘCIE: lew kłapie paszczą na piłce przodem do strzelca. W tej samej klatce kamera przeskakuje przed niego, a lew jest już odwrócony ku bramce,
-- więc na ekranie przez cały czas widać tę samą twarz w tym samym miejscu. Dalej szarżuje na widza, kamera schodzi mu z drogi na bok i dojeżdża z nim do obrony.
-- Tor liczy się wprost na boisku: prosta z miejsca kopnięcia do obrony, bez skoku przy cięciu (pilnuje tego narzedzia/podglad/tor_test.py).
local CIECIE = 3.50
local MIEJSCE = {} -- KI kierunek lotu; STR strona kamery (1: stoi na prawo od toru, więc lew leci po ekranie w prawo), ta sama co w init.luau; C piłka na boisku w chwili cięcia; KAM droga kamery
local TOR, KROKT = {}, 1 / 120 -- punkty sceny co 1/120 s
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku; A liczy się tak samo jak w Atak:naBoisku
	local obr = CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse()
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ)) -- z której strony osi bramki stoi strzelec
	local str = if fi <= 0 then 1 else -1
	L.przeloz({ A = CF(G) * obr * CF(-U.O), B = B0, F = F, D = (PK - B0):Dot(F) })
	local p0 = L.P(B0) * POZIOM
	local d = PK * POZIOM - p0
	local dl, f = d.Magnitude, d.Unit
	local zl = min((L.P(B0:Lerp(PK, 0.46)) * POZIOM - p0).Magnitude, max(2, dl - 15.5)) -- tu lew łapie piłkę; z bliska zostaje mu co najmniej 15 kroków szarży
	local za = dl - zl
	local bl = 1 - gladko(16, 30, za) -- 1: strzał z bliska; lew łapie piłkę wyżej, ponad głową kotka, a kamera staje przed nim jak na poprzeczce, bo pod nią stoi bramkarz, i szybciej schodzi na bok, zanim wyrośnie tam obrona
	local WYS = { { U1, B0.Y }, { U1 + 0.16, mix(3.0, 4.6, bl) }, { LAPIE, mix(4.5, 6.8, bl) }, { CIECIE, mix(4.75, 7.0, bl) }, { 3.72, mix(5.9, 7.3, bl) }, { 3.92, mix(6.5, 7.2, bl) }, { 4.50, mix(5.8, 6.0, bl) }, { KON - 0.14, 4.7 }, { KON, PK.Y } }
	local DROGA = { { U1, 0 }, { U1 + 0.14, 0.37 * zl }, { LAPIE, zl }, { CIECIE, zl + 0.015 * za }, { 3.72, zl + 0.09 * za }, { 4.12, zl + 0.42 * za }, { 4.56, zl + 0.78 * za }, { KON, dl } }
	local ile = math.floor((KON - U1) / KROKT + 0.5)
	for i = 0, ile do
		local t = U1 + i * KROKT
		TOR[i] = L.doSceny(p0 + f * klucze(DROGA, t, 2) + Y * klucze(WYS, t, 2))
	end
	TOR[0], TOR[ile] = B0, PK
	L.przeloz(nil)
	-- kąt kamery od kierunku lotu przy uderzeniu. Bramkarz stoi na prawo od obrony, więc kamera z prawej staje bliżej osi bramki, żeby nie patrzeć przez niego
	local kk = if str < 0 then max(110, 121 - math.deg(math.abs(fi))) else max(96, 130 - math.deg(math.abs(fi)))
	MIEJSCE = {
		KI = f, STR = str, C = p0 + f * klucze(DROGA, CIECIE, 2) + Y * klucze(WYS, CIECIE, 2),
		KAM = { -- chwila, pod jakim kątem do kierunku lotu widać lwa (0: dokładnie z przodu, 90: z boku), odległość, wysokość kamery, wysokość celu
			{ CIECIE, 13, mix(19.0, 17.0, bl), mix(2.8, 9.6, bl), mix(5.8, 8.2, bl) },
			{ 3.88, mix(24, 40, bl), mix(13.8, 16.0, bl), mix(3.2, 9.6, bl), mix(6.8, 8.0, bl) },
			{ 4.20, mix(52, 65, bl), mix(17.5, 19.5, bl), mix(5.4, 9.4, bl), mix(6.3, 6.6, bl) },
			{ 4.54, 80 + 0.2 * (kk - 96), 25.0, 9.2, 5.2 }, { KON, kk, 25.5, 10.0, 4.6 }, { 5.6, kk + 20, 24.0, 8.4, 4.6 },
		},
	}
end
M.miejsce(U.O, F)
local function lot(t)
	local x = math.clamp((t - U1) / KROKT, 0, #TOR - 0.001)
	local i = math.floor(x)
	return TOR[i]:Lerp(TOR[i + 1], x - i)
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.55 }, { TE + 0.28, 2.05 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.85, WRACA -- (gol) piłka wraca łukiem jak spadająca gwiazda
local function zryw(t) -- 0–1: lew napiera mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- unosi się w świetle gwiazdy, przy ryku podskakuje
		return V3(B0.X, mix(RP, B0.Y, gladko(GRZYWA, RYK, t)) + 0.30 * sin(pi * udzial(RYK, RYK + 0.34, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.6) + Y * (0.7 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { GRZYWA, 0 }, { U1, 1.4 }, { LAPIE, 9 }, { LAPIE + 0.3, 10 }, { PEK, 10.6 }, { PCHA, 13 }, { TE, 22 }, { TE + 0.25, 24 }, { TE + 1.4, 23 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { GRZYWA, 0 }, { U1, 1.4 }, { LAPIE, 9 }, { LAPIE + 0.3, 10 }, { PEK, 10.6 }, { PCHA, 11 }, { Czas.LAP, 15 }, { Czas.RZUT, 15 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { RYK, 0.10 }, { U1, 0.12 }, { LAPIE, 0.10 }, { 4.12, 0.07 }, { KON, 0.46 } } -- 4,12: lew mija kamerę
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.07 }) end
for _, w in if GOL then { { PCHA, 0.22 }, { TE + 0.03, 0.50 }, { TE + 0.34, 0.16 } } else { { PCHA, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- lew: gdzie jest, jak duży i jaką ma minę
-- kąt względem kamery: 180 patrzy w kamerę, 90 patrzy w prawą stronę ekranu, 270 w lewą. Zawsze widać twarz.
local KIER = { { 0, 2 }, { U1, 6 }, { LAPIE, 11 }, { CIECIE, 13 } } -- o ile stopni odwrócony od kamery przed cięciem
local SKOS = 34 -- (stopnie) od cięcia lew patrzy tam, gdzie leci, ale nigdy dalej od kamery niż tyle: widać oboje oczu i paszczę
-- chwila, wielkość (1 to dziesięć kostek), pochylenie łba (+ w górę), otwarcie paszczy
local LEB = {
	{ TWARZ, 0.4, 0, 0 }, { TWARZ + 0.34, 2.7, 2, 0 }, { RYK - 0.10, 2.65, -6, 2 }, { RYK + 0.10, 3.05, 9, 36 }, { RYK + 0.44, 2.85, 7, 34 }, { U1 - 0.12, 2.8, 0, 14 }, -- ryk do kamery
	{ U1 + 0.14, 2.95, 3, 34 }, { LAPIE, 2.80, 2, 34 }, { LAPIE + 0.07, 2.75, -4, 19 }, { 3.62, 2.80, 2, 24 }, { 3.96, 2.75, 3, 31 }, { 4.36, 2.50, 2, 24 }, { 4.74, 2.45, 6, 23 }, { KON, 2.55, -10, 20 }, -- chwyta piłkę i szarżuje
	{ KON + 0.16, 2.65, -12, 21 }, { KON + 0.6, 2.05, 0, 22 }, { PEK - 0.05, 2.15, 0, 22 },
}
if GOL then
	for _, w in { { PCHA - 0.42, 2.75, -6, 22 }, { PCHA - 0.02, 0.35, -8, 20 }, { PCHA, 0.3, -8, 20 } } do table.insert(LEB, w) end
else
	for _, w in { { PCHA, 2.45, -6, 20 }, { PCHA + 0.22, 2.40, -2, 12 }, { PCHA + 0.55, 1.35, -14, 2 }, { PCHA + 0.85, 1.05, -18, 0 }, { PCHA + 1.02, 0.2, -18, 0 } } do table.insert(LEB, w) end
end
local PASZCZA = V3(0, -0.80, -1.02) -- środek piłki między kłami, w układzie głowy (na jednostkę wielkości)
local function obroc(v, a) return v * cos(a) + v:Cross(Y) * sin(a) end -- kierunek poziomy obrócony o a w prawo
-- miejsce na boisku → CFrame głowy, wielkość, kierunek patrzenia, środek piłki w paszczy
function M:_gdzie(t, r)
	local kam = L.gdzieKamera()
	local s, pion = klucze(LEB, t, 2), klucze(LEB, t, 3)
	local a = L.P(if t < LAPIE then lot(LAPIE) elseif t < KON then r.p elseif t < PCHA then PK:Lerp(r.p, 0.6) else PK)
	local widok = ((a - kam) * POZIOM).Unit
	-- luz 1: między piłką a bryłą obrony jest miejsce na łeb lwa
	self.luz = self.luz or gladko(0, 2, (PK - Obr.tulow(KON + 0.5).Position):Dot(BZ) - Obr.BRYLA.Z / 2)
	local k = 180 - klucze(KIER, t, 2) * mix(1, MIEJSCE.STR, gladko(U1 - 0.3, LAPIE, t))
	if t >= CIECIE then
		local od = math.deg(math.acos(math.clamp(-widok:Dot(MIEJSCE.KI), -1, 1))) -- kąt między lotem a kierunkiem do kamery
		local q = od - mix(SKOS, mix(33, 29, self.luz), gladko(KON - 0.3, KON + 0.6, t)) -- gdy jest miejsce, w siłowaniu jeszcze bardziej do kamery
		k = 180 - MIEJSCE.STR * (od - 0.5 * (q + sqrt(q * q + 120)))
	end
	local ciasno = (1 - self.luz) * gladko(4.4, KON, t) * (1 - gladko(PCHA, PCHA + 0.3, t)) -- wewnątrz obrony: większy łeb i płaska grzywa, żeby promienie wystawały na zewnątrz
	s *= 1 + 0.22 * ciasno
	self.ciasno = ciasno
	-- siłowanie: łeb wychyla się przed obronę, żeby jej dłonie, zęby ani ostrza nie zasłaniały twarzy, a piłkę pcha kłami. Z lewej strony bramki zawsze, z prawej gdy jest ciasno
	local boj = gladko(KON - 0.2, KON + 0.5, t) * (1 - (if GOL then gladko(PCHA - 0.4, PCHA, t) else gladko(PCHA, PCHA + 0.5, t)))
	local wych = if MIEJSCE.STR < 0 then boj else ciasno * (1 - (if GOL then gladko(PCHA - 0.4, PCHA, t) else gladko(PCHA, PCHA + 0.5, t)))
	local drobna = if MIEJSCE.STR < 0 and Obr.BRYLA.X < 5 then wych else 0 -- sam bramkarz bez wielkiej obrony: mniejszy łeb dalej w bok, bo bramkarz stoi tuż za piłką
	s *= 1 - 0.26 * drobna
	a += (widok:Cross(Y) * (if MIEJSCE.STR < 0 then 1.9 + 1.5 * drobna else -1.5) - widok * (if MIEJSCE.STR < 0 then 3.6 - 2.2 * self.luz else 0.9) + Y * 0.5) * wych
	local e = t - PCHA
	if t < LAPIE then -- wisi nad boiskiem między planszą a kotkiem, po kopnięciu cofa się tam, gdzie złapie piłkę
		local q = gladko(U1 - 0.45, LAPIE - 0.02, t)
		local zap = L.P(V3(mix(B0.X, PK.X, 0.32), 4.5, mix(B0.Z, PK.Z, 0.32)))
		local w = ((zap - kam) * POZIOM).Unit
		a = (zap + w:Cross(Y) * 2.7 + Y * (0.7 * (1 - gladko(GWIAZDA, TWARZ + 0.4, t)) + 0.14 * sin(2.1 * t))):Lerp(a, q)
	end
	local dir = obroc(widok, rad(k))
	if t > KON and t < PCHA then a += dir * (0.10 * sin(t * 19) + 0.30 * zryw(t) - 0.5 * exp(-9 * (t - KON)) * sin(22 * (t - KON))) end
	if not GOL and e > 0 then -- odepchnięty: odlatuje w lewo (z prawej bramkarz łapie piłkę), odwraca pysk ku kamerze i opada; gdy stał z prawej, przelatuje łukiem nad piłką
		local q, luk = gladko(0, 0.6, e), if MIEJSCE.STR < 0 then 1 else 0
		s *= 1 - 0.34 * luk * gladko(0, 0.2, e) * (1 - gladko(0.45, 0.8, e)) -- mniejszy, żeby po drodze nie zasłonił piłki i zmieścił się w kadrze
		dir = obroc(widok, rad(mix(k, 158, q)))
		a += widok:Cross(Y) * (-4.6 * wyjscie(udzial(0, 0.6, e), 2)) - widok * ((1.4 + 2.4 * luk) * q) + Y * (1.5 * gladko(0, 0.35, e) - 0.5 * gladko(0.3, 0.9, e) + 1.5 * luk * sin(pi * udzial(0, 0.6, e)))
	end
	local luz = gladko(TWARZ, RYK, t)
	local obr = CFrame.lookAlong(ZERO, dir) * KAT(rad(pion + 1.5 * luz * sin(1.7 * t)), 0, rad(2.2 * luz * sin(1.3 * t + 1)))
	local cf = CF(a) * obr * CF(PASZCZA * -s)
	if boj > 0 and Obr.BRYLA.Z < 1.4 then -- cienka siatka z wielkim mieczem nad nią (Neon Ronin): łeb wysuwa się ku kamerze przed klingę i trochę w bok, żeby nie zakryć piłki
		local ile = boj * max(0, 7.8 - (cf.Position - BRAMA.Position):Dot(BZ)) / max(0.5, -widok:Dot(BZ))
		cf = CF(widok * -ile - widok:Cross(Y) * (MIEJSCE.STR * (if MIEJSCE.STR < 0 then 0.35 else 0.5) * ile)) * cf
	end
	return cf, s, dir, a
end
function M:_finalPoz() -- (gol) środek supernowej: za bramką, trochę w prawo i nad poprzeczką, zawsze przodem do kamery
	local kam = L.gdzieKamera()
	local fw = ((L.P(PK) - kam) * POZIOM).Unit
	local gl = (L.P(BRAMA * V3(0, 0, -7.5)) - kam):Dot(fw)
	return kam * POZIOM + fw * gl + fw:Cross(Y) * 4.8 + Y * 7.3, fw
end

---------------------------------------------------------------- grzywa: trzy warstwy po dwanaście promieni, ułożone jak godziny na zegarze
local WARSTWY = { -- nazwy na zmianę, promień nasady, jak daleko za twarzą, przesunięcie w godzinach, dodatkowe odchylenie do tyłu
	{ { "Zloty1", "Zloty2" }, 0.82, 0.16, 0, 0 },
	{ { "Ognisty1", "Zar1", "Ognisty2" }, 0.84, 0.32, 0.5, 5 },
	{ { "Malina1", "Malina2" }, 0.88, 0.46, 0.22, 9 }, -- zza dwóch warstw widać końce; Zar1 i Malina1 świecą, reszta to zwykłe klocki
}
local N = 12
local CIEMNY = RGB(112, 58, 116) -- zgaszony promień
-- odchylenie promieni do tyłu (stopnie): 0 płaska tarcza słońca, 50 grzywa na wietrze
local WIATR = {
	{ GRZYWA, 10 }, { RYK - 0.1, 12 }, { RYK + 0.10, 30 }, { RYK + 0.5, 22 }, { U1, 14 }, { LAPIE, 18 }, { 3.90, 24 }, { 4.30, 36 }, { 4.7, 46 }, { KON - 0.02, 46 }, { KON + 0.10, 6 }, { KON + 0.36, 34 }, { KON + 0.7, 26 },
	{ PCHA - 0.42, 22 }, { PCHA, if GOL then -30 else 14 }, { PCHA + 0.4, 34 }, { PCHA + 0.8, 40 },
}
function M:_promienie(t, cf, s, final) -- cf: głowa na boisku; final: supernowa
	local e = t - TE
	local odch = if final then 4 + 5 * sin(2.6 * t) * gladko(0.6, 0.9, e) + 26 * gladko(GASNIE, GASNIE + 0.5, t) else klucze(WIATR, t, 2) - 16 * (self.ciasno or 0)
	local boj = if final then 0 else gladko(KON + 0.25, KON + 0.55, t)
	local doKam = cf:VectorToObjectSpace((L.gdzieKamera() - cf.Position).Unit) -- z profilu promienie od strony kamery kładą się i skracają, żeby nie zasłaniały twarzy
	for w, d in WARSTWY do
		for i = 1, N do
			local k = self.grzywa[(w - 1) * N + i]
			local fi = pi / 2 - (i - 1 + d[4]) / N * TAU -- od góry; z kamery naprzeciw twarzy zapalają się przeciwnie do zegara, z boku od góry ku tyłowi
			local jas, dl = 1, (0.98 + 0.14 * sin(fi)) * (0.92 + 0.16 * los(i, w)) * (if w == 3 then 1.18 else 1)
			local roz -- ile rozwinięty
			if final then
				roz = sprezyscie((e - 0.20 - 0.09 * w - 0.012 * i) / 0.34) * (1 - gladko(GASNIE + 0.02 * i, GASNIE + 0.02 * i + 0.34, t))
				dl *= (1.10 + 0.05 * sin(5.2 * t - 1.7 * w + 0.9 * i) + 0.16 * exp(-5 * max(0, e - 0.42))) * (if w == 1 then 1 elseif w == 2 then 1.28 else 1.38)
			else
				roz = sprezyscie((t - GRZYWA - 0.055 * i - 0.10 * (w - 1)) / 0.40)
				dl *= 1 + 0.035 * sin(4.4 * t + 1.9 * i + w)
				if boj > 0 then -- gasną po uderzeniu i zapalają się jeden po drugim
					local q = t - ZAPAL - CO * (i - 1) - 0.05 * (w - 1)
					local pali = gladko(0, 0.16, q) * (if GOL then 1 else 1 - gladko(0, 0.12, t - PEK - 0.05 * (N - i) - 0.02 * w)) -- (obrona) gasną po kolei, od ostatniego
					jas = 1 - boj * (1 - pali)
					dl *= mix(1, 0.66, boj * (1 - pali)) * (1 + 0.34 * (if q > 0 then min(1, q * 16) * exp(-5 * q) else 0)) + 0.05 * boj * zryw(t)
				end
				if GOL and t > ZAPAD then roz *= 1 - gladko(ZAPAD + 0.012 * i, PCHA - 0.08, t) * 0.75 end
				if not GOL and t > PCHA then roz *= mix(1, 0.62, gladko(0, 0.5, t - PCHA)) end
			end
			if roz < 0.03 or s < 0.05 then
				self:_poloz(k, 0)
			else
				local blisko = max(0, cos(fi) * doKam.X + sin(fi) * doKam.Y)
				dl *= 1 - 0.38 * blisko
				local b = rad(odch + 16 * blisko + d[5] * (if final then 0.3 else 1) + 3.2 * sin(6.5 * t - 0.9 * i + 1.3 * w))
				local f = fi + rad(2.6 * sin(3.1 * t + 2.2 * i + w)) + (if GOL and not final and t > ZAPAD then 2.6 * udzial(ZAPAD, PCHA, t) ^ 2 else 0) + (if final and w == 3 then 0.10 * e else 0)
				local cy = V3(cos(f) * cos(b), sin(f) * cos(b), sin(b))
				local cz = V3(-cos(f) * sin(b), -sin(f) * sin(b), cos(b))
				self:_poloz(k, V3(if final then 1.2 else 1, dl, 1) * (s * roz), cf * CFrame.fromMatrix(V3(cos(f) * d[2], sin(f) * d[2], d[3]) * s, cy:Cross(cz), cy, cz), jas)
			end
		end
	end
end
function M:_lew(t, r)
	local e = t - TE
	local final = GOL and e > 0.16 and t < GASNIE + 0.75
	self.widac = final or t > TWARZ and t < (if GOL then PCHA else PCHA + 1.02)
	if not self.widac then
		self.rz:schowaj()
		if t > GRZYWA and t < TWARZ then -- promienie wychodzą z gwiazdy, zanim pokaże się twarz
			self:_promienie(t, self:_gdzie(t, r), 2.4)
		else
			for _, k in self.grzywa do self:_poloz(k, 0) end
		end
		return
	end
	local cf, s, dir
	local pasz, jas = 0, 1
	if final then
		local c, fw = self:_finalPoz()
		local ryczy = gladko(0.34, 0.50, e) * (1 - gladko(1.35, 1.65, e))
		s, dir = 3.9 * sprezyscie(udzial(0.18, 0.56, e)) * (1 - 0.96 * gladko(GASNIE + 0.12, GASNIE + 0.72, t)), -fw
		pasz = 34 * ryczy + 2.5 * sin(t * 31) * ryczy
		cf = CF(c + Y * (2.6 * gladko(GASNIE, GASNIE + 0.7, t) + 0.25 * sin(2 * t))) * CFrame.lookAlong(ZERO, -fw)
			* KAT(rad(6 * ryczy - 7 * gladko(1.4, 1.75, e) + 1.5 * sin(2.2 * t)), rad(3 * sin(1.6 * t)), rad(2 * sin(1.9 * t)))
	else
		cf, s, dir = self:_gdzie(t, r)
		pasz = klucze(LEB, t, 4) + (if t > KON and t < PCHA then 1.2 * sin(t * 27) + 7 * zryw(t) else 0)
		if not GOL then jas = 1 - 0.42 * gladko(PCHA - 0.1, PCHA + 0.6, t) end
	end
	self.leb, self.lebS, self.lebDir = cf, s, dir
	L.naBoisku(function() self.rz:ustaw(cf, max(0.05, s), { Zuchwa = KAT(rad(-max(0, pasz)), 0, 0) }) end)
	jas = math.round(jas * 24) / 24
	if self.jasG ~= jas then
		self.jasG = jas
		for _, k in self.rz.lista do self:_barwa(k.m, k.nazwa == "Oczy", jas) end
	end
	self:_promienie(t, cf, s, final)
end

---------------------------------------------------------------- budowa
local OS = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału
local NB = 12 -- długich promieni supernowej
local SWIECI = { Malina1 = true, Zar1 = true, Belka1 = true, Belka2 = true, Slonce = true, Korona = true, Iskra = true } -- tak samo w modele/skille/lew.py
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc }, M)
	local function bryla(n)
		local m = Mix.czesc(DaneG, n):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false, jas = 1, neon = SWIECI[n] }
	end
	s.grzywa, s.planety, s.belki = {}, {}, {}
	for w, d in WARSTWY do for i = 1, N do s.grzywa[(w - 1) * N + i] = bryla(d[1][(i - 1) % #d[1] + 1]) end end
	s.rz = Mix.rzezba(dom, DaneL)
	s.slonce, s.korona, s.iskra = bryla("Slonce"), bryla("Korona"), bryla("Iskra")
	for i = 1, 5 do s.planety[i] = bryla("Planeta" .. (i - 1) % 3 + 1) end
	if GOL then for i = 1, NB do s.belki[i] = bryla("Belka" .. (i - 1) % 3 + 1) end end
	s.roj = Mix.roj(dom, 50, TONY, { obr = OS })
	s.kl = Mix.roj(dom, 64, TONY, { obr = OS })
	for i, c in TONY do s.kl.barwy[i] = c end -- ta pula nie świeci: zwykłe klocki w barwach z ekranu
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.gw = Mix.roj(dom, 12, { TONY[1], TONY[2], TONY[6] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- złote światło gwiazdy: rozjaśnia twarz lwa, kotka i obronę
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 206, 130), 18, 0, false, s.lampaZ
	s.lampa = l
	if GOL then -- ciepłe światło na twarzy ogromnego lwa (to zwykłe klocki, nocą byłyby szare)
		s.lampaF = L.zaczep(sc.kotwica)
		l = l:Clone()
		l.Range, l.Parent = 40, s.lampaF
		s.swiatloF = l
	end
	return s
end
function M:_barwa(m, neon, jas) -- jas 0–1: od zgaszonej do pełnej barwy
	local c = if jas >= 1 then BIEL else CIEMNY:Lerp(BIEL, jas)
	if neon then m.Color = c else Mix.barwa(m, c) end
end
function M:_poloz(k, skala, cf, jas) -- cf już na boisku; skala: liczba albo Vector3; poniżej 0,03 znika
	local jest = (if type(skala) == "number" then skala else skala.X) > 0.03
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	jas = math.round((jas or 1) * 24) / 24
	if k.jas ~= jas then
		k.jas = jas
		self:_barwa(k.m, k.neon, jas)
	end
	L.stan(k.m, cf)
end
function M:schowaj()
	for _, r in { self.roj, self.kl, self.gw, self.rz } do r:schowaj() end
	for _, g in { self.grzywa, self.belki, self.planety, { self.slonce, self.korona, self.iskra } } do for _, k in g do self:_poloz(k, 0) end end
	self.lampa.Brightness = 0
	if GOL then self.swiatloF.Brightness = 0 end
end

---------------------------------------------------------------- gwiazda: na początku nad boiskiem, potem w piłce i jako supernowa
function M:_gwiazda(t, r)
	local p, w, ko
	local e = t - TE
	if t < TWARZ + 0.5 then
		local _, _, _, a = self:_gdzie(t, r)
		local zap = udzial(GWIAZDA, GWIAZDA + 0.30, t)
		p = a + Y * 2.1
		w = 1.9 * sprezyscie(zap) * (1 + 0.06 * sin(9 * t)) * (1 - gladko(TWARZ, TWARZ + 0.30, t))
		ko = 1.9 * wyjscie(zap, 2) * (1 - gladko(TWARZ - 0.05, TWARZ + 0.4, t))
	elseif GOL and t > ZAPAD + 0.1 and e < 0 then -- zapadnięta w piłkę
		p = L.P(r.p)
		w = 1.1 * gladko(ZAPAD + 0.1, PCHA, t)
		ko = 1.1 * gladko(ZAPAD + 0.1, PCHA, t)
	elseif GOL and e >= 0 and e < 0.8 then -- wybuch: rośnie z siatki do środka supernowej, potem oddaje miejsce twarzy
		p = L.P(T):Lerp((self:_finalPoz()), wyjscie(udzial(0, 0.20, e), 2))
		w = mix(1.1, 5.6, wyjscie(udzial(0, 0.17, e), 3)) * (1 - gladko(0.26, 0.48, e))
		ko = mix(1.1, 6.6, wyjscie(udzial(0, 0.24, e), 2)) * (1 - gladko(0.36, 0.66, e))
	end
	if not p then
		self:_poloz(self.slonce, 0)
		self:_poloz(self.korona, 0)
		return
	end
	local obr = CFrame.lookAlong(ZERO, (L.gdzieKamera() - p).Unit)
	self:_poloz(self.slonce, w, CF(p) * obr * KAT(0, 0, 0.5 * sin(1.3 * t)))
	self:_poloz(self.korona, ko, CF(p) * obr * CF(0, 0, 0.1 * ko) * KAT(0, 0, 1.6 * t))
end

---------------------------------------------------------------- 1. ZAPOWIEDŹ: zegar słońca na murawie, iskry z łapy zapalają gwiazdę
function M:_ziemia(t)
	if t > U1 + 0.4 then return end
	local kl, roj = self.kl, self.roj
	local C = V3(B0.X, 0.14, B0.Z) - F * 1.1
	local znika, rozp = 1 - gladko(U1 + 0.02, U1 + 0.34, t), 2.4 * gladko(U1, U1 + 0.34, t)
	local w = sprezyscie(udzial(GRZYWA - 0.25, GRZYWA + 0.15, t)) * znika
	if w > 0.03 then
		Mix.pierscien(kl, 26, CF(C) * OS, 3.0 * mix(0.5, 1, w) + rozp, V3(1, 0.36, 1) * (0.60 * w), function(_, i) return if i % 2 == 0 then 3 else 2 end, { faza = 0.12 * t })
	end
	for i = 1, N do -- dwanaście promieni zapala się razem z grzywą
		local q = sprezyscie((t - GRZYWA - 0.055 * i) / 0.34) * znika
		if q > 0.03 then
			local a = pi / 2 - (i - 1) / N * TAU
			local d = R * cos(a) + F * sin(a)
			local R0 = 3.75 + rozp + 0.22 * max(0, sin(9 * t - i))
			local obr = CFrame.lookAlong(ZERO, d)
			kl:grupa(C, obr)
			kl:kostka(C + d * R0, V3(0.50, 0.30, 0.95) * q, if i % 3 == 1 then 7 else 4)
			roj:grupa(C, obr)
			roj:kostka(C + d * (R0 + 0.85), V3(0.34, 0.28, 0.62) * q, if i % 3 == 1 then 7 else 3)
		end
	end
end
function M:_iskryZLapy(t, r)
	local x = udzial(GWIAZDA - 0.20, GWIAZDA + 0.02, t)
	if x <= 0 or t > GWIAZDA + 0.35 then return end
	local _, _, _, cel = self:_gdzie(t, r)
	cel += Y * 2.1
	local skad = L.P(self.sc.kot.dlon)
	L.naBoisku(function()
		for i = 1, 16 do -- sznur iskier: czoło biegnie do gwiazdy, ogon dogania
			local q = min(1, x * 1.25 - 0.018 * i + 1.1 * gladko(GWIAZDA, GWIAZDA + 0.3, t) * (i / 16))
			if q > 0 and q < 1 then
				local p = skad:Lerp(cel, q) + Y * (2.2 * sin(pi * q)) + V3(sin(i * 2.4 + 9 * t), cos(i * 1.7 + 8 * t), 0) * 0.22
				self.roj:grupa(p)
				self.roj:kostka(p, 0.46 * (1 - 0.6 * i / 16), 1 + i % 4)
			end
		end
	end)
end

---------------------------------------------------------------- 2. RYK: kręgi z klocków wychodzą z paszczy
-- chwila, promień na końcu, jak daleko lecą, ile trwają, kostek
local RYKI = { { RYK + 0.02, 5.2, 6.5, 0.50, 20 }, { RYK + 0.20, 6.2, 8.0, 0.55, 20 }, { KON + 0.05, 5.0, 3.0, 0.45, 20 } }
for _, s in PCHNIECIA do
	table.insert(RYKI, { s - 0.10, 4.6, 5.0, 0.85, 20 })
	table.insert(RYKI, { s + 0.28, 5.2, 5.6, 0.85, 20 })
end
function M:_ryk(t)
	if self.widac and t < PCHA then
		local os = if t < KON then self.lebDir else (self.lebDir + MIEJSCE.KI * 0.55).Unit -- w siłowaniu ryk idzie bokiem, ku obronie, więc klocki nie przelatują przed oczami lwa
		for nr, d in RYKI do
			local x = (t - d[1]) / d[4]
			if x > 0 and x < 1 then
				local p = self.leb * (PASZCZA * self.lebS)
				local w = 0.62 * min(1, x * 7) * (1 - gladko(0.45, 1, x))
				L.naBoisku(function()
					Mix.pierscien(if nr % 2 == 0 then self.roj else self.kl, d[5], CFrame.lookAlong(p + os * (0.8 + d[3] * wyjscie(x, 2)), os) * KAT(pi / 2, 0, 0), mix(1.0, d[2], wyjscie(x, 2)), w, function(_, i) return ({ 3, 4, 2, 7 })[(i + nr) % 4 + 1] end, { kat = 3 })
				end)
			end
		end
	end
	if not GOL then return end
	for i = 0, 1 do -- ryk ogromnego lwa: wielkie kręgi wokół twarzy
		local x = (t - TE - 0.52 - 0.34 * i) / 0.66
		if x > 0 and x < 1 then
			local c, fw = self:_finalPoz()
			L.naBoisku(function()
				Mix.pierscien(if i == 0 then self.kl else self.roj, 24, CFrame.lookAlong(c - fw * (6 + 5 * x) - Y * 3, -fw) * KAT(pi / 2, 0, 0), mix(3.0, 13.5, wyjscie(x, 2)), min(1, x * 7) * (1 - gladko(0.40, 1, x)), function(_, j) return ({ 7, 3, 4 })[(j + i) % 3 + 1] end, { kat = 3 })
			end)
		end
	end
end

---------------------------------------------------------------- 3. LOT: ogon komety za lwem; planetki na orbicie wokół głowy tylko w zapowiedzi i w finale (w locie i w siłowaniu nie mieszczą się w limicie trójkątów)
function M:_slad(t, r)
	local sila = gladko(U1 + 0.04, U1 + 0.2, t) * (1 - gladko(KON - 0.12, KON + 0.05, t))
	if sila < 0.03 then return end
	local pkt = {}
	local prawo = r.prawo * POZIOM
	for i = 1, 30 do
		local t0 = t - 0.016 * i - 0.02
		if t0 < U1 then break end
		pkt[i] = L.P(lot(t0))
	end
	local za = gladko(LAPIE, LAPIE + 0.16, t) -- 0: ogon samej piłki, 1: żar odrywa się z całej grzywy, więc z przodu widać go dookoła twarzy
	local od = if self.widac and pkt[1] then (self.leb.Position - pkt[1]) * za else ZERO
	L.naBoisku(function()
		for i, p in pkt do
			local x = i / 30
			local pas = i % 3 -- trzy pasma: złoto, pomarańcz, malina; pomarańcz nie świeci
			local a = 5 * t - 0.42 * i + pas * TAU / 3
			local ro = mix(0.45 * (0.5 + x), (self.lebS or 1) * (1.75 + 0.75 * x), za)
			local q = p + od + V3(0, sin(a), 0) * ro + prawo * (cos(a) * ro)
			if q.Y < 0.3 then q = V3(q.X, 0.3, q.Z) end
			local g = if pas == 1 then self.kl else self.roj
			g:grupa(q)
			g:kostka(q, mix(0.62, 0.95, za) * sila * (1 - x) ^ 0.8 * (0.7 + 0.5 * los(i, 3)), if pas == 0 then 3 elseif pas == 1 then 5 else 7)
		end
	end)
end
function M:_planety(t)
	local e = t - TE
	local final = GOL and e > 0.2
	local sila = if final then gladko(0.25, 0.6, e) * (1 - gladko(GASNIE, GASNIE + 0.5, t)) else gladko(TWARZ + 0.1, TWARZ + 0.5, t) * (1 - gladko(U1 - 0.2, U1 + 0.05, t))
	for i, k in self.planety do
		if sila < 0.05 or not self.widac then
			self:_poloz(k, 0)
		else
			local g = 1.5 * t + i * TAU / 5
			self:_poloz(k, sila * (if final then 3.4 else 1.0) * (0.75 + 0.5 * los(i, 4)), self.leb * CF(V3(cos(g) * 2.35, sin(g) * 1.75, -0.35 + 0.9 * sin(g + 0.8)) * self.lebS) * KAT(t, 1.3 * t, 0))
		end
	end
end

---------------------------------------------------------------- 4. SIŁOWANIE: przy każdym zapalonym promieniu błyska gwiazdka, żar sypie się na łapy obrony
function M:_walka(t)
	if t < KON or t > PCHA then return end
	local gw = self.gw
	for i = 1, N do
		local e = t - ZAPAL - CO * (i - 1)
		if e > 0 and e < 0.6 and self.widac then
			local fi = pi / 2 - (i - 1) / N * TAU
			local p = self.leb * (V3(cos(fi) * 2.2, sin(fi) * 2.2, 0.9) * self.lebS)
			L.naBoisku(function()
				gw:grupa(p, CFrame.lookAlong(ZERO, (L.gdzieKamera() - p).Unit))
				gw:kostka(p, 1.5 * min(1, e * 12) * (1 - gladko(0.15, 0.6, e)), if i % 2 == 0 then 1 else 2)
			end)
		end
	end
	local lapy = Obr.lapy(t)
	for i, s in PCHNIECIA do
		Mix.wybuch(self.kl, 12, PK:Lerp(lapy[i % 2 + 1].Position, 0.6), t - s, { zas = 3.2, zyc = 1.0, bok = 0.40, spad = 3, kier = BZ * 1.2 + Y * 1.2, ziarno = 50 + i, ton = { 3, 4, 7, 2, 5 } })
	end
end

---------------------------------------------------------------- 5. SUPERNOWA: długie promienie obracają się powoli, na końcu odlatują i cienieją
function M:_belki(t)
	local e = t - TE
	if e < 0 or e > 1.4 then
		for _, k in self.belki do self:_poloz(k, 0) end
		return
	end
	local c, fw = self:_finalPoz()
	local cf = CF(L.P(T):Lerp(c, wyjscie(udzial(0, 0.20, e), 2)) + fw * 1.4) * CFrame.lookAlong(ZERO, -fw)
	for i, k in self.belki do
		local od = 0.012 * ((i * 5) % NB)
		local x = wyjscie(udzial(0.02 + od, 0.22 + od, e), 3)
		local gr = x * (1 - gladko(0.42, 1.25, e))
		self:_poloz(k, if gr < 0.03 then 0 else V3(6.4 * gr, 4.9 * x * (0.85 + 0.3 * los(i, 6)), 3.0 * gr), cf * KAT(0, 0, (i - 0.5) / NB * TAU + 0.16 * e) * CF(0, 7 * gladko(0.4, 1.3, e), 0))
	end
end
function M:_odlamki(t)
	local e = t - TE
	if e < 0 or e > 2.2 then return end
	local c, fw = self:_finalPoz()
	local obr = CFrame.lookAlong(ZERO, -fw)
	L.naBoisku(function()
		for i = 1, 26 do -- klocki gwiazdy lecą po promieniach, zwalniają i zostają w powietrzu jak konfetti
			local z = los(i, 23)
			local a, zyc = i / 26 * TAU + 0.3 * los(i, 21), 1.2 + 0.9 * z
			if e < zyc then
				local p = c + obr * V3(cos(a), sin(a), -0.25 - 0.3 * z) * ((8 + 15 * los(i, 22)) * wyjscie(min(1, e / 1.1), 3)) - Y * (1.5 * max(0, e - 0.5) ^ 2)
				if p.Y > 0.4 then
					self.kl:grupa(c, obr)
					self.kl:kostka(p, (0.7 + 0.7 * z) * min(1, e * 9) * (1 - gladko(0.6 * zyc, zyc, e)), ({ 3, 7, 4, 2, 5, 6 })[i % 6 + 1])
				end
			end
		end
	end)
end

---------------------------------------------------------------- 6. po lwie zostaje mała iskra: po obronie ciepła i powolna, po golu odlatuje w górę
function M:_iskra(t)
	local kam = L.gdzieKamera()
	if GOL then
		local x = udzial(GASNIE + 0.55, GASNIE + 1.5, t)
		if x > 0 and x < 1 then
			local c, fw = self:_finalPoz()
			self:_poloz(self.iskra, 4.5 * gladko(0, 0.2, x) * (1 - gladko(0.4, 1, x)), CF(c + Y * (2.6 + 3 * x)) * CFrame.lookAlong(ZERO, -fw) * KAT(0, 0, 0.4 * sin(5 * t)))
		else
			self:_poloz(self.iskra, 0)
		end
		return
	end
	local e = t - PCHA - 0.92
	if e < 0 or t > 14.9 then
		self:_poloz(self.iskra, 0)
		return
	end
	local _, _, _, a = self:_gdzie(PCHA + 0.92)
	local p = a + Y * (-0.7 + 1.0 * wyjscie(udzial(0, 1.2, e), 2) - 1.6 * gladko(1.2, 3.0, e) + 0.16 * sin(2.6 * t)) + V3(0.3 * sin(1.4 * t), 0, 0)
	local w = sprezyscie(udzial(0, 0.3, e)) * (1 - gladko(2.2, 3.1, e)) * (1 + 0.10 * sin(4.2 * t))
	self:_poloz(self.iskra, 1.9 * w, CF(p) * CFrame.lookAlong(ZERO, (kam - p).Unit) * KAT(0, 0, 0.3 * sin(1.9 * t)))
	L.naBoisku(function()
		Mix.aura(self.kl, 6, p, 1.15, 1.2 * t, 0.22, function(_, i) return ({ 7, 3, 5 })[i % 3 + 1] end, w)
		Mix.wybuch(self.kl, 16, p, e, { zas = 2.4, zyc = 0.8, bok = 0.36, spad = 4, ziarno = 90, ton = { 3, 5, 7, 2 } })
	end)
end

local UDERZENIA = { -- chwila, miejsce, oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.2, 12, F * 4 + Y * 2 },
	{ LAPIE, false, F + Y * 0.2, 3.0, 10, Y }, -- miejsca tych dwóch zależą od gracza, więc liczą się w ustaw
	{ CIECIE, false, F, 6.5, 10, F * -4 }, -- odbicie: krąg zostaje za lwem
	{ KON, PK, BZ + Y * 0.25, 6.0, 20, BZ * 2.4 + Y * 1.4 },
	{ if GOL then PCHA else 99, PK, BZ + Y * 0.2, 5.0, 14, BZ * -3 },
}
function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl, gw = self.sc.bramka, self.roj, self.kl, self.gw
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.30 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.5 * gladko(0, 0.10, d2) * (1 - gladko(1.2, 2.4, d2)) else 0, TONY[3])
	roj:zacznij()
	kl:zacznij()
	gw:zacznij()
	self:_lew(t, r)
	self:_gwiazda(t, r)
	self:_ziemia(t)
	self:_iskryZLapy(t, r)
	self:_ryk(t)
	self:_slad(t, r)
	self:_planety(t)
	self:_walka(t)
	if GOL then
		self:_belki(t)
		self:_odlamki(t)
	end
	self:_iskra(t)
	if t < U1 + 0.2 then -- gwiazdki krążą wokół kotka
		local s = gladko(GRZYWA, RYK, t) * (1 - gladko(U1 - 0.1, U1 + 0.15, t))
		gw:grupa(B0, OS)
		for i = 1, 6 do
			local a = 1.1 * t + i * TAU / 6
			gw:kostka(U.O + (F * cos(a) + R * sin(a)) * 3.3 + Y * (1.6 + 1.1 * sin(1.7 * t + 2 * i)), 0.95 * s * (0.8 + 0.2 * sin(5 * t + i)), i % 3 + 1)
		end
	end
	UDERZENIA[2][2], UDERZENIA[3][2] = lot(LAPIE), lot(CIECIE) - F * 1.5
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.2 and not (z[1] == LAPIE and t >= CIECIE) then -- po cięciu klocki z kłapnięcia leciałyby między kamerą a twarzą lwa
			local x = e / 0.5
			if x < 1 then Mix.pierscien(kl, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.62 * (1 - gladko(0.35, 1, x)), function(_, j) return ({ 3, 4, 7 })[j % 3 + 1] end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.8, bok = 0.44, kier = z[6], ziarno = i, ton = { 2, 3, 4, 7, 5, 6 } })
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then -- piłka wraca jak spadająca gwiazda
		for i = 1, 16 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.55 * (1 - i / 17), 3 + i % 3)
			end
		end
	end
	local zar = if t < U1 then 0.7 * gladko(GRZYWA, RYK, t) elseif GOL then mix(1, 0.3, gladko(12.2, 13.3, t)) * (1 - gladko(WRACA, 15.5, t)) else 1 - gladko(PCHA, PCHA + 0.3, t)
	Mix.barwa(self.sc.pilka.m, BIEL:Lerp(RGB(255, 226, 140), zar))
	roj:skoncz()
	kl:skoncz()
	gw:skoncz()
	-- światło idzie z piłką: oświetla twarz lwa od przodu
	self.lampaZ.CFrame = if self.widac and t >= CIECIE and t < PCHA then CF(L.P(r.p) + self.lebDir * 1.8 + Y * 1.4) else L.W(CF(r.p + V3(0, 1.4, 1.2)))
	local bs = 0
	for _, z in { { GWIAZDA, 0.8 }, { RYK, 0.9 }, { U1, 0.8 }, { KON, 1.1 }, { TE, 1.4 } } do
		local e = t - z[1]
		if e > -0.03 and e < 1 then bs = max(bs, z[2] * min(1, (e + 0.03) * 24) * exp(-5 * max(0, e))) end
	end
	self.lampa.Brightness = 0.7 * zar + bs
	if GOL then
		local w = gladko(TE, TE + 0.12, t) * (1 - gladko(GASNIE, GASNIE + 0.6, t))
		self.swiatloF.Brightness = w * (1.2 + 1.4 * exp(-4 * max(0, d2)))
		if w > 0 then
			local c, fw = self:_finalPoz()
			self.lampaF.CFrame = CF(c - fw * 9 + Y * 1.5)
		end
	end
end

---------------------------------------------------------------- kamera: do cięcia zwykła, tylko dogania piłkę; potem przed lwem, z boku toru i przy obronie; od pęknięcia planszy znów zwykła
-- gdzie w kadrze jest piłka (−1 lewy brzeg, 0 środek): z prawej stoi plansza bramkarza, a głowa lwa jest za piłką, więc przy locie w prawo stoi bardziej w lewo
local KADR = {
	[1] = { { CIECIE, -0.30 }, { 3.80, -0.23 }, { 4.05, -0.26 }, { 4.50, -0.42 }, { KON, -0.30 }, { 5.4, 0 } },
	[-1] = { { CIECIE, -0.30 }, { 3.80, -0.45 }, { 4.05, -0.45 }, { 4.50, -0.30 }, { KON, -0.10 }, { 5.4, 0 } },
}
local function przodem(t, pil, pol) -- kamera przed lwem i z boku toru
	local K = MIEJSCE.KAM
	local bok = klucze(KADR[MIEJSCE.STR], t, 2) * pol -- lew stoi w bok od osi kadru, więc oś kadru ma inny kąt niż spojrzenie na lwa
	local przy, b = gladko(4.3, KON, t), rad(klucze(K, t, 2)) - MIEJSCE.STR * math.atan(bok)
	local ku = MIEJSCE.KI * cos(b) + MIEJSCE.KI:Cross(Y) * (MIEJSCE.STR * sin(b)) -- od lwa do kamery
	local dl = klucze(K, t, 3) + 3.0 * ODJAZD * przy
	local cel = pil * POZIOM - Y:Cross(ku) * (bok * dl)
	return CFrame.lookAt(cel + ku * dl + Y * klucze(K, t, 4), cel + Y * (klucze(K, t, 5) + 1.4 * ODJAZD * przy))
end
local function szpara(t) -- o ile przerwa między planszami jest przesunięta przez różnicę sił (jak w Starcie.luau)
	if t < Czas.BOJ - 0.1 then return 0 end
	local a, o = Starcie.sila(-1, t), Starcie.sila(1, t)
	return 0.17 * math.tanh(3 * (a - o) / max(1, a + o)) * gladko(Czas.BOJ - 0.1, Czas.BOJ + 0.6, t)
end
function M.ujecie(t, cf, pil, pol)
	if t < CIECIE then -- dogania piłkę tak, że w chwili cięcia pysk jest dokładnie tam, gdzie zaraz po nim
		local q = cf:PointToObjectSpace(pil)
		return cf * CF(q - q:Lerp(przodem(CIECIE, MIEJSCE.C, pol):PointToObjectSpace(MIEJSCE.C), gladko(U1 + 0.08, CIECIE, t)))
	end
	local str = MIEJSCE.STR
	local zwykla = gladko(KON + 0.05, 5.75, t) -- siłowanie i wynik: ujęcie z init.luau
	if t < PCHA + 0.4 then -- siłowanie: lew i obrona stoją w przerwie między planszami; z lewej strony bramki kamera patrzy z góry, ponad dłońmi obrony
		local x = 1 - gladko(PEK, PCHA + 0.4, t)
		local q = cf.Position - cf.RightVector * ((1.6 * str + 21 * pol * szpara(t)) * x)
		cf = CFrame.lookAt(q + Y * ((if str < 0 then 6 else 1.5) * x), q + cf.LookVector * 22)
	end
	return if zwykla >= 1 then cf else przodem(t, if t < KON then pil else PK, pol):Lerp(cf, zwykla)
end

function M:sila(t) -- bloom: do 0,5, tylko w samym wybuchu supernowej na mgnienie 1
	local s = 0.18 * gladko(GWIAZDA, TWARZ, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { RYK, 0.35, 4 }, { U1, 0.35, 7 }, { KON, 0.5, 6 }, { TE, 1.0, 8 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
