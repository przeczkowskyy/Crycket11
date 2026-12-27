-- Temple Bellkeeper: wygląd planszy bramkarza (jadeit, wino i złoto Dragon Shrine), miejsce dzwonu, styk z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
local DZWON = V3(0, 0, 6.0) -- środek podstawy dzwonu w układzie bramki (U.BRAMA); promień kielicha 5,6
return {
	NAZWA = "Temple Bellkeeper", moc = 1860000,
	PK = V3(0, 3.3, 13.0), -- środek piłki w siłowaniu, w układzie bramki: wisi w złotym pierścieniu dźwięku tuż przed kielichem
	DZWON = DZWON,
	KIER = V3(math.sin(math.rad(75)), 0, math.cos(math.rad(75))), -- od dzwonu do bramkarza: wzdłuż tego kierunku chodzi belka
	STYK = 4.45, WYS_BELKI = 3.3, DL_BELKI = 4.2, -- gdzie czoło belki dotyka spiżu (od osi dzwonu), wysokość jej osi, długość
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić dzwon z uchem i oba lwy
	pasy = { { 0, RGB(255, 236, 196) }, { 0.08, RGB(244, 176, 60) }, { 0.9, RGB(40, 164, 116) }, { 2.0, RGB(110, 14, 34) }, { 4.3, RGB(160, 30, 52) } },
	linie = { RGB(255, 150, 190), RGB(255, 214, 120), RGB(60, 206, 140), RGB(70, 8, 28) },
	slonce = { RGB(255, 214, 120), RGB(236, 150, 46) },
	pismo = { RGB(255, 252, 238), RGB(255, 230, 158), RGB(240, 170, 54), RGB(170, 88, 32), RGB(74, 10, 30) },
	sw = RGB(255, 222, 176),
	blysk = { RGB(255, 246, 220), RGB(255, 206, 110) },
}
