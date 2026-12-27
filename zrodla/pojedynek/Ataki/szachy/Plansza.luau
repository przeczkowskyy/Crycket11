--!native
--!optimize 2
-- Royal Checkmate: układ szachownicy i to, gdzie w danej chwili są koń i kotek. Liczy się od razu NA BOISKU i zależy tylko od t i miejsca strzału.
-- Korzystają z tego Strzal.luau (rysuje) i Kot.luau (stoi). Osobny plik, bo Uklad wymaga Kota, a Strzal wymaga Układu. Miejsce ustawia Strzal.luau (T.ustaw).
-- Pole (0, 0) leży pod piłką strzelca. Koń skacze dwa do przodu i jedno w bok, zawsze ze środka pola na środek pola: długość skoku (`KROK`) to całe pola, a wielkość pola dopasowuje się do odległości.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, wyjscie, mix = L.gladko, L.udzial, L.wyjscie, L.mix
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local T = {}
local GOL, U1, KON, PEK = Czas.GOL, Czas.U1, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
T.PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
T.TUP = 0.70 -- łapa uderza w murawę, rusza szachownica
T.STAWIA = 2.46 -- złoty koń spada na swoje pole
T.LAPIE = 3.34 -- piłka trafia na pysk konia
T.SKOK0 = 3.42 -- pierwszy skok
T.WPADA = TE -- królowa uderza w ziemię razem z piłką w siatce
T.PADA = PCHA + 0.62 -- (obrona) koń przewraca się jak poddany król
T.ZNIKA = if GOL then 13.95 else 13.35
local PYSKY, PYSKZ, BRZEG, RP = 6.2, 3.2, 2.4, 0.90 -- koń w skali 1: wysokość i wysunięcie pyska, promień podstawy; promień piłki
local W0, W1 = 0.72, 0.92 -- skala konia na początku i przy obronie

local function pilkaKonia(w, th) -- piłka względem środka podstawy: do przodu i w górę, gdy koń jest pochylony o th na przedniej krawędzi
	local g, f = PYSKY * w, (PYSKZ - BRZEG) * w + RP
	return BRZEG * w + f * cos(th) + g * sin(th), g * cos(th) - f * sin(th)
end
function T.ustaw(G, kier, S, PK, BRAMA)
	T.G, T.KI, T.NI, T.S = G, kier, V3(-kier.Z, 0, kier.X), S
	T.PK = PK
	T.D = ((PK - S) * POZIOM):Dot(kier)
	local NB, XB = BRAMA.ZVector, BRAMA.XVector
	local fi = math.atan2(-kier:Dot(XB), -kier:Dot(NB))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local pat = -(NB * cos(psi) + XB * sin(psi)) -- dokąd patrzy kamera w siłowaniu (ten sam wzór co w init.luau)
	T.PAT, T.PRAWO = pat, pat:Cross(Y)
	T.SG = if pat:Cross(kier).Y < 0 then 1 else -1 -- 1: kamera po prawej stronie drogi, koń skacze w prawo ekranu
	local d = math.clamp(1.12 - math.acos(math.clamp(pat:Dot(kier), -1, 1)), 0, 0.8) * T.SG
	T.KK = (kier * cos(d) + T.NI * sin(d)).Unit -- tak koń napiera na obronę: bokiem do kamery
	-- pochylenie, przy którym pysk trafia w środek piłki
	local a, b = 0, 0.95
	for _ = 1, 20 do
		local s = (a + b) / 2
		local _, y = pilkaKonia(W1, s)
		if y > PK.Y then a = s else b = s end
	end
	T.TH = (a + b) / 2
	T.ODST = pilkaKonia(W1, T.TH)
	T.META = PK * POZIOM - T.KK * T.ODST
	T.PADL = PK * POZIOM - pat * (if T.SG > 0 then 5.0 else 8.5) + T.PRAWO * (if T.SG > 0 then 0.5 else 1.5)
	-- skoki: na środek pola, 2 do przodu i 1 w bok
	local dl = T.D - T.ODST
	T.J = if dl < 24 then 2 elseif dl < 62 then 3 else 4
	T.KROK = dl / (2 * T.J + 1)
	local naj, n = 1e9, 1
	for i = 1, 5 do
		local e = abs(math.log(T.KROK / i / math.clamp(T.D / 14, 4, 6)))
		if e < naj then naj, n = e, i end
	end
	T.POLE, T.N = T.KROK / n, n
	T.POLA = {} -- pola, na których staje koń
	for i = 0, T.J do
		local bok = if (T.J - i) % 2 == 0 then 0 else -1 -- w lewo od osi strzału: zza kotka widać, jak koń spada na swoje pole
		T.POLA[i] = S * POZIOM + kier * (T.KROK * (1 + 2 * i)) + T.NI * (bok * T.KROK)
	end
	T.POLA[T.J] = T.META
	-- gdzie stoi kotek, gdy kamera jest już pod bramką: z lewej strony kadru, twarzą do kamery
	T.P1 = PK * POZIOM - pat * (if GOL then 1.5 elseif T.SG > 0 then 8.5 else 3.0) - T.PRAWO * (if T.SG > 0 then (if GOL then 10.5 else 7.8) else 8.6)
	local tw = (T.PRAWO * 0.80 - pat * 0.60).Unit
	local k = -0.66 -- pozy skręcają tułów o ok. 38° w prawo
	T.F1 = (tw * cos(k) + V3(-tw.Z, 0, tw.X) * sin(k)).Unit
	T.O1 = T.P1 + T.F1 * 1.7
	T.O2 = PK * POZIOM - pat * 10.5 - T.PRAWO * (if T.SG > 0 then 2.2 else 6.4) + T.F1 * 1.7 -- (gol) fala uderzeniowa podrzuca go bliżej kamery: ma być widoczny obok konia i królowej
