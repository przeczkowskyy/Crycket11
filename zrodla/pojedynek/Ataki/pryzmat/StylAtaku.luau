-- Prism Overdrive: wygląd planszy strzelca i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Prism Overdrive", moc = 66800,
	pasy = { { 0, RGB(255, 170, 236) }, { 0.08, RGB(222, 34, 158) }, { 0.9, RGB(142, 16, 132) }, { 2.0, RGB(78, 12, 112) }, { 4.3, RGB(132, 26, 150) } },
	linie = { RGB(255, 96, 206), RGB(120, 150, 255), RGB(190, 90, 255), RGB(50, 6, 80) },
	slonce = { RGB(255, 176, 240), RGB(196, 84, 255) },
	pismo = { RGB(255, 250, 255), RGB(255, 178, 238), RGB(238, 48, 184), RGB(120, 24, 170), RGB(38, 6, 60) },
	sw = RGB(255, 84, 204),
	blysk = { RGB(255, 240, 252), RGB(255, 130, 220) }, -- zalewa planszę, gdy ta strona przegrywa
}
