-- Abyss Breaker: wygląd planszy strzelca (czerń nieba, złoto gwiazdozbioru, lazur morza) i dane skilla. Jedyny strzał SECRET, dlatego najwyższa moc.
local RGB = Color3.fromRGB
return {
	NAZWA = "Abyss Breaker", moc = 198000,
	FINAL = 1.5, -- Tempo.luau: skok nad bramką i gwiazdozbiór grają w naturalnym tempie
	pasy = { { 0, RGB(255, 236, 170) }, { 0.08, RGB(255, 190, 56) }, { 0.9, RGB(40, 66, 214) }, { 2.0, RGB(12, 12, 46) }, { 4.3, RGB(26, 30, 112) } },
	linie = { RGB(124, 240, 232), RGB(255, 244, 214), RGB(92, 178, 255), RGB(10, 8, 40) },
	slonce = { RGB(150, 246, 240), RGB(62, 128, 246) },
	pismo = { RGB(255, 252, 236), RGB(255, 214, 104), RGB(36, 34, 78), RGB(14, 12, 44), RGB(6, 5, 24) },
	sw = RGB(140, 214, 255),
	blysk = { RGB(226, 255, 248), RGB(124, 220, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
