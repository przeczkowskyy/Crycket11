-- Test okna świata (Swiat.luau) poza Studio. Uruchamia go pasy_test.py: skleja namiastkę API, zegar i wątki z test_kapsuly.luau, moduły gry, ten plik,
-- a w miejsca --#GRA …#-- wkleja prawdziwe kawałki klient/init.client.luau (budowanie pasów, granice, bramkarze sąsiednich pasów).
local function mod(sc) return require(wezel(sc)) end
MOD["RS/Crycket/Skladanka"] = function() return { jest = function() return true end, dane = function() return mod("RS/DaneKota") end } end
DRZEWO["RS/Crycket/Skladanka"] = true
local Dane, Katalog, Wzory, Swiat, LobbyDane, Postac = mod("RS/Crycket/BoiskoDane"), mod("RS/Crycket/Katalog"), mod("RS/Crycket/Wzory"), mod("RS/Crycket/Swiat"), mod("RS/Crycket/LobbyDane"), mod("RS/Crycket/Postac")
local Mieszanka, Skladanka, Obroncy = mod("RS/Crycket/Mieszanka"), mod("RS/Crycket/Skladanka"), mod("RS/Obroncy")
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, min, max, abs, exp = math.sin, math.cos, math.pi, math.min, math.max, math.abs, math.exp
local ZERO, Y, Z, PLASKO = Vector3.zero, Vector3.yAxis, Vector3.zAxis, V3(1, 0, 1)
function Mieszanka.pobrany() return true end
local BLEDY, KL = 0, 1 / 20 -- słaby telefon: 20 klatek na sekundę
local function sprawdz(ok, co, ...)
	if ok then return end
	BLEDY += 1
	if BLEDY <= 25 then print("BLAD: " .. co, ...) end
end

---------------------------------------------------------------- to, czego kawałki gry używają dookoła siebie
local function nic() end
local niby = setmetatable({}, { __index = function() return nic end })
local KOTWICE, KOTWICA = 0, 0
local st = {}
local two = { w = { krok = 0 } } -- samouczek: w kroku 5 doLobby odwraca kotka do jego zagrody
local moc = 0 -- do którego bramkarza gracz ma dość siły
Wzory = setmetatable({ czyGol = function(_, s) return s.nr <= moc end }, { __index = Wzory })
local g = { tryb = "lobby", t = 0, p = LobbyDane.START, v = ZERO, kat = 0, nr = 0, pp = Dane.PILKA, obr = CF(), wejscie = 0 }
local lobby, aura, hud, Stan, Otwieranie = nil, niby, niby, niby, {}
local Interfejs = setmetatable({ proba = niby }, { __index = function() return nic end })
local Skille = { STREFY = setmetatable({}, { __index = function() return {} end }) }
local B, Kamera, para = {}, niby, nil
local pola, koty = {}, {}
local boisko, obroncy, bramkarz
local proba, czeka, gotowa
local stopTrening, schowajNotes = nic, nic
local Boisko, Lobby = mod("RS/Crycket/Boisko"), mod("RS/Crycket/Lobby")
local function klucz() return nil end
local function przesuniecie() return V3(0, 0, if g.nr > 0 then Swiat.Z[g.nr] else 0) end
local function kot(_, id)
	koty[id] = koty[id] or Postac.nowa(mod("RS/DaneBramkarza/" .. id), nil, true)
	return koty[id]
end
local function pewnie(co, f)
	local ok, w = pcall(f)
	if not ok then error(co .. ": " .. tostring(w)) end
	return w
end
local najPrzesun, przesuniete = 0, 0 -- ile części rusza jedno przesunięcie świata
do
	local stare = Obiekt.BulkMoveTo
	Obiekt.BulkMoveTo = function(w, cz, ...)
		przesuniete += #cz
		return stare(w, cz, ...)
	end
end
do -- ile trwa przesunięcie całego świata
	local stare = Swiat.kotwicz
	function Swiat.kotwicz(nr)
		local t0 = prawdziwyZegar()
		przesuniete = 0
		local v = stare(nr)
		if v.Magnitude > 0 then
			najPrzesun = max(najPrzesun, przesuniete)
			KOTWICE += 1
			KOTWICA += prawdziwyZegar() - t0
		end
		return v
	end
