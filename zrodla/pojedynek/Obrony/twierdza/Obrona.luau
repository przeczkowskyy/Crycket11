--!native
--!optimize 2
-- OBRONA „LUCKY FORTRESS”: klaśnięcie, wir złotych monet, posąg kota szczęścia za boiskiem i złota łapa, która wyrasta przed bramką między murami i zatrzymuje piłkę.
-- Wygląd z pojedynku „Inkborn Dragon” kontra „Lucky Fortress”. Umowa z init.luau jak w ../../KONTRAKT.md; obrona nie wie, co leci.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local N = require(script.Parent.SiatkiObrony)
local Mix = require(script.Parent.Mix)
local Dane, DanePosagu = require(script.Parent.DaneMuru), require(script.Parent.DanePosagu) -- rzeźby z kostek: modele/twierdza.py
local gladko, udzial, wyjscie, sprezyscie, mix, los = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local TAU = 2 * pi
local Y = Vector3.yAxis
local M = {}
M.__index = M
local GOL = Czas.GOL
local KL, KON, PEK = Czas.KL, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka i łapa się siłują
local TE = PCHA -- obrona: łapa zamyka się na strzale
local LAP, RZUT, WR = Czas.LAP or 1e3, Czas.RZUT or 1e3, Czas.WRACA
local PSTART, WSTAJE = 2.62, 4.28 -- wyrasta posąg; wyrasta łapa
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local LAPA, LS = BRAMA * CF(-0.8, 0, 4.6), 4.2 -- łapa-ściana: podstawa i skala
local POSAG, PS = BRAMA * CF(-15, -2.6, -23) * CFrame.Angles(0, rad(16), 0), 4.6 -- za płotem, obok bramki: widać głowę, łapę i monetę
local STOI = BRAMA * V3(2.0, 0, 1.3) -- bramkarz

---------------------------------------------------------------- piłka po obronie: wyskakuje z łapy, bramkarz ją łapie i odrzuca strzelcowi
local rece = {} -- gdzie bramkarz trzyma piłkę: chwyt i wyrzut (liczone raz, przy budowie)
function M.pilka(t, kto)
	if t < LAP then
		local x = udzial(PCHA, LAP, t)
		return PK:Lerp(rece[1] or PK, x) + Y * (4 * 2.3 * x * (1 - x))
	elseif t <= RZUT then
		return kto:pilka(t)
	end
	local C = V3(B0.X, RP, B0.Z)
	local x = udzial(RZUT, WR, t)
	return (rece[2] or C):Lerp(C, x) + Y * (4 * 2.6 * x * (1 - x))
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki; zwraca wysokość i chwilę pierwszego uderzenia
	local t1
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		t1 = t1 or l
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz), t1
end

---------------------------------------------------------------- łapa: jedno obliczenie dla rysunku i dla pytań strzału
-- Wyrasta spod posadzki. Zwraca CFrame, czy jest, i skalę.
local function lapaCF(t)
	local wst = sprezyscie(udzial(WSTAJE, WSTAJE + 0.36, t))
	local y = -10 * (1 - wst)
	local kat, dk = 0, t - KON
	if dk > 0 then kat -= 9 * exp(-5 * dk) * cos(16 * dk) end
	if t > KON and t < PCHA then kat += 0.8 * sin(t * 47) end
	if GOL then
		kat -= 9 * gladko(PEK, PCHA, t)
	else
		kat += mix(0, -8, gladko(TE - 0.34, TE - 0.12, t)) * (1 - gladko(TE - 0.10, TE, t)) + 30 * gladko(TE - 0.10, TE, t) * (1 - gladko(TE + 0.14, TE + 0.34, t))
		y -= 10 * gladko(TE + 0.24, TE + 0.62, t)
	end
	return LAPA * CF(0, y, 0) * CFrame.Angles(rad(kat), 0, 0), t > WSTAJE and t < (if GOL then PCHA else TE + 0.62), LS
end
-- prawa i lewa strona poduszki, tuż przy piłce: +Y ku palcom, +Z ku piłce
function M.lapy(t)
	local cf, _, w = lapaCF(t)
	return { cf * CF(V3(-0.226, 0.833, 0.345) * w), cf * CF(V3(0.226, 0.833, 0.345) * w) }
end
-- dwa skrajne palce: walce, na których coś może się owinąć
function M.nadgarstki(t)
	local cf, _, sk = lapaCF(t)
	local w = {}
	for i, q in { 1, 4 } do
		local p = N.PALCE[q]
		w[i] = { cf = cf * CF(p[1] * sk, p[2] * sk, 0), bok = 0.27 * sk, dl = 0.62 * sk }
	end
	return w
