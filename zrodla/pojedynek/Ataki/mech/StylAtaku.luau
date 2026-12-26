-- Mecha Meow: wygląd planszy strzelca (pomarańcz i stal z błękitem świateł) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Mecha Meow", moc = 124000,
	FINAL = 0.6, -- Tempo.luau: robot ma czas stanąć w triumfie w naturalnym tempie
	pasy = { { 0, RGB(255, 246, 226) }, { 0.08, RGB(96, 220, 255) }, { 0.9, RGB(255, 150, 40) }, { 2.0, RGB(110, 38, 14) }, { 4.3, RGB(196, 84, 20) } },
	linie = { RGB(255, 206, 110), RGB(240, 252, 255), RGB(96, 220, 255), RGB(70, 30, 10) },
	slonce = { RGB(255, 244, 214), RGB(255, 170, 60) },
	pismo = { RGB(255, 255, 250), RGB(255, 220, 160), RGB(255, 140, 34), RGB(196, 78, 14), RGB(64, 26, 8) },
	sw = RGB(255, 200, 120),
	blysk = { RGB(255, 252, 240), RGB(255, 180, 90) }, -- zalewa planszę, gdy ta strona przegrywa
}
