-- scena: plecak ze strzałem za gole do odblokowania, powtórkami skilli (+3) i samouczkiem prowadzonym w oknie; na boisku próg strzału na wskaźniku szczęścia
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/ekran_plecak.luau <folder poza repo> --plansza 3
workspace.GetServerTimeNow = function() return 0 end
local st = { monety = 48200, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = { but01 = true }, but = "but01", bramki = { bramka01 = true, bramka02 = true }, bramka = "bramka02", notesy = {}, skille = { klebek = 4, dzwiek = 11 }, skill = "klebek",
	odkryte = { krolik = true, dwojka = true }, zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 0, gole = 12, najlepszy = 0 }
for i, w in { "ruby", "amethyst", "opal", "obsidian", "plasma", "stellar" } do table.insert(if i < 6 then st.zagroda else st.plecak, { uid = i, id = "lis", wariant = w, rozmiar = "normal", dochod = 10 ^ i }) end
local function udaj() return true end
Interfejs.start({ akcja = udaj, trzymaj = udaj, slot = udaj })
Interfejs.stan(st, st)
local G, hud, KON = PG.Crycket11, Interfejs.hud, Interfejs.B.konteksty
for _, e in { { "tel", 667, 375, true }, { "pc", 1280, 720, false } } do
	ekran(e[2], e[3], e[4])
	local function foto(n, rada)
		for _ = 1, 40 do
			local w = { rada = rada }
			Interfejs.rada(w) hud:przewodnik(w) klatki(1)
		end
		zdjecie(e[1] .. "_" .. n)
	end
	Interfejs.ekran("lobby")
	klatki(30) Interfejs.otworz("plecak", "skille") klatki(30)
	G.okno.Rama.Lista.Kafel2.Activated:Fire()
	foto("powtorki", { "TAP GOALS!", "bramki" })
	G.okno.Rama.Lista.Kafel4.Activated:Fire()
	foto("za_gole")
	st.skille, st.skill = {}, "zwykly" Interfejs.stan(st, st) foto("sam_zwykly") st.skille, st.skill = { klebek = 4, dzwiek = 11 }, "klebek" Interfejs.stan(st, st)
	G.okno.Rama.Zakl_pety.Activated:Fire()
	foto("najlepsze", { "TAP EQUIP BEST!", "najlepsze" })
	foto("zamknij", { "ALL DONE! CLOSE THE BAG", "zamknij" })
	klatki(30) KON.Okno.Zamknij.Pressed:Fire() klatki(30)
	Interfejs.ekran("boisko")
	hud:szczescie(1.2, 3, 2, 1) foto("za_wczesnie")
end
