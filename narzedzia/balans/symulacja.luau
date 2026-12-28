-- Gra za rozsądnego gracza wieloma ziarnami i liczy, kiedy co osiąga. Używa prawdziwych akcji serwera (Akcje.luau), więc przy okazji
-- sprawdza, czy serwer nie przycina uczciwemu graczowi szczęścia.
local K, W = require(RS.Crycket.Katalog), require(RS.Crycket.Wzory)
local Stan, Akcje = require(SERWER.Stan), require(SERWER.Akcje)
-- "tempo": kiedy co wypada w jednej grze; "style": porównanie stylów gry; "proby": ile daje trafianie w próby przy bramce; "sekretne": dokąd niesie strzał SECRET z pierwszego notatnika;
-- "bohaterowie": o ile szybciej idzie gra z bohaterami filmu (K.BOHATEROWIE) niż bez nich, przy różnym `razy` Lady Eight
local TYLKO, LICZBY = "tempo", {}
local RULETKA, BEZ_BOHATEROW, DAMA = false, false, nil
for _, a in ARG do
	if tonumber(a) then table.insert(LICZBY, tonumber(a))
	elseif a == "ruletka" then RULETKA = true -- gdziekolwiek: w ostatnich krainach gracz jej używa
	elseif a == "bez" then BEZ_BOHATEROW = true -- gdziekolwiek: gra bez bohaterów
	elseif a:match("^dama=") then DAMA = tonumber(a:match("^dama=(.+)$")) -- w trybie „bohaterowie” tylko ten jeden wariant zamiast wszystkich
	else TYLKO = a end
end
local ILE = assert(({ tempo = { 40, 160 }, style = { 15, 12 }, proby = { 12, 30 }, sekretne = { 12, 160 }, bohaterowie = { 240, 10 } })[TYLKO], "tryb: tempo, style, proby, sekretne albo bohaterowie") -- ile gier i godzin mieści się w minucie
local BOHATEROWIE = table.clone(K.BOHATEROWIE)
if BEZ_BOHATEROW then table.clear(K.BOHATEROWIE) end
local ZIARNA, GODZIN = LICZBY[1] or ILE[1], LICZBY[2] or ILE[2]

