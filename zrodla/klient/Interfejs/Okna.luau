-- Okna: trzy sklepy (lista kart, co trzy przedmioty inny kolor) i plecak (po lewej kafelki, po prawej opis klikniętego i przyciski; w zwierzakach pod kafelkami zagroda).
-- Ostatnia zakładka plecaka, INDEX, to spis wszystkich zwierzaków do zdobycia: kraina po krainie, nieodkryte jako ciemne sylwetki.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor, ceil = math.min, math.max, math.floor, math.ceil
local skrot = Liczby.skrot
local K = Enum.KeyCode
local O = {}
O.__index = O
local SZER, SZER_P, WYS = 880, 960, 432 -- okno sklepu 220 × 108 pikseli rysunku, plecak 240 × 108
local KARTA, ODST = 80, 4 -- karta sklepu 190 × 20 pikseli rysunku; w oknie widać dokładnie cztery
local KARTA_N = 108 -- karta notatnika jest wyższa: szanse stoją pod przyciskiem
local LISTA = 536 -- szerokość kafelków w plecaku
local W_RZEDZIE, KAF_X, KAF_Y, RZEDOW = 5, 104, 96, 5 -- kafelki: ile obok siebie, odstępy, ile rzędów naraz istnieje
local KROK_I, NAD_I = 126, 30 -- INDEX: odstęp rzędów i miejsce na nazwę krainy nad kafelkami
local PANEL = 320 -- szerokość opisu po prawej; jego treść liczy się od lewego górnego rogu opisu
local ZAGR = -544 -- lewy brzeg pola zagrody w tych samych miarach (pod kafelkami)
local SERIA = { Green = RGB(132, 220, 92), Blue = RGB(100, 186, 255), Pink = RGB(255, 128, 200), Gold = RGB(255, 200, 70) }
local KLASY = {} -- [klasa 1–8] = barwa
for _, r in Katalog.RZADKOSCI do KLASY[r.nr] = r.kolor end
local KAFLE = { [6] = "kafelM", [7] = "kafelD", [8] = "kafelS" } -- MYTHIC w paski, DIVINE w promienie, SECRET czarny ze złotą ramką
local function tloKafla(barwa) -- → obraz, odcień; od MYTHIC w górę własne kafelki, reszta to biały kafelek w barwie rzadkości
	for nr, n in KAFLE do
		if barwa == KLASY[nr] then return n, B.BIEL end
	end
	return "kafel", barwa
end
local BLYSK = { { 14, 10, 0 }, { 90, 34, 0.7 }, { 10, 48, 1.4 }, { 74, 8, 2.1 } } -- iskry na kafelku SECRET: środek i chwila, w której zapala się pierwszy raz; nad liczbą, bo obok niej wyglądały jak plus
local function skarb(k) -- SECRET ma być najcenniejszy w plecaku: jasna smuga przejeżdża za obrazkiem, a na brzegach kolejno zapalają się iskry → pole, które można schować
	local s = B.ramka(k, { Name = "Skarb", Position = UO(8, 8), Size = UO(84, 72), ClipsDescendants = true, ZIndex = 2 })
	local smuga = B.ramka(s, { Name = "Smuga", BackgroundTransparency = 0.55, BackgroundColor3 = B.ZLOTO, Position = UO(-28, 0), Size = U2(0, 16, 1, 0) })
	B.ramka(smuga, { BackgroundTransparency = 0.35, BackgroundColor3 = B.BIEL, Position = UO(4, 0), Size = U2(0, 4, 1, 0) })
	TweenService:Create(smuga, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 1.7), { Position = UO(96, 0) }):Play()
	local iskry = B.ramka(k, { Name = "Iskry", Size = US(1, 1), ZIndex = 4 })
	for _, i in BLYSK do
		local g = B.ramka(iskry, { Name = "Iskra", AnchorPoint = V2(0.5, 0.5), Position = UO(i[1], i[2]), Size = UO(0, 0), Visible = false })
		for _, r in { { 0.2, 1, B.ZLOTO }, { 1, 0.2, B.ZLOTO }, { 0.2, 0.6, B.BIEL }, { 0.6, 0.2, B.BIEL } } do
			B.ramka(g, { BackgroundTransparency = 0, BackgroundColor3 = r[3], AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = US(r[1], r[2]) })
		end
		task.delay(i[3], function()
			g.Visible = true
			TweenService:Create(g, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true, 2.1), { Size = UO(20, 20) }):Play()
		end)
	end
	return s, iskry
end
local WAR = { zwykly = RGB(255, 255, 255), gold = RGB(255, 214, 80), rainbow = RGB(255, 150, 230), diamond = RGB(130, 235, 255), emerald = RGB(56, 230, 140), ruby = RGB(255, 62, 108) }
local SKORA = { gold = RGB(255, 204, 64), diamond = RGB(150, 226, 255), emerald = RGB(74, 240, 150), ruby = RGB(255, 74, 112) } -- barwi szary obrazek zwierzaka (<id>_g), więc zielony jeż w ruby jest czerwony, a nie brązowy
local ZAKL = { { "skille", "SKILLS" }, { "notesy", "NOTES" }, { "buty", "BOOTS" }, { "bramki", "GOALS" }, { "pety", "PETS" }, { "index", "INDEX" } }

