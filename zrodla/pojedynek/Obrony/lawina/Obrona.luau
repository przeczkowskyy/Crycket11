--!native
--!optimize 2
-- OBRONA „AVALANCHE YETI”: bramkarz uderza łapami w murawę, lód pęka w gwiazdę, za bramką wzbiera lawina i wyrasta z niej ogromny biały yeti.
-- Ryczy nad poprzeczką i zamyka piłkę w dwóch dłoniach. Obrona: piłka zamarza w bryłę lodu, yeti wbija ją w murawę, a bramkarz się o nią opiera.
-- Gol: piłka rozsadza lód i dłonie, yeti sypie się w śnieg od rąk, łeb spada na zaspę za bramką, a resztka lawiny przysypuje bramkarza.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau.
-- Z czego to jest: rzeźby modele/skille/lawina.py (Dane{Yeti,Tulowia,Rak,Dloni,Sniegu,Bryly,Pekniec}), a śnieg, odłamki i oddech z jednego roju.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku), bo ręce sięgają za miejsce, od którego droga strzału się rozciąga.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasLawiny)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO, TAU = Vector3.yAxis, Vector3.zero, 2 * math.pi
local M = {}
M.__index = M
local GOL, KL, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z dłońmi
local LAP, RZUT, OTRZ = Czas.LAP or 1e3, Czas.RZUT or 1e3, Czas.OTRZ or 1e3
local LAWINA, WSTAJE, OCZY, RYK, ZAMARZA, PUSZCZA, ODWROT, ROZSYP, ZASYP = Moje.LAWINA, Moje.WSTAJE, Moje.OCZY, Moje.RYK, Moje.ZAMARZA, Moje.PUSZCZA, Moje.ODWROT, Moje.ROZSYP, Moje.ZASYP
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local P0 = Styl.PK -- piłka w siłowaniu, w układzie bramki
local LAPY = V3(2.5, 0, 2.9) -- tu bramkarz uderza w ziemię
local BRYLA, BOK = Moje.BRYLA, 0.90 -- gdzie leży bryła z piłką i jej skala
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end

---------------------------------------------------------------- ruch yeti (układ bramki)
-- łeb: czas, wysokość środka, w przód, pochylenie (+ do góry), rozwarcie żuchwy, przechył
local LEB = {
	{ WSTAJE, -7.0, -6.0, -14, 0, 0 }, { 3.70, 13.6, -5.4, 12, 10, 0 }, { 3.88, 12.2, -5.4, 0, 2, 0 }, { 4.08, 11.2, -5.0, -12, 0, 0 }, -- wdech
	{ RYK + 0.05, 13.6, -5.0, 15, 26, 0 }, { 4.42, 12.8, -0.4, 2, 42, 0 }, { 4.56, 12.0, 0.9, -3, 44, 3 }, { 4.70, 12.2, 0.6, -1, 40, -2 }, { 4.86, 12.6, 0.2, 5, 22, 0 },
	{ KON, 9.9, 2.2, -8, 0, 0 }, { KON + 0.11, 9.3, 2.4, -13, 0, 0 }, { KON + 0.34, 9.9, 2.2, -7, 0, 0 }, { PEK - 0.05, 9.9, 2.2, -7, 0, 0 },
}
-- tułów: czas, wysokość, w przód, pochylenie do przodu
local TULOW = {
	{ WSTAJE, -17.0, -8.0, 0 }, { 3.70, 0.9, -8.0, -6 }, { 3.88, 0, -8.0, -1 }, { 4.08, -0.9, -8.0, 7 },
	{ RYK + 0.05, 0.5, -8.2, -10 }, { 4.50, 0, -7.4, 5 }, { 4.86, 0.4, -7.6, -3 }, { KON, 0, -6.9, 12 }, { KON + 0.11, -0.3, -6.8, 14 }, { KON + 0.34, 0, -6.9, 11 }, { PEK - 0.05, 0, -6.9, 11 },
}
-- lewa dłoń (nadgarstek; prawa jest jej lustrem): czas, w bok od osi, wysokość, w przód, 0 dłoń idzie za przedramieniem – 1 jak na piłce, rozwarcie palców w stopniach
local W0 = 4.2 -- nadgarstek w siłowaniu: tyle od środka piłki
local DLON = {
	{ WSTAJE, 8.0, -7.0, -5.0, 0, 0 }, { 3.62, 9.5, 16.0, -3.5, 0, 30 }, { 3.80, 12.0, 12.5, -2.0, 0, 20 }, { 4.08, 12.0, 6.5, -1.0, 0, -10 },
	{ RYK + 0.05, 13.0, 10.0, -1.0, 0.2, 30 }, { 4.46, 13.2, 8.6, 3.0, 0.45, 38 }, { 4.66, 13.0, 8.2, 3.6, 0.5, 34 }, { 4.84, 12.2, 7.6, 4.8, 0.7, 40 },
	{ KON, W0 - 0.15, P0.Y, P0.Z, 1, 0 }, { KON + 0.10, W0 - 0.35, P0.Y - 0.05, P0.Z, 1, -7 }, { KON + 0.32, W0, P0.Y, P0.Z, 1, 0 }, { PEK - 0.05, W0, P0.Y, P0.Z, 1, 0 },
}
if GOL then -- lód pęka od środka, dłonie rozpychają się, a potem wszystko leci do tyłu
	dodaj(LEB, { { PCHA - 0.22, 10.2, 1.9, -2, 6, 0 }, { PCHA, 10.6, 1.5, 4, 14, 0 }, { PCHA + 0.20, 12.8, -2.6, 24, 34, -4 }, { PCHA + 0.46, 12.4, -7.0, 16, 26, 6 }, { 11.62, 10.6, -8.6, 6, 18, 9 }, { 11.86, 5.6, -9.0, 0, 6, 12 }, { 11.96, 5.2, -9.0, -6, 0, 13 }, { 12.10, 5.9, -9.0, 2, 10, 12 }, { 12.26, 5.5, -9.0, 0, 5, 12 }, { 14.30, 5.4, -9.0, 0, 6, 12 }, { 15.10, -7, -9.0, 0, 6, 16 } })
	dodaj(TULOW, { { PCHA, 0.1, -7.1, 7 }, { PCHA + 0.24, 0.5, -8.0, -7 }, { 11.46, 0, -8.2, -3 }, { 11.96, -14, -8.4, -2 } })
	dodaj(DLON, { { PCHA - 0.22, W0 + 0.15, P0.Y, P0.Z, 1, 5 }, { PCHA, W0 + 0.8, P0.Y, P0.Z - 0.2, 1, 18 }, { PCHA + 0.22, 11.0, 9.5, 2.0, 0, 0 }, { PCHA + 0.42, 12.0, 14.0, -3.0, 0, 0 }, { 11.70, 12.5, 9.0, -4, 0, 0 } })
