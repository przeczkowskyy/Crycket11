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
rowne(PASEK.Zagroda.Text, "PEN 3/5", "ile w zagrodzie") rowne(PASEK.Dochod.Text, "+120/s", "łączny dochód") rowne(PASEK:FindFirstChild("Roznica"), nil, "różnica odleciała")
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
klatki(60) daj({ 50, 40, 30, 20, 10 }, { 45, 5 }) klatki(60) rowne(PASEK.Zagroda.Text, "PEN 5/5", "pełna")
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
daj({ 50, 40, 30, 20, 10 }, { 45 }, 6, 50) rowne(PASEK.Zagroda.Text, "PEN 5/6", "po ulepszeniu") rowne(ile("Miejsce"), 6, "szóste miejsce") rowne(POLE.Powieksz.Position, UDim2.fromOffset(POLE.Miejsce1.Position.X.Offset, POLE.Miejsce1.Position.Y.Offset + 96), "siódme w drugim rzędzie") bylo = #dziennik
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
rowne(B.szer("PEN 20/20", 3) <= 206, true, "napis zagrody") rowne(B.szer("BAG 100/100", 4) + B.szer("ALL PETS ARE IN THE PEN", 3) <= 620, true, "nagłówek plecaka") rowne(B.szer("BAG 100/100", 4) + B.szer("TAP PETS TO PICK THEM", 3) <= 620, true, "nagłówek w czasie sprzedaży")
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
do -- stały MERGE ALL na pasku i alert na ekranie
	local LT, KR = G.Hud.Plecak.Polacz, Interfejs.hud.krzykT
	daj({ pet("a1", 2), pet("b1", 8, "kaczka") }, {}) klatki(60) rowne(obraz(PASEK.Wszystkie, "guzS_30x14"), true, "bez pary: szary") local n = #dziennik
	PASEK.Wszystkie.Activated:Fire() rowne(#dziennik, n, "nie ma czego łączyć") rowne(UW.Text, "YOU NEED TWO OF THE SAME PET", "dlaczego nic się nie dzieje")
	zamknij() klatki(200) rowne(LT.Visible, false, "bez pary: bez alertu") rowne(KR.Visible, false, "i bez okrzyku")
	daj({ pet("a1", 2), pet("b1", 8, "kaczka") }, { pet("a2", 2) }) klatki(3) rowne(LT.Visible, true, "alert przy plecaku") rowne(KR.Visible and KR.Text, "YOU CAN MERGE PETS!", "okrzyk") Interfejs.hud:krzycz("", nil, 0) klatki(10)
	daj({ pet("a1", 2), pet("b1", 8, "kaczka") }, { pet("a2", 2), pet("b2", 8, "kaczka") }) klatki(3) rowne(KR.Visible and KR.Text == "YOU CAN MERGE PETS!", false, "druga para już bez okrzyku")
	KON.Lobby.Plecak.Pressed:Fire() rowne(PT.Visible, true, "alert prowadzi do zwierzaków") klatki(60) rowne(obraz(PASEK.Wszystkie, "guzG_30x14"), true, "para: zielony")
	stuk("Zagr1") rowne(PASEK.Wszystkie.Visible, true, "zostaje przy wskazanym") klatki(30) PASEK.Wszystkie.Activated:Fire() rowne(ost(), "zagroda polacz", "MERGE ALL z paska") klatki(90)
	PASEK.Wiele.Activated:Fire() klatki(30) PASEK.Wszystkie.Activated:Fire() rowne(PASEK.Wiele.Slowo1.Text, "MULTI", "MERGE ALL wychodzi ze sprzedaży") rowne(ost(), "zagroda polacz", "i łączy") klatki(120)
	for _, x in { PASEK.Wszystkie, PASEK.Najlepsze, PASEK.Wiele } do rowne(x.Position.X.Offset + 60 <= 536 and x.Position.X.Offset - 60 >= 14 + PASEK.Zagroda.Size.X.Offset, true, "przyciski mieszczą się obok liczb: " .. x.Name) end
	rowne(B.szer("PEN 20/20", 3) <= PASEK.Zagroda.Size.X.Offset, true, "największa zagroda się mieści")
end
Interfejs.otworz("plecak", "buty") zamknij() daj({ pet("a1", 2), pet("a2", 2) }, {}) KON.Lobby.Plecak.Pressed:Fire() rowne(PT.Visible, true, "para do połączenia: od razu zwierzaki") klatki(30)
daj({ pet("a1", 2), pet("b1", 8, "kaczka") }, { pet("a2", 2), pet("c1", 1, "krolik", "zwykly", "small"), pet("k1", 5, "kapitan") }) klatki(60)
rowne(ile("Para"), 0, "znaczki są na kafelkach, nie na polu") local zn = 0 for _, x in POLE:GetChildren() do if x:FindFirstChild("Para") and x.Para.Visible and x.Visible then zn += 1 end end rowne(zn, 2, "2X na obu z pary")
rowne(INF.Rada1.Text .. " " .. INF.Guzik.Napis.Text, "TWO THE SAME? MERGE ALL", "zachęta do łączenia") INF.Guzik.Activated:Fire() rowne(ost(), "zagroda polacz", "MERGE ALL") klatki(60)
stuk("Zagr2") rowne(INF.Polacz.Napis.Text .. " " .. INF.Polacz.Co.Text, "MERGE GOLD!", "co z tego będzie") rowne(INF:FindFirstChild("Sprzedaj"), nil, "zamiast SELL") INF.Polacz.Activated:Fire() rowne(ost(), "zagroda polacz a1", "MERGE") klatki(60) rowne(G.okno.Rama:FindFirstChild("Leci"), nil, "koniec lotu")
stuk("Zagr1") rowne(INF:FindFirstChild("Polacz"), nil, "bez pary nie ma MERGE") rowne(INF:FindFirstChild("Sprzedaj") ~= nil, true, "jest SELL")
for _, k in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do -- każdy napis mieści się na przycisku
	daj({ pet("a1", 2, "krolik", k.id, r.id), pet("a2", 2, "krolik", k.id, r.id) }, {}) stuk("Zagr1") local m = INF:FindFirstChild("Polacz") rowne(m ~= nil, not (k.id == Katalog.WARIANTY[#Katalog.WARIANTY].id and r.id == Katalog.ROZMIARY[#Katalog.ROZMIARY].id), "MERGE: " .. k.id .. " " .. r.id)
	if m then rowne(m.Co.Position.X.Offset + B.szer(m.Co.Text, 3) <= 258 and m.Napis.Position.X.Offset >= 6, true, "MERGE się mieści: " .. m.Co.Text) end
end end
klatki(120)
-- WIDOWISKO ŁĄCZENIA (Laczenie.luau): serwer odpowiada po `opoz` sekundach, `jak`: "ok" | "odmowa" | "blad"
do
	local LA, PE = require(INT.Laczenie), require(INT.Pety)
	warn = warn or function() end -- luau poza Studio go nie ma, a okno ostrzega nim o błędzie przycisku
	local Z, opis = nil, PE._opis -- zakładka PETS od środka
	PE._opis = function(s, ...) Z = s return opis(s, ...) end
	daj({}, {}) PE._opis = opis
	local W, akcja, dzwiek = Z.lacz, Z.f.akcja, Z.lacz.o.dzwiek
	local opoz, jak, wolano, dzwieki, konce = 0.12, "ok", 0, {}, 0
	local koniec = W.o.koniec
	W.o.koniec = function(n) konce += 1 koniec(n) end
	W.o.dzwiek = function(co) dzwieki[co] = (dzwieki[co] or 0) + 1 end
	local function para(w, r, ile) -- ile par: każda to inny zwierzak; po jednym w zagrodzie i w plecaku
		st.zagroda, st.plecak, st.miejsca, Z.wyb = {}, {}, 8, nil
		for i = 1, ile or 1 do for q = 1, 2 do table.insert(if q == 1 and i <= 8 then st.zagroda else st.plecak, pet("m" .. i .. "_" .. q, 100 * i, Katalog.PETY[i].id, w, r)) end end
		st.dochod = 0 for _, p in st.zagroda do st.dochod += p.dochod end
		Interfejs.stan(st, st)
	end
	Z.f.akcja = function(_, co, uid)
		if co ~= "polacz" then return true, {} end
		wolano += 1 task.wait(opoz)
		if jak == "blad" then error("sieć padła") end
		if jak == "odmowa" then return false, "You need two of the same pet" end
		local w, naj, n = {}, nil, 0
		for _, l in { st.zagroda, st.plecak } do for _, p in l do
			local k = p.id
			if w[k] then local x = Wzory.polaczony(p) n += 1 w[k] = pet("n" .. n, p.dochod * 3, p.id, x.wariant, x.rozmiar) if not naj or w[k].dochod > naj.dochod then naj = w[k] end else w[k] = p end
		end end
		st.zagroda, st.plecak, st.dochod = {}, {}, 0
		for _, p in w do table.insert(st.zagroda, p) st.dochod += p.dochod end
		Interfejs.stan(st, { zagroda = true, plecak = true, dochod = true })
		return true, { pet = naj, ile = n }
	end
	local WW = function() return G.okno.Rama:FindFirstChild("Laczenie") end
	local function widac(poczatek) local n = 0 for _, x in WW().Scena:GetChildren() do if x.Visible and (not poczatek or x.Name:match("^" .. poczatek)) then n += 1 end end return n end
	local function start(calosc) klatki(60) wolano, dzwieki, konce = 0, {}, 0 if calosc then INF.Guzik.Activated:Fire() else stuk("Zagr1") klatki(30) INF.Polacz.Activated:Fire() end rowne(W.trwa, true, "widowisko ruszyło") end
	local function czysto(co) -- nic nie zostało: okno działa, każdy zwierzak ma swój kafelek
		rowne(W.trwa, false, co .. ": koniec") rowne(WW().Visible, false, co .. ": schowane") rowne(widac(), 0, co .. ": nic nie wisi") rowne(konce, 1, co .. ": koniec raz") rowne(next(Z.leci), nil, co .. ": nikt nie leci") rowne(Z.znane, nil, co .. ": nic nie czeka")
		rowne(ile("Zagr"), #st.zagroda, co .. ": kafelki zagrody") rowne(Z.robi, false, co .. ": kolejka wolna")
	end
	local function doKonca(limit) local n, naraz = 0, 0 while W.trwa do klatki(1) n += 1 naraz = math.max(naraz, widac()) if n > limit * 60 then error("widowisko trwa za długo: " .. n) end end return n / 60, naraz end
	-- szczebel rośnie z każdym połączeniem, dla każdego wariantu i wielkości z Katalogu
	do local p, przed = pet("s", 1), -1 while true do local x = LA.szczebel(p) rowne(x >= przed and x <= 1, true, "szczebel rośnie: " .. p.wariant .. " " .. p.rozmiar) przed = x local n = Wzory.polaczony(p) if not n then break end p = pet("s", 1, nil, n.wariant, n.rozmiar) end rowne(przed, 1, "szczyt drabiny") rowne(LA.szczebel(pet("s", 1)), 0, "zwykły na dole") end
	-- jedna para: każdy wariant i wielkość w 1,6–2,3 s
	for _, k in Katalog.WARIANTY do for _, r in { "small", "normal", "infinite" } do
		if not Wzory.polaczony(pet("s", 1, nil, k.id, r)) then continue end
		para(k.id, r) start() local co = "MERGE " .. k.id .. " " .. r
		rowne(POLE.Zagr1.Visible, false, co .. ": kafelek ustąpił") klatki(20) rowne(ile("Zagr"), 0, co .. ": nowy czeka na swoją chwilę") rowne(PASEK.Dochod.Text, "+100/s", co .. ": dochód czeka")
		local s, naraz = doKonca(3) s += 20 / 60 rowne(s >= 1.6 and s <= 2.25, true, co .. ": trwa " .. s) rowne(naraz <= 60, true, co .. ": ruchomych naraz " .. naraz)
		rowne(wolano, 1, co .. ": jedna prośba") rowne(dzwieki.pet_polacz == 1 and dzwieki.pet_zderzenie == 1, true, co .. ": dźwięki po razie") rowne(Z.wyb, "n1", co .. ": wskazany nowy") rowne(POLE.Zagr1.Visible, true, co .. ": nowy na miejscu")
		klatki(30) czysto(co) klatki(30) rowne(PASEK.Dochod.Text, "+300/s", co .. ": dochód doliczony") rowne(dzwieki.pet_laduje, 1, co .. ": lądowanie")
	end end
	-- MERGE ALL: czas nie zależy od liczby par
	for _, n in { 1, 2, 3, 5, 8, 14 } do
		para("zwykly", "normal", n) start(true) local s, naraz = doKonca(3.1) local co = "MERGE ALL " .. n
		rowne(s <= 3, true, co .. ": trwa " .. s) rowne(naraz <= 60, true, co .. ": ruchomych naraz " .. naraz) rowne(dzwieki.pet_para or 0, if n == 1 then 0 else math.min(n, LA.PAR), co .. ": pary na oczach") rowne(WW().Scena.Razy.Napis.Text, if n == 1 then "x3" else n .. " MERGES", co .. ": napis")
		klatki(60) czysto(co)
		if n == 14 then print("MERGE ALL, 14 par:", s, "s, ruchomych naraz", naraz) end
	end
	-- dotknięcie przyspiesza, drugie kończy od razu; ponowne MERGE w trakcie nie wysyła drugiej prośby
	para() start() klatki(18) WW().Dotyk.Activated:Fire() local s = doKonca(3) rowne(s < 0.45, true, "po dotknięciu: " .. s) klatki(30) czysto("dotknięcie")
	para() start() klatki(18) WW().Dotyk.Activated:Fire() klatki(1) WW().Dotyk.Activated:Fire() rowne(W.trwa, false, "dwa dotknięcia") czysto("dwa dotknięcia")
	para("zwykly", "normal", 2) start(true) klatki(30) Z:_polacz(nil) rowne(wolano, 1, "bez drugiej prośby") doKonca(1) klatki(30) czysto("MERGE w trakcie")
	-- zamknięcie okna i zmiana zakładki w środku, przed odpowiedzią i po niej; odpowiedź po zamknięciu niczego nie psuje
	for _, f in { 1, 4, 12, 45, 70, 105 } do for _, opozniony in { 0.12, 1 } do
		opoz = opozniony para("zwykly", "normal", 3) start(true) klatki(f) local co = "zamknięcie po " .. f .. " klatkach"
		klatki(12) KON.Okno.Zamknij.Pressed:Fire() rowne(G.okno.Visible, false, co) rowne(W.trwa, false, co .. ": przerwane") klatki(90)
		Interfejs.otworz("plecak", "pety") klatki(30) czysto(co) rowne(#st.zagroda, 3, co .. ": serwer zrobił swoje")
	end end
	opoz = 0.12 para() start() klatki(30) KON.Okno.ZaklLewo.Pressed:Fire() rowne(W.trwa, false, "inna zakładka przerywa") klatki(30) KON.Okno.ZaklPrawo.Pressed:Fire() klatki(30) czysto("zmiana zakładki")
	-- odmowa, błąd i brak odpowiedzi: wszystko wraca
	for _, j in { "odmowa", "blad" } do for _, o in { 0.05, 0.4, 1.5 } do for _, n in { 1, 3 } do
		jak, opoz = j, o para("zwykly", "normal", n) start(n > 1) doKonca(o + 0.4) rowne(dzwieki.pet_zderzenie, nil, j .. ": bez zderzenia") klatki(5) czysto(j .. " po " .. o) rowne(POLE.Zagr1.Visible and POLE.Kafel1.Visible, true, j .. ": para wróciła") rowne(UW.Text ~= "", true, j .. ": napis")
	end end end
	jak, opoz = "ok", 1.5 para() start() klatki(80) rowne(dzwieki.pet_zderzenie, nil, "krąży, aż serwer odpowie") doKonca(3) rowne(dzwieki.pet_zderzenie, 1, "zderzenie po odpowiedzi") klatki(30) czysto("wolny serwer")
	opoz = 20 para() start() doKonca(8) rowne(POLE.Zagr1.Visible, true, "bez odpowiedzi: zwierzak wrócił") klatki(60 * 15) opoz = 0.12 klatki(30) rowne(#st.zagroda, 1, "spóźniona odpowiedź") rowne(ile("Zagr"), 1, "spóźniona odpowiedź: nowy widoczny")
	-- pad: przycisk przyspiesza, a potem zaznaczenie wraca do opisu
	ekran(1280, 720, false, true) para() start() rowne(GS.SelectedObject == WW().Dotyk, true, "pad: widowisko") klatki(30) rowne(GS.SelectedObject == WW().Dotyk, true, "pad: odświeżenie go nie zabiera") doKonca(3) rowne(GS.SelectedObject:IsDescendantOf(WW()), false, "pad: zaznaczenie wróciło") ekran(667, 375, true) klatki(30)
	-- napisy mieszczą się w oknie na najniższym plecaku
	for _, k in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do
		if k.id == "zwykly" then continue end
		W.w.Visible = true W.trwa, W.wyn, W.cofa, W.stary = true, nil, nil, 1 W:wynik(pet("n", 1e18, nil, k.id, r.id), 1) W.trwa = false W:_schowaj()
		local t = WW().Scena.Co.Napis rowne(B.szer(t.Text, t.TextSize / 10.24 * 9 / 8) <= 860, true, "napis się mieści: " .. t.Text)
	end end
	-- nic nie przybywa
	local function obiegL() para("zwykly", "normal", 6) start(true) doKonca(3) klatki(60) para("gold") start() doKonca(3) klatki(60) end
	obiegL() ileI = 0 policz(WW()) local mam = ileI for _ = 1, 4 do obiegL() end ileI = 0 policz(WW()) rowne(ileI, mam, "śmieci po łączeniu") print("instancje widowiska łączenia:", mam)
	W.o.koniec, W.o.dzwiek, Z.f.akcja = koniec, dzwiek, akcja klatki(30)
end
st.zagroda, st.plecak, st.miejsca, st.monety = przedtem[1], przedtem[2], 20, 50 Interfejs.stan(st, st) zamknij()
