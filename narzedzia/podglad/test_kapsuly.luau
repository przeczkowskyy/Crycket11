-- Testy otwierania kapsuły i zagród poza Studio. Uruchamia je podglad_kapsuly.py --test (skleja namiastkę API, moduły gry i ten plik).
-- Część pierwsza działa przed modułami: własny zegar, własny planista wątków i liczenie instancji.
local prawdziwyZegar = os.clock
local ZEGAR = 100
local os = { clock = function() return ZEGAR end }
local czekaja = {}
local function wznow(co, ...)
	local ok, d = coroutine.resume(co, ...)
	if not ok then error("wątek: " .. tostring(d) .. "\n" .. debug.traceback(co), 0) end
	if coroutine.status(co) ~= "dead" then table.insert(czekaja, { co = co, t = ZEGAR + (d or 0) }) end
end
task = {
	spawn = function(f, ...) wznow(coroutine.create(f), ...) end,
	wait = function(d) return coroutine.yield(d or 0) end,
	delay = function(d, f) table.insert(czekaja, { co = coroutine.create(f), t = ZEGAR + d }) end,
}
task.defer = task.spawn
local function tik(dt) -- jedna klatka
	ZEGAR += dt
	local teraz = czekaja
	czekaja = {}
	for _, w in teraz do if w.t <= ZEGAR then wznow(w.co, dt) else table.insert(czekaja, w) end end
end
local STWORZONE, ZNISZCZONE = 0, 0
local staryNowy = nowy
nowy = function(k)
	STWORZONE += 1
	return staryNowy(k)
end
function Obiekt.Destroy(s)
	if not rawget(s, "_znisz") then
		odepnij(s)
		s._p.Parent = nil
		rawset(s, "_znisz", true)
		ZNISZCZONE += 1
	end
	for _, d in table.clone(s._dz) do d:Destroy() end
end
local ustawPole2 = I.__newindex
I.__newindex = function(s, k, v)
	if k == "Parent" and v ~= nil and rawget(s, "_znisz") then error("The Parent property of " .. s.Name .. " is locked", 2) end
	ustawPole2(s, k, v)
end
function Obiekt.BulkMoveTo(_, cz, cfy) -- w Roblox rusza tylko części, które są w świecie
	for i, c in cz do if c:IsDescendantOf(workspace) then c.CFrame = cfy[i] end end
end
local OPOZNIENIE = 0 -- ile klatek trwa zrobienie jednej siatki
local szybkaCzesc = Obiekt.CreateMeshPartAsync
function Obiekt.CreateMeshPartAsync(s, c)
	for _ = 1, OPOZNIENIE do task.wait() end
	return szybkaCzesc(s, c)
end
--#MODULY#--
local sciezki = { Otw = "RS/Otwieranie", Zw = "RS/Crycket/Zwierzaki", Sia = "RS/Crycket/Zwierzaki/Siatka", Zag = "RS/Crycket/Zwierzaki/Zagroda", Kl = "RS/Pojedynek/Wspolne/Klocki" }
local function mod(sc) return require(wezel(sc)) end
local BD, Katalog, Wzory, Swiat, LD, Postac = mod("RS/Crycket/BoiskoDane"), mod("RS/Crycket/Katalog"), mod("RS/Crycket/Wzory"), mod("RS/Crycket/Swiat"), mod("RS/Crycket/LobbyDane"), mod("RS/Crycket/Postac")
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local Lighting = uslugi.Lighting
local cam = workspace.CurrentCamera
cam.CFrame, cam.FieldOfView = CF(0, 10, 30), 50
local BLEDY = 0
local function sprawdz(ok, co, ...)
	if ok then return end
	BLEDY += 1
	if BLEDY <= 25 then print("BLAD: " .. co, ...) end
end
local function zostalo() return #workspace:GetDescendants() - 1, #Lighting:GetDescendants() end -- bez kamery
local function wynik(id, wariant, rozmiar, strefa) return { id = id, wariant = wariant, rozmiar = rozmiar, strefa = strefa, szansa = Wzory.szansa(id, wariant, rozmiar) } end -- strefa: kraina gola, tylko przy sekretnych i bohaterach filmu
local BR = BD.CF * BD.BRAMKA
local L = mod(sciezki.Kl)
local scenaKotow = staryNowy("Folder") -- bramkarz stoi w świecie przez wszystkie próby, więc nie zmienia liczenia instancji
scenaKotow.Parent = workspace
local bramkarze = {}
local function bramkarz(nr)
	bramkarze[nr] = bramkarze[nr] or Postac.nowa(mod("RS/DaneBramkarza/" .. ({ "zwykla", "twierdza", "tytan", "fala", "paszcza", "dziura", "lawina", "ronin", "wrota", "dynia", "dzwon" })[nr]), scenaKotow, true)
	return bramkarze[nr]
end
for nr = 1, #Katalog.STREFY do bramkarz(nr) end
-- koniec skilla: piłka, bramkarz, kamera (układ bramki), zmierzone na prawdziwych scenach
local PO_GOLU = {
	{ V3(-4.07, 1.61, 1.44), V3(-1.19, 0, 1.61), V3(-13.86, 5.79, 14.95) }, -- zwykla
	{ V3(-0.44, 0.96, -1.76), V3(3.30, 0, -1.50), V3(-11.17, 5.67, 19.45) }, -- twierdza
	{ V3(-0.44, 0.96, -1.76), V3(3.50, 0, 1.50), V3(-11.57, 5.67, 19.69) }, -- tytan
	{ V3(-0.44, 0.96, -1.76), V3(3.80, 0, -1.50), V3(-11.57, 5.67, 19.69) }, -- fala
	{ V3(-0.44, 0.96, -1.76), V3(9.70, 0, 8.80), V3(-10.37, 5.67, 18.39) }, -- paszcza
	{ V3(-0.44, 0.96, -1.76), V3(7.90, 0, 10.00), V3(-10.46, 5.70, 22.76) }, -- dziura
	{ V3(-0.44, 0.96, -1.76), V3(7.10, 0, 8.80), V3(-10.37, 5.67, 19.09) }, -- lawina
	{ V3(-0.44, 0.96, -1.76), V3(6.50, 0, 9.85), V3(-10.17, 5.67, 17.49) }, -- ronin
	{ V3(-0.44, 0.96, -1.76), V3(7.20, 0, 8.40), V3(-10.36, 5.67, 18.74) }, -- wrota
	{ V3(-0.44, 0.96, -1.76), V3(7.10, 0, 8.80), V3(-10.36, 5.66, 19.70) }, -- dynia
	{ V3(-0.44, 0.96, -1.76), V3(7.10, 0, 9.70), V3(-10.37, 5.67, 25.49) }, -- dzwon
}
local ZA_KOTKIEM = BD.CF * CFrame.lookAt(V3(3, 12, 28), V3(3, 4.2, 4)) -- stąd patrzy gracz po scenie
-- wspinaczka po wielkościach: przez jakie szczeble musi przejść zwierzak (wszystkie większe od zwykłej, po kolei, aż do swojej)
local ZWYKLA = Katalog.wg.ROZMIARY.normal.skala
local function szczeble(rozmiar)
	local w = {}
	for _, r in Katalog.ROZMIARY do if r.skala > ZWYKLA and r.skala <= Katalog.wg.ROZMIARY[rozmiar].skala then table.insert(w, r.id) end end
	table.sort(w, function(a, b) return Katalog.wg.ROZMIARY[a].skala < Katalog.wg.ROZMIARY[b].skala end)
	return w
end
local DODATEK = { small = 1.2, normal = 0, big = 0.8, huge = 1.8, colossal = 3, titanic = 4, galactic = 5, infinite = 6.5, beyond = 7.8, absolute = 9.1, ultimate = 10.6 } -- o ile sekund wielkość wolno wydłużyć scenę zwykłego zwierzaka tej samej klasy
local function graj(Otw, w, op) -- op: nr = bramkarz strefy (0: bez niego), po = PO_GOLU[i] | false (nic nie wiadomo, jak z panelu), kamera
	op = op or {}
	local nap, liczby = { wielkosci = {}, kolej = {}, mowa = {}, teraz = {} }, {} -- wielkosci: napisy „BIG!”, „HUGE!”… po kolei; kolej: wszystkie napisy po kolei oprócz słów aktu; mowa: słowa aktu (okrzyk, szept) po kolei, teraz: te, które widać
	local nr = op.nr or 1
	local po = if op.po == nil then PO_GOLU[math.max(1, nr)] else op.po
	local b = nil
	if nr > 0 then
		b = bramkarz(nr)
		b:ustaw(BR * CF(if po then po[2] else V3(0, 0, 1.4)) * KAT(0, math.pi, 0), { t = 1, dt = 0.1 })
	end
	local o = Otw.graj({ wynik = w, pilka = po and BR * CF(po[1]) or nil, bramkarz = b and { kot = b, od = L.pozy(b), t = 2 } or nil,
		kamera = op.kamera or BR * CFrame.lookAt(if po then po[3] else V3(3, 12, 60), V3(0.6, 2.6, 0)), powrot = function() return ZA_KOTKIEM, 50 end,
		napis = function(co, d)
			nap[co] = (nap[co] or 0) + 1
			if co == "okrzyk" or co == "szept" then
				table.insert(nap.mowa, d or "-")
				nap.teraz[co] = d
				return
			end
			if co == "koniec" then table.clear(nap.teraz) end -- ekran chowa wtedy wszystko
			table.insert(nap.kolej, co)
			if co == "rozmiar" then table.insert(nap.wielkosci, d.id) end
			if co == "tasma" or co == "licznik" then table.insert(liczby, d.szansa) end
		end })
	o:ustaw(0) -- tak samo robi gra
	return o, nap, liczby
end
local KL = 1 / 60
local CZ, ZILU = string.match(STREFA, "^(%d+)/(%d+)$") -- „2/3”: druga z trzech części, żeby żadna nie trwała długo
CZ, ZILU = tonumber(CZ) or 1, tonumber(ZILU) or 1
local function moja(i) return (i - 1) % ZILU == CZ - 1 end
local function swieze() -- moduły bez zbudowanych siatek
	for _, n in { "Otw", "Zw", "Sia", "Zag" } do WCZ[sciezki[n]] = nil end
	return mod(sciezki.Otw)
end

