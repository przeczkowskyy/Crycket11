-- Własne chwile obrony „Temple Bellkeeper” (reszta w Czas.luau) i ruch belki: czytają je Obrona.luau i Bramkarz.luau, żeby łapy kota szły razem z belką.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local GOL = Czas.GOL
local PCHN = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 } -- piłka napiera: te same zrywy co na planszach
local C = {
	BELKA = 1.10, -- belka zjeżdża z nieba na linach
	SKOK = 1.26, STOI = 1.62, -- bramkarz doskakuje do niej z boku bramki
	PUK = 2.98, -- pierwsze uderzenie, w powietrze: złote pierścienie lecą w niebo i wołają dzwon
	SPADA = 3.05, LAD = 3.72, -- dzwon spada z nieba i staje na murawie
	LWY = { 3.10, 3.20 }, OCZY = 4.02, -- kamienne lwy wyrastają, potem zapalają im się oczy
	BONG = 4.78, -- belka uderza w dzwon; pierwszy pierścień dochodzi do piłki w Czas.KON
	PCHNIECIA = PCHN,
	UDERZENIA = { PCHN[1] + 0.28, PCHN[2] + 0.28, PCHN[3] + 0.28 }, -- po każdym zrywie piłki belka uderza znowu
	RYSY = { 10.48, 10.66, 10.82 }, -- (gol) spiż pęka; w Czas.KR dzwon odskakuje
	WRACA = if GOL then 11.60 else 1e3, -- (gol) belka wraca i trafia kota w plecy
	SIAD = if GOL then 11.98 else 1e3, -- (gol) bramkarz ląduje na pupie
	FINAL = if GOL then 1e3 else Czas.SM, -- (obrona) ostatnie uderzenie: wielka fala wybija piłkę
	ZNIKA = if GOL then 11.86 else 13.40, -- liny wciągają dzwon do nieba, lwy chowają się w ziemi
}
-- BELKA: odległość czoła od miejsca uderzenia. Trzecia liczba: 0 miękko, większa: rozpędza się do uderzenia, ujemna: odskakuje i zwalnia.
local S = 0.9 -- tu wisi, gdy nic się nie dzieje
local T = { { 0, S }, { 2.36, S }, { 2.78, 2.7, 0 }, { C.PUK, -0.2, 2.2 }, { 3.36, 1.7, -2 }, { 3.85, S, 0 }, { 4.24, S }, { 4.60, 3.0, 0 }, { C.BONG, 0, 2.4 }, { 5.10, 1.7, -2 }, { 5.56, S, 0 } }
for _, u in C.UDERZENIA do
	for _, w in { { u - 0.50, S, 0 }, { u - 0.20, 2.5, 0 }, { u, 0, 2.4 }, { u + 0.24, 1.4, -2 }, { u + 0.40, S, 0 } } do table.insert(T, w) end
end
if not GOL then
	for _, w in { { 10.52, S, 0 }, { 10.80, 3.2, 0 }, { C.FINAL, 0, 2.4 }, { C.FINAL + 0.36, 2.4, -2 }, { C.FINAL + 0.95, 0.5, 0 }, { C.FINAL + 1.55, 1.2, 0 }, { C.FINAL + 2.1, S, 0 } } do table.insert(T, w) end
end
function C.belka(t)
	for i = 2, #T do
		local b = T[i]
		if t < b[1] then
			local a = T[i - 1]
			local x, p = L.udzial(a[1], b[1], t), b[3] or 0
			x = if p == 0 then x * x * (3 - 2 * x) elseif p > 0 then x ^ p else 1 - (1 - x) ^ -p
			return a[2] + (b[2] - a[2]) * x
		end
	end
	return T[#T][2]
end
C.LUZ = S
return C
