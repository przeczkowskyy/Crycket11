-- Stałe elementy ekranu: monety, licznik darmowego 2X LUCK, plecak, INDEX i siła po lewej, sloty z paskiem poziomu (Poziom.luau) na dole, wskaźnik szczęścia, przycisk strzału, zachęta „E”, napisy przyklejone do świata, dymek przewodnika (Dymek.luau).
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Poziom = require(script.Parent:WaitForChild("Poziom"))
local Dymek = require(script.Parent:WaitForChild("Dymek"))
local Nuta = require(script.Parent:WaitForChild("Nuta")) -- przycisk muzyki
local Sklep = require(script.Parent:WaitForChild("RobuxPokaz")) -- znaczek z liczbą
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local sin, min, max, exp, floor = math.sin, math.min, math.max, math.exp, math.floor
local K = Enum.KeyCode
local skrot = Liczby.skrot
local PASEK_MIN = 300 -- pasek poziomu nie robi się węższy
local ZACHETY = { 50, 66, 84, 108 } -- szerokości zielonego przycisku w pikselach rysunku
local KOLUMNA = { sklep = -102, index = 100, dom = 196 } -- komputer, lewy brzeg: SHOP, INDEX i HOME względem środka plecaka
local WYZEJ, POD_MONETAMI = 68, 224 -- o ile plecak stoi nad środkiem ekranu (Paweł 28.12.2026: przyciski wyżej) i najwyższe miejsce: SHOP nie wchodzi na monety
local NISKI = 520 -- na niższym ekranie (telefon) dymek przewodnika nad slotami zasłaniałby łapki kotka i nie mieści się z zielonym przyciskiem
-- obręcz przycisku strzału według rzadkości skilla; od MYTHIC ma na górze koronę
local OBRECZE = { common = "Slot1", uncommon = "Slot2", rare = "Slot2", epic = "Slot3", legendary = "Slot3", mythic = "Slot4", divine = "Slot5", primal = "SlotPrimal", astral = "SlotAstral", ascended = "SlotAscended", eternal = "SlotEternal", godly = "SlotGodly", omega = "SlotOmega", secret = "SlotSecret", premium = "SlotPremium", hero = "SlotHero" }
for id, n in OBRECZE do if not B.rozmiar(n) then OBRECZE[id] = "Slot5" end end -- której jeszcze nie ma w atlasie, tę zastępuje DIVINE
local H = {}

function H.mnoznik(x) -- „x2.4”, „x12”, „x1.2K”; mały znak × zlewał się z obrysem w kratkę, a „x” Silkscreen rysuje jak wielkie X
	return "x" .. (if x < 9.95 then string.format("%.1f", x) elseif x < 100 then string.format("%d", floor(x + 0.5)) else skrot(floor(x + 0.5)))
end

local function znaczek(x, miejsce) -- mała liczba w rogu przycisku
	local o = Sklep.obraz(x, "ile", { Name = "Ile", Position = miejsce, ZIndex = 6, Visible = false })
	return { o = o, t = B.napis(o, { Name = "Napis", Text = "", Px = 3, Szer = 40, Position = US(0.52, 0.52) }), ile = 0 }
