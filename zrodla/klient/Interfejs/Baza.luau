-- Zestaw interfejsu w stylu MIX: części z arkusza (Atlas), napisy, przyciski, paski, okno, sterowanie.
-- Piksel rysunku = 4 jednostki (B.U), w ikonach 2. Część bez podanego Size ma swój wymiar; rodzina (guzG, karta…, okno, slot) dobiera rozmiar najbliższy Size.
-- Napis: Px = ile jednostek ma piksel litery (3 treść, 4 nazwy i przyciski, 5–6 tytuły); wysokość pola to zawsze B.WIERSZ × Px. Wszystkie litery zmniejsza naraz PISMO.
local TweenService = game:GetService("TweenService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local OBR = require(Crycket:WaitForChild("Grafiki"))
local ATLAS = require(Crycket:WaitForChild("Atlas"))
local RGB, UO, US, U2, V2 = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new
local min, max = math.min, math.max
local B = { U = 4 }
local CZCIONKA = "rbxassetid://12187371840" -- Silkscreen
B.FONT, B.FONTB = Font.new(CZCIONKA, Enum.FontWeight.Regular), Font.new(CZCIONKA, Enum.FontWeight.Bold)
B.BIEL, B.ATRAMENT, B.SZARY, B.LILA = RGB(255, 252, 244), RGB(36, 26, 78), RGB(150, 144, 178), RGB(206, 190, 255)
B.ZLOTO, B.ZIELEN, B.CZERWIEN, B.BLEKIT = RGB(255, 222, 96), RGB(150, 240, 110), RGB(255, 128, 120), RGB(150, 220, 255)
local PISMO = 8 / 9 -- wszystkie litery o jedną dziewiątą mniejsze (Paweł, 25.12.2026); Px w kodzie zostaje umowne, szerokości i wysokości pól już to uwzględniają
local WIERSZ = 12.5 * PISMO -- wysokość pola napisu w pikselach litery (Silkscreen: wiersz 10.24, wielka litera 5; reszta to zapas na dole, dzięki któremu wielkie litery stoją na środku)
B.WIERSZ = WIERSZ

function B.nowy(klasa, wl, rodzic)
	local x = Instance.new(klasa)
	for k, v in wl do x[k] = v end
	x.Parent = rodzic
	return x
end
local nowy = B.nowy
function B.ramka(rodzic, wl)
	local n = nowy("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 }, rodzic)
	for k, v in wl do n[k] = v end
	return n
end

---------------------------------------------------------------- napisy
-- szerokość znaku w pikselach litery, z odstępem; reszta 6
local ZNAK = { ["1"] = 5, [" "] = 4, ["."] = 3, [","] = 4, [":"] = 3, [";"] = 4, ["!"] = 3, ["'"] = 3, ["·"] = 3, ["%"] = 7, ["+"] = 7, ["*"] = 7, ["#"] = 7 }
for _, w in { { 3, "I" }, { 5, "EFLTZ\"/-=×<>" }, { 4, "[]()" }, { 7, "MNVWXY@" } } do for _, c in utf8.codes(w[2]) do ZNAK[utf8.char(c)] = w[1] end end
function B.szer(tekst, px, grube) -- szerokość napisu w jednostkach, bez czekania na silnik
	local s = 0
	for _, c in utf8.codes(tekst:gsub("<[^>]*>", ""):upper()) do
		local z = utf8.char(c)
		s += (ZNAK[z] or 6) + (if grube and z ~= " " then 1 else 0)
	end
	return s * px * PISMO
end
function B.szerokosc(tekst, wys, grube) return B.szer(tekst, wys / WIERSZ, grube) end -- dla pola o tej wysokości
-- najmniejsza szerokość (w pikselach litery), przy której tekst łamie się na dwa wiersze
function B.dwa(tekst)
	local naj, od = B.szer(tekst, 1), 0
	while true do
		od = tekst:find(" ", od + 1, true)
		if not od then return naj end
		naj = min(naj, max(B.szer(tekst:sub(1, od - 1), 1), B.szer(tekst:sub(od + 1), 1)))
	end
end
-- liczba ze skrótem: litery K, M, B, T, Qa, Qi i Sx są złote, bo w tej czcionce B wygląda prawie jak 8
function B.pisz(n, tekst)
	for _, wzor in { "(%d)([KMBT])%f[%A]", "(%d)(Q[aAiI])%f[%A]", "(%d)(S[xX])%f[%A]" } do tekst = tekst:gsub(wzor, '%1<font color="#FFDE60">%2</font>') end
	n.RichText, n.Text = true, tekst
end
-- { Text, Px, Szer (gdy napis się zmienia; bez tego z pomiaru), Do = "Left"|"Right", Grube, Obrys (0 = bez), reszta jak w TextLabel }. Zamiast Px może być Size.
-- Do ustawia też AnchorPoint: Position to wtedy lewy albo prawy koniec napisu.
function B.napis(rodzic, wl)
	local n = nowy("TextLabel", { BackgroundTransparency = 1, FontFace = if wl.Grube then B.FONTB else B.FONT, TextColor3 = B.BIEL, TextScaled = true, AnchorPoint = V2(0.5, 0.5) }, rodzic)
	nowy("UIPadding", { PaddingBottom = UDim.new(0.18, 0) }, n)
	if wl.Px then n.Size = UO(wl.Szer or B.szer(wl.Text or "", wl.Px, wl.Grube) + 2 * wl.Px, WIERSZ * wl.Px) end
	if wl.Do then n.AnchorPoint, n.TextXAlignment = V2(if wl.Do == "Left" then 0 else 1, 0.5), Enum.TextXAlignment[wl.Do] end
	for k, v in wl do if k ~= "Px" and k ~= "Szer" and k ~= "Do" and k ~= "Grube" and k ~= "Obrys" then n[k] = v end end
	local px = n.Size.Y.Offset / WIERSZ * PISMO -- grubszy obrys niż piksel litery zlałby litery
	local g = if px > 0 then min(wl.Obrys or px, px) else wl.Obrys or 3
	if g > 0 then nowy("UIStroke", { Color = B.ATRAMENT, Thickness = g, LineJoinMode = Enum.LineJoinMode.Miter }, n) end
	return n
end

-- napis w warstwie świata, której nic nie skaluje: px to piksel litery w punktach ekranu; obrys idzie za nim
function B.pismo(n, px)
	px = math.min(px, 9.7 / PISMO) -- Roblox nie rysuje pisma większego niż 100, a obrys rósłby dalej
	n.Size = UO(B.szer(n.Text, px) + 4 * px, WIERSZ * px)
	n.UIStroke.Thickness = px * PISMO
end

-- jak B.napis z Px, ale piksel litery ma zawsze dokładnie Px jednostek: szersze pole (Szer) nie powiększa liter, a za wąskie ich nie zmniejsza
function B.rowny(rodzic, wl)
	wl.TextScaled, wl.TextSize = false, 10.24 * PISMO * wl.Px -- Silkscreen: piksel to 1/8 em, a TextSize to cały wiersz, 1.28 em
	local n = B.napis(rodzic, wl)
	n.TextWrapped = false -- TextScaled włącza zawijanie i samo go nie wyłącza; silnik rysuje litery o włos szersze niż B.szer, więc ostatnie słowo spadało do niewidocznego wiersza
	return n
end

-- barwa rzadkości na napisie albo białym obrazku. Od PRIMAL w górę jest dwubarwna: górna połowa jednym kolorem, dolna drugim, bez płynnego przejścia (piksele). rz: wpis z Katalog.RZADKOSCI, biel: ile rozjaśnić (0–1)
local BIALY = Color3.new(1, 1, 1)
local function dwie(a, b) return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.47, a), ColorSequenceKeypoint.new(0.48, b), ColorSequenceKeypoint.new(1, b) }) end
local function pole(n) return if n:IsA("TextLabel") then "TextColor3" else "ImageColor3" end
function B.barwaRz(n, rz, biel)
	local g = n:FindFirstChild("Dwie")
	if not rz.kolor2 then
		if g then g.Enabled = false end
		n[pole(n)] = rz.kolor:Lerp(B.BIEL, biel or 0)
		return
	end
	g = g or nowy("UIGradient", { Name = "Dwie", Rotation = 90 }, n)
	g.Color, g.Enabled = dwie(rz.kolor:Lerp(B.BIEL, biel or 0), rz.kolor2:Lerp(B.BIEL, biel or 0)), true
	n[pole(n)] = BIALY -- gradient mnoży barwę, więc pod nim musi być biel
