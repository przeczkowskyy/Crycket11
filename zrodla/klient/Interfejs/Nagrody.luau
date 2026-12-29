-- GOAL REWARDS: jedno miejsce, w którym widać wszystkie nagrody za gole (Katalog.NAGRODY: bohaterowie filmu i strzały), ile gracz ma goli i co jest następne.
-- U góry czerwona nitka z kafelkami, od pierwszej nagrody do ostatniej: do miejsca, w którym gracz jest, nitka jest czerwona, a dalej szara; piłka stoi tam, dokąd doszedł. Zdobyta ma ptaszka, następna napis NEXT, dalsze są przygaszone.
-- Na dole karta wybranej nagrody (na początku następnej): co daje i pasek „12/77” albo „YOURS!”. Obrazków się nie ukrywa: to po nie się tu przychodzi.
-- Wszystko liczy się z Katalogu: nowa nagroda sama dostaje kafelek, a gdy przestaną się mieścić obok siebie, nitkę da się przesuwać.
--   n = Nagrody.nowy(gui, f);  n:stan(st);  n:dopasuj(wysokosc, szerokosc);  n:otworz();  n:zamknij(zaraz);  n:zaznacz() (pad);  n.otwarte, n.zmiana
--   f: { zmiana() po otwarciu i zamknięciu }
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local skrot = require(Crycket:WaitForChild("Liczby")).skrot
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor, clamp, sin, pi = math.min, math.max, math.floor, math.clamp, math.sin, math.pi
local K = Enum.KeyCode
local N = {}
N.__index = N
local SZER, WYS = 960, 432 -- okno 240 × 108 pikseli rysunku, tak jak plecak i INDEX
local POLE, TOR_Y, TOR_W = SZER - 80, 48, 178 -- nitka z kafelkami: szerokość, góra i wysokość
local KROK, KAF = 124, 100 -- najmniejszy odstęp kafelków (przy siedmiu nagrodach mieszczą się jeszcze wszystkie) i szerokość kafelka
local SRODEK, LICZBA, GOLI = 60, 126, 151 -- wysokości na torze: środek kafelka i nitki, liczba goli, słowo GOALS
local KLOCEK = 12 -- długość klocka nitki
local NIC, NIC_J, NIC_C = RGB(232, 40, 56), RGB(255, 112, 112), RGB(170, 22, 44) -- przebyta: barwa, światło, cień
local SZARA, SZARA_J, SZARA_C = RGB(104, 94, 150), RGB(134, 122, 184), RGB(76, 66, 118) -- ta, która jeszcze została
local DALEKO = RGB(150, 144, 178) -- przygaszona ikona i kafelek nagrody, która nie jest jeszcze następna
local KARTA_X, KARTA_Y, KARTA_S, KARTA_W = (SZER - 760) / 2, 234, 760, 108
local function goli(n) return skrot(n) .. (if n == 1 then " GOAL" else " GOALS") end

function N.nowy(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = false }, N)
	s.k = B.kontekst("Nagrody", 2100)
	return s
end
function N:stan(st)
	self.st = st
	if self.otwarte then self:_odswiez() end
end

---------------------------------------------------------------- budowa okna: dopiero przy pierwszym otwarciu
function N:_buduj()
	local s = self
	local dom = B.ramka(s.gui, { Name = "Nagrody", Size = US(1, 1), Visible = false })
	s.dom = dom
	local tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(24, 10, 50), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, dom)
	tlo.Activated:Connect(function() s:zamknij() end)
	s.okno = B.okno(dom, { Tytul = "GOAL REWARDS", Szer = SZER / B.U, Wys = WYS / B.U })
	local rama = s.okno.rama
	B.akcja(s.k, "Zamknij", { K.Tab, K.E, K.Q, K.ButtonB }, s.okno.zamknij):Connect(function() s:zamknij() end)
	s.golT = B.licznik(rama, { Name = "Gole", Ikona = "IconBall_m", Position = UO(120, 14), ZIndex = 5 }).Napis -- ile goli ma gracz
	s.tor = B.przewijana(rama, { Name = "Tor", Position = UO(40, TOR_Y), Size = UO(POLE, TOR_W), ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ZIndex = 3 })
	local ile = #Katalog.NAGRODY
	local krok = max(KROK, POLE / ile)
	s.krok = krok
	s.kafle, s.klocki = {}, {}
	for i, x in Katalog.NAGRODY do
		local px = floor(krok * (i - 0.5) + 0.5)
		s:_nitka(i, if i == 1 then 0 else px - krok + KAF / 2, px - KAF / 2)
		local b = B.guzik(s.tor, "kafel", { Name = "Nagroda" .. i, Position = UO(px, SRODEK), ZIndex = 3 })
		local k = { b = b, x = px }
		k.ik = B.obraz(b, Kafle.ikonaNagrody(x), { Name = "Ikona", Position = UO(50, 44), ZIndex = 3 })
		k.pt = B.obraz(b, "ptaszek_m", { Name = "Ptaszek", Position = UO(88, 14), ZIndex = 5, Visible = false })
		k.nast = B.napis(b, { Name = "Nastepna", Text = "NEXT", Px = 4, Position = UO(50, 0), TextColor3 = B.ZLOTO, ZIndex = 6, Visible = false })
		k.ile = B.rowny(s.tor, { Name = "Ile" .. i, Text = skrot(x.gole), Px = 5, Position = UO(px, LICZBA), ZIndex = 4 })
		k.gole = B.rowny(s.tor, { Name = "Goli" .. i, Text = "GOALS", Px = 3, Position = UO(px, GOLI), ZIndex = 4 })
		B.palec(b, floor(krok), 150)
		B.klik(b, function() s:_wybierz(i) end)
		b.SelectionGained:Connect(function() s:_wybierz(i) end)
		s.kafle[i] = k
	end
	s.szer = floor(krok * ile + 0.5)
	s:_nitka(ile + 1, s.kafle[ile].x + KAF / 2, s.szer) -- za ostatnią nagrodą nitka idzie dalej
	s.tor.CanvasSize = UO(s.szer, 0)
	s.zazn = B.obraz(s.tor, "kafelO", { Name = "Zaznaczenie", ZIndex = 2 }) -- jasna ramka wystająca spod kafelka
	s.pilka = B.obraz(s.tor, "IconBall_m", { Name = "Pilka", ZIndex = 5, Visible = false })
	B.obraz(rama, "kartaGold", { Name = "Karta", AnchorPoint = V2(0, 0), Position = UO(KARTA_X, KARTA_Y), Size = UO(KARTA_S, KARTA_W), ZIndex = 3 })
	s.info = B.ramka(rama, { Name = "Info", Position = UO(KARTA_X, KARTA_Y), Size = UO(KARTA_S, KARTA_W), ZIndex = 4 })
	s.rada = B.rowny(rama, { Name = "Rada", Text = "", Px = 3, Szer = POLE, Position = UO(SZER / 2, 366), ZIndex = 4, TextColor3 = B.LILA })
	s:_miary()
