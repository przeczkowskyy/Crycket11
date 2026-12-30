local st = { monety = 300, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = { bramka02 = true }, bramka = "bramka02", notesy = { "notes1", "notes1", "notes2" }, skille = { klebek = 1 }, skill = nil, zagroda = {}, plecak = {}, miejsca = 5, dochod = 0 }
for i = 1, 100 do table.insert(if i <= 5 then st.zagroda else st.plecak, { uid = "u" .. i, id = "krolik", wariant = "zwykly", rozmiar = "normal", dochod = 200 - i }) end
local dziennik, odp = {}, true
local proba_ -- o co ostatnio poprosił panel admina
local function slowa(w) for i, x in w do w[i] = if type(x) == "table" then "{" .. table.concat(x, ",") .. "}" else tostring(x) end return table.concat(w, " ") end
Interfejs.start({ akcja = function(...) table.insert(dziennik, slowa({ ... })) if odp then return true, {} end return false, "Not enough coins" end, trzymaj = function(id) table.insert(dziennik, "trzymaj " .. id) end, slot = function(i) table.insert(dziennik, "slot " .. i) end,
	admin = { proba = function(x) table.insert(dziennik, "proba") proba_ = x return true end, stan = function() return st end } })
Interfejs.stan(st, st)
local hud, pokaz, KON = Interfejs.hud, Interfejs.pokaz, Interfejs.B.konteksty
local function ost() return dziennik[#dziennik] end
local function rowne(a, b, co) if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local G = PG.Crycket11
local L, INF = G.okno.Rama.Lista, G.okno.Rama.Info
local function zamknij() klatki(20) KON.Okno.Zamknij.Pressed:Fire() klatki(20) end
Interfejs.ekran("lobby") klatki(30)
-- sloty tylko zajęte, plecak z klawisza, dotyku i na boisku
local n = 0 for i = 1, 9 do if G.Hud.Sloty["Slot" .. i].Visible then n += 1 end end
rowne(n, 4, "sloty") rowne(G.Hud.Pasek.Size.X.Offset, 300, "pasek przy 4 slotach")
KON.Lobby.Slot3.Pressed:Fire() rowne(ost(), "slot 3", "slot")
KON.Lobby.Plecak.Pressed:Fire() rowne(G.okno.Visible, true, "plecak otwarty") rowne(G.Hud.Visible, false, "hud schowany")
rowne(INF.Guzik ~= nil, true, "opis domyślnie: zwykłe kopnięcie") zamknij() rowne(G.okno.Visible, false, "zamknięty")
Interfejs.ekran("boisko") KON.Boisko.Plecak.Pressed:Fire() rowne(G.okno.Visible, true, "plecak z boiska") zamknij() Interfejs.ekran("lobby")
-- skille: widać tylko zdobyte i zwykłe kopnięcie, na końcu; założenie
local function kafli() local n = 0 for _, x in L:GetChildren() do if x.Name:sub(1, 5) == "Kafel" and x.Visible then n += 1 end end return n end
Interfejs.otworz("plecak", "skille") rowne(kafli(), 3, "zdobyty skill, zwykłe kopnięcie i strzał za gole do odblokowania") rowne(L:FindFirstChild("Pusto"), nil, "bez zachęty, gdy jest skill")
L.Kafel2.Activated:Fire() rowne(INF.Nazwa.Text, "PLAIN KICK", "zwykłe na końcu")
L.Kafel1.Activated:Fire() INF.Guzik.Activated:Fire() rowne(ost(), "zaloz skille klebek", "EQUIP skilla")
-- strzał za gole: przygaszony, z licznikiem, który rośnie z golami; dopiero zdobyty da się założyć
do
	local gole = st.gole
	local function napisy(o, l) for _, d in o:GetChildren() do if d:IsA("TextLabel") then l[d.Text] = true end napisy(d, l) end return l end
	for _, n in { 0, 12, 76 } do
		st.gole = n Interfejs.stan(st, { gole = true })
		local jest = napisy(L.Kafel3, {})[n .. "/77"]
		rowne(jest, true, "licznik goli na kafelku " .. n) L.Kafel3.Activated:Fire()
		local opis = napisy(INF, {})
		rowne(opis["SCORE 77 GOALS"] and opis[n .. "/77"], true, "opis strzału do odblokowania") rowne(INF.Guzik.Napis.Text, "LOCKED", "nie da się założyć")
		local ile = #dziennik INF.Guzik.Activated:Fire() rowne(#dziennik, ile, "LOCKED nic nie robi")
	end
	local bylo = st.skille st.gole, st.skille = 77, { klebek = 1, bracia = 1 } Interfejs.stan(st, { gole = true, skille = true }) rowne(kafli(), 3, "zdobyty: już bez kłódki")
	L.Kafel1.Activated:Fire() rowne(INF.Guzik.Napis.Text, "EQUIP", "zdobyty da się założyć")
	-- powtórki
	st.gole, st.skille = 0, { klebek = 4 } Interfejs.stan(st, { gole = true, skille = true }) rowne(L.Kafel1.Plus.Text, "+3", "trzy powtórki") rowne(L.Kafel1.Plus.Visible, true, "widać plusy") L.Kafel1.Activated:Fire()
	st.skille = { klebek = 1 } Interfejs.stan(st, { skille = true }) rowne(L.Kafel1.Plus.Visible, false, "bez powtórek bez plusa")
	-- samouczek w oknie: zdanie na dolnym pasku i pierścień na zakładce
	Interfejs.rada({ rada = { "TAP GOALS!", "bramki" } }) Interfejs.hud:podswietl("okno") klatki(2) rowne(G.okno.Rama.Uwaga.Text, "TAP GOALS!", "pasek") rowne(Interfejs.hud.dymek.ring.Parent, G.okno.Rama.Zakl_bramki, "świeci zakładka") rowne(Interfejs.torba(), "skille", "która zakładka")
	Interfejs.rada({ rada = { "TAP BOOTS!", "buty" } }) Interfejs.hud:podswietl("okno") klatki(2) rowne(Interfejs.hud.dymek.ring.Parent, G.okno.Rama.Zakl_buty, "przeskakuje na następną")
	Interfejs.rada({}) Interfejs.hud:podswietl(nil) klatki(2) rowne(G.okno.Rama.UwagaTlo.Visible, false, "pasek znika") rowne(Interfejs.hud.dymek.ring.Parent, nil, "pierścień też")
	st.gole, st.skille = gole, bylo Interfejs.stan(st, st) klatki(20) L.Kafel1.Activated:Fire()
end
st.skill = "klebek" Interfejs.stan(st, { skill = "klebek" }) rowne(INF.Guzik.Activated ~= nil, true, "") local ile = #dziennik INF.Guzik.Activated:Fire() rowne(#dziennik, ile, "EQUIPPED nic nie robi")
-- notatniki: jeden kafelek z ×2, HOLD zamyka okno
Interfejs.otworz("plecak", "notesy") -- otwarte już: nic
KON.Okno.ZaklPrawo.Pressed:Fire() rowne(kafli(), 2, "dwa rodzaje notatników")
rowne(INF.Nazwa.Text .. " " .. INF.Nazwa2.Text .. " " .. INF.Ile.Text, "SCHOOL NOTEBOOK x2", "liczba") klatki(20) INF.Guzik.Activated:Fire() rowne(ost(), "trzymaj notes1", "HOLD") rowne(G.okno.Visible, false, "HOLD zamyka")
-- sam zwykły strzał: jeden kafelek i zachęta zależna od tego, czy notatnik już jest; nowy skill od razu dochodzi
local ma, mial = st.skille, st.notesy
klatki(20) st.skille, st.skill = {}, "zwykly" Interfejs.stan(st, { skille = true }) Interfejs.otworz("plecak", "skille") rowne(kafli(), 2, "sam zwykły strzał i strzał za gole") rowne(L.Pusto.Text .. " " .. L.Pusto2.Text, "OPEN YOUR NOTEBOOK TO GET A NEW SKILL!", "zachęta z notatnikiem")
st.notesy = {} Interfejs.stan(st, { notesy = true }) rowne(L.Pusto.Text .. " " .. L.Pusto2.Text, "BUY A NOTEBOOK TO GET A NEW SKILL!", "zachęta bez notatnika")
st.skille = { klebek = 1, smok = 1, dzwiek = 3 } Interfejs.stan(st, { skille = true }) rowne(kafli(), 5, "trzy zdobyte, zwykły i strzał za gole") rowne(L:FindFirstChild("Pusto"), nil, "zachęta znika") rowne(INF.Nazwa.Text, "PLAIN KICK", "opis założonego")
st.skille, st.notesy, st.skill = ma, mial, "klebek" Interfejs.stan(st, st) zamknij()
-- pasek poziomu: napisy, płynny postęp, awans dobija do końca i rusza od zera
local PAS = G.Hud.Pasek
rowne(PAS.Poziom.Text .. " " .. PAS.Postep.Text, "LEVEL 7 22/40", "napisy paska")
st.poziom, st.xp, st.xpMax = 8, 3, 45 Interfejs.stan(st, { poziom = 8, xp = 3, xpMax = 45 }) rowne(PAS.Poziom.Text .. " " .. PAS.Postep.Text, "LEVEL 7 40/40", "napis czeka na koniec paska")
klatki(2) st.monety += 1 Interfejs.stan(st, { monety = st.monety }) rowne(PAS.Poziom.Text .. " " .. PAS.Postep.Text, "LEVEL 7 40/40", "monety w trakcie awansu nic nie psują")
local px, zera, awans = hud.pasek.x, 0, nil
for i = 1, 90 do klatki(1) if hud.pasek.x < px then zera += 1 awans = i rowne(px, 1, "przed zerem pełny") rowne(hud.pasek.x, 0, "od zera") end px = hud.pasek.x end
rowne(zera, 1, "jeden awans") rowne(PAS.Postep:FindFirstChildOfClass("UIScale"), nil, "awans to nie zwykłe kopnięcie") hud.pasek:stan(8, 3, 45) rowne(PAS.Postep:FindFirstChildOfClass("UIScale"), nil, "ten sam stan: bez podskoku") rowne(PAS.Poziom.Text .. " " .. PAS.Postep.Text, "LEVEL 8 3/45", "napisy po awansie") rowne(px, 3 / 45, "postęp po awansie") rowne(PAS.Blask.Visible, false, "poświata zgasła") print("awans trwa klatek:", awans)
for _, szer in { 240, 300, 396, 520 } do -- wypełnienie nie wychodzi z ramy paska
	hud.pasek:szerokosc(szer) rowne(PAS.Size.X.Offset, szer, "szerokość paska")
	for _, u in { 0, 0.0001, 0.01, 0.5, 0.99, 1 } do
		hud.pasek.x = u hud.pasek:_rysuj()
		local w = hud.pasek.wyp
		rowne(w.Visible, u * (szer - 16) >= 1, "wypełnienie widać przy " .. u)
		rowne(w.Position.X.Offset, 8, "lewy brzeg wypełnienia") rowne(w.Size.X.Offset <= szer - 16, true, "prawy brzeg wypełnienia") rowne(w.Position.Y.Offset + w.Size.Y.Offset <= PAS.Size.Y.Offset - 8, true, "dół wypełnienia")
	end
end
hud.pasek:stan(1, 0, 10) hud.pasek:stan(st.poziom, st.xp, st.xpMax) klatki(120) hud:uloz()
-- puste buty
klatki(20) Interfejs.otworz("plecak", "buty") rowne(L.Pusto.Text .. " " .. L.Pusto2.Text, "NO BOOTS YET. VISIT THE SHOP!", "pusto") rowne(INF.Visible, false, "bez opisu")
-- zwierzaki: cała zakładka PETS
KON.Okno.ZaklPrawo.Pressed:Fire() KON.Okno.ZaklPrawo.Pressed:Fire()
rowne(L.Visible, false, "zwierzaki mają własną listę") rowne(L:FindFirstChild("Pusto"), nil, "bez pustego")
local PT = G.okno.Rama.Pety
local POLE, PASEK, DOL = PT.Lista.Pole, PT.Pasek, PT.NaDol
do
--@plik narzedzia/podglad/ekran_pety.luau
end
local sk = 1 -- punktów ekranu na jednostkę listy; ustawia każdy, kto przewija
local ileInst = 0 local function licz(o) for _, d in o._dz do ileInst += 1 licz(d) end end
-- pad: zaznaczenie wchodzi na kafelek, po kliknięciu na przycisk
ekran(1280, 720, false, true) Interfejs.otworz("plecak", "bramki") rowne(GS.SelectedObject.Name, "Kafel2", "pad: założona bramka") L.Kafel1.Activated:Fire() rowne(GS.SelectedObject.Name, "Guzik", "pad: przycisk")
INF.Guzik.Activated:Fire() st.bramka = "bramka01" Interfejs.stan(st, { bramka = true }) rowne(GS.SelectedObject.Name, "Guzik", "pad: po odświeżeniu") KON.Okno.ZaklLewo.Pressed:Fire() rowne(GS.SelectedObject.Name, "Zakl_buty", "pad: pusta zakładka") zamknij() rowne(GS.SelectedObject, nil, "pad: po zamknięciu")
Interfejs.otworz("buty") rowne(GS.SelectedObject._p.Parent.Name, "but01", "pad: sklep") zamknij() ekran(1280, 720, false)
-- otwieranie w kółko nie zostawia śmieci
local function wszystko() ileInst = 0 licz(G) return ileInst end
for _ = 1, 2 do for _, z in { "skille", "pety" } do Interfejs.otworz("plecak", z) zamknij() end Interfejs.otworz("buty") zamknij() end
local a = wszystko() for _ = 1, 6 do for _, z in { "skille", "pety" } do Interfejs.otworz("plecak", z) zamknij() end Interfejs.otworz("buty") zamknij() end rowne(wszystko(), a, "śmieci po otwieraniu")
-- lot: różna długość, liczba klatek, pominięcie, zwykłe kopnięcie
local traf = {} pokaz.naTraf = function(i, n) table.insert(traf, i) end
for _, sek in { 1, 2.5, 0.1 } do for _, w in { { 7.4, 3.7 }, { 360, 12 }, { 3, 3 }, { 1.5, 1 } } do
	traf = {} local kl = math.max(1, math.floor(sek * 60)) local pop = 0
	for i = 0, kl do pokaz:lot(w[1], i / kl, Interfejs.B.ZLOTO, Vector3.new(0, 3, -20), w[2]) klatki(1)
		local x = tonumber((G.Lot:FindFirstChildOfClass("TextLabel").Text:gsub("x", ""))) if x < pop then error("liczba spada") end pop = x end
	rowne(G.Lot:FindFirstChildOfClass("TextLabel").Text, hud.mnoznik and Interfejs.mnoznik(w[1]) or "", "koniec lotu") pokaz:lot(nil) rowne(G.Lot.Visible, false, "lot schowany")
	for i = 1, 16 do rowne(PG.Swiat["Listek" .. i].Visible, false, "listek " .. i) end
	print(("lot %.1f s, %s→%s: trafień %d, ostatnie %s"):format(sek, w[2], w[1], #traf, tostring(traf[#traf])))
end end
pokaz:lot(7.4, 0.4, nil, nil, 3.7) klatki(1) pokaz:lot(7.4, 0.5, nil, Vector3.new(0, 0, 50), 3.7) pokaz:lot(nil) -- bez miejsca piłki i piłka za kamerą
pokaz:kapsula("tasma", { szansa = 900, nazwa = "???" }, "trawa") pokaz:kapsula("wynik", { id = "jelen", wariant = "zwykly", rozmiar = "normal", dochod = 350, szansa = 900, nowy = true }) pokaz:kapsula("koniec") pokaz:kapsula("tasma", { szansa = 9, nazwa = "???" })
hud:zachec("PEN SLOT 7", 750) rowne(G.Hud.Zacheta.Visible, true, "") hud:zachec(nil) rowne(G.Hud.Zacheta.Visible, false, "zachęta schowana")
-- duży update: każda rzecz z Katalogu ma swoje obrazki, a jej nazwa i cena mieszczą się na karcie
do
	local B, ATLAS, Skille, Liczby = Interfejs.B, require(CR.Atlas), require(CR.Skille), require(CR.Liczby)
	local function jest(n) rowne(ATLAS[n] ~= nil, true, "obrazek " .. n) end
	for _, g in { "BUTY", "BRAMKI", "NOTATNIKI", "PETY" } do
		for _, x in Katalog[g] do
			jest(x.id)
			if g == "BRAMKI" or g == "NOTATNIKI" then jest(x.id .. "_m") end
			rowne(B.szer(x.nazwa, 4, true) <= 748 - 200 - 114 - 8, true, "nazwa na karcie: " .. x.nazwa) -- karta 760: ikona z lewej, przycisk 200 z prawej
			rowne(B.szer(x.nazwa, 3, true) <= 320 - 8, true, "nazwa w plecaku: " .. x.nazwa)
			if x.cena then rowne(B.szer(Liczby.skrot(x.cena), 4) + 8 <= 200 - 20 - B.rozmiar("moneta_m") - 6, true, "cena: " .. x.nazwa) end
		end
	end
	for _, k in Katalog.SKILLE do
		local a = Skille.A[k.id]
		if not k.zawsze then jest(a.ikona) end
		jest(a.ikona .. "_m") jest((if k.zawsze then "SkillZwykly" else a.ikona) .. "_o")
		for _, c in utf8.codes(a.jp or "") do jest(string.format("zn%x", c)) end
		rowne(B.szer(k.nazwa, 3, true) <= 320 - 8, true, "nazwa w plecaku: " .. k.nazwa)
	end
	for _, k in Katalog.KOLORY do jest("karta" .. k .. "_190x20") jest("karta" .. k .. "_190x27") end
	for _, n in { "Slot4", "kafelM", "tablM_100x18", "tablM_124x24" } do jest(n) end
	-- skróty Qa i Qi: złote litery, portfel się mieści, kafelek nie zgłasza błędu
	local l = B.napis(G, { Text = "", Px = 4 })
	for _, w in { { 1.5e6, "1.5", "M" }, { 1.234e17, "123.4", "Qa" }, { 1e18, "1", "Qi" } } do B.pisz(l, Liczby.skrot(w[1]) .. "/s") rowne(l.Text, w[2] .. '<font color="#FFDE60">' .. w[3] .. "</font>/s", "złota litera") end
	l:Destroy()
	rowne(B.szer("123.4Qa", 4) * 0.9 <= G.okno.Rama.Pieniadze.Napis.Size.X.Offset, true, "portfel w oknie: litery maleją najwyżej o dziesiątą część") rowne(B.szer("+123.4Qa/s", 3) <= 200, true, "zarobek na ekranie") rowne(B.szer("123.4Qa", 4) <= 180, true, "monety na ekranie")
	-- rzadkości: od MYTHIC w górę obręcz z koroną, piłka w otworze zostaje na miejscu, własny kafelek i rama w obu miarach
	local WIELKA = { mythic = "M", divine = "D", primal = "Primal", astral = "Astral", ascended = "Ascended", eternal = "Eternal", godly = "Godly", omega = "Omega", secret = "Secret", hero = "Hero" }
	local NAD = { immortal = "Immortal", supreme = "Supreme", limitless = "Limitless" } -- mają tylko zwierzaki, więc bez obręczy
	for _, id in Katalog.NAD do for _, x in { "kafel" .. NAD[id], "tabl" .. NAD[id] .. "_100x18", "tabl" .. NAD[id] .. "_124x24" } do jest(x) end end
	local OBRECZ = { common = "Slot1", uncommon = "Slot2", rare = "Slot2", epic = "Slot3", legendary = "Slot3", mythic = "Slot4", divine = "Slot5", premium = if ATLAS.SlotPremium then "SlotPremium" else "Slot5" }
	for rz, n in WIELKA do
		local o = OBRECZ[rz] or "Slot" .. n
		for _, x in { "kafel" .. n, "tabl" .. n .. "_100x18", "tabl" .. n .. "_124x24", o } do jest(x) end
		rowne(ATLAS[o][5], ATLAS.Slot4[5], "obręcz tej samej wysokości: " .. rz)
	end
	-- plecak z zagrodą: miejsca mają miarę kafelka, bo zwierzak staje dokładnie na nich, a biała obwódka miarę złotej
	for n, wz in { miejsce = "kafel", miejsceP = "kafel", kafelB = "kafelO" } do jest(n) for i = 4, 6 do rowne(ATLAS[n][i], ATLAS[wz][i], n .. " w mierze " .. wz) end end
	for _, n in { "okno_240x115", "okno_240x150", "plyta_80x80", "plyta_80x115", "plyta_134x15", "guzO_30x14" } do jest(n) end
	local function wycinek(n) return Vector2.new(ATLAS[n][2], ATLAS[n][3]), require(CR.Grafiki)[ATLAS[n][1]] end
	local function kafelek(rz) return (wycinek("kafel" .. (WIELKA[rz] or NAD[rz] or ""))) end
	local function rama(rz, miara) return (wycinek("tabl" .. (WIELKA[rz] or NAD[rz] or "R") .. "_" .. miara)) end
	rowne(#Katalog.DRABINA, 14, "stopni rzadkości")
	for nr, id in Katalog.DRABINA do rowne(Katalog.RZADKOSCI[id].nr, nr, "miejsce " .. id .. " na drabinie") end
	local function obraz(n, nazwa) local o, z = wycinek(nazwa) return n.ImageRectOffset == o and n.Image == z end
	local S = G.Hud.Strzal
	local function srodek() return S.Size.Y.Offset / 2 - hud.strzalI.Position.Y.Offset end -- od dołu przycisku do środka obrazu
	local mialS, mialK = st.skill, st.skille
	local PRYZMAT = Katalog.wg.SKILLE.pryzmat.nr -- MYTHIC; plecak ma tu strzały do niego włącznie, od najmocniejszego
	st.skille = {} for _, k in Katalog.SKILLE do if k.nr <= PRYZMAT then st.skille[k.id] = 1 end end
	st.skill = "smok" Interfejs.stan(st, { skill = true }) local y = srodek() rowne(obraz(S, "Slot4"), false, "legendarny bez korony")
	st.skill = "grom" Interfejs.stan(st, { skill = true }) rowne(obraz(S, "Slot4"), true, "MYTHIC z koroną") rowne(srodek(), y, "otwór obręczy w tym samym miejscu")
	local bylyRz = {}
	for _, k in Katalog.SKILLE do -- każdy skill: obręcz jego rzadkości, otwór zawsze w tym samym miejscu
		st.skill = k.id Interfejs.stan(st, { skill = true }) bylyRz[k.rzadkosc] = true
		rowne(obraz(S, OBRECZ[k.rzadkosc] or "Slot" .. WIELKA[k.rzadkosc]), true, "obręcz " .. k.rzadkosc .. ": " .. k.id) rowne(srodek(), y, "otwór obręczy: " .. k.id)
		if Katalog.RZADKOSCI[k.rzadkosc].nr > Katalog.RZADKOSCI.divine.nr then rowne(-hud.obrotO.Position.Y.Offset >= S.Size.Y.Offset - S.Position.Y.Offset - 8, true, "SPIN nad ozdobą obręczy: " .. k.id) end
	end
	for _, id in Katalog.DRABINA do rowne(bylyRz[id], true, "jest skill " .. id) end
	st.skill = "pryzmat" Interfejs.stan(st, { skill = true })
	klatki(20) Interfejs.otworz("plecak", "skille") rowne(kafli(), PRYZMAT + 1, "wszystkie skille do pryzmatu i strzał za gole") rowne(INF.Nazwa.Text .. " " .. INF.Dodatek.Text, "PRISM OVERDRIVE MYTHIC", "najmocniejszy pierwszy")
	rowne(L.Kafel1.ImageRectOffset, kafelek("mythic"), "kafelek MYTHIC") rowne(L["Kafel" .. PRYZMAT - Katalog.wg.SKILLE.lod.nr + 1].ImageRectOffset, kafelek("legendary"), "kafelek LEGENDARY")
	st.skill, st.skille = mialS, mialK Interfejs.stan(st, { skill = true, skille = true }) rowne(L.Kafel1.ImageRectOffset, kafelek("common"), "kafelek wraca do zwykłego") zamknij()
	pokaz:kapsula("wynik", { id = "tygrys", wariant = "zwykly", rozmiar = "normal", dochod = 1.5e10, szansa = Wzory.szansa("tygrys", "zwykly", "normal") })
	rowne(G.Szansa.Tablica.ImageRectOffset, rama(Wzory.rzadkoscPeta("tygrys", "zwykly", "normal"), "100x18"), "rama tygrysa") rowne(G.Szansa.Tablica.Rama.ImageRectOffset, G.Szansa.Tablica.ImageRectOffset, "ta sama rama nad tłem") klatki(10)
	pokaz:kapsula("wynik", { id = "krab", wariant = "zwykly", rozmiar = "normal", dochod = 1, szansa = 2 }) rowne(G.Szansa.Tablica.ImageRectOffset, rama("uncommon", "100x18"), "zwykła rama") local c = G.Szansa.Tablica.Tlo.BackgroundColor3 klatki(20) rowne(G.Szansa.Tablica.Tlo.BackgroundColor3, c, "zwykłe tło stoi") pokaz:kapsula("koniec")
	-- EMERALD, RUBY, trzy największe wielkości, DIVINE i SECRET: obrazki, napisy i liczby w plecaku
	do
		for i, w in Katalog.WARIANTY do if i > 1 then jest("war_" .. w.id) end end
		for i, r in Katalog.ROZMIARY do if i > Katalog.wg.ROZMIARY.normal.nr then jest(r.id .. "_m") end end
		for _, p in Katalog.PETY do jest(p.id .. "_g") end
		local mialZ, mialP, mialM, mialT = st.zagroda, st.plecak, st.miejsca, st.monety
		st.miejsca, st.monety, st.zagroda, st.plecak = 5, 1e18, {}, {}
		local krolewski = { id = "panda", nazwa = "Goalie Panda", rzadkosc = "secret", procent = 0.5, razy = 10, kula = true } -- zwierzak z kuli za Robux: bez strefy i „1 in N”, a SELL działa dopiero po drugim stuknięciu
		local stary = Katalog.wg.PETY.panda
		Katalog.wg.PETY.panda = krolewski
		local lista, tla, nr = { { id = "panda", wariant = "zwykly", rozmiar = "normal", kula = true } }, {}, 0
		for _, w in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do table.insert(lista, { id = "tygrys", wariant = w.id, rozmiar = r.id }) end end
		for _, p in Katalog.PETY do table.insert(lista, { id = p.id, wariant = "zwykly", rozmiar = "normal" }) end
		for _, id in { "krolik", "jelen", "ryu" } do for i, w in Katalog.WARIANTY do for j, r in Katalog.ROZMIARY do if i == 1 or j == Katalog.wg.ROZMIARY.normal.nr then table.insert(lista, { id = id, wariant = w.id, rozmiar = r.id }) end end end end -- pierwsza i ostatnia kraina: razem cała drabina nazw
		for _, p in lista do
			nr += 1
			local x = { uid = "n" .. nr, id = p.id, wariant = p.wariant, rozmiar = p.rozmiar, dochod = if p.kula then 5 else Wzory.dochod(p.id, p.wariant, p.rozmiar) }
			st.zagroda = { x } klatki(20) Interfejs.stan(st, st) Interfejs.otworz("plecak", "pety") POLE.Zagr1.Activated:Fire()
			local co = p.id .. " " .. p.wariant .. " " .. p.rozmiar
			local rz = if p.kula then "secret" else Wzory.rzadkoscPeta(p.id, p.wariant, p.rozmiar)
			tla[rz] = true
			rowne(POLE.Zagr1.ImageRectOffset, kafelek(rz), "kafelek " .. rz .. ": " .. co)
			rowne(INF:FindFirstChild("Sprzedaj") ~= nil, true, "SELL: " .. co)
			if p.kula then
				local bylo = ost() INF.Sprzedaj.Activated:Fire() rowne(ost(), bylo, "zwierzak z kuli: pierwsze SELL tylko pyta")
				INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj n" .. nr, "zwierzak z kuli: drugie SELL sprzedaje")
			end
			-- napisy opisu nie wychodzą z pola ani na kafelek
			for _, t in INF:GetChildren() do
				if t._klasa == "TextLabel" and t.Position.X.Offset > 0 then
					local px = t.TextSize / 10.24
					local szer = B.szer(t.Text, px * 9 / 8, t.Name == "Nazwa")
					local lewy = t.Position.X.Offset - t.AnchorPoint.X * szer
					rowne(lewy >= (if t.Position.Y.Offset > 70 then 112 else 0) and lewy + szer <= 320, true, "mieści się w opisie: " .. t.Text .. " (" .. co .. ")")
				elseif t.Name == "Sprzedaj" then
					t = t.Cena rowne(t.Position.X.Offset + B.szer(t.Text, 3) <= 264 - 4, true, "cena sprzedaży: " .. t.Text .. " (" .. co .. ")")
				elseif t.Name == "Guzik" then
					rowne(t.Napis.Position.X.Offset >= 6 and t.Zmiana.Position.X.Offset + B.szer(t.Zmiana.Text, 3) <= 264 - 6, true, "przycisk zagrody: " .. t.Napis.Text .. " " .. t.Zmiana.Text .. " (" .. co .. ")")
				end
			end
			zamknij()
		end
		for _, l in { Katalog.DRABINA, Katalog.NAD } do for _, rz in l do rowne(tla[rz], true, "wypróbowana rzadkość " .. rz) end end
		Katalog.wg.PETY.panda = stary
		st.zagroda, st.plecak, st.miejsca, st.monety = mialZ, mialP, mialM, mialT Interfejs.stan(st, st)
	end
	-- sklep otwiera się na pierwszej nowej rzeczy, a pad zaznacza jej przycisk; kto ma wszystko, widzi koniec listy
	local mial = { st.buty, st.but, st.monety }
	local function gora() return math.floor(L.CanvasPosition.Y / sk / 84 + 0.5) end
	for _, w in { { 0, 0, "but01" }, { 1, 0, "but02" }, { 12, 11, "but13" }, { 18, 17, "but19" }, { #Katalog.BUTY - 1, #Katalog.BUTY - 2, Katalog.BUTY[#Katalog.BUTY].id }, { #Katalog.BUTY, #Katalog.BUTY - 2, Katalog.BUTY[#Katalog.BUTY].id } } do
		st.buty = {} for nr, x in Katalog.BUTY do if nr <= w[1] then st.buty[x.id] = true end end
		Interfejs.stan(st, { buty = true }) ekran(1280, 720, false, true)
		sk = Interfejs.pokaz.skala() * G.okno.Rama:FindFirstChildOfClass("UIScale").Scale
		Interfejs.otworz("buty") klatki(3) rowne(gora(), w[2], "góra listy, gdy jest butów " .. w[1]) rowne(GS.SelectedObject._p.Parent.Name, w[3], "pad: pierwsza nowa rzecz")
		L.CanvasPosition = Vector2.new(0, 84 * sk) st.monety += 1e15 Interfejs.stan(st, { monety = st.monety }) rowne(gora(), 1, "odświeżenie nie przewija") st.monety = mial[3] zamknij()
	end
	st.monety = 2e11 Interfejs.stan(st, { monety = st.monety }) Interfejs.otworz("notatniki") rowne(GS.SelectedObject._p.Parent.Name, "notes4", "notatniki: najdroższy, na który stać") zamknij()
	st.but = Katalog.BUTY[#Katalog.BUTY].id Interfejs.stan(st, { but = true }) Interfejs.otworz("plecak", "buty") rowne(L.CanvasPosition.Y > 0, true, "plecak przewija do założonych butów") rowne(G.okno.Rama.Lista.Zaznaczenie.Visible, true, "zaznaczone") zamknij()
	st.buty, st.but, st.monety = table.unpack(mial, 1, 3) Interfejs.stan(st, st) ekran(1280, 720, false)
	-- trzy ostatnie krainy i sekretne strzały: kafle, godła na plansze starcia, złoty „?” przed zdobyciem (nazwa i szansa od początku jawne) i najcenniejszy kafelek w plecaku
	do
		for _, n in { "SkillSekret", "SkillSekret_m", "ObronaLawina", "ObronaRonin", "ObronaWrota", "KrainaLodowiec", "KrainaMiasto", "KrainaOlimp" } do jest(n) end
		local Godla = (function()
--@plik zrodla/pojedynek/Wspolne/Godla.luau
		end)()
		local function godlo(n)
			local g = Godla[n] rowne(g ~= nil and #g.r == 16, true, "godło: " .. n)
			for _, w in g.r do rowne(#w, 16, "szerokość godła: " .. n) for i = 1, 16 do local c = w:sub(i, i) rowne(c == "." or g.b[c] ~= nil, true, "barwa „" .. c .. "” w godle: " .. n) end end
		end
		for _, k in Katalog.SKILLE do godlo(k.nazwa) end
		for _, s in Katalog.STREFY do godlo(s.bramkarz) end
		local mialS, mialK, mialN = st.skill, st.skille, st.notesy
		local tajne = {} for _, k in Katalog.SKILLE do if k.rzadkosc == "secret" then table.insert(tajne, k) end end
		rowne(#tajne > 0, true, "są sekretne strzały")
		local function ikona(n, nazwa) return n._klasa == "ImageLabel" and n.ImageRectOffset == Vector2.new(ATLAS[nazwa][2], ATLAS[nazwa][3]) and n.Image == require(CR.Grafiki)[ATLAS[nazwa][1]] end
		for _, mam in { false, true } do
			st.skill, st.skille = "zwykly", {} if mam then for _, k in tajne do st.skille[k.id] = 1 end end
			st.notesy = {} for _, n in Katalog.NOTATNIKI do table.insert(st.notesy, n.id) end
			Interfejs.stan(st, st) klatki(20) Interfejs.otworz("notatniki")
			for _, n in Katalog.NOTATNIKI do
				local k, suma, sekret = L[n.id], 0, nil
				for id, x in n.szanse do suma += x if Katalog.wg.SKILLE[id].rzadkosc == "secret" then sekret = { id, x } end end
				rowne(math.abs(suma - 100) < 1e-6, true, "szanse razem 100%: " .. n.id)
				rowne(k.Szczescie.Text, "SKILL LUCK x" .. require(CR.Liczby).skrot(n.szczescie), "szczęście notatnika na karcie: " .. n.id)
				rowne(k.Szczescie.Position.X.Offset + B.szer(k.Szczescie.Text, 3) <= k.Guzik.Position.X.Offset - k.Guzik.Size.X.Offset, true, "szczęście nie wchodzi na cenę: " .. n.id)
				-- płatne losowanie (łapki można kupić za Robux): przed kupnem widać każdy możliwy wynik z prawdziwym procentem, a to, co widać, daje razem równo 100
				local setne, ile, ma = 0, 0, 0
				for id, x in n.szanse do
					ma += 1
					local sek = sekret and sekret[1] == id
					local gdzie, obr = if sek then k:FindFirstChild("Sekret") else k, if sek and not mam then "SkillSekret_m" else Skille.A[id].ikona .. "_m"
					local w = {} for _, i in gdzie:GetChildren() do if ikona(i, obr) then for _, t in gdzie:GetChildren() do if t.Name == "Szansa" and (sek or math.abs(t.Position.X.Offset - i.Position.X.Offset - 41) < 0.01) then table.insert(w, t.Text) end end end end
					rowne(#w, 1, "szansa na karcie: " .. n.id .. " " .. id) rowne(w[1], x .. "%", "prawdziwa szansa: " .. n.id .. " " .. id)
				end
				for _, d in { k, k:FindFirstChild("Sekret") } do for _, t in d:GetChildren() do
					if t.Name ~= "Szansa" then continue end
					ile += 1 setne += math.floor(tonumber((t.Text:gsub("%%", ""))) * 100 + 0.5)
					rowne(t.Position.X.Offset + B.szer(t.Text, if d == k then 3 else 4) <= 736, true, "szansa mieści się na karcie: " .. n.id .. " " .. t.Text)
				end end
				rowne(ile, ma, "tyle procentów, ile wyników: " .. n.id) rowne(setne, 10000, "procenty na karcie dają razem 100: " .. n.id)
				rowne(k:FindFirstChild("Sekret") ~= nil, sekret ~= nil, "pasek sekretnego strzału: " .. n.id)
				if sekret then rowne(k.Sekret.Nazwa.Text, Katalog.wg.SKILLE[sekret[1]].nazwa:upper(), "sekretny strzał ma nazwę przed kupnem: " .. n.id) end
				local nast = Katalog.NOTATNIKI[n.nr + 1] -- karty nie wchodzą na siebie, a lista kończy się za ostatnią
				local dol = k.Position.Y.Offset + (if sekret then k.Sekret.Position.Y.Offset + k.Sekret.Size.Y.Offset else k.Size.Y.Offset)
				if nast then rowne(L[nast.id].Position.Y.Offset, dol + 4, "następna karta zaraz pod spodem: " .. n.id) else rowne(L.CanvasSize.Y.Offset, dol, "lista kończy się za ostatnią kartą") end
			end
			zamknij() klatki(20) Interfejs.otworz("plecak", "notesy")
			for nr, n in Katalog.NOTATNIKI do
				local sekret = false for id in n.szanse do sekret = sekret or Katalog.wg.SKILLE[id].rzadkosc == "secret" end
				L.CanvasPosition = Vector2.new(0, 0) L["Kafel" .. nr].Activated:Fire()
				rowne(INF:FindFirstChild("Sekret1") ~= nil, sekret, "nazwa sekretnego strzału w plecaku: " .. n.id)
				local setne, pytajnik = 0, false
				for _, t in INF:GetChildren() do
					if t.Name:sub(1, 6) == "Sekret" then rowne(t.Position.X.Offset + B.szer(t.Text, 3) <= 320 - 8, true, "nazwa sekretnego strzału mieści się w opisie: " .. t.Text) end
					if t.Name == "Szansa" then setne += math.floor(tonumber((t.Text:gsub("%%", ""))) * 100 + 0.5) end
					pytajnik = pytajnik or ikona(t, "SkillSekret")
				end
				rowne(setne, 10000, "procenty w plecaku dają razem 100: " .. n.id) rowne(pytajnik, sekret and not mam, "złoty „?” tylko do zdobycia: " .. n.id)
			end
			zamknij() klatki(20)
		end
		-- mają go tylko sekretne; po zmianie zakładki te same kafelki są znów zwykłe
		Interfejs.otworz("plecak", "skille")
		for i = 1, #tajne + 1 do
			local s = L["Kafel" .. i]:FindFirstChild("Skarb")
			rowne(s ~= nil and s.Visible, i <= #tajne, "blask na kafelku " .. i)
		end
		rowne(INF.Dodatek.Text, "COMMON", "zwykłe kopnięcie założone") L.Kafel1.Activated:Fire() rowne(INF.Dodatek.Text, "SECRET", "klasa w opisie")
		KON.Okno.ZaklPrawo.Pressed:Fire() for i = 1, #tajne do rowne(L["Kafel" .. i].Skarb.Visible or L["Kafel" .. i].Iskry.Visible, false, "blask znika z kafelka " .. i) end
		zamknij() klatki(20)
		st.skill, st.skille, st.notesy = mialS, mialK, mialN Interfejs.stan(st, st)
	end
	-- panel admina: wszystkie skille i obrony, przeskok po krainach, kwoty do ostatnich krain
	local A = G.Admin
	KON.Admin.Panel.Pressed:Fire() rowne(A.Visible, true, "panel otwarty")
	local P, D = A.Rama.Strona_pokaz, A.Rama.Strona_daj
	local x0, x1 = 1e9, 0
	for _, k in Katalog.SKILLE do local g = P[k.id] x0, x1 = math.min(x0, g.Position.X.Offset - g.Size.X.Offset / 2), math.max(x1, g.Position.X.Offset + g.Size.X.Offset / 2) end
	rowne(x0 >= 40 and x1 <= 920, true, "skille w oknie")
		for i, a in Katalog.SKILLE do for j = i + 1, #Katalog.SKILLE do -- kafelki skilli nie zachodzą na siebie
			local p, q = P[a.id], P[Katalog.SKILLE[j].id]
			rowne(math.abs(p.Position.X.Offset - q.Position.X.Offset) >= p.Size.X.Offset or math.abs(p.Position.Y.Offset - q.Position.Y.Offset) >= p.Size.Y.Offset, true, "panel: " .. p.Name .. " obok " .. q.Name)
		end end
	local widziane = {} for _ = 1, #Katalog.STREFY do P.obronaDalej.Activated:Fire() for _, z in P:GetChildren() do if z._klasa == "ImageLabel" then local n = z:FindFirstChildOfClass("TextLabel") if n then widziane[n.Text] = true end end end end
	for _ = 1, #Katalog.STREFY do -- obrona z własnym kaflem pokazuje go, reszta rękawicę
		P.obronaDalej.Activated:Fire()
		for _, z in P:GetChildren() do
			local n = if z._klasa == "ImageLabel" then z:FindFirstChildOfClass("TextLabel") else nil
			for _, s in Katalog.STREFY do if n and n.Text == s.bramkarz:upper() then
				local a = ATLAS[({ lawina = "ObronaLawina", ronin = "ObronaRonin", wrota = "ObronaWrota", dynia = "ObronaDynia", dzwon = "ObronaDzwon" })[s.obrona] or "rekawica"]
				rowne(P.ObronaIkona.ImageRectOffset, Vector2.new(a[2], a[3]), "ikona obrony " .. s.obrona)
			end end
		end
	end
	do -- nazwa strzału i szansa zwierzaka stoją w jednym wierszu: najdłuższe nie mogą na siebie wejść
		local nazwa, szansa = 0, 0
		for _, k in Katalog.SKILLE do nazwa = math.max(nazwa, B.szer(k.nazwa:upper(), 3)) end
		for _, p in Katalog.PETY do for _, w in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do
			szansa = math.max(szansa, B.szer(Wzory.napisSzansy(Wzory.szansa(p.id, w.id, r.id)):upper() .. " · " .. Katalog.RZADKOSCI[Wzory.rzadkoscPeta(p.id, w.id, r.id)].nazwa, 3))
		end end end
		local A = G.Admin.Rama.Strona_pokaz rowne(A.Skill.Position.X.Offset + nazwa + 12 <= A.Szansa.Position.X.Offset - szansa, true, "panel: nazwa strzału i szansa obok siebie (" .. nazwa .. " + " .. szansa .. ")")
	end
	for _, s in Katalog.STREFY do rowne(widziane[s.bramkarz:upper()], true, "obrona " .. s.bramkarz) end
	local krainy = {} for _ = 1, #Katalog.STREFY + 2 do P.petKraina.Activated:Fire() P["GIVE PET"].Activated:Fire() local x = Katalog.wg.PETY[proba_.pet.id] krainy[x.strefa or x.rzadkosc] = x.id end
	for _, s in Katalog.STREFY do rowne(krainy[s.id] ~= nil, true, "zwierzak z krainy " .. s.id) end
	rowne(krainy.secret, Katalog.SEKRETNE[1].id, "za ostatnią krainą sekretne") rowne(krainy.hero, Katalog.BOHATEROWIE[1].id, "za sekretnymi bohaterowie")
	for _, x in D:GetChildren() do if x._klasa == "ImageButton" then rowne(x.Position.X.Offset + x.Size.X.Offset <= 920, true, "w oknie: " .. x.Name) end end
	local tak = st.monety D["PAW COINS1000000000000000"].Activated:Fire() rowne(proba_.monety, tak + 1e15, "miliony bilionów monet")
	do -- TAP: siła, przy której pierwszy niepokonany bramkarz jest silniejszy tylko trochę; skill mocniejszy od wszystkich bramkarzy nie pozwala jej ustawić
		local bylaS, bylK = st.sila, st.skill
		for i, z in Katalog.STREFY do
			st.sila, st.skill, proba_ = if i == 1 then 0 else Katalog.STREFY[i - 1].sila, "zwykly", nil
			D.SilaTap.Activated:Fire()
			local x = table.clone(st) x.sila = proba_.sila
			rowne(Wzory.szanseZ(x, z), "tap", "panel: siła na TAP, " .. z.id) rowne(A.Rama.Uwaga.Text, "NOW SHOOT: " .. z.bramkarz:upper(), "panel: kogo pokonać") rowne(B.szer(A.Rama.Uwaga.Text, 3) <= 540, true, "uwaga mieści się")
		end
		st.sila, st.skill, proba_ = 0, "final", nil D.SilaTap.Activated:Fire() rowne(proba_, nil, "za mocny skill: bez zmiany siły") rowne(A.Rama.Uwaga.Text, "SKILL TOO STRONG: EQUIP PLAIN KICK", "za mocny skill: co zrobić")
		st.sila, st.skill = bylaS, bylK
	end
	do -- każda wielkość i każdy wariant dają się wybrać i mieszczą się na przycisku
		local r, w = {}, {}
		for _ = 1, #Katalog.ROZMIARY do P.rozmiar.Activated:Fire() P["GIVE PET"].Activated:Fire() r[proba_.pet.rozmiar] = true rowne(B.szer(P.rozmiar.Napis.Text, 3) <= P.rozmiar.Size.X.Offset - 12, true, "napis " .. P.rozmiar.Napis.Text) end
		for _ = 1, #Katalog.WARIANTY do P.wariant.Activated:Fire() P["GIVE PET"].Activated:Fire() w[proba_.pet.wariant] = true rowne(B.szer(P.wariant.Napis.Text, 3) <= P.wariant.Size.X.Offset - 12, true, "napis " .. P.wariant.Napis.Text) end
		for _, x in Katalog.ROZMIARY do rowne(r[x.id], true, "panel: wielkość " .. x.id) end
		for _, x in Katalog.WARIANTY do rowne(w[x.id], true, "panel: wariant " .. x.id) end
	end
	KON.Admin.Panel.Pressed:Fire() rowne(A.Visible, false, "panel zamknięty")
end
-- PET INDEX: własny przycisk i okno; każdy zwierzak z gry dokładnie raz, w rzędzie swojej krainy; nieodkryty to sylwetka, sekretny „???”; kula i prezent za grupę nie liczą się do kompletu. Części noszą numer krainy, a THE TEAM przed nimi ma 0
do
	local Oferta, B = require(CR.Oferta), Interfejs.B
	local X = G.Hud.Index
	local function idz(R, nr) local t, ile = R.Lista["Naglowek" .. nr].Text:gsub("^%d+%. ", "") for _ = 1, 12 do R.Krainy["Zakl_" .. (if ile > 0 then "worlds" elseif nr == 0 then "team" else "special")].Activated:Fire() if R.Info.Nazwa.Text == t then return end end error("nie ma karty " .. t) end -- karta o tym numerze (0: THE TEAM), zakładką tak jak gracz
	local function zakladka(R) -- która świeci
		local a, w = require(CR.Atlas).zakl, {}
		for _, z in { "team", "worlds", "special", "sizes", "materials" } do if R.Krainy["Zakl_" .. z].ImageRectOffset == Vector2.new(a[2], a[3]) then table.insert(w, z) end end
		return table.concat(w, " ")
	end
	local function sygnal(n) KON[n].Index.Pressed:Fire() end
	local function zamknijI() klatki(20) KON.Index.Zamknij.Pressed:Fire() klatki(20) end
	local function naKadr(l, r) l.CanvasPosition = Vector2.new(0, l["Karta" .. r].Position.Y.Offset * l.AbsoluteSize.X / l.Size.X.Offset) end -- r: numer karty
	-- plecak ma pięć zakładek i żadnego śladu po spisie
	klatki(20) Interfejs.otworz("plecak", "skille") rowne(G.okno.Rama:FindFirstChild("Zakl_index"), nil, "plecak bez zakładki INDEX")
	for _, z in { "skille", "notesy", "buty", "bramki", "pety" } do rowne(G.okno.Rama["Zakl_" .. z].Visible, true, "zakładka " .. z) end
	KON.Okno.ZaklLewo.Pressed:Fire() rowne(PT.Visible, true, "ostatnia zakładka to zwierzaki") KON.Okno.ZaklPrawo.Pressed:Fire() zamknij()
	-- klawisz I i strzałka w dół na padzie są wolne w każdym miejscu, w którym działa przycisk
	local function klawisze(kon) local w = {} for _, a in KON[kon]:GetChildren() do for _, b in a:GetChildren() do if b._p.KeyCode then w[b._p.KeyCode] = (w[b._p.KeyCode] or 0) + 1 end end end return w end
	for _, n in { "Lobby", "Boisko" } do
		local ma = klawisze(n)
		for _, k in { "KeyCode.X", "KeyCode.DPadDown" } do rowne(ma[k], 1, n .. ": jeden " .. k) for _, inny in { "SklepRobux", "Admin", "Proba" } do rowne(klawisze(inny)[k], nil, inny .. " nie używa " .. k) end end
	end
	-- znaczek: to, co gracz ma od początku, nie jest nowe; odkrycie dolicza się, otwarcie okna gasi, wyzerowanie gry też
	ekran(667, 375, true) Interfejs.ekran("lobby") klatki(30)
	rowne(X.Visible, true, "przycisk na placu") rowne(hud.indexK.Visible, false, "na dotyku bez klawisza")
	Interfejs.otworz("index") klatki(20) KON.Index.Zamknij.Pressed:Fire() klatki(20) -- strzały zdobyte w próbach wyżej są już obejrzane
	st.odkryte, st.losoweZakaz = {}, false Interfejs.stan(st, st) rowne(X.Ile.Visible, false, "na początku bez znaczka")
	st.odkryte = { krolik = true, kaczka = true } Interfejs.stan(st, { odkryte = true }) rowne(X.Ile.Visible, true, "znaczek po odkryciu") rowne(X.Ile.Napis.Text, "2", "dwa nowe")
	Interfejs.stan(st, { monety = true }) rowne(X.Ile.Napis.Text, "2", "monety nic nie zmieniają")
	st.odkryte = {} Interfejs.stan(st, { odkryte = true }) rowne(X.Ile.Visible, false, "wyzerowana gra: bez znaczka")
	st.odkryte = { krolik = true, kaczka = true, lis = true, jelen = true, aksolotl = true, panda = true } Interfejs.stan(st, { odkryte = true }) rowne(X.Ile.Napis.Text, "6", "sześć nowych")
	-- otwieranie: przycisk z placu, okno chowa resztę ekranu, to samo naciśnięcie nie zamyka
	sygnal("Lobby")
	local R = G.Index.Rama
	local L, INF = R.Lista, R.Info
	rowne(G.Index.Visible, true, "okno otwarte") rowne(G.Hud.Visible, false, "ekran schowany") rowne(Interfejs.wOknie(), true, "gra stoi") rowne(KON.Lobby.Enabled, false, "klawisze placu wyłączone") rowne(G.AdminGuzik.Visible, false, "bez przycisku ADMIN") rowne(G.SklepGuzik.Visible, false, "bez przycisku sklepu")
	KON.Index.Zamknij.Pressed:Fire() rowne(G.Index.Visible, true, "to samo naciśnięcie nie zamyka")
	rowne(X.Ile.Visible, false, "otwarcie gasi znaczek") rowne(R.Krainy.Zakl_worlds.Nowe.Visible and R.Krainy.Zakl_special.Nowe.Visible and not R.Krainy.Zakl_team.Nowe.Visible, true, "NEW na zakładkach") rowne(L.Kafel6.Nowy.Visible, true, "NEW na zwierzaku")
	local razem, widziane, ile = #Katalog.PETY + #Katalog.SEKRETNE + #Katalog.BOHATEROWIE, {}, 0
	rowne(R.Razem.Napis.Text, "5/" .. razem, "index: ile odkrytych") rowne(L.NaglowekIle1.Text, "4/4", "index: komplet łąki")
	local grup = #Katalog.STREFY + 2 -- numer kuli; za nią stoi już tylko CLUB PET
	local klub = grup + 1
	rowne(L["Naglowek" .. klub].Text, "CLUB PET", "index: prezent za grupę na samym końcu") rowne(L["NaglowekIle" .. klub].Text, "0/1", "index: jedna karta") rowne(L["Naglowek" .. klub + 1].Text .. " " .. L["Naglowek" .. klub + 2].Text, "SIZES MATERIALS", "index: za nim dwa spisy") rowne(L:FindFirstChild("Naglowek" .. klub + 3), nil, "index: dalej nic")
	rowne(L["Naglowek" .. grup].Text, "ROYAL ORB", "index: kula") rowne(L["Naglowek" .. grup - 1].Text, "SECRET PETS", "index: sekretne") rowne(L.Naglowek0.Text, "THE TEAM", "index: bohaterowie na początku")
	-- przejście do krainy: jej nazwa u góry listy, wybrane pole, opis krainy; także po ręcznym przewinięciu
	for i = klub, 0, -1 do
		idz(R, i)
		local nazwa = if Katalog.STREFY[i] then Katalog.STREFY[i].nazwa elseif i == klub then "CLUB PET" elseif i == grup then "ROYAL ORB" elseif i == 0 then "THE TEAM" else "SECRET PETS"
		rowne(INF.Nazwa.Text, nazwa, "opis krainy " .. i) rowne(zakladka(R), if i == 0 then "team" elseif Katalog.STREFY[i] then "worlds" else "special", "świeci jedna zakładka " .. i)
		rowne(math.abs(L["Baner" .. i].AbsolutePosition.Y - L.AbsolutePosition.Y) < 4, true, "baner u góry: " .. nazwa)
		rowne(B.szer(nazwa, 4) <= 300, true, "nazwa krainy w opisie: " .. nazwa) rowne(B.szer(L["Naglowek" .. i].Text, 4) <= 420, true, "nazwa krainy w liście: " .. nazwa)
	end
	naKadr(L, 4) rowne(INF.Nazwa.Text, Katalog.STREFY[4].nazwa, "przewinięcie palcem zmienia krainę")
	-- premia za komplet: zielone +5% tylko przy krainie z kompletem, suma w rogu okna między tytułem a krzyżykiem, a w opisie obietnica albo pochwała
	do
		local proc = "+" .. Katalog.KOMPLET .. "%"
		for i = 0, klub do rowne(L["NaglowekPremia" .. i].Visible, i == 1, "premia przy nagłówku " .. i) end
		rowne(L.NaglowekPremia1.Text, proc, "ile daje komplet") rowne(R.Premia.Visible, true, "suma premii") rowne(R.Premia.Napis.Text, proc, "suma premii za jedną krainę")
		local a, k, t = R.Premia, R.Zamknij, nil
		rowne(a.AbsolutePosition.X + a.AbsoluteSize.X <= k.AbsolutePosition.X, true, "suma przed krzyżykiem")
		for _, x in R:GetChildren() do if x:FindFirstChild("Tytul") then t = x end end
		rowne(t.AbsolutePosition.X + t.AbsoluteSize.X <= a.AbsolutePosition.X, true, "suma za tytułem")
		for i, s in Katalog.STREFY do
			idz(R, i)
			local ile = 0 for _, p in Katalog.PETY do if p.strefa == s.id then ile += 1 end end
			rowne(INF.Rada1.Text, if i == 1 then "YOU FOUND THEM ALL!" else "FIND ALL " .. ile .. " TO GET", "opis premii " .. i) rowne(INF.Premia.Text, proc .. " PAWS", "premia w opisie " .. i) rowne(INF.Rada2.Text, "FOREVER!", "na zawsze " .. i)
			rowne(B.szer(INF.Rada1.Text, 3) <= 312, true, "opis premii mieści się")
			rowne(10 + B.szer(L["Naglowek" .. i].Text, 4) + 12 <= L["NaglowekPremia" .. i].Position.X.Offset - B.szer(proc, 4), true, "nazwa krainy nie wchodzi na premię: " .. s.nazwa)
		end
		for i = grup - 1, klub do idz(R, i) rowne(INF:FindFirstChild("Premia"), nil, "sekretne, kula i prezent za grupę nic nie obiecują") end
		rowne(INF.Rada1.Text, "JOIN OUR GROUP", "prezent za grupę: jak go dostać") rowne(INF.Rada2.Text, "FREE IN THE SHOP", "prezent za grupę: gdzie i za ile")
		idz(R, 4)
	end
	-- wszystkie zwierzaki
	for r = 0, klub do
		naKadr(L, r)
		local karta = L["Karta" .. r]
		local y0 = karta.Position.Y.Offset
		for _, x in L:GetChildren() do
			if x.Name:sub(1, 5) ~= "Kafel" or not x.Visible or x.Position.Y.Offset < y0 or x.Position.Y.Offset > y0 + karta.Size.Y.Offset then continue end
			rowne(x.Position.Y.Offset - 46 >= L["Podpis" .. r].Position.Y.Offset + L["Podpis" .. r].Size.Y.Offset and x.Position.Y.Offset + 46 <= y0 + karta.Size.Y.Offset, true, "kafelek w swojej karcie")
			x.Activated:Fire()
			rowne(L.Zaznaczenie.Position, x.Position, "ramka na wskazanym")
			local nazwa = INF.Nazwa.Text
			ile += 1
			if nazwa ~= "???" then rowne(widziane[nazwa], nil, "index: dwa razy " .. nazwa) widziane[nazwa] = INF.Gdzie.Text end
			for _, n in { "Nazwa", "Gdzie", "Stan" } do rowne(B.szer(INF[n].Text, 4) <= 312 or n == "Nazwa" and B.szer(INF[n].Text, 3, true) <= 312, true, "index: napis " .. INF[n].Text) end
			for _, t in INF:GetChildren() do rowne(t.Position.Y.Offset + 10 <= INF.Size.Y.Offset, true, "opis nad dolną ramą: " .. t.Name) end
			for _, d in x:GetChildren() do for _, t in d:GetChildren() do if t._klasa == "TextLabel" and d.Name ~= "Ile" then rowne(B.szer(t.Text, 3) <= 94, true, "index: liczba " .. t.Text) end end end
		end
	end
	-- karty stykają się i mają szerokość całej listy, więc tła okna nie widać; kafelki trzymają się z dala od następnego banera, a każda karta ma inny baner
	do
		local bylo = {}
		for i = 0, klub + 2 do
			local k, b = L["Karta" .. i], L["Baner" .. i]
			if i > 0 then local w = L["Karta" .. i - 1] rowne(k.Position.Y.Offset, w.Position.Y.Offset + w.Size.Y.Offset, "karty się stykają " .. i) end rowne(k.Size.X.Offset .. " " .. b.Size.X.Offset, L.Size.X.Offset .. " " .. L.Size.X.Offset, "karta na całą szerokość " .. i)
			local r = tostring(b.ImageRectOffset) rowne(bylo[r], nil, "własny baner " .. i) bylo[r] = true rowne(b.Image, require(CR.Grafiki).index_banery, "obraz banera")
		end
	end
	-- spisy wielkości i materiałów: każda pozycja oprócz zwykłej, mnożnik z Katalogu na kafelku i w opisie
	for n, lista in { Katalog.ROZMIARY, Katalog.WARIANTY } do
		local r, znalezione = klub + n, {}
		klatki(2) R.Krainy.Zakl_team.Activated:Fire() naKadr(L, r) klatki(2)
		rowne(INF.Nazwa.Text, if n == 1 then "SIZES" else "MATERIALS", "opis spisu") rowne(zakladka(R), if n == 1 then "sizes" else "materials", "zakładka spisu") R.Krainy["Zakl_" .. zakladka(R)].Activated:Fire() rowne(INF.Nazwa.Text, if n == 1 then "SIZES" else "MATERIALS", "zakładka prowadzi do spisu")
		for _, t in INF:GetChildren() do rowne(B.szer(t.Text or "", 3) <= 312, true, "spis: napis " .. tostring(t.Text)) end
		local y0 = L["Karta" .. r].Position.Y.Offset
		for _, x in L:GetChildren() do
			if x.Name:sub(1, 5) ~= "Kafel" or not x.Visible or x.Position.Y.Offset < y0 or x.Position.Y.Offset > y0 + L["Karta" .. r].Size.Y.Offset then continue end
			x.Activated:Fire()
			znalezione[INF.Nazwa.Text] = INF.Stan.Text
			rowne(B.szer(INF.Gdzie.Text, 3) <= 312 and B.szer(INF.Stan.Text, 3) <= 312, true, "spis: opis mieści się: " .. INF.Gdzie.Text)
		end
		for _, x in lista do rowne(znalezione[x.nazwa], if x.mnoznik == 1 then nil elseif x.mnoznik < 1 then "HALF OF NORMAL" else require(CR.Liczby).skrot(x.mnoznik) .. " TIMES MORE!", "spis: " .. x.id) end
	end
	rowne(ile, razem + #Oferta.PETY + 1, "index: wszystkie zwierzaki") rowne(widziane["CAPTAIN CORGI"], "FREE IN THE SHOP", "index: zwierzak klubowy ma nazwę, choć gracz go nie ma")
	for _, p in Katalog.PETY do rowne(widziane[p.nazwa:upper()], Katalog.wg.STREFY[p.strefa].nazwa, "index: kraina " .. p.id) end
	rowne(widziane["VOID AXOLOTL"], "ANY CAPSULE", "index: odkryty sekretny") rowne(widziane["ECLIPSE DRAGON"], nil, "index: nieodkryty sekretny bez nazwy") rowne(widziane["MIDNIGHT KITSUNE"], "ROYAL ORB", "index: z kuli")
	-- SKILL INDEX: karta na każdy notatnik, na kafelkach te same szanse, którymi losuje serwer; ten sam strzał liczy się raz, a PLAIN KICK i strzał ze sklepu wcale
	do
		local mial, gole = st.skille, st.gole
		st.skille, st.gole = { dzwiek = 3, klebek = 1 }, 12 Interfejs.stan(st, { skille = true })
		R.Krainy.Do_skills.Activated:Fire() klatki(3)
		rowne(R.Tablica.Tytul.Text, "SKILL INDEX", "tytuł spisu strzałów")
		local bez = 0 for _, k in Katalog.SKILLE do if k.zawsze or k.premium then bez += 1 end end
		rowne(R.Razem.Napis.Text, "2/" .. #Katalog.SKILLE - bez, "strzały: ile zdobytych") rowne(R.Premia.Visible, false, "strzały nie dają premii za komplet")
		local ilu, opisane = #Katalog.NOTATNIKI, {}
		for i, n in Katalog.NOTATNIKI do
			R.Krainy.Zakl_extra.Activated:Fire() naKadr(L, i - 1) rowne(L["Naglowek" .. i - 1].Text, i .. ". " .. n.nazwa:upper(), "karta notatnika") rowne(INF.Nazwa.Text, n.nazwa:upper(), "opis notatnika")
			rowne(INF.Szczescie.Text, "SKILL LUCK x" .. require(CR.Liczby).skrot(n.szczescie), "szczęście notatnika")
			local k, jest = L["Karta" .. i - 1], {}
			for _, x in L:GetChildren() do
				if x.Name:sub(1, 5) ~= "Kafel" or not x.Visible or x.Position.Y.Offset < k.Position.Y.Offset or x.Position.Y.Offset > k.Position.Y.Offset + k.Size.Y.Offset then continue end
				x.Activated:Fire() jest[INF.Skad.Text] = true opisane[INF.Nazwa.Text] = INF.Stan.Text
				rowne(INF.Gdzie.Text, n.nazwa:upper(), "skąd strzał") rowne(B.szer(INF.Skad.Text, 3) <= 312 and B.szer(INF.Stan.Text, 4) <= 312, true, "opis strzału mieści się")
			end
			for id, p in n.szanse do rowne(jest[tostring(p) .. "% CHANCE FROM"], true, "szansa " .. id .. " z " .. n.id) end
		end
		rowne(opisane["SONIC FRACTURE"] .. " " .. opisane["GALAXY YARN"] .. " " .. opisane["ZERO HOUR"], "FOUND! +2 FOUND! NOT FOUND YET", "stan strzałów")
		naKadr(L, ilu) rowne(L["Naglowek" .. ilu].Text .. " " .. L["NaglowekIle" .. ilu].Text .. " " .. zakladka(R), "SPECIAL SKILLS 0/2 ", "strzały spoza notatników") rowne(L:FindFirstChild("Naglowek" .. ilu + 1) and L["Naglowek" .. ilu + 1].Visible or false, false, "dalej nic")
		for i = 0, ilu do rowne(L["Baner" .. i].ImageRectOffset.Y >= 190, true, "baner notatnika " .. i) if i > 0 then local w = L["Karta" .. i - 1] rowne(L["Karta" .. i].Position.Y.Offset, w.Position.Y.Offset + w.Size.Y.Offset, "karty strzałów się stykają") end end
		for _, z in { "n1", "n2", "n3", "n4", "extra" } do R.Krainy["Zakl_" .. z].Activated:Fire() rowne(R.Krainy["Zakl_" .. z].Visible and not R.Krainy.Zakl_team.Visible, true, "zakładki notatników") for _, t in R.Krainy["Zakl_" .. z]:GetChildren() do if t._klasa == "TextLabel" then rowne(B.szer(t.Text, 3) <= 140, true, "napis na zakładce: " .. t.Text) end end end
		st.skille.czas = 1 Interfejs.stan(st, { skille = true }) rowne(R.Krainy.Zakl_n1.Nowe.Visible and not R.Krainy.Zakl_n3.Nowe.Visible, true, "NEW przy notatniku") 
		R.Krainy.Do_pets.Activated:Fire() klatki(3) rowne(R.Tablica.Tytul.Text, "PET INDEX", "powrót do zwierzaków") rowne(R.Krainy.Do_skills.Nowe.Visible, true, "NEW czeka w drugim spisie")
		KON.Index.Zmien.Pressed:Fire() rowne(R.Tablica.Tytul.Text, "SKILL INDEX", "Y na padzie") KON.Index.Zmien.Pressed:Fire() klatki(3)
		st.skille, st.gole = mial, gole Interfejs.stan(st, { skille = true })
	end
	-- odkrycie przy otwartym oknie, zakaz losowań: rząd i pole kuli znikają, po powrocie wracają
	st.odkryte.jez = true Interfejs.stan(st, { odkryte = true }) rowne(L.NaglowekIle2.Text, "1/4", "index: odświeża się po odkryciu") rowne(X.Ile.Visible, false, "oglądane na bieżąco nie zapala znaczka")
	idz(R, grup)
	st.losoweZakaz = true Interfejs.stan(st, {}) rowne(L["Naglowek" .. klub + 2].Visible or L["Baner" .. klub + 2].Visible, false, "index: bez kuli, gdzie losowania są zakazane") rowne(L["Naglowek" .. grup].Text, "CLUB PET", "prezent zostaje, bo nic nie losuje") rowne(zakladka(R), "special", "zakładka zostaje") rowne(R.Razem.Napis.Text, "6/" .. razem, "komplet bez kuli ten sam")
	for _, x in L:GetChildren() do if x.Name:sub(1, 5) == "Kafel" and x.Visible then x.Activated:Fire() rowne(INF.Gdzie.Text ~= "ROYAL ORB", true, "żadnego zwierzaka z kuli") end end
	st.losoweZakaz = false Interfejs.stan(st, {}) rowne(L["Naglowek" .. klub + 2].Visible and L["Naglowek" .. grup].Text == "ROYAL ORB", true, "kula wraca")
	-- prezent za grupę odebrany: NEW od razu, podziękowanie w opisie, a suma kompletu bez zmian
	st.odkryte.kapitan = true Interfejs.stan(st, { odkryte = true }) idz(R, klub) rowne(L["NaglowekIle" .. klub].Text, "1/1", "prezent odkryty") rowne(INF.Rada1.Text .. " " .. INF.Rada2.Text, "THANK YOU FOR JOINING US!", "podziękowanie") rowne(R.Razem.Napis.Text, "6/" .. razem, "prezent nie liczy się do kompletu")
	do local o for _, x in L:GetChildren() do if x.Name:sub(1, 5) == "Kafel" and x.Visible then x.Activated:Fire() if INF.Nazwa.Text == "CAPTAIN CORGI" then o = INF.Stan.Text .. "/" .. INF.Gdzie.Text end end end rowne(o, "FOUND!/JOINING US!", "opis prezentu, który gracz ma") end
	st.odkryte.kapitan = nil Interfejs.stan(st, { odkryte = true })
	zamknijI() rowne(G.Index.Visible, false, "zamknięte") rowne(G.Hud.Visible, true, "ekran wraca") rowne(KON.Index.Enabled, false, "klawisze okna wyłączone")
	-- nowość otwiera okno na swojej krainie, a za drugim razem już nie ma NEW
	st.odkryte.trex = true Interfejs.stan(st, { odkryte = true }) rowne(X.Ile.Napis.Text, "1", "jedna nowość")
	X.Activated:Fire() if not G.Index.Visible then sygnal("Lobby") end klatki(3) rowne(INF.Nazwa.Text, "NEON CITY", "okno otwiera się na nowości") zamknijI()
	sygnal("Lobby") klatki(3) rowne(INF.Nazwa.Text, "NEON CITY", "ta sama kraina co ostatnio") for _, x in L:GetChildren() do local n = x.Name:sub(1, 5) == "Kafel" and x:FindFirstChild("Nowy") if n then rowne(n.Visible, false, "NEW tylko raz") end end zamknijI()
	-- boisko; przejście do sceny zamyka okno od razu; panel admina i plecak nie otwierają się na nim
	Interfejs.ekran("boisko") klatki(5) rowne(X.Visible and G.Hud.Visible, true, "przycisk na boisku") sygnal("Boisko") rowne(G.Index.Visible, true, "okno z boiska") rowne(KON.Admin.Enabled, false, "panel admina czeka")
	Interfejs.ekran("scena") rowne(G.Index.Visible, false, "scena zamyka okno") rowne(KON.Index.Enabled, false, "scena wyłącza klawisze") Interfejs.ekran("lobby") klatki(20)
	Interfejs.otworz("plecak", "buty") Interfejs.otworz("index") rowne(G.Index.Visible, false, "nie na plecaku") zamknij()
	-- pad: zaznaczony pierwszy zwierzak krainy, bumpery zmieniają krainę, opis idzie za zaznaczeniem, po zamknięciu nic nie jest zaznaczone
	ekran(1280, 720, false, true) klatki(5) rowne(hud.indexK.Visible and hud.indexS.Visible and not hud.indexKT.Visible, true, "na padzie strzałka zamiast I")
	sygnal("Lobby") rowne(R.PadLB.Visible, true, "podpowiedź bumperów") rowne(R.Premia.Visible, false, "na padzie suma nie wchodzi na bumpery") rowne(INF.Wskaz.Text, "TOTAL BONUS +" .. Katalog.KOMPLET .. "%", "na padzie sumę mówi opis") KON.Index.Dalej.Pressed:Fire() KON.Index.Dalej.Pressed:Fire() rowne(INF.Nazwa.Text, Katalog.STREFY[10].nazwa, "dwie krainy dalej")
	local z = GS.SelectedObject rowne(z:IsDescendantOf(L) and z.Visible, true, "zaznaczony kafelek") z.SelectionGained:Fire() rowne(INF.Nazwa.Text, Katalog.STREFY[10].nazwa, "po skoku zostaje opis krainy") z.SelectionGained:Fire() rowne(INF:FindFirstChild("Stan") ~= nil, true, "opis idzie za padem")
	for _ = 0, klub + 2 do KON.Index.Wstecz.Pressed:Fire() end rowne(INF.Nazwa.Text, Katalog.STREFY[10].nazwa, "bumper chodzi w kółko") zamknijI() rowne(GS.SelectedObject, nil, "pad: po zamknięciu")
	-- otwieranie w kółko i zakazy na przemian nie zostawiają śmieci; kafelków jest najwyżej 25, ile by nie było zwierzaków
	local function obieg() for _, c in { "Lobby", "Boisko" } do Interfejs.ekran(c:lower()) klatki(20) sygnal(c) for i = 0, klub do idz(R, i) end L.Kafel1.Activated:Fire() idz(R, 1) zamknijI() end Interfejs.ekran("lobby") klatki(60) end
	obieg() local a = wszystko() for _ = 1, 8 do obieg() end rowne(wszystko(), a, "śmieci po otwieraniu INDEX-u")
	local n = 0 for _, x in L:GetChildren() do if x.Name:sub(1, 5) == "Kafel" then n += 1 end end rowne(n <= 25, true, "żywych kafelków: " .. n) ileInst = 0 licz(G.Index) print("instancje okna INDEX:", ileInst)
	-- układ: przycisk (z polem na palec, podpisem, klawiszem i znaczkiem) nie wchodzi na nic, co widać razem z nim, ani na gałkę i skok Robloxa; okno i pola krain mieszczą się na ekranie
	local mialM, mialD = st.monety, st.dochod
	st.monety, st.dochod, st.odkryte = 1.234e17, 1.234e17, {} Interfejs.stan(st, st) for _, p in Katalog.PETY do st.odkryte[p.id] = true end Interfejs.stan(st, st) rowne(X.Ile.Napis.Text, tostring(#Katalog.PETY), "same nowości")
	for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true }, { 1366, 768, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false } } do
		ekran(e[1], e[2], e[3], e[4])
		for _, g in { "lobby", "boisko" } do
			Interfejs.ekran(g) hud:szczescie(50, 50, 60, 6.39) hud:rada("YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!") hud:zachec(if g == "lobby" then "OPEN NOTEBOOK SHOP" else nil) klatki(60)
			local W = e[1] .. "×" .. e[2] .. " " .. g .. ": "
			local function pole(o) local p, s = o.AbsolutePosition, o.AbsoluteSize return { p.X, p.Y, p.X + s.X, p.Y + s.Y } end
			local function dodaj(l, o, nazwa) -- widoczny element razem z dziećmi; pusty napis i ramka bez obrazka się nie liczą, a napis to tylko jego litery
				if not o.Visible then return end
				local r, k = pole(o), o._klasa
				if k == "TextLabel" then
					if o.Text ~= "" then
						local s = math.min(r[3] - r[1], B.szer(o.Text, 1) * (r[4] - r[2]) / B.WIERSZ)
						local x = if o.TextXAlignment == "TextXAlignment.Left" then r[1] elseif o.TextXAlignment == "TextXAlignment.Right" then r[3] - s else (r[1] + r[3] - s) / 2
						table.insert(l, { x, r[2], x + s, r[4] - 0.2 * (r[4] - r[2]), nazwa })
					end
				elseif k ~= "Frame" then
					table.insert(l, { r[1], r[2], r[3], r[4], nazwa })
				end
				for _, d in o:GetChildren() do if d:IsA("GuiObject") and d.Name ~= "Wypelnienie" and d.Name ~= "Blask" and d.Name ~= "Cien" then dodaj(l, d, nazwa) end end
			end
			local ja, inne = {}, {}
			dodaj(ja, X, "Index")
			for _, o in G.Hud:GetChildren() do if o ~= X then dodaj(inne, o, o.Name) end end
			for _, o in { G.SklepGuzik, G.AdminGuzik } do dodaj(inne, o, o.Name) end
			-- SHOP: na placu i na boisku, na komputerze nad plecakiem, na nic nie wchodzi
			local sk, resztaS = {}, {}
			rowne(G.SklepGuzik.Visible, true, W .. "SHOP widać") dodaj(sk, G.SklepGuzik, "SHOP") rowne(#sk >= 3, true, W .. "części SHOP")
			for _, o in G.Hud:GetChildren() do dodaj(resztaS, o, o.Name) end
			dodaj(resztaS, G.AdminGuzik, "AdminGuzik")
			for _, a in sk do
				rowne(a[1] >= 0 and a[2] >= -58 and a[3] <= e[1] and a[4] <= e[2] - 58, true, W .. "SHOP na ekranie")
				for _, b in resztaS do rowne(a[1] < b[3] - 0.5 and b[1] < a[3] - 0.5 and a[2] < b[4] - 0.5 and b[2] < a[4] - 0.5, false, W .. "SHOP nachodzi na " .. b[5] .. (" (%.0f %.0f %.0f %.0f; %.0f %.0f %.0f %.0f)"):format(a[1], a[2], a[3], a[4], b[1], b[2], b[3], b[4])) end
			end
			if not e[3] then
				local s, p, x = pole(G.SklepGuzik), pole(G.Hud.Plecak), pole(X)
				rowne(s[4] <= p[2] and p[4] <= x[2] + 0.5, true, W .. "kolejno SHOP, plecak, INDEX")
				rowne((s[2] + x[4]) / 2 < (e[2] - 58) / 2, true, W .. "przyciski nad środkiem ekranu")
			end
			if e[3] then
				local m = math.min(e[1], e[2]) <= 500
				local s, g2 = if m then 70 else 120, if m then 100 else 195
				local dol = e[2] - 58
				table.insert(inne, { e[1] - (s * 1.5 - 10), dol - s - 20, e[1] - (s * 0.5 - 10), dol - 20, "skok Robloxa" })
				table.insert(inne, { 0, dol - g2, g2, dol, "gałka Robloxa" })
				local p = pole(X.Palec) rowne(p[3] - p[1] >= 44 and p[4] - p[2] >= 44, true, W .. "pole na palec")
			end
			local par = 0
			for _, a in ja do
				rowne(a[1] >= 0 and a[2] >= -58 and a[3] <= e[1] and a[4] <= e[2] - 58, true, W .. "przycisk na ekranie")
				for _, b in inne do
					par += 1
					rowne(a[1] < b[3] - 0.5 and b[1] < a[3] - 0.5 and a[2] < b[4] - 0.5 and b[2] < a[4] - 0.5, false, W .. "INDEX nachodzi na " .. b[5] .. (" (%.0f %.0f %.0f %.0f; %.0f %.0f %.0f %.0f)"):format(a[1], a[2], a[3], a[4], b[1], b[2], b[3], b[4]))
				end
			end
			rowne(par > 50, true, "sprawdzone pary")
		end
		sygnal("Boisko") klatki(2)
		local r = R.AbsolutePosition rowne(r.X >= 0 and r.X + R.AbsoluteSize.X <= e[1] and r.Y >= -58 and r.Y + R.AbsoluteSize.Y <= e[2] - 57, true, e[1] .. ": okno na ekranie")
		local bylo for _, n in { "Zakl_team", "Zakl_worlds", "Zakl_special", "Zakl_sizes", "Zakl_materials", "Do_skills" } do local p = R.Krainy[n].Palec local x = p.AbsolutePosition.X rowne(p.AbsoluteSize.X >= (if e[1] < 600 then 32 else 37) and p.AbsoluteSize.Y >= (if e[1] < 600 then 37 else 43), true, e[1] .. ": pole krainy na palec " .. p.AbsoluteSize.X .. " × " .. p.AbsoluteSize.Y) rowne(not bylo or x >= bylo - 1, true, "pola krain obok siebie") bylo = x + p.AbsoluteSize.X end
		zamknijI()
	end
	st.monety, st.dochod, st.odkryte = mialM, mialD, nil Interfejs.stan(st, st) ekran(1280, 720, false) Interfejs.ekran("lobby")
end
-- KOMPLET KRAINY: pokaz po odkryciu ostatniego zwierzaka. Rusza dopiero po scenie i po napisie o nowym zwierzaku, sam po sobie sprząta, przerwany na początku zagra jeszcze raz, a na żadnym ekranie nie wchodzi na przyciski
do
	local B, komplet = Interfejs.B, Interfejs.komplet
	local wg = {} for _, p in Katalog.PETY do wg[p.strefa] = wg[p.strefa] or {} table.insert(wg[p.strefa], p.id) end
	local function pokazO() return G:FindFirstChild("Komplet") end
	local graly = {} komplet.dzwiek = function(i, ile) table.insert(graly, i .. "/" .. ile) end
	local function czysto() Interfejs.ekran("boisko") hud:krzycz("", nil, 0) while komplet.teraz or komplet.czeka[1] do klatki(30) end klatki(30) graly = {} end
	ekran(1280, 720, false) klatki(10)
	st.odkryte = {} Interfejs.stan(st, st) table.clear(komplet.czeka) czysto()
	local L1 = wg[Katalog.STREFY[1].id]
	for i = 1, #L1 - 1 do st.odkryte[L1[i]] = true end Interfejs.stan(st, { odkryte = true }) klatki(60) rowne(pokazO(), nil, "przed kompletem nic")
	local przed = wszystko()
	-- strzał, scena kapsuły, napis o zwierzaku: pokaz czeka
	st.odkryte[L1[#L1]] = true Interfejs.stan(st, { odkryte = true })
	for _ = 1, 90 do czas(1 / 60) Interfejs.klatka(T, 1 / 60, true) end rowne(pokazO(), nil, "nie przed sceną")
	Interfejs.ekran("scena") klatki(120) rowne(pokazO(), nil, "nie w scenie")
	Interfejs.ekran("boisko") hud:krzycz("+120 PAWS / SEC", nil, 1.8) klatki(100) rowne(pokazO(), nil, "nie na napisie") klatki(40)
	local O = pokazO() rowne(O ~= nil, true, "pokaz rusza sam") rowne(O.Gorny.Text, Katalog.STREFY[1].nazwa, "najpierw nazwa krainy") rowne(O.Premia.UIScale.Scale, 0, "kwota jeszcze ukryta")
	klatki(70) rowne(table.concat(graly, " "), "1/4 2/4 3/4 4/4", "kafelki grają po kolei") for i = 1, 4 do rowne(math.abs(O.Rzad["Zwierzak" .. i].UIScale.Scale - 1) < 0.12, true, "kafelek " .. i .. " stoi") end
	klatki(45) rowne(O.Gorny.Text, "ALL PETS FOUND!", "komplet") rowne(O.Premia.Text, "+" .. Katalog.KOMPLET .. "% PAWS", "ile daje") rowne(O.Premia.UIScale.Scale > 0.5, true, "kwota widoczna") rowne(graly[#graly], "5/4", "fanfara")
	hud:strzalka(Vector3.new(0, 3, 0), T, Vector3.new(0, 0, 9)) rowne(hud.cel.Visible, false, "strzałka nie wchodzi na pokaz")
	hud:krzycz("MAX LUCK!", nil, 0.5) rowne(hud.krzykT.AbsolutePosition.Y >= O.Dolny.AbsolutePosition.Y + 0.6 * O.Dolny.AbsoluteSize.Y, true, "napis z gry staje pod pokazem")
	klatki(110) rowne(O.Dolny.Text, "FOREVER!", "przy pierwszej krainie bez sumy")
	klatki(120) rowne(pokazO(), nil, "pokaz znika") rowne(G:FindFirstChild("KompletMonety"), nil, "monety znikają") rowne(hud.nizej, nil, "napisy wracają na miejsce") rowne(#graly, 5, "nic nie zagrało drugi raz")
	hud:krzycz("MAX LUCK!", nil, 0.1) rowne(hud.krzykT.Position.Y.Scale, 0.30, "napis na swoim miejscu") klatki(20)
	rowne(wszystko() - przed <= 1, true, "śmieci po pokazie: " .. wszystko() - przed) -- jedna skala na napisie zarobku zostaje na stałe
	Interfejs.stan(st, { odkryte = true }) Interfejs.stan(st, st) klatki(90) rowne(pokazO(), nil, "ten sam komplet nie gra drugi raz")
	-- dwie krainy naraz: dwa pokazy, w drugim suma; otwarte okno na początku: jeszcze raz, pod koniec: już nie
	for i = 2, 3 do for _, id in wg[Katalog.STREFY[i].id] do st.odkryte[id] = true end end graly = {} Interfejs.stan(st, { odkryte = true })
	klatki(50) rowne(pokazO().Gorny.Text, Katalog.STREFY[2].nazwa, "druga kraina") Interfejs.otworz("index") klatki(2) rowne(pokazO(), nil, "okno chowa pokaz") klatki(20) KON.Index.Zamknij.Pressed:Fire()
	klatki(40) rowne(pokazO().Gorny.Text, Katalog.STREFY[2].nazwa, "przerwany gra od nowa") klatki(130) rowne(graly[#graly], "5/4", "doszedł do kwoty") klatki(60) rowne(pokazO().Dolny.Text, "TOTAL +" .. 2 * Katalog.KOMPLET .. "%", "suma dwóch krain")
	Interfejs.otworz("index") klatki(25) KON.Index.Zamknij.Pressed:Fire() klatki(40) rowne(pokazO().Gorny.Text, Katalog.STREFY[3].nazwa, "obejrzany nie wraca, gra następny") klatki(200) rowne(pokazO().Dolny.Text, "TOTAL +" .. 3 * Katalog.KOMPLET .. "%", "suma trzech") czysto()
	-- wczytana gra i wyzerowanie: bez pokazów
	st.odkryte = {} Interfejs.stan(st, st) klatki(90) rowne(pokazO(), nil, "wyzerowana gra: bez pokazu") rowne(#komplet.czeka, 0, "nic nie czeka")
	-- układ: każda kraina na każdym ekranie, na placu i na boisku
	local pary = 0
	for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true }, { 1366, 1024, true }, { 1366, 768, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false } } do
		ekran(e[1], e[2], e[3], e[4])
		for _, g in { "lobby", "boisko" } do
			Interfejs.ekran(g) hud:szczescie(50, 50, 60, 6.39) hud:rada("YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!") klatki(60)
			for i, s in Katalog.STREFY do
				if i > 1 and i < #Katalog.STREFY - 1 then continue end -- czwórka i dwie ostatnie piątki z najdłuższymi nazwami
				local W = e[1] .. "×" .. e[2] .. " " .. g .. " " .. s.nazwa .. ": "
				local pety = {} for _, p in Katalog.PETY do if p.strefa == s.id then table.insert(pety, p) end end
				komplet:dodaj({ nazwa = s.nazwa, pety = pety, nr = i }, 55) klatki(25)
				local O = pokazO()
				if g == "lobby" and e[3] and e[2] < 500 then -- telefon na placu: za nisko, pokaz czeka na boisko
					rowne(O, nil, W .. "telefon czeka na boisko") table.clear(komplet.czeka)
					continue
				end
				rowne(O ~= nil, true, W .. "pokaz")
				local function sprawdz(kiedy)
					local moje = {}
					local function pole(o, szer) local p, r = o.AbsolutePosition, o.AbsoluteSize local x = if szer then p.X + (r.X - szer) / 2 else p.X return { x, p.Y + (if szer then 0.2 * r.Y else 0), x + (szer or r.X), p.Y + (if szer then 0.75 else 1) * r.Y } end
					for _, n in { "Gorny", "Premia", "Dolny" } do
						local o = O[n]
						if o.UIScale.Scale > 0.5 then
							local szer = B.szer(o.Text, 1) * o.AbsoluteSize.Y / B.WIERSZ
							table.insert(moje, pole(o, szer)) rowne(o.Size.Y.Offset >= 3 * B.WIERSZ - 0.01, true, W .. "napis za mały: " .. o.Text)
						end
					end
					for q = 1, #pety do table.insert(moje, pole(O.Rzad["Zwierzak" .. q]:FindFirstChildOfClass("ImageLabel"))) end
					for a, m in moje do
						rowne(m[1] >= 0 and m[3] <= e[1] and m[2] >= -58 and m[4] <= e[2] - 58, true, W .. kiedy .. "na ekranie")
						for b = a + 1, #moje do local n = moje[b] rowne(m[1] < n[3] - 4 and n[1] < m[3] - 4 and m[2] < n[4] - 4 and n[2] < m[4] - 4, false, W .. kiedy .. "części pokazu na sobie " .. a .. "," .. b) end
						for _, o in { G.Hud.Monety, G.Hud.Plecak, G.Hud.Index, G.Hud.Sila, G.Hud.Dom, G.Hud.Ruletka, G.Hud.Strzal, G.Hud.Pasek, G.Hud.Szczescie, G.SklepGuzik, G.AdminGuzik } do
							if not o.Visible then continue end
							local n = pole(o) pary += 1
							rowne(m[1] < n[3] - 1 and n[1] < m[3] - 1 and m[2] < n[4] - 1 and n[2] < m[4] - 1, false, W .. kiedy .. "pokaz na " .. o.Name .. (" (%.0f %.0f %.0f %.0f; %.0f %.0f %.0f %.0f)"):format(m[1], m[2], m[3], m[4], n[1], n[2], n[3], n[4]))
						end
					end
				end
				klatki(60) sprawdz("na początku ") klatki(100) sprawdz("z kwotą ") klatki(70) sprawdz("z sumą ") rowne(O.Dolny.Text, "TOTAL +55%", W .. "suma")
				while komplet.teraz do klatki(10) end
			end
		end
	end
	rowne(pary > 500, true, "sprawdzone pary") print("pokaz kompletu: sprawdzone pary", pary)
	st.odkryte = nil Interfejs.stan(st, st) ekran(1280, 720, false) Interfejs.ekran("lobby")
end
-- BOHATEROWIE filmu: INDEX, plecak, karta wyniku, licznik po golu, panel
do
--@plik narzedzia/podglad/ekran_bohater_test.luau
end
-- GOAL REWARDS: okno z nagrodami za gole
do
--@plik narzedzia/podglad/ekran_nagrody_test.luau
end
-- MUZYKA: nuta w prawym górnym rogu
do
--@plik narzedzia/podglad/ekran_nuta_test.luau
end
print("TEST OK")
