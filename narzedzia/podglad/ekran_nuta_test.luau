-- Test nuty, czyli przycisku muzyki (Interfejs/Nuta.luau). Wkleja go ekran_test.luau na końcu: używa st, rowne, G, KON, hud, wszystko, ileInst.
local B, N = Interfejs.B, G.Hud.Nuta
local K = Enum.KeyCode

-- dwa stany: zwykła i przekreślona; przełączanie niczego nie dokłada
rowne(N.Gra.Visible and not N.Cisza.Visible, true, "zanim przyjdzie stan gracza: włączona")
hud:muzyka(false) klatki(30) rowne(N.Cisza.Visible and not N.Gra.Visible, true, "wyłączona: przekreślona")
hud:muzyka(true) klatki(30) rowne(N.Gra.Visible and not N.Cisza.Visible, true, "włączona")
do
	local a = wszystko()
	for i = 1, 40 do hud:muzyka(i % 2 == 0) klatki(2) end
	rowne(wszystko(), a, "śmieci po przełączaniu")
	for _, n in { "Gra", "Cisza" } do
		local ile, barwy, zajete = 0, {}, {}
		for _, p in N[n]:GetChildren() do
			ile += 1
			barwy[p.BackgroundColor3] = true
			local x, y, w, h = p.Position.X.Scale * 14, p.Position.Y.Scale * 14, p.Size.X.Scale * 14, p.Size.Y.Scale * 14
			for _, v in { x, y, w, h } do rowne(math.abs(v - math.floor(v + 0.5)) < 1e-9, true, "piksel w kratce") end
			for i = 0, w * h - 1 do
				local k = math.floor(x + i % w + 0.5) .. "," .. math.floor(y + i // w + 0.5)
				rowne(zajete[k], nil, "dwa razy ten sam piksel " .. k) zajete[k] = true
			end
		end
		rowne(ile > 10 and ile <= 70, true, "ramek w rysunku: " .. ile)
		local b = 0 for _ in barwy do b += 1 end rowne(b, if n == "Gra" then 3 else 4, "barw w rysunku " .. n)
	end
end

-- klawisz M, strzałka w prawo na padzie i pole na palec: na placu i na boisku, a w scenie, w oknie i w notatniku nie działają; nikt inny tych klawiszy nie używa
do
	local ile = 0
	for nazwa, x in { Lobby = hud.nuta, Boisko = hud.nuta2 } do
		x:Connect(function() ile += 1 end)
		local a, ma = KON[nazwa].Muzyka, {}
		for _, w in a:GetChildren() do if w.KeyCode then ma[w.KeyCode] = true else ma.palec = w.UIButton == N.Palec end end
		rowne(ma[K.M] and ma[K.DPadRight] and ma.palec, true, nazwa .. ": klawisz, pad i palec")
		a.Pressed:Fire()
	end
	rowne(ile, 2, "naciśnięcie dochodzi do gry")
	for nazwa, kon in KON do
		for _, a in kon:GetChildren() do
			for _, w in a:GetChildren() do rowne((w.KeyCode == K.M or w.KeyCode == K.DPadRight) and a.Name ~= "Muzyka", false, "ten sam klawisz ma " .. nazwa .. "." .. a.Name) end
		end
	end
	for _, e in { "scena", "notatnik", "" } do
		Interfejs.ekran(e) klatki(3)
		rowne(G.Hud.Visible or KON.Lobby.Enabled or KON.Boisko.Enabled, false, "ekran „" .. e .. "”: bez nuty i bez klawisza")
	end
	Interfejs.ekran("lobby") klatki(3) rowne(KON.Lobby.Enabled and G.Hud.Visible, true, "na placu znów jest")
	Interfejs.otworz("plecak", "skille") klatki(3) rowne(G.Hud.Visible or KON.Lobby.Enabled, false, "pod oknem nie ma nuty") klatki(20) KON.Okno.Zamknij.Pressed:Fire() klatki(20)
end

-- na żadnym ekranie nie wchodzi na nic, co może być widoczne naraz; pole na palec ma co najmniej 44 punkty i całe jest na ekranie, a piksel rysunku to cała liczba punktów
do
	local mialPremie, mialKule, mialMonety, mialDochod = st.premiaDo or 0, st.kule or 0, st.monety, st.dochod
	local czasSerwera = workspace.GetServerTimeNow
	workspace.GetServerTimeNow = function() return T end
	local pary = 0
	local function pole(o) local p, s = o.AbsolutePosition, o.AbsoluteSize return { p.X, p.Y, p.X + s.X, p.Y + s.Y, o.Name } end
	local function dodaj(l, o) -- co naprawdę widać: litery, obrazki, przyciski z polem na palec i wypełnione ramki; nie sam pusty kontener
		if not o:IsA("GuiObject") or not o.Visible then return end
		local k = o._klasa
		if k == "TextLabel" then
			if o.Text ~= "" then
				local r = pole(o)
				local s = math.min(r[3] - r[1], B.szer(o.Text, 1) * (r[4] - r[2]) / B.WIERSZ)
				local x = if o.TextXAlignment == "TextXAlignment.Left" then r[1] elseif o.TextXAlignment == "TextXAlignment.Right" then r[3] - s else (r[1] + r[3] - s) / 2
				table.insert(l, { x, r[2], x + s, r[4], "napis " .. o.Text })
			end
		elseif k ~= "Frame" or o.BackgroundTransparency < 1 then table.insert(l, pole(o)) end
		for _, d in o:GetChildren() do dodaj(l, d) end
	end
	for _, e in { { 667, 375, true }, { 568, 320, true }, { 740, 360, true }, { 844, 390, true }, { 932, 430, true }, { 1024, 768, true }, { 1366, 1024, true }, { 1366, 768, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false }, { 2560, 1440, false } } do
		ekran(e[1], e[2], e[3], e[4])
		for _, g in { "lobby", "boisko" } do
			for _, dymek in { false, true } do
				st.premiaDo, st.kule, st.monety, st.dochod = T + 1790, 12, 1.234e17, 1.234e17
				Interfejs.stan(st, st) Interfejs.ekran(g)
				hud:szczescie(50, 50, 60, 6.39) hud:rada("YOUR PEN IS FULL. SELL A PET OR BUY A SLOT!") hud:zachec(if g == "lobby" then "OPEN NOTEBOOK SHOP" else nil)
				if dymek then
					hud:przewodnik({ t1 = "RUN WITH THE BALL!", t2 = "THE LONGER YOU RUN, THE MORE LUCK.", kropka = 4, pomin = true, swieci = if g == "boisko" then "szczescie" else "index", mocno = true })
				else
					hud:przewodnik({}) hud:krzycz("BAG FULL! WEAKEST PET SOLD FOR 123.4Qa", B.ZLOTO, 9)
				end
				klatki(60)
				local W = e[1] .. "×" .. e[2] .. " " .. g .. (if dymek then " z dymkiem: " else ": ")
				rowne(N.Visible, true, W .. "nuta jest")
				local r, p = pole(N), pole(N.Palec)
				local pix = (r[3] - r[1]) / 14
				rowne(math.abs(pix - math.floor(pix + 0.5)) < 1e-6 and pix > 1.99 and pix < 3.01, true, W .. "piksel rysunku " .. pix)
				rowne(math.abs(r[1] - math.floor(r[1] + 0.5)) < 1e-4 and math.abs(r[2] - math.floor(r[2] + 0.5)) < 1e-4, true, W .. ("rysunek stoi na całych punktach, jest %.4f, %.4f"):format(r[1], r[2]))
				rowne(p[3] - p[1] >= 44 and p[4] - p[2] >= 44, true, W .. "pole na palec " .. p[3] - p[1])
				rowne(p[1] >= 0 and p[3] <= e[1] and p[2] >= -58 and r[2] >= -56, true, W .. "pole na palec na ekranie")
				rowne(N.Klawisz.Visible, not e[3], W .. "podpis klawisza")
				if not e[3] then rowne(N.Klawisz.Strzalka.Visible, e[4] == true, W .. "strzałka tylko na padzie") end
				local ja, inne = {}, {}
				dodaj(ja, N)
				for _, o in G.Hud:GetChildren() do if o ~= N then dodaj(inne, o) end end
				for _, o in G:GetChildren() do if o ~= G.Hud then dodaj(inne, o) end end
				table.insert(inne, { 0, -58, 240, 0, "ikony Robloxa" })
				for _, a in ja do
					for _, b in inne do
						pary += 1
						if a[1] < b[3] - 0.5 and b[1] < a[3] - 0.5 and a[2] < b[4] - 0.5 and b[2] < a[4] - 0.5 then error(W .. "nuta nachodzi na " .. b[5] .. (" (%.0f %.0f %.0f %.0f; %.0f %.0f %.0f %.0f)"):format(a[1], a[2], a[3], a[4], b[1], b[2], b[3], b[4])) end
					end
				end
				-- SKIP stoi w tym samym rogu w scenach: kto w niego stuka, gdy scena się skończy, nie trafia w nutę
				local s = pole(G.Scena.Pomin)
				rowne(p[4] + 10 <= s[2], true, W .. ("pole nuty kończy się w %.0f, SKIP zaczyna w %.0f"):format(p[4], s[2]))
				hud:krzycz("", nil, 0) hud:przewodnik({}) klatki(2)
			end
		end
	end
	rowne(pary > 20000, true, "sprawdzone pary") print("nuta: sprawdzone pary", pary)
	workspace.GetServerTimeNow = czasSerwera
	st.premiaDo, st.kule, st.monety, st.dochod = 0, mialKule, mialMonety, mialDochod Interfejs.stan(st, st) st.premiaDo = mialPremie
	ekran(1280, 720, false) Interfejs.ekran("lobby") hud:zachec(nil)
end
