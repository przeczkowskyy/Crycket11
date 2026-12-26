-- Test sklepu za Robux: przyciski, ceny, stany, zakup, zakaz w kraju, pełny plecak, otwieranie, pad. Kończy się napisem TEST OK.
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/sklep_test.luau <folder poza repo>
if not CR:FindFirstChild("Oferta") then modul(CR, "Oferta", function(script)
--@plik zrodla/wspolne/Oferta.luau
end) end
if not CR:FindFirstChild("AtlasSklep") then modul(CR, "AtlasSklep", function(script)
--@plik zrodla/wspolne/AtlasSklep.luau
end) end
local STUDIO, CENY, okna = false, {}, {}
local Oferta = require(CR.Oferta)
uslugi.RunService = { IsStudio = function() return STUDIO end }
local M = {
	GetProductInfoAsync = function(_, nr, typ)
		task.wait(0.5)
		if CENY[nr] == nil then error("brak") end
		return { PriceInRobux = CENY[nr], IsForSale = CENY[nr] ~= false, typ = typ }
	end,
	PromptProductPurchase = function(_, _, nr) table.insert(okna, "produkt " .. nr) end,
	PromptGamePassPurchase = function(_, _, nr) table.insert(okna, "przepustka " .. nr) end,
	PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal(),
}
uslugi.MarketplaceService = M
local JA = game:GetService("Players").LocalPlayer
JA.UserId = 7
local function rowne(a, b, co) if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local st = { monety = 5, sila = 100, poziom = 1, xp = 0, xpMax = 10, buty = {}, bramki = {}, notesy = {}, skille = {}, zagroda = {}, plecak = {}, miejsca = 5, dochod = 0, kule = 0, przepustki = {}, najlepszy = 1000, losoweWolno = true, losoweZakaz = false }
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
local B = Interfejs.B
local dziennik, odp, plecak, dzwieki, zmian = {}, nil, 0, {}, 0
local r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(...)
		table.insert(dziennik, table.concat({ ... }, " "))
		if odp then return table.unpack(odp) end
		return true, {}
	end,
	zmiana = function() zmian += 1 end,
	plecak = function() plecak += 1 end,
	dzwiek = function(co) table.insert(dzwieki, co) end,
})
local KON = B.konteksty
local function ruch(n) for _ = 1, n or 30 do czas(1 / 60) r:klatka(T) end end
local function stan(x) for k, v in x or {} do st[k] = v end r:stan(st, x or st) end
local function rozmiar(w, h, dotyk, pad)
	ekran(w, h, dotyk, pad)
	local sk = B.skala(kamera.ViewportSize)
	r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, dotyk == true)
	return sk
end
local function numery(od) -- wpisuje numery z Creator Dashboard tak, jakby były w ofercie
	for i, x in { "kula1", "kula5", "kula10", "sila2", "monety2", "szczescie2", "szybkosc2" } do r.wpisy[x].numer, r.wpisy[x].stan, r.wpisy[x].cena = if od then od + i else 0, "nowy", nil end
