-- scena: rzeczy z ostatnich krain i klasy DIVINE, SECRET: sklepy przewinięte na koniec, plecak, INDEX, przycisk strzału, panel testowy (komputer i telefon)
local st = { monety = 1.234e17, sila = 1.234e17, poziom = 77, xp = 22, xpMax = 40, buty = {}, but = Katalog.BUTY[#Katalog.BUTY].id, bramki = {}, bramka = Katalog.BRAMKI[#Katalog.BRAMKI].id,
	notesy = { "notes9", "notes10", "notes10", "notes11" }, skille = {}, skill = "final", odkryte = {}, zagroda = {}, plecak = {}, miejsca = 20, nrZagrody = 1, strefa = nil, dochod = 1.234e17 }
for _, x in Katalog.BUTY do st.buty[x.id] = true end
for _, x in Katalog.BRAMKI do st.bramki[x.id] = true end
for _, x in Katalog.SKILLE do st.skille[x.id] = 1 end
for i, x in Katalog.PETY do if i % 4 ~= 0 then st.odkryte[x.id] = true end end
local W, R = { "zwykly", "zwykly", "ruby", "zwykly", "gold", "emerald" }, { "normal", "normal", "infinite", "big" }
for i = 1, 15 do
	local p = Katalog.PETY[#Katalog.PETY + 1 - i]
	if p.strefa then
		local w, r = W[i % #W + 1], R[i % #R + 1]
		table.insert(if i <= 3 then st.zagroda else st.plecak, { uid = "u" .. i, id = p.id, wariant = w, rozmiar = r, dochod = Wzory.dochod(p.id, w, r) })
	end
end
local function udaj() return true end
Interfejs.start({ akcja = udaj, trzymaj = udaj, slot = udaj, admin = { proba = udaj, strzal = udaj, kapsula = udaj, notatnik = udaj, stan = function() return st end } })
Interfejs.stan(st, st)
local G = PG.Crycket11
local L = G.okno.Rama.Lista
local function koniec() L.CanvasPosition = Vector2.new(0, math.max(0, L.CanvasSize.Y.Offset * L.AbsoluteSize.X / L.Size.X.Offset - L.AbsoluteSize.Y)) end -- lista przewinięta do ostatniej karty
local function zamknij() Interfejs.B.konteksty.Okno.Zamknij.Pressed:Fire() klatki(20) end
for _, e in { { "pc", 1280, 720, false }, { "tel", 667, 375, true } } do
	ekran(e[2], e[3], e[4])
	Interfejs.ekran("lobby")
	klatki(60)
	zdjecie(e[1] .. "_lobby")
	for _, s in { "karty", "lustro", "szachy", "poludnie", "duchy", "smoki", "sen", "final" } do -- osiem najnowszych w obręczach od RARE do SECRET
		st.skill = s
		Interfejs.stan(st, { skill = true })
		Interfejs.ekran("boisko")
		klatki(60)
		zdjecie(e[1] .. "_boisko_" .. s)
	end
	Interfejs.ekran("lobby")
	klatki(20)
	for _, z in { "buty", "bramki", "notatniki" } do
		Interfejs.otworz(z)
		klatki(20)
		koniec()
		klatki(2)
		zdjecie(e[1] .. "_sklep_" .. z)
		zamknij()
	end
	local mam = table.clone(st.skille) -- sekretne strzały jeszcze nieodkryte: „???” i złoty „?”
	for _, x in Katalog.SKILLE do if x.rzadkosc == "secret" then st.skille[x.id] = nil end end
	st.skill = "smoki"
	Interfejs.stan(st, { skille = true })
	Interfejs.otworz("notatniki")
	klatki(20)
	koniec()
	klatki(2)
	zdjecie(e[1] .. "_sklep_tajne")
	zamknij()
	Interfejs.otworz("plecak", "notesy")
	klatki(20)
	zdjecie(e[1] .. "_notesy_tajne")
	zamknij()
	st.skille, st.skill = mam, "final"
	Interfejs.stan(st, { skille = true })
	for _, z in { "skille", "notesy", "buty", "bramki", "pety" } do
		Interfejs.otworz("plecak", z)
		klatki(140) -- iskry na SECRET zapalają się kolejno
		if z == "pety" then G.okno.Rama.Pety.Lista.Pole.Kafel1.Activated:Fire() end
		zdjecie(e[1] .. "_" .. z)
		zamknij()
	end
	Interfejs.otworz("index")
	klatki(20)
	local IL = G.Index.Rama.Lista
	zdjecie(e[1] .. "_index")
	IL.CanvasPosition = Vector2.new(0, (if e[1] == "pc" then 840 else 1120) * IL.AbsoluteSize.X / IL.Size.X.Offset) -- na telefonie dwie ostatnie krainy
	klatki(4)
	zdjecie(e[1] .. "_index_nizej")
	Interfejs.B.konteksty.Index.Zamknij.Pressed:Fire()
	klatki(20)
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	local P = G.Admin.Rama.Strona_pokaz -- najdłuższe napisy: ostatnia kraina, największa wielkość, najrzadszy wariant
	P[if e[1] == "pc" then "szachy" else "final"].Activated:Fire() -- ROYAL CHECKMATE ma najdłuższą nazwę
	P.obronaWstecz.Activated:Fire()
	if e[1] == "tel" then P.obronaWstecz.Activated:Fire() end
	P.petWstecz.Activated:Fire()
	P.rozmiar.Activated:Fire()
	klatki(20)
	zdjecie(e[1] .. "_panel")
	Interfejs.B.konteksty.Admin.Panel.Pressed:Fire()
	klatki(20)
end