else
	dodaj(LEB, {
		{ PCHA - 0.14, 10.3, 2.0, -3, 5, 0 }, { PCHA, 9.4, 2.3, -14, 0, 0 }, { PCHA + 0.16, 10.0, 2.1, -6, 0, 0 }, { PUSZCZA - 0.04, 12.0, 1.0, 8, 16, 0 }, -- unosi bryłę
		{ LAP, 9.6, 2.4, -14, 10, 0 }, { LAP + 0.16, 10.0, 1.8, -6, 4, 0 }, { 12.06, 7.4, 1.9, -9, 0, 4 }, { 12.18, 7.9, 1.7, -3, 0, 7 }, { 12.42, 7.6, 1.8, -7, 0, 9 }, { 12.66, 7.9, 1.7, -3, 0, 7 }, { ODWROT, 7.6, 1.8, -6, 0, 4 }, -- pochyla się nad bryłą, zadowolony
		{ ODWROT + 0.22, 12.6, -1.0, 6, 0, 0 }, { ODWROT + 0.46, 11.6, -5.6, 2, 0, 0 }, { ODWROT + 1.15, -8.0, -7.0, -6, 0, 0 },
	})
	dodaj(TULOW, { { PCHA - 0.14, 0.2, -7.0, 8 }, { PCHA, -0.2, -6.8, 13 }, { PUSZCZA - 0.04, 0.4, -7.2, 1 }, { LAP, -0.3, -6.9, 13 }, { 12.0, 0, -7.2, 7 }, { ODWROT, 0, -7.2, 7 }, { ODWROT + 0.30, 0.4, -7.8, -2 }, { ODWROT + 1.15, -18, -8.0, 0 } })
	dodaj(DLON, {
		{ PCHA - 0.14, W0 + 0.75, P0.Y, P0.Z, 1, 14 }, { PCHA, W0 - 0.40, P0.Y, P0.Z, 1, -8 }, { PCHA + 0.06, W0 - 0.30, P0.Y, P0.Z, 1, -6 }, -- ŚCISKA
		{ PCHA + 0.18, W0 + 1.15, P0.Y + 0.4, P0.Z, 1, 4 }, { PUSZCZA - 0.05, W0 + 1.15, 7.4, P0.Z + 0.6, 1, 4 }, { PUSZCZA + 0.06, 8.0, 8.4, P0.Z, 0.8, 34 }, -- bryła rozpycha dłonie; w górę i puszcza
		{ LAP - 0.02, 8.6, 5.2, 5.4, 0.7, 10 }, { 12.00, 9.0, 9.2, 1.9, 0.5, 14 }, { 12.16, 8.8, 8.5, 1.5, 0.5, -26 }, { ODWROT, 8.8, 8.5, 1.5, 0.5, -26 }, -- łapy na poprzeczce
		{ ODWROT + 0.24, 10.5, 11.0, 0, 0.2, 10 }, { ODWROT + 0.55, 11.0, 9.0, -3.5, 0, 0 }, { ODWROT + 1.15, 9.0, -9.0, -6.0, 0, 0 },
	})
end
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- te same zrywy co na planszach
local function pchniecie(t) -- 0–1: piłka rozpycha dłonie, zaraz potem zamykają się z powrotem
	if t <= KON or t >= PEK then return 0 end
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.32, t))) end
	return w
end
local function boj(t) return gladko(KON + 0.4, KON + 1, t) * (1 - gladko(PEK - 0.3, PEK, t)) end
local function drzenie(t) -- 0–1: jak mocno dłonie drżą
	if t <= KON or t >= PCHA then return 0 end
	return 0.35 + 0.65 * pchniecie(t) + (if GOL then 1.8 * gladko(PEK - 0.05, PCHA, t) else 0.5 * gladko(PCHA - 0.5, PCHA - 0.15, t))
end
local function glowaCF(t)
	local d, p, g, b = drzenie(t), pchniecie(t), Tempo.gra(t), boj(t)
	return CF(0.04 * d * sin(t * 37), klucze(LEB, t, 2) + 0.10 * b * sin(1.9 * g) + 0.35 * p, klucze(LEB, t, 3) - 0.3 * p)
		* KAT(-rad(klucze(LEB, t, 4) + 1.0 * b * sin(1.9 * g + 1) + 5 * p), 0, rad(klucze(LEB, t, 6) + 2.2 * b * sin(1.1 * g) + 0.5 * d * sin(t * 41)))
end
local function tulowCF(t)
	local g, b = Tempo.gra(t), boj(t)
	return CF(0, klucze(TULOW, t, 2) + 0.12 * b * sin(1.9 * g - 0.5), klucze(TULOW, t, 3)) * KAT(rad(klucze(TULOW, t, 4) - 1.5 * pchniecie(t)), 0, 0)
