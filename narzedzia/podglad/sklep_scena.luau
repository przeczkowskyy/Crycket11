-- Sklep za Robux na telefonach i komputerach: pięć zakładek, wszystkie stany, ruch klatka po klatce i otwieranie 1, 5 i 10 kul.
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/sklep_scena.luau <folder poza repo> [--plansza kolumny]
-- Które zdjęcia: CO („wszystko”, „sklep”, „stany”, „ruch”, „kule”).
local CO = "wszystko" --@co
local STUDIO, INFO = true, {}
uslugi.RunService = { IsStudio = function() return STUDIO end }
uslugi.MarketplaceService = {
	GetProductInfoAsync = function(_, nr) while INFO[nr] == "czekaj" do task.wait(1) end return INFO[nr] end,
	PromptProductPurchase = function() end, PromptGamePassPurchase = function() end,
	PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal(),
}
uslugi.GroupService = { PromptJoinAsync = function() return Enum.GroupMembershipStatus.Joined end }
workspace.GetServerTimeNow = function() return 1000 + T end
local Oferta = require(CR.Oferta)
local st = { monety = 5e6, sila = 1240000, poziom = 32, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = {}, bramka = "bramka05", notesy = { "notes1" }, skille = { klebek = 1, lod = 1 }, skill = "klebek", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 1450,
	kule = 0, przepustki = {}, najlepszy = 270e3, losoweWolno = true, losoweZakaz = false, grupa = false, premiaDo = 0, kupione = false, samouczek = 0, gole = 3, golePasy = {}, poznane = {} }
local wypada, r
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(_, co, x)
		if co == "grupa" then return true, { wynik = "czekam" } end
		if co ~= "otworz" then return true, {} end
		local w = {}
		for i = 1, x do w[i] = { uid = "k" .. i, id = wypada[i], dochod = Oferta.dochod(wypada[i], st.najlepszy) } end
		st.kule -= x
		return true, { zwierzaki = w, kule = st.kule }
	end,
	zmiana = function() Interfejs.ekran(if r and r.otwarte then "" else "lobby") end,
})
for _, n in { "Robux", "SklepRobux" } do Interfejs.B.konteksty[n].Parent = PG end
local function stan(x) for k, v in x or {} do st[k] = v end r:stan(st, st) end
stan()
local function ruch(ile) for _ = 1, ile do czas(1 / 60) Interfejs.klatka(T, 1 / 60) r:klatka(T) end end
local function od(e)
	ekran(e[2], e[3], e[4])
	local sk = Interfejs.B.skala(kamera.ViewportSize)
	r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, e[4])
end
local function sklep(nazwa, czesc)
	ruch(20)
	r:otworz(czesc or "orbs")
	ruch(75)
	zdjecie(nazwa)
end
local function koniec() ruch(20) r:zamknij() ruch(5) end
local function nowe(numer) for _, w in r.wpisy do w.stan, w.numer, w.cena = "nowy", numer, nil end end
local TEL, PC = { "tel", 667, 375, true }, { "pc", 1280, 720, false }
local STRONY = { "orbs", "strike", "packs", "x2", "free" }
if CO == "wszystko" or CO == "sklep" then
	for _, e in { TEL, PC, { "844", 844, 390, true }, { "tablet", 1024, 768, true }, { "1920", 1920, 1080, false } } do
		od(e)
		Interfejs.ekran("") Interfejs.ekran("lobby")
		stan({ kule = 3 }) r:pokazGuzik(true) ruch(60) zdjecie(e[1] .. "_0_guzik")
		stan({ kule = 0 })
		for i, z in STRONY do sklep(e[1] .. "_" .. i .. "_" .. z, z) koniec() end
	end
