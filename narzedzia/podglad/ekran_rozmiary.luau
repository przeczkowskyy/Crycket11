-- HUD, sklepy, plecak i panel admina na telefonie 667 × 375, telefonie z wcięciem 844 × 390, iPadzie 1024 × 768 i komputerach 1280 × 720 i 1920 × 1080: gracz na początku i gracz, który ma wszystko, z największymi liczbami
local function pet(i, id, w, r) return { uid = "u" .. i, id = id, wariant = w, rozmiar = r, dochod = Wzory.dochod(id, w, r) } end
local pusty = { monety = 0, sila = 0, poziom = 1, xp = 1, xpMax = 10, buty = {}, but = false, bramki = {}, bramka = "bramka01", notesy = {}, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 0 }
local pelny = { monety = 123.4e15, sila = 456.7e12, poziom = 128, xp = 612, xpMax = 645, buty = {}, but = "but18", bramki = {}, bramka = "bramka15", notesy = {}, skille = {}, skill = "lew", zagroda = {}, plecak = {}, miejsca = 20, nrZagrody = 1, dochod = 0 }
for _, x in Katalog.BUTY do pelny.buty[x.id] = true end
for _, x in Katalog.BRAMKI do pelny.bramki[x.id] = true end
for _, x in Katalog.SKILLE do if not x.zawsze then pelny.skille[x.id] = 2 end end
for i = 1, 40 do pelny.notesy[i] = "notes" .. ((i * 5) % 6 + 1) end
table.insert(pelny.plecak, pet(0, "tygrys", "ruby", "infinite")) -- największy możliwy zwierzak: pierwszy na liście
for i = 1, 120 do
	local p = pet(i, Katalog.PETY[(i * 5) % #Katalog.PETY + 1].id, Katalog.WARIANTY[(i * 5) % #Katalog.WARIANTY + 1].id, Katalog.ROZMIARY[(i * 3 + i // 8) % #Katalog.ROZMIARY + 1].id)
	table.insert(if i <= 20 then pelny.zagroda else pelny.plecak, p)
	if i <= 20 then pelny.dochod += p.dochod end
end
-- w sklepach: ktoś w połowie gry, z pieniędzmi na jedne rzeczy i bez pieniędzy na inne
local srodek = table.clone(pelny)
srodek.monety, srodek.but, srodek.bramka, srodek.buty, srodek.bramki = 6e11, "but12", "bramka09", {}, {}
for nr, x in Katalog.BUTY do if nr <= 12 then srodek.buty[x.id] = true end end
for nr, x in Katalog.BRAMKI do if nr <= 9 then srodek.bramki[x.id] = true end end
local teraz = pelny
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end, admin = { proba = function() return true end, stan = function() return teraz end } })
local hud, pokaz = Interfejs.hud, Interfejs.pokaz
local function zamknij() klatki(20) Interfejs.B.konteksty.Okno.Zamknij.Pressed:Fire() klatki(20) end
local function stan(st) teraz, hud.monety, hud.sila = st, st.monety, st.sila Interfejs.stan(st, st) end
for _, e in { { "667", 667, 375, true }, { "844", 844, 390, true }, { "1024", 1024, 768, true }, { "1280", 1280, 720, false }, { "1920", 1920, 1080, false } } do
	ekran(e[2], e[3], e[4])
	for _, w in { { "pusty", pusty }, { "pelny", pelny } } do
		local st = w[2]
		stan(st)
		Interfejs.ekran("lobby")
		hud:rada(if w[1] == "pusty" then "TAP THE GOAL TO TRAIN YOUR KICK" else "YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!")
		hud:zachec(if w[1] == "pusty" then "OPEN NOTEBOOK SHOP" else "PEN SLOT 20: +5% PAWS", if w[1] == "pusty" then nil else 1e12)
		hud:zaznacz(if w[1] == "pusty" then nil else 2)
		klatki(90)
		zdjecie(e[1] .. "_plac_" .. w[1])
		Interfejs.ekran("boisko")
		hud:rada("MORE LUCK = RARER PETS. KEEP RUNNING!")
		if w[1] == "pusty" then hud:szczescie(1, 3, 1, 1) else hud:szczescie(50, 50, 60, 6.39) end
		klatki(60)
		zdjecie(e[1] .. "_boisko_" .. w[1])
		Interfejs.ekran("lobby")
		for _, z in { "skille", "notesy", "buty", "bramki", "pety" } do
			klatki(20)
			Interfejs.otworz("plecak", z)
			if z == "pety" and w[1] == "pelny" then PG.Crycket11.okno.Rama.Pety.Lista.Pole.Kafel1.Activated:Fire() end
			klatki(20)
			zdjecie(e[1] .. "_" .. z .. "_" .. w[1])
			zamknij()
		end
		if w[1] == "pusty" then
			Interfejs.otworz("buty")
			klatki(20)
			zdjecie(e[1] .. "_sklep_buty_" .. w[1])
			zamknij()
		end
	end
	stan(srodek)
	for _, z in { "buty", "bramki", "notatniki" } do
		Interfejs.otworz(z)
		klatki(20)
		zdjecie(e[1] .. "_sklep_" .. z .. "_srodek")
		if z == "notatniki" then
			PG.Crycket11.okno.Rama.Lista.CanvasPosition = Vector2.new(0, 112 * PG.Crycket11.okno.Rama.Lista.AbsoluteSize.X / 784)
			zdjecie(e[1] .. "_sklep_notes3")
		end
		zamknij()
	end
	stan(pelny)
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	zdjecie(e[1] .. "_admin_pokaz")
	local P = PG.Crycket11.Admin.Rama.Strona_pokaz -- najdłuższe napisy: INFINITE, RUBY, ostatni zwierzak
	for _, w in { { "rozmiar", #Katalog.ROZMIARY - 2 }, { "wariant", #Katalog.WARIANTY - 1 } } do for _ = 1, w[2] do P[w[1]].Activated:Fire() end end
	P.petWstecz.Activated:Fire()
	zdjecie(e[1] .. "_admin_najwiekszy")
	P.petDalej.Activated:Fire()
	for _, w in { "rozmiar", "wariant" } do P[w].Activated:Fire() end -- z powrotem na początek listy
	P.rozmiar.Activated:Fire()
	PG.Crycket11.Admin.Rama.Zakl_daj.Activated:Fire()
	zdjecie(e[1] .. "_admin_daj")
	PG.Crycket11.Admin.Rama.Zakl_pokaz.Activated:Fire()
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	Interfejs.ekran("scena")
	pokaz:kapsula("wynik", { id = "tygrys", wariant = "rainbow", rozmiar = "colossal", dochod = Wzory.dochod("tygrys", "rainbow", "colossal"), szansa = Wzory.szansa("tygrys", "rainbow", "colossal"), nowy = true })
	klatki(60)
	zdjecie(e[1] .. "_kapsula_mythic")
	pokaz:kapsula("wynik", { id = "cerber", wariant = "zwykly", rozmiar = "normal", dochod = 1e9, szansa = Wzory.szansa("cerber", "zwykly", "normal") })
	klatki(60)
	zdjecie(e[1] .. "_kapsula_mythic2")
	pokaz:kapsula("wynik", { id = "jednorozec", wariant = "zwykly", rozmiar = "normal", dochod = 9e8, szansa = Wzory.szansa("jednorozec", "zwykly", "normal") })
	klatki(60)
	zdjecie(e[1] .. "_kapsula_legenda")
	pokaz:kapsula("wynik", { id = "tygrys", wariant = "ruby", rozmiar = "infinite", dochod = Wzory.dochod("tygrys", "ruby", "infinite"), szansa = Wzory.szansa("tygrys", "ruby", "infinite") })
	klatki(60)
	zdjecie(e[1] .. "_kapsula_najwiekszy")
	pokaz:kapsula("koniec")
end
