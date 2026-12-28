-- Testy otwierania ROYAL ORB poza Studio (zrodla/klient/KulaKrola*.luau). Uruchamia je podglad_kuli.py --test <folder> [budowa|sceny|przerwy].
-- Zegar, planista wątków i liczenie instancji są z test_kapsuly.luau; ta część (przed modułami) dokłada licznik żywych edytowalnych siatek, bo u gracza działa ich naraz osiem.
local PRAWDZIWY = false -- true: moduły widzą prawdziwy zegar (pomiar budowy w tle)
function os.clock() return if PRAWDZIWY then prawdziwyZegar() else ZEGAR end
local ZYWE = { teraz = 0, naj = 0, razem = 0 }
do
	local stara = Obiekt.CreateEditableMesh
	function Obiekt.CreateEditableMesh(...)
		ZYWE.teraz += 1
		ZYWE.razem += 1
		ZYWE.naj = math.max(ZYWE.naj, ZYWE.teraz)
		return stara(...)
	end
	function EM:Destroy()
		if rawget(self, "_zn") then return end
		rawset(self, "_zn", true)
		ZYWE.teraz -= 1
	end
end
--#MODULY#--
local V3, CF = Vector3.new, CFrame.new
local Oferta, Katalog, Czas = require(wezel("RS/Crycket/Oferta")), require(wezel("RS/Crycket/Katalog")), require(wezel("RS/KulaKrolaCzas"))
local Lighting, GS = uslugi.Lighting, uslugi.GuiService
local cam = workspace.CurrentCamera
local KL = 1 / 60
local BLEDY = 0
local function sprawdz(ok, co, ...)
	if ok then return ok end
	BLEDY += 1
	if BLEDY <= 25 then print("BLAD: " .. co, ...) end
	return false
end
local KTO = { "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune" }
local DOCHOD = { panda = 40e3, pingwin = 90e3, wilk = 250e3, gryf = 800e3, pegaz = 2.4e6, kitsune = 9e6 }
local function lista(...) local w = {} for i, id in { ... } do w[i] = { uid = "k" .. i, id = id, dochod = DOCHOD[id] } end return w end
local function losowa(n, ziarno) -- stały zestaw z numeru
	local w = {}
	for i = 1, n do
		local x = math.sin(ziarno * 12.9898 + i * 78.233) * 43758.5453
		w[i] = KTO[math.floor((x - math.floor(x)) ^ 1.6 * 6) + 1]
	end
	return lista(table.unpack(w))
end
local ZNANE = {} -- dźwięki, które opisuje raport dla agenta od dźwięków
for n in ("sala staje pochodnia slup orszak kula serce obrecz peka peka_duza gasnie zacmienie oczy ognik brama cisza kwiat tron korona gest grupa"):gmatch("%S+") do ZNANE["kk_" .. n] = true end

local function start(KK, zw, wjazd, zostalo)
	local z = { napisy = {}, dzwieki = {}, ile = {} }
	z.k = KK.graj({ zwierzaki = zw, zostalo = zostalo or 0, wjazd = wjazd, napis = function(co, d)
		z.ile[co] = (z.ile[co] or 0) + 1
		table.insert(z.napisy, { co = co, d = d, t = z.k.t })
	end, dzwiek = function(co, nr) table.insert(z.dzwieki, { co = co, nr = nr, t = z.k.t }) end })
	return z
