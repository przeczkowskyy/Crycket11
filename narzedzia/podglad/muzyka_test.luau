-- Test muzyki w tle (zrodla/klient/Muzyka.luau) na udawanych odtwarzaczach i udawanym zegarze miksera: pętla bez dziury przez wiele obrotów, także przy klatkach, które się zacinają,
-- przejście plac ↔ boisko, ściszenie pod strzał, pokaz ze sklepu, wyłączanie i zapis, puste numery, nieudane wczytanie, najwyżej dwa utwory w pamięci, takt dla klaskania.
-- Na końcu prawdziwe wiersze z init.client.luau na prawdziwych oknach: kiedy muzyka milknie, a kiedy nie, i nuta z klawiszem M. Kończy się napisem TEST OK.
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/muzyka_test.luau <folder poza repo>
local ZAKLADKA = 1.5 -- tyle początku pętli leży w pliku za jej końcem (swiat/muzyka_gry/miks.py)
local GL = 0.30 -- GLOSNOSC z Muzyka.luau
local ile = 0
local function spr(war, opis)
	ile += 1
	if not war then error("ŹLE: " .. opis, 2) end
end
local function blisko(a, b, o, opis) spr(math.abs(a - b) <= o, ("%s: jest %.4f, ma być %.4f ± %.4f"):format(opis, a, b, o)) end
math.randomseed(7)

