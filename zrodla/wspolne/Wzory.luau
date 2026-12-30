-- Wzory gry: czyste funkcje, te same na serwerze i u klienta. Liczby są w Katalog.luau. Klient używa ich do pokazywania, serwer do liczenia.
-- Wszędzie, gdzie jest „strefa”, „skill”, „notatnik”, można podać id albo wpis z katalogu.
--
-- SZCZĘŚCIE (S = szczęście nabite na boisku × szczęście skilla)
--   Zwierzak: losujemy od najrzadszego. Zwierzak „1 in N” wypada z szansą S/N (najwyżej 1); gdy nie wypadnie żaden rzadszy, zostaje najzwyklejszy.
--             Szczęście ×10 daje więc legendę dziesięć razy częściej.
--   Wariant i wielkość: tak samo, ale działa tylko S^WYKLADNIK (K.LOSOWANIE), czyli dużo słabiej: przy ×60 ok. ośmiu razy częściej, nie sześćdziesiąt.
--   Powyżej K.LOSOWANIE.od rośnie jeszcze wolniej (wykładnik `dalej`): inaczej w dalekich krainach, gdzie szczęście idzie w tysiące, każdy zwierzak byłby złoty i ogromny, a orb MYTHIC zwyczajny.
-- POKAZYWANA SZANSA „1 in N” jest zawsze BAZOWA: szansa na taki rodzaj, wariant i wielkość razem przy szczęściu ×1, zaokrąglona do najbliższej całkowitej (jedenNa).
--   Ten sam zwierzak ma więc zawsze ten sam napis, można go porównać z cudzym, a większe szczęście widać po tym, że wypadają większe liczby.
--   Szansę przy konkretnym szczęściu daje ten sam wzór z czwartym argumentem.
local K = require(script.Parent.Katalog)
local Liczby = require(script.Parent.Liczby)
local Oferta = require(script.Parent.Oferta)
-- Zwierzaki z kuli za Robux da się znaleźć po id jak każdego innego, ale nie ma ich na liście K.PETY: nie wypadają po golu i nie mają krainy, `szansa` ani `dochod`. Poznaje się je po polu `kula`.
-- Sekretne (K.SEKRETNE, pole `tajny`) wypadają po golu w każdej krainie. Jedne i drugie mają stały `procent` i zarobek `razy` rekord gracza, więc to po polu `razy` poznaje się zarobek liczony od rekordu
-- Bohaterowie (K.BOHATEROWIE, pole `bohater`) też zarabiają `razy` rekord, ale nie mają żadnej szansy: przychodzą na pewno, po `gole` golach. Kto nie ma krainy (`strefa`), ten ma klasę i rzadkość wpisaną, a nie policzoną
-- Dopisuje je ten moduł, a nie Katalog, bo Katalog nie zależy od niczego i podglądy wczytują go samego
for _, p in Oferta.PETY do K.wg.PETY[p.id] = p end
local W = {}
local floor, min, max = math.floor, math.min, math.max

local function wpis(grupa, x)
	if type(x) == "table" then return x end
	return if x then K.wg[grupa][x] else nil
end

---------------------------------------------------------------- przepustki za Robux
-- ile razy więcej daje przepustka; 1, gdy gracz jej nie ma. Kupionego szczęścia nie wolno używać w kraju z zakazem płatnych losowań
function W.razy(stan, id)
	if not (stan.przepustki and stan.przepustki[id]) then return 1 end
	local p = Oferta.wg.PRZEPUSTKI[id]
	return if p.losowe and stan.losoweZakaz then 1 else p.razy
end
-- darmowe 2X LUCK za grupę (Oferta.GRUPA): trwa, dopóki st.premiaDo nie jest zerem; zeruje je serwer (Stan.minelo). Nie jest kupione, więc działa w każdym kraju
function W.razyPremii(stan)
	return if (stan.premiaDo or 0) > 0 then Oferta.GRUPA.szczescie else 1
end
-- PACZKI SIŁY I ŁAPEK (Oferta.LICZBY; x: id albo wpis): ile ta paczka daje temu graczowi teraz. Ta sama liczba na karcie i na serwerze.
-- Siła liczy się tak jak z treningu, w kopnięciach w jego bramkę (to samo „+N”, które wyskakuje przy kopaniu), a łapki z zarobku jego zagrody.
-- GRANICA: jedna paczka siły otwiera od razu najwyżej jedną bramę. Gdy bramy stoją blisko siebie (pustynia, candy, morze) albo gracz jest już tuż pod następną, duża daje tylko tyle, żeby nie sięgnął drugiej, nawet stukając,
-- a mniejsze najwyżej tyle, żeby za Robuxa nie dawały więcej niż duża (pole `czesc`). Karta pokazuje wtedy tę mniejszą liczbę i prawdziwy czas treningu (W.minutyPaczki)
function W.paczka(stan, x)
	if type(x) ~= "table" then x = Oferta.wg.LICZBY[x] end
	if x.co ~= "sila" then return max(x.podloga, floor(stan.dochod * 60 * x.minuty + 1e-6)) end
	local ile = W.zaKopniecie(stan) * floor(60 * x.minuty / K.TRENING.odstep + 1e-6)
	return min(ile, floor(W.doDrugiejBramy(stan) * x.czesc))
