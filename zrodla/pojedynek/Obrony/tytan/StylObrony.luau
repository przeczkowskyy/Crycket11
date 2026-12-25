-- Cardboard Titan: wygląd planszy bramkarza, miejsce styku z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
return {
	NAZWA = "Cardboard Titan", moc = 98700,
	PK = V3(-1.2, 3.55, 7.2), -- środek piłki w siłowaniu, w układzie bramki (U.BRAMA)
	odjazd = 1, -- o ile kamera cofa się i podnosi, żeby zmieścić obronę (1 = tytan za bramką)
	pasy = { { 0, RGB(255, 236, 190) }, { 0.08, RGB(226, 146, 66) }, { 0.9, RGB(176, 98, 40) }, { 2.0, RGB(112, 58, 30) }, { 4.3, RGB(164, 94, 44) } },
	linie = { RGB(236, 176, 104), RGB(255, 232, 186), RGB(202, 126, 62), RGB(74, 38, 22) },
	slonce = { RGB(255, 246, 214), RGB(250, 214, 150) },
	pismo = { RGB(255, 255, 250), RGB(255, 222, 158), RGB(214, 122, 44), RGB(128, 66, 26), RGB(48, 24, 16) },
	sw = RGB(255, 206, 130),
	blysk = { RGB(255, 250, 232), RGB(250, 206, 136) },
}
