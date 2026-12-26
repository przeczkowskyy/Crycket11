--!native
--!optimize 2
-- Robot Mecha Meow (DaneMecha.luau: modele/skille/mech.py): gdzie stoi, jak się składa i jak się rusza. Wszystko liczy się NA BOISKU i zależy tylko od t.
-- Poza to klucze: tułów, głowa oraz miejsca pięści i stóp; łokcie i kolana liczy odwrotna kinematyka, więc stopy stoją na murawie, a pięść naprawdę dotyka piłki.
--   Mech.miejsce(G)       liczy drogę dla miejsca gracza (woła Strzal.miejsce)
--   Mech.STR              w którą stronę ekranu biegnie akcja: 1 w prawo, −1 w lewo; klucze są zapisane dla „bliższej” i „dalszej” od kamery strony i same się odbijają
--   Mech.grunt(t)         miejsce robota na murawie (przód −Z), wysokość lotu
--   Mech.tulow(t)         pas robota; Mech.kokpit(t): podłoga kabiny, na której stoi kotek
--   Mech.pilka(x)         droga piłki na boisku, x = 0 pod nogą, 1 w obronie
--   Mech.scena(p)         punkt na boisku → punkt sceny (odwrotność Klocki.P)
--   m:ustaw(t)            rysuje; m.R[część] = CFrame
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneMecha)
local gladko, udzial, wyjscie, mix, klucze, los = L.gladko, L.udzial, L.wyjscie, L.mix, L.klucze, L.los
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local P = {}
P.__index = P
local K = 0.34 -- bok kostki modelu
local GOL, U1, KON, BOJ = Czas.GOL, Czas.U1, Czas.KON, Czas.BOJ
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local BRAMA, PK, B0, F, RP = U.BRAMA, U.PK, U.B0, U.F, U.RP
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local KOSTKA = 3 * K -- wysokość kostki stopy nad podeszwą
local UDO, GOLEN, RAMIE, PIESC = 8 * K, 6 * K, 9 * K, 11.5 * K
local POL = 1.95 -- od środka pięści do kłykci
P.K, P.PIESC = K, POL
-- chwile
P.WYSUW, P.KABINA = 0.50, 0.92 -- kabina wyrasta spod ziemi wokół kotka
P.KLIK = { NogaB = 1.16, NogaD = 1.38, RekaB = 1.66, RekaD = 1.90, Glowa = 2.26 } -- B: bliżej kamery, D: dalej
P.START, P.CIOS, P.LADUJE = 3.46, 4.62, 4.88 -- odpala dysze, dogania piłkę i wali w nią pięścią, ląduje
P.PCHNIECIA = { BOJ + 0.55, BOJ + 1.52, BOJ + 2.45 }
P.SKOK0, P.SKOK1 = TE + 0.06, TE + 0.52 -- (gol) skok na miejsce triumfu
P.ROZPAD = PCHA + 0.08 -- (obrona) części odlatują
P.CZAPA = PCHA + 1.02 -- (obrona) głowa spada z powrotem na kabinę
P.JEDZIE = PCHA + 2.05 -- (obrona) kabina kica do domu
P.WYSIADA = Czas.WRACA - 0.15
P.ZNIKA = if GOL then 13.65 else P.WYSIADA

---------------------------------------------------------------- przełożenie sceny na boisko i z powrotem (te same wzory co w init.luau i Klocki.luau)
local A, DLP
local function waga(p)
	local x = math.clamp(((p - B0):Dot(F) / DLP - 0.16) / 0.70, 0, 1)
	return x * x * (3 - 2 * x)
end
function P.scena(q)
	if not A then return q end
	local a, b, p = 0, 1, q
	local X0, Z0, O0 = A.XVector, A.ZVector, A.Position
	for _ = 1, 16 do
		local s = (a + b) / 2
		local xx, xz, zx, zz = mix(X0.X, 1, s), mix(X0.Z, 0, s), mix(Z0.X, 0, s), mix(Z0.Z, 1, s)
		local dx, dz = q.X - O0.X * (1 - s), q.Z - O0.Z * (1 - s)
		local wyz = xx * zz - zx * xz
		if abs(wyz) < 0.02 then wyz = 0.02 end
		p = V3((dx * zz - zx * dz) / wyz, q.Y, (xx * dz - dx * xz) / wyz)
		if waga(p) > s then a = s else b = s end
	end
	return p
end

---------------------------------------------------------------- droga: od miejsca strzelca pod obronę
local R0 = 8.6 -- jak daleko od piłki stoi w siłowaniu
local DOM, D, H, KP, K0, FIN, VIS, DL, KAM
local function krzywa(a, b, c, d, x)
	local y = 1 - x
	return a * (y * y * y) + b * (3 * y * y * x) + c * (3 * y * x * x) + d * (x * x * x)
