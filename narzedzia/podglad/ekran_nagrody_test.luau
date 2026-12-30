-- Testy okna GOAL REWARDS (Interfejs/Nagrody.luau). Wkleja je ekran_test.luau: używa st, rowne, licz/wszystko, G, KON, GS, hud, INT, CR.
local function idz(R, nr) local t, ile = R.Lista["Naglowek" .. nr].Text:gsub("^%d+%. ", "") for _ = 1, 12 do R.Krainy["Zakl_" .. (if ile > 0 then "worlds" elseif nr == 0 then "team" else "special")].Activated:Fire() if R.Info.Nazwa.Text == t then return end end error("nie ma karty " .. t) end -- karta o tym numerze (0: THE TEAM), zakładką tak jak gracz
local B, Kafle, Liczby = Interfejs.B, require(INT.Kafle), require(CR.Liczby)
local NAG = Katalog.NAGRODY
local przed = { zagroda = st.zagroda, plecak = st.plecak, dochod = st.dochod, odkryte = st.odkryte or false, gole = st.gole or false, skille = st.skille }
local function gracz(gole, ilu, lista) -- ma już tyle pierwszych nagród z listy
	st.gole, st.zagroda, st.plecak, st.odkryte, st.skille = gole, {}, {}, {}, table.clone(przed.skille)
	for i = 1, ilu do
		local x = (lista or NAG)[i]
		if x.bohater then
			table.insert(st.plecak, { uid = "n" .. i, id = x.id, wariant = "zwykly", rozmiar = "normal", dochod = 24 })
			st.odkryte[x.id] = true
		else
			st.skille[x.id] = 1
		end
	end
	Interfejs.stan(st, st)
end
local function pole(o, tekst) -- miejsce na ekranie; napis to tylko jego litery
	local p, s = o.AbsolutePosition, o.AbsoluteSize
	if not tekst then return { p.X, p.Y, p.X + s.X, p.Y + s.Y } end
	local w = math.min(s.X, B.szer(o.Text:gsub("<[^>]+>", ""), 1, o.FontFace == B.FONTB) * s.Y / B.WIERSZ)
	local x = if o.TextXAlignment == "TextXAlignment.Left" then p.X elseif o.TextXAlignment == "TextXAlignment.Right" then p.X + s.X - w else p.X + (s.X - w) / 2
	return { x, p.Y + 0.28 * s.Y, x + w, p.Y + 0.74 * s.Y } -- wielkie litery stoją na środku pola i mają 0,4 jego wysokości (Baza.WIERSZ)
end
local function rozlaczne(l, kto) for i, a in l do for j = i + 1, #l do local b = l[j] rowne(a[1] < b[3] - 0.5 and b[1] < a[3] - 0.5 and a[2] < b[4] - 0.5 and b[2] < a[4] - 0.5, false, kto .. ": " .. a[5] .. " na " .. b[5]) end end end
local function karta(R, kto) -- opis wybranej nagrody: każda część w karcie i żadna na drugiej
	local k, l = pole(R.Karta), {}
	for _, o in R.Info:GetChildren() do
		local m = pole(o, o._klasa == "TextLabel")
		m[5] = if o._klasa == "TextLabel" then "„" .. o.Text .. "”" else o.Name
		rowne(m[1] >= k[1] + 2 and m[3] <= k[3] - 1 and m[2] >= k[2] and m[4] <= k[4], true, kto .. ": w karcie: " .. m[5] .. (" (%.0f–%.0f z %.0f–%.0f)"):format(m[1], m[3], k[1], k[3]))
		if o.Name ~= "Licznik" then table.insert(l, m) end -- ten stoi na pasku
	end
	rozlaczne(l, kto)
end
local function otworz() klatki(20) G.Bohater.Palec.Activated:Fire() klatki(3) return G.Nagrody.Rama end
local function zamknij() klatki(20) KON.Nagrody.Zamknij.Pressed:Fire() klatki(20) end

