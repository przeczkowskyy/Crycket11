-- test koła próby (klient/Interfejs/Proba.luau) bez Studia: wejście, przerwy między próbami, chowanie się i miejsce na ekranie. Na końcu ma być „TEST OK”
-- python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/proba_test.luau <folder na wynik>
local st = { monety = 10950, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = { bramka03 = true }, bramka = "bramka03", notesy = { "notes1" }, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, strefa = nil, dochod = 1450 }
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
local hud, proba, KON = Interfejs.hud, Interfejs.proba, Interfejs.B.konteksty
local UIS, Q = game:GetService("UserInputService"), Katalog.TRENING.proba
local START, KOP, OKRES = 0.45, 0.36, Katalog.TRENING.odstep
local UT = Enum.UserInputType
local function rowne(a, b, co) if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local function spr(tak, co) if not tak then error(co, 2) end end

local od, kopy = nil, 0
local srodek, pilka = Vector3.new(0, 2.6, 0), Vector3.new(1.5, 0.9, -1.2)
local serwer = { od = 0, podw = 0, razy = 2, przyjete = 0, odmowy = 0 } -- zasada z serwer/Akcje.luau
local zlote, wszystkie, bezZlota, odstepy = 0, 0, 0, {}
proba.naTraf = function(_, lapka)
	if serwer.od < Q.co[1] then
		serwer.odmowy += 1
		return proba:odmowa()
	end
	table.insert(odstepy, serwer.od)
	serwer.od, serwer.podw, serwer.przyjete = 0, Q.podwojne, serwer.przyjete + 1
	serwer.razy = if lapka then 4 else 2
end
local function klatka(dt)
	czas(dt or 1 / 60)
	if od and T >= od + START + kopy * OKRES + KOP then
		kopy += 1
		local razy = proba:kop(od + START + kopy * OKRES + KOP)
		rowne(razy, if serwer.podw > 0 then serwer.razy else 1, "klient i serwer liczą tak samo")
		serwer.od += 1
		serwer.podw = math.max(0, serwer.podw - 1)
		wszystkie += 1
		if razy >= 2 then zlote += 1 else bezZlota += 1 end
	end
	proba:gdzie(srodek, pilka, 0.9)
	Interfejs.klatka(T, 1 / 60)
end
local function doChwili(f, co) for _ = 1, 6000 do if f() then return end klatka() end error("nie nadeszło: " .. (co or "?"), 2) end
local function poCzasie(s) local k = T + s doChwili(function() return T >= k - 1e-6 end) end
local function trening() od, kopy = T, 0 proba:start(od + START + KOP) end
local function koniec() proba:stop() od = nil end
local function kolo() -- czeka na nowe koło
	doChwili(function() return not (proba.k and (proba.k.widac or proba.k.wynik)) end, "stare koło znika")
	doChwili(function() return proba.k and proba.k.widac end, "nowe koło")
	return proba.k
end
local function wPolu(k) doChwili(function() return proba:teraz() >= (k.a + k.b) / 2 end, "środek pola") end
local function mysz(zajete, guzik) UIS.InputBegan:Fire({ UserInputType = guzik or UT.MouseButton1, Position = Vector3.new(300, 200, 0) }, zajete or false) end
local function palec(x, y, zajete) local w = { UserInputType = UT.Touch, Position = Vector3.new(x, y, 0) } UIS.InputBegan:Fire(w, zajete or false) return w end
local function przesun(w, x, y) w.Position = Vector3.new(x, y, 0) UIS.InputChanged:Fire(w, false) end
local function pusc(w) UIS.InputEnded:Fire(w, false) end
local function naKole(dx, dy, zajete) -- palec na tarczy: przesunięcie od środka w promieniach koła
	local rog = proba.swiat.AbsolutePosition
	return palec(proba.x + rog.X + dx * proba.d / 2, proba.y + rog.Y + dy * proba.d / 2, zajete)
end

