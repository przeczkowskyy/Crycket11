-- Własne chwile obrony „Event Horizon” (reszta w Czas.luau): czyta je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
return {
	KRAG = 2.93, -- krąg na murawie narysowany (zaczyna się w Czas.KL)
	WZLOT = 3.02, -- krąg odrywa się od ziemi i rośnie w pierścień
	OTWARCIE = 3.62, -- przestrzeń zapada się i pęka: czarna kula
	KSIEZYCE = 4.02, -- z dziury wypadają dwa księżyce i obiegają ją w przeciwne strony; w Czas.KON klaszczą na piłce
	KROPKA = if Czas.GOL then 1e3 else 11.62, -- (obrona) dziura znika w punkcie
	LAPA = if Czas.GOL then 1e3 else 12.00, -- (obrona) piłka zawisa nad łapą jak planeta
	LADUJE = if Czas.GOL then 12.56 else 1e3, -- (gol) bramkarz spada z orbity na pupę
	ORBITA = { x = 5.3, y = 5.0, z = 8.6, r = 2.7, od = 10.98 }, -- (gol) wokół czego krąży bramkarz, w układzie U.STOI (klucze Bramkarz.luau)
}
