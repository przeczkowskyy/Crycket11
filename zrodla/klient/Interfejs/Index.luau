-- PET INDEX: spis wszystkich zwierzaków do zdobycia pod własnym przyciskiem (przycisk rysuje Hud). Każda grupa to rząd: THE TEAM (bohaterowie filmu, pewna nagroda za gole), krainy po kolei, sekretne, a na końcu kula ROYAL ORB i CLUB PET (prezent za dołączenie do grupy): te dwie nie liczą się do kompletu.
-- U góry łączny postęp, pod nim pasek krain (wypełnia się od dołu razem z kompletem, stuknięcie przewija do krainy), po prawej opis krainy albo wskazanego zwierzaka. Nieodkryty to ciemna sylwetka, nieodkryty SECRET złoty „?”, a nieodkryty bohater sylwetka z nazwą i licznikiem goli: ma być widać, kto przyjdzie i kiedy.
-- Wszystko liczy się z Katalogu i Oferty: nowa kraina sama dostaje rząd i pole na pasku.
--   n = Index.nowy(gui, f);  n:stan(st, klucze);  n:dopasuj(wysokosc, szerokosc);  n:otworz();  n:zamknij();  n:zaznacz() (pad);  n.otwarte, n.zmiana;  n.ileNowych: odkryte od ostatniego otwarcia (tylko w tej sesji)
--   f: { zmiana() po otwarciu i zamknięciu;  nowosci(ile);  komplet(kraina, ile procent razem) po odkryciu jej ostatniego zwierzaka;  nagrody() otwiera okno GOAL REWARDS (przycisk w opisie THE TEAM) }
-- Każda kraina z kompletem daje na stałe Katalog.KOMPLET% więcej monet: mówi o tym opis krainy, jej nagłówek i licznik w prawym górnym rogu.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Sklep = require(script.Parent:WaitForChild("RobuxPokaz")) -- obrazek kuli
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor = math.min, math.max, math.floor
local skrot = Liczby.skrot
local K = Enum.KeyCode
local X = {}
X.__index = X
local SZER, WYS = 960, 432 -- okno 240 × 108 pikseli rysunku, tak jak plecak
local NAD = 28 -- miejsce na nazwę krainy nad kafelkami; w liście mieszczą się dokładnie dwa rzędy i nazwa trzeciego
local RZAD = Kafle.Y + NAD
local GORA, DOL = 112, 388 -- lista i opis: pod paskiem krain, do dolnej ramy
local SR = Kafle.PANEL / 2
local CIEN = RGB(34, 24, 66) -- sylwetka nieodkrytego
local BARWY = { druzyna = Katalog.RZADKOSCI.hero.kolor, sekret = RGB(214, 158, 30), kula = RGB(150, 84, 236), klub = Katalog.RZADKOSCI.club.kolor2 }

---------------------------------------------------------------- co jest w spisie
local function grupy(zakaz)
	local g = {}
	for i, k in Katalog.STREFY do g[i] = { nr = i, nazwa = k.nazwa, gdzie = k.nazwa, barwa = Skille.STREFY[k.id].a, pety = {} } end
	for _, p in Katalog.PETY do table.insert(g[Katalog.wg.STREFY[p.strefa].nr].pety, p) end
	table.insert(g, 1, { nazwa = "THE TEAM", barwa = BARWY.druzyna, pety = Katalog.BOHATEROWIE, druzyna = true }) -- na początku: pierwszy bohater przychodzi już przy drugim golu
	table.insert(g, { nazwa = "SECRET PETS", gdzie = "ANY CAPSULE", barwa = BARWY.sekret, pety = Katalog.SEKRETNE, sekret = true })
	if not zakaz then table.insert(g, { nazwa = "ROYAL ORB", gdzie = "ROYAL ORB", barwa = BARWY.kula, pety = Oferta.PETY, kula = true }) end -- gdzie losowania za Robux są zakazane, kuli nie ma też w spisie
	table.insert(g, { nazwa = "CLUB PET", barwa = BARWY.klub, pety = { Katalog.KLUB }, klub = true })
	return g
