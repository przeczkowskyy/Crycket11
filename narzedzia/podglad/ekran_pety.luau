-- Testy zakładki PETS (Interfejs/Pety.luau). Wkleja je ekran_test.luau, gdy zakładka jest otwarta: używa st, dziennik, odp, ost, rowne, zamknij, G, KON, INF oraz PT, POLE, PASEK, DOL.
local B, Liczby, ATLAS = Interfejs.B, require(CR.Liczby), require(CR.Atlas)
local pary = Wzory.pary
Wzory.pary = function() return 0, {} end -- zwierzaki w tych próbach są takie same i różnią się tylko dochodem; łączenie ma własną próbę na końcu
local LISTA, UW = PT.Lista, G.okno.Rama.Uwaga
local przedtem = { st.zagroda, st.plecak }
local function pet(uid, d, id, w, r) return { uid = uid, id = id or "krolik", wariant = w or "zwykly", rozmiar = r or "normal", dochod = d } end
local function daj(z, p, m, monety) -- zagroda i plecak o podanych dochodach: z1, z2…, p1, p2…
	st.zagroda, st.plecak, st.miejsca, st.monety, st.dochod = {}, {}, m or 5, monety or 300, 0
	for i, d in z do table.insert(st.zagroda, if type(d) == "table" then d else pet("z" .. i, d)) st.dochod += st.zagroda[i].dochod end
	for i, d in p do table.insert(st.plecak, if type(d) == "table" then d else pet("p" .. i, d)) end
	Interfejs.stan(st, st)
end
local function ile(poczatek) -- widoczne kafelki, których nazwa to ten początek i numer
	local n = 0
	for _, x in POLE:GetChildren() do if x.Name:match("^" .. poczatek .. "%d*$") and x.Visible then n += 1 end end
	return n
end
local function obraz(n, nazwa) return n.ImageRectOffset == Vector2.new(ATLAS[nazwa][2], ATLAS[nazwa][3]) end
local function stuk(n, x) klatki(30) for _ = 1, x or 1 do POLE[n].Activated:Fire() end end
local function wys() return LISTA.AbsoluteSize.X / LISTA.Size.X.Offset * 0.84 end -- punktów ekranu na jednostkę pola

