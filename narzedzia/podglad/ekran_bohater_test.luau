-- Testy bohaterów filmu (Katalog.BOHATEROWIE) na ekranie. Wkleja je ekran_test.luau na końcu: używa st, dziennik, ost, rowne, zamknij, wszystko, G, KON, PT, POLE, PASEK, hud, pokaz, proba_.
local B, Kafle, ATLAS = Interfejs.B, require(INT.Kafle), require(CR.Atlas)
local DW, DA = Katalog.wg.PETY.dwojka, Katalog.wg.PETY.dama
local ILU, OSTATNI = #Katalog.BOHATEROWIE, Katalog.BOHATEROWIE[#Katalog.BOHATEROWIE] -- lista rośnie z odcinkami filmu: „wszyscy” to cała lista, a każdy jej wpis musi się zmieścić
local UW, OPIS = G.okno.Rama.Uwaga, G.okno.Rama.Info
local przed = { zagroda = st.zagroda, plecak = st.plecak, miejsca = st.miejsca, monety = st.monety, dochod = st.dochod, odkryte = st.odkryte or false, gole = st.gole or false, najlepszy = st.najlepszy or false, skille = st.skille }
local function zw(uid, id, d) return { uid = uid, id = id, wariant = "zwykly", rozmiar = Katalog.wg.PETY[id].rozmiar or "normal", dochod = d } end
local function druzyna(ilu) -- gracz ma już tylu pierwszych z listy
	local l = {}
	for i = 1, ilu do local b = Katalog.BOHATEROWIE[i] table.insert(l, zw("b" .. i, b.id, 24 * b.razy)) end
	return l
end
local function gracz(gole, zagroda, plecak)
	st.gole, st.zagroda, st.plecak, st.miejsca, st.najlepszy, st.odkryte, st.dochod = gole, zagroda, plecak or {}, 5, 24, {}, 0
	for _, l in { st.zagroda, st.plecak } do for _, p in l do st.odkryte[p.id] = true end end
	for _, p in st.zagroda do st.dochod += p.dochod end
	Interfejs.stan(st, st)
end
local function mieszcza(info, kto) -- każdy napis opisu w swojej płycie i żaden na drugim
	local l = {}
	for _, t in info:GetChildren() do
		if t._klasa ~= "TextLabel" or t.Text == "" then continue end
		local px = t.TextSize / 10.24 * 9 / 8
		local s, x, y = B.szer(t.Text:gsub("<[^>]+>", ""), px, t.FontFace == B.FONTB), t.Position.X.Offset, t.Position.Y.Offset
		local a = if t.TextXAlignment == "TextXAlignment.Left" then x else x - s / 2
		rowne(a >= 4 and a + s <= Kafle.PANEL - 4, true, kto .. ": w płycie: " .. t.Text .. (" (%.0f–%.0f)"):format(a, a + s))
		rowne(y + 3 * px <= info.Size.Y.Offset, true, kto .. ": nad dolną ramą: " .. t.Text)
		if t.Name ~= "Licznik" then table.insert(l, { a, y - 2.6 * px, a + s, y + 2.6 * px, t.Text }) end
	end
	for i, a in l do for j = i + 1, #l do local b = l[j] rowne(a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4], false, kto .. ": „" .. a[5] .. "” na „" .. b[5] .. "”") end end
end

-- INDEX: grupa THE TEAM. Nieodkryty ma nazwę, moc i licznik, a nie „???”
ekran(667, 375, true) Interfejs.ekran("lobby") klatki(30)
local function index(gole, zagroda, sprawdz)
	gracz(gole, zagroda) klatki(20) Interfejs.otworz("index") klatki(3)
	local R = G.Index.Rama
	R.Krainy.Kraina0.Activated:Fire() klatki(3)
	mieszcza(R.Info, "THE TEAM, goli " .. gole)
	sprawdz(R, R.Lista, R.Info)
	klatki(20) KON.Index.Zamknij.Pressed:Fire() klatki(20)
