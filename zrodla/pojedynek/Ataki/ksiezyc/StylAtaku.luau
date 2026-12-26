-- Moonfall Howl: wygląd planszy strzelca (granat nocy, błękit wilczego kaptura i krem pełni) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Moonfall Howl", moc = 176000,
	FINAL = 0.9, -- Tempo.luau: księżyc spada w naturalnym tempie, a pył ma czas opaść
	pasy = { { 0, RGB(255, 244, 206) }, { 0.08, RGB(255, 206, 110) }, { 0.9, RGB(72, 98, 214) }, { 2.0, RGB(14, 20, 62) }, { 4.3, RGB(38, 48, 132) } },
	linie = { RGB(255, 236, 160), RGB(255, 250, 230), RGB(130, 160, 255), RGB(8, 12, 44) },
	slonce = { RGB(255, 244, 206), RGB(246, 204, 128) },
	pismo = { RGB(255, 252, 236), RGB(255, 222, 140), RGB(70, 90, 190), RGB(28, 36, 104), RGB(10, 14, 48) },
	sw = RGB(255, 226, 150),
	blysk = { RGB(255, 250, 230), RGB(255, 222, 140) }, -- zalewa planszę, gdy ta strona przegrywa
}
