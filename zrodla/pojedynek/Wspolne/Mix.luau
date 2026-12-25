--!native
--!optimize 2
-- MIX: efekty z kostek. Energia, wstęgi, dym, ogień, fale i wybuchy to kostki z jednej puli (rój), duże rzeczy to rzeźby z kostek, a napisy to piksele.
-- Wszystko liczy się w układzie sceny i samo przekłada na boisko, zależy tylko od podanego czasu i rusza się razem (L.stan → jedno BulkMoveTo w init.luau).
-- Jak używać i limity: KONTRAKT.md, „Efekty w stylu MIX”.
--   s.roj = Mix.roj(dom, 160, { jasny, średni, ciemny }, { obr = CFrame.lookAlong(Vector3.zero, U.F) })      -- raz, w nowy()
--   s.roj:zacznij()                                    -- w każdej klatce: od zera …
--   Mix.wstega(s.roj, 30, function(x) return punkt end, function(x) return bok end, function(x, i) return ton end)
--   Mix.wybuch(s.roj, 24, PK, t - KON, { zas = 5 })    -- … dowolnie wiele kształtów z tej samej puli …
--   s.roj:skoncz()                                     -- … a niewykorzystane kostki znikają
local L = require(script.Parent.Klocki)
local Cegielki = require(script.Parent.Cegielki)
local gladko, wyjscie, mix, los, E = L.gladko, L.wyjscie, L.mix, L.los, L.E
local V3, CF, ZERO = Vector3.new, CFrame.new, Vector3.zero
local sin, cos, abs, min, max, pi, sqrt = math.sin, math.cos, math.abs, math.min, math.max, math.pi, math.sqrt
local TAU = 2 * pi
local Mix = { barwa = Cegielki.barwa } -- barwa(część, kolor): dla brył z cegiełkami, bo tam zwykłe .Color nic nie zmienia

---------------------------------------------------------------- pula kostek
local Roj = {}
Roj.__index = Roj
-- barwy: tony z ekranu, od jasnego do ciemnego (numer tonu to miejsce na liście); o.obr: wspólny obrót kostek w scenie; o.wzor = "krzyz": krzyżyki zamiast kostek
function Mix.roj(dom, n, barwy, o)
	o = o or {}
	local r = setmetatable({ cz = {}, ile = n, nr = 0, bylo = 0, barwy = {}, obr = o.obr or CFrame.identity, R = CFrame.identity }, Roj)
	for i, c in barwy do r.barwy[i] = E(c) end
	for i = 1, n do r.cz[i] = { m = L.kopia(o.wzor or "kostka", dom), wl = false, bok = 0, ton = 0 } end
	return r
end
function Roj:zacznij() self.nr, self.brak = 0, 0 end
function Roj:grupa(p, obr) self.R = L.obrot(p) * (obr or self.obr) end -- obrót następnych kostek; p: środek grupy
function Roj:kostka(p, bok, ton) -- bok: liczba albo Vector3; ton: numer barwy
	local duza = type(bok) ~= "number"
	if not duza and bok < 0.03 then return end
	local i = self.nr + 1
	local x = self.cz[i]
	if not x then -- pula się skończyła: podgląd wypisuje, ile kostek zabrakło
		self.brak += 1
		return
	end
	self.nr = i
	if not duza then bok = math.round(bok * 50) / 50 end -- mniej zapisów rozmiaru; różnicy 1/50 studa nie widać
	if x.bok ~= bok then
		x.bok = bok
		x.m.Size = if duza then bok else V3(bok, bok, bok)
	end
	if x.ton ~= ton then
		x.ton = ton
		x.m.Color = self.barwy[ton]
	end
	if not x.wl then
		x.wl = true
		x.m.Transparency = 0
	end
	L.stan(x.m, self.R + L.P(p))
