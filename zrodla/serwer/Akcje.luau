-- Wszystko, o co może poprosić klient. Każda funkcja dostaje gracza (Stan.luau), chwilę t w sekundach i argumenty, którym nie wolno ufać;
-- zwraca true, wynik albo false, "powód po angielsku" (gotowy do pokazania). Ceny, nagrody i losowania zna tylko serwer. Nic tu nie czeka.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local K = require(Crycket:WaitForChild("Katalog"))
local W = require(Crycket:WaitForChild("Wzory"))
local Stan = require(script.Parent:WaitForChild("Stan"))
local Zakupy = require(script.Parent:WaitForChild("Zakupy"))
local Akcje = {}
local min, max = math.min, math.max
local ZLE = "Bad request"
local BOHATER, KLUB = "Heroes stay with you forever", "Club pets stay with you forever" -- bohatera filmu ani zwierzaka klubowego nie da się sprzedać

local function liczba(x) -- NaN i nieskończoność przechodzą przez zwykłe porównania, więc osobno
	return type(x) == "number" and x == x and math.abs(x) ~= math.huge
end
local function wpis(grupa, id)
	return if type(id) == "string" then K.wg[grupa][id] else nil
end

-- wiadro żetonów: `naSekunde` akcji, na zapas najwyżej `zapas`
local function tempo(g, t, co, naSekunde, zapas)
	local w = g.tempo[co]
	if not w then
		w = { ile = zapas, t = t }
		g.tempo[co] = w
	end
	w.ile = min(zapas, w.ile + (t - w.t) * naSekunde)
	w.t = t
	if w.ile < 1 then return false end
	w.ile -= 1
	return true
end

---------------------------------------------------------------- bieg po strefie: ile drogi (Wzory.ladowanie) gracz mógł nabić od wejścia albo ostatniego strzału
local function dolicz(g, t) -- zamyka odcinek biegu z dotychczasową szybkością (przed zmianą butów)
	local b = g.bieg
	if t > b.od then
		b.droga += (t - b.od) * W.ladowanie(W.szybkosc(g.stan))
		b.od = t
	end
end
Zakupy.dolicz = dolicz -- kupiona przepustka też zmienia szybkość
local function nowyBieg(g, od)
	g.bieg.od, g.bieg.droga = od, 0
end
local function najwiecej(g, t) -- największe szczęście, w jakie serwer uwierzy
	dolicz(g, t)
	return W.nabite(g.stan.strefa, g.bieg.droga * K.STRZAL.zapas + W.ladowanie(W.szybkosc(g.stan)) * K.STRZAL.sekundy)
end

-- jedno kopnięcie treningowe; za szybkie przepada bez słowa. Kto trenuje, ten nie biega: czas kopnięcia nie liczy się do biegu po strefie
function Akcje.kop(g, t)
	if t < g.strzalOd or not tempo(g, t, "kop", 1.05 / K.TRENING.odstep, 6) then return false end -- 6: po zacięciu łącza kopnięcia przychodzą naraz
	dolicz(g, t)
	g.bieg.droga = max(0, g.bieg.droga - K.TRENING.odstep * W.ladowanie(W.szybkosc(g.stan)))
	Stan.trening(g)
	g.odTrafu += 1
	return true
end

---------------------------------------------------------------- akcje
local A = {}

local SKLEPY = {
	buty = { grupa = "BUTY", ma = "buty", na = "but" },
	bramki = { grupa = "BRAMKI", ma = "bramki", na = "bramka" },
	notatniki = { grupa = "NOTATNIKI" },
}
-- → { id, zalozone, monety }; lepsze buty i bramka zakładają się od razu
function A.kup(g, t, sklep, id)
	local sk = if type(sklep) == "string" then SKLEPY[sklep] else nil
	local x = sk and wpis(sk.grupa, id)
	if not x then return false, ZLE end
	local s = g.stan
	if sk.ma then
		if s[sk.ma][id] then return false, "Already owned" end
	elseif #s.notesy >= K.NOTESY then
		return false, "Too many notebooks"
	end
	if s.monety < x.cena then return false, "Not enough paws" end
	Stan.monety(g, -x.cena)
	local zalozone = false
	if sk.ma then
		s[sk.ma][id] = true
		g.zmiany[sk.ma] = true
		local teraz = K.wg[sk.grupa][s[sk.na]]
		if not teraz or x.nr > teraz.nr then -- kolejność w Katalogu, a nie szybkość: od but24 wszystkie są tak samo szybkie, a następne kopią mocniej
			dolicz(g, t)
			Stan.ustaw(g, sk.na, id)
			zalozone = true
		end
	else
		table.insert(s.notesy, id)
		g.zmiany.notesy = true
	end
	return true, { id = id, zalozone = zalozone, monety = s.monety }
