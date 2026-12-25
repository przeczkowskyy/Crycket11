-- HUD i plecak na telefonie 667 × 375, telefonie z wcięciem 844 × 390 i komputerze 1920 × 1080: gracz na początku i gracz, który ma wszystko
local function pet(i, id, w, r) return { uid = "u" .. i, id = id, wariant = w, rozmiar = r, dochod = Wzory.dochod(id, w, r) } end
local pusty = { monety = 0, sila = 0, poziom = 1, xp = 1, xpMax = 10, buty = {}, but = false, bramki = {}, bramka = "bramka01", notesy = {}, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 0 }
local pelny = { monety = 999.9e12, sila = 123.4e9, poziom = 128, xp = 612, xpMax = 645, buty = {}, but = "but12", bramki = {}, bramka = "bramka09", notesy = {}, skille = {}, skill = "smok", zagroda = {}, plecak = {}, miejsca = 20, nrZagrody = 1, dochod = 0 }
for _, x in Katalog.BUTY do pelny.buty[x.id] = true end
for _, x in Katalog.BRAMKI do pelny.bramki[x.id] = true end
for _, x in Katalog.SKILLE do if not x.zawsze then pelny.skille[x.id] = 2 end end
for i = 1, 40 do pelny.notesy[i] = "notes" .. (i % 3 + 1) end
for i = 1, 120 do
	local p = pet(i, Katalog.PETY[(i * 5) % 12 + 1].id, Katalog.WARIANTY[(i * 3) % 4 + 1].id, Katalog.ROZMIARY[(i * 7) % 5 + 1].id)
	table.insert(if i <= 20 then pelny.zagroda else pelny.plecak, p)
	if i <= 20 then pelny.dochod += p.dochod end
end
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
local hud = Interfejs.hud
local function zamknij() klatki(20) Interfejs.B.konteksty.Okno.Zamknij.Pressed:Fire() klatki(20) end
for _, e in { { "667", 667, 375, true }, { "844", 844, 390, true }, { "1920", 1920, 1080, false } } do
	ekran(e[2], e[3], e[4])
	for _, w in { { "pusty", pusty }, { "pelny", pelny } } do
		local st = w[2]
		hud.monety, hud.sila = st.monety, st.sila
		Interfejs.stan(st, st)
		Interfejs.ekran("lobby")
		hud:rada(if w[1] == "pusty" then "TAP THE GOAL TO TRAIN YOUR KICK" else "YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!")
		hud:zachec(if w[1] == "pusty" then "OPEN NOTEBOOK SHOP" else "PEN SLOT 20", if w[1] == "pusty" then nil else 1e12)
		hud:zaznacz(if w[1] == "pusty" then nil else 2)
		klatki(90)
		zdjecie(e[1] .. "_plac_" .. w[1])
		Interfejs.ekran("boisko")
		hud:rada("MORE LUCK = RARER PETS. KEEP RUNNING!")
		if w[1] == "pusty" then hud:szczescie(1, 3, 1, 1) else hud:szczescie(12, 12, 10, 4.35) end
		klatki(60)
		zdjecie(e[1] .. "_boisko_" .. w[1])
		Interfejs.ekran("lobby")
		for _, z in { "skille", "notesy", "buty", "bramki", "pety" } do
			klatki(20)
			Interfejs.otworz("plecak", z)
			if z == "pety" and w[1] == "pelny" then PG.Crycket11.okno.Rama.Lista.Kafel2.Activated:Fire() end
			klatki(20)
			zdjecie(e[1] .. "_" .. z .. "_" .. w[1])
			zamknij()
		end
		Interfejs.otworz("notatniki")
		klatki(20)
		zdjecie(e[1] .. "_sklep_" .. w[1])
		zamknij()
	end
end