end
local function pod(x) local n = 1 for _, y in x:GetChildren() do n += pod(y) end return n end
local function ileObiektow() return pod(r.dom) + pod(r.pokaz.dom) end
local function ost() return dziennik[#dziennik] end
rozmiar(667, 375, true)
stan()

-- przycisk na placu: tylko gdy wolno, liczba czekających kul, otwarcie z klawisza i z ekranu
rowne(r.guz.Visible, false, "przycisk domyślnie schowany")
r:pokazGuzik(true) rowne(r.guz.Visible, true, "przycisk na placu") rowne(KON.SklepRobux.Enabled, true, "klawisz B czynny") rowne(r.guzN.Visible, false, "bez kul bez liczby")
stan({ kule = 120 }) rowne(r.guzN.Visible, true, "liczba kul") rowne(r.guzNT.Text, "99+", "najwyżej 99+") stan({ kule = 0 })
rowne(r.dom, nil, "okno nie buduje się, zanim ktoś go nie otworzy")
ruch() KON.SklepRobux.Otworz.Pressed:Fire() rowne(r.otwarte, true, "otwarty klawiszem") rowne(r.guz.Visible, false, "przycisk schowany pod oknem") rowne(KON.SklepRobux.Enabled, false, "klawisz pod oknem nieczynny") rowne(zmian, 1, "zmiana()")
KON.Robux.Zamknij.Pressed:Fire() rowne(r.otwarte, true, "to samo naciśnięcie nie zamyka") ruch() KON.Robux.Zamknij.Pressed:Fire() rowne(r.otwarte, false, "zamknięty") rowne(KON.Robux.Enabled, false, "klawisze okna nieczynne") rowne(zmian, 2, "zmiana() po zamknięciu")

-- szanse: wszystkie sześć widać bez klikania, razem 100, nad przyciskami kupna i w widocznej części listy
ruch() r:otworz()
local suma, ile = 0, 0
for _, p in Oferta.PETY do
	local n = r.karty[p.id].n
	local t = ""
	for _, c in n.Szansa:GetChildren() do
		for z, a in require(CR.AtlasSklep).czesci do if #z == 2 and z:sub(1, 1) == "c" and a[2] == c.ImageRectOffset.X and a[3] == c.ImageRectOffset.Y then t ..= ({ k = ".", p = "%" })[z:sub(2)] or z:sub(2) end end
	end
	rowne(t, tostring(p.procent) .. "%", "szansa na karcie " .. p.id)
	suma += tonumber((t:gsub("%%", ""))) ile += 1
	rowne(n.Position.Y.Offset + n.Size.Y.Offset <= r.pacz.kula1.g.Position.Y.Offset, true, "karta nad przyciskami")
end
rowne(ile, 6, "sześć kart") rowne(math.abs(suma - 100) < 1e-9, true, "razem 100%")
rowne(r.pacz.kula10.g.Position.Y.Offset + r.pacz.kula10.g.Size.Y.Offset <= 392, true, "przyciski w widocznej części")
local function doch(id) return (r.karty[id].d.Text:gsub("<[^>]*>", "")) end
rowne(doch("wilk"), "+" .. require(CR.Liczby).skrot(Oferta.dochod("wilk", 1000)) .. "/s", "zarobek dla tego gracza")
stan({ najlepszy = 270e3 }) rowne(doch("wilk"), "+540K/s", "zarobek rośnie z graczem")

-- poza Studio bez numerów: COMING SOON, niczego nie wysyła i nie otwiera
rowne(r.pacz.kula1.c.Text, "COMING SOON", "bez numeru") rowne(r.pacz.kula10.w.Visible, false, "bez cen nie ma SAVE")
r.pacz.kula1.g.Activated:Fire() r.prz.sila2.g.Activated:Fire() ruch() rowne(#dziennik + #okna, 0, "COMING SOON nic nie robi") rowne(r.uwagaT.Text, "COMING SOON", "powiedział dlaczego") r:zamknij()

-- ceny z Robloxa: wczytują się, SAVE liczy się z prawdziwych cen, błąd da się powtórzyć
numery(100) for i = 1, 7 do CENY[100 + i] = ({ 120, 600, 900, 300, 350, 400, 200 })[i] end CENY[107] = nil
ruch() r:otworz() rowne(r.pacz.kula1.c.Text, "LOADING...", "cena się wczytuje") r.pacz.kula1.g.Activated:Fire() rowne(#dziennik, 0, "bez ceny nie kupi") ruch(60)
rowne(r.pacz.kula1.c.Text, utf8.char(0xE002) .. " 120", "prawdziwa cena") rowne(r.pacz.kula5.w.Visible, false, "5 × 120 = 600: bez SAVE") rowne(r.pacz.kula10.wT.Text, "SAVE 25%", "oszczędność z prawdziwych cen")
rowne(r.prz.szybkosc2.c.Text, "TAP TO RETRY", "cena nie przyszła") CENY[107] = 200 r.prz.szybkosc2.g.Activated:Fire() ruch(60) rowne(r.prz.szybkosc2.c.Text, utf8.char(0xE002) .. " 200", "po ponowieniu") rowne(#okna, 0, "ponowienie to nie zakup")

-- zakup kul: pytanie do serwera, okno Robloxa, anulowanie, udany; kule dopiero ze stanu serwera
r.pacz.kula5.g.Activated:Fire() ruch(2) rowne(ost(), "kule kup kula5", "pyta serwer") rowne(okna[#okna], "produkt 102", "okno Robloxa") rowne(r.pacz.kula5.c.Text, "ONE MOMENT", "w toku")
local ileOkien = #okna r.pacz.kula10.g.Activated:Fire() r.pacz.kula5.g.Activated:Fire() ruch(2) rowne(#okna, ileOkien, "drugie stuknięcie nic nie robi")
M.PromptProductPurchaseFinished:Fire(8, 102, true) rowne(r.czeka.etap, "okno", "cudzy zakup nie liczy się")
M.PromptProductPurchaseFinished:Fire(7, 102, false) rowne(r.czeka, nil, "anulowany") rowne(r.uwagaT.Text, "NOTHING WAS BOUGHT", "napis po anulowaniu") rowne(r.pacz.kula5.c.Text, utf8.char(0xE002) .. " 600", "cena wraca")
r.pacz.kula5.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 102, true) rowne(r.pacz.kula5.c.Text, "DELIVERING", "czeka na serwer") rowne(r.pokaz.otwarte, false, "sam klient nic nie daje") rowne(r.skrN.Text, "x0", "wciąż 0 kul")
stan({ kule = 5 }) rowne(r.pokaz.otwarte, true, "podziękowanie") rowne(r.pokaz.nazwaT.Text ~= nil and r.pokaz.ileK, 5, "ile kul") rowne(r.czeka, nil, "koniec zakupu") ruch(70) rowne(r.pokaz.dalejT.Text, "OPEN ALL 5", "otwórz wszystkie") rowne(r.pokaz.gotoweT.Text, "LATER", "później")
r.pokaz.gotowe.Activated:Fire() rowne(r.pokaz.otwarte, false, "LATER zamyka") rowne(r.otwarte, true, "sklep zostaje") rowne(r.skrN.Text, "x5", "kule w skrytce")
r.pacz.kula1.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 101, true) ruch(60 * 46) rowne(r.czeka, nil, "po 45 s przyciski wracają") rowne(r.uwagaT.Text, "YOUR ORBS ARE ON THE WAY", "kule w drodze")
odp = { false, "Not available in your region" } r.pacz.kula1.g.Activated:Fire() ruch(2) rowne(r.czeka, nil, "odmowa serwera") rowne(r.uwagaT.Text, "NOT AVAILABLE IN YOUR REGION", "powód odmowy") odp = nil

-- przepustki: zakup, OWNED, drugi raz się nie da
r.zakladki.przepustki.Activated:Fire() ruch() rowne(r.dol, true, "zakładka przewija")
r.prz.sila2.g.Activated:Fire() ruch(2) rowne(okna[#okna], "przepustka 104", "okno przepustki") M.PromptGamePassPurchaseFinished:Fire(JA, 104, true) rowne(r.prz.sila2.ma.Visible, false, "OWNED dopiero od serwera")
stan({ przepustki = { sila2 = true } }) rowne(r.prz.sila2.ma.Visible, true, "OWNED") rowne(r.prz.sila2.g.Visible, false, "bez przycisku") rowne(r.uwagaT.Text, "2X KICK POWER IS YOURS!", "napis") rowne(dzwieki[#dzwieki], "przepustka", "dźwięk")
ileOkien = #okna r:_kup("sila2") ruch(2) rowne(#okna, ileOkien, "kupionej nie da się kupić")

-- 2X LUCK: DETAILS z liczbami przed i po, zgodnymi ze wzorami serwera i razem 100%
local Robux = require(INT.Robux)
r.prz.szczescie2.d.Activated:Fire() rowne(r.det, true, "DETAILS otwarte")
for _, d in { "PETY", "WARIANTY", "ROZMIARY" } do
	r.detO.dz[d].Activated:Fire()
	for _, s in Katalog.STREFY do
		for _, x in { 1, s.maks, 2 * s.maks * 6 } do
			local p = 0 for _, w in Robux.szanse(d, s.id, x) do p += w[2] end
			rowne(math.abs(p - 1) < 1e-6, true, "suma szans " .. d .. " " .. s.id)
		end
	end
	local widac = 0 for _, w in r.detO.w do if w.n.Visible then widac += 1 rowne(w.b.Text:find("%%$") ~= nil and w.c.Text:find("%%$") ~= nil and not w.c.Text:find("e", 1, true), true, "procenty") end end
	rowne(widac, if d == "PETY" then #Wzory.szanseStrefy(Katalog.STREFY[r.detO.strefa].id, 1) else #Katalog[d], "wierszy " .. d)
end
rowne(Robux.procent(0.5), "50%", "procent") rowne(Robux.procent(0.0012345678), "0.12346%", "pięć cyfr") rowne(Robux.procent(1 / 3), "33.333%", "zaokrąglenie") rowne(Robux.procent(1.5e-9), "0.00000015%", "bardzo mała bez wykładnika") rowne(Robux.procent(1), "100%", "całość")
local kr = r.detO.kraina.Text r.detO.dom.Dalej.Activated:Fire() rowne(r.detO.kraina.Text ~= kr, true, "następna kraina") r.detO.dom.Wstecz.Activated:Fire() rowne(r.detO.kraina.Text, kr, "poprzednia")
KON.Robux.Zamknij.Pressed:Fire() rowne(r.det, false, "Q zamyka DETAILS") rowne(r.otwarte, true, "a sklep zostaje")

-- otwieranie: 1, wszystkie, najwyżej 10; wynik z serwera, najlepsze na końcu, pominięcie, jeszcze raz
local function wynik(l, zostalo) local w = {} for i, id in l do w[i] = { uid = "k" .. i, id = id, dochod = 100 * i } end odp = { true, { zwierzaki = w, kule = zostalo } } end
r.zakladki.kula.Activated:Fire() ruch()
wynik({ "panda" }, 4) r.otw[1].g.Activated:Fire() stan({ kule = 4 }) ruch(2) rowne(ost(), "kule otworz 1", "OPEN 1") rowne(r.pokaz.otwarte, true, "pokaz") rowne(r.pokaz.pom.Visible, true, "SKIP")
r.pokaz.pom.Activated:Fire() ruch(2) rowne(r.pokaz.gotowy, true, "po pominięciu koniec") rowne(r.pokaz.rzadT.Text, "RARE!", "wynik po pominięciu") rowne(r.pokaz.pom.Visible, false, "SKIP znika") rowne(r.pokaz.dalejT.Text, "OPEN 4 MORE", "jeszcze 4")
wynik({ "kitsune", "panda", "gryf", "panda" }, 0) r.pokaz.dalej.Activated:Fire() stan({ kule = 0 }) ruch(2) rowne(ost(), "kule otworz 4", "OPEN 4 MORE") rowne(r.pokaz.l[4].id, "kitsune", "najlepszy na końcu")
KON.Robux.Zamknij.Pressed:Fire() ruch(2) rowne(r.pokaz.gotowy, true, "Q pomija") rowne(r.pokaz.pola[4].zw.Visible, true, "siatka") rowne(r.pokaz.pola[5].n.Visible, false, "tylko cztery pola") rowne(r.pokaz.dalej.Visible, false, "bez kul bez OPEN") KON.Robux.Zamknij.Pressed:Fire() rowne(r.pokaz.otwarte, false, "Q zamyka pokaz") rowne(r.otwarte, true, "sklep zostaje")
stan({ kule = 37 }) rowne(r.otw[2].t.Text, "OPEN 10", "najwyżej 10") local l = {} for i = 1, 10 do l[i] = ({ "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune" })[(i * 5) % 6 + 1] end
wynik(l, 27) r.otw[2].g.Activated:Fire() ruch(2) rowne(ost(), "kule otworz 10", "OPEN 10") -- cały pokaz bez pomijania
local mial = ileObiektow()
ruch(60 * 30) rowne(r.pokaz.gotowy, true, "pokaz sam się kończy") for i = 1, 10 do rowne(r.pokaz.pola[i].zw.Visible and r.pokaz.pola[i].n.Visible, true, "pole " .. i) end
local peka = 0 for _, d in dzwieki do if d == "peka" then peka += 1 end end rowne(peka, 10, "jeden dźwięk na kulę")
r.pokaz.gotowe.Activated:Fire()
for _ = 1, 5 do r.otw[2].g.Activated:Fire() ruch(3) r.pokaz:pomin() ruch(2) r.pokaz:zamknij() end
rowne(ileObiektow(), mial, "pokazy nie zostawiają obiektów")
odp = { false, "Not enough orbs" } r.otw[1].g.Activated:Fire() ruch(2) rowne(r.pokaz.otwarte, false, "odmowa: bez pokazu") rowne(r.uwagaT.Text, "NOT ENOUGH ORBS", "powód") odp = nil

-- pełny plecak: nie otwiera, prowadzi do plecaka; mało miejsca: tyle, ile się zmieści
local pelny = {} for i = 1, Katalog.PLECAK do pelny[i] = {} end
stan({ plecak = pelny, zagroda = { {}, {}, {}, {}, {} } }) ileOkien = #dziennik rowne(r.otw[1].g.Visible, false, "pełny: bez OPEN") rowne(r.skrP[1].Text, "BAG FULL", "napis") rowne(r.otw[2].t.Text, "MAKE ROOM", "MAKE ROOM")
r:_otworzKule(1) rowne(#dziennik, ileOkien, "pełny: nic nie wysyła") r.otw[2].g.Activated:Fire() rowne(plecak, 1, "otwiera plecak") rowne(r.otwarte, false, "sklep zamknięty")
stan({ zagroda = { {}, {} } }) ruch() r:otworz() rowne(r.otw[2].t.Text, "OPEN 3", "trzy wolne miejsca") stan({ plecak = {}, zagroda = {} })

-- kraj: nie wiadomo → nie sprzedaje; zakaz → nie ma kuli ani 2X LUCK, zostają trzy przepustki i zdanie
stan({ losoweWolno = false, losoweZakaz = false }) rowne(r.pacz.kula1.c.Text, "CHECKING...", "nie wiadomo") ileOkien = #dziennik r.pacz.kula1.g.Activated:Fire() r:_kup("szczescie2") ruch(2) rowne(#dziennik, ileOkien, "nie wiadomo: nie kupi") rowne(r.prz.monety2.c.Text, utf8.char(0xE002) .. " 350", "zwykła przepustka normalnie")
stan({ losoweZakaz = true }) rowne(r.czKula.Visible, false, "zakaz: bez kuli") rowne(r.prz.szczescie2.n.Visible, false, "zakaz: bez 2X LUCK") rowne(r.kraj[1].Visible, true, "zdanie") rowne(r.zakladki.kula.Visible, false, "bez zakładki") local n = 0 for _, y in r.prz do if y.n.Visible then n += 1 end end rowne(n, 3, "trzy przepustki")
r:_kup("kula1") r:_kup("szczescie2") ruch(2) rowne(#dziennik, ileOkien, "zakaz: nic nie wysyła") stan({ losoweWolno = true, losoweZakaz = false }) rowne(r.czKula.Visible and r.prz.szczescie2.n.Visible, true, "wszystko wraca") r:zamknij()

-- Studio bez numerów: ceny z oferty i zakup próbny przez serwer
STUDIO = true numery() ruch() r:otworz() rowne(r.pacz.kula10.c.Text, utf8.char(0xE002) .. " 799", "cena proponowana") rowne(r.pacz.kula10.wT.Text, "SAVE 19%", "SAVE z oferty") rowne(r.pacz.kula5.wT.Text, "SAVE 9%", "SAVE 5")
ileOkien = #okna r.pacz.kula10.g.Activated:Fire() ruch(2) rowne(ost(), "kule proba kula10", "zakup próbny") rowne(#okna, ileOkien, "bez okna Robloxa") stan({ kule = 47 }) rowne(r.pokaz.ileK, 10, "10 kul") r.pokaz:zamknij() r:zamknij()

-- wielkie liczby i wąskie przyciski: napisy się mieszczą
for _, x in { 0, 1.234e9, 8.888e17 } do stan({ najlepszy = x }) for _, p in Oferta.PETY do rowne(#doch(p.id) <= 11, true, "krótki zarobek " .. doch(p.id)) end end
local Pokaz = require(INT.RobuxPokaz)
for _, id in { "kula1", "kula5", "kula10", "sila2", "szczescie2" } do
	local w, y = r.wpisy[id], r.pacz[id] or r.prz[id]
	for _, c in { 1, 9999, 123456 } do w.cena = c r:_odswiez() rowne(Pokaz.szerCeny(y.c.Text, y.c.TextSize / (10.24 * 8 / 9)) <= y.c.Size.X.Offset, true, "cena w przycisku " .. id .. " " .. c) end
end

-- każdy ekran: okno mieści się razem z przyciskiem zamykania, a najważniejsze przyciski są na kciuk
for _, e in { { 667, 375, true }, { 844, 390, true }, { 1024, 768, true }, { 1280, 720, false }, { 1920, 1080, false } } do
	local sk = rozmiar(e[1], e[2], e[3])
	local s = r.sk.Scale
	rowne(992 * s * sk <= PG.Crycket11.AbsoluteSize.X + 0.5 and 464 * s * sk <= PG.Crycket11.AbsoluteSize.Y + 0.5, true, "okno mieści się na " .. e[1])
	rowne(960 * r.pokaz.sk.Scale * sk <= PG.Crycket11.AbsoluteSize.X + 0.5 and 470 * r.pokaz.sk.Scale * sk <= PG.Crycket11.AbsoluteSize.Y + 0.5, true, "pokaz mieści się na " .. e[1])
	rowne(76 * s * sk >= 44, true, "przycisk kupna na kciuk na " .. e[1])
end

-- pad: zawsze coś zaznaczone
rozmiar(1280, 720, false, true) ruch() r:otworz() rowne(GS.SelectedObject, r.otw[1].g, "pad: OPEN 1") KON.Robux.Prawo.Pressed:Fire() ruch() rowne(GS.SelectedObject, r.prz.sila2.g, "pad: przepustki") KON.Robux.Lewo.Pressed:Fire() ruch() rowne(GS.SelectedObject, r.pacz.kula1.g, "pad: kula")
wynik({ "panda" }, 3) r:_otworzKule(1) ruch(2) r.pokaz:pomin() rowne(GS.SelectedObject, r.pokaz.dalej, "pad: OPEN MORE") r.pokaz:zamknij() rowne(GS.SelectedObject ~= nil, true, "pad: po pokazie") ruch() r:zamknij() rowne(GS.SelectedObject, nil, "pad: po zamknięciu nic")
print("TEST OK")
