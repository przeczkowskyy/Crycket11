--!native
--!optimize 2
-- STRZAŁ „INFINITE DREAM” (SECRET): kotek w piżamie zasypia na środku boiska i śni. Murawa zwija się przed nim jak kartka w ogromną rurę: płot i drzewa wychodzą
-- na zewnątrz, a bramka wisi na suficie. Kopie przez sen, a piłka spada w głąb przez krainy gry i schody, które kręcą się bez końca.
-- Na dnie snu śpi zwinięty wokół księżyca KOLOSALNY KOT. Kłęby chmur rozstępują się nad prawdziwą bramką i kot otwiera jedno złote oko.
-- Gol: kot mruga i zasypia, a cały świat staje się papierowym obrazkiem i składa się jak wachlarz do bramki. Kotek budzi się, ziewając.
-- Obrona: kot zasypia i zachodzi jak księżyc, sen odpływa, a kotek przeciera oczy.
-- Rzeźby: modele/skille/sen.py, niebo: KopulaSnu.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
-- DWA UKRYTE CIĘCIA: (1) CIECIE1, wnętrze rury: kamera, piłka i deski razem przeskakują znad murawy do scenografii snu wysoko nad boiskiem;
-- (2) CIECIE2, chmury: stąd wraca się przed bramkę. Kot, niebo i chmury stoją w kadrze (kierunek od kamery), więc żadnego z cięć nie widać.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Kopula = require(script.Parent.KopulaSnu)
local DaneR = require(script.Parent.DaneRurySnu)
local DaneW, DaneW2 = require(script.Parent.DaneWyspSnu), require(script.Parent.DaneKrainSnu) -- po dwa moduły: skrypt w Roblox mieści 199 999 znaków
local DaneK, DaneK2 = require(script.Parent.DaneKotaSnu), require(script.Parent.DaneGlowySnu)
local DaneP = require(script.Parent.DaneWachlarzaSnu)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, tan, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.tan, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local function czesc(a, b, n) -- kopia kości z tego z dwóch modułów, w którym jest
	for _, k in a.kosci do if k[1] == n then return Mix.czesc(a, n):Clone() end end
	return Mix.czesc(b, n):Clone()
end
local KOSCI_KOTA = {}
for _, d in { DaneK, DaneK2 } do for _, k in d.kosci do table.insert(KOSCI_KOTA, k[1]) end end
-- 1 kremowa biel, 2 złoto, 3 bursztyn, 4 jasna lawenda, 5 lila, 6 indygo, 7 róż, 8 błękit
local TONY = { RGB(255, 248, 222), RGB(255, 214, 92), RGB(248, 168, 48), RGB(226, 208, 255), RGB(178, 142, 250), RGB(92, 84, 224), RGB(255, 160, 214), RGB(130, 196, 255) }
local M = {}
M.__index = M
M.DYSTANS = 34
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local NIEBO0, NIEBO1 = 0.35, 1.40 -- niebo snu zsuwa się jak powieka
local DESKI, ZWIN0, ZWIN1 = 1.10, 1.90, 2.86 -- murawa wyrasta, a potem zwija się w rurę
local CIECIE1, CIECIE2 = 3.46, 4.58
local OKO0, OKO1 = KON - 0.24, KON + 0.26 -- kolosalny kot otwiera oko
local MRUG = TE + 0.56 -- (gol) mruga i już nie otwiera
local WACH0, WACH1, ZLOZ0, ZLOZ1 = TE + 0.72, TE + 1.22, TE + 1.42, TE + 2.16 -- wachlarz: rozkłada się, świat jest papierem, składa się do bramki
local ZACH0, ZACH1 = PCHA + 1.10, 13.35 -- (obrona) kot zachodzi, sen odpływa
local KONIEC = if GOL then ZLOZ1 + 0.75 else 13.6
if GOL then Kot.BUDZI = ZLOZ1 - 0.10 end
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local WISI, WYS = 10.4, 2.7 -- jak wysoko piłka unosi się we śnie i gdzie spotyka łapę

---------------------------------------------------------------- przełożenie boiska na scenę
-- Droga piłki jest policzona NA BOISKU. init.luau chce piłkę w układzie sceny, dlatego doSceny() odwraca przełożenie (Klocki.luau).
local mA, mD = CFrame.identity, (PK - B0):Dot(F)
local PRZ = { A = mA, B = B0, F = F, D = mD }
local function doSceny(q) return L.doSceny(q, PRZ) end
local function skoki(y, vy, g, r, cz, odb)
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end

---------------------------------------------------------------- rura: deski na zawiasach. Zwój 0 = płasko, 1 = zamknięta rura
local N, R0, R1, DL = 20, 8.6, 2.5, 24 -- jak w modele/skille/sen.py
local OSIA = rad(8) -- oś rury patrzy trochę w niebo
local DLP, STOZEK, ZAWIAS -- prawdziwa długość deski, o ile schodzi się ku osi i kąt między deskami w zamkniętej rurze
local function dlugosc(d) -- przy strzale z bliska rura jest krótsza, żeby nie wchodziła w bramkę
	DLP = d
	STOZEK = math.asin((R0 - R1) / d)
	ZAWIAS = math.acos(cos(STOZEK) ^ 2 * cos(TAU / N) + sin(STOZEK) ^ 2)