end
-- ile minut treningu jest teraz warta ta paczka siły: tyle, ile stoi w ofercie, a gdy ogranicza ją druga brama, mniej, czasem ułamek minuty. Łapki zawsze tyle, ile w ofercie
function W.minutyPaczki(stan, x)
	if x.co ~= "sila" then return x.minuty end
	return min(x.minuty, W.paczka(stan, x) / W.zaKopniecie(stan) * K.TRENING.odstep / 60)
end
-- o ile co najmniej urośnie od tego siła, którą gracz widzi na ekranie (W.silaRazem): buty i poziom mnożą też to, co kupione. To stoi na karcie; naprawdę wychodzi trochę więcej, bo razem z siłą rośnie poziom
function W.mocPaczki(stan, ile)
	local but = wpis("BUTY", stan.but)
	return floor(ile * (if but then but.sila else 1) * W.silaPoziomu(stan.poziom) + 1e-6)
end

---------------------------------------------------------------- gracz
local function stopien(poziom) return 1 + (poziom - 1) / K.POZIOM.rozped end -- 1 na poziomie 1, dalej równo w górę
-- mnożnik siły z poziomu: 1 na poziomie 1
function W.silaPoziomu(poziom)
	return 1 + K.POZIOM.sila * (math.sqrt(stopien(poziom)) - 1)
end
-- czy gracz ma ten strzał (id albo wpis): zwykłe kopnięcie ma każdy, premium ten, kto ma jego przepustkę, resztę ten, komu wypadła
function W.maSkill(stan, skill)
	local k = wpis("SKILLE", skill)
	if not k then return false end
	return k.zawsze == true or (if k.premium then stan.przepustki ~= nil and stan.przepustki[k.id] == true else (stan.skille[k.id] or 0) > 0)
end
-- ile szczęścia i siły daje temu graczowi strzał (id albo wpis; bez drugiego argumentu: założony) → szczescie, sila
-- PREMIUM (pole `premium`, kupiony wprost za Robux) nie ma własnych liczb: ma tyle szczęścia, co najlepszy strzał gracza, i K.PREMIUM razy siłę najmocniejszego, najmniej tyle, ile stoi w katalogu.
-- Szukanie strzałów w notatnikach nie traci więc sensu (każdy lepszy podnosi też ten kupiony), a kupiony nigdy nie jest gorszy od tego, co gracz już ma. Szczęście i siła liczą się osobno, bo najszczęśliwszy strzał nie zawsze jest najmocniejszy
-- STRZAŁ ZA GOLE (pole `gole`) liczy się tak samo, ale bez mnożnika. Obydwa patrzą tylko na strzały z notatników, więc nie podbijają siebie nawzajem
-- ile plusów ma strzał gracza: każda powtórka z notatnika to jeden, najwyżej K.POWTORKI.maks. Strzał premium i za gole ma się raz
function W.plus(stan, skill)
	local k = wpis("SKILLE", skill)
	if not k or k.zawsze or k.premium or k.gole then return 0 end
	return min(K.POWTORKI.maks, max(0, (stan.skille and stan.skille[k.id] or 0) - 1))
end
-- liczby strzału z tyloma plusami → szczescie, sila. Szczęście ma najwyżej trzy, cztery cyfry, żeby mieściło się na kafelku: x2.06, x20.6, x278
function W.zPlusem(k, plus)
	if plus <= 0 then return k.szczescie, k.sila end
	local x = k.szczescie * (1 + K.POWTORKI.szczescie * plus)
	local q = if x >= 100 then 1 elseif x >= 10 then 10 else 100
	return floor(x * q + 0.5) / q, floor(k.sila * (1 + K.POWTORKI.sila * plus) + 0.5)
end
function W.strzal(stan, skill)
	local k = wpis("SKILLE", skill or stan.skill)
	if not k then return 1, 0 end
	if not k.premium and not k.gole then return W.zPlusem(k, W.plus(stan, k.id)) end
	local szczescie, sila = k.szczescie, 0
	for id, ile in stan.skille or {} do
		local x = K.wg.SKILLE[id]
		if x and not x.premium and not x.gole and ile > 0 then
			local a, b = W.zPlusem(x, W.plus(stan, id))
			szczescie, sila = max(szczescie, a), max(sila, b)
		end
	end
	return szczescie, max(k.sila, if k.premium then floor(K.PREMIUM * sila) else sila)
