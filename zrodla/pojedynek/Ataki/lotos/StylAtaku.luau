-- Silent Lotus: wygląd planszy strzelca (czerń, biel i jedna czerwień) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Silent Lotus", moc = 236000,
	FINAL = 1.5, -- Tempo.luau: rozkwit i światło grają w naturalnym tempie
	pasy = { { 0, RGB(255, 252, 246) }, { 0.08, RGB(206, 40, 60) }, { 0.9, RGB(20, 18, 32) }, { 2.0, RGB(8, 7, 14) }, { 4.3, RGB(24, 20, 36) } },
	linie = { RGB(255, 250, 244), RGB(255, 226, 150), RGB(206, 40, 60), RGB(6, 6, 10) },
	slonce = { RGB(214, 38, 58), RGB(132, 18, 40) },
	pismo = { RGB(255, 253, 248), RGB(226, 214, 238), RGB(196, 34, 54), RGB(120, 16, 36), RGB(10, 8, 16) },
	sw = RGB(255, 246, 238),
	blysk = { RGB(255, 253, 248), RGB(230, 218, 250) }, -- zalewa planszę, gdy ta strona przegrywa
}
