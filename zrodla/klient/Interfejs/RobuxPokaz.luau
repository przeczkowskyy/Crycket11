-- Pokaz kul ROYAL ORB nad całym ekranem: „+10 kul” po zakupie i otwieranie 1–10 kul. Sam rysunek: co wypadło, mówi serwer, zanim pokaz ruszy.
-- Kule otwierają się w scenie 3D (KulaKrola.luau, dół tego pliku); opisany niżej płaski rysunek jest zapasem, gdy sceny nie da się zbudować.
-- Zwykłe kule pękają szybko jedna po drugiej, od najzwyklejszej. LEGENDARY i wyżej wychodzi na środek: kula drży, jej blask wspina się przez wszystkie słabsze barwy i dopiero wtedy pęka.
-- Cały ruch to funkcja czasu od początku (`_rysuj(u)`), więc pominięcie to po prostu przeskok na koniec. Nic tu się nie obraca ani nie migocze.
--   p = Pokaz.nowy(rodzic, f);  p:kupione(ile);  p:otworz(zwierzaki, zostalo);  p:klatka(t);  p:pomin() → true, gdy było co pominąć;  p:zamknij();  p.otwarte
--   f: { zamknieto(), otworz(ile) (z przycisków), dzwiek(co, nr) | nil }
-- Są tu też obrazki sklepu, wspólne z Robux.luau i RobuxStrony.luau: P.obraz, P.guzik, P.daj, P.miara (tabele: AtlasSklep.luau i AtlasSklep2.luau, rysują je narzedzia/mix/ui_sklep.py i ui_sklep2.py).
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
local ATLAS2 = require(Crycket:WaitForChild("AtlasSklep2"))
local function czesc(nazwa) -- → wpis, obrazek
	for _, a in { ATLAS, ATLAS2 } do
		local c = a.czesci[nazwa]
		if c then return c, a.obrazy[c[1]] end
	end
	error("sklep: nie ma obrazka „" .. tostring(nazwa) .. "”", 3)
end
function P.miara(nazwa) -- → szerokość, wysokość w jednostkach
	local a = czesc(nazwa)
	return a[4] * a[6], a[5] * a[6]
end
function P.daj(n, nazwa) -- podmienia obrazek, wymiar zostaje
	local a, obrazek = czesc(nazwa)
	for _, x in { n, n:FindFirstChild("Cien") } do
		x.Image, x.ImageRectOffset, x.ImageRectSize, x.ResampleMode = obrazek, V2(a[2], a[3]), V2(a[4], a[5]), Enum.ResamplerMode.Pixelated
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
-- Kule otwierają się w prawdziwej scenie 3D: klient/KulaKrola.luau (sala tronowa nad chmurami). Ten plik daje jej napisy, przyciski i kamerę, a po wszystkim oddaje kamerę
-- dokładnie tam, gdzie była. Płaski rysunek (`_rysuj`) zostaje na wypadek, gdyby sceny nie dało się zbudować: brak modułu, błąd albo siatki niegotowe po CZEKA sekundach.
local Players = game:GetService("Players")
local SZER, WYS = 960, 470 -- pole sceny w jednostkach
local CZEKA = 3
local POLE, KROK = 136, 148
local ISKIER, KLOCKOW = 30, 20
local SR = V2(SZER / 2, 214) -- środek wielkiej kuli
local function los(i, s) local x = sin(i * 127.1 + s * 311.7) * 43758.5453 return x - floor(x) end -- stałe „losowe” 0–1
local function wy(x) x = clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end -- szybko, potem hamuje
local function sprez(x) x = clamp(x, 0, 1) return 1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2 end -- przestrzela o ok. 8%
local function nowe(ile, suma) -- „10 NEW PETS! +4.5M/s”: liczba zielona, litera skrótu złota jak cały tytuł (w tej czcionce zielone B wygląda prawie jak 8)
	local liczba, skrot = Liczby.skrot(suma):match("^(.-)(%a*)$")
	return ile .. " NEW PETS!  <font color=\"#96F06E\">+" .. liczba .. "</font>" .. skrot .. "<font color=\"#96F06E\">/s</font>"
end

local modul -- KulaKrola: nil = jeszcze się wczytuje, false = nie ma jej albo zawiodła
local function wczytaj() -- raz, w tle, przy pierwszym otwarciu sklepu: zanim gracz coś kupi i kliknie, sala jest gotowa
	if modul ~= nil then return end
	local gra = script.Parent.Parent
	local m = gra and gra:FindFirstChild("KulaKrola")
	local ok, x = pcall(function() return if m then require(m) else false end)
	if not ok then warn("ROYAL ORB: bez sceny 3D: " .. tostring(x)) end
	modul = ok and x
	if modul then modul.przygotuj() end
