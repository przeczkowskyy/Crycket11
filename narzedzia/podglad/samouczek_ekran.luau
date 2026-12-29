---------------------------------------------------------------- druga połowa samouczek_test.luau: dymek, pierścień ze strzałką i SKIP na każdym ekranie, we wszystkich sytuacjach, razem ze wszystkim, co wtedy widać
local B, hud, proba, KON = Interfejs.B, Interfejs.hud, Interfejs.proba, Interfejs.B.konteksty
local G, SW = nil, nil
od(1)
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end, admin = { proba = function() return true end, stan = function() return st end } })
G, SW = PG.Crycket11, PG.Swiat
local EKRANY = { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 932, 430, true }, { 1024, 768, true }, { 1366, 768, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false } }
-- sytuacja: nazwa, krok zapisu, gdzie, co ustawić
local function boisko(u, ma) x.tryb, x.nr, x.p, x.u, x.ma = "boisko", 1, V3(0, 0, -100), u or 0, ma ~= false end
local SYTUACJE = {
	{ "1 powitanie", 1, function() end },
	{ "2 trening", 2, function() x.tryb = "trening" end },
	{ "2 próba", 2, function() x.tryb, x.kolo = "trening", true end },
	{ "2 przerwał", 2, function() st.sila = 19 end },
	{ "2 za słaby", 2, function() boisko(0, false) end },
	{ "3 do piłki", 3, function() end },
	{ "3 na boisku", 3, function() boisko(0, false) end },
	{ "4 bieg", 4, function() boisko(0.1) end },
	{ "4 strzał", 4, function() boisko(0.5) end },
	{ "4 czeka", 4, function() boisko(0.5) x.czeka = true end, true },
	{ "5 dom", 5, function() boisko(0, false) end },
	{ "5 do zagrody", 5, function() end },
	{ "5 przy zagrodzie", 5, function() x.p = ZAGRODA + V3(0, 0, -5) end, true }, -- true: tu nic nie rośnie, bo gracz nie ma nic do zrobienia
	{ "6 drugi gol", 6, function() end },
	{ "6 z piłką", 6, function() boisko(0.1) end },
	{ "6 strzał", 6, function() boisko(1) end },
	{ "7 prezent", 7, function() boisko(0, false) end },
	{ "7 do bramek", 7, function() end },
	{ "7 przy sklepie", 7, function() x.p = SKLEPY.bramki end },
	{ "8 do butów", 8, function() end },
	{ "9 do notatników", 9, function() end },
	{ "9 zbiera", 9, function() st.monety = 400 end },
	{ "9 weź", 9, function() st.notesy = { "notes1" } end },
	{ "9 otwórz", 9, function() st.notesy, x.niesie = { "notes1" }, true end },
	{ "10 plecak", 10, function() end },
	{ "10 na boisku", 10, function() boisko(0, false) end },
	{ "11 zwierzaki", 11, function() end },
	{ "12 załóż", 12, function() st.skill = "zwykly" end },
	{ "12 co daje", 12, function() end, true },
	{ "12 z piłką", 12, function() boisko(0.1) end },
	{ "ruletka", 4, function() boisko(0.1) s:zdarzenie("strata") end },
	{ "tap", 0, function() boisko(0.6) st.sila = 2600 x.nr = 2 end },
	{ "notatnik", 0, function() st.monety = 1200 end },
	{ "skill daje", 0, function() st.dochod = 300 st.skille, st.skill = { klebek = 1 }, "klebek" s:zdarzenie("skill", "klebek") end },
	{ "skill daje, najdłuższy", 0, function() st.dochod = 300 st.skille, st.skill = { sen = 1 }, "sen" s:zdarzenie("skill", "sen") end },
	{ "skill zobacz", 0, function() st.dochod = 300 st.skille, st.skill, st.poznane.skill = { klebek = 1 }, "klebek", true s:zdarzenie("skill", "klebek") end },
	{ "skill załóż", 0, function() st.dochod = 300 st.skille, st.skill = { klebek = 1 }, "zwykly" s:zdarzenie("skill", "klebek") end },
	{ "dwa takie same", 0, function() st.dochod, st.zagroda = 300, { { uid = 1, id = "krolik", wariant = "zwykly", rozmiar = "normal", dochod = 2 }, { uid = 2, id = "krolik", wariant = "zwykly", rozmiar = "normal", dochod = 2 } } end },
	{ "spis", 0, function() st.odkryte = { a = true, b = true, c = true } end },
	{ "spis na boisku", 0, function() st.odkryte = { a = true, b = true, c = true } boisko(0, false) end },
	{ "następny strzał", 0, function() st.gole = S.gole nagrody(NAST - 1) end }, -- Red Thread: na placu świeci licznik następnej nagrody (Bohater.luau)
	{ "następny bohater", 0, function() st.gole = S.gole nagrody(NAST) end },
	{ "nagroda na boisku", 0, function() st.gole = S.gole nagrody(NAST - 1) boisko(0, false) end },
	{ "cztery sloty", 0, function() st.odkryte, st.notesy = { a = true, b = true, c = true }, { "notes1", "notes1", "notes1" } end }, -- na małym telefonie nie zmieszczą się obok dymka, więc stoi nad nimi
	-- licznik darmowego 2X LUCK za grupę stoi pod monetami (Hud: Premia), na placu i na boisku; ustępuje strzałce, która pokazuje INDEX
	{ "2X LUCK, notatnik", 0, function() st.monety, st.premiaDo = 1200, 1790 end },
	{ "2X LUCK, tap", 0, function() boisko(0.6) st.sila, st.premiaDo = 2600, 1790 x.nr = 2 end },
	{ "2X LUCK, spis", 0, function() st.odkryte, st.premiaDo = { a = true, b = true, c = true }, 1790 end },
	{ "2X LUCK, spis na boisku", 0, function() st.odkryte, st.premiaDo = { a = true, b = true, c = true }, 1790 boisko(0, false) end },
	{ "2X LUCK, nagroda", 0, function() st.gole = S.gole nagrody(NAST - 1) st.premiaDo = 1790 end },
}
workspace.GetServerTimeNow = function() return 0 end
local function pole(o) local p, r = o.AbsolutePosition, o.AbsoluteSize return { p.X, p.Y, p.X + r.X, p.Y + r.Y } end
local function widac(o) while o and o._klasa ~= "ScreenGui" do if o.Visible == false then return false end o = o.Parent end return o ~= nil end
local function dodaj(l, o, nazwa, omijaj) -- widoczny element razem z dziećmi; pusty napis i ramka bez obrazka się nie liczą, a napis to tylko jego litery
	if not o.Visible or o == omijaj then return end
	local r, k = pole(o), o._klasa
	if k == "TextLabel" then
		if o.Text ~= "" then
			local sz = math.min(r[3] - r[1], B.szer(o.Text, 1) * (r[4] - r[2]) / B.WIERSZ)
			local lewy = if o.TextXAlignment == "TextXAlignment.Left" then r[1] elseif o.TextXAlignment == "TextXAlignment.Right" then r[3] - sz else (r[1] + r[3] - sz) / 2
			table.insert(l, { lewy, r[2] + 0.15 * (r[4] - r[2]), lewy + sz, r[4] - 0.3 * (r[4] - r[2]), nazwa })
		end
	elseif k ~= "Frame" or o.BackgroundTransparency < 1 then
		if o.Name ~= "Palec" then table.insert(l, { r[1], r[2], r[3], r[4], nazwa }) end
	end
	for _, d in o:GetChildren() do if d:IsA("GuiObject") and d.Name ~= "Wypelnienie" and d.Name ~= "Blask" and d.Name ~= "Cien" then dodaj(l, d, nazwa, omijaj) end end
