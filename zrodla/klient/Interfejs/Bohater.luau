-- Ile goli do następnej nagrody za gole (Katalog.NAGRODY: bohaterowie filmu i strzały): „NEXT HERO” albo „NEXT SHOT”, obrazek i pasek „12/77”; gdy przyjdzie już przy następnym golu: „NEXT GOAL!”.
-- Na placu stoi na stałe pod monetami i jest przyciskiem: otwiera okno GOAL REWARDS (Nagrody.luau). Na boisku staje w tym samym miejscu tylko na chwilę, po golu, gdy gracz wraca ze sceny, i nie łapie palca.
-- Ma być mały i dyskretny: bez dźwięku, mieści się na lewo od INDEX-u. Kto ma już wszystkie nagrody, nie widzi nic. Kto przyjdzie, mówi okno. Bohater, którego gracz jeszcze nie ma, to sylwetka, tak jak w INDEX.
--   b = Bohater.nowy(gui, hud, klik);  b:stan(st);  b:klatka(dt, gdzie);  b.o.Visible
--   gdzie: "lobby" (stoi), "boisko" (tylko po golu) albo nil: coś go zasłania. W czasie strzału nil: licznik zdradziłby gola, zanim piłka wpadnie
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local UO, US, V2, RGB = UDim2.fromOffset, UDim2.fromScale, Vector2.new, Color3.fromRGB
local min, max, clamp, sin, pi = math.min, math.max, math.clamp, math.sin, math.pi
local T = {}
T.__index = T
local SZER, WYS, IKONA, PASEK = 148, 62, 40, 104 -- na telefonie za nim stoi INDEX ze znaczkiem nowych zwierzaków
local WPADA, SKOK, KONIEC, ZNIKA = 0.25, 0.6, 3.2, 0.25 -- sekundy: wjazd, kiedy dolicza się ten gol, kiedy znika i jak długo
local CIEN = RGB(34, 24, 66) -- sylwetka, taka sama jak w INDEX

function T.nowy(gui, hud, klik)
	local s = setmetatable({ hud = hud, e = 0 }, T)
	local o = B.ramka(gui, { Name = "Bohater", Size = UO(SZER, WYS), Visible = false, ZIndex = 4 })
	s.o, s.sk = o, B.nowy("UIScale", {}, o)
	s.t = B.rowny(o, { Name = "Napis", Text = "NEXT HERO", Px = 3, Szer = SZER, Do = "Left", Position = UO(4, 10), TextColor3 = Katalog.RZADKOSCI.hero.kolor2, ZIndex = 2 })
	s.ik = B.obraz(o, "IconBall_m", { Name = "Ikona", Size = UO(IKONA, IKONA), Position = UO(IKONA / 2, 42), ImageColor3 = CIEN, ZIndex = 2 })
	s.pasek = B.pasek(o, { Name = "Postep", Szer = PASEK, Barwa = "Z", AnchorPoint = V2(0, 0.5), Position = UO(SZER - PASEK, 42) })
	s.ile = B.rowny(s.pasek.dom, { Name = "Ile", Text = "", Px = 3, Szer = PASEK, Position = UO(PASEK / 2, 21), ZIndex = 4 })
	s.ileS = B.nowy("UIScale", {}, s.ile)
	-- pole na palec: na placu cały licznik jest przyciskiem, który pod palcem schodzi o piksel rysunku
	local p = B.nowy("TextButton", { Name = "Palec", Text = "", BackgroundTransparency = 1, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(SZER + 8, 72), Visible = false, ZIndex = 9 }, o)
	p.InputBegan:Connect(function(w) if w.UserInputType == Enum.UserInputType.MouseButton1 or w.UserInputType == Enum.UserInputType.Touch then s.dol = true end end)
	p.InputEnded:Connect(function() s.dol = false end)
	p.Activated:Connect(function() if klik then klik() end end)
	s.palec = p
	return s
end
function T:stan(st)
	local byly = self.gole
	self.st, self.gole = st, st.gole or 0
	if byly and self.gole > byly then self.czeka = byly elseif byly and self.gole < byly then self.czeka = nil end -- pierwszy stan po wejściu do gry to nie gol, a po wyzerowaniu gry nie ma czego doliczać
	self.stary = true -- na placu licznik układa się od nowa
end
function T:_licznik(gole)
	self.pasek.ustaw(min(1, gole / self.kto.gole))
	self.ile.Text = Kafle.postep(self.kto, gole)
end
function T:_kto() -- → czy jest na co czekać; napis i obrazek następnej nagrody
	local x, brakuje = Wzory.nastepnaNagroda(self.st)
	self.kto = x
	if not x then return false end
	self.t.Text = if brakuje <= 1 then "NEXT GOAL!" elseif x.bohater then "NEXT HERO" else "NEXT SHOT" -- jeden: tak jest zaraz po pierwszym golu w grze; zero: zaległa
	B.dajObraz(self.ik, Kafle.ikonaNagrody(x))
	self.ik.ImageColor3 = if x.bohater then CIEN else B.BIEL -- ikona strzału jest kwadratem, więc sylwetka byłaby ciemną plamą
	return true
end
function T:_miejsce(x) -- x: 0–1, ile już wjechał z lewej, spod monet
	local m, kol = self.hud.monetyO.Position, self.hud.kolumna
	local y = m.Y.Offset + self.hud.nagrodyY
	local bok = if kol and kol < y + WYS then 108 else 4 -- na niskim ekranie komputera zaraz pod monetami zaczyna się kolumna przycisków: napis staje na prawo od niej
	self.o.Position = UO(m.X.Offset + bok - 40 * (1 - x), y + (if self.dol and self.palec.Visible then B.U else 0))
	self.sk.Scale = max(0.01, x)
end
function T:_schowaj()
	self.kto, self.gdzie, self.o.Visible, self.palec.Visible, self.dol = nil, nil, false, false, false
end
function T:klatka(dt, gdzie)
	if gdzie ~= self.gdzie and self.gdzie then self:_schowaj() end
	if gdzie == "lobby" then
		if self.gdzie and not self.stary or not self.st then
			if self.kto then
				self.palec.Visible = self.hud.zazn ~= 1 -- w treningu dzieci stukają po całym ekranie, żeby trafić w złote pole
				self:_miejsce(1)
			end
			return
		end
		self.gdzie, self.stary, self.czeka = gdzie, false, nil
		local jest = self:_kto()
		self.o.Visible, self.palec.Visible, self.ileS.Scale = jest, jest and self.hud.zazn ~= 1, 1
		if jest then
			self:_licznik(self.gole)
			self:_miejsce(1)
		end
		return
	end
	if gdzie == nil then return end
	if not self.gdzie then
		if not self.czeka then return end
		local od = self.czeka
		self.czeka = nil
		if not self:_kto() then return end
		self.gdzie, self.e, self.doliczone = gdzie, 0, false
		self:_licznik(od)
		self.ileS.Scale = 1
		self.o.Visible = true
	end
	self.e += dt
	local e = self.e
	if e >= KONIEC + ZNIKA then return self:_schowaj() end
	self:_miejsce(if e < WPADA then 1 - (1 - e / WPADA) ^ 2 elseif e > KONIEC then 1 - (e - KONIEC) / ZNIKA else 1)
	if e >= SKOK and not self.doliczone then
		self.doliczone = true
		self:_licznik(self.gole)
	end
	self.ileS.Scale = 1 + 0.35 * sin(pi * clamp((e - SKOK) / 0.3, 0, 1))
end
return T