end
function M.tulow(t)
	local cf, _, w = lapaCF(t)
	return cf * CF(0, 0.76 * w, 0.05 * w)
end
M.BRYLA = V3(1.55, 1.50, 0.70) * LS
M.WSTRZASY = if GOL then { { WSTAJE + 0.12, 0.10 }, { PCHA, 0.30 } } else { { WSTAJE + 0.12, 0.10 }, { TE, 0.38 }, { LAP, 0.14 }, { 12.12, 0.08 } }

---------------------------------------------------------------- monety i odłamki
local NM, NO = 16, 9
local function moneta(i, t) -- położenie, obrót, promień
	local a, b, c, e = los(i, 301), los(i, 302), los(i, 303), los(i, 304)
	local krec = CFrame.Angles(0, t * (1.8 + 1.2 * b) + a * 6, 0) * CFrame.Angles(0.2 * sin(t * 2 + i), 0, 0)
	if t < 4.75 then -- krążą wokół bramkarza dwoma kręgami i wpadają w miejsce, z którego wyrośnie łapa
		if t < KL then return nil end
		local z = if i % 2 == 0 then 1 else -1
		local f = (i + 0.4 * a) / NM * TAU + z * (t - KL) * 2.1
		local r = (if z > 0 then 2.7 else 3.7) * sprezyscie(udzial(KL, KL + 0.5 + 0.2 * c, t))
		local p = STOI + V3(cos(f) * r, (if z > 0 then 3.6 else 1.5) + 0.4 * sin(t * 2 + i), sin(f) * r * 0.8)
		local x = gladko(3.95 + 0.25 * a, 4.40 + 0.25 * a, t)
		p = p:Lerp(LAPA * V3(0.8 * (b - 0.5), 1.2 + 2.5 * x * c, 0.2), x)
		return p, krec, 0.58 * gladko(KL, KL + 0.25, t) * (1 - gladko(0.75, 1, x))
	elseif t < PEK - 0.5 then -- pryskają spod uderzenia
		local d = t - KON - 0.05 * a
		if d <= 0 or i > 8 then return nil end
		local f = (i + a) / 8 * TAU
		local v = BRAMA:VectorToWorldSpace(V3(cos(f) * (5 + 5 * b), sin(f) * 5 + 5, 2 + 4 * c))
		local p = PK + v * d
		local y = skoki(p.Y - v.Y * d, v.Y, 20, 0.45, d, 0.4)
		return V3(p.X, y, p.Z), krec * CFrame.Angles(d * 5, 0, 0), 0.52 * (1 - gladko(0.7, 1.1, d))
	end
	local d = t - PCHA - (if GOL then 0.04 * a else 0.05 + 0.9 * a)
	if d <= 0 then return nil end
	local zy = 1.9 + 0.7 * c
	if d >= zy then return nil end
	local v, p0
	if GOL then -- łapa pęka: monety lecą z odłamkami
		local f = (i + a) / NM * TAU
		v, p0 = BRAMA:VectorToWorldSpace(V3(cos(f) * (5 + 8 * b), 4 + 9 * e, 1 + 6 * c)), LAPA * V3(2.4 * (b - 0.5), 1 + 6 * a, 0)
	else -- deszcz monet nad bramką
		v, p0 = V3(1.5 * (b - 0.5), 1.5 * e, 1.5 * (c - 0.5)), BRAMA * V3(13 * (i / NM - 0.5) + 2 * (b - 0.5), 11 + 5 * c, -1 + 6 * e)
	end
	local pion = CFrame.Angles(0, t * (1.8 + 1.6 * b) + a * 6, 0) * CFrame.Angles(0.8 * (e - 0.5), 0, 0)
	local h = (1 - exp(-0.7 * d)) / 0.7
	return V3(p0.X + v.X * h, (skoki(p0.Y, v.Y, 19, 0.55, d, 0.42)), p0.Z + v.Z * h), pion, (0.56 + 0.14 * e) * (1 - gladko(zy - 0.45, zy, d))
end