-- wejście: licznik na placu; okno chowa resztę ekranu, a gra stoi
ekran(667, 375, true) Interfejs.ekran("lobby") gracz(12, 1)
local R = otworz()
rowne(G.Nagrody.Visible and Interfejs.wOknie(), true, "stuknięcie w licznik otwiera okno") rowne(G.Hud.Visible, false, "ekran schowany") rowne(G.Bohater.Visible, false, "licznik też") rowne(G.AdminGuzik.Visible, false, "bez przycisku ADMIN")
Interfejs.otworz("index") rowne(G.Index == nil or not G.Index.Visible, true, "drugie okno nie wchodzi na pierwsze")
rowne(R.Gole.Napis.Text, "12", "ile goli") rowne(R.Info.Nazwa.Text, "RED THREAD", "na początku następna") zamknij() rowne(G.Nagrody.Visible or Interfejs.wOknie(), false, "zamknięte")
otworz() klatki(20) G.Nagrody.Tlo.Activated:Fire() rowne(G.Nagrody.Visible, false, "stuknięcie obok zamyka")
do -- przycisk ✕ i jego pole na palec działają przez powiązanie, tak jak klawisze
	local palce = {}
	for _, w in KON.Nagrody.Zamknij:GetChildren() do if w.UIButton then palce[w.UIButton] = true end end
	rowne(palce[R.Zamknij], true, "✕ zamyka") if R.Zamknij:FindFirstChild("Palec") then rowne(palce[R.Zamknij.Palec], true, "pole na palec ✕ też") end
end
otworz() KON.Nagrody.Zamknij.Pressed:Fire() rowne(G.Nagrody.Visible, true, "to samo naciśnięcie nie otwiera i nie zamyka") zamknij()
otworz() Interfejs.ekran("scena") rowne(G.Nagrody.Visible, false, "scena zamyka okno od razu") Interfejs.ekran("lobby") klatki(20)
-- z INDEX-u: przycisk w opisie THE TEAM
Interfejs.otworz("index") klatki(3) idz(G.Index.Rama, 0) klatki(3)
do
	local info, g = G.Index.Rama.Info, G.Index.Rama.Info.Nagrody
	local a, b = pole(info), pole(g)
	rowne(b[1] >= a[1] and b[3] <= a[3] and b[4] <= a[4] and b[2] >= a[2], true, "przycisk w opisie THE TEAM")
	for _, o in info:GetChildren() do if o._klasa == "TextLabel" then local m = pole(o, true) m[5], b[5] = o.Text, "GOAL REWARDS" rozlaczne({ m, b }, "opis THE TEAM") end end
	g.Activated:Fire() klatki(3)
	rowne(G.Index.Visible, false, "INDEX się zamyka") rowne(G.Nagrody.Visible, true, "otwiera się okno nagród") zamknij()
end
klatki(20) Interfejs.otworz("index") klatki(3) idz(G.Index.Rama, 1) klatki(3) rowne(G.Index.Rama.Info:FindFirstChild("Nagrody"), nil, "przy krainie nie ma tego przycisku") klatki(20) KON.Index.Zamknij.Pressed:Fire() klatki(20)

