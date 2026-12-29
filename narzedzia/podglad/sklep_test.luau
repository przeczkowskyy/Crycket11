-- Test sklepu za Robux: przycisk na placu, pięć zakładek, ceny, zakupy, paczki, strzał premium, nagroda za grupę, zakaz w kraju, otwieranie kul, ruch, napisy w polach, pad, licznik na ekranie gry. Kończy się napisem TEST OK.
-- PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/sklep_test.luau <folder poza repo>
local STUDIO, CENY, okna = false, {}, {}
local Oferta, Liczby = require(CR.Oferta), require(CR.Liczby)
local skrot, ZNAK = Liczby.skrot, utf8.char(0xE002)
for _, l in { Oferta.wg.PACZKI, Oferta.wg.LICZBY } do for _, x in l do x.produkt = 0 end end -- próba zaczyna od sklepu bez numerów, a potem wpisuje własne
for _, x in Oferta.wg.PRZEPUSTKI do x.przepustka = 0 end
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
local grupa = { okna = 0, wynik = Enum.GroupMembershipStatus.Joined, jest = false } -- okno „dołącz do grupy” i to, co powie Roblox
uslugi.GroupService = { PromptJoinAsync = function(_, nr)
	grupa.okna, grupa.nr = grupa.okna + 1, nr
	task.wait(1)
	if grupa.wynik == "blad" then error("nie ma okna") end
	return grupa.wynik
end }
local JA = game:GetService("Players").LocalPlayer
JA.UserId = 7
JA.IsInGroupAsync = function() task.wait(0.2) return grupa.jest end
workspace.GetServerTimeNow = function() return 5000 + T end
local function rowne(a, b, co) if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local function tak(x, co) if not x then error(co, 2) end end
local st = { monety = 5, sila = 100, poziom = 1, xp = 0, xpMax = 10, buty = {}, bramki = {}, bramka = "bramka01", notesy = {}, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, dochod = 0, kule = 0, przepustki = {}, najlepszy = 1000,
	losoweWolno = true, losoweZakaz = false, kupione = false, premiaDo = 0, gole = 0 } -- `grupa` dochodzi w teście nagrody: dopóki jej nie ma, sklep o nic nie pyta
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
local B, hud = Interfejs.B, Interfejs.hud
local dziennik, odp, plecak, dzwieki, zmian, krzyki, strzaly, umieStrzelac = {}, nil, 0, {}, 0, {}, {}, false
local r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(...)
		table.insert(dziennik, table.concat({ ... }, " "))
		if type(odp) == "function" then return odp(...) end
		if odp then return table.unpack(odp) end
		return true, {}
	end,
	zmiana = function() zmian += 1 end,
	plecak = function() plecak += 1 end,
	dzwiek = function(co) table.insert(dzwieki, co) end,
	krzycz = function(t) table.insert(krzyki, t) end,
	strzal = function(id) table.insert(strzaly, id) return umieStrzelac end,
})
local KON, str = B.konteksty, nil
local function ruch(n) for _ = 1, n or 30 do czas(1 / 60) r:klatka(T) end end
local function stan(x) for k, v in x or {} do st[k] = v end r:stan(st, x or st) end
local function rozmiar(w, h, dotyk, pad)
	ekran(w, h, dotyk, pad)
	local sk = B.skala(kamera.ViewportSize)
	r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, dotyk == true, pad == true)
	return sk
end
local function otworz(z) ruch() r:otworz(z) str = r.strony[r.ktora] return str end
local KOLEJ = { "kula1", "kula5", "kula10", "sila2", "monety2", "szczescie2", "szybkosc2", "midas" }
for _, x in Oferta.LICZBY do table.insert(KOLEJ, x.id) end
local function numery(od) -- wpisuje numery z Creator Dashboard tak, jakby były w ofercie
	for i, x in KOLEJ do r.wpisy[x].numer, r.wpisy[x].stan, r.wpisy[x].cena = if od then od + i else 0, "nowy", nil end
