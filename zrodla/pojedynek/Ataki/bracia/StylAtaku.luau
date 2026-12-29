-- Red Thread: wygląd planszy strzelca (czerwień nitki i granat brata) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Red Thread", moc = 77000,
	FINAL = 1.0, -- Tempo.luau: kokarda i przybita piątka grają w naturalnym tempie
	DZIEN = 11.74, -- Tempo.luau: (gol) barwy wracają falą od bramki razem z kokardą
	pasy = { { 0, RGB(255, 226, 216) }, { 0.08, RGB(255, 56, 66) }, { 0.9, RGB(172, 16, 44) }, { 2.0, RGB(58, 20, 58) }, { 4.3, RGB(40, 48, 108) } },
	linie = { RGB(255, 112, 112), RGB(255, 226, 216), RGB(255, 50, 60), RGB(26, 16, 44) },
	slonce = { RGB(255, 160, 146), RGB(255, 60, 68) },
	pismo = { RGB(255, 255, 255), RGB(255, 200, 194), RGB(238, 36, 52), RGB(132, 8, 36), RGB(36, 6, 26) },
	sw = RGB(255, 70, 80),
	blysk = { RGB(255, 242, 238), RGB(255, 120, 120) }, -- zalewa planszę, gdy ta strona przegrywa
}
