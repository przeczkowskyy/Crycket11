--!native
--!optimize 2
-- Solar Chariot: gdzie w danej chwili jest zaprzęg. Liczy się od razu NA BOISKU i zależy tylko od t i miejsca strzału; korzystają z tego Strzal.luau (rysuje zaprzęg) i Kot.luau (jedzie na rydwanie).
-- Osobny plik, bo Uklad wymaga Kota, a Strzal wymaga Układu. Miejsce ustawia Strzal.luau (T.ustaw), zanim cokolwiek się narysuje.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, sprezyscie, mix = L.gladko, L.udzial, L.sprezyscie, L.mix
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local T = {}
local GOL, U1, KON, PEK = Czas.GOL, Czas.U1, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM
T.PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
T.WYSKOK = U1 + 0.16 -- konie wyskakują z płonącego koła
T.ZNIKA = if GOL then 14.3 else 13.62 -- zaprzęg rozsypuje się w iskry
T.ZEJSCIE = T.ZNIKA - 0.22 -- kotek zeskakuje
T.WK = 1.16 -- skala koni
T.RYD, T.RK, T.PODLOGA = 5.7, 1.65, 1.62 -- rydwan za środkiem konia, promień koła, wysokość podłogi
local PRZED = 5.6 -- środek konia za piłką przy uderzeniu: pysk dotyka piłki
T.S0 = 5.0 -- tu stoi płonące koło

function T.ustaw(G, kier, PK, BRAMA)
	T.G, T.KI, T.NI = G, kier, V3(-kier.Z, 0, kier.X)
	T.PK0, T.PKY = PK * POZIOM, PK.Y
	T.DR = ((PK - G) * POZIOM).Magnitude
	-- z której strony toru stanie kamera w siłowaniu (ten sam wzór co w init.luau): po tej samej stoi w locie i w tę stronę skręca zaprzęg, żeby było go widać z boku
	local NB, XB = BRAMA.ZVector, BRAMA.XVector
	local fi = math.atan2(-kier:Dot(XB), -kier:Dot(NB))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local pat = -(NB * cos(psi) + XB * sin(psi)) -- dokąd patrzy kamera w siłowaniu
	T.SG = if pat:Cross(kier).Y < 0 then 1 else -1 -- 1: kamera po prawej stronie toru, zaprzęg jedzie w prawo ekranu
	local teraz = math.acos(math.clamp(pat:Dot(kier), -1, 1))
	local d = math.clamp(1.24 - teraz, 0, 0.80) * T.SG
	T.KK = (kier * cos(d) + T.NI * sin(d)).Unit
	T.HK = math.clamp(PK.Y - 2.9, 0, 1.5) -- na końcu tor unosi się do piłki
	local dl = min(8, 0.42 * T.DR)
	T.P1, T.P2 = G + kier * (0.40 * T.DR), T.PK0 - T.KK * dl
end

T.DROGA = { { U1, 0 }, { U1 + 0.16, 0.20 }, { 3.55, 0.46 }, { 4.25, 0.74 }, { 4.70, 0.88 }, { KON, 1 } } -- piłka: część drogi do obrony
-- punkt toru ze światła po s studach drogi (s < 0: za strzelcem)
local function droga(s)
	local u = s / T.DR
	if u <= 0 then return T.G + T.KI * s end
	if u >= 1 then return T.PK0 + T.KK * (s - T.DR) + Y * T.HK end
	local w = 1 - u
	return T.G * (w * w * w) + T.P1 * (3 * w * w * u) + T.P2 * (3 * w * u * u) + T.PK0 * (u * u * u) + Y * (T.HK * gladko(0.45, 1, u) + 1.5 * sin(pi * u) ^ 2)
end
T.droga = droga
function T.kier(s) return (droga(s + 0.25) - droga(s - 0.25)).Unit end
function T.uklad(s) return CFrame.lookAlong(droga(s), T.kier(s)) end

local function zryw(t)
	local w = 0
	for _, s in T.PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