end
if CO == "wszystko" or CO == "stany" then
	for _, e in { TEL, PC } do
		od(e)
		local n = e[1] .. "_s_"
		stan({ kule = 7, przepustki = { sila2 = true, szczescie2 = true, midas = true } })
		sklep(n .. "mam_przepustki", "x2") koniec() sklep(n .. "mam_strzal", "strike") koniec()
		stan({ skill = "midas" }) sklep(n .. "zalozony_strzal", "strike") koniec()
		stan({ skill = "klebek", przepustki = {}, grupa = true, premiaDo = 1000 + T + 1790 }) sklep(n .. "po_nagrodzie", "free") koniec()
		stan({ premiaDo = 0 }) sklep(n .. "po_szczesciu", "free") koniec()
		stan({ grupa = false }) sklep(n .. "sprawdza", "free") r.strony.free.g.Activated:Fire() ruch(10) zdjecie(n .. "sprawdza2") r.gr, r.grNr = nil, 99 koniec()
		stan({ najlepszy = 1.234e15, dochod = 8.8e17, sila = 4e15, bramka = "bramka14", poziom = 180, skille = { final = 1 } }) sklep(n .. "wielkie_kula") koniec() sklep(n .. "wielkie_paczki", "packs") koniec() sklep(n .. "wielki_strzal", "strike") koniec() sklep(n .. "wielkie_free", "free") koniec()
		stan({ najlepszy = 0, dochod = 0, sila = 0, bramka = "bramka01", poziom = 1, skille = {}, skill = "zwykly", kule = 1 }) sklep(n .. "nowy_kula") koniec() sklep(n .. "nowy_paczki", "packs") koniec()
		stan({ dochod = 700, sila = 7000, bramka = "bramka06", poziom = 40 }) sklep(n .. "granica_paczki", "packs") koniec() -- siłę ogranicza druga brama: mniejsza liczba i prawdziwy czas
		stan({ dochod = 0, sila = 0, bramka = "bramka01", poziom = 1 }) sklep(n .. "nowy_strzal", "strike") koniec() sklep(n .. "nowy_free", "free") koniec()
		stan({ najlepszy = 270e3, dochod = 1450, sila = 1240000, bramka = "bramka05", poziom = 32, skille = { klebek = 1, lod = 1 }, skill = "klebek", kule = 7 })
		for i = 1, 100 do st.plecak[i] = {} end
		for i = 1, 5 do st.zagroda[i] = {} end
		stan() sklep(n .. "pelny_plecak") koniec() sklep(n .. "pelny_free", "free") koniec()
		stan({ plecak = {}, zagroda = {}, losoweWolno = false, losoweZakaz = true })
		for _, z in { "strike", "packs", "x2", "free" } do sklep(n .. "zakaz_" .. z, z) koniec() end
		stan({ losoweZakaz = false }) sklep(n .. "nie_wiadomo_kraj", "packs") koniec()
		stan({ losoweWolno = true })
		sklep(n .. "zakup") r:_kup("kula10") ruch(3) zdjecie(n .. "w_toku") r.czeka = nil koniec()
		sklep(n .. "zakup2", "packs") r:_kup("moc3") ruch(3) stan({ kupione = { nr = 1, id = "moc3", ile = 74613881 } }) ruch(20) zdjecie(n .. "paczka_doszla") koniec() stan({ kupione = false })
		sklep(n .. "szanse", "x2") r.strony.x2.szczegoly.Activated:Fire() ruch(5) zdjecie(n .. "szanse_zwierzaki") r.detO.dz.ROZMIARY.Activated:Fire() ruch(5) zdjecie(n .. "szanse_wielkosci") koniec()
		STUDIO = false
		nowe(0) sklep(n .. "wkrotce", "packs") koniec() sklep(n .. "wkrotce2", "strike") koniec() sklep(n .. "wkrotce3", "free") koniec()
		nowe(5) INFO[5] = "czekaj" sklep(n .. "cena_wczytuje", "packs") koniec()
		INFO[5] = false ruch(70)
		nowe(6) INFO[6] = nil sklep(n .. "cena_blad", "packs") koniec()
		STUDIO = true nowe(0)
	end
end
if CO == "wszystko" or CO == "ruch" then
	for _, e in { TEL, PC } do -- światło na przyciskach, ikony i baner: co ósma klatka
		od(e)
		for _, z in STRONY do
			ruch(20) r:otworz(z) ruch(30)
			for i = 1, 12 do ruch(8) zdjecie(("%s_r_%s_%02d"):format(e[1], z, i)) end
			koniec()
		end
		ruch(20) r:otworz("strike") ruch(30) r.strony.strike.pokaz.Activated:Fire() ruch(60) zdjecie(e[1] .. "_r_watch") koniec()
	end
end
if CO == "wszystko" or CO == "kule" then
	local LISTY = { { "1", 10, { "kitsune" } }, { "5", 14, { "pingwin", "wilk", "panda", "panda", "gryf" } }, { "10", 20, { "panda", "pingwin", "panda", "pegaz", "wilk", "panda", "pingwin", "kitsune", "panda", "gryf" } } }
	for _, e in { TEL, PC } do
		od(e)
		stan({ kule = 0 })
		ruch(20) r:otworz("orbs") ruch(5) r:_kup("kula10") ruch(2) stan({ kule = 10 })
		for i, d in { 12, 20, 50 } do ruch(d) zdjecie(e[1] .. "_k0_" .. i) end
		koniec()
		for _, l in LISTY do
			wypada = l[3]
			stan({ kule = #l[3] + 3 }) ruch(20) r:otworz("orbs") ruch(10)
			r:_otworzKule(#wypada)
			local krok = math.floor((r.pokaz.koniec + 0.6) / l[2] * 60 + 0.5)
			for i = 1, l[2] do ruch(krok) zdjecie(("%s_k%s_%02d"):format(e[1], l[1], i)) end
			koniec()
		end
	end
end
