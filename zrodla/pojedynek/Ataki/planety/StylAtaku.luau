-- Saturn Slingshot: wygląd planszy strzelca (granat nocnego nieba, złoto pierścienia, turkus) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Saturn Slingshot", moc = 126000,
	FINAL = 1.0, -- Tempo.luau: hula-hop dookoła bramki i jazda na Marsie grają w naturalnym tempie
	-- Tempo.luau: rząd planet rozsypuje się i składa (bez tego 0,38 s gry), a cztery buzie w ciszy przed ostatnim uderzeniem widać prawie sekundę (bez tego 0,44 s)
	WOLNO = { { 7.50, 3.3 }, { 7.80, 2.0 }, { 8.30, 1.4 }, { 8.90, 1.0 }, { 9.10, 1.3 }, { 9.45, 2.6 }, { 10.00, 2.8 }, { 10.30, 1.9 }, { 10.48, 0.9 }, { 10.62, 0.55 }, { 10.84, 0.55 }, { 10.92, 1.0 } },
	pasy = { { 0, RGB(255, 240, 190) }, { 0.08, RGB(255, 190, 70) }, { 0.9, RGB(38, 66, 176) }, { 2.0, RGB(14, 22, 84) }, { 4.3, RGB(34, 92, 196) } },
	linie = { RGB(92, 236, 222), RGB(255, 246, 206), RGB(255, 188, 62), RGB(10, 14, 58) },
	slonce = { RGB(255, 226, 130), RGB(255, 158, 52) },
	pismo = { RGB(255, 252, 226), RGB(255, 206, 84), RGB(44, 92, 214), RGB(18, 36, 128), RGB(8, 12, 52) },
	sw = RGB(255, 210, 120),
	blysk = { RGB(255, 248, 220), RGB(255, 206, 104) }, -- zalewa planszę, gdy ta strona przegrywa
}
