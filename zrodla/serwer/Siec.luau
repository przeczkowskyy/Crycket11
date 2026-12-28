-- Łączy graczy ze stanem: tworzy ReplicatedStorage.Siec, wczytuje i zapisuje postęp, przyjmuje prośby i wysyła zmiany.
-- Zasady gry są w Akcje.luau, tu nic się nie liczy.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local GroupService = game:GetService("GroupService")
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("Crycket"):WaitForChild("Katalog"))
local Stan = require(script.Parent:WaitForChild("Stan"))
local Akcje = require(script.Parent:WaitForChild("Akcje"))
local Zapis = require(script.Parent:WaitForChild("Zapis"))
local Publiczne = require(script.Parent:WaitForChild("Publiczne"))
local Zakupy = require(script.Parent:WaitForChild("Zakupy"))
local Pomiar = require(script.Parent:WaitForChild("Pomiar"))
local Siec = {}
local OKRES = 0.5 -- co tyle sekund idą zmiany do klientów

local folder = Instance.new("Folder")
folder.Name = "Siec"
local function nowe(klasa, nazwa)
	local x = Instance.new(klasa)
	x.Name, x.Parent = nazwa, folder
	return x
end
local zdAkcja, zdKop, zdStan = nowe("RemoteFunction", "Akcja"), nowe("RemoteEvent", "Kop"), nowe("RemoteEvent", "Stan")
local publiczne = Publiczne.nowe(nowe("RemoteEvent", "Publiczne"), nowe("UnreliableRemoteEvent", "Poz"))

local gracze = {} -- [Player] = g; wpis pojawia się dopiero po wczytaniu postępu
local zagrody = {} -- [nr] = Player
local zapis

---------------------------------------------------------------- wysyłanie
local function wyslij(gracz, g)
	Stan.minelo(g)
	Stan.samouczek(g)
	Pomiar.sprawdz(gracz, g)
	local zmiany = Stan.zmienione(g)
	if not zmiany then return end
	zdStan:FireClient(gracz, zmiany)
	publiczne:stan(gracz, g.stan, zmiany)
end

local function wykonaj(gracz, ...)
	local g = gracze[gracz]
	if not g then return false, "Loading" end
	local ok, a, b = xpcall(Akcje.wykonaj, function(e) return debug.traceback(tostring(e)) end, g, os.clock(), ...)
	if not ok then
		warn("Akcja gracza " .. gracz.Name .. ": " .. a)
		a, b = false, "Something went wrong"
	end
	if a then wyslij(gracz, g) end -- wynik akcji gracz widzi od razu, nie czeka na OKRES
	return a, b
end

---------------------------------------------------------------- wejście i wyjście
local function otworzSklep() -- DataStore albo nil, gdy go tu nie ma
	if game.GameId == 0 then return nil end -- plik z dysku
	local studio = RunService:IsStudio()
	local ok, sklep = pcall(DataStoreService.GetDataStore, DataStoreService, if studio then "Crycket11_Studio" else "Crycket11")
	if not ok then return nil end
	if studio and not pcall(sklep.GetAsync, sklep, "proba") then return nil end -- Studio bez dostępu do zapisu
	return sklep
end

-- właściciel gry (UserId): konto, które ją ma, a gdy gra należy do grupy, tylko właściciel tej grupy, nie jej członkowie. Pytamy raz na serwer; nil: jeszcze nie wiadomo, 0: nikt
local wlasciciel
local function poznajWlasciciela()
	local kto = 0
	if game.CreatorType == Enum.CreatorType.User then
		kto = game.CreatorId
	elseif game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
		local ok, w = pcall(function() return GroupService:GetGroupInfoAsync(game.CreatorId).Owner.Id end) -- grupa bez właściciela nie ma pola Owner
		if ok and type(w) == "number" then kto = w else warn("Właściciel grupy: " .. tostring(w)) end
	end
	wlasciciel = kto
end