-- treść: na każdym etapie widać, co zdobyte, co następne i ile brakuje; kto ma wszystko, nie ma już licznika, ale okno działa
local function stan(gole, ilu) -- → tor
	gracz(gole, ilu) klatki(20) Interfejs.otworz("nagrody") klatki(3)
	local T, nast = R.Tor, if ilu < #NAG then ilu + 1 else nil
	for i, x in NAG do
		local k, W = T["Nagroda" .. i], gole .. " goli: " .. x.id
		rowne(k.Ptaszek.Visible, i <= ilu, W .. ", ptaszek") rowne(k.Nastepna.Visible, i == nast, W .. ", NEXT") rowne(T["Ile" .. i].Text, Liczby.skrot(x.gole), W .. ", ile goli") rowne(k.Ikona.ImageColor3 == B.BIEL, i <= ilu or i == nast, W .. ", dalsze są przygaszone")
	end
	rowne(R.Rada.Text, if nast then "SCORE GOALS TO GET THEM. THEY STAY FOREVER!" else "YOU HAVE THEM ALL!", gole .. " goli: rada")
	rowne(R.Info.Nazwa.Text, NAG[nast or #NAG].nazwa:upper(), gole .. " goli: opis następnej")
	-- piłka stoi na nitce między nagrodami, nigdy pod kafelkiem, i nie cofa się
	local p, w = T.Pilka, nil
	for i, x in NAG do if gole < x.gole then w = i break end end
	rowne(p.Visible, w ~= nil, gole .. " goli: piłka")
	if w then
		local kaf = T["Nagroda" .. w]
		rowne(p.Position.X.Offset < kaf.Position.X.Offset - 50 and p.Position.X.Offset >= (if w > 1 then T["Nagroda" .. w - 1].Position.X.Offset + 50 else 0), true, gole .. " goli: piłka przed " .. NAG[w].id)
	end
	local czerwone, szare, byloSzare = 0, 0, false
	for _, o in T:GetChildren() do if o.Name == "Nitka" then if o.BackgroundColor3 == Color3.fromRGB(232, 40, 56) then czerwone += 1 else szare += 1 end end end
	return T, czerwone, szare
end
local ostatnie = -1
for i = 0, #NAG do
	for _, gole in { if i == 0 then 0 else NAG[i].gole, if i < #NAG then NAG[i + 1].gole - 1 else NAG[i].gole + 500 } do
		local T, czerwone, szare = stan(gole, i)
		rowne(czerwone >= ostatnie, true, "czerwona nitka rośnie: " .. gole) ostatnie = czerwone
		if i == #NAG then rowne(szare > 0, true, "za ostatnią nagrodą nitka idzie dalej: będą następne") end
		for j, x in NAG do
			T["Nagroda" .. j].Activated:Fire() karta(R, gole .. " goli, " .. x.id)
			rowne(R.Info.Nazwa.Text .. " " .. R.Info.Rodzaj.Text, x.nazwa:upper() .. (if x.bohater then " HERO PET" else " NEW SHOT"), "opis " .. x.id)
			local brakuje = x.gole - gole
			rowne(R.Info.Stan.Text, if j <= i then "YOURS!" elseif brakuje <= 0 then "NEXT GOAL!" else Liczby.skrot(brakuje) .. (if brakuje == 1 then " GOAL TO GO" else " GOALS TO GO"), gole .. " goli, stan " .. x.id)
			rowne(R.Info:FindFirstChild("Postep") ~= nil, j > i, "pasek tylko przy niezdobytej") if j > i then rowne(R.Info.Licznik.Text, math.min(gole, x.gole) .. "/" .. x.gole, "licznik " .. x.id) end
			rowne(R.Zaznaczenie == nil and T.Zaznaczenie.Position.X.Offset - T["Nagroda" .. j].Position.X.Offset, 2, "ramka na wybranej")
		end
		zamknij()
	end
end
-- zaległe: stary zapis ma więcej goli niż nagród; następna to najwcześniejsza, przychodzi przy następnym golu
stan(300, 1) rowne(R.Info.Nazwa.Text .. " " .. R.Info.Stan.Text .. " " .. R.Info.Licznik.Text, "RED THREAD NEXT GOAL! 77/77", "zaległa") for j = 1, #NAG do R.Tor["Nagroda" .. j].Activated:Fire() karta(R, "zaległe, " .. NAG[j].id) end zamknij()
-- nowy stan przy otwartym oknie odświeża je, a wybór zostaje
stan(12, 1) R.Tor.Nagroda4.Activated:Fire() gracz(76, 1) rowne(R.Gole.Napis.Text .. " " .. R.Info.Licznik.Text, "76 76/" .. NAG[4].gole, "odświeżone przy otwartym oknie") zamknij() stan(76, 1) rowne(R.Info.Nazwa.Text .. " " .. R.Info.Stan.Text, "RED THREAD 1 GOAL TO GO", "następne otwarcie zaczyna od następnej") zamknij()

-- układ: całe okno na ekranie, napisy czytelne, nic na niczym
for _, e in { { 667, 375, true }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true }, { 1366, 1024, true }, { 1280, 720, false }, { 1280, 720, false, true }, { 1024, 600, false }, { 1920, 1080, false } } do
	ekran(e[1], e[2], e[3], e[4]) Interfejs.ekran("lobby")
	local W = e[1] .. "×" .. e[2] .. ": "
	for _, x in { { 12, 1 }, { 1234567, 0 } } do
		stan(x[1], x[2])
		local r = pole(R) rowne(r[1] >= 0 and r[3] <= e[1] and r[2] >= -58 and r[4] <= e[2] - 58 + 1, true, W .. "okno na ekranie" .. (" (%.0f %.0f %.0f %.0f)"):format(r[1], r[2], r[3], r[4]))
		local l = {}
		local function dodaj(o, tekst) local m = pole(o, tekst) m[5] = o.Name table.insert(l, m) if tekst then rowne(o.AbsoluteSize.Y >= 3 * 0.62 * B.WIERSZ * 0.98 * math.min(1, e[2] / 375), true, W .. "za mały napis " .. o.Text) end end
		dodaj(R.Gole) dodaj(R.Zamknij) dodaj(R.Tablica) dodaj(R.Karta) dodaj(R.Rada, true)
		for i in NAG do dodaj(R.Tor["Nagroda" .. i]) dodaj(R.Tor["Ile" .. i], true) dodaj(R.Tor["Goli" .. i], true) end
		rozlaczne(l, W .. "okno")
		karta(R, W .. "karta")
		if e[4] then rowne(GS.SelectedObject.Name, "Nagroda" .. x[2] + 1, "pad: zaznaczona następna") R.Tor.Nagroda3.SelectionGained:Fire() rowne(R.Info.Nazwa.Text, NAG[3].nazwa:upper(), "pad: opis idzie za zaznaczeniem") else rowne(GS.SelectedObject, nil, W .. "bez zaznaczenia") end
		zamknij() rowne(GS.SelectedObject, nil, W .. "po zamknięciu")
	end
end
-- kolejne odcinki: nagroda dopisana jednym wierszem w Katalogu sama dostaje kafelek; przy dziewięciu nitka się przewija i zaczyna od następnej
do
	local ile = #NAG
	for i = ile + 1, 9 do table.insert(NAG, { id = NAG[1].id, nazwa = "Hero " .. i, gole = 1000 * i, bohater = true, razy = i, rzadkosc = "hero" }) end
	local Nagrody = require(INT.Nagrody)
	local n = Nagrody.nowy(B.ramka(G, { Name = "Proba9", Size = UDim2.fromScale(1, 1) }), { zmiana = function() end })
	ekran(667, 375, true)
	n:dopasuj(580, 1031) n:stan(st)
	st.gole = 5000 n:stan(st) klatki(20) n:otworz() klatki(3)
	local T = G.Proba9.Nagrody.Rama.Tor
	rowne(T:FindFirstChild("Nagroda9") ~= nil, true, "dziewięć kafelków") rowne(T.CanvasSize.X.Offset, 9 * 124, "nitka dłuższa niż okno") rowne(T.Nagroda2.Position.X.Offset - T.Nagroda1.Position.X.Offset, 124, "kafelki się nie ściskają")
	n.wyb = 9 n:_naKadr() rowne(T.CanvasPosition.X > 0, true, "przewija się do wybranej")
	for i = 1, 9 do T["Nagroda" .. i].Activated:Fire() karta(G.Proba9.Nagrody.Rama, "dziewięć nagród, " .. i) end
	T.Nagroda9.Activated:Fire() rowne(G.Proba9.Nagrody.Rama.Info.Stan.Text, "4000 TO GO", "przy długim opisie mocy krótsza liczba")
	n:zamknij(true) G.Proba9:Destroy()
	for i = #NAG, ile + 1, -1 do table.remove(NAG, i) end
end
-- otwieranie i wybieranie w kółko nie zostawia śmieci
ekran(1280, 720, false) Interfejs.ekran("lobby") gracz(12, 1)
local function razem() for i = 1, #NAG do Interfejs.otworz("nagrody") klatki(20) R.Tor["Nagroda" .. i].Activated:Fire() zamknij() end return wszystko() end
razem() local ma = razem() rowne(razem(), ma, "śmieci po oknie nagród")

-- Red Thread przychodzi po kapsule tego gola jako stara kartka: prawdziwe wiersze z init.client.luau na udawanej scenie (samą scenę sprawdza podglad_notatnik.py)
do
	local log, okno, gotowe, szykuje = {}, false, false, 0
	local function mowi(...) table.insert(log, table.concat({ ... }, " ")) end
	local function bylo(kiedy, ...) rowne(table.concat(log, " > "), table.concat({ ... }, " > "), "kartka, " .. kiedy) log = {} end
	local cisza = setmetatable({}, { __index = function() return function() end end })
	local g, pas, ZERO, pi, notes, scena, wybor = { p = Vector3.new(0, 0, 10), kat = 1, nr = 1, t = 0, tryb = "boisko" }, 0, Vector3.zero, math.pi, nil, nil, nil
	local BC, skrot, L, Stan = CFrame.identity, Liczby.skrot, { pozy = function() end }, { akcja = function(...) mowi(...) end }
	local kotek, bramkarz, zanik, otw, pola, boisko = {}, {}, nil, nil, { {} }, { pilka = { m = {} }, cien = {}, dom = {} }
	local pokaz, aura, Kamera, workspace = cisza, cisza, cisza, cisza
	local hud = { krzycz = function(_, s) if s ~= "" then mowi(s) end end }
	local obroncy = { pokaz = function(_, jest) mowi(if jest then "obrońcy" else "bez obrońców") end }
	local Interfejs = { wOknie = function() return okno end, ekran = function(e) mowi("ekran", e) end }
	local Notatnik = { kierunek = function(_, kat) return kat end }
	local ksiega = { otworz = function(_, n) scena = n end, wynik = function(_, w, f) mowi(w.skill, w.rzadkosc, w.gole, w.szansa, tostring(w.nowy)) wybor = f end }
	local Kartka = { skill = "bracia", gotowa = function() return gotowe end, przygotuj = function() szykuje += 1 end, nowa = function() return {} end, graj = function(o) return { m = o.m, wynik = function() end, zamknij = function() mowi("zamyka") end } end }
	local function pokazKotka() end
	local function przebierz() end
	local function poStrzale() g.tryb = "boisko" end
	local function uklad() return BC end
	local function wolneNaKsiazke() return true end
	local function schowajNotes() notes = nil end
	--@kawalek zrodla/klient/init.client.luau|local function poBanerze(|local function otworzNotes()
	--@kawalek zrodla/klient/init.client.luau|local function graKartke()|-- próba przy bramce: klient
	--@kawalek zrodla/klient/init.client.luau|local function poOtwarciu()|local function pominSkill()
	local function klatka() -- to samo pytanie co w pętli gry
	--@kawalek zrodla/klient/init.client.luau|		if g.kartka and not (notes and notes.n) then|		if g.nr == 0 then zmierz("C11 krokLobby"
	end
	local function kapsula(nagroda) otw, g.strefa, g.tryb, notes, log = cisza, {}, "otwieranie", nil, {} g.odp = { nagroda = nagroda, pet = { gdzie = "zagroda", dochod = 24 } } poOtwarciu() end
	kapsula(nil) klatka() bylo("zwykły gol", "+24 PAWS / SEC") rowne(g.kartka, nil, "zwykły gol bez kartki")
	-- siatki jeszcze niegotowe, potem otwarte okno: kartka czeka; gra bez przerwy
	kapsula("bracia") klatka() bylo("niegotowa") rowne(szykuje, 1, "szykuje się od razu")
	gotowe, okno = true, true klatka() bylo("otwarte okno")
	okno = false klatka() bylo("przylatuje", "bez obrońców", "ekran notatnik", "bracia hero 77 1 true") rowne(g.tryb, "notatnik", "kotek czyta") rowne(notes.n == scena, true, "ta sama scena w książce")
	klatka() bylo("gra raz")
	wybor(true) bylo("EQUIP", "zamyka", "zaloz skille bracia", "RED THREAD EQUIPPED!")
	poNotatniku() bylo("koniec na boisku", "obrońcy", "ekran boisko") rowne(g.tryb, "boisko", "kotek znów biega") rowne(g.kartka, nil, "kartka odeszła")
	klatki(60) bylo("„EQUIPPED!” wybrzmiewa") klatki(60) bylo("potem zwierzak", "+24 PAWS / SEC") klatka() bylo("nie wraca")
	-- LATER: strzał zostaje w torbie, o zwierzaku słychać od razu
	kapsula("bracia") log = {} wybor(false) poNotatniku() klatki(2) bylo("LATER", "zamyka", "obrońcy", "ekran boisko", "+24 PAWS / SEC")
	-- siatki nie powstały: po 20 sekundach sam napis, a gra idzie dalej
	gotowe = false kapsula("bracia") g.t += 19 klatka() bylo("czeka") g.t += 2 klatka() bylo("bez kartki", "RED THREAD IS YOURS!") rowne(g.kartka, nil, "już nie czeka") rowne(g.tryb, "boisko", "gra idzie dalej")
	-- na placu (przycisk NOTEBOOK w panelu admina): bez obrońców do chowania i bez zwierzaka
	gotowe, g.strefa, g.tryb, g.kartka, notes = true, nil, "lobby", { skill = "bracia", od = g.t }, nil
	klatka() wybor(false) poNotatniku() klatki(2) bylo("na placu", "ekran notatnik", "bracia hero 77 1 true", "zamyka", "ekran lobby") rowne(g.tryb, "lobby", "wraca na plac")
	-- zapas: siatki kartki budują się na trzy gole przed nagrodą, wcześniej nie
	for _, x in { { 1, 0, 0 }, { 73, 1, 0 }, { 74, 1, 1 }, { 76, 1, 1 }, { 80, 1, 1 }, { 80, 2, 0 } } do
		local kl, gotowa = nil, nil
		gracz(x[1], x[2]) szykuje = 0
		for _ = 1, 1 do
	--@kawalek zrodla/klient/init.client.luau|		if not kl or (gotowa and gotowa.klucz == kl) then|		if gotowa then
		end
		rowne(szykuje, x[3], ("kartka w zapasie: %d goli, nagród %d"):format(x[1], x[2]))
	end
end

for k, w in przed do st[k] = if w == false then nil else w end
Interfejs.stan(st, st) ekran(1280, 720, false) Interfejs.ekran("lobby") klatki(60)
print("okno GOAL REWARDS: dobrze")
