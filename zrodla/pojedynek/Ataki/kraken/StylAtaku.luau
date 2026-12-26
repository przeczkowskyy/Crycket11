-- Kraken Crush: wygląd planszy strzelca (granat głębiny, fiolet macek, złoto kapitana) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Kraken Crush", moc = 82600,
	FINAL = 0.9, -- Tempo.luau: głowa nad bramką i zmiażdżenie grają w naturalnym tempie
	pasy = { { 0, RGB(255, 226, 150) }, { 0.08, RGB(196, 96, 246) }, { 0.9, RGB(108, 44, 190) }, { 2.0, RGB(20, 22, 84) }, { 4.3, RGB(34, 92, 214) } },
	linie = { RGB(110, 190, 255), RGB(236, 200, 255), RGB(160, 72, 230), RGB(12, 12, 54) },
	slonce = { RGB(190, 214, 255), RGB(66, 126, 246) },
	pismo = { RGB(255, 246, 255), RGB(228, 160, 255), RGB(126, 52, 210), RGB(62, 24, 132), RGB(18, 10, 58) },
	sw = RGB(190, 160, 255),
	blysk = { RGB(246, 232, 255), RGB(196, 130, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
