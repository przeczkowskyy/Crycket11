-- High Noon: wygląd planszy strzelca (zachód słońca: żółć, pomarańcz, ceglana czerwień) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "High Noon", moc = 204000,
	FINAL = 1.3, -- Tempo.luau: kapelusz ma wylądować na głowie kotka w naturalnym tempie
	pasy = { { 0, RGB(255, 236, 170) }, { 0.08, RGB(255, 180, 60) }, { 0.9, RGB(232, 92, 34) }, { 2.0, RGB(110, 32, 24) }, { 4.3, RGB(168, 58, 30) } },
	linie = { RGB(255, 190, 84), RGB(255, 240, 190), RGB(255, 112, 44), RGB(70, 22, 14) },
	slonce = { RGB(255, 238, 160), RGB(255, 168, 52) },
	pismo = { RGB(255, 250, 224), RGB(255, 190, 84), RGB(196, 70, 26), RGB(124, 38, 20), RGB(56, 18, 10) },
	sw = RGB(255, 200, 110),
	blysk = { RGB(255, 244, 206), RGB(255, 180, 80) }, -- zalewa planszę, gdy ta strona przegrywa
}
