-- Wygląd strzałów i obron: barwy pasów i aury, ikona, japońska nazwa. Liczby (siła, szczęście, rzadkość) są w Katalog.luau.
-- `id` to nazwa folderu w Pojedynek/Ataki i Pojedynek/Obrony. nastroj "papier": świat blaknie do papieru, "dzien": zostaje dzień; bez wpisu zapada noc.
local RGB = Color3.fromRGB
local S = {
	ATAKI = {
		{ id = "zwykly", jp = "", ikona = "IconBall", nastroj = "dzien", a = RGB(120, 214, 96), b = RGB(255, 206, 74), ciemny = RGB(28, 84, 58), swiatlo = RGB(255, 244, 200) },
		{ id = "dzwiek", jp = "音速破砕", ikona = "SkillDzwiek", a = RGB(96, 226, 255), b = RGB(214, 70, 236), ciemny = RGB(58, 22, 120), swiatlo = RGB(150, 226, 255) },
		{ id = "klebek", jp = "銀河毛糸", ikona = "SkillKlebek", a = RGB(255, 140, 224), b = RGB(116, 52, 214), ciemny = RGB(58, 12, 96), swiatlo = RGB(255, 170, 236), szalik = true },
		{ id = "czas", jp = "零時逆転", ikona = "SkillCzas", a = RGB(255, 222, 128), b = RGB(24, 126, 124), ciemny = RGB(14, 56, 62), swiatlo = RGB(255, 232, 160) },
		{ id = "zycia", jp = "九生烈火", ikona = "SkillZycia", a = RGB(255, 196, 70), b = RGB(232, 48, 44), ciemny = RGB(104, 10, 44), swiatlo = RGB(255, 190, 96) },
		{ id = "smok", jp = "墨龍一閃", ikona = "SkillSmok", a = RGB(240, 96, 62), b = RGB(44, 38, 50), nastroj = "papier", ciemny = RGB(18, 15, 22), swiatlo = RGB(255, 150, 110) },
		{ id = "lod", jp = "氷河彗星", ikona = "SkillLod", a = RGB(168, 236, 255), b = RGB(52, 118, 232), ciemny = RGB(14, 40, 104), swiatlo = RGB(196, 238, 255) },
		{ id = "grom", jp = "雷虎跳撃", ikona = "SkillGrom", a = RGB(255, 232, 84), b = RGB(98, 66, 228), ciemny = RGB(34, 20, 92), swiatlo = RGB(255, 240, 150) },
		{ id = "pryzmat", jp = "虹晶突破", ikona = "SkillPryzmat", a = RGB(255, 126, 206), b = RGB(66, 196, 255), ciemny = RGB(54, 20, 110), swiatlo = RGB(255, 222, 250) },
		{ id = "feniks", jp = "不死鳳凰", ikona = "SkillFeniks", a = RGB(255, 208, 78), b = RGB(255, 74, 40), ciemny = RGB(110, 16, 30), swiatlo = RGB(255, 200, 110) },
		{ id = "lew", jp = "獅子新星", ikona = "SkillLew", a = RGB(255, 216, 110), b = RGB(232, 50, 120), ciemny = RGB(50, 10, 70), swiatlo = RGB(255, 214, 150) },
		{ id = "otchlan", jp = "星海鯨跳", ikona = "SkillOtchlan", a = RGB(255, 233, 166), b = RGB(58, 98, 236), ciemny = RGB(16, 16, 40), swiatlo = RGB(140, 214, 255) }, -- propozycja: ikony jeszcze nie ma
	},
	OBRONY = { { id = "zwykla" }, { id = "twierdza" }, { id = "fala" }, { id = "tytan" }, { id = "paszcza" }, { id = "dziura" } },
	STREFY = { -- barwy pasów przy wejściu
		trawa = { a = RGB(126, 218, 92), b = RGB(255, 214, 84), ciemny = RGB(26, 92, 66) },
		pustynia = { a = RGB(255, 190, 92), b = RGB(238, 104, 62), ciemny = RGB(112, 44, 34) },
		candy = { a = RGB(255, 150, 214), b = RGB(130, 214, 255), ciemny = RGB(104, 40, 132) },
		ocean = { a = RGB(92, 222, 226), b = RGB(255, 146, 120), ciemny = RGB(10, 66, 110) },
		wulkan = { a = RGB(255, 146, 52), b = RGB(232, 44, 40), ciemny = RGB(70, 16, 24) },
		kosmos = { a = RGB(156, 112, 255), b = RGB(84, 226, 255), ciemny = RGB(24, 14, 70) },
		lobby = { a = RGB(150, 206, 255), b = RGB(255, 160, 220), ciemny = RGB(70, 44, 140) },
	},
}
S.A, S.O = {}, {}
for _, x in S.ATAKI do S.A[x.id] = x end
for _, x in S.OBRONY do S.O[x.id] = x end
return S
