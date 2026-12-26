-- Niebo i światło krain, od łąki do kosmosu (kolejność jak Katalog.STREFY). Rysuje je Swiat.luau: barwa zmienia się płynnie na granicy pasów, plac ma niebo łąki.
-- niebo: { ile od dołu kopuły (0 = pod stopami, 0,5 = horyzont, 1 = nad głową), barwa z ekranu }; swiatlo: { jasność, barwa otoczenia }.
local RGB = Color3.fromRGB
return {
	trawa = { niebo = { { 0, RGB(150, 200, 230) }, { 0.46, RGB(178, 218, 236) }, { 0.5, RGB(190, 230, 252) }, { 0.56, RGB(124, 198, 252) }, { 0.68, RGB(74, 160, 246) }, { 1, RGB(40, 108, 224) } }, swiatlo = { 1.4, RGB(156, 158, 158) } },
	pustynia = { niebo = { { 0, RGB(238, 176, 104) }, { 0.45, RGB(250, 200, 136) }, { 0.5, RGB(255, 222, 160) }, { 0.535, RGB(255, 206, 140) }, { 0.59, RGB(166, 212, 204) }, { 0.70, RGB(74, 180, 220) }, { 1, RGB(34, 116, 204) } }, swiatlo = { 1.4, RGB(166, 150, 150) } },
	candy = { niebo = { { 0, RGB(196, 168, 240) }, { 0.44, RGB(226, 190, 246) }, { 0.5, RGB(236, 206, 250) }, { 0.56, RGB(150, 206, 252) }, { 0.68, RGB(84, 170, 250) }, { 1, RGB(48, 116, 230) } }, swiatlo = { 1.35, RGB(158, 146, 168) } },
	ocean = { niebo = { { 0, RGB(60, 178, 206) }, { 0.45, RGB(120, 222, 226) }, { 0.5, RGB(196, 246, 236) }, { 0.56, RGB(110, 214, 246) }, { 0.68, RGB(44, 158, 240) }, { 1, RGB(20, 96, 214) } }, swiatlo = { 1.4, RGB(148, 162, 166) } },
	wulkan = { niebo = { { 0, RGB(120, 32, 30) }, { 0.45, RGB(214, 74, 36) }, { 0.5, RGB(255, 150, 66) }, { 0.55, RGB(226, 82, 52) }, { 0.66, RGB(116, 40, 72) }, { 1, RGB(48, 20, 58) } }, swiatlo = { 1.3, RGB(176, 140, 136) } },
	kosmos = { niebo = { { 0, RGB(24, 14, 66) }, { 0.44, RGB(66, 34, 132) }, { 0.5, RGB(150, 74, 206) }, { 0.56, RGB(82, 48, 168) }, { 0.68, RGB(38, 26, 104) }, { 1, RGB(14, 12, 50) } }, swiatlo = { 1.3, RGB(154, 146, 182) } },
}