end
local function goli(n) return n .. (if n == 1 then " GOAL" else " GOALS") end
function X:_licz() -- rzeczy dla siatki (każda grupa zaczyna nowy rząd), a w grupach: rzad, mam, nowe
	local w, mam, ile = {}, 0, 0
	local odkryte, gole = self.st.odkryte or {}, self.st.gole or 0
	for _, g in self.grupy do
		g.rzad, g.mam, g.nowe = #w // Kafle.W_RZEDZIE, 0, 0
		for _, x in g.pety do
			local ma, nowy = odkryte[x.id] == true, self.swieze[x.id] == true
			if ma then g.mam += 1 end
			if nowy then g.nowe += 1 end
			local szansa = if x.procent then tostring(x.procent) .. "%" else Wzory.napisPeta(x.id, "zwykly", "normal") -- bohater ma tu swoje gole
			table.insert(w, {
				id = x.id, x = x, g = g, ma = ma, nowy = nowy, szansa = szansa,
				ikona = if not ma and x.strefa then x.id .. "_g" else x.id, -- barwić najłatwiej szary obrazek, ale sekretne, bohaterowie i te z kuli go nie mają
				rz = x.rzadkosc, odcien = if ma then nil else CIEN, tajny = not ma and x.rzadkosc == "secret",
				stat = if x.bohater then Kafle.postep(x, gole) elseif x.procent and x.procent < 0.001 then "1/" .. Kafle.krotko(math.round(100 / x.procent)) elseif szansa:find("%d%d%d%d%a") then "1/" .. Kafle.krotko(Wzory.szansa(x.id)) else (szansa:gsub("1 in ", "1/")), -- „0.0005%” nie mieści się na kafelku
				statB = if x.bohater and ma then B.ZLOTO else nil,
			})
			if g.klub then w[#w].stat = "FREE" end
		end
		if not (g.kula or g.klub) then mam, ile = mam + g.mam, ile + #g.pety end
		while #w % Kafle.W_RZEDZIE > 0 do table.insert(w, { pusty = true }) end
	end
	self.rzeczy, self.mam, self.ile = w, mam, ile
end

---------------------------------------------------------------- nowości: odkryte w tej sesji, a jeszcze nieobejrzane w spisie
function X.nowy(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = false, nowe = {}, swieze = {}, ileNowych = 0, gdzie = 1 }, X)
	s.k = B.kontekst("Index", 2100)
	return s
end
function X:stan(st, klucze)
	local pierwszy = self.st == nil
	self.st = st
	if not (pierwszy or klucze.odkryte or (st.losoweZakaz == true) ~= self.zakaz) then return end
	self.zakaz = st.losoweZakaz == true
	self.grupy = grupy(self.zakaz)
	local jest, ile, byla = {}, 0, self.premia or 0
	self.premia = Wzory.premia(st)
	for _, g in self.grupy do
		for _, x in g.pety do
			if not (st.odkryte and st.odkryte[x.id]) then continue end
			jest[x.id] = true
			if not pierwszy and not self.byly[x.id] then self.nowe[x.id], g.swieza = true, true end
		end
		if g.nr and g.swieza and Wzory.brakuje(st, Katalog.STREFY[g.nr]) == 0 then
			byla += Katalog.KOMPLET
			self.f.komplet(g, byla) -- dwie krainy naraz: suma rośnie po kolei
		end
	end
	for id in self.nowe do if jest[id] then ile += 1 else self.nowe[id] = nil end end -- po wyzerowaniu gry nic nie jest nowe
	self.byly = jest
	if self.otwarte then -- gracz właśnie na to patrzy
		for id in self.nowe do self.swieze[id] = true end
		self.nowe, ile = {}, 0
		self:_odswiez()
	end
	if ile ~= self.ileNowych then
		self.ileNowych = ile
		self.f.nowosci(ile)
	end
end

