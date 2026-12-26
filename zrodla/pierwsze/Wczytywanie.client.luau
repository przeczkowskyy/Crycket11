-- Ekran ładowania: kotek z arkusza na cały ekran, nazwa gry z klocków, pasek z klocków w barwach sześciu krain, tocząca się piłka i porady.
-- Stoi w ReplicatedFirst, więc rusza jako pierwszy i nie wolno mu czekać na nic z ReplicatedStorage: barwy, czcionkę i adresy obrazków ma u siebie (adresy wpisuje narzedzia/mix/ui.py, a po wgraniu narzedzia/wgraj_obrazki.py).
-- Obraz: najpierw fioletowe klocki, potem ta sama scena w dużych pikselach (Start0, 19 KB), na końcu ostra, składana klocek po klocku (Start1–4; po 1024, bo większe Roblox zmniejsza).
-- Postęp jest prawdziwy: obraz tego ekranu, wczytanie gry i kroki, które gra (zrodla/klient) wpisuje do atrybutów tego ekranu:
--   Krok 0–1: budowa placu i pierwszego pasa;  Obrazki 0–1: obrazki okien;  Koniec = true: gra gotowa, mur z klocków się rozsuwa i odsłania ją.
-- Gdy gra się nie odezwie, ekran i tak znika po LIMIT sekundach.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ContentProvider = game:GetService("ContentProvider")
local RGB, UO, US, V2 = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale, Vector2.new
local sin, min, max, floor, exp, abs = math.sin, math.min, math.max, math.floor, math.exp, math.abs

local OBRAZ = {
	Start0 = "rbxassetid://89114277512623",
	Start1 = "rbxassetid://100720893453895",
	Start2 = "rbxassetid://85831263485713",
	Start3 = "rbxassetid://72251761078140",
	Start4 = "rbxassetid://127761162548850",
}
local CZCIONKA = Font.new("rbxassetid://12187371840", Enum.FontWeight.Bold) -- Silkscreen, ta sama co w całej grze
local LIMIT = 60 -- najdłużej tyle sekund od wejścia do gry
local WAGI = { obraz = 0.10, gra = 0.25, krok = 0.45, obrazki = 0.20 }
local W, H = 2016, 1134 -- cały obraz; kawałek ma jeszcze po 8 pikseli sąsiada z każdej strony
local KOT_X, KOT_Y, KOT_STOPA = 0.415, 0.215, 0.82 -- lewy brzeg kotka, czubki uszu i stopa na obrazie: napis i pasek stoją obok
local SRODEK = 0.60 -- ten ułamek szerokości obrazu stoi na środku ekranu: na iPadzie zostaje cały kotek z piłką
local ZAPAS = 0.02 -- o tyle ekranu obraz jest większy z każdej strony, żeby mógł lekko płynąć
local KOLUMN, RZEDOW = 8, 6 -- mur: na każdy kawałek obrazu przypada 4 × 3 klocki
local ATRAMENT, BIEL, ZLOTO = RGB(36, 26, 78), RGB(255, 252, 244), RGB(255, 206, 44)
local MUR = { RGB(74, 44, 142), RGB(82, 50, 154) }
local KRAINY = { RGB(104, 212, 74), RGB(255, 196, 56), RGB(255, 112, 190), RGB(56, 200, 236), RGB(255, 116, 40), RGB(168, 96, 250) }
local KLOCKOW = 18 -- w pasku, po trzy na krainę
local LITERY = { { "C", 1 }, { "R", 4 }, { "Y", 3 }, { "C", 2 }, { "K", 1 }, { "E", 4 }, { "T", 3 }, { "1", 5 }, { "1", 5 } }
local PORADY = { -- prawdziwe zasady gry
	"RUN WITH THE BALL TO GROW YOUR LUCK",
	"MORE LUCK = RARER PETS",
	"MORE POWER THAN THE KEEPER? YOU ALWAYS SCORE",
	"PETS IN YOUR PEN EARN PAWS EVERY SECOND",
	"HIT THE GOLD SPOT IN TRAINING FOR DOUBLE POWER",
	"NOTEBOOKS TEACH YOU NEW SKILL SHOTS",
	"A BETTER GOAL GIVES MORE POWER PER KICK",
	"FASTER BOOTS FILL YOUR LUCK FASTER",
	"BIG PETS EARN MORE. COLOSSAL ONES EARN THE MOST",
	"GOLD, RAINBOW AND DIAMOND PETS EARN MUCH MORE",
	"DEFENDERS STEAL THE BALL. RUN AROUND THEM!",
	"BEST PETS PUTS YOUR TOP EARNERS IN THE PEN",
	"EVERY LAND HAS A STRONGER KEEPER AND RARER PETS",
}