end
local function licz(Bp, d, fi, dom)
	local str = if fi <= 0.08 then 1 else -1
	KAM = str * math.clamp(str * fi + 0.68, 0.15, 0.55) -- z której strony bramki stoi kamera (w radianach od osi)
	local th = KAM - str * 1.32 -- z której strony robot naciera
	DOM, D, H, KP = dom, d, -(BZ * cos(th) + BX * sin(th)), PK * POZIOM
	K0 = KP - H * R0
	DL = (KP - Bp).Magnitude
	local kam = BZ * cos(KAM) + BX * sin(KAM) -- w stronę kamery
	local prawo = -kam:Cross(Y) -- w prawo na ekranie
	local srodek = BRAMA.Position * POZIOM
	FIN = CFrame.lookAlong(srodek + kam * 6.0 + prawo * 6.6, (kam - prawo * 0.22).Unit)
	VIS = KP + kam * 0.6 - prawo * (str * 9.6)
	P.DL, P.KP = DL, KP
	P.STR, P.KAMERA, P.D, P.H, P.B, P.DOM, P.KAM, P.PRAWO, P.FIN, P.VIS = str, KAM, d, H, Bp, dom, kam, prawo, FIN, VIS
	P._roz, P._roz0 = nil, nil
end
function P.miejsce(G)
	local O = U.O
	local k = ((PK - G) * POZIOM).Unit -- to samo przesunięcie, które liczy Atak:naBoisku
	for _ = 1, 3 do
		A = CF(G) * (CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse()) * CF(-O)
		k = ((PK - A * B0) * POZIOM).Unit
	end
	DLP = (PK - B0):Dot(F)
	licz(A * B0 * POZIOM, k, math.atan2(-k:Dot(BX), -k:Dot(BZ)), A * O * POZIOM - k * 4.6)
end
do -- zanim gra poda miejsce: scena sama w sobie
	local d = ((PK - B0) * POZIOM).Unit
	licz(B0 * POZIOM, d, math.atan2(-d:Dot(BX), -d:Dot(BZ)), (B0 - d * 4.6) * POZIOM)
end
function P.pilka(x) -- piłka leci tym samym łukiem co robot
	local p = krzywa(P.B, P.B + D * (0.36 * DL), KP - H * (0.36 * DL), KP, x)
	return p + Y * (mix(RP, PK.Y, x) + 3.4 * 4 * x * (1 - x) * (1 - 0.35 * x))
end

---------------------------------------------------------------- klucze pozy
-- czas, do przodu, wysokość pasa, skręt ku kamerze, pochylenie do przodu, przechył, głowa: skręt, pochylenie, szczęka
local ST = 6.25 -- wysokość pasa, gdy stoi prosto
local CIALO = {
	{ 0.00, 0, -8.6, 26, 0, 0, 0, 0, 0 },
	{ 0.50, 0, -8.6, 26, 0, 0, 0, 0, 0 },
	{ 0.80, 0, 0.9, 26, 0, 0, 0, 0, 0 },
	{ 0.92, 0, 0.3, 26, 0, 0, 0, 0, 0 }, -- kabina: klik
	{ 1.08, 0, 6.9, 28, 0, 0, 0, 0, 0 }, -- podnosi ją słup światła
	{ 1.18, 0, 6.4, 28, 0, 0, 0, 0, 0 },
	{ 2.18, 0, 6.4, 30, 0, 0, 0, 0, 0 },
	{ 2.27, 0, 5.2, 30, 5, 0, 0, 14, 0 }, -- głowa siada z trzaskiem
	{ 2.40, 0, 6.4, 30, -7, 0, 0, 3, 34 }, -- ryk
	{ 2.58, 0, 6.3, 28, -7, 0, 0, 3, 30 },
	{ 2.76, -0.5, 5.7, 20, 6, 0, 0, 2, 0 },
	{ 2.96, -1.3, 5.4, 12, 8, -5, 0, 4, 0 }, -- zamach: ciężar na tylnej nodze
	{ 3.02, -1.3, 5.5, 14, 3, -5, 0, 6, 0 },
	{ 3.10, -1.0, 5.8, 26, -14, 4, -16, 16, 10 }, -- kopnięcie
	{ 3.24, -0.2, 6.2, 46, -24, 8, -30, 22, 24 },
	{ 3.36, 0.4, 5.6, 30, -4, 4, -20, 4, 10 },
	{ 3.45, 0.8, 4.7, 16, 26, 0, -10, -16, 0 }, -- przysiad i start
	{ 3.58, 0.8, 6.0, 20, 30, 0, -10, -26, 0 },
	{ 3.86, 0, 6.0, 46, 56, 0, -20, -40, 0 },
	{ 4.30, 0, 6.0, 26, 50, -6, -10, -34, 0 }, -- pięść cofnięta
	{ 4.46, 0, 6.0, 20, 46, -8, -6, -30, 0 },
	{ 4.62, 0, 5.8, 62, 40, 6, -40, -14, 22 }, -- cios
	{ 4.88, 0, 4.6, 62, 28, 4, -42, -4, 12 },
	{ 5.00, 0, 4.4, 62, 26, 4, -42, 0, 0 },
	{ 5.10, -0.3, 4.9, 54, 12, 0, -36, 8, 20 },
	{ 5.36, 0, 4.5, 60, 24, 3, -42, 0, 6 },
	{ 5.70, 0, 4.5, 60, 22, 3, -40, 0, 0 },
}
for _, s in P.PCHNIECIA do
	table.insert(CIALO, { s - 0.40, -0.5, 5.0, 50, 13, 0, -34, 2, 0 })
	table.insert(CIALO, { s - 0.02, 0.5, 4.2, 66, 28, 4, -44, -2, 20 })
