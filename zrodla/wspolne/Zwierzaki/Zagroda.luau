--!native
--!optimize 2
-- Zagroda w lobby: do 20 zwierzaków różnej wielkości (na start 5) chodzi w podskokach, zatrzymuje się, rozgląda i czasem podskakuje z radości.
-- Wielkości w zagrodzie są w Katalogu (ROZMIARY, wZagrodzie). Gdy zwierzaków jest mało, trzymają się przodu zagrody, blisko gracza; im więcej miejsca zajmują, tym dalej w głąb chodzą.
--   local g = Zagroda.nowa(rodzic, LobbyDane.ZAGRODY[nr])   g:pety({ { uid, id, wariant, rozmiar, dochod }, … })   g:ustaw(t, dt)   g:usun()
-- Przy małej liczbie najczęściej stają w pasie, który widać z placu między słupami bramy. Przy tylnym płotku stoją miska, piłka i legowisko: tam nie wchodzą.
-- Zwierzaki to koła na płaskiej ziemi: odpychają się od siebie i nie dotykają płotka. Olbrzymy trzymają się dalej od wejścia: widać je z placu nad resztą, a wejście zostaje wolne.
-- Olbrzym, który stanął między kamerą a kotkiem gracza, robi się przezroczysty.
-- Napisy z zarobkiem nad głowami robi Zarobki.luau.
-- Koszt: zagroda poza kadrem nie liczy się wcale, dalsza liczy się rzadziej, a z innego pasa (gdy głąb placu nie stoi w świecie) jest schowana. Świat jeździ (Swiat.kotwicz),
-- więc miejsce zagrody bierze się co klatkę ze Swiat.lobby(), a zwierzaki, których akurat nikt nie liczy, przesuwa Swiat.
local Zwierzaki = require(script.Parent)
local Zarobki = require(script.Parent:WaitForChild("Zarobki"))
local Katalog = require(script.Parent.Parent:WaitForChild("Katalog"))
local CF, KAT = CFrame.new, CFrame.Angles
local sin, cos, pi, max, min, clamp, sqrt, abs, exp = math.sin, math.cos, math.pi, math.max, math.min, math.clamp, math.sqrt, math.abs, math.exp
local G = {}
G.__index = G
local PLOT = 0.9 -- wolne miejsce przy płotku
local SIEGA = { tygrys = 1.56, wieloryb = 1.5, meduza = 1.85, baran = 1.47, kirin = 1.49 } -- jak daleko od środka (w z.r) sięga w ruchu ucho, ogon albo skrzydło; zmierzone na modelach, pozostałe najwyżej SIEGA_R
local SIEGA_R, LUZ_PLOTU = 1.45, 0.85 -- LUZ_PLOTU: o tyle studów ten koniuszek może wejść w pas PLOT
local TYL = 4.6 -- pas z ozdobami przy tylnym płotku (Lobby, LobbyDane.OZDOBY)
local OBRYS = 1.14 -- koło zwierzaka w zagrodzie: z.r to 0,8 najdalszego rogu, więc zostaje poza nim tylko koniuszek ucha albo ogona
local OBRYS_OGON = { tygrys = 1.24 } -- ogon tygrysa wystaje najdalej ze wszystkich, więc jego koło jest większe
local TLOK, TLOK_D = 0.69, 0.66 -- jaką część podłogi mogą zająć zwierzaki (gdy jest ciaśniej, są odrobinę mniejsze); TLOK_D: gdy prawie całą zajmują olbrzymy, bo między nimi zwykłe nie mają którędy przejść
local WIELKI, OBRYS_W = 4.4, 1.28 -- od tej wielkości (TITANIC) koło sięga za najdalszy róg: ucho olbrzyma to już kilka studów
local OLBRZYM, MALE = 3, 0.9 -- od tej wielkości (wZagrodzie, czyli od HUGE) zwierzak ustępuje w tłoku pierwszy; mniejsze nie maleją bardziej niż do MALE
local ZASLANIA, WIDAC = 3.2, 0.8 -- od jakiego promienia zwierzak może zasłonić kotka i jak bardzo robi się wtedy przezroczysty
local LUZNO, PRZOD = 0.12, 24 -- jaką część zajmują, gdy miejsca jest dużo; najmniejsza głębokość, po której chodzą
local CO = { { 38, 1 }, { 65, 2 }, { 110, 3 }, { 1e9, 6 } } -- { studa od kamery do najbliższego zwierzaka + BLISKO, co która klatka }; pełna zagroda liczy się tak, jakby była 1,4 raza dalej
local BLISKO = 13
local CHOWA, WRACA = 256, 241 -- dalej zwierzak ma kilka pikseli

