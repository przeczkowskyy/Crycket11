-- Shadow Swarm: wygląd planszy strzelca (noc w fiolecie, liliowe obrysy cieni) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Shadow Swarm", moc = 164000,
	pasy = { { 0, RGB(240, 214, 255) }, { 0.08, RGB(186, 92, 255) }, { 0.9, RGB(98, 34, 190) }, { 2.0, RGB(34, 12, 74) }, { 4.3, RGB(74, 28, 150) } },
	linie = { RGB(200, 120, 255), RGB(244, 226, 255), RGB(120, 50, 214), RGB(20, 6, 46) },
	slonce = { RGB(214, 150, 255), RGB(128, 56, 226) },
	pismo = { RGB(255, 250, 255), RGB(216, 160, 255), RGB(122, 44, 220), RGB(64, 18, 140), RGB(20, 6, 48) },
	sw = RGB(206, 130, 255),
	blysk = { RGB(248, 232, 255), RGB(196, 116, 255) }, -- zalewa planszę, gdy ta strona przegrywa
}
