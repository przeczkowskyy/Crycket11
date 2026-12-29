-- test samouczka bez Studia: najpierw sama logika (klient/Samouczek.luau) na udawanej grze, potem dymek, pierścień i SKIP na każdym ekranie razem ze wszystkim, co wtedy widać (samouczek_ekran.luau),
-- a na koniec podłączenie z init.client.luau (samouczek_gra.luau). Na końcu ma być „TEST OK”
-- python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/samouczek_test.luau <folder na wynik>
local Samouczek, S, Liczby = require(SAM), Katalog.SAMOUCZEK, require(CR.Liczby)
local V3 = Vector3.new
local TWO = Katalog.wg.PETY[S.przewodnik]
local ile = 0
local function rowne(a, b, co) ile += 1 if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local function spr(tak, co) ile += 1 if not tak then error(co, 2) end end
local function nowyStan()
	return { monety = 0, sila = 0, poziom = 1, xp = 0, xpMax = Wzory.xpMax(1), buty = {}, but = false, bramki = { [Katalog.BRAMKI[1].id] = true }, bramka = Katalog.BRAMKI[1].id, notesy = {}, skille = {}, skill = "zwykly",
		zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 3, dochod = 0, gole = 0, odkryte = {}, kule = 0, przepustki = {}, najlepszy = 0, samouczek = 1, poznane = {} }
