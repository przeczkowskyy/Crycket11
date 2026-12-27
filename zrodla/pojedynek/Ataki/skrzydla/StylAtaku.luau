-- Butterfly Effect: wygląd planszy strzelca (ciemny szmaragd, mięta, limonka i złoto, jak na banerze) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Butterfly Effect", moc = 131000,
	FINAL = 1.0, -- Tempo.luau: olbrzym nad bramką, mrugnięcie i motylek na nosie grają w naturalnym tempie
	WOLNO = { { 7.50, 3.3 }, { 8.30, 1.7 }, { 8.90, 1.5 }, { 9.25, 1.0 }, { 9.42, 0.9 }, { 9.65, 2.2 } }, -- Tempo.luau: olbrzym gaśnie, cisza, drugie maleńkie machnięcie; bez tego trwało w grze jedną klatkę
	-- Starcie.luau: liczby opowiadają to samo co obraz. Olbrzym gaśnie i atak leci w dół, w ciszy obrona stoi wysoko i wygląda na zwycięzcę, a po drugim machnięciu wszystko się odwraca.
	-- przegrywa, wygrywa: { sekundy sceny od 7,35, udział } jak w Starcie.luau; zrywy: chwile sceny (pierwszy i trzeci pcha planszę przegranego, drugi planszę zwycięzcy);
	-- zasieg: ile zwykłego wychylenia plansz; przy pełnym kotkowi ucinało oko, gdy patrzy na motylka
	SILY = {
		Gol = {
			przegrywa = { { 0, 1 }, { 0.35, 0.985 }, { 0.85, 0.965 }, { 1.30, 0.955 }, { 2.04, 0.945 }, { 2.16, 0.74 }, { 2.34, 0.44 }, { 2.50, 0.20 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.20, 0.04 }, { 0.55, 0.50 }, { 0.95, 0.86 }, { 1.25, 0.90 }, { 2.05, 0.915 }, { 2.35, 0.95 }, { 2.71, 0.985 }, { 3.0, 1 } },
			zrywy = { 7.38, 7.74, 9.46 }, zasieg = 0.5,
		},
		Obrona = {
			przegrywa = { { 0, 1 }, { 0.20, 0.98 }, { 0.55, 0.62 }, { 0.95, 0.42 }, { 1.25, 0.385 }, { 2.05, 0.375 }, { 2.30, 0.34 }, { 2.50, 0.10 }, { 2.62, 0 } },
			wygrywa = { { 0, 0 }, { 0.35, 0.03 }, { 0.85, 0.07 }, { 1.30, 0.09 }, { 2.04, 0.11 }, { 2.18, 0.45 }, { 2.36, 0.80 }, { 2.71, 0.96 }, { 3.0, 1 } },
			zrywy = { 7.74, 9.46, 9.90 }, zasieg = 0.5,
		},
	},
	pasy = { { 0, RGB(255, 246, 170) }, { 0.08, RGB(43, 235, 172) }, { 0.9, RGB(14, 122, 92) }, { 2.0, RGB(6, 44, 48) }, { 4.3, RGB(12, 104, 86) } },
	linie = { RGB(124, 246, 96), RGB(244, 255, 190), RGB(255, 200, 54), RGB(5, 30, 36) },
	slonce = { RGB(255, 236, 120), RGB(255, 178, 30) },
	pismo = { RGB(250, 255, 224), RGB(134, 246, 96), RGB(16, 160, 116), RGB(6, 74, 74), RGB(4, 26, 34) },
	sw = RGB(120, 255, 190),
	blysk = { RGB(246, 255, 214), RGB(120, 240, 150) }, -- zalewa planszę, gdy ta strona przegrywa
}
