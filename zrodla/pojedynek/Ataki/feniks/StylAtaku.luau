-- Phoenix Flare: wygląd planszy strzelca (ciemne wino, złoto i żar, jak na kaflu skilla) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Phoenix Flare", moc = 112400,
	pasy = { { 0, RGB(255, 240, 168) }, { 0.08, RGB(255, 190, 28) }, { 0.9, RGB(134, 14, 34) }, { 2.0, RGB(62, 6, 32) }, { 4.3, RGB(122, 14, 36) } },
	linie = { RGB(255, 176, 36), RGB(255, 236, 150), RGB(214, 44, 30), RGB(38, 4, 24) },
	slonce = { RGB(255, 232, 130), RGB(255, 158, 24) },
	pismo = { RGB(255, 251, 220), RGB(255, 208, 60), RGB(236, 96, 16), RGB(150, 18, 36), RGB(44, 4, 26) },
	sw = RGB(255, 176, 60),
	blysk = { RGB(255, 250, 222), RGB(255, 196, 84) }, -- zalewa planszę, gdy ta strona przegrywa
}
