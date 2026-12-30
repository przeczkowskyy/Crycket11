-- Magma Hammer: wygląd planszy strzelca (żar kuźni: żółć, pomarańcz i czerwień na prawie czarnym bazalcie) i dane skilla.
local RGB = Color3.fromRGB
return {
	NAZWA = "Magma Hammer", moc = 118000,
	FINAL = 1.25, -- Tempo.luau: góra bazaltu, wbity młot i zdmuchnięty dymek grają w naturalnym tempie
	WOLNO = { { 10.30, 1.76 }, { 10.60, 0.85 }, { 10.70, 0.5 }, { 10.86, 0.5 }, { 10.92, 1.0 } }, -- Tempo.luau: cień młota i cisza przed ostatnim ciosem trwają dwa razy dłużej
	pasy = { { 0, RGB(255, 238, 168) }, { 0.08, RGB(255, 158, 34) }, { 0.9, RGB(222, 66, 22) }, { 2.0, RGB(58, 22, 26) }, { 4.3, RGB(132, 38, 24) } },
	linie = { RGB(255, 170, 52), RGB(255, 236, 170), RGB(238, 84, 30), RGB(38, 14, 22) },
	slonce = { RGB(255, 226, 120), RGB(255, 140, 30) },
	pismo = { RGB(255, 250, 220), RGB(255, 190, 62), RGB(232, 92, 22), RGB(140, 28, 24), RGB(36, 12, 20) },
	sw = RGB(255, 168, 66),
	blysk = { RGB(255, 240, 200), RGB(255, 160, 60) }, -- zalewa planszę, gdy ta strona przegrywa
}