end
for _, w in if GOL then {
	{ 10.28, 0, 4.6, 58, 20, 2, -40, 0, 0 },
	{ 10.62, -1.6, 5.6, 22, -12, -8, -14, 4, 0 }, -- odchyla się, pięść wysoko z tyłu …
	{ 10.80, -1.8, 5.7, 16, -16, -8, -10, 6, 8 },
	{ 10.93, 0.8, 4.4, 64, 30, 6, -42, 0, 30 }, -- … i łup
	{ 11.10, 2.6, 4.2, 72, 34, 6, -46, -4, 30 },
	{ 11.32, 3.0, 4.6, 64, 24, 4, -40, 0, 12 },
	{ 11.40, 3.0, 4.4, 20, 20, 0, 0, 0, 0 },
	{ 11.60, 3.0, 6.0, 0, -4, 0, 0, 0, 0 },
	{ 11.84, 3.0, 6.2, 0, 0, 0, 0, 0, 0 }, -- ląduje (przysiad dokłada LADOWANIE)
	{ 12.00, 3.0, 6.3, 0, -9, 0, 0, -10, 34 }, -- ryk zwycięstwa
	{ 12.36, 3.0, 6.3, 4, -8, 0, 0, -8, 30 },
	{ 12.60, 3.0, 6.1, 2, 2, 0, -8, 4, 0 },
	{ 13.00, 3.0, 6.2, -4, -2, 0, 6, 0, 0 },
	{ 16.00, 3.0, 6.2, 0, 0, 0, 0, 0, 0 },
} else {
	{ 10.50, -0.4, 4.8, 54, 16, 0, -36, 0, 0 },
	{ 10.96, 0.2, 4.4, 62, 26, 4, -42, 0, 10 },
	{ 11.04, -1.2, 5.6, 30, -8, 0, -10, 10, 30 },
	{ 11.20, -2.6, 6.2, 20, -24, 0, 0, 0, 30 },
	{ 16.00, -2.6, 6.2, 20, -24, 0, 0, 0, 30 },
} do table.insert(CIALO, w) end
-- pięści względem barku w układzie tułowia: czas, na zewnątrz, w górę, do przodu
local PB = { { 0, 1.0, -6.4, 0.6 }, { 1.92, 1.0, -6.4, 0.6 }, { 2.27, 1.6, -5.6, 1.6 }, { 2.42, 3.4, 2.4, 2.6 }, { 2.58, 3.4, 2.2, 2.6 }, { 2.76, 2.8, -4.6, -0.6 }, { 2.96, 3.8, -3.6, -1.6 }, { 3.02, 3.8, -3.6, -1.6 },
	{ 3.14, 2.8, -4.0, -2.6 }, { 3.28, 3.6, -2.4, -4.0 }, { 3.45, 2.0, -5.0, -2.6 }, { 3.70, 1.2, -6.4, -1.0 }, { 4.30, 1.4, -5.4, 2.0 }, { 4.46, 1.2, -3.6, 4.0 }, { 4.62, 2.4, -4.6, -2.0 }, { 5.0, 2.8, -4.4, -1.6 }, { 5.12, 3.6, -3.0, 0 }, { 5.4, 2.8, -4.4, -1.4 } }