end

local ZAKLADANE = { buty = { "BUTY", "buty", "but" }, bramki = { "BRAMKI", "bramki", "bramka" }, skille = { "SKILLE", "skille", "skill" } }
-- → { id }
function A.zaloz(g, t, co, id)
	local z = if type(co) == "string" then ZAKLADANE[co] else nil
	local x = z and wpis(z[1], id)
	if not x then return false, ZLE end
	if not (if co == "skille" then Stan.maSkill(g, id) else g.stan[z[2]][id]) then return false, "Not owned" end
	dolicz(g, t)
	Stan.ustaw(g, z[3], id)
	return true, { id = id }
end

-- trafiona próba przy bramce (u klienta Interfejs/Proba.luau). Klient mówi tylko „trafiłem” i czy w łapkę (true): ile kopnięć jest za to podwójnych, liczy serwer (Stan.trening),
-- a następne trafienie przyjmie dopiero po tylu kopnięciach, ile trwa najkrótsza przerwa między próbami. Trafienia się nie sumują: oszust ma najwyżej ×4, jak ten, kto trafia zawsze w łapkę
function A.traf(g, _, lapka)
	local proba = K.TRENING.proba
	if g.stan.strefa then return false, "Train in the lobby" end
	if g.odTrafu < proba.co[1] then return false, "Too fast" end
	g.odTrafu = 0
	local razy = if lapka == true then proba.razyLapka else proba.razy
	Stan.ustaw(g, "podwojne", proba.podwojne)
	Stan.ustaw(g, "podwojneRazy", razy)
	return true, { podwojne = proba.podwojne, razy = razy }
end

-- nr: miejsce na liście `notesy` → { skill, rzadkosc, szansa, nowy, rekord }
function A.otworzNotatnik(g, _, nr)
	local s = g.stan
	local id = if liczba(nr) then s.notesy[nr] else nil
	if not id then return false, "No notebook here" end
	table.remove(s.notesy, nr)
	g.zmiany.notesy = true
	local skill = g.wymusSkill or W.losujSkill(id, g.los)
	g.wymusSkill = nil
	local nowy = not s.skille[skill]
	local bylo = 1 -- największe szczęście ze zdobytych dotąd skilli; ekran wyniku pokazuje, o ile nowy jest lepszy
	for id2 in s.skille do bylo = math.max(bylo, (W.strzal(s, id2))) end
	s.skille[skill] = (s.skille[skill] or 0) + 1
	g.zmiany.skille = true
	return true, { skill = skill, rzadkosc = K.wg.SKILLE[skill].rzadkosc, szansa = W.szansaSkilla(skill), nowy = nowy, rekord = if nowy and K.wg.SKILLE[skill].szczescie > bylo then bylo else nil, plus = W.plus(s, skill), notatnik = id }
end

-- wejście na pas (id) albo zejście na plac (nil) → { strefa, wymagana, sila }. Pasy leżą jeden za drugim, więc przy granicy przychodzi to nieraz
-- kilka razy na sekundę. Każda zmiana pasa zaczyna szczęście od zera; powtórzenie tego samego pasa niczego nie zmienia
function A.strefa(g, t, id)
	local x = wpis("STREFY", id)
	if id ~= nil and id ~= false and not x then return false, ZLE end
	local nowa = if x then x.id else false
	if nowa ~= g.stan.strefa then
		nowyBieg(g, max(t, g.strzalOd))
		g.dogrywka = nil
		Stan.ustaw(g, "strefa", nowa)
		if g.stan.podwojne > 0 then Stan.ustaw(g, "podwojne", 0) end -- podwójne kopnięcia są tylko na placu
	end
	return true, { strefa = g.stan.strefa, wymagana = if x then x.sila else nil, sila = W.silaRazem(g.stan) }
end