math.randomseed(5)
ekran(667, 375, true, false)
Interfejs.ekran("lobby")
hud:rada("TRAIN TO 6000 POWER TO BEAT LUCKY FORTRESS")
kamera.CFrame, kamera.FieldOfView = CFrame.lookAt(Vector3.new(0, 12, 24), Vector3.new(0, 4.2, 0)), 50
---------------------------------------------------------------- przed treningiem i w pierwszej chwili koła
klatka() mysz() rowne(proba.k, nil, "bez treningu nie ma próby")
trening()
rowne(KON.Proba.Enabled, false, "klawisze próby śpią, dopóki koła nie widać")
local k = kolo()
spr(kopy >= 2 and kopy < Q.co[1], "pierwsze koło wyskakuje po dwóch albo trzech kopnięciach")
spr(k.latwa and proba.podpis.Visible and proba.podpis.Text == "TAP ON PAW = x4", "pierwsza próba łatwa, z podpisem: " .. proba.podpis.Text)
spr(k.b - k.a > 0.35 and k.czas > 1.8, "pierwsza próba: większe pole i wolniej")
rowne(KON.Proba.Enabled, true, "klawisze próby działają przy kole")
mysz() rowne(k.wynik, nil, "klik w chwili, gdy koło wyskakuje, nic nie znaczy") rowne(k.wczesnie, nil, "ani podpowiedzi")
---------------------------------------------------------------- mysz
poCzasie(0.4) mysz() spr(k.wynik == nil and k.wczesnie == T, "nowicjusz za wcześnie: podpowiedź, nie pudło") klatka() rowne(proba.podpis.Text, "WAIT FOR PAW!", "podpowiedź")
wPolu(k)
mysz(true) rowne(k.wynik, nil, "klik w przycisk HUD to nie próba")
mysz(false, UT.MouseButton2) rowne(k.wynik, nil, "prawy przycisk obraca kamerę")
mysz(false, UT.MouseMovement) rowne(k.wynik, nil, "ruch myszy")
klatka() rowne(proba.podpis.Text, "NOW!", "teraz")
rowne(kopy, Q.co[1], "klik pada po czwartym kopnięciu") mysz() rowne(k.wynik, "traf", "klik w polu") rowne(proba.podw, Q.podwojne, "złote kopnięcia") rowne(proba.seria, 1, "seria")
mysz() rowne(proba.seria, 1, "drugi klik w to samo koło nic nie daje") rowne(KON.Proba.Enabled, false, "klawisze od razu wolne")
klatka() spr(proba.przySile.o.Visible and proba.brawo.Visible, "znaczki i napis") rowne(proba.brawo.Text, "PERFECT! x4", "w łapkę") rowne(proba.przySile.n.Text, "x4", "znaczek przy sile")
---------------------------------------------------------------- klawisz i pad
k = kolo() wPolu(k) KON.Proba.Traf.Pressed:Fire() rowne(k.wynik, "traf", "spacja, E albo przycisk pada") rowne(proba.seria, 2, "seria 2") klatka() rowne(proba.ciag.Text, "2 IN A ROW!", "napis serii")
KON.Proba.Traf.Pressed:Fire() rowne(proba.seria, 2, "klawisz po kole")
k = kolo() rowne(k.latwa, false, "po dwóch trafieniach zwykła próba") rowne(proba.podpis.Visible, false, "już bez podpisu") spr(math.abs(k.czas - Q.czas) < 1e-6 and math.abs(k.b - k.a - Q.pole) < 1e-6, "liczby z Katalogu")
---------------------------------------------------------------- palec
wPolu(k) local w = naKole(0, 0) rowne(k.wynik, nil, "palec czeka: klik czy kamera?") przesun(w, w.Position.X + 5, w.Position.Y + 3) klatka() klatka() pusc(w) rowne(k.wynik, "traf", "dotknięcie") -- drgnięcie 6 px
local przed, seria = proba.podw, proba.seria
k = kolo() wPolu(k) w = naKole(-0.3, 0) przesun(w, w.Position.X + 30, w.Position.Y) pusc(w) rowne(k.wynik, nil, "przeciągnięcie palcem to kamera, nie klik")
poCzasie(0.05) rowne(k.wynik, nil, "po przeciągnięciu nic")
w = palec(100, 300, true) poCzasie(0.02) pusc(w) rowne(k.wynik, nil, "gałka i przyciski (zajęte) to nie klik")
doChwili(function() return k.wynik end) rowne(k.wynik, "brak", "bez kliku koło samo mija") rowne(proba.seria, 0, "seria od nowa") spr(serwer.podw == proba.podw, "brak kliku nie zabiera złotych")
k = kolo() doChwili(function() return proba:teraz() >= k.b - 0.03 end) w = naKole(0.1, 0.5) doChwili(function() return k.wynik end) -- trzyma palec: liczy się chwila dotknięcia, choć piłka już wyjechała z pola
rowne(k.wynik, "traf", "przytrzymany palec") spr(T - w.Position.X * 0 <= T and proba.palec == nil, "palec rozliczony") pusc(w) rowne(proba.seria, 1, "puszczenie nie liczy się drugi raz")
k = kolo() wPolu(k) w = naKole(-0.4, 0.4) local w2 = palec(500, 100) przesun(w2, 540, 100) pusc(w2) rowne(k.wynik, nil, "drugi palec nie psuje pierwszego") pusc(w) rowne(k.wynik, "traf", "pierwszy palec trafia")
-- obok koła kciuk leży i zaraz obróci kamerę: liczy się tylko krótkie stuknięcie, a koło pod nim kręci się dalej
k = kolo() proba.wprawa = 1 wPolu(k) w = palec(560, 150) local uB = proba:teraz() poCzasie(0.08) spr(k.wynik == nil and proba:teraz() > uB, "palec obok koła jeszcze nic nie znaczy") pusc(w) rowne(k.wynik, "traf", "krótkie stuknięcie obok koła")
k = kolo() wPolu(k) w = palec(560, 150) poCzasie(0.6) pusc(w) spr(k.wynik ~= "traf" and k.wynik ~= "pudlo", "palec oparty obok koła to nie klik") doChwili(function() return k.wynik end) rowne(k.wynik, "brak", "koło mija samo")
k = kolo() proba.wprawa = 1 wPolu(k) w = palec(560, 150) przesun(w, 590, 150) pusc(w) rowne(k.wynik, nil, "obrót kamery obok koła") w = palec(560, 150, true) pusc(w) rowne(k.wynik, nil, "przycisk obok koła") w = palec(560, 150) w2 = naKole(0.2, 0.2) pusc(w2) rowne(k.wynik, "traf", "palec na kole liczy się też wtedy, gdy drugi leży obok") seria = proba.seria pusc(w) rowne(proba.seria, seria, "a ten drugi już nic nie zmienia")
k = kolo() wPolu(k) w = naKole(-0.95, 0.2, true) pusc(w) rowne(k.wynik, "traf", "brzeg koła na polu gałki też łapie palec")
k = kolo() doChwili(function() return proba:teraz() >= 0.98 end) w = palec(560, 150) poCzasie(0.15) rowne(k.wynik, nil, "koło czeka na wynik stuknięcia") poCzasie(0.3) rowne(k.wynik, "brak", "ale nie dłużej niż chwilę") pusc(w)
proba.wprawa = 1
---------------------------------------------------------------- łapka ×4, reszta złota ×2
k = kolo() doChwili(function() return proba:teraz() >= k.a + 0.01 end) mysz() rowne(k.wynik, "traf", "brzeg złota") rowne(proba.razy, 2, "brzeg złota to ×2") klatka() rowne(proba.brawo.Text, "GREAT! x2", "napis przy ×2") rowne(proba.przySile.n.Text, "x2", "znaczek ×2")
k = kolo() wPolu(k) klatka() spr(k.naLapce and proba.lapka.Size ~= proba.lapkaW, "łapka rośnie, gdy piłka jest na niej") mysz() rowne(proba.razy, 4, "łapka to ×4")
k = kolo() rowne(proba.lapka.Size, proba.lapkaW, "nowa łapka ma zwykłą wielkość") doChwili(function() return proba:teraz() >= k.b - 0.02 end) mysz() rowne(proba.razy, 2, "za łapką znów ×2")
---------------------------------------------------------------- pudło niczego nie zabiera
k = kolo() poCzasie(0.3) przed = proba.podw mysz() rowne(k.wynik, "pudlo", "za wcześnie") rowne(proba.podw, przed, "pudło nie zabiera złotych") rowne(proba.seria, 0, "seria po pudle")
poCzasie(0.2) spr(proba.o.Visible and proba.podpis.Visible and proba.podpis.Text == "TOO EARLY!" and hud.zajete(), "pudło widać: " .. proba.podpis.Text) poCzasie(0.3) spr(not proba.o.Visible and proba.podpis.Visible, "koło już zwinięte, napis jeszcze jest") poCzasie(0.3) spr(not proba.podpis.Visible and not hud.zajete(), "napis zgasł")
k = kolo() spr(k.latwa and k.czas < 1.4, "po pudle koło trochę wolniejsze") doChwili(function() return proba:teraz() > k.b + 2 * Q.luz end) if not k.wynik then mysz() rowne(k.wynik, "pudlo", "za późno") klatka() rowne(proba.podpis.Text, "TOO LATE!", "napis po czasie") end
---------------------------------------------------------------- okno, koniec treningu, wejście na pas, odmowa serwera
k = kolo() wPolu(k) Interfejs.otworz("plecak") klatka() spr(proba.k == nil and not proba.o.Visible and not proba.podpis.Visible and not KON.Proba.Enabled, "okno chowa koło")
mysz() KON.Proba.Traf.Pressed:Fire() poCzasie(3) rowne(proba.o.Visible, false, "przy oknie nie ma prób") rowne(proba.podw, serwer.podw, "kopnięcia przy oknie liczą się dalej")
KON.Okno.Zamknij.Pressed:Fire() poCzasie(0.4) k = kolo() wPolu(k) mysz() rowne(k.wynik, "traf", "po zamknięciu okna próba wraca")
klatka() Interfejs.otworz("plecak") poCzasie(1) KON.Okno.Zamknij.Pressed:Fire() k = kolo() wPolu(k) mysz() rowne(k.wynik, "traf", "okno zaraz po trafieniu") rowne(serwer.odmowy, 0, "serwer niczego nie odrzucił")
poCzasie(1) local zostalo = proba.podw koniec() klatka() spr(zostalo > 0 and not proba.przySile.o.Visible and not proba.brawo.Visible, "koniec treningu chowa wszystko")
poCzasie(5) rowne(proba.podw, zostalo, "reszta złotych czeka") trening() klatka() rowne(proba.przySile.o.Visible, true, "i wraca w następnym treningu")
k = kolo() spr(KON.Lobby.Enabled and KON.Proba.Enabled and not KON.Proba.Sink, "klawisz 1 i plecak działają też przy kole")
koniec() klatka() spr(not proba.o.Visible and not KON.Proba.Enabled, "klawisz 1 w trakcie koła: koło znika") mysz() rowne(proba.k, nil, "klik po końcu")
trening() k = kolo() wPolu(k) mysz() klatka() koniec() proba:zeruj() serwer.podw = 0 rowne(proba.podw, 0, "wejście na pas zeruje")
trening() k = kolo() wPolu(k) mysz() proba:odmowa() serwer.podw = 0 klatka() spr(proba.podw == 0 and not proba.przySile.o.Visible, "odmowa serwera gasi ×2") koniec() proba:zeruj()
---------------------------------------------------------------- kto trafia zawsze: ×2 bez dziur, serwer nic nie odrzuca (różna liczba klatek na sekundę)
serwer.od, serwer.przyjete, zlote, wszystkie, bezZlota, odstepy, od = 0, 0, 0, 0, 0, {}, nil
trening()
for i = 1, 400 do
	k = kolo()
	local cel, dt = k.a + (k.b - k.a) * math.random(), 1 / math.random(25, 144)
	while proba:teraz() < cel do klatka(dt) end
	if not k.wynik then mysz() end
	rowne(k.wynik, "traf", "próba " .. i)
	if i == 1 then bezZlota = 0 end