local gracz = Players.LocalPlayer
local pg = gracz:WaitForChild("PlayerGui")
local function nowy(klasa, wl, rodzic)
	local x = Instance.new(klasa)
	for k, v in wl do x[k] = v end
	x.Parent = rodzic
	return x
end
local function pole(rodzic, x, y, s, w, barwa, nr) -- prostokąt w jednostkach pojemnika
	return nowy("Frame", { BorderSizePixel = 0, BackgroundColor3 = barwa, Position = UO(x, y), Size = UO(s, w), ZIndex = nr or 1 }, rodzic)
end
local function pojemnik(rodzic, nazwa, nr) return nowy("Frame", { Name = nazwa, BackgroundTransparency = 1, ZIndex = nr or 1 }, rodzic) end
local function napis(rodzic, wl, px) -- px: piksel litery w jednostkach
	local n = nowy("TextLabel", { BackgroundTransparency = 1, FontFace = CZCIONKA, TextColor3 = BIEL, TextSize = 10.24 * px, AnchorPoint = V2(0.5, 0.5) }, rodzic)
	for k, v in wl do n[k] = v end
	nowy("UIStroke", { Color = ATRAMENT, Thickness = px, LineJoinMode = Enum.LineJoinMode.Miter }, n)
	return n
end

---------------------------------------------------------------- warstwy: obraz pod wszystkim, napisy w bezpiecznym polu ekranu (bez wcięć telefonu i paska Robloxa)
local gui = nowy("ScreenGui", { Name = "Wczytywanie", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ClipToDeviceSafeArea = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local wierzch = nowy("ScreenGui", { Name = "WczytywanieNapisy", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ClipToDeviceSafeArea = false, DisplayOrder = 1001, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local tlo = nowy("Frame", { Name = "Tlo", Size = US(1, 1), BorderSizePixel = 0, BackgroundColor3 = MUR[1], Active = true }, gui)
local scena = pojemnik(gui, "Obraz", 2)
local male = nowy("ImageLabel", { Name = "Start0", BackgroundTransparency = 1, Size = US(1, 1), Image = OBRAZ.Start0, ResampleMode = Enum.ResamplerMode.Pixelated, ImageTransparency = 1, ZIndex = 2 }, scena)
local duze = {}
for i = 0, 3 do -- cztery kawałki zachodzą na siebie o parę pikseli, więc na łączeniu nie ma kreski
	duze[i + 1] = nowy("ImageLabel", {
		Name = "Start" .. i + 1, BackgroundTransparency = 1, Image = OBRAZ["Start" .. i + 1], ImageRectOffset = V2(4, 4), ImageRectSize = V2(1016, 575), ImageTransparency = 1, ZIndex = 4,
		Position = US(i % 2 * 0.5 - 4 / W, i // 2 * 0.5 - 4 / H), Size = US(1016 / W, 575 / H),
	}, scena)
end
-- mur: te same klocki są tłem, dopóki nie ma obrazu, składają ostry obraz i rozsuwają się na koniec
local mur = {}
for r = 0, RZEDOW - 1 do
	for k = 0, KOLUMN - 1 do
		local n = nowy("ImageLabel", { Name = "Klocek", BorderSizePixel = 0, BackgroundColor3 = MUR[(r + k) % 2 + 1], Position = US(k / KOLUMN, r / RZEDOW), Size = US(1 / KOLUMN, 1 / RZEDOW), ZIndex = 1 }, scena)
		nowy("Frame", { Name = "Gora", BorderSizePixel = 0, BackgroundColor3 = RGB(104, 70, 182), Size = US(1, 0.035) }, n)
		nowy("Frame", { Name = "Dol", BorderSizePixel = 0, BackgroundColor3 = RGB(56, 32, 112), AnchorPoint = V2(0, 1), Position = US(0, 1), Size = US(1, 0.035) }, n)
		table.insert(mur, { n = n, r = r, k = k })
	end
end

---------------------------------------------------------------- nazwa gry: każda litera na swoim klocku (13 × 15 jednostek z wypustkami)
local tytul = pojemnik(wierzch, "Tytul")
local tytulS = nowy("UIScale", {}, tytul)
local litery = {} -- stoją co 14, więc sąsiednie klocki mają wspólny obrys
for i, l in LITERY do
	local c = if l[2] == 5 then ZLOTO else KRAINY[l[2]]
	local jasny, ciemny = c:Lerp(BIEL, 0.5), c:Lerp(ATRAMENT, 0.42)
	local n = pojemnik(tytul, "Litera" .. i, 2)
	for _, x in { 2, 8 } do
		pole(n, x, 0, 5, 4, ATRAMENT)
		pole(n, x + 1, 1, 3, 2, jasny, 2)
	end
	pole(n, 0, 2, 15, 15, ATRAMENT)
	pole(n, 1, 3, 13, 13, c, 2)
	pole(n, 1, 3, 13, 1, jasny, 3)
	pole(n, 1, 3, 1, 12, jasny, 3)
	pole(n, 1, 14, 13, 2, ciemny, 3)
	pole(n, 13, 4, 1, 10, ciemny, 3)
	napis(n, { Text = l[1], Position = UO(8, 9.6), Size = UO(20, 20), ZIndex = 4 }, 1.4)
	litery[i] = { n = n }
end

---------------------------------------------------------------- pasek: 18 klocków, po trzy na krainę
local dol = pojemnik(wierzch, "Dol")
local dolS = nowy("UIScale", {}, dol)
local KLOCEK, WYS = 30, 28
local DLUGI = KLOCKOW * KLOCEK
dol.AnchorPoint, dol.Position, dol.Size = V2(0.5, 1), US(0.5, 1), UO(DLUGI, 0)
pole(dol, -12, -84, DLUGI + 24, WYS + 20, ATRAMENT)
pole(dol, -8, -80, DLUGI + 16, WYS + 12, ZLOTO, 2)
pole(dol, -8, -80, DLUGI + 16, 4, RGB(255, 242, 158), 3)
pole(dol, -8, -44, DLUGI + 16, 4, RGB(214, 130, 12), 3)
pole(dol, -4, -76, DLUGI + 8, WYS + 4, RGB(22, 9, 48), 4)
local klocki = {}
for i = 1, KLOCKOW do
	local c = KRAINY[(i - 1) // 3 + 1]
	local n = pole(dol, (i - 1) * KLOCEK, -74, KLOCEK, WYS, ATRAMENT, 5)
	pole(n, 0, 0, KLOCEK - 2, WYS, c, 1)
	pole(n, 0, 0, KLOCEK - 2, 4, c:Lerp(BIEL, 0.5), 2)
	pole(n, 0, WYS - 5, KLOCEK - 2, 5, c:Lerp(ATRAMENT, 0.35), 2)
	n.Visible = false
	klocki[i] = n
end
local ileT = napis(dol, { Name = "Ile", Text = "LOADING 0%", Position = UO(DLUGI / 2, -59), Size = UO(400, 40), ZIndex = 8 }, 2.6)
local radaT = napis(dol, { Name = "Rada", Text = "", Position = UO(DLUGI / 2, -18), Size = UO(900, 30), TextColor3 = RGB(255, 236, 170), ZIndex = 8 }, 2.4)

-- piłka z pikseli toczy się po pasku; obrót to cztery gotowe ustawienia łat, a cień zawsze zostaje na dole
local PILKA = { "....wkkkw....", "..wwwkkkwww..", ".wwwwwkwwwww.", ".wwwwwwwwwww.", "kkwwwkkkwwwkk", "kkwwkkkkkwwkk", "kwwwkkkkkwwwk", "wwwwwkkkwwwww", "wwwwwwwwwwwww", ".wkkwwwwkkww.", ".wwkkwwwkkww.", "..wwwwwkkww..", "....wwwkk...." }
local pilka = pojemnik(dol, "Pilka", 9)
nowy("UIScale", { Scale = 3.5 }, pilka)
local obroty = {}
for o = 1, 4 do
	local p = pojemnik(pilka, "Obrot" .. o)
	local function znak(x, y) -- o ćwiartek w prawo
		for _ = 2, o do x, y = y, 14 - x end
		return if x >= 1 and y >= 1 and x <= 13 and y <= 13 then PILKA[y]:sub(x, x) else "."
	end
	for y = 0, 14 do -- poziome paski jednej barwy zamiast stu osobnych pikseli
		local od, b = 0, nil
		for x = 0, 15 do
			local z = znak(x, y)
			local c = nil
			if z == "k" then
				c = RGB(40, 34, 56)
			elseif z == "w" then
				c = if y >= 12 or y >= 10 and (x <= 3 or x >= 11) then RGB(190, 184, 214) else BIEL
			elseif x <= 14 and (znak(x - 1, y) ~= "." or znak(x + 1, y) ~= "." or znak(x, y - 1) ~= "." or znak(x, y + 1) ~= ".") then
				c = ATRAMENT
			end
			if c ~= b then
				if b then pole(p, od - 7.5, y - 15, x - od, 1, b) end
				od, b = x, c
			end
		end
	end
	p.Visible = o == 1
	obroty[o] = p
end

---------------------------------------------------------------- układ: liczony od nowa po każdej zmianie ekranu
local sx, sy, lx, ly, luzX, luzY = 0, 0, 0, 0, 0, 0 -- rozmiar obrazu, jego lewy górny róg i ile może płynąć
local function uloz()
	local e, b = gui.AbsoluteSize, wierzch.AbsoluteSize
	if e.X < 2 or b.X < 2 then return end
	luzX, luzY = ZAPAS * e.X, ZAPAS * e.Y
	local k = max((e.X + 2 * luzX) / W, (e.Y + 2 * luzY) / H)
	sx, sy = W * k, H * k
	lx = min(-luzX, max(e.X / 2 - SRODEK * sx, e.X + luzX - sx)) -- nie math.clamp: gdy obraz pasuje co do piksela, granice się mijają o ułamek i clamp zgłasza błąd
	local s = math.clamp(min(e.Y / 620, e.X / 960), 0.64, 2.4)
	local rog = wierzch.AbsolutePosition - gui.AbsolutePosition
	-- na szerokim ekranie widać tylko część wysokości: stopa kotka staje nad paskiem, byle uszy zostały w kadrze
	ly = min(-luzY, max(rog.Y + b.Y - 90 * s - KOT_STOPA * sy, 8 * s - KOT_Y * sy + luzY, e.Y + luzY - sy))
	scena.Size, scena.Position = UO(sx, sy), UO(lx, ly)
	-- nazwa: w dwóch wierszach na lewo od kotka albo w jednym nad jego uszami, zależnie od tego, gdzie wyjdzie większa
	local m = 12 * s
	local obok = min((lx + KOT_X * sx - rog.X - 2 * m) / 99, 0.42 * b.Y / 36)
	local nad = min((b.X - 2 * m) / 133, (ly + KOT_Y * sy - rog.Y - 1.5 * m) / 20)
	local jeden = nad > obok
	local u = max(1, floor(math.clamp(max(nad, obok), 1.2, 7 * s) * 4) / 4)
	tytulS.Scale, tytul.Position = u, UO(m, m * 0.7)
	for i, l in litery do l.x, l.y = (if i > 7 and not jeden then i - 8 else i - 1) * 14 + (if i > 7 and jeden then 6 else 0), if i > 7 and not jeden then 18 else 0 end
	dolS.Scale = min(s, (b.X - 40 * s) / (DLUGI + 24))
	radaT.Size = UO(b.X / dolS.Scale, 30)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(uloz)
wierzch:GetPropertyChangedSignal("AbsoluteSize"):Connect(uloz)
gui.Parent, wierzch.Parent = pg, pg
uloz()
ReplicatedFirst:RemoveDefaultLoadingScreen() -- dopiero gdy nasz ekran już stoi

---------------------------------------------------------------- pobieranie obrazu: nieudane zaczyna się od nowa, a bez obrazu zostają klocki
local OD = os.clock()
local maMaly, ostryOd, pobrane = false, nil, 0
local function pobierz(lista, naJeden)
	for proba = 1, 4 do
		local zle = {}
		for _, x in lista do
			local dobrze = false
			pcall(function()
				ContentProvider:PreloadAsync({ x }, function(_, stan) dobrze = stan == Enum.AssetFetchStatus.Success end)
			end)
			if dobrze then naJeden() else table.insert(zle, x) end
		end
		if #zle == 0 then return true end
		lista = zle
		task.wait(0.5 * proba)
	end
	return false
end
task.spawn(function()
	pobierz({ male }, function()
		maMaly, male.ImageTransparency = true, 0
	end)
end)
local gotowych = 0
for _, x in duze do -- wszystkie naraz, bo jeden po drugim trwałoby cztery razy dłużej
	task.spawn(function()
		if pobierz({ x }, function() pobrane += 1 end) then
			gotowych += 1
			if gotowych == 4 then ostryOd = os.clock() end
		end
	end)
end

---------------------------------------------------------------- mur: składanie ostrego obrazu i rozsuwanie
local function zObrazem(m, ostry) -- klocek muru dostaje swój kawałek obrazu
	m.n.Gora.Visible, m.n.Dol.Visible = false, false
	if ostry then
		m.n.Image = OBRAZ["Start" .. m.r // 3 * 2 + m.k // 4 + 1]
		m.n.ImageRectOffset, m.n.ImageRectSize = V2(m.k % 4 * 252 + 8, m.r % 3 * 189 + 8), V2(252, 189)
	else
		m.n.Image, m.n.ResampleMode = OBRAZ.Start0, Enum.ResamplerMode.Pixelated
		m.n.ImageRectOffset, m.n.ImageRectSize = V2(m.k * 16, m.r * 12), V2(16, 12)
	end
end
local SKLADANIE = 0.45
local zlozone = false
local function skladaj(t)
	local q = (t - ostryOd) / SKLADANIE
	for i, m in mur do
		if not m.jest and q >= (i * 0.618034) % 1 then
			m.jest = true
			zObrazem(m, true)
			m.n.ZIndex, m.n.BackgroundTransparency = 3, 1 -- zanim kawałek się pokaże, pod nim jest ten sam obraz w dużych pikselach
		end
	end
	if q < 1.05 then return end
	zlozone = true
	for _, x in duze do x.ImageTransparency = 0 end -- od teraz cztery duże kawałki, bez szpar między klockami
	male.Visible = false
	for _, m in mur do m.n.Visible = false end
end
-- drzwi z klocków: co drugi rząd zazębia się o klocek dalej, lewe odjeżdżają w lewo, prawe w prawo
local OTWARCIE, POZNO = 0.62, { 0, 0.16, 0.05, 0.2, 0.08, 0.13 }
local function rozbij()
	if maMaly and ostryOd == nil then for _, m in mur do zObrazem(m, false) end end
	if ostryOd and not zlozone then for _, m in mur do if not m.jest then zObrazem(m, true) end end end
	for _, m in mur do
		local x0, x1 = floor(m.k / KOLUMN * sx + 0.5), floor((m.k + 1) / KOLUMN * sx + 0.5)
		local y0, y1 = floor(m.r / RZEDOW * sy + 0.5), floor((m.r + 1) / RZEDOW * sy + 0.5)
		m.lewy = m.k < 4 + (if m.r % 2 == 0 then 1 else -1)
		m.x, m.y = x0, y0
		m.n.Size, m.n.Position, m.n.ZIndex, m.n.Visible, m.n.BackgroundTransparency = UO(x1 - x0, y1 - y0), UO(x0, y0), 5, true, 0
		local g = max(2, floor(sy / 260 + 0.5)) -- fugi: jasna góra, ciemny dół i bok
		pole(m.n, 0, 0, x1 - x0, g, BIEL, 2)
		pole(m.n, 0, y1 - y0 - g, x1 - x0, g, ATRAMENT, 3)
		pole(m.n, x1 - x0 - g, 0, g, y1 - y0, ATRAMENT, 3)
		if m.k == (if m.r % 2 == 0 then 4 else 2) or m.k == (if m.r % 2 == 0 then 5 else 3) then -- brzeg drzwi: dwie wypustki
			local w = floor((y1 - y0) / 7)
			for j = 1, 2 do
				local wy = floor((y1 - y0) * (0.12 + 0.44 * (j - 1)))
				local p = pole(m.n, if m.lewy then x1 - x0 else -w, wy, w, 2 * w, ATRAMENT, 1)
				pole(p, if m.lewy then 0 else g, g, w - g, 2 * w - 2 * g, ZLOTO, 1)
			end
		end
	end
	for _, x in { male, duze[1], duze[2], duze[3], duze[4], tlo } do x.Visible = false end
end

---------------------------------------------------------------- ruch
local pokazane, zapalone, ostatni = 0, 0, -9
local rada, radaOd = Random.new():NextInteger(1, #PORADY), -9
local wyjscie, wyjscieOd
local polaczenie
local function koniec()
	if polaczenie then polaczenie:Disconnect() end
	gui:Destroy()
	wierzch:Destroy()
end
local function klatka(dt)
	local t = os.clock()
	local w = t - OD
	-- postęp: tylko do przodu
	local a = gui:GetAttribute("Koniec")
	local cel = WAGI.obraz * pobrane / 4 + (if game:IsLoaded() then WAGI.gra else 0) + WAGI.krok * (gui:GetAttribute("Krok") or 0) + WAGI.obrazki * (gui:GetAttribute("Obrazki") or 0)
	if a or w > LIMIT then cel = 1 end
	pokazane = max(pokazane, if cel >= 1 then 1 else pokazane + (cel - pokazane) * (1 - exp(-7 * dt)))
	local n = floor(pokazane * KLOCKOW + 0.02)
	if n > zapalone then
		for i = zapalone + 1, n do klocki[i].Visible = true end
		zapalone, ostatni = n, t
	end
	ileT.Text = "LOADING " .. floor(pokazane * 100 + 0.5) .. "%"
	-- obraz lekko płynie
	if not wyjscie then
		if ostryOd and not zlozone then skladaj(t) end
		scena.Position = UO(lx + luzX * 0.9 * sin(w * 0.42), ly + luzY * 0.9 * sin(w * 0.31 + 0.7))
	end
	-- litery: wpadają jedna po drugiej, potem co parę sekund przebiega po nich fala
	for i, l in litery do
		local q = min(1, max(0, w - 0.05 * (i - 1)) / 0.32)
		local fala = max(0, 1 - abs((w - 1.2) % 3.2 - 0.09 * i) / 0.16)
		l.n.Position = UO(l.x, l.y - 60 * (1 - q) ^ 2 + (if q >= 1 then -3 * fala else 0))
	end
	-- piłka: toczy się z postępem i podskakuje; pod nią pasek
	local faza = w * 1.7
	local skok = abs(sin(math.pi * faza))
	pilka.Position = UO(max(14, pokazane * DLUGI), -84 - 26 * skok)
	local o = floor(w * 7) % 4 + 1
	for i, p in obroty do p.Visible = i == o end
	-- porady
	if t - radaOd > 3.6 then
		rada, radaOd = rada % #PORADY + 1, t
		radaT.Text = PORADY[rada]
	end
	radaT.Position = UO(DLUGI / 2, -18 + 10 * max(0, 1 - (t - radaOd) / 0.16) ^ 2)
	-- wyjście
	if cel >= 1 and not wyjscie then
		wyjscie, wyjscieOd = true, t
		rozbij()
	end
	if wyjscie then
		local x = (t - wyjscieOd) / OTWARCIE
		for _, m in mur do
			local q = math.clamp((x - POZNO[m.r + 1]) / 0.8, 0, 1) ^ 2
			m.n.Position = UO(floor(m.x + (if m.lewy then -1 else 1) * q * gui.AbsoluteSize.X * 0.95 + 0.5), m.y)
		end
		local z = min(1, x / 0.55) ^ 2 -- nazwa odlatuje w górę, pasek w dół
		tytul.Position = UO(tytul.Position.X.Offset, 12 - 260 * z * tytulS.Scale / 2)
		dol.Position = UDim2.new(0.5, 0, 1, 170 * z * dolS.Scale)
		if x >= 1.02 then koniec() end
	end
end
polaczenie = RunService.RenderStepped:Connect(klatka)
-- gdyby ruch się zaciął na błędzie, ekran i tak nie może zostać na zawsze
task.delay(LIMIT + 3, function() if gui.Parent then koniec() end end)
gui:GetAttributeChangedSignal("Koniec"):Connect(function() task.delay(2.5, function() if gui.Parent then koniec() end end) end)
