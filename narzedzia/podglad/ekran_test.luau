local st = { monety = 300, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = { bramka02 = true }, bramka = "bramka02", notesy = { "notes1", "notes1", "notes2" }, skille = { klebek = 1 }, skill = nil, zagroda = {}, plecak = {}, miejsca = 5, dochod = 0 }
for i = 1, 100 do table.insert(if i <= 5 then st.zagroda else st.plecak, { uid = "u" .. i, id = "krolik", wariant = "zwykly", rozmiar = "normal", dochod = 200 - i }) end
local dziennik, odp = {}, true
local proba_ -- o co ostatnio poprosił panel admina
Interfejs.start({ akcja = function(...) table.insert(dziennik, table.concat({ ... }, " ")) if odp then return true, {} end return false, "Not enough coins" end, trzymaj = function(id) table.insert(dziennik, "trzymaj " .. id) end, slot = function(i) table.insert(dziennik, "slot " .. i) end,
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
Interfejs.otworz("plecak", "skille") rowne(kafli(), 2, "zdobyty skill i zwykłe kopnięcie") rowne(L:FindFirstChild("Pusto"), nil, "bez zachęty, gdy jest skill")
L.Kafel2.Activated:Fire() rowne(INF.Nazwa.Text, "PLAIN KICK", "zwykłe na końcu")
L.Kafel1.Activated:Fire() INF.Guzik.Activated:Fire() rowne(ost(), "zaloz skille klebek", "EQUIP skilla")
st.skill = "klebek" Interfejs.stan(st, { skill = "klebek" }) rowne(INF.Guzik.Activated ~= nil, true, "") local ile = #dziennik INF.Guzik.Activated:Fire() rowne(#dziennik, ile, "EQUIPPED nic nie robi")
-- notatniki: jeden kafelek z ×2, HOLD zamyka okno
Interfejs.otworz("plecak", "notesy") -- otwarte już: nic
KON.Okno.ZaklPrawo.Pressed:Fire() rowne(kafli(), 2, "dwa rodzaje notatników")
rowne(INF.Nazwa.Text .. " " .. INF.Nazwa2.Text .. " " .. INF.Ile.Text, "SCHOOL NOTEBOOK x2", "liczba") klatki(20) INF.Guzik.Activated:Fire() rowne(ost(), "trzymaj notes1", "HOLD") rowne(G.okno.Visible, false, "HOLD zamyka")
-- sam zwykły strzał: jeden kafelek i zachęta zależna od tego, czy notatnik już jest; nowy skill od razu dochodzi
local ma, mial = st.skille, st.notesy
klatki(20) st.skille, st.skill = {}, "zwykly" Interfejs.stan(st, { skille = true }) Interfejs.otworz("plecak", "skille") rowne(kafli(), 1, "sam zwykły strzał") rowne(L.Pusto.Text .. " " .. L.Pusto2.Text, "OPEN YOUR NOTEBOOK TO GET A NEW SKILL!", "zachęta z notatnikiem")
st.notesy = {} Interfejs.stan(st, { notesy = true }) rowne(L.Pusto.Text .. " " .. L.Pusto2.Text, "BUY A NOTEBOOK TO GET A NEW SKILL!", "zachęta bez notatnika")
st.skille = { klebek = 1, smok = 1, dzwiek = 3 } Interfejs.stan(st, { skille = true }) rowne(kafli(), 4, "trzy zdobyte i zwykły") rowne(L:FindFirstChild("Pusto"), nil, "zachęta znika") rowne(INF.Nazwa.Text, "PLAIN KICK", "opis założonego")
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
-- zwierzaki: wybór, do zagrody, sprzedaż, przewijanie, ulepszenie
KON.Okno.ZaklPrawo.Pressed:Fire() KON.Okno.ZaklPrawo.Pressed:Fire()
rowne(L:FindFirstChild("Pusto"), nil, "bez pustego") rowne(INF.Zagroda.Text, "IN PEN 5/5", "zagroda")
L.Kafel7.Activated:Fire() INF.Guzik.Activated:Fire() rowne(ost(), "zagroda wstaw u7", "TO PEN") INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj u7", "SELL")
INF.Najlepsze.Activated:Fire() rowne(ost(), "zagroda najlepsze", "BEST")
INF.Powieksz.Activated:Fire() rowne(ost(), "zagroda powieksz", "+1 SLOT")
st.miejsca, st.monety = 6, 50 Interfejs.stan(st, { miejsca = 6, monety = 50 }) rowne(INF.Zagroda.Text, "IN PEN 5/6", "po ulepszeniu")
ile = #dziennik INF.Powieksz.Activated:Fire() rowne(#dziennik, ile, "za mało monet") rowne(G.okno.Rama.Uwaga.Text, "YOU NEED 700 MORE PAWS", "uwaga")
st.miejsca = 20 Interfejs.stan(st, { miejsca = 20 }) ile = #dziennik INF.Powieksz.Activated:Fire() rowne(#dziennik, ile, "MAX nic nie robi")
odp = false INF.Najlepsze.Activated:Fire() rowne(G.okno.Rama.Uwaga.Text, "NOT ENOUGH COINS", "odmowa") odp = true
local sk = L.AbsoluteSize.X / L.Size.X.Offset
for _, r in { 3, 11, 18, 2, 0 } do -- przewijanie: w kadrze zawsze właściwe zwierzaki
	L.CanvasPosition = Vector2.new(0, r * 96 * sk)
	local w = {}
	for _, x in L:GetChildren() do if x.Name:sub(1, 5) == "Kafel" and x.Visible then w[math.floor((x.Position.Y.Offset - 2) / 96) * 5 + math.floor((x.Position.X.Offset - 2) / 104) + 1] = x end end
	for i = r * 5 + 1, math.min(100, r * 5 + 10) do rowne(w[i] ~= nil, true, "kafelek " .. i) w[i].Activated:Fire() INF.Guzik.Activated:Fire() rowne(ost():match("u%d+"), "u" .. i, "zwierzak " .. i) end
end
local ileInst = 0 local function licz(o) for _, d in o._dz do ileInst += 1 licz(d) end end licz(L) print("instancje listy przy 100 zwierzakach:", ileInst)
table.remove(st.plecak, 1) Interfejs.stan(st, { plecak = true }) zamknij()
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
	-- MYTHIC: obręcz z koroną, piłka w otworze zostaje na miejscu, własny kafelek i rama
	local function obraz(n) return n.ImageRectOffset == Vector2.new(ATLAS.Slot4[2], ATLAS.Slot4[3]) and n.Image == require(CR.Grafiki)[ATLAS.Slot4[1]] end
	local S = G.Hud.Strzal
	local function srodek() return S.Size.Y.Offset / 2 - hud.strzalI.Position.Y.Offset end -- od dołu przycisku do środka obrazu
	local mialS, mialK = st.skill, st.skille
	st.skille = {} for _, k in Katalog.SKILLE do if k.nr <= Katalog.wg.SKILLE.lew.nr then st.skille[k.id] = 1 end end
	st.skill = "feniks" Interfejs.stan(st, { skill = true }) local y = srodek() rowne(obraz(S), false, "legendarny bez korony")
	st.skill = "lew" Interfejs.stan(st, { skill = true }) rowne(obraz(S), true, "MYTHIC z koroną") rowne(srodek(), y, "otwór obręczy w tym samym miejscu")
	klatki(20) Interfejs.otworz("plecak", "skille") rowne(kafli(), Katalog.wg.SKILLE.lew.nr, "wszystkie skille do lwa") rowne(INF.Nazwa.Text .. " " .. INF.Dodatek.Text, "SUPERNOVA LION MYTHIC", "najmocniejszy pierwszy")
	rowne(L.Kafel1.ImageRectOffset, Vector2.new(ATLAS.kafelM[2], ATLAS.kafelM[3]), "kafelek MYTHIC") rowne(L.Kafel2.ImageRectOffset, Vector2.new(ATLAS.kafel[2], ATLAS.kafel[3]), "zwykły kafelek")
	st.skill, st.skille = mialS, mialK Interfejs.stan(st, { skill = true, skille = true }) rowne(L.Kafel1.ImageRectOffset, Vector2.new(ATLAS.kafel[2], ATLAS.kafel[3]), "kafelek wraca do zwykłego") zamknij()
	pokaz:kapsula("wynik", { id = "tygrys", wariant = "zwykly", rozmiar = "normal", dochod = 1.5e10, szansa = Wzory.szansa("tygrys", "zwykly", "normal") })
	rowne(G.Szansa.Tablica.ImageRectOffset, Vector2.new(ATLAS.tablM_100x18[2], ATLAS.tablM_100x18[3]), "rama MYTHIC") klatki(10)
	pokaz:kapsula("wynik", { id = "krab", wariant = "zwykly", rozmiar = "normal", dochod = 1, szansa = 2 }) rowne(G.Szansa.Tablica.ImageRectOffset, Vector2.new(ATLAS.tablR_100x18[2], ATLAS.tablR_100x18[3]), "zwykła rama") local c = G.Szansa.Tablica.Tlo.BackgroundColor3 klatki(20) rowne(G.Szansa.Tablica.Tlo.BackgroundColor3, c, "zwykłe tło stoi") pokaz:kapsula("koniec")
	-- EMERALD, RUBY, trzy największe wielkości, DIVINE i SECRET: obrazki, napisy i liczby w plecaku
	do
		for _, n in { "Slot5", "Slot6", "kafelD", "kafelS", "tablD_100x18", "tablD_124x24", "tablS_100x18", "tablS_124x24" } do jest(n) end
		for i, w in Katalog.WARIANTY do if i > 1 then jest("war_" .. w.id) end end
		for i, r in Katalog.ROZMIARY do if i > Katalog.wg.ROZMIARY.normal.nr then jest(r.id .. "_m") end end
		for _, p in Katalog.PETY do jest(p.id .. "_g") end
		rowne(ATLAS.Slot5[5], ATLAS.Slot4[5], "obręcz DIVINE tej samej wysokości") rowne(ATLAS.Slot6[5], ATLAS.Slot4[5], "obręcz SECRET tej samej wysokości")
		local mialZ, mialP, mialM, mialT = st.zagroda, st.plecak, st.miejsca, st.monety
		st.miejsca, st.monety, st.zagroda, st.plecak = 5, 1e18, {}, {}
		local krolewski = { id = "panda", nazwa = "Goalie Panda", rzadkosc = "secret", procent = 0.5, razy = 10, kula = true } -- zwierzak z kuli za Robux: bez strefy i „1 in N”, a SELL działa dopiero po drugim stuknięciu
		local stary = Katalog.wg.PETY.panda
		Katalog.wg.PETY.panda = krolewski
		local lista, tla, nr = { { id = "panda", wariant = "zwykly", rozmiar = "normal", kula = true } }, {}, 0
		for _, w in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do table.insert(lista, { id = "tygrys", wariant = w.id, rozmiar = r.id }) end end
		for _, p in lista do
			nr += 1
			local x = { uid = "n" .. nr, id = p.id, wariant = p.wariant, rozmiar = p.rozmiar, dochod = if p.kula then 5 else Wzory.dochod(p.id, p.wariant, p.rozmiar) }
			st.plecak = { x } klatki(20) Interfejs.stan(st, st) Interfejs.otworz("plecak", "pety") L.Kafel1.Activated:Fire()
			local co = p.id .. " " .. p.wariant .. " " .. p.rozmiar
			local klasa = if p.kula then 8 else Wzory.klasa(p.id, p.wariant, p.rozmiar)
			local tlo = ATLAS[({ [6] = "kafelM", [7] = "kafelD", [8] = "kafelS" })[klasa] or "kafel"]
			tla[klasa] = true
			rowne(L.Kafel1.ImageRectOffset, Vector2.new(tlo[2], tlo[3]), "kafelek klasy " .. klasa .. ": " .. co)
			rowne(INF:FindFirstChild("Sprzedaj") ~= nil, true, "SELL: " .. co)
			if p.kula then
				local bylo = ost() INF.Sprzedaj.Activated:Fire() rowne(ost(), bylo, "zwierzak z kuli: pierwsze SELL tylko pyta")
				INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj n" .. nr, "zwierzak z kuli: drugie SELL sprzedaje")
			end
			-- napisy opisu nie wychodzą z pola ani na kafelek
			for _, t in INF:GetChildren() do
				if t._klasa == "TextLabel" and t.Position.X.Offset > 0 and t.Name ~= "Zagroda" then
					local px = t.TextSize / 10.24
					local szer = B.szer(t.Text, px * 9 / 8, t.Name == "Nazwa")
					local lewy = t.Position.X.Offset - t.AnchorPoint.X * szer
					rowne(lewy >= (if t.Position.Y.Offset > 70 then 112 else 0) and lewy + szer <= 320, true, "mieści się w opisie: " .. t.Text .. " (" .. co .. ")")
				elseif t.Name == "Sprzedaj" then
					t = t.Cena rowne(t.Position.X.Offset + B.szer(t.Text, 3) <= 264 - 4, true, "cena sprzedaży: " .. t.Text .. " (" .. co .. ")")
				end
			end
			zamknij()
		end
		for _, k in { 6, 7, 8 } do rowne(tla[k], true, "wypróbowana klasa " .. k) end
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
	st.monety = 6e11 Interfejs.stan(st, { monety = st.monety }) Interfejs.otworz("notatniki") rowne(GS.SelectedObject._p.Parent.Name, "notes4", "notatniki: najdroższy, na który stać") zamknij()
	st.but = "but18" Interfejs.stan(st, { but = true }) Interfejs.otworz("plecak", "buty") rowne(L.CanvasPosition.Y > 0, true, "plecak przewija do założonych butów") rowne(G.okno.Rama.Lista.Zaznaczenie.Visible, true, "zaznaczone") zamknij()
	st.buty, st.but, st.monety = table.unpack(mial, 1, 3) Interfejs.stan(st, st) ekran(1280, 720, false)
	-- trzy ostatnie krainy i sekretne strzały: kafle, godła na plansze starcia, „???” ze złotym „?” przed zdobyciem i najcenniejszy kafelek w plecaku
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
				local napis, zdradza, pytajnik
				for _, t in k:GetChildren() do
					if t._klasa == "TextLabel" and t.Text:sub(-1) == "%" then
						rowne(t.Position.X.Offset + B.szer(t.Text, 3) <= 748, true, "szansa na karcie: " .. n.id .. " " .. t.Text)
						if t.Text:sub(1, 3) == "???" then napis = t.Text end
					end
					if sekret then
						zdradza = zdradza or ikona(t, Skille.A[sekret[1]].ikona .. "_m")
						pytajnik = pytajnik or ikona(t, "SkillSekret_m")
					end
				end
				rowne(napis, if sekret and not mam then "??? " .. sekret[2] .. "%" else nil, "sekret na karcie: " .. n.id)
				if sekret then rowne(zdradza, mam, "ikona sekretnego strzału dopiero po zdobyciu: " .. n.id) rowne(pytajnik, not mam, "złoty „?” do zdobycia: " .. n.id) end
			end
			zamknij() klatki(20) Interfejs.otworz("plecak", "notesy")
			for nr, n in Katalog.NOTATNIKI do
				local sekret = false for id in n.szanse do sekret = sekret or Katalog.wg.SKILLE[id].rzadkosc == "secret" end
				L.CanvasPosition = Vector2.new(0, 0) L["Kafel" .. nr].Activated:Fire()
				rowne(INF:FindFirstChild("Tajny") ~= nil, sekret and not mam, "??? w plecaku: " .. n.id)
				for _, t in INF:GetChildren() do if t.Name == "Tajny" then rowne(t.Position.X.Offset + B.szer(t.Text, 3) <= 320 - 8, true, "??? mieści się w opisie") end end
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
				local a = ATLAS[({ lawina = "ObronaLawina", ronin = "ObronaRonin", wrota = "ObronaWrota" })[s.obrona] or "rekawica"]
				rowne(P.ObronaIkona.ImageRectOffset, Vector2.new(a[2], a[3]), "ikona obrony " .. s.obrona)
			end end
		end
	end
	do -- nazwa strzału i szansa zwierzaka stoją w jednym wierszu: najdłuższe nie mogą na siebie wejść
		local nazwa, szansa = 0, 0
		for _, k in Katalog.SKILLE do nazwa = math.max(nazwa, B.szer(k.nazwa:upper(), 3)) end
		for _, p in Katalog.PETY do for _, w in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do
			local kl = Wzory.klasa(p.id, w.id, r.id)
			for _, x in Katalog.RZADKOSCI do if x.nr == kl then szansa = math.max(szansa, B.szer(Wzory.napisSzansy(Wzory.szansa(p.id, w.id, r.id)):upper() .. " · " .. x.nazwa, 3)) end end
		end end end
		rowne(372 + nazwa + 12 <= 918 - szansa, true, "panel: nazwa strzału i szansa obok siebie (" .. nazwa .. " + " .. szansa .. ")")
	end
	for _, s in Katalog.STREFY do rowne(widziane[s.bramkarz:upper()], true, "obrona " .. s.bramkarz) end
	local krainy = {} for _ = 1, #Katalog.STREFY + 1 do P.petKraina.Activated:Fire() P["GIVE PET"].Activated:Fire() krainy[Katalog.wg.PETY[proba_.pet.id].strefa or "sekretne"] = proba_.pet.id end
	for _, s in Katalog.STREFY do rowne(krainy[s.id] ~= nil, true, "zwierzak z krainy " .. s.id) end
	rowne(krainy.sekretne, Katalog.SEKRETNE[1].id, "za ostatnią krainą sekretne")
	for _, x in D:GetChildren() do if x._klasa == "ImageButton" then rowne(x.Position.X.Offset + x.Size.X.Offset <= 920, true, "w oknie: " .. x.Name) end end
	local tak = st.monety D["PAW COINS1000000000000000"].Activated:Fire() rowne(proba_.monety, tak + 1e15, "miliony bilionów monet")
	do -- każda wielkość i każdy wariant dają się wybrać i mieszczą się na przycisku
		local r, w = {}, {}
		for _ = 1, #Katalog.ROZMIARY do P.rozmiar.Activated:Fire() P["GIVE PET"].Activated:Fire() r[proba_.pet.rozmiar] = true rowne(B.szer(P.rozmiar.Napis.Text, 3) <= P.rozmiar.Size.X.Offset - 12, true, "napis " .. P.rozmiar.Napis.Text) end
		for _ = 1, #Katalog.WARIANTY do P.wariant.Activated:Fire() P["GIVE PET"].Activated:Fire() w[proba_.pet.wariant] = true rowne(B.szer(P.wariant.Napis.Text, 3) <= P.wariant.Size.X.Offset - 12, true, "napis " .. P.wariant.Napis.Text) end
		for _, x in Katalog.ROZMIARY do rowne(r[x.id], true, "panel: wielkość " .. x.id) end
		for _, x in Katalog.WARIANTY do rowne(w[x.id], true, "panel: wariant " .. x.id) end
	end
	KON.Admin.Panel.Pressed:Fire() rowne(A.Visible, false, "panel zamknięty")
end
-- INDEX: każdy zwierzak z gry dokładnie raz, w rzędzie swojej krainy; nieodkryty to sylwetka, sekretny „???”; kula nie liczy się do kompletu
do
	local Oferta, B = require(CR.Oferta), Interfejs.B
	ekran(667, 375, true) Interfejs.ekran("lobby") klatki(30)
	st.odkryte, st.losoweZakaz = { krolik = true, kaczka = true, lis = true, jelen = true, aksolotl = true, panda = true }, false
	Interfejs.stan(st, st) Interfejs.otworz("plecak", "index")
	local razem, widziane, ile = #Katalog.PETY + #Katalog.SEKRETNE, {}, 0
	rowne(INF.Razem.Text, "5/" .. razem, "index: ile odkrytych") rowne(L.NaglowekIle1.Text, "4/4", "index: komplet łąki") rowne(L.Naglowek11.Text, "ROYAL ORB", "index: kula")
	local sk = L.AbsoluteSize.X / L.Size.X.Offset
	for r = 0, 11 do
		L.CanvasPosition = Vector2.new(0, r * 126 * sk)
		for _, x in L:GetChildren() do
			if x.Name:sub(1, 5) ~= "Kafel" or not x.Visible or math.floor(x.Position.Y.Offset / 126) ~= r then continue end
			x.Activated:Fire()
			local nazwa = INF.Nazwa.Text
			ile += 1
			if nazwa ~= "???" then rowne(widziane[nazwa], nil, "index: dwa razy " .. nazwa) widziane[nazwa] = INF.Gdzie.Text end
			for _, n in { "Nazwa", "Gdzie", "Stan" } do rowne(B.szer(INF[n].Text, 4) <= 312 or n == "Nazwa" and B.szer(INF[n].Text, 3, true) <= 312, true, "index: napis " .. INF[n].Text) end
			for _, d in x:GetChildren() do for _, t in d:GetChildren() do if t.ClassName == "TextLabel" then rowne(B.szer(t.Text, 3) <= 94, true, "index: liczba " .. t.Text) end end end
		end
	end
	rowne(ile, razem + #Oferta.PETY, "index: wszystkie zwierzaki")
	for _, p in Katalog.PETY do rowne(widziane[p.nazwa:upper()], Katalog.wg.STREFY[p.strefa].nazwa, "index: kraina " .. p.id) end
	rowne(widziane["VOID AXOLOTL"], "ANY CAPSULE", "index: odkryty sekretny") rowne(widziane["ECLIPSE DRAGON"], nil, "index: nieodkryty sekretny bez nazwy") rowne(widziane["MIDNIGHT KITSUNE"], "ROYAL ORB", "index: z kuli")
	st.odkryte.jez = true Interfejs.stan(st, { odkryte = true }) rowne(L.NaglowekIle2.Text, "1/4", "index: odświeża się po odkryciu")
	st.losoweZakaz = true Interfejs.stan(st, st) rowne(L:FindFirstChild("Naglowek11"), nil, "index: bez kuli, gdzie losowania są zakazane") st.losoweZakaz = false
	KON.Okno.ZaklPrawo.Pressed:Fire() rowne(G.okno.Rama.Tablica.Tytul.Text, "MY BAG", "index: tytuł wraca") rowne(L:FindFirstChild("Naglowek1"), nil, "index: nagłówki znikają")
	KON.Okno.ZaklLewo.Pressed:Fire() zamknij() Interfejs.otworz("buty") rowne(L:FindFirstChild("Naglowek1"), nil, "index: nagłówki nie zostają w sklepie") zamknij()
end
print("TEST OK")
