-- Pokaz kul ROYAL ORB nad całym ekranem: „+10 kul” po zakupie i otwieranie 1–10 kul. Sam rysunek: co wypadło, mówi serwer, zanim pokaz ruszy.
-- Zwykłe kule pękają szybko jedna po drugiej, od najzwyklejszej. LEGENDARY i wyżej wychodzi na środek: kula drży, jej blask wspina się przez wszystkie słabsze barwy i dopiero wtedy pęka.
-- Cały ruch to funkcja czasu od początku (`_rysuj(u)`), więc pominięcie to po prostu przeskok na koniec. Nic tu się nie obraca ani nie migocze.
--   p = Pokaz.nowy(rodzic, f);  p:kupione(ile);  p:otworz(zwierzaki, zostalo);  p:klatka(t);  p:pomin() → true, gdy było co pominąć;  p:zamknij();  p.otwarte
--   f: { zamknieto(), otworz(ile) (z przycisków), dzwiek(co, nr) | nil }
-- Są tu też obrazki sklepu, wspólne z Robux.luau: P.obraz, P.guzik, P.daj, P.miara (tabela: AtlasSklep.luau, rysuje narzedzia/mix/ui_sklep.py).
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local ATLAS = require(Crycket:WaitForChild("AtlasSklep"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local sin, min, max, floor, clamp, pi = math.sin, math.min, math.max, math.floor, math.clamp, math.pi
local P = {}
P.__index = P

---------------------------------------------------------------- obrazki sklepu
function P.miara(nazwa) -- → szerokość, wysokość w jednostkach
	local a = ATLAS.czesci[nazwa]
	return a[4] * a[6], a[5] * a[6]
end
function P.daj(n, nazwa) -- podmienia obrazek, wymiar zostaje
	local a = ATLAS.czesci[nazwa]
	for _, x in { n, n:FindFirstChild("Cien") } do
		x.Image, x.ImageRectOffset, x.ImageRectSize, x.ResampleMode = ATLAS.obrazy[a[1]], V2(a[2], a[3]), V2(a[4], a[5]), Enum.ResamplerMode.Pixelated
	end
end
-- wl jak w ImageLabel; Razy: ile razy większy niż w spoczynku (całe liczby, żeby piksele były równe)
function P.obraz(rodzic, nazwa, wl)
	local n = B.nowy("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ScaleType = Enum.ScaleType.Fit }, rodzic)
	local w, h = P.miara(nazwa)
	n.Size = UO(w * (wl.Razy or 1), h * (wl.Razy or 1))
	for k, v in wl do if k ~= "Razy" then n[k] = v end end
	P.daj(n, nazwa)
	return n
end
function P.guzik(rodzic, nazwa, wl) -- wciska się tak samo jak każdy przycisk w grze
	local n = B.guzik(rodzic, "guzG", {})
	local w, h = P.miara(nazwa)
	n.Size = UO(w, h)
	for k, v in wl do n[k] = v end
	P.daj(n, nazwa)
	return n
end
P.ROBUX = utf8.char(0xE002) -- znak waluty z czcionki Robloxa (RobloxEmoji); Silkscreen go nie ma, więc silnik bierze go stamtąd
function P.szerCeny(tekst, px) return B.szer(tekst, px) + (if tekst:find(P.ROBUX, 1, true) then 2.2 * px else 0) end -- znak ma szerokość całego kwadratu litery
P.BARWY = {} -- [rzadkość] = barwa napisów i światła
for id, r in Katalog.RZADKOSCI do P.BARWY[id] = r.kolor end
P.BARWY.secret = RGB(255, 206, 70) -- na ekranie czerń ze złotem
local FIOLET = RGB(176, 92, 255)
local KOLEJ = {} -- barwy, przez które wspina się blask
for _, r in Katalog.RZADKOSCI do if r.nr <= 7 then KOLEJ[r.nr] = r.kolor end end -- w kuli są tylko COMMON–DIVINE i SECRET
KOLEJ[8] = P.BARWY.secret

---------------------------------------------------------------- budowa
local SZER, WYS = 960, 470 -- pole sceny w jednostkach
local POLE, KROK = 136, 148
local ISKIER, KLOCKOW = 30, 20
local SR = V2(SZER / 2, 214) -- środek wielkiej kuli
local function los(i, s) local x = sin(i * 127.1 + s * 311.7) * 43758.5453 return x - floor(x) end -- stałe „losowe” 0–1
local function wy(x) x = clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end -- szybko, potem hamuje
local function sprez(x) x = clamp(x, 0, 1) return 1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2 end -- przestrzela o ok. 8%

function P.nowy(rodzic, f)
	local s = setmetatable({ f = f, otwarte = false }, P)
	local dom = B.ramka(rodzic, { Name = "RobuxPokaz", Size = US(1, 1), Visible = false, ZIndex = 30 })
	s.dom = dom
	s.tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(14, 6, 34), BackgroundTransparency = 0.05, BorderSizePixel = 0 }, dom)
	local o = B.ramka(dom, { Name = "Scena", AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(SZER, WYS), ZIndex = 2, SelectionGroup = true })
	s.o, s.sk = o, B.nowy("UIScale", {}, o)
	-- wielka kula na środku
	s.prom = {}
	for i = 1, 3 do s.prom[i] = P.obraz(o, "promienie" .. i, { Razy = 4, Position = UO(SR.X, SR.Y), Visible = false }) end
	s.klocki = {}
	for i = 1, KLOCKOW do s.klocki[i] = B.obraz(o, "kostkaM", { Name = "Klocek" .. i, Visible = false, ZIndex = 3 }) end
	s.iskry = {}
	for i = 1, ISKIER do s.iskry[i] = B.obraz(o, "kostkaM", { Name = "Iskra" .. i, Visible = false, ZIndex = 7 }) end
	-- kula z dwóch połówek: ta sama grafika, każda pokazuje swoją część
	local a = ATLAS.czesci.kula_d
	local w, h = P.miara("kula_d")
	s.kulaW, s.kulaH = 2 * w, 2 * h
	s.polowy = {}
	for i = 1, 2 do
		local n = P.obraz(o, "kula_d", { Name = "Polowa" .. i, Visible = false, ZIndex = 6, ScaleType = Enum.ScaleType.Stretch })
		local g = floor(a[5] / 8 * 0.56) * 4 * 2 // 1 -- cięcie na pasie, równo między pikselami rysunku
		n.ImageRectOffset, n.ImageRectSize = V2(a[2], a[3] + (if i == 1 then 0 else g)), V2(a[4], if i == 1 then g else a[5] - g)
		s.polowy[i] = { n = n, h = 2 * (if i == 1 then g else a[5] - g) * a[6], y = 2 * (if i == 1 then g / 2 else (g + a[5]) / 2) * a[6] - h }
	end
	s.zwierz = P.obraz(o, "panda_d", { Name = "Zwierzak", Visible = false, ZIndex = 5 })
	s.rzadT = B.napis(o, { Name = "Rzadkosc", Px = 9, Text = "", Szer = 700, Grube = true, Position = UO(SZER / 2, 38), ZIndex = 8, Visible = false })
	s.nazwaT = B.napis(o, { Name = "Nazwa", Px = 6, Text = "", Szer = 700, Position = UO(SZER / 2, 356), ZIndex = 8, Visible = false })
	s.dochT = B.napis(o, { Name = "Dochod", Px = 5, Text = "", Szer = 600, Position = UO(SZER / 2, 392), ZIndex = 8, TextColor3 = B.ZIELEN, Visible = false })
	-- siatka
	s.pola = {}
	for i = 1, 10 do
		local n = P.obraz(o, "pole", { Name = "Pole" .. i, Visible = false, ZIndex = 2 })
		s.pola[i] = {
			n = n,
			kula = P.obraz(n, "kula_s", { Name = "Kula", Position = US(0.5, 0.5), ZIndex = 3 }),
			zw = P.obraz(n, "panda", { Name = "Zwierzak", Position = UO(68, 66), ZIndex = 3 }),
			rz = B.napis(n, { Name = "Rzadkosc", Text = "", Px = 3, Szer = 132, Position = UO(68, 15), ZIndex = 4 }),
			d = B.napis(n, { Name = "Dochod", Text = "", Px = 3, Szer = 132, Position = UO(68, 119), TextColor3 = B.ZIELEN, ZIndex = 4 }),
		}
	end
	s.tytul = B.napis(o, { Name = "Tytul", Text = "", Px = 6, Szer = 900, Grube = true, Position = UO(SZER / 2, 34), TextColor3 = B.ZLOTO, ZIndex = 8 })
	s.podT = B.napis(o, { Name = "Pod", Text = "", Px = 3, Szer = 900, Position = UO(SZER / 2, 392), TextColor3 = B.LILA, ZIndex = 8 })
	-- przyciski na koniec i pomijanie
	s.dalej = P.guzik(o, "guzZ_60", { Name = "Dalej", ZIndex = 9, Visible = false })
	s.dalejT = B.napis(s.dalej, { Name = "Napis", Text = "", Px = 4, Szer = 228, Position = US(0.5, 0.52) })
	s.gotowe = P.guzik(o, "guzG_60", { Name = "Gotowe", ZIndex = 9, Visible = false })
	s.gotoweT = B.napis(s.gotowe, { Name = "Napis", Text = "", Px = 4, Szer = 228, Position = US(0.5, 0.52) })
	B.klik(s.dalej, function() if s.ile2 and s.ile2 > 0 then s.f.otworz(s.ile2) end end)
	B.klik(s.gotowe, function() s:zamknij() end)
	s.pom = B.przycisk(dom, { Name = "Pomin", Barwa = "Z", Szer = 38, Tekst = "SKIP", Ikona = "dalej_m", AnchorPoint = V2(1, 0), Position = U2(1, -14, 0, 10), ZIndex = 9 })
	B.palec(s.pom, 190, 96)
	B.klik(s.pom, function() s:pomin() end)
	return s
end
function P:dopasuj(sk) self.sk.Scale = sk end

---------------------------------------------------------------- plan
local DUZE = 5 -- od tej rzadkości (LEGENDARY) kula wychodzi na środek
local TRWA = { [5] = 1.55, [6] = 2.1, [7] = 2.5, [8] = 3.4 } -- wielka chwila razem z powrotem do siatki
local function klasa(id) return Katalog.RZADKOSCI[Oferta.wg.PETY[id].rzadkosc].moc end
function P:_dzwiek(co, nr) if self.f.dzwiek then self.f.dzwiek(co, nr) end end

function P:otworz(zwierzaki, zostalo)
	local l = {}
	for i, z in zwierzaki do l[i] = { id = z.id, dochod = z.dochod, klasa = klasa(z.id), i = i } end
	table.sort(l, function(a, b) return if a.klasa ~= b.klasa then a.klasa < b.klasa else a.i < b.i end) -- najlepsze na koniec
	local t = if #l == 1 then 0 else 0.55
	for _, z in l do
		z.duza = z.klasa >= DUZE or #l == 1
		z.od = t
		if z.duza then
			z.laduje = if #l == 1 then 0.9 + 0.16 * z.klasa else 0.35 + 0.13 * (z.klasa - 4) + (if z.klasa == 8 then 0.55 else 0)
			z.trwa = if #l == 1 then z.laduje + 1.0 else TRWA[z.klasa] + z.laduje - 0.35
		else
			z.laduje, z.trwa = 0.24, 0.40
		end
		t += z.trwa
	end
	self.rodzaj, self.l, self.koniec = "kule", l, t
	self.zostalo, self.ile2 = zostalo, min(10, zostalo)
	self.tytul.Text = if #l == 1 then "" else "OPENING " .. #l .. " ORBS"
	local suma, naj = 0, l[#l]
	for _, z in l do suma += z.dochod end
	self.suma, self.naj = suma, naj
	for i, p in self.pola do
		local z = l[i]
		p.n.Visible = false
		if z then
			P.daj(p.zw, z.id)
			p.zw.Size = UO(P.miara(z.id))
			p.rz.Text, p.rz.TextColor3 = Katalog.RZADKOSCI[Oferta.wg.PETY[z.id].rzadkosc].nazwa, P.BARWY[Oferta.wg.PETY[z.id].rzadkosc]:Lerp(B.BIEL, 0.25)
			B.pisz(p.d, "+" .. Liczby.skrot(z.dochod) .. "/s")
		end
	end
	self:_pokaz()
end
function P:kupione(ile) -- po zakupie: kule wpadają na ekran, a jedno stuknięcie je otwiera
	self.rodzaj, self.l, self.koniec, self.ileK = "kupione", {}, 0.9, ile
	self.ile2 = min(10, ile)
	self.tytul.Text = "THANK YOU!"
	self:_pokaz()
	self:_dzwiek("kupione", ile)
end
function P:_pokaz()
	self.otwarte, self.dom.Visible, self.start, self.zagrane, self.gotowy = true, true, os.clock(), {}, false
	self.dalej.Visible, self.gotowe.Visible, self.pom.Visible = false, false, self.rodzaj == "kule"
	GuiService.SelectedObject = nil
	self:_rysuj(0)
end
function P:zamknij()
	if not self.otwarte then return end
	self.otwarte, self.dom.Visible = false, false
	GuiService.SelectedObject = nil
	self.f.zamknieto()
end
function P:pomin()
	if not self.otwarte or self.gotowy then return false end
	self.start = os.clock() - self.koniec - 0.5
	for i in self.l do self.zagrane[i], self.zagrane["l" .. i] = true, true end
	self:_rysuj(self.koniec + 0.5)
	return true
end
function P:klatka()
	if self.otwarte then self:_rysuj(os.clock() - self.start) end
end

---------------------------------------------------------------- rysowanie
local function miejsce(i, n) -- środek i-tego pola
	local wRzedzie = if n <= 5 then n else 5
	local r, k = (i - 1) // 5, (i - 1) % 5
	return SZER / 2 + (k - (wRzedzie - 1) / 2) * KROK, if n <= 5 then 214 else 142 + 148 * r
end
local function kwadrat(k) -- punkt na obwodzie kwadratu −1…1; k od 0 do 1
	local b, x = floor(k * 4) % 4, k * 4 % 1 * 2 - 1
	if b == 0 then return x, -1 elseif b == 1 then return 1, x elseif b == 2 then return -x, 1 end
	return -1, -x
end
function P:_fala(n, x, y, u, r, kolor, bok) -- kwadratowy pierścień z klocków; u 0–1
	for i, k in self.klocki do
		k.Visible = i <= n and u > 0 and u < 1
		if not k.Visible then continue end
		local a, b = kwadrat((i - 0.5) / n)
		local d = r * (0.3 + 0.7 * wy(u)) -- nie od zera, bo klocki zlepiłyby się w plamę
		local s = bok * (1 - u ^ 2)
		k.Position, k.Size, k.ImageColor3 = UO(x + a * d, y + b * d), UO(s, s), kolor
	end
end
function P:_polowki(x, y, otw, skala, znika) -- otw: jak daleko rozleciały się połówki
	for i, q in self.polowy do
		q.n.Visible = znika < 1
		q.n.Position = UO(x, y + q.y * skala + (if i == 1 then -otw else otw * 0.7))
		q.n.Size = UO(self.kulaW * skala, q.h * skala)
		q.n.ImageTransparency = znika
	end
end
function P:_wielka(z, u, n) -- u: sekundy od początku chwili
	local rz = Oferta.wg.PETY[z.id].rzadkosc
	local L, k = z.laduje, z.klasa
	local barwa = P.BARWY[rz]
	local po = u - L -- od pęknięcia
	local cicho = if k == 8 then 0.35 else 0 -- przed SECRET wszystko na chwilę gaśnie
	local lad = clamp(u / max(0.01, L - cicho), 0, 1)
	-- blask wspina się po barwach aż do prawdziwej
	local szczebel = clamp(floor(2 + lad * (k - 2) + 0.35), 2, k)
	local kolor = if po >= 0 then barwa else KOLEJ[szczebel]
	if po < 0 and self.szczebel ~= szczebel then
		self.szczebel, self.szczebelOd = szczebel, u
		self:_dzwiek("szczebel", szczebel)
	end
	local wraca = if n > 1 then clamp((u - (z.trwa - 0.28)) / 0.28, 0, 1) else 0 -- na końcu leci na swoje pole
	local ciemno = po < 0 and u > L - cicho
	for i, p in self.prom do
		local moc = if ciemno then 0 elseif po < 0 then 0.25 + 0.45 * lad else 1
		local faza = (u * (if po < 0 then 0.5 + lad else 0.8) + i / 3) % 1
		p.Visible = moc > 0 and wraca < 1
		p.ImageColor3 = if k == 8 and po >= 0 and i ~= 2 then FIOLET else kolor -- SECRET świeci dwiema barwami, żeby nie wyglądał jak LEGENDARY
		p.ImageTransparency = 1 - moc * (0.5 + 0.5 * sin(2 * pi * faza)) * (1 - wraca)
	end
	-- iskry: najpierw zbiegają się do kuli, po pęknięciu lecą na boki i opadają
	local ile = if k >= 7 then ISKIER elseif k >= 5 then 24 else 16
	for i, q in self.iskry do
		local a, r = 2 * pi * los(i, 1), 0.6 + 0.4 * los(i, 2)
		if po < 0 then
			local f = (u * 1.5 + los(i, 3)) % 1
			q.Visible = i <= ile * lad and not ciemno
			local d = 250 * r * (1 - f ^ 2) + 60
			local b = 4 + 12 * f
			q.Position, q.Size, q.ImageColor3 = UO(SR.X + math.cos(a) * d, SR.Y + sin(a) * d * 0.8), UO(b, b), kolor:Lerp(B.BIEL, 0.3 * los(i, 4))
		else
			local T = 0.75 + 0.45 * los(i, 3) + (if k == 8 then 0.8 else 0)
			local f = po / T
			q.Visible = i <= ile and f < 1
			local d = (170 + 250 * r) * wy(f)
			local b = 20 * (1 - f ^ 3)
			q.Position, q.Size = UO(SR.X + math.cos(a) * d * 1.2, SR.Y + sin(a) * d * 0.7 + 190 * f * f), UO(b, b)
			if k == 8 and f >= 1 then -- SECRET: potem złoty deszcz aż do końca
				local g = (po * (0.28 + 0.2 * los(i, 5)) + los(i, 6)) % 1
				q.Visible, q.Position, q.Size = wraca <= 0, UO(SZER * (1.3 * los(i, 7) - 0.15) + 12 * sin(po * 2 + i), -60 + 590 * g), UO(14, 14)
			end
			q.ImageColor3 = if i % 3 == 0 then B.BIEL elseif i % 3 == 1 then barwa else barwa:Lerp(B.ZLOTO, 0.5)
		end
	end
	self:_fala(KLOCKOW, SR.X, SR.Y, po / 0.5, 330, barwa:Lerp(B.BIEL, 0.35), 30)
	if k == 8 and po >= 0.5 then self:_fala(KLOCKOW, SR.X, SR.Y, (po - 0.5) / 0.6, 420, B.ZLOTO, 34) end -- druga, większa fala
	-- kula
	if po < 0 then
		local wejscie = sprez(u / 0.28)
		local nac = max(0, lad - 0.25) / 0.75
		local dr = (if ciemno then 0 else 3 + 9 * nac) * sin(u * (26 + 18 * nac)) * min(1, u / 0.2)
		local sk = max(0.05, wejscie) * (0.92 + 0.10 * nac + 0.05 * max(0, 1 - (u - (self.szczebelOd or 0)) / 0.12))
		if ciemno then sk *= 0.94 end
		self:_polowki(SR.X + dr, SR.Y, if ciemno then 0 else 5 * nac, sk, 0)
		self.zwierz.Visible, self.rzadT.Visible, self.nazwaT.Visible, self.dochT.Visible = false, false, false, false
		return
	end
	self:_polowki(SR.X, SR.Y, 560 * wy(po / 0.5), 1.05, clamp((po - 0.12) / 0.25, 0, 1))
	-- zwierzak wyskakuje, potem lekko się kołysze
	local w, h = P.miara(z.id .. "_d")
	local r = if k == 8 then 1.7 else 1.5
	local sk = r * max(0.05, sprez(po / 0.3)) * (1 + 0.02 * sin(po * 5)) * (1 - 0.72 * wraca)
	local cx, cy = SR.X, SR.Y - 16 + 6 * sin(po * 3)
	if wraca > 0 then
		local x, y = miejsce(z.nr, n)
		cx, cy = cx + (x - cx) * wraca, cy + (y - cy) * wraca
	end
	if self.zwId ~= z.id then
		self.zwId = z.id
		P.daj(self.zwierz, z.id .. "_d")
	end
	self.zwierz.Visible, self.zwierz.Position, self.zwierz.Size = true, UO(cx, cy), UO(w * sk, h * sk)
	self.rzadT.Visible, self.nazwaT.Visible, self.dochT.Visible = wraca <= 0, wraca <= 0, wraca <= 0 and po > 0.12
	self.rzadT.Text, self.rzadT.TextColor3 = Katalog.RZADKOSCI[rz].nazwa .. "!", barwa:Lerp(B.BIEL, 0.15)
	local ts = sprez(po / 0.25)
	self.rzadT.Size = UO(max(60, 700 * ts), B.WIERSZ * 9 * max(0.2, ts))
	self.nazwaT.Text = Oferta.wg.PETY[z.id].nazwa:upper()
	B.pisz(self.dochT, "+" .. Liczby.skrot(z.dochod * wy((po - 0.12) / 0.4)) .. "/s")
end
function P:_kupione(u) -- kule spadają obok siebie i podskakują
	local n = min(5, self.ileK)
	for i, p in self.prom do
		p.Visible, p.ImageColor3 = true, B.ZLOTO
		p.ImageTransparency = 1 - 0.7 * min(1, u / 0.3) * (0.5 + 0.5 * sin(2 * pi * (u * 0.4 + i / 3)))
	end
	self:_fala(KLOCKOW, SR.X, SR.Y, (u - 0.25) / 0.5, 340, B.ZLOTO, 26)
	for i, q in self.iskry do -- wolne złote iskry w górę
		local f = (u * 0.35 + los(i, 1)) % 1
		q.Visible = u > 0.2
		local b = 14 * sin(pi * f)
		q.Position, q.Size, q.ImageColor3 = UO(120 + 720 * los(i, 2) + 14 * sin(u * 2 + i), 400 - 330 * f), UO(b, b), if i % 2 == 0 then B.ZLOTO else B.BIEL
	end
	for i, p in self.pola do
		p.n.Visible = i <= n
		if i > n then continue end
		local v = u - 0.06 * i
		local x = SZER / 2 + (i - (n + 1) / 2) * 136
		local y = SR.Y - 420 * (1 - sprez(v / 0.45)) + 7 * sin(u * 2.6 + i * 0.9)
		p.n.Position, p.n.ImageTransparency = UO(x, y), 1
		p.kula.Visible, p.zw.Visible, p.rz.Visible, p.d.Visible = true, false, false, false
		local w, h = P.miara("kula_s")
		p.kula.Size, p.kula.Position = UO(w * 1.5, h * 1.5), US(0.5, 0.5)
	end
	self.zwierz.Visible, self.rzadT.Visible, self.dochT.Visible = false, false, false
	for _, q in self.polowy do q.n.Visible = false end
	self.nazwaT.Visible, self.nazwaT.Text = u > 0.3, "+" .. self.ileK .. (if self.ileK == 1 then " ROYAL ORB" else " ROYAL ORBS")
	self.nazwaT.Position = UO(SZER / 2, 344)
	self.podT.Visible, self.podT.Text = false, ""
end
function P:_przyciski(a, b) -- a: napis złotego albo nil, b: zielonego
	if self.gotowy then return end
	self.gotowy = true
	self.dalej.Visible, self.gotowe.Visible, self.pom.Visible = a ~= nil, true, false
	self.dalejT.Text, self.gotoweT.Text = a or "", b
	P.daj(self.gotowe, if a then "guzB_60" else "guzG_60") -- zielony tylko wtedy, gdy to jedyny przycisk
	self.dalej.Position, self.gotowe.Position = UO(SZER / 2 - 130, 441), UO(SZER / 2 + (if a then 130 else 0), 441)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = if a then self.dalej else self.gotowe end
end
function P:_rysuj(u)
	if self.rodzaj == "kupione" then
		self.tytul.Visible = true
		self:_kupione(u)
		if u >= self.koniec then self:_przyciski(if self.ile2 == 1 then "OPEN IT NOW" elseif self.ile2 == self.ileK then "OPEN ALL " .. self.ile2 else "OPEN " .. self.ile2, "LATER") end
		return
	end
	local l, n = self.l, #self.l
	local duza
	for i, z in l do
		z.nr = i
		if u >= z.od and u < z.od + z.trwa and z.duza then duza = z end
		-- dźwięki: raz na pęknięcie
		if u >= z.od + z.laduje and not self.zagrane[i] then
			self.zagrane[i] = true
			self:_dzwiek("peka", z.klasa)
		elseif u >= z.od and not self.zagrane["l" .. i] then
			self.zagrane["l" .. i], self.szczebel = true, nil
			self:_dzwiek(if z.duza then "laduje" else "drga", z.klasa)
		end
	end
	if n == 1 then duza = l[1] end -- jedna kula zostaje na środku do końca
	self.nazwaT.Position = UO(SZER / 2, 356)
	-- siatka
	local gora, fx = u >= self.koniec, nil
	for i, p in self.pola do
		local z = l[i]
		p.n.Visible = z ~= nil and n > 1 and (duza == nil or u < 0)
		if not p.n.Visible then continue end
		local x, y = miejsce(i, n)
		local v = u - z.od
		local otwarta = v >= (if z.duza then z.trwa else z.laduje)
		local spad = sprez((u - 0.03 * i) / 0.4)
		local drga = if v > 0 and not otwarta then 7 * sin(v * 60) else 0
		p.n.Position = UO(x + drga, y - 420 * (1 - spad))
		p.n.ImageTransparency, p.n.ImageColor3 = 0, if otwarta then P.BARWY[Oferta.wg.PETY[z.id].rzadkosc] else B.LILA
		p.kula.Visible, p.zw.Visible, p.rz.Visible, p.d.Visible = not otwarta, otwarta, otwarta, otwarta
		p.kula.Size = UO(P.miara("kula_s"))
		if otwarta then
			local w = v - (if z.duza then z.trwa else z.laduje)
			local sk = 1 + 0.35 * max(0, 1 - w / 0.16)
			local a, b = P.miara(z.id)
			local skok = if gora and z.klasa >= DUZE then 5 * math.abs(sin((u + i * 0.2) * 3)) else 0 -- najlepsze podskakują na koniec
			p.zw.Size, p.zw.Position = UO(a * sk, b * sk), UO(68, 66 - skok)
			if not z.duza and w < 0.3 then fx = { x, y, w / 0.3, P.BARWY[Oferta.wg.PETY[z.id].rzadkosc] } end
		end
	end
	self.tytul.Visible = duza == nil
	self.podT.Visible = duza == nil and gora
	if duza then
		self:_wielka(duza, u - duza.od, n)
	else
		for _, x in { self.prom, self.iskry } do for _, q in x do q.Visible = false end end
		for _, q in self.polowy do q.n.Visible = false end
		self.zwierz.Visible, self.rzadT.Visible, self.nazwaT.Visible, self.dochT.Visible = false, false, false, false
		if fx then self:_fala(12, fx[1], fx[2], fx[3], 96, fx[4]:Lerp(B.BIEL, 0.3), 18) else self:_fala(0, 0, 0, 0, 0, B.BIEL, 0) end
	end
	if gora then
		self.tytul.Text = if n == 1 then "" else n .. " NEW PETS!  <font color=\"#96F06E\">+" .. Liczby.skrot(self.suma) .. "/s</font>"
		self.tytul.RichText = true
		self.podT.Text = "FIND THEM IN YOUR BAG AND PUT THE BEST IN YOUR PEN"
		self.podT.Position = UO(SZER / 2, if n <= 5 then 330 else 384)
		self:_przyciski(if self.ile2 > 0 then (if self.ile2 == 1 then "OPEN 1 MORE" else "OPEN " .. self.ile2 .. " MORE") else nil, "DONE")
	end
end
return P