end
local function nachodza(a, b, luz) return a[1] < b[3] - luz and b[1] < a[3] - luz and a[2] < b[4] - luz and b[2] < a[4] - luz end
local function naKole(a, o) -- przycisk strzału jest okrągły: rogi jego pola są puste, a na samej obręczy nic nie ma
	local b = pole(o)
	local sx, sy, r = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2, (b[3] - b[1]) / 2 * 0.86
	local dx, dy = math.clamp(sx, a[1], a[3]) - sx, math.clamp(sy, a[2], a[4]) - sy
	return dx * dx + dy * dy < r * r
end
local function prostokat(w) return ("%.0f %.0f %.0f %.0f"):format(w[1], w[2], w[3], w[4]) end
local zle, par = {}, 0
local function blad(t) if not zle[t] then zle[t] = true print("ŹLE", t) end end
kamera.CFrame, kamera.FieldOfView = CFrame.lookAt(V3(0, 12, 24), V3(0, 4.2, 0)), 50 -- za kotkiem, tak jak w grze (Kamera.luau)
local function koloProby(co) -- prawdziwe koło z podpisem wyskakuje wokół kotka → jego pole na ekranie i średnica
	proba:zeruj()
	proba.wprawa = 0
	proba:start(T + 0.81)
	for i = 1, 600 do
		if co then hud:przewodnik(co) end
		czas(1 / 60)
		proba:gdzie(V3(0.8, 2.6, -0.6), V3(1.6, 0.9, -1.2), 0.9)
		Interfejs.klatka(T, 1 / 60)
		if proba.k and proba.k.widac and proba:teraz() > 0.2 then break end
	end
	spr(widac(proba.o), "koło próby się pojawia")
	local rog, d = proba.swiat.AbsolutePosition, proba.d
	local p = { rog.X + proba.x - d / 2, rog.Y + proba.y - d / 2, rog.X + proba.x + d / 2, rog.Y + proba.y + d / 2 }
	proba:stop()
	return p, d