-- o: wczytuje (ile sekund, domyślnie 0,5; math.huge: nigdy), numery, trzeci (dodatkowy utwór krainy), spoznienie (pierwszy start o tyle za późno), grupa (gra stoi na grupie)
local function swiat(o)
	local w = { gracze = {}, mikser = 50.123, najwiecej = 0, stworzone = 0, spoznienie = o.spoznienie or 0 }
	local DL = {} -- numer → pętla
	local function odtwarzacz()
		local d = { Volume = 1, Asset = "", poz = 0, PlaybackSpeed = 1 }
		local x = { d = d }
		local function pozycja(t) return math.min(DL[d.Asset] + ZAKLADKA, if d.start and t > d.start then d.poz + (t - d.start) else d.poz) end
		d.pozycja = pozycja
		w.stworzone += 1
		return setmetatable(x, {
			__index = function(_, k)
				if k == "IsReady" then return w.mikser >= d.gotowy end
				if k == "IsPlaying" then return d.start ~= nil and pozycja(w.mikser) < DL[d.Asset] + ZAKLADKA end
				if k == "TimePosition" then return math.max(d.poz, math.floor(pozycja(w.mikser - (w.odczyt or 0.012)) * 94) / 94) end -- odczyt idzie skokami i trochę z tyłu, jak w grze
				if k == "Play" then return function(_, kiedy)
					spr(d.Volume == 0, "odtwarzacz rusza po cichu, bez trzasku")
					spr(w.mikser >= d.gotowy, "nikt nie włącza niewczytanego nagrania")
					d.start = math.max(kiedy, w.mikser + 0.16) + w.spoznienie
					w.spoznienie = 0
				end end
				if k == "Stop" then return function() d.poz, d.start = pozycja(w.mikser), nil end end
				if k == "Destroy" then return function()
					spr(d.start == nil, "usuwany odtwarzacz już nie gra")
					table.remove(w.gracze, table.find(w.gracze, x))
				end end
				return d[k]
			end,
			__newindex = function(_, k, v)
				if k == "TimePosition" then
					spr(d.start == nil, "nikt nie przewija grającego odtwarzacza")
					d.poz = v
				elseif k == "Asset" then d.Asset, d.gotowy = v, w.mikser + (o.wczytuje or 0.5)
				elseif k == "Parent" then
					table.insert(w.gracze, x)
					w.najwiecej = math.max(w.najwiecej, #w.gracze)
				else d[k] = v end
			end,
		})
	end
	local Instance = { new = function(klasa) return if klasa == "AudioPlayer" then odtwarzacz() else { klasa = klasa } end }
	local SERWIS = { GetMixerTime = function() return w.mikser end, FindFirstChild = function(_, n) return if n == "OgranicznikGry" then { Name = n } else nil end }
	local game = { GetService = function(_, n) spr(n == "SoundService", "tylko dźwięk") return SERWIS end, CreatorType = if o.grupa then "CreatorType.Group" else nil }
	local M = (function()
--@plik zrodla/klient/Muzyka.luau
	end)()
	for n in M.NUMERY do M.NUMERY[n] = "" end -- prawdziwe numery po wgraniu nie mają tu znaczenia
	for n, x in o.numery or { plac = "p", boisko = "b" } do M.NUMERY[n] = x end
	if o.trzeci then M.UTWORY[o.trzeci] = { petla = 90, taktow = 45 } end
	for n, x in M.UTWORY do DL[M.NUMERY[n] or "?"] = x.petla end
	DL[""] = nil
	w.M, w.DL = M, DL
	function w.slychac(numer) -- → głośność, miejsce w pętli najgłośniejszego odtwarzacza, największa różnica miejsc w pliku między grającymi naraz
		local suma, naj, miejsce, roznica = 0, 0, nil, 0
		for _, x in w.gracze do
			local d = x.d
			if d.Asset ~= numer or not d.start or w.mikser <= d.start or d.Volume < 0.0001 or not x.IsPlaying then continue end
			local p = d.pozycja(w.mikser) % DL[numer]
			suma += d.Volume
			if miejsce then
				local r = math.abs(p - miejsce)
				roznica = math.max(roznica, math.min(r, DL[numer] - r))
			end
			if d.Volume > naj then naj, miejsce = d.Volume, p end
		end
		return suma, miejsce, roznica
	end
	function w.klatka(gdzie, cicho, dt) -- zegary idą naprzód, potem gra woła muzykę; słuchamy także między klatkami, bo starty nie pilnują klatek
		dt = dt or 1 / 60
		for i = 1, 4 do
			w.mikser += dt / 4
			if i < 4 and w.sluchacz then w.sluchacz() end
		end
		czas(dt)
		M.klatka(gdzie, cicho)
		if w.sluchacz then w.sluchacz() end
	end
	function w.graj(sek, gdzie, cicho, co)
		local t = 0
		while t < sek - 1e-6 do
			w.klatka(gdzie, cicho)
			t += 1 / 60
			if co then co(t) end
		end
	end
	function w.przerwa(sek) -- klatek nie ma (telefon w kieszeni), dźwięk idzie dalej
		w.mikser += sek
		czas(sek)
	end
	return w, M
end
local function ucho(w, numer, dol, gora) -- od tej chwili muzyka ma grać bez przerwy, równo i bez przeskoku
	local faza
	w.sluchacz = function()
		local v, p, r = w.slychac(numer)
		spr(v >= dol and v <= gora, ("głośność %.4f poza %.4f–%.4f w %.2f s zegara miksera"):format(v, dol, gora, w.mikser))
		spr(r < 0.001, ("dwa odtwarzacze rozjechane o %.4f s"):format(r))
		local f = (p - w.mikser) % w.DL[numer]
		faza = faza or f
		local d = math.abs(f - faza)
		spr(math.min(d, w.DL[numer] - d) < 0.001, ("muzyka przeskoczyła o %.4f s"):format(d))
	end
end

-- zanim przyjdzie stan gracza, nic się nie wczytuje
do
	local w, M = swiat({})
	w.graj(2, "plac")
	spr(w.stworzone == 0, "przed stanem gracza nic się nie wczytuje")
	M.wlacz(false)
	w.graj(5, "plac")
	w.graj(5, "trawa")
	spr(w.stworzone == 0, "przy wyłączonej muzyce nic się nie wczytuje")
	spr(M.takt(w.mikser) == nil, "bez muzyki nie ma taktu")
end

-- start na placu, pięć obrotów pętli bez dziury
do
	local w, M = swiat({ wczytuje = 2 })
	M.wlacz(true)
	local od, pierwsze, poprz, skok
	skok, poprz = 0, 0
	w.sluchacz = function()
		local v, p = w.slychac("p")
		skok, poprz = math.max(skok, math.abs(v - poprz)), v
		if v > 0.001 and not od then od, pierwsze = w.mikser, p end
	end
	w.graj(4.5, "plac")
	spr(w.stworzone == 2 and #w.gracze == 2, "na placu wczytuje się tylko jego utwór")
	local takt = w.DL.p / 48
	blisko(pierwsze, w.DL.p - takt, 0.1, "pierwsze słychać ostatni takt pętli, czyli rozbieg do początku")
	spr(skok < 0.02, ("wejście bez trzasku, największy skok %.4f"):format(skok))
	blisko((w.slychac("p")), GL, 0.001, "pełna głośność po wejściu")
	ucho(w, "p", GL * 0.995, GL * 1.005)
	w.graj(5 * w.DL.p, "plac")
	spr(#w.gracze == 2, "pętla nie tworzy nowych odtwarzaczy")
	print(("plac: 5 pętli po %.3f s bez dziury"):format(w.DL.p))
end

-- to samo na boisku przy nierównych klatkach (od 144 do 8 na sekundę i zacięcia do 0,4 s)
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(4, "trawa")
	ucho(w, "b", GL * 0.995, GL * 1.005)
	local t, zaciec = 0, 0
	while t < 6 * w.DL.b do
		local dt = if math.random() < 0.01 then 0.15 + 0.25 * math.random() else 1 / math.random(20, 144)
		if dt > 0.15 then zaciec += 1 end
		w.klatka("trawa", false, dt)
		t += dt
	end
	print(("boisko: 6 pętli po %.3f s bez dziury, zacięć klatek %d"):format(w.DL.b, zaciec))
	-- zacięcie dokładnie na szwie: ani jedna klatka nie trafia w pierwsze 0,9 s nowej pętli
	for _, dlugo in { 0.5, 0.9 } do
		local _, p = w.slychac("b")
		w.graj(w.DL.b - p - 0.3, "trawa")
		w.przerwa(0.3 + dlugo)
		w.graj(5, "trawa")
	end
end

-- plac → boisko → plac: jedna sekunda, bez dziury w środku, powrót od początku czwórki taktów, na której utwór ucichł
do
	local w, M = swiat({ wczytuje = 1.5 })
	M.wlacz(true)
	w.graj(30, "plac")
	local _, przed = w.slychac("p")
	local od, do_, najcichsza, przyWejsciu = nil, nil, 9, nil
	w.sluchacz = function()
		local a, b = w.slychac("p"), w.slychac("b")
		najcichsza = math.min(najcichsza, math.sqrt(a * a + b * b))
		if b > 0.0005 and not od then od, przyWejsciu = w.mikser, select(2, w.slychac("b")) end
		if od and not do_ and a < 0.0005 then do_ = w.mikser end
	end
	w.graj(8, "trawa")
	w.sluchacz = nil
	blisko(do_ - od, 1, 0.06, "przejście trwa sekundę")
	spr(najcichsza > GL * 0.93, ("w połowie przejścia głośność nie zapada się: %.3f"):format(najcichsza))
	blisko(przyWejsciu, w.DL.b - w.DL.b / 56, 0.1, "boisko wchodzi swoim rozbiegiem „A D E”")
	blisko((w.slychac("b")), GL, 0.001, "boisko w pełni")
	spr(w.slychac("p") == 0, "plac ucichł")
	spr(#w.gracze == 4, "oba utwory zostają w pamięci")
	local wroci
	w.sluchacz = function() if not wroci and w.slychac("p") > 0.0005 then wroci = select(2, w.slychac("p")) end end
	w.graj(3, "plac")
	w.sluchacz = nil
	local cz = w.DL.p / 12
	local koniec = przed + 1.5 + 0.45 + 0.5 + 1 -- wczytywanie, rozruch i samo przejście grały jeszcze plac
	blisko((wroci + cz / 4) % cz, 0, 0.1, "powrót takt przed początkiem czwórki")
	spr(math.floor(koniec / cz) == math.floor((wroci + cz / 4 + 0.01) / cz), "powrót do tej samej czwórki")
	spr(w.stworzone == 4, "drugi raz nic się nie wczytuje")
	-- kto kręci się na granicy, nie słyszy przeskoków
	for _ = 1, 12 do
		w.graj(0.35, "trawa")
		w.graj(0.35, "plac")
	end
	w.graj(2, "plac")
	blisko((w.slychac("p")), GL, 0.001, "po kręceniu się na granicy gra plac")
	spr(w.slychac("b") == 0, "i tylko on")
end

-- strzał: 0,3 s w dół do 5%, 1,2 s z powrotem, w tym czasie utwór idzie dalej
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(5, "trawa")
	local t0, _, p0 = w.mikser, w.slychac("b")
	local poprz, w03 = GL, nil
	w.graj(0.3, "trawa", true, function(t)
		local v = w.slychac("b")
		spr(v <= poprz + 1e-6, "ściszanie bez falowania")
		poprz = v
	end)
	w.graj(1 / 30, "trawa", true)
	w03 = w.slychac("b")
	blisko(w03, GL * 0.05, 0.0006, "po 0,3 s prawie cisza")
	w.graj(6, "trawa", true)
	blisko((w.slychac("b")), GL * 0.05, 0.0006, "przez całą scenę")
	poprz = w03
	local polowa
	w.graj(1.2, "trawa", false, function(t)
		local v = w.slychac("b")
		spr(v >= poprz - 1e-6 and v - poprz < 0.01, "powrót łagodny")
		poprz = v
		if t < 0.6 then polowa = v end
	end)
	w.graj(1 / 30, "trawa")
	blisko(polowa, GL * 0.525, 0.012, "w połowie powrotu połowa głośności")
	blisko((w.slychac("b")), GL, 0.001, "po 1,2 s znów w pełni")
	local _, p1 = w.slychac("b")
	blisko((p1 - p0 - (w.mikser - t0)) % w.DL.b, 0, 0.002, "utwór nie stracił rytmu")
	-- szew w czasie sceny też jest bez dziury
	w.graj(w.DL.b - p1 - 1, "trawa")
	w.graj(0.4, "trawa", true)
	ucho(w, "b", GL * 0.05 * 0.98, GL * 0.05 * 1.02)
	w.graj(4, "trawa", true)
end

-- WATCH ze sklepu: pasy, boisko w ciszy, chwila po scenie, znów pasy i plac. Utwór boiska w ogóle się nie wczytuje
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(10, "plac")
	w.graj(1, nil)
	w.graj(12, nil, true)
	w.graj(9, "trawa", true)
	w.graj(0.2, "trawa")
	w.graj(1.2, nil)
	w.graj(3, "plac")
	spr(w.stworzone == 2, "pokaz ze sklepu nie wczytuje muzyki boiska")
	blisko((w.slychac("p")), GL, 0.001, "po pokazie znów plac")
end

-- wyłączenie, zapis i włączenie
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(8, "plac")
	local wyslane = {}
	local function zapisz(tak) table.insert(wyslane, { tak, w.mikser }) return true end
	local kiedy = w.mikser
	spr(M.przelacz(zapisz) == false, "pierwsze naciśnięcie wyłącza")
	w.graj(0.3, "plac")
	spr(w.slychac("p") == 0, "cisza po ćwierć sekundy")
	w.graj(2, "plac")
	spr(#wyslane == 1 and wyslane[1][1] == false, "do serwera idzie jeden wybór")
	blisko(wyslane[1][2] - kiedy, 0.4, 0.05, "i to po chwili")
	for _, x in w.gracze do spr(not x.IsPlaying, "wyłączona muzyka naprawdę stoi") end
	spr(#w.gracze == 2, "przez chwilę zostaje w pamięci")
	spr(M.przelacz(zapisz) == true, "drugie włącza")
	w.graj(2.5, "plac")
	blisko((w.slychac("p")), GL, 0.001, "i znów gra")
	spr(w.stworzone == 2, "bez ponownego wczytywania")
	spr(#wyslane == 2 and wyslane[2][1] == true, "drugi wybór też zapisany")
	for _ = 1, 7 do -- dziecko stuka w nutę
		M.przelacz(zapisz)
		w.graj(0.1, "plac")
	end
	w.graj(2, "plac")
	spr(#wyslane == 3 and wyslane[3][1] == false, "siedem szybkich naciśnięć to jeden zapis: wyłączona")
	w.graj(25, "plac")
	spr(#w.gracze == 0, "wyłączona na dłużej nie zajmuje pamięci")
	local prob = 0
	M.przelacz(function() prob += 1 return false end)
	w.graj(12, "plac")
	spr(prob == 3, "serwer nie przyjął: trzy próby, jest " .. prob)
	blisko((w.slychac("p")), GL, 0.001, "ale u gracza gra od razu")
	spr(w.stworzone == 4, "po długiej przerwie wczytuje się jeszcze raz")
	prob = 0
	M.przelacz(function() prob += 1 return false end)
	w.graj(1, "plac")
	M.przelacz(function() return true end)
	w.graj(8, "plac")
	spr(prob == 1, "nowszy wybór przerywa stare próby")
end

-- puste numery i nieudane wczytanie: cisza, żadnych błędów
do
	local w, M = swiat({ numery = {} })
	M.wlacz(true)
	w.graj(3, "plac")
	w.graj(3, "trawa", true)
	spr(w.stworzone == 0 and M.takt(w.mikser) == nil, "pusty numer: nic się nie tworzy")
	w, M = swiat({ numery = {}, grupa = true })
	M.wlacz(true)
	w.graj(1, "plac")
	spr(w.stworzone == 0, "to samo, gdy gra stoi na grupie")
	w, M = swiat({ numery = { plac = "p" } })
	M.wlacz(true)
	w.graj(5, "plac")
	w.graj(2, "trawa")
	spr(w.slychac("p") == 0 and w.stworzone == 2, "bez utworu boiska na boisku cisza, nie plac")
	w.graj(3, "plac")
	blisko((w.slychac("p")), GL, 0.001, "a na placu znów muzyka")
	w, M = swiat({ numery = { boisko = "b" } })
	M.wlacz(true)
	w.graj(5, "plac")
	spr(w.stworzone == 0, "bez utworu placu na placu cisza, nie boisko")
	w, M = swiat({ wczytuje = math.huge })
	M.wlacz(true)
	w.graj(20, "plac")
	w.graj(20, "trawa", true)
	w.graj(5, "trawa")
	spr(w.slychac("p") == 0 and w.slychac("b") == 0 and M.takt(w.mikser) == nil, "nagranie, które się nie wczytało, to cisza")
end

-- plac wczytany, boisko nie: plac gra jeszcze sześć sekund i cichnie
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(5, "plac")
	local ok = w.klatka
	w.graj(0.55, "trawa")
	for _, x in w.gracze do if x.d.Asset == "b" then x.d.gotowy = math.huge end end
	w.graj(4.5, "trawa")
	blisko((w.slychac("p")), GL, 0.001, "boisko się wczytuje, plac gra dalej")
	w.graj(2.5, "trawa")
	spr(w.slychac("p") == 0, "ale nie bez końca")
end

-- trzeci utwór (etap 2): w pamięci nigdy nie ma więcej niż dwóch, a kto tylko przebiega przez krainę, nie wczytuje jej utworu
do
	local w, M = swiat({ numery = { plac = "p", boisko = "b", ocean = "o" }, trzeci = "ocean" })
	M.wlacz(true)
	w.graj(5, "plac")
	w.graj(5, "trawa")
	w.graj(0.3, "ocean")
	w.graj(3, "trawa")
	spr(w.stworzone == 4, "przebiegnięcie przez krainę nic nie wczytuje")
	w.graj(5, "ocean")
	blisko((w.slychac("o")), GL, 0.001, "kraina ze swoim utworem gra swój")
	spr(w.stworzone == 6, "wczytał się trzeci")
	for _ = 1, 6 do
		w.graj(1.1, "trawa")
		w.graj(0.8, "plac")
		w.graj(1.3, "ocean")
	end
	w.graj(4, "pustynia")
	blisko((w.slychac("b")), GL, 0.001, "kraina bez swojego utworu gra boisko")
	spr(w.najwiecej == 4, "naraz najwyżej dwa utwory, czyli cztery odtwarzacze; było " .. w.najwiecej)
end

-- drugi odtwarzacz wypadł z pamięci telefonu tuż przed szwem: nikt go nie włącza, a gdy wczyta się znowu, muzyka wraca
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(5, "trawa")
	local _, p = w.slychac("b")
	w.graj(w.DL.b - p - 5, "trawa")
	for _, x in w.gracze do if not x.d.start then x.d.gotowy = w.mikser + 9 end end
	w.graj(16, "trawa")
	blisko((w.slychac("b")), GL, 0.001, "wczytał się znowu i gra")
end

-- telefon w kieszeni: po powrocie muzyka wraca sama
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(5, "trawa")
	for _, dlugo in { 3, 40, 101.9, 300, 3600 } do
		w.przerwa(dlugo)
		w.graj(3.2, "trawa")
		blisko((w.slychac("b")), GL, 0.001, "po przerwie " .. dlugo .. " s")
		ucho(w, "b", GL * 0.995, GL * 1.005)
		w.graj(110, "trawa")
		w.sluchacz = nil
	end
end

-- odtwarzacz ruszył spóźniony (zacięta klatka) w środku utworu: następny przebieg pasuje do tego, co słychać, więc na szwie nic się nie dubluje, a klaskanie nie rozchodzi się z muzyką
for _, spoznienie in { 0.02, 0.08, 0.12, 0.3, 0.7 } do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(40, "trawa")
	w.graj(4, "plac")
	w.spoznienie = spoznienie
	w.graj(5, "trawa")
	spr(w.spoznienie == 0 and select(2, w.slychac("b")) < 45, "spóźniony start był w środku pętli")
	local najg, najt, cz = 0, 0, w.DL.b / 14
	w.sluchacz = function()
		local v, p, r = w.slychac("b")
		najg = math.max(najg, r)
		spr(v > GL * 0.99, "bez dziury mimo spóźnienia")
		local d = math.abs(M.takt(w.mikser) - p % cz)
		najt = math.max(najt, math.min(d, cz - d))
	end
	w.graj(2 * w.DL.b, "trawa")
	spr(najg < 0.04, ("spóźniony o %.2f s: na szwie %.3f s różnicy"):format(spoznienie, najg))
	spr(najt < 0.04, ("spóźniony o %.2f s: takt dla klaskania %.3f s obok"):format(spoznienie, najt))
	print(("spóźniony o %.2f s: na szwie %.3f s, takt %.3f s obok"):format(spoznienie, najg, najt))
end

-- wolny telefon: 15 klatek na sekundę i odczyt miejsca spóźniony o całą klatkę. To nie jest spóźniony start, więc nic nie wolno przesuwać
do
	local w, M = swiat({})
	w.odczyt = 1 / 15
	M.wlacz(true)
	for _ = 1, 15 * 6 do w.klatka("trawa", false, 1 / 15) end
	ucho(w, "b", GL * 0.99, GL * 1.01)
	for _ = 1, 15 * 210 do w.klatka("trawa", false, 1 / 15) end
end

-- takt dla klaskania: zgadza się z tym, co słychać, także przez szew pętli
do
	local w, M = swiat({})
	M.wlacz(true)
	w.graj(5, "plac")
	spr(M.takt(w.mikser) == nil, "na placu trybuny nie klaszczą")
	local przed = true
	w.graj(4, "trawa", false, function()
		local f = M.takt(w.mikser)
		if f then przed = false end
		if w.slychac("b") > 0.01 then spr(f ~= nil, "słychać boisko, więc jest takt") end
	end)
	spr(not przed, "takt się pojawił")
	local cz = w.DL.b / 14
	w.graj(1.3 * w.DL.b, "trawa", false, function(t)
		if math.floor(t * 60) % 7 ~= 0 then return end
		local za = 0.2 + 0.3 * math.random()
		local f, dl = M.takt(w.mikser + za)
		blisko(dl, cz, 1e-6, "czwórka taktów boiska")
		local _, p = w.slychac("b")
		local d = math.abs(f - (p + za) % cz)
		spr(math.min(d, cz - d) < 0.006 and f >= 0 and f < cz - 0.004, ("takt %.4f, słychać %.4f"):format(f, (p + za) % cz))
	end)
	blisko(8 / cz, 1.1, 0.0001, "klaskanie nagrane w 120 na minutę gra na boisku 1,1 raza szybciej")
	M.przelacz(function() return true end)
	w.graj(0.1, "trawa")
	spr(M.takt(w.mikser) == nil, "gracz wyłączył muzykę: klaskanie gra zwyczajnie")
end

-- podpięcie w grze: wiersze wycięte z init.client.luau
do
	local st = { monety = 1234, sila = 456, poziom = 12, xp = 6, xpMax = 60, buty = {}, but = false, bramki = {}, bramka = "bramka01", notesy = { "notes1" }, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 12, gole = 3, premiaDo = 0, kule = 3, przepustki = {}, odkryte = {}, grupa = true, muzyka = false }
	workspace.GetServerTimeNow = function() return 0 end
	uslugi.RunService = { IsStudio = function() return false end } -- to, o co pyta sklep za Robux
	uslugi.MarketplaceService = { GetProductInfoAsync = function() error("brak") end, PromptProductPurchase = function() end, PromptGamePassPurchase = function() end, PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal() }
	uslugi.GroupService = { PromptJoinAsync = function() return Enum.GroupMembershipStatus.Joined end }
	Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end, dzwiek = function() end })
	local hud, KON = Interfejs.hud, Interfejs.B.konteksty
	local N = PG.Crycket11.Hud.Nuta
	local wyslane, serwer = {}, true
	local Stan = { akcja = function(co, x) table.insert(wyslane, co .. " " .. tostring(x)) return serwer, if serwer then { muzyka = x } else "Too fast" end }
	local w, Muzyka = swiat({})
	local g = {}
	Interfejs.stan(st, st) Interfejs.ekran("lobby")
--@kawalek zrodla/klient/init.client.luau|Muzyka.wlacz(st.muzyka|g.silaByla = Wzory
	w.graj(2, "plac")
	spr(N.Cisza.Visible and w.stworzone == 0, "zapis „wyłączona”: nuta przekreślona i nic się nie wczytuje")
	KON.Lobby.Muzyka.Pressed:Fire()
	spr(N.Gra.Visible and not N.Cisza.Visible, "M na placu włącza od razu")
	w.graj(3, "plac")
	blisko((w.slychac("p")), GL, 0.001, "i słychać plac")
	spr(#wyslane == 1 and wyslane[1] == "muzyka true", "zapis na serwerze: " .. table.concat(wyslane, ", "))
	Interfejs.ekran("boisko")
	KON.Boisko.Muzyka.Pressed:Fire()
	w.graj(1, "trawa")
	spr(N.Cisza.Visible and w.slychac("p") == 0 and wyslane[2] == "muzyka false" and #wyslane == 2, "na boisku ten sam klawisz wyłącza")
	serwer = false
	KON.Boisko.Muzyka.Pressed:Fire()
	w.graj(10, "trawa")
	spr(#wyslane == 5 and wyslane[5] == "muzyka true", "odmowa serwera: trzy próby, bez błędu")
	serwer = true
	-- palec, który zamknął okno, nie przełącza muzyki; klatki idą też oknom
	Interfejs.ekran("lobby") klatki(30) Interfejs.otworz("plecak", "skille") klatki(30) KON.Okno.Zamknij.Pressed:Fire()
	KON.Lobby.Muzyka.Pressed:Fire()
	spr(N.Gra.Visible, "naciśnięcie, które zamknęło okno, nie rusza muzyki")

	-- kiedy milknie: prawdziwe warunki z pętli gry
	local pas, proba, dostal = 0, nil, nil
	Muzyka = { klatka = function(gdzie, cicho) dostal = { gdzie = gdzie, cicho = cicho } end }
	local function klatkaGry()
--@kawalek zrodla/klient/init.client.luau|	local kule = Interfejs.robux.pokaz|end))
	end
	local function gra(tryb, strefa, gdzie, cicho, opis)
		g.tryb, g.strefa = tryb, strefa
		klatkaGry()
		spr(dostal.gdzie == gdzie and (dostal.cicho == true) == cicho, opis .. ": " .. tostring(dostal.gdzie) .. ", cicho " .. tostring(dostal.cicho))
	end
	local LAKA = Katalog.STREFY[1]
	gra("lobby", nil, "plac", false, "plac")
	gra("trening", nil, "plac", false, "trening")
	gra("notatnik", nil, "plac", true, "otwieranie notatnika")
	for _, s in Katalog.STREFY do gra("boisko", s, s.id, false, "bieg: " .. s.id) end
	gra("zamach", LAKA, LAKA.id, true, "odskok do strzału")
	gra("scena", LAKA, LAKA.id, true, "scena strzału")
	gra("otwieranie", LAKA, LAKA.id, true, "kapsuła, sekretny zwierzak i bohater")
	for _, okno in { "buty", "bramki", "notatniki", "plecak", "index" } do
		klatki(30) Interfejs.otworz(okno) klatki(20)
		spr(Interfejs.wOknie(), "okno otwarte: " .. okno)
		gra("lobby", nil, "plac", false, "okno " .. okno)
		KON[if okno == "index" then "Index" else "Okno"].Zamknij.Pressed:Fire()
		spr(not Interfejs.wOknie(), "okno zamknięte: " .. okno)
	end
	spr(Interfejs.robux.pokaz == nil, "sklepu za Robux nikt jeszcze nie otworzył, a gra już pytała o jego kule")
	klatki(30) Interfejs.robux:otworz("orbs") klatki(5)
	gra("lobby", nil, "plac", false, "sklep za Robux")
	Interfejs.robux.pokaz:kupione(3) klatki(5)
	gra("lobby", nil, "plac", true, "kule za Robux na ekranie")
	Interfejs.robux.pokaz:zamknij() klatki(5)
	gra("lobby", nil, "plac", false, "po otwarciu kul")
	Interfejs.robux:zamknij() klatki(30)
	hud:przewodnik({ t1 = "TAP THE GOAL TO TRAIN!", t2 = "EVERY KICK MAKES YOU STRONGER.", kropka = 2, pomin = true, swieci = "trening", mocno = true }) klatki(30)
	gra("lobby", nil, "plac", false, "samouczek")
	hud:przewodnik({})
	proba = { sklep = true }
	gra("boisko", LAKA, LAKA.id, true, "WATCH: bieg do strzału z pokazu")
	pas = 0.5
	gra("pasy", nil, nil, true, "WATCH pod pasami")
	proba = nil
	gra("pasy", nil, nil, false, "zwykłe pasy: utwór się nie zmienia")
	gra("lobby", nil, nil, false, "odsłanianie: jeszcze nie")
end
print(("muzyka: %d sprawdzeń"):format(ile))
print("TEST OK")