local ODL = {} -- odłamki: gdzie w łapie leżały i jak lecą
for i = 1, NO do ODL[i] = { p = V3(((i - 1) % 3 - 1) * 0.42, 0.35 + 0.48 * ((i - 1) // 3), 0), a = los(i, 314), b = los(i, 315), c = los(i, 316) } end

---------------------------------------------------------------- budowa
local TONY = { RGB(255, 250, 210), RGB(255, 222, 84), RGB(255, 188, 32), RGB(236, 144, 24), RGB(112, 48, 26) } -- złoto od jasnego do ciemnego, 5: szczeliny
local K, KS = Dane.kostka, Dane.kostka * LS -- bok kostki łapy: w modelu i na boisku
local MURY = { { "Mur", V3(0, 0, -7.6), 0 }, { "Wieza", V3(-6.9, 0, -7.6), 0.10 }, { "Wieza", V3(6.9, 0, -7.6), 0.18 } } -- twierdza na podwórku za bramką (|x| < 9,5): kość, miejsce w układzie bramki, opóźnienie
local SM = 5.6 -- skala murów
local PIORUNY = { { 62, 4.6 }, { 158, 3.8 }, { -28, 3.8 } } -- błyskawice: kierunek na ekranie i długość
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	if not GOL then rece[1], rece[2] = sc.bramkarz:pilka(LAP), sc.bramkarz:pilka(RZUT) end
	local function bryly(kosc, n)
		local t = {}
		for i = 1, n do
			local m = Mix.czesc(Dane, kosc):Clone()
			m.Name, m.Transparency, m.Parent = kosc, 1, dom
			t[i] = { m = m, b = m.Size, wl = false }
		end
		return t
	end
	s.posag = Mix.rzezba(dom, DanePosagu)
	s.lapa, s.monety, s.odlamki = bryly("Lapa", 1)[1], bryly("Moneta", NM), bryly("Odlamek", if GOL then NO else 0)
	s.krag = N.krag()
	s.krag.Name, s.krag.Transparency, s.krag.Parent = "Krag", 1, dom
	s.krag = { m = s.krag, b = s.krag.Size, wl = false }
	s.mury = {}
	for i, d in MURY do s.mury[i] = bryly(d[1], 1)[1] end
	s.roj = Mix.roj(dom, 150, TONY, { obr = BRAMA.Rotation })
	local a, l = L.zaczep(sc.kotwica), Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 206, 110), false, 0, 12, a
	s.lampa = { a = a, l = l }
	return s
end

---------------------------------------------------------------- pomocnicze
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
local function poloz(k, skala, cf) -- bryła z kostek: skala 0 ją chowa
	local jest = skala > 0.02
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
function M:schowaj()
	self.roj:schowaj()
	self.posag:schowaj()
	for _, g in { self.monety, self.odlamki, self.mury, { self.lapa, self.krag } } do for _, k in g do poloz(k, 0) end end
	self.lampa.l.Brightness = 0
end

-- BŁYSKAWICE: trzy złote zygzaki z kostek biegną po łapie od miejsca piłki
function M:blyskawice(cel, obr, y) -- y: wiek 0–1
	for i, q in PIORUNY do
		local x = y - 0.06 * (i - 1)
		if x > 0 and x < 1 then
			local kon, f = wyjscie(min(1, x / 0.35), 2), rad(q[1])
			local kier, bok = obr * V3(cos(f), sin(f), 0), obr * V3(-sin(f), cos(f), 0)
			local w = 0.56 * gladko(0, 0.08, x) * (1 - gladko(0.55, 1, x))
			Mix.wstega(self.roj, 16, function(s)
				s *= kon
				local n = s * 5 -- pięć prostych odcinków
				local j = n // 1
				local function odchyl(k) return if k == 0 then 0 else (if k % 2 == 0 then -1 else 1) * (0.30 + 0.3 * los(k, i + 40)) end
				return cel + kier * (q[2] * s) + bok * mix(odchyl(j), odchyl(j + 1), n - j)
			end, function(s) return w * (1 - 0.45 * s) end, function(_, k) return if k % 4 == 0 then 2 else 1 end)
		end
	end
end
-- PĘKNIĘCIA ŁAPY: ciemne pola w kratce samej łapy, od miejsca piłki na zewnątrz
local PEKNIECIA = {}
do
	local zajete = {}
	for r = 1, 8 do
		local f, x, y = (r + 0.6 * los(r, 91)) / 8 * TAU, 0, 9
		for i = 1, 12 do
			local z = if (i + r) // 2 % 2 == 0 then 0.9 else -0.9
			local ex, ey = i * cos(f) - z * sin(f), 9 + i * sin(f) + z * cos(f)
			if abs(ex - x) > abs(ey - y) then x += math.sign(ex - x) else y += math.sign(ey - y) end
			local id = x + 100 * y
			if Dane.lico[id] and not zajete[id] and #PEKNIECIA < 60 then
				zajete[id] = true
				table.insert(PEKNIECIA, { V3(x + 0.5, y + 0.5, Dane.lico[id] + 0.1) * K, i / 12 })
			end
		end
	end
end

---------------------------------------------------------------- jedna chwila
local WIDOK = CF(BRAMA * V3(0.2, 0.05, 3.4)) * BRAMA.Rotation -- krąg na trawie wokół łapy i bramkarza
function M:ustaw(t, r)
	local roj, d2, dk = self.roj, t - TE, t - KON
	roj:zacznij()

	-- 1. ZŁOTE KRĘGI na posadzce: klaśnięcie, trwały krąg pod łapą i bramkarzem, uderzenie, parada
	local function fala(st, dl, p, R, n, bok)
		local y = (t - st) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, CF(p.X, 0.25, p.Z), R * (0.12 + 0.88 * wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.35, 1, y)), function(_, i) return i % 3 + 1 end, { kat = 4 })
		end
	end
	fala(KL, 0.9, STOI, 5.0, 24, 0.55)
	fala(KON, 0.9, LAPA.Position, 7.5, 28, 0.7)
	if not GOL then fala(LAP, 1.0, rece[1] or STOI, 5.0, 24, 0.5) end
	poloz(self.krag, 5.6 * sprezyscie(udzial(KL + 0.10, KL + 0.6, t)) * (1 - gladko(PCHA, PCHA + 0.4, t)) * (1 + 0.012 * sin(t * 3)), WIDOK)

	-- 2. ZŁOTE WSTĘGI wokół bramkarza
	local wir = gladko(KL, KL + 0.3, t) * (1 - gladko(4.25, 4.60, t))
	if wir > 0 then
		local R = 2.3 * sprezyscie(udzial(KL, KL + 0.5, t))
		for i = 1, 3 do
			local z = if i == 2 then -1 else 1
			local f0 = i * 2.1 + z * (t - KL) * 3.4
			Mix.wstega(roj, 11, function(x)
				local f = f0 - z * 1.7 * x
				return STOI + V3(cos(f) * R, 0.2 + 1.1 * i + 0.3 * sin(f * 2 + i), sin(f) * R * 0.85)
			end, function(x) return 0.34 * wir * min(1, x * 8) * (1 - 0.8 * x) end, function(x) return math.floor(1 + 2.9 * x) end)
		end
	end

	-- 3. POSĄG kota szczęścia za boiskiem: macha złotą łapą, po obronie podskakuje, po golu robi wielkie oczy i chowa się
	local zap = if GOL then gladko(11.80, 12.85, t) else gladko(13.75, 15.1, t)
	local szok = GOL and t > PCHA
	local radosc = if GOL then 0 else gladko(TE, TE + 0.3, t) * (1 - gladko(13.4, 13.9, t))
	local drz = if szok then 0.5 * exp(-3 * (t - PCHA)) * sin(40 * (t - PCHA)) else 0
	local wst = udzial(PSTART, PSTART + 1.25, t)
	if wst > 0 and zap < 1 then
		local y = -37 * (1 - sprezyscie(wst)) - 37 * zap ^ 1.4
		local cf = POSAG * CF(drz, y + 1.3 * radosc * abs(sin((t - TE) * 6.5)), 0) * CFrame.Angles(0, 0, rad(4 * radosc * sin((t - TE) * 6.5)))
		local kiwa = 0.5 - 0.5 * cos((t - 3.15) * TAU / 0.60)
		local mach = (if t > 3.15 and t < 4.35 then kiwa else 0) + radosc * (0.5 - 0.5 * cos((t - TE) * TAU / 0.46))
		local glowa = CFrame.Angles(rad(if szok then -7 * gladko(PCHA, PCHA + 0.12, t) else 2 * sin(t * 2.5)), 0, rad(3 * sin(t * 2.1) * (1 - zap)))
		self.posag:ustaw(cf, PS, {
			Glowa = glowa, Szok = glowa,
			Ramie = CFrame.Angles(rad(-6 + 14 * mach), 0, 0),
			Lapka = CFrame.Angles(rad(-10 + 50 * mach + 4 * sin(t * 2.5) - (if szok then 25 else 0)), 0, 0),
		})
		if self.mina ~= szok then -- dwie głowy: widać zawsze jedną
			self.mina = szok
			self.posag.k.Glowa.m.Transparency = if szok then 1 else 0
			self.posag.k.Szok.m.Transparency = if szok then 0 else 1
		end
	elseif self.posag.wl then
		self.posag:schowaj()
		self.mina = nil
	end

	-- 4. ŁAPA-ŚCIANA i MURY
	local lapa, jest, sk = lapaCF(t)
	poloz(self.lapa, if jest then sk else 0, lapa)
	for i, k in self.mury do
		local d = MURY[i]
		local st = WSTAJE + d[3]
		local w = sprezyscie(udzial(st, st + 0.40, t))
		poloz(k, if t > st and zap < 1 then SM else 0, BRAMA * CF(d[2] + V3(0.4 * drz * (if i % 2 == 0 then 1 else -1), -10 * (1 - w) - 10 * zap ^ 1.4, 0)))
	end
	Mix.wybuch(roj, 14, LAPA * V3(0, 0.3, 0.6), t - WSTAJE - 0.05, { zas = 4.2, zyc = 0.7, bok = 0.5, ziarno = 3 }) -- spod łapy pryska złoto

	if GOL and t > PEK and t < PCHA then -- pęknięcia biegną od piłki po całej łapie
		local x = udzial(PEK, PCHA - 0.08, t)
		roj:grupa(lapa.Position, lapa.Rotation)
		for _, q in PEKNIECIA do
			local w = gladko(0.8 * q[2] - 0.08, 0.8 * q[2] + 0.08, x)
			if w > 0.05 then roj:kostka(lapa * (q[1] * sk), V3(KS * w, KS * w, 0.2), 5) end
		end
	end
	if GOL then -- łapa rozpada się na kawałki i kostki
		Mix.wybuch(roj, 46, LAPA * V3(0, 3.6, 0), d2, { zas = 5.0, zyc = 1.35, bok = 0.62, spad = 13, ziarno = 5, ton = { 2, 3, 1, 4 }, skad = function(i)
			return LAPA:VectorToWorldSpace(V3(6 * (los(i, 21) - 0.5), 7 * (los(i, 22) - 0.5), 1.5 * los(i, 23)))
		end })
		for i, k in self.odlamki do
			local o = ODL[i]
			local zy = 1.7 + 0.8 * o.a
			if d2 < 0 or d2 > zy then
				poloz(k, 0)
			else
				local v = LAPA:VectorToWorldSpace(V3(o.p.X * 13 + 3 * (o.b - 0.5), 6 + (o.p.Y - 0.83) * 7 + 4 * o.a, -3 + 9 * o.c))
				local p0 = LAPA * (o.p * LS)
				local h = (1 - exp(-0.8 * d2)) / 0.8
				local wys, tl = skoki(p0.Y, v.Y, 20, 0.6, d2, 0.30)
				local kr = min(d2, (tl or d2) + 0.25) -- po upadku przestaje się kręcić
				poloz(k, LS * (1.0 + 0.5 * o.b) * (1 - gladko(zy - 0.5, zy, d2)), CF(p0.X + v.X * h, wys, p0.Z + v.Z * h) * BRAMA.Rotation * CFrame.Angles((o.a - 0.5) * 7 * kr, (o.b - 0.5) * 7 * kr, (o.c - 0.5) * 6 * kr))
			end
		end
	end
	for i, k in self.monety do
		local q, ob, w = moneta(i, t)
		poloz(k, if q then w / (4 * K) else 0, if q then CF(q) * ob else nil)
	end

	-- 5. BŁYSKAWICE, gdy piłka wbija się w łapę i gdy łapa się na niej zamyka; iskry spod rękawic; kilka jasnych kostek między łapą a piłką
	local ku = (r.kcf.Position - PK).Unit
	self:blyskawice(PK + ku * 1.8, r.kcf.Rotation, (if t < PCHA or GOL then dk else d2) / 0.75)
	if not GOL then
		Mix.wybuch(roj, 14, rece[1] or PK, t - LAP, { zas = 3.4, zyc = 0.8, bok = 0.42, ziarno = 8 })
	end
	Mix.aura(roj, 7, PK + ku * 0.4, 1.5, t, 0.36, 1, gladko(KON + 0.1, KON + 0.4, t) * (1 - gladko(PCHA - 0.1, PCHA, t)))
	roj:skoncz()

	self.lampa.a.CFrame = CF(STOI + V3(0, 3, 0) + BRAMA.ZVector * 3)
	self.lampa.l.Brightness = 0.7 * gladko(KL - 0.05, KL + 0.1, t) * (1 - gladko(PCHA, PCHA + 0.4, t)) + 0.9 * blysk(t - KL, 7) + 1.0 * blysk(t - LAP, 6)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(blysk(t - KON, 6), 0.6 * blysk(t - KL, 7), if GOL then blysk(t - PCHA, 7) else max(blysk(t - TE, 7), 0.6 * blysk(t - LAP, 6)))
end
return M