end
function H.nowy(gui, swiat)
	local s = setmetatable({ dotyk = false, miejsce = 960, gdzie = "", monety = 0, sila = 0, fart = {} }, { __index = H })
	local dom = B.ramka(gui, { Name = "Hud", Size = US(1, 1), Visible = false })
	s.dom, s.gui, s.swiat = dom, gui, swiat
	s.kLobby, s.kBoisko = B.kontekst("Lobby", 2000), B.kontekst("Boisko", 2000)

	-- lewa strona: monety i zarobek zwierzaków, plecak, siła kopnięcia; bez tła (Paweł)
	local m = B.ramka(dom, { Name = "Monety", Size = UO(236, 58) })
	B.obraz(m, "moneta", { Position = UO(34, 28) })
	s.monetyT = B.napis(m, { Text = "0", Px = 4, Szer = 180, Do = "Left", Position = UO(68, 17) })
	s.dochodT = B.napis(m, { Text = "", Px = 3, Szer = 200, Do = "Left", Position = UO(68, 45), TextColor3 = B.ZIELEN })
	s.monetyO = m
	local w = B.ramka(dom, { Name = "Sila", Size = UO(236, 58) })
	B.obraz(w, "kop", { Position = UO(32, 30), ZIndex = 3 })
	B.napis(w, { Text = "KICK POWER", Px = 3, Do = "Left", Position = UO(68, 11), TextColor3 = RGB(255, 214, 160) })
	s.silaT = B.napis(w, { Text = "0", Px = 4, Szer = 180, Do = "Left", Position = UO(68, 39) })
	s.silaO = w
	-- darmowe 2X LUCK za grupę (Oferta.GRUPA): pod monetami, dopóki działa
	local q = B.ramka(dom, { Name = "Premia", Size = UO(160, 40), Visible = false })
	B.obraz(q, "koniczyna_m", { Position = UO(24, 22) })
	B.napis(q, { Text = Oferta.GRUPA.szczescie .. "X LUCK", Px = 3, Do = "Left", Position = UO(46, 12), TextColor3 = B.ZIELEN })
	s.premiaT = B.napis(q, { Name = "Czas", Text = "", Px = 3, Szer = 90, Do = "Left", Position = UO(46, 32) })
	s.premiaO, s.premia = q, 0
	local e = B.guzik(dom, "plecak", { Name = "Plecak" })
	s.plecakK = B.klawisz(e, "TAB", { Position = U2(0.5, 0, 1, 8), ZIndex = 4 })
	s.plecakO = e
	B.palec(e, 76, 76)
	s.plecakN = znaczek(e, UO(16, 4)) -- tyle zwierzaków z plecaka zarabiałoby więcej niż te w zagrodzie
	s.laczT = B.napis(e, { Name = "Polacz", Text = "MERGE!", Px = 3, Do = "Left", ZIndex = 7, TextColor3 = B.ZLOTO, Visible = false }) -- są dwa takie same zwierzaki; miejsce daje uloz
	s.plecak = B.akcja(s.kLobby, "Plecak", { K.Tab, K.ButtonSelect }, e)
	-- spis zwierzaków: na placu i na boisku ten sam przycisk; na padzie strzałka w dół (w górę to sklep)
	local x = B.guzik(dom, "index", { Name = "Index" })
	B.napis(x, { Name = "Napis", Text = "INDEX", Px = 3, Position = U2(0.5, 0, 1, 7), ZIndex = 4 })
	s.indexK, s.indexKT = B.klawisz(x, "X", { Position = U2(1, 0, 0, 6), ZIndex = 5 })
	s.indexS = B.ramka(s.indexK, { Name = "Strzalka", Size = US(1, 1), Visible = false, ZIndex = 6 })
	for i, w in { 14, 10, 6, 2 } do B.ramka(s.indexS, { Position = UO(15 - w / 2, 5 + 2 * i), Size = UO(w, 2), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT }) end
	s.indexN = znaczek(x, UO(6, 4)) -- tyle nowych zwierzaków czeka na obejrzenie
	B.palec(x, 80, 84)
	s.indexO = x
	s.index, s.index2 = B.akcja(s.kLobby, "Index", { K.X, K.DPadDown }, x), B.akcja(s.kBoisko, "Index", { K.X, K.DPadDown }, x)
	-- muzyka w tle: nuta w prawym górnym rogu, na placu i na boisku; klawisz M, na padzie strzałka w prawo
	s.nutaO = Nuta.nowa(dom)
	s.nuta, s.nuta2 = B.akcja(s.kLobby, "Muzyka", { K.M, K.DPadRight }, s.nutaO.palec), B.akcja(s.kBoisko, "Muzyka", { K.M, K.DPadRight }, s.nutaO.palec)

	-- dół: sloty (bramka i notatniki) i pasek poziomu
	local r = B.ramka(dom, { Name = "Sloty", AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -8) })
	s.sloty, s.slotyO = {}, r
	for i = 1, Katalog.PASEK do
		local b = B.guzik(r, "slot", { Name = "Slot" .. i, Size = UO(56, 56), Visible = false })
		local ik = B.obraz(b, "bramka_m", { Position = US(0.5, 0.5), ZIndex = 2 })
		local n = B.napis(b, { Text = tostring(i), Px = 3, Szer = 27, Position = UO(9, 10), ZIndex = 3 })
		s.sloty[i] = { b = b, ik = ik, n = n }
		B.akcja(s.kLobby, "Slot" .. i, { K[({ "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" })[i]] }, b):Connect(function() s.naSlot(i) end)
	end
	B.akcja(s.kLobby, "TrenujPad", { K.ButtonY }):Connect(function() s.naSlot(1) end)
	s.pasek = Poziom.nowy(dom)

	-- zachęta przy sklepie, bramie, notatniku
	local z = B.guzik(dom, "guzG", { Name = "Zacheta", Size = UO(264, 56), Visible = false, ZIndex = 6 }) -- nad dymkiem: palec na jego dolnym brzegu nie trafia w pole SKIP
	B.palec(z)
	s.zachK, s.zachKT = B.klawisz(z, "E", { ZIndex = 3 })
	s.zachT = B.napis(z, { Text = "", Px = 4, ZIndex = 3 })
	s.zachM = B.obraz(z, "moneta_m", { ZIndex = 3, Visible = false })
	s.zachC = B.napis(z, { Text = "", Px = 4, Do = "Left", ZIndex = 3, Visible = false })
	s.zacheta = z
	s.uzyj = B.akcja(s.kLobby, "Uzyj", { K.E, K.ButtonX }, z)

	-- boisko: wskaźnik szczęścia; pole na klocki zaczyna się w (68, 20)
	local f = B.obraz(dom, "fart", { Name = "Szczescie", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 2), Visible = false })
	B.obraz(f, "koniczyna_m", { Position = UO(34, 33), ZIndex = 3 })
	s.fartP = B.ramka(f, { Name = "Pelne", Position = UO(68, 20), ClipsDescendants = true })
	B.obraz(s.fartP, "fartZ", { AnchorPoint = V2(0, 0) })
	s.fartT = B.napis(f, { Text = "x1.0", Px = 4, Szer = 116, Position = UO(132, 35), ZIndex = 4 })
	s.fartM = B.napis(f, { Text = "", Px = 3, Szer = 134, Do = "Right", Position = UO(320, 35), ZIndex = 4, TextColor3 = RGB(255, 236, 170) })
	-- obok, nie pod nim (tam stoi siła bramkarza): mnożnik skilla i o ile szybciej ładują buty
	s.fartS = B.napis(f, { Text = "", Px = 4, Szer = 230, Do = "Left", ZIndex = 4, TextColor3 = B.ZIELEN }) -- bez tła (Paweł), za to większe litery niż reszta wskaźnika
	s.fartB = B.ramka(f, { Name = "Tempo", AnchorPoint = V2(0, 0.5), Size = UO(180, 24), Visible = false, ZIndex = 4 })
	B.obraz(s.fartB, "szybkosc_m", { Position = UO(17, 11) })
	s.fartBT = B.napis(s.fartB, { Text = "", Px = 3, Szer = 160, Do = "Left", Position = UO(38, 12), TextColor3 = B.BLEKIT })
	s.fartO = f

	-- boisko: strzał (kafel skilla w obręczy) i powrót
	local g = B.guzik(dom, "Slot3", { Name = "Strzal", AnchorPoint = V2(1, 1), Position = U2(1, -12, 1, -48), Visible = false })
	s.strzalI = B.obraz(g, "SkillZwykly_o", { Position = U2(0.5, 0, 0.5, 4), ZIndex = 2 }) -- wypełnia obręcz po jej brzeg
	B.napis(g, { Text = "SHOOT", Px = 5, Position = U2(0.5, 0, 1, 14), ZIndex = 4 })
	s.strzalK, s.strzalKT = B.klawisz(g, "E", { Position = U2(0.5, 60, 0, 12), ZIndex = 4 })
	s.strzalO = g
	s.strzal = B.akcja(s.kBoisko, "Strzal", { K.E, K.Space, K.ButtonX }, g)
	-- ruletka: na lewo i trochę wyżej od strzału, na łuku tego samego kciuka (miejsce ustala `stan`); po użyciu ciemna zasłona opada i odlicza sekundy
	local o = B.guzik(dom, "slotG_22x22", { Name = "Ruletka", AnchorPoint = V2(1, 1), Position = U2(1, -148, 1, -124), Visible = false, ZIndex = 2 })
	B.obraz(o, "IconBall", { Position = UO(44, 36), ZIndex = 2 })
	s.obrotS = { B.obraz(o, "strzalka2", { Position = UO(69, 21), Rotation = 180, ZIndex = 3 }), B.obraz(o, "strzalka2", { Position = UO(19, 50), ZIndex = 3 }) }
	B.napis(o, { Text = "SPIN", Px = 3, Position = UO(44, 71), ZIndex = 3 })
	s.obrotZ = B.ramka(o, { Name = "Zaslona", AnchorPoint = V2(0, 1), Position = UO(8, 80), Size = UO(72, 0), BackgroundTransparency = 0.3, BackgroundColor3 = B.ATRAMENT, ZIndex = 4, Visible = false })
	s.obrotT = B.napis(o, { Text = "", Px = 5, Szer = 84, Position = UO(44, 42), ZIndex = 5 })
	s.obrotK, s.obrotKT = B.klawisz(o, "Q", { Position = UO(84, 4), ZIndex = 6 })
	B.palec(o, 100, 92)
	s.obrotO = o
	s.obrot = B.akcja(s.kBoisko, "Ruletka", { K.Q, K.ButtonR1 }, o)
	local d = B.guzik(dom, "BtnHome", { Name = "Dom", Visible = false })
	s.domO = d
	B.palec(d)
	s.domK, s.domKT = B.klawisz(d, "H", { Position = U2(1, -4, 0, 8), ZIndex = 4 })
	s.domA = B.akcja(s.kBoisko, "Dom", { K.H, K.ButtonB }, d)
	s.plecak2 = B.akcja(s.kBoisko, "Plecak", { K.Tab, K.ButtonSelect }, e)

	-- rada i krzyk
	s.radaT = B.napis(dom, { Name = "Rada", AnchorPoint = V2(0.5, 1), Px = 3, Text = "" })
	s.krzykT = B.napis(gui, { Name = "Krzyk", Position = US(0.5, 0.30), Px = 6, Text = "", Visible = false, ZIndex = 8 })
	s.dymek = Dymek.nowy(s) -- samouczek: Two mówi w miejscu rady
	s.pomin = s.dymek.pomin

	-- napisy przyklejone do świata: siła bramkarzy, strzałka celu, cyferki treningu
	s.bram = {}
	for i = 1, 3 do
		local o = B.ramka(swiat, { Name = "Bramkarz" .. i, Size = UO(200, 62), AnchorPoint = V2(0.5, 1), Visible = false })
		s.bram[i] = {
			o = o, sk = B.nowy("UIScale", {}, o), kryc = 0,
			ik = B.obraz(o, "kop_m", { ZIndex = 2 }),
			t = B.napis(o, { Text = "", Px = 4, Szer = 170, Do = "Left", ZIndex = 2 }),
			n = B.napis(o, { Text = "", Px = 3, Szer = 300, Position = UO(100, 12), ZIndex = 2 }),
		}
	end
	s.cel = B.obraz(swiat, "strzalka", { Name = "Cel", Visible = false })
	s.napisy = { s.krzykT } -- pod nimi cyferki stają; Interfejs dopisuje tu napisy próby
	s.cyfry, s.nrCyfry = {}, 0
	for i = 1, 12 do
		s.cyfry[i] = { n = B.napis(swiat, { Name = "Plus" .. i, Text = "", Px = 3, Visible = false }), od = -9 }
	end
	return s
