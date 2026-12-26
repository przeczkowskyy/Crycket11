-- Własne chwile obrony „Avalanche Yeti” (reszta w Czas.luau): czyta je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
return {
	LAWINA = 2.92, -- za bramką wzbierają trzy garby śniegu, po bokach strzelają sople (murawa pęka w Czas.KL)
	WSTAJE = 3.32, -- ze śniegu wyrasta yeti
	OCZY = 3.90, -- zapalają się oczy
	RYK = 4.20, -- ryczy z rozłożonymi rękami; w Czas.KON zamyka piłkę w dłoniach
	ZAMARZA = if Czas.GOL then 1e3 else 11.05, -- (obrona) piłka w dłoniach obrasta bryłą lodu
	PUSZCZA = if Czas.GOL then 1e3 else 11.42, -- (obrona) unosi bryłę i puszcza; w Czas.LAP bryła wbija się w murawę
	OPARTY = if Czas.GOL then 1e3 else 12.02, -- (obrona) bramkarz opiera się o bryłę
	ODWROT = if Czas.GOL then 1e3 else 12.95, -- (obrona) yeti zapada się w śnieg
	ROZSYP = if Czas.GOL then 11.28 else 1e3, -- (gol) po dłoniach sypią się ręce, potem tułów, łeb spada na zaspę za bramką
	ZASYP = if Czas.GOL then 11.92 else 1e3, -- (gol) resztka lawiny przysypuje bramkarza
	BRYLA = Vector3.new(2.5, 1.60, 8.4), -- (obrona) gdzie leży bryła z piłką (układ bramki)
}
