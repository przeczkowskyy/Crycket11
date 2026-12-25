-- Sonic Fracture: wygląd planszy strzelca i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Sonic Fracture", moc = 64200,
	pasy = { { 0, RGB(255, 150, 230) }, { 0.10, RGB(140, 70, 220) }, { 0.55, RGB(62, 34, 140) }, { 1.3, RGB(44, 24, 104) }, { 2.6, RGB(84, 44, 170) }, { 4.3, RGB(110, 170, 250) } },
	linie = { RGB(120, 226, 255), RGB(255, 160, 232), RGB(150, 120, 255), RGB(26, 12, 70) },
	slonce = { RGB(120, 220, 255), RGB(150, 110, 255) },
	pismo = { RGB(255, 250, 255), RGB(255, 190, 242), RGB(96, 206, 255), RGB(140, 76, 236), RGB(30, 12, 62) },
	sw = RGB(120, 226, 255),
	blysk = { RGB(250, 246, 255), RGB(190, 150, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