end
function B.jednaBarwa(n, kolor) -- z powrotem zwykły napis (ten sam napis pokazuje raz rzadkość, raz co innego)
	local g = n:FindFirstChild("Dwie")
	if g then g.Enabled = false end
	n[pole(n)] = kolor
end

---------------------------------------------------------------- obrazy z atlasu
local RODZINY = {} -- [nazwa] = { { klucz, szerokość, wysokość } } w jednostkach
for k, a in ATLAS do
	local n = k:match("^(.+)_%d+x%d+$")
	if n then
		RODZINY[n] = RODZINY[n] or {}
		table.insert(RODZINY[n], { k, a[4], a[5] })
	end
end
function B.rozmiar(nazwa, szer, wys) -- → szerokość, wysokość części w jednostkach, klucz w atlasie; w rodzinie rozmiar najbliższy podanemu
	local a = ATLAS[nazwa]
	if a then return a[4] * a[6], a[5] * a[6], nazwa end
	local naj, ile
	for _, r in RODZINY[nazwa] or {} do
		local x = math.abs(r[2] - (szer or 1e4)) + 3 * math.abs(r[3] - (wys or 56))
		if not naj or x < ile or x == ile and r[1] < naj[1] then naj, ile = r, x end
	end
	if naj then return naj[2], naj[3], naj[1] end
	return nil