end

---------------------------------------------------------------- stan gracza
-- st: cały stan; co nowego wskakuje, a monety i siła doliczają się płynnie w `klatka`
function H:stan(st)
	self.st = st
	self.razem = Wzory.silaRazem(st)
	self.pasek:stan(st.poziom, st.xp, st.xpMax)
	B.pisz(self.dochodT, if (st.dochod or 0) > 0 then "+" .. skrot(st.dochod) .. "/s" else "NO PETS YET")
	local skill = Skille.A[st.skill or "zwykly"]
	B.dajObraz(self.strzalI, (if skill.id == "zwykly" then "SkillZwykly" else skill.ikona) .. "_o", true)
	local rz = Katalog.RZADKOSCI[Katalog.wg.SKILLE[skill.id].rzadkosc]
	B.dajObraz(self.strzalO, OBRECZE[rz.id], true)
	self.strzalI.Position = U2(0.5, 0, 0.5, if rz.nr >= Katalog.RZADKOSCI.mythic.nr then 14 else 4) -- korona podnosi środek obrazka, a otwór obręczy zostaje na miejscu
	local szer = self.strzalO.Size.X.Offset
	self.obrotO.Position = U2(1, -(12 + szer / 2 + 66), 1, if rz.nr > Katalog.RZADKOSCI.divine.nr then -188 elseif szer > 200 then -152 else -124) -- tuż przy obręczy, a gdy ma skrzydła, nad nimi; od PRIMAL w górę ozdoby sięgają wyżej
	for i, x in self.sloty do x.id = if i == 1 then st.bramka else st.notesy[i - 1] end
	self:uloz()
