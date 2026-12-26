-- Własne chwile obrony „Magma Maw” (reszta w Czas.luau): czyta je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
return {
	DRUGIE = 2.94, -- drugie uderzenie w murawę (pierwsze jest w Czas.KL): pęknięcia strzelają na całą szerokość bramki
	WYLOT = 3.12, -- za bramką z ziemi wychodzi łeb paszczy
	OCZY = 3.98, -- zapalają się oczy
	RYK = 4.30, -- otwiera pysk i rzuca się nad bramką do przodu
	SKALY = 4.42, -- po bokach wyrastają skały, przed bramką żuchwa
	SPLUN = if Czas.GOL then 1e3 else 11.36, -- (obrona) wypluwa piłkę
	ODWROT = if Czas.GOL then 1e3 else 12.60, -- (obrona) cofa się za bramkę i zapada w ziemię
	KIEL = if Czas.GOL then 12.85 else 1e3, -- (gol) wybity kieł spada bramkarzowi na głowę
}