-- gol: licznik i zwierzak z kapsuły dopisane do wyniku strzału `w`; jedna droga dla zwykłego gola i dla wystukanego.
-- Kto dobił do goli następnej nagrody (K.NAGRODY), a jeszcze jej nie ma, dostaje ją, zaległe po jednej na gol: bohater wychodzi z kapsuły zamiast losowania, a strzał za gole przychodzi obok zwykłego zwierzaka (w.nagroda = id strzału)
local function gol(g, w)
	local s = g.stan
	w.gol = true
	Stan.ustaw(g, "gole", s.gole + 1)
	local n = W.nagroda(s)
	local z = g.wymusPet or (if n and n.bohater then n else nil) or W.losujZwierzaka(s.strefa, w.szczescie, g.los, s.najlepszy)
	g.wymusPet = nil
	if n and not n.bohater then
		s.skille[n.id] = 1
		g.zmiany.skille = true
		w.nagroda = n.id
	end
	if s.skill ~= "zwykly" and not s.poznane.popis then -- zobaczył swój skill: ostatni krok samouczka
		s.poznane.popis = true
		g.zmiany.poznane = true
	end
	if n and z.id == n.id and n.id == K.SAMOUCZEK.przewodnik then -- raz w życiu, bo bohater przychodzi raz; także po SKIP
		w.prezent = K.SAMOUCZEK.prezent
		Stan.monety(g, w.prezent)
	end
	local nowy = not s.odkryte[z.id]
	local p, gdzie, sprzedany = Stan.dodajZwierzaka(g, z.id, z.wariant, z.rozmiar)
	w.pet = table.clone(p)
	w.pet.szansa, w.pet.nowy, w.pet.gdzie, w.pet.strefa = W.szansa(p.id, p.wariant, p.rozmiar), nowy, gdzie, s.strefa -- strefa: skin kapsuły, z której wyskakuje sekretny albo bohater
	w.sprzedany = sprzedany
end
-- nabite: szczęście z biegu (bez skilla) → { gol, sila, wymagana, szczescie = nabite × skill, nabite, pet = { uid, id, wariant, rozmiar, dochod, szansa, nowy, gdzie } | nil, sprzedany | nil,
-- nagroda = id strzału za gole | nil, prezent = monety od Two | nil, tap = { potrzeba, okno } | nil: brakło mało siły, gola można jeszcze wystukać (A.tap) }
function A.strzal(g, t, nabite)
	local s = g.stan
	if not liczba(nabite) then return false, ZLE end
	if not s.strefa then return false, "Enter a zone first" end
	if t < g.strzalOd then return false, "Too fast" end
	g.pilka = true
	nabite = max(1, min(nabite, najwiecej(g, t)))
	if nabite - 1 < K.STRZAL.minimum * (K.wg.STREFY[s.strefa].maks - 1) - 1e-6 then return false, "Run with the ball first" end -- stanie w miejscu i samo E niczego nie daje; bieg liczy się dalej
	g.strzalOd = t + K.STRZAL.odstep
	nowyBieg(g, g.strzalOd)
	local w = {
		gol = W.czyGol(s, s.strefa), sila = W.silaRazem(s), wymagana = K.wg.STREFY[s.strefa].sila,
		szczescie = nabite * W.mnoznikSzczescia(s), nabite = nabite,
	}
	g.dogrywka = nil
	if w.gol then
		gol(g, w)
	else
		local potrzeba = W.tap(w.sila, w.wymagana)
		if potrzeba then
			g.dogrywka = { t = t, w = table.clone(w), potrzeba = potrzeba }
			w.tap = { potrzeba = potrzeba, okno = K.STRZAL.tap.okno }
		end
	end
	return true, w
end
-- ile: stuknięcia z siłowania po strzale, któremu brakło mało siły → ten sam wynik co po strzale, już z golem. Klient może skłamać co do liczby, ale dogrywkę dostaje tylko od serwera,
-- raz na strzał i najwyżej za tap.ile brakującej siły; szczęście jest to z chwili strzału. Zła liczba też zużywa dogrywkę
function A.tap(g, t, ile)
	local d, x = g.dogrywka, K.STRZAL.tap
	if not liczba(ile) or ile < 0 or ile % 1 ~= 0 then return false, ZLE end
	if not d then return false, "No shot to save" end
	g.dogrywka = nil
	local minelo = t - d.t
	if minelo > x.czeka then return false, "Too late" end
	if ile < d.potrzeba then return false, "Not enough taps" end
	if ile > min(minelo, x.okno + 1) * x.naSekunde then return false, "Too fast" end -- + 1: ostatnie stuknięcia w klatce, w której zamyka się okno
	gol(g, d.w)
	return true, d.w
