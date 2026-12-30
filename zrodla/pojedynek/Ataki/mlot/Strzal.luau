--!native
--!optimize 2
-- STRZAŁ „MAGMA HAMMER”: kotek kowal kuje piłkę na kowadle (kling, kling, KLANG), z każdym uderzeniem piłka jaśnieje, a po murawie biegną dalej pęknięcia z lawą.
-- Rozżarzoną kopie z powietrza: leci nisko i orze za sobą bruzdę, a przed bramką z krateru wyskakuje olbrzymi młot z kocią łapką i przybija ją do obrony jak gwóźdź.
-- W siłowaniu każde pchnięcie to jedno uderzenie, murawa wokół obrońcy pęka coraz szerzej. Potem zamach zza kadru, cień na boisku, cisza i BUUM.
-- Gol: za bramką wyrasta góra ze słupów bazaltu, młot spada z nieba i wbija się w szczyt, lawa tryska, a kotek nawet się nie ogląda i zdmuchuje dymek z młotka; bramka stygnie na ciemne żelazo.
-- Obrona: młot dzwoni jak dzwon, drżenie przechodzi na kotka, żar gaśnie i obuch zsuwa się z trzonka. Za chwilę to samo robi mały młotek, prosto na łapę.
-- Chwile: Plan.luau. Rzeźby: modele/skille/mlot.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko oprócz kowadła przy kotku liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local P = require(script.Parent.Plan)
local DaneO, DaneK, DaneZ, DaneG = require(script.Parent.DaneObucha), require(script.Parent.DaneKowadla), require(script.Parent.DaneZiemi), require(script.Parent.DaneGory)
local gladko, udzial, wyjscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 biały żar, 2 żółty, 3 pomarańcz, 4 czerwień, 5 bazalt, 6 jasny dym, 7 dym, 8 cień i obwódka piłki
local TONY = { RGB(255, 246, 190), RGB(255, 206, 74), RGB(255, 140, 28), RGB(232, 66, 20), RGB(84, 62, 70), RGB(214, 200, 204), RGB(158, 140, 156), RGB(30, 10, 22) }
local BIEL, ZIMNY = Color3.new(1, 1, 1), RGB(74, 48, 56)
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka opiera się o obronę
local TE = if GOL then Czas.U2 else 99 -- piłka w siatce
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local KW = P.KOW_WYS
local HK = 1.35 -- na tej wysokości kotek trafia spadającą piłkę
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end
local function stoi(p, k) return CFrame.fromMatrix(p, k:Cross(Y).Unit, k) end -- krąg w płaszczyźnie prostopadłej do k (k prawie poziomy)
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

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local LOT -- { czas, ile studów w stronę bramki, wysokość }
local JEDZIE -- { czas, ile studów w stronę bramki dojechała kamera }
local function tor(t) return START + KIER * klucze(LOT, t, 2) + Y * klucze(LOT, t, 3) end
local UGI = { { TE, 0 }, { TE + 0.10, 1.75 }, { TE + 0.28, 2.20 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 14.10, WRACA -- (gol) piłka wraca do strzelca łukiem
local function naKowadle(t) -- wysokość piłki przed kopnięciem
	local h = RP + KW * gladko(P.KOWADLO, P.KOWADLO_STOI, t) + 0.55 * sin(pi * udzial(P.KOWADLO + 0.10, P.KOWADLO_STOI + 0.10, t))
	for i, u in P.KUJE do
		local e = t - u
		if e > 0 and i < 3 then h += (0.30 + 0.12 * i) * abs(sin(pi * min(1, e / 0.24))) + 0.12 * abs(sin(pi * udzial(0.24, 0.40, e))) end -- odskakuje od blatu
	end
	return h
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		if t <= P.WYSKOK then return V3(B0.X, naKowadle(t), B0.Z) end
		local x = udzial(P.WYSKOK, U1, t)
		return V3(B0.X, mix(RP + KW, HK, x) + 4 * 1.9 * x * (1 - x), B0.Z)
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local s = gladko(KON, KON + 0.3, t) * (1 - gladko(PCHA - 0.15, PCHA, t))
		return PK + (BX * (0.045 * sin(t * 59)) + Y * (0.045 * sin(t * 51 + 1))) * s - BZ * (0.34 * Kot.pcha(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then
		local x = udzial(PCHA, TE, t)
		return PK:Lerp(T, x ^ 1.15) + Y * (0.5 * 4 * x * (1 - x))
	end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		return BRAMA * V3(HIT.X - 0.4 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), HIT.Z + RP - w + 1.6 * wyjscie(udzial(0.28, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (5 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 5.2, 26, 0, t - NIES1, 0.40)
end
local OBR = { { 0, 0 }, { P.KUJE[1], 0 }, { P.KUJE[1] + 0.2, 0.5 }, { P.KUJE[2], 0.6 }, { P.KUJE[2] + 0.2, 1.2 }, { P.KUJE[3], 1.3 }, { P.WYSKOK, 1.3 }, { U1, 6 }, { U1 + 0.12, 8 }, { 4.0, 22 }, { KON, 38 }, { PCHA, 38 } }
for _, w in if GOL then { { TE, 41 }, { TE + 0.25, 43 }, { TE + 1.4, 43.5 }, { TE + 2.3, 14 * pi }, { NIES0, 14 * pi }, { NIES1 + 0.1, 10 * pi }, { D, 10 * pi } } else { { Czas.LAP, 40 }, { Czas.RZUT, 40 }, { WRACA, 34 }, { 15.7, 10 * pi }, { D, 10 * pi } } do table.insert(OBR, w) end
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { P.KOWADLO, 0.10 }, { P.KUJE[1], 0.14 }, { P.KUJE[2], 0.20 }, { P.KUJE[3], 0.42 }, { U1, 0.26 }, { P.PEKA, 0.10 }, { P.MLOT, 0.34 }, { KON, 0.62 } }
for i, s in P.BICIA do table.insert(M.WSTRZASY, { s, 0.20 + 0.03 * i }) end
for _, w in if GOL then { { P.PRZEBIJA, 0.55 }, { TE, 0.42 }, { P.GORA, 0.14 }, { P.GORA + 0.25, 0.14 }, { P.WBIJA, 0.60 } } else { { P.PRZEBIJA, 0.40 }, { P.OBUCH_LEZY, 0.42 }, { P.NA_LAPE, 0.10 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- olbrzymi młot: miejsce i pochylenie
-- Rusza się w pionowej płaszczyźnie wzdłuż kierunku uderzenia S. OS_: punkt trzonka 9 studów pod obuchem; młot kiwa się wokół niego jak w czyichś łapach pod ziemią.
local LP, PCH = 9, 22 -- odległość osi od obucha i pochylenie w chwili uderzenia (stopnie)
-- wielkość młota: w siłowaniu mieści się między planszami i rośnie z każdym ciosem, stygnąc maleje, na ostatni cios jest prawie dwa razy większy
local WLK = { { 4.60, 0.94 }, { KON, 0.72 }, { P.BICIA[1], 0.73 }, { P.BICIA[1] + 0.2, 0.77 }, { P.BICIA[2], 0.77 }, { P.BICIA[2] + 0.2, 0.82 }, { P.STYGNIE, 0.82 }, { P.SLABY, 0.70 }, { P.ZAR, 0.70 }, { 9.10, 0.98 }, { 9.22, 0.93 }, { P.NAPINA, 0.93 }, { P.CIEN, 1.32 }, { 11.05, 1.32 } }
if not GOL then table.insert(WLK, { P.OBUCH_SPADA, 0.98 }) end
local function wlk(t) return klucze(WLK, t, 2) end
-- żar młota, krateru i pęknięć w siłowaniu
local ZAR = { { P.MLOT + 0.2, 0.45 }, { P.MLOT_STOI, 1 }, { P.STYGNIE, 1 }, { 7.85, 0.16 }, { P.ZAR, 0.08 }, { 9.10, 1 }, { D, 1 } }
local S, S0 = -BZ, F -- kierunek uderzenia: w siłowaniu i gdy młot wyskakuje z krateru
local BAZA, KRATER = PK * POZIOM, START -- na ziemi: pod piłką w obronie i tam, gdzie wyskakuje
local function osia(w) -- oś w siłowaniu: ile za piłką i jak wysoko, żeby lico młota dotykało piłki
	local f, d = rad(PCH), 1.22 * RP + 4.4 * w
	return -cos(f) * d - LP * w * sin(f), PK.Y + sin(f) * d - LP * w * cos(f)
end
-- czas, pochylenie (ujemne: odchylony do tyłu), o ile wyżej, o ile dalej w tył od miejsca uderzenia, 0 przy kraterze … 1 przy obronie
local MK = {
	{ P.MLOT - 0.06, 0, -19, 0, 0 }, { P.MLOT, 0, -17, 0, 0 }, { P.MLOT + 0.22, 0, 3.6, 0, 0 }, { P.MLOT_STOI, 2, 2.2, 0, 0 }, { P.ZAMACH - 0.06, 5, 2.6, 0, 0 },
	{ P.CISZA - 0.06, -58, 7.0, 1.5, 0.72 }, { 4.86, -60, 7.0, 1.2, 0.90 }, { KON, PCH, 0, 0, 1 }, { KON + 0.07, PCH - 9, 0.5, 0.5, 1 }, { KON + 0.20, PCH - 3, 0, 0.1, 1 },
}
local B1, B2, B3, B4 = P.BICIA[1], P.BICIA[2], P.BICIA[3], P.BICIA[4]
for _, w in {
	{ B1 - 0.50, PCH - 16, 1.0, 0.4, 1 }, { B1 - 0.18, PCH - 34, 2.2, 0.8, 1 }, { B1 - 0.11, PCH - 34, 2.2, 0.8, 1 }, { B1, PCH, 0, 0, 1 }, { B1 + 0.10, PCH - 7, 0.4, 0.3, 1 }, { B1 + 0.28, PCH - 2, 0, 0, 1 },
	{ B2 - 0.50, PCH - 26, 2.0, 0.5, 1 }, { B2 - 0.18, PCH - 50, 4.2, 0.9, 1 }, { B2 - 0.11, PCH - 50, 4.2, 0.9, 1 }, { B2, PCH, 0, 0, 1 }, { B2 + 0.10, PCH - 9, 0.4, 0.5, 1 },
	{ P.STYGNIE + 0.1, PCH - 8, -0.3, 0.5, 1 }, { 7.80, PCH - 13, -1.2, 0.9, 1 }, { 8.06, PCH - 15, -1.0, 1.1, 1 }, { P.SLABY, PCH - 3, -0.5, 0.3, 1 }, { P.SLABY + 0.12, PCH - 8, -1.0, 0.6, 1 }, { P.ZAR - 0.05, PCH - 13, -1.6, 0.9, 1 }, -- gaśnie i prawie się wywraca, trzeci cios jest głuchy
	{ 9.10, PCH - 52, 3.6, 1.4, 1 }, { B4 - 0.18, PCH - 82, 7.4, 1.2, 1 }, { B4 - 0.12, PCH - 82, 7.4, 1.2, 1 }, { B4, PCH, 0, 0, 1 }, { B4 + 0.10, PCH - 10, 0.6, 0.6, 1 }, { B4 + 0.30, PCH - 2, 0, 0, 1 }, -- rozżarzony na nowo, większy, zamach wyżej niż kiedykolwiek
} do table.insert(MK, w) end
for _, w in { { P.NAPINA, PCH - 4, 0.2, 0, 1 }, { P.CIEN, -84, 26, 0, 1 }, { 10.80, -88, 27, 0, 1 }, { P.PRZEBIJA, PCH, 0, 0, 1 } } do table.insert(MK, w) end
if GOL then for _, w in { { 11.02, PCH - 12, 0.8, 0.9, 1 }, { 11.14, PCH - 3, 0, 0.3, 1 }, { 11.24, PCH - 8, -0.6, 0.6, 1 }, { 11.52, PCH - 60, 36, 0, 1 }, { 11.6, PCH - 70, 44, 0, 1 } } do table.insert(MK, w) end
else for _, w in { { 11.10, PCH - 9, 0.4, 0.6, 1 }, { 11.40, PCH - 16, 0, 0.8, 1 }, { 11.62, PCH - 16, 0, 0.8, 1 }, { 11.80, PCH - 12, 0, 0.8, 1 }, { 12.30, PCH - 22, 0, 0.8, 1 }, { 12.62, PCH - 118, -2.2, 0.8, 1 }, { D, PCH - 118, -2.2, 0.8, 1 } } do table.insert(MK, w) end end
local XG, ZG, HG = 7.0, -7.0, 9.6 -- (gol) szczyt góry w układzie bramki
local function katMiedzy(a, b) return math.atan2(a:Cross(b).Y, a:Dot(b)) end
local function obrocY(v, a) return CFrame.Angles(0, a, 0) * v end
-- → CFrame środka obucha (X kierunek uderzenia, Y w górę wzdłuż trzonka), wielkość, kierunek uderzenia; wszystko na boisku
function M:_gdzie(t)
	if GOL and t > 11.6 then -- spada z nieba trzonkiem w dół i wbija się w szczyt
		local e = t - P.WBIJA
		local h = if e < 0 then 118 * e * (e - 0.12) else 0
		local dr = if e > 0 then exp(-6 * e) * sin(44 * e) else 0
		return BRAMA * CF(XG + 0.3, HG + 6.9 + h, ZG) * KAT(0, 0.10, 0) * KAT(0, 0, rad(-7 + 4 * dr + (if e < 0 then 200 * e else 0))), 1.95, BX
	end
	local fi, wy, tyl, w = klucze(MK, t, 2), klucze(MK, t, 3), klucze(MK, t, 4), klucze(MK, t, 5)
	local kier = obrocY(S0, katMiedzy(S0, S) * w)
	if not GOL and t > P.DZWONI - 0.04 then -- dzwoni: drży od obucha po trzonek
		local e = t - P.DZWONI + 0.04
		fi += 10 * exp(-3.0 * e) * sin(TAU * 12.5 * e)
	end
	local f = rad(fi)
	local baza = KRATER:Lerp(BAZA, w)
	local wl = wlk(t)
	local osA, osY = osia(wl)
	local a = mix(0, osA, w) - tyl
	local wzdl = kier * sin(f) + Y * cos(f)
	local os = baza + kier * a + Y * (mix(-1.6, osY, w) + wy)
	return CFrame.fromMatrix(os + wzdl * (LP * wl), kier * cos(f) - Y * sin(f), wzdl), wl, kier
end

---------------------------------------------------------------- kamera: z boku i z przodu na kowadło, z każdym uderzeniem bliżej, przy KLANG odskakuje, żeby pokazać pęknięcia, potem nisko za piłką
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local FINAL_KAT = 0.10
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local PO_OBRONIE -- { gdzie stoi kamera gry po obronie (na ziemi), kierunek od bramki do niej }
local KON_D, KON_H, KON_Y = 30, 3.2, 8.8 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy
local function kier(k) return KIER * cos(rad(k)) - PRAWO * (STRONA * sin(rad(k))) end
local function wBoisku(p)
	local q = BRAMA:PointToObjectSpace(p)
	return abs(q.X) < 30.5 and q.Z < 100
end
local function bezpiecznie(G, k, d) -- najbliższy kąt, przy którym kamera nie wychodzi za ścianę
	for i = 0, 100, 4 do
		for z = 1, -1, -2 do
			local a = k + i * z
			if a > 40 and a < 178 and wBoisku(G + kier(a) * d) then return a end
		end
	end
	return 172
end
local function kadr(G, k, d, h, y, x0, pol)
	local dir = kier(k)
	local bok = (-dir):Cross(Y)
	G -= bok * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
local function ustawKoniec()
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(0.2, 0, 0)
	return G + dir * KON_D + Y * KON_H, G + Y * KON_Y
end
local function przedKamera(p, ku, d, pol)
	local praw = (-ku):Cross(Y)
	local przod = (ku + praw * 0.34).Unit
	Kot.SCENA = { p - ku * d - praw * (0.53 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else klucze(JEDZIE, t, 2)) - a[7])
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		-- po kopnięciu omija kotka łukiem, bo z niektórych miejsc przelatywała mu przed samym nosem
		local r = c2 - START + KIER * 2.1
		local b = 0.5 * (sqrt(max(0, 74 - r:Dot(KIER) ^ 2)) + STRONA * r:Dot(PRAWO)) -- ile brakuje do 8,6 kroku w bok od niego
		c2 -= PRAWO * (STRONA * (b + sqrt(b * b + 0.6)) * gladko(U1, 3.32, t))
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
	end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	if c2 then
		local x = gladko(4.62, 5.24, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	if t > 5.2 and t < 10.8 then cel -= (-PO_OBRONIE[2]):Cross(Y) * (1.7 * gladko(5.3, 5.8, t) * (1 - gladko(10.2, 10.6, t))) end -- w przerwie między planszami piłka stoi trochę w prawo, żeby zmieścił się młot
	if t > 10.2 and t < 11.8 then -- ostatni cios na pełny kadr: kamera odjeżdża nisko, na boisku zostaje cień, cisza, a młot spada zza kadru
		local x = gladko(10.26, 10.64, t) * (1 - gladko(11.16, 11.56, t))
		local ku = PO_OBRONIE[2]
		p = p:Lerp(BAZA + ku * 25 + Y * 3.0, x)
		cel = cel:Lerp(BAZA + (-ku):Cross(Y) * (-1.6) + Y * 5.6, x)
	end
	if GOL then
		local a, b = ustawKoniec()
		local x = gladko(11.16, TE + 0.40, t) * (1 - gladko(14.35, 15.1, t))
		p, cel = p:Lerp(a, x), cel:Lerp(b, x)
	end
	if t > 6 then
		if GOL then przedKamera(p * POZIOM, ((p - cel) * POZIOM).Unit, 13.0, pol) else przedKamera(PO_OBRONIE[1], PO_OBRONIE[2], 12.6, pol) end -- kotek ląduje z lewej, blisko kamery, przodem do niej
	end
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(St, k)
	START, KIER, PRAWO = St * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local h = max(e * 0.45, e - 10.5) -- tu zatrzymuje się kamera
	LOT = { { U1, 0, HK }, { 3.24, 0.10 * e, 2.0 }, { 3.46, 0.30 * e, 2.1 }, { 4.00, 0.60 * e, 2.0 }, { 4.50, 0.82 * e, 2.0 }, { 4.84, 0.955 * e, PK.Y - 0.55 }, { KON, e, PK.Y }, { KON + 0.2, e + 1.5, PK.Y } }
	JEDZIE = { { U1, 0 }, { 3.26, 0.12 * h }, { 3.50, 0.48 * h }, { 3.80, 0.84 * h }, { 4.15, h }, { 5.4, h + 0.6 } }
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a0, a1, a2, a25
	local KT = START - k * 3.0 -- kotek
	for _, st in { 1, -1 } do
		STRONA = st
		a0, a1, a2, a25 = bezpiecznie(KT, 62, 12), bezpiecznie(START, 66, 12.5), bezpiecznie(START, 76, 16), bezpiecznie(START + k, 104, 14.5)
		if min(a1, a2, a25) > 48 and max(a1, a2, a25) < 140 and abs(a0 - 62) < 40 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	Kot.STRONA = STRONA
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- z prawej strony kotek stoi na lewo od piłki, a lewy bok ekranu zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (h * 0.5), 158, 14), bezpiecznie(START + k * h, 166, 15)
	local K1, K2, K3 = P.KUJE[1], P.KUJE[2], P.KUJE[3]
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.24, mix(166, a0, 0.42), 14.6, 5.0, 3.1, x(0.24, 0.32), 1.8 },
		{ 0.62, a0 + 2, 13.4, 3.6, 3.1, x(0.26, 0.26), 1.5 }, { K1, mix(a0, a1, 0.4), 12.2, 3.0, 3.0, x(0.27, 0.26), 1.4 }, { K1 + 0.5, mix(a0, a1, 0.6), 11.8, 2.9, 3.1, x(0.27, 0.26), 1.4 },
		{ K2, a1, 11.0, 2.8, 3.1, x(0.28, 0.27), 1.35 }, { K3 - 0.10, a1 + 1, 10.4, 2.7, 3.3, x(0.28, 0.27), 1.3 },
		{ K3 + 0.16, mix(a1, a2, 0.8), 15.2, 5.6, 2.2, x(0.20, 0.30), 0.7 }, { 2.88, mix(a2, a25, 0.35), 15.6, 5.0, 2.5, x(0.10, 0.28), 0.4 },
		{ 3.10, a25, 14.5, 3.4, 2.6, x(-0.10, 0.16), 0 }, { 3.30, mix(a25, a3, 0.45), 13.4, 2.8, 2.6, x(-0.22, -0.08), 0 }, { 3.55, mix(a25, a3, 0.86), 13.2, 2.6, 3.6, -0.26, 0 }, { 3.86, a3, 14.0, 2.7, 5.4, -0.27, 0 }, { 4.16, a4, 15.0, 2.8, 6.4, -0.27, 0 },
		{ 4.60, a4 + 1, 15.6, 3.4, 6.5, -0.24, 0 }, { 4.90, a4, 16.0, 4.4, 5.2, -0.10, 0 }, { 5.35, a4, 17.0, 5.6, 4.6, 0, 0 },
	}
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	local ku = BZ * cos(psi) + BX * sin(psi)
	local praw = (-ku):Cross(Y)
	S = (praw * 0.95 - ku * (if psi < 0 then 0.62 else 0.30)).Unit -- zawsze z lewej strony ekranu: po prawej stoją bramkarze i szersza plansza; przy kamerze z drugiej strony bliżej niej, przed rzeźbą obrony
	S0 = (PRAWO * 0.94 + k * 0.34).Unit
	BAZA, KRATER = PK * POZIOM, START + k * (e - 5.5) - PRAWO * 3.6
	PO_OBRONIE = { PK * POZIOM + ku * 16.5 - (-ku):Cross(Y) * 1.5, ku }
	FINAL_KAT = 0.08 * (if fi < 0 then -1 else 1)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end

---------------------------------------------------------------- jedna bryła: wielkość (liczba albo Vector3, 0: nie ma jej), miejsce na boisku, żar 0–1 (nil: bez zmian)
local ZERO_W = 0.02
local function pokaz(k, w, cf)
	local v = type(w) == "number"
	local wl = (if v then w else w.Y) > ZERO_W
	if k.wl ~= wl then
		k.wl = wl
		k.m.Transparency = if wl then 0 else 1
	end
	if not wl then return end
	if k.w ~= w then
		k.w = w
		k.m.Size = k.b * w
	end
	L.stan(k.m, cf)
end
local function zar(k, x, b) -- lawa stygnie: od własnej barwy do ciemnego kamienia
	x = math.round(math.clamp(x, 0, 1) * 14) / 14
	if k.zar == x then return end
	k.zar = x
	Mix.barwa(k.m, if x >= 1 then BIEL else (b or ZIMNY):Lerp(if x > 0.5 then BIEL else RGB(214, 92, 58), if x > 0.5 then x else 2 * x * 0.8))
end
local function mrok(k, x) -- cień na skałach
	x = math.round(x * 8) / 8
	if k.mrok == x then return end
	k.mrok = x
	Mix.barwa(k.m, BIEL:Lerp(RGB(74, 52, 96), x))
end
local function wyskok(e, kop) -- płyta wyskakuje i osiada
	if e <= 0 then return 0 end
	return gladko(0, 0.06, e) + (kop or 1.2) * exp(-((e - 0.09) / 0.07) ^ 2)
end
local function podbicie(t, chwile, moc) -- ile dokłada każde uderzenie
	local w = 0
	for _, s in chwile do
		local e = t - s
		if e > 0 and e < 0.6 then w += moc * exp(-((e - 0.08) / 0.07) ^ 2) end
	end
	return w
end

---------------------------------------------------------------- młot
function M:_mlot(t)
	local jest = t > P.MLOT - 0.04 and t < 14.55 and not (GOL and t > 11.52 and t < P.WBIJA - 0.42)
	local ml = self.ml
	if not jest then
		if self.mlWl then
			self.mlWl = false
			for _, k in ml do pokaz(k, 0) end
		end
		self.cf = nil
		return
	end
	self.mlWl = true
	local cf, w, kie = self:_gdzie(t)
	if t > 14.0 then cf -= Y * (22 * gladko(14.0, 14.5, t)) end
	self.cf, self.wlk, self.kier = cf, w, kie
	local ob = cf
	if not GOL and t > P.OBUCH_SPADA - 0.1 then -- obuch zsuwa się z trzonka, spada przed niego i zostaje na ziemi
		local e = t - P.OBUCH_SPADA
		local x = udzial(P.OBUCH_SPADA, P.OBUCH_LEZY, t)
		local q = max(0, t - P.OBUCH_LEZY)
		local ku = poziom(L.gdzieKamera() - cf.Position, BZ)
		local od = CFrame.fromMatrix(cf.Position, cf.XVector, cf.YVector)
		local dol = 6.5 * w * 0.4 + 0.4
		local na = (cf.Position - kie * 2.2) * POZIOM - ku * 2.2 + Y * (dol + 0.5 * abs(sin(pi * min(1, q / 0.22))) * (if q < 0.22 then 1 else 0))
		local obr = CFrame.fromMatrix(ZERO, kie, Y)
		local p = od.Position:Lerp(na, x) + Y * ((od.Position.Y - na.Y) * (x - x ^ 2.2) + 1.6 * x * (1 - x))
		if e < 0 then p += cf.YVector * (0.7 * gladko(-0.1, 0, e)) end
		ob = (cf.Rotation:Lerp(obr, gladko(0.1, 1, x))) + p
		if t > 13.0 then ob -= Y * (9 * gladko(13.0, 13.7, t)) end
		if t > 12.9 then cf -= Y * (9 * gladko(12.9, 13.4, t)) end
	end
	self.ob = ob
	local ciepl = klucze(ZAR, t, 2) * (if GOL then 1 else 1 - gladko(P.DZWONI + 0.05, P.OBUCH_LEZY, t))
	if GOL and t > 12.6 then ciepl = mix(1, 0.62, gladko(12.7, 13.8, t)) end
	pokaz(ml.Trzon, w, cf)
	for _, n in { "Obuch", "Zyly", "Znak", "Bijak" } do pokaz(ml[n], w, ob) end
	zar(ml.Zyly, ciepl)
	zar(ml.Bijak, ciepl)
	zar(ml.Znak, if GOL and t > 12 then 1 else ciepl)
end

---------------------------------------------------------------- ziemia: pęknięcia, bruzda, krater, kowadło, cień, góra
local DL_PASA, OKNO = 2.4, 11
function M:_ziemia(t)
	-- kowadło
	local e = t - P.KOWADLO
	local kow = gladko(0, P.KOWADLO_STOI - P.KOWADLO, e) * (1 - gladko(P.WYSKOK + 0.02, P.WYSKOK + 0.26, t))
	local dr = podbicie(t, P.KUJE, 0.05)
	local kcf = CF(START - Y * ((1 - kow) * 1.8 + dr)) * CFrame.lookAlong(ZERO, KIER) * KAT(0, pi / 2 * -STRONA, 0)
	pokaz(self.kow, if kow > 0 then 1 else 0, kcf)
	pokaz(self.kowL, if kow > 0 then 1 else 0, kcf)
	if kow > 0 then zar(self.kowL, 0.35 + 0.65 * gladko(P.KUJE[1], P.KUJE[3], t)) end
	-- cień przed ostatnim uderzeniem: im wyżej młot, tym ciemniej na ziemi
	local cien = gladko(P.NAPINA + 0.12, P.CIEN + 0.04, t) * (1 - gladko(P.PRZEBIJA - 0.03, P.PRZEBIJA, t))
	-- trzy kręgi pęknięć: przy kowadle, pod obroną, przed bramką po golu
	local gdzie, od, znika, cieplo
	local rosnie = 1
	for i, s in P.BICIA do rosnie += (if i == 4 then 0.38 elseif i == 3 then 0.10 else 0.22) * gladko(s - 0.02, s + 0.07, t) end
	rosnie = mix(rosnie, 0.8, gladko(11.2, 11.5, t))
	if t < 4.4 then
		gdzie = CFrame.lookAlong(START, KIER)
		od = { P.KUJE[1], P.KUJE[2], P.KUJE[3] }
		znika = function(i) return 1 - gladko(3.60 + 0.05 * i, 3.86 + 0.05 * i, t) end
		cieplo = 1
	elseif t < PCHA + 0.35 or not GOL then
		gdzie = CFrame.lookAlong(BAZA, S)
		od = { KON, P.BICIA[2], P.BICIA[4] }
		znika = function(i) return if GOL then 1 - gladko(PCHA + 0.02, PCHA + 0.30, t) else 1 - gladko(12.9 + 0.1 * (3 - i), 13.5 + 0.1 * (3 - i), t) end
		cieplo = klucze(ZAR, t, 2) * (if GOL then 1 else 1 - gladko(11.2, 12.4, t))
	else
		gdzie = CFrame.lookAlong(BRAMA * V3(HIT.X, 0, 2.6), BZ)
		od = { TE, TE + 0.05, TE + 0.10 }
		znika = function(i) return 1 - gladko(14.0 + 0.04 * i, 14.3 + 0.04 * i, t) end
		cieplo = 1 - 0.75 * gladko(12.8, 13.9, t)
	end
	for i, k in self.kregi do
		local w = wyskok(t - od[i], if t < 4.4 then 0.35 else 0.9)
		if w > 0 then
			if t < 4.4 then w += podbicie(t, P.KUJE, 0.25)
			elseif t < 14 and gdzie.Position == BAZA then w *= rosnie end -- płyty rosną skokami, więc obrońca wygląda, jakby osiadał coraz głębiej
			if t > KON and t < 11.2 then w += podbicie(t, P.BICIA, 0.5) + podbicie(t, { P.PRZEBIJA }, 0.8) end
			if GOL and t > 12 then w += podbicie(t, { P.WBIJA }, 0.5) end
			w *= znika(i)
		end
		if i == 1 and t < 2 then -- pierwszy krąg wypycha już kowadło; lawa zapala się od pierwszego uderzenia
			w = max(w, 0.6 * wyskok(t - P.KOWADLO, 0.5))
			cieplo = 0.1 + 0.9 * gladko(P.KUJE[1], P.KUJE[1] + 0.05, t)
		end
		w = math.round(w * 25) / 25
		pokaz(k, if w > ZERO_W then V3(1, w, 1) else 0, gdzie)
		pokaz(k.L, if w > ZERO_W then V3(1, min(1, w), 1) else 0, gdzie + Y * 0.02)
		zar(k.L, cieplo * (1 - 0.6 * cien))
		mrok(k, cien)
	end
	-- bruzda za piłką: odcinki wyskakują, gdy przelatuje nad nimi piłka, i stygną
	local front = klucze(LOT, t, 2) + 0.6
	local n = math.floor(front / DL_PASA)
	local sciana = CFrame.lookAlong(ZERO, KIER)
	for j, k in self.pasy do
		local nr = n - (n - j) % #self.pasy
		local s = (nr + 0.5) * DL_PASA
		local w, d = 0, front - s
		if t > U1 and t < 13.6 and nr >= 1 and s < DROGA - 1.6 then
			w = (0.50 * gladko(-1.2, 0.6, d) + 0.65 * exp(-((d - 1.4) / 1.5) ^ 2) * (1 - 0.8 * gladko(KON, KON + 0.4, t))) * (1 - gladko(OKNO * DL_PASA - 3.6, OKNO * DL_PASA - 1.2, d))
			w *= 1 - gladko(5.5 + 0.03 * (n - nr), 5.8 + 0.03 * (n - nr), t) -- w siłowaniu chowa się w murawie: tam rosną kręgi
			w = math.round(w * 25) / 25
		end
		local cf = CF(START + KIER * s) * sciana * KAT(0, if nr % 4 > 1 then pi else 0, 0)
		pokaz(k, if w > ZERO_W then V3(1, w, 1) else 0, cf)
		pokaz(k.L, if w > ZERO_W then V3(1, min(1, w * 1.5), 1) else 0, cf + Y * 0.03)
		if w > 0 then zar(k.L, (1 - 0.62 * gladko(6, 20, d)) * (1 - 0.6 * gladko(KON, 7, t))) end
	end
	-- krater: najpierw tam, gdzie młot wyskakuje, potem pod jego trzonkiem przy obronie
	local w, kr = 0, KRATER
	if t < 4.75 then
		w = (0.8 * gladko(P.PEKA, P.MLOT, t) + 0.35 * wyskok(t - P.MLOT, 2.2)) * (1 - gladko(4.50, 4.72, t))
	else
		kr = BAZA + S * (osia(0.8) + 0.8)
		w = 0.85 * wyskok(t - KON, 1) + podbicie(t, P.BICIA, 0.4)
		w *= if GOL then 1 - gladko(11.0, 11.2, t) else (1 - 0.5 * gladko(11.2, 11.5, t)) * (1 - gladko(12.9, 13.4, t))
	end
	local kc = CF(kr) * CFrame.lookAlong(ZERO, S0)
	pokaz(self.krater, if w > ZERO_W then V3(1, w, 1) else 0, kc)
	pokaz(self.krater.L, if w > ZERO_W then V3(1, min(1, w), 1) else 0, kc)
	zar(self.krater.L, klucze(ZAR, t, 2) * (if GOL then 1 else 1 - gladko(11.1, 12.2, t)) * (1 - 0.6 * cien))
	mrok(self.krater, cien)
end
function M:_gora(t) -- (gol) słupy bazaltu za bramką, najwyższe pod młotem
	for i, k in self.slupy do
		local w = 0
		if t > P.GORA and t < 14.6 then
			local od = P.GORA + 0.034 * abs(k.x - XG)
			local x = udzial(od, od + 0.34, t)
			w = 1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2
			if x <= 0 then w = 0 end
			w *= 1 - gladko(13.98 + 0.01 * i, 14.3 + 0.01 * i, t)
		end
		local cf = BRAMA * CF(k.x, k.h * w - 0.3 + podbicie(t, { P.WBIJA + 0.012 * abs(k.x - XG) }, 0.9), k.z) * KAT(0, k.obr, 0)
		pokaz(k, if w > 0.02 then 1.5 else 0, cf)
		pokaz(k.L, if w > 0.02 then 1.5 else 0, cf)
		zar(k.L, 1 - 0.7 * gladko(12.7 + 0.5 * los(i, 3), 13.7 + 0.3 * los(i, 4), t))
	end
end

---------------------------------------------------------------- piłka i bramka: żar
local KULA = { RGB(255, 255, 255), RGB(255, 150, 112), RGB(255, 176, 78), RGB(255, 250, 226) } -- zimna, czerwona, pomarańczowa, prawie biała
local ZARY = { { 0, 1 }, { P.KUJE[1] - 0.01, 1 }, { P.KUJE[1] + 0.05, 2 }, { P.KUJE[2] - 0.01, 2 }, { P.KUJE[2] + 0.05, 3 }, { P.KUJE[3] - 0.01, 3 }, { P.KUJE[3] + 0.05, 4 }, { 11.0, 4 } }
for _, w in if GOL then { { 13.0, 4 }, { 13.8, 2 }, { 14.05, 1 } } else { { 11.8, 3.2 }, { 12.8, 2 }, { 13.6, 1 } } do table.insert(ZARY, w) end
function M:_pilka(t)
	local k = self.sc.pilka -- wspólna dla obu wyników, dlatego stan siedzi przy niej
	local x = math.round(klucze(ZARY, t, 2) * 10) / 10
	if k.zlota ~= x then
		k.zlota = x
		local i = min(3, x // 1)
		Mix.barwa(k.m, if x <= 1 then BIEL else KULA[i]:Lerp(KULA[i + 1], x - i))
	end
end
local ZELAZO = RGB(96, 78, 88)
function M:_bramka(t) -- (gol) bramka rozgrzewa się do żółtości i stygnie na świeżo wykute, ciemne żelazo
	local br = self.sc.bramka
	if not GOL or t < TE - 0.02 or t > 14.4 then return br:swiec(0, BIEL) end
	local x = gladko(TE - 0.02, TE + 0.06, t) * (1 - gladko(14.0, 14.35, t))
	local a, b, c = RGB(255, 206, 84), RGB(255, 104, 30), ZELAZO
	local kol = if t < 12.9 then a:Lerp(b, gladko(12.1, 12.9, t)) else b:Lerp(c, gladko(12.9, 13.7, t))
	local kr = math.floor(t * 20) % 2 -- `swiec` odświeża barwę tylko wtedy, gdy zmienia się siła
	br:swiec(max(0, x - 0.02 * kr), kol)
end

-- wytrysk lawy za młotem: wachlarz łuków na obie strony, więc łapka na obuchu zostaje widoczna. R: jak daleko dolecą
local function wytrysk(roj, n, p, e, R, zyc, bok, ziarno)
	local h = 1 - exp(-4.4 * e)
	for i = 1, n do
		local b, c = los(i, ziarno + 1), los(i, ziarno + 2)
		local x = e / (zyc * (0.7 + 0.5 * c))
		if x < 1 then
			local a = rad(((i - 0.5) / n * 2 - 1) * 82 + 14 * (los(i, ziarno) - 0.5))
			local d = R * (0.45 + 0.55 * b) * h
			local q = p + BX * (1.15 * sin(a) * d) + BZ * (1.5 * (c - 0.5)) + Y * (cos(a) * d - 8 * e * e)
			roj:grupa(q)
			roj:kostka(q, bok * (0.55 + 0.75 * c) * min(1, 0.4 + x * 10) * (1 - gladko(0.6, 1, x)), if x < 0.16 then 1 elseif x < 0.40 then 2 elseif x < 0.72 then 3 else 4)
		end
	end
end
---------------------------------------------------------------- kostki: iskry, warkocz, lawa, dym
function M:_kostki(t, pb, kam)
	local roj = self.roj
	-- KLING, KLING, KLANG
	for i, s in P.KUJE do
		local e = t - s
		local c = START + Y * (KW + 1.75)
		if e > 0 and e < 0.95 then
			Mix.wybuch(roj, 10 + 9 * i, c, e, { zas = 1.8 + 1.5 * i, zyc = 0.42 + 0.13 * i, bok = 0.20 + 0.05 * i, spad = 13, kier = Y * (1.0 + 1.3 * i), ton = { 1, 2, 3 }, ziarno = 3 * i, dol = 0.1 })
			local q = e / (0.26 + 0.05 * i)
			if q < 1 then Mix.pierscien(roj, 14 + 6 * i, CF(START + Y * (KW + 0.1)), 0.9 + (1.4 + 1.5 * i) * wyjscie(q, 2), (0.24 + 0.08 * i) * (1 - gladko(0.35, 1, q)), function(_, j) return if j % 3 == 0 then 1 else 2 end, { kat = 3 }) end
		end
	end
	local e = t - P.WYSKOK
	if e > 0 and e < 0.6 then Mix.klab(roj, 9, START + Y * 0.5, 1.2, e / 0.6, 7, { 6, 7, 7 }) end -- kowadło chowa się w kłębie dymu
	if t > P.KUJE[1] and t < U1 then -- z piłki strzelają iskry: im gorętsza, tym więcej
		local g = 0.4 + 0.6 * gladko(P.KUJE[1], P.KUJE[3], t)
		for i = 1, 7 do
			local x = (t * 1.7 + los(i, 11)) % 1
			local a = TAU * los(i, 12) + t
			roj:grupa(pb)
			roj:kostka(pb + V3(cos(a) * (0.7 + 0.5 * x), 0.5 + 1.7 * x, sin(a) * (0.7 + 0.5 * x)), 0.24 * g * gladko(0, 0.1, x) * (1 - x), if x < 0.4 then 2 else 3)
		end
	end
	-- kopnięcie i warkocz
	e = t - U1
	if e > 0 and e < 0.6 then
		Mix.pierscien(roj, 22, stoi(START + Y * HK + KIER * (1.5 * e), KIER), 0.9 + 3.8 * wyjscie(e / 0.6, 2), 0.42 * (1 - gladko(0.3, 1, e / 0.6)), function(_, j) return if j % 3 == 0 then 1 else 3 end, { kat = 3 })
		Mix.wybuch(roj, 14, START + Y * HK, e, { zas = 3.4, zyc = 0.5, bok = 0.34, spad = 9, kier = KIER * -2, ton = { 1, 2, 3 }, ziarno = 5 })
	end
	if t > U1 and t < KON + 0.2 then
		local g = 1 - gladko(KON, KON + 0.2, t)
		-- warkocz leci nisko pod piłką i jest cienki: kamera goni ją od tyłu, a piłka ma zostać na wierzchu
		Mix.wstega(roj, 22, function(x) return tor(max(U1, min(t, KON) - 0.03 - 0.30 * x)) - Y * (0.25 + 1.0 * min(1, 3 * x)) end, function(x) return (0.66 * (1 - x) ^ 0.7 + 0.1) * g end, function(x, j) return if x < 0.14 then 1 elseif x < 0.36 then 2 elseif x < 0.7 then 3 else 4 end)
	end
	-- obwódka: za rozżarzoną piłką stoi pomarańczowy, a za nim prawie czarny krążek z pikseli, więc jasna piłka nie ginie na tle lawy
	if t > P.KUJE[1] and t < (if GOL then 13.7 else PCHA + 0.05) then
		local w = gladko(P.KUJE[1], P.KUJE[1] + 0.08, t) * (1 - (if GOL then gladko(13.4, 13.7, t) else gladko(PCHA - 0.02, PCHA + 0.05, t)))
		local d = pb - kam
		local od = d.Magnitude
		d = d.Unit
		for k = 1, 2 do
			local c = pb + d * (0.75 + 0.35 * k)
			local q = (if k == 1 then 1.10 else 1.32) * RP * (od + 0.75 + 0.35 * k) / od * w
			roj:grupa(c, CFrame.lookAlong(ZERO, d))
			roj:kostka(c, V3(2 * q, 0.84 * q, 0.05), if k == 1 then 3 else 8)
			roj:kostka(c + d * 0.01, V3(0.84 * q, 2 * q, 0.05), if k == 1 then 3 else 8)
			roj:kostka(c + d * 0.02, V3(1.56 * q, 1.56 * q, 0.05), if k == 1 then 3 else 8)
		end
	end
	-- krater i młot wyskakujący z lawy
	e = t - P.PEKA
	if e > 0 and e < 0.6 then Mix.wybuch(roj, 14, KRATER, e, { zas = 4, zyc = 0.5, bok = 0.6, spad = 12, kier = Y * 3, ton = { 5, 3, 5, 2 }, ziarno = 13 }) end
	e = t - P.MLOT
	if e > 0 and e < 1.4 then
		Mix.wybuch(roj, 40, KRATER + Y * 0.6, e, { zas = 5.5, zyc = 1.0, bok = 0.85, spad = 24, kier = Y * 9, ton = { 1, 2, 3, 4, 3, 5 }, ziarno = 17 })
		local q = e / 0.5
		if q < 1 then Mix.pierscien(roj, 26, CF(KRATER + Y * 0.6), 2.4 + 5.5 * wyjscie(q, 2), 0.85 * (1 - gladko(0.4, 1, q)), function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 3 else 5 end, { kat = 3 }) end
	end
	if self.ob and t < 11.0 and t > P.MLOT + 0.15 then -- z obucha kapie lawa
		local w = 1 - gladko(4.8, 5.6, t)
		for i = 1, if w > 0.02 then 10 else 0 do
			local x = (t * 1.5 + los(i, 21)) % 1
			local od = self.ob * V3((los(i, 22) - 0.5) * 7, -2.6, (los(i, 23) - 0.5) * 5)
			local p = od - Y * (9 * x * x)
			if p.Y > 0.2 then
				roj:grupa(p)
				roj:kostka(p, V3(0.34, 0.6, 0.34) * (w * gladko(0, 0.12, x)), if x < 0.35 then 2 else 3)
			end
		end
	end
	-- uderzenia olbrzyma
	local function lup(s, moc, n, ziarno)
		local q = t - s
		if q <= 0 or q > 1 then return end
		Mix.wybuch(roj, n, PK - S * 0.6, q, { zas = 4.6 * moc, zyc = 0.62, bok = 0.44 * moc, spad = 12, kier = -S * 2 + Y * (2.4 * moc), ton = { 1, 2, 3, 2, 4 }, ziarno = ziarno })
		local x = q / 0.42
		if x < 1 then Mix.pierscien(roj, 26, stoi(PK - S * (0.4 + 0.8 * x), (S - Y * 0.5).Unit), 2.2 + 5.2 * moc * wyjscie(x, 2), 0.66 * moc * (1 - gladko(0.35, 1, x)), function(_, j) return if j % 4 == 0 then 1 elseif j % 2 == 0 then 2 else 3 end, { kat = 3, faza = ziarno }) end
	end
	lup(KON, 1.0, 30, 30)
	lup(B1, 0.72, 16, 32)
	lup(B2, 0.95, 24, 33)
	lup(B4, 1.30, 36, 35)
	lup(P.PRZEBIJA, 1.7, 46, 40)
	e = t - P.SLABY -- głuchy cios: zamiast iskier sam popiół
	if e > 0 and e < 0.7 then Mix.klab(roj, 14, PK - S * 1.6, 1.7, e / 0.7, 34, { 7, 7, 5 }) end
	if self.ob and t > P.STYGNIE and t < 9.1 then -- stygnący obuch dymi
		local g = gladko(P.STYGNIE, 7.7, t) * (1 - gladko(P.ZAR, 9.1, t))
		for i = 1, 12 do
			local x = (t * 0.55 + i / 12) % 1
			local p = self.ob * V3((los(i, 25) - 0.5) * 7 * self.wlk, 2.6 * self.wlk, (los(i, 26) - 0.5) * 4) + Y * (4.6 * x)
			roj:grupa(p)
			roj:kostka(p, 1.15 * g * gladko(0, 0.2, x) * (1 - x) ^ 0.7, if i % 3 == 0 then 6 else 7)
		end
	end
	e = t - P.ZAR
	if self.cf and e > 0 and e < 1 then -- lawa bucha z krateru i wspina się po trzonku
		local od = BAZA + S * (osia(0.8) + 0.8)
		Mix.wybuch(roj, 22, od + Y * 0.6, e, { zas = 4, zyc = 0.8, bok = 0.7, spad = 20, kier = Y * 8, ton = { 1, 2, 3, 4 }, ziarno = 36 })
		for i = 1, 16 do
			local x = (e * 2.2 + i / 16)
			if x > 0.55 and x < 1.35 then
				local q = (x - 0.55) / 0.8
				local a = 2.4 * i
				local p = self.cf * V3(0.9 * cos(a), mix(-11, 0, q) * self.wlk, 0.9 * sin(a))
				roj:grupa(p)
				if p.Y > 0.2 then roj:kostka(p, 0.75 * sin(pi * q), if i % 2 == 0 then 1 else 2) end
			end
		end
	end
	if t > P.NAPINA and t < P.PRZEBIJA then -- cień młota na murawie: im wyżej młot, tym większy
		local g = gladko(P.NAPINA + 0.12, P.CIEN + 0.06, t)
		local c = BAZA + Y * 0.10
		local o = CFrame.fromMatrix(ZERO, S, Y)
		roj:grupa(c, o)
		roj:kostka(c - S * (1 * g), V3(21 * g, 0.08, 14 * g), 8)
		roj:kostka(c - S * (1 * g) + Y * 0.02, V3(24 * g, 0.08, 10 * g), 8)
	end
	if GOL then self:_poGolu(t, kam) else self:_poObronie(t, pb, kam) end
end
function M:_poGolu(t, kam)
	local roj = self.roj
	local e = t - TE
	if e > 0 and e < 1 then
		Mix.wybuch(roj, 30, BRAMA * (HIT + V3(0, 0, 1)), e, { zas = 7, zyc = 0.75, bok = 0.62, spad = 12, kier = BZ * 5 + Y * 3, ton = { 1, 2, 3, 4 }, ziarno = 51 })
		if e < 0.6 then Mix.pierscien(roj, 30, stoi(BRAMA * (HIT + V3(0, 0.6, 1.4)), BZ), 2.4 + 6.5 * wyjscie(e / 0.6, 2), 0.8 * (1 - gladko(0.35, 1, e / 0.6)), function(_, j) return if j % 3 == 0 then 1 else 3 end, { kat = 3 }) end
	end
	e = t - P.WBIJA -- góra wybucha
	local sz = BRAMA * V3(XG, HG + 0.6, ZG)
	if e > 0 and e < 2.2 then
		wytrysk(roj, 50, sz + Y * 4 - BZ * 2, e, 20, 1.6, 1.8, 61)
		if e < 0.7 then Mix.pierscien(roj, 34, stoi(sz + Y * 3 + BZ * 3, BZ), 5 + 10 * wyjscie(e / 0.7, 2), 1.4 * (1 - gladko(0.4, 1, e / 0.7)), function(_, j) return if j % 3 == 0 then 1 elseif j % 3 == 1 then 2 else 3 end, { kat = 3 }) end
	end
	if t > P.WBIJA + 0.5 and t < 14 then -- potem lawa bulgocze wokół trzonka i spływa po słupach
		local g = gladko(P.WBIJA + 0.5, P.WBIJA + 0.9, t) * (1 - gladko(13.2, 13.9, t))
		for i = 1, 18 do
			local x = (t * 0.8 + los(i, 71)) % 1
			local z = if i % 2 == 0 then 1 else -1
			local p = sz + BX * (z * (1.2 + 8.5 * x * (0.5 + 0.5 * los(i, 72)))) + Y * (9 * x - 15 * x * x) + BZ * (1.5 + 2.5 * los(i, 73) * x)
			roj:grupa(p)
			roj:kostka(p, 0.95 * g * gladko(0, 0.10, x) * (1 - 0.7 * x), if x < 0.25 then 1 elseif x < 0.5 then 2 elseif x < 0.75 then 3 else 4)
		end
	end
	-- dymek z małego młotka; kotek go zdmuchuje
	local gl = self.sc.kot.glowica
	if gl and t > P.KOT_LADUJE and t < 14.2 then
		local g = gladko(P.KOT_LADUJE, P.KOT_LADUJE + 0.2, t) * (1 - gladko(P.DMUCHA + 0.06, P.DMUCHA + 0.22, t))
		for i = 1, 7 do
			local x = (t * 0.9 + i / 7) % 1
			local p = gl + Y * (0.8 + 1.9 * x) + BX * (0.30 * sin(5 * x + i))
			roj:grupa(p)
			roj:kostka(p, 0.42 * g * gladko(0, 0.2, x) * (1 - x) ^ 0.7, if i % 2 == 0 then 6 else 7)
		end
		e = t - P.DMUCHA
		if e > 0 and e < 0.75 then Mix.klab(roj, 11, gl + Y * (0.7 + 0.9 * e) - BX * (3.4 * wyjscie(e / 0.75, 2)), 0.85, e / 0.75, 77, { 6, 6, 7 }) end
	end
end
function M:_poObronie(t, pb, kam)
	local roj = self.roj
	if self.ob then -- dźwięk jak od dzwonu: kwadratowe fale wokół obucha
		for i = 0, 2 do
			local x = (t - P.DZWONI + 0.04 - 0.16 * i) / 0.46
			if x > 0 and x < 1 then
				local ku = (kam - self.ob.Position).Unit
				Mix.pierscien(roj, 20, stoi(self.ob.Position + ku * 2, ku), 4.0 + 5.0 * wyjscie(x, 2), (0.62 - 0.08 * i) * (1 - gladko(0.4, 1, x)), if i % 2 == 0 then 1 else 6, { kat = 3 })
			end
		end
		local e = t - P.OBUCH_LEZY
		if e > 0 and e < 0.9 then
			local p = self.ob.Position * POZIOM
			for i = 1, 14 do
				local a = TAU * i / 14
				local r = 3.6 + 3.2 * wyjscie(min(1, e / 0.7), 2) * (0.7 + 0.5 * los(i, 81))
				local g = (0.7 + 0.5 * los(i, 82)) * gladko(0, 0.05, e) * (1 - gladko(0.3, 0.85, e))
				roj:grupa(p)
				roj:kostka(p + V3(cos(a) * r, 0.5 * g + 0.9 * e * los(i, 83), sin(a) * r), g, if i % 3 == 0 then 5 elseif i % 3 == 1 then 6 else 7)
			end
		end
		if t > 11.3 and t < 12.9 then -- para z gasnącego obucha
			local g = gladko(11.3, 11.6, t) * (1 - gladko(12.4, 12.9, t))
			for i = 1, 8 do
				local x = (t * 0.8 + i / 8) % 1
				local p = self.ob * V3((los(i, 84) - 0.5) * 7, 3, (los(i, 85) - 0.5) * 4) + Y * (3.2 * x)
				roj:grupa(p)
				roj:kostka(p, 0.8 * g * gladko(0, 0.2, x) * (1 - x) ^ 0.7, if i % 2 == 0 then 6 else 7)
			end
		end
	end
	if t > PCHA + 0.1 and t < 13.6 then -- gorąca piłka syczy w łapach bramkarza
		local g = gladko(PCHA + 0.1, PCHA + 0.4, t) * (1 - gladko(12.6, 13.5, t))
		for i = 1, 6 do
			local x = (t * 1.1 + i / 6) % 1
			local p = pb + Y * (0.7 + 2.0 * x) + BX * (0.45 * sin(4 * x + 2 * i))
			roj:grupa(p)
			roj:kostka(p, 0.46 * g * gladko(0, 0.15, x) * (1 - x) ^ 0.7, if i % 2 == 0 then 6 else 7)
		end
	end
	if Kot.SCENA then
		if t > P.DZWONI + 0.1 and t < 12.3 then -- drganie idzie po murawie od trzonka do kotka …
			local a, b = BAZA + S * (osia(0.8) + 2), Kot.SCENA[1]
			for i = 1, 9 do
				local e = t - (P.DZWONI + 0.16 + 0.05 * i)
				if e > 0 and e < 0.3 then
					local p = a:Lerp(b, i / 9) + Y * (0.4 + 5.2 * e - 17 * e * e)
					roj:grupa(p)
					roj:kostka(p, 0.75 * (1 - 0.5 * e / 0.3), if i % 2 == 0 then 5 else 7)
				end
			end
			for i = 0, 3 do -- … i trzęsie nim aż po uszy: takie same kwadratowe fale jak wokół młota
				local x = (t - P.SPADL - 0.16 * i) / 0.30
				if x > 0 and x < 1 then Mix.pierscien(roj, 20, stoi(b + Y * 3.3 - Kot.SCENA[2] * 1.3, Kot.SCENA[2]), 2.1 + 1.7 * x, 0.46 * (1 - gladko(0.35, 1, x)), if i % 2 == 0 then 1 else 6, { kat = 3 }) end
			end
		end
		local e = t - P.NA_LAPE -- bęc w łapę: trzy krzyżyki
		if e > 0 and e < 0.4 then Mix.wybuch(roj, 8, Kot.SCENA[1] + Kot.SCENA[2] * 0.8 + Y * 0.8, e, { zas = 1.6, zyc = 0.36, bok = 0.24, spad = 3, kier = Y * 0.8, ton = { 1, 2 }, ziarno = 91 }) end
	end
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	local function kopia(dane, nazwa)
		local m = Mix.czesc(dane, nazwa):Clone()
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	local function para(dane, nazwa) -- skała i jej lawa
		local k = kopia(dane, nazwa)
		k.L = kopia(dane, nazwa .. "L")
		return k
	end
	s.ml = {}
	for _, n in { "Trzon", "Obuch", "Zyly", "Znak", "Bijak" } do s.ml[n] = kopia(DaneO, n) end
	s.kow, s.kowL = kopia(DaneK, "Kowadlo"), kopia(DaneK, "KowZyly")
	s.kregi, s.pasy, s.slupy = {}, {}, {}
	for i = 1, 3 do s.kregi[i] = para(DaneZ, "Krag" .. i) end
	for i = 1, OKNO do s.pasy[i] = para(DaneZ, if i % 2 == 0 then "Bruzda1" else "Bruzda2") end
	s.krater = para(DaneZ, "Krater")
	if GOL then
		for rz = 0, 1 do
			for i = -4, 4 - rz do
				local x = XG + (3.1 - 0.4 * rz) * (i + 0.5 * rz)
				local k = para(DaneG, "Slup" .. ((i + rz) % 3 + 1))
				k.x, k.z, k.obr = x, ZG - 1.2 + 2.4 * rz + 0.5 * los(i, 7 + rz), pi / 2 * ((i * 7 + rz) % 4)
				k.h = max(1.5, HG + 1.0 - 0.10 * abs(x - XG) - 0.030 * (x - XG) ^ 2 + 2.6 * (los(i, 5 + rz) - 0.5) * min(1, abs(x - XG) / 2) - 3.0 * rz)
				table.insert(s.slupy, k)
			end
		end
	end
	s.roj = Mix.roj(dom, 150, TONY, { obr = CFrame.identity })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 158, 70), 14, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.lampa.Brightness = 0
end
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	self:_pilka(t)
	L.naBoisku(function()
		self:_mlot(t)
		self:_ziemia(t)
		if GOL then self:_gora(t) end
		self:_kostki(t, pb, kam)
	end)
	self.roj:skoncz()
	local d2 = t - TE
	self.sc.bramka:ustaw(HIT, if GOL then klucze(UGI, t, 2) else 0, if GOL and d2 > 0 then 0.34 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	self:_bramka(t)
	-- lampa: przy kowadle, potem przy młocie, po golu przed bramką
	local kuj = 0
	for i, s in P.KUJE do kuj = max(kuj, (0.6 + 0.4 * i) * gladko(s - 0.02, s + 0.02, t) * exp(-3.5 * max(0, t - s))) end
	local ml = gladko(P.PEKA, P.MLOT_STOI, t) * (1 - gladko(if GOL then 13.4 else 11.1, if GOL then 14 else 11.8, t))
	self.lampa.Range, self.lampa.Brightness = 14 + 10 * ml, 1.5 * max(kuj, 0.5 * gladko(P.KUJE[1], P.KUJE[1] + 0.1, t) * (1 - gladko(3.3, 3.6, t))) + 1.8 * ml
	if GOL and t > TE then self.lampaZ.WorldPosition = BRAMA * V3(XG * 0.5, 5.5, 4)
	elseif ml > 0 and self.ob then self.lampaZ.WorldPosition = self.ob.Position + (kam - self.ob.Position).Unit * 5
	else self.lampaZ.WorldPosition = pb + Y * 2.2 end
end
local SILA = { { P.KUJE[1], 0.16 }, { P.KUJE[2], 0.24 }, { P.KUJE[3], 0.42 }, { U1, 0.30 }, { P.MLOT + 0.1, 0.40 }, { KON, 0.5 }, { P.PRZEBIJA, 0.5 }, { TE, if GOL then 0.5 else 0 }, { P.WBIJA, if GOL then 0.8 else 0 } }
for i, s in P.BICIA do if i ~= 3 then table.insert(SILA, { s, 0.16 + 0.04 * i }) end end -- trzeci cios jest głuchy, bez błysku: nigdy więcej niż trzy błyski na sekundę gry
function M:sila(t)
	local w = 0
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.04, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
return M
