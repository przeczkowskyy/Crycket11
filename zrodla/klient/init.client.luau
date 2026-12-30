--!optimize 2
-- CRYCKET 11: pętla gry u klienta. Plac (sklepy, trening, notatniki, zagrody) i sześć pasów z boiskami w jednym ciągu; kotek przechodzi między nimi na nogach.
-- Pasy budują się w tle od najbliższego, a w świecie stoją tylko te blisko kotka (okno świata, Swiat.luau); bramkarz i obrońcy pokazują się i chowają razem ze swoim pasem.
-- Na boisku: szczęście, obrońcy, strzał skillem → zwierzak. Układ kotka (g.p) to układ pasa, na którym stoi, albo układ lobby na placu (Swiat.luau).
-- Ten plik prowadzi kotka i przełącza tryby; wyniki, monety i losowania liczy serwer (Stan.luau rozmawia z nim).
-- Tryby (g.tryb): lobby → trening | notatnik → lobby; boisko → zamach → scena → otwieranie → boisko; pasy (ekran zasłonięty).
-- Nowego gracza prowadzi Two the Penguin (two: Samouczek.luau, Przewodnik.luau, Interfejs/Dymek.luau).
local START = os.clock()
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local Wspolne = RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local Crycket = RS:WaitForChild("Crycket")
for _, x in { "Backpack", "PlayerList", "EmotesMenu", "Health" } do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType[x], false) end
task.spawn(function() -- „Reset Character” zabiłby znacznik, z którego gra bierze kierunek ruchu, a nowy się nie odradza; tuż po wejściu Roblox jeszcze tego nie przyjmuje
	for _ = 1, 30 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", false) then return end
		task.wait(0.5)
	end
end)
local Interfejs = require(script:WaitForChild("Interfejs"))
local Skille = require(Crycket:WaitForChild("Skille"))
-- Ekran ładowania (zrodla/pierwsze/Wczytywanie.client.luau) stoi od wejścia do gry; stąd dostaje prawdziwy postęp i znak, że można odsłonić grę
local function wczytywanie(pole, x) -- "Krok" i "Obrazki": 0–1, "Koniec": true → czy ten ekran jeszcze stoi
	if pole ~= "Obrazki" then workspace:SetAttribute("StartKroki", (workspace:GetAttribute("StartKroki") or "") .. string.format("%s %s: %.1f  ", pole, tostring(x), os.clock() - START)) end -- do pomiarów
	local e = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("Wczytywanie")
	if e then e:SetAttribute(pole, x) end
	return e ~= nil
end
Interfejs.podpis("LOADING...") -- pasy są pod ekranem ładowania: widać je tylko wtedy, gdyby zniknął przed czasem
Interfejs.pas(1, Skille.STREFY.lobby) -- zasłaniają ekran, aż lobby i kotek będą gotowe