end
rowne(bezZlota, 0, "po pierwszym trafieniu wszystkie kopnięcia złote") rowne(serwer.przyjete, 400, "serwer przyjął wszystko") rowne(serwer.odmowy, 0, "bez odmów")
local ile = {} for i = 2, #odstepy do ile[odstepy[i]] = (ile[odstepy[i]] or 0) + 1 end
spr(ile[4] and ile[5] and ile[6] and not ile[3] and not ile[7], "przerwy 4–6 kopnięć")
print(("400 trafień z rzędu: %d kopnięć, przerwy 4/5/6: %d/%d/%d"):format(wszystkie, ile[4], ile[5], ile[6]))
koniec()
---------------------------------------------------------------- awans: „LEVEL N!” stoi w miejscu koła, więc nigdy nie pokazują się razem, a każdy awans i tak zostaje pokazany
st.poziom, st.xp, st.xpMax = 1, 0, 10
Interfejs.stan(st, st)
local krzyk, awanse, pokazane, czekal, razem, awansOd = hud.krzykT, 0, 0, 0, 0, nil
trening()
for i = 1, 60 * 400 do
	local kopyB, zloteB = kopy, zlote
	klatka()
	if kopy > kopyB then
		st.xp += if zlote > zloteB then 2 else 1
		if st.xp >= st.xpMax then
			st.xp -= st.xpMax
			st.poziom += 1
			awanse, awansOd = awanse + 1, T
		end
		Interfejs.stan(st, st)
	end
	k = proba.k
	if k and k.widac and not k.wynik and kopy % 4 > 0 and proba:teraz() >= (k.a + k.b) / 2 then mysz() end -- trafia mniej więcej trzy razy na cztery
	local level = krzyk.Visible and krzyk.Text:sub(1, 5) == "LEVEL"
	razem = if level and (proba.o.Visible or proba.brawo.Visible or proba.podpis.Visible) then razem + 1 else 0
	spr(razem <= 1, "LEVEL na kole próby albo na PERFECT")
	if level and awansOd and krzyk.Text == "LEVEL " .. st.poziom .. "!" then pokazane, czekal, awansOd = pokazane + 1, math.max(czekal, T - awansOd), nil end
