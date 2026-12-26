--!native
--!optimize 2
-- STRZAŁ „THUNDER POUNCE”: nad kotkiem zbiera się burzowa chmura, piorun trafia w piłkę, a po kopnięciu wyskakuje z niej tygrys z błyskawic. Pędzi trzema susami,
-- przy każdym lądowaniu bije piorun i tygrys rośnie, na końcu wskakuje pazurami na obronę. Siłowanie: napiera, drapie, przeskakują wyładowania.
-- Gol: dwa ciosy pazurami (po trzy schodkowe cięcia), wielki piorun za bramką, tygrys ląduje przed nią i ryczy, sypią się płytki iskier.
-- Obrona: prąd schodzi do ziemi, tygrys rozsypuje się w iskry i zostaje sama piłka. Rzeźby robi modele/skille/grom.py, resztę Mix.luau.
-- Umowa jest w KONTRAKT.md. Z obrony strzał bierze tylko lapy(t) i tulow(t).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneGromu)
local DaneT = require(script.Parent.DaneTygrysa)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- wyładowania od najjaśniejszego: 1 biel, 2 jasna żółć, 3 żółć, 4 pomarańcz, 5 fiolet, 6 granat pręg
local TONY = { RGB(255, 240, 164), RGB(255, 224, 84), RGB(255, 196, 30), RGB(255, 150, 10), RGB(124, 78, 236), RGB(58, 32, 136) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili tygrys siłuje się z obroną
local TE = if GOL then Czas.U2 else Czas.SM -- piłka w siatce albo koniec tygrysa
local PIORUN = 2.20 -- piorun trafia w piłkę
local LAD1, LAD2 = 3.72, 4.34 -- lądowania między susami
local CIOS2 = PCHA + 0.17 -- (gol) drugi cios pazurami wbija piłkę do siatki
local STAJE = TE + 0.20 -- (gol) tygrys ląduje przed bramką, przodem do kamery
local ZNIKA = if GOL then 13.10 else PCHA -- tygrys rozsypuje się w iskry
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ = BRAMA.ZVector
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna

---------------------------------------------------------------- tor piłki: trzy susy, każdy wyższy; ostatni spada na obronę z góry
local DROGA = { { U1, 0 }, { U1 + 0.14, 0.20 }, { U1 + 0.34, 0.44 }, { LAD1, 0.62 }, { LAD2, 0.82 }, { KON, 1 } } -- jaka część drogi do obrony
local SUSY = { { U1, B0.Y, 3.2 }, { LAD1, 1.60, 2.6 }, { LAD2, 1.70, 2.9 }, { KON, PK.Y, 0 } } -- chwila, wysokość piłki, wysokość łuku
local function wys(t)
	local i = if t < LAD1 then 1 elseif t < LAD2 then 2 else 3
	local a, b = SUSY[i], SUSY[i + 1]
	local x = udzial(a[1], b[1], t)
	return mix(a[2], b[2], x) + a[3] * 4 * x * (1 - x)
end
local function lot(t)
	local x = klucze(DROGA, t, 2)
	return V3(mix(B0.X, PK.X, x), wys(t), mix(B0.Z, PK.Z, x))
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
local UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.85, WRACA -- (gol) piłka wraca do strzelca zygzakiem jak błyskawica po ziemi
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- piorun podbija piłkę, potem drży od prądu
		local pr = gladko(PIORUN, PIORUN + 0.1, t)
		return V3(B0.X + 0.035 * pr * sin(t * 47), mix(RP, B0.Y, gladko(PIORUN, PIORUN + 0.4, t)) + 0.55 * sin(pi * udzial(PIORUN, PIORUN + 0.36, t)), B0.Z + 0.035 * pr * sin(t * 39 + 1))
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BRAMA.XVector * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BZ * (0.10 * sin(t * 23))
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then
		local a = PK + BZ * (0.5 * sin(pi * udzial(PCHA, CIOS2, t))) + Y * (0.7 * gladko(PCHA, CIOS2, t)) -- pierwszy cios podbija, drugi wbija
		return a:Lerp(T, udzial(CIOS2, TE, t) ^ 1.15)
	end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		local z = 4 * x % 1 -- cztery odcinki zygzaka, na załamaniach niski podskok
		return wSiatce(NIES0):Lerp(C, x) + R * (1.5 * (abs((2 * x + 0.5) % 2 - 1) * 2 - 1) * sin(pi * x)) + Y * (0.8 * 4 * z * (1 - z) * (1 - x))
	end
	return C + Y * skoki(0, 1.6, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { PIORUN, 0 }, { PIORUN + 0.4, 0.9 }, { U1, 1.2 }, { U1 + 0.25, 6 }, { KON, 27 }, { PCHA, 34 }, { TE, 42 }, { TE + 0.25, 44 }, { TE + 1.4, 42 }, { TE + 2.3, 12 * pi }, { NIES0, 12 * pi }, { NIES1 + 0.1, 8 * pi }, { D, 8 * pi } }
	else { { 0, 0 }, { PIORUN, 0 }, { PIORUN + 0.4, 0.9 }, { U1, 1.2 }, { U1 + 0.25, 6 }, { KON, 27 }, { PCHA, 34 }, { Czas.LAP, 39 }, { Czas.RZUT, 39 }, { WRACA, 46.5 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { PIORUN, 0.18 }, { U1, 0.16 }, { LAD1, 0.12 }, { LAD2, 0.15 }, { KON, 0.40 } }
for _, w in if GOL then { { PCHA, 0.26 }, { CIOS2, 0.20 }, { TE, 0.36 } } else { { PCHA, 0.20 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- tygrys: pozy (stopnie)
-- czas, pochylenie całości (+ przód w górę), zad, głowa, paszcza, przednie łapy: bark, przedramię, tylne: udo, stopa, ogon ×3
local RUCH = {
	{ U1, 10, 34, -10, 20, 10, -70, 50, -70, 30, 30, 30 }, -- zwinięty w piłce
	{ U1 + 0.16, 26, -8, -16, 44, 84, -30, -56, -10, -10, -16, -12 }, -- wyskakuje
	{ U1 + 0.36, 13, -14, -8, 36, 88, -4, -76, -14, -16, -18, -14 }, -- rozciągnięty w locie
	{ LAD1 - 0.14, -5, 2, 8, 26, 60, 6, -46, -30, 6, 6, 4 },
	{ LAD1, -17, 20, 18, 16, 18, 0, 30, -50, 26, 16, 10 }, -- ląduje na przednich, zad dogania
	{ LAD1 + 0.12, 3, 24, 4, 14, -32, -20, 54, -56, 14, 16, 12 },
	{ LAD1 + 0.24, 22, -8, -12, 30, 52, -48, -36, -12, -14, -10, -4 }, -- wybicie
	{ LAD1 + 0.38, 13, -14, -7, 40, 88, -6, -76, -14, -18, -18, -14 },
	{ LAD2 - 0.10, -7, 4, 10, 26, 56, 6, -40, -32, 6, 6, 4 },
	{ LAD2, -18, 22, 18, 16, 16, 0, 32, -52, 26, 16, 10 },
	{ LAD2 + 0.12, 4, 26, 2, 14, -34, -22, 56, -58, 14, 16, 12 },
	{ LAD2 + 0.25, 38, -10, -26, 34, 74, -60, -46, -8, -20, -14, -6 }, -- wielki skok na bramkarza
	{ KON - 0.18, 40, -16, -30, 58, 128, -26, -78, -10, -24, -24, -16 }, -- łapy w górze, pazury
	{ KON, 34, -4, -28, 50, 60, 0, -30, -34, -30, -26, -20 },
	{ KON + 0.16, 40, 6, -36, 26, 44, 6, 6, -46, -20, -20, -20 },
	{ KON + 0.45, 42, 4, -36, 34, 44, 6, -4, -42, -48, -34, -28 }, -- siłowanie: stoi na tylnych łapach i trzyma piłkę
	{ PCHA - 0.40, 42, 4, -36, 34, 44, 6, -4, -42, -48, -34, -28 },
}
local function dodaj(w) for _, x in w do table.insert(RUCH, x) end end
if GOL then
	dodaj({
		{ PCHA - 0.10, 54, -8, -44, 58, 96, 4, -14, -34, -30, -26, -20 }, -- zamach
		{ PCHA + 0.05, 30, 4, -26, 40, 40, 14, -10, -34, 10, 6, 0 }, -- pierwszy cios
		{ CIOS2 - 0.03, 44, -4, -36, 50, 80, 6, -20, -30, -20, -16, -10 },
		{ CIOS2 + 0.06, 22, 0, -18, 40, 40, 10, -40, -20, 10, 6, 0 }, -- drugi
		{ TE + 0.04, 16, -12, -8, 30, 74, -20, -60, -20, -16, -16, -12 }, -- odskok w bok
		{ STAJE, -14, 20, 16, 14, 18, 0, 26, -46, 26, 16, 10 },
		{ STAJE + 0.16, 0, 8, -4, 20, 24, -50, 36, -66, -14, -10, -6 },
		{ STAJE + 0.34, 8, -4, -6, 52, 30, -52, 34, -66, -34, -30, -26 }, -- ryk na ugiętych łapach
		{ 12.60, 7, -4, -8, 48, 30, -52, 34, -66, -34, -30, -26 },
		{ 12.90, 0, 6, -4, 10, -4, 2, 16, -34, -10, -14, -20 },
		{ ZNIKA, -6, 12, 6, 12, 14, -30, 34, -56, 10, 10, 10 },
	})
end
-- który z kolei cios pazurów trwa w siłowaniu: na przemian prawa i lewa łapa; −1…1: zamach i uderzenie
local DRAP0, DRAPN, OKRES = 5.55, 5, 0.94
local function drapie(t, strona)
	local w = 0
	for j = strona, DRAPN - 1, 2 do
		local x = (t - DRAP0 - j * OKRES) / OKRES
		if x > -0.55 and x < 0.6 then w += if x < 0 then gladko(-0.55, -0.12, x) * (1 - 2.0 * gladko(-0.12, 0.02, x)) else -1 + gladko(0.12, 0.6, x) end
	end
	return w -- 1: łapa uniesiona, −1: właśnie uderzyła
end
local SK = { { U1, 0.4 }, { U1 + 0.30, 2.35 }, { LAD1, 2.35 }, { LAD1 + 0.2, 2.72 }, { LAD2, 2.72 }, { LAD2 + 0.2, 3.10 }, { TE, 3.10 }, { TE + 0.28, if GOL then 2.70 else 3.10 }, { D, if GOL then 2.70 else 3.10 } } -- po każdym piorunie większy

local function kat(v) return math.atan2(-v.X, -v.Z) end -- obrót wokół Y, przy którym −Z patrzy w kierunku v
local function wektor(a) return V3(-sin(a), 0, -cos(a)) end
local function ku(a, b, x) return a + ((b - a + pi) % TAU - pi) * x end -- najkrótszą drogą
-- Gdzie stoi tygrys, już na boisku: jest tak samo duży z każdego miejsca. Biegnie trochę bokiem, zadem ku lewej stronie ekranu,
-- więc z kamery za plecami widać cały bok, a piłka przed prawą łapą jest odsłonięta.
function M:_gdzie(t, r)
	local kam = L.gdzieKamera()
	local s = klucze(SK, t, 2)
	local ps = L.P(PK)
	local fwK = ((ps - kam) * POZIOM).Unit
	-- siłowanie: od strony kamery z lewej, ale nigdy zza bramki
	local aS = ku(kat(-BZ), kat(fwK), 1)
	aS = kat(-BZ) + math.clamp(aS - kat(-BZ) - 1.05, -1.45, 0.45)
	local dirS = wektor(aS)
	local bokS = 0.12 + 0.55 * max(0, 0.95 - fwK:Cross(dirS).Magnitude) -- im bardziej tygrys stoi tyłem do kamery, tym dalej w bok od piłki
	local prS = dirS:Cross(Y)
	local napor = if t < KON then 0 else 0.10 * sin(t * 23) + 0.22 * sin(t * 2.6) + 0.5 * exp(-7 * (t - KON))
	local RS = ps - dirS * (1.55 * s - napor * min(1, max(0, PCHA - t) * 4 + 0.2)) - prS * (bokS * s) + Y * (0.26 * s)
	if t < KON then
		local pb = L.P(r.p)
		local v = (L.P(lot(min(KON, t + 0.03))) - L.P(lot(max(U1, t - 0.03)))) * POZIOM
		local a = ku(kat(v), aS, gladko(LAD2 + 0.1, KON, t))
		a = ku(a - 0.62 * gladko(U1, U1 + 0.3, t), aS, gladko(LAD2 + 0.1, KON, t))
		local dir = wektor(a)
		local pr = dir:Cross(Y)
		local x = gladko(LAD2 + 0.2, KON - 0.02, t)
		local arc = max(0, r.p.Y - 1.3)
		local p = pb - dir * (1.46 * s) - pr * (0.86 * s)
		p = V3(p.X, max(1.02 * s, 1.0 * s + 0.72 * arc), p.Z)
		p = p:Lerp(pb - dir * (1.55 * s) - pr * (bokS * s) + Y * (0.26 * s), x)
		p = pb:Lerp(p, gladko(U1, U1 + 0.24, t))
		return p, a, s
	elseif t <= PCHA or not GOL then
		return RS, aS, s
	end
	-- gol: wypad za ciosem, odskok w lewą stronę kadru i obrót przodem do kamery
	local p = RS + dirS * (1.1 * gladko(PCHA - 0.06, PCHA + 0.08, t))
	local prK = fwK:Cross(Y)
	local wSieci = L.P(M.pilka(TE + 0.6)) - kam -- ląduje tak daleko w lewo, żeby nie zasłonić piłki leżącej w siatce
	local lewo = math.clamp(4.1 - wSieci:Dot(prK) / wSieci:Dot(fwK) * ((ps - kam) * POZIOM).Magnitude, 5.2, 8.4)
	local cel = ps * POZIOM - prK * lewo - fwK * 0.2 + Y * (0.80 * s)
	local x = wyjscie(udzial(CIOS2, STAJE, t), 2) -- od razu schodzi w bok, żeby odsłonić piłkę w siatce
	local a = ku(aS, kat(-fwK) + 0.52, gladko(CIOS2 + 0.02, STAJE + 0.05, t))
	if x > 0 then p = p:Lerp(cel, x) + Y * (1.5 * 4 * x * (1 - x)) end
	return p, a, s
end
function M:_tygrys(t, r)
	local rz = self.rz
	if t < U1 + 0.02 or t > ZNIKA + 1.2 then
		rz:schowaj()
		return
	end
	local tt = min(t, ZNIKA)
	local q = {}
	for i = 2, 12 do q[i] = klucze(RUCH, tt, i) end
	local p, a, s = self:_gdzie(tt, r)
	local boj = gladko(KON + 0.3, KON + 0.6, tt) * (1 - gladko(PCHA - 0.4, PCHA - 0.2, tt))
	local dl, dp = boj * drapie(tt, 1), boj * drapie(tt, 0)
	local cios1, cios2 = 0, 0
	if GOL then -- pierwszy cios lewą łapą, drugi prawą
		cios1 = gladko(PCHA - 0.32, PCHA - 0.08, t) * (1 - 2 * gladko(PCHA - 0.05, PCHA + 0.04, t)) * (1 - gladko(PCHA + 0.10, PCHA + 0.24, t))
		cios2 = gladko(PCHA - 0.02, CIOS2 - 0.05, t) * (1 - 2 * gladko(CIOS2 - 0.04, CIOS2 + 0.05, t)) * (1 - gladko(CIOS2 + 0.10, CIOS2 + 0.25, t))
	end
	local ryk = if GOL then gladko(STAJE + 0.2, STAJE + 0.34, t) * (1 - gladko(12.6, 12.85, t)) else 0
	local bieg = 1 - gladko(KON - 0.1, KON, tt)
	local function x_(k, y, z) return KAT(rad(k), rad(y or 0), rad(z or 0)) end
	local L1, P1, cios2p = dl + cios1, dp + cios2, max(0, cios2)
	local macha = 9 * sin(t * 4.2) + 5 * sin(t * 9.1 + 1)
	local pozy = {
		Zad = x_(q[3], 5 * bieg),
		Glowa = x_(q[4] + 2.5 * ryk * sin(t * 47) + 5 * (max(0, dl) + max(0, dp)), (18 * bieg - 8 * boj) + 7 * (dl - dp) - 14 * ryk, 6 * (dl - dp) + 3 * ryk * sin(t * 9)),
		Zuchwa = x_(-q[5] - 4 * sin(t * 15) * (boj + ryk) - 16 * (max(0, dl) + max(0, dp)), 0, 0),
		BarkL = x_(q[6] - 6 * bieg + 62 * max(0, L1) - 16 * max(0, -L1), 10 * boj, -10 * boj - 22 * max(0, L1) + 30 * max(0, -L1) - 12 * ryk),
		LapaL = x_(q[7] - 34 * max(0, L1) + 12 * max(0, -L1)),
		BarkP = x_(q[6] + 6 * bieg + 34 * boj + 34 * max(0, dp) + 62 * cios2p - 16 * max(0, -P1), -10 * boj, 10 * boj + 22 * max(0, P1) - 30 * max(0, -P1) + 12 * ryk),
		LapaP = x_(q[7] - 34 * max(0, P1) + 12 * max(0, -P1)),
		UdoL = x_(q[8] - 7 * bieg - 10 * boj), StopaL = x_(q[9]),
		UdoP = x_(q[8] + 7 * bieg + 12 * boj), StopaP = x_(q[9]),
		Ogon1 = x_(q[10], macha), Ogon2 = x_(q[11], 1.3 * macha), Ogon3 = x_(q[12], 1.6 * macha),
	}
	local cf = CF(p) * KAT(0, a, 0) * KAT(rad(q[2]), 0, rad(5 * (dl - dp)))
	L.naBoisku(function()
		if t <= ZNIKA then
			rz:ustaw(cf, s, pozy)
		else
			rz:ustaw(cf, s, pozy, true)
			Mix.rozpad(self.roj, if GOL then 44 else 48, self.bryla, t - ZNIKA, { zas = 3.4, zyc = if GOL then 0.75 else 0.85, bok = 0.62, spad = if GOL then 4 else 9, kier = Y * (if GOL then 3 else 1.0), odRazu = true, ziarno = 9, ton = { 3, 2, 4, 6, 3, 1, 3, 5 } })
		end
	end)
end

---------------------------------------------------------------- budowa
local OS = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału
local NI, NO = 9, 9 -- odłamków: rozchodzących się po ziemi i lecących za tygrysem
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc }, M)
	local function bryly(...)
		local t = {}
		for i, n in { ... } do
			local m = Mix.czesc(Dane, n):Clone()
			m.Name, m.Transparency, m.Parent = n, 1, dom
			t[i] = { m = m, b = m.Size, wl = false }
		end
		return t
	end
	local function iskry(n)
		local w = {}
		for i = 1, n do w[i] = "Iskra" .. (i % 3 + 1) end
		return bryly(table.unpack(w))
	end
	s.roj = Mix.roj(dom, 120, TONY, { obr = OS })
	s.rz = Mix.rzezba(dom, DaneT)
	s.bryla = setmetatable({ lista = {} }, { __index = s.rz }) -- ta sama rzeźba bez świecących części: w rozpadzie iskry lecą z całego tygrysa, a nie z oczu i pazurów
	for _, x in s.rz.lista do if x.nazwa:sub(-1) ~= "S" then table.insert(s.bryla.lista, x) end end
	s.gromy = bryly("Grom1", "Grom2", "Grom3", "Grom2")
	s.ziemia, s.slad = iskry(NI), iskry(NO)
	s.chmury = bryly("Chmura1", "Chmura2")
	s.ciecia = if GOL then bryly("Tnie1", "Tnie2", "Tnie3", "Tnij1", "Tnij2", "Tnij3") else {}
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- żółte światło na kotku i na obronie
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 214, 110), 15, 0, false, s.lampaZ
	s.lampa = l
	return s
end
local function poloz(k, skala, cf) -- cf już na boisku; skala: liczba albo Vector3; poniżej 0,02 znika
	local jest = (if type(skala) == "number" then skala else min(skala.X, skala.Y)) > 0.02
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
function M:schowaj()
	self.roj:schowaj()
	self.rz:schowaj()
	for _, g in { self.gromy, self.ziemia, self.slad, self.chmury, self.ciecia } do for _, k in g do poloz(k, 0) end end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- pioruny
-- część, chwila, ile trwa, miejsce (scena), wysokość, wielkość kostki. Rośnie z góry w dół, stoi i cienieje; nie miga.
local GROMY = {
	{ 2, 1.02, 0.95, B0 + F * 1.7 - R * 2.9, 8.2, 2.5 }, { 3, 1.50, 0.80, B0 + F * 2.2 + R * 2.7, 8.2, 2.5 }, -- pierwsze, po bokach kotka
	{ 1, PIORUN, 0.80, B0 + Y * 0.6, 7.8, 3.6 }, -- w piłkę
	{ 2, LAD1, 0.44, lot(LAD1) * POZIOM, 14, 3.6, true }, { 1, LAD2, 0.52, lot(LAD2) * POZIOM, 15, 4.0, true }, -- przy lądowaniach
	{ 4, KON, 0.60, PK + F * 0.2 + Y * 0.9, 13, 4.2 },
}
for _, g in if GOL then { -- wielki piorun za bramką i dwa mniejsze po bokach
	{ 1, TE + 0.02, 1.70, BRAMA * V3(2.4, 0, -5.2), 17, 7.4 }, { 2, TE + 0.16, 1.15, BRAMA * V3(-7.6, 0, -4.2), 15, 5.0 }, { 4, TE + 0.30, 1.20, BRAMA * V3(8.4, 0, -4.4), 15, 5.0 },
} else { -- obrona: prąd spływa z tygrysa w murawę (miejsce liczone od niego: wzdłuż, w bok)
	{ 2, PCHA + 0.01, 0.62, PK, 5.4, 2.6, odTygrysa = { 1.5, 1.5 } }, { 4, PCHA + 0.07, 0.62, PK, 4.8, 2.6, odTygrysa = { -0.6, -1.9 } }, { 3, PCHA + 0.13, 0.62, PK, 4.0, 2.3, odTygrysa = { -2.6, 1.2 } },
} do table.insert(GROMY, g) end
function M:_gromy(t)
	local kam = L.gdzieKamera()
	local zajete = {}
	for i, g in GROMY do
		local e = t - g[2]
		if e >= 0 and e < g[3] and not zajete[g[1]] then
			zajete[g[1]] = true
			local p
			if g.odTygrysa then
				local q, a = self:_gdzie(PCHA, { p = PK })
				p = q * POZIOM + wektor(a) * g.odTygrysa[1] + wektor(a):Cross(Y) * g.odTygrysa[2]
			else
				p = L.P(g[4])
			end
			if g[7] then -- za biegnącym tygrysem, żeby nie zasłonić ani jego, ani piłki
				local v = ((L.P(lot(g[2] + 0.05)) - L.P(lot(g[2] - 0.05))) * POZIOM).Unit
				p += v * 6 - v:Cross(Y) * 6.5
			end
			local x = e / g[3]
			local rosnie = min(1, (e + 0.02) / 0.06)
			local gr = g[6] * (1 + 0.55 * exp(-14 * e)) * (1 - gladko(0.45, 1, x)) ^ 0.8
			if gr < 0.16 * g[6] then gr = 0 end -- bez cienkiej nitki na koniec
			local ys = g[5] / 3.2 -- rzeźba ma 32 kostki po 0,1
			local kier = ((kam - p) * POZIOM).Unit
			poloz(self.gromy[g[1]], V3(gr, ys * rosnie, gr), CF(p + Y * (g[5] * (1 - rosnie))) * CFrame.lookAlong(ZERO, -kier) * KAT(0, (los(i, 5) - 0.5) * 0.5, 0))
		end
	end
	for i, k in self.gromy do if not zajete[i] then poloz(k, 0) end end
end
-- odłamki prądu rozbiegają się po murawie: chwila, środek, promień, wielkość, ile trwa
local ROZBLYSKI = {
	{ PIORUN, B0, 5.0, 2.5, 0.75 }, { U1, B0, 6.4, 2.4, 0.5 }, { LAD1, lot(LAD1), 5.6, 2.7, 0.50 }, { LAD2, lot(LAD2), 6.0, 2.9, 0.55 }, { KON, PK, 7.0, 3.2, 0.75 },
	{ if GOL then TE else PCHA + 0.06, if GOL then BRAMA * V3(0, 0, 2) else PK, if GOL then 8.4 else 7.0, 3.2, if GOL then 0.8 else 1.0 },
}
local function blaszka(p, d, kam) -- odłamek biegnie wzdłuż d, a płaską stroną patrzy w kamerę
	local z = -d.Unit
	local x = (kam - p):Cross(z)
	x = if x.Magnitude > 0.05 then x.Unit else z:Cross(Y).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end
function M:_ziemia(t)
	local kam = L.gdzieKamera()
	local z
	for _, x in ROZBLYSKI do if t >= x[1] and t < x[1] + x[5] then z = x end end
	for i, k in self.ziemia do
		if z then
			local x = (t - z[1]) / z[5]
			local a = (i + 0.5 * los(i, 7)) / NI * TAU
			local kier = V3(cos(a), 0, sin(a))
			local ro = z[3] * (0.65 + 0.35 * los(i, 9)) * mix(0.48, 1, wyjscie(x, 3))
			local w = z[4] * min(1, x * 9) * (1 - gladko(0.45, 1, x)) * (0.75 + 0.5 * los(i, 8))
			local p = L.P(V3(z[2].X, 0.08, z[2].Z))
			poloz(k, w, blaszka(p + kier * ro + Y * (0.32 * w), kier + Y * (0.45 + 0.6 * los(i, 6)), kam))
		else
			poloz(k, 0)
		end
	end
end
-- wyładowanie: łańcuszek kostek skacze z a do b; punkty w scenie
function M:_luk(a, b, id, t, n, bok, sila)
	if sila < 0.05 or (b - a).Magnitude < 0.3 then return end
	local pkt = L.zygzak(a, b, id, 0.42, t, 5)
	Mix.wstega(self.roj, n, function(x)
		local i = min(4, x * 5 // 1)
		return pkt[i]:Lerp(pkt[i + 1], x * 5 - i)
	end, bok * sila, function(_, i) return if i % 3 == 0 then 1 elseif i % 3 == 1 then 3 else 2 end)
end

---------------------------------------------------------------- jedna chwila
-- 1. ZAPOWIEDŹ: chmura zsuwa się z obu stron, dwa pioruny obok kotka, trzeci w piłkę; na murawie dwa kręgi
function M:_burza(t, r)
	for i, k in self.chmury do
		local st = if i == 1 then -1 else 1
		local w = sprezyscie(udzial(0.25 + 0.12 * i, 1.15 + 0.12 * i, t)) * (1 - gladko(U1 - 0.05, U1 + 0.22, t))
		if w > 0.02 then
			local bok = mix(9.5, 2.7, gladko(0.25, 1.35, t)) + 5 * gladko(U1 + 0.1, U1 + 0.8, t)
			local p = B0 + F * (2.2 + 0.7 * st) + R * (st * bok) + Y * (7.7 + 0.18 * sin(t * 1.7 + 2 * i) + 1.5 * gladko(U1, U1 + 0.7, t) + (if t > PIORUN then 0.5 * exp(-8 * (t - PIORUN)) else 0))
			poloz(k, V3(3.5 * w, 3.0 * w, 3.5 * w), L.W(CF(p) * OS))
		else
			poloz(k, 0)
		end
	end
	local roj = self.roj
	if t < U1 + 0.35 then
		for i, d in { { 0.95, 2.4, 20, 0.62 }, { 1.45, 3.9, 32, 0.64 } } do -- kręgi: rosną od pierwszych piorunów, piorun w piłkę je rozpycha
			local w = sprezyscie(udzial(d[1], d[1] + 0.5, t)) * (1 - gladko(U1, U1 + 0.3, t))
			if w > 0.02 then
				local ro = d[2] * mix(0.4, 1, w) * (1 + 0.16 * exp(-6 * abs(t - PIORUN - 0.08))) + 2.5 * gladko(U1, U1 + 0.3, t)
				Mix.pierscien(roj, d[3], CF(B0.X, 0.14, B0.Z) * OS, ro, V3(1, 0.42, 1) * (d[4] * w * (1 + 0.06 * sin(5 * t + i))), function(_, j) return if j % 4 == 0 then 2 elseif j % 4 == 3 then 4 else 3 end, { kat = 3, faza = 0.35 * t * (if i == 1 then 1 else -1) })
			end
		end
	end
	Mix.wybuch(roj, 14, B0 + Y * 0.4, t - PIORUN, { zas = 3.6, zyc = 0.7, bok = 0.34, spad = 9, ziarno = 22, kier = Y * 2.4, ton = { 1, 3, 2, 4 } })
	-- prąd z ziemi biegnie do piłki, zanim uderzy piorun, i skacze z piłki na boki tuż po nim
	for i = 1, 3 do
		local x = (t - 1.25 - 0.27 * i) / 0.42
		if x > 0 and x < 1 then
			local a = i * 2.2 + 0.6
			self:_luk(V3(B0.X + cos(a) * 2.6, 0.2, B0.Z + sin(a) * 2.6), r.p + Y * 0.5, 20 + i, t, 7, 0.26, sin(pi * x))
		end
		local e = t - PIORUN - 0.06 - 0.24 * (i - 1)
		if e > 0 and e < 0.34 then
			local a = i * 2.5 + 1.1
			self:_luk(r.p, V3(B0.X + cos(a) * 2.7, 0.15, B0.Z + sin(a) * 2.7), 30 + i, t, 7, 0.28, sin(pi * e / 0.34))
		end
	end
end

-- 2. ŚLAD ZA TYGRYSEM: schodkowe odłamki błyskawic zostają w powietrzu i maleją, z łap sypią się iskry
function M:_slad(t, r)
	local roj = self.roj
	local sila = gladko(U1 + 0.16, U1 + 0.36, t) * (1 - gladko(KON - 0.22, KON - 0.02, t))
	local kam = L.gdzieKamera()
	local p, a, s
	if sila > 0 then p, a, s = self:_gdzie(t, r) end
	for i, k in self.slad do
		if sila > 0 then -- trzy pasma: lewy bok, grzbiet i prawy bok za zadem; odłamki spływają do tyłu i maleją
			local f = t * 1.9 + i / NO
			local x, nr = f % 1, i + NO * math.floor(f)
			local l, m = los(nr, 31), los(nr, 32)
			local dir = wektor(a)
			local pr = dir:Cross(Y)
			local pas = i % 3
			local bok = if pas == 0 then -1.0 - 0.7 * l elseif pas == 1 then 0.5 * (l - 0.5) else 0.75 + 0.5 * l
			local gora = if pas == 1 then 0.95 + 0.4 * m else -0.35 + 0.8 * m
			local tyl = (if pas == 2 then 1.9 else 0.3) + 2.0 * x
			poloz(k, sila * (if pas == 2 then 2.2 else 2.9) * (0.65 + 0.5 * m) * min(1, x * 6) * (1 - gladko(0.4, 1, x)), blaszka(p + (pr * bok + Y * gora - dir * tyl) * s, dir + Y * (0.35 * (0.5 - x)) + pr * (0.25 * bok * -1), kam))
		else
			poloz(k, 0)
		end
	end
	if t > U1 and t < KON + 0.7 then
		for i = 1, 10 do
			local a, b, c = los(i, 101), los(i, 102), los(i, 103)
			local t0 = U1 + 0.06 + (KON - U1 - 0.08) * (i - 0.5) / 10
			local x = (t - t0) / (0.45 + 0.3 * b)
			if x > 0 and x < 1 then
				local q = lot(t0) + (R * (a - 0.7) * 2.4 + Y * (c - 0.3) - F * 0.6) * (2.4 * wyjscie(x, 2)) - Y * (3 * x * x)
				roj:grupa(q)
				roj:kostka(if q.Y < 0.2 then V3(q.X, 0.2, q.Z) else q, 0.40 * min(1, x * 8) * (1 - gladko(0.4, 1, x)), 1 + i % 4)
			end
		end
	end
end

-- 3. SIŁOWANIE: wyładowania skaczą z tygrysa na łapy obrony, przy każdym drapnięciu sypią się iskry
function M:_walka(t, r)
	if t < KON or t > PCHA then return end
	local roj = self.roj
	local lapy, tu = Obr.lapy(t), Obr.tulow(t)
	local cele = { lapy[1].Position, lapy[2].Position, tu.Position + (PK - tu.Position) * 0.25 }
	for i = 1, 2 do -- dwa naraz, każde w swoim rytmie
		local okres = 1.10
		local q = (t - KON - 0.15) / okres + i / 2
		local nr, x = q // 1, q % 1
		if q > 0.5 and x < 0.62 then
			local a, b = los(nr, 60 + i), los(nr, 62 + i)
			local cel = cele[(nr + i) % 3 // 1 + 1]
			local skad = PK + BZ * (0.6 + a) + Y * (1.0 + 1.4 * b) - BRAMA.XVector * (1.5 * a)
			self:_luk(skad, cel + (PK - cel).Unit * 0.4, 40 + nr * 2 + i, t, 9, 0.34, sin(pi * x / 0.62) ^ 0.5)
		end
	end
	for j = 0, DRAPN - 1 do
		local e = t - DRAP0 - j * OKRES
		if e > 0 and e < 0.75 then
			Mix.wybuch(roj, 7, PK + Y * 0.8 - BZ * 0.4, e, { zas = 2.2, zyc = 0.6, bok = 0.34, spad = 5, ziarno = 70 + j, kier = Y * 1.2, ton = { 1, 3, 2, 4 } })
		end
	end
	Mix.aura(roj, 5, PK, 1.75, 1.3 * t, 0.26, 2, gladko(KON + 0.3, KON + 0.8, t))
end

-- 4. GOL: dwa razy po trzy schodkowe cięcia, przodem do kamery
function M:_ciecia(t)
	local kam = L.gdzieKamera()
	for i, k in self.ciecia do
		local drugi = i > 3
		local nr = (i - 1) % 3 - 1 -- −1, 0, 1
		local e = t - (if drugi then CIOS2 else PCHA) - 0.030 * (nr + 1) + 0.03
		if e > 0 and e < 0.40 then
			local st = if drugi then -1 else 1
			local srodek = L.P(M.pilka(if drugi then CIOS2 + 0.16 else PCHA + 0.08)) -- piłka zostaje widoczna w szparze między cięciami
			local kuK = (kam - srodek).Unit
			local obr = CFrame.lookAlong(ZERO, -kuK)
			local sk = 3.4
			local dl = ({ 2.6, 3.2, 2.5 })[nr + 2]
			local X, Yg = obr.XVector * st, obr.YVector
			local a = srodek + kuK * ((if drugi then 5.6 else 3.4) + 0.2 * i) + (X * 0.68 + Yg * 0.74) * (2.9 * (nr + (if drugi then 0.5 else -0.5))) -- środek cięcia; następne obok, w poprzek
			local wx, wy = 0.74 * dl * sk, 0.68 * dl * sk
			local p0, p1 = a - X * (wx / 2) + Yg * (wy / 2), a + X * (wx / 2) - Yg * (wy / 2)
			local rosnie, gasnie = wyjscie(min(1, e / 0.11), 2), gladko(0.15, 0.40, e)
			local w = max(0.15, rosnie) * (1 - gasnie)
			-- rośnie od początku ciosu, znika ku jego końcowi
			poloz(k, sk * w, CF(if gasnie > 0 then p1 - (p1 - p0) * (1 - gasnie) else p0) * obr)
		else
			poloz(k, 0)
		end
	end
end
-- płytki iskier: po golu wylatują znad bramki i spadają rzędami jak dachówki
function M:_plytki(t)
	if not GOL or t < TE or t > 13.6 then return end
	local roj = self.roj
	for i = 1, 30 do
		local rz, kol = (i - 1) // 10, (i - 1) % 10
		local a, b = los(i, 91), los(i, 92)
		local e = t - TE - 0.05 - 0.13 * rz - 0.02 * abs(kol - 4.5)
		local zyc = 1.55 + 0.3 * a
		if e > 0 and e < zyc then
			local x = (kol - 4.5) / 4.5
			local p = BRAMA * V3(1.5 * x + (6.4 + 1.6 * rz) * x * wyjscie(min(1, e / 1.1), 2), 5.5 + (9.5 - 1.2 * rz + 2 * a) * e - 6.6 * e * e, 0.6 + (2.4 + 2 * b) * e)
			local w = min(1, e * 14) * (1 - gladko(0.7 * zyc, zyc, e))
			roj:grupa(p, KAT(0, 0.6 * x, 0) * KAT(0.55 + 0.5 * sin(5 * e + 6 * a), 0, -0.5 * x + 0.4 * sin(4 * e + 5 * b)))
			roj:kostka(if p.Y < 0.15 then V3(p.X, 0.15, p.Z) else p, V3(0.86, 0.24, 0.62) * max(0.04, w), ({ 3, 2, 4, 3, 1 })[(i + rz) % 5 + 1])
		end
	end
end
-- 5. OBRONA: prąd spływa z tygrysa do ziemi i rozchodzi się w kręgach
function M:_uziemienie(t)
	if GOL or t < PCHA or t > PCHA + 1.5 then return end
	local e = t - PCHA
	local p, a, s = self:_gdzie(PCHA, { p = PK })
	local dir = wektor(a)
	for i = 1, 2 do -- drobne iskry obok trzech gromów: z barków prosto w murawę
		local x = (e - 0.03 * i) / 0.55
		if x > 0 and x < 1 then
			local q = p - dir * (0.9 * (i - 2)) + dir:Cross(Y) * (if i % 2 == 0 then 1.2 else -1.2)
			local dol = V3(q.X, 0.15, q.Z) + (q - p) * POZIOM * 0.8
			self:_luk(q:Lerp(dol, gladko(0.25, 1, x)), dol, 80 + i, t, 7, 0.42, min(1, x * 8) * (1 - gladko(0.6, 1, x)))
		end
	end
	for i = 0, 1 do
		local x = (e - 0.10 - 0.16 * i) / 0.8
		if x > 0 and x < 1 then
			Mix.pierscien(self.roj, 20, CF(p.X, 0.14, p.Z), mix(0.8, 5.4 + 1.6 * i, wyjscie(x, 2)), 0.44 * min(1, x * 8) * (1 - gladko(0.5, 1, x)), function(_, j) return if j % 3 == 0 then 2 else 3 end, { kat = 3, faza = 0.4 * i })
		end
	end
end

local UDERZENIA = { -- chwila, miejsce, oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.4, 12, F * 4 + Y * 2 },
	{ KON, PK, BZ + Y * 0.25, 5.4, 20, BZ * 2.2 + Y * 1.2 },
	{ if GOL then TE else 99, T, BZ + Y * 0.15, 6.0, 12, BZ * 3.5 + Y },
}
function M:ustaw(t, r)
	local d2 = t - TE
	local gol = GOL and d2 >= 0
	local br, roj = self.sc.bramka, self.roj
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.75 * gladko(0, 0.10, d2) * (1 - gladko(1.0, 2.2, d2)) else 0, TONY[2]) -- naelektryzowana bramka
	roj:zacznij()
	self:_burza(t, r)
	self:_tygrys(t, r)
	self:_gromy(t)
	self:_ziemia(t)
	self:_slad(t, r)
	self:_walka(t, r)
	if GOL then self:_ciecia(t) end
	self:_plytki(t)
	self:_uziemienie(t)
	for i, z in { LAD1, LAD2, U1 } do -- lądowania i wyskok tygrysa z piłki: niski krąg i rozprysk murawy w iskrach
		local x = (t - z) / 0.5
		if x > 0 and x < 1 then
			local p = lot(z)
			Mix.pierscien(roj, 18, CF(p.X, 0.2, p.Z) * OS, mix(0.8, 4.0 + 0.6 * i, wyjscie(x, 3)), 0.66 * (1 - gladko(0.35, 1, x)), function(_, j) return 2 + j % 3 end, { kat = 4 })
		end
	end
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.3 then
			local x = e / 0.5
			if x < 1 then
				Mix.pierscien(roj, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.66 * (1 - gladko(0.35, 1, x)), function(_, j) return 2 + j % 3 end, { kat = 4 })
			end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.85, bok = 0.46, kier = z[6], ziarno = i, ton = { 1, 3, 2, 4, 3, 5 } })
		end
	end
	-- (gol) piłka wraca zygzakiem i zostawia za sobą schodkową nitkę prądu
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(V3(p.X, 0.6 * p.Y, p.Z), 0.42 * (1 - i / 15), 2 + i % 3)
			end
		end
	end
	-- piłka naładowana: żółty odcień i krążące kostki
	local prad = if t < U1 then 0.35 * gladko(1.2, 1.7, t) + 0.65 * gladko(PIORUN, PIORUN + 0.06, t) elseif GOL then mix(1, 0.35, gladko(11.9, 13.1, t)) * (1 - gladko(WRACA, 15.5, t)) else 1 - gladko(PCHA, PCHA + 0.3, t)
	Mix.barwa(self.sc.pilka.m, Color3.new(1, 1, 1):Lerp(RGB(255, 236, 140), prad))
	if t < KON then Mix.aura(roj, 6, r.p, 1.6, 1.6 * t, 0.27, function(_, i) return if i % 2 == 0 then 1 else 3 end, prad * gladko(PIORUN, PIORUN + 0.1, t) * (1 - gladko(KON - 0.2, KON, t))) end
	roj:skoncz()
	local lz = L.P(r.p + V3(0, 1.0, 1.4))
	local jest = gladko(U1 + 0.1, U1 + 0.4, t) * (1 - gladko(ZNIKA, ZNIKA + 0.3, t))
	if jest > 0 then -- tygrys jest zwykłą bryłą, więc oświetla go lampa: od strony kamery, trochę z góry
		local q = self:_gdzie(min(t, ZNIKA), r)
		lz = lz:Lerp(q + (L.gdzieKamera() - q).Unit * 6 + Y * 2.5, jest)
	end
	self.lampaZ.CFrame = CF(lz)
	local bs = 0
	for _, z in { { PIORUN, 1.6 }, { U1, 1.5 }, { KON, 1.4 }, { if GOL then TE else 99, 1.6 } } do
		local e = t - z[1]
		if e > -0.03 and e < 1 then bs = max(bs, z[2] * min(1, (e + 0.03) * 24) * exp(-6 * max(0, e))) end
	end
	self.lampa.Brightness = mix(0.8 * prad, 1.1, jest) + bs
end

function M:sila(t)
	-- pełna 1 tylko przez ok. 0,1 s przy piorunie i przy golu; poza tym najwyżej 0,45, żeby poświata nie zjadła rysunku tygrysa
	local s = 0.12 * gladko(PIORUN, PIORUN + 0.1, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { PIORUN, 1, 8 }, { U1, 0.4, 7 }, { KON, 0.45, 6 }, { PCHA, 0.35, 6 }, { if GOL then TE else 99, 1, 8 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