end
local function wstaw(n, obraz, x, y, w, h) n.Image, n.ImageRectOffset, n.ImageRectSize = obraz, V2(x, y), V2(w, h) end
-- podmienia obraz; w rodzinie od razu ustawia dokładny rozmiar najbliższy obecnemu, przy `swoj` każda część dostaje swój wymiar
function B.dajObraz(n, nazwa, swoj)
	local s = n.Size
	local w, h, klucz = B.rozmiar(nazwa, s.X.Offset, s.Y.Offset)
	local a = ATLAS[klucz]
	local cien = n:FindFirstChild("Cien")
	for _, x in { n, cien } do
		if a then
			x.ResampleMode = Enum.ResamplerMode.Pixelated
			wstaw(x, OBR[a[1]], a[2], a[3], a[4], a[5])
		else
			wstaw(x, OBR[nazwa] or "", 0, 0, 0, 0)
		end
	end
	if a and (swoj == true or klucz ~= nazwa and s.X.Scale == 0 and s.Y.Scale == 0) then n.Size = UO(w, h) end
end
-- ikony i zwykłe części: bez Size mają swój wymiar; Size tylko wtedy, gdy obrazek ma się w czymś zmieścić
local function ustawObraz(n, nazwa, wl)
	for k, v in wl do n[k] = v end
	B.dajObraz(n, nazwa, not wl.Size)
	return n
end
function B.obraz(rodzic, nazwa, wl)
	return ustawObraz(nowy("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ScaleType = Enum.ScaleType.Fit }, rodzic), nazwa, wl or {})
end
-- przycisk z części: wciśnięty schodzi o piksel rysunku i ciemnieje, pod myszą lekko jaśnieje, na padzie ma jasną ramkę
local WYBOR = nowy("Frame", { Name = "Wybor", BackgroundTransparency = 1, Position = UO(-3, -3), Size = U2(1, 6, 1, 6), ZIndex = 20 })
local ramkaPada = nowy("UIStroke", { Color = B.BIEL, Thickness = 4, LineJoinMode = Enum.LineJoinMode.Miter }, WYBOR)
TweenService:Create(ramkaPada, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 6 }):Play() -- pulsuje, a wybrany kafelek ma stałą złotą ramkę
local LEKKO, WCALE, MOCNO = 0.93, 1, 0.72 -- przezroczystość ciemnej nakładki: zwykły, pod myszą, wciśnięty
local function wcisk(n, skad) -- skad: przycisk albo pole na palec, które go wciska
	local cien = n.Cien
	local przed
	local function w_dol()
		if przed then return end
		przed, cien.ImageTransparency = n.Position, MOCNO
		n.Position += UO(0, B.U)
	end
	local function w_gore(x)
		if przed and n.Position == przed + UO(0, B.U) then n.Position = przed end -- w międzyczasie ktoś mógł go przestawić
		przed, cien.ImageTransparency = nil, x
	end
	skad.MouseEnter:Connect(function() w_gore(WCALE) end)
	skad.MouseLeave:Connect(function() w_gore(LEKKO) end)
	skad.InputBegan:Connect(function(w) if w.UserInputType == Enum.UserInputType.MouseButton1 or w.UserInputType == Enum.UserInputType.Touch or w.KeyCode == Enum.KeyCode.ButtonA then w_dol() end end)
	skad.InputEnded:Connect(function(w) if przed then w_gore(if w and w.UserInputType == Enum.UserInputType.MouseButton1 then WCALE else LEKKO) end end)
end
function B.guzik(rodzic, nazwa, wl)
	local n = nowy("ImageButton", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false, SelectionImageObject = WYBOR }, rodzic)
	nowy("ImageLabel", { Name = "Cien", BackgroundTransparency = 1, Size = US(1, 1), ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.new(), ImageTransparency = LEKKO, ZIndex = 0 }, n)
	ustawObraz(n, nazwa, wl or {})
	wcisk(n, n)
	return n