end
local function pod(x) local n = 1 for _, y in x:GetChildren() do n += pod(y) end return n end
local function ileObiektow() return pod(r.dom) + pod(r.pokaz.dom) end
local function ost() return dziennik[#dziennik] end
local function goly(n) return (n.Text:gsub("<[^>]*>", "")) end
rozmiar(667, 375, true)
stan()

-- przycisk na placu: tylko gdy wolno, liczba czekających kul, otwarcie z klawisza i z ekranu
rowne(r.guz.Visible, false, "przycisk domyślnie schowany")
r:pokazGuzik(true) rowne(r.guz.Visible, true, "przycisk na placu") rowne(KON.SklepRobux.Enabled, true, "klawisz B czynny") rowne(r.guzN.Visible, false, "bez kul bez liczby")
stan({ kule = 120 }) rowne(r.guzN.Visible, true, "liczba kul") rowne(r.guzNT.Text, "99+", "najwyżej 99+") stan({ kule = 0 })
rowne(r.dom, nil, "okno nie buduje się, zanim ktoś go nie otworzy")
ruch() KON.SklepRobux.Otworz.Pressed:Fire() rowne(r.otwarte, true, "otwarty klawiszem") rowne(r.guz.Visible, false, "przycisk schowany pod oknem") rowne(KON.SklepRobux.Enabled, false, "klawisz pod oknem nieczynny") rowne(zmian, 1, "zmiana()")
rowne(r.ktora, "orbs", "zaczyna od ORBS") local n = 0 for _ in r.strony do n += 1 end rowne(n, 1, "inne zakładki jeszcze się nie zbudowały")
KON.Robux.Zamknij.Pressed:Fire() rowne(r.otwarte, true, "to samo naciśnięcie nie zamyka") ruch() KON.Robux.Zamknij.Pressed:Fire() rowne(r.otwarte, false, "zamknięty") rowne(KON.Robux.Enabled, false, "klawisze okna nieczynne") rowne(zmian, 2, "zmiana() po zamknięciu")

-- zakładki: pięć obok siebie, na kciuk, żadna nie wchodzi na sąsiednią ani na czerwony przycisk; widać dokładnie jedną
otworz()
local prawy = 0
for _, z in { "orbs", "strike", "packs", "x2", "free" } do
	local b = r.zakladki[z]
	tak(b.Visible and b.AbsolutePosition.X >= prawy, "zakładka " .. z .. " nie wchodzi na poprzednią") prawy = b.AbsolutePosition.X + b.AbsoluteSize.X
	tak(b.Palec.AbsoluteSize.Y >= 43.5 and b.AbsoluteSize.X >= 90, "zakładka " .. z .. " na kciuk")
	b.Activated:Fire() rowne(r.ktora, z, "przejście") for id, x in r.strony do rowne(x.dom.Visible, id == z, "widać tylko " .. z) end
	rowne(b.ImageRectOffset == r.zakladki[if z == "orbs" then "free" else "orbs"].ImageRectOffset, false, "wybrana zakładka wygląda inaczej")
end
tak(prawy <= r.zam.Palec.AbsolutePosition.X, "zakładki nie wchodzą pod czerwony przycisk") r:zamknij()

-- szanse: wszystkie sześć widać bez klikania, razem 100, nad przyciskami kupna
local orbs = otworz("orbs")
local suma, ile = 0, 0
for _, p in Oferta.PETY do
	local n = orbs.karty[p.id].n
	local t = ""
	for _, c in n.Szansa:GetChildren() do
		for z, a in require(CR.AtlasSklep).czesci do if #z == 2 and z:sub(1, 1) == "c" and a[2] == c.ImageRectOffset.X and a[3] == c.ImageRectOffset.Y then t ..= ({ k = ".", p = "%" })[z:sub(2)] or z:sub(2) end end
	end
	rowne(t, tostring(p.procent) .. "%", "szansa na karcie " .. p.id)
	suma += tonumber((t:gsub("%%", ""))) ile += 1
	rowne(n.Position.Y.Offset + n.Size.Y.Offset <= orbs.pacz.kula1.g.Position.Y.Offset, true, "karta nad przyciskami")
end
rowne(ile, 6, "sześć kart") rowne(math.abs(suma - 100) < 1e-9, true, "razem 100%")
rowne(orbs.pacz.kula10.g.Position.Y.Offset + orbs.pacz.kula10.g.Size.Y.Offset <= 392, true, "przyciski w polu zakładki")
do -- podpis pod logo: na zmianę, ile jest zwierzaków i że ich zarobek rośnie z graczem; oba mieszczą się na pasku, a pasek nie zachodzi na pandę
	local pas, widac = orbs.pod.Parent.PodTlo, {}
	for _ = 1, 20 do ruch(30) widac[orbs.pod.Text] = true end
	for _, t in orbs.podpisy do
		rowne(widac[t], true, "podpis się pokazuje: " .. t)
		tak(B.szer(t, 3) + 12 <= pas.Size.X.Offset + 0.01, "podpis na pasku: " .. t)
	end
	local panda = orbs.zw[2].n
	tak(pas.Position.X.Offset + pas.Size.X.Offset <= panda.Position.X.Offset - panda.Size.X.Offset * 0.3, "pasek podpisu obok pandy")
	r:klatka(0) rowne(orbs.pod.Text, orbs.podpisy[1], "bez animacji stoi pierwszy podpis") ruch(1)
	for _, p in Oferta.PETY do tak(Oferta.dochod(p.id, 1e6) > Oferta.dochod(p.id, 1e3), "podpis mówi prawdę: " .. p.id .. " rośnie z graczem") end
end
local function doch(id) return goly(orbs.karty[id].d) end
rowne(doch("wilk"), "+" .. skrot(Oferta.dochod("wilk", 1000)) .. "/s", "zarobek dla tego gracza")
stan({ najlepszy = 270e3 }) rowne(doch("wilk"), "+540K/s", "zarobek rośnie z graczem")

-- poza Studio bez numerów: COMING SOON, niczego nie wysyła i nie otwiera
rowne(orbs.pacz.kula1.c.Text, "COMING SOON", "bez numeru") rowne(orbs.pacz.kula10.w.Visible, false, "bez cen nie ma SAVE")
orbs.pacz.kula1.g.Activated:Fire() r:_kup("sila2") r:_kup("moc1") r:_kup("midas") ruch() rowne(#dziennik + #okna, 0, "COMING SOON nic nie robi") rowne(r.uwagaT.Text, "COMING SOON", "powiedział dlaczego") r:zamknij()

-- ceny z Robloxa: wczytują się, SAVE liczy się z prawdziwych cen, błąd da się powtórzyć
numery(100) for i, c in { 120, 600, 900, 300, 350, 400, 200, 500, 50, 400, 400, 50, 150, 450 } do CENY[100 + i] = c end CENY[107] = nil
otworz("orbs") rowne(orbs.pacz.kula1.c.Text, "LOADING...", "cena się wczytuje") orbs.pacz.kula1.g.Activated:Fire() rowne(#dziennik, 0, "bez ceny nie kupi") ruch(60)
rowne(orbs.pacz.kula1.c.Text, ZNAK .. " 120", "prawdziwa cena") rowne(orbs.pacz.kula5.w.Visible, false, "5 × 120 = 600: bez SAVE") rowne(orbs.pacz.kula10.wT.Text, "SAVE 25%", "oszczędność z prawdziwych cen")
r:_przejdz("x2") local x2 = r.strony.x2
rowne(x2.prz.szybkosc2.c.Text, "TAP TO RETRY", "cena nie przyszła") CENY[107] = 200 x2.prz.szybkosc2.g.Activated:Fire() ruch(60) rowne(x2.prz.szybkosc2.c.Text, ZNAK .. " 200", "po ponowieniu") rowne(#okna, 0, "ponowienie to nie zakup")

-- zakup kul: pytanie do serwera, okno Robloxa, anulowanie, udany; kule dopiero ze stanu serwera
r:_przejdz("orbs") orbs.pacz.kula5.g.Activated:Fire() ruch(2) rowne(ost(), "kule kup kula5", "pyta serwer") rowne(okna[#okna], "produkt 102", "okno Robloxa") rowne(orbs.pacz.kula5.c.Text, "ONE MOMENT", "w toku")
local ileOkien = #okna orbs.pacz.kula10.g.Activated:Fire() orbs.pacz.kula5.g.Activated:Fire() r:_kup("moc1") ruch(2) rowne(#okna, ileOkien, "drugie stuknięcie nic nie robi")
M.PromptProductPurchaseFinished:Fire(8, 102, true) rowne(r.czeka.etap, "okno", "cudzy zakup nie liczy się")
M.PromptProductPurchaseFinished:Fire(7, 102, false) rowne(r.czeka, nil, "anulowany") rowne(r.uwagaT.Text, "NOTHING WAS BOUGHT", "napis po anulowaniu") rowne(orbs.pacz.kula5.c.Text, ZNAK .. " 600", "cena wraca")
orbs.pacz.kula5.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 102, true) rowne(orbs.pacz.kula5.c.Text, "DELIVERING", "czeka na serwer") rowne(r.pokaz.otwarte, false, "sam klient nic nie daje") rowne(orbs.skrN.Text, "x0", "wciąż 0 kul")
stan({ kule = 5 }) rowne(r.pokaz.otwarte, true, "podziękowanie") rowne(r.pokaz.nazwaT.Text ~= nil and r.pokaz.ileK, 5, "ile kul") rowne(r.czeka, nil, "koniec zakupu") ruch(70) rowne(r.pokaz.dalejT.Text, "OPEN ALL 5", "otwórz wszystkie") rowne(r.pokaz.gotoweT.Text, "LATER", "później")
r.pokaz.gotowe.Activated:Fire() rowne(r.pokaz.otwarte, false, "LATER zamyka") rowne(r.otwarte, true, "sklep zostaje") rowne(orbs.skrN.Text, "x5", "kule w skrytce")
orbs.pacz.kula1.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 101, true) ruch(60 * 46) rowne(r.czeka, nil, "po 45 s przyciski wracają") rowne(r.uwagaT.Text, "YOUR ORBS ARE ON THE WAY", "kule w drodze")
odp = { false, "Not available in your region" } orbs.pacz.kula1.g.Activated:Fire() ruch(2) rowne(r.czeka, nil, "odmowa serwera") rowne(r.uwagaT.Text, "NOT AVAILABLE IN YOUR REGION", "powód odmowy") odp = nil

-- PACZKI: liczba na karcie jak we wzorze serwera, nigdy większa; zdanie skąd się bierze; oszczędność z prawdziwych cen
r:_przejdz("packs") local packs = r.strony.packs
local ZDANIA = { [60] = { "= 1 HOUR", "1+ HOURS" }, [480] = { "= 8 HOURS", "8+ HOURS" }, [1440] = { "= 1 DAY", "1+ DAYS" }, [2880] = { "= 2 DAYS", "2+ DAYS" } }
local function minutyZe(t) -- „= 2.9 HOURS” → 174 i dokładność zaokrąglenia w minutach
	local n, co = t:match("^= ([%d.]+) (%u-)S?$")
	local razem = ({ SECOND = 1 / 60, MINUTE = 1, HOUR = 60, DAY = 1440 })[co]
	return tonumber(n) * razem, if tonumber(n) < 10 and razem > 1 then razem / 10 else razem
end
local GRACZE = {
	{ sila = 0, dochod = 0, bramka = "bramka01", poziom = 1, przepustki = {} }, { sila = 1240000, dochod = 1450, bramka = "bramka05", poziom = 32, but = "but03", przepustki = {} },
	{ sila = 4e15, dochod = 8.888e17, bramka = "bramka14", poziom = 180, przepustki = { sila2 = true, monety2 = true } }, { sila = 5, dochod = 3, bramka = "bramka01", poziom = 2, przepustki = {} },
	-- siłę ogranicza druga brama: trochę, mocno i bardzo mocno (ostatnia bramka od znajomego admina w pustyni)
	{ sila = 7000, dochod = 700, bramka = "bramka06", poziom = 40, but = "but02", przepustki = {} }, { sila = 45000, dochod = 5e4, bramka = "bramka06", poziom = 90, przepustki = {} }, { sila = 20000, dochod = 700, bramka = "bramka14", poziom = 60, przepustki = {} },
}
local ograniczonych = {}
for _, g in GRACZE do
	stan(g)
	local rowneOkazje = true
	for _, x in Oferta.LICZBY do
		local y, naprawde = packs.karty[x.id], Wzory.paczka(st, x)
		local widac = if x.co == "sila" then Wzory.mocPaczki(st, naprawde) else naprawde
		local karta = require(INT.RobuxStrony).ile(st, x)
		rowne(goly(y.ile), "+" .. skrot(karta), "liczba na karcie " .. x.id) tak(karta <= widac and karta > 0.989 * widac, "karta nie obiecuje więcej, niż da serwer: " .. x.id)
		if x.co == "sila" then -- tyle co najmniej urośnie POWER na ekranie gry
			local przed = Wzory.silaRazem(st) st.sila += naprawde tak(Wzory.silaRazem(st) - przed >= karta, "POWER rośnie o tyle, ile na karcie") st.sila -= naprawde
		end
		if x.co == "monety" then
			rowne(y.skad[1].Text, ZDANIA[x.minuty][if naprawde > x.podloga then 1 else 2], "skąd te łapki")
		else
			local minut = naprawde / Wzory.zaKopniecie(st) * Katalog.TRENING.odstep / 60 -- tyle minut treningu gracz naprawdę dostaje
			if minut > x.minuty - 0.001 then rowne(y.skad[1].Text, ZDANIA[x.minuty][1], "skąd ta siła") else -- ogranicza ją druga brama
				ograniczonych[x.id] = (ograniczonych[x.id] or 0) + 1
				local m, dokladnosc = minutyZe(y.skad[1].Text)
				tak(m <= math.max(1 / 60, minut) + 1e-6 and m > minut - dokladnosc - 1e-6, "prawdziwy czas, w dół: " .. y.skad[1].Text .. " to " .. minut .. " min")
				tak(y.skad[1].Text ~= ZDANIA[x.minuty][1], "ograniczona nie mówi, że jest pełna")
			end
		end
		rowne(y.skad[2].Text, if x.co == "sila" then "OF TRAINING" else "OF YOUR PEN", "drugi wiersz")
		if y.w and y.w.Visible then -- SAVE: tyle naprawdę taniej wychodzi za to, co na karcie, niż w najmniejszej paczce
			local mala = if x.co == "sila" then "moc1" else "lapki1"
			local taniej = 100 * (1 - r.wpisy[x.id].cena / (naprawde / Wzory.paczka(st, mala) * r.wpisy[mala].cena))
			local p = tonumber(y.wT.Text:match("^SAVE (%d+)%%$")) tak(p >= 1 and p <= taniej + 1e-6 and p > taniej - 1, "SAVE z prawdziwych liczb: " .. y.wT.Text .. " a wychodzi " .. taniej)
		end
	end
end
tak(ograniczonych.moc1 == 3 and ograniczonych.moc2 == 5 and ograniczonych.moc3 == 5, "ograniczone paczki w ogóle sprawdzone")
stan(GRACZE[2])
rowne(packs.karty.moc1.w, nil, "najmniejsza bez wstążki") rowne(packs.karty.moc2.w.Visible, false, "8 × 50 = 400: bez SAVE") rowne(packs.karty.moc3.wT.Text, "SAVE 66%", "24 × 50 = 1200, a kosztuje 400") rowne(packs.karty.lapki2.wT.Text, "SAVE 62%", "150 zamiast 400: w dół") rowne(packs.karty.lapki3.wT.Text, "SAVE 81%", "450 zamiast 2400")
stan(GRACZE[7]) rowne(packs.karty.moc1.skad[1].Text .. ", " .. packs.karty.moc3.skad[1].Text, "= 1 SECOND, = 5 SECONDS", "bardzo ograniczona: sekundy, a nie dzień") for _, id in { "moc2", "moc3" } do tak(not packs.karty[id].w.Visible or tonumber(packs.karty[id].wT.Text:match("%d+")) <= 6 --[[ udawane ceny 50, 150, 400 mają trochę inny stosunek niż 39, 119, 329 z Oferty ]], "ograniczona nie udaje okazji: " .. packs.karty[id].wT.Text) end
stan(GRACZE[4])

-- zakup paczki: okno produktu, liczba z serwera, jeden raz; po zamknięciu sklepu napis na ekranie gry
packs.karty.moc3.g.Activated:Fire() ruch(2) rowne(ost(), "kule kup moc3", "pyta serwer") rowne(okna[#okna], "produkt 111", "okno produktu") M.PromptProductPurchaseFinished:Fire(7, 111, true) rowne(packs.karty.moc3.c.Text, "DELIVERING", "czeka na serwer")
tak(not r.uwagaO.Visible or r.uwagaT.Text ~= "+74.61M POWER!", "nic, zanim serwer nie powie")
stan({ kupione = { nr = 1, id = "moc3", ile = 74613881 } }) rowne(r.czeka, nil, "koniec zakupu") rowne(r.uwagaT.Text, "+74.61M POWER!", "ile doszło") rowne(packs.karty.moc3.c.Text, ZNAK .. " 400", "cena wraca") rowne(dzwieki[#dzwieki], "przepustka", "dźwięk")
local ileD = #dzwieki stan({ kupione = st.kupione }) stan() rowne(#dzwieki, ileD, "ten sam zakup cieszy raz")
packs.karty.lapki2.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 113, true) r:zamknij() stan({ kupione = { nr = 2, id = "lapki2", ile = 123456 } }) rowne(krzyki[#krzyki], "+123.4K PAWS!", "sklep zamknięty: napis na ekranie gry") rowne(r.czeka, nil, "koniec zakupu przy zamkniętym sklepie")
otworz("packs") packs.karty.moc1.g.Activated:Fire() ruch(2) M.PromptProductPurchaseFinished:Fire(7, 109, true) ruch(60 * 46) rowne(r.uwagaT.Text, "YOUR PACK IS ON THE WAY", "paczka w drodze") stan({ kupione = { nr = 3, id = "moc1", ile = 5000 } }) rowne(r.uwagaT.Text, "+5000 POWER!", "doszła później")

-- przepustki: zakup, OWNED, drugi raz się nie da; strzału premium tu nie ma
r:_przejdz("x2") rowne(#x2.lista, 4, "cztery przepustki") rowne(x2.prz.midas, nil, "strzał nie jest w 2X")
stan({ przepustki = {} }) x2.prz.sila2.g.Activated:Fire() ruch(2) rowne(okna[#okna], "przepustka 104", "okno przepustki") M.PromptGamePassPurchaseFinished:Fire(JA, 104, true) rowne(x2.prz.sila2.ma.Visible, false, "OWNED dopiero od serwera")
stan({ przepustki = { sila2 = true } }) rowne(x2.prz.sila2.ma.Visible, true, "OWNED") rowne(x2.prz.sila2.g.Visible, false, "bez przycisku") rowne(r.uwagaT.Text, "2X KICK POWER IS YOURS!", "napis") rowne(dzwieki[#dzwieki], "przepustka", "dźwięk")
ileOkien = #okna r:_kup("sila2") ruch(2) rowne(#okna, ileOkien, "kupionej nie da się kupić")

-- 2X LUCK: DETAILS z liczbami przed i po, zgodnymi ze wzorami serwera i razem 100%
local Robux = require(INT.Robux)
x2.prz.szczescie2.d.Activated:Fire() rowne(r.det, true, "DETAILS otwarte")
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
-- darmowe 2X LUCK i strzał premium liczą się w DETAILS tak samo jak na serwerze
local function pierwszyProcent() r.detO.dz.PETY.Activated:Fire() local w = {} for i, x in r.detO.w do w[i] = x.b.Text end return table.concat(w, " ") end
local bez = pierwszyProcent() stan({ premiaDo = 5000 + T + 60 }) tak(pierwszyProcent() ~= bez, "darmowe szczęście zmienia szanse") tak(r.detO.pod.Text:find("FREE 2X", 1, true) ~= nil, "i mówi o tym")
do
	local strefa = Katalog.STREFY[r.detO.strefa]
	local b, a = Robux.szanse("PETY", strefa.id, strefa.maks * Wzory.mnoznikSzczescia(st)), Robux.szanse("PETY", strefa.id, 2 * strefa.maks * Wzory.mnoznikSzczescia(st))
	for i, x in b do rowne(r.detO.w[i].b.Text, Robux.procent(x[2]), "szansa teraz, jak na boisku") rowne(r.detO.w[i].c.Text, Robux.procent(a[i][2]), "szansa z 2X LUCK") end
end
stan({ premiaDo = 0 }) rowne(pierwszyProcent(), bez, "po czasie jak przedtem")
KON.Robux.Zamknij.Pressed:Fire() rowne(r.det, false, "Q zamyka DETAILS") rowne(r.otwarte, true, "a sklep zostaje")

-- STRIKE: prawdziwe liczby tego gracza, zakup, EQUIP, WATCH
r:_przejdz("strike") local strike = r.strony.strike
stan({ skille = {}, skill = "zwykly", przepustki = {} }) rowne(goly(strike.pola[1].ile), "x1", "bez strzałów: szczęście zwykłego kopnięcia") rowne(goly(strike.pola[2].ile), "+30", "i najmniejsza siła") rowne(strike.pola[2][1].Text, "GROWS WITH", "nie obiecuje wielokrotności")
stan({ skille = { lod = 1, sen = 1 } }) rowne(goly(strike.pola[1].ile), "x470", "najlepsze szczęście") rowne(goly(strike.pola[2].ile), "+3Qa", "1,5 najmocniejszego") rowne(strike.pola[2][1].Text .. " " .. strike.pola[2][2].Text, "1.5X YOUR BEST STRIKE", "skąd siła")
rowne(strike.c.Text, ZNAK .. " 500", "cena") rowne(strike.zal.Visible or strike.ma.Visible, false, "bez EQUIP przed zakupem")
-- promocja na start: widać ją tylko przy cenie niższej od późniejszej, a późniejszą cenę tylko tam, gdzie ją znamy
rowne(strike.w.Visible or strike.potem.Visible, false, "cena wyższa od późniejszej: bez promocji")
for _, c in { { 319, "LAUNCH PRICE, 399 LATER" }, { 250, "LAUNCH PRICE" } } do
	r.wpisy.midas.cena = c[1] r:_odswiez()
	rowne(strike.w.Visible and strike.potem.Visible, true, "promocja przy " .. c[1]) rowne(strike.w.Napis.Text, "20% OFF", "procent z naszych cen") rowne(goly(strike.potem), c[2], "podpis przy " .. c[1])
end
r.wpisy.midas.cena = 399 r:_odswiez() rowne(strike.w.Visible or strike.potem.Visible, false, "promocja się skończyła") r.wpisy.midas.cena = 400 r:_odswiez()
strike.g.Activated:Fire() ruch(2) rowne(ost(), "kule kup midas", "pyta serwer") rowne(okna[#okna], "przepustka 108", "okno przepustki") M.PromptGamePassPurchaseFinished:Fire(JA, 108, true) rowne(strike.ma.Visible, false, "OWNED dopiero od serwera")
stan({ przepustki = { midas = true } }) r.wpisy.midas.cena = 399 r:_odswiez() rowne(strike.w.Visible or strike.potem.Visible, false, "kto ma strzał, nie widzi promocji") rowne(strike.ma.Visible and strike.zal.Visible and not strike.g.Visible, true, "OWNED i EQUIP") rowne(strike.zalT.Text, "EQUIP", "EQUIP") rowne(r.uwagaT.Text, "MIDAS PAW IS YOURS!", "napis")
odp = { false, "Try again" } strike.zal.Activated:Fire() ruch(2) rowne(ost(), "zaloz skille midas", "EQUIP idzie do serwera") rowne(strike.zalT.Text, "EQUIP", "odmowa: dalej EQUIP") odp = nil
strike.zal.Activated:Fire() ruch(2) stan({ skill = "midas" }) rowne(strike.zalT.Text, "EQUIPPED", "założony") ileD = #dziennik strike.zal.Activated:Fire() ruch(2) rowne(#dziennik, ileD, "drugi raz nic nie wysyła")
umieStrzelac = true strike.pokaz.Activated:Fire() rowne(strzaly[#strzaly], "midas", "WATCH: gra pokazuje strzał") rowne(strike.kinoOd, nil, "bez zastępczego filmu") umieStrzelac = false
strike.pokaz.Activated:Fire() ruch(2) rowne(r.strony.strike.dom.Dol.Visible, false, "film: sam baner") rowne(strike.baner.dom.Size.Y.Offset, 392, "na całym polu") ruch(60 * 7) rowne(strike.dom.Dol.Visible, true, "film sam się kończy") rowne(strike.baner.dom.Size.Y.Offset, 224, "baner wraca")
strike.pokaz.Activated:Fire() ruch(20) KON.Robux.Zamknij.Pressed:Fire() rowne(r.otwarte and strike.kinoOd == nil, true, "Q kończy film, sklep zostaje")
strike.pokaz.Activated:Fire() ruch(20) strike.dom.Kino.Activated:Fire() rowne(strike.kinoOd, nil, "stuknięcie kończy film") strike.pokaz.Activated:Fire() r:_przejdz("orbs") rowne(strike.kinoOd, nil, "inna zakładka też")

-- otwieranie: 1, wszystkie, najwyżej 10; wynik z serwera, najlepsze na końcu, pominięcie, jeszcze raz
local function wynik(l, zostalo) local w = {} for i, id in l do w[i] = { uid = "k" .. i, id = id, dochod = 100 * i } end odp = { true, { zwierzaki = w, kule = zostalo } } end
ruch() stan({ kule = 5 })
wynik({ "panda" }, 4) orbs.otw[1].g.Activated:Fire() stan({ kule = 4 }) ruch(2) rowne(ost(), "kule otworz 1", "OPEN 1") rowne(r.pokaz.otwarte, true, "pokaz") rowne(r.pokaz.pom.Visible, true, "SKIP")
r.pokaz.pom.Activated:Fire() ruch(2) rowne(r.pokaz.gotowy, true, "po pominięciu koniec") rowne(r.pokaz.rzadT.Text, "RARE!", "wynik po pominięciu") rowne(r.pokaz.pom.Visible, false, "SKIP znika") rowne(r.pokaz.dalejT.Text, "OPEN 4 MORE", "jeszcze 4")
wynik({ "kitsune", "panda", "gryf", "panda" }, 0) r.pokaz.dalej.Activated:Fire() stan({ kule = 0 }) ruch(2) rowne(ost(), "kule otworz 4", "OPEN 4 MORE") rowne(r.pokaz.l[4].id, "kitsune", "najlepszy na końcu")
KON.Robux.Zamknij.Pressed:Fire() ruch(2) rowne(r.pokaz.gotowy, true, "Q pomija") rowne(r.pokaz.pola[4].zw.Visible, true, "siatka") rowne(r.pokaz.pola[5].n.Visible, false, "tylko cztery pola") rowne(r.pokaz.dalej.Visible, false, "bez kul bez OPEN") KON.Robux.Zamknij.Pressed:Fire() rowne(r.pokaz.otwarte, false, "Q zamyka pokaz") rowne(r.otwarte, true, "sklep zostaje")
stan({ kule = 37 }) rowne(orbs.otw[2].t.Text, "OPEN 10", "najwyżej 10") local l = {} for i = 1, 10 do l[i] = ({ "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune" })[(i * 5) % 6 + 1] end
wynik(l, 27) orbs.otw[2].g.Activated:Fire() ruch(2) rowne(ost(), "kule otworz 10", "OPEN 10") -- cały pokaz bez pomijania
local mial = ileObiektow()
ruch(60 * 30) rowne(r.pokaz.gotowy, true, "pokaz sam się kończy") for i = 1, 10 do rowne(r.pokaz.pola[i].zw.Visible and r.pokaz.pola[i].n.Visible, true, "pole " .. i) end
local peka = 0 for _, d in dzwieki do if d == "peka" then peka += 1 end end rowne(peka, 10, "jeden dźwięk na kulę")
r.pokaz.gotowe.Activated:Fire()
for _ = 1, 5 do orbs.otw[2].g.Activated:Fire() ruch(3) r.pokaz:pomin() ruch(2) r.pokaz:zamknij() end
rowne(ileObiektow(), mial, "pokazy nie zostawiają obiektów")
odp = { false, "Not enough orbs" } orbs.otw[1].g.Activated:Fire() ruch(2) rowne(r.pokaz.otwarte, false, "odmowa: bez pokazu") rowne(r.uwagaT.Text, "NOT ENOUGH ORBS", "powód") odp = nil

-- pełny plecak: nie otwiera, prowadzi do plecaka; mało miejsca: tyle, ile się zmieści
local pelny = {} for i = 1, Katalog.PLECAK do pelny[i] = {} end
stan({ plecak = pelny, zagroda = { {}, {}, {}, {}, {} } }) ileOkien = #dziennik rowne(orbs.otw[1].g.Visible, false, "pełny: bez OPEN") rowne(orbs.skrP[1].Text, "BAG FULL", "napis") rowne(orbs.otw[2].t.Text, "MAKE ROOM", "MAKE ROOM")
r:_otworzKule(1) rowne(#dziennik, ileOkien, "pełny: nic nie wysyła") orbs.otw[2].g.Activated:Fire() rowne(plecak, 1, "otwiera plecak") rowne(r.otwarte, false, "sklep zamknięty")
stan({ zagroda = { {}, {} } }) otworz() rowne(orbs.otw[2].t.Text, "OPEN 3", "trzy wolne miejsca") stan({ plecak = {}, zagroda = {} })

-- kraj: nie wiadomo → nie sprzedaje losowych; zakaz → nie ma kuli, 2X LUCK ani łapek, zostają siła, strzał, trzy przepustki, nagroda i uprzejme zdania
r:_przejdz("packs") r:_przejdz("orbs")
stan({ losoweWolno = false, losoweZakaz = false }) rowne(orbs.pacz.kula1.c.Text, "CHECKING...", "nie wiadomo") ileOkien = #dziennik orbs.pacz.kula1.g.Activated:Fire() r:_kup("szczescie2") r:_kup("lapki1") ruch(2) rowne(#dziennik, ileOkien, "nie wiadomo: nie kupi")
r:_przejdz("packs") rowne(packs.karty.lapki1.c.Text, "CHECKING...", "łapki czekają na kraj") rowne(packs.karty.moc1.c.Text, ZNAK .. " 50", "siła normalnie") r:_przejdz("x2") rowne(x2.prz.monety2.c.Text, ZNAK .. " 350", "zwykła przepustka normalnie")
r:_przejdz("orbs") stan({ losoweZakaz = true }) rowne(r.ktora ~= "orbs" and r.strony[r.ktora].dom.Visible and not orbs.dom.Visible, true, "zakaz: kula znika, widać inną zakładkę") rowne(r.zakladki.orbs.Visible, false, "bez zakładki ORBS")
rowne(r.zakladki.strike.Position.X.Offset, 146, "reszta się dosuwa") r:_przejdz("orbs") tak(r.ktora ~= "orbs", "do kuli nie da się wejść")
r:_przejdz("x2") rowne(x2.prz.szczescie2.n.Visible, false, "zakaz: bez 2X LUCK") rowne(x2.kraj[1].Visible, true, "zdanie") local n = 0 for _, y in x2.prz do if y.n.Visible then n += 1 end end rowne(n, 3, "trzy przepustki")
r:_przejdz("packs") for _, x in Oferta.LICZBY do rowne(packs.karty[x.id].n.Visible, x.co == "sila", "zakaz: karta " .. x.id) end rowne(packs.zakaz.Visible, true, "zdanie o łapkach")
r:_kup("kula1") r:_kup("szczescie2") r:_kup("lapki3") ruch(2) rowne(#dziennik, ileOkien, "zakaz: nic nie wysyła") packs.karty.moc2.g.Activated:Fire() ruch(2) rowne(ost(), "kule kup moc2", "zakaz: siłę można kupić") M.PromptProductPurchaseFinished:Fire(7, 110, false)
r:zamknij() otworz() rowne(r.ktora, "strike", "zakaz: sklep zaczyna od pierwszej, która jest") stan({ losoweWolno = true, losoweZakaz = false }) r:_przejdz("orbs") rowne(orbs.dom.Visible and r.zakladki.orbs.Visible, true, "wszystko wraca") r:_przejdz("x2") rowne(x2.prz.szczescie2.n.Visible, true, "2X LUCK wraca") r:_przejdz("packs") rowne(packs.karty.lapki1.n.Visible and not packs.zakaz.Visible, true, "łapki wracają") r:zamknij()

-- NAGRODA ZA GRUPĘ. Gra jednej osoby, a nie grupy: COMING SOON, żadnej kropki
STUDIO = false
stan({ grupa = false, kule = 0 }) rowne(r.guzN.Visible, false, "gra bez grupy: przycisk SHOP nie woła") local free = otworz("free") rowne(r.freeN.Visible, false, "bez kropki") rowne(free.t.Text, "COMING SOON", "nie ma do czego dołączyć")
ileD = #dziennik free.g.Activated:Fire() ruch(2) rowne(#dziennik + grupa.okna, ileD, "nic nie wysyła") rowne(r.uwagaT.Text, "COMING SOON", "mówi dlaczego") r:zamknij()
-- gra grupy: „!” na SHOP, od razu FREE, po zajrzeniu już nie woła, a kropka na zakładce zostaje
game.CreatorType, game.CreatorId = Enum.CreatorType.Group, 4242
r.widzialFree = nil stan() rowne(r.guzN.Visible and r.guzNT.Text, "!", "SHOP woła") stan({ kule = 2 }) rowne(r.guzNT.Text, "2", "kule są ważniejsze") stan({ kule = 0 })
otworz() rowne(r.ktora, "free", "z „!” od razu FREE") rowne(r.freeN.Visible, true, "kropka na zakładce") rowne(free.t.Text, "JOIN AND CLAIM", "przycisk") r:zamknij() rowne(r.guzN.Visible, false, "kto zajrzał, tego już nie woła") otworz() rowne(r.ktora, "orbs", "następnym razem od kuli") rowne(r.freeN.Visible, true, "kropka zostaje")
-- zamknął okno Robloxa bez dołączenia
r:_przejdz("free") grupa.wynik = Enum.GroupMembershipStatus.None ileD = #dziennik free.g.Activated:Fire() free.g.Activated:Fire() ruch(5) rowne(grupa.okna, 1, "jedno okno mimo dwóch stuknięć") rowne(grupa.nr, 4242, "numer z gry, nie z kodu") rowne(free.t.Text, "ONE MOMENT", "okno otwarte")
ruch(70) rowne(#dziennik, ileD, "nie dołączył: serwer nic nie dostaje") rowne(r.uwagaT.Text, "JOIN THE GROUP TO GET THE GIFTS", "co zrobić") rowne(free.t.Text, "JOIN AND CLAIM", "przycisk wraca")
-- grupa przyjmuje dopiero po zgodzie
grupa.wynik = Enum.GroupMembershipStatus.JoinRequestPending odp = { true, { wynik = "czekam" } } free.g.Activated:Fire() ruch(75) rowne(ost(), "kule grupa", "serwer wie, że ma pamiętać") rowne(#dziennik, ileD + 1, "pyta raz") rowne(r.uwagaT.Text, "GIFTS COME WHEN THEY LET YOU IN", "wyjaśnia") rowne(r.gr, nil, "przycisk wolny")
-- dołączył: serwer widzi to dopiero po chwili
grupa.wynik = Enum.GroupMembershipStatus.Joined ileD = #dziennik free.g.Activated:Fire() ruch(65) rowne(free.t.Text, "CHECKING...", "sprawdza") ruch(60 * 7) tak(#dziennik >= ileD + 3 and #dziennik <= ileD + 4, "pyta co trzy sekundy: " .. #dziennik - ileD) rowne(free.dzieki.Visible, false, "nagroda dopiero od serwera")
stan({ grupa = true, premiaDo = 5000 + T + 1781 }) ruch(2) rowne(free.dzieki.Visible and not free.g.Visible, true, "podziękowanie") rowne(r.uwagaT.Text, "CAPTAIN CORGI JOINS YOUR TEAM!", "napis") rowne(free.karty[2].w[1].Text, "29:41 LEFT", "licznik") rowne(r.freeN.Visible, false, "kropka znika")
ileD = #dziennik ruch(60 * 10) rowne(#dziennik, ileD, "po nagrodzie już nie pyta") rowne(free.karty[2].w[1].Text, "29:31 LEFT", "licznik idzie") rowne(free.karty[2].w[2].Visible and free.karty[2].w[3].Visible, true, "licznik czeka, gdy gracza nie ma") stan({ premiaDo = 0 }) ruch(2) rowne(free.karty[2].w[1].Text, "ALL USED UP", "po czasie") rowne(free.karty[2].w[2].Visible or free.karty[2].w[3].Visible, false, "nie ma już na co czekać") free.g.Activated:Fire() ruch(5) rowne(#dziennik, ileD, "drugi raz się nie da")
-- serwer nie doczekał się, błąd okna, odmowa, sieć
stan({ grupa = false }) rowne(free.karty[2].w[2].Visible, true, "po resecie karta jest jak na początku") odp = { true, { wynik = "brak" } } free.g.Activated:Fire() ruch(75) rowne(r.uwagaT.Text, "CAN'T SEE YOU THERE YET. TRY AGAIN", "serwer nie widzi") rowne(free.t.Text, "JOIN AND CLAIM", "można jeszcze raz")
grupa.wynik = "blad" odp = { false, "Your bag is full. Make room first" } free.g.Activated:Fire() ruch(75) rowne(r.uwagaT.Text, "YOUR BAG IS FULL. MAKE ROOM FIRST", "powód od serwera, nawet gdy okno Robloxa nie działa") odp = function() error("sieć") end free.g.Activated:Fire() ruch(75) rowne(r.uwagaT.Text, "TRY AGAIN", "błąd sieci") rowne(r.gr, nil, "przycisk wolny")
-- pełny plecak: najpierw miejsce
odp, grupa.wynik = nil, Enum.GroupMembershipStatus.Joined stan({ plecak = pelny, zagroda = { {}, {}, {}, {}, {} } }) rowne(free.t.Text, "MAKE ROOM FIRST", "pełny plecak") local okien = grupa.okna free.g.Activated:Fire() ruch(5) rowne(grupa.okna, okien, "bez okna grupy") rowne(plecak, 2, "prowadzi do plecaka") rowne(r.otwarte, false, "sklep zamknięty") stan({ plecak = {}, zagroda = {} })
-- zamyka sklep w trakcie sprawdzania: nagroda przychodzi na ekran gry
odp = { true, { wynik = "czekam" } } otworz("free") free.g.Activated:Fire() ruch(70) r:zamknij() ruch(60) stan({ grupa = true, premiaDo = 5000 + T + 1800 }) rowne(krzyki[#krzyki], "CAPTAIN CORGI IS HERE!", "napis na ekranie gry") ileD = #dziennik ruch(60 * 8) rowne(#dziennik, ileD, "po nagrodzie nikt już nie pyta")
odp = nil stan({ grupa = false, premiaDo = 0 })
-- kto już jest w grupie, widzi samo CLAIM
do
	local s2 = setmetatable({ st = st, f = r.f, uwagaT = r.uwagaT, grNr = 0, _odswiez = function() end, _wolne = function() return 5 end }, { __index = r })
	grupa.jest = true
	local dom = B.ramka(nil, {}) local str2 = require(INT.RobuxStrony).FREE(s2, dom) str2.odswiez() rowne(str2.t.Text, "JOIN AND CLAIM", "jeszcze nie wiadomo") ruch(20) str2.odswiez() rowne(str2.t.Text, "CLAIM", "już w grupie")
end
-- plik w Studio, bez grupy: serwer daje nagrodę na próbę, bez okna
game.CreatorType, game.CreatorId, STUDIO = Enum.CreatorType.User, 0, true
okien = grupa.okna odp = { true, { wynik = "ok" } } otworz("free") rowne(free.t.Text, "JOIN AND CLAIM", "w Studio też") free.g.Activated:Fire() ruch(3) rowne(ost(), "kule grupa", "od razu serwer") rowne(grupa.okna, okien, "bez okna") odp = nil r:zamknij()

-- Studio bez numerów: ceny z oferty i zakup próbny przez serwer
numery() otworz("orbs") rowne(orbs.pacz.kula10.c.Text, ZNAK .. " 649", "cena proponowana") rowne(orbs.pacz.kula10.wT.Text, "SAVE 17%", "SAVE z oferty") rowne(orbs.pacz.kula5.wT.Text, "SAVE 11%", "SAVE 5")
ileOkien = #okna stan({ kule = 37 }) orbs.pacz.kula10.g.Activated:Fire() ruch(2) rowne(ost(), "kule proba kula10", "zakup próbny") rowne(#okna, ileOkien, "bez okna Robloxa") stan({ kule = 47 }) rowne(r.pokaz.ileK, 10, "10 kul") r.pokaz:zamknij()
r:_przejdz("packs") packs.karty.lapki3.g.Activated:Fire() ruch(2) rowne(ost(), "kule proba lapki3", "próbna paczka") stan({ kupione = { nr = 9, id = "lapki3", ile = 80000 } }) rowne(r.uwagaT.Text, "+80K PAWS!", "próbna doszła") rowne(packs.karty.moc2.wT.Text .. ", " .. packs.karty.moc3.wT.Text .. ", " .. packs.karty.lapki3.wT.Text, "SAVE 61%, SAVE 64%, SAVE 82%", "SAVE paczek z oferty") r:zamknij()

-- RUCH: światło jest najwyżej na jednym przycisku naraz, idzie od lewej do prawej, nie wychodzi z przycisku i omija szare; ikony przechylają się do 5°
local function blaski(s) local l = {} for i, x in s.swiatla do if x.o.Visible then table.insert(l, i) end end return l end
stan({ grupa = false, premiaDo = 0, przepustki = {}, kule = 0 })
for _, z in { "orbs", "strike", "packs", "x2", "free" } do
	local s = otworz(z)
	local kolejno, bylo, cisza, naj = {}, nil, 0, 0
	for _ = 1, 60 * 12 do
		ruch(1)
		local l = blaski(s)
		tak(#l <= 1, z .. ": światło na dwóch przyciskach naraz")
		if #l == 0 then cisza += 1 naj = math.max(naj, cisza) else cisza = 0 end
		if l[1] and l[1] ~= bylo then table.insert(kolejno, l[1]) end
		bylo = l[1]
		for _, x in s.swiatla do if x.o.Visible then tak(x.o.ClipsDescendants and x.o.Position.X.Offset + x.o.Size.X.Offset <= x.g.Size.X.Offset - 8 and x.o.Position.Y.Offset + x.o.Size.Y.Offset <= x.g.Size.Y.Offset - 8, z .. ": światło nie wychodzi z przycisku") rowne(x.n.Rotation, 0, "obróconego Roblox nie przytnie") end end
	end
	local czynne = 0 for _, x in s.swiatla do if x.czynny() and x.g.Visible then czynne += 1 end end
	tak(#kolejno >= 2 * czynne, z .. ": światło przeszło co najmniej dwa razy przez każdy przycisk: " .. #kolejno .. " na " .. czynne)
	if czynne > 1 then for i = 2, #kolejno do tak(kolejno[i] == kolejno[i - 1] + 1 or kolejno[i] < kolejno[i - 1], z .. ": po kolei") end end
	tak(naj >= 80, z .. ": potem jest przerwa: " .. naj)
	local function katy(o) if o:IsA("GuiObject") then tak(math.abs(o.Rotation) <= 5, z .. ": przechył " .. o.Name .. " " .. o.Rotation) end for _, d in o:GetChildren() do katy(d) end end katy(s.dom)
	r:zamknij()
end
-- szary przycisk (trwa inny zakup) nie świeci
otworz("packs") r:_kup("moc1") ruch(1) for _ = 1, 400 do ruch(1) rowne(#blaski(packs), 0, "w trakcie zakupu nic nie świeci") end r.czeka = nil r:_odswiez() r:zamknij()
-- bez animacji w ustawieniach Robloxa: wszystko stoi, światła nie ma; w zwykłym ruchu rusza się tylko ta zakładka, którą widać
local function gdzie(o, l) if o:IsA("GuiObject") then table.insert(l, ("%s %.3f %.3f %.3f %s"):format(o.Name, o.Position.X.Offset, o.Position.Y.Offset, o.Rotation, tostring(o.Visible))) end for _, d in o:GetChildren() do gdzie(d, l) end return l end
for _, z in { "orbs", "strike", "packs", "x2", "free" } do
	local s = otworz(z) ruch(30)
	local inne = {} for id, x in r.strony do if id ~= z then inne[id] = table.concat(gdzie(x.dom, {}), "|") end end
	local a = table.concat(gdzie(s.dom, {}), "|") ruch(17) tak(a ~= table.concat(gdzie(s.dom, {}), "|") or z == "strike", z .. ": rusza się")
	for id, x in r.strony do if id ~= z then rowne(table.concat(gdzie(x.dom, {}), "|") == inne[id], true, "schowana zakładka " .. id .. " stoi") end end
	GS.ReducedMotionEnabled = true ruch(1) a = table.concat(gdzie(s.dom, {}), "|") for _ = 1, 300 do ruch(1) rowne(#blaski(s), 0, z .. ": bez światła") end rowne(table.concat(gdzie(s.dom, {}), "|") == a, true, z .. ": bez animacji wszystko stoi") GS.ReducedMotionEnabled = false
	r:zamknij()
end

-- NAPISY: żaden nie wychodzi z karty, przycisku ani pola i nie wchodzi na sąsiedni; u nowego gracza, w środku gry i przy największych liczbach
local PISMO = 10.24 * 8 / 9
local function litery(o) -- → lewy, góra, prawy, dół samych liter w punktach ekranu
	local gr = o.FontFace.gruba
	local px = if o.TextScaled then math.min(o.Size.Y.Offset / B.WIERSZ, o.Size.X.Offset / math.max(1, B.szer(o.Text, 1, gr))) else o.TextSize / PISMO
	local w, h, sk = B.szer(o.Text, px, gr) + (if o.Text:find(ZNAK, 1, true) then 2.2 * px else 0), 5 * px * 8 / 9, o.AbsoluteSize.Y / o.Size.Y.Offset
	local p, r = o.AbsolutePosition, o.AbsoluteSize
	local x = if o.TextXAlignment == "TextXAlignment.Left" then p.X elseif o.TextXAlignment == "TextXAlignment.Right" then p.X + r.X - w * sk else p.X + (r.X - w * sk) / 2
	local y = p.Y + r.Y * 0.41
	return x, y - h * sk / 2, x + w * sk, y + h * sk / 2
end
local function napisyW(o, s, l, pole) -- pole: najbliższa karta, przycisk albo cała zakładka
	if not o.Visible then return l end
	if o._klasa == "TextLabel" and o.Text ~= "" then table.insert(l, { o, pole }) end
	local nowe = if o._klasa == "ImageLabel" or o._klasa == "ImageButton" then o else pole
	for _, d in o:GetChildren() do if d:IsA("GuiObject") then napisyW(d, s, l, nowe) end end
	return l
end
local par, KTO = 0, {
	{ "nowy", { najlepszy = 0, dochod = 0, sila = 0, bramka = "bramka01", poziom = 1, skille = {}, skill = "zwykly", kule = 0, grupa = false, but = "but01" } },
	{ "środek", { najlepszy = 270e3, dochod = 1450, sila = 1240000, bramka = "bramka05", poziom = 32, skille = { klebek = 1, lod = 1 }, kule = 12, grupa = true, premiaDo = 5000 + T + 1799 } },
	{ "wielki", { najlepszy = 8.888e17, dochod = 8.888e18, sila = 8.888e15, bramka = "bramka14", poziom = 188, skille = { final = 1 }, kule = 888, grupa = true, przepustki = { midas = true, szczescie2 = true } } },
	{ "zakaz", { losoweZakaz = true, losoweWolno = false } },
	{ "sprawdza kraj", { losoweZakaz = false, przepustki = {} } },
}
rozmiar(1280, 720, false)
local liczb = 0
for _, k in KTO do
	stan(k[2])
	for _, z in { "orbs", "strike", "packs", "x2", "free" } do
		if z == "orbs" and st.losoweZakaz then continue end
		local s = otworz(z) ruch(2)
		local l = napisyW(s.dom, s, {}, s.dom)
		tak(#l > 5, "napisy są")
		for i, a in l do
			local o, pole = a[1], a[2]
			if goly(o):find("%d") then liczb += 1 tak(not o.FontFace.gruba, k[1] .. ", " .. z .. ": liczba pogrubiona, a pogrubione 4 i M czyta się jak 9 i H: " .. goly(o)) end
			local x1, y1, x2_, y2 = litery(o)
			local p, q = pole.AbsolutePosition, pole.AbsoluteSize
			local W = k[1] .. ", " .. z .. ": „" .. goly(o) .. "” "
			tak(x1 >= p.X + 1 and x2_ <= p.X + q.X - 1, W .. ("wychodzi na bok: %.0f–%.0f z %.0f–%.0f"):format(x1, x2_, p.X, p.X + q.X))
			tak(y1 >= p.Y and y2 <= p.Y + q.Y, W .. "wychodzi w górę albo w dół")
			for j = i + 1, #l do
				local b1, c1, b2, c2 = litery(l[j][1]) par += 1
				tak(x1 >= b2 or b1 >= x2_ or y1 >= c2 or c1 >= y2, W .. "wchodzi na „" .. goly(l[j][1]) .. "”")
			end
		end
		r:zamknij()
	end
end
stan({ losoweWolno = true, losoweZakaz = false, przepustki = {}, kule = 0, najlepszy = 270e3 })
print("par napisów: " .. par) tak(liczb > 100, "liczby w oknie w ogóle sprawdzone: " .. liczb)
for _, y in packs.karty do tak(y.ile:FindFirstChildOfClass("UIStroke") ~= nil, "liczba na karcie ma ciemny obrys") end
-- najgorsze ciągi z czwórkami i M: mieszczą się na karcie i nie są mniejsze niż cena
do
	local prawdziwa, Str = require(INT.RobuxStrony).ile, require(INT.RobuxStrony)
	for _, z in { { 10.4e6, 41.7e6, 944e3 }, { 944e3, 1.49e12, 4.44e15 }, { 144.4e6, 444.4e12, 74.61e9 }, { 4000, 32000, 96000 } } do
		Str.ile = function(_, x) return z[tonumber(x.id:sub(-1))] end
		otworz("packs") ruch(2)
		for id, y in packs.karty do
			tak(litery(y.ile) >= y.n.AbsolutePosition.X and select(3, litery(y.ile)) <= y.n.AbsolutePosition.X + y.n.AbsoluteSize.X - 4, "mieści się na karcie: " .. goly(y.ile))
			local d = y.ile.TextSize / PISMO if y.ile.TextScaled then d = y.ile.Size.Y.Offset / B.WIERSZ end
			tak(d >= 4.5, "duże litery: " .. goly(y.ile) .. " " .. d)
		end
		r:zamknij()
	end
	Str.ile = prawdziwa
end
local Pokaz = require(INT.RobuxPokaz)
for _, id in { "kula1", "kula5", "kula10", "sila2", "szczescie2", "moc1", "midas" } do -- ceny z innych krajów bywają długie
	local z = if orbs.pacz[id] then "orbs" elseif x2.prz[id] then "x2" elseif packs.karty[id] then "packs" else "strike"
	otworz(z)
	local w, y = r.wpisy[id], orbs.pacz[id] or x2.prz[id] or packs.karty[id] or strike
	for _, c in { 1, 9999, 123456 } do w.cena = c r:_odswiez() rowne(Pokaz.szerCeny(y.c.Text, y.c.TextSize / PISMO) <= y.c.Size.X.Offset, true, "cena w przycisku " .. id .. " " .. c) end
	r:zamknij()
end

-- każdy ekran: okno mieści się razem z przyciskiem zamykania, a najważniejsze przyciski są na kciuk
for _, e in { { 667, 375, true }, { 844, 390, true }, { 932, 430, true }, { 1024, 768, true }, { 1280, 720, false }, { 1920, 1080, false } } do
	local sk = rozmiar(e[1], e[2], e[3])
	local s = r.sk.Scale
	rowne(992 * s * sk <= PG.Crycket11.AbsoluteSize.X + 0.5 and 464 * s * sk <= PG.Crycket11.AbsoluteSize.Y + 0.5, true, "okno mieści się na " .. e[1])
	rowne(960 * r.pokaz.sk.Scale * sk <= PG.Crycket11.AbsoluteSize.X + 0.5 and 470 * r.pokaz.sk.Scale * sk <= PG.Crycket11.AbsoluteSize.Y + 0.5, true, "pokaz mieści się na " .. e[1])
	if e[3] then
		for z, g in { orbs = orbs.pacz.kula1.g, strike = strike.pokaz, strike2 = strike.g, packs = packs.karty.lapki3.g, free = free.g } do
			local p = g:FindFirstChild("Palec") or g
			tak(p.AbsoluteSize.Y >= 43.5 and p.AbsoluteSize.X >= 43.5, ("przycisk %s na kciuk na %d: %.0f"):format(z, e[1], p.AbsoluteSize.Y))
		end
	end
end

-- wchodzenie w kółko nie zostawia śmieci
for _ = 1, 2 do for _, z in { "orbs", "strike", "packs", "x2", "free" } do otworz(z) ruch(5) r:zamknij() end end
mial = ileObiektow() for _ = 1, 5 do for _, z in { "orbs", "strike", "packs", "x2", "free" } do otworz(z) ruch(5) r:_odswiez() r:zamknij() end end rowne(ileObiektow(), mial, "zakładki nie zostawiają obiektów")

-- pad: w każdej zakładce coś jest zaznaczone, L1 i R1 chodzą dookoła
rozmiar(1280, 720, false, true) stan({ kule = 5, grupa = false }) r.widzialFree = true otworz() rowne(GS.SelectedObject, orbs.otw[1].g, "pad: OPEN 1") rowne(r.guzKl.Visible, false, "pad: bez litery klawisza")
KON.Robux.Prawo.Pressed:Fire() rowne(GS.SelectedObject, strike.g, "pad: cena strzału") KON.Robux.Prawo.Pressed:Fire() rowne(GS.SelectedObject, packs.karty.moc1.g, "pad: pierwsza paczka") KON.Robux.Prawo.Pressed:Fire() rowne(GS.SelectedObject, x2.prz.sila2.g, "pad: przepustki") KON.Robux.Prawo.Pressed:Fire() rowne(GS.SelectedObject, free.g, "pad: nagroda")
KON.Robux.Prawo.Pressed:Fire() rowne(r.ktora, "orbs", "pad: z ostatniej na pierwszą") KON.Robux.Lewo.Pressed:Fire() rowne(r.ktora, "free", "pad: i z powrotem") stan({ grupa = true }) r:_zaznacz() rowne(GS.SelectedObject, r.zakladki.free, "pad: po odebraniu zostaje zakładka")
r:_przejdz("x2") x2.prz.szczescie2.d.Activated:Fire() rowne(GS.SelectedObject, r.detO.wroc, "pad: DETAILS") KON.Robux.Prawo.Pressed:Fire() rowne(r.ktora, "x2", "pad: pod DETAILS zakładki stoją") KON.Robux.Zamknij.Pressed:Fire() rowne(GS.SelectedObject, x2.szczegoly, "pad: z powrotem na DETAILS")
r:_przejdz("orbs") wynik({ "panda" }, 3) r:_otworzKule(1) ruch(2) r.pokaz:pomin() rowne(GS.SelectedObject, r.pokaz.dalej, "pad: OPEN MORE") r.pokaz:zamknij() rowne(GS.SelectedObject ~= nil, true, "pad: po pokazie") ruch() r:zamknij() rowne(GS.SelectedObject, nil, "pad: po zamknięciu nic") odp = nil

-- LICZNIK 2X LUCK na ekranie gry: tylko dopóki działa, na placu i na boisku, na żadnym ekranie nie stoi na niczym innym
local function pole(o) local p, q = o.AbsolutePosition, o.AbsoluteSize return p.X, p.Y, p.X + q.X, p.Y + q.Y end
stan({ grupa = true, premiaDo = 5000 + T + 1781 })
local ig = Interfejs.robux -- sklep, który zbudował sam interfejs gry: jego przycisk ustawia Hud.uloz (r zbudował ten test)
r:pokazGuzik(false)
for _, e in { { 568, 320, true }, { 667, 375, true }, { 844, 390, true }, { 932, 430, true }, { 1024, 768, true }, { 1024, 600, false }, { 1280, 720, false }, { 1366, 768, false }, { 1920, 1080, false } } do
	rozmiar(e[1], e[2], e[3])
	for _, g in { "lobby", "boisko" } do
		Interfejs.ekran("") Interfejs.ekran(g)
		st.premiaDo = 5000 + T + 1781 Interfejs.stan(st, st)
		klatki(40)
		rowne(PG.Crycket11.Bohater.Visible, g == "lobby", "licznik nagród na placu")
		rowne(hud.premiaO.Visible, true, "licznik widać: " .. g) tak(hud.premiaT.Text == "29:41" or hud.premiaT.Text == "29:40", "czas " .. hud.premiaT.Text)
		local a1, b1, a2, b2 = pole(hud.premiaO)
		a2 = a1 + (a2 - a1) * 150 / 160
		tak(a1 >= 0 and b1 >= 0, "licznik na ekranie")
		for _, o in { hud.monetyO, hud.silaO, hud.plecakO, hud.indexO, ig.guz, if g == "boisko" then hud.domO else ig.guz, hud.slotyO, hud.radaT, if g == "lobby" then PG.Crycket11.Bohater else ig.guz } do -- na boisku licznik nagród stoi tylko po golu: jego miejsce sprawdza ekran_bohater_test
			local c1, d1, c2, d2 = pole(o)
			tak(a2 <= c1 + 0.5 or c2 <= a1 + 0.5 or b2 <= d1 + 0.5 or d2 <= b1 + 0.5, ("licznik wchodzi na %s: %d × %d, %s"):format(o.Name, e[1], e[2], g))
		end
	end
end
st.premiaDo = 0 Interfejs.stan(st, st) klatki(2) rowne(hud.premiaO.Visible, false, "po czasie licznik znika")

-- PRZYCISK SHOP: na placu i na boisku otwiera sklep klawiszem i palcem, w scenach go nie ma; co kilka sekund przebiega po nim światło
rozmiar(1280, 720, false)
local palce = {} for _, b in ig.kG.Otworz:GetChildren() do if b.UIButton then palce[b.UIButton] = true end end
rowne(palce[ig.guz] and palce[ig.guz.Palec], true, "palec na przycisku i na polu dookoła otwiera sklep")
for _, g in { "lobby", "boisko" } do
	Interfejs.ekran("") Interfejs.ekran(g) klatki(30)
	rowne(ig.guz.Visible and ig.kG.Enabled, true, g .. ": przycisk i klawisz")
	ig.zmiana = nil ig.kG.Otworz.Pressed:Fire() klatki(2) rowne(ig.otwarte and Interfejs.wOknie() and not ig.guz.Visible, true, g .. ": klawisz otwiera, gra stoi") klatki(20)
	ig.zmiana = nil ig.k.Zamknij.Pressed:Fire() klatki(20) rowne(not ig.otwarte and ig.guz.Visible, true, g .. ": po zamknięciu przycisk wraca")
	ig.zmiana = nil ig:otworz() klatki(20)
	Interfejs.ekran("scena") klatki(2) rowne(ig.otwarte or ig.guz.Visible or ig.kG.Enabled, false, g .. ": scena zamyka sklep i chowa przycisk") Interfejs.ekran(g) klatki(20)
	local swieci, byl, razy = 0, false, 0
	for _ = 1, 60 * 12 do klatki(1) local o = ig.guz.Blask.Visible if o then swieci += 1 if not byl then razy += 1 end end byl = o end
	tak(razy >= 2 and razy <= 4 and swieci < 60 * 2, g .. ": światło kilka razy na 12 sekund, a nie bez przerwy: " .. razy .. ", klatek " .. swieci)
end
GS.ReducedMotionEnabled = true for _ = 1, 60 * 8 do klatki(1) rowne(ig.guz.Blask.Visible, false, "ograniczony ruch: bez światła") end GS.ReducedMotionEnabled = false
print("TEST OK")
