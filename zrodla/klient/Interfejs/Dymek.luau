-- Dymek przewodnika (Two the Penguin) w samouczku i przy zdaniach „na później”: portret, dwa krótkie wiersze, pasek siły, kropki kroków i SKIP. Do tego złoty pierścień ze strzałką na przycisku, o którym właśnie mówi.
-- Co i kiedy pokazać, liczy klient/Samouczek.luau; tu jest sam rysunek i jego miejsce. Dymek stoi tam, gdzie zwykle rada, nie łapie palca (oprócz SKIP) i nie wchodzi na żaden przycisk (pilnuje tego podglad/samouczek_test.luau).
--   d = Dymek.nowy(hud);  d:mow(o);  d:podswietl(nazwa, mocno);  d:uloz(schowany);  d:klatka(t);  d.pomin: naciśnięty SKIP;  d.jest: ma coś do powiedzenia;  d.wys: jak wysoko sięga razem ze SKIP
--   o: { t1, t2 = wiersze, pasek = 0–1 albo nil (stoi zamiast drugiego wiersza), ile = napis obok paska, kropka = numer kroku albo nil (bez kropek), pomin = czy jest SKIP } (taki kształt ma wynik Samouczka); nil chowa
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local UO, U2, V2, RGB = UDim2.fromOffset, UDim2.new, Vector2.new, Color3.fromRGB
local sin, cos, pi, min, max, floor, clamp = math.sin, math.cos, math.pi, math.min, math.max, math.floor, math.clamp
local K = Enum.KeyCode
local D = {}
D.__index = D
local RAMA = "tablHero_124x24" -- ta sama czerwono-złota rama co przy bohaterach w INDEX-ie: barwy szalika Two
local SZER, WYS = B.rozmiar(RAMA)
local KROKI = #Katalog.SAMOUCZEK.kroki
local TEKST, DLUGI = 92, SZER - 92 - 18 -- lewy brzeg i szerokość wierszy; dłuższy wiersz sam się zmniejsza, więc zdania mają się tu mieścić (pilnuje tego test)
local PASEK = 264
local NAD, POD, BRZEG = 26, 14, 8 -- tyle nad ramę wystają kropki i SKIP; tyle zostaje pod nią na pierścień wokół slotu; tyle od dołu ekranu, gdy pod dymkiem nic nie stoi
local SILA = 250 -- dokąd z lewej sięga napis KICK POWER razem z pierścieniem
local LITER = 55 -- tyle liter na sekundę wypisuje się, gdy Two zaczyna mówić
local ZLOTO, JASNE = RGB(255, 200, 36), RGB(255, 246, 160)
local KOSTEK, LUK = 15, 1.42 * pi -- pierścień okrągłego przycisku: kostki po łuku, który u dołu zostawia miejsce na napis SHOOT
D.DLUGI, D.PX, D.SZER = DLUGI, 4, SZER

-- co może świecić: przycisk, z której strony stoi strzałka na dotyku i na komputerze, i o ile pierścień wystaje poza element: { lewo, góra, prawo, dół }; `kolo`: pierścień z kostek zamiast ramki;
-- `para`: strona i odstępy na telefonie, gdy slot stoi obok dymka (Hud.uloz)
local MIEJSCA = {
	trening = { function(h) return h.sloty[1].b end, "lewo", "lewo", { -4, -4, -4, -4 }, para = { "gora", { -11, -8, -8, -8 } } }, -- nad slotem stoi dymek, a na prawo następne sloty
	notes = { function(h) return h.sloty[2].b end, "prawo", "prawo", { -4, -4, -4, -4 }, para = { "gora", { -11, -8, -8, -8 } } }, -- kupiony notatnik
	sila = { function(h) return h.silaO end, "gora", "gora", { -8, 0, -18, 0 } },
	monety = { function(h) return h.monetyO end, "dol", "dol", { -8, 0, -30, 0 } },
	szczescie = { function(h) return h.fartO end, "prawo", "prawo", { 0, 0, 0, 0 } },
	strzal = { function(h) return h.strzalO end, "gora", "gora", { -8, -8, -8, -8 }, kolo = true }, -- na samej obręczy, bo tuż obok stoi ruletka
	dom = { function(h) return h.domO end, "prawo", "prawo", { 0, 0, 0, 0 } },
	ruletka = { function(h) return h.obrotO end, "gora", "gora", { -10, -10, -10, -10 } },
	plecak = { function(h) return h.plecakO end, "lewo", "prawo", { 0, 0, -4, 0 } },
	index = { function(h) return h.indexO end, "lewo", "prawo", { 0, 0, 0, 14 } }, -- razem z napisem pod ikoną
	nagrody = { function(h) return h.nagrodyO end, "dol", "prawo", { -8, -6, -12, 0 }, ciasno = true }, -- licznik następnej nagrody za gole (Bohater.luau): nad nim monety, obok INDEX albo SHOP, więc pierścień go obejmuje; na najmniejszym telefonie (hud.ciasno) bez strzałki, bo pod nim stoi siła
	okno = { function(h) return h.wOknieO end, "gora", "gora", { 0, 0, 0, 0 } }, -- przycisk w otwartym oknie plecaka; stronę strzałki daje hud.wOknieS (Interfejs/init: I.rada)
}
D.MIEJSCA = MIEJSCA
local STRZALKA = { gora = { 0.5, 0, 0, -1, 0 }, dol = { 0.5, 1, 0, 1, 180 }, lewo = { 0, 0.5, -1, 0, -90 }, prawo = { 1, 0.5, 1, 0, 90 } } -- skala x, y, kierunek od przycisku, obrót obrazka, który sam celuje w dół