end

function P.nowy(rodzic, f)
	local s = setmetatable({ f = f, otwarte = false }, P)
	s.rodzic = rodzic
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
	s.tytul = B.napis(o, { Name = "Tytul", Text = "", Px = 6, Szer = 900, Position = UO(SZER / 2, 34), TextColor3 = B.ZLOTO, ZIndex = 8 })
	s.podT = B.napis(o, { Name = "Pod", Text = "", Px = 3, Szer = 900, Position = UO(SZER / 2, 392), TextColor3 = B.LILA, ZIndex = 8 })
	-- przyciski na koniec i pomijanie
	s.dalej = P.guzik(o, "guzZ_60", { Name = "Dalej", ZIndex = 9, Visible = false })
	s.dalejT = B.napis(s.dalej, { Name = "Napis", Text = "", Px = 4, Szer = 228, Position = US(0.5, 0.52) })
	s.gotowe = P.guzik(o, "guzG_60", { Name = "Gotowe", ZIndex = 9, Visible = false })
	s.gotoweT = B.napis(s.gotowe, { Name = "Napis", Text = "", Px = 4, Szer = 228, Position = US(0.5, 0.52) })
	for _, n in { s.dalej, s.gotowe } do B.palec(n, 252, 84) end
	B.klik(s.dalej, function() if s.ile2 and s.ile2 > 0 then s.f.otworz(s.ile2) end end)
	B.klik(s.gotowe, function() s:zamknij() end)
	-- tylko w scenie 3D: tabliczka pod nazwą (schodkowe końce), ile kul jeszcze zostało, zarobek nad każdym zwierzakiem
	s.tab = {}
	for i, q in { { 0, 100, 1 }, { 16, 76, 1 }, { 32, 44, 1 }, { -16, 4, 2 }, { -16, 4, 2 } } do
		s.tab[i] = { n = B.ramka(o, { Name = "Tabliczka" .. i, AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = if q[3] == 1 then 0.3 else 0, BackgroundColor3 = B.ATRAMENT, Visible = false, ZIndex = if q[3] == 1 then 6 else 7 }), szer = q[1], wys = q[2] }
	end
	s.ileO = B.ramka(dom, { Name = "IleKul", Position = UO(14, 10), Size = UO(150, 56), Visible = false, ZIndex = 9 })
	P.obraz(s.ileO, "kula_m", { Name = "Kula", Position = UO(28, 28) })
	s.ileT = B.napis(s.ileO, { Name = "Napis", Text = "", Px = 4, Szer = 90, Do = "Left", Position = UO(60, 30) })
	s.etyk = {}
	local swiat = rodzic.Parent and rodzic.Parent:FindFirstChild("Swiat") -- warstwa w układzie kamery
	s.swiat = swiat
	for i = 1, if swiat then 10 else 0 do s.etyk[i] = B.napis(swiat, { Name = "ZarobekKuli" .. i, Text = "", Px = 3, TextColor3 = B.ZIELEN, Visible = false, ZIndex = 3 }) end
	task.spawn(wczytaj)
	s.pom = B.przycisk(dom, { Name = "Pomin", Barwa = "Z", Szer = 38, Tekst = "SKIP", Ikona = "dalej_m", AnchorPoint = V2(1, 0), Position = U2(1, -14, 0, 10), ZIndex = 9 })
	B.palec(s.pom, 190, 96)
	B.klik(s.pom, function() s:pomin() end)
	return s
end
function P:dopasuj(sk)
	self.sk.Scale = sk
	if self.w3d then self.o.Size = US(1 / sk, 1 / sk) end
end

---------------------------------------------------------------- plan
local DUZE = 5 -- od tej rzadkości (LEGENDARY) kula wychodzi na środek
local TRWA = { [5] = 1.55, [6] = 2.1, [7] = 2.5, [8] = 3.4 } -- wielka chwila razem z powrotem do siatki
local function klasa(id) return Katalog.RZADKOSCI[Oferta.wg.PETY[id].rzadkosc].moc end
-- Scena 3D ma własne dźwięki, kk_… (spis: KulaKrolaCzas.luau; „kk_stop”: scena zeszła z ekranu, więc ucisz to, co jeszcze gra). Kto umie je zagrać, zwraca true.
-- Dopóki nikt nie umie, grają podobne z rysunku, żeby sala nie była niema.
local PODOBNE = { kk_staje = "drga", kk_kula = "laduje", kk_serce = "szczebel", kk_kwiat = "peka", kk_tron = "laduje", kk_peka = "peka", kk_peka_duza = "peka" }
function P:_dzwiek(co, nr)
	local gra = self.f.dzwiek
	if not gra or gra(co, nr) or not PODOBNE[co] then return end
	gra(PODOBNE[co], if co == "kk_serce" then nr + 2 else nr) -- serce: numer uderzenia → szczebel rzadkości
