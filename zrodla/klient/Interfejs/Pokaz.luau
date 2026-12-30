-- Wielkie chwile: szczęście rosnące w locie piłki i szansa „1 in N” nad kapsułą. Notatnik ma własny plik: Ksiega.luau.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Okna = require(script.Parent:WaitForChild("Okna"))
local Kafle = require(script.Parent:WaitForChild("Kafle"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local TweenService = game:GetService("TweenService")
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local sin, min, max, exp, floor = math.sin, math.min, math.max, math.exp, math.floor
local MALA_X, MALA_Y = B.rozmiar("koniczyna_m")
local P = {}
P.__index = P
local KOSTEK, KONICZYNA = 12, 62 -- ile kostek rozlatuje się po ostatnim trafieniu; szerokość koniczyny z odstępem
local MALYCH, LECI = 16, 0.30 -- najwięcej małych koniczynek; jaką część lotu piłki leci jedna

function P.nowy(gui, swiat)
	local s = setmetatable({}, P)
	-- szczęście w locie i szansa nad kapsułą
	s.swiat = swiat
	s.lotO = B.ramka(gui, { Name = "Lot", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 12), Size = UO(304, 72), Visible = false, ZIndex = 6 })
	s.lotF = {} -- kostki, które rozlatują się po ostatnim trafieniu
	for i = 1, KOSTEK do s.lotF[i] = B.obraz(s.lotO, "kostkaM", { Name = "Kostka" .. i, ImageColor3 = B.ZIELEN, Visible = false }) end
	s.lotK = B.obraz(s.lotO, "koniczyna", { Name = "Listek", ZIndex = 2 })
	s.lotKS = B.nowy("UIScale", {}, s.lotK)
	s.lotT = B.napis(s.lotO, { Px = 8, Szer = 300, Do = "Left", Obrys = 5, ZIndex = 2 }) -- bez tła (Paweł): sama koniczynka i liczba z obrysem
	s.lotTS = B.nowy("UIScale", {}, s.lotT)
	s.male = {}
	for i = 1, MALYCH do s.male[i] = { n = B.obraz(swiat, "koniczyna_m", { Name = "Listek" .. i, Visible = false }) } end
	-- kapsuła: wielka liczba, pod nią nazwa na tablicy w barwie rzadkości i dochód
	s.kapO = B.ramka(gui, { Name = "Szansa", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 12), Size = UO(640, 180), Visible = false, ZIndex = 6 })
	s.kapT = B.napis(s.kapO, { Px = 8, Szer = 640, Position = U2(0.5, 0, 0, 34), ZIndex = 2 })
	s.kapTab = B.obraz(s.kapO, "tablR", { Name = "Tablica", Position = U2(0.5, 0, 0, 98), Size = UO(400, 72) })
	s.kapTlo = B.ramka(s.kapTab, { Name = "Tlo", Position = UO(12, 20), Size = U2(1, -24, 1, -32), BackgroundTransparency = 0, ZIndex = 0 }) -- widać je przez dziurę w ramie
	s.kapRama = B.obraz(s.kapTab, "tablR", { Name = "Rama", Position = US(0.5, 0.5), Size = UO(400, 72) }) -- ta sama rama jeszcze raz, nad tłem: od PRIMAL w górę ozdoby rogów wchodzą w okienko, a tło (dziecko tablicy) by je zakryło
	s.kapN = B.napis(s.kapTab, { Name = "Nazwa", Px = 5, Szer = 440, ZIndex = 2 })
	s.kapWar = B.napis(s.kapTab, { Name = "Wariant", Px = 3, Szer = 440, Position = UO(248, 32), ZIndex = 2 }) -- mały wiersz nad nazwą: wielkość i wariant
	s.kapD = B.napis(s.kapO, { Px = 4, Szer = 640, Position = U2(0.5, 0, 0, 152), TextColor3 = B.ZIELEN, Visible = false, ZIndex = 2 }) -- bez tła (Paweł)
	s.kapW = B.obraz(s.kapO, "guzG", { Name = "Nowy", Size = UO(120, 56), Visible = false, ZIndex = 3 })
	B.napis(s.kapW, { Text = "NEW!", Px = 4, Position = US(0.5, 0.53) })
	s.kapSk = B.nowy("UIScale", {}, s.kapT)
	s.szept = B.napis(gui, { Name = "Szept", Px = 4, Szer = 620, AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -14), Visible = false, ZIndex = 6 }) -- to, co bohater filmu mówi pod nosem: podpis na dole ekranu, jak w filmie
	return s
