-- Twin Dragons: wygląd planszy strzelca (ciemny karmazyn, złoto i jadeit) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Twin Dragons", moc = 188000,
	FINAL = 0.9, -- Tempo.luau: smoki nurkują w bramkę i zieją w nią w naturalnym tempie
	pasy = { { 0, RGB(255, 244, 196) }, { 0.08, RGB(80, 232, 164) }, { 0.9, RGB(20, 132, 100) }, { 2.0, RGB(72, 10, 32) }, { 4.3, RGB(196, 32, 56) } },
	linie = { RGB(255, 208, 84), RGB(255, 246, 214), RGB(80, 232, 164), RGB(58, 8, 28) },
	slonce = { RGB(255, 226, 130), RGB(244, 74, 66) },
	pismo = { RGB(255, 250, 226), RGB(255, 214, 90), RGB(226, 44, 62), RGB(136, 18, 48), RGB(58, 8, 28) },
	sw = RGB(255, 214, 110),
	blysk = { RGB(255, 246, 214), RGB(80, 232, 164) }, -- zalewa planszę, gdy ta strona przegrywa
}
