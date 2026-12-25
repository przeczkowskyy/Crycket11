-- Nine Lives: wygląd planszy strzelca (karmin i ogień) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Nine Lives", moc = 81600,
	pasy = { { 0, RGB(255, 150, 60) }, { 0.08, RGB(214, 38, 52) }, { 0.9, RGB(150, 16, 58) }, { 2.0, RGB(92, 10, 62) }, { 4.3, RGB(150, 24, 84) } },
	linie = { RGB(255, 110, 50), RGB(255, 190, 80), RGB(230, 50, 80), RGB(70, 6, 44) },
	slonce = { RGB(255, 176, 56), RGB(250, 104, 34) },
	pismo = { RGB(255, 252, 224), RGB(255, 206, 84), RGB(244, 84, 24), RGB(170, 20, 40), RGB(52, 6, 34) },
	sw = RGB(255, 120, 40),
	blysk = { RGB(255, 246, 214), RGB(255, 190, 90) }, -- zalewa planszę, gdy ta strona przegrywa
}
