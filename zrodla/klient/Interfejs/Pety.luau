-- Zwierzaki w plecaku: zakładka PETS okna z Okna.luau. U góry miejsca w zagrodzie: kupione to trawa, ostatni kafelek to następne do kupienia. Pod nimi zwierzaki poza zagrodą.
-- Nad listą na stałe: ile stoi w zagrodzie, ile razem zarabiają na sekundę, MERGE ALL, EQUIP BEST i MULTI SELL. Po prawej opis wskazanego zwierzaka albo sprzedaż kilku naraz.
-- Dwa szybkie stuknięcia przenoszą zwierzaka od razu; gdy zagroda jest pełna, miejsca ustępuje najsłabszy. Rozstrzyga serwer (Akcje.zagroda), a tu kafelek leci na swoje miejsce, zanim przyjdzie odpowiedź.
--   p = Pety.nowe(okno, f);  p:dopasuj(wysokość treści okna);  p:pokaz();  p:odswiez();  p:schowaj();  Pety.lepsze(st) → ile zwierzaków z plecaka zmieni EQUIP BEST
-- f: { akcja(nazwa, …) → ok, wynik, dzwiek(co, nr) }
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Laczenie = require(script.Parent:WaitForChild("Laczenie"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, ceil, floor, abs = math.min, math.max, math.ceil, math.floor, math.abs
local skrot = Liczby.skrot
local P = {}
P.__index = P
local LEWY, GORA, LISTA, PASEK = 48, 96, 536, 64 -- lewy górny róg i szerokość lewej części, miejsce na pasek nad listą
local W_RZEDZIE, SK = 6, 0.84 -- kafelków obok siebie i ich wielkość; w innych zakładkach stoi pięć pełnych
local LICZBY = 146 -- tyle miejsca mają liczby na pasku, zanim zaczną się trzy przyciski
local BRZEG, NAGLOWEK = 8, 54 -- trawa dookoła miejsc; wysokość napisu nad plecakiem
local KX, KY, SR = Kafle.X, Kafle.Y, Kafle.PANEL / 2
local LOT = 0.22 -- tyle sekund leci kafelek
local POMARANCZ, TRAWA, TRAWA2 = RGB(255, 168, 84), RGB(86, 158, 62), RGB(124, 196, 84)
local BOHATER, KLUB = "Heroes stay with you forever", "Club pets stay with you forever" -- te same słowa mówi serwer (Akcje.luau), gdyby ktoś poprosił o sprzedaż mimo wszystko

---------------------------------------------------------------- budowa
local function przycisk2(rodzic, nazwa, barwa, x, a, b, f) -- dwa krótkie słowa, jedno pod drugim
	local n = B.przycisk(rodzic, { Name = nazwa, Barwa = barwa, Szer = 30, Position = UO(x, 29), ZIndex = 2 })
	for i, t in { a, b } do B.rowny(n, { Name = "Slowo" .. i, Text = t, Px = 3, Szer = 116, Position = U2(0.5, 0, 0, 3 + 18 * i), ZIndex = 2 }) end
	B.palec(n, 122, 72)
	return B.klik(n, f)
end
function P.nowe(o, f)
	local s = setmetatable({ o = o, f = f, wyb = nil, sprzedaje = false, doSp = {}, leci = {}, kolej = {}, miejsca = {}, wZagr = {}, wPlec = {}, klikT = 0, ruchT = 0, pewny = -9, sprT = -9 }, P)
	local dom = B.ramka(o.rama, { Name = "Pety", Size = US(1, 1), Visible = false, ZIndex = 3 })
	local pas = B.obraz(dom, "plyta", { Name = "Pasek", AnchorPoint = V2(0, 0), Position = UO(LEWY, GORA), Size = UO(LISTA, 60), ZIndex = 2 })
	s.dom, s.pas = dom, pas
	s.lacz = Laczenie.nowe(o.rama, { dzwiek = f.dzwiek, cel = function(p) return s:_miejsceW(p.uid) end, koniec = function(nowy) s:_poLaczeniu(nowy) end })
	s.ileT = B.rowny(pas, { Name = "Zagroda", Text = "", Px = 3, Szer = LICZBY, Do = "Left", Position = UO(14, 18), ZIndex = 2 })
	s.dochodT = B.rowny(pas, { Name = "Dochod", Text = "", Px = 4, Szer = LICZBY, Do = "Left", Position = UO(14, 41), ZIndex = 2, TextColor3 = B.ZIELEN })
	s.wszystkie = przycisk2(pas, "Wszystkie", "S", 222, "MERGE", "ALL", function() s:_laczWszystkie() end)
	s.naj = przycisk2(pas, "Najlepsze", "G", 346, "EQUIP", "BEST", function() s:_najlepsze() end)
	s.wiele = przycisk2(pas, "Wiele", "O", 470, "MULTI", "SELL", function() s:_tryb(not s.sprzedaje) end)

	s.lista = B.przewijana(dom, { Name = "Lista", Position = UO(LEWY, GORA + PASEK), Size = UO(LISTA, 228) })
	s.pole = B.ramka(s.lista, { Name = "Pole", Size = UO(LISTA / SK, 100) })
	B.nowy("UIScale", { Scale = SK }, s.pole)
	s.trawa = B.ramka(s.pole, { Name = "Trawa", BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = -3 })
	local laka = B.ramka(s.trawa, { Position = UO(4, 4), Size = U2(1, -8, 1, -8), BackgroundTransparency = 0, BackgroundColor3 = TRAWA })
	B.ramka(laka, { Size = U2(1, 0, 0, 4), BackgroundTransparency = 0, BackgroundColor3 = TRAWA2 })
	s.kup = B.guzik(s.pole, "miejsceP", { Name = "Powieksz", Visible = false })
	s.kupM = B.obraz(s.kup, "moneta_m", { Name = "Moneta", Size = UO(26, 26), ZIndex = 3 })
	s.kupT = B.rowny(s.kup, { Name = "Cena", Text = "", Px = 3, Szer = 70, Do = "Left", ZIndex = 3 })
	s.kup.Activated:Connect(function() s:_kup() end)
	s.zamiana = B.obraz(s.pole, "kafelB", { Name = "Zamiana", ImageColor3 = B.BLEKIT, ZIndex = 0, Visible = false }) -- pod tym, który ustąpi miejsca
	s.plT = B.rowny(s.pole, { Name = "Plecak", Text = "", Px = 4, Szer = 300, Do = "Left" })
	s.radaT = B.rowny(s.pole, { Name = "Rada", Text = "", Px = 3, Szer = 330, Do = "Right", TextColor3 = B.LILA })
	s.pusto = B.obraz(s.pole, "slot", { Name = "PustoIkona", Size = UO(88, 88), Visible = false })
	B.obraz(s.pusto, "kapsula", { Position = US(0.5, 0.49), ZIndex = 2 })
	for i, t in { "SCORE A GOAL TO", "WIN YOUR FIRST PET!" } do B.rowny(s.pusto, { Name = "Pusto" .. i, Text = t, Px = 4, Do = "Left", Position = UO(108, 6 + 30 * i), TextColor3 = if i == 1 then B.BIEL else B.LILA }) end

	-- duża zagroda na telefonie zasłania cały plecak, więc jego nagłówek czeka na dole listy; stuknięcie przewija do niego
	s.naDol = B.nowy("TextButton", { Name = "NaDol", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = B.ATRAMENT, BorderSizePixel = 0, AnchorPoint = V2(0, 1), Size = UO(LISTA - 12, 48), ZIndex = 5, Visible = false }, dom)
	B.ramka(s.naDol, { Size = U2(1, 0, 0, 4), BackgroundTransparency = 0, BackgroundColor3 = B.LILA })
	s.naDolT = B.rowny(s.naDol, { Name = "Napis", Text = "", Px = 4, Szer = 300, Do = "Left", Position = UO(4, 27) })
	for _, x in { 0, 40 } do B.obraz(s.naDol, "strzalka", { Position = U2(1, -24 - x, 0, 26) }) end
	s.naDol.Activated:Connect(function() s:_naPlecak(true) end)

	local function klik(w) s:_klik(w) end
	s.zagr = Kafle.siatka(s.lista, klik, nil, { pole = s.pole, wRzedzie = W_RZEDZIE, nazwa = "Zagr", rzedow = 4 })
	s.plec = Kafle.siatka(s.lista, klik, nil, { pole = s.pole, wRzedzie = W_RZEDZIE, rzedow = 8 })
	s.zagr.y0 = BRZEG
	s.lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if not dom.Visible then return end
		s.zagr:przewin()
		s.plec:przewin()
		s:_dol()
	end)
	return s
end
function P:dopasuj(wys)
	self.lista.Size = UO(LISTA, wys - PASEK)
	self.naDol.Position = UO(LEWY, GORA + wys)
end
function P:_dol() self.naDol.Visible = #self.wPlec > 0 and self:_widac() < self.plec.y0 end -- nagłówek plecaka jest jeszcze poniżej kadru
function P:_widac() return self.plec:kadr() + self.lista.Size.Y.Offset / SK end -- dokąd sięga kadr, w jednostkach pola
function P:_naPlecak(plynnie)
	local y = min(self.wysZ, max(0, self.pole.Size.Y.Offset - self.lista.Size.Y.Offset / SK))
	if plynnie then TweenService:Create(self.lista, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CanvasPosition = V2(0, self.plec:punkty(y)) }):Play() else self.plec:naKadr(y) end