end
local function zwierzak(st, id, dochod)
	table.insert(st.zagroda, { uid = "u" .. #st.zagroda + 1, id = id, wariant = "zwykly", rozmiar = "normal", dochod = dochod })
	st.dochod += dochod
	st.odkryte[id] = true
end

---------------------------------------------------------------- udawana gra
local DT, START, PILKA, ZAGRODA, SKLEP = 1 / 30, V3(0, 0, 6), V3(0, 0.9, -70), V3(-19, 0, 53), V3(22, 0, -26)
local st, s, x, w, kronika -- kronika: co poszło do serwera, gesty, kroki
local function od(krok) -- nowy gracz, od razu z zapisem na tym kroku
	st = nowyStan()
	if krok >= 2 then st.sila = 12 end
	if krok >= 3 then st.sila = 25 end
	if krok >= 5 then
		st.gole = 1
		zwierzak(st, "krolik", 2)
	end
	if krok >= 6 then st.poznane.zagroda = true end
	st.samouczek = krok
	s = Samouczek.nowy()
	x = { st = st, tryb = "lobby", nr = 0, p = START, przod = V3(0, 0, -1), ma = false, u = 0, czeka = false, dotyk = false, pad = false, okno = false, kolo = false, zajete = false, pilka = PILKA, laka = PILKA, zagroda = ZAGRODA, sklep = SKLEP }
	kronika = { wyslij = {}, gest = {}, nowy = {}, koniec = {} }
end
local JAK, CO = { stoj = true, obok = true, prowadz = true }, { pomin = true }
for _, id in S.poznane do CO[id] = true end
local GESTY = { macha = true, skok = true, brawo = true, wskazuje = true }
local MIEJSCA = Interfejs.hud.dymek.MIEJSCA
local D = Interfejs.hud.dymek
local teksty = {} -- każdy wiersz, jaki padł w tym teście
local function krok() -- jedna klatka i zasady, które obowiązują zawsze
	w = s:klatka(DT, x)
	for co, l in kronika do if w[co] then table.insert(l, if co == "nowy" then w.krok else w[co]) end end
	for _, t in { w.t1 or "", w.t2 or "" } do
		if not teksty[t] then
			teksty[t] = true
			local sz = Interfejs.B.szer(t, D.PX) + 2 * D.PX
			spr(sz <= D.DLUGI, "za długi wiersz: " .. t .. " (" .. sz .. " > " .. D.DLUGI .. ")")
			local bez = t:gsub("(%d)Q[ai]", "%1") spr(bez == bez:upper(), "wielkie litery: " .. t)
		end
	end
	spr(w.krok >= 0 and w.krok <= #S.kroki and w.krok == math.floor(w.krok), "numer kroku")
	spr(w.swieci == nil or MIEJSCA[w.swieci] ~= nil, "nie ma takiego miejsca: " .. tostring(w.swieci))
	spr(w.t1 ~= nil or not (w.swieci or w.strzalka or w.mocno or w.pomin or w.kropka or w.t2 or w.pasek), "milczy, a coś pokazuje")
	spr(not w.jak or JAK[w.jak] and (w.jak == "obok" or w.cel ~= nil), "dokąd idzie Two: " .. tostring(w.jak))
	spr(not w.gest or GESTY[w.gest], "gest " .. tostring(w.gest))
	spr(not w.wyslij or CO[w.wyslij], "akcja " .. tostring(w.wyslij))
	spr(not (w.pomin or w.kropka) or w.krok > 0, "SKIP i kropki tylko w samouczku")
	spr(w.prosto == (w.krok >= 1 and w.krok <= 5), "proste przyciski")
	spr(not (x.tryb == "trening" and w.pomin), "SKIP w treningu")
	if w.wyslij and w.wyslij ~= "pomin" then st.poznane[w.wyslij] = true end -- serwer
	return w
end
local function czekaj(sek, f) for i = 1, math.round(sek / DT) do if f then f(i * DT) end krok() end return w end
local function idz(cel, sek) local a, n = x.p, math.round(sek / DT) for i = 1, n do x.p = a:Lerp(cel, i / n) krok() end end
local function mowi(a, b, co) rowne(w.t1, a, co .. ", pierwszy wiersz") rowne(w.t2, b, co .. ", drugi wiersz") end
local function strzal(gol, pet, dochod) -- cała scena: odskok, skill, kapsuła i powrót na boisko
	x.tryb = "zamach" krok() rowne(w.gest, if w.krok > 0 then "brawo" else nil, "Two cieszy się przy strzale") czekaj(0.5) rowne(w.t1, nil, "przy strzale milczy")
	x.tryb = "scena" czekaj(2)
	if gol then
		st.gole += 1
		if pet then zwierzak(st, pet, dochod) end
		if st.samouczek > 0 then st.samouczek = if Wzory.maBohatera(st, TWO.id) then 0 elseif st.gole > 0 then math.max(5, st.samouczek) else st.samouczek end
	end
	czekaj(3) rowne(w.t1, nil, "w scenie milczy")
	if gol then x.tryb = "otwieranie" czekaj(6) rowne(w.t1, nil, "przy kapsule milczy") end
	x.tryb, x.ma, x.u, x.pilka = "boisko", false, 0, V3(0, 0.9, -200)
end

local NAG = Katalog.NAGRODY
local function nagrody(ilu) -- gracz ma już tyle pierwszych nagród za gole z listy: bohaterów i strzałów
	st.poznane.index = true
	for i = 1, ilu do if NAG[i].bohater then zwierzak(st, NAG[i].id, 2) else st.skille[NAG[i].id] = 1 end end
end
local function tytul(n) return n.nazwa:upper() .. (if n.bohater then "" else " SHOT") end
local NAST -- która z listy jest zapowiadana przy dziesiątym golu
for i, n in NAG do if n.gole > S.gole then NAST = i break end end

---------------------------------------------------------------- cała droga nowego gracza, na trzech sterowaniach
for _, e in { { "klawiatura", false, false }, { "telefon", true, false }, { "pad", false, true } } do
	local N = e[1] .. ": "
	local function t(palec, pad, klawisz) return if e[2] then palec elseif e[3] then pad else klawisz end
	od(1) x.dotyk, x.pad = e[2], e[3]
	-- ekran ładowania i pasy: cisza, ale proste przyciski od pierwszej chwili
	x.tryb = "pasy" krok() rowne(w.t1, nil, N .. "pod pasami cicho") rowne(w.prosto, true, N .. "od razu prosto") x.tryb = "lobby"
	czekaj(1) mowi("HI! I'M TWO!", t("TAP THE GOAL!", "PRESS Y AND KICK!", "PRESS 1 AND KICK!"), N .. "powitanie") rowne(w.krok, 1, N .. "krok") rowne(w.kropka, 1, N .. "kropka") rowne(w.swieci, "trening", N .. "slot świeci") rowne(w.pomin, true, N .. "SKIP") rowne(w.strzalka, nil, N .. "jeden znak naraz")
	rowne(w.jak, "stoj", N .. "Two stoi") spr((w.cel - V3(-6, 0, 0.5)).Magnitude < 1e-6, N .. "przed kotkiem, z lewej strony kadru") rowne(kronika.gest[1], "macha", N .. "macha na powitanie") rowne(#kronika.nowy, 0, N .. "wejście do gry to nie nowy krok")
	-- trening
	x.tryb = "trening" krok() mowi("KICK UP TO 25 POWER!", nil, N .. "trening") rowne(w.krok, 2, N .. "drugi krok") rowne(w.swieci, "sila", N .. "licznik siły") rowne(w.ile, "0/25", N .. "ile siły") rowne(w.nowy, true, N .. "krok zaliczony")
	for i = 1, 24 do
		czekaj(0.9) s:zdarzenie("kop") st.sila = i krok()
		rowne(w.gest, "skok", N .. "podskakuje przy kopnięciu") rowne(w.ile, i .. "/25", N .. "pasek rośnie") spr(math.abs(w.pasek - i / 25) < 1e-9, N .. "ile paska") rowne(w.mocno, false, N .. "kopie, więc nic nie trzeba powiększać")
		if i == 6 then x.kolo = true krok() mowi("HIT THE GOLD!", nil, N .. "pierwsza próba") rowne(w.swieci, nil, N .. "złote pole świeci samo") czekaj(1) s:zdarzenie("traf") krok() rowne(w.gest, "brawo", N .. "cieszy się z trafienia") rowne(w.t1, "KICK UP TO 25 POWER!", N .. "już umie") x.kolo = false end
		if i == 12 then x.kolo = true krok() rowne(w.t1, "KICK UP TO 25 POWER!", N .. "druga próba już bez podpowiedzi") x.kolo = false end
	end
	s:zdarzenie("kop") st.sila, st.samouczek = 25, 3 krok() mowi("STRONG ENOUGH!", "FOLLOW ME!", N .. "dość siły") rowne(w.krok, 3, N .. "trzeci krok") spr(w.strzalka == x.pilka + V3(0, 2.4, 0), N .. "strzałka tuż nad piłką, pod siłą bramkarza") rowne(w.jak, "prowadz", N .. "Two prowadzi") rowne(w.cel, x.pilka, N .. "do piłki")
	x.tryb = "lobby" idz(V3(0, 0, -40), 2.8) rowne(w.t2, "FOLLOW ME!", N .. "biegnie za Two") x.tryb, x.nr = "boisko", 1 krok() mowi("GET THE BALL!", "RUN INTO IT!", N .. "na boisku") spr(w.strzalka == x.pilka + V3(0, 2.4, 0), N .. "strzałka tuż nad piłką")
	idz(V3(0, 0, -68), 1.6) x.ma = true st.samouczek = 4 krok() mowi("RUN!", "LUCK = RARER PETS!", N .. "z piłką") rowne(w.krok, 4, N .. "czwarty krok") rowne(w.swieci, "szczescie", N .. "wskaźnik szczęścia") rowne(w.jak, "obok", N .. "Two jedzie z boku") rowne(w.gest, "brawo", N .. "brawo za piłkę")
	-- obrońca zabiera piłkę: krok wraca, a ruletkę Two pokazuje, gdy da się jej użyć
	czekaj(1.5, function(c) x.u = 0.1 * c end) x.ma, x.u = false, 0 s:zdarzenie("strata") krok() mowi("GET THE BALL!", "RUN INTO IT!", N .. "strata") rowne(w.krok, 3, N .. "krok wstecz") spr(not w.nowy, N .. "strata to nie nowy krok")
	czekaj(3) x.ma = true krok() mowi(t("TAP SPIN TO GET", "PRESS RB TO SPIN", "PRESS Q TO SPIN"), "PAST THEM!", N .. "ruletka") rowne(w.swieci, "ruletka", N .. "przycisk ruletki") rowne(w.pomin, nil, N .. "bez SKIP") spr(not w.nowy, N .. "odzyskana piłka to nie nowy krok")
	czekaj(2) rowne(table.concat(kronika.wyslij, " "), "obrona", N .. "serwer wie, że gracz to widział") s:zdarzenie("obrot") krok() rowne(w.t1, "RUN!", N .. "obrócił się, więc już umie")
	-- szczęście i strzał
	x.u = 0.34 krok() mowi("NOW SHOOT!", t("TAP SHOOT!", "PRESS X!", "PRESS E!"), N .. "strzał") rowne(w.swieci, "strzal", N .. "przycisk strzału") rowne(w.gest, "skok", N .. "Two wyskakuje, bo już pora") x.czeka = true krok() mowi("GET READY...", nil, N .. "skill się buduje") rowne(w.swieci, nil, N .. "nie każe naciskać drugi raz") x.czeka = false
	strzal(true, "krolik", 2) krok() mowi("PETS MAKE PAWS!", t("TAP HOME TO SEE!", "PRESS B TO SEE!", "PRESS H TO SEE!"), N .. "pierwszy zwierzak") rowne(w.krok, 5, N .. "piąty krok") rowne(w.swieci, "dom", N .. "dom świeci") rowne(w.prosto, true, N .. "wciąż prosto")
	x.tryb = "pasy" czekaj(0.4) x.tryb, x.nr, x.p, x.pilka = "lobby", 0, START, PILKA krok() mowi("PETS MAKE PAWS!", "LOOK! FOLLOW ME!", N .. "do zagrody") spr(w.strzalka == ZAGRODA + V3(0, 7, 0), N .. "strzałka nad zagrodą") rowne(w.jak, "prowadz", N .. "prowadzi do zagrody")
	idz(ZAGRODA + V3(0, 0, -20), 1.5) rowne(kronika.wyslij[2], nil, N .. "jeszcze nie przy zagrodzie") idz(ZAGRODA + V3(0, 0, -10), 0.6) rowne(kronika.wyslij[2], "zagroda", N .. "widział zagrodę") mowi("+2 PAWS / SEC!", "GET MORE PETS!", N .. "ile zarabia") rowne(w.swieci, "monety", N .. "monety świecą")
	st.samouczek = 6 czekaj(3) rowne(w.krok, 5, N .. "chwila na patrzenie") czekaj(1) mowi("ONE MORE GOAL", "AND I'M IN!", N .. "jeszcze jeden gol") rowne(w.krok, 6, N .. "ostatni krok") rowne(w.prosto, false, N .. "plecak i INDEX wracają")
	idz(V3(0, 0, -40), 5) x.tryb, x.nr = "boisko", 1 idz(V3(0, 0, -69), 2) x.ma = true krok() mowi("ONE MORE GOAL", "AND I'M IN!", N .. "z piłką") rowne(w.swieci, nil, N .. "wskaźnik już zna") x.u = 0.5 krok() mowi("NOW SHOOT!", t("TAP SHOOT!", "PRESS X!", "PRESS E!"), N .. "drugi strzał")
	strzal(true, TWO.id, 2) rowne(table.concat(kronika.koniec, " "), "druzyna", N .. "Two w drużynie, znika raz") x.zajete = true czekaj(2) rowne(w.t1, nil, N .. "czeka, aż zgaśnie napis o zarobku") x.zajete = false
	czekaj(1.2) mowi("NEXT: 3000 POWER", "FOR DESERT ARENA!", N .. "następny cel") rowne(w.krok, 0, N .. "samouczka już nie ma") rowne(w.pomin, nil, N .. "nie ma czego pomijać") rowne(w.kropka, nil, N .. "bez kropek") czekaj(7) rowne(w.t1, nil, N .. "i cisza") czekaj(30) rowne(w.t1, nil, N .. "na dobre")
	rowne(table.concat(kronika.nowy, " "), "2 3 4 5 6", N .. "każdy krok zaliczony raz") rowne(table.concat(kronika.wyslij, " "), "obrona zagroda", N .. "do serwera poszło tylko to")
end

---------------------------------------------------------------- kto wraca w połowie, widzi od razu swój krok; SKIP działa na każdym
local PIERWSZE = { "HI! I'M TWO!", "PRESS 1 AND KICK!", "STRONG ENOUGH!", "STRONG ENOUGH!", "PETS MAKE PAWS!", "ONE MORE GOAL" } -- piłki z poprzedniej sesji już nie ma, więc czwarty zaczyna od niej
for nr, tekst in PIERWSZE do
	od(nr) czekaj(0.2) rowne(w.t1, tekst, "powrót na krok " .. nr) spr(not w.nowy, "powrót to nie nowy krok") rowne(#kronika.nowy, 0, "bez dźwięku na wejście")
	s:pomin() krok() rowne(w.t1, nil, "SKIP od razu, krok " .. nr) rowne(w.krok, 0, "SKIP: nie ma kroku") rowne(w.koniec, "pomin", "SKIP: Two się żegna") rowne(w.prosto, false, "SKIP: przyciski wracają")
	st.samouczek = 0 czekaj(20) rowne(w.t1, nil, "po SKIP cicho") rowne(#kronika.koniec, 1, "żegna się raz") rowne(#kronika.wyslij, 0, "SKIP wysyła przycisk, nie zegar")
end
od(1) st.samouczek = 0 czekaj(5) rowne(w.t1, nil, "skończony samouczek nie wraca") rowne(#kronika.koniec, 0, "nie ma się z kim żegnać")
od(1) st.samouczek = nil czekaj(1) rowne(w.krok, 0, "stan bez tego pola") -- stary serwer
-- panel admina: od nowa, choćby przed chwilą był pominięty
od(6) krok() s:pomin() krok() st.samouczek = 0 czekaj(2) st.samouczek, st.gole, st.sila, st.poznane = 1, 0, 0, {} krok() rowne(w.t1, "HI! I'M TWO!", "od nowa po SKIP") rowne(w.krok, 1, "od pierwszego kroku") s:zdarzenie("kop") krok() rowne(w.krok, 2, "kopnięcie liczy się od nowa")
od(5) krok() st.samouczek, st.gole, st.sila, st.poznane = 1, 0, 0, {} krok() rowne(w.krok, 1, "od nowa w środku") x.tryb = "trening" krok() rowne(w.nowy, true, "kroki znów się zaliczają")
od(5) st.poznane = nil czekaj(1) rowne(w.t1, "PETS MAKE PAWS!", "brak pola niczego nie psuje") od(5) x.czeka = true krok() rowne(w.t1, "GET READY...", "zamówiony strzał przed zagrodą")
-- bez zagrody (jeszcze nie przydzielona): piąty krok przepada, a nie wisi
od(5) x.zagroda = nil czekaj(1) rowne(w.krok, 6, "bez zagrody")
-- za słaby na boisku, za daleko, na chwilę przed progiem
od(2) x.tryb, x.nr, x.p = "boisko", 1, V3(0, 0, -70) krok() mowi("TOO WEAK!", "PRESS H TO TRAIN!", "za słaby") rowne(w.swieci, "dom", "dom świeci") x.ma = true krok() rowne(w.t1, "TOO WEAK!", "z piłką też za słaby")
st.sila = 19 krok() mowi("RUN!", "LUCK = RARER PETS!", "da się wystukać") x.u = 0.4 krok() mowi("ALMOST! SHOOT,", "THEN TAP TAP TAP!", "gol do wystukania") rowne(w.swieci, "strzal", "strzał świeci") czekaj(2) rowne(kronika.wyslij[1], "tap", "tego zdania już nie trzeba powtarzać") czekaj(8) rowne(w.t1, "ALMOST! SHOOT,", "i dalej to samo, już jako krok")
x.tryb, x.nr, x.ma, x.u, x.p = "lobby", 0, false, 0, START krok() mowi("PRESS 1 AND KICK!", nil, "w domu dalej trenuje") rowne(w.ile, "19/25", "ile siły")
od(3) x.tryb, x.nr, x.p, x.pilka = "boisko", 2, V3(0, 0, -260), V3(0, 0.9, -250) krok() mowi("TOO FAR!", "BACK TO THE MEADOW!", "przebiegł za bramkę") spr(w.strzalka == PILKA + V3(0, 7, 0), "strzałka na łąkę") x.ma = true krok() rowne(w.t1, "TOO FAR!", "z cudzą piłką też")
st.sila = 7000 krok() rowne(w.t1, "RUN!", "kto pokona i tego, gra tu dalej")

---------------------------------------------------------------- gdy nie wie, co dalej: po 8 s większe, po 20 s Two podbiega. Liczy się postęp, a nie sam ruch
od(1) krok() czekaj(7.5) rowne(w.mocno, false, "jeszcze zwyczajnie") czekaj(1) rowne(w.mocno, true, "większe") rowne(w.jak, "stoj", "Two jeszcze stoi") kronika.gest = {} czekaj(7) spr(#kronika.gest >= 2 and kronika.gest[1] == "skok", "podskakuje") czekaj(5) rowne(w.mocno, true, "wciąż większe") kronika.gest = {} czekaj(9) spr(table.find(kronika.gest, "skok") ~= nil and table.find(kronika.gest, "macha") ~= nil, "macha i skacze na zmianę")
x.tryb = "trening" krok() rowne(w.mocno, false, "naciśnięte: znów zwyczajnie")
od(3) x.tryb = "trening" for i = 1, 11 do czekaj(0.9) s:zdarzenie("kop") st.sila += 1 krok() spr(w.gest ~= "skok", "Two woła do piłki, a nie skacze przy kopnięciach") end rowne(w.mocno, true, "kopie dalej, choć ma już dość siły") rowne(w.t2, "RUN: W A S D KEYS!", "więc jak się biega")
od(3) idz(V3(20, 0, 20), 3) idz(V3(-20, 0, 20), 3) idz(V3(20, 0, 20), 3) rowne(w.mocno, true, "biega w kółko") rowne(w.t2, "FOLLOW ME!", "umie biegać") idz(V3(20, 0, 8), 1) rowne(w.mocno, false, "zawrócił w dobrą stronę")
czekaj(9) rowne(w.t2, "RUN: W A S D KEYS!", "stoi: jak się biega") x.dotyk = true krok() rowne(w.t2, "DRAG TO RUN!", "telefon") x.dotyk, x.pad = false, true krok() rowne(w.t2, "USE THE LEFT STICK!", "pad") rowne(w.jak, "prowadz", "Two czeka przy drodze") kronika.gest = {} czekaj(12) rowne(w.jak, "obok", "Two podbiegł") rowne(w.cel, PILKA, "i wie, co pokazać") czekaj(4) rowne(table.concat(kronika.gest, " "), "wskazuje", "pokazuje piłkę raz na każde podbiegnięcie") rowne(w.jak, "prowadz", "i prowadzi jeszcze raz") rowne(w.cel, PILKA, "do piłki") czekaj(6) rowne(w.jak, "obok", "i znów podbiega") idz(V3(18, 0, 2), 0.5) rowne(w.jak, "prowadz", "ruszyli")
od(4) x.tryb, x.nr, x.ma, x.p = "boisko", 1, true, V3(0, 0, -72) for i = 1, 30 do x.u = 0.01 * i czekaj(0.5) rowne(w.mocno, false, "szczęście rośnie") end czekaj(9) rowne(w.mocno, true, "stanął z piłką") kronika.gest = {} czekaj(20) spr(table.find(kronika.gest, "wskazuje") ~= nil, "pokazuje bramkę")
x.okno = true czekaj(60) x.okno = false local bylo = s.stoi krok() spr(s.stoi - bylo < 0.1, "otwarte okno zatrzymuje zegary")
-- Two staje w nowym miejscu dopiero, gdy gracz się zatrzyma
od(1) krok() local c0 = w.cel idz(V3(4, 0, 6), 0.3) rowne(w.cel, c0, "mały krok") idz(V3(30, 0, 6), 1.5) rowne(w.jak, "obok", "gracz biegnie: Two obok") czekaj(1) rowne(w.jak, "stoj", "stanął") spr((w.cel - V3(24, 0, 0.5)).Magnitude < 1e-6, "przed kotkiem w nowym miejscu")
x.przod = V3(1, 0, 0) idz(V3(0, 0, 6), 1) czekaj(1) spr((w.cel - V3(5.5, 0, 0)).Magnitude < 1e-6, "kamera obrócona: przed nią, z lewej") -- lewa strona patrzącego w +X to −Z

---------------------------------------------------------------- zdania „na później”: w swojej chwili, raz w życiu, na tyle długo, żeby dało się przeczytać
local function gracz(f) od(1) st.samouczek, st.sila, st.gole = 0, 100, 4 st.odkryte = { krolik = true } f() czekaj(3.1) end
gracz(function() st.monety = 1000 end) czekaj(1) mowi("A NOTEBOOK!", "LEARN A SKILL!", "stać na notatnik") spr(w.strzalka == SKLEP + V3(0, 7, 0), "strzałka do sklepu") rowne(w.pomin, nil, "samo zniknie") czekaj(6) rowne(w.t1, nil, "po pięciu sekundach") rowne(table.concat(kronika.wyslij, " "), "notatnik", "zapamiętane") czekaj(30) rowne(w.t1, nil, "drugi raz już nie")
-- po pierwszym notatniku: co daje strzał, potem jak go zobaczyć; każde raz
for _, k in Katalog.SKILLE do
	if k.zawsze or k.gole or k.premium then continue end
	gracz(function() st.notesy, st.skille, st.skill = {}, { [k.id] = 1 }, k.id s:zdarzenie("skill", k.id) end) czekaj(1)
	mowi("X" .. tostring(k.szczescie) .. " LUCK FOR PETS", "+" .. Liczby.skrot(k.sila) .. " KICK POWER!", "co daje " .. k.id) czekaj(8) mowi("SCORE A GOAL", "TO SEE YOUR SKILL!", "jak zobaczyć " .. k.id) spr(w.strzalka == x.pilka + V3(0, 2.4, 0), "strzałka na piłkę") x.ma = true krok() rowne(w.t1, nil, "ma piłkę, więc wie") x.ma = false czekaj(12) rowne(w.t1, nil, "tylko raz") rowne(table.concat(kronika.wyslij, " "), "skill popis", "serwer wie o obu")
end
gracz(function() st.skille, st.skill = { klebek = 1 }, "zwykly" s:zdarzenie("skill", "klebek") end) czekaj(1) mowi("EQUIP YOUR SKILL", "IN THE BACKPACK!", "wybrał OK") rowne(w.swieci, "plecak", "świeci plecak") st.skill = "klebek" krok() rowne(w.t1, nil, "założył") czekaj(4) rowne(w.t1, "X" .. tostring(Katalog.wg.SKILLE.klebek.szczescie) .. " LUCK FOR PETS", "założony, więc co daje")
gracz(function() st.skille, st.skill = { klebek = 1 }, "klebek" end) czekaj(9) rowne(w.t1, nil, "bez otwierania notatnika nic") s:zdarzenie("skill", "klebek") x.tryb = "zamach" krok() x.tryb = "lobby" czekaj(9) rowne(w.t1, nil, "już strzelił, więc widział")
gracz(function() zwierzak(st, "krolik", 2) zwierzak(st, "krolik", 2) for _, p in st.zagroda do p.wariant, p.rozmiar = "zwykly", "normal" end end) czekaj(1) mowi("TWO THE SAME PETS?", "MERGE THEM!", "pierwsza para") rowne(w.swieci, "plecak", "świeci plecak") table.remove(st.zagroda) krok() rowne(w.t1, nil, "połączył") czekaj(9) rowne(w.t1, nil, "nie ma pary")
gracz(function() st.monety = 1000 end) czekaj(1) st.notesy = { "notes1" } krok() rowne(w.t1, nil, "kupił od razu") st.notesy = {} czekaj(5) rowne(w.t1, "A NOTEBOOK!", "nie zdążył przeczytać, więc jeszcze raz")
gracz(function() st.monety = 999 end) czekaj(5) rowne(w.t1, nil, "jeszcze nie stać") gracz(function() st.monety, st.skille = 5000, { klebek = 1 } end) czekaj(5) rowne(w.t1, nil, "ma już skill") gracz(function() st.monety, x.zajete = 5000, true end) czekaj(9) rowne(w.t1, nil, "na środku stoi coś ważniejszego") x.zajete = false czekaj(1) rowne(w.t1, "A NOTEBOOK!", "zrobiło się spokojnie")
gracz(function() st.odkryte = { krolik = true, zaba = true } end) czekaj(3) rowne(w.t1, nil, "dwa zwierzaki") st.odkryte.kaczka = true czekaj(1) mowi("COLLECT THEM ALL!", "OPEN THE INDEX!", "trzeci zwierzak") rowne(w.swieci, "index", "INDEX świeci") x.okno = true krok() rowne(w.t1, nil, "otworzył INDEX") x.okno = false czekaj(20) rowne(w.t1, nil, "więc już wie") rowne(table.concat(kronika.wyslij, " "), "index", "zapamiętane mimo krótkiej chwili")
gracz(function() st.monety, st.skille = 1000, { bracia = 1 } end) czekaj(1) rowne(w.t1, "A NOTEBOOK!", "strzał za gole to jeszcze nie notatnik")
-- następna nagroda za gole: ta z listy, której gracz jeszcze nie ma, bohater albo strzał. Lista rośnie z odcinkami, więc test sprawdza każdą, która przychodzi po dziesiątym golu
for i, b in NAG do
	local imie, kiedy = tytul(b), (if b.bohater then "JOINS AT " else "YOURS AT ") .. Liczby.skrot(b.gole) .. " GOALS!"
	for _, t in { imie, kiedy } do spr(Interfejs.B.szer(t, D.PX) + 2 * D.PX <= D.DLUGI, "za długi wiersz: " .. t) end
	if b.gole <= S.gole then continue end
	gracz(function() st.gole = S.gole - 1 nagrody(i - 1) end) czekaj(3) rowne(w.t1, nil, "dziewięć goli") st.gole = b.gole - 1 czekaj(1) mowi(imie, kiedy, "od dziesiątego gola") rowne(w.swieci, "nagrody", "świeci licznik, który otwiera okno nagród") czekaj(20) rowne(table.concat(kronika.wyslij, " "), "bohater", "raz")
	gracz(function() st.gole = b.gole - 1 nagrody(i - 1) x.tryb, x.nr = "boisko", 1 end) czekaj(1) mowi(imie, kiedy, "na boisku to samo") rowne(w.swieci, nil, "ale licznika tam nie ma, więc nic nie świeci")
	gracz(function() st.gole = b.gole nagrody(i - 1) end) czekaj(5) rowne(w.t1, nil, "przyjdzie przy najbliższym golu, więc wołać nie trzeba: " .. b.id)
end
gracz(function() st.gole = 1e4 nagrody(#NAG) end) czekaj(5) rowne(w.t1, nil, "są już wszystkie")
gracz(function() st.gole = S.gole nagrody(NAST - 1) end) czekaj(1) rowne(w.t1, tytul(NAG[NAST]), "zapowiedź") nagrody(#NAG) krok() rowne(w.t1, nil, "właśnie przyszła ostatnia: zdanie znika")
gracz(function() nagrody(NAST - 1) st.gole, st.monety, st.odkryte, st.poznane = S.gole, 1000, { a = true, b = true, c = true }, {} end) local razem = {} czekaj(60, function() if w.t1 and razem[#razem] ~= w.t1 then table.insert(razem, w.t1) end end) rowne(table.concat(razem, " "), "A NOTEBOOK! COLLECT THEM ALL! " .. tytul(NAG[NAST]), "po kolei, z przerwą") rowne(table.concat(kronika.wyslij, " "), "notatnik index bohater", "trzy zdania")
-- na boisku: ruletka po stracie i gol do wystukania, w każdej krainie
gracz(function() x.tryb, x.nr, x.ma = "boisko", 1, true end) czekaj(5) rowne(w.t1, nil, "bez straty nic") x.ma = false s:zdarzenie("strata") czekaj(2) rowne(w.t1, nil, "bez piłki ruletka nie działa") x.ma = true krok() rowne(w.t1, "PRESS Q TO SPIN", "znów z piłką") czekaj(1) x.ma = false krok() rowne(w.t1, nil, "stracił od razu") x.ma = true czekaj(4) rowne(w.t1, "PRESS Q TO SPIN", "za krótko, więc jeszcze raz") czekaj(5) rowne(w.t1, nil, "koniec") x.ma = false s:zdarzenie("strata") czekaj(1) x.ma = true czekaj(9) rowne(w.t1, nil, "raz w życiu")
gracz(function() x.tryb, x.nr, x.ma, x.u, st.sila = "boisko", 2, true, 0.2, 2500 end) czekaj(4) rowne(w.t1, nil, "za wcześnie na strzał") x.u = 0.4 krok() mowi("ALMOST! SHOOT,", "THEN TAP TAP TAP!", "dalsza kraina") strzal(false) krok() rowne(w.t1, nil, "po strzale") gracz(function() x.tryb, x.nr, x.ma, x.u, st.sila = "boisko", 2, true, 1, 1500 end) czekaj(6) rowne(w.t1, nil, "za słaby nawet na stukanie")
-- po SKIP dłuższa cisza: inaczej wyglądałoby, że SKIP nie zadziałał
od(6) st.monety = 5000 czekaj(5) rowne(w.t1, "ONE MORE GOAL", "w samouczku czeka") s:pomin() st.samouczek = 0 czekaj(9.5) rowne(w.t1, nil, "chwilę po SKIP cicho") czekaj(2) rowne(w.t1, "A NOTEBOOK!", "potem zdania w swojej chwili")

---------------------------------------------------------------- losowe klikanie: stan i sytuacja skaczą, zasady z `krok` mają trzymać się zawsze
math.randomseed(7)
local los = math.random
local TRYBY = { "lobby", "lobby", "trening", "boisko", "boisko", "boisko", "zamach", "scena", "otwieranie", "pasy", "notatnik" }
for proba = 1, 60 do
	od(los(1, 6))
	for _ = 1, 60 do
		local co = los(1, 14)
		if co <= 3 then
			x.tryb = TRYBY[los(1, #TRYBY)]
			local pasy = x.tryb == "boisko" or x.tryb == "zamach" or x.tryb == "scena" or x.tryb == "otwieranie"
			x.nr = if pasy then los(1, 11) else 0
			x.ma = pasy and los() < 0.6
			x.u = if pasy then los() else 0
		elseif co == 4 then st.sila = math.floor(10 ^ (los() * 6))
		elseif co == 5 then st.gole += 1 if st.gole == 2 then zwierzak(st, TWO.id, 2) st.samouczek = 0 end
		elseif co == 6 then st.monety = los(0, 3000)
		elseif co == 7 then s:zdarzenie(({ "kop", "traf", "strata", "obrot" })[los(1, 4)])
		elseif co == 8 then x.okno = los() < 0.4
		elseif co == 9 then x.kolo, x.zajete, x.czeka = los() < 0.3, los() < 0.3, x.ma and los() < 0.3
		elseif co == 10 then x.dotyk, x.pad = los() < 0.5, los() < 0.5
		elseif co == 11 then if los() < 0.1 then s:pomin() st.samouczek = 0 end
		elseif co == 12 then st.odkryte["z" .. los(1, 9)] = true
		elseif co == 13 then if los() < 0.15 then st.samouczek, st.gole, st.sila, st.poznane, st.zagroda, st.plecak = 1, 0, 0, {}, {}, {} table.clear(kronika.wyslij) end
		else x.p = V3(los(-60, 60), 0, los(-300, 60)) end
		czekaj(los() * 6)
	end
	local raz = {} for _, id in kronika.wyslij do spr(not raz[id], "dwa razy to samo do serwera: " .. id) raz[id] = true end
end
for _, k in Katalog.STREFY do for _, t in { "FOR " .. k.nazwa .. "!", "NEXT: " .. Liczby.skrot(k.sila) .. " POWER" } do spr(Interfejs.B.szer(t, D.PX) + 2 * D.PX <= D.DLUGI, "za długi wiersz: " .. t) end end
local n = 0 for _ in teksty do n += 1 end
print(("logika: %d sprawdzeń, %d różnych wierszy"):format(ile, n))
--@plik narzedzia/podglad/samouczek_ekran.luau
--@plik narzedzia/podglad/samouczek_gra.luau
print(("razem %d sprawdzeń"):format(ile))
print("TEST OK")
