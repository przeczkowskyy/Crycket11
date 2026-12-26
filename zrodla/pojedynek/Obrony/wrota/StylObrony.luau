-- Golden Gates: wygląd planszy bramkarza (lazur i złoto Sky Olympus), miejsce wrót, styk z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
local PROG, WROTA = 0.8, 5.0 -- wysokość progu i odległość wrót od linii bramki (układ U.BRAMA)
local SLONCE = V3(0, PROG + 12 * 0.35, WROTA) -- środek słońca na wrotach
return {
	NAZWA = "Golden Gates", moc = 742000,
	PK = SLONCE + V3(0, 0, 0.35 + 0.90), -- środek piłki w siłowaniu, w układzie bramki: w gnieździe słońca, na granatowej tarczy
	SLONCE = SLONCE, PROG = PROG, WROTA = WROTA,
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić kolumny i łuk
	pasy = { { 0, RGB(255, 250, 224) }, { 0.08, RGB(255, 200, 62) }, { 0.9, RGB(58, 120, 226) }, { 2.0, RGB(26, 62, 158) }, { 4.3, RGB(44, 96, 204) } },
	linie = { RGB(130, 200, 255), RGB(255, 226, 130), RGB(84, 150, 244), RGB(16, 30, 92) },
	slonce = { RGB(255, 226, 130), RGB(255, 178, 48) },
	pismo = { RGB(255, 255, 246), RGB(255, 236, 164), RGB(255, 190, 52), RGB(206, 116, 24), RGB(20, 28, 88) },
	sw = RGB(255, 236, 190),
	blysk = { RGB(255, 252, 232), RGB(255, 222, 130) },
}
