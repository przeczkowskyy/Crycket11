-- Stan jednego gracza w pamięci serwera i jedyne miejsce, które go zmienia. Nic tu nie zależy od Robloxa poza Katalogiem i Wzorami,
-- więc ten sam kod testuje narzedzia/balans/testy.luau.
-- g.stan: to, co widzi klient (pola z umowy); g: reszta (losowanie, tempo, zmiany do wysłania).
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local K = require(Crycket:WaitForChild("Katalog"))
local W = require(Crycket:WaitForChild("Wzory"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local Stan = {}
local floor, min, max = math.floor, math.min, math.max
local NAJWIECEJ = 1e27 -- tyle monet można mieć („1Oc”): najdroższy zwierzak (STELLAR ULTIMATE Blossom Dragon) sprzedaje się za 14.4Sp, a najdroższa rzecz w sklepie kosztuje 60Qi. Od ok. 9e15 liczba gubi końcowe jedności, ale przy cenach i dochodach z tej wysokości to mniej niż grosz: doliczanie i odejmowanie dalej działa
local NAJWIECEJ_SILY = 1e18 -- tyle siły z treningu. Ostatni bramkarz ma 7Qa, więc wszystko, co porównuje się przy golu, jest poniżej 2^53 (9Qa) i liczy się co do jedności
Stan.NAJWIECEJ, Stan.NAJWIECEJ_SILY = NAJWIECEJ, NAJWIECEJ_SILY
function Stan.teraz() return workspace:GetServerTimeNow() end -- wspólny zegar serwera i klientów; potrzebny tylko darmowemu szczęściu (premiaDo)

-- zmienione pole idzie do klienta w całości przy najbliższym wysłaniu
function Stan.ustaw(g, pole, wartosc)
	g.stan[pole] = wartosc
	g.zmiany[pole] = true
end
function Stan.zmienione(g) -- kawałek stanu do scalenia u klienta; nil, gdy nic się nie zmieniło
	if next(g.zmiany) == nil then return nil end
	local w = {}
	for pole in g.zmiany do w[pole] = g.stan[pole] end
	table.clear(g.zmiany)
	return w
end

function Stan.monety(g, ile)
	Stan.ustaw(g, "monety", min(NAJWIECEJ, max(0, g.stan.monety + ile)))
end
local function policzDochod(g)
	local d = 0
	for _, p in g.stan.zagroda do d += p.dochod end
	d *= W.razyMonety(g.stan) -- 2X PAWS i premia za komplety krain
	if d ~= g.stan.dochod then Stan.ustaw(g, "dochod", d) end
end
-- od nowa: zarobek zwierzaków z kuli, sekretnych i bohaterów (idzie za st.najlepszy) i cała zagroda; po zmianie przepustek i rekordu
function Stan.przelicz(g)
	for _, pole in { "zagroda", "plecak" } do
		for _, p in g.stan[pole] do
			local d = if K.wg.PETY[p.id].razy then W.dochod(p.id, p.wariant, p.rozmiar, g.stan.najlepszy) else p.dochod
			if d ~= p.dochod then
				p.dochod = d
				g.zmiany[pole] = true
			end
		end
	end
	policzDochod(g)
end
-- monety z zagrody za dt sekund; ułamki czekają na następny raz
function Stan.plyn(g, dt)
	g.reszta += g.stan.dochod * dt
	local cale = floor(g.reszta)
	if cale > 0 then
		g.reszta -= cale
		Stan.monety(g, cale)
	end
end

-- siła i pasek poziomu zawsze razem: z treningu i z paczki za Robux (Zakupy.luau)
function Stan.dodajSile(g, ile, xpIle)
	local s = g.stan
	Stan.ustaw(g, "sila", min(NAJWIECEJ_SILY, s.sila + ile))
	local poziom, xp = W.awansuj(s.poziom, s.xp, xpIle)
	Stan.ustaw(g, "xp", xp)
	if poziom ~= s.poziom then
		Stan.ustaw(g, "poziom", poziom)
		Stan.ustaw(g, "xpMax", W.xpMax(poziom))
	end
end
function Stan.trening(g)
	local s = g.stan
	local razy = 1
	if s.podwojne > 0 then -- po trafionej próbie (Akcje.luau: traf)
		razy = s.podwojneRazy
		Stan.ustaw(g, "podwojne", s.podwojne - 1)
	end
	Stan.dodajSile(g, razy * W.zaKopniecie(s), W.xpZaKopniecie(s, razy))
end

---------------------------------------------------------------- strzał i szczęście
-- strzał premium ma ten, kto ma jego przepustkę; w `skille` nigdy go nie ma, bo nie wypada z notatnika
function Stan.maSkill(g, id)
	local x = K.wg.SKILLE[id]
	if not x then return false end
	return x.zawsze == true or (if x.premium then g.stan.przepustki[id] == true else g.stan.skille[id] ~= nil)
end
-- założony strzał, którego gracz już nie ma (cofnięta przepustka): wraca najlepszy z tych, które zostały
function Stan.pilnujSkilla(g)
	if Stan.maSkill(g, g.stan.skill) then return end
	local naj = K.SKILLE[1]
	for _, x in K.SKILLE do if Stan.maSkill(g, x.id) and x.szczescie > naj.szczescie then naj = x end end
	Stan.ustaw(g, "skill", naj.id)
end
-- darmowe 2X LUCK (Oferta.GRUPA): sekundy gry, a nie zegara. `premiaDo` to chwila, w której się skończy; następne sekundy dokładają się do reszty
function Stan.szczescie(g, sekundy)
	Stan.ustaw(g, "premiaDo", max(Stan.teraz(), g.stan.premiaDo) + sekundy)
end
function Stan.minelo(g) -- woła Siec.luau co pół sekundy; klient sam niczego nie wyłącza
	if g.stan.premiaDo > 0 and Stan.teraz() >= g.stan.premiaDo then Stan.ustaw(g, "premiaDo", 0) end
end

---------------------------------------------------------------- zwierzaki
local function pet(g, id, wariant, rozmiar)
	if K.wg.PETY[id].rozmiar then wariant, rozmiar = "zwykly", K.wg.PETY[id].rozmiar end -- sekretny, bohater i klubowy mają jedną postać
	g.uid += 1
	return { uid = g.uid, id = id, wariant = wariant, rozmiar = rozmiar, dochod = W.dochod(id, wariant, rozmiar, g.stan.najlepszy) }
end
local function mocniejszy(a, b) -- przy tym samym dochodzie starszy
	return if a.dochod ~= b.dochod then a.dochod > b.dochod else a.uid < b.uid
end
local function chroniony(p) -- nie sprzedaje się sam z siebie: z kuli za Robux i klasa 7–8 (dwa najwyższe szczeble krainy), a bohater w ogóle
	return not W.naSprzedaz(p.id) or K.wg.PETY[p.id].kula or W.klasa(p.id, p.wariant, p.rozmiar) >= 7
end
function Stan.gdzie(g, uid) -- "zagroda" | "plecak" | nil, miejsce na liście
	for _, pole in { "zagroda", "plecak" } do
		for i, p in g.stan[pole] do
			if p.uid == uid then return pole, i end
		end
	end
	return nil
end
function Stan.przenies(g, z, i, dokad) -- dokad = nil: usuwa
	local p = table.remove(g.stan[z], i)
	g.zmiany[z] = true
	if dokad then
		table.insert(g.stan[dokad], p)
		g.zmiany[dokad] = true
	end
	policzDochod(g)
	return p
end
function Stan.sprzedaj(g, z, i)
	local ile = W.cenaSprzedazy(Stan.przenies(g, z, i))
	Stan.monety(g, ile)
	return ile
end
-- kilka naraz, tylko z plecaka (z zagrody trzeba najpierw wyjąć), bohaterowie zostają; chce: { [uid] = true } → ile sztuk, ile monet
function Stan.sprzedajWiele(g, chce)
	local zostaje, ile, monety = {}, 0, 0
	for _, p in g.stan.plecak do
		if chce[p.uid] and W.naSprzedaz(p.id) then
			ile += 1
			monety += W.cenaSprzedazy(p)
		else
			table.insert(zostaje, p)
		end
	end
	if ile > 0 then
		Stan.ustaw(g, "plecak", zostaje)
		Stan.monety(g, monety)
	end
	return ile, monety
end
-- pełna zagroda: `i` z plecaka staje na miejscu najsłabszego, a ten wraca do plecaka → zwierzak, który wyszedł
function Stan.zamien(g, i)
	local s = g.stan
	local slaby = 1
	for nr, p in s.zagroda do if mocniejszy(s.zagroda[slaby], p) then slaby = nr end end
	s.zagroda[slaby], s.plecak[i] = s.plecak[i], s.zagroda[slaby]
	g.zmiany.zagroda, g.zmiany.plecak = true, true
	policzDochod(g)
	return s.plecak[i]
end
local function rekord(g, p) -- nowy rekord; po sprzedaży nie maleje
	if K.wg.PETY[p.id].razy or p.dochod <= g.stan.najlepszy then return end
	Stan.ustaw(g, "najlepszy", p.dochod)
	Stan.przelicz(g)
end
-- nowy zwierzak: zagroda, a gdy pełna, plecak; gdy i on pełny, sam sprzedaje się najsłabszy z plecaka, ale nigdy `chroniony`. Bohater i zwierzak klubowy są po jednym: kto go ma, dostaje z powrotem tego samego
-- → zwierzak, "zagroda" | "plecak" | "sprzedany", { pet, monety } | nil (co się sprzedało)
function Stan.dodajZwierzaka(g, id, wariant, rozmiar)
	local s = g.stan
	if K.wg.PETY[id].bohater or K.wg.PETY[id].klub then
		for _, pole in { "zagroda", "plecak" } do
			for _, x in s[pole] do if x.id == id then return x, pole, nil end end
		end
	end
	local p = pet(g, id, wariant, rozmiar)
	if not s.odkryte[id] then
		s.odkryte[id] = true
		g.zmiany.odkryte = true
	end
	local gdzie = if #s.zagroda < s.miejsca then "zagroda" else "plecak"
	table.insert(s[gdzie], p)
	g.zmiany[gdzie] = true
	policzDochod(g)
	rekord(g, p)
	if #s.plecak <= K.PLECAK then return p, gdzie, nil end
	local slaby
	for i, x in s.plecak do
		if not chroniony(x) and (not slaby or mocniejszy(s.plecak[slaby], x)) then slaby = i end
	end
	if not slaby then return p, gdzie, nil end -- same chronione: jeden ponad limit, kuli z pełnym plecakiem i tak nie da się otworzyć
	local x = s.plecak[slaby]
	local ile = Stan.sprzedaj(g, "plecak", slaby)
	return p, if x == p then "sprzedany" else gdzie, { pet = x, monety = ile }
end
-- ŁĄCZENIE: `uid` i drugi taki sam (najpierw z plecaka) znikają, a powstaje jeden lepszy (Wzory.polaczony); staje w zagrodzie, jeśli stał w niej którykolwiek → nowy zwierzak albo nil, gdy nie ma pary
function Stan.polacz(g, uid)
	local s = g.stan
	local gdzie, i = Stan.gdzie(g, uid)
	local a = gdzie and s[gdzie][i]
	local co = a and W.polaczony(a)
	if not co then return nil end
	local b, gdzieB
	for _, pole in { "plecak", "zagroda" } do
		for _, x in s[pole] do
			if not b and x ~= a and W.takieSame(a, x) then b, gdzieB = x, pole end
		end
	end
	if not b then return nil end
	local dokad = if gdzie == "zagroda" or gdzieB == "zagroda" then "zagroda" else "plecak"
	for _, x in { a, b } do
		local pole, nr = Stan.gdzie(g, x.uid)
		table.remove(s[pole], nr)
		g.zmiany[pole] = true
	end
	local p = pet(g, a.id, co.wariant, co.rozmiar)
	table.insert(s[dokad], p)
	g.zmiany[dokad] = true
	policzDochod(g)
	rekord(g, p)
	return p
end
-- wszystkie pary, także te z nowo połączonych → ile połączeń, najlepszy z nowych. Wolne miejsca w zagrodzie zajmują najlepsi z plecaka
function Stan.polaczWszystkie(g)
	local n, naj = 0, nil
	local nowy = true
	while nowy do -- każde połączenie zabiera jednego zwierzaka, więc to się kończy
		nowy = nil
		for _, pole in { "zagroda", "plecak" } do
			for _, p in table.clone(g.stan[pole]) do
				local x = Stan.polacz(g, p.uid) -- nil także wtedy, gdy ten przed chwilą zniknął
				if x then
					n, nowy = n + 1, x
					if not naj or mocniejszy(x, naj) then naj = x end
				end
			end
		end
	end
	return n, naj
end
function Stan.dopelnij(g) -- puste miejsca w zagrodzie
	local s = g.stan
	while #s.zagroda < s.miejsca and #s.plecak > 0 do
		local naj = 1
		for i, p in s.plecak do if mocniejszy(p, s.plecak[naj]) then naj = i end end
		Stan.przenies(g, "plecak", naj, "zagroda")
	end
end
-- najwięcej zarabiające do zagrody, reszta do plecaka
function Stan.najlepsze(g)
	local s = g.stan
	local w = table.clone(s.zagroda)
	table.move(s.plecak, 1, #s.plecak, #w + 1, w)
	table.sort(w, mocniejszy)
	local n = min(#w, s.miejsca)
	Stan.ustaw(g, "zagroda", table.move(w, 1, n, 1, {}))
	Stan.ustaw(g, "plecak", table.move(w, n + 1, #w, 1, {}))
	policzDochod(g)
end

-- jedno miejsce więcej; od razu zajmuje je najlepszy zwierzak z plecaka
function Stan.powieksz(g)
	local s = g.stan
	Stan.ustaw(g, "miejsca", s.miejsca + 1)
	local naj
	for i, p in s.plecak do
		if not naj or mocniejszy(p, s.plecak[naj]) then naj = i end
	end
	if naj and #s.zagroda < s.miejsca then Stan.przenies(g, "plecak", naj, "zagroda") end
	policzDochod(g) -- każde miejsce podnosi zarobek całej zagrody (K.ZA_MIEJSCE), także gdy w plecaku nikt nie czekał
end

---------------------------------------------------------------- samouczek (K.SAMOUCZEK)
-- ile kroków gracz ma już za sobą, policzone z samego stanu gry: działa też, gdy ktoś zrobił coś wcześniej, dał SKIP albo wrócił po przerwie. 6: Two jest w drużynie, dalej zakupy i pierwszy gol ze skillem (W.poTwo)
function Stan.postep(g)
	local s = g.stan
	if W.maBohatera(s, K.SAMOUCZEK.przewodnik) then return 6 + W.poTwo(s) end
	if s.gole > 0 then return if s.poznane.zagroda then 5 else 4 end
	if W.czyGol(s, K.STREFY[1]) then return if g.pilka then 3 else 2 end
	return if s.sila > 0 then 1 else 0
end
-- przesuwa krok do przodu, nigdy do tyłu; skończony i pominięty (0) już nie wraca
function Stan.samouczek(g)
	local jest = g.stan.samouczek
	if jest == 0 then return end
	local krok = Stan.postep(g) + 1
	if krok > #K.SAMOUCZEK.kroki then
		Stan.ustaw(g, "samouczek", 0)
	elseif krok > jest then
		Stan.ustaw(g, "samouczek", krok)
	end
end

---------------------------------------------------------------- nowy gracz, zapis i odczyt
function Stan.nowy(los)
	local g = {
		stan = {
			monety = 0, sila = 0, poziom = 1, xp = 0, xpMax = W.xpMax(1),
			buty = {}, but = false, bramki = {}, bramka = K.BRAMKI[1].id,
			notesy = {}, skille = {}, skill = "zwykly",
			zagroda = {}, plecak = {}, miejsca = K.MIEJSCA, nrZagrody = 0, strefa = false, dochod = 0,
			odkryte = {}, gole = 0,
			kule = 0, przepustki = {}, najlepszy = 0, -- sklep za Robux (Zakupy.luau); najlepszy: zarobek najlepszego zwykłego zwierzaka, jakiego gracz kiedykolwiek miał
			losoweWolno = false, losoweZakaz = false, -- PolicyService: na pewno wolno, na pewno nie wolno; nie trafiają do zapisu
			kupione = false, -- ostatnia paczka siły albo łapek, która właśnie doszła: { nr, id, ile }, żeby ekran mógł to powiedzieć; nie trafia do zapisu
			grupa = false, premiaDo = 0, -- nagroda za grupę: czy już odebrana; do której chwili (Stan.teraz) działa darmowe 2X LUCK, 0: nie działa. Do zapisu idą pozostałe sekundy, więc wyjście z gry zatrzymuje licznik
			podwojne = 0, -- ile następnych kopnięć liczy się podwójnie; nie trafia do zapisu
			podwojneRazy = K.TRENING.proba.razy, -- a po trafieniu w łapkę poczwórnie
			samouczek = 1, poznane = {}, -- krok samouczka (0: skończony albo pominięty) i to, co gracz już widział: { [id] = true } z K.SAMOUCZEK.poznane
			muzyka = true, -- czy gracz chce muzyki w tle; gra ją klient (Muzyka.luau), a serwer tylko pamięta wybór
		},
		paragony = {}, potwierdzone = {}, -- numery zakupów od najstarszego; [numer] = true, gdy jest już w DataStore
		pewne = {}, -- przepustki potwierdzone przez Roblox w tej sesji
		obiecane = {}, -- [id paczki siły albo łapek] = największa liczba, przy której gracz nacisnął jej cenę: nigdy nie dostanie mniej (Zakupy.luau)
		grupaCzeka = false, -- poprosił o nagrodę za grupę, a serwer jeszcze nie widział go w grupie: sprawdzi sam przy następnym wejściu
		zmiany = {}, uid = 0, reszta = 0, los = los,
		tempo = {}, bieg = { od = 0, droga = 0 }, strzalOd = 0,
		odTrafu = 0, -- kopnięcia od ostatniej trafionej próby
		pilka = false, -- czy w tej sesji miał już piłkę (samouczek)
		lejek = 0, -- ile kroków pomiaru już poszło (Pomiar.luau); nil: tego gracza nie mierzymy
		dogrywka = nil, -- strzał, który można jeszcze uratować stukaniem (Akcje.strzal → Akcje.tap): { t, w = wynik strzału, potrzeba }
	}
	for _, b in K.BRAMKI do
		if b.cena == 0 then g.stan.bramki[b.id] = true end
	end
	return g
end

local function klucze(t) -- { [id] = true } → { id, … }, zawsze w tej samej kolejności
	local w = {}
	for id in t do table.insert(w, id) end
	table.sort(w)
	return w
end
local function petyDoZapisu(lista)
	local w = {}
	for i, p in lista do w[i] = { p.id, p.wariant, p.rozmiar } end
	return w
end
-- tylko to, czego nie da się policzyć z katalogu; same liczby, teksty i listy
function Stan.doZapisu(g)
	local s = g.stan
	return {
		monety = s.monety, sila = s.sila, poziom = s.poziom, xp = s.xp, gole = s.gole,
		buty = klucze(s.buty), but = s.but, bramki = klucze(s.bramki), bramka = s.bramka,
		notesy = table.clone(s.notesy), skille = table.clone(s.skille), skill = s.skill,
		zagroda = petyDoZapisu(s.zagroda), plecak = petyDoZapisu(s.plecak), miejsca = s.miejsca, odkryte = klucze(s.odkryte),
		kule = s.kule, przepustki = klucze(s.przepustki), najlepszy = s.najlepszy, paragony = table.clone(g.paragony), -- kule i numery zakupów zawsze w jednym zapisie
		samouczek = s.samouczek, poznane = klucze(s.poznane), lejek = g.lejek,
		bezMuzyki = not s.muzyka or nil, -- tylko u tego, kto ją wyłączył; brak pola (także w starym zapisie) to muzyka włączona
		grupa = s.grupa or nil, grupaCzeka = g.grupaCzeka or nil, -- tych czterech nie ma w zapisie, dopóki gracz ich nie potrzebuje
		premia = if s.premiaDo > 0 then max(0, math.ceil(s.premiaDo - Stan.teraz())) else nil,
		obiecane = if next(g.obiecane) then table.clone(g.obiecane) else nil,
	}
end

local DOBA = 86400
local function liczba(x, najmniej) -- zepsuty zapis nie może zepsuć gry
	if type(x) ~= "number" or x ~= x or x < najmniej then return najmniej end
	return floor(min(x, NAJWIECEJ))
end
local function lista(x)
	return if type(x) == "table" then x else {}
end
-- dane = nil: nowy gracz. Czego nie ma już w katalogu, to przepada bez błędu.
function Stan.wczytaj(dane, los)
	local g = Stan.nowy(los)
	if type(dane) ~= "table" then return g end
	local s = g.stan
	s.monety, s.sila, s.gole = liczba(dane.monety, 0), min(liczba(dane.sila, 0), NAJWIECEJ_SILY), liczba(dane.gole, 0)
	s.poziom = min(liczba(dane.poziom, 1), K.POZIOM.maks)
	s.xpMax = W.xpMax(s.poziom)
	s.xp = min(liczba(dane.xp, 0), s.xpMax - 1)
	for _, id in lista(dane.buty) do if K.wg.BUTY[id] then s.buty[id] = true end end
	for _, id in lista(dane.bramki) do if K.wg.BRAMKI[id] then s.bramki[id] = true end end
	for _, id in lista(dane.odkryte) do if K.wg.PETY[id] then s.odkryte[id] = true end end
	for _, id in lista(dane.notesy) do if K.wg.NOTATNIKI[id] then table.insert(s.notesy, id) end end
	for id, ile in lista(dane.skille) do if K.wg.SKILLE[id] and not K.wg.SKILLE[id].premium and liczba(ile, 0) > 0 then s.skille[id] = liczba(ile, 0) end end
	if s.buty[dane.but] then s.but = dane.but end
	if s.bramki[dane.bramka] then s.bramka = dane.bramka end
	s.miejsca = min(liczba(dane.miejsca, K.MIEJSCA), K.MIEJSCA_MAKS) -- stary zapis bez tego pola: tyle co na start
	for _, pole in { "zagroda", "plecak" } do
		for _, p in lista(dane[pole]) do
			if type(p) == "table" and K.wg.PETY[p[1]] and K.wg.WARIANTY[p[2]] and K.wg.ROZMIARY[p[3]] and not ((K.wg.PETY[p[1]].bohater or K.wg.PETY[p[1]].klub) and W.maBohatera(s, p[1])) then
				table.insert(s[pole], pet(g, p[1], p[2], p[3]))
			end
		end
	end
	s.kule, s.najlepszy = liczba(dane.kule, 0), liczba(dane.najlepszy, 0)
	for _, id in lista(dane.przepustki) do if Oferta.wg.PRZEPUSTKI[id] then s.przepustki[id] = true end end
	if type(dane.skill) == "string" and Stan.maSkill(g, dane.skill) then s.skill = dane.skill end -- po przepustkach, bo z nich wynika strzał premium
	s.grupa, g.grupaCzeka = dane.grupa == true, dane.grupaCzeka == true
	s.muzyka = dane.bezMuzyki ~= true
	local premia = min(liczba(dane.premia, 0), DOBA)
	if premia > 0 then s.premiaDo = Stan.teraz() + premia end
	for id, ile in lista(dane.obiecane) do if Oferta.wg.LICZBY[id] and liczba(ile, 0) > 0 then g.obiecane[id] = liczba(ile, 0) end end
	for _, id in lista(dane.paragony) do
		if type(id) == "string" and not g.potwierdzone[id] then
			table.insert(g.paragony, id)
			g.potwierdzone[id] = true
		end
	end
	for _, pole in { "zagroda", "plecak" } do -- zapis sprzed sklepu nie ma rekordu
		for _, p in s[pole] do if not K.wg.PETY[p.id].razy then s.najlepszy = max(s.najlepszy, p.dochod) end end
	end
	-- zapis sprzed samouczka: kto strzelił już gola, ten umie grać i nie zobaczy ani samouczka, ani zdań „na później”. Pomiar jest tylko dla tych, którzy zaczęli od niego
	local znane = lista(dane.poznane)
	if type(dane.samouczek) == "number" then
		s.samouczek = min(liczba(dane.samouczek, 0), #K.SAMOUCZEK.kroki)
	elseif s.gole > 0 then
		s.samouczek, znane = 0, K.SAMOUCZEK.poznane
	end
	for _, id in znane do if table.find(K.SAMOUCZEK.poznane, id) then s.poznane[id] = true end end
	g.lejek = if type(dane.lejek) == "number" then liczba(dane.lejek, 0) else nil
	Stan.przelicz(g)
	if #s.zagroda > s.miejsca then Stan.najlepsze(g) end -- stary zapis miał większą zagrodę: zostają najlepsze, reszta do plecaka
	policzDochod(g)
	table.clear(g.zmiany)
	return g
end
return Stan