end
local OKRES = 0
function T.skok(i) -- i-ty skok: start, lądowanie
	OKRES = (KON - T.SKOK0) / T.J
	local a = T.SKOK0 + OKRES * (i - 1)
	return a + (if i == 1 then 0 else OKRES * 0.24), a + OKRES
end
local function zryw(t)
	local w = 0
	for _, s in T.PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
T.zryw = zryw
function T.skala(t) return mix(W0, W1, gladko(T.SKOK0, KON, t)) end
-- KOŃ: środek podstawy, kierunek, pochylenie do przodu, zgniecenie (1 = zwykła wysokość), przechył w bok
function T.kon(t)
	local w = T.skala(t)
	if t < T.SKOK0 then
		local e = t - T.STAWIA
		local y = if e < 0 then 46 * (1 - udzial(-0.34, 0, e) ^ 2) else 0
		local zg = if e < 0 then 1.12 else 1 - 0.26 * exp(-9 * e) * cos(19 * e)
		zg -= 0.16 * gladko(T.LAPIE - 0.02, T.LAPIE + 0.03, t) * (1 - gladko(T.LAPIE + 0.05, T.SKOK0 + 0.02, t))
		return T.POLA[0] + Y * y, T.KI, -0.10 * gladko(T.LAPIE - 0.2, T.LAPIE, t), zg, 0
	end
	if t < KON then
		local i = 1
		while i < T.J and select(2, T.skok(i)) <= t do i += 1 end
		local a, b = T.skok(i)
		local p0, p1 = T.POLA[i - 1], T.POLA[i]
		if t < a then -- przysiad przed następnym skokiem
			local x = 1 - (a - t) / (OKRES * 0.24)
			return p0, T.KI, 0.10 * (1 - x) - 0.16 * gladko(0.4, 1, x), 1 - 0.30 * exp(-6 * x) - 0.14 * gladko(0.5, 1, x), 0
		end
		local x = (t - a) / (b - a)
		local d = p1 - p0
		local wp = T.KI * d:Dot(T.KI)
		local ps = d - wp
		-- litera L: najpierw całe „dwa”, dopiero potem „jeden” w bok; ostatni skok wpada w obronę
		local wb = gladko(0.50, 0.98, x)
		local p = p0 + wp * (0.5 * x + 0.5 * gladko(0, 0.72, x)) + ps * wb
		local h = (4.2 + 0.16 * T.KROK) * (if i == T.J then 1.25 else 1)
		local y = if x < 0.46 then wyjscie(x / 0.46, 2.4) else 1 - ((x - 0.46) / 0.54) ^ 2.6 -- szybko w górę, chwila zawisu, uderzenie w dół
		local kier = T.KI
		local th = -0.34 * gladko(0, 0.2, x) * (1 - gladko(0.35, 0.7, x)) + 0.26 * gladko(0.55, 0.85, x) * (1 - gladko(0.9, 1, x))
		if i == T.J then
			kier = T.KI:Lerp(T.KK, gladko(0.2, 0.9, x)).Unit
			th = mix(th, T.TH, gladko(0.55, 1, x))
		end
		return p + Y * (h * y), kier, th, 1 + 0.14 * sin(pi * min(1, x * 1.6)), -T.SG * 0.22 * sin(pi * wb) * (if ps:Dot(T.NI) * T.SG > 0 then 1 else -1)
	end
	local e = t - KON
	if t < PCHA then
		local z = zryw(t)
		local od = 0.9 * exp(-6 * e) * sin(11 * e) + 0.30 * gladko(0.3, 0.8, e) * (1 - z)
		local th = T.TH - 0.10 * (1 - z) * gladko(0.3, 0.8, e) + 0.02 * sin(29 * t)
		if GOL then -- zamach: odchyla się i wali pyskiem
			local za = gladko(PEK + 0.02, PCHA - 0.16, t) * (1 - udzial(PCHA - 0.15, PCHA, t) ^ 2)
			od += 2.6 * za
			th -= (T.TH + 0.34) * za
		end
		return T.META - T.KK * od, T.KK, th, 1 - 0.10 * exp(-8 * e), 0
	end
	e = t - PCHA
	if GOL then
		local p = T.META + T.KK * (0.6 * exp(-3 * e) - 3.2 * gladko(0.10, 0.5, e))
		local d = t - TE -- uderzenie królowej podrzuca konia
		local y, kol = 0, 0
		for _, s in { { 0.12, 0.55, 2.6 }, { 0.70, 0.98, 0.7 } } do
			local x = udzial(s[1], s[2], d)
			y += s[3] * 4 * x * (1 - x)
		end
		if d > 0.1 then kol = 0.20 * exp(-2.6 * d) * sin(10 * d) end
		return p + Y * y, T.KK:Lerp((-T.PAT * 0.35 + T.PRAWO * T.SG).Unit, gladko(0.3, 0.9, e)).Unit, mix(T.TH + 0.12, 0, gladko(0.06, 0.4, e)), 1, kol
	end
	local x = udzial(0, 0.60, e) -- odbity od obrony leci w tył i staje na środku kadru, między kotkiem i bramkarzem
	local p = T.META:Lerp(T.PADL, wyjscie(x, 1.8)) + Y * (2.0 * 4 * x * (1 - x))
	local kol = 0.30 * exp(-1.4 * e) * sin(9.5 * e) -- chwieje się coraz mocniej i pada
	return p, T.KK, mix(T.TH, 0, gladko(0, 0.22, e)) - 0.20 * exp(-3 * e) * sin(9 * e), 1, kol
end
-- KOTEK: miejsce (O), przód, prawo (na boisku), 0–1 czy jest już pod bramką. Przeskakuje tam, gdy zasłaniają go plansze starcia.
local IDZIE = if GOL then 13.95 else 13.55
function T.kotek(t)
	local j = gladko(6.3, 7.3, t) * (1 - gladko(IDZIE, IDZIE + 0.75, t))
	if j <= 0 then return T.G, T.KI, T.NI, 0 end
	local f = T.KI:Lerp(T.F1, j)
	f = if f.Magnitude > 0.05 then f.Unit else T.F1
	local O, y = T.O1, 0
	if GOL then
		local x = udzial(TE + 0.08, TE + 0.62, t)
		O, y = O:Lerp(T.O2, x) - (T.PAT * 8 + T.PRAWO * 4) * (4 * x * (1 - x)), 3.4 * 4 * x * (1 - x) -- łukiem przed koniem
	end
	return T.G:Lerp(O, j) + Y * (4 * j * (1 - j) * 5 + y), f, V3(-f.Z, 0, f.X), j
end
return T
