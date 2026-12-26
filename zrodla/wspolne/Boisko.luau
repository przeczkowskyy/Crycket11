--!optimize 2
-- BOISKO JEDNEGO PASA: składa pas z części, trzyma bramkę, piłkę i nastroje skilli. Rysuje klient. W świecie stoją naraz tylko pasy bliskie gracza (okno w Swiat.luau).
--   local s = Boisko.nowe(workspace, "trawa")   -- oddaje klatki w czasie budowy; staje w miejscu swojego pasa (Swiat.pas(nr))
--   Boisko.nowe(workspace, "trawa", { zmiana = f(cały) })   -- tak buduje gra: gotowy pas czeka poza światem, pokazuje i chowa go Swiat.ustaw; zmiana: właśnie stanął cały albo schodzi
--   s:czynne(tak)                               -- piłka gracza i żywa siatka bramki; naraz tylko na jednym pasie
--   s:ustaw(t, radosc), s:ustawPilke(p, obr), s:oddaj(tak), s:nastroj(rodzaj, skad, dokad), s:fala(r1, r2)
--   s:pokaz(tak): chowa pas, s:usun(): zwalnia wszystko
--
-- JAK ZROBIĆ STREFĘ Z KLOCKÓW (wzór: Strefy/trawa.luau + narzedzia/mix/laka.py). Ziemię, murawę, linie, płot, trybuny z kotami, ściany, łuki, ścieżki i szyldy
-- stawia Strefy/Czesci.luau, a strefa daje barwy i swoje bryły. Miejsca są w układzie boiska: bramka z = −33, wejście z = 72, ściany |x| = 73.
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
--    st.wieza(z), st.brama(z)                            -- wieżyczka na granicy pasów; łuk: nogi na x = ±6.7 (4 × 4 study), przód w −Z, szyldy dokłada Czesci
--    st.wzory(c): c.b("nazwa", function(z) … end, opcje) -- własne wzory (opcje jak w Mieszanka.budowa)
--    st.buduj(c): c.daj("nazwa", x, z, { sk, kat, y, cien, male, wys }), c.k.daj("nazwa", cf, skala), c.rusza(o, f), c.cien(…), C.chmury, C.pagorki, C.sciana
--    Part.Color NIE działa na częściach z obrazkiem: każda odmiana barwy to osobny wzór ze skórą (pętla po S.…), nie barwa kopii.
--    W nastrojach „noc” i „papier” cały pas dostaje inny obrazek, więc duże bryły rób ze skór (S.…): barwa spoza atlasu (mozaika, litery, RGB) zostaje na papierze kolorowa.
-- 3. Podgląd: narzedzia/podglad/podglad_strefy.py <wynik.jpg> <strefa> wejscie strzal bok przejscie, potem --nastroj noc i papier.
-- Pas zajmuje z od 72 do −54: wszystko, co stoi na ziemi, musi się w nim zmieścić, bo dalej zaczyna się następny. Rzeczy wyższe niż 20 studów widać z daleka
-- (wchodzą do zarysu pasa, Swiat.luau), niższe pojawiają się dopiero, gdy gracz jest ok. 100 studów od pasa. Koniec świata za ostatnim pasem dostawia Czesci.koniec.
-- UWAGA dla stref: kamera stoi ok. 25 za kotkiem i obraca się dowolnie, więc między z = 47 a łukami (z = 72) przy |x| < 28 nic nie może być wyższe niż płot (2.5).
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local S = require(Wspolne:WaitForChild("Siatki"))
local Bramka = require(Wspolne:WaitForChild("Bramka"))
local D = require(script.Parent.BoiskoDane)
local LD = require(script.Parent.LobbyDane)
local Swiat = require(script.Parent.Swiat)
local Katalog = require(script.Parent.Katalog)
local Mieszanka = require(script.Parent:WaitForChild("Mieszanka"))
local Strefy = script.Parent:WaitForChild("Strefy")
local Bryly = require(Strefy:WaitForChild("Bryly"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, pi, max, min, abs = math.sin, math.pi, math.max, math.min, math.abs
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
	Swiat.postaw(rodzic)
	local dom = Instance.new("Folder")
	dom.Name = "Boisko_" .. id
	local function uklad() return Swiat.pas(nr) end
	local s = setmetatable({ dom = dom, rodzic = rodzic, strefa = id, nr = nr, kibice = {}, ruch = {}, barwy = {}, radosc = 0 }, B)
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
	s.jest, s.gra = true, false
	s:ustawPilke(D.PILKA, CF())
	table.insert(s.odlacz, Swiat.dodaj(function()
		s:ustawPilke(s.pp, s.po)
		if s.gra then postawZywa(s) end
		if s.t then s:ustaw(s.t, s.radosc) end -- kibice i ruchome ozdoby w tej samej chwili ruchu, bez mrugnięcia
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
	for _, f in self.odlacz do f() end
	if wszystkie[self.nr] == self then wszystkie[self.nr] = nil end
	for _, x in { self.domBramki, self.pilka.m, self.cien, self.dom } do x:Destroy() end -- na czas skilla bramka i piłka stoją poza folderem
	for _, x in { self.barwy, self.kibice, self.ruch } do table.clear(x) end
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
}
local KARTKI = { papier = Mieszanka.PAPIER, noc = Mieszanka.NOC } -- nastrój → obraz atlasu → ten sam obraz w barwach nastroju
local BRZEG = 14 -- szerokość brzegu fali barw
local DALEKO = 150 -- dalej fala przyspiesza: następne pasy przebarwiają się tuż po niebie
local function odl(p, q)
	local d = (p - q).Magnitude
	return if d < DALEKO then d else min(284, DALEKO + (d - DALEKO) * 0.3) -- fala kończy się na 300
end
function B:nastroj(rodzaj, skad, dokad) -- skad, dokad: punkty w świecie, z których rusza noc i z których wraca dzień
	self.rodzaj, self.grupy = rodzaj, {}
	local f = NASTROJE[rodzaj]
	for nr = self.nr, #LD.Z do
		local s = wszystkie[nr]
		if not s or not Swiat.stoi(nr, 1) then continue end
		table.insert(self.grupy, s.barwy)
		for _, b in s.barwy do
			local q = s.lista.gdzie[b.p]
			if q and not q.jest then -- tej porcji nie ma teraz w świecie
				b.a = nil
				continue
			end
			local p = b.p.Position
			b.a, b.b = odl(p, skad), odl(p, dokad)
			b.obraz = b.obraz or (if b.p:IsA("MeshPart") then b.p.TextureID else "")
			local kartka = KARTKI[rodzaj][b.obraz]
			b.kartka = if kartka and Mieszanka.pobrany(kartka) then kartka else nil -- niepobrana dałaby szarą siatkę, więc ten kawałek zostaje w zwykłych barwach
			b.n = if b.obraz == "" then f(b.k) else nil -- część z obrazkiem nie słucha Part.Color: zmienia się cały obrazek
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
-- radosc: 0–1, jak bardzo skacze publiczność. Wołaj co klatkę na każdym pasie: daleki od gracza sam nic nie robi.
function B:ustaw(t, radosc)
	self.t, self.radosc = t, radosc
	local zl = LD.Z[self.nr]
	if not self.jest or not Swiat.stoi(self.nr) or not Swiat.blisko(zl + LD.DO, zl + LD.OD) then return end
	local C = Swiat.pas(self.nr)
	local cz, cf = {}, {}
	for _, k in self.kibice do
		local h = abs(sin(t * (2.2 * k.w + 4.5 * radosc) + k.f)) * (0.16 + 1.5 * radosc)
		local q = C * k.baza * CF(0, h, 0) * KAT(0, 0, 0.05 * sin(t * 1.7 * k.w + k.f) * (1 + 2 * radosc))
		for _, p in k.cz do
			table.insert(cz, p)
			table.insert(cf, q)
		end
	end
	for _, r in self.ruch do
		local q = C * r.f(t)
		for _, p in r.cz do
			table.insert(cz, p)
			table.insert(cf, q)
		end
	end
	workspace:BulkMoveTo(cz, cf, Enum.BulkMoveMode.FireCFrameChanged)
end
return B
