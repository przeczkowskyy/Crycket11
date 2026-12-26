-- Prism Overdrive: wygląd planszy strzelca (granat z banera, biały kryształ i barwy tęczy) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Prism Overdrive", moc = 87400,
	pasy = { { 0, RGB(255, 255, 255) }, { 0.08, RGB(206, 196, 255) }, { 0.9, RGB(74, 56, 190) }, { 2.0, RGB(36, 26, 112) }, { 4.3, RGB(58, 44, 160) } },
	linie = { RGB(255, 92, 122), RGB(255, 222, 80), RGB(72, 200, 255), RGB(20, 12, 76) },
	slonce = { RGB(240, 236, 255), RGB(176, 164, 255) },
	pismo = { RGB(255, 255, 255), RGB(196, 236, 255), RGB(236, 74, 176), RGB(112, 52, 214), RGB(22, 14, 80) },
	sw = RGB(226, 214, 255),
	blysk = { RGB(255, 253, 255), RGB(196, 224, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