end
spr(awanse > 40 and pokazane >= awanse - 1 and czekal < 3.5, ("awanse %d, pokazane %d, najdłużej czekał %.2f s"):format(awanse, pokazane, czekal))
print(("awanse w treningu: %d, pokazane %d, napis czekał najwyżej %.2f s"):format(awanse, pokazane, czekal))
koniec()
---------------------------------------------------------------- pasek po kupnie nowej bramki: jedno kopnięcie daje wiele poziomów, a przy awansie co kopnięcie napis nie wyskakuje pięć razy pod rząd
do
	local function stan(poziom, xp) st.poziom, st.xp, st.xpMax = poziom, xp, Wzory.xpMax(poziom) Interfejs.stan(st, st) end
	local function razNapis() return krzyk.Visible and krzyk.Text:sub(1, 5) == "LEVEL" end
	koniec()
	stan(1, 0) klatki(300)
	local p, x = Wzory.awansuj(1, 0, 600000)
	stan(p, x)
	rowne(hud.pasek.plusT.Text, "+600K", "ile przybyło, także przez wiele poziomów")
	local ile, byl, zera, bylo = 0, false, 0, hud.pasek.x
	for _ = 1, 240 do
		klatki(1)
		local w = razNapis()
		if w and not byl then ile += 1 end
		if hud.pasek.x < bylo then zera += 1 end
		byl, bylo = w, hud.pasek.x
	end
	rowne(ile, 1, "przeskok o wiele poziomów: jeden napis") rowne(zera, 1, "pasek dobija do końca raz") rowne(krzyk.Text, "LEVEL " .. p .. "!", "napis z właściwym poziomem")
	rowne(hud.pasek.poziom, p, "pasek na właściwym poziomie") rowne(hud.pasek.x, x / Wzory.xpMax(p), "i we właściwym miejscu") rowne(hud.pasek.plusT.Visible, false, "„+600K” zgasło")
	ile, byl = 0, false
	for i = 1, 22 do -- poziom przy każdym kopnięciu przez 20 s
		stan(p + i, 5)
		for _ = 1, 54 do klatki(1) local w = razNapis() if w and not byl then ile += 1 end byl = w end
	end
	klatki(300)
	spr(ile >= 3 and ile <= 6, "22 awanse w 20 s: napisów " .. ile)
	rowne(krzyk.Text, "LEVEL " .. p + 22 .. "!", "ostatni napis to ostatni poziom")
	for _, y in { { 1010, 1.2e6 }, { 118, 645 }, { 9999, 1e9 } } do -- napisy na pasku się nie stykają
		stan(y[1], y[2]) klatki(120)
		spr(Interfejs.B.szer(hud.pasek.lewyT.Text, 3) + Interfejs.B.szer(hud.pasek.prawyT.Text, 3) + 29 <= hud.pasek.szer, "napisy paska na poziomie " .. y[1] .. ": " .. hud.pasek.prawyT.Text)
	end
