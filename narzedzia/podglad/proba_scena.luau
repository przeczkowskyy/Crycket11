-- scena podglądu: próba przy bramce („skill check” w treningu) klatka po klatce, na telefonie, komputerze i padzie. Tło: zrzut z treningu (--tlo).
-- Kamera i miejsca takie jak w grze: kotek w (0, 0, 0), kamera za nim (Kamera.luau), bramka bokiem do kamery (init.client: slot 1).
local st = { monety = 10950, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = { bramka03 = true }, bramka = "bramka03", notesy = { "notes1" }, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, strefa = nil, dochod = 1450 }
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
local hud, proba = Interfejs.hud, Interfejs.proba
local START, KOP, OKRES = 0.45, 0.36, Katalog.TRENING.odstep -- z klient/Trening.luau
local kat = -math.rad(52)
local d = Vector3.new(-math.sin(kat), 0, -math.cos(kat))
kamera.CFrame, kamera.FieldOfView = CFrame.lookAt(Vector3.new(0, 12, 24), Vector3.new(0, 4.2, 0)), 50
local od, kopy
local function trening()
	od, kopy = T, 0
	proba:start(od + START + KOP)
	hud:zaznacz(1)
end
local function klatka()
	czas(1 / 60)
	local nast = od + START + kopy * OKRES + KOP
	if T >= nast then
		kopy += 1
		local razy = proba:kop(od + START + kopy * OKRES + KOP)
		local ile = razy * Wzory.zaKopniecie(st)
		st.sila += ile
		st.xp = (st.xp + razy) % st.xpMax
		Interfejs.stan(st, { sila = st.sila, xp = st.xp })
		hud:plus("+" .. ile, d * 2.6 + Vector3.new(0, 2.4, 0), if razy > 1 then Interfejs.B.ZLOTO else Interfejs.B.BIEL, T, razy)
	end
	proba:gdzie(d + Vector3.new(0, 2.6, 0), d * 2 + Vector3.new(0, 0.9, 0), 0.9)
	Interfejs.klatka(T, 1 / 60)
end
local function doChwili(f) for _ = 1, 3000 do if f() then return end klatka() end error("chwila nie nadeszła") end
local function poCzasie(s) local k = T + s doChwili(function() return T >= k - 1e-6 end) end

for _, e in { { "tel", 667, 375, true, false }, { "pc", 1920, 1080, false, false }, { "pad", 1280, 720, false, true } } do
	math.randomseed(11)
	ekran(e[2], e[3], e[4], e[5])
	Interfejs.ekran("lobby")
	hud:rada("TRAIN TO 6000 POWER TO BEAT LUCKY FORTRESS")
	proba:zeruj()
	proba.wprawa, proba.seria = 0, 0
	trening()
	local pelna = e[1] == "tel"
	-- pierwsza, łatwa próba: wyskakuje, toczy się, pole, trafienie
	doChwili(function() return proba.k and proba.k.widac end)
	if pelna then
		poCzasie(0.05) zdjecie(e[1] .. "_01_wyskakuje")
		poCzasie(0.15) zdjecie(e[1] .. "_02_stoi")
	end
	poCzasie(0.45) zdjecie(e[1] .. "_03_toczy")
	doChwili(function() return proba:teraz() >= proba.k.a + 0.03 end)
	if pelna then zdjecie(e[1] .. "_04_pole") end
	doChwili(function() return proba:teraz() >= (proba.k.a + proba.k.b) / 2 - 0.02 end)
	zdjecie(e[1] .. "_05_teraz")
	proba:klik(proba:teraz())
	proba.wprawa = 1 -- dalej od razu zwykłe koło
	for i, x in { 0.034, 0.066, 0.1, 0.1, 0.15, 0.25 } do
		poCzasie(x)
		if pelna or i == 2 or i == 4 then zdjecie(e[1] .. "_06_traf" .. i) end
	end
	poCzasie(1.0) zdjecie(e[1] .. "_07_podwojne")
	-- zwykła próba po dwóch trafieniach, pudło
	local function nastepna() -- aż stare koło zniknie i pojawi się nowe
		doChwili(function() return not (proba.k and proba.k.widac) end)
		doChwili(function() return proba.k and proba.k.widac end)
	end
	nastepna()
	doChwili(function() return proba:teraz() >= 0.2 end)
	zdjecie(e[1] .. "_08_zwykla")
	if pelna then
		proba:klik(proba:teraz())
		proba.wprawa = 1
		poCzasie(0.1) zdjecie(e[1] .. "_09_pudlo")
		poCzasie(0.12) zdjecie(e[1] .. "_10_zwija")
		nastepna()
	end
	doChwili(function() return proba:teraz() >= (proba.k.a + proba.k.b) / 2 end)
	zdjecie(e[1] .. "_11_zwykla_pole")
	proba.seria = 4
	proba:klik(proba:teraz())
	poCzasie(0.2) zdjecie(e[1] .. "_12_seria")
	poCzasie(2)
	proba:stop()
	hud:zaznacz(nil)
	klatka() zdjecie(e[1] .. "_13_koniec")
end
