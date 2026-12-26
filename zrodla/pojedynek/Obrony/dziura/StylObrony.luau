-- Event Horizon: wygląd planszy bramkarza (granat, fiolet i cyjan pierścienia), miejsce czarnej dziury, styk z piłką i dane obrony.
local V3, RGB = Vector3.new, Color3.fromRGB
local SRODEK = V3(0, 6.2, 4.2) -- środek kuli w układzie bramki (U.BRAMA)
local OS = CFrame.Angles(0, 0, math.rad(16)) * CFrame.Angles(math.rad(16), 0, 0) -- pierścień: przód niżej, prawa strona ekranu wyżej
local ORBITA, KAT, WYS = 6.05, math.rad(-3), 0.95 -- promień białego pasma, miejsce piłki na nim (0 to sam przód) i jak wysoko nad nim leży
return {
	NAZWA = "Event Horizon", moc = 128400,
	PK = SRODEK + OS * V3(ORBITA * math.sin(KAT), WYS, ORBITA * math.cos(KAT)), -- środek piłki w siłowaniu, w układzie bramki: na pierścieniu, przed czarną kulą
	SRODEK = SRODEK, OS = OS, ORBITA = ORBITA, KAT = KAT, WYS = WYS,
	odjazd = 1, -- kamera cofa się i podnosi, żeby zmieścić kulę z pierścieniem i planetami
	pasy = { { 0, RGB(222, 250, 255) }, { 0.08, RGB(94, 224, 255) }, { 0.9, RGB(78, 48, 176) }, { 2.0, RGB(30, 20, 92) }, { 4.3, RGB(54, 34, 134) } },
	linie = { RGB(160, 118, 255), RGB(222, 250, 255), RGB(236, 96, 246), RGB(14, 10, 44) },
	slonce = { RGB(255, 176, 246), RGB(206, 84, 244) },
	pismo = { RGB(255, 255, 255), RGB(166, 240, 255), RGB(54, 182, 246), RGB(92, 50, 208), RGB(18, 11, 54) },
	sw = RGB(176, 206, 255),
	blysk = { RGB(255, 255, 255), RGB(204, 166, 255) },
}