end

---------------------------------------------------------------- szczęście w locie piłki
-- Z piłki wylatują małe koniczynki, łukiem wpadają w dużą i przy każdym trafieniu liczba skacze. Wszystko zależy od u, więc działa przy każdej długości lotu.
-- x: szczęście na koniec (nil chowa), u 0–1: jak blisko bramki, skad: miejsce piłki w świecie, baza: szczęście nabite bieganiem (od niej liczba rusza)
function P:lot(x, u, kolor, skad, baza)
	local l = self.lotS
	if not x then
		if l then
			self.lotS, self.lotO.Visible = nil, false
			for _, m in self.male do m.n.Visible = false end
		end
		return
	end
	local teraz = os.clock()
	if not l then
		baza = baza or x
		local razy = x / max(0.01, baza)
		l = { ile = if razy < 1.01 then 4 else math.clamp(floor(8 + 3.5 * math.log(razy, 2) + 0.5), 9, MALYCH), trafione = 0, od = -9, baza = baza }
		self.lotS, self.lotO.Visible = l, true
		for _, f in self.lotF do f.Visible = false end
		self.lotT.Text, self.lotT.TextColor3 = Hud.mnoznik(baza), B.BIEL
		for _, m in self.male do m.p, m.n.Visible = nil, false end
		local razem = KONICZYNA + B.szer(Hud.mnoznik(x), 8)
		self.lotO.Size = UO(if razem > 270 then 400 else 304, 72)
		local ek = workspace.CurrentCamera.ViewportSize -- na tablecie tablice starcia stoją bliżej siebie: licznik odsuwa się od lewej ikony skilla
		self.lotO.Position = U2(0.5 + math.clamp(0.2 * (1.6 - ek.X / max(1, ek.Y)), 0, 0.06), 0, 0, 12)
		l.x = floor((self.lotO.Size.X.Offset - razem) / 2) + 27 -- koniczynka z końcową liczbą stoi na środku
		self.lotK.Position, self.lotT.Position = UO(l.x, 38), UO(l.x + KONICZYNA - 27, 40)
	end
	-- trafienia: i-ta koniczynka dolatuje przy u = LECI + (1 − LECI) · (i − 1) / (ile − 1), ostatnia dokładnie przy 1
	local n = l.ile
	local traf = if u >= 1 then n else max(0, floor((u - LECI) / (1 - LECI) * (n - 1) + 1e-6) + (if u >= LECI then 1 else 0))
	if traf > l.trafione then
		l.trafione, l.od = traf, teraz
		local q = traf / n
		self.lotT.Text = Hud.mnoznik(if traf == n then x else l.baza + (x - l.baza) * q ^ 1.4)
		self.lotT.TextColor3 = B.BIEL:Lerp(kolor or B.ZLOTO, q)
		if self.naTraf then self.naTraf(traf, n) end
	end
	-- duża koniczynka podskakuje przy trafieniu, a z każdym jest trochę większa
	local e, q = teraz - l.od, l.trafione / n
	local ostatni = l.trafione == n
	self.lotKS.Scale = 0.82 + 0.18 * q + (if ostatni then 0.42 else 0.24) * exp(-11 * e)
	self.lotTS.Scale = 0.84 + 0.16 * q + (if ostatni then 0.32 else 0.13) * exp(-12 * e)
	local f = e / 0.45
	for i, k in self.lotF do
		k.Visible = ostatni and f < 1
		if k.Visible then
			local a, r = 2 * math.pi * i / KOSTEK, 30 + 80 * (1 - (1 - f) ^ 2)
			local kx, ky = math.cos(a), sin(a)
			local bok = max(math.abs(kx), math.abs(ky)) -- po kwadracie, nie po kole
			k.Position, k.ImageTransparency = UO(l.x + r * kx / bok, 38 + 0.7 * r * ky / bok), f ^ 3
		end
	end
	-- małe: tor zapamiętuje punkt startu na ekranie, więc przeskok kamery go nie zrywa
	local kam = workspace.CurrentCamera
	local v, sk = kam.ViewportSize, self.skala()
	local rog = self.swiat.AbsolutePosition
	local cel = self.lotK.AbsolutePosition + self.lotK.AbsoluteSize / 2 - rog
	for i = 1, n do
		local m = self.male[i]
		local w = (u - (1 - LECI) * (i - 1) / (n - 1)) / LECI
		m.n.Visible = w > 0 and w < 1
		if not m.n.Visible then continue end
		if not m.p then
			local p = V2(v.X * 0.5, v.Y * 0.72)
			if skad then
				local e3 = kam:WorldToViewportPoint(skad)
				if e3.Z > 0 then p = V2(math.clamp(e3.X, v.X * 0.04, v.X * 0.96), math.clamp(e3.Y, v.Y * 0.2, v.Y * 0.96)) end
			end
			local bok = (if i % 2 == 0 then 1 else -1) * (70 + 45 * (i * 0.618 % 1)) * sk
			m.p, m.lukX = p, bok * 2
			m.lukY = 30 * sk * (i * 0.382 % 1)
		end
		local a = w ^ 1.7 -- rusza wolno, potem przyspiesza jak do magnesu
		local s1, s2, s3 = (1 - a) ^ 2, 2 * a * (1 - a), a * a
		m.n.Position = UO(m.p.X * s1 + ((m.p.X + cel.X) / 2 + m.lukX) * s2 + cel.X * s3, m.p.Y * s1 + (m.p.Y * 0.6 + cel.Y * 0.4 + m.lukY) * s2 + cel.Y * s3)
		local r = sk * min(1, w / 0.18)
		m.n.Size = UO(MALA_X * r, MALA_Y * r)
	end