end
function P:pokaz()
	self.wyb, self.sprzedaje, self.dochod = nil, false, nil
	table.clear(self.doSp)
	self:_guzikWielu()
	self.dom.Visible = true
	self.lista.CanvasPosition = V2(0, 0)
end
function P:schowaj()
	self.dom.Visible, self.sprzedaje = false, false
	self.lacz:stop() -- zamknięcie okna w trakcie łączenia niczego nie gubi: serwer i tak zrobił swoje
	self.zagr:schowaj()
	self.plec:schowaj()
end

---------------------------------------------------------------- co jest na liście
local function starszy(a, b) return if type(a) == "number" and type(b) == "number" then a < b else tostring(a) < tostring(b) end
local function lista(zrodlo, z) -- od najlepszego; ostatni w zagrodzie to ten, którego serwer uzna za najsłabszego
	local w = {}
	for _, p in zrodlo do table.insert(w, Kafle.pet(p, z)) end
	table.sort(w, function(a, b)
		if a.p.dochod ~= b.p.dochod then return a.p.dochod > b.p.dochod end
		return starszy(a.id, b.id)
	end)
	return w
end
function P.lepsze(st) -- ile zwierzaków z plecaka weszłoby do zagrody po EQUIP BEST; przy tym samym dochodzie zostaje ten, który już w niej stoi
	local w, n = {}, 0
	for _, p in st.zagroda do table.insert(w, { p.dochod, 1 }) end
	for _, p in st.plecak do table.insert(w, { p.dochod, 0 }) end
	table.sort(w, function(a, b)
		if a[1] ~= b[1] then return a[1] > b[1] end
		return a[2] > b[2]
	end)
	for i = 1, min(st.miejsca, #w) do if w[i][2] == 0 then n += 1 end end
	return n
end
function P.ilePar(st) return (Wzory.pary(st)) end
local function cenny(w) -- sprzedawany w grupie dopiero po drugim SELL i nigdy nie zaznacza się sam (te same, których serwer nie sprzeda, gdy plecak jest pełny)
	local x = Katalog.wg.PETY[w.p.id]
	return x.kula or x.tajny or Wzory.klasa(w.p.id, w.p.wariant, w.p.rozmiar) >= 7
end
function P:_wybrany()
	for _, l in { self.wZagr, self.wPlec } do
		for i, w in l do if w.id == self.wyb then return w, i end end
	end
	return nil
end
function P:odswiez()
	local st = self.o.st
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and not self.lacz.trwa -- w trakcie łączenia zaznaczone jest całe widowisko
	local byl = pad and GuiService.SelectedObject
	byl = byl and (byl:IsDescendantOf(self.dom) or byl:IsDescendantOf(self.o.info)) and byl.Name
	local poz = self.lista.CanvasPosition
	self.wZagr, self.wPlec = lista(st.zagroda, true), lista(st.plecak, false)
	self.ilePar, self.para = Wzory.pary(st)
	for _, l in { self.wZagr, self.wPlec } do for _, w in l do w.para = not self.sprzedaje and self.para[w.id] == true end end
	local cena = Wzory.cenaMiejsca(st.miejsca)
	local wys = ceil((st.miejsca + (if cena then 1 else 0)) / W_RZEDZIE) * KY + 2 * BRZEG
	self.wysZ = wys
	self.trawa.Size = UO(W_RZEDZIE * KX + 4, wys)
	for i = 1, max(#self.miejsca, st.miejsca) do
		local m = self.miejsca[i] or B.obraz(self.pole, "miejsce", { Name = "Miejsce" .. i, ZIndex = -1 })
		self.miejsca[i], m.Visible, m.Position = m, i <= st.miejsca, self.zagr:pozycja(i)
	end
	self.kup.Visible = cena ~= nil
	if cena then
		self.kup.Position = self.zagr:pozycja(st.miejsca + 1)
		local t = skrot(cena)
		local lewy = 50 - (30 + B.szer(t, 3)) / 2
		self.kupM.Position, self.kupT.Position = UO(lewy + 13, 78), UO(lewy + 30, 80)
		self.kupT.TextColor3 = if st.monety >= cena then B.BIEL else B.CZERWIEN
		if st.monety >= cena then B.pisz(self.kupT, t) else self.kupT.Text = t end
	end
	local puste = #self.wZagr + #self.wPlec == 0
	self.plT.Position, self.radaT.Position, self.pusto.Position = UO(4, wys + 28), UO(W_RZEDZIE * KX, wys + 30), UO(70, wys + NAGLOWEK + 50)
	self.plT.Text = "BAG " .. #self.wPlec .. "/" .. Katalog.PLECAK
	self.plT.TextColor3 = if #self.wPlec >= Katalog.PLECAK then B.ZLOTO else B.BIEL
	self.radaT.Text = if self.sprzedaje then "TAP PETS TO PICK THEM" elseif puste then "" elseif #self.wPlec == 0 then "ALL PETS ARE IN THE PEN" elseif self.ilePar > 0 then "MERGE PETS MARKED 2X" else "TAP TWICE TO MOVE"
	self.radaT.TextColor3 = if self.sprzedaje then POMARANCZ elseif self.ilePar > 0 then B.ZLOTO else B.LILA
	self.pusto.Visible = puste
	self.plec.y0 = wys + NAGLOWEK
	local cale = self.plec.y0 + max(if puste then 1 else 0, ceil(#self.wPlec / W_RZEDZIE)) * KY + 6
	self.pole.Size, self.lista.CanvasSize = UO(LISTA / SK, cale), UO(0, ceil(cale * SK))
	self:_flagi()
	self.zagr:daj(self.wZagr)
	self.plec:daj(self.wPlec)
	self.lista.CanvasPosition = poz
	self:_dol()
	self.naDolT.Text = self.plT.Text
	self.lepszych = P.lepsze(st)
	B.dajObraz(self.naj, if self.lepszych > 0 then "guzG" else "guzS") -- szary: w zagrodzie stoją już najlepsze
	if not self.sprzedaje then B.dajObraz(self.wiele, if #self.wPlec > 0 then "guzO" else "guzS") end
	B.dajObraz(self.wszystkie, if self.ilePar > 0 then "guzG" else "guzS") -- szary: nie ma dwóch takich samych
	self.ileT.Text = "PEN " .. #self.wZagr .. "/" .. st.miejsca
	self.ileT.TextColor3 = if #self.wZagr < st.miejsca then B.BIEL else B.ZLOTO
	if not self.lacz.trwa then self:_licz(st.dochod) end -- po łączeniu dochód rośnie dopiero, gdy nowy stanie na miejscu
	self:_zaznacz()
	self:_opis()
	if pad then GuiService.SelectedObject = self:_skup(byl) end
end
function P:_flagi()
	for _, l in { self.wZagr, self.wPlec } do
		for _, w in l do w.leci, w.sprzedaz = self.leci[w.id] == true or self.znane ~= nil and not self.znane[w.id], not w.z and self.doSp[w.id] == true end
	end
end
function P:_znaki()
	self:_flagi()
	self.zagr:znaki()
	self.plec:znaki()
end
function P:_zaznacz() -- obwódka pod wybranym; gdy zagroda jest pełna, także pod tym, który zrobi mu miejsce
	local w, i
	if not self.sprzedaje and not self.lacz.trwa then w, i = self:_wybrany() end
	self.zagr:zaznacz(w and w.z and i or nil)
	self.plec:zaznacz(w and not w.z and i or nil)
	local ustapi = w ~= nil and not w.z and #self.wZagr >= self.o.st.miejsca
	self.zamiana.Visible = ustapi
	if ustapi then self.zamiana.Position = self.zagr:pozycja(#self.wZagr) end
end
function P:_skup(byl) -- z pada: to samo miejsce co przed odświeżeniem, na początku pierwszy kafelek
	local cel = byl and (self.o.info:FindFirstChild(byl) or self.pole:FindFirstChild(byl) or self.pas:FindFirstChild(byl))
	if cel and cel.Visible then return cel end
	return self.zagr:kafel(self.wZagr[1]) or self.plec:kafel(self.wPlec[1]) or self.kup
end

---------------------------------------------------------------- dochód: liczba rośnie na oczach, a obok ulatuje różnica
local function naSekunde(x) return "+" .. skrot(x) .. "/s" end
function P:_licz(cel)
	local od = self.dochod or cel
	self.dochod = cel
	local function pokaz(x)
		local t = naSekunde(x)
		self.dochodT.TextSize = 10.24 * 8 / 9 * (if B.szer(t, 4) <= LICZBY then 4 else 3)
		B.pisz(self.dochodT, t)
	end
	local nr = (self.liczNr or 0) + 1
	if od == cel then
		if not self.liczy then pokaz(cel) end
		return
	end
	self.liczNr, self.liczy = nr, true
	B.podskok(self.dochodT, if cel > od then 1.3 else 0.85)
	local r = B.rowny(self.pas, { Name = "Roznica", Text = (if cel > od then "+" else "-") .. skrot(abs(cel - od)), Px = 3, Do = "Left", Position = UO(92, 20), ZIndex = 5, TextColor3 = if cel > od then B.ZIELEN else B.CZERWIEN })
	TweenService:Create(r, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UO(92, -14) }):Play()
	task.delay(0.9, function() r:Destroy() end)
	task.spawn(function()
		for i = 1, 12 do
			if self.liczNr ~= nr then return end
			pokaz(if i == 12 then cel else floor(od + (cel - od) * (1 - (1 - i / 12) ^ 2)))
			task.wait(0.03)
		end
		self.liczy = false
	end)
end

---------------------------------------------------------------- ruch: kafelek leci od razu, serwer potwierdza w tym czasie
function P:_zrob(f) -- szybkie stuknięcia czekają w kolejce, zamiast przepadać
	table.insert(self.kolej, f)
	if self.robi then return end
	self.robi = true
	task.spawn(function()
		while self.kolej[1] do self.o:_zrob(table.remove(self.kolej, 1)) end
		self.robi = false
	end)
end
function P:_srodek(x) -- środek części w jednostkach okna
	local rama = self.o.rama
	local sk = max(0.01, rama.AbsoluteSize.X / rama.Size.X.Offset)
	local c = (x.AbsolutePosition + x.AbsoluteSize / 2 - rama.AbsolutePosition) / sk
	return V2(c.X, c.Y)
end
function P:_naLiscie(siatka, nr) -- gdzie w oknie jest kafelek o tym numerze; ten poza kadrem: na brzegu listy
	local p, l = siatka:pozycja(nr), self.lista
	return V2(LEWY + p.X.Offset * SK, math.clamp(l.Position.Y.Offset + (p.Y.Offset - siatka:kadr()) * SK, GORA + 30, l.Position.Y.Offset + l.Size.Y.Offset))
end
function P:_lot(w, od, cel)
	local r = B.ramka(self.o.rama, { Name = "Leci", Position = UO(od.X, od.Y), ZIndex = 12 })
	local sk = B.nowy("UIScale", { Scale = SK * 1.2 }, r)
	Kafle.kafel(r, w, 0, 0)
	TweenService:Create(r, TweenInfo.new(LOT, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Position = UO(cel.X, cel.Y) }):Play()
	TweenService:Create(sk, TweenInfo.new(LOT, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = SK }):Play()
	return r
end
local function miejsceNa(l, w) -- pod jakim numerem stanie na liście
	local nr = 1
	for _, x in l do if x ~= w and (x.p.dochod > w.p.dochod or x.p.dochod == w.p.dochod and starszy(x.id, w.id)) then nr += 1 end end
	return nr
end
function P:_ruch(w) -- do zagrody albo z niej
	if self.leci[w.id] or os.clock() - self.ruchT < 0.12 then return end
	self.ruchT = os.clock()
	local b = (if w.z then self.zagr else self.plec):kafel(w)
	local ustapi = if not w.z and #self.wZagr >= self.o.st.miejsca then self.wZagr[#self.wZagr] else nil
	local loty, kto = {}, { w, ustapi }
	for _, x in kto do
		local skad = (if x.z then self.zagr else self.plec):kafel(x)
		local dokad = if x.z then self:_naLiscie(self.plec, miejsceNa(self.wPlec, x)) else self:_naLiscie(self.zagr, min(self.o.st.miejsca, miejsceNa(self.wZagr, x)))
		if skad then table.insert(loty, self:_lot(x, self:_srodek(skad), dokad)) end
		self.leci[x.id] = true
	end
	self:_znaki()
	self.f.dzwiek(if w.z then "pet_zdejmij" else "pet_wstaw")
	local do_ = os.clock() + (if b then LOT else 0)
	self:_zrob(function()
		local ok, x = self.f.akcja("zagroda", if w.z then "zdejmij" else "wstaw", w.id)
		if do_ > os.clock() then task.wait(do_ - os.clock()) end
		for _, l in loty do l:Destroy() end
		for _, y in kto do self.leci[y.id] = nil end
		self:_znaki()
		if ok then for _, y in kto do self:_podskok(y.id, 1.3) end end
		return ok, x
	end)
end
function P:_podskok(id, od)
	for _, g in { self.zagr, self.plec } do
		for _, x in g.kafle do if x.w and x.w.id == id then B.podskok(x.b, od) end end
	end
end
function P:_monetki(skad) -- ze sprzedanych zwierzaków lecą monety do licznika
	local n = min(10, #skad)
	for i = 1, n do
		local p = skad[ceil(i * #skad / n)]
		local m = B.obraz(self.o.rama, "moneta_m", { Name = "Moneta", Position = UO(p.X, p.Y), ZIndex = 13 })
		TweenService:Create(m, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.035 * i), { Position = UO(52, 14) }):Play()
		task.delay(0.42 + 0.035 * i, function()
			m:Destroy()
			B.podskok(self.o.monetyT, 1.25)
		end)
	end
end

---------------------------------------------------------------- stuknięcia i przyciski
function P:_klik(w)
	if self.sprzedaje then
		if not Wzory.naSprzedaz(w.p.id) then return self.o:powiedz(if Katalog.wg.PETY[w.p.id].klub then KLUB else BOHATER, B.ZLOTO) end
		if w.z then return self.o:powiedz("Take it out of the pen first", B.ZLOTO) end
		self.doSp[w.id] = if self.doSp[w.id] then nil else true
		self:_znaki()
		self:_podskok(w.id, 0.86)
		self.f.dzwiek("pet_wybor", if self.doSp[w.id] then 2 else 1)
		return self:_opis(true)
	end
	local teraz = os.clock()
	if self.wyb == w.id and teraz - self.klikT < 0.45 then
		self.klikT = 0
		return self:_ruch(w)
	end
	self.klikT, self.wyb = teraz, w.id
	self.f.dzwiek("pet_wybor", 1)
	self:_zaznacz()
	self:_opis()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = self.o.info:FindFirstChild("Guzik") end -- z pada od razu na przycisk; w lewo wraca się do kafelków
end
function P:_kup()
	local st = self.o.st
	local cena = Wzory.cenaMiejsca(st.miejsca)
	if not cena then return end
	if st.monety < cena then
		B.drgnij(self.kup)
		return self.o:powiedz(self.o:brakuje(cena), B.CZERWIEN)
	end
	self:_zrob(function()
		local ok, x = self.f.akcja("zagroda", "powieksz")
		if ok then
			local nr = self.o.st.miejsca -- nowe miejsce od razu zajmuje najlepszy z plecaka
			B.podskok(self.miejsca[nr], 0.3)
			if self.wZagr[nr] then self:_podskok(self.wZagr[nr].id, 0.3) end
			B.podskok(self.kup, 0.6)
			self.f.dzwiek("kupione")
			self.o:powiedz("Bigger pen: +" .. Katalog.ZA_MIEJSCE .. "% paws!", B.ZIELEN)
		end
		return ok, x
	end)
end
function P:_najlepsze()
	if self.sprzedaje then self:_tryb(false) end
	if #self.wZagr + #self.wPlec == 0 then return self.o:powiedz("Score a goal to win a pet!", B.ZLOTO) end
	if self.lepszych == 0 then return self.o:powiedz("Your best pets are already there!", B.ZIELEN) end
	self:_zrob(function()
		local byli = {}
		for _, w in self.wZagr do byli[w.id] = true end
		local ok, x = self.f.akcja("zagroda", "najlepsze")
		if ok then
			for i, w in self.wZagr do
				if not byli[w.id] then task.delay(0.04 * i, function() self:_podskok(w.id, 0.3) end) end
			end
			self.f.dzwiek("pet_najlepsze")
			self.o:powiedz("Best pets are in the pen!", B.ZIELEN)
		end
		return ok, x
	end)
end
function P:_sprzedaj(w) -- jeden, z opisu po prawej
	local kula = Katalog.wg.PETY[w.p.id].kula
	if (kula or Wzory.klasa(w.p.id, w.p.wariant, w.p.rozmiar) >= 4) and os.clock() - self.pewny > 2 then -- klasa 4 i lepsza oraz każdy z kuli idzie dopiero po drugim stuknięciu, bo palec łatwo zjeżdża tu z TO PEN
		self.pewny = os.clock()
		return self.o:powiedz(if kula then "It's from a ROYAL ORB! Press SELL again" else "Sell it? Press SELL again", B.ZLOTO)
	end
	self.pewny = -9
	local b = (if w.z then self.zagr else self.plec):kafel(w)
	local skad = { if b then self:_srodek(b) else V2(SR + 592, 200) }
	self:_zrob(function()
		local ok, x = self.f.akcja("zagroda", "sprzedaj", w.id)
		if ok then
			self:_monetki(skad)
			self.f.dzwiek("pet_sprzedaz", 1)
		end
		return ok, x
	end)
end

---------------------------------------------------------------- ŁĄCZENIE: dwa takie same w jednego lepszego (Wzory.polaczony)
local function lepszyO(p) -- co się w nim zmieni: „GOLD”, a po ostatnim wariancie wielkość
	local n = Wzory.polaczony(p)
	return if n.wariant ~= p.wariant then Katalog.wg.WARIANTY[n.wariant].nazwa elseif Katalog.wg.ROZMIARY[n.rozmiar].nazwa ~= "" then Katalog.wg.ROZMIARY[n.rozmiar].nazwa else "BIGGER"
end
function P:_miejsceW(id) -- gdzie w oknie jest kafelek tego zwierzaka; przewinięty poza kadr: na brzegu listy
	for _, x in { { self.zagr, self.wZagr }, { self.plec, self.wPlec } } do
		for i, w in x[2] do if w.id == id then return self:_naLiscie(x[1], i) end end
	end
	return V2(LEWY + LISTA / 2, GORA + PASEK)
end
function P:_doPolaczenia() -- pary na teraz, od najlepszej: { { a, b } }
	local w, czeka = {}, {}
	for _, l in { self.wZagr, self.wPlec } do
		for _, x in l do
			if not self.para[x.id] then continue end
			local k = x.p.id .. " " .. x.p.wariant .. " " .. x.p.rozmiar
			if czeka[k] then
				table.insert(w, { czeka[k], x })
				czeka[k] = nil
			else
				czeka[k] = x
			end
		end
	end
	table.sort(w, function(a, b)
		local x, y = Laczenie.szczebel(a[1].p), Laczenie.szczebel(b[1].p)
		if x ~= y then return x > y end
		if a[1].p.dochod ~= b[1].p.dochod then return a[1].p.dochod > b[1].p.dochod end
		return starszy(a[1].id, b[1].id)
	end)
	return w
end
function P:_polacz(w) -- w: ta para; nil: wszystkie. Widowisko rusza od razu (Laczenie.luau), a serwer odpowiada w tym czasie
	if self.lacz.trwa then return self.lacz:szybciej() end
	if os.clock() - self.ruchT < 0.4 then return end
	self.ruchT = os.clock()
	local pary
	if w then
		local drugi -- z plecaka, tak samo wybiera serwer (Stan.polacz)
		for _, l in { self.wPlec, self.wZagr } do for _, x in l do if not drugi and x ~= w and Wzory.takieSame(x.p, w.p) then drugi = x end end end
		pary = if drugi then { { w, drugi } } else {}
	else
		pary = self:_doPolaczenia()
	end
	if #pary == 0 then return end
	self.znane = {} -- kto już był: nowy kafelek pokaże się dopiero, gdy dolecą do niego widowisko i zwierzak
	for _, l in { self.wZagr, self.wPlec } do for _, x in l do self.znane[x.id] = true end end
	for _, x in pary do
		for q = 1, 2 do
			x[2 + q] = self:_miejsceW(x[q].id)
			self.leci[x[q].id] = true
		end
	end
	self.lacza = pary
	self:_znaki()
	self.zagr:zaznacz(nil)
	self.plec:zaznacz(nil)
	self.lacz:start(pary)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = self.lacz.dotyk end -- przycisk na padzie też przyspiesza
	self:_zrob(function()
		local caly, ok, x = pcall(self.f.akcja, "zagroda", "polacz", w and w.id)
		if self.lacza ~= pary then -- okno zamknięte w trakcie: nie ma już czego pokazywać
			if not caly then error(ok, 0) end
			return ok, x
		end
		if caly and ok and x and x.pet then
			self.wyb = if w then x.pet.uid else nil -- wskazany zostaje nowy: gdy i on ma parę, wystarczy stuknąć jeszcze raz
			self:_opis()
			self.lacz:wynik(x.pet, x.ile or 1)
		else
			self.lacz:cofnij()
		end
		if not caly then error(ok, 0) end
		return ok, x
	end)
end
function P:_laczWszystkie() -- MERGE ALL z paska: jest tam zawsze, także przy wskazanym zwierzaku i w czasie MULTI SELL
	if self.lacz.trwa then return self.lacz:szybciej() end
	if self.ilePar == 0 then return self.o:powiedz("You need two of the same pet", B.ZLOTO) end
	if self.sprzedaje then self:_tryb(false) end
	self:_polacz(nil)
end
function P:_poLaczeniu(nowy) -- widowisko się skończyło (także przerwane): kafelki wracają, a dochód dolicza się na oczach
	local pary, znane = self.lacza or {}, self.znane or {}
	self.lacza, self.znane = nil, nil
	for _, x in pary do for q = 1, 2 do self.leci[x[q].id] = nil end end
	if not self.dom.Visible then return end
	self:_znaki()
	self:_zaznacz()
	self:_licz(self.o.st.dochod)
	if nowy then
		local n = 0
		for _, l in { self.wZagr, self.wPlec } do
			for _, w in l do
				if w.id == nowy.uid then
					self:_podskok(w.id, 1.35)
				elseif not znane[w.id] and n < 12 then -- pozostałe z MERGE ALL wyskakują po kolei
					n += 1
					self:_podskok(w.id, 0.3 + 0.03 * n)
				end
			end
		end
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = self:_skup("Polacz") end
end

---------------------------------------------------------------- MULTI SELL
function P:_guzikWielu()
	B.dajObraz(self.wiele, if self.sprzedaje then "guzS" else "guzO")
	self.wiele.Slowo1.Text, self.wiele.Slowo2.Text = if self.sprzedaje then "BACK" else "MULTI", if self.sprzedaje then "" else "SELL"
	self.wiele.Slowo1.Position = U2(0.5, 0, 0, if self.sprzedaje then 30 else 21)
end
function P:_tryb(tak)
	if tak and #self.wPlec == 0 then return self.o:powiedz("Your bag is empty", B.ZLOTO) end
	self.sprzedaje, self.wyb = tak, nil
	table.clear(self.doSp)
	self:_guzikWielu()
	self:odswiez()
	if tak and self.plec:kadr() < self.wysZ then self:_naPlecak() end -- na telefonie zagroda zajmuje pół listy
	self.f.dzwiek("pet_wybor", 1)
end
function P:_slabe() -- zaznacza wszystkich słabszych od najsłabszego w zagrodzie, bez cennych
	local prog = if #self.wZagr >= self.o.st.miejsca then self.wZagr[#self.wZagr].p.dochod else math.huge
	local n = 0
	for _, w in self.wPlec do
		if w.p.dochod <= prog and not cenny(w) and Wzory.naSprzedaz(w.p.id) then
			self.doSp[w.id] = true
			n += 1
		end
	end
	if n == 0 then return self.o:powiedz("No weak pets here", B.ZLOTO) end
	self:_znaki()
	self.f.dzwiek("pet_wybor", 2)
	self:_opis(true)
end
function P:_sprzedajWiele()
	local kto, cenne = {}, 0
	for _, w in self.wPlec do
		if self.doSp[w.id] then
			table.insert(kto, w)
			if cenny(w) then cenne += 1 end
		end
	end
	if #kto == 0 then return self.o:powiedz("Tap pets to pick them", B.ZLOTO) end
	if cenne > 0 and os.clock() - self.sprT > 2.5 then
		self.sprT = os.clock()
		return self.o:powiedz(if cenne == 1 then "One is very rare! Press SELL again" else cenne .. " are very rare! Press SELL again", B.ZLOTO)
	end
	self.sprT = -9
	local uidy, skad = {}, {}
	for _, w in kto do
		table.insert(uidy, w.id)
		local b = self.plec:kafel(w)
		if b and b.Visible then table.insert(skad, self:_srodek(b)) end
	end
	self:_zrob(function()
		local ok, x = self.f.akcja("zagroda", "wiele", uidy)
		if ok then
			self:_tryb(false)
			self:_monetki(skad)
			self.f.dzwiek("pet_sprzedaz", #uidy)
			self.o:powiedz("Sold " .. #uidy .. (if #uidy == 1 then " pet" else " pets") .. "!", B.ZIELEN)
		end
		return ok, x
	end)
end

---------------------------------------------------------------- po prawej
function P:_opis(podskok)
	local info = self.o.info
	for _, x in info:GetChildren() do x:Destroy() end
	info.Visible, self.o.plyta.Visible = true, true
	if self.sprzedaje then return self:_opisSprzedazy(info, podskok) end
	local w = self:_wybrany()
	if not w then
		if self.ilePar > 0 then
			for i, t in { "TWO THE SAME?", "MERGE THEM INTO", "ONE BETTER PET!" } do B.rowny(info, { Name = "Rada" .. i, Text = t, Px = if i == 1 then 4 else 3, Position = UO(SR, if i == 1 then 60 else 74 + 24 * (i - 1)), ZIndex = 2, TextColor3 = if i == 1 then B.ZLOTO else B.BIEL }) end
			local g = self.o:_guzik({ Name = "Guzik", Tekst = "MERGE ALL", Barwa = "Z" }, SR, 192, nil)
			B.palec(g, 0, 70)
			B.klik(g, function() self:_polacz(nil) end)
			return
		end
		B.obraz(info, "lapka", { Position = UO(SR, 96), ZIndex = 2 })
		for i, t in if #self.wZagr + #self.wPlec == 0 then { "NO PETS YET", "PETS IN THE PEN", "EARN PAWS FOR YOU" } else { "PICK A PET", "TAP IT TWICE", "TO MOVE IT" } do B.rowny(info, { Name = "Rada" .. i, Text = t, Px = if i == 1 then 4 else 3, Position = UO(SR, if i == 1 then 152 else 162 + 24 * (i - 1)), ZIndex = 2, TextColor3 = if i == 1 then B.BIEL else B.LILA }) end
		return
	end
	local p, st = w.p, self.o.st
	local d, x = Kafle.dodatek(p), Katalog.wg.PETY[p.id]
	Kafle.glowa(info, x.nazwa:upper(), nil, if d ~= "" and not x.kula and not x.tajny then d else nil, if p.wariant == "zwykly" then B.ZLOTO else Kafle.WAR[p.wariant]:Lerp(B.BIEL, 0.25)) -- kupione i sekretne mają jedną postać, więc nie ma czego dopisywać
	Kafle.kafel(info, w, 62, 112)
	Kafle.wiersze(info, 214, 80, 32, 194, { { nil, Katalog.RZADKOSCI[w.rz] }, { nil, naSekunde(p.dochod), B.ZIELEN }, { nil, if x.kula then "ROYAL ORB" else Wzory.napisPeta(p.id, p.wariant, p.rozmiar):upper() .. (if x.tajny then " CHANCE" else ""), B.ZLOTO } }) -- kupiony zamiast „1 in N” ma, skąd jest, a bohater swoje gole
	-- przycisk mówi, co się stanie, i o ile zmieni się dochód zagrody
	local ustapi = if not w.z and #self.wZagr >= st.miejsca then self.wZagr[#self.wZagr] else nil
	local zmiana = Wzory.razyMonety(st) * (if w.z then -p.dochod else p.dochod - (if ustapi then ustapi.p.dochod else 0))
	local a, r = if w.z then "TAKE OUT" elseif ustapi then "SWAP" else "TO PEN", (if zmiana < 0 then "-" else "+") .. skrot(abs(zmiana))
	local g = self.o:_guzik({ Name = "Guzik", Barwa = if w.z then "Z" else "G" }, SR, 192, nil)
	local px = if B.szer(a, 4) + 14 + B.szer(r, 3) <= 236 then 4 else 3
	local lewy = (264 - B.szer(a, px) - 14 - B.szer(r, 3)) / 2
	B.rowny(g, { Name = "Napis", Text = a, Px = px, Do = "Left", Position = U2(0, lewy, 0.52, 0), ZIndex = 2 })
	local rT = B.rowny(g, { Name = "Zmiana", Text = r, Px = 3, Do = "Left", Position = U2(0, lewy + B.szer(a, px) + 14, 0.54, 0), ZIndex = 2, TextColor3 = if zmiana < 0 then B.CZERWIEN else B.BIEL })
	if zmiana >= 0 then B.pisz(rT, r) end
	B.palec(g, 0, 70)
	B.klik(g, function() if os.clock() - self.ruchT > 0.4 then self:_ruch(w) end end) -- drugie szybkie stuknięcie w przycisk nie cofa pierwszego
	if not Wzory.naSprzedaz(p.id) then -- bohater: zamiast SELL jego moc i słowo, że zostaje
		local moc = Wzory.napisMocy(p.id):upper()
		local a, m = moc:match("^(.+) (BEST PET)$")
		local wiersze = if B.szer(moc, 3) <= Kafle.PANEL - 28 then { moc } else { a, m }
		local y = if #wiersze == 1 then 244 else 238
		for i, t in wiersze do B.rowny(info, { Name = "Moc" .. i, Text = t, Px = 3, Position = UO(SR, y + 19 * (i - 1)), ZIndex = 2, TextColor3 = B.ZIELEN }) end
		B.rowny(info, { Name = "Zostaje", Text = "STAYS FOREVER", Px = 3, Position = UO(SR, y + 4 + 19 * #wiersze), ZIndex = 2, TextColor3 = B.LILA })
		return
	end
	if self.para[w.id] then -- ma parę: zamiast SELL łączenie, które zawsze daje więcej; sprzedać można go dalej w MULTI SELL
		local m = self.o:_guzik({ Name = "Polacz", Barwa = "Z" }, SR, 256, nil)
		local t = lepszyO(p) .. "!"
		local px2 = if B.szer("MERGE", 4) + 14 + B.szer(t, 3) <= 236 then 4 else 3
		local l2 = (264 - B.szer("MERGE", px2) - 14 - B.szer(t, 3)) / 2
		B.rowny(m, { Name = "Napis", Text = "MERGE", Px = px2, Do = "Left", Position = U2(0, l2, 0.52, 0), ZIndex = 2 })
		B.rowny(m, { Name = "Co", Text = t, Px = 3, Do = "Left", Position = U2(0, l2 + B.szer("MERGE", px2) + 14, 0.54, 0), ZIndex = 2, TextColor3 = B.ZLOTO })
		B.palec(m, 0, 70).Position = U2(0.5, 0, 0.5, 7)
		B.klik(m, function() self:_polacz(w) end)
		return
	end
	local b = self.o:_guzik({ Name = "Sprzedaj", Tekst = "SELL", Barwa = "O" }, SR, 256, nil, Wzory.cenaSprzedazy(p))
	B.palec(b, 0, 70).Position = U2(0.5, 0, 0.5, 7) -- niżej, żeby nie wchodziło na pole TO PEN
	B.klik(b, function() self:_sprzedaj(w) end)
end
function P:_opisSprzedazy(info, podskok)
	local n, suma = 0, 0
	for _, w in self.wPlec do
		if self.doSp[w.id] then
			n += 1
			suma += Wzory.cenaSprzedazy(w.p)
		end
	end
	B.rowny(info, { Name = "Nazwa", Text = "MULTI SELL", Px = 4, Grube = true, Position = UO(SR, 26), ZIndex = 2, TextColor3 = POMARANCZ })
	local ileT = B.rowny(info, { Name = "Ile", Text = if n == 0 then "NO PETS PICKED" elseif n == 1 then "1 PET" else n .. " PETS", Px = if n == 0 then 3 else 4, Position = UO(SR, 66), ZIndex = 2, TextColor3 = if n == 0 then B.LILA else B.BIEL })
	local t = skrot(suma)
	local sz, ik = B.szer(t, 5), B.rozmiar("moneta_m") + 10
	local lewy = SR - (sz + ik) / 2
	B.obraz(info, "moneta_m", { AnchorPoint = V2(0, 0.5), Position = UO(lewy, 110), ZIndex = 2 })
	local sumaT = B.rowny(info, { Name = "Suma", Text = t, Px = 5, Do = "Left", Position = UO(lewy + ik, 110), ZIndex = 2, TextColor3 = B.BIEL })
	B.pisz(sumaT, t)
	if podskok then
		B.podskok(ileT, 1.15)
		B.podskok(sumaT, 1.25)
	end
	local g = self.o:_guzik({ Name = "Slabe", Tekst = if n == 0 then "PICK WEAK" else "CLEAR", Barwa = if n == 0 then "Z" else "S" }, SR, 178, nil)
	B.palec(g, 0, 70)
	B.klik(g, function()
		if n == 0 then return self:_slabe() end
		table.clear(self.doSp)
		self:_znaki()
		self:_opis(true)
	end)
	local b = self.o:_guzik({ Name = "Sprzedaj", Tekst = "SELL", Barwa = if n == 0 then "S" else "O" }, SR, 246, nil)
	B.palec(b, 0, 70)
	B.klik(b, function() self:_sprzedajWiele() end)
end
return P
