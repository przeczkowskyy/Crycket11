-- Neon Ronin: wygląd planszy bramkarza (noc NEON CITY, róż i cyjan), styk z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
return {
	NAZWA = "Neon Ronin", moc = 214600,
	PK = V3(0.2, 3.8, 5.0), -- środek piłki w siłowaniu, w układzie bramki: na środku siatki rozpiętej przed bramką
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić samuraja za bramką
	pasy = { { 0, RGB(255, 206, 240) }, { 0.08, RGB(255, 74, 180) }, { 0.9, RGB(52, 38, 128) }, { 2.0, RGB(22, 12, 58) }, { 4.3, RGB(36, 24, 96) } },
	linie = { RGB(255, 120, 206), RGB(190, 250, 255), RGB(60, 232, 255), RGB(12, 6, 36) },
	slonce = { RGB(170, 248, 255), RGB(40, 176, 236) },
	pismo = { RGB(255, 255, 255), RGB(255, 178, 228), RGB(255, 74, 180), RGB(140, 34, 160), RGB(16, 8, 46) },
	sw = RGB(150, 226, 255),
	blysk = { RGB(255, 255, 255), RGB(255, 150, 220) },
}