---------------------------------------------------------------- założenia o graczu
local STRZAL, KAPSULA, POWROT = 9, 10, 2 -- sekundy: animacja strzału, kapsuła (z podglad_kapsuly.py --test sceny: 9–12 s, w nich rzut bramkarza), ustawienie się do nowego biegu
local PLAC_DO = { trawa = 96, pustynia = 238, candy = 380, ocean = 522, wulkan = 664, kosmos = 806, lodowiec = 948, miasto = 1090, olimp = 1232, widmo = 1374, smocza = 1516 } -- studów pieszo z placu (sklepy, trening, zagroda) na środek pasa; z LobbyDane.Z
local HOME = 2 -- sekundy: powrót na plac przyciskiem HOME, z każdego pasa tak samo
local SKLEP, KARTA = 6, 3 -- sekundy: dojście do sklepu już na placu, jeden zakup
local POCZATEK = 20 -- rozglądanie się po wejściu do gry
local NOTES = 7 -- otwarcie notatnika
local ZAPAS = 5 -- tyle zwierzaków trzyma w plecaku na nowe miejsca, słabsze sprzedaje
-- ile razy na sekundę biegu obrońca wykopuje piłkę, zależnie od szybkości (1 = bez butów); średnia trzech rodzajów gracza z narzedzia/obroncy_test
local SZYBKOSCI = { 1, 1.10, 1.21, 1.33, 1.47, 1.54, 1.62, 1.80, 2.00, 2.30 }
local RYZYKO = {
	trawa = { 0.020, 0.003, 0.001, 0, 0, 0, 0, 0, 0, 0 },
	pustynia = { 0.028, 0.028, 0.017, 0.015, 0.004, 0.001, 0, 0, 0, 0 },
	candy = { 0.062, 0.062, 0.062, 0.045, 0.031, 0.025, 0.017, 0.011, 0.006, 0.001 },
	ocean = { 0.070, 0.065, 0.060, 0.045, 0.030, 0.026, 0.022, 0.017, 0.010, 0.008 },
	wulkan = { 0.075, 0.070, 0.065, 0.050, 0.038, 0.032, 0.026, 0.018, 0.012, 0.010 },
	kosmos = { 0.075, 0.070, 0.065, 0.050, 0.035, 0.030, 0.025, 0.021, 0.019, 0.010 },
	-- lodowiec, miasto, olimp: pomiar z 26.12.2026 bez ruletki (kto jej używa, traci piłkę 2–3 razy rzadziej: „tempo … ruletka”). Ostatnia liczba jest z szybkości SZYBKOSC_KONIEC; przy małych szybkościach wpisane maksimum
	lodowiec = { 0.061, 0.061, 0.061, 0.061, 0.061, 0.059, 0.050, 0.037, 0.033, 0.027 },
	miasto = { 0.058, 0.058, 0.058, 0.058, 0.058, 0.058, 0.056, 0.040, 0.036, 0.024 },
	olimp = { 0.060, 0.060, 0.060, 0.060, 0.060, 0.060, 0.060, 0.046, 0.038, 0.026 },
	-- widmo, smocza: pomiar z 26.12.2026 z podwójnym wślizgiem (Obroncy.luau, pole `para`)
	widmo = { 0.064, 0.064, 0.064, 0.064, 0.064, 0.064, 0.064, 0.055, 0.045, 0.030 },
	smocza = { 0.067, 0.067, 0.067, 0.067, 0.067, 0.067, 0.067, 0.059, 0.049, 0.034 },
}
local SZYBKOSC_KONIEC = { lodowiec = 2.16, miasto = 2.16, olimp = 2.16, widmo = 2.16, smocza = 2.16 } -- szybkość ostatniego pomiaru tam, gdzie jest inna niż w SZYBKOSCI
local Z_RULETKA = { lodowiec = 0.33, miasto = 0.42, olimp = 0.46, widmo = 0.41, smocza = 0.46 } -- ile strat zostaje temu, kto używa ruletki: z biegów bez straty 61→85%, 57→79%, 52→74%, 46→73%, 42→67%
local function ryzyko(strefa, r)
	local l = RYZYKO[strefa]
	local razy = if RULETKA then Z_RULETKA[strefa] or 1 else 1
	for i = 2, #l do
		local do_ = if i == #l then SZYBKOSC_KONIEC[strefa] or SZYBKOSCI[i] else SZYBKOSCI[i]
		if r <= do_ then return razy * (l[i - 1] + (l[i] - l[i - 1]) * (r - SZYBKOSCI[i - 1]) / (do_ - SZYBKOSCI[i - 1])) end
	end
	return razy * l[#l]
end
local POTKNIECIE = { trawa = 1.15, pustynia = 1.15, candy = 1.15, ocean = 1.2, wulkan = 1.25, kosmos = 1.3, lodowiec = 1.3, miasto = 1.3, olimp = 1.3, widmo = 1.3, smocza = 1.3 } -- wybicia i omijanie wydłużają bieg

local function godzina(t) return if t < 5400 then string.format("%.1f min", t / 60) else string.format("%.1f h", t / 3600) end
local function mediana(l, q)
	if #l == 0 then return nil end
	table.sort(l)
	return l[math.clamp(math.ceil(#l * (q or 0.5)), 1, #l)]
end

-- styl: { trening = jaka część czasu to trening (gdy siła jest potrzebna), ulamek = przy jakiej części szczęścia strzela, buty, zagroda = czy kupuje, strefa = najdalsza,
--         proby = jaką część prób przy bramce trafia (nil: nie klika), dar = { notatnik, skill }: tyle szczęścia ma w pierwszym takim notatniku }
local function gra(ziarno, styl, koniec)
	local los = losowe(ziarno)
	local g = Stan.nowy(los)
	local s = g.stan
	local t = 0
	local kiedy, zakupy, wykres, nowosci = {}, {}, {}, {} -- nowosci: chwile, w których stało się coś pierwszy raz: nowe buty, bramka, miejsce, pokonany bramkarz, lepszy skill, nowy gatunek, pierwszy MYTHIC w krainie
	local treningu, biegu, przyciete, zarobione, wStrefie = 0, 0, 0, 0, nil
	local nastWykres = 60
	local przyBramce = {} -- [bramka] = { siła z treningu, poziom } w chwili zakupu
	local gole, zwykle = {}, {} -- zwykle[kraina][skill]: ile goli z tym skillem i w ilu wypadł common tej krainy
	-- za ile minut dochodu jest najtańsza rzecz, która coś daje (notatnik: gdy ma choć 3% na lepszy skill)
	local function najblizej()
		local naj = math.huge
		for _, x in K.BUTY do if not s.buty[x.id] then naj = math.min(naj, x.cena) end end
		for _, x in K.BRAMKI do if not s.bramki[x.id] then naj = math.min(naj, x.cena) end end
		for _, n in K.NOTATNIKI do
			local suma, dobre = 0, 0
			for id, w in n.szanse do
				suma += w
				if K.wg.SKILLE[id].nr > K.wg.SKILLE[s.skill].nr then dobre += w end
			end
			if dobre / suma >= 0.03 then naj = math.min(naj, n.cena) end
		end
		naj = math.min(naj, W.cenaMiejsca(s.miejsca) or naj)
		return naj / math.max(s.dochod, 0.1) / 60
	end
	local function mija(dt)
		t += dt
		zarobione += s.dochod * dt
		Stan.plyn(g, dt)
		while t >= nastWykres do
			table.insert(wykres, { t = nastWykres, sila = W.silaRazem(s), poziom = s.poziom, dochod = s.dochod, zarobione = zarobione, czeka = najblizej(), strefa = wStrefie or "-", monety = s.monety, skill = s.skill, bramka = s.bramka, but = s.but })
			nastWykres += 60
		end
	end
	local function raz(co)
		if kiedy[co] then return end
		kiedy[co] = t
		table.insert(nowosci, t)
	end
	local function akcja(...)
		table.clear(g.tempo) -- symulacja skacze w czasie, tempo sprawdzają testy
		return Akcje.wykonaj(g, t, ...)
	end
	local function idz(strefa) -- nil: na plac
		if strefa == wStrefie then return end
		mija(if strefa then math.abs(PLAC_DO[strefa] - (PLAC_DO[wStrefie] or 0)) / W.szybkosc(s) else HOME)
		wStrefie = strefa
		akcja("strefa", strefa)
	end
	local trafSuma = 0
	local function trenuj(sek) -- tylko na placu
		idz(nil)
		local n = math.max(1, math.floor(sek / K.TRENING.odstep))
		local co = K.TRENING.proba.co
		local za = co[1] -- kopnięcia do następnej próby
		for _ = 1, n do
			if styl.proby then
				if za <= 0 then
					trafSuma += styl.proby
					if trafSuma >= 1 then
						trafSuma -= 1
						assert(akcja("traf"), "serwer odmówił uczciwemu trafieniu")
					end
					za = co[1] + math.floor(los:NextNumber() * (co[2] - co[1] + 1))
				end
				za -= 1
			end
			mija(K.TRENING.odstep)
			table.clear(g.tempo)
			Akcje.kop(g, t)
		end
		treningu += n * K.TRENING.odstep
	end
	local function najdalsza()
		local w
		for _, x in K.STREFY do
			if W.silaRazem(s) >= x.sila and not (styl.strefa and x.nr > K.wg.STREFY[styl.strefa].nr) then w = x end
		end
		return w
	end
	local function bieg()
		local x = najdalsza()
		if not x then return trenuj(20) end
		local od = t
		idz(x.id)
		local v = W.szybkosc(s)
		local ulamek = styl.ulamek or 1
		while true do
			local pelny = x.droga * ulamek / W.ladowanie(v) * POTKNIECIE[x.id]
			if los:NextNumber() < 1 - math.exp(-ryzyko(x.id, v / K.GRACZ.szybkosc) * pelny) then
				mija(pelny * (0.3 + 0.7 * los:NextNumber()) + 1.5) -- wykopana: od początku strefy
			else
				mija(pelny)
				break
			end
		end
		local chce = W.nabite(x, x.droga * ulamek)
		mija(1)
		local _, w = akcja("strzal", chce)
		if w.nabite < chce - 1e-6 then przyciete += 1 end
		mija(STRZAL + POWROT)
		if w.gol then
			mija(KAPSULA)
			raz("gol " .. x.id)
			raz(w.pet.id)
			local klasa = if K.wg.PETY[w.pet.id].bohater then 0 else W.klasa(w.pet.id, w.pet.wariant, w.pet.rozmiar) -- bohater jest pewny, więc to nie traf
			if klasa >= 6 then raz("MYTHIC " .. x.id) end
			if klasa >= 7 then kiedy.DIVINE = kiedy.DIVINE or t end
			if klasa == 8 then kiedy.SECRET = kiedy.SECRET or t end
			for _, d in { w.pet.wariant, w.pet.rozmiar } do kiedy[d] = kiedy[d] or t end
			gole[x.id] = (gole[x.id] or 0) + 1
			zwykle[x.id] = zwykle[x.id] or {}
			local ile = zwykle[x.id][s.skill] or { gole = 0, common = 0 }
			zwykle[x.id][s.skill] = ile
			ile.gole += 1
			if K.wg.PETY[w.pet.id].klasa == 1 then ile.common += 1 end
			if #s.plecak > 0 then
				akcja("zagroda", "najlepsze") -- plecak jest potem od najlepszego
				local n = #s.plecak
				while #s.plecak > ZAPAS and n > 0 do -- bohatera serwer nie sprzeda, więc zostaje
					if W.naSprzedaz(s.plecak[n].id) then assert(akcja("zagroda", "sprzedaj", s.plecak[n].uid)) end
					n -= 1
				end
			end
		end
		biegu += t - od
	end
	-- najtańsze ulepszenie; notatnik kosztuje cenę i czas otwierania, podzielone przez szansę na lepszy skill
	local otwarte = 0 -- w tej wizycie w sklepie
	local function cel()
		local lepszy, cena
		local function kandydat(sklep, x, c)
			if not cena or c < cena then lepszy, cena = { sklep, x }, c end
		end
		local function drabina(lista, sklep, moc, teraz)
			local wybor
			for _, x in lista do
				if x[moc] > teraz and (not wybor or x.cena <= s.monety) then wybor = x end -- najlepsze z tych, na które go stać, inaczej następne
			end
			if wybor then kandydat(sklep, wybor, wybor.cena) end
		end
		drabina(K.BRAMKI, "bramki", "nr", K.wg.BRAMKI[s.bramka].nr)
		if styl.buty ~= false then drabina(K.BUTY, "buty", "nr", if s.but then K.wg.BUTY[s.but].nr else 0) end
		local miejsce = W.cenaMiejsca(s.miejsca)
		if miejsce and styl.zagroda ~= false and #s.zagroda >= s.miejsca then kandydat("zagroda", { id = "miejsce " .. s.miejsca + 1, cena = miejsce }, miejsce) end
		local mam = K.wg.SKILLE[s.skill].nr
		for _, n in K.NOTATNIKI do
			local suma, dobre = 0, 0
			for id, w in n.szanse do
				suma += w
				if K.wg.SKILLE[id].nr > mam then dobre += w end
			end
			if dobre > 0 and otwarte < 4 then kandydat("notatniki", n, (n.cena + (NOTES + KARTA) * s.dochod) * suma / dobre) end
		end
		return lepszy
	end
	local function kupuj()
		local bylem = false
		otwarte = 0
		while true do
			local c = cel()
			if not c or c[2].cena > s.monety then return end
			if not bylem then
				idz(nil)
				mija(SKLEP)
			end
			bylem = true
			mija(KARTA)
			local ok, w
			if c[1] == "zagroda" then ok, w = akcja("zagroda", "powieksz") else ok, w = akcja("kup", c[1], c[2].id) end
			assert(ok, w)
			if c[1] == "bramki" then przyBramce[c[2].id] = { s.sila, s.poziom } end
			if c[1] == "notatniki" then kiedy[c[2].id] = kiedy[c[2].id] or t else raz(c[2].id) end -- notatnik kupuje się wiele razy: nowością jest dopiero skill
			kiedy[c[1]] = kiedy[c[1]] or t
			table.insert(zakupy, { t = t, id = c[2].id, notes = c[1] == "notatniki" })
			if c[1] == "notatniki" then
				otwarte += 1
				mija(NOTES)
				if styl.dar and styl.dar[1] == c[2].id and not kiedy.dar then
					g.wymusSkill, kiedy.dar = styl.dar[2], t
				end
				local _, wynik = akcja("otworzNotatnik", 1)
				kiedy["skill " .. wynik.skill] = kiedy["skill " .. wynik.skill] or t
				if K.wg.SKILLE[wynik.skill].nr > K.wg.SKILLE[s.skill].nr then
					raz("założony " .. wynik.skill)
					akcja("zaloz", "skille", wynik.skill)
				end
			end
		end
	end

	mija(POCZATEK)
	while t < koniec do
		kupuj()
		local x = najdalsza()
		local ostatnia = x and x.nr == #K.STREFY or (x and styl.strefa == x.id)
		if not x then
			trenuj(math.min(30, math.ceil((K.STREFY[1].sila - W.silaRazem(s)) / W.zaKopniecie(s)) * K.TRENING.odstep))
		elseif #s.zagroda < 3 and styl.trening < 1 then
			bieg()
		elseif not ostatnia and treningu < styl.trening * (treningu + biegu) then
			trenuj(if x.nr == 1 then 40 else 120) -- im dalej na pas, tym rzadziej się wraca
		else
			if styl.trening >= 1 and kiedy["gol trawa"] then trenuj(40) else bieg() end
		end
	end
	return { kiedy = kiedy, zakupy = zakupy, wykres = wykres, przyciete = przyciete, stan = s, nowosci = nowosci, przyBramce = przyBramce, gole = gole, zwykle = zwykle }
end

local function wiele(styl, koniec, ziarna)
	local w = {}
	for z = 1, ziarna or ZIARNA do w[z] = gra(z * 7919, styl, koniec) end
	return w
end
local function kiedy(gry, co, q) -- mediana z tych, którym się udało, i ilu
	local l = {}
	for _, r in gry do if r.kiedy[co] then table.insert(l, r.kiedy[co]) end end
	return mediana(l, q), #l
end

---------------------------------------------------------------- próby przy bramce: ile szybciej dochodzi do stref ten, kto trafia
if TYLKO == "proby" then
	print(string.format("PRÓBY PRZY BRAMCE: %d gier po %d h (mediany)\n%-30s %-12s %-12s %-12s %-12s %-12s siła po 10 min / 30 min / 1 h / 2 h", ZIARNA, GODZIN, "", "gol pustynia", "gol candy", "gol ocean", "gol wulkan", "gol kosmos"))
	for _, tr in { 0.4, 0.6 } do
		local baza
		for _, x in { { "nie klika", nil }, { "trafia co drugą", 0.5 }, { "trafia zawsze", 1 } } do
			local r = wiele({ trening = tr, proby = x[2] }, GODZIN * 3600)
			local w, czasy = {}, {}
			for i, co in { "gol pustynia", "gol candy", "gol ocean", "gol wulkan", "gol kosmos" } do
				czasy[i] = kiedy(r, co)
				w[i] = string.format("%-12s", if czasy[i] then godzina(czasy[i]) else "nikt")
			end
			baza = baza or czasy
			local sily = {}
			for _, m in { 10, 30, 60, 120 } do
				local l = {}
				for i, q in r do l[i] = q.wykres[m].sila end
				table.insert(sily, require(RS.Crycket.Liczby).skrot(mediana(l)))
			end
			local skrocone = {}
			for i = 1, 5 do table.insert(skrocone, if czasy[i] and baza[i] then string.format("%.0f%%", (1 - czasy[i] / baza[i]) * 100) else "?") end
			print(string.format("trening %2.0f%%, %-17s %s %s   krócej o %s", tr * 100, x[1], table.concat(w, " "), table.concat(sily, " / "), table.concat(skrocone, " / ")))
		end
	end
	return
end

---------------------------------------------------------------- strzał SECRET z pierwszego notatnika: kiedy gol w dalszych krainach i ile krain gracz przeskoczył (strzelił dalej, a tam nigdy)
if TYLKO == "sekretne" then
	print(string.format("STRZAŁ SECRET Z PIERWSZEGO NOTATNIKA: %d gier po %d h (mediany)", ZIARNA, GODZIN))
	local dalekie = {}
	for _, x in K.STREFY do if x.nr >= 6 then table.insert(dalekie, x) end end
	for _, dar in { {}, { "notes7", "otchlan" }, { "notes8", "lotos" }, { "notes9", "geneza" }, { "notes10", "sen" }, { "notes11", "final" } } do
		if not dar[1] or K.wg.NOTATNIKI[dar[1]] then
			local r = wiele({ trening = 0.4, dar = if dar[1] then dar else nil }, GODZIN * 3600)
			local w, pominiete = {}, 0
			for i, x in dalekie do
				local m = kiedy(r, "gol " .. x.id)
				w[i] = string.format("%-17s", x.id .. " " .. if m then godzina(m) else "nikt")
			end
			for _, q in r do
				local dalej = false
				for i = #K.STREFY, 1, -1 do
					local jest = q.kiedy["gol " .. K.STREFY[i].id] ~= nil
					if dalej and not jest then pominiete += 1 end
					dalej = dalej or jest
				end
			end
			local d = kiedy(r, "dar")
			print(string.format("%-8s %-9s %s pominiętych krain na gracza: %.1f", dar[2] or "żaden", if d then godzina(d) else "", table.concat(w, " "), pominiete / ZIARNA))
		end
	end
	return
end

---------------------------------------------------------------- bohaterowie filmu: te same ziarna bez nich i z nimi
if TYLKO == "bohaterowie" then
	local skrot = require(RS.Crycket.Liczby).skrot
	local MINUTY = { 3, 5, 10, 20, 30, 60, 120, 240 }
	print(string.format("BOHATEROWIE: %d gier po %d h; typowy czas (średnia geometryczna) i o ile procent krócej niż bez bohaterów; „–”: nie wszystkie gry tam doszły", ZIARNA, GODZIN))
	local baza
	local function wariant(nazwa, ilu, dama)
		table.clear(K.BOHATEROWIE)
		for i = 1, ilu do K.BOHATEROWIE[i] = BOHATEROWIE[i] end
		if dama then K.wg.PETY.dama.razy = dama end
		local r = wiele({ trening = 0.4 }, GODZIN * 3600)
		local ten, w = {}, {}
		local function typowo(co)
			local suma, ile = 0, 0
			for _, q in r do if q.kiedy[co] then suma += math.log(q.kiedy[co]) ile += 1 end end
			return if ile == #r then math.exp(suma / ile) else nil
		end
		for i, x in K.STREFY do ten[i] = typowo("gol " .. x.id) end
		for i, x in K.STREFY do
			local a, b = ten[i], baza and baza[i]
			if a then table.insert(w, x.id .. " " .. godzina(a) .. (if b then string.format(" (%.0f%%)", (1 - a / b) * 100) else "")) else table.insert(w, x.id .. " –") end
		end
		baza = baza or ten
		print("\n" .. nazwa)
		for _, x in BOHATEROWIE do local t = typowo(x.id) if t then print("  " .. x.nazwa .. ": " .. godzina(t)) end end
		print("  pierwszy gol: " .. table.concat(w, ", "))
		local d = {}
		for _, m in MINUTY do
			if m <= GODZIN * 60 then
				local l = {}
				for i, q in r do l[i] = q.wykres[m].zarobione end
				table.insert(d, m .. " min " .. skrot(math.floor(mediana(l))))
			end
		end
		print("  zarobione do minuty: " .. table.concat(d, ", "))
	end
	local DAMA_K = K.wg.PETY.dama.razy
	wariant("bez bohaterów", 0)
	if DAMA then
		wariant("Two i Lady Eight x" .. DAMA, 2, DAMA)
	else
		wariant("sam Two", 1)
		for _, razy in { 2, 3, 4 } do wariant("Two i Lady Eight x" .. razy, 2, razy) end
	end
	wariant("cała drużyna z Katalogu: " .. #BOHATEROWIE, #BOHATEROWIE, DAMA_K)
	return
end

---------------------------------------------------------------- tempo
if TYLKO == "tempo" then
	local skrot = require(RS.Crycket.Liczby).skrot
	local DOBRY = { trening = 0.4 }
	local gry = wiele(DOBRY, GODZIN * 3600)
	print(string.format("TEMPO: %d gier po %d h, trening %d%% czasu, póki siła jest potrzebna\n", ZIARNA, GODZIN, DOBRY.trening * 100))
	local function wiersz(co, nazwa)
		local m, ile = kiedy(gry, co)
		return if m then string.format("%-34s %-11s %-11s %-11s %3d%%", nazwa or co, godzina(kiedy(gry, co, 0.1)), godzina(m), godzina(kiedy(gry, co, 0.9)), 100 * ile / ZIARNA) else string.format("%-34s nikt", nazwa or co), m or math.huge
	end
	local function tabela(tytul, l)
		local w = {}
		for i, x in l do
			local tekst, m = wiersz(x[1], x[2])
			w[i] = { tekst, m, i }
		end
		table.sort(w, function(a, b) return if a[2] ~= b[2] then a[2] < b[2] else a[3] < b[3] end)
		print(string.format("%-34s %-11s %-11s %-11s ilu graczy", tytul, "najszybsi", "mediana", "najwolniejsi"))
		for _, x in w do print(x[1]) end
		print("")
	end
	local rzeczy, reszta = {}, {}
	for _, x in K.STREFY do table.insert(rzeczy, { "gol " .. x.id, "== " .. x.bramkarz .. " " .. skrot(x.sila) }) end
	for _, x in K.BUTY do table.insert(rzeczy, { x.id, x.id .. "  " .. skrot(x.cena) }) end
	for _, x in K.BRAMKI do if x.cena > 0 then table.insert(rzeczy, { x.id, x.id .. "  " .. skrot(x.cena) }) end end
	for i = K.MIEJSCA + 1, K.MIEJSCA_MAKS do table.insert(rzeczy, { "miejsce " .. i, "miejsce " .. i .. "  " .. skrot(W.cenaMiejsca(i - 1)) }) end
	for _, x in K.NOTATNIKI do table.insert(rzeczy, { x.id, "pierwszy " .. x.id .. "  " .. skrot(x.cena) }) end
	tabela("rzeczy i bramkarze", rzeczy)
	for _, x in K.SKILLE do if not x.zawsze then table.insert(reszta, { "skill " .. x.id }) end end
	for _, x in K.PETY do table.insert(reszta, { x.id, "zwierzak " .. x.id .. " (" .. x.strefa .. ", " .. x.rzadkosc .. ")" }) end
	for _, x in K.STREFY do table.insert(reszta, { "MYTHIC " .. x.id, "pierwszy orb MYTHIC: " .. x.id }) end
	for i = 2, #K.WARIANTY do table.insert(reszta, { K.WARIANTY[i].id, "pierwszy " .. K.WARIANTY[i].nazwa }) end
	for i = 3, #K.ROZMIARY do table.insert(reszta, { K.ROZMIARY[i].id, "pierwszy " .. K.ROZMIARY[i].nazwa }) end
	table.insert(reszta, { "DIVINE", "pierwszy orb DIVINE" }) table.insert(reszta, { "SECRET", "pierwszy orb SECRET" })
	tabela("skille i zwierzaki", reszta)

	print("bramka     siła z treningu i poziom przy zakupie, ile kopnięć trwa poziom: starą bramką → nową (mediany)")
	for i = 2, #K.BRAMKI do
		local b, sily, poziomy = K.BRAMKI[i], {}, {}
		for _, r in gry do
			local x = r.przyBramce[b.id]
			if x then table.insert(sily, x[1]) table.insert(poziomy, x[2]) end
		end
		if #sily > 0 then
			local p = mediana(poziomy)
			print(string.format("%-10s %-10s %-6d %6.1f → %.1f", b.id, skrot(mediana(sily)), p, W.xpMax(p) / K.BRAMKI[i - 1].kop, W.xpMax(p) / b.kop))
		end
	end

	print("\nminuta   siła        monety/s    strefa     (mediany; strefa z pierwszej gry)   poziom   skill w pierwszej grze")
	for _, m in { 1, 2, 3, 5, 8, 12, 20, 30, 45, 60, 90, 120, 150, 180, 210, 240, 300, 360, 420, 540, 660, 780, 960, 1140, 1320, 1500, 1800, 2100, 2400, 3000, 3600, 4200, 4800, 5400, 6000, 6600, 7200, 7800, 8400, 9000, 9600 } do
		if m <= GODZIN * 60 then
			local sila, dochod, poziom = {}, {}, {}
			for i, r in gry do sila[i], dochod[i], poziom[i] = r.wykres[m].sila, r.wykres[m].dochod, r.wykres[m].poziom end
			print(string.format("%-8d %-11s %-11s %-10s %-24s %-8d %s", m, skrot(mediana(sila)), skrot(mediana(dochod)), gry[1].wykres[m].strefa, "", mediana(poziom), gry[1].wykres[m].skill))
		end
	end

	print("\nprzerwy między nowościami (nowe buty, bramka, miejsce, bramkarz, lepszy skill, nowy gatunek, pierwszy MYTHIC w krainie) i ile minut dochodu kosztuje najbliższa użyteczna rzecz")
	print("okno            nowości    przerwa: mediana / 90% / najdłuższa (mediana gier)    do następnego zakupu: mediana / 90%    notatników w jednej grze")
	for _, okno in { { 2, 10 }, { 10, 30 }, { 30, 60 }, { 60, 150 }, { 150, 210 }, { 210, 360 }, { 360, 540 }, { 540, 780 }, { 780, 1080 }, { 1080, 1320 }, { 1320, 1800 }, { 1800, 2160 }, { 2160, 2700 }, { 2700, 3300 }, { 3300, 4500 }, { 4500, 5400 }, { 5400, 6300 }, { 6300, 7200 }, { 7200, 8400 }, { 8400, 9600 } } do
		if okno[2] <= GODZIN * 60 then
			local czeka, przerwy, najdl, notes, ile = {}, {}, {}, 0, 0
			for _, r in gry do
				for m = okno[1], okno[2] do table.insert(czeka, r.wykres[m].czeka) end
				for _, z in r.zakupy do if z.notes and z.t >= okno[1] * 60 and z.t < okno[2] * 60 then notes += 1 end end
				local od, naj = okno[1] * 60, 0
				for _, x in r.nowosci do
					if x >= okno[1] * 60 and x < okno[2] * 60 then
						ile += 1
						table.insert(przerwy, (x - od) / 60)
						naj, od = math.max(naj, x - od), x
					end
				end
				table.insert(najdl, math.max(naj, okno[2] * 60 - od) / 60)
			end
			print(string.format("%4d–%-4d min   %5.1f     %5.1f / %5.1f / %5.1f min %30.1f / %5.1f min %22.1f", okno[1], okno[2], ile / #gry, mediana(przerwy) or 0, mediana(przerwy, 0.9) or 0, mediana(najdl), mediana(czeka), mediana(czeka, 0.9), notes / #gry))
		end
	end
	local prz, gole = 0, {}
	for _, r in gry do prz += r.przyciete end
	for i, x in K.STREFY do
		local l = {}
		for j, r in gry do l[j] = r.gole[x.id] or 0 end
		gole[i] = x.id .. " " .. mediana(l)
	end
	print("\ngole w jednej grze (mediana): " .. table.concat(gole, ", "))
	print("strzały, którym serwer niesłusznie obciął szczęście: " .. prz)
	print("\nraz na ile goli wypada zwykły zwierzak krainy, zawsze przy pełnym wskaźniku (razem, potem z każdym skillem i jaka część goli z nim pada)")
	for _, x in K.STREFY do
		local g, c, w = 0, 0, {}
		for _, k in K.SKILLE do
			local a, b = 0, 0
			for _, r in gry do
				local ile = r.zwykle[x.id] and r.zwykle[x.id][k.id]
				if ile then a += ile.gole; b += ile.common end
			end
			g += a
			c += b
			if a > 0 then table.insert(w, { k.id, a, b }) end
		end
		for i, y in w do w[i] = string.format("%s %s (%.0f%%)", y[1], if y[3] > 0 then string.format("%.1f", y[2] / y[3]) else "nigdy", 100 * y[2] / g) end
		print(string.format("%-9s %-6s %s", x.id, if c > 0 then string.format("%.1f", g / c) else "nigdy", table.concat(w, ", ")))
	end
	return
end

---------------------------------------------------------------- style gry
local ILE_H = math.min(GODZIN, 12)
print(string.format("STYL GRY (mediana; ilu z %d zdążyło w %d h)", ZIARNA, ILE_H))
print(string.format("%-56s %-17s %-17s %-17s %-17s zarobione w 1 h / 3 h / 6 h / %d h", "", "pustynia", "candy", "ocean", "wulkan", ILE_H))
local function styl(nazwa, x)
	local r = wiele(x, ILE_H * 3600)
	local w = {}
	for i, strefa in { "pustynia", "candy", "ocean", "wulkan" } do
		local m, n = kiedy(r, "gol " .. strefa)
		w[i] = string.format("%-17s", if m then godzina(m) .. " (" .. n .. ")" else "nikt")
	end
	local zar = {}
	for i, h in { 1, 3, 6, ILE_H } do
		local l = {}
		for j, q in r do l[j] = q.wykres[h * 60 - 1].zarobione end
		zar[i] = require(RS.Crycket.Liczby).skrot(mediana(l))
	end
	print(string.format("%-56s %s %s", nazwa, table.concat(w, " "), table.concat(zar, " / ")))
end
styl("samo boisko (trening tylko do pierwszego bramkarza)", { trening = 0 })
for _, f in { 0.2, 0.4, 0.6, 0.8 } do styl("trening " .. f * 100 .. "%", { trening = f }) end
styl("samo stanie i kopanie po pierwszym golu", { trening = 1 })
styl("trening 40%, nigdy nie kupuje butów", { trening = 0.4, buty = false })
styl("trening 40%, nigdy nie powiększa zagrody", { trening = 0.4, zagroda = false })
for _, u in { 0, 0.25, 0.5, 0.75 } do styl("trening 40%, strzela przy " .. u * 100 .. "% szczęścia", { trening = 0.4, ulamek = u }) end
for _, x in { { "trawa", "trawie" }, { "pustynia", "pustyni" }, { "candy", "candy" }, { "ocean", "oceanie" } } do styl("trening 40%, zostaje na " .. x[2], { trening = 0.4, strefa = x[1] }) end
