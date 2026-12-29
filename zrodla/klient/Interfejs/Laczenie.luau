-- Widowisko łączenia zwierzaków w plecaku (Pety.luau): oba unoszą się, krążą po spirali do środka, zderzają się i wyskakuje nowy, a na końcu odlatuje na swój kafelek.
-- Cały obraz to funkcja czasu (`_rysuj(t)`), a części buduje się raz i potem tylko przestawia: najwyżej ok. 60 ruchomych naraz. Rozmach rośnie ze szczeblem wariantu i wielkości (L.szczebel): GOLD skromnie, STELLAR najmocniej.
--   l = Laczenie.nowe(rama okna, { dzwiek(co, nr), cel(zwierzak) → gdzie w oknie jest jego kafelek, koniec(zwierzak | nil) });  l.trwa: okno jest zajęte widowiskiem
--   l:start(pary)  pary: { { a, b, odA, odB } }, rzeczy z Kafle.pet i miejsca ich kafelków w oknie, od najlepszej;  l:wynik(zwierzak, ile połączeń) po odpowiedzi serwera
--   l:cofnij() po odmowie: zwierzaki wracają na miejsca;  l:szybciej() po dotknięciu;  l:stop() od razu sprząta (zamknięte okno)
-- Dopóki serwer nie odpowie, para krąży tuż przed zderzeniem. koniec() jest wołane zawsze i dokładnie raz.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local min, max, floor, sin, cos, exp, pi, clamp = math.min, math.max, math.floor, math.sin, math.cos, math.exp, math.pi, math.clamp
local L = {}
L.__index = L
L.PAR = 5 -- tyle par widać naraz przy MERGE ALL; reszta łączy się bez pokazu
local KOSTEK, PROMIENI, FAL, ORBITA = 32, 8, 3, 6
local MALY = 0.84 -- wielkość kafelka na liście zwierzaków
local CIERPLIWOSC = 6 -- tyle sekund para czeka na odpowiedź serwera, zanim wróci na miejsce
local ZESTAWY = { -- warianty, które w jednej barwie wyglądałyby blado; reszta bierze barwę wariantu i rzadkości
	rainbow = { RGB(255, 92, 92), RGB(255, 208, 72), RGB(112, 232, 112), RGB(92, 184, 255), RGB(214, 120, 255) },
	opal = { RGB(255, 170, 226), RGB(255, 248, 252), RGB(150, 236, 255), RGB(196, 255, 214), RGB(255, 222, 150) },
	obsidian = { RGB(255, 132, 48), RGB(150, 96, 190), RGB(255, 74, 60), RGB(255, 196, 92) },
	plasma = { RGB(72, 150, 255), RGB(150, 246, 255), RGB(190, 90, 255), RGB(255, 252, 244) },
	stellar = { RGB(255, 222, 96), RGB(150, 104, 255), RGB(255, 252, 244), RGB(255, 128, 220), RGB(104, 180, 255) },
}

