-- SKLEP ZA ROBUX: jedyne miejsce z ofertą. Zasady Roblox (płatne losowanie): przed zakupem widać szansę każdego wyniku w procentach, razem równo 100,
-- a w krajach z zakazem (PolicyService, ArePaidRandomItemsRestricted) serwer nie sprzedaje niczego z polem `losowe`: ani kuli, ani szczęścia, ani łapek. Opis: Sejf/Gra/Sklep za Robux.md.
-- produkt, przepustka: numery z Creator Dashboard; 0 = jeszcze nie założone (gra nieopublikowana): w Studio zakup jest udawany, w grze przycisk jest nieczynny.
-- robux: cena proponowana, tylko na czas bez numeru. Prawdziwą zawsze podaje MarketplaceService:GetProductInfoAsync (w różnych krajach jest inna).
local Katalog = require(script.Parent.Katalog)
local O = {}

O.KULA = {
	id = "kula_krol", nazwa = "ROYAL ORB", -- model: Zwierzaki/Dane/kapsula_krol
	paczki = {
		{ id = "kula1", ile = 1, robux = 79, produkt = 3755618320, losowe = true },
		{ id = "kula5", ile = 5, robux = 349, produkt = 3755618737, losowe = true },
		{ id = "kula10", ile = 10, robux = 649, produkt = 3755618740, losowe = true },
	},
}
-- procent: szansa w procentach, bez wpływu szczęścia, bez wariantów i wielkości; razem 100
-- razy: zarobek = razy × zarobek najlepszego zwykłego zwierzaka gracza (nie z kuli), licząc najmniej od O.PODLOGA monet na sekundę
O.PODLOGA = 20
O.PETY = {
	{ id = "panda", nazwa = "Goalie Panda", rzadkosc = "rare", procent = 45, razy = 0.8, kula = true },
	{ id = "pingwin", nazwa = "Royal Penguin", rzadkosc = "epic", procent = 28, razy = 1.2, kula = true },
	{ id = "wilk", nazwa = "Crystal Wolf", rzadkosc = "legendary", procent = 15, razy = 2, kula = true },
	{ id = "gryf", nazwa = "Crown Griffin", rzadkosc = "mythic", procent = 8.5, razy = 3, kula = true },
	{ id = "pegaz", nazwa = "Angel Pegasus", rzadkosc = "divine", procent = 3, razy = 5, kula = true },
	{ id = "kitsune", nazwa = "Midnight Kitsune", rzadkosc = "secret", procent = 0.5, razy = 10, kula = true },
}

-- PACZKI SIŁY I ŁAPEK: na karcie stoi konkretna liczba, która rośnie z graczem (Wzory.paczka): tyle, ile daje `minuty` ciągłego treningu bez prób (co = "sila") albo zarobku zagrody (co = "monety").
-- Minuty policzone w `uruchom.py symulacja paczki`: duża skraca drogę do następnej krainy o co najmniej 30%, średnia o ok. 10%, mała domyka to, czego brakuje tuż przed bramą. Łapek w dużej jest na dwa dni, bo doba dawała w trzech krainach tylko 23–27%
-- podloga: najmniej łapek, dla kogoś, kto dopiero wszedł i ma pustą zagrodę
-- losowe: za łapki kupuje się notatniki, a te losują strzał; dla Roblox to płatne losowanie pośrednie. Siły to nie dotyczy, więc sprzedajemy ją wszędzie
O.LICZBY = {
	{ id = "moc1", co = "sila", nazwa = "POWER SNACK", minuty = 60, robux = 39, produkt = 3755618757 },
	{ id = "moc2", co = "sila", nazwa = "POWER MEAL", minuty = 480, robux = 119, produkt = 3755618770 },
	{ id = "moc3", co = "sila", nazwa = "POWER FEAST", minuty = 1440, robux = 329, produkt = 3755618782 },
	{ id = "lapki1", co = "monety", nazwa = "PAW POUCH", minuty = 60, podloga = 10000, robux = 39, produkt = 3755618787, losowe = true },
	{ id = "lapki2", co = "monety", nazwa = "PAW CHEST", minuty = 480, podloga = 80000, robux = 119, produkt = 3755618796, losowe = true },
	{ id = "lapki3", co = "monety", nazwa = "PAW VAULT", minuty = 2880, podloga = 480000, robux = 329, produkt = 3755618803, losowe = true },
}
local najdrozsza = {} -- czesc: cena paczki do ceny największej tego rodzaju; gdy siłę ogranicza druga brama (Wzory.paczka), mniejsza paczka nie jest lepszą okazją niż duża
for _, x in O.LICZBY do najdrozsza[x.co] = math.max(najdrozsza[x.co] or 0, x.robux) end
for _, x in O.LICZBY do x.czesc = x.robux / najdrozsza[x.co] end

