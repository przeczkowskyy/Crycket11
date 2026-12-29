-- SZYBKI POJEDYNEK: przelicza czas gry na czas sceny. Scena trwa 15,7 s; w grze ok. 8,7 s, bo rozbieg, siłowanie i końcówka idą szybciej,
-- a rozpęd do kopnięcia, lot, uderzenie i wynik zostają w naturalnym tempie. Prędkość zmienia się płynnie, więc nic nie skacze.
-- Zwykły strzał kontra zwykły bramkarz (Czas.SZYBKO) ma własną krótką oś czasu, więc tam czas gry = czas sceny.
--   Tempo.scena(g) → t dla `ustaw(t)` i `ujecie(t)`;  Tempo.gra(t) → chwila gry, w której scena jest w t
--   Tempo.LOT = { start, koniec } lotu piłki do bramkarza, BRAMKA (piłka w siatce albo w rękach), BOJ, NAPIS, SPOKOJ (od tej chwili wolno uciąć), KONIEC — czas gry
--   Dźwięk bez zmiany wysokości: klient/Dzwiek.luau tnie nagranie na kawałki i przypina je przez Tempo.gra
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local T = { SZYBKO = Czas.SZYBKO == true }
local FINAL = Czas.FINAL or 0
local KONIEC = Czas.KONIEC or 15.72 -- ostatnia chwila sceny
-- { chwila sceny, ile sekund sceny mija w sekundę gry }
local PREDKOSC = {
	{ 0.00, 1.1 }, { 0.42, 2.6 }, { 2.10, 2.6 }, { 2.62, 1.0 }, -- rozbieg przyspieszony, od zamachu normalnie
	{ 5.14, 1.0 }, { 5.70, 2.8 }, { 6.60, 2.8 }, { 7.50, 3.3 }, { 9.65, 3.3 }, { 10.62, 1.0 }, -- lot i uderzenie normalnie, siłowanie szybko, wynik normalnie
	{ 12.05 + FINAL, 1.0 }, { 12.75 + FINAL, 2.8 }, { 15.00, 2.8 }, { KONIEC, 1.6 }, -- po napisie powrót na boisko szybciej
}
local WOLNO = Czas.WOLNO -- strzał z ważną chwilą w środku siłowania zwalnia ją po swojemu: jego klucze wchodzą zamiast tych, które leżą między pierwszym a ostatnim z nich
if WOLNO then
	local od, do_ = WOLNO[1][1], WOLNO[#WOLNO][1]
	for i = #PREDKOSC, 1, -1 do if PREDKOSC[i][1] >= od and PREDKOSC[i][1] <= do_ then table.remove(PREDKOSC, i) end end
	for _, k in WOLNO do table.insert(PREDKOSC, k) end
	table.sort(PREDKOSC, function(a, b) return a[1] < b[1] end)
end
local KROK, N = 1 / 240, math.ceil(KONIEC * 240)
local G = { [0] = 0 } -- G[i]: czas gry, w którym scena jest w chwili i * KROK
do
	local function odwrotnosc(t) return 1 / L.klucze(PREDKOSC, t, 2) end
	local a = odwrotnosc(0)
	for i = 1, N do
		local b = odwrotnosc(i * KROK)
		G[i], a = G[i - 1] + (a + b) * 0.5 * KROK, b
	end
end
function T.gra(t)
	if T.SZYBKO then return t end
	local x = math.clamp(t, 0, N * KROK) / KROK
	local i = math.min(N - 1, math.floor(x))
	return G[i] + (G[i + 1] - G[i]) * (x - i) + math.max(0, t - N * KROK)
end
function T.scena(g)
	if T.SZYBKO then return math.max(0, g) end
	if g <= 0 then return 0 elseif g >= G[N] then return N * KROK + g - G[N] end
	local a, b = 0, N
	while b - a > 1 do
		local s = (a + b) // 2
		if G[s] <= g then a = s else b = s end
	end
	return (a + (g - G[a]) / (G[b] - G[a])) * KROK
end
T.LOT = { T.gra(Czas.U1), T.gra(Czas.KON) }
T.BRAMKA = T.gra(if Czas.GOL then Czas.U2 else Czas.LAP)
T.BOJ = T.gra(Czas.BOJ) -- siły zaczynają maleć, a plansze przesuwać się na boki
-- (scena) „TAP TAP TAP!!!”: od … do rozciąga się na całe okno stukania, w chwili `zamiana` drugi wynik wchodzi za pierwszy (init.client). Stoją już obie plansze i obie liczby,
-- a oba wyniki wyglądają jeszcze tak samo. W krótkim pojedynku to zamach tuż przed kopnięciem, bo lot piłki zależy tam od wyniku.
T.TAP = if T.SZYBKO then { od = 0.84, do_ = 0.93, zamiana = 0.94 } else { od = 6.25, do_ = 7.15, zamiana = 7.34 }
T.NAPIS = T.gra(Czas.NAPIS)
T.SPOKOJ = T.gra(if T.SZYBKO then Czas.NAPIS + 0.75 else Czas.NAPIS + 1.0 + FINAL)
T.DZIEN = Czas.DZIEN or 12.9 + FINAL -- (scena) od tej chwili nad boisko wraca dzień
T.KONIEC = T.gra(KONIEC)
T.KONIEC_SCENY = KONIEC
return T
