-- Joker's Trick: wygląd planszy strzelca (granat areny, błękit i czerwień błazna) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Joker's Trick", moc = 188000,
	pasy = { { 0, RGB(255, 236, 200) }, { 0.08, RGB(255, 186, 52) }, { 0.9, RGB(226, 46, 74) }, { 2.0, RGB(28, 36, 118) }, { 4.3, RGB(48, 112, 226) } },
	linie = { RGB(110, 180, 255), RGB(255, 226, 150), RGB(236, 70, 96), RGB(16, 20, 74) },
	slonce = { RGB(255, 246, 226), RGB(255, 206, 110) },
	pismo = { RGB(255, 252, 244), RGB(255, 222, 130), RGB(232, 52, 80), RGB(150, 22, 62), RGB(18, 20, 74) },
	sw = RGB(255, 200, 90),
	blysk = { RGB(255, 250, 238), RGB(255, 206, 120) }, -- zalewa planszę, gdy ta strona przegrywa
}
