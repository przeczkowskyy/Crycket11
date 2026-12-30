-- scena: bohaterowie filmu (Katalog.BOHATEROWIE) we wszystkich oknach, telefon i komputer: INDEX z grupą THE TEAM, plecak i zagroda, karta wyniku gola, licznik do następnego po golu, panel admina
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/ekran_bohaterowie.luau <folder poza repo>
local function idz(R, nr) local t, ile = R.Lista["Naglowek" .. nr].Text:gsub("^%d+%. ", "") for _ = 1, 12 do R.Krainy["Zakl_" .. (if ile > 0 then "worlds" elseif nr == 0 then "team" else "special")].Activated:Fire() if R.Info.Nazwa.Text == t then return end end error("nie ma karty " .. t) end -- karta o tym numerze (0: THE TEAM), zakładką tak jak gracz
local ATLAS = require(CR.Atlas)
for id, zastepca in { dwojka = "pingwin", dama = "pajak" } do -- ikon jeszcze nie ma w atlasie: na podglądzie stoi podobne zwierzę
	if not ATLAS[id] then ATLAS[id] = ATLAS[zastepca] print("podgląd bez prawdziwej ikony:", id) end
end
local DW, DA = Katalog.wg.PETY.dwojka, Katalog.wg.PETY.dama
local st = { monety = 48200, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = { but01 = true }, but = "but01", bramki = { bramka01 = true, bramka02 = true }, bramka = "bramka02", notesy = { "notes1" }, skille = { dzwiek = 2 }, skill = "dzwiek",
	odkryte = {}, zagroda = {}, plecak = {}, miejsca = 5, nrZagrody = 1, dochod = 0, gole = 0, najlepszy = 0 }
local uid = 0
local function pet(id, w, r) uid += 1 return { uid = "u" .. uid, id = id, wariant = w or "zwykly", rozmiar = r or Katalog.wg.PETY[id].rozmiar or "normal", dochod = Wzory.dochod(id, w, r, st.najlepszy) } end
local function gracz(gole, najlepszy, zagroda, plecak) -- listy id albo { id, wariant, wielkość }
	st.gole, st.najlepszy, st.odkryte, st.zagroda, st.plecak, st.dochod = gole, najlepszy, {}, {}, {}, 0
	for _, w in { { zagroda, st.zagroda }, { plecak or {}, st.plecak } } do
		for _, x in w[1] do
			local p = if type(x) == "table" then pet(x[1], x[2], x[3]) else pet(x)
			table.insert(w[2], p)
			st.odkryte[p.id] = true
		end
	end
	for _, p in st.zagroda do st.dochod += p.dochod end
	Interfejs.stan(st, st)
	Interfejs.hud.monety, Interfejs.hud.sila = st.monety, st.sila