---------------------------------------------------------------- budowa: raz, potem tylko się zmienia
local function plama(rodzic, x, y, w, h, barwa, z) -- zwykły prostokąt
	return B.ramka(rodzic, { Position = UO(x, y), Size = UO(w, h), BackgroundTransparency = 0, BackgroundColor3 = barwa, ZIndex = z or 1 })
end
function D.nowy(hud)
	local s = setmetatable({ hud = hud, jest = false, wys = WYS + NAD, od = -9, t = 0 }, D)
	local o = B.ramka(hud.dom, { Name = "Dymek", AnchorPoint = V2(0.5, 1), Size = UO(SZER, WYS), Visible = false, ZIndex = 5 })
	s.o = o
	plama(o, 10, 18, SZER - 20, WYS - 28, B.ATRAMENT)
	B.obraz(o, RAMA, { Name = "Rama", AnchorPoint = V2(0, 0), ZIndex = 2 })
	s.portret = B.obraz(o, "dwojka", { Name = "Portret", Position = UO(54, 50), ZIndex = 4 })
	s.w = {}
	for i = 1, 2 do
		s.w[i] = { n = B.napis(o, { Name = "Wiersz" .. i, Text = "", Px = D.PX, Szer = DLUGI, Do = "Left", Position = UO(TEKST, 14 + 26 * i), TextColor3 = if i == 1 then B.ZLOTO else B.BIEL, ZIndex = 4 }), tekst = "", od = -9 }
	end
	-- pasek siły w miejscu drugiego wiersza
	local p = B.ramka(o, { Name = "Sila", Position = UO(TEKST, 56), Size = UO(DLUGI, 20), Visible = false, ZIndex = 4 })
	plama(p, 0, 0, PASEK, 20, RGB(120, 100, 190))
	plama(p, 4, 4, PASEK - 8, 12, RGB(20, 14, 46), 2)
	s.pelne = plama(p, 4, 4, 0, 12, ZLOTO, 3)
	B.ramka(s.pelne, { Size = U2(1, 0, 0, 4), BackgroundTransparency = 0, BackgroundColor3 = RGB(255, 240, 104) })
	s.ile = B.napis(p, { Name = "Ile", Text = "", Px = D.PX, Szer = DLUGI - PASEK - 10, Do = "Left", Position = UO(PASEK + 10, 12), ZIndex = 3 })
	s.paskiO = p
	-- nad ramą: z lewej ile kroków już za graczem, z prawej SKIP
	s.kropki = {}
	for i = 1, KROKI do
		local k = plama(o, 12 + 20 * (i - 1), -18, 16, 16, B.ATRAMENT, 4)
		k.Name = "Krok" .. i
		s.kropki[i] = plama(k, 4, 4, 8, 8, B.BIEL)
	end
	local g = B.guzik(o, "dalej_m", { Name = "Pomin", Position = UO(SZER - 28, -12), ZIndex = 6 })
	B.napis(g, { Name = "Napis", Text = "SKIP", Px = 3, Do = "Right", Position = UO(-4, 12), TextColor3 = B.LILA })
	B.palec(g, 124, 72).Position = U2(0.5, -36, 0.5, 0) -- także na napisie
	s.klawisz = B.obraz(g, "klawisz", { Name = "Klawisz", Position = UO(-72, 10), Visible = false }) -- tylko pad: strzałka w lewo; myszą i palcem się klika
	for i, w in { 14, 10, 6, 2 } do plama(s.klawisz, 19 - 2 * i, 12 - w / 2, 2, w, B.ATRAMENT) end
	s.guz = g
	s.kon = B.kontekst("Samouczek", 2100)
	s.pomin = B.akcja(s.kon, "Pomin", { K.DPadLeft }, g)
	-- pierścień: cztery złote belki na ciemnych, rogi puste jak w pikselach, albo kostki po łuku; dziecko tego przycisku, na którym świeci
	local r = B.ramka(nil, { Name = "Pierscien", ZIndex = 3 }) -- nad ikoną, ale pod znaczkiem klawisza, bo o nim właśnie mówi Two
	s.ring, s.belki, s.kostki = r, {}, {}
	for z = 1, 2 do
		local barwa = if z == 1 then B.ATRAMENT else ZLOTO
		for i = 1, 4 do s.belki[4 * (z - 1) + i] = B.ramka(r, { Name = "Belka", BackgroundTransparency = 0, BackgroundColor3 = barwa, ZIndex = z }) end
		for i = 1, KOSTEK do s.kostki[KOSTEK * (z - 1) + i] = B.ramka(r, { Name = "Kostka", AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = barwa, ZIndex = z }) end
	end
	s.strz = B.obraz(r, "strzalka", { Name = "Strzalka", ZIndex = 3 })
	return s
