-- Solar Chariot: wygląd planszy strzelca (ciemne wino, czerwień peleryny i złoto słońca) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Solar Chariot", moc = 182000,
	FINAL = 0.9, -- Tempo.luau: słońce wschodzi i świeci w naturalnym tempie
	pasy = { { 0, RGB(255, 240, 176) }, { 0.08, RGB(255, 196, 60) }, { 0.9, RGB(226, 74, 34) }, { 2.0, RGB(92, 14, 28) }, { 4.3, RGB(158, 30, 34) } },
	linie = { RGB(255, 214, 80), RGB(255, 246, 206), RGB(255, 140, 40), RGB(66, 8, 22) },
	slonce = { RGB(255, 236, 150), RGB(255, 176, 50) },
	pismo = { RGB(255, 250, 220), RGB(255, 214, 80), RGB(220, 66, 30), RGB(140, 28, 30), RGB(60, 8, 20) },
	sw = RGB(255, 206, 90),
	blysk = { RGB(255, 246, 206), RGB(255, 206, 90) }, -- zalewa planszę, gdy ta strona przegrywa
}