-- f: { akcja(nazwa, ...) → ok, wynik, otwarto(), zamknieto(), trzymaj(id) }
function O.nowe(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = nil, zakl = "skille", wyb = {}, rzeczy = {}, kafle = {}, krok = KAF_Y, nad = 0 }, O)
	local dom = B.ramka(gui, { Name = "okno", Size = US(1, 1), Visible = false })
	s.dom = dom
	s.k = B.kontekst("Okno", 2100)
	local tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(24, 10, 50), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, dom)
	tlo.Activated:Connect(function() s:zamknij() end)
	local ok = B.okno(dom, { Szer = SZER / B.U, Wys = WYS / B.U, Monety = true })
	local rama = ok.rama
	s.okno, s.rama, s.tytul, s.zam, s.monetyT = ok, rama, ok.tytul, ok.zamknij, ok.monety
	s.lista = B.przewijana(rama, { Name = "Lista", ZIndex = 3 })
	s.lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function() s:_przewin() end)
	s.zazn = B.obraz(s.lista, "kafelO", { Name = "Zaznaczenie", ZIndex = 0, Visible = false }) -- jasna ramka wystająca spod kafelka
	s.info = B.ramka(rama, { Name = "Info", Position = UO(592, 96), Size = UO(PANEL, 292), ZIndex = 4, Visible = false })
	s.uwagaT = B.obraz(rama, "tablK_160x15", { Name = "UwagaTlo", Position = U2(0.5, 0, 1, -30), ZIndex = 7, Visible = false }) -- na chwilę przykrywa dół okna
	s.uwaga = B.napis(rama, { Name = "Uwaga", Text = "", Px = 4, Szer = 610, Position = U2(0.5, 0, 1, -28), ZIndex = 8 })
	s.zakladki = {}
	for i, z in ZAKL do
		local b = B.guzik(rama, "zakl2", { Name = "Zakl_" .. z[1], Position = UO(SZER_P / 2 + (i - (#ZAKL + 1) / 2) * 148, 70), ZIndex = 3 })
		B.napis(b, { Text = z[2], Px = 4, Position = US(0.5, 0.52) })
		b.Activated:Connect(function() s:pokazZakladke(z[1]) end)
		local palec = B.nowy("TextButton", { Name = "Palec", Text = "", BackgroundTransparency = 1, Selectable = false, AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, 4), Size = U2(1, 2, 0, 72) }, b) -- na telefonie zakładka jest niska, więc dotyk łapie też miejsce nad nią
		palec.Activated:Connect(function() s:pokazZakladke(z[1]) end)
		s.zakladki[z[1]] = b
	end
	B.akcja(s.k, "Zamknij", { K.Tab, K.E, K.Q, K.ButtonB }, s.zam):Connect(function() s:zamknij() end)
	for nazwa, w in { ZaklLewo = { K.ButtonL1, -1 }, ZaklPrawo = { K.ButtonR1, 1 } } do -- zakładki z pada
		B.akcja(s.k, nazwa, { w[1] }):Connect(function()
			if s.otwarte ~= "plecak" then return end
			for i, z in ZAKL do if z[1] == s.zakl then return s:pokazZakladke(ZAKL[(i - 1 + w[2]) % #ZAKL + 1][1]) end end
		end)
	end
	return s
end
function O:dopasuj(wysokosc, szerokosc) -- na niskim ekranie całe okno maleje, żeby nic się nie ucięło
	self.okno.sk.Scale = min(1, wysokosc / self.okno.pelna, szerokosc / (SZER_P + 24))
end

---------------------------------------------------------------- karty
-- k: { id, kolor, wys, ikona, nazwa, opis = { { ikona, tekst, barwa } }, guzik = { Tekst, Barwa, Ikona }, drogo (cena na czerwono), klik }
function O:karta(nr, k)
	local x, g = B.karta(self.lista, { Name = k.id, Kolor = k.kolor, Ikona = k.ikona, Nazwa = k.nazwa, Opis = k.opis, Guzik = k.guzik, Wys = (k.wys or KARTA) / B.U, Position = UO(8, (nr - 1) * ((k.wys or KARTA) + ODST)) })
	x:SetAttribute("Karta", true)
	if k.drogo then g.Napis.Text, g.Napis.TextColor3 = k.guzik.Tekst, B.CZERWIEN end
	if k.klik then B.klik(g, function() if self:_zrob(k.klik) == false then B.drgnij(x) end end) end
	return x
end
function O:_zrob(f) -- akcja z przycisku: jedna naraz, odmowa serwera jako czerwony napis
	if self.zajete then return nil end
	self.zajete = true
	local bezBledu, ok, w = pcall(f)
	if not bezBledu then -- np. brak pamięci na siatkę notatnika przy HOLD: przyciski okien mają dalej działać
		warn("Przycisk: " .. tostring(ok))
		ok, w = false, nil
	end
	self.zajete = false
	if ok == false then self:powiedz(w or "TRY AGAIN", B.CZERWIEN) end
	return ok
end
function O:powiedz(tekst, kolor)
	self.uwaga.Text, self.uwaga.TextColor3, self.uwagaT.Visible = tostring(tekst):upper(), kolor or B.BIEL, true
	B.podskok(self.uwaga, 1.2)
	local nr = (self.uwNr or 0) + 1
	self.uwNr = nr
	task.delay(2.2, function() if self.uwNr == nr then self.uwaga.Text, self.uwagaT.Visible = "", false end end)
end

---------------------------------------------------------------- co jest na kartach
local function kolorNr(i) return Katalog.KOLORY[(ceil(i / 3) - 1) % #Katalog.KOLORY + 1] end
local function opisButa(b)
	local o = { { "szybkosc_m", "+" .. b.szybkosc .. "% SPEED" } }
	if b.sila > 1 then table.insert(o, { "kop_m", "x" .. tostring(b.sila) }) end
	return o
end
local function przyciskCeny(cena, monety, wys) return { Wys = wys, Tekst = skrot(cena), Barwa = if monety >= cena then "G" else "S", Ikona = "moneta_m", Szer = 50 } end
local function opisBramki(b) return { { "kop_m", "+" .. skrot(b.kop) .. " PER KICK" } } end
function O:brakuje(cena) return "You need " .. skrot(ceil(cena - self.st.monety)) .. " more paws" end
function O:_sklep(typ) -- buty albo bramki
	local st = self.st
	local zal = if typ == "buty" then st.but else st.bramka
	for nr, b in Katalog[typ:upper()] do
		local g, klik
		if zal == b.id then
			g = { Tekst = "EQUIPPED", Barwa = "S", Ikona = "ptaszek_m", Szer = 50, Px = 3 }
		elseif st[typ][b.id] or b.cena == 0 then
			g = { Tekst = "EQUIP", Barwa = "G", Szer = 50 }
			klik = function() return self.f.akcja("zaloz", typ, b.id) end
		else
			g = przyciskCeny(b.cena, st.monety)
			klik = function()
				if self.st.monety < b.cena then return false, self:brakuje(b.cena) end
				local ok, w = self.f.akcja("kup", typ, b.id)
				if ok then self:powiedz(b.nazwa .. " bought!", B.ZIELEN) end
				return ok, w
			end
		end
		self:karta(nr, { id = b.id, kolor = kolorNr(nr), ikona = b.id, nazwa = b.nazwa, opis = if typ == "buty" then opisButa(b) else opisBramki(b), guzik = g, drogo = g.Ikona == "moneta_m" and st.monety < b.cena, klik = klik })
	end
	return #Katalog[typ:upper()]
end
local function szanseZ(n, st) -- jawne szanse na skille z tego notatnika: { { ikona, "25%", tajny } }; sekretny strzał, którego gracz nie ma, to „???” i złoty „?”, ale szansa zawsze prawdziwa
	local w = {}
	for _, k in Katalog.SKILLE do
		local x = n.szanse[k.id]
		local tajny = k.rzadkosc == "secret" and (st.skille[k.id] or 0) == 0
		if x and x > 0 then table.insert(w, { if tajny then "SkillSekret" else Skille.A[k.id].ikona, tostring(floor(x * 100 + 0.5) / 100) .. "%", tajny }) end
	end
	return w
end
function O:_sklepNotesow()
	local st = self.st
	for i, n in Katalog.NOTATNIKI do
		local x = self:karta(i, {
			id = n.id, kolor = Katalog.KOLORY[(i - 1) % 4 + 1], ikona = n.id, nazwa = n.nazwa, wys = KARTA_N,
			guzik = przyciskCeny(n.cena, st.monety, 11), drogo = st.monety < n.cena,
			klik = function()
				if self.st.monety < n.cena then return false, self:brakuje(n.cena) end
				local ok, w = self.f.akcja("kup", "notatniki", n.id)
				local p = UserInputService.PreferredInput
				if ok then self:powiedz(if p == Enum.PreferredInput.Touch then "Added! Close this and tap it" elseif p == Enum.PreferredInput.Gamepad then "Added! Hold it from your bag" else "Added! Close this, press 2", B.ZIELEN) end
				return ok, w
			end,
		})
		local lewy = 114
		for _, w in szanseZ(n, st) do
			if w[3] then
				w[2] = "??? " .. w[2]
				B.ramka(x, { Name = "Tajny", AnchorPoint = V2(0, 0.5), Position = UO(lewy + 34, 82), Size = UO(B.szer(w[2], 3) + 14, 28), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = 2 }) -- złote litery giną na żółtej karcie, więc stoją na ciemnym pasku
			end
			B.obraz(x, w[1] .. "_m", { AnchorPoint = V2(0, 0.5), Position = UO(lewy, 82), ZIndex = 2 })
			B.rowny(x, { Text = w[2], Px = 3, Do = "Left", Position = UO(lewy + 41, 82), ZIndex = 2, TextColor3 = if w[3] then B.ZLOTO else B.BIEL })
			lewy += 55 + B.szer(w[2], 3)
		end
	end
	return #Katalog.NOTATNIKI
end
function O:pusto(a, b, ikona, y, szer, px) -- zachęta w dwóch wierszach zamiast kafelków albo pod nimi; y: środek ikony
	B.obraz(B.obraz(self.lista, "slot", { Name = "PustoIkona", Position = UO(szer / 2, y), Size = UO(88, 88) }), ikona, { Position = US(0.5, 0.49), ZIndex = 2 })
	for i, t in { a, b } do
		B.rowny(self.lista, { Name = if i == 1 then "Pusto" else "Pusto2", Text = t, Px = px, Szer = szer, Position = UO(szer / 2, y + 40 + (i - 0.4) * 9 * px), TextColor3 = if i == 1 then B.BIEL else B.LILA })
	end
end
local function dodatek(p) -- wielkość i wariant, np. „HUGE GOLD”
	local w, r = Katalog.wg.WARIANTY[p.wariant].nazwa, Katalog.wg.ROZMIARY[p.rozmiar].nazwa
	return r .. (if r ~= "" and w ~= "" then " " else "") .. w
end
O.dodatek = dodatek
O.WAR, O.KLASY = WAR, KLASY

---------------------------------------------------------------- plecak: co leży w zakładce
-- rzecz: { id, ikona, barwa, stat, zal, odcien (barwa obrazka), war (ramka wariantu), korona (znak wielkości) } i to, czego potrzebuje opis: k, n, b, p, ile, z
local function klasaPeta(p) -- zwierzak z kuli za Robux (pole `kula`) nie ma strefy ani „1 in N”: klasa to jego rzadkość z oferty
	local d = Katalog.wg.PETY[p.id]
	return if d.procent then Katalog.RZADKOSCI[d.rzadkosc].nr else Wzory.klasa(p.id, p.wariant, p.rozmiar)
end
local function krotko(n) -- na kafelku mieszczą się trzy duże cyfry, bez plusa: 5.625M → 5.6M, 10.95K → 10K
	local c, d, l = skrot(n):match("^(%d+)%.?(%d*)(%a*)$")
	return c .. (if #c == 1 and d ~= "" and d:sub(1, 1) ~= "0" then "." .. d:sub(1, 1) else "") .. l
end
local RZ = {}
function RZ.skille(st) -- tylko zdobyte, najmocniejsze pierwsze; zwykłe kopnięcie ma każdy
	local w = {}
	for nr = #Katalog.SKILLE, 1, -1 do
		local k = Katalog.SKILLE[nr]
		if not k.zawsze and (st.skille[k.id] or 0) == 0 then continue end
		table.insert(w, { id = k.id, k = k, ikona = Skille.A[k.id].ikona, barwa = Katalog.RZADKOSCI[k.rzadkosc].kolor, zal = (st.skill or "zwykly") == k.id, stat = "x" .. tostring(k.szczescie) })
	end
	return w
end
function RZ.notesy(st)
	local w = {}
	for _, n in Katalog.NOTATNIKI do
		local ile = 0
		for _, id in st.notesy do if id == n.id then ile += 1 end end
		if ile > 0 then table.insert(w, { id = n.id, n = n, ile = ile, ikona = n.id, barwa = SERIA[Katalog.KOLORY[(n.nr - 1) % 4 + 1]], stat = "x" .. ile }) end
	end
	return w
end
local function sprzet(typ, zal, st)
	local w = {}
	for nr, b in Katalog[typ:upper()] do
		if st[typ][b.id] or b.cena == 0 then
			table.insert(w, { id = b.id, b = b, ikona = b.id, barwa = SERIA[kolorNr(nr)], zal = zal == b.id, stat = if typ == "buty" then b.szybkosc .. "%" else krotko(b.kop) })
		end
	end
	return w
end
function RZ.buty(st) return sprzet("buty", st.but, st) end
function RZ.bramki(st) return sprzet("bramki", st.bramka, st) end
function RZ.pety(st) -- od najlepszego; ptaszek = w zagrodzie
	local w = {}
	local function dodaj(p, z)
		local r = Katalog.wg.ROZMIARY[p.rozmiar]
		table.insert(w, { id = p.uid, p = p, z = z, ikona = if SKORA[p.wariant] then p.id .. "_g" else p.id, barwa = KLASY[klasaPeta(p)], zal = z, stat = krotko(p.dochod), statB = B.ZIELEN, odcien = SKORA[p.wariant] or WAR[p.wariant]:Lerp(B.BIEL, 0.35), -- tęczowy tylko lekko zabarwiony
			war = if p.wariant ~= "zwykly" then "war_" .. p.wariant else nil,
			korona = if r.nr > Katalog.wg.ROZMIARY.normal.nr then r.id .. "_m" else nil }) -- brązowa, srebrna, złota, lodowa, fioletowa i tęczowa; słowo jest w opisie
	end
	for _, p in st.zagroda do dodaj(p, true) end
	for _, p in st.plecak do dodaj(p, false) end
	table.sort(w, function(a, b)
		if a.p.dochod ~= b.p.dochod then return a.p.dochod > b.p.dochod end
		return tostring(a.id) < tostring(b.id)
	end)
	return w
end
-- INDEX: każda grupa zaczyna nowy rząd, a brakujące miejsca to { pusty = true }. Kula za Robux jest osobno i nie liczy się do kompletu
local CIEN = RGB(34, 24, 66) -- sylwetka nieodkrytego
local function grupyIndexu(st)
	local g = {}
	for i, k in Katalog.STREFY do g[i] = { nazwa = k.nazwa, pety = {} } end
	for _, p in Katalog.PETY do table.insert(g[Katalog.wg.STREFY[p.strefa].nr].pety, p) end
	table.insert(g, { nazwa = "ANY CAPSULE", pety = Katalog.SEKRETNE })
	if not st.losoweZakaz then table.insert(g, { nazwa = "ROYAL ORB", pety = Oferta.PETY, kula = true }) end -- gdzie losowania za Robux są zakazane, kuli nie ma też w spisie
	return g
end
function RZ.index(st) -- → rzeczy, nagłówki { rzad, nazwa, mam, ile }, odkryte, wszystkie
	local w, nag, mam, ile = {}, {}, 0, 0
	local odkryte = st.odkryte or {}
	for _, g in grupyIndexu(st) do
		local jest = 0
		table.insert(nag, { rzad = #w // W_RZEDZIE, nazwa = g.nazwa, ile = #g.pety })
		for _, x in g.pety do
			local ma = odkryte[x.id] == true
			if ma then jest += 1 end
			local szansa = if x.procent then tostring(x.procent) .. "%" else Wzory.napisPeta(x.id, "zwykly", "normal")
			local szary = not ma and not x.procent -- barwić najłatwiej szary obrazek, ale sekretne i te z kuli go nie mają
			table.insert(w, { id = x.id, x = x, ma = ma, gdzie = g.nazwa, szansa = szansa, ikona = if szary then x.id .. "_g" else x.id, barwa = KLASY[Katalog.RZADKOSCI[x.rzadkosc].nr], stat = if szansa:find("%d%d%d%d%a") then "1/" .. krotko(Wzory.szansa(x.id)) else (szansa:gsub("1 in ", "1/")), odcien = if ma then nil else CIEN, tajny = not ma and x.rzadkosc == "secret" })
		end
		nag[#nag].mam = jest
		if not g.kula then mam, ile = mam + jest, ile + #g.pety end
		while #w % W_RZEDZIE > 0 do table.insert(w, { pusty = true }) end
	end
	return w, nag, mam, ile
end
local PUSTO = { notesy = { "NO NOTEBOOKS.", "BUY ONE IN THE SHOP!", "notes1" }, buty = { "NO BOOTS YET.", "VISIT THE SHOP!", "but01" }, bramki = { "NO GOALS YET.", "VISIT THE SHOP!", "bramka02" }, pety = { "SCORE A GOAL TO", "WIN YOUR FIRST PET!", "kapsula" } }

---------------------------------------------------------------- kafelki: istnieje tylko kilka rzędów, przy przewijaniu dostają inne rzeczy
function O:_nowyKafel(nr)
	local x = { b = B.guzik(self.lista, "kafel", { Name = "Kafel" .. nr, Visible = false }) }
	x.war = B.obraz(x.b, "war_gold", { Position = UO(50, 46), ZIndex = 2 })
	x.ik = B.obraz(x.b, "moneta", { ZIndex = 3 })
	x.pas = B.ramka(x.b, { AnchorPoint = V2(0.5, 1), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = 4 }) -- liczba stoi na ciemnym pasku pod pyszczkiem
	x.st = B.rowny(x.pas, { Text = "", Px = 3, Szer = 100, Position = US(0.5, 0.54), Obrys = 0, ZIndex = 2 })
	x.znak = B.rowny(x.b, { Name = "Znak", Text = "?", Px = 8, Grube = true, Position = UO(52, 40), TextColor3 = B.ZLOTO, ZIndex = 3, Visible = false }) -- nieodkryty SECRET: na czarnym kafelku sylwetki by nie było widać
	x.kor = B.obraz(x.b, "big_m", { Position = UO(17, 13), ZIndex = 5 })
	x.pt = B.obraz(x.b, "ptaszek_m", { Position = UO(85, 14), ZIndex = 5 })
	x.b.Activated:Connect(function() if x.w then self:wybierz(x.w.id) end end)
	return x
end
function O:_przewin() -- i-ta rzecz ma zawsze ten sam kafelek, więc zaznaczenie z pada nie ucieka
	if self.otwarte ~= "plecak" then return end
	local n = #self.rzeczy
	local sk = self.lista.AbsoluteSize.X / max(1, self.lista.Size.X.Offset)
	local r0 = max(0, floor(self.lista.CanvasPosition.Y / max(0.01, sk) / self.krok) - 1)
	for r = r0, r0 + RZEDOW - 1 do
		for q = 1, W_RZEDZIE do
			local i = r * W_RZEDZIE + q
			local nr = (r % RZEDOW) * W_RZEDZIE + q
			local x, w = self.kafle[nr], self.rzeczy[i]
			if not w or w.pusty then
				if x then x.w, x.b.Visible = nil, false end
				continue
			end
			if not x then
				x = self:_nowyKafel(nr)
				self.kafle[nr] = x
			end
			if x.w == w then continue end
			x.w = w
			x.b.Position, x.b.Visible = UO(KAF_X * (q - 0.5) + 2, self.krok * r + self.nad + KAF_Y / 2 + 2), true
			local tlo, odcien = tloKafla(w.barwa)
			B.dajObraz(x.b, tlo)
			x.b.ImageColor3 = odcien
			B.dajObraz(x.ik, w.ikona, true)
			x.ik.ImageColor3 = w.odcien or B.BIEL
			x.ik.Position = UO(50, if w.p then 35 else 38)
			x.st.TextColor3 = w.statB or B.BIEL
			B.pisz(x.st, w.stat)
			x.pas.Position, x.pas.Size = UO(50, if w.war then 77 else 82), UO(max(if w.war then 68 else 84, min(92, B.szer(w.stat, 3) + 6)), 21) -- „1.6Qa” jest szersze niż ramka wariantu
			x.znak.Visible, x.ik.Visible = w.tajny == true, not w.tajny
			local cenny = tlo == "kafelS" and not w.tajny
			if cenny and not x.skarb then x.skarb, x.iskry = skarb(x.b) end
			if tlo == "kafelS" and not w.statB then x.st.TextColor3 = B.ZLOTO end
			if x.skarb then x.skarb.Visible, x.iskry.Visible = cenny, cenny end
			x.war.Visible, x.kor.Visible, x.pt.Visible = w.war ~= nil, w.korona ~= nil, w.zal == true
			if w.war then B.dajObraz(x.war, w.war) end
			if w.korona then B.dajObraz(x.kor, w.korona) end
		end
	end
end
function O:_zaznaczony() -- → wybrana rzecz, jej numer; bez wyboru: założona albo pierwsza (zwierzaka trzeba wskazać)
	local id = self.wyb[self.zakl]
	for i, w in self.rzeczy do if id and w.id == id then return w, i end end
	if self.zakl == "pety" or self.zakl == "index" then return nil end
	for i, w in self.rzeczy do if w.zal then return w, i end end
	return self.rzeczy[1], 1
end
function O:wybierz(id)
	self.wyb[self.zakl] = id
	self:_opis()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		local g = self.info:FindFirstChild("Guzik")
		if g then GuiService.SelectedObject = g end -- z pada od razu na przycisk; w górę wraca się do kafelków
	end
end

---------------------------------------------------------------- plecak: opis po prawej i przyciski
local SR = PANEL / 2
local function pxDo(t, miejsce, grube) return if B.szer(t, 4, grube) <= miejsce then 4 else 3 end
function O:_glowa(nazwa, barwa, dodatek, dodatekB) -- mały kolorowy wiersz nad nazwą; bez niego nazwa jest duża, a długa ma dwa wiersze
	local function wiersz(id, t, px, y, b) B.rowny(self.info, { Name = id, Text = t, Px = px, Szer = PANEL - 8, Grube = b, Position = UO(SR, y), ZIndex = 2, TextColor3 = if id == "Dodatek" then dodatekB else barwa or B.BIEL }) end
	local a, b = nazwa:match("^(.+) (%S+)$")
	if dodatek then
		wiersz("Dodatek", dodatek, 3, 22, false)
		wiersz("Nazwa", nazwa, 3, 47, true)
	elseif a and B.szer(nazwa, 4, true) > PANEL - 20 then
		wiersz("Nazwa", a, 4, 21, true)
		wiersz("Nazwa2", b, 4, 49, true)
	else
		wiersz("Nazwa", nazwa, 4, 35, true)
	end
end
function O:_kafel(w, x, y) -- rzecz na kafelku w barwie jej rzadkości
	local tlo, odcien = tloKafla(w.barwa)
	local k = B.obraz(self.info, tlo, { Position = UO(x, y), ZIndex = 2, ImageColor3 = odcien })
	if w.tajny then return B.rowny(k, { Name = "Znak", Text = "?", Px = 8, Grube = true, Position = UO(52, 46), TextColor3 = B.ZLOTO, ZIndex = 3 }) end
	if tlo == "kafelS" then skarb(k) end
	if w.war then B.obraz(k, w.war, { Position = UO(50, 46), ZIndex = 2 }) end
	B.obraz(k, w.ikona, { Position = UO(50, 44), ZIndex = 3, ImageColor3 = w.odcien or B.BIEL })
	return nil
end
function O:_wiersze(x, y, krok, miejsce, opis) -- { { ikona, tekst, barwa } } na środku x; wszystkie wiersze tej samej wielkości
	local px = 4
	for _, o in opis do px = min(px, pxDo(o[2], miejsce - (if o[1] then 40 else 0))) end
	for i, o in opis do
		local yy, ik = y + (i - 1) * krok, if o[1] then B.rozmiar(o[1] .. "_m") + 6 else 0
		local lewy = x - (ik + B.szer(o[2], px)) / 2
		if o[1] then B.obraz(self.info, o[1] .. "_m", { AnchorPoint = V2(0, 0.5), Position = UO(lewy, yy), ZIndex = 2 }) end
		B.pisz(B.rowny(self.info, { Text = o[2], Px = px, Do = "Left", Position = UO(lewy + ik, yy), ZIndex = 2, TextColor3 = o[3] or B.BIEL }), o[2])
	end
end
-- g: { Name, Tekst, Barwa, Szer (piksele rysunku), Ikona, Px }; f nil = nic nie robi; cena stoi za napisem, za wysoka na czerwono
function O:_guzik(g, x, y, f, cena, drogo)
	local t = if cena then skrot(cena) else ""
	g.Position, g.ZIndex, g.Szer = UO(x, y), 2, g.Szer or 66
	g.Px = g.Px or if cena and B.szer(g.Tekst .. t, 4) > g.Szer * B.U - 72 then 3 else 4
	local b = B.przycisk(self.info, g)
	if cena then
		local a, ik = B.szer(g.Tekst, g.Px), B.rozmiar("moneta_m")
		local lewy = (b.Size.X.Offset - a - ik - 16 - B.szer(t, g.Px)) / 2
		b.Napis.Position = U2(0, lewy + a / 2, 0.52, 0)
		B.obraz(b, "moneta_m", { Name = "Ikona", AnchorPoint = V2(0, 0.5), Position = U2(0, lewy + a + 10, 0.52, 0) })
		local c = B.rowny(b, { Name = "Cena", Text = t, Px = g.Px, Do = "Left", Position = U2(0, lewy + a + ik + 16, 0.52, 0), TextColor3 = if drogo then B.CZERWIEN else B.BIEL })
		if not drogo then B.pisz(c, t) end
	end
	if f then
		B.palec(b, 0, 70)
		B.klik(b, function() self:_zrob(f) end)
	end
	return b
end
local OPIS = {} -- → typ dla przycisku EQUIP albo nic
function OPIS.skille(s, w)
	local k, rz = w.k, Katalog.RZADKOSCI[w.k.rzadkosc]
	local barwa = rz.kolor:Lerp(B.BIEL, 0.35)
	s:_glowa(k.nazwa:upper(), nil, rz.nazwa, barwa)
	s:_kafel(w, SR, 112)
	s:_wiersze(SR, 180, 32, PANEL - 16, if k.zawsze then { { nil, "NO SKILL, JUST A" }, { nil, "GOOD OLD KICK" } } else { { "koniczyna", "x" .. tostring(k.szczescie) .. " LUCK" }, { "kop", "+" .. skrot(k.sila) .. " POWER" } })
	return "skille"
end
function OPIS.notesy(s, w)
	s:_glowa(w.n.nazwa:upper())
	s.info.Nazwa.Position, s.info.Nazwa2.Position = UO(124, 23), UO(124, 51)
	B.obraz(s.info, w.ikona, { Position = UO(274, 38), ZIndex = 2 })
	B.rowny(s.info, { Name = "Ile", Text = "x" .. w.ile, Px = 3, Position = UO(276, 62), ZIndex = 3 })
	local sz = szanseZ(w.n, s.st)
	local wRzedzie = if #sz == 4 then 2 else 3
	for i, x in sz do -- pełne kafle skilli, liczba na dole kafla
		local rzad = (i - 1) // wRzedzie
		local ile = min(wRzedzie, #sz - rzad * wRzedzie)
		local px, py = SR + 100 * ((i - 1) % wRzedzie - (ile - 1) / 2), 102 + 78 * rzad
		B.obraz(s.info, x[1], { Position = UO(px, py), ZIndex = 2 })
		B.rowny(s.info, { Text = x[2], Px = 3, Position = UO(px, py + 28), ZIndex = 3, TextColor3 = if x[3] then B.ZLOTO else B.BIEL })
		if x[3] then B.rowny(s.info, { Name = "Tajny", Text = "???", Px = 3, Do = "Left", Position = UO(px + 42, py), ZIndex = 3, TextColor3 = B.ZLOTO }) end
	end
	s:_guzik({ Name = "Guzik", Tekst = "HOLD", Barwa = "G" }, SR, 256, function()
		local ok, powod = s.f.trzymaj(w.id)
		if ok ~= false then s:zamknij() end
		return ok, powod
	end)
end
function OPIS.buty(s, w)
	local op = { { "szybkosc", "+" .. w.b.szybkosc .. "% SPEED" }, { "koniczyna", "FASTER LUCK" } }
	local trzy = w.b.sila > 1 -- trzy wiersze: wszystko wyżej i ciaśniej
	if trzy then table.insert(op, { "kop", "x" .. tostring(w.b.sila) .. " POWER" }) end
	local n = w.b.nazwa:upper()
	if trzy then -- nazwa zawsze w jednym wierszu: drugi wchodził pod kafelek
		B.rowny(s.info, { Name = "Nazwa", Text = n, Px = pxDo(n, PANEL - 20, true), Szer = PANEL - 8, Grube = true, Position = UO(SR, 27), ZIndex = 2 })
	else
		s:_glowa(n)
	end
	s:_kafel(w, SR, if trzy then 96 else 112)
	s:_wiersze(SR, if trzy then 158 else 180, if trzy then 27 else 32, PANEL - 16, op)
	return "buty"
end
function OPIS.bramki(s, w)
	s:_glowa(w.b.nazwa:upper())
	s:_kafel(w, SR, 112)
	s:_wiersze(SR, 180, 32, PANEL - 16, { { "kop", "+" .. skrot(w.b.kop) .. " POWER" }, { nil, "PER KICK" } })
	return "bramki"
end
function OPIS.pety(s, w)
	local p = w.p
	local d = dodatek(p)
	local kula, tajny = Katalog.wg.PETY[p.id].kula, Katalog.wg.PETY[p.id].tajny
	if kula or tajny then -- zamiast wariantu rzadkość; kupiony zamiast „1 in N” ma, skąd jest
		local rz = Katalog.RZADKOSCI[Katalog.wg.PETY[p.id].rzadkosc]
		s:_glowa(Katalog.wg.PETY[p.id].nazwa:upper(), nil, rz.nazwa, rz.kolor:Lerp(B.BIEL, 0.25))
	else
		s:_glowa(Katalog.wg.PETY[p.id].nazwa:upper(), nil, if d ~= "" then d else nil, if p.wariant == "zwykly" then B.ZLOTO else WAR[p.wariant]:Lerp(B.BIEL, 0.25))
	end
	s:_kafel(w, 62, 112)
	s:_wiersze(214, 94, 36, 194, { { nil, "+" .. skrot(p.dochod) .. "/s", B.ZIELEN }, { nil, if kula then "ROYAL ORB" else Wzory.napisPeta(p.id, p.wariant, p.rozmiar):upper() .. (if tajny then " CHANCE" else ""), B.ZLOTO } })
	s:_guzik({ Name = "Guzik", Tekst = if w.z then "TAKE OUT" else "TO PEN", Barwa = if w.z then "Z" else "G" }, SR, 192, function() return s.f.akcja("zagroda", if w.z then "zdejmij" else "wstaw", p.uid) end)
	local pewny = -9 -- epicki i lepszy zwierzak oraz każdy z kuli idzie dopiero po drugim stuknięciu, bo palec łatwo zjeżdża tu z TO PEN
	local b = s:_guzik({ Name = "Sprzedaj", Tekst = "SELL", Barwa = "O" }, SR, 256, function()
		if (kula or klasaPeta(p) >= 4) and os.clock() - pewny > 2 then
			pewny = os.clock()
			s:powiedz(if kula then "It's from a ROYAL ORB! Press SELL again" else "Sell it? Press SELL again", B.ZLOTO)
			return true
		end
		return s.f.akcja("zagroda", "sprzedaj", p.uid)
	end, Wzory.cenaSprzedazy(p))
	b.Palec.Position = U2(0.5, 0, 0.5, 7) -- niżej, żeby nie wchodziło na pole TO PEN
end
function OPIS.index(s, w)
	local x = w.x
	local rz = Katalog.RZADKOSCI[x.rzadkosc]
	s:_glowa(if w.tajny and x.tajny then "???" else x.nazwa:upper(), nil, rz.nazwa, rz.kolor:Lerp(B.BIEL, 0.25)) -- tych z kuli nie ma co ukrywać: sklep pokazuje ich nazwy
	s:_kafel(w, 62, 112)
	s:_wiersze(214, 94, 36, 194, { if x.razy then { nil, "x" .. tostring(x.razy) .. " BEST PET", B.ZIELEN } else { nil, "+" .. skrot(Wzory.dochod(x.id)) .. "/s", B.ZIELEN }, { nil, w.szansa:upper(), B.ZLOTO } })
	B.rowny(s.info, { Name = "Skad", Text = if x.kula then "COMES FROM THE" elseif x.tajny then "CAN HIDE IN" else "SCORE GOALS IN", Px = 3, Position = UO(SR, 182), ZIndex = 2, TextColor3 = B.LILA })
	B.rowny(s.info, { Name = "Gdzie", Text = w.gdzie, Px = pxDo(w.gdzie, PANEL - 20), Position = UO(SR, 208), ZIndex = 2 })
	B.rowny(s.info, { Name = "Stan", Text = if w.ma then "FOUND!" else "NOT FOUND YET", Px = 4, Position = UO(SR, 252), ZIndex = 2, TextColor3 = if w.ma then B.ZIELEN else B.LILA })
end
function O:_indexRazem() -- opis, zanim gracz coś wskaże: ile już ma
	B.obraz(self.info, "puchar", { Position = UO(SR, 66), ZIndex = 2 })
	B.rowny(self.info, { Name = "Razem", Text = self.mam .. "/" .. self.zIlu, Px = 6, Grube = true, Position = UO(SR, 130), ZIndex = 2, TextColor3 = B.ZLOTO })
	B.rowny(self.info, { Text = "PETS FOUND", Px = 4, Position = UO(SR, 166), ZIndex = 2 })
	B.pasek(self.info, { Name = "Postep", Szer = 264, Barwa = "Z", Position = UO(SR, 208), ZIndex = 2 }).ustaw(self.mam / self.zIlu)
	B.rowny(self.info, { Text = "PICK A PET", Px = 3, Position = UO(SR, 256), ZIndex = 2, TextColor3 = B.LILA })
end
function O:_zagroda() -- pole pod kafelkami zwierzaków: ile ich jest w zagrodzie, najlepsze jednym przyciskiem, nowe miejsce
	local st = self.st
	local cena = Wzory.cenaMiejsca(st.miejsca)
	B.obraz(self.info, "plyta_134x23", { AnchorPoint = V2(0, 0), Position = UO(ZAGR, 200) })
	B.obraz(self.info, "plotek", { Position = UO(ZAGR + 44, 246), ZIndex = 2 })
	B.rowny(self.info, { Name = "Zagroda", Text = "IN PEN " .. #st.zagroda .. "/" .. st.miejsca, Px = 4, Szer = 320, Do = "Left", Position = UO(ZAGR + 82, 216), ZIndex = 2, TextColor3 = if #st.zagroda < st.miejsca then B.BIEL else B.ZLOTO })
	self:_guzik({ Name = "Najlepsze", Tekst = "BEST PETS", Barwa = "G", Szer = 44, Px = 3 }, ZAGR + 170, 259, function() return self.f.akcja("zagroda", "najlepsze") end)
	if not cena then return self:_guzik({ Name = "Powieksz", Tekst = "MAX", Barwa = "S" }, ZAGR + 396, 259) end
	self:_guzik({ Name = "Powieksz", Tekst = "+1 SLOT", Barwa = if st.monety >= cena then "G" else "S" }, ZAGR + 396, 259, function()
		if self.st.monety < cena then return false, self:brakuje(cena) end
		local ok, x = self.f.akcja("zagroda", "powieksz")
		if ok then self:powiedz("Your pen is bigger!", B.ZIELEN) end
		return ok, x
	end, cena, st.monety < cena)
end
function O:_opis()
	for _, x in self.info:GetChildren() do x:Destroy() end
	local w, i = self:_zaznaczony()
	self.zazn.Visible = w ~= nil
	if w then self.zazn.Position = UO(KAF_X * ((i - 1) % W_RZEDZIE + 0.5) + 2, self.krok * floor((i - 1) / W_RZEDZIE) + self.nad + KAF_Y / 2 + 2) end
	local pety = self.zakl == "pety" and #self.rzeczy > 0
	self.info.Visible = w ~= nil or pety or self.zakl == "index"
	if not self.info.Visible then return end
	B.obraz(self.info, "plyta_80x73", { AnchorPoint = V2(0, 0) })
	if w then
		local typ = OPIS[self.zakl](self, w)
		if typ then
			self:_guzik({ Name = "Guzik", Tekst = if w.zal then "EQUIPPED" else "EQUIP", Ikona = if w.zal then "ptaszek_m" else nil, Barwa = if w.zal then "S" else "G" }, SR, 256, if w.zal then nil else function() return self.f.akcja("zaloz", typ, w.id) end)
		end
	elseif self.zakl == "index" then
		self:_indexRazem()
	else -- zwierzaka trzeba wskazać
		B.obraz(self.info, "lapka", { Position = UO(SR, 116), ZIndex = 2 })
		B.rowny(self.info, { Text = "PICK A PET", Px = 4, Position = UO(SR, 172), ZIndex = 2, TextColor3 = B.LILA })
	end
	if pety then self:_zagroda() end
end

---------------------------------------------------------------- otwieranie i odświeżanie
-- Na której karcie otwiera się sklep: pierwsza rzecz lepsza od najlepszej, którą gracz już ma; w notatnikach najdroższy, na który go stać. Bez tego lista 18 butów zawsze zaczynałaby się od dawno kupionych.
function O:_cel()
	local st = self.st
	local lista, cel = Katalog[self.otwarte:upper()], 1
	for nr, x in lista do
		if self.otwarte == "notatniki" then
			if st.monety >= x.cena then cel = nr end
		elseif st[self.otwarte][x.id] or x.cena == 0 then
			cel = min(nr + 1, #lista)
		end
	end
	return cel
end
function O:_naKadr(y) -- y w jednostkach okna, a CanvasPosition jest w punktach ekranu
	local calosc = self.gui:FindFirstChildOfClass("UIScale")
	self.lista.CanvasPosition = V2(0, floor(y * self.okno.sk.Scale * (if calosc then calosc.Scale else 1) + 0.5))
end
function O:_doCelu() -- karta z celu staje druga od góry: nad nią widać poprzednią, więc od razu wiadomo, że listę da się przewinąć w obie strony
	self:_naKadr(max(0, self:_cel() - 2) * ((if self.otwarte == "notatniki" then KARTA_N else KARTA) + ODST))
end
function O:odswiez()
	if not self.otwarte or not self.st then return end
	local wyb = GuiService.SelectedObject
	local bylo = wyb and (wyb:IsDescendantOf(self.lista) or wyb:IsDescendantOf(self.info)) and wyb.Name
	local wKarcie = bylo and wyb.Parent.Name
	local poz = self.lista.CanvasPosition
	local plecak = self.otwarte == "plecak"
	for _, x in self.lista:GetChildren() do if plecak and (x.Name:sub(1, 5) == "Pusto" or x.Name:sub(1, 8) == "Naglowek") or not plecak and x:GetAttribute("Karta") then x:Destroy() end end
	self:_monety()
	if plecak then
		local index = self.zakl == "index"
		local nag
		self.krok, self.nad = if index then KROK_I else KAF_Y, if index then NAD_I else 0
		self.rzeczy, nag, self.mam, self.zIlu = RZ[self.zakl](self.st)
		for i, n in nag or {} do
			local barwa, y = if n.mam == n.ile then B.ZLOTO else B.BIEL, n.rzad * KROK_I + 18
			B.rowny(self.lista, { Name = "Naglowek" .. i, Text = n.nazwa, Px = 4, Do = "Left", Position = UO(6, y), TextColor3 = barwa, ZIndex = 2 })
			B.rowny(self.lista, { Name = "NaglowekIle" .. i, Text = n.mam .. "/" .. n.ile, Px = 4, Do = "Right", Position = UO(5 * KAF_X - 2, y), TextColor3 = barwa, ZIndex = 2 })
		end
		local pety = self.zakl == "pety" and #self.rzeczy > 0
		self.lista.Size = UO(if #self.rzeczy == 0 then SZER_P - 96 else LISTA, (if pety then 2 else 3) * KAF_Y + 4) -- pusta zakładka nie ma opisu, więc zachęta bierze całą szerokość
		if #self.rzeczy == 0 then
			local t = PUSTO[self.zakl]
			self:pusto(t[1], t[2], t[3], 92, self.lista.Size.X.Offset, 5)
		elseif self.zakl == "skille" and #self.rzeczy == 1 then -- sam zwykły strzał: skąd wziąć nowe
			local n = self.st.notesy[1]
			self:pusto(if n then "OPEN YOUR NOTEBOOK" else "BUY A NOTEBOOK", "TO GET A NEW SKILL!", n or "notes1", KAF_Y + 56, LISTA, 4)
		end
		self.lista.CanvasSize = UO(0, ceil(#self.rzeczy / W_RZEDZIE) * self.krok + 4)
		self:_przewin()
		self:_opis()
	else
		local ile = if self.otwarte == "notatniki" then self:_sklepNotesow() else self:_sklep(self.otwarte)
		self.lista.CanvasSize = UO(0, ile * ((if self.otwarte == "notatniki" then KARTA_N else KARTA) + ODST) - ODST)
	end
	self.lista.CanvasPosition = poz
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then self:_skup(bylo, wKarcie) end
end
function O:_skup(bylo, wKarcie) -- zaznaczenie z pada: to samo miejsce co przed odświeżeniem, a na początku zaznaczony kafelek albo pierwsza karta
	local cel
	if self.otwarte == "plecak" then
		cel = bylo and (self.info:FindFirstChild(bylo) or self.lista:FindFirstChild(bylo))
		if not cel or not cel.Visible then
			local w = self:_zaznaczony() or self.rzeczy[1]
			cel = nil
			for _, x in self.kafle do if w and x.w == w then cel = x.b end end
			cel = cel or self.zakladki[self.zakl]
		end
	else
		local karta = wKarcie and self.lista:FindFirstChild(wKarcie) or self.lista:FindFirstChild(Katalog[self.otwarte:upper()][self:_cel()].id)
		cel = karta and karta:FindFirstChild("Guzik")
	end
	GuiService.SelectedObject = cel or self.zam
end
function O:_monety()
	B.pisz(self.monetyT, skrot(floor(self.st.monety)))
end
local TYTULY = { buty = "BOOT SHOP", bramki = "GOAL SHOP", notatniki = "NOTEBOOKS", plecak = "MY BAG" }
function O:pokazZakladke(z)
	self.zakl = z
	self.wyb[z] = nil
	self.tytul.Text = if z == "index" then "PET INDEX" else TYTULY.plecak
	for id, b in self.zakladki do
		B.dajObraz(b, if id == z then "zakl" else "zakl2")
	end
	self.lista.CanvasPosition = V2(0, 0)
	GuiService.SelectedObject = nil
	self:odswiez()
	local _, i = self:_zaznaczony()
	local rzad = if i and #self.rzeczy > 0 then (i - 1) // W_RZEDZIE else 0
	if rzad >= 3 then -- założone buty leżą poniżej kadru: lista od razu przewinięta do nich
		self:_naKadr((rzad - 2) * KAF_Y)
		self:_przewin()
	end
end
function O:otworz(co, zakl) -- "buty" | "bramki" | "notatniki" | "plecak"
	if self.otwarte == co or os.clock() - (self.zmiana or 0) < 0.2 then return end -- jedno naciśnięcie nie może zamknąć i od razu otworzyć
	self.zmiana, self.otwarte = os.clock(), co
	self.tytul.Text, self.uwaga.Text, self.uwagaT.Visible = TYTULY[co], "", false
	local pl = co == "plecak"
	for _, b in self.zakladki do b.Visible = pl end
	self.rama.Size = UO(if pl then SZER_P else SZER, WYS)
	B.dajObraz(self.rama, "okno")
	self.lista.Position, self.lista.Size = UO(48, if pl then 96 else 50), UO(784, 4 * KARTA + 3 * ODST) -- plecak ustawia rozmiar w odswiez
	self.zazn.Visible, self.info.Visible = false, false
	for _, x in self.kafle do x.w, x.b.Visible = nil, false end
	for _, x in self.lista:GetChildren() do if x:GetAttribute("Karta") or x.Name:sub(1, 5) == "Pusto" or x.Name:sub(1, 8) == "Naglowek" then x:Destroy() end end
	self.lista.CanvasPosition = V2(0, 0)
	self.dom.Visible, self.k.Enabled = true, true
	if pl then
		self:pokazZakladke(zakl or self.zakl)
	elseif self.st then
		self:odswiez()
		self:_doCelu()
		local bylo = self.lista.CanvasPosition
		task.delay(0, function() -- zaraz po otwarciu silnik przycina położenie do starego rozmiaru listy, więc klatkę później jeszcze raz; kto zdążył przewinąć, zostaje, gdzie jest
			if self.otwarte == co and self.lista.CanvasPosition == bylo then self:_doCelu() end
		end)
	end
	B.podskok(self.tytul, 0.7)
	self.f.otwarto()
end
function O:zamknij()
	if not self.otwarte or os.clock() - (self.zmiana or 0) < 0.2 then return end
	self.zmiana, self.otwarte = os.clock(), nil
	self.dom.Visible, self.k.Enabled = false, false
	GuiService.SelectedObject = nil
	self.f.zamknieto()
end
-- st: cały stan, klucze: co się zmieniło (same monety nie przebudowują listy, chyba że właśnie wystarcza na coś nowego)
local PRZEBUDOWA = { buty = true, but = true, bramki = true, bramka = true, notesy = true, skille = true, skill = true, zagroda = true, plecak = true, miejsca = true, odkryte = true }
function O:stan(st, klucze)
	local stare = self.monety or 0
	self.st, self.monety = st, st.monety
	if not self.otwarte then return end
	for k in klucze do if PRZEBUDOWA[k] then return self:odswiez() end end
	self:_monety()
	for _, g in { "BUTY", "BRAMKI", "NOTATNIKI" } do
		for _, x in Katalog[g] do if (x.cena > stare) ~= (x.cena > st.monety) then return self:odswiez() end end
	end
	local miejsce = Wzory.cenaMiejsca(st.miejsca)
	if miejsce and (miejsce > stare) ~= (miejsce > st.monety) then self:odswiez() end
end
return O