end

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
	self.wynik, self.rodzaj = zwierzaki, if modul == false then "kule" else "czeka"
	if modul and not self.k and not modul.gotowe() and not modul.buduje() then task.spawn(modul.przygotuj) end -- poprzednia próba się nie udała
	self:_pokaz()
	self:_gotowa()
end
function P:kupione(ile) -- po zakupie: kule wpadają na ekran, a jedno stuknięcie je otwiera
	self:_koniec3d()
	self.rodzaj, self.l, self.koniec, self.ileK = "kupione", {}, 0.9, ile
	self.ile2 = min(10, ile)
	self.tytul.Text = "THANK YOU!"
	self:_pokaz()
	self:_dzwiek("kupione", ile)
end
function P:_pokaz()
	self.otwarte, self.dom.Visible, self.start, self.zagrane, self.gotowy = true, true, os.clock(), {}, false
	self.dalej.Visible, self.gotowe.Visible, self.pom.Visible = false, false, self.rodzaj ~= "kupione"
	GuiService.SelectedObject = nil
	if not self.k then self:_rysuj(0) end -- OPEN MORE: poprzednia scena stoi, aż następna będzie gotowa
end
function P:zamknij()
	if not self.otwarte then return end
	self:_koniec3d()
	self.otwarte, self.dom.Visible = false, false
	GuiService.SelectedObject = nil
	self.f.zamknieto()
end
function P:pomin()
	if not self.otwarte or self.gotowy then return false end
	if self.k then
		local ok, blad = pcall(self.k.przyspiesz, self.k)
		if ok then self:_klatka3d(os.clock()) else self:_awaria(blad) end
		return true
	end
	if self.rodzaj == "czeka" then self.rodzaj = "kule" end -- kto nie czeka na scenę, od razu widzi wynik
	self.start = os.clock() - self.koniec - 0.5
	for i in self.l do self.zagrane[i], self.zagrane["l" .. i] = true, true end
	self:_rysuj(self.koniec + 0.5)
	return true
end
function P:klatka()
	if not self.otwarte then return end
	if self.rodzaj == "czeka" then self:_gotowa() end
	if self.k then self:_klatka3d(os.clock()) else self:_rysuj(os.clock() - self.start) end
end

