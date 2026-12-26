--!native
--!optimize 2
-- Zagroda w lobby: do 20 zwierzaków różnej wielkości (na start 5) chodzi w podskokach, zatrzymuje się, rozgląda i czasem podskakuje z radości.
-- Wielkości w zagrodzie są w Katalogu (ROZMIARY, wZagrodzie). Gdy zwierzaków jest mało, trzymają się przodu zagrody, blisko gracza; im więcej miejsca zajmują, tym dalej w głąb chodzą.
--   local g = Zagroda.nowa(rodzic, LobbyDane.ZAGRODY[nr])   g:pety({ { uid, id, wariant, rozmiar }, … })   g:ustaw(t, dt)   g:usun()
-- Przy małej liczbie najczęściej stają w pasie, który widać z placu między słupami bramy. Przy tylnym płotku stoją miska, piłka i legowisko: tam nie wchodzą.
-- Zwierzaki to koła na płaskiej ziemi: odpychają się od siebie i nie dotykają płotka.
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
local TYL = 4.6 -- pas z ozdobami przy tylnym płotku (Lobby, LobbyDane.OZDOBY)
local OBRYS = 1.14 -- koło zwierzaka w zagrodzie: z.r to 0,8 najdalszego rogu, więc zostaje poza nim tylko koniuszek ucha albo ogona
local TLOK = 0.71 -- jaką część podłogi mogą zająć zwierzaki; gdy jest ciaśniej, wszystkie są odrobinę mniejsze
local LUZNO, PRZOD = 0.12, 24 -- jaką część zajmują, gdy miejsca jest dużo; najmniejsza głębokość, po której chodzą
local CO = { { 38, 1 }, { 65, 2 }, { 110, 3 }, { 1e9, 6 } } -- { studa od kamery do najbliższego zwierzaka + BLISKO, co która klatka }; pełna zagroda liczy się tak, jakby była 1,4 raza dalej
local BLISKO = 13
local CHOWA, WRACA = 256, 241 -- dalej zwierzak ma kilka pikseli

local function wielkosc(rozmiar) return (Katalog.wg.ROZMIARY[rozmiar or "normal"] or Katalog.wg.ROZMIARY.normal).wZagrodzie end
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
			local p = { z = z, uid = uid, id = w.id, wariant = w.wariant, rozmiar = w.rozmiar, k0 = z.k, kat = losuj(-pi, pi), stan = "stoi", czas = losuj(0.2, 2), faza = 0, bieg = 0, skok = 0, patrz = 0, styl = z.styl, wejscie = 0 }
			z:rozmiar(p.k0 * self.sc)
			p.r = z.r * OBRYS
			p.x, p.y = self:_miejsce(p)
			Zarobki.nowy(p)
			table.insert(self.p, p)
			self:_ustaw(p, self.Swiat.lobby() * self.miejsce, os.clock()) -- od razu na swoim miejscu, bo zagroda może się teraz nie liczyć
			z:pokaz(true, self.dom)
			task.wait()
		end
	end)
end
-- gdy zwierzaki nie mieszczą się na podłodze, wszystkie maleją tak samo, więc kolosalny zostaje największy
function G:_scisk(lista)
	local pole = 0
	for _, w in lista do
		if Katalog.wg.PETY[w.id] then
			local r = Zwierzaki.dane(w.id).r * OBRYS * wielkosc(w.rozmiar)
			pole += pi * r * r
		end
	end
	local dl = self.hz + self.tyl
	self.sc = min(1, sqrt(TLOK * 2 * self.hx * dl / max(pole, 1)))
	self.gleb = clamp(pole / (LUZNO * 2 * self.hx), PRZOD, dl)
	for _, p in self.p do
		p.z:rozmiar(p.k0 * self.sc)
		p.r = p.z.r * OBRYS
	end
end
function G:_miejsce(p, blisko) -- wolne miejsce: najlepsze z kilku losowych
	local nx, nz, naj = 0, 0, -1e9
	local gx, z0 = max(0, self.hx - p.r), p.r - self.hz -- wejście jest w −Z
	local z1 = max(z0, self.gleb - p.r - self.hz)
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
function G:_rozsun() -- nikt nie stoi w nikim ani w płotku: lżejszy ustępuje bardziej
	local pp, hx, hz, tyl = self.p, self.hx, self.hz, self.tyl
	local n = #pp
	for _ = 1, 4 do -- w tłoku jedno odepchnięcie wpycha na sąsiada, więc powtarza się, dopóki ktoś mocno na kogoś wchodzi
		local ciasno = false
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
			local gx, z0 = max(0, hx - p.r), p.r - hz
			p.x, p.y = clamp(p.x, -gx, gx), clamp(p.y, z0, max(z0, tyl - p.r))
		end
		if not ciasno then break end
	end
end

function G:_ustaw(p, cf, t)
	local w = 1 - p.wejscie
	p.z:ustaw(cf * CF(p.x, 0, p.y) * KAT(0, p.kat + (p.kreci or 0), 0), { t = t, bieg = p.bieg, faza = p.faza, zgniot = p.zgniot, skok = p.skok + w * w * 2.2 })
	Zarobki.ustaw(p)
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
	for _, p in self.p do self:_ustaw(p, cf, t) end
end
return G
