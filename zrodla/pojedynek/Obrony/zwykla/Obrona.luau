--!native
--!optimize 2
-- BRAMKARZ BEZ SKILLA: broni samymi rękawicami (Bramkarz.luau). Tu są tylko kostki kurzu i trawy spod nóg, pierścień przy klaśnięciu i odpowiedzi dla strzału:
--   pilka(t, bramkarz) od SM do WRACA (obrona), lapy(t), nadgarstki(t), tulow(t), BRYLA — wszystko liczone z tej samej pozy, którą widać.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local gladko, udzial, wyjscie, los = L.gladko, L.udzial, L.wyjscie, L.los
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, max, min, exp, pi = math.sin, math.cos, math.max, math.min, math.exp, math.pi
local TAU, Y = 2 * pi, Vector3.yAxis
local M = {}
M.__index = M

local GOL, SZYBKO = Czas.GOL, Czas.SZYBKO
local KL, KON, WRACA = Czas.KL, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local BRAMA, PK = U.BRAMA, U.PK
local TONY = { RGB(255, 252, 244), RGB(255, 226, 184), RGB(120, 206, 84), RGB(66, 150, 70), RGB(120, 204, 255) }
local BIEL, KREM, TRAWA, CIEMNA, BLEKIT = 1, 2, 3, 4, 5 -- numery tonów roju
local PAD = if SZYBKO then (if GOL then 2.76 else 2.72) else (if GOL then 11.48 else 12.10) -- bramkarz uderza o murawę
local kot -- bramkarz tej pary; strzał pyta o jego łapy przez funkcje modułu

---------------------------------------------------------------- odpowiedzi dla strzału
local function dlon(R, n) return R[n .. "Hand"] * V3(0, -0.24 * kot.k, 0) end
function M.lapy(t) -- prawa i lewa rękawica: +Y ku palcom, +Z ku piłce
	local R = kot:_poza(t)
	local w = {}
	local srodek = (dlon(R, "Right") + dlon(R, "Left")) / 2
	local ku = if t <= PCHA then PK - srodek else BRAMA.ZVector
	for i, n in { "Right", "Left" } do
		local p, y = dlon(R, n), -R[n .. "Hand"].YVector
		local z = ku - y * ku:Dot(y)
		z = if z.Magnitude > 0.05 then z.Unit else R[n .. "Hand"].ZVector
		w[i] = CFrame.fromMatrix(p, y:Cross(z), y, z)
	end
	return w
end
function M.nadgarstki(t) -- przedramiona
	local R = kot:_poza(t)
	local w = {}
	for i, n in { "Right", "Left" } do
		local a, b = R[n .. "LowerArm"].Position, dlon(R, n)
		local y = (b - a).Unit
		local x = BRAMA.XVector - y * BRAMA.XVector:Dot(y)
		x = if x.Magnitude > 0.05 then x.Unit else R[n .. "LowerArm"].XVector
		w[i] = { cf = CFrame.fromMatrix((a + b) / 2, x, y), bok = 0.46, dl = max(1.1, (b - a).Magnitude) }
	end
	return w
end
function M.tulow(t) return kot:_poza(t).LowerTorso * CF(0, 1.35, 0) end
M.BRYLA = V3(3.9, 5.2, 2.9) -- cały kotek: tyle owija strzał, który zaciska się na obronie
M.WSTRZASY = { { PAD, 0.08 } }

---------------------------------------------------------------- piłka po obronie: cały czas w rękawicach, potem wyrzut do strzelca
local rece, rzut -- gdzie są rękawice, gdy obrona przejmuje piłkę i gdy ją wyrzuca
function M.pilka(t, bramkarz)
	kot = kot or bramkarz
	if t < Czas.RZUT then
		rece = rece or bramkarz:pilka(PCHA)
		return bramkarz:pilka(t) + (PK - rece) * (1 - gladko(PCHA, Czas.LAP, t))
	end
	rzut = rzut or bramkarz:pilka(Czas.RZUT)
	local C = V3(U.B0.X, U.RP, U.B0.Z)
	local x = udzial(Czas.RZUT, WRACA, t)
	return rzut:Lerp(C, x) + Y * (4.6 * x * (1 - x) * (1 - 0.15 * x))
end

