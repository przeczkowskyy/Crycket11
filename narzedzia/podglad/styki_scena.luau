-- scena podglądu: miejsca, w których spotykają się różne części ekranu. Awans w tej samej chwili co „PERFECT! ×2”, znaczek ×2 obok pełnych slotów i paska poziomu,
-- panel admina w czasie próby, napisy kapsuły z czarnymi pasami i SKIP. Uruchamia podglad_ekranu.py (jak proba_scena.luau).
local st = { monety = 10950, sila = 1240, poziom = 7, xp = 0, xpMax = 40, buty = {}, but = nil, bramki = { bramka03 = true }, bramka = "bramka03", notesy = { "notes1" }, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, strefa = nil, dochod = 1450 }
local nic = function() return true end
Interfejs.start({ akcja = nic, trzymaj = function() end, slot = function() end, admin = { strzal = nic, kapsula = nic, notatnik = nic, stan = function() return st end, proba = nic } })
Interfejs.stan(st, st)
local hud, proba, pokaz = Interfejs.hud, Interfejs.proba, Interfejs.pokaz
local START, KOP, OKRES = 0.45, 0.36, Katalog.TRENING.odstep -- z klient/Trening.luau
local kat = -math.rad(52)
local d = Vector3.new(-math.sin(kat), 0, -math.cos(kat))
local od, kopy
local function klatka()
	czas(1 / 60)
	local nast = od + START + kopy * OKRES + KOP
	if T >= nast then
		kopy += 1
		local razy = proba:kop(od + START + kopy * OKRES + KOP)
		st.sila += razy * Wzory.zaKopniecie(st)
		st.xp += razy
		if st.xp >= st.xpMax then -- tak samo jak serwer/Stan.luau
			st.xp -= st.xpMax
			st.poziom += 1
		end
		Interfejs.stan(st, { sila = st.sila, xp = st.xp })
		hud:plus("+" .. razy * Wzory.zaKopniecie(st), d * 2.6 + Vector3.new(0, 2.4, 0), if razy > 1 then Interfejs.B.ZLOTO else Interfejs.B.BIEL, T, razy)
	end
	proba:gdzie(d + Vector3.new(0, 2.6, 0), d * 2 + Vector3.new(0, 0.9, 0), 0.9)
	Interfejs.klatka(T, 1 / 60)
end
local function doChwili(f) for _ = 1, 3000 do if f() then return end klatka() end error("chwila nie nadeszła") end
local function poCzasie(s) local k = T + s doChwili(function() return T >= k - 1e-6 end) end
local function trening(poziom, brakuje, wprawa)
	st.poziom, st.xpMax = poziom, Wzory.xpMax(poziom)
	st.xp = st.xpMax - brakuje
	Interfejs.stan(st, st)
	od, kopy = T, 0
	proba:zeruj()
	proba.wprawa, proba.seria = wprawa, 0
	proba:start(od + START + KOP)
	hud:zaznacz(1)
end

for _, e in { { "tel667", 667, 375, true }, { "tel844", 844, 390, true }, { "tablet", 1024, 768, true }, { "okno", 1024, 768, false }, { "pc", 1366, 768, false } } do
	math.randomseed(11)
	local n = e[1]
	ekran(e[2], e[3], e[4])
	kamera.CFrame, kamera.FieldOfView = CFrame.lookAt(Vector3.new(0, 12, 24), Vector3.new(0, 4.2, 0)), 50 -- kamera za kotkiem (Kamera.luau)
	Interfejs.ekran("lobby")
	hud:rada("TRAIN TO 6000 POWER TO BEAT LUCKY FORTRESS")
	-- awans wypada na pierwszym złotym kopnięciu, zaraz po trafieniu; seria: dochodzi jeszcze jeden napis
	trening(1, 6, 1)
	proba.seria = 2
	klatki(1)
	doChwili(function() return proba.k and proba.k.widac and proba:teraz() >= (proba.k.a + proba.k.b) / 2 end)
	st.xp = st.xpMax - 1
	Interfejs.stan(st, st)
	proba:klik(proba:teraz())
	for i, x in { 0.2, 0.2, 0.2, 0.2, 0.2, 0.2 } do
		poCzasie(x)
		zdjecie(n .. "_1_awans" .. i)
	end
	-- nowicjusz: awans pada, gdy koło z podpisem już się kręci
	trening(1, 6, 0)
	doChwili(function() return proba.k and proba.k.widac end)
	st.xp = st.xpMax - 1
	Interfejs.stan(st, st)
	poCzasie(1.0)
	zdjecie(n .. "_1b_nowy1")
	doChwili(function() return not proba.o.Visible and hud.krzykT.Visible end)
	poCzasie(0.2)
	zdjecie(n .. "_1b_nowy2")
	-- najdłuższa liczba siły, komplet slotów, znaczek ×2 i panel admina
	st.sila, st.notesy, hud.sila = 123.4e9, {}, 123.4e9
	for i = 1, 12 do st.notesy[i] = "notes" .. (i % 3 + 1) end
	trening(128, 400, 0)
	proba.podw = 5
	doChwili(function() return proba.k and proba.k.widac and proba:teraz() >= 0.35 end)
	zdjecie(n .. "_2_pelny")
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	klatki(3)
	zdjecie(n .. "_3_admin")
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	proba:stop()
	hud:zaznacz(nil)
	st.sila, st.notesy, hud.sila = 1240, { "notes1" }, 1240
	-- kapsuła: pasy zbliżenia, losowanie, najdłuższy wynik
	Interfejs.ekran("scena")
	pokaz:kino(1)
	klatki(2)
	zdjecie(n .. "_4_kino")
	pokaz:kino(nil)
	pokaz:kapsula("tasma", { szansa = 1234567, nr = 7, ile = 10, klasa = 5 }, "candy")
	klatki(30)
	zdjecie(n .. "_5_losowanie")
	pokaz:kapsula("wynik", { id = "jez", wariant = "rainbow", rozmiar = "colossal", szansa = Wzory.szansa("jez", "rainbow", "colossal"), dochod = Wzory.dochod("jez", "rainbow", "colossal"), nowy = true })
	klatki(40)
	zdjecie(n .. "_6_wynik")
	pokaz:kapsula("koniec")
end