local function wielkosc(rozmiar) return (Katalog.wg.ROZMIARY[rozmiar or "normal"] or Katalog.wg.ROZMIARY.normal).wZagrodzie end
local function odWejscia(r) return clamp((r - 5) * 2.4, 0, 11) end -- ile wolnego miejsca zostawia przed sobą zwierzak o promieniu r: do kolosalnego nic
local function obrys(k0, id) return if k0 > WIELKI then OBRYS_W else (OBRYS_OGON[id] or OBRYS) end
local function promienie(p) -- r: koło wobec sąsiadów, rp: wobec płotka
	p.r = p.z.r * obrys(p.k0, p.id)
	p.rp = max(p.r, p.z.r * (SIEGA[p.id] or SIEGA_R) - LUZ_PLOTU)
end
local function losuj(a, b) return a + (b - a) * math.random() end
local function roznica(a, b) return (b - a + pi) % (2 * pi) - pi end

function G.nowa(rodzic, zagroda)
	local Swiat = require(script.Parent.Parent:WaitForChild("Swiat"))
	local dom = Instance.new("Folder")
	dom.Name = "Zwierzaki"
	dom.Parent = rodzic
	local g = setmetatable({
		dom = dom, rodzic = rodzic, Swiat = Swiat, miejsce = zagroda.cf, hx = zagroda.szer / 2 - PLOT, hz = zagroda.gl / 2 - PLOT, tyl = zagroda.gl / 2 - TYL, gleb = PRZOD,
		zasieg = sqrt(zagroda.szer ^ 2 + zagroda.gl ^ 2) / 2 + 3, -- promień zagrody razem z wystającym zwierzakiem
		p = {}, dlug = 0, nr = math.random(0, 11), klatka = 0, odlacz = Swiat.dodaj(dom),
	}, G)
	Zarobki.dodaj(g)
	return g
end
function G:usun()
	if self.koniec then return end
	self.koniec = true
	self.odlacz()
	Zarobki.zabierz(self)
	for _, p in self.p do p.z:usun() end
	self.p = {}
	self.dom:Destroy()
end

-- Zostawia te, które już chodzą, usuwa brakujące, a nowe dokłada po jednym (pierwszy taki model buduje się kilka klatek).
function G:pety(lista)
	local chce = {}
	for i, w in lista do chce[tostring(w.uid or i)] = w end
	for i = #self.p, 1, -1 do
		local p = self.p[i]
		local w = chce[p.uid]
		if w and w.id == p.id and w.wariant == p.wariant and w.rozmiar == p.rozmiar then
			chce[p.uid] = nil
			if p.dochod ~= w.dochod then -- ten sam zwierzak zarabia teraz inaczej: zostaje na miejscu, zmienia się napis
				p.dochod = w.dochod
				Zarobki.nowy(p)
			end
		else
			p.z:usun()
			Zarobki.zdejmij(p)
			table.remove(self.p, i)
		end
	end
	self.zmiana = (self.zmiana or 0) + 1
	local moja = self.zmiana
	self:_scisk(lista)
	task.spawn(function()
		for uid, w in chce do
			if self.koniec or self.zmiana ~= moja then return end
			if not Katalog.wg.PETY[w.id] then continue end
			local z = Zwierzaki.nowy(w.id, w.wariant, wielkosc(w.rozmiar))
			if self.koniec or self.zmiana ~= moja then return z:usun() end
			local p = { z = z, uid = uid, id = w.id, wariant = w.wariant, rozmiar = w.rozmiar, dochod = w.dochod, k0 = z.k, kat = losuj(-pi, pi), stan = "stoi", czas = losuj(0.2, 2), faza = 0, bieg = 0, skok = 0, patrz = 0, styl = z.styl, wejscie = 0 }
			z:rozmiar(p.k0 * self:_skala(p.k0))
			promienie(p)
			p.x, p.y = self:_miejsce(p)
			Zarobki.nowy(p)
			table.insert(self.p, p)
			self:_ustaw(p, self.Swiat.lobby() * self.miejsce, os.clock()) -- od razu na swoim miejscu, bo zagroda może się teraz nie liczyć
			z:pokaz(true, self.dom)
			task.wait()
		end
	end)
