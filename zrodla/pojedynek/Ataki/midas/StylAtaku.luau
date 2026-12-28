-- Midas Paw: wygląd planszy strzelca (złoto w sześciu tonach, rubin i róż opuszek na winnej nocy, jak na banerze) i dane skilla. Strzał premium.
local RGB = Color3.fromRGB
return {
	NAZWA = "Midas Paw", moc = 240000,
	FINAL = 1.25, -- Tempo.luau: złoty posąg, zaciśnięta łapa i deszcz monet grają w naturalnym tempie
	pasy = { { 0, RGB(255, 248, 204) }, { 0.08, RGB(255, 204, 62) }, { 0.9, RGB(206, 34, 78) }, { 2.0, RGB(70, 10, 42) }, { 4.3, RGB(150, 22, 62) } },
	linie = { RGB(255, 206, 78), RGB(255, 246, 206), RGB(255, 112, 138), RGB(48, 6, 32) },
	slonce = { RGB(255, 236, 140), RGB(255, 176, 38) },
	pismo = { RGB(255, 253, 232), RGB(255, 212, 74), RGB(224, 128, 20), RGB(136, 18, 52), RGB(40, 6, 28) },
	sw = RGB(255, 214, 110),
	blysk = { RGB(255, 246, 212), RGB(255, 206, 96) }, -- zalewa planszę, gdy ta strona przegrywa
}
