-- Avalanche Yeti: wygląd planszy bramkarza (barwy krainy AURORA GLACIER: jasny turkus, barwinek i lodowy granat), miejsce styku z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
return {
	NAZWA = "Avalanche Yeti", moc = 158200,
	PK = V3(0, 3.7, 6.6), -- środek piłki w siłowaniu, w układzie bramki (U.BRAMA): między dłońmi, pod brodą yeti
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić łeb i barki
	pasy = { { 0, RGB(238, 254, 255) }, { 0.08, RGB(150, 246, 236) }, { 0.9, RGB(86, 138, 238) }, { 2.0, RGB(16, 60, 110) }, { 4.3, RGB(44, 104, 178) } },
	linie = { RGB(150, 246, 236), RGB(238, 254, 255), RGB(120, 150, 255), RGB(10, 38, 78) },
	slonce = { RGB(226, 252, 255), RGB(146, 206, 255) },
	pismo = { RGB(255, 255, 255), RGB(196, 248, 250), RGB(92, 176, 246), RGB(40, 92, 190), RGB(10, 32, 70) },
	sw = RGB(190, 232, 255),
	blysk = { RGB(255, 255, 255), RGB(170, 244, 246) },
}