end
-- siła strzału = siła z treningu × buty × poziom + siła skilla
function W.silaRazem(stan)
	local but = wpis("BUTY", stan.but)
	local _, sila = W.strzal(stan)
	return floor(stan.sila * (if but then but.sila else 1) * W.silaPoziomu(stan.poziom) + 1e-6) + sila
end
-- studów na sekundę. zPilka: na boisku 2X SPEED daje tylko `naBoisku`; bez tego argumentu rozstrzyga, czy gracz stoi na pasie
function W.szybkosc(stan, zPilka)
	local but = wpis("BUTY", stan.but)
	local razy = W.razy(stan, "szybkosc2")
	if zPilka == nil then zPilka = stan.strefa end
	if razy > 1 and zPilka then razy = Oferta.wg.PRZEPUSTKI.szybkosc2.naBoisku end
	return K.GRACZ.szybkosc * (1 + (if but then but.szybkosc else 0) / 100) * razy
end
-- ile siły daje jedno kopnięcie w bramkę treningową
function W.zaKopniecie(stan)
	return wpis("BRAMKI", stan.bramka).kop * W.razy(stan, "sila2")
end
-- o ile rośnie pasek poziomu od jednego kopnięcia; razy: 2 po trafionej próbie. Tyle samo, ile przybywa siły
function W.xpZaKopniecie(stan, razy)
	return W.zaKopniecie(stan) * (razy or 1)
end
-- długość paska: ile trzeba uzbierać do następnego poziomu. Zawsze liczba całkowita, z poziomu na poziom większa
function W.xpMax(poziom)
	return floor(K.POZIOM.xp * stopien(poziom) ^ K.POZIOM.stromo + 0.5)
end
-- dolicza `ile` do paska → poziom, reszta (zawsze mniejsza od paska). Jedno kopnięcie nową bramką może przeskoczyć wiele poziomów
function W.awansuj(poziom, xp, ile)
	xp += ile
	local pelny = W.xpMax(poziom)
	while xp >= pelny and poziom < K.POZIOM.maks do
		xp -= pelny
		poziom += 1
		pelny = W.xpMax(poziom)
	end
	return poziom, min(xp, pelny - 1)
end
-- ile najwyżej siły z treningu można dołożyć, żeby gracz nie sięgnął drugiej z bram, których jeszcze nie otworzył (łąka jest otwarta od początku); math.huge, gdy została mu najwyżej jedna.
-- Otwarta jest ta, za którą wystarczy strzelić, a sięga się także tej, gdzie gola trzeba wystukać: kto stoi tuż przed bramą, nie dostanie dwóch naraz.
-- Z siłą rośnie poziom, a poziom mnoży całość. Setek poziomów nie liczy po kolei (karta odświeża się po każdym kopnięciu), tylko z całki długości pasków, która daje poziom odrobinę za wysoki, nigdy za niski
function W.doDrugiejBramy(stan)
	local n = 1
	for i, x in K.STREFY do if W.czyGol(stan, x) then n = max(n, i) end end
	local brama = K.STREFY[n + 2]
	if not brama then return math.huge end
	local but, P = wpis("BUTY", stan.but), K.POZIOM
	local _, strzal = W.strzal(stan)
	local wolno = (0.999 * (1 - K.STRZAL.tap.ile) * brama.sila - strzal) / (if but then but.sila else 1) -- tyle najwyżej może wyjść z treningu i poziomu; tysięczna zapasu na zaokrąglenia
	local w, krok = P.stromo + 1, 1 / P.rozped
	local od = (stopien(stan.poziom) - krok) ^ w
	local ile = 0
	for _ = 1, 6 do -- wynik skacze na przemian ponad granicę i pod nią, coraz bliżej; po parzystej liczbie kroków jest pod nią
		local stopienPo = (od + 1.05 * (stan.xp + ile) * w * krok / P.xp) ^ (1 / w) + krok -- 1.05: paski są zaokrąglone do całości
		ile = max(0, wolno / (1 + P.sila * (math.sqrt(stopienPo) - 1)) - stan.sila)
	end
	return floor(ile)
end

-- cena następnego miejsca w zagrodzie; nil, gdy jest już ich najwięcej
function W.cenaMiejsca(miejsca)
	return if miejsca < K.MIEJSCA_MAKS then K.CENY_MIEJSC[miejsca - K.MIEJSCA + 1] else nil
end

---------------------------------------------------------------- szczęście i strzał
-- ile „drogi” na sekundę daje bieg z tą szybkością: szybszy kotek ładuje szczęście więcej niż proporcjonalnie, wolniejszy niż bez butów zwyczajnie
function W.ladowanie(predkosc)
	local v = max(0, predkosc)
	return v * max(1, v / K.GRACZ.szybkosc) ^ (K.PED - 1)
