-- Typhoon Drill: wygląd planszy strzelca (głęboka morska zieleń, mięta i biel wstęg wiatru) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Typhoon Drill", moc = 91400,
	FINAL = 0.9, -- Tempo.luau: tajfun rozkręca się i rozbłyska w naturalnym tempie
	pasy = { { 0, RGB(232, 255, 250) }, { 0.08, RGB(84, 232, 210) }, { 0.9, RGB(22, 158, 150) }, { 2.0, RGB(6, 58, 72) }, { 4.3, RGB(26, 176, 164) } },
	linie = { RGB(140, 250, 230), RGB(240, 255, 252), RGB(40, 180, 168), RGB(4, 38, 50) },
	slonce = { RGB(226, 255, 248), RGB(96, 236, 214) },
	pismo = { RGB(255, 255, 255), RGB(160, 250, 232), RGB(24, 160, 150), RGB(8, 92, 100), RGB(4, 38, 50) },
	sw = RGB(130, 246, 226),
	blysk = { RGB(240, 255, 252), RGB(120, 240, 220) }, -- zalewa planszę, gdy ta strona przegrywa
}
