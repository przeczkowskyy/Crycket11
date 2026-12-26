-- Sklep za Robux na telefonach i komputerach: obie części, wszystkie stany i otwieranie 1, 5 i 10 kul klatka po klatce.
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/sklep_scena.luau <folder poza repo>
-- Które zdjęcia: CO („wszystko”, „sklep”, „stany”, „kule”). Znak Robux widać tylko wtedy, gdy ZAST w podglad_ekranu.py wskazuje czcionkę RobloxEmoji; bez tego jest tam kwadracik.
local CO = "wszystko" --@co
if not CR:FindFirstChild("Oferta") then modul(CR, "Oferta", function(script)
--@plik zrodla/wspolne/Oferta.luau
end) end
if not CR:FindFirstChild("AtlasSklep") then modul(CR, "AtlasSklep", function(script)
--@plik zrodla/wspolne/AtlasSklep.luau
end) end
local STUDIO, INFO = true, {}
uslugi.RunService = { IsStudio = function() return STUDIO end }
uslugi.MarketplaceService = {
	GetProductInfoAsync = function(_, nr) while INFO[nr] == "czekaj" do task.wait(1) end return INFO[nr] end,
	PromptProductPurchase = function() end, PromptGamePassPurchase = function() end,
	PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal(),
}
local Oferta = require(CR.Oferta)
local st = { monety = 5e6, sila = 1240000, poziom = 32, xp = 22, xpMax = 40, buty = {}, bramki = {}, bramka = "bramka05", notesy = { "notes1" }, skille = {}, skill = "klebek", zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 1450,
	kule = 0, przepustki = {}, najlepszy = 270e3, losoweWolno = true, losoweZakaz = false }
local wypada, r
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(_, co, x)
		if co ~= "otworz" then return true, {} end
		local w = {}
		for i = 1, x do w[i] = { uid = "k" .. i, id = wypada[i], dochod = Oferta.dochod(wypada[i], st.najlepszy) } end
		st.kule -= x
		return true, { zwierzaki = w, kule = st.kule }
	end,
	zmiana = function() Interfejs.ekran(if r and r.otwarte then "" else "lobby") end,
})
for _, n in { "Robux", "SklepRobux" } do Interfejs.B.konteksty[n].Parent = PG end
local function stan() r:stan(st, st) end
stan()
local function ruch(ile) for _ = 1, ile do czas(1 / 60) Interfejs.klatka(T, 1 / 60) r:klatka(T) end end
local function od(e)
	ekran(e[2], e[3], e[4])
	local sk = Interfejs.B.skala(kamera.ViewportSize)
	r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, e[4])
end
local function sklep(nazwa, czesc)
	ruch(20)
	r:otworz(czesc)
	ruch(75)
	zdjecie(nazwa)
end
local function koniec() ruch(20) r:zamknij() ruch(5) end
local function nowe(numer) for _, w in r.wpisy do w.stan, w.numer, w.cena = "nowy", numer, nil end end
local TEL, PC = { "tel", 667, 375, true }, { "pc", 1280, 720, false }
if CO == "wszystko" or CO == "sklep" then
	for _, e in { TEL, PC, { "844", 844, 390, true }, { "1920", 1920, 1080, false } } do
		od(e)
		Interfejs.ekran("") Interfejs.ekran("lobby")
		st.kule = 3 stan() r:pokazGuzik(true) ruch(60) zdjecie(e[1] .. "_0_guzik")
		st.kule = 0 stan() sklep(e[1] .. "_1_kula") koniec()
		st.kule = 12 stan() sklep(e[1] .. "_2_przepustki", "przepustki")
		r.prz.szczescie2.d.Activated:Fire() ruch(5) zdjecie(e[1] .. "_3_szanse")
		r.detO.dz.ROZMIARY.Activated:Fire() ruch(5) zdjecie(e[1] .. "_4_wielkosci")
		koniec()
	end
end
if CO == "wszystko" or CO == "stany" then
	for _, e in { TEL, PC } do
		od(e)
		local n = e[1] .. "_s_"
		st.kule, st.przepustki = 7, { sila2 = true, szczescie2 = true } stan()
		sklep(n .. "mam_przepustki", "przepustki") koniec()
		st.przepustki = {}
		st.najlepszy = 1.234e15 stan() sklep(n .. "wielkie_liczby") koniec()
		st.najlepszy, st.kule = 0, 1 stan() sklep(n .. "nowy_gracz") koniec()
		st.najlepszy, st.kule = 270e3, 7
		for i = 1, 100 do st.plecak[i] = {} end
		for i = 1, 5 do st.zagroda[i] = {} end
		stan() sklep(n .. "pelny_plecak") koniec()
		st.plecak, st.zagroda = {}, {}
		st.losoweWolno, st.losoweZakaz = false, true stan() sklep(n .. "zakaz") koniec()
		st.losoweZakaz = false stan() sklep(n .. "nie_wiadomo_kraj") koniec()
		st.losoweWolno = true stan()
		sklep(n .. "zakup") r:_kup("kula10") ruch(3) zdjecie(n .. "w_toku") r.czeka = nil
		r:powiedz("Nothing was bought") ruch(20) zdjecie(n .. "przerwany") ruch(200) koniec()
		STUDIO = false
		nowe(0) sklep(n .. "wkrotce") koniec() sklep(n .. "wkrotce2", "przepustki") koniec()
		nowe(5) INFO[5] = "czekaj" sklep(n .. "cena_wczytuje") koniec()
		INFO[5] = false ruch(70)
		nowe(6) INFO[6] = nil sklep(n .. "cena_blad", "przepustki") koniec()
		STUDIO = true nowe(0)
	end
end
if CO == "wszystko" or CO == "kule" then
	local LISTY = { { "1", 10, { "kitsune" } }, { "5", 14, { "pingwin", "wilk", "panda", "panda", "gryf" } }, { "10", 20, { "panda", "pingwin", "panda", "pegaz", "wilk", "panda", "pingwin", "kitsune", "panda", "gryf" } } }
	for _, e in { TEL, PC } do
		od(e)
		st.kule = 0 stan()
		ruch(20) r:otworz() ruch(5) r:_kup("kula10") ruch(2) st.kule = 10 stan()
		for i, d in { 12, 20, 50 } do ruch(d) zdjecie(e[1] .. "_k0_" .. i) end
		koniec()
		for _, l in LISTY do
			wypada, st.kule = l[3], #l[3] + 3
			stan() ruch(20) r:otworz() ruch(10)
			r:_otworzKule(#wypada)
			local krok = math.floor((r.pokaz.koniec + 0.6) / l[2] * 60 + 0.5)
			for i = 1, l[2] do ruch(krok) zdjecie(("%s_k%s_%02d"):format(e[1], l[1], i)) end
			koniec()
		end
	end
end