end

---------------------------------------------------------------- kapsuła
-- ta sama rzadkość co orb: wpis z Katalog.RZADKOSCI dla liczby N w strefie, z której jest kapsuła, i dla gotowego zwierzaka
local function rzSzansy(strefa, n) return Katalog.RZADKOSCI[Wzory.rzadkosc(strefa, Wzory.klasaSzansy(strefa, n), n)] end
local function rzPeta(p) return Katalog.RZADKOSCI[Wzory.rzadkoscPeta(p.id, p.wariant, p.rozmiar)] end
local function szansaPeta(p) return Wzory.napisPeta(p.id, p.wariant, p.rozmiar):upper() .. (if Katalog.wg.PETY[p.id].tajny then " CHANCE" else "") end
-- tło tablicy z nazwą zwierzaka: ta sama rzadkość co orb i liczba, tylko ciemniejsza, żeby biała nazwa była czytelna (samo przyciemnienie złota dawało błoto)
local TLO = { common = RGB(104, 100, 128), uncommon = RGB(44, 138, 48), rare = RGB(30, 104, 200), epic = RGB(122, 50, 200), legendary = RGB(216, 122, 10) }
local MIENI = { -- od MYTHIC wzwyż tło mieni się skokami, a rama ma co drugi klocek w barwie rzadkości; od PRIMAL przechodzi z jednej jej barwy w drugą
	mythic = { RGB(196, 20, 78), RGB(222, 36, 104), RGB(240, 60, 132), RGB(222, 36, 104) },
	divine = { RGB(10, 128, 134), RGB(16, 148, 150), RGB(28, 168, 166), RGB(16, 148, 150) },
	primal = { RGB(206, 88, 14), RGB(206, 88, 14), RGB(150, 112, 18), RGB(62, 142, 34), RGB(62, 142, 34), RGB(150, 112, 18) },
	astral = { RGB(206, 52, 178), RGB(206, 52, 178), RGB(146, 52, 200), RGB(92, 56, 214), RGB(92, 56, 214), RGB(146, 52, 200) },
	ascended = { RGB(38, 128, 206), RGB(38, 128, 206), RGB(66, 156, 224), RGB(98, 184, 236), RGB(66, 156, 224) },
	eternal = { RGB(66, 74, 214), RGB(66, 74, 214), RGB(40, 112, 200), RGB(18, 146, 158), RGB(18, 146, 158), RGB(40, 112, 200) },
	godly = { RGB(204, 134, 8), RGB(204, 134, 8), RGB(224, 160, 26), RGB(240, 186, 62), RGB(224, 160, 26) },
	omega = { RGB(178, 14, 22), RGB(178, 14, 22), RGB(204, 48, 16), RGB(226, 96, 12), RGB(204, 48, 16) },
	secret = { RGB(24, 16, 36), RGB(24, 16, 36), RGB(62, 42, 30), RGB(116, 80, 26), RGB(62, 42, 30) }, -- po czerni przebiega złoto
	immortal = { RGB(10, 122, 78), RGB(10, 122, 78), RGB(74, 128, 40), RGB(170, 124, 14), RGB(74, 128, 40) },
	supreme = { RGB(196, 20, 118), RGB(196, 20, 118), RGB(124, 50, 170), RGB(20, 122, 196), RGB(124, 50, 170) },
	limitless = { RGB(206, 44, 84), RGB(206, 104, 14), RGB(158, 126, 8), RGB(36, 142, 58), RGB(24, 116, 196), RGB(128, 58, 204) }, -- cała tęcza
	hero = { RGB(168, 18, 38), RGB(168, 18, 38), RGB(188, 26, 44), RGB(212, 42, 56), RGB(188, 26, 44) }, -- czerwień szalika; bez złota, bo złoty jest na niej wiersz z mocą
}
-- wielkość jako wielki napis na szczeblu wspinaczki: barwa po numerze szczebla (0: SMALL), ostatnia mieni się tęczą; napis z każdym szczeblem trochę większy
local WIELKOSCI = { [0] = RGB(170, 226, 255), RGB(255, 244, 214), RGB(255, 222, 110), RGB(255, 160, 62), RGB(255, 104, 72), RGB(186, 148, 255), RGB(255, 255, 255), RGB(255, 92, 176), RGB(84, 240, 214), RGB(255, 214, 52) }
local TECZA = { RGB(255, 110, 160), RGB(255, 170, 70), RGB(255, 226, 90), RGB(110, 230, 130), RGB(100, 190, 255), RGB(190, 140, 255) }
local WAR2 = { emerald = RGB(70, 232, 130), ruby = RGB(255, 84, 110) } -- gdyby okna ich jeszcze nie znały
local function barwaWar(w) return Okna.WAR[w] or WAR2[w] or B.BIEL end
-- czarne pasy kinowego zbliżenia i dotknięcie ekranu, które przyspiesza początek; x: 0–1, nil chowa
local PAS, WYPUSTEK, CZERN = 0.115, 24, RGB(10, 4, 22)
function P:kino(x)
	local k = self.kinoG
	if not x then
		if k and k.Enabled then k.Enabled = false end
		return
	end
	if not k then
		k = B.nowy("ScreenGui", { Name = "Kino", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ClipToDeviceSafeArea = false, DisplayOrder = 1, Enabled = false }, nil)
		local guzik = B.nowy("TextButton", { Name = "Dotknij", Size = US(1, 1), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Selectable = false }, k)
		self.kinoP = {}
		for i = 0, 1 do -- pas z rzędem wypustek na brzegu od strony obrazu
			local pas = B.nowy("Frame", { Name = "Pas" .. i, AnchorPoint = V2(0, 1 - i), Size = US(1, PAS), BackgroundColor3 = CZERN, BorderSizePixel = 0, Visible = false }, k)
			for j = 0, WYPUSTEK - 1 do B.nowy("Frame", { AnchorPoint = V2(0, i), Position = US((j + 0.25) / WYPUSTEK, 1 - i), Size = US(0.5 / WYPUSTEK, 0.12), BackgroundColor3 = CZERN, BorderSizePixel = 0 }, pas) end
			self.kinoP[i + 1] = pas
		end
		B.akcja(B.konteksty.Scena, "Dotknij", {}, guzik):Connect(function() if self.naDotyk then self.naDotyk() end end)
		k.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		self.kinoG = k
	end
	if not k.Enabled then k.Enabled = true end
	for i, p in self.kinoP do p.Visible, p.Position = x > 0.001, US(0, if i == 1 then PAS * 1.12 * x - 0.12 * PAS else 1 - PAS * 1.12 * x + 0.12 * PAS) end
