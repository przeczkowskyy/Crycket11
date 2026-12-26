-- Frost Comet: wygląd planszy strzelca (mroźny granat, cyjan i biel) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Frost Comet", moc = 74800,
	pasy = { { 0, RGB(226, 250, 255) }, { 0.08, RGB(74, 176, 246) }, { 0.9, RGB(34, 104, 218) }, { 2.0, RGB(16, 48, 136) }, { 4.3, RGB(36, 122, 226) } },
	linie = { RGB(124, 214, 255), RGB(236, 252, 255), RGB(60, 146, 240), RGB(8, 26, 92) },
	slonce = { RGB(236, 252, 255), RGB(140, 220, 255) },
	pismo = { RGB(255, 255, 255), RGB(176, 236, 255), RGB(44, 144, 246), RGB(22, 72, 190), RGB(8, 24, 84) },
	sw = RGB(120, 214, 255),
	blysk = { RGB(246, 253, 255), RGB(140, 220, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
