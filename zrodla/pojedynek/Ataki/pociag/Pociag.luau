--!native
--!optimize 2
-- Tor i pociąg Bullet Express (DanePociagu.luau: modele/skille/pociag.py). Tor to gładka krzywa NA BOISKU: zza strzelca przez piłkę, łukiem pod obronę, rampą w górę
-- do piłki (U.PK), a po golu z rampy do bramki. Każdy wagon stoi na torze dwoma wózkami, więc skład sam wygina się na zakrętach.
--   Pociag.miejsce(G)      liczy tor dla miejsca gracza (woła Strzal.miejsce); potem wszystko zależy tylko od t
--   Pociag.tor(u)          punkt na główce szyny; u = 0 pod piłką strzelca, Pociag.KONIEC pod piłką w obronie, dalej do bramki (Pociag.META)
--   Pociag.STR             w którą stronę ekranu jedzie pociąg: 1 w prawo, −1 w lewo (kamera, kotek i smugi są wtedy lustrzane)
--   Pociag.nos(t)          gdzie na torze jest czubek nosa;  Pociag.loko(t) → CFrame nosa (przód −Z), skala
--   Pociag.dach(t)         miejsce na dachu, gdzie stoi kotek (Kot.luau)
--   Pociag.scena(p)        punkt na boisku → punkt sceny (odwrotność Klocki.P), żeby Strzal.pilka mogła oddać piłkę z czoła pociągu
--   p:ustaw(t, mina)       rysuje skład; mina: "Zle", "Wesole", "Kolka"
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DanePociagu)
local gladko, udzial, wyjscie, sprezyscie, mix, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.klucze
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local P = {}
P.__index = P
local K = 0.32 -- bok kostki modelu
local GOL, U1, KON, PEK = Czas.GOL, Czas.U1, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local BRAMA, PK, B0, F = U.BRAMA, U.PK, U.B0, U.F
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local GLOWKA = 0.42 -- wysokość główki szyny nad murawą
local WYSP, PRZED = 6.3 * K, U.RP + 0.06 -- środek piłki nad szyną i przed nosem
local LOKO, WAGON, ODSTEP = 36 * K, 30 * K, 0.95 -- długości; w odstępie jest harmonijka
local DACH = V3(0, 18 * K, 7.1)
P.WYSP, P.PRZED, P.LOKO, P.WAGON, P.WAGONY, P.ZABAWKA = WYSP, PRZED, LOKO, WAGON, 3, 0.40
P.PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
P.MALEJE = PCHA + 0.95 -- (obrona) lokomotywa kurczy się do zabawki
P.JEDZIE = PCHA + 2.05 -- (obrona) zabawka odwozi kotka do domu
P.WYSIADA = Czas.WRACA - 0.15

---------------------------------------------------------------- przełożenie sceny na boisko i z powrotem (te same wzory co w init.luau i Klocki.luau)
local A, DLP
local function waga(p)
	local x = math.clamp(((p - B0):Dot(F) / DLP - 0.16) / 0.70, 0, 1)
	return x * x * (3 - 2 * x)
end
local function scena(q)
	if not A then return q end
	local a, b, p = 0, 1, q -- PP(p) = M(w)·p + O(w): szukamy wagi w, przy której punkt sceny ma dokładnie tę wagę
	local X0, Z0, O0 = A.XVector, A.ZVector, A.Position
	for _ = 1, 16 do
		local s = (a + b) / 2
		local xx, xz, zx, zz = mix(X0.X, 1, s), mix(X0.Z, 0, s), mix(Z0.X, 0, s), mix(Z0.Z, 1, s)
		local dx, dz = q.X - O0.X * (1 - s), q.Z - O0.Z * (1 - s)
		local wyz = xx * zz - zx * xz
		if abs(wyz) < 0.02 then wyz = 0.02 end
		p = V3((dx * zz - zx * dz) / wyz, q.Y, (xx * dz - dx * xz) / wyz)
		if waga(p) > s then a = s else b = s end
	end
	return p
end
P.scena = scena