end
-- wywołuje Otwieranie: "tasma" { szansa } przy każdej sylwetce, "licznik" { szansa } gdy liczba przewija się do następnej, "wynik" pet, "koniec",
-- "rozmiar" { id, nr } na szczeblu wielkości, "wariant" pet po fali koloru, "szansa" pet, gdy wraca liczba, "bohater" pet: samo wielkie „HERO!”, zanim wyjdzie (potem "wynik" z „88 GOALS!”, jego mocą i nazwą);
-- strefa zwierzaka jest potrzebna przy taśmie, wynik ma ją w swoim id
function P:awans(klasa, strefa, pet) -- pet: wynik, z niego nazwa ósmej klasy (SECRET albo jedna z Katalog.NAD); orb wskoczył na wyższą klasę: nazwa jej rzadkości w tej krainie wielkimi literami; nil (świat gaśnie przed klasą 6) chowa napis
	self.kapO.Visible = klasa ~= nil
	if not klasa then return end
	self.kapTab.Visible, self.kapD.Visible, self.kapW.Visible = false, false, false
	local rz = if klasa >= 8 and pet then rzPeta(pet) else Katalog.RZADKOSCI[Wzory.rzadkosc(strefa, klasa)]
	self.kapT.Text = rz.nazwa .. "!"
	B.barwaRz(self.kapT, rz)
	self.kapPuls = nil
	B.podskok(self.kapT, 1.3 + 0.12 * math.min(klasa, 6))