end
local function udaj() return true end
Interfejs.start({ akcja = udaj, trzymaj = udaj, slot = udaj, admin = { proba = udaj, strzal = udaj, kapsula = udaj, notatnik = udaj, stan = function() return st end } })
Interfejs.stan(st, st)
local G, KON, hud, pokaz = PG.Crycket11, Interfejs.B.konteksty, Interfejs.hud, Interfejs.pokaz
local function zamknij() KON.Okno.Zamknij.Pressed:Fire() klatki(20) end
local function karta(x, dochod) return { id = x.id, wariant = "zwykly", rozmiar = x.rozmiar, szansa = 1, dochod = dochod, nowy = true, strefa = "trawa" } end
for _, e in { { "tel", 667, 375, true }, { "pc", 1280, 720, false } } do
	ekran(e[2], e[3], e[4])
	local function foto(n) zdjecie(e[1] .. "_" .. n) end
	Interfejs.ekran("lobby")
	-- INDEX: na początku gry, potem 12 goli (Two już jest), na końcu komplet
	local function index(nazwa, kto)
		klatki(30)
		Interfejs.otworz("index")
		local R = G.Index.Rama
		idz(R, 0)
		klatki(40)
		foto(nazwa)
		for i, k in kto do
			R.Lista["Kafel" .. k].Activated:Fire()
			klatki(4)
			foto(nazwa .. "_" .. ({ "dwojka", "dama" })[k])
		end
		KON.Index.Zamknij.Pressed:Fire()
		klatki(30)
	end
	gracz(0, 0, {})
	index("index_start", { 1 })
	gracz(12, 24, { "krolik", "kaczka", "dwojka" }, { "krolik" })
	index("index_12", { 1, 2 })
	gracz(120, 24, { "krolik", "kaczka", "dwojka" }, { "krolik" }) -- stary zapis: Lady należy się od dawna
	index("index_zalegla", { 2 })
	gracz(130, 5400, { "sfinks", "dama", "dwojka", "lis" }, { "krolik", "kaczka" })
	index("index_komplet", { 2 })
	-- zagroda i plecak
	Interfejs.otworz("plecak", "pety")
	local POLE = G.okno.Rama.Pety.Lista.Pole
	klatki(60)
	for _, w in { { "Zagr1", "dama" }, { "Zagr3", "dwojka" } } do
		POLE[w[1]].Activated:Fire()
		klatki(40)
		foto("zagroda_" .. w[2])
	end
	zamknij()
	gracz(130, 5400, { "sfinks", { "lis", "gold", "huge" }, "lis", "skarabeusz", "fenek" }, { "dwojka", "krolik", "dama", "kaczka", "lis" })
	Interfejs.otworz("plecak", "pety")
	klatki(60)
	G.okno.Rama.Pety.Pasek.Wiele.Activated:Fire()
	klatki(20)
	for _, k in { "Kafel3", "Kafel4", "Kafel1" } do
		POLE[k].Activated:Fire()
		klatki(12)
	end
	foto("sprzedaz")
	zamknij()
	-- karta wyniku gola
	Interfejs.ekran("scena")
	pokaz:kapsula("bohater", karta(DW, 24))
	klatki(40)
	foto("karta_hero")
	for _, w in { { DW, 24, "dwojka" }, { DA, 16200, "dama" } } do
		pokaz:kapsula("wynik", karta(w[1], w[2]))
		klatki(80)
		foto("karta_" .. w[3])
	end
	pokaz:kapsula("koniec")
	-- po golu, z napisem o zarobku; siła bramkarza stoi tam, gdzie w grze
	gracz(11, 24, { "krolik", "kaczka", "dwojka" })
	Interfejs.ekran("boisko")
	klatki(30)
	Interfejs.ekran("scena")
	gracz(12, 24, { "krolik", "kaczka", "dwojka", "lis" })
	klatki(60)
	rowne = rowne or function(a, b, co) if a ~= b then error(co .. ": " .. tostring(a) .. " zamiast " .. tostring(b)) end end
	rowne(Interfejs.bohater.o.Visible, false, "w scenie nic nie zdradza")
	Interfejs.ekran("boisko")
	hud:szczescie(1, 2, 2, 1.83)
	hud:rada("GET THE BALL!")
	hud:krzycz("+40 PAWS / SEC", Interfejs.B.ZIELEN, 1.8)
	kamera.CFrame = CFrame.lookAt(Vector3.new(0, 16, 62), Vector3.new(0, 4, 22))
	hud:bramkarze({ { p = Vector3.new(2, 8, 0), nazwa = "Rookie Keeper", sila = 25, jak = "gol" } })
	klatki(70)
	foto("po_golu")
	hud:bramkarze(nil)
	klatki(200)
	rowne(Interfejs.bohater.o.Visible, false, "licznik znika sam")
	-- pierwszy gol w grze: następny przyprowadzi Two
	gracz(0, 0, {})
	Interfejs.ekran("scena")
	gracz(1, 8, { "krolik" })
	klatki(60)
	Interfejs.ekran("boisko")
	hud:szczescie(1, 2, 2, 1.83)
	hud:rada("GET THE BALL!")
	hud:krzycz("+8 PAWS / SEC", Interfejs.B.ZIELEN, 1.8)
	klatki(70)
	foto("po_pierwszym_golu")
	klatki(200)
	-- panel admina: „<” od pierwszego zwierzaka
	KON.Admin.Panel.Pressed:Fire()
	local P = G.Admin.Rama.Strona_pokaz
	for i, n in { "dama", "dwojka" } do
		P.petWstecz.Activated:Fire()
		klatki(4)
		foto("panel_" .. n)
	end
	for _ = 1, 2 do P.petDalej.Activated:Fire() end
	KON.Admin.Panel.Pressed:Fire()
	klatki(20)
end