end
-- układ zależy od urządzenia i miejsca: na dole pasek nad slotami (tylko zajętymi), wyżej rada i zachęta; po lewej monety, plecak, siła
function H:uloz()
	local dotyk, lobby, n = self.dotyk, self.gdzie == "lobby", 0
	local bok = if dotyk then 88 else 56 -- na telefonie slot ma co najmniej 44 punkty i dużą ikonę
	local krok = bok + 4
	for i, x in self.sloty do
		local jest = x.id ~= nil and i <= (if dotyk then 6 else (self.miejsce - 550) // 60) -- na telefonie najwyżej sześć, reszta w plecaku
		x.b.Visible = jest
		if not jest then continue end
		n += 1
		local ten = i == self.zazn -- świeci i stoi o dwa piksele wyżej
		x.b.Size, x.b.Position = UO(bok, bok), UO(krok * (n - 0.5), bok / 2 - (if ten then 8 else 0))
		B.dajObraz(x.b, if ten then "slotG" else "slot")
		B.dajObraz(x.ik, if dotyk then x.id else x.id .. "_m", true)
	end
	self.slotyO.Size = UO(krok * n, bok)
	-- telefon, gdy mówi przewodnik: dymek stoi przy samym brzegu, a sloty (do dwóch) obok niego, między gałką a przyciskiem skoku Robloxa. Dzięki temu widać całego kotka, a koło próby ma tyle miejsca co zawsze
	local ek = self.gui.AbsoluteSize
	local naPx, telefon = self.miejsce / max(1, ek.X), min(ek.X, ek.Y) <= 500 -- jednostki interfejsu na piksel ekranu
	local galka, skok = (if telefon then 100 else 195) * naPx, (if telefon then 95 else 170) * naPx
	local razem = Dymek.SZER + 12 + krok * n
	self.niski, self.para = ek.Y * naPx < NISKI, nil
	if dotyk and lobby and self.niski and self.dymek.jest and razem <= self.miejsce - galka - skok then self.para = floor(max(galka, (self.miejsce - razem) / 2) + Dymek.SZER / 2) end
	self.slotyO.Position = U2(0.5, if self.para then floor(self.para + (Dymek.SZER + 24 + krok * n) / 2 - self.miejsce / 2) else 0, 1, -8)
	self.pasek:szerokosc(max(PASEK_MIN, self.pasek:potrzeba(), if lobby then krok * n - 4 else 0))
	local y = if lobby then 8 + bok + (if self.zazn then 12 else 5) else 10
	self.pasek.dom.Position = U2(0.5, 0, 1, -y)
	local bez = self.prostoB or self.dymek.jest -- dymek zajmuje miejsce paska, żeby nie zasłaniał łapek kotka
	self.pasek.dom.Visible = not bez
	self.dol = y + (if bez then 0 else Poziom.WYS) -- odległość góry paska od dołu ekranu
	self:_ulozRade()
	-- monety w lewym górnym rogu, siła w lewym dolnym (Paweł); plecak, INDEX i HOME na komputerze jeden pod drugim w połowie lewego brzegu, a na dotyku obok monet, z dala od gałki
	local gora = if dotyk and lobby then 40 else 4 -- na telefonie na placu niżej, pod szyldem GOALS
	self.monetyO.Position = UO(4, gora)
	-- 2X LUCK: na dotyku pod licznikiem następnej nagrody za gole, który stoi tuż pod monetami (Bohater.luau). Na komputerze na prawo od monet, a gdy na wąskim ekranie sięga tam wskaźnik szczęścia, pod nim
	-- na najmniejszym telefonie na placu siła stoi wyżej, więc obie rzeczy ustawiają się ciaśniej, a przewodnik nie rysuje strzałki pod licznikiem (Dymek.luau)
	self.ciasno = dotyk and lobby and ek.Y * naPx - galka - 58 < gora + 184
	self.nagrodyY = if self.ciasno then 58 else 64 -- o ile pod górą monet stoi licznik nagród
	self.premiaO.Position = if dotyk then UO(4, gora + (if self.ciasno then 124 else 136)) else UO(264, if lobby or self.miejsce >= 1200 then 9 else 26)
	self.silaO.AnchorPoint, self.silaO.Position = V2(0, 1), U2(0, 4, 1, if dotyk then -galka else -10) -- róg zajmuje gałka Robloxa (na tablecie dwa razy większa), więc na dotyku siła stoi tuż nad nią
	local y0 = max(POD_MONETAMI, floor(ek.Y * naPx / 2) - WYZEJ) -- komputer: środek plecaka
	self.kolumna = if dotyk then nil else y0 + KOLUMNA.sklep - 56 -- jak wysoko sięga ta kolumna razem z klawiszem na rogu SHOP
	self.plecakO.Position = if dotyk then UO(296, gora + 34) else UO(44, y0)
	self.indexO.Position = if dotyk then UO(206, gora + 106) else UO(44, y0 + KOLUMNA.index) -- na komputerze tuż pod plecakiem i jego klawiszem TAB (Paweł); na telefonie pod monetami, na lewo od HOME: dalej w prawo stoi koło próby
	self.domO.Position = if dotyk then UO(296, gora + 110) else UO(44, y0 + (if self.prostoB then KOLUMNA.index else KOLUMNA.dom)) -- na telefonie pod plecakiem, na komputerze pod INDEX-em, nad siłą; w samouczku na jego miejscu, żeby pierścień nie wchodził na siłę
	if self.sklepO then -- SHOP (Robux.luau): na komputerze nad plecakiem (Paweł), na dotyku na prawo od niego; na tablecie na boisku niżej, bo szeroki wskaźnik szczęścia schodzi tam pod pasek Robloxa
		local pasek = (self.gui.AbsolutePosition.Y - self.swiat.AbsolutePosition.Y) * naPx
		self.sklepO.Position = if not dotyk then UO(48, y0 + KOLUMNA.sklep) elseif lobby then UO(388, 74) else UO(388, max(38, floor(124 - pasek)))
	end
	self.nutaO:uloz(naPx, self.gui.AbsolutePosition.Y - self.swiat.AbsolutePosition.Y)
end
local function ustawZnaczek(z, ile)
	if ile > 0 and ile ~= z.ile then B.podskok(z.o, 0.4) end
	z.ile = ile
	z.o.Visible, z.t.Text = ile > 0, tostring(ile)
end
function H:muzyka(gra) self.nutaO:stan(gra) end -- nuta zwykła albo przekreślona
function H:nowosci(ile) ustawZnaczek(self.indexN, ile) end -- znaczek przy INDEX
function H:lepsze(ile) ustawZnaczek(self.plecakN, ile) end -- znaczek przy plecaku
function H:laczenie(ile) self.doPolaczenia = ile > 0 end -- ile par zwierzaków czeka na MERGE
function H:_licznikPremii(st) -- „2X LUCK 29:41”: ile jeszcze działa; wyłącza je serwer, tu tylko schodzi zegar
	local ile = if (st.premiaDo or 0) > 0 then max(0, math.ceil(st.premiaDo - workspace:GetServerTimeNow())) else 0
	local widac = ile > 0 and self.dymek.nazwa ~= "index" and self.dymek.nazwa ~= "nagrody" and not (self.nizej and not self.dotyk) -- kiedy przewodnik pokazuje INDEX albo licznik nagród, na telefonie stoi w tym miejscu jego strzałka; na komputerze ustępuje pokazowi kompletu (Komplet.luau)
	if widac ~= self.premiaO.Visible then
		self.premiaO.Visible = widac
		if widac then B.podskok(self.premiaO, 0.4) end
	end
	if ile == self.premia then return end
	self.premia = ile
	self.premiaT.Text = ("%d:%02d"):format(ile // 60, ile % 60)
end
function H:zaznacz(i) -- świecący slot: trening albo notatnik w łapce
	if i == self.zazn then return end
	self.zazn = i
	self:uloz()
end

---------------------------------------------------------------- ekrany
function H:ekran(n, okno) -- "lobby" | "boisko" | "" (nic); okno: zasłania je okno, więc krzyk czeka na jego zamknięcie
	self.gdzie, self.okno = n, okno
	if n == "" then self:_ucisz() end
	self.dom.Visible = n ~= ""
	local l, b = n == "lobby", n == "boisko"
	self.kLobby.Enabled, self.kBoisko.Enabled = l, b
	self.slotyO.Visible = l
	self.fartO.Visible, self.strzalO.Visible, self.domO.Visible, self.obrotO.Visible = b, b, b, b
	if not l then self:zachec(nil) end
	if n == "" then self:bramkarze(nil) end
	self:uloz()
	local c = self.krzykC
	if c and not okno then
		self.krzykC = nil
		if n ~= "" and os.clock() - c.od < 15 then self:krzycz(c[1], c[2], c[3]) end
	end
end
function H:zachec(tekst, cena) -- nil chowa; z ceną: moneta i liczba, a gdy na to nie stać, szary przycisk
	local barwa = if cena and self.st and self.st.monety < cena then "guzS" else "guzG"
	if self.zachB == tekst and self.zachCB == cena and self.zachBarwa == barwa then return end
	local nowe = self.zachB ~= tekst
	self.zachB, self.zachCB, self.zachBarwa = tekst, cena, barwa
	self.zacheta.Visible = tekst ~= nil
	if self.dymek.jest then self:_ulozRade() end
	if not tekst then return end
	self:_ulozZachete()
	if nowe then B.podskok(self.zacheta, 0.7) end
end
function H:_ulozZachete() -- klawisz, napis, moneta i cena stoją razem na środku przycisku, który dobiera szerokość do nich
	local z, cena = self.zacheta, self.zachCB
	if not self.zachB then return end
	local c = if cena then skrot(cena) else ""
	local px = if self.dotyk then 3 else 4 -- telefon ma mało miejsca nad paskiem
	local tS, cS, kS = B.szer(self.zachB, px) + 8, B.szer(c, px) + 8, if self.dotyk then 0 else 38
	local razem = kS + tS + (if cena then 42 + cS else 0)
	local szer = ZACHETY[#ZACHETY]
	for _, x in ZACHETY do if x * B.U >= razem + 28 then szer = x break end end
	z.Size = UO(szer * B.U, 56)
	B.dajObraz(z, self.zachBarwa)
	local x, y = (z.Size.X.Offset - razem) / 2, 0.51
	self.zachK.Position = U2(0, x + 15, y, 0)
	self.zachT.Text, self.zachT.Size, self.zachT.Position = self.zachB, UO(tS, B.WIERSZ * px), U2(0, x + kS + tS / 2, y, 0)
	self.zachM.Visible, self.zachC.Visible = cena ~= nil, cena ~= nil
	self.zachM.Position = U2(0, x + kS + tS + 23, y, 0)
	B.pisz(self.zachC, c)
	self.zachC.Size, self.zachC.Position = UO(cS, B.WIERSZ * px), U2(0, x + kS + tS + 42, y, 0)
end
function H:rada(t)
	if self.radaB == t then return end
	self.radaB, self.radaT.Text = t, t or ""
	self:_ulozRade()
end
function H:_ulozRade() -- jeden wiersz, a gdy się nie mieści (na boisku także obok przycisku strzału), dwa; nad nią zachęta
	local n = self.radaT
	local s = B.szer(n.Text, 3) + 12
	local boisko = self.gdzie == "boisko"
	local wolne = self.miejsce - (if not self.dotyk then (if boisko then 480 else 500) elseif boisko then 2 * (self.strzalO.Size.X.Offset + 20) else 24) -- na komputerze w lewym dolnym rogu stoi siła
	local dwa = s > wolne
	n.Size = UO(if dwa then min(wolne, s * 0.66) else s, (if dwa then 6 else 3) * B.WIERSZ)
	local dol, dymek = self.dol or 60, self.dymek
	n.Position = U2(0.5, 0, 1, 6 - dol)
	n.Visible = not dymek.jest
	local schowany = self.zachB ~= nil and self.niski == true and not self.para
	dymek:uloz(schowany)
	local y = if not dymek.jest then dol + (if n.Text == "" then 4 elseif dwa then 66 else 32) elseif schowany then dol + 8 else dymek.y + dymek.wys + 4
	self.zacheta.Position = U2(0.5, 0, 1, -y - 32)
end
function H:goraRady() -- piksele ekranu: nad czym muszą się zmieścić koło próby i inne rzeczy na środku
	return (if self.dymek.o.Visible then self.dymek.kropki[1].Parent else self.radaT).AbsolutePosition.Y
end
function H:przewodnik(w) -- wynik klient/Samouczek co klatkę: co mówi Two, co świeci i których przycisków jeszcze nie ma
	self:mow(if w.t1 then w else nil)
	self:podswietl(w.swieci, w.mocno)
	self:prosto(w.prosto == true)
end
function H:mow(o) self.dymek:mow(o) end -- co mówi Two (Dymek.luau); nil: znów zwykła rada
function H:podswietl(nazwa, mocno) self.dymek:podswietl(nazwa, mocno) end -- pierścień i strzałka na przycisku; nil gasi
function H:prosto(tak) -- pierwsze kroki samouczka: bez plecaka, INDEX-u i paska poziomu, które na razie tylko mylą; ich klawisze też wtedy nie działają (Interfejs/init). Sklep za Robux chowa Interfejs/init
	if self.prostoB == tak then return end
	self.prostoB = tak
	for _, o in { self.plecakO, self.indexO } do
		o.Visible = not tak
		if not tak then B.podskok(o, 0.3) end -- wracają tak, żeby było je widać
	end
	self:uloz()
	if self.naProsto then self.naProsto() end
end
function H:_ucisz()
	self.krzykNr = (self.krzykNr or 0) + 1
	self.krzykT.Visible = false
end
function H:krzycz(tekst, kolor, ile) -- duży napis; za długi na jeden wiersz łamie się na dwa, zamiast wchodzić na liczby i przyciski po lewej
	if self.okno then
		self.krzykC = { tekst, kolor, ile, od = os.clock() }
		return
	end
	local n = self.krzykT
	local nowy = not n.Visible or n.Text ~= tekst -- „LOADING...” przychodzi tu co klatkę, a podskoczyć ma raz
	n.Text, n.TextColor3, n.Visible = tekst, kolor or B.BIEL, true
	local wolne = self.miejsce - (if not self.dotyk then 180 elseif self.gdzie == "boisko" then 680 else 510)
	local px = floor(wolne / (B.szer(tekst, 1) + 4))
	local raz = px >= 4 or not tekst:find(" ", 1, true)
	n.Position = U2(0.5, 0, if self.nizej then 0 else 0.30, (if self.nizej then self.nizej + 30 else 0) + (if raz then 0 else 14)) -- dwa wiersze stoją niżej, pod plecakiem; nizej: dokąd sięga pokaz kompletu (Komplet.luau)
	if raz then
		B.pismo(n, math.clamp(px, 3, 6))
	else
		local s = B.dwa(tekst) + 4
		px = math.clamp(floor(wolne / s), 3, 5)
		B.pismo(n, px) -- grubość obrysu
		n.Size = UO(s * px, 2 * n.Size.Y.Offset)
	end
	if nowy then B.podskok(n, 0.4) end
	local nr = (self.krzykNr or 0) + 1
	self.krzykNr = nr
	task.delay(ile or 1.3, function() if self.krzykNr == nr then n.Visible = false end end)
end
function H:szczescie(x, maks, skill, tempo) -- x: teraz, maks: strefy, skill: mnożnik skilla, tempo: ile razy szybciej ładuje się niż bez butów
	local f = self.fart
	f.x, f.maks, f.skill, f.tempo = x, maks, skill, tempo or 1
end

function H:ruletka(ile, sekundy, teraz) -- ile: 1 = tuż po użyciu, 0 = gotowa; teraz: obrońca szykuje wślizg (przycisk pulsuje)
	local gotowa = ile <= 0
	if gotowa ~= self.obrotG then
		self.obrotG = gotowa
		B.dajObraz(self.obrotO, if gotowa then "slotG_22x22" else "slot_22x22")
		self.obrotZ.Visible, self.obrotT.Visible = not gotowa, not gotowa
		if gotowa then B.podskok(self.obrotO, 0.8) end
	end
	if gotowa then
		if teraz and not self.obrotP then B.podskok(self.obrotO, 1.3) end
		self.obrotP = teraz
		return
	end
	self.obrotP = false
	self.obrotZ.Size = UO(72, B.U * math.ceil(18 * ile)) -- co piksel rysunku
	local t = string.format("%.1f", sekundy)
	if self.obrotT.Text ~= t then self.obrotT.Text = t end
end

---------------------------------------------------------------- świat → ekran
local function naEkran(p)
	local kam = workspace.CurrentCamera
	local q, widac = kam:WorldToViewportPoint(p)
	return q, widac and q.Z > 0, kam
end
-- lista: { { p = punkt w świecie, nazwa, sila, jak = Wzory.szanseZ: "gol" (zielona liczba), "tap" (złota: gola da się wystukać), "slaby" (czerwona) }, … }, najwyżej trzy; nil chowa.
-- Napis stoi dokładnie nad punktem: nic go nie dosuwa do brzegu ani nie odsuwa, poza kadrem znika. Zasłonięty przez bliższy napis gaśnie.
function H:bramkarze(lista)
	local teraz = os.clock()
	local dt = min(0.1, teraz - (self.bramOd or teraz))
	self.bramOd = teraz
	for i, b in self.bram do
		local w = lista and lista[i]
		b.z = nil
		if w then
			local q, widac, kam = naEkran(w.p)
			if widac then
				b.x, b.y, b.z = q.X, q.Y, q.Z
				b.s = max(0.56, kam.ViewportSize.Y / 580 * math.clamp(42 / q.Z, 0.6, 1.5)) -- na telefonie daleka nazwa ma być jeszcze czytelna
				b.sk.Scale, b.o.Position = b.s, UO(q.X, q.Y)
				if b.sila ~= w.sila or b.jak ~= w.jak or b.nazwa ~= w.nazwa then
					b.sila, b.jak, b.nazwa = w.sila, w.jak, w.nazwa
					local t = skrot(w.sila)
					local lewy = 100 - (36 + B.szer(t, 4)) / 2
					B.pisz(b.t, t)
					b.n.Text, b.t.TextColor3 = w.nazwa:upper(), if w.jak == "gol" then B.ZIELEN elseif w.jak == "tap" then B.ZLOTO else B.CZERWIEN
					b.ik.Position, b.t.Position = UO(lewy + 15, 43), UO(lewy + 36, 43)
				end
			end
		end
		b.o.Visible = b.z ~= nil
	end
	for _, b in self.bram do
		if not b.z then
			b.kryc = 0
			continue
		end
		local cel, nad = 1, 1
		for _, c in self.bram do
			if c ~= b and c.z then
				if c.z > b.z then nad += 1
				elseif math.abs(c.x - b.x) < 95 * (b.s + c.s) and b.y > c.y - 60 * c.s and c.y > b.y - 60 * b.s then cel = 0 end
			end
		end
		b.o.ZIndex = nad
		b.kryc += math.clamp(cel - b.kryc, -dt * 6, dt * 6)
		if b.przez ~= 1 - b.kryc then
			b.przez = 1 - b.kryc
			b.t.TextTransparency, b.n.TextTransparency, b.ik.ImageTransparency = b.przez, b.przez, b.przez
			b.t.UIStroke.Transparency, b.n.UIStroke.Transparency = b.przez, b.przez
		end
	end
end
function H:strzalka(p, t, skad, razy) -- p: cel, skad: gdzie stoi kotek (świat), razy: ile razy większa; nil chowa
	local o = self.cel
	if not p or self.nizej then -- w czasie pokazu kompletu wchodziłaby na kafelki
		o.Visible = false
		return
	end
	local q, widac, kam = naEkran(p + Vector3.yAxis * (0.7 * sin(t * 5)))
	o.Visible = true
	local function wielkosc(r, skos) -- cała liczba punktów na piksel rysunku: prosta 14 × 12, skośna 14 × 14
		local k = max(2, floor(r * (razy or 1) / 14 + 0.5))
		if self.celS ~= skos then
			self.celS = skos
			B.dajObraz(o, if skos then "strzalka2" else "strzalka")
		end
		o.Size = UO(14 * k, (if skos then 14 else 12) * k)
		return 12 * k
	end
	if widac then
		local h = wielkosc(math.clamp(1700 / max(12, q.Z), 28, 84), false)
		o.Position, o.Rotation = UO(q.X, q.Y - h / 2), 0
		return
	end
	-- cel poza kadrem (piłka za plecami): strzałka na owalu wokół środka ekranu pokazuje, w którą stronę biec
	local e, prawo, w = kam.ViewportSize, kam.CFrame.RightVector, p - (skad or kam.CFrame.Position)
	local k = V2(w:Dot(prawo), w:Dot(prawo:Cross(Vector3.yAxis))) -- za plecami kamery = w dół ekranu
	k = if k.Magnitude > 0.01 then k.Unit else V2(0, 1)
	local d = 1 + 0.05 * sin(t * 8)
	local osma = floor(math.deg(math.atan2(k.Y, k.X)) / 45 + 0.5) -- osiem kierunków, bo obrót o inny kąt psuje kratkę pikseli
	local skos = osma % 2 == 1
	wielkosc(e.Y / 580 * 56, skos)
	o.Position = UO(e.X * (0.5 + 0.34 * d * k.X), e.Y * (0.5 + (if k.Y > 0 then 0.15 else 0.24) * d * k.Y)) -- na dole niżej stoi rada
	o.Rotation = 45 * osma - (if skos then 45 else 90) -- prosta celuje w dół, skośna w prawo i w dół
end
function H:plus(tekst, p, kolor, t, razy) -- cyferka wyskakuje ze świata i odlatuje; razy: 2 = podwójna, większa
	self.nrCyfry = self.nrCyfry % #self.cyfry + 1
	local c = self.cyfry[self.nrCyfry]
	c.n.Text, c.n.TextColor3, c.p, c.od, c.bok = tekst, kolor or B.BIEL, p, t, (math.random() - 0.5) * 2.6
	c.r = (if (razy or 1) > 1 then 1.35 else 1) * (if workspace.CurrentCamera.ViewportSize.Y < 500 then 0.75 else 1) -- na telefonie te same piksele to dużo więcej ekranu
end

---------------------------------------------------------------- jedna klatka
function H:klatka(t, dt)
	local st = self.st
	if not st then return end
	local k = 1 - exp(-dt * 9)
	if self.dom.Visible then
		local function dolicz(ma, cel) return if math.abs(cel - ma) < max(0.6, cel * 0.0005) then cel else ma + (cel - ma) * k end
		self.monety, self.sila = dolicz(self.monety, st.monety), dolicz(self.sila, self.razem)
		local a, b = skrot(floor(self.monety + 0.5)), skrot(floor(self.sila + 0.5))
		if a ~= self.monetyB then
			self.monetyB = a
			B.pisz(self.monetyT, a)
		end
		if b ~= self.silaB then
			self.silaB = b
			B.pisz(self.silaT, b)
		end
		self:_licznikPremii(st)
		self.laczT.Visible = self.doPolaczenia == true and self.dymek.nazwa ~= "plecak" -- przy pierścieniu samouczka stoi tam jego strzałka
		if self.laczT.Visible then -- na telefonie na dole plecaka, na komputerze obok niego; co chwilę podskakuje
			local y = -8 * max(0, sin(t * 6)) * (if t % 3 < 1.05 then 1 else 0)
			self.laczT.AnchorPoint = V2(if self.dotyk then 0.5 else 0, 0.5)
			self.laczT.Position = if self.dotyk then U2(0.5, 0, 1, y - 6) else U2(1, 8, 0.5, y)
		end
		self.dymek:klatka(t)
		if self.wskaz and self.slotyO.Visible and t - (self.wskazOd or 0) > 1.4 then -- slot, o którym mówi rada, podskakuje
			self.wskazOd = t
			B.podskok(self.sloty[self.wskaz].b, 0.7)
		end
		self.awans = self.pasek:klatka(dt) or self.awans
		local wolne = not (self.zajete and self.zajete()) -- koło próby i „PERFECT! ×2” stoją w tym samym miejscu: awans czeka, aż znikną
		if self.awans and wolne then
			if self.gdzie == "lobby" then
				self:krzycz("LEVEL " .. self.awans .. "!", B.ZLOTO, 1.0)
				self.awansNr = self.krzykNr
			end
			self.awans = nil
		elseif not wolne and self.awansNr == self.krzykNr then
			self.krzykT.Visible = false -- koło wyskoczyło, zanim napis zgasł
		end
	elseif self.dymek.nazwa == "okno" then -- samouczek w plecaku: HUD jest schowany, ale pierścień świeci na przycisku okna
		self.dymek:klatka(t)
	end
	local f = self.fart
	if self.fartO.Visible and f.x then
		local u = (f.x - 1) / max(0.01, f.maks - 1)
		local wolno = u >= Katalog.STRZAL.minimum -- za mało szczęścia na strzał: znak skilla na przycisku jest przygaszony
		if wolno ~= self.strzalW then
			self.strzalW, self.strzalI.ImageTransparency = wolno, if wolno then 0 else 0.6
			if wolno then B.podskok(self.strzalO, 0.4) end
		end
		self.fartP.Size, self.fartP.Visible = UO(260 * math.clamp(u, 0, 1), 28), u > 0.01
		local tx = H.mnoznik(f.x)
		if tx ~= self.fartT.Text then self.fartT.Text = tx end
		self.fartT.TextColor3 = B.BIEL:Lerp(B.ZIELEN, math.clamp(u, 0, 1))
		self.fartM.Text = if u >= 0.999 then "MAX!" else "MAX " .. H.mnoznik(f.maks):gsub("%.0$", "")
		if f.skill ~= f.skillB or f.tempo ~= f.tempoB then
			f.skillB, f.tempoB = f.skill, f.tempo
			local szybki = f.tempo > 1.05
			self.fartS.Text = if f.skill > 1 then "LUCK x" .. tostring(f.skill) else ""
			self.fartS.Position = UO(344, if szybki then 20 else 34)
			self.fartS.Size = UO(B.szer(self.fartS.Text, 4) + 16, 4 * B.WIERSZ)
			self.fartB.Visible, self.fartB.Position = szybki, UO(344, if f.skill > 1 then 50 else 34)
			if szybki then self.fartBT.Text = H.mnoznik(f.tempo) .. " FAST" end
			self.fartB.Size = UO(B.szer(self.fartBT.Text, 3) + 46, 24)
		end
		local gora = (self.gui.AbsolutePosition.Y - self.swiat.AbsolutePosition.Y) * self.miejsce / max(1, self.gui.AbsoluteSize.X) -- wchodzi w pasek Robloxa (na środku nic tam nie ma), bo niżej zasłaniał siłę bramkarza
		self.fartO.Position = U2(0.5, 0, 0, (if u >= 0.999 then 4 + 2 * sin(t * 9) else 2) - gora) -- pełny lekko podskakuje
	end
	local pod = 0 -- pod „LEVEL 2!” i „PERFECT!” cyferka staje, bo złote „+8” na napisie czytało się „LEVEL 82!”
	for _, n in self.napisy do
		if n.Visible and (n ~= self.krzykT or self.awansNr == self.krzykNr) then pod = max(pod, n.AbsolutePosition.Y + n.AbsoluteSize.Y - self.swiat.AbsolutePosition.Y) end
	end
	for _, c in self.cyfry do
		local e = t - c.od
		if e < 0 or e > 0.95 then
			c.n.Visible = false
			continue
		end
		local q, widac = naEkran(c.p + Vector3.new(c.bok * e, 1.0 + 3.6 * (1 - (1 - min(1, e / 0.8)) ^ 2), 0))
		c.n.Visible = widac
		if widac then
			local r = math.clamp(1300 / max(10, q.Z), 24, 62) * (1 + 0.5 * exp(-9 * e)) * (c.r or 1)
			B.pismo(c.n, r / 11)
			local kx, kd = nil, 0
			if self.kolo then kx, kd = self.kolo() end -- przy kole próby cyferka leci obok niego, bo na nim zasłaniała piłkę
			c.n.Position = UO(if kx then max(q.X, kx + kd / 2 + 0.55 * c.n.Size.X.Offset) else q.X, max(q.Y, pod + 0.6 * r))
			c.n.TextTransparency = max(0, (e - 0.65) / 0.3)
			c.n.UIStroke.Transparency = c.n.TextTransparency
		end
	end
end

---------------------------------------------------------------- dotyk, klawiatura, pad
function H:sterowanie(dotyk, pad)
	self.dotyk, self.pad = dotyk, pad
	self.zachK.Visible, self.strzalK.Visible, self.plecakK.Visible = not dotyk, not dotyk, not dotyk and not pad
	self.zachKT.Text, self.strzalKT.Text = if pad then "X" else "E", if pad then "X" else "E"
	self.indexK.Visible, self.indexKT.Visible, self.indexS.Visible = not dotyk, not pad, pad == true
	self.domK.Visible, self.domKT.Text = not dotyk, if pad then "B" else "H"
	self.nutaO:sterowanie(dotyk, pad)
	B.dajObraz(self.obrotK, if pad then "klawiszD" else "klawisz", true)
	self.obrotK.Visible, self.obrotKT.Text, self.obrotKT.Size = not dotyk, if pad then "RB" else "Q", UO(self.obrotK.Size.X.Offset, 3 * B.WIERSZ)
	self:_ulozZachete()
	for i, x in self.sloty do x.n.Visible = not dotyk and (not pad or i == 1) end -- na padzie trenuje Y, a notatniki bierze się z plecaka
	self.sloty[1].n.Text = if pad then "Y" else "1"
	self:uloz()
end
return H