end
function P:_zarobek(n)
	B.pisz(self.kapD, "+" .. Liczby.skrot(n) .. " PAWS / SEC")
	self.kapD.Visible, self.kapD.Size = true, UO(B.szer(self.kapD.Text, 4) + 28, 4 * B.WIERSZ)
end
function P:_naglowek(tekst, barwa, skala, od, rz) -- wielki napis zamiast liczby: wpada większy i siada na swojej wielkości; rz: rzadkość zamiast barwy
	self.kapT.Text = tekst
	if rz then B.barwaRz(self.kapT, rz) else B.jednaBarwa(self.kapT, barwa) end
	self.kapPuls, self.kapW.Visible = nil, false
	self.kapSk.Scale = od
	TweenService:Create(self.kapSk, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = skala }):Play()
end
-- Wspinaczka po wielkościach: na każdym szczeblu wielka nazwa, mały wiersz nad imieniem i zarobek tej wielkości, więc liczba rośnie razem ze zwierzakiem
-- i nigdy nie pokazuje więcej, niż gracz naprawdę dostanie.
local function zarobekW(p, rozmiar) -- ile dawałby w tej wielkości, bez wariantu; sekretny zarabia od rekordu gracza, więc liczy się od prawdziwej sumy
	local r = Katalog.wg.ROZMIARY
	if Katalog.wg.PETY[p.id].razy then return math.max(1, floor(p.dochod * r[rozmiar].mnoznik / r[p.rozmiar].mnoznik + 0.5)) end
	return Wzory.dochod(p.id, "zwykly", rozmiar)