end
-- niewidoczne pole na palec, gdy przycisk jest mały: na najmniejszym telefonie 72 jednostki to ok. 44 piksele
function B.palec(n, szer, wys)
	local p = nowy("TextButton", { Name = "Palec", Text = "", BackgroundTransparency = 1, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(max(szer or 72, n.Size.X.Offset), max(wys or 72, n.Size.Y.Offset)), ZIndex = 9 }, n)
	wcisk(n, p)
	return p
end
function B.klik(n, f) -- kliknięcie w przycisk albo w jego pole na palec
	n.Activated:Connect(f)
	local p = n:FindFirstChild("Palec")
	if p then p.Activated:Connect(f) end
	return n
end

---------------------------------------------------------------- gotowe elementy
local function reszta(n, w, bez) for k, v in w do if not bez[k] then n[k] = v end end return n end -- przepisuje zwykłe pola, bez naszych
-- { Name, Barwa = "G" zielony | "O" pomarańczowy | "C" czerwony | "B" niebieski | "Z" złoty | "S" szary, Szer, Wys (14 = średni, 11 niski, 17 wysoki; piksele rysunku),
--   Tekst, Px, Ikona, Klawisz, Klik, reszta jak w ImageButton } → przycisk; dzieci: Napis, Ikona, Klawisz. Ikona i napis stoją razem na środku.
function B.przycisk(rodzic, w)
	local wl = reszta({}, w, { Barwa = 1, Szer = 1, Wys = 1, Tekst = 1, Px = 1, Ikona = 1, Klawisz = 1, Klik = 1 })
	local wys = (w.Wys or 14) * B.U
	wl.Size = UO((w.Szer or 34) * B.U, wys)
	local n = B.guzik(rodzic, "guz" .. (w.Barwa or "G"), wl)
	local szer, y = n.Size.X.Offset, 0.52 -- środek gładkiego pola, bez wypustek i dolnych klocków
	local lewy = if w.Klawisz then 40 else 0
	if w.Klawisz then B.klawisz(n, w.Klawisz, { Name = "Klawisz", Position = U2(0, 28, y, 0) }) end
	local ikS = if w.Ikona then B.rozmiar(w.Ikona) + 6 else 0
	local px = w.Px or 4
	local t = w.Tekst or ""
	local miejsce = szer - lewy - ikS - 20
	local tS = min(B.szer(t, px) + 2 * px, miejsce)
	local x = lewy + (szer - lewy - ikS - tS) / 2
	if w.Ikona then B.obraz(n, w.Ikona, { Name = "Ikona", AnchorPoint = V2(0, 0.5), Position = U2(0, x, y, 0) }) end
	if w.Tekst then B.pisz(B.napis(n, { Name = "Napis", Text = t, Px = px, Szer = tS, Position = U2(0, x + ikS + tS / 2, y, 0) }), t) end
	if w.Klik then B.klik(n, w.Klik) end
	return n