local PD = { { 0, 1.0, -6.4, 0.6 }, { 1.92, 1.0, -6.4, 0.6 }, { 2.27, 1.6, -5.6, 1.6 }, { 2.42, 3.4, 2.4, 2.6 }, { 2.58, 3.4, 2.2, 2.6 }, { 2.76, 2.0, -4.0, -1.6 }, { 2.96, 3.2, -2.6, -4.2 }, { 3.02, 3.2, -2.6, -4.2 },
	{ 3.14, 3.4, -2.0, 3.0 }, { 3.28, 4.0, 0.2, 4.0 }, { 3.45, 2.0, -5.0, -2.6 }, { 3.72, 0.4, 5.4, 4.0 }, { 4.05, 0.4, 5.6, 4.0 }, { 4.34, 2.2, 0.8, -3.4 }, { 4.48, 2.4, 1.4, -4.0 }, { 4.62, 0.0, 1.0, 6.6 }, { 5.0, 0, -4, 5 } }
for _, s in P.PCHNIECIA do table.insert(PB, { s - 0.4, 3.0, -4.2, -0.6 }) table.insert(PB, { s, 2.6, -4.0, -3.0 }) end
for _, w in if GOL then { { 10.3, 2.8, -4.4, -1.4 }, { 10.7, 1.0, -2.6, 5.0 }, { 10.84, 1.0, -2.6, 5.0 }, { 10.96, 2.4, -4.4, -3.4 }, { 11.32, 2.6, -4.0, -3.0 }, { 16, 2.6, -4.0, -3.0 } } else { { 10.96, 2.8, -4.4, -1.4 }, { 11.12, 5.0, 2.0, 1.0 }, { 16, 5.0, 2.0, 1.0 } } do table.insert(PB, w) end
for _, w in if GOL then { { 10.30, 0, -3, 5 }, { 10.62, 2.6, 2.6, -3.6 }, { 10.82, 2.8, 3.2, -4.0 }, { 10.93, 0, -1, 6.6 }, { 11.32, 0, -1.5, 6.6 }, { 16, 0, -1.5, 6.6 } } else { { 10.98, 0, -4, 5 }, { 11.14, 4.6, 3.6, 2.0 }, { 16, 4.6, 3.6, 2.0 } } do table.insert(PD, w) end
-- stopy na murawie: czas, na zewnątrz, w górę, do przodu, palce w dół
local SB = { { 0, 2.1, 0, 0, 0 }, { 2.70, 2.1, 0, 0, 0 }, { 2.82, 2.1, 0.5, 0.2, 0 }, { 2.92, 2.1, 0, 0.4, 0 }, { 3.36, 2.1, 0, -0.4, 0 }, { 3.45, 2.1, 0, -0.6, 0 }, { 3.56, 1.8, 0, -1.4, 36 }, { 3.80, 1.5, 2.6, -5.2, 66 }, { 4.40, 1.5, 2.2, -5.0, 62 }, { 4.70, 2.2, 0.9, 0.6, -12 }, { 4.88, 2.7, 0, 3.4, 0 }, { 5.0, 2.7, 0, 3.6, 0 } }
local SD = { { 0, 2.1, 0, 0, 0 }, { 2.66, 2.1, 0, 0, 0 }, { 2.80, 1.9, 1.6, -2.4, 30 }, { 2.96, 1.8, 3.0, -4.6, 62 }, { 3.02, 1.7, 2.6, -4.2, 60 }, { 3.10, 0.4, 0.2, 2.0, 16 }, { 3.24, 0.3, 4.6, 5.2, -44 }, { 3.32, 0.8, 3.4, 4.6, -30 }, { 3.45, 2.1, 0, 0.6, 0 }, { 3.56, 1.8, 0, -0.8, 30 }, { 3.80, 1.4, 1.6, -5.4, 70 }, { 4.40, 1.4, 1.4, -5.2, 66 }, { 4.72, 2.0, 1.2, -4.4, 30 }, { 4.88, 2.4, 0, -4.0, 10 }, { 5.0, 2.4, 0, -4.0, 8 } }
for _, w in if GOL then { { 10.35, 0 }, { 10.6, -0.6 }, { 10.8, -0.8 }, { 11.0, 0 }, { 11.36, 0 } } else { { 10.98, 0 } } do
	table.insert(SB, { w[1], 2.7, 0, 3.6 + w[2], 0 })
	table.insert(SD, { w[1], 2.4, 0, -4.0 - 0.4 * w[2], 8 })
end
if GOL then
	for _, d in { SB, SD } do for _, w in { { 11.58, 1.8, 1.6, 0, 20 }, { 11.82, 2.9, 0, 0.2, 0 }, { 16, 2.9, 0, 0.2, 0 } } do table.insert(d, w) end end
else
	for _, d in { SB, SD } do table.insert(d, { 11.2, 2.4, 1.4, 1.6, -30 }) table.insert(d, { 16, 2.4, 1.4, 1.6, -30 }) end
end

---------------------------------------------------------------- miejsce i tułów
local function zryw(t)
	local w = 0
	for _, s in P.PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
