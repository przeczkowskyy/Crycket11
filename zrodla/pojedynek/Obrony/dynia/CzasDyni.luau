-- Własne chwile obrony „Pumpkin Reaper” (reszta w Czas.luau): czyta je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
local GOL = Czas.GOL
return {
	PNACZA = 2.52, -- z murawy wyrywają się pnącza (bramkarz pstryka w Czas.KL)
	DYNKI = 2.84, -- na murawie wyskakują trzy małe dynie z buźką
	WSTAJE = 3.20, -- za bramką wstaje olbrzym w kapturze, na razie ciemny
	OCZY = 3.68, -- zapalają się oczy i buzia
	ZAMACH = 3.88, -- bierze zamach kosą nad głową
	TNIE = 4.10, -- kosa idzie łukiem przez lewą stronę
	WBITA = 4.36, -- ostrze wbija się w murawę i zostaje; olbrzym szarpie i puszcza
	PUSZCZA = 4.64,
	SKOK = 4.70, -- widzi piłkę i rzuca się na nią z otwartą paszczą; w Czas.KON zatrzaskuje zęby
	PEKA = { 10.46, 10.64, 10.80 }, -- (gol) światło rozsadza skórkę: kolejne szwy
	OPADA = if GOL then 11.02 else 1e3, -- (gol) płaszcz opada pusty
	GLOWA = if GOL then 11.98 else 1e3, -- (gol) pokrywka z ogonkiem spada bramkarzowi na głowę
	OCZKA = if GOL then 12.55 else 1e3, -- (gol) w pustym kapturze mrugają oczy
	GLASZCZE = if GOL then 1e3 else 12.14, -- (obrona) bramkarz głaszcze olbrzyma
	DOSC = if GOL then 1e3 else 13.86, -- (obrona) koniec głaskania; w Czas.RZUT olbrzym wypluwa piłkę
	ODWROT = if GOL then 1e3 else 14.58, -- (obrona) olbrzym zapada się w ziemię
}
