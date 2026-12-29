--!optimize 2
-- ŚWIAT U GRACZA: gdzie teraz stoi korytarz, wspólne niebo i to, co znika z drogi kamery. Liczby (układ, kolizje) są w LobbyDane.
-- Skille grają zawsze w BoiskoDane.CF, więc przed strzałem na innym pasie przesuwa się cały świat: Swiat.kotwicz(nr).
--   Swiat.nr, Swiat.Z[nr], Swiat.pas(nr) → CFrame, Swiat.lobby() → CFrame    -- układy zmieniają się po kotwiczeniu, więc nie zapamiętuj ich
--   Swiat.gdzie(p) → 0–11                                                    -- p w układzie lobby
--   Swiat.wypchnij(p, r) → p, czekaj                                         -- kolizje i granice; czekaj: kotek pcha się na pas, którego jeszcze nie ma
--   Swiat.dodaj(folder | funkcja(v) | { cz, cf, uklad }) → odłącz()           -- co jedzie ze światem
--   Swiat.kotwicz(nr) → o ile się przesunął (Vector3 w świecie)
--   Swiat.ustaw(p, dt, stoj)                                                 -- co klatkę: okno świata, niebo, dalekie drobiazgi, ściany między kamerą a kotkiem; stoj: trwa skill, więc nic nie wchodzi i nie schodzi
--   Swiat.blok(nr, o) → odłącz()                                             -- pas albo plac (0) wchodzi do okna świata (opis przy oknie)
--   Swiat.stoi(nr, ile) → czy ten pas jest teraz w świecie; ile = 1: wystarczy zarys
--   Swiat.dokoncz(p)                                                         -- pod zasłoną: od razu stawia wszystko, co ma być widać z p; oddaje klatki
--   Swiat.swiatlo(z) → jasność, barwa otoczenia (Lighting ustawia pętla gry)
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local S = require(Wspolne:WaitForChild("Siatki"))
local D = require(script.Parent.LobbyDane)
local BD = require(script.Parent.BoiskoDane)
local Katalog, Nieba = require(script.Parent.Katalog), require(script.Parent.Nieba)
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, max, min, abs, clamp, floor = math.pi, math.max, math.min, math.abs, math.clamp, math.floor
local NEON, WALEC = Enum.Material.Neon, Enum.PartType.Cylinder
local W = { nr = 1, Z = D.Z }

---------------------------------------------------------------- układy
local lobby, pasy = nil, {}
local function licz(nr)
	W.nr = nr
	lobby = BD.CF * CF(0, 0, -D.Z[nr])
	for i, z in D.Z do pasy[i] = BD.CF * CF(0, 0, z - D.Z[nr]) end
end
licz(1)
function W.lobby() return lobby end
function W.pas(nr) return pasy[nr] end
function W.gdzie(p) -- 0: plac z zagrodami
	for i = #D.Z, 1, -1 do if p.Z <= D.Z[i] + BD.TYL then return i end end
	return 0
end

---------------------------------------------------------------- przesuwanie świata
local listy, foldery, funkcje = {}, {}, {}
function W.dodaj(x)
	local gdzie = if type(x) == "function" then funkcje elseif type(x) == "table" and x.cz then listy else foldery
	table.insert(gdzie, x)
	return function()
		local i = table.find(gdzie, x)
		if i then table.remove(gdzie, i) end
	end
end
function W.kotwicz(nr)
	if nr == W.nr or not D.Z[nr] then return Vector3.zero end
	local stary = lobby.Position
	licz(nr)
	local v = lobby.Position - stary
	local cz, cf = {}, {}
	local function daj(p, q)
		if p:IsDescendantOf(workspace) then
			table.insert(cz, p)
			table.insert(cf, q)
		else
			p.CFrame = q -- schowane na czas skilla: BulkMoveTo rusza tylko to, co jest w świecie
		end
	end
	for _, l in listy do -- części świata mają zapisane miejsce w swoim układzie, więc nic się nie rozjeżdża po wielu przesunięciach
		local u = l.uklad()
		for _, q in l.porcje or {} do -- porcja, która jest poza światem, dostanie miejsce dopiero, gdy do niego wejdzie; koszt nie rośnie więc z liczbą krain
			if not q.jest then continue end
			q.nr = nr
			for _, i in q.i do daj(l.cz[i], u * l.cf[i]) end
		end
		for _, i in l.luzem or {} do daj(l.cz[i], u * l.cf[i]) end
		for i = (l.ile or 0) + 1, #l.cz do daj(l.cz[i], u * l.cf[i]) end -- pas w budowie albo coś dołożone po niej
	end
	for _, f in foldery do for _, p in f:GetDescendants() do if p:IsA("BasePart") then daj(p, p.CFrame + v) end end end
	workspace:BulkMoveTo(cz, cf, Enum.BulkMoveMode.FireCFrameChanged)
	for _, f in funkcje do f(v) end
	W.niebo(W.p.Z) -- niebo i słońce od razu, nie w następnej klatce
	return v
