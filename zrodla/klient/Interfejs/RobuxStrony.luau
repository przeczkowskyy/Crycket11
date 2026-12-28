-- Zakładki STRIKE, PACKS i FREE sklepu za Robux oraz ruch wspólny dla całego okna: światło na przyciskach i kołysanie ikon. Samo okno, zakupy i zakładki ORBS i 2X: Robux.luau.
--   str = S.STRIKE(s, r) | S.PACKS(s, r) | S.FREE(s, r)     s: sklep (Robux), r: pole zakładki 936 × 392; nic się nie przewija
--   str: { odswiez(), klatka(t), wybor() → co zaznaczyć na padzie, swiatla = { S.swiatlo(…), … }, wstecz() → true, gdy miało co zamknąć | nil, schowaj() | nil, kupiono(id) | nil }
-- Zakładka buduje się przy pierwszym wejściu, a odświeża się i rusza tylko ta, którą widać.
-- Ruch to czysta funkcja czasu t w sekundach; t = 0 (gracz wyłączył animacje w ustawieniach Robloxa) znaczy: wszystko stoi, światła nie ma.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Baner = require(script.Parent:WaitForChild("RobuxBaner"))
local Pokaz = require(script.Parent:WaitForChild("RobuxPokaz"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local UO, US, V2, RGB = UDim2.fromOffset, UDim2.fromScale, Vector2.new, Color3.fromRGB
local sin, min, max, floor = math.sin, math.min, math.max, math.floor
local skrot, obraz, guzik, daj = Liczby.skrot, Pokaz.obraz, Pokaz.guzik, Pokaz.daj
local LS, LW = 936, 392
local PISMO = 10.24 * B.WIERSZ / 12.5 -- TextSize na jeden Px, jak w B.rowny
local BRZOSKWINIA = RGB(255, 214, 160) -- KICK POWER ma tę samą barwę co na ekranie gry
local S = {}

---------------------------------------------------------------- napisy
function S.wiersze(tekst, szer, px) -- łamie tekst na wiersze tej szerokości
	local w, b = {}, ""
	for s in tekst:gmatch("%S+") do
		local n = if b == "" then s else b .. " " .. s
		if b ~= "" and B.szer(n, px) > szer then
			table.insert(w, b)
			b = s
		else
			b = n
		end
	end
	if b ~= "" then table.insert(w, b) end
	return w
end
-- LICZBY W TYM OKNIE SĄ ZAWSZE ZWYKŁĄ GRUBOŚCIĄ (bez `Grube`), najwyżej większe: w pogrubionej czcionce „+10.4M” czyta się jak „+10.9H”, a tu chodzi o prawdziwe pieniądze
function S.px(tekst, px, szer) -- największe litery, najwyżej px, przy których napis mieści się w polu
	while px > 2.4 and Pokaz.szerCeny(tekst, px) > szer - 10 do px -= 0.25 end
	return px
end
-- napis z B.rowny, który nie może wyjść z pola: za długi dostaje mniejsze litery. liczba: K, M, B na złoto
function S.wpisz(n, tekst, px, szer, liczba)
	px = S.px(tekst, px, szer)
	n.TextSize, n.UIStroke.Thickness = PISMO * px, px * 8 / 9
	if liczba then B.pisz(n, tekst) else n.Text = tekst end
end
-- w dół do trzech cyfr: krótsza na karcie, a serwer i tak daje nie mniej
function S.okragla(n)
	local d = 10 ^ max(0, floor(math.log10(max(1, n)) + 1e-9) - 2)
	return floor(n / d + 1e-9) * d
end
function S.zegar(sekundy) -- 1781 → „29:41”
	local s = max(0, math.ceil(sekundy))
	return ("%d:%02d"):format(s // 60, s % 60)
end
function S.zostalo(st) -- ile sekund działa jeszcze darmowe 2X LUCK
	return if (st.premiaDo or 0) > 0 then max(0, st.premiaDo - workspace:GetServerTimeNow()) else 0
end

---------------------------------------------------------------- ruch
-- jedno światło biegnie po przyciskach zakładki od lewej do prawej, z jednego na następny, a potem robi przerwę. Szary przycisk omija
local PREDKOSC, PRZERWA, PAS = 700, 1.4, 48 -- jednostek na sekundę; sekund ciszy; szerokość światła
function S.swiatlo(g, czynny) -- g: przycisk, czynny() → czy teraz da się go nacisnąć
	local w, h = g.Size.X.Offset, g.Size.Y.Offset
	local o = B.ramka(g, { Name = "Blask", Position = UO(8, 12), Size = UO(w - 16, h - 20), ClipsDescendants = true, Visible = false, ZIndex = 2 }) -- samo pole przycisku, bez wypustek i dolnych klocków
	return { g = g, o = o, czynny = czynny, szer = w - 16, n = obraz(o, "blask", { Name = "Swiatlo", ImageTransparency = 0.25 }), y = (h - 20) / 2 }
end
function S.swiec(lista, t, przerwa)
	local droga = 0
	for _, x in lista do
		x.od = nil
		if x.g.Visible and x.czynny() then
			x.od = droga
			droga += x.szer + PAS
		end
	end
	local d = if t > 0 and droga > 0 then t % (droga / PREDKOSC + (przerwa or PRZERWA)) * PREDKOSC else -1
	for _, x in lista do
		local u = if x.od then d - x.od else -1
		x.o.Visible = u >= 0 and u < x.szer + PAS
		if x.o.Visible then x.n.Position = UO(4 * floor(u / 4) - PAS / 2, x.y) end -- co piksel rysunku
	end
end
function S.kolysz(n, x, y, nr, t) -- ikona unosi się o 3 jednostki i przechyla do 4°, każda w swoim rytmie
	if t == 0 then
		n.Position, n.Rotation = UO(x, y), 0
	else
		n.Position, n.Rotation = UO(x, y + 3 * sin(t * (1.5 + 0.13 * nr) + nr)), 4 * sin(t * (1.0 + 0.11 * nr) + 2.3 * nr)
	end
end

---------------------------------------------------------------- PACKS: siła i łapki; liczba na karcie rośnie z graczem (Wzory.paczka)
local PACZKA = {
	sila = { rzad = 0, karta = "karta_moc", film = "piorun", co = "KICK POWER", skad = "OF TRAINING", barwa = BRZOSKWINIA, tytul = B.BIEL },
	monety = { rzad = 1, karta = "karta_lapki", film = "moneta", co = "PAWS", skad = "OF YOUR PEN", barwa = B.ZLOTO, tytul = B.ATRAMENT },
}
function S.ile(st, x) -- ile stoi na karcie: o tyle urośnie POWER na ekranie gry albo tyle dojdzie łapek
	local ile = Wzory.paczka(st, x)
	return S.okragla(if x.co == "sila" then Wzory.mocPaczki(st, ile) else ile)
end
-- „= 1 HOUR”, „= 8 HOURS”, „= 2 DAYS”; paczka mniejsza przez drugą bramę mówi swój prawdziwy czas, w dół: „= 2.9 HOURS”, „= 47 MINUTES”. wiecej (pusta zagroda, daje podłoga): „1+ HOURS”
local function czas(minuty, wiecej)
	minuty += 1e-6 -- dzielenie gubi ostatnie cyfry, a 59,999… to godzina
	local n, co = 60 * minuty, "SECOND"
	if minuty >= 1440 then n, co = minuty / 1440, "DAY" elseif minuty >= 60 then n, co = minuty / 60, "HOUR" elseif minuty >= 1 then n, co = minuty, "MINUTE" end
	n = if minuty >= 60 and n < 10 then floor(10 * n) / 10 else max(1, floor(n))
	return (if wiecej then n .. "+ " else "= " .. n .. " ") .. co .. (if n == 1 and not wiecej then "" else "S")
end
local CYFRY, NA_CYFRY = 6.5, 194 -- największe litery liczby na karcie i miejsce na nią
function S.PACKS(s, r)
	local str = { swiatla = {}, karty = {} }
	local wRzedzie = {}
	for i, x in Oferta.LICZBY do
		local c = PACZKA[x.co]
		local kol = wRzedzie[x.co] or 0
		wRzedzie[x.co] = kol + 1
		local n = obraz(r, c.karta, { Name = "Paczka_" .. x.id, AnchorPoint = V2(0, 0), Position = UO(316 * kol, 200 * c.rzad), Size = UO(304, 188), ZIndex = 2 })
		local y = { x = x, n = n, nr = i, ik = obraz(n, x.id, { Name = "Ikona", Position = UO(58, 82), ZIndex = 3 }) }
		B.napis(n, { Name = "Nazwa", Text = x.nazwa, Px = 3, Do = "Left", Obrys = 0, TextColor3 = c.tytul, Position = UO(14, 25), ZIndex = 3 })
		y.ile = B.rowny(n, { Name = "Ile", Text = "", Px = CYFRY, Do = "Left", Szer = 190, Position = UO(110, 52), ZIndex = 3 })
		y.film = Baner.film(n, c.film, { Name = "Film", Position = UO(128, 80), Size = UO(32, 32), ZIndex = 3 })
		B.rowny(n, { Name = "Co", Text = c.co, Px = 3, Do = "Left", TextColor3 = c.barwa, Position = UO(147, 80), ZIndex = 3 })
		y.skad = {}
		for q = 1, 2 do y.skad[q] = B.rowny(n, { Name = "Skad" .. q, Text = if q == 2 then c.skad else "", Px = 3, Szer = 184, Do = "Left", TextColor3 = B.LILA, Position = UO(116, 82 + 18 * q), ZIndex = 3 }) end
		y.g = guzik(n, "guzG_60", { Name = "Kup", Position = UO(152, 156), ZIndex = 4 })
		y.szer = y.g.Size.X.Offset - 16
		y.c = B.rowny(y.g, { Name = "Cena", Text = "", Px = 4, Szer = y.szer, Position = US(0.5, 0.53), ZIndex = 8 })
		B.palec(y.g, 0, 72)
		B.klik(y.g, function() s:_kup(x.id) end)
		if kol > 0 then
			y.w = obraz(n, "wstazka", { Name = "Oszczedzasz", Position = UO(238, 20), ZIndex = 5, Visible = false })
			y.wT = B.napis(y.w, { Name = "Napis", Text = "", Px = 3, Szer = 108, Obrys = 0, Position = US(0.52, 0.54) })
		end
		str.karty[x.id] = y
		table.insert(str.swiatla, S.swiatlo(y.g, function() return y.czynny and n.Visible end))
	end
	-- zakaz płatnego losowania w kraju gracza: za łapki kupuje się notatniki, więc łapek tam nie sprzedajemy
	local z = obraz(r, "mata", { Name = "Zakaz", Position = UO(LS / 2, 292), Visible = false, ZIndex = 2 })
	B.napis(z, { Name = "Napis", Text = "PAW PACKS ARE NOT OFFERED IN YOUR REGION.", Px = 3, Szer = 680, TextColor3 = B.LILA, Position = US(0.5, 0.52) })
	str.zakaz = z
	local pierwsza = {} -- najmniejsza paczka każdego rodzaju: od niej liczy się oszczędność
	for _, x in Oferta.LICZBY do pierwsza[x.co] = pierwsza[x.co] or x end
	function str.odswiez()
		local st = s.st
		z.Visible = s.zakaz == true
		local px = { sila = CYFRY, monety = CYFRY } -- liczby w jednym rzędzie mają litery tej samej wielkości
		for _, y in str.karty do
			y.liczba = "+" .. skrot(S.ile(st, y.x))
			px[y.x.co] = min(px[y.x.co], S.px(y.liczba, CYFRY, NA_CYFRY))
		end
		for id, y in str.karty do
			local x = y.x
			y.n.Visible = not (s.zakaz and x.losowe)
			local naprawde = Wzory.paczka(st, x)
			S.wpisz(y.ile, y.liczba, px[x.co], NA_CYFRY, true)
			y.skad[1].Text = czas(Wzory.minutyPaczki(st, x), x.podloga ~= nil and naprawde <= x.podloga) -- podłoga daje więcej, niż gracz zarobiłby w tym czasie
			local t, czynny = s:_cenaTekst(id)
			S.wpisz(y.c, t, 4, y.szer)
			y.czynny = czynny
			daj(y.g, if s:_szary(id) then "guzS_60" else "guzG_60")
			if y.w then
				local o = s:_taniej(id, pierwsza[x.co].id, naprawde, Wzory.paczka(st, pierwsza[x.co]))
				y.w.Visible = o ~= nil
				if o then y.wT.Text = "SAVE " .. o .. "%" end
			end
		end
	end
	function str.klatka(t)
		for _, y in str.karty do
			if not y.n.Visible then continue end
			S.kolysz(y.ik, 58, 82, y.nr, t)
			y.film:klatka(if t == 0 then 0 else t + 0.37 * y.nr) -- monety i pioruny nie kręcą się równo jak na komendę
		end
	end
	function str.wybor() return str.karty[Oferta.LICZBY[1].id].g end
	function str.kupiono(id) B.podskok(str.karty[id].ik, 1.5) end
	return str
end

---------------------------------------------------------------- STRIKE: strzał premium
for _, p in Oferta.PRZEPUSTKI do if p.skill then S.premium = p break end end -- przepustka, która jest strzałem; bez niej zakładki nie ma
local KINO = 6 -- tyle sekund WATCH pokazuje sam baner na całym polu, gdy gra nie może zagrać prawdziwego strzału
function S.STRIKE(s, r)
	local p = S.premium
	local k = Katalog.wg.SKILLE[p.skill]
	local str = { swiatla = {} }
	local ban = Baner.nowy(r, p.skill, LS, 224, { napis = true }) -- nazwę strzału z klocków rysuje sam baner
	str.baner = ban
	local g = B.ramka(r, { Name = "Napisy", Size = UO(LS, 224), ZIndex = 3 })
	B.rowny(g, { Name = "Zawsze", Text = "PREMIUM STRIKE, YOURS FOREVER", Px = 3, Do = "Left", TextColor3 = B.ZLOTO, Position = UO(24, 152) })
	for i, w in S.wiersze(("ALWAYS AS LUCKY AS YOUR BEST STRIKE, AND %sX STRONGER."):format(tostring(Katalog.PREMIUM)), 424, 3) do
		B.rowny(g, { Name = "Opis" .. i, Text = w, Px = 3, Do = "Left", Position = UO(24, 154 + 20 * i) })
	end

	local dol = B.ramka(r, { Name = "Dol", Position = UO(0, 224), Size = UO(LS, LW - 224), ZIndex = 2 })
	str.pola = {}
	for i, w in { { "LUCK", B.ZIELEN }, { "POWER", BRZOSKWINIA } } do
		local n = obraz(dol, "skrytka", { Name = "Pole_" .. w[1], AnchorPoint = V2(0, 0), Position = UO(36 + 212 * (i - 1), 26) })
		B.napis(n, { Name = "Tytul", Text = w[1], Px = 3, Szer = 180, Position = UO(100, 21), TextColor3 = w[2], ZIndex = 2 })
		local y = { ile = B.rowny(n, { Name = "Ile", Text = "", Px = 7, Szer = 184, Position = UO(100, 48), ZIndex = 2 }) }
		for q = 1, 2 do y[q] = B.rowny(n, { Name = "Skad" .. q, Text = "", Px = 3, Szer = 184, TextColor3 = B.LILA, Position = UO(100, 59 + 18 * q), ZIndex = 2 }) end
		str.pola[i] = y
	end
	local X = 704 -- środek prawej kolumny
	str.g = guzik(dol, "kup10", { Name = "Kup", Position = UO(X, 50), ZIndex = 3 })
	local szer = str.g.Size.X.Offset - 16
	str.c = B.rowny(str.g, { Name = "Cena", Text = "", Px = 6, Szer = szer, Position = UO(str.g.Size.X.Offset / 2, 40), ZIndex = 8 })
	B.klik(str.g, function() s:_kup(p.id) end)
	if p.potem then -- promocja na start: procent z naszych cen, bo w innym kraju obie są niższe tak samo
		str.w = obraz(dol, "wstazka", { Name = "Promocja", Position = UO(X + 132, 17), ZIndex = 5, Visible = false })
		B.napis(str.w, { Name = "Napis", Text = floor(100 * (1 - p.robux / p.potem) + 1e-6) .. "% OFF", Px = 3, Szer = 108, Obrys = 0, Position = US(0.52, 0.54) })
		str.potem = B.rowny(dol, { Name = "Potem", Text = "", Px = 3, Szer = 330, TextColor3 = B.ZLOTO, Position = UO(X, 99), ZIndex = 3 })
	end
	str.ma = B.ramka(dol, { Name = "Mam", AnchorPoint = V2(0.5, 0.5), Position = UO(X, 20), Size = UO(170, 32), Visible = false, ZIndex = 3 })
	B.obraz(str.ma, "ptaszek_m", { Position = UO(30, 16) })
	B.napis(str.ma, { Name = "Napis", Text = "OWNED", Px = 4, TextColor3 = B.ZIELEN, Position = UO(106, 17) })
	str.zal = guzik(dol, "guzG_60", { Name = "Zaloz", Position = UO(X, 64), Visible = false, ZIndex = 3 })
	str.zalT = B.napis(str.zal, { Name = "Napis", Text = "EQUIP", Px = 4, Szer = 224, Position = US(0.5, 0.53), ZIndex = 8 })
	B.palec(str.zal, 0, 68)
	B.klik(str.zal, function()
		if str.zaklada or s.st.skill == p.skill then return end
		str.zaklada = true
		str.odswiez()
		task.spawn(function()
			local bezBledu, ok, x = pcall(s.f.akcja, "zaloz", "skille", p.skill)
			str.zaklada = false
			str.odswiez()
			if bezBledu and ok then s:powiedz(p.nazwa .. " is on your paw!", B.ZIELEN) else s:powiedz(if bezBledu and type(x) == "string" then x else "Try again", B.CZERWIEN) end
		end)
	end)
	str.pokaz = guzik(dol, "guzB_60", { Name = "Pokaz", Position = UO(X, 133), ZIndex = 3 })
	B.napis(str.pokaz, { Name = "Napis", Text = "WATCH", Px = 4, Szer = 224, Position = US(0.5, 0.53), ZIndex = 8 })
	B.palec(str.pokaz, 0, 68)
	-- WATCH: prawdziwy strzał (f.strzal zamyka sklep i gra scenę), a gdy go nie ma, sam baner na całym polu
	local zaslona = B.nowy("TextButton", { Name = "Kino", Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Selectable = false, Size = US(1, 1), Visible = false, ZIndex = 5 }, r)
	local function kino(tak)
		str.kinoOd = if tak then os.clock() else nil
		dol.Visible, g.Visible, zaslona.Visible = not tak, not tak, tak
		ban:dopasuj(LS, if tak then LW else 224)
	end
	str.kino = kino
	B.klik(str.pokaz, function() if not (s.f.strzal and s.f.strzal(p.skill)) then kino(true) end end)
	zaslona.Activated:Connect(function() kino(false) end)

	table.insert(str.swiatla, S.swiatlo(str.g, function() return str.czynny end))
	table.insert(str.swiatla, S.swiatlo(str.zal, function() return str.zakladalny end))
	function str.odswiez()
		local st = s.st
		local szczescie, sila = Wzory.strzal(st, p.skill)
		local a, b = str.pola[1], str.pola[2]
		local t1, t2 = "x" .. (if szczescie < 1000 then tostring(szczescie) else skrot(szczescie)), "+" .. skrot(sila)
		local px = min(S.px(t1, 7, 186), S.px(t2, 7, 186)) -- obie liczby tej samej wielkości
		S.wpisz(a.ile, t1, px, 190, true)
		S.wpisz(b.ile, t2, px, 190, true)
		a[1].Text, a[2].Text = "LIKE YOUR", "BEST STRIKE"
		b[1].Text = if sila > k.sila then tostring(Katalog.PREMIUM) .. "X YOUR" else "GROWS WITH" -- na początku stoi najmniejsza siła z katalogu, a nie wielokrotność
		b[2].Text = if sila > k.sila then "BEST STRIKE" else "YOUR STRIKES"
		local ma = Wzory.maSkill(st, k)
		str.g.Visible, str.ma.Visible, str.zal.Visible = not ma, ma, ma
		local t, czynny = s:_cenaTekst(p.id)
		S.wpisz(str.c, t, 6, szer)
		str.czynny = czynny
		if p.potem then
			local w = s.wpisy[p.id]
			local jest = not ma and w.stan == "gotowe" and type(w.cena) == "number" and w.cena < p.potem -- zapomniana promocja: cena w Creator Hub wróciła, napis znika sam
			str.w.Visible, str.potem.Visible = jest, jest
			str.potem.Text = if jest and w.cena == p.robux then "LAUNCH PRICE, " .. p.potem .. " LATER" else "LAUNCH PRICE" -- w innym kraju późniejszej ceny nie znamy
		end
		daj(str.g, if s:_szary(p.id) then "kup10S" else "kup10")
		local na = st.skill == p.skill
		str.zakladalny = not na and not str.zaklada
		str.zalT.Text = if na then "EQUIPPED" elseif str.zaklada then "..." else "EQUIP"
		daj(str.zal, if str.zakladalny then "guzG_60" else "guzS_60")
	end
	function str.klatka(t)
		ban:klatka(t)
		if str.kinoOd and os.clock() - str.kinoOd > KINO then kino(false) end
	end
	function str.wybor() return if str.kinoOd then nil elseif str.g.Visible then str.g else str.zal end
	function str.wstecz()
		if not str.kinoOd then return false end
		kino(false)
		return true
	end
	function str.schowaj() if str.kinoOd then kino(false) end end
	function str.kupiono() B.podskok(str.ma, 1.4) end
	return str
end

---------------------------------------------------------------- FREE: nagroda za dołączenie do grupy, która jest właścicielem gry
local PYTAJ_CO, PYTAN = 3, 25 -- co tyle sekund pytamy serwer, czy już widzi gracza w grupie; sam sprawdza przez ok. 70 s
-- → numer grupy; 0: plik w Studio bez grupy, serwer daje wtedy nagrodę na próbę; nil: gra nie należy do grupy, więc nagrody nie ma
function S.grupa()
	if game.CreatorType == Enum.CreatorType.Group then return game.CreatorId end
	return if game:GetService("RunService"):IsStudio() then 0 else nil
end
local function sprawdzaj(s, nr) -- → co powiedzieć graczowi, barwa; nil: nagroda już jest albo pyta ktoś nowszy
	for _ = 1, PYTAN do
		local bezBledu, ok, x = pcall(s.f.akcja, "kule", "grupa")
		if s.grNr ~= nr then return nil end
		if not bezBledu or not ok or type(x) ~= "table" then return if type(x) == "string" then x else "Try again", B.CZERWIEN end
		if x.wynik == "ok" then return nil end
		if x.wynik == "brak" then return "Can't see you there yet. Try again", B.ZLOTO end
		task.wait(PYTAJ_CO)
		if s.grNr ~= nr then return nil end
	end
	return "Your gifts are on the way", B.ZLOTO
end
local function dolacz(s)
	if s.gr or s.st.grupa ~= false then return end
	local id = S.grupa()
	if not id then return s:powiedz("Coming soon", B.ZLOTO) end
	if s:_wolne() < 1 then return s:_doPlecaka() end
	local nr = (s.grNr or 0) + 1
	s.grNr, s.gr = nr, if id == 0 then "sprawdza" else "okno"
	s:_odswiez()
	task.spawn(function()
		local tekst, barwa
		if id ~= 0 then
			local G = game:GetService("GroupService")
			local ok, w = pcall(G.PromptJoinAsync, G, id) -- czeka, aż gracz zamknie okno Robloxa
			if s.grNr ~= nr then return end
			if ok and w == Enum.GroupMembershipStatus.None then
				tekst, barwa = "Join the group to get the gifts", B.BIEL
			elseif ok and w == Enum.GroupMembershipStatus.JoinRequestPending then
				pcall(s.f.akcja, "kule", "grupa") -- serwer zapamięta prośbę i sprawdzi sam, także przy następnym wejściu do gry
				tekst, barwa = "Gifts come when they let you in", B.ZLOTO
			else
				s.gr = "sprawdza"
				s:_odswiez()
			end
		end
		if not tekst then tekst, barwa = sprawdzaj(s, nr) end
		if s.grNr ~= nr then return end
		s.gr = nil
		s:_odswiez()
		if tekst then s:powiedz(tekst, barwa) end
	end)
end
function S.FREE(s, r)
	local pet = Katalog.wg.PETY[Oferta.GRUPA.zwierzak]
	local str = { swiatla = {} }
	local ban = Baner.nowy(r, "grupa", LS, 168)
	local g = B.ramka(r, { Name = "Napisy", Size = UO(LS, 168), ZIndex = 3 })
	str.napisy = {}
	for i, w in { { 4, 34, B.ZLOTO, false }, { 7, 78, B.BIEL, true }, { 7, 122, B.BIEL, true } } do
		str.napisy[i] = B.rowny(g, { Name = "Tytul" .. i, Text = "", Px = w[1], Grube = w[4], Szer = 420, Do = "Left", TextColor3 = w[3], Position = UO(24, w[2]) })
	end
	local function karta(i, ikona, tytul, wl)
		local n = obraz(r, "karta_grupa", { Name = "Prezent" .. i, AnchorPoint = V2(0, 0), Position = UO(472 * (i - 1), 176), Size = UO(464, 132), ZIndex = 2 })
		local y = { n = n, ik = obraz(n, ikona, { Name = "Ikona", Position = UO(70, 68), ZIndex = 3 }), w = {} }
		B.rowny(n, { Name = "Nazwa", Text = tytul, Px = 4, Do = "Left", Position = UO(150, 29), ZIndex = 3 })
		for q = 1, 3 do y.w[q] = B.rowny(n, { Name = "Wiersz" .. q, Text = "", Px = 3, Szer = 306, Do = "Left", TextColor3 = B.LILA, Position = UO(150, 33 + 21 * q), ZIndex = 3 }) end
		for k, v in wl do y[k] = v end
		return y
	end
	local a, b = karta(1, "zw_" .. pet.id, pet.nazwa:upper(), {}), karta(2, "szczescie30", Oferta.GRUPA.szczescie .. "X LUCK", {})
	str.karty = { a, b }
	str.g = guzik(r, "kup10", { Name = "Dolacz", Position = UO(LS / 2, 354), ZIndex = 3 })
	local szer = str.g.Size.X.Offset - 16
	str.t = B.rowny(str.g, { Name = "Napis", Text = "", Px = 6, Szer = szer, Position = UO(str.g.Size.X.Offset / 2, 40), ZIndex = 8 })
	B.klik(str.g, function() dolacz(s) end)
	str.dzieki = B.rowny(r, { Name = "Dziekuje", Text = "THANK YOU FOR JOINING!", Px = 5, Grube = true, TextColor3 = B.ZLOTO, Position = UO(LS / 2, 350), Visible = false, ZIndex = 3 })
	table.insert(str.swiatla, S.swiatlo(str.g, function() return str.czynny end))
	local function zegar() -- ile zostało szczęścia; po odebraniu prezentu
		local ile = S.zostalo(s.st)
		local t = if ile > 0 then S.zegar(ile) .. " LEFT" else "ALL USED UP"
		if b.w[1].Text ~= t then b.w[1].Text, b.w[1].TextColor3 = t, if ile > 0 then B.ZIELEN else B.LILA end
		if b.w[2].Visible ~= (ile > 0) then b.w[2].Visible, b.w[3].Visible = ile > 0, ile > 0 end -- „THE TIMER WAITS…” tylko, dopóki jest na co czekać
	end
	function str.odswiez()
		local st = s.st
		local ma, id = st.grupa == true, S.grupa()
		for i, t in if ma then { "YOU ARE IN THE CLUB", "HIGH FIVE,", "CAPTAIN!" } else { "TWO FREE GIFTS", "JOIN OUR", "GROUP" } do str.napisy[i].Text = t end
		-- zwierzak klubowy
		B.barwaRz(a.w[1], Katalog.RZADKOSCI[pet.rzadkosc])
		a.w[1].Text = Katalog.RZADKOSCI[pet.rzadkosc].nazwa .. " PET"
		B.pisz(a.w[2], "EARNS +" .. skrot(Oferta.dochod(pet.id, st.najlepszy)) .. "/s")
		a.w[2].TextColor3 = B.ZIELEN
		a.w[3].Text = if ma then "YOURS FOREVER" else "ONLY FOR OUR GROUP"
		-- szczęście
		if ma then
			zegar()
		else
			b.w[1].Text, b.w[1].TextColor3 = Oferta.GRUPA.sekundy // 60 .. " MINUTES OF PLAY", B.ZIELEN
			b.w[2].Visible, b.w[3].Visible = true, true
		end
		b.w[2].Text, b.w[3].Text = "THE TIMER WAITS", "WHEN YOU LEAVE"
		-- przycisk
		local pelno = not ma and s:_wolne() < 1
		str.g.Visible, str.dzieki.Visible = not ma, ma
		str.czynny = not ma and id ~= nil and s.gr == nil and st.grupa == false
		local t = if s.gr == "okno" then "ONE MOMENT" elseif s.gr then "CHECKING..." elseif not id then "COMING SOON" elseif pelno then "MAKE ROOM FIRST" elseif s.wGrupie then "CLAIM" else "JOIN AND CLAIM"
		S.wpisz(str.t, t, 6, szer)
		daj(str.g, if str.czynny then "kup10" else "kup10S")
	end
	function str.klatka(t)
		ban:klatka(t)
		S.kolysz(a.ik, 70, 68, 1, t)
		S.kolysz(b.ik, 70, 68, 4, t)
		if s.st.grupa then zegar() end
	end
	function str.wybor() return if str.g.Visible then str.g else nil end
	function str.kupiono() for _, y in str.karty do B.podskok(y.ik, 1.5) end end
	-- kto już jest w grupie, ten nie musi do niej dołączać: przycisk mówi wtedy samo CLAIM
	local id = S.grupa()
	if id and id > 0 and s.st.grupa == false then
		task.spawn(function()
			local ja = game:GetService("Players").LocalPlayer
			local ok, w = pcall(ja.IsInGroupAsync, ja, id)
			if ok and w == true then
				s.wGrupie = true
				s:_odswiez()
			end
		end)
	end
	return str
end
return S