local L = require(Wspolne:WaitForChild("Klocki"))
local Dane = require(Crycket:WaitForChild("BoiskoDane"))
local LobbyDane = require(Crycket:WaitForChild("LobbyDane"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Skladanka = require(Crycket:WaitForChild("Skladanka"))
local Postac = require(Crycket:WaitForChild("Postac"))
local Boisko = require(Crycket:WaitForChild("Boisko"))
local Kibice = require(Crycket:WaitForChild("Kibice"))
local Lobby = require(Crycket:WaitForChild("Lobby"))
local Swiat = require(Crycket:WaitForChild("Swiat"))
local Mieszanka = require(Crycket:WaitForChild("Mieszanka")) -- od razu, bo pobiera obrazki klocków
Mieszanka.szybko(true)
local Kamera = require(script:WaitForChild("Kamera"))
local Stan = require(script:WaitForChild("Stan"))
local Aura = require(script:WaitForChild("Aura"))
local Dzwiek = require(script:WaitForChild("Dzwiek"))
local Muzyka = require(script:WaitForChild("Muzyka"))
local Rzeczy = require(script:WaitForChild("Rzeczy"))
local Notatnik = require(script:WaitForChild("Notatnik"))
local Kartka = require(script:WaitForChild("Kartka"))
local Trening = require(script:WaitForChild("Trening"))
local Inni = require(script:WaitForChild("Inni"))
local Podpowiedzi = require(script:WaitForChild("Podpowiedzi"))
local Obroncy = require(script:WaitForChild("Obroncy"))
local Ruletka = require(script:WaitForChild("Ruletka"))
local Otwieranie = require(script:WaitForChild("Otwieranie"))
local hud, pokaz, ksiega, B = Interfejs.hud, Interfejs.pokaz, Interfejs.ksiega, Interfejs.B
ksiega.dzwiek = Dzwiek.notatnik
pokaz.naTraf = Dzwiek.koniczynka
Dzwiek.takt = Muzyka.takt -- trybuny klaszczą w rytmie muzyki
require(Crycket:WaitForChild("Zwierzaki"):WaitForChild("Sekrety")).dzwiek = Dzwiek.sekretny -- popisy sekretnych zwierzaków w zagrodzie
local gladko, mix = L.gladko, L.mix
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, min, max, abs, exp, rad = math.sin, math.cos, math.pi, math.min, math.max, math.abs, math.exp, math.rad
local ZERO, Y, Z, PLASKO = Vector3.zero, Vector3.yAxis, Vector3.zAxis, V3(1, 0, 1)
local BC, RP = Dane.CF, Dane.RP
local CI = BC:Inverse() -- pas, na którym gra skill, leży zawsze w BC
local skrot = Liczby.skrot
local gracz = Players.LocalPlayer
local kamera = workspace.CurrentCamera

-- grafiki okien ładują się od razu, żeby pierwsze otwarcie sklepu nie pokazało pustych kart
task.spawn(function()
	local g = {}
	for _, id in require(Crycket:WaitForChild("Grafiki")) do
		local o = Instance.new("ImageLabel") -- sam numer nie wystarcza: PreloadAsync pobiera obrazek dopiero z obiektu
		o.Image = id
		table.insert(g, o)
	end
	local n = 0
	game:GetService("ContentProvider"):PreloadAsync(g, function()
		n += 1
		wczytywanie("Obrazki", n / #g)
	end)
end)
wczytywanie("Krok", 0.15)

-- gałka ruchu Robloxa dostaje klocki z arkusza zamiast gładkich, szarych kółek; nazwy części nadaje jego skrypt sterowania (PlayerModule, DynamicThumbstick)
local GALKA = { ThumbstickStart = "slot_22x22", ThumbstickEnd = "kafel", ThumbstickMiddle = "kafel" }
local function galka(n)
	if GALKA[n.Name] and n:IsA("ImageLabel") then
		n.ImageColor3 = B.BIEL -- podstawę Roblox maluje na czarno
		B.dajObraz(n, GALKA[n.Name])
	end
end
gracz.PlayerGui.DescendantAdded:Connect(galka)
for _, n in gracz.PlayerGui:GetDescendants() do galka(n) end

---------------------------------------------------------------- ustawienia
local KROK = 5.6 -- długość pełnego kroku
local DYSTANS, KAT_MAX = 21, rad(52) -- najbliższe miejsce strzału i największy kąt do bramki; kotek najpierw tam odskakuje
local PAS = 0.42 -- jak długo pasy zakrywają ekran
local PROGI = { 1 / 3, 2 / 3, 1 } -- część szczęścia strefy → poziom aury
local BARWY = { Color3.fromRGB(110, 232, 120), Color3.fromRGB(84, 200, 255), Color3.fromRGB(255, 206, 60) }

---------------------------------------------------------------- światło
local SWIATLO = {
	FogStart = 5000, FogEnd = 10000, ClockTime = 14, GeographicLatitude = 60, Brightness = 1.35,
	Ambient = Color3.fromRGB(158, 146, 168), OutdoorAmbient = Color3.fromRGB(158, 146, 168),
	EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, GlobalShadows = false,
}
local bloom = Instance.new("BloomEffect")
bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = "BloomBoiska", 0.10, 18, 1.8, Lighting
for k, v in SWIATLO do Lighting[k] = v end
local otoczenie, swiatloZ = SWIATLO.Ambient, nil -- barwa zwykłego dnia w miejscu, w którym stoi kotek
local function swiatlo(z) -- z: kotek w układzie lobby; każdy pas ma trochę inne światło
	if swiatloZ and abs(z - swiatloZ) < 1 then return end
	swiatloZ = z
	Lighting.Brightness, otoczenie = Swiat.swiatlo(z)
	Lighting.Ambient, Lighting.OutdoorAmbient = otoczenie, otoczenie
end

---------------------------------------------------------------- stan gry
local st -- stan z serwera (Stan.teraz)
local g = {
	tryb = "pasy", t = 0,
	p = LobbyDane.START, v = ZERO, kat = LobbyDane.KAT or 0, faza = 0, skret = 0, bieg = 0, stopa = 0, ra = 0, sm = 0, wz = 0, tr = 0, -- kotek (kat 0 = twarzą do −Z)
	pp = Dane.PILKA, pv = ZERO, obr = CF(), ma = false, chwyt = 0, wolnaOd = 0, trafy = 0, -- piłka
	droga = 0, moze = 0, poziom = 0, -- moze: ile drogi uznałby serwer (cały czas od wejścia albo strzału w biegu)
	rw = 0, serii = 0, -- ruletka: siła pozy 0–1, uniki z rzędu
	smutek = 0, widac = 0, szcz = 1, wejscie = 0,
	strzalOd = -99, poScenie = -99, -- chwila ostatniego strzału i powrotu ze sceny na boisko
	nr = 0, strefa = nil, -- pas, na którym stoi kotek (0 = plac) i jego wpis z Katalogu
}
local lobby, inni, trening, aura
local pola = {} -- [nr] = { nr, strefa, boisko, obroncy, kot = bramkarz, bx, bv, faza, widac }: zbudowane pasy, także te schowane; który teraz stoi, wie Swiat.stoi(nr)
local boisko, obroncy, bramkarz -- te z pasa, na którym jest kotek
local kotek, para -- para: skill, który właśnie gra
local buty = Rzeczy.buty()
local notes -- notatnik kotka: { m = model, id, n = scena czytania (Notatnik.luau) albo nil, gdy niesie go pod pachą }; także kartka Red Thread (Kartka.luau), zawsze ze sceną
local otw -- otwieranie kapsuły
local two = { s = require(script:WaitForChild("Samouczek")).nowy(), w = { krok = 0 } } -- samouczek: s = logika, w = co teraz mówi Two the Penguin, p = on sam na placu; pokazuje to two.klatka (niżej)
local doping, dopingu = Kibice.nowy(), nil -- co robią trybuny na pasie gracza (Kibice.luau); dopingu: boisko, na którym teraz trwa
doping.naChwile = Dzwiek.trybuny

---------------------------------------------------------------- kotki w strojach, budowane raz
local koty = {}
local function kot(rodzaj, id)
	local klucz = rodzaj .. id
	while koty[klucz] == "budowa" do task.wait() end
	if not koty[klucz] then
		koty[klucz] = "budowa"
		local ok, k = pcall(function() return Postac.nowa(Skladanka.dane(rodzaj, id), nil, rodzaj == "Ataki" and Skille.A[id].szalik) end)
		if not ok then
			koty[klucz] = nil
			error(k)
		end
		koty[klucz] = k
	end
	return koty[klucz]
end
local function uklad() return if g.nr > 0 then Swiat.pas(g.nr) else Swiat.lobby() end
local function przesuniecie() return V3(0, 0, if g.nr > 0 then Swiat.Z[g.nr] else 0) end -- punkt pasa + to = punkt lobby
local function skillId() -- założony skill; nieznany albo jeszcze bez animacji gra zwykłym kopnięciem
	local id = st and st.skill or "zwykly"
	return if Skladanka.jest("Ataki", id) then id else "zwykly"
end
local function wGrze() return g.tryb ~= "scena" and g.tryb ~= "otwieranie" end
local function ubierz(nowy)
	if kotek == nowy then return end
	if kotek then kotek:pokaz(false) end
	kotek = nowy
	if wGrze() then
		kotek:pokaz(true, workspace)
		buty:pokaz(workspace)
	end
end
local function przebierz() -- w strój założonego skilla; pierwsza budowa oddaje klatki, więc nie stoi w pętli gry
	task.spawn(function()
		local id = skillId()
		local k = kot("Ataki", id)
		if skillId() == id and wGrze() and g.tryb ~= "zamach" then ubierz(k) end
	end)
end

---------------------------------------------------------------- pasy: zasłaniają ekran, praca idzie pod nimi, potem odjeżdżają
local pas, pasBarwy, praca = 1, Skille.STREFY.lobby, nil
local function zaslon(barwy, podpis, f) -- f może oddawać klatki
	if pas > 0 then return false end
	pas, pasBarwy, praca = 0.001, barwy, f
	Interfejs.podpis(podpis)
	return true
end

---------------------------------------------------------------- skill w pogotowiu: buduje się w tle kilka sekund, potem ten sam gra wiele razy (cały efekt jest funkcją czasu)
local gotowa, zbedne = nil, {}
local czeka = false -- gracz strzelił, zanim skill się zbudował
local pilny -- pas potrzebny od zaraz, choć gracz jest gdzie indziej (panel admina, próby)
local function brakuje(blisko) -- → numer pasa do zbudowania, od najpilniejszego; blisko: tylko ten, na którym gracz jest, i jego sąsiedzi
	local tu = max(1, g.nr)
	local function nie(nr) return Katalog.STREFY[nr] ~= nil and not pola[nr] end
	if pilny and nie(pilny) then return pilny end
	for _, d in { 0, 1, -1 } do if nie(tu + d) then return tu + d end end
	if blisko then return nil end
	if nie(tu + 2) then return tu + 2 end -- ten widać już zza łuków następnego
	local cel = 1 -- na zapas: do pierwszego bramkarza, którego gracz jeszcze nie pokona
	for nr, s in Katalog.STREFY do if st and Wzory.czyGol(st, s) then cel = nr + 1 end end
	for nr = 1, cel do if nie(nr) then return nr end end
	return nil
end
local function wrog() -- z kim będzie następny pojedynek; na placu: najdalszy bramkarz, którego gracz już pokona, choćby stukaniem (nil: jeszcze żadnego)
	if g.strefa or brakuje(true) then return g.strefa end -- najpierw najbliższe pasy, potem skill
	for nr = #Katalog.STREFY, 1, -1 do
		if Wzory.szanseZ(st, Katalog.STREFY[nr]) ~= "slaby" then return Katalog.STREFY[nr] end
	end
	return nil
end
local proba -- pokaz z panelu admina: { atak, obrona, gol = true | false | "tap", pet }; gra bez serwera, więc bez nagród i bez zmian w postępie
local function klucz() -- jaka para jest teraz potrzebna
	if proba then return proba.atak .. "|" .. proba.obrona .. "|" .. tostring(proba.gol), proba.atak, proba.obrona, proba.gol == true end
	local s = st and wrog()
	if not s then return nil end
	local w = workspace:GetAttribute("WymusWynik") -- do prób
	local gol = if w == "Gol" then true elseif w == "Obrona" then false else Wzory.czyGol(st, s)
	local ob = if Skladanka.jest("Obrony", s.obrona) then s.obrona else "tytan"
	return skillId() .. "|" .. ob .. "|" .. tostring(gol), skillId(), ob, gol
end
local function zbuduj(kl, atak, ob, gol)
	if not pcall(kot, "Ataki", atak) or not pcall(kot, "Obrony", ob) then -- bez tego błąd stroju kończył robotnika na całą sesję
		task.wait(1)
		return nil
	end
	local szykuje = true
	task.spawn(function() -- obrazki nastroju pobierają się w czasie budowy, a nie dopiero po niej
		pcall(Boisko.szykuj, Skille.A[atak].nastroj)
		szykuje = false
	end)
	for proba = 1, 4 do -- brak pamięci na siatki mija po sprzątaniu
		local ok, x = pcall(Skladanka.zbuduj, atak, ob, gol, Wzory.silaRazem(st), g.strefa and g.strefa.sila or 1, proba == 4)
		if ok then
			x.klucz, x.skill = kl, Skille.A[atak]
			x.stan.bloom.Enabled = false
			x.stan:naBoisku({ G = BC * Dane.START })
			x.stan:ustaw(0, kamera.CFrame)
			x.stan:wejdzPoKawalku(workspace)
			while szykuje do task.wait() end
			return x
		end
		warn("Skill " .. kl .. " nie zbudował się, próba " .. proba .. ": " .. tostring(x))
		task.wait(proba)
	end
	return nil
end
local function tapTeraz() -- następnemu strzałowi brakuje tylko trochę siły: przyda się drugi wynik („TAP TAP TAP!!!”)
	if proba then return proba.gol == "tap" end
	local s = st and wrog()
	return s ~= nil and workspace:GetAttribute("WymusWynik") == nil and Wzory.tap(Wzory.silaRazem(st), s.sila) ~= nil
end
local function dobuduj(p) -- drugi wynik gotowej pary; kosztuje mało, bo prawie wszystko mają wspólne (Skladanka.drugi). Bez niego strzał gra po staremu, tylko bez dogrywki
	local ok, x = pcall(Skladanka.drugi, p, Wzory.silaRazem(st), g.strefa and g.strefa.sila or 1)
	if not ok then
		p.bezDrugiego = (p.bezDrugiego or 0) + 1
		warn("Drugi wynik " .. p.klucz .. " nie zbudował się: " .. tostring(x))
		return task.wait(p.bezDrugiego)
	end
	x.klucz, x.skill = p.klucz, p.skill
	x.stan:wejdzPoKawalku(workspace)
	while para == p do task.wait() end -- gracz zdążył strzelić: wspólne kotki są zajęte
	x.stan:naBoisku({ G = BC * Dane.START }) -- pierwsze ustawienie trwa najdłużej, więc teraz, pod wyspą
	x.stan:ustaw(0, kamera.CFrame)
	Skladanka.schowaj(p)
	p.drugiGotowy = true
	workspace:SetAttribute("GotowaTap", p.klucz) -- do prób
end
local function pewnie(co, f) -- brak pamięci na siatki mija po sprzątaniu, więc budowa w tle próbuje jeszcze raz; po sześciu razach nil
	for i = 1, 6 do
		local ok, w = pcall(f)
		if ok then return w end
		warn(co .. " nie powstało, próba " .. i .. ": " .. tostring(w))
		task.wait(i)
	end
	return nil
end
local function robotnik()
	while true do
		task.wait()
		if g.tryb == "scena" or g.tryb == "zamach" or g.tryb == "otwieranie" or g.tryb == "notatnik" then continue end -- w czasie skilla nic nie buduje się w tle
		if g.nr > 0 and not g.ma and g.t - g.wejscie < 2.5 then continue end -- kto tylko przebiega przez pas, temu nic nie budujemy
		local z = table.remove(zbedne)
		if z then
			Skladanka.zwolnij(z)
			continue
		end
		local kl, atak, ob, gol = klucz()
		if kl and gotowa and gotowa.klucz == kl and not gotowa.drugi and (gotowa.bezDrugiego or 0) < 3 and (shared.C11Naraz or 5) <= 5 and tapTeraz() then dobuduj(gotowa) end
		if not kl or (gotowa and gotowa.klucz == kl) then
			local x, brakuje = nil, 0
			if st then x, brakuje = Wzory.nastepnaNagroda(st) end
			if x and x.id == Kartka.skill and brakuje <= 3 then Kartka.przygotuj() end -- strzał za gole już blisko: kartka ma być gotowa, zanim padnie gol
			continue
		end
		if gotowa then
			table.insert(zbedne, gotowa)
			gotowa = nil
			continue
		end
		workspace:SetAttribute("Gotowa", "")
		local x = zbuduj(kl, atak, ob, gol)
		if x then gotowa = x end
		workspace:SetAttribute("Gotowa", if x then kl else "blad") -- do prób
	end
end

---------------------------------------------------------------- lobby
local numerNotes = 0 -- rośnie przy każdym wzięciu i schowaniu notatnika
local function schowajNotes()
	numerNotes += 1
	if notes then
		if notes.n then notes.n:usun() else notes.m:usun() end
		notes = nil
	end
	hud:zaznacz(if g.tryb == "trening" then 1 else nil)
end
local function stopTrening()
	if g.tryb ~= "trening" then return end
	trening:stop()
	Interfejs.proba:stop()
	g.tryb = "lobby"
	hud:zaznacz(nil)
end
local function wezNotes(id) -- poza placem → false, powód
	if g.tryb ~= "lobby" and g.tryb ~= "trening" then return false, "Hold it in the lobby!" end
	stopTrening()
	schowajNotes()
	local moj = numerNotes
	local m = Rzeczy.notatnik(id, nil) -- pierwsza budowa trwa ułamek sekundy
	if not m then return end
	if moj ~= numerNotes then return m:usun() end -- w tym czasie gracz wybrał co innego
	m.m.dom.Parent = workspace
	notes = { m = m, id = id }
	task.delay(0.4, Notatnik.przygotuj, id) -- siatki własnego otwierania, zanim gracz wciśnie E
	local nr = table.find(st.notesy, id)
	hud:zaznacz(if nr and nr < Katalog.PASEK then nr + 1 else nil)
	Dzwiek.poziom(1)
end
local function slot(i)
	if g.tryb == "trening" and i == 1 then return stopTrening() end
	if g.tryb ~= "lobby" and g.tryb ~= "trening" then return end
	if i == 1 then
		schowajNotes()
		local kat = trening:start(g.t, g.p, Kamera.kat() - rad(52), st.bramka) -- bokiem do kamery, żeby było widać kopnięcie
		if not kat then return hud:krzycz("NOT ENOUGH SPACE HERE", B.CZERWIEN) end
		g.tryb, g.v = "trening", ZERO
		Interfejs.proba:start(trening:nastepny())
		hud:zaznacz(1)
	else
		local id = st.notesy[i - 1]
		if not id then return end
		if notes and hud.zazn == i then return schowajNotes() end
		wezNotes(id)
	end
end
-- otwarcie notatnika: kotek czyta go jak książkę, kamera staje za nim; serwer losuje, znaki siadają na banerze skilla
local function wolneNaKsiazke(p)
	p += przesuniecie()
	return (Swiat.wypchnij(p, 0.8) - p).Magnitude < 0.05
end
local function poBanerze(n, w) -- co się dzieje po naciśnięciu EQUIP albo LATER
	return function(zaloz)
		n:zamknij()
		if not Katalog.wg.SKILLE[w.skill].gole then two.s:zdarzenie("skill", w.skill) end -- za gole przychodzi z własną kartką, a nie z notatnika
		if not zaloz then return end
		aura:wybuch(g.t)
		task.spawn(Stan.akcja, "zaloz", "skille", w.skill)
		hud:krzycz(Katalog.wg.SKILLE[w.skill].nazwa:upper() .. " EQUIPPED!", Katalog.RZADKOSCI[w.rzadkosc].kolor)
		if g.kartka then g.kartka.zalozony = true end
	end
end
local function otworzNotes()
	local nr = notes and table.find(st.notesy, notes.id)
	if not nr or g.tryb ~= "lobby" then return end
	g.tryb, g.v, g.katN = "notatnik", ZERO, Notatnik.kierunek(g.p, g.kat, wolneNaKsiazke)
	Interfejs.ekran("notatnik")
	Kamera.scena()
	local n = Notatnik.graj({ m = notes.m })
	notes.n = n
	ksiega:otworz(n)
	local czekaNaSerwer = true
	local function bezWyniku(powod)
		czekaNaSerwer = false
		ksiega:porzuc()
		n:zamknij()
		hud:krzycz(powod:upper(), B.CZERWIEN)
	end
	task.delay(15, function() if czekaNaSerwer then bezWyniku("No answer from the server") end end)
	task.spawn(function()
		local ok, w = Stan.akcja("otworzNotatnik", nr)
		if not czekaNaSerwer then return end -- odpowiedź po czasie: książka już zamknięta, a skill i tak jest w plecaku
		if not ok then return bezWyniku(tostring(w)) end
		czekaNaSerwer = false
		n:wynik(w)
		ksiega:wynik(w, poBanerze(n, w))
	end)
end
-- Red Thread (nagroda za gole, Katalog.NAGRODY) nie ma notatnika: po kapsule tego gola wiatr przynosi kartkę, a kotek ogląda ją tam, gdzie stoi (Kartka.luau). Serwer dał strzał razem z golem, więc na nic tu nie czekamy.
-- g.kartka = { skill, od = kiedy przyszła, potem = co zrobić, gdy kotek znów biega | nil }; sama rusza, gdy siatki są gotowe, a gracz nie ma otwartego okna
local function graKartke()
	local k = g.kartka
	if g.tryb ~= "boisko" and g.tryb ~= "lobby" or pas > 0 or Interfejs.wOknie() then return end
	if not Kartka.gotowa() then
		if g.t - k.od < 20 then return end
		g.kartka = nil -- siatki nie powstały: sam napis
		return hud:krzycz(Katalog.wg.SKILLE[k.skill].nazwa:upper() .. " IS YOURS!", Katalog.RZADKOSCI.hero.kolor2, 3)
	end
	schowajNotes()
	if g.strefa then obroncy:pokaz(false) end
	hud:krzycz("", nil, 0)
	-- na boisku tyłem do bramki, w której przed chwilą padł gol: przed kotkiem jest wtedy najwięcej miejsca, a za nim w kadrze stoi ona
	g.tryb, g.v, g.radosc, g.katN = "notatnik", ZERO, 0, Notatnik.kierunek(g.p, if not g.strefa then g.kat elseif g.p.Z < 40 then pi else 0, wolneNaKsiazke)
	Interfejs.ekran("notatnik")
	Kamera.scena()
	local n = Kartka.graj({ m = Kartka.nowa(workspace) })
	notes = { m = n.m, id = k.skill, n = n }
	ksiega:otworz(n)
	local w = { skill = k.skill, rzadkosc = Katalog.wg.SKILLE[k.skill].rzadkosc, gole = Katalog.wg.SKILLE[k.skill].gole, nowy = true, szansa = 1 }
	n:wynik(w)
	ksiega:wynik(w, poBanerze(n, w))
end
local function poNotatniku() -- książka albo kartka zniknęła z łapek
	local k = g.kartka
	g.kartka = nil
	g.tryb, g.tr, g.poScenie = if g.strefa then "boisko" else "lobby", 0, g.t
	schowajNotes()
	if g.strefa then obroncy:pokaz(true) end
	Interfejs.ekran(g.tryb)
	Kamera.wroc(uklad() * g.p, g.kat)
	if k and k.potem then task.delay(if k.zalozony then 1.6 else 0, function() if g.tryb == "boisko" or g.tryb == "lobby" then k.potem() end end) end -- „EQUIPPED!” ma czas wybrzmieć
end
-- próba przy bramce: klient pokazuje trafienie od razu, a serwer je przyjmuje i sam liczy podwójne kopnięcia
Interfejs.proba.naKolo = function() Dzwiek.proba("kolo") end
Interfejs.proba.naPudlo = function() Dzwiek.proba("pudlo") end
Interfejs.proba.naTraf = function(seria, lapka)
	Dzwiek.proba(if lapka then "lapka" else "traf", seria)
	trening:blysk()
	two.s:zdarzenie("traf")
	task.spawn(function() if not Stan.akcja("traf", lapka) then Interfejs.proba:odmowa() end end)
end
local function sklepObok() -- "buty" | "bramki" | "notatniki" | nil
	for id, s in LobbyDane.SKLEPY do if ((g.p - s.p) * PLASKO).Magnitude < s.r + 1 then return id end end
	return nil
end
local SKLEP = { buty = "OPEN BOOT SHOP", bramki = "OPEN GOAL SHOP", notatniki = "OPEN NOTEBOOKS" }

---------------------------------------------------------------- pasy: kotek przechodzi z placu na łąkę, z łąki na pustynię i tak dalej, aż do ostatniej krainy
local ruchPasa -- bramkarz i obrońcy pasa, na którym gracza nie ma (niżej, przy ruchu)
local function widok(nr, tak) -- woła okno świata: pas właśnie stanął cały albo zaraz zejdzie
	local s = pola[nr]
	if not s or s.widac == tak then return end
	s.widac, s.stoi = tak, false
	s.kot:pokaz(tak, workspace)
	s.obroncy:pokaz(tak)
	if tak then
		s.odlacz = { Swiat.dodaj(s.obroncy.dom), Swiat.dodaj(s.kot.dom) } -- daleki pas stoi bez ruchu, więc przy przesunięciu świata musi pojechać razem z nim
		if nr ~= g.nr then ruchPasa(s, 1 / 60) end -- od razu na swoje miejsca
	else
		for _, f in s.odlacz do f() end
	end
end
local boiska = {} -- [nr] = boisko gotowe wcześniej niż reszta pasa
local function boiskoPasa(nr) -- oddaje klatki; gotowe czeka poza światem
	boiska[nr] = boiska[nr] or Boisko.nowe(workspace, Katalog.STREFY[nr].id, { zmiana = function(tak) widok(nr, tak) end })
	return boiska[nr]
end
local function budujPas(nr) -- oddaje klatki; przy błędzie nic nie zmienia i można spróbować jeszcze raz
	local s = Katalog.STREFY[nr]
	local k = pewnie("Bramkarz " .. s.id, function() return kot("Obrony", if Skladanka.jest("Obrony", s.obrona) then s.obrona else "tytan") end)
	local b = k and pewnie("Boisko " .. s.id, function() return boiskoPasa(nr) end)
	if not b then return end
	local o = Obroncy.nowe(workspace, s.id)
	o:pokaz(false)
	pola[nr] = { nr = nr, strefa = s, boisko = b, obroncy = o, kot = k, bx = 0, bv = 0, faza = nr }
	if Swiat.stoi(nr) then widok(nr, true) end
end
local function murarz() -- stawia brakujące pasy, po jednym
	while true do
		task.wait(0.1)
		if g.tryb == "scena" or g.tryb == "zamach" or g.tryb == "otwieranie" or g.tryb == "notatnik" then continue end -- w czasie skilla nic nie buduje się w tle
		local nr = brakuje(true)
		if not nr then -- dalsze pasy czekają, aż skill będzie gotowy do strzału
			local kl = klucz()
			if not kl or (gotowa and gotowa.klucz == kl) then nr = brakuje() end
		end
		if nr then budujPas(nr) end
	end
end
local function zapewnij(nr) -- pod zasłoną: czeka, aż pas będzie zbudowany
	pilny = nr
	local od = os.clock()
	while not pola[nr] and os.clock() - od < 60 do task.wait() end
	pilny = nil
	assert(pola[nr], "pas " .. nr .. " nie powstał")
end
local function pilkaOdNowa() -- piłka wraca na początek pasa, szczęście od zera
	g.pp, g.pv, g.ma, g.wolnaOd = Dane.PILKA, ZERO, false, 0
	g.droga, g.moze, g.szcz, g.poziom, g.u, czeka = 0, 0, 1, 0, 0, false
end
local function przejdz(nr, p) -- p: kotek w układzie lobby
	local stary = pola[g.nr]
	if stary then
		pilkaOdNowa()
		stary.boisko:ustawPilke(g.pp, g.obr)
		stary.boisko:czynne(false)
		stary.obroncy:wracaj() -- widać ich jeszcze zza płotu, więc bez przeskoku
	end
	g.nr, g.strefa = nr, if nr > 0 then Katalog.STREFY[nr] else nil
	g.p, proba = p - przesuniecie(), nil
	pilkaOdNowa()
	aura:schowaj()
	if nr > 0 then
		stopTrening()
		Interfejs.proba:zeruj()
		schowajNotes()
		g.sklep, g.cenaMiejsca = nil, nil
		hud:zachec(nil)
		local s = pola[nr]
		boisko, obroncy, bramkarz = s.boisko, s.obroncy, s.kot
		boisko:czynne(true)
		obroncy:wracaj()
		if Otwieranie.przygotuj then task.spawn(Otwieranie.przygotuj, s.strefa.id) end
		g.tryb, g.wejscie = "boisko", g.t
		Interfejs.ekran("boisko")
		hud:krzycz(s.strefa.nazwa, Skille.STREFY[s.strefa.id].b, 1.6)
	else
		g.tryb = "lobby"
		Interfejs.ekran("lobby")
	end
	task.spawn(Stan.akcja, "strefa", g.strefa and g.strefa.id)
end
-- granica pasa z zapasem, żeby kotek stojący na linii nie przeskakiwał tam i z powrotem; na pas, który się jeszcze buduje, nie da się wejść (z przodu trzyma go już Swiat.wypchnij)
local function pilnujGranic(stare)
	local p = g.p + przesuniecie()
	local nr = Swiat.gdzie(p)
	if nr == g.nr or Swiat.gdzie(p + Z * (if nr > g.nr then 1.5 else -1.5)) ~= nr then return end
	if nr > 0 and not (pola[nr] and Swiat.stoi(nr)) then
		g.p, g.v = stare, ZERO
		return hud:krzycz("LOADING...", B.BLEKIT, 0.6)
	end
	przejdz(nr, p)
end
-- Skill gra zawsze w tym samym miejscu świata, więc gdy gracz bierze piłkę na innym pasie, przesuwa się cały świat. Na ekranie nic się nie zmienia.
local function kotwicz()
	if g.nr == 0 or Swiat.nr == g.nr or not g.ma or g.tryb ~= "boisko" then return end
	local v = Swiat.kotwicz(g.nr)
	if v.Magnitude < 1e-3 then return end
	Kamera.przesun(v)
	local function szalik(k)
		for _, s in k and k.konce or {} do for i, q in s.p do s.p[i] = q + v end end
	end
	for _, k in koty do if type(k) == "table" then szalik(k) end end
	for _, k in inni.koty do szalik(k.post) end
end
local function doLobby() -- z przycisku HOME, pod pasami
	if para then return end
	przejdz(0, LobbyDane.START)
	local z = if two.w.krok == 5 then LobbyDane.ZAGRODY[st.nrZagrody] else nil -- samouczek prowadzi do zagrody, a zagrody stoją za plecami: kotek i kamera patrzą od razu na nią
	local d = if z then z.wejscie - LobbyDane.START else nil
	g.v, g.kat = ZERO, if d then math.atan2(-d.X, -d.Z) else LobbyDane.KAT or 0
	Swiat.dokoncz(g.p) -- plac i łąka wchodzą do świata, dalekie pasy schodzą
	Kamera.postaw(Swiat.lobby() * g.p, g.kat)
end
Interfejs.hud.domA:Connect(function()
	if hud.pad and g.t - g.poScenie < 1 then return end -- B na padzie to w scenie SKIP: kto jeszcze nim stuka, nie wyleci z boiska
	if g.tryb == "boisko" and not Interfejs.wOknie() and not Interfejs.dopieroZamkniete() then
		if zaslon(Skille.STREFY.lobby, "LOBBY", doLobby) then g.tryb = "pasy" end
	end
end)

---------------------------------------------------------------- skill na boisku: efekt gra przy kotku i w bramce, ekran zostaje ten sam
local graDzwiek = false
local czasSceny, zanik = 0, nil -- czasSceny: sekundy gry od kopnięcia E
local function miejsceStrzalu(p) -- za blisko bramki albo z boku kotek najpierw odskakuje na dobre miejsce
	local pk = CI * p.modul.PK
	local d = g.p - V3(pk.X, 0, pk.Z)
	local kat = math.clamp(math.atan2(d.X, d.Z), -KAT_MAX, KAT_MAX)
	local r = math.clamp((d * PLASKO).Magnitude, p.modul.DYSTANS or DYSTANS, Dane.TYL + 26)
	return V3(math.clamp(pk.X + sin(kat) * r, -Dane.SZER + 8, Dane.SZER - 8), 0, min(pk.Z + cos(kat) * r, Dane.TYL - 12)) -- nie przy samej linii: kamera za kotkiem weszłaby w trybunę albo w łuk wejścia
end
local function strzel()
	if g.tryb ~= "boisko" or Interfejs.wOknie() or pas > 0 then return end
	if not g.ma then return hud:krzycz("GET THE BALL FIRST!", B.ZLOTO, 0.9) end
	if not proba and (g.szcz - 1) / (g.strefa.maks - 1) < Katalog.STRZAL.minimum then -- to samo sprawdza serwer
		czeka = false
		return hud:krzycz("RUN WITH THE BALL FIRST!", B.ZLOTO, 0.9)
	end
	if not gotowa or gotowa.klucz ~= klucz() or Swiat.nr ~= g.nr or g.t - g.strzalOd < Katalog.STRZAL.odstep + 0.3 then
		czeka, g.naTap = true, nil
		return
	end
	if tapTeraz() and not gotowa.drugiGotowy and (gotowa.bezDrugiego or 0) < 3 then -- scena obrony już jest, scena gola do wystukania jeszcze się buduje: bez niej nie byłoby TAP TAP TAP
		g.naTap = g.naTap or g.t
		if g.t - g.naTap < 6 then
			czeka = true
			return
		end
	end
	czeka, g.naTap = false, nil
	para = gotowa
	local moja = Wzory.silaRazem(st)
	if proba then moja = if para.gol then max(moja, math.ceil(1.25 * g.strefa.sila)) elseif proba.gol == "tap" then math.floor(0.9 * g.strefa.sila) else min(moja, math.floor(0.8 * g.strefa.sila)) end -- liczby na planszach mają pasować do wyniku
	Skladanka.sily(para, moja, g.strefa.sila)
	-- dogrywka: faza "czeka" → "tap" → "moc" | "slabo" → "koniec". Rusza dopiero, gdy pozwoli na nią także serwer (g.odp.tap)
	local potrzeba = if para.drugiGotowy and not para.gol and (not proba or proba.gol == "tap") then Wzory.tap(moja, g.strefa.sila) else nil
	g.dog = if potrzeba then { faza = "czeka", t = 0, moja = moja, wymagana = g.strefa.sila } else nil
	g.tryb, g.zamach, g.skad, g.dokad, g.v = "zamach", 0, g.p, miejsceStrzalu(para), ZERO
	g.trwa = 0.30 + 0.022 * (g.dokad - g.p).Magnitude
	g.odp, g.strzalOd, g.moze = nil, g.t, 0
	aura:wybuch(g.t)
	doping:cisza()
	Dzwiek.poziom(max(1, g.poziom))
	graDzwiek = pcall(Dzwiek.przygotuj, para.atak, para.obrona, para.gol, para.tempo, g.trwa) -- już przy odskoku, żeby wolny telefon zdążył; kłopot z nagraniem nie może zatrzymać strzału
	if proba then
		g.odp = { gol = para.gol, sila = moja, wymagana = g.strefa.sila, pet = proba.pet, tap = potrzeba and { potrzeba = potrzeba, okno = Katalog.STRZAL.tap.okno } }
		return
	end
	local nabite = g.szcz
	task.spawn(function()
		local ok, w = Stan.akcja("strzal", nabite)
		g.odp = if ok then w else { blad = w }
	end)
end
hud.strzal:Connect(function() if not Interfejs.dopieroZamkniete() then strzel() end end) -- E, które zamknęło plecak, nie jest strzałem
local function wejdz()
	g.tryb, czasSceny, g.policzone, g.pomin = "scena", 0, false, false
	local G = BC * g.p
	local miejsce = { G = G, pilka = BC * g.pp, kot = L.pozy(kotek), bramkarz = L.pozy(bramkarz) }
	para.stan:naBoisku(miejsce)
	if g.dog then para.drugi.stan:naBoisku(miejsce) end
	Interfejs.pominWolno(g.dog == nil) -- przed stukaniem też nie: kto z przyzwyczajenia pomija, straciłby gola
	if para.skill.nastroj ~= "dzien" then boisko:nastroj(para.skill.nastroj or "noc", G, BC * Dane.BRAMKA.Position) end
	bloom.Enabled, para.stan.bloom.Enabled = false, true
	para.stan:wyjdzNaBoisko()
	para.stan:ustaw(0, kamera.CFrame)
	boisko:oddaj(true)
	kotek:pokaz(false)
	bramkarz:pokaz(false)
	obroncy:pokaz(false)
	aura:schowaj()
	hud:bramkarze(nil)
	hud:krzycz("", nil, 0) -- napis z boiska nie zostaje na scenie
	Kamera.scena()
	local kier = CI:VectorToWorldSpace(para.stan.gra.kier)
	g.katStrzalu, g.kamOd, g.fovOd = math.atan2(-kier.X, -kier.Z), kamera.CFrame, kamera.FieldOfView
	Interfejs.ekran("scena")
end
local doSklepu -- niżej: po pokazie strzału premium (WATCH) z powrotem do sklepu
local function poStrzale() -- znów zwykłe bieganie, szczęście od zera
	g.poScenie = g.t
	g.tryb, g.droga, g.szcz, g.poziom, g.ma, g.v, g.pv = "boisko", 0, 1, 0, false, ZERO, ZERO
	g.wolnaOd, g.dog = 0, nil
	obroncy:reset()
	obroncy:pokaz(true)
	Interfejs.ekran("boisko")
	if proba then
		local zeSklepu = proba.sklep
		proba = nil
		przebierz() -- z powrotem w strój własnego skilla
		if zeSklepu then doSklepu() end
	end
end
local function otworzKapsule(pet, pilka) -- pet: wynik z serwera albo z panelu admina; pilka: gdzie skończyła na skillu (świat); kotek i piłka już stoją
	g.tryb, g.otwOd, g.klasa = "otwieranie", g.t, Wzory.klasa(pet.id, pet.wariant, pet.rozmiar)
	local klasa = g.klasa
	boisko.pilka.m.Parent, boisko.cien.Parent = nil, nil -- piłkę rysuje teraz kapsuła
	otw = Otwieranie.graj({
		wynik = pet, pilka = pilka and CF(pilka) or nil, kamera = kamera,
		bramkarz = bramkarz and { kot = bramkarz, od = zanik and zanik.bramkarz or L.pozy(bramkarz), t = g.t + 3 * g.nr } or nil,
		powrot = function() return Kamera.za(BC * g.p, g.kat), Kamera.FOV end,
		napis = function(co, dane)
			pokaz:kapsula(co, dane, Wzory.kraina(pet))
			if co == "wynik" or (co == "tasma" and not otw.szybko) then Dzwiek.kapsula(co, klasa, dane.nr and dane.nr / dane.ile) end
		end,
	})
	otw:ustaw(0) -- bramkarz i piłka od razu na swoich miejscach, bez jednej pustej klatki
	kotek:pokaz(false) -- scena gra między kotkiem a bramką; kotek wraca, gdy kamera jedzie z powrotem do niego
	buty:pokaz(nil)
	g.schowany = true
	Interfejs.ekran("scena")
end
local function trybunyWynik(gol) -- trybuny dowiadują się raz, z napisem albo przy pominięciu sceny
	if g.policzone then return end
	g.policzone = true
	g.klasaGola = if gol then Katalog.RZADKOSCI[Katalog.wg.SKILLE[para.atak].rzadkosc].moc else nil
	if gol then doping:gol(g.klasaGola) else doping:jek() end
end
local function wyjdz() -- koniec sceny: kotek i piłka zostają dokładnie tam, gdzie skończył je skill
	Dzwiek.cisza()
	local znane = g.policzone
	if g.odp and not g.odp.blad then trybunyWynik(g.odp.gol) end
	pokaz:lot(nil)
	local ko, br, pi_ = L.pozy(para.stan.kot), L.pozy(para.stan.bramkarz), para.stan.poz
	Skladanka.schowaj(para)
	Interfejs.tapy:stop()
	Interfejs.pominWolno(true)
	para.stan.bloom.Enabled, bloom.Enabled = false, true
	boisko:fala(0, 0)
	boisko:oddaj(false)
	swiatloZ = nil -- skill mógł zmienić światło na nocne
	g.kat = g.katStrzalu
	g.pp = g.p + V3(-sin(g.kat), 0, -cos(g.kat)) * 2.2 + Y * RP
	g.bieg, g.stopa = 0, 0
	pola[g.nr].bx, pola[g.nr].bv = 0.5, 0
	kotek:pokaz(true, workspace)
	buty:pokaz(workspace)
	bramkarz:pokaz(true, workspace)
	zanik = { t = 0, kot = ko, bramkarz = br }
	para = nil
	local w = g.odp
	if w and w.gol and w.pet then
		otworzKapsule(w.pet, pi_)
	else
		poStrzale()
		Kamera.wroc(BC * g.p, g.kat)
		if w and not w.blad and not w.gol then
			g.smutek = 1.6
			if znane then doping:zacheta() end -- jęk minął w scenie; tu już tylko „jeszcze raz!”
			local brak = w.wymagana - w.sila
			hud:krzycz(if w.tap then "SO CLOSE! TAP FASTER!" elseif brak > 0 then "NEED " .. skrot(brak) .. " MORE POWER!" else "SAVED!", if w.tap then B.ZLOTO else B.CZERWIEN, 2.2)
		end
	end
end
local function pokazKotka() -- po scenie kapsuły
	if not g.schowany then return end
	g.schowany = false
	kotek:pokaz(true, workspace)
	buty:pokaz(workspace)
	if g.klasaGola then doping:gol(g.klasaGola, true) end -- kamera wraca do kotka i dopiero teraz widać trybuny
	g.klasaGola = nil
end
local function poOtwarciu()
	otw:usun()
	otw = nil
	pokaz:kapsula("koniec")
	pokaz:kino(nil)
	pokazKotka()
	pola[g.nr].bx, pola[g.nr].bv = 2.2, 0 -- bramkarz wraca na linię z miejsca, z którego rzucił piłkę
	zanik = { t = 0, kot = L.pozy(kotek), bramkarz = L.pozy(bramkarz) }
	boisko.pilka.m.Parent, boisko.cien.Parent = boisko.dom, boisko.dom
	poStrzale()
	przebierz() -- strój mógł się zmienić w czasie sceny
	Kamera.wroc(BC * g.p, g.kat)
	g.radosc = 1.4
	local w = g.odp
	local function oZwierzaku()
		if w.pet.gdzie == "zagroda" then
			if w.prezent then
				Dzwiek.kup()
				return hud:krzycz("TWO'S GIFT: +" .. skrot(w.prezent) .. " PAWS!", B.ZLOTO, 2.6)
			end
			hud:krzycz("+" .. skrot(w.pet.dochod) .. " PAWS / SEC", B.ZIELEN, 1.8)
		elseif w.sprzedany then -- zagroda i plecak pełne: serwer sprzedał najsłabszego, nieraz właśnie tego nowego
			hud:krzycz((if w.pet.gdzie == "sprzedany" then "BAG FULL! PET SOLD FOR " else "BAG FULL! WEAKEST PET SOLD FOR ") .. skrot(w.sprzedany.monety), B.ZLOTO, 2.6)
		elseif w.pet.gdzie == "plecak" then
			hud:krzycz("PEN IS FULL. PET IN YOUR BAG!", B.ZLOTO, 3)
		end
	end
	if not w.nagroda then return oZwierzaku() end
	-- strzał za gole (Katalog.NAGRODY) przyszedł razem ze zwierzakiem z tej kapsuły
	if w.nagroda ~= Kartka.skill then return hud:krzycz(Katalog.wg.SKILLE[w.nagroda].nazwa:upper() .. " IS YOURS!", Katalog.RZADKOSCI.hero.kolor2, 3) end
	g.kartka = { skill = w.nagroda, od = g.t, potem = oZwierzaku }
	task.spawn(Kartka.przygotuj) -- zwykle gotowa już przed golem (robotnik)
	graKartke()
end
local function pominSkill() -- gdy już wolno: skill ruszył, a serwer odpowiedział
	if czasSceny <= 0.6 or pas > 0 or not g.odp or g.odp.blad then return end
	g.pomin = false
	pas, pasBarwy, praca = 0.001, para.skill, wyjdz
	Interfejs.podpis("")
end
Interfejs.pomin:Connect(function()
	if g.tryb == "scena" then
		g.pomin = pas <= 0 -- za wczesne naciśnięcie nie przepada: `skill` pominie scenę, gdy tylko będzie można
		pominSkill()
	elseif g.tryb == "otwieranie" and otw and pas <= 0 and g.t - g.otwOd > 0.7 then -- naciśnięcie, które miało jeszcze pominąć skill, nie zabiera kapsuły
		otw:przyspiesz()
	end
end)
pokaz.naDotyk = function() if g.tryb == "otwieranie" and otw then otw:przyspiesz(true) end end -- dotknięcie ekranu: tylko początek z bramkarzem

---------------------------------------------------------------- panel admina: każda animacja na życzenie, pod zasłoną pasów
local function wolnyDoPokazu() return not para and not otw and pas <= 0 and (g.tryb == "boisko" or g.tryb == "lobby" or g.tryb == "trening") and pola[1] ~= nil end
local function podZaslona(barwy, podpis, f) -- od tej chwili żadne naciśnięcie nie otworzy już niczego na placu
	if not zaslon(barwy, podpis, f) then return false end
	stopTrening()
	g.tryb, g.sklep, g.cenaMiejsca = "pasy", nil, nil
	return true
end
local function naPokaz(nr) -- kotek z piłką przed bramką tego pasa; pasy zasłaniają ekran
	zapewnij(nr)
	przejdz(nr, V3(2, 0, -6 + Swiat.Z[nr]))
	g.v, g.kat = ZERO, 0
	g.pp, g.ma, g.chwyt, g.droga = g.p + V3(0, RP, -2.2), true, 1, g.strefa.droga
	Swiat.dokoncz(g.p + przesuniecie())
	kotwicz()
	Kamera.postaw(Swiat.pas(nr) * g.p, 0)
end
local function petPokazu(p, strefa) -- strefa: gdzie pokazać sekretnego albo bohatera, bo nie mają swojej krainy
	if not p then return nil end
	local x = Katalog.wg.PETY[p.id]
	local wariant, rozmiar = if x.rozmiar then "zwykly" else p.wariant, x.rozmiar or p.rozmiar -- kto ma wielkość w Katalogu (sekretny, bohater), ma jedną postać
	return { id = p.id, wariant = wariant, rozmiar = rozmiar, szansa = Wzory.szansa(p.id, wariant, rozmiar), dochod = Wzory.dochod(p.id, wariant, rozmiar, st.najlepszy), nowy = false, strefa = x.strefa or strefa }
end
local Pokazy = {}
function Pokazy.strzal(x)
	if not wolnyDoPokazu() then return false, "WAIT A SECOND, THE WORLD IS STILL LOADING" end
	local nr = 2 -- obrona bez własnego pasa gra na pustyni
	for i, s in Katalog.STREFY do if s.obrona == x.obrona then nr = i end end
	return podZaslona(Skille.A[x.atak], Katalog.wg.SKILLE[x.atak].nazwa:upper(), function()
		naPokaz(nr)
		proba = { atak = x.atak, obrona = x.obrona, gol = x.gol, pet = petPokazu(x.pet, Katalog.STREFY[nr].id), sklep = x.sklep }
		czeka = true -- strzał padnie sam, gdy pasy odjadą; do tej chwili obrońcy nie zabiorą piłki
		ubierz(kot("Ataki", x.atak))
		if x.pet then Otwieranie.przygotuj(Wzory.kraina(proba.pet)) end
		local od = os.clock()
		local function jest() return gotowa ~= nil and gotowa.klucz == klucz() and (x.gol ~= "tap" or gotowa.drugiGotowy == true) end
		while not jest() and os.clock() - od < 25 do task.wait() end
		if jest() then return end
		proba, czeka = nil, false
		hud:krzycz("COULD NOT BUILD THIS ONE", B.CZERWIEN, 2)
	end)
end
function doSklepu() -- gdy odjadą pasy po pominiętej scenie, pod nową zasłoną wraca na plac i otwiera zakładkę STRIKE
	task.spawn(function()
		repeat task.wait() until pas <= 0
		podZaslona(Skille.STREFY.lobby, "SHOP", function()
			doLobby()
			Interfejs.robux:otworz("strike")
		end)
	end)
end
function Pokazy.sklep(id) -- WATCH w sklepie za Robux: ten strzał z golem w najdalszej krainie, w której gracz strzela gole. Sam pokaz, bez serwera i bez nagród; false: sklep pokazuje wtedy animowany baner
	local cel = Katalog.STREFY[1]
	for _, s in Katalog.STREFY do if Wzory.czyGol(st, s) then cel = s end end
	return Pokazy.strzal({ atak = id, obrona = cel.obrona, gol = true, sklep = true }) == true
end
function Pokazy.kapsula(p)
	if not wolnyDoPokazu() then return false, "WAIT A SECOND, THE WORLD IS STILL LOADING" end
	local strefa = Katalog.wg.STREFY[Katalog.wg.PETY[p.id].strefa] or g.strefa or Katalog.STREFY[1] -- sekretny: kraina, na której gracz stoi
	return podZaslona(Skille.STREFY[strefa.id], Katalog.wg.PETY[p.id].nazwa:upper(), function()
		naPokaz(strefa.nr)
		Otwieranie.przygotuj(strefa.id)
		obroncy:pokaz(false)
		hud:bramkarze(nil)
		Kamera.scena()
		g.odp = { gol = true, pet = petPokazu(p, strefa.id) }
		otworzKapsule(g.odp.pet)
	end)
end
function Pokazy.notatnik(skill) -- ten naprawdę losuje: serwer dokłada notatnik, a wypada z niego wybrany skill
	if not wolnyDoPokazu() then return false, "WAIT A SECOND, THE WORLD IS STILL LOADING" end
	if skill == Kartka.skill then -- strzał za gole: kartka przylatuje tam, gdzie kotek stoi; sam pokaz, bez serwera
		stopTrening()
		g.kartka = { skill = skill, od = g.t }
		task.spawn(Kartka.przygotuj)
		return true
	end
	local id
	for _, n in Katalog.NOTATNIKI do if not id and n.szanse[skill] then id = n.id end end
	if not id then return false, "NO NOTEBOOK HAS THIS SKILL" end
	local function czytaj()
		if not Stan.akcja("proba", { notatnik = id, wymusSkill = skill }) then return end
		for _ = 1, 40 do
			if table.find(st.notesy, id) then break end
			task.wait(0.05)
		end
		wezNotes(id)
		if notes then otworzNotes() end
	end
	if g.nr == 0 then
		task.spawn(czytaj)
		return true
	end
	return podZaslona(Skille.STREFY.lobby, "LOBBY", function()
		doLobby()
		task.delay(0.5, czytaj)
	end)
end

---------------------------------------------------------------- ruch
local function kierunek() -- z klawiatury, gałki albo dotyku, względem kamery; plac i pasy mają tę samą orientację
	local proba = workspace:GetAttribute("Idz") -- do prób
	if proba then return proba end
	if Interfejs.wOknie() then return ZERO end
	local h = gracz.Character and gracz.Character:FindFirstChildOfClass("Humanoid")
	return if h then CI:VectorToWorldSpace(h.MoveDirection) else ZERO
end
local function przodKata(k) return V3(-sin(k), 0, -cos(k)) end
local function wezPilke()
	g.ma, g.chwyt = true, 0
	Dzwiek.dotyk(1)
end

-- RULETKA (Ruletka.luau): obrót z piłką, w którym nikt jej nie odbierze. Kamera zostaje, kręci się sam kotek: g.kat to dalej kierunek biegu, a obrót dochodzi osobno.
local rul = Ruletka.nowa(Katalog.RULETKA)
local kurz -- kostki spod łap
local function obroc()
	if g.tryb ~= "boisko" or czeka or pas > 0 or not wGrze() or Interfejs.wOknie() or Interfejs.dopieroZamkniete() then return end
	if g.t - g.poScenie < 1 or rul.trwa then return end -- Q to w scenie SKIP: kto jeszcze nim stuka, nie zaczyna od ruletki
	if not g.ma then return hud:krzycz("GET THE BALL FIRST!", B.ZLOTO, 0.9) end
	if not rul:gotowa() then return B.drgnij(hud.obrotO) end
	local k = kierunek() * PLASKO
	k = if k.Magnitude > 0.3 then k.Unit else przodKata(g.kat)
	local od, strona = (g.pp - g.p) * PLASKO, if g.skret < 0 then -1 else 1
	local wrog = obroncy.u:grozi()
	if wrog then strona = if k:Cross(Y):Dot(V3(wrog.x, 0, wrog.z) - g.p) > 0 then 1 else -1 end -- odwraca się od obrońcy plecami, więc piłkę zasłania sobą
	rul:start(k.X, k.Z, strona, (math.atan2(-od.X, -od.Z) - g.kat + pi) % (2 * pi) - pi, od.Magnitude, g.pp.Y)
	g.lapa, g.umieObrot, g.nabral = if strona > 0 then "Right" else "Left", true, false
	two.s:zdarzenie("obrot")
	kurz:rusza(g.t, g.p)
	Dzwiek.dotyk(1)
end
hud.obrot:Connect(obroc)
local function nabral() -- obrońca wjechał w ruletkę
	rul:unik()
	g.serii, g.nabral = g.serii + 1, true
	kurz:unik(g.t, g.p)
	hud:krzycz(if g.serii > 1 then "ROULETTE x" .. g.serii .. "!" else "ROULETTE!", B.ZLOTO, 1.0)
	doping:impuls(1)
	Dzwiek.proba("traf", g.serii)
	-- premia do szczęścia najwyżej do tego, w co serwer i tak uwierzy (Akcje.najwiecej ma jeszcze drugą połowę zapasu)
	local ma = max(g.droga, min(g.droga + Katalog.RULETKA.premia * g.strefa.droga, g.moze * (1 + (Katalog.STRZAL.zapas - 1) / 2)))
	if ma - g.droga > 0.01 * g.strefa.droga then hud:plus("+LUCK", uklad() * (g.p + V3(0, 4.5, 0)), B.ZIELEN, g.t) end
	g.droga = ma
	g.szcz = Wzory.nabite(g.strefa, ma)
end
local function krokRuletki(dt, ch) -- → dokąd biegnie; strzał, strata piłki albo wyjście z pasa przerywa obrót i kotek dokręca się z kąta, w którym jest
	if rul.trwa and (g.tryb ~= "boisko" or not g.ma) then g.kat += rul:przerwij() end
	local stoi = Interfejs.wOknie() -- otwarte okno to pauza, także dla obrońców
	local bylo = rul.t
	if rul:krok(if stoi then 0 else dt) then
		Dzwiek.dotyk(0.8)
		if not g.nabral then g.serii = 0 end
	end
	if rul.trwa and bylo < 0.27 and rul.t >= 0.27 then Dzwiek.dotyk(0.7) end -- druga łapa przejmuje piłkę
	g.rw += ((if rul.trwa and rul.t < rul.L.trwa - 0.08 then 1 else 0) - g.rw) * (1 - exp(-dt * 22))
	if g.rw < 0.01 and not rul.trwa then g.rw = 0 end
	if not rul.trwa or stoi then return ch end
	local x, z = rul:kierunek(dt, ch.X, ch.Z)
	return V3(x, 0, z) * rul.L.szybkosc
end
local function naMurawie() return g.p.Z > -Dane.DL - 2 end -- w przejściu obok bramki piłka jest już poza boiskiem: obrońcy tam nie wchodzą, więc i szczęście nie rośnie
local function pilka(dt, pred)
	local t = g.t
	local przod = przodKata(g.kat)
	local prawo = V3(-przod.Z, 0, przod.X)
	local od = (g.pp - g.p) * PLASKO
	if not g.ma and t > g.wolnaOd and od.Magnitude < 3.1 and g.pp.Y < 3 and g.tryb == "boisko" then wezPilke() end
	local stara = g.pp
	if g.ma and rul.trwa then -- krąży z kotkiem tuż pod jego łapą
		local a, dal, wys = rul:pilka()
		a += g.kat + rul.obrot
		g.pp, g.chwyt = g.p + V3(-sin(a) * dal, wys, -cos(a) * dal), 1
		g.pv = (g.pp - stara) / max(dt, 1e-3)
		kurz:smuga(g.t, g.pp)
	elseif g.ma then
		g.chwyt = min(1, g.chwyt + dt * 3.2)
		local u = (g.faza / pi) % 1 -- co pół kroku kolejna łapa trąca piłkę: odskakuje i zwalnia, aż kotek ją dogoni
		local nr = math.floor(g.faza / pi)
		if nr ~= g.trafy then
			g.trafy = nr
			if g.bieg > 0.3 or g.stopa > 0.5 then Dzwiek.dotyk(0.5 + 0.5 * g.bieg) end
		end
		local dal = 2.0 + 0.95 * g.bieg * sin(pi * u ^ 0.8)
		local lat = 0.42 * cos(g.faza) * (1 - 0.35 * g.bieg)
		local cel = g.p + przod * dal + prawo * lat + Y * (RP + 0.16 * g.bieg * sin(pi * u))
		g.pp += (cel - g.pp) * (1 - exp(-dt * mix(7, 24, g.chwyt)))
		g.pv = (g.pp - stara) / max(dt, 1e-3)
	end
	-- szczęście rośnie od przebiegniętej drogi
	if g.tryb == "boisko" and g.t - g.strzalOd > Katalog.STRZAL.odstep then -- serwer też liczy bieg dopiero od tej chwili
		local PR = Wzory.szybkosc(st, true)
		g.moze += Wzory.ladowanie(PR) * dt
		if g.ma and naMurawie() then
			g.droga += Wzory.ladowanie(min(pred, PR)) * dt -- szybszy kotek ładuje szczęście szybciej; rozpęd z ruletki się nie liczy, bo serwer go nie zna
			g.szcz = Wzory.nabite(g.strefa, g.droga)
		end
	end
	if not g.ma then
		g.pv -= Y * 60 * dt
		local p = g.pp + g.pv * dt
		if p.Y < RP then
			p = V3(p.X, RP, p.Z)
			g.pv = V3(g.pv.X, if g.pv.Y < -3 then -0.55 * g.pv.Y else 0, g.pv.Z)
		end
		if p.Y < RP + 0.02 then g.pv *= V3(exp(-1.5 * dt), 1, exp(-1.5 * dt)) end
		if abs(p.X) > Dane.SZER - 0.9 then p, g.pv = V3(math.clamp(p.X, -Dane.SZER + 0.9, Dane.SZER - 0.9), p.Y, p.Z), g.pv * V3(-0.6, 1, 1) end
		if p.Z > Dane.TYL - 0.9 then p, g.pv = V3(p.X, p.Y, Dane.TYL - 0.9), g.pv * V3(1, 1, -0.6) end
		if p.Z < -Dane.DL + 5 then g.pv = V3(g.pv.X, g.pv.Y, max(g.pv.Z, 16)) end -- zza bramki piłka sama wraca na boisko
		g.pp = p
	end
	local dp = (g.pp - stara) * PLASKO
	if dp.Magnitude > 1e-4 then g.obr = CFrame.fromAxisAngle(Y:Cross(dp).Unit, dp.Magnitude / RP) * g.obr end
	boisko:ustawPilke(g.pp, g.obr)
end
local function krokBramkarza(s, dt, cel) -- s: pas; cel: piłka w jego układzie
	local t = g.t
	local celB = math.clamp(cel.X * 0.32, -0.58 * Dane.SZER_BRAMKI, 0.58 * Dane.SZER_BRAMKI) -- drobi w bok za piłką
	local vb = math.clamp((celB - s.bx) * 5, -7, 7)
	s.bv += (vb - s.bv) * (1 - exp(-dt * 8))
	s.bx += s.bv * dt
	s.faza += (abs(s.bv) / 2.4) * 2 * pi * dt
	local bp = V3(s.bx, 0, -Dane.DL + 2.4)
	local d = cel - bp
	local kat = math.atan2(-d.X, -d.Z)
	kat = pi + math.clamp((kat - pi + pi) % (2 * pi) - pi, -0.6, 0.6)
	s.kot:ustaw(Swiat.pas(s.nr) * CF(bp) * KAT(0, kat, 0), {
		t = t + 3 * s.nr, dt = dt, bieg = 0, faza = s.faza, bok = math.clamp(-s.bv / 5, -1, 1), broni = 1, ped = ZERO,
		skok = 0.22 * max(0, sin(t * 4.2 + s.nr)) ^ 2 * (1 - min(1, abs(s.bv))),
	})
end
-- pasy, na których gracza nie ma, ale je widać: bramkarz czeka, obrońcy chodzą po swoim, co druga klatka
local SPOKOJ = { p = V3(0, 0, 400), v = ZERO, pilka = Dane.PILKA, ma = false }
local WIDAC = 175 -- dalej stoją
local nrKlatki = 0
function ruchPasa(s, dt)
	s.stoi = s.obroncy.gotowe
	krokBramkarza(s, dt, V3(3 * sin(g.t * 0.5 + s.nr), 1, 30))
	s.obroncy.C = Swiat.pas(s.nr)
	s.obroncy:ustaw(g.t, dt, SPOKOJ)
	s.boisko:ustaw(g.t, 0)
end
local function pozostalePasy(dt)
	nrKlatki += 1
	local z = g.p.Z + przesuniecie().Z
	for nr, s in pola do
		if not s.widac or nr == g.nr or (nrKlatki + nr) % 2 == 0 then continue end
		if s.stoi and abs(Swiat.Z[nr] - z) > WIDAC then continue end -- raz musi stanąć na swoim miejscu, choćby był daleko
		ruchPasa(s, 2 * dt)
	end
end
local function krokObroncow(dt)
	obroncy.C = Swiat.pas(g.nr)
	if Interfejs.wOknie() then return obroncy:stoj(g.t, dt) end -- otwarte okno to pauza: kotek stoi, więc obrońcy też
	local w = obroncy:ustaw(g.t, dt, {
		p = g.p, v = g.v, pilka = g.pp, unik = rul:chroni(),
		ma = g.ma and g.tryb == "boisko" and naMurawie() and g.t - g.wejscie > 1.5,
		spokoj = czeka or g.t - g.poScenie < 2.5, -- kto już strzelił i czeka na skill albo cieszy się nagrodą, temu nikt nie zabierze piłki: stają przed nim murem
	})
	if g.tryb ~= "boisko" then return end
	if not g.umieObrot and g.ma and rul:gotowa() and not hud.krzykT.Visible and obroncy.u:grozi() then -- pierwszy wślizg, jaki gracz widzi
		g.umieObrot = true
		hud:krzycz(if hud.dotyk then "TAP SPIN TO DODGE!" elseif hud.pad then "PRESS RB TO DODGE!" else "PRESS Q TO DODGE!", B.ZLOTO, 1.8)
	end
	if not w then return end
	if w.co == "unik" then
		nabral()
	elseif w.co == "wybita" then
		two.s:zdarzenie("strata")
		g.ma, g.pv, g.wolnaOd, g.serii = false, w.v, g.t + 0.45, 0
		Dzwiek.dotyk(1)
		hud:krzycz("BALL LOOSE!", B.ZLOTO, 0.8)
	elseif w.co == "wykopana" then -- piłka leci na początek strefy, całe szczęście przepada
		two.s:zdarzenie("strata")
		local cel = V3(Dane.PILKA.X + (math.random() - 0.5) * 8, RP, Dane.PILKA.Z - 1)
		local T = 0.75 + (cel - g.pp).Magnitude / 60
		g.ma, g.wolnaOd = false, g.t + 0.6
		g.pv = V3((cel.X - g.pp.X) / T, (cel.Y - g.pp.Y) / T + 30 * T, (cel.Z - g.pp.Z) / T)
		if g.szcz > 1.05 then hud:krzycz("STOLEN! LUCK LOST!", B.CZERWIEN, 1.5) else hud:krzycz("STOLEN!", B.CZERWIEN, 1.0) end
		g.droga, g.szcz, g.poziom, g.smutek, g.serii, czeka = 0, 1, 0, 1.0, 0, false
		doping:jek()
		Dzwiek.kop(1)
	end
end
local function trybuny(dt, wzrok, sila) -- co klatkę na pasie gracza; wzrok: na co patrzą (układ pasa), sila: 0–1 albo nil, gdy nikt nie biegnie z piłką
	if dopingu ~= boisko then
		dopingu = boisko
		doping:odNowa(g.t)
	end
	doping:krok(dt, g.t, wzrok, sila)
	boisko:ustaw(g.t, doping)
	Dzwiek.doping(doping.doping, dt)
end

local function krok(dt)
	local t = g.t
	local wLobby = not g.strefa
	local C = uklad()
	local stare = g.p
	local ch = if g.tryb == "boisko" or g.tryb == "lobby" or g.tryb == "trening" then kierunek() * PLASKO else ZERO
	if ch.Magnitude > 1 then ch = ch.Unit end
	if g.tryb == "trening" then
		if ch.Magnitude > 0.3 then stopTrening() else ch = ZERO end -- ruch przerywa trening
	end
	local PR = Wzory.szybkosc(st, g.strefa ~= nil and g.ma) -- 2X SPEED: z piłką na boisku tylko trochę szybciej
	ch = krokRuletki(dt, ch)
	g.v += (ch * PR - g.v) * (1 - exp(-dt * (if rul.trwa then 14 elseif ch.Magnitude > 0.1 then 9 else 13)))
	local n = g.p + g.v * dt
	if rul.trwa and Swiat.gdzie(n + przesuniecie()) ~= g.nr then n, g.v = V3(n.X, 0, stare.Z), V3(g.v.X, 0, 0) end -- ruletka nie wynosi z pasa: piłka by przepadła
	local gr, czekaj = Swiat.wypchnij(n + przesuniecie(), 1.3)
	gr -= przesuniecie()
	if czekaj and ch.Magnitude > 0.3 then hud:krzycz("LOADING...", B.BLEKIT, 0.6) end -- następny pas jeszcze się buduje
	if (gr - n).Magnitude > 1e-3 then -- ślizga się po przeszkodzie
		local w = (gr - n).Unit
		g.v -= w * min(0, g.v:Dot(w))
	end
	g.p = gr * PLASKO
	if g.tryb == "boisko" or g.tryb == "lobby" then
		pilnujGranic(stare)
		C, wLobby = uklad(), g.nr == 0
	end
	local odskok, zam, kop = 0, 0, 0
	if g.tryb == "zamach" then -- odskok na miejsce strzału
		local x = min(1, g.zamach / g.trwa)
		g.p = g.skad:Lerp(g.dokad, gladko(0, 1, x))
		odskok = 4 * x * (1 - x) * min(2.2, 0.16 * (g.dokad - g.skad).Magnitude)
	end
	local pred = g.v.Magnitude
	-- obrót: za ruchem, przy strzale do bramki, w treningu do swojej bramki, z notatnikiem tam, gdzie jest miejsce
	local cel = g.kat
	if g.tryb == "zamach" then
		local d = V3(0, 0, Dane.BRAMKA.Z) - g.p
		cel = math.atan2(-d.X, -d.Z)
	elseif g.tryb == "trening" then
		cel = trening.kat
	elseif g.tryb == "notatnik" then
		cel = g.katN
	elseif pred > 1.2 then
		cel = math.atan2(-g.v.X, -g.v.Z)
	end
	local r = (cel - g.kat + pi) % (2 * pi) - pi
	local dk = r * (1 - exp(-dt * 11))
	g.kat += dk
	g.skret += (math.clamp(dk / max(dt, 1e-3) / 6, -1, 1) - g.skret) * (1 - exp(-dt * 8))
	g.bieg += (min(1, pred / 17) - g.bieg) * (1 - exp(-dt * 12))
	g.stopa += ((if g.ma and pred < 2 then 1 else 0) - g.stopa) * (1 - exp(-dt * 8))
	g.faza += (pred / (KROK * max(1, pred / 24)) + 1.15 * g.stopa) * 2 * pi * dt

	if g.tryb == "trening" then
		local w, kopnal, trafil = trening:ustaw(t)
		zam, kop, odskok = w.zamach, w.kop, w.skok
		if kopnal then
			local razy, pierwsze = Interfejs.proba:kop(trening:nastepny())
			if pierwsze then g.radosc = 0.45 end -- po trafionej próbie kotek podskakuje zaraz za złotym kopnięciem
			Stan.kop()
			two.s:zdarzenie("kop")
			Dzwiek.kop(0.7)
			if razy > 1 then Dzwiek.proba("zlote") end
			hud:plus("+" .. skrot(razy * Wzory.zaKopniecie(st)), C * (g.p + trening.d * 2.6 + V3(0, 2.4, 0)), if razy > 1 then B.ZLOTO else B.BIEL, t, razy)
		end
		Interfejs.proba:gdzie(trening:miejsca())
		trening:zloto(Interfejs.proba.podw > 0)
		if trafil then Dzwiek.dotyk(1) end
	elseif not wLobby then
		pilka(dt, pred)
		if not otw then krokBramkarza(pola[g.nr], dt, g.pp) end -- w scenie kapsuły ustawia go Otwieranie
		krokObroncow(dt)
	end

	g.radosc, g.smutek = max(0, (g.radosc or 0) - dt), max(0, g.smutek - dt)
	g.ra += ((if g.radosc > 0 and pred < 3 then 1 else 0) - g.ra) * (1 - exp(-dt * 10))
	g.sm += ((if g.smutek > 0 and pred < 3 then 1 else 0) - g.sm) * (1 - exp(-dt * 7))
	g.tr += ((if notes then 1 else 0) - g.tr) * (1 - exp(-dt * 12))
	local wz = 0
	if not wLobby and not g.ma then
		local d = g.pp - g.p
		if d.Magnitude > 1 then wz = -((math.atan2(-d.X, -d.Z) - g.kat + pi) % (2 * pi) - pi) end
	end
	g.wz += (math.clamp(-wz, -0.8, 0.8) - g.wz) * (1 - exp(-dt * 6))
	local skok = 1.7 * g.ra * abs(sin(t * 6.5)) + odskok
	if kotek then
		local cf = C * CF(g.p + Y * buty.wys) * KAT(0, g.kat + rul.obrot, 0)
		local czyta = if notes and notes.n then notes.n:ustaw(t, dt, cf) else nil
		if czyta then skok += czyta.skok end
		kotek:ustaw(cf, {
			t = t, dt = dt, bieg = g.bieg * (1 - max(zam, kop, g.rw)), faza = g.faza, stopa = g.stopa, skret = g.skret, ped = C:VectorToWorldSpace(g.v),
			zamach = max(zam, czyta and czyta.zamach or 0), kop = max(kop, czyta and czyta.kop or 0), broni = czyta and czyta.broni, zaGlowe = czyta and czyta.zaGlowe, wzrusza = czyta and czyta.wzrusza, -- pozy ze scen notatnika (pole `pozy` modułu)
			radosc = max(g.ra, czyta and czyta.radosc or 0), smutek = max(g.sm, czyta and czyta.smutek or 0), skok = skok, wzrok = if rul.trwa then -0.9 * sin(rul.obrot) else g.wz,
			ruletka = if g.rw > 0 then { w = g.rw, p = C * g.pp, r = RP, lapa = g.lapa, strona = rul.strona } else nil,
			kuca = czyta and czyta.kuca, sklon = czyta and czyta.sklon,
			niesie = if czyta then czyta.niesie else g.tr, czyta = czyta and czyta.czyta, lapy = czyta and czyta.lapy, glowa = czyta and czyta.glowa,
		})
		if zanik then -- z pozy skilla kotek i bramkarz płynnie przechodzą do zwykłego ruchu
			zanik.t += dt
			local x = gladko(0, 0.35, zanik.t)
			L.przenikaj(kotek, zanik.kot, x)
			if bramkarz and zanik.bramkarz then L.przenikaj(bramkarz, zanik.bramkarz, x) end
			if x >= 1 then zanik = nil end
		end
		buty:ustaw(kotek.R)
	end
	if notes and kotek and kotek.R then
		if notes.n then
			notes.n:rysuj(kotek.R)
			kamera.CFrame, kamera.FieldOfView = notes.n:kamera()
			if notes.n.koniec then poNotatniku() end
		else
			notes.m:niesiony(kotek.R)
		end
	end
	-- aura rośnie z nabitym szczęściem
	if g.tryb == "otwieranie" then
		aura:schowaj()
		trybuny(dt, g.pp)
	elseif g.tryb == "pasy" then
		aura:schowaj()
	elseif not wLobby and g.tryb ~= "notatnik" then
		local u = (g.szcz - 1) / max(0.01, g.strefa.maks - 1)
		local poz = 0
		for i, p in PROGI do if u >= p - 1e-3 then poz = i end end
		if poz > g.poziom then
			aura:wybuch(t)
			doping:impuls(poz / #PROGI)
			Dzwiek.poziom(poz)
			if poz == 3 then hud:krzycz("MAX LUCK!", B.ZLOTO, 1.2) end
		end
		g.poziom, g.u = poz, u
		g.widac += ((if g.ma or g.tryb == "zamach" then 1 else 0.45) - g.widac) * (1 - exp(-dt * 7))
		aura:ustaw(t, C * g.p + V3(0, odskok, 0), u, poz, if poz > 0 then BARWY[poz] else Color3.fromRGB(214, 255, 206), g.widac, kamera.CFrame)
		trybuny(dt, if g.ma then g.p else g.pp, if g.tryb == "zamach" then 0 elseif g.ma then Kibice.sila(u, poz, #PROGI, g.bieg) else nil)
		if czeka then
			if not g.ma then czeka = false else strzel() end
		end
	else
		local e = t - (g.wybuch or -9)
		if e < 1.2 then aura:ustaw(t, C * g.p, 0, 0, BARWY[3], 1, kamera.CFrame) elseif g.tryb ~= "pasy" then aura:schowaj() end
		if not wLobby then trybuny(dt, g.p) end -- kartka przyszła na boisku: trybuny patrzą na kotka
	end
end

---------------------------------------------------------------- plac: sklepy, zagroda, rady
local radyOd, celStrzalki = 0, nil
local wyslano = 0
local function wyslijPozycje() -- inni gracze widzą kotka na placu; tego z boiska chowa u nich Inni.luau
	if g.t - wyslano < 0.1 then return end
	wyslano = g.t
	local co = if g.tryb == "trening" then 1 elseif g.tr > 0.5 then 2 elseif g.tryb == "zamach" or g.tryb == "scena" then 4 elseif g.ma then 3 else 0
	Stan.pozycja(g.p + przesuniecie(), g.kat + rul.obrot, g.bieg, co)
end
local function mojaZagroda() -- przed swoją zagrodą: następne miejsce i jego cena; nil, gdy kotek stoi gdzie indziej albo zagroda jest już największa
	local z = LobbyDane.ZAGRODY[st.nrZagrody]
	if not z or not z.ulepsz or ((g.p - z.ulepsz.p) * PLASKO).Magnitude > z.ulepsz.r + 1 then return nil end
	return Wzory.cenaMiejsca(st.miejsca)
end
local function odswiezTabliczke() -- nasza tabliczka „PETS 7/12” i krąg E obok niej; krąg znika, gdy zagroda jest już największa
	local nr, cena = st.nrZagrody, Wzory.cenaMiejsca(st.miejsca)
	lobby:moje(nr)
	if not LobbyDane.ZAGRODY[nr] then return end
	lobby:licznik(nr, { ile = #st.zagroda, miejsca = st.miejsca, cena = cena, stac = cena ~= nil and st.monety >= cena, klawisz = if hud.dotyk then nil elseif hud.pad then "X" else "E", moja = true })
	local krag = if cena then nr else 0
	if g.krag ~= krag then
		g.krag = krag
		lobby:mojaZagroda(if krag > 0 then krag else nil)
	end
end
local function krokLobby()
	local t = g.t
	if g.tryb == "notatnik" or g.tryb == "pasy" then return end
	local sk = if g.tryb == "lobby" then sklepObok() else nil
	local cena = if g.tryb == "lobby" and not sk then mojaZagroda() else nil
	g.sklep, g.cenaMiejsca = sk, cena
	if Interfejs.wOknie() then
		hud:zachec(nil)
	elseif notes then
		hud:zachec("OPEN NOTEBOOK")
	elseif sk then
		hud:zachec(SKLEP[sk])
	elseif cena then
		hud:zachec("PEN SLOT " .. st.miejsca + 1 .. ": +" .. Katalog.ZA_MIEJSCE .. "% PAWS", cena)
	else
		hud:zachec(nil)
	end
	if g.umie and two.w.krok > 0 then g.umie = nil end -- w samouczku mówi to Two
	if g.umie and not Interfejs.wOknie() and not hud.zajete() and not hud.awans and not hud.krzykT.Visible and hud.pasek.cel == hud.pasek.poziom then -- próg siły; czeka, aż znikną okno, koło próby i napis o awansie
		hud:krzycz("YOU CAN BEAT " .. g.umie.bramkarz:upper() .. "!", B.ZIELEN, 2.5)
		Dzwiek.poziom(3)
		g.umie = nil
	end
	if t - radyOd > 0.25 then
		radyOd = t
		odswiezTabliczke() -- także po zmianie sterowania (dotyk, pad, klawiatura)
		local rada
		local z = LobbyDane.ZAGRODY[st.nrZagrody]
		if z and #st.zagroda > 0 and ((g.p - z.wejscie) * PLASKO).Magnitude < 14 then Podpowiedzi.bylWZagrodzie = true end -- widział swoje zwierzaki
		rada, celStrzalki = Podpowiedzi.lobby(st, g.tryb, notes and notes.id, hud.dotyk, hud.pad)
		hud:rada(rada)
		hud.wskaz = if g.tryb ~= "lobby" or notes or celStrzalki or two.w.t1 then nil elseif #st.notesy > 0 then (if hud.pad then nil else 2) elseif not next(st.odkryte) then 1 else nil -- slot, o którym mówi rada
	end
end
local function powieksz() -- jeszcze jedno miejsce w zagrodzie
	if g.kupuje then return end
	if st.monety < g.cenaMiejsca then return hud:krzycz("NEED " .. skrot(math.ceil(g.cenaMiejsca - st.monety)) .. " MORE PAWS", B.CZERWIEN) end
	g.kupuje = true
	task.spawn(function()
		local ok, w = Stan.akcja("zagroda", "powieksz")
		g.kupuje = false
		if not ok then return hud:krzycz(tostring(w):upper(), B.CZERWIEN) end
		Dzwiek.kup()
		g.radosc = 0.9
		hud:krzycz(w.miejsca .. " PETS FIT NOW! +" .. Katalog.ZA_MIEJSCE .. "% PAWS!", B.ZIELEN, 1.6)
	end)
end
hud.uzyj:Connect(function()
	if Interfejs.wOknie() or Interfejs.dopieroZamkniete() then return end
	if notes then otworzNotes() elseif g.sklep then Interfejs.otworz(g.sklep) elseif g.cenaMiejsca then powieksz() end
end)

---------------------------------------------------------------- samouczek: co, kiedy i gdzie, liczy Samouczek.luau; tu dostaje stan gry, a jego wynik idzie do dymka (Interfejs/Dymek.luau), do pingwina na trawie (Przewodnik.luau) i na serwer
do
	local Przewodnik = require(script:WaitForChild("Przewodnik"))
	local LAKA = Dane.PILKA + V3(0, 0, Swiat.Z[1]) -- tu czeka piłka na łące
	local WIDAC = { lobby = true, trening = true, boisko = true, zamach = true }
	local x, dla = { laka = LAKA, sklepy = {} }, {}
	for id, s in LobbyDane.SKLEPY do x.sklepy[id] = s.p end
	local mur, zegna, gest, gestDo = true, nil, nil, 0 -- mur: stoi jeszcze ekran ładowania; zegna: pingwin, który właśnie odchodzi; gest: czeka, aż model się zbuduje
	local GLOS = { tup = "tup", slizg = "pof", puf = "pof", macha = "pisk", brawo = "pisk" } -- nagrane dźwięki Two z zagrody (Dzwiek.sekretny): ciche, a z daleka jeszcze cichsze; „skok” milczy, bo wtedy słychać kopnięcie
	Przewodnik.dzwiek = function(co, gdzie) if GLOS[co] then Dzwiek.sekretny("dwojka", GLOS[co], CF(gdzie)) end end
	local function wyslij(co) -- SKIP albo „już widział”; gdy serwer nie odpowie, jeszcze dwa razy
		task.spawn(function()
			for _ = 1, 3 do
				if Stan.akcja("samouczek", co) then return end
				task.wait(2)
			end
		end)
	end
	hud.pomin:Connect(function()
		two.s:pomin()
		wyslij("pomin")
	end)
	function two.klatka(dt) -- co klatkę, po ruchu kotka i kamery
		local V, p, z = przesuniecie(), two.p, LobbyDane.ZAGRODY[st.nrZagrody]
		mur = mur and gracz.PlayerGui:FindFirstChild("Wczytywanie") ~= nil
		local k = CI:VectorToWorldSpace(kamera.CFrame.LookVector) * PLASKO
		local zaslona = mur or pas > 0
		x.st, x.tryb, x.nr, x.p = st, if zaslona then "pasy" else g.tryb, g.nr, g.p + V
		x.przod = if k.Magnitude > 0.1 then k.Unit else x.przod or przodKata(g.kat)
		x.ma, x.u, x.czeka = g.ma, if g.nr > 0 then g.u or 0 else 0, czeka
		x.dotyk, x.pad, x.okno, x.kolo = hud.dotyk, hud.pad == true, Interfejs.wOknie(), Interfejs.proba.o.Visible
		x.zajete = hud.krzykT.Visible or hud.zajete() or hud.awans ~= nil or hud.nizej ~= nil or hud.zachB ~= nil or g.umie ~= nil
		x.niesie, x.torba = notes ~= nil, Interfejs.torba()
		x.pilka, x.zagroda = if g.nr > 0 then g.pp + V else LAKA, z and z.wejscie
		local w = two.s:klatka(dt, x)
		two.w = w
		Interfejs.rada(w)
		hud:przewodnik(w)
		if w.wyslij then wyslij(w.wyslij) end
		local widac = WIDAC[g.tryb] == true and not zaslona
		if w.nowy and widac then Dzwiek.proba("traf", w.krok) end
		if w.koniec and p then -- drugi gol: wypada zaraz z kapsuły, więc z trawy znika od razu, a po scenie wraca jako nowy i prowadzi do sklepów; po SKIP najpierw się żegna
			p:znikaj(w.koniec == "druzyna")
			zegna, p = p, nil
		end
		if zegna and not widac then
			zegna:znikaj(true)
			zegna = nil
		end
		if w.krok > 0 and not p and g.tryb ~= "zamach" then p = Przewodnik.nowy(workspace, Swiat.lobby) end
		two.p = p
		if not p then return end
		p:pokaz(widac)
		if w.jak then p:idz(w.cel, w.jak) end
		if w.gest then gest, gestDo = w.gest, g.t + 3 end
		if gest and p.widac ~= false then
			p:gest(gest)
			gest = nil
		elseif g.t > gestDo then
			gest = nil
		end
		dla.p, dla.kier, dla.pilka = x.p, przodKata(g.kat), x.pilka
		p:klatka(g.t, dt, dla)
	end
end

---------------------------------------------------------------- jedna chwila skilla i otwierania
local NOC, POPIOL = Color3.fromRGB(140, 120, 158), Color3.fromRGB(122, 124, 142)
-- „TAP TAP TAP!!!” (Interfejs/Tapy.luau liczy, Starcie.luau rysuje słowa): siłowanie zwalnia na czas okna. Kto stuknie dość razy, tego liczba przebija bramkarza,
-- serwer potwierdza gola, a za scenę obrony wchodzi w tej samej klatce scena gola. Tuż przed tym obie wyglądają tak samo (test_tap.py).
local MOC, SLABO, CIERPLIWOSC = 0.80, 0.70, 7 -- sekundy: „POWER UP!”, „SO CLOSE!” i ile czekać na serwer
local function koniecDogrywki(d)
	d.faza, d.t = "koniec", 0
	Skladanka.dogrywka(para, nil)
end
local function dogrywka(d, n, dt) -- d: g.dog, n: chwila, do której doszłaby scena → chwila, w której ma być
	local T, tapy = para.tempo, Interfejs.tapy
	local X = T.TAP
	d.t += dt
	if d.faza == "koniec" then
		if d.t > 0.5 and tapy.faza then -- stuknięcie z rozpędu niczego nie pominie
			tapy:stop()
			Interfejs.pominWolno(true)
		end
		return n
	elseif d.faza == "czeka" then
		if g.odp and not g.odp.tap then -- serwer policzył siłę inaczej: zwykły strzał
			g.dog = nil
			Interfejs.pominWolno(true)
			return n
		end
		if n < T.gra(X.od) then return n end
		if not g.odp then return T.gra(X.od) end
		local ma, x = min(T.scena(n), X.do_), g.odp.tap
		d.faza, d.t, d.s, d.od, d.stoi, g.pomin = "tap", 0, ma, ma, czasSceny, false
		local function liczba(ile) -- siła gracza na planszy rośnie z każdym stuknięciem i dopiero ostatnim przebija bramkarza
			Skladanka.sily(para, if ile >= 1 then max(d.wymagana + 1, d.wymagana * 1.06) else d.moja + 0.97 * ile * (d.wymagana - d.moja), d.wymagana)
		end
		tapy.naStuk = function(ile)
			liczba(ile)
			Dzwiek.tap("stuk", ile)
		end
		tapy.naMoc = function()
			d.faza, d.t, d.od = "moc", 0, d.s
			Dzwiek.tap("moc")
			local y = para.drugi
			graDzwiek = pcall(Dzwiek.przygotuj, y.atak, y.obrona, y.gol, y.tempo)
			if proba then
				d.wynik = { gol = true, sila = d.moja, wymagana = d.wymagana, pet = proba.pet }
				return
			end
			local ile = tapy.ile
			task.spawn(function()
				local ok, w = Stan.akcja("tap", ile)
				d.wynik = if ok then w else { blad = w }
			end)
		end
		tapy.naSlabo = function()
			d.faza, d.t, d.od = "slabo", 0, d.s
			Dzwiek.tap("slabo")
		end
		Dzwiek.tap("start")
		tapy:start(x.potrzeba, x.okno)
	end
	local ile = if d.faza == "tap" then tapy.u else min(1, d.t / (if d.faza == "moc" then MOC else SLABO))
	d.s = mix(d.od, if d.faza == "tap" then X.do_ else X.zamiana, ile)
	Skladanka.dogrywka(para, { faza = d.faza, t = d.t, stuk = tapy.stuk, znika = if d.faza == "tap" then 0 else math.clamp((ile - 0.8) / 0.2, 0, 1) })
	if d.faza == "slabo" and ile >= 1 then
		koniecDogrywki(d)
	elseif d.faza == "moc" and ile >= 1 then
		if d.wynik and d.wynik.gol then
			koniecDogrywki(d)
			g.odp = d.wynik
			para = Skladanka.zamien(para, X.zamiana)
		elseif d.wynik or d.t > CIERPLIWOSC then -- serwer odmówił albo milczy: zostaje obrona, z prawdziwą siłą gracza
			koniecDogrywki(d)
			Skladanka.sily(para, d.moja, d.wymagana)
			graDzwiek = pcall(Dzwiek.przygotuj, para.atak, para.obrona, para.gol, para.tempo)
		end
	end
	return T.gra(d.s)
end
local function skill(dt)
	local T = para.tempo
	local stary, dtGry = czasSceny, dt
	if stary > T.LOT[2] - 0.05 and not g.odp then -- wynik zna serwer; bez odpowiedzi scena czeka przed samym uderzeniem
		dt = 0
		if g.t - g.strzalOd > 15 then g.odp = { blad = "No answer from the server" } end
	end
	local n = stary + dt
	if g.dog then
		n = dogrywka(g.dog, n, dtGry)
		T = para.tempo
	end
	local d = g.dog
	local stuka = d ~= nil and d.faza ~= "czeka" and d.faza ~= "koniec"
	local s = T.scena(n)
	if graDzwiek and not stuka then Dzwiek.graj(n) elseif graDzwiek and d.faza ~= "moc" then Dzwiek.graj(d.stoi) end -- nagranie sceny milknie na czas stukania
	czasSceny = n
	if g.odp and g.odp.blad then -- serwer odmówił: bez wyniku i bez nagrody
		local powod = g.odp.blad
		wyjdz()
		return hud:krzycz(tostring(powod):upper(), B.CZERWIEN)
	end
	if g.pomin then pominSkill() end
	local koniec = T.KONIEC
	local x = gladko(0, 0.6, n) * (if para.gol then 1 else 1 - gladko(koniec - 1.0, koniec - 0.05, n))
	kamera.CameraType = Enum.CameraType.Scriptable
	local od, fov = g.kamOd, g.fovOd -- skąd patrzył gracz; po obronie kamera kończy już za kotkiem
	if n > koniec / 2 then od, fov = Kamera.za(BC * g.p, g.katStrzalu), Kamera.FOV end
	kamera.FieldOfView = mix(fov, para.modul.KAMERA[3], x)
	kamera.CFrame = od:Lerp(para.stan:ujecie(s), x)
	g.zblizenie = mix(g.zblizenie or 0, if stuka then 1 else 0, 1 - math.exp(-(if stuka then 2 else 7) * dtGry))
	if g.zblizenie > 0.002 then -- w czasie stukania kamera powoli zbliża się do siłowania i lekko drga przy każdym stuknięciu
		local puls = math.exp(-12 * Interfejs.tapy.stuk) * g.zblizenie
		kamera.FieldOfView *= 1 - 0.07 * g.zblizenie - 0.012 * puls
		kamera.CFrame *= CF(0.05 * puls * sin(g.t * 90), 0.07 * puls, 0)
	end
	if para.skill.nastroj ~= "dzien" then
		local noc = boisko:fala(300 * math.clamp((s - 0.05) / 1.1, 0, 1) ^ 2, 300 * math.clamp((s - T.DZIEN) / 1.3, 0, 1) ^ 2)
		if noc then
			local k = otoczenie:Lerp(if para.skill.nastroj == "szary" then POPIOL else NOC, noc)
			Lighting.Ambient, Lighting.OutdoorAmbient = k, k
		end
	end
	local t0 = os.clock()
	para.stan:ustaw(min(s, T.KONIEC_SCENY or 15.9), kamera.CFrame)
	if para.stan.kot and para.stan.kot.R then buty:ustaw(para.stan.kot.R) end
	g.koszt = mix(g.koszt or 0, (os.clock() - t0) * 1000, 0.1)
	-- w locie piłki szczęście dolicza się od nabitego do nabite × skill; największa liczba pada razem z uderzeniem
	local od, do_ = T.LOT[1], T.LOT[2]
	if n >= od and n < max(do_ + 0.3, T.BOJ) and (T.SZYBKO or not d or d.faza == "czeka") then -- znika, gdy plansze ruszają: silniejszy strzelec przesuwa swoją pod licznik i ikona skilla była zasłonięta
		local u = math.clamp((n - od) / (do_ - od), 0, 1)
		local mn = Wzory.mnoznikSzczescia(st, para.atak)
		local baza = g.szcz
		pokaz:lot(baza * mn, u, B.ZLOTO, para.stan.poz, baza)
	else
		pokaz:lot(nil)
	end
	-- trybuny: przed kopnięciem milkną, potem kibicują coraz głośniej, aż padnie wynik
	local kop = od - Kibice.L.CISZA.trwa
	if stary < kop and n >= kop then doping:cisza() end
	if n >= T.NAPIS then trybunyWynik(para.gol) end
	trybuny(dtGry, CI * para.stan.poz, if n >= T.NAPIS then nil elseif n < od then 0.4 else 0.6 + 0.4 * math.clamp((n - od) / (T.NAPIS - od), 0, 1))
	if n >= (if para.gol then T.SPOKOJ else koniec) and pas == 0 then wyjdz() end -- po golu od razu kapsuła
end
local PUENTA = { otwarcie = true, laduje = true, lomot = true, pyk = true, wariant = true } -- to słychać także po przyspieszeniu
local function otwieraj(dt)
	local bylo = otw.t or 0
	local koniec = otw:ustaw(if pas > 0 and pas < 1.6 then 0 else dt) -- pod pasami czeka
	if not koniec and g.t - g.otwOd > 36 then koniec = true end -- zwierzak się nie zbudował (najdłuższa scena, SECRET INFINITE, trwa ok. 24 s); i tak już jest w zagrodzie
	if koniec then return poOtwarciu() end
	local jest, ch = otw.t or 0, otw.CH
	for _, d in ch and ch.dzwieki or {} do
		if bylo >= d[1] or jest < d[1] or jest - d[1] >= 0.25 then continue end
		local cisza = if otw.szybko then not (PUENTA[d[2]] or otw.boh and d[1] >= otw.PUE) else otw.szybkoP and d[1] < ch.ladowanie -- po przyspieszeniu wszystkie naraz zlałyby się w jeden trzask; bohater po SKIP dogrywa koniec swojego motywu
		if cisza then continue end
		Dzwiek.kapsula(d[2], d[3] or g.klasa)
		if d[2] == "awans" or d[2] == "mrok" then pokaz:awans(d[3], otw.strefa, otw.wynik)
		elseif d[2] == "otwarcie" and not otw.boh and Katalog.wg.STREFY[otw.strefa].start > 1 then pokaz:awans(1, otw.strefa) end -- na łące orb zaczyna od szarego COMMON i nie ma czym się chwalić; w dalszych krainach już pierwsza nazwa jest nagrodą. Bohater nie wspina się po rzadkościach: dostaje własne HERO!
	end
	if ch then pokaz:dodatek(jest >= ch.dodatek) end -- wielkości i wariantu napis nie zdradza przed sceną
	pokaz:kino(otw:kino())
	kamera.CameraType = Enum.CameraType.Scriptable
	kamera.CFrame, kamera.FieldOfView = otw:kamera()
	if ch and jest >= ch.powrot then -- kotek wraca, gdy kamera minie go w drodze za jego plecy; tuż przed nią zasłoniłby zwierzaka
		local q = kamera.CFrame:PointToObjectSpace(BC * g.p + 2.5 * Y)
		if q.Z < -9 or jest >= ch.koniec - 0.05 then pokazKotka() end
	end
end

---------------------------------------------------------------- start
aura = Aura.nowa(workspace)
kurz = Ruletka.kurz(workspace)
Dzwiek.cisza()
-- Silnik zamienia siatki na części w stałym tempie (ok. 40 na sekundę), więc przed odsłonięciem ekranu powstaje tylko to, co widać ze startu.
-- Plac, łąka i kotek gracza powstają naraz: osobno każde czekało na siatki poprzedniego i start trwał dłużej.
local lakaGotowa, lakaBlad = nil, nil
task.spawn(function() lakaGotowa, lakaBlad = pcall(boiskoPasa, 1) end)
task.spawn(function()
	Stan.czekaj()
	local id = Stan.teraz.skill
	pcall(kot, "Ataki", if id and Skladanka.jest("Ataki", id) then id else "zwykly") -- nieudany powstanie jeszcze raz niżej
end)
lobby = Lobby.nowe(workspace, true)
wczytywanie("Krok", 0.5)
while lakaGotowa == nil do task.wait() end
if not lakaGotowa then error(lakaBlad, 0) end
wczytywanie("Krok", 0.75)
st = Stan.czekaj()
wczytywanie("Krok", 0.85)
odswiezTabliczke()
inni = Inni.nowi(workspace, lobby)
Stan.publiczna(function(id, w) -- cudze tabliczki: ile zwierzaków na ile miejsc, bez przycisku; po wyjściu gracza chowa je Lobby:tabliczka
	if w and id ~= tostring(gracz.UserId) then lobby:licznik(w.zagroda, { ile = #w.pety, miejsca = w.miejsca }) end
end)
trening = Trening.nowy(workspace)
buty:zaloz(st.but or nil)
ubierz(kot("Ataki", skillId()))
Interfejs.start({
	akcja = function(co, ...)
		local ok, w = Stan.akcja(co, ...)
		if ok and co == "kup" then Dzwiek.kup() end
		return ok, w
	end,
	trzymaj = wezNotes,
	slot = slot,
	najlepsze = function() two.s:zdarzenie("najlepsze") end,
	strzal = Pokazy.sklep,
	dzwiek = function(co, nr, ile): boolean? -- sklep za Robux, otwieranie kul, zwierzaki w plecaku i komplet krainy; true: scena kul ma własny dźwięk i nic zastępczego grać nie trzeba
		if co:sub(1, 3) == "kk_" then return Dzwiek.kula(co, nr) end
		if co == "kupione" or co == "przepustka" then Dzwiek.kup()
		elseif co:sub(1, 4) == "pet_" then Dzwiek.pety(co:sub(5), nr)
		elseif co == "komplet" then Dzwiek.komplet(nr, ile)
		elseif co == "drga" then Dzwiek.kapsula("drga", 1)
		elseif co == "laduje" then Dzwiek.kapsula("drga", 2)
		elseif co == "szczebel" then Dzwiek.kapsula("tasma", 1, nr / 8)
		elseif co == "peka" then Dzwiek.kapsula(if nr >= 5 then "awans" else "wynik", nr) end
		return false
	end,
	admin = if st.admin then { strzal = Pokazy.strzal, kapsula = Pokazy.kapsula, notatnik = Pokazy.notatnik, stan = function() return st end, strefa = function() return g.strefa end, proba = function(x)
		if x.samouczek and not wolnyDoPokazu() then return false, "WAIT A SECOND, THE WORLD IS STILL LOADING" end
		local ok, w = Stan.akcja("proba", x)
		if ok and (x.reset or x.samouczek) then Interfejs.proba:odmowa() end -- serwer wyzerował też podwójne kopnięcia
		if ok and x.samouczek then podZaslona(Skille.STREFY.lobby, "TUTORIAL", doLobby) end -- od początku, tam gdzie zaczyna nowy gracz
		return ok, w
	end } else nil,
})
Interfejs.stan(st, st)
Muzyka.wlacz(st.muzyka ~= false) -- wybór z poprzedniej gry
hud:muzyka(st.muzyka ~= false)
for _, x in { hud.nuta, hud.nuta2 } do
	x:Connect(function() -- u gracza od razu, serwer zapamięta po chwili
		if not Interfejs.dopieroZamkniete() then hud:muzyka(Muzyka.przelacz(function(tak) return (Stan.akcja("muzyka", tak)) end)) end
	end)
end
g.silaByla = Wzory.silaRazem(st)
Stan.zmiana(function(s, klucze)
	Interfejs.stan(s, klucze)
	if klucze.zagroda or klucze.miejsca or klucze.monety or klucze.nrZagrody then odswiezTabliczke() end
	local sila = Wzory.silaRazem(s)
	for _, x in Katalog.STREFY do if g.silaByla < x.sila and sila >= x.sila then g.umie = x end end
	if g.umie and sila < g.umie.sila then g.umie = nil end -- słabszy skill założony, zanim napis się pokazał
	g.silaByla = sila
	if klucze.but ~= nil then
		buty:zaloz(s.but or nil)
		g.wybuch = g.t
		aura:wybuch(g.t)
	end
	if klucze.skill then
		przebierz()
		g.wybuch = g.t
		aura:wybuch(g.t)
	end
	if klucze.bramka and g.tryb == "trening" then trening:model(s.bramka) end
	if klucze.notesy and notes and g.tryb ~= "notatnik" and not table.find(s.notesy, notes.id) then schowajNotes() end
end)
wczytywanie("Krok", 0.9)
Mieszanka.czekaj(6)
Mieszanka.szybko(false)
doLobby()
if wczytywanie("Koniec", true) then -- grę odsłania mur ekranu ładowania, więc pasów pod nim już nie ma
	pas = 0
	Interfejs.pas(0, pasBarwy)
else
	pas = 1.001
end
workspace:SetAttribute("StartCzas", math.round((os.clock() - START) * 10) / 10) -- do pomiarów: ile sekund stał zasłonięty ekran
task.spawn(murarz) -- koty z łąki i dalsze pasy
task.spawn(robotnik)

---------------------------------------------------------------- pętla: przed kamerą Robloxa, żeby w lobby krążyła wokół świeżej pozycji kotka
-- Klatka nie może czekać (budować siatek, pytać serwera): następne ruszają wtedy obok niej i każda robi to samo jeszcze raz. Tak powstawało 80 piłek jednego gracza.
local function zmierz(nazwa, f, ...) -- podpis w MicroProfilerze (Ctrl+F6): ile z klatki bierze ta część gry
	debug.profilebegin(nazwa)
	f(...)
	debug.profileend()
end
local function pilnuj(nazwa, f)
	local nr, zglosil = 0, false
	return function(dt)
		nr += 1
		local moja = nr
		shared.C11Klatka = coroutine.running() -- Klocki.siatka pokaże po nim miejsce w kodzie
		f(dt)
		if nr ~= moja and not zglosil then
			zglosil = true
			warn("Klatka " .. nazwa .. " czekała w połowie, minęło w tym czasie klatek: " .. nr - moja)
		end
	end
end
RunService:BindToRenderStep("Crycket11", Enum.RenderPriority.Camera.Value - 1, pilnuj("Crycket11", function(dt)
	dt = min(dt, if g.tryb == "scena" then 0.1 else 0.05)
	g.t += dt
	if pas > 0 then
		local byl = pas
		if not g.pracuje then pas += dt / PAS end
		if byl < 1 and pas >= 1 then
			pas = 1.001
			local f = praca
			praca = nil
			if f then
				g.pracuje = true
				task.spawn(function() -- budowa strefy trwa chwilę, pasy czekają
					local ok, blad = xpcall(f, debug.traceback)
					g.pracuje = false
					if not ok then
						warn(blad)
						g.tryb = "lobby"
						doLobby()
					end
				end)
			end
		end
		if pas >= 2 then pas = 0 end
		Interfejs.pas(pas, pasBarwy)
	end
	local cel = workspace:GetAttribute("Przenies") -- do prób: miejsce w układzie lobby, także na pasach
	if cel and g.tryb ~= "scena" then
		local nr = Swiat.gdzie(cel)
		if nr > 0 and not pola[nr] then
			pilny = nr -- najpierw musi powstać; atrybut czeka
		else
			workspace:SetAttribute("Przenies", nil)
			stopTrening()
			g.v, pilny = ZERO, nil
			if nr ~= g.nr then przejdz(nr, cel) else g.p = cel - przesuniecie() end
		end
	end
	local scena = workspace:GetAttribute("Pokaz") -- do prób, tak samo jak panel admina: "klebek|fala|gol" (gol, tap albo obrona), "kapsula|lis|gold|big" (sekretny i bohater: samo "kapsula|dwojka") albo "notatnik|smok"
	if scena then
		local q = scena:split("|")
		local ok
		local zna = if q[1] == "kapsula" then Katalog.wg.PETY[q[2]] else Skille.A[if q[1] == "notatnik" then q[2] else q[1]]
		if not zna or q[1] == "kapsula" and zna.kula then -- zwierzak z kuli za Robux nie ma krainy ani kapsuły
			ok = true -- zła nazwa: jedno ostrzeżenie zamiast błędu w każdej klatce
			warn("Pokaz: nie ma takiej nazwy: " .. scena)
		elseif q[1] == "kapsula" then ok = Pokazy.kapsula({ id = q[2], wariant = q[3], rozmiar = q[4] })
		elseif q[1] == "notatnik" then ok = Pokazy.notatnik(q[2])
		else ok = Pokazy.strzal({ atak = q[1], obrona = q[2], gol = if q[3] == "tap" then "tap" else q[3] == "gol" }) end
		if ok then workspace:SetAttribute("Pokaz", nil) end
	end
	kotwicz()
	if g.tryb == "scena" then
		zmierz("C11 skill", skill, dt)
	else
		if g.tryb == "zamach" then g.zamach += dt end
		local lad = workspace:GetAttribute("Ladunek") -- do prób: od razu tyle drogi
		if lad and g.strefa then
			g.droga = lad * g.strefa.droga
			workspace:SetAttribute("Ladunek", nil)
		end
		if workspace:GetAttribute("Obroc") then -- do prób: jak naciśnięcie Q
			workspace:SetAttribute("Obroc", nil)
			obroc()
		end
		zmierz("C11 krok", krok, dt)
		if g.strefa then kurz:ustaw(g.t, uklad()) end
		if g.tryb == "otwieranie" then otwieraj(dt) end
		if g.kartka and not (notes and notes.n) then graKartke() end
		if g.nr == 0 then zmierz("C11 krokLobby", krokLobby) end
		if g.tryb == "zamach" and g.zamach >= g.trwa then wejdz() end
	end
	zmierz("C11 kamera", Kamera.klatka, uklad() * g.p, dt)
	zmierz("C11 pasy", pozostalePasy, dt)
	local p = g.p + przesuniecie()
	if g.nr <= 1 then zmierz("C11 lobby", lobby.ustaw, lobby, g.t, dt, { gracz = p }) end
	zmierz("C11 swiat", Swiat.ustaw, p, dt, g.tryb == "zamach" or g.tryb == "scena" or g.tryb == "otwieranie")
	zmierz("C11 two", two.klatka, dt)
	if g.tryb ~= "scena" then swiatlo(p.Z) end
	zmierz("C11 inni", inni.ustaw, inni, g.t, dt, if wGrze() then p else nil)
	wyslijPozycje()
	workspace:SetAttribute("Tryb", g.tryb)
	workspace:SetAttribute("Ma", g.ma)
	workspace:SetAttribute("LuaMB", math.round(gcinfo() / 1024)) -- do pomiarów: pamięć skryptów u gracza
	workspace:SetAttribute("CzasSceny", if g.tryb == "scena" then czasSceny else 0)
	-- muzyka w tle milknie w pojedynku i scenie strzału, przy otwieraniu kapsuły, notatnika i kuli za Robux oraz w pokazie ze sklepu (WATCH); zwykłe okna i samouczek jej nie ruszają
	local kule = Interfejs.robux.pokaz -- powstaje przy pierwszym otwarciu sklepu
	local sam = g.tryb == "zamach" or g.tryb == "scena" or g.tryb == "otwieranie" or g.tryb == "notatnik" or proba ~= nil or kule ~= nil and kule.otwarte
	Muzyka.klatka(if pas > 0 then nil elseif g.strefa then g.strefa.id else "plac", sam)
end))
-- siła nad bramkarzami, których widać z tego miejsca
local listaSil = {}
local function zaSklepem(p) -- z placu napis widać tylko w przejściu między sklepami, nie przez ich dachy
	local L = Swiat.lobby()
	local a, b = L:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position), L:PointToObjectSpace(p)
	local W = LobbyDane.PRZESWIT
	return a.Z > W.z and b.Z < W.z and math.abs(a.X + (b.X - a.X) * (a.Z - W.z) / (a.Z - b.Z)) > W.x
end
local function sily()
	table.clear(listaSil)
	local z = g.p.Z + przesuniecie().Z
	for nr, s in pola do
		local d = z - (Swiat.Z[nr] - Dane.DL) -- jak daleko przed kotkiem stoi ten bramkarz
		if d > -20 and d < 150 then
			local p = Swiat.pas(nr) * V3(s.bx, 7.2, -Dane.DL + 2.4)
			if not zaSklepem(p) then table.insert(listaSil, { p = p, nazwa = s.strefa.bramkarz, sila = s.strefa.sila, jak = Wzory.szanseZ(st, s.strefa) }) end
		end
	end
	return listaSil
end
-- napisy przyklejone do świata: już po ruchu kamery
RunService:BindToRenderStep("Crycket11Napisy", Enum.RenderPriority.Camera.Value + 2, pilnuj("Crycket11Napisy", function(dt)
	local t = g.t
	local C = uklad()
	local swobodnie = not Interfejs.wOknie() and (g.tryb == "boisko" or g.tryb == "zamach" or g.tryb == "lobby" or g.tryb == "trening")
	local w = two.w
	local mowi = w.t1 ~= nil and (w.krok > 0 or w.strzalka ~= nil) -- strzałka należy teraz do Two: stoi tam, gdzie prowadzi, albo nie ma jej wcale
	local tam = if w.strzalka then Swiat.lobby() * w.strzalka else nil
	zmierz("C11 bramkarze", hud.bramkarze, hud, if swobodnie then sily() else nil)
	if g.strefa and (g.tryb == "boisko" or g.tryb == "zamach") then
		hud:szczescie(g.szcz, g.strefa.maks, Wzory.mnoznikSzczescia(st, skillId()), Wzory.ladowanie(Wzory.szybkosc(st, true)) / Katalog.GRACZ.szybkosc)
		local ile, sekundy = rul:odnowa()
		hud:ruletka(ile, sekundy, g.ma and g.serii == 0 and obroncy.u:grozi() ~= nil)
		hud:strzalka(if mowi then tam elseif swobodnie and not g.ma and t > g.wolnaOd then C * (g.pp + Y * 2.4) else nil, t, C * g.p, if w.mocno then 1.5 else nil)
		if g.tryb == "boisko" then hud:rada(if czeka then "GET READY..." else Podpowiedzi.boisko(st, g.strefa, g.u or 0, g.ma, hud.dotyk, hud.pad)) end
	elseif not g.strefa and (g.tryb == "lobby" or g.tryb == "trening") and not Interfejs.wOknie() then
		hud:strzalka(if mowi then tam elseif celStrzalki then C * (celStrzalki + Y * 7) else nil, t, C * g.p, if w.mocno then 1.5 else nil)
	else
		hud:strzalka(nil)
	end
	zmierz("C11 interfejs", Interfejs.klatka, t, dt, g.tryb == "zamach")
end))