end
dlugosc(DL)
local A0 = R0 * tan(pi / N)
local function deski(podst, cp, cl, wznos) -- układy 20 desek: podst = środek bliższego brzegu dolnej deski; cp, cl = zwój prawej i lewej strony
	local fi = math.atan((A0 - R1 * tan(pi / N)) / DLP)
	local w = {}
	local d0 = podst * KAT(wznos, 0, 0)
	w[0] = d0
	for s = 1, -1, -2 do
		local c, d = if s > 0 then cp else cl, d0
		local zawias = CF(s * A0, 0, 0) * KAT(0, s * fi, 0) * KAT(0, 0, s * ZAWIAS * c) * KAT(0, s * fi, 0) * CF(s * A0, 0, 0)
		for i = 1, if s > 0 then 10 else 9 do
			d *= zawias
			w[i * s] = d
		end
	end
	return w
end

---------------------------------------------------------------- miejsce strzału
local S, KIER, PRAWO = B0 * POZIOM, F, F:Cross(Y) -- (na boisku) piłka przed kopnięciem, kierunek strzału, prawa strona
local KRURY = F -- w którą stronę patrzy rura: prosto po strzale, a przy samym płocie trochę ku kamerze
local WGLAB, BOK = -BZ, BX -- tak patrzy kamera pod bramką i jej prawa strona
local PODST, MA, MB, KAMC = CFrame.identity, CFrame.identity, CFrame.identity, CFrame.identity
-- MA, MB: oś rury przed kotkiem i ta sama oś we śnie (zero w środku wejścia, −Z w głąb). Droga w rurze i we śnie jest w ich układzie, dlatego cięcie jest niewidoczne.
local POL = 0.70 -- połowa szerokości kadru na jednostkę głębi
local YAW = 0.17 -- we śnie środek świata stoi trochę w lewo: z prawej wjeżdża plansza bramkarza
local ODLC = 31
local toryP, toryK = {}, {} -- (w układzie rury) piłka i kamera: czas, x, y, z
local function wRurze(t) return if t < CIECIE1 then MA else MB end
local KAMA0 = CFrame.identity -- kamera sprzed kopnięcia w układzie rury
local function naPolu(p) -- kamera nigdy nie stoi za bocznym płotem: zamiast tego cofa się wzdłuż niego
	local q = BRAMA:PointToObjectSpace(p)
	local za = max(0, abs(q.X) - 29.5)
	return p - BX * (za * math.sign(q.X)) + BZ * (0.55 * za)
end
local function kameraA(t) -- za kotkiem, nisko; rura w prawej połowie kadru, bo z lewej jest plansza strzelca
	local x = POL / 0.70
	local yaw = math.atan(mix(0.34, 0.30, gladko(1.6, 2.6, t)) * POL)
	local p = S - KIER * mix(17.5, 20.5, gladko(1.0, 2.5, t)) - PRAWO * (mix(1, 5, gladko(1.9, 2.7, t)) * x) + Y * mix(3.6, 5.0, gladko(1.0, 2.5, t))
	p = naPolu(p)
	return CFrame.lookAlong(p, ((S + KRURY * 5 - p) * POZIOM).Unit) * KAT(0, yaw, 0) * KAT(rad(mix(4, 6.5, gladko(1.2, 2.6, t))), 0, 0)
end
local function wTorze(tab, t) return V3(klucze(tab, t, 2), klucze(tab, t, 3), klucze(tab, t, 4)) end
local function kameraB(t) -- (układ rury) lot za piłką przez rurę i sen
	local x = gladko(U1 - 0.22, CIECIE1 - 0.06, t)
	local kon = gladko(CIECIE2 - 0.5, CIECIE2, t)
	local obr = KAT(0, 0, rad(9) * sin(3.1 * (t - U1)) * gladko(U1 + 0.1, 3.8, t) * (1 - kon)) * KAT(0, -YAW, 0) * KAT(rad(2), 0, 0)
	return KAMA0.Rotation:Lerp(obr, x) + wTorze(toryK, t)
end
local function ustawMiejsce(psi, s, kier)
	S, KIER, PRAWO = s, kier, kier:Cross(Y)
	WGLAB = -(BZ * cos(psi) + BX * sin(psi))
	BOK = WGLAB:Cross(Y)
	local dal = ((PK - S) * POZIOM).Magnitude
	dlugosc(DL * math.clamp((dal - 6) / 26, 0.62, 1))
	local p = S - KIER * 20.5
	KRURY = KIER:Lerp(((S - naPolu(p)) * POZIOM).Unit, if naPolu(p) == p then 0 else 0.7).Unit
	PODST = CFrame.lookAlong(S + KRURY * 4 + Y * 0.32, KRURY)
	MA = PODST * KAT(OSIA, 0, 0) * CF(0, R0, 0)
	MB = CFrame.lookAlong(PK * POZIOM + F * 60 + Y * 420, WGLAB)
	KAMA0 = MA:Inverse() * kameraA(U1)
	YAW = math.atan(0.24 * POL)
	local a, k = MA:PointToObjectSpace(S + Y * WYS), KAMA0.Position
	toryP = { { U1, a.X, a.Y, a.Z }, { 3.17, 0.5, -1.6, -1.0 }, { 3.24, 0.5, 0.9, -5 }, { CIECIE1, 0, 0.3, -14 }, { 3.72, -1.2, 1.1, -29 }, { 4.02, 0.9, -1.0, -47 }, { 4.30, 0.4, 0.8, -63 }, { CIECIE2, -0.4, -0.6, -77 } }
	toryK = { { U1 - 0.06, k.X, k.Y, k.Z }, { 3.20, k.X, 1.2, k.Z - 8 }, { 3.32, k.X * 0.5 + 0.5, 2.2, 8 }, { CIECIE1, 1.0, 0.7, -0.6 }, { 3.72, 0.8, 0.9, -13.5 }, { 4.02, 0.9, 0.6, -31 }, { 4.30, 0.8, 0.9, -46.5 }, { CIECIE2, 0.6, 0.9, -61 } }
	-- kamera, która czeka przed bramką za chmurami: patrzy dokładnie tak, jak kamera snu w chwili cięcia
	KAMC = CFrame.lookAlong(PK * POZIOM - WGLAB * ODLC + BOK * (ODLC * 0.04 * POL / 0.7) + Y * 6.6, WGLAB) * KAT(0, -YAW, 0) * KAT(rad(2), 0, 0)
