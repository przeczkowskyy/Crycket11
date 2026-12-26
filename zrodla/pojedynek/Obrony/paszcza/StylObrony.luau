-- Magma Maw: wygląd planszy bramkarza (wnętrze kuźni: bordo, żar i bazalt), miejsce styku z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
return {
	NAZWA = "Magma Maw", moc = 98700,
	PK = V3(0, 3.75, 5.9), -- środek piłki w siłowaniu, w układzie bramki (U.BRAMA): między kłami
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić łeb z grzywą
	pasy = { { 0, RGB(255, 232, 150) }, { 0.08, RGB(255, 122, 28) }, { 0.9, RGB(172, 34, 30) }, { 2.0, RGB(84, 20, 36) }, { 4.3, RGB(140, 32, 34) } },
	linie = { RGB(255, 146, 46), RGB(255, 226, 140), RGB(206, 60, 30), RGB(48, 14, 32) },
	slonce = { RGB(255, 214, 104), RGB(255, 142, 40) },
	pismo = { RGB(255, 252, 224), RGB(255, 206, 92), RGB(240, 92, 26), RGB(142, 28, 34), RGB(44, 16, 32) },
	sw = RGB(255, 168, 64),
	blysk = { RGB(255, 246, 210), RGB(255, 172, 72) },
}