---------------------------------------------------------------- ruch
local function czesc(t, od, trwa) return clamp((t - od) / trwa, 0, 1) end
local function lagodnie(u) return u * u * (3 - 2 * u) end
local function wyhamuj(u) return 1 - (1 - u) ^ 4 end
local function sprezyscie(u) return 1 + 2.9 * (u - 1) ^ 3 + 1.9 * (u - 1) ^ 2 end -- przestrzela i wraca
local function los(i, k) return (sin(i * 12.9898 + k * 78.233) * 43758.5453) % 1 end -- zawsze ten sam rozrzut, więc klatka zależy tylko od czasu
function L.szczebel(p) -- 0–1: ile drabiny łączenia za nim (warianty, a potem wielkości powyżej zwykłej)
	local R = Katalog.wg.ROZMIARY
	return min(1, (Katalog.wg.WARIANTY[p.wariant].nr - 1 + max(0, R[p.rozmiar].nr - R.normal.nr)) / (#Katalog.WARIANTY - 1))
end
local function barwy(p)
	if ZESTAWY[p.wariant] then return ZESTAWY[p.wariant] end
	local w, rz = Kafle.WAR[p.wariant] or B.ZLOTO, Katalog.RZADKOSCI[Wzory.rzadkoscPeta(p.id, p.wariant, p.rozmiar)]
	return { w, w:Lerp(B.BIEL, 0.55), rz.kolor, w, rz.kolor2 or B.ZLOTO }
end

---------------------------------------------------------------- budowa
local function kafelek(rodzic) -- jeden zwierzak na kafelku: przestawia się go i podmienia, bez budowania od nowa
	local r = B.ramka(rodzic, { Name = "Zwierzak", Visible = false, ZIndex = 5 })
	local tlo = B.obraz(r, "kafel", {})
	local k = { r = r, sk = B.nowy("UIScale", {}, r), tlo = tlo }
	k.war = B.obraz(tlo, "war_gold", { Position = UO(50, 46), ZIndex = 2 })
	k.ik = B.obraz(tlo, "moneta", { Position = UO(50, 44), ZIndex = 3 })
	k.kor = B.obraz(tlo, "big_m", { Position = UO(17, 13), ZIndex = 4 })
	k.biel = B.ramka(tlo, { Name = "Biel", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = US(0.94, 0.94), BackgroundColor3 = B.BIEL, ZIndex = 5 })
	return k
end
local function daj(k, w)
	k.w = w
	Kafle.tlo(k.tlo, w)
	k.war.Visible, k.kor.Visible = w.war ~= nil, w.korona ~= nil
	if w.war then B.dajObraz(k.war, w.war) end
	if w.korona then B.dajObraz(k.kor, w.korona) end
	B.dajObraz(k.ik, w.ikona, true)
	k.ik.ImageColor3 = w.odcien or B.BIEL
end
local function postaw(k, p, skala, biel, obrot, z)
	k.p, k.s = p, skala
	k.r.Visible, k.r.Position, k.r.ZIndex, k.sk.Scale = true, UO(p.X, p.Y), z or 5, skala
	k.tlo.Rotation, k.biel.BackgroundTransparency = obrot or 0, 1 - (biel or 0)
end
function L.nowe(rama, o)
	return setmetatable({ rama = rama, o = o, trwa = false, nr = 0 }, L)
end
function L:_buduj() -- przy pierwszym łączeniu; kto nie łączy, nie płaci
	local w = B.ramka(self.rama, { Name = "Laczenie", Size = US(1, 1), Visible = false, ZIndex = 5 }) -- nad treścią okna, pod krzyżykiem
	self.w = w
	self.mrok = B.ramka(w, { Name = "Mrok", Position = UO(40, 44), Size = U2(1, -80, 1, -88), BackgroundColor3 = RGB(18, 10, 44), ZIndex = 0 })
	self.scena = B.ramka(w, { Name = "Scena", Size = US(1, 1), ZIndex = 2 })
	local sc = self.scena
	self.slup = B.ramka(sc, { Name = "Slup", AnchorPoint = V2(0.5, 0.5), Visible = false })
	B.nowy("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, self.slup)
	self.promienie, self.fale, self.kostki, self.pary = {}, {}, {}, {}
	for i = 1, PROMIENI do -- jedna belka przez środek to dwa promienie; końce gasną
		local x = B.ramka(sc, { Name = "Promien" .. i, AnchorPoint = V2(0.5, 0.5), Visible = false })
		B.nowy("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, x)
		self.promienie[i] = x
	end
	for i = 1, FAL do -- kwadratowa fala z wyciętymi rogami, jak piksele
		local x = B.ramka(sc, { Name = "Fala" .. i, AnchorPoint = V2(0.5, 0.5), Visible = false, ZIndex = 2 })
		local b = {}
		for q, y in { { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } } do
			local pion = y[1] == 1
			b[q] = B.ramka(x, { AnchorPoint = if pion then V2(y[2], 0.5) else V2(0.5, y[2]), Position = if pion then US(y[2], 0.5) else US(0.5, y[2]) })
		end
		self.fale[i] = { x = x, b = b }
	end
	for i = 1, KOSTEK do self.kostki[i] = B.ramka(sc, { Name = "Kostka" .. i, AnchorPoint = V2(0.5, 0.5), Visible = false, ZIndex = 3 }) end
	self.nowy = kafelek(sc)
	self.blysk = B.ramka(w, { Name = "Blysk", Position = UO(40, 44), Size = U2(1, -80, 1, -88), BackgroundColor3 = B.BIEL, ZIndex = 3 })
	local function wiersz(nazwa, px, barwa, dokad)
		local r = B.ramka(sc, { Name = nazwa, Visible = false, ZIndex = 9 })
		return { r = r, sk = B.nowy("UIScale", {}, r), t = B.rowny(r, { Name = "Napis", Text = "", Px = px, Szer = 860, Do = dokad, TextColor3 = barwa }) }
	end
	self.coT, self.ktoT, self.zarT, self.razyT = wiersz("Co", 7, B.ZLOTO), wiersz("Kto", 4, B.BIEL), wiersz("Zarobek", 4, B.ZIELEN), wiersz("Razy", 4, B.ZLOTO)
	self.dotyk = B.nowy("TextButton", { Name = "Dotyk", Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Selectable = false, Size = US(1, 1), ZIndex = 9, SelectionImageObject = B.nowy("Frame", { BackgroundTransparency = 1 }, nil) }, w)
	self.dotyk.Activated:Connect(function() self:szybciej() end)
end
function L:_para(i)
	local x = self.pary[i] or { kafelek(self.scena), kafelek(self.scena) }
	self.pary[i] = x
	return x
end

---------------------------------------------------------------- przebieg
function L:start(pary)
	if self.trwa then self:stop() end
	if not self.w then self:_buduj() end
	self:_schowaj()
	self.trwa, self.t, self.czeka, self.tempo, self.cofa = true, 0, 0, 1, nil
	self.wyn, self.cel, self.dzw = nil, nil, {}
	self.n = min(#pary, L.PAR)
	local wielu, naj = self.n > 1, nil
	for i = 1, self.n do
		local x, z = self:_para(i), pary[i]
		for q = 1, 2 do
			daj(x[q], z[q])
			x[q].od = z[2 + q]
		end
		local p = z[1].p
		local n = Wzory.polaczony(p)
		x.po = { uid = p.uid, id = p.id, wariant = n.wariant, rozmiar = n.rozmiar, dochod = p.dochod } -- jak będzie wyglądał nowy, wiadomo z góry; zarobek poda serwer
		x.barwy, x.zmieniony = barwy(x.po), false
		naj = naj or x.po
	end
	local m = L.szczebel(naj)
	self:_kto(naj, m)
	self.stary = pary[1][1].p.dochod
	local s = 0.16 -- chwile: S początek spirali, N napięcie, Z zderzenie, P wyskok nowego, K odlot, E nowy na miejscu, X koniec iskier przy kafelku
	local c = { S = s }
	if wielu then
		c.M = s + 0.4 -- pierwsza para już połączona, każda następna 0,06 s później
		c.G = c.M + 0.06 * (self.n - 1) + 0.12 -- wszyscy ruszają do środka
		c.N = c.G + 0.34
	else
		c.N = s + 0.42 + 0.1 * m
	end
	c.Z = c.N + 0.1 + 0.1 * m
	c.P = c.Z + 0.04 + 0.05 * m
	c.K = c.P + (if wielu then 0.95 else 0.85) + 0.1 * m
	c.E = c.K + 0.26
	c.X = c.E + 0.24
	self.c = c
	self.w.Visible, self.dotyk.Visible = true, true
	self:_rysuj(0)
	self.o.dzwiek("pet_polacz", self.n)
	self.nr += 1
	local nr, przed = self.nr, os.clock()
	task.spawn(function()
		while true do
			task.wait()
			if self.nr ~= nr then return end
			local teraz = os.clock()
			local dt = min(teraz - przed, 1 / 12) -- po zacięciu gry nic nie przeskakuje
			przed = teraz
			self:_krok(dt)
		end
	end)
end
function L:_kto(p, m) -- co wyskoczy ze zderzenia
	self.m, self.barwy = m, barwy(p)
	daj(self.nowy, Kafle.pet(p, false))
	self.nowy.r.Visible = false
end
function L:wynik(p, ile)
	if not self.trwa or self.cofa or self.wyn then return end
	self.wyn = p
	self:_kto(p, L.szczebel(p))
	local d, nazwa = Kafle.dodatek(p), Katalog.wg.PETY[p.id].nazwa:upper()
	self.coT.t.Text = (if d ~= "" then d else "BIGGER") .. "!"
	self.coT.t.TextSize = 10.24 * 8 / 9 * (if B.szer(self.coT.t.Text, 7) <= 780 then 7 else 6)
	self.coT.t.TextColor3 = if p.wariant == "zwykly" then B.ZLOTO else Kafle.WAR[p.wariant]:Lerp(B.BIEL, 0.25)
	self.ktoT.t.Text = nazwa
	local razy = floor(p.dochod / max(self.stary, 1e-9) * 10 + 0.5) / 10
	self.razyT.t.Text = if ile > 1 then ile .. " MERGES" elseif razy > 1 then "x" .. razy else ""
	self.zarT.t.Text = ""
end
function L:cofnij()
	if not self.trwa or self.wyn or self.cofa then return end
	self.cofa = 0
	for _, k in self:_lecacy() do k.p0, k.s0 = k.p or k.od, k.s or MALY end
	self:_gasEfekty()
end
function L:szybciej() -- pierwsze dotknięcie przewija do końca w ułamku sekundy, drugie kończy od razu
	if not self.trwa then return end
	if self.tempo > 1 and self.wyn then return self:stop() end
	self.tempo = 6
end
function L:stop()
	self.nr += 1
	self:_oddaj()
	if self.w then self:_schowaj() end
end
function L:_oddaj()
	if not self.trwa then return end
	self.trwa = false
	self.dotyk.Visible = false
	self.o.koniec(self.wyn)
end
function L:_lecacy()
	local w = {}
	for i = 1, self.n or 0 do for q = 1, 2 do table.insert(w, self.pary[i][q]) end end
	return w
end
function L:_gasEfekty()
	for _, l in { self.promienie, self.kostki } do for _, x in l do x.Visible = false end end
	for _, f in self.fale do f.x.Visible = false end
	for _, x in { self.coT, self.ktoT, self.zarT, self.razyT } do x.r.Visible = false end
	self.slup.Visible, self.blysk.BackgroundTransparency, self.scena.Position = false, 1, UO(0, 0)
end
function L:_schowaj()
	self.w.Visible = false
	self:_gasEfekty()
	self.nowy.r.Visible = false
	for _, x in self.pary do for q = 1, 2 do x[q].r.Visible, x[q].p = false, nil end end
end
function L:_raz(co, nr) -- każdy dźwięk raz, dokładnie w swojej klatce
	if self.dzw[co .. nr] then return end
	self.dzw[co .. nr] = true
	self.o.dzwiek(co, nr)
end
function L:_krok(dt)
	if self.cofa then
		self.cofa += dt / 0.22
		local u = lagodnie(min(1, self.cofa))
		for _, k in self:_lecacy() do postaw(k, k.p0:Lerp(k.od, u), k.s0 + (MALY - k.s0) * u, 0) end
		self.mrok.BackgroundTransparency = 0.1 + 0.9 * u
		if self.cofa >= 1 then self:stop() end
		return
	end
	local c = self.c
	self.t += dt * self.tempo
	if not self.wyn and self.t > c.N then -- serwer jeszcze nie odpowiedział
		self.t = c.N
		self.czeka += dt
		if self.czeka > CIERPLIWOSC then return self:cofnij() end
	end
	if self.t >= c.K and not self.cel then self.cel = self.o.cel(self.wyn) end
	if self.t >= c.E then self:_oddaj() end
	if self.t >= c.X then return self:stop() end
	self:_rysuj(self.t)
end

---------------------------------------------------------------- jedna klatka
function L:_srodek() -- lekko nad środkiem okna, bo pod spodem stoją napisy; okno na telefonie jest niższe
	return V2(self.rama.Size.X.Offset / 2, self.rama.Size.Y.Offset / 2 - 48)
end
function L:_gdzie(i, q, t) -- gdzie w chwili t jest zwierzak q z pary i → miejsce, skala, czy z przodu
	local c, C, k = self.c, self:_srodek(), self.pary[i][q]
	local wzlot = wyhamuj(czesc(t, 0, c.S))
	local od = k.od - V2(0, 16 * wzlot)
	if t <= c.S then return od, MALY + 0.3 * wzlot, true end
	local wielu = self.n > 1
	local srodek, koniec, R, sp = C, c.N, V2(210, 118), 1.15
	if wielu then -- każda para ma własny mały środek na elipsie
		local a = 2 * pi * (i - 1) / self.n + (if self.n == 2 then 0 else -pi / 2)
		srodek, koniec, R, sp = C + V2(270 * cos(a), 34 + 104 * sin(a)), c.M + 0.06 * (i - 1), V2(96, 66), 0.9
	end
	local u = czesc(t, c.S, koniec - c.S)
	local kat = (q - 1) * pi + (if od.X < C.X then pi else 0) + 2 * pi * sp * u ^ 1.7 + 9 * self.czeka
	local r = if wielu then 1 - u ^ 1.6 else 1 - 0.74 * u ^ 1.6
	local skala = 1.14 + 0.14 * u
	if not wielu and t > c.N then -- zamach: rozsuwają się i dopiero wtedy wpadają na siebie
		local x = czesc(t, c.N, c.Z - c.N)
		r = if x < 0.55 then 0.26 + 0.2 * wyhamuj(x / 0.55) else 0.46 * (1 - ((x - 0.55) / 0.45) ^ 2)
		skala = 1.28 + 0.1 * x
	end
	local p = srodek + V2(R.X * r * cos(kat), R.Y * r * sin(kat))
	p = od:Lerp(p, lagodnie(min(1, u / 0.5)))
	if wielu and t > c.G then -- połączone wirują razem do środka
		local g = czesc(t, c.G, c.N - c.G)
		local a = 2 * pi * 0.55 * g ^ 1.5 + 9 * self.czeka
		local d, r2 = srodek - C, 1 - 0.8 * g ^ 1.5
		if t > c.N then
			local x = czesc(t, c.N, c.Z - c.N)
			r2 = if x < 0.55 then 0.2 + 0.12 * wyhamuj(x / 0.55) else 0.32 * (1 - ((x - 0.55) / 0.45) ^ 2)
		end
		local e = V2(d.X, d.Y * 2)
		p = C + V2(e.X * cos(a) - e.Y * sin(a), (e.X * sin(a) + e.Y * cos(a)) / 2) * r2
		return p, skala + 0.06 * g, i % 2 == 0
	end
	return p, skala * (1 + 0.12 * sin(kat) * lagodnie(min(1, u * 2))), sin(kat) >= 0
end
function L:_kostka(i, p, bok, barwa, prz, obrot, z)
	local x = self.kostki[i]
	x.Visible = bok >= 1 and prz < 1
	if not x.Visible then return end
	x.Position, x.Size, x.BackgroundColor3, x.BackgroundTransparency, x.Rotation, x.ZIndex = UO(p.X, p.Y), UO(bok, bok), barwa, prz, obrot or 0, z or 3
end
function L:_fala(i, p, bok, gr, barwa, prz)
	local f = self.fale[i]
	f.x.Visible = prz < 1
	if prz >= 1 then return end
	f.x.Position, f.x.Size = UO(p.X, p.Y), UO(bok, bok * 0.72)
	for q, b in f.b do
		b.Size = if q > 2 then U2(0, gr, 1, -2 * gr) else U2(1, -2 * gr, 0, gr)
		b.BackgroundColor3, b.BackgroundTransparency = barwa, prz
	end
end
function L:_rysuj(t)
	local c, m, C, bar = self.c, self.m, self:_srodek(), self.barwy
	self.mrok.BackgroundTransparency = 1 - 0.9 * lagodnie(czesc(t, 0, 0.2)) * (1 - lagodnie(czesc(t, c.K, c.E - c.K)))
	for _, x in self.kostki do x.Visible = false end
	for _, f in self.fale do f.x.Visible = false end
	if t < c.Z then self:_przed(t, c, m, C) else self:_po(t, c, m, C, bar) end
	-- drgnięcie: najmocniej w zderzeniu, lekko przy każdej parze
	local s = if t >= c.Z then (5 + 11 * m) * exp(-8 * (t - c.Z)) else 0
	if self.n > 1 then for i = 1, self.n do
		local x = t - c.M - 0.06 * (i - 1)
		if x >= 0 then s += 3 * exp(-14 * x) end
	end end
	self.scena.Position = UO(s * sin(t * 95), s * 0.8 * sin(t * 71 + 1))
end
function L:_przed(t, c, m, C) -- do zderzenia
	local wielu, nrK = self.n > 1, 0
	local slad = if wielu then 2 else 6
	for i = 1, self.n do
		local x = self.pary[i]
		local tM = if wielu then c.M + 0.06 * (i - 1) else math.huge
		if t >= tM and not x.zmieniony then -- para już jest jednym, lepszym
			x.zmieniony = true
			daj(x[1], Kafle.pet(x.po, false))
			x[2].r.Visible = false
			self:_raz("pet_para", i)
		end
		for q = 1, if x.zmieniony then 1 else 2 do
			local p, sk, przod = self:_gdzie(i, q, t)
			local biel = if wielu then 0 else 0.85 * czesc(t, c.N, c.Z - c.N) ^ 1.5
			if wielu then biel = if t < tM then 0.9 * czesc(t, tM - 0.12, 0.12) else max(1 - (t - tM) / 0.2, 0.85 * czesc(t, c.N, c.Z - c.N) ^ 1.5) end
			if x.zmieniony then sk *= 1 + 0.35 * max(0, 1 - (t - tM) / 0.18) end
			postaw(x[q], p, sk, clamp(biel, 0, 1), if t > c.N and not wielu then 7 * sin(t * 80 + q * 3) * czesc(t, c.N, 0.1) else 0, if przod then 6 else 4)
			for g = 1, slad do -- smuga: gdzie był przed chwilą
				nrK += 1
				local t2 = t - (if wielu then 0.045 else 0.026) * g
				if t2 > c.S * 0.5 then
					local p2 = self:_gdzie(i, q, t2)
					if self.czeka > 0 then p2 = C + (p2 - C) * (1 - 0.02 * g) end
					self:_kostka(nrK, p2, (if wielu then 30 else 44) * (1 - g / (slad + 1.5)), x.barwy[(g - 1) % #x.barwy + 1], 0.25 + 0.6 * g / (slad + 1), 0, 3)
				end
			end
		end
	end
	-- zbieranie: kostki światła lecą z brzegów do środka, coraz gęściej; tuż przed zderzeniem cisza
	local od = 2 * self.n * slad -- pierwsze kostki zajmuje smuga
	local ile = min(KOSTEK - od, floor(6 + 16 * m))
	for i = 1, ile do
		local trwa = 0.32
		local s = c.S + (c.N - c.S - trwa + 0.06) * (i / ile) ^ 0.7
		local u = czesc(t, s, trwa)
		if u > 0 and u < 1 then
			local a = 2.39996 * i + 0.9 * u
			local r = 1 - u ^ 1.6
			self:_kostka(od + i, C + V2(360 * r * cos(a), 200 * r * sin(a)), 8 + 10 * u, self.barwy[i % #self.barwy + 1], 0.6 * (1 - u), 0, 3)
		end
	end
end
function L:_po(t, c, m, C, bar) -- zderzenie, nowy, odlot
	local x = max(0, t - c.P) -- 0 przez całe zatrzymanie klatki
	local odlot = czesc(t, c.K, c.E - c.K)
	for _, k in self:_lecacy() do k.r.Visible = false end
	self:_raz("pet_zderzenie", floor(10 * m + 0.5))
	-- błysk
	self.blysk.BackgroundTransparency = if x == 0 then 0.64 - 0.2 * m else 1 - (0.36 + 0.2 * m) * (1 - czesc(x, 0, 0.16)) ^ 2
	-- nowy zwierzak
	local duzy = 1.65 + 0.4 * m
	local p = C + V2(0, -5 * sin(x * 5) * czesc(x, 0.3, 0.2))
	local sk = if x == 0 then 1.1 else 0.6 * duzy + 0.4 * duzy * sprezyscie(czesc(x, 0, 0.3))
	if odlot > 0 then
		local u = lagodnie(odlot)
		p = p:Lerp(self.cel or C, u) - V2(0, 46 * sin(pi * odlot))
		sk = duzy + (MALY - duzy) * u + 0.12 * sin(pi * min(1, odlot * 3)) * (1 - odlot)
	end
	if t < c.E then postaw(self.nowy, p, sk, 1 - czesc(x, 0.03, 0.26), 9 * sin(x * 24) * exp(-6 * x), 6) else self.nowy.r.Visible = false end
	-- promienie i słup światła za nim
	local jasno = (1 - odlot) * czesc(x, 0, 0.12)
	local ile = floor(3 + 5 * m + 0.5)
	for i, r in self.promienie do
		r.Visible = i <= ile and jasno > 0
		if r.Visible then
			local dl = (330 + 330 * m) * (0.35 + 0.65 * wyhamuj(czesc(x, 0, 0.4)))
			r.Position, r.Size, r.Rotation = UO(C.X, C.Y), UO(dl * (if i % 2 == 0 then 0.8 else 1), if i % 2 == 0 then 18 else 34), 180 * (i - 1) / ile + 26 * x + 12
			r.BackgroundColor3, r.BackgroundTransparency = bar[(i - 1) % #bar + 1], 1 - jasno * (0.42 + 0.2 * m)
		end
	end
	self.slup.Visible = m >= 0.5 and x < 0.7
	if self.slup.Visible then
		local u = czesc(x, 0, 0.7)
		self.slup.Position, self.slup.Size = UO(C.X, self.rama.Size.Y.Offset / 2), UO((150 + 170 * m) * (1 - 0.7 * u), self.rama.Size.Y.Offset - 88)
		self.slup.BackgroundColor3, self.slup.BackgroundTransparency = bar[2], 0.2 + 0.8 * u
	end
	-- fale: jedna, od połowy drabiny dwie, na szczycie trzy
	for i = 1, if m > 0.85 then 3 elseif m >= 0.5 then 2 else 1 do
		local u = czesc(x, 0.1 * (i - 1), 0.5)
		if u > 0 and u < 1 then self:_fala(i, C, 120 + (380 + 260 * m) * wyhamuj(u), 14 * (1 - u) + 4, bar[(i - 1) % #bar + 1], u ^ 2) end
	end
	-- konfetti: wybuch, zawis, opadanie
	local szczyt = m > 0.85
	local n = floor(14 + 12 * m)
	if x > 0 and t < c.K then
		for i = 1, n do
			local a, v, zyje = 2.39996 * i + 0.4 * los(i, 1), 130 + 190 * los(i, 2) + 90 * m, 0.55 + 0.4 * los(i, 3)
			local u = x / zyje
			if u < 1 then
				local d = 1.25 * (1 - exp(-5 * x))
				self:_kostka(i, C + V2(1.35 * v * d * cos(a), v * d * sin(a) * 0.85 - 50 * d + 300 * x * x), (12 + 12 * los(i, 4)) * (1 - u ^ 3), bar[i % #bar + 1], 0, 300 * (los(i, 5) - 0.5) * x, if i % 3 == 0 then 7 else 3)
			end
		end
	end
	if szczyt and odlot == 0 and x > 0.1 then -- na szczycie drabiny wokół nowego krążą kostki światła
		for i = 1, ORBITA do
			local a = 2 * pi * i / ORBITA + 4.2 * x
			self:_kostka(KOSTEK - ORBITA + i, p + V2(150 * cos(a), 26 + 46 * sin(a)) * wyhamuj(czesc(x, 0.1, 0.3)), 13 + 5 * sin(a), bar[(i - 1) % 2 + 1], 0, 45, if sin(a) > 0 then 8 else 4)
		end
	end
	if odlot > 0 and t < c.E then -- smuga za odlatującym
		for i = 1, 8 do
			local o = czesc(t - 0.018 * i, c.K, c.E - c.K)
			if o > 0 then self:_kostka(i, C:Lerp(self.cel, lagodnie(o)) - V2(0, 46 * sin(pi * o)), 40 * (1 - i / 9), bar[i % 2 + 1], 0.2 + 0.08 * i) end
		end
	end
	if t >= c.E and self.cel then -- na miejscu: mała fala i kilka iskier przy kafelku, okno już działa
		self:_raz("pet_laduje", floor(10 * m + 0.5))
		local u = czesc(t, c.E, c.X - c.E)
		self:_fala(1, self.cel, 90 + 60 * wyhamuj(u), 6, bar[1], u ^ 2)
		for i = 1, 8 do self:_kostka(i, self.cel + V2(cos(pi / 4 * i), 0.8 * sin(pi / 4 * i)) * (44 + 46 * wyhamuj(u)), 12 * (1 - u ^ 2), bar[i % 2 + 1], 0) end
	end
	self:_napisy(x, odlot, C, duzy)
end
function L:_napisy(x, odlot, C, duzy)
	local znika = 1 - czesc(odlot, 0, 0.35)
	local function ustaw(w, y, od, zamach, px) -- wskakuje większy i siada na miejscu
		local u = czesc(x, od, 0.2)
		w.r.Visible = u > 0 and znika > 0
		w.r.Position, w.sk.Scale = UO(px or C.X, y), max(0.01, znika * (zamach + (1 - zamach) * sprezyscie(u)))
	end
	local y = C.Y + 50 * duzy + 28
	ustaw(self.coT, y, 0.05, 1.45)
	ustaw(self.ktoT, y + 34, 0.13, 0.4)
	local p = self.wyn
	if not p then return end
	local r = self.razyT.t.Text
	local nowy = "+" .. Liczby.skrot(p.dochod) .. "/s"
	local a, b = B.szer(nowy, 4), if r ~= "" then B.szer(r, 4) + 18 else 0
	ustaw(self.zarT, y + 64, 0.16, 0.4, C.X - b / 2)
	ustaw(self.razyT, y + 64, 0.42, 1.8, C.X + (a + 18) / 2)
	if r == "" then self.razyT.r.Visible = false end
	local u = wyhamuj(czesc(x, 0.18, 0.26)) -- liczba dobiega od dawnego zarobku do nowego
	local t = if u >= 1 then nowy else "+" .. Liczby.skrot(floor(self.stary + (p.dochod - self.stary) * u)) .. "/s"
	if self.zarT.t.Text ~= t then B.pisz(self.zarT.t, t) end
end
return L