end
local function wskaz(L, INF, nr) L["Kafel" .. nr].Activated:Fire() mieszcza(INF, INF.Nazwa.Text) return INF end
index(0, {}, function(R, L, INF)
	rowne(L.NaglowekIle0.Text .. " " .. INF.Nazwa.Text .. " " .. INF.Ile.Text, ("0/%d THE TEAM 0/%d"):format(ILU, ILU), "na początku nikogo") rowne(INF.Rada1.Text .. " " .. INF.Nastepny.Text, "NEXT: TWO THE PENGUIN 2 GOALS TO GO", "kto pierwszy")
	rowne(R.Krainy.Kraina0.Pilka.Visible, true, "pole z piłką") rowne(R.Krainy.Kraina0.Nr.Visible or R.Krainy.Kraina0.Kula.Visible, false, "pole bez numeru i kuli") for i = 1, #Katalog.STREFY do rowne(R.Krainy["Kraina" .. i].Pilka.Visible, false, "piłka tylko przy THE TEAM") rowne(R.Krainy["Kraina" .. i].Nr.Text, tostring(i), "numer krainy") end
	wskaz(L, INF, 1) rowne(INF.Nazwa.Text .. " " .. INF.Gdzie.Text .. " " .. INF.Licznik.Text .. " " .. INF.Stan.Text, "TWO THE PENGUIN SCORE 2 GOALS 0/2 2 GOALS TO GO", "nieodkryty: nazwa i licznik")
	for i, b in Katalog.BOHATEROWIE do rowne(wskaz(L, INF, i).Licznik.Text, "0/" .. b.gole, "licznik w opisie: " .. b.id) end
end)
for i, b in Katalog.BOHATEROWIE do index(b.gole - 1, druzyna(i - 1), function(_, L, INF) rowne(L.NaglowekIle0.Text .. " " .. INF.Rada1.Text .. " " .. INF.Nastepny.Text, i - 1 .. "/" .. ILU .. " NEXT: " .. b.nazwa:upper() .. " 1 GOAL TO GO", "czeka " .. b.id) end) end
index(1, {}, function(_, L, INF) rowne(INF.Nastepny.Text, "1 GOAL TO GO", "jeden gol") rowne(wskaz(L, INF, 1).Stan.Text, "1 GOAL TO GO", "jeden gol w opisie") end)
index(12, { zw("z1", "dwojka", 24) }, function(R, L, INF)
	rowne(INF.Rada1.Text .. " " .. INF.Nastepny.Text, "NEXT: LADY EIGHT " .. DA.gole - 12 .. " GOALS TO GO", "kto następny") rowne(L.NaglowekPremia0.Visible, false, "za bohaterów nie ma premii procentowej")
	wskaz(L, INF, 1) rowne(INF.Stan.Text .. " " .. INF.Gdzie.Text, "FOUND! 2 GOALS", "odkryty") rowne(INF:FindFirstChild("Licznik"), nil, "odkryty bez licznika")
	wskaz(L, INF, 2) rowne(INF.Nazwa.Text .. " " .. INF.Gdzie.Text .. " " .. INF.Licznik.Text, "LADY EIGHT SCORE " .. DA.gole .. " GOALS 12/" .. DA.gole, "Lady") rowne(INF.Postep.Size.X.Offset <= Kafle.PANEL - 40, true, "pasek w płycie")
	local cien = 0 for _, x in L.Kafel2:GetChildren() do if x._klasa == "ImageLabel" and x.ImageColor3 == Color3.fromRGB(34, 24, 66) then cien += 1 end end rowne(cien, 1, "sylwetka")
	rowne(R.Razem.Napis.Text, "1/" .. #Katalog.PETY + #Katalog.SEKRETNE + #Katalog.BOHATEROWIE, "bohaterowie liczą się do całości")
end)
index(DA.gole + 40, { zw("z1", "dwojka", 24) }, function(_, L, INF) rowne(INF.Nastepny.Text, "NEXT GOAL!", "zaległa") rowne(wskaz(L, INF, 2).Stan.Text, "WITH YOUR NEXT GOAL!", "zaległa w opisie") rowne(INF.Licznik.Text, DA.gole .. "/" .. DA.gole, "licznik nie rośnie ponad próg") end)
index(OSTATNI.gole + 41, druzyna(ILU), function(_, L, INF) rowne(INF.Rada1.Text .. " " .. INF.Rada2.Text, "YOU FOUND THEM ALL!", "komplet bohaterów") rowne(INF:FindFirstChild("Nastepny"), nil, "nikt już nie czeka") for i, b in Katalog.BOHATEROWIE do rowne(wskaz(L, INF, i).Stan.Text .. " " .. INF.Gdzie.Text, "FOUND! " .. b.gole .. " GOALS", "odkryty: " .. b.id) end end)
do -- następne odcinki: wielki próg nie wychodzi z kafelka, a pasek pól mieści się nadal
	rowne(Kafle.postep(DA, 12), "12/88", "licznik na kafelku") rowne(Kafle.postep({ gole = 250 }, 100), "40%", "wielki próg: procent") rowne(Kafle.postep({ gole = 1000 }, 999), "99%", "prawie: jeszcze nie sto") rowne(Kafle.postep({ gole = 1000 }, 5000), "100%", "ponad próg")
end

-- plecak: jedna postać, bez SELL, w sprzedaży kilku naraz odmowa; przenosić wolno
Interfejs.otworz("plecak", "pety")
gracz(OSTATNI.gole, {}, druzyna(ILU)) klatki(60)
for i = 1, ILU do klatki(30) POLE["Kafel" .. i].Activated:Fire() mieszcza(OPIS, OPIS.Nazwa.Text) rowne(OPIS:FindFirstChild("Sprzedaj"), nil, "bez SELL: " .. OPIS.Nazwa.Text) end
gracz(130, { zw("z1", "dama", 72), zw("z2", "krolik", 24), zw("z3", "krolik", 2) }, { zw("p1", "dwojka", 24), zw("p2", "krolik", 2), zw("p3", "krolik", 1) }) klatki(60)
local function stuk(n) klatki(30) POLE[n].Activated:Fire() end
for _, w in { { "Zagr1", "LADY EIGHT", "HERO +72/s 88 GOALS!", "X3 BEST PET" }, { "Kafel1", "TWO THE PENGUIN", "HERO +24/s 2 GOALS!", "DOUBLES YOUR BEST PET" } } do
	stuk(w[1]) mieszcza(OPIS, w[2])
	rowne(OPIS.Nazwa.Text .. (if OPIS:FindFirstChild("Nazwa2") then " " .. OPIS.Nazwa2.Text else ""), w[2], "nazwa") rowne(OPIS:FindFirstChild("Dodatek"), nil, "bez SMALL i HUGE")
	local wiersze = {} for _, t in OPIS:GetChildren() do if t._klasa == "TextLabel" and t.TextXAlignment == "TextXAlignment.Left" then table.insert(wiersze, (t.Text:gsub("<[^>]+>", ""))) end end rowne(table.concat(wiersze, " "), w[3], "rzadkość, zarobek, gole")
	rowne(OPIS:FindFirstChild("Sprzedaj"), nil, "bez SELL") rowne(OPIS:FindFirstChild("Guzik") ~= nil, true, "przenosić wolno")
	rowne(OPIS.Moc1.Text .. (if OPIS:FindFirstChild("Moc2") then " " .. OPIS.Moc2.Text else "") .. " " .. OPIS.Zostaje.Text, w[4] .. " STAYS FOREVER", "zamiast SELL: moc i dlaczego")
end
for _, n in { "Zagr1", "Kafel1" } do for _, x in POLE[n]:GetChildren() do for _, k in { "small_m", "huge_m" } do if ATLAS[k] and x._klasa == "ImageLabel" and x.Visible then rowne(x.ImageRectOffset == Vector2.new(ATLAS[k][2], ATLAS[k][3]) and x.Image == require(CR.Grafiki)[ATLAS[k][1]], false, "bez korony wielkości") end end end end
stuk("Kafel2") rowne(OPIS:FindFirstChild("Sprzedaj") ~= nil or OPIS:FindFirstChild("Polacz") ~= nil, true, "zwykły zwierzak ma SELL albo MERGE")
stuk("Kafel1") stuk("Kafel1") POLE.Kafel1.Activated:Fire() rowne(ost(), "zagroda wstaw p1", "dwa stuknięcia: bohater do zagrody") klatki(60)
PASEK.Wiele.Activated:Fire() klatki(2)
stuk("Kafel1") rowne(OPIS.Ile.Text, "NO PETS PICKED", "bohatera nie da się zaznaczyć") rowne(UW.Text, "HEROES STAY WITH YOU FOREVER", "i widać dlaczego")
stuk("Zagr1") rowne(UW.Text, "HEROES STAY WITH YOU FOREVER", "ten z zagrody też")
OPIS.Slabe.Activated:Fire() rowne(OPIS.Ile.Text, "2 PETS", "PICK WEAK omija bohatera") OPIS.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda wiele {p2,p3}", "sprzedają się tylko zwykłe") klatki(60)
gracz(130, { zw("z2", "krolik", 24) }, { zw("p1", "dwojka", 24), zw("p4", "dama", 72) }) PASEK.Wiele.Activated:Fire() klatki(2) local bylo = #dziennik OPIS.Slabe.Activated:Fire() rowne(UW.Text, "NO WEAK PETS HERE", "sami bohaterowie: nie ma słabych") OPIS.Sprzedaj.Activated:Fire() rowne(#dziennik, bylo, "nie ma czego sprzedać")
zamknij()

-- karta wyniku: gole zamiast szansy, moc widać od razu, wspinaczka po wielkościach nic nie zmienia
Interfejs.ekran("scena")
local KA = G.Szansa
local KAT = nil for _, x in KA:GetChildren() do if x._klasa == "TextLabel" and x.Position.Y.Offset == 34 then KAT = x end end
for _, b in Katalog.BOHATEROWIE do
	local w = { b, 24 * b.razy, b.gole .. " GOALS!", if b.razy == 1 then "DOUBLES YOUR BEST PET" else "X" .. b.razy .. " BEST PET" }
	local p = { id = w[1].id, wariant = "zwykly", rozmiar = w[1].rozmiar, szansa = 1, dochod = w[2], nowy = true, strefa = "pustynia" }
	pokaz:kapsula("bohater", p) klatki(5) rowne(KA.Visible and KAT.Text, "HERO!", "najpierw samo HERO!") rowne(KA.Tablica.Visible, false, "jeszcze bez nazwy")
	pokaz:kapsula("wynik", p) klatki(5)
	rowne(KAT.Text .. " " .. KA.Tablica.Wariant.Text .. " " .. KA.Tablica.Nazwa.Text, w[3] .. " " .. w[4] .. " " .. w[1].nazwa:upper(), "karta wyniku")
	pokaz:dodatek(false) rowne(KA.Tablica.Wariant.Text, w[4], "bez „? ? ?”") pokaz:kapsula("rozmiar", { id = w[1].rozmiar, nr = 2 }) rowne(KAT.Text, w[3], "bez SMALL! i HUGE!") pokaz:dodatek(true) rowne(KA.Tablica.Wariant.Text, w[4], "moc zostaje")
	for _, n in { "Wariant", "Nazwa" } do local t = KA.Tablica[n] rowne(B.szer(t.Text, t.Size.Y.Offset / B.WIERSZ) <= 460, true, "na tablicy mieści się " .. t.Text) end
	klatki(60) rowne(KA.Nowy.Visible, true, "NEW!") for i = 1, 40 do klatki(3) local c = KA.Tablica.Tlo.BackgroundColor3 rowne(c.R > 2 * c.G and c.R > 2 * c.B, true, "tło zostaje czerwone, więc złoty wiersz jest czytelny") end
	pokaz:kapsula("koniec") rowne(KA.Visible, false, "koniec karty")
end
-- plakietka NEW! poprzedniego zwierzaka nie zostaje przy HERO!, a po SKIP scena woła „bohater” i „wynik” w jednej klatce
do
	local p = { id = DW.id, wariant = "zwykly", rozmiar = DW.rozmiar, szansa = 1, dochod = 2, nowy = true, strefa = "trawa" }
	pokaz:kapsula("wynik", { id = "krolik", wariant = "zwykly", rozmiar = "normal", dochod = 2, szansa = 3, nowy = true }) klatki(60) rowne(KA.Nowy.Visible, true, "pierwszy zwierzak w grze jest nowy") pokaz:kapsula("koniec")
	pokaz:kapsula("bohater", p) klatki(5) rowne(KA.Nowy.Visible, false, "przy HERO! nie ma starej plakietki") pokaz:kapsula("koniec")
	pokaz:kapsula("bohater", p) pokaz:kapsula("wynik", p) klatki(60) rowne(KAT.Text .. " " .. KA.Tablica.Nazwa.Text, "2 GOALS! TWO THE PENGUIN", "po SKIP od razu cała karta") rowne(KA.Tablica.Visible and KA.Nowy.Visible, true, "po SKIP tablica i NEW!") pokaz:kapsula("koniec")
end
-- prawdziwe `otwieraj` z init.client.luau na udawanej scenie: przy bohaterze trzask wieka nie pokazuje nazwy rzadkości, a po SKIP słychać tylko koniec jego motywu i to, co po nim
do
	local slychac, nazwy = {}, {}
	local Dzwiek = { kapsula = function(co, ile) table.insert(slychac, co .. (if type(ile) == "string" then ":" .. ile else "")) end }
	local pokaz = { awans = function(_, k) table.insert(nazwy, k) end, dodatek = function() end, kino = function() end }
	local otw, pas, g, kamera, Y, BC = nil, 0, { t = 0, otwOd = 0, klasa = 8, p = Vector3.new() }, {}, Vector3.new(0, 1, 0), CFrame.new()
	local function poOtwarciu() end
	local function pokazKotka() end
	--@kawalek zrodla/klient/init.client.luau|local PUENTA = |---------------------------------------------------------------- start
	local function scena(boh, skip, chwile, co) -- skip: w której klatce; scena staje wtedy od razu na końcu puenty (PUE), tak jak Otwieranie
		table.clear(slychac) table.clear(nazwy)
		otw = { t = 0, boh = boh, PUE = 3, strefa = "smocza", CH = { dzwieki = chwile, ladowanie = 0.5, dodatek = 99, powrot = 99, koniec = 99 } }
		function otw:ustaw(dt) self.t = if self.szybko and self.t < 3 then 3 + dt else self.t + dt return false end
		function otw:kino() return 0 end
		function otw:kamera() return CFrame.new(), 50 end
		for i = 1, 300 do
			if i == skip then
				if boh then table.insert(chwile, { 3.001, "popis", "temat" }) end
				otw.szybko = true
			end
			otwieraj(1 / 60)
		end
		return table.concat(slychac, " ") .. " | " .. table.concat(nazwy, " ")
	end
	local function akt() return { { 1, "otwarcie" }, { 1.5, "popis", "wita" }, { 2.9, "popis", "stuka" }, { 3.2, "popis", "klania" } } end
	local function zwykly() return { { 1, "otwarcie" }, { 1.5, "awans", 2 }, { 2.9, "popis", "skok" }, { 3.2, "laduje", 4 }, { 3.4, "popis", "ryk" } } end
	rowne(scena(true, nil, akt()), "otwarcie popis:wita popis:stuka popis:klania | ", "bohater: cały akt, bez nazwy rzadkości")
	rowne(scena(true, 100, akt()), "otwarcie popis:wita popis:temat popis:klania | ", "bohater po SKIP: koniec motywu i to, co po nim")
	rowne(scena(false, nil, zwykly()), "otwarcie awans popis:skok laduje popis:ryk | 1 2", "zwykły zwierzak bez zmian")
	rowne(scena(false, 100, zwykly()), "otwarcie awans laduje | 1 2", "zwykły po SKIP bez zmian: popis cicho, lądowanie słychać")
end
pokaz:kapsula("wynik", { id = "jelen", wariant = "gold", rozmiar = "huge", dochod = 350, szansa = 900 }) rowne(KA.Tablica.Wariant.Text, "HUGE GOLD", "po bohaterze zwykła karta bez zmian") pokaz:dodatek(false) rowne(KA.Tablica.Wariant.Text, "? ? ?", "i swoją tajemnicę ma dalej") pokaz:kapsula("koniec")

-- licznik następnej nagrody za gole (bohater albo strzał). Na boisku: po golu, dopiero po scenie, sam znika, nie zostawia śmieci
local LI = Interfejs.bohater.o
local NAG = Katalog.NAGRODY
local function nagrody(ilu) -- gracz ma już tyle pierwszych nagród z listy: bohaterowie stoją w zagrodzie, strzały są w skillach
	local l = {}
	st.skille = table.clone(przed.skille)
	for i = 1, ilu do local x = NAG[i] if x.bohater then table.insert(l, zw("b" .. i, x.id, 24 * x.razy)) else st.skille[x.id] = 1 end end
	return l
end
local function licznik() return LI.Napis.Text .. " " .. LI.Postep.Ile.Text end
local function cisza() Interfejs.ekran("boisko") klatki(260) end
local dwa = { zw("z1", "dwojka", 24) }
gracz(11, dwa) cisza() rowne(LI.Visible, false, "bez gola nic")
gracz(12, dwa) for _ = 1, 40 do czas(1 / 60) Interfejs.klatka(T, 1 / 60, true) end rowne(LI.Visible, false, "strzał jeszcze trwa: licznik nie zdradza gola")
Interfejs.ekran("scena") klatki(200) rowne(LI.Visible, false, "w scenie też nie")
Interfejs.ekran("boisko") klatki(20) rowne(LI.Visible, true, "po scenie") rowne(licznik(), "NEXT SHOT 11/77", "najpierw stary stan") klatki(40) rowne(LI.Postep.Ile.Text, "12/77", "i dolicza ten gol") rowne(LI.Palec.Visible, false, "na boisku nie łapie palca") local x1 = LI.Position klatki(60) rowne(LI.Position, x1, "stoi w miejscu") rowne(LI.UIScale.Scale, 1, "pełna wielkość")
klatki(120) rowne(LI.Visible, false, "znika sam") Interfejs.stan(st, st) klatki(60) rowne(LI.Visible, false, "ten sam gol tylko raz")
gracz(13, dwa) klatki(30) Interfejs.otworz("index") klatki(2) rowne(LI.Visible, false, "okno go chowa") klatki(20) KON.Index.Zamknij.Pressed:Fire() klatki(60) rowne(LI.Visible, false, "i już nie wraca")
gracz(DA.gole + 9, dwa) klatki(80) rowne(licznik(), "NEXT GOAL! 77/77", "zaległa: przy następnym golu, w kolejności goli") cisza()
for i, x in NAG do if x.gole > 2 then
	local przedtem = nagrody(i - 1)
	gracz(x.gole - 3, przedtem) cisza() gracz(x.gole - 2, przedtem) klatki(80) rowne(licznik(), (if x.bohater then "NEXT HERO " else "NEXT SHOT ") .. Kafle.postep(x, x.gole - 2), "następna nagroda: " .. x.id) cisza()
	gracz(x.gole - 1, przedtem) klatki(80) rowne(licznik(), "NEXT GOAL! " .. Kafle.postep(x, x.gole - 1), "za chwilę przyjdzie " .. x.id)
	rowne(LI.Ikona.ImageColor3 == B.BIEL, not x.bohater, "bohater to sylwetka, strzał widać od razu: " .. x.id) cisza()
end end
local komplet = nagrody(#NAG) gracz(OSTATNI.gole + 9, komplet) cisza() gracz(OSTATNI.gole + 10, komplet) klatki(80) rowne(LI.Visible, false, "ma wszystko: nic") Interfejs.ekran("lobby") klatki(30) rowne(LI.Visible, false, "ma wszystko: na placu też nic") Interfejs.ekran("boisko")
nagrody(0) gracz(0, {}) klatki(80) rowne(LI.Visible, false, "wyzerowana gra: nic") gracz(1, {}) klatki(80) rowne(licznik(), "NEXT GOAL! 1/2", "pierwszy gol: do Two brakuje jednego") cisza()
local ma = wszystko() for i = 2, 6 do gracz(i, {}) cisza() end rowne(wszystko(), ma, "śmieci po licznikach")
-- na placu: stoi na stałe, od razu z prawdziwą liczbą, i jest przyciskiem; znika przed oknem, sceną i w pierwszych krokach samouczka
gracz(12, dwa) Interfejs.ekran("lobby") klatki(2) rowne(LI.Visible and LI.Palec.Visible, true, "na placu stoi") rowne(licznik(), "NEXT SHOT 12/77", "od razu prawdziwa liczba") klatki(600) rowne(LI.Visible, true, "i nie znika") rowne(LI.UIScale.Scale, 1, "pełna wielkość")
gracz(13, dwa) klatki(2) rowne(LI.Postep.Ile.Text, "13/77", "liczy się na bieżąco") gracz(13, nagrody(2)) klatki(2) rowne(licznik(), "NEXT HERO 13/88", "następna z listy") nagrody(0) gracz(12, dwa) klatki(2)
hud:prosto(true) klatki(2) rowne(LI.Visible, false, "pierwsze kroki samouczka: jeszcze nic") hud:prosto(false) klatki(2) rowne(LI.Visible, true, "potem wraca")
hud.zazn = 1 klatki(2) rowne(LI.Visible, true, "w treningu widać") rowne(LI.Palec.Visible, false, "ale stukanie w trening nie otwiera okna") hud.zazn = nil klatki(2) rowne(LI.Palec.Visible, true, "po treningu znów przycisk")
Interfejs.ekran("scena") klatki(2) rowne(LI.Visible, false, "w scenie nic") Interfejs.ekran("lobby") klatki(2) rowne(LI.Visible, true, "po scenie wraca")
for _, dotyk in { true, false } do -- przewodnik pokazuje INDEX: na telefonie jego strzałka staje w miejscu licznika
	ekran(667, 375, dotyk) hud:przewodnik({ t1 = "COLLECT THEM ALL!", t2 = "OPEN THE INDEX!", swieci = "index" }) klatki(2) rowne(LI.Visible, not dotyk, "obok strzałki do INDEX-u") hud:przewodnik({}) klatki(2) rowne(LI.Visible, true, "bez strzałki wraca")
	hud:przewodnik({ t1 = "RED THREAD SHOT", t2 = "YOURS AT 77 GOALS!", swieci = "nagrody" }) klatki(2) rowne(LI.Visible and LI:FindFirstChild("Pierscien") ~= nil, true, "przewodnik pokazuje licznik") hud:przewodnik({}) klatki(2)
end
ekran(667, 375, true)
-- układ: na żadnym ekranie nie wchodzi na nic, co widać na boisku i na placu, ani na gałkę i skok Robloxa. 2X LUCK też wtedy stoi
local pary = 0
local czasSerwera = workspace.GetServerTimeNow
workspace.GetServerTimeNow = function() return 0 end
for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true }, { 1366, 1024, true }, { 1366, 768, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false } } do for _, gdzie in { "boisko", "lobby" } do
	ekran(e[1], e[2], e[3], e[4]) st.premiaDo = 0 Interfejs.ekran("boisko") hud:szczescie(50, 50, 60, 6.39) hud:rada("MORE LUCK = RARER PETS. KEEP RUNNING!") hud:nowosci(12) hud:lepsze(3) cisza()
	if gdzie == "lobby" then hud:szczescie() Interfejs.ekran("lobby") end
	gracz(50, dwa) st.premiaDo = 1790 gracz(51, dwa) hud:nowosci(12) hud:lepsze(3) st.monety, st.dochod = 1.234e17, 1.234e17 Interfejs.stan(st, { monety = true, dochod = true }) klatki(70)
	local W = e[1] .. "×" .. e[2] .. " " .. gdzie .. ": "
	rowne(G.Hud.Premia.Visible, true, W .. "2X LUCK")
	rowne(LI.Visible, true, W .. "licznik")
	local function pole(o) local p, s = o.AbsolutePosition, o.AbsoluteSize return { p.X, p.Y, p.X + s.X, p.Y + s.Y } end
	local m, inne = pole(LI), {}
	rowne(m[1] >= 0 and m[3] <= e[1] and m[4] <= e[2] - 58, true, W .. "na ekranie")
	local function dodaj(o) -- wszystko widoczne razem z dziećmi; napis to tylko jego litery
		if not o.Visible then return end
		local r, k = pole(o), o._klasa
		if k == "TextLabel" then
			if o.Text ~= "" then
				local s = math.min(r[3] - r[1], B.szer(o.Text:gsub("<[^>]+>", ""), 1) * (r[4] - r[2]) / B.WIERSZ)
				local x = if o.TextXAlignment == "TextXAlignment.Left" then r[1] elseif o.TextXAlignment == "TextXAlignment.Right" then r[3] - s else (r[1] + r[3] - s) / 2
				table.insert(inne, { x, r[2] + 0.14 * (r[4] - r[2]), x + s, r[4] - 0.2 * (r[4] - r[2]), if o.Name == "TextLabel" then o.Text else o.Name })
			end
		elseif k ~= "Frame" then table.insert(inne, { r[1], r[2], r[3], r[4], o.Name }) end
		for _, d in o:GetChildren() do if d:IsA("GuiObject") and d.Name ~= "Wypelnienie" and d.Name ~= "Blask" and d.Name ~= "Cien" then dodaj(d) end end
	end
	for _, o in G.Hud:GetChildren() do dodaj(o) end
	for _, o in { G.SklepGuzik, G.AdminGuzik } do dodaj(o) end
	if e[3] then
		local maly = math.min(e[1], e[2]) <= 500
		local s, g = if maly then 70 else 120, if maly then 100 else 195
		local dol = e[2] - 58
		table.insert(inne, { e[1] - (s * 1.5 - 10), dol - s - 20, e[1] - (s * 0.5 - 10), dol - 20, "skok Robloxa" })
		table.insert(inne, { 0, dol - g, g, dol, "gałka Robloxa" })
	end
	for _, n in inne do
		pary += 1
		rowne(m[1] < n[3] - 0.5 and n[1] < m[3] - 0.5 and m[2] < n[4] - 0.5 and n[2] < m[4] - 0.5, false, W .. "licznik nachodzi na " .. n[5] .. (" (%.0f %.0f %.0f %.0f; %.0f %.0f %.0f %.0f)"):format(m[1], m[2], m[3], m[4], n[1], n[2], n[3], n[4]))
	end
	st.premiaDo = 0 Interfejs.stan(st, st) cisza()