end

---------------------------------------------------------------- co mówi
function D:mow(o)
	local jest = o ~= nil
	if jest ~= self.jest then
		if jest then
			for _, w in self.w do w.tekst, w.n.Text = "", "" end -- nowe zdanie wypisuje się od zera także wtedy, gdy jest takie samo jak poprzednie, a po dawnym nie zostaje drugi wiersz
			B.podskok(self.o, 0.9)
		end
		self.jest = jest
		self.hud:uloz()
	end
	if not jest then return self:_czynny() end
	for i, w in self.w do
		local tekst = (if i == 1 then o.t1 else o.t2) or ""
		if tekst ~= w.tekst then
			w.tekst, w.n.Text = tekst, tekst
			w.od = self.t + (if i == 2 and self.w[1].od == self.t then #self.w[1].tekst / LITER else 0) -- drugi wiersz zaraz po pierwszym
			w.n.MaxVisibleGraphemes = 0
			self.od = self.t
		end
	end
	local x = o.pasek
	self.w[2].n.Visible, self.paskiO.Visible = x == nil, x ~= nil
	if x and (x ~= self.x or o.ile ~= self.ile.Text) then
		self.x, self.ile.Text = x, o.ile or ""
		self.pelne.Size = UO(4 * floor((PASEK - 8) / 4 * clamp(x, 0, 1) + 0.5), 12)
	end
	local nr = o.kropka
	if nr ~= self.nr then
		self.nr = nr
		for i, k in self.kropki do
			k.Parent.Visible = nr ~= nil
			k.BackgroundColor3 = if i < (nr or 0) then ZLOTO elseif i == nr then B.BIEL else RGB(98, 84, 150)
		end
	end
	self.guz.Visible = o.pomin == true
	self.klawisz.Visible = self.hud.pad == true
	self:_czynny()
end
function D:_czynny() self.kon.Enabled = self.jest and self.guz.Visible and self.o.Visible and self.hud.dom.Visible end
-- miejsce: na placu nad slotami (hud.dol) albo obok nich (hud.para: środek dymka), na boisku nad samym brzegiem. schowany: na niskim ekranie zielony przycisk („OPEN BOOT SHOP”) staje w jego miejscu, bo obu naraz się nie zmieści
function D:uloz(schowany)
	local h = self.hud
	local boisko = h.gdzie == "boisko"
	local x = if boisko then min(h.miejsce / 2, h.miejsce + h.obrotO.Position.X.Offset - 88 - 12 - SZER / 2) else h.para or max(h.miejsce / 2, SILA + SZER / 2) -- na najmniejszym telefonie odsuwa się od ruletki, a na placu od siły
	self.y = if boisko or h.para then BRZEG else h.dol + POD
	self.o.Position = U2(0, floor(x), 1, -self.y)
	self.o.Visible = self.jest and not schowany
	self:_czynny()
end

---------------------------------------------------------------- co świeci
function D:podswietl(nazwa, mocno) -- nil gasi; mocno: gracz stoi i nie wie, co dalej, więc wszystko robi się większe
	self.mocno = mocno == true
	if nazwa == self.nazwa and (nazwa ~= "okno" or self.ring.Parent == self.hud.wOknieO) then return end
	self.nazwa = nazwa
	local m = MIEJSCA[nazwa or ""]
	if not m then
		self.ring.Parent = nil
		return
	end
	self.odR = self.t
	for _, b in self.belki do b.Visible = not m.kolo end
	for _, k in self.kostki do k.Visible = m.kolo == true end
	self.ring.Parent = m[1](self.hud)
end
function D:_pierscien(t)
	local m = MIEJSCA[self.nazwa or ""]
	if not m then return end
	local start = max(0, 1 - (t - self.odR) / 0.3) -- nadlatuje z daleka i zaciska się na przycisku
	local fala = 0.5 + 0.5 * sin(t * (if self.mocno then 9 else 6))
	local gr = if self.mocno then 8 else 4 -- grubość złota
	local o = (if self.mocno then 6 else 4) + 4 * fala + 60 * start * start
	local para = if self.hud.para then m.para else nil
	local w = if para then para[2] else m[4]
	self.ring.Position, self.ring.Size = UO(-w[1] - o, -w[2] - o), U2(1, w[1] + w[3] + 2 * o, 1, w[2] + w[4] + 2 * o)
	local barwa = ZLOTO:Lerp(JASNE, fala)
	if m.kolo then
		for i = 1, KOSTEK do
			local a = (i - (KOSTEK + 1) / 2) / (KOSTEK - 1) * LUK -- 0 = u góry
			local p = UDim2.fromScale(0.5 + 0.5 * sin(a), 0.5 - 0.5 * cos(a))
			local bok = gr + 8 + (if (i + floor(t * 6)) % 3 == 0 then 4 else 0) -- większe kostki biegną dookoła
			local c, z = self.kostki[i], self.kostki[KOSTEK + i]
			c.Position, c.Size = p, UO(bok + 8, bok + 8)
			z.Position, z.Size, z.BackgroundColor3 = p, UO(bok, bok), barwa
		end
	else
		for z = 0, 1 do
			local q = if z == 0 then 4 else 0 -- ciemny obrys wystaje o piksel z każdej strony
			local b, g = self.belki, gr + 2 * q
			b[4 * z + 1].Position, b[4 * z + 1].Size = U2(0, -q, 0, -gr - q), U2(1, 2 * q, 0, g)
			b[4 * z + 2].Position, b[4 * z + 2].Size = U2(0, -q, 1, -q), U2(1, 2 * q, 0, g)
			b[4 * z + 3].Position, b[4 * z + 3].Size = U2(0, -gr - q, 0, -q), U2(0, g, 1, 2 * q)
			b[4 * z + 4].Position, b[4 * z + 4].Size = U2(1, -q, 0, -q), U2(0, g, 1, 2 * q)
		end
		for i = 5, 8 do self.belki[i].BackgroundColor3 = barwa end
	end
	local s = STRZALKA[if self.nazwa == "okno" then self.hud.wOknieS elseif para then para[1] elseif self.hud.dotyk then m[2] else m[3]]
	local ile = if self.mocno then 3 else 2 -- cała wielokrotność rysunku 14 × 12
	local d = gr + (if m.kolo then 16 else 10) + 12 * ile + 8 * fala
	self.strz.Visible = not (m.ciasno and self.hud.ciasno)
	self.strz.Size, self.strz.Rotation = UO(28 * ile, 24 * ile), s[5]
	self.strz.Position = U2(s[1], s[3] * d, s[2], s[4] * d)
end

---------------------------------------------------------------- jedna klatka
function D:klatka(t)
	self.t = t
	self:_pierscien(t)
	if not self.o.Visible then return end
	local mowi = false
	for _, w in self.w do
		local n, ile = #w.tekst, floor((t - w.od) * LITER)
		if ile < n then
			mowi = true
			w.n.MaxVisibleGraphemes = max(0, ile)
		elseif w.n.MaxVisibleGraphemes ~= -1 then
			w.n.MaxVisibleGraphemes = -1
		end
	end
	local e = t - self.od -- portret podskakuje, gdy zaczyna mówić, i kiwa się, dopóki litery biegną
	self.portret.Position = UO(54, 50 - 10 * max(0, sin(math.pi * min(1, e / 0.28))) * (if e < 0.28 then 1 else 0) - (if mowi then 2 + 2 * sin(t * 30) else 0))
end
return D
