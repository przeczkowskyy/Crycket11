-- Infinite Dream: wygląd planszy strzelca (niebo snu: indygo, lawenda i złote gwiazdy) i dane skilla. Jeden z dwóch najrzadszych strzałów SECRET.
local RGB = Color3.fromRGB
return {
	NAZWA = "Infinite Dream", moc = 260000,
	FINAL = 1.5, -- Tempo.luau: świat składa się jak wachlarz w naturalnym tempie
	pasy = { { 0, RGB(255, 246, 214) }, { 0.08, RGB(255, 214, 104) }, { 0.9, RGB(138, 98, 226) }, { 2.0, RGB(24, 20, 78) }, { 4.3, RGB(66, 52, 158) } },
	linie = { RGB(214, 190, 255), RGB(255, 250, 226), RGB(120, 128, 255), RGB(14, 12, 48) },
	slonce = { RGB(236, 220, 255), RGB(150, 112, 240) },
	pismo = { RGB(255, 254, 246), RGB(214, 190, 255), RGB(74, 84, 216), RGB(44, 34, 120), RGB(14, 12, 48) },
	sw = RGB(236, 226, 255),
	blysk = { RGB(248, 240, 255), RGB(214, 190, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
