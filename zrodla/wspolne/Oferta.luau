-- SKLEP ZA ROBUX: jedyne miejsce z ofertą. Zasady Roblox (płatne losowanie): przed zakupem widać szansę każdego wyniku w procentach, razem równo 100,
-- a w krajach z zakazem (PolicyService, ArePaidRandomItemsRestricted) serwer nie sprzedaje ani kuli, ani szczęścia. Opis: Sejf/Gra/Sklep za Robux.md.
-- produkt, przepustka: numery z Creator Dashboard; 0 = jeszcze nie założone (gra nieopublikowana): w Studio zakup jest udawany, w grze przycisk jest nieczynny.
-- robux: cena proponowana, tylko na czas bez numeru. Prawdziwą zawsze podaje MarketplaceService:GetProductInfoAsync (w różnych krajach jest inna).
local Katalog = require(script.Parent.Katalog)
local O = {}

O.KULA = {
	id = "kula_krol", nazwa = "ROYAL ORB", -- model: Zwierzaki/Dane/kapsula_krol
	paczki = {
		{ id = "kula1", ile = 1, robux = 99, produkt = 0 },
		{ id = "kula5", ile = 5, robux = 449, produkt = 0 },
		{ id = "kula10", ile = 10, robux = 799, produkt = 0 },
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

-- na zawsze; losowe = zmienia szanse losowań, więc podlega tym samym zakazom co kula
O.PRZEPUSTKI = {
	{ id = "sila2", nazwa = "2X KICK POWER", opis = "Every training kick gives double power.", razy = 2, robux = 299, przepustka = 0 },
	{ id = "monety2", nazwa = "2X PAWS", opis = "All your pets earn double paws.", razy = 2, robux = 349, przepustka = 0 },
	{ id = "szczescie2", nazwa = "2X LUCK", opis = "Double luck on every goal. Does not change the Royal Orb.", razy = 2, robux = 399, przepustka = 0, losowe = true },
	{ id = "szybkosc2", nazwa = "2X SPEED", opis = "Run twice as fast. On the pitch with the ball: +25%.", razy = 2, naBoisku = 1.25, robux = 199, przepustka = 0 },
}

O.wg = { PETY = {}, PRZEPUSTKI = {}, PACZKI = {} }
for g, lista in { PETY = O.PETY, PRZEPUSTKI = O.PRZEPUSTKI, PACZKI = O.KULA.paczki } do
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
function O.paczka(produkt) return zNumerem(O.KULA.paczki, "produkt", produkt) end
function O.przepustka(nr) return zNumerem(O.PRZEPUSTKI, "przepustka", nr) end
return O