end
---------------------------------------------------------------- miejsce na ekranie: różne telefony, tablet, komputer; kamera bliżej, dalej i z boku
local najmn, najw = 1e9, 0
for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 932, 430, true }, { 1024, 768, true }, { 1280, 720, false }, { 1366, 768, false }, { 1920, 1080, false }, { 2560, 1440, false } } do
	ekran(e[1], e[2], e[3], false)
	for _, zoom in { 12, 18, 26, 36, 44 } do for _, kat in { 0, 1.2, 2.6, -1.5 } do for _, gora in { 0.15, 0.45, 1.0 } do
		local cel = Vector3.new(0, 4.2, 0)
		kamera.CFrame, kamera.FieldOfView = CFrame.lookAt(cel + zoom * Vector3.new(math.sin(kat) * math.cos(gora), math.sin(gora), math.cos(kat) * math.cos(gora)), cel), 50
		proba:zeruj() proba.wprawa, serwer.podw = 0, 0 trening() k = kolo() poCzasie(0.3)
		local rog, W = proba.swiat.AbsolutePosition, ("%d×%d zoom %d kąt %.1f góra %.2f"):format(e[1], e[2], zoom, kat, gora)
		local r, x, y = proba.d / 2, proba.x + rog.X, proba.y + rog.Y
		najmn, najw = math.min(najmn, proba.d * 228 / 236), math.max(najw, proba.d / e[2])
		spr(proba.d * 228 / 236 >= 110, W .. ": za małe koło " .. proba.d)
		spr(proba.x - r >= 0 and proba.x + r <= e[1] and proba.y - r >= 0 and proba.y + r <= e[2], W .. ": koło wychodzi poza ekran")
		local pod = proba.podpis
		spr(pod.AbsolutePosition.Y - rog.Y >= 0 and pod.AbsolutePosition.X >= 0, W .. ": podpis poza ekranem")
		for _, n in { "Sloty", "Pasek", "Plecak", "Monety", "Sila", "Rada" } do -- zachęty przy straganie w treningu nie ma (init.client: krokLobby)
			local o = PG.Crycket11.Hud:FindFirstChild(n)
			if o and o.Visible then
				local p, s = o.AbsolutePosition, o.AbsoluteSize
				local dx, dy = math.max(p.X - x, 0, x - p.X - s.X), math.max(p.Y - y, 0, y - p.Y - s.Y)
				spr(dx * dx + dy * dy >= (r * 228 / 236 - 2) ^ 2, W .. ": koło na elemencie " .. n .. (" (koło %.0f, %.0f r %.0f; element %.0f, %.0f, %.0f × %.0f)"):format(x, y, r, p.X, p.Y, s.X, s.Y))
			end
		end
		koniec()
	end end end
