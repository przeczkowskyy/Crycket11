-- Supernova Lion: wygląd planszy strzelca (granat nocy, malina i złoto grzywy) i dane skilla. Jedyny strzał MYTHIC, dlatego najwyższa moc.
local RGB = Color3.fromRGB
return {
	NAZWA = "Supernova Lion", moc = 152000,
	pasy = { { 0, RGB(255, 236, 160) }, { 0.08, RGB(255, 186, 40) }, { 0.9, RGB(206, 34, 104) }, { 2.0, RGB(74, 16, 82) }, { 4.3, RGB(146, 26, 100) } },
	linie = { RGB(255, 206, 84), RGB(255, 240, 200), RGB(255, 92, 158), RGB(36, 8, 58) },
	slonce = { RGB(255, 240, 176), RGB(255, 178, 48) },
	pismo = { RGB(255, 252, 228), RGB(255, 208, 72), RGB(232, 70, 60), RGB(132, 18, 88), RGB(34, 8, 52) },
	sw = RGB(255, 200, 88),
	blysk = { RGB(255, 246, 214), RGB(255, 198, 92) }, -- zalewa planszę, gdy ta strona przegrywa
}
