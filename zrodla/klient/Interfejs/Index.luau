-- PET INDEX: spis wszystkich zwierzaków do zdobycia pod własnym przyciskiem (przycisk rysuje Hud). Każda grupa to rząd: THE TEAM (bohaterowie filmu, pewna nagroda za gole), krainy po kolei, sekretne, a na końcu kula ROYAL ORB i CLUB PET (prezent za dołączenie do grupy): te dwie nie liczą się do kompletu.
-- U góry łączny postęp, pod nim zakładki (stuknięcie przewija listę do pierwszej karty z tej zakładki, następne do kolejnej), po prawej opis krainy albo wskazanego zwierzaka. Nieodkryty to ciemna sylwetka, nieodkryty SECRET złoty „?”, a nieodkryty bohater sylwetka z nazwą i licznikiem goli: ma być widać, kto przyjdzie i kiedy.
-- Każda grupa to karta: baner z widokiem krainy, pod nim pasek z nazwą i licznikiem, niżej kafelki. Karty stykają się i mają całą szerokość, więc fioletowego tła okna nie widać (Paweł 30.12.2026). Na końcu dwa spisy bez kompletu: SIZES i MATERIALS, czyli ile razy więcej łapek daje wielkość i materiał.
-- Przycisk SKILLS w rogu (na padzie Y) zmienia okno w SKILL INDEX: to samo dla strzałów, karta na każdy notatnik z jego szansami, a na końcu strzały spoza notatników. Ten sam strzał bywa w kilku notatnikach, a do licznika wchodzi raz.
-- Wszystko liczy się z Katalogu i Oferty: nowa kraina sama dostaje kartę (baner dopisz w BANER).
--   n = Index.nowy(gui, f);  n:stan(st, klucze);  n:dopasuj(wysokosc, szerokosc);  n:otworz();  n:zamknij();  n:zaznacz() (pad);  n.otwarte, n.zmiana;  n.ileNowych: zwierzaki i strzały odkryte od ostatniego otwarcia (tylko w tej sesji)
--   f: { zmiana() po otwarciu i zamknięciu;  nowosci(ile);  komplet(kraina, ile procent razem) po odkryciu jej ostatniego zwierzaka;  nagrody() otwiera okno GOAL REWARDS (przycisk w opisie THE TEAM) }
-- Każda kraina z kompletem daje na stałe Katalog.KOMPLET% więcej monet: mówi o tym opis krainy, jej nagłówek i licznik w prawym górnym rogu.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local Grafiki = require(Crycket:WaitForChild("Grafiki"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor = math.min, math.max, math.floor
local skrot = Liczby.skrot
local K = Enum.KeyCode
local X = {}
X.__index = X
local SZER, WYS = 960, 432 -- okno 240 × 108 pikseli rysunku, tak jak plecak
local BAN, PODPIS, ODSTEP = 72, 30, 22 -- karta krainy: baner, pasek z nazwą; pusty dół karty pod kafelkami
local NAD = BAN + PODPIS + 6 -- od góry karty do kafelków
local KARTA, X0 = 560, 14 -- szerokość karty (od ramy okna do płyty z opisem) i wcięcie kafelków
local ZAKL = { -- w kolejności kart na liście
	pety = { { "team", "TEAM" }, { "worlds", "WORLDS" }, { "special", "SPECIAL" }, { "sizes", "SIZES" }, { "materials", "MATERIALS" } },
	strzaly = { { "n1", "NOTES 1-3" }, { "n2", "NOTES 4-6" }, { "n3", "NOTES 7-9" }, { "n4", "NOTES 10+" }, { "extra", "SPECIAL" } },
}
local TYTUL = { pety = "PET INDEX", strzaly = "SKILL INDEX" }
local BANER = {} -- [nazwa] = miejsce w pliku; kolejność jak w narzedzia/mix/ui_index.py
for i, n in { "trawa", "pustynia", "candy", "ocean", "wulkan", "kosmos", "lodowiec", "miasto", "olimp", "widmo", "smocza", "druzyna", "sekret", "kula", "klub", "wielkosci", "materialy", "notes1", "notes2", "notes3", "notes4", "notes5", "notes6", "notes7", "notes8", "notes9", "notes10", "notes11", "nagrody" } do BANER[n] = V2((i - 1) % 3 * 282, (i - 1) // 3 * 38) end
local WZOR = "lis" -- na nim spisy pokazują wielkości i materiały
local GORA, DOL = 112, 388 -- lista i opis: pod paskiem krain, do dolnej ramy
local SR = Kafle.PANEL / 2
local CIEN = RGB(34, 24, 66) -- sylwetka nieodkrytego
local ZAMEK = RGB(120, 110, 165) -- strzał, którego gracz nie ma: ikona jest kwadratem, więc przygaszona, a nie czarna (jak w plecaku)
local CZERN = RGB(18, 18, 26) -- do niej ciemnieją tła kart; atrament okna jest fioletowy
local BARWY_N = { RGB(30, 104, 226), RGB(190, 60, 120), RGB(214, 148, 24), RGB(30, 176, 186), RGB(226, 100, 30), RGB(44, 74, 170), RGB(70, 176, 236), RGB(230, 50, 146), RGB(196, 172, 104), RGB(84, 150, 58), RGB(196, 30, 50) } -- notatniki, jak ich okładki
local BARWY = { druzyna = Katalog.RZADKOSCI.hero.kolor, sekret = RGB(214, 158, 30), kula = RGB(206, 66, 154), klub = RGB(232, 150, 40), rozmiary = RGB(52, 160, 236), warianty = RGB(30, 150, 140), nagrody = RGB(226, 166, 40) }

---------------------------------------------------------------- co jest w spisie
local function grupy(zakaz)
	local g = {}
	for i, k in Katalog.STREFY do g[i] = { nr = i, nazwa = k.nazwa, gdzie = k.nazwa, baner = k.id, barwa = Skille.STREFY[k.id].a, pety = {} } end
	for _, p in Katalog.PETY do table.insert(g[Katalog.wg.STREFY[p.strefa].nr].pety, p) end
	table.insert(g, 1, { nazwa = "THE TEAM", baner = "druzyna", barwa = BARWY.druzyna, pety = Katalog.BOHATEROWIE, druzyna = true }) -- na początku: pierwszy bohater przychodzi już przy drugim golu
	table.insert(g, { nazwa = "SECRET PETS", baner = "sekret", karta = RGB(92, 92, 104), gdzie = "ANY CAPSULE", barwa = BARWY.sekret, pety = Katalog.SEKRETNE, sekret = true })
	if not zakaz then table.insert(g, { nazwa = "ROYAL ORB", baner = "kula", gdzie = "ROYAL ORB", barwa = BARWY.kula, pety = Oferta.PETY, kula = true }) end -- gdzie losowania za Robux są zakazane, kuli nie ma też w spisie
	table.insert(g, { nazwa = "CLUB PET", baner = "klub", barwa = BARWY.klub, pety = { Katalog.KLUB }, klub = true })
	for _, x in g do x.zakl = if x.nr then "worlds" elseif x.druzyna then "team" else "special" end -- karta: barwa tła, gdy ma być inna niż barwa grupy
	-- spisy. Zwykłej wielkości i zwykłego materiału w nich nie ma, bo to do nich porównuje się resztę
	table.insert(g, { nazwa = "SIZES", baner = "wielkosci", barwa = BARWY.rozmiary, pety = {}, spis = "ROZMIARY", jeden = "A SIZE", zakl = "sizes" })
	table.insert(g, { nazwa = "MATERIALS", baner = "materialy", barwa = BARWY.warianty, pety = {}, spis = "WARIANTY", jeden = "A MATERIAL", zakl = "materials" })
	return g
end
local function grupyStrzalow() -- notatniki po kolei, każdy ze swoimi skillami od najczęstszego; na końcu strzał za gole i ten ze sklepu
	local g = {}
	for i, n in Katalog.NOTATNIKI do
		local s = {}
		for _, k in Katalog.SKILLE do if (n.szanse[k.id] or 0) > 0 then table.insert(s, k) end end
		g[i] = { nr = i, nazwa = n.nazwa:upper(), baner = n.id, barwa = BARWY_N[i] or BARWY.rozmiary, pety = {}, strzaly = s, n = n, zakl = ZAKL.strzaly[min(4, (i - 1) // 3 + 1)][1] }
	end
	local s = {}
	for _, k in Katalog.SKILLE do if k.gole or k.premium then table.insert(s, k) end end
	table.insert(g, { nazwa = "SPECIAL SKILLS", baner = "nagrody", barwa = BARWY.nagrody, pety = {}, strzaly = s, zakl = "extra" })
	return g
end
local function razy(n) return "x" .. (if n < 1000 then tostring(n) else skrot(n)) end
local function wSpisie(g) -- wielkości albo materiały na kafelki: ten sam lis, a zamiast zarobku mnożnik
	local w = {}
	for _, x in Katalog[g.spis] do
		if x.mnoznik == 1 then continue end
		local wielkosc = g.spis == "ROZMIARY"
		local k = Kafle.pet({ uid = g.spis .. x.id, id = WZOR, wariant = if wielkosc then "zwykly" else x.id, rozmiar = if wielkosc then x.id else "normal", dochod = 0 })
		k.x, k.g, k.ma, k.rz, k.barwa, k.stat = x, g, true, nil, g.barwa:Lerp(B.BIEL, 0.25), razy(x.mnoznik)
		table.insert(w, k)
	end
	return w
end
local function goli(n) return n .. (if n == 1 then " GOAL" else " GOALS") end
function X:_licz() -- rzeczy dla siatki (każda grupa zaczyna nowy rząd), a w grupach: rzad, mam, nowe
	local w, mam, ile, rzedy, y = {}, 0, 0, {}, 0
	local odkryte, gole = self.st.odkryte or {}, self.st.gole or 0
	local liczone = {} -- strzał z kilku notatników liczy się raz
	for _, g in self.grupy do
		g.rzad, g.mam, g.nowe, g.y = #w // Kafle.W_RZEDZIE, 0, 0, y
		if g.spis then for _, x in wSpisie(g) do table.insert(w, x) end end
		for _, k in g.strzaly or {} do
			local ma, nowy = Wzory.maSkill(self.st, k), self.swieze["s_" .. k.id] == true
			if ma then g.mam += 1 end
			if nowy then g.nowe += 1 end
			local tajny = not ma and k.rzadkosc == "secret"
			table.insert(w, {
				id = (if g.n then g.n.id else "extra") .. "_" .. k.id, k = k, g = g, ma = ma, nowy = nowy, tajny = tajny, rz = k.rzadkosc, ikona = Skille.A[k.id].ikona, odcien = if ma then nil else ZAMEK,
				stat = if g.n then tostring(g.n.szanse[k.id]) .. "%" elseif k.gole then Kafle.postep(k, gole) elseif ma then "YOURS" else "SHOP",
			})
			if not liczone[k.id] and not k.premium then
				liczone[k.id] = true
				mam, ile = mam + (if ma then 1 else 0), ile + 1
			end
		end
		g.ile = #(g.strzaly or g.pety)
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
		if not (g.kula or g.klub or g.strzaly) then mam, ile = mam + g.mam, ile + #g.pety end
		while #w % Kafle.W_RZEDZIE > 0 do table.insert(w, { pusty = true }) end
		local ileR = #w // Kafle.W_RZEDZIE - g.rzad
		for r = 0, ileR - 1 do rzedy[g.rzad + r] = y + NAD + r * Kafle.Y end
		g.wys = NAD + ileR * Kafle.Y + ODSTEP
		if g == self.grupy[#self.grupy] then g.wys = max(DOL - GORA, g.wys) end -- ostatnia karta sięga dołu okna i może stanąć u samej góry
		y += g.wys
	end
	self.rzeczy, self.mam, self.ile, self.rzedy = w, mam, ile, rzedy
end

---------------------------------------------------------------- nowości: odkryte w tej sesji, a jeszcze nieobejrzane w spisie
function X.nowy(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = false, nowe = {}, swieze = {}, ileNowych = 0, gdzie = 1, tryb = "pety", gdzies = { pety = 1, strzaly = 1 } }, X)
	s.k = B.kontekst("Index", 2100)
	return s
end
function X:stan(st, klucze)
	local pierwszy = self.st == nil
	self.st = st
	if not (pierwszy or klucze.odkryte or klucze.skille or klucze.przepustki or (st.losoweZakaz == true) ~= self.zakaz) then return end
	self.zakaz = st.losoweZakaz == true
	self.listy = { pety = grupy(self.zakaz), strzaly = grupyStrzalow() }
	self.grupy = self.listy[self.tryb]
	local jest, ile, byla = {}, 0, self.premia or 0
	self.premia = Wzory.premia(st)
	for _, g in self.listy.pety do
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
	for _, k in Katalog.SKILLE do
		if k.zawsze or not Wzory.maSkill(st, k) then continue end
		jest["s_" .. k.id] = true
		if not pierwszy and not self.byly["s_" .. k.id] then self.nowe["s_" .. k.id] = true end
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
	s.okno = B.okno(dom, { Tytul = TYTUL.pety, Szer = SZER / B.U, Wys = WYS / B.U })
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
	s.pasek = B.ramka(rama, { Name = "Krainy", Position = UO(32, 46), Size = UO(SZER - 64, 64), ZIndex = 4 })
	-- zakładki jak w plecaku zamiast pola na każdą krainę: 16 kwadracików to było za dużo (Paweł 30.12.2026)
	s.zakladki = {}
	for tryb, l in ZAKL do
		for i, z in l do
			local x = { tryb = tryb, b = B.guzik(s.pasek, "zakl2", { Name = "Zakl_" .. z[1], Position = UO(74 + (i - 1) * 148, 30), Visible = false }) }
			B.napis(x.b, { Text = z[2], Px = if #z[2] > 6 then 3 else 4, Position = US(0.5, 0.52) })
			x.n = B.napis(x.b, { Name = "Nowe", Text = "NEW", Px = 3, Position = UO(126, 4), TextColor3 = B.ZLOTO, ZIndex = 6, Visible = false })
			B.palec(x.b, 0, 68)
			B.klik(x.b, function() s:_zakladka(z[1]) end)
			s.zakladki[z[1]] = x
		end
	end
	-- drugi spis: SKILLS przy zwierzakach, PETS przy strzałach
	s.zmien = {}
	for tryb, t in { pety = "SKILLS", strzaly = "PETS" } do
		local b = B.przycisk(s.pasek, { Name = "Do_" .. t:lower(), Barwa = "G", Szer = 38, Tekst = t, Px = 4, Position = UO(820, 30), Visible = false })
		B.palec(b, 0, 68)
		B.klik(b, function() s:_tryb(if tryb == "pety" then "strzaly" else "pety") end)
		s.zmien[tryb] = { b = b, n = B.napis(b, { Name = "Nowe", Text = "NEW", Px = 3, Position = UO(130, 4), TextColor3 = B.ZLOTO, ZIndex = 6, Visible = false }), y = B.klawisz(b, "Y", { Name = "PadY", Position = UO(8, 6), ZIndex = 6 }) }
	end
	B.akcja(s.k, "Zmien", { K.ButtonY }):Connect(function() s:_tryb(if s.tryb == "pety" then "strzaly" else "pety") end)
	s.lista = B.przewijana(rama, { Name = "Lista", Position = UO(32, GORA), Size = UO(KARTA, DOL - GORA), ZIndex = 3 })
	s.siatka = Kafle.siatka(s.lista, function(w) s:_wybierz(w) end, function(w, b) -- na padzie opis idzie za zaznaczeniem, tylko zaraz po skoku do krainy zostaje opis krainy
		if s.cichy ~= b then s:_wybierz(w) end
		s.cichy = nil
	end)
	s.lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function() s:_przewin() end)
	s.siatka.x0 = X0
	s.siatka.zazn.ZIndex = 1 -- nad tłem karty, a pod kafelkami, bo te powstają później
	s.naglowki = {}
	local plyta = B.ramka(rama, { Name = "Plyta", Position = UO(592, GORA), Size = UO(Kafle.PANEL, DOL - GORA), ClipsDescendants = true, ZIndex = 3 }) -- obrazek płyty jest wyższy
	B.obraz(plyta, "plyta_80x73", { AnchorPoint = V2(0, 0) })
	s.info = B.ramka(rama, { Name = "Info", Position = UO(592, GORA), Size = UO(Kafle.PANEL, DOL - GORA), ZIndex = 4 })
	s:_miary()
end

---------------------------------------------------------------- rysowanie
function X:_odswiez()
	self:_licz()
	self.razem.ustaw(self.mam / max(1, self.ile))
	self.razemT.Text = self.mam .. "/" .. self.ile
	self.okno.tytul.Text = TYTUL[self.tryb]
	self.sumaL.Napis.Text = "+" .. self.premia .. "%"
	self.gdzie = min(self.gdzie, #self.grupy)
	self.siatka.rzedy = self.rzedy
	for _, x in self.zakladki do x.n.Visible, x.b.Visible = false, x.tryb == self.tryb end
	for tryb, x in self.zmien do x.b.Visible, x.n.Visible = tryb == self.tryb, false end
	for id in self.swieze do if (id:sub(1, 2) == "s_") ~= (self.tryb == "strzaly") then self.zmien[self.tryb].n.Visible = true end end -- nowe czeka w drugim spisie
	for i = 1, max(#self.grupy, #self.naglowki) do
		local g = self.grupy[i]
		self.naglowki[i] = self.naglowki[i] or {
			B.rowny(self.lista, { Name = "Naglowek" .. i - 1, Text = "", Px = 4, Szer = 420, Do = "Left", ZIndex = 2 }),
			B.rowny(self.lista, { Name = "NaglowekIle" .. i - 1, Text = "", Px = 4, Szer = 240, Do = "Right", ZIndex = 2 }),
			B.rowny(self.lista, { Name = "NaglowekPremia" .. i - 1, Text = "+" .. Katalog.KOMPLET .. "%", Px = 4, Do = "Right", ZIndex = 2, TextColor3 = B.ZIELEN }),
			B.ramka(self.lista, { Name = "Karta" .. i - 1, BackgroundTransparency = 0, ZIndex = 0 }), -- tło pod całą krainą; te trzy leżą na sobie w kolejności tworzenia
			B.ramka(self.lista, { Name = "Podpis" .. i - 1, BackgroundTransparency = 0, ZIndex = 0 }),
			B.nowy("ImageLabel", { Name = "Baner" .. i - 1, BackgroundTransparency = 1, BorderSizePixel = 0, Image = Grafiki.index_banery, ImageRectSize = V2(280, 36), ResampleMode = Enum.ResamplerMode.Pixelated, Size = UO(KARTA, BAN), ZIndex = 0 }, self.lista),
		}
		local n = self.naglowki[i]
		n[3].Visible = false
		for _, k in { 1, 2, 4, 5, 6 } do n[k].Visible = g ~= nil end
		if not g then continue end
		local caly = not g.spis and g.mam == g.ile
		n[4].Position, n[4].Size, n[4].BackgroundColor3 = UO(0, g.y), UO(KARTA, g.wys), (g.karta or g.barwa):Lerp(CZERN, 0.58)
		n[5].Position, n[5].Size, n[5].BackgroundColor3 = UO(0, g.y + BAN), UO(KARTA, PODPIS), (g.karta or g.barwa):Lerp(CZERN, 0.34)
		n[6].Position, n[6].ImageRectOffset = UO(0, g.y), BANER[g.baner] or V2()
		local barwa, y = if caly then B.ZLOTO else B.BIEL, g.y + BAN + PODPIS / 2 + 1
		n[1].Text, n[2].Text = (if g.nr then g.nr .. ". " else "") .. g.nazwa, if g.spis then "UP TO " .. razy(Katalog[g.spis][#Katalog[g.spis]].mnoznik) else g.mam .. "/" .. g.ile
		n[1].Position, n[2].Position, n[1].TextColor3, n[2].TextColor3 = UO(X0 + 4, y), UO(KARTA - 22, y), barwa, if g.spis then B.ZLOTO else barwa
		n[3].Visible, n[3].Position = caly and g.nr ~= nil and not g.n, UO(KARTA - 34 - B.szer(n[2].Text, 4), y)
		if g.nowe > 0 then self.zakladki[g.zakl].n.Visible = true end
	end
	local ost = self.grupy[#self.grupy]
	self.lista.CanvasSize = UO(0, ost.y + ost.wys)
	self.siatka:daj(self.rzeczy)
	self:_pokazPole()
	self:_padem()
	self:_opis()
end
function X:_padem()
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	for _, k in self.pady do k.Visible = pad end
	for _, x in self.zmien do x.y.Visible = pad end
	self.sumaL.Visible = not pad and self.premia > 0 and self.tryb == "pety" -- na padzie stoją tam LB i RB, a sumę mówi opis krainy
end
function X:_pokazPole() -- zakładka karty, która stoi u góry listy
	for id, x in self.zakladki do B.dajObraz(x.b, if id == self.grupy[self.gdzie].zakl then "zakl" else "zakl2") end
end
function X:_przewin()
	if not self.otwarte then return end
	self.siatka:przewin()
	local y, gdzie = self.siatka:kadr() + 60, 1
	for i, g in self.grupy do if g.y <= y then gdzie = i end end
	if gdzie == self.gdzie then return end
	self.gdzie = gdzie
	self:_pokazPole()
	if not self.wyb then self:_opis() end
end
function X:_skocz(i, pad) -- przewija do krainy i pokazuje jej opis
	self.gdzie, self.wyb = i, nil
	self.siatka:naKadr(self.grupy[i].y)
	self:_przewin()
	self.gdzie = i -- silnik mógł przyciąć przewinięcie
	self:_pokazPole()
	self:_opis()
	if pad then
		local cel = self.siatka:kafel(self.rzeczy[self.grupy[i].rzad * Kafle.W_RZEDZIE + 1]) or self.zakladki[self.grupy[i].zakl].b
		if GuiService.SelectedObject ~= cel then self.cichy, GuiService.SelectedObject = cel, cel end
	end
end
function X:_zakladka(id) -- pierwsza karta z tej zakładki (ta z czymś nowym ma pierwszeństwo), a gdy zakładka już świeci, następna
	local w, teraz, nowa = {}, nil, nil
	for i, g in self.grupy do
		if g.zakl ~= id then continue end
		table.insert(w, i)
		if i == self.gdzie then teraz = #w end
		if g.nowe > 0 then nowa = nowa or i end
	end
	if #w > 0 then self:_skocz(if teraz then w[teraz % #w + 1] else nowa or w[1]) end
end
function X:_tryb(t) -- zwierzaki albo strzały; każdy spis pamięta swoje miejsce
	if not self.otwarte or t == self.tryb then return end
	self.gdzies[self.tryb] = self.gdzie
	self.tryb, self.grupy, self.gdzie, self.wyb = t, self.listy[t], self.gdzies[t], nil
	self:_odswiez()
	local cel = self.gdzie
	for i, g in self.grupy do if g.nowe > 0 then cel = i break end end
	self:_skocz(cel)
	self:zaznacz()
	B.podskok(self.okno.tytul, 0.7)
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
		if g.strzaly then return self:_opisStrzalu(info, wyb, wiersz) end
		if g.spis then -- ile razy więcej, jak często wypada i co to daje prawdziwemu zwierzakowi
			local zwykly, ten = Wzory.dochod(WZOR), Wzory.dochod(WZOR, wyb.p.wariant, wyb.p.rozmiar)
			Kafle.glowa(info, x.nazwa, nil, nil)
			Kafle.kafel(info, wyb, 62, 112)
			Kafle.wiersze(info, 214, 94, 36, 194, { { nil, razy(x.mnoznik) .. " PAWS", B.ZIELEN }, { nil, if x.szansa > 1 then Wzory.napisSzansy(x.szansa):upper() else "COMMON", B.ZLOTO } })
			wiersz("Skad", Katalog.wg.PETY[WZOR].nazwa:upper() .. " EARNS", 3, 178, B.LILA)
			local t = skrot(zwykly) .. "/s > " .. skrot(ten) .. "/s"
			wiersz("Gdzie", t, Kafle.pxDo(t, Kafle.PANEL - 20), 203, B.BIEL)
			wiersz("Stan", if x.mnoznik < 1 then "HALF OF NORMAL" else skrot(x.mnoznik) .. " TIMES MORE!", 3, 243, if x.mnoznik < 1 then B.LILA else B.ZIELEN)
			return
		end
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
	if g.spis then
		local l = Katalog[g.spis]
		local a, b = Katalog.wg.ROZMIARY.huge, Katalog.wg.WARIANTY.gold
		wiersz("Nazwa", g.nazwa, 4, 32, B.BIEL)
		wiersz("Ile", "UP TO " .. razy(l[#l].mnoznik), 4, 74, B.ZLOTO)
		wiersz("Rada1", "SIZE AND MATERIAL", 3, 118, B.BIEL)
		wiersz("Rada2", "MULTIPLY EACH OTHER!", 3, 142, B.BIEL)
		wiersz("Wzor", a.nazwa .. " " .. razy(a.mnoznik) .. " + " .. b.nazwa .. " " .. razy(b.mnoznik), 3, 182, B.LILA)
		wiersz("Razem", "= " .. razy(a.mnoznik * b.mnoznik) .. " PAWS", 4, 210, B.ZIELEN)
		wiersz("Wskaz", "PICK " .. g.jeden, 3, 252, B.LILA)
		return
	end
	local caly = g.mam == g.ile
	local bohater, brakuje = nil, nil
	if g.druzyna then bohater, brakuje = Wzory.nastepnyBohater(self.st) end
	wiersz("Nazwa", g.nazwa, Kafle.pxDo(g.nazwa, Kafle.PANEL - 20), 32, B.BIEL)
	wiersz("Ile", g.mam .. "/" .. g.ile, 6, 80, if caly then B.ZLOTO else B.BIEL)
	B.pasek(info, { Name = "Postep", Szer = 264, Barwa = if caly then "Z" else "G", Position = UO(SR, 128), ZIndex = 2 }).ustaw(g.mam / g.ile)
	if g.strzaly then
		wiersz("Rada1", if caly then "YOU FOUND THEM ALL!" elseif g.n then "OPEN IT TO FIND THEM" else "NOT FROM NOTEBOOKS", 3, 164, if caly then B.ZIELEN else B.BIEL)
		if g.n then -- to samo szczęście i ta sama cena co w sklepie
			wiersz("Szczescie", "SKILL LUCK x" .. skrot(g.n.szczescie), 3, 192, B.LILA)
			wiersz("Cena", skrot(g.n.cena) .. " PAWS", 4, 218, B.ZLOTO)
		end
		wiersz("Wskaz", "PICK A SKILL", 3, 252, B.LILA)
		return
	end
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

-- strzał: ile daje, skąd i z jaką szansą. Nazwy się nie ukrywa, także sekretnej: pokazuje ją już sklep przy szansach notatnika
function X:_opisStrzalu(info, wyb, wiersz)
	local k, g = wyb.k, wyb.g
	local szczescie, moc = Wzory.strzal(self.st, k)
	Kafle.glowa(info, k.nazwa:upper(), nil, Katalog.RZADKOSCI[k.rzadkosc])
	Kafle.kafel(info, wyb, 62, 112)
	Kafle.wiersze(info, 214, 94, 36, 194, { { nil, "x" .. tostring(szczescie) .. " LUCK", B.ZIELEN }, { nil, "+" .. skrot(moc) .. " POWER", B.ZLOTO } })
	if g.n then
		wiersz("Skad", tostring(g.n.szanse[k.id]) .. "% CHANCE FROM", 3, 178, B.LILA)
		wiersz("Gdzie", g.nazwa, Kafle.pxDo(g.nazwa, Kafle.PANEL - 20), 203, B.BIEL)
	else
		wiersz("Skad", if k.gole then "SCORE " .. goli(k.gole) else "IN THE ROBUX SHOP", 3, 178, B.LILA)
		wiersz("Gdzie", if k.gole then min(self.st.gole or 0, k.gole) .. "/" .. k.gole else "ALWAYS YOUR BEST", if k.gole then 4 else 3, 203, B.BIEL)
	end
	local plus = Wzory.plus(self.st, k.id)
	wiersz("Stan", if not wyb.ma then "NOT FOUND YET" elseif plus > 0 then "FOUND! +" .. plus else "FOUND!", 4, 243, if wyb.ma then B.ZIELEN else B.LILA)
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
	local pet, strzal = false, false
	for id in self.swieze do if id:sub(1, 2) == "s_" then strzal = true else pet = true end end
	if pet ~= strzal then -- nowe tylko w jednym spisie: ten się otwiera
		self.gdzies[self.tryb] = self.gdzie
		self.tryb = if pet then "pety" else "strzaly"
		self.grupy, self.gdzie = self.listy[self.tryb], self.gdzies[self.tryb]
	end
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