P.zryw = zryw
local LOT = { { P.START, 0 }, { 3.70, 0.08 }, { 4.00, 0.32 }, { 4.50, 0.76 }, { P.LADUJE, 1 } }
local WYS = { { P.START, 0 }, { 3.62, 1.2 }, { 3.90, 4.2 }, { 4.36, 4.8 }, { 4.62, 2.6 }, { P.LADUJE, 0 }, { 16, 0 } }
function P.grunt(t) -- układ na murawie i wysokość lotu
	local s = klucze(CIALO, t, 2)
	if t <= P.START then return CFrame.lookAlong(DOM + D * s, D), 0 end
	if t < P.LADUJE then
		local x = klucze(LOT, t, 2)
		local a = DOM + D * 0.8
		local l = (K0 - a).Magnitude
		local function q(y) return krzywa(a, a + D * (0.36 * l), K0 - H * (0.36 * l), K0, y) end
		local p, k = q(x), q(min(1, x + 0.02)) - q(max(0, x - 0.02))
		return CFrame.lookAlong(p, k.Unit), klucze(WYS, t, 2)
	end
	local cf = CFrame.lookAlong(K0 + H * s, H)
	if GOL and t > P.SKOK0 then -- jednym susem na miejsce triumfu, w locie obraca się do kamery
		local x = udzial(P.SKOK0, P.SKOK1, t)
		local g = x * x * (3 - 2 * x)
		local a, b = cf.LookVector, FIN.LookVector
		local k = math.atan2(a.X * b.Z - a.Z * b.X, a:Dot(b)) -- o ile w prawo
		if P.STR > 0 and k < -0.6 then k += 2 * pi elseif P.STR < 0 and k > 0.6 then k -= 2 * pi end
		return CF(cf.Position:Lerp(FIN.Position, g)) * CFrame.lookAlong(ZERO, a) * KAT(0, -k * g, 0), 6.5 * 4 * x * (1 - x)
	end
	return cf, 0
end
local function stuk(t) -- ugięcia: każdy klik i każde lądowanie przygina robota
	local w = 0
	for _, d in { { P.KLIK.NogaB, 0.35 }, { P.KLIK.NogaD, 0.35 }, { P.KLIK.RekaB, 0.45 }, { P.KLIK.RekaD, 0.45 }, { P.LADUJE, 0.7 }, { if GOL then P.SKOK1 else 99, 1.9 } } do
		local e = t - d[1]
		if e > 0 and e < 0.7 then w -= d[2] * exp(-7 * e) * cos(13 * e) * min(1, e * 40) end
	end
	return w
end
local function tulowPozy(t)
	local G, wys = P.grunt(t)
	local s = P.STR
	local drz = if t > KON and t < PCHA then 1 else 0
	local H_ = klucze(CIALO, t, 3) + stuk(t) + wys + 0.05 * drz * sin(41 * t) * (0.4 + zryw(t))
	if GOL and t > P.SKOK1 then H_ += 0.10 * sin(3 * (t - P.SKOK1)) end
	return G * CF(0, H_, 0) * KAT(rad(-klucze(CIALO, t, 5) + 0.7 * drz * sin(33 * t)), 0, 0) * KAT(0, rad(-s * klucze(CIALO, t, 4)), 0) * KAT(0, 0, rad(-s * klucze(CIALO, t, 6))), G, wys
