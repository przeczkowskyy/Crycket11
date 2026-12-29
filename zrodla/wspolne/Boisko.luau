--!optimize 2
-- BOISKO JEDNEGO PASA: składa pas z części, trzyma bramkę, piłkę i nastroje skilli. Rysuje klient. W świecie stoją naraz tylko pasy bliskie gracza (okno w Swiat.luau).
--   local s = Boisko.nowe(workspace, "trawa")   -- oddaje klatki w czasie budowy; staje w miejscu swojego pasa (Swiat.pas(nr))
--   Boisko.nowe(workspace, "trawa", { zmiana = f(cały) })   -- tak buduje gra: gotowy pas czeka poza światem, pokazuje i chowa go Swiat.ustaw; zmiana: właśnie stanął cały albo schodzi
--   s:czynne(tak)                               -- piłka gracza i żywa siatka bramki; naraz tylko na jednym pasie
--   s:ustaw(t, doping)                          -- publiczność i ruchome ozdoby; doping: stan z Kibice.nowy() na pasie gracza albo liczba 0–1 (prosty ruch: pasy obok, podglądy)
--   s:ustawPilke(p, obr), s:oddaj(tak), s:nastroj(rodzaj, skad, dokad), s:fala(r1, r2); Boisko.szykuj(rodzaj) wcześniej: obrazki i niebo nastroju, którego gra nie trzyma od startu
--   s:pokaz(tak): chowa pas, s:usun(): zwalnia wszystko
--
-- JAK ZROBIĆ STREFĘ Z KLOCKÓW (wzór: Strefy/trawa.luau + narzedzia/mix/laka.py). Ziemię, murawę, linie, płot, trybuny z kotami, ściany, łuki, ścieżki i szyldy
-- stawia Strefy/Czesci.luau, a strefa daje barwy i swoje bryły. Miejsca są w układzie boiska: bramka z = −33, wejście z = 88 (LobbyDane.OD), ściany |x| = 73.
-- 1. Atlas: narzedzia/mix/<strefa>.py (opis na górze rysuj.py): atlas(…), skory(…), wierzchy(), boisko(jasny pas, ciemny pas, płytki ścieżek, futra, koszulki), obrazki ziemi, zloz(), nastroje().
-- 2. Plik strefy: local Mi = require(Mieszanka).zestaw(require(MieszankaAtlas…), "rbxassetid://<obraz>", "rbxassetid://<obraz>Papier", "rbxassetid://<obraz>Noc"); local S = Mi.B  (S.drewno: barwa ze skórą)
--    st = { Mi = Mi,                                     -- klocki z atlasem strefy
--      ziemia, cien, linie = RGB(…),                     -- płyta pod całym pasem, cień piłki, linie boiska
--      odmiany = { ziemia = { "piasek1", … } },          -- rodzaj pola → obrazki z atlasu, losowane
--      pole = function(x, z) → rodzaj pola albo nil,     -- co leży na ziemi poza murawą (bez tej funkcji wszędzie „ziemia”)
--      trybuna = { S.przód, S.siedzenie }, flaga = S.…, biel = S.biel,
--      sciezka = { RGB brzegu, RGB łapek }, szyld = { y, z, rama = S.…, rama2, tlo, szer, m } }   -- wszystkie pasy oprócz łąki
--    st.slupek(z, q, i), st.przeslo(z, q, dl)            -- płot wzdłuż Z: słupek na z = q, przęsło o środku q; najwyżej 2.5 studa
--    st.mur(z, i)                                        -- odcinek ściany: 9 pól wzdłuż X, przód w −Z na z = 0, dwie odmiany i = 1, 2
--    st.wieza(z), st.brama(z)                            -- wieżyczka na granicy pasów; łuk: nogi na x = ±6.7 (LobbyDane.PRZEJSCIE.noga; 4 × 4 study), przód w −Z, szyldy dokłada Czesci
--    st.wzory(c): c.b("nazwa", function(z) … end, opcje) -- własne wzory (opcje jak w Mieszanka.budowa)
--    st.buduj(c): c.daj("nazwa", x, z, { sk, kat, y, cien, male, wys }), c.k.daj("nazwa", cf, skala), c.rusza(o, f), c.cien(…), C.chmury, C.pagorki, C.sciana
--    Part.Color NIE działa na częściach z obrazkiem: każda odmiana barwy to osobny wzór ze skórą (pętla po S.…), nie barwa kopii.
--    W nastrojach „noc” i „papier” cały pas dostaje inny obrazek, więc duże bryły rób ze skór (S.…): barwa spoza atlasu (mozaika, litery, RGB) zostaje na papierze kolorowa.
-- 3. Podgląd: narzedzia/podglad/podglad_strefy.py <wynik.jpg> <strefa> wejscie strzal bok przejscie, potem --nastroj noc i papier.
--    Miejsca ozdób licz od boiska, nie wpisuj na sztywno: C.DX i C.DZ mówią, o ile boisko jest szersze i dłuższe od pierwszego (26 × 58), do którego je mierzono.
--    Przy płocie i trybunie: x * (30 + DX); przy wejściu: z = 60 + DZ; wzdłuż trybuny: C.T(z); tarasy: C.taras(z). Przy bramce (z < −20) z się nie zmienia.
-- Pas zajmuje z od 88 do −54 (LobbyDane.OD, DO): wszystko, co stoi na ziemi, musi się w nim zmieścić, bo dalej zaczyna się następny. Rzeczy wyższe niż 20 studów widać z daleka
-- (wchodzą do zarysu pasa, Swiat.luau), niższe pojawiają się dopiero, gdy gracz jest ok. 100 studów od pasa. Koniec świata za ostatnim pasem dostawia Czesci.koniec.
-- UWAGA dla stref: kamera stoi ok. 25 za kotkiem i obraca się dowolnie, więc między piłką (z = 62) a łukami (z = 88) przy |x| < 34 nic nie może być wyższe niż płot (2.5).
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local S = require(Wspolne:WaitForChild("Siatki"))
local Bramka = require(Wspolne:WaitForChild("Bramka"))
local D = require(script.Parent.BoiskoDane)
local LD = require(script.Parent.LobbyDane)
local Swiat = require(script.Parent.Swiat)
local Katalog = require(script.Parent.Katalog)
local Mieszanka = require(script.Parent:WaitForChild("Mieszanka"))
local jestKibice, Kibice = pcall(require, script.Parent:WaitForChild("Kibice")) -- publiczność to ozdoba: gdy jej moduł zawiedzie, koty siedzą, a boisko i tak stoi
if not jestKibice then warn("Boisko: kibice bez ruchu: " .. tostring(Kibice)) end
local Strefy = script.Parent:WaitForChild("Strefy")
local Bryly = require(Strefy:WaitForChild("Bryly"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, pi, max, min, abs = math.sin, math.pi, math.max, math.min, math.abs
assert(Bramka.SZER == D.SZER_BRAMKI, "Bramka.luau i BoiskoDane.luau mają różną szerokość bramki")
local BIEL, ZLOTO = Color3.new(1, 1, 1), Color3.fromRGB(255, 206, 60)
local WALEC, GLAD = Enum.PartType.Cylinder, Enum.Material.SmoothPlastic
local B = {}
B.__index = B
local WZORY = {} -- wzory każdej strefy, liczone raz
local wszystkie = {} -- nr pasa → boisko
local niegotowe = {} -- strefa → boisko w budowie; zostaje tu, gdy budowa się nie uda

---------------------------------------------------------------- bramka: na czynnym pasie jedna żywa (edytowalna siatka), na pozostałych takie same, tylko zapieczone
local zywa, stala
local function bramki() -- wołane w czasie budowy, bo czeka na miejsce na siatkę
	if zywa then return end -- żywa powstaje na końcu: przerwana budowa zaczyna się od nowa
	stala = {}
	local function nowa()
		local dom = Instance.new("Folder")
		dom.Name = "BramkaGry"
		return Bramka.nowa(dom, CF()), dom
	end
	local b, dom = nowa()
	b.siatka:Destroy()
	local m = L.czesc(b.em, GLAD, 0.02) -- ta sama siatka, tylko już nie do edytowania; zwalnia edytowalną
	m.Name, m.DoubleSided, m.CFrame, m.Parent = "Siatka", true, CF(), dom
	for _, p in dom:GetChildren() do table.insert(stala, { p = p, cf = p.CFrame }) end
	b, dom = nowa()
	local cz = {}
	for _, p in dom:GetChildren() do table.insert(cz, { p = p, cf = p.CFrame }) end
	zywa = { b = b, dom = dom, cz = cz }
end
local function postawZywa(s) -- żywa bramka na pasie s
	local cf = Swiat.pas(s.nr) * D.BRAMKA
	zywa.b.cf = cf
	for _, q in zywa.cz do q.p.CFrame = cf * q.cf end
end

function B.nowe(rodzic, strefa, okno)
	local wpis = Katalog.wg.STREFY[strefa]
	if not wpis then
		warn("Boisko: brak strefy " .. tostring(strefa) .. ", stawiam candy")
		wpis = Katalog.wg.STREFY.candy
	end
	local id, nr = wpis.id, wpis.nr
	local st = require(Strefy:WaitForChild(id))
	Swiat.postaw(rodzic, nr)
	local dom = Instance.new("Folder")
	dom.Name = "Boisko_" .. id
	local function uklad() return Swiat.pas(nr) end
	local s = setmetatable({ dom = dom, rodzic = rodzic, strefa = id, nr = nr, kibice = {}, tablice = {}, ruch = {}, barwy = {}, doping = 0 }, B)
	WZORY[id] = WZORY[id] or {}
	for n, w in WZORY[id] do if w.blad then WZORY[id][n] = nil end end -- wzory, które się nie udały, powstaną jeszcze raz
	local k = Bryly.klocki(dom, s.barwy, uklad, nil, WZORY[id])
	s.kl = k
	local stare = niegotowe[id] -- poprzednia, nieudana próba: jej części nie mogą zostać w Swiat ani w pamięci
	if stare then
		for _, f in stare.odlacz do f() end
		stare.dom:Destroy()
		Swiat.sprzataj()
	end
	local lista = { cz = k.cz, cf = k.cf, uklad = uklad }
	s.odlacz = { Swiat.dodaj(lista) } -- od razu, bo świat może się przesunąć w trakcie budowy
	niegotowe[id] = s
	local ostatni = nr == #LD.Z
	local z0 = if ostatni then LD.KONIEC - 4 else LD.DO
	k.b(V3(230, 3, LD.OD - z0), st.ziemia, CF(0, -1.62, (LD.OD + z0) / 2)) -- ziemia całego pasa, także za ścianami
	local Czesci = require(Strefy:WaitForChild("Czesci"))
	local c = Czesci.postaw(s, k, st)
	st.buduj(c)
	Czesci.koniec(c)
	local maBarwe = {} -- światła, które strefa wyjęła z nastrojów: nie gasną w „noc” i „papier”, ale w „szary” tak
	for _, b in s.barwy do maBarwe[b.p] = true end
	s.neony = {}
	for _, p in k.cz do if p.Material == Enum.Material.Neon and not maBarwe[p] then table.insert(s.neony, { p = p, k = p.Color, x = 0, neon = true }) end end

	-- bramka i piłka z miękkim cieniem
	bramki()
	s.domBramki, s.stala = Instance.new("Folder"), Instance.new("Folder")
	s.domBramki.Name, s.domBramki.Parent, s.stala.Name, s.stala.Parent = "Bramka", dom, "Stala", s.domBramki
	for _, q in stala do
		local p, cf = q.p:Clone(), D.BRAMKA * q.cf
		p.CFrame, p.Parent = Swiat.pas(nr) * cf, s.stala
		table.insert(k.cz, p)
		table.insert(k.cf, cf)
		table.insert(s.barwy, { p = p, k = p.Color, x = 0 })
	end
	B.wzorPilki = B.wzorPilki or S.pilka()
	local pm = B.wzorPilki:Clone()
	pm.Name, pm.Parent = "Pilka", dom
	s.pilka = { m = pm, b = pm.Size * (2 * D.RP) }
	s.cien = k.b(V3(0.04, 1.7, 1.7), st.cien, CF(0, 0.05, 0), WALEC, GLAD, 0.6)
	s.barwyKonfetti = { st.flaga, st.biel, ZLOTO, st.flaga:Lerp(BIEL, 0.45) }
	s.jest, s.gra = true, false
	s:ustawPilke(D.PILKA, CF())
	table.insert(s.odlacz, Swiat.dodaj(function()
		s:ustawPilke(s.pp, s.po)
		if s.gra then postawZywa(s) end
		if s.t then s:ustaw(s.t, s.doping) end -- kibice i ruchome ozdoby w tej samej chwili ruchu, bez mrugnięcia
	end))
	if okno and nr > 1 then -- bez pobranego obrazka pas byłby szary; na łąkę czeka początek gry (Mieszanka.czekaj)
		local od = os.clock()
		while not Mieszanka.pobrany(st.Mi.OBRAZ) and os.clock() - od < 6 do task.wait() end
	end
	wszystkie[nr], niegotowe[id] = s, nil
	s.lista = lista
	table.insert(s.odlacz, Swiat.blok(nr, { dom = dom, rodzic = rodzic, lista = lista, poza = { [s.cien] = true }, zapora = c.zapora, zmiana = okno and okno.zmiana, okno = okno ~= nil }))
	return s
end
function B:czynne(tak) -- na czynnym pasie gracz ma piłkę, a siatka ugina się od strzału
	tak = tak == true
	if self.gra == tak then return end
	if tak then for _, x in wszystkie do x:czynne(false) end end
	self.gra = tak
	if tak then
		postawZywa(self)
		self.bramka = zywa.b
	else
		self.bramka = nil
		self:ustawPilke(D.PILKA, CF()) -- piłka wraca na środek i czeka
	end
	zywa.dom.Parent = if tak then self.domBramki else nil
	self.stala.Parent = if tak then nil else self.domBramki
	self:konfetti(tak or nil)
end
function B:pokaz(tak) -- cały pas; w pamięci zostaje
	tak = tak == true
	if self.jest == tak then return end
	self.jest = tak
	self.dom.Parent = if tak then self.rodzic else nil
end
function B:usun()
	self:czynne(false)
	self.jest = false
	self:konfetti(nil)
	for _, f in self.odlacz do f() end
	if wszystkie[self.nr] == self then wszystkie[self.nr] = nil end
	for _, x in { self.domBramki, self.pilka.m, self.cien, self.dom } do x:Destroy() end -- na czas skilla bramka i piłka stoją poza folderem
	for _, x in { self.barwy, self.neony, self.kibice, self.tablice, self.ruch } do table.clear(x) end
	Swiat.sprzataj()
end

-- p: środek piłki w układzie boiska, obr: jej obrót
function B:ustawPilke(p, obr)
	local C = Swiat.pas(self.nr)
	self.pp, self.po = p, obr
	self.pilka.m.Size, self.pilka.m.CFrame = self.pilka.b, C * CF(p) * obr
	local g = 1.7 / (1 + max(0, p.Y - D.RP) * 0.10)
	self.cien.Size = V3(0.04, g, g)
	self.cien.CFrame = C * CF(p.X, 0.055, p.Z) * KAT(0, 0, pi / 2)
end
-- Na czas skilla bramkę i piłkę rysuje pojedynek (te same miejsca), więc te z boiska znikają.
function B:oddaj(tak)
	local gdzie = if tak then nil else self.dom
	self.domBramki.Parent, self.pilka.m.Parent, self.cien.Parent = gdzie, gdzie, gdzie
end
-- NASTRÓJ: od kotka rozlewa się noc (albo papier u smoka), a po wyniku od bramki wracają zwykłe barwy. Boisko zostaje to samo.
-- Woła się tylko na czynnym pasie; przebarwia też to, co stoi za bramką, i niebo.
local NASTROJE = {
	noc = function(k) return Color3.new(0.030 + 0.30 * k.R, 0.024 + 0.25 * k.G, 0.085 + 0.50 * k.B) end,
	papier = function(k)
		local j = 0.52 + 0.50 * (0.30 * k.R + 0.55 * k.G + 0.15 * k.B)
		return Color3.new(min(1, 0.96 * j), min(1, 0.87 * j), min(1, 0.70 * j)):Lerp(k, 0.06)
	end,
	szary = function(k) -- Red Thread: świat narysowany atramentem, barwę ma tylko czerwona nitka
		local j = 0.05 + 0.34 * (0.30 * k.R + 0.55 * k.G + 0.15 * k.B) ^ 1.9
		return Color3.new(0.95 * j, 0.98 * j, 1.10 * j)
	end,
}
local SZARE = { -- obraz atlasu → ten sam narysowany atramentem; pisze narzedzia/mix/szary.py
	["rbxassetid://136337300542388"] = "rbxassetid://140464897542050", -- candy
	["rbxassetid://116741433102589"] = "rbxassetid://86684791810358", -- kosmos
	["rbxassetid://71856001882868"] = "rbxassetid://75230868326354", -- lodowiec
	["rbxassetid://82262069571033"] = "rbxassetid://105608647077918", -- miasto
	["rbxassetid://118984526729282"] = "rbxassetid://101012172753700", -- ocean
	["rbxassetid://132651392243811"] = "rbxassetid://98339299690953", -- olimp
	["rbxassetid://119483250745649"] = "rbxassetid://89032481681545", -- pustynia
	["rbxassetid://98910429330861"] = "rbxassetid://105667043377707", -- smocza
	["rbxassetid://115967376543003"] = "rbxassetid://101451582196134", -- trawa
	["rbxassetid://107462645947999"] = "rbxassetid://71047022674805", -- widmo
	["rbxassetid://87763201962224"] = "rbxassetid://94423605847292", -- wulkan
}
local KARTKI = { papier = Mieszanka.PAPIER, noc = Mieszanka.NOC, szary = SZARE } -- nastrój → obraz atlasu → ten sam obraz w barwach nastroju
local gotowe = {}
function B.szykuj(rodzaj) -- przed strzałem (oddaje klatki): szarych obrazków i szarego nieba potrzebuje jeden strzał, więc nie obciążają startu gry
	if rodzaj ~= "szary" or gotowe[rodzaj] then return end
	gotowe[rodzaj] = true
	Swiat.szykujNiebo(rodzaj)
	local od = os.clock()
	repeat -- obrazki pobierają się w ułamku sekundy; bez nich pierwszy strzał miałby zwykłą noc
		local brak = false
		for _, id in KARTKI[rodzaj] do if not Mieszanka.pobrany(id) then brak = true end end
		if brak then task.wait(0.1) end
	until not brak or os.clock() - od > 3
end
local BRZEG = 14 -- szerokość brzegu fali barw
local ZGASZONE = Color3.new(0.05, 0.05, 0.07) -- światła w „szary”: barwę niosą wierzchołki, a Part.Color tylko ją mnoży, więc mogą już tylko zgasnąć
local DALEKO = 150 -- dalej fala przyspiesza: następne pasy przebarwiają się tuż po niebie
local function odl(p, q)
	local d = (p - q).Magnitude
	return if d < DALEKO then d else min(284, DALEKO + (d - DALEKO) * 0.3) -- fala kończy się na 300
end
function B:nastroj(rodzaj, skad, dokad) -- skad, dokad: punkty w świecie, z których rusza noc i z których wraca dzień
	self.rodzaj, self.grupy = rodzaj, {}
	self:konfetti(true) -- kostki czekają na trybunach, więc noc i dzień dochodzą do nich razem z kotami
	local f = NASTROJE[rodzaj]
	for nr = self.nr, #LD.Z do
		local s = wszystkie[nr]
		if not s or not Swiat.stoi(nr, 1) then continue end
		for _, lista in if rodzaj == "szary" then { s.barwy, s.neony } else { s.barwy } do
			table.insert(self.grupy, lista)
			for _, b in lista do
				local q = s.lista.gdzie[b.p]
				if q and not q.jest then -- tej porcji nie ma teraz w świecie
					b.a = nil
					continue
				end
				local p = b.p.Position
				b.a, b.b = odl(p, skad), odl(p, dokad)
				b.obraz = b.obraz or (if b.p:IsA("MeshPart") then b.p.TextureID else "")
				local kartka = KARTKI[rodzaj][b.obraz]
				if rodzaj == "szary" then
					if not (kartka and Mieszanka.pobrany(kartka)) then kartka = Mieszanka.NOC[b.obraz] end -- noc jest u gracza od startu
					if b.p.Name:sub(1, 5) == "linie" then kartka = nil end -- linie boiska zostają białe
				end
				b.kartka = if kartka and Mieszanka.pobrany(kartka) then kartka else nil -- niepobrana dałaby siatkę bez obrazka, więc ten kawałek zostaje w zwykłych barwach
				b.n = if b.neon then ZGASZONE elseif b.obraz == "" then f(b.k) else nil -- część z obrazkiem nie słucha Part.Color: zmienia się cały obrazek
			end
		end
	end
end
function B:fala(r1, r2) -- promień nocy i promień powrotu dnia
	if r1 == self.r1 and r2 == self.r2 then return end
	self.r1, self.r2 = r1, r2
	for _, barwy in self.grupy or {} do
		for _, b in barwy do
			if b.a then
				local x = math.clamp((r1 - b.a) / BRZEG, 0, 1) * (1 - math.clamp((r2 - b.b) / BRZEG, 0, 1))
				if abs(x - b.x) > 0.012 or (x ~= b.x and (x == 0 or x == 1)) then
					if b.kartka and (x > 0.5) ~= (b.x > 0.5) then b.p.TextureID = if x > 0.5 then b.kartka else b.obraz end -- w połowie brzegu fali
					if b.n then b.p.Color = b.k:Lerp(b.n, x) end
					b.x = x
				end
			end
		end
	end
	local x = math.clamp((r1 - 20) / 90, 0, 1) * (1 - math.clamp((r2 - 20) / 90, 0, 1))
	Swiat.nastroj(self.rodzaj, x)
	return x
end
---------------------------------------------------------------- publiczność: liczby i pozy są w Kibice.luau, tu tylko części
local pula -- konfetti: jedna pula na wszystkie pasy { dom, cz, cf, wpisy = to samo dla nastrojów, s = boisko, na którym teraz jest }
function B:konfetti(tak) -- true: pula przechodzi na ten (czynny) pas i czeka schowana; nil: opuszcza go
	if not tak then
		if not pula or pula.s ~= self then return end
		pula.dom.Parent, pula.s, pula.leci = nil, nil, false
		for i = #self.barwy, 1, -1 do if self.barwy[i].konfetti then table.remove(self.barwy, i) end end
		return
	end
	if not jestKibice then return end
	if not pula then
		pula = { dom = Instance.new("Folder"), cz = {}, cf = {}, wpisy = {}, leci = false }
		pula.dom.Name = "Konfetti"
		for i = 1, Kibice.L.KONFETTI.ile do
			local p = Instance.new("Part")
			p.Name, p.Size, p.Material, p.TopSurface, p.BottomSurface = "Konfetti", Kibice.L.KONFETTI.bok, GLAD, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Parent = true, false, false, false, false, pula.dom
			pula.cz[i], pula.wpisy[i] = p, { p = p, k = BIEL, x = 0, konfetti = true }
		end
	end
	if pula.s ~= self then
		if pula.s then pula.s:konfetti(nil) end
		pula.s = self
		for i, w in pula.wpisy do
			w.k, w.x, w.a = self.barwyKonfetti[i % #self.barwyKonfetti + 1], 0, nil
			w.p.Color = w.k
			table.insert(self.barwy, w)
		end
	end
	if not pula.leci then
		local C = Swiat.pas(self.nr)
		for i, p in pula.cz do p.CFrame = C * CF(if i % 2 == 0 then D.TRYBUNA.x else -D.TRYBUNA.x, -30, D.TRYBUNA.z) end
	end
end
local function rzucKonfetti(s, d, C)
	local leci = Kibice.konfettiTrwa(d)
	if leci then
		if pula == nil or pula.s ~= s then s:konfetti(true) end
		local czeka = C * CF(0, -30, 0)
		for i in pula.cz do
			local x, y, z, a = Kibice.konfetti(i, d)
			pula.cf[i] = if x then C * (KAT(a, 0.7 * a, 0) + V3(x, y, z)) else czeka
		end
		workspace:BulkMoveTo(pula.cz, pula.cf, Enum.BulkMoveMode.FireCFrameChanged)
	end
	if pula and pula.s == s and leci ~= pula.leci then
		pula.leci = leci
		pula.dom.Parent = if leci then s.dom else nil
	end
end
local PRZEJSCIE, WYJAZD = 0.6, 1.1 -- tyle sekund koty i tabliczki przechodzą z dopingu do prostego ruchu i z powrotem (gracz wchodzi na pas albo z niego schodzi)
local function spis(s) -- raz: kolejność części się nie zmienia, więc co klatkę zmieniają się tylko ich miejsca
	local cz = {}
	for _, k in s.kibice do
		Kibice.kibic(k)
		for _, p in k.cz do table.insert(cz, p) end
	end
	for _, b in s.tablice do for _, p in b.cz do table.insert(cz, p) end end
	for _, r in s.ruch do for _, p in r.cz do table.insert(cz, p) end end
	s.mcz, s.mcf = cz, table.create(#cz, CFrame.identity)
end
-- doping: stan z Kibice.nowy() (pas gracza) albo liczba 0–1. Wołaj co klatkę na każdym pasie: daleki od gracza sam nic nie robi.
function B:ustaw(t, doping)
	self.t, self.doping = t, doping
	local zl = LD.Z[self.nr]
	if not self.jest or not jestKibice or not Swiat.stoi(self.nr) or not Swiat.blisko(zl + LD.DO, zl + LD.OD) then return end
	if not self.mcz then spis(self) end
	local C, cf, n = Swiat.pas(self.nr), self.mcf, 0
	local zywy = type(doping) == "table"
	local d = if zywy then doping else Kibice.prosty(t, doping)
	if self.mC ~= C then
		self.mC = C
		for _, k in self.kibice do k.q = C * k.baza end
		for _, b in self.tablice do b.q = C * b.baza end
	end
	if self.zywy ~= zywy then -- od ostatniej pozy, bez skoku
		if self.zywy ~= nil then
			self.od = t
			for _, k in self.kibice do k.h0, k.a0, k.p0, k.r0, k.u0 = k.h, k.a, k.p_, k.r, k.u end
			for _, b in self.tablice do b.u0 = b.u end
		end
		self.zywy = zywy
	end
	local x, xt = 0, 0 -- ile jeszcze zostało z ostatniej pozy: koty, tabliczki
	if self.od then
		local u = (t - self.od) / PRZEJSCIE
		xt = 1 - (t - self.od) / WYJAZD
		if u < 0 or xt <= 0 then self.od, xt = nil, 0 elseif u < 1 then x = 1 - u * u * (3 - 2 * u) end
	end
	for _, k in self.kibice do
		local h, a, p, r = Kibice.poza(k, d)
		if x > 0 then h, a, p, r = h + (k.h0 - h) * x, a + (k.a0 - a) * x, p + (k.p0 - p) * x, r + (k.r0 - r) * x end
		k.h, k.a, k.p_, k.r = h, a, p, r
		local q = k.q * (if p >= 0 then KAT(p, a, r) + V3(0, h, 0) else (KAT(0, a, 0) + V3(0, h, 0)) * KAT(p, 0, r)) -- do przodu pochyla się tam, gdzie patrzy; prosty kot to jedno mnożenie mniej
		cf[n + 1], cf[n + 2] = q, q
		n += 2
		if k.rek then
			local u = Kibice.uniesienie(k, d)
			if x > 0 then u += (k.u0 - u) * x end
			k.u = u
			n += 1
			cf[n] = q * Kibice.rekwizyt(k, u, t)
		end
	end
	for _, b in self.tablice do
		local u = d.tab
		if xt > 0 then u += (b.u0 - u) * xt end
		b.u = u
		local q = if u > 0 then b.q * Kibice.tablica(b, u, t) else b.q
		for _ in b.cz do
			n += 1
			cf[n] = q
		end
	end
	for _, r in self.ruch do
		local q = C * r.f(t)
		for _ in r.cz do
			n += 1
			cf[n] = q
		end
	end
	workspace:BulkMoveTo(self.mcz, cf, Enum.BulkMoveMode.FireCFrameChanged)
	if zywy then
		rzucKonfetti(self, d, C)
	elseif pula and pula.s == self and pula.leci then
		pula.dom.Parent, pula.leci = nil, false
	end
end
return B