end
-- szczęście nabite po przebiegnięciu `droga` studów: od ×1 równo w górę do maksimum strefy
function W.nabite(strefa, droga)
	local s = wpis("STREFY", strefa)
	return 1 + (s.maks - 1) * min(1, max(0, droga / s.droga))
end
-- największe szczęście strzału w tej strefie z tym skillem
function W.szczescie(strefa, skill)
	local s, k = wpis("STREFY", strefa), wpis("SKILLE", skill)
	return s.maks * (if k then k.szczescie else 1)
end
-- przez ile mnoży się szczęście nabite na boisku: skill (założony albo podany), przepustka 2X LUCK i darmowe 2X LUCK za grupę
function W.mnoznikSzczescia(stan, skill)
	return (W.strzal(stan, skill)) * W.razy(stan, "szczescie2") * W.razyPremii(stan)
end
function W.czyGol(stan, strefa)
	return W.silaRazem(stan) >= wpis("STREFY", strefa).sila
end
-- ile stuknięć („TAP TAP TAP!!!”) da gola mimo słabszego strzału; nil: gol i bez tego albo brakuje za dużo siły
function W.tap(sila, wymagana)
	local x = K.STRZAL.tap
	local brak = 1 - sila / wymagana
	if sila >= wymagana or brak > x.ile + 1e-9 then return nil end
	return math.ceil(x.od + (x.do_ - x.od) * brak / x.ile - 1e-6)
end
-- jak gracz stoi z tym bramkarzem: "gol" (wystarczy strzelić), "tap" (gola trzeba wystukać), "slaby"
function W.szanseZ(stan, strefa)
	local sila, s = W.silaRazem(stan), wpis("STREFY", strefa).sila
	return if sila >= s then "gol" elseif W.tap(sila, s) then "tap" else "slaby"
end

