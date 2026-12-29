---------------------------------------------------------------- trzecia część samouczek_test.luau: prawdziwe podłączenie z init.client.luau na udawanym świecie, serwerze i pingwinie, z prawdziwym HUD-em
do
	local dziennik, odmow, mur, pas, czeka = {}, 0, true, 0, false -- dziennik: co poszło do serwera, do głośnika i do pingwina; odmow: tyle razy serwer nie odpowie
	local function zapisz(...) table.insert(dziennik, table.concat({ ... }, " ")) end
	local function bylo(...) -- dokładnie to stało się od ostatniego pytania
		local jest, ma = table.concat(dziennik, ", "), table.concat({ ... }, ", ")
		table.clear(dziennik)
		return jest == ma, jest .. " zamiast " .. ma
	end
	local st = nowyStan()
	local notes = nil -- notatnik w łapkach
	local two = { s = Samouczek.nowy(), w = { krok = 0 } }
	local g = { tryb = "lobby", nr = 0, p = START, kat = 0, t = 0, pp = V3(0, 0.9, 0), ma = false }
	local Dane, LobbyDane = { PILKA = V3(0, 0.9, 0) }, { SKLEPY = { notatniki = { p = SKLEP }, bramki = { p = SKLEPY.bramki }, buty = { p = SKLEPY.buty } }, ZAGRODY = { [3] = { wejscie = ZAGRODA } } }
	local Swiat = { Z = { -70, -180 }, lobby = function() return CFrame.new() end }
	local gracz = { PlayerGui = { FindFirstChild = function(_, n) return if mur and n == "Wczytywanie" then {} else nil end } }
	local CI, PLASKO = CFrame.new(), V3(1, 0, 1)
	local function przesuniecie() return V3(0, 0, if g.nr > 0 then Swiat.Z[g.nr] else 0) end
	local function przodKata(k) return V3(-math.sin(k), 0, -math.cos(k)) end
	local Stan = { akcja = function(...)
		zapisz("serwer", ...)
		odmow -= 1
		return odmow < 0
	end }
	local NAGRANE = { -- prawdziwa lista dźwięków zwierzaków w zagrodzie, z niej Two bierze głos
	--@kawalek zrodla/klient/Dzwiek.luau|	dwojka = {|	dama = {
	}
	local CF = CFrame.new
	local Dzwiek = { proba = function(co, nr) zapisz("dźwięk", co, nr) end, sekretny = function(id, co, gdzie)
		spr(NAGRANE[id] and NAGRANE[id][co] ~= nil, "nie ma takiego nagrania: " .. id .. " " .. co)
		zapisz("głos", co, gdzie.Position.X)
	end }
	local pingwiny = {}
	local Przewodnik = { nowy = function(_, C)
		spr(C == Swiat.lobby, "układ lobby jako funkcja")
		local p = { widac = false, klatek = 0 }
		function p:pokaz(tak)
			spr(not self.po, "nikt nie woła pingwina po pożegnaniu")
			if tak ~= self.chce then zapisz(if tak then "widać" else "schowany") end
			self.chce = tak
			self.widac = tak and self.gotowy == true
		end
		function p:idz(cel, jak) self.cel, self.jak = cel, jak end
		function p:gest(n)
			spr(self.widac, "gest dopiero, gdy go widać")
			zapisz(n)
		end
		function p:znikaj(odRazu)
			if self.po == "od razu" then return end
			self.po = if odRazu then "od razu" else "żegna się"
			zapisz(self.po)
		end
		function p:klatka(_, _, dla)
			spr(not self.po, "klatka po pożegnaniu")
			spr(dla.p == g.p + przesuniecie() and math.abs(dla.kier.Magnitude - 1) < 1e-6 and dla.pilka ~= nil, "co wie o graczu")
			self.klatek += 1
		end
		table.insert(pingwiny, p)
		zapisz("nowy")
		return p
	end }
	local script = { WaitForChild = function(_, n) return n end }
	local require = function(n) return if n == "Przewodnik" then Przewodnik else error("nieznany moduł " .. n) end
	--@kawalek zrodla/klient/init.client.luau|---------------------------------------------------------------- samouczek: co, kiedy|---------------------------------------------------------------- jedna chwila skilla
	local function klatka(sek)
		for _ = 1, math.max(1, math.round((sek or 0) * 60)) do
			g.t += 1 / 60
			two.klatka(1 / 60)
			klatki(1)
		end
	end
	local function tryb(t, nr)
		g.tryb, g.nr = t, nr or g.nr
		local gdzie = if t == "boisko" or t == "zamach" then "boisko" elseif t == "lobby" or t == "trening" then "lobby" else ""
		Interfejs.ekran(gdzie)
	end
	local function bez(co) for i = #dziennik, 1, -1 do if dziennik[i] == co then table.remove(dziennik, i) end end end
	for co, nagranie in { tup = "tup", slizg = "pof", puf = "pof", macha = "pisk", brawo = "pisk", skok = "" } do -- wszystko, o czym mówi Przewodnik.luau
		Przewodnik.dzwiek(co, V3(3, 0, 1)) spr(bylo(if nagranie ~= "" then "głos " .. nagranie .. " 3" else nil))
	end
	ekran(667, 375, true)
	hud.krzykT.Visible = false
	Interfejs.stan(st, st) tryb("lobby", 0)
	-- pod ekranem ładowania: pingwin już się buduje, ale nic nie mówi i go nie widać
	klatka(1) spr(bylo("nowy", "schowany")) rowne(widac(hud.dymek.o), false, "pod ekranem ładowania dymka nie ma") rowne(hud.prostoB, true, "a mylące przyciski już schowane")
	mur = false klatka(0.5) spr(bylo("widać")) rowne(widac(hud.dymek.o), true, "dymek") rowne(two.w.t2, "TAP THE GOAL!", "telefon") rowne(pingwiny[1].jak, "stoj", "Two stoi przed kotkiem")
	pingwiny[1].gotowy = true klatka(0.1) spr(bylo("macha")) -- powitanie czeka, aż model się zbuduje
	klatka(4) spr(#dziennik == 0, "nie macha bez przerwy") klatka(2) spr(bylo("macha"))
	-- trening
	tryb("trening") klatka(0.1) spr(bylo("dźwięk traf 2", "skok")) st.sila = 1 st.samouczek = 2 two.s:zdarzenie("kop") klatka(0.1) spr(bylo("skok")) rowne(two.w.pasek, 1 / 25, "pasek siły") rowne(hud.para ~= nil, true, "na telefonie slot obok dymka")
	st.sila, st.samouczek = 25, 3 klatka(0.1) spr(bylo("dźwięk traf 3", "brawo")) rowne(pingwiny[1].jak, "prowadz", "prowadzi") rowne(pingwiny[1].cel, V3(0, 0.9, -70), "do piłki na łące") rowne(two.w.strzalka, V3(0, 3.3, -70), "strzałka nad nią")
	-- boisko: miejsca przeliczone na układ lobby
	tryb("boisko", 1) g.p, g.pp = V3(0, 0, 20), V3(0, 0.9, 0) klatka(0.1) rowne(two.w.t1, "GET THE BALL!", "na boisku") rowne(two.w.strzalka, V3(0, 3.3, -70), "strzałka nad piłką") spr(bylo())
	g.ma, g.pp, g.u, st.samouczek = true, V3(0, 0.9, -5), 0.1, 4 klatka(0.1) spr(bylo("dźwięk traf 4", "brawo")) g.u = 0.6 klatka(0.1) rowne(two.w.swieci, "strzal", "pora na strzał") spr(bylo("skok")) czeka = true klatka(0.1) rowne(two.w.t1, "GET READY...", "czeka na skill") czeka = false
	-- strzał, scena, kapsuła: pingwina ani dymka nie widać, a krok zmienia się po cichu
	g.tryb = "zamach" klatka(0.1) spr(bylo("brawo")) rowne(widac(hud.dymek.o), false, "przy strzale milczy") tryb("scena") klatka(0.1) spr(bylo("schowany")) st.gole = 1 zwierzak(st, "krolik", 2) st.samouczek = 5 klatka(1) tryb("otwieranie") klatka(1) spr(bylo()) rowne(two.w.krok, 5, "piąty krok")
	g.ma, g.u = false, 0 tryb("boisko") klatka(0.5) bez("brawo") spr(bylo("widać")) rowne(two.w.t2, "TAP HOME TO SEE!", "do domu")
	-- pasy zasłaniają ekran
	pas = 0.5 klatka(0.1) spr(bylo("schowany")) rowne(widac(hud.dymek.o), false, "pod pasami dymka nie ma") g.nr, g.p = 0, START tryb("lobby") pas = 0 klatka(0.1) spr(bylo("widać")) rowne(two.w.t2, "LOOK! FOLLOW ME!", "do zagrody")
	g.p = ZAGRODA + V3(0, 0, -8) klatka(0.1) spr(bylo("serwer samouczek zagroda", "wskazuje")) st.poznane.zagroda = true klatka(5) rowne(two.w.krok, 6, "szósty krok") bez("macha") spr(bylo("dźwięk traf 6")) rowne(hud.prostoB, false, "przyciski wróciły")
	-- drugi gol: Two wypada z kapsuły, więc z trawy znika od razu, a po scenie wraca nowy i prowadzi do sklepów
	tryb("boisko", 1) klatka(0.1) tryb("scena") klatka(0.1) table.clear(dziennik) st.gole = 2 zwierzak(st, TWO.id, 4) st.monety, st.samouczek = S.prezent, 7 klatka(1) spr(bylo("od razu", "nowy", "schowany")) tryb("otwieranie") klatka(1) spr(bylo()) tryb("boisko") klatka(0.2) spr(bylo("widać")) rowne(two.w.t1, "+1350 PAWS FOR YOU!", "prezent") rowne(two.w.krok, 7, "siódmy krok")
	g.nr, g.p = 0, START tryb("lobby") klatka(0.1) rowne(two.w.strzalka, SKLEPY.bramki + V3(0, 7, 0), "strzałka do sklepu z bramkami") rowne(pingwiny[2].cel, SKLEPY.bramki, "Two prowadzi") st.bramki.bramka02, st.samouczek = true, 8 klatka(0.1) rowne(two.w.strzalka, SKLEPY.buty + V3(0, 7, 0), "do butów")
	st.buty.but01, st.samouczek = true, 9 klatka(0.1) rowne(two.w.strzalka, SKLEP + V3(0, 7, 0), "do notatników") st.notesy = { "notes1" } klatka(0.1) rowne(two.w.t1, "HOLD YOUR NOTEBOOK!", "do łapek") notes = {} klatka(0.1) rowne(two.w.t1, "OPEN IT NOW!", "otwórz") notes = nil
	st.notesy, st.skille, st.skill, st.samouczek = {}, { klebek = 1 }, "klebek", 10 klatka(0.1) rowne(two.w.t1, "SEE YOUR NEW STUFF", "plecak") st.poznane.ekwipunek, st.poznane.zwierzaki, st.samouczek = true, true, 12 klatka(0.1) rowne(two.w.t1, "X2 LUCK FOR PETS", "co daje") tryb("boisko", 1) klatka(0.1) tryb("scena") klatka(0.1) table.clear(dziennik) st.gole, st.poznane.popis, st.samouczek = 3, true, 0 klatka(0.1) spr(bylo("żegna się", "od razu")) rowne(two.p, nil, "nie ma go")
	tryb("boisko") klatka(1.2) rowne(two.w.t1, "NEXT: 3000 POWER", "co dalej") rowne(widac(hud.dymek.guz), false, "bez SKIP") klatka(8) rowne(two.w.t1, nil, "koniec") spr(bylo()) rowne(#pingwiny, 2, "dwa pingwiny")
	st.skille, st.skill, st.bramki.bramka02, st.buty, st.monety = {}, "zwykly", nil, {}, 0
	-- od nowa (panel admina) i SKIP: żegna się, a serwer dostaje to nawet wtedy, gdy dwa razy nie odpowie
	st.samouczek, st.gole, st.sila, st.zagroda, st.odkryte, st.poznane = 1, 0, 0, {}, {}, {} g.nr, g.p = 0, START tryb("lobby") klatka(0.2) spr(bylo("nowy", "widać")) rowne(#pingwiny, 3, "nowy pingwin") pingwiny[3].gotowy = true klatka(0.2) spr(bylo("macha"))
	odmow = 2 rowne(KON.Samouczek.Enabled, true, "SKIP działa") KON.Samouczek.Pomin.Pressed:Fire() klatka(0.1) spr(bylo("serwer samouczek pomin", "żegna się")) rowne(widac(hud.dymek.o), false, "dymek znika od razu") rowne(hud.prostoB, false, "wszystkie przyciski") klatka(5) spr(bylo("serwer samouczek pomin", "serwer samouczek pomin")) klatka(5) spr(bylo()) rowne(two.p, nil, "i nie wraca")
	-- strzał tuż po SKIP: pożegnanie nie wchodzi w kadr sceny
	st.samouczek = 0 klatka(0.1) st.samouczek = 1 klatka(0.2) pingwiny[4].gotowy = true klatka(0.2) table.clear(dziennik) KON.Samouczek.Pomin.Pressed:Fire() klatka(0.1) spr(bylo("serwer samouczek pomin", "żegna się")) st.samouczek = 0 tryb("scena") klatka(0.1) spr(bylo("od razu"))
	-- kto wchodzi już po samouczku, nie buduje pingwina wcale; „NEW GOAL” i strzałka działają po staremu
	two.s, two.w, two.p = Samouczek.nowy(), { krok = 0 }, nil st.gole, st.sila, st.samouczek = 5, 100, 0 tryb("lobby") klatka(3) spr(bylo()) rowne(#pingwiny, 4, "bez pingwina") rowne(hud.radaT.Visible, true, "zwykła rada") rowne(two.w.strzalka, nil, "bez strzałki")

	-- KAŻDY KROK, na placu i na boisku, na telefonie, komputerze i padzie: kto wraca w połowie, widzi od razu swój krok, a SKIP jednym naciśnięciem wszystko sprząta
	local URZ = { { 667, 375, true }, { 1366, 768, false }, { 1280, 720, false, true } }
	local function wroc(nr, e, pas_, ma) -- wejście do gry z zapisem na tym kroku; pas_: od razu na tym boisku → pingwin
		ekran(e[1], e[2], e[3], e[4])
		hud:przewodnik({})
		table.clear(st)
		for k, w in nowyStan() do st[k] = w end
		if nr >= 2 then st.sila = 12 end
		if nr >= 3 then st.sila = Katalog.STREFY[1].sila end
		if nr >= 5 then
			st.gole = 1
			zwierzak(st, "krolik", 2)
		end
		if nr >= 6 then st.poznane.zagroda = true end
		if nr >= 7 then
			st.gole, st.monety = 2, S.prezent
			zwierzak(st, TWO.id, 4)
		end
		if nr >= 8 then st.bramki.bramka02 = true end
		if nr >= 9 then st.buty.but01 = true end
		if nr >= 10 then st.skille, st.skill = { klebek = 1 }, "klebek" end
		if nr >= 11 then st.poznane.ekwipunek = true end
		if nr >= 12 then st.poznane.zwierzaki = true end
		st.samouczek = nr
		two.s, two.w, two.p = Samouczek.nowy(), { krok = 0 }, nil
		g.p, g.pp, g.ma, g.u = if pas_ then V3(0, 0, -20) else START, V3(0, 0.9, 0), ma == true, if ma then 0.6 else 0
		Interfejs.stan(st, st)
		tryb("scena", 0) tryb(if pas_ then "boisko" else "lobby", pas_ or 0)
		klatka(0.1)
		pingwiny[#pingwiny].gotowy = true
		klatka(0.4)
		table.clear(dziennik)
		return pingwiny[#pingwiny]
	end
	local POMIN = {} -- czym naciska się SKIP: klawisze i pola na ekranie
	for _, b in KON.Samouczek.Pomin:GetChildren() do POMIN[b.UIButton or b.KeyCode] = true end
	spr(POMIN[hud.dymek.guz] and POMIN[hud.dymek.guz.Palec] and POMIN[Enum.KeyCode.DPadLeft], "SKIP: przycisk, pole na palec i strzałka na padzie")
	for nr in S.kroki do
		for _, e in URZ do
			for _, pas_ in { false, 1 } do
				local W = ("krok %d, %d×%d, %s: "):format(nr, e[1], e[2], if pas_ then "boisko" else "plac")
				local zPilka = pas_ and nr ~= 3 and nr ~= 5
				local p = wroc(nr, e, pas_ or nil, zPilka)
				rowne(two.w.krok, if nr == 4 and not zPilka then 3 else nr, W .. "swój krok") spr(two.w.t1 and widac(hud.dymek.o) and p.chce, W .. "Two jest i mówi") local prosto = nr <= 5 or nr <= 11 and nr >= 7 and pas_ == 1 rowne(hud.prostoB, prosto, W .. "które przyciski widać") rowne(widac(hud.plecakO), not prosto, W .. "plecak")
				rowne(widac(hud.dymek.guz), true, W .. "jest SKIP") rowne(KON.Samouczek.Enabled, true, W .. "i działa")
				KON.Samouczek.Pomin.Pressed:Fire() klatka(0.1)
				spr(bylo("serwer samouczek pomin", "żegna się")) rowne(widac(hud.dymek.o), false, W .. "dymek znika") rowne(KON.Samouczek.Enabled, false, W .. "drugi raz nie ma czego naciskać") rowne(hud.dymek.ring.Parent, nil, W .. "nic nie świeci")
				rowne(two.w.strzalka, nil, W .. "bez strzałki") spr(hud.prostoB == false and widac(hud.plecakO) and widac(hud.indexO), W .. "wszystkie przyciski") rowne(hud.radaT.Visible, true, W .. "zwykłe rady")
				st.samouczek = 0 klatka(3) spr(bylo()) rowne(two.p, nil, W .. "i nie wraca")
			end
		end
	end
	-- w treningu SKIP nie działa: dzieci stukają tam po całym ekranie
	wroc(2, URZ[1]) tryb("trening") klatka(0.1) spr(widac(hud.dymek.o) and not widac(hud.dymek.guz) and not KON.Samouczek.Enabled, "trening bez SKIP") tryb("lobby") klatka(0.1) spr(widac(hud.dymek.guz) and KON.Samouczek.Enabled, "po treningu znów jest")
	-- okno w środku kroku: Two milczy, zegar stoi, a po zamknięciu mówi dalej to samo
	wroc(3, URZ[2]) klatka(5) do
		local t1, stoi, n = two.w.t1, two.s.stoi, #pingwiny
		Interfejs.otworz("plecak", "buty") klatka(30) rowne(Interfejs.wOknie(), true, "okno otwarte") spr(not widac(hud.dymek.o) and hud.dymek.ring.Parent == nil and not KON.Samouczek.Enabled, "przy oknie cicho")
		KON.Okno.Zamknij.Pressed:Fire() klatka(1) rowne(Interfejs.wOknie(), false, "zamknięte") rowne(two.w.t1, t1, "to samo zdanie") rowne(two.w.krok, 3, "ten sam krok") spr(two.s.stoi - stoi < 1.5, "zegar stał: " .. two.s.stoi - stoi) rowne(#pingwiny, n, "ten sam pingwin")
	end
	-- strata piłki i inna kraina: krok wraca do piłki, a za pierwszą bramką strzałka i Two prowadzą z powrotem na łąkę
	do
		local p = wroc(4, URZ[1], 1, true) rowne(two.w.krok, 4, "z piłką")
		g.ma, g.u, g.pp = false, 0, V3(3, 0.9, 10) two.s:zdarzenie("strata") klatka(0.1) spr(bylo()) rowne(two.w.krok, 3, "bez piłki") rowne(two.w.t1, "GET THE BALL!", "po piłkę") rowne(two.w.strzalka, V3(3, 3.3, -60), "strzałka nad piłką tam, dokąd się potoczyła") rowne(p.cel, V3(3, 0.9, -60), "i Two też")
		g.ma = true klatka(0.1) rowne(two.w.krok, 4, "odzyskana") rowne(two.w.swieci, "ruletka", "teraz widać, jak nie stracić drugiej") klatka(2) spr(bylo("serwer samouczek obrona"))
		p = wroc(3, URZ[1], 2) rowne(two.w.t1, "TOO FAR!", "za pierwszą bramką") rowne(two.w.strzalka, V3(0, 7.9, -70), "strzałka na łąkę") rowne(p.jak, "prowadz", "Two prowadzi") rowne(p.cel, V3(0, 0.9, -70), "z powrotem")
		g.ma, g.u = true, 0.6 klatka(0.1) rowne(two.w.t1, "TOO FAR!", "z piłką stamtąd też") tryb("boisko", 1) g.ma, g.u = false, 0 klatka(0.1) rowne(two.w.t1, "GET THE BALL!", "wrócił")
	end
	-- szybszy od samouczka: gol wystukany z 19 siły, zanim Two w ogóle zawołał o strzał; drugi gol, zanim gracz zobaczył zagrodę
	do
		local p = wroc(2, URZ[1], 1, true) tryb("scena") klatka(0.1) st.gole, st.samouczek = 1, 5 zwierzak(st, "krolik", 2) klatka(1) g.ma, g.u = false, 0 tryb("boisko") klatka(0.2) rowne(two.w.krok, 5, "od razu piąty krok") rowne(hud.dymek.nr, 5, "i piąta kropka") rowne(p.po, nil, "ten sam pingwin")
		tryb("scena") klatka(0.1) table.clear(dziennik) st.gole, st.samouczek = 2, 7 zwierzak(st, TWO.id, 2) klatka(0.1) spr(bylo("od razu", "nowy", "schowany")) tryb("boisko") klatka(1.2) rowne(two.w.krok, 7, "Two w drużynie: od razu prezent i sklepy") rowne(hud.prostoB, true, "na boisku świeci sam HOME")
	end
	hud:przewodnik({})
end
