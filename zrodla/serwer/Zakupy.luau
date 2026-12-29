-- SKLEP ZA ROBUX po stronie serwera: paragony paczek (kule, siła, łapki), przepustki, zasady krajów, otwieranie kul i darmowa nagroda za grupę. Oferta (nazwy, ceny, szanse): wspolne/Oferta.luau.
-- PARAGON (MarketplaceService.ProcessReceipt, jedyny właściciel w całej grze):
--   To, co kupione, i numer zakupu wchodzą do stanu gracza razem (`przyznaj`, potem `zapamietaj`) i razem idą jednym zapisem. „Przyznane” słyszy Roblox dopiero wtedy, gdy ten zapis się udał (g.potwierdzone).
--   Ten sam numer drugi raz niczego nie dodaje. Wszystko inne (gracza nie ma, zapis nie działa, nieznany produkt) zostawia paragon otwarty: Roblox przyniesie go jeszcze raz,
--   ale dopiero przy następnym zakupie albo wejściu gracza. Dlatego tu się czeka: na wczytanie stanu (przy wejściu paragon przychodzi przed nim) i na zapis, który chwilowo nie działa.
--   Zapłacone zawsze się należy: paragon przyjmujemy także z kraju z zakazem, tylko kule czekają tam nieotwarte.
--   Siła i łapki: liczba na karcie rośnie z graczem (Wzory.paczka), a między naciśnięciem ceny a paragonem może się zmienić. Serwer zapamiętuje ją przy `A.kup` (g.obiecane, także w zapisie) i daje większą z dwóch.
-- PRZEPUSTKI: jedna droga (`sprawdz`) przy wejściu, po zakupie i co kilka minut. Błąd to „nie wiadomo”: zostaje to, co było w zapisie, i pytamy dalej.
-- KRAJE (PolicyService): st.losoweWolno = na pewno wolno; st.losoweZakaz = na pewno nie wolno; oba false = jeszcze nie wiadomo, więc nie sprzedajemy.
-- Stan.luau, Akcje.luau i testy wołają ten moduł bez usług Roblox; dopiero Zakupy.start podłącza prawdziwe.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local K = require(Crycket:WaitForChild("Katalog"))
local W = require(Crycket:WaitForChild("Wzory"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local Stan = require(script.Parent:WaitForChild("Stan"))
local Zakupy = {}
Zakupy.LIMIT = 500 -- tyle numerów zakupów pamięta zapis gracza (patrz zapamietaj)
Zakupy.NARAZ = 10 -- najwięcej kul otwartych jedną prośbą
Zakupy.wToku = 0 -- paragony w trakcie; zamykany serwer na nie czeka
local NA_STAN, NA_ZAPIS, PRZERWA = 120, 20, 15 -- sekundy czekania na wczytanie gracza; ile razy zapisać, gdy sklep zapisu nie odpowiada, i co ile sekund
local PONOW = { 2, 5, 15, 30, 60 } -- przerwy po błędzie albo po zakupie, którego jeszcze nie widać; dalej co ostatnia
local ODSWIEZ = 300 -- co tyle sekund pytamy o przepustki, których gracz nie ma: mógł kupić na stronie gry
local GRUPA_CO = { 2, 3, 5, 10, 20, 30 } -- przerwy między pytaniami o grupę zaraz po dołączeniu
local ZLE = "Bad request"
Zakupy.ZAKAZ = "Not available in your region"
Zakupy.NIEWIADOMO = "Checking your region. Try again in a moment"
Zakupy.PELNO = "Your bag is full. Make room first"

-- o: { gracze = { [Player] = g }, dziala = function() czy jest DataStore, zapisz = function(gracz, g) → "ok" | "stracona" | "blad" }; nil, dopóki serwer nie wystartował
local o, uslugi
local studio, zDysku = false, false
Zakupy.dolicz = function() end -- (g, t) z Akcje.luau: zamyka odcinek biegu ze starą szybkością

local function jest(gracz, g) return o ~= nil and o.gracze[gracz] == g end
local function miejsca(g) -- ile zwierzaków jeszcze się zmieści
	local s = g.stan
	return math.max(0, s.miejsca - #s.zagroda) + math.max(0, K.PLECAK - #s.plecak)
end

---------------------------------------------------------------- paragony
local function nrParagonu(g, id) return table.find(g.paragony, id) end
-- Limit nie pozwala na powtórkę: Roblox przynosi nierozliczony paragon przy każdym zakupie i wejściu, a wtedy jego numer wraca na koniec listy.
-- Z początku wypadają więc tylko te, o które od 500 zakupów nikt nie pytał. Niezapisanego jeszcze numeru nie usuwamy nigdy
local function zapamietaj(g, id)
	local i = nrParagonu(g, id)
	if i then table.remove(g.paragony, i) end
	table.insert(g.paragony, id)
	while #g.paragony > Zakupy.LIMIT and g.potwierdzone[g.paragony[1]] do
		g.potwierdzone[g.paragony[1]] = nil
		table.remove(g.paragony, 1)
	end
end

-- jedyna droga zapisu gracza (woła ją Siec.luau): po udanym zapisie potwierdza paragony, które w nim były, bez względu na to, kto o zapis prosił
function Zakupy.zapisz(zapis, userId, g, koniec)
	local byly
	local w = zapis:zapisz(userId, function()
		byly = table.clone(g.paragony) -- ta sama chwila, z której jest stan
		return Stan.doZapisu(g)
	end, koniec)
	if w == "ok" and zapis.sklep then
		for _, id in byly do g.potwierdzone[id] = true end
	end
	return w
end

-- Jedyne miejsce, które daje to, za co zapłacono (x: wpis z Oferty). Nic tu nie czeka
local function przyznaj(g, x)
	local s = g.stan
	if x.ile then
		Stan.ustaw(g, "kule", s.kule + x.ile)
		return
	end
	local ile, przed = math.max(g.obiecane[x.id] or 0, W.paczka(s, x)), W.silaRazem(s)
	if x.co == "sila" then Stan.dodajSile(g, ile, ile) else Stan.monety(g, ile) end -- pasek poziomu rośnie o tyle, co siła, jak po treningu
	Stan.ustaw(g, "kupione", { nr = (if s.kupione then s.kupione.nr else 0) + 1, id = x.id, ile = if x.co == "sila" then W.silaRazem(s) - przed else ile })
end
local function rozlicz(r) -- → true, gdy zakup i jego numer są już w zapisie
	local id = if type(r.PurchaseId) == "string" or type(r.PurchaseId) == "number" then tostring(r.PurchaseId) else ""
	local paczka = Oferta.paczka(r.ProductId)
	if id == "" or not paczka then
		warn("Paragon " .. id .. ": nieznany produkt " .. tostring(r.ProductId) .. ", zostaje do ponowienia")
		return false
	end
	local gracz = uslugi.Players:GetPlayerByUserId(r.PlayerId)
	if not gracz then return false end
	local czekam = 0
	while not o.gracze[gracz] do -- przy wejściu paragon jest szybszy od zapisu; gdyby go odrzucić, przegrałby ten wyścig za każdym razem
		if gracz.Parent ~= uslugi.Players or Zakupy.koniec or czekam >= NA_STAN then return false end
		czekam += task.wait(0.25)
	end
	local g = o.gracze[gracz]
	if not o.dziala() then return false end -- postęp żyje tylko w pamięci: prawdziwych pieniędzy nie bierzemy
	-- od sprawdzenia do dopisania numeru nic nie czeka, więc dwa takie same paragony naraz też dadzą jedną paczkę
	if not nrParagonu(g, id) then przyznaj(g, paczka) end
	zapamietaj(g, id)
	for proba = 1, NA_ZAPIS do
		if g.potwierdzone[id] then return true end
		if not jest(gracz, g) then break end
		if o.zapisz(gracz, g) == "stracona" then break end
		if g.potwierdzone[id] then return true end
		if Zakupy.koniec or proba == NA_ZAPIS then break end
		task.wait(PRZERWA)
	end
	return g.potwierdzone[id] == true -- mógł go tymczasem zapisać autozapis albo wyjście gracza
end
function Zakupy.paragon(r)
	Zakupy.wToku += 1
	local ok, w = pcall(rozlicz, r)
	Zakupy.wToku -= 1
	if not ok then warn("Paragon: " .. tostring(w)) end
	return if ok and w == true then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
end

---------------------------------------------------------------- przepustki
-- jedyne miejsce, które włącza i wyłącza przepustkę; drugi raz to samo niczego nie zmienia
function Zakupy.ustaw(g, id, ma)
	local p = g.stan.przepustki
	if (p[id] == true) == ma then return end
	Zakupy.dolicz(g, os.clock()) -- bieg do tej chwili liczy się po staremu
	p[id] = if ma then true else nil
	g.zmiany.przepustki = true
	Stan.pilnujSkilla(g) -- cofnięty strzał premium schodzi z kotka
	Stan.przelicz(g)
	g.pilne = true
end
local function sprawdz(gracz, g, p) -- → "ma" | "nie" | "nie wiadomo"
	if g.pewne[p.id] then return "ma" end
	local ok, ma = pcall(uslugi.MarketplaceService.UserOwnsGamePassAsync, uslugi.MarketplaceService, gracz.UserId, p.przepustka)
	if not jest(gracz, g) then return "nie wiadomo" end
	if not ok or type(ma) ~= "boolean" then return "nie wiadomo" end
	if g.pewne[p.id] then return "ma" end -- potwierdzona w czasie, gdy ta odpowiedź była w drodze
	if ma then g.pewne[p.id] = true end -- do wyjścia gracza już nikt jej nie zabierze
	Zakupy.ustaw(g, p.id, ma)
	return if ma then "ma" else "nie"
end
local function pilnujPrzepustek(gracz, g)
	local bledy = 0
	while jest(gracz, g) do
		local czeka, brak, nieznane = 0, false, false
		for _, p in Oferta.PRZEPUSTKI do
			if p.przepustka > 0 and not g.pewne[p.id] then
				czeka += 1
				task.spawn(function() -- naraz: silnik łączy takie pytania w jedno
					local ok, w = pcall(sprawdz, gracz, g, p)
					brak, nieznane = brak or w == "nie", nieznane or not ok or w == "nie wiadomo"
					czeka -= 1
				end)
			end
		end
		while czeka > 0 do task.wait(0.1) end
		if not brak and not nieznane then return end -- ma wszystkie
		bledy = if nieznane then bledy + 1 else 0
		task.wait(if nieznane then PONOW[math.min(bledy, #PONOW)] else ODSWIEZ)
	end
end
-- okno zakupu się zamknęło. Samemu zdarzeniu nie wierzymy, pytamy o własność; po kupnie pamięć silnika jest już świeża, a gdyby nie była, pytamy jeszcze kilka razy
function Zakupy.poOknie(gracz, nr, kupil)
	local p = Oferta.przepustka(nr)
	local g = o.gracze[gracz]
	if not kupil or not p or not g then return end
	for i = 0, #PONOW do
		if i > 0 then task.wait(PONOW[i]) end
		if not jest(gracz, g) or sprawdz(gracz, g, p) == "ma" then return end
	end
end

---------------------------------------------------------------- zasady krajów
local function sprawdzKraj(gracz, g)
	local bledy = 0
	while jest(gracz, g) do
		local ok, w = pcall(uslugi.PolicyService.GetPolicyInfoForPlayerAsync, uslugi.PolicyService, gracz)
		if not jest(gracz, g) then return end
		local zakaz = if ok and type(w) == "table" then w.ArePaidRandomItemsRestricted else nil
		if zakaz == nil and zDysku then zakaz = false end -- plik z dysku w Studio: nic się tu nie sprzedaje, a usługa może nie odpowiadać
		if type(zakaz) == "boolean" then
			Stan.ustaw(g, "losoweWolno", not zakaz)
			Stan.ustaw(g, "losoweZakaz", zakaz)
			return
		end
		bledy += 1
		task.wait(PONOW[math.min(bledy, #PONOW)])
	end
end

---------------------------------------------------------------- nagroda za grupę (Oferta.GRUPA)
-- Grupa to właściciel gry. Okno dołączania pokazuje klient (GroupService:PromptJoinAsync), ale czy gracz naprawdę w niej jest, serwer pyta sam. Zaraz po dołączeniu miewa jeszcze starą odpowiedź, bo pamięć
-- czyści się tylko u klienta, dlatego pyta kilka razy. Kto poprosił, a serwer go nie zobaczył, ma g.grupaCzeka w zapisie: przy następnym wejściu sprawdzimy jeszcze raz i nagroda przyjdzie sama
local function grupaGry() return if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then game.CreatorId else nil end
local function wGrupie(gracz, nr) -- false: nie ma go tam albo nie wiadomo
	local ok, w = pcall(gracz.IsInGroupAsync, gracz, nr)
	if ok and w == true then return true end
	local jestLista, lista = pcall(uslugi.GroupService.GetGroupsAsync, uslugi.GroupService, gracz.UserId) -- ta pamięć bywa świeższa
	if jestLista and type(lista) == "table" then
		for _, x in lista do if type(x) == "table" and x.Id == nr then return true end end
	end
	return false
end
local function nagroda(g) -- raz na konto; nic tu nie czeka → false: nie ma miejsca dla zwierzaka, więc całość czeka
	if g.stan.grupa then return true end
	if miejsca(g) < 1 then return false end
	Stan.dodajZwierzaka(g, Oferta.GRUPA.zwierzak, "zwykly", "normal")
	Stan.szczescie(g, Oferta.GRUPA.sekundy)
	Stan.ustaw(g, "grupa", true)
	g.grupaCzeka, g.pilne = false, true
	return true
end
local function pytajOGrupe(gracz, g, nr, razy) -- najwyżej `razy` pytań; gdy zobaczy gracza w grupie, od razu daje nagrodę
	g.grupaPyta = true
	for i = 1, razy do
		if i > 1 then task.wait(GRUPA_CO[i - 1]) end
		if not jest(gracz, g) or g.stan.grupa then break end
		if wGrupie(gracz, nr) then
			g.wGrupie = true
			if jest(gracz, g) then nagroda(g) end
			break
		end
	end
	g.grupaPyta = nil
end

---------------------------------------------------------------- gracz wchodzi
-- tuż po Stan.wczytaj, zanim stan pójdzie do klienta. Przepustki z zapisu to podpowiedź na czas, gdy Roblox nie odpowiada; próbne (numer 0) istnieją tylko w Studio
function Zakupy.wczytany(g)
	for id in table.clone(g.stan.przepustki) do
		if Oferta.wg.PRZEPUSTKI[id].przepustka == 0 and not studio then g.stan.przepustki[id] = nil end
	end
	Stan.pilnujSkilla(g)
	Stan.przelicz(g)
	table.clear(g.zmiany)
end
-- gdy gracz jest już na liście graczy; nie czeka
function Zakupy.wszedl(gracz, g)
	task.spawn(sprawdzKraj, gracz, g)
	task.spawn(pilnujPrzepustek, gracz, g)
	local nr = grupaGry()
	if nr and g.grupaCzeka and not g.stan.grupa then task.spawn(pytajOGrupe, gracz, g, nr, 2) end -- świeży serwer nie ma jeszcze starej odpowiedzi
end

---------------------------------------------------------------- akcje klienta: "kule", co, x
local function oferta(id) -- → wpis, numer w Creator Dashboard, "paczka" (produkt, można kupować wiele razy) | "przepustka"
	if type(id) ~= "string" then return nil end
	local p = Oferta.wg.PACZKI[id] or Oferta.wg.LICZBY[id]
	if p then return p, p.produkt, "paczka" end
	p = Oferta.wg.PRZEPUSTKI[id]
	if p then return p, p.przepustka, "przepustka" end
	return nil
end
local function wolno(g, x, rodzaj) -- → true | false, powód
	local s = g.stan
	if x.losowe then
		if s.losoweZakaz then return false, Zakupy.ZAKAZ end
		if not s.losoweWolno then return false, Zakupy.NIEWIADOMO end
	end
	if rodzaj == "przepustka" and s.przepustki[x.id] then return false, "Already owned" end
	if x.co and (if x.co == "sila" then s.sila + W.paczka(s, x) > Stan.NAJWIECEJ_SILY else s.monety >= Stan.NAJWIECEJ or s.monety + W.paczka(s, x) > Stan.NAJWIECEJ) then return false, "You can't hold any more" end -- ponad sufit nic by nie doszło
	return true
end

local A = {}
-- → { zwierzaki = { { uid, id, dochod } }, kule = ile zostało }
function A.otworz(g, _, ile)
	if type(ile) ~= "number" or ile ~= ile or ile % 1 ~= 0 or ile < 1 or ile > Zakupy.NARAZ then return false, ZLE end
	local s = g.stan
	if s.kule < ile then return false, "Not enough orbs" end
	if s.losoweZakaz then return false, "Orbs can't be opened in your region. They stay safe here" end
	if not s.losoweWolno then return false, Zakupy.NIEWIADOMO end
	if miejsca(g) < ile then return false, Zakupy.PELNO end
	Stan.ustaw(g, "kule", s.kule - ile)
	local w = {}
	for i = 1, ile do
		local p = Stan.dodajZwierzaka(g, Oferta.losuj(g.los), "zwykly", "normal")
		w[i] = { uid = p.uid, id = p.id, dochod = p.dochod }
	end
	g.pilne = true
	return true, { zwierzaki = w, kule = s.kule }
end
-- pytanie przed oknem zakupu → { numer, rodzaj = "paczka" | "przepustka" }; okno otwiera klient (PromptProductPurchase albo PromptGamePassPurchase)
function A.kup(g, _, id)
	local x, nr, rodzaj = oferta(id)
	if not x then return false, ZLE end
	if nr <= 0 or not o or not o.dziala() then return false, "Coming soon" end
	local ok, powod = wolno(g, x, rodzaj)
	if not ok then return false, powod end
	if x.co then -- liczba z chwili naciśnięcia ceny; idzie do zapisu, bo paragon może przyjść dopiero po powrocie do gry
		local ile = W.paczka(g.stan, x)
		if ile > (g.obiecane[x.id] or 0) then g.obiecane[x.id], g.pilne = ile, true end
	end
	return true, { numer = nr, rodzaj = rodzaj }
end
-- udawany zakup, póki nie ma numeru. Tylko w Studio: w opublikowanej grze nie dostanie go nikt, także właściciel
function A.proba(g, _, id)
	if not (studio and g.proby) then return false, "Unknown action" end
	local x, nr, rodzaj = oferta(id)
	if not x or nr ~= 0 then return false, ZLE end
	local ok, powod = wolno(g, x, rodzaj)
	if not ok then return false, powod end
	if rodzaj == "paczka" then przyznaj(g, x) else Zakupy.ustaw(g, x.id, true) end
	return true, { kule = g.stan.kule }
end
-- nagroda za grupę, gdy klient zamknął okno dołączania → { wynik, zwierzak = { uid, id, dochod } | nil, premiaDo }
-- wynik: "ok" już jest (także odebrana kiedyś) | "czekam" serwer pyta Roblox, a nagroda przyjdzie sama ze stanem | "brak" nie widać gracza w grupie
function A.grupa(g, t)
	local s, nr = g.stan, grupaGry()
	local wynik = "czekam"
	if g.wGrupie or not nr and studio and g.proby then nagroda(g) end -- plik w Studio nie ma grupy: nagroda od razu, żeby dało się ją obejrzeć
	if s.grupa then
		wynik = "ok"
	elseif miejsca(g) < 1 then
		return false, Zakupy.PELNO
	elseif not g.grupaPyta then
		local gracz
		for x, y in if nr and o then o.gracze else {} do if y == g then gracz = x end end
		if not gracz or t - (g.grupaNie or -1e9) < 8 then -- pytanie sprzed chwili skończyło się bez skutku; późniejsza prośba zaczyna od nowa
			wynik, g.grupaNie = "brak", nil
		else
			g.grupaCzeka, g.pilne = true, true
			task.spawn(function()
				pytajOGrupe(gracz, g, nr, #GRUPA_CO + 1)
				g.grupaNie = if s.grupa or g.wGrupie then nil else os.clock()
			end)
			if s.grupa then wynik = "ok" end
		end
	end
	local z
	if s.grupa then
		for _, pole in { "zagroda", "plecak" } do for _, p in s[pole] do if p.id == Oferta.GRUPA.zwierzak then z = { uid = p.uid, id = p.id, dochod = p.dochod } end end end
	end
	return true, { wynik = wynik, zwierzak = z, premiaDo = s.premiaDo }
end
function Zakupy.akcja(g, t, co, x)
	local f = if type(co) == "string" then A[co] else nil
	if not f then return false, ZLE end
	return f(g, t, x)
end

---------------------------------------------------------------- start
-- Woła to Siec.start na samym początku, zanim cokolwiek zaczeka: dopóki nie ma ProcessReceipt, Roblox sam uznaje paragony za rozliczone i zapłacone kule przepadają
function Zakupy.start(opcje)
	assert(not o, "Zakupy.start drugi raz")
	o = opcje
	uslugi = { Players = game:GetService("Players"), MarketplaceService = game:GetService("MarketplaceService"), PolicyService = game:GetService("PolicyService"), GroupService = game:GetService("GroupService") }
	studio = game:GetService("RunService"):IsStudio()
	zDysku = studio and game.GameId == 0
	uslugi.MarketplaceService.ProcessReceipt = Zakupy.paragon
	uslugi.MarketplaceService.PromptGamePassPurchaseFinished:Connect(Zakupy.poOknie)
end
function Zakupy.zamknij() Zakupy.koniec = true end -- serwer gaśnie: nowych paragonów nie zaczynamy, zaczęte kończą się na najbliższym zapisie
return Zakupy