end

local Z = {}
function Z.wstaw(g, gdzie, i)
	if gdzie == "zagroda" then return false, "Already in the pen" end
	if #g.stan.zagroda >= g.stan.miejsca then return true, { zamiast = Stan.zamien(g, i).uid } end
	Stan.przenies(g, gdzie, i, "zagroda")
	return true, {}
end
function Z.zdejmij(g, gdzie, i)
	if gdzie == "plecak" then return false, "Already in your bag" end
	if #g.stan.plecak >= K.PLECAK then return false, "Your bag is full" end
	Stan.przenies(g, gdzie, i, "plecak")
	return true, {}
end
function Z.sprzedaj(g, gdzie, i)
	local id = g.stan[gdzie][i].id
	if not W.naSprzedaz(id) then return false, if K.wg.PETY[id].klub then KLUB else BOHATER end
	return true, { monety = Stan.sprzedaj(g, gdzie, i) }
end
-- uid: numer zwierzaka, a dla "wiele" lista numerów z plecaka
-- → { dochod }, przy sprzedaży też { monety = ile dostał }, przy wielu { ile = sztuk }, przy łączeniu { ile = połączeń, pet = najlepszy z nowych }, po powiększeniu { miejsca }, przy wstawieniu do pełnej zagrody { zamiast = kto z niej wyszedł }
function A.zagroda(g, _, co, uid)
	local w = {}
	if co == "najlepsze" then
		Stan.najlepsze(g)
	elseif co == "wiele" then
		if type(uid) ~= "table" or #uid < 1 or #uid > K.PLECAK + 1 then return false, ZLE end -- + 1: sam chroniony zwierzak może stać ponad limit
		local chce = {}
		for i = 1, #uid do
			if not liczba(uid[i]) then return false, ZLE end
			chce[uid[i]] = true
		end
		w.ile, w.monety = Stan.sprzedajWiele(g, chce)
		if w.ile == 0 then
			for _, p in g.stan.plecak do if chce[p.uid] then return false, if K.wg.PETY[p.id].klub then KLUB else BOHATER end end -- zaznaczeni byli sami tacy, których się nie sprzedaje
			return false, "Not owned"
		end
	elseif co == "polacz" then -- uid: jedna para; bez numeru: wszystkie
		local ile, p = 0, nil
		if uid == nil then
			ile, p = Stan.polaczWszystkie(g)
		elseif liczba(uid) then
			if not Stan.gdzie(g, uid) then return false, "Not owned" end
			p = Stan.polacz(g, uid)
			ile = if p then 1 else 0
		else
			return false, ZLE
		end
		if not p then return false, "You need two of the same pet" end
		Stan.dopelnij(g)
		w.ile, w.pet = ile, p
	elseif co == "powieksz" then
		local cena = W.cenaMiejsca(g.stan.miejsca)
		if not cena then return false, "Your pen is already max size" end
		if g.stan.monety < cena then return false, "Not enough paws" end
		Stan.monety(g, -cena)
		Stan.powieksz(g)
		w.miejsca = g.stan.miejsca
	else
		local f = if type(co) == "string" then Z[co] else nil
		if not f or not liczba(uid) then return false, ZLE end
		local gdzie, i = Stan.gdzie(g, uid)
		if not gdzie then return false, "Not owned" end
		local ok
		ok, w = f(g, gdzie, i)
		if not ok then return false, w end
	end
	w.dochod = g.stan.dochod
	return true, w
end

-- sklep za Robux: "otworz", ile · "kup", id · "grupa" (darmowa nagroda) · "proba", id (tylko w Studio)
function A.kule(g, t, co, x)
	return Zakupy.akcja(g, t, co, x)
end

