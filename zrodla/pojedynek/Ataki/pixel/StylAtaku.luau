-- Glitch Break: wygląd planszy strzelca (ciemny fiolet, cyjan i róż jak w zepsutym obrazie) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Glitch Break", moc = 169000,
	pasy = { { 0, RGB(226, 252, 255) }, { 0.08, RGB(84, 232, 255) }, { 0.9, RGB(36, 112, 206) }, { 2.0, RGB(44, 10, 66) }, { 4.3, RGB(150, 26, 118) } },
	linie = { RGB(255, 70, 176), RGB(206, 250, 255), RGB(60, 200, 255), RGB(28, 8, 46) },
	slonce = { RGB(255, 96, 190), RGB(146, 34, 150) },
	pismo = { RGB(250, 255, 255), RGB(130, 242, 255), RGB(42, 156, 236), RGB(196, 30, 140), RGB(34, 8, 50) },
	sw = RGB(90, 240, 255),
	blysk = { RGB(232, 252, 255), RGB(255, 96, 190) }, -- zalewa planszę, gdy ta strona przegrywa
}