end
for _, e in EKRANY do
	ekran(e[1], e[2], e[3], e[4])
	local bezDymka
	local W0 = e[1] .. "×" .. e[2] .. (if e[4] then " pad" else "") .. ", "
	local robloxa = {} -- przycisk skoku i gałka, które Roblox rysuje sam
	if e[3] then
		local m = math.min(e[1], e[2]) <= 500
		local sk, ga, dol = if m then 70 else 120, if m then 100 else 195, e[2] - 58
		table.insert(robloxa, { e[1] - (sk * 1.5 - 10), dol - sk - 20, e[1] - (sk * 0.5 - 10), dol - 20, "skok Robloxa" })
		table.insert(robloxa, { 0, dol - ga, ga, dol, "gałka Robloxa" })
	end
	for _, q in SYTUACJE do
		local W = W0 .. q[1] .. ": "
		od(math.max(1, q[2]))
		if q[2] == 0 then st.samouczek, st.sila = 0, 100 st.gole = 4 end
		if q[2] >= 6 then st.poznane.zagroda = true end
		x.dotyk, x.pad = e[3], e[4] == true
		q[3]()
		if q[2] == 0 then for _ = 1, 130 do krok() if w.t1 then break end end else krok() end
		spr(w.t1 ~= nil, W .. "coś mówi")
		local gdzie = if x.nr > 0 then "boisko" else "lobby"
		hud:zaznacz(if x.tryb == "trening" then 1 else nil)
		Interfejs.stan(st, st)
		Interfejs.ekran("") Interfejs.ekran(gdzie)
		if gdzie == "boisko" then hud:szczescie(1 + 2 * x.u, Katalog.STREFY[x.nr].maks, 1, 1) hud:ruletka(0, 0, false) end
		hud:rada("YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!") hud:zachec(nil)
		for _, mocno in if w.kropka and not q[4] then { false, true } else { false } do -- zdania „na później” nigdy nie rosną
			w.mocno = mocno
			for _ = 1, 45 do hud:przewodnik(w) klatki(1) end
			local d = hud.dymek
			rowne(d.o.Visible, true, W .. "dymek widać")
			rowne(d.w[1].n.Text, w.t1, W .. "pierwszy wiersz") rowne(d.w[2].n.Text, w.t2 or "", W .. "drugi wiersz: nic nie zostaje po poprzednim zdaniu") rowne(d.w[1].n.MaxVisibleGraphemes, -1, W .. "wypisało się całe")
			rowne(hud.radaT.Visible, false, W .. "zwykła rada ustąpiła")
			rowne(hud.premiaO.Visible, (st.premiaDo or 0) > 0 and w.swieci ~= "index" and w.swieci ~= "nagrody", W .. "licznik 2X LUCK")
			-- licznik następnej nagrody: nie ma go w pierwszych krokach, a w treningu nie łapie palca
			rowne(G.Bohater.Visible, gdzie == "lobby" and not w.prosto and not (e[3] and w.swieci == "index"), W .. "licznik następnej nagrody")
			rowne(G.Bohater.Palec.Visible, G.Bohater.Visible and x.tryb ~= "trening", W .. "licznik pod palcem")
			local ja, ring, inne = {}, {}, {}
			dodaj(ja, d.o, "dymek")
			if w.swieci then
				rowne(widac(d.ring), true, W .. "pierścień widać") dodaj(ring, d.ring, "pierścień")
				rowne(d.ring.Parent, MIEJSCA[w.swieci][1](hud), W .. "świeci właściwy element")
			else rowne(d.ring.Parent, nil, W .. "nic nie świeci") end
			local cel, nad = w.swieci and MIEJSCA[w.swieci][1](hud), {} -- nad: elementy rysowane nad pierścieniem (stoją wyżej niż przycisk, na którym świeci), więc nic im nie zasłoni
			local cz = if cel and (cel == hud.sloty[1].b or cel == hud.sloty[2].b) then hud.slotyO else cel
			local czesci = G.Hud:GetChildren()
			for i, o in czesci do
				if o ~= d.o then dodaj(inne, o, o.Name, d.ring) end
				if cz and (o.ZIndex > cz.ZIndex or o.ZIndex == cz.ZIndex and i > table.find(czesci, cz)) then nad[o.Name] = true end
			end
			for _, n in { "SklepGuzik", "AdminGuzik", "Bohater" } do local o = G:FindFirstChild(n) if o then dodaj(inne, o, n, d.ring) end end
			for _, r in robloxa do table.insert(inne, r) end
			spr(#ja >= 3 and #inne >= 5, W .. "jest co porównywać")
			for _, a in ja do
				if a[1] < 0 or a[2] < -58 or a[3] > e[1] or a[4] > e[2] - 58 then blad(W .. "dymek poza ekranem " .. prostokat(a)) end
				for _, b in inne do par += 1 if nachodza(a, b, 0.5) then blad(W .. "dymek wchodzi na " .. b[5] .. " (" .. prostokat(a) .. "; " .. prostokat(b) .. ")") end end
			end
			for _, a in ring do
				for _, b in inne do -- pierścień niczego nie zasłania palcom (nie łapie ich), więc wolno mu wejść na pole gałki i skoku Robloxa oraz na przycisk właściciela gry
					if b[5] == cz.Name or nad[b[5]] or b[5]:find("Robloxa") or b[5] == "AdminGuzik" then continue end
					par += 1
					if nachodza(a, b, 4) and not (b[5] == "Strzal" and not naKole(a, hud.strzalO)) then blad(W .. (if mocno then "duży " else "") .. "pierścień wchodzi na " .. b[5] .. " (" .. prostokat(a) .. "; " .. prostokat(b) .. ")") end
				end
				for _, b in ja do par += 1 if nachodza(a, b, 0.5) then blad(W .. (if mocno then "duży " else "") .. "pierścień wchodzi na dymek (" .. prostokat(a) .. "; " .. prostokat(b) .. ")") end end
			end
			-- SKIP: pole na palec całe na ekranie i na niczym innym, co się naciska
			if w.pomin then
				local p = pole(d.guz.Palec)
				if e[3] then spr(p[3] - p[1] >= 44 and p[4] - p[2] >= 44, W .. "SKIP na palec: " .. prostokat(p)) end
				for _, o in { hud.strzalO, hud.obrotO, hud.domO, hud.sloty[1].b } do
					if not widac(o) then continue end
					local b = pole(o:FindFirstChild("Palec") or o) par += 1
					if nachodza(p, b, 0.5) then blad(W .. "SKIP wchodzi na " .. o.Name .. " (" .. prostokat(p) .. "; " .. prostokat(b) .. ")") end
				end
				for _, b in robloxa do if nachodza(p, b, 0.5) then blad(W .. "SKIP wchodzi na: " .. b[5]) end end
			end
			rowne(d.guz.Visible, w.pomin == true, W .. "SKIP") rowne(KON.Samouczek.Enabled, w.pomin == true, W .. "klawisz SKIP")
		end
		-- to, co staje na środku ekranu: łapki kotka, koło próby, duże napisy i zielony przycisk przy sklepie
		local d, ja = hud.dymek, {}
		dodaj(ja, d.o, "dymek")
		local function wolne(b, co) for _, a in ja do par += 1 if nachodza(a, b, 0.5) then blad(W .. "dymek wchodzi na " .. co .. " (" .. prostokat(a) .. "; " .. prostokat(b) .. ")") end end end
		local lapki = kamera:WorldToViewportPoint(V3(0, 0, 1)).Y - 58
		local obok = e[3] and hud.niski and gdzie == "lobby"
		local ciasno = obok and hud.para == nil -- dużo slotów: dymek stoi nad nimi, a zielony przycisk go zastępuje
		if #st.notesy == 0 then rowne(hud.para ~= nil, obok, W .. "dymek obok slotu") end
		if not ciasno and pole(d.o)[2] < lapki - 1 then blad(W .. ("dymek zasłania kotka: od %.0f, łapki do %.0f"):format(pole(d.o)[2], lapki)) end
		if x.tryb == "trening" then
			local p, sr = koloProby(w)
			wolne(p, "koło próby")
			hud:przewodnik({})
			bezDymka = bezDymka or select(2, koloProby())
			if sr < bezDymka - 0.5 then blad(W .. ("dymek zmniejsza koło próby z %.0f na %.0f"):format(bezDymka, sr)) end
			for _ = 1, 45 do hud:przewodnik(w) klatki(1) end
		end
		for _, t in if gdzie == "lobby" then { "LEVEL 2!", "YOU CAN BEAT DESERT ARENA!", "NOT ENOUGH PAWS!" } else { "MEADOW PITCH", "STOLEN! LUCK LOST!", "BALL LOOSE!", "NEED 5975 MORE POWER!" } do
			hud:krzycz(t) klatki(20)
			local l = {}
			dodaj(l, hud.krzykT, t)
			spr(#l == 1, W .. "duży napis widać") wolne(l[1], t)
			hud.krzykT.Visible = false
		end
		if gdzie == "lobby" then
			hud:zachec("OPEN NOTEBOOK SHOP") klatki(20)
			rowne(widac(hud.zacheta), true, W .. "zielony przycisk widać") spr(hud.zacheta.ZIndex > d.o.ZIndex, "zielony przycisk łapie palec przed polem SKIP")
			if widac(d.o) then wolne(pole(hud.zacheta), "zielony przycisk") elseif not ciasno then blad(W .. "zielony przycisk chowa dymek") end
			local z = pole(hud.zacheta)
			for _, o in { hud.silaO, hud.monetyO, hud.sloty[1].b } do if nachodza(z, pole(o), 0.5) then blad(W .. "zielony przycisk wchodzi na " .. o.Name .. " (" .. prostokat(z) .. "; " .. prostokat(pole(o)) .. ")") end end
			hud:zachec(nil)
		end
		hud:przewodnik({}) hud:zaznacz(nil)
	end
end
print("sprawdzone pary na ekranach: " .. par)
if next(zle) then error("dymek albo pierścień stoi na czymś ważnym: patrz wiersze ŹLE") end