T.zryw = zryw
-- gdzie jest środek pierwszego konia (droga po torze)
function T.konie(t)
	local kon = T.DR - PRZED
	local s0 = min(T.S0, kon - 1.5)
	if t < KON then
		-- startuje z koła i trzyma się tuż za piłką; z bliska rusza wolniej, żeby jej nie dogonić
		local function goni(tt)
			local a = s0 + 1.2 * udzial(T.WYSKOK, KON, tt)
			local b = L.klucze(T.DROGA, tt, 2) * T.DR - PRZED - 1.5 * (1 - gladko(4.3, KON, tt))
			return 0.5 * (a + b + math.sqrt((a - b) ^ 2 + 1.5))
		end
		return goni(t) + (kon - goni(KON)) * udzial(T.WYSKOK, KON, t) ^ 2 + (s0 - goni(T.WYSKOK)) * (1 - gladko(T.WYSKOK, T.WYSKOK + 0.4, t))
	end
	local e = t - KON
	if t < PCHA then
		local s = kon - 1.1 * exp(-4.5 * e) * abs(sin(8 * e)) - 0.35 * gladko(0.3, 0.8, e) * (1 - zryw(t)) + 0.06 * sin(33 * t)
		if GOL then s -= 1.4 * gladko(PEK + 0.05, PCHA - 0.14, t) * (1 - udzial(PCHA - 0.13, PCHA, t) ^ 2) end -- zamach
		return s
	end
	e = t - PCHA
	if GOL then return kon + 1.0 * gladko(0, 0.14, e) - 4.6 * gladko(0.22, 1.0, e) end -- cofa się i staje dęba: bramka zostaje odsłonięta
	return kon - 4.2 * L.wyjscie(udzial(0, 0.8, e), 3)
end
function T.rydwan(t) -- ustawienie rydwanu: zero na ziemi pod osią
	local s = T.konie(t) - T.RYD
	local cf = T.uklad(s)
	local e = t - KON
	local podskok = if t < KON then 0.10 * abs(sin(17 * t)) * gladko(T.WYSKOK + 0.2, 4, t) else 0
	local kol = 0
	if e > 0 then kol = 0.22 * exp(-4 * e) * sin(9 * e) + 0.03 * sin(26 * t) * (1 - gladko(PCHA, PCHA + 0.2, t)) end -- uderzenie buja koszem
	if t > PCHA then kol += 0.20 * exp(-3.2 * (t - PCHA)) * sin(8 * (t - PCHA)) end
	local bok = 0
	if not GOL then bok = 0.27 * gladko(PCHA + 0.55, PCHA + 0.85, t) * T.SG end -- (obrona) odpada koło, kosz siada na boku
	return cf * CF(0, podskok, 0) * KAT(kol * 0.6, 0, -bok), s
end
function T.jedzie(t) return gladko(U1 + 0.16, U1 + 0.46, t) * (1 - gladko(T.ZEJSCIE, T.ZEJSCIE + 0.85, t)) end
-- miejsce kotka: O, przód, prawo (na boisku). Kotek biegnie po murawie, wskakuje na rydwan i na końcu zeskakuje na swoje miejsce.
function T.kotek(t)
	local j = T.jedzie(t)
	if j <= 0 then return T.G, T.KI, T.NI, 0 end
	local cf = T.rydwan(math.clamp(t, T.WYSKOK, T.ZNIKA))
	local p = cf * V3(0, T.PODLOGA, 0.15)
	local f = (cf.LookVector * POZIOM).Unit
	f = T.KI:Lerp(f, j).Unit
	local luk = 4 * j * (1 - j) * (if t > 6 then 2.4 else 1.6)
	return T.G:Lerp(p, j) + Y * luk, f, V3(-f.Z, 0, f.X), j
end
function T.skala(t, od, dlugo) return sprezyscie(udzial(od, od + dlugo, t)) * (1 - gladko(T.ZNIKA, T.ZNIKA + 0.32, t)) end
return T