end

---------------------------------------------------------------- okno świata: w workspace stoi tylko to, co jest blisko gracza
-- Blok to pas albo plac. Jego części są podzielone na porcje (foldery po ok. 40 części, ułożone wzdłuż z) dwóch rodzajów: zarys, czyli płyta ziemi i wszystko
-- wysokie (z daleka tylko to widać), i reszta. Pas bliżej niż CALY stoi cały, bliżej niż ZARYS sam zarys, dalszego nie ma. Zawsze stoi więc pas gracza z oboma
-- sąsiadami, a nad następnym widać już, co jest za nim. Plac jest ciężki jak dwa i pół pasa, więc schodzi wcześniej i na dwa razy: najpierw głąb z zagrodami.
-- Stopień bloku (stoi, cel): 0 nie ma go, 1 zarys, 2 cały (plac bez zagród), 3 plac z zagrodami.
-- Na klatkę wchodzi albo schodzi jedna porcja (najpierw najbliższa), więc granica pasa nie przycina gry.
-- o: { dom, rodzic, lista = tabela z Swiat.dodaj, poza = { [część] = true } (rusza je kto inny), dodatki = { foldery }, zapora = { części }, zmiana = f(cały), okno = tak }
-- Bez okno blok stoi zawsze i cały (podglądy i próby). zapora: przegroda na końcu pasa, widać ją tylko, dopóki następny pas nie powstał.
local CALY, ZARYS = 100, 230 -- odległość kotka od początku bloku
local PROGI, LUZ = { ZARYS, CALY }, { 16, 16, 6 } -- stopień → od jakiej odległości; LUZ: o tyle dalej schodzi, żeby nie migał na granicy
local PROGI_PLACU = { ZARYS, 60, 22 }
local GLAB = 20 -- od tego z zaczyna się głąb placu: zagrody i to, co między nimi
local PORCJA, WYSOKO = 40, 20
local TAK = { wieza = true, baszta = true, pagorek = true, chmura = true, sklep = true, szyld = true } -- zawsze w zarysie
local NIE = { brama = true, zagroda = true, rabaty = true, mur = true } -- duże, ale z daleka nic nie dają
local bloki = {}
W.bloki = bloki
local gasnie, wchodza = {}, {} -- porcja pojawia się w czterech krokach; gasnie: część → przezroczystość, do której dochodzi
local WCHODZI = 0.36
local function przezr(c, t) if gasnie[c] then gasnie[c] = t else c.Transparency = t end end
local function odslon(w, u)
	for _, c in w.cz do if gasnie[c] then c.Transparency = 1 - (1 - gasnie[c]) * u end end
	if u >= 1 then for _, c in w.cz do gasnie[c] = nil end end
end
local function zZarysu(p, cf) -- siatka ma rozmiar policzony od swojego środka, więc połowa wysokości to jej prawdziwy zasięg
	local n = string.match(p.Name, "^%a+")
	if TAK[n] or NIE[n] then return TAK[n] == true end
	return p.Size.X > 200 or cf.Y + p.Size.Y / 2 > WYSOKO
