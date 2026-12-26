-- Własne chwile obrony „Golden Gates” (reszta w Czas.luau): czytają je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
return {
	LUK = Czas.KL, -- bramkarz rozkłada łapy, nad nim zapala się złoty łuk
	LECI = 3.02, STOI = 3.62, -- łuk odlatuje nad bramkę, rośnie i siada na kolumnach
	KOLUMNY = { 3.12, 3.22 }, SKRZYDLA = 3.32, POSAGI = { 3.40, 3.52 }, -- co kiedy wyrasta z chmur (lewa, prawa strona ekranu)
	OCZY = 4.14, -- kotom zapalają się oczy, rozkładają skrzydła; z otwartych wrót leje się światło
	ZAMACH = 4.70, TRZASK = 4.95, -- skrzydła wrót biorą zamach i zatrzaskują się tuż przed piłką
	PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }, -- piłka napiera: te same zrywy co na planszach
	PEKA = { 10.48, 10.66, 10.82 }, -- (gol) zamek trzeszczy; w Czas.KR pęka
	SIAD = if Czas.GOL then 11.62 else 1e3, -- (gol) bramkarz ląduje na pupie
	GLOWA = if Czas.GOL then 12.04 else 1e3, -- (gol) zamek spada mu na głowę
	WYSKOK = if Czas.GOL then 1e3 else 11.34, -- (obrona) wrota odbijają piłkę jak trampolina prosto do łap (Czas.LAP)
	ZNIKA = if Czas.GOL then 11.98 else 13.40, -- wrota zapadają się w chmury
}
