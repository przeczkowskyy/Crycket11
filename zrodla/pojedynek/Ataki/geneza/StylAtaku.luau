-- Genesis Paw: wygląd planszy strzelca (gwiezdna czerń, złoto i fiolet galaktyki) i dane skilla. Najrzadszy strzał SECRET, dlatego najwyższa moc.
local RGB = Color3.fromRGB
return {
	NAZWA = "Genesis Paw", moc = 250000,
	FINAL = 1.5, -- Tempo.luau: galaktyka i powolne mrugnięcie grają w naturalnym tempie
	pasy = { { 0, RGB(255, 244, 196) }, { 0.08, RGB(255, 200, 70) }, { 0.9, RGB(86, 44, 176) }, { 2.0, RGB(20, 10, 48) }, { 4.3, RGB(52, 26, 116) } },
	linie = { RGB(255, 206, 96), RGB(255, 246, 216), RGB(178, 112, 255), RGB(14, 8, 34) },
	slonce = { RGB(255, 238, 168), RGB(255, 176, 48) },
	pismo = { RGB(255, 253, 238), RGB(255, 212, 88), RGB(150, 86, 24), RGB(74, 30, 58), RGB(12, 7, 28) },
	sw = RGB(255, 220, 140),
	blysk = { RGB(255, 250, 226), RGB(255, 212, 110) }, -- zalewa planszę, gdy ta strona przegrywa
}
