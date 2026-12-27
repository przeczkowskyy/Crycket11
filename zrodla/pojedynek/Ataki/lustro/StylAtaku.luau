-- Mirror Maze: wygląd planszy strzelca (fioletowa noc, srebro i lód szkła) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Mirror Maze", moc = 194000,
	pasy = { { 0, RGB(255, 255, 255) }, { 0.08, RGB(222, 232, 255) }, { 0.9, RGB(140, 96, 230) }, { 2.0, RGB(48, 28, 112) }, { 4.3, RGB(104, 66, 196) } },
	linie = { RGB(196, 170, 255), RGB(240, 246, 255), RGB(140, 96, 230), RGB(28, 16, 70) },
	slonce = { RGB(246, 248, 255), RGB(198, 176, 255) },
	pismo = { RGB(255, 255, 255), RGB(222, 232, 255), RGB(160, 122, 240), RGB(92, 56, 182), RGB(30, 18, 76) },
	sw = RGB(206, 190, 255),
	blysk = { RGB(250, 251, 255), RGB(206, 196, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