-- samouczek: "pomin" (SKIP w dymku) albo id tego, co gracz właśnie zobaczył (K.SAMOUCZEK.poznane) → { krok }. Kroki przesuwa sam serwer (Stan.samouczek), a prezent od Two przychodzi z golem (gol), więc nie ma tu czego oszukiwać
function A.samouczek(g, _, co)
	local s = g.stan
	if co == "pomin" then
		if s.samouczek > 0 then
			g.pominiety = s.samouczek -- dla Pomiar.luau
			Stan.ustaw(g, "samouczek", 0)
		end
	elseif type(co) == "string" and table.find(K.SAMOUCZEK.poznane, co) then
		if not s.poznane[co] then
			s.poznane[co] = true
			g.zmiany.poznane = true
		end
	else
		return false, ZLE
	end
	return true, { krok = s.samouczek }
end

-- muzyka w tle: true albo false. Gra ją klient, serwer pamięta tylko wybór, żeby po ponownym wejściu było tak, jak gracz zostawił
function A.muzyka(g, _, tak)
	if type(tak) ~= "boolean" then return false, ZLE end
	if g.stan.muzyka ~= tak then Stan.ustaw(g, "muzyka", tak) end
	return true, { muzyka = tak }
end

-- cały stan jeszcze raz, gdyby klient go zgubił
function A.stan(g)
	return true, g.stan
end

