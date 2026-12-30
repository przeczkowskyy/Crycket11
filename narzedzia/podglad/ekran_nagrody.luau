-- scena: nagrody za gole (Katalog.NAGRODY): licznik następnej nagrody na placu i na boisku, okno GOAL REWARDS na początku gry, w środku, z zaległą i z kompletem, wejście z INDEX-u
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/ekran_nagrody.luau <folder poza repo> [--plansza 3]
local function idz(R, nr) local t, ile = R.Lista["Naglowek" .. nr].Text:gsub("^%d+%. ", "") for _ = 1, 12 do R.Krainy["Zakl_" .. (if ile > 0 then "worlds" elseif nr == 0 then "team" else "special")].Activated:Fire() if R.Info.Nazwa.Text == t then return end end error("nie ma karty " .. t) end -- karta o tym numerze (0: THE TEAM), zakładką tak jak gracz
workspace.GetServerTimeNow = function() return 0 end
local st = { monety = 48200, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = { but01 = true }, but = "but01", bramki = { bramka01 = true, bramka02 = true }, bramka = "bramka02", notesy = { "notes1" }, skille = { dzwiek = 2 }, skill = "dzwiek",
	odkryte = {}, zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 0, gole = 0, najlepszy = 0 }
local function gracz(gole, ile, premia) -- ile: ile pierwszych nagród z listy już ma
	st.gole, st.plecak, st.odkryte, st.skille, st.premiaDo = gole, {}, {}, { dzwiek = 2 }, if premia then 1500 else 0
	for i = 1, ile do
		local x = Katalog.NAGRODY[i]
		if x.bohater then
			table.insert(st.plecak, { uid = "u" .. i, id = x.id, wariant = "zwykly", rozmiar = "normal", dochod = 24 })
			st.odkryte[x.id] = true
		else
			st.skille[x.id] = 1
		end
	end
	Interfejs.stan(st, st)
	Interfejs.hud.monety, Interfejs.hud.sila = st.monety, st.sila
end
local function udaj() return true end
Interfejs.start({ akcja = udaj, trzymaj = udaj, slot = udaj, admin = { proba = udaj, strzal = udaj, kapsula = udaj, notatnik = udaj, stan = function() return st end } })
Interfejs.stan(st, st)
local G, KON, hud = PG.Crycket11, Interfejs.B.konteksty, Interfejs.hud
local ile = #Katalog.NAGRODY
for _, e in { { "tel", 667, 375, true }, { "pc", 1280, 720, false } } do
	ekran(e[2], e[3], e[4])
	local function foto(n) zdjecie(e[1] .. "_" .. n) end
	local function okno(nazwa, wskaz)
		klatki(30)
		G.Bohater.Palec.Activated:Fire()
		klatki(30)
		foto(nazwa)
		if wskaz then
			G.Nagrody.Rama.Tor["Nagroda" .. wskaz].Activated:Fire()
			klatki(6)
			foto(nazwa .. "_" .. wskaz)
		end
		KON.Nagrody.Zamknij.Pressed:Fire()
		klatki(30)
	end
	Interfejs.ekran("lobby")
	gracz(0, 0)
	klatki(30)
	foto("plac_0")
	okno("okno_0")
	gracz(12, 1, true)
	hud:nowosci(3)
	klatki(30)
	foto("plac_12")
	okno("okno_12", 1)
	gracz(80, 1)
	okno("okno_zalegla", 5)
	gracz(120, 3)
	okno("okno_120", 2)
	gracz(1200, ile)
	klatki(30)
	foto("plac_komplet")
	Interfejs.otworz("nagrody")
	klatki(30)
	foto("okno_komplet")
	KON.Nagrody.Zamknij.Pressed:Fire()
	klatki(30)
	gracz(12, 1)
	Interfejs.otworz("index")
	idz(G.Index.Rama, 0)
	klatki(40)
	foto("index")
	KON.Index.Zamknij.Pressed:Fire()
	klatki(30)
	Interfejs.ekran("scena")
	gracz(13, 1, true)
	klatki(30)
	Interfejs.ekran("boisko")
	hud:szczescie(1, 2, 2, 1.83)
	hud:rada("GET THE BALL!")
	klatki(70)
	foto("po_golu")
	klatki(200)
	hud:nowosci(0)
end