-- za dołączenie do grupy, która jest właścicielem gry (game.CreatorId, numeru nie wpisujemy): zwierzak klubowy (Katalog.KLUB) i tyle razy większe szczęście na tyle sekund gry. Raz na konto, za darmo, bez losowania
O.GRUPA = { zwierzak = "kapitan", szczescie = 2, sekundy = 1800 }

-- na zawsze; losowe = zmienia szanse losowań, więc podlega tym samym zakazom co kula
-- skill: to strzał premium (Katalog.SKILLE, pole `premium`), a nie mnożnik: ma go ten, kto ma przepustkę, i nie pokazuje się w zakładce 2X
-- potem: cena po promocji na start. Dopóki jest wpisana, sklep pokazuje „20% OFF” i „399 LATER”, więc promocja musi się kiedyś skończyć: wtedy robux = potem, pole `potem` znika, a cenę zmienia się też w Creator Hub
O.PRZEPUSTKI = {
	{ id = "sila2", nazwa = "2X KICK POWER", opis = "Every training kick gives double power.", razy = 2, robux = 249, przepustka = 2134837990 },
	{ id = "monety2", nazwa = "2X PAWS", opis = "All your pets earn double paws.", razy = 2, robux = 299, przepustka = 2135254447 },
	{ id = "szczescie2", nazwa = "2X LUCK", opis = "Double luck on every goal. Does not change the Royal Orb.", razy = 2, robux = 329, przepustka = 2134979282, losowe = true },
	{ id = "szybkosc2", nazwa = "2X SPEED", opis = "Run twice as fast. On the pitch with the ball: +25%.", razy = 2, naBoisku = 1.25, robux = 149, przepustka = 2134850044 },
	{ id = "midas", nazwa = "MIDAS PAW", skill = "midas", robux = 319, potem = 399, przepustka = 2135086891 },
}

O.wg = { PETY = {}, PRZEPUSTKI = {}, PACZKI = {}, LICZBY = {} }
for g, lista in { PETY = O.PETY, PRZEPUSTKI = O.PRZEPUSTKI, PACZKI = O.KULA.paczki, LICZBY = O.LICZBY } do
	for i, x in lista do
		x.nr = i
		O.wg[g][x.id] = x
	end
end
local suma = 0
for _, p in O.PETY do suma += p.procent end
assert(math.abs(suma - 100) < 1e-9, "Oferta: szanse z kuli nie dają razem 100%")

-- monety na sekundę zwierzaka z kuli, sekretnego (Katalog.SEKRETNE) albo bohatera (Katalog.BOHATEROWIE). najlepszy: zarobek najlepszego zwykłego zwierzaka, jakiego gracz ma albo miał (st.najlepszy). Ta sama liczba w sklepie, w plecaku i na serwerze
function O.dochod(id, najlepszy)
	local n = if type(najlepszy) == "number" and najlepszy == najlepszy then najlepszy else 0
	local p = O.wg.PETY[id] or Katalog.wg.PETY[id]
	return math.max(1, math.floor(math.max(p.podloga or O.PODLOGA, n) * p.razy + 0.5))
end
-- co wypadło z kuli; los: Random albo cokolwiek z :NextNumber(). Liczy się tylko `procent`: bez szczęścia, wariantu i wielkości
function O.losuj(los)
	local x = los:NextNumber() * 100
	for i = #O.PETY, 2, -1 do -- od najrzadszego, więc błąd zaokrąglenia trafia w najzwyklejszego
		x -= O.PETY[i].procent
		if x < 0 then return O.PETY[i].id end
	end
	return O.PETY[1].id
end
-- wpis z numerem z Creator Dashboard; 0 to „jeszcze nie założone” i nigdy nie pasuje
local function zNumerem(lista, pole, nr)
	if type(nr) ~= "number" or nr <= 0 then return nil end
	for _, x in lista do if x[pole] == nr then return x end end
	return nil
end
function O.paczka(produkt) return zNumerem(O.KULA.paczki, "produkt", produkt) or zNumerem(O.LICZBY, "produkt", produkt) end -- kule (pole `ile`) albo siła i łapki (pole `co`)
function O.przepustka(nr) return zNumerem(O.PRZEPUSTKI, "przepustka", nr) end
return O
