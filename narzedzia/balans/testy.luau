-- Testy losowania, akcji serwera i zapisu na prawdziwych modułach gry. Kończy się błędem, gdy coś nie przechodzi.
local K, W, L = require(RS.Crycket.Katalog), require(RS.Crycket.Wzory), require(RS.Crycket.Liczby)
local Stan, Akcje, Zapis, Publiczne = require(SERWER.Stan), require(SERWER.Akcje), require(SERWER.Zapis), require(SERWER.Publiczne)
local dobrze, zle = 0, 0
local MINIMUM = K.STRZAL.minimum
K.STRZAL.minimum = 0 -- większość testów strzela bez biegu; sam próg ma własny test (NAJPIERW BIEG)
local function spr(tak, co, ...)
	if tak then dobrze += 1 return end
	zle += 1
	print("ŹLE: " .. co, ...)
end
local function rowne(a, b, co) spr(a == b, co, "jest", a, "miało być", b) end
-- cztery niezależne części, które uruchom.py puszcza naraz; bez podanej części idzie wszystko po kolei
local CZESC = ARG[1] -- "losowania" | "krainy1" | "krainy2" | "reszta"
local function tu(c) return CZESC == nil or CZESC == c end
local function koniec()
	print(string.format("\ntesty: %d dobrze, %d źle", dobrze, zle))
	if zle > 0 then error("testy nie przechodzą") end
end
local function blisko(a, b, co) spr(math.abs(a - b) <= 1e-9 * math.max(1, math.abs(b)), co, a, b) end
local LOSOWE = {} -- strzały z notatników i zwykłe kopnięcie: od najsłabszego. Strzał premium (kupiony wprost za Robux) i strzał za gole stoją poza tą kolejnością i mają własne testy
for _, s in K.SKILLE do if not s.premium and not s.gole then table.insert(LOSOWE, s) end end

---------------------------------------------------------------- losowanie: ile wypadło kontra teoria (do 4,5 odchylenia)
local function zgodne(ile, p, n, co) -- + 4: przy kilku oczekiwanych sztukach rozkład jest skośny, a sprawdzanych jest ponad dwa tysiące takich rzadkich zestawów
	local odch = math.sqrt(n * p * (1 - p))
	spr(math.abs(ile - n * p) <= 4.5 * odch + 4, co, "wypadło", ile, "oczekiwane", n * p)
end
local function zwykle(strefa, S) -- szanse zwykłych zwierzaków krainy, gdy nie wypadł sekretny (te mają własny test niżej)
	local w = {}
	for _, z in W.szanseStrefy(strefa, S) do if not K.wg.PETY[z.id].tajny then table.insert(w, { id = z.id, p = z.p / (1 - W.TAJNE) }) end end
	return w
end
local N = 100000
print("strefa / szczęście: wypadło w " .. N .. " losowaniach | teoria")
for _, p in if not tu("losowania") then {} else { { "trawa", 1 }, { "trawa", 3 }, { "pustynia", 18 }, { "candy", 120 }, { "ocean", 240 }, { "wulkan", 640 }, { "kosmos", 3000 }, { "lodowiec", 4200 }, { "miasto", 6000 }, { "olimp", 8600 }, { "widmo", 15600 }, { "smocza", 22000 } } do
	local strefa, S = p[1], p[2]
	local los = losowe(1000 + S)
	local ile, war, roz, razem = {}, {}, {}, {}
	for _ = 1, N do
		local z = W.losujZwierzaka(strefa, S, los)
		while K.wg.PETY[z.id].tajny do z = W.losujZwierzaka(strefa, S, los) end
		ile[z.id] = (ile[z.id] or 0) + 1
		war[z.wariant] = (war[z.wariant] or 0) + 1
		roz[z.rozmiar] = (roz[z.rozmiar] or 0) + 1
		local k = z.id .. "/" .. z.wariant .. "/" .. z.rozmiar
		razem[k] = (razem[k] or 0) + 1
	end
	local suma, brzW, brzR, opis = 0, {}, {}, {}
	for _, z in zwykle(strefa, S) do
		zgodne(ile[z.id] or 0, z.p, N, strefa .. " x" .. S .. " " .. z.id)
		table.insert(opis, string.format("%s %.3f%% | %.3f%%", z.id, (ile[z.id] or 0) / N * 100, z.p * 100))
		for _, w in K.WARIANTY do
			for _, r in K.ROZMIARY do
				local q = W.prawdopodobienstwo(z.id, w.id, r.id, S)
				suma += q
				brzW[w.id], brzR[r.id] = (brzW[w.id] or 0) + q, (brzR[r.id] or 0) + q
				zgodne(razem[z.id .. "/" .. w.id .. "/" .. r.id] or 0, q, N, "razem " .. z.id .. w.id .. r.id)
			end
		end
	end
	spr(math.abs(suma - 1) < 1e-9, "szanse sumują się do 1", suma)
	for _, w in K.WARIANTY do zgodne(war[w.id] or 0, brzW[w.id], N, "wariant " .. w.id) end
	for _, r in K.ROZMIARY do zgodne(roz[r.id] or 0, brzR[r.id], N, "wielkość " .. r.id) end
	print(string.format("%-8s x%-4d %s\n               diamond %.3f%% | %.3f%%   ruby %.4f%% | %.4f%%   colossal %.3f%% | %.3f%%   infinite %.4f%% | %.4f%%", strefa, S, table.concat(opis, "   "),
		(war.diamond or 0) / N * 100, brzW.diamond * 100, (war.ruby or 0) / N * 100, brzW.ruby * 100, (roz.colossal or 0) / N * 100, brzR.colossal * 100, (roz.infinite or 0) / N * 100, brzR.infinite * 100))
end
-- późniejsza strefa zawsze daje więcej: średnio i w większości pojedynczych porównań, z każdym skillem
local function strefaDaje(strefa, S)
	local los, suma, l = losowe(5), 0, {}
	for i = 1, 6000 do
		l[i] = W.losujZwierzaka(strefa, S, los).dochod
		suma += l[i]
	end
	return suma / #l, l