end
local BARK, L1, L2 = V3(8.1, 9.6, 0.6), 8.4, 9.0 -- staw barkowy w układzie tułowia, długości ramienia i przedramienia
-- ręka: s = −1 lewa na ekranie, 1 prawa → bark, łokieć, nadgarstek (układ dłoni: +X w stronę piłki u lewej, −X u prawej)
local function reka(t, s)
	local d, p = drzenie(t), pchniecie(t)
	local b = tulowCF(t) * V3(s * BARK.X, BARK.Y, BARK.Z)
	local w = V3(s * (klucze(DLON, t, 2) + 0.42 * p + 0.05 * d * sin(t * 47 + s)), klucze(DLON, t, 3) + 0.05 * d * sin(t * 53 + 2 * s), klucze(DLON, t, 4) + 0.04 * d * sin(t * 43))
	if not GOL and t > LAP and t < ODWROT then w += V3(0, 0.05 * sin(5 * t), 0) end
	local od = w - b
	local dl = min(od.Magnitude, L1 + L2 - 0.05)
	local kier = od.Unit
	w = b + kier * dl
	local a = (L1 * L1 - L2 * L2 + dl * dl) / (2 * dl) -- łokieć na zewnątrz i trochę w dół
	local bok = V3(s, -0.25, -0.15)
	bok = (bok - kier * bok:Dot(kier)).Unit
	local lok = b + kier * a + bok * sqrt(max(0, L1 * L1 - a * a))
	local os = (w - lok).Unit
	local x = os * -s -- oś palców po przedramieniu
	local z = V3(0, 0, 1)
	z = (z - x * z:Dot(x)).Unit
	local wzdluz = CFrame.fromMatrix(w, x, z:Cross(x), z)
	return b, lok, wzdluz:Lerp(CF(w), klucze(DLON, t, 5)), klucze(DLON, t, 6) + 7 * p
end
local function kosc(a, b, ob) -- bryła zwisająca wzdłuż −Y od a do b; przodem do kamery
	local y = (a - b).Unit
	local x = y:Cross(V3(0, 0, 1))
	x = if x.Magnitude > 0.05 then x.Unit else V3(1, 0, 0)
	return CFrame.fromMatrix(a, x, y) * KAT(0, ob or 0, 0)
end

---------------------------------------------------------------- co widzi strzał: palce po bokach piłki, za nimi przedramiona i tułów
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	local w = {}
	for i, s in { -1, 1 } do
		local _, _, dl = reka(max(t, KON), s)
		local p = BRAMA * (dl * V3(-s * 2.75, 0, 0))
		local ku = BRAMA.XVector * -s
		w[i] = CFrame.fromMatrix(p, BRAMA.ZVector:Cross(ku), BRAMA.ZVector)
	end
	return w
end
function M.nadgarstki(t)
	local w = {}
	for i, s in { -1, 1 } do
		local _, lok, dl = reka(max(t, KON), s)
		local k = kosc(lok, dl.Position)
		w[i] = { cf = BRAMA * CFrame.fromMatrix(dl.Position:Lerp(lok, 0.24), k.XVector, k.YVector), bok = 2.4, dl = 2.6 }
	end
	return w
end
M.BRYLA = V3(15, 7.5, 9)
function M.tulow(t) return BRAMA * tulowCF(max(t, 4.2)) * CF(0, 7.2, 0) end

---------------------------------------------------------------- piłka po obronie: w dłoniach, w bryle lodu, na murawie, na końcu wybita pięścią do strzelca
local function srodekBryly(t) -- układ bramki
	if t < PUSZCZA then
		local x = gladko(PCHA + 0.10, PUSZCZA - 0.02, t)
		return P0 + V3(0, 3.75 * x, 0.6 * x)
	end
	local x, a = udzial(PUSZCZA, LAP, t), P0 + V3(0, 3.75, 0.6)
	local p = V3(mix(a.X, BRYLA.X, x), mix(a.Y, BRYLA.Y, x * x) + 4 * 0.5 * x * (1 - x), mix(a.Z, BRYLA.Z, x))
	local e = t - LAP
	return if e > 0 and e < 0.24 then p + V3(0, 0.45 * sin(pi * e / 0.24), 0) else p
end
local function obrotBryly(t)
	local x, e = udzial(PUSZCZA, LAP, t), max(0, t - LAP)
	local drz = if t < LAP then 0 else 0.10 * exp(-7 * e) * sin(26 * e)
	local ku = BRAMA:PointToObjectSpace(L.gdzieKamera()) - BRYLA -- jedno okno zawsze patrzy w kamerę, więc piłkę widać
	return KAT(0, x * (math.atan2(ku.X, ku.Z) + 0.12), -(pi / 2) * x * x + drz)
end
function M.pilka(t)
	if t <= RZUT then return BRAMA * srodekBryly(t) end
	local x = udzial(RZUT, WRACA, t)
	return (BRAMA * BRYLA):Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.4 * x * (1 - x))
end
M.WSTRZASY = { { KL, 0.16 }, { LAWINA + 0.10, 0.07 }, { WSTAJE + 0.10, 0.10 }, { RYK + 0.10, 0.12 }, { KON, 0.24 } }
dodaj(M.WSTRZASY, if GOL then { { 10.52, 0.06 }, { 10.70, 0.09 }, { PCHA, 0.42 }, { 11.92, 0.14 } } else { { PCHA, 0.18 }, { LAP, 0.36 }, { RZUT, 0.12 }, { ODWROT + 0.80, 0.06 } })

---------------------------------------------------------------- rozsypka po golu
local GR = 20
local function skoki(y, vy, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * GR * (y - r)))) / GR
		if cz <= l then break end
		cz -= l
		vy, y = (GR * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - GR / 2 * cz * cz)
