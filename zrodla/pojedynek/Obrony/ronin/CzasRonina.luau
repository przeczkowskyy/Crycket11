-- Własne chwile obrony „Neon Ronin” (reszta w Czas.luau): czyta je Obrona.luau i Bramkarz.luau.
local Czas = require(script.Parent.Czas)
return {
	BLYSNIE = 3.44, -- klinga wychodzi z pochwy i zapala się na całą długość
	HOLO = 3.56, -- za bramką włącza się hologram: najpierw jasna kreska, potem rozciąga się w samuraja
	OCZY = 4.00, -- zapalają się jego oczy
	CISZA = 4.34, -- wszystko nieruchomieje
	CIECIE = 4.76, -- jedno cięcie (0,12 s), po nim w powietrzu zostaje sama cienka kreska aż do Czas.KON
	KLATKA = if Czas.GOL then 1e3 else 11.30, -- (obrona) siatka zwinęła się w klatkę wokół piłki
	UKLON = if Czas.GOL then 1e3 else 11.22, -- (obrona) hologram zamyka oczy i kłania się
	GASNIE = if Czas.GOL then 1e3 else 11.66, -- (obrona) hologram gaśnie w kresce i punkcie
	LAPA = if Czas.GOL then 1e3 else 12.02, -- (obrona) klatka z piłką zawisa nad łapą
	LADUJE = if Czas.GOL then 11.72 else 1e3, -- (gol) bramkarz siada na pupie z samą rękojeścią
}