end
print("\nśredni dochód zwierzaka przy pełnym szczęściu (krainy po kolei)")
for nr, s in LOSOWE do
	if not tu(if nr % 2 == 1 then "krainy1" else "krainy2") then continue end
	local sr, poprz = {}, nil
	for i, x in K.STREFY do
		local a, l = strefaDaje(x.id, W.szczescie(x, s))
		sr[i] = a
		if i > 1 then
			spr(a > 4 * sr[i - 1], x.id .. " daje więcej niż poprzednia", s.id, a, sr[i - 1])
			local lepsze = 0
			for j, d in l do if d > poprz[j] then lepsze += 1 end end
			spr(lepsze / #l > 0.8, x.id .. " wygrywa pojedyncze porównania", s.id, lepsze / #l)
		end
		poprz = l
	end
	for i, x in sr do sr[i] = string.format("%9s", L.skrot(x)) end
	print(string.format("%-8s %s", s.id, table.concat(sr, " ")))
end
if CZESC and CZESC ~= "reszta" then koniec() return end

-- N z napisu „1 in N”: liczba całkowita, najbliższa prawdziwej, i nigdy „1 in 1”, bo nic w grze nie jest pewne
local function uczciwe(n, p, co)
	spr(p > 0 and p < 1 - 1e-9 and n % 1 == 0 and n >= 2 and (math.abs(n - 1 / p) <= 0.5 + 1e-9 + n * 1e-15 or n == 2 and 1 / p < 2), co, "1 in " .. n, "prawdziwa", 1 / p)
	local cyfry, litera = W.napisSzansy(n):match("^1 in (%d+)(%a*)$") -- bez przecinka, najwyżej cztery cyfry; skrót myli się najwyżej o 5%
	local z = cyfry and tonumber(cyfry) * 1000 ^ (table.find(L.LITERY, litera) or 0)
	spr(cyfry ~= nil and #cyfry <= 4 and math.abs(z - n) <= 0.05 * n, co .. ": napis", W.napisSzansy(n), n)
end
for _, n in K.NOTATNIKI do
	local los, ile = losowe(n.nr), {}
	for _ = 1, N do
		local s = W.losujSkill(n, los)
		ile[s] = (ile[s] or 0) + 1
	end
	local suma = 0
	for _, w in n.szanse do suma += w end
	spr(math.abs(suma - 100) < 1e-9, n.id .. ": szanse w procentach dają 100", suma)
	for id, w in n.szanse do
		zgodne(ile[id] or 0, w / suma, N, n.id .. " " .. id)
		-- „1 IN N” to szansa bazowa skilla, a notatnik dodaje szczęście: prawdziwa szansa nigdy nie jest gorsza od obiecanej szczescie / N
		local obiecana = n.szczescie / W.szansaSkilla(id)
		spr(obiecana >= 1 or w / suma >= obiecana * 0.99, "szansa nie gorsza od obiecanej: " .. n.id .. " " .. id, w / suma, obiecana)
		blisko(math.floor(w * 100 + 0.5) / 100, w, "procent w sklepie pokazany dokładnie: " .. n.id .. " " .. id) -- lista szans ma dwa miejsca po przecinku
	end
	-- nagroda warta emocji: najlepszy skill notatnika jest rzadki i ma co najmniej półtora raza tyle szczęścia co następny (notes3: od Frost Comet niewiele słabszy jest Inkborn Dragon, też rzadki)
	local l = {}
	for id in n.szanse do table.insert(l, K.wg.SKILLE[id]) end
	table.sort(l, function(a, b) return a.nr > b.nr end)
	spr(#l >= 3 and #l <= 5, n.id .. ": tyle skilli, ile mieści karta", #l)
	spr(n.szanse[l[1].id] <= 10 and (l[1].szczescie >= 1.5 * l[2].szczescie or n.szanse[l[1].id] + n.szanse[l[2].id] <= 5), n.id .. ": rzadka nagroda dużo lepsza od reszty", l[1].id, l[2].id)
	spr(n.szczescie >= 1 and (n.nr == 1 or n.szczescie > K.NOTATNIKI[n.nr - 1].szczescie), n.id .. ": szczęście rośnie z notatnika na notatnik", n.szczescie)
	-- strzał SECRET: po jednym w notatnikach od siódmego (wcześniej żadnego), zawsze z najmniejszą szansą, ale nie mniejszą, niż umie pokazać sklep; najlepszy ze zwykłych też jest rzadki
	local tajne, zwykle = {}, {}
	for _, s in l do table.insert(if s.rzadkosc == "secret" then tajne else zwykle, s) end
	rowne(#tajne, if n.tier >= 7 then 1 else 0, n.id .. ": ile strzałów SECRET")
	for _, s in tajne do
		spr(n.szanse[s.id] >= 0.01 and n.szanse[s.id] <= 0.05 and math.abs(n.szczescie / W.szansaSkilla(s.id) - n.szanse[s.id] / 100) < 1e-12, "uczciwa szansa na " .. s.id, n.szanse[s.id])
		for _, x in zwykle do spr(n.szanse[x.id] > 50 * n.szanse[s.id] and x.nr < s.nr, s.id .. " jest najrzadszy i najlepszy w " .. n.id, x.id) end
	end
	spr(n.szanse[zwykle[1].id] <= 10, n.id .. ": najlepszy zwykły strzał też jest rzadki", zwykle[1].id)
	spr(math.abs(n.szczescie / W.szansaSkilla(zwykle[1].id) * 100 / n.szanse[zwykle[1].id] - 1) < 0.005, n.id .. ": szansa najlepszego zwykłego strzału to szczęście / N", n.szczescie, n.szanse[zwykle[1].id])
	if n.tier > 3 then -- nowy strzał cieszy także po Inkborn Dragon, a z notatnika na notatnik jest coraz lepiej
		for _, s in l do spr(s.nr > K.wg.SKILLE.smok.nr, n.id .. " daje tylko lepsze od smoka", s.id) end
	end
end
local function sredniSkill(n) -- średnie szczęście z jednego notatnika
	local s = 0
	for id, w in n.szanse do s += w / 100 * K.wg.SKILLE[id].szczescie end
	return s
end
for i = 2, #K.NOTATNIKI do spr(sredniSkill(K.NOTATNIKI[i]) > 1.2 * sredniSkill(K.NOTATNIKI[i - 1]), K.NOTATNIKI[i].id .. " jest wyraźnie lepszy od poprzedniego", sredniSkill(K.NOTATNIKI[i])) end
-- droższy notatnik się opłaca także siłą: najczęstszy skill w następnym jest mocniejszy od najczęstszego w poprzednim, a nagroda dużo mocniejsza
local function zNotatnika(n) -- najczęstszy skill i najlepszy zwykły
	local czesty, naj
	for _, s in K.SKILLE do
		local w = n.szanse[s.id]
		if w and s.rzadkosc ~= "secret" then
			if not czesty or w > n.szanse[czesty.id] then czesty = s end
			naj = s
		end
	end
	return czesty, naj
end
for i = 5, #K.NOTATNIKI do
	local a, a2 = zNotatnika(K.NOTATNIKI[i - 1])
	local b, b2 = zNotatnika(K.NOTATNIKI[i])
	spr(b.sila >= 2 * a.sila and (if i > 6 then b2.sila >= 3 * a2.sila else b2.sila >= a2.sila), K.NOTATNIKI[i].id .. " daje mocniejsze strzały", b.id, a.id, b2.id, a2.id)
end
-- strzały SECRET: każdy ma większe szczęście niż najlepszy zwykły (nikt nie zamienia nagrody 1 in 10K na zwykły strzał z następnego notatnika), a siłą wygrywa ze zwykłymi ze swojego i z następnego.
-- Siła pilnuje tempa: SECRET z notatnika danej krainy wystarcza najwyżej na jej bramkarza i na następną, więc szczęście rośnie, a krain przeskoczyć się nie da
do
	local zwykly
	for _, s in LOSOWE do if s.rzadkosc ~= "secret" then zwykly = s end end
	for i, n in K.NOTATNIKI do
		for id in n.szanse do
			local s = K.wg.SKILLE[id]
			if s.rzadkosc == "secret" then
				spr(s.nr > zwykly.nr and s.szczescie >= 1.1 * zwykly.szczescie, id .. " ma więcej szczęścia od każdego zwykłego strzału", s.szczescie, zwykly.szczescie)
				for j = i, math.min(i + 1, #K.NOTATNIKI) do
					local _, naj = zNotatnika(K.NOTATNIKI[j])
					spr(s.sila >= naj.sila, id .. " nie jest słabszy od zwykłych z " .. K.NOTATNIKI[j].id, s.sila, naj.id, naj.sila)
				end
				local dokad = 0 -- ostatnia kraina, do której wystarcza sam skill; notatnik n kupuje się w krainie n albo tuż przed nią
				for _, x in K.STREFY do if s.sila >= x.sila then dokad = x.nr end end
				spr(dokad >= math.min(n.tier, 8) and dokad <= math.max(n.tier, 8), id .. " nie przeskakuje krain", dokad, n.tier)
			end
		end
	end
	for _, x in { { "otchlan", "miasto" }, { "lotos", "miasto" }, { "geneza", "olimp" }, { "sen", "widmo" }, { "final", "smocza" } } do -- najdalsza kraina samą siłą skilla; pierwsze trzy tak samo jak przed dopisaniem krain 10 i 11
		local s, dalej = K.wg.SKILLE[x[1]].sila, K.STREFY[K.wg.STREFY[x[2]].nr + 1]
		spr(s >= K.wg.STREFY[x[2]].sila and (not dalej or s < dalej.sila), x[1] .. " niesie do " .. x[2], s)
	end
end
do -- „1 IN N” skilla: im rzadszy skill, tym większa liczba (Paweł 27.12.2026), a napis jest krótki i dokładny
	local bylo = 1
	for _, s in LOSOWE do
		if s.zawsze then spr(s.szansa == nil, "zwykły strzał nie wypada") continue end
		local n = W.szansaSkilla(s.id)
		spr(n == s.szansa and n % 1 == 0 and n >= 2 and n > bylo, "większe N przy rzadszym skillu: " .. s.id, n, bylo)
		bylo = n
		local cyfry, litera = W.napisSzansy(n):match("^1 in (%d+)(%a*)$")
		spr(tonumber(cyfry) * 1000 ^ (table.find(L.LITERY, litera) or 0) == n and #cyfry <= 4, "napis dokładny: " .. s.id, W.napisSzansy(n))
	end
	spr(bylo >= 1e13, "najrzadszy skill ma ogromną liczbę", bylo)
end
for _, s in LOSOWE do -- każdy skill da się skądś zdobyć
	local gdzie = s.zawsze
	for _, n in K.NOTATNIKI do gdzie = gdzie or (n.szanse[s.id] or 0) > 0 end
	spr(gdzie, s.id .. " jest w jakimś notatniku")
end
-- STRZAŁ PREMIUM (K.SKILLE, pole `premium`): kupiony wprost za Robux, więc nie wypada z żadnego notatnika. Szczęście ma jak najlepszy strzał gracza, nigdy większe, siłę K.PREMIUM razy większą od najmocniejszego, najmniej tyle, ile w katalogu
do
	local premium = {}
	for _, s in K.SKILLE do
		spr((s.rzadkosc == "premium") == (s.premium == true), "rzadkość PREMIUM mają tylko kupowane: " .. s.id)
		if s.premium then table.insert(premium, s) end
	end
	rowne(#premium, 1, "jeden strzał premium") rowne(K.SKILLE[#K.SKILLE], premium[1], "strzał premium na końcu listy")
	spr(K.RZADKOSCI.premium.nr > #K.DRABINA and not table.find(K.DRABINA, "premium") and K.RZADKOSCI.premium.moc == 8, "PREMIUM stoi poza drabiną")
	for _, p in premium do
		spr(p.szansa == nil and not p.zawsze and p.szczescie == 1 and p.sila == 30, "wpis strzału premium", p.id)
		for _, n in K.NOTATNIKI do
			local padl = n.szanse[p.id] ~= nil or W.najlepszySkill(n) == p.id
			for i = 0, 999 do padl = padl or W.losujSkill(n, { NextNumber = function() return i / 1000 end }) == p.id end
			spr(not padl, p.id .. " nie wypada z " .. n.id)
		end
		local function gracz(mam, skill, wiecej) -- ma podane strzały i kupiony
			local st = { sila = 1000, poziom = 1, but = false, skill = skill, skille = { [p.id] = 1 } }
			for _, id in mam do st.skille[id] = 1 end
			for k, x in wiecej or {} do st[k] = x end
			return st
		end
		local function liczby(mam) local sz, si = W.strzal(gracz(mam, p.id)) return sz, si end
		local sz, si = liczby({})
		spr(sz == 1 and si == 30, "sam kupiony: jak zwykłe kopnięcie, tylko mocniejszy", sz, si)
		local wszystkie, najSz, najSi = {}, 1, 0
		for _, s in LOSOWE do
			if s.zawsze then continue end
			sz, si = liczby({ s.id })
			spr(sz == s.szczescie and si == math.max(p.sila, math.floor(K.PREMIUM * s.sila)) and si > s.sila, "premium obok " .. s.id, sz, si)
			local dokad, naj = 0, 0 -- 1,5 raza siły nie przeskakuje krain: sam strzał niesie tak daleko, jak ten, od którego ma siłę
			for _, x in K.STREFY do if s.sila >= x.sila then dokad = x.nr end if si >= x.sila then naj = x.nr end end
			rowne(naj, dokad, "premium nie przeskakuje krain: " .. s.id)
			table.insert(wszystkie, s.id) najSz, najSi = math.max(najSz, s.szczescie), math.max(najSi, s.sila)
			sz, si = liczby(wszystkie)
			spr(sz == najSz and si == math.max(p.sila, math.floor(K.PREMIUM * najSi)), "premium przy wszystkich do " .. s.id, sz, si)
			local a, b = W.strzal(gracz(wszystkie, s.id))
			spr(a == s.szczescie and b == s.sila, "zwykłemu strzałowi kupiony nic nie dodaje: " .. s.id, a, b)
			spr(#L.skrot(si) <= 6, "siła premium jest krótka: " .. s.id, L.skrot(si))
		end
		local st = gracz({ "smok" }, p.id)
		rowne(W.silaRazem(st), 1000 + 30000, "siła kopnięcia z kupionym") rowne(W.mnoznikSzczescia(st), 10, "szczęście z kupionym") rowne(W.mnoznikSzczescia(st, "zwykly"), 1, "szczęście podanego strzału")
		rowne(W.mnoznikSzczescia(gracz({ "smok" }, p.id, { przepustki = { szczescie2 = true } })), 20, "2X LUCK mnoży też kupiony")
		st.skille.smok = 0 rowne((W.strzal(st)), 1, "strzał, którego gracz już nie ma, nie liczy się")
		st.skille.usuniety = 1 rowne((W.strzal(st)), 1, "strzał, którego nie ma w katalogu, nie psuje liczenia")
	end
end
-- STRZAŁ ZA GOLE (K.SKILLE, pole `gole`): pewna nagroda, więc nie wypada z notatnika. Szczęście i siłę ma dokładnie takie, jak najlepsze strzały gracza z notatników: bez premii i bez wzajemnego podbijania z kupionym
do
	local zaGole = {}
	for _, s in K.SKILLE do if s.gole then table.insert(zaGole, s) end end
	rowne(#zaGole, 1, "jeden strzał za gole") rowne(zaGole[1], K.wg.SKILLE.bracia, "to Red Thread")
	for _, p in zaGole do
		spr(p.rzadkosc == "hero" and p.szansa == nil and not p.zawsze and not p.premium and p.szczescie == 1 and p.sila == 30 and p.gole % 1 == 0, "wpis strzału za gole", p.id)
		for _, n in K.NOTATNIKI do
			local padl = n.szanse[p.id] ~= nil or W.najlepszySkill(n) == p.id
			for i = 0, 999 do padl = padl or W.losujSkill(n, { NextNumber = function() return i / 1000 end }) == p.id end
			spr(not padl, p.id .. " nie wypada z " .. n.id)
		end
		local function liczby(mam, skill)
			local st = { sila = 1000, poziom = 1, but = false, skill = skill or p.id, skille = { [p.id] = 1 }, przepustki = { midas = true } }
			for _, id in mam do st.skille[id] = 1 end
			local sz, si = W.strzal(st)
			return sz, si, st
		end
		local sz, si = liczby({})
		spr(sz == 1 and si == 30, "sam strzał za gole: jak zwykłe kopnięcie, tylko mocniejszy", sz, si)
		sz, si = liczby({}, "midas")
		spr(sz == 1 and si == 30, "kupiony obok samego strzału za gole niczego od niego nie bierze", sz, si)
		local wszystkie, najSz, najSi = {}, 1, 0
		for _, s in LOSOWE do
			if s.zawsze then continue end
			sz, si = liczby({ s.id })
			spr(sz == s.szczescie and si == math.max(p.sila, s.sila), "tak dobry jak " .. s.id, sz, si)
			table.insert(wszystkie, s.id) najSz, najSi = math.max(najSz, s.szczescie), math.max(najSi, s.sila)
			sz, si = liczby(wszystkie)
			spr(sz == najSz and si == math.max(p.sila, najSi), "tak dobry jak najlepsze ze wszystkich do " .. s.id, sz, si)
			sz, si = liczby(wszystkie, "midas")
			spr(sz == najSz and si == math.max(30, math.floor(K.PREMIUM * najSi)), "kupiony liczy się od strzałów z notatników, a nie od strzału za gole: " .. s.id, sz, si)
			sz, si = liczby(wszystkie, s.id)
			spr(sz == s.szczescie and si == s.sila, "innym strzałom niczego nie dodaje: " .. s.id, sz, si)
		end
		local _, _, st = liczby({ "smok" })
		rowne(W.silaRazem(st), 1000 + 20000, "siła kopnięcia ze strzałem za gole") rowne(W.mnoznikSzczescia(st), 10, "szczęście ze strzałem za gole")
		st.przepustki.szczescie2 = true rowne(W.mnoznikSzczescia(st), 20, "2X LUCK mnoży też strzał za gole")
		st.skille.smok = 0 rowne((W.strzal(st)), 1, "strzał, którego gracz już nie ma, nie liczy się")
	end
end
-- napis to zawsze szansa bazowa
for _, p in K.PETY do
	local z = W.losujZwierzaka(p.strefa, 500, losowe(p.nr))
	rowne(z.szansa, W.szansa(z.id, z.wariant, z.rozmiar, 1), "szansa bazowa")
end
for _, p in K.PETY do for _, w in K.WARIANTY do for _, r in K.ROZMIARY do for _, S in { 1, 3, 18, 120, 3000, 12000 } do
	local q = W.prawdopodobienstwo(p.id, w.id, r.id, S)
	if S == 1 or q > 0 then uczciwe(W.szansa(p.id, w.id, r.id, S), q, p.id .. "/" .. w.id .. "/" .. r.id .. " ×" .. S) end -- duże szczęście wyklucza najzwyklejsze
end end end end
for n, napis in { [0] = "1 in ?", [1] = "1 in ?", [1.4] = "1 in ?", [1.6] = "1 in 2", [2.2] = "1 in 2", [2.5] = "1 in 3", [9.4] = "1 in 9", [37] = "1 in 37", [9999] = "1 in 9999", [10000] = "1 in 10K", [12345] = "1 in 12K", [1234567] = "1 in 1235K", [9999600] = "1 in 10M", [84990000] = "1 in 85M", [1e15] = "1 in 1Qa", [5000] = "1 in 5000", [50000] = "1 in 50K", [2e6] = "1 in 2M", [1234000] = "1 in 1234K", [1e9] = "1 in 1B", [9.999e9] = "1 in 9999M", [7e12] = "1 in 7T", [2.5e11] = "1 in 250B", [1.2e16] = "1 in 12Qa", [1e19] = "1 in 10Qi" } do rowne(W.napisSzansy(n), napis, "napis") end

-- SEKRETNE: stała szansa w każdej krainie, zarobek od rekordu gracza, jedna postać, nic nie ginie
do
	spr(#K.SEKRETNE == 6, "sześć sekretnych")
	spr(math.abs(W.TAJNE - 0.000235) < 1e-12, "sekretne razem raz na ok. 4300 goli", W.TAJNE)
	local poprz = 1
	for _, p in K.SEKRETNE do
		spr(p.procent < poprz and p.tajny and p.rzadkosc == "secret" and K.wg.ROZMIARY[p.rozmiar] ~= nil and p.strefa == nil and K.wg.PETY[p.id] == p, "wpis sekretnego", p.id)
		poprz = p.procent
		rowne(W.klasa(p.id, "zwykly", p.rozmiar), 8, "klasa SECRET") rowne(W.napisPeta(p.id, "zwykly", p.rozmiar), p.procent .. "%", "napis szansy")
		rowne(W.dochod(p.id, "zwykly", p.rozmiar, 1e6), 1e6 * p.razy, "zarobek od rekordu") spr(W.dochod(p.id) >= p.razy, "zarobek bez rekordu")
	end
	rowne(W.napisPeta("krolik", "gold", "big"), W.napisSzansy(W.szansa("krolik", "gold", "big")), "zwykły ma „1 in N”")
	local function rzuty(x) local i = 0 return { NextNumber = function() i += 1 return if i == 4 then x else 0.5 end } end
	for _, q in { { 0, "motyl" }, { 0.0000049, "motyl" }, { 0.0000051, "zacmienie" }, { 0.0000149, "zacmienie" }, { 0.0000151, "leniwiec" }, { 0.0000349, "leniwiec" }, { 0.0000351, "kapibara" }, { 0.0000749, "kapibara" },
		{ 0.0000751, "flaming" }, { 0.0001349, "flaming" }, { 0.0001351, "aksolotl" }, { 0.0002349, "aksolotl" }, { 0.0002351, nil }, { 0.9999, nil } } do
		for _, s in K.STREFY do for _, S in { 1, 50000 } do
			local z = W.losujZwierzaka(s.id, S, rzuty(q[1]), 1000)
			if q[2] then spr(z.id == q[2] and z.strefa == s.id and z.wariant == "zwykly" and z.rozmiar == K.wg.PETY[z.id].rozmiar and z.dochod == 1000 * K.wg.PETY[z.id].razy and z.szansa == math.floor(100 / K.wg.PETY[z.id].procent + 0.5), "sekretny z krainy " .. s.id, q[1], z.id)
			else spr(K.wg.PETY[z.id].strefa == s.id, "zwykły z krainy " .. s.id, z.id) end
		end end
	end
	local los, ile, M = losowe(77), {}, 450000
	for i = 1, M do
		local z = W.losujZwierzaka(K.STREFY[i % #K.STREFY + 1].id, 1 + i % 5000, los)
		if K.wg.PETY[z.id].tajny then ile[z.id] = (ile[z.id] or 0) + 1 end
	end
	for _, p in K.SEKRETNE do zgodne(ile[p.id] or 0, p.procent / 100, M, "sekretny " .. p.id) end
	for _, s in K.STREFY do
		local suma, taj = 0, 0
		for _, x in W.szanseStrefy(s.id, 777) do suma += x.p if K.wg.PETY[x.id].tajny then taj += x.p end end
		spr(math.abs(suma - 1) < 1e-9 and math.abs(taj - W.TAJNE) < 1e-12, "szanse z sekretnymi razem 1", s.id, suma)
	end
	-- prawdziwy gol, zapis i sprzedaż
	local g = Stan.nowy(losowe(5))
	g.proby = true
	Stan.ustaw(g, "sila", 1e9)
	Stan.dodajZwierzaka(g, "lis", "gold", "normal")
	local rekord = g.stan.najlepszy
	Akcje.wykonaj(g, 0, "strefa", "candy")
	local ok = Akcje.wykonaj(g, 1, "proba", { wymusPet = { "zacmienie", "ruby", "infinite" } })
	local dobrze, x = Akcje.wykonaj(g, 60, "strzal", 5)
	spr(ok and dobrze and x.gol and x.pet.id == "zacmienie" and x.pet.wariant == "zwykly" and x.pet.rozmiar == "huge" and x.pet.strefa == "candy" and x.pet.nowy and x.pet.dochod == 40 * rekord, "gol z sekretnym", x.pet and x.pet.dochod, rekord)
	rowne(g.stan.najlepszy, rekord, "sekretny nie podnosi rekordu")
	Stan.dodajZwierzaka(g, "jelen", "gold", "big")
	local h = Stan.wczytaj(Stan.doZapisu(g), losowe(6))
	for _, s in { g, h } do
		local p
		for _, y in s.stan.zagroda do if y.id == "zacmienie" then p = y end end
		spr(p and p.dochod == 40 * s.stan.najlepszy and s.stan.najlepszy > rekord and p.rozmiar == "huge" and s.stan.odkryte.zacmienie, "zarobek rośnie z rekordem, także po wczytaniu")
	end
	for _ = 1, K.PLECAK + K.MIEJSCA_MAKS + 5 do Stan.dodajZwierzaka(g, "sfinks", "ruby", "huge") end
	local jest = 0
	for _, pole in { "zagroda", "plecak" } do for _, y in g.stan[pole] do if y.id == "zacmienie" then jest += 1 end end end
	rowne(jest, 1, "pełny plecak nie sprzedaje sekretnego")
end

-- wariant i wielkość: im większe szczęście, tym lepiej, bez skoku na progu K.LOSOWANIE.od i bez przesady w dalekich krainach
do
	local od = K.LOSOWANIE.od
	local function co(S, wariant, rozmiar) -- szansa na co najmniej taki wariant albo wielkość
		local s = 0
		for _, z in zwykle("kosmos", S) do for i, w in K.WARIANTY do for j, r in K.ROZMIARY do if (wariant and i >= wariant) or (rozmiar and j >= rozmiar) then s += W.prawdopodobienstwo(z.id, w.id, r.id, S) end end end end
		return s
	end
	for _, x in { { 6, nil }, { 5, nil }, { 4, nil }, { 3, nil }, { nil, 8 }, { nil, 7 }, { nil, 6 }, { nil, 5 }, { nil, 4 } } do
		local p = 0
		for _, S in { 1, 2, 5, 12, 30, od, od * 1.01, 120, 300, 1000, 3000 } do
			local q = co(S, x[1], x[2])
			spr(q > p, "więcej szczęścia, lepszy dodatek", S, q, p)
			p = q
		end
		spr(math.abs(co(od * 1.0001, x[1], x[2]) / co(od, x[1], x[2]) - 1) < 1e-3, "bez skoku na progu")
	end
	spr(co(3000, 4) < 0.03 and co(3000, nil, 5) < 0.03, "nawet przy szczęściu ×3000 diament i kolos są rzadkie", co(3000, 4), co(3000, nil, 5))
	spr(co(3000, 5) < 1 / 250 and co(3000, 6) < 1 / 2000 and co(3000, nil, 6) < 1 / 400 and co(3000, nil, 7) < 1 / 3000 and co(3000, nil, 8) < 1 / 25000 and co(3000, nil, 9) < 1 / 200000 and co(3000, nil, 10) < 1 / 1.5e6 and co(3000, nil, 11) < 1 / 1.2e7, "nowe warianty i wielkości są dużo rzadsze od dotychczasowych")
	-- warianty i wielkości z 25.12 mają te same szanse co przed dopisaniem EMERALD, RUBY, TITANIC i większych: najwyżej pół procent mniej, a zwykłe N w napisie takie samo
	local function bez(lista, ile, s) -- rozkład liczony tylko z pierwszych `ile` wpisów
		local p, zostalo = {}, 1
		for i = ile, 2, -1 do p[i] = zostalo * math.min(1, s / lista[i].szansa) zostalo -= p[i] end
		p[1] = zostalo
		return p
	end
	for _, S in { 1, 9, 60, 3000 } do
		for gr, x in { WARIANTY = { 4, K.LOSOWANIE.wariant }, ROZMIARY = { 5, K.LOSOWANIE.rozmiar } } do
			local stare = bez(K[gr], x[1], math.min(S, od) ^ x[2] * math.max(1, S / od) ^ K.LOSOWANIE.dalej)
			for i = 1, x[1] do
				local suma = 0
				for _, z in zwykle("kosmos", S) do for _, y in K[if gr == "WARIANTY" then "ROZMIARY" else "WARIANTY"] do suma += if gr == "WARIANTY" then W.prawdopodobienstwo(z.id, K[gr][i].id, y.id, S) else W.prawdopodobienstwo(z.id, y.id, K[gr][i].id, S) end end
				if stare[i] > 0 then spr(math.abs(suma / stare[i] - 1) < 0.005, "stara szansa bez zmian: " .. K[gr][i].id .. " ×" .. S, suma, stare[i]) end
			end
		end
	end
	for _, z in zwykle("trawa", 1) do for i, a in bez(K.WARIANTY, 4, 1) do for j, b in bez(K.ROZMIARY, 5, 1) do -- napis na dotychczasowych zwierzakach
		local n = W.szansa(z.id, K.WARIANTY[i].id, K.ROZMIARY[j].id)
		spr(math.abs(n - 1 / (z.p * a * b)) <= 0.51 + 0.001 * n, "stare „1 in N” bez zmian", z.id, K.WARIANTY[i].id, K.ROZMIARY[j].id, n)
	end end end
end

---------------------------------------------------------------- BOHATEROWIE filmu: pewni po tylu golach, jeden egzemplarz, nigdy na sprzedaż
do
	local DWOJKA, DAMA = K.wg.PETY.dwojka, K.wg.PETY.dama
	local SPRZEDAZ = "Heroes stay with you forever"
	local h = K.RZADKOSCI.hero
	spr(h.id == "hero" and h.nazwa == "HERO" and h.nr == #K.DRABINA + 1 and h.moc == 8 and h.kolor and h.kolor2 and table.find(K.DRABINA, "hero") == nil, "rzadkość HERO stoi obok drabiny")
	spr(K.BOHATEROWIE[1] == DWOJKA and K.BOHATEROWIE[2] == DAMA and DWOJKA.gole == 2 and DAMA.gole == 88, "Two przy drugim golu, Lady Eight przy 88.")
	local ids, poprz = {}, 1 -- pierwszy gol to zawsze zwykły zwierzak: bohater liczy się od rekordu
	for _, l in { K.PETY, K.SEKRETNE, require(RS.Crycket.Oferta).PETY } do for _, p in l do ids[p.id] = true end end
	for _, p in K.BOHATEROWIE do
		spr(p.bohater and p.rzadkosc == "hero" and p.gole > poprz and p.gole % 1 == 0 and p.razy >= 1 and K.wg.ROZMIARY[p.rozmiar] and K.wg.PETY[p.id] == p and not ids[p.id], "wpis bohatera", p.id)
		spr(p.strefa == nil and p.procent == nil and p.szansa == nil and p.dochod == nil and p.tajny == nil and p.kula == nil and p.klasa == nil, "bohater nie ma krainy ani szansy", p.id)
		poprz, ids[p.id] = p.gole, true
		rowne(W.klasa(p.id), 8, "klasa bohatera") rowne(W.klasa(p.id, "zwykly", p.rozmiar), 8, "klasa bohatera z wielkością") rowne(W.rzadkoscPeta(p.id, "zwykly", p.rozmiar), "hero", "rzadkość bohatera")
		rowne(W.napisPeta(p.id, "zwykly", p.rozmiar), p.gole .. " goals!", "zamiast szansy gole") rowne(W.napisSzansy(W.szansa(p.id, "zwykly", p.rozmiar)), "1 in ?", "przed odsłonięciem pytajnik")
		rowne(W.kraina({ id = p.id, strefa = "ocean" }), "ocean", "kapsuła z krainy gola")
		for _, n in { 1, 2, 8, 350, 1e6, 9e19 } do rowne(W.dochod(p.id, "zwykly", p.rozmiar, n), n * p.razy, "zarobek bohatera " .. p.id .. " od rekordu " .. n) end
		rowne(W.dochod(p.id), 1, "zarobek bez rekordu")
		rowne(W.napisMocy(p.id), if p.razy == 1 then "Doubles your best pet" else "x" .. p.razy .. " best pet", "moc bohatera słowami")
		spr(not W.naSprzedaz(p.id) and W.cenaSprzedazy({ id = p.id, wariant = "zwykly", rozmiar = p.rozmiar, dochod = 1e6 }) == 0, "bohater nie ma ceny", p.id)
	end
	for _, l in { K.PETY, K.SEKRETNE, require(RS.Crycket.Oferta).PETY } do for _, p in l do spr(W.naSprzedaz(p.id) and (W.napisMocy(p.id) ~= nil) == (p.razy ~= nil), "reszta jest na sprzedaż, a moc od rekordu ma tylko ten, kto ma `razy`", p.id) end end
	-- z losowania nie wypadnie nigdy
	local los = losowe(88)
	for i = 1, 60000 do if K.wg.PETY[W.losujZwierzaka(K.STREFY[i % #K.STREFY + 1].id, 1 + i % 5000, los, 5).id].bohater then spr(false, "bohater wypadł z losowania") end end
	for _, s in K.STREFY do for _, x in W.szanseStrefy(s.id, 777) do spr(not K.wg.PETY[x.id].bohater, "bohatera nie ma w oknie szans") end end

	local czas = 0
	local function gracz(gole) -- silny gracz na łące, który strzelił już tyle goli
		local g = Stan.nowy(losowe(11))
		g.proby = true
		Stan.ustaw(g, "sila", 1e9)
		Stan.ustaw(g, "gole", gole or 0)
		czas += 100
		Akcje.wykonaj(g, czas, "strefa", "trawa")
		return g
	end
	local function gol(g)
		czas += 100
		local ok, w = Akcje.wykonaj(g, czas, "strzal", 1)
		spr(ok and w.gol and w.pet ~= nil, "gol do kapsuły", w)
		return w.pet, w
	end
	local function akcja(g, ...) czas += 100 return Akcje.wykonaj(g, czas, ...) end
	local function ilu(g, id)
		local n = 0
		for _, l in { g.stan.zagroda, g.stan.plecak } do for _, p in l do if p.id == id then n += 1 end end end
		return n
	end
	local function jeden(g, id) -- wpis bohatera i gdzie stoi
		for _, l in { "zagroda", "plecak" } do for i, p in g.stan[l] do if p.id == id then return p, l, i end end end
		return nil
	end
	local function kazdy(g) -- gracz ma każdego z listy dokładnie raz. Lista rośnie z odcinkami filmu, więc testy idą po niej, a nie po dwojgu pierwszych
		for _, p in K.BOHATEROWIE do if ilu(g, p.id) ~= 1 then return false end end
		return true
	end
	local OSTATNI = K.BOHATEROWIE[#K.BOHATEROWIE]
	local NICI = K.wg.SKILLE.bracia

	-- jedna lista nagród (K.NAGRODY): bohaterowie i strzały za gole razem, w kolejności goli, każda przy innym golu
	do
		local opis = {}
		for i, x in K.NAGRODY do
			table.insert(opis, x.gole .. " " .. x.id)
			spr(i == 1 or x.gole > K.NAGRODY[i - 1].gole, "nagrody rosną z golami, nigdy dwie naraz", x.id)
			spr((x.bohater and K.wg.PETY[x.id] == x) or (K.wg.SKILLE[x.id] == x and x.rzadkosc == "hero"), "nagroda to bohater albo strzał", x.id)
		end
		rowne(table.concat(opis, ", "), "2 dwojka, 77 bracia, 88 dama, 250 jedynka, 999 dziewiatka", "lista nagród za gole")
		rowne(#K.NAGRODY, #K.BOHATEROWIE + 1, "na liście są wszyscy bohaterowie")
	end

	-- prawdziwe gole od zera aż za ostatniego bohatera: każdy przychodzi dokładnie przy swoim, a pozostałe dają zwierzaki z krainy
	do
		local g = gracz()
		local ILE, nr = OSTATNI.gole + 12, 1 -- nr: kto z listy przyjdzie następny
		local x, brak = W.nastepnyBohater(g.stan)
		spr(x == DWOJKA and brak == 2, "na początku czeka Two", brak)
		for i = 1, ILE do
			local naj, b = g.stan.najlepszy, K.BOHATEROWIE[nr]
			local n, doN = W.nastepnaNagroda(g.stan)
			local p, w = gol(g)
			if doN == 1 then spr(if n.bohater then p.id == n.id and w.nagroda == nil else w.nagroda == n.id and K.wg.PETY[p.id].strefa == "trawa", "licznik obiecał nagrodę przy golu " .. i, n.id, p.id, w.nagroda) else rowne(w.nagroda, nil, "gol " .. i .. " bez strzału") end
			spr((g.stan.skille.bracia == 1) == (i >= NICI.gole) and W.maNagrode(g.stan, NICI) == (i >= NICI.gole), "Red Thread od gola " .. NICI.gole .. ", po golu " .. i)
			if b and b.gole == i then
				nr += 1
				spr(p.id == b.id and p.wariant == "zwykly" and p.rozmiar == b.rozmiar and p.nowy and p.strefa == "trawa" and p.szansa == 1 and p.dochod == b.razy * naj and g.stan.najlepszy == naj, "gol " .. i .. " daje bohatera", p.id, p.dochod, naj)
			else
				spr(K.wg.PETY[p.id].strefa == "trawa", "gol " .. i .. " daje zwierzaka z krainy", p.id)
			end
			x, brak = W.nastepnyBohater(g.stan)
			b = K.BOHATEROWIE[nr]
			spr(x == b and (b == nil or brak == b.gole - i), "postęp do następnego po golu " .. i, x and x.id, brak)
			if i == 2 then spr(p.gdzie == "zagroda" and jeden(g, "dwojka").dochod == naj and g.stan.dochod >= 2 * naj, "Two od razu staje w zagrodzie i podwaja najlepszego", g.stan.dochod, naj) end
		end
		spr(nr == #K.BOHATEROWIE + 1 and kazdy(g), "przyszli wszyscy, każdy raz", nr) rowne(g.stan.gole, ILE, "gole policzone")
		local odkryci = {}
		for _, p in K.BOHATEROWIE do odkryci[p.id] = true spr(g.stan.odkryte[p.id], "bohater odkryty w spisie", p.id) end
		rowne(W.premia({ odkryte = odkryci }), 0, "bohaterowie nie dają premii za komplet")
		-- idą za rekordem, także z plecaka, i po wczytaniu zapisu
		Stan.dodajZwierzaka(g, "lis", "ruby", "huge")
		for _, p in K.BOHATEROWIE do rowne(jeden(g, p.id).dochod, p.razy * g.stan.najlepszy, "zarobek rośnie z rekordem: " .. p.id) end
		local dane = Stan.doZapisu(g)
		local q = Stan.wczytaj(dane, losowe(3))
		for _, p in K.BOHATEROWIE do spr(ilu(q, p.id) == 1 and jeden(q, p.id).dochod == p.razy * g.stan.najlepszy and jeden(q, p.id).rozmiar == p.rozmiar, "bohater po wczytaniu", p.id) end
		spr(W.nastepnyBohater(q.stan) == nil and q.stan.dochod == g.stan.dochod, "po wczytaniu nikt nie czeka")
		spr(W.nastepnaNagroda(q.stan) == nil and q.stan.skille.bracia == 1, "po wczytaniu żadna nagroda nie czeka, a strzał został")
	end
	-- gol wystukany w siłowaniu liczy się tak samo
	do
		local g = gracz(1)
		Stan.dodajZwierzaka(g, "lis", "zwykly", "normal")
		Stan.ustaw(g, "sila", K.wg.STREFY.trawa.sila * 0.9)
		local ok, w = akcja(g, "strzal", 1)
		spr(ok and not w.gol and w.tap and W.nastepnyBohater(g.stan) == DWOJKA, "strzał do wystukania", w)
		czas += 2
		local ok2, w2 = Akcje.wykonaj(g, czas, "tap", w.tap.potrzeba)
		spr(ok2 and w2.gol and w2.pet.id == "dwojka" and w2.pet.dochod == W.dochod("lis"), "Two także z wystukanego gola", w2)
	end
	-- stary gracz: zaległych dostaje po jednym na gol, w kolejności listy, a potem znów losuje
	do
		local g = Stan.wczytaj({ monety = 5, sila = 1e9, gole = OSTATNI.gole + 314, miejsca = 5, zagroda = { { "smoczek", "gold", "big" }, { "lis", "zwykly", "normal" }, { "lis", "zwykly", "normal" }, { "lis", "zwykly", "normal" }, { "kaczka", "zwykly", "normal" } }, odkryte = { "smoczek", "lis", "kaczka" } }, losowe(4))
		g.proby = true
		local x, brak = W.nastepnyBohater(g.stan)
		spr(x == DWOJKA and brak == 0, "stary gracz: Two przy najbliższym golu") rowne(ilu(g, "dwojka"), 0, "samo wczytanie nic nie daje")
		akcja(g, "strefa", "trawa")
		for i, b in K.NAGRODY do
			local n, ile = W.nastepnaNagroda(g.stan)
			spr(n == b and ile == 0, "zaległa nagroda czeka na następny gol", b.id)
			local p, w = gol(g)
			if not b.bohater then
				spr(w.nagroda == b.id and g.stan.skille[b.id] == 1 and K.wg.PETY[p.id].strefa == "trawa", "zaległy strzał razem ze zwykłym zwierzakiem", i, p.id)
				local gdzie, nr = Stan.gdzie(g, p.uid)
				Stan.przenies(g, gdzie, nr) -- ten zwierzak nie bierze udziału w dalszej części
				continue
			end
			spr(p.id == b.id and p.nowy and w.nagroda == nil, "zaległości po jednym na gol", i, p.id)
			spr(p.gdzie == "plecak" and p.dochod == b.razy * W.dochod("smoczek", "gold", "big"), "pełna zagroda: bohater czeka w plecaku", p.id, p.gdzie, p.dochod)
		end
		local p = gol(g)
		spr(K.wg.PETY[p.id].strefa == "trawa" and W.nastepnyBohater(g.stan) == nil, "po zaległościach znów losowanie", p.id)
		local zarobki = {}
		for _, l in { g.stan.zagroda, g.stan.plecak } do for _, y in l do table.insert(zarobki, y.dochod) end end
		table.sort(zarobki, function(a, b) return a > b end)
		akcja(g, "zagroda", "najlepsze")
		for i = 1, g.stan.miejsca do rowne(g.stan.zagroda[i].dochod, zarobki[i], "BEST stawia w zagrodzie najlepszych, także bohaterów: miejsce " .. i) end
		local _, gdzie = jeden(g, "dama") rowne(gdzie, "zagroda", "BEST: Lady Eight zarabia więcej niż najlepszy zwykły")
	end
	-- nie do sprzedania: pojedynczo, hurtem ani sam z siebie przy pełnym plecaku
	do
		local g = gracz(500)
		Stan.dodajZwierzaka(g, "krolik", "zwykly", "normal")
		Stan.ustaw(g, "najlepszy", 0) -- najsłabsi, jacy mogą być
		for _, p in K.BOHATEROWIE do Stan.dodajZwierzaka(g, p.id) end
		Stan.ustaw(g, "monety", 1000)
		local s = g.stan
		local function odmowa(...)
			local ok, x = akcja(g, ...)
			spr(ok == false and x == SPRZEDAZ and s.monety == 1000 and kazdy(g), "bohatera nie da się sprzedać", x, ...)
		end
		odmowa("zagroda", "sprzedaj", jeden(g, "dwojka").uid)
		for _, b in K.BOHATEROWIE do
			local p, gdzie = jeden(g, b.id)
			if gdzie == "zagroda" then spr(akcja(g, "zagroda", "zdejmij", p.uid), "bohater schodzi do plecaka", b.id) end
			odmowa("zagroda", "sprzedaj", jeden(g, b.id).uid)
		end
		rowne(#s.plecak, #K.BOHATEROWIE, "bohaterowie w plecaku")
		odmowa("zagroda", "wiele", { jeden(g, "dwojka").uid })
		odmowa("zagroda", "wiele", { jeden(g, "dwojka").uid, jeden(g, "dama").uid, 99999 })
		local ok, x = akcja(g, "zagroda", "wiele", { 99999 })
		spr(ok == false and x == "Not owned", "cudzy numer ma własną odmowę", x)
		while #s.zagroda < s.miejsca do Stan.dodajZwierzaka(g, "lis", "zwykly", "normal") end
		for _ = 1, 3 do Stan.dodajZwierzaka(g, "kaczka", "zwykly", "normal") end
		local wszystkie = {}
		for _, p in s.plecak do table.insert(wszystkie, p.uid) end
		local cena = 3 * W.dochod("kaczka") * K.SPRZEDAZ
		ok, x = akcja(g, "zagroda", "wiele", wszystkie)
		spr(ok and x.ile == 3 and x.monety == cena and s.monety == 1000 + cena and #s.plecak == #K.BOHATEROWIE and kazdy(g), "hurt omija bohaterów", x)
		Stan.ustaw(g, "najlepszy", 0)
		Stan.przelicz(g)
		for _ = 1, K.PLECAK + 40 do Stan.dodajZwierzaka(g, "sfinks", "gold", "big") end
		spr(#s.plecak == K.PLECAK and kazdy(g), "pełny plecak nie sprzedaje bohatera", #s.plecak)
	end
	-- bohater przychodzi do pełnej zagrody i pełnego plecaka: zostaje, sprzedaje się najsłabszy; same chronione zwierzaki też go nie wypchną
	for _, czym in { { "sfinks", "zwykly", "normal" }, { "sfinks", "ruby", "infinite" } } do
		local g = gracz(1)
		for _ = 1, K.MIEJSCA + K.PLECAK do Stan.dodajZwierzaka(g, czym[1], czym[2], czym[3]) end
		local p, w = gol(g)
		spr(p.id == "dwojka" and p.gdzie == "plecak" and ilu(g, "dwojka") == 1, "bohater wchodzi do pełnego plecaka", p.id, p.gdzie)
		if czym[2] == "zwykly" then spr(w.sprzedany and w.sprzedany.pet.id == "sfinks" and #g.stan.plecak == K.PLECAK, "robi mu miejsce najsłabszy", #g.stan.plecak) else spr(w.sprzedany == nil and #g.stan.plecak == K.PLECAK + 1, "obok samych chronionych stoi ponad limit", #g.stan.plecak) end
	end
	-- panel admina: drugi egzemplarz nie powstanie, a scena z kapsułą da się obejrzeć jeszcze raz; wymuszony zwierzak ma pierwszeństwo, bohater czeka na następny gol
	do
		local g = gracz()
		akcja(g, "proba", { pet = { "dwojka", "ruby", "infinite" }, ile = 7 }) akcja(g, "proba", { pet = { id = "dama" } })
		spr(ilu(g, "dwojka") == 1 and ilu(g, "dama") == 1 and jeden(g, "dwojka").wariant == "zwykly" and jeden(g, "dwojka").rozmiar == DWOJKA.rozmiar, "panel dodaje bohatera raz, w jego postaci")
		local uid = jeden(g, "dwojka").uid
		akcja(g, "proba", { wymusPet = { "dwojka" } })
		local p = gol(g)
		spr(p.id == "dwojka" and p.uid == uid and not p.nowy and ilu(g, "dwojka") == 1 and #g.stan.zagroda == 2, "wymuszony bohater drugi raz to ten sam", p.uid, uid)
		local q = gracz()
		akcja(q, "proba", { gole = 87 }) rowne(q.stan.gole, 87, "panel ustawia gole")
		akcja(q, "proba", { wymusPet = { "lis", "gold", "normal" } })
		local a, b = gol(q), gol(q)
		local n, wn = gol(q)
		local c, d = gol(q), gol(q)
		spr(a.id == "lis" and b.id == "dwojka" and c.id == "dama" and K.wg.PETY[d.id].strefa == "trawa", "wymuszony ma pierwszeństwo, bohater przychodzi golem później", a.id, b.id, c.id, d.id)
		spr(wn.nagroda == "bracia" and K.wg.PETY[n.id].strefa == "trawa", "między nimi strzał za gole", n.id, wn.nagroda)
		akcja(q, "proba", { reset = true, sila = 1e9 })
		rowne(ilu(q, "dwojka") + q.stan.gole, 0, "po wyzerowaniu gry od nowa") gol(q) rowne(gol(q).id, "dwojka", "i znów przy drugim golu")
	end
	-- zepsuty zapis: powtórzony bohater zostaje jeden i we własnej postaci; bohater, który zginął, wraca przy następnym golu
	do
		local g = Stan.wczytaj({ gole = 90, sila = 1e9, zagroda = { { "dwojka", "ruby", "infinite" }, { "krolik", "zwykly", "normal" } }, plecak = { { "dwojka", "zwykly", "small" }, { "kaczka", "zwykly", "normal" } }, odkryte = { "dwojka", "dama" } }, losowe(8))
		local p, gdzie = jeden(g, "dwojka")
		spr(ilu(g, "dwojka") == 1 and gdzie == "zagroda" and p.wariant == "zwykly" and p.rozmiar == DWOJKA.rozmiar and p.dochod == W.dochod("kaczka") and #g.stan.plecak == 1, "powtórzony bohater w zapisie")
		akcja(g, "strefa", "trawa")
		local _, wn = gol(g)
		rowne(wn.nagroda, "bracia", "strzał za gole nie czeka na drugie miejsce w kolejce")
		local d = gol(g)
		spr(d.id == "dama" and not d.nowy and ilu(g, "dama") == 1, "zgubiony bohater wraca", d.id)
	end

	-- STRZAŁ ZA GOLE (Red Thread): prawdziwa droga jednego gola: zwierzak z kapsuły i strzał naraz, zakładanie, zapis, zaległości, panel
	do
		local g = gracz(NICI.gole - 1)
		for _, b in K.BOHATEROWIE do if b.gole < NICI.gole then Stan.dodajZwierzaka(g, b.id) end end
		local n, brak = W.nastepnaNagroda(g.stan)
		spr(n == NICI and brak == 1, "został jeden gol", n and n.id, brak)
		local ok, x = akcja(g, "zaloz", "skille", "bracia")
		spr(ok == false and x == "Not owned" and g.stan.skill == "zwykly", "przed nagrodą nie da się go założyć", x)
		table.clear(g.zmiany)
		local ile = #g.stan.zagroda + #g.stan.plecak
		local p, w = gol(g)
		spr(w.nagroda == "bracia" and g.stan.skille.bracia == 1 and g.zmiany.skille and #g.stan.zagroda + #g.stan.plecak == ile + 1 and K.wg.PETY[p.id].strefa == "trawa", "gol daje i zwierzaka, i strzał", p.id, w.nagroda)
		spr(g.stan.skill == "zwykly", "sam się nie zakłada: gracz wybiera na karcie")
		spr(akcja(g, "zaloz", "skille", "bracia") and g.stan.skill == "bracia", "zakłada się jak każdy inny")
		local n2, brak2 = W.nastepnaNagroda(g.stan)
		spr(n2 == DAMA and brak2 == DAMA.gole - NICI.gole, "potem czeka Lady Eight", brak2)
		for _ = 1, 4 do
			p, w = gol(g)
			spr(w.nagroda == nil and g.stan.skille.bracia == 1, "drugi raz już nie przychodzi")
		end
		local q = Stan.wczytaj(Stan.doZapisu(g), losowe(3))
		q.proby = true
		spr(q.stan.skille.bracia == 1 and q.stan.skill == "bracia" and next(q.zmiany) == nil and (W.nastepnaNagroda(q.stan)) == DAMA, "po wczytaniu jest i zostaje założony", q.stan.skill)
		-- siła strzału idzie za najlepszym z notatników, więc nowy strzał z notatnika od razu wzmacnia też ten
		akcja(q, "proba", { skill = "smok" }) akcja(q, "zaloz", "skille", "bracia")
		local sz, si = W.strzal(q.stan)
		spr(q.stan.skill == "bracia" and sz == 10 and si == 20000, "idzie za najlepszym z notatników", sz, si)
	end
	do -- gol wystukany w siłowaniu daje go tak samo
		local g = gracz(NICI.gole - 1)
		Stan.dodajZwierzaka(g, "dwojka")
		Stan.ustaw(g, "sila", K.wg.STREFY.trawa.sila * 0.9)
		local ok, w = akcja(g, "strzal", 1)
		spr(ok and not w.gol and w.tap and w.nagroda == nil and g.stan.skille.bracia == nil, "strzał do wystukania nagrody jeszcze nie daje", w)
		czas += 2
		local ok2, w2 = Akcje.wykonaj(g, czas, "tap", w.tap.potrzeba)
		spr(ok2 and w2.gol and w2.nagroda == "bracia" and w2.pet and g.stan.skille.bracia == 1, "wystukany gol też daje strzał", w2)
	end
	do -- stary gracz, który ma już bohaterów i 300 goli: strzał przychodzi przy najbliższym golu, sam z siebie nie
		local stary = { sila = 1e9, gole = 300, zagroda = { { "dwojka", "zwykly", "small" }, { "dama", "zwykly", "huge" }, { "jedynka", "zwykly", "huge" } }, plecak = {}, skille = { smok = 2 }, skill = "smok" }
		local g = Stan.wczytaj(stary, losowe(4))
		g.proby = true
		spr(g.stan.skille.bracia == nil and next(g.zmiany) == nil, "samo wczytanie strzału nie daje")
		akcja(g, "strefa", "trawa")
		local p, w = gol(g)
		spr(w.nagroda == "bracia" and K.wg.PETY[p.id].strefa == "trawa" and g.stan.skill == "smok", "zaległy strzał przy pierwszym golu po powrocie", w.nagroda)
		local n, brak = W.nastepnaNagroda(g.stan)
		spr(n == OSTATNI and brak == OSTATNI.gole - 301, "a potem czeka ostatni bohater", brak)
		-- zepsuty wpis w zapisie nie zabiera nagrody na zawsze: przychodzi jeszcze raz, i tylko raz
		for _, zle in { "x", 0, -2, 0 / 0, {}, false } do
			local h = Stan.wczytaj({ sila = 1e9, gole = 90, skille = { bracia = zle }, skill = "bracia", zagroda = { { "dwojka", "zwykly", "small" }, { "dama", "zwykly", "huge" } } }, losowe(4))
			spr(h.stan.skille.bracia == nil and h.stan.skill == "zwykly", "zepsuty wpis strzału za gole", h.stan.skill)
			akcja(h, "strefa", "trawa")
			local _, a = gol(h)
			local _, b = gol(h)
			spr(a.nagroda == "bracia" and b.nagroda == nil and h.stan.skille.bracia == 1, "wraca przy następnym golu", a.nagroda, b.nagroda)
		end
		rowne(Stan.wczytaj({ gole = 90, skille = { bracia = 5 } }, losowe(4)).stan.skille.bracia ~= nil, true, "wpis z większą liczbą to dalej ten sam strzał")
	end
	do -- panel admina: wymuszony zwierzak i strzał za gole mieszczą się w jednym golu, z notatnika nie da się go wymusić, a reset i oddanie zaczynają od nowa
		local g = gracz(NICI.gole - 1)
		Stan.dodajZwierzaka(g, "dwojka")
		akcja(g, "proba", { wymusPet = { "lis", "gold", "normal" }, wymusSkill = "bracia" })
		rowne(g.wymusSkill, nil, "z notatnika nie da się go wymusić")
		local p, w = gol(g)
		spr(p.id == "lis" and p.wariant == "gold" and w.nagroda == "bracia", "wymuszony zwierzak i strzał w jednym golu", p.id, w.nagroda)
		akcja(g, "zaloz", "skille", "bracia")
		akcja(g, "proba", { gole = NICI.gole - 1, oddajSkill = "bracia" })
		spr(g.stan.skille.bracia == nil and g.stan.skill == "zwykly" and g.stan.gole == NICI.gole - 1, "oddany schodzi z kotka i czeka na swój gol", g.stan.skill)
		p, w = gol(g)
		rowne(w.nagroda, "bracia", "i przychodzi jeszcze raz")
		akcja(g, "proba", { skill = "smok" }) akcja(g, "proba", { oddajSkill = "smok" })
		spr(g.stan.skille.smok == 1, "oddać można tylko strzał za gole")
		akcja(g, "proba", { skill = "bracia" }) rowne(g.stan.skille.bracia, 1, "panel nie robi drugiego egzemplarza") rowne(g.stan.skill, "bracia", "panel zakłada")
		akcja(g, "proba", { reset = true, sila = 1e9 })
		spr(g.stan.skille.bracia == nil and g.stan.skill == "zwykly" and g.stan.gole == 0, "reset zabiera strzał za gole", g.stan.skill)
		akcja(g, "proba", { wszystko = "skille" }) spr(g.stan.skille.bracia == 1, "WSZYSTKIE SKILLE dają też ten")
		g.proby = false
		local ok = akcja(g, "proba", { oddajSkill = "bracia" })
		spr(ok == false and g.stan.skille.bracia == 1, "zwykły gracz niczego tak nie odda")
	end
end

---------------------------------------------------------------- SAMOUCZEK: krok wynika ze stanu gry, idzie tylko do przodu, a stary gracz go nie widzi
do
	local S = K.SAMOUCZEK
	local ILE = #S.kroki
	rowne(#S.lejek, ILE + 1, "pomiar: wejście do gry i każdy krok")
	spr(S.stoi[1] < S.stoi[2] and S.szczescie > 0 and S.szczescie < 1 and S.gole < K.BOHATEROWIE[#K.BOHATEROWIE].gole and S.poznane[1] == "zagroda", "liczby samouczka")
	spr(K.wg.PETY[S.przewodnik].bohater and K.wg.PETY[S.przewodnik].gole == 2, "przewodnik dołącza przy drugim golu, tak jak obiecuje w szóstym kroku")
	rowne(S.prezent, K.BRAMKI[2].cena + K.BUTY[1].cena + K.NOTATNIKI[1].cena, "prezent starcza dokładnie na zakupy z samouczka")
	local widziane = {}
	for _, l in { S.kroki, S.poznane, S.lejek } do for _, x in l do spr(type(x) == "string" and (l == S.poznane or not widziane[x]), "nazwy się nie powtarzają", x) widziane[x] = true end end
	local czas = 0
	local function a(g, ...) czas += 100 local ok, w = Akcje.wykonaj(g, czas, ...) Stan.samouczek(g) return ok, w end
	local function kop(g, ile) for _ = 1, ile do czas += 1 Akcje.kop(g, czas) Stan.samouczek(g) end end
	local function nowa(ziarno) local g = Stan.wczytaj(nil, losowe(ziarno or 5)) g.proby = true return g end
	local function krok(g, ile, co) rowne(g.stan.samouczek, ile, "samouczek, " .. co) end
	local function kopia(g) return Stan.wczytaj(Stan.doZapisu(g), losowe(3)) end -- wyjście i powrót

	-- cała droga nowego gracza, a po każdym kroku wyjście i powrót: numer zostaje
	do
		local g = nowa()
		krok(g, 1, "nowy gracz") rowne(next(g.stan.poznane), nil, "nowy gracz niczego nie widział") rowne(g.lejek, 0, "nowego gracza mierzymy")
		local function sprawdz(ile, co)
			krok(g, ile, co)
			local h = kopia(g)
			rowne(h.stan.samouczek, ile, "po powrocie, " .. co) rowne(next(h.zmiany), nil, "po wczytaniu nic nie czeka")
			Stan.samouczek(h) rowne(h.stan.samouczek, ile, "po powrocie dalej ten sam, " .. co)
		end
		sprawdz(1, "wejście")
		kop(g, 1) sprawdz(2, "pierwsze kopnięcie")
		spr(g.zmiany.samouczek, "zmiana kroku idzie do klienta")
		kop(g, K.STREFY[1].sila - 2) sprawdz(2, "jeszcze za słaby")
		kop(g, 1) sprawdz(3, "starczy na pierwszego bramkarza") rowne(W.silaRazem(g.stan), K.STREFY[1].sila, "dokładnie tyle siły")
		a(g, "strefa", "trawa") krok(g, 3, "samo wejście na boisko")
		g.pilka = true Stan.samouczek(g) sprawdz(4, "ma piłkę")
		g.pilka = false Stan.samouczek(g) krok(g, 4, "zgubiona piłka nie cofa kroku")
		local ok, w = a(g, "strzal", 1)
		spr(ok and w.gol and g.pilka, "pierwszy gol") sprawdz(5, "pierwszy gol")
		spr(a(g, "samouczek", "obrona") and g.stan.poznane.obrona and not g.stan.poznane.zagroda, "zdanie zapamiętane") krok(g, 5, "zdanie nie przesuwa kroku")
		ok, w = a(g, "samouczek", "zagroda")
		spr(ok and w.krok == 5 and g.stan.poznane.zagroda and g.zmiany.poznane, "zagroda zobaczona") sprawdz(6, "zagroda") spr(kopia(g).stan.poznane.zagroda and kopia(g).stan.poznane.obrona, "poznane w zapisie")
		ok, w = a(g, "strzal", 1)
		spr(ok and w.pet.id == "dwojka" and w.pet.nowy, "drugi gol to Two") sprawdz(7, "Two w drużynie")
		rowne(w.prezent, S.prezent, "prezent w wyniku") spr(g.stan.monety >= S.prezent, "prezent w kieszeni", g.stan.monety)
		ok, w = a(g, "strzal", 1) rowne(w.prezent, nil, "prezent tylko raz") krok(g, 7, "gol bez skilla nie przesuwa zakupów") rowne(g.stan.poznane.popis, nil, "zwykłe kopnięcie to nie popis")
		a(g, "strefa", nil)
		g.stan.monety = S.prezent -- co do monety
		spr(a(g, "kup", "bramki", K.BRAMKI[2].id), "bramka") sprawdz(8, "bramka")
		spr(a(g, "kup", "buty", K.BUTY[1].id), "buty") sprawdz(9, "buty")
		spr(a(g, "kup", "notatniki", K.NOTATNIKI[1].id), "notatnik") rowne(g.stan.monety, 0, "starczyło co do monety") sprawdz(9, "kupiony, ale jeszcze zamknięty")
		ok, w = a(g, "otworzNotatnik", 1) spr(ok, "otwarty") sprawdz(10, "ma skill")
		a(g, "samouczek", "zwierzaki") krok(g, 10, "najpierw ekwipunek") g.stan.poznane.zwierzaki = nil
		a(g, "samouczek", "ekwipunek") sprawdz(11, "obejrzał ekwipunek") a(g, "samouczek", "zwierzaki") sprawdz(12, "zna zagrodę")
		a(g, "strefa", "trawa") a(g, "strzal", 1) krok(g, 12, "gol zwykłym kopnięciem")
		spr(a(g, "zaloz", "skille", w.skill), "założony") krok(g, 12, "samo założenie to jeszcze nie popis")
		ok, w = a(g, "strzal", 1) spr(w.gol, "gol ze skillem") sprawdz(0, "zobaczył skill")
		a(g, "strzal", 1) kop(g, 5) a(g, "samouczek", "zagroda") sprawdz(0, "nie zaczyna się drugi raz")
		rowne(g.pominiety, nil, "kto przeszedł, ten nie dał SKIP") a(g, "samouczek", "pomin") rowne(g.pominiety, nil, "SKIP po końcu nic nie znaczy")
	end
	-- kolejność z życia: dwa gole bez oglądania zagrody, gol wystukany przed 25 siły, kopnięcia po golu
	do
		local g = nowa()
		kop(g, 20) a(g, "strefa", "trawa") krok(g, 2, "20 siły")
		g.pilka = true Stan.samouczek(g) krok(g, 2, "za słaby, chociaż z piłką")
		local ok, w = a(g, "strzal", 1)
		czas += 2
		local ok2, w2 = Akcje.wykonaj(g, czas, "tap", w.tap.potrzeba)
		Stan.samouczek(g)
		spr(ok and ok2 and w2.gol, "gol wystukany") krok(g, 5, "gol wystukany przeskakuje wcześniejsze")
		kop(g, 10) krok(g, 5, "trening po golu nie cofa")
		a(g, "strzal", 1) krok(g, 7, "drugi gol bez oglądania zagrody też prowadzi do sklepów") rowne(Stan.postep(g), 6, "postęp")
		-- kto kupił buty i notatnik przed bramką, przeskakuje
		g.stan.monety = 5000 a(g, "kup", "buty", K.BUTY[2].id) krok(g, 7, "buty przed bramką") a(g, "kup", "notatniki", K.NOTATNIKI[1].id) a(g, "otworzNotatnik", 1) krok(g, 7, "notatnik przed bramką")
		a(g, "kup", "bramki", K.BRAMKI[3].id) krok(g, 10, "inna bramka też się liczy")
		-- strzał za gole to jeszcze nie notatnik
		local h = nowa() h.stan.zagroda = g.stan.zagroda h.stan.bramki, h.stan.buty, h.stan.skille = g.stan.bramki, g.stan.buty, { bracia = 1 } rowne(Stan.postep(h), 8, "Red Thread nie zalicza notatnika")
	end
	-- SKIP w każdym kroku: zero już na zawsze, a postęp liczy się dalej
	for ile = 1, ILE do
		local g = nowa(ile)
		if ile >= 2 then kop(g, 1) end
		if ile >= 3 then kop(g, 40) end
		if ile >= 4 then g.pilka = true Stan.samouczek(g) end
		if ile >= 5 then a(g, "strefa", "trawa") a(g, "strzal", 1) end
		if ile >= 6 then a(g, "samouczek", "zagroda") end
		if ile >= 7 then a(g, "strzal", 1) g.stan.monety = 1e4 end
		if ile >= 8 then a(g, "kup", "bramki", K.BRAMKI[2].id) end
		if ile >= 9 then a(g, "kup", "buty", K.BUTY[1].id) end
		if ile >= 10 then a(g, "kup", "notatniki", K.NOTATNIKI[1].id) a(g, "otworzNotatnik", 1) end
		if ile >= 11 then a(g, "samouczek", "ekwipunek") end
		if ile >= 12 then a(g, "samouczek", "zwierzaki") end
		krok(g, ile, "przed SKIP")
		local ok, w = a(g, "samouczek", "pomin")
		spr(ok and w.krok == 0 and g.stan.samouczek == 0 and g.pominiety == ile and g.zmiany.samouczek, "SKIP w kroku " .. ile, w, g.pominiety)
		g.pominiety = nil
		a(g, "samouczek", "pomin") rowne(g.pominiety, nil, "drugi SKIP nic nie znaczy")
		kop(g, 30) a(g, "strefa", "trawa") a(g, "strzal", 1) krok(g, 0, "po SKIP już nie wraca") spr(Stan.postep(g) >= 4, "postęp po SKIP", Stan.postep(g))
		krok(kopia(g), 0, "SKIP w zapisie")
	end
	-- stare zapisy: jest gol, więc samouczka nie ma i zdań też nie; bez gola zaczyna się od tego, co gracz już umie. Ani jednych, ani drugich nie mierzymy
	do
		local g = Stan.wczytaj({ gole = 1, sila = 30, zagroda = { { "krolik", "zwykly", "normal" } } }, losowe(1))
		krok(g, 0, "stary gracz z golem") Stan.samouczek(g) krok(g, 0, "stary gracz z golem dalej bez")
		for _, id in S.poznane do spr(g.stan.poznane[id], "stary gracz zna wszystko", id) end
		rowne(g.lejek, nil, "starego gracza nie mierzymy") rowne(kopia(g).lejek, nil, "także po powrocie")
		for _, p in { { {}, 1 }, { { sila = 3 }, 2 }, { { sila = 25 }, 3 }, { { sila = 25, gole = 0 }, 3 } } do
			g = Stan.wczytaj(p[1], losowe(1)) Stan.samouczek(g)
			krok(g, p[2], "stary zapis bez gola") rowne(g.lejek, nil, "bez pomiaru") rowne(next(g.stan.poznane), nil, "niczego nie widział")
		end
	end
	-- zepsute pola nie psują gry
	for _, x in { 0 / 0, -3, 1e300, math.huge, 2.7, "3", {}, true } do
		local g = Stan.wczytaj({ gole = 0, samouczek = x, poznane = x, lejek = x }, losowe(1))
		local n = g.stan.samouczek
		spr(n >= 0 and n <= ILE and n % 1 == 0 and next(g.stan.poznane) == nil and (g.lejek == nil or g.lejek >= 0 and g.lejek % 1 == 0), "zepsuty numer kroku", x, n, g.lejek)
		Stan.samouczek(g) kop(g, 1) Stan.doZapisu(g)
	end
	do
		local g = Stan.wczytaj({ gole = 3, samouczek = 5, poznane = { "obrona", "nic", 7, {}, "obrona", "bohater" }, lejek = 4 }, losowe(1))
		krok(g, 5, "zapisany krok ma pierwszeństwo przed golami") rowne(g.lejek, 4, "pomiar idzie dalej")
		rowne(table.concat(Stan.doZapisu(g).poznane, ","), "bohater,obrona", "tylko znane zdania")
	end
	-- śmieci od klienta
	do
		local g = nowa()
		for _, x in { 0, 1, 6, 0 / 0, {}, true, "", "trening", "POMIN", "pomin ", "nic" } do
			local ok, w = a(g, "samouczek", x)
			spr(ok == false and w == "Bad request" and g.stan.samouczek == 1 and next(g.stan.poznane) == nil, "złe słowo", x, w)
		end
		local ok, w = a(g, "samouczek")
		spr(ok == false and w == "Bad request", "brak słowa")
	end
	-- panel admina: samouczek od nowa u bogatego gracza. Znika tylko to, co robi z niego silnego, i Two; całość da się przejść jeszcze raz, dowolnie wiele razy
	do
		local g = nowa(8)
		a(g, "proba", { monety = 5e6, sila = 1e9, poziom = 40, wszystko = "buty" }) a(g, "proba", { wszystko = "bramki" }) a(g, "proba", { skill = "smok", notatnik = K.NOTATNIKI[1].id }) a(g, "proba", { skill = "bracia" }) a(g, "zaloz", "skille", "smok")
		a(g, "strefa", "trawa")
		for _ = 1, 9 do a(g, "strzal", 3) end
		krok(g, 10, "weteran, który nie zajrzał do plecaka") a(g, "samouczek", "ekwipunek") a(g, "samouczek", "zwierzaki")
		krok(g, 0, "weteran") spr(W.maBohatera(g.stan, "dwojka"), "weteran ma Two")
		for raz = 1, 3 do
			local s = g.stan
			local ile, uid = #s.zagroda + #s.plecak, g.uid
			local ok = a(g, "proba", { samouczek = true })
			spr(ok and s.samouczek == 1 and s.gole == 0 and s.sila == 0 and s.poziom == 1 and s.xp == 0 and s.xpMax == W.xpMax(1) and next(s.poznane) == nil, "od nowa, raz " .. raz, s.samouczek, s.gole, s.sila)
			spr(W.silaRazem(s) == 0 and W.zaKopniecie(s) == 1 and s.but == false and s.skill == "zwykly", "nic nie mnoży siły", W.silaRazem(s))
			spr(not W.maBohatera(s, "dwojka") and not s.odkryte.dwojka and #s.zagroda + #s.plecak == ile - 1 and g.uid == uid, "Two wyszedł, reszta zwierzaków została", ile)
			spr(s.monety >= 5e6 and next(s.buty) == nil and s.bramki[K.BRAMKI[1].id] and not s.bramki.bramka20 and not s.skille.smok and s.skille.bracia == 1 and #s.notesy == 0, "monety i strzał za gole zostają, a rzeczy ze sklepów zdobywa się od nowa")
			rowne(g.lejek, nil, "próba nie psuje pomiaru") rowne(Stan.postep(g), 0, "postęp od zera") rowne(W.szanseZ(s, "trawa"), "slaby", "znowu słaby")
			kop(g, 1) krok(g, 2, "raz " .. raz) kop(g, 24) krok(g, 3, "raz " .. raz) g.pilka = true Stan.samouczek(g) krok(g, 4, "raz " .. raz)
			a(g, "strzal", 1) krok(g, 5, "raz " .. raz) a(g, "samouczek", "zagroda") krok(g, 6, "raz " .. raz)
			local _, w = a(g, "strzal", 1)
			spr(w.pet.id == "dwojka" and w.pet.nowy, "Two przychodzi jak pierwszy raz", w.pet.id, w.pet.nowy) krok(g, 7, "raz " .. raz) rowne(w.prezent, S.prezent, "prezent też")
			a(g, "kup", "bramki", K.BRAMKI[2].id) a(g, "kup", "buty", K.BUTY[1].id) a(g, "kup", "notatniki", K.NOTATNIKI[1].id) krok(g, 9, "raz " .. raz)
			_, w = a(g, "otworzNotatnik", 1) a(g, "zaloz", "skille", w.skill) krok(g, 10, "raz " .. raz) a(g, "strzal", 1) krok(g, 10, "gol ze skillem przed plecakiem") a(g, "samouczek", "ekwipunek") krok(g, 11, "raz " .. raz) a(g, "samouczek", "zwierzaki") krok(g, 0, "raz " .. raz)
		end
		a(g, "proba", { reset = true }) krok(g, 1, "RESET ALL też zaczyna od początku") rowne(next(g.stan.poznane), nil, "RESET ALL: niczego nie widział")
		g.proby = false
		local ok, w = a(g, "proba", { samouczek = true })
		spr(ok == false and w == "Unknown action", "zwykły gracz tego nie zrobi", w)
	end
end

---------------------------------------------------------------- skróty dużych liczb
for _, p in { { 0, "0" }, { 9999, "9999" }, { 10000, "10K" }, { 10959, "10.95K" }, { 999999, "999.9K" }, { 1e6, "1M" }, { 999999999, "999.9M" }, { 2.5e10, "25B" }, { 9e14, "900T" }, { 999.99e12, "999.9T" }, { 1e15, "1Qa" }, { 1.2345e16, "12.34Qa" },
	{ 9.9999e17, "999.9Qa" }, { 1e18, "1Qi" }, { 9.9999e20, "999.9Qi" }, { 1e21, "1Sx" }, { 5.4e21, "5.4Sx" }, { 1.8e23, "180Sx" }, { -2.5e15, "-2.5Qa" }, { 0 / 0, "0" } } do rowne(L.skrot(p[1]), p[2], "skrót") end
do
	local los, dl, poprz = losowe(9), 0, 0
	for i = 1, 40000 do
		local n = math.floor(10 ^ (i / 40000 * 22)) -- do sufitu monet
		local t = L.skrot(n)
		local c, litera = t:match("^([%d.]+)(%a*)$")
		local z = c and tonumber(c) * 1000 ^ (table.find(L.LITERY, litera) or 0)
		spr(c ~= nil and #c:gsub("%.", "") <= 4 and z <= n * (1 + 1e-9) and z >= n * 0.999 and z >= poprz * (1 - 1e-9), "skrót nie pokazuje więcej, niż jest, i rośnie razem z liczbą", n, t)
		dl, poprz = math.max(dl, #t), z
	end
	rowne(dl, 7, "najdłuższy skrót: 12.34Qa") -- tyle znaków musi zmieścić każde miejsce z monetami
end
rowne(Stan.NAJWIECEJ, 1e27, "sufit monet") rowne(L.skrot(Stan.NAJWIECEJ), "1Oc", "jego skrót") -- litery K, M, B, T, Qa, Qi, Sx, Sp, Oc wystarczają na wszystko
-- w sklepach najwyżej Qi (do krainy olimp najwyżej Qa) i sześć znaków, nad bramkarzem najwyżej Qa; Sx może się pojawić tylko w portfelu, w łącznym dochodzie i w cenie sprzedaży zwierzaków, których prawie nikt nie zobaczy
for _, gr in { K.BUTY, K.BRAMKI, K.NOTATNIKI } do for _, x in gr do spr(x.cena < 1e20 and #L.skrot(x.cena) <= 6, "cena krótka i bez Sx: " .. x.id) end end
for _, id in { "but24", "bramka21", "notes9" } do spr((K.wg.BUTY[id] or K.wg.BRAMKI[id] or K.wg.NOTATNIKI[id]).cena < 1e18, "cena bez Qi: " .. id) end
for _, x in K.CENY_MIEJSC do spr(x < 1e15, "cena miejsca bez Qa") end
for _, x in K.STREFY do spr(x.sila < 2 ^ 53 and x.sila % 1 == 0 and #L.skrot(x.sila) <= 5 and x.sila - 1 < x.sila, "siła bramkarza krótka i dokładna: " .. x.id) end -- 2^53: dotąd porównanie przy golu jest co do jedności
for _, x in K.PETY do spr(W.dochod(x.id, "diamond", "colossal") < 1e18, "dochód zwierzaka bez Qi: " .. x.id) end
for _, x in K.SKILLE do spr(x.sila < 2 ^ 53 and x.sila % 1 == 0 and #L.skrot(x.sila) <= 5, "siła skilla krótka i co do jedności: " .. x.id) end
-- najdroższy zwierzak gry (STELLAR ULTIMATE Blossom Dragon): liczby są dokładne, mieszczą się w suficie i w siedmiu znakach
do
	local naj, co = 0, nil
	for _, p in K.PETY do for _, w in K.WARIANTY do for _, r in K.ROZMIARY do
		local d = W.dochod(p.id, w.id, r.id)
		-- powyżej 2^53 dokładne są tylko niektóre liczby całkowite: dochód = cyfry × 5^zera × 2^zera i jest dokładny, gdy cyfry × 5^zera mieszczą się w 2^53
		local cyfry, zera = p.dochod, 0
		while cyfry % 10 == 0 do cyfry /= 10 zera += 1 end
		cyfry *= w.mnoznik * r.mnoznik
		while cyfry % 10 == 0 do cyfry /= 10 zera += 1 end
		local dwojki = 0 -- potęgi dwójki nie kosztują dokładności
		while cyfry % 2 == 0 do cyfry /= 2 dwojki += 1 end
		spr(d % 1 == 0 and (d < 2 ^ 53 or cyfry * 5 ^ zera < 2 ^ 53 and d == cyfry * 5 ^ zera * 2 ^ (zera + dwojki)), "dochód jest dokładną liczbą całkowitą", p.id, w.id, r.id, d)
		local cena = W.cenaSprzedazy({ id = p.id, wariant = w.id, rozmiar = r.id })
		spr(math.abs(cena / K.SPRZEDAZ - d) <= 1e-15 * d and cena < Stan.NAJWIECEJ and #L.skrot(d) <= 7 and #L.skrot(cena) <= 7, "cena sprzedaży dokładna, pod sufitem i krótka", p.id, w.id, r.id, cena)
		if d > naj then naj, co = d, p.id .. "/" .. w.id .. "/" .. r.id end
	end end end
	rowne(co, "ryu/stellar/ultimate", "najdroższy zwierzak") rowne(naj, 8e14 * 25000 * 12000, "jego dochód")
	rowne(L.skrot(naj), "240Sx", "jego skrót") rowne(L.skrot(naj * K.SPRZEDAZ), "14.4Sp", "cena sprzedaży") rowne(L.skrot(20 * naj), "4.8Sp", "dwadzieścia takich")
	spr(#L.skrot(2 * 20 * 40 * naj) <= 7, "dwadzieścia Eclipse Dragon od takiego rekordu, z 2X PAWS", L.skrot(2 * 20 * 40 * naj))
	rowne(W.dochod("kirin", "ruby", "infinite"), 1.2e13 * 250 * 450, "zwierzaki z olimpu zarabiają tyle, co przedtem")
	rowne(W.dochod("tygrys", "ruby", "infinite"), 1.5e10 * 250 * 450, "zwierzaki z kosmosu zarabiają tyle, co przedtem")
	spr(#W.napisSzansy(W.szansa("ryu", "ruby", "infinite")) <= #"1 in 9999Qa", "najrzadszy zwierzak", W.napisSzansy(W.szansa("ryu", "ruby", "infinite")))
	spr(#W.napisSzansy(W.szansa("ryu", "stellar", "ultimate")) <= #"1 in 9999Qa", "najrzadszy z nowych materiałów", W.napisSzansy(W.szansa("ryu", "stellar", "ultimate")))
end

---------------------------------------------------------------- katalog: porządek liczb
local function rosnie(lista, pole, luzno) for i = 2, #lista do spr(lista[i][pole] > lista[i - 1][pole] or luzno and lista[i][pole] == lista[i - 1][pole], lista[i].id .. "." .. pole .. " rośnie") end end
rosnie(K.BUTY, "cena") rosnie(K.BUTY, "szybkosc", true) rosnie(K.BRAMKI, "cena") rosnie(K.BRAMKI, "kop") rosnie(K.NOTATNIKI, "cena")
rosnie(K.STREFY, "sila") rosnie(K.STREFY, "droga") rosnie(K.BUTY, "sila", true) rosnie(K.STREFY, "maks") rosnie(LOSOWE, "szczescie") rosnie(K.WARIANTY, "mnoznik") rosnie(K.ROZMIARY, "mnoznik")
for _, b in K.BUTY do spr(b.szczescie == nil, "buty nie dają szczęścia") end
do -- siła rośnie osobno wśród zwykłych i osobno wśród sekretnych: te stoją za zwykłymi, bo mają większe szczęście, ale siłę mają ze swojego notatnika
	local zwykle, tajne = {}, {}
	for _, s in LOSOWE do
		spr(s.rzadkosc == "secret" or #tajne == 0, "sekretne na końcu listy", s.id)
		table.insert(if s.rzadkosc == "secret" then tajne else zwykle, s)
	end
	rowne(#tajne, 5, "pięć strzałów SECRET") rosnie(zwykle, "sila") rosnie(tajne, "sila")
	-- szybkość ma sufit +116%: pod nią strojeni są obrońcy (narzedzia/obroncy_test). Od but24 nowe buty dają samą siłę
	for _, b in K.BUTY do spr(b.szybkosc <= 116 and (b.nr < 24 or b.szybkosc == 116), "sufit szybkości: " .. b.id, b.szybkosc) end
end
-- miejsca w zagrodzie: na każde jest cena, coraz wyższa
rowne(#K.CENY_MIEJSC, K.MIEJSCA_MAKS - K.MIEJSCA, "tyle cen, ile miejsc do kupienia")
for i = K.MIEJSCA, K.MIEJSCA_MAKS - 1 do
	spr(W.cenaMiejsca(i) == K.CENY_MIEJSC[i - K.MIEJSCA + 1] and (i == K.MIEJSCA or W.cenaMiejsca(i) > W.cenaMiejsca(i - 1)), "cena miejsca " .. i + 1)
end
rowne(W.cenaMiejsca(K.MIEJSCA_MAKS), nil, "więcej się nie da")

---------------------------------------------------------------- ładowanie szczęścia: szybszy kotek nabija wyraźnie szybciej
blisko(W.ladowanie(17), 17, "bez butów: tyle, ile przebiegł")
blisko(W.ladowanie(8), 8, "wolny chód: tyle, ile przeszedł") -- bez kary
for _, x in { 0, -5, 0 / 0 } do rowne(W.ladowanie(x), 0, "ładowanie z " .. tostring(x)) end
print("\nsekundy biegu do pełnego szczęścia (krainy po kolei)")
local poprz
for i = 0, #K.BUTY do
	local b = K.BUTY[i]
	local lad = W.ladowanie(W.szybkosc({ but = b and b.id }))
	-- każda następna para jest wyraźnie lepsza: do but18 szybsza o co najmniej 6% (w ładowaniu), dalej szybkość dochodzi do sufitu i zamiast niej o co najmniej 15% rośnie siła
	if poprz then
		if i <= 18 then spr(lad > poprz * 1.06, b.id .. " ładują wyraźnie szybciej niż poprzednie", lad / poprz)
		else spr((if i <= 24 then lad > poprz else lad == poprz) and b.sila >= 1.15 * K.BUTY[i - 1].sila, b.id .. " kopią wyraźnie mocniej niż poprzednie", lad / poprz, b.sila / K.BUTY[i - 1].sila) end
	end
	poprz = lad
	local w = {}
	for j, x in K.STREFY do w[j] = string.format("%5.1f", x.droga / lad) end
	print(string.format("%-6s x%.2f  %s", b and b.id or "bez", lad / 17, table.concat(w, " ")))
end
spr(poprz > 3 * 17, "najlepsze buty: ponad 3 razy szybciej")
spr(K.wg.STREFY.trawa.droga / 17 < 15, "pierwszy bieg na trawie do 15 s")
-- obrońcy muszą zdążyć: w butach, które ma się w danej krainie, bieg do pełna trwa ponad 7 s, a od kosmosu ponad 9
for strefa, but in { candy = "but12", ocean = "but14", wulkan = "but16", kosmos = "but18", lodowiec = "but20", miasto = "but22", olimp = "but24", widmo = "but26", smocza = "but28" } do
	local s = K.wg.STREFY[strefa].droga / W.ladowanie(W.szybkosc({ but = but }))
	spr(s > (if K.wg.STREFY[strefa].nr >= 6 then 9 else 7) and s < 16, "czas biegu do pełna: " .. strefa .. " w " .. but, s)
end
local ostatnie = W.szybkosc({ but = K.BUTY[#K.BUTY].id })
spr(ostatnie > 30 and ostatnie < 37, "najszybszy kotek jest jeszcze sterowny (boisko ma 64 studa szerokości)", ostatnie) -- przy 52 studach szerokości granicą było 36

---------------------------------------------------------------- rzadkości: drabina, nazwy w krainach i w notatnikach
do
	rowne(#K.DRABINA, 14, "czternaście rzadkości") rowne(K.DRABINA[1], "common", "COMMON na dole") rowne(K.DRABINA[14], "secret", "SECRET na szczycie")
	local ile, nazwy = 0, {}
	for id, r in K.RZADKOSCI do
		if id == "hero" or id == "club" or id == "premium" or table.find(K.NAD, id) then continue end -- nie stoją na drabinie; mają własne testy
		ile += 1
		spr(K.DRABINA[r.nr] == id and r.id == id and r.moc == (if id == "secret" then 8 else math.min(7, r.nr)) and not nazwy[r.nazwa] and (r.kolor2 ~= nil) == (r.nr >= 8 and r.nr <= 13), "wpis rzadkości " .. id)
		nazwy[r.nazwa] = true
	end
	rowne(ile, 14, "każda rzadkość jest na drabinie")
	-- krainy: najzwyklejszy zwierzak ma nazwę coraz wyższą, a pod SECRET zostaje miejsce na klasę 7
	rowne(W.rzadkosc("trawa", 1), "common", "łąka zaczyna od COMMON") rowne(W.rzadkosc("smocza", 1), "divine", "ostatnia kraina od DIVINE") rowne(W.rzadkosc("smocza", 7), "omega", "klasa 7 ostatniej krainy to OMEGA")
	for i, x in K.STREFY do
		spr(x.start % 1 == 0 and x.start >= 1 and x.start <= 7 and (i == 1 or x.start >= K.STREFY[i - 1].start and x.start <= K.STREFY[i - 1].start + 1), "początek drabiny rośnie najwyżej o jeden: " .. x.id, x.start)
		for k = 1, 7 do rowne(K.RZADKOSCI[W.rzadkosc(x.id, k)].nr, x.start + k - 1, x.id .. ": rzadkość klasy " .. k) end
		rowne(W.rzadkosc(x, 8), "secret", x.id .. ": klasa 8")
	end
	for _, p in K.PETY do rowne(p.rzadkosc, W.rzadkosc(p.strefa, p.klasa), "rzadkość gatunku " .. p.id) rowne(W.rzadkoscPeta(p.id), p.rzadkosc, "zwykły " .. p.id) end
	for _, p in K.SEKRETNE do rowne(W.rzadkoscPeta(p.id, "zwykly", p.rozmiar), "secret", "sekretny " .. p.id) end
	for _, p in require(RS.Crycket.Oferta).PETY do rowne(W.rzadkoscPeta(p.id), p.rzadkosc, "z kuli " .. p.id) end
	-- nad drabiną: najrzadsze wydania zwykłych; SECRET mają tylko sekretne
	for i, id in K.NAD do
		local r = K.RZADKOSCI[id]
		spr(r.id == id and r.moc == 8 and r.nr > K.RZADKOSCI.premium.nr and not table.find(K.DRABINA, id) and r.kolor2 and not nazwy[r.nazwa] and (if i == 1 then r.od == 1 else r.od > K.RZADKOSCI[K.NAD[i - 1]].od), "wpis nad drabiną " .. id)
		nazwy[r.nazwa] = true
	end
	for _, s in K.STREFY do -- w każdej krainie wypadają wszystkie trzy, a rzadszy zwierzak nigdy nie ma niższej
		local lista, ileNad = {}, {}
		for _, p in K.PETY do if p.strefa == s.id then for _, w in K.WARIANTY do for _, r in K.ROZMIARY do
			table.insert(lista, { n = W.szansa(p.id, w.id, r.id), rz = W.rzadkoscPeta(p.id, w.id, r.id), kl = W.klasa(p.id, w.id, r.id) })
		end end end end
		table.sort(lista, function(a, b) return a.n < b.n end)
		local dotad = 0
		for _, x in lista do
			local m = table.find(K.NAD, x.rz) or 0
			spr(x.rz ~= "secret" and (m > 0) == (x.kl == 8) and m >= dotad, s.id .. ": najrzadsze wydanie bez nazwy SECRET", x.rz, x.n)
			dotad = m
			ileNad[x.rz] = (ileNad[x.rz] or 0) + 1
		end
		for _, id in K.NAD do spr((ileNad[id] or 0) >= 20, s.id .. ": jest " .. id, ileNad[id]) end
	end
	rowne(W.rzadkoscPeta("krolik", "ruby", "infinite"), "supreme", "RUBY INFINITE królik") rowne(W.rzadkoscPeta("lis", "zwykly", "beyond"), "immortal", "BEYOND lis") rowne(W.rzadkoscPeta("lis", "zwykly", "ultimate"), "limitless", "największy zwykły lis") rowne(W.rzadkoscPeta("lis", "stellar", "ultimate"), "limitless", "najrzadszy lis")
	-- strzały: mocniejszy nigdy nie ma niższej rzadkości, a OMEGA jest jedna i należy do najlepszego zwykłego
	local poprzedni, omegi = 1, 0
	for _, s in LOSOWE do
		local r = K.RZADKOSCI[s.rzadkosc].nr
		spr(r >= poprzedni and r <= poprzedni + 1 or s.rzadkosc == "secret", "rzadkość strzałów rośnie po jednym: " .. s.id, r, poprzedni)
		if s.rzadkosc ~= "secret" then poprzedni = r end
		if s.rzadkosc == "omega" then omegi += 1 end
	end
	rowne(omegi, 1, "jeden strzał OMEGA") rowne(poprzedni, 13, "najlepszy zwykły to OMEGA")
	-- losowanie z notatnika: lepszy skill wspina się dłużej (dwa tej samej rzadkości mogą tyle samo), wszystkie zaczynają od tej samej nazwy, a ostatni krok to rzadkość skilla
	for i, n in K.NOTATNIKI do
		spr(i == 1 or n.start >= K.NOTATNIKI[i - 1].start, n.id .. ": początek nie niższy niż w poprzednim")
		local byla, naj, pierwsza = 0, nil, nil
		for _, s in K.SKILLE do
			if not n.szanse[s.id] then continue end
			local kl, l = W.klasaSkilla(n.id, s.id), W.szczebleSkilla(n.id, s.id)
			if s.rzadkosc == "secret" then
				spr(kl == 8 and #l == 1 and l[1] == "secret", "SECRET z " .. n.id, kl)
				continue
			end
			spr(#l == kl and kl >= 1 and kl <= 7 and l[kl] == s.rzadkosc, n.id .. " " .. s.id .. ": ostatni szczebel to rzadkość skilla", kl, #l)
			spr(kl > byla or (kl == byla and naj ~= nil and K.wg.SKILLE[naj].rzadkosc == s.rzadkosc), n.id .. " " .. s.id .. ": lepszy wspina się dłużej", kl, byla)
			for j = 2, #l do spr(K.RZADKOSCI[l[j]].nr > K.RZADKOSCI[l[j - 1]].nr, n.id .. " " .. s.id .. ": nazwy rosną", l[j - 1], l[j]) end
			if kl > 1 then
				pierwsza = pierwsza or l[1]
				rowne(l[1], pierwsza, n.id .. " " .. s.id .. ": ten sam początek")
			end
			byla, naj = kl, s.id
		end
		rowne(W.najlepszySkill(n.id), naj, n.id .. ": najlepszy zwykły")
		spr(byla >= 5, n.id .. ": najlepszy zwykły ma co najmniej złoty finał", byla)
	end
	rowne(table.concat(W.szczebleSkilla("notes1", "smok"), " "), "common uncommon rare epic legendary", "pierwszy notatnik: cała drabina") rowne(table.concat(W.szczebleSkilla("notes11", "szachy"), " "), "divine primal godly", "ostatni notatnik: skok na GODLY")
	rowne(table.concat(W.szczebleSkilla("notes11", "smoki"), " "), "divine primal astral ascended eternal godly omega", "ostatni notatnik: cała wspinaczka")
end

---------------------------------------------------------------- klasa zwierzaka (barwa orbu)
for _, x in K.STREFY do
	local l = {}
	for _, p in K.PETY do
		if p.strefa == x.id then
			local nr = p.klasa
			rowne(W.klasa(p.id, "zwykly", "normal"), nr, "zwykły " .. p.id) rowne(W.klasa(p.id, "zwykly", "small"), nr, "mały " .. p.id) rowne(W.klasa(p.id), nr, "domyślny " .. p.id)
			for i, w in K.WARIANTY do
				for j, r in K.ROZMIARY do
					local k = W.klasa(p.id, w.id, r.id)
					table.insert(l, { n = W.szansa(p.id, w.id, r.id), k = k, co = p.id .. "/" .. w.id .. "/" .. r.id })
					spr(k >= nr and k <= 8 and k % 1 == 0, "klasa nie niższa niż rodzaj", p.id, w.id, r.id, k)
					if p.klasa == 1 then spr((k == 1) == (i == 1 and j <= 2), "szary tylko zwykły common", p.id, w.id, r.id, k) end
					if i > 1 then spr(k >= W.klasa(p.id, K.WARIANTY[i - 1].id, r.id), "lepszy wariant nie obniża klasy", p.id, w.id, r.id) end
					if j > 1 then spr(k >= W.klasa(p.id, w.id, K.ROZMIARY[j - 1].id), "większy nie obniża klasy", p.id, w.id, r.id) end
				end
			end
			-- od lodowca legenda jest rzadsza (1 in 1M i więcej) niż szary zwierzak DIAMOND COLOSSAL (1 in 420K), a barwa idzie za liczbą: tam złoto zaczyna się od EMERALD COLOSSAL, a RUBY INFINITE szarego to co najmniej MYTHIC.
			-- W dwóch ostatnich (legenda 1 in 3M i więcej) także EMERALD COLOSSAL (1 in 2.8M) szarego jest jeszcze fioletowy, a złoto zaczyna się od RUBY COLOSSAL i EMERALD TITANIC
			local najdalej = x.nr > 9 and p.klasa == 1
			local daleko = x.nr > 6 and p.klasa == 1
			spr(W.klasa(p.id, "diamond", "colossal") >= (if daleko then 4 else 5) and W.klasa(p.id, "emerald", "colossal") >= (if najdalej then 4 else 5) and W.klasa(p.id, "ruby", "colossal") >= 5, "diamentowy kolos co najmniej złoty", p.id, W.klasa(p.id, "diamond", "colossal"))
			spr(W.klasa(p.id, "ruby", "infinite") >= (if daleko then 6 else 7) and W.klasa(p.id, "emerald", "titanic") >= 5, "najrzadszy wariant w największej wielkości to co najmniej DIVINE", p.id, W.klasa(p.id, "ruby", "infinite"), W.klasa(p.id, "emerald", "titanic"))
			spr(nr <= 6, "DIVINE i SECRET nie mają własnych gatunków", p.id)
		end
	end
	table.sort(l, function(a, b) return if a.n ~= b.n then a.n < b.n else a.k < b.k end)
	for i = 2, #l do spr(l[i].k >= l[i - 1].k, "większe N nie ma niższej klasy", l[i - 1].co, l[i - 1].n, l[i].co, l[i].n) end
	for nr = 1, 8 do
		local ma = false
		for _, z in l do ma = ma or z.k == nr end
		spr(ma, "klasa " .. nr .. " istnieje w " .. x.id)
	end
end
-- MYTHIC ma być rzadki, ale do zobaczenia w każdej krainie: raz na ile goli przy szczęściu, z jakim się tam gra (na początku i na końcu pobytu)
print("\nraz na ile goli orb złoty i MYTHIC, przy skillu z początku i z końca pobytu w krainie")
for _, x in { { "trawa", "zwykly", "czas", 1200, 100 }, { "pustynia", "dzwiek", "zycia", 1000, 90 }, { "candy", "czas", "zycia", 300, 60 }, { "ocean", "smok", "pryzmat", 80, 18 }, { "wulkan", "grom", "feniks", 80, 18 }, { "kosmos", "pryzmat", "lew", 80, 12 }, { "lodowiec", "kraken", "cien", 80, 12 }, { "miasto", "cien", "pociag", 80, 9 }, { "olimp", "pociag", "rydwan", 80, 12 }, { "widmo", "rydwan", "szachy", 80, 12 }, { "smocza", "szachy", "smoki", 80, 12 } } do
	local w = {}
	for i = 2, 3 do
		local S, k5, k6 = W.szczescie(x[1], x[i]), 0, 0
		for _, z in zwykle(x[1], S) do for _, a in K.WARIANTY do for _, r in K.ROZMIARY do
			local q, k = W.prawdopodobienstwo(z.id, a.id, r.id, S), W.klasa(z.id, a.id, r.id)
			if k == 5 then k5 += q elseif k == 6 then k6 += q end
		end end end
		w[i - 1] = string.format("%s ×%d: złoty %.0f, MYTHIC %.0f", x[i], S, 1 / k5, 1 / k6)
		spr(1 / k6 < x[4] and 1 / k6 > x[5], "częstość MYTHIC: " .. x[1] .. " z " .. x[i], 1 / k6)
	end
	print(string.format("%-9s %s", x[1], table.concat(w, "   ")))
end
-- DIVINE i SECRET: przy szczęściu, z jakim pada większość goli w krainie, i u gracza, który wrócił tam z najlepszym skillem. Od czwartej krainy cel to kilka–kilkanaście i kilkadziesiąt tysięcy goli;
-- 29 tysięcy zamiast 30: pięć materiałów po RUBY (29.12.2026) sprawiło, że SECRET wypada o ok. 20% częściej
-- w trzech pierwszych nowy gracz ma za mało szczęścia i strzela tam najwyżej sto goli, więc pilnujemy tylko, żeby weteran nie zbierał ich tam garściami
do
	rowne(W.klasaSzansy("trawa", math.huge), 8, "najwyższa klasa to 8") rowne(W.klasaSzansy("trawa", 1), 1, "najniższa to 1")
	local function razNa(strefa, skill)
		local S, k = W.szczescie(strefa, skill), { 0, 0, 0, 0, 0, 0, 0, 0 }
		for _, z in zwykle(strefa, S) do for _, a in K.WARIANTY do for _, r in K.ROZMIARY do
			local nr = W.klasa(z.id, a.id, r.id)
			k[nr] += W.prawdopodobienstwo(z.id, a.id, r.id, S)
		end end end
		for nr = 1, 8 do k[nr] = 1 / k[nr] end
		return k, S
	end
	print("\nraz na ile goli: klasy 5–8 (LEGENDARY, MYTHIC, DIVINE, SECRET)")
	for _, x in { { "trawa", "klebek" }, { "pustynia", "zycia" }, { "candy", "zycia" }, { "ocean", "pryzmat" }, { "wulkan", "feniks" }, { "kosmos", "feniks" }, { "kosmos", "lew" }, { "lodowiec", "wir" }, { "lodowiec", "cien" }, { "miasto", "pixel" }, { "miasto", "pociag" }, { "olimp", "mech" }, { "olimp", "rydwan" }, { "widmo", "karty" }, { "widmo", "szachy" }, { "smocza", "poludnie" }, { "smocza", "smoki" },
		{ "trawa", "rydwan" }, { "pustynia", "rydwan" }, { "candy", "rydwan" }, { "ocean", "rydwan" }, { "wulkan", "rydwan" }, { "kosmos", "rydwan" }, { "lodowiec", "rydwan" }, { "miasto", "rydwan" },
		{ "trawa", "smoki" }, { "pustynia", "smoki" }, { "candy", "smoki" }, { "ocean", "smoki" }, { "wulkan", "smoki" }, { "kosmos", "smoki" }, { "lodowiec", "smoki" }, { "miasto", "smoki" }, { "olimp", "smoki" }, { "widmo", "smoki" } } do
		local k, S = razNa(x[1], x[2])
		print(string.format("%-9s %-8s ×%-5d %8.0f %8.0f %10.0f %10.0f", x[1], x[2], S, k[5], k[6], k[7], k[8]))
		-- weteran z najlepszym zwykłym strzałem gry (Twin Dragons) na starych pasach: jest tam tylko po to, żeby pilnować granicy. Tam każdy zwierzak to już legenda, więc klasę robi sam wariant z wielkością i wyższy próg (K.WYZEJ) niewiele by zmienił,
		-- za to zabrałby barwy zwierzakom, które gracze już mają. SECRET raz na 5,8 tysiąca goli to dalej ponad 30 godzin strzelania
		local weteran = x[2] == "smoki" and x[1] ~= "smocza"
		spr((weteran or k[6] > k[5]) and k[7] > 50 * k[6] and k[8] > 4 * k[7], "każda następna klasa jest wyraźnie rzadsza: " .. x[1] .. " z " .. x[2], k[6], k[7], k[8])
		spr(k[7] > (if weteran then 900 else 1000) and k[8] > (if weteran then 5500 else 9000), "DIVINE i SECRET nigdzie nie są zwyczajne: " .. x[1] .. " z " .. x[2], k[7], k[8])
		if K.wg.STREFY[x[1]].nr > 3 and (x[2] ~= "rydwan" or x[1] == "olimp") and (x[2] ~= "smoki" or x[1] == "smocza") then spr(k[7] > 3000 and k[7] < 15000 and k[8] > 29000 and k[8] < 100000, "cel częstości DIVINE i SECRET: " .. x[1] .. " z " .. x[2], k[7], k[8]) end
	end
end
-- coraz rzadszy wariant i wielkość zawsze zarabia więcej, ale średnio dokłada coraz mniej: następne stopnie są nagrodą, a nie nowym źródłem dochodu
for _, x in { { "WARIANTY", 2 }, { "ROZMIARY", 3 } } do
	for i = x[2], #K[x[1]] do
		local a, b = K[x[1]][i - 1], K[x[1]][i]
		spr(b.szansa > a.szansa and b.mnoznik >= 2 * a.mnoznik and (i == x[2] or b.mnoznik / b.szansa < 0.6 * a.mnoznik / a.szansa), "rzadszy zarabia więcej, a średnio dokłada mniej: " .. b.id, b.mnoznik / b.szansa, a.mnoznik / a.szansa)
	end
end
-- zwykły zwierzak krainy wypada także graczowi, który ma skill typowy dla tego miejsca i strzela przy pełnym wskaźniku: raz na kilka–kilkanaście goli
for strefa, x in { pustynia = { "czas", "jez" }, candy = { "zycia", "mis" }, ocean = { "smok", "krab" }, wulkan = { "pryzmat", "salamandra" }, kosmos = { "pryzmat", "ufoludek" }, lodowiec = { "wir", "mors" }, miasto = { "pixel", "mysz" }, olimp = { "mech", "golab" }, widmo = { "karty", "kruk" }, smocza = { "poludnie", "karp" } } do
	local p = 0
	for _, z in zwykle(strefa, W.szczescie(strefa, x[1])) do if z.id == x[2] then p = z.p end end
	spr(p > 1 / 30 and p < 1 / 2, "common wypada przy pełnym szczęściu: " .. x[2] .. " z " .. x[1], p)
end
-- BIG zwierzak klasy 2 ma klasę 3 (na łące niebieską): po to klasa 4 musi być od niego dość rzadsza
for _, p in K.PETY do if p.klasa == 2 then rowne(W.klasa(p.id, "zwykly", "big"), 3, "BIG " .. p.id .. " ma klasę 3") end end
local ep, le, co = K.RZADKOSCI.epic.kolor, K.RZADKOSCI.legendary.kolor, K.RZADKOSCI.common.kolor
spr(ep[3] > ep[1] and ep[1] > ep[2], "epic fioletowy") spr(le[1] > le[2] and le[2] > 2 * le[3], "legendary złoty") spr(math.max(co[1], co[2], co[3]) - math.min(co[1], co[2], co[3]) <= 20, "common szary")

---------------------------------------------------------------- akcje
local function nowy(proby)
	local g = Stan.nowy(losowe(7))
	g.proby = proby
	return g
end
local function niespodzianki() return { 0, -1, 1.5, 0 / 0, math.huge, -math.huge, 1e308, "", "x", "buty", string.rep("a", 5000), true, false, {}, { 1 }, { buty = 1 } } end
local g = nowy(false)
local s, t = g.stan, 0
local function a(...) t += 1 return Akcje.wykonaj(g, t, ...) end
local function odmowa(powod, ...) local ok, w = a(...) spr(ok == false and w == powod, "odmowa „" .. powod .. "”", ok, w, ...) end
rowne(s.bramka, "bramka01", "bramka na start") rowne(s.but, false, "bez butów") rowne(s.skill, "zwykly", "bez skilla") rowne(s.strefa, false, "w lobby")
rowne(W.silaRazem(s), 0, "siła na start") rowne(W.szybkosc(s), 17, "szybkość na start") rowne(W.zaKopniecie(s), 1, "+1 za kopnięcie")
odmowa("Unknown action", "proba", { monety = 1e9 }) odmowa("Unknown action", "__index") odmowa("Unknown action", nil) odmowa("Unknown action", {})
odmowa("Not enough paws", "kup", "buty", "but01") odmowa("Already owned", "kup", "bramki", "bramka01") odmowa("Bad request", "kup", "buty", "bramka01") odmowa("Bad request", "kup", "robux", "but01")
odmowa("Not owned", "zaloz", "buty", "but01") odmowa("Not owned", "zaloz", "skille", "smok") odmowa("No notebook here", "otworzNotatnik", 1)
odmowa("Enter a zone first", "strzal", 3) odmowa("Bad request", "strefa", "ksiezyc")
for _, x in niespodzianki() do
	for _, y in niespodzianki() do
		spr(a("kup", x, y) == false, "kup śmieci") spr(a("zaloz", x, y) == false, "zaloz śmieci")
		spr(a("zagroda", x, y) == false, "zagroda śmieci") spr(a("otworzNotatnik", x) == false, "otworzNotatnik śmieci")
	end
	if x ~= false then spr(a("strefa", x) == false, "strefa śmieci", x) end
end
rowne(s.monety, 0, "śmieci nic nie dały")
rowne(Stan.zmienione(g), nil, "śmieci nic nie zmieniły")
-- kupowanie
s.monety = 1e6
local ok, w = a("kup", "buty", "but02")
spr(ok and w.zalozone and s.but == "but02" and s.monety == 1e6 - K.wg.BUTY.but02.cena, "zakup butów")
ok, w = a("kup", "buty", "but01")
spr(ok and not w.zalozone and s.but == "but02", "gorsze buty nie zakładają się same")
odmowa("Already owned", "kup", "buty", "but01")
spr(a("zaloz", "buty", "but01") and s.but == "but01", "zakładanie")
blisko(W.szybkosc(s), 17 * (1 + K.wg.BUTY.but01.szybkosc / 100), "szybkość z butów")
spr(a("kup", "bramki", "bramka03") and s.bramka == "bramka03" and W.zaKopniecie(s) == K.wg.BRAMKI.bramka03.kop, "bramka")
s.monety = 1e12
for _ = 1, K.NOTESY do spr(a("kup", "notatniki", "notes3"), "notatnik") end
odmowa("Too many notebooks", "kup", "notatniki", "notes3")
ok, w = a("otworzNotatnik", K.NOTESY)
spr(ok and w.nowy and s.skille[w.skill] == 1 and #s.notesy == K.NOTESY - 1 and w.rzadkosc == K.wg.SKILLE[w.skill].rzadkosc and w.szansa == W.szansaSkilla(w.skill), "otwarcie")
spr(w.rekord == 1, "pierwszy skill w życiu jest rekordem ponad zwykły strzał", w.rekord)
spr(a("zaloz", "skille", w.skill) and s.skill == w.skill, "skill założony")
spr(a("zaloz", "skille", "zwykly") and s.skill == "zwykly", "zwykły skill zawsze można założyć")
-- tempo akcji
local n = 0
for _ = 1, 100 do if Akcje.wykonaj(g, t, "stan") then n += 1 end end
spr(n <= 10, "najwyżej 10 akcji naraz", n)
t += 100
-- trening: tempo i poziomy
g = nowy()
s = g.stan
n = 0
for i = 0, 9999 do if Akcje.kop(g, i * 0.01) then n += 1 end end -- 100 s klikania sto razy na sekundę
spr(n <= 100 / 0.9 * 1.06 + 6 and n >= 100 / 0.9, "tempo kopnięć", n)
rowne(s.sila, n, "siła = kopnięcia")
local function poziomZ(ile) -- poziom i reszta paska po uzbieraniu `ile` od początku; liczone osobno, bez W.awansuj
	local razem, p = 0, 1
	while razem + W.xpMax(p) <= ile do razem += W.xpMax(p) p += 1 end
	return p, ile - razem
end
local p, reszta = poziomZ(n)
rowne(s.poziom, p, "poziom") rowne(s.xp, reszta, "reszta paska") rowne(s.xpMax, W.xpMax(p), "długość paska")
g = nowy()
n = 0
for i = 1, 500 do if Akcje.kop(g, i * 0.9 + 0.1 * math.sin(i * 7)) then n += 1 end end
rowne(n, 500, "uczciwe kopnięcia z drżeniem sieci przechodzą wszystkie")
-- próba przy bramce („skill check”): trafienie zgłasza klient, ale podwójne kopnięcia liczy serwer
do
	local P, OD = K.TRENING.proba, K.TRENING.odstep
	spr(P.razyLapka == 4 and P.lapka < P.pole / 2 and P.latwa.lapka < P.latwa.pole / 2, "łapka: ×4 i mniejsza niż połowa pola")
	spr(P.razy == 2 and P.podwojne == P.co[2] and P.co[1] < P.co[2] and P.pole + 3 * P.luz < 0.4, "próba: mnożnik ×2, złote kopnięcia starczają do następnej próby")
	local function traf(h, t, ...) return Akcje.wykonaj(h, t, "traf", ...) end
	-- co[1] kopnięć przed pierwszym trafieniem; odmowa niczego nie zmienia
	local h, t = nowy(), 10
	for i = 1, P.co[1] do
		local ok, w = traf(h, t)
		spr(ok == false and w == "Too fast" and h.stan.podwojne == 0, "za wcześnie na trafienie", i, w)
		t += OD
		Akcje.kop(h, t)
	end
	rowne(h.stan.sila, P.co[1], "bez trafienia zwykłe kopnięcia")
	Stan.zmienione(h)
	local ok, w = traf(h, t + 0.5, 1e9, { podwojne = 1e9 }) -- argumenty klienta nic nie znaczą
	spr(ok and w.podwojne == P.podwojne and h.stan.podwojne == P.podwojne and Stan.zmienione(h).podwojne == P.podwojne, "trafienie przyjęte i wysłane do gracza")
	spr(not traf(h, t + 0.6) and h.stan.podwojne == P.podwojne, "drugie trafienie od razu: odmowa, pierwsze zostaje")
	local przed, xp = h.stan.sila, h.stan.xp
	for i = 1, P.podwojne do
		t += OD
		Akcje.kop(h, t)
		rowne(h.stan.sila, przed + 2 * i, "złote kopnięcie " .. i)
	end
	t += OD
	Akcje.kop(h, t)
	spr(h.stan.sila == przed + 2 * P.podwojne + 1 and h.stan.podwojne == 0, "po ostatnim złotym znów zwykłe", h.stan.sila - przed)
	local p2, r2 = poziomZ(xp + 2 * P.podwojne + 1)
	spr(h.stan.poziom == p2 and h.stan.xp == r2, "postęp poziomu też razy dwa", h.stan.poziom, h.stan.xp)
	do -- łapka: ×4, a następne zwykłe trafienie znów ×2; cokolwiek innego niż true to zwykłe trafienie
		local l, tl = nowy(), 0
		local function seria(co, razy)
			for _ = 1, P.podwojne do tl += OD Akcje.kop(l, tl) end
			local przed2 = l.stan.sila
			local jest, x = traf(l, tl, co)
			spr(jest and x.razy == razy and l.stan.podwojneRazy == razy, "mnożnik trafienia", co, x and x.razy)
			for _ = 1, P.podwojne do tl += OD Akcje.kop(l, tl) end
			rowne(l.stan.sila - przed2, razy * P.podwojne, "siła po trafieniu ×" .. razy)
		end
		seria(true, 4) seria(nil, 2) seria(1e9, 2) seria("true", 2) seria({}, 2) seria(true, 4)
		rowne(Stan.doZapisu(l).podwojneRazy, nil, "mnożnik nie idzie do zapisu")
	end
	-- lepsza bramka: podwaja się jej liczba, a siła strzału liczy się zwyczajnie
	h.stan.bramka = "bramka03"
	traf(h, t + 0.1)
	przed = h.stan.sila
	Akcje.kop(h, t + OD)
	rowne(h.stan.sila - przed, 2 * K.wg.BRAMKI.bramka03.kop, "razy dwa z lepszą bramką")
	spr(h.stan.poziom == poziomZ(h.stan.sila) and h.stan.xp == select(2, poziomZ(h.stan.sila)), "pasek rośnie o tyle, ile siła: lepsza bramka i podwójne kopnięcie", h.stan.poziom, h.stan.xp)
	rowne(W.silaRazem(h.stan), W.silaRazem({ sila = h.stan.sila, poziom = h.stan.poziom, but = false, skill = "zwykly" }), "złote kopnięcia nie mnożą siły strzału")
	rowne(Stan.doZapisu(h).podwojne, nil, "złote kopnięcia nie idą do zapisu") rowne(Stan.wczytaj(Stan.doZapisu(h), losowe(1)).stan.podwojne, 0, "po wczytaniu nie ma złotych")

	-- cały trening jak u klienta (Interfejs/Proba.luau): klik tuż przed kopnięciem, co 4–6 kopnięć; kto: jaka część prób trafiona
	local function trening(co, ziarno)
		local h, t, los, za, suma, trafien, przyjete = nowy(), 0, losowe(ziarno), P.co[1], 0, 0, 0
		for i = 1, 3000 do
			t += OD
			if za == 0 then
				suma += co
				if suma >= 1 then
					suma -= 1
					trafien += 1
					if traf(h, t - 0.26 * los:NextNumber() - 0.01) then przyjete += 1 end
				end
				za = P.co[1] + math.floor(los:NextNumber() * (P.co[2] - P.co[1] + 1))
			end
			za -= 1
			Akcje.kop(h, t)
		end
		return h.stan.sila / 3000, trafien, przyjete
	end
	local zawsze, ile, przyjete = trening(1, 3)
	spr(ile > 500 and przyjete == ile and zawsze * 3000 == 2 * 3000 - P.co[1], "kto trafia zawsze, ma ×2 bez dziur", zawsze, ile, przyjete)
	local polowa, ile2, przyjete2 = trening(0.5, 4)
	spr(przyjete2 == ile2 and polowa > 1.5 and polowa < 1.65, "kto trafia co drugi raz, ma około ×1.6", polowa)
	rowne((trening(0, 5)), 1, "kto nie klika, nic nie traci")
	print(string.format("\npróba przy bramce: siła z treningu ×%.3f przy samych trafieniach, ×%.3f przy co drugim", zawsze, polowa))

	-- oszust: trafienie przy każdym kopnięciu i setki trafień naraz
	h, t = nowy(), 0
	local kopnal, hitow = 0, 0
	for _ = 1, 2000 do
		t += OD
		for _ = 1, 5 do if traf(h, t) then hitow += 1 end end
		if Akcje.kop(h, t) then kopnal += 1 end
		spr(h.stan.podwojne <= P.podwojne, "złote się nie sumują", h.stan.podwojne)
	end
	spr(h.stan.sila <= 2 * kopnal and h.stan.sila == 2 * kopnal - P.co[1], "oszust ma najwyżej ×2", h.stan.sila / kopnal)
	spr(hitow <= kopnal / P.co[1], "najwyżej jedno trafienie na najkrótszą przerwę", hitow, kopnal)
	-- oszust: sto kopnięć i sto trafień na sekundę
	h, kopnal, hitow = nowy(), 0, 0
	for i = 0, 9999 do
		if traf(h, i * 0.01) then hitow += 1 end
		if Akcje.kop(h, i * 0.01) then kopnal += 1 end
	end
	spr(kopnal <= 100 / OD * 1.06 + 6 and h.stan.sila <= 2 * kopnal and hitow <= kopnal / P.co[1], "za szybkie kopnięcia: tempo to samo, najwyżej ×2", kopnal, h.stan.sila, hitow)
	-- za szybkie kopnięcie przepada i nie zużywa złotego
	h, t = nowy(), 100
	for _ = 1, P.co[1] do t += OD Akcje.kop(h, t) end
	traf(h, t)
	h.tempo.kop.ile = 0
	spr(not Akcje.kop(h, t) and h.stan.podwojne == P.podwojne, "za szybkie kopnięcie nie zjada złotego")

	-- przerwany trening: reszta złotych czeka, ale nie przybywa ich, a na następne trafienie znów trzeba kopać
	t += OD
	for _ = 1, 2 do t += OD Akcje.kop(h, t) end
	t += 600
	spr(not traf(h, t), "przerwa nie zastępuje kopnięć")
	przed = h.stan.sila
	for _ = 1, 10 do t += OD Akcje.kop(h, t) end
	rowne(h.stan.sila - przed, 10 + P.podwojne - 2, "po przerwie zostaje dokładnie reszta złotych")
	-- zejście z placu: złote przepadają, na boisku próby nie ma, po powrocie wszystko działa od nowa
	spr(traf(h, t), "znów trafienie") rowne(h.stan.podwojne, P.podwojne, "złote przed zejściem z placu")
	Akcje.wykonaj(h, t + 1, "strefa", "trawa")
	rowne(h.stan.podwojne, 0, "na boisku nie ma złotych")
	t += 2
	for _ = 1, 8 do t += OD Akcje.kop(h, t) end
	ok, w = traf(h, t)
	spr(not ok and w == "Train in the lobby" and h.stan.podwojne == 0, "na boisku nie ma próby", w)
	Akcje.wykonaj(h, t, "strefa", "pustynia") Akcje.wykonaj(h, t + 1, "strefa", nil)
	przed = h.stan.sila
	t += OD * 2
	Akcje.kop(h, t)
	rowne(h.stan.sila - przed, 2 ^ 0, "po powrocie zwykłe kopnięcie")
	spr(traf(h, t + 0.1), "po powrocie próba działa")
	Akcje.wykonaj(h, t + 0.2, "strefa", nil) -- powtórka tego samego miejsca
	rowne(h.stan.podwojne, P.podwojne, "powtórzone wejście na plac nie zabiera złotych")

	-- przypadkowa mieszanina: siła zawsze równa temu, co wynika z przyjętych kopnięć
	h, t = nowy(), 0
	local los, suma, zlote = losowe(77), 0, 0
	for i = 1, 20000 do
		t += los:NextNumber() * 1.2
		local x = los:NextNumber()
		if x < 0.7 then
			if Akcje.kop(h, t) then
				suma += if zlote > 0 then 2 else 1
				zlote = math.max(0, zlote - 1)
			end
		elseif x < 0.97 then
			if traf(h, t) then zlote = P.podwojne end
		else
			local dokad = if h.stan.strefa then nil else "trawa"
			if Akcje.wykonaj(h, t, "strefa", dokad) then zlote = 0 end
		end
		if h.stan.sila ~= suma or h.stan.podwojne ~= zlote then
			spr(false, "mieszanina po kroku " .. i, h.stan.sila, suma, h.stan.podwojne, zlote)
			break
		end
	end
	spr(suma > 5000, "mieszanina: padały kopnięcia", suma)
end
---------------------------------------------------------------- pasek poziomu: rośnie o siłę kopnięcia
do
	rowne(W.xpMax(1), 10, "pierwszy poziom: dziesięć kopnięć w Stick Goal") rowne(W.silaPoziomu(1), 1, "bez dodatku na pierwszym poziomie")
	local bylo, sila = 0, 0
	for p = 1, 100000 do
		local x = W.xpMax(p)
		if x <= bylo or x % 1 ~= 0 or p > 1 and x > bylo * 1.25 or W.silaPoziomu(p) <= sila then spr(false, "pasek i dodatek rosną bez uskoków", p, x, bylo) break end
		bylo, sila = x, W.silaPoziomu(p)
	end
	spr(bylo < 2 ^ 53, "także ostatni poziom liczy się dokładnie", bylo)
	rowne(W.xpZaKopniecie({ bramka = "bramka15" }), 600000, "tyle, ile daje bramka") rowne(W.xpZaKopniecie({ bramka = "bramka15" }, 2), 1200000, "po trafieniu razy dwa")
	-- kupno każdej bramki: pierwsze poziomy szybko, a zanim gracz uzbiera na następną, kilka razy wolniej. Siła przy zakupie z symulacji (mediany z „tempo”)
	local PRZY = { 0, 25, 25, 730, 2500, 1.18e4, 8e4, 2.8e5, 1.3e6, 5.6e6, 1.5e7, 5.2e7, 1.34e8, 7e8, 2e9, 5.4e9, 2.9e10, 7.8e10, 3.1e11, 8.7e11, 2.2e12, 6.6e12, 1.25e13, 3e13, 5.7e13 }
	print("\nkopnięć na poziom: tuż po kupnie bramki i tuż przed następną")
	for i, b in K.BRAMKI do
		local po = W.xpMax(poziomZ(PRZY[i])) / b.kop
		local przed = if PRZY[i + 1] then W.xpMax(poziomZ(PRZY[i + 1])) / b.kop else nil
		print(string.format("%-9s +%-9d poziom %-5d po %5.1f   przed następną %s", b.id, b.kop, poziomZ(PRZY[i]), po, if przed then string.format("%.1f", przed) else "–"))
		spr(po >= 3 and po <= 30, "po kupnie poziomy lecą szybko: " .. b.id, po)
		if i >= 3 and przed then spr(przed > 1.6 * po and przed < 90, "potem zwalniają: " .. b.id, po, przed) end
	end
	-- jedno kopnięcie najlepszą bramką na pierwszym poziomie: wiele poziomów naraz, nic nie ginie
	local h = nowy()
	local OST = K.BRAMKI[#K.BRAMKI]
	h.stan.bramka = OST.id
	Akcje.kop(h, 1)
	local p, r = poziomZ(OST.kop)
	spr(p > 50 and h.stan.poziom == p and h.stan.xp == r and h.stan.xpMax == W.xpMax(p) and h.stan.sila == OST.kop, "jedno kopnięcie przeskakuje wiele poziomów", h.stan.poziom, p, h.stan.xp, r)
	local zm = Stan.zmienione(h)
	spr(zm.poziom == p and zm.xp == r and zm.xpMax == W.xpMax(p), "do gracza idzie końcowy poziom")
	-- reszta paska zawsze mniejsza od paska, dowolne kawałki dają to samo co całość
	local los, suma, pp, x = losowe(12), 0, 1, 0
	for _ = 1, 5000 do
		local ile = math.floor(10 ^ (los:NextNumber() * 8))
		suma += ile
		pp, x = W.awansuj(pp, x, ile)
		if x < 0 or x >= W.xpMax(pp) then spr(false, "reszta mniejsza od paska", pp, x) end
	end
	local a, b = poziomZ(suma)
	spr(pp == a and x == b, "kawałkami i naraz: to samo", pp, a, x, b)
	-- granice: sufit siły, sufit poziomu, śmieci z zapisu
	pp, x = W.awansuj(1, 0, Stan.NAJWIECEJ_SILY)
	spr(pp > 10000 and pp <= K.POZIOM.maks and x < W.xpMax(pp) and x == x, "cały sufit siły naraz", pp, x)
	pp, x = W.awansuj(K.POZIOM.maks, 0, 1e18)
	spr(pp == K.POZIOM.maks and x == W.xpMax(pp) - 1, "ostatni poziom: pasek pełny, bez zawieszenia", pp, x)
	h = Stan.wczytaj({ poziom = 1e300, xp = 1e300, sila = 1e300 }, losowe(1))
	spr(h.stan.poziom == K.POZIOM.maks and h.stan.xp < h.stan.xpMax and W.silaRazem(h.stan) < 1e21, "ogromny poziom z zapisu", h.stan.poziom)
	Akcje.kop(h, 1)
	spr(h.stan.sila == Stan.NAJWIECEJ_SILY and h.stan.poziom == K.POZIOM.maks, "kopnięcie na suficie niczego nie psuje")
	-- ostatnia bramka nie zatrzymuje paska: po stu godzinach samego kopania poziom to nadal minuty, a nie godziny
	local po100 = W.xpMax(poziomZ(PRZY[#PRZY] + 100 * 4000 * OST.kop)) / OST.kop
	spr(po100 < 1200, "po stu godzinach z ostatnią bramką poziom trwa najwyżej kilkanaście minut", po100)
end
-- strzał i szczęście
local BEZ = W.ladowanie(17) -- droga na sekundę bez butów
g, t = nowy(), 1000
s = g.stan
local trawa = K.wg.STREFY.trawa
a("strefa", "trawa")
rowne(s.strefa, "trawa", "wejście")
ok, w = a("strzal", 99) -- po sekundzie
spr(ok and not w.gol and w.pet == nil and w.nabite < 1 + (trawa.maks - 1) * 0.25, "szczęście przycięte po sekundzie", w.nabite)
odmowa("Too fast", "strzal", 3)
s.sila = trawa.sila
t += K.STRZAL.odstep - 2 + trawa.droga / BEZ
ok, w = a("strzal", 99)
spr(ok and w.gol and w.nabite == trawa.maks and w.szczescie == trawa.maks and #s.zagroda == 1 and w.pet.uid == s.zagroda[1].uid and w.pet.nowy and s.dochod == w.pet.dochod, "gol po pełnym biegu", w.nabite)
rowne(w.sila, trawa.sila, "siła równa wymaganej wystarcza") rowne(s.gole, 1, "gole")
t += 60
s.sila = trawa.sila - 1
ok, w = a("strzal", 3)
spr(ok and not w.gol, "o jeden za mało: brak gola")
for _, x in { "3", {}, true, 0 / 0, math.huge } do
	t += 60
	odmowa("Bad request", "strzal", x)
end
t += 60
ok, w = a("strzal", -5)
rowne(w.nabite, 1, "ujemne szczęście to 1")
-- przebieranie butów tuż przed strzałem nie przyspiesza przebytej drogi
t += 60
s.buty.but12, s.buty.but01 = true, true
a("zaloz", "buty", "but01") a("strefa", "candy")
t += 9
a("zaloz", "buty", "but12")
ok, w = a("strzal", 99)
local v, vv = W.ladowanie(W.szybkosc({ but = "but01" })), W.ladowanie(W.szybkosc(s))
spr(w.nabite < W.nabite("candy", (11 * v + vv) * 1.12 + vv) and w.nabite < 12, "szybsze buty liczą się od założenia", w.nabite)
-- kto uczciwie biegnie w swoich butach, temu serwer nic nie obcina; kto podaje więcej, dostaje tylko tyle, ile dało się nabiegać
for _, b in { false, "but01", "but05", "but12", "but15", "but18", "but21", "but24", "but28" } do
	for _, x in K.STREFY do
		for _, czesc in { 0.3, 0.6, 1 } do
			local h, c = nowy(), 500
			if b then h.stan.buty[b], h.stan.but = true, b end
			Akcje.wykonaj(h, c, "strefa", x.id)
			local lad = W.ladowanie(W.szybkosc(h.stan))
			local sek = x.droga * czesc / lad
			local droga = 0
			for _ = 1, math.floor(sek * 60 + 0.5) do droga += W.ladowanie(W.szybkosc(h.stan)) / 60 end -- jak pętla klienta
			local chce = W.nabite(x, droga)
			local _, r = Akcje.wykonaj(h, c + sek - 0.3, "strzal", chce) -- wejście szło do serwera o 0,3 s dłużej niż strzał
			spr(math.abs(r.nabite - chce) < 1e-9, "uczciwy bieg bez cięcia", b, x.id, czesc, r.nabite, chce)
			h = nowy()
			if b then h.stan.buty[b], h.stan.but = true, b end
			Akcje.wykonaj(h, c, "strefa", x.id)
			_, r = Akcje.wykonaj(h, c + sek * 0.5, "strzal", 1e9)
			spr(r.nabite <= W.nabite(x, x.droga * czesc * 0.5 * K.STRZAL.zapas + lad * K.STRZAL.sekundy) + 1e-9, "oszust dostaje najwyżej tyle, ile dało się nabiegać", b, x.id, czesc, r.nabite)
		end
	end
end
-- bieganie przez granicę pasów: każda zmiana pasa zeruje szczęście, powtórka tego samego pasa nie, zakupy się nie blokują
g, t = nowy(), 1000
s = g.stan
s.sila, s.monety, s.buty.but12, s.but = 1e9, 1e9, true, "but12"
local pelna = W.ladowanie(W.szybkosc(s))
a("strefa", "trawa")
t += 60
for i = 1, 8 do spr(Akcje.wykonaj(g, t + i * 0.05, "strefa", if i % 2 == 1 then "pustynia" else "trawa"), "szybkie zmiany pasa przechodzą", i) end
t += 0.45
spr(Akcje.wykonaj(g, t, "strefa", "candy"), "i jeszcze jedna") rowne(s.strefa, "candy", "liczy się ostatni pas")
for i = 1, 10 do spr(Akcje.wykonaj(g, t, "stan"), "zmiany pasa nie zjadają limitu akcji", i) end
g.tempo.akcja = nil
ok, w = Akcje.wykonaj(g, t + 0.2, "strzal", 99)
spr(ok and w.wymagana == K.wg.STREFY.candy.sila and w.nabite <= W.nabite("candy", 0.2 * pelna * K.STRZAL.zapas + pelna * K.STRZAL.sekundy) + 1e-9 and w.nabite < 3, "minuta na trawie nie daje szczęścia na candy", w.nabite)
odmowa("Too fast", "strzal", 99) -- zmiana pasa po strzale nie skraca przerwy
a("strefa", "trawa")
odmowa("Too fast", "strzal", 99)
t += 60
a("strefa", "pustynia")
local od = t
for _ = 1, 40 do t += 0.25 spr(Akcje.wykonaj(g, t, "strefa", "pustynia"), "powtórka pasa") end
ok, w = Akcje.wykonaj(g, od + 10, "strzal", 99)
rowne(w.nabite, K.wg.STREFY.pustynia.maks, "powtórzenie tego samego pasa nie zeruje biegu")
t += 60
a("strefa", nil)
t += 60
odmowa("Enter a zone first", "strzal", 99)
a("strefa", "candy")
ok, w = Akcje.wykonaj(g, t, "strzal", 99)
spr(w.nabite < 3, "czas na placu nie daje szczęścia", w.nabite)
n = 0
for _ = 1, 1000 do if Akcje.wykonaj(g, t, "strefa", if n % 2 == 0 then "trawa" else "candy") then n += 1 end end
spr(n <= 20, "zalew zmian pasa ma granicę", n)
g, t = nowy(), 5000
s = g.stan
s.sila = trawa.sila
a("strefa", "trawa")
t += 60
s.buty.but12, s.buty.but01 = true, true
-- kto trenuje, nie biega
a("strefa", nil) rowne(s.strefa, false, "wyjście")
s.but = false
t += 10
a("strefa", "candy")
for _ = 1, 60 do t += 0.9 Akcje.kop(g, t) end
ok, w = a("strzal", 99)
spr(w.nabite < 1 + 11 * 0.25, "trening nie nabija szczęścia", w.nabite)
s.buty.but12, s.but = true, "but12" -- w szybkich butach tak samo
t += 10
a("strefa", nil) a("strefa", "candy")
for _ = 1, 60 do t += 0.9 Akcje.kop(g, t) end
ok, w = a("strzal", 99)
spr(w.nabite <= W.nabite("candy", 2.1 * pelna), "trening w szybkich butach nie nabija szczęścia", w.nabite)
s.but = false
-- skill mnoży szczęście i dodaje siłę
t += 100
s.skille.klebek, s.skill = 1, "klebek"
ok, w = a("strzal", 12)
spr(w.nabite == 12 and w.szczescie == 24 and w.sila == W.silaRazem({ sila = s.sila, but = false, skill = "zwykly", poziom = s.poziom }) + K.wg.SKILLE.klebek.sila, "skill w strzale")

---------------------------------------------------------------- TAP TAP TAP!!!: gol wystukany w siłowaniu
do
	local T = K.STRZAL.tap
	-- wzór na liczbę stuknięć: od T.od do T.do_, im większy brak, tym więcej; za progiem i przy golu nie ma dogrywki
	for _, x in K.STREFY do
		local poprzednia = 0
		for i = 1, math.floor(1000 * T.ile + 1e-6) do
			local n = W.tap(x.sila * (1 - i / 1000), x.sila)
			spr(n ~= nil and n % 1 == 0 and n >= T.od and n <= T.do_ and n >= poprzednia, "stuknięcia rosną z brakiem siły", x.id, i, n)
			poprzednia = n or 0
		end
		rowne(W.tap(x.sila * (1 - T.ile), x.sila), T.do_, x.id .. ": cały próg")
		rowne(W.tap(x.sila * (1 - 1e-9), x.sila), T.od, x.id .. ": brakuje prawie nic")
		rowne(W.tap(x.sila, x.sila), nil, x.id .. ": gol bez stukania") rowne(W.tap(x.sila * 2, x.sila), nil, x.id .. ": dużo silniejszy")
		rowne(W.tap(x.sila * (1 - T.ile - 0.001), x.sila), nil, x.id .. ": za słaby") rowne(W.tap(0, x.sila), nil, x.id .. ": zero siły")
	end
	spr(T.do_ / T.okno <= 5 + 1e-9 and T.do_ / T.okno < T.naSekunde / 2, "najtrudniejsza dogrywka to najwyżej 5 stuknięć na sekundę")
	-- W.szanseZ mówi to samo co strzał: podpowiedź i kolor siły nad bramkarzem nie mogą obiecywać czego innego
	for _, x in K.STREFY do for i = 0, 1300 do
		local st = { sila = x.sila * i / 1000, but = false, skill = "zwykly", poziom = 1 }
		local sila = W.silaRazem(st)
		rowne(W.szanseZ(st, x), if W.czyGol(st, x) then "gol" elseif W.tap(sila, x.sila) then "tap" else "slaby", x.id .. ": szanse z bramkarzem") rowne(W.szanseZ(st, x.id), W.szanseZ(st, x), "strefa z id")
	end end
	local candy = K.wg.STREFY.candy
	local function strzal(brak, nabite) -- świeży gracz w candy, któremu brakuje `brak` siły bramkarza; oddał strzał w chwili 1000
		local h = nowy(true)
		h.stan.sila = candy.sila * (1 - brak)
		Akcje.wykonaj(h, 500, "strefa", "candy")
		local ok, w = Akcje.wykonaj(h, 1000, "strzal", nabite or 5)
		spr(ok, "strzał", w)
		return h, w
	end
	local function nic(h, co) spr(h.stan.gole == 0 and #h.stan.zagroda + #h.stan.plecak == 0, co .. ": bez nagrody", h.stan.gole) end
	local function tap(h, c, n, powod, co)
		local ok, w = Akcje.wykonaj(h, c, "tap", n)
		if powod then spr(ok == false and w == powod, co .. ": odmowa", ok, w) else spr(ok, co, w) end
		return w
	end
	local h, w = strzal(0.1, 7)
	local n = w.tap and w.tap.potrzeba
	spr(w.gol == false and w.pet == nil and n == W.tap(w.sila, w.wymagana) and w.tap.okno == T.okno, "strzał o 10% za słaby daje dogrywkę", w.tap)
	nic(h, "sama dogrywka")
	local po = tap(h, 1006, n, nil, "wystukany gol")
	spr(po.gol and po.pet and po.pet.uid == h.stan.zagroda[1].uid and po.pet.nowy and po.pet.strefa == "candy" and po.pet.gdzie == "zagroda" and po.pet.szansa >= 2 and po.tap == nil, "wynik jak po zwykłym golu", po)
	spr(po.szczescie == w.szczescie and po.nabite == w.nabite and po.nabite == 7 and po.sila == w.sila and po.wymagana == w.wymagana, "szczęście z chwili strzału", po.szczescie, w.szczescie)
	rowne(h.stan.gole, 1, "wystukany gol liczy się raz")
	tap(h, 1006.5, n, "No shot to save", "drugi raz") rowne(h.stan.gole, 1, "nagroda raz") rowne(#h.stan.zagroda, 1, "zwierzak raz")
	-- bez dogrywki
	h, w = strzal(T.ile + 0.01) spr(not w.gol and w.tap == nil, "brakuje o 1% za dużo: bez dogrywki") tap(h, 1006, 50, "No shot to save", "za słaby") nic(h, "za słaby")
	h, w = strzal(0) spr(w.gol and w.tap == nil, "zwykły gol bez dogrywki") tap(h, 1006, 10, "No shot to save", "po golu") rowne(h.stan.gole, 1, "po golu nie ma drugiego")
	h = nowy(true) tap(h, 5, 10, "No shot to save", "bez strzału")
	-- za mało, za szybko, po czasie: odmowa i dogrywka przepada
	h, w = strzal(0.1) tap(h, 1006, w.tap.potrzeba - 1, "Not enough taps", "o jedno za mało") tap(h, 1007, 14, "No shot to save", "po nieudanej") nic(h, "za mało")
	h, w = strzal(0.1) tap(h, 1000 + (w.tap.potrzeba - 1) / T.naSekunde, w.tap.potrzeba, "Too fast", "od razu po strzale") tap(h, 1006, 14, "No shot to save", "po za szybkiej") nic(h, "za szybko")
	h, w = strzal(0.1) tap(h, 1006, 1e6, "Too fast", "milion stuknięć") nic(h, "milion")
	h, w = strzal(0.1) tap(h, 1030, math.ceil((T.okno + 1) * T.naSekunde) + 1, "Too fast", "długie czekanie nie daje więcej stuknięć") nic(h, "czekanie")
	h, w = strzal(0.1) tap(h, 1000 + T.czeka + 0.1, w.tap.potrzeba, "Too late", "po czasie") nic(h, "po czasie")
	h, w = strzal(0.1) tap(h, 1000 + T.czeka - 0.1, w.tap.potrzeba, nil, "wolny telefon zdąży")
	-- zmiana strefy i następny strzał kasują, powtórka tej samej strefy nie
	h, w = strzal(0.1) Akcje.wykonaj(h, 1004, "strefa", "trawa") Akcje.wykonaj(h, 1005, "strefa", "candy") tap(h, 1006, 14, "No shot to save", "inna strefa") nic(h, "inna strefa")
	h, w = strzal(0.1) Akcje.wykonaj(h, 1004, "strefa", nil) tap(h, 1006, 14, "No shot to save", "zejście na plac") nic(h, "plac")
	h, w = strzal(0.1) Akcje.wykonaj(h, 1004, "strefa", "candy") tap(h, 1006, w.tap.potrzeba, nil, "ta sama strefa nie przeszkadza")
	h, w = strzal(0.1) h.stan.sila = 0 Akcje.wykonaj(h, 1010, "strzal", 1) tap(h, 1016, 14, "No shot to save", "następny strzał, już bez szans") nic(h, "następny strzał")
	h, w = strzal(0.1) Akcje.wykonaj(h, 1004, "proba", { reset = true }) tap(h, 1006, 14, "No shot to save", "reset z panelu") nic(h, "reset")
	-- złe typy: odmowa, a dogrywka zostaje
	h, w = strzal(0.1)
	for i, x in niespodzianki() do
		local ok, r = Akcje.wykonaj(h, 1006 + i, "tap", x)
		spr(ok == false and type(r) == "string", "złe stuknięcia", x, r)
		h.dogrywka = h.dogrywka or { t = 1006, w = table.clone(w), potrzeba = 10 }
	end
	spr(Akcje.wykonaj(h, 1030, "tap") == false, "bez liczby") nic(h, "złe typy")
	-- wymuszony zwierzak z panelu czeka na wystukanego gola
	h = nowy(true) h.stan.sila = candy.sila * 0.95
	Akcje.wykonaj(h, 1, "proba", { wymusPet = { "sfinks", "gold", "big" } }) Akcje.wykonaj(h, 2, "strefa", "candy") Akcje.wykonaj(h, 60, "strzal", 1)
	po = tap(h, 66, 14, nil, "wymuszony zwierzak") spr(po.pet.id == "sfinks" and po.pet.wariant == "gold" and h.wymusPet == nil, "wymuszony zwierzak z dogrywki")
	spr(Stan.doZapisu(h).dogrywka == nil, "dogrywka nie trafia do zapisu")
end

---------------------------------------------------------------- komplet krainy w PET INDEX: +K.KOMPLET% monet z zagrody na stałe
do
	local h = nowy(true)
	h.stan.miejsca = 5
	local wszystkie, komplety = 0, 0
	for nr, z in K.STREFY do
		local pety = {}
		for _, p in K.PETY do if p.strefa == z.id then table.insert(pety, p) end end
		rowne(W.brakuje(h.stan, z), #pety, z.id .. ": na początku brakuje wszystkich") rowne(W.brakuje(h.stan, z.id), #pety, "strefa z id")
		for i, p in pety do
			Stan.dodajZwierzaka(h, p.id, "zwykly", "normal")
			wszystkie += 1
			if i == #pety then komplety += 1 end
			local suma = 0
			for _, x in h.stan.zagroda do suma += x.dochod end
			rowne(W.brakuje(h.stan, z), #pety - i, z.id .. ": ilu jeszcze brakuje")
			rowne(W.premia(h.stan), K.KOMPLET * komplety, z.id .. ": premia dopiero przy komplecie")
			blisko(h.stan.dochod, suma * (100 + K.KOMPLET * komplety) / 100, z.id .. ": zarobek z premią od razu, także gdy zwierzak trafił do plecaka")
		end
	end
	rowne(wszystkie, #K.PETY, "wszystkie zwierzaki z krain") rowne(W.premia(h.stan), K.KOMPLET * #K.STREFY, "pełny INDEX")
	local z = Stan.doZapisu(h)
	local q = Stan.wczytaj(z, losowe(5))
	rowne(W.premia(q.stan), W.premia(h.stan), "premia po wczytaniu") blisko(q.stan.dochod, h.stan.dochod, "zarobek po wczytaniu")
	-- sprzedaż i oddanie zwierzaków niczego nie zabiera, a sekretne i te z kuli niczego nie dają
	while #h.stan.zagroda > 0 do Stan.sprzedaj(h, "zagroda", 1) end
	rowne(W.premia(h.stan), K.KOMPLET * #K.STREFY, "po sprzedaży premia zostaje")
	local s2 = nowy(true)
	for _, p in K.SEKRETNE do s2.stan.odkryte[p.id] = true end
	rowne(W.premia(s2.stan), 0, "sekretne nie dają premii")
	rowne(W.premia({}), 0, "bez spisu odkrytych") rowne(W.razyMonety({}), 1, "bez spisu odkrytych")
	blisko(W.razyMonety({ odkryte = h.stan.odkryte, przepustki = { monety2 = true } }), 2 * (100 + K.KOMPLET * #K.STREFY) / 100, "premia razem z 2X PAWS")
	spr(K.KOMPLET * #K.STREFY <= 60, "premia zostaje mała", K.KOMPLET * #K.STREFY)
end

---------------------------------------------------------------- zagroda, plecak, dochód
g, t = nowy(true), 0
s = g.stan
rowne(s.miejsca, 5, "miejsca na start")
a("proba", { miejsca = 10 })
-- panel admina: komplet rzeczy, założone najlepsze, liczby z limitem; bez uprawnień nic z tego
do
	local h = nowy(true)
	local ok = Akcje.wykonaj(h, 1, "proba", { wszystko = "buty" }) and Akcje.wykonaj(h, 1, "proba", { wszystko = "bramki" }) and Akcje.wykonaj(h, 1, "proba", { wszystko = "skille", monety = 1e300, sila = 0 / 0 })
	spr(ok, "panel admina: akcje")
	local ile = 0
	for _ in h.stan.skille do ile += 1 end
	spr(h.stan.but == K.BUTY[#K.BUTY].id and h.stan.bramka == K.BRAMKI[#K.BRAMKI].id and ile == #LOSOWE - 1 + #K.NAGRODY - #K.BOHATEROWIE and h.stan.skille.zwykly == nil, "panel admina: komplet", h.stan.but, h.stan.bramka, ile)
	spr(h.stan.monety == Stan.NAJWIECEJ and h.stan.sila == 0, "panel admina: limit liczb", h.stan.monety, h.stan.sila)
	spr(Stan.doZapisu(h).admin == nil, "uprawnienie nie trafia do zapisu")
	local n = nowy(false)
	spr(not Akcje.wykonaj(n, 1, "proba", { wszystko = "buty" }) and next(n.stan.buty) == nil, "bez uprawnień panel nic nie daje")
end
a("proba", { pet = { "krolik" }, ile = 9 }) a("proba", { pet = { "jelen", "gold", "big" } }) a("proba", { pet = { id = "smoczek" } })
rowne(#s.zagroda, 10, "zagroda pełna") rowne(#s.plecak, 1, "nadmiar w plecaku")
local zaMiejsca = 1 + K.ZA_MIEJSCE * (s.miejsca - K.MIEJSCA) / 100 -- każde kupione miejsce podnosi zarobek całej zagrody
blisko(s.dochod, zaMiejsca * (9 * W.dochod("krolik") + W.dochod("jelen", "gold", "big")), "dochód")
local smok = s.plecak[1].uid
odmowa("Already in the pen", "zagroda", "wstaw", s.zagroda[1].uid) odmowa("Already in your bag", "zagroda", "zdejmij", smok) odmowa("Not owned", "zagroda", "sprzedaj", 999)
spr(a("zagroda", "zdejmij", s.zagroda[1].uid) and a("zagroda", "wstaw", smok) and #s.zagroda == 10 and #s.plecak == 1, "zamiana")
blisko(s.dochod, zaMiejsca * (8 * W.dochod("krolik") + W.dochod("jelen", "gold", "big") + W.dochod("smoczek")), "dochód po zamianie")
a("proba", { pet = { "owca" } })
ok, w = a("zagroda", "najlepsze")
spr(ok and s.zagroda[1].id == "smoczek" and s.zagroda[2].id == "owca" and s.zagroda[3].id == "jelen" and w.dochod == s.dochod and #s.zagroda == 10 and #s.plecak == 2, "najlepsze")
local przed = s.monety
ok, w = a("zagroda", "sprzedaj", smok)
spr(ok and w.monety == W.dochod("smoczek") * K.SPRZEDAZ and s.monety == przed + w.monety and #s.zagroda == 9, "sprzedaż")
-- pełna zagroda: wstawiony staje na miejscu najsłabszego, a ten wraca do plecaka; sprzedaż wielu naraz bierze tylko z plecaka
do
	local h, czas = nowy(true), 0
	local z = h.stan
	local function b(...) czas += 1 return Akcje.wykonaj(h, czas, ...) end
	b("proba", { pet = { "krolik" }, ile = 2 }) b("proba", { pet = { "krolik", "zwykly", "small" } }) b("proba", { pet = { "krolik" }, ile = 2 }) b("proba", { pet = { "smoczek" } }) b("proba", { pet = { "krolik", "zwykly", "small" }, ile = 3 })
	rowne(#z.zagroda, 5, "zamiana: pełna zagroda") rowne(#z.plecak, 4, "zamiana: plecak")
	local maly, smoczek, malutki = z.zagroda[3].uid, z.plecak[1].uid, z.plecak[2].uid
	Stan.zmienione(h)
	local ok, x = b("zagroda", "wstaw", smoczek)
	spr(ok and x.zamiast == maly and x.dochod == z.dochod and z.dochod == 4 * W.dochod("krolik") + W.dochod("smoczek"), "zamiana z najsłabszym", x and x.zamiast)
	spr(#z.zagroda == 5 and z.zagroda[3].uid == smoczek and #z.plecak == 4 and z.plecak[1].uid == maly, "reszta stoi, gdzie stała")
	local zm = Stan.zmienione(h)
	spr(zm.zagroda == z.zagroda and zm.plecak == z.plecak and zm.dochod == z.dochod, "zamiana idzie do klienta")
	local najslabszy = z.zagroda[1].uid -- z równych najmłodszy
	for _, p in z.zagroda do if p.id == "krolik" and p.uid > najslabszy then najslabszy = p.uid end end
	ok, x = b("zagroda", "wstaw", malutki)
	spr(ok and x.zamiast == najslabszy and #z.zagroda == 5, "słabszego też wolno wstawić, wychodzi najmłodszy z najsłabszych")
	for _, zle in { {}, "x", 5, { 1, "a" }, { 0 / 0 }, { math.huge }, { {} }, { a = 1 }, false } do
		ok, x = b("zagroda", "wiele", zle)
		spr(ok == false and x == "Bad request", "sprzedaż wielu: śmieci", x)
	end
	local duzo = {}
	for i = 1, K.PLECAK + 2 do duzo[i] = i end
	ok, x = b("zagroda", "wiele", duzo) spr(ok == false and x == "Bad request", "sprzedaż wielu: za długa lista")
	ok, x = b("zagroda", "wiele", { 99999 }) spr(ok == false and x == "Not owned", "sprzedaż wielu: cudze")
	local mial, dochod, wPlecaku = z.monety, z.dochod, #z.plecak
	local suma = W.cenaSprzedazy(z.plecak[1]) + W.cenaSprzedazy(z.plecak[3])
	ok, x = b("zagroda", "wiele", { z.plecak[1].uid, z.plecak[3].uid, z.plecak[1].uid, z.zagroda[1].uid, 99999 }) -- powtórzony, z zagrody i cudzy nic nie dają
	spr(ok and x.ile == 2 and x.monety == suma and z.monety == mial + suma and #z.plecak == wPlecaku - 2 and #z.zagroda == 5 and z.dochod == dochod, "sprzedaż wielu naraz", x and x.ile)
	b("proba", { pet = { "zacmienie" } }) b("proba", { pet = { "krolik" }, ile = K.PLECAK })
	local wszystkie = {}
	for _, p in z.plecak do table.insert(wszystkie, p.uid) end
	ok, x = b("zagroda", "wiele", wszystkie)
	spr(ok and x.ile == #wszystkie and #z.plecak == 0 and #z.zagroda == 5 and z.monety <= Stan.NAJWIECEJ, "cały plecak naraz", x and x.ile)
end
a("proba", { pet = { "kaczka" }, ile = 200 })
rowne(#s.plecak, K.PLECAK, "plecak ma granicę")
local _, gdzie, sprz = Stan.dodajZwierzaka(g, "krolik", "zwykly", "small")
spr(gdzie == "sprzedany" and sprz.monety == W.dochod("krolik", "zwykly", "small") * K.SPRZEDAZ, "najsłabszy sprzedaje się sam")
_, gdzie, sprz = Stan.dodajZwierzaka(g, "smoczek", "diamond", "colossal")
spr(gdzie == "plecak" and sprz.pet.id ~= "smoczek", "dobry zwierzak zostaje")
s.monety, g.reszta, s.dochod = 0, 0, 7
for _ = 1, 6000 do Stan.plyn(g, 1 / 60) end
spr(math.abs(s.monety - 700) <= 1, "monety za 100 s po 1/60 s", s.monety)
a("proba", { wymusPet = { "sfinks", "diamond", "colossal" }, sila = 1e9, tempo = true })
a("strefa", "trawa")
ok, w = a("strzal", 1)
spr(w.gol and w.pet.id == "sfinks" and w.pet.wariant == "diamond" and w.pet.nowy, "wymuszony zwierzak do prób")
-- nowe warianty i wielkości przechodzą całą drogę: panel → gol → zagroda i plecak → sprzedaż → zapis → to, co widzą inni
do
	local h, c = nowy(true), 0
	local function b(...) c += 100 return Akcje.wykonaj(h, c, ...) end
	b("proba", { miejsca = 20, sila = 1e16 }) b("strefa", "smocza")
	for _, w in K.WARIANTY do for _, r in K.ROZMIARY do
		spr(b("proba", { wymusPet = { "ryu", w.id, r.id }, tempo = true }), "wymuszony " .. w.id .. " " .. r.id)
		local ok, x = b("strzal", 1)
		spr(ok and x.gol and x.pet.wariant == w.id and x.pet.rozmiar == r.id and x.pet.dochod == 8e14 * w.mnoznik * r.mnoznik and x.pet.szansa == W.szansa("ryu", w.id, r.id), "gol daje " .. w.id .. " " .. r.id, x)
	end end
	b("zagroda", "najlepsze")
	local st = h.stan
	spr(st.zagroda[1].wariant == "stellar" and st.zagroda[1].rozmiar == "ultimate" and #st.zagroda == 20 and #st.plecak == math.min(K.PLECAK, #K.WARIANTY * #K.ROZMIARY - 20), "najdroższy stoi pierwszy")
	local dane = Stan.doZapisu(h)
	spr(dane.zagroda[1][1] == "ryu" and dane.zagroda[1][2] == "stellar" and dane.zagroda[1][3] == "ultimate", "zapis trzyma id, nie numery z listy")
	local q = Stan.wczytaj(dane, losowe(1)).stan
	rowne(q.dochod, st.dochod, "po wczytaniu ten sam dochód")
	for _, l in { "zagroda", "plecak" } do for i, p in st[l] do spr(q[l][i].id == p.id and q[l][i].wariant == p.wariant and q[l][i].rozmiar == p.rozmiar and q[l][i].dochod == p.dochod, "po wczytaniu ten sam zwierzak", l, i) end end
	local wpis
	local pub = Publiczne.nowe({ FireAllClients = function(_, x) wpis = x["5"] end }, {})
	pub:stan({ UserId = 5, DisplayName = "Ela" }, st, nil) pub:wyslij()
	spr(wpis.pety[1].wariant == "stellar" and wpis.pety[1].rozmiar == "ultimate", "inni widzą nowy wariant i wielkość")
	-- kolejność i długość list w Katalogu nic nie znaczą dla zapisu, a nieznane id przepada bez błędu i niczego nie przesuwa
	local obcy = Stan.wczytaj({ monety = 5, zagroda = { { "krolik", "onyx", "normal" }, { "kaczka", "ruby", "infinite" }, { "kaczka", "gold", "mega" }, { "bazyliszek", "gold", "big" }, { "lis", 5, 2 }, { "lis", "emerald", "titanic" } }, plecak = { { "lis" }, {}, false, { "jez", "zwykly", "galactic" } }, odkryte = { "bazyliszek", "lis" } }, losowe(1)).stan
	spr(#obcy.zagroda == 2 and obcy.zagroda[1].id == "kaczka" and obcy.zagroda[1].rozmiar == "infinite" and obcy.zagroda[2].wariant == "emerald" and #obcy.plecak == 1 and obcy.plecak[1].rozmiar == "galactic" and obcy.monety == 5 and obcy.dochod == W.dochod("kaczka", "ruby", "infinite") + W.dochod("lis", "emerald", "titanic"), "nieznane id z zapisu")
	-- sprzedaż najdroższego i dwadzieścia takich naraz: sufit trzyma, monety zostają liczbą całkowitą
	st.monety = 0
	local ok, x = b("zagroda", "sprzedaj", st.zagroda[1].uid)
	spr(ok and x.monety == 1.44e25 and st.monety == 1.44e25, "sprzedaż najdroższego", x.monety)
	b("proba", { pet = { "ryu", "stellar", "ultimate" }, ile = 20 }) b("zagroda", "najlepsze")
	blisko(st.dochod / 1e21, 20 * 8e14 * 25000 * 12000 / 1e21 * (1 + K.ZA_MIEJSCE * 15 / 100), "dwadzieścia najdroższych")
	st.monety, h.reszta = 0, 0
	for _ = 1, 60 do Stan.plyn(h, 1 / 60) end
	spr(math.abs(st.monety / st.dochod - 1) < 1e-9 and st.monety % 1 == 0, "dochód dolicza się dokładnie", st.monety)
	for _ = 1, 9000 do Stan.plyn(h, 1 / 60) end
	rowne(st.monety, Stan.NAJWIECEJ, "sufit monet")
	spr(b("kup", "buty", "but28") and st.monety == Stan.NAJWIECEJ - K.wg.BUTY.but28.cena, "zakup na suficie", st.monety)
	-- zwierzak z kuli za Robux idzie za rekordem gracza także przy najdroższym zwierzaku gry, a jego sprzedaż zatrzymuje się na suficie
	local _, _, kitsune = Stan.dodajZwierzaka(h, "kitsune", "zwykly", "normal")
	local zKuli = st.plecak[#st.plecak]
	spr(kitsune == nil and zKuli.id == "kitsune" and zKuli.dochod == 10 * 2.4e23 and #L.skrot(zKuli.dochod) <= 7, "kula przy najwyższym rekordzie", zKuli.dochod)
	spr(b("zagroda", "sprzedaj", zKuli.uid) and st.monety == Stan.NAJWIECEJ, "sprzedaż na suficie", st.monety)
	-- pełny plecak: automat sprzedaje najsłabszego, nigdy nowego rzadkiego
	b("proba", { pet = { "ryu", "ruby", "infinite" }, ile = 200 })
	local _, gdzie, sprz = Stan.dodajZwierzaka(h, "ryu", "zwykly", "normal")
	spr(gdzie == "sprzedany" and sprz.monety == 8e14 * K.SPRZEDAZ, "automat sprzedaje najsłabszego")
end

---------------------------------------------------------------- powiększanie zagrody za monety
g, t = nowy(false), 0
s = g.stan
odmowa("Not enough paws", "zagroda", "powieksz")
s.monety = W.cenaMiejsca(5) - 1
odmowa("Not enough paws", "zagroda", "powieksz")
spr(s.miejsca == 5 and s.monety == W.cenaMiejsca(5) - 1, "odmowa nic nie zabiera")
for _, x in { "krolik", "krolik", "krolik", "krolik", "krolik", "kaczka", "lis", "kaczka" } do Stan.dodajZwierzaka(g, x, "zwykly", "normal") end
spr(#s.zagroda == 5 and #s.plecak == 3, "pięć w zagrodzie, reszta w plecaku")
s.monety += 1
Stan.zmienione(g)
ok, w = a("zagroda", "powieksz", 99) -- dodatkowy argument (np. cudza liczba miejsc) nic nie znaczy
spr(ok and w.miejsca == 6 and w.dochod == s.dochod and s.miejsca == 6 and s.monety == 0, "powiększenie", ok, w)
spr(#s.zagroda == 6 and s.zagroda[6].id == "lis" and #s.plecak == 2 and math.abs(s.dochod - (1 + K.ZA_MIEJSCE / 100) * (5 * W.dochod("krolik") + W.dochod("lis"))) < 1e-9, "wolne miejsce bierze najlepszy z plecaka")
local zm = Stan.zmienione(g)
spr(zm.miejsca == 6 and zm.monety == 0 and #zm.zagroda == 6 and #zm.plecak == 2 and zm.dochod == s.dochod, "zmiany idą do klienta")
odmowa("Not enough paws", "zagroda", "powieksz")
s.monety = W.cenaMiejsca(6)
a("zagroda", "powieksz")
rowne(s.zagroda[7].uid, 6, "z dwóch takich samych starszy")
s.monety = W.cenaMiejsca(7)
a("zagroda", "powieksz")
local uklad = {}
for i, p in s.zagroda do uklad[i] = p.uid end
table.sort(uklad)
a("zagroda", "najlepsze")
local po = {}
for i, p in s.zagroda do po[i] = p.uid end
table.sort(po)
spr(#s.plecak == 0 and table.concat(uklad, " ") == table.concat(po, " "), "zgodne z „najlepsze”")
s.monety = W.cenaMiejsca(8)
ok, w = a("zagroda", "powieksz")
spr(ok and w.miejsca == 9 and #s.zagroda == 8, "pusty plecak: miejsce czeka")
do -- premia za miejsce wchodzi w chwili kupna, także gdy nikt nie czeka w plecaku; miejsca na start jej nie dają
	local h = nowy(false)
	for _ = 1, 3 do Stan.dodajZwierzaka(h, "lis", "zwykly", "normal") end
	local d = h.stan.dochod
	spr(h.stan.miejsca == K.MIEJSCA and #h.stan.plecak == 0 and d == 3 * W.dochod("lis"), "miejsca na start bez premii", d)
	Stan.zmienione(h)
	h.stan.monety = W.cenaMiejsca(K.MIEJSCA) + W.cenaMiejsca(K.MIEJSCA + 1)
	for i = 1, 2 do
		table.clear(h.tempo)
		local ok2, w2 = Akcje.wykonaj(h, 10 * i, "zagroda", "powieksz")
		spr(ok2 and #h.stan.plecak == 0 and w2.dochod == h.stan.dochod and Stan.zmienione(h).dochod == h.stan.dochod, "zarobek z nowym miejscem od razu idzie do gracza", w2)
		blisko(h.stan.dochod, d * (1 + i * K.ZA_MIEJSCE / 100), "pusty plecak: premia za miejsce od razu")
	end
end
_, gdzie = Stan.dodajZwierzaka(g, "krolik", "zwykly", "small")
spr(gdzie == "zagroda" and #s.zagroda == 9, "następny zwierzak staje na nowym miejscu")
s.monety = 1e15
local wydane = 0
for i = 9, 19 do
	wydane += W.cenaMiejsca(i)
	ok, w = a("zagroda", "powieksz")
	spr(ok and w.miejsca == i + 1, "miejsce " .. i + 1)
end
rowne(s.monety, 1e15 - wydane, "cena każdego miejsca")
-- premia za miejsca: na start żadna, za każde kupione po tyle samo, razem z kompletami i 2X PAWS
for i = K.MIEJSCA, K.MIEJSCA_MAKS do blisko(W.razyMonety({ miejsca = i }), 1 + K.ZA_MIEJSCE * (i - K.MIEJSCA) / 100, "premia za miejsca: " .. i) end
blisko(W.razyMonety({ miejsca = K.MIEJSCA_MAKS, przepustki = { monety2 = true } }), 2 * (1 + K.ZA_MIEJSCE * 15 / 100), "premia za miejsca z 2X PAWS")
odmowa("Your pen is already max size", "zagroda", "powieksz")
spr(s.miejsca == 20 and s.monety == 1e15 - wydane, "ponad 20 się nie da i nic nie kosztuje")
for _ = 1, 15 do Stan.dodajZwierzaka(g, "jez", "zwykly", "normal") end
spr(#s.zagroda == 20 and #s.plecak == 4, "dwadzieścia zwierzaków", #s.zagroda)
rowne(Stan.wczytaj(Stan.doZapisu(g), losowe(1)).stan.miejsca, 20, "miejsca zapisują się")
-- sto próśb naraz: płaci się za każde, najwyżej tyle, ile puści limit
g = nowy(false)
g.stan.monety = 2000
n = 0
for _ = 1, 100 do if Akcje.wykonaj(g, 50, "zagroda", "powieksz") then n += 1 end end
spr(n == 2 and g.stan.miejsca == 7 and g.stan.monety == 2000 - W.cenaMiejsca(5) - W.cenaMiejsca(6), "seria próśb kupuje tylko to, na co stać", n)
-- ustawienie do prób
g, t = nowy(true), 0
for _, p in { { 12, 12 }, { 99, 20 }, { -3, 5 }, { 7.9, 7 } } do
	a("proba", { miejsca = p[1] })
	rowne(g.stan.miejsca, p[2], "proba miejsca " .. p[1])
end
a("proba", { miejsca = 0 / 0 }) a("proba", { miejsca = "8" })
rowne(g.stan.miejsca, 7, "proba: śmieci")
a("proba", { miejsca = 20, pet = { "krolik" }, ile = 12 }) a("proba", { pet = { "jelen" } }) a("proba", { miejsca = 5 })
spr(#g.stan.zagroda == 5 and #g.stan.plecak == 8 and g.stan.zagroda[1].id == "jelen", "proba: mniejsza zagroda oddaje nadmiar do plecaka")
a("proba", { reset = true })
rowne(g.stan.miejsca, 5, "reset")

---------------------------------------------------------------- 60 tys. przypadkowych akcji: nic się nie psuje
g, t = nowy(true), 0
s = g.stan
a("proba", { monety = 1e20, sila = 5e14 })
g.proby = false
local los = losowe(42)
local function z(l) return l[1 + math.floor(los:NextNumber() * #l)] end
local id = {}
for _, gr in { "BUTY", "BRAMKI", "SKILLE", "NOTATNIKI", "STREFY" } do for x in K.wg[gr] do table.insert(id, x) end end
table.sort(id)
local gole = 0
for i = 1, 60000 do
	t += los:NextNumber() * 3
	local nazwa = z({ "kup", "zaloz", "otworzNotatnik", "strefa", "strzal", "strzal", "zagroda", "zagroda", "kop", "samouczek" })
	local x = if los:NextNumber() < 0.1 then z(niespodzianki()) else z({ "buty", "bramki", "notatniki", "skille", "wstaw", "zdejmij", "najlepsze", "sprzedaj", "powieksz", z(id), math.floor(los:NextNumber() * 12) })
	local y = if los:NextNumber() < 0.5 then z(id) else math.floor(los:NextNumber() * (g.uid + 2))
	if nazwa == "kop" then Akcje.kop(g, t) else
		local o, r = Akcje.wykonaj(g, t, nazwa, x, y)
		if o == false then spr(type(r) == "string", "powód jest tekstem", nazwa, r) elseif nazwa == "strzal" and r.gol then gole += 1 end
	end
	Stan.plyn(g, 0.5)
	if i % 50 == 0 then
		local suma, uidy, dobre = 0, {}, true
		for _, p in s.zagroda do suma += p.dochod end
		for _, l in { s.zagroda, s.plecak } do for _, p in l do dobre = dobre and not uidy[p.uid] uidy[p.uid] = true end end
		for _, x in K.BOHATEROWIE do
			local ile = 0
			for _, l in { s.zagroda, s.plecak } do for _, p in l do if p.id == x.id then ile += 1 end end end
			spr(ile == (if s.gole > x.gole + #K.NAGRODY then 1 else ile) and ile <= 1, "bohater w przypadkowych akcjach: " .. x.id, ile, s.gole)
		end
		for _, x in K.NAGRODY do if not x.bohater then spr(s.skille[x.id] == (if s.gole > x.gole + #K.NAGRODY then 1 elseif s.gole < x.gole then nil else s.skille[x.id]), "strzał za gole w przypadkowych akcjach: " .. x.id, s.skille[x.id], s.gole) end end
		spr(dobre and suma * W.razyMonety(s) == s.dochod and s.monety >= 0 and s.monety == math.floor(s.monety) and #s.zagroda <= s.miejsca and s.miejsca >= 5 and s.miejsca <= 20 and #s.plecak <= K.PLECAK and #s.notesy <= K.NOTESY and (not s.but or s.buty[s.but]) and s.bramki[s.bramka], "stan po " .. i)
	end
end
spr(gole > 500, "w przypadkowych akcjach padały gole", gole)
spr(s.miejsca > 10, "w przypadkowych akcjach rosła zagroda", s.miejsca)

---------------------------------------------------------------- zapis: tam i z powrotem, zepsute dane
local function kopia(x) -- tak jak DataStore: same dane, nowe tabele
	if type(x) ~= "table" then
		assert(type(x) == "number" and x == x or type(x) == "string" or type(x) == "boolean", "tego nie da się zapisać: " .. type(x))
		return x
	end
	local w, liczby, teksty = {}, 0, 0
	for k, q in x do
		if type(k) == "number" then liczby += 1 else teksty += 1 end
		w[k] = kopia(q)
	end
	assert(liczby == 0 or teksty == 0, "mieszane klucze")
	assert(liczby == #x, "dziury w liście")
	return w
end
local dane = kopia(Stan.doZapisu(g))
local h = Stan.wczytaj(kopia(dane), losowe(1))
local function tekst(x) -- porównanie bez względu na kolejność kluczy
	if type(x) ~= "table" then return tostring(x) end
	local l = {}
	for k, q in x do table.insert(l, tostring(k) .. "=" .. tekst(q)) end
	table.sort(l)
	return "{" .. table.concat(l, ",") .. "}"
end
local function bezSamouczka(g) -- zapis gracza bez pól, których stary zapis nie miał; weteran ma je zawsze takie same
	local w = Stan.doZapisu(g)
	spr(w.samouczek == 0 and #w.poznane == #K.SAMOUCZEK.poznane and w.lejek == nil, "weteran nie zobaczy samouczka", w.samouczek, #w.poznane)
	w.samouczek, w.poznane = nil, nil
	return w
end
rowne(tekst(Stan.doZapisu(h)), tekst(dane), "zapis i odczyt dają to samo")
rowne(h.stan.dochod, s.dochod, "dochód po wczytaniu")
rowne(next(h.zmiany), nil, "po wczytaniu nic nie czeka")
for _, zepsute in { 5, "x", {}, { monety = 0 / 0, sila = -5, poziom = "a", xp = 1e9, buty = 3, but = "but99", bramka = "x", skille = { smok = -1, x = 3 }, skill = "smok", zagroda = { 1, { "nic" }, { "krolik", "zwykly", "big" } }, plecak = "?" } } do
	local q = Stan.wczytaj(zepsute, losowe(1)).stan
	spr(q.monety == 0 and q.sila == 0 and q.poziom == 1 and q.but == false and q.bramka == "bramka01" and q.skill == "zwykly" and q.xp < q.xpMax, "zepsuty zapis daje grywalny stan")
end
-- miejsca w zepsutym i w starym zapisie
for _, p in { { nil, 5 }, { 0 / 0, 5 }, { -4, 5 }, { "a", 5 }, { {}, 5 }, { true, 5 }, { 0, 5 }, { 8.7, 8 }, { 20, 20 }, { 21, 20 }, { 1e300, 20 }, { math.huge, 20 } } do
	local q = Stan.wczytaj({ miejsca = p[1], monety = 3 }, losowe(1)).stan
	spr(q.miejsca == p[2] and q.monety == 3 and (W.cenaMiejsca(q.miejsca) ~= nil) == (q.miejsca < 20), "miejsca z zapisu", p[1], q.miejsca)
end
local stary = { monety = 10, zagroda = {}, plecak = { { "kaczka", "zwykly", "normal" } } } -- zapis sprzed zmiany: dziesięć w zagrodzie, bez pola `miejsca`
for i = 1, 9 do stary.zagroda[i] = { "krolik", "zwykly", "normal" } end
stary.zagroda[10] = { "smoczek", "gold", "big" }
local q = Stan.wczytaj(kopia(stary), losowe(1))
spr(#q.stan.zagroda == 5 and #q.stan.plecak == 6 and q.stan.zagroda[1].id == "smoczek" and q.stan.dochod == W.dochod("smoczek", "gold", "big") + W.dochod("kaczka") + 3 * W.dochod("krolik"), "stary zapis: zostają najlepsze, nic nie ginie")
rowne(next(q.zmiany), nil, "po starym zapisie nic nie czeka")
local uidy = {}
for _, l in { q.stan.zagroda, q.stan.plecak } do for _, p in l do spr(not uidy[p.uid], "różne uid") uidy[p.uid] = true end end
local duzo = nowy(true)
Stan.ustaw(duzo, "miejsca", 20)
for i = 1, 120 do Stan.dodajZwierzaka(duzo, "skarabeusz", "rainbow", "colossal") end
spr(#tekst(Stan.doZapisu(duzo)) < 20000, "zapis mieści się z zapasem w 4 MB", #tekst(Stan.doZapisu(duzo)))

---------------------------------------------------------------- duży update (26.12.2026): nowe rzeczy przechodzą całą drogę: sklep → założenie → notatnik → gol → zapis → to, co widzą inni
do
	local g, t = nowy(false), 0
	local s = g.stan
	local function a(...) t += 100 return Akcje.wykonaj(g, t, ...) end
	s.monety = 5e21
	local wydane = 0
	for _, p in { { "buty", "BUTY", "but" }, { "bramki", "BRAMKI", "bramka" } } do
		for _, x in K[p[2]] do
			if x.cena > 0 then
				local ok, w = a("kup", p[1], x.id)
				wydane += x.cena
				spr(ok and w.zalozone and s[p[3]] == x.id and s[p[1]][x.id] == true, "kupione i założone: " .. x.id, w)
			end
		end
		spr(a("zaloz", p[1], K[p[2]][3].id) and a("zaloz", p[1], K[p[2]][#K[p[2]]].id), "zmiana i powrót: " .. p[1])
	end
	spr(math.abs(s.monety / (5e21 - wydane) - 1) <= 1e-13, "przy 5Sx monet ceny schodzą co do bilionowych części", s.monety, 5e21 - wydane)
	local wszystkie = {}
	for _, n in K.NOTATNIKI do
		for _ = 1, 40 do
			spr(a("kup", "notatniki", n.id), "notatnik " .. n.id)
			local naj = 1
			for id in s.skille do naj = math.max(naj, (W.strzal(s, id))) end
			local ok, w = a("otworzNotatnik", 1)
			spr(not ok or w.rekord == (if w.nowy and K.wg.SKILLE[w.skill].szczescie > naj then naj else nil) and (w.rekord == nil or w.nowy), "rekord szczęścia " .. n.id, w)
			spr(ok and n.szanse[w.skill] ~= nil and w.szansa == W.szansaSkilla(w.skill) and w.rzadkosc == K.wg.SKILLE[w.skill].rzadkosc and w.notatnik == n.id, "skill z notatnika " .. n.id, w)
			if ok then wszystkie[w.skill] = true end
		end
	end
	for _, id in { "grom", "rozdymka", "pryzmat", "mlot", "ufo", "feniks", "planety", "kraken", "wir", "cien", "pixel", "pociag", "mech", "karty", "lustro", "szachy", "poludnie", "duchy" } do spr(wszystkie[id], "wypada " .. id) end
	-- strzały SECRET: wymuszone jak z panelu, reszta drogi prawdziwa; losowanie też umie je dać (ostatnie 0,01% notatnika)
	for n, id in { notes7 = "otchlan", notes8 = "lotos", notes9 = "geneza", notes10 = "sen", notes11 = "final" } do
		g.wymusSkill = id
		s.skille[id] = nil
		a("kup", "notatniki", n)
		local ok, w = a("otworzNotatnik", 1)
		spr(ok and w.skill == id and w.nowy and w.rzadkosc == "secret" and w.szansa == W.szansaSkilla(id) and a("zaloz", "skille", id) and s.skill == id, "strzał SECRET: " .. id, w)
		rowne(W.losujSkill(n, { NextNumber = function() return 0.99995 end }), id, "losowanie daje " .. id)
		spr(W.losujSkill(n, { NextNumber = function() return 0.99985 end }) ~= id, "ale tylko w ostatniej dziesięciotysięcznej: " .. id)
	end
	for _, k in K.SKILLE do
		if k.premium then -- jest przepustką, a nie wpisem w `skille`: bez niej nie da się go założyć
			spr(not W.maSkill(s, k) and not a("zaloz", "skille", k.id) and s.skill ~= k.id, "niekupiony nie da się założyć: " .. k.id)
			s.przepustki[k.id] = true
		elseif not k.zawsze then
			s.skille[k.id] = 1
		end
		spr(W.maSkill(s, k) and a("zaloz", "skille", k.id) and s.skill == k.id, "założony " .. k.id)
	end
	-- wszystkie krainy: dokładnie tyle siły, ile trzeba, daje gola, o jeden mniej nie; wypada zwierzak z tej krainy
	a("zaloz", "skille", "zwykly")
	s.but = false
	local ile = {}
	for _, x in K.STREFY do
		s.sila = x.sila - 1
		a("strefa", x.id)
		local ok, w = a("strzal", x.maks)
		spr(ok and not w.gol and w.wymagana == x.sila and w.nabite == x.maks, "o jeden za mało: " .. x.id, w)
		s.sila = x.sila
		for _, p in K.BOHATEROWIE do Stan.dodajZwierzaka(g, p.id) end -- już są, więc z kapsuł lecą same zwierzaki krain
		for _ = 1, 60 do
			ok, w = a("strzal", x.maks)
			spr(ok and w.gol and K.wg.PETY[w.pet.id].strefa == x.id, "gol: " .. x.id, w)
			ile[x.id] = (ile[x.id] or 0) + 1
		end
		s.skill = "final"
		ok, w = a("strzal", 1e9)
		rowne(w.szczescie, x.maks * K.wg.SKILLE.final.szczescie, "największe szczęście: " .. x.id)
		s.skill = "zwykly"
	end
	-- zapis tam i z powrotem ze wszystkim naraz
	s.skill, s.but = "final", "but28"
	Stan.dodajZwierzaka(g, "ryu", "ruby", "infinite")
	local dane = kopia(Stan.doZapisu(g))
	local h = Stan.wczytaj(kopia(dane), losowe(1))
	rowne(tekst(Stan.doZapisu(h)), tekst(dane), "zapis nowych rzeczy")
	spr(h.stan.skill == "final" and h.stan.but == "but28" and h.stan.bramka == "bramka25" and h.stan.monety == s.monety and h.stan.odkryte.ryu, "nowe rzeczy po wczytaniu")
	-- to, co widzą inni
	local wpis
	local pub = Publiczne.nowe({ FireAllClients = function(_, x) wpis = x["5"] end }, {})
	pub:stan({ UserId = 5, DisplayName = "Ela" }, h.stan, nil)
	pub:wyslij()
	spr(wpis.but == "but28" and wpis.skill == "final" and #wpis.pety == #h.stan.zagroda and wpis.pety[1].id == h.stan.zagroda[1].id, "nowe rzeczy w publicznych danych")

	-- ogromne monety: doliczają się i nie przekraczają granicy
	g = nowy(false)
	g.stan.monety, g.stan.dochod = 1e19, 3e12
	for _ = 1, 6000 do Stan.plyn(g, 1 / 60) end
	spr(math.abs((g.stan.monety - 1e19) / 3e14 - 1) < 1e-3, "dochód dolicza się także przy 10Qi monet", g.stan.monety - 1e19)
	g.stan.monety, g.stan.dochod = 5e21, 3e15 -- blisko sufitu nawet dochód sprzed ostatniej krainy nie ginie w zaokrągleniach
	for _ = 1, 6000 do Stan.plyn(g, 1 / 60) end
	spr(math.abs((g.stan.monety - 5e21) / 3e17 - 1) < 0.01, "dochód dolicza się także przy 5Sx monet", g.stan.monety - 5e21)
	g.stan.monety = 1e27 - 1e13
	Stan.monety(g, 1e21)
	rowne(g.stan.monety, 1e27, "górna granica monet")
	local pelny = Stan.wczytaj({ monety = 1e300, sila = math.huge }, losowe(1)).stan
	spr(pelny.monety == 1e27 and pelny.sila == 1e18, "górna granica w zapisie", pelny.monety, pelny.sila)
	rowne(Stan.wczytaj({ monety = 123456789012345678 }, losowe(1)).stan.monety, 123456789012345678, "duża liczba wraca z zapisu taka sama")
end
-- zapis sprzed dużego update'u wczytuje się bez zmian i po ponownym zapisaniu jest taki sam
do
	local stary = { monety = 987654321, sila = 1234567, poziom = 61, xp = 17, gole = 402, but = "but12", bramka = "bramka09", skill = "smok", miejsca = 17,
		buty = { "but02", "but05", "but12" }, bramki = { "bramka01", "bramka04", "bramka09" }, notesy = { "notes1", "notes3", "notes3" }, skille = { dzwiek = 7, klebek = 3, czas = 2, zycia = 1, smok = 1 },
		zagroda = { { "smoczek", "gold", "huge" }, { "sfinks", "zwykly", "normal" }, { "krolik", "diamond", "small" } }, plecak = { { "kaczka", "zwykly", "big" } }, odkryte = { "kaczka", "krolik", "sfinks", "smoczek" } }
	local g = Stan.wczytaj(kopia(stary), losowe(1))
	stary.kule, stary.przepustki, stary.paragony, stary.najlepszy = 0, {}, {}, W.dochod("smoczek", "gold", "huge") -- pola sklepu za Robux dochodzą puste, rekord liczy się ze zwierzaków
	rowne(tekst(bezSamouczka(g)), tekst(stary), "stary zapis po wczytaniu i zapisaniu")
	spr(math.abs(g.stan.dochod / ((1 + K.ZA_MIEJSCE * 12 / 100) * (W.dochod("smoczek", "gold", "huge") + W.dochod("sfinks") + W.dochod("krolik", "diamond", "small"))) - 1) < 1e-12 and W.czyGol(g.stan, "candy") and not W.czyGol(g.stan, "wulkan"), "stary gracz gra dalej")
end
-- zapis sprzed lodowca (sześć krain, nawet na dawnym suficie 1e18): nic nie ginie, nic się nie zmienia, a dalej idzie się dopiero po nową siłę
do
	local stary = { monety = 1e18, sila = 2.5e9, poziom = 1100, xp = 17, gole = 2500, but = "but18", bramka = "bramka15", skill = "lew", miejsca = 20,
		buty = { "but17", "but18" }, bramki = { "bramka01", "bramka15" }, notesy = { "notes6", "notes6" }, skille = { feniks = 4, lew = 1 },
		zagroda = { { "tygrys", "ruby", "infinite" }, { "jednorozec", "gold", "big" }, { "panda", "zwykly", "normal" } }, plecak = { { "ufoludek", "zwykly", "small" } }, odkryte = { "jednorozec", "panda", "tygrys", "ufoludek" },
		kule = 3, przepustki = { "monety2" }, najlepszy = 1.5e10 * 250 * 450, paragony = { "p1" } }
	local g = Stan.wczytaj(kopia(stary), losowe(1))
	rowne(tekst(bezSamouczka(g)), tekst(stary), "zapis z sześciu krain po wczytaniu i zapisaniu")
	spr(W.czyGol(g.stan, "kosmos") and not W.czyGol(g.stan, "lodowiec"), "nowa kraina czeka na nową siłę", W.silaRazem(g.stan))
	spr(Akcje.wykonaj(g, 1, "kup", "notatniki", "notes7") and Akcje.wykonaj(g, 2, "kup", "bramki", "bramka16") and g.stan.bramka == "bramka16" and g.stan.monety == 1e18 - K.wg.NOTATNIKI.notes7.cena - K.wg.BRAMKI.bramka16.cena, "stary gracz kupuje nowe rzeczy", g.stan.monety)
end

-- zapis z dziewięciu krain, na dawnym suficie 1e20 monet i z rekordem nie do pobicia: tak samo nic nie ginie, a Haunted Hollow czeka na nową siłę także u kogoś z Genesis Paw
do
	local stary = { monety = 1e20, sila = 4e12, poziom = 5600, xp = 17, gole = 6000, but = "but24", bramka = "bramka21", skill = "geneza", miejsca = 20,
		buty = { "but23", "but24" }, bramki = { "bramka01", "bramka21" }, notesy = { "notes9" }, skille = { geneza = 1, otchlan = 2, rydwan = 3 },
		zagroda = { { "kirin", "ruby", "infinite" }, { "hydra", "gold", "big" }, { "zacmienie", "zwykly", "huge" } }, plecak = { { "golab", "zwykly", "small" } }, odkryte = { "golab", "hydra", "kirin", "zacmienie" },
		kule = 0, przepustki = { "monety2", "szczescie2" }, najlepszy = 1.2e13 * 250 * 450, paragony = {} }
	local g = Stan.wczytaj(kopia(stary), losowe(1))
	rowne(tekst(bezSamouczka(g)), tekst(stary), "zapis z dziewięciu krain po wczytaniu i zapisaniu")
	spr(W.czyGol(g.stan, "olimp") and not W.czyGol(g.stan, "widmo"), "Haunted Hollow czeka na nową siłę", W.silaRazem(g.stan))
	local ok, w = Akcje.wykonaj(g, 1, "kup", "buty", "but25")
	spr(ok and w.zalozone and g.stan.but == "but25" and W.szybkosc(g.stan) == W.szybkosc({ but = "but24" }), "równie szybkie, ale mocniejsze buty zakładają się same", g.stan.but)
	ok, w = Akcje.wykonaj(g, 2, "kup", "buty", "but22")
	spr(ok and not w.zalozone and g.stan.but == "but25", "słabsze nie")
	spr(Akcje.wykonaj(g, 3, "kup", "notatniki", "notes11") and Akcje.wykonaj(g, 4, "kup", "bramki", "bramka22") and g.stan.bramka == "bramka22" and math.abs(g.stan.monety / (1e20 - K.wg.BUTY.but25.cena - K.wg.BUTY.but22.cena - K.wg.NOTATNIKI.notes11.cena - K.wg.BRAMKI.bramka22.cena) - 1) < 1e-13, "stary gracz kupuje nowe rzeczy", g.stan.monety)
	-- sekretne zwierzaki, sprzedaż i zagroda w nowych krainach: zarobek od nowego rekordu, sprzedaż pod sufitem
	g.proby = true
	Stan.ustaw(g, "sila", 1e16)
	for i, x in { { "widmo", "aksolotl", 8 }, { "widmo", "flaming", 12 }, { "smocza", "kapibara", 15 }, { "widmo", "leniwiec", 25 }, { "smocza", "zacmienie", 40 }, { "smocza", "motyl", 60 } } do
		Akcje.wykonaj(g, 1000 * i, "strefa", x[1])
		Akcje.wykonaj(g, 1000 * i + 1, "proba", { wymusPet = { x[2] } })
		local ok, w = Akcje.wykonaj(g, 1000 * i + 60, "strzal", 99)
		spr(ok and w.gol and w.pet.id == x[2] and w.pet.strefa == x[1] and w.pet.dochod == x[3] * g.stan.najlepszy and #L.skrot(w.pet.dochod) <= 7, "sekretny z krainy " .. x[1], w.pet and w.pet.id)
	end
	Stan.dodajZwierzaka(g, "ryu", "ruby", "infinite")
	for _, p in g.stan.zagroda do if p.id == "zacmienie" or p.id == "motyl" then spr(p.dochod == K.wg.PETY[p.id].razy * 9e19 and #L.skrot(p.dochod) <= 7, "najrzadsze sekretne przy najwyższym rekordzie", p.id, p.dochod) end end
	local d = 0
	for _, p in g.stan.zagroda do d += p.dochod end
	spr(math.abs(g.stan.dochod / (2 * (1 + K.ZA_MIEJSCE * 15 / 100) * d) - 1) < 1e-12 and #L.skrot(g.stan.dochod) <= 7, "dochód zagrody z 2X PAWS", g.stan.dochod)
	g.stan.monety = 0
	local ok, w = Akcje.wykonaj(g, 9000, "zagroda", "sprzedaj", g.stan.zagroda[#g.stan.zagroda].uid)
	spr(ok and w.monety == 5.4e21 and g.stan.monety == 5.4e21 and g.stan.najlepszy == 9e19, "sprzedaż najdroższego z nowej krainy", w.monety)
end

---------------------------------------------------------------- zapis w wersji 1 (pasek liczył kopnięcia): nikt nie traci poziomu ani siły
do
	local function przenies(dane) Zapis.MIGRACJE[1](dane) return dane end
	local function stareSila(sila, poziom) return sila * (1 + 0.01 * (poziom - 1)) end -- dodatek z wersji 1
	-- siła i poziomy typowego gracza po 6 min, 30 min, 1, 3, 5, 10, 20 i 40 h (symulacja przed zmianą)
	for _, x in { { 389, 7 }, { 10060, 16 }, { 52160, 23 }, { 863300, 41 }, { 3.813e6, 54 }, { 4.741e7, 77 }, { 1.51e9, 111 }, { 3.058e9, 118 } } do
		local d = przenies({ sila = x[1], poziom = x[2], xp = 3 })
		local g = Stan.wczytaj(d, losowe(1)).stan
		spr(g.poziom >= x[2] and g.xp < g.xpMax and g.sila == x[1], "poziom po przeniesieniu nie spada", x[2], g.poziom)
		spr(W.silaRazem(g) > 0.93 * stareSila(x[1], x[2]) and W.silaRazem(g) < 1.12 * stareSila(x[1], x[2]), "siła po przeniesieniu prawie taka sama", W.silaRazem(g) / stareSila(x[1], x[2]))
	end
	-- wyższy poziom, niż wynika z siły (dużo kopnięć w słabą bramkę): zostaje, a pasek stoi w tej samej części
	local d = przenies({ sila = 200, poziom = 30, xp = 78 }) -- 78 z 155
	spr(d.poziom == 30 and math.abs(d.xp / W.xpMax(30) - 78 / 155) < 0.01, "poziom i część paska zostają", d.poziom, d.xp)
	for _, d in { {}, { poziom = "a", xp = {}, sila = 0 / 0 }, { poziom = 0 / 0, xp = -5 }, { poziom = 1e300, xp = 1e300, sila = 1e300 }, { poziom = math.huge } } do
		local g = Stan.wczytaj(przenies(d), losowe(1)).stan
		spr(g.poziom >= 1 and g.poziom <= K.POZIOM.maks and g.xp >= 0 and g.xp < g.xpMax and g.xp % 1 == 0, "zepsuty stary zapis", g.poziom, g.xp)
	end
	Zapis.MIGRACJE[1](nil)
	-- cała droga przez sklep: stara wersja przerabia się raz, a zapisana na nowo już nie
	local dane = { User_4 = { wersja = 1, dane = { sila = 52160, poziom = 23, xp = 0, monety = 9 } } }
	local z = Zapis.nowy({ id = "M", teraz = function() return 1 end, czekaj = function() end, blad = function() end, sklep = { UpdateAsync = function(_, k, f) local n = f(dane[k]) if n ~= nil then dane[k] = n end return n end } })
	local co, d1 = z:wczytaj(4)
	local g = Stan.wczytaj(d1, losowe(1))
	spr(co == "ok" and g.stan.poziom > 23 and g.stan.monety == 9, "stara wersja ze sklepu", g.stan.poziom)
	rowne(z:zapisz(4, function() return Stan.doZapisu(g) end, true), "ok", "zapis po przeniesieniu") rowne(dane.User_4.wersja, 2, "nowa wersja w sklepie")
	local _, d2 = z:wczytaj(4)
	rowne(tekst(d2), tekst(Stan.doZapisu(g)), "drugi raz już się nie przerabia")
end

---------------------------------------------------------------- DataStore: zamek, awarie, przejęcie
local zegar = 1000000
local sklep = { dane = {}, psuje = 0, wywolan = 0 }
function sklep.UpdateAsync(self, klucz, f)
	self.wywolan += 1
	if self.psuje > 0 then
		self.psuje -= 1
		error("502: awaria")
	end
	local n, uidy = f(self.dane[klucz] and kopia(self.dane[klucz]))
	if n == nil then return nil end
	assert(uidy == nil or type(uidy[1]) == "number")
	self.dane[klucz] = kopia(n)
	return n
end
local function serwer(nazwa) return Zapis.nowy({ sklep = sklep, id = nazwa, teraz = function() return zegar end, czekaj = function(x) zegar += x end, blad = function() end }) end
local A, B = serwer("A"), serwer("B")
local co, d = A:wczytaj(7)
spr(co == "ok" and d == nil and sklep.dane.User_7.sesja.id == "A", "nowy gracz")
rowne(A:zapisz(7, function() return dane end, false), "ok", "autozapis")
local przedB = zegar
co = B:wczytaj(7)
spr(co == "zajete" and zegar - przedB < 60, "drugi serwer nie wchodzi, póki pierwszy trzyma zamek", co)
rowne(B:zapisz(7, function() return { monety = 0 } end, true), "stracona", "obcy serwer nic nie nadpisze")
rowne(A:zapisz(7, function() return dane end, true), "ok", "wyjście")
rowne(sklep.dane.User_7.sesja, nil, "zamek oddany")
co, d = B:wczytaj(7)
spr(co == "ok" and tekst(d) == tekst(dane), "drugi serwer dostaje najnowsze dane")
zegar += Zapis.WAZNA + 1 -- B padł bez oddania zamka
co, d = A:wczytaj(7)
spr(co == "ok" and tekst(d) == tekst(dane), "porzucony zamek wygasa")
rowne(B:zapisz(7, function() return { monety = 0 } end, false), "stracona", "wskrzeszony serwer nie nadpisze")
sklep.psuje = 2
rowne(A:zapisz(7, function() return dane end, false), "ok", "ponowienie po awarii")
sklep.psuje = 99
rowne(A:zapisz(7, function() return dane end, false), "blad", "długa awaria")
sklep.psuje = 99
rowne((serwer("C"):wczytaj(8)), "blad", "awaria odczytu to nie pusty zapis")
sklep.psuje = 0
sklep.dane.User_9 = { wersja = Zapis.WERSJA + 1, dane = {} }
rowne((A:wczytaj(9)), "nowsza", "nowszy zapis zostaje nietknięty")
co = A:wczytaj(10)
A:oddaj(10)
spr(co == "ok" and sklep.dane.User_10.sesja == nil and sklep.dane.User_10.dane == nil, "gracz wyszedł w czasie wczytywania")
co, d = Zapis.nowy({ id = "plik" }):wczytaj(1)
spr(co == "ok" and d == nil, "bez sklepu działa w pamięci")
rowne(next(A.zajety), nil, "kolejka pusta")

---------------------------------------------------------------- to, co widzą inni
local poszlo = {}
local function zdarzenie(nazwa) return { FireAllClients = function(_, x) table.insert(poszlo, { nazwa, "wszyscy", x }) end, FireClient = function(_, kto, x) table.insert(poszlo, { nazwa, kto, x }) end } end
local pub = Publiczne.nowe(zdarzenie("P"), zdarzenie("Z"))
local ala, ola = { UserId = 11, DisplayName = "Ala" }, { UserId = -2, DisplayName = "Ola" }
pub:stan(ala, s, nil) pub:stan(ola, h.stan, nil)
pub:wyslij()
spr(#poszlo == 1 and poszlo[1][3]["11"].nazwa == "Ala" and poszlo[1][3]["-2"].poziom == h.stan.poziom and #poszlo[1][3]["11"].pety == #s.zagroda, "wpisy publiczne")
pub:stan(ala, s, { monety = 5, sila = 3 })
pub:wyslij()
rowne(#poszlo, 1, "same monety nikogo nie obchodzą")
pub:przyjmijPoz(ala, Vector3.new(1, 0, 2), 1, 0.5, 1)
pub:przyjmijPoz(ola, Vector3.new(0 / 0, 0, 2), 1, 0.5) pub:przyjmijPoz(ola, "x", 1) pub:przyjmijPoz(ola, Vector3.new(1e9, 0, 0), 1) pub:przyjmijPoz(ola, Vector3.new(1, 0, 0), 0 / 0)
pub:wyslijPoz({ ala, ola })
spr(#poszlo == 2 and poszlo[2][2] == ola and poszlo[2][3]["11"][4] == 1 and poszlo[2][3]["-2"] == nil, "pozycja idzie do innych, śmieci nie")
pub:przyjmijPoz(ala, Vector3.new(1, 0, 2), 1, 0.5, 1)
pub:wyslijPoz({ ala, ola })
rowne(#poszlo, 2, "kto stoi, ten nie wysyła")
-- na pasach widać się tak samo: układ lobby
h.stan.strefa = "candy"
pub:stan(ola, h.stan, { strefa = "candy" })
pub:przyjmijPoz(ola, Vector3.new(-12, 0, -450), 7, 1, 3)
pub:wyslij()
rowne(poszlo[3][3]["-2"].strefa, "candy", "wpis mówi, na którym pasie jest gracz")
pub:stan(ola, h.stan, { strefa = "candy" }) -- wejście na pas nie gubi pozycji, która już przyszła
pub:wyslijPoz({ ala, ola })
spr(#poszlo == 4 and poszlo[4][2] == ala and poszlo[4][3]["-2"][1].Z == -450 and poszlo[4][3]["-2"][4] == 3 and math.abs(poszlo[4][3]["-2"][2] - 7 % (2 * math.pi)) < 1e-9, "pozycja z pasa idzie do innych")
pub:przyjmijPoz(ola, Vector3.new(-12, 0, -450), 7, 1, 3)
pub:wyslijPoz({ ala, ola })
rowne(#poszlo, 4, "ta sama pozycja z dużym kątem nie idzie drugi raz")
-- koniec ostatniego pasa mieści się w zasięgu pozycji: inaczej kotka gracza stamtąd nikt by nie widział (LobbyDane: Z[1] = −132, KROK = 142, KONIEC = −80, do tego zapas)
pub:przyjmijPoz(ola, Vector3.new(112, 0, -132 - 142 * (#K.STREFY - 1) - 96), 1, 0, 1)
rowne(pub.pozycje[ola][1].X, 112, "pozycja z końca ostatniego pasa przechodzi")
pub:przyjmijPoz(ola, Vector3.new(0, 0, -1800), 1) pub:przyjmijPoz(ola, Vector3.new(0, math.huge, 0), 1) pub:przyjmijPoz(ola, nil) pub:przyjmijPoz(ola, Vector3.new(0, 0, 0), "1")
pub:przyjmijPoz(ola, Vector3.new(0, 0, -300), 1, 0 / 0, math.huge)
pub:wyslijPoz({ ala })
spr(poszlo[5][3]["-2"][1].Z == -300 and poszlo[5][3]["-2"][3] == 0 and poszlo[5][3]["-2"][4] == 0, "śmieci w dodatkach to zera")
-- raz na sekundę idą wszyscy, także ci, którzy stoją (zgubiony pakiet, nowy gracz)
local nowa = { UserId = 33, DisplayName = "Nowa" }
local widzi = {}
local przedP = #poszlo
for _ = 1, 10 do pub:wyslijPoz({ ala, ola, nowa }) end
for i = przedP + 1, #poszlo do if poszlo[i][2] == nowa then for x in poszlo[i][3] do widzi[x] = (widzi[x] or 0) + 1 end end end
spr(widzi["11"] == 1 and widzi["-2"] == 1, "nowy gracz widzi stojących w ciągu sekundy", widzi["11"], widzi["-2"])
pub:wyszedl(ala)
pub:wyslij()
rowne(poszlo[#poszlo][3]["11"], false, "wyjście")
przedP = #poszlo
for _ = 1, 10 do pub:wyslijPoz({ ola, nowa }) end
for i = przedP + 1, #poszlo do spr(poszlo[i][3]["11"] == nil, "kto wyszedł, tego pozycja znika") end

-- muzyka w tle: wybór wraca po ponownym wejściu, a zapis bez tego pola działa jak dotąd
do
	local czas = 0
	local function a(g, ...) czas += 100 return Akcje.wykonaj(g, czas, ...) end
	local function kopia(g) return Stan.wczytaj(Stan.doZapisu(g), losowe(3)) end
	local g = Stan.wczytaj(nil, losowe(1))
	spr(g.stan.muzyka == true and Stan.doZapisu(g).bezMuzyki == nil, "nowy gracz słyszy muzykę, a zapis nie rośnie")
	rowne(Stan.wczytaj({ monety = 5, gole = 3 }, losowe(1)).stan.muzyka, true, "zapis sprzed muzyki")
	local ok, w = a(g, "muzyka", false)
	spr(ok and w.muzyka == false and g.stan.muzyka == false and g.zmiany.muzyka, "gracz wyłączył")
	rowne(Stan.doZapisu(g).bezMuzyki, true, "wyłączona idzie do zapisu") rowne(kopia(g).stan.muzyka, false, "po ponownym wejściu dalej wyłączona") rowne(kopia(kopia(g)).stan.muzyka, false, "i po następnym")
	Stan.zmienione(g)
	spr(a(g, "muzyka", false) and g.zmiany.muzyka == nil, "ten sam wybór niczego nie wysyła")
	for _, x in { 0, 1, "false", "true", "", {}, 0 / 0 } do
		local ok2, w2 = a(g, "muzyka", x)
		spr(ok2 == false and w2 == "Bad request" and g.stan.muzyka == false, "zły typ", x, w2)
	end
	spr(a(g, "muzyka") == false and g.stan.muzyka == false, "bez wartości nic się nie zmienia")
	g.proby = true
	spr(a(g, "proba", { reset = true }) and g.stan.muzyka == false, "reset w panelu admina nie włącza muzyki")
	spr(a(g, "muzyka", true) and kopia(g).stan.muzyka == true and Stan.doZapisu(g).bezMuzyki == nil, "włączona znika z zapisu")
	for _, x in { false, 0, 1, "true", {} } do rowne(Stan.wczytaj({ bezMuzyki = x }, losowe(1)).stan.muzyka, true, "zepsute pole to muzyka włączona") end
	czas += 100
	local ile = 0
	for i = 1, 200 do if Akcje.wykonaj(g, czas, "muzyka", i % 2 == 0) then ile += 1 end end
	spr(ile >= 5 and ile <= 10, "ten sam limit co przy innych poleceniach", ile)
	local szer = nil
	local pub2 = Publiczne.nowe({ FireClient = function() end, FireAllClients = function(_, x) szer = x end }, nil)
	pub2:stan({ UserId = 44, DisplayName = "Ewa" }, g.stan, nil)
	pub2:wyslij()
	spr(szer ~= nil and szer["44"].muzyka == nil, "inni gracze tego nie widzą")
	szer = nil
	pub2:stan({ UserId = 44, DisplayName = "Ewa" }, g.stan, { muzyka = true })
	pub2:wyslij()
	spr(szer == nil, "zmiana muzyki nie idzie do innych")
end

-- NAJPIERW BIEG: strzał bez nabitego szczęścia nie przechodzi, niczego nie zużywa i nie zeruje biegu (Paweł 29.12.2026: samo E w kółko dawało zwierzaki)
do
	K.STRZAL.minimum = MINIMUM
	spr(MINIMUM > 0.05 and MINIMUM < K.SAMOUCZEK.szczescie, "próg jest, ale niżej niż to, o co prosi Two", MINIMUM)
	local ZA_MALO = "Run with the ball first"
	for _, x in K.STREFY do
		local g = Stan.nowy(losowe(9)) g.proby = true
		local t = 1e6
		local function a(...) return Akcje.wykonaj(g, t, ...) end
		a("proba", { sila = 1e18 })
		spr(a("strefa", x.id), "wejście " .. x.id)
		local prog, gole = 1 + MINIMUM * (x.maks - 1), g.stan.gole
		for _ = 1, 20 do -- stoi i klika
			t += 5
			local ok, w = a("strzal", 1)
			spr(ok == false and w == ZA_MALO, "stoi i klika " .. x.id, ok, w)
		end
		for _, zle2 in { 0 / 0, -5, 0, prog - 0.01 * (x.maks - 1) } do local ok = a("strzal", zle2) spr(ok == false, "za mało albo śmieci " .. x.id, zle2) end
		rowne(g.stan.gole, gole, "bez gola " .. x.id) rowne(#g.stan.zagroda + #g.stan.plecak, 0, "bez zwierzaka " .. x.id)
		local ok, w = a("strzal", prog)
		spr(ok and w.gol, "równo na progu już wolno " .. x.id, w)
		-- zaraz po strzale sam klient nie przeskoczy progu: serwer liczy, ile mógł przebiec
		t += K.STRZAL.odstep + 0.01
		ok, w = a("strzal", x.maks)
		local czas = W.ladowanie and x.droga * MINIMUM / (K.GRACZ.szybkosc * 1.1) or 0
		if czas > K.STRZAL.odstep + 1 then spr(ok == false and w == ZA_MALO, "kłamiący klient " .. x.id, ok, w) end
	end
	K.STRZAL.minimum = 0
end

-- POWTÓRKI: ten sam strzał z notatnika jeszcze raz to +1 do niego
do
	local P = K.POWTORKI
	local function gracz(id, ile) local g = Stan.nowy(losowe(4)) g.stan.skille[id], g.stan.skill = ile, id return g.stan end
	for _, k in K.SKILLE do
		local bez = k.zawsze or k.premium or k.gole
		local ps, pm = W.strzal(gracz(k.id, 1), k.id)
		for ile = 1, P.maks + 5 do
			local st = gracz(k.id, ile)
			local plus = if bez then 0 else math.min(P.maks, ile - 1)
			rowne(W.plus(st, k.id), plus, "ile plusów " .. k.id)
			local s, m = W.strzal(st, k.id)
			spr(s >= ps and m >= pm and m % 1 == 0 and #tostring(s) <= 5 and #L.skrot(m) <= 7, "rośnie i mieści się " .. k.id, ile, s, m)
			if plus > 0 then spr(math.abs(s / (k.szczescie * (1 + P.szczescie * plus)) - 1) < 0.02 and math.abs(m / (k.sila * (1 + P.sila * plus)) - 1) < 0.02, "tyle, ile w katalogu " .. k.id, s, m) elseif not bez then spr(s == k.szczescie and m == k.sila, "pierwszy bez zmian " .. k.id) end
			ps, pm = s, m
		end
	end
	rowne(W.plus({ skille = {} }, "klebek"), 0, "nie ma strzału, nie ma plusów") rowne(W.plus(gracz("klebek", 0 / 0), "nie ma takiego"), 0, "obcy strzał")
	-- prawdziwy notatnik: numer plusa wraca w wyniku i rośnie z każdą powtórką
	local g = Stan.nowy(losowe(31)) g.proby = true
	local t, ma, bylo = 1e6, {}, 0
	for _ = 1, 60 do
		t += 100
		Akcje.wykonaj(g, t, "proba", { notatnik = K.NOTATNIKI[1].id })
		local ok, w = Akcje.wykonaj(g, t + 1, "otworzNotatnik", 1)
		ma[w.skill] = (ma[w.skill] or 0) + 1
		spr(ok and w.nowy == (ma[w.skill] == 1) and w.plus == math.min(P.maks, ma[w.skill] - 1) and (w.nowy or w.rekord == nil), "plus w wyniku", w)
		bylo = math.max(bylo, w.plus)
	end
	rowne(bylo, P.maks, "dochodzi do końca") local h = Stan.wczytaj(Stan.doZapisu(g), losowe(1)) for id, n in ma do rowne(W.plus(h.stan, id), math.min(P.maks, n - 1), "plusy w zapisie " .. id) end
end

-- ŁĄCZENIE: dwa takie same dają jednego lepszego, a wynik jest zawsze wart co najmniej tyle co oba razem
do
	for _, x in K.PETY do for _, w in K.WARIANTY do for _, r in K.ROZMIARY do
		local n = W.polaczony({ id = x.id, wariant = w.id, rozmiar = r.id })
		if w.id == "stellar" and r.id == "ultimate" then rowne(n, nil, "wyżej już się nie da") continue end
		local stary, nowy2 = W.dochod(x.id, w.id, r.id), W.dochod(x.id, n.wariant, n.rozmiar)
		spr(nowy2 >= 2 * stary, "łączenie się opłaca", x.id, w.id, r.id, stary, nowy2)
	end end end
	for _, l in { K.SEKRETNE, K.BOHATEROWIE, { K.KLUB } } do for _, x in l do rowne(W.polaczony({ id = x.id, wariant = "zwykly", rozmiar = x.rozmiar }), nil, "tego się nie łączy: " .. x.id) end end
	local function gracz(...) -- { id, wariant, rozmiar } po kolei
		local g = Stan.nowy(losowe(7))
		for _, p in { ... } do Stan.dodajZwierzaka(g, p[1], p[2] or "zwykly", p[3] or "normal") end
		return g
	end
	local czas = 1e6
	local function b(g, ...) czas += 100 return Akcje.wykonaj(g, czas, "zagroda", "polacz", ...) end
	local g = gracz({ "krolik" }, { "krolik" }, { "krolik", "zwykly", "small" }, { "kaczka" }, { "krolik", "gold" }, { "lis" }, { "krolik" })
	local s = g.stan
	rowne((W.pary(s)), 1, "trzy takie same to jedna para")
	local _, kto = W.pary(s)
	spr(kto[s.zagroda[1].uid] and kto[s.zagroda[2].uid] and kto[s.plecak[2].uid] and not kto[s.zagroda[3].uid] and not kto[s.zagroda[4].uid] and not kto[s.zagroda[5].uid], "kto ma parę")
	for _, x in { "1", {}, 0 / 0, math.huge, true, false } do
		local ok, w = b(g, x)
		spr(ok == false and w == "Bad request" and #s.zagroda + #s.plecak == 7, "zły numer", x, w)
	end
	local ok, w = b(g, 9999) spr(ok == false and w == "Not owned", "cudzy", w)
	ok, w = b(g, s.zagroda[4].uid) spr(ok == false and w == "You need two of the same pet", "bez pary", w)
	local przed, u = s.dochod, s.zagroda[1].uid
	ok, w = b(g, u)
	spr(ok and w.ile == 1 and w.pet.wariant == "gold" and w.pet.rozmiar == "normal" and w.pet.id == "krolik" and #s.zagroda == 5 and #s.plecak == 1 and Stan.gdzie(g, u) == nil, "jedna para", ok, w)
	spr(s.dochod >= przed and w.dochod == s.dochod and Stan.gdzie(g, w.pet.uid) == "zagroda", "zagroda zarabia więcej, nowy w niej stoi", przed, s.dochod)
	ok, w = b(g)
	spr(ok and w.ile == 1 and w.pet.wariant == "rainbow" and (W.pary(s)) == 0, "dwa złote dają tęczowego", w)
	spr(s.najlepszy == math.max(W.dochod("krolik", "rainbow"), W.dochod("lis")), "rekord", s.najlepszy)
	ok, w = b(g) spr(ok == false and w == "You need two of the same pet", "nie ma już czego łączyć", w)
	-- osiem takich samych: 4 + 2 + 1 połączeń, zostaje jeden
	local l = {} for i = 1, 8 do l[i] = { "krolik" } end
	g = gracz(table.unpack(l)) ok, w = b(g)
	spr(ok and w.ile == 7 and w.pet.wariant == "diamond" and #g.stan.zagroda == 1 and #g.stan.plecak == 0, "łańcuch", w)
	g = gracz({ "krolik", "ruby" }, { "krolik", "ruby" }) ok, w = b(g)
	spr(ok and w.pet.wariant == "amethyst" and w.pet.rozmiar == "normal", "dwa rubinowe dają ametystowego", w)
	g = gracz({ "krolik", "stellar" }, { "krolik", "stellar" }) ok, w = b(g)
	spr(ok and w.pet.wariant == "stellar" and w.pet.rozmiar == "big", "dwa z ostatniego materiału rosną", w)
	-- bohater, klubowy i sekretny zostają, a po zapisie i wczytaniu wszystko jest takie samo
	g = gracz({ "dwojka" }, { "kapitan" }, { K.SEKRETNE[1].id }, { K.SEKRETNE[1].id }, { "krolik" }, { "krolik" })
	ok, w = b(g) spr(ok and w.ile == 1 and #g.stan.zagroda + #g.stan.plecak == 5, "tylko zwykłe się łączą", w)
	local h = Stan.wczytaj(kopia(Stan.doZapisu(g)), losowe(1))
	spr(h.stan.dochod == g.stan.dochod and #h.stan.zagroda == #g.stan.zagroda, "po zapisie to samo", h.stan.dochod, g.stan.dochod)
	-- losowe zagrody: łączenie nigdy nie zmniejsza zarobku i nie zostawia par
	local los = losowe(11)
	for _ = 1, 300 do
		g = Stan.nowy(losowe(3))
		for _ = 1, 40 do Stan.dodajZwierzaka(g, K.PETY[1 + math.floor(los:NextNumber() * 3)].id, K.WARIANTY[1 + math.floor(los:NextNumber() * 3)].id, K.ROZMIARY[1 + math.floor(los:NextNumber() * 3)].id) end
		Stan.najlepsze(g)
		local bylo, ilu = g.stan.dochod, #g.stan.zagroda + #g.stan.plecak
		local ok2, w2 = b(g)
		spr(ok2 and g.stan.dochod >= bylo and (W.pary(g.stan)) == 0 and #g.stan.zagroda + #g.stan.plecak == ilu - w2.ile and #g.stan.zagroda == math.min(g.stan.miejsca, ilu - w2.ile), "losowa zagroda", bylo, g.stan.dochod)
	end
end

koniec()
