-- Pumpkin Reaper: wygląd planszy bramkarza (barwy krainy HAUNTED HOLLOW: limonka, dyniowy pomarańcz i ciemny fiolet), miejsce styku z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
return {
	NAZWA = "Pumpkin Reaper", moc = 214000,
	PK = V3(0, 3.5, 7.2), -- środek piłki w siłowaniu, w układzie bramki (U.BRAMA): między zębami dyni
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić kaptur i kosę
	pasy = { { 0, RGB(226, 255, 170) }, { 0.08, RGB(170, 240, 96) }, { 0.9, RGB(124, 58, 186) }, { 2.0, RGB(46, 18, 76) }, { 4.3, RGB(86, 36, 136) } },
	linie = { RGB(170, 240, 96), RGB(255, 226, 150), RGB(255, 140, 50), RGB(30, 10, 54) },
	slonce = { RGB(255, 196, 96), RGB(255, 140, 50) },
	pismo = { RGB(255, 246, 206), RGB(255, 190, 84), RGB(240, 104, 30), RGB(118, 40, 126), RGB(34, 12, 58) },
	sw = RGB(255, 178, 84),
	blysk = { RGB(255, 246, 206), RGB(170, 240, 96) },
}