end
function N:_nitka(i, od, dokad) -- kawałek nitki przed i-tą nagrodą: klocki, które lekko zwisają między kafelkami
	local l, ile = {}, max(1, floor((dokad - od) / KLOCEK))
	for j = 1, ile do
		local u = (j - 0.5) / ile
		local y = SRODEK + 4 * floor(2.4 * sin(pi * u) + 0.5)
		local n = B.ramka(self.tor, { Name = "Nitka", AnchorPoint = V2(0, 0.5), Position = UO(od + (dokad - od) * (j - 1) / ile, y), Size = UO((dokad - od) / ile, 12), BackgroundTransparency = 0 })
		l[j] = { n = n, gora = B.ramka(n, { Size = U2(1, 0, 0, 4), BackgroundTransparency = 0 }), dol = B.ramka(n, { Position = UO(0, 8), Size = U2(1, 0, 0, 4), BackgroundTransparency = 0 }) }
	end
	self.klocki[i] = { l = l, od = od, dokad = dokad }
end

---------------------------------------------------------------- rysowanie
function N:_ktora() -- numer następnej nagrody, nil: gracz ma wszystkie
	local x = Wzory.nastepnaNagroda(self.st)
	return x and table.find(Katalog.NAGRODY, x)
end
function N:_odswiez()
	local st = self.st
	local gole, nast = st.gole or 0, self:_ktora()
	self.golT.Text = skrot(gole)
	self.pilka.Visible = false
	for i, k in self.kafle do
		local x = Katalog.NAGRODY[i]
		local ma, ten = Wzory.maNagrode(st, x), i == nast
		Kafle.tlo(k.b, if ma or ten then { rz = x.rzadkosc } else { barwa = DALEKO })
		k.ik.ImageColor3 = if ma or ten then B.BIEL else DALEKO
		k.pt.Visible, k.nast.Visible = ma, ten
		k.ile.TextColor3 = if ma then B.ZIELEN elseif ten then B.ZLOTO else B.BIEL
		k.gole.TextColor3 = if ma or ten then B.BIEL else B.LILA
	end
	for i, n in self.klocki do
		local x, poprz = Katalog.NAGRODY[i], Katalog.NAGRODY[i - 1]
		local a = if poprz then poprz.gole else 0
		local u = if x then clamp((gole - a) / (x.gole - a), 0, 1) else 0
		for j, k in n.l do
			local jest = (j - 0.5) / #n.l <= u
			k.n.BackgroundColor3, k.gora.BackgroundColor3, k.dol.BackgroundColor3 = if jest then NIC else SZARA, if jest then NIC_J else SZARA_J, if jest then NIC_C else SZARA_C
		end
		if x and gole >= a and gole < x.gole then -- piłka stoi na nitce tam, gdzie jest gracz, nigdy pod kafelkiem
			local px = n.od + 16 + (n.dokad - n.od - 32) * u
			self.pilka.Visible = true
			self.pilka.Position = UO(if n.dokad - n.od < 40 then (n.od + n.dokad) / 2 else px, SRODEK + 4 * floor(2.4 * sin(pi * u) + 0.5))
		end
	end
	self.rada.Text = if nast then "SCORE GOALS TO GET THEM. THEY STAY FOREVER!" else "YOU HAVE THEM ALL!"
	self.rada.TextColor3 = if nast then B.LILA else B.ZLOTO
	self:_opis()
