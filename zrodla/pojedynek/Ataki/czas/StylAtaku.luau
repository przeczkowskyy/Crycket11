-- Zero Hour: wygląd planszy strzelca (ciemna morska zieleń i mosiądz) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Zero Hour", moc = 84000,
	pasy = { { 0, RGB(255, 226, 150) }, { 0.08, RGB(24, 126, 124) }, { 0.9, RGB(14, 82, 88) }, { 2.0, RGB(8, 44, 54) }, { 4.3, RGB(20, 86, 90) } },
	linie = { RGB(64, 176, 168), RGB(255, 214, 124), RGB(30, 128, 128), RGB(4, 30, 38) },
	slonce = { RGB(255, 236, 178), RGB(238, 172, 70) },
	pismo = { RGB(255, 254, 240), RGB(255, 222, 140), RGB(222, 150, 48), RGB(128, 74, 22), RGB(6, 34, 42) },
	sw = RGB(255, 206, 110),
	blysk = { RGB(255, 248, 224), RGB(255, 210, 120) }, -- zalewa planszę, gdy ta strona przegrywa
}
