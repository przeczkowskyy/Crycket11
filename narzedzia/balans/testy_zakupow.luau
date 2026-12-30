-- Testy sklepu za Robux na prawdziwych modułach serwera (Siec, Zapis, Stan, Akcje, Zakupy) z udawanym Robloxem: własny zegar i wątki, DataStore z awariami,
-- kilka serwerów naraz, paragony, które wracają tak jak w dokumentacji (przy następnym zakupie i przy wejściu gracza). Kończy się błędem, gdy coś nie przechodzi.
local K, W, Oferta = require(RS.Crycket.Katalog), require(RS.Crycket.Wzory), require(RS.Crycket.Oferta)
K.STRZAL.minimum = 0 -- tu strzela się bez biegu; próg ma test w testy.luau
local dobrze, zle = 0, 0
local function spr(tak, co, ...)
	if tak then dobrze += 1 return end
	zle += 1
	if zle < 40 then print("ŹLE: " .. co, ...) end
end
local function rowne(a, b, co) spr(a == b, co, "jest", a, "miało być", b) end
local function kopia(x) -- tak jak DataStore: same dane, nowe tabele
	if type(x) ~= "table" then
		assert(type(x) == "number" and x == x or type(x) == "string" or type(x) == "boolean", "tego nie da się zapisać: " .. type(x))
		return x
	end
	local w, liczby, teksty = {}, 0, 0
	for k, q in x do
		if type(k) == "number" then liczby += 1 else teksty += 1 end
		w[k] = kopia(q)
	end
	assert((liczby == 0 or teksty == 0) and liczby == #x, "mieszane klucze albo dziury w liście")
	return w
end

---------------------------------------------------------------- udawany Roblox
local PRODUKTY = { kula1 = 101, kula5 = 105, kula10 = 110, moc1 = 121, moc2 = 122, moc3 = 123, lapki1 = 131, lapki2 = 132, lapki3 = 133 }
local NUMERY = { sila2 = 201, monety2 = 202, szczescie2 = 203, szybkosc2 = 204, midas = 205 }
local function numery(tak) -- tak: gra ma założone produkty; nie: same zera, jak dziś w Ofercie
	for id, nr in PRODUKTY do (Oferta.wg.PACZKI[id] or Oferta.wg.LICZBY[id]).produkt = if tak then nr else 0 end
	for id, nr in NUMERY do Oferta.wg.PRZEPUSTKI[id].przepustka = if tak then nr else 0 end
end
do -- prawdziwe numery w Ofercie: każda rzecz ma swój, żadne dwie tego samego
	local byly, ile = {}, 0
	local function nr(n, id) ile += 1 spr(type(n) == "number" and n > 0 and n % 1 == 0 and not byly[n], "numer z Robloxa: " .. id, n) byly[n] = id end
	for id in PRODUKTY do nr((Oferta.wg.PACZKI[id] or Oferta.wg.LICZBY[id]).produkt, id) end
	for id in NUMERY do nr(Oferta.wg.PRZEPUSTKI[id].przepustka, id) end
	rowne(ile, 14, "tyle rzeczy na sprzedaż")
end
local zegar = 0
os = { clock = function() return zegar end, time = function() return 1e9 + math.floor(zegar) end }
Enum = { ProductPurchaseDecision = { PurchaseGranted = "Granted", NotProcessedYet = "NotYet" }, CreatorType = { User = "User", Group = "Group" },
	PlayerPresence = { Connected = "Connected" }, AnalyticsCustomFieldKeys = { CustomField01 = { Name = "CustomField01" } } }
Random = { new = function() return { NextNumber = function() return math.random() end } end }
local ostrzezenia = {}
warn = function(...) table.insert(ostrzezenia, table.concat({ ... }, " ")) end

local spiace, kto, nr = {}, nil, 0 -- wątki; kto: serwer, do którego należy ten, który teraz działa. Padnięty serwer nie budzi już swoich
local function budz(co, s, ...)
	if s and s.padl then return end
	local przed = kto
	kto = s
	local ok, blad = coroutine.resume(co, ...)
	kto = przed
	if not ok then spr(false, "błąd w wątku", blad, debug.traceback(co)) end
end
task.spawn = function(f, ...) budz(if type(f) == "thread" then f else coroutine.create(f), kto, ...) end
task.wait = function(ile)
	nr += 1
	table.insert(spiace, { t = zegar + math.max(ile or 0, 1e-3), od = zegar, nr = nr, co = coroutine.running(), s = kto })
	return coroutine.yield()
end
local function zdarzenie()
	local z = { f = {} }
	function z:Connect(f) table.insert(self.f, f) end
	function z:Fire(...) for _, f in self.f do task.spawn(f, ...) end end
	return z
end
local serwery = {}
local function biegnij(sek)
	local koniec = zegar + sek
	while zegar < koniec - 1e-9 do
		zegar += 0.25
		local juz, dalej = {}, {}
		for _, w in spiace do
			if w.s and w.s.padl then continue end
			table.insert(if w.t <= zegar then juz else dalej, w)
		end
		spiace = dalej
		table.sort(juz, function(a, b) return if a.t ~= b.t then a.t < b.t else a.nr < b.nr end)
		for _, w in juz do budz(w.co, w.s, zegar - w.od) end
		for _, s in serwery do
			if not s.padl and not s.zgaszony then
				kto = s
				s.Heartbeat:Fire(0.25)
				kto = nil
			end
		end
	end
end

local sklep = { dane = {}, przed = 0, po = 0, wolno = 0.2, szansa = 0, zapisow = 0 } -- przed / po: ile następnych zapisów padnie przed / po wpisaniu danych; szansa: awaria losowa
function sklep:GetAsync(k) return self.dane[k] and kopia(self.dane[k]) end
function sklep:UpdateAsync(k, f)
	task.wait(self.wolno)
	if self.przed > 0 then self.przed -= 1 error("awaria przed zapisem") end
	if self.szansa > 0 and math.random() < self.szansa then error("losowa awaria przed zapisem") end
	local w = f(self.dane[k] and kopia(self.dane[k]))
	if w == nil then return nil end
	self.dane[k] = kopia(w)
	self.zapisow += 1
	if self.po > 0 then self.po -= 1 error("awaria po zapisie") end
	if self.szansa > 0 and math.random() < self.szansa / 2 then error("losowa awaria po zapisie") end
	return kopia(w)
end
local kraj, wlasne, bladKraju, bladPrzepustek, spozniony = {}, {}, false, false, {} -- [UserId]: true = zakaz; [UserId] = { [numer] = true }; spozniony[UserId]: ile jeszcze razy własność jest nieaktualna
local pytanOPrzepustki = 0
local pomiar, bladPomiaru = {}, false -- [UserId] = { "1 Player Joined", … }: co poszło do AnalyticsService
local grupa, pytanOGrupe = { wolno = 0.5 }, 0 -- odpowiedź GroupService: { wolno = sekundy, blad, info }
local czlonek, staryGracz, staraLista, bladGrupy, pytanOCzlonka = {}, {}, {}, false, 0 -- [UserId] = true: jest w grupie; stary…[UserId]: ile jeszcze razy pytanie dostanie odpowiedź sprzed dołączenia (pamięć podręczna serwera)
local function stare(t, id) -- → true, dopóki pamięć jest stara
	if (t[id] or 0) <= 0 then return false end
	t[id] -= 1
	return true
end
local function zmierz(gracz, tekst)
	if bladPomiaru then error("AnalyticsService nie działa") end
	spr(gracz.Parent ~= nil and gracz.Presence == "Connected", "mierzymy tylko tych, którzy są w grze", tekst)
	pomiar[gracz.UserId] = pomiar[gracz.UserId] or {}
	table.insert(pomiar[gracz.UserId], tekst)
end

local function instancja(klasa)
	local x = { ClassName = klasa }
	if klasa == "RemoteEvent" or klasa == "UnreliableRemoteEvent" then
		x.OnServerEvent = zdarzenie()
		function x:FireClient(gracz, w) if gracz.dostal and self.Name == "Stan" then for pole, q in w do gracz.dostal[pole] = q end end end
		function x:FireAllClients() end
	end
	return x
end
Instance = { new = instancja }
workspace = { SetAttribute = function() end, GetServerTimeNow = function() return 1e9 + zegar end }
local obecne -- usługi serwera, który właśnie startuje
game.GetService = function(_, n) return if n == "ReplicatedStorage" then RS else assert(obecne[n], "brak usługi " .. n) end
game.CreatorType, game.CreatorId = "User", 1
game.BindToClose = function(_, f) obecne.serwer.gasnie = f end

local function nowySerwer(opcje) -- opcje: { studio, gameId, bezZapisu }
	opcje = opcje or {}
	local s = { Heartbeat = zdarzenie(), nr = #serwery + 1, zdalne = {} }
	local P = { lista = {}, PlayerAdded = zdarzenie(), PlayerRemoving = zdarzenie() }
	function P:GetPlayers() return table.clone(self.lista) end
	function P:GetPlayerByUserId(id)
		assert(type(id) == "number", "UserId musi być liczbą")
		for _, g in self.lista do if g.UserId == id then return g end end
		return nil
	end
	s.P = P
	s.M = { PromptGamePassPurchaseFinished = zdarzenie() }
	function s.M:UserOwnsGamePassAsync(id, numer)
		pytanOPrzepustki += 1
		task.wait(0.3)
		if bladPrzepustek then error("HTTP 500") end
		if (spozniony[id] or 0) > 0 then spozniony[id] -= 1 return false end
		return wlasne[id] ~= nil and wlasne[id][numer] == true
	end
	obecne = {
		serwer = s, Players = P, MarketplaceService = s.M, HttpService = { GenerateGUID = function() return "serwer" .. s.nr end },
		RunService = { Heartbeat = s.Heartbeat, IsStudio = function() return opcje.studio == true end },
		DataStoreService = { GetDataStore = function() if opcje.bezZapisu then error("brak dostępu") end return sklep end },
		PolicyService = { GetPolicyInfoForPlayerAsync = function(_, gracz)
			task.wait(0.4)
			if bladKraju then error("HTTP 500") end
			return { ArePaidRandomItemsRestricted = kraj[gracz.UserId] == true }
		end },
		GroupService = { GetGroupInfoAsync = function(_, id)
			rowne(id, game.CreatorId, "pytanie o właściwą grupę")
			pytanOGrupe += 1
			task.wait(grupa.wolno)
			if grupa.blad then error("HTTP 500") end
			return grupa.info
		end, GetGroupsAsync = function(_, id)
			pytanOCzlonka += 1
			task.wait(0.3)
			if bladGrupy then error("HTTP 429") end
			local w = { { Id = 9, Name = "Inna" } }
			if czlonek[id] and not stare(staraLista, id) then table.insert(w, { Id = game.CreatorId, Name = "Nasza" }) end
			return w
		end },
		AnalyticsService = {
			LogOnboardingFunnelStepEvent = function(_, gracz, nr, nazwa) zmierz(gracz, nr .. " " .. nazwa) end,
			LogCustomEvent = function(_, gracz, nazwa, ile, pola) zmierz(gracz, nazwa .. " " .. ile .. " " .. pola.CustomField01) end,
		},
	}
	game.GameId = opcje.gameId or 77
	for _, w in SERWER do if type(w) == "table" and w ~= SERWER.Parent then WCZYTANE[w] = nil end end
	s.Siec, s.Zakupy, s.Stan = require(SERWER.Siec), require(SERWER.Zakupy), require(SERWER.Stan)
	local dolozony = s.M.ProcessReceipt == nil
	kto = s
	s.Siec.start()
	kto = nil
	spr(dolozony and s.M.ProcessReceipt == s.Zakupy.paragon, "odbiorca paragonów jest od razu po starcie")
	for _, x in { "Akcja", "Kop", "Stan" } do s[x .. "R"] = nil end
	table.insert(serwery, s)
	return s
end
-- RemoteFunction serwera: Siec tworzy ją przez Instance.new, więc łapiemy ją po nazwie
local akcjaR
do
	local stare = Instance.new
	Instance.new = function(klasa)
		local x = stare(klasa)
		if klasa == "RemoteFunction" then akcjaR = x obecne.serwer.akcja = x end
		table.insert(obecne.serwer.zdalne, x)
		return x
	end
end
local function wyjdz(gracz) -- PlayerRemoving, potem Parent = nil
	local s = gracz.s
	local i = table.find(s.P.lista, gracz)
	if not i then return end
	table.remove(s.P.lista, i)
	gracz.dostal = nil
	local przed = kto
	kto = s
	s.P.PlayerRemoving:Fire(gracz)
	kto = przed
	gracz.Parent = nil
end
local function wejdz(s, id, obecnosc) -- obecnosc: Player.Presence; bez niej od razu w grze
	local gracz = { UserId = id, Name = "G" .. id, DisplayName = "G" .. id, Parent = s.P, s = s, dostal = {}, Presence = obecnosc or "Connected", zmianaObecnosci = zdarzenie() }
	function gracz:GetPropertyChangedSignal(pole) return assert(pole == "Presence" and self.zmianaObecnosci, pole) end
	function gracz:Kick(powod) self.wyrzucony = powod wyjdz(self) end
	function gracz:IsInGroupAsync(nr)
		rowne(nr, game.CreatorId, "pytanie o członkostwo we właściwej grupie")
		pytanOCzlonka += 1
		task.wait(0.3)
		if bladGrupy then error("HTTP 429") end
		return czlonek[id] == true and not stare(staryGracz, id)
	end
	table.insert(s.P.lista, gracz)
	kto = s
	s.P.PlayerAdded:Fire(gracz)
	kto = nil
	return gracz
end
local function wolaj(gracz, ...) -- akcja klienta
	kto = gracz.s
	local ok, w = gracz.s.akcja.OnServerInvoke(gracz, ...)
	kto = nil
	return ok, w
end
local function paragon(s, id, produkt, numer) -- → { w = decyzja, gdy już zapadnie }
	local r = {}
	kto = s
	task.spawn(function() r.w = s.M.ProcessReceipt({ PurchaseId = numer, PlayerId = id, ProductId = produkt, CurrencySpent = 99 }) end)
	kto = nil
	return r
end
local function zgas(s, padnij) -- padnij: po BindToClose serwer znika, tak jak naprawdę; bez tego można jeszcze zajrzeć do środka
	kto = s
	task.spawn(function() s.gasnie() s.zgaszony, s.padl = true, padnij end)
	kto = nil
end
local function zapisane(id) return (sklep.dane["User_" .. id] or {}).dane or {} end
local function ileKul(d) -- nieotwarte i otwarte razem
	local n = d.kule or 0
	for _, l in { d.zagroda or {}, d.plecak or {} } do for _, p in l do if K.wg.PETY[p[1]].kula then n += 1 end end end
	return n
end
local G, NIE = "Granted", "NotYet"

---------------------------------------------------------------- oferta i losowanie
do
	numery(false)
	local ile, N, los = {}, 1000000, losowe(20261226)
	for _ = 1, N do
		local id = Oferta.losuj(los)
		ile[id] = (ile[id] or 0) + 1
	end
	print("kula: wypadło w milionie losowań | oferta")
	for _, p in Oferta.PETY do
		local q = p.procent / 100
		spr(math.abs((ile[p.id] or 0) - N * q) <= 4.5 * math.sqrt(N * q * (1 - q)), "szansa " .. p.id, ile[p.id], N * q)
		print(string.format("   %-8s %7.3f%% | %5.1f%%", p.id, (ile[p.id] or 0) / N * 100, p.procent))
	end
	for x, id in { [0] = "kitsune", [0.00499] = "kitsune", [0.00501] = "pegaz", [0.0349] = "pegaz", [0.0351] = "gryf", [0.5499] = "pingwin", [0.5501] = "panda", [1] = "panda" } do
		rowne(Oferta.losuj({ NextNumber = function() return x end }), id, "brzeg losowania " .. x)
	end
	rowne(Oferta.dochod("panda", 0), 16, "podłoga") rowne(Oferta.dochod("kitsune", nil), 200, "bez rekordu") rowne(Oferta.dochod("kitsune", 0 / 0), 200, "NaN") rowne(Oferta.dochod("pingwin", 1000), 1200, "mnożnik")
	rowne(Oferta.paczka(0), nil, "numer 0 to nie produkt") rowne(Oferta.przepustka(0), nil, "numer 0 to nie przepustka") rowne(Oferta.paczka(nil), nil, "brak numeru")
	for _, p in K.PETY do spr(not p.kula, "na liście K.PETY nie ma kuli") end
	for _, p in Oferta.PETY do
		spr(K.wg.PETY[p.id] == p and W.klasa(p.id) == K.RZADKOSCI[p.rzadkosc].moc and W.szansa(p.id) >= 2 and W.prawdopodobienstwo(p.id, "zwykly", "normal", 3000) == p.procent / 100, "wzory znają " .. p.id)
	end
	for _, s in K.STREFY do for _, x in W.szanseStrefy(s.id, 500) do spr(not K.wg.PETY[x.id].kula, "z gola nie wypada zwierzak z kuli") end end
	numery(true)
	local widziane = {}
	for _, l in { Oferta.KULA.paczki, Oferta.LICZBY, Oferta.PRZEPUSTKI } do for _, x in l do
		local n = x.produkt or x.przepustka
		spr(not widziane[n], "numery się nie powtarzają", n)
		widziane[n] = true
	end end
end

---------------------------------------------------------------- jeden zakup, podwójny paragon, dwa naraz
do
	sklep.dane = {}
	local s = nowySerwer()
	local r0 = paragon(s, 5, 101, "p0") -- przed wejściem gracza
	biegnij(1)
	rowne(r0.w, NIE, "gracza nie ma")
	local a = wejdz(s, 5)
	local r = paragon(s, 5, 101, "p0") -- przy wejściu Roblox przynosi go od razu, zanim stan się wczyta
	rowne(r.w, nil, "czeka na wczytanie stanu")
	biegnij(3)
	spr(r.w == G and a.dostal.kule == 1 and zapisane(5).kule == 1 and zapisane(5).paragony[1] == "p0", "zakup przyznany i w zapisie", r.w, a.dostal.kule)
	r = paragon(s, 5, 101, "p0") biegnij(2)
	spr(r.w == G and a.dostal.kule == 1 and zapisane(5).kule == 1, "podwójny paragon: przyznane, ale bez drugiej kuli")
	local r1, r2 = paragon(s, 5, 105, "p1"), paragon(s, 5, 105, "p1") biegnij(3)
	spr(r1.w == G and r2.w == G and zapisane(5).kule == 6, "ten sam paragon dwa razy naraz", zapisane(5).kule)
	r1, r2 = paragon(s, 5, 105, "p2"), paragon(s, 5, 110, "p3") biegnij(3)
	spr(r1.w == G and r2.w == G and zapisane(5).kule == 21 and #zapisane(5).paragony == 4, "dwa różne paragony naraz", zapisane(5).kule)
	-- nieznany i zepsuty
	for _, x in { { 999, "x1" }, { 0, "x2" }, { nil, "x3" }, { "101", "x4" }, { 101, "" }, { 101, nil } } do
		r = paragon(s, 5, x[1], x[2]) biegnij(1)
		rowne(r.w, NIE, "nieznany produkt albo zepsuty paragon zostaje")
	end
	r = paragon(s, nil, 101, "x9") biegnij(1)
	rowne(r.w, NIE, "paragon bez gracza")
	rowne(zapisane(5).kule, 21, "z zepsutych paragonów nic nie przybyło")
	-- wyjście i powrót: numer dalej znany
	wyjdz(a) biegnij(2)
	a = wejdz(s, 5) r = paragon(s, 5, 110, "p3") biegnij(3)
	spr(r.w == G and a.dostal.kule == 21, "po powrocie stary paragon nic nie dodaje", a.dostal.kule)
	rowne(s.Zakupy.wToku, 0, "żaden paragon nie wisi")
	wyjdz(a) biegnij(2) s.padl = true
end

---------------------------------------------------------------- awarie zapisu, wyjście w trakcie, padnięty i zamykany serwer
do
	sklep.dane = {}
	local s = nowySerwer()
	local a = wejdz(s, 6) biegnij(3)
	sklep.przed = 4 -- cała jedna seria prób pada; paragon czeka i zapisuje jeszcze raz
	local r = paragon(s, 6, 105, "a1") biegnij(5)
	spr(r.w == nil and zapisane(6).kule == nil, "zapis pada: jeszcze nie przyznane")
	biegnij(60)
	spr(r.w == G and zapisane(6).kule == 5, "zapis wrócił: przyznane raz", r.w, zapisane(6).kule)
	sklep.po = 1 -- dane weszły, a odpowiedź zginęła
	r = paragon(s, 6, 101, "a2") biegnij(6)
	spr(r.w == G and zapisane(6).kule == 6, "awaria po zapisie: jedna kula", zapisane(6).kule)
	sklep.przed = 1e9 -- zapis nie działa wcale
	r = paragon(s, 6, 101, "a3") biegnij(700)
	spr(r.w == NIE and zapisane(6).kule == 6, "zapis nie działa: paragon zostaje do ponowienia", r.w)
	sklep.przed = 0
	r = paragon(s, 6, 101, "a3") biegnij(15) -- w kolejce stoi jeszcze autozapis z czasu awarii
	spr(r.w == G and zapisane(6).kule == 7 and a.dostal.kule == 7, "ponowiony po awarii daje jedną kulę", zapisane(6).kule)
	-- gracz wychodzi w trakcie zapisu
	r = paragon(s, 6, 110, "a4") wyjdz(a) biegnij(4)
	spr(zapisane(6).kule == 17 and sklep.dane.User_6.sesja == nil, "wyjście w trakcie: kule w zapisie, zamek oddany", zapisane(6).kule)
	a = wejdz(s, 6) r = paragon(s, 6, 110, "a4") biegnij(3)
	spr(r.w == G and a.dostal.kule == 17, "po powrocie bez podwójnych")
	-- gracz wychodzi, a jego ostatni zapis pada: paragon nie może być uznany
	sklep.przed = 1e9
	r = paragon(s, 6, 101, "a5") biegnij(1) wyjdz(a) biegnij(60)
	spr(r.w == NIE and zapisane(6).kule == 17, "nic nie zapisane, więc nie przyznane", r.w)
	sklep.przed = 0
	biegnij(400) -- zamek porzuconej sesji wygasa
	a = wejdz(s, 6) r = paragon(s, 6, 101, "a5") biegnij(3)
	spr(r.w == G and zapisane(6).kule == 18, "ponowiony przy wejściu", zapisane(6).kule)
	-- wyjście w czasie wczytywania
	wyjdz(a) biegnij(2)
	a = wejdz(s, 6) r = paragon(s, 6, 101, "a6") wyjdz(a) biegnij(3)
	spr(r.w == NIE and zapisane(6).kule == 18, "wyszedł przed wczytaniem", r.w)
	-- serwer pada zaraz po przyznaniu w pamięci
	a = wejdz(s, 6) biegnij(2)
	r = paragon(s, 6, 105, "a6") s.padl = true
	biegnij(10)
	rowne(zapisane(6).kule, 18, "padnięty serwer nic nie zapisał")
	local s2 = nowySerwer()
	a = wejdz(s2, 6) biegnij(40)
	spr(a.wyrzucony ~= nil, "zamek padniętego serwera trzyma")
	biegnij(400)
	a = wejdz(s2, 6) r = paragon(s2, 6, 105, "a6") biegnij(3)
	spr(r.w == G and zapisane(6).kule == 23, "drugi serwer przyznaje raz", zapisane(6).kule)
	-- zamknięcie serwera w trakcie
	r = paragon(s2, 6, 101, "a7") zgas(s2) biegnij(6)
	spr(zapisane(6).kule == 24 and s2.zgaszony and sklep.dane.User_6.sesja == nil, "zamknięcie: kule zapisane, zamek oddany", zapisane(6).kule)
	local r2 = paragon(s2, 6, 101, "a8") biegnij(3)
	spr(r2.w == NIE and zapisane(6).kule == 24, "po zamknięciu nic nowego", r2.w)
	s2.padl = true
	-- sesja stracona: inny serwer przejął gracza
	local s3, s4 = nowySerwer(), nowySerwer()
	a = wejdz(s3, 6) biegnij(2)
	sklep.dane.User_6.sesja = { id = "ktoś inny", czas = os.time() }
	r = paragon(s3, 6, 101, "a8") biegnij(3)
	spr(r.w == NIE and a.wyrzucony and zapisane(6).kule == 24, "stracona sesja: nic nie przyznane", r.w, a.wyrzucony)
	sklep.dane.User_6.sesja = nil
	a = wejdz(s4, 6) r = paragon(s4, 6, 101, "a8") biegnij(3)
	spr(r.w == G and zapisane(6).kule == 25, "przyznaje dopiero właściwy serwer", zapisane(6).kule)
	s3.padl, s4.padl = true, true
end

---------------------------------------------------------------- operacje na jednym graczu idą dokładnie w kolejności próśb. Gdy szły jak popadło, stary zapis wchodził czasem po ponownym wczytaniu i kule ginęły
do
	local Zapis = require(SERWER.Zapis)
	local byle = 0
	for _ = 1, 60 do
		local z = Zapis.nowy({ id = "x", czekaj = function(x) task.wait(x + math.random() * 2) end })
		local kolej = {}
		for i = 1, 6 do
			task.spawn(pcall, z._kolejka, z, 1, function() task.wait(math.random() * 2) table.insert(kolej, i) if i == 3 then error("awaria") end end)
			biegnij(0.25)
		end
		biegnij(40)
		if table.concat(kolej) ~= "123456" then byle += 1 end
		rowne(next(z.zajety), nil, "kolejka się opróżnia")
	end
	rowne(byle, 0, "kolejność operacji zapisu")
end

---------------------------------------------------------------- bez działającego zapisu; limit paragonów
do
	sklep.dane = {}
	local s = nowySerwer({ studio = true, bezZapisu = true })
	local a = wejdz(s, 7) biegnij(2)
	local r = paragon(s, 7, 101, "b1") biegnij(2)
	spr(r.w == NIE and a.dostal.kule == 0, "bez DataStore nie przyjmujemy prawdziwych zakupów")
	local ok, powod = wolaj(a, "kule", "kup", "kula1")
	spr(ok == false and powod == "Coming soon", "i nie proponujemy ich", powod)
	s.padl = true
	s = nowySerwer()
	a = wejdz(s, 7) biegnij(2)
	s.Zakupy.LIMIT = 20
	for i = 1, 60 do
		r = paragon(s, 7, 101, "c" .. i) biegnij(1)
		rowne(r.w, G, "zakup " .. i)
		if i % 7 == 0 then -- „c1” Roblox zgubił po swojej stronie: wraca przy zakupach, więc nie wypada z listy
			r = paragon(s, 7, 101, "c1") biegnij(1)
			rowne(r.w, G, "stary paragon c1 dalej znany")
		end
	end
	spr(#zapisane(7).paragony == 20 and table.find(zapisane(7).paragony, "c1") and not table.find(zapisane(7).paragony, "c2") and zapisane(7).kule == 60, "limit listy bez powtórek", #zapisane(7).paragony, zapisane(7).kule)
	-- niezapisane numery nie wypadają, nawet ponad limitem
	sklep.przed = 1e9
	for i = 1, 30 do paragon(s, 7, 101, "d" .. i) end
	sklep.przed = 0
	biegnij(30)
	rowne(zapisane(7).kule, 90, "seria zakupów w czasie awarii")
	s.padl = true
end

---------------------------------------------------------------- tysiące przypadkowych zdarzeń: Roblox przynosi nierozliczone paragony, serwery padają, zapis się psuje. Na końcu każdy ma dokładnie tyle kul, ile kupił
do
	local GRACZY = tonumber(ARG[1]) or 60
	math.randomseed(tonumber(ARG[2]) or 77)
	-- bramy daleko, żeby siły z paczki nie obcinała granica „jedna paczka, jedna brama” (Wzory.doDrugiejBramy; ma swoje testy niżej): tu liczy się tylko, czy nic nie zginęło i nic nie przyszło dwa razy
	local sily = {}
	for i, x in K.STREFY do sily[i] = x.sila if i > 2 then x.sila *= 100 end end
	local kupione, strat, zakupow, powtorek = 0, 0, 0, 0
	for gra = 1, GRACZY do
		sklep.dane, sklep.szansa, sklep.wolno = {}, 0.25, 0.2 + math.random()
		local s, otwarte, ma, maSily, a, id = nowySerwer(), {}, 0, 0, nil, 100 + gra -- otwarte: [numer] = produkt, jeszcze nierozliczony po stronie Roblox
		local function przynies() for numer, p in otwarte do
			powtorek += 1
			local tu = s
			kto = s
			task.spawn(function()
				local w = tu.M.ProcessReceipt({ PurchaseId = numer, PlayerId = id, ProductId = p })
				if w == G and math.random() > 0.15 then otwarte[numer] = nil end -- czasem Roblox gubi odpowiedź
			end)
			kto = nil
		end end
		for krok = 1, 40 do
			if a and a.Parent == nil then a = nil end
			local x = math.random()
			if not a then
				if s.padl or s.zgaszony then s = nowySerwer() end
				a = wejdz(s, id)
				przynies()
			elseif x < 0.35 then
				zakupow += 1
				local paczka = if math.random() < 0.6 then Oferta.KULA.paczki[math.random(1, 3)] else Oferta.LICZBY[math.random(1, 3)] -- nikt tu nie trenuje, więc siła to dokładnie suma kupionych paczek
				otwarte["z" .. krok] = paczka.produkt
				if paczka.ile then ma += paczka.ile else maSily += math.round(60 * paczka.minuty / K.TRENING.odstep) end -- pierwszą bramką, po punkcie za kopnięcie
				if paczka.co and math.random() < 0.5 then wolaj(a, "kule", "kup", paczka.id) end
				przynies()
			elseif x < 0.55 then wolaj(a, "kule", "otworz", math.random(1, 3))
			elseif x < 0.75 then wyjdz(a)
			elseif x < 0.80 then s.padl = true a = nil
			elseif x < 0.85 then zgas(s, true) biegnij(30) a = nil end
			biegnij(if math.random() < 0.2 then 370 else math.random() * 12)
		end
		sklep.szansa = 0
		if a and not s.padl then wyjdz(a) end
		biegnij(400)
		s.padl = true
		for _ = 1, 40 do -- zdrowe wejścia, aż Roblox niczego już nie ma
			s = nowySerwer()
			a = wejdz(s, id)
			przynies()
			biegnij(15)
			wyjdz(a) biegnij(5)
			s.padl = true
			if next(otwarte) == nil then break end
		end
		spr(next(otwarte) == nil, "wszystko rozliczone")
		rowne(ileKul(zapisane(id)), ma, "gracz " .. id .. " ma tyle kul, ile kupił")
		rowne(zapisane(id).sila or 0, maSily, "gracz " .. id .. " ma tyle siły, ile kupił")
		kupione += ma
		if ileKul(zapisane(id)) ~= ma then strat += 1 end
		table.clear(serwery)
	end
	print(string.format("przypadkowe awarie: %d graczy, %d zakupów (%d kul), %d dostarczeń paragonów, graczy z inną liczbą kul: %d", GRACZY, zakupow, kupione, powtorek, strat))
	sklep.szansa, sklep.wolno = 0, 0.2
	for i, x in K.STREFY do x.sila = sily[i] end
end

---------------------------------------------------------------- kraje
do
	sklep.dane, ostrzezenia = {}, {}
	local s = nowySerwer()
	kraj[8] = true
	local a = wejdz(s, 8) biegnij(3)
	spr(a.dostal.losoweWolno == false and a.dostal.losoweZakaz == true, "zakaz widać u klienta")
	for _, id in { "kula1", "kula10", "szczescie2" } do
		local ok, w = wolaj(a, "kule", "kup", id)
		spr(ok == false and w == s.Zakupy.ZAKAZ, "zakaz: " .. id, w)
	end
	local ok, w = wolaj(a, "kule", "kup", "sila2")
	spr(ok and w.numer == 201 and w.rodzaj == "przepustka", "zwykłą przepustkę wolno", w)
	local r = paragon(s, 8, 105, "k1") biegnij(2) -- kupione poza grą albo przed przeprowadzką
	spr(r.w == G and zapisane(8).kule == 5, "zapłacone zawsze się należy")
	ok, w = wolaj(a, "kule", "otworz", 1)
	spr(ok == false and a.dostal.kule == 5, "ale kuli nie da się tu otworzyć", w)
	wlasne[8] = { [203] = true }
	wyjdz(a) biegnij(2) a = wejdz(s, 8) biegnij(3)
	spr(a.dostal.przepustki.szczescie2 and W.razy(a.dostal, "szczescie2") == 1, "2X LUCK zostaje własnością, ale nie działa")
	wyjdz(a) kraj[8] = nil biegnij(2) a = wejdz(s, 8) biegnij(3)
	spr(a.dostal.losoweWolno and W.razy(a.dostal, "szczescie2") == 2 and wolaj(a, "kule", "otworz", 5), "po powrocie wszystko działa")
	-- usługa nie odpowiada
	bladKraju = true
	local b = wejdz(s, 9) biegnij(20)
	spr(b.dostal.losoweWolno == false and b.dostal.losoweZakaz == false, "nie wiadomo")
	ok, w = wolaj(b, "kule", "kup", "kula1")
	spr(ok == false and w == s.Zakupy.NIEWIADOMO, "nie wiadomo, więc nie sprzedajemy", w)
	b.g = nil
	bladKraju = false biegnij(40)
	ok, w = wolaj(b, "kule", "kup", "kula5")
	spr(b.dostal.losoweWolno and ok and w.numer == 105 and w.rodzaj == "paczka", "usługa wróciła, sprawdza się samo", w)
	s.padl = true
end

---------------------------------------------------------------- przepustki
do
	sklep.dane = {}
	local s = nowySerwer()
	wlasne[10] = { [201] = true }
	local a = wejdz(s, 10) biegnij(3)
	spr(a.dostal.przepustki.sila2 and not a.dostal.przepustki.monety2 and W.zaKopniecie(a.dostal) == 2, "przepustka sprzed wejścia działa")
	-- kupno w trakcie gry: samo zdarzenie nie wystarcza
	kto = s s.M.PromptGamePassPurchaseFinished:Fire(a, 202, true) kto = nil biegnij(130)
	spr(not a.dostal.przepustki.monety2, "podrobione zdarzenie nic nie daje")
	kto = s s.M.PromptGamePassPurchaseFinished:Fire(a, 202, false) s.M.PromptGamePassPurchaseFinished:Fire(a, 999, true) kto = nil biegnij(2)
	wlasne[10][202], spozniony[10] = true, 2
	kto = s s.M.PromptGamePassPurchaseFinished:Fire(a, 202, true) s.M.PromptGamePassPurchaseFinished:Fire(a, 202, true) kto = nil biegnij(12)
	spr(a.dostal.przepustki.monety2, "kupiona w grze działa, także gdy Roblox chwilę zwleka")
	local ok, w = wolaj(a, "kule", "kup", "monety2")
	spr(ok == false and w == "Already owned", "drugi raz nie sprzedajemy", w)
	-- kupiona na stronie w czasie gry
	wlasne[10][204] = true biegnij(310)
	spr(a.dostal.przepustki.szybkosc2, "kupiona poza grą dochodzi sama")
	biegnij(10) wyjdz(a) biegnij(2)
	rowne(table.concat(zapisane(10).przepustki, ","), "monety2,sila2,szybkosc2", "ostatni znany stan w zapisie")
	-- błąd sprawdzenia to „nie wiadomo”
	bladPrzepustek = true
	a = wejdz(s, 10) biegnij(30)
	spr(a.dostal.przepustki.sila2 and a.dostal.przepustki.monety2, "Roblox nie odpowiada: kupione działa dalej")
	local b = wejdz(s, 11) wlasne[11] = { [203] = true } biegnij(30)
	spr(not b.dostal.przepustki.szczescie2, "nieznane nie działa na zapas")
	bladPrzepustek = false biegnij(65)
	spr(b.dostal.przepustki.szczescie2 and a.dostal.przepustki.sila2, "ponowione po awarii")
	-- zapis mówi „ma”, a Roblox na pewno „nie” (zwrot pieniędzy)
	wyjdz(a) biegnij(2) wlasne[10][202] = nil a = wejdz(s, 10) biegnij(3)
	spr(a.dostal.przepustki.monety2 == nil and a.dostal.przepustki.sila2, "cofnięta przepustka znika")
	for i = 1, 5 do wlasne[12] = wlasne[12] or {} wlasne[12][200 + i] = true end
	local c = wejdz(s, 12) biegnij(3)
	local bylo = pytanOPrzepustki
	wyjdz(a) wyjdz(b) biegnij(700)
	spr(c.dostal.przepustki.szybkosc2 and pytanOPrzepustki == bylo, "kto ma wszystkie, o tego już nie pytamy", pytanOPrzepustki - bylo)
	s.padl = true
end

---------------------------------------------------------------- skutki przepustek na serwerze
do
	WCZYTANE[SERWER.Zakupy], WCZYTANE[SERWER.Stan], WCZYTANE[SERWER.Akcje] = nil, nil, nil
	local Stan, Akcje, Zakupy = require(SERWER.Stan), require(SERWER.Akcje), require(SERWER.Zakupy)
	local function para(...) -- dwóch takich samych graczy, drugi z przepustkami
		local a, b = Stan.nowy(losowe(5)), Stan.nowy(losowe(5))
		for _, id in { ... } do Zakupy.ustaw(b, id, true) end
		return a, b
	end
	local a, b = para("sila2")
	for i = 1, 50 do Akcje.kop(a, i * 2) Akcje.kop(b, i * 2) end
	spr(a.stan.sila == 50 and b.stan.sila == 100, "siła za kopnięcie ×2", a.stan.sila, b.stan.sila)
	local function pasek(s) local x = s.xp for p = 1, s.poziom - 1 do x += W.xpMax(p) end return x end
	spr(pasek(a.stan) == 50 and pasek(b.stan) == 100, "pasek poziomu rośnie o tyle samo co siła", pasek(a.stan), pasek(b.stan))
	b.stan.podwojne = 1
	Akcje.kop(b, 200)
	rowne(b.stan.sila, 104, "próba przy bramce mnoży się z przepustką")
	a, b = para("monety2")
	for _, g in { a, b } do Stan.dodajZwierzaka(g, "lis", "gold", "normal") Stan.plyn(g, 10) end
	spr(a.stan.dochod == 135 and b.stan.dochod == 270 and a.stan.monety == 1350 and b.stan.monety == 2700, "monety z zagrody ×2", b.stan.dochod)
	rowne(Stan.sprzedaj(b, "zagroda", 1), Stan.sprzedaj(a, "zagroda", 1), "sprzedaż bez przepustki")
	for _ = 1, 3 do Zakupy.ustaw(b, "monety2", true) end
	Stan.dodajZwierzaka(b, "lis", "zwykly", "normal")
	rowne(b.stan.dochod, 90, "włączona kilka razy dalej ×2")
	Zakupy.ustaw(b, "monety2", false)
	rowne(b.stan.dochod, 45, "wyłączona")
	-- szybkość i przycinanie szczęścia
	a, b = para("szybkosc2")
	spr(W.szybkosc(b.stan) == 34 and W.szybkosc(b.stan, true) == 17 * 1.25, "szybkość poza boiskiem ×2, z piłką ×1.25")
	for _, g in { a, b } do g.stan.sila = 1e9 Akcje.wykonaj(g, 10, "strefa", "candy") end
	rowne(W.szybkosc(b.stan), 17 * 1.25, "na pasie sama z siebie ×1.25")
	rowne(W.szybkosc(b.stan, false), 34, "na pasie bez piłki ×2")
	local t = 10 + 15
	local uczciwie = W.nabite("candy", 14 * W.ladowanie(17 * 1.25))
	local _, x = Akcje.wykonaj(b, t, "strzal", uczciwie)
	rowne(x.nabite, uczciwie, "uczciwy bieg z 2X SPEED nie jest przycięty")
	local _, y = Akcje.wykonaj(a, t, "strzal", uczciwie)
	spr(y.nabite < uczciwie, "bez przepustki tyle się nie da")
	local _, z = Akcje.wykonaj(b, t + 13, "strzal", 999)
	local kres = W.nabite("candy", 10 * W.ladowanie(17 * 1.25) * K.STRZAL.zapas + W.ladowanie(17 * 1.25) * K.STRZAL.sekundy)
	spr(math.abs(z.nabite - kres) < 1e-9 and kres < 12, "oszust dostaje najwyżej to, co dało się wybiegać", z.nabite, kres)
	a = Stan.nowy(losowe(1)) a.stan.sila = 1e9 -- przepustka kupiona w połowie biegu nie działa wstecz
	Akcje.wykonaj(a, 0, "strefa", "candy")
	zegar = 10
	Zakupy.ustaw(a, "szybkosc2", true)
	_, x = Akcje.wykonaj(a, 10, "strzal", 999)
	spr(math.abs(x.nabite - W.nabite("candy", 170 * K.STRZAL.zapas + W.ladowanie(17 * 1.25) * K.STRZAL.sekundy)) < 1e-9, "kupno w biegu nie działa wstecz", x.nabite)
	a, b = para("szczescie2")
	for _, g in { a, b } do g.stan.sila = 1e9 Akcje.wykonaj(g, 10, "strefa", "trawa") end
	_, x = Akcje.wykonaj(a, 60, "strzal", 3) _, y = Akcje.wykonaj(b, 60, "strzal", 3)
	spr(x.szczescie == 3 and y.szczescie == 6 and y.nabite == 3, "szczęście strzału ×2", y.szczescie)
	b.stan.losoweZakaz = true
	_, y = Akcje.wykonaj(b, 160, "strzal", 3)
	rowne(y.szczescie, 3, "w kraju z zakazem kupione szczęście nie działa")
	local sk = W.skutekSzczescia(a.stan, "trawa")
	for nazwa, l in sk do
		local p, q = 0, 0
		for _, w in l do p += w.przed q += w.po end
		spr(math.abs(p - 1) < 1e-9 and math.abs(q - 1) < 1e-9, "skutek 2X LUCK sumuje się do 100%: " .. nazwa)
	end
	-- przepustki działają tak samo w każdej krainie, także w dwóch ostatnich: siła i szczęście ×2, zwierzak z kuli idzie za rekordem stamtąd, a liczby mieszczą się w siedmiu znakach
	for _, x in K.STREFY do
		local c, d = Stan.nowy(losowe(4)), Stan.nowy(losowe(4))
		for _, id in { "sila2", "monety2", "szczescie2" } do Zakupy.ustaw(d, id, true) end
		for _, g in { c, d } do
			g.stan.sila, g.stan.bramka = x.sila, K.BRAMKI[#K.BRAMKI].id
			Akcje.wykonaj(g, 10, "strefa", x.id)
		end
		local _, w = Akcje.wykonaj(c, 1000, "strzal", x.maks)
		local _, v = Akcje.wykonaj(d, 1000, "strzal", x.maks)
		spr(w.gol and v.gol and w.szczescie == x.maks and v.szczescie == 2 * x.maks, "2X LUCK w krainie " .. x.id, w.szczescie, v.szczescie)
		rowne(W.zaKopniecie(d.stan), 2 * W.zaKopniecie(c.stan), "2X KICK POWER z ostatnią bramką")
		local naj
		for _, p in K.PETY do if p.strefa == x.id and (not naj or p.dochod > naj.dochod) then naj = p end end
		Stan.dodajZwierzaka(d, naj.id, "stellar", "ultimate")
		local kit = Stan.dodajZwierzaka(d, "kitsune", "zwykly", "normal")
		local suma = 0
		for _, p in d.stan.zagroda do suma += p.dochod end
		spr(kit.dochod == 10 * W.dochod(naj.id, "stellar", "ultimate") and d.stan.dochod == 2 * suma and #require(RS.Crycket.Liczby).skrot(d.stan.dochod) <= 7, "Royal Orb i 2X PAWS w krainie " .. x.id, kit.dochod, d.stan.dochod)
		local s = W.skutekSzczescia(c.stan, x.id)
		spr(s.pety[4].po > s.pety[4].przed, "karta 2X LUCK w krainie " .. x.id)
	end
	spr(sk.pety[4].po == 2 * sk.pety[4].przed and sk.pety[4].id == "jelen" and sk.pety[2].po == W.szanseStrefy("trawa", 6)[2].p, "legenda dwa razy częściej", sk.pety[4].po)
end

---------------------------------------------------------------- PACZKI SIŁY I ŁAPEK: paragony, liczba z karty, kraje, granice
do
	numery(true)
	sklep.dane, ostrzezenia = {}, {}
	local s = nowySerwer()
	local function g(gracz) return gracz.dostal end
	local a = wejdz(s, 60) biegnij(3)
	-- nowy gracz bez zagrody: łapek dostaje podłogę, siły tyle, co z treningu pierwszą bramką; każda paczka i jej paragon liczą się raz
	for i, x in Oferta.LICZBY do
		local pole, przed, ma = x.co, g(a)[x.co], x.podloga or math.round(60 * x.minuty / K.TRENING.odstep)
		local moc = W.silaRazem(g(a))
		local ok, w = wolaj(a, "kule", "kup", x.id)
		spr(ok and w.numer == PRODUKTY[x.id] and w.rodzaj == "paczka", "okno zakupu " .. x.id, w)
		local widac = if x.co == "sila" then W.mocPaczki(g(a), W.paczka(g(a), x)) else W.paczka(g(a), x)
		local r = paragon(s, 60, x.produkt, "l" .. i) biegnij(2)
		spr(r.w == G and g(a)[pole] - przed == ma and zapisane(60)[pole] == g(a)[pole], x.id .. ": tyle dostaje nowy", g(a)[pole] - przed)
		spr(g(a).kupione.nr == i and g(a).kupione.id == x.id and g(a).kupione.ile >= widac, x.id .. ": ekran dowiaduje się, co doszło", g(a).kupione and g(a).kupione.ile, widac)
		if x.co == "sila" then rowne(W.silaRazem(g(a)) - moc, g(a).kupione.ile, "tyle, o ile urosła siła na ekranie") end
		r = paragon(s, 60, x.produkt, "l" .. i) biegnij(2)
		spr(r.w == G and g(a)[pole] - przed == ma and g(a).kupione.nr == i, x.id .. ": ten sam paragon nic nie dodaje")
	end
	rowne(g(a).sila, 132000, "suma trzech paczek siły") rowne(g(a).monety, 570000, "suma trzech paczek łapek")
	local r1, r2, r3 = paragon(s, 60, 121, "l7"), paragon(s, 60, 121, "l7"), paragon(s, 60, 121, "l8") biegnij(3)
	spr(r1.w == G and r2.w == G and r3.w == G and g(a).sila == 140000 and zapisane(60).sila == 140000, "dwa paragony naraz, w tym jeden podwójny", g(a).sila)
	-- pasek poziomu rośnie tak, jak gdyby gracz to wytrenował
	local poziom, xp = W.awansuj(1, 0, 140000)
	spr(g(a).poziom == poziom and g(a).xp == xp and g(a).xpMax == W.xpMax(poziom), "poziom jak po treningu", g(a).poziom, poziom)
	wyjdz(a) biegnij(2) a = wejdz(s, 60) local r = paragon(s, 60, 121, "l8") biegnij(3)
	spr(r.w == G and g(a).sila == 140000 and g(a).poziom == poziom and g(a).kupione == false, "po powrocie bez podwójnych")

	-- liczba rośnie z graczem i nigdy nie jest mniejsza niż na karcie w chwili naciśnięcia
	local function daj(gracz, x) wolaj(gracz, "proba", x) biegnij(1) end
	s.padl = true
	s = nowySerwer({ studio = true }) -- panel admina ustawia zagrodę
	local b = wejdz(s, 61) biegnij(3)
	daj(b, { pet = { "lis", "gold", "normal" }, ile = 4 }) -- 4 × 135 na sekundę
	rowne(g(b).dochod, 540, "zagroda")
	spr(wolaj(b, "kule", "kup", "lapki2"), "cena naciśnięta") local obiecane = W.paczka(g(b), "lapki2")
	rowne(obiecane, 540 * 28800, "osiem godzin zagrody") biegnij(1)
	for _ = 1, 3 do wolaj(b, "zagroda", "zdejmij", g(b).zagroda[1].uid) biegnij(1) end
	rowne(g(b).dochod, 135, "zagroda zmalała po naciśnięciu ceny")
	local m = g(b).monety
	r = paragon(s, 61, 132, "m1") rowne(g(b).monety, m, "stan idzie co pół sekundy") biegnij(1)
	spr(g(b).kupione.ile == obiecane and g(b).monety >= m + obiecane, "daje tyle, ile było na karcie", g(b).kupione.ile, obiecane)
	daj(b, { pet = { "jelen", "zwykly", "normal" }, ile = 4 })
	local teraz = W.paczka(g(b), "lapki2")
	spr(teraz > obiecane, "zagroda urosła") r = paragon(s, 61, 132, "m2") biegnij(1)
	rowne(g(b).kupione.ile, teraz, "albo więcej, gdy tymczasem urosło")
	-- naciśnięta cena, wyjście w trakcie zakupu i paragon dopiero na drugim serwerze
	spr(wolaj(b, "kule", "kup", "lapki3"), "druga cena") obiecane = W.paczka(g(b), "lapki3")
	for _ = 1, 3 do wolaj(b, "zagroda", "zdejmij", g(b).zagroda[1].uid) biegnij(1) end
	wyjdz(b) biegnij(3) s.padl = true
	rowne(zapisane(61).obiecane.lapki3, obiecane, "obietnica jest w zapisie")
	s = nowySerwer({ studio = true })
	b = wejdz(s, 61) r = paragon(s, 61, 133, "m3") biegnij(3)
	spr(r.w == G and g(b).kupione.ile == obiecane and W.paczka(g(b), "lapki3") < obiecane, "po powrocie dalej tyle, ile było na karcie", g(b).kupione and g(b).kupione.ile, obiecane)
	-- siła: ta sama zasada, także po zmianie bramki i z 2X KICK POWER
	daj(b, { wszystko = "bramki", sila = 1e15, poziom = 5000 }) -- wszystkie bramy otwarte, więc nic nie ogranicza paczki
	wolaj(b, "kule", "kup", "moc3") obiecane = W.paczka(g(b), "moc3") rowne(obiecane, 3e9 * 96000, "doba z ostatnią bramką")
	wolaj(b, "zaloz", "bramki", "bramka01") biegnij(1) r = paragon(s, 61, 123, "m4") m = g(b).sila biegnij(1)
	rowne(g(b).sila - m, obiecane, "słabsza bramka po naciśnięciu ceny nic nie zabiera")
	wolaj(b, "zaloz", "bramki", "bramka10") biegnij(1)
	do
		local dwa = table.clone(g(b))
		dwa.przepustki = { sila2 = true }
		rowne(W.paczka(dwa, "moc1"), 2 * W.paczka(g(b), "moc1"), "2X KICK POWER podwaja paczkę") rowne(W.paczka(g(b), "moc1"), 3500 * 4000, "godzina treningu")
	end
	-- GRANICA: siła z jednej paczki otwiera od razu najwyżej jedną bramę. Tu gracz z pustyni ma już ostatnią bramkę, więc bez ograniczenia otworzyłby wszystko
	do
		local c = wejdz(s, 64) biegnij(3)
		daj(c, { wszystko = "bramki", sila = 20000, poziom = 60 })
		local ile, minuty = {}, {}
		for i = 1, 3 do ile[i], minuty[i] = W.paczka(g(c), Oferta.LICZBY[i]), W.minutyPaczki(g(c), Oferta.LICZBY[i]) end
		spr(W.czyGol(g(c), "pustynia") and W.szanseZ(g(c), "candy") == "slaby" and ile[3] < 3e9, "duża paczka jest ograniczona", ile[3])
		for i = 1, 2 do local a1, a2 = ile[i] / Oferta.LICZBY[i].robux, ile[3] / Oferta.LICZBY[3].robux spr(a1 <= a2 and a1 > 0.999 * a2, "mniejsza za Robuxa daje tyle samo, nie więcej", a1, a2) end
		spr(minuty[3] < 1 and minuty[3] * 60 / K.TRENING.odstep * W.zaKopniecie(g(c)) <= ile[3] * (1 + 1e-9), "uczciwy czas: kilka sekund treningu, a nie „1 DAY”", minuty[3])
		spr(wolaj(c, "kule", "kup", "moc3"), "ograniczoną też można kupić") local widac = W.mocPaczki(g(c), ile[3])
		r = paragon(s, 64, 123, "g1") biegnij(2)
		spr(r.w == G and g(c).kupione.ile >= widac and g(c).sila == 20000 + ile[3], "serwer daje ograniczoną liczbę", g(c).sila, ile[3])
		spr(W.czyGol(g(c), "candy") and W.szanseZ(g(c), "ocean") == "slaby" and W.silaRazem(g(c)) > 0.74 * K.wg.STREFY.ocean.sila, "następna brama otwarta, druga jeszcze nie, choć już blisko", W.silaRazem(g(c)))
		-- tuż pod następną bramą, gdzie gola da się już wystukać: dalej tylko ta jedna
		local h = table.clone(g(c)) h.poziom, h.xp, h.but = 80, 0, false h.sila = math.floor(0.8 * K.wg.STREFY.candy.sila / W.silaPoziomu(h.poziom))
		spr(W.szanseZ(h, "candy") == "tap" and W.doDrugiejBramy(h) > 0, "przed bramą", W.silaRazem(h))
		local d = W.paczka(h, "moc3")
		h.sila += d h.poziom, h.xp = W.awansuj(h.poziom, h.xp, d)
		spr(W.czyGol(h, "candy") and W.szanseZ(h, "ocean") == "slaby", "sprzed bramy też tylko jedna", W.silaRazem(h))
		wyjdz(c) biegnij(2)
	end
	-- co widać na karcie, to na pewno przybędzie na ekranie, nigdy nie otworzy dwóch bram naraz, a większa paczka nie jest gorszą okazją niż mniejsza: przypadkowi gracze z całej gry
	do
		local Stan2 = s.Stan
		local gorzej, najwiecej, dwie, drozsza, luzna, ograniczonych, czasZly = 0, 0, 0, 0, 0, 0, 0
		local function dokad(st, jak) local n = 1 for i, z in K.STREFY do if jak(st, z) then n = i end end return n end
		local function sieg(st, z) return W.szanseZ(st, z) ~= "slaby" end
		for i = 1, 4000 do
			local q = Stan2.nowy(losowe(i))
			local k = math.random(1, #K.BRAMKI)
			q.stan.bramka = K.BRAMKI[k].id
			q.stan.but = if math.random() < 0.2 then false else K.BUTY[math.random(1, #K.BUTY)].id
			q.stan.skill = K.SKILLE[math.random(1, #K.SKILLE - 1)].id
			q.stan.sila = math.floor(K.BRAMKI[k].kop * 10 ^ (math.random() * 5))
			q.stan.poziom, q.stan.xp = W.awansuj(1, 0, q.stan.sila)
			local otwarta, poprzednia = dokad(q.stan, W.czyGol), 0
			for nr = 1, 3 do
				local x = Oferta.LICZBY[nr]
				local ile, pelna = W.paczka(q.stan, x), W.zaKopniecie(q.stan) * math.round(60 * x.minuty / K.TRENING.odstep)
				local po = table.clone(q.stan)
				po.sila += ile po.poziom, po.xp = W.awansuj(po.poziom, po.xp, ile)
				if dokad(po, sieg) > otwarta + 1 then dwie += 1 end
				if ile < 1 or (ile + 1) / x.robux < poprzednia * (1 - 1e-9) then drozsza += 1 end
				poprzednia = ile / x.robux
				local m = W.minutyPaczki(q.stan, x)
				if ile == pelna and m ~= x.minuty or m > x.minuty or m * 60 / K.TRENING.odstep * W.zaKopniecie(q.stan) > ile * (1 + 1e-6) then czasZly += 1 end
				if nr == 3 and ile < pelna then -- ograniczona, ale nie mocniej, niż trzeba: dwa procent więcej i druga brama byłaby w zasięgu
					ograniczonych += 1
					local wiecej = math.ceil(1.02 * (q.stan.sila + ile)) - q.stan.sila
					po.sila = q.stan.sila + wiecej po.poziom, po.xp = W.awansuj(q.stan.poziom, q.stan.xp, wiecej)
					if dokad(po, sieg) < otwarta + 2 and select(2, W.strzal(q.stan)) < 0.01 * K.STREFY[otwarta + 2].sila then luzna += 1 end
				end
			end
			local x = Oferta.LICZBY[math.random(1, 3)]
			local widac, przed = W.mocPaczki(q.stan, W.paczka(q.stan, x)), W.silaRazem(q.stan)
			spr(widac >= W.paczka(q.stan, x), "buty i poziom nigdy nie zmniejszają", widac)
			Stan2.dodajSile(q, W.paczka(q.stan, x), W.paczka(q.stan, x))
			local przybylo = W.silaRazem(q.stan) - przed
			if przybylo < widac then gorzej += 1 end
			najwiecej = math.max(najwiecej, przybylo / widac)
		end
		rowne(gorzej, 0, "na ekranie przybywa co najmniej tyle, ile było na karcie") spr(najwiecej < 2.6, "i nie dużo więcej", najwiecej)
		rowne(dwie, 0, "jedna paczka nie otwiera dwóch bram") rowne(drozsza, 0, "większa paczka nigdy nie jest gorszą okazją") rowne(czasZly, 0, "zdanie pod liczbą mówi prawdziwy czas") rowne(luzna, 0, "ograniczenie nie jest mocniejsze, niż trzeba") spr(ograniczonych > 300, "ograniczenie w ogóle sprawdzone", ograniczonych)
	end
	-- sufit: gdy paczka nic by już nie dała, nie sprzedajemy jej
	daj(b, { monety = 1e27, sila = 1e18 })
	for _, id in { "lapki1", "moc1" } do local ok, w = wolaj(b, "kule", "kup", id) biegnij(1) spr(ok == false and w == "You can't hold any more", "pełno: " .. id, w) end
	s.padl = true

	-- kraje: łapek (a przez nie notatników) nie sprzedajemy tam, gdzie nie wolno płatnych losowań, i dopóki nie wiadomo; siłę wszędzie
	s = nowySerwer()
	kraj[62] = true
	a = wejdz(s, 62) biegnij(3)
	for _, x in Oferta.LICZBY do
		local ok, w = wolaj(a, "kule", "kup", x.id) biegnij(1)
		if x.co == "sila" then spr(ok and w.numer == x.produkt, "siłę wolno w każdym kraju", w) else spr(ok == false and w == s.Zakupy.ZAKAZ, "łapek nie: " .. x.id, w) end
	end
	r = paragon(s, 62, 131, "k2") biegnij(2)
	spr(r.w == G and g(a).monety == 10000, "zapłacone poza grą i tak się należy", g(a).monety)
	bladKraju = true
	b = wejdz(s, 63) biegnij(5)
	local ok1, w1 = wolaj(b, "kule", "kup", "lapki1")
	local ok2 = wolaj(b, "kule", "kup", "moc1")
	spr(ok1 == false and w1 == s.Zakupy.NIEWIADOMO and ok2, "nie wiadomo: siła tak, łapki jeszcze nie", w1)
	bladKraju = false
	-- złe dane od klienta
	for _, x in { "moc4", "MOC1", "lapki", "LICZBY", "kapitan", "klub", "nr", 121, 131, -1, 0 / 0, {}, { id = "moc1" }, true } do
		local ok, w = wolaj(b, "kule", "kup", x) biegnij(0.5)
		spr(ok == false and w == "Bad request", "śmieci zamiast paczki", x, w)
	end
	rowne(g(b).sila, 0, "nic nie przybyło") rowne(g(b).monety, 0, "ani łapek")
	-- próba tylko w Studio
	for _, id in { "moc1", "lapki3", "midas" } do local ok, w = wolaj(b, "kule", "proba", id) biegnij(0.5) spr(ok == false and w == "Unknown action", "próba poza Studio: " .. id, w) end
	s.padl = true
	-- stary i zepsuty zapis
	local h = s.Stan.wczytaj({ monety = 5, kule = 2 }, losowe(1))
	spr(next(h.obiecane) == nil and h.stan.kupione == false and h.stan.grupa == false and h.stan.premiaDo == 0 and h.grupaCzeka == false, "stary zapis bez nowych pól")
	for _, x in { 0 / 0, -5, "7", {}, true } do
		h = s.Stan.wczytaj({ obiecane = x, grupa = x, premia = x, grupaCzeka = x }, losowe(1))
		spr(next(h.obiecane) == nil and h.stan.premiaDo == 0 and h.stan.grupa == (x == true), "zepsute nowe pola", x)
		h = s.Stan.wczytaj({ obiecane = { moc1 = x, nic = 5, lapki1 = 7.5 } }, losowe(1))
		spr(h.obiecane.moc1 == nil and h.obiecane.nic == nil and h.obiecane.lapki1 == 7, "zepsuta obietnica", x)
	end
	spr(#ostrzezenia == 0, "bez ostrzeżeń w konsoli", ostrzezenia[1])
end

---------------------------------------------------------------- STRZAŁ PREMIUM: ma go ten, kto ma przepustkę
do
	sklep.dane, ostrzezenia = {}, {}
	local s = nowySerwer()
	local a = wejdz(s, 70) biegnij(3)
	local ok, w = wolaj(a, "zaloz", "skille", "midas")
	spr(ok == false and w == "Not owned" and a.dostal.skill == "zwykly", "bez przepustki się nie założy", w)
	ok, w = wolaj(a, "kule", "kup", "midas")
	spr(ok and w.numer == 205 and w.rodzaj == "przepustka", "kupuje się jak przepustkę, także gdy kraj nie pozwala na losowania", w)
	wlasne[70] = { [205] = true }
	kto = s s.M.PromptGamePassPurchaseFinished:Fire(a, 205, true) kto = nil biegnij(3)
	spr(a.dostal.przepustki.midas and a.dostal.skill == "zwykly", "kupiony, ale zakłada go gracz")
	ok = wolaj(a, "zaloz", "skille", "midas")
	spr(ok and a.dostal.skill == "midas" and next(a.dostal.skille) == nil, "założony; nie ma go na liście wylosowanych")
	ok, w = wolaj(a, "kule", "kup", "midas") spr(ok == false and w == "Already owned", "drugi raz nie", w)
	biegnij(8) wyjdz(a) biegnij(2) a = wejdz(s, 70) biegnij(3)
	spr(a.dostal.skill == "midas" and a.dostal.przepustki.midas, "wraca z zapisu założony")
	-- zwrot pieniędzy: strzał schodzi, wraca najlepszy z własnych
	sklep.dane.User_70.dane.skille = { dzwiek = 2, zycia = 1, klebek = 3 }
	wyjdz(a) biegnij(2) sklep.dane.User_70.dane.skille = { dzwiek = 2, zycia = 1, klebek = 3 } wlasne[70] = nil
	a = wejdz(s, 70) biegnij(3)
	spr(a.dostal.przepustki.midas == nil and a.dostal.skill == "zycia", "cofnięta przepustka: zostaje najlepszy własny strzał", a.dostal.skill)
	ok, w = wolaj(a, "zaloz", "skille", "midas") spr(ok == false, "i nie da się go założyć", w)
	-- podrobiony zapis i losowanie go nie dają
	local h = s.Stan.wczytaj({ skille = { midas = 5, dzwiek = 1 }, skill = "midas" }, losowe(1))
	spr(h.stan.skille.midas == nil and h.stan.skill == "zwykly", "strzału premium nie ma w wylosowanych", h.stan.skill)
	h = s.Stan.wczytaj({ przepustki = { "midas" }, skill = "midas" }, losowe(1)) rowne(h.stan.skill, "midas", "z przepustką z zapisu")
	for _, x in { 5, {}, true, "nic" } do rowne(s.Stan.wczytaj({ skill = x }, losowe(1)).stan.skill, "zwykly", "zepsuty strzał w zapisie") end
	for _, n in K.NOTATNIKI do spr(n.szanse.midas == nil, "nie wypada z " .. n.id) end
	s.padl = true
	-- panel admina w Studio
	numery(false)
	s = nowySerwer({ studio = true })
	a = wejdz(s, 71) biegnij(3)
	wolaj(a, "proba", { wszystko = "skille" }) biegnij(1)
	spr(a.dostal.skille.midas == nil and a.dostal.skille.final == 1, "WSZYSTKIE SKILLE bez premium")
	wolaj(a, "proba", { skill = "midas" }) biegnij(1)
	spr(a.dostal.przepustki.midas and a.dostal.skill == "midas" and a.dostal.skille.midas == nil, "panel daje go jak przepustkę", a.dostal.skill)
	wolaj(a, "proba", { wymusSkill = "midas", notatnik = "notes1" }) biegnij(1) ok, w = wolaj(a, "otworzNotatnik", 1)
	spr(ok and w.skill ~= "midas", "z notatnika nie da się go wymusić", w.skill)
	wolaj(a, "proba", { reset = true }) biegnij(1) spr(a.dostal.przepustki.midas and a.dostal.skill == "zwykly", "reset nie zabiera kupionego")
	wolaj(a, "zaloz", "skille", "midas") biegnij(8) wyjdz(a) biegnij(2) s.padl = true
	s = nowySerwer() a = wejdz(s, 71) biegnij(3) -- próbna przepustka ze Studia w opublikowanej grze
	spr(a.dostal.przepustki.midas == nil and a.dostal.skill == "zwykly", "próbny strzał nie działa w opublikowanej grze", a.dostal.skill)
	s.padl = true
	numery(true)
end

---------------------------------------------------------------- NAGRODA ZA GRUPĘ: raz na konto, członkostwo sprawdza serwer, szczęście liczy czas gry
do
	sklep.dane, ostrzezenia = {}, {}
	local KAP, GR = K.KLUB, Oferta.GRUPA
	local function kapitanow(g) local n = 0 for _, l in { g.zagroda, g.plecak } do for _, p in l do if p.id == "kapitan" then n += 1 end end end return n end
	local function popros(gracz) return wolaj(gracz, "kule", "grupa") end
	local function czekaj(gracz, ile) -- jak klient: pyta co 3 sekundy, dopóki słyszy „czekam” → ostatni wynik, sekundy
		local od = zegar
		while true do
			local ok, w = popros(gracz)
			if not ok or w.wynik ~= "czekam" or zegar - od > (ile or 200) then return if ok then w else { wynik = w }, zegar - od end
			biegnij(3)
		end
	end
	spr(KAP.id == GR.zwierzak and K.wg.PETY.kapitan == KAP and KAP.klub and W.rzadkoscPeta("kapitan") == "club" and K.RZADKOSCI.club.id == "club", "wpis zwierzaka klubowego")
	spr(not W.naSprzedaz("kapitan") and W.cenaSprzedazy({ id = "kapitan", dochod = 100 }) == 0 and W.napisPeta("kapitan") == "Club gift", "nie na sprzedaż")
	rowne(W.dochod("kapitan", "zwykly", "normal", 0), 3, "zarobek na początku") rowne(W.dochod("kapitan", "zwykly", "normal", 1000), 600, "i za rekordem")
	for _, s in K.STREFY do for _, x in W.szanseStrefy(s.id, 1) do spr(x.id ~= "kapitan", "nie wypada z gola") end end

	-- gra na koncie, a nie na grupie: nie ma czego dawać
	local s = nowySerwer()
	local a = wejdz(s, 80) biegnij(3)
	czlonek[80] = true
	local ok, w = popros(a) biegnij(5)
	spr(ok and w.wynik == "brak" and a.dostal.grupa == false and kapitanow(a.dostal) == 0, "gra bez grupy", w)
	wyjdz(a) biegnij(2) s.padl = true

	game.CreatorType, game.CreatorId, grupa.info = "Group", 555, { Id = 555, Owner = { Id = 51 } }
	s = nowySerwer()
	-- nie jest w grupie: serwer sprawdza kilka razy i nic nie daje, choćby klient mówił co innego
	a = wejdz(s, 81) biegnij(3)
	rowne(pytanOCzlonka, 0, "o grupę nie pytamy, dopóki gracz o nią nie poprosi")
	for _, x in { "ok", true, 555, {}, { wynik = "ok" } } do wolaj(a, "kule", "grupa", x) biegnij(0.5) end
	local kon, trwalo = czekaj(a)
	spr(kon.wynik == "brak" and trwalo > 30 and a.dostal.grupa == false and a.dostal.premiaDo == 0 and kapitanow(a.dostal) == 0, "bez członkostwa nie ma nagrody", kon.wynik, trwalo)
	spr(pytanOCzlonka <= 14, "i nie zasypujemy Roblox pytaniami", pytanOCzlonka)
	-- dołącza: pierwsze pytanie już go widzi
	czlonek[81] = true biegnij(10)
	ok, w = popros(a) rowne(w.wynik, "czekam", "odpowiedź przychodzi od razu, bez czekania na Roblox") biegnij(1)
	spr(a.dostal.grupa == true and kapitanow(a.dostal) == 1 and a.dostal.odkryte.kapitan, "nagroda przyszła sama ze stanem")
	ok, w = popros(a)
	spr(ok and w.wynik == "ok" and w.zwierzak.id == "kapitan" and w.zwierzak.uid and w.zwierzak.dochod == 3 and w.premiaDo == a.dostal.premiaDo, "wynik dla ekranu", w.wynik)
	local zostalo = a.dostal.premiaDo - workspace:GetServerTimeNow()
	spr(zostalo > 1795 and zostalo <= 1800 and W.mnoznikSzczescia(a.dostal) == 2, "2X LUCK na 30 minut", zostalo)
	-- drugi raz nic
	for _ = 1, 5 do popros(a) biegnij(1) end
	spr(kapitanow(a.dostal) == 1 and a.dostal.premiaDo - workspace:GetServerTimeNow() < zostalo, "drugi raz ani zwierzaka, ani czasu")
	biegnij(8) spr(zapisane(81).grupa == true and not zapisane(81).grupaCzeka, "raz na konto: jest w zapisie")
	-- licznik stoi, gdy gracza nie ma, i mija dopiero w grze
	biegnij(300) local przed = a.dostal.premiaDo - workspace:GetServerTimeNow()
	wyjdz(a) biegnij(3) spr(math.abs(zapisane(81).premia - przed) <= 1, "w zapisie zostają sekundy", zapisane(81).premia, przed)
	biegnij(7200) a = wejdz(s, 81) biegnij(2)
	spr(math.abs(a.dostal.premiaDo - workspace:GetServerTimeNow() - przed) < 4 and W.razyPremii(a.dostal) == 2, "dwie godziny przerwy nic nie zabrały", a.dostal.premiaDo - workspace:GetServerTimeNow(), przed)
	popros(a) biegnij(2) spr(kapitanow(a.dostal) == 1 and a.dostal.grupa == true, "po powrocie dalej jedna nagroda")
	biegnij(przed + 2) spr(a.dostal.premiaDo == 0 and W.mnoznikSzczescia(a.dostal) == 1, "po 30 minutach gry koniec", a.dostal.premiaDo)
	wyjdz(a) biegnij(2) rowne(zapisane(81).premia, nil, "i nic w zapisie")

	-- stara pamięć serwera: gracz już dołączył, a serwer jeszcze go nie widzi
	czlonek[82], staryGracz[82], staraLista[82] = true, 1e9, 3
	a = wejdz(s, 82) biegnij(3) kon, trwalo = czekaj(a)
	spr(kon.wynik == "ok" and trwalo > 5 and trwalo < 40 and kapitanow(a.dostal) == 1, "zobaczył go za którymś razem", kon.wynik, trwalo)
	-- nie zobaczył wcale: nagroda przychodzi sama przy następnym wejściu
	czlonek[83], staryGracz[83], staraLista[83] = true, 1e9, 1e9
	a = wejdz(s, 83) biegnij(3) kon = czekaj(a) spr(kon.wynik == "brak" and kapitanow(a.dostal) == 0, "cała sesja ze starą odpowiedzią", kon.wynik)
	biegnij(8) spr(zapisane(83).grupaCzeka == true and not zapisane(83).grupa, "prośba czeka w zapisie")
	wyjdz(a) biegnij(2) staryGracz[83], staraLista[83] = nil, nil
	a = wejdz(s, 83) biegnij(4)
	spr(a.dostal.grupa and kapitanow(a.dostal) == 1 and a.dostal.premiaDo > 0, "przy następnym wejściu nagroda czeka na placu")
	-- wyszedł w środku sprawdzania
	czlonek[84], staryGracz[84], staraLista[84] = true, 1e9, 1e9
	a = wejdz(s, 84) biegnij(3) popros(a) biegnij(1) wyjdz(a) biegnij(60)
	spr(zapisane(84).grupaCzeka == true and not zapisane(84).grupa, "wyjście w trakcie niczego nie gubi")
	staryGracz[84], staraLista[84] = nil, nil
	a = wejdz(s, 84) biegnij(4) spr(kapitanow(a.dostal) == 1, "i nagroda przychodzi po powrocie") wyjdz(a) biegnij(2)
	-- kto jest w grupie, ale nigdy o nagrodę nie poprosił, dowiaduje się o niej ze sklepu, a nie w pierwszej sekundzie gry
	czlonek[85] = true
	przed = pytanOCzlonka a = wejdz(s, 85) biegnij(20) spr(a.dostal.grupa == false and pytanOCzlonka == przed, "nic samo nie wyskakuje")
	-- Roblox nie odpowiada
	bladGrupy = true kon = czekaj(a) spr(kon.wynik == "brak" and a.dostal.grupa == false, "błąd to nie członkostwo", kon.wynik)
	bladGrupy = false biegnij(10) kon = czekaj(a) spr(kon.wynik == "ok" and kapitanow(a.dostal) == 1, "po awarii działa", kon.wynik)
	-- pełny plecak: całość czeka
	wyjdz(a) s.padl = true
	s = nowySerwer({ studio = true }) czlonek[86] = true
	a = wejdz(s, 86) biegnij(3) wolaj(a, "proba", { pet = { "krolik", "zwykly", "normal" }, ile = 110 }) biegnij(1)
	rowne(#a.dostal.plecak, K.PLECAK, "plecak pełny")
	ok, w = popros(a) spr(ok == false and w == "Your bag is full. Make room first" and a.dostal.grupa == false, "pełno: słowo, co zrobić", w)
	wolaj(a, "zagroda", "sprzedaj", a.dostal.plecak[1].uid) biegnij(1) kon = czekaj(a)
	spr(kon.wynik == "ok" and #a.dostal.plecak == K.PLECAK and kapitanow(a.dostal) == 1, "miejsce się zrobiło: jest", kon.wynik)
	-- pełny dopiero wtedy, gdy Roblox odpowiada
	czlonek[87] = true
	local b = wejdz(s, 87) biegnij(3) wolaj(b, "proba", { pet = { "krolik", "zwykly", "normal" }, ile = 104 }) biegnij(1)
	popros(b) wolaj(b, "proba", { pet = { "krolik", "zwykly", "normal" }, ile = 1 }) biegnij(3)
	spr(b.dostal.grupa == false and kapitanow(b.dostal) == 0, "zapełnił się w trakcie: nagroda nie ginie i nikogo nie wypycha")
	ok, w = popros(b) rowne(w, "Your bag is full. Make room first", "i wiadomo dlaczego")
	wolaj(b, "zagroda", "sprzedaj", b.dostal.plecak[1].uid) biegnij(0.5) ok, w = popros(b) spr(ok and w.wynik == "ok" and kapitanow(b.dostal) == 1, "teraz od razu, bez pytania Roblox", w)
	-- panel admina: reset pozwala zobaczyć nagrodę jeszcze raz
	wolaj(b, "proba", { reset = true }) biegnij(1) spr(b.dostal.grupa == false and b.dostal.premiaDo == 0 and kapitanow(b.dostal) == 0, "reset") popros(b) biegnij(1) spr(b.dostal.grupa and kapitanow(b.dostal) == 1, "nagroda po resecie")
	s.padl = true
	-- plik w Studio nie ma grupy: nagrodę da się tam obejrzeć
	game.CreatorType, game.CreatorId = "User", 0
	s = nowySerwer({ studio = true, gameId = 0 }) a = wejdz(s, 88) biegnij(3) ok, w = popros(a)
	spr(ok and w.wynik == "ok" and a.dostal.grupa and kapitanow(a.dostal) == 1, "próba w Studio", w.wynik)
	s.padl = true
	game.CreatorType, game.CreatorId = "User", 1

	-- skutki: mnoży się z przepustką, działa w każdym kraju, liczy się w strzale; kapitan nie ginie i jest jeden
	local Stan, Akcje, Zakupy = s.Stan, require(SERWER.Akcje), s.Zakupy
	local g = Stan.nowy(losowe(5))
	g.stan.sila = 1e9 Stan.szczescie(g, 1800) Zakupy.ustaw(g, "szczescie2", true)
	Akcje.wykonaj(g, 10, "strefa", "trawa") local _, x = Akcje.wykonaj(g, 60, "strzal", 3)
	rowne(x.szczescie, 12, "3 × przepustka × nagroda") g.stan.losoweZakaz = true
	_, x = Akcje.wykonaj(g, 160, "strzal", 3) rowne(x.szczescie, 6, "w kraju z zakazem darmowe działa, kupione nie")
	Stan.szczescie(g, 60) spr(math.abs(g.stan.premiaDo - workspace:GetServerTimeNow() - 1860) < 1e-6, "sekundy się dokładają")
	local k1, gdzie1 = Stan.dodajZwierzaka(g, "kapitan", "ruby", "infinite") local k2, gdzie2 = Stan.dodajZwierzaka(g, "kapitan", "zwykly", "normal")
	spr(k1 == k2 and gdzie1 == gdzie2 and k1.wariant == "zwykly" and k1.rozmiar == "normal", "jeden na gracza, w jednej postaci")
	ok, w = Akcje.wykonaj(g, 200, "zagroda", "sprzedaj", k1.uid) spr(ok == false and w == "Club pets stay with you forever", "nie da się go sprzedać", w)
	if gdzie1 == "zagroda" then Akcje.wykonaj(g, 201, "zagroda", "zdejmij", k1.uid) end
	ok, w = Akcje.wykonaj(g, 202, "zagroda", "wiele", { k1.uid }) spr(ok == false and w == "Club pets stay with you forever" and kapitanow(g.stan) == 1, "ani w kilku naraz", w)
	for _ = 1, 150 do Stan.dodajZwierzaka(g, "mis", "zwykly", "normal") end rowne(kapitanow(g.stan), 1, "pełny plecak go nie wypycha")
	local h = Stan.wczytaj(kopia(Stan.doZapisu(g)), losowe(1)) spr(kapitanow(h.stan) == 1 and h.stan.dochod == g.stan.dochod, "wraca z zapisu")
	h = Stan.wczytaj({ plecak = { { "kapitan", "zwykly", "normal" }, { "kapitan", "gold", "huge" }, { "krolik", "zwykly", "normal" } } }, losowe(1)) spr(kapitanow(h.stan) == 1 and #h.stan.plecak == 2, "podwojony w zapisie zostaje jeden")
	h = Stan.wczytaj({ premia = 1e9 }, losowe(1)) spr(h.stan.premiaDo - workspace:GetServerTimeNow() <= 86400, "zepsuty licznik nie działa wiecznie")
	spr(#ostrzezenia == 0, "bez ostrzeżeń w konsoli", ostrzezenia[1])
end

---------------------------------------------------------------- otwieranie, zarobek, pełny plecak, zapis
do
	sklep.dane = {}
	local s = nowySerwer()
	local a = wejdz(s, 20) biegnij(2)
	paragon(s, 20, 110, "o1") paragon(s, 20, 110, "o2") biegnij(2)
	local razem = 20
	for _, n in { 1, 5, 10 } do
		local ok, w = wolaj(a, "kule", "otworz", n)
		razem -= n
		spr(ok and #w.zwierzaki == n and w.kule == razem and a.dostal.kule == razem, "otwieranie " .. n, w)
		for _, p in w.zwierzaki do spr(K.wg.PETY[p.id].kula and p.uid and p.dochod == Oferta.dochod(p.id, 0) and a.dostal.odkryte[p.id], "zwierzak z kuli", p.id, p.dochod) end
	end
	local przed = sklep.zapisow
	biegnij(8)
	spr(sklep.zapisow > przed and zapisane(20).kule == 4 and ileKul(zapisane(20)) == 20, "otwarte kule zapisują się po kilku sekundach")
	spr(#a.dostal.zagroda == 5 and #a.dostal.plecak == 11, "zagroda, potem plecak")
	for _, x in { 0, -1, 11, 1.5, 0 / 0, math.huge, -math.huge, "1", {}, true } do
		local ok, w = wolaj(a, "kule", "otworz", x) biegnij(1)
		spr(ok == false and w == "Bad request", "złe ile", x, w)
	end
	local ok, w = wolaj(a, "kule", "otworz")
	spr(ok == false and w == "Bad request", "brak ile")
	ok, w = wolaj(a, "kule", "otworz", 5)
	spr(ok == false and w == "Not enough orbs" and a.dostal.kule == 4, "za mało kul", w)
	for _, x in { {}, 5, "x", false, 0 / 0 } do
		for _, co in { "kup", "proba", "otworz" } do local o1, p1 = wolaj(a, "kule", co, x) spr(o1 == false and type(p1) == "string", "śmieci", co, p1) end
		local o2, p2 = wolaj(a, "kule", x, 1) spr(o2 == false and type(p2) == "string", "śmieci zamiast akcji", p2)
		biegnij(1)
	end
	wyjdz(a) biegnij(2)
	a = wejdz(s, 20) biegnij(2)
	spr(a.dostal.kule == 4 and #a.dostal.zagroda == 5 and #a.dostal.plecak == 11, "wszystko wraca z zapisu")
	s.padl = true

	local Stan, Zakupy = s.Stan, s.Zakupy
	local g = Stan.nowy(losowe(3))
	g.stan.losoweWolno, g.stan.kule = true, 1000
	-- zarobek idzie za rekordem i nie maleje po sprzedaży
	local kit = Stan.dodajZwierzaka(g, "kitsune", "zwykly", "normal")
	rowne(kit.dochod, 200, "na początku od podłogi")
	Stan.dodajZwierzaka(g, "skarabeusz", "zwykly", "normal")
	spr(g.stan.najlepszy == 700 and kit.dochod == 7000 and g.stan.dochod == 7700 and g.zmiany.zagroda, "nowy rekord podnosi zwierzaka z kuli", kit.dochod)
	Stan.dodajZwierzaka(g, "krolik", "zwykly", "normal")
	rowne(kit.dochod, 7000, "słabszy nic nie zmienia")
	Stan.sprzedaj(g, "zagroda", 2)
	spr(g.stan.najlepszy == 700 and kit.dochod == 7000 and g.stan.dochod == 7002, "po sprzedaży rekordzisty nic nie maleje", kit.dochod)
	Stan.dodajZwierzaka(g, "kitsune", "zwykly", "normal")
	rowne(g.stan.najlepszy, 700, "zwierzak z kuli nie jest rekordem")
	local d = kopia(Stan.doZapisu(g))
	local h = Stan.wczytaj(kopia(d), losowe(1))
	spr(h.stan.najlepszy == 700 and h.stan.zagroda[1].dochod == 7000 and h.stan.dochod == g.stan.dochod, "rekord i zarobek z zapisu")
	-- pełny plecak: kula się nie otwiera, a zwierzaki z kuli nigdy nie sprzedają się same
	while #g.stan.zagroda < g.stan.miejsca do Stan.dodajZwierzaka(g, "krolik", "zwykly", "normal") end
	while #g.stan.plecak < K.PLECAK - 4 do Stan.dodajZwierzaka(g, "panda", "zwykly", "normal") end
	ok, w = Zakupy.akcja(g, 0, "otworz", 5)
	spr(ok == false and g.stan.kule == 1000 and #g.stan.plecak == 96, "nie ma pięciu miejsc: nic nie znika", w)
	ok = Zakupy.akcja(g, 0, "otworz", 4)
	spr(ok and g.stan.kule == 996 and #g.stan.plecak == 100, "cztery się mieszczą")
	ok, w = Zakupy.akcja(g, 0, "otworz", 1)
	spr(ok == false and g.stan.kule == 996, "pełno", w)
	local p, gdzie, sprzedany = Stan.dodajZwierzaka(g, "krolik", "zwykly", "small")
	spr(gdzie == "sprzedany" and sprzedany.pet == p and #g.stan.plecak == 100, "sam sprzedaje się zwykły, choć najsłabszy z plecaka jest z kuli", gdzie)
	local ile = 0
	for _, q in g.stan.plecak do if K.wg.PETY[q.id].kula then ile += 1 end end
	rowne(ile, 100, "wszystkie z kuli zostały")
	p, gdzie = Stan.dodajZwierzaka(g, "panda", "zwykly", "normal")
	spr(gdzie == "plecak" and #g.stan.plecak == 101, "gdy nie ma czego sprzedać, plecak jest o jeden za duży, ale nic nie ginie")
	rowne(Stan.sprzedaj(g, "zagroda", 1), 7000 * K.SPRZEDAZ, "gracz może sprzedać sam")
	-- stary i zepsuty zapis
	h = Stan.wczytaj({ monety = 5, zagroda = { { "lis", "gold", "normal" } }, plecak = { { "jelen", "zwykly", "normal" } } }, losowe(1))
	spr(h.stan.kule == 0 and next(h.stan.przepustki) == nil and h.stan.najlepszy == 350 and #h.paragony == 0 and next(h.zmiany) == nil, "stary zapis: rekord ze zwierzaków", h.stan.najlepszy)
	for _, x in { 0 / 0, -5, "7", {}, true } do
		h = Stan.wczytaj({ kule = x, najlepszy = x, przepustki = x, paragony = x, zagroda = { { "kitsune", "zwykly", "normal" } } }, losowe(1))
		spr(h.stan.kule == 0 and h.stan.najlepszy == 0 and h.stan.dochod == 200 and #h.paragony == 0, "zepsuty zapis daje grywalny stan", x)
	end
	h = Stan.wczytaj({ kule = 3.7, przepustki = { "sila2", "nic", 5 }, paragony = { "a", 5, "a", {}, "b" } }, losowe(1))
	spr(h.stan.kule == 3 and h.stan.przepustki.sila2 and table.concat(h.paragony, ",") == "a,b", "z zepsutego zostaje to, co dobre")
	local duzy = Stan.nowy(losowe(1))
	for i = 1, 500 do duzy.paragony[i] = string.rep("x", 32) .. i end
	local znaki = 0
	for _, x in Stan.doZapisu(duzy).paragony do znaki += #x + 3 end
	spr(znaki < 25000, "500 paragonów to ułamek z 4 MB", znaki)
end

---------------------------------------------------------------- pełny plecak: DIVINE i SECRET też nie sprzedają się same
do
	WCZYTANE[SERWER.Zakupy], WCZYTANE[SERWER.Stan], WCZYTANE[SERWER.Akcje] = nil, nil, nil
	local Stan, Akcje, Zakupy = require(SERWER.Stan), require(SERWER.Akcje), require(SERWER.Zakupy)
	local wzor = {} -- [klasa] = najsłabiej zarabiający zwierzak tej klasy na łące, żeby na pewno był słabszy od zwykłych z dalszych krain
	for _, p in K.PETY do for _, w in K.WARIANTY do for _, r in K.ROZMIARY do
		local kl = W.klasa(p.id, w.id, r.id)
		if p.strefa == "trawa" and (not wzor[kl] or W.dochod(p.id, w.id, r.id) < wzor[kl].dochod) then wzor[kl] = { id = p.id, w = w.id, r = r.id, dochod = W.dochod(p.id, w.id, r.id) } end
	end end end
	local function daj(g, x) return Stan.dodajZwierzaka(g, x.id, x.w, x.r) end
	local MOCNY = { id = "tygrys", w = "gold", r = "normal" } -- MYTHIC: nie jest chroniony
	local function pelny(chronionych) -- pełna zagroda i pełny plecak
		local g = Stan.nowy(losowe(1))
		for _ = 1, 5 do daj(g, MOCNY) end
		for i = 1, K.PLECAK do daj(g, if i <= chronionych then wzor[if i % 2 == 0 then 7 else 8] else MOCNY) end
		spr(#g.stan.plecak == K.PLECAK, "przygotowany plecak", #g.stan.plecak)
		return g
	end
	local function ile(g) local n = 0 for _, p in g.stan.plecak do if W.klasa(p.id, p.wariant, p.rozmiar) >= 7 then n += 1 end end return n end
	spr(W.klasa("tygrys", "gold", "normal") == 6 and wzor[7].dochod < W.dochod("tygrys", "gold", "normal") and wzor[8].dochod < W.dochod("tygrys", "gold", "normal"), "chronione są tu słabsze od reszty")
	-- 1. mieszany plecak: sprzedaje się najsłabszy z niechronionych
	local g = pelny(60)
	local p, gdzie, sprzedany = daj(g, { id = "tygrys", w = "rainbow", r = "normal" })
	spr(gdzie == "plecak" and sprzedany.pet.id == "tygrys" and sprzedany.pet.wariant == "gold" and ile(g) == 60 and #g.stan.plecak == 100, "mieszany plecak: idzie najsłabszy z niechronionych", gdzie)
	p, gdzie, sprzedany = daj(g, wzor[7])
	spr(gdzie == "plecak" and sprzedany.pet.id == "tygrys" and ile(g) == 61 and #g.stan.plecak == 100, "nowy DIVINE wypycha zwykłego")
	-- 2. sam chroniony plecak, nowy zwykły: sprzedaje się nowy
	g = pelny(100)
	local monety = g.stan.monety
	p, gdzie, sprzedany = daj(g, MOCNY)
	spr(gdzie == "sprzedany" and sprzedany.pet == p and g.stan.monety == monety + sprzedany.monety and ile(g) == 100 and #g.stan.plecak == 100, "sprzedaje się nowy zwykły", gdzie)
	-- 3. sam chroniony plecak, nowy chroniony: ponad limit
	for i = 1, 30 do
		p, gdzie, sprzedany = daj(g, wzor[if i % 2 == 0 then 7 else 8])
		spr(gdzie == "plecak" and sprzedany == nil and #g.stan.plecak == 100 + i, "nowy chroniony zostaje ponad limit", #g.stan.plecak)
	end
	-- nadużycie: ponad limit nie wejdzie nic poza DIVINE i SECRET z gola
	for _ = 1, 500 do daj(g, MOCNY) end
	rowne(#g.stan.plecak, 130, "zwykłe zwierzaki nie rosną ponad limit")
	local t = 100
	local function a(...) t += 5 return Akcje.wykonaj(g, t, ...) end
	local ok, w = a("zagroda", "zdejmij", g.stan.zagroda[1].uid)
	spr(ok == false and #g.stan.plecak == 130, "z zagrody nie da się dołożyć", w)
	for _ = 1, 20 do a("zagroda", "najlepsze") end
	spr(#g.stan.plecak == 130 and #g.stan.zagroda == 5, "zamiana na najlepsze nic nie mnoży")
	g.stan.losoweWolno, g.stan.kule = true, 10
	ok, w = a("kule", "otworz", 1)
	spr(ok == false and g.stan.kule == 10, "kuli też nie da się otworzyć", w)
	-- zapis znosi nadmiar i nic nie ginie
	local h = Stan.wczytaj(kopia(Stan.doZapisu(g)), losowe(1))
	spr(#h.stan.plecak == 130 and #h.stan.zagroda == 5 and h.stan.dochod == g.stan.dochod and ile(h) == ile(g), "nadmiar wraca z zapisu", #h.stan.plecak)
	-- gracz sam może posprzątać; poniżej limitu wszystko jest jak zwykle
	while #g.stan.plecak > 99 do spr(a("zagroda", "sprzedaj", g.stan.plecak[1].uid), "sprzedaż przez gracza") end
	_, gdzie = daj(g, MOCNY)
	spr(gdzie == "plecak" and #g.stan.plecak == 100 and Zakupy.wToku == 0, "znowu jest miejsce", gdzie)
end

---------------------------------------------------------------- próby bez pieniędzy; panel admina
do
	numery(false)
	sklep.dane = {}
	for _, x in { { 1, "właściciel" }, { 30, "gracz" } } do -- opublikowana gra
		local s = nowySerwer()
		local a = wejdz(s, x[1]) biegnij(3)
		for _, id in { "kula10", "sila2", "szczescie2" } do
			local ok, w = wolaj(a, "kule", "proba", id)
			spr(ok == false and w == "Unknown action" and a.dostal.kule == 0 and next(a.dostal.przepustki) == nil, "opublikowana gra, " .. x[2] .. ": próba odrzucona", w)
		end
		local ok, w = wolaj(a, "kule", "kup", "kula1")
		spr(ok == false and w == "Coming soon", "bez numeru nie ma sprzedaży", w)
		wyjdz(a) biegnij(2) s.padl = true
	end
	bladKraju = true -- plik z dysku: usługa może nie odpowiadać
	local s = nowySerwer({ studio = true, gameId = 0 })
	local a = wejdz(s, 31) biegnij(3)
	local ok, w = wolaj(a, "kule", "proba", "kula5")
	spr(ok and w.kule == 5 and a.dostal.kule == 5 and wolaj(a, "kule", "otworz", 5), "w Studio próba działa", w)
	for id in NUMERY do spr(wolaj(a, "kule", "proba", id) and a.dostal.przepustki[id], "próbna przepustka " .. id) biegnij(1) end
	ok, w = wolaj(a, "kule", "proba", "sila2")
	spr(ok == false and w == "Already owned", "druga próbna przepustka", w)
	wolaj(a, "kule", "proba", "kula1") biegnij(1)
	wolaj(a, "proba", { reset = true })
	spr(a.dostal.kule == 1 and a.dostal.przepustki.sila2 and a.dostal.losoweWolno and #a.dostal.zagroda == 0, "reset z panelu nie zabiera kupionego")
	numery(true) biegnij(1)
	ok, w = wolaj(a, "kule", "proba", "kula5")
	spr(ok == false and a.dostal.kule == 1, "gdy numer już jest, próby nie ma", w)
	s.padl, bladKraju = true, false
	-- próbna przepustka ze Studia nie działa w opublikowanej grze
	numery(false)
	sklep.dane = { User_32 = { wersja = 1, dane = { przepustki = { "sila2" } } } }
	s = nowySerwer()
	a = wejdz(s, 32) biegnij(3)
	rowne(next(a.dostal.przepustki), nil, "przepustka bez numeru w opublikowanej grze")
	s.padl = true
end

---------------------------------------------------------------- samouczek i jego pomiar (AnalyticsService) na prawdziwym serwerze
do
	numery(true)
	sklep.dane, pomiar, ostrzezenia = {}, {}, {}
	local LEJEK = K.SAMOUCZEK.lejek
	local function szlo(id) return table.concat(pomiar[id] or {}, " | ") end
	local function lejek(ile, reszta) -- tak wygląda pomiar gracza, który doszedł do kroku `ile`
		local w = {}
		for i = 1, ile do w[i] = i .. " " .. LEJEK[i] end
		if reszta then table.insert(w, reszta) end
		return table.concat(w, " | ")
	end
	local function zdalne(gracz, nazwa, ...)
		for _, x in gracz.s.zdalne do
			if x.Name == nazwa then
				kto = gracz.s
				x.OnServerEvent:Fire(gracz, ...)
				kto = nil
			end
		end
	end
	local function kop(gracz, ile) for _ = 1, ile do zdalne(gracz, "Kop") biegnij(1) end end
	local function strzal(gracz) biegnij(4) local ok, w = wolaj(gracz, "strzal", 1) biegnij(1) return ok and w end
	local s = nowySerwer()

	-- nowy gracz przechodzi całość; każdy krok liczy się raz, także po wyjściu i powrocie w połowie
	local a = wejdz(s, 40) biegnij(2)
	spr(a.dostal.samouczek == 1 and type(a.dostal.poznane) == "table", "krok dochodzi do klienta w pierwszym stanie", a.dostal.samouczek) rowne(szlo(40), lejek(1), "wejście")
	kop(a, 1) rowne(szlo(40), lejek(2), "pierwsze kopnięcie") rowne(a.dostal.samouczek, 2, "krok 2 u klienta")
	kop(a, 23) rowne(szlo(40), lejek(2), "24 siły to jeszcze nie to")
	kop(a, 1) rowne(szlo(40), lejek(3), "25 siły") rowne(a.dostal.samouczek, 3, "krok 3 u klienta")
	wyjdz(a) biegnij(2) a = wejdz(s, 40) biegnij(3)
	spr(a.dostal.samouczek == 3 and szlo(40) == lejek(3), "powrót nie liczy niczego drugi raz", szlo(40))
	local P = Vector3.new(0, 0, -70)
	zdalne(a, "Poz", P, 0, 1, 0) zdalne(a, "Poz", P, 0, 1, 1) zdalne(a, "Poz", P, 0, 1, "3") biegnij(1) rowne(a.dostal.samouczek, 3, "sam bieg to jeszcze nie piłka")
	zdalne(a, "Poz", P, 0, 1, 3) biegnij(1) rowne(szlo(40), lejek(4), "piłka z pozycji gracza") rowne(a.dostal.samouczek, 4, "krok 4 u klienta")
	wolaj(a, "strefa", "trawa")
	local w = strzal(a)
	spr(w and w.gol and szlo(40) == lejek(5) and a.dostal.samouczek == 5, "pierwszy gol", szlo(40))
	spr(wolaj(a, "samouczek", "zagroda"), "gracz widział zagrodę") spr(a.dostal.samouczek == 6 and a.dostal.poznane.zagroda and szlo(40) == lejek(6), "krok i pomiar razem z odpowiedzią", szlo(40))
	w = strzal(a)
	spr(w and w.pet.id == "dwojka" and szlo(40) == lejek(7) and a.dostal.samouczek == 7 and w.prezent == K.SAMOUCZEK.prezent and a.dostal.monety >= w.prezent, "Two w drużynie, z prezentem", szlo(40))
	spr(wolaj(a, "kup", "bramki", K.BRAMKI[2].id), "bramka") spr(szlo(40) == lejek(8) and a.dostal.samouczek == 8, "bramka u klienta", szlo(40))
	spr(wolaj(a, "kup", "buty", K.BUTY[1].id) and wolaj(a, "kup", "notatniki", K.NOTATNIKI[1].id), "buty i notatnik") spr(szlo(40) == lejek(9) and a.dostal.samouczek == 9, "buty u klienta", szlo(40))
	do
		local ok, n = wolaj(a, "otworzNotatnik", 1)
		spr(ok and szlo(40) == lejek(10) and a.dostal.samouczek == 10, "skill u klienta", szlo(40)) wolaj(a, "zaloz", "skille", n.skill)
		wolaj(a, "samouczek", "ekwipunek") spr(szlo(40) == lejek(11) and a.dostal.samouczek == 11, "ekwipunek u klienta", szlo(40))
		wolaj(a, "samouczek", "zwierzaki") spr(szlo(40) == lejek(12) and a.dostal.samouczek == 12, "zagroda u klienta", szlo(40))
	end
	w = strzal(a) spr(w and w.gol and szlo(40) == lejek(13) and a.dostal.samouczek == 0, "gol ze skillem kończy", szlo(40))
	strzal(a) kop(a, 3) wyjdz(a) biegnij(2) a = wejdz(s, 40) biegnij(3) strzal(a) rowne(szlo(40), lejek(13), "po końcu już nic") rowne(a.dostal.samouczek, 0, "i samouczek nie wraca")
	wyjdz(a) biegnij(2)

	-- SKIP: osobne zdarzenie z krokiem, raz, a lejek liczy się dalej
	a = wejdz(s, 41) biegnij(2) kop(a, 1)
	spr(wolaj(a, "samouczek", "pomin") and a.dostal.samouczek == 0, "SKIP u klienta") wolaj(a, "samouczek", "pomin") biegnij(1)
	rowne(szlo(41), lejek(2, "Tutorial Skipped 2 Step - sila"), "SKIP w kroku 2")
	kop(a, 24) wolaj(a, "strefa", "trawa") strzal(a) strzal(a)
	rowne(szlo(41), lejek(2, "Tutorial Skipped 2 Step - sila") .. " | 3 25 Power | 4 Got Ball | 5 First Goal | 6 Saw Pen | 7 Two Joined", "po SKIP lejek idzie do końca") rowne(a.dostal.samouczek, 0, "samouczek nie wraca")
	wyjdz(a) biegnij(2)

	-- reklama przed grą: póki gracza nie ma, nic nie liczymy, a potem idzie wszystko, co zdążył zrobić
	a = wejdz(s, 42, "Joining") biegnij(3) kop(a, 2) rowne(szlo(42), "", "jeszcze go nie ma")
	rowne(a.dostal.samouczek, 2, "samouczek nie czeka na pomiar")
	a.Presence = "Inactive" a.zmianaObecnosci:Fire() biegnij(1) rowne(szlo(42), "", "inna zmiana to jeszcze nie wejście")
	a.Presence = "Connected" a.zmianaObecnosci:Fire() rowne(szlo(42), lejek(2), "teraz jest")
	a.Presence = "Inactive" a.zmianaObecnosci:Fire() a.Presence = "Connected" a.zmianaObecnosci:Fire() biegnij(2) rowne(szlo(42), lejek(2), "drugi raz nic")
	wyjdz(a) biegnij(2)
	-- wyszedł, zanim się pojawił: następnym razem liczy się od początku
	a = wejdz(s, 43, "Joining") biegnij(3) wyjdz(a) biegnij(2) a = wejdz(s, 43) biegnij(3) rowne(szlo(43), lejek(1), "pierwsze prawdziwe wejście") wyjdz(a) biegnij(2)

	-- stary gracz: bez samouczka i bez pomiaru
	sklep.dane.User_44 = { wersja = 2, dane = { sila = 500, gole = 7, zagroda = { { "krolik", "zwykly", "normal" } } } }
	sklep.dane.User_45 = { wersja = 2, dane = { sila = 3 } }
	a = wejdz(s, 44) biegnij(3) spr(a.dostal.samouczek == 0 and a.dostal.poznane.obrona, "stary gracz z golem nie widzi samouczka", a.dostal.samouczek)
	kop(a, 2) wolaj(a, "strefa", "trawa") strzal(a)
	local b = wejdz(s, 45) biegnij(3) rowne(b.dostal.samouczek, 2, "stary gracz bez gola zaczyna od tego, co umie") wolaj(b, "samouczek", "pomin") biegnij(1)
	spr(szlo(44) == "" and szlo(45) == "", "starych nie mierzymy", szlo(44), szlo(45)) wyjdz(a) wyjdz(b) biegnij(2)

	-- usługa nie działa: gra idzie dalej, a kroku nie wysyłamy w kółko
	bladPomiaru, ostrzezenia = true, {}
	a = wejdz(s, 46) biegnij(3) kop(a, 2) biegnij(20) spr(a.dostal.samouczek == 2 and szlo(46) == "" and #ostrzezenia == 2, "awaria pomiaru nie szkodzi grze", #ostrzezenia)
	bladPomiaru = false kop(a, 24) rowne(szlo(46), "3 25 Power", "po awarii idzie dalej")
	wyjdz(a) biegnij(2) s.padl = true
	numery(false)
end

---------------------------------------------------------------- panel admina w opublikowanej grze: właściciel konta albo właściciel grupy, nikt inny; o grupę pytamy raz na serwer
do
	sklep.dane, ostrzezenia = {}, {}
	local function admini(opcje, ...) -- wchodzą po kolei → kto dostał panel (napis z numerów), po ilu sekundach pierwszy był w grze
		local s = nowySerwer(opcje)
		local w, od, czas = {}, zegar, nil
		local g = {}
		for i, id in { ... } do g[i] = wejdz(s, id) end
		while zegar < od + 12 do biegnij(0.25) if not czas and g[1].dostal.sila then czas = zegar - od end end
		for i, id in { ... } do
			spr(g[i].dostal.sila == 0, "gracz jest w grze", id)
			local ok = wolaj(g[i], "proba", { samouczek = true })
			rowne(ok, g[i].dostal.admin == true, "panel i uprawnienie idą razem")
			if ok then table.insert(w, id) end
			wyjdz(g[i])
		end
		biegnij(3) s.padl = true
		return table.concat(w, " "), czas
	end
	rowne(admini(nil, 1, 50, 555), "1", "gra na koncie")
	game.CreatorType, game.CreatorId = "Group", 555
	pytanOGrupe, grupa = 0, { wolno = 0.5, info = { Id = 555, Name = "G", Owner = { Id = 51, Name = "W" } } }
	rowne(admini(nil, 1, 50, 51, 555), "51", "gra na grupie: tylko jej właściciel") rowne(pytanOGrupe, 1, "jedno pytanie na serwer")
	rowne(admini({ studio = true }, 50, 51), "50 51", "w Studio każdy")
	local kto, czas = admini(nil, 51)
	spr(kto == "51" and czas < 3, "pierwszy gracz nie czeka długo", czas)
	grupa.wolno = 60
	kto, czas = admini(nil, 51)
	spr(kto == "" and czas > 4 and czas < 8, "Roblox nie odpowiada: wpuszcza po chwili, bez panelu", kto, czas)
	grupa.wolno, grupa.blad, ostrzezenia = 0.5, true, {}
	rowne(admini(nil, 51, 555, 1), "", "błąd: nikt nie ma panelu") spr(#ostrzezenia == 1, "błąd widać w konsoli", #ostrzezenia)
	grupa.blad = false
	for _, info in { { Id = 555 }, { Id = 555, Owner = {} }, { Id = 555, Owner = { Id = "51" } }, { Id = 555, Owner = { Id = 0 } } } do
		grupa.info = info
		rowne(admini(nil, 51, 0, 555), "", "grupa bez właściciela")
	end
	game.CreatorId = 0 rowne(admini(nil, 51, 0), "", "gra bez właściciela")
	game.CreatorType, game.CreatorId = "User", 1
end

print(string.format("\ntesty zakupów: %d dobrze, %d źle", dobrze, zle))
if zle > 0 then error("testy nie przechodzą") end