end
local function przedBramka(t) -- (na boisku) piłka od chmur do obrony
	local p0 = KAMC * (kameraB(CIECIE2):Inverse() * wTorze(toryP, CIECIE2))
	local x = udzial(CIECIE2, KON, t)
	return p0:Lerp(PK, x * (0.75 + 0.25 * x)) + Y * (5.6 * sin(pi * x ^ 0.72)) -- łukiem nad chmurami
end
local function tor(t) return if t < CIECIE2 then wRurze(t) * wTorze(toryP, t) else przedBramka(t) end
ustawMiejsce(0.5, B0 * POZIOM, F)
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	mA = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	PRZ.A = mA
	ustawMiejsce(math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6), (mA * B0) * POZIOM, kier)
end

---------------------------------------------------------------- piłka
local UGI = { { TE, 0 }, { TE + 0.10, 1.75 }, { TE + 0.28, 2.15 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 14.1, WRACA
local function zryw(t) -- 0–1: piłka właśnie napiera
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.30, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		local u, d = gladko(1.90, 2.55, t), udzial(2.93, U1, t) -- wisi nad szlafmycą na tle rury (kotek jej nie zasłania) i opada prosto pod łapę
		return V3(B0.X, mix(mix(RP, WISI, u), WYS, d * d) + 0.16 * sin(3.4 * (t - 2.6)) * u * (1 - gladko(2.7, 2.9, t)), B0.Z)
	elseif t <= KON then
		return doSceny(tor(t))
	elseif t <= PCHA then
		return PK + BX * (0.03 * sin(t * 47)) + Y * (0.03 * sin(t * 41 + 1)) - BZ * (0.06 * sin(t * 17) + 0.18 * zryw(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.25) + Y * (0.9 * sin(pi * udzial(PCHA, TE, t))) end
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
	then { { 0, 0 }, { 1.95, 0 }, { U1, 1.2 }, { CIECIE1, 4.5 }, { CIECIE2, 10 }, { KON, 14 }, { PCHA, 16 }, { TE, 22 }, { TE + 0.25, 24 }, { TE + 1.4, 23 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { 1.95, 0 }, { U1, 1.2 }, { CIECIE1, 4.5 }, { CIECIE2, 10 }, { KON, 14 }, { PCHA, 16 }, { Czas.LAP, 17 }, { Czas.RZUT, 17 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.10 }, { KON, 0.42 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.20 }, { TE + 0.03, 0.50 }, { ZLOZ1, 0.12 } } else { { PCHA, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau)
local FINAL_KAT = 0
function M.ujecie(t, cf, _, pol)
	if pol ~= POL then
		POL = pol
		ustawMiejsce(math.asin(math.clamp(-WGLAB:Dot(BX), -1, 1)), S, KIER)
	end
	if t < CIECIE2 then
		if t < U1 - 0.22 then return cf:Lerp(kameraA(t), gladko(0.05, 0.95, t)) end
		return wRurze(t) * kameraB(t)
	end
	local a = 1 - gladko(CIECIE2 + 0.10, KON + 0.55, t)
	if a > 0 then cf = cf:Lerp(KAMC, a) end
	if GOL then
		local b = gladko(PCHA + 0.05, TE + 0.65, t) * (1 - gladko(14.2, 15.1, t))
		if b > 0 then
			local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
			local praw = (-dir):Cross(Y)
			local d = 33 + 2.5 * gladko(WACH0, ZLOZ0, t)
			local G = BRAMA * V3(0, 0, 0) - praw * (0.10 * pol * d) -- bramka trochę w prawo od środka
			local p, cel = G + dir * d + Y * 4.4, G + Y * 9.6
			local miejsce = (G + dir * d) * POZIOM - dir * 17 - praw * (0.60 * min(pol, 0.80) * 17)
			local przod = (dir + praw * 0.42).Unit
			Kot.SCENA = { miejsce, przod, przod:Cross(Y) }
			cf = cf:Lerp(CFrame.lookAt(p, cel), b)
		end
	end
	return cf
end

---------------------------------------------------------------- budowa
local RODZAJ = { [0] = "Linia", "A", "PlotA", "Drzewo1", "PlotA", "Drzewo3", "B", "Drzewo2", "PlotA", "Drzewo4", "Bramka" } -- deski od dolnej w górę
local RODZAJ_L = { "B", "PlotA", "Drzewo4", "PlotA", "Drzewo2", "A", "Drzewo3", "PlotA", "Drzewo1" }
-- wyspy: nazwa, kąt dookoła osi (0 w prawo, 90 w górę), odległość od osi, głębokość, wielkość, ile stoi do góry nogami (0 prosto, 1 podeszwą na zewnątrz)
local WYSPY = {
	{ "Laka", 205, 13.0, -28, 1.10, 0.35 }, { "Candy", 62, 13.5, -38, 1.05, -0.9 }, { "Pustynia", 322, 13.0, -46, 1.10, 0.3 },
	{ "Lod", 148, 13.5, -54, 1.10, -0.55 }, { "Wulkan", 15, 14.0, -63, 1.10, 0.5 }, { "Miasto", 222, 14.0, -65, 1.20, 0.35 },
}
local SCHODY = { { -16, 1.0, 0.4 }, { -28, 1.1, 2.9 }, { -40, 1.0, 5.2 }, { -52, 1.15, 1.6 }, { -62, 1.3, 4.0 } } -- głębokość, wielkość, faza
-- chmury zasłaniające cięcie: rodzaj, x i y w kadrze (część połowy kadru), odległość, wielkość, w którą stronę odpływa
local CHMURY = {
	{ 1, -0.86, -1.02, 21.5, 1.26, -1 }, { 2, -0.34, -1.22, 23, 1.24, -1 }, { 3, 0.22, -1.14, 22, 1.32, 1 }, { 1, 0.84, -1.00, 21.5, 1.39, 1 },
	{ 2, -0.74, -0.66, 27.5, 1.32, -1 }, { 3, -0.16, -0.82, 28.5, 1.31, -1 }, { 1, 0.42, -0.72, 27.5, 1.20, 1 }, { 2, 1.02, -0.56, 26.5, 1.45, 1 }, { 3, -1.14, -0.40, 25.5, 1.46, -1 },
}
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, cz = {} }, M)
	local function rzecz(n, m)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.cz[n] = { m = m, b = m.Size, wl = false }
	end
	rzecz("Niebo", Kopula.nowa())
	rzecz("Dol", Kopula.dol())
	rzecz("Portal", Kopula.portal())
	for i = -9, 10 do rzecz("Deska" .. i, Mix.czesc(DaneR, if i >= 0 then RODZAJ[i] else RODZAJ_L[-i]):Clone()) end
	for _, w in WYSPY do
		rzecz(w[1], czesc(DaneW, DaneW2, w[1]))
		if w[1] == "Miasto" or w[1] == "Wulkan" then rzecz(w[1] .. "S", czesc(DaneW, DaneW2, w[1] .. "S")) end
	end
	for i in SCHODY do rzecz("Schody" .. i, czesc(DaneW, DaneW2, "Schody")) end
	for i, c in CHMURY do rzecz("Chmura" .. i, czesc(DaneW, DaneW2, "Chmura" .. c[1])) end
	for _, k in KOSCI_KOTA do rzecz("K" .. k, czesc(DaneK, DaneK2, k)) end
	if GOL then for i = 1, 9 do rzecz("B" .. i, Mix.czesc(DaneP, "B" .. i):Clone()) end end
	s.roj = Mix.roj(dom, 84, TONY, { obr = CFrame.lookAlong(ZERO, F) })
	s.gw = Mix.roj(dom, 34, TONY, { wzor = "krzyz" })
	for _, r in { s.roj, s.gw } do -- małe kostki maleją do zera na drodze między kamerą i piłką: piłkę widać zawsze
		local dawna = r.kostka
		function r.kostka(x, p, bok, ton)
			local q = L.P(p)
			local c = if s.pil and not s.nieCzysc then s:_czysto(q) * gladko(5, 13, (q - L.gdzieKamera()).Magnitude) else 1 -- przy samej kamerze byłyby wielkie
			if c < 0.05 then return end
			if type(bok) == "number" then
				if bok * c > 0.03 then dawna(x, p, bok * c, ton) end
			else
				dawna(x, p, bok * c, ton)
			end
		end
	end
	local z = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Name, l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = "piłka", RGB(255, 222, 150), 24, 0, false, z
	s.sw = { z = z, l = l }
	return s
end
function M:_czysto(p) -- 0: kostka w punkcie p (na boisku) zasłania piłkę, 1: nie przeszkadza
	local k = L.gdzieKamera()
	local ku = self.pil - k
	local D_ = ku.Magnitude
	local u = ku / D_
	local gl = (p - k):Dot(u)
	if gl > D_ + 0.4 or gl < 0.5 then return 1 end
	return gladko(RP + 0.15, RP + 1.05, (p - k - u * gl).Magnitude * D_ / gl)
end
function M:_poloz(n, rozm, cf) -- rozm: Vector3 albo nic (chowa)
	local k = self.cz[n]
	if not k then return end
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = k.b * rozm
	L.stan(k.m, cf)
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for n in self.cz do self:_poloz(n) end
	self.sw.l.Brightness = 0
end
function M:_kadr(kam, x, y, dal) return kam * V3(x * self.pol * dal, y * 0.394 * dal, -dal) end -- punkt w tym miejscu kadru

---------------------------------------------------------------- kolosalny kot: w kadrze, zawsze przodem do kamery
-- czas, x w kadrze, wysokość podstawy względem kamery i wielkość, licząc na 50 studów od kamery
local GDZIE = { { CIECIE1, -0.24, -5, 0.20 }, { 3.75, -0.24, -7.5, 0.36 }, { 4.1, -0.22, -9, 0.52 }, { CIECIE2, -0.16, -8.2, 0.68 }, { KON, -0.16, -7.6, 0.70 }, { 5.6, -0.20, -7.2, 0.66 }, { 7.2, -0.06, -7.2, 0.66 }, { PCHA, -0.06, -7.2, 0.66 } }
for _, w in if GOL then { { TE + 0.6, 0.20, -6.2, 0.80 }, { 20, 0.20, -6.2, 0.80 } } else { { PCHA + 0.5, -0.05, -7.2, 0.70 }, { ZACH0, 0.0, -7.2, 0.70 }, { ZACH1 - 0.25, 0.03, -42, 0.70 }, { 20, 0.03, -60, 0.70 } } do table.insert(GDZIE, w) end
local OKO = V3(-3.42, 20.58, -11.4)
local function otwarte(t) -- jak szeroko otwarte jest oko
	local o = sprezyscie(udzial(OKO0, OKO1, t))
	for _, m in { 7.02, 9.62 } do o *= 1 - 0.95 * gladko(m - 0.09, m, t) * (1 - gladko(m + 0.05, m + 0.22, t)) end
	if GOL then return o * (1 + 0.12 * gladko(PCHA, PCHA + 0.12, t)) * (1 - gladko(MRUG - 0.10, MRUG + 0.04, t)) end
	return o * (1 + 0.14 * gladko(PCHA, PCHA + 0.15, t)) * (1 - 0.45 * gladko(PCHA + 0.55, PCHA + 0.8, t)) * (1 - gladko(PCHA + 0.95, PCHA + 1.35, t))
end
function M:_kot(t, kam)
	if t < CIECIE1 or t > (if GOL then WACH1 + 0.04 else ZACH1) then
		for _, k in KOSCI_KOTA do self:_poloz("K" .. k) end
		return
	end
	local x, dol, sk = klucze(GDZIE, t, 2), klucze(GDZIE, t, 3), klucze(GDZIE, t, 4)
	local dal = if t < CIECIE2 then 128 else 50 -- we śnie za wszystkim, na boisku przed domami i drzewami krainy
	local q = dal / 50
	local w = self:_kadr(kam, x, 0, 50) - kam.Position
	local p = kam.Position + (w * POZIOM + Y * dol) * q
	sk *= q
	local cf = CFrame.lookAt(p, V3(kam.Position.X, p.Y, kam.Position.Z))
	local oddech = 1 + 0.012 * sin(1.5 * t)
	local V = V3(sk, sk * oddech, sk)
	for _, n in { "Cialo", "Ogon", "Lapa", "Ksiezyc" } do self:_poloz("K" .. n, V, cf) end
	-- głowa leży na księżycu i lekko się unosi, gdy kot patrzy
	local o = otwarte(t)
	local gl = cf * CF(4 * sk, 12 * sk, 0) * KAT(0, 0, rad(1.0 * sin(1.5 * t) + 2.5 * min(1, o))) * CF(-4 * sk, (-12 + 0.7 * o) * sk, 0)
	for _, n in { "Glowa", "UchoL", "UchoP" } do self:_poloz("K" .. n, V, gl) end
	if o < 0.14 then
		self:_poloz("KPowieka", V, gl)
		for _, n in { "Oko", "Zrenica", "Blik" } do self:_poloz("K" .. n) end
		return
	end
	self:_poloz("KPowieka")
	local oko = gl * CF(OKO * sk) * KAT(0, 0, rad(7))
	self:_poloz("KOko", V3(sk, sk * o, sk), oko)
	local kp = oko:PointToObjectSpace(self.pil) -- źrenica śledzi piłkę
	local d = max(8, sqrt(kp.X * kp.X + kp.Y * kp.Y))
	local zr = 0.85 + 0.55 * zryw(t) + (if t > PCHA then 0.5 * gladko(PCHA, PCHA + 0.15, t) else 0) - 0.35 * exp(-3 * max(0, t - OKO1))
	local zo = oko * CF(1.5 * sk * kp.X / d, 0.8 * sk * o * kp.Y / d, -0.2 * sk)
	self:_poloz("KZrenica", V3(sk * zr, sk * min(1, o) * 0.94, sk), zo)
	self:_poloz("KBlik", V3(sk, sk * min(1, o), sk), oko * CF(0.8 * sk * kp.X / d, 0.6 * sk, -0.5 * sk))
end

---------------------------------------------------------------- niebo
function M:_niebo(t, kam)
	local n = gladko(NIEBO0, NIEBO1, t) * (if GOL then 1 else 1 - gladko(ZACH0 + 0.15, ZACH1 + 0.2, t))
	if GOL and t > WACH1 + 0.04 then n = 0 end -- schowane za wachlarzem
	if n < 0.002 then
		self:_poloz("Niebo")
	else
		self:_poloz("Niebo", V3(1, 1, 1) * (if t >= CIECIE1 and t < CIECIE2 then 160 else 118), CF(kam.Position + Y * (128 * (1 - n))) * CFrame.lookAlong(ZERO, WGLAB) * KAT(0, 0.010 * (t - 7), 0))
	end
	if t >= CIECIE1 and t < CIECIE2 then self:_poloz("Dol", V3(160, 160, 160), CF(kam.Position) * CFrame.lookAlong(ZERO, WGLAB)) else self:_poloz("Dol") end
end

---------------------------------------------------------------- rura
local ZWOJ = { { 0, 0.20 }, { 1.70, 0.24 }, { ZWIN0, 0.21 }, { 2.35, 0.60 }, { ZWIN1 - 0.12, 1.015 }, { ZWIN1, 1 } }
function M:_rura(t)
	local kon = CIECIE1 + 0.42
	if t < DESKI or t > kon then
		for i = -9, 10 do self:_poloz("Deska" .. i) end
		self:_poloz("Portal")
		return
	end
	local cp, cl = klucze(ZWOJ, t, 2), klucze(ZWOJ, t - 0.10, 2)
	local kw = gladko(CIECIE1 + 0.02, kon, t) -- we śnie deski rozchylają się jak płatki
	local podst = if t < CIECIE1 then PODST else MB * CF(0, -R0, 0) * KAT(-OSIA, 0, 0)
	local d = deski(podst, cp, cl, (STOZEK + OSIA) * gladko(ZWIN0, ZWIN1, t))
	for i = -9, 10 do
		local od = DESKI + 0.045 * abs(i)
		local w = wyjscie(udzial(od, od + 0.40, t), 3)
		if w < 0.02 or kw > 0.97 then
			self:_poloz("Deska" .. i)
		else
			local cf = d[i]
			if kw > 0 then cf *= KAT(-rad(118) * kw, 0, rad(50) * kw * los(i, 4)) end
			local g = 1 - kw * 0.9
			self:_poloz("Deska" .. i, V3(g, g * w, DLP / DL * w * g), cf)
		end
	end
	local p = gladko(0.72, 1, cp) * (1 - gladko(CIECIE1 + 0.01, CIECIE1 + 0.16, t))
	if p > 0.02 then
		local w = R1 * 1.12 * p * (1 + 0.05 * sin(7 * t))
		self:_poloz("Portal", V3(w, w, w), wRurze(t) * CF(0, 0, -DLP * cos(STOZEK) + 0.4) * KAT(0, 0, -1.6 * t))
	else
		self:_poloz("Portal")
	end
end

---------------------------------------------------------------- krainy i schody bez końca
function M:_sen(t)
	local w = gladko(CIECIE1 - 0.01, CIECIE1 + 0.22, t)
	local jest = t >= CIECIE1 and t < CIECIE2
	for i, x in WYSPY do
		local z = klucze(toryK, t, 4)
		if jest and x[4] < z + 6 and x[4] > z - 58 then -- za kamerą i bardzo daleko nic nie rysujemy
			local f = rad(x[2]) + 0.10 * (t - 4)
			local prom = V3(cos(f), sin(f), 0)
			local gora = (Y * (1 - abs(x[6])) - prom * x[6] * (if x[6] < 0 then -1 else 1)).Unit
			if x[6] < -0.8 then gora = (-prom + V3(0, 0, 0.12)).Unit end
			local p = prom * x[3] + V3(0, 0.4 * sin(3 * t + i), x[4])
			local wzdl = V3(0, 0, 1)
			local bok = gora:Cross(wzdl).Unit
			local cf = MB * (CFrame.fromMatrix(p, bok, gora) * KAT(0, 0.5 * (t - 4) + i * 1.9, 0))
			local s = x[5] * w * gladko(58, 46, z - x[4])
			self:_poloz(x[1], V3(s, s, s), cf)
			self:_poloz(x[1] .. "S", V3(s, s, s), cf)
		else
			self:_poloz(x[1])
			self:_poloz(x[1] .. "S")
		end
	end
	for i, x in SCHODY do
		if jest then
			local s = x[2] * mix(1.5, 1, w)
			self:_poloz("Schody" .. i, V3(s, s, 1) * max(0.05, w), MB * CF(0, 0, x[1]) * KAT(0, 0, x[3] + (if i % 2 == 0 then 1 else -1) * 1.1 * (t - 3.4)))
		else
			self:_poloz("Schody" .. i)
		end
	end
end
function M:_chmury(t, kam) -- wypływają z dołu, a za cięciem rozstępują się na boki
	local fala = 0.62 * gladko(4.40, 4.56, t) * (1 - gladko(4.59, 4.70, t)) -- na samo cięcie chmury wzbierają: obrona wyłania się zza nich, zamiast wyskoczyć
	for i, c in CHMURY do
		local od = 4.16 + 0.028 * i
		local w = wyjscie(udzial(od, od + 0.24, t), 3)
		local z = gladko(CIECIE2 + 0.01, KON - 0.02 + 0.02 * i, t)
		if w > 0.01 and z < 0.99 then
			local s = c[5] * (1 - 0.35 * z)
			local p = self:_kadr(kam, c[2] + c[6] * (0.10 + 1.5 * z * z), c[3] - 1.1 * (1 - w) - 0.35 * z + fala, c[4] - 4 * z)
			self:_poloz("Chmura" .. i, V3(s, s, s), CFrame.lookAlong(p, kam.LookVector) * KAT(0, 0.3 * sin(i), 0))
		else
			self:_poloz("Chmura" .. i)
		end
	end
end

---------------------------------------------------------------- wachlarz: świat staje się obrazkiem z papieru i składa się do bramki
function M:_wachlarz(t, kam)
	if not GOL then return end
	local otw = gladko(WACH0, WACH1, t) * (1 - gladko(ZLOZ0, ZLOZ1 - 0.12, t))
	local sk = 0.88 * wyjscie(udzial(WACH0 - 0.06, WACH0 + 0.22, t), 3) * (1 - gladko(ZLOZ1 - 0.34, ZLOZ1, t))
	if sk < 0.01 then
		for i = 1, 9 do self:_poloz("B" .. i) end
		return
	end
	local os = BRAMA * V3(0, 0.6, 1.0)
	local ku = (kam.Position - os) * POZIOM
	local baza = CFrame.lookAlong(os, ku.Unit)
	for i = 1, 9 do
		local g = -8 + (i - 0.5) * 196 / 9 -- gdzie leży środek blaszki (stopnie od prawej)
		local zgi = (1 - otw) * (if i % 2 == 0 then 1 else -1) -- blaszki składają się w harmonijkę
		local cf = baza * CF(0, 0, -0.04 * i) * KAT(0, 0, rad((g - 90) * (1 - otw))) * KAT(0, 0, rad(90 - g)) * KAT(0, rad(38) * zgi, 0) * KAT(0, 0, -rad(90 - g))
		self:_poloz("B" .. i, V3(sk, sk, sk), cf)
	end
end

---------------------------------------------------------------- kostki: „Z”, gwiazdki, pętla ze schodków
local function zet(roj, p, cf, u, ton) -- pikselowa litera Z z pięciu klocków
	if u < 0.03 then return end
	roj:grupa(p, cf)
	roj:kostka(p + cf:VectorToWorldSpace(V3(0, 2 * u, 0)), V3(5 * u, u, u * 0.8), ton)
	roj:kostka(p + cf:VectorToWorldSpace(V3(0, -2 * u, 0)), V3(5 * u, u, u * 0.8), ton)
	for i = -1, 1 do roj:kostka(p + cf:VectorToWorldSpace(V3(i * 1.15 * u, i * u, 0)), V3(1.5 * u, u, u * 0.8), ton) end
end
function M:_boisko(t, pil, kam)
	local roj, gw = self.roj, self.gw
	local obrK = kam.Rotation
	-- „Z” znad śpiącego kotka
	local spi = if t < 5 then gladko(1.62, 1.8, t) * (1 - gladko(2.30, 2.55, t)) elseif GOL then gladko(TE - 0.3, TE, t) * (1 - gladko(Kot.BUDZI - 0.25, Kot.BUDZI - 0.05, t)) else 0
	local nos = self.sc.kot.nos
	if spi > 0.02 and nos then
		self.nieCzysc = true
		if t < 5 then nos = L.P(nos) end
		for i = 0, 2 do
			local x = (0.55 * t + i / 3) % 1
			local p = nos + Y * (0.9 + 4.2 * x) + kam.RightVector * (0.5 + 1.7 * x + 0.35 * sin(5 * x + i))
			zet(roj, p, obrK * KAT(0, 0, 0.22 * sin(4 * x + i)), (0.10 + 0.13 * x) * spi * gladko(0, 0.15, x) * (1 - gladko(0.82, 1, x)), if i == 1 then 2 else 4)
		end
		self.nieCzysc = false
	end
	-- gwiezdny pył unosi się z desek, gdy murawa się zwija
	local u = gladko(1.5, 2.0, t) * (1 - gladko(U1, U1 + 0.2, t))
	if u > 0.02 then
		for i = 1, 14 do
			local x = (0.42 * t + los(i, 2)) % 1
			local q = MA * V3((los(i, 3) - 0.5) * 12, -7 + 13 * x, -1 - 11 * los(i, 5))
			gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
			gw:kostka(q, (0.45 + 0.5 * los(i, 6)) * u * sin(pi * x), ({ 2, 4, 1, 7 })[i % 4 + 1])
		end
	end
	-- kopnięcie przez sen: miękki krąg z chmurki
	do
		local e = t - U1
		if e > 0 and e < CIECIE1 - U1 then
			local x = e / 0.5
			local p = S + Y * WYS
			Mix.pierscien(roj, 18, CFrame.lookAlong(p, KIER) * KAT(pi / 2, 0, 0), 1 + 4.5 * wyjscie(x, 3), 0.5 * (1 - gladko(0.2, 1, x)), function(_, i) return if i % 3 == 0 then 2 else 4 end)
		end
	end
	-- ślad piłki: pastelowe gwiazdki i złoty pył
	if t > U1 and t < KON + 0.5 then
		local m0, zyc = if t < CIECIE2 then wRurze(t) else nil, 1 - gladko(KON - 0.05, KON + 0.4, t)
		local function gdzie(s) -- droga piłki sprzed chwili, w układzie tej samej scenografii co teraz
			if m0 then return m0 * wTorze(toryP, s) end
			return if s >= CIECIE2 then tor(s) else KAMC * (kameraB(CIECIE2):Inverse() * wTorze(toryP, s))
		end
		local gl = min(t, KON)
		for i = 1, 30 do
			local x = (i - 0.5) / 30
			local s = gl - 0.30 * x
			if s > U1 then
				local q = gdzie(s) + V3(los(i, 31) - 0.5, los(i, 32) - 0.5, los(i, 33) - 0.5) * (0.6 + 2.4 * x)
				roj:grupa(q)
				roj:kostka(q, (0.55 * (1 - x) ^ 1.1 + 0.10) * zyc, if x < 0.15 then 1 elseif x < 0.5 then 2 elseif i % 2 == 0 then 7 else 4)
			end
		end
		for i = 1, 16 do
			local s0 = U1 + 0.04 + (KON - U1 - 0.1) * (i - 0.5) / 16
			local e = t - s0
			if e > 0 and e < 0.8 then
				local q = gdzie(s0) + V3(los(i, 1) - 0.5, los(i, 2) - 0.5, 0) * 2.4
				gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation * KAT(0, 0, 0.5 * sin(i)))
				gw:kostka(q, (0.8 + 0.7 * los(i, 5)) * sprezyscie(min(1, e / 0.2)) * (1 - gladko(0.4, 0.8, e)) * zyc, ({ 2, 7, 8, 4, 1 })[i % 5 + 1])
			end
		end
	end
	Mix.wybuch(roj, 26, PK, t - KON, { zas = 6.5, zyc = 0.75, bok = 0.5, spad = 4, dol = 0, ton = { 1, 2, 4, 5, 7 } })
	-- siłowanie: schodki krążą wokół piłki w ósemce bez końca
	local si = gladko(KON + 0.25, KON + 0.8, t) * (1 - gladko(PCHA - 0.05, PCHA + 0.2, t))
	if si > 0.02 then
		local pl = CFrame.lookAt(ZERO, -WGLAB) * KAT(rad(-18), rad(-6), rad(-6))
		local z = zryw(t)
		for i = 1, 32 do
			local a = TAU * i / 32 + 1.25 * t
			local function osem(b)
				local m = 1 + sin(b) ^ 2
				return V3(4.3 * cos(b) / m, 5.4 * sin(b) * cos(b) / m, 0.9 * sin(b)) * (0.55 + 0.45 * si + 0.10 * z)
			end
			local q, q2 = osem(a), osem(a + 0.05)
			local d = (q2 - q).Unit
			local gora = (Y - d * d.Y)
			local cf = CFrame.fromMatrix(ZERO, d, (if gora.Magnitude < 0.2 then V3(0, 0, 1) else gora.Unit))
			local p = PK - WGLAB * 2.4 + pl:VectorToWorldSpace(q)
			roj:grupa(p, pl * cf)
			roj:kostka(p, V3(0.74, 0.32, 1.2) * si, if i % 8 == 0 then 2 elseif i % 2 == 0 then 4 else 5)
		end
		for i = 1, 8 do
			local f = TAU * i / 8 - 0.7 * t
			local q = PK + pl:VectorToWorldSpace(V3(cos(f) * 5.4, sin(f) * 4.0, 0.6 * sin(3 * f)))
			gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
			gw:kostka(q, (0.45 + 0.35 * los(i, 9) + 0.3 * z) * si * (1 + 0.25 * sin(4 * t + i)), if i % 3 == 0 then 7 else 2)
		end
	end
	for _, s in PCHNIECIA do
		local e = t - s
		if e > 0 and e < 0.55 then Mix.pierscien(roj, 18, CFrame.lookAlong(PK + WGLAB * 0.4, WGLAB) * KAT(pi / 2, 0, 0), 1.2 + 3.4 * wyjscie(e / 0.55, 3), 0.34 * (1 - gladko(0.3, 1, e / 0.55)), function(_, i) return if i % 2 == 0 then 2 else 4 end) end
	end
	if GOL then
		Mix.wybuch(roj, 40, T, t - TE, { zas = 11, zyc = 1.0, bok = 0.6, spad = 4, dol = 0, ziarno = 5, ton = { 1, 2, 4, 5, 7, 8 } })
		local e = t - TE
		if e > 0 and e < 1.3 then
			for i = 1, 20 do -- gwiazdy wylatują z siatki łukami
				local f = pi * los(i, 21)
				local q = T + BX * (cos(f) * 12 * wyjscie(min(1, e / 1.1), 2)) + Y * ((sin(f) * 10 + 1) * wyjscie(min(1, e / 1.1), 2)) + BZ * (3 + 4 * los(i, 23)) * min(1, e * 2)
				gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
				gw:kostka(q, (0.9 + 1.0 * los(i, 24)) * gladko(0.02, 0.2, e) * (1 - gladko(0.7, 1.3, e)), ({ 2, 1, 7, 4, 8 })[i % 5 + 1])
			end
		end
		-- świat zniknął w bramce: złote gwiazdki
		local b = t - (ZLOZ1 - 0.06)
		Mix.wybuch(roj, 34, BRAMA * V3(0, 3.2, 1), b, { zas = 9, zyc = 0.7, bok = 0.55, spad = 3, dol = 0, ziarno = 9, ton = { 1, 2, 3, 2, 4 } })
		if b > 0 and b < 0.8 then
			for i = 1, 14 do
				local f = pi * (i - 0.5) / 14
				local q = BRAMA * V3(cos(f) * (2 + 9 * wyjscie(b / 0.8, 3)), 2 + sin(f) * (1 + 8 * wyjscie(b / 0.8, 3)), 1.5)
				gw:grupa(q, CFrame.lookAt(ZERO, kam.Position - q).Rotation)
				gw:kostka(q, 1.3 * (1 - gladko(0.3, 1, b / 0.8)), i % 2 + 1)
			end
		end
	end
	-- złota łuna na piłce i na tym, co obok
	self.sw.l.Brightness = 1.6 * gladko(2.0, 2.6, t) * (1 - gladko(PCHA, PCHA + 0.6, t)) + (if GOL then 3.5 * gladko(TE, TE + 0.12, t) * (1 - gladko(TE + 0.7, TE + 1.4, t)) + 3.5 * gladko(ZLOZ1 - 0.3, ZLOZ1, t) * (1 - gladko(ZLOZ1 + 0.1, ZLOZ1 + 0.7, t)) else 0)
	self.sw.z.WorldPosition = if GOL and t > ZLOZ0 then BRAMA * V3(0, 3, 1) else pil
end

function M:ustaw(t, r)
	if t >= KONIEC then
		self:schowaj()
		return
	end
	self.pil = L.P(r.p)
	local kam = L.W(CF(r.p) * r.kcf.Rotation).Rotation + L.gdzieKamera() -- prawdziwa kamera na boisku
	self.pol = 0.394 * (if workspace.CurrentCamera then workspace.CurrentCamera.ViewportSize.X / max(1, workspace.CurrentCamera.ViewportSize.Y) else 1.78)
	self.roj:zacznij()
	self.gw:zacznij()
	L.naBoisku(function()
		self:_niebo(t, kam)
		self:_kot(t, kam)
		self:_rura(t)
		self:_sen(t)
		self:_chmury(t, kam)
		self:_wachlarz(t, kam)
		self:_boisko(t, self.pil, kam)
	end)
	self.roj:skoncz()
	self.gw:skoncz()
end
function M:sila(t)
	local w = 0.30 * gladko(NIEBO0, NIEBO1, t) * (1 - gladko(if GOL then ZLOZ0 else ZACH0, if GOL then ZLOZ1 else ZACH1, t))
	w = max(w, 0.5 * exp(-5 * abs(t - U1)), 0.5 * exp(-5 * abs(t - KON)))
	return if GOL then max(w, 0.9 * gladko(TE - 0.05, TE + 0.05, t) * (1 - 0.7 * gladko(TE + 0.15, TE + 0.7, t)) * (1 - gladko(ZLOZ0, ZLOZ1, t)), 0.7 * exp(-6 * abs(t - ZLOZ1))) else w
end
return M