---------------------------------------------------------------- scena 3D: kto rusza kamerą, napisami i przyciskami
function P:_gotowa() -- zaczyna scenę, gdy tylko może; gdy nie może wcale, zostaje rysunek
	if self.rodzaj ~= "czeka" then return end
	if modul and (self.k or modul.gotowe()) then
		self:_usunScene()
		local ok, k = pcall(modul.graj, {
			zwierzaki = self.wynik, zostalo = self.zostalo,
			napis = function(co, d) self:_napis3d(co, d) end,
			dzwiek = function(co, nr) self:_dzwiek(co, nr) end,
		})
		if not ok then return self:_awaria(k) end
		self.rodzaj, self.k, self.t3, self.wyp, self.grupa, self.etykSk = "sala", k, os.clock(), nil, nil, {}
		self:_widok3d(true)
		self:_napis3d("zostalo", { ile = #self.l })
		self:_klatka3d(self.t3)
	elseif modul == false or os.clock() - self.start > CZEKA or modul and not modul.buduje() then
		self.rodzaj, self.start = "kule", os.clock()
	end
end
function P:_awaria(blad) -- scena zawiodła: gracz i tak widzi, co wypadło, a następne kule otwierają się już w rysunku
	warn("ROYAL ORB: scena 3D przerwana: " .. tostring(blad))
	modul = false
	local trwala = self.k ~= nil
	self:_koniec3d()
	self.rodzaj = "kule"
	self:_pokaz()
	if trwala then self:pomin() end
end
function P:_usunScene()
	if not self.k then return end
	local ok, blad = pcall(self.k.usun, self.k)
	if not ok then warn("ROYAL ORB: " .. tostring(blad)) end
	self.k = nil
	self:_dzwiek("kk_stop")
end
function P:_koniec3d()
	self:_usunScene()
	self:_widok3d(false)
	self:_oddajKamere()
end
function P:_widok3d(tak)
	if (self.w3d or false) == tak then return end
	self.w3d = tak
	local okno = self.rodzic:FindFirstChild("Robux") -- okno sklepu zasłaniałoby salę
	if okno and (if tak then okno.Visible else self.schowane) then okno.Visible, self.schowane = not tak, tak end
	self.o.Size = if tak then US(1 / self.sk.Scale, 1 / self.sk.Scale) else UO(SZER, WYS) -- w 3D napisy trzymają się brzegów ekranu
	self.tlo.BackgroundTransparency = 0.05
	self.ileO.Visible, self.tytul.Visible, self.podT.Visible = false, false, false
	for _, x in { self.prom, self.klocki, self.iskry, self.etyk } do for _, q in x do q.Visible = false end end
	for _, x in { self.polowy, self.tab, self.pola } do for _, q in x do q.n.Visible = false end end
	for _, x in { self.zwierz, self.rzadT, self.nazwaT, self.dochT } do x.Visible = false end
	-- `_wielka` ustawia rzadkość sama, a miejsca napisów wracają tu
	self.rzadT.Position, self.tytul.Position = UO(SZER / 2, 38), UO(SZER / 2, 34) -- w 3D: `_napisy3d`
	self.nazwaT.Position = if tak then U2(0.5, 0, 1, -140) else UO(SZER / 2, 356)
	self.dochT.Position = if tak then U2(0.5, 0, 1, -101) else UO(SZER / 2, 392)
	if tak then self.podT.Position = U2(0.5, 0, 1, -92) end
end
local function zapamietaj(kam) -- miejsce kamery względem tego, na co patrzy: świat gry potrafi się w tym czasie przesunąć
	local cel = kam.CameraSubject
	return { typ = kam.CameraType, cel = cel, cf = kam.CFrame, fokus = kam.Focus, fov = kam.FieldOfView, p = if cel and cel:IsA("BasePart") then cel.Position else nil }
end
function P:_kamera()
	local kam = workspace.CurrentCamera
	if not self.kam or kam.CameraType ~= Enum.CameraType.Scriptable then -- pierwsza klatka albo gra właśnie postawiła kamerę na nowo: tam wrócimy
		self.kam = zapamietaj(kam)
		kam.CameraType = Enum.CameraType.Scriptable
	end
	local cf, fov = self.k:kamera()
	kam.CFrame, kam.FieldOfView, kam.Focus = cf, fov, cf * CFrame.new(0, 0, -20)
end
function P:_oddajKamere()
	local w, kam = self.kam, workspace.CurrentCamera
	if not w then return end
	self.kam = nil
	if kam.CameraType ~= Enum.CameraType.Scriptable then return end -- gra już ją przejęła
	local d = if w.p then w.cel.Position - w.p else Vector3.zero
	kam.CFrame, kam.Focus, kam.FieldOfView = w.cf + d, w.fokus + d, w.fov
	local g = Players.LocalPlayer
	if w.typ == Enum.CameraType.Custom and w.p and g then -- kamera Robloxa ma przejąć tę samą odległość (jak Kamera.postaw)
		local a, b = g.CameraMinZoomDistance, g.CameraMaxZoomDistance
		if b - a > 0.1 then
			local dal = clamp((w.cf.Position - w.p).Magnitude, a, b)
			g.CameraMinZoomDistance, g.CameraMaxZoomDistance = dal, dal
			task.delay(0.4, function()
				if math.abs(g.CameraMaxZoomDistance - dal) < 0.01 and math.abs(g.CameraMinZoomDistance - dal) < 0.01 then g.CameraMinZoomDistance, g.CameraMaxZoomDistance = a, b end
			end)
		end
	end
	kam.CameraSubject, kam.CameraType = w.cel, w.typ
end
function P:_napis3d(co, d) -- co mówi scena (lista w KulaKrola.luau)
	if co == "wypadl" then
		self.wyp = d
		local rz = Oferta.wg.PETY[d.id].rzadkosc
		self.rzadT.Text, self.rzadT.TextColor3 = Katalog.RZADKOSCI[rz].nazwa .. "!", P.BARWY[rz]:Lerp(B.BIEL, 0.15)
		self.nazwaT.Text = Oferta.wg.PETY[d.id].nazwa:upper()
		for i = 4, 5 do self.tab[i].n.BackgroundColor3 = P.BARWY[rz] end
		self.tabS = max(B.szer(self.nazwaT.Text, 6), 260) + 56
	elseif co == "schowaj" then
		self.wyp = nil
	elseif co == "grupa" then
		self.grupa = d
		self.tytul.RichText, self.tytul.Text = true, nowe(#self.l, d.suma)
		self.podT.Text = "FIND THEM IN YOUR BAG AND PUT THE BEST IN YOUR PEN"
	elseif co == "zostalo" then
		local ile = d.ile + self.zostalo
		self.ileO.Visible, self.ileT.Text = ile > 0, "x" .. ile
		if ile > 0 then B.podskok(self.ileT, 1.25) end
	end
end
function P:_napisy3d()
	local k, w = self.k, self.wyp
	local kam = workspace.CurrentCamera
	local sk = B.skala(kam.ViewportSize)
	self.tlo.BackgroundTransparency = max(0.05, min(1, k.t / 0.25)) -- noc wyłania się z ciemnego tła
	-- rzadkość i tytuł stoją na samej górze ekranu, na wysokości ikon Robloxa: niżej zasłaniałyby koronę na głowie zwierzaka
	local gora, j = if self.swiat then self.dom.AbsolutePosition.Y - self.swiat.AbsolutePosition.Y else 0, sk * self.sk.Scale
	local y = max(gora * 0.62 / j, 42) - gora / j
	self.rzadT.Position, self.tytul.Position = U2(0.5, 0, 0, y), U2(0.5, 0, 0, y)
	local po = if w then k.t - w.t else -1
	self.rzadT.Visible, self.nazwaT.Visible, self.dochT.Visible = w ~= nil, po > 0.09, po > 0.12 -- nazwa dopiero, gdy tabliczka jest od niej szersza
	for i, q in self.tab do
		q.n.Visible = w ~= nil
		if not w then continue end
		local szer = self.tabS * wy(po / 0.22)
		q.n.Size = UO(max(0, szer + q.szer), q.wys)
		q.n.Position = U2(0.5, 0, 1, -122 + (if i == 4 then -52 elseif i == 5 then 52 else 0))
	end
	if w then
		local ts = sprez(po / 0.25)
		self.rzadT.Size = UO(max(60, 700 * ts), B.WIERSZ * 9 * max(0.2, ts))
		B.pisz(self.dochT, "+" .. Liczby.skrot(w.dochod * wy((po - 0.12) / 0.4)) .. "/s")
	end
	self.tytul.Visible, self.podT.Visible = self.grupa ~= nil, self.grupa ~= nil and self.gotowy -- rada dopiero, gdy kamera stanie
	-- zarobek nad głowami: ten, kto wylądował, pokazuje swój; gdy na środku stoi ktoś rzadki, liczby ustępują mu miejsca
	for _, n in self.etyk do n.Visible = false end
	for _, e in if w then {} else k:etykiety() do
		local n = self.etyk[e.i]
		if not n then continue end
		local p = kam:WorldToViewportPoint(e.p)
		if p.Z <= 0 then continue end
		if self.etykSk[e.i] ~= sk then
			self.etykSk[e.i] = sk
			B.pisz(n, "+" .. Liczby.skrot(e.dochod) .. "/s")
			B.pismo(n, 3 * sk)
		end
		n.Visible, n.Position = true, UO(p.X, p.Y - 14 * sk * sprez(e.od / 0.25))
	end
end
function P:_klatka3d(t)
	local dt = clamp(t - self.t3, 0, 0.1)
	self.t3 = t
	local ok, koniec = pcall(self.k.ustaw, self.k, dt)
	if not ok then return self:_awaria(koniec) end
	if koniec then self:_przyciski(self:_ileDalej(), "DONE") end
	self:_kamera()
	self:_napisy3d()
end
function P:_ileDalej() return if self.ile2 <= 0 then nil elseif self.ile2 == 1 then "OPEN 1 MORE" else "OPEN " .. self.ile2 .. " MORE" end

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
	if self.w3d then self.dalej.Position, self.gotowe.Position = U2(0.5, -130, 1, -42), U2(0.5, if a then 130 else 0, 1, -42) end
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
	if self.rodzaj == "czeka" then -- sala jeszcze się buduje: kule kołyszą się i czekają
		self.ileK, self.tytul.Visible, self.tytul.Text = n, true, if n == 1 then "OPENING YOUR ORB" else "OPENING " .. n .. " ORBS"
		self:_kupione(u + 0.45)
		self.nazwaT.Visible = false
		return
	end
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
		self.tytul.Text = if n == 1 then "" else nowe(n, self.suma)
		self.tytul.RichText = true
		self.podT.Text = "FIND THEM IN YOUR BAG AND PUT THE BEST IN YOUR PEN"
		self.podT.Position = UO(SZER / 2, if n <= 5 then 330 else 384)
		self:_przyciski(self:_ileDalej(), "DONE")
	end
end
return P