---------------------------------------------------------------- losowanie; los: Random albo cokolwiek z metodą :NextNumber()
-- szanse kolejnych wpisów listy uporządkowanej od najzwyklejszego (szansa = 1); razem zawsze 1
local function rozklad(lista, szczescie)
	local p, zostalo = table.create(#lista, 0), 1
	for i = #lista, 2, -1 do
		p[i] = zostalo * min(1, szczescie / lista[i].szansa)
		zostalo -= p[i]
	end
	p[1] = zostalo
	return p
end
local function wybierz(lista, p, los)
	local x = los:NextNumber()
	for i = #lista, 2, -1 do
		x -= p[i]
		if x < 0 then return lista[i] end
	end
	return lista[1]
end

local petyStrefy = {} -- [strefa] = zwierzaki od najzwyklejszego
for _, s in K.STREFY do petyStrefy[s.id] = {} end
for _, p in K.PETY do table.insert(petyStrefy[p.strefa], p) end
for _, l in petyStrefy do table.sort(l, function(a, b) return a.szansa < b.szansa end) end

local function szDodatku(szczescie, wykladnik) -- ciągłe i zawsze rosnące
	local s, od = max(1, szczescie), K.LOSOWANIE.od
	return min(s, od) ^ wykladnik * max(1, s / od) ^ K.LOSOWANIE.dalej
end
local function szWariantu(szczescie) return szDodatku(szczescie, K.LOSOWANIE.wariant) end
local function szRozmiaru(szczescie) return szDodatku(szczescie, K.LOSOWANIE.rozmiar) end

W.TAJNE = 0 -- szansa (0–1), że w kapsule jest którykolwiek sekretny
for _, p in K.SEKRETNE do W.TAJNE += p.procent / 100 end
-- { { id, p } } od najzwyklejszego, na końcu sekretne: prawdziwe szanse zwierzaków strefy przy danym szczęściu (do okna z szansami)
function W.szanseStrefy(strefa, szczescie)
	local lista = petyStrefy[wpis("STREFY", strefa).id]
	local w = {}
	for i, p in rozklad(lista, max(1, szczescie or 1)) do w[i] = { id = lista[i].id, p = p * (1 - W.TAJNE) } end
	for _, p in K.SEKRETNE do table.insert(w, { id = p.id, p = p.procent / 100 }) end
	return w
end

local function szansaZ(lista, id, szczescie)
	for i, p in rozklad(lista, szczescie) do
		if lista[i].id == id then return p end
	end
	return 0
end
-- prawdopodobieństwo (0–1) zwierzaka o tym wariancie i wielkości; bez szczęścia: przy ×1
function W.prawdopodobienstwo(id, wariant, rozmiar, szczescie)
	if K.wg.PETY[id].procent then return K.wg.PETY[id].procent / 100 end -- z kuli za Robux i sekretne: szczęście nic nie zmienia
	if K.wg.PETY[id].bohater or K.wg.PETY[id].klub then return 1 end -- pewny, więc przed odsłonięciem stoi „1 in ?”, a potem jego gole (W.napisPeta)
	local s = max(1, szczescie or 1)
	return szansaZ(petyStrefy[K.wg.PETY[id].strefa], id, s) * szansaZ(K.WARIANTY, wariant, szWariantu(s)) * szansaZ(K.ROZMIARY, rozmiar, szRozmiaru(s))
end
-- co 2X LUCK zmienia w tej strefie, w prawdziwych szansach (0–1), do karty w sklepie: { pety, warianty, rozmiary }, każde { { id, przed, po } }.
-- Liczone przy pełnym wskaźniku i skillu gracza; `przed` zawsze bez przepustki, więc karta wygląda tak samo przed zakupem i po nim
function W.skutekSzczescia(stan, strefa)
	local a = wpis("STREFY", strefa).maks * (W.strzal(stan))
	local b = a * Oferta.wg.PRZEPUSTKI.szczescie2.razy
	local function para(lista, x, y)
		local p, q, w = rozklad(lista, x), rozklad(lista, y), {}
		for i, r in lista do w[i] = { id = r.id, przed = p[i], po = q[i] } end
		return w
	end
	local pety, po = W.szanseStrefy(strefa, a), W.szanseStrefy(strefa, b)
	for i, x in pety do pety[i] = { id = x.id, przed = x.p, po = po[i].p } end
	return { pety = pety, warianty = para(K.WARIANTY, szWariantu(a), szWariantu(b)), rozmiary = para(K.ROZMIARY, szRozmiaru(a), szRozmiaru(b)) }
end
local function jedenNa(p) -- najbliższa liczba całkowita, ale najmniej 2, gdy wynik nie jest pewny: 72% to „1 in 2”, nigdy „1 in 1”
	if p <= 0 then return math.huge end
	return if p > 1 - 1e-9 then 1 else max(2, floor(1 / p + 0.5))
end
-- N z napisu „1 in N”
function W.szansa(id, wariant, rozmiar, szczescie)
	return jedenNa(W.prawdopodobienstwo(id, wariant or "zwykly", rozmiar or "normal", szczescie))
end
-- Zawsze liczba całkowita, także ze skrótem (Paweł 25.12): 12 345 → 12K, 1 234 567 → 1235K, 84 990 000 → 85M.
-- Okrągła liczba bierze większą literę: 2 000 000 to 2M, nie 2000K.
-- Mniej niż 2 to „1 in ?”: tylko w czasie losowania, zanim liczba ruszy. Zwierzak ani skill nigdy tak nie wygląda, bo nic w grze nie jest pewne (pilnują tego testy).
function W.napisSzansy(n)
	n = floor(n + 0.5)
	if n < 2 then return "1 in ?" end
	local v, i = n, 0
	while i < #Liczby.LITERY and (v >= Liczby.PROG or i > 0 and v >= 1000 and n % 1000 ^ (i + 1) == 0) do -- ten sam próg i litery co w Liczby.skrot, tylko bez ułamków
		i += 1
		v = floor(n / 1000 ^ i + 0.5)
	end
	return string.format("1 in %d%s", v, Liczby.LITERY[i] or "")
end

-- KLASA całego zwierzaka 1–8: szczebel w jego własnej krainie. Od niej zależy, jak długo wspina się orb z kapsuły i jak wielkie jest widowisko. Liczy się z tego samego N, które gracz widzi w napisie „1 in N”:
-- 8 i 7 = K.SECRET i K.DIVINE (w pięciu pierwszych krainach jeszcze razy K.WYZEJ) razy rzadszy od progu klasy 6 tej krainy (sam rzadki wariant albo wielkość, gatunków tej klasy nie ma), 6 = jak zwykły zwierzak klasy 6
-- (w krainie bez niego: K.MYTHIC razy rzadszy od klasy 5), 5 = rzadki co najmniej jak zwykły zwierzak klasy 5 tej krainy, 4 = jak zwykły klasy 4, 3 = K.RARE razy rzadszy od zwykłego klasy 2,
-- 2 = rzadszy od zwykłego klasy 1, 1 = najzwyklejszy (small albo normal). W jednej strefie większe N nigdy nie ma więc niższej klasy.
local progi = {} -- [strefa] = { [klasa] = najmniejsze N }
for _, s in K.STREFY do progi[s.id] = {} end
for _, p in K.PETY do progi[p.strefa][p.klasa] = W.szansa(p.id) end
for strefa, g in progi do
	g[3], g[6] = g[3] or g[2] * K.RARE, g[6] or g[5] * K.MYTHIC
	local razy = K.WYZEJ[strefa] or 1
	g[7], g[8] = g[6] * K.DIVINE * razy, g[6] * K.SECRET * razy
end
function W.klasaSzansy(strefa, n) -- klasa samego N w tej strefie, np. dla liczb migających w czasie losowania
	local g = progi[wpis("STREFY", strefa).id]
	for nr = 8, 3, -1 do
		if g[nr] and n >= g[nr] then return nr end
	end
	return if n > g[1] then 2 else 1
end
function W.klasa(id, wariant, rozmiar)
	local p = K.wg.PETY[id]
	if not p.strefa then return K.RZADKOSCI[p.rzadkosc].moc end -- sekretne, bohaterowie i te z kuli nie mają krainy ani N
	return W.klasaSzansy(p.strefa, W.szansa(id, wariant, rozmiar))
end
-- RZADKOŚĆ (id z K.RZADKOSCI), czyli nazwa i barwa: klasa przesunięta o początek krainy. Ta sama klasa 4 to na łące EPIC, a w DRAGON SHRINE ASCENDED.
-- Klasa 8: z liczbą N (zwykły zwierzak) jedna z K.NAD, tym wyższa, im rzadszy; bez N to SECRET, czyli sekretny zwierzak
function W.rzadkosc(strefa, klasa, n)
	if klasa < 8 then return K.DRABINA[klasa + wpis("STREFY", strefa).start - 1] end
	if not n then return "secret" end
	local razy, w = n / progi[wpis("STREFY", strefa).id][8], K.NAD[1]
	for _, id in K.NAD do if razy >= K.RZADKOSCI[id].od then w = id end end
	return w
end
function W.rzadkoscPeta(id, wariant, rozmiar)
	local p = K.wg.PETY[id]
	return if p.strefa then W.rzadkosc(p.strefa, W.klasa(id, wariant, rozmiar), W.szansa(id, wariant, rozmiar)) else p.rzadkosc
end
-- z której krainy jest kapsuła: sekretny i bohater nie mają swojej, więc niesie ją wynik gola (pet.strefa)
function W.kraina(pet)
	return K.wg.PETY[pet.id].strefa or pet.strefa or K.STREFY[1].id
end
-- napis szansy całego zwierzaka: sekretny ma procent, bo to prawdziwa szansa na każdy gol, a „1 in N” innych jest bez szczęścia; w dalekiej krainie „1 in 10K” ma już uncommon. Bohater zamiast szansy ma gole, za które przychodzi
function W.napisPeta(id, wariant, rozmiar)
	local p = K.wg.PETY[id]
	if p.bohater then return p.gole .. (if p.gole == 1 then " goal!" else " goals!") end
	if p.klub then return "Club gift" end
	return if p.tajny then tostring(p.procent) .. "%" else W.napisSzansy(W.szansa(id, wariant, rozmiar))
end
-- moc zwierzaka, który zarabia od rekordu: „Doubles your best pet” (razy 1, czyli drugie tyle co najlepszy) albo „x3 best pet”; zwykły nie ma żadnej (nil)
function W.napisMocy(id)
	local r = K.wg.PETY[id].razy
	return if not r then nil elseif r == 1 then "Doubles your best pet" else "x" .. tostring(r) .. " best pet"
end
-- monety na sekundę (bez 2X PAWS i bez premii za komplety). najlepszy: st.najlepszy, potrzebny tylko tym z polem `razy`: z kuli, sekretnym i bohaterom
function W.dochod(id, wariant, rozmiar, najlepszy)
	if K.wg.PETY[id].razy then return Oferta.dochod(id, najlepszy) end
	local w, r = K.wg.WARIANTY[wariant or "zwykly"], K.wg.ROZMIARY[rozmiar or "normal"]
	return max(1, floor(K.wg.PETY[id].dochod * w.mnoznik * r.mnoznik + 0.5))
end
-- PREMIA ZA KOMPLET: ilu zwierzaków z tej krainy gracz jeszcze nie odkrył (0 to komplet), ile procent dają razem wszystkie komplety i przez ile mnoży się zarobek zagrody (razem z 2X PAWS)
function W.brakuje(stan, strefa)
	local n = 0
	for _, p in petyStrefy[wpis("STREFY", strefa).id] do if not (stan.odkryte and stan.odkryte[p.id]) then n += 1 end end
	return n
end
function W.premia(stan)
	local n = 0
	for _, s in K.STREFY do if W.brakuje(stan, s) == 0 then n += 1 end end
	return n * K.KOMPLET
end
-- do tego K.ZA_MIEJSCE procent za każde miejsce w zagrodzie ponad te na start; W.premia go nie liczy, bo to suma samych kompletów
function W.razyMonety(stan)
	return W.razy(stan, "monety2") * (100 + W.premia(stan) + K.ZA_MIEJSCE * max(0, (stan.miejsca or K.MIEJSCA) - K.MIEJSCA)) / 100
end
-- BOHATEROWIE. Czy gracz ma tego bohatera, liczy się z zagrody i plecaka, a nie z odkrytych: sprzedać się go nie da, więc gdyby kiedyś zginął, następny gol odda go sam
function W.maBohatera(stan, id)
	for _, pole in { "zagroda", "plecak" } do
		for _, p in stan[pole] or {} do if p.id == id then return true end end
	end
	return false
end
-- czy gracz ma strzał z notatnika: strzał za gole przychodzi sam, a premium jest przepustką, więc nie znaczą, że umie już otwierać notatniki
function W.zNotatnika(stan)
	for _, x in K.SKILLE do if not x.zawsze and not x.gole and not x.premium and (stan.skille[x.id] or 0) > 0 then return true end end
	return false
end
-- samouczek po dołączeniu Two: ile z sześciu rzeczy gracz ma już za sobą (lepsza bramka, buty, strzał z notatnika, obejrzany ekwipunek, zakładka zwierzaków, gol ze skillem). Liczy się z samego stanu, więc kto kupił coś wcześniej, przeskakuje
function W.poTwo(stan)
	local bramka = false
	for _, x in K.BRAMKI do if x.cena > 0 and stan.bramki[x.id] then bramka = true break end end
	if not bramka then return 0 end
	if next(stan.buty) == nil then return 1 end
	if not W.zNotatnika(stan) then return 2 end
	local p = stan.poznane or {}
	return if not p.ekwipunek then 3 elseif not p.zwierzaki then 4 elseif p.popis then 6 else 5
end
-- pierwszy, którego gracz jeszcze nie ma (wpis z K.BOHATEROWIE; nil: ma wszystkich), i ile goli do niego brakuje (0: przyjdzie przy najbliższym golu)
function W.nastepnyBohater(stan)
	for _, x in K.BOHATEROWIE do
		if not W.maBohatera(stan, x.id) then return x, max(0, x.gole - (stan.gole or 0)) end
	end
	return nil
end
-- NAGRODY ZA GOLE (K.NAGRODY: bohaterowie i strzały razem, w kolejności goli). x: wpis z tej listy
function W.maNagrode(stan, x)
	return if x.bohater then W.maBohatera(stan, x.id) else W.maSkill(stan, x)
end
-- pierwsza, której gracz jeszcze nie ma, i ile goli do niej brakuje (0: przyjdzie przy najbliższym golu); nil: ma wszystkie
function W.nastepnaNagroda(stan)
	for _, x in K.NAGRODY do
		if not W.maNagrode(stan, x) then return x, max(0, x.gole - (stan.gole or 0)) end
	end
	return nil
end
-- co należy się za gola, który właśnie padł (stan.gole już go liczy); nil: nic. Zaległe idą po jednej na gol
function W.nagroda(stan)
	local x, brakuje = W.nastepnaNagroda(stan)
	return if x and brakuje == 0 then x else nil
end
function W.naSprzedaz(id) return not (K.wg.PETY[id].bohater or K.wg.PETY[id].klub) end -- bohater i zwierzak klubowy są po jednym i zostają na zawsze
-- ile monet daje sprzedaż
function W.cenaSprzedazy(pet)
	if not W.naSprzedaz(pet.id) then return 0 end
	return floor((if K.wg.PETY[pet.id].razy then pet.dochod else W.dochod(pet.id, pet.wariant, pet.rozmiar)) * K.SPRZEDAZ)
end

-- ŁĄCZENIE (Paweł 29.12.2026: „1+1 daje lepszego peta”): dwa takie same (gatunek, wariant i wielkość) dają jednego w następnym wariancie, a dwa w ostatnim jednego o wielkość większego.
-- → { wariant, rozmiar } albo nil: ten jest już najwyższy albo ma jedną postać (z kuli, sekretny, bohater, klubowy)
function W.polaczony(pet)
	if K.wg.PETY[pet.id].razy then return nil end
	local w, r = K.wg.WARIANTY[pet.wariant].nr, K.wg.ROZMIARY[pet.rozmiar].nr
	if K.WARIANTY[w + 1] then return { wariant = K.WARIANTY[w + 1].id, rozmiar = pet.rozmiar } end
	return if K.ROZMIARY[r + 1] then { wariant = pet.wariant, rozmiar = K.ROZMIARY[r + 1].id } else nil
end
function W.takieSame(a, b) return a.id == b.id and a.wariant == b.wariant and a.rozmiar == b.rozmiar end
-- ile połączeń da się zrobić od razu (bez tych, które powstaną dopiero z nowych) i kto ma parę: { [uid] = true }
function W.pary(stan)
	local ile, kto, n = {}, {}, 0
	for _, pole in { "zagroda", "plecak" } do
		for _, p in stan[pole] do
			if not W.polaczony(p) then continue end
			local k = p.id .. " " .. p.wariant .. " " .. p.rozmiar
			local l = ile[k] or {}
			ile[k] = l
			table.insert(l, p.uid)
			if #l % 2 == 0 then n += 1 end
			if #l == 2 then kto[l[1]] = true end
			if #l >= 2 then kto[p.uid] = true end
		end
	end
	return n, kto
end

-- cały zwierzak po golu: { id, wariant, rozmiar, szansa, dochod, strefa }. najlepszy: rekord gracza, od niego zarabia sekretny
function W.losujZwierzaka(strefa, szczescie, los, najlepszy)
	local s = max(1, szczescie)
	local lista = petyStrefy[wpis("STREFY", strefa).id]
	local id = wybierz(lista, rozklad(lista, s), los).id
	local wariant = wybierz(K.WARIANTY, rozklad(K.WARIANTY, szWariantu(s)), los).id
	local rozmiar = wybierz(K.ROZMIARY, rozklad(K.ROZMIARY, szRozmiaru(s)), los).id
	local x = los:NextNumber() * 100 -- osobny rzut, który może podmienić zwierzaka na sekretnego
	for i = #K.SEKRETNE, 1, -1 do
		x -= K.SEKRETNE[i].procent
		if x < 0 then
			id, wariant, rozmiar = K.SEKRETNE[i].id, "zwykly", K.SEKRETNE[i].rozmiar
			break
		end
	end
	return { id = id, wariant = wariant, rozmiar = rozmiar, szansa = W.szansa(id, wariant, rozmiar), dochod = W.dochod(id, wariant, rozmiar, najlepszy), strefa = wpis("STREFY", strefa).id }
end

---------------------------------------------------------------- notatniki
local function sumaSzans(n)
	local s = 0
	for _, x in n.szanse do s += x end
	return s
end
-- N z napisu „1 in N” dla skilla: szansa bazowa, w każdym notatniku ta sama (K.SKILLE.szansa). Zwykły strzał, premium i strzał za gole nie wypadają, więc go nie mają
function W.szansaSkilla(skill)
	return wpis("SKILLE", skill).szansa or 1
end
-- KLASA skilla 1–8 w tym notatniku: ile szczebli ma wspinaczka przy losowaniu i jak wielki jest finał. W notatnikach od czwartego najsłabszy skill ma 3, każdy lepszy o jeden więcej, najlepszy zwykły 6 (z trzech skilli: 5), a jedyny OMEGA 7;
-- w pierwszych trzech klasa to po prostu numer rzadkości (COMMON 1 … LEGENDARY 5). SECRET ma zawsze 8.
local NAJMNIEJ = 3
function W.klasaSkilla(notatnik, skill)
	local n, ten = wpis("NOTATNIKI", notatnik), wpis("SKILLE", skill)
	if ten.rzadkosc == "secret" then return 8 end
	local miejsce = 0 -- które jest wśród skilli tego notatnika, od najsłabszego
	for _, k in K.SKILLE do
		if k.id == ten.id then break end
		if (n.szanse[k.id] or 0) > 0 then miejsce += 1 end
	end
	return max(1, min(NAJMNIEJ + miejsce + (if ten.rzadkosc == "omega" then 1 else 0), K.RZADKOSCI[ten.rzadkosc].nr - n.start + 1, 7))
end
-- po jakich rzadkościach wspina się losowanie: lista id, tyle ich, ile wynosi klasa. Każde losowanie z tego samego notatnika zaczyna od tej samej nazwy, więc początek niczego nie zdradza; ostatnia to rzadkość skilla,
-- a u słabszych wskakuje się na nią od razu, z pominięciem kilku nazw. SECRET nie ma wspinaczki: scena udaje najpierw zwykły wynik
function W.szczebleSkilla(notatnik, skill)
	local n, ten = wpis("NOTATNIKI", notatnik), wpis("SKILLE", skill)
	if ten.rzadkosc == "secret" then return { "secret" } end
	local w = {}
	for i = 1, W.klasaSkilla(notatnik, skill) - 1 do w[i] = K.DRABINA[n.start + i - 1] end
	table.insert(w, ten.rzadkosc)
	return w
end
-- najlepszy zwykły skill tego notatnika (id): ma w losowaniu własną scenę
function W.najlepszySkill(notatnik)
	local n, naj = wpis("NOTATNIKI", notatnik), nil
	for _, k in K.SKILLE do if (n.szanse[k.id] or 0) > 0 and k.rzadkosc ~= "secret" then naj = k.id end end
	return naj
end
-- id skilla
function W.losujSkill(notatnik, los)
	local n = wpis("NOTATNIKI", notatnik)
	local x = los:NextNumber() * sumaSzans(n)
	local ostatni
	for _, s in K.SKILLE do -- stała kolejność, bo tabela szans jej nie ma
		local w = n.szanse[s.id]
		if w and w > 0 then
			x -= w
			ostatni = s.id
			if x < 0 then break end
		end
	end
	return ostatni
end
return W