end
---------------------------------------------------------------- „TAP TAP TAP!!!”: liczenie stuknięć i cała dogrywka z init.client, z prawdziwym ekranem i udawaną sceną
do
	local tapy, SK = Interfejs.tapy, Interfejs.B.konteksty.Scena
	local KT = Interfejs.B.konteksty.Tapy
	local TAP = Katalog.STRZAL.tap
	local mn = PG.Crycket11.Tapy
	local pominB = PG.Crycket11.Scena.Pomin
	local function palec(x, y) UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, Position = Vector3.new(x or 300, y or 200, 0) }, false) end
	local function mysza() UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, Position = Vector3.new(300, 200, 0) }, true) end
	ekran(667, 375, true, false)
	Interfejs.ekran("scena") klatki(2)
	-- poza oknem nic się nie liczy
	palec() mysza() rowne(tapy.ile, 0, "stuknięcie poza oknem") rowne(mn.Visible, false, "pasek poza oknem") rowne(KT.Enabled, false, "klawisze poza oknem")
	-- każdy palec osobno, mysz, klawisz; nic ponad to, co uzna serwer
	local moc, slabo, stuki = 0, 0, 0
	tapy.naStuk, tapy.naMoc, tapy.naSlabo = function() stuki += 1 end, function() moc += 1 end, function() slabo += 1 end
	tapy:start(8, TAP.okno) klatki(30)
	palec(100, 100) palec(300, 200) palec(500, 300) rowne(tapy.ile, 3, "trzy palce naraz")
	mysza() KT.Stuk.Pressed:Fire() rowne(tapy.ile, 5, "mysz i klawisz") rowne(stuki, 5, "naStuk") rowne(mn.Visible, true, "pasek widać") rowne(KT.Enabled, true, "klawisze w oknie")
	palec() palec() rowne(tapy.faza, "tap", "jeszcze nie dobite") palec() rowne(tapy.faza, "moc", "dobite") rowne(moc, 1, "naMoc raz") rowne(tapy.postep, 1, "pasek pełny")
	palec() rowne(tapy.ile, 8, "po dobiciu już nie liczy") klatki(400) rowne(moc + slabo, 1, "po dobiciu czas nie woła porażki") rowne(mn.Visible, false, "pasek zniknął")
	tapy:start(200, TAP.okno)
	for _ = 1, 60 do klatki(1) for _ = 1, 10 do palec() end end
	spr(tapy.ile <= 1.3 * TAP.naSekunde and tapy.ile >= 0.9 * TAP.naSekunde, "granica stuknięć na sekundę: " .. tapy.ile)
	klatki(200) rowne(tapy.faza, "slabo", "czas minął") rowne(slabo, 1, "naSlabo raz")
	tapy:stop() rowne(tapy.faza, nil, "po stop") rowne(KT.Enabled, false, "po stop klawisze wolne") palec() rowne(tapy.ile < 200, true, "po stop nie liczy")
	-- pasek w ekranie i nie na planszach (667 × 375: między nimi u dołu zostaje ok. 170–430)
	for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true }, { 1280, 720, false }, { 1920, 1080, false } } do
		ekran(e[1], e[2], e[3], false) klatki(3)
		tapy:start(10, TAP.okno) klatki(20)
		local p, z = mn.AbsolutePosition, mn.AbsoluteSize
		local rog = PG.Crycket11.AbsolutePosition
		local x, y = p.X - rog.X, p.Y - rog.Y
		spr(x >= 0 and y >= 0 and x + z.X <= e[1] and y + z.Y <= e[2], ("pasek stukania w ekranie %d×%d: %.0f, %.0f, %.0f × %.0f"):format(e[1], e[2], x, y, z.X, z.Y))
		if e[1] == 667 then spr(x >= 165 and x + z.X <= 435, ("pasek stukania na planszy: %.0f–%.0f"):format(x, x + z.X)) end
		tapy:stop()
	end
	ekran(667, 375, true, false) klatki(3)

	-- droga klienta: prawdziwe `dogrywka` z init.client; scena, dźwięk i serwer udawane
	local TAPY = { [false] = { od = 6.25, do_ = 7.15, zamiana = 7.34 }, [true] = { od = 0.84, do_ = 0.93, zamiana = 0.94 } }
	local para, g, proba, graDzwiek, czasSceny
	local min, max = math.min, math.max
	local function mix(a, b, x) return a + (b - a) * x end
	local sila, zamian, wyslane, slowa, muzyka
	local Skladanka = { sily = function(_, a) sila = a end, dogrywka = function(_, s) slowa = s end, zamien = function(p) zamian += 1 return p.drugi end }
	local Dzwiek = { tap = function() end, przygotuj = function(_, _, gol) muzyka = gol end }
	local odpowiedz -- () → ok, wynik; może czekać
	local Stan = { akcja = function(n, ile) table.insert(wyslane, n .. ile) return odpowiedz() end }
	--@kawalek zrodla/klient/init.client.luau|local MOC, SLABO, CIERPLIWOSC|local function skill(dt)
	local function scena(co) -- co: { szybko, naS (stuknięcia na sekundę), serwer = funkcja, proba, tap = false: serwer nie dał dogrywki, spoznia } → para na końcu, ile sekund trwało
		local tempo = { TAP = TAPY[co.szybko == true], gra = function(t) return t end, scena = function(t) return t end }
		para = { gol = false, tempo = tempo }
		para.drugi = { gol = true, tempo = tempo }
		zamian, wyslane, slowa, sila, muzyka, proba = 0, {}, nil, 900, false, co.proba
		odpowiedz = co.serwer or function() return true, { gol = true, sila = 900, wymagana = 1000, pet = {} } end
		local odp = { gol = false, sila = 900, wymagana = 1000, tap = if co.tap == false then nil else { potrzeba = 11, okno = TAP.okno } }
		g = { dog = { faza = "czeka", t = 0, moja = 900, wymagana = 1000 }, odp = if co.spoznia then nil else odp }
		Interfejs.ekran("scena") Interfejs.pominWolno(false)
		czasSceny = tempo.TAP.od - 0.1
		local t, poprz, stukal, skok = 0, czasSceny, 0, 0
		local koniecS = tempo.TAP.zamiana + 1.5
		while czasSceny < koniecS and t < 20 do
			t += 1 / 60
			if co.spoznia and t > co.spoznia and not g.odp then g.odp = odp end
			klatki(1)
			if tapy.faza == "tap" and tapy.zegar * co.naS > stukal + 1 then stukal += 1 palec() end
			czasSceny = if g.dog then dogrywka(g.dog, czasSceny + 1 / 60, 1 / 60) else czasSceny + 1 / 60
			skok = math.max(skok, czasSceny - poprz)
			spr(czasSceny >= poprz - 1e-9, "scena się cofnęła") poprz = czasSceny
			local d = g.dog
			if d and d.faza ~= "czeka" and d.faza ~= "koniec" or d and d.faza == "koniec" and d.t < 0.45 then
				rowne(pominB.Visible, false, "SKIP w czasie stukania") rowne(SK.Enabled, false, "Q i B w czasie stukania")
			end
		end
		spr(skok < 0.05, "skok w czasie sceny " .. skok)
		spr(t < 20, "scena stanęła")
		rowne(pominB.Visible, true, "SKIP wrócił") rowne(SK.Enabled, true, "Q i B wróciły") rowne(slowa, nil, "słowa zniknęły") rowne(tapy.faza, nil, "tapy sprzątnięte")
		tapy:stop() Interfejs.pominWolno(true)
		return t
	end
	for _, szybko in { false, true } do
		local N = if szybko then "krótki pojedynek: " else ""
		local t = scena({ szybko = szybko, naS = 5 })
		rowne(para.gol, true, N .. "dość stuknięć daje gola") rowne(#wyslane, 1, N .. "jedna wiadomość do serwera") rowne(wyslane[1], "tap11", N .. "tyle, ile stuknięć") rowne(zamian, 1, N .. "jedna zamiana")
		rowne(g.odp.gol, true, N .. "wynik z serwera") spr(sila > 1000, N .. "ATTACK przebija DEFENSE: " .. sila) rowne(muzyka, true, N .. "nagranie gola")
		print(("tap: %sokno i „POWER UP!” trwały razem z dojazdem %.1f s"):format(N, t))
		t = scena({ szybko = szybko, naS = 3 })
		rowne(para.gol, false, N .. "za mało stuknięć zostawia obronę") rowne(#wyslane, 0, N .. "za mało: nic nie idzie do serwera") rowne(zamian, 0, N .. "za mało: bez zamiany") spr(sila < 1000, N .. "za mało: ATTACK pod DEFENSE " .. sila) rowne(g.odp.gol, false, N .. "za mało: wynik obrony")
		scena({ szybko = szybko, naS = 6, serwer = function() return false, "Too late" end })
		rowne(para.gol, false, N .. "odmowa serwera zostawia obronę") rowne(sila, 900, N .. "odmowa: prawdziwa siła wraca") rowne(muzyka, false, N .. "odmowa: nagranie obrony") rowne(g.odp.gol, false, N .. "odmowa: wynik obrony")
		t = scena({ szybko = szybko, naS = 6, serwer = function() return coroutine.yield() end })
		rowne(para.gol, false, N .. "cisza serwera zostawia obronę") spr(t < 13, N .. "cisza serwera: scena rusza po " .. t)
		scena({ szybko = szybko, naS = 6, tap = false })
		rowne(#wyslane, 0, N .. "serwer bez dogrywki: zwykły strzał") rowne(g.dog, nil, N .. "serwer bez dogrywki: koniec sprawy")
		scena({ szybko = szybko, naS = 5, spoznia = 1.5 })
		rowne(para.gol, true, N .. "spóźniona odpowiedź na strzał: okno czeka")
		scena({ szybko = szybko, naS = 5, proba = { gol = "tap", pet = { id = "x" } } })
		rowne(para.gol, true, N .. "pokaz z panelu bez serwera") rowne(#wyslane, 0, N .. "pokaz nic nie wysyła") rowne(g.odp.pet.id, "x", N .. "pokaz daje zwierzaka do sceny")
	end
	Interfejs.ekran("lobby") klatki(5)
end
local nazwy = {} for _, o in PG.Crycket11.Hud:GetChildren() do table.insert(nazwy, o.Name) end
print("części HUD:", table.concat(nazwy, " "))
print(("koło: najmniejsze %.0f px, największe %.0f%% wysokości ekranu"):format(najmn, najw * 100))
print("TEST OK")