---------------------------------------------------------------- panel admina i próby: tylko w Studio i dla właściciela gry (g.proby, ustawia Siec.luau)
-- { reset = true, samouczek = true, monety, sila, poziom, gole, miejsca, wszystko = "skille" | "buty" | "bramki", skill = id, oddajSkill = id, notatnik = id, pet = { id, wariant, rozmiar }, ile, wymusPet = { … }, wymusSkill = id, czas = s, tempo = true }
-- pet: dodaje zwierzaka (ile razy); wymusPet / wymusSkill: następny gol / notatnik da właśnie to; czas: przewija monety i bieg; tempo: zdejmuje przerwy
-- oddajSkill: strzał za gole wraca na listę nagród, więc jego gol i scenę da się obejrzeć jeszcze raz
-- samouczek: od nowa, jak u nowego gracza; monety, zwierzaki i strzały za gole zostają, a bramki, buty, notatniki i skille z notatników znikają, bo samouczek uczy je zdobyć (oddaje je GET ALL)
function A.proba(g, t, x)
	if type(x) ~= "table" then return false, ZLE end
	if x.samouczek then
		local two = K.SAMOUCZEK.przewodnik
		for _, pole in { "zagroda", "plecak" } do
			for i = #g.stan[pole], 1, -1 do if g.stan[pole][i].id == two then Stan.przenies(g, pole, i) end end
		end
		g.stan.odkryte[two] = nil -- przyjdzie jak pierwszy raz
		g.zmiany.odkryte = true
		dolicz(g, t)
		for pole, w in { but = false, skill = "zwykly", bramka = K.BRAMKI[1].id, podwojne = 0, samouczek = 1, poznane = {} } do Stan.ustaw(g, pole, w) end
		for pole in { buty = true, notesy = true, bramki = true } do
			table.clear(g.stan[pole])
			g.zmiany[pole] = true
		end
		g.stan.bramki[K.BRAMKI[1].id] = true
		for _, sk in K.SKILLE do if not sk.gole then g.stan.skille[sk.id] = nil end end
		g.zmiany.skille = true
		g.wymusPet = nil
		x = table.clone(x)
		x.sila, x.poziom, x.gole = x.sila or 0, x.poziom or 1, x.gole or 0
	end
	if x.reset or x.samouczek then
		g.dogrywka, g.pilka = nil, false
		g.lejek = nil -- próby nie psują pomiaru nowych graczy
	end
	if x.reset then
		table.clear(g.obiecane)
		g.grupaCzeka = false -- nagrodę za grupę można po resecie odebrać jeszcze raz
		local czysty = Stan.nowy(g.los)
		czysty.stan.nrZagrody, czysty.stan.strefa = g.stan.nrZagrody, g.stan.strefa
		for _, pole in { "kule", "przepustki", "losoweWolno", "losoweZakaz", "muzyka" } do czysty.stan[pole] = g.stan[pole] end -- kupionego za Robux reset nie zabiera, a wyboru muzyki nie zmienia
		for pole, w in czysty.stan do Stan.ustaw(g, pole, w) end
	end
	for _, pole in { "monety", "sila", "poziom", "gole" } do
		if liczba(x[pole]) and x[pole] >= 0 then Stan.ustaw(g, pole, math.floor(min(x[pole], if pole == "poziom" then 10000 elseif pole == "sila" then Stan.NAJWIECEJ_SILY else Stan.NAJWIECEJ))) end
	end
	if x.poziom then
		Stan.ustaw(g, "poziom", max(1, g.stan.poziom))
		Stan.ustaw(g, "xp", 0)
		Stan.ustaw(g, "xpMax", W.xpMax(g.stan.poziom))
	end
	if liczba(x.miejsca) then
		Stan.ustaw(g, "miejsca", math.clamp(math.floor(x.miejsca), K.MIEJSCA, K.MIEJSCA_MAKS))
		if #g.stan.zagroda > g.stan.miejsca then Stan.najlepsze(g) end -- nadmiar do plecaka
		Stan.przelicz(g)
	end
	if x.wszystko == "skille" then
		for _, s in K.SKILLE do if not s.zawsze and not s.premium then g.stan.skille[s.id] = g.stan.skille[s.id] or 1 end end
		g.zmiany.skille = true
	elseif x.wszystko == "buty" or x.wszystko == "bramki" then -- wszystkie, a najlepsze od razu założone
		local z = ZAKLADANE[x.wszystko]
		local lista = K[z[1]]
		for _, r in lista do g.stan[z[2]][r.id] = true end
		g.zmiany[z[2]] = true
		dolicz(g, t)
		Stan.ustaw(g, z[3], lista[#lista].id)
	end
	local skill = wpis("SKILLE", x.skill)
	if skill then
		if skill.premium then
			Zakupy.ustaw(g, skill.id, true) -- strzał premium to przepustka, a nie wpis w `skille`
		else
			g.stan.skille[skill.id] = if skill.gole then 1 else (g.stan.skille[skill.id] or 0) + 1
			g.zmiany.skille = true
		end
		Stan.ustaw(g, "skill", skill.id)
	end
	local oddaj = wpis("SKILLE", x.oddajSkill)
	if oddaj and oddaj.gole then
		g.stan.skille[oddaj.id] = nil
		g.zmiany.skille = true
		Stan.pilnujSkilla(g)
	end
	if wpis("NOTATNIKI", x.notatnik) then
		table.insert(g.stan.notesy, x.notatnik)
		g.zmiany.notesy = true
	end
	local function zwierzak(p)
		if type(p) ~= "table" or not wpis("PETY", p.id or p[1]) then return nil end
		local w, r = wpis("WARIANTY", p.wariant or p[2]), wpis("ROZMIARY", p.rozmiar or p[3])
		return { id = p.id or p[1], wariant = if w then w.id else "zwykly", rozmiar = if r then r.id else "normal" }
	end
	local p = zwierzak(x.pet)
	for _ = 1, if p then min(200, if liczba(x.ile) then x.ile else 1) else 0 do Stan.dodajZwierzaka(g, p.id, p.wariant, p.rozmiar) end
	g.wymusPet = zwierzak(x.wymusPet) or g.wymusPet
	local wymus = wpis("SKILLE", x.wymusSkill)
	if wymus and not wymus.premium and not wymus.gole then g.wymusSkill = wymus.id end -- z notatnika nie wypada ani kupiony, ani ten za gole
	if liczba(x.czas) and x.czas > 0 then
		Stan.plyn(g, x.czas)
		g.bieg.droga += x.czas * W.ladowanie(W.szybkosc(g.stan))
	end
	if x.tempo then
		g.strzalOd = t
		table.clear(g.tempo)
	end
	return true, g.stan
end

-- jedno wejście dla sieci
function Akcje.wykonaj(g, t, nazwa, ...)
	local f = if type(nazwa) == "string" then A[nazwa] else nil
	if not f or (nazwa == "proba" and not g.proby) then return false, "Unknown action" end
	-- przejścia między pasami mają własny, luźniejszy limit: bieganie przez granicę nie blokuje zakupów ani strzału
	if not (if nazwa == "strefa" then tempo(g, t, "strefa", 10, 20) else tempo(g, t, "akcja", 5, 10)) then return false, "Too fast" end
	return f(g, t, ...)
end
return Akcje
