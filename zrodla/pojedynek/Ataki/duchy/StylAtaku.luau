-- Phantom Parade: wygląd planszy strzelca (nocny fiolet i limonka) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Phantom Parade", moc = 168000,
	FINAL = 0.9, -- Tempo.luau: olbrzymi duch połyka bramkę i rozjaśnia się w naturalnym tempie
	pasy = { { 0, RGB(244, 255, 214) }, { 0.08, RGB(180, 255, 130) }, { 0.9, RGB(150, 84, 236) }, { 2.0, RGB(44, 20, 92) }, { 4.3, RGB(96, 48, 178) } },
	linie = { RGB(196, 255, 106), RGB(250, 240, 255), RGB(190, 140, 255), RGB(28, 14, 58) },
	slonce = { RGB(236, 255, 180), RGB(154, 238, 64) },
	pismo = { RGB(250, 255, 236), RGB(190, 255, 120), RGB(134, 70, 220), RGB(80, 36, 152), RGB(28, 14, 58) },
	sw = RGB(190, 255, 130),
	blysk = { RGB(246, 255, 226), RGB(190, 140, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