end
-- klawisz z literą (30 × 28) albo słowem (56 × 28) → obraz, napis
function B.klawisz(rodzic, tekst, wl)
	wl.Size = nil
	local k = B.obraz(rodzic, if #tekst > 1 then "klawiszD" else "klawisz", wl)
	local t = B.napis(k, { Text = tekst, Px = if #tekst > 1 then 2 else 3, Szer = k.Size.X.Offset, Obrys = 0, TextColor3 = B.ATRAMENT, Position = US(0.5, 0.39), ZIndex = k.ZIndex + 1 })
	return k, t
end
-- pasek postępu wysoki na 40: { Szer (jednostki, wielokrotność 4, od 60 do 704), Barwa = "G"|"Z", reszta jak w Frame }
-- → { dom, ustaw(x od 0 do 1), szerokosc(jednostki) }. Nic się nie rozciąga: długie obrazki przycina okienko.
function B.pasek(rodzic, w)
	local p = { x = 0 }
	local dom = B.ramka(rodzic, { AnchorPoint = V2(0.5, 0.5) })
	reszta(dom, w, { Szer = 1, Barwa = 1 })
	local l = B.ramka(dom, { Name = "Rama", Size = U2(1, -16, 1, 0), ClipsDescendants = true })
	B.obraz(l, "pasek", { AnchorPoint = V2(0, 0) })
	B.obraz(dom, "pasekk", { Name = "Koniec", AnchorPoint = V2(1, 0), Position = US(1, 0) })
	local o = B.ramka(dom, { Name = "Wypelnienie", Position = UO(8, 8), ClipsDescendants = true, ZIndex = 2 })
	B.obraz(o, "wyp" .. (w.Barwa or "G"), { AnchorPoint = V2(0, 0) })
	p.dom, p.wyp = dom, o
	function p.ustaw(x)
		p.x = math.clamp(x, 0, 1)
		local s = math.floor((dom.Size.X.Offset - 16) * p.x / B.U + 0.5) * B.U
		o.Size, o.Visible = UO(if x > 0 then max(s, B.U) else 0, 24), x > 0
	end
	function p.szerokosc(u)
		dom.Size = UO(math.floor(u / B.U) * B.U, 40)
		p.ustaw(p.x)
	end
	p.szerokosc(w.Szer or 240)
	return p
end
-- pastylka licznika: { Ikona, Tekst, Szer = 34|44|54 (piksele rysunku), TextColor3, reszta jak w ImageLabel } → obraz; .Napis.Text to liczba
function B.licznik(rodzic, w)
	local n = B.obraz(rodzic, "licznik", { Size = UO((w.Szer or 44) * B.U, 48) })
	reszta(n, w, { Szer = 1, Ikona = 1, Tekst = 1, TextColor3 = 1 })
	local lewy = 16
	if w.Ikona then
		B.obraz(n, w.Ikona, { Name = "Ikona", Position = U2(0, 20, 0.5, 0), ZIndex = 2 })
		lewy = 24 + B.rozmiar(w.Ikona) / 2
	end
	B.napis(n, { Name = "Napis", Text = w.Tekst or "", Px = 4, Do = "Left", Position = U2(0, lewy, 0.54, 0), Szer = n.Size.X.Offset - lewy - 12, TextColor3 = w.TextColor3 or B.BIEL, ZIndex = 2 })
	return n
end
-- karta na liście, 760 × 80 albo 108 (Wys = 27): { Name, Kolor = "Green"|"Blue"|"Pink"|"Gold", Ikona, Nazwa, Opis = { { ikona, tekst, barwa } }, Guzik = opis przycisku bez Position, reszta jak w ImageLabel }
-- → karta, przycisk. Nazwa mieści się do 24 liter, opis stoi pod nią.
function B.karta(rodzic, w)
	local n = B.obraz(rodzic, "karta" .. w.Kolor, { AnchorPoint = V2(0, 0), Size = UO(760, (w.Wys or 20) * B.U) })
	reszta(n, w, { Wys = 1, Kolor = 1, Ikona = 1, Nazwa = 1, Opis = 1, Guzik = 1 })
	if w.Ikona then B.obraz(n, w.Ikona, { Name = "Ikona", Position = UO(if w.Wys == 27 then 54 else 40, n.Size.Y.Offset / 2 - 2), ZIndex = 2 }) end
	local lewy = if w.Wys == 27 then 114 else 86
	B.napis(n, { Name = "Nazwa", Text = w.Nazwa:upper(), Px = 4, Grube = true, Do = "Left", Position = UO(lewy, 29), ZIndex = 2 })
	local x = lewy
	for _, o in w.Opis or {} do
		if o[1] then
			B.obraz(n, o[1], { AnchorPoint = V2(0, 0.5), Position = UO(x, 59), ZIndex = 2 })
			x += B.rozmiar(o[1]) + 6
		end
		B.napis(n, { Text = o[2], Px = 4, Do = "Left", Position = UO(x, 59), ZIndex = 2, TextColor3 = o[3] or B.BIEL })
		x += B.szer(o[2], 4) + 20
	end
	if not w.Guzik then return n end
	w.Guzik.Name, w.Guzik.AnchorPoint, w.Guzik.Position, w.Guzik.ZIndex = "Guzik", V2(1, 0.5), UO(748, if w.Wys == 27 then 36 else 42), 3
	local g = B.przycisk(n, w.Guzik)
	B.palec(g)
	return n, g
end
-- okno: { Name, Tytul, Szer = 220, Wys = 108 (piksele rysunku), Monety = true, reszta jak w ImageLabel }
-- → { rama, sk (UIScale), tytul, zamknij, monety (napis), pelna (wysokość z wystającym tytułem) }. Granatowy środek zaczyna się w (40, 44) i ma Szer × 4 − 80 na Wys × 4 − 88.
function B.okno(rodzic, w)
	local s, h = (w.Szer or 220) * B.U, (w.Wys or 108) * B.U
	local rama = B.obraz(rodzic, "okno", { Name = w.Name or "Rama", Position = U2(0.5, 0, 0.5, 14), Size = UO(s, h), Selectable = false, SelectionGroup = true })
	for _, k in { "Up", "Down", "Left", "Right" } do rama["SelectionBehavior" .. k] = Enum.SelectionBehavior.Stop end
	nowy("TextButton", { Name = "Tlo", Text = "", BackgroundTransparency = 1, Size = US(1, 1), AutoButtonColor = false, Selectable = false, ZIndex = 0 }, rama) -- klik w okno nie idzie pod spód
	local o = { rama = rama, sk = nowy("UIScale", {}, rama), pelna = h + 28 }
	local tab = B.obraz(rama, "tablK_100x18", { Name = "Tablica", Position = U2(0.5, 0, 0, 8), ZIndex = 5 })
	o.tytul = B.napis(tab, { Name = "Tytul", Text = w.Tytul or "", Px = 5, Grube = true, Szer = 368, Position = US(0.5, 0.54), TextColor3 = B.ZLOTO, ZIndex = 2 })
	o.zamknij = B.guzik(rama, "BtnClose", { Name = "Zamknij", Position = U2(1, -18, 0, 18), ZIndex = 6 })
	B.palec(o.zamknij, 84, 84)
	if w.Monety then o.monety = B.licznik(rama, { Name = "Pieniadze", Ikona = "moneta_m", Position = UO(120, 14), ZIndex = 5 }).Napis end
	return o
end
function B.przewijana(rodzic, wl) -- lista z kwadratowym suwakiem; wymiar i Position podaje wołający
	local l = nowy("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = RGB(255, 204, 40), ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Selectable = false }, rodzic)
	for _, k in { "TopImage", "MidImage", "BottomImage" } do l[k] = "rbxasset://textures/ui/Scroll/scroll-middle.png" end -- bez zaokrąglonych końców
	for k, v in wl do l[k] = v end
	return l
end

-- skala całego interfejsu: na komputerze i tablecie co ćwierć, żeby piksele rysunku były równe; telefon ma gęsty ekran i bierze dokładną
function B.skala(ekran)
	local s = math.clamp(min(ekran.Y / 580, ekran.X / 960), 0.62, 1.6)
	return if s < 1 then s else math.floor(s * 4) / 4
end

---------------------------------------------------------------- ruch
function B.podskok(x, od)
	local sk = x:FindFirstChildOfClass("UIScale") or nowy("UIScale", {}, x)
	sk.Scale = od
	TweenService:Create(sk, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
function B.drgnij(x)
	if x:GetAttribute("Drga") then return end -- drugie zapamiętałoby przesunięte miejsce i karta już by tak została
	x:SetAttribute("Drga", true)
	local p = x.Position
	task.spawn(function()
		for q = 1, 10 do
			x.Position = p + UO(8 * math.sin(q * 1.9) * (1 - q / 10), 0)
			task.wait()
		end
		x.Position = p
		x:SetAttribute("Drga", nil)
	end)
end

---------------------------------------------------------------- sterowanie: te same akcje z klawiatury, pada i dotyku
B.konteksty = {} -- klawiszy I, O i strzałek nie używać: domyślna kamera Robloxa zabiera je pierwsza, przy każdej wadze (sprawdzone w grze 27.12.2026)
function B.kontekst(nazwa, waga)
	local k = nowy("InputContext", { Name = nazwa, Priority = waga, Enabled = false }, nil)
	B.konteksty[nazwa] = k
	return k
end
function B.akcja(kon, nazwa, klawisze, przycisk) -- pole na palec przycisku działa tak samo jak przycisk
	local a = nowy("InputAction", { Name = nazwa, Type = Enum.InputActionType.Bool }, kon)
	for _, k in klawisze do nowy("InputBinding", { KeyCode = k }, a) end
	for _, x in { przycisk, przycisk and przycisk:FindFirstChild("Palec") } do nowy("InputBinding", { UIButton = x }, a) end
	return a.Pressed
end
return B
