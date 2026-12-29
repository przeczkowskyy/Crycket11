-- Ekran ładowania: kotek z arkusza na cały ekran, nazwa gry z klocków, pasek z klocków w barwach jedenastu krain, tocząca się piłka i porady.
-- Stoi w ReplicatedFirst, więc rusza jako pierwszy i nie wolno mu czekać na nic z ReplicatedStorage: barwy, czcionkę i adresy obrazków ma u siebie (adresy wpisuje narzedzia/mix/ui.py, a po wgraniu narzedzia/wgraj_obrazki.py).
-- Obraz: najpierw fioletowe klocki, potem ta sama scena w dużych pikselach (Start0, 20 KB), na końcu ostra, składana klocek po klocku (Start1–4; po 1024, bo większe Roblox zmniejsza).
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
	Logo = "rbxassetid://126579508441663",
	Start0 = "rbxassetid://140356348733707",
	Start1 = "rbxassetid://139069387556799",
	Start2 = "rbxassetid://94220960090779",
	Start3 = "rbxassetid://74885660009975",
	Start4 = "rbxassetid://105755626359445",
}
local CZCIONKA = Font.new("rbxassetid://12187371840", Enum.FontWeight.Bold) -- Silkscreen, ta sama co w całej grze
local LIMIT = 60 -- najdłużej tyle sekund od wejścia do gry
local WAGI = { obraz = 0.10, gra = 0.25, krok = 0.45, obrazki = 0.20 }
local W, H = 2016, 1134 -- cały obraz; kawałek ma jeszcze po 8 pikseli sąsiada z każdej strony
local KOT_Y, STOPY = 0.215, 0.80 -- czubki uszu kotka i stopy na obrazie: nazwa stoi nad jednymi, pasek pod drugimi
local SRODEK = 0.63 -- ten ułamek szerokości obrazu stoi na środku ekranu: na iPadzie zostaje cały kotek z piłką
local ZAPAS = 0.02 -- o tyle ekranu obraz jest większy z każdej strony, żeby mógł lekko płynąć
local KOLUMN, RZEDOW = 8, 6 -- mur: na każdy kawałek obrazu przypada 4 × 3 klocki
local ATRAMENT, BIEL, ZLOTO = RGB(36, 26, 78), RGB(255, 252, 244), RGB(255, 206, 44)
local MUR = { RGB(74, 44, 142), RGB(82, 50, 154) }
local KRAINY = { -- w kolejności z Katalog.STREFY
	RGB(104, 212, 74), RGB(255, 200, 60), RGB(255, 128, 200), RGB(48, 204, 214), RGB(255, 112, 36), RGB(140, 92, 246),
	RGB(150, 228, 255), RGB(255, 60, 172), RGB(255, 240, 190), RGB(166, 226, 40), RGB(226, 48, 62),
}
local KLOCKOW = 22 -- w pasku, po dwa na krainę
local LOGO = { W = 1758, H = 220, { 1, 0, 0, 144, 190, 0, 15 }, { 1, 192, 0, 144, 190, 156, 15 }, { 1, 368, 0, 176, 190, 312, 15 }, { 1, 576, 0, 144, 190, 500, 15 }, { 1, 768, 0, 112, 190, 656, 15 }, { 2, 0, 192, 80, 110, 798, 0 }, { 2, 96, 192, 96, 110, 894, 0 }, { 2, 208, 192, 32, 110, 1006, 0 }, { 2, 256, 192, 96, 110, 1054, 0 }, { 2, 368, 192, 64, 110, 1166, 0 }, { 2, 512, 192, 80, 110, 1310, 0 }, { 2, 608, 192, 80, 110, 1406, 0 }, { 2, 704, 192, 80, 110, 1502, 0 }, { 2, 800, 192, 64, 110, 1598, 0 }, { 2, 880, 192, 80, 110, 1678, 0 }, { 3, 0, 302, 64, 110, 798, 110 }, { 3, 80, 302, 80, 110, 878, 110 }, { 3, 176, 302, 80, 110, 974, 110 }, { 3, 336, 302, 80, 110, 1134, 110 }, { 3, 432, 302, 96, 110, 1230, 110 }, { 3, 544, 302, 32, 110, 1342, 110 }, { 3, 592, 302, 96, 110, 1390, 110 }, { 3, 704, 302, 80, 110, 1502, 110 }, { 3, 800, 302, 64, 110, 1598, 110 }, { 3, 880, 302, 80, 110, 1678, 110 } } -- wiersz; x, y, szerokość, wysokość w C11Logo.png; x, y na ekranie (wypisuje narzedzia/mix/logo.py)
local PORADY = { -- prawdziwe zasady gry
	"RUN WITH THE BALL TO GROW YOUR LUCK",
	"MORE LUCK = RARER PETS",
	"MORE POWER THAN THE KEEPER? YOU ALWAYS SCORE",
	"PETS IN YOUR PEN EARN PAWS EVERY SECOND",
	"HIT THE GOLD SPOT IN TRAINING FOR DOUBLE POWER",
	"NOTEBOOKS TEACH YOU NEW SKILL SHOTS",
	"A BETTER GOAL GIVES MORE POWER PER KICK",
	"FASTER BOOTS FILL YOUR LUCK FASTER",
	"BIG PETS EARN MORE. INFINITE ONES EARN THE MOST",
	"GOLD, RUBY AND STELLAR PETS EARN MUCH MORE",
	"DEFENDERS STEAL THE BALL. RUN AROUND THEM!",
	"EQUIP BEST PUTS YOUR TOP EARNERS IN THE PEN",
	"EVERY LAND HAS A STRONGER KEEPER AND RARER PETS",
	"KEEPER A BIT STRONGER? TAP TAP TAP AND WIN!",
	"EVERY CAPSULE CAN HIDE ONE OF SIX SECRET PETS",
	"TAP A PET TWICE TO MOVE IT TO YOUR PEN",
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
local pasekR = nowy("ScreenGui", { Name = "WczytywaniePasek", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets, DisplayOrder = 1000 }, nil) -- pusty: mówi tylko, gdzie u góry kończą się ikony Robloxa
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

---------------------------------------------------------------- nazwa gry: litery z klocków to kawałki jednego obrazka, więc każda wpada osobno; „O” w SCORE to piłka
local tytul = pojemnik(wierzch, "Tytul")
local tytulS = nowy("UIScale", {}, tytul)
local zapas = napis(tytul, { Name = "Zapas", Text = "SCORE ANIME GOALS FOR ANIMALS", AnchorPoint = V2(0, 0), Size = UO(LOGO.W, LOGO.H), Visible = false }, 9.6) -- zwykłe litery, dopóki nie ma obrazka
local litery, wWierszu = {}, { 0, 0, 0 }
for i, p in ipairs(LOGO) do
	local r = p[1]
	wWierszu[r] += 1
	local j, pilka = wWierszu[r], i == 3
	litery[i] = {
		n = nowy("ImageLabel", { Name = "Litera" .. i, BackgroundTransparency = 1, Image = OBRAZ.Logo, ImageRectOffset = V2(p[2], p[3]), ImageRectSize = V2(p[4], p[5]), Visible = false, ZIndex = if pilka then 3 else 2 }, tytul),
		s = p[4], w = p[5], x = p[6], y = p[7], pilka = pilka,
		od = if pilka then 0.42 elseif r == 1 then 0.07 * (j - 1) else 0.3 + 0.16 * (r - 2) + 0.028 * (j - 1), -- kiedy spada: SCORE, piłka, potem oba wiersze
		hop = if pilka then 120 elseif r == 1 then 30 else 18, -- jak wysoko się odbija
	}
end

---------------------------------------------------------------- życie na obrazie (ułamki obrazu): klocki lecące ze smokami za piłką, iskry z wulkanu i mrugające gwiazdy
local zycie = pojemnik(scena, "Zycie", 6)
zycie.Size, zycie.Visible = US(1, 1), false
local iskry, gwiazdy = {}, {}
for i = 1, 16 do
	local lawa = i > 12
	local barwa = if lawa then RGB(255, 150, 40) else ({ RGB(255, 206, 44), RGB(96, 240, 255), RGB(255, 246, 150), RGB(255, 170, 40) })[i % 4 + 1]
	iskry[i] = {
		n = nowy("Frame", { Name = "Iskra", BorderSizePixel = 0, BackgroundColor3 = barwa, AnchorPoint = V2(0.5, 0.5) }, zycie),
		x = if lawa then 0.746 + 0.003 * i % 0.012 else 0.60 + 0.013 * (i % 5), y = if lawa then 0.21 else 0.775 - 0.022 * (i % 7),
		dx = if lawa then 0.02 * (i % 2 * 2 - 1) else 0.21 + 0.02 * (i % 4), dy = if lawa then -0.09 else 0.05 - 0.062 * (i % 5),
		duzy = if lawa then 0.0045 else 0.0065 + 0.0022 * (i % 4), od = i * 0.618034 % 1, tempo = 0.5 + 0.06 * (i % 5),
	}
end
for i, g in { { 0.872, 0.036, 15 }, { 0.969, 0.152, 15 }, { 0.764, 0.112, 9 }, { 0.819, 0.081, 8 }, { 0.908, 0.202, 9 }, { 0.734, 0.044, 8 } } do
	local n = pojemnik(zycie, "Gwiazda")
	n.Position = US(g[1], g[2])
	gwiazdy[i] = { n = n, a = nowy("Frame", { BorderSizePixel = 0, BackgroundColor3 = BIEL, AnchorPoint = V2(0.5, 0.5) }, n), b = nowy("Frame", { BorderSizePixel = 0, BackgroundColor3 = BIEL, AnchorPoint = V2(0.5, 0.5) }, n), d = g[3] / 1920, od = i * 0.37 }
end

---------------------------------------------------------------- pasek: 22 klocki, po dwa na krainę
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
	local c = KRAINY[(i - 1) // 2 + 1]
	local n = pole(dol, (i - 1) * KLOCEK, -74, KLOCEK, WYS, ATRAMENT, 5)
	pole(n, 0, 0, KLOCEK - 2, WYS, c, 1)
	pole(n, 0, 0, KLOCEK - 2, 4, c:Lerp(BIEL, 0.5), 2)
	pole(n, 0, WYS - 5, KLOCEK - 2, 5, c:Lerp(ATRAMENT, 0.35), 2)
	n.Visible = false
	klocki[i] = { n = n, blask = pole(n, 0, 0, KLOCEK - 2, WYS, BIEL, 3), od = 0 } -- nowy klocek zapala się na biało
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
local tytulX, tytulY = 0, 0
local function uloz()
	local e, b = gui.AbsoluteSize, wierzch.AbsoluteSize
	if e.X < 2 or b.X < 2 then return end
	luzX, luzY = ZAPAS * e.X, ZAPAS * e.Y
	local k = max((e.X + 2 * luzX) / W, (e.Y + 2 * luzY) / H)
	sx, sy = W * k, H * k
	lx = min(-luzX, max(e.X / 2 - SRODEK * sx, e.X + luzX - sx)) -- nie math.clamp: gdy obraz pasuje co do piksela, granice się mijają o ułamek i clamp zgłasza błąd
	local s = math.clamp(min(e.Y / 620, e.X / 960), 0.64, 2.4)
	local rog = wierzch.AbsolutePosition - gui.AbsolutePosition
	-- na szerokim ekranie widać tylko część wysokości: stopy stają nad paskiem, ale ważniejsze, żeby nad uszami kotka zmieściła się nazwa
	ly = min(-luzY, max(rog.Y + b.Y - 90 * s - STOPY * sy, 6 + 90 * s - KOT_Y * sy + luzY, e.Y + luzY - sy))
	scena.Size, scena.Position = UO(sx, sy), UO(lx, ly)
	-- nazwa: w jednym rzędzie nad uszami kotka, pod ikonami Robloxa albo obok nich, tam, gdzie wyjdzie większa; krain ani kotka nie zasłania
	local m = 12 * s
	local uszy, prawy = ly + luzY + KOT_Y * sy - 0.4 * m, rog.X + b.X - m
	local u = 0.12
	tytulX, tytulY = rog.X + m, rog.Y + 0.4 * m
	for _, p in { { tytulX, tytulY }, { max(tytulX, pasekR.AbsolutePosition.X - gui.AbsolutePosition.X + 8), max(6, 0.5 * m) } } do
		local x = min((prawy - p[1]) / LOGO.W, (uszy - p[2]) / LOGO.H, 0.46 * s)
		if x > u then u, tytulX, tytulY = x, p[1], p[2] end
	end
	tytulX, tytulY = tytulX - rog.X, tytulY - rog.Y
	tytulS.Scale, tytul.Position = u, UO(tytulX, tytulY)
	dolS.Scale = min(s, (b.X - 40 * s) / (DLUGI + 24))
	radaT.Size = UO(b.X / dolS.Scale, 30)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(uloz)
wierzch:GetPropertyChangedSignal("AbsoluteSize"):Connect(uloz)
pasekR:GetPropertyChangedSignal("AbsolutePosition"):Connect(uloz)
gui.Parent, wierzch.Parent, pasekR.Parent = pg, pg, pg
uloz()
ReplicatedFirst:RemoveDefaultLoadingScreen() -- dopiero gdy nasz ekran już stoi

---------------------------------------------------------------- pobieranie obrazu: nieudane zaczyna się od nowa, a bez obrazu zostają klocki
local OD = os.clock()
local maMaly, ostryOd, logoOd, pobrane = false, nil, nil, 0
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
	pobierz({ litery[1].n }, function() logoOd = os.clock() end) -- 8 KB, wszystkie litery z jednego obrazka
end)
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
	male.Visible, zycie.Visible = false, true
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
	for _, x in { male, duze[1], duze[2], duze[3], duze[4], tlo, zycie } do x.Visible = false end
end

---------------------------------------------------------------- ruch
local pokazane, zapalone = 0, 0
local rada, radaOd = Random.new():NextInteger(1, #PORADY), -9
local wyjscie, wyjscieOd
local polaczenie
local function koniec()
	if polaczenie then polaczenie:Disconnect() end
	gui:Destroy()
	wierzch:Destroy()
	pasekR:Destroy()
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
		for i = zapalone + 1, n do klocki[i].n.Visible, klocki[i].od = true, t end
		zapalone = n
	end
	for i = max(1, zapalone - 6), zapalone do klocki[i].blask.BackgroundTransparency = min(1, (t - klocki[i].od) / 0.35) end
	ileT.Text = "LOADING " .. floor(pokazane * 100 + 0.5) .. "%"
	-- obraz lekko płynie
	if not wyjscie then
		if ostryOd and not zlozone then skladaj(t) end
		scena.Position = UO(lx + luzX * 0.9 * sin(w * 0.42), ly + luzY * 0.9 * sin(w * 0.31 + 0.7))
	end
	if zycie.Visible then
		for _, l in iskry do
			local p = (w * l.tempo + l.od) % 1
			local d = l.duzy * sx * min(1, 6 * p) * (1 - p) ^ 0.6
			l.n.Position, l.n.Size, l.n.Rotation = US(l.x + l.dx * p, l.y + l.dy * p - 0.03 * sin(math.pi * p)), UO(d, d), 300 * p
		end
		for _, g in gwiazdy do
			local d = g.d * sx * max(0, sin(w * 2.1 + g.od * 9)) ^ 3
			g.a.Size, g.b.Size = UO(2 * d, 0.42 * d), UO(0.42 * d, 2 * d)
		end
	end
	-- litery spadają jedna po drugiej i odbijają się, potem co parę sekund przebiega po nich fala, a piłka w „SCORE” podskakuje z obrotem
	zapas.Visible = logoOd == nil and w > 1.5
	if logoOd then
		local v = t - logoOd
		local f = (v - 2) % 3.4
		for _, l in litery do
			local q = v - l.od
			l.n.Visible = q > 0
			if q > 0 then
				local dy, kat, z = 0, 0, 0 -- wysokość, obrót i zgniecenie przy lądowaniu
				if q < 0.24 then
					dy = -640 * (1 - (q / 0.24) ^ 2)
				else
					local r = (q - 0.24) / (if l.pilka then 0.42 else 0.2)
					if r < 1 then dy = -l.hop * sin(math.pi * r) end
					z = 0.16 * max(0, 1 - (q - 0.24) / 0.08)
					if v > 2 and l.pilka then
						local g = math.clamp((f - 0.12) / 0.62, 0, 1)
						dy, kat = -76 * sin(math.pi * g), 360 * g
					elseif v > 2 then
						dy = -15 * max(0, 1 - abs(f - 0.8 * l.x / LOGO.W) / 0.15)
					end
				end
				l.n.Size, l.n.Position, l.n.Rotation = UO(l.s * (1 + z / 2), l.w * (1 - z)), UO(l.x - l.s * z / 4, l.y + dy + l.w * z), kat
			end
		end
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
		tytul.Position = UO(tytulX, tytulY - z * (420 * tytulS.Scale + 80))
		dol.Position = UDim2.new(0.5, 0, 1, 170 * z * dolS.Scale)
		if x >= 1.02 then koniec() end
	end
end
polaczenie = RunService.RenderStepped:Connect(klatka)
-- gdyby ruch się zaciął na błędzie, ekran i tak nie może zostać na zawsze
task.delay(LIMIT + 3, function() if gui.Parent then koniec() end end)
gui:GetAttributeChangedSignal("Koniec"):Connect(function() task.delay(2.5, function() if gui.Parent then koniec() end end) end)
