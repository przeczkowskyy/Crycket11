-- Final Chapter: wygląd planszy strzelca (tusz, papier, jedna czerwień i złoto) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Final Chapter", moc = 262000, -- najsilniejszy strzał w grze
	FINAL = 1.5, -- Tempo.luau: rozdarcie kartki, powrót barw i wstążka grają w naturalnym tempie
	pasy = { { 0, RGB(255, 252, 244) }, { 0.08, RGB(224, 36, 48) }, { 0.9, RGB(238, 232, 222) }, { 2.0, RGB(134, 128, 144) }, { 4.3, RGB(26, 22, 32) } },
	linie = { RGB(20, 16, 26), RGB(255, 252, 244), RGB(224, 36, 48), RGB(12, 10, 14) },
	slonce = { RGB(224, 36, 48), RGB(150, 18, 34) },
	pismo = { RGB(255, 253, 246), RGB(255, 214, 120), RGB(224, 36, 48), RGB(140, 16, 32), RGB(12, 10, 14) },
	sw = RGB(255, 248, 236),
	blysk = { RGB(255, 252, 244), RGB(226, 218, 206) }, -- zalewa planszę, gdy ta strona przegrywa
}
