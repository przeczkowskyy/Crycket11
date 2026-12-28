--!native
--!optimize 2
-- Otwieranie ROYAL ORB (kule za Robux): „Tron o północy”. Nad nocnym stadionem z chmur zjeżdża królewska sala, serce kuli łamie trzy złote obręcze, kula otwiera się
-- jak kwiat, a zwierzak skacze na tron. Znak sceny: wielki księżyc za tronem w barwie rzadkości; DIVINE otwiera go jak bramę, SECRET gasi go i robi z niego głowę lisa.
--   KulaKrola.przygotuj()      buduje siatki i salę w tle (woła ekran sklepu; wolno wiele razy);   KulaKrola.gotowe() → czy scena może ruszyć od razu
--   k = KulaKrola.graj({ zwierzaki = { { uid, id, dochod } }, zostalo, napis = function(co, dane) end, dzwiek = function(co, nr) end, powrot })
--   k:ustaw(dt) → czy już koniec (wtedy ekran pokazuje przyciski, a scena dalej żyje);  k:kamera() → CFrame, FOV;  k:przyspiesz() od razu na koniec;  k:usun()
--   k:etykiety() → { { i, p = punkt w świecie nad zwierzakiem, od = sekundy od lądowania } } przy kilku kulach
--   napis: "wypadl" { i, id, dochod, klasa, glowny, t = chwila na osi czasu (k.t) }  "schowaj"  "grupa" { suma }  "zostalo" { ile }  "koniec"
-- Cała scena to funkcja czasu (oś: KulaKrolaCzas.luau), więc pominięcie to przeskok. Wynik zna serwer, zanim scena ruszy, a blask nigdy nie idzie wyżej niż prawda.
-- Sala stoi 3000 studów nad boiskiem, poza kopułą nieba gry. Kamerę ustawia ekran (RobuxPokaz.luau), światło gry zapamiętuje i oddaje ta scena (k:usun()).
-- Kształty i ruch obręczy i płatków: swiat/kula_krola/ (Blender). Podgląd klatka po klatce i testy: narzedzia/podglad/podglad_kuli.py.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local Crycket = RS:WaitForChild("Crycket")
local L = require(RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local Z = require(Crycket:WaitForChild("Zwierzaki"))
local S = require(script.Parent:WaitForChild("KulaKrolaSiatki"))
local Czas = require(script.Parent:WaitForChild("KulaKrolaCzas"))
local G = require(script.Parent:WaitForChild("KulaKrolaGesty"))
local D = require(script.Parent:WaitForChild("KulaKrolaDane"))
local U, R = D.UKLAD, D.RUCH
local V3, CF, KAT, C3 = Vector3.new, CFrame.new, CFrame.Angles, Color3.new
local sin, cos, pi, max, min, abs, exp, floor, clamp, rad = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.exp, math.floor, math.clamp, math.rad
local TAU, Y, BIEL = 2 * pi, Vector3.yAxis, C3(1, 1, 1)
local gladko, udzial, wyjscie, sprezyscie, mix, los = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los
local HEX = Color3.fromHex

local K = {}
K.__index = K
K.BAZA = CF(0, 3000, 0) * KAT(0, rad(45), 0) -- obrót: światło dnia (stałe w całej grze) pada wtedy na salę z lewej strony widza
local BAZA = K.BAZA
local NAZWA = { [0] = "spokoj" } -- numer rzadkości → nazwa
for id, r in Katalog.RZADKOSCI do if r.moc and U.BARWY[id] then NAZWA[r.moc] = id end end
NAZWA[3], NAZWA[4], NAZWA[5], NAZWA[6], NAZWA[7], NAZWA[8] = "rare", "epic", "legendary", "mythic", "divine", "secret"
local ZLOTO, KREM, FIOLET, GRANAT = HEX("FFC83C"), HEX("FFF4D8"), HEX("A864FF"), HEX("4A74F0")
local CENTR = V3(0, 6.3, 2.5) -- przy kilku kulach wszystko dzieje się wyżej, nad głowami gotowych zwierzaków
local PEKA = V3(0, 6.1, 5.0) -- tu pękają szybkie kule
local ILE_KOSTEK, ILE_ISKIER, ILE_PIOR = 60, 12, 12

---------------------------------------------------------------- części: wielkość 0 chowa, zmiana idzie do silnika tylko wtedy, gdy coś się zmieniło
local function rzecz(m, przezr, neon)
	m.Transparency = 1
	return { m = m, b = m.Size, p = przezr or 0, w = false, neon = neon }
end
local function daj(x, cf, k)
	k = k or 1
	local jest = if type(k) == "number" then k > 0.004 else min(k.X, k.Y, k.Z) > 0.004
	if jest ~= x.w then
		x.w = jest
		x.m.Transparency = if jest then x.p else 1
	end
	if not jest then return end
	if x.k ~= k then
		x.k = k
		x.m.Size = x.b * k
	end
	L.stan(x.m, BAZA * cf)
end
local function krycie(x, p) -- przezroczystość rzeczy ze światła (snopy, kręgi)
	p = floor(p * 50 + 0.5) / 50
	if x.p == p then return end
	x.p = p
	if x.w then x.m.Transparency = p end
end
local function maluj(x, c)
	if x.c == c then return end
	x.c = c
	x.m.Color = if x.neon then L.E(c) else c
end

---------------------------------------------------------------- budowa: raz na grę, w tle
local sala, stan, pusto = nil, nil, 0 -- stan: nil | "budowa" | "gotowa"
local function zbuduj()
	local dom = Instance.new("Folder")
	dom.Name = "SalaKrola"
	local s = { dom = dom, tlo = {}, dol = {} }
	local function kopia(n, przezr)
		local x = rzecz(S.kopia(n, dom), przezr, D.MODELE[n] ~= nil and D.MODELE[n].neon == true)
		return x
	end
	local function ile(n, liczba, przezr)
		local w = table.create(liczba)
		for i = 1, liczba do w[i] = kopia(n, przezr) end
		return w
	end
	local function blok(przezr) -- gładki snop światła
		local m = Instance.new("Part")
		m.Anchored, m.CanCollide, m.CanTouch, m.CanQuery, m.CastShadow, m.Material, m.Size, m.Parent = true, false, false, false, false, Enum.Material.Neon, V3(1, 1, 1), dom
		return rzecz(m, przezr, true)
	end
	-- to, co się nie rusza
	s.stoi = {}
	for _, x in { { "podloga", CFrame.identity }, { "schody", CFrame.identity }, { "tron", CF(U.TRON) } } do table.insert(s.stoi, { kopia(x[1]), x[2], 1 }) end
	for _, q in U.KOLUMNY do table.insert(s.stoi, { kopia("kolumna"), CF(q[1], 0, q[2]), 1 }) end
	-- widać je tylko z dołu, gdy sala zjeżdża: okna wieży, stadion, maszty
	table.insert(s.dol, { kopia("spod"), CFrame.identity, false })
	table.insert(s.dol, { kopia("okna"), CFrame.identity, false })
	table.insert(s.dol, { kopia("stadion"), CF(U.STADION), true })
	for _, q in U.MASZTY do
		local cf = CF(U.STADION + V3(q[1], 0, q[2])) * KAT(0, math.atan2(-q[1], -q[2]), 0)
		table.insert(s.dol, { kopia("maszt"), cf, true })
		table.insert(s.dol, { kopia("lampy"), cf, true })
	end
	s.niebo, s.gwiazdy = kopia("niebo"), kopia("gwiazdy")
	s.niebo.neon, s.gwiazdy.neon = false, false -- barwy mają w wierzchołkach
	s.chmury = {}
	for i, q in U.CHMURY do s.chmury[i] = { x = kopia("chmura" .. q[1]), p = V3(q[2], q[3], q[4]), k = q[5], o = KAT(0, rad(q[6]), 0) } end
	s.ogien, s.zar, s.plotno, s.drzewce, s.godlo = ile("ogien", 6), ile("zar", 6), ile("plotno", 6), ile("drzewce", 6), ile("godlo", 6)
	s.ksiezyc = { kopia("ksiezycL"), kopia("ksiezycP") }
	s.promien = ile("promien", 12, 0.84)
	s.slup = { blok(0.88), blok(0.80) }
	s.krag = ile("pierscien", 4, 0.25)
	-- kula
	s.postument, s.korona, s.lapka, s.ziarno = kopia("postument"), kopia("korona"), kopia("lapka"), kopia("ziarno")
	s.platek, s.lisc = {}, ile("lisc", 6)
	for i = 0, 5 do s.platek[i + 1] = kopia("platek" .. i) end
	s.obrecz = { ile("obrecz", 8), ile("obrecz", 8), ile("obrecz", 8) }
	s.kulka, s.podest = ile("kulka", 10), ile("podest", 4)
	-- wyjątkowe rzadkości
	s.krysztal, s.pioro, s.wrota = ile("krysztal", 8), ile("pioro", ILE_PIOR), kopia("wrota")
	s.zacmienie, s.ucho, s.slepie, s.ogon = kopia("zacmienie"), ile("ucho", 2), ile("slepie", 2), ile("ogon", 7)
	s.ognik, s.ognikS = ile("ogien", 7), ile("zar", 7)
	-- kostki i iskierki
	s.kostki, s.iskry = {}, {}
	for i = 1, ILE_KOSTEK do s.kostki[i] = rzecz(L.kopia("kostka", dom), 0, true) end
	for i = 1, ILE_ISKIER do s.iskry[i] = rzecz(L.kopia("krzyz", dom), 0, true) end
	-- lampy: przy kuli i zwierzaku, przy obu pochodniach tronu
	s.lampy = {}
	for i = 1, 3 do
		local m = Instance.new("Part")
		m.Name, m.Anchored, m.CanCollide, m.CanTouch, m.CanQuery, m.Transparency, m.Size, m.Parent = "Lampa", true, false, false, false, 1, V3(0.2, 0.2, 0.2), dom
		local l = Instance.new("PointLight")
		l.Shadows, l.Range, l.Brightness, l.Parent = false, if i == 1 then 20 else 24, 0, m
		s.lampy[i] = { m = m, l = l }
	end
	return s
end
function K.przygotuj() -- oddaje klatki; po błędzie następne wywołanie próbuje od nowa (najwyżej trzy razy)
	if stan or pusto >= 3 then return end
	stan = "budowa"
	local ok, e = pcall(function()
		for _, n in S.NAZWY do S.wzor(n) end
		S.rozwin()
		L.wzor("kostka")
		L.wzor("krzyz")
		for id in Oferta.wg.PETY do Z.przygotuj(id) end
		sala = zbuduj()
	end)
	stan = if ok then "gotowa" else nil
	if not ok then
		pusto += 1
		warn("ROYAL ORB: sala nie powstała: " .. tostring(e))
	end
end
function K.gotowe() return stan == "gotowa" and sala.zajeta == nil end
function K.buduje() return stan == "budowa" end
function K.dom() return if sala then sala.dom else nil end -- do podglądu i testów

---------------------------------------------------------------- start
local function klasa(id) return Katalog.RZADKOSCI[Oferta.wg.PETY[id].rzadkosc].moc end
K.klasa = klasa
local ostatnio = -99 -- kiedy skończyła się poprzednia scena: następna kula z rzędu nie powtarza zjazdu sali
-- miejsca pozostałych zwierzaków: najlepsze na podestach przy tronie, reszta w przednim rzędzie od środka
local MIEJSCA = {}
for _, q in U.PODESTY do table.insert(MIEJSCA, V3(q[1], q[3], q[2])) end
for _, i in { 3, 2, 4, 1, 5 } do table.insert(MIEJSCA, V3(U.PRZOD[i], 0, U.PRZOD_Z)) end

function K.graj(o)
	local lista = {}
	for i, z in o.zwierzaki do lista[i] = { id = z.id, dochod = z.dochod, klasa = klasa(z.id), i = i } end
	table.sort(lista, function(a, b) return if a.klasa ~= b.klasa then a.klasa < b.klasa else a.i < b.i end) -- najlepsza na koniec
	local klasy = {}
	for i, z in lista do klasy[i] = z.klasa end
	local spokojnie = GuiService.ReducedMotionEnabled
	local wjazd = o.wjazd
	if wjazd == nil then wjazd = os.clock() - ostatnio > 2.5 end
	local p = Czas.plan(klasy, wjazd)
	local k = setmetatable({ t = 0, p = p, lista = lista, n = #lista, o = o, spokojnie = spokojnie, dz = 1, zgloszone = {}, zostalo = o.zostalo or 0, s = sala, klasa = p.klasa, barwyR = U.BARWY[NAZWA[p.klasa]] }, K)
	sala.zajeta = k
	local ok, e = pcall(k._start, k)
	if not ok then -- nic po sobie nie zostawia: ekran pokaże wynik w rysunku
		pcall(k.usun, k)
		error(e, 0)
	end
	return k
end
function K:_start()
	for i, z in self.lista do
		z.z = Z.nowy(z.id, "zwykly", if i == self.n then U.SKALA else 1.22)
		z.z:pokaz(true, sala.dom)
		z.czub = G.CZUBEK[z.id]
		if i < self.n then z.miejsce = MIEJSCA[self.n - i] end
	end
	self:_wlasnaKorona(false)
	for _, x in sala.stoi do daj(x[1], x[2], x[3]) end
	self:_swiatloZapamietaj()
	self:_klucze()
	sala.dom.Parent = workspace -- przed pierwszą klatką: BulkMoveTo rusza tylko to, co jest w świecie
	self:_klatka(0)
end
function K:_wlasnaKorona(tak) -- korona, z którą zwierzak przyszedł: czeka, aż ta wielka wyląduje mu na głowie
	local g = self.lista[self.n]
	local n = g.czub and g.czub[2]
	if not n or self.klasa < Czas.DUZE then return end
	for i, c in g.z.cz do if c.kosc == n then g.z.m[i].Transparency = if tak then 0 else 1 end end
end
function K:_napis(co, dane)
	if self.o.napis then self.o.napis(co, dane) end
end

---------------------------------------------------------------- światło gry: zapamiętane, zmieniane łagodnie, oddane takie samo; tego, co w trakcie zmienił ktoś inny, nie rusza
local POLA = { "Ambient", "OutdoorAmbient", "Brightness" }
function K:_swiatloZapamietaj()
	self.bylo, self.dane = {}, {}
	for _, n in POLA do self.bylo[n] = Lighting[n] end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name, cc.Parent = "KulaKrola", workspace.CurrentCamera
	self.cc = cc
end
function K:_swiatlo(x, kolor) -- x: 0 światło gry, 1 noc w sali
	x = floor(x * 40 + 0.5) / 40
	if self.swX == x and self.swK == kolor then return end
	self.swX, self.swK = x, kolor
	local cel = { Ambient = kolor, OutdoorAmbient = kolor, Brightness = 1.30 }
	for _, n in POLA do
		if self.dane[n] ~= nil and Lighting[n] ~= self.dane[n] then self.dane[n] = nil self.bylo[n] = nil continue end -- przestawił je ktoś inny
		local b = self.bylo[n]
		if b == nil then continue end
		Lighting[n] = if n == "Brightness" then mix(b, cel[n], x) else b:Lerp(cel[n], x)
		self.dane[n] = Lighting[n]
	end
end
function K:_swiatloOddaj()
	for _, n in POLA do
		if self.dane[n] ~= nil and self.bylo[n] ~= nil and Lighting[n] == self.dane[n] then Lighting[n] = self.bylo[n] end
	end
	self.cc:Destroy()
end

---------------------------------------------------------------- barwy
function K:_barwa(t) -- księżyc, światło (na ekranie) i siła blasku 0–1
	local a, b, od = Czas.barwa(self.p, t)
	local x = if a == 0 then gladko(0, 0.25, od) else 1 -- przy uderzeniu barwa zapala się od razu (środek między dwiema barwami byłby szary), a gaśnie łagodnie
	local A, B = U.BARWY[NAZWA[a]], U.BARWY[NAZWA[b]]
	if x >= 1 then return A[1], A[2] end
	return B[1]:Lerp(A[1], x), B[2]:Lerp(A[2], x)
end

---------------------------------------------------------------- kamera: klucze { czas, miejsce, cel, kąt }, między nimi gładka krzywa
function K:_klucze()
	local p, w = self.p, {}
	local function k(t, x, y, z, a, b, c, f) table.insert(w, { t, x, y, z, a, b, c, f }) end
	local g = p.klasa
	local kilka = p.n > 1
	local dy = if kilka then CENTR.Y - U.WISI.Y else 0
	if p.wjazd and not self.spokojnie then
		k(0, 0, -26, 66, 0, -20, 0, 62)
		k(0.50, 0, -8, 43, 0, -1, 0, 55)
		k(1.02, 0, 7.4, 26, 0, 5.8, -6, 48)
	else
		k(0, 0, 7.0, 21, 0, 5.6, -5, 46)
	end
	if kilka then
		k(p.stoi + 0.62, 0, 8.2, 19.5, 0, 5.5, -4, 46)
		if p.n > 2 then k(p.kula - 0.35, 0, 7.8, 18.4, 0, 5.4, -4, 45) end
	end
	k(p.kula + 0.02, 0, 5.9 + dy, 16.4, 0, 5.5 + dy, 0, 38)
	k(p.serce[1], 0, 5.7 + dy, 15.4, 0, 5.4 + dy, 0, 37)
	k(p.serce[#p.serce] + 0.02, 0, 5.5 + dy, 14.0, 0, 5.3 + dy, 0, 37)
	if p.akt then -- SECRET: kamera odjeżdża nisko, bo nad tronem wyrasta głowa lisa
		k(p.akt + 0.34, 0, 4.2 + 0.4 * dy, 15.4, 0, 7.6, -8, 46)
		k(p.akt + 0.80, 0, 3.0 + 0.4 * dy, 17.6, 0, 11.4, -14, 57)
		k(p.akt + 1.52, 0, 3.0 + 0.4 * dy, 16.9, 0, 11.6, -14, 56)
	end
	k(p.kwiat - 0.10, 0, 4.4 + 1.6 * dy, 12.7, 0, 4.3 + 1.6 * dy, 0, 36)
	if g == 7 then -- skrzydlate wzbijają się wysoko; przy kilku kulach startują wyżej, więc i kamera patrzy wyżej
		k(p.kwiat + 0.24, 0, 4.8 + dy, 16.6 + 0.8 * dy, 0, 9.0 + 0.9 * dy, -6, 50)
		k(p.kwiat + 0.75, 0, 5.2 + dy, 15.6 + 0.4 * dy, 0, 9.7 + 0.2 * dy, -8, 48)
	elseif g == 6 then
		k(p.kwiat + 0.24, 0, 5.0 + dy, 15.4, 0, 9.3 + 0.2 * dy, -5, 48)
		k(p.kwiat + 0.62, 0, 5.0 + dy, 14.8, 0, 10.0 + 0.2 * dy, -6, 47)
	else
		k(p.kwiat + 0.24, 0, 5.8 + dy, 15.0, 0, 7.9 + 0.5 * dy, -2, 47)
	end
	-- zwierzak na tronie: stopy zawsze na 67% wysokości ekranu (niżej są nazwa i przyciski), a czubek głowy pod napisem rzadkości, więc wyższy zwierzak ma dalszą kamerę
	local function portret(t, dalej, f)
		local z = 3.15 * (min(self.lista[self.n].z.wys, 5.9) + 0.3) - 8 + dalej
		local y = U.SIEDZI.Y + 0.17 * 2 * math.tan(rad(f / 2)) * (z + 8)
		k(t, 0, y - 0.25, z, 0, y, -8, f)
	end
	portret(p.siada + 0.04, 2.0, 39)
	portret(p.siada + 0.60, 1.0, 36)
	if kilka then
		portret(p.grupa, 0.5, 35)
		if p.n > 5 then k(p.grupa + 0.85, 0, 8.0, 18.4, 0, 4.6, -3.6, 50) else k(p.grupa + 0.85, 0, 7.5, 15.0, 0, 6.5, -3.6, 43) end -- bez przedniego rzędu można podejść bliżej
	else
		portret(p.koniec, 0, 34)
	end
	self.kk = w
end
local KIEDY_DRGA = 0.34
function K:kamera()
	local t, p, w = self.t, self.p, self.kk
	local function q(i) return L.klucze(w, t, i) end
	local miejsce, cel, fov = V3(q(2), q(3), q(4)), V3(q(5), q(6), q(7)), q(8)
	if p.wjazd and not self.spokojnie then
		local d = V3(0, -self:_zjazd(t), 0)
		miejsce, cel = miejsce + d, cel + d
	end
	if not self.spokojnie then
		local nr, od = Czas.uderzenie(p, t)
		if nr > 0 and t < p.cisza then miejsce += V3(0, 0, -0.55 * exp(-7 * od) * min(1, od / 0.03)) end -- skok bliżej przy każdym uderzeniu
		local a = (if t >= p.siada then exp(-9 * (t - p.siada)) * (if p.klasa == 6 then 0.42 else 0.16) else 0) + (if t >= p.kwiat then 0.12 * exp(-8 * (t - p.kwiat)) else 0)
		if a > 0.004 then miejsce += V3(a * 0.6 * sin(t * 61), a * sin(t * 73), 0) end
		if t > p.koniec then -- na końcu kamera ledwo pływa
			local x = gladko(0, 2, t - p.koniec)
			miejsce += V3(0.55 * sin((t - p.koniec) * 0.45) * x, 0.12 * sin((t - p.koniec) * 0.7) * x, 0)
		end
	end
	local v = workspace.CurrentCamera.ViewportSize
	local proporcje = if v and v.Y > 0 then v.X / v.Y else 1.78
	if proporcje < 1.6 then fov = math.deg(2 * math.atan(math.tan(rad(fov / 2)) * min(1.7, 1.6 / proporcje))) end -- wąski ekran (tablet, telefon w pionie): szerszy kąt, żeby nic nie wyszło za kadr
	return BAZA * CFrame.lookAt(miejsce, cel), fov
end
function K:_zjazd(t) return if self.p.wjazd and not self.spokojnie then 17 * (1 - wyjscie(udzial(0, 1.05, t), 3)) else 0 end

---------------------------------------------------------------- sala
function K:_sala(t, ks, sw)
	local s, p = self.s, self.p
	local zj = self:_zjazd(t)
	local zd = V3(0, -zj, 0)
	local naDole = p.wjazd and not self.spokojnie and t < 1.25
	for _, x in s.dol do daj(x[1], if x[3] then x[2] + zd else x[2], if naDole then 1 else 0) end
	daj(s.niebo, CF(zd), 1)
	daj(s.gwiazdy, CF(zd), 1)
	local rozst = if naDole then 1 - 0.42 * (1 - gladko(0.05, 1.05, t)) else 1 -- chmury rozchodzą się przed salą
	for i, c in s.chmury do daj(c.x, CF(c.p * V3(rozst, 1, 1) + V3(0.7 * sin(0.21 * t + i * 1.7), 0.25 * sin(0.33 * t + i), 0)) * c.o, c.k) end

	local nr, od = Czas.uderzenie(p, t)
	local bicie = if nr > 0 then exp(-6 * od) else 0
	local cicho = gladko(p.cisza - 0.05, p.cisza + 0.10, t) * (1 - gladko(p.kwiat, p.kwiat + 0.10, t))
	local ciemno = if p.akt then gladko(p.akt + 0.05, p.akt + 0.30, t) * (1 - gladko(p.siada - 0.05, p.siada + 0.25, t)) else 0
	self.bicie, self.cicho, self.ciemno = bicie, cicho, ciemno
	-- pochodnie parami od wejścia; w ciszy przygasają, a SECRET gasi je jedną po drugiej
	for i = 1, 6 do
		local para = (i + 1) // 2
		local q = U.KOLUMNY[i]
		local x = sprezyscie(udzial(p.pochodnie[para], p.pochodnie[para] + 0.30, t)) * (1 - 0.55 * cicho) * (1 + 0.22 * bicie)
		if p.akt then x *= 1 - gladko(p.akt + 0.10 * (para - 1), p.akt + 0.10 * para, t) * (1 - sprezyscie(udzial(p.siada, p.siada + 0.3, t))) end
		local f = t * 9 + i * 2.1
		local k = V3(x * (1 + 0.05 * sin(f * 1.3)), x * (1 + 0.11 * sin(f) + 0.06 * sin(f * 2.3)), x)
		local cf = CF(q[1], 11.0, q[2]) * KAT(0.04 * sin(f * 0.7), i * pi / 2, 0.05 * sin(f * 0.9))
		daj(s.ogien[i], cf, k)
		daj(s.zar[i], CF(q[1], 11.0, q[2] + 0.5) * cf.Rotation, k)
		maluj(s.ogien[i], sw)
		maluj(s.zar[i], KREM)
	end
	-- sztandary rozwijają się w barwie rzadkości, gdy zwierzak siada na tronie
	local ileS = if p.klasa <= 3 then 2 elseif p.klasa == 4 then 4 else 6
	for i = 1, 6 do
		local q = U.KOLUMNY[7 - i]
		local od_ = t - p.siada - 0.05 * ((i + 1) // 2)
		local x = if i <= ileS then wyjscie(udzial(0, 0.34, od_), 3) else 0
		local cf = CF(V3(q[1], 0, q[2]) + U.SZTANDAR) * KAT(-0.02 + 0.035 * sin(t * 1.6 + i) * x, 0, 0)
		daj(s.plotno[i], cf, V3(1, x * (1 + 0.05 * exp(-6 * max(0, od_ - 0.34)) * sin(max(0, od_ - 0.34) * 22)), 1))
		daj(s.drzewce[i], cf, if x > 0 then min(1, x * 4) else 0)
		daj(s.godlo[i], cf, sprezyscie(udzial(0.26, 0.50, od_)))
		maluj(s.plotno[i], self.barwyR[3])
	end
	-- księżyc: spokojny, potem w barwie uderzenia; DIVINE rozsuwa połówki, SECRET powiększa go i zasłania
	local brama = if p.klasa == 7 then wyjscie(udzial(p.serce[5], p.serce[5] + 0.9, t), 3) else 0
	local urosl = if p.akt then 1 + 0.52 * gladko(p.akt, p.akt + 0.6, t) else 1 -- większy od tarczy, więc zostaje złoty brzeg
	self.brama = brama
	for i, x in s.ksiezyc do
		daj(x, CF(U.KSIEZYC + V3((i * 2 - 3) * 21 * brama, 0, 0)), urosl * (1 + 0.035 * bicie))
		maluj(x, ks)
	end
	daj(s.wrota, CF(U.KSIEZYC + V3(0, 0, -0.6)), if brama > 0 then 1 + 0.02 * sin(t * 2) else 0)
	-- snopy światła zza księżyca
	local moc = gladko(p.stoi + 0.1, p.stoi + 0.7, t) * (0.72 + 0.28 * min(1, nr / 3)) * (1 - 0.94 * cicho) * (1 - 0.8 * ciemno)
	if t > p.kwiat then moc *= 1 + 0.18 * exp(-3 * (t - p.kwiat)) end
	for i, x in s.promien do
		local q = if i % 2 == 0 then 1 else 0.78
		local a = rad(30 * i + 15) + (if self.spokojnie then 0 else 0.05 * t)
		daj(x, CF(U.KSIEZYC + V3(0, 0, -2 - 0.06 * i)) * KAT(0, 0, a), V3(q * (0.55 + 0.45 * moc) * urosl, max(0, moc * (0.95 + 0.1 * bicie)) * q * urosl, 1))
		maluj(x, sw:Lerp(KREM, 0.45)) -- jaśniej niż księżyc: czysta barwa na fiolecie nieba robi się brudna
	end
	daj(s.postument, CF(U.POSTUMENT), if p.n == 1 then 1 else 0)
end

---------------------------------------------------------------- SECRET: własny akt, którego nie da się pomylić z niczym innym
function K:_sekret(t, sw)
	local s, p = self.s, self.p
	local a = p.akt
	if not a then
		if s.zacmienie.w then daj(s.zacmienie, CFrame.identity, 0) end
		for i = 1, 7 do
			for _, x in { s.ogon[i], s.ognik[i], s.ognikS[i] } do if x.w then daj(x, CFrame.identity, 0) end end
			if i <= 2 then for _, x in { s.ucho[i], s.slepie[i] } do if x.w then daj(x, CFrame.identity, 0) end end end
		end
		return
	end
	local c = U.KSIEZYC + V3(0, 0, 1.6)
	local wjezdza = wyjscie(udzial(a + 0.12, a + 0.62, t), 3)
	local k = 1.30
	daj(s.zacmienie, CF(c + V3(44 * (1 - wjezdza), 9 * (1 - wjezdza), 0)), if t > a + 0.12 then k else 0)
	for i = 1, 2 do
		local z = i * 2 - 3
		local x = sprezyscie(udzial(a + 0.60 + 0.05 * i, a + 0.90 + 0.05 * i, t))
		local strzyg = 0.05 * max(0, sin(t * 1.1 + i)) ^ 12 * sin(t * 24)
		daj(s.ucho[i], CF(c + V3(z * 10.2, 14.2, -0.4)) * KAT(0, if i == 1 then pi else 0, 0) * CF(0, 0, if i == 1 then -2 * k else 0) * KAT(0, 0, -0.30 + strzyg), V3(k, k * max(0, x), k))
		local o = udzial(a + 0.92, a + 1.06, t)
		local mruga = if t > p.koniec and (t * 0.21) % 1 < 0.03 then 0.15 else 1
		daj(s.slepie[i], CF(c + V3(z * 13.0, 2.2, 3.0)) * KAT(0, if i == 1 then 0 else pi, 0), if o > 0 then V3(1.5, 1.7 * max(0.06, o) * mruga, 1) else 0)
	end
	-- siedem lisich ogni zapala się po kolei; za każdym wyrasta olbrzymi ogon z nocnego nieba. Przed otwarciem ognie wlatują do kuli, a potem krążą nad tronem.
	for i = 1, 7 do
		local t0 = Czas.ognik(a, i)
		local kat = rad(-78 + 26 * (i - 1))
		local x = sprezyscie(udzial(t0, t0 + 0.42, t))
		daj(s.ogon[i], CF(c + V3(0, 0, -1.2 - 0.12 * i)) * KAT(0, 0, -kat + 0.035 * sin(t * 1.4 - i * 0.7)) * CF(0, 15, 0), V3(k * 1.12, k * 1.12 * max(0, x), k))
		local baza = V3(9.4 * sin(kat), 5.2 + 6.6 * cos(kat), -7.6)
		local wpada = gladko(p.cisza - 0.10 + 0.02 * i, p.kwiat - 0.04, t)
		local pos = baza + V3(0, 0.25 * sin(t * 2 + i), 0)
		local w = sprezyscie(udzial(t0, t0 + 0.24, t)) * (1 - gladko(0.75, 1, wpada))
		if t >= p.siada then -- drugi raz: nad tronem, łagodnym łukiem
			local v = udzial(p.siada + 0.10 + 0.07 * i, p.siada + 0.45 + 0.07 * i, t)
			w = sprezyscie(v) * 0.8
			pos = V3(5.6 * sin(kat), 8.2 + 4.6 * cos(kat), -9.4) + V3(0, 0.22 * sin(t * 2.2 + i), 0)
		elseif wpada > 0 then
			pos = pos:Lerp(self.srodek or U.KULA, wpada * wpada) + V3(sin(i * 2.4) * 2.2, 1.6, 2.4) * (4 * wpada * (1 - wpada))
		end
		local f = t * 10 + i * 1.7
		local kk = V3(1, 1 + 0.12 * sin(f), 1) * (0.72 * max(0, w))
		daj(s.ognik[i], CF(pos) * KAT(0, i, 0.08 * sin(f * 0.6)), kk)
		daj(s.ognikS[i], CF(pos + V3(0, 0, 0.42)) * KAT(0, i, 0.08 * sin(f * 0.6)), kk)
		maluj(s.ognik[i], FIOLET:Lerp(HEX("FF8A2C"), (i - 1) / 6))
		maluj(s.ognikS[i], KREM)
	end
end

---------------------------------------------------------------- kula: miejsce, bicie, płatki, obręcze, korona
function K:_gdzieKula(t) -- środek kuli i jej wielkość
	local p = self.p
	local kilka = p.n > 1
	local wisi = if kilka then CENTR else U.WISI
	local dol = if kilka then CENTR + V3(0, -0.5, 0) else U.KULA
	if t < p.kula then -- zjeżdża w słupie światła
		local x = udzial(p.slup, p.kula, t)
		return wisi + V3(0, 40 * (1 - x) ^ 3, 0), 1
	end
	local od = t - p.kula
	local y = -0.55 * exp(-6 * od) * sin(od * 13) + 0.10 * sin((t - p.kula) * 2.2) * gladko(0.2, 0.8, od)
	local spada = udzial(p.cisza, p.kwiat - 0.06, t) ^ 2
	local pos = wisi:Lerp(dol, spada) + V3(0, y * (1 - spada), 0)
	local nr, bije = Czas.uderzenie(p, t)
	local k = 1
	if nr > 0 then k += (0.07 + 0.012 * nr) * exp(-8 * bije) * cos(bije * 14) end
	k *= 1 - 0.07 * gladko(p.cisza, p.kwiat - 0.05, t)
	return pos, k
end
local function zawias(i, kat, r, y) -- jak os_platka w scena.py: obrót płatka wokół osi przy dnie kuli
	local f = rad(60 * i)
	local d = V3(sin(f), 0, cos(f))
	local h = (d * r + Y * y) * R.KULA_KROK
	return CF(h) * CFrame.fromAxisAngle(V3(d.Z, 0, -d.X), rad(kat)) * CF(-h)
end
function K:_platki(cf, k, kat, lisc, chowa) -- kat, lisc: funkcje numeru płatka → stopnie; chowa: wielkość całego kwiatu
	local s = self.s
	local w = k * chowa
	for i = 0, 5 do
		local q = cf * CF(0, 0, 0)
		local m = zawias(i, kat(i + 1), 4.5, -8.5)
		m = CF(m.Position * w) * m.Rotation
		daj(s.platek[i + 1], q * m, w)
		if i == 0 then daj(s.lapka, q * m * CF(0, 0, 14 * R.KULA_KROK * w), w) end
		local l = zawias(i + 0.5, lisc(i + 1), 1.5, -8.5)
		daj(s.lisc[i + 1], q * CF(l.Position * w) * l.Rotation * KAT(0, rad(60 * i + 30), 0), 0.92 * w)
	end
end
function K:_schowajPlatki()
	local s = self.s
	for i = 1, 6 do
		if s.platek[i].w then daj(s.platek[i], CFrame.identity, 0) end
		if s.lisc[i].w then daj(s.lisc[i], CFrame.identity, 0) end
	end
	if s.lapka.w then daj(s.lapka, CFrame.identity, 0) end
end
function K:_kula(t, sw)
	local s, p = self.s, self.p
	local pos, k = self:_gdzieKula(t)
	self.srodek = pos
	local kilka = p.n > 1
	local jest = t >= (if kilka then p.kula - 0.02 else p.slup)
	local po = t - p.kwiat
	-- słup światła: kula zjeżdża w nim, a po otwarciu strzela jeszcze raz w niebo
	local sl = gladko(p.slup, p.slup + 0.16, t) * (1 - gladko(p.kula + 0.10, p.kula + 0.50, t))
	if kilka then sl = gladko(p.slup, p.slup + 0.16, t) * (1 - gladko(p.slup + 0.75, p.slup + 1.15, t)) end
	if po > 0 then sl = wyjscie(udzial(0, 0.06, po), 2) * (1 - gladko(0.08, 0.26, po)) * (if p.klasa >= 5 then 1.4 else 1.1) end
	for i, x in s.slup do
		local w = (if i == 1 then 4.6 else 2.6) * sl
		daj(x, CF(pos.X, 32, pos.Z - 2.6), if w > 0.02 then V3(w, 64, 0.3 * i) else 0) -- za kulą: kula i zwierzak zostają w pełnych barwach
		maluj(x, if i == 2 then sw:Lerp(KREM, 0.5) else sw)
	end
	if jest then
		local drzy = if t > p.cisza and po < 0 and not self.spokojnie then 0.022 * sin(t * 88) else 0
		local obr = if t < p.kula then 2.2 * (1 - udzial(p.slup, p.kula, t)) ^ 2 else 0
		local cf = CF(pos) * KAT(0, obr, drzy)
		local szpara = if self.bicie > 0.02 and po < 0 and t < p.cisza then 5.5 * self.bicie else 0 -- przy uderzeniu przez szpary widać światło
		local chowa = if kilka then 1 - gladko(p.siada, p.siada + 0.35, t) else 1 - gladko(p.siada + 0.15, p.siada + 0.6, t)
		self:_platki(cf, k, function(i) return if po >= 0 then S.kat("PLATKI", i, po) else szpara end, function(i) return if po >= 0 then S.kat("LISCIE", i, po) else 0 end, chowa)
	elseif not self.szybka then
		self:_schowajPlatki()
	end
	-- żar w środku: im więcej uderzeń, tym większy; przy otwarciu rozbłyska i maleje
	local nr = Czas.uderzenie(p, t)
	local z = if po < 0 then (0.30 + 0.10 * min(nr, 5) + 0.35 * self.bicie) * (1 + 0.35 * self.cicho) else 1.75 * wyjscie(udzial(0, 0.07, po), 2) * (1 - gladko(0.07, 0.36, po))
	daj(s.ziarno, CF(pos + V3(0, 0.15, 0)), if jest and t > p.kula then z else 0)
	maluj(s.ziarno, sw:Lerp(KREM, 0.45))
	-- obręcze krążą, każde uderzenie łamie jedną; odłamki lecą tak, jak policzyła je fizyka w Blenderze
	for h, seg in s.obrecz do
		local od = t - p.serce[h]
		local r = sprezyscie(udzial(p.kula - 0.05 + 0.07 * h, p.kula + 0.28 + 0.07 * h, t))
		if od < 0 then
			local srodek = CF(pos)
			for i, x in seg do daj(x, srodek * S.obrecz(h, i, od * (if self.spokojnie then 0.5 else 1)) * CF(0, 0, R.PROMIEN * (0.5 + 0.5 * r)), if t > p.kula - 0.05 then r * k else 0) end
		else
			local w = 1 - gladko(0.82, 1.18, od)
			local wtedy = self:_gdzieKula(p.serce[h])
			local baza = CF(wtedy) + V3(0, if kilka then -1.5 * min(1, od / 0.6) ^ 2 else 0, 0)
			for i, x in seg do daj(x, if w > 0 then baza * S.odlamek(h, i, od) else CFrame.identity, w) end
		end
	end
	-- kręgi na posadzce: przy każdym uderzeniu, przy otwarciu i przy lądowaniu na tronie
	local function krag(x, od, cf, r, trwa, barwa)
		local v = od / trwa
		daj(x, cf, if v > 0 and v < 1 then V3(1, 0.6, 1) * (r * (0.15 + 0.85 * wyjscie(v, 3))) else 0)
		krycie(x, 0.15 + 0.80 * clamp(v, 0, 1) ^ 1.5)
		maluj(x, barwa)
	end
	local ziemia = CF(U.POSTUMENT + V3(0, 0.08, 0))
	local _, od = Czas.uderzenie(p, t)
	krag(s.krag[1], if t < p.kwiat then od else -1, ziemia, 10, 0.5, sw)
	krag(s.krag[2], po, ziemia, 15, 0.7, sw)
	krag(s.krag[3], po - 0.02, CF(pos + V3(0, 1, -2.2)) * KAT(pi / 2, 0, 0), 9.5, 0.45, sw:Lerp(KREM, 0.5))
	krag(s.krag[4], t - p.siada, CF(U.SIEDZI + V3(0, 0.1, 0.6)), 6.5, 0.5, sw)
end
function K:_korona(t)
	local s, p = self.s, self.p
	local g = self.lista[self.n]
	local kilka = p.n > 1
	local pos, k = self:_gdzieKula(t)
	local x = wyjscie(udzial(p.wzlot, p.wzlot + 0.5, t), 3)
	local cf = CF(pos + V3(0, 1.62 * k, 0)) -- siedzi na kuli
	local w = if kilka then sprezyscie(udzial(p.kula, p.kula + 0.25, t)) else (if t >= p.slup then 1 else 0)
	local obr = 0
	if x > 0 then
		local wisi = (if kilka then CENTR else U.WISI) + V3(0, 2.20 + 0.07 * sin(t * 2.6) + 0.18 * self.bicie, 0)
		cf = CF(cf.Position:Lerp(wisi, x))
		obr = 1.5 * (t - p.wzlot) -- powoli się obraca
	end
	if t >= p.kwiat then -- wybuch wyrzuca ją wysoko w niebo, poza kadr; wraca dopiero, gdy zwierzak siedzi
		local po = t - p.kwiat
		local start = (if kilka then CENTR else U.WISI) + V3(0, 2.2, 0)
		local q = V3(0, start.Y + 15 * wyjscie(udzial(0, 0.5, po), 2), mix(start.Z, -8.4, gladko(0.05, 0.5, po)))
		cf, obr = CF(q), obr + 6 * po
		if p.korona then -- od LEGENDARY: spada na głowę
			local gl = self.czubek or CF(U.SIEDZI + V3(0, 4, 0))
			local od = t - p.korona
			if od < 0 then
				local lot = udzial(-0.40, 0, od) ^ 1.7
				cf = CF(q:Lerp(gl.Position, lot))
				obr = 5 * (1 - lot)
			else
				cf, obr = gl, 0
				w *= g.czub and g.czub[3] or 1
				local wlasna = g.czub and g.czub[2]
				if wlasna then w = 1 - gladko(0.10, 0.20, od) end -- gryf i lisica mają swoją: wielka zamienia się w nią
				if od < 0.35 then w *= 1 + 0.16 * exp(-9 * od) * cos(od * 26) end
				if wlasna and od > 0.10 and not self.odkryta then
					self.odkryta = true
					self:_wlasnaKorona(true)
				end
			end
		else -- RARE i EPIC: siada na szczycie tronu i podskakuje raz
			local od = t - p.siada - 0.50
			local cel = U.TRON + V3(0, 11.0, -2.0)
			local lot = udzial(-0.40, 0, od) ^ 1.7
			local x2 = udzial(0, 0.24, od)
			if lot > 0 then cf, obr = CF(q:Lerp(cel, lot) + V3(0, 4 * 0.55 * x2 * (1 - x2), 0)), 5 * (1 - lot) end
		end
	end
	daj(s.korona, if t >= p.kwiat and p.korona and t >= p.korona then cf else cf * KAT(0, obr, 0), max(0, w))
end

---------------------------------------------------------------- zwierzaki
local function skok(a, b, h, x) return a:Lerp(b, x) + V3(0, 4 * h * x * (1 - x), 0) end
local WIDZ = KAT(0, pi, 0) -- przód zwierzaka to −Z, a widz stoi po stronie +Z
function K:_glowny(t) -- najlepszy: z kuli na tron
	local g, p = self.lista[self.n], self.p
	local z = g.z
	local u = t - p.kwiat
	if u < 0.02 then
		if g.jest ~= false then
			g.jest = false
			z:pokaz(false)
		end
		return
	end
	if g.jest == false then
		g.jest = true
		z:pokaz(true, self.s.dom)
	end
	local skad = if p.n > 1 then CENTR + V3(0, -1.8, 0) else U.KULA + V3(0, -1.0, 0)
	local trwa = p.siada - p.kwiat
	local x = udzial(0, trwa, u)
	local cf, dane, kosci, waga = nil, { t = t }, nil, 0
	local gn, wz = 0, sprezyscie(udzial(0, 0.30, u)) * 0.72 + 0.28 -- rośnie w locie
	if x < 1 then
		local poz, obr, poch, przech = nil, 0, 0, 0
		if p.klasa == 6 then -- gryf wzbija się nad tron, zawisa i spada z hukiem
			local gora = V3(0, 9.6, -3.0)
			local a, b = udzial(0, 0.42, x), udzial(0.70, 1, x)
			poz = skok(skad, gora, 1.0, wyjscie(a, 2)):Lerp(U.SIEDZI, b * b)
			obr = TAU * wyjscie(a, 2)
			dane.radosc, dane.skok = 1, 0.3
			local roz = gladko(0.30, 0.50, x) * (1 - gladko(0.70, 0.80, x))
			kosci, waga = { SkrzL = KAT(0, 0, -0.75), SkrzP = KAT(0, 0, 0.75), Glowa = KAT(0.25, 0, 0) }, roz
			poch = -0.35 * gladko(0.68, 0.82, x) * (1 - gladko(0.92, 1, x))
			gn = -0.16 * gladko(0.72, 0.95, x)
		elseif p.klasa == 7 then -- pegaz unosi się po spirali w blasku bramy i miękko siada
			local a = gladko(0, 1, x)
			local f = TAU * 1.0 * gladko(0.10, 0.92, x)
			local r = 4.4 * sin(pi * x)
			poz = V3(r * sin(f), mix(skad.Y, U.SIEDZI.Y, a) + 5.0 * sin(pi * x) ^ 0.8, mix(skad.Z, U.SIEDZI.Z, a) + 0.5 * r * cos(f))
			obr = TAU * wyjscie(udzial(0, 0.30, x), 2) + 0.55 * cos(f) * sin(pi * x) -- jeden piruet na starcie, potem cały czas przodem, wychylony w zakręt
			przech = -0.30 * sin(f) * sin(pi * x)
			dane.radosc, dane.skok = 1, 0.35
			poch = 0.10 * sin(pi * x)
			local mach = sin(t * 12) * (1 - gladko(0.8, 1, x))
			kosci, waga = { SkrzL = KAT(0, 0, -0.30 - 0.50 * mach), SkrzP = KAT(0, 0, 0.30 + 0.50 * mach) }, 1
		else
			poz = skok(skad, U.SIEDZI, if p.klasa == 8 then 4.4 else 3.7, x)
			obr = TAU * wyjscie(x, 2)
			dane.radosc, dane.skok = 1 - 0.6 * x, 0.35 * (1 - x)
			gn = -0.20 * sin(pi * min(1, x * 1.6)) * (1 - x)
		end
		cf = CF(poz) * WIDZ * KAT(0, obr, 0) * KAT(poch, 0, przech)
	else
		local od = t - p.siada
		local moc = if p.klasa == 6 then 0.44 elseif p.klasa == 7 then 0.16 else 0.32
		gn = moc * exp(-9 * od) * cos(od * 19) -- przysiad i odbicie
		cf = CF(U.SIEDZI) * WIDZ
		local gest = t - p.gest
		local prz, d, k = G.poza(z.id, gest, t)
		cf *= CF(prz.Position * z.k) * prz.Rotation
		for q, v in d do dane[q] = v end
		if k then kosci, waga = k, 1 end
		if p.korona then -- korona dotyka głowy: ugięcie i spojrzenie w górę tuż przed
			local c = t - p.korona
			local patrzy = gladko(-0.34, -0.12, c) * (1 - gladko(0, 0.12, c))
			dane.glowa = KAT(0.30 * patrzy - 0.16 * (if c >= 0 then exp(-8 * c) else 0), 0, 0)
			if c >= 0 then gn += 0.13 * exp(-10 * c) * cos(c * 21) end
		end
		if gest > G.TRWA[z.id] then -- potem cieszy się co jakiś czas
			dane.radosc = max(dane.radosc or 0, 0.55 * max(0, sin((gest - G.TRWA[z.id]) * 1.9)) ^ 6)
		end
	end
	cf = BAZA * cf
	z:ustaw(cf, dane)
	local gl = nil
	if kosci then gl = G.zegnij(z, kosci, waga) end
	if abs(gn) > 0.004 or wz < 0.999 then
		g.zgniot = true
		G.gniec(z, cf, gn, wz)
	elseif g.zgniot then
		g.zgniot = false
		G.wyprostuj(z)
	end
	-- czubek głowy dla korony (w układzie sali)
	if g.czub then
		local h = BAZA:Inverse() * (gl or z.w.Glowa)
		local st = z.d.kosci[2] -- Glowa jest zawsze druga
		local v = (g.czub[1] - V3(st[3], st[4], st[5])) * z.k
		self.czubek = h * CF(v.X, v.Y * (1 - gn * 0.7), v.Z)
	end
end

-- orszak: kule krążą wokół tronu, słabsze pękają po kolei przed widzem, a zwierzaki skaczą na podium
local function orbita(i, n, t)
	local a = TAU * i / n + 0.95 * t
	return V3(8.4 * sin(a), 7.0 + 0.35 * sin(2 * a + t), -3.6 + 6.2 * cos(a))
end
function K:_orszak(t, sw)
	local s, p, n = self.s, self.p, self.n
	self.szybka = nil
	if n == 1 then
		if s.kulka[1].w then for _, x in s.kulka do daj(x, CFrame.identity, 0) end end
		if s.podest[1].w then for _, x in s.podest do daj(x, CFrame.identity, 0) end end
		return
	end
	local wlot = p.slup
	for i = 1, 10 do
		local x = s.kulka[i]
		if i > n or t < wlot then daj(x, CFrame.identity, 0) continue end
		local q = p.szybkie[i]
		local od, cel, kiedy = nil, nil, nil
		if q then od, cel, kiedy = q.od, PEKA, q.peka else od, cel, kiedy = p.kula - 0.45, CENTR, p.kula end
		if t >= kiedy then daj(x, CFrame.identity, 0) continue end
		local v = udzial(wlot + 0.03 * i, wlot + 0.55 + 0.03 * i, t) -- spadają w słupie i rozchodzą się na krąg
		local poz = V3(0, 34, -3.6):Lerp(orbita(i, n, t), wyjscie(v, 3))
		local k = 0.62
		local y = udzial(od, kiedy - 0.05, t)
		if y > 0 then
			local e = y * y * (3 - 2 * y)
			poz = poz:Lerp(cel, e) + V3(0, 1.8 * 4 * e * (1 - e), 0)
			k = mix(0.62, 0.98, e) * (1 - 0.14 * gladko(kiedy - 0.07, kiedy, t))
		end
		daj(x, CF(poz) * KAT(0, 0.4 * sin(t * 1.3 + i) * (1 - y), 0.05 * sin(t * 2 + i)), k)
	end
	-- zwierzaki z szybkich kul
	for i = 1, n - 1 do
		local g, q = self.lista[i], p.szybkie[i]
		local z = g.z
		local u = t - q.peka
		if u < 0 then
			if g.jest ~= false then
				g.jest = false
				z:pokaz(false)
			end
			continue
		end
		if g.jest == false then
			g.jest = true
			z:pokaz(true, s.dom)
		end
		if t < q.skacze + 0.34 then self.szybka = { u = u, klasa = g.klasa, duza = q.duza } end
		local stopa = PEKA + V3(0, -1.9, 0)
		local cf, dane, gn, wz = nil, { t = t + i }, 0, 0.30 + 0.70 * sprezyscie(udzial(0, 0.22, u))
		if t < q.skacze then
			local v = udzial(0, q.skacze - q.peka, u)
			cf = CF(stopa + V3(0, 0.7 * sin(pi * min(1, v * 1.1)) * (if q.duza then 1 else 0), 0)) * WIDZ * KAT(0, if q.duza then pi * (1 + wyjscie(v, 3)) else 0, 0) -- rzadki obraca się z tyłu na przód
			dane.radosc, dane.skok = 1, if q.duza then 0.35 else 0
			if q.duza then wz *= 1.25 end
		elseif t < q.laduje then
			local v = udzial(q.skacze, q.laduje, t)
			cf = CF(skok(stopa, g.miejsce, 2.6, v)) * WIDZ * KAT(0, -TAU * wyjscie(v, 2) * (if g.miejsce.X > 0 then 1 else -1), 0)
			dane.radosc, dane.skok = 1 - v, 0.35 * (1 - v)
			if q.duza then wz *= mix(1.25, 1, v) end
			gn = -0.12 * sin(pi * v)
		else
			local od = t - q.laduje
			gn = 0.30 * exp(-10 * od) * cos(od * 20)
			local hop = 0
			-- patrzą na tego, kto właśnie wychodzi z kuli; na wspólnym zdjęciu przodem do widza i fala podskoków
			local cel = if t < p.siada then (self.srodek or CENTR) else V3(U.SIEDZI.X, 0, U.SIEDZI.Z)
			local w = gladko(p.grupa - 0.1, p.grupa + 0.3, t)
			local d = (cel - g.miejsce) * V3(1, 0, 1)
			local kat = if d.Magnitude > 0.5 then clamp(math.atan2(d.X, d.Z), -0.75, 0.75) else 0
			if t > p.grupa + 0.3 then
				local f = (t - p.grupa - 0.3 - 0.07 * i) / 0.42
				if f > 0 and f < 1 then hop = 4 * f * (1 - f) * 0.9 end
				dane.radosc = max(if f > 0 and f < 1 then 1 else 0, 0.6 * max(0, sin(t * 1.7 + i * 1.3)) ^ 8)
			end
			cf = CF(g.miejsce + V3(0, hop, 0)) * WIDZ * KAT(0, kat * (1 - w), 0)
			if t < p.siada and d.Magnitude < 4 then dane.glowa = KAT(0.35, 0, 0) end -- z przedniego rzędu patrzy w górę
		end
		cf = BAZA * cf
		z:ustaw(cf, dane)
		if abs(gn) > 0.004 or abs(wz - 1) > 0.001 then
			g.zgniot = true
			G.gniec(z, cf, gn, wz)
		elseif g.zgniot then
			g.zgniot = false
			G.wyprostuj(z)
		end
	end
	-- podesty wyrastają pod tymi, którzy na nie skaczą
	for i, x in s.podest do
		local kto = n - i
		if kto < 1 then daj(x, CFrame.identity, 0) continue end
		local q, m = p.szybkie[kto], U.PODESTY[i]
		local v = sprezyscie(udzial(q.peka - 0.05, q.peka + 0.32, t))
		daj(x, CF(m[1], m[3] * max(0, v), m[2]), if v > 0 then V3(0.8, 1, 0.8) else 0)
	end
	-- szybka kula otwiera te same płatki, tylko krócej i mniejsze
	if self.szybka and t < p.kula - 0.05 then
		local u = self.szybka.u
		self:_platki(CF(PEKA), 0.95, function(i) return S.kat("PLATKI", i, 0.03 + u * 1.9) end, function(i) return S.kat("LISCIE", i, 0.03 + u * 1.9) end, 1 - gladko(0.20, 0.36, u))
	end
end

---------------------------------------------------------------- kostki, iskierki, kryształy, pióra: jedna pula, w każdej chwili robi to, co akurat trzeba
local KLOCKI = { V3(1.5, 2.6, 2.9), V3(-1.5, 2.6, 2.9), V3(0, 5.6, 2.2) } -- gdzie wiszą klocki pandy (od siedziska), w kolejności ciosów
local BARWY_K = { HEX("3C8CFF"), HEX("FFC83C"), HEX("FF4A6A") }
local function rzut(i, p0, v, g, t) return p0 + v * t + V3(0, -0.5 * g * t * t, 0) end
function K:_drobne(t, sw)
	local s, p = self.s, self.p
	local ks, g = self.klasa, self.lista[self.n]
	local C = { sw, KREM, ZLOTO }
	local po, siad = t - p.kwiat, t - p.siada
	local ile = if self.spokojnie then 0.5 else 1
	local srodek = self.srodek or U.WISI
	for i, x in s.kostki do
		local a, b, c, d = los(i, 1), los(i, 2), los(i, 3), los(i, 4)
		local cf, k, barwa = nil, 0, C[i % 3 + 1]
		if i > ILE_KOSTEK * ile and po < 0 then daj(x, CFrame.identity, 0) continue end
		if self.szybka and i <= 26 and t < p.kula - 0.05 then -- odpryski szybkiej kuli
			local u = self.szybka.u
			local v = u / (0.40 + 0.25 * c)
			if v < 1 then
				local f = TAU * a
				cf = CF(rzut(i, PEKA, V3(cos(f) * (4 + 6 * b), 2 + 7 * c, sin(f) * 3 + 2), 22, u)) * KAT(u * 9 * d, u * 7, 0)
				k = (0.22 + 0.20 * d) * (1 - v * v)
				barwa = if i % 2 == 0 then U.BARWY[NAZWA[self.szybka.klasa]][2] else ZLOTO
			end
		elseif po < 0 then
			if i <= 30 and t > p.wzlot then -- pył światła wciąga się do kuli; w ciszy cały naraz
				local f = (t * (0.55 + 0.3 * c) + b) % 1
				local r = mix(5.2 + 2.5 * d, 1.2, f * f) * (1 - 0.6 * self.cicho)
				local kat = TAU * a + 1.6 * f
				cf = CF(srodek + V3(r * cos(kat), (d - 0.45) * 5 * (1 - f), r * sin(kat) * 0.8))
				k = 0.16 * sin(pi * f) * gladko(p.wzlot, p.wzlot + 0.5, t) * (0.7 + 0.6 * self.cicho)
				barwa = sw
			elseif i > 30 and t > p.kula then -- iskry uderzenia
				local nr, od = Czas.uderzenie(p, t)
				local v = od / 0.42
				if nr > 0 and v < 1 then
					local f = TAU * los(i, 10 + nr)
					local h = los(i, 20 + nr) * 2 - 1
					cf = CF(rzut(i, srodek + V3(cos(f), h * 0.7, sin(f)) * 1.7, V3(cos(f) * 7, h * 6 + 3, sin(f) * 5), 16, od)) * KAT(0, f, od * 8)
					k = 0.30 * (1 - v * v)
					barwa = if i % 2 == 0 then sw else ZLOTO
				end
			end
		elseif i <= 36 and po < 1.15 then -- otwarcie: fontanna klocków w barwie rzadkości
			local f = TAU * a
			local v = po / (0.75 + 0.4 * b)
			if v < 1 then
				local moc = if ks >= 6 then 1.25 else 1
				cf = CF(rzut(i, srodek, V3(cos(f) * (5 + 7 * c), 8 + 12 * d, -1 + sin(f) * 3) * moc, 24, po)) * KAT(po * 7 * a, po * 9 * b, 0) -- wachlarzem na boki, nie w kamerę
				k = (0.20 + 0.22 * c) * (1 - v ^ 3)
			end
		elseif i <= 27 and g.id == "panda" and t > p.gest - 0.30 and t < p.gest + 1.7 then -- panda: trzy klocki, trzy ciosy
			local nr, cz = (i - 1) // 9 + 1, (i - 1) % 9
			local srodekK = U.SIEDZI + KLOCKI[nr]
			local u = t - p.gest - G.CIOSY[nr]
			barwa = BARWY_K[nr]
			if u < 0 then
				if cz == 0 then
					cf = CF(srodekK + V3(0, 0.10 * sin(t * 5 + nr), 0)) * KAT(0.2, 0.5 + 0.8 * t, 0.15)
					k = 1.25 * sprezyscie(udzial(p.gest - 0.30 + 0.06 * nr, p.gest - 0.04 + 0.06 * nr, t))
				end
			elseif cz > 0 and u < 0.75 then
				local r = V3(if cz % 2 == 0 then 1 else -1, if (cz - 1) // 2 % 2 == 0 then 1 else -1, if cz > 4 then 1 else -1)
				cf = CF(rzut(i, srodekK + r * 0.32, V3(r.X * (3 + 4 * a), r.Y * 3 + 4 + 4 * b, r.Z * 2 + 2), 24, u)) * KAT(u * 9 * a, u * 11 * b, u * 5)
				k = 0.60 * (1 - (u / 0.75) ^ 3)
			end
		elseif i > 36 and siad >= 0 and siad < 0.55 then -- kurz z poduszek tronu
			local f = TAU * (i - 36) / (ILE_KOSTEK - 36)
			local r = 1.2 + (if ks == 6 then 5.5 else 3.2) * wyjscie(siad / 0.55, 3)
			cf = CF(U.SIEDZI + V3(r * cos(f), 0.15 + 0.7 * b * sin(pi * siad / 0.55), 0.5 + r * 0.6 * sin(f)))
			k = (0.24 + 0.16 * c) * (1 - (siad / 0.55) ^ 2)
			barwa = if i % 2 == 0 then ZLOTO else KREM
		elseif siad > 0.35 and (ks == 5 or ks == 8) and i > 36 then -- fajerwerki z klocków po obu stronach tronu
			local tura = floor((siad - 0.35) / 0.95)
			local u = (siad - 0.35) % 0.95
			local bok = if (i + tura) % 2 == 0 then 1 else -1
			local v = u / 0.80
			if v < 1 and tura < 40 then
				local f, h = TAU * los(i, 30 + tura % 7), los(i, 40 + tura % 7) * 2 - 1
				local q = math.sqrt(1 - h * h) * (0.85 + 0.3 * c)
				cf = CF(V3(bok * (7.2 + 1.5 * los(tura, 3)), 11.6 + 2.2 * los(tura, 5), -15) + V3(q * cos(f), h, q * sin(f)) * (4.4 * wyjscie(v, 3)) + V3(0, -1.6 * v * v, 0))
				k = 0.42 * (1 - v ^ 2)
				barwa = if ks == 8 then (if i % 3 == 0 then ZLOTO else FIOLET) elseif i % 3 == 0 then KREM else sw
			end
		elseif siad > 0.35 and ks == 6 and i > 48 then -- MYTHIC: spadające gwiazdy za księżycem
			local f = ((t - p.siada) * 0.55 + los(i, 6)) % 1
			local n = floor((t - p.siada) * 0.55 + los(i, 6))
			local x0 = (los(i, 7 + n % 5) - 0.4) * 60
			cf = CF(V3(x0 - 34 * f, 27 - 26 * f, -36)) * KAT(0, 0, rad(37))
			k = V3(3.4, 0.34, 0.34) * (sin(pi * min(1, f * 1.15)) + 0.001)
			barwa = if i % 2 == 0 then KREM else sw
		elseif siad > 0.2 and ks >= 4 and ks ~= 8 then -- konfetti sypie się do końca
			local f = ((t - p.siada) * (0.16 + 0.08 * c) + b) % 1
			local pocz = gladko(0.2, 0.7, siad)
			cf = CF(V3((if i % 2 == 0 then 1 else -1) * (3.6 + 6 * a) + 0.6 * sin(t * 1.8 + i), 15.5 - 13 * f, -4.5 - 6.5 * d)) * KAT(t * (1 + a), t * (1.3 + b), 0)
			k = V3(0.30, 0.30, 0.09) * (sin(pi * f) ^ 0.5 * pocz + 0.001)
			barwa = if ks == 7 then (if i % 2 == 0 then KREM else sw) else C[i % 3 + 1]
		end
		if cf then
			maluj(x, barwa)
			daj(x, cf, k)
		elseif x.w then
			daj(x, CFrame.identity, 0)
		end
	end
	-- krzyżyki: błyskają na złocie tronu, na kuli i na koronie
	for i, x in s.iskry do
		local e = t / (0.9 + 0.5 * los(i, 1)) + los(i, 2)
		local f, nr = e % 1, floor(e) % 31
		local gdzie
		if po < 0 then gdzie = srodek + V3((los(i, 3 + nr) - 0.5) * 3.4, (los(i, 40 + nr) - 0.4) * 3.6, 1.9)
		elseif siad > 0 then -- na złocie tronu, nigdy na twarzy zwierzaka
			local x0 = (if i % 2 == 0 then 1 else -1) * (3.0 + 0.9 * los(i, 3 + nr))
			gdzie = if i % 4 == 0 then V3(x0 * 0.6, 12.4 + 0.9 * los(i, 40 + nr), -8.2) else V3(x0, 4.4 + 7.5 * los(i, 40 + nr), -6.3)
		end
		local jest = gdzie and t > p.kula and self.cicho < 0.1 and self.ciemno < 0.5
		daj(x, if gdzie then CF(gdzie) else CFrame.identity, if jest and f < 0.5 then 0.36 * sin(pi * f * 2) else 0)
		maluj(x, KREM)
	end
	-- LEGENDARY: na wycie wilka zza tronu wyrasta wachlarz lodowych kryształów
	local wil = g.id == "wilk"
	for i, x in s.krysztal do
		if not wil then if x.w then daj(x, CFrame.identity, 0) end continue end
		local z = if i % 2 == 0 then 1 else -1
		local r = (i + 1) // 2
		local v = sprezyscie(udzial(0, 0.34, t - p.gest - G.WYCIE - 0.07 * r))
		daj(x, CF(z * (3.1 + 0.75 * r), 2.0, -10.2 + 0.35 * r) * KAT(0, 0.5 * r, -z * (0.06 + 0.15 * r)), V3(1, max(0, v), 1) * (1.28 - 0.19 * r))
	end
	-- DIVINE: pióra spadają z otwartego nieba, po bokach, nigdy przed twarzą
	for i, x in s.pioro do
		if ks ~= 7 or po < 0.2 then if x.w then daj(x, CFrame.identity, 0) end continue end
		local f = (po * (0.13 + 0.05 * los(i, 1)) + los(i, 2)) % 1
		local kol = sin(t * 1.7 + i * 2)
		daj(x, CF((if i % 2 == 0 then 1 else -1) * (3.6 + 6.4 * los(i, 3)) + 1.1 * kol, 16 - 15 * f, -5.5 + 7.5 * los(i, 4)) * KAT(0.5 + 0.3 * kol, i + t * 0.5, 0.9 * kol), 0.62 * min(1, 8 * f, 8 * (1 - f)) * gladko(0.2, 0.8, po))
	end
end

---------------------------------------------------------------- lampy i obraz
function K:_oswietlenie(t, sw)
	local s, p = self.s, self.p
	local po = t - p.kwiat
	local kolo = if po > 0.15 then (self.czubek and self.czubek.Position or U.SIEDZI) + V3(0, 0.5, 4.5) else (self.srodek or U.WISI) + V3(0, 0.6, 3.2)
	local sila = 1.1 + 1.5 * self.bicie + (if po > 0 then 2.6 * exp(-5 * po) else 0)
	for i, x in s.lampy do
		if i == 1 then L.stan(x.m, BAZA * CF(kolo)) else L.stan(x.m, BAZA * CF((i * 2 - 5) * 9.2, 11.6, -7.0)) end
		x.l.Color = if i == 1 then sw:Lerp(KREM, if po > 0.15 then 0.75 else 0.5) else sw -- zwierzak i złoto mają swoje barwy, a nie barwę światła
		x.l.Brightness = (if i == 1 then sila else 1.6 * (1 + 0.1 * sin(t * 9 + i))) * (1 - 0.6 * self.cicho) * (if i == 1 then 1 else 1 - self.ciemno) * gladko(p.stoi, p.stoi + 0.3, t)
	end
	local noc = HEX("9484AE"):Lerp(HEX("6E60A8"), self.ciemno)
	self:_swiatlo(gladko(0, 0.35, t), noc)
	local cc = self.cc
	cc.Brightness = -0.03 * self.cicho - 0.02 * self.ciemno + 0.03 * self.brama * (1 - gladko(1.2, 2.2, po))
	cc.Contrast = 0.04 + 0.05 * self.cicho
	cc.Saturation = 0.04 - 0.14 * self.cicho
	cc.TintColor = BIEL:Lerp(HEX("B8A8FF"), 0.40 * self.ciemno)
end

---------------------------------------------------------------- klatka
function K:_klatka(t)
	local ks, sw = self:_barwa(t)
	L.zbieraj()
	self:_sala(t, ks, sw)
	self:_orszak(t, sw)
	self:_kula(t, sw)
	self:_sekret(t, sw)
	self:_glowny(t)
	self:_korona(t)
	self:_drobne(t, sw)
	self:_oswietlenie(t, sw)
	L.oddaj()
end
function K:_zglos(cicho) -- napisy i dźwięki tej chwili, każdy raz
	local t, p, z = self.t, self.p, self.zgloszone
	while p.dzwieki[self.dz] and p.dzwieki[self.dz][1] <= t do
		local d = p.dzwieki[self.dz]
		self.dz += 1
		if self.o.dzwiek and not cicho then
			local nr = d[3]
			if d[2] == "kk_gest" then nr = self.lista[self.n].id end
			self.o.dzwiek(d[2], nr)
		end
	end
	local function raz(co, kiedy) -- true, gdy ta chwila właśnie minęła
		if t < kiedy or z[co] then return false end
		z[co] = true
		return true
	end
	for i, q in p.szybkie do
		local g = self.lista[i]
		if raz(i, q.peka) then
			self:_napis("zostalo", { ile = self.n - i })
			if q.duza then self:_napis("wypadl", { i = i, id = g.id, dochod = g.dochod, klasa = g.klasa, glowny = false, t = q.peka }) end
		end
		if q.duza and raz("s" .. i, q.laduje) then self:_napis("schowaj") end
	end
	local g = self.lista[self.n]
	if raz("naj", p.siada) then
		self:_napis("zostalo", { ile = 0 })
		self:_napis("wypadl", { i = self.n, id = g.id, dochod = g.dochod, klasa = g.klasa, glowny = true, t = p.siada })
	end
	if p.grupa and raz("grupa", p.grupa) then
		local suma = 0
		for _, x in self.lista do suma += x.dochod end
		self:_napis("schowaj")
		self:_napis("grupa", { suma = suma })
	end
	if raz("koniec", p.koniec) then self:_napis("koniec") end
end
function K:ustaw(dt)
	if self.po then return true end
	self.t += dt
	self:_klatka(self.t)
	self:_zglos(false)
	return self.t >= self.p.koniec
end
function K:przyspiesz() -- SKIP: od razu koniec, wszyscy na miejscach; zostaje tylko ostatni dźwięk
	if self.po or self.t >= self.p.koniec then return false end
	self.t = self.p.koniec + 0.6
	self:_klatka(self.t)
	self:_zglos(true)
	if self.o.dzwiek then self.o.dzwiek("kk_tron", self.klasa) end
	return true
end
function K:etykiety() -- przy kilku kulach: gdzie nad kim napisać zarobek
	local w, p, t = {}, self.p, self.t
	if self.po or self.n == 1 then return w end
	for i, g in self.lista do
		local od = t - (if i < self.n then p.szybkie[i].laduje else p.grupa + 0.35)
		if od >= 0 and (i == self.n or t < p.kula - 0.2 or t > p.grupa + 0.35) then
			local m = if i < self.n then g.miejsce else U.SIEDZI
			table.insert(w, { i = i, id = g.id, dochod = g.dochod, klasa = g.klasa, od = od, p = BAZA * (m + V3(0, g.z.wys + (if i == self.n and p.korona then 1.5 else 0.35), 0)) })
		end
	end
	return w
end
function K:usun() -- w każdej chwili, wiele razy: światło wraca, sala czeka na następną kulę
	if self.po then return end
	self.po = true
	ostatnio = os.clock()
	self.s.zajeta = nil
	self.s.dom.Parent = nil
	if self.cc then self:_swiatloOddaj() end
	for _, g in self.lista do if g.z then g.z:usun() end end
end
return K
