-- Składa pojedynek z trzech folderów: Wspolne + Ataki/<strzał> + Obrony/<obrona> (umowa: KONTRAKT.md).
-- Każda para to świeży klon, więc moduły nie pamiętają poprzedniego wyniku, a nazwa „…Gol” albo „…Obrona” ustala wynik (Czas.luau).
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local S = {}

function S.jest(rodzaj, id) -- rodzaj: "Ataki" albo "Obrony"
	local f = Pojedynek[rodzaj]:FindFirstChild(id)
	return f ~= nil and f:FindFirstChild(if rodzaj == "Ataki" then "Strzal" else "Obrona") ~= nil
end
function S.dane(rodzaj, id) -- siatki kotka w stroju danego skilla
	return require(Pojedynek[rodzaj][id][if rodzaj == "Ataki" then "DaneKota" else "DaneBramkarza"])
end
function S.moc(id) return require(Pojedynek.Ataki[id].StylAtaku).moc end -- siła strzału, ta sama co na planszy
function S.zloz(atak, obrona, gol)
	local m = Pojedynek.Wspolne:Clone()
	m.Name = string.format("Para_%s_%s_%s", atak, obrona, if gol then "Gol" else "Obrona")
	for _, f in { Pojedynek.Ataki[atak], Pojedynek.Obrony[obrona] } do
		for _, x in f:GetChildren() do
			local stary = m:FindFirstChild(x.Name)
			if stary then stary:Destroy() end
			x:Clone().Parent = m
		end
	end
	return m
end
-- Które moduły nie zależą od wyniku (ani od Czas.luau): rysunki, barwy, narzędzia. Druga para z tym samym strzałem i obroną bierze je gotowe, razem z tym, co już policzyły
-- i narysowały (Mix.czesc, L.kopia). Pilnuje tego narzedzia/podglad/test_tap.py.
local WSPOLNE = { Klocki = true, Siatki = true, Cegielki = true, Mix = true, Godla = true, Sceneria = true, Bramka = true }
local function wspolny(nazwa) return WSPOLNE[nazwa] == true or nazwa:match("^Dane") ~= nil or nazwa:match("^Napisy") ~= nil or nazwa:match("^Styl") ~= nil end
S.wspolny = wspolny
-- Skrypt modułu trzyma to, co zwrócił, a jego funkcje trzymają skrypt, więc usunięty klon nigdy nie znikał z pamięci: ok. 4 MB na każdą parę
-- (pomiar w Play 25.12.2026). Pusta tabela rozrywa to koło. Nic z tej pary nie może już potem zagrać.
local function zapomnij(klon) -- oddaje klatki
	local moduly = { klon }
	for _, x in klon:GetDescendants() do if x:IsA("ModuleScript") then table.insert(moduly, x) end end
	for _, x in moduly do
		local ok, w = pcall(require, x)
		if ok and type(w) == "table" and not table.isfrozen(w) then table.clear(w) end
		task.wait()
	end
	klon:Destroy()