end end
workspace.GetServerTimeNow = czasSerwera
rowne(pary > 300, true, "sprawdzone pary: " .. pary) print("licznik nagród: sprawdzone pary", pary) hud:nowosci(0) hud:lepsze(0)

-- panel admina: bohater ma jedną postać, przycisk wielkości ustawia licznik tuż przed jego golem, drugiego egzemplarza nie ma
ekran(667, 375, true) Interfejs.ekran("lobby") gracz(0, {}) klatki(30) KON.Admin.Panel.Pressed:Fire()
local P, A = G.Admin.Rama.Strona_pokaz, G.Admin.Rama
while P.rozmiar.Napis.Text ~= "HUGE" do P.rozmiar.Activated:Fire() end
local ktory = {}
for _ = 1, #Katalog.PETY + #Katalog.SEKRETNE + #Katalog.BOHATEROWIE do
	P.petDalej.Activated:Fire() P["GIVE PET"].Activated:Fire()
	local x = Katalog.wg.PETY[proba_.pet.id]
	ktory[x.id] = true
	rowne(proba_.pet.rozmiar, x.rozmiar or "huge", "wielkość " .. x.id)
	if not x.bohater then continue end
	rowne(proba_.pet.wariant, "zwykly", "bez wariantu") rowne(P.Szansa.Text, x.gole .. " GOALS! · HERO", "gole i rzadkość") rowne(B.szer(P.rozmiar.Napis.Text, 3) <= P.rozmiar.Size.X.Offset - 8, true, "mieści się " .. P.rozmiar.Napis.Text)
	P.rozmiar.Activated:Fire() rowne(proba_.gole, x.gole - 1, "licznik tuż przed golem") rowne(proba_.pet, nil, "sam licznik") rowne(A.Uwaga.Text, x.gole - 1 .. " GOALS SET. SCORE ONE MORE!", "co dalej") rowne(B.szer(A.Uwaga.Text, 3) <= 540, true, "uwaga mieści się")
