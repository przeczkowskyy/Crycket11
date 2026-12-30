-- UFO Invasion: wygląd planszy strzelca (granatowa noc, limonkowy promień, różowe lampki, srebro) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "UFO Invasion", moc = 92000,
	FINAL = 1.25, -- Tempo.luau: siorbnięcie, wyplucie, krąg w zbożu i wspólny taniec grają w naturalnym tempie
	WOLNO = { { 7.50, 3.3 }, { 8.05, 2.1 }, { 8.60, 1.5 }, { 9.05, 1.1 }, { 9.38, 0.9 }, { 9.70, 2.2 }, { 10.25, 2.2 }, { 10.52, 1.0 }, { 10.66, 0.62 }, { 10.86, 0.62 }, { 10.92, 1.0 } }, -- Tempo.luau: prąd gaśnie, cisza, puk i BONK (bez tego żart trwał w grze trzy klatki), a potem nadymanie policzków
	-- Starcie.luau: liczby opowiadają to samo co obraz: gdy gaśnie prąd, atak leci w dół, a po BONK wszystko się odwraca (klucze jak w skrzydla/StylAtaku.luau)
	SILY = {
		Gol = {
			przegrywa = { { 0, 1 }, { 0.35, 0.985 }, { 0.85, 0.965 }, { 1.30, 0.955 }, { 1.98, 0.945 }, { 2.10, 0.74 }, { 2.30, 0.44 }, { 2.48, 0.20 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.20, 0.04 }, { 0.50, 0.50 }, { 0.85, 0.86 }, { 1.25, 0.90 }, { 1.98, 0.915 }, { 2.30, 0.95 }, { 2.71, 0.985 }, { 3.0, 1 } },
			zrywy = { 7.38, 7.72, 9.40 }, zasieg = 0.5,
		},
		Obrona = {
			przegrywa = { { 0, 1 }, { 0.20, 0.98 }, { 0.50, 0.62 }, { 0.85, 0.42 }, { 1.25, 0.385 }, { 1.98, 0.375 }, { 2.26, 0.34 }, { 2.48, 0.10 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.35, 0.03 }, { 0.85, 0.07 }, { 1.30, 0.09 }, { 1.98, 0.11 }, { 2.12, 0.45 }, { 2.32, 0.80 }, { 2.71, 0.96 }, { 3.0, 1 } },
			zrywy = { 7.72, 9.40, 9.88 }, zasieg = 0.5,
		},
	},
	pasy = { { 0, RGB(244, 255, 206) }, { 0.08, RGB(168, 255, 78) }, { 0.9, RGB(78, 88, 226) }, { 2.0, RGB(32, 28, 110) }, { 4.3, RGB(96, 66, 214) } },
	linie = { RGB(168, 255, 78), RGB(244, 255, 206), RGB(255, 104, 178), RGB(16, 14, 62) },
	slonce = { RGB(226, 255, 170), RGB(150, 236, 84) },
	pismo = { RGB(255, 255, 255), RGB(190, 255, 110), RGB(86, 96, 236), RGB(40, 36, 140), RGB(14, 12, 58) },
	sw = RGB(176, 255, 120),
	blysk = { RGB(246, 255, 224), RGB(178, 255, 120) }, -- zalewa planszę, gdy ta strona przegrywa
}