end
-- Gdy zwierzaki nie mieszczą się na podłodze, maleją olbrzymy: kilka największych zajmuje tyle miejsca co cała reszta, więc zwykłe zostają zwykłe. Kolejność wielkości się nie zmienia.
-- sc: skala olbrzymów, scM: skala mniejszych
function G:_scisk(lista)
	local pole, duze, wielkie, r3, s3 = 0, 0, 0, 0, 0 -- r3, s3: do średniego koła i średniego zasięgu, ważonych polem
	for _, w in lista do
		if Katalog.wg.PETY[w.id] then
			local k = wielkosc(w.rozmiar)
			local zr = Zwierzaki.dane(w.id).r * k
			local r = zr * obrys(k, w.id)
			pole += pi * r * r
			r3 += pi * r * r * r
			s3 += pi * r * r * zr * (SIEGA[w.id] or SIEGA_R)
			if k >= OLBRZYM then duze += pi * r * r end
			if k > WIELKI then wielkie += pi * r * r end
		end
	end
	local dl = self.hz + self.tyl
	local wolne
	self.sc = 1
	for _ = 1, 3 do -- pas przy płotku, w który koła nie wchodzą, zależy od skali, a skala od niego
		local pas = max(0, (s3 - r3) / max(pole, 1) * self.sc - LUZ_PLOTU)
		wolne = (TLOK + (TLOK_D - TLOK) * wielkie / max(pole, 1)) * 2 * (self.hx - pas) * (dl - 2 * pas)
		self.sc = min(1, sqrt(wolne / max(pole, 1)))
	end
	self.scM = max(self.sc, min(MALE, 1.25 * self.sc))
	if self.scM > self.sc and duze > 0 then self.sc = sqrt(max(wolne - (pole - duze) * self.scM ^ 2, 0.25 * wolne) / duze) end
	self.gleb = clamp(pole / (LUZNO * 2 * self.hx), PRZOD, dl)
	for _, p in self.p do
		p.z:rozmiar(p.k0 * self:_skala(p.k0))
		promienie(p)
	end
end
function G:_skala(k0) return if k0 >= OLBRZYM then self.sc else self.scM end
function G:_miejsce(p, blisko) -- wolne miejsce: najlepsze z kilku losowych
	local nx, nz, naj = 0, 0, -1e9
	local gx, z0 = max(0, self.hx - p.rp), p.rp - self.hz + odWejscia(p.r) -- wejście jest w −Z
	local z1 = max(z0, self.gleb - p.rp - self.hz)
	for _ = 1, 9 do
		local z = losuj(z0, z1)
		local bok = if self.gleb == PRZOD and math.random() < 0.7 then min(gx, 3.6 + 0.27 * (z + self.hz)) else gx -- kamera za graczem przy wejściu widzi taki klin
		local x = losuj(-bok, bok)
		local luz = 1e9
		for _, q in self.p do
			if q ~= p then luz = min(luz, sqrt((q.x - x) ^ 2 + (q.y - z) ^ 2) - q.r - p.r) end
		end
		luz = min(luz, 1.5)
		if blisko then luz -= 0.05 * sqrt((p.x - x) ^ 2 + (p.y - z) ^ 2) end
		if luz > naj then nx, nz, naj = x, z, luz end
	end
	return nx, nz
end