end
function W.blok(nr, o)
	local l = o.lista
	local b = { nr = nr, dom = o.dom, rodzic = o.rodzic, lista = l, zapora = o.zapora, zmiana = o.zmiana, okno = o.okno, porcje = {}, cel = 0, stoi = 0 }
	b.z0 = if nr == 0 then D.Z[1] + D.OD else D.Z[nr] + D.DO
	b.z1 = if nr == 0 then D.TYL else D.Z[nr] + D.OD
	b.progi = if nr == 0 then PROGI_PLACU else PROGI
	l.gdzie, l.porcje = {}, b.porcje
	for _, p in b.zapora or {} do p.Parent = nil end
	local dz = if nr == 0 then 0 else D.Z[nr]
	for _, zarys in { true, false } do
		local ktore = {}
		for i, p in l.cz do if p.Parent == o.dom and not (o.poza and o.poza[p]) and zZarysu(p, l.cf[i]) == zarys then table.insert(ktore, i) end end
		table.sort(ktore, function(x, y) return if l.cf[x].Z == l.cf[y].Z then x < y else l.cf[x].Z > l.cf[y].Z end)
		local n = max(1, math.ceil(#ktore / PORCJA))
		for j = 1, if #ktore > 0 then n else 0 do
			local q = { i = {}, od = 1, z = 0, jest = false, nr = W.nr, f = Instance.new("Folder") }
			q.f.Name = if zarys then "Zarys" else "Porcja"
			for a = floor((j - 1) * #ktore / n) + 1, floor(j * #ktore / n) do
				local i = ktore[a]
				table.insert(q.i, i)
				q.z += l.cf[i].Z + dz
				l.gdzie[l.cz[i]] = q
				l.cz[i].Parent = q.f
			end
			q.z /= #q.i
			if not zarys then q.od = if nr == 0 and q.z > GLAB then 3 else 2 end
			table.insert(b.porcje, q)
		end
	end
	l.luzem, l.ile = {}, #l.cz -- części poza porcjami (bramka, cień piłki)
	for i, p in l.cz do if not l.gdzie[p] then table.insert(l.luzem, i) end end
	for _, f in o.dodatki or {} do table.insert(b.porcje, { i = {}, od = 2, z = b.z0, jest = false, nr = W.nr, f = f }) end
	for _, q in b.porcje do
		q.f.Parent = if o.okno then nil else o.dom
		q.jest = not o.okno
	end
	if not o.okno then
		b.cel, b.stoi, o.dom.Parent = #b.progi, #b.progi, o.rodzic
	end
	bloki[nr] = b
	return function()
		if bloki[nr] == b then bloki[nr] = nil end
		for i = #wchodza, 1, -1 do
			if wchodza[i].b == b then
				odslon(wchodza[i], 1)
				table.remove(wchodza, i)
			end
		end
		for _, q in b.porcje do q.f:Destroy() end
		for _, p in b.zapora or {} do p:Destroy() end
	end
end
function W.stoi(nr, ile)
	local b = bloki[nr]
	return b ~= nil and b.stoi >= (ile or 2)
end
local function przestaw(b, q, tak, naraz) -- jedna porcja do świata albo z niego
	q.jest = tak
	if not tak then
		for i, w in wchodza do
			if w.q == q then
				odslon(w, 1)
				table.remove(wchodza, i)
				break
			end
		end
		q.f.Parent = nil
		return
	end
	local cz, cf = b.lista.cz, b.lista.cf
	if q.nr ~= W.nr then -- świat się przesunął, gdy jej w nim nie było
		local u = b.lista.uklad()
		for _, i in q.i do cz[i].CFrame = u * cf[i] end
		q.nr = W.nr
	end
	if not naraz and #q.i > 0 then
		local w = { b = b, q = q, cz = {}, t = 0, u = 0.25 }
		for _, i in q.i do
			gasnie[cz[i]] = cz[i].Transparency
			table.insert(w.cz, cz[i])
		end
		odslon(w, w.u)
		table.insert(wchodza, w)
	end
	q.f.Parent = b.dom
	if not b.dom.Parent then b.dom.Parent = b.rodzic end
end
local function okno(z, naraz, stoj) -- → true, gdy stoi już wszystko, co ma stać
	for nr, b in bloki do
		if not b.okno then continue end
		local d = max(0, b.z0 - z, z - b.z1)
		local cel = if stoj then b.cel else 0
		if not stoj then for i, prog in b.progi do if d < prog + (if b.cel >= i then LUZ[i] else 0) then cel = i end end end
		if cel ~= b.cel then
			if b.stoi == 2 and b.zmiana then b.zmiana(false) end -- bramkarz i obrońcy schodzą pierwsi
			b.cel, b.stoi, b.praca = cel, min(b.stoi, cel), true
		end
		if b.zapora and not stoj then
			local n = bloki[nr + 1]
			local tak = b.cel > 0 and (n == nil or (n.cel > 0 and n.stoi == 0))
			if tak ~= (b.zamkniete == true) then
				b.zamkniete = tak
				for _, p in b.zapora do p.Parent = if tak then b.dom else nil end
			end
		end
	end
	for _ = 1, if naraz then 4 else 1 do
		local naj, nq, nb = math.huge, nil, nil
		for _, b in bloki do
			if not b.praca then continue end
			local komplet = true
			for _, q in b.porcje do
				local chce = b.cel >= q.od
				if chce == q.jest then continue end
				komplet = false
				local x = if chce then abs(q.z - z) else 9999 - abs(q.z - z) -- najpierw to, co wchodzi, od najbliższego; schodzi od najdalszego
				if x < naj then naj, nq, nb = x, q, b end
			end
			if komplet then
				b.praca, b.stoi = false, b.cel
				if b.cel == 0 then b.dom.Parent = nil elseif b.cel == 2 and b.zmiana then b.zmiana(true) end
			end
		end
		if not nq then return true end
		przestaw(nb, nq, not nq.jest, naraz)
	end
	return false
end
function W.dokoncz(p)
	W.p = p
	while not okno(p.Z, true) do task.wait() end
end
function W.wypchnij(p, r)
	local q = D.wypchnij(p, r)
	local nr = W.gdzie(q)
	local b = bloki[nr]
	if b and b.okno and nr < #D.Z and not W.stoi(nr + 1) then -- ziemia kończy się razem z tym blokiem, 2.6 studa przed końcem stoi zapora
		local z = b.z0 + 3.4 + r
		if q.Z < z then return V3(q.X, q.Y, z), true end
	end
	return q, false
end

---------------------------------------------------------------- niebo: jedno na cały świat, barwa zależy od pasa. Pod światem morze chmur w barwie horyzontu.
-- Kopuła krainy powstaje razem z jej pasem (W.postaw), a na starcie tylko łąka, noc i papier: im więcej krain, tym dłużej trwałoby wejście do gry.
-- barwy z ekranu; jasne: przeliczone na Neon, inaczej wychodzą białe
local NIEBA = {
	noc = { { 0, RGB(26, 18, 62) }, { 0.40, RGB(44, 28, 96) }, { 0.5, RGB(112, 52, 146) }, { 0.56, RGB(58, 34, 118) }, { 0.70, RGB(32, 24, 84) }, { 1, RGB(18, 14, 48) } },
	papier = { { 0, RGB(150, 128, 98) }, { 0.46, RGB(176, 152, 116) }, { 0.5, RGB(204, 180, 142) }, { 0.58, RGB(186, 160, 122) }, { 1, RGB(140, 114, 84) } },
	szary = { { 0, RGB(16, 16, 26) }, { 0.46, RGB(34, 34, 48) }, { 0.5, RGB(66, 68, 88) }, { 0.57, RGB(34, 35, 50) }, { 0.72, RGB(16, 16, 26) }, { 1, RGB(8, 8, 14) } }, -- Red Thread: atramentowa noc; staje dopiero, gdy jest potrzebna (W.szykujNiebo)
}
local SWIATLO = {}
for i, s in Katalog.STREFY do
	local x, n = Nieba[s.id], {}
	for q, w in x.niebo do n[q] = { w[1], S.E(w[2]) } end
	NIEBA[i], SWIATLO[i] = n, x.swiatlo
end
local ILE = #D.Z
local R, DYM = 920, -17 -- promień nieba i wysokość morza chmur
local GDZIE = {}
for i = 1, ILE - 1 do GDZIE[i] = D.Z[i] + D.DO end -- między którymi pasami zmienia się barwa; plac ma niebo łąki
local function miks(z) -- → numer nieba, ile już następnego (0–1)
	for i = #GDZIE, 1, -1 do
		local x = (GDZIE[i] + 26 - z) / 52
		if x > 0 then
			x = min(1, x)
			return i, x * x * (3 - 2 * x)
		end
	end
	return 1, 0
end
local function barwa(n, x)
	local c = n[1][2]
	for q = 2, #n do
		local a, b = n[q - 1][1], n[q][1]
		local u = clamp((x - a) / (b - a), 0, 1)
		c = c:Lerp(n[q][2], u * u * (3 - 2 * u))
	end
	return c
end
local kopuly, dymy, gory = nil, {}, {} -- kopuly: false, gdy właśnie powstaje
for j, n in NIEBA do dymy[j], gory[j] = barwa(n, 0.5 + DYM / (2 * R)), n[#n][2] end
local morze, wieko, slonce
local nocx, nocr = 0, nil -- noc albo papier na czas skilla
local gz, gn, gnoc = nil, nil, nil -- dla czego niebo jest już ustawione
function W.niebo(z) -- niebo dla gracza stojącego na z (układ lobby)
	if not kopuly then return end
	if not gz or abs(z - gz) > 3 or gn ~= W.nr then -- jedzie za graczem; jest tak daleko, że kroku nie widać
		gz, gn = z, W.nr
		-- środek leży daleko z przodu: przezroczyste siatki rysują się od najdalszego środka, więc efekty zostają przed niebem
		local cf = lobby * CF(0, 0, z - 300)
		for _, m in kopuly do if m then m.CFrame = cf end end
		morze.CFrame, wieko.CFrame = cf * CF(0, DYM, 0) * KAT(0, 0, pi / 2), cf * CF(0, R - 2, 0) * KAT(0, 0, pi / 2)
		if slonce then for _, p in slonce do p.CFrame = lobby * CF(250, 118, z - 640) end end
	elseif gnoc == nocx then
		return
	end
	gnoc = nocx
	local i, x = miks(z)
	if x > 0 and not kopuly[i + 1] then x = 0 end -- jeszcze się buduje, więc trwa poprzednie
	if x < 1 and not kopuly[i] then
		if x > 0 then x = 1 else while i > 1 and not kopuly[i] do i -= 1 end end
	end
	for j = 1, ILE do
		local m = kopuly[j]
		if m then m.Transparency = 1 - (1 - (if j == i then x elseif j == i + 1 and x > 0 then 0 else 1)) * (1 - nocx) end
	end
	for _, n in { "noc", "papier", "szary" } do if kopuly[n] then kopuly[n].Transparency = if n == nocr and nocx > 0 then 0 else 1 end end
	local d, g = dymy[i]:Lerp(dymy[min(ILE, i + 1)], x), gory[i]:Lerp(gory[min(ILE, i + 1)], x)
	if nocr then d, g = d:Lerp(dymy[nocr], nocx), g:Lerp(gory[nocr], nocx) end
	morze.Color, wieko.Color = d, g
	if slonce then
		local w = (if i == 2 then 1 - x elseif i == 1 then x else 0) * (1 - nocx)
		for _, p in slonce do p.Transparency = if w > 0.98 then 0.02 else 1 - w end
	end
end
function W.nastroj(rodzaj, x) -- noc albo papier zastępuje zwykłe niebo (woła Boisko:fala)
	nocr, nocx = if rodzaj == "szary" and not (kopuly and kopuly.szary) then "noc" else rodzaj, x
	if gz then W.niebo(gz) end
end
function W.slonce(cz) -- części słońca pustyni (stawia je strefa)
	slonce, gz = cz, nil
	W.niebo(W.p.Z)
end
function W.swiatlo(z)
	local i, x = miks(z)
	local a, b = SWIATLO[i], SWIATLO[min(ILE, i + 1)]
	return a[1] + (b[1] - a[1]) * x, a[2]:Lerp(b[2], x)
end
local function kopula(j) -- oddaje klatki
	if kopuly[j] ~= nil then return end
	kopuly[j] = false
	local ok, m = pcall(S.niebo, 230, -230, 230, NIEBA[j], true)
	if not ok then
		kopuly[j] = nil -- następny pas spróbuje jeszcze raz
		error(m, 0)
	end
	m.Name, m.Transparency = "Niebo_" .. j, 1
	m.Size *= R / 230 * (if type(j) == "number" then 1 + 0.01 * j else 1.02 + 0.01 * ILE) -- następne niebo leży za poprzednim, nocne za wszystkimi
	m.Parent = W.dom
	kopuly[j], gz = m, nil
	W.niebo(W.p.Z)
end
function W.szykujNiebo(rodzaj) if kopuly then kopula(rodzaj) end end -- oddaje klatki
function W.postaw(rodzic, nr) -- niebo; woła je Lobby.nowe i Boisko.nowe (nr: którego pasa)
	if not W.dom then
		W.dom = Instance.new("Folder")
		W.dom.Name, W.dom.Parent = "Niebo", rodzic
		local function tarcza()
			local p = Instance.new("Part")
			p.Name, p.Shape, p.Size, p.Material = "Tarcza", WALEC, V3(1, 2 * R, 2 * R), NEON
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Parent = true, false, false, false, false, W.dom
			return p
		end
		morze, wieko = tarcza(), tarcza()
		kopuly = {}
	end
	local ile, blad = 0, nil -- naraz: każde niebo to jedna duża siatka i czekanie na nie po kolei wydłużało start gry
	for _, j in { 1, "noc", "papier", nr } do
		ile += 1
		task.spawn(function()
			local ok, e = pcall(kopula, j)
			if not ok then blad = blad or e end
			ile -= 1
		end)
	end
	while ile > 0 do task.wait() end
	if blad then error(blad, 0) end
end

---------------------------------------------------------------- co widać: dalekie drobiazgi gasną, a to, co stanęło między kamerą a kotkiem, robi się przezroczyste
W.p = D.START -- ostatnie miejsce gracza
local drobne, zaslony = {}, {}
local DALEKO, ZNIKA = 190, 30
function W.drobne(cz, z, d) table.insert(drobne, { cz = cz, z = z, t = 0, d = d or DALEKO }) end -- z: gdzie stoją (układ lobby); d: z jak daleka kamera jeszcze je widzi (niebo krainy podaje swoje, żeby nie świeciło nad sąsiednią)
function W.zaslona(cz, bryly, gui) -- bryly: { { róg, róg }, … } w układzie lobby
	local z0, z1 = math.huge, -math.huge
	for _, q in bryly do z0, z1 = min(z0, q[1].Z), max(z1, q[2].Z) end
	table.insert(zaslony, { cz = cz, bryly = bryly, gui = gui, t = 0, jest = 0, z0 = z0, z1 = z1 })
end
function W.sprzataj() -- po usunięciu pasa albo lobby: wyrzuca z obu list to, czego już nie ma
	for _, l in { drobne, zaslony } do
		for i = #l, 1, -1 do if #l[i].cz == 0 or not l[i].cz[1].Parent then table.remove(l, i) end end
	end
end
function W.blisko(z0, z1) return W.p.Z > z0 - 45 and W.p.Z < z1 + 45 end -- czy warto animować to, co stoi między z0 a z1
local function przecina(a, b, k, d) -- czy odcinek k → k + d przechodzi przez bryłę o rogach a, b
	local u0, u1 = 0, 1
	for o = 1, 3 do
		local p, q, x, y
		if o == 1 then p, q, x, y = k.X, d.X, a.X, b.X elseif o == 2 then p, q, x, y = k.Y, d.Y, a.Y, b.Y else p, q, x, y = k.Z, d.Z, a.Z, b.Z end
		if abs(q) < 1e-4 then
			if p < x or p > y then return false end
		else
			local s, e = (x - p) / q, (y - p) / q
			if s > e then s, e = e, s end
			u0, u1 = max(u0, s), min(u1, e)
			if u0 > u1 then return false end
		end
	end
	return true
end
function W.ustaw(p, dt, stoj)
	local skok = abs(p.Z - W.p.Z) > 40 -- przeniesiony, a nie przyszedł: ma od razu na czym stać
	W.p = p
	if skok then W.szybko = true end
	if okno(p.Z, W.szybko, stoj) then W.szybko = false end
	for i = #wchodza, 1, -1 do
		local w = wchodza[i]
		w.t += dt
		local u = min(1, 0.25 * math.ceil(4 * w.t / WCHODZI + 1e-3))
		if u ~= w.u then
			w.u = u
			odslon(w, u)
			if u >= 1 then table.remove(wchodza, i) end
		end
	end
	W.niebo(p.Z)
	local k = lobby:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	for _, g in drobne do
		local t = floor(clamp((abs(g.z - k.Z) - g.d) / ZNIKA, 0, 1) * 6 + 0.5) / 6
		if t ~= g.t then
			g.t = t
			for _, c in g.cz do przezr(c, t) end
		end
	end
	local d = p + V3(0, 3, 0) - k
	local od, do_ = min(k.Z, p.Z), max(k.Z, p.Z)
	for _, z in zaslony do
		if z.t == 0 and (z.z1 < od or z.z0 > do_) then continue end -- nie leży między kamerą a kotkiem
		local cel = 0
		for _, q in z.bryly do if przecina(q[1], q[2], k, d) then cel = 0.86 end end
		if z.t ~= cel then
			z.t = if z.t < cel then min(cel, z.t + dt * 5) else max(cel, z.t - dt * 4)
			if abs(z.t - z.jest) > 0.05 or z.t == cel then
				z.jest = z.t
				for _, c in z.cz do przezr(c, z.t) end
				if z.gui then for _, g in z.gui do g.Enabled = z.t < 0.4 end end
			end
		end
	end
end
return W