end
local SIAD = 1.62 -- wysokość pasa, gdy kabina leży na murawie
local HOPY = 4
local function kabina(t) -- (obrona) kabina po rozpadzie: spada, odbija się, siedzi z boku, a potem kica do domu
	local a = P._roz0
	if not a then a = tulowPozy(P.ROZPAD) P._roz0 = a end
	local e = t - P.ROZPAD
	local x = udzial(0, 0.62, e)
	local p = (a.Position * POZIOM):Lerp(VIS, wyjscie(x, 1.6))
	local y = mix(a.Position.Y, SIAD, x * x) + 2.6 * 4 * x * (1 - x) + 1.0 * sin(pi * udzial(0.62, 0.90, e)) + 0.45 * sin(pi * udzial(0.90, 1.10, e))
	y -= 0.28 * exp(-7 * max(0, t - P.CZAPA)) * gladko(P.CZAPA, P.CZAPA + 0.04, t)
	local ku = (P.KAM + P.PRAWO * (0.45 * P.STR)).Unit -- twarzą do kamery
	local dom = ((DOM - VIS) * POZIOM).Unit
	local k0 = a.LookVector * POZIOM
	local kat = math.atan2(k0.X * ku.Z - k0.Z * ku.X, k0.Unit:Dot(ku))
	local obr = CFrame.lookAlong(ZERO, k0) * KAT(0, -(kat - 2 * pi * P.STR) * wyjscie(x, 1.5), 0)
	obr = KAT(0, -math.atan2(ku.X * dom.Z - ku.Z * dom.X, ku:Dot(dom)) * gladko(P.JEDZIE, P.JEDZIE + 0.45, t), 0) * obr
	local pr = rad(-14 * (1 - x) * sin(9 * e)) + rad(9) * exp(-4 * max(0, e - 0.62)) * sin(17 * (e - 0.62)) * gladko(0.60, 0.66, e)
	local j = udzial(P.JEDZIE, P.WYSIADA, t)
	if j > 0 then
		local n = j * HOPY
		local i, f = min(HOPY - 1, n // 1), 0
		f = n - i
		p = VIS:Lerp(DOM, (i + f * f * (3 - 2 * f)) / HOPY)
		y = SIAD + 2.6 * 4 * f * (1 - f)
		pr += rad(-10 * cos(pi * f)) * min(1, n * 4)
	end
	return CF(p + Y * y) * obr * KAT(pr, 0, rad(3) * exp(-3 * max(0, e - 0.6)) * sin(14 * e))
end
function P.tulow(t)
	if not GOL and t > P.ROZPAD then return kabina(t) end
	return (tulowPozy(t))
end
function P.kokpit(t) return P.tulow(t) * CF(0, 0.30, 0.10) end

---------------------------------------------------------------- kończyny
local function dwie(h, st, a, b, bok, bieg) -- dwie kości od h do st; bieg: w którą stronę zgina się staw; bok: oś X części
	local d = st - h
	local dl = math.clamp(d.Magnitude, abs(a - b) + 0.15, a + b - 0.01)
	local e = d.Unit
	st = h + e * dl
	local x0 = (a * a - b * b + dl * dl) / (2 * dl)
	local n = bieg - e * bieg:Dot(e)
	if n.Magnitude < 0.01 then n = bok:Cross(e) end
	local kol = h + e * x0 + n.Unit * sqrt(max(0, a * a - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		return CFrame.fromMatrix(p, (bok - y * bok:Dot(y)).Unit, y)
	end
	return kosc(h, kol), kosc(kol, st), st
end
local function reka(R, T, t, z, blizsza, cel, waga_)
	local tab = if blizsza then PB else PD
	local bark = T * CF(z * 9.4 * K, 14.6 * K, 3 * K)
	local o, w, f = klucze(tab, t, 2), klucze(tab, t, 3), klucze(tab, t, 4)
	if GOL and t > P.SKOK0 then -- triumf: na ekranie prawa pięść w górze, lewa zaciśnięta przy biodrze
		local x = gladko(P.SKOK0, P.SKOK1 + 0.05, t)
		local e = t - P.SKOK1
		local bum = if e > 0 then 0.9 * exp(-5 * e) * cos(14 * e) else 0
		if z < 0 then o, w, f = mix(o, 1.0, x), mix(w, 6.9 + bum + 0.35 * sin(8 * t) * gladko(12.3, 12.5, t), x), mix(f, 0.9, x) else o, w, f = mix(o, 2.9, x), mix(w, -4.0 + 0.5 * bum, x), mix(f, 1.8, x) end
	end
	local S = bark * V3(z * 3 * K, 0, 0)
	local st = bark * V3(z * (3 * K + o), w, -f)
	if waga_ > 0 then st = st:Lerp(cel, waga_) end
	local bieg = T:VectorToWorldSpace(V3(z * 0.8, -0.35, 0.8))
	local u, p = dwie(S, st, RAMIE, PIESC, T.RightVector, bieg)
	local n = if z > 0 then "P" else "L"
	R["Ramie" .. n] = u * CF(-z * 3 * K, 0, 0)
	R["Przed" .. n] = p
end
local function noga(R, T, G, wys, t, z, blizsza)
	local tab = if blizsza then SB else SD
	local h = T * V3(z * 4.4 * K, -3 * K, 0)
	local st = G * V3(z * klucze(tab, t, 2), KOSTKA + klucze(tab, t, 3) + wys, -klucze(tab, t, 4))
	local u, g, k = dwie(h, st, UDO, GOLEN, T.RightVector, (G.LookVector + G.RightVector * (z * 0.25)).Unit)
	local n = if z > 0 then "P" else "L"
	R["Udo" .. n], R["Golen" .. n] = u, g
	R["Stopa" .. n] = CF(k) * G.Rotation * KAT(0, rad(-z * 7), 0) * KAT(rad(-klucze(tab, t, 5)), 0, 0)
end
function P.poza(t) -- cały złożony robot
	local R = {}
	local T, G, wys = tulowPozy(t)
	R.Tulow = T
	R.Glowa = T * CF(0, 20 * K, 1.5 * K) * KAT(0, rad(-P.STR * klucze(CIALO, t, 7)), 0) * KAT(rad(-klucze(CIALO, t, 8)), 0, 0)
	R.szczeka = klucze(CIALO, t, 9)
	local w = max(gladko(4.50, 4.61, t) * (1 - gladko(PCHA - 0.62, PCHA - 0.40, t)), gladko(PCHA - 0.10, PCHA - 0.01, t) * (1 - gladko(PCHA + 0.06, PCHA + 0.26, t)))
	if not GOL then w = gladko(4.50, 4.61, t) * (1 - gladko(PCHA, PCHA + 0.06, t)) end
	local cel = ZERO
	if w > 0 then
		local x = if t < KON then P.xpilki(t) else 1
		local p = P.pilka(x)
		local kier = if x < 0.98 then (P.pilka(min(1, x + 0.03)) - P.pilka(x - 0.03)).Unit else (H - Y * 0.12).Unit
		if GOL and t > PCHA then p = PK:Lerp(U.T, udzial(PCHA, TE, t) ^ 1.15) end
		cel = p - kier * (RP + POL + 0.10) + Y * 0.45
	end
	for z = -1, 1, 2 do
		local bl = z == P.STR
		reka(R, T, t, z, bl, cel, if bl then 0 else w)
		noga(R, T, G, wys, t, z, bl)
	end
	return R, G, wys
end
local XP = { { U1, 0 }, { 3.24, 0.15 }, { 3.50, 0.33 }, { 3.90, 0.52 }, { 4.40, 0.72 }, { P.CIOS, 0.80 }, { 4.80, 0.93 }, { KON, 1 } }
function P.xpilki(t) return klucze(XP, t, 2) end -- po kopnięciu pędzi, potem zwalnia; robot ją dogania i dobija pięścią

---------------------------------------------------------------- budowa i rysowanie
local GRUPY = { Glowa = { "Glowa", "Oczy", "Zgaszone", "Szczeka" }, RekaP = { "RamieP", "PrzedP" }, RekaL = { "RamieL", "PrzedL" }, NogaP = { "UdoP", "GolenP", "StopaP" }, NogaL = { "UdoL", "GolenL", "StopaL" } }
-- gdzie część wisi, zanim wskoczy na miejsce (względem robota: ku kamerze +, w górę, do przodu), i jej przechył
local WISI = { Glowa = { 0, 15.0, 0, 0 }, RekaB = { 7.2, 11.6, 2.0, 0.8 }, RekaD = { -7.2, 12.2, 2.0, -0.8 }, NogaB = { 5.8, 5.4, 3.0, 0.6 }, NogaD = { -5.8, 5.0, 3.0, -0.6 } }
function P.nowy(dom)
	local s = setmetatable({ cz = {} }, P)
	local function dodaj(n, skad)
		local m = Mix.czesc(Dane, skad):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		s.cz[n] = { m = m, b = m.Size, wl = false }
	end
	for _, k in Dane.kosci do
		local n = k[1]
		if n == "Udo" or n == "Golen" or n == "Stopa" then -- symetryczne: jedna siatka na obie nogi
			dodaj(n .. "P", n)
			dodaj(n .. "L", n)
		else dodaj(n, n) end
	end
	return s
end
local function poloz(x, cf, s)
	local jest = cf ~= nil and (s or 1) > 0.03
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if x.s ~= s then
		x.s = s
		x.m.Size = x.b * (s or 1)
	end
	L.stan(x.m, cf)
end
function P:schowaj()
	self.R = nil
	for _, x in self.cz do poloz(x) end
end
local function strona(n) -- "RekaP" → "RekaB" albo "RekaD"
	if n == "Glowa" then return n end
	local z = if n:sub(-1) == "P" then 1 else -1
	return n:sub(1, -2) .. (if z == P.STR then "B" else "D"), z
end
P.strona = strona
function P.odlot(n, t) -- (obrona) część n po rozpadzie: przesunięcie środka, obrót, skala
	local e = t - P.ROZPAD
	local k = if n == "RekaP" then 1 elseif n == "RekaL" then 2 elseif n == "NogaP" then 3 else 4
	local z = if n:sub(-1) == "P" then 1 else -1
	local G = P.grunt(P.ROZPAD)
	local v = G:VectorToWorldSpace(V3(z * (4 + 2 * los(k, 3)), 0, 6 * los(k, 8))) - P.KAM * (2 + 3 * los(k, 9)) - P.PRAWO * (P.STR * 3)
	local vy = if k < 3 then 12 else 8
	return v, vy, V3(2 + 3 * los(k, 5), 3 * los(k, 6), z * (3 + 2 * los(k, 7)))
end
local function lot(y0, vy, g, dol, e) -- wysokość z odbiciami
	local y = y0
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - dol)))) / g
		if e <= l then return y + vy * e - g / 2 * e * e end
		e -= l
		vy, y = (g * l - vy) * 0.42, dol
	end
	return dol