---------------------------------------------------------------- tor
local W, DL, N, UK, UM -- punkty, długości, gdzie pod piłką w obronie, gdzie meta w bramce
P.HD = -BZ -- kierunek, w którym pociąg wjeżdża na obronę
local function punkt(u)
	if u <= DL[1] then return W[1] + (W[2] - W[1]).Unit * (u - DL[1]) end
	if u >= DL[N] then return W[N] + (W[N] - W[N - 1]).Unit * (u - DL[N]) end
	local a, b = 1, N
	while b - a > 1 do
		local m = (a + b) // 2
		if DL[m] <= u then a = m else b = m end
	end
	return W[a]:Lerp(W[b], (u - DL[a]) / (DL[b] - DL[a]))
end
local function wys(u) -- rampa pod piłkę w obronie, a za nią skok w dół do bramki
	local g = max(GLOWKA, PK.Y - WYSP)
	return mix(GLOWKA, g, gladko(UK - 17, UK - 2.5, u)) * (1 - gladko(UK + 1.5, UM - 1, u)) + 0.12 * gladko(UK + 1.5, UM - 1, u)
end
P.wys = wys
function P.tor(u) return punkt(u) + Y * wys(u) end
local tor = P.tor
local function ustaw_(Bp, d, fi)
	local str = if fi <= 0.08 then 1 else -1 -- 1: pociąg jedzie po ekranie w prawo, −1: w lewo; zawsze od strony strzelca, więc tor nie przecina kadru przed kamerą
	local kam = str * math.clamp(str * fi + 0.68, 0.15, 0.55) -- z której strony bramki stoi kamera (w radianach od osi)
	local th = kam - str * 1.12 -- z której strony nadjeżdża pociąg: trzy czwarte bokiem do kamery
	P.KAMERA, P.STR = kam, str
	local h = -(BZ * cos(th) + BX * sin(th))
	P.HD, P.D = h, d
	local Kp = PK * POZIOM
	local dl = (Kp - Bp).Magnitude
	local m1, m2 = min(9, 0.26 * dl), min(17, 0.42 * dl)
	local pkt = { Bp - d * 110, Bp - d * 60, Bp - d * 26, Bp, Bp + d * m1, Kp - h * m2, Kp - h * (0.5 * m2), Kp, Kp + h * 1.6 + (BRAMA * V3(U.HIT.X, 0, 0) * POZIOM - Kp).Unit * 0.8, BRAMA * V3(U.HIT.X, 0, 1.4) * POZIOM, BRAMA * V3(U.HIT.X, 0, -0.35) * POZIOM }
	local n, w, s, ds = #pkt, {}, 0, {}
	for i = 1, n - 1 do
		local a, b, c, e = pkt[max(1, i - 1)], pkt[i], pkt[i + 1], pkt[min(n, i + 2)]
		-- dośrodkowa odmiana krzywej: przy nierównych odstępach nie robi pętli
		local t0, t1 = 0, sqrt(max(0.1, (b - a).Magnitude))
		local t2 = t1 + sqrt((c - b).Magnitude)
		local t3 = t2 + sqrt(max(0.1, (e - c).Magnitude))
		if i == n then break end
		for j = 0, 19 do
			local t = mix(t1, t2, j / 20)
			local q
			if i == 1 or i == n - 1 then q = b:Lerp(c, j / 20) else
				local a1 = a * ((t1 - t) / (t1 - t0)) + b * ((t - t0) / (t1 - t0))
				local a2 = b * ((t2 - t) / (t2 - t1)) + c * ((t - t1) / (t2 - t1))
				local a3 = c * ((t3 - t) / (t3 - t2)) + e * ((t - t2) / (t3 - t2))
				local b1 = a1 * ((t2 - t) / (t2 - t0)) + a2 * ((t - t0) / (t2 - t0))
				local b2 = a2 * ((t3 - t) / (t3 - t1)) + a3 * ((t - t1) / (t3 - t1))
				q = b1 * ((t2 - t) / (t2 - t1)) + b2 * ((t - t1) / (t2 - t1))
			end
			if #w > 0 then s += (q - w[#w]).Magnitude end
			if j == 0 and i == 4 then P.zero = s end
			if j == 0 and i == 8 then UK = s end
			table.insert(w, q)
			table.insert(ds, s)
		end
	end
	s += (pkt[n] - w[#w]).Magnitude
	table.insert(w, pkt[n])
	table.insert(ds, s)
	for i, x in ds do ds[i] = x - P.zero end
	UK -= P.zero
	W, DL, N, UM = w, ds, #w, s - P.zero
	P.KONIEC, P.META = UK, UM
	P._ruch()
end

---------------------------------------------------------------- ruch: gdzie jest nos
local JAZDA, FINAL
function P._ruch()
	local S = UK - PRZED
	P.S = S
	local v = math.clamp(0.95 * S, 30, 48)
	JAZDA = { { 1.2, -PRZED - v * 1.9 - 4 }, { 1.7, -PRZED - v * 1.4 }, { U1, -PRZED }, { U1 + 0.36, 0.30 * S }, { 4.16, 0.56 * S }, { 4.62, 0.76 * S }, { KON, S }, { KON + 0.25, 1.28 * S } }
	local M = UM - 0.2
	FINAL = { { PCHA - 0.62, S }, { PCHA - 0.22, S - 4.6 }, { PCHA - 0.14, S - 4.3 }, { PCHA, S }, { PCHA + 0.10, S + 3.2 }, { TE, M }, { TE + 0.12, M + 0.55 }, { TE + 0.5, M - 1.5 }, { TE + 0.8, M - 1.1 }, { TE + 1.1, M - 1.2 } }
end
local function zryw(t)
	local w = 0
	for _, s in P.PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
P.zryw = zryw
function P.nos(t)
	if t <= KON then return klucze(JAZDA, t, 2) end
	local S, e = P.S, t - KON
	if t < PCHA or GOL then
		if GOL and t > PCHA - 0.62 then return klucze(FINAL, t, 2) end
		return S - 1.5 * exp(-5.5 * e) * abs(sin(8.5 * e)) - (0.10 + 0.30 * (1 - zryw(t)) * (0.5 + 0.5 * sin(3.4 * t))) * gladko(0.5, 0.9, e) * (if GOL then 1 - gladko(PCHA - 0.8, PCHA - 0.62, t) else 1)
	end
	e = t - PCHA -- odbity od obrony
	return S - 0.2 - 7.2 * wyjscie(udzial(0, 0.62, e), 3) - 0.8 * sin(pi * udzial(0.62, 1.0, e)) * 0.5
end
-- zgniecenie i podskoki całej lokomotywy
local function gniot(t)
	local z = 1
	for _, d in { { KON, 0.20 }, { if GOL then TE else PCHA, 0.24 }, { if GOL then PCHA else 99, 0.10 } } do
		local e = t - d[1]
		if e > 0 and e < 1.2 then z -= d[2] * exp(-6 * e) * cos(15 * e) * min(1, e * 30) end
	end
	if t > KON and t < PCHA then z -= 0.035 * zryw(t) + 0.010 * sin(t * 27) end
	return z, 1 + (1 - z) * 0.55
end
local function hop(t, od) -- podskok wagonu, gdy dobije do poprzedniego; od: opóźnienie
	local h = 0
	for _, d in { { KON, 0.9 }, { TE, 1.5 }, { if GOL then 99 else PCHA, 1.1 } } do
		local e = (t - d[1] - od) / 0.34
		if e > 0 and e < 1 then h += d[2] * 4 * e * (1 - e) elseif e >= 1 and e < 1.6 then
			local q = (e - 1) / 0.6
			h += 0.25 * d[2] * 4 * q * (1 - q)
		end
	end
	return h
end
local function naTorze(u, a, b) -- bryła, której wózki stoją a i b studów za punktem u
	local p, q = tor(u - a), tor(u - b)
	local d = (p - q).Unit
	return CFrame.lookAlong(p + d * a, d)
end
local function zabawka(t) return if GOL then 1 else mix(1, P.ZABAWKA, gladko(P.MALEJE, P.MALEJE + 0.45, t)) end
P.zabawka = zabawka
function P.loko(t)
	local z, y = gniot(t)
	local u = P.nos(t)
	local cf = naTorze(u, 2.6, 8.8)
	local w = 1
	local trz = gladko(U1 - 0.5, U1, t) * (1 - gladko(KON - 0.1, KON, t))
	cf = cf * CF(0, 0.05 * trz * sin(47 * t) + 0.55 * hop(t, 0.02), 0) * KAT(0, 0, rad(0.9) * trz * sin(31 * t))
	if t > KON and t < PCHA then cf = cf * KAT(rad(1.0 * sin(t * 31) * (0.3 + zryw(t))), 0, rad(0.8 * sin(t * 23) * (0.3 + zryw(t)))) end
	if GOL and t > TE + 0.14 then
		-- siatka odrzuca go jak z procy: wyskakuje z bramki, obraca się w obłoku pary i staje pyskiem do kamery
		local x = gladko(TE + 0.14, TE + 0.64, t)
		local kon = P.KAMERA + P.STR * 0.50 -- kąt, pod którym patrzy na końcu
		local kier = cf.LookVector * POZIOM
		local b0 = math.atan2(kier:Dot(BX), kier:Dot(BZ))
		if P.STR * b0 < 0 then b0 += P.STR * TAU end
		local b = mix(b0, kon, wyjscie(x, 2)) + P.STR * 0.10 * sin(9 * (t - TE - 0.6)) * exp(-4 * max(0, t - TE - 0.6)) * gladko(TE + 0.5, TE + 0.64, t)
		local sr = (cf * V3(0, 0, 0.5 * LOKO)) * POZIOM
		local p = sr:Lerp(BRAMA * V3(-P.STR * 1.6, 0, 5.6) * POZIOM, x) + Y * (0.12 + 2.3 * sin(pi * udzial(TE + 0.14, TE + 0.62, t)) + 0.5 * sin(pi * udzial(TE + 0.62, TE + 0.84, t)) + 0.28 * abs(sin(7.5 * (t - TE))) * gladko(TE + 0.8, TE + 0.95, t))
		cf = CF(p) * CFrame.lookAlong(ZERO, BZ * cos(b) + BX * sin(b)) * KAT(rad(2.5 * sin(15 * t) * gladko(TE + 0.8, TE + 0.95, t)), 0, rad(-14 * P.STR * sin(pi * x))) * CF(0, 0, -0.5 * LOKO)
	end
	if not GOL and t > PCHA then
		w = zabawka(t)
		local e = t - P.MALEJE
		-- kurczy się w wielkim podskoku, w powietrzu obraca się przodem do domu i ląduje z boku kadru, gdzie dobrze widać obrażonego kotka
		local sr = cf * V3(0, 0, 0.5 * LOKO)
		local kam = BZ * cos(P.KAMERA) + BX * sin(P.KAMERA) -- w stronę kamery
		sr = (V3(sr.X, 0, sr.Z)):Lerp(PK * POZIOM + kam * 3.6 + kam:Cross(Y) * (P.STR * 7.6), gladko(P.MALEJE, P.MALEJE + 0.50, t))
		local dom = P.DOM
		local x = gladko(P.MALEJE + 0.05, P.MALEJE + 0.50, t)
		local ku = ((dom - sr) * POZIOM).Unit
		local kier = cf.LookVector * POZIOM
		local kat = math.atan2(kier.X * ku.Z - kier.Z * ku.X, kier:Dot(ku))
		local obr = CFrame.lookAlong(ZERO, kier) * KAT(0, -kat * x, 0)
		local sk = 2.4 * sin(pi * udzial(P.MALEJE, P.MALEJE + 0.50, t)) + 0.7 * sin(pi * udzial(P.MALEJE + 0.50, P.MALEJE + 0.74, t)) + 0.5 * sin(pi * udzial(P.JEDZIE - 0.20, P.JEDZIE + 0.05, t))
		local j = udzial(P.JEDZIE + 0.05, P.WYSIADA, t)
		j = j * j * (1.6 - 0.6 * j)
		local p = sr:Lerp(dom, j) + Y * (sk + 0.12 * abs(sin(17 * t)) * gladko(P.JEDZIE, P.JEDZIE + 0.2, t))
		local naZiemi = CF(p) * obr * KAT(0, 0, rad(4 * sin(17 * t) * gladko(P.JEDZIE, P.JEDZIE + 0.2, t))) * CF(0, 0, -0.5 * LOKO * w)
		cf = cf:Lerp(naZiemi, gladko(0, 0.30, e))
	end
	return cf, V3(w * (1 + (y - 1) * 0.6), w * y, w * z)
end
function P.dach(t)
	local cf, s = P.loko(t)
	return CF(cf * (DACH * s)) * CFrame.lookAlong(ZERO, (cf.LookVector * POZIOM).Unit)
end
function P.miejsce(G)
	local O = U.O
	-- to samo przesunięcie, które liczy Atak:naBoisku
	local k = ((PK - G) * POZIOM).Unit
	for _ = 1, 3 do
		A = CF(G) * (CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse()) * CF(-O)
		k = ((PK - A * B0) * POZIOM).Unit
	end
	DLP = (PK - B0):Dot(F)
	local d = k
	P.DOM = A * O * POZIOM - d * 4.6
	ustaw_(A * B0 * POZIOM, d, math.atan2(-d:Dot(BX), -d:Dot(BZ)))
end
do -- zanim gra poda miejsce: scena sama w sobie
	local d = ((PK - B0) * POZIOM).Unit
	P.DOM = (B0 - d * 4.6) * POZIOM
	ustaw_(B0 * POZIOM, d, math.atan2(-d:Dot(BX), -d:Dot(BZ)))
end

---------------------------------------------------------------- budowa i rysowanie
local MINY = { "Zle", "Wesole", "Kolka" }
function P.nowy(dom)
	local p = setmetatable({ cz = {}, wagony = {}, st = {} }, P)
	local function bryla(n)
		local m = Mix.czesc(Dane, n):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false, st = p.st[n] }
	end
	for _, k in Dane.kosci do p.st[k[1]] = V3(k[3], k[4], k[5]) end
	for _, n in { "Loko", "Lampy", "Zle", "Wesole", "Kolka", "UchoL", "UchoP" } do p.cz[n] = bryla(n) end
	for i = 1, P.WAGONY do p.wagony[i] = { bryla("Wagon"), bryla("Okna") } end
	return p
end
local function poloz(x, cf, s)
	local jest = s ~= nil and s.X > 0.03
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if x.s ~= s then
		x.s = s
		x.m.Size = x.b * s
	end
	L.stan(x.m, cf)
end
function P:schowaj()
	for _, x in self.cz do poloz(x) end
	for _, w in self.wagony do for _, x in w do poloz(x) end end
end
local ZNIKA = if GOL then 13.05 else PCHA + 0.55 -- wagony znikają od końca składu
P.ZNIKA = ZNIKA
function P.wagon(t, i) -- miejsce i-tego wagonu, skala
	local u = P.nos(t) - LOKO - ODSTEP - (i - 1) * (WAGON + ODSTEP)
	for _, d in { KON, TE, if GOL then 99 else PCHA } do -- dobijają jeden po drugim, potem się rozprężają
		local e = t - d
		if e > 0 then u += i * 0.72 * gladko(0.02, 0.07 + 0.075 * i, e) * (1 - gladko(0.45, 1.3, e)) * (if d == PCHA then -0.4 else 1) end
	end
	local cf = naTorze(u, 1.7, 7.9) * CF(0, hop(t, 0.075 * i) + 0.04 * sin(43 * t + i) * gladko(U1 - 0.6, U1, t) * (1 - gladko(KON, KON + 0.3, t)), 0)
	local s = 1 - gladko(0, 0.22, t - ZNIKA - 0.13 * (P.WAGONY - i))
	return cf, s
end
function P:ustaw(t, mina)
	if t < 1.75 or (GOL and t > ZNIKA + 0.75) or (not GOL and t > P.WYSIADA + 0.05) then return self:schowaj() end
	local cf, s = P.loko(t)
	if GOL then s *= 1 - gladko(0, 0.28, t - ZNIKA - 0.40) else s *= 1 - gladko(P.WYSIADA - 0.12, P.WYSIADA + 0.05, t) end
	self.cf, self.s = cf, s
	local uszy = -16 * gladko(U1 - 0.6, U1, t) * (1 - gladko(KON, KON + 0.3, t)) + (if t > KON and t < PCHA then -10 - 14 * zryw(t) + 3 * sin(29 * t) else 0) + (if GOL then 9 * sin(15 * t) * gladko(TE + 0.4, TE + 0.6, t) else 26 * gladko(PCHA, PCHA + 0.3, t))
	for n, x in self.cz do
		local c, sk = cf, s
		if n == "UchoL" or n == "UchoP" then
			local z = if n == "UchoL" then 1 else -1
			c = cf * CF(x.st * s) * KAT(rad(-uszy), 0, rad(z * (if GOL then 0 else 34 * gladko(PCHA, PCHA + 0.3, t))))
		elseif n == "Zle" or n == "Wesole" or n == "Kolka" then
			c = cf * CF(x.st * s)
			if n ~= mina then sk = nil end
		end
		poloz(x, c, sk)
	end
	for i, w in self.wagony do
		local c, k = P.wagon(t, i)
		local sk = V3(k, k, k)
		for _, x in w do poloz(x, c * CF(0, 0, (1 - k) * 0.5 * WAGON), sk) end
	end
end
return P
