-- Interfejs całej gry: warstwy, dopasowanie do ekranu, przejścia. Części: Hud (stałe elementy), Poziom (pasek poziomu), Proba (koło w treningu), Okna (sklepy i plecak), Pety (zwierzaki w plecaku), Index (spis zwierzaków), Kafle (kafelki we wszystkich trzech), Pokaz (szczęście w locie, kapsuła), Bohater (ile goli do następnej nagrody), Nagrody (okno GOAL REWARDS), Dymek (co mówi przewodnik samouczka), Ksiega (notatnik), Admin (panel właściciela), Robux (sklep za Robux), Baza (klocki).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local B = require(script:WaitForChild("Baza"))
local Hud = require(script:WaitForChild("Hud"))
local Okna = require(script:WaitForChild("Okna"))
local Pety = require(script:WaitForChild("Pety"))
local Index = require(script:WaitForChild("Index"))
local Pokaz = require(script:WaitForChild("Pokaz"))
local Ksiega = require(script:WaitForChild("Ksiega"))
local Admin = require(script:WaitForChild("Admin"))
local Proba = require(script:WaitForChild("Proba"))
local Robux = require(script:WaitForChild("Robux"))
local Tapy = require(script:WaitForChild("Tapy"))
local Komplet = require(script:WaitForChild("Komplet"))
local Bohater = require(script:WaitForChild("Bohater"))
local Nagrody = require(script:WaitForChild("Nagrody"))
local US, U2, V2 = UDim2.fromScale, UDim2.new, Vector2.new
local min = math.min
local K = Enum.KeyCode
local I = { mnoznik = Hud.mnoznik, B = B }
GuiService.AutoSelectGuiEnabled = false -- Select na padzie otwiera plecak; Roblox zaznaczałby nim pierwszy przycisk na ekranie. Okna same ustawiają zaznaczenie