local KOLEJ = { 3, 4, 2, 5, 1, 6 } -- zagrody od środka: samotny gracz ma swoją naprzeciw startu, a nie na końcu placu
assert(#KOLEJ == K.GRACZE, "KOLEJ: tyle zagród, ilu graczy")
local function wejdz(gracz)
	local nr = 0
	for _, i in KOLEJ do
		if not zagrody[i] then
			nr = i
			zagrody[i] = gracz
			break
		end
	end
	local co, dane = zapis:wczytaj(gracz.UserId, function() return gracz.Parent == Players end)
	if co ~= "ok" then
		if gracz.Parent == Players then
			gracz:Kick(if co == "zajete" then "Your save is still open on another server. Please rejoin in a few minutes." else "We could not load your save. Please rejoin.")
		end
		return
	end
	local studio, czekam = RunService:IsStudio(), 0
	while not studio and wlasciciel == nil and czekam < 5 do czekam += task.wait(0.1) end -- klient składa panel admina raz, z pierwszego stanu; czeka tylko ten, kto wszedł na świeży serwer
	if gracz.Parent ~= Players or Zakupy.koniec then -- wyszedł albo serwer właśnie gaśnie: zamek nie może zostać
		zapis:oddaj(gracz.UserId)
		return
	end
	local g = Stan.wczytaj(dane, Random.new())
	-- panel admina: w Studio każdy, w opublikowanej grze tylko jej właściciel; klient dostaje samą informację, że wolno mu pokazać panel
	g.proby = studio or (wlasciciel or 0) > 0 and gracz.UserId == wlasciciel
	g.stan.admin = g.proby or nil
	g.stan.nrZagrody = nr
	Zakupy.wczytany(g)
	g.zapisano = os.clock()
	gracze[gracz] = g
	zdStan:FireClient(gracz, g.stan)
	publiczne:stan(gracz, g.stan, nil)
	publiczne:przywitaj(gracz)
	Zakupy.wszedl(gracz, g)
	Pomiar.wszedl(gracz, g)
end

local function wyjdz(gracz)
	local g = gracze[gracz]
	gracze[gracz] = nil
	for nr, x in zagrody do if x == gracz then zagrody[nr] = nil end end
	publiczne:wyszedl(gracz)
	if g then Zakupy.zapisz(zapis, gracz.UserId, g, true) end
end

local function zapiszTeraz(gracz, g)
	g.zapisano, g.pilne = os.clock(), nil
	local w = Zakupy.zapisz(zapis, gracz.UserId, g, false)
	if w == "stracona" and gracze[gracz] == g then -- inny serwer przejął gracza: ten nie może już nic zapisać
		gracze[gracz] = nil
		gracz:Kick("You joined from another place.")
	end
	return w
end

function Siec.start()
	-- pierwsze i bez czekania: dopóki nie ma odbiorcy paragonów, Roblox sam uznaje je za rozliczone
	Zakupy.start({ gracze = gracze, zapisz = zapiszTeraz, dziala = function() return zapis ~= nil and zapis.sklep ~= nil end })
	task.spawn(poznajWlasciciela)
	folder.Parent = RS
	local sklep = otworzSklep()
	workspace:SetAttribute("ZapisDziala", sklep ~= nil)
	zapis = Zapis.nowy({ sklep = sklep, id = HttpService:GenerateGUID(false) })

	zdAkcja.OnServerInvoke = wykonaj
	zdKop.OnServerEvent:Connect(function(gracz)
		local g = gracze[gracz]
		if g then Akcje.kop(g, os.clock()) end
	end)
	publiczne.poz.OnServerEvent:Connect(function(gracz, p, kat, bieg, co)
		local g = gracze[gracz]
		if not g then return end
		if co == 3 then g.pilka = true end -- 3: niesie piłkę
		publiczne:przyjmijPoz(gracz, p, kat, bieg, co)
	end)

	Players.PlayerAdded:Connect(wejdz)
	Players.PlayerRemoving:Connect(wyjdz)
	for _, gracz in Players:GetPlayers() do task.spawn(wejdz, gracz) end

	local doStanu, doPoz = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		for _, g in gracze do Stan.plyn(g, dt) end
		doStanu += dt
		doPoz += dt
		if doPoz >= 0.1 then
			doPoz = 0
			publiczne:wyslijPoz(Players:GetPlayers())
		end
		if doStanu >= OKRES then
			doStanu = 0
			for gracz, g in gracze do
				wyslij(gracz, g)
				-- pilne: otwarta kula, nowa przepustka, naciśnięta cena paczki albo nagroda za grupę
				if os.clock() - g.zapisano > (if g.pilne then 5 else Zapis.OKRES) then task.spawn(zapiszTeraz, gracz, g) end
			end
			publiczne:wyslij()
		end
	end)

	game:BindToClose(function() -- serwer gaśnie: wszyscy naraz, najwyżej 25 s
		Zakupy.zamknij()
		local zostalo = 0
		for gracz in table.clone(gracze) do
			zostalo += 1
			task.spawn(function()
				wyjdz(gracz)
				zostalo -= 1
			end)
		end
		local koniec = os.clock() + 25
		while (zostalo > 0 or next(zapis.zajety) ~= nil or Zakupy.wToku > 0) and os.clock() < koniec do task.wait(0.1) end
	end)
end
return Siec
