-- Thunder Pounce: wygląd planszy strzelca (granat z fioletem, żółć i biel błyskawic) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Thunder Pounce", moc = 81600,
	pasy = { { 0, RGB(255, 246, 170) }, { 0.08, RGB(255, 200, 32) }, { 0.9, RGB(98, 62, 214) }, { 2.0, RGB(48, 28, 132) }, { 4.3, RGB(92, 58, 206) } },
	linie = { RGB(255, 214, 60), RGB(255, 250, 206), RGB(138, 96, 250), RGB(24, 12, 80) },
	slonce = { RGB(255, 246, 180), RGB(255, 204, 48) },
	pismo = { RGB(255, 253, 226), RGB(255, 218, 58), RGB(240, 142, 12), RGB(110, 58, 214), RGB(26, 14, 78) },
	sw = RGB(255, 214, 70),
	blysk = { RGB(255, 251, 220), RGB(255, 222, 96) }, -- zalewa planszę, gdy ta strona przegrywa
}
