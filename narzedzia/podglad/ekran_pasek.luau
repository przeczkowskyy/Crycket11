-- pasek poziomu z bliska: różne szerokości, postęp 0–100%, długie napisy, skala telefonu i komputera; potem awans klatka po klatce i kopnięcie nową bramką, które przeskakuje kilkanaście poziomów
local Poziom = require(INT.Poziom)
local function plansza(nazwa, skala, lista, kol, dx, dy)
	local g = Instance.new("ScreenGui", PG)
	g.Name, g.ScreenInsets = "Proba", "ScreenInsets.DeviceSafeInsets"
	Interfejs.B.nowy("UIScale", { Scale = skala }, g)
	for i, w in lista do
		local p = Poziom.nowy(g)
		p.dom.AnchorPoint, p.dom.Position = Vector2.new(0, 0), UDim2.fromOffset(12 + dx * ((i - 1) % kol), 12 + dy * math.floor((i - 1) / kol))
		p:szerokosc(w[1]) p:stan(w[2], w[3], w[4]) p:klatka(1 / 60)
	end
	zrzut(nazwa, { g })
	g.Parent = nil
end
local L = {}
for _, szer in { 240, 300 } do for _, w in { { 1, 0, 100 }, { 1, 1, 10 }, { 7, 1, 100 }, { 12, 3, 100 }, { 128, 50, 100 }, { 128, 1200, 3400 }, { 128, 3366, 3400 }, { 10000, 10950, 50005 }, { 9, 995, 1000 }, { 1010, 1.234e6, 8.21e6 } } do table.insert(L, { szer, w[1], w[2], w[3] }) end end
ekran(640, 380) plansza("pasek_x1", 1, L, 2, 312, 40)
ekran(420, 250) plansza("pasek_telefon", 0.6466, L, 2, 312, 40)
ekran(660, 200) plansza("pasek_szeroki", 1.45 * 0.6466, { { 447, 7, 1, 100 }, { 447, 128, 645, 646 }, { 447, 128, 50, 100 } }, 1, 460, 40)
-- awans: z 9/10 na poziom 2, trzy kopnięcia później
ekran(300, 60)
local g = Instance.new("ScreenGui", PG)
g.Name, g.ScreenInsets = "Proba", "ScreenInsets.DeviceSafeInsets"
local p = Poziom.nowy(g)
p.dom.AnchorPoint, p.dom.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14)
p:szerokosc(260) p:stan(1, 8, 10)
local t, nr = 0, 0
local function dalej(sek) for _ = 1, math.floor(sek * 60 + 0.5) do t += 1 / 60 czas(1 / 60) p:klatka(1 / 60) end end
local function zdj() nr += 1 zrzut(("awans_%02d_%.2f"):format(nr, t), { g }) end
zdj() p:stan(1, 9, 10)
for _ = 1, 3 do dalej(0.1) zdj() end
dalej(0.3) p:stan(2, 0, 15)
for _ = 1, 8 do dalej(0.05) zdj() end
dalej(0.4) p:stan(2, 1, 15) for _ = 1, 4 do dalej(0.1) zdj() end
-- nowa bramka: +160 na kopnięcie, z poziomu 2 od razu na właściwy
local poziom, xp = 2, 1
dalej(1)
for _ = 1, 2 do
	poziom, xp = Wzory.awansuj(poziom, xp, 160)
	p:stan(poziom, xp, Wzory.xpMax(poziom))
	p:szerokosc(math.max(260, p:potrzeba()))
	for _ = 1, 9 do dalej(0.1) zdj() end
end
