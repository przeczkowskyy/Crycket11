-- Pufferfish Panic: wygląd planszy strzelca (słoneczna rafa: żółć, turkus i koral) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Pufferfish Panic", moc = 92000,
	FINAL = 1.25, -- Tempo.luau: korek w bramce, lot puszczonego balonu i lądowanie na głowie kotka grają w naturalnym tempie
	WOLNO = { { 7.50, 3.3 }, { 8.10, 1.9 }, { 8.55, 1.4 }, { 8.90, 1.0 }, { 9.60, 1.0 }, { 9.85, 2.0 } }, -- Tempo.luau: ryba maleje, kotek dmucha w rurkę; bez tego trwało to w grze trzy klatki
	-- Starcie.luau: liczby opowiadają to samo co obraz. Powietrze ucieka i atak leci w dół, kotek dmucha i wszystko się odwraca. Zasady pól: Ataki/skrzydla/StylAtaku.luau.
	SILY = {
		Gol = {
			przegrywa = { { 0, 1 }, { 0.35, 0.985 }, { 0.85, 0.965 }, { 1.30, 0.955 }, { 1.62, 0.945 }, { 1.90, 0.80 }, { 2.16, 0.56 }, { 2.40, 0.26 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.20, 0.04 }, { 0.55, 0.50 }, { 0.95, 0.86 }, { 1.25, 0.90 }, { 1.65, 0.915 }, { 2.20, 0.95 }, { 2.71, 0.985 }, { 3.0, 1 } },
			zrywy = { 7.38, 7.74, 9.50 }, zasieg = 0.5,
		},
		Obrona = {
			przegrywa = { { 0, 1 }, { 0.20, 0.98 }, { 0.55, 0.62 }, { 0.95, 0.42 }, { 1.25, 0.385 }, { 1.65, 0.375 }, { 2.20, 0.33 }, { 2.50, 0.10 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.35, 0.03 }, { 0.85, 0.07 }, { 1.30, 0.09 }, { 1.64, 0.11 }, { 1.90, 0.32 }, { 2.16, 0.60 }, { 2.40, 0.84 }, { 2.71, 0.96 }, { 3.0, 1 } },
			zrywy = { 7.74, 9.50, 9.90 }, zasieg = 0.5,
		},
	},
	pasy = { { 0, RGB(255, 250, 214) }, { 0.08, RGB(255, 214, 72) }, { 0.9, RGB(22, 176, 196) }, { 2.0, RGB(8, 58, 104) }, { 4.3, RGB(16, 128, 160) } },
	linie = { RGB(255, 222, 92), RGB(236, 255, 246), RGB(255, 122, 92), RGB(6, 34, 62) },
	slonce = { RGB(255, 246, 170), RGB(255, 196, 62) },
	pismo = { RGB(255, 255, 240), RGB(255, 226, 96), RGB(255, 138, 74), RGB(18, 112, 146), RGB(6, 34, 62) },
	sw = RGB(120, 240, 236),
	blysk = { RGB(255, 252, 224), RGB(120, 232, 232) }, -- zalewa planszę, gdy ta strona przegrywa
}