end
function Roj:skoncz()
	for i = self.nr + 1, self.bylo do
		local x = self.cz[i]
		if x.wl then
			x.wl = false
			x.m.Transparency = 1
		end
	end
	self.bylo = self.nr
	if self.brak > 0 and not self.zgloszone then
		self.zgloszone = true
		warn("Mix.roj: zabrakło kostek: " .. self.brak .. " z " .. self.ile + self.brak)
	end
end
function Roj:schowaj()
	self:zacznij()
	self:skoncz()
end

---------------------------------------------------------------- kształty z kostek; n = ile kostek bierze kształt (stałe przez całe jego życie, wtedy nic nie przeskakuje)
local function kula(i, n) -- równo rozłożone kierunki
	local y = 1 - 2 * (i - 0.5) / n
	local q, a = sqrt(max(0, 1 - y * y)), i * 2.39996
	return V3(cos(a) * q, y, sin(a) * q)
end
Mix.kula = kula
local RYTM = { [0] = 1.06, 0.98, 0.90 } -- sąsiednie kostki mają trochę inny bok: ich ścianki nie leżą w jednej płaszczyźnie, więc nie migocą
local function wartosc(f, x, i) return if type(f) == "function" then f(x, i) else f end

-- WSTĘGA wzdłuż krzywej f(0–1). bok i ton: liczba albo funkcja(x, i). Kostki stoją równo z kierunkiem strzału, więc skos sam układa się w schodki.
function Mix.wstega(r, n, f, bok, ton)
	local a = f(0)
	for i = 1, n do
		local x = (i - 0.5) / n
		local b, c = wartosc(bok, x, i), f(i / n)
		if b > 0.03 then
			local p = f(x)
			r:grupa(p)
			r:kostka(p, max(b, min((c - a).Magnitude, 1.35 * b)) * RYTM[i % 3], wartosc(ton, x, i)) -- najwyżej o tyle rośnie kostka, żeby dotknąć sąsiedniej
		end
		a = c
	end
end