function G:_ruch(p, dt)
	p.czas -= dt
	local k = p.z.k
	if p.stan == "stoi" then
		if p.czas <= 0 then
			local c = math.random()
			if c < 0.62 then
				p.stan, p.cx, p.cy = "idzie", self:_miejsce(p, true)
				p.czas = 7
			elseif c < 0.80 then
				p.stan, p.czas, p.obrot = "radosc", 0.85, if math.random() < 0.4 then 2 * pi else 0
			else
				p.czas = losuj(1.2, 3)
				p.cel = p.kat + losuj(-1.4, 1.4)
			end
		elseif p.cel then
			local d = roznica(p.kat, p.cel)
			p.kat += d * (1 - exp(-3 * dt))
			if abs(d) < 0.05 then p.cel = nil end
		end
	elseif p.stan == "idzie" then
		local dx, dz = p.cx - p.x, p.cy - p.y
		local d = sqrt(dx * dx + dz * dz)
		if d < 0.35 + 0.2 * k or p.czas <= 0 then
			p.stan, p.czas, p.cel = "stoi", losuj(1.2, 4.2), p.kat + losuj(-0.9, 0.9)
		else
			local r = roznica(p.kat, math.atan2(-dx, -dz))
			p.kat += clamp(r * 6, -4.2, 4.2) * dt
			local wprzod = clamp(cos(r), 0, 1)
			local h = if p.styl == "dwa" or p.styl == "owad" or p.styl == "lot" then 0.8 else (if (Zwierzaki.podskok(p.faza)) > 0 then 1.30 else 0.10) -- stopy nie ślizgają się przy lądowaniu
			local v = 2.5 * sqrt(k) * wprzod * h * p.bieg * min(1, d)
			p.x -= sin(p.kat) * v * dt
			p.y -= cos(p.kat) * v * dt
		end
	else -- radość: wysoki podskok, czasem z obrotem
		if p.czas <= 0 then p.stan, p.czas, p.skok = "stoi", losuj(0.8, 2.6), 0 end
	end
	local x = if p.stan == "radosc" then clamp(1 - p.czas / 0.85, 0, 1) else 0
	p.skok = if x > 0.18 then 4 * ((x - 0.18) / 0.82) * (1 - (x - 0.18) / 0.82) * 0.75 * sqrt(k) else 0
	p.zgniot = if x > 0 and x <= 0.18 then sin(pi * x / 0.18) else 0
	p.kreci = if x > 0.18 then (p.obrot or 0) * (x - 0.18) / 0.82 else 0
	p.bieg += ((if p.stan == "idzie" then 1 else 0) - p.bieg) * (1 - exp(-7 * dt))
	if p.bieg > 0.01 then p.faza += dt * Zwierzaki.tempo(k) else p.faza = 0 end
	p.wejscie = min(1, p.wejscie + dt * 2.5)
end
function G:_rozsun() -- nikt nie stoi w nikim ani w płotku: lżejszy ustępuje bardziej, chyba że stoi już pod płotkiem albo między dwoma większymi (stoje) i nie ma dokąd
	local pp, hx, hz, tyl = self.p, self.hx, self.hz, self.tyl
	local n = #pp
	for _ = 1, 4 do -- w tłoku jedno odepchnięcie wpycha na sąsiada, więc powtarza się, dopóki ktoś mocno na kogoś wchodzi
		local ciasno = false
		for _, p in pp do p.styka = 0 end -- ilu większych go popycha
		for i = 1, n - 1 do
			local a = pp[i]
			for j = i + 1, n do
				local b = pp[j]
				local dx, dz = b.x - a.x, b.y - a.y
				local m = a.r + b.r + 0.12
				local d2 = dx * dx + dz * dz
				if d2 < m * m then
					local d = sqrt(d2)
					if d < 1e-3 then dx, dz, d = cos(i), sin(i), 1 end
					local w = b.r * b.r / (a.r * a.r + b.r * b.r)
					local maly = if a.r < b.r then a else b
					maly.styka += 1
					if maly.stoje then w = if maly == a then min(w, 0.35) else max(w, 0.65) end
					local e = (m - min(d, m)) * 0.6
					if e > 0.08 then ciasno = true end
					a.x -= dx / d * e * w
					a.y -= dz / d * e * w
					b.x += dx / d * e * (1 - w)
					b.y += dz / d * e * (1 - w)
					-- idący na kogoś szuka innej drogi
					if a.stan == "idzie" and a.czas < 6 then a.czas = min(a.czas, 0.35) end
					if b.stan == "idzie" and b.czas < 6 then b.czas = min(b.czas, 0.35) end
				end
			end
		end
		for _, p in pp do
			local gx, z0 = max(0, hx - p.rp), p.rp - hz + odWejscia(p.r)
			local x, y = clamp(p.x, -gx, gx), clamp(p.y, z0, max(z0, tyl - p.rp))
			p.stoje = p.styka + (if x ~= p.x or y ~= p.y then 2 else 0) >= 2
			p.x, p.y = x, y
		end
		if not ciasno then break end
	end