local function warstwa(nazwa, wciecia, kolejnosc)
	return B.nowy("ScreenGui", { Name = nazwa, ResetOnSpawn = false, ScreenInsets = wciecia, ClipToDeviceSafeArea = false, DisplayOrder = kolejnosc, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
end
local gui = warstwa("Crycket11", Enum.ScreenInsets.CoreUISafeInsets, 5)
local swiat = warstwa("Swiat", Enum.ScreenInsets.DeviceSafeInsets, 4) -- ten sam układ co WorldToViewportPoint, także na telefonie z wcięciem
local nad = warstwa("Strzalka", Enum.ScreenInsets.DeviceSafeInsets, 6) -- strzałka celu nad licznikami i wskaźnikiem
local przejscie = warstwa("Przejscie", Enum.ScreenInsets.None, 50)
przejscie.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") -- od razu, bo zasłania też wczytywanie

local hud, pokaz, ksiega = Hud.nowy(gui, swiat), Pokaz.nowy(gui, swiat), Ksiega.nowy(gui)
local okna, index, admin, robux, komplet, bohater, nagrody -- admin: tylko gdy serwer pozwala; robux: sklep za Robux
I.hud, I.pokaz, I.ksiega = hud, pokaz, ksiega
hud.cel.Parent = nad
I.proba = Proba.nowa(gui, swiat, hud) -- koło w treningu
hud.kolo = function()
	if I.proba.o.Visible then return I.proba.x, I.proba.d end
	return nil
end
hud.zajete = function() return I.proba.o.Visible or I.proba.brawo.Visible or I.proba.podpis.Visible end
for _, n in { I.proba.brawo, I.proba.podpis } do table.insert(hud.napisy, n) end

---------------------------------------------------------------- pomijanie skilla i losowania
local scena = B.ramka(gui, { Name = "Scena", Size = US(1, 1), Visible = false })
local kScena = B.kontekst("Scena", 2000)
local pomin = B.przycisk(scena, { Name = "Pomin", Barwa = "Z", Szer = 38, Tekst = "SKIP", Ikona = "dalej_m", AnchorPoint = V2(1, 0), Position = U2(1, -14, 0, 10) })
B.palec(pomin, 190, 96) -- palec łapie też miejsce dookoła: na najmniejszym telefonie ok. 120 × 60 punktów
I.pomin = B.akcja(kScena, "Pomin", { K.Q, K.ButtonB }, pomin)
I.tapy = Tapy.nowe(gui, swiat) -- „TAP TAP TAP!!!” w siłowaniu
local bezPomin = false
function I.pominWolno(tak) -- w czasie stukania i chwilę po nim nie ma czego pominąć, więc nikt nie zrobi tego niechcący; każda nowa scena zaczyna z przyciskiem
	if bezPomin == not tak then return end
	bezPomin = not tak
	pomin.Visible = tak
	kScena.Enabled = scena.Visible and tak
end

---------------------------------------------------------------- ekrany
local ekran = ""
function I.wOknie() return (okna ~= nil and okna.otwarte ~= nil) or (index ~= nil and index.otwarte) or (nagrody ~= nil and nagrody.otwarte) or (admin ~= nil and admin.otwarte) or (robux ~= nil and robux.otwarte) end
function I.torba() return if okna and okna.otwarte == "plecak" then okna.zakl else nil end -- otwarta zakładka plecaka; nil, gdy jest zamknięty
-- samouczek w oknie plecaka: w.rada = { zdanie na dolnym pasku okna, co świeci } (Samouczek.luau). Pierścień jest ten sam co na przyciskach gry
function I.rada(w)
	if not okna then return end
	local r = w.rada
	okna:rada(r and r[1])
	local cel = r and r[2]
	hud.wOknieO, hud.wOknieS = if not cel then nil elseif cel == "zamknij" then okna.zam elseif cel == "najlepsze" then okna.pety.naj else okna.zakladki[cel], if cel == "zamknij" then "lewo" else "dol"
	if hud.wOknieO then w.swieci = "okno" end
end
function I.dopieroZamkniete() return okna ~= nil and os.clock() - math.max(okna.zmiana or 0, index.zmiana or 0, nagrody.zmiana or 0, robux.zmiana or 0) < 0.2 end -- to samo naciśnięcie nie zamyka okna i nie robi jeszcze czegoś pod nim
local function ustaw()
	local wOknie = I.wOknie()
	hud:ekran(if wOknie or ekran == "scena" or ekran == "notatnik" then "" else ekran, wOknie)
	scena.Visible = ekran == "scena"
	kScena.Enabled = scena.Visible and not bezPomin
	local galka = not wOknie and (ekran == "lobby" or ekran == "boisko")
	if GuiService.TouchControlsEnabled ~= galka then GuiService.TouchControlsEnabled = galka end
	if admin then admin:pokazGuzik((ekran == "lobby" or ekran == "boisko") and okna.otwarte == nil and not index.otwarte and not nagrody.otwarte and not robux.otwarte) end
	if robux then robux:pokazGuzik((ekran == "lobby" or ekran == "boisko") and not wOknie and not (hud.prostoB and (hud.st == nil or (hud.st.kule or 0) == 0))) end -- w pierwszych krokach samouczka schowany, chyba że czekają w nim kupione kule
end
hud.naProsto = ustaw
function I.ekran(n) -- "lobby" | "boisko" | "scena" | "notatnik" | ""
	if ekran == n then return end
	ekran = n
	if robux and robux.otwarte and n ~= "lobby" and n ~= "boisko" then robux:zamknij() end
	if okna and okna.otwarte and n ~= "lobby" and n ~= "boisko" then
		okna.zmiana = 0
		okna:zamknij()
	end
	if index and n ~= "lobby" and n ~= "boisko" then
		index:zamknij(true)
		nagrody:zamknij(true)
	end
	ustaw()
end
function I.otworz(co, zakl) -- sklep, "plecak" z zakładką, "index" albo "nagrody" (GOAL REWARDS)
	if co ~= "index" and co ~= "nagrody" then okna:otworz(co, zakl) elseif not I.wOknie() then (if co == "index" then index else nagrody):otworz() end
end

---------------------------------------------------------------- przejście: pasy ze schodkowym brzegiem zakrywają ekran, a potem odjeżdżają
local RZEDY = 10 -- schodki jednego pasa
local pasy = {}
for i = 1, 4 do
	local p = { o = B.ramka(przejscie, { Name = "Pas" .. i, AnchorPoint = V2(0.5, 0), Size = US(0.62, 1), Visible = false, ZIndex = 6 - i }), rzedy = {} }
	for r = 1, RZEDY do
		local n = B.ramka(p.o, { Position = US(0.045 * (RZEDY / 2 + 0.5 - r), (r - 1) / RZEDY), Size = U2(1, 0, 1 / RZEDY, 1), BackgroundTransparency = 0 })
		local x = { n = n, ciemne = {} }
		x.gora = B.ramka(n, { Size = U2(1, 0, 0.09, 0), BackgroundTransparency = 0 }) -- jasny i ciemny brzeg klocka
		x.ciemne[1] = B.ramka(n, { AnchorPoint = V2(0, 1), Position = US(0, 1), Size = U2(1, 0, 0.09, 0), BackgroundTransparency = 0 })
		for f = 1, 4 do x.ciemne[f + 1] = B.ramka(n, { Position = US((f - 0.5 * (r % 2)) / 4.5, 0), Size = US(0.006, 1), BackgroundTransparency = 0 }) end -- fugi co drugi rząd przesunięte, jak w murze
		-- brzeg jak w ramie okna: ciemny obrys, jasna krawędź i dwie wypustki
		B.ramka(n, { AnchorPoint = V2(1, 0), Position = US(1, 0), Size = US(0.009, 1), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = 2 })
		x.jasne = { B.ramka(n, { AnchorPoint = V2(1, 0), Position = US(0.991, 0), Size = US(0.014, 1), BackgroundTransparency = 0, ZIndex = 2 }) }
		for w = 0, 1 do
			local o = B.ramka(n, { Position = US(0.997, 0.14 + 0.48 * w), Size = US(0.030, 0.24), BackgroundTransparency = 0, BackgroundColor3 = B.ATRAMENT, ZIndex = 3 })
			x.jasne[w + 2] = B.ramka(o, { Position = US(0, 0.16), Size = US(0.72, 0.68), BackgroundTransparency = 0 })
		end
		p.rzedy[r] = x
	end
	pasy[i] = p
end
local wczyt = B.napis(przejscie, { Text = "", Px = 6, Position = US(0.5, 0.5), ZIndex = 9 })
local function wielkoscPodpisu() -- tuż po wejściu do gry kamera nie zna jeszcze rozmiaru ekranu, więc liczy się od nowa po każdej zmianie
	local v = workspace.CurrentCamera.ViewportSize
	B.pismo(wczyt, math.min(14 * B.skala(v), v.X * 0.8 / (B.szer(wczyt.Text, 1) + 4)))
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(wielkoscPodpisu)
function I.podpis(tekst) -- duży napis na pasach
	wczyt.Text = tekst or ""
	wielkoscPodpisu()
end
function I.pas(x, s) -- x: 0 pusto, 1 ekran zakryty, 2 pusto; s: { a, b, ciemny }
	wczyt.Visible = x > 0.75 and x < 1.25
	for i, p in pasy do
		p.o.Visible = x > 0 and x < 2
		local kol = ({ s.ciemny, s.b, s.a, s.ciemny })[i]
		if p.kol ~= kol then
			p.kol = kol
			for _, r in p.rzedy do
				r.n.BackgroundColor3, r.gora.BackgroundColor3 = kol, kol:Lerp(B.BIEL, 0.28)
				for _, c in r.jasne do c.BackgroundColor3 = kol:Lerp(B.BIEL, 0.4) end
				for _, c in r.ciemne do c.BackgroundColor3 = kol:Lerp(B.ATRAMENT, 0.3) end
			end
		end
		local cel = (i - 0.5) / 4 * 1.5 - 0.25
		local o = 0.10 * i
		local w = math.clamp((x - 0.35 * (1 - i / 4)) / 0.65, 0, 1)
		local z = math.clamp((x - 1 - 0.35 * (1 - i / 4)) / 0.65, 0, 1)
		p.o.Position = US(if x <= 1 then cel - (1 - w) ^ 2 * (2.0 + o) else cel + z ^ 2 * (2.0 + o), 0)
	end
end

---------------------------------------------------------------- dopasowanie do ekranu i sterowania
local skala, skalaS = B.nowy("UIScale", {}, nil), 1
local function dopasuj()
	skalaS = B.skala(workspace.CurrentCamera.ViewportSize)
	skala.Scale = skalaS
	hud.miejsce = gui.AbsoluteSize.X / skalaS
	hud:uloz()
	okna:dopasuj(gui.AbsoluteSize.Y / skalaS, gui.AbsoluteSize.X / skalaS)
	index:dopasuj(gui.AbsoluteSize.Y / skalaS, gui.AbsoluteSize.X / skalaS)
	nagrody:dopasuj(gui.AbsoluteSize.Y / skalaS, gui.AbsoluteSize.X / skalaS)
	if admin then admin:dopasuj(gui.AbsoluteSize.Y / skalaS, gui.AbsoluteSize.X / skalaS, hud.dotyk) end
	robux:dopasuj(gui.AbsoluteSize.Y / skalaS, gui.AbsoluteSize.X / skalaS, hud.dotyk, hud.pad)
	ksiega.przes = 0
end
pokaz.skala = function() return skalaS end
ksiega.skala = pokaz.skala
I.proba.skala = pokaz.skala
I.tapy.skala = pokaz.skala
local function sterowanie()
	local p = UserInputService.PreferredInput
	hud:sterowanie(p == Enum.PreferredInput.Touch, p == Enum.PreferredInput.Gamepad)
	dopasuj() -- na dotyku przycisk ADMIN stoi gdzie indziej i nie ma klawisza
	ksiega.zalK.Visible = p ~= Enum.PreferredInput.Touch
	ksiega.zalKT.Text = if p == Enum.PreferredInput.Gamepad then "X" else "E"
	ksiega.zalT.Position = US(if p == Enum.PreferredInput.Touch then 0.5 else 0.56, 0.46)
	index:zaznacz()
	nagrody:zaznacz()
	if p == Enum.PreferredInput.Gamepad then okna:odswiez() robux:_zaznacz() end -- kto bierze pada przy otwartym oknie, musi mieć w nim coś zaznaczonego
end
-- f: { akcja(nazwa, …), trzymaj(id notatnika), slot(nr), dzwiek(co, nr) sklepu za Robux, strzal(id) → true, gdy gra pokazuje ten strzał (WATCH w sklepie) albo nil, admin = funkcje panelu admina (Admin.luau) albo nil }
function I.start(f)
	okna = Okna.nowe(gui, { akcja = f.akcja, trzymaj = f.trzymaj, dzwiek = f.dzwiek or function() end, otwarto = ustaw, zamknieto = ustaw })
	B.klik(okna.pety.naj, function() if f.najlepsze then f.najlepsze() end end) -- dla samouczka; także, gdy lepszych nie ma
	komplet = Komplet.nowy(gui, hud, function(i, ile) if f.dzwiek then f.dzwiek("komplet", i, ile) end end)
	I.komplet = komplet
	bohater = Bohater.nowy(gui, hud, function() I.otworz("nagrody") end)
	I.bohater, hud.nagrodyO = bohater, bohater.o
	nagrody = Nagrody.nowy(gui, { zmiana = ustaw })
	index = Index.nowy(gui, { zmiana = ustaw, nowosci = function(ile) hud:nowosci(ile) end, komplet = function(kraina, razem) komplet:dodaj(kraina, razem) end, nagrody = function()
		index:zamknij(true)
		I.otworz("nagrody")
	end })
	hud.naSlot = f.slot
	if f.admin then
		f.admin.zmiana = ustaw
		admin = Admin.nowy(gui, f.admin)
	end
	robux = Robux.nowy(gui, { akcja = f.akcja, zmiana = ustaw, plecak = function() I.otworz("plecak", "pety") end, dzwiek = f.dzwiek, strzal = f.strzal, krzycz = function(tekst, barwa) hud:krzycz(tekst, barwa, 2.4) end })
	I.robux, hud.sklepO = robux, robux.guz
	local function jest(g) return function() if not hud.prostoB then g() end end end -- schowany przycisk nie działa też z klawisza
	hud.plecak:Connect(jest(function() I.otworz("plecak", if hud.plecakN.ile > 0 or hud.doPolaczenia then "pety" else nil) end)) -- ze znaczkiem od razu tam, gdzie czeka lepszy zwierzak albo para do połączenia
	hud.plecak2:Connect(jest(function() I.otworz("plecak", if hud.doPolaczenia then "pety" else "skille") end))
	for _, x in { hud.index, hud.index2 } do x:Connect(jest(function() I.otworz("index") end)) end
	skala.Parent = gui
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(dopasuj)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(dopasuj)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(sterowanie)
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, x in B.konteksty do x.Parent = pg end
	gui.Parent, swiat.Parent, nad.Parent = pg, pg, pg
	sterowanie()
	dopasuj()
	ustaw()
end
local doKrzyku = false -- pojawiła się para do połączenia, a gracz jeszcze tego nie usłyszał
function I.stan(st, klucze)
	hud:stan(st)
	if klucze.zagroda or klucze.plecak or klucze.miejsca then
		hud:lepsze(Pety.lepsze(st))
		local ile = Pety.ilePar(st)
		if ile == 0 then doKrzyku = false elseif not hud.doPolaczenia then doKrzyku = true end
		hud:laczenie(ile)
	end
	okna:stan(st, klucze)
	index:stan(st, klucze)
	bohater:stan(st)
	nagrody:stan(st)
	if admin then admin:stan(st) end
	robux:stan(st, klucze)
end
function I.klatka(t, dt, strzela) -- strzela: kotek już odskakuje do strzału, za chwilę zacznie się scena
	hud:klatka(t, dt)
	-- licznik następnej nagrody: na placu stoi zawsze oprócz pierwszych kroków samouczka i chwili, w której na telefonie staje tam strzałka do INDEX-u; na boisku milczy, gdy mówi Two (o następnym golu powie on sam)
	local gdzie = if strzela or I.wOknie() then nil elseif ekran == "boisko" then (if hud.dymek.jest then nil else "boisko") elseif ekran == "lobby" and not hud.prostoB and not (hud.dotyk and hud.dymek.nazwa == "index") then "lobby" else nil
	bohater:klatka(dt, gdzie)
	komplet:klatka(dt, (ekran == "lobby" or ekran == "boisko") and not I.wOknie(), not strzela and not hud.krzykT.Visible and not hud.zajete()) -- po scenie kapsuły i po napisie o nowym zwierzaku
	if doKrzyku and I.torba() == "pety" then
		doKrzyku = false -- już na nie patrzy
	elseif doKrzyku and (ekran == "lobby" or ekran == "boisko") and not (strzela or I.wOknie() or hud.prostoB or hud.dymek.jest or hud.krzykT.Visible or hud.zajete()) then
		doKrzyku = false
		hud:krzycz("YOU CAN MERGE PETS!", B.ZLOTO, 1.8)
	end
	pokaz:klatka(t)
	ksiega:klatka(t)
	robux:klatka(t)
	I.tapy:klatka(dt)
	I.proba:klatka(t, not I.wOknie() and (not hud.krzykT.Visible or hud.awansNr == hud.krzykNr)) -- „YOU CAN BEAT …!” stoi w miejscu koła: następne koło czeka, aż zgaśnie
end
return I
