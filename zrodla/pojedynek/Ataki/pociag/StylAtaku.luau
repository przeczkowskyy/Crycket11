-- Bullet Express: wygląd planszy strzelca (karmin, biel i złoto okien) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Bullet Express", moc = 118000,
	pasy = { { 0, RGB(255, 244, 236) }, { 0.08, RGB(255, 190, 52) }, { 0.9, RGB(226, 38, 52) }, { 2.0, RGB(92, 10, 34) }, { 4.3, RGB(156, 20, 46) } },
	linie = { RGB(255, 206, 84), RGB(255, 246, 240), RGB(255, 96, 84), RGB(58, 6, 28) },
	slonce = { RGB(255, 240, 220), RGB(255, 178, 70) },
	pismo = { RGB(255, 255, 250), RGB(255, 222, 186), RGB(228, 44, 54), RGB(150, 16, 44), RGB(48, 6, 26) },
	sw = RGB(255, 214, 150),
	blysk = { RGB(255, 250, 240), RGB(255, 150, 110) }, -- zalewa planszę, gdy ta strona przegrywa
}
