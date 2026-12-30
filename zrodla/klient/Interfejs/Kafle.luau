-- Kafelki ze zwierzakami i rzeczami: siatka, w której istnieje tylko kilka rzędów, i części opisu obok niej. Używają ich plecak (Okna.luau), zwierzaki w plecaku (Pety.luau) i spis zwierzaków (Index.luau).
--   g = Kafle.siatka(lista, klik(rzecz), naPad(rzecz, przycisk) po najechaniu padem | nil);  g:daj(rzeczy);  g:przewin() po każdym przewinięciu listy;  g:zaznacz(nr | nil);  g:schowaj();  g:kafel(rzecz) → przycisk | nil;  g:pozycja(nr) → UDim2
--   g:kadr() → góra widocznej części w jednostkach;  g:naKadr(y);  g:punkty(y) → ile to punktów CanvasPosition
--   g.krok, g.nad: odstęp rzędów i miejsce nad kafelkami każdego rzędu (na nagłówek); g.y0: gdzie zaczyna się pierwszy rząd; g:znaki() po zmianie samych pól `sprzedaz` i `leci`
--   czwarty argument: { pole = ramka w środku listy, w której stoją kafelki (może mieć własny UIScale), wRzedzie, nazwa = początek nazw kafelków, rzedow = ile rzędów naraz istnieje }
-- rzecz: { id, ikona, rz (id rzadkości) albo barwa (gdy rzecz nie ma rzadkości), stat, statB (barwa liczby), odcien (barwa obrazka), war (ramka wariantu), korona (znak wielkości), zal (ptaszek), tajny (złoty „?” zamiast obrazka), nowy (napis NEW), pusty (wolne miejsce), sprzedaz (zaznaczony do sprzedaży), leci (kafelka chwilowo nie widać, bo leci na inne miejsce) }
local TweenService = game:GetService("TweenService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor = math.min, math.max, math.floor
local skrot = Liczby.skrot
local Kf = { W_RZEDZIE = 5, X = 104, Y = 96, PANEL = 320 } -- ile kafelków obok siebie, odstępy, szerokość opisu (jego treść liczy się od lewego górnego rogu)
local W_RZEDZIE, KAF_X, KAF_Y, PANEL = Kf.W_RZEDZIE, Kf.X, Kf.Y, Kf.PANEL
local RZEDOW = 5 -- ile rzędów naraz istnieje
Kf.WAR = { zwykly = RGB(255, 255, 255), gold = RGB(255, 214, 80), rainbow = RGB(255, 150, 230), diamond = RGB(130, 235, 255), emerald = RGB(56, 230, 140), ruby = RGB(255, 62, 108),
	amethyst = RGB(186, 112, 255), opal = RGB(255, 214, 240), obsidian = RGB(255, 132, 48), plasma = RGB(72, 150, 255), stellar = RGB(255, 226, 130) }
local SKORA = { gold = RGB(255, 204, 64), diamond = RGB(150, 226, 255), emerald = RGB(74, 240, 150), ruby = RGB(255, 74, 112),
	amethyst = RGB(176, 104, 255), opal = RGB(255, 236, 248), obsidian = RGB(112, 92, 118), plasma = RGB(70, 140, 255), stellar = RGB(112, 88, 206) } -- barwi szary obrazek zwierzaka (<id>_g), więc zielony jeż w ruby jest czerwony, a nie brązowy
local SPRZEDAZ = RGB(255, 132, 44)
local SR = PANEL / 2
-- od MYTHIC w górę każda rzadkość ma własny rysunek kafelka: MYTHIC paski, DIVINE promienie, SECRET czarny ze złotą ramką…; reszta to biały kafelek w jej barwie
local KAFLE = { mythic = "kafelM", divine = "kafelD", primal = "kafelPrimal", astral = "kafelAstral", ascended = "kafelAscended", eternal = "kafelEternal", godly = "kafelGodly", omega = "kafelOmega", secret = "kafelSecret", immortal = "kafelImmortal", supreme = "kafelSupreme", limitless = "kafelLimitless", hero = "kafelHero", premium = "kafelPremium" }
for id, n in KAFLE do if not B.rozmiar(n) then KAFLE[id] = nil end end -- którego nie ma jeszcze w atlasie, ten zastępuje biały kafelek w dwóch barwach
local function daTlo(x, w) -- x: obrazek kafelka
	local n = KAFLE[w.rz]
	B.dajObraz(x, n or "kafel")
	if n or not w.rz then B.jednaBarwa(x, if n then B.BIEL else w.barwa) else B.barwaRz(x, Katalog.RZADKOSCI[w.rz]) end
end
local BLYSK = { { 14, 10, 0 }, { 90, 34, 0.7 }, { 10, 48, 1.4 }, { 74, 8, 2.1 } } -- iskry na kafelku SECRET: środek i chwila, w której zapala się pierwszy raz; nad liczbą, bo obok niej wyglądały jak plus
local CENNE = { secret = true, limitless = true } -- kafelki, na których coś się błyszczy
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
-- ozdobna rama napisu: MYTHIC i lepsze mają własną, reszta złotą; miara: "100x18" albo "124x24"
local RAMY = { mythic = "tablM", divine = "tablD", primal = "tablPrimal", astral = "tablAstral", ascended = "tablAscended", eternal = "tablEternal", godly = "tablGodly", omega = "tablOmega", secret = "tablSecret", immortal = "tablImmortal", supreme = "tablSupreme", limitless = "tablLimitless", hero = "tablHero", premium = "tablPremium" }
function Kf.rama(rz, miara)
	local n = (RAMY[rz] or "tablR") .. "_" .. miara
	return if B.rozmiar(n) then n else "tablR_" .. miara
end
function Kf.krotko(n) -- na kafelku mieszczą się trzy duże cyfry, bez plusa: 5.625M → 5.6M, 10.95K → 10K
	local c, d, l = skrot(n):match("^(%d+)%.?(%d*)(%a*)$")
	return c .. (if #c == 1 and d ~= "" and d:sub(1, 1) ~= "0" then "." .. d:sub(1, 1) else "") .. l
end

Kf.tlo = daTlo -- kafelek innego okna w barwie rzadkości (rz) albo podanej (barwa)
function Kf.ikonaNagrody(x) return if x.bohater then x.id else Skille.A[x.id].ikona end -- x: wpis z Katalog.NAGRODY
function Kf.mocNagrody(x) return if x.bohater then Wzory.napisMocy(x.id):upper() else "AS GOOD AS YOUR BEST" end -- strzał za gole ma liczby najlepszych strzałów gracza (Wzory.strzal)
function Kf.postep(x, gole) -- ile goli z tylu, za ile przychodzi nagroda x: „12/88”, a gdy to za szerokie na kafelek, sam procent
	local t = min(gole, x.gole) .. "/" .. x.gole
	return if B.szer(t, 3) <= 88 then t else floor(100 * min(gole, x.gole) / x.gole) .. "%"
end
function Kf.dodatek(p) -- wielkość i wariant, np. „HUGE GOLD”
	if Katalog.wg.PETY[p.id].bohater then return "" end -- bohater ma jedną wielkość na zawsze: „SMALL” przy maleńkim Two brzmiałoby jak gorszy los
	local w, r = Katalog.wg.WARIANTY[p.wariant].nazwa, Katalog.wg.ROZMIARY[p.rozmiar].nazwa
	return r .. (if r ~= "" and w ~= "" then " " else "") .. w
end
function Kf.pet(p, z) -- zwierzak gracza jako rzecz na kafelek; z: stoi w zagrodzie
	local r = Katalog.wg.ROZMIARY[p.rozmiar]
	return { id = p.uid, p = p, z = z, ikona = if SKORA[p.wariant] then p.id .. "_g" else p.id, rz = Wzory.rzadkoscPeta(p.id, p.wariant, p.rozmiar), stat = Kf.krotko(p.dochod), statB = B.ZIELEN,
		odcien = SKORA[p.wariant] or Kf.WAR[p.wariant]:Lerp(B.BIEL, 0.35), -- tęczowy tylko lekko zabarwiony
		war = if p.wariant ~= "zwykly" then "war_" .. p.wariant else nil,
		korona = if r.nr > Katalog.wg.ROZMIARY.normal.nr and not Katalog.wg.PETY[p.id].bohater then r.id .. "_m" else nil } -- brązowa, srebrna, złota, lodowa, fioletowa i tęczowa; słowo jest w opisie
end

---------------------------------------------------------------- siatka
local S = {}
S.__index = S
function Kf.siatka(lista, klik, naPad, o)
	o = o or {}
	local s = setmetatable({ lista = lista, pole = o.pole or lista, klik = klik, naPad = naPad, rzeczy = {}, kafle = {}, krok = KAF_Y, nad = 0, y0 = 0, w = o.wRzedzie or W_RZEDZIE, nazwa = o.nazwa or "Kafel", rzedow = o.rzedow or RZEDOW }, S)
	s.zazn = B.obraz(s.pole, "kafelO", { Name = "Zaznaczenie", ZIndex = 0, Visible = false }) -- jasna ramka wystająca spod kafelka
	return s
end
-- s.rzedy: { [rząd od 0] = góra kafelków }, gdy rzędy nie stoją równo (PET INDEX), a s.x0 przesuwa je wtedy w prawo; bez tego co `krok`
function S:pozycja(nr) -- środek kafelka
	if self.rzedy then return UO(KAF_X * ((nr - 1) % self.w + 0.5) + 2 + (self.x0 or 0), self.rzedy[(nr - 1) // self.w] + KAF_Y / 2) end
	return UO(KAF_X * ((nr - 1) % self.w + 0.5) + 2, self.y0 + self.krok * ((nr - 1) // self.w) + self.nad + KAF_Y / 2 + 2)
end
function S:zaznacz(nr)
	self.zazn.Visible = nr ~= nil
	if nr then self.zazn.Position = self:pozycja(nr) end
end
function S:schowaj()
	self.rzeczy = {}
	self.zazn.Visible = false
	for _, x in self.kafle do
		x.w, x.b.Visible = nil, false
		self:_znak(x)
	end
end
function S:_skala() -- z samych UIScale: AbsoluteSize świeżo zbudowanego okna to jeszcze zero
	local sk, o = 1, self.pole
	while o do
		local u = o:FindFirstChildOfClass("UIScale")
		if u then sk *= u.Scale end
		if o:IsA("ScreenGui") then break end
		o = o.Parent
	end
	return max(0.01, sk)
end
function S:kadr() return self.lista.CanvasPosition.Y / self:_skala() end -- góra widocznej części w jednostkach pola z kafelkami (CanvasPosition jest w punktach ekranu)
function S:punkty(y) return floor(y * self:_skala() + 0.5) end -- na odwrót: jednostki pola na punkty ekranu
function S:naKadr(y) self.lista.CanvasPosition = V2(0, self:punkty(y)) end
function S:kafel(w)
	for _, x in self.kafle do if w and x.w == w then return x.b end end
	return nil
end
function S:daj(rzeczy)
	self.rzeczy = rzeczy
	self:przewin()
end
function S:_nowy(nr)
	local x = { b = B.guzik(self.pole, "kafel", { Name = self.nazwa .. nr, Visible = false }) }
	x.war = B.obraz(x.b, "war_gold", { Position = UO(50, 46), ZIndex = 2 })
	x.ik = B.obraz(x.b, "moneta", { ZIndex = 3 })
	x.pas = B.ramka(x.b, { AnchorPoint = V2(0.5, 1), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = 4 }) -- liczba stoi na ciemnym pasku pod pyszczkiem
	x.st = B.rowny(x.pas, { Text = "", Px = 3, Szer = 100, Position = US(0.5, 0.54), Obrys = 0, ZIndex = 2 })
	x.znak = B.rowny(x.b, { Name = "Znak", Text = "?", Px = 8, Grube = true, Position = UO(52, 40), TextColor3 = B.ZLOTO, ZIndex = 3, Visible = false }) -- nieodkryty SECRET: na czarnym kafelku sylwetki by nie było widać
	x.kor = B.obraz(x.b, "big_m", { Position = UO(17, 13), ZIndex = 5 })
	x.pt = B.obraz(x.b, "ptaszek_m", { Position = UO(85, 14), ZIndex = 5 })
	x.b.Activated:Connect(function() if x.w then self.klik(x.w) end end)
	if self.naPad then x.b.SelectionGained:Connect(function() if x.w then self.naPad(x.w, x.b) end end) end
	return x
end
function S:_znak(x) -- pomarańczowa obwódka i moneta: ten pójdzie na sprzedaż
	local w = x.w
	local jest = w ~= nil and w.sprzedaz == true
	if jest and not x.sprz then x.sprz, x.moneta = B.obraz(self.pole, "kafelB", { Name = "Sprzedaz", ImageColor3 = SPRZEDAZ, ZIndex = 0 }), B.obraz(x.b, "moneta_m", { Position = UO(84, 16), ZIndex = 6 }) end
	if x.sprz then
		x.sprz.Visible, x.moneta.Visible = jest, jest
		if jest then x.sprz.Position = x.b.Position end
	end
	if w then x.b.Visible = not w.leci end
end
function S:znaki() for _, x in self.kafle do self:_znak(x) end end
function S:przewin() -- i-ta rzecz ma zawsze ten sam kafelek, więc zaznaczenie z pada nie ucieka
	local r0 = max(0, floor((self:kadr() - self.y0) / self.krok) - 1)
	if self.rzedy then
		local gora = self:kadr() - KAF_Y
		r0 = 0
		while self.rzedy[r0 + 1] and self.rzedy[r0] < gora do r0 += 1 end
	end
	for r = r0, r0 + self.rzedow - 1 do
		for q = 1, self.w do
			local i = r * self.w + q
			local nr = (r % self.rzedow) * self.w + q
			local x, w = self.kafle[nr], self.rzeczy[i]
			if not w or w.pusty then
				if x then
					x.w, x.b.Visible = nil, false
					self:_znak(x)
				end
				continue
			end
			if not x then
				x = self:_nowy(nr)
				self.kafle[nr] = x
			end
			if x.w == w then continue end
			x.w = w
			x.b.Position, x.b.Visible = self:pozycja(i), true
			daTlo(x.b, w)
			B.dajObraz(x.ik, w.ikona, true)
			x.ik.ImageColor3 = w.odcien or B.BIEL
			x.ik.Position = UO(50, if w.p then 35 else 38)
			x.st.TextColor3 = w.statB or B.BIEL
			B.pisz(x.st, w.stat)
			x.pas.Position, x.pas.Size = UO(50, if w.war then 77 else 82), UO(max(if w.war then 68 else 84, min(92, B.szer(w.stat, 3) + 6)), 21) -- „1.6Qa” jest szersze niż ramka wariantu
			x.znak.Visible, x.ik.Visible = w.tajny == true, not w.tajny
			local cenny = CENNE[w.rz] == true and not w.tajny
			if cenny and not x.skarb then x.skarb, x.iskry = skarb(x.b) end
			if w.rz == "secret" and not w.statB then x.st.TextColor3 = B.ZLOTO end
			if x.skarb then x.skarb.Visible, x.iskry.Visible = cenny, cenny end
			x.war.Visible, x.kor.Visible, x.pt.Visible = w.war ~= nil, w.korona ~= nil, w.zal == true
			if w.war then B.dajObraz(x.war, w.war) end
			if w.korona then B.dajObraz(x.kor, w.korona) end
			if w.nowy and not x.nowy then x.nowy = B.napis(x.b, { Name = "Nowy", Text = "NEW", Px = 3, Do = "Left", Position = UO(-2, 10), TextColor3 = B.ZLOTO, ZIndex = 6 }) end
			if x.nowy then x.nowy.Visible = w.nowy == true end
			self:_znak(x)
		end
	end
	for _, x in self.kafle do -- „2X”: jest drugi taki sam, więc można połączyć (Pety.luau); para zmienia się bez zmiany samego kafelka
		local para = x.w ~= nil and x.w.para == true
		if para and not x.para then x.para = B.napis(x.b, { Name = "Para", Text = "2X", Px = 3, Position = UO(82, 12), TextColor3 = B.ZLOTO, ZIndex = 6 }) end
		if x.para then x.para.Visible = para end
		local plus = x.w and x.w.plus or 0 -- strzał z powtórkami: „+3” w lewym rogu
		if plus > 0 and not x.plus then x.plus = B.napis(x.b, { Name = "Plus", Text = "", Px = 4, Szer = 60, Do = "Left", Position = UO(2, 12), TextColor3 = B.ZLOTO, ZIndex = 6 }) end
		if x.plus then x.plus.Visible, x.plus.Text = plus > 0, "+" .. plus end
	end
end

---------------------------------------------------------------- części opisu; info: ramka szeroka na PANEL
function Kf.pxDo(t, miejsce, grube) return if B.szer(t, 4, grube) <= miejsce then 4 else 3 end
function Kf.glowa(info, nazwa, barwa, dodatek, dodatekB) -- dodatek: mały kolorowy wiersz nad nazwą albo wpis rzadkości (wtedy jej nazwa i barwy); bez niego nazwa jest duża, a długa ma dwa wiersze
	local rz = if type(dodatek) == "table" then dodatek else nil
	if rz then dodatek = rz.nazwa end
	local function wiersz(id, t, px, y, b) B.rowny(info, { Name = id, Text = t, Px = px, Szer = PANEL - 8, Grube = b, Position = UO(SR, y), ZIndex = 2, TextColor3 = if id == "Dodatek" then dodatekB else barwa or B.BIEL }) end
	local a, b = nazwa:match("^(.+) (%S+)$")
	if dodatek then
		wiersz("Dodatek", dodatek, 3, 22, false)
		if rz then B.barwaRz(info.Dodatek, rz, 0.25) end
		wiersz("Nazwa", nazwa, 3, 47, true)
	elseif a and B.szer(nazwa, 4, true) > PANEL - 20 then
		wiersz("Nazwa", a, 4, 21, true)
		wiersz("Nazwa2", b, 4, 49, true)
	else
		wiersz("Nazwa", nazwa, 4, 35, true)
	end
end
function Kf.kafel(info, w, x, y) -- rzecz na kafelku w barwie jej rzadkości
	local k = B.obraz(info, "kafel", { Position = UO(x, y), ZIndex = 2 })
	daTlo(k, w)
	if w.tajny then return B.rowny(k, { Name = "Znak", Text = "?", Px = 8, Grube = true, Position = UO(52, 46), TextColor3 = B.ZLOTO, ZIndex = 3 }) end
	if CENNE[w.rz] then skarb(k) end
	if w.war then B.obraz(k, w.war, { Position = UO(50, 46), ZIndex = 2 }) end
	B.obraz(k, w.ikona, { Position = UO(50, 44), ZIndex = 3, ImageColor3 = w.odcien or B.BIEL })
	return nil
end
function Kf.wiersze(info, x, y, krok, miejsce, opis) -- { { ikona, tekst albo wpis rzadkości, barwa } } na środku x; wszystkie wiersze tej samej wielkości
	local px = 4
	local function tekst(o) return if type(o[2]) == "table" then o[2].nazwa else o[2] end
	for _, o in opis do px = min(px, Kf.pxDo(tekst(o), miejsce - (if o[1] then 40 else 0))) end
	for i, o in opis do
		local yy, ik = y + (i - 1) * krok, if o[1] then B.rozmiar(o[1] .. "_m") + 6 else 0
		local t = tekst(o)
		local lewy = x - (ik + B.szer(t, px)) / 2
		if o[1] then B.obraz(info, o[1] .. "_m", { AnchorPoint = V2(0, 0.5), Position = UO(lewy, yy), ZIndex = 2 }) end
		local n = B.rowny(info, { Text = t, Px = px, Do = "Left", Position = UO(lewy + ik, yy), ZIndex = 2, TextColor3 = o[3] or B.BIEL })
		if t == o[2] then B.pisz(n, t) else B.barwaRz(n, o[2], 0.25) end
	end
end
return Kf