-- Droga strzału na boisku jest dłuższa niż w scenie, więc wstęga za piłką rozciągnęłaby się w osobne kostki. Miarka liczy długość na boisku:
-- local m = Mix.miarka(tor, glowa, 14)   → m(d) to miejsce na torze (argument `tor`) d studów boiska za głową; tor(s): punkt sceny po s studach drogi
function Mix.miarka(tor, glowa, dl)
	local w, s = { glowa }, glowa
	for i = 2, math.ceil(dl * 2) + 2 do
		s -= 0.5 / max(0.5, (L.P(tor(s)) - L.P(tor(s - 0.1))).Magnitude / 0.1)
		w[i] = s
	end
	return function(d)
		local x = math.clamp(d * 2, 0, #w - 1.001)
		local i = x // 1
		return mix(w[i + 1], w[i + 2], x - i)
	end
end

-- PIERŚCIEŃ: leży w XZ układu cf, promień R. bok = nil: kostki akurat się stykają. o: { faza, kat = 2 koło, 6 prawie kwadrat, plaski = wysokość kostki }
local katy = {} -- [kształt] = 65 kątów, które dzielą obwód na równe odcinki; bez tego na rogach kwadratu robią się dziury
local function rowno(k)
	if katy[k] then return katy[k] end
	local a, s, p = { [0] = 0 }, { [0] = 0 }, V3(1, 0, 0)
	for i = 1, 256 do
		local c, d = cos(i / 256 * TAU), sin(i / 256 * TAU)
		local q = V3(c, 0, d) / (abs(c) ^ k + abs(d) ^ k) ^ (1 / k)
		s[i], p = s[i - 1] + (q - p).Magnitude, q
	end
	local i = 0
	for j = 1, 64 do
		while s[i + 1] and s[i] < s[256] * j / 64 - 1e-9 do i += 1 end
		a[j] = (i - (s[i] - s[256] * j / 64) / (s[i] - s[i - 1])) / 256 * TAU
	end
	katy[k] = a
	return a
end
function Mix.pierscien(r, n, cf, R, bok, ton, o)
	local k, faza = o and o.kat or 2, o and o.faza or 0
	local tab = rowno(k)
	bok = bok or min(0.9, TAU * R / n * 1.04)
	local rot = cf.Rotation
	if abs(rot.YVector.Y) < 0.7 then rot *= CFrame.Angles(if rot.ZVector.Y > 0 then pi / 2 else -pi / 2, 0, 0) end -- krąg stoi: jasny wierzch kostek ma dalej patrzeć w górę
	r:grupa(cf.Position, rot)
	for i = 1, n do
		local a = (i / n + faza / TAU) % 1 * 64
		a = mix(tab[a // 1], tab[min(64, a // 1 + 1)], a % 1)
		local c, s = cos(a), sin(a)
		local ro = R / (abs(c) ^ k + abs(s) ^ k) ^ (1 / k)
		r:kostka(cf * V3(c * ro, 0, s * ro), bok * (if i % 2 == 0 then 1 else 0.93), wartosc(ton, i / n, i))
	end
end

-- KŁĄB DYMU, PIANY albo PARY: x = wiek 0–1, R = promień. Wyskakuje szybko, rośnie i rozchodzi się na coraz mniejsze kostki. Tony: góra, środek, dół.
function Mix.klab(r, n, p, R, x, ziarno, ton)
	if x <= 0 or x >= 1 then return end
	ton = ton or { 1, 2, 3 }
	r:grupa(p)
	local q = R * (0.45 + 0.55 * wyjscie(x, 3))
	for i = 1, n do
		local a, b, d = los(i, ziarno), los(i, ziarno + 1.7), kula(i, n)
		local w = 0.60 * R * (0.65 + 0.6 * a) * gladko(-0.05, 0.22 + 0.1 * b, x) * (1 - gladko(0.35 + 0.35 * b, 1, x))
		r:kostka(p + d * V3(q, 0.8 * q, q) * (0.62 + 0.36 * b) + V3(0, 0.5 * R * x, 0), w, ton[if d.Y > 0.35 then 1 elseif d.Y > -0.35 then 2 else 3])
	end
end

-- PŁOMIEŃ (też strumień wody albo energii): kostki biegną od p wzdłuż kier przez dl studów i maleją. Tony: od nasady do czubka, dowolnie wiele.
function Mix.plomien(r, n, p, kier, dl, szer, t, ziarno, ton)
	ton = ton or { 1, 2, 3 }
	kier = kier.Unit
	local u = (if abs(kier.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis):Cross(kier).Unit
	local v = kier:Cross(u)
	r:grupa(p)
	for i = 1, n do
		local a, b = los(i, ziarno), los(i, ziarno + 2.3)
		local x = (t * (1.1 + 0.5 * b) + i / n) % 1
		local f, ro = a * TAU + 0.8 * sin(t * 2 + i), 0.62 * szer * (0.35 + 0.65 * b) * (1 - x) ^ 0.7
		r:kostka(p + kier * (dl * x) + (u * cos(f) + v * sin(f)) * ro, szer * (0.36 + 0.30 * a) * gladko(0, 0.12, x) * (1 - x) ^ 0.75, ton[min(#ton, math.floor(x * #ton) + 1)])
	end
end

-- WYBUCH: n kostek rozlatuje się z punktu p; e = sekundy od wybuchu. o: { zas = zasięg, zyc, bok, spad, kier = dodatkowa prędkość, ziarno, ton = { … },
--   skad(i) = przesunięcie początku (rozpad bryły), dol = wysokość podłogi albo false, odRazu = od pierwszej klatki pełna wielkość }
function Mix.wybuch(r, n, p, e, o)
	local zyc = o.zyc or 0.8
	if e <= 0 or e >= 1.35 * zyc then return end
	local ton, z, zas, dol = o.ton or { 1, 2, 3 }, o.ziarno or 0, o.zas or 4, if o.dol == nil then 0 else o.dol
	r:grupa(p)
	for i = 1, n do
		local a, b = los(i, z + 0.3), los(i, z + 4.1)
		local x = e / (zyc * (0.75 + 0.6 * a))
		if x < 1 then
			local w = (o.bok or 0.4) * (0.6 + 0.8 * b) * (if o.odRazu then 1 else min(1, x * 14 + 0.3)) * (1 - gladko(0.45, 1, x))
			local d = kula(i, n)
			local q = p + (if o.skad then o.skad(i) else ZERO) + d * (zas * (0.5 + 0.5 * b) * wyjscie(x, 3)) - V3(0, 0.5 * (o.spad or 7) * e * e, 0)
			if o.kier then q += o.kier * wyjscie(x, 2) end
			if dol and q.Y < dol + w / 2 then q = V3(q.X, dol + w / 2, q.Z) end
			r:kostka(q, w, ton[i % #ton + 1])
		end
	end
end

-- AURA: kilka jaśniejszych kostek krąży powoli wokół p i oddycha (to jest „poświata” w tym stylu). sila 0–1 zmienia wielkość.
function Mix.aura(r, n, p, R, t, bok, ton, sila)
	if sila < 0.05 then return end
	r:grupa(p)
	local obr = CFrame.Angles(0.3, 0.7 * t, 0.2)
	for i = 1, n do
		local d = obr * kula(i, n)
		r:kostka(p + d * (R * (1 + 0.10 * sin(t * 2.3 + 1.9 * i))), bok * (0.75 + 0.25 * sin(t * 3.1 + 2.4 * i)) * min(1, sila), wartosc(ton, i / n, i))
	end
end

---------------------------------------------------------------- rzeźby z kostek: dane z modele/woksele.py (m.model) albo narzedzia/mix/wokselizuj.py
local Rzezba = {}
Rzezba.__index = Rzezba
local wzory = {} -- [dane] = { nazwa kości → część }
-- Jedna kość jako część do kopiowania (na przykład trzydzieści takich samych pudeł): Mix.czesc(dane, "Pudlo"):Clone()
function Mix.czesc(dane, kosc)
	local w = wzory[dane]
	if not w then
		w = { barwy = {}, staw = {} }
		wzory[dane] = w
		for i, b in dane.barwy do w.barwy[i] = Color3.fromHex(b) end
		for _, k in dane.kosci or {} do w.staw[k[1]] = V3(k[3], k[4], k[5]) end
	end
	local nazwa = kosc or ""
	while w[nazwa] == "budowa" do task.wait() end
	if w[nazwa] then return w[nazwa] end
	w[nazwa] = "budowa"
	for _, d in dane.siatki do
		if (d.kosc or "") == nazwa then
			local od = w.staw[nazwa] or ZERO -- spoiny idą przez całą rzeźbę jednym rytmem
			local v, n, c, uv, tr = {}, {}, {}, {}, {}
			local function punkt(i) return V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000 end
			local t = Cegielki.trojkaty(d)
			for i = 1, #t, 4 do
				local p = { punkt(t[i]), punkt(t[i + 1]), punkt(t[i + 2]) }
				local N, ile = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v
				local kol = w.barwy[t[i + 3]]
				for q = 1, 3 do v[ile + q], n[ile + q], c[ile + q], uv[ile + q] = p[q], N, if d.neon then E(kol) else kol, if d.gladka then Cegielki.GLADKO else Cegielki.uv(p[q] + od, N, dane.krok) end
				table.insert(tr, { ile + 1, ile + 2, ile + 3 })
			end
			local ok, m = pcall(Cegielki.siatka, v, n, c, tr, uv, { neon = d.neon })
			w[nazwa] = if ok then m else nil
			if not ok then error(m, 0) end
			return m
		end
	end
	error("rzeźba nie ma kości " .. nazwa)
end
function Mix.rzezba(dom, dane)
	local s = setmetatable({ k = {}, lista = {}, wl = false }, Rzezba)
	for _, k in dane.kosci or { { dane.siatki[1].kosc or "", "", 0, 0, 0 } } do
		local x = { nazwa = k[1], rodzic = s.k[k[2]], staw = V3(k[3], k[4], k[5]) }
		x.od = x.staw - (if x.rodzic then x.rodzic.staw else ZERO)
		s.k[k[1]] = x
		table.insert(s.lista, x)
	end
	for _, d in dane.siatki do
		local x = s.k[d.kosc or ""]
		x.m = Mix.czesc(dane, d.kosc):Clone()
		x.b, x.m.Name, x.m.Transparency, x.m.Parent = x.m.Size, "Rzezba" .. x.nazwa, 1, dom
		x.v = d.v
	end
	return s
end
-- cf: miejsce rzeźby w scenie (zero modelu); skala; pozy: { kość = obrót (i przesunięcie) wokół stawu, w układzie modelu }.
-- Kolejność kości w danych: rodzic przed dzieckiem. Całość przekłada się na boisko sztywno, więc rzeźba nigdy się nie wygina.
-- Zwraca sam układ kości: s.k.Glowa.cf (na boisku). `tylkoPoza`: liczy pozę, ale nic nie pokazuje (początek rozpadu).
function Rzezba:ustaw(cf, skala, pozy, tylkoPoza)
	skala = skala or 1
	self.cf, self.skala = cf, skala
	local W = L.W(cf)
	for _, x in self.lista do
		x.cf = (if x.rodzic then x.rodzic.cf else W) * CF(x.od * skala)
		local p = pozy and pozy[x.nazwa]
		if p then x.cf *= p end
		if x.m and not tylkoPoza then
			if x.skala ~= skala then
				x.skala = skala
				x.m.Size = x.b * skala
			end
			L.stan(x.m, x.cf)
		end
	end
	if tylkoPoza then self:schowaj() else self:_widac(true) end
end
function Rzezba:_widac(jest)
	if self.wl == jest then return end
	self.wl = jest
	for _, x in self.lista do if x.m then x.m.Transparency = if jest then 0 else 1 end end
end
function Rzezba:schowaj() self:_widac(false) end
-- ODLOT: po rz:ustaw(…) każda kość odlatuje jako cała bryła, powoli się obraca i maleje przez `zyc` sekund; e = sekundy od rozpadu.
function Rzezba:odlot(e, skad, sila, zyc)
	for i, x in self.lista do
		if x.m then
			local a, b = los(i, 3.1), los(i, 7.7)
			local w = self.skala * (1 - gladko(0.35, 1, e / zyc))
			local kier = x.cf.Position - L.P(skad)
			kier = (if kier.Magnitude > 0.1 then kier.Unit else Vector3.yAxis) + V3(0, 0.5, 0)
			x.skala = w
			x.m.Size = x.b * max(0.01, w)
			L.stan(x.m, CF(kier * (sila * (0.75 + 0.5 * a) * (1 - math.exp(-2.5 * e)) / 2.5)) * x.cf * CFrame.Angles((a - 0.5) * 2.4 * e, (b - 0.5) * 2 * e, (0.5 - a) * 2 * e))
		end
	end
end
-- ROZPAD rzeźby na kostki roju: e = sekundy od rozpadu, reszta jak w Mix.wybuch. Rzeźba ma stać w pozie z chwili rozpadu: rz:ustaw(cf, skala, pozy, true).
-- Miejsca są już na boisku, dlatego wolno tego używać tylko przy bramce (tam scena i boisko to to samo).
function Mix.rozpad(r, n, rz, e, o)
	local p0 = rz.cf.Position
	o = table.clone(o)
	o.skad = function(i)
		local x = rz.lista[(i - 1) % #rz.lista + 1]
		if not x.v then return x.cf.Position - p0 end
		local q = (math.floor(los(i, 5.5) * (#x.v / 3)) + 1) * 3
		return x.cf * (V3(x.v[q - 2], x.v[q - 1], x.v[q]) * (rz.skala / 1000)) - p0
	end
	Mix.wybuch(r, n, p0, e, o)
end

---------------------------------------------------------------- napis z pikseli
-- d: Napis z NapisyWspolne, NapisyAtaku albo NapisyObrony (kontury liter); pismo: pięć barw ze StylAtaku/StylObrony.pismo (lico góra i dół, obwódka góra i dół, tło).
-- Zwraca część tej samej wielkości co dotychczasowe `napis` w Starcie.luau (jednostka = wysokość litery, środek w zerze, przodem do +Z).
-- o: { wys = pikseli na jednostkę wysokości (13), wybor(x, y) = zostaw tylko te piksele }
function Mix.napis(d, pismo, o)
	o = o or {}
	local kr = 1 / (o.wys or 13)
	local nx, ny, PR = math.ceil(d.szer / kr / 2 + 2) * 2, math.ceil(1.16 / kr / 2) * 2, 4 -- PR × PR próbek w pikselu
	local mapa = {} -- [warstwa][x + y * SZ] = ile próbek
	for w = 1, 3 do
		local m, war = {}, d.warstwy[w]
		mapa[w] = m
		local od = os.clock()
		for j = 1, #war[2], 3 do
			if os.clock() - od > 0.006 then -- długa budowa oddaje klatkę
				task.wait()
				od = os.clock()
			end
			local X, Y = {}, {}
			for i = 1, 3 do
				local z = war[2][j + i - 1] * 2
				X[i], Y[i] = (war[1][z - 1] / 1000 / kr + nx / 2) * PR, (war[1][z] / 1000 / kr + ny / 2) * PR
			end
			for y = max(0, math.ceil(min(Y[1], Y[2], Y[3]) - 0.5)), min(ny * PR - 1, math.ceil(max(Y[1], Y[2], Y[3]) - 0.5) - 1) do
				local a, b = 1e9, -1e9 -- odcinek trójkąta w tym wierszu próbek
				for i = 1, 3 do
					local k = i % 3 + 1
					if (Y[i] <= y + 0.5) ~= (Y[k] <= y + 0.5) then
						local x = X[i] + (X[k] - X[i]) * (y + 0.5 - Y[i]) / (Y[k] - Y[i])
						a, b = min(a, x), max(b, x)
					end
				end
				for x = max(0, math.ceil(a - 0.5)), min(nx * PR, math.ceil(b - 0.5)) - 1 do
					local id = x // PR + (y // PR) * 1000
					m[id] = (m[id] or 0) + 1
				end
			end
		end
	end
	local function jest(w, i, j) return (mapa[w][i + j * 1000] or 0) >= (if w == 1 then 0.45 else 0.5) * PR * PR end
	local jasny, ciemny = pismo[1]:Lerp(Color3.new(1, 1, 1), 0.5), pismo[2]:Lerp(pismo[4], 0.25)
	return L.plaskorzezba(nx, nx * kr / 2, function(x, y)
		if o.wybor and not o.wybor(x, y) then return nil end
		local i, j = math.floor(x / kr + nx / 2), math.floor(y / kr + ny / 2)
		if jest(1, i, j) then -- klocek litery: jasny górny brzeg, ciemniejszy dolny
			return E(if not jest(1, i, j + 1) then jasny elseif not jest(1, i, j - 1) then ciemny elseif y > -0.08 then pismo[1] else pismo[2]), 0.04
		end
		if jest(2, i, j) then return E(if y > 0 then pismo[3] else pismo[4]), 0.02 end
		return if jest(3, i, j) then E(pismo[5]) else nil, 0
	end, { ny = ny, tyl = false, polowa = max(d.szer / 2 + 0.2, 0.9) })
end

return Mix