end
for _, l in { Katalog.PETY, Katalog.SEKRETNE, Katalog.BOHATEROWIE } do for _, x in l do rowne(ktory[x.id], true, "panel: jest " .. x.id) end end
gracz(2, dwa) while P.Szansa.Text ~= "2 GOALS! · HERO" do P.petDalej.Activated:Fire() end proba_ = nil P["GIVE PET"].Activated:Fire() rowne(proba_, nil, "drugiego nie ma o co prosić") rowne(A.Uwaga.Text, "YOU ALREADY HAVE THIS HERO", "i widać dlaczego")
-- strzał za gole: pierwsze GIVE SKILL daje, drugie oddaje i ustawia licznik tuż przed nim, żeby dało się obejrzeć, jak przychodzi
for _, x in NAG do if not x.bohater then
	P[x.id].Activated:Fire() st.skille = {} P["GIVE SKILL"].Activated:Fire() rowne(proba_.skill, x.id, "panel daje " .. x.id) rowne(proba_.oddajSkill, nil, "samo dawanie") rowne(B.szer(A.Uwaga.Text, 3) <= 540, true, "uwaga mieści się")
	st.skille = { [x.id] = 1 } P["GIVE SKILL"].Activated:Fire() rowne(proba_.oddajSkill, x.id, "drugie naciśnięcie oddaje " .. x.id) rowne(proba_.skill, nil, "i nie daje od razu") rowne(proba_.gole, x.gole - 1, "licznik tuż przed golem") rowne(A.Uwaga.Text, x.gole - 1 .. " GOALS SET. SCORE ONE MORE!", "co dalej") rowne(B.szer(A.Uwaga.Text, 3) <= 540, true, "uwaga mieści się")
end end
P.zwykly.Activated:Fire()
KON.Admin.Panel.Pressed:Fire()

for k, w in przed do st[k] = if w == false then nil else w end
Interfejs.stan(st, st) ekran(1280, 720, false) Interfejs.ekran("lobby") klatki(300)
