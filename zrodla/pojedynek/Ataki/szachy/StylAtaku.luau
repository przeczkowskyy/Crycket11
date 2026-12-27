-- Royal Checkmate: wygląd planszy strzelca (głęboka śliwka, złoto korony i czerwień płaszcza) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Royal Checkmate", moc = 196000,
	FINAL = 1.1, -- Tempo.luau: królowa kołysze się i świeci w naturalnym tempie
	pasy = { { 0, RGB(255, 244, 206) }, { 0.08, RGB(255, 200, 70) }, { 0.9, RGB(150, 54, 150) }, { 2.0, RGB(44, 14, 62) }, { 4.3, RGB(96, 34, 118) } },
	linie = { RGB(255, 214, 104), RGB(255, 248, 232), RGB(190, 104, 236), RGB(30, 10, 44) },
	slonce = { RGB(255, 240, 186), RGB(255, 190, 70) },
	pismo = { RGB(255, 253, 240), RGB(255, 214, 104), RGB(150, 52, 150), RGB(86, 26, 98), RGB(30, 8, 42) },
	sw = RGB(255, 220, 130),
	blysk = { RGB(255, 250, 228), RGB(255, 214, 110) }, -- zalewa planszę, gdy ta strona przegrywa
}