---------------------------------------------------------------- kurz spod nóg i spod padającego kotka
local PYL = {} -- { chwila, miejsce, prędkość, wielkość, życie, barwa }
do
	local ziarno = 40
	local function pyl(ile, t0, p, v, rozrzut, w, zyje)
		for i = 1, ile do
			ziarno += 1
			local a, b, c = los(ziarno, 1.3), los(ziarno, 2.7), los(ziarno, 4.1)
			local f = a * TAU
			table.insert(PYL, { t0 + 0.05 * b, BRAMA * (p + V3(cos(f), 0.2 * c, sin(f)) * (0.3 * w)), BRAMA:VectorToWorldSpace(v + V3(cos(f) * rozrzut, (0.3 + 0.6 * b) * rozrzut, sin(f) * rozrzut)), w * (0.65 + 0.6 * c), zyje * (0.75 + 0.5 * b), if i % 3 == 0 then (if i % 2 == 0 then TRAWA else CIEMNA) elseif c > 0.5 then KREM else BIEL })
		end
	end
	if SZYBKO then
		pyl(7, 1.98, V3(1.2, 0.15, 1.5), V3(2.5, 0, 0), 2.4, 0.49, 0.55) -- wybicie
		pyl(10, PAD, V3(if GOL then -2.6 else -2.2, 0.15, 2.0), V3(-2.2, 0, 1), 3.4, 0.60, 0.62) -- upadek
	else
		pyl(5, 4.70, V3(2.4, 0.12, 3.3), V3(0.8, 0, -1.6), 1.6, 0.38, 0.50)
		pyl(6, KON + 0.02, V3(2.5, 0.12, 3.3), V3(1.4, 0, -2.2), 2.0, 0.45, 0.55) -- piłka wpycha go w murawę
		if GOL then
			pyl(10, PAD, V3(4.7, 0.15, 3.0), V3(1.8, 0, -0.5), 3.2, 0.60, 0.62)
		else
			pyl(7, 11.34, V3(2.0, 0.15, 3.4), V3(2.4, 0, 0), 2.4, 0.49, 0.55)
			pyl(10, PAD, V3(-2.0, 0.15, 2.7), V3(-2.4, 0, 0.6), 3.4, 0.60, 0.62)
		end
	end
end
local ILE_NOG = if SZYBKO then 0 else 6 -- w siłowaniu kurz sypie się spod stóp
local function pylek(i, t)
	if i <= #PYL then
		local x = PYL[i]
		local d = t - x[1]
		if d <= 0 or d >= x[5] then return nil end
		local s = d / x[5]
		return x[2] + x[3] * ((1 - exp(-5 * d)) / 5) + Y * (0.35 * d), x[4] * gladko(-0.05, 0.22, s) * (1 - gladko(0.35, 1, s)), x[6]
	end
	i -= #PYL
	local okres = 0.70 + 0.16 * los(i, 6.1)
	local fz = (t - KON - 0.2) / okres + i / ILE_NOG
	local obieg, s = math.floor(fz), fz % 1
	local pocz = t - s * okres
	if pocz < KON + 0.15 or pocz > PCHA - 0.1 then return nil end
	local a, b = los(i, obieg + 0.5), los(i, obieg + 2.5)
	local p = if i % 2 == 0 then V3(1.75, 0.10, 3.1) else V3(3.2, 0.10, 3.5)
	local d = s * okres
	return BRAMA * (p + V3(0.8 + 1.8 * a, 0.5 + 0.8 * b, -1.8 - 1.4 * b) * ((1 - exp(-3 * d)) / 3)), 0.40 * gladko(0, 0.2, s) * (1 - gladko(0.35, 1, s)), if i % 3 == 0 then BIEL else KREM
end

function M.nowy(dom, sc)
	kot = sc.bramkarz
	return setmetatable({ sc = sc, roj = Mix.roj(dom, #PYL + ILE_NOG + 12, TONY, { obr = BRAMA.Rotation }) }, M)
end
function M:schowaj() self.roj:schowaj() end
function M:ustaw(t)
	local roj = self.roj
	roj:zacznij()
	for i = 1, #PYL + ILE_NOG do
		local p, w, ton = pylek(i, t)
		if p and w > 0.03 then
			roj:grupa(p)
			roj:kostka(V3(p.X, max(p.Y, 0.5 * w), p.Z), w, ton)
		end
	end
	local x = (t - KL) / 0.42 -- klaśnięcie rękawic
	if x > 0 and x < 1 then
		Mix.pierscien(roj, 12, BRAMA * CF(2.0, 2.4, 3.0) * CFrame.Angles(pi / 2, 0, 0), 0.6 + 1.5 * wyjscie(x, 3), 0.34 * gladko(0, 0.12, x) * (1 - gladko(0.35, 1, x)), function(_, i) return if i % 2 == 0 then BIEL else BLEKIT end, { kat = 4 })
	end
	roj:skoncz()
end
function M:sila(t)
	local d = t - KL
	return if d < 0 then 0 else 0.2 * exp(-d * 7)
end
return M
