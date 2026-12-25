-- Inkborn Dragon: wygląd planszy strzelca i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Inkborn Dragon", moc = 98400,
	pasy = { { 0, RGB(74, 68, 74) }, { 0.08, RGB(30, 27, 33) }, { 0.9, RGB(22, 20, 25) }, { 2.0, RGB(34, 30, 36) }, { 4.3, RGB(70, 64, 70) } },
	linie = { RGB(96, 90, 96), RGB(150, 144, 146), RGB(70, 65, 72), RGB(8, 7, 10) },
	slonce = { RGB(222, 58, 36), RGB(190, 32, 26) },
	pismo = { RGB(252, 244, 226), RGB(236, 214, 178), RGB(226, 58, 36), RGB(166, 26, 22), RGB(14, 12, 16) },
	sw = RGB(255, 90, 50),
	blysk = { RGB(255, 246, 214), RGB(255, 170, 120) }, -- zalewa planszę, gdy ta strona przegrywa
}