end
local function swiatlo() return { Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness } end
local function toSamo(a, b) return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] end
local GRA = swiatlo()
local KAMERA = { cam.CFrame, cam.FieldOfView, cam.CameraType }
local PUSTY = #workspace:GetDescendants()
local function posprzatane(KK, co)
	sprawdz(toSamo(swiatlo(), GRA), co .. ": światło nie wróciło", Lighting.Ambient, Lighting.Brightness)
	sprawdz(#workspace:GetDescendants() == PUSTY, co .. ": w świecie zostało", #workspace:GetDescendants() - PUSTY)
	sprawdz(#cam:GetDescendants() == 0 and #Lighting:GetDescendants() == 0, co .. ": został efekt obrazu")
	sprawdz(cam.CFrame == KAMERA[1] and cam.FieldOfView == KAMERA[2] and cam.CameraType == KAMERA[3], co .. ": scena sama ruszyła kamerę gry") -- kamerę ustawia ekran
	sprawdz(KK.gotowe(), co .. ": sala nie czeka na następną kulę")
end
local function calosc(z, n, co) -- po końcu albo po SKIP: wszystko powiedziane dokładnie raz i zgodnie z wynikiem
	local k = z.k
	sprawdz(z.ile.koniec == 1, co .. ": koniec", z.ile.koniec)
	local naj, suma, zost = nil, 0, nil
	for _, q in z.napisy do
		if q.co == "wypadl" and q.d.glowny then naj = q.d end
		if q.co == "zostalo" then
			sprawdz(zost == nil or q.d.ile < zost, co .. ": liczba kul rośnie")
			zost = q.d.ile
		end
	end
	for _, x in k.lista do suma += x.dochod end
	local g = k.lista[n]
	sprawdz(naj ~= nil and naj.id == g.id and naj.dochod == g.dochod and naj.i == n, co .. ": najlepszy zwierzak")
	sprawdz(zost == 0, co .. ": licznik kul nie doszedł do zera", zost)
	for _, x in k.lista do sprawdz(x.klasa <= g.klasa, co .. ": najlepszy nie jest ostatni") end
	sprawdz((z.ile.grupa or 0) == (if n > 1 then 1 else 0), co .. ": wspólne zdjęcie", z.ile.grupa)
	for _, q in z.napisy do if q.co == "grupa" then sprawdz(q.d.suma == suma, co .. ": suma", q.d.suma, suma) end end
	local duze = 0
	for i = 1, n - 1 do if k.lista[i].klasa >= 5 then duze += 1 end end
	sprawdz(z.ile.wypadl == duze + 1, co .. ": napisy zwierzaków", z.ile.wypadl, duze + 1)
	local e = k:etykiety()
	sprawdz(#e == (if n > 1 then n else 0), co .. ": zarobki nad głowami", #e)
	local ost = z.napisy[#z.napisy]
	sprawdz(ost.co == "koniec", co .. ": ostatni napis", ost.co)
end

local function naMiejscu(K, co) -- nic widocznego nie zostało poza salą (na przykład w zerze, bo silnik nie przesuwa części spoza świata)
	for _, x in K.dom():GetDescendants() do
		if x:IsA("BasePart") and x.Transparency < 0.985 and not sprawdz((x.Position - K.BAZA.Position).Magnitude < 130, co .. ": część poza salą", x.Name, x.Position) then return end
	end
end
local function glowa(z, cf, fov) -- gdzie na ekranie 16:9 jest głowa zwierzaka: góra, lewo, prawo (0–1 to ekran)
	local gora, lewo, prawo = 9, 9, -9
	local tg = 2 * math.tan(math.rad(fov / 2))
	for i, m in z.m do
		if z.cz[i].kosc ~= "Glowa" then continue end
		local s = m.Size / 2
		for a = -1, 1, 2 do
			for b = -1, 1, 2 do
				for c = -1, 1, 2 do
					local q = cf:PointToObjectSpace(m.CFrame * V3(a * s.X, b * s.Y, c * s.Z))
					local x = 0.5 - q.X / q.Z / tg * 9 / 16
					gora, lewo, prawo = math.min(gora, 0.5 + q.Y / q.Z / tg), math.min(lewo, x), math.max(prawo, x)
				end
			end
		end
	end
	return gora, lewo, prawo
end
local KK
local function zbudowana()
	if KK then return KK end
	KK = require(wezel("RS/KulaKrola"))
	task.spawn(KK.przygotuj)
	for _ = 1, 3000 do if KK.gotowe() then break end tik(KL) end
	sprawdz(KK.gotowe(), "sala nie powstała")
	return KK
end

if CO == "" or CO == "budowa" then
	-- sala buduje się w tle: żadna klatka nie trwa długo, w limicie siatek, drugie wywołanie niczego nie powtarza
	PRAWDZIWY, OPOZNIENIE = true, 1
	KK = require(wezel("RS/KulaKrola"))
	sprawdz(not KK.gotowe() and not KK.buduje(), "przed budową")
	local czasy, suma, ile, dlugie = {}, 0, 0, 0
	local function klatka()
		local t = prawdziwyZegar()
		tik(KL)
		t = (prawdziwyZegar() - t) * 1000
		suma, ile, czasy[ile + 1] = suma + t, ile + 1, t
		if t > 8 then dlugie += 1 end
	end
	task.spawn(KK.przygotuj)
	sprawdz(KK.buduje() and not KK.gotowe(), "w trakcie budowy")
	KK.przygotuj()
	while not KK.gotowe() and ile < 5000 do klatka() end
	table.sort(czasy, function(a, b) return a > b end)
	local naj = czasy[1]
	print(("BUDOWA: %d klatek, razem %.0f ms, najdłuższa klatka %.1f ms, dłuższych niż 8 ms: %d; siatek %d, naraz żywych %d"):format(ile, suma, naj, dlugie, ZYWE.razem, ZYWE.naj))
	sprawdz(KK.gotowe(), "sala nie powstała")
	sprawdz(ZYWE.naj <= 8 and ZYWE.teraz == 0, "edytowalne siatki", ZYWE.naj, ZYWE.teraz)
	-- najwyżej jedna siatka na klatkę; progi czasu względem całej pracy, bo zajęty komputer sam dokłada długie klatki (na wolnym najdłuższa ma ok. 5 ms)
	sprawdz(ile >= ZYWE.razem and naj < 0.4 * suma and czasy[4] < math.max(8, 0.1 * suma), "budowa zatrzymuje grę", ile, naj, czasy[4], suma)
	local razem = ZYWE.razem
	KK.przygotuj()
	sprawdz(ZYWE.razem == razem, "druga budowa")
	PRAWDZIWY, OPOZNIENIE = false, 0
	posprzatane(KK, "budowa")
end

if CO == "" or CO == "sceny" then
	local K = zbudowana()
	local siatki = ZYWE.razem
	local ZESTAWY = {}
	for _, id in KTO do table.insert(ZESTAWY, { id, lista(id) }) end
	for _, n in { 2, 3, 5, 5, 6, 8, 10, 10, 10 } do table.insert(ZESTAWY, { n .. " kul", losowa(n, #ZESTAWY) }) end
	table.insert(ZESTAWY, { "10 pand", lista("panda", "panda", "panda", "panda", "panda", "panda", "panda", "panda", "panda", "panda") })
	table.insert(ZESTAWY, { "10 kitsune", lista("kitsune", "kitsune", "kitsune", "kitsune", "kitsune", "kitsune", "kitsune", "kitsune", "kitsune", "kitsune") })
	table.insert(ZESTAWY, { "5 od najrzadszej", lista("kitsune", "pegaz", "gryf", "wilk", "panda") })
	local najCz, najTr, najMs, sredMs, klatek, najD = { 0, 0 }, { 0, 0 }, 0, 0, 0, 0 -- części i trójkąty osobno: jedna kula, kilka kul
	for nr, q in ZESTAWY do
		for wariant = 1, 3 do -- ze zjazdem, bez zjazdu, spokojnie (ReducedMotion)
			local co = q[1] .. ({ "", " bez zjazdu", " spokojnie" })[wariant]
			local n = #q[2]
			GS.ReducedMotionEnabled = wariant == 3
			local z = start(K, q[2], wariant ~= 2)
			local k = z.k
			local p = k.p
			local dl = p.koniec
			naMiejscu(K, co .. " na starcie")
			if n == 1 then sprawdz(dl >= 4.9 and dl <= 9.1, co .. ": długość", dl) elseif n == 10 then sprawdz(dl >= 9 and dl <= 15.3, co .. ": długość", dl) end
			najD = math.max(najD, dl)
			-- uczciwość: blask nigdy nie idzie wyżej niż to, co naprawdę wypadło
			for t = 0, dl, 0.02 do sprawdz(Czas.barwa(p, t) <= p.klasa, co .. ": blask wyższy niż wynik", t) end
			for i, s in p.szczeble do sprawdz(s <= p.klasa and (i == 1 or s >= p.szczeble[i - 1]), co .. ": szczebel", i, s) end
			-- błyski: uderzenia serca, pęknięcia i otwarcie; w każdej sekundzie najwyżej trzy
			local bl = { p.kwiat }
			for _, s in p.serce do table.insert(bl, s) end
			for _, s in p.szybkie do table.insert(bl, s.peka) end
			table.sort(bl)
			for i = 4, #bl do sprawdz(bl[i] - bl[i - 3] >= 1, co .. ": więcej niż trzy błyski w sekundzie", bl[i]) end
			local pop, popF, skok, krok, koniec = nil, nil, 0, 0, false
			while k.t < dl + 2.5 do
				local dt = if nr % 2 == 0 and wariant == 1 then 1 / 23 else KL -- słaby telefon
				local a = prawdziwyZegar()
				koniec = k:ustaw(dt)
				a = (prawdziwyZegar() - a) * 1000
				sredMs, klatek = sredMs + a, klatek + 1
				if a > najMs then najMs = a end
				sprawdz(koniec == (k.t >= dl), co .. ": koniec w złej chwili", k.t)
				local cf, fov = k:kamera()
				sprawdz(fov == fov and fov > 20 and fov < 95, co .. ": kąt kamery", fov)
				if pop then
					local d = (cf.Position - pop).Magnitude / dt
					sprawdz(d < (if k.t < 1.1 then 160 else 75), co .. ": kamera skacze", k.t, d) -- studów na sekundę
					sprawdz(math.abs(fov - popF) / dt < 110, co .. ": kąt skacze", k.t, math.abs(fov - popF) / dt)
				end
				pop, popF = cf.Position, fov
				-- nowy zwierzak jest cały czas w kadrze, także gdy wzbija się nad tron; na końcu widać wszystkich
				if k.t > p.kwiat + 0.05 then
					for i, g in k.lista do
						if i < n and k.t < dl + 1 then continue end
						local a, b, c = glowa(g.z, cf, fov)
						sprawdz(a > 0 and b > 0 and c < 1, co .. ": głowa poza kadrem", g.id, k.t - p.kwiat, a, b, c)
					end
				end
				krok += 1
				if krok % 6 == 0 then
					local cz, tr = 0, 0
					for _, x in K.dom():GetDescendants() do
						if x:IsA("BasePart") and x.Transparency < 0.985 then
							local e = rawget(x, "_em")
							cz, tr = cz + 1, tr + (if e then #e.em.t else 12)
						end
					end
					if q[1] == "10 kitsune" then cz, tr = cz - 110, tr - 7000 end -- dziesięć SECRET naraz: tylko sprawdzian czasu, w grze się nie zdarzy
					local r = if n == 1 then 1 else 2
					najCz[r], najTr[r] = math.max(najCz[r], cz), math.max(najTr[r], tr)
				end
				sprawdz(Lighting.Brightness <= 1.36 and k.cc.Brightness < 0.06, co .. ": za jasno", k.cc.Brightness)
			end
			sprawdz(koniec, co .. ": nie skończyła się")
			naMiejscu(K, co .. " na końcu")
			calosc(z, n, co)
			-- dźwięki: dokładnie te z osi czasu, po kolei i na czas
			sprawdz(#z.dzwieki == #p.dzwieki, co .. ": liczba dźwięków", #z.dzwieki, #p.dzwieki)
			for i, d in z.dzwieki do
				sprawdz(ZNANE[d.co], co .. ": nieznany dźwięk", d.co)
				sprawdz(d.co == p.dzwieki[i][2] and d.t >= p.dzwieki[i][1] - 1e-6 and d.t - p.dzwieki[i][1] < 0.06, co .. ": dźwięk nie w porę", d.co, d.t)
			end
			for _, w in z.napisy do if w.co == "wypadl" then sprawdz(w.d.t <= w.t + 1e-6 and w.t - w.d.t < 0.06, co .. ": napis nie w porę", w.t, w.d.t) end end
			k:usun()
			posprzatane(K, co)
		end
	end
	GS.ReducedMotionEnabled = false
	print(("SCENY: %d zestawów × 3; najdłuższa %.1f s; najwięcej naraz: jedna kula %d części i %d trójkątów, kilka kul %d i %d; klatka średnio %.2f ms, najdłuższa %.1f ms na tym komputerze"):format(#ZESTAWY, najD, najCz[1], najTr[1], najCz[2], najTr[2], sredMs / klatek, najMs))
	sprawdz(ZYWE.razem == siatki, "w trakcie scen powstały nowe siatki", ZYWE.razem - siatki)
	sprawdz(najCz[1] <= 230 and najTr[1] <= 30000 and najCz[2] <= 310 and najTr[2] <= 36000, "za dużo części albo trójkątów")
end

if CO == "" or CO == "przerwy" then
	local K = zbudowana()
	local siatki = ZYWE.razem
	local ZEST = { { "panda", lista("panda") }, { "wilk", lista("wilk") }, { "gryf", lista("gryf") }, { "pegaz", lista("pegaz") }, { "kitsune", lista("kitsune") }, { "5", losowa(5, 3) }, { "10", losowa(10, 6) }, { "10b", losowa(10, 11) } }
	local bilans, prob = nil, 0
	for tura = 1, 2 do -- drugi raz, żeby porównać liczbę instancji
		local s0, z0 = STWORZONE, ZNISZCZONE
		for _, q in ZEST do
			local n = #q[2]
			local dl = Czas.plan((function() local w = {} for i, x in q[2] do w[i] = K.klasa(x.id) end table.sort(w) return w end)(), true).koniec
			for i = 0, 18 do
				local kiedy = dl * (i + (tura - 1) / 2) / 18.5
				local jak = i % 2 -- 0: SKIP i zamknięcie, 1: wyjście w trakcie
				local co = ("%s, %s w %.2f s"):format(q[1], if jak == 0 then "SKIP" else "wyjście", kiedy)
				local z = start(K, q[2], i % 4 < 2)
				local k = z.k
				while k.t < kiedy do k:ustaw(math.min(1 / 15, kiedy - k.t + 1e-6)) end
				prob += 1
				if jak == 0 then
					local bylo = #z.dzwieki
					local pominal = k:przyspiesz()
					sprawdz(k:ustaw(0) == true, co .. ": po SKIP nie ma końca")
					sprawdz(not pominal or k.t <= k.p.koniec + 0.61, co .. ": za daleko", k.t)
					sprawdz(#z.dzwieki <= bylo + 1, co .. ": po SKIP posypały się dźwięki", #z.dzwieki - bylo)
					calosc(z, n, co)
					sprawdz(k:przyspiesz() == false, co .. ": drugi SKIP")
					for _ = 1, 20 do k:ustaw(KL) end
					calosc(z, n, co .. " i dalej")
				end
				k:usun()
				posprzatane(K, co)
				local ile = #z.napisy
				k:usun() -- drugi raz niczego nie psuje
				sprawdz(k:ustaw(KL) == true and k:przyspiesz() == false and #k:etykiety() == 0 and #z.napisy == ile, co .. ": martwa scena dalej działa")
				posprzatane(K, co .. ", drugi raz")
			end
		end
		local b = (STWORZONE - s0) - (ZNISZCZONE - z0)
		if bilans then sprawdz(b == bilans or b == 0, "z każdą kulą przybywa instancji", b) end
		bilans = b
	end
	-- ktoś inny zmienia światło w trakcie sceny: zostaje jego
	local z = start(K, lista("panda"), true)
	for _ = 1, 60 do z.k:ustaw(KL) end
	local nowe = Color3.new(0.1, 0.2, 0.3)
	Lighting.Ambient = nowe
	for _ = 1, 600 do z.k:ustaw(KL) end
	sprawdz(Lighting.Ambient == nowe, "scena nadpisała cudze światło")
	z.k:usun()
	sprawdz(Lighting.Ambient == nowe and Lighting.OutdoorAmbient == GRA[2] and Lighting.Brightness == GRA[3], "cudze światło po scenie")
	Lighting.Ambient = GRA[1]
	-- sala zajęta: druga scena naraz nie rusza
	z = start(K, lista("panda"), true)
	sprawdz(not K.gotowe(), "zajęta sala mówi, że jest wolna")
	z.k:usun()
	-- błąd w środku startu: nic po sobie nie zostawia
	local ok = pcall(K.graj, { zwierzaki = { { uid = "x", id = "nie_ma_takiego", dochod = 1 } }, zostalo = 0 })
	sprawdz(not ok, "zły zwierzak przeszedł")
	posprzatane(K, "po błędzie startu")
	-- OPEN AGAIN zaraz po poprzedniej: sala nie zjeżdża drugi raz; po dłuższej przerwie zjeżdża
	z = start(K, lista("panda"), nil)
	z.k:usun()
	for _ = 1, 30 do tik(KL) end
	z = start(K, lista("panda"), nil)
	sprawdz(z.k.p.wjazd == false, "OPEN AGAIN powtarza zjazd")
	z.k:usun()
	for _ = 1, 200 do tik(KL) end
	z = start(K, lista("panda"), nil)
	sprawdz(z.k.p.wjazd == true, "po przerwie nie ma zjazdu")
	z.k:usun()
	posprzatane(K, "koniec")
	sprawdz(ZYWE.razem == siatki, "nowe siatki", ZYWE.razem - siatki)
	print(("PRZERWY: %d prób, bilans instancji na turę %d"):format(prob, bilans))
end
print(if BLEDY == 0 then "WSZYSTKO DOBRZE" else "BŁĘDÓW: " .. BLEDY)