if CO == "" or CO == "sceny" then
	local Otw = mod(sciezki.Otw)
	for _, s in Katalog.STREFY do task.spawn(Otw.przygotuj, s.id) end
	for _ = 1, 200 do tik(KL) end
	local KTO = {}
	for i, k in {
		{ "krolik", "zwykly", "normal" }, { "jelen", "rainbow", "colossal" }, { "kaczka", "gold", "small" }, { "lis", "zwykly", "big" }, { "krolik", "diamond", "huge" }, { "mis", "emerald", "titanic" }, { "smoczek", "zwykly", "normal" },
		{ "wieloryb", "zwykly", "normal" }, { "krab", "zwykly", "small" }, { "byk", "gold", "big" }, { "cerber", "diamond", "small" }, { "tygrys", "ruby", "galactic" }, { "robopies", "zwykly", "infinite" }, { "lis", "zwykly", "beyond" }, { "krab", "gold", "absolute" }, { "krolik", "ruby", "ultimate" },
		{ "kirin", "zwykly", "normal" }, { "narwal", "ruby", "titanic" }, { "lis", "amethyst", "normal" }, { "jelen", "opal", "big" }, { "krab", "obsidian", "huge" }, { "tygrys", "plasma", "normal" }, { "ryu", "stellar", "ultimate" }, { "mysz", "gold", "small" }, { "trex", "zwykly", "big" }, { "hydra", "diamond", "normal" },
		{ "manta", "zwykly", "normal" }, { "goryl", "gold", "big" }, { "kruk", "diamond", "small" }, { "ryu", "ruby", "infinite" }, { "zolw", "emerald", "titanic" }, { "zuraw", "zwykly", "normal" },
		{ "aksolotl", "zwykly", "huge", "trawa" }, { "kapibara", "zwykly", "huge", "kosmos" }, { "zacmienie", "zwykly", "huge", "olimp" }, -- sekretne: czwarte pole to kraina gola
		{ "motyl", "zwykly", "huge", "trawa" }, { "flaming", "zwykly", "huge", "miasto" }, { "leniwiec", "zwykly", "huge", "lodowiec" },
		{ "dwojka", "zwykly", "small", "trawa" }, { "dama", "zwykly", "huge", "pustynia" }, { "jedynka", "zwykly", "huge", "wulkan" }, { "dziewiatka", "zwykly", "huge", "kosmos" }, -- bohaterowie filmu
	} do if moja(i) then table.insert(KTO, k) end end
	for _, k in KTO do for _, w in { k[2], "zwykly" } do task.spawn(mod(sciezki.Zw).przygotuj, k[1], w) end end -- wariant wchodzi najpierw w zwykłych barwach
	for _ = 1, 200 do tik(KL) end
	local ile, najdl, najkr = 0, 0, 99
	local function scena(k, op) -- op: szybko = chwila przyspieszenia, usun = chwila usunięcia, dt
		local w0, l0 = zostalo()
		local Efekty = mod("RS/OtwieranieEfekty")
		local z0 = STWORZONE - ZNISZCZONE - Efekty.ileWzorow() -- siatki aktu powstają przy pierwszym takim zwierzaku i zostają na następny raz, więc się nie liczą
		local op2 = op or {}
		local o, nap = graj(Otw, wynik(k[1], k[2], k[3], k[4]), { nr = op2.nr or (ile + 1) % (#Katalog.STREFY + 1) }) -- wszyscy bramkarze po kolei, a raz na obrót bez bramkarza
		local t, czas, robi = 0, 0, STWORZONE
		while true do
			tik(op2.dt or KL)
			if op2.szybko and t >= op2.szybko then o:przyspiesz() end
			if op2.usun and t >= op2.usun then
				o:usun()
				o:usun()
				break
			end
			local przed = STWORZONE
			local koniec = o:ustaw(op2.dt or KL)
			if czas > 0.1 then sprawdz(STWORZONE == przed, "instancje tworzone w czasie klatki", k[1], o.t) end
			o:kamera()
			o:kino()
			czas += op2.dt or KL
			t = o.t
			if koniec then break end
			if czas > 31 then -- najdłuższa prawidłowa scena (SECRET i ULTIMATE) trwa ok. 28 s
				sprawdz(false, "scena się nie kończy", k[1])
				break
			end
		end
		for _ = 1, 30 do tik(KL) end
		o:usun() -- gra woła usun także po końcu
		local w1, l1 = zostalo()
		sprawdz(w1 == w0, "zostały instancje w Workspace", w1 - w0, table.concat(k, " "), op2.szybko or "", op2.usun or "")
		sprawdz(l1 == l0, "zostały instancje w Lighting", l1 - l0, table.concat(k, " "))
		local z1 = STWORZONE - ZNISZCZONE - Efekty.ileWzorow()
		sprawdz(z1 == z0, "niezniszczone instancje poza światem", z1 - z0, table.concat(k, " "), op2.szybko or "", op2.usun or "")
		if not op2.usun then sprawdz(nap.wynik == 1 and nap.koniec == 1, "napisy", nap.wynik, nap.koniec) end
		if not op2.usun and Katalog.wg.PETY[k[1]].bohater then sprawdz(table.concat(nap.kolej, " ") == "bohater wynik koniec", "napisy bohatera", k[1], op2.szybko or "", table.concat(nap.kolej, " ")) end
		ile += 1
		return czas, o
	end
	-- bohater filmu to pewna nagroda: bez losowania, bez dźwięków losowania, od wieka od razu akt, a cała scena trwa najwyżej 10 s
	local DOBRE = { podnosi = true, unosi = true, zamach = true, rzut = true, odbicie = true, ladowanie = true, drga = true, cisza = true, otwarcie = true, popis = true }
	local function bohater(k)
		local o, nap, liczby = graj(Otw, wynik(k[1], k[2], k[3], k[4]), { nr = Katalog.wg.STREFY[k[4]].nr })
		for _ = 1, 30 do tik(KL) end
		local CH, pop = o.CH, o.pop
		sprawdz(o.strefa == k[4] and o.boh and #CH.kroki == 0 and #CH.wzrost == 0 and #CH.awanse == 1, "scena bohatera", k[1], o.strefa, #CH.kroki, #CH.wzrost, #CH.awanse)
		sprawdz(CH.otwarcie < 4 and CH.koniec <= 10, "scena bohatera za długa", k[1], CH.otwarcie, CH.koniec)
		local wieko = 0
		for _, d in CH.dzwieki do
			sprawdz(DOBRE[d[2]], "dźwięk nie z tej sceny", k[1], d[1], d[2])
			if d[2] == "otwarcie" then wieko += 1 end
		end
		sprawdz(wieko == 1, "wieko trzaska raz", k[1], wieko)
		sprawdz(#CH.popis >= 6 and math.abs(CH.popis[1][1] - CH.otwarcie) < 0.01, "pierwszy gest nie stoi przy wieku", k[1], CH.popis[1] and CH.popis[1][1], CH.otwarcie)
		for i = 2, #CH.popis do sprawdz(CH.popis[i][1] > CH.popis[i - 1][1], "chwile aktu nie po kolei", k[1], i) end
		sprawdz(CH.popis[#CH.popis][1] < CH.powrot, "dźwięk po zniknięciu", k[1])
		local stop, kier, zwroty, naj, najT, byl = nil, 0, {}, 0, 0, nil
		while not o:ustaw(1 / 30) do
			local cz, tr = 0, 0
			for _, x in o.dom:GetDescendants() do
				if x:IsA("BasePart") and x.Transparency < 0.985 then
					local e = rawget(x, "_em")
					cz, tr = cz + 1, tr + (if e then #e.em.t - 2 else 12)
				end
			end
			naj, najT = math.max(naj, cz), math.max(najT, tr)
			sprawdz((nap.bohater == nil) == (o.t < CH.otwarcie + pop.napisy[1]) and (nap.wynik == nil) == (o.t < CH.otwarcie + pop.napisy[2]), "napis nie w swojej chwili", k[1], o.t)
			local j = if o.cc and o.cc.Enabled then o.cc.Brightness else 0
			stop = stop or j
			if math.abs(j - stop) > 0.10 then
				local kk = math.sign(j - stop)
				if kk ~= kier then table.insert(zwroty, o.t) end
				kier, stop = kk, j
			elseif math.sign(j - stop) == kier then stop = j end
			local jest = o.pet.dom.Parent ~= nil
			if jest and not byl then byl = o.t end
			if jest and o.t > CH.otwarcie + pop.szczyt and o.t < CH.powrot - 0.05 then -- barwy i minę widać: po szczycie żadna część nie jest już sylwetką
				for _, m in o.pet.m do sprawdz(m.Color.R > 0.9, "bohater został sylwetką", k[1], o.t) end
			end
		end
		sprawdz(byl and byl > CH.otwarcie + 0.2 and byl < CH.otwarcie + pop.szczyt - 0.5, "bohater wchodzi nie w swojej chwili", k[1], byl)
		sprawdz(#liczby == 0, "losowanie przy pewnej nagrodzie", k[1], #liczby)
		local ma, ost = {}, nil -- słowa aktu bez powtórek i w kolejności, w jakiej stoją w jego spisie
		for _, x in pop.okrzyki or {} do if x[2] then table.insert(ma, x[2]) end end
		for _, x in pop.szept or {} do
			table.insert(ma, x[2])
			if x[3] > pop.dl then ost = x[2] end
		end
		local byly = {}
		for _, x in nap.mowa do if x ~= "-" then table.insert(byly, x) end end
		table.sort(ma)
		table.sort(byly)
		sprawdz(table.concat(ma, "|") == table.concat(byly, "|"), "słowa aktu", k[1], table.concat(byly, "|"))
		sprawdz(next(nap.teraz) == nil, "słowa aktu zostały po scenie", k[1])
		for _, ch in { CH.otwarcie - 0.3, CH.otwarcie + 1, CH.otwarcie + pop.skok + 0.3 } do -- SKIP w środku aktu dogrywa koniec jego motywu, przed wiekiem i po puencie nie ma czego
			local o2, nap2 = graj(Otw, wynik(k[1], k[2], k[3], k[4]), { nr = 1 })
			local przed = #o2.CH.dzwieki
			while o2.t < ch do o2:ustaw(KL) end
			for _ = 1, 3 do o2:przyspiesz() end
			if ch > CH.otwarcie then
				o2:ustaw(KL)
				sprawdz(nap2.teraz.okrzyk == nil and nap2.teraz.szept == ost, "po SKIP widać nie te słowa", k[1], ch, tostring(nap2.teraz.okrzyk), tostring(nap2.teraz.szept))
			end
			local od = o2.CH.dzwieki[#o2.CH.dzwieki]
			local ma = #o2.CH.dzwieki == przed + 1 and od[2] == "popis" and od[3] == pop.final
			sprawdz(ma == (ch > CH.otwarcie and ch < CH.otwarcie + pop.skok) and #o2.CH.dzwieki <= przed + 1, "motyw po SKIP", k[1], ch, #o2.CH.dzwieki - przed)
			o2:usun()
		end
		for i = 4, #zwroty do sprawdz(zwroty[i] - zwroty[i - 3] > 1, "za często miga", k[1], zwroty[i]) end
		sprawdz(naj <= 250 and najT <= 25000, "scena za droga", k[1], naj, najT)
		print(("  BOHATER %s: wieko %.2f, wchodzi %.2f, HERO! %.2f, gole %.2f, znika %.2f, koniec %.2f; najwięcej %d części, %d trójkątów"):format(k[1], CH.otwarcie, byl or -1, CH.otwarcie + pop.napisy[1], CH.otwarcie + pop.napisy[2], CH.powrot, CH.koniec, naj, najT))
	end
	for nrK, k in KTO do
		local boh = Katalog.wg.PETY[k[1]].bohater
		local DLUGO = if boh then 2.7 else 1.75 -- po SKIP bohater staje na ostatniej pozie i dalej idzie zwykłym tempem
		if boh then bohater(k) end
		local c, o = scena(k, { nr = 1 + ile % #Katalog.STREFY })
		najdl, najkr = math.max(najdl, c), math.min(najkr, c)
		print(("  %-28s klasa %d, orb %.2f, cala scena %.2f s"):format(table.concat(k, " "), o.klasa, o.rO, c))
		scena(k, { dt = 1 / 12 }) -- wolny telefon
		scena(k, { dt = 0.5 })
		for i = 0, 18 do -- co 1,3 s, u każdego zwierzaka od innej chwili, więc razem gęsto
			local ch = i * 1.3 + 0.1 * (nrK * 5 % 13)
			if ch < o.CH.koniec then
				local cs = scena(k, { szybko = ch, dt = 1 / 30 })
				sprawdz(cs - ch < DLUGO, "przyspieszenie trwa za długo", cs - ch, k[1], ch)
				scena(k, { usun = ch, dt = 1 / 30 })
			end
		end
		if k[4] then -- akt sekretnego i bohatera: SKIP i usunięcie co 0,3 s, także pod ziemią i w powietrzu
			sprawdz(c <= (if boh then 10.1 else 24.2), "scena sekretnego za długa", k[1], c)
			for ch = o.RAD + 0.05 * nrK, o.CH.koniec, 0.3 do
				local cs = scena(k, { szybko = ch, dt = 1 / 30 })
				sprawdz(cs - ch < DLUGO, "przyspieszenie aktu trwa za długo", cs - ch, k[1], ch)
				scena(k, { usun = ch, dt = 1 / 30 })
			end
		end
	end
	print(("SCENY: %d przebiegów, najkrótsza %.2f s, najdłuższa %.2f s"):format(ile, najkr, najdl))
end

if CO == "" or CO == "pozne" then
	-- siatki budują się dopiero w czasie sceny: czekanie na scenę, na zwierzaka, usunięcie w trakcie budowy
	local pozne = 0
	for _, op in { { op = 1 }, { op = 6 }, { op = 20 }, { op = 60 }, { op = 1e9 } } do
		for _, us in { 0, 0.05, 0.4, 1.5, 4, 99 } do
			OPOZNIENIE = op.op
			local O2 = swieze()
			local w0, l0 = zostalo()
			local o = graj(O2, wynik("jelen", "gold", "huge"))
			local czas = 0
			while czas < 25 do
				tik(KL)
				czas += KL
				if czas > us then
					o:usun()
					break
				end
				if o:ustaw(KL) then break end
				o:kamera()
			end
			sprawdz(czas < 25, "scena czeka bez końca", op.op, us)
			OPOZNIENIE = 0
			if op.op < 1e6 then for _ = 1, 9000 do tik(KL) end end -- wszystko się dobudowuje już po końcu
			sprawdz(o.pet == nil and (o.syl == nil or next(o.syl) == nil), "spóźniony model żyje po końcu", op.op, us)
			o:usun()
			local w1, l1 = zostalo()
			sprawdz(w1 == w0 and l1 == l0, "po późnej budowie zostało", w1 - w0, l1 - l0, "opóźnienie", op.op, "usunięcie", us)
			pozne += 1
		end
	end
	czekaja = {}
	print("PÓŹNE MODELE: " .. pozne .. " przebiegów")
	-- spóźnia się tylko zwierzak: scena czeka, potem idzie dalej z orbem zamiast niego
	for _, opz in { 30, 400, 1e9 } do
		local O2 = swieze()
		task.spawn(O2.przygotuj, "trawa")
		for _ = 1, 200 do tik(KL) end
		OPOZNIENIE = opz
		local w0, l0 = zostalo()
		local o, nap = graj(O2, wynik("lis", "gold", "normal"))
		local czas = 0
		while czas < 25 do
			tik(KL)
			czas += KL
			if o:ustaw(KL) then break end
		end
		OPOZNIENIE = 0
		if opz < 1e6 then for _ = 1, 9000 do tik(KL) end end
		local w1, l1 = zostalo()
		sprawdz(w1 == w0 and l1 == l0, "po spóźnionym zwierzaku zostało", w1 - w0, l1 - l0, opz)
		sprawdz(nap.wynik == 1 and nap.koniec == 1, "napisy przy spóźnionym zwierzaku")
		print(("  zwierzak spóźniony o %s klatek na siatkę: scena %.1f s, bez zwierzaka: %s"):format(tostring(opz), czas, tostring(o.bezPeta == true)))
	end
	czekaja = {}
	-- błąd budowy (brak pamięci na siatki) nie blokuje następnych scen
	local O3 = swieze()
	local dobre = Obiekt.CreateMeshPartAsync
	Obiekt.CreateMeshPartAsync = function() error("za mało pamięci") end
	local w0, l0 = zostalo()
	pcall(function()
		local o = graj(O3, wynik("lis", "gold", "normal"))
	end)
	Obiekt.CreateMeshPartAsync = dobre
	local o = graj(O3, wynik("lis", "gold", "normal"))
	local czas = 0
	while czas < 25 do
		tik(KL)
		czas += KL
		if o:ustaw(KL) then break end
	end
	sprawdz(czas < 14.2, "po błędzie budowy następna scena nie rusza", czas)
	swieze()
end

if CO == "" or CO == "klasy" then -- uczciwość, drabina klas, czasy, koszt i druga chwila wariantów
	local Otw = mod(sciezki.Otw)
	for _, s in Katalog.STREFY do task.spawn(Otw.przygotuj, s.id) end
	for _ = 1, 200 do tik(KL) end
	local function przygotuj(id, wariant)
		task.spawn(mod(sciezki.Zw).przygotuj, id, wariant)
		for _ = 1, 30 do tik(KL) end
	end
	local ktory = 0
	local function moj() ktory += 1 return ktory end
	-- 1. Do otwarcia nic nie zdradza klasy: scena pospolitego i MYTHIC wygląda tak samo co do części, a kamera, bramkarz i światło też
	local function v(p) return ("%.3f %.3f %.3f"):format(p.X, p.Y, p.Z) end
	local function obraz(o)
		local w = {}
		for _, x in o.dom:GetDescendants() do
			if x:IsA("BasePart") and x.Transparency < 0.999 then table.insert(w, v(x.Position) .. " " .. v(x.CFrame.XVector) .. " " .. v(x.Size) .. (" %.3f %.3f %.3f %.3f "):format(x.Transparency, x.Color.R, x.Color.G, x.Color.B) .. tostring(x.Material)) end
		end
		for _, x in Lighting:GetDescendants() do if x.Enabled then table.insert(w, "światło") end end
		local cf, fov = o:kamera()
		table.insert(w, v(cf.Position) .. " " .. v(cf.LookVector) .. (" %.3f"):format(fov))
		for _, c in bramkarz(1).cz do table.insert(w, v(c.m.CFrame.Position)) end
		table.sort(w)
		return w
	end
	for _, para in { { "krab", "wieloryb", "ocean" }, { "salamandra", "cerber", "wulkan" }, { "ufoludek", "tygrys", "kosmos" }, { "mors", "narwal", "lodowiec" }, { "mysz", "trex", "miasto" }, { "golab", "kirin", "olimp" }, { "kruk", "manta", "widmo" }, { "karp", "ryu", "smocza" }, { "krolik", "jelen", "trawa" } } do
		if not moja(moj()) then continue end
		local obrazy, po = {}, {}
		for i = 1, 2 do
			przygotuj(para[i], "zwykly")
			local t0 = ZEGAR
			ZEGAR = 5000 -- ten sam los
			local o = graj(Otw, wynik(para[i], "zwykly", if i == 1 then "normal" else "colossal"))
			ZEGAR = t0
			for _ = 1, 30 do tik(KL) end
			obrazy[i] = {}
			while o.t < o.CH.otwarcie - 0.06 do
				o:ustaw(0.05)
				table.insert(obrazy[i], obraz(o))
			end
			while o.t < o.CH.otwarcie + 0.7 do o:ustaw(0.05) end -- po pierwszym awansie to samo porównanie musi widzieć różnicę
			po[i] = table.concat(obraz(o), "|")
			o:usun()
		end
		for i, a in obrazy[1] do
			local b, inne = obrazy[2][i], nil
			for j = 1, math.max(#a, #b) do if a[j] ~= b[j] then inne = inne or j end end
			sprawdz(not inne, "przed otwarciem widać klasę", para[3], ("t %.2f"):format(i * 0.05), inne and a[inne], inne and b[inne])
			if inne then break end
		end
		sprawdz(po[1] ~= po[2], "porównanie nie widzi różnicy po otwarciu", para[3])
		sprawdz(#obrazy[1] > 60, "za mało klatek do porównania", #obrazy[1])
	end
	-- 1b. Sekretny aż do awansu na SECRET wygląda i brzmi dokładnie tak jak zwykły zwierzak tej krainy, który też dochodzi do ósmej klasy
	for i, id in { "aksolotl", "kapibara", "zacmienie", "motyl", "flaming", "leniwiec" } do for _, strefa in if i > 3 then { "trawa", if i == 4 then "olimp" elseif i == 5 then "kosmos" else "widmo" } else { "trawa", "kosmos", "olimp", if i == 2 then "smocza" else "widmo" } do
		if not moja(moj()) then continue end
		local zwykly
		for _, p in Katalog.PETY do for _, a in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do
			if not zwykly and p.strefa == strefa and Wzory.klasa(p.id, a.id, r.id) == 8 then zwykly = { p.id, a.id, r.id } end
		end end end
		przygotuj(id, "zwykly")
		przygotuj(zwykly[1], zwykly[2])
		przygotuj(zwykly[1], "zwykly")
		local obrazy, dzw = {}, {}
		for j, w in { wynik(id, "zwykly", "huge", strefa), wynik(zwykly[1], zwykly[2], zwykly[3]) } do
			local t0 = ZEGAR
			ZEGAR = 5000
			local o = graj(Otw, w)
			ZEGAR = t0
			for _ = 1, 30 do tik(KL) end
			sprawdz(o.strefa == strefa, "kapsuła z innej krainy", id, strefa, o.strefa)
			sprawdz(o.klasa == 8, "sekretny nie jest klasy 8", id, o.klasa)
			obrazy[j], dzw[j] = {}, {}
			for _, d in o.CH.dzwieki do if d[1] <= o.CH.awanse[8] then table.insert(dzw[j], ("%.3f %s %s"):format(d[1], d[2], tostring(d[3]))) end end
			local n = 0
			while o.t < o.CH.awanse[8] - 0.06 do
				o:ustaw(0.05)
				n += 1
				if o.t > o.CH.otwarcie - 0.1 or n % 8 == 0 then table.insert(obrazy[j], obraz(o)) end
			end
			o:usun()
		end
		sprawdz(table.concat(dzw[1], "|") == table.concat(dzw[2], "|"), "dźwięk zdradza sekretnego przed SECRET", id, strefa)
		sprawdz(#obrazy[1] == #obrazy[2] and #obrazy[1] > 60, "za mało klatek sekretnego", #obrazy[1], #obrazy[2])
		for j, a in obrazy[1] do
			local b, inne = obrazy[2][j], nil
			for q = 1, math.max(#a, #b) do if a[q] ~= b[q] then inne = inne or q end end
			sprawdz(not inne, "przed awansem na SECRET widać sekretnego", id, strefa, j, inne and a[inne], inne and b[inne])
			if inne then break end
		end
	end end
	-- 2. drabina: awanse po kolei, taśma i sylwetki nigdy nie obiecują więcej niż jest, a po otwarciu orb nie wyprzedza awansu
	local MAKS = { 9.02, 10.12, 11.1, 12.2, 13.5, 15.3, 16.5, 18.0 } -- najdłuższa zwykła scena (kamera wraca z bliska)
	local ODL = { 6.9, 7.7, 8.4, 9.3, 10.3, 11.8, 12.7, 14.0 } -- najpóźniejsze odsłonięcie
	local raport, orb = {}, nil
	for _, k in { { "krab", "zwykly", "normal" }, { "kaczka", "gold", "normal" }, { "fenek", "rainbow", "normal" }, { "lis", "diamond", "normal" }, { "jelen", "zwykly", "normal" }, { "byk", "zwykly", "normal" }, { "tygrys", "gold", "normal" }, { "cerber", "rainbow", "colossal" }, { "mis", "zwykly", "small" }, { "smoczek", "diamond", "colossal" }, { "wieloryb", "zwykly", "small" }, { "krolik", "zwykly", "colossal" },
		{ "lis", "zwykly", "big" }, { "fenek", "gold", "huge" }, { "kaczka", "emerald", "titanic" }, { "lis", "ruby", "normal" }, { "cerber", "zwykly", "galactic" }, { "cerber", "ruby", "ultimate" }, { "krolik", "ruby", "infinite" },
		{ "mors", "zwykly", "normal" }, { "baran", "gold", "big" }, { "lewek", "zwykly", "normal" }, { "hydra", "zwykly", "normal" }, { "kirin", "zwykly", "normal" }, { "trex", "rainbow", "galactic" }, { "narwal", "ruby", "infinite" },
		{ "kruk", "zwykly", "normal" }, { "mumia", "zwykly", "big" }, { "goryl", "zwykly", "normal" }, { "manta", "ruby", "infinite" }, { "fenek", "plasma", "titanic" }, { "kirin", "stellar", "infinite" }, { "zuraw", "gold", "huge" }, { "malpa", "diamond", "normal" }, { "zolw", "zwykly", "titanic" }, { "ryu", "zwykly", "normal" },
		{ "aksolotl", "zwykly", "huge", "trawa" }, { "kapibara", "zwykly", "huge", "kosmos" }, { "zacmienie", "zwykly", "huge", "olimp" }, { "zacmienie", "zwykly", "huge", "trawa" }, { "aksolotl", "zwykly", "huge", "kosmos" }, { "kapibara", "zwykly", "huge", "olimp" },
		{ "motyl", "zwykly", "huge", "trawa" }, { "motyl", "zwykly", "huge", "kosmos" }, { "flaming", "zwykly", "huge", "trawa" }, { "flaming", "zwykly", "huge", "miasto" }, { "leniwiec", "zwykly", "huge", "trawa" }, { "leniwiec", "zwykly", "huge", "olimp" } } do
		if not moja(moj()) then continue end
		przygotuj(k[1], k[2])
		przygotuj(k[1], "zwykly")
		local w = wynik(k[1], k[2], k[3], k[4])
		local o, nap = graj(Otw, w, { nr = Katalog.wg.STREFY[Wzory.kraina(w)].nr })
		sprawdz(o.strefa == (k[4] or Katalog.wg.PETY[k[1]].strefa), "strefa kapsuły", table.concat(k, " "), o.strefa)
		for _ = 1, 30 do tik(KL) end
		local kl, CH, opis = o.klasa, o.CH, table.concat(k, " ")
		sprawdz(kl == Wzory.klasa(k[1], k[2], k[3]), "klasa sceny", opis, kl)
		sprawdz(#CH.awanse == kl and CH.awanse[1] == CH.otwarcie, "liczba awansów", opis, #CH.awanse, kl)
		for i = 2, kl do sprawdz(CH.awanse[i] > CH.awanse[i - 1] and CH.awanse[i] < CH.spadek, "awanse nie po kolei", opis, i) end
		for _, q in CH.kroki do
			sprawdz(q.klasa <= kl, "taśma obiecuje wyższą klasę", opis, q.klasa)
			sprawdz(q.id == k[1] or Katalog.wg.PETY[q.id].klasa <= math.max(4, kl), "sylwetka zwierzaka, którego na pewno nie ma", opis, q.id)
		end
		local ile = { awans = 0, wariant = 0, lomot = 0, rosnie = 0, nabiera = 0, laduje = 0, nadyma = 0, pyk = 0, mrok = 0, swit = 0, zapowiedz = 0 }
		local szcz, maly = szczeble(k[3]), if k[3] == "small" then 1 else 0
		for _, d in CH.dzwieki do if ile[d[2]] then ile[d[2]] += 1 end end
		sprawdz(ile.awans == kl - 1 and ile.laduje == 1 and ile.mrok == (if kl == 8 then 2 elseif kl >= 6 then 1 else 0) and ile.swit == (if kl >= 7 then 1 else 0) and ile.wariant == (if k[2] == "zwykly" then 0 else 1) and ile.pyk == maly and ile.nadyma == maly and ile.lomot == #szcz and ile.rosnie == #szcz and ile.nabiera == #szcz, "dźwięki sceny", opis, ile.awans, ile.laduje, ile.mrok, ile.wariant, ile.pyk, ile.lomot, ile.rosnie, ile.nabiera, ile.swit)
		sprawdz(ile.zapowiedz == (if k[4] then 1 else 0) and (CH.oko ~= nil) == (k[4] ~= nil), "kocie oko tylko dla sekretnych", opis, ile.zapowiedz)
		if k[4] then sprawdz(CH.oko > CH.awanse[8] + 0.3 and CH.oko < CH.spadek, "kocie oko przed awansem na SECRET", opis, CH.oko, CH.awanse[8]) end
		sprawdz(CH.koniec <= (if k[4] then 24.2 else MAKS[kl]) + (if k[4] then 0 else 0.4) + (if #szcz > 0 then DODATEK[k[3]] else 0), "scena za długa", opis, CH.koniec)
		-- szczeble: po kolei, każdy po poprzednim, ostatni to prawdziwa wielkość
		sprawdz(#CH.wzrost == #szcz and (#szcz == 0 or CH.wzrost[#szcz].id == k[3] and CH.lomot == CH.wzrost[#szcz].u), "zła liczba szczebli albo zły koniec", opis, #CH.wzrost, #szcz)
		for i, x in CH.wzrost do
			sprawdz(x.id == szcz[i] and x.nr == i and x.k == Katalog.wg.ROZMIARY[x.id].skala and x.k > x.k0, "szczebel nie po kolei", opis, i, x.id, szcz[i])
			sprawdz(x.z >= (if i > 1 then CH.wzrost[i - 1].u + 0.1 else CH.uderzenie + 0.1) and x.g > x.z + 0.12 and x.u > x.g + 0.2, "szczebel bez zawisu, wybicia albo lotu", opis, x.id, x.z, x.g, x.u)
			sprawdz(i < #szcz or i == 1 or x.u - x.z > CH.wzrost[i - 1].u - CH.wzrost[i - 1].z, "ostatni szczebel nie jest najdłuższy", opis, x.id)
		end
		if CH.wariant then sprawdz(CH.wariant >= (CH.lomot or CH.pyk or CH.uderzenie), "wariant odsłania się przed wielkością", opis) end
		if orb then sprawdz(o.rO == orb, "orb zdradza wielkość", opis, o.rO, orb) else orb = o.rO end
		local przestrzal, stala = 0, 0
		sprawdz(CH.odsloniecie <= ODL[kl] + (if k[4] then 1.3 else 0), "odsłonięcie za późno", opis, CH.odsloniecie)
		local naj, najT, chw, stop, kier, zwroty = 0, 0, 0, nil, 0, {}
		while not o:ustaw(1 / 30) do
			local cz, tr = 0, 0
			for _, x in o.dom:GetDescendants() do
				if x:IsA("BasePart") and x.Transparency < 0.985 then
					local e = rawget(x, "_em")
					cz, tr = cz + 1, tr + (if e then #e.em.t - 2 else 12)
				end
			end
			if cz > naj then naj, chw = cz, o.t end
			najT = math.max(najT, tr)
			sprawdz(o.c.k <= kl and o.t >= CH.awanse[o.c.k] - 1e-6 or o.c.k == 1, "orb wyprzedza awans", opis, o.t)
			-- wielkość nigdy nie wyprzedza szczebla: do wybicia w następną jest najwyżej tyle, ile w tej (z przestrzeleniem sprężyny i nadęciem)
			if o.t > CH.uderzenie and o.t < CH.powrot then
				local gorna = ZWYKLA
				for _, x in CH.wzrost do if o.t >= x.g then gorna = x.k end end
				przestrzal = math.max(przestrzal, o.c.kP / gorna)
				stala = o.c.kP
				sprawdz(#nap.wielkosci == 0 or nap.wielkosci[#nap.wielkosci] == k[3] or o.t < (CH.lomot or CH.pyk or 0) + 0.04, "ostatni napis wielkości nie jest prawdziwy", opis, o.t)
				for i, x in CH.wzrost do sprawdz(nap.wielkosci[i] == nil or o.t >= x.u, "napis wielkości przed lądowaniem", opis, x.id, o.t) end
			end
			-- przygaszenia: zmiana kierunku jasności o więcej niż 0,1 najwyżej trzy razy na sekundę
			if o.cc then
				local j = if o.cc.Enabled then o.cc.Brightness else 0
				stop = stop or j
				if math.abs(j - stop) > 0.10 then
					local kk = math.sign(j - stop)
					if kk ~= kier then table.insert(zwroty, o.t) end
					kier, stop = kk, j
				elseif math.sign(j - stop) == kier then stop = j end
			end
			-- wariant: do W0 zwykłe barwy, po W1 już tylko wariant
			if CH.wariant and o.t > CH.odsloniecie + 0.05 and o.t < CH.powrot then
				local w1, w2 = 0, 0
				for _, m in o.pet.m do if m.Transparency < 0.5 then w1 += 1 end end
				for _, m in o.petZ and o.petZ.m or {} do if m.Transparency < 0.5 then w2 += 1 end end
				if o.t < CH.wariant then sprawdz(w1 == 0 and w2 > 0, "wariant widać przed falą koloru", opis, o.t, w1, w2) end
				if o.t > CH.wariantKoniec + 0.02 then sprawdz(w1 > 0 and w2 == 0, "po fali zostały zwykłe barwy", opis, o.t, w1, w2) end
			end
		end
		sprawdz(przestrzal <= 1.30, "zwierzak przez chwilę większy, niż jest", opis, przestrzal)
		sprawdz(math.abs(stala - Katalog.wg.ROZMIARY[k[3]].skala) < 0.06 * Katalog.wg.ROZMIARY[k[3]].skala, "na końcu zła wielkość", opis, stala, Katalog.wg.ROZMIARY[k[3]].skala)
		sprawdz(table.concat(nap.wielkosci, " ") == (if maly == 1 then "small" else table.concat(szcz, " ")), "napisy wielkości", opis, table.concat(nap.wielkosci, " "))
		for i = 4, #zwroty do sprawdz(zwroty[i] - zwroty[i - 3] > 1, "za często miga", opis, zwroty[i]) end
		sprawdz(naj <= 250 and najT <= 25000, "scena za droga", opis, naj, najT)
		table.insert(raport, ("%s (kl. %d): %.2f/%.2f s, %d cz. w %.2f, %d tr."):format(opis, kl, CH.odsloniecie, CH.koniec, naj, chw, najT))
	end
	print("KLASY (odsłonięcie/koniec, najwięcej części i trójkątów):\n  " .. table.concat(raport, "\n  "))
	-- długości scen: 8 klas × 8 wielkości (klasa podstawiona, bo nie każda para może wypaść); wielkość nie wydłuża sceny ponad ustalony dodatek, a zwykła nie wydłuża jej wcale
	do
		local prawdziwa, wiersze = Wzory.klasa, {}
		for kl = 1, 8 do
			Wzory.klasa = function() return kl end
			local function dlugosc(rozmiar, wariant)
				local o = graj(Otw, wynik("krolik", wariant or "zwykly", rozmiar), { nr = 1 })
				local kon, zni = o.CH.koniec, o.CH.powrot
				o:usun()
				return kon, zni
			end
			local w, zwykla = {}, select(2, dlugosc("normal"))
			local moze = {} -- [wielkość] = czy taka klasa z taką wielkością może w ogóle wypaść (najrzadsze wielkości nie bywają pospolite)
			for _, p in Katalog.PETY do for _, v in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do if prawdziwa(p.id, v.id, r.id) == kl then moze[r.id] = true end end end end
			for _, r in Katalog.ROZMIARY do
				local kon, zni = dlugosc(r.id)
				if moze[r.id] then sprawdz(zni - zwykla <= DODATEK[r.id] + 0.005, "wielkość za bardzo wydłuża scenę", kl, r.id, zni - zwykla) end
				table.insert(w, ("%6.2f%s"):format(kon, if moze[r.id] then " " else "*")) -- *: taka para nie może wypaść
			end
			table.insert(w, ("| ruby normal %.2f, ruby infinite %.2f"):format((dlugosc("normal", "ruby")), (dlugosc("infinite", "ruby"))))
			table.insert(wiersze, ("klasa %d  %s"):format(kl, table.concat(w, " ")))
		end
		Wzory.klasa = prawdziwa
		local nazwy = {}
		for _, r in Katalog.ROZMIARY do table.insert(nazwy, r.id) end
		print("DŁUGOŚCI (" .. table.concat(nazwy, ", ") .. "):\n  " .. table.concat(wiersze, "\n  "))
	end
	-- 3. po dotknięciu puenta zostaje: lądowanie, wielkość i fala koloru idą po kolei przez co najmniej pół sekundy, a żaden szczebel nie ginie
	przygotuj("cerber", "rainbow")
	for _, ch in { 0.3, 3.5, 5.2, 9.0, 0.31, 5.21, 14.0, 16.0, 19.0 } do
		local wielki = ch ~= 0.3 and ch ~= 3.5 and ch ~= 5.2 and ch ~= 9.0
		local o, nap = graj(Otw, wynik("cerber", "rainbow", if wielki then "infinite" else "colossal"), { nr = 5 })
		for _ = 1, 30 do tik(KL) end
		while o.t < ch do o:ustaw(KL) end
		o:przyspiesz()
		local puenta, wid, czas = 0, {}, 0
		while not o:ustaw(KL) do
			czas += KL
			if o.t >= o.CH.odsloniecie and o.t < o.CH.wariantKoniec then puenta += KL end
			for _, n in { "uderzenie", "lomot", "wariant" } do if o.t >= o.CH[n] and o.t < o.CH[n] + 0.25 then wid[n] = true end end
		end
		sprawdz(table.concat(nap.wielkosci, " ") == table.concat(szczeble(if wielki then "infinite" else "colossal"), " "), "przyspieszenie zgubiło szczebel", ch, table.concat(nap.wielkosci, " "))
		if ch < 13 then sprawdz(puenta > 0.35 and wid.uderzenie and wid.lomot and wid.wariant, "przyspieszenie zgubiło puentę", ch, puenta) else sprawdz(wid.lomot and wid.wariant, "przyspieszenie zgubiło ostatnie lądowanie", ch) end
		sprawdz(czas < 1.75, "przyspieszenie za długie", ch, czas)
	end
end

if CO == "" or CO == "poczatek" then
	local Otw = mod(sciezki.Otw)
	-- skin krainy: przygotowanie boiska buduje tylko swoją kapsułę; w scenie jest kapsuła ze strefy zwierzaka, a piłka zmienia się w nią nad głową bramkarza
	if CZ == 1 then
		local O2 = swieze()
		local Zw, Sia = mod(sciezki.Zw), mod(sciezki.Sia)
		local budowane, wzorS = {}, Sia.wzor
		Sia.wzor = function(d, w)
			budowane[d.id] = true
			return wzorS(d, w)
		end
		local ile = {}
		for nr, st in Katalog.STREFY do
			table.clear(budowane)
			task.spawn(O2.przygotuj, st.id)
			for _ = 1, 100 do tik(KL) end
			for _, x in Katalog.STREFY do sprawdz((budowane["kapsula_" .. x.id] == true) == (x.id == st.id), "przygotowanie buduje złą kapsułę", st.id, x.id) end
			local d = Zw.dane("kapsula_" .. st.id)
			table.insert(ile, st.id .. " " .. d.trojkaty)
			sprawdz(d.trojkaty <= 1700, "kapsuła ma za dużo trójkątów", st.id, d.trojkaty)
			for _, k in { "Dol", "KrawD", "Gora", "KrawG", "Uszy", "Skobel", "Zar" } do
				local jest = false
				for _, x in d.siatki do jest = jest or x.kosc == k end
				sprawdz(jest, "w kapsule brakuje części", st.id, k)
			end
			for _, bram in { nr, 0 } do
				local pet
				for _, p in Katalog.PETY do if p.strefa == st.id then pet = p.id end end
				local o = graj(O2, wynik(pet, "zwykly", "normal"), { nr = bram })
				for _ = 1, 30 do tik(KL) end
				sprawdz(o.gotowe and o.kst.Uszy ~= nil, "scena nie ma kapsuły krainy", st.id)
				local zmiana, byla = nil, true
				while o.t < o.CH.ladowanie + 0.3 and not o:ustaw(KL) do
					local pil, kul = o.pilka.m.Transparency < 1, o.kaps.Dol.m.Transparency < 1
					sprawdz(pil ~= kul and kul == (o.kaps.Gora.m.Transparency < 1), "widać naraz piłkę i kulę krainy albo nic", st.id, o.t)
					sprawdz(byla or not pil, "piłka wróciła po zmianie", st.id, o.t)
					if byla and not pil then zmiana = o.t end
					byla = pil
				end
				sprawdz(zmiana and zmiana < (if bram > 0 then o.CH.zamach else o.CH.ladowanie - 0.3), "kula krainy pojawia się za późno", st.id, zmiana)
				o:usun()
			end
		end
		Sia.wzor = wzorS
		print("KAPSUŁY: " .. table.concat(ile, ", ") .. " trójkątów")
	end
	for _, st in Katalog.STREFY do task.spawn(Otw.przygotuj, st.id) end
	for _ = 1, 200 do tik(KL) end
	local function doLadowania(op, dotyk)
		local o, nap = graj(Otw, wynik("krolik", "zwykly", "normal"), op)
		local czas, lad = 0, nil
		if dotyk then for _ = 1, 6 do o:ustaw(KL) czas += KL end o:przyspiesz(true) end
		while not o:ustaw(KL) do
			tik(KL)
			czas += KL
			local k = o:kino()
			sprawdz(k == nil or (k >= 0 and k <= 1), "pasy", k)
			if not lad and o.t >= o.CH.ladowanie then
				lad = czas
				sprawdz(o:kino() == nil, "pasy zostały po lądowaniu")
			end
		end
		return lad, czas - lad, o
	end
	if CZ == 1 then
		local a, a2, o = doLadowania({ nr = 1 })
		local b, b2 = doLadowania({ nr = 1 }, true)
		local c, _, oc = doLadowania({ nr = 0 })
		local d = doLadowania({ nr = 2, po = false })
		print(("POCZĄTEK: z bramkarzem %.2f s, po dotknięciu %.2f s, bez bramkarza %.2f s, bez miejsca piłki %.2f s; reszta %.2f i %.2f s"):format(a, b, c, d, a2, b2))
		sprawdz(b < 0.7 and math.abs(a2 - b2) < 0.05, "dotknięcie ma skrócić sam początek")
		sprawdz(c < 0.6 and oc.CH.dzwieki[1][2] == "ladowanie", "bez bramkarza scena rusza od lądowania")
		sprawdz(o.CH.dzwieki[1][2] == "podnosi", "brak dźwięku podnoszenia")
		for i = 2, #o.CH.dzwieki do sprawdz(o.CH.dzwieki[i][1] > o.CH.dzwieki[i - 1][1], "dźwięki nie po kolei", o.CH.dzwieki[i][2]) end
	end
	-- liczby losowania: całkowite, od 2, tylko w górę, każdy skok nie mniejszy od poprzedniego, na końcu prawdziwa
	local n, naj = 0, 0
	for nrP, p in Katalog.PETY do for _, w in Katalog.WARIANTY do for _, r in Katalog.ROZMIARY do
		n += 1
		if not moja(nrP) then continue end
		local wyn = wynik(p.id, w.id, r.id)
		local o2, nap2, l = graj(Otw, wyn, { nr = 0 })
		local kon = math.max(1, math.floor(wyn.szansa + 0.5))
		for i, k in o2.kroki do
			sprawdz(k.szansa == math.floor(k.szansa) and k.szansa >= 1, "ułamek w kroku", p.id, k.szansa)
			sprawdz(i == 1 or k.id ~= o2.kroki[i - 1].id, "ta sama sylwetka dwa razy", p.id, i)
			if i > 1 then sprawdz(k.szansa >= o2.kroki[i - 1].szansa, "krok maleje", p.id, i) end
			if i > 2 then
				local s1, s2 = o2.kroki[i - 1].szansa - o2.kroki[i - 2].szansa, k.szansa - o2.kroki[i - 1].szansa
				sprawdz(s2 >= s1, "skok mniejszy od poprzedniego", p.id, w.id, r.id, "krok", i, s1, s2)
			end
		end
		sprawdz(o2.kroki[#o2.kroki].szansa == kon and kon >= 2 and o2.kroki[1].szansa == 1, "nie zaczyna się od „1 in ?” albo zła ostatnia liczba", p.id, kon)
		if n % 29 == 0 then -- całe sceny co 29. wynik: ok. stu, tyle co przed dołożeniem wielkości, wariantów i krain
			while not o2:ustaw(1 / 30) do end
			for i, x in l do
				sprawdz(x == math.floor(x), "ułamek na ekranie", x)
				if i > 1 then sprawdz(x >= l[i - 1], "liczba maleje", p.id, x) end
			end
			sprawdz(#l == 0 or l[#l] == kon, "ostatnia liczba", l[#l], kon)
			naj = math.max(naj, #l)
		else
			o2:usun()
		end
	end end end
	print("LICZBY: " .. n .. " wyników, najwięcej zmian napisu w scenie: " .. naj)
end

local rogi = {} -- [siatka] = wierzchołki, których używa choć jeden prawdziwy trójkąt
local function wierzcholki(m)
	local e = rawget(m, "_em")
	if not rogi[e.em] then
		local uz, w = {}, {}
		for _, q in e.em.t do
			local a, b, c = e.em.w[q[1]], e.em.w[q[2]], e.em.w[q[3]]
			if a and b and c and (b - a):Cross(c - a).Magnitude > 1e-5 then uz[q[1]], uz[q[2]], uz[q[3]] = true, true, true end
		end
		for i in uz do table.insert(w, e.em.w[i] - e.sr) end
		rogi[e.em] = w
	end
	return rogi[e.em], m.Size.X / e.roz.X, m.Size.Y / e.roz.Y
end
local function ksztalt(cel) -- prawdziwe wierzchołki widocznych części; pudełko pochylonej części jest dużo większe od niej
	local w = {}
	for _, m in cel do
		if m.Transparency < 0.9 then
			local rg, k, ky = wierzcholki(m)
			for i = 1, #rg, 5 do table.insert(w, m.CFrame * V3(rg[i].X * k, rg[i].Y * ky, rg[i].Z * k)) end
		end
	end
	return w
end
local BI = BR:Inverse()
local ekran, pokrycie, punkty, zakrycie
do -- co widać na ekranie: x i y od −1 do 1
	function ekran(cf, fov, punkty)
		local tg = math.tan(math.rad(fov / 2))
		local q, z = { 9, -9, 9, -9 }, 1e9
		for _, p in punkty do
			local v = cf:PointToObjectSpace(p)
			if v.Z < -0.3 then
				local x, y = v.X / (-v.Z * tg * 16 / 9), v.Y / (-v.Z * tg)
				q[1], q[2], q[3], q[4], z = math.min(q[1], x), math.max(q[2], x), math.min(q[3], y), math.max(q[4], y), math.min(z, -v.Z)
			end
		end
		return q, z
	end
	function pokrycie(a, b) -- jaka część b jest pod a
		local x, y = math.min(a[2], b[2]) - math.max(a[1], b[1]), math.min(a[4], b[4]) - math.max(a[3], b[3])
		return if x <= 0 or y <= 0 then 0 else x * y / ((b[2] - b[1]) * (b[4] - b[3]))
	end
	function zakrycie(kam, cele, czesci) -- jaką część tych miejsc naprawdę coś zasłania: prosta od kamery przecina pudełko widocznej części
		local n = 0
		for _, p in cele do
			for _, m in czesci do
				if m.Transparency >= 0.9 then continue end
				local a, b, h = m.CFrame:PointToObjectSpace(kam), m.CFrame:PointToObjectSpace(p), m.Size * 0.46
				local t0, t1 = 0, 1
				for _, x in { { a.X, b.X - a.X, h.X }, { a.Y, b.Y - a.Y, h.Y }, { a.Z, b.Z - a.Z, h.Z } } do
					if math.abs(x[2]) < 1e-6 then
						if math.abs(x[1]) > x[3] then t0 = 2 end
					else
						local u, v = (-x[3] - x[1]) / x[2], (x[3] - x[1]) / x[2]
						t0, t1 = math.max(t0, math.min(u, v)), math.min(t1, math.max(u, v))
					end
				end
				if t0 <= t1 then
					n += 1
					break
				end
			end
		end
		return n / #cele
	end
	function punkty(cel, k) -- rogi pudełek trochę do środka, bo siatki są mniejsze od pudełek
		local w = {}
		for _, m in cel do
			if m.Transparency < 0.9 then
				for _, a in { -k, k } do for _, b in { -k, k } do for _, c in { -k, k } do table.insert(w, m.CFrame * (m.Size * V3(a, b, c))) end end end
			end
		end
		return w
	end
end
if CO == "" or CO == "kadry" then
	local Otw = mod(sciezki.Otw)
	local zle, przyklady = { blisko = 0, ziemia = 0, poza = 0, szarpie = 0, kapsula = 0, orb = 0, banka = 0, zwierzak = 0, bramkarz = 0, pilka = 0 }, {}
	local rozne, lista = {}, {} -- po jednym przykładzie na zwierzaka i wielkość
	local function zlicz(co, opis)
		zle[co] += 1
		przyklady[co] = przyklady[co] or opis
		local kto = co .. " " .. string.match(opis, "^%S+ %S+ %S+")
		if not rozne[kto] and #lista < 25 then
			rozne[kto] = true
			table.insert(lista, co .. ": " .. opis)
		end
	end
	local n, najblizej, najKat, zakryty, czasU = 0, 1e9, 0, 0, 0
	local dalK = { 1e9, 0 }
	for nr, st in Katalog.STREFY do
		if STREFA ~= "" and not table.find(string.split(STREFA, ","), st.id) then continue end -- po kilka stref, bo wszystkie razem trwają ponad minutę
		local tlo = staryNowy("Folder")
		local b
		task.spawn(function() b = mod("RS/Crycket/Boisko").nowe(tlo, st.id) end) -- budowa oddaje klatki
		for _ = 1, 600 do if not b then tik(KL) end end
		b.pilka.m.Parent, b.cien.Parent = nil, nil
		-- przeszkody: wszystko, co wystaje z ziemi przy drodze kamery; siatki jako wierzchołki, bryły jako pudełka
		local pud, wie = {}, {}
		for _, d in tlo:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.95 then
				local p, r = BI * d.Position, d.Size.Magnitude / 2
				local em = rawget(d, "_em")
				if em then
					for i, w in em.em.w do
						local q = BI * (d.CFrame * ((w - em.sr) * (d.Size.X / em.roz.X)))
						if i % 3 == 0 and q.Y > 0.6 and q.Y < 18 and math.abs(q.X) < 34 and q.Z > -4 and q.Z < 78 then table.insert(wie, { q.X, q.Y, q.Z }) end
					end
				elseif math.abs(p.X) - r < 34 and p.Z + r > -6 and p.Z - r < 78 and p.Y + r > 0.8 and p.Y - r < 20 then
					table.insert(pud, { cf = d.CFrame:Inverse() * BR, h = d.Size / 2, p = p, r = (r + 3) ^ 2 })
				end
			end
		end
		local function kameraOk(o, opis, prev) -- kamera nie wchodzi w przeszkody ani pod ziemię, nie wyjeżdża z boiska i nie szarpie
			local cf, fov = o:kamera()
			local p = BI * cf.Position
			local gdzie = (" t %.2f: %.1f %.1f %.1f"):format(o.t, p.X, p.Y, p.Z)
			local blisko = 1e9
			local px, py, pz = p.X, p.Y, p.Z
			for _, x in pud do
				if (x.p.X - px) ^ 2 + (x.p.Y - py) ^ 2 + (x.p.Z - pz) ^ 2 > x.r then continue end
				local q = x.cf * p
				blisko = math.min(blisko, V3(math.max(0, math.abs(q.X) - x.h.X), math.max(0, math.abs(q.Y) - x.h.Y), math.max(0, math.abs(q.Z) - x.h.Z)).Magnitude)
			end
			local d2 = blisko * blisko
			for _, w in wie do
				local e = (w[1] - px) ^ 2 + (w[2] - py) ^ 2 + (w[3] - pz) ^ 2
				if e < d2 then d2 = e end
			end
			blisko = math.sqrt(d2)
			najblizej = math.min(najblizej, blisko)
			if blisko < 1.2 then zlicz("blisko", opis .. gdzie .. (" odległość %.2f"):format(blisko)) end
			if p.Y < 0.8 then zlicz("ziemia", opis .. gdzie) end
			if math.abs(p.X) > 29 or p.Z < 5 or p.Z > 71 then zlicz("poza", opis .. gdzie) end -- murawa sięga |x| = 32 i z = 74
			if prev then
				local kat = math.deg(math.acos(math.clamp(prev.LookVector:Dot(cf.LookVector), -1, 1))) * 20
				najKat = math.max(najKat, kat)
				if kat > 300 then zlicz("szarpie", opis .. gdzie .. (" %d st./s"):format(kat)) end
			end
			return cf, fov
		end
		local pety = {} -- cała piątka krainy: od miejsca po golu (start 1) każdy w każdej wielkości; inne starty zmieniają tylko początek, więc tam kolejne zwierzaki na zmianę w trzech wielkościach
		for _, p in Katalog.PETY do if p.strefa == st.id then table.insert(pety, p.id) end end
		task.spawn(Otw.przygotuj, st.id)
		for _, pet in pety do task.spawn(mod(sciezki.Zw).przygotuj, pet, "zwykly") end
		local tajny = Katalog.SEKRETNE[(nr - 1) % #Katalog.SEKRETNE + 1].id
		task.spawn(mod(sciezki.Zw).przygotuj, tajny, "zwykly")
		for _ = 1, 100 do tik(KL) end
		local ktory = nr
		for _, roz in { "small", "normal", "big", "huge", "colossal", "titanic", "galactic", "infinite", "beyond", "absolute", "ultimate", "sekretny" } do for start = 0, 3 do for _ = 1, if start == 1 and roz ~= "sekretny" then #pety elseif start == 1 or roz == "normal" or roz == "colossal" or roz == "infinite" or roz == "sekretny" then 1 else 0 do
			ktory += 1
			local pet = pety[ktory % #pety + 1]
			local op = { nr = nr, po = if start == 0 then false else PO_GOLU[(nr + 2 * start - 3) % #PO_GOLU + 1] } -- 0: panel admina, 1: ta strefa
			local r0 = prawdziwyZegar()
			local o = graj(Otw, if roz == "sekretny" then wynik(tajny, "zwykly", "huge", st.id) else wynik(pet, "zwykly", roz), op)
			czasU += prawdziwyZegar() - r0
			n += 1
			local opis = ("%s %s %s start %d"):format(st.id, if roz == "sekretny" then tajny else pet, roz, start)
			local prev
			local chwile = { { 1.40, "pilka" }, { o.CH.ladowanie + 0.2, "kapsula" }, { o.CH.awanse[o.klasa] + (if o.klasa == 1 then 0.45 else 0.22), "orb" }, { o.CH.kroki[2].t + 0.1, "banka" }, { o.CH.odsloniecie + 0.32, "bramkarz" }, { o.CH.powrot - 0.05, "zwierzak" } }
			while not o:ustaw(1 / 20) do
				tik(1 / 20)
				local cf, fov = kameraOk(o, opis, prev)
				prev = cf
				if chwile[1] and o.t >= chwile[1][1] then
					local co = table.remove(chwile, 1)[2]
					local br = bramkarz(nr)
					local gl = br.R.Head
					local glowa = {}
					for _, a in { -1.6, 1.6 } do for _, c in { 0, 2.4 } do for _, d in { -1.5, 1.5 } do table.insert(glowa, gl * V3(a, c, d)) end end end
					local gq = ekran(cf, fov, glowa)
					if co == "pilka" then -- zbliżenie: głowa i piłka między czarnymi pasami
						local sr = o:_tor(o.t)
						local q = ekran(cf, fov, { sr + V3(0, BD.RP, 0), sr - V3(0, BD.RP, 0) })
						if q[4] > 0.80 or gq[3] < -0.80 or gq[1] < -0.9 or gq[2] > 0.9 then zlicz(co, opis .. (" piłka do %.2f, głowa %.2f %.2f %.2f"):format(q[4], gq[1], gq[2], gq[3])) end
					elseif co == "kapsula" then
						local sr, pk = o.C + V3(0, 1.45, 0), {}
						for i = 0, 11 do table.insert(pk, sr + cf.RightVector * (1.45 * math.cos(i)) + cf.UpVector * (1.45 * math.sin(i))) end
						local q = ekran(cf, fov, pk)
						local d = ((o.C - cf.Position) * V3(1, 0, 1)).Magnitude
						dalK[1], dalK[2] = math.min(dalK[1], d), math.max(dalK[2], d)
						if d < 7 or d > 8.2 or (q[3] + q[4]) / 2 > -0.05 or q[3] < -0.98 or q[1] < -0.95 then zlicz(co, opis .. (" %.1f studa, %.2f %.2f %.2f %.2f"):format(d, q[1], q[2], q[3], q[4])) end
					elseif co == "orb" then -- po ostatnim awansie: cały w kadrze, duży i nad kapsułą
						local m, pk = o.kula.Kula.m, {}
						for i = 0, 11 do table.insert(pk, m.CFrame * V3(math.cos(i) * m.Size.X / 2, math.sin(i) * m.Size.X / 2, 0)) end
						local q = ekran(cf, fov, pk)
						if m.Transparency > 0.05 or q[1] < -0.95 or q[2] > 0.95 or q[4] > 0.98 or q[3] < -0.4 or q[4] - q[3] < 0.20 then zlicz(co, opis .. (" klasa %d: %.2f %.2f %.2f %.2f"):format(o.klasa, q[1], q[2], q[3], q[4])) end
					elseif co == "banka" then
						local m, pk = o.kula.Kula.m, {}
						for i = 0, 11 do table.insert(pk, m.CFrame * V3(math.cos(i) * m.Size.X / 2, math.sin(i) * m.Size.X / 2, 0)) end
						local q = ekran(cf, fov, pk)
						local z = ekran(cf, fov, punkty({ o.znak.m }, 0.45))
						if q[4] > 0.62 or z[4] > 0.61 or q[3] < -0.99 then zlicz(co, opis .. (" bańka %.2f %.2f pytajnik do %.2f"):format(q[3], q[4], z[4])) end
					else
						local q = ekran(cf, fov, ksztalt(o.pet.m))
						if co == "zwierzak" and (q[1] < -0.95 or q[2] > 0.95 or q[4] > 0.32 or q[3] < -0.98) then zlicz(co, opis .. (" %.2f %.2f %.2f %.2f"):format(q[1], q[2], q[3], q[4])) end
						local z = pokrycie(q, gq)
						zakryty = math.max(zakryty, z)
						if gq[1] < -1 or gq[2] > 1 or gq[4] > 1.02 or z > 0.5 then zlicz("bramkarz", opis .. " " .. co .. (" głowa %.2f %.2f %.2f %.2f, zakryta %.2f"):format(gq[1], gq[2], gq[3], gq[4], z)) end
					end
				end
			end
		end end end
		for _, p in Katalog.BOHATEROWIE do -- akt bohatera sam prowadzi kamerę; na końcu, żeby zegar i kołysanie poprzednich były takie jak zawsze
			task.spawn(mod(sciezki.Zw).przygotuj, p.id, "zwykly")
			for _ = 1, 30 do tik(KL) end
			local o = graj(Otw, wynik(p.id, "zwykly", p.rozmiar, st.id), { nr = nr })
			n += 1
			local prev
			while not o:ustaw(1 / 20) do
				tik(1 / 20)
				prev = kameraOk(o, st.id .. " " .. p.id .. " " .. p.rozmiar, prev)
			end
			sprawdz(o.CH.koniec <= 10.1, "scena bohatera za długa", st.id, p.id, o.CH.koniec)
		end
	end
	print(("KADRY: %d scen, kamera najbliżej przeszkody %.1f studa, najszybszy obrót %d st./s, kapsuła %.1f–%.1f studa od kamery, głowa bramkarza zakryta najwyżej w %d%%, start sceny %.2f ms"):format(n, najblizej, najKat, dalK[1], dalK[2], zakryty * 100, czasU / n * 1000))
	for _, x in lista do print("    " .. x) end
	for co, ile in zle do
		print(("  %-10s %d  %s"):format(co, ile, przyklady[co] or ""))
		sprawdz(ile == 0, "kadry: " .. co, ile)
	end
end

if CO == "" or CO == "popisy" then -- każdy zwierzak krainy w każdej wielkości od lądowania do zniknięcia: mieści się w kadrze i nie zasłania bramkarza, a własny popis jest ciągły
	local Otw = mod(sciezki.Otw)
	local zle, przyklady, n, lista = { kadr = 0, koniec = 0, bramkarz = 0, skacze = 0, ziemia = 0 }, {}, 0, {}
	local function zlicz(co, opis)
		zle[co] += 1
		przyklady[co] = przyklady[co] or opis
		local kto = co .. " " .. string.match(opis, "^%S+ %S+ %S+")
		if not lista[kto] and #lista < 25 then
			lista[kto] = true
			table.insert(lista, co .. ": " .. opis)
		end
	end
	local maks = { bok = 0, gora = -9, dol = 9, glowa = 0 }
	for nr, st in Katalog.STREFY do
		if STREFA ~= "" and not table.find(string.split(STREFA, ","), st.id) then continue end
		task.spawn(Otw.przygotuj, st.id)
		for _ = 1, 100 do tik(KL) end
		local wiersz = {}
		local kto = {}
		for _, p in Katalog.PETY do if p.strefa == st.id then table.insert(kto, p) end end
		for _, p in Katalog.SEKRETNE do table.insert(kto, p) end -- sekretne w każdej krainie
		for _, p in Katalog.BOHATEROWIE do table.insert(kto, p) end -- i bohaterowie filmu
		for _, p in kto do
			local naj = { 9, -9, 9, -9, 0 }
			for _, r in if p.rozmiar then { Katalog.wg.ROZMIARY[p.rozmiar] } else Katalog.ROZMIARY do
				local wariant = if (r.id == "galactic" or r.id == "small") and not p.bohater then "ruby" else "zwykly" -- wariant skraca czas na popis
				for _, w in { wariant, "zwykly" } do task.spawn(mod(sciezki.Zw).przygotuj, p.id, w) end
				for _ = 1, 30 do tik(KL) end
				ZEGAR = 5000 -- każda scena od tej samej chwili: kołysanie zwierzaka na ostatnim kadrze nie zależy wtedy od tego, co grało przed nią
				local o = graj(Otw, wynik(p.id, wariant, r.id, if p.rozmiar then st.id else nil), { nr = nr })
				for _ = 1, 40 do tik(KL) end
				o:ustaw(o.CH.odsloniecie - o.t - 0.02)
				o:ustaw(math.max(0, o.RAD - o.t)) -- akt bohatera zaczyna się od razu przy wieku
				local opis = p.id .. " " .. wariant .. " " .. r.id
				n += 1
				sprawdz(o.pet ~= nil, "zwierzak się nie zbudował", opis)
				if p.tajny then sprawdz(#o.CH.popis >= 6 and o.pop and o.pop.caly and o.CH.powrot - o.RAD > 4.4, "sekretny nie ma aktu", opis, #o.CH.popis) end
				local pod, najY = 0, -9
				for i = 2, #o.CH.popis do sprawdz(o.CH.popis[i][1] > o.CH.popis[i - 1][1], "chwile popisu nie po kolei", opis) end
				local prev, bylS = nil, nil
				while o.t < o.CH.powrot - 0.07 do
					o:ustaw(1 / 20)
					if o.t > o.CH.powrot - 0.03 then break end
					local cf, fov = o:kamera()
					if p.bohater and (not o.stanP or o.stanP.ukryty or o.stanP.y < -0.01) then prev = nil continue end -- jeszcze go nie ma albo dopiero wschodzi zza ziemi
					local ks = ksztalt(o.pet.m[1].Transparency < 0.9 and o.pet.m or o.petZ and o.petZ.m or o.pet.m)
					if p.id == "aksolotl" then -- nurkuje: liczy się tylko to, co wystaje nad murawę
						local nad = {}
						for _, x in ks do if x.Y >= o.y then table.insert(nad, x) end end
						if #nad == 0 then pod += 1 / 20 end
						ks = nad
					end
					najY = math.max(najY, o.stanP and o.stanP.y or 0)
					if #ks == 0 then prev = nil continue end
					local q = ekran(cf, fov, ks)
					local t = (" t %.2f: %.2f %.2f %.2f %.2f"):format(o.t, q[1], q[2], q[3], q[4])
					local popis = o.t > o.RAD
					if p.bohater and o.t < o.KONF + 0.20 then popis = false end -- wcześniej gra kamera: pingwin nadchodzi z daleka, a sylwetka damy wystaje z kadru
					local bliz = p.bohater and o.pop.zblizenie
					if bliz and o.t - o.RAD > bliz[1] and o.t - o.RAD < bliz[2] then -- zapowiedziane zbliżenie: ręce i nogi mogą wystawać, ale twarz jest cała i nic jej nie zasłania
						popis = false
						local glowa, twarz, inne = {}, {}, {}
						for _, m in o.pet.m do if m.Name == "Glowa" or m.Name == "Szczeka" then table.insert(glowa, m) else table.insert(inne, m) end end
						local g = ekran(cf, fov, ksztalt(glowa))
						if g[1] < -0.95 or g[2] > 0.95 or g[3] < -0.95 or g[4] > 0.98 then zlicz("kadr", opis .. (" t %.2f: głowa w zbliżeniu %.2f %.2f %.2f %.2f"):format(o.t, g[1], g[2], g[3], g[4])) end
					end
					if popis then
						naj[1], naj[2], naj[3], naj[4] = math.min(naj[1], q[1]), math.max(naj[2], q[2]), math.min(naj[3], q[3]), math.max(naj[4], q[4])
						if q[1] < -0.98 or q[2] > 0.98 or q[3] < -1 or q[4] > 0.72 then zlicz("kadr", opis .. t) end -- w skoku wolno wejść pod napisy, ale nie w liczbę
						local gl = bramkarz(nr).R.Head
						local g = {}
						for _, a in { -1.6, 1.6 } do for _, c in { 0, 2.4 } do for _, d in { -1.5, 1.5 } do table.insert(g, gl * V3(a, c, d)) end end end
						local z = pokrycie(q, (ekran(cf, fov, g)))
						if p.bohater and z > 0.5 then -- bohater bierze bramkarza w objęcia albo wozi go przed sobą, więc liczy się to, co naprawdę stoi między jego twarzą a kamerą
							local tw = {}
							for _, a in { -1.1, 0, 1.1 } do for _, c in { 0.4, 1.2, 2 } do table.insert(tw, gl * V3(a, c, 0) + (cf.Position - gl.Position).Unit * 1.6) end end
							z = zakrycie(cf.Position, tw, o.pet.m)
						end
						bylS = if z > 0.5 then (bylS or 0) + 1 / 20 else 0 -- przelot przed bramkarzem jest w porządku, stanie przed nim nie; sekretny smok może go zasłonić rozpostartymi skrzydłami
						naj[5] = math.max(naj[5], z)
						if bylS > (if p.tajny then 1.3 else 0.40) then zlicz("bramkarz", opis .. t .. (" zakryty %.2f"):format(z)) end
						local sr = o.pet.w.Tulow
						if prev and (sr.Position - prev.Position).Magnitude > 1.6 * o.kk ^ 0.92 then zlicz("skacze", opis .. t .. (" o %.2f, u %.2f, od %.2f, v %.2f"):format((sr.Position - prev.Position).Magnitude, o.stanP and o.stanP.u or -1, o.popOd or -1, o.popV or -1)) end
						if p.id ~= "aksolotl" and (sr.Position.Y - o.y) < 0.1 * o.kk then zlicz("ziemia", opis .. t) end
						prev = sr
					end
				end
				if p.tajny or p.bohater then -- akt zrobił swoje i skończył się w zerze: zwierzak stoi zwyczajnie, we własnej wielkości
					local x = o.stanP
					sprawdz(x and math.abs(x.x) + math.abs(x.y) + math.abs(x.z) + math.abs(x.g) + math.abs(x.poch) + math.abs(x.razy - 1) + math.abs(x.odj) + math.abs(x.kc) + math.abs(x.kg) + (x.sk - Vector3.one).Magnitude + math.abs(x.fov) / 10 < 0.06, "akt nie kończy się w zerze", opis, x and x.x, x and x.y, x and x.z, x and x.g, x and x.razy)
					if p.id == "aksolotl" then sprawdz(pod > 0.2 and pod < 1.2, "aksolotl nie znika pod murawą na chwilę", opis, pod) end
					sprawdz(p.bohater or (najY > 0.8) == (table.find({ "aksolotl", "zacmienie", "motyl" }, p.id) ~= nil), "wysokość aktu", opis, najY) -- ci trzej latają, reszta zostaje przy ziemi
				end
				local cf, fov = o:kamera()
				local q = ekran(cf, fov, ksztalt(o.pet.m))
				if q[1] < -0.95 or q[2] > 0.95 or q[4] > (if p.tajny then 0.36 else 0.34) or q[3] < -0.98 then zlicz("koniec", opis .. (" %.2f %.2f %.2f %.2f"):format(q[1], q[2], q[3], q[4])) end
				o:usun()
			end
			table.insert(wiersz, ("%s %.2f…%.2f, %.2f…%.2f, głowa %d%%"):format(p.id, naj[1], naj[2], naj[3], naj[4], naj[5] * 100))
			maks.glowa = math.max(maks.glowa, naj[5])
		end
		print("  " .. st.id .. ": " .. table.concat(wiersz, "; "))
	end
	for i = 1, #lista do print("    " .. lista[i]) end
	print(("POPISY: %d scen, głowa bramkarza zakryta w przelocie najwyżej w %d%%"):format(n, maks.glowa * 100))
	for co, ile in zle do
		print(("  %-10s %d  %s"):format(co, ile, przyklady[co] or ""))
		sprawdz(ile == 0, "popisy: " .. co, ile)
	end
end

if CO == "" or CO == "zagrody" then
	local CZ = tonumber(STREFA:match("^(%d)/3$")) -- 1: sześć pełnych zagród, napisy, koszt i jazda świata; 2: wielkości i dwadzieścia kolosalnych; 3: olbrzymy; bez numeru wszystko
	local function cz(n) return CZ == nil or CZ == n end
	scenaKotow.Parent = nil -- bramkarze z poprzednich części stoją w zerze świata
	local Zag, Zw = mod(sciezki.Zag), mod(sciezki.Zw)
	local dom = Instance.new("Folder")
	dom.Parent = workspace
	Swiat.kotwicz(1)
	local ROZ = { "small", "normal", "normal", "normal", "big", "normal", "huge", "normal", "small", "colossal" }
	local GATUNKI = table.clone(Katalog.PETY) -- także zwierzaki z kuli za Robux
	for _, id in { "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune" } do
		sprawdz(Katalog.wg.PETY[id] ~= nil, "zwierzaka z kuli nie ma w Katalog.wg.PETY", id)
		if Katalog.wg.PETY[id] and not table.find(GATUNKI, Katalog.wg.PETY[id]) then table.insert(GATUNKI, Katalog.wg.PETY[id]) end
	end
	local function lista(nr, ile, kolosy) -- TITANIC, GALACTIC i INFINITE mają niżej osobną próbę (olbrzymy)
		local w = {}
		for i = 1, ile do w[i] = { uid = nr .. "_" .. i, id = GATUNKI[(i * 5 + nr) % #GATUNKI + 1].id, wariant = Katalog.WARIANTY[(i + nr) % #Katalog.WARIANTY + 1].id, rozmiar = if i <= kolosy then "colossal" else ROZ[(i + nr) % 9 + 1], dochod = 1000 * i } end
		return w
	end
	for _, p in GATUNKI do for _, w in Katalog.WARIANTY do task.spawn(Zw.przygotuj, p.id, w.id) end end
	for _ = 1, 100 do tik(KL) end
	-- Prawdziwy kształt, a nie koło o promieniu r: obrys zwierzaka z góry (otoczka wypukła jego wierzchołków) w układzie zagrody.
	-- Od TITANIC zwierzak jest szerszy od zagrody, więc liczy się to, co ma nisko: wobec płotka i małych do wzrostu kotka (KOTEK), a wobec drugiego olbrzyma do połowy wysokości (głowy i uszy są nad resztą).
	local KOTEK, ZA_PLOT = 6, 2.1 -- ZA_PLOT: połowa pasa między zagrodami
	local function obrys(p, inv, gora) -- → otoczka { {x, z}, … }, najdalej w X, najdalej w Z; gora: tylko wierzchołki poniżej
		local pkt, mx, mz = {}, 0, 0
		for _, m in p.z.m do
			local cf = inv * m.CFrame
			local w, k, ky = wierzcholki(m)
			for _, v in w do
				local q = cf * V3(v.X * k, v.Y * ky, v.Z * k)
				if gora and q.Y > gora then continue end
				table.insert(pkt, { q.X, q.Z })
				mx, mz = math.max(mx, math.abs(q.X)), math.max(mz, math.abs(q.Z))
			end
		end
		table.sort(pkt, function(a, b) return if a[1] == b[1] then a[2] < b[2] else a[1] < b[1] end)
		local h = {}
		for _, kier in { 1, -1 } do
			local od = #h
			for i = if kier == 1 then 1 else #pkt, if kier == 1 then #pkt else 1, kier do
				local q = pkt[i]
				while #h >= od + 2 and (h[#h][1] - h[#h - 1][1]) * (q[2] - h[#h - 1][2]) - (h[#h][2] - h[#h - 1][2]) * (q[1] - h[#h - 1][1]) <= 0 do table.remove(h) end
				table.insert(h, q)
			end
			table.remove(h)
		end
		return h, mx, mz
	end
	local function wchodzi(a, b) -- o ile trzeba rozsunąć dwa obrysy (studa)
		local naj = 1e9
		for _, h in { a, b } do
			for i, p in h do
				local q = h[i % #h + 1]
				local nx, nz = q[2] - p[2], p[1] - q[1]
				local d = math.sqrt(nx * nx + nz * nz)
				if d < 1e-6 then continue end
				local a0, a1, b0, b1 = 1e9, -1e9, 1e9, -1e9
				for _, v in a do local x = (v[1] * nx + v[2] * nz) / d a0, a1 = math.min(a0, x), math.max(a1, x) end
				for _, v in b do local x = (v[1] * nx + v[2] * nz) / d b0, b1 = math.min(b0, x), math.max(b1, x) end
				naj = math.min(naj, a1 - b0, b1 - a0)
				if naj <= 0 then return 0 end
			end
		end
		return naj
	end
	math.randomseed(11) -- zwierzaki chodzą losowo: stały los daje za każdym razem ten sam wynik
	local function zmierz(z, nr, w) -- w: { gleb, wzgl, par, prob, plot, tlok }
		local inv = (Swiat.lobby() * LD.ZAGRODY[nr].cf):Inverse()
		local ob, polowa = {}, {}
		for i, p in z.p do
			local h, mx, mz = obrys(p, inv, if p.duzy then KOTEK else nil)
			ob[i] = h
			if p.duzy then polowa[i] = obrys(p, inv, p.z.wys / 2) end
			w.plot = math.max(w.plot, mx - LD.ZAGRODY[nr].szer / 2 - (if p.duzy then ZA_PLOT else 0), mz - LD.ZAGRODY[nr].gl / 2)
		end
		w.prob += 1
		local naj = 0
		for i = 1, #ob do for j = i + 1, #ob do
			local d = if polowa[i] and polowa[j] then wchodzi(polowa[i], polowa[j]) else wchodzi(ob[i], ob[j])
			local r = d / math.min(z.p[i].r, z.p[j].r)
			w.gleb, w.wzgl, naj = math.max(w.gleb, d), math.max(w.wzgl, r), math.max(naj, r)
			if r > 0.15 then w.par += 1 end
		end end
		if naj > 0.45 then w.tlok += 1 end
	end
	local function pomiar() return { gleb = 0, wzgl = 0, par = 0, prob = 0, plot = -1e9, tlok = 0 } end
	-- W pełnej zagrodzie para potrafi na chwilę zajść na siebie uchem albo ogonem (42 przebiegi z różnym losem: 6 zagród na 294, najwyżej 75% promienia),
	-- więc pojedyncza taka chwila jest w porządku; błędem jest tłok, który trwa, albo zwierzak w zwierzaku.
	local function luzno(w) return w.wzgl < 0.9 and w.tlok <= 2 and w.par / w.prob < 1 and w.plot < 0.1 end
	local function opis(w) return ("obrysy wchodzą w siebie najwyżej na %.2f studa (%.0f%% promienia), wyraźnie średnio %.2f pary naraz, za linię płotka %.2f studa"):format(w.gleb, w.wzgl * 100, w.par / w.prob, math.max(0, w.plot)) end
	-- 1: nowy zwierzak, gdy nikt nie liczy zagród (gracz jest na boisku)
	if cz(1) then
	local g = Zag.nowa(dom, LD.ZAGRODY[2])
	g:pety(lista(2, 1, 0))
	for _ = 1, 10 do tik(KL) end
	local function wZerze()
		local n = 0
		for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and d.Position.Magnitude < 6 then n += 1 end end
		return n
	end
	print("ZWIERZAK W ZERZE ŚWIATA przed pierwszym ustaw: " .. wZerze() .. " części")
	sprawdz(wZerze() == 0, "nowy zwierzak stoi w punkcie 0, 0, 0, czyli na boisku")
	g:usun()
	do -- zmiana zarobku: ten sam zwierzak zostaje na miejscu, zmienia się tylko napis; bez `dochod` liczy go klient
		local z = Zag.nowa(dom, LD.ZAGRODY[2])
		cam.ViewportSize = { X = 667, Y = 375 }
		cam.CFrame = Swiat.lobby() * LD.ZAGRODY[2].cf * CFrame.lookAt(V3(0, 12, -LD.ZAGRODY[2].gl / 2 - 20), V3(0, 4, -LD.ZAGRODY[2].gl / 2 + 8))
		local zegar = 0
		local function stan(d, drugi) -- drugi zwierzak mógłby zasłonić napis pierwszego, więc jest tylko na początku
			z:pety({ { uid = "a", id = "panda", wariant = "zwykly", rozmiar = "normal", dochod = d }, if drugi then { uid = "b", id = "krolik", wariant = "gold", rozmiar = "big" } else nil })
			for _ = 1, 40 do
				tik(KL)
				zegar += 0.05
				z:ustaw(zegar, KL)
			end
		end
		local function kto(uid) for _, p in z.p do if p.uid == uid then return p end end return nil end
		stan(5, true)
		sprawdz(kto("b").zarobek == "+" .. Wzory.dochod("krolik", "gold", "big") .. "/s", "zarobek bez serwera", kto("b").zarobek)
		stan(5)
		local p, model = kto("a"), kto("a").z
		sprawdz(p.zarobek == "+5/s" and p.napis ~= nil, "zarobek z serwera", p.zarobek)
		local szer, napis = p.szer, p.napis
		stan(2500000)
		p = kto("a")
		sprawdz(#z.p == 1 and p.z == model, "zmiana zarobku postawiła zwierzaka od nowa")
		sprawdz(p.zarobek == "+2.5M/s" and p.szer > szer, "napis po zmianie zarobku", p.zarobek)
		sprawdz(p.napis ~= nil and p.napis ~= napis and napis.at.Parent == nil and string.find(p.napis.n.Text, "2.5", 1, true) ~= nil, "stary napis został po zmianie zarobku")
		z:usun()
	end
	do -- najcięższa zagroda: kitsune ma 26 części
		for _, id in { "tygrys", "kitsune" } do
			local n, tr = 0, 0
			for _, m in Zw.nowy(id, "zwykly", 1).m do
				n += 1
				tr += #rawget(m, "_em").em.t
			end
			print(("  20 × %s: %d części, %d trójkątów"):format(id, 20 * n, 20 * tr))
		end
	end
	end
	-- 2: sześć pełnych zagród
	local kam = Swiat.lobby()
	local zag = {}
	for nr = 1, if cz(1) then 6 else 0 do
		zag[nr] = Zag.nowa(dom, LD.ZAGRODY[nr])
		zag[nr]:pety(lista(nr, 20, ({ 0, 3, 5, 0, 10, 20 })[nr]))
	end
	for _ = 1, 60 do tik(KL) end
	local t = 0
	local function klatki(n, dt)
		local s = prawdziwyZegar()
		for _ = 1, n do
			t += dt
			for _, z in zag do z:ustaw(t, dt) end
		end
		return (prawdziwyZegar() - s) / n * 1000
	end
	cam.ViewportSize = { X = 1280, Y = 592 }
	local bylo, droga, zach, poza, ruszyl = {}, {}, 0, 0, 0
	for nr, z in zag do
		cam.CFrame = Swiat.lobby() * LD.ZAGRODY[nr].cf * CFrame.lookAt(V3(0, 14, -LD.ZAGRODY[nr].gl / 2 - 16), V3())
		sprawdz(#z.p == 20, "nie wszystkie zwierzaki", nr, #z.p)
		local najgorzej, ks = 0, pomiar()
		local d = {}
		for i, p in z.p do d[i] = { p.x, p.y, 0 } end
		for k = 1, 60 * 40 do
			t += KL
			z:ustaw(t, KL)
			if k > 300 then
				for i, p in z.p do
					d[i][3] += math.sqrt((p.x - d[i][1]) ^ 2 + (p.y - d[i][2]) ^ 2)
					d[i][1], d[i][2] = p.x, p.y
					if math.abs(p.x) + p.r > z.hx + 0.02 or math.abs(p.y) + p.r > z.hz + 0.02 then poza += 1 end
					if k % 20 == 0 then
						for j = i + 1, #z.p do
							local q = z.p[j]
							najgorzej = math.max(najgorzej, (p.r + q.r - math.sqrt((p.x - q.x) ^ 2 + (p.y - q.y) ^ 2)) / math.min(p.r, q.r))
						end
					end
				end
			end
			if k > 300 and k % 150 == 0 then zmierz(z, nr, ks) end
			if k <= 300 then for i, p in z.p do d[i][1], d[i][2] = p.x, p.y end end
		end
		local suma, malo = 0, 0
		for i = 1, #z.p do
			suma += d[i][3]
			if d[i][3] < 2 then malo += 1 end
		end
		print(("  zagroda %d: skala %.2f, średnio %.1f studa na 35 s, prawie stoi %d z 20, najgłębiej wchodzą w siebie na %.0f%% promienia"):format(nr, z.sc, suma / #z.p, malo, najgorzej * 100))
		print("    " .. opis(ks))
		sprawdz(luzno(ks), "obrysy wchodzą w siebie albo za płotek", opis(ks))
		sprawdz(najgorzej < 0.5, "zwierzaki wchodzą w siebie", nr, najgorzej)
		if nr == 6 then -- dwadzieścia kolosalnych: w pełnej wielkości i nikt nie stoi zaklinowany
			sprawdz(z.sc * Katalog.wg.ROZMIARY.colossal.wZagrodzie > 0.82 * 3.3, "kolosalne są za małe", z.sc) -- w studach: 3.3 to ich wielkość przed powiększeniem zwierzaków, 0.82 dawny próg
			sprawdz(malo == 0, "kolosalne nie mają jak chodzić", malo)
		end
	end
	local najszerszy = Katalog.PETY[1].id
	for _, p in GATUNKI do if Zw.dane(p.id).r > Zw.dane(najszerszy).r then najszerszy = p.id end end
	if cz(2) then -- wielkości: NISKO zgadza się z modelem w ruchu, każda następna jest wyraźnie większa, a ULTIMATE stoi łapami w zagrodzie
		local dalej, krok, wszyscy, bohater = 0, 1e9, table.clone(GATUNKI), ""
		for _, p in Katalog.BOHATEROWIE do table.insert(wszyscy, p) end -- bohater ma jedną wielkość, ale jego miara też ma być prawdziwa
		for _, g in wszyscy do
			local z, nis = Zw.nowy(g.id, "zwykly", 1), 0
			local w = { id = g.id, z = z }
			for i = 0, 30 do
				z:ustaw(CFrame.new(), { t = i * 0.37, bieg = i % 2, faza = i * 0.13, skok = 0 })
				local h = obrys(w, CFrame.new(), 0.8)
				for _, q in h do nis = math.max(nis, math.sqrt(q[1] ^ 2 + q[2] ^ 2)) end
			end
			z:usun()
			sprawdz(nis <= Zag.nisko(g.id) + 0.04, "NISKO w Zagroda.luau za małe", g.id, nis, Zag.nisko(g.id))
			if g.bohater then bohater ..= (" %s %.2f"):format(g.id, nis) continue end -- przychodzi zawsze w jednej wielkości, więc dalsze go nie dotyczą
			dalej = math.max(dalej, Zag.nisko(g.id) * Zag.wielkosc("ultimate", g.id))
			for i = 2, #Katalog.ROZMIARY do krok = math.min(krok, Zag.wielkosc(Katalog.ROZMIARY[i].id, g.id) / Zag.wielkosc(Katalog.ROZMIARY[i - 1].id, g.id)) end
		end
		print(("  wielkości: ULTIMATE sięga nisko najdalej %.1f studa od środka, następna wielkość jest co najmniej %.2f raza większa; bohaterowie nisko:%s"):format(dalej, krok, bohater))
		sprawdz(dalej <= LD.ZAGRODY[1].szer / 2 + ZA_PLOT and krok > 1.035, "wielkości olbrzymów", dalej, krok)
		-- zwykła zagroda: kilka zwierzaków, w pełnej wielkości; w tłoku kolejność wielkości zostaje, a HUGE jest co najmniej dwa razy większy od zwykłego
		for _, q in { { "kilka", { ultimate = 1, huge = 1, normal = 4 }, 0.99 }, { "kilka różnych", { colossal = 1, huge = 1, big = 2, normal = 3, small = 1 }, 0.99 }, { "same HUGE", { huge = 14, big = 3, normal = 3 }, 0 }, { "wszystkie wielkości", { ultimate = 1, absolute = 1, beyond = 1, infinite = 1, galactic = 1, titanic = 1, colossal = 3, huge = 4, big = 3, normal = 4, small = 1 }, 0 } } do
			local w, z = {}, Zag.nowa(dom, LD.ZAGRODY[2])
			for _, r in Katalog.ROZMIARY do for i = 1, q[2][r.id] or 0 do table.insert(w, { uid = r.id .. i, id = "krolik", wariant = "zwykly", rozmiar = r.id }) end end
			z:pety(w)
			for _ = 1, 40 do tik(KL) end
			local k = {}
			for _, p in z.p do k[p.rozmiar] = p.z.k end
			local bylo, o = 0, {}
			for _, r in Katalog.ROZMIARY do if k[r.id] then
				sprawdz(k[r.id] > 1.1 * bylo, "w tłoku kolejność wielkości się zaciera", q[1], r.id, k[r.id], bylo)
				bylo = k[r.id]
				table.insert(o, ("%s %.1f"):format(r.id, k[r.id]))
			end end
			print(("  %s: %s"):format(q[1], table.concat(o, ", ")))
			sprawdz(k.huge >= 2 * k.normal and z.sc >= q[3], "HUGE wygląda jak zwykły albo olbrzym bez powodu zmalał", q[1], k.huge, k.normal, z.sc)
			z:usun()
		end
	end
	for _, naj in if cz(2) then { najszerszy, "tygrys", "kitsune" } else {} do -- najgorsze przypadki: dwadzieścia kolosalnych z najszerszego gatunku, z najdłuższym ogonem i z największą liczbą części
		local w = {}
		for i = 1, 20 do w[i] = { uid = "n" .. i, id = naj, wariant = "zwykly", rozmiar = "colossal" } end
		local z = Zag.nowa(dom, LD.ZAGRODY[1])
		z:pety(w)
		for _ = 1, 60 do tik(KL) end
		cam.CFrame = Swiat.lobby() * LD.ZAGRODY[1].cf * CFrame.lookAt(V3(0, 14, -LD.ZAGRODY[1].gl / 2 - 16), V3())
		local od, dr, wsobie, ks = {}, {}, 0, pomiar()
		for k = 1, 60 * 40 do
			t += KL
			z:ustaw(t, KL)
			if k > 300 and k % 150 == 0 then zmierz(z, 1, ks) end
			for i, p in z.p do
				if k > 300 then dr[i] = (dr[i] or 0) + math.sqrt((p.x - od[i][1]) ^ 2 + (p.y - od[i][2]) ^ 2) end
				od[i] = { p.x, p.y }
				if k > 300 and k % 20 == 0 then for j = i + 1, #z.p do
					local q = z.p[j]
					wsobie = math.max(wsobie, (p.r + q.r - math.sqrt((p.x - q.x) ^ 2 + (p.y - q.y) ^ 2)) / p.r)
				end end
			end
		end
		table.sort(dr)
		print("    " .. opis(ks))
		sprawdz(luzno(ks), "obrysy wchodzą w siebie albo za płotek", opis(ks))
		print(("  20 × %s colossal (promień %.1f): skala %.2f, najmniej ruchliwy przeszedł %.1f studa, najgłębiej wchodzą w siebie na %.0f%% promienia"):format(naj, z.p[1].r, z.sc, dr[1], wsobie * 100))
		sprawdz(#z.p == 20 and z.sc * Katalog.wg.ROZMIARY.colossal.wZagrodzie > 2.38 and dr[1] > 2 and wsobie < 0.5, "dwadzieścia największych", #z.p, z.sc, dr[1], wsobie)
		z:usun()
	end
	sprawdz(poza == 0, "zwierzak wystaje za płotek", poza)
	-- olbrzymy (TITANIC, GALACTIC, ULTIMATE) razem ze zwykłymi: nikt nie wychodzi za płot ani nie stoi w innym, wejście zostaje wolne, a zwykłe nie są małe (sześć olbrzymów w pełnej zagrodzie to najgorszy przypadek)
	for _, q in if cz(3) then { { "krolik", "różne" }, { "cerber", "najszerszy gatunek" } } else {} do
		local w = {}
		for r, ile in { ultimate = 1, galactic = 2, titanic = 3, normal = 14 } do
			for i = 1, ile do w[#w + 1] = { uid = r .. i, id = if q[1] == "cerber" and r ~= "normal" then "cerber" else GATUNKI[(#w * 5) % #GATUNKI + 1].id, wariant = "zwykly", rozmiar = r } end
		end
		local z = Zag.nowa(dom, LD.ZAGRODY[2])
		z:pety(w)
		for _ = 1, 60 do tik(KL) end
		cam.CFrame = Swiat.lobby() * LD.ZAGRODY[2].cf * CFrame.lookAt(V3(0, 14, -LD.ZAGRODY[2].gl / 2 - 16), V3())
		local ks, wejscie, plot, od, dr, malo, zwykly, olbrzym = pomiar(), 1e9, 0, {}, {}, 0, 1e9, 0
		for k = 1, 60 * 40 do
			t += KL
			z:ustaw(t, KL)
			if k > 300 and k % 150 == 0 then zmierz(z, 2, ks) end
			for i, p in z.p do
				if k > 300 then
					dr[i] = (dr[i] or 0) + math.sqrt((p.x - od[i][1]) ^ 2 + (p.y - od[i][2]) ^ 2)
					local za = if p.duzy then ZA_PLOT + 1 else 0 -- 1: PLOT i zaokrąglenie
					if math.abs(p.x) + p.r > z.hx + 0.02 + za or math.abs(p.y) + p.r > z.hz + 0.02 then plot += 1 end
					if p.rozmiar == "ultimate" then wejscie = math.min(wejscie, p.y - p.r + z.hz) end
				end
				od[i] = { p.x, p.y }
				if p.rozmiar == "normal" then zwykly = math.min(zwykly, p.z.k) elseif p.rozmiar == "ultimate" then olbrzym = p.z.k end
			end
		end
		for _, d in dr do if d < 2 then malo += 1 end end
		print(("  olbrzymy, %s: ULTIMATE %.2f, zwykły %.2f, przed największym zostaje co najmniej %.1f studa wolnego wejścia, prawie stoi %d z 20"):format(q[2], olbrzym, zwykly, wejscie, malo))
		print("    " .. opis(ks))
		sprawdz(#z.p == 20 and plot == 0 and luzno(ks), "olbrzymy za płotkiem albo w sobie", #z.p, plot, opis(ks))
		sprawdz(zwykly > 1.05 and olbrzym > 5.4, "olbrzymy: wielkości", zwykly, olbrzym)
		sprawdz(wejscie > 6, "największy zatyka wejście", wejscie)
		z:usun()
	end
	if cz(1) then -- napisy z zarobkiem: dobry tekst, tuż nad głową, bez nakładania się na ekranie; z daleka i na czas skilla znikają
		local function widoczne()
			local w = {}
			for nr, z in zag do for _, p in z.p do if p.napis and p.napis.jest then table.insert(w, { nr = nr, p = p }) end end end
			return w
		end
		cam.ViewportSize = { X = 667, Y = 375 }
		for _, q in { { "przed bramą", LD.ZAGRODY[3].cf.X, -30, -6, 4 }, { "w zagrodzie", LD.ZAGRODY[6].cf.X, 6, 30, 6 }, { "przed skrajną", LD.ZAGRODY[1].cf.X, -30, -6, 4 } } do
			cam.CFrame = Swiat.lobby() * CFrame.lookAt(V3(q[2], 12, LD.PRZED + q[3]), V3(q[2], 4.2, LD.PRZED + q[4]))
			local zachodza, suma, zmian, byly = 0, 0, 0, {}
			local nazw, zachN, zmianN, bylyN = 0, 0, 0, {}
			for k = 1, 60 * 20 do
				klatki(1, KL)
				if k % 30 ~= 0 then continue end
				local w, sa = widoczne(), {}
				suma += #w
				local stud = 375 / 2 / math.tan(math.rad(25))
				for i, a in w do
					local p = a.p
					sa[p] = true
					if not byly[p] then zmian += 1 end
					local g = zag[a.nr]
					local at = p.napis.at.CFrame.Position
					sprawdz(p.zarobek == "+" .. require(wezel("RS/Crycket/Liczby")).skrot(p.dochod or Wzory.dochod(p.id, p.wariant, p.rozmiar)) .. "/s", "tekst napisu", p.zarobek)
					sprawdz(math.abs(at.X - p.x) < 0.01 and math.abs(at.Z - p.y) < 0.01 and at.Y > math.min(p.z.wys, 12) and at.Y < p.z.wys + 0.6 + p.skok, "napis nie stoi nad głową", at, p.z.wys)
					local e = cam.CFrame:PointToObjectSpace(Swiat.lobby() * g.miejsce * at)
					e += V3(0, 0, mod("RS/Crycket/Zwierzaki/Zarobki").przed(p)) -- u wysokich napis wisi przed zwierzakiem
					a.x, a.y, a.w, a.h = e.X * stud / -e.Z, -e.Y * stud / -e.Z, p.szer * p.napis.px / 2, 3.5 * p.napis.px
					sprawdz(p.napis.px >= 1.5 and p.napis.px <= 2.5, "wielkość liter na telefonie", p.napis.px)
					for j = 1, i - 1 do
						local b = w[j]
						if math.abs(a.x - b.x) < 0.7 * (a.w + b.w) and math.abs(a.y - b.y) < 0.7 * (a.h + b.h) then zachodza += 1 end
					end
				end
				byly = sa
				-- nazwa nad zarobkiem: prawdziwa, w barwie rzadkości, nie wchodzi na żaden inny napis
				local saN, pola = {}, {}
				for _, a in w do
					local p, n = a.p, a.p.napis
					local px = n.px
					table.insert(pola, { p, false, a.x, a.y - 3.5 * px, a.w, 3.5 * px })
					if not n.nazwa then continue end
					saN[p] = true
					nazw += 1
					if not bylyN[p] then zmianN += 1 end
					local kat = mod("RS/Crycket/Katalog")
					sprawdz(n.t.Visible and n.t.Text == string.upper(kat.wg.PETY[p.id].nazwa), "nazwa zwierzaka", n.t.Text, p.id)
					local k, c = kat.RZADKOSCI[Wzory.rzadkoscPeta(p.id, p.wariant, p.rozmiar)].kolor, n.t.TextColor3
					sprawdz(math.abs(c.R - k.R) + math.abs(c.G - k.G) + math.abs(c.B - k.B) <= 0.46, "barwa nazwy", p.id)
					sprawdz(n.pn >= 1.5 and n.pn <= px, "litery nazwy większe od zarobku", n.pn, px)
					local gora = n.wys * (0.5 + n.b.SizeOffset.Y) -- góra pola nad punktem napisu
					local srodek = gora - 6.25 * n.pn
					sprawdz(math.abs(srodek - (8 * px + 3.5 * n.pn)) < 0.01 and math.abs(gora - n.wys + 2.75 * px) < 0.01, "miejsce nazwy albo zarobku w polu", srodek, px, n.pn)
					table.insert(pola, { p, true, a.x, a.y - srodek, p.szerN * n.pn / 2, 3.5 * n.pn })
				end
				bylyN = saN
				for i, a in pola do for j = 1, i - 1 do
					local b = pola[j]
					if a[1] ~= b[1] and (a[2] or b[2]) and math.abs(a[3] - b[3]) < 0.7 * (a[5] + b[5]) and math.abs(a[4] - b[4]) < 0.7 * (a[6] + b[6]) then zachN += 1 end
				end end
			end
			print(("  napisy %s: średnio %.0f, wyraźnie zachodzi na siebie %.2f pary naraz, nowych na sekundę %.1f"):format(q[1], suma / 40, zachodza / 40, zmian / 20))
			sprawdz(suma / 40 >= q[5] and suma / 40 <= 40, "ile napisów", suma / 40)
			sprawdz(zachodza / 40 < 0.5, "napisy zachodzą na siebie", zachodza / 40)
			print(("    nazwy: średnio %.1f (%.0f%% widocznych napisów), zachodzi %.2f pary naraz, nowych na sekundę %.1f"):format(nazw / 40, 100 * nazw / suma, zachN / 40, zmianN / 20))
			sprawdz(nazw >= 0.4 * suma, "za mało nazw", nazw, suma)
			sprawdz(zachN / 40 < 0.5, "nazwa zachodzi na inny napis", zachN / 40)
		end
		Zag.bezNapisow()
		sprawdz(#widoczne() == 0, "napisy zostały na czas skilla")
		klatki(1, KL)
		sprawdz(#widoczne() > 0, "napisy nie wróciły po skillu")
		cam.CFrame = Swiat.lobby() * CFrame.lookAt(V3(0, 12, -40), V3(0, 4.2, -10))
		klatki(20, KL)
		sprawdz(#widoczne() == 0, "z daleka widać napisy", #widoczne())
		cam.ViewportSize = { X = 1280, Y = 592 }
	end
	if cz(1) then
	-- 3: koszt
	local L = Swiat.lobby()
	cam.CFrame = L * CFrame.lookAt(V3(0, 16, LD.PRZED - 14), V3(0, 3, LD.PRZED + 13))
	klatki(30, KL)
	print(("KOSZT sześciu zagród po 20: przed zagrodami %.3f ms na klatkę"):format(klatki(600, KL)))
	cam.CFrame = L * CFrame.lookAt(V3(0, 16, -20), V3(0, 3, LD.PRZED + 13))
	klatki(30, KL)
	print(("  z drugiego końca placu %.3f ms"):format(klatki(600, KL)))
	cam.CFrame = L * CFrame.lookAt(V3(0, 16, 20), V3(0, 3, -60))
	print(("  za plecami %.4f ms"):format(klatki(600, KL)))
	cam.CFrame = L * CFrame.lookAt(V3(0, 16, -330), V3(0, 3, LD.PRZED + 13))
	klatki(5, KL)
	print(("  z ostatniego pasa %.4f ms, w świecie zostaje %d instancji"):format(klatki(600, KL), #dom:GetDescendants()))
	sprawdz(#dom:GetDescendants() == 0, "dalekie zagrody nie są schowane")
	-- 4: świat jedzie: schowane i te poza kadrem trafiają razem z nim
	local function gdzie()
		local najg = 0
		for nr, z in zag do
			for _, p in z.p do
				for _, m in p.z.m do
					local q = (Swiat.lobby() * LD.ZAGRODY[nr].cf):PointToObjectSpace(m.Position)
					najg = math.max(najg, math.abs(q.X) - LD.ZAGRODY[nr].szer / 2, math.abs(q.Z) - LD.ZAGRODY[nr].gl / 2)
				end
			end
		end
		return najg
	end
	sprawdz(gdzie() < 1, "przed przesunięciem", gdzie())
	Swiat.kotwicz(3)
	sprawdz(gdzie() < 1, "po przesunięciu schowane zostały w starym miejscu", gdzie())
	cam.CFrame = Swiat.lobby() * CFrame.lookAt(V3(0, 16, 20), V3(0, 3, -60))
	klatki(3, KL)
	sprawdz(#dom:GetDescendants() > 1000, "po powrocie nie widać zwierzaków", #dom:GetDescendants())
	Swiat.kotwicz(1)
	sprawdz(gdzie() < 1, "po przesunięciu te za plecami zostały w starym miejscu", gdzie())
	cam.CFrame = Swiat.lobby() * CFrame.lookAt(V3(0, 16, LD.PRZED - 14), V3(0, 3, LD.PRZED + 13))
	klatki(12, KL)
	sprawdz(gdzie() < 1, "po powrocie", gdzie())
	end
	for _, z in zag do z:usun() end
	Zag.bezNapisow()
	sprawdz(#dom:GetDescendants() == 0, "po usunięciu zagród zostało", #dom:GetDescendants())
	sprawdz(Swiat.kotwicz(2).Magnitude > 0, "kotwica")
end
print(if BLEDY == 0 then "WSZYSTKO DOBRZE" else "BŁĘDÓW: " .. BLEDY)