---------------------------------------------------------------- budowa okna: dopiero przy pierwszym otwarciu
function X:_buduj()
	local s = self
	local dom = B.ramka(s.gui, { Name = "Index", Size = US(1, 1), Visible = false })
	s.dom = dom
	local tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(24, 10, 50), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, dom)
	tlo.Activated:Connect(function() s:zamknij() end)
	s.okno = B.okno(dom, { Tytul = "PET INDEX", Szer = SZER / B.U, Wys = WYS / B.U })
	local rama = s.okno.rama
	B.akcja(s.k, "Zamknij", { K.X, K.Tab, K.E, K.Q, K.ButtonB }, s.okno.zamknij):Connect(function() s:zamknij() end)
	for nazwa, w in { Wstecz = { K.ButtonL1, -1 }, Dalej = { K.ButtonR1, 1 } } do -- krainy z pada
		B.akcja(s.k, nazwa, { w[1] }):Connect(function() s:_skocz((s.gdzie - 1 + w[2]) % #s.grupy + 1, true) end)
	end
	-- łączny postęp na górnej ramie, na lewo od tytułu
	s.razem = B.pasek(rama, { Name = "Razem", Szer = 208, Barwa = "Z", AnchorPoint = V2(0, 0.5), Position = UO(66, 16), ZIndex = 5 })
	B.obraz(s.razem.dom, "puchar", { Position = UO(-22, 18), ZIndex = 4 })
	s.razemT = B.napis(s.razem.dom, { Name = "Napis", Text = "", Px = 4, Szer = 180, Position = UO(104, 21), ZIndex = 4 })
	s.sumaL = B.licznik(rama, { Name = "Premia", Ikona = "moneta_m", TextColor3 = B.ZIELEN, Position = UO(800, 14), ZIndex = 5 }) -- ile dają wszystkie komplety razem
	s.pady = {}
	for i, t in { "LB", "RB" } do s.pady[i] = B.klawisz(rama, t, { Name = "Pad" .. t, Position = UO(716 + 64 * i, 18), ZIndex = 5 }) end -- na padzie krainy zmieniają się bumperami
	s.pasek = B.ramka(rama, { Name = "Krainy", Position = UO(44, 46), Size = UO(SZER - 88, 64), ZIndex = 4 })
	s.pola = {}
	s.wybrane = B.ramka(s.pasek, { Name = "Wybrana", AnchorPoint = V2(0.5, 0.5), Size = UO(64, 56), BackgroundTransparency = 0, BackgroundColor3 = B.BIEL, ZIndex = 0 }) -- biała obwódka z wyciętymi rogami, tak jak rama pola
	B.ramka(s.wybrane, { AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(56, 64), BackgroundTransparency = 0, BackgroundColor3 = B.BIEL })
	s.lista = B.przewijana(rama, { Name = "Lista", Position = UO(48, GORA), Size = UO(536, DOL - GORA), ZIndex = 3 })
	s.siatka = Kafle.siatka(s.lista, function(w) s:_wybierz(w) end, function(w, b) -- na padzie opis idzie za zaznaczeniem, tylko zaraz po skoku do krainy zostaje opis krainy
		if s.cichy ~= b then s:_wybierz(w) end
		s.cichy = nil
	end)
	s.siatka.krok, s.siatka.nad = RZAD, NAD
	s.lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function() s:_przewin() end)
	s.naglowki = {}
	local plyta = B.ramka(rama, { Name = "Plyta", Position = UO(592, GORA), Size = UO(Kafle.PANEL, DOL - GORA), ClipsDescendants = true, ZIndex = 3 }) -- obrazek płyty jest wyższy
	B.obraz(plyta, "plyta_80x73", { AnchorPoint = V2(0, 0) })
	s.info = B.ramka(rama, { Name = "Info", Position = UO(592, GORA), Size = UO(Kafle.PANEL, DOL - GORA), ZIndex = 4 })
	s:_miary()
end
function X:_pole(i, g) -- pole krainy na pasku; w nazwach części stoi numer krainy, bo THE TEAM przed nimi ma 0
	local p = {}
	local b = B.guzik(self.pasek, "slot", { Name = "Kraina" .. i - 1, Size = UO(56, 56) })
	p.b = b
	p.tlo = B.ramka(b, { Name = "Tlo", Position = UO(8, 8), Size = UO(40, 40), BackgroundTransparency = 0 })
	p.pelne = B.ramka(b, { Name = "Pelne", AnchorPoint = V2(0, 1), Position = UO(8, 48), Size = UO(40, 0), BackgroundTransparency = 0, ZIndex = 2 })
	p.t = B.rowny(b, { Name = "Nr", Text = "", Px = if g.nr and g.nr > 9 then 4 else 5, Szer = 56, Position = UO(28, 29), ZIndex = 4 })
	p.kula = Sklep.obraz(b, "kula_m", { Name = "Kula", Position = UO(28, 26), ZIndex = 3, Visible = false })
	p.pilka = B.obraz(b, "IconBall_m", { Name = "Pilka", Position = UO(28, 27), ZIndex = 3, Visible = false }) -- THE TEAM przychodzi za gole
	p.prezent = Sklep.obraz(b, "zakl_free", { Name = "Prezent", Position = UO(28, 27), ZIndex = 3, Visible = false }) -- CLUB PET to prezent z zakładki FREE w sklepie
	p.pt = B.obraz(b, "ptaszek_m", { Position = UO(48, 8), ZIndex = 5, Visible = false })
	p.n = B.napis(b, { Name = "Nowe", Text = "NEW", Px = 3, Position = UO(28, 5), TextColor3 = B.ZLOTO, ZIndex = 6, Visible = false })
	B.palec(b, 0, 68)
	B.klik(b, function() self:_skocz(i) end)
	return p
end

---------------------------------------------------------------- rysowanie
function X:_odswiez()
	self:_licz()
	self.razem.ustaw(self.mam / max(1, self.ile))
	self.razemT.Text = self.mam .. "/" .. self.ile
	self.sumaL.Napis.Text = "+" .. self.premia .. "%"
	self.gdzie = min(self.gdzie, #self.grupy)
	local krok = self.pasek.Size.X.Offset / #self.grupy
	for i = 1, max(#self.grupy, #self.pola) do
		local g = self.grupy[i]
		self.pola[i] = self.pola[i] or self:_pole(i, g)
		self.naglowki[i] = self.naglowki[i] or {
			B.rowny(self.lista, { Name = "Naglowek" .. i - 1, Text = "", Px = 4, Szer = 420, Do = "Left", ZIndex = 2 }),
			B.rowny(self.lista, { Name = "NaglowekIle" .. i - 1, Text = "", Px = 4, Szer = 90, Do = "Right", ZIndex = 2 }),
			B.rowny(self.lista, { Name = "NaglowekPremia" .. i - 1, Text = "+" .. Katalog.KOMPLET .. "%", Px = 4, Do = "Right", ZIndex = 2, TextColor3 = B.ZIELEN }),
		}
		local p, n = self.pola[i], self.naglowki[i]
		p.b.Visible, n[1].Visible, n[2].Visible, n[3].Visible = g ~= nil, g ~= nil, g ~= nil, false
		if not g then continue end
		local caly = g.mam == #g.pety
		p.x = floor(krok * (i - 0.5) + 0.5)
		p.b.Palec.Size = UO(floor(krok), 68)
		p.tlo.BackgroundColor3, p.pelne.BackgroundColor3 = g.barwa:Lerp(B.ATRAMENT, 0.55), g.barwa:Lerp(B.ATRAMENT, 0.08)
		p.pelne.Visible, p.pelne.Size = g.mam > 0, UO(40, B.U * max(1, floor(10 * g.mam / #g.pety))) -- co piksel rysunku
		p.t.Text, p.t.TextColor3 = if g.nr then tostring(g.nr) else "?", if g.nr then B.BIEL else B.ZLOTO
		p.t.Visible, p.kula.Visible, p.pilka.Visible, p.prezent.Visible = g.nr ~= nil or g.sekret == true, g.kula == true, g.druzyna == true, g.klub == true
		p.pilka.Position = UO(28, if g.nowe > 0 then 31 else 27)
		p.prezent.Position = p.pilka.Position
		p.pt.Visible, p.n.Visible = caly and g.nowe == 0, g.nowe > 0
		p.t.Position = UO(28, if g.nowe > 0 then 33 else 29) -- numer robi miejsce na NEW
		local barwa, y = if caly then B.ZLOTO else B.BIEL, g.rzad * RZAD + 17
		n[1].Text, n[2].Text = (if g.nr then g.nr .. ". " else "") .. g.nazwa, g.mam .. "/" .. #g.pety
		n[1].Position, n[2].Position, n[1].TextColor3, n[2].TextColor3 = UO(6, y), UO(Kafle.W_RZEDZIE * Kafle.X - 2, y), barwa, barwa
		n[3].Visible, n[3].Position = caly and g.nr ~= nil, UO(Kafle.W_RZEDZIE * Kafle.X - 22 - B.szer(n[2].Text, 4), y)
	end
	self.lista.CanvasSize = UO(0, self.grupy[#self.grupy].rzad * RZAD + DOL - GORA) -- także ostatnia grupa może stanąć u samej góry
	self.siatka:daj(self.rzeczy)
	self:_pokazPole()
	self:_padem()
	self:_opis()
end
function X:_padem()
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	for _, k in self.pady do k.Visible = pad end
	self.sumaL.Visible = not pad and self.premia > 0 -- na padzie stoją tam LB i RB, a sumę mówi opis krainy
end
function X:_pokazPole() -- kraina, która stoi u góry listy, ma jasną ramę z białą obwódką
	for i, p in self.pola do
		if not p.x then continue end
		local ten = i == self.gdzie
		B.dajObraz(p.b, if ten then "slotG" else "slot")
		p.b.Position = UO(p.x, if ten then 30 else 32)
		if ten then self.wybrane.Position = p.b.Position end
	end
end
function X:_przewin()
	if not self.otwarte then return end
	self.siatka:przewin()
	local rzad, gdzie = floor(self.siatka:kadr() / RZAD + 0.4), 1
	for i, g in self.grupy do if g.rzad <= rzad then gdzie = i end end
	if gdzie == self.gdzie then return end
	self.gdzie = gdzie
	self:_pokazPole()
	if not self.wyb then self:_opis() end
end
function X:_skocz(i, pad) -- przewija do krainy i pokazuje jej opis
	self.gdzie, self.wyb = i, nil
	self.siatka:naKadr(self.grupy[i].rzad * RZAD)
	self:_przewin()
	self.gdzie = i -- silnik mógł przyciąć przewinięcie
	self:_pokazPole()
	self:_opis()
	if pad then
		local cel = self.siatka:kafel(self.rzeczy[self.grupy[i].rzad * Kafle.W_RZEDZIE + 1]) or self.pola[i].b
		if GuiService.SelectedObject ~= cel then self.cichy, GuiService.SelectedObject = cel, cel end
	end
end
function X:_wybierz(w)
	self.wyb = w.id
	self:_opis()
end
function X:_opis()
	local info, wyb, nr = self.info, nil, nil
	for _, x in info:GetChildren() do x:Destroy() end
	for i, w in self.rzeczy do if self.wyb and w.id == self.wyb then wyb, nr = w, i end end
	self.siatka:zaznacz(nr)
	local function wiersz(nazwa, t, px, y, barwa) return B.rowny(info, { Name = nazwa, Text = t, Px = px, Grube = nazwa == "Ile", Position = UO(SR, y), ZIndex = 2, TextColor3 = barwa }) end
	if wyb then
		local x, g = wyb.x, wyb.g
		local rz = Katalog.RZADKOSCI[x.rzadkosc]
		if x.bohater then return self:_opisBohatera(info, wyb, wiersz) end
		Kafle.glowa(info, if wyb.tajny and g.sekret then "???" else x.nazwa:upper(), nil, rz) -- tych z kuli nie ma co ukrywać: sklep pokazuje ich nazwy
		Kafle.kafel(info, wyb, 62, 112)
		Kafle.wiersze(info, 214, 94, 36, 194, { if x.razy then { nil, "x" .. tostring(x.razy) .. " BEST PET", B.ZIELEN } else { nil, "+" .. skrot(Wzory.dochod(x.id)) .. "/s", B.ZIELEN }, { nil, wyb.szansa:upper(), B.ZLOTO } })
		if g.klub then -- nazwy nie ukrywa, a drogę mówi wprost: to prezent, a nie traf
			wiersz("Skad", if wyb.ma then "THANK YOU FOR" else "JOIN OUR GROUP", 3, 178, B.LILA)
			wiersz("Gdzie", if wyb.ma then "JOINING US!" else "FREE IN THE SHOP", Kafle.pxDo("FREE IN THE SHOP", Kafle.PANEL - 20), 203, B.BIEL)
			wiersz("Stan", if wyb.ma then "FOUND!" else "NOT YOURS YET", 4, 243, if wyb.ma then B.ZIELEN else B.LILA)
			return
		end
		wiersz("Skad", if g.kula then "COMES FROM THE" elseif g.sekret then "CAN HIDE IN" else "SCORE GOALS IN", 3, 178, B.LILA)
		wiersz("Gdzie", g.gdzie, Kafle.pxDo(g.gdzie, Kafle.PANEL - 20), 203, B.BIEL)
		wiersz("Stan", if wyb.ma then "FOUND!" else "NOT FOUND YET", 4, 243, if wyb.ma then B.ZIELEN else B.LILA)
		return
	end
	local g = self.grupy[self.gdzie]
	local caly = g.mam == #g.pety
	local bohater, brakuje = nil, nil
	if g.druzyna then bohater, brakuje = Wzory.nastepnyBohater(self.st) end
	wiersz("Nazwa", g.nazwa, Kafle.pxDo(g.nazwa, Kafle.PANEL - 20), 32, B.BIEL)
	wiersz("Ile", g.mam .. "/" .. #g.pety, 6, 80, if caly then B.ZLOTO else B.BIEL)
	B.pasek(info, { Name = "Postep", Szer = 264, Barwa = if caly then "Z" else "G", Position = UO(SR, 128), ZIndex = 2 }).ustaw(g.mam / #g.pety)
	if g.nr then -- za komplet krainy premia na stałe
		wiersz("Rada1", if caly then "YOU FOUND THEM ALL!" else "FIND ALL " .. #g.pety .. " TO GET", 3, 162, B.BIEL)
		wiersz("Premia", "+" .. Katalog.KOMPLET .. "% PAWS", 5, 191, B.ZIELEN)
		wiersz("Rada2", "FOREVER!", 3, 220, B.BIEL)
	elseif bohater then -- kto następny i ile jeszcze
		wiersz("Rada1", "NEXT: " .. bohater.nazwa:upper(), 3, 164, B.BIEL)
		wiersz("Nastepny", if brakuje == 0 then "NEXT GOAL!" else goli(brakuje) .. " TO GO", Kafle.pxDo(goli(brakuje) .. " TO GO", Kafle.PANEL - 20), 192, B.ZLOTO)
	else
		local rada = if g.klub then (if caly then { "THANK YOU FOR", "JOINING US!" } else { "JOIN OUR GROUP", "FREE IN THE SHOP" }) elseif caly then { "YOU FOUND", "THEM ALL!" } elseif g.kula then { "ONLY FROM THE", "ORB IN THE SHOP" } else { "ANY CAPSULE CAN", "HIDE ONE OF THEM!" }
		wiersz("Rada1", rada[1], 3, 172, if caly then B.ZIELEN else B.BIEL)
		wiersz("Rada2", rada[2], 3, 194, if caly then B.ZIELEN else B.BIEL)
	end
	if g.druzyna then -- bohaterowie i strzały za gole razem: okno GOAL REWARDS (Nagrody.luau)
		local b = B.przycisk(info, { Name = "Nagrody", Barwa = "Z", Szer = 66, Tekst = "GOAL REWARDS", Px = 3, Ikona = "IconBall_m", Position = UO(SR, 238), ZIndex = 2 })
		B.palec(b, 0, 72)
		B.klik(b, function() self.f.nagrody() end)
		return
	end
	if self.premia > 0 and not self.sumaL.Visible then wiersz("Wskaz", "TOTAL BONUS +" .. self.premia .. "%", 3, 252, B.ZLOTO) else wiersz("Wskaz", "PICK A PET", 3, 252, B.LILA) end
end

-- bohater: moc, a pod nią, za ile goli przyjdzie (z paskiem) albo za ile przyszedł. Nazwy się nie ukrywa: to na niego się czeka
function X:_opisBohatera(info, wyb, wiersz)
	local x, gole, rekord = wyb.x, self.st.gole or 0, self.st.najlepszy or 0
	Kafle.glowa(info, x.nazwa:upper(), nil, Katalog.RZADKOSCI[x.rzadkosc])
	Kafle.kafel(info, wyb, 62, 112)
	local moc, w = Wzory.napisMocy(x.id):upper(), {}
	if x.razy == 1 then moc = moc:gsub(" BEST PET$", "") table.insert(w, { nil, moc, B.ZIELEN }) moc = "BEST PET" end -- „DOUBLES YOUR BEST PET” nie mieści się obok kafelka w jednym wierszu
	table.insert(w, { nil, moc, B.ZIELEN })
	if rekord > 0 then table.insert(w, { nil, "+" .. skrot(Wzory.dochod(x.id, nil, nil, rekord)) .. "/s", B.ZLOTO }) end -- tyle zarabiałby dziś u tego gracza
	Kafle.wiersze(info, 214, 112 - 16 * (#w - 1), 32, 194, w)
	if wyb.ma then
		wiersz("Skad", "JOINED YOU AFTER", 3, 178, B.LILA)
		wiersz("Gdzie", goli(x.gole), 4, 203, B.BIEL)
		return wiersz("Stan", "FOUND!", 4, 243, B.ZIELEN)
	end
	wiersz("Gdzie", "SCORE " .. goli(x.gole), Kafle.pxDo("SCORE " .. goli(x.gole), Kafle.PANEL - 20), 178, B.BIEL)
	B.pasek(info, { Name = "Postep", Szer = 264, Barwa = "Z", Position = UO(SR, 214), ZIndex = 2 }).ustaw(min(1, gole / x.gole))
	wiersz("Licznik", min(gole, x.gole) .. "/" .. x.gole, 4, 215, B.BIEL).ZIndex = 4
	return wiersz("Stan", if gole >= x.gole then "WITH YOUR NEXT GOAL!" else goli(x.gole - gole) .. " TO GO", 3, 252, B.LILA)
end

---------------------------------------------------------------- otwieranie
function X:_miary()
	if self.okno and self.wys then self.okno.sk.Scale = min(1, self.wys / self.okno.pelna, self.szer / (SZER + 24)) end
end
function X:dopasuj(wysokosc, szerokosc)
	local inne = self.wys ~= wysokosc or self.szer ~= szerokosc
	self.wys, self.szer = wysokosc, szerokosc
	self:_miary()
	if self.otwarte and inne then self:_skocz(self.gdzie) end -- po obrocie telefonu ta sama kraina, a nie te same punkty
end
function X:zaznacz() -- pad: coś w oknie musi być zaznaczone
	if not self.otwarte then return end
	self:_padem()
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then return self:_opis() end
	self:_skocz(self.gdzie, true)
end
function X:otworz()
	if self.otwarte or not self.st or os.clock() - (self.zmiana or 0) < 0.2 then return end -- jedno naciśnięcie nie może zamknąć i od razu otworzyć
	if not self.dom then self:_buduj() end
	self.otwarte, self.zmiana, self.wyb = true, os.clock(), nil
	self.swieze, self.nowe, self.ileNowych = self.nowe, {}, 0
	self.f.nowosci(0)
	self.dom.Visible, self.k.Enabled = true, true
	self:_odswiez()
	local cel = self.gdzie -- tam, gdzie gracz był ostatnio, chyba że odkrył coś nowego
	for i, g in self.grupy do if g.nowe > 0 then cel = i break end end
	self:_skocz(cel)
	self:zaznacz()
	task.delay(0, function() -- zaraz po otwarciu silnik przycina położenie do starego rozmiaru listy, więc klatkę później jeszcze raz
		if self.otwarte and not self.wyb then self:_skocz(cel) end
	end)
	B.podskok(self.okno.tytul, 0.7)
	self.f.zmiana()
end
function X:zamknij(zaraz) -- zaraz: bez czekania, gdy gra przechodzi do sceny
	if not self.otwarte or not zaraz and os.clock() - self.zmiana < 0.2 then return end
	self.otwarte, self.zmiana = false, os.clock()
	self.dom.Visible, self.k.Enabled = false, false
	GuiService.SelectedObject = nil
	self.f.zmiana()
end
return X