end
-- kawałki lewej dłoni → prędkość (na zewnątrz, w górę, w przód), promień, obroty; prawa jest lustrem
local LECI = { -- lecą na boki i za bramkę, a gdy uderzą o ziemię, rozsypują się w śnieg (ostatnia liczba: kiedy)
	Dlon = { V3(9.5, 9, -8.5), 1.6, V3(-1.6, 0.6, 2.2), V3(1.2, 0, 0), 1.00 }, PalecG = { V3(5.5, 13, -7.0), 0.8, V3(-3.0, 1.0, 3.6), V3(2.3, 1.7, 0), 1.18 },
	PalecD = { V3(8.0, 6, -4.0), 0.8, V3(2.6, -1.0, 3.0), V3(2.3, -1.7, 0), 0.74 }, Szron = { V3(7.0, 11, -5.0), 0.9, V3(2.2, 1.6, -2.6), V3(1.2, 1.2, 1), 1.10 },
}
local function kawalek(w, s, p0, d) -- środek lecącego kawałka dłoni
	local h = (1 - exp(-0.8 * d)) / 0.8
	return V3(p0.X + s * w[1].X * h, skoki(p0.Y, w[1].Y, w[2], d, 0.30), p0.Z + w[1].Z * h)
end

---------------------------------------------------------------- budowa
local TONY = { RGB(236, 242, 255), RGB(204, 216, 248), RGB(158, 174, 230), RGB(206, 246, 252), RGB(128, 214, 246), RGB(58, 134, 222), RGB(150, 246, 236) } -- 1–3 śnieg, 4–6 lód, 7 turkus zorzy
local SNIEG, LOD, MIESZ = { 1, 2, 1, 3 }, { 4, 5, 7, 5, 6 }, { 1, 5, 2, 4, 1, 7, 3 }
local KULE = 8 -- kul śniegu, które toczą się z lawiną
local FALE = { V3(-9.2, 0, -6.6), V3(0.4, 0, -7.4), V3(9.4, 0, -6.4) }
local STAWY = {} -- stawy kości łba i dłoni
for _, n in { "DaneYeti", "DaneDloni", "DaneSniegu" } do for _, k in require(script.Parent[n]).kosci do STAWY[k[1]] = V3(k[3], k[4], k[5]) end end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, k = {} }, M)
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Yeti" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	for _, d in { "DaneYeti", "DaneTulowia", "DaneRak", "DaneDloni", "DaneSniegu", "DanePekniec", "DaneBryly" } do
		local dane = require(script.Parent[d])
		for _, x in dane.siatki do
			local n = x.kosc
			local tylko = if n == "Kopczyk" or n == "Czapa" then GOL elseif n == "Bryla" or n:find("Smiech") then not GOL else true
			if tylko and n ~= "Kula" then s.k[n] = bryla(dane, n) end
		end
		if d == "DaneBryly" then
			s.kule = {}
			for i = 1, KULE do s.kule[i] = bryla(dane, "Kula") end
		end
	end
	if GOL then
		s.siedzi = BRAMA:PointToObjectSpace(sc.bramkarz:_poza(ZASYP + 0.3).LowerTorso.Position)
	end
	s.roj = Mix.roj(dom, if GOL then 110 else 96, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 12, { TONY[1], TONY[4], TONY[7] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(170, 226, 255), false, 0, 18, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek (cf w układzie bramki); skala 0 ją chowa
	local jest = skala > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	skala = math.round(skala * 400) / 400
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, k in self.k do poloz(k, 0) end
	for _, k in self.kule do poloz(k, 0) end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- jedna chwila
local KONIEC = if GOL then 15.1 else ODWROT + 1.15
function M:_yeti(t)
	local K = self.k
	local jest = t > WSTAJE and t < KONIEC
	local g = glowaCF(t)
	-- łeb
	local je = if jest then 1 else 0
	poloz(K.Glowa, je, g)
	local roz = klucze(LEB, t, 5) + 1.5 * boj(t) + 5 * pchniecie(t)
	poloz(K.Szczeka, je, g * CF(STAWY.Szczeka + V3(0, -0.028 * roz, 0.008 * roz)) * KAT(rad(0.85 * roz), 0, 0))
	local zdziw = if GOL then gladko(PEK + 0.02, PCHA - 0.08, t) else 0
	local rad_ = if GOL then 0 else gladko(LAP + 0.18, LAP + 0.32, t) * (1 - gladko(ODWROT, ODWROT + 0.14, t))
	local gniew = 0.6 * pchniecie(t) + gladko(KON - 0.1, KON, t) * (1 - gladko(KON + 0.2, KON + 0.5, t)) + blysk(t - RYK, 2)
	local wys = 0.95 * zdziw + 0.35 * rad_ - 0.20 * min(1, gniew)
	for i, n in { "L", "P" } do
		local s = if i == 1 then 1 else -1
		poloz(K["Brew" .. n], je, g * CF(STAWY["Brew" .. n] + V3(0, wys, 0)) * KAT(0, 0, rad(s * (24 * zdziw + 12 * rad_ - 4 * min(1, gniew)))))
		local oko = if jest and t > OCZY and rad_ < 0.5 then sprezyscie(udzial(OCZY, OCZY + 0.18, t)) else 0
		if GOL and t > 11.94 then -- oczy na spadłym łbie mrugają i gasną
			oko = if t > 13.30 or abs(t - 12.22) < 0.06 or abs(t - 12.85) < 0.05 then 0 else 1
		end
		poloz(K["Oko" .. n], if oko > 0.3 then 1 else 0, g)
		if K["Smiech" .. n] then poloz(K["Smiech" .. n], if jest and rad_ >= 0.5 then 1 else 0, g) end
	end
	-- tułów
	poloz(K.Tulow, if jest and (not GOL or t < 11.96) then 1 else 0, tulowCF(t))
	-- ręce
	local d = t - PCHA
	for i, n in { "L", "P" } do
		local s = if i == 1 then -1 else 1
		local od = ROZSYP + 0.07 * i
		local b, lok, dl, palce = reka(t, s)
		poloz(K["Ramie" .. n], if jest and t < od + 0.14 then 1 else 0, kosc(b, lok))
		poloz(K["Przed" .. n], if jest and t < od then 1 else 0, kosc(lok, dl.Position))
		local szron = if t < KON then 0 else 0.45 * sprezyscie(udzial(KON + 0.02, KON + 0.30, t)) + 0.55 * gladko(KON + 0.6, PEK - 0.6, t) + 0.12 * pchniecie(t)
		if not GOL then szron = szron * (1 - gladko(LAP, LAP + 0.3, t)) end
		if GOL and d > 0 then
			local _, _, dl0 = reka(PCHA, s)
			for nazwa, w in LECI do
				local c = V3(-s * w[4].X, w[4].Y, w[4].Z) -- środek kawałka w układzie dłoni
				local kr = min(d, w[5])
				local ob = KAT(w[3].X * kr, w[3].Y * s * kr, w[3].Z * -s * kr)
				poloz(K[nazwa .. n], (if nazwa == "Szron" then szron else 1) * (1 - gladko(w[5], w[5] + 0.10, d)), CF(kawalek(w, s, dl0 * c, min(d, w[5]))) * ob * CF((STAWY[nazwa .. n] - c)))
			end
		else
			poloz(K["Dlon" .. n], je, dl)
			poloz(K["Szron" .. n], je * szron, dl * CF(0, 0, 0))
			poloz(K["PalecG" .. n], je, dl * CF(STAWY["PalecG" .. n]) * KAT(0, 0, rad(-s * palce)))
			poloz(K["PalecD" .. n], je, dl * CF(STAWY["PalecD" .. n]) * KAT(0, 0, rad(s * palce)))
		end
	end
	-- bryła lodu na piłce
	if K.Bryla then
		local x = sprezyscie(udzial(ZAMARZA, ZAMARZA + 0.16, t))
		poloz(K.Bryla, if t < RZUT then BOK * x else 0, CF(srodekBryly(t)) * obrotBryly(t))
	end
end

function M:_ziemia(t)
	local K = self.k
	-- gwiazda: pierścień po pierścieniu biegnie od łap, na końcu lód zapada się w murawę
	local kon = if GOL then 13.2 else 13.1
	for i = 1, 5 do
		local od = KL + 0.075 * (i - 1)
		local x, g = udzial(od, od + 0.13, t), gladko(kon + 0.14 * (5 - i), kon + 0.14 * (5 - i) + 0.35, t)
		local w = mix(0.72, 1, wyjscie(x, 2))
		poloz(K["Rysa" .. i], if x > 0 and g < 1 then w else 0, CF(LAPY + V3(0, -0.46 * w + 0.16 * (1 - wyjscie(x, 2)) - 0.20 * g, 0)))
	end
	-- sople i zaspy: wyskakują od środka na zewnątrz, po wszystkim zapadają się
	for i, n in { "SopleL1", "SopleP1", "SopleL2", "SopleP2", "ZaspaL", "ZaspaP" } do
		local od = if i > 4 then LAWINA + 0.10 else LAWINA + 0.06 + 0.07 * i
		local s0 = if GOL then 13.0 + 0.12 * i else ODWROT + 0.25 + 0.10 * i
		local z = udzial(s0, s0 + 0.75, t) ^ 1.6
		local x = sprezyscie(udzial(od, od + 0.32, t))
		local st = STAWY[n]
		local sk = if i > 4 then x else mix(0.6, 1, x)
		local dr = if t > KON and t < KON + 0.4 then 0.10 * exp(-9 * (t - KON)) * sin(60 * (t - KON) + i) else 0
		poloz(K[n], if t > od and z < 1 then sk else 0, CF(st + V3(dr, -9.5 * (if i > 4 then 0.12 else 1) * (1 - x) - 9.5 * (if i > 4 then 0.2 else 1) * z, 0)) * KAT(0, 0, -math.sign(st.X) * 0.12 * (1 - x)))
	end
	-- lawina: trzy garby wzbierają jeden po drugim i jadą ku bramce; yeti wciąga ten śnieg w siebie
	for i, p in FALE do
		local od = LAWINA + ({ 0.0, 0.12, 0.06 })[i]
		local x = udzial(od, od + 0.62, t)
		local y = -9.6 * (1 - wyjscie(x, 2.2)) + 1.2 * sin(pi * x) - 9.6 * gladko(od + 0.62, od + 1.70, t)
		local dz = -8 * (1 - wyjscie(x, 2))
		local kiwa = 0.10 * sin(9 * t + 2 * i) * (1 - gladko(od + 0.5, od + 1.2, t))
		local e = if GOL then t - (11.42 + ({ 0.0, 0.10, 0.05 })[i]) else t - (ODWROT + 0.45 + 0.06 * i) -- wzbiera jeszcze raz, gdy yeti się zapada
		if e > 0 then
			y += ({ 7.4, 6.2, 8.0 })[i] * gladko(0, 0.42, e) * (if GOL then 1 - 0.35 * gladko(0.5, 1.1, e) else 1)
			y -= 12 * gladko(if GOL then 2.3 else 0.75, if GOL then 3.4 else 1.65, e)
		end
		local widac = x > 0 and y > -9.4
		poloz(K["Fala" .. i], if widac then 1 else 0, CF(p.X, y, p.Z + dz) * KAT(0, kiwa, 0.4 * kiwa))
	end
	-- kopczyk na bramkarzu
	if K.Kopczyk then
		local p = self.siedzi
		local x = sprezyscie(udzial(ZASYP - 0.04, ZASYP + 0.20, t)) * (1 - gladko(OTRZ + 0.05, OTRZ + 0.40, t))
		poloz(K.Kopczyk, x, CF(p.X, 0, p.Z + 0.1))
		local g = self.sc.bramkarz.glowaCF
		local e = t - OTRZ - 0.12
		local sk = 0.86 * sprezyscie(udzial(ZASYP - 0.02, ZASYP + 0.14, t)) * (1 - gladko(0.35, 0.75, e))
		if sk > 0.02 then
			local cf = BRAMA:ToObjectSpace(g * CF(0, 1.50 * Kot.SKALA, -0.05) * KAT(0, pi, 0))
			if e > 0 then cf = CF(V3(-1.6, 7, 1.5) * e - V3(0, 12 * e * e, 0)) * cf * KAT(1.5 * e, 0, 2.5 * e) end
			poloz(K.Czapa, sk, cf)
		else
			poloz(K.Czapa, 0)
		end
	end
	-- kule śniegu: wyskakują zza bramki po bokach, odbijają się i toczą ku strzelcowi
	for i, k in self.kule do
		local a, b = los(i, 71), los(i, 72)
		local od, zyc = LAWINA + 0.22 + 0.11 * i, 1.5 + 0.5 * a
		if t > 11 then od = if GOL and i <= 4 then 11.45 + 0.08 * i else 99 end
		local e = t - od
		if e > 0 and e < zyc then
			local s = if i % 2 == 0 then 1 else -1
			local R = 0.78 * (0.7 + 0.9 * b)
			local y = skoki(4.5 + 2 * a, 6 + 4 * b, R, e, 0.42)
			local z = -5 + (8.5 + 4 * a) * e
			poloz(k, (0.7 + 0.9 * b) * min(1, e * 8) * (1 - gladko(0.7 * zyc, zyc, e)), CF(s * (9.6 + 4.5 * a + 1.8 * e), y, z) * KAT(8.5 * e / R * 0.8, 0.4 * i, 0))
		else
			poloz(k, 0)
		end
	end
end

local PLATKI = 12
function M:_roj(t, ku)
	local roj, d = self.roj, t - PCHA
	local function fala(od, dl, p, R, n, bok, ton, kat) -- płaska fala na murawie
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, BRAMA * CF(p.X, 0.25, p.Z), R * (0.15 + 0.85 * wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.35, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = kat or 3 })
		end
	end
	local function krag(p, od, dl, R0, R1, n, bok, ton) -- fala przodem do kamery
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, CFrame.lookAlong(BRAMA * p, BRAMA:VectorToWorldSpace(ku)) * KAT(pi / 2, 0, 0), mix(R0, R1, wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.4, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = 3 })
		end
	end
	-- 1. ŁAPY W MURAWĘ: odłamki lodu i fala szronu
	Mix.wybuch(roj, 22, BRAMA * (LAPY + V3(0, 0.3, 0)), t - KL, { zas = 4.6, zyc = 0.85, bok = 0.52, spad = 9, kier = V3(0, 3.4, 0), ton = { 4, 5, 1, 6 }, ziarno = 3 })
	fala(KL, 0.7, LAPY, 8.5, 24, 0.7, { 1, 4, 5 })
	-- 2. LAWINA: grzywa śniegu przelewa się nad garbami
	for i, p in FALE do
		local od = LAWINA + ({ 0.0, 0.12, 0.06 })[i]
		for j = 0, 1 do
			local x = udzial(od + 0.14 + 0.26 * j, od + 0.95 + 0.26 * j, t)
			Mix.klab(roj, 7, BRAMA * V3(p.X + 2.5 * (j - 0.5), 7.0 - 3.4 * x * x + 1.4 * j, p.Z - 2 + 6 * x), 2.5, x, 3 * i + j, { 1, 2, 3 })
		end
	end
	-- 3. YETI WYSKAKUJE ZE ŚNIEGU
	Mix.wybuch(roj, 20, BRAMA * V3(0, 5, -5), t - WSTAJE - 0.10, { zas = 9, zyc = 1.05, bok = 0.85, spad = 13, kier = V3(0, 5, 0) + BRAMA.ZVector * 3, ton = SNIEG, ziarno = 11, skad = function(i) return BRAMA.XVector * (13 * (los(i, 14) - 0.5)) end })
	-- 4. RYK: zamieć z pyska ku strzelcowi
	local g = glowaCF(t)
	local pysk = g * V3(0, -2.6, 2.8)
	for j = 0, 1 do
		local y = (t - RYK - 0.12 - 0.16 * j) / 0.55
		if y > 0 and y < 1 then
			Mix.pierscien(roj, 18, BRAMA * CF(pysk + V3(0, -1.2 * y, 1 + 7 * y)) * KAT(pi / 2, 0, 0), 1.5 + 5.6 * wyjscie(y, 2), 0.62 * min(1, y * 7) * (1 - gladko(0.4, 1, y)), function(_, i) return ({ 1, 4, 5 })[i % 3 + 1] end, { kat = 3 })
		end
	end
	local dmucha = gladko(RYK + 0.06, RYK + 0.18, t) * (1 - gladko(KON - 0.24, KON - 0.08, t))
	if dmucha > 0.05 then Mix.plomien(roj, 20, BRAMA * pysk, BRAMA:VectorToWorldSpace(g:VectorToWorldSpace(V3(0, -0.45, 1))), 7.0 * dmucha, 2.0 * dmucha, 1.5 * t, 5, { 4, 1, 1, 2 }) end
	-- 5. DŁONIE ZAMYKAJĄ SIĘ NA PIŁCE
	local dk = t - KON
	krag(P0 + ku * 0.8, KON, 0.5, 1.8, 6.6, 20, 0.66, { 1, 4, 5 })
	Mix.wybuch(roj, 20, PK, dk, { zas = 5.0, zyc = 0.8, bok = 0.46, spad = 5, kier = BRAMA.ZVector * 1.8 + Y * 1.2, ton = { 1, 4, 5, 2 }, ziarno = 21 })
	for i, s in PCHNIECIA do Mix.wybuch(roj, 12, PK, t - s, { zas = 3.6, zyc = 1.1, bok = 0.38, spad = 4, kier = Y * 1.4, ton = LOD, ziarno = 30 + i }) end
	-- 6. SIŁOWANIE: zimno spływa z dłoni, przy pysku para
	local wre = gladko(KON + 0.35, KON + 0.7, t) * (1 - (if GOL then gladko(PCHA - 0.03, PCHA, t) else gladko(PUSZCZA - 0.12, PUSZCZA, t)))
	if wre > 0.05 then
		local gg = Tempo.gra(t)
		roj:grupa(PK)
		for i = 1, 14 do
			local a, b = los(i, 31), los(i, 32)
			local x = (gg * (0.45 + 0.25 * a) + b) % 1
			local s = if i % 2 == 0 then 1 else -1
			local q = V3(s * (1.0 + 4.2 * a + 1.2 * x), P0.Y - 1.6 - 2.2 * x * x + (if i % 3 == 0 then 3.4 else 0) * (1 - x), P0.Z + 0.5 + 1.6 * b)
			if q.Y > 0.2 then roj:kostka(BRAMA * q, wre * (0.22 + 0.26 * b) * gladko(0, 0.15, x) * (1 - gladko(0.55, 1, x)), if i % 4 == 0 then 7 elseif i % 2 == 0 then 1 else 4) end
		end
		for i = 0, 1 do
			local x = (gg * 0.55 + 0.5 * i) % 1
			Mix.klab(roj, 6, BRAMA * (g * V3((if i == 0 then -1 else 1) * (1.0 + 1.6 * x), -1.3 - 0.4 * x, 4.6 + 1.4 * x)), 0.85 * wre, x, 7 + i, { 1, 1, 2 })
		end
	end
	if GOL then
		-- 7a. PĘKA LÓD: spomiędzy palców strzelają coraz dłuższe odłamki
		local p = gladko(PEK - 0.05, PCHA - 0.05, t)
		if p > 0 and d < 0 then
			for i = 1, 14 do
				local a = i * 2.39996
				local w = p * gladko(0.05 * i - 0.05, 0.05 * i + 0.25, p)
				local kier = V3(cos(a), sin(a), 0.35 + 0.3 * los(i, 8)).Unit
				local dl = (0.5 + 1.3 * los(i, 9)) * w
				if w > 0.03 then
					roj:grupa(PK, BRAMA.Rotation * CFrame.lookAlong(ZERO, kier))
					roj:kostka(BRAMA * (P0 + kier * (0.95 + dl / 2)), V3(0.32 * w, 0.32 * w, dl), LOD[i % 5 + 1])
				end
			end
		end
		-- 7b. DŁONIE ROZERWANE
		Mix.wybuch(roj, 24, PK, d, { zas = 9.5, zyc = 0.85, bok = 0.95, spad = 11, odRazu = true, kier = Y * 2.5, ton = MIESZ, ziarno = 7, skad = function(i)
			return BRAMA:VectorToWorldSpace(V3(8 * (los(i, 61) - 0.5), 3 * (los(i, 62) - 0.5), 2 * (los(i, 63) - 0.5)))
		end })
		krag(P0, PCHA, 0.40, 2.0, 11, 14, 1.2, { 1, 5, 4 })
		-- 7c. RĘCE I TUŁÓW SYPIĄ SIĘ W ŚNIEG: kostki stoją tam, gdzie przed chwilą było futro
		for i, s in { -1, 1 } do
			local od = ROZSYP + 0.07 * i
			for j = 0, 1 do
				local e = t - od - 0.14 * j
				if e > 0 and e < 1.4 then
					local b, lok, dl = reka(od + 0.14 * j, s)
					local A, B = if j == 0 then lok else b, if j == 0 then dl.Position else lok
					Mix.wybuch(roj, 5, BRAMA * A, e, { zas = 1.8, zyc = 0.70, bok = 1.75, spad = 22, odRazu = true, ton = SNIEG, ziarno = 40 + 3 * i + j, skad = function(q)
						return BRAMA:VectorToWorldSpace((B - A) * (q / 5) + V3(1.6 * (los(q, 1) - 0.5), 1.6 * (los(q, 2) - 0.5), 1.6 * (los(q, 3) - 0.5)))
					end })
				end
			end
		end
		for i, s in { -1, 1 } do
			local _, _, dl0 = reka(PCHA, s)
			for nazwa, w in LECI do
				local e = d - w[5]
				if e > 0 and e < 0.8 then
					Mix.wybuch(roj, 2, BRAMA * kawalek(w, s, dl0 * V3(-s * w[4].X, w[4].Y, w[4].Z), w[5]), e, { zas = 2.6, zyc = 0.55, bok = 1.1, spad = 9, odRazu = true, kier = Y * 1.6, ton = if nazwa == "Szron" then LOD else SNIEG, ziarno = 70 + 5 * i })
				end
			end
		end
		for j = 0, 2 do -- barki obsypują się, gdy tułów się zapada
			local x = udzial(11.40 + 0.16 * j, 12.15 + 0.16 * j, t)
			Mix.klab(roj, 5, BRAMA * V3(({ -7, 6.5, 0 })[j + 1], 10.5 - 7.5 * x * x, -4.0), 3.0, x, 50 + j, { 1, 2, 3 })
		end
		-- 7d. łeb pac na zaspę; śnieg spada na bramkarza
		Mix.wybuch(roj, 9, BRAMA * V3(0, 3.2, -5.5), t - 11.92, { zas = 5.5, zyc = 0.65, bok = 0.9, spad = 12, kier = Y * 3.5, ton = SNIEG, ziarno = 61, skad = function(i) return BRAMA.XVector * (9 * (los(i, 64) - 0.5)) end })
		local s0 = self.siedzi
		local x = udzial(ZASYP - 0.42, ZASYP, t)
		if x > 0 and x < 1 then -- płat śniegu spada z góry
			roj:grupa(BRAMA * s0)
			for i = 1, 8 do
				local a, b = los(i, 81), los(i, 82)
				roj:kostka(BRAMA * V3(s0.X + 3.4 * (a - 0.5) - 3 * (1 - x), mix(11 + 3 * b, 4.6 * b + 0.4, x * x), s0.Z + 3.4 * (los(i, 83) - 0.5) - 5 * (1 - x)), 1.0 * (0.7 + 0.6 * b) * min(1, 5 * x), SNIEG[i % 4 + 1])
			end
		end
		Mix.wybuch(roj, 10, BRAMA * (s0 * V3(1, 0, 1) + V3(0, 1, 0)), t - ZASYP, { zas = 4.0, zyc = 0.7, bok = 0.55, kier = Y * 1.8, ton = SNIEG, ziarno = 43 })
		Mix.wybuch(roj, 20, BRAMA * (s0 * V3(1, 0, 1) + V3(0, 1.6, 0)), t - OTRZ - 0.08, { zas = 5.0, zyc = 0.85, bok = 0.62, kier = Y * 2.4, ton = SNIEG, ziarno = 45 })
	else
		-- 8a. PIŁKA ZAMARZA: lód wraca z powietrza do środka, bryła rozpycha dłonie
		krag(P0, PCHA, 0.42, 1.8, 7.5, 18, 0.9, { 4, 7, 1 })
		local z = udzial(PCHA - 0.30, ZAMARZA + 0.06, t)
		if z > 0 and z < 1 then
			for i = 1, 14 do
				local q = Mix.kula(i, 14) * ((5 + 2 * los(i, 1)) * (1 - z ^ 1.6))
				roj:grupa(PK)
				roj:kostka(PK + BRAMA:VectorToWorldSpace(q), 0.42 * gladko(0, 0.25, z), LOD[i % 5 + 1])
			end
		end
		Mix.wybuch(roj, 14, PK, t - ZAMARZA, { zas = 4.8, zyc = 0.8, bok = 0.44, spad = 6, ton = LOD, ziarno = 17 })
		-- 8b. ŁUP: bryła wbija się w murawę
		fala(LAP, 0.6, BRYLA, 7.5, 22, 0.85, { 1, 2, 4 })
		Mix.wybuch(roj, 24, BRAMA * (BRYLA * V3(1, 0, 1) + V3(0, 0.4, 0)), t - LAP, { zas = 4.6, zyc = 0.85, bok = 0.6, spad = 9, kier = Y * 3.2, ton = MIESZ, ziarno = 19 })
		for i = 1, 3 do -- potem bryła dymi zimnem
			local x = ((t - 12.1) * 0.8 + i / 3) % 1
			if t > 12.1 + 0.3 * i and t < RZUT - 0.1 then Mix.klab(roj, 5, BRAMA * (BRYLA + V3(({ -1.5, 1.2, 0 })[i], -1.2, 1.7 + 0.5 * x)), 0.7, x, 23 + i, { 1, 4, 2 }) end
		end
		-- 8c. ZAPADA SIĘ W ŚNIEG
		for i = 1, 3 do
			local x = udzial(ODWROT + 0.42 + 0.12 * i, ODWROT + 1.35 + 0.12 * i, t)
			Mix.klab(roj, 11, BRAMA * V3(({ -6.5, 6.5, 0 })[i], 0.8 + 3.4 * sin(pi * min(1, 1.15 * x)), -4.6), 2.8, x, 60 + i, { 1, 2, 3 })
		end
		-- 8d. PIĘŚĆ ROZBIJA BRYŁĘ
		Mix.wybuch(roj, 34, BRAMA * BRYLA, t - RZUT, { zas = 5.6, zyc = 0.95, bok = 0.66, spad = 12, odRazu = true, kier = Y * 2.4 - BRAMA.XVector * 1.4, ton = { 4, 5, 6, 1, 5 }, ziarno = 27, skad = function(i)
			return BRAMA:VectorToWorldSpace(V3(2.8 * (los(i, 91) - 0.5), 2.8 * (los(i, 92) - 0.5), 2.8 * (los(i, 93) - 0.5)))
		end })
	end
