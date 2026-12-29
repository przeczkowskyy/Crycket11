-- Wygląd strzałów i obron: barwy pasów i aury, ikona, japońska nazwa. Liczby (siła, szczęście, rzadkość) są w Katalog.luau.
-- `id` to nazwa folderu w Pojedynek/Ataki i Pojedynek/Obrony. nastroj "papier": świat blaknie do papieru, "szary": świat traci barwy (widać tylko strzał), "dzien": zostaje dzień; bez wpisu zapada noc.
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
		{ id = "skrzydla", jp = "胡蝶乱舞", ikona = "SkillSkrzydla", a = RGB(140, 246, 150), b = RGB(18, 158, 136), ciemny = RGB(6, 48, 52), swiatlo = RGB(224, 255, 196) },
		{ id = "lew", jp = "獅子新星", ikona = "SkillLew", a = RGB(255, 216, 110), b = RGB(232, 50, 120), ciemny = RGB(50, 10, 70), swiatlo = RGB(255, 214, 150) },
		{ id = "kraken", jp = "深海魔手", ikona = "SkillKraken", a = RGB(196, 120, 255), b = RGB(40, 110, 240), ciemny = RGB(16, 18, 70), swiatlo = RGB(190, 200, 255) },
		{ id = "wir", jp = "旋風螺旋", ikona = "SkillWir", a = RGB(150, 255, 232), b = RGB(24, 160, 150), ciemny = RGB(8, 56, 64), swiatlo = RGB(200, 255, 244) },
		{ id = "cien", jp = "影猫乱舞", ikona = "SkillCien", a = RGB(200, 120, 255), b = RGB(84, 30, 170), ciemny = RGB(26, 10, 50), swiatlo = RGB(214, 170, 255) },
		{ id = "pixel", jp = "画素崩壊", ikona = "SkillPixel", a = RGB(90, 240, 255), b = RGB(255, 60, 170), ciemny = RGB(48, 8, 60), swiatlo = RGB(240, 200, 255) },
		{ id = "pociag", jp = "超速列車", ikona = "SkillPociag", a = RGB(255, 236, 214), b = RGB(226, 40, 52), ciemny = RGB(70, 10, 30), swiatlo = RGB(255, 226, 190) },
		{ id = "mech", jp = "鋼鉄巨猫", ikona = "SkillMech", a = RGB(255, 170, 60), b = RGB(60, 190, 230), ciemny = RGB(70, 30, 10), swiatlo = RGB(255, 220, 170) },
		{ id = "ksiezyc", jp = "月落咆哮", ikona = "SkillKsiezyc", a = RGB(255, 236, 160), b = RGB(70, 90, 190), ciemny = RGB(14, 20, 62), swiatlo = RGB(255, 244, 206) },
		{ id = "rydwan", jp = "太陽戦車", ikona = "SkillRydwan", a = RGB(255, 214, 80), b = RGB(240, 70, 30), ciemny = RGB(92, 14, 20), swiatlo = RGB(255, 220, 140) },
		{ id = "karty", jp = "道化札舞", ikona = "SkillKarty", a = RGB(96, 200, 255), b = RGB(232, 48, 72), ciemny = RGB(18, 22, 78), swiatlo = RGB(210, 232, 255) },
		{ id = "lustro", jp = "鏡界迷宮", ikona = "SkillLustro", a = RGB(222, 232, 255), b = RGB(140, 96, 230), ciemny = RGB(34, 20, 82), swiatlo = RGB(236, 240, 255) },
		{ id = "szachy", jp = "王手一撃", ikona = "SkillSzachy", a = RGB(255, 214, 104), b = RGB(96, 40, 110), ciemny = RGB(36, 12, 48), swiatlo = RGB(255, 236, 190) },
		{ id = "poludnie", jp = "正午決闘", ikona = "SkillPoludnie", a = RGB(255, 190, 84), b = RGB(214, 84, 30), ciemny = RGB(82, 32, 14), swiatlo = RGB(255, 218, 160) },
		{ id = "duchy", jp = "百鬼夜行", ikona = "SkillDuchy", a = RGB(180, 255, 130), b = RGB(134, 70, 220), ciemny = RGB(28, 14, 58), swiatlo = RGB(214, 255, 190) },
		{ id = "smoki", jp = "双龍昇天", ikona = "SkillSmoki", a = RGB(80, 232, 164), b = RGB(232, 44, 62), ciemny = RGB(58, 8, 28), swiatlo = RGB(255, 232, 190) },
		{ id = "otchlan", jp = "星海鯨跳", ikona = "SkillOtchlan", a = RGB(255, 233, 166), b = RGB(58, 98, 236), ciemny = RGB(16, 16, 40), swiatlo = RGB(140, 214, 255) },
		{ id = "lotos", jp = "静寂白蓮", ikona = "SkillLotos", a = RGB(255, 250, 244), b = RGB(206, 40, 60), ciemny = RGB(6, 6, 10), swiatlo = RGB(255, 246, 238) },
		{ id = "geneza", jp = "天地創造", ikona = "SkillGeneza", a = RGB(255, 212, 96), b = RGB(150, 80, 240), ciemny = RGB(10, 6, 22), swiatlo = RGB(255, 232, 170) },
		{ id = "sen", jp = "夢幻無限", ikona = "SkillSen", a = RGB(214, 190, 255), b = RGB(74, 84, 216), ciemny = RGB(14, 12, 48), swiatlo = RGB(236, 226, 255) },
		{ id = "final", jp = "最終之章", ikona = "SkillFinal", nastroj = "dzien", a = RGB(255, 252, 244), b = RGB(224, 36, 48), ciemny = RGB(12, 10, 14), swiatlo = RGB(255, 248, 236) },
		{ id = "bracia", jp = "運命赤糸", ikona = "SkillBracia", a = RGB(255, 66, 78), b = RGB(48, 58, 128), nastroj = "szary", ciemny = RGB(18, 18, 44), swiatlo = RGB(255, 214, 206) },
		{ id = "midas", jp = "黄金肉球", ikona = "SkillMidas", a = RGB(255, 206, 64), b = RGB(214, 44, 84), ciemny = RGB(70, 10, 40), swiatlo = RGB(255, 230, 150) },
	},
	OBRONY = { { id = "zwykla" }, { id = "twierdza" }, { id = "fala" }, { id = "tytan" }, { id = "paszcza" }, { id = "dziura" }, { id = "lawina" }, { id = "ronin" }, { id = "wrota" }, { id = "dynia" }, { id = "dzwon" } },
	STREFY = { -- barwy pasów przy wejściu
		trawa = { a = RGB(126, 218, 92), b = RGB(255, 214, 84), ciemny = RGB(26, 92, 66) },
		pustynia = { a = RGB(255, 190, 92), b = RGB(238, 104, 62), ciemny = RGB(112, 44, 34) },
		candy = { a = RGB(255, 150, 214), b = RGB(130, 214, 255), ciemny = RGB(104, 40, 132) },
		ocean = { a = RGB(92, 222, 226), b = RGB(255, 146, 120), ciemny = RGB(10, 66, 110) },
		wulkan = { a = RGB(255, 146, 52), b = RGB(232, 44, 40), ciemny = RGB(70, 16, 24) },
		kosmos = { a = RGB(156, 112, 255), b = RGB(84, 226, 255), ciemny = RGB(24, 14, 70) },
		lodowiec = { a = RGB(150, 246, 236), b = RGB(120, 150, 255), ciemny = RGB(16, 60, 110) },
		miasto = { a = RGB(255, 74, 180), b = RGB(60, 232, 255), ciemny = RGB(22, 12, 58) },
		olimp = { a = RGB(255, 226, 130), b = RGB(130, 200, 255), ciemny = RGB(96, 62, 24) },
		widmo = { a = RGB(170, 240, 96), b = RGB(255, 140, 50), ciemny = RGB(46, 18, 76) },
		smocza = { a = RGB(255, 150, 190), b = RGB(60, 206, 140), ciemny = RGB(110, 14, 34) },
		lobby = { a = RGB(150, 206, 255), b = RGB(255, 160, 220), ciemny = RGB(70, 44, 140) },
	},
}
S.A, S.O = {}, {}
for _, x in S.ATAKI do S.A[x.id] = x end
for _, x in S.OBRONY do S.O[x.id] = x end
return S