-- pasek nad listą, miejsca w zagrodzie, następne do kupienia, plecak pod spodem
daj({ 50, 40, 30 }, { 45, 10, 20 }) klatki(90)
rowne(PASEK.Zagroda.Text, "IN PEN 3/5", "ile w zagrodzie") rowne(PASEK.Dochod.Text, "+120/s", "łączny dochód") rowne(PASEK:FindFirstChild("Roznica"), nil, "różnica odleciała")
rowne(ile("Miejsce"), 5, "tyle miejsc, ile kupionych") rowne(ile("Zagr"), 3, "zwierzaki w zagrodzie") rowne(ile("Kafel"), 3, "zwierzaki w plecaku")
rowne(POLE.Zagr2.Position, POLE.Miejsce2.Position, "zwierzak stoi na swoim miejscu") rowne(POLE.Powieksz.Visible, true, "następne miejsce") rowne(POLE.Powieksz.Cena.Text, "250", "cena miejsca")
rowne(POLE.Plecak.Text, "BAG 3/" .. Katalog.PLECAK, "ile w plecaku") rowne(POLE.Kafel1.Position.Y.Offset - 48 > POLE.Trawa.Size.Y.Offset, true, "plecak pod zagrodą") rowne(INF.Rada1.Text, "PICK A PET", "zachęta bez wyboru")
-- dochód liczy się na oczach
st.dochod = 220 Interfejs.stan(st, { dochod = true }) rowne(PASEK.Roznica.Text, "+100", "ulatująca różnica") klatki(6) local t = tonumber(PASEK.Dochod.Text:match("%d+")) rowne(t > 120 and t < 220, true, "liczba rośnie: " .. t) klatki(60) rowne(PASEK.Dochod.Text, "+220/s", "koniec liczenia") st.dochod = 120 Interfejs.stan(st, { dochod = true })
-- wskazanie, przycisk z różnicą dochodu, lot kafelka
stuk("Kafel1") rowne(INF.Guzik.Napis.Text .. " " .. INF.Guzik.Zmiana.Text, "TO PEN +45", "przycisk mówi, co się stanie") rowne(POLE.Zamiana.Visible, false, "nikt nie ustępuje") klatki(30)
local bylo = #dziennik INF.Guzik.Activated:Fire() rowne(ost(), "zagroda wstaw p1", "TO PEN") rowne(#dziennik, bylo + 1, "jedna prośba") rowne(POLE.Kafel1.Visible, false, "kafelek leci") rowne(G.okno.Rama:FindFirstChild("Leci") ~= nil, true, "widać lot")
INF.Guzik.Activated:Fire() rowne(#dziennik, bylo + 1, "drugie stuknięcie w locie nic nie robi") klatki(30) rowne(G.okno.Rama:FindFirstChild("Leci"), nil, "koniec lotu") rowne(POLE.Kafel1.Visible, true, "kafelek wrócił")
-- dwa szybkie stuknięcia przenoszą, dwa wolne nie
stuk("Kafel2", 2) rowne(ost(), "zagroda wstaw p3", "dwa stuknięcia: do zagrody") stuk("Zagr1", 2) rowne(ost(), "zagroda zdejmij z1", "dwa stuknięcia: z zagrody") bylo = #dziennik
stuk("Zagr2") stuk("Zagr2") rowne(#dziennik, bylo, "dwa wolne stuknięcia tylko wskazują") rowne(INF.Guzik.Napis.Text .. " " .. INF.Guzik.Zmiana.Text, "TAKE OUT -40", "wyjęcie") klatki(30) INF.Guzik.Activated:Fire() rowne(ost(), "zagroda zdejmij z2", "TAKE OUT")
klatki(60) st.przepustki = { monety2 = true } Interfejs.stan(st, st) if Wzory.razy(st, "monety2") == 2 then stuk("Kafel1") rowne(INF.Guzik.Zmiana.Text, "+90", "z podwójnymi monetami") end st.przepustki = {} Interfejs.stan(st, st)
-- pełna zagroda: zamiana z najsłabszym, który ma obwódkę
klatki(60) daj({ 50, 40, 30, 20, 10 }, { 45, 5 }) klatki(60) rowne(PASEK.Zagroda.Text, "IN PEN 5/5", "pełna")
stuk("Kafel1") rowne(INF.Guzik.Napis.Text .. " " .. INF.Guzik.Zmiana.Text, "SWAP +35", "zamiana") rowne(POLE.Zamiana.Visible, true, "kto ustąpi") rowne(POLE.Zamiana.Position, POLE.Zagr5.Position, "ustępuje najsłabszy") klatki(30)
INF.Guzik.Activated:Fire() rowne(ost(), "zagroda wstaw p1", "SWAP") rowne(POLE.Zagr5.Visible or POLE.Kafel1.Visible, false, "oba lecą") klatki(30) rowne(POLE.Zagr5.Visible and POLE.Kafel1.Visible, true, "oba na miejscu")
stuk("Kafel2") rowne(INF.Guzik.Napis.Text .. " " .. INF.Guzik.Zmiana.Text, "SWAP -5", "zamiana na gorszego") stuk("Zagr1") rowne(POLE.Zamiana.Visible, false, "wskazany z zagrody: nikt nie ustępuje")
-- odmowa serwera: napis i kafelek z powrotem
klatki(60) odp = false stuk("Kafel1", 2) klatki(30) rowne(UW.Text, "NOT ENOUGH COINS", "odmowa") rowne(POLE.Kafel1.Visible and POLE.Zagr5.Visible, true, "po odmowie wszystko na miejscu") odp = true
-- EQUIP BEST i znaczek przy plecaku na ekranie
klatki(60) rowne(obraz(PASEK.Najlepsze, "guzG_30x14"), true, "jest lepszy: zielony") rowne(G.Hud.Plecak.Ile.Visible, true, "znaczek") rowne(G.Hud.Plecak.Ile.Napis.Text, "1", "jeden lepszy")
PASEK.Najlepsze.Activated:Fire() rowne(ost(), "zagroda najlepsze", "EQUIP BEST") klatki(60) bylo = #dziennik
daj({ 50, 40, 30, 20, 10 }, { 10, 5 }) klatki(60) rowne(obraz(PASEK.Najlepsze, "guzS_30x14"), true, "nie ma lepszego: szary") rowne(G.Hud.Plecak.Ile.Visible, false, "bez znaczka") PASEK.Najlepsze.Activated:Fire() rowne(#dziennik, bylo, "nie ma o co prosić") rowne(UW.Text, "YOUR BEST PETS ARE ALREADY THERE!", "napis")
daj({ 50 }, { 10, 5, 4 }) rowne(G.Hud.Plecak.Ile.Napis.Text, "3", "wolne miejsca też się liczą")
-- kupno miejsca
klatki(60) daj({ 50, 40, 30, 20, 10 }, { 45 }, 5, 300) klatki(60) POLE.Powieksz.Activated:Fire() rowne(ost(), "zagroda powieksz", "następne miejsce") klatki(60)
daj({ 50, 40, 30, 20, 10 }, { 45 }, 6, 50) rowne(PASEK.Zagroda.Text, "IN PEN 5/6", "po ulepszeniu") rowne(ile("Miejsce"), 6, "szóste miejsce") rowne(POLE.Powieksz.Position, UDim2.fromOffset(POLE.Miejsce1.Position.X.Offset, POLE.Miejsce1.Position.Y.Offset + 96), "siódme w drugim rzędzie") bylo = #dziennik
POLE.Powieksz.Activated:Fire() rowne(#dziennik, bylo, "za mało monet") rowne(UW.Text, "YOU NEED 700 MORE PAWS", "ile brakuje") klatki(60)
for m = 5, 20 do -- każda wielkość zagrody: miejsca w rzędach po sześć, nic na siebie nie wchodzi i nie wystaje
	daj({ 50 }, { 45, 30, 20 }, m, 1e18)
	local pola = {}
	for _, x in POLE:GetChildren() do if x.Visible and (x.Name:match("^Miejsce%d") or x.Name:match("^Kafel%d") or x.Name == "Powieksz") then table.insert(pola, x) end end
	rowne(#pola, m + 3 + (if m < 20 then 1 else 0), "kafelki przy " .. m .. " miejscach")
	for i, x in pola do
		rowne(x.Position.X.Offset >= 50 and x.Position.X.Offset + 50 <= LISTA.Size.X.Offset / 0.84 - 8, true, "w szerokości listy: " .. x.Name)
		for j = i + 1, #pola do rowne(math.abs(x.Position.X.Offset - pola[j].Position.X.Offset) >= 100 or math.abs(x.Position.Y.Offset - pola[j].Position.Y.Offset) >= 92, true, x.Name .. " obok " .. pola[j].Name) end
	end
end
rowne(POLE.Powieksz.Visible, false, "dwadzieścia miejsc: nie ma czego kupić")
-- sprzedaż jednego; cenny dopiero po drugim stuknięciu
klatki(60) daj({ 50, 40 }, { 45, pet("c1", 30, "krolik", "ruby", "infinite") }) rowne(Wzory.klasa("krolik", "ruby", "infinite") >= 7, true, "ten jest cenny") stuk("Kafel1") INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj p1", "SELL") klatki(60) bylo = #dziennik
stuk("Kafel2") INF.Sprzedaj.Activated:Fire() rowne(#dziennik, bylo, "cenny: pierwsze SELL tylko pyta") INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj c1", "cenny: drugie SELL") klatki(60)
-- MULTI SELL
PASEK.Wiele.Activated:Fire() rowne(PASEK.Wiele.Slowo1.Text, "BACK", "wyjście ze sprzedaży") rowne(INF.Nazwa.Text .. " " .. INF.Ile.Text, "MULTI SELL NO PETS PICKED", "nic nie wybrane") bylo = #dziennik INF.Sprzedaj.Activated:Fire() rowne(#dziennik, bylo, "puste SELL")
stuk("Zagr1") rowne(UW.Text, "TAKE IT OUT OF THE PEN FIRST", "z zagrody się nie zaznacza") stuk("Kafel1") stuk("Kafel2") rowne(INF.Ile.Text, "2 PETS", "dwa wybrane") rowne(ile("Sprzedaz"), 2, "dwie obwódki")
rowne(INF.Suma.Text:gsub("<[^>]+>", ""), Liczby.skrot(Wzory.cenaSprzedazy(st.plecak[1]) + Wzory.cenaSprzedazy(st.plecak[2])), "ile monet razem") stuk("Kafel2") rowne(INF.Ile.Text, "1 PET", "odznaczony") rowne(ile("Sprzedaz"), 1, "jedna obwódka")
INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda wiele {p1}", "sprzedaż wybranych") klatki(60) rowne(PASEK.Wiele.Slowo1.Text .. " " .. PASEK.Wiele.Slowo2.Text, "MULTI SELL", "po sprzedaży zwykły widok") rowne(ile("Sprzedaz"), 0, "bez obwódek") rowne(G.okno.Rama:FindFirstChild("Moneta"), nil, "monety doleciały")
PASEK.Wiele.Activated:Fire() stuk("Kafel1") stuk("Kafel2") bylo = #dziennik INF.Sprzedaj.Activated:Fire() rowne(#dziennik, bylo, "cenny w grupie: pierwsze SELL tylko pyta") rowne(UW.Text, "ONE IS VERY RARE! PRESS SELL AGAIN", "ostrzeżenie") INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda wiele {p1,c1}", "drugie SELL sprzedaje") klatki(60)
-- PICK WEAK: tylko słabsi od najsłabszego w zagrodzie i nigdy cenni; gdy jest wolne miejsce, wszyscy zwykli
daj({ 50, 40, 30, 25, 20 }, { 60, 15, 20, pet("c1", 1, "krolik", "ruby", "infinite"), 10 }) PASEK.Wiele.Activated:Fire() INF.Slabe.Activated:Fire() rowne(INF.Ile.Text, "3 PETS", "słabi") INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda wiele {p3,p2,p5}", "słabi na sprzedaż") klatki(60)
PASEK.Wiele.Activated:Fire() INF.Slabe.Activated:Fire() rowne(INF.Slabe.Napis.Text, "CLEAR", "można wyczyścić") INF.Slabe.Activated:Fire() rowne(INF.Ile.Text, "NO PETS PICKED", "wyczyszczone") PASEK.Wiele.Activated:Fire() klatki(30)
daj({ 50 }, { 60, 15 }) PASEK.Wiele.Activated:Fire() INF.Slabe.Activated:Fire() rowne(INF.Ile.Text, "2 PETS", "bez pełnej zagrody wszyscy zwykli") PASEK.Najlepsze.Activated:Fire() rowne(ost(), "zagroda najlepsze", "EQUIP BEST wychodzi ze sprzedaży") rowne(PASEK.Wiele.Slowo1.Text, "MULTI", "zwykły widok") klatki(60)
daj({ 50 }, {}) rowne(obraz(PASEK.Wiele, "guzS_30x14"), true, "pusty plecak: szary") PASEK.Wiele.Activated:Fire() rowne(PASEK.Wiele.Slowo1.Text, "MULTI", "nie ma czego sprzedawać") rowne(UW.Text, "YOUR BAG IS EMPTY", "napis pustego plecaka") rowne(POLE.Rada.Text, "ALL PETS ARE IN THE PEN", "podpowiedź")
-- zwierzak klubowy (Katalog.KLUB): na kafelku jest obrazek, w opisie nie ma SELL, a w sprzedaży kilku naraz odmowa jego słowami
daj({ 50 }, { pet("k1", 30, "kapitan"), 20 }) klatki(60) stuk("Kafel1") rowne(INF.Nazwa.Text .. " " .. INF.Zostaje.Text, "CAPTAIN CORGI STAYS FOREVER", "zwierzak klubowy") rowne(INF:FindFirstChild("Sprzedaj"), nil, "klubowy: bez SELL")
local rysunek = 0 for _, x in POLE.Kafel1:GetChildren() do if x._klasa == "ImageLabel" and x.Visible and (x.Image or "") ~= "" and x.Image == require(CR.Grafiki)[ATLAS.kapitan[1]] and obraz(x, "kapitan") then rysunek += 1 end end rowne(rysunek, 1, "klubowy: obrazek na kafelku")
PASEK.Wiele.Activated:Fire() stuk("Kafel1") rowne(UW.Text, "CLUB PETS STAY WITH YOU FOREVER", "klubowego się nie sprzedaje") rowne(INF.Ile.Text, "NO PETS PICKED", "i nie zaznacza") PASEK.Wiele.Activated:Fire() klatki(30)
-- żadnego zwierzaka
daj({}, {}) klatki(60) rowne(POLE.PustoIkona.Visible, true, "zachęta do gola") rowne(INF.Rada1.Text, "NO PETS YET", "opis bez zwierzaków") PASEK.Najlepsze.Activated:Fire() rowne(UW.Text, "SCORE A GOAL TO WIN A PET!", "EQUIP BEST bez zwierzaków") rowne(ile("Zagr") + ile("Kafel"), 0, "bez kafelków")
-- największe liczby mieszczą się na pasku
for _, d in { 0, 999, 1.234e6, 1.234e17, 9.999e20 } do st.dochod = d Interfejs.stan(st, { dochod = true }) klatki(60) rowne(B.szer(PASEK.Dochod.Text:gsub("<[^>]+>", ""), PASEK.Dochod.TextSize / 10.24 * 9 / 8) <= 206, true, "dochód na pasku: " .. PASEK.Dochod.Text) end
rowne(B.szer("IN PEN 20/20", 3) <= 206, true, "napis zagrody") rowne(B.szer("BAG 100/100", 4) + B.szer("ALL PETS ARE IN THE PEN", 3) <= 620, true, "nagłówek plecaka") rowne(B.szer("BAG 100/100", 4) + B.szer("TAP PETS TO PICK THEM", 3) <= 620, true, "nagłówek w czasie sprzedaży")
-- przewijanie: przy pełnym plecaku w kadrze stoją zawsze właściwe zwierzaki, a kafelków jest tylko kilka rzędów
local setka = {} for i = 1, 100 do setka[i] = 1000 - i end
daj({ 50, 40 }, setka)
for _, r in { 0, 3, 9, 15, 1, 0 } do
	LISTA.CanvasPosition = Vector2.new(0, (POLE.Trawa.Size.Y.Offset + 54 + r * 96) * wys())
	local w = {}
	for _, x in POLE:GetChildren() do if x.Name:match("^Kafel%d") and x.Visible then w[math.floor((x.Position.Y.Offset - 50 - POLE.Trawa.Size.Y.Offset - 54) / 96 + 0.5) * 6 + math.floor((x.Position.X.Offset - 2) / 104) + 1] = x end end
	for i = r * 6 + 1, math.min(100, r * 6 + 18) do rowne(w[i] ~= nil, true, "kafelek " .. i) klatki(1) w[i].Activated:Fire() INF.Sprzedaj.Activated:Fire() rowne(ost(), "zagroda sprzedaj p" .. i, "zwierzak " .. i) end
end
local n = 0 for _, x in POLE:GetChildren() do if x.Name:match("^Kafel%d") then n += 1 end end rowne(n <= 48, true, "kafelków plecaka: " .. n)
-- telefon: duża zagroda zasłania plecak, więc jego nagłówek czeka na dole i przewija; okno mieści się na każdym ekranie
for _, e in { { 667, 375, true, 460 }, { 568, 320, true }, { 844, 390, true }, { 1024, 768, true, 600 }, { 1280, 720, false, 600 }, { 1920, 1080, false, 600 }, { 1024, 600, false } } do
	klatki(30) ekran(e[1], e[2], e[3]) klatki(30) local R = G.okno.Rama
	if e[4] then rowne(R.Size.Y.Offset, e[4], "wysokość plecaka " .. e[1] .. "×" .. e[2]) end
	rowne(R.AbsolutePosition.Y >= 0 and R.AbsolutePosition.Y + R.AbsoluteSize.Y <= e[2], true, "okno na ekranie " .. e[1] .. "×" .. e[2])
	rowne(LISTA.AbsolutePosition.Y + LISTA.AbsoluteSize.Y <= R.AbsolutePosition.Y + R.AbsoluteSize.Y, true, "lista w oknie") rowne(INF.AbsolutePosition.Y + INF.AbsoluteSize.Y <= R.AbsolutePosition.Y + R.AbsoluteSize.Y, true, "opis w oknie")
	daj({ 50 }, { 45, 30 }, 5) LISTA.CanvasPosition = Vector2.new(0, 0) rowne(DOL.Visible, false, "mała zagroda: plecak widać od razu")
end
ekran(667, 375, true) klatki(30) daj({ 50 }, { 45, 30 }, 20) LISTA.CanvasPosition = Vector2.new(0, 0) Interfejs.stan(st, st) rowne(DOL.Visible, true, "duża zagroda: skrót") rowne(DOL.Napis.Text, "BAG 2/" .. Katalog.PLECAK, "napis skrótu")
DOL.Activated:Fire() rowne(DOL.Visible, false, "skrót przewinął do plecaka") rowne(LISTA.CanvasPosition.Y > 0, true, "przewinięte") PASEK.Wiele.Activated:Fire() rowne(DOL.Visible, false, "sprzedaż od razu na plecaku") PASEK.Wiele.Activated:Fire()
daj({ 50 }, {}, 20) LISTA.CanvasPosition = Vector2.new(0, 0) rowne(DOL.Visible, false, "pusty plecak: bez skrótu")
-- pad: kafelek → przycisk, po odświeżeniu to samo; bez zwierzaków zaznaczone jest następne miejsce
daj({ 50, 40 }, { 45, 30 }) zamknij() ekran(1280, 720, false, true) Interfejs.otworz("plecak", "pety") rowne(GS.SelectedObject.Name, "Zagr1", "pad: pierwszy kafelek") POLE.Kafel2.Activated:Fire() rowne(GS.SelectedObject.Name, "Guzik", "pad: przycisk")
Interfejs.stan(st, st) rowne(GS.SelectedObject.Name, "Guzik", "pad: po odświeżeniu") zamknij() rowne(GS.SelectedObject, nil, "pad: po zamknięciu") daj({}, {}) Interfejs.otworz("plecak", "pety") rowne(GS.SelectedObject.Name, "Powieksz", "pad: bez zwierzaków") zamknij() ekran(1280, 720, false) klatki(30)
-- plecak ze znaczkiem otwiera się od razu na zwierzakach, bez niego tam, gdzie ostatnio
Interfejs.otworz("plecak", "buty") zamknij() daj({ 50 }, { 45 }) KON.Lobby.Plecak.Pressed:Fire() rowne(PT.Visible, true, "ze znaczkiem: zwierzaki") KON.Okno.ZaklLewo.Pressed:Fire() rowne(PT.Visible, false, "inna zakładka chowa zwierzaki") rowne(G.okno.Rama.Lista.Visible, true, "i pokazuje zwykłą listę") zamknij()
daj({ 50, 45 }, {}) KON.Lobby.Plecak.Pressed:Fire() rowne(PT.Visible, false, "bez znaczka: ostatnia zakładka") zamknij()
-- przenoszenie i sprzedawanie w kółko nie zostawia śmieci
local ileI = 0 local function policz(o) for _, d in o._dz do ileI += 1 policz(d) end end
daj({ 50, 40, 30, 20, 10 }, { 45, 5, 4 }) Interfejs.otworz("plecak", "pety")
local function obieg() stuk("Kafel1", 2) klatki(60) stuk("Zagr1", 2) klatki(60) PASEK.Wiele.Activated:Fire() stuk("Kafel1") stuk("Kafel3") INF.Sprzedaj.Activated:Fire() klatki(90) st.dochod += 1 Interfejs.stan(st, st) klatki(90) POLE.Powieksz.Activated:Fire() klatki(90) end
obieg() obieg() ileI = 0 policz(G.okno) local ma = ileI for _ = 1, 5 do obieg() end ileI = 0 policz(G.okno) rowne(ileI, ma, "śmieci po przenoszeniu") print("instancje okna z zakładką PETS:", ma)
-- ŁĄCZENIE: znaczek 2X, MERGE w miejscu SELL, MERGE ALL bez wskazanego
Wzory.pary = pary
Interfejs.otworz("plecak", "buty") zamknij() daj({ pet("a1", 2), pet("a2", 2) }, {}) KON.Lobby.Plecak.Pressed:Fire() rowne(PT.Visible, true, "para do połączenia: od razu zwierzaki") klatki(30)
daj({ pet("a1", 2), pet("b1", 8, "kaczka") }, { pet("a2", 2), pet("c1", 1, "krolik", "zwykly", "small"), pet("k1", 5, "kapitan") }) klatki(60)
rowne(ile("Para"), 0, "znaczki są na kafelkach, nie na polu") local zn = 0 for _, x in POLE:GetChildren() do if x:FindFirstChild("Para") and x.Para.Visible and x.Visible then zn += 1 end end rowne(zn, 2, "2X na obu z pary")
rowne(INF.Rada1.Text .. " " .. INF.Guzik.Napis.Text, "TWO THE SAME? MERGE ALL", "zachęta do łączenia") INF.Guzik.Activated:Fire() rowne(ost(), "zagroda polacz", "MERGE ALL") klatki(60)
stuk("Zagr2") rowne(INF.Polacz.Napis.Text .. " " .. INF.Polacz.Co.Text, "MERGE GOLD!", "co z tego będzie") rowne(INF:FindFirstChild("Sprzedaj"), nil, "zamiast SELL") INF.Polacz.Activated:Fire() rowne(ost(), "zagroda polacz a1", "MERGE") klatki(60) rowne(G.okno.Rama:FindFirstChild("Leci"), nil, "koniec lotu")
stuk("Zagr1") rowne(INF:FindFirstChild("Polacz"), nil, "bez pary nie ma MERGE") rowne(INF:FindFirstChild("Sprzedaj") ~= nil, true, "jest SELL")
for _, k in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do -- każdy napis mieści się na przycisku
	daj({ pet("a1", 2, "krolik", k.id, r.id), pet("a2", 2, "krolik", k.id, r.id) }, {}) stuk("Zagr1") local m = INF:FindFirstChild("Polacz") rowne(m ~= nil, not (k.id == "ruby" and r.id == "infinite"), "MERGE: " .. k.id .. " " .. r.id)
	if m then rowne(m.Co.Position.X.Offset + B.szer(m.Co.Text, 3) <= 258 and m.Napis.Position.X.Offset >= 6, true, "MERGE się mieści: " .. m.Co.Text) end
end end
klatki(120)
st.zagroda, st.plecak, st.miejsca, st.monety = przedtem[1], przedtem[2], 20, 50 Interfejs.stan(st, st) zamknij()