end

function G:_ustaw(p, cf, t)
	local w = 1 - p.wejscie
	p.z:ustaw(cf * CF(p.x, 0, p.y) * KAT(0, p.kat + (p.kreci or 0), 0), { t = t, bieg = p.bieg, faza = p.faza, zgniot = p.zgniot, skok = p.skok + w * w * 2.2 })
	Zarobki.ustaw(p)
end
-- kamera (q, układ zagrody) patrzy na kotka gracza (c): olbrzym na tej linii robi się przezroczysty, zanim cały ekran zrobi się jednym wielkim futrem
function G:_odslon(p, q, c, dt)
	local cel = 0
	if p.r > ZASLANIA then
		local dx, dz = c.X - q.X, c.Z - q.Z
		local u = clamp(((p.x - q.X) * dx + (p.y - q.Z) * dz) / max(dx * dx + dz * dz, 1e-3), 0, 1)
		local ex, ez = q.X + dx * u - p.x, q.Z + dz * u - p.y
		if ex * ex + ez * ez < (0.85 * p.r) ^ 2 and q.Y + (c.Y - q.Y) * u < p.z.wys then cel = WIDAC end
	end
	local x = p.prze or 0
	if x == cel then return end
	x = if x < cel then min(cel, x + dt * 4) else max(cel, x - dt * 3)
	p.prze = x
	p.kryje = p.kryje or {} -- [część] = jej zwykła przezroczystość
	for i, m in p.z.m do
		if not p.kryje[i] then p.kryje[i] = m.Transparency end
		m.Transparency = 1 - (1 - p.kryje[i]) * (1 - x)
	end
end
function G.bezNapisow() Zarobki.schowaj() end -- czysty kadr na czas skilla, kapsuły i notatnika; wracają przy następnym `ustaw`
function G:ustaw(t, dt)
	Zarobki.klatka(t) -- raz na klatkę dla wszystkich zagród
	if #self.p == 0 then return end
	local kam = workspace.CurrentCamera
	local cf = self.Swiat.lobby() * self.miejsce
	local od = kam.CFrame:PointToObjectSpace(cf.Position)
	local d = od.Magnitude
	local plac = self.Swiat.bloki[0]
	if d > CHOWA or (self.schowana and d > WRACA) or (plac and plac.stoi < 3) then
		if not self.schowana then self.schowana, self.dom.Parent = true, nil end
		return
	elseif self.schowana then
		self.schowana, self.dom.Parent = nil, self.rodzic
	end
	self.dlug = min(self.dlug + dt, 0.4)
	-- poza kadrem: z tyłu albo dalej w bok niż krawędź ekranu
	local v, r = kam.ViewportSize, self.zasieg
	local tg = math.tan(math.rad(kam.FieldOfView / 2)) * v.X / max(1, v.Y)
	if -od.Z < -r or abs(od.X) > -od.Z * tg + r * sqrt(1 + tg * tg) then return end
	self.klatka += 1
	local q = cf:PointToObjectSpace(kam.CFrame.Position) -- zagroda jest długa, więc liczy się odległość do jej zajętej części, a nie do środka
	d = BLISKO + sqrt(max(0, abs(q.X) - self.hx) ^ 2 + max(0, -self.hz - q.Z, q.Z + self.hz - self.gleb) ^ 2 + q.Y ^ 2)
	local licz = d * (0.6 + 0.04 * #self.p)
	for _, c in CO do
		if licz < c[1] then
			if (self.klatka + self.nr) % c[2] ~= 0 then return end
			break
		end
	end
	dt, self.dlug = self.dlug, 0
	for _, p in self.p do self:_ruch(p, dt) end
	self:_rozsun()
	local kot = self.miejsce:PointToObjectSpace(self.Swiat.p + Vector3.new(0, 3, 0))
	for _, p in self.p do
		self:_ustaw(p, cf, t)
		self:_odslon(p, q, kot, dt)
	end
end
return G