end
function P:_szczebel(dane)
	local p, r = self.kapPet, Katalog.wg.ROZMIARY[dane.id]
	if not p or not r or Katalog.wg.PETY[p.id].bohater then return end -- bohater ma jedną wielkość
	local nr = dane.nr
	self.tecza, self.kapOds = nr == 6 or nr == 9, false -- cały podpis dopisze dopiero `dodatek`
	self:_naglowek(r.nazwa .. "!", WIELKOSCI[math.min(nr, #WIELKOSCI)], 0.94 + 0.05 * math.min(nr, 6), if nr == 0 then 0.35 else 1.5 + 0.13 * math.min(nr, 6))
	self.kapWar.Text, self.kapWar.TextColor3 = r.nazwa, B.BIEL
	self:_zarobek(zarobekW(p, dane.id))
	B.podskok(self.kapTab, 0.7)
	B.podskok(self.kapD, 1.3 + 0.08 * nr)
end
function P:dodatek(jest) -- wielkość i wariant nad nazwą: do swojej chwili stoją tam znaki zapytania, a zarobek jest taki, jak u zwykłego zwierzaka
	if self.kapOds == jest or not self.kapDod then return end
	self.kapOds = jest
	local p = self.kapPet
	if jest then self:_zarobek(p.dochod)
	elseif Katalog.wg.ROZMIARY[p.rozmiar].mnoznik < 1 then self.kapD.Visible = false -- SMALL da mniej niż zwykły, więc liczba czeka na „pyk”
	else self:_zarobek(zarobekW(p, "normal")) end
	self.kapWar.Text, self.kapWar.TextColor3 = if jest then self.kapDod[1] else "? ? ?", if jest then self.kapDod[2] else B.BIEL
	if jest and p.wariant ~= "zwykly" then B.podskok(self.kapTab, 0.3) end
end
function P:kapsula(co, dane, strefa)
	if co == "koniec" then
		self.kapO.Visible, self.szept.Visible, self.tecza = false, false, false
		return
	end
	if co == "szept" then -- nil gasi
		self.szept.Visible = dane ~= nil
		if dane then
			self.szept.Text = dane
			B.podskok(self.szept, 1.25)
		end
		return
	end
	if co == "okrzyk" then -- wielkie słowo w środku sceny bohatera („GOTCHA!”, liczenie ogonów); nil gasi
		self.tecza, self.kapO.Visible = false, dane ~= nil
		if not dane then return end
		self.kapO.Position = U2(0.5, 0, 0, 12 - 44 / self.skala())
		self.kapTab.Visible, self.kapD.Visible = false, false
		return self:_naglowek(dane, B.ZLOTO, if #dane <= 2 then 1.4 else 1.15, if #dane <= 2 then 2.1 else 1.8)
	end
	if co == "rozmiar" then return self:_szczebel(dane) end -- zwierzak wylądował w kolejnej wielkości
	if co == "wariant" then -- przeszła po nim fala koloru
		self.tecza = dane.wariant == "rainbow"
		return self:_naglowek(Katalog.wg.WARIANTY[dane.wariant].nazwa .. "!", barwaWar(dane.wariant), 1.1, 1.8)
	end
	self.tecza = false
	if co == "szansa" then -- po nazwach wraca liczba
		self:_naglowek(szansaPeta(dane), nil, 1, 1.4, rzPeta(dane))
		if dane.nowy == true then
			self.kapW.Visible = true
			B.podskok(self.kapW, 1.4)
		end
		return
	end
	self.kapO.Visible = true
	self.kapO.Position = U2(0.5, 0, 0, 12 - 44 / self.skala()) -- w pasku Robloxa na środku nic nie ma, a na telefonie napisy nie wchodzą na zwierzaka
	if co == "bohater" then
		self.kapTab.Visible, self.kapD.Visible = false, false
		return self:_naglowek("HERO!", nil, 1.15, 2, rzPeta(dane))
	end
	local n = dane.szansa or 1 -- napis jest ten sam co w plecaku i notatniku
	self.kapT.Text = if co == "wynik" then szansaPeta(dane) else Wzory.napisSzansy(n):upper()
	if co == "wynik" then B.barwaRz(self.kapT, rzPeta(dane)) elseif strefa then B.barwaRz(self.kapT, rzSzansy(strefa, n)) else B.jednaBarwa(self.kapT, B.BIEL) end
	if co == "licznik" then return end
	if co == "tasma" then -- pod liczbą nic: w bańce jest pytajnik i sylwetka
		self.kapTab.Visible, self.kapD.Visible, self.kapW.Visible = false, false, false
		self.kapSk.Scale = 1.10
		self.kapPuls = os.clock()
	else
		local wpis = Katalog.wg.PETY[dane.id]
		local nazwa, d, dB = wpis.nazwa:upper(), Okna.dodatek(dane), barwaWar(dane.wariant):Lerp(B.BIEL, 0.2)
		if wpis.bohater then d, dB = Wzory.napisMocy(dane.id):upper(), B.ZLOTO end -- nad nazwą zamiast wielkości i wariantu stoi od razu to, po co przyszedł
		local s = B.szer(nazwa, 1) + 2
		local px = if s * 5 <= (if d ~= "" then 440 else 370) then 5 else 4
		self.kapN.Text, self.kapN.Size, self.kapN.Position = nazwa, UO(s * px, B.WIERSZ * px), if d ~= "" then UO(248, 62) else US(0.5, 0.54)
		self.kapPet = dane
		self.kapDod, self.kapOds = if d ~= "" and not wpis.bohater then { d, dB } else nil, true
		self.kapWar.Text, self.kapWar.TextColor3 = d, dB
		self.kapTab.Visible, self.kapTab.Size, self.kapTab.Position = true, if d ~= "" then UO(496, 96) else UO(400, 72), U2(0.5, 0, 0, if d ~= "" then 110 else 98)
		local rz = rzPeta(dane).id
		self.kapRama.Size = self.kapTab.Size
		for _, x in { self.kapTab, self.kapRama } do B.dajObraz(x, Kafle.rama(rz, if d ~= "" then "124x24" else "100x18")) end
		self.mieni = MIENI[rz]
		self.kapTlo.BackgroundColor3 = if self.mieni then self.mieni[1] else TLO[rz]
		self.kapD.Position = U2(0.5, 0, 0, if d ~= "" then 176 else 152)
		self:_zarobek(dane.dochod)
		self.kapW.Visible = false
		self.kapW.Position = U2(0.5, B.szer(self.kapT.Text, 8) / 2 + 76, 0, 32) -- tuż za liczbą; na końcu nazwy zasłaniało jej litery
		local nr = (self.kapNr or 0) + 1
		self.kapNr = nr
		if dane.nowy == true then
			task.delay(0.45, function() -- dopiero gdy liczba zmaleje po podskoku, bo wcześniej plakietka wchodzi na jej koniec
				if self.kapNr ~= nr or not self.kapO.Visible or not self.kapTab.Visible or self.kapOds == false then return end -- w scenie z wielkością albo wariantem plakietka przychodzi z powrotem liczby ("szansa")
				self.kapW.Visible = true
				B.podskok(self.kapW, 1.4)
			end)
		end
		self.kapPuls = nil
		B.podskok(self.kapT, 1.7)
		B.podskok(self.kapTab, 0.4)
	end
end

function P:klatka(t)
	if self.kapPuls then self.kapSk.Scale = 1 + 0.10 * exp(-12 * (os.clock() - self.kapPuls)) end
	if self.mieni and self.kapO.Visible and self.kapTab.Visible then self.kapTlo.BackgroundColor3 = self.mieni[floor(os.clock() * 7) % #self.mieni + 1] end
	if self.tecza and self.kapO.Visible then self.kapT.TextColor3 = TECZA[floor(os.clock() * 6) % #TECZA + 1] end
end
return P