end
function P:ustaw(t)
	if t < P.WYSUW or t > P.ZNIKA + 0.4 then return self:schowaj() end
	local cz = self.cz
	local roz = not GOL and t > P.ROZPAD
	local R, G, wys
	if roz then
		if not P._roz then P._roz = P.poza(P.ROZPAD) end
		R = table.clone(P._roz)
		G, wys = P.grunt(P.ROZPAD), 0
	else
		R, G, wys = P.poza(t)
	end
	self.G, self.wys = G, wys
	local skala = {}
	for n, lista in GRUPY do
		local st = strona(n)
		local klik = P.KLIK[st]
		if t < klik then -- zlatuje z góry, zawisa wokół kabiny, a potem wskakuje na miejsce coraz szybciej
			local w = WISI[st]
			local nr = klik * 3.7
			local a = 0.60 + 0.08 * (nr % 1) + (if st == "Glowa" then 0.06 else 0)
			local sp = wyjscie(udzial(a, a + 0.36, t), 2.4)
			local x = udzial(klik - 0.24, klik, t) ^ 2.6
			local Gk = G * KAT(0, rad(-P.STR * 28), 0)
			local cel = R[lista[1]]
			local wisi = CF(Gk * V3(P.STR * w[1], w[2] + 24 * (1 - sp) + 0.35 * sin(9 * t + nr), -w[3])) * Gk.Rotation * KAT(0.25 * sin(5 * t + nr), 0.35 * sin(4 * t + 2 * nr), P.STR * w[4] * (1 + 0.15 * sin(6 * t + nr)))
			local baza = wisi:Lerp(cel, x)
			local dz = baza * cel:Inverse()
			for _, c in lista do if R[c] then R[c] = dz * R[c] end end
		elseif roz then
			if n == "Glowa" then
				local e = udzial(P.ROZPAD, P.CZAPA, t)
				local cel = P.tulow(t) * CF(0, 20 * K, 1.0 * K) * KAT(rad(-10), rad(12 * P.STR), rad(13 * P.STR))
				local h = 9.5 * 4 * e * (1 - e)
				if e < 1 then
					R.Glowa = CF(R.Glowa.Position:Lerp(cel.Position, e) + Y * h) * R.Glowa.Rotation:Lerp(cel.Rotation, e) * KAT(-2 * pi * e, 0, 0)
				else
					local q = t - P.CZAPA
					R.Glowa = cel * KAT(0, 0, rad(9 * exp(-5 * q) * sin(19 * q)))
				end
			else
				local e = t - P.ROZPAD
				local v, vy, sp = P.odlot(n, t)
				local s0 = R[lista[1]]
				local y = lot(s0.Position.Y, vy, 34, 1.3, e)
				local hm = 1 - exp(-1.6 * e)
				local baza = CF(s0.Position * POZIOM + v * (hm / 1.1) + Y * y) * KAT(sp.X * hm * 1.6, sp.Y * hm, sp.Z * hm) * s0.Rotation
				local dz = baza * s0:Inverse()
				local sk = 1 - gladko(1.00, 1.28, e)
				for _, c in lista do
					R[c] = dz * R[c]
					if sk < 1 then R[c] = CF(baza.Position:Lerp(R[c].Position, sk)) * R[c].Rotation end
					skala[c] = sk
				end
			end
		end
	end
	if roz then R.Tulow = P.tulow(t) end
	R.Swiatla, R.Oczy, R.Zgaszone = R.Tulow, R.Glowa, R.Glowa
	R.Szczeka = R.Glowa * CF(0, 2 * K, 0) * KAT(rad(-(if roz then 16 * (1 - gladko(P.CZAPA, P.CZAPA + 0.1, t)) + 8 else R.szczeka)), 0, 0)
	-- oczy: zapalają się po złożeniu, mrugają; po porażce krzyżyki
	local swieci = t > P.KLIK.Glowa + 0.04 and not (t > P.KLIK.Glowa + 0.09 and t < P.KLIK.Glowa + 0.13)
	if roz then swieci = false end
	if not swieci then R.Oczy = nil end
	if not roz then R.Zgaszone = nil end
	local koniec = 1 - gladko(P.ZNIKA, P.ZNIKA + 0.35, t)
	for n, x in cz do
		local c, s = R[n], (skala[n] or 1) * koniec
		if c and koniec < 1 then c = CF(R.Tulow.Position:Lerp(c.Position, koniec)) * c.Rotation end
		poloz(x, c, s)
	end
	self.R = R
end
return P
