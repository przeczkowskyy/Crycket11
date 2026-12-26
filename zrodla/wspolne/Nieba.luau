-- Niebo i światło krain, od łąki do kosmosu (kolejność jak Katalog.STREFY). Rysuje je Swiat.luau: barwa zmienia się płynnie na granicy pasów, plac ma niebo łąki.
-- niebo: { ile od dołu kopuły (0 = pod stopami, 0,5 = horyzont, 1 = nad głową), barwa z ekranu }; swiatlo: { jasność, barwa otoczenia }.
local RGB = Color3.fromRGB
return {
	trawa = { niebo = { { 0, RGB(150, 200, 230) }, { 0.46, RGB(178, 218, 236) }, { 0.5, RGB(190, 230, 252) }, { 0.56, RGB(124, 198, 252) }, { 0.68, RGB(74, 160, 246) }, { 1, RGB(40, 108, 224) } }, swiatlo = { 1.4, RGB(156, 158, 158) } },
	pustynia = { niebo = { { 0, RGB(238, 176, 104) }, { 0.45, RGB(250, 200, 136) }, { 0.5, RGB(255, 222, 160) }, { 0.535, RGB(255, 206, 140) }, { 0.59, RGB(166, 212, 204) }, { 0.70, RGB(74, 180, 220) }, { 1, RGB(34, 116, 204) } }, swiatlo = { 1.4, RGB(166, 150, 150) } },
	candy = { niebo = { { 0, RGB(196, 168, 240) }, { 0.44, RGB(226, 190, 246) }, { 0.5, RGB(236, 206, 250) }, { 0.56, RGB(150, 206, 252) }, { 0.68, RGB(84, 170, 250) }, { 1, RGB(48, 116, 230) } }, swiatlo = { 1.35, RGB(158, 146, 168) } },
	ocean = { niebo = { { 0, RGB(30, 132, 196) }, { 0.44, RGB(48, 176, 220) }, { 0.491, RGB(76, 204, 232) }, { 0.5, RGB(214, 248, 252) }, { 0.56, RGB(122, 214, 252) }, { 0.68, RGB(50, 160, 244) }, { 1, RGB(20, 98, 218) } }, swiatlo = { 1.4, RGB(152, 160, 164) } }, -- pod horyzontem morze: płaszczyzna pod światem bierze barwę z 0,491
	wulkan = { niebo = { { 0, RGB(196, 84, 60) }, { 0.45, RGB(238, 128, 72) }, { 0.5, RGB(255, 192, 112) }, { 0.525, RGB(254, 150, 104) }, { 0.56, RGB(238, 108, 134) }, { 0.62, RGB(182, 82, 172) }, { 0.74, RGB(118, 60, 166) }, { 1, RGB(62, 34, 116) } }, swiatlo = { 1.35, RGB(172, 148, 152) } },
	kosmos = { niebo = { { 0, RGB(30, 16, 78) }, { 0.491, RGB(58, 32, 130) }, { 0.5, RGB(118, 68, 204) }, { 0.525, RGB(70, 46, 160) }, { 0.57, RGB(40, 34, 122) }, { 0.68, RGB(26, 24, 92) }, { 1, RGB(14, 13, 56) } }, swiatlo = { 1.3, RGB(154, 146, 182) } },
}