end
function N:_wybierz(i)
	self.wyb = i
	self:_opis()
end
function N:_opis()
	local info, st = self.info, self.st
	for _, x in info:GetChildren() do x:Destroy() end
	local i = self.wyb or self:_ktora() or #Katalog.NAGRODY
	local x, gole = Katalog.NAGRODY[i], st.gole or 0
	self.zazn.Position = UO(self.kafle[i].x + 2, SRODEK + 2)
	B.obraz(info, Kafle.ikonaNagrody(x), { Name = "Ikona", Position = UO(54, KARTA_W / 2 - 2), ZIndex = 2 })
	local function wiersz(nazwa, t, px, y, barwa, grube) return B.rowny(info, { Name = nazwa, Text = t, Px = px, Grube = grube, Do = "Left", Position = UO(114, y), ZIndex = 2, TextColor3 = barwa }) end
	wiersz("Nazwa", x.nazwa:upper(), 4, 28, B.BIEL, true)
	wiersz("Rodzaj", if x.bohater then "HERO PET" else "NEW SHOT", 3, 55, B.BIEL)
	local moc = wiersz("Moc", Kafle.mocNagrody(x), 4, 82, B.BIEL).Text
	if Wzory.maNagrode(st, x) then
		local szer = B.szer("YOURS!", 5) + 10
		B.rowny(info, { Name = "Stan", Text = "YOURS!", Px = 5, Do = "Right", Position = UO(744, KARTA_W / 2), ZIndex = 2, TextColor3 = B.ZIELEN })
		B.obraz(info, "ptaszek_m", { Name = "Ptaszek", Position = UO(744 - szer - 14, KARTA_W / 2 - 4), ZIndex = 2 })
		return
	end
	local brakuje = max(0, x.gole - gole)
	B.pasek(info, { Name = "Postep", Szer = 248, Barwa = "G", AnchorPoint = V2(1, 0.5), Position = UO(748, 38), ZIndex = 2 }).ustaw(min(1, gole / x.gole))
	B.rowny(info, { Name = "Licznik", Text = min(gole, x.gole) .. "/" .. x.gole, Px = 4, Position = UO(624, 39), ZIndex = 4 })
	local t = if brakuje == 0 then "NEXT GOAL!" else goli(brakuje) .. " TO GO" -- zero: zaległa, przyjdzie przy następnym golu
	if B.szer(moc, 4) + B.szer(t, 3) > 748 - 114 - 16 then t = skrot(brakuje) .. " TO GO" end -- długi opis mocy i tysiące goli: jedno słowo mniej
	B.rowny(info, { Name = "Stan", Text = t, Px = 3, Do = "Right", Position = UO(748, 82), ZIndex = 2 })
end

---------------------------------------------------------------- otwieranie
function N:_miary()
	if self.okno and self.wys then self.okno.sk.Scale = min(1, self.wys / self.okno.pelna, self.miejsce / (SZER + 24)) end
end
function N:dopasuj(wysokosc, szerokosc)
	self.wys, self.miejsce = wysokosc, szerokosc
	self:_miary()
	if self.otwarte then self:_naKadr() end
end
function N:_naKadr() -- nitka dłuższa niż okno: wybrana nagroda staje na środku
	local wolne = self.szer - POLE
	local sk = self.tor.AbsoluteSize.X / POLE
	local x = clamp(self.kafle[self.wyb or self:_ktora() or #self.kafle].x - POLE / 2, 0, max(0, wolne))
	self.tor.CanvasPosition = V2(floor(x * sk + 0.5), 0)
end
function N:zaznacz() -- pad: coś w oknie musi być zaznaczone
	if not self.otwarte or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then return end
	GuiService.SelectedObject = self.kafle[self.wyb or self:_ktora() or #self.kafle].b
end
function N:otworz()
	if self.otwarte or not self.st or os.clock() - (self.zmiana or 0) < 0.2 then return end -- jedno naciśnięcie nie może zamknąć i od razu otworzyć
	if not self.dom then self:_buduj() end
	self.otwarte, self.zmiana, self.wyb = true, os.clock(), nil
	self.dom.Visible, self.k.Enabled = true, true
	self:_odswiez()
	self:_naKadr()
	self:zaznacz()
	task.delay(0, function() -- zaraz po otwarciu silnik przycina położenie do starego rozmiaru, więc klatkę później jeszcze raz
		if self.otwarte and not self.wyb then self:_naKadr() end
	end)
	B.podskok(self.okno.tytul, 0.7)
	self.f.zmiana()
end
function N:zamknij(zaraz) -- zaraz: bez czekania, gdy gra przechodzi do sceny
	if not self.otwarte or not zaraz and os.clock() - self.zmiana < 0.2 then return end
	self.otwarte, self.zmiana = false, os.clock()
	self.dom.Visible, self.k.Enabled = false, false
	GuiService.SelectedObject = nil
	self.f.zmiana()
end
return N