end
-- Buduje skill (trwa kilka sekund, oddaje klatki). Zwraca { modul, stan, klon, tempo }.
-- silaA, silaO: prawdziwa siła gracza i bramkarza, od nich zaczyna się i na nich kończy odliczanie na planszach (bez nich: liczby pokazowe).
-- tempo: Tempo.luau tej pary, czyli czas gry → czas sceny (`modul.ujecie/ustaw` dostają `tempo.scena(g)`).
function S.zbuduj(atak, obrona, gol, silaA, silaO, bezCzesci)
	local m = S.zloz(atak, obrona, gol)
	local ok, para = pcall(function()
		for _, pocz in { "Czas", "Klocki", "Napisy", "Dane", "Siatki" } do -- duże pliki wczytują się po jednym na klatkę
			for _, x in m:GetChildren() do
				if x.Name:sub(1, #pocz) == pocz then
					require(x)
					task.wait()
				end
			end
		end
		local modul = require(m)
		if silaA and silaO then modul.sily(silaA, silaO) end
		local stan = modul.nowy(nil, bezCzesci)
		return { modul = modul, stan = stan, klon = m, atak = atak, obrona = obrona, gol = gol, tempo = require(m.Tempo) }
	end)
	if not ok then -- nieudana próba też oddaje pamięć
		zapomnij(m)
		error(para, 0)
	end
	return para
end
-- Drugi wynik tej samej pary, dla dogrywki „TAP TAP TAP!!!”: `para` to obrona, wynik to gol. Kotki, bramka, piłka, plansze i wszystkie rysunki są wspólne, więc kosztuje
-- tylko efekty strzału i obrony. Czeka schowany w `para.drugi`; w środku sceny wchodzi za pierwszego przez S.zamien. Zwalniają się razem.
function S.drugi(para, silaA, silaO)
	local m = S.zloz(para.atak, para.obrona, not para.gol)
	local wziete = {}
	for _, x in para.klon:GetChildren() do
		if wspolny(x.Name) then
			m[x.Name]:Destroy()
			table.insert(wziete, x)
		end
	end
	for _, x in wziete do x.Parent = m end
	local naraz = shared.C11Naraz
	shared.C11Naraz = math.min(naraz or 5, 4) -- obrona z żywą wodą ma teraz dwie edytowalne siatki; razem z kolejką najwyżej 8
	para.naraz = math.min(naraz or 5, 5)
	local ok, x = pcall(function()
		for _, n in { "Czas", "Kot", "Bramkarz", "Starcie", "Obrona", "Strzal" } do -- po jednym na klatkę
			require(m[n])
			task.wait()
		end
		local modul = require(m)
		if silaA and silaO then modul.sily(silaA, silaO) end
		local stan = modul.nowy(nil, false, para.stan)
		return { modul = modul, stan = stan, klon = m, atak = para.atak, obrona = para.obrona, gol = not para.gol, tempo = require(m.Tempo), pierwszy = para }
	end)
	if not ok then -- rysunki wracają do pierwszej pary, reszta znika
		for _, y in wziete do y.Parent = para.klon end
		shared.C11Naraz, para.naraz = naraz, nil
		zapomnij(m)
		error(x, 0)
	end
	para.drugi = x
	return x
end
-- Koniec sceny albo świeża para: wszystko pod wyspę, także efekty drugiego wyniku. Dalej ta sama para może zagrać jeszcze raz, od pierwszego wyniku.
function S.schowaj(para)
	para = para.pierwszy or para
	local d = para.drugi
	if d then
		d.stan.starcie.w.Parent = nil -- napis wyniku drugiego wisi w folderze pierwszego, który o nim nie wie
		d.stan.starcie.dog.stan, d.stan.starcie.dog.f.Parent = nil, nil
		d.stan:schowajSie()
	end
	para.stan:schowajSie()
end
-- Słowa „TAP TAP TAP!!!”, „POWER UP!”, „SO CLOSE!” między planszami (Starcie.luau, W:_dogrywka); stan: { faza, t, stuk, znika } albo nil
function S.dogrywka(para, stan)
	local x = para.stan.starcie.dog
	if x then x.stan = stan end
end
-- W tej samej klatce, przed `ustaw`: od tej chwili gra drugi wynik.
function S.zamien(para, t) -- t: chwila sceny
	para.drugi.stan:zamiast(t)
	return para.drugi
end
-- Inne liczby w gotowej parze (gracz zdążył potrenować, zanim strzelił): wystarczy zawołać przed kopnięciem, a w dogrywce także w trakcie siłowania.
function S.sily(para, silaA, silaO)
	para.modul.sily(silaA, silaO)
	if para.drugi then para.drugi.modul.sily(silaA, silaO) end
end
-- Zwykły strzał kontra zwykły bramkarz: krótki pojedynek z własną osią czasu.
function S.prosta(atak, obrona) return atak == "zwykly" and obrona == "zwykla" end
-- Chwile w sekundach gry bez budowania pary (serwer i interfejs): lot piłki od … do, koniec sceny. Te same liczby co w Tempo.luau.
local CHWILE = { prosta = { od = 0.95, do_ = 2.35, koniec = { [true] = 4.40, [false] = 4.90 } }, skill = { od = 1.70, do_ = 3.59, koniec = { [true] = 8.86, [false] = 8.86 } } }
function S.chwile(atak, obrona, gol)
	local c = CHWILE[if S.prosta(atak, obrona) then "prosta" else "skill"]
	return c.od, c.do_, c.koniec[gol == true]
end
local function rozbierz(para)
	local dom = para.stan.dom
	-- samo dom:Destroy() oddaje pamięć siatek dopiero przy sprzątaniu; Destroy() na siatce oddaje ją od razu
	for i, x in dom:GetDescendants() do
		if x:IsA("MeshPart") then
			local siatka = x.MeshContent.Object
			if siatka then siatka:Destroy() end
		end
		if x:IsA("BasePart") then x:Destroy() end
		if i % 40 == 0 then task.wait() end
	end
	para.stan:usun()
	zapomnij(para.klon)
end
function S.zwolnij(para) -- po kawałku, żeby gra nie stanęła; po dogrywce oba wyniki naraz, bo mają wspólne części
	para = para.pierwszy or para
	if para.drugi then
		local x = para.drugi.stan
		x.starcie.w.Parent, x.starcie.dog.f.Parent = x.dom, x.dom -- odpięte foldery też oddają pamięć
		rozbierz(para.drugi)
		shared.C11Naraz = para.naraz or 5
	end
	rozbierz(para)
end
return S