end
function M:_platki(t, ku) -- krzyżyki ze śniegu padają spokojnie przez całą scenę
	local gw, g = self.gw, Tempo.gra(t)
	local jest = gladko(LAWINA + 0.3, LAWINA + 0.9, t) * (1 - gladko(14.2, 15.0, t))
	if jest < 0.03 then return end
	local rot = BRAMA.Rotation * CFrame.lookAlong(ZERO, -ku)
	for i = 1, PLATKI do
		local a, b, c = los(i, 51), los(i, 52), los(i, 53)
		local x = (g * (0.16 + 0.10 * a) + b) % 1
		local p = V3(-14 + 28 * (i - 0.5) / PLATKI + 1.2 * sin(1.3 * g + 5 * a), 16 * (1 - x) + 0.4, -2 + 11 * c)
		if abs(p.X) < 5 then p = V3(p.X, p.Y, -10) end -- środek zostaje czysty: twarz, dłonie i piłka
		p = BRAMA * p
		gw:grupa(p, rot * KAT(0, 0, 0.6 * sin(g + i)))
		gw:kostka(p, jest * (0.75 + 0.55 * a) * gladko(0, 0.08, x) * (1 - gladko(0.90, 1, x)), i % 3 + 1)
	end
end

function M:_rysuj(t)
	local ku = BRAMA:VectorToObjectSpace(L.gdzieKamera() - PK).Unit
	self:_ziemia(t)
	self:_yeti(t)
	self.roj:zacznij()
	self:_roj(t, ku)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_platki(t, ku)
	self.gw:skoncz()
	local jest = gladko(OCZY, RYK, t) * (1 - (if GOL then gladko(PCHA + 0.2, 12.2, t) else gladko(ODWROT, ODWROT + 0.7, t)))
	self.lampaZ.CFrame = CF(BRAMA * (if t < LAWINA then LAPY + V3(0, 1.4, 0) else V3(0, 6.0, 10.5)))
	self.lampa.Brightness = 0.7 * jest + 1.1 * blysk(t - KL, 3) + 0.6 * blysk(t - KON, 6) + 0.9 * blysk(t - PCHA, 5)
end
function M:ustaw(t)
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.4 * blysk(t - KL, 6), 0.35 * blysk(t - RYK - 0.1, 5), 0.6 * blysk(t - KON, 6), 0.85 * blysk(t - PCHA, 6), if GOL then 0 else 0.45 * blysk(t - LAP, 6))
end
return M