end
--#GRA brakuje#--
--#GRA pasy#--
--#GRA lobby#--
--#GRA sasiedzi#--

---------------------------------------------------------------- liczenie
local cam = workspace.CurrentCamera
cam.FieldOfView = 50
local function wSwiecie(p) return p:IsDescendantOf(workspace) end
local function licz() -- → części, trójkąty mapy (bez kotków) i spis pasów, które stoją
	local n, tr, jakie = 0, 0, {}
	for nr = 0, #Katalog.STREFY do
		local b = Swiat.bloki[nr]
		if not b then continue end
		local ile = 0
		for _, p in b.lista.cz do
			if wSwiecie(p) then
				local e = rawget(p, "_em")
				ile += 1
				tr += if e then #e.em.t else 12
			end
		end
		n += ile
		if ile > 0 then table.insert(jakie, (if nr == 0 then "plac" else Katalog.STREFY[nr].id) .. (if b.stoi == 1 then " (zarys)" elseif b.stoi == 2 and nr == 0 then " bez zagród" else "")) end
	end
	return n, tr, table.concat(jakie, ", ")
end
local function zostalo() return #workspace:GetDescendants() end
local najRuch, porcje, najCzesci, najTroj = 0, 0, 0, 0
local bylo = {} -- [porcja] = była w świecie
local KLATEK, OD, czasy = 0, prawdziwyZegar(), {}
local spokojnie = false -- gracz idzie na nogach, więc na klatkę wchodzi najwyżej jedna porcja
local function klatka(dt, stoj)
	KLATEK += 1
	if prawdziwyZegar() - OD > 80 then error(("test trwa za długo: %d klatek, kotek na pasie %d, z = %.0f"):format(KLATEK, g.nr, g.p.Z), 0) end
	g.t += dt
	local stare = g.p
	local gr, stop = Swiat.wypchnij(g.p + g.v * dt + przesuniecie(), 1.3)
	g.p = (gr - przesuniecie()) * PLASKO
	pilnujGranic(stare)
	local p = g.p + przesuniecie()
	cam.CFrame = Swiat.lobby() * CFrame.lookAt(p + V3(0, 12, 24), p + V3(0, 4.2, 0))
	if g.nr > 0 then krokBramkarza(pola[g.nr], dt, g.pp) end
	pozostalePasy(dt)
	if g.nr <= 1 then lobby:ustaw(g.t, dt, { gracz = p }) end
	local t0 = prawdziwyZegar()
	Swiat.ustaw(p, dt, stoj)
	table.insert(czasy, prawdziwyZegar() - t0)
	local ruch, ile = 0, 0
	for nr, b in Swiat.bloki do
		for _, q in b.porcje do
			if (bylo[q] == true) ~= q.jest then
				bylo[q] = q.jest
				ruch += max(1, #q.i)
				ile += 1
			end
			sprawdz(q.jest == (q.f.Parent ~= nil), "porcja nie zgadza się z tym, co jest w świecie", nr)
		end
		local s = pola[nr]
		if s then
			sprawdz(wSwiecie(s.kot.dom) == (b.stoi == 2), "bramkarz stoi bez swojego pasa albo pas bez bramkarza", nr, b.stoi)
			sprawdz(wSwiecie(s.obroncy.dom) == (b.stoi == 2), "obrońcy stoją bez swojego pasa albo pas bez nich", nr, b.stoi)
		end
	end
	if spokojnie then
		najRuch, porcje = max(najRuch, ruch), max(porcje, ile)
		sprawdz(Swiat.stoi(g.nr), "kotek stoi na pasie, którego nie ma", g.nr, p)
	end
	tik(dt)
	return stop
end
local function uspokoj(ile) for _ = 1, ile or 40 do klatka(KL) end end
-- droga przez wszystkie pasy: plac → przejście obok bramki → następny pas; każdy punkt w układzie lobby
local PX, PZ = LobbyDane.PRZEJSCIE.x, Dane.PILKA.Z - 8 -- przejście obok bramki; miejsce przy piłce
local DROGA = { V3(0, 0, -30), V3(12, 0, -50) }
for nr, z in Swiat.Z do
	for _, q in { { if nr == 1 then 12 else PX, LobbyDane.OD - 6 }, { 12, PZ }, { PX, -29 }, { PX, -47 } } do if nr < #Swiat.Z or q[2] > -30 then table.insert(DROGA, V3(q[1], 0, z + q[2])) end end
end
local PRED = 34 -- szybciej niż najszybsze buty
local function idz(cel, zeStopem) -- → czy doszedł; zeStopem: może go zatrzymać zapora
	local czekal = 0
	for i = 1, 6000 do
		local d = (cel - g.p - przesuniecie()) * PLASKO
		if d.Magnitude < 1.5 then
			g.v = ZERO
			return true, czekal
		end
		g.v = d.Unit * PRED
		if klatka(KL, false) then
			czekal += 1
			local b = Swiat.bloki[g.nr]
			sprawdz(zeStopem, "zapora zatrzymała kotka, choć pas powinien już stać", g.nr)
			if not Swiat.bloki[g.nr + 1] then sprawdz(wSwiecie(b.zapora[1]), "następnego pasa nie ma, a zapory nie widać", g.nr) end
			sprawdz(g.p.Z + przesuniecie().Z > b.z0 + 3, "kotek wyszedł poza ziemię", g.p)
		end
	end
	sprawdz(false, "kotek nie doszedł", cel, g.p + przesuniecie(), g.nr)
	return false, czekal
end
local function miejsca(gdzie) -- czy wszystko, co jest w świecie, stoi na swoim miejscu i ma zwykły wygląd (płatki gasną z odległości, więc bywają w połowie przezroczyste)
	local zle, blade = 0, 0
	for nr, b in Swiat.bloki do
		local u, rusza = b.lista.uklad(), {}
		local s = if nr == 0 then lobby else pola[nr].boisko
		for _, l in { s.ruch, s.kibice or {} } do for _, r in l do for _, p in r.cz do rusza[p] = true end end end
		for _, q in b.porcje do
			if not q.jest then continue end
			for _, i in q.i do
				local p = b.lista.cz[i]
				if not rusza[p] and (p.CFrame.Position - (u * b.lista.cf[i]).Position).Magnitude > 0.01 then zle += 1 end
				if p.Name ~= "platki" and p.TextureID and p.TextureID ~= "" and p.Transparency > 0.05 and p.Transparency < 0.8 and abs(u:PointToObjectSpace(p.CFrame.Position).Z + (if nr == 0 then 0 else Swiat.Z[nr]) - g.p.Z - przesuniecie().Z) < 150 then blade += 1 end
			end
		end
	end
	sprawdz(zle == 0, "części nie na swoim miejscu: " .. gdzie, zle)
	sprawdz(blade == 0, "części zostały w połowie przezroczyste: " .. gdzie, blade)
end

---------------------------------------------------------------- start jak w grze
local t0 = prawdziwyZegar()
local gotowyStart = false
task.spawn(function()
	lobby = Lobby.nowe(workspace, true)
	boiskoPasa(1)
	doLobby()
	gotowyStart = true
end)
for _ = 1, 4000 do if gotowyStart then break end tik(1 / 60) end
print(("start: %.1f s"):format(prawdziwyZegar() - t0))
local naStart = #Swiat.dom:GetChildren()
sprawdz(naStart == 5, "na starcie buduje się więcej nieba, niż trzeba", naStart) -- łąka, noc, papier i dwie tarcze
sprawdz(gotowyStart and Swiat.stoi(0) and Swiat.stoi(1), "na starcie nie stoi plac albo łąka")
local function kopula(nr, gdzie) -- na środku pasa widać tylko jego własne niebo
	for _, m in Swiat.dom:GetChildren() do
		local j = tonumber(string.match(m.Name, "^Niebo_(%d+)$"))
		if j then sprawdz((m.Transparency < 1) == (j == nr), "niebo " .. j .. " na pasie " .. nr .. ": " .. gdzie, m.Transparency) end
	end
	sprawdz(Swiat.dom:FindFirstChild("Niebo_" .. nr), "pas bez swojego nieba", nr)
end
do -- od razu do dalekiej krainy, gdy poprzednich jeszcze nie ma
	task.spawn(budujPas, 7)
	for _ = 1, 4000 do if pola[7] then break end tik(1 / 60) end
	przejdz(7, V3(0, 0, Swiat.Z[7] + Dane.PILKA.Z - 1))
	uspokoj()
	kopula(7, "bez poprzednich")
	local dom = false
	task.spawn(function()
		doLobby()
		dom = true
	end)
	for _ = 1, 200 do if dom then break end klatka(KL) end
	uspokoj()
	kopula(1, "plac")
end
OPOZNIENIE = 5 -- wolny telefon: każda siatka czeka na silnik
task.spawn(murarz)
for _ = 1, 3 do klatka(KL) end
sprawdz(g.nr == 0, "start nie na placu")

---------------------------------------------------------------- 1. tam: biegnie szybciej, niż powstają pasy, więc czasem czeka przy zaporze, ale nigdy nie widzi pustki
while not pola[1] do klatka(KL) end
spokojnie = true
local razem = 0
local liczby = {}
for i, cel in DROGA do
	local _, ile = idz(cel, true)
	razem += ile
	if i % 4 == 0 and g.nr > 0 then Swiat.kotwicz(g.nr) end -- bierze piłkę: przesuwa się cały świat
end
sprawdz(g.nr == #Swiat.Z, "nie doszedł na ostatni pas", g.nr)
sprawdz(razem > 0, "wolna budowa nie zatrzymała kotka ani razu, więc zapora nie jest sprawdzona")
OPOZNIENIE = 0
for _ = 1, 3000 do
	klatka(KL)
	if not brakuje() then break end
end
for nr in Katalog.STREFY do sprawdz(pola[nr] ~= nil, "pas nie powstał", nr) end
uspokoj()
miejsca("ostatni pas")
print(("budowa i droga tam: %.1f s, %d klatek, przy zaporach czekał %.1f s gry"):format(prawdziwyZegar() - t0, KLATEK, razem * KL))

---------------------------------------------------------------- 2. z powrotem i jeszcze raz tam: wszystko zbudowane, więc nigdzie nie wolno mu stanąć
local function stan(gdzie)
	uspokoj()
	local n, tr, co = licz()
	table.insert(liczby, ("%s: %d części, %.0f tys. trójkątów (%s)"):format(gdzie, n, tr / 1000, co))
	return n, tr
end
local pelne, pelneT = 0, 0
local wzory, wzoryT, wzoryIle = {}, 0, 0 -- siatki bez powtórek: tyle leży w pamięci
for _, b in Swiat.bloki do
	for _, p in b.lista.cz do
		local e = rawget(p, "_em")
		pelne += 1
		if e and not wzory[e.em] then
			wzory[e.em] = true
			wzoryT += #e.em.t
			wzoryIle += 1
		end
		pelneT += if e then #e.em.t else 12
	end
end
stan("koniec pasa " .. #Swiat.Z)
local function max2()
	local n, tr = licz()
	najCzesci, najTroj = max(najCzesci, n), max(najTroj, tr)
end
for i = #DROGA, 1, -1 do
	idz(DROGA[i])
	max2()
	if i % 4 == 0 and g.nr > 0 then Swiat.kotwicz(g.nr) end
	for nr, b in Swiat.bloki do
		local z = g.p.Z + przesuniecie().Z
		if max(b.z0 - z, z - b.z1) > 300 then sprawdz(b.stoi == 0 and not b.dom.Parent, "daleki pas został w świecie", nr, "gracz na", g.nr) end
	end
end
idz(LobbyDane.START)
sprawdz(g.nr == 0, "nie wrócił na plac", g.nr)
stan("plac")
miejsca("plac po powrocie")
local w0, i0 = zostalo(), STWORZONE - ZNISZCZONE
for _, cel in DROGA do
	idz(cel)
	max2()
	local d = g.p.Z
	if g.nr == 3 and abs(d + 29) < 2 then stan("pas 3 przy bramce") elseif g.nr == 3 and abs(d - PZ) < 2 then stan("pas 3 przy piłce") elseif g.nr >= 6 and abs(d - PZ) < 2 then stan("pas " .. g.nr .. " przy piłce") end
end
Swiat.kotwicz(#Swiat.Z)
uspokoj()
miejsca("ostatni pas, drugi raz")

do -- tam, gdzie może dojść kotek, nic nie stoi na jego wysokości: liczą się prawdziwe wierzchołki części. Nowa rzecz przy ścieżce potrzebuje kolizji w LobbyDane
	local MOZE, MUSNIECIE = { rog = true, zapora = true }, 8 -- chorągiewka w narożniku; zapora znika, gdy jest następny pas; tyle wierzchołków to jeszcze listek albo czubek deski
	local wolne, rogi, ile, gdzie_ = {}, {}, {}, {}
	local function dojdzie(x, z) -- co pół studa; 1.3: promień kotka
		local i, j = math.floor(x * 2 + 0.5), math.floor(z * 2 + 0.5)
		local kl = i * 100000 + j
		if wolne[kl] == nil then
			local p = V3(i / 2, 0, j / 2)
			wolne[kl] = (LobbyDane.wypchnij(p, 1.3) - p).Magnitude < 0.05
		end
		return wolne[kl]
	end
	for nr, b in Swiat.bloki do
		if nr == 0 then continue end
		for i, p in b.lista.cz do
			if p == pola[nr].boisko.cien or MOZE[p.Name] then continue end
			local e, w = rawget(p, "_em"), {}
			if e then
				if not rogi[e.em] then
					rogi[e.em] = {}
					for _, t in e.em.t do for k = 1, 3 do local q = e.em.w[t[k]] if q then rogi[e.em][q] = true end end end
				end
				for q in rogi[e.em] do table.insert(w, (q - e.sr) * (p.Size.X / e.roz.X)) end
			else
				for x = -1, 1 do for y = -1, 1, 2 do for z = -1, 1 do table.insert(w, V3(x, y, z) * p.Size / 2) end end end
			end
			for _, q in w do
				local s = b.lista.cf[i] * q
				if s.Y > 0.6 and s.Y < 4.5 and s.Z < LobbyDane.OD and s.Z > LobbyDane.DO and dojdzie(s.X, s.Z + Swiat.Z[nr]) then
					local n = Katalog.STREFY[nr].id .. " " .. p.Name
					ile[n], gdzie_[n] = (ile[n] or 0) + 1, ("%.1f, %.1f, %.1f"):format(s.X, s.Y, s.Z)
				end
			end
		end
	end
	for n, l in ile do sprawdz(l <= MUSNIECIE, "kotek wchodzi w ozdobę, brakuje kolizji", n, l, gdzie_[n]) end
end

---------------------------------------------------------------- 3. skill: w czasie sceny nic nie wchodzi i nie schodzi, a noc nie rusza tego, czego nie ma
spokojnie = false
przejdz(5, V3(0, 0, Swiat.Z[5] + Dane.PILKA.Z - 1))
uspokoj()
Swiat.kotwicz(5)
local n1 = licz()
local s5 = pola[5].boisko
local przed = {}
for _, s in pola do for _, b in s.boisko.barwy do przed[b.p] = if b.p.TextureID and b.p.TextureID ~= "" then b.p.TextureID else b.p.Color end end
s5:nastroj("noc", Dane.CF * V3(0, 0, 40), Dane.CF * Dane.BRAMKA.Position)
g.p = V3(0, 0, -20) -- odskok w czasie skilla
for i = 1, 60 do
	s5:fala(5 * i, 0)
	klatka(KL, true)
end
sprawdz(licz() == n1, "w czasie skilla zmieniło się to, co stoi w świecie", n1, (licz()))
local ruszone = 0
for nr, s in pola do for _, b in s.boisko.barwy do if s.boisko.lista.gdzie[b.p] and not wSwiecie(b.p) and (if type(przed[b.p]) == "string" then b.p.TextureID else b.p.Color) ~= przed[b.p] then ruszone += 1 end end end
sprawdz(ruszone == 0, "noc przebarwiła części, których nie ma w świecie", ruszone)
s5:fala(0, 0)
local inne = 0
for nr, s in pola do for _, b in s.boisko.barwy do if (if type(przed[b.p]) == "string" then b.p.TextureID else b.p.Color) ~= przed[b.p] then inne += 1 end end end
sprawdz(inne == 0, "po nocy zostały inne barwy", inne)

---------------------------------------------------------------- 4. HOME z ostatniego pasa i pokaz z panelu admina: przeniesienie pod zasłoną
local function wroc()
	local dom = false
	task.spawn(function()
		doLobby()
		dom = true
	end)
	local kl = 0
	while not dom and kl < 200 do
		klatka(KL)
		kl += 1
	end
	sprawdz(dom and Swiat.stoi(0) and Swiat.stoi(1), "po HOME nie stoi plac albo łąka")
	sprawdz(kl < 40, "HOME trwa za długo (klatek)", kl)
	uspokoj()
	miejsca("po HOME")
	sprawdz(zostalo() == w0, "po powrocie na plac w świecie jest inna liczba instancji", w0, zostalo())
end
przejdz(#Swiat.Z, V3(0, 0, Swiat.Z[#Swiat.Z] - 20))
uspokoj()
-- Niebo jednej krainy nie świeci nad drugą, także gdy gracz trafia do niej od razu: [nazwa części] = gdzie wolno ją widzieć (piłka na tym pasie)
local NIEBO = {
	[6] = { planeta = { 5, 6 }, pierscien = { 5, 6 }, ksiezyc = { 5, 6 }, kometa = { 5, 6 }, gwiazdy = { 6 }, mglawica = { 6 }, spodek = { 5, 6 }, satelita = { 5, 6 }, wyspa = { 5, 6 } },
	[7] = { gwiazdy = { 7 }, zorza = { 7 } }, [9] = { obloki = { 9 }, chmura = { 9 } },
	[10] = { luna = { 10 }, chmurki = { 10 } }, [11] = { horyzont = { 11 } },
}
local niebo = 0
local function sprawdzNiebo(tu)
	for nr, l in NIEBO do
		local widac = {}
		for _, p in Swiat.bloki[nr].lista.cz do
			local n = string.match(p.Name, "^%a+")
			if l[n] and wSwiecie(p) and p.Transparency < 1 then widac[n] = true end
		end
		for n, gdzie in l do
			sprawdz(table.find(gdzie, tu) or not widac[n], "niebo innej krainy", n, "z pasa", nr, "widać na pasie", tu)
			if tu == nr then
				sprawdz(widac[n], "kraina bez swojego nieba", n, nr)
				niebo += 1
			end
		end
	end
end
local skoki = {} -- po ilu klatkach stoi wszystko, co ma stać, gdy gracz trafia na pas od razu
for _, nr in { 2, 9, 4, 10, 6, 8, 11, 5, 7 } do
	wroc()
	przejdz(nr, V3(0, 0, Swiat.Z[nr] + Dane.PILKA.Z - 1))
	skoki[nr] = 0
	repeat
		klatka(KL)
		skoki[nr] += 1
	until not Swiat.szybko or skoki[nr] > 60
	uspokoj()
	Swiat.kotwicz(nr)
	uspokoj(20)
	miejsca("po przeniesieniu na pas " .. nr)
	sprawdzNiebo(nr)
	kopula(nr, "po przeniesieniu")
end
sprawdz(niebo == 16, "nie wszystkie części nieba sprawdzone, zmieniły się nazwy?", niebo)
wroc()
sprawdz(abs(g.kat - (LobbyDane.KAT or 0)) < 1e-6, "po HOME kotek patrzy gdzie indziej niż zwykle", g.kat)
for nr, z in LobbyDane.ZAGRODY do -- samouczek, krok 5: po pierwszym golu gracz ma od razu widzieć swoją zagrodę, choć stoi ona za plecami
	two.w.krok, st.nrZagrody = 5, nr
	wroc()
	local d = (z.wejscie - g.p) * PLASKO
	sprawdz(V3(-sin(g.kat), 0, -cos(g.kat)):Dot(d.Unit) > 0.999, "HOME w samouczku nie patrzy na zagrodę", nr, g.kat)
end
two.w.krok, st.nrZagrody = 0, nil
wroc()
sprawdz(STWORZONE - ZNISZCZONE == i0, "chodzenie po świecie zostawia instancje", i0, STWORZONE - ZNISZCZONE)

---------------------------------------------------------------- 5. obrońcy: podwójne wślizgi (para) tylko tam, gdzie mają być, i zawsze uczciwe. Gracz biegnie po kole i cały czas jest w ruletce, więc piłki nie traci
local pary = {}
for _, st_ in Katalog.STREFY do
	local P = Obroncy.PARAMETRY[st_.id]
	sprawdz(P ~= nil, "kraina bez parametrów obrońców", st_.id)
	sprawdz(P.ilu == st_.obroncy, "liczba obrońców inna niż w Katalogu", st_.id)
	local u = Obroncy.logika(st_.id, st_.obroncy, function() return 0.5 end)
	local dt, par, wslizgi, bylo, znakOd, przerwa = 1 / 60, 0, 0, {}, {}, nil
	for i = 1, 60 * 180 do
		local t = i * dt
		local a = t * 34 / 13
		local x, z, vx, vz = 13 * cos(a), 34 + 13 * sin(a), -34 * sin(a), 34 * cos(a)
		u:krok(dt, x, z, vx, vz, x + vx / 17, 0.9, z + vz / 17, true, true)
		local grozi, znak = 0, nil
		for _, k in u.koty do
			if k.stan == "znak" or k.stan == "wslizg" then grozi += 1 end
			if k.stan == "znak" then znak = k end
			if k.stan ~= bylo[k] then
				if k.stan == "znak" then
					znakOd[k] = t
					if k.para then
						par += 1
						sprawdz((k.x - x) * vx + (k.z - z) * vz > -40 * dt * 34, "drugi wślizg zza pleców gracza", st_.id)
					end
					if przerwa then sprawdz(t - przerwa >= P.parOdd - 0.05, "po parze nie ma odpoczynku", st_.id, t - przerwa) end
					przerwa = nil
				elseif k.stan == "wslizg" then
					wslizgi += 1
					sprawdz(t - znakOd[k] >= Obroncy.ZAPOWIEDZ - 0.001, "wślizg bez pełnej zapowiedzi", st_.id, t - znakOd[k])
				elseif k.stan == "lezy" and k.drugi then
					przerwa = t
				end
				bylo[k] = k.stan
			end
		end
		sprawdz(grozi <= (if P.para then 2 else 1), "za wielu naraz atakuje", st_.id, grozi)
		local g_ = u:grozi()
		sprawdz(not znak or g_ ~= nil, "zapowiedź, o której gra nie wie", st_.id)
	end
	sprawdz(wslizgi > 3, "obrońcy nie atakują", st_.id, wslizgi)
	sprawdz((par > 0) == (P.para ~= nil), "podwójny wślizg", st_.id, par)
	if P.para then
		sprawdz(par <= wslizgi / P.para, "podwójnych wślizgów jest za dużo", st_.id, par, wslizgi)
		table.insert(pary, ("%s: %d podwójnych na %d wślizgów"):format(st_.id, par, wslizgi))
	end
end
print("obrońcy: " .. table.concat(pary, ", "))

---------------------------------------------------------------- 6. granice i wynik
local najSkok = 0
for nr, n in skoki do najSkok = max(najSkok, n) end
sprawdz(skoki[11] <= skoki[4] + 3 and najSkok <= 14, "skok do dalekiego pasa trwa dłużej niż do bliskiego (klatek)", skoki[11], skoki[4], najSkok)
sprawdz(najPrzesun <= 2200, "przesunięcie świata rusza za dużo części: rośnie z liczbą krain?", najPrzesun)
sprawdz(porcje <= 1, "na jedną klatkę wchodzi więcej niż jedna porcja", porcje)
sprawdz(najRuch <= 48, "za dużo części w jednej klatce", najRuch)
sprawdz(najCzesci <= 1300 and najTroj <= 500000, "za dużo naraz w świecie", najCzesci, najTroj)
for _, l in liczby do print(l) end
table.sort(czasy) -- bez najgorszego procenta: tam czas zabiera zajęty komputer, nie gra
print(("najwięcej w drodze: %d części, %.0f tys. trójkątów; cały świat naraz: %d części, %.0f tys. (siatek bez powtórek %d, %.0f tys.); na klatkę najwyżej %d części; Swiat.ustaw: połowa klatek do %.2f ms, 99%% do %.1f ms; przesunięcie świata średnio %.1f ms, najwyżej %d części; skok na pas 4: %d klatek, na pas 11: %d, najdłuższy: %d"):format(najCzesci, najTroj / 1000, pelne, pelneT / 1000, wzoryIle, wzoryT / 1000, najRuch, czasy[#czasy // 2] * 1000, czasy[#czasy * 99 // 100] * 1000, KOTWICA / max(1, KOTWICE) * 1000, najPrzesun, skoki[4], skoki[11], najSkok))
print(if BLEDY == 0 then "pasy: WSZYSTKO DOBRZE" else "pasy: BŁĘDY " .. BLEDY)
