-- Okna: trzy sklepy (lista kart, co trzy przedmioty inny kolor) i plecak (po lewej kafelki, po prawej opis klikniętego i przyciski). Zakładkę ze zwierzakami robi Pety.luau.
-- Kafelki i wiersze opisu są wspólne ze spisem zwierzaków (Index.luau) i leżą w Kafle.luau.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Pety = require(script.Parent:WaitForChild("Pety"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor, ceil = math.min, math.max, math.floor, math.ceil
local skrot = Liczby.skrot
local K = Enum.KeyCode
local O = {}
O.__index = O
local SZER, SZER_P, WYS = 880, 960, 432 -- okno sklepu 220 × 108 pikseli rysunku, plecak 240 × 108 albo wyższy
local WYSOKI = { 600, 460 } -- wysokości plecaka, do których są obrazki (okno_240x150, okno_240x115); bierze najwyższą, która mieści się bez zmniejszania
local OPIS_WYS = 292 -- tyle zajmuje opis po prawej; w wyższym oknie stoi na środku swojego pola
local KARTA, ODST = 80, 4 -- karta sklepu 190 × 20 pikseli rysunku; w oknie widać dokładnie cztery
local KARTA_N, OGON = 108, 40 -- karta notatnika jest wyższa: szanse stoją pod przyciskiem; sekretny strzał ma pod kartą własny pasek z nazwą
local LISTA = 536 -- szerokość kafelków w plecaku
local W_RZEDZIE, KAF_Y, PANEL = Kafle.W_RZEDZIE, Kafle.Y, Kafle.PANEL -- ile kafelków obok siebie, odstęp rzędów, szerokość opisu po prawej
local krotko = Kafle.krotko
local SERIA = { Green = RGB(132, 220, 92), Blue = RGB(100, 186, 255), Pink = RGB(255, 128, 200), Gold = RGB(255, 200, 70) }
local ZAKL = { { "skille", "SKILLS" }, { "notesy", "NOTES" }, { "buty", "BOOTS" }, { "bramki", "GOALS" }, { "pety", "PETS" } }

-- f: { akcja(nazwa, ...) → ok, wynik, otwarto(), zamknieto(), trzymaj(id), dzwiek(co, nr) }
function O.nowe(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = nil, zakl = "skille", wyb = {}, rzeczy = {} }, O)
	local dom = B.ramka(gui, { Name = "okno", Size = US(1, 1), Visible = false })
	s.dom = dom
	s.k = B.kontekst("Okno", 2100)
	local tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(24, 10, 50), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, dom)
	tlo.Activated:Connect(function() s:zamknij() end)
	local ok = B.okno(dom, { Szer = SZER / B.U, Wys = WYS / B.U, Monety = true })
	local rama = ok.rama
	s.okno, s.rama, s.tytul, s.zam, s.monetyT = ok, rama, ok.tytul, ok.zamknij, ok.monety
	s.lista = B.przewijana(rama, { Name = "Lista", ZIndex = 3 })
	s.siatka = Kafle.siatka(s.lista, function(w) s:wybierz(w.id) end, nil, { rzedow = 7 })
	s.lista:GetPropertyChangedSignal("CanvasPosition"):Connect(function() if s.otwarte == "plecak" then s.siatka:przewin() end end)
	s.plyta = B.obraz(rama, "plyta", { Name = "Plyta", AnchorPoint = V2(0, 0), Position = UO(592, 96), Size = UO(PANEL, OPIS_WYS), ZIndex = 3, Visible = false })
	s.info = B.ramka(rama, { Name = "Info", Position = UO(592, 96), Size = UO(PANEL, OPIS_WYS), ZIndex = 4, Visible = false })
	s.pety = Pety.nowe(s, f)
	s.uwagaT = B.obraz(rama, "tablK_160x15", { Name = "UwagaTlo", Position = U2(0.5, 0, 1, -30), ZIndex = 7, Visible = false }) -- na chwilę przykrywa dół okna
	s.uwaga = B.napis(rama, { Name = "Uwaga", Text = "", Px = 4, Szer = 610, Position = U2(0.5, 0, 1, -28), ZIndex = 8 })
	s.zakladki = {}
	for i, z in ZAKL do
		local b = B.guzik(rama, "zakl2", { Name = "Zakl_" .. z[1], Position = UO(SZER_P / 2 + (i - (#ZAKL + 1) / 2) * 164, 70), ZIndex = 3 })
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
	local wys = WYS
	for _, w in WYSOKI do
		if w + self.okno.pelna - WYS <= wysokosc then
			wys = w
			break
		end
	end
	if wys == self.wysP then return end
	self.wysP = wys
	if self.otwarte == "plecak" then
		self:_wymiar()
		self:odswiez()
	end
end
function O:_wymiar() -- sklep jest zawsze taki sam, plecak tak wysoki, jak pozwala ekran
	local pl = self.otwarte == "plecak"
	local wys = if pl then self.wysP or WYS else WYS
	self.rama.Size = UO(if pl then SZER_P else SZER, wys)
	B.dajObraz(self.rama, "okno")
	self.tresc = wys - 140 -- między zakładkami a dołem okna
	self.plyta.Size = UO(PANEL, self.tresc)
	B.dajObraz(self.plyta, "plyta")
	self.info.Position = UO(592, 96 + floor((self.tresc - OPIS_WYS) / 2))
	self.pety:dopasuj(self.tresc)
end

---------------------------------------------------------------- karty
-- k: { id, kolor, wys, y (gdzie na liście; bez niego karty stoją co wys), ikona, nazwa, opis = { { ikona, tekst, barwa } }, guzik = { Tekst, Barwa, Ikona }, drogo (cena na czerwono), klik }
function O:karta(nr, k)
	local x, g = B.karta(self.lista, { Name = k.id, Kolor = k.kolor, Ikona = k.ikona, Nazwa = k.nazwa, Opis = k.opis, Guzik = k.guzik, Wys = (k.wys or KARTA) / B.U, Position = UO(8, k.y or (nr - 1) * ((k.wys or KARTA) + ODST)) })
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
	self.uwNr, self.uwZajeta = nr, true
	task.delay(2.2, function() if self.uwNr == nr then self.uwaga.Text, self.uwagaT.Visible, self.uwZajeta = "", false, false end end)
end
function O:rada(tekst) -- zdanie samouczka, co klatkę: stoi na tym samym pasku, dopóki trwa; ustępuje temu, co mówi `powiedz`
	if self.uwZajeta or self.uwaga.Text == (tekst or "") then return end
	self.uwaga.Text, self.uwaga.TextColor3, self.uwagaT.Visible = tekst or "", B.ZLOTO, tekst ~= nil
	if tekst then B.podskok(self.uwaga, 0.6) end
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
-- jawne szanse na skille z tego notatnika, te same liczby, którymi losuje serwer (Wzory.losujSkill): { { ikona, "25%", nazwa sekretnego strzału | nil } }.
-- Łapki można kupić za Robux, więc zasady Robloxa o płatnym losowaniu obejmują też notatniki: przed kupnem widać każdy możliwy wynik i jego procent. Dlatego sekretny strzał ma nazwę, a zagadką („?”) zostaje tylko jego obrazek
local function szanseZ(n, st)
	local w = {}
	for _, k in Katalog.SKILLE do
		local x = n.szanse[k.id]
		if not x or x <= 0 then continue end
		local sekret = k.rzadkosc == "secret"
		table.insert(w, { if sekret and (st.skille[k.id] or 0) == 0 then "SkillSekret" else Skille.A[k.id].ikona, tostring(floor(x * 100 + 0.5) / 100) .. "%", if sekret then k.nazwa:upper() else nil })
	end
	return w
end
local function gdzieNotes(nr) -- gdzie na liście zaczyna się karta tego notatnika: karta z sekretnym strzałem jest wyższa o jego pasek
	local y = 0
	for i = 1, nr - 1 do
		y += KARTA_N + ODST
		for id, x in Katalog.NOTATNIKI[i].szanse do if x > 0 and Katalog.wg.SKILLE[id].rzadkosc == "secret" then y += OGON end end
	end
	return y
end
function O:_sklepNotesow()
	local st = self.st
	for i, n in Katalog.NOTATNIKI do
		local x = self:karta(i, {
			id = n.id, kolor = Katalog.KOLORY[(i - 1) % 4 + 1], ikona = n.id, nazwa = n.nazwa, wys = KARTA_N, y = gdzieNotes(i),
			guzik = przyciskCeny(n.cena, st.monety, 11), drogo = st.monety < n.cena,
			klik = function()
				if self.st.monety < n.cena then return false, self:brakuje(n.cena) end
				local ok, w = self.f.akcja("kup", "notatniki", n.id)
				local p = UserInputService.PreferredInput
				if ok then self:powiedz(if p == Enum.PreferredInput.Touch then "Added! Close this and tap it" elseif p == Enum.PreferredInput.Gamepad then "Added! Hold it from your bag" else "Added! Close this, press 2", B.ZIELEN) end
				return ok, w
			end,
		})
		x.Nazwa.Position = UO(114, 26) -- wyżej, bo pod nią stoi jeszcze szczęście: przez nie ten sam skill „1 IN N” wypada z lepszego notatnika częściej
		B.rowny(x, { Name = "Szczescie", Text = "SKILL LUCK x" .. skrot(n.szczescie), Px = 3, Do = "Left", Position = UO(114, 52), ZIndex = 2 })
		local lewy = 114
		for _, w in szanseZ(n, st) do
			if w[3] then -- sekretny strzał: ciemna tabliczka w złotej ramce, zawieszona pod kartą
				local p = B.ramka(x, { Name = "Sekret", Position = UO(8, KARTA_N - 4), Size = UO(744, OGON + 4), BackgroundTransparency = 0, BackgroundColor3 = B.ZLOTO, ZIndex = 2 })
				B.ramka(p, { Name = "Pole", Position = UO(4, 4), Size = UO(736, OGON - 4), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT })
				B.obraz(p, w[1] .. "_m", { Name = "Ikona", AnchorPoint = V2(0, 0.5), Position = UO(106, OGON / 2 + 2), ZIndex = 2 })
				B.rowny(p, { Name = "Nazwa", Text = w[3], Px = 4, Do = "Left", Position = UO(154, OGON / 2 + 2), ZIndex = 2, TextColor3 = B.ZLOTO })
				B.rowny(p, { Name = "Szansa", Text = w[2], Px = 4, Do = "Left", Position = UO(174 + B.szer(w[3], 4), OGON / 2 + 2), ZIndex = 2 })
			else
				B.obraz(x, w[1] .. "_m", { AnchorPoint = V2(0, 0.5), Position = UO(lewy, 82), ZIndex = 2 })
				B.rowny(x, { Name = "Szansa", Text = w[2], Px = 3, Do = "Left", Position = UO(lewy + 41, 82), ZIndex = 2 })
				lewy += 55 + B.szer(w[2], 3)
			end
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
O.dodatek, O.WAR = Kafle.dodatek, Kafle.WAR

---------------------------------------------------------------- plecak: co leży w zakładce
-- rzecz: { id, ikona, rz (rzadkość) albo barwa, stat, zal, odcien (barwa obrazka), war (ramka wariantu), korona (znak wielkości) } i to, czego potrzebuje opis: k, n, b, p, ile, z
local ZAMEK = RGB(120, 110, 165) -- przygaszony, ale widać, co to za strzał: jego ikona jest kwadratem, więc czarna sylwetka byłaby plamą
local RZ = {}
function RZ.skille(st) -- zdobyte, najmocniejsze pierwsze (zwykłe kopnięcie ma każdy), a za nimi strzały za gole, których jeszcze nie ma: ciemne, z licznikiem „12/77”, jak bohaterowie w INDEX-ie
	local w = {}
	for nr = #Katalog.SKILLE, 1, -1 do
		local k = Katalog.SKILLE[nr]
		if not Wzory.maSkill(st, k) then continue end
		table.insert(w, { id = k.id, k = k, ikona = Skille.A[k.id].ikona, rz = k.rzadkosc, plus = Wzory.plus(st, k.id), zal = (st.skill or "zwykly") == k.id, stat = "x" .. tostring((Wzory.strzal(st, k))) })
	end
	for _, k in Katalog.NAGRODY do
		if k.bohater or Wzory.maSkill(st, k) then continue end
		table.insert(w, { id = k.id, k = k, zamek = true, ikona = Skille.A[k.id].ikona, rz = k.rzadkosc, plus = 0, odcien = ZAMEK, stat = Kafle.postep(k, st.gole or 0) })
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
local PUSTO = { notesy = { "NO NOTEBOOKS.", "BUY ONE IN THE SHOP!", "notes1" }, buty = { "NO BOOTS YET.", "VISIT THE SHOP!", "but01" }, bramki = { "NO GOALS YET.", "VISIT THE SHOP!", "bramka02" } }

---------------------------------------------------------------- kafelki: istnieje tylko kilka rzędów, przy przewijaniu dostają inne rzeczy
function O:_zaznaczony() -- → wybrana rzecz, jej numer; bez wyboru: założona albo pierwsza
	local id = self.wyb[self.zakl]
	for i, w in self.rzeczy do if id and w.id == id then return w, i end end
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
	local szczescie, moc = Wzory.strzal(s.st, k) -- strzał premium ma liczby od najlepszych strzałów gracza
	Kafle.glowa(s.info, k.nazwa:upper(), nil, rz)
	if w.zamek then
		Kafle.kafel(s.info, w, SR, 112)
		Kafle.wiersze(s.info, SR, 180, 32, PANEL - 16, { { nil, "SCORE " .. k.gole .. " GOALS" }, { nil, min(s.st.gole or 0, k.gole) .. "/" .. k.gole, B.ZLOTO } })
		s:_guzik({ Name = "Guzik", Tekst = "LOCKED", Barwa = "S" }, SR, 256)
		return nil
	end
	local zPlusem = w.plus > 0 -- trzy wiersze: kafelek wyżej, wiersze ciaśniej, jak przy butach z siłą
	Kafle.kafel(s.info, w, SR, 112)
	local op = { { "koniczyna", "x" .. tostring(szczescie) .. " LUCK" }, { "kop", "+" .. skrot(moc) .. " POWER" } }
	if zPlusem then table.insert(op, { nil, "BONUS +" .. w.plus .. (if w.plus >= Katalog.POWTORKI.maks then " (MAX)" else " OF +" .. Katalog.POWTORKI.maks), B.ZLOTO }) end
	Kafle.wiersze(s.info, SR, if zPlusem then 172 else 180, if zPlusem then 25 else 32, PANEL - 16, if k.zawsze then { { nil, "NO SKILL, JUST A" }, { nil, "GOOD OLD KICK" } } else op)
	return "skille"
end
function OPIS.notesy(s, w)
	Kafle.glowa(s.info, w.n.nazwa:upper())
	s.info.Nazwa.Position, s.info.Nazwa2.Position = UO(124, 23), UO(124, 51)
	B.obraz(s.info, w.ikona, { Position = UO(274, 38), ZIndex = 2 })
	B.rowny(s.info, { Name = "Ile", Text = "x" .. w.ile, Px = 3, Position = UO(276, 62), ZIndex = 3 })
	local sz = szanseZ(w.n, s.st)
	local wRzedzie = if #sz == 4 then 2 else 3
	for i, x in sz do -- pełne kafle skilli, liczba na dole kafla
		local rzad = (i - 1) // wRzedzie
		local ile = min(wRzedzie, #sz - rzad * wRzedzie)
		local px, py = SR + 100 * ((i - 1) % wRzedzie - (ile - 1) / 2), 102 + 78 * rzad
		if sz[#sz][3] and rzad == 1 then px -= 52 end -- obok sekretnego strzału, ostatniego w rzędzie, stoi jego nazwa
		B.obraz(s.info, x[1], { Position = UO(px, py), ZIndex = 2 })
		B.rowny(s.info, { Name = "Szansa", Text = x[2], Px = 3, Position = UO(px, py + 28), ZIndex = 3, TextColor3 = if x[3] then B.ZLOTO else B.BIEL })
		if x[3] then
			local a, b = x[3]:match("^(%S+)%s+(.+)$")
			for q, t in { a or x[3], b or "" } do B.rowny(s.info, { Name = "Sekret" .. q, Text = t, Px = 3, Do = "Left", Position = UO(px + 42, py - 31 + 20 * q), ZIndex = 3, TextColor3 = B.ZLOTO }) end
		end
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
		B.rowny(s.info, { Name = "Nazwa", Text = n, Px = Kafle.pxDo(n, PANEL - 20, true), Szer = PANEL - 8, Grube = true, Position = UO(SR, 27), ZIndex = 2 })
	else
		Kafle.glowa(s.info, n)
	end
	Kafle.kafel(s.info, w, SR, if trzy then 96 else 112)
	Kafle.wiersze(s.info, SR, if trzy then 158 else 180, if trzy then 27 else 32, PANEL - 16, op)
	return "buty"
end
function OPIS.bramki(s, w)
	Kafle.glowa(s.info, w.b.nazwa:upper())
	Kafle.kafel(s.info, w, SR, 112)
	Kafle.wiersze(s.info, SR, 180, 32, PANEL - 16, { { "kop", "+" .. skrot(w.b.kop) .. " POWER" }, { nil, "PER KICK" } })
	return "bramki"
end
function O:_opis()
	for _, x in self.info:GetChildren() do x:Destroy() end
	local w, i = self:_zaznaczony()
	self.siatka:zaznacz(w and i)
	self.info.Visible, self.plyta.Visible = w ~= nil, w ~= nil
	if not w then return end
	local typ = OPIS[self.zakl](self, w)
	if typ then
		self:_guzik({ Name = "Guzik", Tekst = if w.zal then "EQUIPPED" else "EQUIP", Ikona = if w.zal then "ptaszek_m" else nil, Barwa = if w.zal then "S" else "G" }, SR, 256, if w.zal then nil else function() return self.f.akcja("zaloz", typ, w.id) end)
	end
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
function O:_doCelu() -- karta z celu staje druga od góry: nad nią widać poprzednią, więc od razu wiadomo, że listę da się przewinąć w obie strony
	local nad = max(0, self:_cel() - 2)
	self.siatka:naKadr(if self.otwarte == "notatniki" then gdzieNotes(nad + 1) else nad * (KARTA + ODST))
end
function O:odswiez()
	if not self.otwarte or not self.st then return end
	if self.otwarte == "plecak" and self.zakl == "pety" then
		self:_monety()
		return self.pety:odswiez()
	end
	local wyb = GuiService.SelectedObject
	local bylo = wyb and (wyb:IsDescendantOf(self.lista) or wyb:IsDescendantOf(self.info)) and wyb.Name
	local wKarcie = bylo and wyb.Parent.Name
	local poz = self.lista.CanvasPosition
	local plecak = self.otwarte == "plecak"
	for _, x in self.lista:GetChildren() do if plecak and x.Name:sub(1, 5) == "Pusto" or not plecak and x:GetAttribute("Karta") then x:Destroy() end end
	self:_monety()
	if plecak then
		self.rzeczy = RZ[self.zakl](self.st)
		self.lista.Size = UO(if #self.rzeczy == 0 then SZER_P - 96 else LISTA, self.tresc) -- pusta zakładka nie ma opisu, więc zachęta bierze całą szerokość
		if #self.rzeczy == 0 then
			local t = PUSTO[self.zakl]
			self:pusto(t[1], t[2], t[3], 92, self.lista.Size.X.Offset, 5)
		elseif self.zakl == "skille" and (#self.rzeczy == 1 or self.rzeczy[2].zamek) then -- sam zwykły strzał: skąd wziąć nowe
			local n = self.st.notesy[1]
			self:pusto(if n then "OPEN YOUR NOTEBOOK" else "BUY A NOTEBOOK", "TO GET A NEW SKILL!", n or "notes1", KAF_Y + 56, LISTA, 4)
		end
		self.lista.CanvasSize = UO(0, ceil(#self.rzeczy / W_RZEDZIE) * KAF_Y + 4)
		self.siatka:daj(self.rzeczy)
		self:_opis()
	else
		local ile = if self.otwarte == "notatniki" then self:_sklepNotesow() else self:_sklep(self.otwarte)
		self.lista.CanvasSize = UO(0, (if self.otwarte == "notatniki" then gdzieNotes(ile + 1) else ile * (KARTA + ODST)) - ODST)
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
			cel = self.siatka:kafel(w) or self.zakladki[self.zakl]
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
	for id, b in self.zakladki do
		B.dajObraz(b, if id == z then "zakl" else "zakl2")
	end
	local pety = z == "pety"
	self.lista.Visible = not pety
	self.lista.CanvasPosition = V2(0, 0)
	GuiService.SelectedObject = nil
	if pety then
		self.siatka:schowaj()
		self.pety:pokaz()
		return self:odswiez()
	end
	self.pety:schowaj()
	self:odswiez()
	local _, i = self:_zaznaczony()
	local rzad, widac = if i and #self.rzeczy > 0 then (i - 1) // W_RZEDZIE else 0, self.tresc // KAF_Y
	if rzad >= widac then -- założone buty leżą poniżej kadru: lista od razu przewinięta do nich
		self.siatka:naKadr((rzad - widac + 1) * KAF_Y)
		self.siatka:przewin()
	end
end
function O:otworz(co, zakl) -- "buty" | "bramki" | "notatniki" | "plecak"
	if self.otwarte == co or os.clock() - (self.zmiana or 0) < 0.2 then return end -- jedno naciśnięcie nie może zamknąć i od razu otworzyć
	self.zmiana, self.otwarte = os.clock(), co
	self.tytul.Text, self.uwaga.Text, self.uwagaT.Visible = TYTULY[co], "", false
	self.uwZajeta = false
	local pl = co == "plecak"
	for _, b in self.zakladki do b.Visible = pl end
	self:_wymiar()
	self.lista.Visible = true
	self.pety:schowaj()
	self.lista.Position, self.lista.Size = UO(48, if pl then 96 else 50), UO(784, 4 * KARTA + 3 * ODST) -- plecak ustawia rozmiar w odswiez
	self.info.Visible, self.plyta.Visible = false, false
	self.siatka:schowaj()
	for _, x in self.lista:GetChildren() do if x:GetAttribute("Karta") or x.Name:sub(1, 5) == "Pusto" then x:Destroy() end end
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
	self.pety:schowaj()
	GuiService.SelectedObject = nil
	self.f.zamknieto()
end
-- st: cały stan, klucze: co się zmieniło (same monety nie przebudowują listy, chyba że właśnie wystarcza na coś nowego)
local PRZEBUDOWA = { buty = true, but = true, bramki = true, bramka = true, notesy = true, skille = true, skill = true, zagroda = true, plecak = true, miejsca = true, dochod = true, gole = true }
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
